-- LA_Weight.lua
-- Körpergewicht als RP-Gimmick (kg). Steigt durchs Essen (Süsses und Alkohol
-- stärker), sinkt durch Bewegung. Bewegung wird sauber über GetUnitSpeed erfasst.
-- Daraus ergibt sich eine Kategorie: Untergewicht / Normal / Übergewicht / Fettleibig.
-- Reines Flavor - kein Eingriff in echte Spielwerte.

local ADDON, ns = ...

-- Aus ns:ConsumeItem aufgerufen.
function ns:OnConsumeWeight(data)
    local c, s = self.cfg, self.state
    if not s.weight then s.weight = c.weightStart end
    local gain = 0
    if data.kind == "food" then
        gain = (data.fill or 0) * c.weightFoodGain
        if data.dep == "ZUCKER" then gain = gain * c.weightSugarFactor end
    elseif data.dep == "ALKOHOL" then
        gain = (data.fill or 0) * c.weightFoodGain   -- Bierbauch
    end
    if gain > 0 then
        s.weight = ns.Clamp(s.weight + gain, c.weightMin, c.weightMax)
    end
end

-- Bewegung verbrennt Gewicht (Core-Tick).
local function WeightTick()
    local s, c = ns.state, ns.cfg
    if not s.weight then s.weight = c.weightStart end
    local sp = (GetUnitSpeed and GetUnitSpeed("player")) or 0
    if type(sp) == "number" and sp > 0.1 then
        s.weight = ns.Clamp(s.weight - c.weightMoveBurn, c.weightMin, c.weightMax)
    end
end

function ns:GetWeight()
    return ns.Round(self.state.weight or self.cfg.weightStart)
end

-- Kategorie + Farbe (grün = normal, sonst gelblich/rötlich).
function ns:GetWeightCategory()
    local w = self.state.weight or self.cfg.weightStart
    if w < self.cfg.weightUnder then return ns.L.WGT_UNDER,  {0.6,0.8,1.0} end
    if w < self.cfg.weightOver  then return ns.L.WGT_NORMAL, {0.4,1.0,0.4} end
    if w < self.cfg.weightObese then return ns.L.WGT_OVER,   {1.0,0.8,0.3} end
    return ns.L.WGT_OBESE, {1.0,0.5,0.3}
end

ns:OnCoreTick(WeightTick)
