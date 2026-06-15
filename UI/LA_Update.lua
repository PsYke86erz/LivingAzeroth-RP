-- LA_Update.lua
-- Patch-Notes-Fenster: zeigt sich genau EINMAL pro neuer Version
-- (merkt sich die zuletzt gesehene Version account-weit) und listet die
-- Neuerungen. Enthält kopierbare Links zu Patreon und Discord.
--
-- HINWEIS: Links hier oben pflegen.

local ADDON, ns = ...
local L = ns.L
local PATREON = "https://www.patreon.com/c/PsYke86"
local DISCORD = "https://discord.gg/yHA6SKZPEv"

local frame

local function linkBox(parent, label, url, y)
    local cap = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    cap:SetPoint("TOPLEFT", 28, y)
    cap:SetText(label)
    local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    box:SetSize(250, 20)
    box:SetPoint("TOPLEFT", 96, y + 4)
    box:SetAutoFocus(false)
    box:SetText(url); box:SetCursorPosition(0)
    box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    -- gegen versehentliches Ändern: Text immer zurücksetzen
    box:SetScript("OnTextChanged", function(self)
        if self:GetText() ~= url then self:SetText(url); self:SetCursorPosition(0) end
    end)
    return box
end

local function build()
    if frame then return frame end
    frame = CreateFrame("Frame", "LivingAzeroth_Update", UIParent)
    frame:SetSize(400, 330)
    frame:SetPoint("CENTER", UIParent, "CENTER", 0, 120)
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    frame:SetClampedToScreen(true)
    frame:Hide()

    local bg = frame:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.05,0.05,0.07,0.96)
    for _, s in ipairs({ {"TOPLEFT","TOPRIGHT",1},{"BOTTOMLEFT","BOTTOMRIGHT",1},{"TOPLEFT","BOTTOMLEFT",0},{"TOPRIGHT","BOTTOMRIGHT",0} }) do
        local e = frame:CreateTexture(nil,"BORDER"); e:SetColorTexture(0.5,0.42,0.25,0.9)
        e:SetPoint(s[1]); e:SetPoint(s[2]); if s[3]==1 then e:SetHeight(1) else e:SetWidth(1) end
    end

    local title = frame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOP",0,-16); title:SetText("Living Azeroth")

    local ver = frame:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    ver:SetPoint("TOP",0,-40); ver:SetText(L.UPD_PATCH:format(ns.version or "?"))
    ver:SetTextColor(1,0.82,0.2)

    local b = frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    b:SetPoint("TOP",0,-64); b:SetWidth(356); b:SetJustifyH("LEFT")
    b:SetText(L.UPD_BODY)

    local sup = frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
    sup:SetPoint("TOP",0,-188); sup:SetWidth(356); sup:SetText(L.UPD_SUPPORT)
    sup:SetTextColor(1,0.82,0.2)

    frame.patreon = linkBox(frame, "Patreon", PATREON, -212)
    frame.discord = linkBox(frame, "Discord", DISCORD, -242)

    local hint = frame:CreateFontString(nil,"OVERLAY","GameFontDisableSmall")
    hint:SetPoint("TOP",0,-272); hint:SetText(L.UPD_COPY)

    local ok = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    ok:SetSize(120,26); ok:SetPoint("BOTTOM",0,14); ok:SetText(L.UPD_CLOSE)
    ok:SetScript("OnClick", function() frame:Hide() end)

    return frame
end

function ns:ShowUpdate()
    build(); frame:Show()
    if frame.patreon then frame.patreon:SetText(PATREON); frame.patreon:SetCursorPosition(0) end
    if frame.discord then frame.discord:SetText(DISCORD); frame.discord:SetCursorPosition(0) end
end

-- Genau EINMAL pro neuer Version beim Login (account-weit gemerkt).
function ns:MaybeShowUpdate()
    LivingAzerothDB = LivingAzerothDB or {}
    if LivingAzerothDB.lastSeenVersion ~= (ns.version or "?") then
        LivingAzerothDB.lastSeenVersion = ns.version or "?"
        ns:ShowUpdate()
    end
end
