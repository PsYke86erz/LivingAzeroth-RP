-- LA_Consumables.lua
-- DATENGETRIEBENE Lebensmittel-Engine.
--
-- ESSEN vs. TRINKEN: primär über den ITEM-TOOLTIP ("Mana" = Getränk,
-- "Gesundheit/Leben" = Essen). Das ist zuverlässig, egal wie das Item heisst.
-- Nur falls der Tooltip nichts hergibt, greift eine vorsichtige Namens-Heuristik,
-- die bei Unklarheit IMMER "Essen" annimmt (verhindert "Brot ist flüssig").
-- Stolperfalle behoben: "saftiges Maisbrot" enthält "saft", ist aber Essen -
-- "saftig/saftige/saftiges" wird daher explizit NICHT als Getränk gewertet.
--
-- SUCHT (Flavor, kein Spieleffekt): nur echte "Laster" machen abhängig -
--   MANA    = hervorgezauberte/arkane Magier-Kost (zu viel arkane Energie)
--   ALKOHOL = Bier/Wein/Schnaps
--   KOFFEIN = Kaffee/Tee
--   ZUCKER  = nur echte Süssigkeiten (Kuchen, Bonbon, Schokolade, Honig...)
-- Fleisch, Brot, Fisch, Obst, Wasser, Milch usw. machen NICHT süchtig.

local ADDON, ns = ...

----------------------------------------------------------------------
-- Manuelle Overrides (verifiziert; gewinnen immer)
----------------------------------------------------------------------
ns.consumables = {
    [8766] = { kind="drink", need=85, fill=20, dep="MANA" },  -- Trichterwindentau (Morning Glory Dew)
}

----------------------------------------------------------------------
-- Keyword-Tabellen (DE + EN, Kleinbuchstaben)
----------------------------------------------------------------------
-- Eindeutige Getränke-Wörter (konservativ, um Fehlerkennung zu vermeiden).
local STRONG_DRINK = {
    "wasser","water","milch","milk","bier","beer","wein","wine","sprudel","punsch",
    "nektar","nectar","limonade","limo","brause","schorle","eierpunsch","grog","met ",
    "mead","whiskey","whisky","wodka","vodka","gebräu","trunk","kakao","cocoa","dew",
}
local ALCOHOL = {
    "bier","beer","ale","wein","wine","met","mead","rum","grog","cider","apfelwein",
    "schnaps","bourbon","whiskey","whisky","stout","lager","pils","brau","sturm",
    "champagner","champagne","wodka","vodka","likör","liquor","port","gebräu","rotgut",
}
local CAFFEINE = { "kaffee","coffee","espresso","tee","tea","mokka","mocha","koffein","caffeine" }
local ARCANE   = { "hervorgezaubert","conjured","arkan","arcane","magier" }
-- ZUCKER nur bei ECHTEN Süssigkeiten - bewusst eng (kein Obst, kein Saft).
local SWEET = {
    "kuchen","cake","bonbon","candy","schokolade","chocolate","honig","honey","sirup",
    "syrup","zucker","sugar","torte","eiscreme","ice cream","keks","cookie","marmelade",
    "jam","donut","lebkuchen","gingerbread","zuckerguss","praline","nougat","karamell","caramel",
}
-- Sicherheitsnetz, falls Item generisch eingestuft ist.
local FOOD_WORDS = {
    "brot","brötchen","semmel","fleisch","braten","fisch","forelle","lachs","barsch","muräne",
    "hummer","krebs","muschel","käse","ei ","eier","wurst","schinken","speck","suppe","eintopf",
    "mahl","mahlzeit","ration","festmahl","festtag","kloß","klöße","klösse","füllung","stuffing",
    "auflauf","pudding","brei","frucht","apfel","banane","nuss","pilz","getreide","korn","gebäck",
    "happen","bissen","filet","steak","keule","kebab","jerky","bread","meat","roast","fish",
    "trout","salmon","lobster","crab","clam","cheese","egg","sausage","ham","bacon","soup","stew",
    "meal","feast","fruit","apple","banana","nut","mushroom","grain","snack","drumstick",
}

local function matchAny(name, list)
    if not name then return false end
    for _, w in ipairs(list) do if name:find(w, 1, true) then return true end end
    return false
end

-- Vorsichtige Namens-Heuristik fürs Getränk (nur wenn Tooltip nichts sagt).
local function looksDrink(n)
    if matchAny(n, STRONG_DRINK) then return true end
    -- "saft" nur als echtes Getränk - NICHT in "saftig/saftige/saftiges"
    if n:find("saft", 1, true) and not n:find("saftig", 1, true) then return true end
    return false
end

----------------------------------------------------------------------
-- TOOLTIP-SCAN: "food" / "drink" / nil
----------------------------------------------------------------------
local scanner
local function getScanner()
    if not scanner then
        scanner = CreateFrame("GameTooltip", "LivingAzerothScanTip", nil, "GameTooltipTemplate")
        scanner:SetOwner(UIParent, "ANCHOR_NONE")
    end
    return scanner
end

local function scanKind(itemID)
    local ok, kind = pcall(function()
        local tip = getScanner()
        tip:ClearLines()
        if tip.SetItemByID then tip:SetItemByID(itemID) else tip:SetHyperlink("item:" .. itemID) end
        local n = tip:NumLines()
        if type(n) ~= "number" then return nil end
        for i = 1, n do
            local fs = _G["LivingAzerothScanTipTextLeft" .. i]
            local text = fs and fs:GetText()
            if text then
                local t = text:lower()
                if t:find("mana", 1, true) then return "drink" end
                if t:find("gesundheit", 1, true) or t:find("health", 1, true)
                   or t:find("leben", 1, true) then return "food" end
            end
        end
        return nil
    end)
    if ok then return kind end
    return nil
end

----------------------------------------------------------------------
-- WERT-ABLEITUNG
----------------------------------------------------------------------
local function deriveNeed(reqLevel, iLevel)
    local base = reqLevel
    if (not base or base < 1) and iLevel then base = iLevel - 2 end
    base = base or 1
    if base < 1 then base = 1 end
    return ns.Round(math.min(15 + base * 1.3, 95))
end

ns._consumableCache = {}

function ns:GetConsumable(itemID)
    if self.consumables[itemID] then return self.consumables[itemID] end
    if self._consumableCache[itemID] then return self._consumableCache[itemID] end

    local name, _, quality, iLevel, reqLevel, _, _, _, _, _, _, classID, subclassID = GetItemInfo(itemID)
    if not name then return nil end
    local lname = name:lower()

    -- 1) Essen/Trinken bestimmen (Tooltip first, dann vorsichtige Heuristik)
    local scanned = scanKind(itemID)
    local kind
    if scanned then
        kind = scanned
    elseif matchAny(lname, ALCOHOL) or matchAny(lname, CAFFEINE) or looksDrink(lname) then
        kind = "drink"
    else
        kind = "food"   -- Default bei Unklarheit: Essen
    end

    -- 2) Akzeptanz
    local accept = false
    if scanned then
        accept = true
    elseif classID == 0 and subclassID == 5 then
        accept = true
    elseif classID == 0 and (subclassID == 0 or subclassID == 8)
           and (kind == "drink" or matchAny(lname, FOOD_WORDS)) then
        accept = true
    end
    if not accept then return nil end

    local need = deriveNeed(reqLevel, iLevel)
    local result = {
        kind = kind,
        need = need,
        fill = ns.Round(need * (kind == "drink" and 0.4 or 0.5)),
    }

    -- 3) Sucht-Typ + Sondereffekte (nur echte Laster)
    if matchAny(lname, ARCANE) then
        result.dep = "MANA"
    elseif matchAny(lname, ALCOHOL) then
        result.dep = "ALKOHOL"; result.moraleBonus = 5; result.buffKey = "beschwipst"
    elseif matchAny(lname, CAFFEINE) then
        result.dep = "KOFFEIN"; result.fatigueBonus = 18; result.buffKey = "hellwach"
    elseif matchAny(lname, SWEET) then
        result.dep = "ZUCKER"
    else
        result.cleanse = true   -- normale Kost: macht nicht süchtig, lindert sogar
    end

    -- Hochwertiges Essen = RP-Buff (macht aber NICHT süchtig)
    if kind == "food" and quality and quality >= 3 then
        result.buff = true
        result.buffKey = result.buffKey or "gestaerkt"
    end

    self._consumableCache[itemID] = result
    return result
end
