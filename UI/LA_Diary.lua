-- LA_Diary.lua  (NEU in v0.18)
-- Das Abenteuerbuch: zweiseitiges Buch-Layout mit Pergament-Textur,
-- Kapiteln und blätterbaren Seiten. Reine Anzeige - der Inhalt kommt aus
-- LA_Narrative (LivingAzerothCharDB.diary).

local ADDON, ns = ...

local TEX = "Interface\\AddOns\\LivingAzeroth\\Textures\\LA_DiaryBook"

local FRAME_W, FRAME_H = 880, 460
-- Textbereiche der beiden Seiten (relativ zur Frame-TOPLEFT, y negativ).
local PAGE = {
    { x =  92, y = -56, w = 300, h = 330 },   -- linke Seite
    { x = 488, y = -56, w = 300, h = 330 },   -- rechte Seite
}
local INK       = { 0.24, 0.15, 0.06 }        -- dunkle "Tinte"
local INK_FADED = { 0.42, 0.30, 0.16 }

local frame, leftFS, rightFS, leftNum, rightNum, measureFS
local pages = {}          -- [i] = fertiger Seitentext
local pageIndex = 1       -- Index der LINKEN Seite (1, 3, 5, ...)

----------------------------------------------------------------------
-- SEITEN PACKEN: Einträge (+ Kapitelköpfe) auf Seiten verteilen,
-- Höhe wird real gemessen (FontString), nicht geschätzt.
----------------------------------------------------------------------
local function measure(text)
    measureFS:SetText(text)
    return measureFS:GetStringHeight() or 14
end

local function inkHex(c)
    return ("|cff%02x%02x%02x"):format(c[1]*255, c[2]*255, c[3]*255)
end

local function buildPages()
    pages = {}
    local d = ns.GetDiary and ns:GetDiary()
    local N = ns.NARR

    local blocks = {}
    if d then
        for ci, ch in ipairs(d.chapters) do
            if #ch.entries > 0 then
                local moodLine = (N.chapterMood and N.chapterMood[ch.mood]) or ""
                local head = inkHex(INK) .. (N.diaryChapter):format(ci, ch.title) .. "|r"
                if moodLine ~= "" then head = head .. "\n" .. inkHex(INK_FADED) .. moodLine .. "|r" end
                blocks[#blocks+1] = head
                for _, e in ipairs(ch.entries) do
                    local hdr
                    if e.h and N.diaryDayFmt then
                        hdr = (N.diaryDayFmt):format(e.day, e.h, e.m or 0, e.zone or "?")
                    else
                        hdr = (N.diaryDay):format(e.day)
                    end
                    blocks[#blocks+1] = inkHex(INK_FADED) .. hdr .. "|r\n"
                        .. inkHex(INK) .. e.text .. "|r"
                end
            end
        end
    end
    if #blocks == 0 then
        pages[1] = inkHex(INK_FADED) .. (N and N.diaryEmpty or "...") .. "|r"
        return
    end

    -- Seitenfüllung konservativ: die Leerzeile zwischen Blöcken ("\n\n") ist real
    -- ~22px hoch (nicht 12), und ein Sicherheitsrand verhindert, dass WoW den letzten
    -- Eintrag am Seitenende mit "..." abschneidet (Ursache des "Meine S..."-Effekts).
    local cur, curH = {}, 0
    local GAP  = 22
    local maxH = PAGE[1].h - 10
    for _, b in ipairs(blocks) do
        local h = measure(b)
        local need = h + ((#cur > 0) and GAP or 0)
        if #cur > 0 and (curH + need) > maxH then
            pages[#pages+1] = table.concat(cur, "\n\n")
            cur, curH = {}, 0
            need = h
        end
        cur[#cur+1] = b
        curH = curH + need
    end
    if #cur > 0 then pages[#pages+1] = table.concat(cur, "\n\n") end
end

----------------------------------------------------------------------
-- RENDERN
----------------------------------------------------------------------
local function render()
    if not frame then return end
    leftFS:SetText(pages[pageIndex] or "")
    rightFS:SetText(pages[pageIndex + 1] or "")
    -- Seitenzahlen wie in einem echten Buch: unten auf jeder Seite,
    -- und nur dort, wo tatsächlich eine Seite existiert.
    leftNum:SetText(pages[pageIndex] and ("- " .. pageIndex .. " -") or "")
    rightNum:SetText(pages[pageIndex + 1] and ("- " .. (pageIndex + 1) .. " -") or "")
end

local function flipTo(idx)
    local maxLeft = math.max(1, (math.ceil(#pages / 2) - 1) * 2 + 1)
    pageIndex = ns.Clamp(idx, 1, maxLeft)
    render()
end

----------------------------------------------------------------------
-- AUFBAU
----------------------------------------------------------------------
local function build()
    if frame then return frame end
    frame = CreateFrame("Frame", "LivingAzeroth_Diary", UIParent)
    frame:SetSize(FRAME_W, FRAME_H)
    frame:SetFrameStrata("DIALOG")
    frame:SetMovable(true); frame:EnableMouse(true); frame:RegisterForDrag("LeftButton")
    frame:SetClampedToScreen(true); frame:Hide()

    local pos = LivingAzerothDB and LivingAzerothDB.diaryPos
    if pos and pos.point then
        frame:SetPoint(pos.point, UIParent, pos.point, pos.x or 0, pos.y or 0)
    else
        frame:SetPoint("CENTER", 0, 20)
    end
    frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    frame:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, _, x, y = self:GetPoint()
        if LivingAzerothDB then LivingAzerothDB.diaryPos = { point = point, x = x, y = y } end
    end)

    -- Buch-Textur (das hochgeladene Layout)
    local bg = frame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetTexture(TEX)

    -- Unsichtbarer Mess-FontString (gleiche Breite/Schrift wie die Seiten)
    measureFS = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    measureFS:SetFont("Interface\\AddOns\\LivingAzeroth\\Fonts\\LA_Book.ttf", 16, "")
    measureFS:SetShadowColor(0, 0, 0, 0)
    measureFS:SetSpacing(1)
    measureFS:SetWidth(PAGE[1].w)
    measureFS:SetWordWrap(true); measureFS:SetJustifyH("LEFT")
    measureFS:Hide()

    -- Seiten-Texte
    local function makePage(p)
        local fs = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        -- IM Fell English (1690er-Antiqua, SIL OFL, liegt im Addon bei):
        -- echte Groß-/Kleinschreibung, gealterte Druckanmutung, enger Satz.
        fs:SetFont("Interface\\AddOns\\LivingAzeroth\\Fonts\\LA_Book.ttf", 16, "")
        fs:SetShadowColor(0, 0, 0, 0)
        fs:SetSpacing(1)
        fs:SetPoint("TOPLEFT", p.x, p.y)
        fs:SetSize(p.w, p.h)
        fs:SetJustifyH("LEFT"); fs:SetJustifyV("TOP")
        fs:SetWordWrap(true)
        fs:SetTextColor(INK[1], INK[2], INK[3])
        return fs
    end
    leftFS, rightFS = makePage(PAGE[1]), makePage(PAGE[2])

    -- Kolumnentitel: klein, oben auf der linken Seite (wie in einem echten Buch)
    local title = frame:CreateFontString(nil, "OVERLAY")
    title:SetFont("Fonts\\MORPHEUS.TTF", 15, "")
    title:SetPoint("TOP", frame, "TOPLEFT", PAGE[1].x + PAGE[1].w / 2, -30)
    title:SetTextColor(INK_FADED[1], INK_FADED[2], INK_FADED[3])
    title:SetText(ns.NARR and ns.NARR.diaryTitle or "Journal")

    -- Blätter-Knöpfe + Seitenzahl
    local prev = CreateFrame("Button", nil, frame)
    prev:SetSize(28, 28); prev:SetPoint("BOTTOMLEFT", 92, 40)
    prev:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Up")
    prev:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Down")
    prev:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-PrevPage-Disabled")
    prev:SetScript("OnClick", function() flipTo(pageIndex - 2) end)

    local nxt = CreateFrame("Button", nil, frame)
    nxt:SetSize(28, 28); nxt:SetPoint("BOTTOMRIGHT", -92, 40)
    nxt:SetNormalTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up")
    nxt:SetPushedTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Down")
    nxt:SetDisabledTexture("Interface\\Buttons\\UI-SpellbookIcon-NextPage-Disabled")
    nxt:SetScript("OnClick", function() flipTo(pageIndex + 2) end)

    leftNum = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    leftNum:SetPoint("BOTTOM", frame, "BOTTOMLEFT", PAGE[1].x + PAGE[1].w / 2, 46)
    leftNum:SetTextColor(INK_FADED[1], INK_FADED[2], INK_FADED[3])
    rightNum = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    rightNum:SetPoint("BOTTOM", frame, "BOTTOMLEFT", PAGE[2].x + PAGE[2].w / 2, 46)
    rightNum:SetTextColor(INK_FADED[1], INK_FADED[2], INK_FADED[3])

    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -42, -22)
    close:SetScript("OnClick", function() frame:Hide() end)

    -- ESC schließt das Buch
    table.insert(UISpecialFrames, "LivingAzeroth_Diary")
    return frame
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------
function ns:ToggleDiary()
    build()
    if frame:IsShown() then
        frame:Hide()
    else
        buildPages()
        -- Beim Öffnen ans Ende blättern (die jüngsten Einträge).
        pageIndex = math.max(1, (math.ceil(#pages / 2) - 1) * 2 + 1)
        render()
        frame:Show()
    end
end

-- Live-Aktualisierung, wenn das Buch offen ist und ein Eintrag dazukommt.
function ns:RefreshDiary()
    if not frame or not frame:IsShown() then return end
    buildPages()
    flipTo(pageIndex)
end
