-- LA_Needs.lua
-- Bedürfnis-Logik: Hunger, Durst, Müdigkeit, Magenfüllung, Moral-Decay.
-- Magen-Mechanik: Du kannst hungrig sein UND einen vollen Magen haben
-- (z.B. mit Wasser vollgeschlagen) - dann nimmt dein Körper kein Essen mehr an.

local ADDON, ns = ...

local OVERFILL_LIMIT = 100   -- ab hier "zu voll"

----------------------------------------------------------------------
-- ZONEN-CHECK für Müdigkeits-Regen (Taverne / Ruhezone)
----------------------------------------------------------------------
local function isResting()
    -- IsResting() ist true in Tavernen/Städten -> dort schläft man besser.
    return IsResting()
end

----------------------------------------------------------------------
-- CORE-TICK: Bedürfnisse abbauen / Müdigkeit regenerieren
----------------------------------------------------------------------
local function NeedsCoreTick(dt)
    local s, c = ns.state, ns.cfg

    local hungerMult, thirstMult = 1, 1
    if ns.GetClimateDecay then hungerMult, thirstMult = ns:GetClimateDecay() end

    -- Bewegung beendet jede Ruhepose (/sleep, /lay, /sit ...).
    local moving = ((GetUnitSpeed and GetUnitSpeed("player")) or 0) > 0.1
    if moving then s.poseRest = false end

    -- AKTIVITÄTS-SKALIERUNG (v0.19): Ruhe zehrt kaum, Kampf und Marsch zehren.
    local act = 1
    if isResting() then act = 0.55
    elseif s.poseRest then act = 0.5
    elseif InCombatLockdown and InCombatLockdown() then act = 1.35
    elseif moving then act = 1.2 end

    s.hunger = ns.Clamp(s.hunger - c.hungerDecay * dt * hungerMult * act, 0, 100)
    s.thirst = ns.Clamp(s.thirst - c.thirstDecay * dt * thirstMult * act, 0, 100)

    -- Müdigkeit: Gasthaus/Stadt am besten; /sleep & Co. regenerieren überall;
    -- "Hellwach" (Kaffee/Tee) hält einen auch unterwegs wacher.
    if isResting() then
        s.fatigue = ns.Clamp(s.fatigue + c.fatigueRegenTavern * dt, 0, 100)
    elseif s.poseRest then
        s.fatigue = ns.Clamp(s.fatigue + c.fatigueRegenTavern * 0.7 * dt, 0, 100)
    elseif ns.HasBuff and ns:HasBuff("hellwach") then
        s.fatigue = ns.Clamp(s.fatigue + c.fatigueRegenTavern * 0.3 * dt, 0, 100)
    else
        s.fatigue = ns.Clamp(s.fatigue - c.fatigueDecay * dt, 0, 100)
    end

    -- Akkumulierte AKTIVE Spielzeit (laeuft nur eingeloggt) - fuer den Krankheits-Cooldown.
    s.playSeconds = (s.playSeconds or 0) + dt

    ns:CheckThresholds()
    ns:RefreshNeedsUI()
end

----------------------------------------------------------------------
-- LONG-TICK: Verdauung + langsamer Moral-Abbau
----------------------------------------------------------------------
local function NeedsLongTick()
    local s, c = ns.state, ns.cfg
    s.stomachFood  = ns.Clamp(s.stomachFood  - c.digestFood,  0, OVERFILL_LIMIT + 20)
    s.stomachDrink = ns.Clamp(s.stomachDrink - c.digestDrink, 0, OVERFILL_LIMIT + 20)
    -- MORAL-HOMÖOSTASE (v0.19): Die Stimmung strebt exponentiell zu einer
    -- persönlichen Grundhaltung zurück, statt stumpf zu verfallen. Die
    -- Grundhaltung selbst driftet langsam dem gelebten Schnitt hinterher:
    -- wer lange gut lebt, wird resilienter - wer chronisch leidet, verdüstert.
    -- (Behebt nebenbei den Dauerzustand "Moral klebt bei -100".)
    local base = s.moraleBase or 0
    s.morale = ns.Clamp(s.morale + (base - s.morale) * (c.moraleHomeoK or 0.04), -100, 100)
    s.moraleBase = ns.Clamp(base + (s.morale - base) * (c.moraleBaseDrift or 0.002),
                            -(c.moraleBaseCap or 40), c.moraleBaseCap or 40)

    -- MAGEN ALS PUFFER (Konzept): gut gefüllt UND satt = stilles Wohlgefühl.
    -- Kein Spam, nur ein leiser Moral-Sog nach oben, solange es anhält.
    s.wellFed = (s.stomachFood or 0) >= 50 and (s.hunger or 0) >= 70
                and not ((s.stomachFood or 0) > OVERFILL_LIMIT)
    if s.wellFed and ns.MarkHabit then ns:MarkHabit("fed_well") end
    if s.wellFed then
        s.morale = ns.Clamp(s.morale + (c.contentMorale or 0.4), -100, 100)
    end
end

----------------------------------------------------------------------
-- KONSUM: wird vom Event-Hook aufgerufen, wenn ein Item benutzt wurde
----------------------------------------------------------------------
function ns:ConsumeItem(itemID)
    if not ns.Ready("consume_" .. itemID, 2) then return end  -- Doppelklick abfangen
    local data = self:GetConsumable(itemID)
    if not data then return end   -- kein Essen/Trinken -> ignorieren

    local s = self.state
    local name = (GetItemInfo(itemID)) or "etwas"

    -- Heisse Speisen/Getraenke (Suppe, Tee, Kaffee...) waermen kurz von innen.
    if data.hot then
        s.warmShield = math.max(s.warmShield or 0, time() + (self.cfg.hotMealWarmth or 120))
    end

    if data.kind == "potion" then
        -- Tränke/Elixiere: RP-Effekte + ein SCHLUCK Flüssigkeit (v0.19):
        -- auch ein Trank ist etwas im Magen - wenig, aber nicht nichts.
        s.stomachDrink = ns.Clamp(s.stomachDrink + (data.stomach or 4), 0, OVERFILL_LIMIT + 20)
        s.thirst = ns.Clamp(s.thirst + (data.thirst or 2), 0, 100)
        if data.warmth then
            s.warmShield = time() + (self.cfg.potionWarmthDuration or 300)
        end
    elseif data.kind == "food" then
        if s.stomachFood >= OVERFILL_LIMIT then
            ns:OnTooFull("food")
            return
        end
        -- Verdorbener Magen: Nahrung wirkt schwächer.
        local eff = data.need
        if ns.HasDisease and ns:HasDisease("GUT") then eff = eff * 0.6 end
        -- Sättigung füllt NICHT sofort - sie tickt über feedSeconds hoch (FeedTick).
        s.pendingHunger  = (s.pendingHunger or 0) + eff
        s.feedHungerStep = s.pendingHunger / self.cfg.feedSeconds
        s.stomachFood    = ns.Clamp(s.stomachFood + data.fill, 0, OVERFILL_LIMIT + 20)
        if ns.GrantBuff then ns:GrantBuff("gesaettigt") end
    else -- drink
        if s.stomachDrink >= OVERFILL_LIMIT then
            ns:OnTooFull("drink")
            return
        end
        s.pendingThirst  = (s.pendingThirst or 0) + data.need
        s.feedThirstStep = s.pendingThirst / self.cfg.feedSeconds
        s.stomachDrink   = ns.Clamp(s.stomachDrink + data.fill, 0, OVERFILL_LIMIT + 20)
        if ns.GrantBuff then ns:GrantBuff("erfrischt") end
    end

    if data.buff then
        s.morale = ns.Clamp(s.morale + 3, -100, 100)
    end

    -- Bier & Co. heben die Stimmung
    if data.moraleBonus then
        s.morale = ns.Clamp(s.morale + data.moraleBonus, -100, 100)
    end
    -- Kaffee/Tee macht sofort etwas wacher
    if data.fatigueBonus then
        s.fatigue = ns.Clamp(s.fatigue + data.fatigueBonus, 0, 100)
    end
    -- RP-Buff vergeben (Beschwipst / Hellwach / Gestärkt)
    if data.buffKey and ns.GrantBuff then
        ns:GrantBuff(data.buffKey)
    end

    -- Chronik mitzählen
    if ns.RecordConsume and data.kind ~= "potion" then ns:RecordConsume(data.kind, name) end
    -- Gewicht anpassen
    if ns.OnConsumeWeight then ns:OnConsumeWeight(data) end
    -- Stress lindern (Kräutertee u.a.)
    if data.stressRelief then
        s.stress = ns.Clamp(s.stress - data.stressRelief, 0, 100)
    end
    -- Krankheits-Pflege (Suppe, Kräuter, heisse Getränke)
    if ns.OnConsumeCure then ns:OnConsumeCure(data) end

    -- Abhängigkeits-System mitziehen (Aufbau bei getaggten Items, Cleanse bei "echtem" Essen).
    if ns.OnConsumeDependency then ns:OnConsumeDependency(data) end

    -- Überfüllung -> humorvolle Reaktion
    if s.stomachFood > OVERFILL_LIMIT or s.stomachDrink > OVERFILL_LIMIT then
        ns:OnOverfill()
    end

    -- Soziales: gemeinsame Mahlzeit mit Addon-Nutzern in der Nähe
    if ns.OnSharedMeal and data.kind ~= "potion" then ns:OnSharedMeal(name, data.kind) end

    -- Tagebuch: Routine-Mahlzeiten werden nur GEZÄHLT (Story Compression);
    -- ein echtes Festmahl ist hingegen eine Erzählung wert.
    if ns.NarrativeEvent and data.kind ~= "potion" then
        if data.dep == "ZUCKER" and ns.HasTrait and ns:HasTrait("SWEETTOOTH") then
            s.morale = ns.Clamp(s.morale + 1, -100, 100)
        end
        if data.feast then
            ns:NarrativeEvent("FEAST", { meal = name })
            if ns.BumpTrait then ns:BumpTrait("feast") end
            if ns.HasTrait and ns:HasTrait("GOURMET") then
                s.morale = ns.Clamp(s.morale + 2, -100, 100)   -- Genießer feiern Essen doppelt
            end
        else
            ns:NarrativeEvent(data.kind == "drink" and "DRINK" or "MEAL", {})
        end
    end

    ns:RefreshNeedsUI()
end

----------------------------------------------------------------------
-- SCHWELLEN-MELDUNGEN
-- Einmalige Chat-Meldung beim ERSTEN Unterschreiten einer Schwelle.
-- Hysterese (muss erst wieder über die Schwelle steigen) verhindert Spam.
----------------------------------------------------------------------
local crossed = {}   -- merkt sich, ob eine Schwelle gerade aktiv gemeldet ist

local MESSAGES = {
    hunger  = ns.L.MSG_HUNGER,
    thirst  = ns.L.MSG_THIRST,
    fatigue = ns.L.MSG_FATIGUE,
}

local function maybeSound()
    if ns.cfg.soundEnabled then
        PlaySound(SOUNDKIT and SOUNDKIT.IG_PLAYER_INVITE_DECLINE or 846, "Master")
    end
end

function ns:CheckThresholds()
    local s = self.state
    for key, value in pairs({ hunger = s.hunger, thirst = s.thirst, fatigue = s.fatigue }) do
        if value < 25 and not crossed[key] then
            crossed[key] = true
            ns.Print(MESSAGES[key])
            maybeSound()
        elseif value >= 35 and crossed[key] then
            crossed[key] = false   -- Hysterese: erst über 35 zurücksetzen
        end
    end
end

----------------------------------------------------------------------
-- ZUSTANDS-HELFER (für UI, Emotes, Effekte)
----------------------------------------------------------------------
-- Liefert "satt"/"normal"/"hungrig"/"kritisch" o.ä. für einen Wert.
function ns.NeedStage(value)
    if value >= 80 then return "voll"
    elseif value >= 50 then return "normal"
    elseif value >= 25 then return "niedrig"
    else return "kritisch" end
end

----------------------------------------------------------------------
-- VERFASSUNG (aggregierter Gesamtzustand) + STATUS-FLAGS
-- Fasst alle Werte zu einem Gesamtbild zusammen - das ist, was andere
-- Addon-Nutzer von dir sehen (sozialer Spiegel).
----------------------------------------------------------------------
-- Komfort eines Temperatur-Wertes: 0 = ideal, je weiter weg desto schlechter.
local function tempComfort(t)
    t = math.abs(t or 0)
    return ns.Clamp(100 - t * 25, 0, 100)
end

local CONDITION_STAGES = {
    { 80, ns.L.COND_THRIVING, {0.4,1.0,0.4} },
    { 60, ns.L.COND_WELL,     {0.7,1.0,0.5} },
    { 40, ns.L.COND_POOR,     {1.0,0.85,0.3} },
    { 20, ns.L.COND_BAD,      {1.0,0.55,0.25} },
    { 0,  ns.L.COND_CRITICAL, {1.0,0.3,0.3} },
}

-- Liefert Gesamtwert (0-100), Wort und Farbe.
function ns:GetCondition()
    local s = self.state
    local score = (
        s.hunger  * 1.3 +
        s.thirst  * 1.3 +
        s.fatigue * 1.0 +
        (100 - s.stress) * 0.9 +
        s.morale  * 0.8 +
        tempComfort(s.temp) * 0.7
    ) / 6.0
    score = ns.Clamp(score, 0, 100)

    local stage = CONDITION_STAGES[#CONDITION_STAGES]
    for _, st in ipairs(CONDITION_STAGES) do
        if score >= st[1] then stage = st; break end
    end
    return ns.Round(score), stage[2], stage[3]
end

-- Status-Flags: kurze Codes für die Übertragung, Klartext für die Anzeige.
local FLAG_DEFS = {
    { "h", function(s) return s.hunger < 30 end,        ns.L.FLAG_HUNGRY    },
    { "t", function(s) return s.thirst < 30 end,        ns.L.FLAG_THIRSTY   },
    { "m", function(s) return s.fatigue < 30 end,       ns.L.FLAG_EXHAUSTED },
    { "s", function(s) return s.stress > 70 end,        ns.L.FLAG_TENSE     },
    { "k", function(s) return (s.temp or 0) < -2.5 end, ns.L.FLAG_COLD      },
    { "w", function(s) return (s.temp or 0) >= 3.5 end,  ns.L.FLAG_HOT       },
}
local FLAG_TEXT = {}
for _, d in ipairs(FLAG_DEFS) do FLAG_TEXT[d[1]] = d[3] end

function ns:GetStatusFlags()
    local s, out = self.state, ""
    for _, d in ipairs(FLAG_DEFS) do
        if d[2](s) then out = out .. d[1] end
    end
    return out
end

function ns:FlagsToText(flagStr)
    if not flagStr or flagStr == "" then return nil end
    local parts = {}
    for i = 1, #flagStr do
        local t = FLAG_TEXT[flagStr:sub(i, i)]
        if t then table.insert(parts, t) end
    end
    return #parts > 0 and table.concat(parts, ", ") or nil
end

----------------------------------------------------------------------
-- REGISTRIERUNG
----------------------------------------------------------------------
ns:OnCoreTick(NeedsCoreTick)
ns:OnLongTick(NeedsLongTick)

----------------------------------------------------------------------
-- VERZEHR ÜBER ZEIT
-- Essen/Trinken füllt die Sättigung nicht schlagartig, sondern tickt über
-- ein paar Sekunden hoch - wie der echte Food-/Drink-Buff. Bewegung oder
-- Kampf pausieren den Vorgang (man isst nur in Ruhe). Wer dabei wirklich
-- rastet, genießt die Mahlzeit und bekommt einen kleinen Moral-Bonus.
----------------------------------------------------------------------

-- Der "Zauber": eine in Ruhe genossene Mahlzeit hebt die Stimmung.
function ns:OnMealEnjoyed()
    if not ns.Ready("meal_enjoy", 45) then return end
    ns.state.morale = ns.Clamp(ns.state.morale + (ns.cfg.restMealMorale or 3), -100, 100)
    ns.Print(ns.L.MSG_MEAL_ENJOYED)
    if ns.cfg.emotesEnabled and not (UnitAffectingCombat and UnitAffectingCombat("player")) then
        DoEmote("happy")
    end
end

-- Bricht einen laufenden Verzehr komplett ab (Rest verfaellt, Buff endet sofort).
function ns:CancelFeed()
    local s = ns.state
    local had = (s.pendingHunger and s.pendingHunger > 0) or (s.pendingThirst and s.pendingThirst > 0)
    s.pendingHunger, s.pendingThirst = nil, nil
    s.feedHungerStep, s.feedThirstStep = nil, nil
    if s.activeBuffs then
        s.activeBuffs.gesaettigt = nil
        s.activeBuffs.erfrischt = nil
    end
    if had and ns.RefreshBuffs then ns:RefreshBuffs() end
end

function ns:RunFeedTick()
    local s = ns.state
    if not s then return end
    local hasFood  = s.pendingHunger and s.pendingHunger > 0
    local hasDrink = s.pendingThirst and s.pendingThirst > 0
    if not hasFood and not hasDrink then return end

    -- Bewegung oder Kampf UNTERBRICHT das Essen -> sofortiger Abbruch.
    -- Ein spaeteres Stehenbleiben setzt den Vorgang NICHT fort.
    local moving = ((GetUnitSpeed and GetUnitSpeed("player")) or 0) > 0.1
    local fighting = UnitAffectingCombat and UnitAffectingCombat("player")
    if moving or fighting then
        ns:CancelFeed()
        return
    end

    local resting = IsResting and IsResting()
    local changed = false

    if hasFood then
        local step = math.min(s.pendingHunger, s.feedHungerStep or s.pendingHunger)
        s.hunger = ns.Clamp(s.hunger + step, 0, 100)
        s.pendingHunger = s.pendingHunger - step
        changed = true
        if s.pendingHunger <= 0.05 then
            s.pendingHunger = 0
            if resting then ns:OnMealEnjoyed() end
        end
    end
    if hasDrink then
        local step = math.min(s.pendingThirst, s.feedThirstStep or s.pendingThirst)
        s.thirst = ns.Clamp(s.thirst + step, 0, 100)
        s.pendingThirst = s.pendingThirst - step
        changed = true
        if s.pendingThirst <= 0.05 then s.pendingThirst = 0 end
    end

    if changed and ns.RefreshNeedsUI then ns:RefreshNeedsUI() end
end

-- Eigener 1-Sekunden-Ticker für das feine Hochticken.
if C_Timer and C_Timer.NewTicker then
    C_Timer.NewTicker(1, function() ns:RunFeedTick() end)
end
