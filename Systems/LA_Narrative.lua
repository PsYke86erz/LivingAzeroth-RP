-- LA_Narrative.lua  (NEU in v0.18)
-- Regelbasierte, gewichtete Narrative-Engine (KEINE KI-Textgenerierung).
--
--   Eintrag = [Kontext-Opener] + [Ereignis im passenden Ton]
--             + [sozialer Einschub] + [Reflexion (Stress x Moral)]
--
-- Prioritäten (Konzept Kap. 5.1):
--   P1 - immer erzählen (Tod, Beinahe-Tod, Stufen, erster Dungeon, Verluste)
--   P2 - optional erzählen (Lagerfeuer, neue Gebiete, Soziales, Festmahl)
--   P3 - nur zusammenfassen (Routine-Mahlzeiten, Standardreise, Kämpfe)
--
-- Anti-Repetition (Kap. 5.2): Phrase-Memory (keine Variante doppelt innerhalb
-- der letzten 25 Einträge), Concept-Cooldown (gleiches P2-Ereignis nicht zweimal
-- kurz hintereinander), Story-Compression (P3 wird zu einem Summensatz).
--
-- Das Tagebuch simuliert keine Chatlogs. Es rekonstruiert Erinnerung.

local ADDON, ns = ...

local PHRASE_MEMORY  = 40      -- so viele zuletzt genutzte Varianten sind gesperrt
local CONCEPT_COOLDOWN = {     -- Sekunden, bevor dasselbe P2-Konzept wieder erzählt wird
    CAMPFIRE = 1800, TRAVEL_NEW = 600, FEAST = 1800, COMMEND = 900,
    SICK = 600, CURED = 600, DEP_START = 3600,
}
local PRIORITY = {
    DEATH = 1, NEAR_DEATH = 1, LEVEL_UP = 1, MILESTONE = 1, DUNGEON = 1,
    GROUP_DEATH = 1, SAVED_BY = 1, FIRST_DUNGEON_WITH = 1,
    FIRST_DUNGEON_GROUP = 1, LOOT_MINE = 1, LOOT_OTHER = 1, TRAIT = 1,
    CAMPFIRE = 2, FIRST_CAMPFIRE = 2, FIRST_CAMPFIRE_GROUP = 2,
    TRAVEL_NEW = 2, FEAST = 2,
    COMMEND = 2, SICK = 2, CURED = 2, DEP_START = 2,
    -- v0.23: das Gedächtnis spricht
    DREAM_DARK = 1, DREAM_BRIGHT = 1, DREAM_ABSURD = 1,
    MEMORY_DEATH = 2, MEMORY_NEAR = 2, MEMORY_LOOT = 2, MEMORY_RUN = 2,
    REUNION = 2,
    IDLE_HUNGRYNIGHT = 2, IDLE_COLDSOLO = 2, IDLE_HEAT = 2,
    IDLE_LONGROAD = 2, IDLE_GOODCOMPANY = 2, IDLE_CONTENT = 2,
    -- v0.24: Personen-Träume, Gewohnheiten, innere Konflikte
    DREAM_PERSON = 1, DREAM_LOST = 1,
    HABIT_NO_TAVERN = 2, HABIT_NO_MEAL = 2,
    CONFLICT_HERMIT_LEADER = 2, CONFLICT_HERMIT_SOCIAL = 2,
    CONFLICT_FIGHTER_DEVOUT = 2, CONFLICT_RESTLESS_REGULAR = 2,
    CONFLICT_DRINKER_TOUGH = 2, CONFLICT_NIGHT_MORNING = 2,
}

-- Ereignisse hinterlassen Gefühle (kurzlebig, färben nur die Stimme)
-- und Erinnerungsanker (das episodische Gedächtnis in LA_Memory).
local EMOTION_BY_KIND = {
    DEATH = { "grief", 1800 }, GROUP_DEATH = { "grief", 1800 },
    NEAR_DEATH = { "fear", 900 }, SAVED_BY = { "gratitude", 900 },
    LOOT_MINE = { "pride", 900 }, LEVEL_UP = { "pride", 600 },
    TRAIT = { "pride", 900 }, MILESTONE = { "pride", 900 },
}
local MEMORABLE = {
    DEATH = true, NEAR_DEATH = true, LOOT_MINE = true,
    TRAIT = true, MILESTONE = true,
}

-- Ereignisse, die pro Person feuern, aber als GRUPPE erzählt gehören:
-- kurz sammeln, dann EIN Eintrag ("mit X, Y und Z") statt drei Listenzeilen.
-- Wert = Ziel-Ereignis für die Mehrpersonen-Erzählung.
local AGGREGATE = {
    FIRST_DUNGEON_WITH = "FIRST_DUNGEON_GROUP",
    FIRST_CAMPFIRE     = "FIRST_CAMPFIRE_GROUP",
}
local aggQueue = {}   -- [kind] = { names = {}, data = ..., t = GetTime() }

local function joinNames(names)
    if #names == 1 then return names[1] end
    local sep = ns.NARR.nameAnd or " und "
    local head = table.concat(names, ", ", 1, #names - 1)
    return head .. sep .. names[#names]
end

----------------------------------------------------------------------
-- DB
----------------------------------------------------------------------
local function diary()
    local db = LivingAzerothCharDB
    if not db then return nil end
    if not db.diary then
        db.diary = {
            chapters = {},        -- { title, mood, startDay, entries = { {day, t, text} } }
            phraseMem = {},       -- Ringpuffer genutzter "key#index"
            conceptLast = {},     -- [kind] = letzter Erzähl-Zeitpunkt
            routine = { meals = 0, drinks = 0, fights = 0 },
            lastSummaryDay = nil,
            entryCount = 0,
            lastMoraleAtChapter = 0,
        }
    end
    return db.diary
end

-- Der Tagebuch-Tag folgt der SPIELUHR (GetGameTime): überschreitet sie
-- Mitternacht, beginnt ein neuer Tag. So passen "Tag" und "Uhrzeit" im
-- Kopf jedes Eintrags immer zusammen.
local function updateGameClock(d)
    if not d or not GetGameTime then return end
    local h, m = GetGameTime()
    local clock = h * 60 + (m or 0)
    if not d.gameDay then
        -- MIGRATION: alle bestehenden Einträge werden auf Spieluhr-Tage
        -- umgerechnet - Tag 1 beginnt beim ersten Eintrag, jeder Sprung der
        -- Stunden über Mitternacht zählt einen Tag hoch. Alte Echtzeit-Tage
        -- ("Tag 5" nach zwei Stunden Spielzeit) verschwinden damit.
        local day, prevH = 1, nil
        for _, ch in ipairs(d.chapters or {}) do
            for _, e in ipairs(ch.entries or {}) do
                if e.h then
                    if prevH and e.h < prevH then day = day + 1 end
                    prevH = e.h
                end
                e.day = day
            end
        end
        d.gameDay = day
    elseif d.lastClock and clock < d.lastClock - 1 then
        d.gameDay = d.gameDay + 1
        -- Tageswechsel: die Gewohnheiten des abgelaufenen Tages auswerten,
        -- dann die Tagesfahnen für den neuen Tag zurücksetzen.
        if ns.RollHabits then ns:RollHabits(ns.state and ns.state.dayFlags) end
        if ns.state then ns.state.dayFlags = {} end
    end
    d.lastClock = clock
end

local function dayNumber()
    local d = ns.GetDiary and ns:GetDiary()
    if not d then return 1 end
    updateGameClock(d)
    return d.gameDay or 1
end

----------------------------------------------------------------------
-- TON-AUSWAHL: Stress/Moral/Rasse bestimmen die Stimme.
----------------------------------------------------------------------
local RACE_TONE = {
    Orc = "blunt", Troll = "blunt",
    NightElf = "poetic", Tauren = "poetic",
    Scourge = "dark",
    -- alle anderen: neutral
}

local function pickTone()
    local s = ns.state
    local stress, morale = s.stress or 0, s.morale or 0
    local _, raceToken = UnitRace and UnitRace("player")
    local raceTone = RACE_TONE[raceToken or ""]

    -- Gewichte aufbauen
    local w = { neutral = 3 }
    if raceTone then w[raceTone] = (w[raceTone] or 0) + 3 end
    if stress >= 70 then w.survival = (w.survival or 0) + 4 end
    if morale <= -35 then w.dark = (w.dark or 0) + 4 end
    if morale >= 55 and stress < 40 then w.bright = (w.bright or 0) + 4 end
    if morale >= 30 and raceTone == "poetic" then w.poetic = w.poetic + 2 end

    -- Akute Emotionen färben die Stimme stärker als die Grundstimmung.
    local emo = ns.GetEmotion and ns:GetEmotion()
    if emo == "fear" or emo == "grief" then w.dark = (w.dark or 0) + 5
    elseif emo == "pride" or emo == "gratitude" then w.bright = (w.bright or 0) + 5 end

    local total = 0
    for _, v in pairs(w) do total = total + v end
    local roll, acc = math.random() * total, 0
    for tone, v in pairs(w) do
        acc = acc + v
        if roll <= acc then return tone end
    end
    return "neutral"
end

----------------------------------------------------------------------
-- ANTI-REPETITION: Variante wählen, die zuletzt NICHT benutzt wurde.
----------------------------------------------------------------------
local function remember(d, id)
    table.insert(d.phraseMem, id)
    while #d.phraseMem > PHRASE_MEMORY do table.remove(d.phraseMem, 1) end
end

local function isRecent(d, id)
    for _, v in ipairs(d.phraseMem) do if v == id then return true end end
    return false
end

-- Wählt aus pool eine Variante; key macht die IDs eindeutig.
local function pickFresh(d, key, pool)
    if not pool or #pool == 0 then return nil end
    local start = math.random(#pool)
    for offset = 0, #pool - 1 do
        local i = ((start + offset - 1) % #pool) + 1
        local id = key .. "#" .. i
        if not isRecent(d, id) then
            remember(d, id)
            return pool[i]
        end
    end
    -- Alles kürzlich benutzt: nimm die Variante, die am LÄNGSTEN zurückliegt
    -- (LRU) - so fühlt sich selbst ein erschöpfter Pool nie nach Echo an.
    local oldestIdx, oldestPos = start, math.huge
    for i = 1, #pool do
        local id = key .. "#" .. i
        for pos, mem in ipairs(d.phraseMem) do
            if mem == id then
                if pos < oldestPos then oldestPos = pos; oldestIdx = i end
                break
            end
        end
    end
    remember(d, key .. "#" .. oldestIdx)
    return pool[oldestIdx]
end

-- Ereignis-Satz: gewünschter Ton, Fallback auf neutral, dann irgendwas.
local function pickEventLine(d, kind, tone)
    local ev = ns.NARR.events[kind]
    if not ev then return nil end
    local pool = ev[tone]
    if pool and #pool > 0 then return pickFresh(d, kind .. ":" .. tone, pool) end
    if ev.neutral and #ev.neutral > 0 then return pickFresh(d, kind .. ":neutral", ev.neutral) end
    for t, p in pairs(ev) do
        if #p > 0 then return pickFresh(d, kind .. ":" .. t, p) end
    end
    return nil
end

----------------------------------------------------------------------
-- PLATZHALTER
----------------------------------------------------------------------
local function fill(text, data)
    if not text then return nil end
    data = data or {}
    return (text:gsub("{(%w+)}", function(k)
        local v = data[k]
        if v ~= nil then return tostring(v) end
        if k == "zone" then return (GetRealZoneText and GetRealZoneText()) or "?" end
        return "{" .. k .. "}"
    end))
end

----------------------------------------------------------------------
-- SOZIALER EINSCHUB (Konzept: Erwähnung nur mit Bedeutung + Cooldown)
----------------------------------------------------------------------
local function socialClause(d, eventKind)
    if not (IsInGroup and IsInGroup()) then return nil end
    local name, r = ns.TopRelation and ns:TopRelation(true)
    if not name or not r then return nil end
    local tier = ns:BondTier(r.bond)
    if tier == 0 then return nil end
    -- Nicht in Ereignissen, die die Person ohnehin nennen.
    if eventKind == "SAVED_BY" or eventKind == "GROUP_DEATH"
       or eventKind == "FIRST_DUNGEON_WITH" or eventKind == "FIRST_CAMPFIRE"
       or eventKind == "COMMEND" then return nil end
    if not ns:MentionReady(name, "diary", 1200) then return nil end

    -- Rückbezug auf Meilensteine (Kap. 8) ab Stufe 3 gelegentlich.
    if tier >= 3 and math.random() < 0.3 and r.milestones and r.milestones.first_meet then
        local line = pickFresh(d, "social:recall", ns.NARR.social.recall)
        if line then return fill(line, { name = name, zone = r.milestones.first_meet.zone }) end
    end
    local pool = ns.NARR.social["tier" .. tier]
    local line = pickFresh(d, "social:tier" .. tier, pool)
    return line and fill(line, { name = name }) or nil
end

-- Gruppenstimmung als gelegentlicher Zusatz.
local function groupClause(d)
    if not (IsInGroup and IsInGroup()) then return nil end
    local g = ns.GetGroupState and ns:GetGroupState()
    if not g then return nil end
    if g.tension >= 60 then return pickFresh(d, "grp:tension", ns.NARR.social.tension_high) end
    if g.cohesion >= 70 then return pickFresh(d, "grp:coh_hi", ns.NARR.social.cohesion_high) end
    if g.cohesion <= 15 and g.tension >= 30 then return pickFresh(d, "grp:coh_lo", ns.NARR.social.cohesion_low) end
    return nil
end

----------------------------------------------------------------------
-- KAPITEL
----------------------------------------------------------------------
function ns:NewChapter(mood)
    local d = diary(); if not d then return nil end
    local title = pickFresh(d, "chapter", ns.NARR.chapterTitles) or "?"
    title = fill(title, {})
    local ch = { title = title, mood = mood or "neutral", startDay = dayNumber(), entries = {} }
    table.insert(d.chapters, ch)
    d.lastMoraleAtChapter = ns.state and ns.state.morale or 0
    return ch
end

local function currentChapter(d)
    local ch = d.chapters[#d.chapters]
    if ch then return ch end
    return ns:NewChapter("neutral")
end

local function maybeNewChapter(d, kind)
    local ch = d.chapters[#d.chapters]
    if not ch then return end
    local entries = #ch.entries
    local morale = ns.state and ns.state.morale or 0
    local swing = math.abs(morale - (d.lastMoraleAtChapter or 0))
    if kind == "MILESTONE"
       or entries >= (ns.cfg.diaryChapterLen or 12)
       or (swing >= 50 and entries >= 4) then
        local mood = "neutral"
        if morale <= -35 then mood = "dark" elseif morale >= 45 then mood = "bright" end
        ns:NewChapter(mood)
    end
end

----------------------------------------------------------------------
-- EINTRAG SCHREIBEN
----------------------------------------------------------------------
local function trimDiary(d)
    local maxE = ns.cfg.diaryMaxEntries or 240
    while d.entryCount > maxE and #d.chapters > 1 do
        local first = d.chapters[1]
        if #first.entries > 0 then
            table.remove(first.entries, 1)
            d.entryCount = d.entryCount - 1
        else
            table.remove(d.chapters, 1)
        end
    end
end

-- Skizzen: kleine Illustrationen, wie man sie in alte Reisetagebücher
-- kritzelt. Nur bei Höhepunkten - eine Skizze pro Erlebnis, nie Tapete.
local SKETCH = {
    TRAVEL_NEW = { "Interface\\Icons\\INV_Misc_Map_01",
                   "Interface\\Icons\\INV_Misc_Map02",
                   "Interface\\Icons\\INV_Misc_Map_08" },
    MILESTONE  = { "Interface\\Icons\\INV_Misc_Book_09" },
    TRAIT      = { "Interface\\Icons\\INV_Misc_Book_07" },
    DEATH      = { "Interface\\Icons\\INV_Misc_Bone_HumanSkull_01" },
    NEAR_DEATH = { "Interface\\Icons\\INV_Misc_Bone_HumanSkull_01" },
    FEAST      = { "Interface\\Icons\\INV_Misc_Food_47" },
}

local function sketchFor(kind, data)
    -- Beute: der Gegenstand selbst wird "abgezeichnet".
    if (kind == "LOOT_MINE" or kind == "LOOT_OTHER") and data and data.item then
        local tex = select(10, GetItemInfo(data.item))
        if tex then return tex end
    end
    local pool = SKETCH[kind]
    if pool then return pool[math.random(#pool)] end
    return nil
end

-- Mechanische Schlusskorrektur JEDER Tagebuchzeile (keine KI, aber räumt die
-- typischen Bausteinen-Patzer weg): unaufgelöste {Platzhalter}, Leerzeichen vor
-- Satzzeichen, Mehrfach-Leerzeichen, fehlender Schlusspunkt, Satzanfang groß.
local function polish(s)
    if not s or s == "" then return s end
    s = s:gsub("{%w+}", "")                  -- nie aufgelöste Platzhalter raus
    s = s:gsub("%s+([,%.;:!%?])", "%1")       -- Leerzeichen vor Satzzeichen weg
    s = s:gsub("%s%s+", " ")                   -- Mehrfach-Leerzeichen -> eines
    s = s:gsub("^%s+", ""):gsub("%s+$", "")    -- Rand-Leerzeichen trimmen
    s = s:gsub(" %-%s*$", "")                  -- abschließendes " -" entfernen
    s = s:gsub("^(%l)", string.upper)          -- Satzanfang groß (nur ASCII, lässt Umlaute in Ruhe)
    local okEnd = s:find("[%.!%?»\"]$") or s:sub(-3) == "…"
    if not okEnd then s = s .. "." end
    return s
end

-- Dezente Chat-Notiz, dass ein Eintrag dazukam (mit kurzem Spam-Schutz).
local function announceEntry()
    if ns.cfg and ns.cfg.diaryAnnounce == false then return end
    local now = (GetTime and GetTime()) or 0
    if ns._lastDiaryMsg and (now - ns._lastDiaryMsg) < 20 then return end
    ns._lastDiaryMsg = now
    local msg = (ns.L and ns.L.DIARY_NEW) or "Neuer Eintrag im Abenteuerbuch."
    DEFAULT_CHAT_FRAME:AddMessage("|cff8ec5ffLiving Azeroth|r  |cffd9b25a" .. msg .. "|r")
end

local function writeEntry(d, text, sketch)
    if not text or text == "" then return end
    text = polish(text)
    if sketch then
        text = text .. "\n|T" .. sketch .. ":32:32|t"
    end
    local ch = currentChapter(d)
    local h, m = 0, 0
    if GetGameTime then h, m = GetGameTime() end
    table.insert(ch.entries, { day = dayNumber(), t = time(), text = text,
        h = h, m = m or 0, zone = (GetRealZoneText and GetRealZoneText()) or "?" })
    d.entryCount = (d.entryCount or 0) + 1
    trimDiary(d)
    announceEntry()
    if ns.RefreshDiary then ns:RefreshDiary() end
end

----------------------------------------------------------------------
-- HAUPT-EINGANG: Ereignis melden
----------------------------------------------------------------------
----------------------------------------------------------------------
-- KOMPOSITORISCHE SATZ-ENGINE (v0.20)
-- Sätze entstehen aus Fragmenten: [Einstieg] + KERN + [Färbung] + [Ausklang].
-- Der Kern trägt das Ereignis (tongefiltert), die Färbung den Augenblick
-- (Nacht, Kälte, Hunger, Gesellschaft ...). Vier kleine Pools ergeben
-- TAUSENDE Kombinationen pro Ereignis - und die Phrasen-Erinnerung sorgt
-- dafür, dass sich nichts davon kurzfristig wiederholt.
----------------------------------------------------------------------
local function pickColor(d)
    local F = ns.NARR.frag and ns.NARR.frag._color
    if not F then return nil end
    local s = ns.state
    local keys = {}
    if ns.IsNight and ns:IsNight() then keys[#keys+1] = "night" end
    if (s.temp or 0) <= -3 then keys[#keys+1] = "cold" end
    if (s.temp or 0) >= 3 then keys[#keys+1] = "heat" end
    if (s.hunger or 100) < 35 then keys[#keys+1] = "hungry" end
    if (s.fatigue or 100) < 35 then keys[#keys+1] = "weary" end
    if IsInGroup and IsInGroup() then keys[#keys+1] = "group" else keys[#keys+1] = "solo" end
    keys[#keys+1] = "generic"
    local key = keys[math.random(#keys)]
    local pool = F[key]
    if not pool or #pool == 0 then pool = F.generic end
    return pickFresh(d, "color:" .. key, pool)
end

local function composeFrag(d, kind, data, tone)
    local F = ns.NARR.frag and ns.NARR.frag[kind]
    if not F then return nil end
    local parts = {}
    -- needs erzwingt, dass ein Pflicht-Platzhalter (z.B. {zone}/{name}) im Eintrag
    -- landet: dann feuert der open immer (seine Bausteine tragen ihn). Sonst 60%.
    local openChance = F.needs and 1 or 0.6
    if F.open and #F.open > 0 and math.random() < openChance then
        local l = pickFresh(d, "frag:" .. kind .. ":open", F.open)
        if F.needs and l and not l:find(F.needs, 1, true) then
            -- gewählter open trägt den Platzhalter nicht: nimm den ersten, der ihn hat
            for _, cand in ipairs(F.open) do
                if cand:find(F.needs, 1, true) then l = cand; break end
            end
        end
        if l then parts[#parts+1] = fill(l, data) end
    end
    local corePool = F.core[tone] or F.core.neutral
    local core = corePool and pickFresh(d, "frag:" .. kind .. ":core:" .. tone, corePool)
    if not core and corePool ~= F.core.neutral and F.core.neutral then
        core = pickFresh(d, "frag:" .. kind .. ":core:neutral", F.core.neutral)
    end
    if not core then return nil end
    parts[#parts+1] = fill(core, data)
    -- Atmosphärische Einschübe (Wetter/Tageszeit) passen nur zu "weltlichen"
    -- Ereignissen. Introspektive Events (Träume, Grübeleien) setzen noColor
    -- und bleiben reiner Gedanke - sonst bräche der Ton.
    if not F.noColor and math.random() < 0.5 then
        local c = pickColor(d)
        if c then parts[#parts+1] = fill(c, data) end
    end
    if F.close and #F.close > 0 and math.random() < 0.45 then
        local l = pickFresh(d, "frag:" .. kind .. ":close", F.close)
        if l then parts[#parts+1] = fill(l, data) end
    end
    return table.concat(parts, " ")
end

-- Für Neugierige und Tests: wie viele Kombinationen kann ein Ereignis?
function ns:NarrVariantCount(kind)
    local F = ns.NARR.frag and ns.NARR.frag[kind]
    if not F then
        local ev = ns.NARR.events[kind]; if not ev then return 0 end
        local n = 0; for _, p in pairs(ev) do n = n + #p end
        return n
    end
    local colors = 0
    if not F.noColor then
        for _, p in pairs(ns.NARR.frag._color or {}) do colors = colors + #p end
    end
    local cores = 0
    for _, p in pairs(F.core) do cores = cores + #p end
    return ((F.open and #F.open or 0) + 1) * cores * (colors + 1) * ((F.close and #F.close or 0) + 1)
end


function ns:NarrativeEvent(kind, data)
    if ns.cfg and ns.cfg.narrEnabled == false then return end
    local d = diary(); if not d then return end
    data = data or {}

    -- Gruppen-Aggregation: Namen einsammeln statt einzeln aufzuzählen.
    if AGGREGATE[kind] and data.name then
        local q = aggQueue[kind]
        if not q then q = { names = {}, data = data }; aggQueue[kind] = q end
        q.names[#q.names + 1] = data.name
        q.t = GetTime()
        return
    end

    local prio = PRIORITY[kind] or 3

    -- P3: nur zählen, nie einzeln erzählen (Story Compression).
    if prio == 3 then
        if kind == "MEAL"  then d.routine.meals  = d.routine.meals  + 1 end
        if kind == "DRINK" then d.routine.drinks = d.routine.drinks + 1 end
        if kind == "FIGHT" then d.routine.fights = d.routine.fights + 1 end
        return
    end

    -- P2: Concept-Cooldown (gleiche Ereignisart nicht zweimal kurz nacheinander).
    if prio == 2 then
        local cd = CONCEPT_COOLDOWN[kind] or 900
        local last = d.conceptLast[kind]
        if last and (time() - last) < cd then return end
        d.conceptLast[kind] = time()
        -- P2 ist "optional erzählen": gelegentlich bewusst schweigen.
        if math.random() < 0.15 then return end
    end

    local tone = pickTone()
    local parts = {}

    -- Opener (nur manchmal, sonst wirkt jedes Blatt gleich).
    if math.random() < 0.45 and ns.Ready("narr_opener", 240) then
        local pool
        local night = ns.IsNight and ns:IsNight()
        local grouped = IsInGroup and IsInGroup()
        if night and math.random() < 0.4 then pool = ns.NARR.openers.night
        elseif grouped then pool = ns.NARR.openers.group
        elseif math.random() < 0.5 then pool = ns.NARR.openers.solo
        else pool = ns.NARR.openers.generic end
        local line = pickFresh(d, "opener", pool)
        if line then parts[#parts+1] = fill(line, data) end
    end

    -- Das Ereignis selbst.
    local evLine = composeFrag(d, kind, data, tone) or pickEventLine(d, kind, tone)
    if not evLine then return end
    parts[#parts+1] = fill(evLine, data)

    local sketch = sketchFor(kind, data)

    -- Sozialer Einschub / Gruppenstimmung (eines von beidem, nicht beides).
    local soc = socialClause(d, kind)
    if soc then
        parts[#parts+1] = soc
    elseif math.random() < 0.35 then
        local g = groupClause(d)
        if g then parts[#parts+1] = g end
    end

    -- Reflexion: P1 fast immer, P2 seltener.
    local reflectChance = (prio == 1) and 0.5 or 0.25
    if math.random() < reflectChance then
        local mind = ns.GetMindState and ns:GetMindState() or "steady"
        -- "wohlig satt" überschreibt neutrale Zustände.
        if mind == "steady" and ns.state.wellFed then mind = "content" end
        local pool = ns.NARR.reflections[mind] or ns.NARR.reflections.steady
        local line = pickFresh(d, "refl:" .. mind, pool)
        if line then parts[#parts+1] = line end
    end

    -- Klassen-Färbung: seltene Würze.
    if math.random() < 0.18 then
        local _, classToken = UnitClass and UnitClass("player")
        local pool = classToken and ns.NARR.classFlavor[classToken]
        if pool then
            local line = pickFresh(d, "class:" .. classToken, pool)
            if line then parts[#parts+1] = line end
        end
    end

    writeEntry(d, table.concat(parts, " "), sketch)
    local emoDef = EMOTION_BY_KIND[kind]
    if emoDef and ns.SetEmotion then ns:SetEmotion(emoDef[1], emoDef[2]) end
    if MEMORABLE[kind] and ns.RememberMoment then ns:RememberMoment(kind, data) end
    maybeNewChapter(d, kind)
end

----------------------------------------------------------------------
-- TAGES-ZUSAMMENFASSUNG (Story Compression für P3-Routine)
----------------------------------------------------------------------
function ns:FlushRoutineSummary(force)
    local d = diary(); if not d then return end
    local today = dayNumber()
    if not force and d.lastSummaryDay == today then return end

    local r = d.routine
    if (r.meals + r.drinks + r.fights) >= 3 then
        local line = pickFresh(d, "summary", ns.NARR.summary)
        if line then
            writeEntry(d, fill(line, { meals = r.meals, drinks = r.drinks, fights = r.fights }))
        end
    end
    d.routine = { meals = 0, drinks = 0, fights = 0 }
    d.lastSummaryDay = today
end

----------------------------------------------------------------------
-- DUNGEON-LAUF ALS EINE ERZÄHLUNG (statt Einzelzeilen pro Person):
-- Beim Betreten der Instanz beginnt ein "Lauf"; Kämpfe, Rettungen,
-- Beinahe-Tode und Beute sammeln sich darin. Beim Verlassen entsteht
-- EIN zusammenhängender Fließtext-Eintrag über den gemeinsamen Abstieg.
----------------------------------------------------------------------
local function composeRun(d, run)
    local parts = {}
    local line = pickFresh(d, "run:enter", ns.NARR.run.enter)
    if line then parts[#parts + 1] = fill(line, { zone = run.zone }) end

    -- Die Gruppe als Einheit, nicht als Liste.
    local g = ns.GetGroupState and ns:GetGroupState()
    if g then
        local pool = (g.cohesion >= 50) and ns.NARR.run.team_high or ns.NARR.run.team_low
        line = pickFresh(d, "run:team", pool)
        if line then parts[#parts + 1] = line end
    end

    local fights = (d.routine.fights or 0) - (run.fights0 or 0)
    if fights > 0 then
        d.routine.fights = run.fights0   -- nicht doppelt in der Tageszusammenfassung
        line = pickFresh(d, "run:fights", ns.NARR.run.fights)
        if line then parts[#parts + 1] = fill(line, { fights = fights }) end
    end

    if run.near then
        line = pickFresh(d, "run:near", ns.NARR.run.neardeath)
        if line then parts[#parts + 1] = line end
    end
    if run.saved then
        line = pickFresh(d, "run:saved", ns.NARR.run.saved)
        if line then parts[#parts + 1] = fill(line, { name = run.saved }) end
    end
    for _, lootData in ipairs(run.loot or {}) do
        local pool = lootData.name and ns.NARR.run.loot_other or ns.NARR.run.loot_mine
        line = pickFresh(d, "run:loot", pool)
        if line then parts[#parts + 1] = fill(line, lootData) end
    end

    -- Abschluss-Reflexion (Stress x Moral).
    local mind = ns.GetMindState and ns:GetMindState() or "steady"
    local pool = ns.NARR.reflections[mind] or ns.NARR.reflections.steady
    line = pickFresh(d, "refl:" .. mind, pool)
    if line then parts[#parts + 1] = line end

    writeEntry(d, table.concat(parts, " "),
        "Interface\\Icons\\INV_Misc_Head_Dragon_01")   -- der Boss, skizziert
    if ns.BumpTrait then ns:BumpTrait("runs") end
    if ns.RememberMoment then ns:RememberMoment("RUN", { zone = run.zone }) end
end

local function NarrCoreTick()
    local d = diary(); if not d then return end
    updateGameClock(d)

    -- Aggregat-Queue: nach kurzer Sammelphase EIN Eintrag.
    for kind, q in pairs(aggQueue) do
        if GetTime() - (q.t or 0) > 3 then
            aggQueue[kind] = nil
            if #q.names == 1 then
                -- Einzelperson: das Original-Ereignis ohne Aggregation erzählen.
                local target = AGGREGATE[kind]
                q.data.name = q.names[1]
                AGGREGATE[kind] = nil
                ns:NarrativeEvent(kind, q.data)
                AGGREGATE[kind] = target
            else
                q.data.name = nil
                q.data.names = joinNames(q.names)
                ns:NarrativeEvent(AGGREGATE[kind], q.data)
            end
        end
    end

    -- Dungeon-Lauf: Betreten/Verlassen erkennen.
    local inside, kindI = false, nil
    if IsInInstance then inside, kindI = IsInInstance() end
    local inDungeon = inside and (kindI == "party" or kindI == "raid")
    if inDungeon and not ns._run then
        ns._run = { zone = (GetRealZoneText and GetRealZoneText()) or "?",
                    t = time(), fights0 = d.routine.fights or 0, loot = {} }
    elseif not inDungeon and ns._run then
        local run = ns._run
        ns._run = nil
        composeRun(d, run)
    end
end

-- Long-Tick: Tageswechsel erkennen -> Routine des Vortags zusammenfassen.
local lastSeenDay
local function NarrLongTick()
    local today = dayNumber()
    if lastSeenDay and today ~= lastSeenDay then
        ns:FlushRoutineSummary(true)
    end
    lastSeenDay = today
end

ns:OnCoreTick(NarrCoreTick)

----------------------------------------------------------------------
-- ZUGRIFF FÜR DIE UI
----------------------------------------------------------------------
function ns:GetDiary() return diary() end

ns:OnLongTick(NarrLongTick)
