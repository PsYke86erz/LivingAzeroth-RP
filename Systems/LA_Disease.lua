-- LA_Disease.lua
-- RP-Krankheiten OHNE jeden Spieleffekt - reine Immersion. Sie entstehen
-- zufällig unter passenden Bedingungen, zeigen Symptome (Emotes/Tooltip) und
-- heilen mit der Zeit, schneller mit Ruhe und passender Pflege (Speisen).
--   Erkältung        - Kälte / Schwimmen / Schlafmangel
--   Verdorbener Magen - viel Alkohol oder Zucker
--   Sonnenstich       - Hitze
--   Tropenfieber      - Kämpfe in Dschungel-/Sumpfgebieten (selten)

local ADDON, ns = ...
local L = ns.L

local NAME = { COLD="D_COLD", GUT="D_GUT", HEAT="D_HEAT", FEVER="D_FEVER", INFECTION="D_INFECTION" }
local GET  = { COLD="DA_COLD", GUT="DA_GUT", HEAT="DA_HEAT", FEVER="DA_FEVER", INFECTION="DA_INFECTION" }
local SYMPTOM_EMOTE = { COLD="cough", GUT="bored", HEAT="sweat", FEVER="cough", INFECTION="groan" }
-- Icons für die Effekt-Reihe (Krankheiten = schädliche Effekte, roter Ring).
local ICON = {
    COLD      = "Interface\\Icons\\Spell_Frost_FrostShock",
    GUT       = "Interface\\Icons\\Ability_Creature_Poison_06",
    HEAT      = "Interface\\Icons\\Spell_Fire_Fire",
    FEVER     = "Interface\\Icons\\Spell_Nature_NullifyDisease",
    INFECTION = "Interface\\Icons\\Spell_Shadow_PlagueCloud",
}

-- Dschungel-/Sumpf-Zonen (DE + EN) für Tropenfieber.
local JUNGLE = {
    ["schlingendorntal"]=true, ["stranglethorn vale"]=true, ["northern stranglethorn"]=true,
    ["sumpfland"]=true, ["wetlands"]=true, ["sumpf des elends"]=true, ["swamp of sorrows"]=true,
    ["las"]=true, ["un'goro"]=true, ["un'goro-krater"]=true, ["un'goro crater"]=true,
    ["zangarmarschen"]=true, ["zangarmarsh"]=true,
}

local function diseases() ns.state.diseases = ns.state.diseases or {}; return ns.state.diseases end

function ns:HasDisease(key) return diseases()[key] ~= nil end
function ns:HasAnyDisease()
    for _ in pairs(diseases()) do return true end
    return false
end

function ns:GiveDisease(key)
    local d = diseases()
    if d[key] then return end
    d[key] = time()
    ns.state.lastSickPlayed = ns.state.playSeconds or 0   -- Cooldown-Anker
    ns.Print(L[GET[key]])
    if ns.LogEvent then ns:LogEvent(L.EV_SICK:format(L[NAME[key]])) end
    if ns.NarrativeEvent then ns:NarrativeEvent("SICK", { sick = L[NAME[key]] }) end
end

-- Hoechstens eine NEUE Krankheit pro Cooldown-Fenster (echte Spielzeit).
local function canGetSick()
    local last = ns.state.lastSickPlayed
    if not last then return true end
    local now = ns.state.playSeconds or 0
    return (now - last) >= (ns.cfg.sickCooldownHours or 24) * 3600
end

function ns:CureDisease(key)
    local d = diseases()
    if not d[key] then return end
    d[key] = nil
    ns.Print(L.DA_CURE:format(L[NAME[key]]))
    if ns.NarrativeEvent then ns:NarrativeEvent("CURED", { sick = L[NAME[key]] }) end
    if ns.BumpTrait then ns:BumpTrait("cured") end
end

function ns:GetDiseaseNames()
    local out = {}
    for key in pairs(diseases()) do out[#out+1] = L[NAME[key]] end
    return out
end

-- Aktive Krankheiten als Effekt-Einträge (für die HUD-Effektreihe): immer "bad".
function ns:GetActiveDiseases()
    local out = {}
    for key in pairs(diseases()) do
        out[#out+1] = {
            key  = key,
            name = L[NAME[key]],
            icon = ICON[key] or "Interface\\Icons\\Spell_Nature_NullifyDisease",
            desc = L[GET[key]],
            bad  = true,
        }
    end
    return out
end

-- Aus ns:ConsumeItem: passende Pflege heilt mit guter Chance.
function ns:OnConsumeCure(data)
    if not data then return end
    if data.curesCold and ns:HasDisease("COLD") and math.random() < 0.5 then ns:CureDisease("COLD") end
    if data.curesGut  and ns:HasDisease("GUT")  and math.random() < 0.5 then ns:CureDisease("GUT")  end
    if data.curesFever and ns:HasDisease("FEVER") and math.random() < 0.6 then ns:CureDisease("FEVER") end
    -- Heisse Getränke helfen allgemein etwas gegen Erkältung.
    if data.hot and ns:HasDisease("COLD") and math.random() < 0.25 then ns:CureDisease("COLD") end
end

local function inJungle()
    local z = (GetRealZoneText and GetRealZoneText()) or ""
    return JUNGLE[z:lower()] == true
end

-- Long-Tick: Ansteckung und Genesung.
local function DiseaseLongTick()
    local s, c = ns.state, ns.cfg
    local d = diseases()
    -- Moral-Moderation: hohe Moral -> neue Leiden seltener; tiefe -> anfälliger.
    local sickF = (ns.SickChanceFactor and ns:SickChanceFactor()) or 1
    -- Wer schon einiges überstanden hat, steckt Neues besser weg.
    if ns.HasTrait and ns:HasTrait("TOUGH") then sickF = sickF * 0.85 end

    -- Genesung (Zeit; schneller bei Ruhe)
    local recover = c.sickRecoverChance
    if IsResting and IsResting() then recover = recover + 0.12 end
    for key in pairs(d) do
        -- Hitze/Kälte vergeht schneller, wenn die Ursache weg ist
        local cured = math.random() < recover
        if key == "COLD" and (s.temp or 0) > 0 then cured = cured or (math.random() < 0.08) end
        if key == "HEAT" and (s.temp or 0) < 1 then cured = cured or (math.random() < 0.12) end
        if cured then ns:CureDisease(key) end
    end

    -- Hoechstens 1x krank pro Cooldown-Fenster - sonst wirkt es uebertrieben.
    if not canGetSick() then return end

    -- Ansteckung nur, wenn man nicht ohnehin schon dasselbe hat.
    -- Erkaeltung durch echte Kaelte, Schwimmen oder Erschoepfung.
    if not d.COLD and ((s.temp or 0) <= -2 or (IsSwimming and IsSwimming()) or s.fatigue < 20) then
        if math.random() < c.sickColdChance * sickF then ns:GiveDisease("COLD") end
    end
    if not d.GUT then
        local dep = s.dependencies or {}
        if (dep.ALKOHOL or 0) > 40 or (dep.ZUCKER or 0) > 40 then
            if math.random() < c.sickGutChance * sickF then ns:GiveDisease("GUT") end
        end
    end
    if not d.HEAT and (s.temp or 0) >= 2 then
        if math.random() < c.sickHeatChance * sickF then ns:GiveDisease("HEAT") end
    end
    if not d.FEVER and inJungle() and UnitAffectingCombat and UnitAffectingCombat("player") then
        if math.random() < 0.03 * sickF then ns:GiveDisease("FEVER") end
    end
    -- Selten: Wundfieber/Infektion durch den Kontakt mit Mobs im Kampf.
    if not d.INFECTION and UnitAffectingCombat and UnitAffectingCombat("player") then
        if math.random() < (c.sickInfectionChance or 0.012) * sickF then ns:GiveDisease("INFECTION") end
    end
end

-- Core-Tick: Symptom-Emotes (gedrosselt).
local function DiseaseCoreTick()
    if not ns.cfg.emotesEnabled then return end
    if InCombatLockdown() or (UnitAffectingCombat and UnitAffectingCombat("player")) then return end
    for key in pairs(diseases()) do
        if ns.Ready("sick_" .. key, 130) then
            local e = SYMPTOM_EMOTE[key]
            if e then DoEmote(e) end
            break
        end
    end
end

ns:OnLongTick(DiseaseLongTick)
ns:OnCoreTick(DiseaseCoreTick)
