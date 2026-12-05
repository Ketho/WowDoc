local p = {}

local function ReplaceCommonTypes(s)
	if s == "bool" then
		return "boolean"
	elseif s == "cstring" then
		return "string"
	else
		return s
	end
end

function p.GetActualType(field)
	local s = field.InnerType or field.Type
	s = ReplaceCommonTypes(s)
	return s
end

return p
