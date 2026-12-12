local scenario = ...
function debugstack()
    return "Interface/AddOns/Orbit_Portal/Libs/LibOrbitUI-1.0/Rendering/TooltipClick.lua:1"
end
function CreateSimpleTextureMarkup(path)
    return path
end
SHIFT_KEY_TEXT = "Shift"
local scannerIdentities = {
    scanner_human_mage = { class = "MAGE", race = "Human" },
    scanner_draenei_mage = { class = "MAGE", race = "Draenei" },
    scanner_lightforged_draenei = { class = "PALADIN", race = "LightforgedDraenei" },
    scanner_nightelf_druid = { class = "DRUID", race = "NightElf" },
    scanner_gnome_rogue = { class = "ROGUE", race = "Gnome" },
    scanner_engineer = { class = "MAGE", race = "Human" },
}
local scannerIdentity = scannerIdentities[scenario] or scannerIdentities.scanner_human_mage
addon, frames, timers, errors, messages, eventCallbacks = {}, {}, {}, {}, {}, {}
combat, encounter, now, mapRequests, frameCreations, fadeRegistrations = false, false, 10, 0, 0, 0
portalScannerTest = {
    equippedItems = {},
    itemCounts = {},
    knownSpells = {},
    ownedToys = {},
    usableToys = {},
}
table.freeze = function(value)
    return value
end
function CopyTable(source)
    local result = {}
    for key, value in pairs(source) do
        result[key] = type(value) == "table" and CopyTable(value) or value
    end
    return result
end
function wipe(value)
    for key in pairs(value) do
        value[key] = nil
    end
    return value
end
function Mixin(target, source)
    for key, value in pairs(source) do
        target[key] = value
    end
    return target
end
local function Pack(...)
    return { n = select("#", ...), ... }
end
function hooksecurefunc(target, method, callback)
    if type(target) == "string" then
        target, method, callback = _G, target, method
    end
    local original = target[method]
    assert(type(original) == "function", "hooksecurefunc: missing function " .. tostring(method))
    assert(type(callback) == "function", "hooksecurefunc: missing callback")
    target[method] = function(...)
        local results = Pack(original(...))
        callback(...)
        return unpack(results, 1, results.n)
    end
end
function issecretvalue(value)
    return value == "SECRET"
end
function InCombatLockdown()
    return combat
end
function GetPhysicalScreenSize()
    return 1920, 1080
end
function CreateColor(r, g, b, a)
    return {
        r = r,
        g = g,
        b = b,
        a = a,
        GetRGB = function(self)
            return self.r, self.g, self.b
        end,
    }
end
NORMAL_FONT_COLOR = CreateColor(1, 0.82, 0)
function GetScreenWidth()
    return 1365
end
function GetScreenHeight()
    return 768
end
function GetLocale()
    return "enUS"
end
function GetBuildInfo()
    return "12.1.0", "69933", "Sep 27 2026", 120100
end
function GetCursorPosition()
    return 0, 0
end
function GetMouseFoci()
    return {}
end
function GetCurrentKeyBoardFocus()
    return nil
end
function IsShiftKeyDown()
    return false
end
function GetTime()
    return now
end
function UnitClass()
    return scannerIdentity.class, scannerIdentity.class
end
function UnitRace()
    return scannerIdentity.race, scannerIdentity.race
end
function UnitFactionGroup()
    return "Alliance"
end
function UnitHasVehicleUI()
    return false
end
function PlaySoundFile() end
function print(message)
    messages[#messages + 1] = message
end
function geterrorhandler()
    return function(err)
        errors[#errors + 1] = err
    end
end
STANDARD_TEXT_FONT = "FixtureFont"
SlashCmdList, UISpecialFrames = {}, {}
C_InstanceEncounter = {
    IsEncounterInProgress = function()
        return encounter
    end,
}
C_PetBattles = {
    IsInBattle = function()
        return false
    end,
}
C_MythicPlus = {
    RequestMapInfo = function()
        mapRequests = mapRequests + 1
    end,
    RequestCurrentAffixes = function() end,
    GetSeasonBestAffixScoreInfoForMap = function()
        return {}, 123
    end,
    GetSeasonBestForMap = function()
        return { level = 10, durationSec = 1200 }
    end,
}
C_Container = {
    GetItemCooldown = function()
        return 0, 0
    end,
}
C_Item = {
    GetItemCount = function(itemID)
        return portalScannerTest.itemCounts[itemID] or 0
    end,
    GetItemInfo = function(itemID)
        return "Fixture Item " .. itemID
    end,
    GetItemInfoInstant = function(itemID)
        return itemID, nil, nil, nil, 134400
    end,
    IsEquippedItem = function(itemID)
        return portalScannerTest.equippedItems[itemID] == true
    end,
}
C_Spell = {
    GetSpellCooldown = function()
        return { startTime = 0, duration = 0 }
    end,
    GetSpellInfo = function(spellID)
        return { name = "Fixture Spell " .. spellID, iconID = 134400 }
    end,
}
C_SpellBook = {
    IsSpellKnown = function(spellID)
        return portalScannerTest.knownSpells[spellID] == true
    end,
}
C_ToyBox = {
    IsToyUsable = function(itemID)
        return portalScannerTest.usableToys[itemID] == true
    end,
}
C_Texture = {
    GetAtlasInfo = function(name)
        if scenario ~= "noatlas" and name == "housing-basic-container" then
            return { width = 1, height = 1 }
        end
        return nil
    end,
}
function PlayerHasToy(itemID)
    return portalScannerTest.ownedToys[itemID] == true
end
function GetProfessions()
    return nil, nil, nil, nil, nil
end
function GetProfessionInfo()
    return nil
end
EventRegistry = {}
function EventRegistry:RegisterCallback(event, callback, owner)
    eventCallbacks[event] = eventCallbacks[event] or {}
    eventCallbacks[event][owner] = callback
end
function EventRegistry:UnregisterCallback(event, owner)
    if eventCallbacks[event] then
        eventCallbacks[event][owner] = nil
    end
end
function EventRegistry:TriggerEvent(event)
    for owner, callback in pairs(eventCallbacks[event] or {}) do
        callback(owner)
    end
end
C_Timer = {}
function C_Timer.NewTimer(delay, callback)
    local timer = { callback = callback, delay = delay }
    function timer:Cancel()
        self.cancelled = true
    end
    timers[#timers + 1] = timer
    return timer
end
function C_Timer.NewTicker(delay, callback)
    local timer = C_Timer.NewTimer(delay, callback)
    timer.ticker = true
    return timer
end
function FlushTimers()
    local count = #timers
    for i = 1, count do
        local timer = timers[i]
        if not timer.cancelled and not timer.ticker then
            timer.cancelled = true
            timer.callback()
        end
    end
    for _, frame in ipairs(frames) do
        if frame.shown and frame.scripts.OnUpdate then
            frame.scripts.OnUpdate(frame, 0.01)
        end
    end
    assert(#errors <= (allowedErrors or 0), errors[1])
end
function Emit(event, ...)
    for _, frame in ipairs(frames) do
        if frame.events[event] and frame.scripts.OnEvent then
            frame.scripts.OnEvent(frame, event, ...)
        end
    end
    assert(#errors <= (allowedErrors or 0), errors[1])
end
local Frame = {}
function Frame:IsProtected()
    return self.protected
        or (self.kind ~= "Texture" and self.kind ~= "FontString" and self.parent and self.parent:IsProtected())
end
local function CheckProtected(frame)
    assert(not (combat and frame:IsProtected()), "protected mutation: " .. (frame.name or frame.kind))
end
function Frame:SetScript(name, callback)
    self.scripts[name] = callback
end
function Frame:GetScript(name)
    return self.scripts[name]
end
function Frame:HookScript(name, callback)
    local old = self.scripts[name]
    self.scripts[name] = function(...)
        if old then
            old(...)
        end
        callback(...)
    end
end
function Frame:RegisterEvent(event)
    self.events[event] = true
end
function Frame:UnregisterEvent(event)
    self.events[event] = nil
end
function Frame:UnregisterAllEvents()
    wipe(self.events)
end
function Frame:SetSize(width, height)
    CheckProtected(self)
    self.width, self.height = width, height
end
function Frame:SetWidth(width)
    CheckProtected(self)
    self.width = width
end
function Frame:SetHeight(height)
    CheckProtected(self)
    self.height = height
end
function Frame:GetSize()
    return self.width, self.height
end
function Frame:GetWidth()
    return self.width
end
function Frame:GetHeight()
    return self.height
end
function Frame:GetLeft()
    return self.left
end
function Frame:GetBottom()
    return self.bottom
end
function Frame:GetRight()
    return self.left + self.width
end
function Frame:GetTop()
    return self.bottom + self.height
end
function Frame:GetRect()
    return self.left, self.bottom, self.width, self.height
end
function Frame:GetCenter()
    return self.left + self.width / 2, self.bottom + self.height / 2
end
function Frame:GetEffectiveScale()
    return self.scale or 1
end
function Frame:SetScale(value)
    CheckProtected(self)
    self.scale = value
end
function Frame:GetParent()
    return self.parent
end
function Frame:SetParent(value)
    CheckProtected(self)
    self.parent = value
end
function Frame:ClearAllPoints()
    CheckProtected(self)
    self.point = nil
end
function Frame:SetPoint(point, relative, relativePoint, x, y)
    CheckProtected(self)
    self.point = { point, relative, relativePoint, x, y }
    self.left, self.bottom = x or 0, y or 0
end
function Frame:SetAllPoints(relative)
    CheckProtected(self)
    self.relative = relative
end
function Frame:GetNumPoints()
    return 1
end
function Frame:GetPoint()
    return unpack(self.point or { "CENTER", UIParent, "CENTER", 0, 0 })
end
function Frame:Show()
    CheckProtected(self)
    local changed = not self.shown
    self.shown = true
    if changed and self.scripts.OnShow then
        self.scripts.OnShow(self)
    end
end
function Frame:Hide()
    CheckProtected(self)
    local changed = self.shown
    self.shown = false
    if changed and self.scripts.OnHide then
        self.scripts.OnHide(self)
    end
end
function Frame:SetShown(shown)
    if shown then
        self:Show()
    else
        self:Hide()
    end
end
function Frame:IsShown()
    return self.shown
end
function Frame:IsVisible()
    return self.shown and (not self.parent or self.parent:IsVisible())
end
function Frame:SetAlpha(value)
    self.alpha = value
end
function Frame:GetAlpha()
    return self.alpha
end
function Frame:SetFrameLevel(value)
    CheckProtected(self)
    self.level = value
end
function Frame:GetFrameLevel()
    return self.level
end
function Frame:SetFrameStrata(value)
    CheckProtected(self)
    self.strata = value
end
function Frame:GetFrameStrata()
    return self.strata
end
function Frame:Raise()
    CheckProtected(self)
    self.raised = true
end
function Frame:Lower()
    CheckProtected(self)
    self.raised = false
end
function Frame:SetAttribute(key, value)
    CheckProtected(self)
    self.attributes[key] = value
end
function Frame:GetAttribute(key)
    return self.attributes[key]
end
function Frame:EnableMouse(value)
    CheckProtected(self)
    self.mouse = value
end
function Frame:SetPropagateMouseClicks(value)
    self.propagateMouseClicks = value
end
function Frame:EnableKeyboard(value)
    assert(not combat)
    self.keyboard = value
end
function Frame:SetPropagateKeyboardInput(value)
    assert(not combat)
    self.propagate = value
end
function Frame:IsMouseOver()
    return false
end
function Frame:StartMoving()
    CheckProtected(self)
    self.moving = true
end
function Frame:StopMovingOrSizing()
    CheckProtected(self)
    self.moving = false
end
function Frame:ShowSelected()
    self.selected = true
    self:Show()
end
function Frame:ShowHighlighted()
    self.selected = false
    self:Show()
end
function Frame:SetText(value)
    self.textValue = value
end
function Frame:GetText()
    return self.textValue
end
function Frame:GetStringWidth()
    return #(self.textValue or "") * 6
end
function Frame:GetStringHeight()
    return 14
end
function Frame:SetColorTexture(...)
    self.color = { ... }
end
function Frame:SetGradient(...)
    self.gradient = { ... }
end
function Frame:SetHorizontalScroll(value)
    self.horizontalScroll = value
end
function Frame:GetHorizontalScroll()
    return self.horizontalScroll or 0
end
function Frame:GetHorizontalScrollRange()
    return 0
end
function Frame:SetFont(path, size, flags)
    self.font = { path, size, flags }
end
function Frame:GetFont()
    return unpack(self.font or { STANDARD_TEXT_FONT, 12, "" })
end
function Frame:SetFontObject(font)
    self.font = type(font) == "table" and font.font or nil
end
function Frame:GetFontString()
    if not self.fontString then
        self.fontString = self:CreateFontString()
    end
    return self.fontString
end
function Frame:GetObjectType()
    return self.kind
end
function Frame:IsObjectType(kind)
    return self.kind == kind
end
function Frame:GetRegions()
    return unpack(self.regions)
end
function Frame:CreateTexture()
    local region = CreateFrame("Texture", nil, self)
    self.regions[#self.regions + 1] = region
    return region
end
function Frame:CreateMaskTexture()
    local region = self:CreateTexture()
    region.kind = "MaskTexture"
    return region
end
function Frame:CreateFontString()
    local region = CreateFrame("FontString", nil, self)
    self.regions[#self.regions + 1] = region
    return region
end
function Frame:CreateAnimationGroup()
    return CreateFrame("AnimationGroup")
end
function Frame:CreateAnimation()
    return CreateFrame("Animation")
end
function Frame:Play()
    self.playing = true
end
function Frame:Stop()
    self.playing = false
end
function Frame:IsPlaying()
    return self.playing
end
function Frame:GetCheckedTexture()
    if not self.checkedTexture then
        self.checkedTexture = self:CreateTexture()
    end
    return self.checkedTexture
end
function Frame:SetChecked(value)
    self.checked = value
end
function Frame:GetChecked()
    return self.checked
end
function Frame:Enable()
    self.enabled = true
end
function Frame:Disable()
    self.enabled = false
end
function Frame:SetEnabled(value)
    self.enabled = value
end
function Frame:RegisterCallback(event, callback, owner)
    self.callbacks[owner] = callback
end
function Frame:UnregisterCallback(event, owner)
    self.callbacks[owner] = nil
end
function Frame:Init(value)
    self.value = value
    for owner, callback in pairs(self.callbacks) do
        callback(owner, value)
    end
end
function Frame:GetValue()
    return self.value
end
function Frame:GetVerticalScroll()
    return 0
end
function Frame:GetVerticalScrollRange()
    return 0
end
for _, name in ipairs({
    "SetClampedToScreen",
    "SetToplevel",
    "SetMovable",
    "SetClampRectInsets",
    "SetHitRectInsets",
    "RegisterForDrag",
    "RegisterForClicks",
    "SetIgnoreParentAlpha",
    "SetTexture",
    "SetVertexColor",
    "SetBlendMode",
    "SetAtlas",
    "SetTexCoord",
    "SetDesaturated",
    "SetDrawSwipe",
    "SetSwipeColor",
    "SetDrawEdge",
    "SetUseCircularEdge",
    "SetDrawBling",
    "SetCooldown",
    "Clear",
    "SetDuration",
    "SetOrder",
    "SetFromAlpha",
    "SetStartDelay",
    "SetToFinalAlpha",
    "SetOffset",
    "SetTextColor",
    "SetJustifyH",
    "SetShadowOffset",
    "SetShadowColor",
    "SetSnapToPixelGrid",
    "SetTexelSnappingBias",
    "SetOwner",
    "AddLine",
    "AddDoubleLine",
    "SetScrollChild",
    "SetHideIfUnscrollable",
    "SetCheckedTexture",
    "SetVerticalScroll",
    "SetClipsChildren",
    "SetWordWrap",
    "SetNonSpaceWrap",
}) do
    Frame[name] = function() end
end
function Frame:SetAtlas(value)
    self.atlas = value
end
function Frame:EnableMouseWheel(value)
    self.mouseWheel = value
end
function Frame:IsMouseWheelEnabled()
    return self.mouseWheel == true
end
function Frame:AddMaskTexture()
    assert(self.kind == "Texture", "AddMaskTexture exists only on Texture, not " .. tostring(self.kind))
end
function Frame:SetHideCountdownNumbers(value)
    self.hideCountdownNumbers = value
end
function Frame:GetHideCountdownNumbers()
    return self.hideCountdownNumbers == true
end
function Frame:SetToAlpha(value)
    self.toAlpha = value
end
function Frame:GetToAlpha()
    return self.toAlpha
end
function Frame:SetJustifyH(value)
    self.justifyH = value
end
function Frame:GetJustifyH()
    return self.justifyH or "CENTER"
end
function CreateFrame(kind, name, parent, template)
    assert(not name or not _G[name], "duplicate named frame: " .. tostring(name))
    local frame = Mixin({
        kind = kind,
        name = name,
        parent = parent,
        template = template,
        width = 100,
        height = 100,
        left = 0,
        bottom = 0,
        level = 1,
        strata = parent and parent:GetFrameStrata() or "MEDIUM",
        propagate = template == "InsecureKeyboardInputPropagatorTemplate",
        propagateMouseClicks = template == "InsecureMouseClicksPropagatorTemplate",
        alpha = 1,
        shown = true,
        scripts = {},
        events = {},
        regions = {},
        attributes = {},
        callbacks = {},
        protected = template == "SecureActionButtonTemplate" or template == "SecureHandlerStateTemplate",
    }, Frame)
    frames[#frames + 1] = frame
    if name then
        _G[name] = frame
    end
    if name == "OrbitPortalFrame" then
        frameCreations = frameCreations + 1
    end
    if template == "CooldownFrameTemplate" then
        frame:CreateFontString()
    end
    if template == "ScrollFrameTemplate" then
        frame.ScrollBar = CreateFrame("Frame", nil, frame)
    end
    if template == "EditModeSystemSelectionTemplate" then
        parent.Selection = frame
    end
    if template == "EditModeSettingSliderTemplate" then
        frame.Label = frame:CreateFontString()
        frame.Slider = CreateFrame("Frame", nil, frame)
        frame.Slider.Slider = CreateFrame("Frame", nil, frame.Slider)
    end
    if template == "EditModeSettingCheckboxTemplate" then
        frame.Label = frame:CreateFontString()
        frame.Label:SetJustifyH("LEFT")
        frame.Button = CreateFrame("CheckButton", nil, frame)
    end
    return frame
end
function CreateFont(name)
    return CreateFrame("FontString", name)
end
function RunNextFrame(callback)
    C_Timer.NewTimer(0, callback)
end
function C_Timer.After(delay, callback)
    C_Timer.NewTimer(delay, callback)
end
function RegisterStateDriver(frame, attribute, condition)
    CheckProtected(frame)
    frame.driver = condition
    frame.shown = condition ~= "hide"
end
function SetCombat(value)
    combat = value
    if value then
        for _, frame in ipairs(frames) do
            if frame.driver then
                frame.shown = false
            end
        end
        Emit("PLAYER_REGEN_DISABLED")
    else
        Emit("PLAYER_REGEN_ENABLED")
    end
end
UIParent = CreateFrame("Frame", "UIParent")
UIParent:SetSize(1365, 768)
EditModeManagerFrame = CreateFrame("Frame", "EditModeManagerFrame")
function EditModeManagerFrame:IsEditModeActive()
    return self.active
end
function EditModeManagerFrame:IsEditModeLocked()
    return self.locked
end
function EditModeManagerFrame:CanEnterEditMode()
    return not combat and not encounter
end
function ShowUIPanel(frame)
    frame.active = true
    frame:Show()
    EventRegistry:TriggerEvent("EditMode.Enter")
end
function securecall(name, ...)
    return _G[name](...)
end
Settings = {
    RegisterCanvasLayoutCategory = function(panel, name)
        return { panel = panel, name = name }
    end,
    RegisterAddOnCategory = function(category)
        settingsCategory = category
    end,
}
if scenario == "disabled" then
    OrbitPortalDB = { version = 1, profiles = { default = { settings = { Enabled = false } } } }
elseif scenario == "blocked" then
    combat = true
elseif scenario == "future" then
    OrbitPortalDB = { version = 100, marker = "untouched" }
elseif scenario == "corrupt" then
    OrbitPortalDB =
        { version = 1, profiles = { default = { settings = { Position = "bad", MaxVisible = "bad", IconSize = 0 } } } }
end
if scenario == "legacy" then
    hostSettings, hostCallbacks, hostEnabled = {}, nil, true
    local hostValues = {}
    local Engine = {
        CanvasMode = { ComponentCatalog = { RegisterDeclared = function() end } },
        ComponentPlacement = {},
        FrameOrientation = {
            DetectOrientation = function()
                return "LEFT"
            end,
            RegisterCallback = function() end,
        },
        FramePersistence = { AttachSettingsListener = function() end, RestorePosition = function() end },
        PositionUtils = { ApplyTextPosition = function() end },
        OverrideUtils = {
            ApplyFontOverrides = function() end,
            ApplyOverrides = function() end,
            ApplyTextColor = function(region, overrides)
                region.hostTextColorOverrides = overrides
                return true
            end,
        },
        EditMode = {
            RegisterCallbacks = function(_, callbacks, owner, lifecycleOwner)
                hostCallbacks = callbacks
                assert(lifecycleOwner == addon.Portal)
            end,
            UnregisterCallbacks = function()
                hostCallbacks = nil
            end,
            TryEnter = function()
                hostEntry = true
            end,
        },
        SchemaBuilder = {
            SetTabRefreshCallback = function() end,
            AddSettingsTabs = function(_, schema, dialog, labels)
                local selected
                for _, label in ipairs(labels) do
                    if label == dialog.orbitCurrentTab then
                        selected = label
                    end
                end
                dialog.orbitCurrentTab = selected or labels[1]
                if #labels > 1 then
                    table.insert(schema.controls, { type = "tabs", tabs = labels, activeTab = dialog.orbitCurrentTab })
                end
                return dialog.orbitCurrentTab
            end,
        },
        Config = {
            Render = function(_, dialog, frame, plugin, schema)
                assert(#schema.controls > 0)
                hostSettings = schema
            end,
        },
    }
    Orbit = {
        Engine = Engine,
        Tooltip = CreateFrame("GameTooltip", "OrbitTooltip", UIParent, "GameTooltipTemplate"),
        TooltipHide = function()
            Orbit.Tooltip:Hide()
        end,
        ExternalUIHost = { legacyPluginVersion = 1 },
        Skin = {
            SetFontWithShadow = function(_, region, path, size, flags)
                region:SetFont(path, size, flags)
            end,
            SetCanvasBorderInset = function(_, frame, size)
                frame.hostCanvasBorderInset = size
            end,
        },
        OOCFadeMixin = {
            ApplyOOCFade = function()
                fadeRegistrations = fadeRegistrations + 1
            end,
        },
        OOCFadeService = {
            SetLifecycleHidden = function(_, frame, hidden)
                frame:SetAlpha(hidden and 0 or 1)
            end,
        },
        VisibilityEngine = {
            IsFrameMountedHidden = function()
                return false
            end,
        },
        VariantService = {
            CaptureContext = function(_, plugin, index)
                return { plugin = plugin, systemIndex = index }
            end,
            WriteSetting = function(_, plugin, index, key, value, context)
                assert(context.plugin == plugin and context.systemIndex == index, "a write left its captured context")
                plugin:SetSetting(index, key, value)
                return true
            end,
        },
        GetTheme = function()
            return nil
        end,
        Media = {
            Font = { OrbitSansChat = "Orbit UI Chat" },
            FetchFont = function(_, name)
                return name and ("Fixture\\" .. name) or nil
            end,
        },
        IsPluginEnabled = function()
            return hostEnabled
        end,
    }
    function Orbit:RegisterPlugin(name, system, options)
        local plugin =
            { name = name, system = system, defaults = options.defaults, liveToggle = options.liveToggle or false }
        function plugin:GetSetting(_, key)
            local value = hostValues[key]
            if value ~= nil then
                return value
            end
            return CopyTable(self.defaults)[key]
        end
        function plugin:SetSetting(_, key, value)
            hostValues[key] = value
        end
        function plugin:GetComponentPositions(index)
            return hostDraftPositions or self:GetSetting(index, "ComponentPositions") or {}
        end
        function plugin:IsComponentDisabled(key)
            for _, disabled in ipairs(hostDraftDisabled or self:GetSetting(1, "DisabledComponents") or {}) do
                if disabled == key then
                    return true
                end
            end
            return false
        end
        function plugin:RegisterStandardEvents() end
        function plugin:RegisterVisibilityEvents() end
        function plugin:IsProfileSuppressed()
            return hostSuppressed
        end
        return plugin
    end
    function Orbit:LiveTogglePlugin(_, enabled)
        hostEnabled = enabled
        if not addon.Portal.liveToggle then
            return
        end
        if enabled then
            addon.Portal:OnEnable()
        else
            addon.Portal:OnDisable()
        end
    end
elseif scenario == "oldhost" then
    Orbit = {
        Engine = {},
        RegisterPlugin = function()
            error("unmarked host must not register Portal")
        end,
    }
end
