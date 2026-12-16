local pathlib = require("path")
local config = {}

---@type TactProduct
config.TACT_PRODUCT = "wowxptr"
local root = ".wow"
config.path = {
	warcraftwiki        = pathlib.join(".wiki"),
	repo                = pathlib.join(".repo"),
	repo_gethe          = pathlib.join(".repo", "wow-ui-source"),
	framexml            = pathlib.join(".framexml"),
	blizres             = pathlib.join(root, "blizres"),
	wago                = pathlib.join(root, "wago"),
	wiki                = pathlib.join(root, "wiki"),
	wiki_exportapi      = pathlib.join(root, "wiki", "export_api"),
	wiki_exportlua      = pathlib.join(root, "wiki", "export_lua"),
	wiki_wowapi         = pathlib.join(root, "wiki", "wowapi"),
	changes_apidoc      = pathlib.join(root, "changes", "apidoc"),
	changes_diff        = pathlib.join(root, "changes", "diff"),
	changes_blizres     = pathlib.join(root, "changes", "blizres"),
	scribunto_gametype  = pathlib.join(root, "scribunto", "gametype"),
	scribunto_elink     = pathlib.join(root, "scribunto", "elink"),
	scribunto_patch     = pathlib.join(root, "scribunto", "patch"),
	scribunto_system    = pathlib.join(root, "scribunto", "system"),
	scribunto_predicate = pathlib.join(root, "scribunto", "predicate"),
	strings = pathlib.join(root, "strings"),
}

local function CreatePath(path)
	if not pathlib.exists(path) then
		pathlib.mkdir(path)
	end
end

for _, v in pairs(config.path) do
	CreatePath(v)
end

return config
