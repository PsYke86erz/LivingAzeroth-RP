-- LA_Tooltip.lua
-- Zwei Tooltip-Integrationen:
--   1) Item-Tooltips: zeigt bei Essen/Trinken, wie viel es füllt + ob es abhängig macht.
--   2) Einheiten-Tooltips: fährst du über einen anderen Addon-Nutzer, siehst du
--      dessen Verfassung, Status (hungrig/friert/...) und Presence-Type.
--      DAS macht das soziale Netzwerk endlich sichtbar - Daten, die wir ohnehin
--      schon per Heartbeat sammeln, werden hier nutzbar.
--
-- WoW hat die Tooltip-API umgestellt (TooltipDataProcessor). Wir greifen den
-- modernen Weg ab, fallen sonst auf HookScript zurück.

local ADDON, ns = ...

local DEP_TEXT = {
    MANA    = ns.L.DEP_TIP_MANA,
    ALKOHOL = ns.L.DEP_TIP_ALKOHOL,
    KOFFEIN = ns.L.DEP_TIP_KOFFEIN,
    ZUCKER  = ns.L.DEP_TIP_ZUCKER,
}

----------------------------------------------------------------------
-- ITEM-INFO
----------------------------------------------------------------------
local function addItemInfo(tooltip, itemID)
    if not ns.cfg or not ns.cfg.tooltipInfo or not itemID then return end

    -- Ausrüstung: Wärmeisolierung anzeigen (analog zur Nahrung).
    if ns.GetItemWarmth then
        local points, level = ns:GetItemWarmth(itemID)
        if points then
            tooltip:AddLine(" ")
            tooltip:AddLine(("|cff66ccffLiving Azeroth|r  %s: %s")
                :format(ns.L.TIP_COLDPROT, level), 0.6, 0.8, 1.0)
            return
        end
    end

    local data = ns:GetConsumable(itemID)
    if not data then return end

    tooltip:AddLine(" ")
    if data.kind == "drink" then
        tooltip:AddLine(("|cff66ccffLiving Azeroth|r  +%d Durst, +%d Magen (flüssig)")
            :format(data.need, data.fill), 0.6, 0.8, 1.0)
    else
        tooltip:AddLine(("|cff66ccffLiving Azeroth|r  +%d Sättigung, +%d Magen")
            :format(data.need, data.fill), 0.6, 0.8, 1.0)
    end
    if data.moraleBonus then tooltip:AddLine("  Hebt die Stimmung (Beschwipst)", 0.7, 0.9, 0.5) end
    if data.fatigueBonus then tooltip:AddLine("  Macht wach (Hellwach)", 0.7, 0.9, 0.5) end
    if data.dep and DEP_TEXT[data.dep] then
        tooltip:AddLine("  " .. DEP_TEXT[data.dep], 0.9, 0.5, 0.5)
    elseif data.cleanse then
        tooltip:AddLine("  Ehrliche Kost - lindert Abhängigkeiten", 0.5, 0.9, 0.5)
    end
end

----------------------------------------------------------------------
-- EINHEITEN-INFO (sozialer Spiegel)
----------------------------------------------------------------------
local function addUnitInfo(tooltip, unit)
    if not ns.cfg or not ns.cfg.socialEnabled then return end
    if not unit or not UnitIsPlayer(unit) then return end
    local data = ns.GetNearbyByName and ns:GetNearbyByName(UnitName(unit))
    if not data then return end

    tooltip:AddLine(" ")
    tooltip:AddLine("|cff66ccffLiving Azeroth|r", 0.4, 0.8, 1.0)
    tooltip:AddDoubleLine(ns.L.CHR_VERFASSUNG..":", data.condition or "?", 0.8,0.8,0.8, 1,1,1)
    if data.stature then
        tooltip:AddDoubleLine(ns.L.LBL_STATURE..":", data.stature, 0.8,0.8,0.8, 0.8,0.9,0.8)
    end
    if data.personality then
        tooltip:AddDoubleLine(ns.L.CHR_WESEN..":", data.personality, 0.8,0.8,0.8, 0.8,0.8,0.8)
    end
    local flagTxt = ns.FlagsToText and ns:FlagsToText(data.flags)
    if flagTxt then
        tooltip:AddLine("  " .. flagTxt, 0.95, 0.6, 0.45)
    end
    if data.diseases then
        tooltip:AddLine("  " .. data.diseases, 0.9, 0.5, 0.5)
    end
end

----------------------------------------------------------------------
-- EIGENE INFO (Hover über das Charakter-Portrait / PlayerFrame)
----------------------------------------------------------------------
local function addSelfInfo(tooltip)
    if not ns.cfg or not ns.state then return end
    tooltip:AddLine("|cff66ccffLiving Azeroth|r", 0.4, 0.8, 1.0)
    if ns.GetCondition then
        local _, cond = ns:GetCondition()
        tooltip:AddDoubleLine(ns.L.CHR_VERFASSUNG..":", cond, 0.8,0.8,0.8, 1,1,1)
    end
    if ns.GetStature then
        local st = ns:GetStature()
        tooltip:AddDoubleLine(ns.L.LBL_STATURE..":", st, 0.8,0.8,0.8, 0.8,0.9,0.8)
    end
    if ns.GetClimateStage then
        local stg, scol = ns:GetClimateStage()
        tooltip:AddDoubleLine(ns.L.LBL_TEMP..":", stg, 0.8,0.8,0.8, (scol and scol[1] or 1),(scol and scol[2] or 1),(scol and scol[3] or 1))
    end
    if ns.GetDiseaseNames then
        local dn = ns:GetDiseaseNames()
        if #dn > 0 then
            tooltip:AddDoubleLine(ns.L.CHR_DISEASES..":", table.concat(dn, ", "), 0.8,0.8,0.8, 0.9,0.5,0.5)
        end
    end
end

local function setupSelfTooltip()
    if not PlayerFrame or ns._selfHooked then return end
    ns._selfHooked = true
    PlayerFrame:HookScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        addSelfInfo(GameTooltip)
        GameTooltip:Show()
    end)
    PlayerFrame:HookScript("OnLeave", function() GameTooltip:Hide() end)
end

----------------------------------------------------------------------
-- SETUP
----------------------------------------------------------------------
local function setup()
    local modern = TooltipDataProcessor and TooltipDataProcessor.AddTooltipPostCall
                   and Enum and Enum.TooltipDataType

    if modern then
        TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Item, function(tt, data)
            if tt == GameTooltip and data and data.id then addItemInfo(tt, data.id) end
        end)
        if Enum.TooltipDataType.Unit then
            TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, function(tt)
                if tt == GameTooltip then
                    local _, unit = tt:GetUnit()
                    addUnitInfo(tt, unit)
                end
            end)
        end
    else
        GameTooltip:HookScript("OnTooltipSetItem", function(self)
            local _, link = self:GetItem()
            if not link then return end
            local itemID = tonumber(link:match("item:(%d+)"))
            if itemID then addItemInfo(self, itemID) end
        end)
    end

    -- Unit-Tooltip im Legacy-Pfad immer zusätzlich haken (zuverlässig in Classic Era).
    GameTooltip:HookScript("OnTooltipSetUnit", function(self)
        local _, unit = self:GetUnit()
        addUnitInfo(self, unit)
    end)

    setupSelfTooltip()
end

ns.SetupTooltip = setup
