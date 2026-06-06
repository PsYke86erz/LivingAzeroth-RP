-- LA_Climate.lua
-- Layer 4: Temperatur. Gefühlte Temperatur = Zonenklima + Kleidungs-Isolation.
-- Reines RP - kein Eingriff ins echte Spiel.
--
-- Zonen werden über GetRealZoneText() (lokalisiert) erkannt, DE + EN abgedeckt.
-- Subzonen-Keywords (Lava/Eis/Blackrock...) verstärken Extreme.
-- Kleidung: getragene Rüstung wird gescannt - Pelz/Winter wärmt, Leinen/Seide kühlt,
-- Platte staut Hitze. Warme Kleidung in der Kälte = gut, in der Hitze = Backofen.

local ADDON, ns = ...

----------------------------------------------------------------------
-- ZONEN-KLIMA (-3 = eisig ... 0 = gemäßigt ... +3 = glühend)
----------------------------------------------------------------------
local ZONE_TEMP = {
    -- kalt
    ["dun morogh"]=-2, ["alteracgebirge"]=-2, ["alterac mountains"]=-2,
    ["winterquell"]=-3, ["winterspring"]=-3,
    -- heiß
    ["sengende schlucht"]=3, ["searing gorge"]=3,
    ["brennende steppe"]=3, ["burning steppes"]=3,
    ["tanaris"]=2, ["krater von un'goro"]=2, ["un'goro crater"]=2,
    ["silithus"]=2, ["ödland"]=1, ["badlands"]=1,
    ["durotar"]=1, ["brachland"]=1, ["the barrens"]=1,
    ["verwüstete lande"]=1, ["blasted lands"]=1,
    ["tausend nadeln"]=1, ["thousand needles"]=1,
}

local HOT_WORDS  = { "lava","geschmolzen","molten","schwarzfels","blackrock","magma",
                     "glut","ragnaros","feuerschlund","feuersee" }
local COLD_WORDS = { "eis","frost","gefroren","frozen","schnee","snow","gletscher",
                     "glacier","eiskrallental","frostmane" }

local function findWord(text, list)
    if not text then return false end
    text = text:lower()
    for _, w in ipairs(list) do if text:find(w, 1, true) then return true end end
    return false
end

local function zoneTemp()
    local zone = (GetRealZoneText and GetRealZoneText()) or ""
    local env = ZONE_TEMP[zone:lower()] or 0
    local sub = (GetSubZoneText and GetSubZoneText()) or ""
    local mini = (GetMinimapZoneText and GetMinimapZoneText()) or ""
    local probe = zone .. " " .. sub .. " " .. mini
    if findWord(probe, HOT_WORDS)  then env = math.max(env, 3) end
    if findWord(probe, COLD_WORDS) then env = math.min(env, -3) end
    return env
end

----------------------------------------------------------------------
-- KLEIDUNGS-ISOLATION
----------------------------------------------------------------------
local WARM_WORDS = { "fell","pelz","fur","winter","wolle","wool","dick","heavy",
                     "bär","bear","mantel","frostgewendet","gefüttert","warm" }
local COOL_WORDS = { "leicht","light","leinen","linen","seide","silk","sommer","dünn" }

local ARMOR_SLOTS = { 1, 3, 5, 6, 7, 8, 9, 10, 15 }  -- Kopf..Umhang

local function insulation()
    local total = 0
    for _, slot in ipairs(ARMOR_SLOTS) do
        local id = GetInventoryItemID and GetInventoryItemID("player", slot)
        if id then
            local name, _, _, _, _, _, _, _, _, _, _, classID, subclassID = GetItemInfo(id)
            if name then
                if findWord(name, WARM_WORDS) then total = total + 0.30 end
                if findWord(name, COOL_WORDS) then total = total - 0.10 end
                if classID == 4 then  -- Rüstung
                    if subclassID == 1 then total = total - 0.04      -- Stoff: friert
                    elseif subclassID == 2 then total = total + 0.08  -- Leder: wärmt
                    elseif subclassID == 3 then total = total + 0.04  -- Kette
                    elseif subclassID == 4 then total = total + 0.04  -- Platte (staut Hitze)
                    end
                end
            end
        end
    end
    return ns.Clamp(total, -1, 3)
end

----------------------------------------------------------------------
-- GEFÜHLTE TEMPERATUR + STUFE
----------------------------------------------------------------------
function ns:UpdateClimate()
    local env = zoneTemp()
    -- Im Wasser kühlt man aus. Im warmen Tanaris erfrischend, im Meer/gemäßigt kalt.
    if IsSwimming and IsSwimming() then
        env = env - 3
    end
    local feels = env + insulation()
    if ns.IsNight and ns:IsNight() then
        feels = feels - (self.cfg.nightTempDrop or 0)   -- nachts kälter
    end
    self.state.temp = feels
    return feels
end

-- Stufe als Text + Farbe + Decay-Einfluss
local STAGES = {
    { -2, "Frierend",  {0.5,0.7,1.0} },
    { -1, "Kühl",      {0.7,0.85,1.0} },
    {  0, "Angenehm",  {0.6,1.0,0.6} },
    {  1, "Warm",      {1.0,0.8,0.4} },
    {  2, "Überhitzt", {1.0,0.5,0.3} },
}

function ns:GetClimateStage()
    local t = self.state.temp or 0
    local picked = STAGES[3]
    for _, s in ipairs(STAGES) do
        if t >= s[1] then picked = s end
    end
    return picked[2], picked[3], t
end

-- Multiplikatoren auf Bedürfnis-Decay (Kälte -> mehr Hunger, Hitze -> mehr Durst)
function ns:GetClimateDecay()
    local t = self.state.temp or 0
    local hungerMult, thirstMult = 1, 1
    if t <= -2 then hungerMult = 1.5
    elseif t <= -1 then hungerMult = 1.2 end
    if t >= 2 then thirstMult = 1.6
    elseif t >= 1 then thirstMult = 1.25 end
    return hungerMult, thirstMult
end

----------------------------------------------------------------------
-- CORE-TICK: neu berechnen + Emotes bei Extremen
----------------------------------------------------------------------
local function ClimateCoreTick()
    local t = ns:UpdateClimate()
    if not ns.cfg.emotesEnabled or InCombatLockdown() then return end
    if t <= -2 and ns.Ready("climate_cold", 120) then
        DoEmote("cold")
    elseif t >= 2 and ns.Ready("climate_hot", 120) then
        DoEmote("sweat")
    end
end

ns:OnCoreTick(ClimateCoreTick)
