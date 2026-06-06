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

    s.hunger = ns.Clamp(s.hunger - c.hungerDecay * dt * hungerMult, 0, 100)
    s.thirst = ns.Clamp(s.thirst - c.thirstDecay * dt * thirstMult, 0, 100)

    -- Müdigkeit: in Ruhezonen (Taverne/Stadt) erholt man sich; "Hellwach"
    -- (Kaffee/Tee) lässt einen auch unterwegs nicht müde werden.
    if isResting() then
        s.fatigue = ns.Clamp(s.fatigue + c.fatigueRegenTavern * dt, 0, 100)
    elseif ns.HasBuff and ns:HasBuff("hellwach") then
        s.fatigue = ns.Clamp(s.fatigue + c.fatigueRegenTavern * 0.3 * dt, 0, 100)
    else
        s.fatigue = ns.Clamp(s.fatigue - c.fatigueDecay * dt, 0, 100)
    end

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
    s.morale       = ns.Clamp(s.morale - c.moralDecay, 0, 100)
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

    if data.kind == "food" then
        if s.stomachFood >= OVERFILL_LIMIT then
            ns:OnTooFull("food")
            return
        end
        s.hunger      = ns.Clamp(s.hunger + data.need, 0, 100)
        s.stomachFood = ns.Clamp(s.stomachFood + data.fill, 0, OVERFILL_LIMIT + 20)
    else -- drink
        if s.stomachDrink >= OVERFILL_LIMIT then
            ns:OnTooFull("drink")
            return
        end
        s.thirst       = ns.Clamp(s.thirst + data.need, 0, 100)
        s.stomachDrink = ns.Clamp(s.stomachDrink + data.fill, 0, OVERFILL_LIMIT + 20)
    end

    if data.buff then
        s.morale = ns.Clamp(s.morale + 3, 0, 100)
    end

    -- Bier & Co. heben die Stimmung
    if data.moraleBonus then
        s.morale = ns.Clamp(s.morale + data.moraleBonus, 0, 100)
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
    if ns.RecordConsume then ns:RecordConsume(data.kind) end
    -- Gewicht anpassen
    if ns.OnConsumeWeight then ns:OnConsumeWeight(data) end

    -- Abhängigkeits-System mitziehen (Aufbau bei getaggten Items, Cleanse bei "echtem" Essen).
    if ns.OnConsumeDependency then ns:OnConsumeDependency(data) end

    -- Überfüllung -> humorvolle Reaktion
    if s.stomachFood > OVERFILL_LIMIT or s.stomachDrink > OVERFILL_LIMIT then
        ns:OnOverfill()
    end

    -- Soziales: gemeinsame Mahlzeit mit Addon-Nutzern in der Nähe
    if ns.OnSharedMeal then ns:OnSharedMeal(name, data.kind) end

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
    { "k", function(s) return (s.temp or 0) <= -2 end,  ns.L.FLAG_COLD      },
    { "w", function(s) return (s.temp or 0) >= 2 end,   ns.L.FLAG_HOT       },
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
