-- LA_Config.lua
-- Slash-Befehle + ein minimalistisches Optionspanel.

local ADDON, ns = ...

local panel

----------------------------------------------------------------------
-- OPTIONSPANEL (rechts-klick auf Minimap-Button)
----------------------------------------------------------------------
local function makeCheck(parent, label, y, getter, setter)
    local cb = CreateFrame("CheckButton", nil, parent, "InterfaceOptionsCheckButtonTemplate")
    cb:SetPoint("TOPLEFT", 16, y)
    local fs = cb.Text or cb.text   -- Feldname unterscheidet sich je nach Client
    if type(fs) == "table" and fs.SetText then fs:SetText(label) end
    cb:SetChecked(getter())
    cb:SetScript("OnClick", function(self) setter(self:GetChecked()) end)
    return cb
end

function ns:BuildConfig()
    if panel then return end

    panel = CreateFrame("Frame", "LivingAzeroth_Config", UIParent, "BackdropTemplate")
    panel:SetSize(280, 360)
    panel:SetPoint("CENTER")
    panel:SetFrameStrata("DIALOG")
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", panel.StopMovingOrSizing)
    panel:Hide()

    if panel.SetBackdrop then
        panel:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true, tileSize = 32, edgeSize = 16,
            insets = { left = 5, right = 5, top = 5, bottom = 5 },
        })
    end

    local title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -14)
    title:SetText("Living Azeroth")

    local close = CreateFrame("Button", nil, panel, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)

    makeCheck(panel, "Anzeige sperren", -44,
        function() return ns.cfg.locked end,
        function(v) ns.cfg.locked = v end)

    makeCheck(panel, "Emotes", -72,
        function() return ns.cfg.emotesEnabled end,
        function(v) ns.cfg.emotesEnabled = v end)

    makeCheck(panel, "Soziales Netzwerk", -100,
        function() return ns.cfg.socialEnabled end,
        function(v) ns.cfg.socialEnabled = v end)

    makeCheck(panel, "Sound bei kritischem Zustand", -156,
        function() return ns.cfg.soundEnabled end,
        function(v) ns.cfg.soundEnabled = v end)

    makeCheck(panel, "Info in Item-Tooltips", -184,
        function() return ns.cfg.tooltipInfo end,
        function(v) ns.cfg.tooltipInfo = v end)

    -- Scale-Slider
    local slider = CreateFrame("Slider", "LivingAzeroth_ScaleSlider", panel, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", 20, -228)
    slider:SetWidth(220)
    slider:SetMinMaxValues(0.6, 1.8)
    slider:SetValueStep(0.05)
    slider:SetObeyStepOnDrag(true)
    slider:SetValue(ns.cfg.hudScale)
    local sn = slider:GetName()
    if _G[sn.."Low"]  then _G[sn.."Low"]:SetText("klein") end
    if _G[sn.."High"] then _G[sn.."High"]:SetText("groß") end
    if _G[sn.."Text"] then _G[sn.."Text"]:SetText("HUD-Größe") end
    slider:SetScript("OnValueChanged", function(self, val)
        ns.cfg.hudScale = val
        ns:ApplyHUDLayout()
    end)

    local hint = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    hint:SetPoint("BOTTOM", 0, 16)
    hint:SetWidth(250)
    hint:SetText("|cffaaaaaa/la für alle Befehle|r")
end

function ns:ToggleConfig()
    ns:BuildConfig()
    if panel:IsShown() then panel:Hide() else panel:Show() end
end

----------------------------------------------------------------------
-- SLASH-BEFEHLE
----------------------------------------------------------------------
local function handleSlash(msg)
    msg = (msg or ""):gsub("^%s+", ""):gsub("%s+$", "")
    local cmd, rest = msg:match("^(%S*)%s*(.-)$")
    cmd = (cmd or ""):lower()

    if cmd == "" or cmd == "menu" or cmd == "config" then
        ns:ToggleConfig()
    elseif cmd == "show" or cmd == "hide" or cmd == "toggle" then
        ns:ToggleHUD()
    elseif cmd == "lock" then
        ns.cfg.locked = true;  ns.Print("Anzeige gesperrt.")
    elseif cmd == "unlock" then
        ns.cfg.locked = false; ns.Print("Anzeige entsperrt. Zum Verschieben ziehen.")
    elseif cmd == "reset" then
        ns.cfg.hudPoint = { "CENTER", 0, 200 }
        ns.cfg.hudScale = 1.0
        ns:ApplyHUDLayout()
        ns.Print("Anzeige zurückgesetzt.")
    elseif cmd == "minimap" then
        ns:ToggleMinimapButton()
    elseif cmd == "emotes" then
        ns.cfg.emotesEnabled = not ns.cfg.emotesEnabled
        ns.Print("Emotes: " .. (ns.cfg.emotesEnabled and "an" or "aus"))
    elseif cmd == "presence" then
        ns:SetPresence(rest)
    elseif cmd == "commend" then
        ns:Commend(rest)
    elseif cmd == "who" then
        local list = ns:GetNearby()
        ns.Print(("Reisende in der Nähe: %d"):format(#list))
        for _, p in ipairs(list) do
            local flagTxt = ns:FlagsToText(p.flags)
            ns.Print(("  - %s (%s, %s%s)"):format(
                p.name, p.presence, p.condition, flagTxt and (", " .. flagTxt) or ""))
        end
    elseif cmd == "status" then
        local s = ns.state
        ns.Print(("Hunger %d | Durst %d | Müdigkeit %d | Moral %d (%s)")
            :format(ns.Round(s.hunger), ns.Round(s.thirst), ns.Round(s.fatigue),
                    ns.Round(s.morale), ns:GetMoraleWord()))
    elseif cmd == "wesen" or cmd == "traits" then
        if ns.ToggleTraitsWindow then ns:ToggleTraitsWindow() end
    elseif cmd == "tagebuch" or cmd == "diary" or cmd == "buch" then
        ns:ToggleDiary()
    elseif cmd == "chronik" or cmd == "chronicle" then
        if ns.PrintChronicle then ns:PrintChronicle() end
    elseif cmd == "fill" then
        -- Debug: alle Bedürfnisse auffüllen
        local s = ns.state
        s.hunger, s.thirst, s.fatigue = 100, 100, 100
        ns:RefreshNeedsUI()
        ns.Print("Bedürfnisse aufgefüllt (Debug).")
    elseif cmd == "bestiarium" or cmd == "bestiary" or cmd == "wesenbuch" then
        if rest == "reveal" or rest == "all" or rest == "test" then
            if ns.BestiaryRevealAll then ns:BestiaryRevealAll() end
        elseif rest == "reset" or rest == "wipe" or rest == "leeren" then
            if ns.BestiaryReset then ns:BestiaryReset() end
        end
        if ns.ToggleBestiary then ns:ToggleBestiary() end
    else
        ns.Print("Befehle: menu, tagebuch, bestiarium [reset], show/hide, lock, unlock, reset, minimap, effects, emotes, presence <typ>, commend <name>, who, status, chronik, fill")
    end
end

SLASH_LIVINGAZEROTH1 = "/la"
SLASH_LIVINGAZEROTH2 = "/livingazeroth"
SlashCmdList["LIVINGAZEROTH"] = handleSlash
