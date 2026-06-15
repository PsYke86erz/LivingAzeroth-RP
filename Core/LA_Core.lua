-- LA_Core.lua
-- Herzstück: Defaults, DB-Aufbau, Tick-Scheduler.
-- Statt OnUpdate+elapsed (siehe Konzept-TXT) nutzen wir C_Timer.NewTicker.
-- Gründe: kein Frame-Gerechne, kein Akkumulator-Drift, lesbarer.

local ADDON, ns = ...

----------------------------------------------------------------------
-- DEFAULTS
----------------------------------------------------------------------
-- Decay = Punkte pro SEKUNDE. Bewusst zahm gehalten.
-- Konzept-TXT hatte 0.08/s = Balken leer in ~20 min. Das nervt nur.
-- Hier: ~2h aktives Spiel bis leer. Im Config hochdrehbar.
ns.defaults = {
    config = {
        -- Bedürfnis-Decay pro Sekunde (bewusst entspannt - Classic verlangt eh viel Essen/Trinken)
        hungerDecay   = 0.0019,  -- v0.19: nochmals deutlich langsamer
        thirstDecay   = 0.0026,  -- v0.19: langsamer; Durst minimal schneller als Hunger
        fatigueDecay  = 0.0016,  -- v0.19: langsamer
        -- Verzehr über Zeit (wie der echte Food-/Drink-Buff)
        hotMealWarmth = 120,     -- heisse Speise/heisses Getraenk waermt kurz von innen
        feedSeconds   = 24,      -- Mahlzeit/Getraenk tickt ueber ~24s hoch (Zeit als Auffuell-Trigger)
        restMealMorale= 3,       -- Moral-Bonus, wenn man die Mahlzeit in Ruhe (Rastzone) beendet
        potionWarmthDuration = 300, -- Feuer-/Frostschutztrank waermt fuer 5 Min
        -- Müdigkeits-Regeneration pro Sekunde in Ruhezonen (Taverne/Stadt)
        fatigueRegenTavern  = 0.15,
        -- Magen-Verdauung pro Long-Tick (60s)
        digestFood    = 4,
        digestDrink   = 7,
        -- Moral
        moralDecay    = 0.5,     -- pro Long-Tick, ganz langsam
        moralLevelUp  = 8,       -- Bonus bei Stufenaufstieg
        -- Stress
        stressCombat  = 2,       -- pro Kampfeintritt
        stressDeath   = 25,      -- beim Sterben
        stressDecay   = 2.0,     -- pro Long-Tick (Basis; Moral moduliert, s.u.)
        -- Stress-Quellen (pro Long-Tick, wenn Bedingung erfüllt)
        stressNeedLow     = 0.6,  -- Hunger/Durst/Müdigkeit unter 25 (je Bedürfnis)
        stressTempExtreme = 1.0,  -- extreme gefühlte Temperatur
        stressNight       = 0.3,  -- nachts wach und unterwegs
        stressSolo        = 0.4,  -- lange allein (nach stressSoloMinutes; Einzelgänger immun)
        stressSoloMinutes = 60,
        stressTravel      = 0.35,  -- Dauerreise (nach stressTravelMinutes ununterbrochener Bewegung)
        stressTravelMinutes = 20,
        stressChainFight  = 1.5,    -- ab dem 3. Kampf kurz hintereinander zusätzlich
        stressGroupDeath  = 8,    -- ein Gruppenmitglied stirbt
        -- Stress-Senken (pro Long-Tick, wenn Bedingung erfüllt)
        stressRestBonus   = 2.0,  -- Taverne/Stadt (IsResting)
        stressCampfire    = 2.0,  -- am eigenen Lagerfeuer
        stressSleepPose   = 1.5,  -- /sleep, /lay ...
        stressPleasant    = 0.5,  -- angenehme Temperatur
        stressCapital     = 1.0,  -- sichere Hauptstadt
        stressQuestRelief = 3,    -- pro abgeschlossener Quest (einmalig)
        stressEmoteFriend = 2,    -- fröhliches Emote in Gesellschaft (einmalig, gedrosselt)
        campfireDuration  = 240,  -- so lange "wärmt" das eigene Lagerfeuer (Sek.)
        -- Moral-Moderation (Moral beeinflusst KEINE Kampfwerte, nur Systeme)
        moraleStressMod   = 0.5,  -- +-50% Stressabbau bei Moral +-100
        moraleSickMod     = 0.4,  -- Krankheitschance bis +-40% je nach Moral
        moraleDepMod      = 0.5,  -- Komfortverhalten: Suchtchance bei Tiefmoral bis +50%
        moraleLonelyMod   = 0.5,  -- Einsamkeit drückt bei Tiefmoral stärker
        moraleZoneDiscover= 3,    -- neue Gebiete entdecken hebt die Moral
        contentMorale     = 0.4,  -- voller Magen + satt: stilles Wohlgefühl pro Long-Tick
        -- Beziehungen (Social Memory)
        bondPerMinute     = 0.25, -- Bond-Zuwachs pro Minute gemeinsamer Gruppe
        bondDecayPerDay   = 1.0,  -- Bond-Abbau pro Tag ohne Begegnung
        bondCommend       = 3,    -- Bond durch /commend
        bondSaved         = 2,    -- Bond, wenn jemand dich in Not heilt
        -- Tagebuch / Narrative
        diaryMaxEntries   = 240,  -- harte Obergrenze gespeicherter Einträge
        diaryChapterLen   = 12,   -- spätestens nach so vielen Einträgen neues Kapitel
        narrEnabled       = true,
        -- Moral-Homöostase (v0.19): Stimmung kehrt zu einer persönlichen
        -- Grundhaltung zurück; die Grundhaltung driftet dem gelebten Leben nach.
        moraleHomeoK      = 0.04,  -- Rückkehr-Rate pro Long-Tick (exponentiell)
        moraleBaseDrift   = 0.002, -- so schnell folgt die Grundhaltung dem Erlebten
        moraleBaseCap     = 40,    -- Grundhaltung bleibt in [-40, +40]
        lootMinQuality    = 3,     -- ab blau (3) landet Beute im Tagebuch
        -- Abhängigkeit: baut sich NICHT sofort auf. Erst muss man sich über viele
        -- Konsume "gewöhnen" (Exposition), danach wächst die Sucht nur zufällig.
        depBuild        = 4,     -- Sucht-Zuwachs, WENN es zufällig anschlägt
        depDecay        = 2,     -- Sucht-Abbau pro Long-Tick
        depCleanse      = 5,     -- Sucht-Abbau durch normales Essen
        depThreshold    = 25,    -- so viele Konsume, bevor Sucht überhaupt beginnen kann
        depChance       = 0.12,  -- Chance pro Konsum (nach der Schwelle), dass Sucht wächst
        depExposureDecay= 0.5,   -- Gewöhnung lässt nach, wenn man pausiert (pro Long-Tick)
        -- Moral-Quellen
        moralCityMalus  = 0.4,   -- pro Long-Tick in einer Hauptstadt (Lärm/Enge)
        moralQuestBonus = 4,     -- Moral je abgeschlossener Quest
        moralEmoteBonus = 1,     -- pro fröhlichem Emote (Tanz/Jubel...), gedrosselt
        -- Tag/Nacht (Serverzeit)
        nightFatigue    = 0.25,  -- zusätzliche Müdigkeit pro Core-Tick nachts (wenn wach)
        nightTempDrop   = 1,     -- gefühlte Temperatur nachts (Grad kälter)
        climateEmoteCooldown = 1200, -- Kaelte-/Hitze-Emote hoechstens alle 20 Min
        climateStep     = 0.4,   -- wie schnell die gefuehlte Temperatur zum Ziel gleitet
        -- Körpergewicht (RP-Gimmick, kg)
        weightStart     = 72,
        weightMin       = 20,
        weightMax       = 350,
        weightFoodGain  = 0.02,  -- kg pro Sättigungspunkt einer Mahlzeit
        weightSugarFactor = 1.8, -- Süsses setzt stärker an
        weightMoveBurn  = 0.006, -- kg pro Core-Tick in Bewegung
        weightSwimBurn  = 0.012, -- Schwimmen zehrt stärker
        weightCombatBurn= 0.02,  -- Kampf verbrennt am meisten (pro Core-Tick im Kampf)
        -- Krankheiten (RP, reine Wahrscheinlichkeiten pro Long-Tick unter Bedingungen)
        sickColdChance  = 0.04,  -- Erkältung bei Kälte/Schwimmen/Schlafmangel
        sickGutChance   = 0.05,  -- Verdorbener Magen bei viel Alkohol/Zucker
        sickHeatChance  = 0.04,  -- Sonnenstich bei Hitze
        sickCooldownHours    = 24,    -- hoechstens 1x krank pro 24 echte Spielstunden
        sickInfectionChance  = 0.012, -- seltene Mob-Infektion pro Long-Tick im Kampf
        sickRecoverChance = 0.10,-- Spontane Genesung pro Long-Tick (+ schneller mit Pflege)
        -- Offline-Decay: Faktor auf normalen Decay (0 = aus, 1 = voll)
        offlineFactor = 0.35,
        offlineCapHours = 8,     -- länger offline wird nicht weiter bestraft

        -- Schalter
        emotesEnabled   = true,
        socialEnabled   = true,
        soundEnabled    = false, -- dezenter Sound bei kritisch, default aus
        tooltipInfo     = true,  -- Sättigungs-Info in Item-Tooltips

        -- UI
        locked      = false,
        hudScale    = 1.0,
        hudPoint    = { "CENTER", 0, 200 },   -- relativ zu UIParent
        minimapAngle = 215,                    -- Grad auf der Minimap
        minimapHide  = false,
        bestiaryAngle = 170,                   -- eigener Bestiarium-Button (frei beweglich)
        bestiaryHide  = false,
    },
}

-- Char-spezifischer Laufzeit-Zustand (Default-Werte bei Erststart).
ns.stateDefaults = {
    hunger      = 100,
    thirst      = 100,
    fatigue     = 100,
    morale      = 50,
    stress      = 0,
    temp        = 0,
    weight      = 72,
    -- Körper (einmalig beim Setup festgelegt)
    bodySetup   = false,
    race        = "",
    sex         = 0,
    height      = 0,      -- cm
    idealWeight = 72,     -- rassen-/größentypisches Normalgewicht
    weightLow   = 72,     -- jemals niedrigstes Gewicht
    weightHigh  = 72,     -- jemals höchstes Gewicht
    personality = "",     -- Persönlichkeit (Setup)
    diseases    = {},     -- [Krankheit] = startZeit
    distance    = 0,      -- zurückgelegte Strecke (yards)
    stomachFood = 0,
    stomachDrink= 0,
    presence    = "Wanderer",
    lastUpdate  = nil,
    dependencies= {},   -- [MANA|ALKOHOL|KOFFEIN|ZUCKER] = Sucht-Level 0-100
    depExposure = {},   -- [Typ] = versteckter Gewöhnungs-Zähler
    activeBuffs = {},   -- [buffKey] = expireTimestamp
    -- Stress-/Narrative-Tracker (Laufzeit, aber persistent unschädlich)
    soloSince    = nil,   -- seit wann ohne Gruppe/Gesellschaft (time())
    travelSince  = nil,   -- seit wann ununterbrochen in Bewegung
    campfireUntil= 0,     -- bis wann das eigene Lagerfeuer "wirkt"
    visitedZones = {},    -- [zonename] = true (Entdecker-Moral)
    moraleBase   = 0,     -- persönliche Grundhaltung (driftet mit dem Leben)
}

----------------------------------------------------------------------
-- DB-INIT
----------------------------------------------------------------------
local function copyDefaults(src, dst)
    for k, v in pairs(src) do
        if type(v) == "table" then
            if type(dst[k]) ~= "table" then dst[k] = {} end
            copyDefaults(v, dst[k])
        elseif dst[k] == nil then
            dst[k] = v
        end
    end
end

function ns:InitDB()
    LivingAzerothDB = LivingAzerothDB or {}
    copyDefaults(ns.defaults, LivingAzerothDB)
    self.cfg = LivingAzerothDB.config

    LivingAzerothCharDB = LivingAzerothCharDB or {}
    LivingAzerothCharDB.state = LivingAzerothCharDB.state or {}
    copyDefaults(ns.stateDefaults, LivingAzerothCharDB.state)
    self.state = LivingAzerothCharDB.state
end

----------------------------------------------------------------------
-- OFFLINE-DECAY
-- Holt nach, was während Logout/Reload an Decay angefallen wäre - gedämpft.
----------------------------------------------------------------------
function ns:ApplyOfflineDecay()
    local s, c = self.state, self.cfg
    if not s.lastUpdate then s.lastUpdate = time(); return end

    local elapsed = time() - s.lastUpdate
    if elapsed <= 0 then s.lastUpdate = time(); return end

    -- Cap, damit man nach Urlaub nicht sofort verhungert.
    elapsed = math.min(elapsed, c.offlineCapHours * 3600)
    local f = c.offlineFactor

    s.hunger  = ns.Clamp(s.hunger  - c.hungerDecay  * elapsed * f, 0, 100)
    s.thirst  = ns.Clamp(s.thirst  - c.thirstDecay  * elapsed * f, 0, 100)
    -- Ausloggen = schlafen: Müdigkeit erholt sich (nicht sinken!).
    s.fatigue = ns.Clamp(s.fatigue + c.fatigueRegenTavern * elapsed * f, 0, 100)
    s.lastUpdate = time()
end

----------------------------------------------------------------------
-- TICK-SCHEDULER
-- Module registrieren Callbacks; Core feuert sie im Takt.
----------------------------------------------------------------------
ns.coreTickCallbacks = {}
ns.longTickCallbacks = {}

function ns:OnCoreTick(fn) table.insert(self.coreTickCallbacks, fn) end
function ns:OnLongTick(fn) table.insert(self.longTickCallbacks, fn) end

local CORE_INTERVAL = 5
local LONG_INTERVAL = 60

function ns:StartTicks()
    if self._ticksRunning then return end
    self._ticksRunning = true

    C_Timer.NewTicker(CORE_INTERVAL, function()
        for _, fn in ipairs(ns.coreTickCallbacks) do
            local ok, err = pcall(fn, CORE_INTERVAL)
            if not ok then ns.Print("|cffff5555Tick-Fehler:|r " .. tostring(err)) end
        end
        ns.state.lastUpdate = time()
    end)

    C_Timer.NewTicker(LONG_INTERVAL, function()
        for _, fn in ipairs(ns.longTickCallbacks) do
            local ok, err = pcall(fn, LONG_INTERVAL)
            if not ok then ns.Print("|cffff5555LongTick-Fehler:|r " .. tostring(err)) end
        end
    end)
end
