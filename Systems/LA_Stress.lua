-- LA_Stress.lua
-- Stress steigt durch Kampf und Tod, baut sich in Ruhe wieder ab.
-- Hoher Stress drückt auf die Moral und lässt das HUD kurz zittern.

local ADDON, ns = ...

local sf = CreateFrame("Frame")
sf:RegisterEvent("PLAYER_REGEN_DISABLED")  -- Kampf beginnt
sf:RegisterEvent("PLAYER_DEAD")

sf:SetScript("OnEvent", function(_, event)
    if not ns.state then return end
    local s, c = ns.state, ns.cfg

    if event == "PLAYER_REGEN_DISABLED" then
        -- Pro Kampfeintritt etwas Stress, aber gedrosselt (nicht bei jedem Mob-Pull spammen).
        if ns.Ready("stress_combat", 20) then
            s.stress = ns.Clamp(s.stress + c.stressCombat, 0, 100)
        end
    elseif event == "PLAYER_DEAD" then
        s.stress = ns.Clamp(s.stress + c.stressDeath, 0, 100)
        s.morale = ns.Clamp(s.morale - 5, 0, 100)
        ns.Print(ns.L.MSG_DEATH)
        if ns.GrantBuff then ns:GrantBuff("geschwaecht") end
        if ns.ShakeHUD then ns:ShakeHUD() end
    end
end)

----------------------------------------------------------------------
-- LONG-TICK: Stress abbauen, Wechselwirkung mit Moral
----------------------------------------------------------------------
local function StressLongTick()
    local s, c = ns.state, ns.cfg

    -- Frisch vom Tod gezeichnet: man kommt noch nicht zur Ruhe.
    if ns.HasBuff and ns:HasBuff("geschwaecht") then
        if s.stress > 70 then s.morale = ns.Clamp(s.morale - 1, 0, 100) end
        return
    end

    s.stress = ns.Clamp(s.stress - c.stressDecay, 0, 100)

    -- Dauerstress nagt an der Moral.
    if s.stress > 70 then
        s.morale = ns.Clamp(s.morale - 1, 0, 100)
    end
end

----------------------------------------------------------------------
-- CORE-TICK: Effekte bei hohem Stress (Emote + HUD-Shake)
----------------------------------------------------------------------
local function StressCoreTick()
    local s = ns.state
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
