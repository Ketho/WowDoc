-- https://warcraft.wiki.gg/wiki/API_change_summaries
local m = {
	pathlib = require("path"),
	tablelib = require("wowdoc.util.table"),
	cfg = require("wowdoc.config"),
	parse_diff = require("projects.changes_blizres.diff.parse_diff"),
	cvar_info = require("projects.changes_blizres.CVar"),
}
local p = {}

local BRANCH1 = "12.1.7"
local BRANCH2 = "12.2.0"
-- manual flag for checking new apis in a subsequent build
local IsFirstBuild = false

local meta = {
	GlobalAPI = {
		label = "Global API",
		textfunc = function(name)
			return string.format(": {{api|t=a|%s}}", name)
		end,
		class = "mw-customtoggle-global-c",
		id = "mw-customcollapsible-global-c",
	},
	FrameXML = {
		textfunc = function(name, symbol)
			if symbol == "+" then
				return string.format(": {{tlygo|%s}}", name)
			elseif symbol == "-" then
				return string.format(": {{tlygo|build=%s|%s}}", BRANCH1, name)
			end
		end,
		class = "mw-customtoggle-framexml",
		id = "mw-customcollapsible-framexml",
	},
	ScriptObjectAPI = {
		label = "ScriptObjects",
		textfunc = function(name)
			return string.format(": {{api|t=w|%s}}", name)
		end,
		class = "mw-customtoggle-scriptobjects",
		id = "mw-customcollapsible-scriptobjects",
	},
	WidgetAPI = {
		label = "Widgets",
		textfunc = function(name)
			return string.format(": {{api|t=w|%s}}", name)
		end,
		class = "mw-customtoggle-widgets",
		id = "mw-customcollapsible-widgets",
	},
	Events = {
		textfunc = function(name)
			return string.format(": {{api|t=e|%s}}", name)
		end,
		class = "mw-customtoggle-events",
		id = "mw-customcollapsible-events",
	},
	CVars = {
		textfunc = function(name, symbol)
			local branch
			if symbol == "+" then
				branch = BRANCH2
			elseif symbol == "-" then
				branch = BRANCH1
			end
			local template = m.cvar_info.main(name, branch) or name
			return ": "..template
		end,
		class = "mw-customtoggle-cvars",
		id = "mw-customcollapsible-cvars",
	},
}
local meta_order = {"GlobalAPI", "FrameXML", "ScriptObjectAPI", "WidgetAPI", "Events", "CVars"}

function p:main()
	local patch_changes, commit_changes = m.parse_diff:main(BRANCH1, BRANCH2, IsFirstBuild)
	local OUT_FILE = m.pathlib.join(m.cfg.path.changes_blizres, "consolidated_changes.txt")
	print("writing", OUT_FILE)
	local file = io.open(OUT_FILE, "w+")
	for _, section in pairs(meta_order) do
		if patch_changes[section] then
			local wikitable = self:GetWikiTable(patch_changes, commit_changes, section)
			file:write(wikitable)
		end
	end
	file:close()
end

local color_css = {
	["+"] = "lightgreen",
	["-"] = "pink",
}

local function AddApiItem(t, info, patch_section, commit_section, symbol)
	for _, v in pairs(patch_section[symbol]) do
		local item = info.textfunc(v, symbol)
		-- do some extra work to mark new apis added in the latest build
		if commit_section and commit_section[symbol] then
			local commit_map = m.tablelib.ToMap(commit_section[symbol])
			if commit_map[v] then
				local color = color_css[symbol]
				local subst = string.format(': {{apiname.underline|color=%s|%%1}}', color)
				item = item:gsub("^: (.+)", subst)
			end
		end
		table.insert(t, item)
	end
end

function p:GetWikiTable(patch_changes, commit_changes, section)
	local patch_section = patch_changes[section]
	local commit_section = commit_changes and commit_changes[section]
	local info = meta[section]
	local t = {}
	table.insert(t, string.format('===%s===', info.label or section))
	table.insert(t, '{| class="wikitable" style="min-width: 600px"')
	table.insert(t, string.format('|- class="%s"', info.class))
	table.insert(t, string.format('! style="width: 50%%" | <font color="lightgreen">Added</font> <small>(%d)</small>', #patch_section["+"]))
	table.insert(t, string.format('! style="width: 50%%" | <font color="pink">Removed</font> <small>(%d)</small>', #patch_section["-"]))
	table.insert(t, string.format('|- class="mw-collapsible" id="%s"', info.id))
	table.insert(t, '| valign="top" | <div style="margin-left:-1.5em">')
	AddApiItem(t, info, patch_section, commit_section, "+")
	table.insert(t, '</div>')
	table.insert(t, '| valign="top" | <div style="margin-left:-1.5em">')
	AddApiItem(t, info, patch_section, commit_section, "-")
	table.insert(t, '</div>\n|}\n\n')
	return table.concat(t, "\n")
end

p:main()
print("done")
