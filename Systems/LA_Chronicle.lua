-- LA_Chronicle.lua
-- Langzeit-Gedächtnis pro Charakter: Statistik, RP-Titel und ein Ereignis-
-- Logbuch mit Tag-Nummern. Die Todeszählung steht NICHT mehr im Vordergrund -
-- erfasst wird die Geschichte des Charakters: Ernährung, Aktivität, Verfassung.

local ADDON, ns = ...
local L = ns.L
local MAX_HISTORY = 30
local MILESTONES = { [10]=true,[20]=true,[30]=true,[40]=true,[50]=true,[60]=true,[70]=true }

local function stats()
    local db = LivingAzerothCharDB
    if not db then return nil end
    local st = db.stats
    if not st then
        st = { meals=0, drinks=0, deaths=0, daysSeen=0, lastDay=nil,
               born=time(), deathFreeSince=time(), bestStreak=0 }
        db.stats = st
    end
    -- Defensiv: fehlende Felder nachziehen (Migration aus aelteren Versionen)
    st.foodCounts  = st.foodCounts  or {}
    st.drinkCounts = st.drinkCounts or {}
    st.condCounts  = st.condCounts  or {}
    st.tempCounts  = st.tempCounts  or {}
    st.stressMax   = st.stressMax   or 0
    st.moraleMin   = st.moraleMin   or 100
    st.played      = st.played      or 0
    st.born        = st.born        or time()
    st.deathFreeSince = st.deathFreeSince or time()
    if st.firstDungeon == nil then st.firstDungeon = false end
    return st
end

local function dayNumber(st)
    return math.floor((time() - (st.born or time())) / 86400) + 1
end

function ns:LogEvent(text)
    local db = LivingAzerothCharDB
    if not db or not text then return end
    local st = stats()
    db.history = db.history or {}
    table.insert(db.history, 1, { t = time(), day = dayNumber(st), text = text })
    while #db.history > MAX_HISTORY do table.remove(db.history) end
end

function ns:GetHistory() return (LivingAzerothCharDB and LivingAzerothCharDB.history) or {} end

function ns:RecordConsume(kind, name)
    local st = stats(); if not st then return end
    if kind == "drink" then
        st.drinks = st.drinks + 1
        if name then st.drinkCounts[name] = (st.drinkCounts[name] or 0) + 1 end
    else
        st.meals = st.meals + 1
        if name then st.foodCounts[name] = (st.foodCounts[name] or 0) + 1 end
    end
end

local function topKey(t)
    local best, bestN = nil, 0
    for k, n in pairs(t or {}) do if n > bestN then best, bestN = k, n end end
    return best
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
        st.daysSeen = (st.daysSeen or 0) + 1
        st.lastDay = today
        local total = dayNumber(st)
        if total == 100 or total == 365 then ns:LogEvent(L.EV_DAYS:format(total)) end
    end
end

function ns:GetChronicleTitle()
    local st = stats(); if not st then return L.T_NEWBIE end
    local bestDays = math.floor((st.bestStreak or 0) / 86400)
    if st.deaths == 0 and st.daysSeen >= 3 then return L.T_UNBLEMISHED end
    if bestDays >= 7                        then return L.T_VETERAN end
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

local function fmtPlayed(sec)
    sec = math.max(0, math.floor(sec or 0))
    local d = math.floor(sec / 86400)
    local h = math.floor((sec % 86400) / 3600)
    if d > 0 then return L.CHR_DAYS_HOURS:format(d, h) end
    local m = math.floor((sec % 3600) / 60)
    return L.CHR_HOURS_MIN:format(h, m)
end

-- Aufbereitete Daten fürs Logbuch und /la chronik.
function ns:GetChronicleData()
    local st = stats(); if not st then return nil end
    local current = time() - (st.deathFreeSince or time())
    local best = math.max(st.bestStreak or 0, current)
    return {
        title  = ns:GetChronicleTitle(),
        stature = (ns.GetStature and ns:GetStature()) or "-",
        height = (ns.GetHeight and ns:GetHeight()) or 0,
        weight = (ns.GetWeight and ns:GetWeight()) or 0,
        weightLow = (ns.GetWeightLow and ns:GetWeightLow()) or 0,
        weightHigh = (ns.GetWeightHigh and ns:GetWeightHigh()) or 0,
        days   = st.daysSeen or 0,
        meals  = st.meals or 0,
        drinks = st.drinks or 0,
        deaths = st.deaths or 0,
        streak = ns:FormatStreak(best),
        favFood = topKey(st.foodCounts) or "-",
        favDrink = topKey(st.drinkCounts) or "-",
        distance = math.floor((ns.state.distance or 0) / 1000),  -- in 1000 yards
        played = fmtPlayed(st.played),
        topCond = topKey(st.condCounts) or "-",
        stressMax = math.floor(st.stressMax or 0),
        moraleMin = math.floor(st.moraleMin or 100),
        -- aktueller Zustand (fürs Minimap-Menü)
        nowCond = (ns.GetCondition and select(2, ns:GetCondition())) or "-",
        nowTemp = (ns.GetClimateStage and (ns:GetClimateStage())) or "-",
        nowDiseases = (ns.GetDiseaseNames and #ns:GetDiseaseNames() > 0)
                      and table.concat(ns:GetDiseaseNames(), ", ") or nil,
    }
end

function ns:PrintChronicle()
    local d = ns:GetChronicleData()
    if not d then ns.Print(L.CHR_NOEVENTS); return end
    ns.Print("=== " .. L.CHR_TITLE .. " ===")
    ns.Print(("%s: %s   |   %s: %s, %d cm, %d kg"):format(L.CHR_TITLE_LABEL, d.title, L.LBL_STATURE, d.stature, d.height, d.weight))
    ns.Print(("%s: %d   %s: %d   %s: %s / %s"):format(L.CHR_MEALS, d.meals, L.CHR_DRINKS, d.drinks, L.CHR_FAV, d.favFood, d.favDrink))
    ns.Print(("%s: %d   %s: %s   %s: %s"):format(L.CHR_DAYS, d.days, L.CHR_STREAK, d.streak, L.CHR_PLAYED, d.played))
end

-- Sampling der Verfassung für die Statistik (Long-Tick).
local function ChronicleSample()
    local st = stats(); if not st then return end
    if ns.GetCondition then
        local _, word = ns:GetCondition()
        if word then st.condCounts[word] = (st.condCounts[word] or 0) + 1 end
    end
    local s = ns.state
    if (s.stress or 0) > (st.stressMax or 0) then st.stressMax = s.stress end
    if (s.morale or 100) < (st.moraleMin or 100) then st.moraleMin = s.morale end
end

local cf = CreateFrame("Frame")
cf:RegisterEvent("PLAYER_LOGIN")
cf:RegisterEvent("PLAYER_DEAD")
cf:RegisterEvent("PLAYER_LEVEL_UP")
cf:RegisterEvent("TIME_PLAYED_MSG")
cf:RegisterEvent("PLAYER_ENTERING_WORLD")
cf:SetScript("OnEvent", function(_, event, arg1)
    if event == "PLAYER_LOGIN" then
        recordDay()
        if RequestTimePlayed then RequestTimePlayed() end
    elseif event == "PLAYER_ENTERING_WORLD" then
        local st = stats()
        if st and not st.firstDungeon and IsInInstance then
            local inside, kind = IsInInstance()
            if inside and (kind == "party" or kind == "raid") then
                st.firstDungeon = true
                ns:LogEvent(L.EV_DUNGEON)
                if ns.NarrativeEvent then ns:NarrativeEvent("DUNGEON", {}) end
            end
        end
    elseif event == "PLAYER_DEAD" then
        recordDeath()
    elseif event == "PLAYER_LEVEL_UP" then
        local lvl = tonumber(arg1) or 0
        if stats() then
            if MILESTONES[lvl] then ns:LogEvent(L.EV_MILESTONE:format(lvl))
            else ns:LogEvent(L.EV_LEVEL:format(lvl)) end
        end
    elseif event == "TIME_PLAYED_MSG" then
        local st = stats(); if st then st.played = tonumber(arg1) or st.played end
    end
end)

ns:OnLongTick(ChronicleSample)
