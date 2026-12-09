---@diagnostic disable: need-check-nil
local pathlib = require("path")
local log = require("wowdoc.util.log")
local loader = require("wowdoc.loader")
local cfg = require("wowdoc.config")
local widget_docs = require("wowdoc.namingway.scriptobjects")
local naming = require("wowdoc.namingway.naming")

-- need to do a reverse lookup
-- so gonna apply hack and make them unique /shrug
local function EnumPostCall()
	local t = {
		Attributes     = 0x10a,
		Hierarchy      = 0x10b,
		ObjectDebug    = 0x10c,
		ObjectName     = 0x10d,
		ObjectSecrets  = 0x10e,
		ObjectSecurity = 0x10f,
		ObjectType     = 0x110,
	}
	for k, v in pairs(t) do
		Enum.SecretAspect[k] = v
	end
end

local function GetReverseEnum(enum)
	local t = {}
	for k, v in pairs(enum) do
		t[v] = k
	end
	return t
end

Enum = nil
APIDocumentation = nil
loader:LoadDocumentation({enum_postcall = EnumPostCall})

local function ProcessDocTable(t0, v)
	local t1 = {}
	for field, value in pairs(v) do
		-- predicates can be true or false
		if value == true then
			table.insert(t1, field)
		elseif value == false then
			table.insert(t1, field..": false")
		end
	end
	if #t1 > 0 then
		table.sort(t1)
		local t2 = {}
		for k2 in pairs(t1) do
			local stringified = string.format('"%s"', t1[k2])
			table.insert(t2, stringified)
		end
		local name = naming:GetProperName(v)
		local propNames = table.concat(t2, ", ")
		local line = string.format('\t["%s"] = {%s},\n', name, propNames)
		table.insert(t0, line)
	end
end

local function ProcessDocs(docType)
	local t0 = {}
	for _, v in pairs(APIDocumentation[docType]) do
		ProcessDocTable(t0, v)
	end
	table.sort(t0)
	return t0
end

local function WritePredicates(docType, fileName)
	local output = pathlib.join(cfg.path.scribunto_predicate, fileName)
	log.info(string.format("Writing %s", output))
	local file = io.open(output, "w")
	file:write("local data = {\n")
	local t = ProcessDocs(docType)
	for _, v in pairs(t) do
		file:write(v)
	end
	file:write("}\n\n")
	file:write("return data\n")
	file:close()
end

local function WriteSecretArguments()
	local output = pathlib.join(cfg.path.scribunto_predicate, "secretargument.lua")
	log.info(string.format("Writing %s", output))
	local file = io.open(output, "w")
	file:write("local data = {\n")
	local line = '\t["%s"] = "%s",\n'
	local t = {}
	for _, v in pairs(APIDocumentation.functions) do
		if v.SecretArguments then
			local name = naming:GetProperName(v)
			table.insert(t, line:format(name, v.SecretArguments))
		end
	end
	table.sort(t)
	for _, v in pairs(t) do
		file:write(v)
	end
	file:write("}\n\n")
	file:write("return data\n")
	file:close()
end

local function WriteSecretAspects()
	local output = pathlib.join(cfg.path.scribunto_predicate, "secretaspect.lua")
	log.info(string.format("Writing %s", output))
	local revEnum = GetReverseEnum(Enum.SecretAspect)
	local file = io.open(output, "w")
	file:write("local data = {\n")
	file:write("\tSecretArgumentsAddAspect = {\n")
	local line = '\t\t["%s"] = {%s},\n'
	local t = {}
	for _, v in pairs(APIDocumentation.functions) do
		if v.SecretArgumentsAddAspect then
			local name = naming:GetProperName(v)
			local t2 = {}
			for _, v2 in pairs(v.SecretArgumentsAddAspect) do
				table.insert(t2, string.format('"%s"', revEnum[v2]))
			end
			table.insert(t, line:format(name, table.concat(t2, ", ")))
		end
	end
	table.sort(t)
	for _, v in pairs(t) do
		file:write(v)
	end
	file:write("\t},\n")

	file:write("\tSecretReturnsForAspect = {\n")
	local line = '\t\t["%s"] = {%s},\n'
	local t = {}
	for _, v in pairs(APIDocumentation.functions) do
		if v.SecretReturnsForAspect then
			local name = naming:GetProperName(v)
			local t2 = {}
			for _, v2 in pairs(v.SecretReturnsForAspect) do
				table.insert(t2, string.format('"%s"', revEnum[v2]))
			end
			table.insert(t, line:format(name, table.concat(t2, ", ")))
		end
	end
	table.sort(t)
	for _, v in pairs(t) do
		file:write(v)	
	end
	file:write("\t}\n}\n\n")

	file:write("return data\n")
	file:close()
end

local function WriteForbiddenAspects()
	local output = pathlib.join(cfg.path.scribunto_predicate, "forbiddenaspect.lua")
	log.info(string.format("Writing %s", output))
	local revEnum = GetReverseEnum(Enum.ForbiddenAspect)
	local file = io.open(output, "w")
	file:write("local data = {\n")
	local line = '\t\t["%s"] = {%s},\n'
	file:write("\tChecksForbiddenAspects = {\n")
	for _, v in pairs(APIDocumentation.functions) do
		if v.ChecksForbiddenAspects then
			local name = naming:GetProperName(v)
			local r = {}
			for _, v2 in pairs(v.ChecksForbiddenAspects) do
				table.insert(r, string.format('"%s"', revEnum[v2.Aspect]))
			end
			file:write(line:format(name, table.concat(r, ", ")))
		end
	end
	file:write("\t},\n")
	file:write("\tAddsForbiddenAspects = {\n")
	for _, v in pairs(APIDocumentation.functions) do
		if v.AddsForbiddenAspects then
			local name = naming:GetProperName(v)
			local r = {}
			for _, v2 in pairs(v.AddsForbiddenAspects) do
				table.insert(r, string.format('"%s"', revEnum[v2.Aspect]))
			end
			file:write(line:format(name, table.concat(r, ", ")))
		end
	end
	file:write("\t},\n")
	file:write("}\n\n")
	file:write("return data\n")
	file:close()
end

local function WriteSecretTags()
	local output = pathlib.join(cfg.path.scribunto_predicate, "secrettag.lua")
	log.info(string.format("Writing %s", output))
	local revEnum = GetReverseEnum(Enum.SecretTag)
	local file = io.open(output, "w")
	file:write("local data = {\n")
	local line = '\t["%s"] = {%s},\n'
	for _, v in pairs(APIDocumentation.functions) do
		if v.SecretArgumentsRequiredTags then
			local name = naming:GetProperName(v)
			local r = {}
			for _, v2 in pairs(v.SecretArgumentsRequiredTags) do
				table.insert(r, string.format('"%s"', revEnum[v2]))
			end
			file:write(line:format(name, table.concat(r, ", ")))
		end
	end
	file:write("}\n\n")
	file:write("return data\n")
	file:close()
end

local function main()
	WritePredicates("functions", "function.lua")
	WritePredicates("events", "event.lua")
	WriteSecretArguments()
	WriteSecretAspects()
	WriteForbiddenAspects()
	WriteSecretTags()
	log.success("Done")
end

main()
