local pathlib = require("path")
local system = require("wowdoc.util.system")
local p = {}

-- not sure if its okay to abuse a lookup table instead of something more efficient
function p:GetSourceMap(path)
	local f = system:OpenFile(path)
	local t = {}
	local idx = 0
	local field
	for line in f:lines() do
		idx = idx + 1
		local match_field = line:match("^\t(%w+) = {")
		if match_field then
			field = match_field
		end
		local item = line:match('\t+"(%w+)",')
		if item then
			t[idx] = field
		end
	end
	f:close()
	return t
end

local function test()
	-- local path = pathlib.join("projects", "changes_blizres", "diff", "WidgetAPI_12.2.0.lua")
	local path = pathlib.join("projects", "changes_blizres", "diff", "ScriptObjectAPI_12.2.0.lua")
	local map = p:GetSourceMap(path)
	for k, v in pairs(map) do
		print(k, v)
	end
end

if arg[0] == debug.getinfo(1, "S").source:sub(2) then
	test()
else
	return p
end
