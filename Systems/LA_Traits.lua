-- LA_Traits.lua  (NEU in v0.19)
-- Dynamische Charakterentwicklung: Der Charakter wird, was er TUT.
-- Keine Menüs, keine Skillpunkte - Taten werden gezählt, und ab Schwellen
-- wächst dem Charakter still eine Eigenschaft zu, die andere Systeme
-- spürbar moduliert und im Tagebuch ihren Auftritt bekommt.
--
-- Zähler (von den jeweiligen Systemen gemeldet):
--   explore  - neue Gebiete entdeckt          -> WANDERER
--   help     - andere in Not geheilt          -> HELPER (Beschützer)
--   survive  - Beinahe-Tode überstanden       -> SURVIVOR
--   social   - Geselligkeit (Emotes, Lob)     -> SOCIALITE (Herzmensch)
--   feast    - Festmähler genossen            -> GOURMET
--   booze    - Alkohol konsumiert             -> DRINKER (zweischneidig)
--
-- Effekte (in den Systemen verankert):
--   WANDERER  - Dauerreisen stressen 30% weniger
--   SURVIVOR  - Beinahe-Tode schlagen schwächer auf den Stress
--   HELPER    - leiser Moralgewinn, solange man in Gruppe hilft
--   SOCIALITE - Geselligkeits-Boni wirken stärker (über Grundhaltung)
--   GOURMET   - Festmähler heben die Moral zusätzlich
--   DRINKER   - Alkohol nimmt mehr Stress, macht aber schneller abhängig

local ADDON, ns = ...

local DEFS = {
    { key = "explore",   threshold = 8,   trait = "WANDERER"   },
    { key = "help",      threshold = 12,  trait = "HELPER"     },
    { key = "survive",   threshold = 4,   trait = "SURVIVOR"   },
    { key = "social",    threshold = 20,  trait = "SOCIALITE"  },
    { key = "feast",     threshold = 8,   trait = "GOURMET"    },
    { key = "booze",     threshold = 15,  trait = "DRINKER"    },
    -- v0.20: das Netz wächst - der Charakter wird, was er tut.
    { key = "fights",    threshold = 150, trait = "FIGHTER"    },
    { key = "night",     threshold = 180, trait = "NIGHTOWL"   },  -- Minuten nachts draußen
    { key = "tavern",    threshold = 240, trait = "REGULAR"    },  -- Minuten in Gasthäusern
    { key = "solo",      threshold = 600, trait = "HERMIT"     },  -- Minuten allein
    { key = "travelmin", threshold = 360, trait = "RESTLESS"   },  -- Minuten auf Dauerreise
    { key = "runs",      threshold = 10,  trait = "DEEPDELVER" },
    { key = "given",     threshold = 10,  trait = "GENEROUS"   },
    { key = "sweets",    threshold = 20,  trait = "SWEETTOOTH" },
    { key = "cured",     threshold = 3,   trait = "TOUGH"      },
    -- v0.21: das Netz verdoppelt sich.
    { key = "swimmin",   threshold = 120, trait = "SWIMMER"        },  -- Minuten im Wasser
    { key = "earlymin",  threshold = 180, trait = "EARLYBIRD"      },  -- Minuten 5-9 Uhr aktiv
    { key = "fishing",   threshold = 50,  trait = "ANGLER"         },  -- Würfe
    { key = "cooking",   threshold = 40,  trait = "COOK"           },  -- Kochvorgänge
    { key = "campfires", threshold = 25,  trait = "CAMPER"         },  -- Feuer entzündet
    { key = "deaths",    threshold = 5,   trait = "MARKED"         },  -- Tode überstanden
    { key = "merchants", threshold = 60,  trait = "HAGGLER"        },  -- Händlerbesuche
    { key = "duels",     threshold = 10,  trait = "DUELIST"        },  -- Duelle
    { key = "leadmin",   threshold = 240, trait = "LEADER"         },  -- Minuten als Anführer
    { key = "explore",   threshold = 25,  trait = "GLOBETROTTER"   },  -- zweite Stufe d. Wanderns
    { key = "ridemin",   threshold = 300, trait = "RIDER"          },  -- Minuten im Sattel
    { key = "lootseen",  threshold = 15,  trait = "TREASUREHUNTER" },  -- Highlights erlebt
    { key = "prayers",   threshold = 30,  trait = "DEVOUT"         },  -- /beten
    { key = "dances",    threshold = 30,  trait = "DANCER"         },  -- /tanzen
    { key = "extrememin",threshold = 240, trait = "WEATHERED"      },  -- Minuten in Extremklima
}

-- Persönlichkeits-Grundhaltung: womit die Moral-Homöostase startet.
local BASE_BY_PERSONALITY = {
    SOCIAL = 8, ADVENTUROUS = 5, CALM = 5, SOLO = 0,
}

local function traitDB()
    local db = LivingAzerothCharDB
    if not db then return nil end
    db.traits = db.traits or { counters = {}, owned = {} }
    return db.traits
end

function ns:BumpTrait(key, n)
    local t = traitDB(); if not t then return end
    t.counters[key] = (t.counters[key] or 0) + (n or 1)
end

function ns:HasTrait(trait)
    local t = traitDB()
    return t and t.owned[trait] == true
end

function ns:GetTraits()
    return traitDB()
end

local function grant(t, trait)
    t.owned[trait] = true
    local label = ns.L["TRAIT_" .. trait] or trait
    ns.Print((ns.L.TRAIT_GAINED or "Du hast dich verändert: %s"):format(label))
    if ns.LogEvent then ns:LogEvent((ns.L.TRAIT_GAINED or "%s"):format(label)) end
    if ns.NarrativeEvent then ns:NarrativeEvent("TRAIT", { trait = label }) end
end

local seeded = false

local function TraitsLongTick()
    local s = ns.state
    local t = traitDB(); if not t then return end

    -- Grundhaltung einmalig aus der gewählten Persönlichkeit säen.
    if not seeded then
        seeded = true
        if not s.moraleBaseSeeded then
            s.moraleBaseSeeded = true
            s.moraleBase = BASE_BY_PERSONALITY[s.personality] or s.moraleBase or 0
        end
    end

    -- Schwellen prüfen (billig: 6 Vergleiche pro Minute).
    for _, def in ipairs(DEFS) do
        if not t.owned[def.trait] and (t.counters[def.key] or 0) >= def.threshold then
            grant(t, def.trait)
        end
    end

    -- HELPER: stiller Moralgewinn, solange man mit anderen unterwegs ist.
    if t.owned.HELPER and IsInGroup and IsInGroup() then
        s.morale = ns.Clamp(s.morale + 0.2, -100, 100)
    end

    -- Zeit-Zähler (1 Long-Tick = 1 Minute) + leise Wirkungen der Pfade.
    if IsSwimming and IsSwimming() then
        ns:BumpTrait("swimmin")
        if t.owned.SWIMMER then s.morale = ns.Clamp(s.morale + 0.05, -100, 100) end
    end
    local hh = GetGameTime and GetGameTime() or 12
    if hh >= 5 and hh < 9 then
        ns:BumpTrait("earlymin")
        if t.owned.EARLYBIRD then s.morale = ns.Clamp(s.morale + 0.1, -100, 100) end
    end
    if IsInGroup and IsInGroup() and UnitIsGroupLeader and UnitIsGroupLeader("player") then
        ns:BumpTrait("leadmin")
        if t.owned.LEADER and ns.GetGroupState then
            local g = ns:GetGroupState()
            g.cohesion = ns.Clamp((g.cohesion or 50) + 0.1, 0, 100)
        end
    end
    if IsMounted and IsMounted() then ns:BumpTrait("ridemin") end
    if math.abs(s.temp or 0) >= 4 then ns:BumpTrait("extrememin") end
end

ns:OnLongTick(TraitsLongTick)


----------------------------------------------------------------------
-- WESEN-FENSTER (/la wesen): macht sichtbar, was der Charakter IST -
-- Auftreten (nach außen), Veranlagung (Setup) und die still erworbenen
-- Charakterzüge samt ihrer Wirkung. Unentdeckte Pfade bleiben geheim.
----------------------------------------------------------------------
local wFrame

local function buildTraitsWindow()
    if wFrame then return wFrame end
    local L = ns.L
    wFrame = CreateFrame("Frame", "LivingAzeroth_Traits", UIParent)
    wFrame:SetSize(420, 460)
    wFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 60)
    wFrame:SetFrameStrata("DIALOG")
    wFrame:SetMovable(true); wFrame:EnableMouse(true); wFrame:RegisterForDrag("LeftButton")
    wFrame:SetScript("OnDragStart", function(self) self:StartMoving() end)
    wFrame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    wFrame:SetClampedToScreen(true)
    wFrame:Hide()

    local bg = wFrame:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.05,0.05,0.07,0.96)
    for _, sdef in ipairs({ {"TOPLEFT","TOPRIGHT",1},{"BOTTOMLEFT","BOTTOMRIGHT",1},{"TOPLEFT","BOTTOMLEFT",0},{"TOPRIGHT","BOTTOMRIGHT",0} }) do
        local e = wFrame:CreateTexture(nil,"BORDER"); e:SetColorTexture(0.5,0.42,0.25,0.9)
        e:SetPoint(sdef[1]); e:SetPoint(sdef[2]); if sdef[3]==1 then e:SetHeight(1) else e:SetWidth(1) end
    end

    local title = wFrame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    title:SetPoint("TOP",0,-16); title:SetText(L.TRAITS_TITLE)

    wFrame.body = wFrame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
    wFrame.body:SetPoint("TOPLEFT", 24, -48)
    wFrame.body:SetPoint("BOTTOMRIGHT", -24, 48)
    wFrame.body:SetJustifyH("LEFT"); wFrame.body:SetJustifyV("TOP")
    wFrame.body:SetSpacing(3)

    local ok = CreateFrame("Button", nil, wFrame, "UIPanelButtonTemplate")
    ok:SetSize(110,24); ok:SetPoint("BOTTOM",0,14); ok:SetText(L.UPD_CLOSE)
    ok:SetScript("OnClick", function() wFrame:Hide() end)
    table.insert(UISpecialFrames, "LivingAzeroth_Traits")
    return wFrame
end

function ns:ToggleTraitsWindow()
    buildTraitsWindow()
    if wFrame:IsShown() then wFrame:Hide(); return end
    local L = ns.L
    local s = ns.state
    local t = traitDB() or { counters = {}, owned = {} }
    local lines = {}

    local pres = s.presence or "-"
    lines[#lines+1] = "|cffd2b86c" .. L.TRAITS_PRESENCE .. "|r " .. pres
    local persName = L["PERS_" .. (s.personality or "")] or L.PERS_NONE
    lines[#lines+1] = "|cffd2b86c" .. L.TRAITS_PERSONALITY .. "|r " .. persName
    lines[#lines+1] = " "

    local owned, total = 0, 0
    lines[#lines+1] = "|cffd2b86c" .. L.TRAITS_OWNED .. "|r"
    for _, def in ipairs(DEFS) do
        total = total + 1
        if t.owned[def.trait] then
            owned = owned + 1
            local label = L["TRAIT_" .. def.trait] or def.trait
            local fx = L["TRAITFX_" .. def.trait] or ""
            lines[#lines+1] = "|cffffd200" .. label .. "|r|cff9a9a9a - " .. fx .. "|r"
        end
    end
    if owned == 0 then lines[#lines+1] = L.TRAITS_NONE end
    lines[#lines+1] = " "
    lines[#lines+1] = "|cff7a7a7a" .. L.TRAITS_HIDDEN:format(total - owned) .. "|r"

    wFrame.body:SetText(table.concat(lines, "\n"))
    wFrame:Show()
end
