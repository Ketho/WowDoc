local pathlib = require("path")
local system = require("wowdoc.util.system")
local blizres_get = require("wowdoc.web.blizres.get")
local cfg = require("wowdoc.config")
local parse_source = require("projects.changes_blizres.diff.parse_source")
local naming = require("wowdoc.namingway.naming")
local p = {}

--- Returns a table with all changes
--- For WidgetAPI, ScriptObjectAPI and CVars it has to reference the source files
--- @param patch_a string tag of the previous patch
--- @param patch_b string tag of the new patch
function p:main(patch_a, patch_b)
	self:GetSourceFiles(patch_a, patch_b)
	-- need to get the diff file locally since the web based one sometimes compares the wrong tags
	-- e.g. https://github.com/Ketho/BlizzardInterfaceResources/compare/12.1.5..12.2.0.diff
	local diff_name = string.format("%s_%s.diff", patch_a, patch_b)
	local diff_path = pathlib.join(cfg.path.changes_diff, diff_name)
end

local ResourceTypes = {
	CVars = true,
	-- Events = true,
	-- Frames = true,
	-- FrameXML = true,
	-- GlobalAPI = true,
	-- LuaEnum = true,
	-- Mixins = true,
	ScriptObjectAPI = true,
	-- Templates = true,
	WidgetAPI = true,
}

function p:GetSourceFiles(tag1, tag2)
	for resType in pairs(ResourceTypes) do
		blizres_get:GetResource(resType, {branch = tag1})
		blizres_get:GetResource(resType, {branch = tag2})
	end
end

-- https://en.wikipedia.org/wiki/Diff#Unified_format
function p:ParseRange(line)
	local l1, s1, l2, s2 = line:match("@@ %-(%d+),(%d+) %+(%d+),(%d+)")
	return l1, s1, l2, s2
end

function p:ParseFile(path, map_a, map_b)
	local f = system:OpenFile(path)
	local section
	local in_hunk
	local l1, l2
	for line in f:lines() do
		if line:sub(1, 10) == "diff --git" then
			section = line:match("diff %-%-git a/Resources/(%a+)%.lua")
			in_hunk = false
		elseif line:sub(1, 2) == "@@" then
			l1, _, l2 = self:ParseRange(line)
			in_hunk = true
		elseif in_hunk then
			if ResourceTypes[section] then
				local symbol = line:sub(1, 1)
				if symbol == "-" then
					self:ParseLine(line, l1, map_a)
					l1 = l1 + 1
				elseif symbol == "+" then
					self:ParseLine(line, l2, map_b)
					l2 = l2 + 1
				else
					l1 = l1 + 1
					l2 = l2 + 1
				end
			end
		end
	end
end

function p:ParseLine(line, idx, map)
	print(idx, line, map[idx])
end

local function test()
	p:main("", "12.1.7", "12.2.0")
	-- local path_diff = pathlib.join(cfg.path.changes_diff, "12.1.7__12.2.0.diff")
	-- local path_a = pathlib.join("projects", "changes_blizres", "diff", "WidgetAPI_12.1.7.lua")
	-- local path_b = pathlib.join("projects", "changes_blizres", "diff", "WidgetAPI_12.2.0.lua")
	-- local path_a = pathlib.join("projects", "changes_blizres", "diff", "ScriptObjectAPI_12.1.7.lua")
	-- local path_b = pathlib.join("projects", "changes_blizres", "diff", "ScriptObjectAPI_12.2.0.lua")
	-- local map_a = parse_source:GetSourceMap(path_a)
	-- local map_b = parse_source:GetSourceMap(path_b)
	-- p:ParseFile(path_diff, map_a, map_b)
end

if arg[0] == debug.getinfo(1, "S").source:sub(2) then
	test()
else
	return p
end
