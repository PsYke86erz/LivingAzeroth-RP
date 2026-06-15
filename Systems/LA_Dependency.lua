-- LA_Dependency.lua
-- Sucht-Layer (MANA / ALKOHOL / KOFFEIN / ZUCKER) - reines RP, kein Spieleffekt.
--
-- WICHTIG: Sucht kommt NICHT beim ersten Konsum. Modell in zwei Stufen:
--   1) Gewöhnung (exposure): jeder Konsum eines Lasters erhöht einen versteckten
--      Zähler. Solange er unter der Schwelle liegt, passiert GAR NICHTS.
--   2) Sucht (level): erst oberhalb der Schwelle kann die Sucht - und auch dann
--      nur mit kleiner Zufallschance pro Konsum - langsam wachsen.
-- Pausiert man, baut sich die Gewöhnung wieder ab. So entsteht Sucht erst nach
-- langer, regelmässiger Nutzung und fühlt sich schleichend/zufällig an.

local ADDON, ns = ...

local TYPES = { "MANA", "ALKOHOL", "KOFFEIN", "ZUCKER", "ALCHEMY" }

local LABELS = {
    MANA    = ns.L.DEP_MANA,
    ALKOHOL = ns.L.DEP_ALKOHOL,
    KOFFEIN = ns.L.DEP_KOFFEIN,
    ZUCKER  = ns.L.DEP_ZUCKER,
    ALCHEMY = ns.L.DEP_ALCHEMY,
}

-- erste spürbare Sucht-Meldung pro Typ (nur einmal)
local ANNOUNCE = {
    MANA    = ns.L.DEPA_MANA,
    ALKOHOL = ns.L.DEPA_ALKOHOL,
    KOFFEIN = ns.L.DEPA_KOFFEIN,
    ZUCKER  = ns.L.DEPA_ZUCKER,
    ALCHEMY = ns.L.DEPA_ALCHEMY,
}

local function ensure()
    local d = ns.state.dependencies
    local e = ns.state.depExposure
    for _, t in ipairs(TYPES) do
        d[t] = d[t] or 0
        e[t] = e[t] or 0
    end
    return d, e
end

-- Aus ns:ConsumeItem aufgerufen.
function ns:OnConsumeDependency(data)
    local d, e = ensure()
    local c = ns.cfg

    if data.dep and LABELS[data.dep] then
        local t = data.dep
        e[t] = e[t] + 1                      -- Gewöhnung steigt
        if t == "ALKOHOL" and ns.BumpTrait then ns:BumpTrait("booze") end
        if t == "ZUCKER"  and ns.BumpTrait then ns:BumpTrait("sweets") end
        -- Komfortverhalten (Konzept): bei niedriger Moral greift man eher
        -- zu Alkohol, Süßem und Koffein - die Sucht schlägt leichter an.
        local chance = c.depChance * ((ns.DepChanceFactor and ns:DepChanceFactor()) or 1)
        if e[t] >= c.depThreshold and math.random() < chance then
            local before = d[t]
            d[t] = ns.Clamp(d[t] + c.depBuild, 0, 100)
            if before < 1 and d[t] >= 1 and ANNOUNCE[t] then
                ns.Print(ANNOUNCE[t])         -- erste spürbare Sucht
                if ns.LogEvent then ns:LogEvent(ns.L.EV_DEPENDENCY:format(LABELS[t])) end
                if ns.NarrativeEvent then ns:NarrativeEvent("DEP_START", {}) end
            end
        end
    elseif data.cleanse then
        -- normale Kost lindert alle Süchte ein wenig
        for _, t in ipairs(TYPES) do
            d[t] = ns.Clamp(d[t] - c.depCleanse, 0, 100)
        end
    end
end

-- Long-Tick: Sucht baut sich ab, Gewöhnung lässt nach.
local function DepLongTick()
    local d, e = ensure()
    local c = ns.cfg
    for _, t in ipairs(TYPES) do
        d[t] = ns.Clamp(d[t] - c.depDecay, 0, 100)
        e[t] = math.max(0, e[t] - c.depExposureDecay)
    end
end

-- Core-Tick: Effekte nur bei wirklich hoher Sucht.
local function DepCoreTick()
    local d = ensure()
    local worst = 0
    for _, t in ipairs(TYPES) do if d[t] > worst then worst = d[t] end end
    if worst > 80 then
        ns.state.stress = ns.Clamp(ns.state.stress + 0.5, 0, 100)
        if ns.cfg.emotesEnabled and not InCombatLockdown() and ns.Ready("dep_emote", 150) then
            DoEmote("cry")
        end
    end
end

-- Für Tooltip/HUD: nur Süchte ab Level 1 als Textzeilen.
function ns:GetDependencyLines()
    local d = ensure()
    local lines = {}
    for _, t in ipairs(TYPES) do
        if d[t] >= 1 then
            local stage = ns.L.DEP_LIGHT
            if d[t] > 80 then stage = ns.L.DEP_SEVERE
            elseif d[t] > 50 then stage = ns.L.DEP_CLEAR
            elseif d[t] > 20 then stage = ns.L.DEP_NOTICEABLE end
            table.insert(lines, ("%s: %d (%s)"):format(LABELS[t], ns.Round(d[t]), stage))
        end
    end
    return lines
end

ns:OnLongTick(DepLongTick)
ns:OnCoreTick(DepCoreTick)
