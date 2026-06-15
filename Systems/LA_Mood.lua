-- LA_Mood.lua
-- Zusätzliche Moral-Dynamik aus der Umwelt und sozialem Verhalten (RP).
--   - In Hauptstädten sinkt die Moral langsam (Lärm, Enge, Anonymität).
--   - Fröhliche Emotes (/dance, /cheer, /laugh, /flirt, /applaud) heben sie.
--   - Tanzt/jubelt man in der Nähe eines anderen Addon-Nutzers: Extra-Bonus.

local ADDON, ns = ...

-- Hauptstädte (DE + EN), Kleinbuchstaben.
local CAPITALS = {
    ["sturmwind"]=true, ["stormwind city"]=true, ["stormwind"]=true,
    ["eisenschmiede"]=true, ["ironforge"]=true,
    ["darnassus"]=true,
    ["orgrimmar"]=true,
    ["donnerfels"]=true, ["thunder bluff"]=true,
    ["unterstadt"]=true, ["undercity"]=true,
}

local function inCapital()
    local zone = (GetRealZoneText and GetRealZoneText()) or ""
    return CAPITALS[zone:lower()] == true
end

-- Long-Tick: Hauptstadt drückt aufs Gemüt; Persönlichkeit färbt die Stimmung.
local function MoodLongTick()
    local s = ns.state
    if inCapital() then
        s.morale = ns.Clamp(s.morale - ns.cfg.moralCityMalus, -100, 100)
    end

    local p = s.personality
    local near = (ns.GetNearby and #ns:GetNearby()) or 0
    if p == "SOCIAL" then
        if near > 0 then
            s.morale = ns.Clamp(s.morale + 0.5, -100, 100)
        elseif not (IsInGroup and IsInGroup()) then
            -- Gesellige leiden allein; bei tiefer Moral umso mehr.
            local malus = 0.3
            local mf = ns.MoraleFactor and ns:MoraleFactor() or 0
            if mf < 0 then malus = malus * (1 - mf * (ns.cfg.moraleLonelyMod or 0.5)) end
            s.morale = ns.Clamp(s.morale - malus, -100, 100)
        end
    elseif p == "SOLO" then
        if near == 0 then s.morale = ns.Clamp(s.morale + 0.5, -100, 100) end
    elseif p == "DISTRUSTFUL" then
        if near >= 3 then s.morale = ns.Clamp(s.morale - 0.5, -100, 100) end
    elseif p == "CALM" then
        s.stress = ns.Clamp(s.stress - 0.5, 0, 100)   -- kommt schneller zur Ruhe
    end

    -- Schlafmangel drückt mit der Zeit aufs Gemüt.
    if (s.fatigue or 100) < 25 then
        s.morale = ns.Clamp(s.morale - 0.5, -100, 100)
    end
end

-- Fröhliche Emotes -> Moral hoch.
local HAPPY = {
    dance=true, cheer=true, laugh=true, flirt=true, applaud=true,
    rofl=true, giggle=true, happy=true, smile=true, hug=true,
}

local REST_POSE = { sleep=true, lay=true, lie=true, sit=true, kneel=true, rest=true }

local function setupEmoteHook()
    if ns._moodHooked or not DoEmote then return end
    ns._moodHooked = true
    hooksecurefunc("DoEmote", function(token)
        if not ns.state then return end
        if type(token) ~= "string" then return end
        local t = token:lower()

        -- Gesten formen den Charakter: Andacht beruhigt, Tanz beschwingt.
        if t == "pray" or t == "kneel" then
            if ns.BumpTrait then ns:BumpTrait("prayers") end
            if ns.HasTrait and ns:HasTrait("DEVOUT") then
                ns.state.stress = ns.Clamp(ns.state.stress - 1.5, 0, 100)
            end
        elseif t == "dance" then
            if ns.BumpTrait then ns:BumpTrait("dances") end
            if ns.HasTrait and ns:HasTrait("DANCER") and ns.Ready("trait_dance", 120) then
                ns.state.morale = ns.Clamp(ns.state.morale + 1, -100, 100)
            end
        end

        -- /sleep, /lay, /sit ... -> Ruhepose: Müdigkeit regeneriert überall (LA_Needs).
        if REST_POSE[t] then
            ns.state.poseRest = true
        end

        if not ns.cfg.emotesEnabled then return end
        if not HAPPY[t] then return end
        if not ns.Ready("mood_emote", 45) then return end

        ns.state.morale = ns.Clamp(ns.state.morale + ns.cfg.moralEmoteBonus, -100, 100)

        -- Geselligkeit zählt AUCH ohne Addon beim Gegenüber: fröhliches Emote
        -- mit befreundetem Spieler im Ziel oder Addon-Nutzer in der Nähe.
        local near = ns.GetNearby and ns:GetNearby()
        local friendTarget = UnitExists and UnitExists("target")
            and UnitIsPlayer and UnitIsPlayer("target")
            and UnitIsFriend and UnitIsFriend("player", "target")
        if (near and #near > 0) or friendTarget then
            ns.state.morale = ns.Clamp(ns.state.morale + 2, -100, 100)
            ns.state.stress = ns.Clamp(ns.state.stress - (ns.cfg.stressEmoteFriend or 2), 0, 100)
            if ns.BumpTrait then ns:BumpTrait("social") end
            if t == "dance" and near and #near > 0 then
                ns.Print(ns.L.MSG_DANCE_TOGETHER)
            end
        end
        if ns.RefreshNeedsUI then ns:RefreshNeedsUI() end
    end)
end

ns.SetupMood = setupEmoteHook
ns:OnLongTick(MoodLongTick)

-- Abgeschlossene Quests heben die Moral (jede, unabhängig von der Farbe) -
-- Quests sind Erfolgserlebnisse.
local qf = CreateFrame("Frame")
qf:RegisterEvent("QUEST_TURNED_IN")
qf:SetScript("OnEvent", function()
    if not ns.state then return end
    ns.state.morale = ns.Clamp(ns.state.morale + (ns.cfg.moralQuestBonus or 4), -100, 100)
    if ns.RefreshNeedsUI then ns:RefreshNeedsUI() end
end)
