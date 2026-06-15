-- LA_Events.lua
-- Klebt alles zusammen: Init, Item-Use-Erkennung, Addon-Kommunikation.
-- Lädt als LETZTE Datei, damit alle ns-Funktionen schon existieren.

local ADDON, ns = ...

local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:RegisterEvent("PLAYER_LOGIN")
f:RegisterEvent("PLAYER_LOGOUT")
f:RegisterEvent("CHAT_MSG_ADDON")
f:RegisterEvent("PLAYER_LEVEL_UP")
f:RegisterEvent("ZONE_CHANGED_NEW_AREA")
f:RegisterEvent("CHAT_MSG_LOOT")
f:RegisterEvent("MERCHANT_SHOW")
f:RegisterEvent("DUEL_FINISHED")

-- Loot-Muster aus Blizzards Globalstrings bauen (lokalisierungssicher).
local function lootPattern(g)
    if not g then return nil end
    return "^" .. g:gsub("%%d", "%%d+"):gsub("%%s", "(.+)")
end
local PAT_SELF  = { lootPattern(LOOT_ITEM_SELF_MULTIPLE), lootPattern(LOOT_ITEM_SELF) }
local PAT_OTHER = { lootPattern(LOOT_ITEM_MULTIPLE),      lootPattern(LOOT_ITEM) }

local function onLoot(msg)
    if not msg or not ns.state then return end
    local who, link
    for _, p in ipairs(PAT_SELF) do
        if p then link = msg:match(p); if link then break end end
    end
    if not link then
        for _, p in ipairs(PAT_OTHER) do
            if p then who, link = msg:match(p); if link then break end end
        end
        if not link then return end
    end
    -- Qualität bestimmen: ab cfg.lootMinQuality (blau) ist es ein Highlight.
    local _, _, q = GetItemInfo(link)
    if not q or q < (ns.cfg.lootMinQuality or 3) then return end
    local short = who and (who:match("^[^-]+") or who) or nil
    local data = { item = link, name = short, quality = q }
    if ns.BumpTrait then ns:BumpTrait("lootseen") end
    -- Schatzjäger: das Funkeln allein hebt die Laune.
    if ns.HasTrait and ns:HasTrait("TREASUREHUNTER") then
        ns.state.morale = ns.Clamp(ns.state.morale + 2, -100, 100)
    end
    if ns._run then
        -- Im Dungeon: Beute wird Teil der EINEN Lauf-Erzählung.
        local lootList = ns._run.loot
        if #lootList < 3 then lootList[#lootList + 1] = data end
    elseif ns.NarrativeEvent then
        ns:NarrativeEvent(short and "LOOT_OTHER" or "LOOT_MINE", data)
    end
end

----------------------------------------------------------------------
-- ITEM-USE-ERKENNUNG
-- Wir hooken das Benutzen von Bag-Items. Ist das Item in unserer
-- Consumable-DB (oder per Heuristik Essen/Trinken), verbuchen wir den Konsum.
--
-- Limitierung (ehrlich): erfasst Rechtsklick / Bag-Use. Essen über eine
-- Aktionsleisten-Taste (UseAction) wird hier nicht abgegriffen. Für den
-- Alltag deckt das den Großteil ab.
----------------------------------------------------------------------
local function tryConsume(itemID)
    if itemID then ns:ConsumeItem(itemID) end
end

local function hookItemUse()
    -- 1) Beutel-Rechtsklick
    if C_Container and C_Container.UseContainerItem then
        hooksecurefunc(C_Container, "UseContainerItem", function(bag, slot)
            local info = C_Container.GetContainerItemInfo(bag, slot)
            if info and info.itemID then tryConsume(info.itemID) end
        end)
    elseif UseContainerItem then
        hooksecurefunc("UseContainerItem", function(bag, slot)
            tryConsume(GetContainerItemID and GetContainerItemID(bag, slot))
        end)
    end

    -- 2) Aktionsleisten-Taste (sehr häufig fürs Essen!)
    if UseAction and GetActionInfo then
        hooksecurefunc("UseAction", function(slot)
            local atype, id = GetActionInfo(slot)
            if atype == "item" and id then tryConsume(id) end
        end)
    end

    -- 3) Item per Name (Makros: /use Brot)
    if UseItemByName and GetItemInfoInstant then
        hooksecurefunc("UseItemByName", function(name)
            if name then tryConsume((GetItemInfoInstant(name))) end
        end)
    end

    -- 4) Ausgerüsteter Slot (selten Essen, aber vollständig)
    if UseInventoryItem and GetInventoryItemID then
        hooksecurefunc("UseInventoryItem", function(slot)
            tryConsume(GetInventoryItemID("player", slot))
        end)
    end
end
-- Hinweis: ConsumeItem hat einen 2s-Throttle pro Item, daher zählt ein Konsum
-- auch dann nur einmal, wenn mehrere dieser Hooks gleichzeitig feuern.

----------------------------------------------------------------------
-- EVENT-HANDLER
----------------------------------------------------------------------
f:SetScript("OnEvent", function(self, event, arg1, arg2, arg3, arg4)
    if event == "ADDON_LOADED" then
        if arg1 == ADDON then
            ns:InitDB()
        end

    elseif event == "PLAYER_LOGIN" then
        -- Offline-Decay nachholen, dann UI bauen & Ticks starten.
        local offH = (time() - (ns.state.lastUpdate or time())) / 3600
        ns:ApplyOfflineDecay()
        if ns.MaybeDream then ns:MaybeDream(offH) end

        ns:BuildHUD()
        -- LA-Hauptbutton entfernt: Werte erscheinen jetzt nur beim Hovern übers HUD.
        if ns.BuildBestiaryMinimapButton then ns:BuildBestiaryMinimapButton() end
        if ns.BuildDiaryMinimapButton    then ns:BuildDiaryMinimapButton()    end
        ns:ApplyHUDLayout()
        ns:RefreshNeedsUI()

        hookItemUse()
        if ns.SetupTooltip then ns:SetupTooltip() end
        if ns.SetupMood then ns:SetupMood() end
        ns:StartTicks()

        -- Addon-Message-Prefix registrieren (sonst kommt nichts an).
        if C_ChatInfo and C_ChatInfo.RegisterAddonMessagePrefix then
            C_ChatInfo.RegisterAddonMessagePrefix(ns.prefix)
        end
        ns:StartSocial()

        ns.Print(("v%s geladen. |cffaaaaaa/la|r für Einstellungen."):format(ns.version))

        if ns.MaybeShowSetup then ns:MaybeShowSetup() end
        if ns.MaybeShowUpdate then ns:MaybeShowUpdate() end

    elseif event == "PLAYER_LOGOUT" then
        -- Zeitstempel sichern für Offline-Decay beim nächsten Login.
        if ns.state then ns.state.lastUpdate = time() end

    elseif event == "CHAT_MSG_ADDON" then
        -- arg1=prefix, arg2=message, arg3=channel, arg4=sender
        ns:HandleAddonMessage(arg1, arg2, arg3, arg4)

    elseif event == "PLAYER_LEVEL_UP" then
        if ns.state then
            ns.state.morale = ns.Clamp(ns.state.morale + ns.cfg.moralLevelUp, -100, 100)
            ns.Print("Ein neuer Rang erreicht - das hebt die Stimmung. (+Moral)")
            if ns.NarrativeEvent then
                local lvl = tonumber(arg1) or 0
                local kind = (lvl % 10 == 0 and lvl >= 10) and "MILESTONE" or "LEVEL_UP"
                ns:NarrativeEvent(kind, { level = lvl })
            end
        end

    elseif event == "CHAT_MSG_LOOT" then
        onLoot(arg1)

    elseif event == "MERCHANT_SHOW" then
        if ns.BumpTrait then ns:BumpTrait("merchants") end
        -- Feilscher genießen schon den Gang zum Händler.
        if ns.HasTrait and ns:HasTrait("HAGGLER") and ns.Ready("trait_haggle", 600) then
            ns.state.morale = ns.Clamp(ns.state.morale + 1, -100, 100)
        end

    elseif event == "DUEL_FINISHED" then
        if ns.BumpTrait then ns:BumpTrait("duels") end
        if ns.HasTrait and ns:HasTrait("DUELIST") then
            ns.state.morale = ns.Clamp(ns.state.morale + 1, -100, 100)
        end

    elseif event == "ZONE_CHANGED_NEW_AREA" then
        -- Neue Gebiete entdecken hebt die Moral (Konzept) und ist dem
        -- Tagebuch eine Zeile wert - aber nur beim ALLERERSTEN Besuch.
        if ns.state then
            local zone = (GetRealZoneText and GetRealZoneText()) or ""
            if zone ~= "" then
                ns.state.visitedZones = ns.state.visitedZones or {}
                if not ns.state.visitedZones[zone] then
                    -- Die ALLERERSTE registrierte Zone wird nie gefeiert -
                    -- das fängt neue Charaktere UND Bestandscharaktere ab,
                    -- die aus 0.17 ohne Zonenliste kommen.
                    local hadAny = next(ns.state.visitedZones) ~= nil
                    ns.state.visitedZones[zone] = true
                    if hadAny then
                        local disc = ns.cfg.moraleZoneDiscover or 3
                        -- Weltenbummler: jede neue Karte ist ein Fest.
                        if ns.HasTrait and ns:HasTrait("GLOBETROTTER") then disc = disc + 2 end
                        ns.state.morale = ns.Clamp(ns.state.morale + disc, -100, 100)
                        if ns.BumpTrait then ns:BumpTrait("explore") end
                        if ns.NarrativeEvent then ns:NarrativeEvent("TRAVEL_NEW", { zone = zone }) end
                    end
                end
            end
        end
    end
end)
