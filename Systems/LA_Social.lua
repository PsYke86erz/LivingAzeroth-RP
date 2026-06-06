-- LA_Social.lua
-- Das RP-Netzwerk zwischen Addon-Nutzern.
--
-- Wie "Erkennung in der Nähe" technisch sauber geht (ohne Chat zu scannen):
-- Wir broadcasten periodisch eine Addon-Message über den YELL-Channel
-- (begrenzte Reichweite = "in der Nähe"). Wer das Addon hat, antwortet bzw.
-- broadcastet selbst. So weiß jeder, welche Addon-Nutzer gerade in Reichweite
-- sind - inkl. deren Moral, Presence-Type und Status.
--
-- Alles rein addon-intern. Kein Eingriff in Blizzard-Systeme.

local ADDON, ns = ...

local HEARTBEAT_INTERVAL = 45    -- Sekunden zwischen Broadcasts
local STALE_AFTER        = 150   -- nach so vielen Sek. gilt jemand als "weg"

ns.nearby = {}   -- [spielername] = { time, morale, presence }

----------------------------------------------------------------------
-- PRESENCE-TYPE: ableitbar aus Moral, Basis-Archetyp wählbar
----------------------------------------------------------------------
local MORALE_WORDS = {
    {75, ns.L.MOR_RADIANT},
    {50, ns.L.MOR_COMPOSED},
    {25, ns.L.MOR_SHAKEN},
    {0,  ns.L.MOR_DESPAIR},
}

function ns:GetMoraleWord()
    local m = self.state.morale
    for _, def in ipairs(MORALE_WORDS) do
        if m >= def[1] then return def[2] end
    end
    return ns.L.MOR_DESPAIR
end

local VALID_PRESENCE = {
    ["Wanderer"]=true, ["Wächter"]=true, ["Einzelgänger"]=true,
    ["Anführer"]=true, ["Gequälte Seele"]=true,
}

function ns:SetPresence(p)
    if VALID_PRESENCE[p] then
        self.state.presence = p
        ns.Print("Presence-Type gesetzt: " .. p)
    else
        ns.Print("Unbekannter Typ. Möglich: Wanderer, Wächter, Einzelgänger, Anführer, Gequälte Seele")
    end
end

----------------------------------------------------------------------
-- BROADCAST / EMPFANG
----------------------------------------------------------------------
local function broadcast()
    if not ns.cfg.socialEnabled then return end
    local _, condWord = ns:GetCondition()
    local flags = ns:GetStatusFlags()
    -- Format: HB ^ version ^ presence ^ verfassung ^ flags
    local msg = string.format("HB^%s^%s^%s^%s",
        ns.version, ns.state.presence, condWord, flags ~= "" and flags or "-")
    C_ChatInfo.SendAddonMessage(ns.prefix, msg, "YELL")
end

function ns:HandleAddonMessage(prefix, msg, channel, sender)
    if prefix ~= ns.prefix then return end
    if not ns.cfg.socialEnabled then return end
    -- eigenen Namen rausfiltern
    local me = UnitName("player")
    local shortSender = sender and sender:match("^[^-]+") or sender
    if shortSender == me then return end

    local tag, ver, presence, condWord, flags = strsplit("^", msg)
    if tag == "HB" then
        ns.nearby[shortSender] = {
            time = time(),
            presence = presence or "?",
            condition = condWord or "?",
            flags = (flags and flags ~= "-") and flags or nil,
        }
    elseif tag == "COMMEND" then
        -- jemand hat MIR Anerkennung geschickt
        ns.state.morale = ns.Clamp(ns.state.morale + 5, 0, 100)
        ns.Print(("|cff66ff66%s schenkt dir Anerkennung.|r (+5 Moral)"):format(shortSender))
    end
end

-- Alte Einträge ausmisten + frische Liste liefern.
function ns:GetNearby()
    local now, list = time(), {}
    for name, data in pairs(ns.nearby) do
        if now - data.time > STALE_AFTER then
            ns.nearby[name] = nil
        else
            table.insert(list, {
                name = name, presence = data.presence,
                condition = data.condition, flags = data.flags,
            })
        end
    end
    return list
end

-- Frische Daten zu einem bestimmten Spieler (für Einheiten-Tooltip), oder nil.
function ns:GetNearbyByName(name)
    if not name then return nil end
    local short = name:match("^[^-]+") or name
    local data = ns.nearby[short]
    if data and (time() - data.time) <= STALE_AFTER then return data end
    return nil
end

----------------------------------------------------------------------
-- /commend an einen Spieler (per WHISPER-Addon-Message)
----------------------------------------------------------------------
function ns:Commend(target)
    if not target or target == "" then
        ns.Print("Nutzung: /la commend <Spielername>")
        return
    end
    if not ns.Ready("commend_" .. target, 300) then
        ns.Print("Du hast " .. target .. " vor Kurzem schon Anerkennung geschenkt.")
        return
    end
    C_ChatInfo.SendAddonMessage(ns.prefix, "COMMEND^", "WHISPER", target)
    ns.Print("Du schenkst " .. target .. " Anerkennung.")
end

----------------------------------------------------------------------
-- GEMEINSAME MAHLZEIT
-- Essen/Trinken in der Nähe eines Addon-Nutzers gibt einen kleinen RP-Bonus.
----------------------------------------------------------------------
function ns:OnSharedMeal(itemName, kind)
    local list = ns:GetNearby()
    if #list == 0 then return end
    if not ns.Ready("sharedmeal", 120) then return end

    ns.state.morale = ns.Clamp(ns.state.morale + 2, 0, 100)
    local who = list[1].name
    if #list > 1 then who = who .. " und " .. (#list - 1) .. " weiteren" end
    ns.Print(("Eine geteilte Mahlzeit mit %s wärmt das Gemüt. (+2 Moral)"):format(who))
end

----------------------------------------------------------------------
-- REGISTRIERUNG
----------------------------------------------------------------------
function ns:StartSocial()
    if self._socialRunning then return end
    self._socialRunning = true
    -- erster Broadcast leicht verzögert, danach im Intervall
    C_Timer.After(8, broadcast)
    C_Timer.NewTicker(HEARTBEAT_INTERVAL, broadcast)
end
