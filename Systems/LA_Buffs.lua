-- LA_Buffs.lua
-- Addon-interne RP-"Buffs". KEINE echten Spieleffekte - reine Immersion.
-- Beispiele: Bier -> Beschwipst (+Moral über Zeit), Kaffee -> Hellwach
-- (Müdigkeit erholt sich auch unterwegs), Buff-Food -> Gestärkt.

local ADDON, ns = ...

-- Definitionen. Namen/Beschreibungen aus dem Locale (DE/EN). Icons auf
-- garantiert vorhandene Texturen. "gesaettigt"/"erfrischt" sind die sichtbaren
-- Verzehr-Buffs, die ~17 s mit Countdown hochticken (wie der echte Food-Buff).
ns.buffDefs = {
    beschwipst = {
        name = ns.L.BUFF_BESCHWIPST, duration = 300,
        icon = "Interface\\Icons\\INV_Drink_05",
        desc = ns.L.BUFF_BESCHWIPST_D,
    },
    hellwach = {
        name = ns.L.BUFF_HELLWACH, duration = 300,
        icon = "Interface\\Icons\\Spell_Holy_MindVision",
        desc = ns.L.BUFF_HELLWACH_D,
    },
    gestaerkt = {
        name = ns.L.BUFF_GESTAERKT, duration = 600,
        icon = "Interface\\Icons\\Spell_Holy_WordFortitude",
        desc = ns.L.BUFF_GESTAERKT_D,
    },
    geschwaecht = {
        name = ns.L.BUFF_GESCHWAECHT, duration = 180, bad = true,
        icon = "Interface\\Icons\\Spell_Shadow_Haunting",
        desc = ns.L.BUFF_GESCHWAECHT_D,
    },
    gesaettigt = {
        name = ns.L.BUFF_GESAETTIGT, duration = 17, hideAnnounce = true,
        icon = "Interface\\Icons\\INV_Misc_Food_15",
        desc = ns.L.BUFF_GESAETTIGT_D,
    },
    erfrischt = {
        name = ns.L.BUFF_ERFRISCHT, duration = 17, hideAnnounce = true,
        icon = "Interface\\Icons\\INV_Drink_05",
        desc = ns.L.BUFF_ERFRISCHT_D,
    },
}

local function ensure()
    ns.state.activeBuffs = ns.state.activeBuffs or {}
    return ns.state.activeBuffs
end

function ns:GrantBuff(key)
    local def = self.buffDefs[key]
    if not def then return end
    local b = ensure()
    local fresh = not b[key] or b[key] < time()
    b[key] = time() + def.duration
    if fresh and not def.hideAnnounce then
        ns.Print(ns.L.MSG_BUFF_GAINED:format(def.name:lower()))
    end
    if ns.RefreshBuffs then ns:RefreshBuffs() end
end

function ns:HasBuff(key)
    local b = ns.state.activeBuffs
    return b and b[key] and b[key] > time()
end

-- Liste aktiver Buffs für HUD/Tooltip: { {key, name, icon, remaining, desc} }
function ns:GetActiveBuffs()
    local b, out, now = ensure(), {}, time()
    for key, expire in pairs(b) do
        local def = self.buffDefs[key]
        if def and expire > now then
            table.insert(out, { key=key, name=def.name, icon=def.icon, remaining=expire-now, desc=def.desc, bad=def.bad })
        end
    end
    return out
end

-- Long-Tick: abgelaufene entfernen + Effekte
local function BuffsLongTick()
    local b, now = ensure(), time()
    local changed = false
    for key, expire in pairs(b) do
        if expire <= now then b[key] = nil; changed = true end
    end
    -- passive Effekte
    if ns:HasBuff("beschwipst") then ns.state.morale = ns.Clamp(ns.state.morale + 1, -100, 100) end
    if ns:HasBuff("gestaerkt")  then ns.state.morale = ns.Clamp(ns.state.morale + 0.5, -100, 100) end
    if changed and ns.RefreshBuffs then ns:RefreshBuffs() end
end

ns:OnLongTick(BuffsLongTick)
