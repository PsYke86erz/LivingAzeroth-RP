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

    -- farbiger Zustands-Schein (DAS Glimmern): hinten, ADD, klar sichtbar ohne HUD-Hintergrund
    local glow = cell:CreateTexture(nil, "BACKGROUND", nil, -2)
    glow:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    glow:SetBlendMode("ADD")
    glow:SetSize(46, 46)
    glow:SetPoint("CENTER", 0, 1)

    -- dunkler runder Knopf-Hintergrund (Minimap-Look)
    local bg = cell:CreateTexture(nil, "BACKGROUND", nil, -1)
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(20, 20)
    bg:SetPoint("CENTER", 0, 1)

    local icon = cell:CreateTexture(nil, "ARTWORK")
    icon:SetSize(19, 19)
    icon:SetPoint("CENTER", 0, 1)
    icon:SetTexture(def.tex)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    -- Icon rund maskieren (kreisrund statt eckig), falls API verfügbar
    if cell.CreateMaskTexture then
        local mask = cell:CreateMaskTexture()
        mask:SetTexture("Interface\\CHARACTERFRAME\\TempPortraitAlphaMask",
                        "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(icon)
        icon:AddMaskTexture(mask)
    end

    -- Minimap-typischer Metallrand drüber (gleiche Geometrie wie die Minimap-Knöpfe)
    local border = cell:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("CENTER", bg, "CENTER", 11, -12)

    local val = cell:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    val:SetPoint("TOP", icon, "BOTTOM", 0, -4)

    local ag = icon:CreateAnimationGroup()
    ag:SetLooping("BOUNCE")
    local a = ag:CreateAnimation("Alpha")
    a:SetFromAlpha(1.0); a:SetToAlpha(0.3); a:SetDuration(0.7); a:SetSmoothing("IN_OUT")

    icons[def.key] = { icon = icon, val = val, pulse = ag, def = def, glow = glow, glowPhase = math.random() * 6.2832 }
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

    -- farbiger Zustands-Ring: schädlich = rot, hilfreich = warm/grün (in RefreshBuffs gesetzt)
    local ring = f:CreateTexture(nil, "BACKGROUND", nil, -1)
    ring:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    ring:SetBlendMode("ADD")
    ring:SetSize(34, 34)
    ring:SetPoint("CENTER")
    ring:SetAlpha(0.6)
    f.ring = ring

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

    -- Kein Hintergrund/Rahmen mehr: die Symbole stehen frei wie Minimap-Knöpfe.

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

    -- Rechtsklick aufs HUD öffnet die Konfiguration (ersetzt den entfernten LA-Button).
    hud:SetScript("OnMouseUp", function(_, button)
        if button == "RightButton" and ns.ToggleConfig then ns:ToggleConfig() end
    end)

    hud:SetScript("OnEnter", function(self)
        if ns.SetHUDValuesShown then ns:SetHUDValuesShown(true) end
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
    hud:SetScript("OnLeave", function()
        GameTooltip:Hide()
        if ns.SetHUDValuesShown then ns:SetHUDValuesShown(false) end
    end)

    ns:ApplyHUDLayout()
    if ns.SetHUDValuesShown then ns:SetHUDValuesShown(false) end  -- Zahlen aus; Glimmer-Ringe zeigen den Zustand
end

-- Zahlen nur beim Hovern zeigen; die Icons + farbigen Ringe bleiben immer sichtbar.
function ns:SetHUDValuesShown(show)
    for _, entry in pairs(icons) do
        if entry.val then entry.val:SetAlpha(show and 1 or 0) end
    end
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
-- Sanfte Anzeige: jeder Wert hat ein Ziel (target) und einen angezeigten Wert
-- (display), der dem Ziel weich folgt. So tickt alles hoch/runter wie eine
-- ruhige Bewegung, statt schlagartig umzuspringen.
local DISPLAY_SPEED = 16   -- Anzeige-Punkte pro Sekunde

local function renderNeed(entry)
    local def = entry.def
    local v = entry.display or 0
    local healthVal = def.invert and (100 - v) or v
    local cv = ns.Clamp(healthVal, 0, 100)        -- fuer Farbe/Helligkeit (Moral kann negativ sein)
    local bright = 0.4 + 0.6 * (cv / 100)
    entry.icon:SetVertexColor(bright, bright, bright)
    entry.val:SetText(ns.Round(v))                -- echter Wert (Moral -100..100)
    entry.val:SetTextColor(ns.NeedColor(cv))
    if entry.glow then
        local r, g, b = ns.NeedColor(cv)
        entry.glow:SetVertexColor(r, g, b)
        entry.glow:SetAlpha(0.42 + 0.35 * (1 - cv / 100))   -- Zustands-Ring, kritisch -> kraeftiger
    end
    if cv < 25 then
        if not entry.pulse:IsPlaying() then entry.pulse:Play() end
    else
        if entry.pulse:IsPlaying() then entry.pulse:Stop(); entry.icon:SetAlpha(1) end
    end
end

local function renderTemp(entry)
    if not ns.GetClimateStage then return end
    local _, col = ns:GetClimateStage()
    local shown = entry.display or 0   -- bereits in Anzeige-Skala (feels * TEMP_SCALE)
    entry.icon:SetTexture(shown <= 0 and TEX_COLD or TEX_HOT)
    entry.icon:SetVertexColor(col[1], col[2], col[3])
    entry.val:SetText("")                          -- keine Zahl, nur Farbe
    if entry.glow then
        entry.glow:SetVertexColor(col[1], col[2], col[3])
        entry.glow:SetAlpha(0.52)
    end
    local extreme = (ns.IsFreezing and ns:IsFreezing()) or (ns.IsOverheated and ns:IsOverheated())
    if extreme then
        if not entry.pulse:IsPlaying() then entry.pulse:Play() end
    else
        if entry.pulse:IsPlaying() then entry.pulse:Stop(); entry.icon:SetAlpha(1) end
    end
end

-- Pro Frame: jeden Anzeigewert ein Stueck Richtung Ziel bewegen, dann zeichnen.
local function animateHUD(self, elapsed)
    self._t = (self._t or 0) + (elapsed or 0)
    local t = self._t
    for _, entry in pairs(icons) do
        local target = entry.target or 0
        local disp = entry.display
        if disp == nil then disp = target end
        if disp ~= target then
            local step = DISPLAY_SPEED * (elapsed or 0.03)
            if disp < target then disp = math.min(target, disp + step)
            else disp = math.max(target, disp - step) end
        end
        entry.display = disp
        if entry.def.special == "climate" then renderTemp(entry) else renderNeed(entry) end
        -- Leichtes Glimmern: die zustandsgefärbte Ring-Helligkeit pulsiert sanft.
        if entry.glow then
            local shimmer = 0.80 + 0.20 * math.sin(t * 1.5 + (entry.glowPhase or 0))
            entry.glow:SetAlpha(entry.glow:GetAlpha() * shimmer)
        end
    end
end

function ns:RefreshNeedsUI()
    if not hud then return end
    local s = ns.state
    local map = { hunger=s.hunger, thirst=s.thirst, fatigue=s.fatigue, stress=s.stress, morale=s.morale }
    -- Nur die ZIELE setzen - das sanfte Nachziehen macht animateHUD (OnUpdate).
    for key, entry in pairs(icons) do
        if entry.def.special == "climate" then
            entry.target = (s.temp or 0) * (ns.TEMP_SCALE or 10)
        else
            entry.target = map[key] or 0
        end
        if entry.display == nil then entry.display = entry.target end
    end
    if not hud._animating then
        hud._animating = true
        hud:HookScript("OnUpdate", animateHUD)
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
    if not buffContainer then return end
    -- Effekt-Reihe = RP-Buffs (gut/schlecht) + aktive Krankheiten (schlecht).
    local list = {}
    if ns.GetActiveBuffs then for _, b in ipairs(ns:GetActiveBuffs()) do list[#list+1] = b end end
    if ns.GetActiveDiseases then for _, d in ipairs(ns:GetActiveDiseases()) do list[#list+1] = d end end
    for i, buff in ipairs(list) do
        local f = getBuffIcon(i)
        f.buff = buff
        f.tex:SetTexture(buff.icon)
        f.cd:SetText(buff.remaining and fmtTime(buff.remaining) or "")
        if f.ring then
            if buff.bad then f.ring:SetVertexColor(0.95, 0.25, 0.20)   -- schädlich = rot
            else            f.ring:SetVertexColor(0.45, 0.95, 0.45) end -- hilfreich = warm/grün
        end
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
