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

-- SPEISENGRÖSSE (Konzept: "ein voller Teller hält mehr und länger als
-- ein Stück Banane oder Brot"). Snacks sättigen weniger und kürzer,
-- deftige Mahlzeiten stärker und länger (mehr Magenfüllung = hält an).
local SNACK_WORDS = {
    "banane","banana","apfel","apple","beere","berry","nuss","nut","keks","cookie",
    "bonbon","candy","stück","slice","pilz","mushroom","ei ","egg","käse","cheese",
    "brot","bread","brötchen","semmel","happen","bissen","snack","trockenobst",
}
local HEARTY_WORDS = {
    "braten","roast","eintopf","stew","festmahl","feast","festtag","mahl","meal",
    "ration","steak","keule","drumstick","auflauf","casserole","suppe","soup",
    "kloß","klöße","klösse","dumpling","füllung","stuffing","teller","platte","platter",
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

    -- OFFIZIELLE ITEM-DB (v0.19): 4000+ Verbrauchsgüter aus Era+TBC mit
    -- verlässlicher Klassifizierung (Blizzard Game-Data-API). Schlägt die DB
    -- an, gewinnt sie gegen Tooltip-Scan und Namens-Heuristik.
    local dbi = ns.ItemDBInfo and ns:ItemDBInfo(itemID)
    if dbi then
        classID = 0
        -- Die API klassifiziert viele Era-Items als Subclass 0 - der Client
        -- weiß es dort besser (z.B. Tränke). Nur eindeutige Werte übernehmen.
        if dbi.sub and dbi.sub > 0 then subclassID = dbi.sub end
        reqLevel = (reqLevel and reqLevel > 0) and reqLevel or dbi.reqLevel
        quality = quality or dbi.quality
    end

    -- 1) Essen/Trinken bestimmen (Tooltip first, dann vorsichtige Heuristik)
    local scanned = scanKind(itemID)
    local kind
    if dbi and dbi.sub == 5 then
        kind = dbi.drink and "drink" or "food"
    elseif scanned then
        kind = scanned
    elseif (dbi and (dbi.alcohol or dbi.caffeine or dbi.drink))
           or matchAny(lname, ALCOHOL) or matchAny(lname, CAFFEINE) or looksDrink(lname) then
        kind = "drink"
    else
        kind = "food"   -- Default bei Unklarheit: Essen
    end

    -- 2) Akzeptanz
    local accept = false
    if dbi and (dbi.sub == 5
        or ((dbi.sub == 0 or dbi.sub == 8)
            and (dbi.drink or dbi.snack or dbi.hearty or dbi.feast or dbi.sweet))) then
        accept = true   -- DB sagt: das ist Speis & Trank (inkl. Event-/Questkost)
    elseif scanned then
        accept = true
    elseif classID == 0 and subclassID == 5 then
        accept = true
    elseif classID == 0 and (subclassID == 0 or subclassID == 8)
           and (kind == "drink" or matchAny(lname, FOOD_WORDS)) then
        accept = true
    end
    if not accept then
        -- Tränke / Elixiere / Fläschchen (Alchemie): eigener RP-Pfad, KEINE Sättigung.
        if classID == 0 and (subclassID == 1 or subclassID == 2 or subclassID == 3) then
            local p = { kind = "potion", stomach = (subclassID == 3) and 3 or 4 }
            -- Heilung / Erleichterung
            if lname:find("heiltrank",1,true) or lname:find("healing",1,true) or lname:find("heilung",1,true)
               or lname:find("verband",1,true) or lname:find("rejuv",1,true) or lname:find("wiederherstellung",1,true) then
                p.moraleBonus = (p.moraleBonus or 0) + 3
            end
            -- Geistige Klarheit / Wachheit
            if lname:find("manatrank",1,true) or lname:find("mana potion",1,true) or lname:find("klarheit",1,true)
               or lname:find("intellekt",1,true) or lname:find("intellect",1,true) or lname:find("wachsamkeit",1,true) then
                p.fatigueBonus = (p.fatigueBonus or 0) + 6
            end
            -- Wärme / Kälteresistenz
            if lname:find("feuerschutz",1,true) or lname:find("fire protection",1,true)
               or lname:find("frostschutz",1,true) or lname:find("frost protection",1,true)
               or lname:find("widerstand",1,true) or lname:find("protection",1,true) or lname:find("resistance",1,true) then
                p.warmth = true
            end
            -- Mut / Stärke / Heldentum -> Stimmung
            if lname:find("stärke",1,true) or lname:find("strength",1,true) or lname:find("riesen",1,true)
               or lname:find("kraft",1,true) or lname:find("mut",1,true) or lname:find("courage",1,true)
               or lname:find("helden",1,true) or lname:find("heroism",1,true) or lname:find("macht",1,true)
               or lname:find("power",1,true) or lname:find("tollkühn",1,true) or lname:find("rage",1,true) then
                p.moraleBonus = (p.moraleBonus or 0) + 2
            end
            -- Ruhe / Beruhigung -> Stress runter
            if lname:find("beruhigung",1,true) or lname:find("calming",1,true) or lname:find("ruhe",1,true)
               or lname:find("gelassenheit",1,true) or lname:find("freier wille",1,true) or lname:find("free action",1,true) then
                p.stressRelief = (p.stressRelief or 0) + 12
            end
            -- Kuren
            if lname:find("hustenelixier",1,true) or lname:find("cough",1,true) then p.curesCold = true end
            if lname:find("fiebersenker",1,true) or lname:find("fever",1,true) then p.curesFever = true end
            if lname:find("verdauung",1,true) or lname:find("digest",1,true) or lname:find("magen",1,true)
               or lname:find("antidot",1,true) or lname:find("gegengift",1,true) or lname:find("reinigung",1,true)
               or lname:find("cleansing",1,true) then p.curesGut = true end
            -- Elixiere/Fläschchen: leichte Euphorie + alchemistische Gewöhnung
            if subclassID == 2 or subclassID == 3
               or lname:find("elixier",1,true) or lname:find("elixir",1,true)
               or lname:find("fläschchen",1,true) or lname:find("flask",1,true) then
                p.moraleBonus = (p.moraleBonus or 0) + 2
                p.dep = "ALCHEMY"
            end
            -- DEFAULT: jeder sonst wirkungslose Trank wirkt wenigstens leicht belebend.
            if not (p.moraleBonus or p.fatigueBonus or p.warmth or p.stressRelief
                    or p.curesCold or p.curesFever or p.curesGut) then
                p.moraleBonus = 1
            end
            self._consumableCache[itemID] = p
            return p
        end
        return nil
    end

    local need = deriveNeed(reqLevel, iLevel)
    local fill = need * (kind == "drink" and 0.4 or 0.5)

    -- Speisengröße: Snack < normale Mahlzeit < voller Teller (DB-Flags zuerst).
    local isHearty = (dbi and (dbi.hearty or dbi.feast)) or matchAny(lname, HEARTY_WORDS)
    local isSnack  = (dbi and dbi.snack) or matchAny(lname, SNACK_WORDS)
    local isSweet  = (dbi and dbi.sweet) or matchAny(lname, SWEET)
    if kind == "food" then
        if isHearty then
            need = need * 1.25          -- macht satter ...
            fill = fill * 1.6           -- ... und hält deutlich länger an
        elseif isSnack then
            need = need * 0.65          -- ein Happen ...
            fill = fill * 0.5           -- ... der schnell wieder verdaut ist
        end
        -- Süßes schmeckt, sättigt aber schlecht (und setzt an, s. LA_Weight).
        if isSweet then need = need * 0.85 end
    end

    local result = {
        kind = kind,
        need = ns.Round(math.min(need, 95)),
        fill = ns.Round(math.min(fill, 95)),
    }

    -- 3) Sucht-Typ + Sondereffekte (nur echte Laster)
    if matchAny(lname, ARCANE) then
        result.dep = "MANA"
    elseif (dbi and dbi.alcohol) or matchAny(lname, ALCOHOL) then
        result.dep = "ALKOHOL"; result.moraleBonus = 5; result.buffKey = "beschwipst"
    elseif (dbi and dbi.caffeine) or matchAny(lname, CAFFEINE) then
        result.dep = "KOFFEIN"; result.fatigueBonus = 18; result.buffKey = "hellwach"
    elseif isSweet then
        result.dep = "ZUCKER"
    else
        result.cleanse = true   -- normale Kost: macht nicht süchtig, lindert sogar
    end

    -- Hochwertiges Essen = RP-Buff (macht aber NICHT süchtig)
    if kind == "food" and quality and quality >= 3 then
        result.buff = true
        result.buffKey = result.buffKey or "gestaerkt"
    end

    -- RP-Speise-Effekte (Kochkunst): Pflege gegen Krankheiten / Stress / Moral.
    if lname:find("suppe", 1, true) or lname:find("soup", 1, true) then
        result.curesCold = true; result.hot = true
    end
    if lname:find("kräuter", 1, true) or lname:find("herbal", 1, true) then
        result.curesGut = true; result.stressRelief = 8
    end
    if lname:find("tee", 1, true) or lname:find("tea", 1, true)
       or lname:find("kaffee", 1, true) or lname:find("coffee", 1, true) then
        result.hot = true
    end
    if lname:find("riegel", 1, true) or lname:find("energy", 1, true)
       or lname:find("jerky", 1, true) or lname:find("trockenfleisch", 1, true) then
        result.fill = (result.fill or 0) + 10   -- hält länger satt
    end
    if (dbi and dbi.feast) or lname:find("festmahl", 1, true) or lname:find("feast", 1, true) or lname:find("festtag", 1, true) then
        result.moraleBonus = (result.moraleBonus or 0) + 6
        result.feast = true   -- ein Festmahl ist dem Tagebuch eine Zeile wert
    end

    self._consumableCache[itemID] = result
    return result
end
