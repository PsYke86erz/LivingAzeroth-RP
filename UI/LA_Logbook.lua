-- LA_Logbook.lua
-- Das "Menü" hinterm Minimap-Button: zeigt Chronik (Statistik + Titel),
-- das aktuelle Körpergewicht samt Kategorie und das Ereignis-Logbuch.
-- Bewusst nur hier - nicht im HUD - damit das Spielbild schlank bleibt.

local ADDON, ns = ...
local L = ns.L

local frame, fs = nil, {}

local function line(parent, font, x, y, w)
    local t = parent:CreateFontString(nil, "OVERLAY", font or "GameFontHighlight")
    t:SetPoint("TOPLEFT", x, y)
    t:SetJustifyH("LEFT")
    if w then t:SetWidth(w) end
    return t
end

local function edge(parent, side)
    local t = parent:CreateTexture(nil, "BORDER")
    t:SetColorTexture(0.45, 0.4, 0.3, 0.8)
    if side == "T" then t:SetPoint("TOPLEFT"); t:SetPoint("TOPRIGHT"); t:SetHeight(1)
    elseif side == "B" then t:SetPoint("BOTTOMLEFT"); t:SetPoint("BOTTOMRIGHT"); t:SetHeight(1)
    elseif side == "L" then t:SetPoint("TOPLEFT"); t:SetPoint("BOTTOMLEFT"); t:SetWidth(1)
    else t:SetPoint("TOPRIGHT"); t:SetPoint("BOTTOMRIGHT"); t:SetWidth(1) end
end

local function build()
    if frame then return frame end

    frame = CreateFrame("Frame", "LivingAzeroth_Logbook", UIParent)
    frame:SetSize(340, 440)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart", frame.StartMoving)
    frame:SetScript("OnDragStop", frame.StopMoving)
    frame:SetClampedToScreen(true)
    frame:Hide()

    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.05, 0.07, 0.93)
    for _, s in ipairs({ "T", "B", "L", "R" }) do edge(frame, s) end

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -14)
    title:SetText("Living Azeroth - " .. L.CHR_LOGBOOK)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -4, -4)
    close:SetScript("OnClick", function() frame:Hide() end)

    -- Chronik-Sektion
    fs.titleHdr = line(frame, "GameFontNormal", 20, -48)
    fs.title    = line(frame, "GameFontHighlightLarge", 20, -64, 300)
    fs.stats1   = line(frame, "GameFontHighlight", 20, -92, 300)
    fs.stats2   = line(frame, "GameFontHighlight", 20, -112, 300)

    -- Gewicht-Sektion
    fs.wgtHdr = line(frame, "GameFontNormal", 20, -146)
    fs.wgt    = line(frame, "GameFontHighlightLarge", 20, -162, 300)

    -- History-Sektion
    fs.histHdr = line(frame, "GameFontNormal", 20, -198)
    fs.hist    = line(frame, "GameFontHighlight", 20, -218, 300)
    fs.hist:SetJustifyV("TOP")
    fs.hist:SetHeight(200)

    return frame
end

function ns:RefreshLogbook()
    if not frame or not frame:IsShown() then return end
    local d = ns:GetChronicleData()

    fs.titleHdr:SetText(L.CHR_TITLE_LABEL)
    fs.title:SetText(d and d.title or "-")
    if d then
        fs.stats1:SetText(("%s: %d   %s: %d   %s: %d"):format(L.CHR_DAYS, d.days, L.CHR_MEALS, d.meals, L.CHR_DRINKS, d.drinks))
        fs.stats2:SetText(("%s: %d   %s: %s"):format(L.CHR_DEATHS, d.deaths, L.CHR_STREAK, d.streak))
    end

    fs.wgtHdr:SetText(L.LBL_WEIGHT)
    local cat, col = ns:GetWeightCategory()
    fs.wgt:SetText(("%d kg  -  %s"):format(ns:GetWeight(), cat))
    if col then fs.wgt:SetTextColor(col[1], col[2], col[3]) end

    fs.histHdr:SetText(L.CHR_HISTORY)
    local h = ns:GetHistory()
    if #h == 0 then
        fs.hist:SetText(L.CHR_NOEVENTS)
    else
        local lines = {}
        for i = 1, math.min(#h, 12) do
            local e = h[i]
            lines[#lines + 1] = ("|cff999999%s|r  %s"):format(date("%d.%m. %H:%M", e.t), e.text)
        end
        fs.hist:SetText(table.concat(lines, "\n"))
    end
end

function ns:ToggleMenu()
    build()
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
        ns:RefreshLogbook()
    end
end
