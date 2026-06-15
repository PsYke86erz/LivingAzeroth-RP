-- LA_Util.lua
-- Kleine Helfer. Nichts Magisches, aber spart überall Boilerplate.

local ADDON, ns = ...

ns.version = (C_AddOns and C_AddOns.GetAddOnMetadata and C_AddOns.GetAddOnMetadata(ADDON, "Version"))
          or (GetAddOnMetadata and GetAddOnMetadata(ADDON, "Version"))
          or "0.12.0"
ns.prefix  = "LivingAz"        -- Addon-Message-Prefix (max 16 Zeichen)

-- Werte in [min,max] festnageln.
function ns.Clamp(v, minV, maxV)
    if v < minV then return minV end
    if v > maxV then return maxV end
    return v
end

function ns.Round(v)
    return math.floor(v + 0.5)
end

-- Lineare Interpolation zwischen zwei Farben anhand t in [0,1].
function ns.LerpColor(c1, c2, t)
    t = ns.Clamp(t, 0, 1)
    return c1[1] + (c2[1] - c1[1]) * t,
           c1[2] + (c2[2] - c1[2]) * t,
           c1[3] + (c2[3] - c1[3]) * t
end

-- Farbe für einen Bedürfniswert: grün (satt) -> gelb -> rot (kritisch).
local GREEN  = {0.30, 0.80, 0.30}
local YELLOW = {0.90, 0.80, 0.20}
local RED    = {0.85, 0.20, 0.20}
function ns.NeedColor(value)
    value = ns.Clamp(value, 0, 100)
    if value >= 50 then
        return ns.LerpColor(YELLOW, GREEN, (value - 50) / 50)
    else
        return ns.LerpColor(RED, YELLOW, value / 50)
    end
end

-- Simpler Throttle-Container. ns.Ready(key, seconds) -> true wenn wieder erlaubt.
local lastFired = {}
function ns.Ready(key, seconds)
    local now = GetTime()
    local prev = lastFired[key]
    if not prev or (now - prev) >= seconds then
        lastFired[key] = now
        return true
    end
    return false
end

local PREFIXTAG = "|cff66ccff[Living Azeroth]|r "
function ns.Print(msg)
    DEFAULT_CHAT_FRAME:AddMessage(PREFIXTAG .. tostring(msg))
end
