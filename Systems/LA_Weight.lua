-- LA_Weight.lua  (Körper-System)
-- Größe + Gewicht + Statur. Die Statur ergibt sich aus dem Verhältnis von
-- aktuellem Gewicht zu einem rassen-/größentypischen Normalgewicht - dadurch
-- ist sie fair über alle Rassen (ein 250-kg-Tauren ist "normal gebaut", nicht
-- "fettleibig"). Gewicht steigt durchs Essen (Süsses/Alkohol stärker), sinkt
-- durch Bewegung, Schwimmen und Kampf. Reines RP, kein echter Spieleffekt.

local ADDON, ns = ...
local CORE_SECONDS = 5

-- Rassenspannen: Größe (cm) und Gewicht (kg). Token = englishRace aus UnitRace.
local RACES = {
    Human    = { minH=165, maxH=190, minW=60,  maxW=95  },
    Dwarf    = { minH=120, maxH=140, minW=60,  maxW=90  },
    Gnome    = { minH=90,  maxH=110, minW=25,  maxW=40  },
    NightElf = { minH=185, maxH=220, minW=70,  maxW=95  },
    Orc      = { minH=190, maxH=220, minW=95,  maxW=130 },
    Tauren   = { minH=230, maxH=270, minW=180, maxW=300 },
    Troll    = { minH=210, maxH=240, minW=85,  maxW=120 },
    Scourge  = { minH=170, maxH=190, minW=45,  maxW=75  },  -- Untote
    BloodElf = { minH=180, maxH=200, minW=60,  maxW=90  },  -- TBC
    Draenei  = { minH=200, maxH=235, minW=100, maxW=160 },  -- TBC
}

local function raceData()
    local _, token = UnitRace("player")
    return RACES[token or ""] or RACES.Human, token or "Human"
end

local function idealForHeight(d, h)
    local frac = (h - d.minH) / math.max(1, (d.maxH - d.minH))
    frac = ns.Clamp(frac, 0, 1)
    return d.minW + (d.maxW - d.minW) * frac
end

local function track()
    local s = ns.state
    if not s.weightLow or s.weight < s.weightLow then s.weightLow = s.weight end
    if not s.weightHigh or s.weight > s.weightHigh then s.weightHigh = s.weight end
end

-- Automatische Werte aus Rasse + Geschlecht.
function ns:ApplyAutoBody()
    local s = ns.state
    local d, token = raceData()
    local sex = UnitSex("player") or 2
    s.race, s.sex = token, sex
    -- Geschlecht verschiebt die Spanne (Frauen tendenziell etwas zierlicher).
    local lo, hi = 0, 1
    if sex == 3 then hi = 0.72 elseif sex == 2 then lo = 0.28 end
    local height = d.minH + (d.maxH - d.minH) * (lo + math.random() * (hi - lo))
    s.height = ns.Round(height)
    s.idealWeight = idealForHeight(d, s.height)
    s.weight = ns.Round(s.idealWeight * (0.92 + math.random() * 0.16))  -- +-8 % ums Ideal
    s.weightLow, s.weightHigh = s.weight, s.weight
    s.bodySetup = true
end

-- Manuelle Eingabe (Größe cm, Gewicht kg).
function ns:SetManualBody(height, weight)
    local s = ns.state
    local d, token = raceData()
    s.race, s.sex = token, (UnitSex("player") or 2)
    s.height = ns.Clamp(ns.Round(tonumber(height) or d.minH), 50, 400)
    s.idealWeight = idealForHeight(d, s.height)
    s.weight = ns.Clamp(ns.Round(tonumber(weight) or s.idealWeight), ns.cfg.weightMin, ns.cfg.weightMax)
    s.weightLow, s.weightHigh = s.weight, s.weight
    s.bodySetup = true
end

function ns:GetHeight() return ns.Round(ns.state.height or 0) end
function ns:GetWeight() return ns.Round(ns.state.weight or ns.cfg.weightStart) end
function ns:GetWeightLow() return ns.Round(ns.state.weightLow or ns.state.weight or 0) end
function ns:GetWeightHigh() return ns.Round(ns.state.weightHigh or ns.state.weight or 0) end

-- Statur auf Basis des ECHTEN BMI, rassen-normalisiert.
-- realBMI = kg / (m^2); verglichen mit dem rassentypischen Referenz-BMI
-- (Mitte der Rassenspanne). So ist ein 240-kg-Tauren "Normal gebaut", und die
-- Schwellen entsprechen den realen WHO-BMI-Baendern (Normal ~18.5-25 usw.).
local function refBMI(d)
    local mh = ((d.minH + d.maxH) / 2) / 100
    local mw = (d.minW + d.maxW) / 2
    return mw / (mh * mh)
end

function ns:GetBMI()
    local s = ns.state
    local h = math.max(0.5, (s.height or 175) / 100)
    return (s.weight or ns.cfg.weightStart) / (h * h)
end

local STATURE = {
    { 1.50, "ST_OBESE",   {1.0,0.4,0.3} },   -- ~ BMI 37+
    { 1.30, "ST_PORTLY",  {1.0,0.6,0.3} },   -- ~ BMI 32-37
    { 1.16, "ST_PLUMP",   {1.0,0.8,0.3} },   -- ~ BMI 28.5-32
    { 1.04, "ST_STURDY",  {0.8,1.0,0.5} },   -- ~ BMI 25.5-28.5 (kraeftig/leicht ueber)
    { 0.92, "ST_AVERAGE", {0.4,1.0,0.4} },   -- ~ BMI 22.5-25.5 (normal)
    { 0.82, "ST_ATHLETIC",{0.5,1.0,0.7} },   -- ~ BMI 20-22.5
    { 0.72, "ST_WIRY",    {0.7,0.9,1.0} },   -- ~ BMI 17.7-20
    { 0.00, "ST_THIN",    {0.6,0.8,1.0} },   -- darunter
}
function ns:GetStature()
    local d = raceData()
    local f = ns:GetBMI() / refBMI(d)
    for _, st in ipairs(STATURE) do
        if f >= st[1] then return ns.L[st[2]], st[3] end
    end
    return ns.L.ST_AVERAGE, {0.4,1.0,0.4}
end

-- Aus ns:ConsumeItem.
function ns:OnConsumeWeight(data)
    local c, s = self.cfg, self.state
    if not s.weight then s.weight = c.weightStart end
    local gain = 0
    if data.kind == "food" then
        gain = (data.fill or 0) * c.weightFoodGain
        if data.dep == "ZUCKER" then gain = gain * c.weightSugarFactor end
    elseif data.dep == "ALKOHOL" then
        gain = (data.fill or 0) * c.weightFoodGain
    end
    if gain > 0 then
        s.weight = ns.Clamp(s.weight + gain, c.weightMin, c.weightMax)
        track()
    end
end

-- Bewegung / Schwimmen / Kampf verbrennen Gewicht; Strecke wird mitgezählt.
local function BodyTick()
    local s, c = ns.state, ns.cfg
    if not s.weight then s.weight = c.weightStart end
    local sp = (GetUnitSpeed and GetUnitSpeed("player")) or 0
    if type(sp) ~= "number" then sp = 0 end

    if sp > 0.1 then
        s.distance = (s.distance or 0) + sp * CORE_SECONDS
        local burn = c.weightMoveBurn
        if IsSwimming and IsSwimming() then burn = c.weightSwimBurn end
        s.weight = ns.Clamp(s.weight - burn, c.weightMin, c.weightMax)
        track()
    end
    if UnitAffectingCombat and UnitAffectingCombat("player") then
        s.weight = ns.Clamp(s.weight - c.weightCombatBurn, c.weightMin, c.weightMax)
        track()
    end
end

ns:OnCoreTick(BodyTick)
