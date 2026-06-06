-- LA_HUD.lua
-- Icon-basierte Anzeige + Temperatur-Icon + RP-Buff-Reihe.
--   - jedes Icon dimmt, je schlechter der Wert; Zahl färbt sich grün->rot
--   - bei kritisch pulsiert das Icon
--   - Temperatur-Icon wechselt Frost/Feuer und tönt sich nach gefühlter Temp
--   - aktive RP-Buffs erscheinen als kleine Icon-Reihe unter dem HUD
-- Frei verschiebbar (Clamping aus), sperrbar, Tooltip mit allen Details.

local ADDON, ns = ...

local ICON_SIZE = 32
local PADDING   = 6

-- invert=true: hoher Wert ist SCHLECHT (Stress). special="climate": Sonderlogik.
local ICON_DEFS = {
    { key="hunger",  label=ns.L.LBL_HUNGER,      tex="Interface\\Icons\\INV_Misc_Food_15",        invert=false },
    { key="thirst",  label=ns.L.LBL_THIRST,       tex="Interface\\Icons\\INV_Drink_05",            invert=false },
    { key="fatigue", label=ns.L.LBL_FATIGUE,   tex="Interface\\Icons\\Spell_Nature_Sleep",      invert=false },
    { key="stress",  label=ns.L.LBL_STRESS,      tex="Interface\\Icons\\Spell_Shadow_Possession", invert=true  },
    { key="morale",  label=ns.L.LBL_MORALE,       tex="Interface\\Icons\\Spell_Holy_Renew",        invert=false },
    { key="temp",    label=ns.L.LBL_TEMP,  tex="Interface\\Icons\\Spell_Frost_FrostBolt02", special="climate" },
}

local TEX_COLD = "Interface\\Icons\\Spell_Frost_FrostBolt02"
local TEX_HOT  = "Interface\\Icons\\Spell_Fire_Fire"

local hud, buffContainer
local icons = {}
local buffPool = {}

----------------------------------------------------------------------
-- Ein Bedürfnis-Icon bauen
----------------------------------------------------------------------
local function makeIcon(parent, def, index)
    local cell = CreateFrame("Frame", nil, parent)
    cell:SetSize(ICON_SIZE, ICON_SIZE + 12)
    cell:SetPoint("LEFT", parent, "LEFT", 8 + (index-1) * (ICON_SIZE + PADDING), 6)
    cell:EnableMouse(false)

    local icon = cell:CreateTexture(nil, "ARTWORK")
    icon:SetSize(ICON_SIZE, ICON_SIZE)
    icon:SetPoint("TOP")
    icon:SetTexture(def.tex)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    -- runder dunkler Hintergrund als "Rand"
    local ring = cell:CreateTexture(nil, "BACKGROUND")
    ring:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    ring:SetSize(ICON_SIZE + 4, ICON_SIZE + 4)
    ring:SetPoint("CENTER", icon, "CENTER")
    ring:SetVertexColor(0, 0, 0, 0.9)

    -- Icon rund maskieren (kreisrund statt eckig), falls API verfügbar
    if cell.CreateMaskTexture then
        local mask = cell:CreateMaskTexture()
        mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask",
                        "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    end

    local val = cell:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    val:SetPoint("TOP", icon, "BOTTOM", 0, -1)

    local ag = icon:CreateAnimationGroup()
    ag:SetLooping("BOUNCE")
    local a = ag:CreateAnimation("Alpha")
    a:SetFromAlpha(1.0); a:SetToAlpha(0.3); a:SetDuration(0.7); a:SetSmoothing("IN_OUT")

    icons[def.key] = { icon = icon, val = val, pulse = ag, def = def }
end

----------------------------------------------------------------------
-- Buff-Icon aus dem Pool holen/erzeugen
----------------------------------------------------------------------
local function getBuffIcon(i)
    if buffPool[i] then return buffPool[i] end
    local f = CreateFrame("Frame", nil, buffContainer)
    f:SetSize(22, 22)
    f:SetPoint("LEFT", buffContainer, "LEFT", (i-1) * 26, 0)
    f:EnableMouse(true)

    local t = f:CreateTexture(nil, "ARTWORK")
    t:SetAllPoints(true)
    t:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    f.tex = t

    local b = f:CreateTexture(nil, "BACKGROUND")
    b:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    b:SetPoint("TOPLEFT", -2, 2); b:SetPoint("BOTTOMRIGHT", 2, -2)
    b:SetVertexColor(0, 0, 0, 0.9)

    if f.CreateMaskTexture then
        local mask = f:CreateMaskTexture()
        mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask",
                        "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(t)
        t:AddMaskTexture(mask)
    end

    local cd = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    cd:SetPoint("BOTTOM", 0, -10)
    f.cd = cd

    f:SetScript("OnEnter", function(self)
        if not self.buff then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
        GameTooltip:AddLine(self.buff.name)
        GameTooltip:AddLine(self.buff.desc, 0.8, 0.8, 0.8, true)
        GameTooltip:Show()
    end)
    f:SetScript("OnLeave", function() GameTooltip:Hide() end)

    buffPool[i] = f
    return f
end

----------------------------------------------------------------------
-- HUD-Grundgerüst
----------------------------------------------------------------------
function ns:BuildHUD()
    if hud then return end

    local width = 16 + #ICON_DEFS * (ICON_SIZE + PADDING)

    hud = CreateFrame("Frame", "LivingAzeroth_HUD", UIParent, "BackdropTemplate")
    hud:SetSize(width, ICON_SIZE + 22)
    hud:SetClampedToScreen(false)
    hud:SetMovable(true)
    hud:EnableMouse(true)
    hud:RegisterForDrag("LeftButton")

    if hud.SetBackdrop then
        hud:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true, tileSize = 16, edgeSize = 12,
            insets = { left = 3, right = 3, top = 3, bottom = 3 },
        })
        hud:SetBackdropColor(0, 0, 0, 0.5)
        hud:SetBackdropBorderColor(0.4, 0.4, 0.4, 0.8)
    end

    for i, def in ipairs(ICON_DEFS) do makeIcon(hud, def, i) end

    -- Container für Buff-Icons (unter dem HUD)
    buffContainer = CreateFrame("Frame", nil, hud)
    buffContainer:SetSize(width, 24)
    buffContainer:SetPoint("TOPLEFT", hud, "BOTTOMLEFT", 6, -2)

    hud:SetScript("OnDragStart", function(self) if not ns.cfg.locked then self:StartMoving() end end)
    hud:SetScript("OnDragStop", function(self)
        self:StopMovingOrSizing()
        local point, _, _, x, y = self:GetPoint()
        ns.cfg.hudPoint = { point, x, y }
    end)

    hud:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine("|cff66ccffLiving Azeroth|r")
        local s = ns.state
        GameTooltip:AddDoubleLine("Hunger:",    ns.Round(s.hunger),  1,1,1, ns.NeedColor(s.hunger))
        GameTooltip:AddDoubleLine("Durst:",     ns.Round(s.thirst),  1,1,1, ns.NeedColor(s.thirst))
        GameTooltip:AddDoubleLine("Müdigkeit:", ns.Round(s.fatigue), 1,1,1, ns.NeedColor(s.fatigue))
        GameTooltip:AddDoubleLine("Stress:",    ns.Round(s.stress),  1,1,1, ns.NeedColor(100 - s.stress))
        GameTooltip:AddDoubleLine("Moral:",     ns.Round(s.morale) .. " (" .. ns:GetMoraleWord() .. ")", 1,1,1, ns.NeedColor(s.morale))
        if ns.GetClimateStage then
            local stage, col = ns:GetClimateStage()
            GameTooltip:AddDoubleLine("Temperatur:", stage, 1,1,1, col[1], col[2], col[3])
        end
        GameTooltip:AddDoubleLine("Presence:",  s.presence)
        GameTooltip:AddDoubleLine("Magen (fest):",    ns.Round(s.stomachFood) .. "/100")
        GameTooltip:AddDoubleLine("Magen (flüssig):", ns.Round(s.stomachDrink) .. "/100")
        local depLines = ns.GetDependencyLines and ns:GetDependencyLines()
        if depLines and #depLines > 0 then
            GameTooltip:AddLine(" "); GameTooltip:AddLine("Abhängigkeiten:", 0.9, 0.7, 0.4)
            for _, line in ipairs(depLines) do GameTooltip:AddLine("  " .. line, 0.9, 0.6, 0.5) end
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(ns.cfg.locked and "|cffff5555Gesperrt|r" or "Ziehen zum Verschieben", 0.6, 0.6, 0.6)
        GameTooltip:Show()
    end)
    hud:SetScript("OnLeave", function() GameTooltip:Hide() end)

    ns:ApplyHUDLayout()
end

function ns:ApplyHUDLayout()
    if not hud then return end
    local p = ns.cfg.hudPoint
    hud:ClearAllPoints()
    hud:SetPoint(p[1], UIParent, p[1], p[2], p[3])
    hud:SetScale(ns.cfg.hudScale)
end

----------------------------------------------------------------------
-- Icons aktualisieren
----------------------------------------------------------------------
local function refreshNeedIcon(entry, rawValue)
    local def = entry.def
    local healthVal = def.invert and (100 - rawValue) or rawValue
    local bright = 0.4 + 0.6 * (healthVal / 100)
    entry.icon:SetVertexColor(bright, bright, bright)
    entry.val:SetText(ns.Round(rawValue))
    entry.val:SetTextColor(ns.NeedColor(healthVal))
    if healthVal < 25 then
        if not entry.pulse:IsPlaying() then entry.pulse:Play() end
    else
        if entry.pulse:IsPlaying() then entry.pulse:Stop(); entry.icon:SetAlpha(1) end
    end
end

local function refreshTempIcon(entry)
    if not ns.GetClimateStage then return end
    local _, col, feels = ns:GetClimateStage()
    entry.icon:SetTexture(feels <= 0 and TEX_COLD or TEX_HOT)
    entry.icon:SetVertexColor(col[1], col[2], col[3])
    entry.val:SetText(string.format("%+d", ns.Round(feels)))
    entry.val:SetTextColor(col[1], col[2], col[3])
    if feels <= -2 or feels >= 2 then
        if not entry.pulse:IsPlaying() then entry.pulse:Play() end
    else
        if entry.pulse:IsPlaying() then entry.pulse:Stop(); entry.icon:SetAlpha(1) end
    end
end

function ns:RefreshNeedsUI()
    if not hud then return end
    local s = ns.state
    local map = { hunger=s.hunger, thirst=s.thirst, fatigue=s.fatigue, stress=s.stress, morale=s.morale }
    for key, entry in pairs(icons) do
        if entry.def.special == "climate" then
            refreshTempIcon(entry)
        else
            refreshNeedIcon(entry, map[key] or 0)
        end
    end
    ns:RefreshBuffs()
    if ns.UpdateEffects then ns:UpdateEffects() end
end

----------------------------------------------------------------------
-- Buff-Reihe aktualisieren
----------------------------------------------------------------------
local function fmtTime(sec)
    if sec >= 60 then return math.floor(sec/60) .. "m" else return math.floor(sec) .. "s" end
end

function ns:RefreshBuffs()
    if not buffContainer or not ns.GetActiveBuffs then return end
    local list = ns:GetActiveBuffs()
    for i, buff in ipairs(list) do
        local f = getBuffIcon(i)
        f.buff = buff
        f.tex:SetTexture(buff.icon)
        f.cd:SetText(fmtTime(buff.remaining))
        f:Show()
    end
    for i = #list + 1, #buffPool do buffPool[i]:Hide() end
end

function ns:ToggleHUD()
    if not hud then return end
    if hud:IsShown() then hud:Hide() else hud:Show() end
end

----------------------------------------------------------------------
-- HUD kurz zittern lassen (Stress/Tod)
----------------------------------------------------------------------
function ns:ShakeHUD()
    if not hud or hud.shaking then return end
    hud.shaking = true
    local ag = hud:CreateAnimationGroup()
    local steps = { {6,-4}, {-7,5}, {5,3}, {-4,-3}, {2,2}, {0,0} }
    for i, off in ipairs(steps) do
        local t = ag:CreateAnimation("Translation")
        t:SetOffset(off[1], off[2]); t:SetDuration(0.05); t:SetOrder(i)
    end
    ag:SetScript("OnFinished", function() hud.shaking = false end)
    ag:SetScript("OnStop", function() hud.shaking = false end)
    ag:Play()
end
