local m = {
	tablelib = require("wowdoc.util.table"),
	table_sort = require("wowdoc.util.table_sort"),
	wowdoc = require("wowdoc.loader"),
	export = require("wowdoc.web.wiki.export"),
	shared = require("projects.wiki.validate.shared"),
	naming = require("wowdoc.namingway.naming"),
	warcraftwiki_page = require("warcraftwiki.page"),
	strlib = require("wowdoc.util.string"),
	xml = require("wowdoc.util.xml"),
	cfg = require("wowdoc.config"),
	pathlib = require("path")
}
local p = {}

local filterList = {
	["Button:SetFormattedText"] = true, -- Button:SetFormattedText(text, ...)
	-- framexml wrapper
	["C_CVar.GetCVar"] = true,
	["C_CVar.GetCVarBitfield"] = true,
	["C_CVar.GetCVarBool"] = true,
	["C_CVar.GetCVarDefault"] = true,
	["C_CVar.RegisterCVar"] = true,
	["C_CVar.ResetTestCVars"] = true,
	["C_CVar.SetCVar"] = true,
	["C_CVar.SetCVarBitfield"] = true,
	-- has aliases
	["math.clamp"] = true,
	["math.lerp"] = true,
	["math.round"] = true,
	["math.saturate"] = true,
	["math.sign"] = true,
	["table.contains"] = true,
	["table.count"] = true,
	["table.indexof"] = true,
	["table.isempty"] = true,
	["table.keys"] = true,
	["table.removeunordered"] = true,
	["table.removevalue"] = true,
	["table.values"] = true,
}

function p:main()
	local doc = m.wowdoc:LoadDocumentation()
	local docTables = self:GetDocTables(doc)
	local wikiTables = self:GetWikiCats("python")

	print("Mismatching functions:")
	for _, name in pairs(m.table_sort.ByKey(docTables)) do
		if not filterList[name] then
			if docTables[name] ~= wikiTables[name] then
				local a = m.strlib.color(wikiTables[name], m.strlib.style.red)
				local b = m.strlib.color(docTables[name], m.strlib.style.green)
				print("- "..name)
				print("    - "..a)
				print("    - "..b)
			end
		end
	end
	print("done")
end

function p:GetDocTables(doc)
	local t = {}
	for _, docTable in pairs(doc.functions) do
		local properName = m.naming:GetProperName(docTable)
		t[properName] = m.warcraftwiki_page:GetFunctionSignature(docTable, true)
	end
	return t
end

local wiki_cats = {
	"API functions",
	"Widget methods",
	"ScriptObject methods",
}

function p:GetWikiCats(exportMethod)
	local t = {}
	for _, cat in pairs(wiki_cats) do
		local pages
		if exportMethod == "lua" then
			pages = m.export:GetCategory(cat)
		elseif exportMethod == "python" then -- need to manually run the python script
			local path = m.pathlib.join(m.cfg.path.wiki_exportapi, cat..".xml")
			pages = m.xml:ReadXmlFile(path)
		end
		for pageName, pageText in pairs(pages) do
			if pageName:find("API:") then
				-- need to match longest sequence since there can be a "}}" inside the template
				local apisig = self:FindApisig(pageText, pageName)
				local properName = pageName:match("API:(.+)")
				properName = properName:gsub("C ", "C_") -- namespaces
				if properName:find("%.") then -- partially working hack for e.g. C_Commentator.ZoomOut_Position
					properName = properName:gsub(" ", "_")
				else
					properName = properName:gsub(" ", ":") -- widget/scriptobject api
				end
				t[properName] = apisig
			end
		end
	end
	return t
end

function p:FindApisig(text, pageName)
	for s in text:gmatch("[^\n]+") do
		if s:find("{{apisig") then
			local signature = s:match("{{apisig|(.+)}}")
			return signature
		end
	end
end

p:main()
