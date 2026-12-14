local m = {
	pathlib = require("path"),
	system = require("wowdoc.util.system"),
	tablelib = require("wowdoc.util.table"),
	table_sort = require("wowdoc.util.table_sort"),
	cfg = require("wowdoc.config"),
	blizres_get = require("wowdoc.web.blizres.get"),
	scriptobjects = require("wowdoc.namingway.scriptobjects"),
	parse_source = require("projects.changes_blizres.diff.parse_source"),
}
local p = {}

--- for WidgetAPI and ScriptObjectAPI it has to reference the source files
--- @param patch_a string tag of the previous patch
--- @param patch_b string tag of the new patch
--- @return table changes
function p:main(patch_a, patch_b)
	local diff_path = self:GetDiffFile(patch_a, patch_b)
	local changes = self:ParseDiff(diff_path)
	local maps = self:GetSourceFiles(patch_a, patch_b)

	self:DedupChanges(changes.CVars)
	self:DedupChanges(changes.Events)
	-- sort due to loadondemand
	table.sort(changes.FrameXML["+"])
	table.sort(changes.FrameXML["-"])

	for section_name, section_tbl in pairs(changes) do
		--print(section_name)
		for change_type, change_tbl in pairs(section_tbl) do
			local list = {}
			-- bit hacky but replace `change_tbl` with the updated table
			for _, change_info in pairs(change_tbl) do
				local full_name = self:GetContext(maps, section_name, change_info)
				table.insert(list, full_name)
				--print(change_type, proper_change)
			end
			section_tbl[change_type] = list
		end
	end
	return changes
end

local ResTypes = {
	CVars = "CVars",
	Events = "Events",
	FrameXML = "FrameXML",
	GlobalAPI = "GlobalAPI",
	ScriptObjectAPI = "ScriptObjectAPI",
	WidgetAPI = "WidgetAPI",
}

function p:GetSourceFiles(tag1, tag2)
	local t = {}
	for resType in pairs(ResTypes) do
		t[resType] = {
			["+"] = self:GetSourceMap(resType, tag2),
			["-"] = self:GetSourceMap(resType, tag1),
		}
	end
	return t
end

function p:GetContext(maps, section_name, info)
	local proper_name
	if section_name == ResTypes.ScriptObjectAPI or section_name == ResTypes.WidgetAPI then
		local item = info.item
		local context = maps[section_name][info.change_type][info.line_idx]
		if section_name == ResTypes.ScriptObjectAPI then
			context = m.scriptobjects:shorten(context)
		end
		proper_name = string.format("%s:%s", context, item)
	else
		proper_name = info
	end
	return proper_name
end

function p:GetSourceMap(resType, tag)
	m.blizres_get:GetResource(resType, {branch = tag})
	-- need to manually point paths
	local path = m.pathlib.join(m.cfg.path.blizres, string.format("%s_%s.lua", resType, tag))
	local map = m.parse_source:GetSourceMap(path)
	return map
end

-- clones bare BlizzardInterfaceResources if it doesn't already exist
-- need to get the diff file locally since the web based one sometimes compares the wrong tags
-- e.g. https://github.com/Ketho/BlizzardInterfaceResources/compare/12.1.5..12.2.0.diff compares 12.1.0 and 12.2.0 instead
function p:GetDiffFile(tag1, tag2)
	local repo_path = m.pathlib.join(".repo", "BlizzardInterfaceResources")
	if not m.system:FolderExists(repo_path) then
		m.system:RunCommand(string.format("git clone --bare https://github.com/Ketho/BlizzardInterfaceResources %s", repo_path))
	end
	local out_file = string.format("%s_%s.diff", tag1, tag2)
	local out_path = m.pathlib.join(m.cfg.path.changes_diff, out_file)
	m.system:RunCommand(string.format("git -C %s diff %s %s > %s", repo_path, tag1, tag2, out_path))
	return out_path
end

function p:ParseDiff(path)
	local f = m.system:OpenFile(path)
	local section
	local in_hunk
	local l1, l2
	local t = {}
	for line in f:lines() do
		if line:sub(1, 10) == "diff --git" then
			-- only supports the files in the Resources folder
			section = line:match("diff %-%-git a/Resources/(%a+)%.lua")
			if ResTypes[section] then
				t[section] = {
					["+"] = {},
					["-"] = {},
				}
			end
			in_hunk = false
		elseif line:sub(1, 2) == "@@" then
			if ResTypes[section] then
				in_hunk = true
			end
			-- https://en.wikipedia.org/wiki/Diff#Unified_format
			l1, _, l2 = line:match("@@ %-(%d+),(%d+) %+(%d+),(%d+)")
		elseif in_hunk then
			local symbol = line:sub(1, 1)
				if symbol == "+" then
				local change = self:ParseLine(section, line, symbol, l1)
				table.insert(t[section][symbol], change)
				l2 = l2 + 1
			elseif symbol == "-" then
				local change = self:ParseLine(section, line, symbol, l1)
				table.insert(t[section][symbol], change)
				l1 = l1 + 1
			else
				l1 = l1 + 1
				l2 = l2 + 1
			end
		end
	end
	return t
end

function p:ParseLine(section, line_text, change_type, line_idx)
	local change
	if section == ResTypes.ScriptObjectAPI or section == ResTypes.WidgetAPI then
		change = {
			item = line_text:match('"(%w+)",'),
			change_type = change_type,
			line_idx = line_idx,
		}
	elseif section == ResTypes.CVars then
		change = line_text:match('%["(%w+)"]')
	else
		change = line_text:match('\t+"([%w_%.]+)",')
	end
	return change
end

-- check if it's not some cvar attribute or event system change
function p:DedupChanges(tbl)
	local added = m.tablelib.ToMap(tbl["+"])
	local removed = m.tablelib.ToMap(tbl["-"])
	for k in pairs(added) do
		if removed[k] then
			added[k] = nil
			removed[k] = nil
		end
	end
	-- cba safely removing while iterating
	m.tablelib.Wipe(tbl["+"])
	m.tablelib.Wipe(tbl["-"])
	for k in pairs(added) do
		table.insert(tbl["+"], k)
	end
	for k in pairs(removed) do
		table.insert(tbl["-"], k)
	end
	-- sort again but need to sort events anyway
	table.sort(tbl["+"], m.table_sort.Nocase)
	table.sort(tbl["-"], m.table_sort.Nocase)
end

local function test()
	p:main("12.1.7", "12.2.0")
end

if arg[0] == debug.getinfo(1, "S").source:sub(2) then
	test()
else
	return p
end
