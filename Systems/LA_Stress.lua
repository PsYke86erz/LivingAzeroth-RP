-- LA_Stress.lua  (v0.18: kompletter Umbau)
-- Stress entsteht aus Druck (Kampf, Mangel, Wetter, Nacht, Dauerreise,
-- Einsamkeit, Verluste) und baut sich in Ruhe ab (Taverne, Lagerfeuer,
-- Schlaf, Geselligkeit, sichere Städte, angenehmes Klima).
--
-- KERNIDEE (siehe Konzept): Stress bestimmt nicht, wer dein Charakter ist.
-- Moral bestimmt, wer er trotz des Stresses bleibt. Darum moduliert die
-- Moral den STRESSABBAU (hoch = schneller zur Ruhe, tief = es nagt länger),
-- beeinflusst aber niemals Kampfwerte.

local ADDON, ns = ...

----------------------------------------------------------------------
-- MORAL-MODERATION (zentrale Helfer, von mehreren Systemen genutzt)
----------------------------------------------------------------------
-- -1 (gebrochen) .. 0 (neutral) .. +1 (inspiriert)
function ns:MoraleFactor()
    return ns.Clamp((self.state.morale or 0) / 100, -1, 1)
end

-- Faktor auf den Stressabbau: Moral +100 -> x1.5, Moral -100 -> x0.5
function ns:StressDecayFactor()
    return 1 + ns:MoraleFactor() * (ns.cfg.moraleStressMod or 0.5)
end

-- Faktor auf Krankheitschancen: Tiefmoral macht anfälliger ("neue negative
-- Eigenschaften entstehen seltener" bei hoher Moral).
function ns:SickChanceFactor()
    return 1 - ns:MoraleFactor() * (ns.cfg.moraleSickMod or 0.4)
end

-- Faktor auf Sucht-Chancen: Komfortverhalten (Alkohol/Zucker/Koffein) wird
-- bei niedriger Moral wahrscheinlicher - bei hoher nicht leichter.
function ns:DepChanceFactor()
    local f = ns:MoraleFactor()
    if f < 0 then return 1 - f * (ns.cfg.moraleDepMod or 0.5) end
    return 1
end

----------------------------------------------------------------------
-- GEISTESZUSTAND (Stress x Moral) - für HUD-Tooltip und Tagebuch.
-- Die Spezialfälle aus dem Konzept ("Stress 0 + Moral -80" usw.).
----------------------------------------------------------------------
function ns:GetMindState()
    local s = self.state
    local st, mo = s.stress or 0, s.morale or 0
    if st <  15 and mo <= -60 then return "calm_empty"        end -- äußerlich Ruhe, innen leer
    if st >= 75 and mo >=  60 then return "pressured_unbroken" end -- die Hardcore-Legende
    if st >= 70 and mo <= -40 then return "breaking"           end
    if st <  25 and mo >=  55 then return "at_peace"           end
    if mo <= -35 then return "weary"   end
    if mo >=  45 then return "hopeful" end
    if st >= 60 then return "tense"    end
    return "steady"
end

----------------------------------------------------------------------
-- HAUPTSTÄDTE (sichere Orte: Stress sinkt; Moral-Malus bleibt in LA_Mood)
----------------------------------------------------------------------
local CAPITALS = {
    ["sturmwind"]=true, ["stormwind city"]=true, ["stormwind"]=true,
    ["eisenschmiede"]=true, ["ironforge"]=true,
    ["darnassus"]=true, ["orgrimmar"]=true,
    ["donnerfels"]=true, ["thunder bluff"]=true,
    ["unterstadt"]=true, ["undercity"]=true,
    ["shattrath"]=true, ["shattrath city"]=true,
    ["silbermond"]=true, ["silvermoon city"]=true,
    ["die exodar"]=true, ["the exodar"]=true, ["exodar"]=true,
}
local function inCapital()
    local zone = (GetRealZoneText and GetRealZoneText()) or ""
    return CAPITALS[zone:lower()] == true
end

----------------------------------------------------------------------
-- LAGERFEUER: eigenes Feuer erkennen (Zauber "Einfaches Lagerfeuer", ID 818).
-- Ehrliche Grenze: fremde Feuer können wir nicht zuverlässig erkennen.
----------------------------------------------------------------------
local CAMPFIRE_IDS = { [818]=true, [2786]=true }   -- Basic Campfire (+TBC-Rang)
local COOKING_IDS = { [2550]=true, [3102]=true, [3413]=true, [18260]=true, [33359]=true }
local FISHING_IDS = { [7620]=true, [7731]=true, [7732]=true, [18248]=true, [33095]=true }

function ns:IsAtCampfire()
    return (self.state.campfireUntil or 0) > time()
end

local function onCampfireLit()
    local s = ns.state
    s.campfireUntil = time() + (ns.cfg.campfireDuration or 240)
    if ns.NarrativeEvent then ns:NarrativeEvent("CAMPFIRE", {}) end
    if ns.OnGroupCampfire then ns:OnGroupCampfire() end
end

----------------------------------------------------------------------
-- KAMPF-KETTEN: mehrere Kämpfe kurz hintereinander zermürben.
----------------------------------------------------------------------
local combatChain, lastCombat = 0, 0

----------------------------------------------------------------------
-- GRUPPEN-TODE: Mitglieder-Scan (lebend -> tot) auf dem Core-Tick.
----------------------------------------------------------------------
local memberAlive = {}

local function scanGroupDeaths()
    if not IsInGroup or not IsInGroup() then
        if next(memberAlive) then memberAlive = {} end
        return
    end
    local prefix = (IsInRaid and IsInRaid()) and "raid" or "party"
    local count = (GetNumGroupMembers and GetNumGroupMembers()) or 0
    if prefix == "party" then count = count - 1 end   -- party zählt den Spieler mit
    for i = 1, math.min(count, 10) do
        local unit = prefix .. i
        if UnitExists and UnitExists(unit) then
            local name = UnitName(unit)
            local dead = UnitIsDeadOrGhost and UnitIsDeadOrGhost(unit)
            if name then
                if memberAlive[name] and dead then
                    -- Übergang lebend -> tot: das geht nicht spurlos vorbei.
                    local s, c = ns.state, ns.cfg
                    s.stress = ns.Clamp(s.stress + (c.stressGroupDeath or 8), 0, 100)
                    s.morale = ns.Clamp(s.morale - 4, -100, 100)
                    if ns.OnGroupMemberDied then ns:OnGroupMemberDied(name) end
                end
                memberAlive[name] = not dead
            end
        end
    end
end

----------------------------------------------------------------------
-- EVENTS
----------------------------------------------------------------------
local sf = CreateFrame("Frame")
sf:RegisterEvent("PLAYER_REGEN_DISABLED")
sf:RegisterEvent("PLAYER_DEAD")
sf:RegisterEvent("QUEST_TURNED_IN")
sf:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
sf:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")

sf:SetScript("OnEvent", function(_, event, arg1, arg2, arg3)
    if not ns.state then return end
    local s, c = ns.state, ns.cfg

    if event == "PLAYER_REGEN_DISABLED" then
        local now = time()
        if now - lastCombat <= 90 then combatChain = combatChain + 1 else combatChain = 1 end
        lastCombat = now
        if ns.BumpTrait then ns:BumpTrait("fights") end
        if ns.Ready("stress_combat", 20) then
            local add = c.stressCombat
            local chain = c.stressChainFight or 2
            -- Kämpfernaturen stecken Kampfketten besser weg.
            if ns.HasTrait and ns:HasTrait("FIGHTER") then chain = chain * 0.8 end
            if combatChain >= 3 then add = add + chain end
            s.stress = ns.Clamp(s.stress + add, 0, 100)
        end
        if ns.NarrativeEvent then ns:NarrativeEvent("FIGHT", {}) end

    elseif event == "PLAYER_DEAD" then
        if ns.BumpTrait then ns:BumpTrait("deaths") end
        -- Gezeichnete kennen das Ende schon - es erschüttert sie weniger.
        local marked = ns.HasTrait and ns:HasTrait("MARKED")
        s.stress = ns.Clamp(s.stress + (marked and (c.stressDeath - 7) or c.stressDeath), 0, 100)
        s.morale = ns.Clamp(s.morale - (marked and 3 or 5), -100, 100)
        ns.Print(ns.L.MSG_DEATH)
        if ns.GrantBuff then ns:GrantBuff("geschwaecht") end
        if ns.ShakeHUD then ns:ShakeHUD() end
        if ns.NarrativeEvent then
            ns:NarrativeEvent("DEATH", { zone = (GetRealZoneText and GetRealZoneText()) or "?" })
        end

    elseif event == "QUEST_TURNED_IN" then
        -- Erfolgreich abgeschlossene Abenteuer lassen den Druck abfallen.
        s.stress = ns.Clamp(s.stress - (c.stressQuestRelief or 3), 0, 100)

    elseif event == "UNIT_SPELLCAST_SUCCEEDED" then
        -- arg1=unit, arg3=spellID (Classic/TBC-API)
        if arg1 == "player" and CAMPFIRE_IDS[arg3] then
            if ns.BumpTrait then ns:BumpTrait("campfires") end
            onCampfireLit()
        end
        -- Kochen: Handwerk am Feuer beruhigt (und formt den Koch).
        if arg1 == "player" and COOKING_IDS[arg3] then
            if ns.BumpTrait then ns:BumpTrait("cooking") end
            if ns.HasTrait and ns:HasTrait("COOK") then
                s.stress = ns.Clamp(s.stress - 1, 0, 100)
                s.morale = ns.Clamp(s.morale + 0.5, -100, 100)
            end
        end

    elseif event == "UNIT_SPELLCAST_CHANNEL_START" then
        -- Angeln: die meditativste Tätigkeit Azeroths.
        if arg1 == "player" and FISHING_IDS[arg3] then
            if ns.BumpTrait then ns:BumpTrait("fishing") end
            if ns.HasTrait and ns:HasTrait("ANGLER") then
                s.stress = ns.Clamp(s.stress - 1, 0, 100)
            end
        end
    end
end)

----------------------------------------------------------------------
-- LONG-TICK: Quellen sammeln, Senken anwenden, moral-modulierter Abbau.
----------------------------------------------------------------------
local function StressLongTick()
    local s, c = ns.state, ns.cfg
    local p = s.personality

    ------------------------------------------------------------------
    -- QUELLEN
    ------------------------------------------------------------------
    local up = 0
    if (s.hunger or 100)  < 25 then up = up + (c.stressNeedLow or 1) end
    if (s.thirst or 100)  < 25 then up = up + (c.stressNeedLow or 1) end
    if (s.fatigue or 100) < 25 then up = up + (c.stressNeedLow or 1) end
    if math.abs(s.temp or 0) >= 3 then
        local w = c.stressTempExtreme or 1
        -- Wetterfeste haben gelernt, was Kälte und Glut vom Körper wollen.
        if ns.HasTrait and ns:HasTrait("WEATHERED") then w = w * 0.7 end
        up = up + w
    end

    -- Nachts wach UND draußen unterwegs
    local resting = IsResting and IsResting()
    -- Gewohnheit: abends im Gasthaus (Ruhezone bei Nacht).
    if resting and ns.IsNight and ns:IsNight() and ns.MarkHabit then
        ns:MarkHabit("tavern_evening")
    end
    if ns.IsNight and ns:IsNight() and not resting and not s.poseRest then
        if ns.BumpTrait then ns:BumpTrait("night") end
        -- Nachtschwärmer kennen die Dunkelheit - sie stresst nicht mehr.
        if not (ns.HasTrait and ns:HasTrait("NIGHTOWL")) then
            up = up + (c.stressNight or 0.5)
        end
    end

    -- Lange allein: nur, wenn der Charakter das überhaupt belastet.
    -- Einzelgänger sind immun; Gesellige leiden doppelt; Tiefmoral verstärkt.
    local inGroup = IsInGroup and IsInGroup()
    local nearby = (ns.GetNearby and #ns:GetNearby()) or 0
    if inGroup or nearby > 0 then
        s.soloSince = nil
    else
        s.soloSince = s.soloSince or time()
        local soloMin = (time() - s.soloSince) / 60
        if soloMin >= (c.stressSoloMinutes or 60) then
            if ns.BumpTrait then ns:BumpTrait("solo") end
        end
        if soloMin >= (c.stressSoloMinutes or 60) and p ~= "SOLO"
           and not (ns.HasTrait and ns:HasTrait("HERMIT")) then
            local lone = c.stressSolo or 0.6
            if p == "SOCIAL" then lone = lone * 2 end
            local mf = ns:MoraleFactor()
            if mf < 0 then lone = lone * (1 - mf * (c.moraleLonelyMod or 0.5)) end
            up = up + lone
        end
    end

    -- Dauerreise (ununterbrochene Bewegung; Stillstand resettet in CoreTick)
    if s.travelSince then
        local travelMin = (time() - s.travelSince) / 60
        if travelMin >= (c.stressTravelMinutes or 20) then
            if ns.BumpTrait then ns:BumpTrait("travelmin") end
            local t = c.stressTravel or 0.5
            if p == "ADVENTUROUS" then t = t * 0.5 end   -- Abenteurer reisen gern
            if ns.HasTrait and ns:HasTrait("WANDERER") then t = t * 0.7 end -- Wanderfüße
            if ns.HasTrait and ns:HasTrait("RIDER") then t = t * 0.85 end   -- Sattelfest
            -- Rastlose ziehen aus dem Unterwegssein sogar leise Freude.
            if ns.HasTrait and ns:HasTrait("RESTLESS") then
                s.morale = ns.Clamp(s.morale + 0.1, -100, 100)
            end
            up = up + t
        end
    end

    ------------------------------------------------------------------
    -- SENKEN
    ------------------------------------------------------------------
    local down = 0
    if resting then
        if ns.BumpTrait then ns:BumpTrait("tavern") end
        local rest = c.stressRestBonus or 2
        -- Stammgäste finden im Gasthaus schneller zur Ruhe.
        if ns.HasTrait and ns:HasTrait("REGULAR") then rest = rest + 0.5 end
        down = down + rest
    end
    if inCapital()          then down = down + (c.stressCapital or 1)    end
    if ns:IsAtCampfire() then
        local cf = c.stressCampfire or 2
        if ns.HasTrait and ns:HasTrait("CAMPER") then cf = cf + 0.5 end
        down = down + cf
    end
    if s.poseRest           then down = down + (c.stressSleepPose or 1.5) end
    if math.abs(s.temp or 0) < 1.5 then down = down + (c.stressPleasant or 0.5) end

    ------------------------------------------------------------------
    -- ANWENDEN: frisch vom Tod gezeichnet kommt man nicht zur Ruhe.
    ------------------------------------------------------------------
    if ns.HasBuff and ns:HasBuff("geschwaecht") then
        s.stress = ns.Clamp(s.stress + up, 0, 100)
        if s.stress > 70 then s.morale = ns.Clamp(s.morale - 1, -100, 100) end
        return
    end

    local decay = (c.stressDecay or 1.5) * ns:StressDecayFactor()
    s.stress = ns.Clamp(s.stress + up - down - decay, 0, 100)

    -- Dauerstress ohne Erholung nagt an der Moral.
    if s.stress > 70 then
        s.morale = ns.Clamp(s.morale - 1, -100, 100)
    end
end

----------------------------------------------------------------------
-- CORE-TICK: Reise-Tracker, Gruppen-Tode, Stress-Effekte
----------------------------------------------------------------------
local function StressCoreTick()
    local s = ns.state

    -- Reise-Tracking: Bewegung hält den Zähler am Leben, Stillstand resettet.
    local moving = ((GetUnitSpeed and GetUnitSpeed("player")) or 0) > 0.1
    if moving then
        s.travelSince = s.travelSince or time()
    else
        s.travelSince = nil
    end

    scanGroupDeaths()

    if s.stress > 70 then
        if ns.cfg.emotesEnabled and not InCombatLockdown() and ns.Ready("stress_sigh", 120) then
            DoEmote("sigh")
        end
        if ns.Ready("stress_shake", 15) and ns.ShakeHUD then
            ns:ShakeHUD()
        end
    end
end

ns:OnLongTick(StressLongTick)
ns:OnCoreTick(StressCoreTick)
