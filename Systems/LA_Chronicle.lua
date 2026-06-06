-- LA_Chronicle.lua
-- Langzeit-Gedächtnis pro Charakter: Statistik (Mahlzeiten, Getränke, Tode,
-- aktive Tage, längste Strähne ohne Tod), ein RP-Titel und ein Ereignis-Logbuch
-- (die letzten markanten Momente). Alles in SavedVariablesPerCharacter.

local ADDON, ns = ...
local L = ns.L
local MAX_HISTORY = 20

local function stats()
    local db = LivingAzerothCharDB
    if not db then return nil end
    db.stats = db.stats or {
        meals = 0, drinks = 0, deaths = 0,
        daysSeen = 0, lastDay = nil,
        born = time(), deathFreeSince = time(), bestStreak = 0,
    }
    db.history = db.history or nil
    return db.stats
end

-- Ereignis ins Logbuch schreiben (neueste zuerst).
function ns:LogEvent(text)
    local db = LivingAzerothCharDB
    if not db or not text then return end
    db.history = db.history or {}
    table.insert(db.history, 1, { t = time(), text = text })
    while #db.history > MAX_HISTORY do table.remove(db.history) end
end

function ns:GetHistory()
    return (LivingAzerothCharDB and LivingAzerothCharDB.history) or {}
end

function ns:RecordConsume(kind)
    local st = stats(); if not st then return end
    if kind == "drink" then st.drinks = st.drinks + 1 else st.meals = st.meals + 1 end
end

local function recordDeath()
    local st = stats(); if not st then return end
    st.deaths = st.deaths + 1
    local streak = time() - (st.deathFreeSince or time())
    if streak > (st.bestStreak or 0) then st.bestStreak = streak end
    st.deathFreeSince = time()
    local zone = (GetRealZoneText and GetRealZoneText()) or "?"
    ns:LogEvent(L.EV_DEATH:format(zone))
end

local function recordDay()
    local st = stats(); if not st then return end
    local today = date("%Y%m%d")
    if st.lastDay ~= today then
        local first = (st.daysSeen or 0) == 0
        st.daysSeen = (st.daysSeen or 0) + 1
        st.lastDay = today
        if first then ns:LogEvent(L.EV_FIRST) end
    end
end

function ns:GetChronicleTitle()
    local st = stats(); if not st then return L.T_NEWBIE end
    local bestDays = math.floor((st.bestStreak or 0) / 86400)
    if st.deaths == 0 and st.daysSeen >= 3 then return L.T_UNBLEMISHED end
    if bestDays >= 7                        then return L.T_VETERAN end
    if st.deaths >= 25                      then return L.T_RECKLESS end
    if st.drinks > 50 and st.drinks > st.meals then return L.T_THROAT end
    if st.meals >= 100                      then return L.T_GOURMET end
    if st.daysSeen >= 1                     then return L.T_WANDERER end
    return L.T_NEWBIE
end

function ns:FormatStreak(sec)
    sec = math.max(0, math.floor(sec or 0))
    local d = math.floor(sec / 86400)
    local h = math.floor((sec % 86400) / 3600)
    local m = math.floor((sec % 3600) / 60)
    if d > 0 then return L.CHR_DAYS_HOURS:format(d, h) end
    return L.CHR_HOURS_MIN:format(h, m)
end

-- Liefert die Statistik aufbereitet (für Logbuch-UI und /la chronik).
function ns:GetChronicleData()
    local st = stats()
    if not st then return nil end
    local current = time() - (st.deathFreeSince or time())
    local best = math.max(st.bestStreak or 0, current)
    return {
        title  = ns:GetChronicleTitle(),
        days   = st.daysSeen or 0,
        meals  = st.meals or 0,
        drinks = st.drinks or 0,
        deaths = st.deaths or 0,
        streak = ns:FormatStreak(best),
    }
end

function ns:PrintChronicle()
    local d = ns:GetChronicleData()
    if not d then ns.Print(L.CHR_NOEVENTS); return end
    ns.Print("=== " .. L.CHR_TITLE .. " ===")
    ns.Print(("%s: %s"):format(L.CHR_TITLE_LABEL, d.title))
    ns.Print(("%s: %d  |  %s: %d  |  %s: %d"):format(L.CHR_DAYS, d.days, L.CHR_MEALS, d.meals, L.CHR_DRINKS, d.drinks))
    ns.Print(("%s: %d  |  %s: %s"):format(L.CHR_DEATHS, d.deaths, L.CHR_STREAK, d.streak))
end

local cf = CreateFrame("Frame")
cf:RegisterEvent("PLAYER_LOGIN")
cf:RegisterEvent("PLAYER_DEAD")
cf:RegisterEvent("PLAYER_LEVEL_UP")
cf:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_LOGIN" then recordDay()
    elseif event == "PLAYER_DEAD" then recordDeath()
    elseif event == "PLAYER_LEVEL_UP" then
        if stats() then ns:LogEvent(L.EV_LEVEL:format(tonumber(arg1) or 0)) end
    end
end)
