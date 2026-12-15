-- similar codebase as https://warcraft.wiki.gg/wiki/Module:API_info/cvar
local m = {
	blizres_get = require("wowdoc.web.blizres.get"),
}
local p = {}

local function GetCVarInfo(name, cvar_info)
	-- look for ptr cvars, otherwise public cvars
	local cvar = cvar_info[2].var[name] or cvar_info[1].var[name]
	if cvar then
		local t = {"apitooltip"}
		table.insert(t, "type=cvar")
		table.insert(t, "name="..name)
		-- avoid using unpack() due to possible holes
		local default, category, account, character, secure, help = cvar[1], cvar[2], cvar[3], cvar[4], cvar[5], cvar[6]
		if #default > 0 then
			table.insert(t, "default="..default)
		end
		if account or character then
			table.insert(t, "scope="..(account and "Account" or character and "Character"))
		end
		if category ~= 5 then -- Default
			table.insert(t, "cat="..category)
		end
		if #help > 0 then
			table.insert(t, "desc="..help)
		end
		table.insert(t, "list=")
		return string.format("{{%s}}", table.concat(t, "|"))
	end
	local command = cvar_info[2].command[name] or cvar_info[1].command[name]
	if command then
		local t = {"apitooltip"}
		table.insert(t, "type=command")
		table.insert(t, "name="..name)
		local category,  help = command[1], command[2]
		if category ~= 5 then -- Default
			table.insert(t, "cat="..category)
		end
		if #help > 0 then
			table.insert(t, "desc="..help)
		end
		table.insert(t, "list=")
		return string.format("''{{%s}}''", table.concat(t, "|"))
	end
end

function p.main(cvar_name, patch)
	local resource = m.blizres_get:GetResource("CVars", {branch = patch})
	local template = GetCVarInfo(cvar_name, resource)
	return template
end

return p
