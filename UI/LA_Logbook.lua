-- LA_Logbook.lua
-- Das Menü hinterm Minimap-Button: Charakter (Titel, Statur, Größe, Gewicht),
-- Ernährung, Aktivität, Verfassung und das Ereignis-Logbuch mit Tag-Nummern.
-- Behoben: Drag/Schliessen/Position, und Texte werden nicht mehr abgeschnitten
-- (genug Breite, Zeilenumbruch, ausreichende Höhe je Abschnitt).

local ADDON, ns = ...
local L = ns.L

local frame, S = nil, {}
local W = 420                 -- Fensterbreite
local TXTW = W - 48           -- Textbreite mit Rand

local function header(parent, key, y)
    local h = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    h:SetPoint("TOPLEFT", 18, y)
    h:SetText(L[key]); h:SetTextColor(1, 0.82, 0.2)
    return h
end

local function body(parent, y, h)
    local t = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    t:SetPoint("TOPLEFT", 24, y)
    t:SetWidth(TXTW); t:SetJustifyH("LEFT"); t:SetJustifyV("TOP")
    t:SetWordWrap(true)
    if h then t:SetHeight(h) end
    return t
end

local function build()
    if frame then return frame end
    frame = CreateFrame("Frame", "LivingAzeroth_Logbook", UIParent)
    frame:SetSize(W, 620)
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
    frame:SetClampedToScreen(true); frame:Hide()

    local pos = LivingAzerothDB and LivingAzerothDB.logbookPos
    if pos and pos.point then
        frame:SetPoint(pos.point, UIParent, pos.point, pos.x or 0, pos.y or 0)
    else
        frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    end

    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, _, x, y = self:GetPoint()
        if LivingAzerothDB then LivingAzerothDB.logbookPos = { point = point, x = x, y = y } end
    end)

    local bg = frame:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.05,0.05,0.07,0.94)
    for _, s in ipairs({ {"TOPLEFT","TOPRIGHT",1},{"BOTTOMLEFT","BOTTOMRIGHT",1},{"TOPLEFT","BOTTOMLEFT",0},{"TOPRIGHT","BOTTOMRIGHT",0} }) do
        local e = frame:CreateTexture(nil,"BORDER"); e:SetColorTexture(0.45,0.4,0.3,0.85)
        e:SetPoint(s[1]); e:SetPoint(s[2]); if s[3]==1 then e:SetHeight(1) else e:SetWidth(1) end
    end

    local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOP", 0, -14); title:SetText("Living Azeroth - " .. L.CHR_LOGBOOK)

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -3, -3)
    close:SetScript("OnClick", function() frame:Hide() end)

    -- Tabs: Chronik / Handbuch
    local chronik = CreateFrame("Frame", nil, frame); chronik:SetAllPoints(); S.chronik = chronik
    local manual  = CreateFrame("Frame", nil, frame); manual:SetAllPoints(); manual:Hide(); S.manual = manual
    local function showTab(which)
        if which == "manual" then chronik:Hide(); manual:Show() else manual:Hide(); chronik:Show() end
    end
    frame.showTab = showTab

    local tabC = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    tabC:SetSize(110, 22); tabC:SetPoint("TOPLEFT", 16, -36); tabC:SetText(L.TAB_CHRONICLE)
    tabC:SetScript("OnClick", function() showTab("chronik") end)
    local tabM = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    tabM:SetSize(110, 22); tabM:SetPoint("TOPLEFT", 132, -36); tabM:SetText(L.TAB_MANUAL)
    tabM:SetScript("OnClick", function() showTab("manual") end)
    local tabD = CreateFrame("Button", nil, frame, "UIPanelButtonTemplate")
    tabD:SetSize(110, 22); tabD:SetPoint("TOPLEFT", 248, -36); tabD:SetText(L.TAB_DIARY)
    tabD:SetScript("OnClick", function() frame:Hide(); ns:ToggleDiary() end)

    local mtext = manual:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    mtext:SetPoint("TOPLEFT", 24, -68); mtext:SetWidth(TXTW)
    mtext:SetJustifyH("LEFT"); mtext:SetJustifyV("TOP"); mtext:SetWordWrap(true)
    mtext:SetText(L.MANUAL_TEXT)

    -- Chronik-Abschnitte (im chronik-Container, unter den Tabs)
    header(chronik, "CHR_SEC_CHAR", -64);  S.char = body(chronik, -82,  54)
    header(chronik, "CHR_SEC_FOOD", -142); S.food = body(chronik, -160, 54)
    header(chronik, "CHR_SEC_ACT",  -222); S.act  = body(chronik, -240, 54)
    header(chronik, "CHR_SEC_COND", -302); S.cond = body(chronik, -320, 54)
    header(chronik, "CHR_HISTORY",  -382); S.hist = body(chronik, -400, 176)
    return frame
end

function ns:RefreshLogbook()
    if not frame or not frame:IsShown() then return end
    local d = ns:GetChronicleData()
    if not d then return end

    S.char:SetText(("%s: %s\n%s: %s   %s: %d cm\n%s: %d kg  (%d - %d)"):format(
        L.CHR_TITLE_LABEL, d.title, L.LBL_STATURE, d.stature, L.LBL_HEIGHT, d.height,
        L.LBL_WEIGHT, d.weight, d.weightLow, d.weightHigh))

    S.food:SetText(("%s: %d   %s: %d\n%s: %s\n%s: %s"):format(
        L.CHR_MEALS, d.meals, L.CHR_DRINKS, d.drinks,
        L.CHR_FAVFOOD, d.favFood, L.CHR_FAVDRINK, d.favDrink))

    S.act:SetText(("%s: %d   %s: %d km\n%s: %s\n%s: %s"):format(
        L.CHR_DAYS, d.days, L.CHR_DISTANCE, d.distance,
        L.CHR_STREAK, d.streak, L.CHR_PLAYED, d.played))

    local diseaseLine = d.nowDiseases and ("\n" .. L.CHR_DISEASES .. ": " .. d.nowDiseases) or ""
    S.cond:SetText(("%s: %s   %s: %s%s\n%s: %s   %s: %d   %s: %d"):format(
        L.CHR_NOW, d.nowCond, L.LBL_TEMP, d.nowTemp, diseaseLine,
        L.CHR_TOPCOND, d.topCond, L.CHR_STRESSMAX, d.stressMax, L.CHR_MORALEMIN, d.moraleMin))

    local h = ns:GetHistory()
    if #h == 0 then
        S.hist:SetText(L.CHR_NOEVENTS)
    else
        local lines = {}
        for i = 1, math.min(#h, 12) do
            local e = h[i]
            lines[#lines+1] = ("|cffffd200%s %d|r  %s"):format(L.CHR_DAY, e.day or 1, e.text)
        end
        S.hist:SetText(table.concat(lines, "\n"))
    end
end

function ns:ToggleMenu()
    build()
    if frame:IsShown() then
        frame:Hide()
    else
        if frame.showTab then frame.showTab("chronik") end
        frame:Show(); ns:RefreshLogbook()
    end
end
