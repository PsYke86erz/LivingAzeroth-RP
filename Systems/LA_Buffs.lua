-- LA_Buffs.lua
-- Addon-interne RP-"Buffs". KEINE echten Spieleffekte - reine Immersion.
-- Beispiele: Bier -> Beschwipst (+Moral über Zeit), Kaffee -> Hellwach
-- (Müdigkeit erholt sich auch unterwegs), Buff-Food -> Gestärkt.

local ADDON, ns = ...

-- Definitionen. Icons bewusst auf garantiert vorhandene Texturen.
ns.buffDefs = {
    beschwipst = {
        name = "Beschwipst", duration = 300,
        icon = "Interface\\Icons\\INV_Drink_05",
        desc = "Die Welt ist ein bisschen wärmer. (+Moral über Zeit)",
    },
    hellwach = {
        name = "Hellwach", duration = 300,
        icon = "Interface\\Icons\\Spell_Holy_MindVision",
        desc = "Wach und konzentriert. (Müdigkeit erholt sich auch unterwegs)",
    },
    gestaerkt = {
        name = "Gut gestärkt", duration = 600,
        icon = "Interface\\Icons\\Spell_Holy_WordFortitude",
        desc = "Eine ordentliche Mahlzeit im Bauch. (Wohlbefinden)",
    },
    geschwaecht = {
        name = "Geschwächt", duration = 180,
        icon = "Interface\\Icons\\Spell_Shadow_Haunting",
        desc = "Der Tod sitzt dir in den Knochen. (Du kommst noch nicht zur Ruhe)",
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
    if fresh then
        ns.Print(("Du fühlst dich %s."):format(def.name:lower()))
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
            table.insert(out, { key=key, name=def.name, icon=def.icon, remaining=expire-now, desc=def.desc })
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
    if ns:HasBuff("beschwipst") then ns.state.morale = ns.Clamp(ns.state.morale + 1, 0, 100) end
    if ns:HasBuff("gestaerkt")  then ns.state.morale = ns.Clamp(ns.state.morale + 0.5, 0, 100) end
    if changed and ns.RefreshBuffs then ns:RefreshBuffs() end
end

ns:OnLongTick(BuffsLongTick)
