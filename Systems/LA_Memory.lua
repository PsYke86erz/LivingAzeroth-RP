-- LA_Memory.lua  (NEU in v0.23)
-- Das "Gehirn" hinter dem Tagebuch: episodisches Gedächtnis, Träume,
-- spontane Gedanken und eine Emotions-Schicht über der Moral.
--
--  * Markante Erlebnisse (Tod, Beinahe-Tod, große Beute, Charakterzüge,
--    Dungeon-Läufe, Meilensteine) werden als ERINNERUNGSANKER gespeichert.
--  * Kehrt der Charakter an einen solchen Ort zurück, ERINNERT er sich -
--    "Hier wäre ich fast gestorben" - mit Cooldown, nie als Tapete.
--  * Nach längerer Abwesenheit TRÄUMT der Kopf das Erlebte: düster bei
--    Stress und Trauer, hell bei guter Moral, absurd ohne Stoff.
--  * Spontane GEDANKEN entstehen aus Zustands-Kombinationen (hungrig in
--    der Nacht, Kälte in Einsamkeit, lange Straße, gute Gesellschaft).
--  * EMOTIONEN (Furcht, Stolz, Trauer, Dankbarkeit) leben kurz und färben
--    die Stimme des Tagebuchs, ohne die Moral selbst anzufassen.

local ADDON, ns = ...

local MAX_MEMORIES = 40

local function memDB()
    local db = LivingAzerothCharDB
    if not db then return nil end
    db.memories = db.memories or {}
    return db.memories
end

----------------------------------------------------------------------
-- EMOTIONS-SCHICHT
----------------------------------------------------------------------
function ns:SetEmotion(kind, secs)
    if not ns.state then return end
    ns.state.emotion = { kind = kind, ends = time() + (secs or 900) }
end

function ns:GetEmotion()
    local e = ns.state and ns.state.emotion
    if e and e.ends > time() then return e.kind end
    return nil
end

----------------------------------------------------------------------
-- ERINNERUNGSANKER
----------------------------------------------------------------------
function ns:RememberMoment(kind, data)
    local mem = memDB(); if not mem then return end
    local d = ns.GetDiary and ns:GetDiary()
    mem[#mem + 1] = {
        kind = kind,
        zone = (GetRealZoneText and GetRealZoneText()) or "?",
        name = data and data.name,
        day  = d and d.gameDay or 1,
        t    = time(),
    }
    while #mem > MAX_MEMORIES do table.remove(mem, 1) end
end

function ns:GetMemories() return memDB() end

-- Rückkehr an Erinnerungsorte: der Ort ruft die Erinnerung wach.
local lastReturn = {}   -- [zone] = time()
local MEMKIND_EVENT = {
    DEATH      = "MEMORY_DEATH",
    NEAR_DEATH = "MEMORY_NEAR",
    LOOT_MINE  = "MEMORY_LOOT",
    RUN        = "MEMORY_RUN",
}

local mf = CreateFrame("Frame")
mf:RegisterEvent("ZONE_CHANGED_NEW_AREA")
mf:SetScript("OnEvent", function()
    if not ns.state then return end
    local zone = (GetRealZoneText and GetRealZoneText()) or "?"
    local mem = memDB(); if not mem or #mem == 0 then return end
    if (lastReturn[zone] or 0) > time() - 3600 then return end
    local d = ns.GetDiary and ns:GetDiary()
    local today = d and d.gameDay or 1
    -- jüngste Erinnerung an diesem Ort, die nicht von heute stammt
    for i = #mem, 1, -1 do
        local m = mem[i]
        if m.zone == zone and (m.day or 0) < today and MEMKIND_EVENT[m.kind] then
            lastReturn[zone] = time()
            if ns.NarrativeEvent then
                ns:NarrativeEvent(MEMKIND_EVENT[m.kind], { zone = zone, name = m.name })
            end
            return
        end
    end
end)

----------------------------------------------------------------------
-- TRÄUME: Nach Abwesenheit verarbeitet der Kopf, was er erlebt hat.
----------------------------------------------------------------------
function ns:MaybeDream(offlineHours)
    if (offlineHours or 0) < 4 then return end
    local mem = memDB()
    local ref = mem and mem[#mem] or nil
    local s = ns.state

    -- Personen-Traum: ein enger Gefährte (Bindung >= 60) wiegt schwerer als
    -- ein Ort - der Kopf träumt von Menschen, nicht nur von Schauplätzen.
    -- Gefallene Gefährten werden eher betrauert, lebende eher ersehnt.
    if ns.TopRelation then
        local name, r = ns:TopRelation(false)
        local roll = ns._forcePersonDream
        if roll == nil then roll = (math.random() < 0.6) end
        if name and r and (r.bond or 0) >= 60 and roll then
            local pool = r.fallen and "DREAM_LOST" or "DREAM_PERSON"
            if r.fallen then
                pool = "DREAM_LOST"
            elseif (s.morale or 0) <= -25 or ns:GetEmotion() == "grief" then
                pool = "DREAM_LOST"   -- Sehnsucht kippt bei schlechter Verfassung ins Schwere
            else
                pool = "DREAM_PERSON"
            end
            if ns.NarrativeEvent then
                ns:NarrativeEvent(pool, { name = name, zone = ref and ref.zone or "?" })
            end
            return
        end
    end

    local pool
    if not ref then
        pool = "DREAM_ABSURD"   -- ohne Stoff träumt der Kopf wirres Zeug
    elseif (s.stress or 0) >= 55 or ns:GetEmotion() == "fear"
        or ns:GetEmotion() == "grief" or (s.morale or 0) <= -25 then
        pool = "DREAM_DARK"
    elseif (s.morale or 0) >= 25 then
        pool = "DREAM_BRIGHT"
    else
        pool = "DREAM_ABSURD"
    end
    if ns.NarrativeEvent then
        ns:NarrativeEvent(pool, { zone = ref and ref.zone or "?", name = ref and ref.name })
    end
end

----------------------------------------------------------------------
-- SPONTANE GEDANKEN: das Gehirn denkt auch ungefragt.
----------------------------------------------------------------------
local function idleKey()
    local s = ns.state
    if (s.hunger or 100) < 30 and ns.IsNight and ns:IsNight() then return "IDLE_HUNGRYNIGHT" end
    if (s.temp or 0) <= -3 and not (IsInGroup and IsInGroup()) then return "IDLE_COLDSOLO" end
    if (s.temp or 0) >= 3 then return "IDLE_HEAT" end
    if s.travelSince and (time() - s.travelSince) > 1800 then return "IDLE_LONGROAD" end
    if IsInGroup and IsInGroup() and ns.GetGroupState
        and ns:GetGroupState().cohesion >= 60 then return "IDLE_GOODCOMPANY" end
    if s.wellFed and (s.stress or 0) < 25 then return "IDLE_CONTENT" end
    return nil
end

function ns:IdleThought()
    local key = idleKey()
    if key and ns.NarrativeEvent then ns:NarrativeEvent(key, {}) end
    return key
end

local function MemLongTick()
    -- selten und nur, wenn der Zustand etwas hergibt
    if math.random() < 0.04 then
        ns:IdleThought()
    elseif math.random() < 0.02 then
        ns:MaybeInnerConflict()   -- der lange Cooldown bremst die Häufigkeit
    end
end

ns:OnLongTick(MemLongTick)


----------------------------------------------------------------------
-- GEWOHNHEITEN: Das Gehirn erkennt Muster im eigenen Verhalten und
-- bemerkt, wenn der Tag aus dem gewohnten Rhythmus fällt.
--   habits[key] = streak (aufeinanderfolgende Tage mit dieser Handlung)
-- Sobald eine Gewohnheit gefestigt ist (>= HABIT_FORM Tage) und an einem
-- Tag AUSBLEIBT, kommentiert das Tagebuch die Abweichung - einmal.
----------------------------------------------------------------------
local HABIT_FORM = 3

local function habitDB()
    local db = LivingAzerothCharDB
    if not db then return nil end
    db.habits = db.habits or {}        -- [key] = { streak, lastDay, broke }
    return db.habits
end

local HABIT_BREAK_EVENT = {
    tavern_evening = "HABIT_NO_TAVERN",
    fed_well       = "HABIT_NO_MEAL",
}

-- Wird vom Tages-Rollover gerufen: bewertet, welche Gewohnheiten der
-- ABGELAUFENE Tag erfüllt hat, und meldet gebrochene Routinen.
function ns:RollHabits(prevDayFlags)
    local h = habitDB(); if not h then return end
    local flags = prevDayFlags or {}
    for key, evt in pairs(HABIT_BREAK_EVENT) do
        local rec = h[key] or { streak = 0 }
        if flags[key] then
            rec.streak = (rec.streak or 0) + 1
            rec.broke = false
        else
            -- Gewohnheit war gefestigt und ist heute ausgeblieben.
            if (rec.streak or 0) >= HABIT_FORM and not rec.broke then
                rec.broke = true
                if ns.NarrativeEvent then ns:NarrativeEvent(evt, {}) end
            end
            rec.streak = 0
        end
        h[key] = rec
    end
end

-- Tagesfahne setzen (aus Stress/Needs aufgerufen, sobald etwas passiert).
function ns:MarkHabit(key)
    local s = ns.state; if not s then return end
    s.dayFlags = s.dayFlags or {}
    s.dayFlags[key] = true
end

----------------------------------------------------------------------
-- INNERE KONFLIKTE: Zwei Züge, die einander widersprechen, erzeugen ein
-- Grübeln - der Charakter spürt die Spannung in sich selbst. Selten und
-- mit langem Cooldown, sonst wird aus Tiefe Gejammer.
----------------------------------------------------------------------
local CONFLICTS = {
    { a = "HERMIT",    b = "LEADER",     evt = "CONFLICT_HERMIT_LEADER" },
    { a = "HERMIT",    b = "SOCIALITE",  evt = "CONFLICT_HERMIT_SOCIAL" },
    { a = "FIGHTER",   b = "DEVOUT",     evt = "CONFLICT_FIGHTER_DEVOUT" },
    { a = "RESTLESS",  b = "REGULAR",    evt = "CONFLICT_RESTLESS_REGULAR" },
    { a = "DRINKER",   b = "TOUGH",      evt = "CONFLICT_DRINKER_TOUGH" },
    { a = "NIGHTOWL",  b = "EARLYBIRD",  evt = "CONFLICT_NIGHT_MORNING" },
}

function ns:MaybeInnerConflict()
    if not ns.HasTrait then return end
    for _, c in ipairs(CONFLICTS) do
        if ns:HasTrait(c.a) and ns:HasTrait(c.b) then
            if ns.Ready and ns.Ready("conflict_" .. c.evt, 3 * 86400) then
                if ns.NarrativeEvent then ns:NarrativeEvent(c.evt, {}) end
                return c.evt
            end
        end
    end
    return nil
end
