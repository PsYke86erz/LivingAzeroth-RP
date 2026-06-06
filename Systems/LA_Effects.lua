-- LA_Effects.lua
-- Zustandsabhängige Emotes. KEINE visuellen Vollbild-Effekte mehr:
-- Vignette/Verdunkelung wurde entfernt, weil sie auf Hardcore die Sicht
-- behindert und im Zweifel tödlich sein kann. Sicht bleibt immer frei.

local ADDON, ns = ...

local EMOTE_COOLDOWN = 90

local EMOTES = {
    hunger  = "groan",
    thirst  = "lick",
    fatigue = "yawn",
    overfull= "burp",
}

local function tryEmote(kind)
    if not ns.cfg.emotesEnabled then return end
    if InCombatLockdown() or UnitAffectingCombat("player") then return end
    if not ns.Ready("emote_" .. kind, EMOTE_COOLDOWN) then return end
    local token = EMOTES[kind]
    if token then DoEmote(token) end
end

local function EffectsCoreTick()
    local s = ns.state
    if s.hunger < 25 then
        tryEmote("hunger")
    elseif s.thirst < 25 then
        tryEmote("thirst")
    elseif s.fatigue < 25 then
        tryEmote("fatigue")
    end
end

function ns:OnOverfill()
    tryEmote("overfull")
    ns.Print(ns.L.MSG_OVERFILL)
end

function ns:OnTooFull(kind)
    if kind == "food" then
        ns.Print(ns.L.MSG_TOOFULL_FOOD)
    else
        ns.Print(ns.L.MSG_TOOFULL_DRINK)
    end
    tryEmote("overfull")
end

-- Bleibt als No-op erhalten, da andere Module ns:UpdateEffects() rufen.
function ns:UpdateEffects() end

ns:OnCoreTick(EffectsCoreTick)
