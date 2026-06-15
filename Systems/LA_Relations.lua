-- LA_Relations.lua  (NEU in v0.18)
-- Social & Narrative Memory Engine: Mitspieler sind keine Namen im Chatlog,
-- sondern Beziehungen mit Gewicht. Funktioniert mit JEDEM Gruppenmitglied -
-- niemand braucht das Addon dafür.
--
-- Gespeichert wird pro Person:
--   bond (0-100), Interaktionen, Gruppenläufe, Rettungen, Lagerfeuer,
--   zuletzt gesehen, Meilensteine (erste Begegnung, erster Dungeon, ...).
-- Gespeichert wird NICHT: fertige Sätze. Die Narrative-Engine formt aus
-- diesen Daten Text - Ereignisse sind die Wahrheit, Sprache ist Interpretation.

local ADDON, ns = ...

local SAVE_THROTTLE  = 60      -- "gerettet"-Wertung höchstens 1x pro Minute
local LOWHP          = 0.35    -- unterhalb gilt eine Heilung als Rettung
local NEARDEATH      = 0.15    -- unterhalb gilt: dem Tod von der Schippe

----------------------------------------------------------------------
-- DB-ZUGRIFF
----------------------------------------------------------------------
local function relDB()
    local db = LivingAzerothCharDB
    if not db then return nil end
    db.relations = db.relations or {}
    return db.relations
end

local function groupDB()
    local db = LivingAzerothCharDB
    if not db then return nil end
    db.group = db.group or { cohesion = 0, tension = 0, trust = 0 }
    return db.group
end

local function rel(name)
    local db = relDB()
    if not db or not name then return nil end
    local r = db[name]
    if not r then
        r = { bond = 0, interactions = 0, groupRuns = 0, saved = 0,
              campfires = 0, lastSeen = time(), milestones = {},
              lastMention = {}, fallen = false }
        db[name] = r
        -- Erste Begegnung festhalten (Ort für spätere Rückbezüge).
        r.milestones.first_meet = { t = time(),
            zone = (GetRealZoneText and GetRealZoneText()) or "?" }
    end
    return r
end

----------------------------------------------------------------------
-- BOND-STUFEN (Konzept: 0-10 irrelevant ... 80+ emotionaler Anker)
----------------------------------------------------------------------
function ns:BondTier(bond)
    bond = bond or 0
    if bond >= 80 then return 4   -- emotionaler Anker
    elseif bond >= 60 then return 3   -- aktive narrative Rolle
    elseif bond >= 30 then return 2   -- gelegentliche Nennung
    elseif bond >= 10 then return 1   -- nur Gruppenreferenz
    else return 0 end                 -- keine Erwähnung
end

----------------------------------------------------------------------
-- GRUPPEN-MITGLIEDER ERMITTELN
----------------------------------------------------------------------
local function eachGroupMember(fn)
    if not (IsInGroup and IsInGroup()) then return end
    local prefix = (IsInRaid and IsInRaid()) and "raid" or "party"
    local count = (GetNumGroupMembers and GetNumGroupMembers()) or 0
    if prefix == "party" then count = count - 1 end
    for i = 1, math.min(count, 10) do
        local unit = prefix .. i
        if UnitExists and UnitExists(unit) and UnitIsPlayer and UnitIsPlayer(unit) then
            local name = UnitName(unit)
            if name then fn(name, unit) end
        end
    end
end

----------------------------------------------------------------------
-- MEILENSTEINE / EREIGNISSE (von außen aufgerufen)
----------------------------------------------------------------------
local function milestone(r, key)
    if r.milestones[key] then return false end
    r.milestones[key] = { t = time(),
        zone = (GetRealZoneText and GetRealZoneText()) or "?" }
    return true
end

-- /commend empfangen -> Beziehung wächst (aus LA_Social aufgerufen).
function ns:OnCommendFrom(name)
    local r = rel(name); if not r then return end
    r.bond = ns.Clamp(r.bond + (ns.cfg.bondCommend or 3), 0, 100)
    r.interactions = r.interactions + 1
end

-- Gruppenmitglied stirbt (aus LA_Stress).
function ns:OnGroupMemberDied(name)
    local r = rel(name); if not r then return end
    r.fallen = true   -- im Hardcore endgültig; sonst "ist gefallen und kehrte zurück"
    local g = groupDB()
    if g then
        g.tension  = ns.Clamp(g.tension + 15, 0, 100)
        g.cohesion = ns.Clamp(g.cohesion - 10, 0, 100)
    end
    if ns.NarrativeEvent then
        ns:NarrativeEvent("GROUP_DEATH", { name = name, bond = r.bond })
    end
end

-- Lagerfeuer entzündet, während man in Gruppe ist (aus LA_Stress).
function ns:OnGroupCampfire()
    eachGroupMember(function(name)
        local r = rel(name); if not r then return end
        r.campfires = r.campfires + 1
        r.bond = ns.Clamp(r.bond + 1, 0, 100)
        if milestone(r, "first_campfire") and ns.NarrativeEvent then
            ns:NarrativeEvent("FIRST_CAMPFIRE", { name = name, bond = r.bond })
        end
    end)
end

----------------------------------------------------------------------
-- COMBAT-LOG: Rettungen erkennen (Heilung auf mich bei wenig Leben).
-- Nur aktiv in Gruppe - sonst kostet das Parsen nur unnötig.
----------------------------------------------------------------------
local clf = CreateFrame("Frame")
local playerGUID

local function onCombatLog()
    if not (IsInGroup and IsInGroup()) then return end
    if not CombatLogGetCurrentEventInfo then return end
    local _, sub, _, srcGUID, srcName, _, _, dstGUID = CombatLogGetCurrentEventInfo()
    if dstGUID ~= playerGUID then
        -- ICH heile andere in Not: fürsorgliches Handeln formt den Charakter.
        if srcGUID == playerGUID and (sub == "SPELL_HEAL" or sub == "SPELL_PERIODIC_HEAL")
           and ns.BumpTrait and ns.Ready("trait_help", 60) then
            ns:BumpTrait("help")
        end
        return
    end
    if sub ~= "SPELL_HEAL" and sub ~= "SPELL_PERIODIC_HEAL" then return end
    if not srcName or srcGUID == playerGUID then return end

    local hp, hpMax = UnitHealth("player"), UnitHealthMax("player")
    if not hp or not hpMax or hpMax == 0 then return end
    if (hp / hpMax) > LOWHP then return end
    if not ns.Ready("rel_save_" .. srcName, SAVE_THROTTLE) then return end

    local short = srcName:match("^[^-]+") or srcName
    local r = rel(short); if not r then return end
    r.saved = r.saved + 1
    r.bond = ns.Clamp(r.bond + (ns.cfg.bondSaved or 2), 0, 100)
    local g = groupDB()
    if g then g.trust = ns.Clamp(g.trust + 3, 0, 100) end
    if ns._run then ns._run.saved = short end
    if milestone(r, "first_save") and ns.NarrativeEvent then
        ns:NarrativeEvent("SAVED_BY", { name = short, bond = r.bond })
    end
end

----------------------------------------------------------------------
-- BEINAHE-TOD: eigenes Leben unter 15% im Kampf.
----------------------------------------------------------------------
local function checkNearDeath()
    if not (UnitAffectingCombat and UnitAffectingCombat("player")) then return end
    local hp, hpMax = UnitHealth("player"), UnitHealthMax("player")
    if not hp or not hpMax or hpMax == 0 then return end
    if (hp / hpMax) > NEARDEATH then return end
    if not ns.Ready("near_death", 300) then return end

    local s = ns.state
    local hit = (ns.HasTrait and ns:HasTrait("SURVIVOR")) and 6 or 10
    -- Tiefengänger kennen den Rand des Abgrunds bereits.
    if ns.HasTrait and ns:HasTrait("DEEPDELVER") then hit = math.max(4, hit - 2) end
    s.stress = ns.Clamp(s.stress + hit, 0, 100)
    if ns.BumpTrait then ns:BumpTrait("survive") end
    if ns._run then ns._run.near = true end
    -- Wer dabei war, teilt die Erinnerung.
    local witness
    eachGroupMember(function(name)
        local r = rel(name)
        if r then
            milestone(r, "shared_near_death")
            r.bond = ns.Clamp(r.bond + 1, 0, 100)
            if not witness or r.bond > witness.bond then witness = { name = name, bond = r.bond } end
        end
    end)
    if ns.NarrativeEvent then
        ns:NarrativeEvent("NEAR_DEATH", {
            zone = (GetRealZoneText and GetRealZoneText()) or "?",
            name = witness and witness.name, bond = witness and witness.bond,
        })
    end
end

----------------------------------------------------------------------
-- LONG-TICK: Bond wächst mit gemeinsamer Zeit; GroupState atmet.
----------------------------------------------------------------------
local wasGrouped = false

local function RelLongTick()
    local c = ns.cfg
    local grouped = IsInGroup and IsInGroup()
    local g = groupDB()

    if grouped then
        eachGroupMember(function(name, unit)
            local r = rel(name); if not r then return end
            -- Wiedersehen: vertraute Gesichter nach langer Zeit erkennt
            -- das Gedächtnis - und das Tagebuch begrüßt sie.
            if r.bond >= 30 and time() - (r.lastSeen or 0) > 7 * 86400
               and ns.NarrativeEvent then
                ns:NarrativeEvent("REUNION", { name = name,
                    days = math.floor((time() - r.lastSeen) / 86400) })
            end
            r.bond = ns.Clamp(r.bond + (c.bondPerMinute or 0.25), 0, 100)
            r.lastSeen = time()
            if not wasGrouped then r.interactions = r.interactions + 1 end
            -- Erster gemeinsamer Dungeon
            if IsInInstance then
                local inside, kind = IsInInstance()
                if inside and (kind == "party" or kind == "raid") then
                    if not r.milestones.first_dungeon then
                        if milestone(r, "first_dungeon") then
                            r.groupRuns = r.groupRuns + 1
                            if ns.NarrativeEvent then
                                ns:NarrativeEvent("FIRST_DUNGEON_WITH", { name = name, bond = r.bond })
                            end
                        end
                    end
                end
            end
        end)
        if g then
            g.cohesion = ns.Clamp(g.cohesion + 0.5, 0, 100)
            g.tension  = ns.Clamp(g.tension - 1, 0, 100)
        end
    else
        if g and wasGrouped then
            -- Gruppe aufgelöst: Zustand klingt ab, verschwindet aber nicht sofort.
            g.cohesion = ns.Clamp(g.cohesion * 0.5, 0, 100)
            g.tension  = ns.Clamp(g.tension * 0.5, 0, 100)
        end
    end
    wasGrouped = grouped and true or false

    checkNearDeath()
end

----------------------------------------------------------------------
-- LOGIN: Bond-Decay für lange nicht gesehene Gefährten.
----------------------------------------------------------------------
function ns:ApplyRelationDecay()
    local db = relDB(); if not db then return end
    local perDay = ns.cfg.bondDecayPerDay or 1
    local now = time()
    for name, r in pairs(db) do
        local days = (now - (r.lastSeen or now)) / 86400
        if days >= 1 then
            r.bond = ns.Clamp(r.bond - days * perDay, 0, 100)
        end
        -- Bedeutungslos gewordene Bekanntschaften ausmisten (nie ein Meilenstein
        -- außer first_meet, Bond auf 0, ewig nicht gesehen).
        if r.bond <= 0 and days > 60 and not r.milestones.first_dungeon
           and not r.milestones.first_save and r.saved == 0 then
            db[name] = nil
        end
    end
end

----------------------------------------------------------------------
-- API für Narrative & UI
----------------------------------------------------------------------
function ns:GetGroupState()
    return groupDB() or { cohesion = 0, tension = 0, trust = 0 }
end

function ns:GetRelation(name)
    local db = relDB()
    return db and db[name] or nil
end

-- Stärkste Beziehung; presentOnly = nur aktuelle Gruppenmitglieder.
function ns:TopRelation(presentOnly)
    local db = relDB(); if not db then return nil end
    local best, bestName
    if presentOnly then
        eachGroupMember(function(name)
            local r = db[name]
            if r and (not best or r.bond > best.bond) then best, bestName = r, name end
        end)
    else
        for name, r in pairs(db) do
            if not best or r.bond > best.bond then best, bestName = r, name end
        end
    end
    if best then return bestName, best end
    return nil
end

-- Erwähnungs-Cooldown pro Person & Kontext (Konzept: keine Wiederholung
-- derselben Person im gleichen Kontext kurz hintereinander).
function ns:MentionReady(name, context, seconds)
    local r = ns:GetRelation(name)
    if not r then return false end
    r.lastMention = r.lastMention or {}
    local last = r.lastMention[context]
    if last and (time() - last) < (seconds or 900) then return false end
    r.lastMention[context] = time()
    return true
end

clf:RegisterEvent("PLAYER_LOGIN")
clf:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
clf:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        playerGUID = UnitGUID and UnitGUID("player")
        ns:ApplyRelationDecay()
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        onCombatLog()
    end
end)

ns:OnLongTick(RelLongTick)
