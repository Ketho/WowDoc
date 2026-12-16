-- synced to:
-- https://github.com/Ketho/WowDoc/blob/master/wowdoc/loader/doc/TypeDocumentation.lua
-- https://github.com/Ketho/vscode-wow-api/blob/master/wowdoc/loader/doc/TypeDocumentation.lua
-- https://warcraft.wiki.gg/wiki/Module:Apitype/data
-- https://warcraft.wiki.gg/wiki/API_types

-- fields:
-- Type: (array) shows as more specific type on the wiki
-- Description: (array) shows as a mouseover tooltip on the wiki
-- W_Link: links to another wiki page
-- W_Replace: replaces the type on the wiki
-- W_Alias: creates another entry in the table
local data = {
	-- basic types
	{ Name = "bool", Type = {"boolean"} },
	{ Name = "number" },
	{ Name = "string" },
	{ Name = "cstring", W_Replace = "string" },
	{ Name = "table" },
	{ Name = "any" },

	-- UI_shared.xsd
	-- <xs:simpleType name="ALPHAMODE">, SetBlendMode
	{ Name = "BlendMode", Type = {"string"}, W_Link = "UITYPE_AlphaMode", Description = {"DISABLE", "BLEND", "ALPHAKEY", "ADD", "MOD"} },
	-- <xs:simpleType name="ANIMCURVETYPE">, SetCurveType
	{ Name = "CurveType", Type = {"string"}, Description = {"NONE", "SMOOTH"} },
	-- <xs:simpleType name="DRAWLAYER">, SetDrawLayer
	{ Name = "DrawLayer", Type = {"string"}, W_Link = "Layer", Description = {"BACKGROUND", "BORDER", "ARTWORK", "OVERLAY", "HIGHLIGHT"} },
	-- <xs:simpleType name="FRAMEPOINT">, SetPoint
	{ Name = "FramePoint", Type = {"string"}, Description = {"TOPLEFT", "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT", "TOP", "BOTTOM", "LEFT", "RIGHT", "CENTER"} },
	-- <xs:simpleType name="FRAMESTRATA">, SetFrameStrata
	{ Name = "FrameStrata", Type = {"string"}, W_Link = "Frame_Strata", Description = {"PARENT", "BACKGROUND", "LOW", "MEDIUM", "HIGH", "DIALOG", "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP", "BLIZZARD"} },
	-- <xs:simpleType name="INSERTMODE">, SetInsertMode, (number or string?, see framexml usage)
	{ Name = "InsertMode", Type = {"string"}, Description = {"TOP", "BOTTOM"} },
	-- <xs:simpleType name="JUSTIFYHTYPE">, SetJustifyH
	{ Name = "JustifyHorizontal", Type = {"string"}, Description = {"LEFT", "RIGHT", "CENTER"} },
	-- <xs:simpleType name="JUSTIFYVTYPE">, SetJustifyV
	{ Name = "JustifyVertical", Type = {"string"}, Description = {"TOP", "MIDDLE", "BOTTOM"} },
	-- <xs:simpleType name="ANIMLOOPTYPE">
	{ Name = "LoopType", Type = {"string"}, Description = {"NONE", "REPEAT", "BOUNCE"} },
	-- <xs:simpleType name="ORIENTATION"> SetOrientation
	{ Name = "Orientation", Type = {"string"}, Description = {"HORIZONTAL", "VERTICAL"} },
	-- <xs:simpleType name="ANIMSMOOTHTYPE">
	{ Name = "SmoothingType", Type = {"string"}, Description = {"NONE", "IN", "OUT", "IN_OUT", "OUT_IN"} },
	-- SetAtlas, SetTexture
	{ Name = "FilterMode", Type = {"string"}, Description = {"LINEAR", "TRILINEAR", "NEAREST"} },
	-- SetButtonState
	{ Name = "SimpleButtonStateToken", Type = {"string"}, Description = {"DISABLED", "NORMAL", "PUSHED"} },
	-- SetFont
	{ Name = "TBFFlags", Type = {"string"}, Description = {"(empty string)", "MONOCHROME", "OUTLINE", "THICKOUTLINE", "SLUG"} },

	-- widgets
	{ Name = "ChatBubbleFrame", Type = {"Frame"} }, -- the only InnerType not documented
	{ Name = "CooldownFrame", W_Replace = "Cooldown", W_Link = "UIOBJECT_Cooldown" },
	{ Name = "CScriptObject", Type = {"FrameScriptObject"}, W_Alias = "ScriptObject", W_Replace = "FrameScriptObject", W_Link = "UIOBJECT_FrameScriptObject" },
	{ Name = "FrameScriptObject", Type = {"UIObject"} },
	{ Name = "ModelSceneFrame", Type = {"ModelScene"}, W_Replace = "ModelScene", W_Link = "UIOBJECT_ModelScene" },
	{ Name = "ModelSceneFrameActor", W_Replace = "ModelSceneActor", W_Link = "UIOBJECT_ModelSceneActor" },
	{ Name = "NamePlateFrame", Mixin = "NamePlateBaseMixin", W_Link = "UIOBJECT_NamePlate" },
	{ Name = "ScriptRegion", W_Link = "UIOBJECT_ScriptRegion" },
	{ Name = "EditBox", W_Link = "UIOBJECT_EditBox" },
	{ Name = "SimpleAnim", W_Replace = "Animation", W_Link = "UIOBJECT_Animation" },
	{ Name = "SimpleAnimGroup", W_Replace = "AnimationGroup", W_Link = "UIOBJECT_AnimationGroup" },
	{ Name = "SimpleButton", W_Replace = "Button", W_Link = "UIOBJECT_Button" },
	{ Name = "SimpleCheckbox", W_Replace = "CheckButton", W_Link = "UIOBJECT_CheckButton" },
	{ Name = "SimpleControlPoint", W_Replace = "ControlPoint", W_Link = "UIOBJECT_ControlPoint" },
	{ Name = "SimpleFont", W_Replace = "Font", W_Link = "UIOBJECT_Font" },
	{ Name = "SimpleFontString", W_Replace = "FontString", W_Link = "UIOBJECT_FontString" },
	{ Name = "SimpleFrame", W_Replace = "Frame", W_Link = "UIOBJECT_Frame" },
	{ Name = "SimpleLine", W_Replace = "Line", W_Link = "UIOBJECT_Line" },
	{ Name = "SimpleMaskTexture", W_Replace = "MaskTexture", W_Link = "UIOBJECT_MaskTexture" },
	{ Name = "SimplePathAnim", W_Replace = "Path", W_Link = "UIOBJECT_Path" },
	{ Name = "SimpleRegion", W_Replace = "Region", W_Link = "UIOBJECT_Region" },
	{ Name = "SimpleTexture", W_Replace = "Texture", W_Link = "UIOBJECT_Texture" },
	{ Name = "SimpleVectorGraphics", W_Replace = "VectorGraphics", W_Link = "UIOBJECT_VectorGraphics" },
	{ Name = "SimpleWindow", Type = {"unk"} },
	{ Name = "Tooltip", W_Link = "UIOBJECT_GameTooltip" },
	-- scriptobjects
	{ Name = "AbbreviateConfig", W_Link = "ScriptObject_AbbreviateConfig" },
	{ Name = "AbbreviatedNumberFormatter", W_Link = "ScriptObject_AbbreviatedNumberFormatter" },
	{ Name = "DurationTextBinding", W_Link = "ScriptObject_DurationTextBinding" },
	{ Name = "HousingCatalogSearcher", W_Link = "ScriptObject_HousingCatalogSearcher" },
	{ Name = "HousingFixturePointFrame", W_Link = "ScriptObject_HousingFixturePointFrame" },
	{ Name = "HousingLayoutPinFrame", W_Link = "ScriptObject_HousingLayoutPinFrame" },
	{ Name = "LuaColorCurveObject", W_Alias = "ColorCurve", W_Replace = "ColorCurveObject", W_Link = "ScriptObject_ColorCurveObject" },
	{ Name = "LuaCurveObject", W_Alias = "Curve", W_Replace = "CurveObject", W_Link = "ScriptObject_CurveObject" },
	{ Name = "LuaCurveObjectBase", W_Replace = "CurveObjectBase", W_Link = "ScriptObject_CurveObjectBase" },
	{ Name = "LuaDurationClock",  W_Replace = "DurationClock", W_Link = "ScriptObject_DurationClock" },
	{ Name = "LuaDurationManualClock", W_Replace = "DurationManualClock", W_Link = "ScriptObject_DurationManualClock" },
	{ Name = "LuaDurationObject", W_Replace = "DurationObject", W_Link = "ScriptObject_DurationObject" },
	{ Name = "LuaLocaleContext", W_Link = "ScriptObject_LocaleContext" },
	{ Name = "NumericFormatter", W_Link = "ScriptObject_NumericFormatter" },
	{ Name = "NumericRuleFormatter", W_Link = "ScriptObject_NumericRuleFormatter" },
	{ Name = "SecondsFormatter", W_Link = "ScriptObject_SecondsFormatter" },
	{ Name = "TimedSignalMap", W_Link = "ScriptObject_TimedSignalMap " },
	{ Name = "UnitHealPredictionCalculator", W_Link = "ScriptObject_UnitHealPredictionCalculator" },
	-- types
	{ Name = "AnimationDataEnum", Type = {"number"} },
	{ Name = "ArtifactTiers", Type = {"number"} },
	{ Name = "AuraFilters", Type = {"string"}, W_Link = "API_types/AuraFilters" },
	{ Name = "BigInteger", Type = {"number"} }, -- in RecruitingClubInfo.lastUpdatedTime (unix time) -- /dump C_ClubFinder.GetRecruitingClubInfoFromFinderGUID(C_ClubFinder.ReturnMatchingGuildList()[1].clubFinderGUID)
	{ Name = "BigUInteger", Type = {"number"} },
	{ Name = "CalendarEventID", Type = {"number"} }, -- (used to be a string according to previous docs?)
	{ Name = "ChatType", Type = {"string"} }, -- transcluded as a table
	{ Name = "ClickButton", Type = {"string"}, Description = {"AnyUp", "AnyDown", "LeftButtonUp", "LeftButtonDown", "RightButtonUp", "RightButtonDown", "MiddleButtonUp", "MiddleButtonDown", "Button4Up", "Button4Down", "Button5Up", "Button5Down"} },
	{ Name = "ClubId", Type = {"number"} }, -- tested from discord message edits to be a number
	{ Name = "ClubInvitationId", Type = {"string"} },
	{ Name = "ClubMemberOpaqueId", Type = {"number"} },
	{ Name = "ClubStreamId", Type = {"number"} }, -- tested from discord message edits to be a number
	{ Name = "ConnectionIptype", Type = {"number"}, Description = {"1=IPv4", "2=IPv6"} },
	{ Name = "ConnectionProtocol", Type = {"number"}, Description = {"1=TCP, 2=UDP"} },
	{ Name = "DiscordID", Type = {"string"} },
	{ Name = "DiscordMemberOpaqueID", Type = {"string"} },
	{ Name = "DurationSecondsDouble", Type = {"number"} },
	{ Name = "EncounterTimelineEventID", Type = {"number"} },
	{ Name = "FileAsset", Type = {"string"} }, -- texture path
	{ Name = "fileID", Type = {"number"}, W_Link = "FileDataID" },
	{ Name = "FontAlphabet", Type = {"string"}, Description = {"roman", "korean", "simplifiedchinese", "traditionalchinese", "russian"} },
	{ Name = "FontAsset", Type = {"string"} }, -- path to font file
	{ Name = "FrameTime", Type = {"number"} },
	{ Name = "GarrisonFollower", Type = {"string"} },
	{ Name = "HTMLTextType", Type = {"string"} },
	{ Name = "IDOrLink", Type = {"number", "string"} },
	{ Name = "InventorySlots", Type = {"number"}, W_Link = "InventorySlotID" },
	{ Name = "ItemInfo", Type = {"number", "string"}, W_Link = "API_types/ItemInfo" }, -- item id, link, name
	{ Name = "kstringAuroraName", Type = {"string"}, W_Link = "Kstring" },
	{ Name = "kstringClubMessage", Type = {"string"}, W_Link = "Kstring" },
	{ Name = "KStringDiscordUserName", Type = {"string"}, W_Link = "Kstring" },
	{ Name = "kstringLfgListApplicant", Type = {"string"}, W_Link = "Kstring" },
	{ Name = "kstringLfgListChat", Type = {"string"}, W_Link = "Kstring" },
	{ Name = "kstringLfgListSearch", Type = {"string"}, W_Link = "Kstring" },
	{ Name = "LuaCurveEvaluatedResult", W_Replace = "CurveEvaluatedResult", Type = {"number", "colorRGBA"}, W_Link = "API_types/CurveEvaluatedResult" },
	{ Name = "luaFunction", W_Replace = "function" },
	{ Name = "LuaFunctionReference", Type = {"function"} },
	{ Name = "luaIndex", Type = {"number"} },
	{ Name = "LuaInventorySlot", Type = {"number"}, W_Link = "InventorySlotID" },
	{ Name = "LuaValueReference", Type = {"any"} },
	{ Name = "LuaValueVariant", Type = {"any"} },
	{ Name = "Milliseconds", Type = {"number"} },
	{ Name = "ModelAsset", Type = {"string"} },
	{ Name = "mouseButton", Type = {"string"}, Description = {"LeftButton", "RightButton", "MiddleButton", "Button4", "Button5"} },
	{ Name = "MouseButton", Type = {"string"}, Description = {"LeftButton", "RightButton", "MiddleButton", "Button4", "Button5"} },
	{ Name = "normalizedValue", Type = {"number"} }, -- [0.0 - 1.0]
	{ Name = "NotificationDbId", Type = {"string"} },
	{ Name = "PlayerGUID", Type = {"string"} },
	{ Name = "QuestObjectiveType", Type = {"number"} },
	{ Name = "RecruitAcceptanceID", Type = {"string"} },
	{ Name = "ScriptTypeName", Type = {"string"} }, -- OnShow, OnEvent, etc
	{ Name = "Seconds", Type = {"number"} },
	{ Name = "SingleColorValue", Type = {"number"} }, -- [0.0 - 1.0], used mainly for alpha
	{ Name = "size", Type = {"number"} }, -- only used for Texture:GetNumMaskTextures
	{ Name = "SoundHandle", Type = {"number"} },
	{ Name = "SpellIdentifier", Type = {"number", "string"}, W_Link = "API_types/SpellIdentifier" },
	{ Name = "StoreError", Type = {"number"} },
	{ Name = "stringView", Type = {"string"} },
	{ Name = "TextureAsset", Type = {"Texture", "fileID", "string"} },
	{ Name = "TextureAssetDisk", Type = {"string", "fileID"} },
	{ Name = "textureAtlas", Type = {"string"}, W_Link = "AtlasID" }, -- texture atlas
	{ Name = "textureKit", Type = {"string"} }, -- W_Link = "dbc:UiTextureKit" }, -- (what happened to textureKitID as a number?)
	{ Name = "time_t", Type = {"number"} }, -- time in seconds
	{ Name = "uiAddon", Type = {"string", "number"}, W_Link = "API_types/uiAddon" }, -- addon name, index
	{ Name = "uiFontHeight", Type = {"number"} }, -- font height
	{ Name = "UISoundSubType", Type = {"string"} },
	{ Name = "uiUnit", Type = {"number"} }, -- user interface units
	{ Name = "UnitCastBarID", Type = {"number"} },
	{ Name = "UnitToken", Type = {"string"}, W_Link = "UnitToken" },
	{ Name = "UnitTokenType", Type = {"string"}, W_Link = "UnitToken" },
	{ Name = "UnitTokenNamePlate", Type = {"string"}, W_Link = "UnitToken" },
	{ Name = "UnitTokenPvPRestrictedForAddOns", Type = {"string"}, W_Link = "UnitToken" },
	{ Name = "UnitTokenRestrictedForAddOns", Type = {"string"}, W_Link = "UnitToken" },
	{ Name = "UnitTokenVariant", Type = {"string"}, W_Link = "UnitToken" },
	{ Name = "VoiceChatID", Type = {"number"} },
	{ Name = "WeeklyRewardItemDBID", Type = {"string"} }, -- in WeeklyRewardActivityRewardInfo -- /dump C_WeeklyRewards.GetActivities()[1].rewards
	{ Name = "WOWGUID", Type = {"string"}, W_Link = "GUID" },
	{ Name = "WOWMONEY", Type = {"number"}, Description = {"Amount in copper"} },
	-- callbacks
	{ Name = "CraftingOrderRequestCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "CraftingOrderRequestMyOrdersCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "EventCallbackType", Type = {"function", "FunctionContainer"} },
	{ Name = "FixturePointUpdatedCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "FrameEventCallbackType", Type = {"function", "FunctionContainer"} },
	{ Name = "GetTitleIconTextureCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "HousingCatalogSearchResultsUpdatedCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "InputCommandCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "MacroExecuteLineCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "PendingPingOffScreenCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "PingCooldownStartedCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "PingPinFrameAddedCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "PingPinFrameRemovedCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "PingPinFrameScreenClampStateUpdatedCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "PingRadialWheelCreatedCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "PinUpdatedCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "SendMacroPingCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "TickerCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "TimedSignalMapCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "TimerCallback", Type = {"function", "FunctionContainer"} },
	{ Name = "TogglePingListenerCallback", Type = {"function", "FunctionContainer"} },
	-- mixins
	{ Name = "AzeriteEmpoweredItemLocation", Mixin = "ItemLocationMixin", W_Link = "ItemLocationMixin" },
	{ Name = "AzeriteItemLocation", Mixin = "ItemLocationMixin", W_Link = "ItemLocationMixin" },
	{ Name = "colorRGB", Mixin = "ColorMixin", W_Link = "ColorMixin" },
	{ Name = "colorRGBA", Mixin = "ColorMixin", W_Link = "ColorMixin" },
	{ Name = "EmptiableItemLocation", Mixin = "ItemLocationMixin", W_Link = "ItemLocationMixin" },
	{ Name = "ItemLocation", Mixin = "ItemLocationMixin", W_Link = "ItemLocationMixin" },
	{ Name = "ItemTransmogInfo", Mixin = "ItemTransmogInfoMixin", W_Link = "ItemTransmogInfoMixin" },
	{ Name = "PlayerLocation", Mixin = "PlayerLocationMixin", W_Link = "PlayerLocationMixin" },
	{ Name = "ReportInfo", Mixin = "ReportInfoMixin", W_Link = "ReportInfoMixin" },
	{ Name = "TransmogLocation", Mixin = "TransmogLocationMixin", W_Link = "TransmogLocationMixin" },
	-- { Name = "TransmogPendingInfo", Mixin = "TransmogPendingInfoMixin", W_Link = "TransmogPendingInfoMixin" }, -- removed
	{ Name = "vector2", Mixin = "Vector2DMixin", W_Link = "Vector2DMixin" },
	{ Name = "vector3", Mixin = "Vector3DMixin", W_Link = "Vector3DMixin" },
	-- framexml mixins
	{ Name = "NamePlateDriverMixin", W_Link = "NamePlateDriverMixin" },
	{ Name = "NamePlateUnitFrameMixin", W_Link = "NamePlateUnitFrameMixin" },
	-- custom
	{ Name = "FunctionContainer", Type = {"userdata"}, W_Link = "API_types/FunctionContainer" }, -- custom type
	{ Name = "TickerCallback", Type = {"function", "FunctionContainer"} }, -- updated type
	{ Name = "TimerCallback", Type = {"function", "FunctionContainer"} }, -- updated type
	{ Name = "UiMapPoint", W_Link = "UiMapPoint" },
	{ Name = "Enum.InventoryType", W_Link = "Enum.InventoryType", NoTransclude = true },
	{ Name = "Enum.ItemCreationContext", W_Link = "Enum.ItemCreationContext", NoTransclude = true },
	{ Name = "Enum.ItemQuality", W_Link = "Enum.ItemQuality", NoTransclude = true },
	{ Name = "Enum.PowerType", W_Link = "Enum.PowerType", NoTransclude = true },
	{ Name = "Enum.RafLinkType", W_Link = "Enum.RafLinkType", NoTransclude = true },
	{ Name = "Enum.CovenantType", W_Link = "Enum.CovenantType", NoTransclude = true }, -- seems to be just covenantID in docs
	{ Name = "Enum.TransmogCollectionType", W_Link = "Enum.TransmogCollectionType" }, -- it depends
	-- { Name = "Enum.UnitTokenType", W_Link = "Enum.UnitTokenType", NoTransclude = true },

	-- lists
	{ Name = "uiRect", Type = {"list"}, Description = {"left", "bottom", "width", "height"} },
}

return data
