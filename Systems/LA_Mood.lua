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

-- Long-Tick: Hauptstadt drückt aufs Gemüt.
local function MoodLongTick()
    if inCapital() then
        ns.state.morale = ns.Clamp(ns.state.morale - ns.cfg.moralCityMalus, 0, 100)
    end
end

-- Fröhliche Emotes -> Moral hoch.
local HAPPY = {
    dance=true, cheer=true, laugh=true, flirt=true, applaud=true,
    rofl=true, giggle=true, happy=true, smile=true, hug=true,
}

local function setupEmoteHook()
    if ns._moodHooked or not DoEmote then return end
    ns._moodHooked = true
    hooksecurefunc("DoEmote", function(token)
        if not ns.state or not ns.cfg.emotesEnabled then return end
        if type(token) ~= "string" then return end
        if not HAPPY[token:lower()] then return end
        if not ns.Ready("mood_emote", 45) then return end

        ns.state.morale = ns.Clamp(ns.state.morale + ns.cfg.moralEmoteBonus, 0, 100)

        -- in Gesellschaft eines Addon-Nutzers wirkt es stärker
        local near = ns.GetNearby and ns:GetNearby()
        if near and #near > 0 then
            ns.state.morale = ns.Clamp(ns.state.morale + 2, 0, 100)
            if token:lower() == "dance" then
                ns.Print(ns.L.MSG_DANCE_TOGETHER)
            end
        end
        if ns.RefreshNeedsUI then ns:RefreshNeedsUI() end
    end)
end

ns.SetupMood = setupEmoteHook
ns:OnLongTick(MoodLongTick)
