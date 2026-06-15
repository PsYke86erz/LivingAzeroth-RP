-- LA_Setup.lua
-- Einmaliges Einrichtungsfenster beim ersten Login: Persönlichkeit wählen und
-- den Körper festlegen (automatisch aus Rasse/Geschlecht oder manuell). Die
-- Werte werden danach dauerhaft gespeichert und nicht mehr abgefragt.

local ADDON, ns = ...
local L = ns.L

ns.PERSONALITIES = { "SOLO", "SOCIAL", "AMBITIOUS", "CALM", "ADVENTUROUS", "HELPFUL", "DISTRUSTFUL" }
local PKEY = { SOLO="P_SOLO", SOCIAL="P_SOCIAL", AMBITIOUS="P_AMBITIOUS", CALM="P_CALM",
               ADVENTUROUS="P_ADVENTUROUS", HELPFUL="P_HELPFUL", DISTRUSTFUL="P_DISTRUSTFUL" }

local frame
local chosenPersonality, chosenMode = "SOLO", "auto"
local pButtons = {}

local function highlightPersonality()
    for key, btn in pairs(pButtons) do
        if key == chosenPersonality then btn:LockHighlight() else btn:UnlockHighlight() end
    end
end

local function build()
    if frame then return frame end
    frame = CreateFrame("Frame", "LivingAzeroth_Setup", UIParent)
    frame:SetSize(360, 470)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("FULLSCREEN_DIALOG")
    frame:EnableMouse(true)
    frame:Hide()

    local bg = frame:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.05,0.05,0.07,0.96)
    for _, s in ipairs({ {"TOPLEFT","TOPRIGHT",0,1},{"BOTTOMLEFT","BOTTOMRIGHT",0,1},{"TOPLEFT","BOTTOMLEFT",1,0},{"TOPRIGHT","BOTTOMRIGHT",1,0} }) do
        local e = frame:CreateTexture(nil,"BORDER"); e:SetColorTexture(0.45,0.4,0.3,0.85)
        e:SetPoint(s[1]); e:SetPoint(s[2]); if s[4]==1 then e:SetHeight(1) else e:SetWidth(1) end
    end

    local title = frame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOP",0,-16); title:SetText(L.SETUP_TITLE)
    local intro = frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    intro:SetPoint("TOP",0,-40); intro:SetWidth(320); intro:SetText(L.SETUP_INTRO)

    -- Persönlichkeit
    local ph = frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
    ph:SetPoint("TOPLEFT",20,-78); ph:SetText(L.SETUP_PERSONALITY)
    local y = -98
    for i, key in ipairs(ns.PERSONALITIES) do
        local col = (i-1) % 2
        local b = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
        b:SetSize(150, 22)
        b:SetPoint("TOPLEFT", 20 + col*165, y - math.floor((i-1)/2)*26)
        b:SetText(L[PKEY[key]])
        b:SetScript("OnClick", function() chosenPersonality = key; highlightPersonality() end)
        pButtons[key] = b
    end

    -- Körper-Modus
    local bh = frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
    bh:SetPoint("TOPLEFT",20,-216); bh:SetText(L.SETUP_BODY)

    local autoBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    autoBtn:SetSize(150,24); autoBtn:SetPoint("TOPLEFT",20,-238); autoBtn:SetText(L.SETUP_AUTO)
    local manBtn = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    manBtn:SetSize(150,24); manBtn:SetPoint("TOPLEFT",185,-238); manBtn:SetText(L.SETUP_MANUAL)

    local heightLbl = frame:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    heightLbl:SetPoint("TOPLEFT",20,-276); heightLbl:SetText(L.SETUP_HEIGHT)
    local heightBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
    heightBox:SetSize(60,20); heightBox:SetPoint("TOPLEFT",160,-272); heightBox:SetAutoFocus(false); heightBox:SetNumeric(true)

    local weightLbl = frame:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    weightLbl:SetPoint("TOPLEFT",20,-302); weightLbl:SetText(L.SETUP_WEIGHT)
    local weightBox = CreateFrame("EditBox", nil, frame, "InputBoxTemplate")
    weightBox:SetSize(60,20); weightBox:SetPoint("TOPLEFT",160,-298); weightBox:SetAutoFocus(false); weightBox:SetNumeric(true)

    local function setMode(m)
        chosenMode = m
        if m == "auto" then autoBtn:LockHighlight(); manBtn:UnlockHighlight() else manBtn:LockHighlight(); autoBtn:UnlockHighlight() end
        local show = (m == "manual")
        heightLbl:SetShown(show); heightBox:SetShown(show)
        weightLbl:SetShown(show); weightBox:SetShown(show)
    end
    autoBtn:SetScript("OnClick", function() setMode("auto") end)
    manBtn:SetScript("OnClick", function() setMode("manual") end)

    local confirm = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    confirm:SetSize(160,28); confirm:SetPoint("BOTTOM",0,24); confirm:SetText(L.SETUP_CONFIRM)
    confirm:SetScript("OnClick", function()
        ns.state.personality = chosenPersonality
        if chosenMode == "manual" then
            ns:SetManualBody(heightBox:GetNumber(), weightBox:GetNumber())
        else
            ns:ApplyAutoBody()
        end
        frame:Hide()
        ns.Print(L.SETUP_DONE:format(ns:GetStature(), ns:GetHeight(), ns:GetWeight()))
        if ns.LogEvent then ns:LogEvent(L.EV_FIRST) end
    end)

    frame.setMode = setMode
    return frame
end

function ns:ShowSetup()
    build()
    highlightPersonality()
    frame.setMode("auto")
    frame:Show()
end

-- Beim Login: nur zeigen, wenn noch nicht eingerichtet.
function ns:MaybeShowSetup()
    if not ns.state.bodySetup then ns:ShowSetup() end
end

-- Liefert das lokalisierte Persönlichkeits-Wort (für Heartbeat/Tooltip).
function ns:GetPersonalityWord()
    local p = ns.state.personality
    if p and PKEY[p] then return ns.L[PKEY[p]] end
    return nil
end
