-- LA_TimeOfDay.lua
-- Tag/Nacht-Rhythmus anhand der WoW-Serverzeit (GetGameTime).
-- Nachts (21:00-05:59) wird man schneller müde - ausser man rastet (schläft) -
-- und es fühlt sich kälter an (siehe LA_Climate, das ns:IsNight() abfragt).
-- Bewusst simpel und robust: keine Wetter-API (gibt es in Classic nicht
-- zuverlässig), nur die saubere, immer verfügbare Spieluhr.

local ADDON, ns = ...

-- true zwischen 21:00 und 06:00 Serverzeit.
function ns:IsNight()
    if not GetGameTime then return false end
    local hour = GetGameTime()         -- erster Rückgabewert = Stunde (0-23)
    if type(hour) ~= "number" then return false end
    return hour >= 21 or hour < 6
end

-- "Morgen" / "Tag" / "Abend" / "Nacht" - für Grüsse/Tooltips.
function ns:TimeOfDay()
    if not GetGameTime then return "Tag" end
    local hour = GetGameTime()
    if type(hour) ~= "number" then return "Tag" end
    if hour < 6  then return "Nacht"  end
    if hour < 11 then return "Morgen" end
    if hour < 18 then return "Tag"    end
    if hour < 21 then return "Abend"  end
    return "Nacht"
end

-- Nachts wach zu sein zehrt zusätzlich an der Müdigkeit.
local function NightTick()
    if ns:IsNight() and not (IsResting and IsResting()) then
        ns.state.fatigue = ns.Clamp(ns.state.fatigue - ns.cfg.nightFatigue, 0, 100)
    end
end

ns:OnCoreTick(NightTick)
