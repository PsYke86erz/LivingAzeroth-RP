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
        ns:ApplyOfflineDecay()

        ns:BuildHUD()
        ns:BuildMinimapButton()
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

    elseif event == "PLAYER_LOGOUT" then
        -- Zeitstempel sichern für Offline-Decay beim nächsten Login.
        if ns.state then ns.state.lastUpdate = time() end

    elseif event == "CHAT_MSG_ADDON" then
        -- arg1=prefix, arg2=message, arg3=channel, arg4=sender
        ns:HandleAddonMessage(arg1, arg2, arg3, arg4)

    elseif event == "PLAYER_LEVEL_UP" then
        if ns.state then
            ns.state.morale = ns.Clamp(ns.state.morale + ns.cfg.moralLevelUp, 0, 100)
            ns.Print("Ein neuer Rang erreicht - das hebt die Stimmung. (+Moral)")
        end
    end
end)
