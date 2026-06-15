-- LA_Minimap.lua
-- Zwei eigenständige Minimap-Buttons (Living Azeroth + Bestiarium), ohne externe Lib.
-- Beide sind FREI über den ganzen Bildschirm ziehbar (StartMoving, an UIParent) und
-- tragen die gleiche Schwebe-Funken-Animation wie meine anderen Addons (QuestTome-Stil).
-- Linksklick: Aktion. Rechtsklick (LA): Konfig. Ziehen: frei verschieben (Position wird gespeichert).

local ADDON, ns = ...

local btn, bestBtn

local MINIMAP_SHAPES = {
    ["ROUND"]                 = { true,  true,  true,  true  },
    ["SQUARE"]                = { false, false, false, false },
    ["CORNER-TOPLEFT"]        = { false, false, false, true  },
    ["CORNER-TOPRIGHT"]       = { false, false, true,  false },
    ["CORNER-BOTTOMLEFT"]     = { false, true,  false, false },
    ["CORNER-BOTTOMRIGHT"]    = { true,  false, false, false },
    ["SIDE-LEFT"]             = { false, true,  false, true  },
    ["SIDE-RIGHT"]            = { true,  false, true,  false },
    ["SIDE-TOP"]              = { false, false, true,  true  },
    ["SIDE-BOTTOM"]           = { true,  true,  false, false },
    ["TRICORNER-TOPLEFT"]     = { false, true,  true,  true  },
    ["TRICORNER-TOPRIGHT"]    = { true,  false, true,  true  },
    ["TRICORNER-BOTTOMLEFT"]  = { true,  true,  false, true  },
    ["TRICORNER-BOTTOMRIGHT"] = { true,  true,  true,  false },
}

-- Default-Platzierung am Minimap-Rand (nur Fallback, solange nichts frei gesetzt wurde).
local function placeButton(button, angleDeg)
    local angle = math.rad(angleDeg or 215)
    local x, y, q = math.cos(angle), math.sin(angle), 1
    if x < 0 then q = q + 1 end
    if y > 0 then q = q + 2 end

    local shape = (GetMinimapShape and GetMinimapShape()) or "ROUND"
    local quadTable = MINIMAP_SHAPES[shape] or MINIMAP_SHAPES["ROUND"]
    local round = quadTable[q]

    local w = (Minimap:GetWidth()  / 2) + 5
    local h = (Minimap:GetHeight() / 2) + 5
    if round then
        local r = (w + h) / 2 - 8
        x, y = x * r, y * r
    else
        x = math.max(-w, math.min(x * math.sqrt(2) * w, w))
        y = math.max(-h, math.min(y * math.sqrt(2) * h, h))
    end

    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

-- Position wiederherstellen: gespeicherter Freipunkt (an UIParent) ODER Minimap-Rand.
local function restore(button, pt, defAngle)
    if not button then return end
    if pt and pt[1] then
        button:ClearAllPoints()
        button:SetPoint(pt[1], UIParent, pt[1], pt[2] or 0, pt[3] or 0)
    else
        placeButton(button, defAngle)
    end
end

local function updatePosition() restore(btn,     ns.cfg.minimapPoint,  ns.cfg.minimapAngle  or 215) end
local function updateBestPos() restore(bestBtn, ns.cfg.bestiaryPoint, ns.cfg.bestiaryAngle or 170) end
ns._updateMinimapPos  = updatePosition
ns._updateBestiaryPos = updateBestPos

-- Sanft leuchtender, farbiger Ring hinter dem Icon (statt der alten Funken):
-- weiches Pulsieren der Helligkeit, Farbe passend zum jeweiligen Knopf.
local function attachGlowRing(button, color)
    local g = button:CreateTexture(nil, "BACKGROUND", nil, -1)
    g:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    if g.SetBlendMode then g:SetBlendMode("ADD") end
    g:SetSize(42, 42)
    g:SetPoint("CENTER", button, "CENTER", 0, 1)
    local c = color or { 1.0, 0.82, 0.40 }
    g:SetVertexColor(c[1], c[2], c[3])
    local ag = g:CreateAnimationGroup()
    ag:SetLooping("BOUNCE")
    local a = ag:CreateAnimation("Alpha")
    a:SetFromAlpha(0.32); a:SetToAlpha(0.72); a:SetDuration(1.7); a:SetSmoothing("IN_OUT")
    ag:Play()
    button.glowRing = g
end

-- Gemeinsames Grundgerüst: BG + Icon (+ Maske) + Rahmen + Highlight + frei beweglich.
local function styleButton(button, texturePath, glowColor)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:SetSize(31, 31)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetMovable(true)
    button:SetClampedToScreen(true)

    local bg = button:CreateTexture(nil, "BACKGROUND")
    bg:SetSize(20, 20)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetPoint("CENTER", 0, 1)

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetSize(19, 19)
    icon:SetTexture(texturePath)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon:SetPoint("CENTER", 0, 1)
    button.icon = icon

    if button.CreateMaskTexture then
        local mask = button:CreateMaskTexture()
        mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask",
                        "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    end

    local overlay = button:CreateTexture(nil, "OVERLAY")
    overlay:SetSize(53, 53)
    overlay:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    overlay:SetPoint("TOPLEFT")

    local hl = button:CreateTexture(nil, "HIGHLIGHT")
    hl:SetTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    hl:SetAllPoints(button)
    if hl.SetBlendMode then hl:SetBlendMode("ADD") end

    attachGlowRing(button, glowColor)
end

-- Freier Drag über den ganzen Bildschirm; speichert den Punkt in der Konfig.
local function makeDraggable(button, saveKey, onStop)
    button:SetScript("OnDragStart", function(self)
        self.dragging = true
        GameTooltip:Hide()
        self:StartMoving()
    end)
    button:SetScript("OnDragStop", function(self)
        self.dragging = false
        self:StopMovingOrSizing()
        local p, _, _, x, y = self:GetPoint()
        ns.cfg[saveKey] = { p, x, y }
        if onStop then onStop() end
    end)
end

----------------------------------------------------------------------
-- Living-Azeroth-Knopf
----------------------------------------------------------------------
function ns:BuildMinimapButton()
    if btn then return end

    btn = CreateFrame("Button", "LivingAzeroth_MinimapButton", UIParent)
    styleButton(btn, "Interface\\Icons\\INV_Misc_Map02")
    makeDraggable(btn, "minimapPoint")

    btn:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then ns:ToggleConfig() else ns:ToggleMenu() end
    end)

    btn:SetScript("OnEnter", function(self)
        if self.dragging then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("|cff66ccffLiving Azeroth|r")
        local s = ns.state
        GameTooltip:AddDoubleLine(ns.L.LBL_HUNGER..":",  ns.Round(s.hunger),  1,1,1, ns.NeedColor(s.hunger))
        GameTooltip:AddDoubleLine(ns.L.LBL_THIRST..":",  ns.Round(s.thirst),  1,1,1, ns.NeedColor(s.thirst))
        GameTooltip:AddDoubleLine(ns.L.LBL_FATIGUE..":", ns.Round(s.fatigue), 1,1,1, ns.NeedColor(s.fatigue))
        GameTooltip:AddDoubleLine(ns.L.LBL_STRESS..":",  ns.Round(s.stress),  1,1,1, ns.NeedColor(100 - s.stress))
        GameTooltip:AddDoubleLine(ns.L.LBL_MORALE..":",  ns.Round(s.morale) .. " (" .. ns:GetMoraleWord() .. ")", 1,1,1, ns.NeedColor(s.morale))
        if ns.GetStature then
            local cat, col = ns:GetStature()
            GameTooltip:AddDoubleLine(ns.L.LBL_STATURE..":", cat.." ("..ns:GetWeight().." kg)", 1,1,1, (col and col[1] or 1),(col and col[2] or 1),(col and col[3] or 1))
        end
        GameTooltip:AddDoubleLine(ns.L.LBL_PRESENCE..":",  s.presence)
        if ns.GetClimateStage then
            local stg, scol = ns:GetClimateStage()
            GameTooltip:AddDoubleLine(ns.L.LBL_TEMP..":", stg, 1,1,1, (scol and scol[1] or 1),(scol and scol[2] or 1),(scol and scol[3] or 1))
        end
        if ns.GetDiseaseNames then
            local dn = ns:GetDiseaseNames()
            if #dn > 0 then
                GameTooltip:AddDoubleLine(ns.L.CHR_DISEASES..":", table.concat(dn, ", "), 1,1,1, 1,0.5,0.5)
            end
        end

        local depLines = ns.GetDependencyLines and ns:GetDependencyLines()
        if depLines and #depLines > 0 then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(ns.L.TIP_DEPS, 0.9, 0.7, 0.4)
            for _, line in ipairs(depLines) do
                GameTooltip:AddLine("  " .. line, 0.9, 0.6, 0.5)
            end
        else
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(ns.L.TIP_NODEPS, 0.5, 0.8, 0.5)
        end

        local n = #ns:GetNearby()
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine((ns.L.TIP_NEARBY):format(n), 0.7, 0.7, 0.7)
        GameTooltip:AddLine(ns.L.TIP_CLICK, 0.5, 0.5, 0.5)
        GameTooltip:AddLine("Ziehen: Knopf frei verschieben", 0.5, 0.5, 0.5)
        GameTooltip:Show()
    end)
    btn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    updatePosition()
    if ns.cfg.minimapHide then btn:Hide() end
end

function ns:ToggleMinimapButton()
    if not btn then return end
    ns.cfg.minimapHide = not ns.cfg.minimapHide
    if ns.cfg.minimapHide then btn:Hide() else btn:Show() end
end

----------------------------------------------------------------------
-- Bestiarium-Knopf (Buch-Icon)
----------------------------------------------------------------------
function ns:BuildBestiaryMinimapButton()
    if bestBtn then return end

    bestBtn = CreateFrame("Button", "LivingAzeroth_BestiaryButton", UIParent)
    styleButton(bestBtn, "Interface\\Icons\\Ability_Hunter_BeastTaming", { 1.0, 0.62, 0.25 })
    makeDraggable(bestBtn, "bestiaryPoint")

    bestBtn:SetScript("OnClick", function() if ns.ToggleBestiary then ns:ToggleBestiary() end end)

    bestBtn:SetScript("OnEnter", function(self)
        if self.dragging then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("|cffd4a017Bestiarium|r")
        local d = LivingAzerothCharDB and LivingAzerothCharDB.bestiary
        local found = 0
        if d then for _ in pairs(d) do found = found + 1 end end
        GameTooltip:AddDoubleLine("Verzeichnet:", found .. " / " .. #(ns.BESTIARY or {}), 1,1,1, 0.85,0.78,0.55)
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Klick: Bestiarium öffnen", 0.6, 0.6, 0.6)
        GameTooltip:AddLine("Ziehen: Knopf frei verschieben", 0.5, 0.5, 0.5)
        GameTooltip:Show()
    end)
    bestBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    updateBestPos()
    if ns.cfg.bestiaryHide then bestBtn:Hide() end
end

function ns:ToggleBestiaryMinimapButton()
    if not bestBtn then return end
    ns.cfg.bestiaryHide = not ns.cfg.bestiaryHide
    if ns.cfg.bestiaryHide then bestBtn:Hide() else bestBtn:Show() end
end

----------------------------------------------------------------------
-- Tagebuch-Knopf (Abenteuerbuch) – Feder-/Tintenfass-Icon
----------------------------------------------------------------------
local bookBtn
local function updateBookPos() restore(bookBtn, ns.cfg.diaryButtonPoint, ns.cfg.diaryButtonAngle or 125) end
ns._updateDiaryPos = updateBookPos

function ns:BuildDiaryMinimapButton()
    if bookBtn then return end

    bookBtn = CreateFrame("Button", "LivingAzeroth_DiaryButton", UIParent)
    styleButton(bookBtn, "Interface\\Icons\\INV_Inscription_Tradeskill01", { 0.5, 0.8, 1.0 })
    makeDraggable(bookBtn, "diaryButtonPoint")

    bookBtn:SetScript("OnClick", function() if ns.ToggleDiary then ns:ToggleDiary() end end)

    bookBtn:SetScript("OnEnter", function(self)
        if self.dragging then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("|cffd9b25aAbenteuerbuch|r")
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine("Klick: Tagebuch öffnen", 0.6, 0.6, 0.6)
        GameTooltip:AddLine("Ziehen: Knopf frei verschieben", 0.5, 0.5, 0.5)
        GameTooltip:Show()
    end)
    bookBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    updateBookPos()
    if ns.cfg.diaryButtonHide then bookBtn:Hide() end
end

function ns:ToggleDiaryMinimapButton()
    if not bookBtn then return end
    ns.cfg.diaryButtonHide = not ns.cfg.diaryButtonHide
    if ns.cfg.diaryButtonHide then bookBtn:Hide() else bookBtn:Show() end
end
