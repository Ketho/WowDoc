local loader = require("wowdoc.loader")
local apilink = require("wowdoc.namingway.wiki.apilink")
local blizres = require("wowdoc.web.blizres.get")
local tablelib = require("wowdoc.util.table")
local naming = require("wowdoc.namingway.naming")
local m = {}

function m:main()
	local doc = loader:LoadDocumentation()
	-- doc:OutputStats()
	local global_api = blizres:GetResource("GlobalAPI")
	local global_api_map = tablelib.ToMap(table.unpack(global_api))
	self:PrintSystems(doc, global_api_map)
	print("done")
end

local function IsGlobalNamespace(system)
	if system.Type == "System" then
		return true
	end
end

local function HasFunctions(system)
	if system.Functions and #system.Functions > 0 then
		return true
	end
end

local function GetApiTag(s)
	return string.format("{{apitag|%s}}", s)
end

function m:PrintSystems(doc, map)
	for _, system in pairs(doc.systems) do
		if HasFunctions(system) and IsGlobalNamespace(system) then
			print(string.format("=={{api.system|%s}}==", system.Name))
			self:PrintSystemFuncs(system, map)
			print()
		end
	end
end

function m:PrintSystemFuncs(system, map)
	for _, func in pairs(system.Functions) do
		local t = {}
		local link = apilink:GetWikiTemplate(func)
		table.insert(t, string.format(": %s", link))
		local name = naming:GetProperName(func)
		if not map[name] then
			local tag
			if name:find("C_MacOptions%.") then
				tag = GetApiTag("mac")
			else
				tag = GetApiTag("inaccessible")
			end
			table.insert(t, tag)
		end
		print(table.concat(t, " "))
	end
end

m:main()
