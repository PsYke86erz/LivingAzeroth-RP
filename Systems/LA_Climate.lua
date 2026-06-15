-- LA_Climate.lua
-- Gefühlte Temperatur nach klaren Prioritäten (Atmosphaere vor Bestrafung):
--   1. Waermequellen (Gasthaus/Stadt/Schmiede)  -> ueberschreiben Kaelte
--   2. Gebiets-Temperatur
--   3. Kleidung (volle Ruestung schuetzt deutlich; Brust/Beine/Schultern zaehlen mehr)
--   4. Bewegung (haelt warm)
--   5. Kampf (erzeugt Waerme)
--   6. Krankheiten (Erkaeltung -> kaelteempfindlich, Fieber -> heiss)
--   7. Tageszeit (nachts kuehler)
-- Reines RP. Ueberhitzung ist selten, Frieren in voller Ruestung darf nicht passieren.

local ADDON, ns = ...

-- Anzeige-Skala: gefühlte Temperatur und Kleidungs-Wärmewerte teilen sich
-- DIESELBE Skala, damit die Tooltip-Zahlen zum Kälte-HUD passen.
-- (feels ~ -4..+4 intern -> Anzeige ~ -40..+40, ein Ausrüstungsteil +2..+8)
ns.TEMP_SCALE = 10

----------------------------------------------------------------------
-- 2. ZONEN-KLIMA: jede Zone hat einen Klimatyp (env + Wetterprofil).
--    Deckt Classic (EK + Kalimdor) und TBC (Scherbenwelt) ab.
----------------------------------------------------------------------
-- Klimatypen: Basistemperatur + Wettergewichte.
local CLIMATE_DEF = {
    temperate = { env=0, },
    cold      = { env=-2, },
    frozen    = { env=-3, },
    hot       = { env=2, },
    arid      = { env=2, },
    volcanic  = { env=3, },
    tropical  = { env=1, },
    swamp     = { env=0, },
}

-- Zone (lokalisiert, lowercase) -> Klimatyp. DE + EN.
local ZONE_CLIMATE = {
    -- Oestliche Koenigreiche
    ["elwynn forest"]="temperate", ["wald von elwynn"]="temperate",
    ["westfall"]="temperate",
    ["redridge mountains"]="temperate", ["rotkammgebirge"]="temperate",
    ["duskwood"]="swamp", ["dämmerwald"]="swamp",
    ["stranglethorn vale"]="tropical", ["schlingendorntal"]="tropical",
    ["northern stranglethorn"]="tropical", ["the cape of stranglethorn"]="tropical",
    ["dun morogh"]="cold",
    ["loch modan"]="temperate",
    ["wetlands"]="swamp", ["sumpfland"]="swamp",
    ["arathi highlands"]="temperate", ["arathihochland"]="temperate",
    ["hillsbrad foothills"]="temperate", ["vorgebirge des hügellands"]="temperate",
    ["alterac mountains"]="cold", ["alteracgebirge"]="cold",
    ["silverpine forest"]="temperate", ["silberwald"]="temperate",
    ["tirisfal glades"]="temperate", ["tirisfal"]="temperate",
    ["western plaguelands"]="temperate", ["westliche pestländer"]="temperate",
    ["eastern plaguelands"]="temperate", ["östliche pestländer"]="temperate",
    ["the hinterlands"]="temperate", ["hinterland"]="temperate",
    ["badlands"]="arid", ["ödland"]="arid",
    ["searing gorge"]="volcanic", ["sengende schlucht"]="volcanic",
    ["burning steppes"]="volcanic", ["brennende steppe"]="volcanic",
    ["swamp of sorrows"]="swamp", ["sumpf des leids"]="swamp",
    ["blasted lands"]="arid", ["verwüstete lande"]="arid",
    ["deadwind pass"]="temperate", ["geisterlande"]="temperate", ["todesschattental"]="temperate",
    ["stormwind city"]="temperate", ["stormwind"]="temperate", ["sturmwind"]="temperate",
    ["ironforge"]="cold", ["eisenschmiede"]="cold",
    ["undercity"]="temperate", ["unterstadt"]="temperate",
    ["stonewrought dam"]="cold",
    -- Kalimdor
    ["durotar"]="hot",
    ["mulgore"]="temperate",
    ["the barrens"]="hot", ["brachland"]="hot",
    ["northern barrens"]="hot", ["southern barrens"]="hot",
    ["stonetalon mountains"]="temperate", ["steinkrallengebirge"]="temperate",
    ["ashenvale"]="temperate", ["eschental"]="temperate",
    ["thousand needles"]="arid", ["tausend nadeln"]="arid",
    ["desolace"]="arid",
    ["feralas"]="tropical",
    ["dustwallow marsh"]="swamp", ["düstermarschen"]="swamp",
    ["tanaris"]="arid",
    ["un'goro crater"]="tropical", ["krater von un'goro"]="tropical",
    ["silithus"]="arid",
    ["felwood"]="temperate", ["teufelswald"]="temperate",
    ["winterspring"]="frozen", ["winterquell"]="frozen",
    ["moonglade"]="cold", ["mondlichtung"]="cold",
    ["azshara"]="temperate",
    ["darkshore"]="temperate", ["dunkelküste"]="temperate",
    ["teldrassil"]="temperate",
    ["darnassus"]="temperate",
    ["bloodmyst isle"]="temperate", ["blutmythosinsel"]="temperate",
    ["azuremyst isle"]="temperate", ["azurmythosinsel"]="temperate",
    ["the exodar"]="temperate", ["die exodar"]="temperate",
    ["orgrimmar"]="hot",
    ["thunder bluff"]="temperate", ["donnerfels"]="temperate",
    -- Scherbenwelt (TBC)
    ["hellfire peninsula"]="hot", ["höllenfeuerhalbinsel"]="hot",
    ["zangarmarsh"]="swamp", ["zangarmarschen"]="swamp",
    ["terokkar forest"]="temperate", ["wald von terokkar"]="temperate",
    ["nagrand"]="temperate",
    ["blade's edge mountains"]="cold", ["schergrat"]="cold",
    ["netherstorm"]="temperate", ["nethersturm"]="temperate",
    ["shadowmoon valley"]="volcanic", ["schattenmondtal"]="volcanic",
    ["shattrath city"]="temperate", ["shattrath"]="temperate",
}

local HOT_WORDS  = { "lava","geschmolzen","molten","schwarzfels","blackrock","magma",
                     "glut","ragnaros","feuerschlund","feuersee" }
local COLD_WORDS = { "eis","frost","gefroren","frozen","schnee","snow","gletscher",
                     "glacier","eiskrallental","frostmane" }
-- 1. Waermequellen-Stichworte (Subzone/Minimap)
local WARMTH_WORDS = { "gasthaus","gasthof","inn","taverne","tavern","schmiede","forge",
                       "kanonenschmiede","great forge","lagerfeuer","campfire","feuerstelle" }

local function findWord(text, list)
    if not text then return false end
    text = text:lower()
    for _, w in ipairs(list) do if text:find(w, 1, true) then return true end end
    return false
end

local function zoneText()
    local zone = (GetRealZoneText and GetRealZoneText()) or ""
    local sub  = (GetSubZoneText and GetSubZoneText()) or ""
    local mini = (GetMinimapZoneText and GetMinimapZoneText()) or ""
    return zone, sub, mini, (zone .. " " .. sub .. " " .. mini)
end

-- Klimatyp der aktuellen Zone (Default temperate, wenn unbekannt).
local function zoneClimate()
    local zone = select(1, zoneText())
    return CLIMATE_DEF[ZONE_CLIMATE[zone:lower()] or "temperate"] or CLIMATE_DEF.temperate
end

local function zoneTemp()
    local _, _, _, probe = zoneText()
    local env = zoneClimate().env
    if findWord(probe, HOT_WORDS)  then env = math.max(env, 3) end
    if findWord(probe, COLD_WORDS) then env = math.min(env, -3) end
    return env
end

-- 1. Waermequelle aktiv? IsResting deckt Gasthaeuser UND Hauptstaedte ab.
local function warmthSource()
    if IsResting and IsResting() then return true end
    local _, _, _, probe = zoneText()
    return findWord(probe, WARMTH_WORDS)
end


----------------------------------------------------------------------
-- 3. KLEIDUNGS-ISOLATION (volle Ruestung schuetzt deutlich)
----------------------------------------------------------------------
local WARM_WORDS = { "fell","pelz","fur","winter","wolle","wool","dick","heavy",
                     "bär","bear","mantel","frostgewendet","gefüttert","warm" }
local COOL_WORDS = { "leicht","light","leinen","linen","seide","silk","sommer","dünn" }

-- Slot-Gewichte: Brust/Beine/Schultern zaehlen am meisten.
local SLOT_WEIGHT = {
    [1]=1.5,  -- Kopf
    [3]=2.0,  -- Schultern
    [5]=3.0,  -- Brust
    [6]=1.0,  -- Guertel
    [7]=2.5,  -- Beine
    [8]=1.0,  -- Fuesse
    [9]=0.8,  -- Handgelenke
    [10]=0.8, -- Haende
    [15]=1.5, -- Umhang
}
-- Materialschutz pro Gewichtspunkt. Bewusst hoch: schon Stoff-Vollausruestung
-- waermt genug - niemand muss sich extra umziehen. Material = Bonus, nicht Pflicht.
local MATERIAL = { [1]=0.17, [2]=0.19, [3]=0.21, [4]=0.24 }

-- equipLoc -> Gewicht (fuer den Item-Tooltip, wo der Slot noch nicht bekannt ist)
local INVTYPE_WEIGHT = {
    INVTYPE_HEAD=1.5, INVTYPE_SHOULDER=2.0, INVTYPE_CHEST=3.0, INVTYPE_ROBE=3.0,
    INVTYPE_WAIST=1.0, INVTYPE_LEGS=2.5, INVTYPE_FEET=1.0, INVTYPE_WRIST=0.8,
    INVTYPE_HAND=0.8, INVTYPE_CLOAK=1.5,
}

-- Waermebeitrag eines einzelnen Ausruestungsteils.
local function pieceWarmth(name, classID, subclassID, weight)
    local w = 0
    if classID == 4 and MATERIAL[subclassID] then
        w = MATERIAL[subclassID] * weight
    else
        w = 0.05 * weight   -- Schmuck/sonstiges: minimal
    end
    if findWord(name, WARM_WORDS) then w = w + 0.20 end
    if findWord(name, COOL_WORDS) then w = w - 0.05 end
    return w
end

local function insulation()
    local total = 0
    for slot, weight in pairs(SLOT_WEIGHT) do
        local id = GetInventoryItemID and GetInventoryItemID("player", slot)
        if id then
            local name, _, _, _, _, _, _, _, _, _, _, classID, subclassID = GetItemInfo(id)
            if name then total = total + pieceWarmth(name, classID, subclassID, weight) end
        end
    end
    return ns.Clamp(total, 0, 3.2)   -- nie negativ: Kleidung kann nur schuetzen
end

-- Fuer den Item-Tooltip: Waermewert (+X) und Schutz-Stufe eines Ausruestungsteils.
-- Gibt nil zurueck, wenn das Item keine tragbare Ruestung/Kleidung ist.
function ns:GetItemWarmth(itemID)
    local name, _, _, _, _, _, _, _, equipLoc, _, _, classID, subclassID = GetItemInfo(itemID)
    if not name then return nil end
    local weight = INVTYPE_WEIGHT[equipLoc or ""]
    if not weight then return nil end   -- kein waermerelevanter Ausruestungsslot
    local w = pieceWarmth(name, classID, subclassID, weight)
    local points = math.max(0, math.floor(w * ns.TEMP_SCALE + 0.5))
    local level
    if w < 0.25 then level = ns.L.WARMTH_LOW
    elseif w < 0.45 then level = ns.L.WARMTH_MED
    elseif w < 0.65 then level = ns.L.WARMTH_GOOD
    else level = ns.L.WARMTH_HIGH end
    return points, level
end

----------------------------------------------------------------------
-- 4./5. BEWEGUNG & KAMPF erzeugen Waerme (transient)
----------------------------------------------------------------------
local moveSeconds, combatWarmth, activeWarmth = 0, 0, 0
local CORE_SECONDS = 5

local function bodyHeat()
    local moving = ((GetUnitSpeed and GetUnitSpeed("player")) or 0) > 0.1
    if moving then moveSeconds = moveSeconds + CORE_SECONDS
    else moveSeconds = math.max(0, moveSeconds - CORE_SECONDS * 2) end
    -- erst nach ~60 s Bewegung baut sich Waerme auf
    local moveHeat = moveSeconds >= 60 and math.min(0.8, (moveSeconds - 60) / 120 + 0.2) or 0

    if UnitAffectingCombat and UnitAffectingCombat("player") then
        combatWarmth = math.min(0.3, combatWarmth + 0.15)   -- Kampf wärmt nur leicht
    else
        combatWarmth = math.max(0, combatWarmth - 0.3)      -- und kühlt schnell wieder ab
    end
    activeWarmth = moveHeat + combatWarmth
    return activeWarmth
end

-- 6. Krankheits-Einfluss
local function diseaseTemp()
    local d = 0
    if ns.HasDisease then
        if ns:HasDisease("COLD")  then d = d - 0.6 end   -- kaelteempfindlich
        if ns:HasDisease("FEVER") then d = d + 1.0 end   -- Fieber: heiss
        if ns:HasDisease("INFECTION") then d = d + 0.8 end -- Wundfieber: fiebrig
        if ns:HasDisease("HEAT")  then d = d + 0.4 end
    end
    return d
end

----------------------------------------------------------------------
-- GEFUEHLTE TEMPERATUR nach Prioritaeten
----------------------------------------------------------------------
function ns:UpdateClimate()
    local env = zoneTemp()
    if IsSwimming and IsSwimming() then env = env - 2 end

    -- KERN: Kleidung ISOLIERT gegen Kälte - sie heizt nicht in neutralem/warmem
    -- Klima. In der Kälte wärmt sie (höchstens bis "angenehm"); ist es ohnehin
    -- mild oder heiß, bringt Rüstung keine Zusatzhitze (kein Schwitzen in Ironforge).
    local base
    if env < 0 then
        base = math.min(env + insulation(), 0.5)
    else
        base = env
    end

    -- Obendrauf: Wetter (im Freien), Körperwärme, Krankheit, Tageszeit.
    local feels = base + bodyHeat() + diseaseTemp()
    if ns.IsNight and ns:IsNight() then
        feels = feels - (self.cfg.nightTempDrop or 0)
    end

    -- Feuer-/Frostschutztrank: temporäres Wärmegefühl / Kälteresistenz.
    if self.state.warmShield and self.state.warmShield > time() then
        feels = feels + 1.5
    end

    -- 1. Wärmequelle überschreibt Kälte: am Feuer/Gasthaus mind. "Angenehm".
    if warmthSource() then feels = math.max(feels, 0.3) end

    -- Sanftes Gleiten zum Zielwert statt harter Sprung: Betritt man ein Gasthaus,
    -- wird einem allmählich wärmer, statt dass die Zahl sofort umspringt.
    self.state.tempTarget = feels
    local cur = self.state.temp
    if cur == nil then
        cur = feels                                  -- erster Aufruf: direkt setzen
    else
        local step = self.cfg.climateStep or 0.4
        if cur < feels then cur = math.min(feels, cur + step)
        elseif cur > feels then cur = math.max(feels, cur - step) end
    end
    self.state.temp = cur
    return cur
end

-- Stufen (Frierend ... Ueberhitzt). Ueberhitzt erst bei wirklich hoher Belastung.
local STAGES = {
    { -2.5, "CL_FREEZING", {0.35,0.60,1.00} },   -- Blau  = kalt
    { -1.0, "CL_COOL",     {0.35,0.60,1.00} },   -- Blau  = kalt
    { -0.5, "CL_PLEASANT", {0.40,0.90,0.45} },   -- Gruen = angenehm
    {  1.5, "CL_WARM",     {1.00,0.82,0.25} },   -- Gelb  = schwitzend
    {  2.5, "CL_SWEATING", {1.00,0.82,0.25} },   -- Gelb  = schwitzend
    {  3.5, "CL_OVERHEAT", {1.00,0.35,0.25} },   -- Rot   = ueberhitzt
}
function ns:GetClimateStage()
    local t = self.state.temp or 0
    local picked = STAGES[1]                       -- Default = kaelteste Stufe (t unter allen Schwellen)
    for _, s in ipairs(STAGES) do if t >= s[1] then picked = s end end
    return ns.L[picked[2]], picked[3], t
end

-- Ist es gerade wirklich frierend / ueberhitzt? (fuer konsistente Emotes)
function ns:IsFreezing() return (self.state.temp or 0) < -2.5 end
function ns:IsOverheated() return (self.state.temp or 0) >= 3.5 end

function ns:GetClimateDecay()
    local t = self.state.temp or 0
    local hungerMult, thirstMult = 1, 1
    if t <= -2.5 then hungerMult = 1.4
    elseif t <= -1 then hungerMult = 1.15 end
    if t >= 3.5 then thirstMult = 1.5
    elseif t >= 1.5 then thirstMult = 1.2 end
    return hungerMult, thirstMult
end

----------------------------------------------------------------------
-- CORE-TICK: neu berechnen + SELTENE, konsistente Emotes
----------------------------------------------------------------------
local function ClimateCoreTick()
    ns:UpdateClimate()
    if not ns.cfg.emotesEnabled or InCombatLockdown() then return end
    -- Emote nur, wenn die Anzeige WIRKLICH frierend/ueberhitzt zeigt, und sehr selten.
    if ns:IsFreezing() and ns.Ready("climate_cold", ns.cfg.climateEmoteCooldown) then
        DoEmote("cold")
    elseif ns:IsOverheated() and ns.Ready("climate_hot", ns.cfg.climateEmoteCooldown) then
        DoEmote("sweat")
    end
end

ns:OnCoreTick(ClimateCoreTick)
