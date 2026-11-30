local loader = require("wowdoc.loader")
local strlib = require("wowdoc.util.string")
local tablelib = require("wowdoc.util.table")
local table_sort = require("wowdoc.util.table_sort")
local WikiText = require("Pages/World of Warcraft API/WikiText")
local blizres = require("wowdoc.web.blizres.get")
local m = {}

local function ParsePlainLink(line, api_names, tag_data)
	local name = line:match(": %[%[API:(.-)|")
	local tag = line:match("{{apitag|(.-)}}")
	table.insert(api_names, name) -- allow finding duplicates
	if name and tag then
		tag_data[name] = tag
	end
end

local function ParseApiLink(line, api_names, tag_data)
	local link = line:match("{{(.-)}}")
	local params = strlib.strsplit(link, "|")
	local name = params[3]
	table.insert(api_names, name) -- allow finding duplicates
	local tag = line:match("{{apitag|(.-)}}")
	if name and tag then
		tag_data[name] = tag
	end
	-- local t = {}
	-- for i, v in pairs(params) do
	-- 	if v:find("=") then
	-- 		local key, value = v:match("(.+)=(.+)")
	-- 		t[key] = value
	-- 	else
	-- 		t[i] = v
	-- 	end
	-- end
end

function m:ParseWikitext(wikitext)
	local api_names, tag_data = {}, {}
	for line in string.gmatch(wikitext, "[^\r\n]+") do
		if line:find(": [[API:", nil, true) then
			ParsePlainLink(line, api_names, tag_data)
		elseif line:find(": {{apilink|t=Function|", nil, true) then
			ParseApiLink(line, api_names, tag_data)
		end
	end
	return api_names, tag_data
end

function m:FindDuplicates(wowpedia)
	print("-- duplicates")
	local t = {}
	for _, v in pairs(wowpedia) do
		if t[v] then
			print(v)
		else
			t[v] = true
		end
	end
end

local ignoredTags = {
	deprecated = true,
	framexml = true,
	inaccessible = true,
	mac = true,
}


local function IsLuaApi(s)
	if s:find("math%.") then
		return true
	elseif s:find("string%.") then
		return true
	elseif s:find("table%.") then
		return true
	end
end

function m:HasIgnoredTag(str)
	local tags = strlib.strsplit(str, ", ")
	for _, tag in pairs(tags) do
		if ignoredTags[tag] then
			return true
		end
	end
end

function m:FindMissing(wowpedia, wowpedia_tags, global_api)
	local signatures_parse = require("Pages.World of Warcraft API.signatures.parse")
	local signatures = signatures_parse:GetSignatures()
	local map = tablelib.ToMap(wowpedia)
	print("\n-- to add")
	for _, k in pairs(table_sort.ByKey(global_api)) do
		if not map[k] then
			if signatures[k] then
				print(string.format(": %s", signatures[k]))
			else
				print(string.format(": [[API:%s|%s]]()", k, k))
			end
		end
	end
	print("\n-- to remove")
	table.sort(wowpedia)
	for _, k in pairs(wowpedia) do
		local hasIgnoredTag = wowpedia_tags[k] and self:HasIgnoredTag(wowpedia_tags[k])
		if not global_api[k] and not hasIgnoredTag and not IsLuaApi(k) then
			print(k)
		end
	end
end

function m:main()
	loader:LoadDocumentation()
	WikiText:SaveExport()
	local text = WikiText:GetWikitext(true)
	local api, tags = m:ParseWikitext(text)
	m:FindDuplicates(api)
	local global_api = blizres:GetResource("GlobalAPI")
	local global_api_map = tablelib.ToMap(global_api[1])
	m:FindMissing(api, tags, global_api_map)
	print("done")
end
m:main()
