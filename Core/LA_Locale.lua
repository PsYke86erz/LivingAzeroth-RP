-- LA_Locale.lua  (lädt als ERSTE Datei)
-- Zentrale Lokalisierung. Standard ist Englisch (für alle Nicht-deutschen
-- Clients); bei deutschem Client werden die Strings überschrieben.
-- Fehlende Schlüssel fallen sichtbar auf ihren Namen zurück (kein Crash).

local ADDON, ns = ...

local L = {
    -- HUD-Labels
    LBL_HUNGER = "Hunger", LBL_THIRST = "Thirst", LBL_FATIGUE = "Fatigue",
    LBL_STRESS = "Stress", LBL_MORALE = "Morale", LBL_TEMP = "Temperature",
    LBL_WEIGHT = "Weight",

    -- Verfassung (Condition)
    COND_THRIVING = "Thriving", COND_WELL = "Well", COND_OK = "Holding up",
    COND_POOR = "Struggling", COND_BAD = "Suffering", COND_CRITICAL = "Wasting away",

    -- Moral
    MOR_RADIANT = "Radiant", MOR_COMPOSED = "Composed",
    MOR_SHAKEN = "Shaken", MOR_DESPAIR = "Despairing",

    -- Status-Flags
    FLAG_HUNGRY = "hungry", FLAG_THIRSTY = "thirsty", FLAG_EXHAUSTED = "exhausted",
    FLAG_TENSE = "tense", FLAG_COLD = "freezing", FLAG_HOT = "sweating",

    -- Bedürfnis-Warnungen
    MSG_HUNGER = "Your stomach growls painfully. You should eat something.",
    MSG_THIRST = "Your throat is bone-dry. A drink would be worth gold now.",
    MSG_FATIGUE = "Your limbs grow heavy. A rest would do you good.",
    MSG_OVERFILL = "Your stomach is overflowing. Maybe take a break from the feast.",
    MSG_TOOFULL_FOOD = "You're too full to get down another bite.",
    MSG_TOOFULL_DRINK = "Your stomach is already sloshing - nothing more to drink for now.",

    -- Tod / Stress
    MSG_DEATH = "Death has brushed past you. That cuts deep.",

    -- Sucht
    DEP_MANA = "Arcane Craving", DEP_ALKOHOL = "Drink Habit",
    DEP_KOFFEIN = "Caffeine Habit", DEP_ZUCKER = "Sugar Habit",
    DEPA_MANA = "You crave arcane energy...",
    DEPA_ALKOHOL = "A drink wouldn't go amiss right now...",
    DEPA_KOFFEIN = "Without a pick-me-up you feel jittery...",
    DEPA_ZUCKER = "You're craving something sweet...",
    DEP_TIP_MANA = "Arcane fare - can become addictive over time",
    DEP_TIP_ALKOHOL = "Alcohol - can become addictive over time",
    DEP_TIP_KOFFEIN = "Stimulating - can become addictive over time",
    DEP_TIP_ZUCKER = "Sweet - can become addictive over time",
    DEP_LIGHT = "light", DEP_NOTICEABLE = "noticeable",
    DEP_CLEAR = "clear", DEP_SEVERE = "severe",

    -- Moral-Quellen
    MSG_DANCE_TOGETHER = "You dance together - it lifts the mood.",

    -- Gewicht
    WGT_UNDER = "Underweight", WGT_NORMAL = "Normal weight",
    WGT_OVER = "Overweight", WGT_OBESE = "Obese",

    -- Chronik / Logbuch
    CHR_TITLE = "Chronicle", CHR_LOGBOOK = "Logbook",
    CHR_DAYS = "Active days", CHR_MEALS = "Meals", CHR_DRINKS = "Drinks",
    CHR_DEATHS = "Deaths", CHR_STREAK = "Longest streak without death",
    CHR_TITLE_LABEL = "Title", CHR_HISTORY = "Recent events", CHR_NOEVENTS = "Nothing noteworthy yet.",
    CHR_DAYS_HOURS = "%dd %dh", CHR_HOURS_MIN = "%dh %dm",

    -- RP-Titel
    T_NEWBIE = "Greenhorn", T_WANDERER = "Wanderer", T_GOURMET = "The Gourmet",
    T_THROAT = "The Thirsty Throat", T_VETERAN = "Veteran of Azeroth",
    T_UNBLEMISHED = "The Unblemished", T_RECKLESS = "The Reckless",

    -- History-Ereignisse (Format-Strings)
    EV_DEATH = "Died (%s)", EV_DEPENDENCY = "Developed: %s", EV_LEVEL = "Reached level %d",
    EV_WEIGHT = "Weight is now %s", EV_FIRST = "The journey begins.",

    -- Minimap-Tooltip
    LBL_PRESENCE = "Presence",
    TIP_DEPS = "Dependencies:", TIP_NODEPS = "No dependencies",
    TIP_NEARBY = "Nearby: %d travelers with the addon",
    TIP_CLICK = "Left: Menu  |  Right: Settings",
}
ns.L = L

if GetLocale and GetLocale() == "deDE" then
    L.LBL_HUNGER="Hunger"; L.LBL_THIRST="Durst"; L.LBL_FATIGUE="Müdigkeit"
    L.LBL_STRESS="Stress"; L.LBL_MORALE="Moral"; L.LBL_TEMP="Temperatur"
    L.LBL_WEIGHT="Gewicht"

    L.COND_THRIVING="Blühend"; L.COND_WELL="Wohlauf"; L.COND_OK="Es geht"
    L.COND_POOR="Angeschlagen"; L.COND_BAD="Leidend"; L.COND_CRITICAL="Ausgezehrt"

    L.MOR_RADIANT="Strahlend"; L.MOR_COMPOSED="Gefasst"
    L.MOR_SHAKEN="Angeschlagen"; L.MOR_DESPAIR="Verzweifelt"

    L.FLAG_HUNGRY="hungrig"; L.FLAG_THIRSTY="durstig"; L.FLAG_EXHAUSTED="erschöpft"
    L.FLAG_TENSE="angespannt"; L.FLAG_COLD="frierend"; L.FLAG_HOT="schwitzend"

    L.MSG_HUNGER="Dein Magen knurrt schmerzhaft. Du solltest etwas essen."
    L.MSG_THIRST="Deine Kehle ist staubtrocken. Ein Schluck wäre jetzt Gold wert."
    L.MSG_FATIGUE="Deine Glieder werden schwer. Eine Rast täte gut."
    L.MSG_OVERFILL="Dein Magen quillt über. Vielleicht eine Pause vom Festmahl."
    L.MSG_TOOFULL_FOOD="Du bist zu satt, um noch einen Bissen runterzubekommen."
    L.MSG_TOOFULL_DRINK="Dein Magen schwappt schon - erstmal nichts mehr trinken."

    L.MSG_DEATH="Der Tod hat dich gestreift. Das sitzt tief."

    L.DEP_MANA="Arkane Zehrung"; L.DEP_ALKOHOL="Trunksucht"
    L.DEP_KOFFEIN="Koffeinsucht"; L.DEP_ZUCKER="Zuckersucht"
    L.DEPA_MANA="Du sehnst dich nach arkaner Energie..."
    L.DEPA_ALKOHOL="Ein Schluck wäre jetzt nicht verkehrt..."
    L.DEPA_KOFFEIN="Ohne etwas Wachmacher fühlst du dich fahrig..."
    L.DEPA_ZUCKER="Du hast Heißhunger auf etwas Süßes..."
    L.DEP_TIP_MANA="Arkane Kost - kann auf Dauer abhängig machen"
    L.DEP_TIP_ALKOHOL="Alkohol - kann auf Dauer abhängig machen"
    L.DEP_TIP_KOFFEIN="Anregend - kann auf Dauer abhängig machen"
    L.DEP_TIP_ZUCKER="Süß - kann auf Dauer abhängig machen"
    L.DEP_LIGHT="leicht"; L.DEP_NOTICEABLE="spürbar"
    L.DEP_CLEAR="deutlich"; L.DEP_SEVERE="schwer"

    L.MSG_DANCE_TOGETHER="Ihr tanzt gemeinsam - das hebt die Stimmung."

    L.WGT_UNDER="Untergewicht"; L.WGT_NORMAL="Normalgewicht"
    L.WGT_OVER="Übergewicht"; L.WGT_OBESE="Fettleibig"

    L.CHR_TITLE="Chronik"; L.CHR_LOGBOOK="Logbuch"
    L.CHR_DAYS="Aktive Tage"; L.CHR_MEALS="Mahlzeiten"; L.CHR_DRINKS="Getränke"
    L.CHR_DEATHS="Tode"; L.CHR_STREAK="Längste Strähne ohne Tod"
    L.CHR_TITLE_LABEL="Titel"; L.CHR_HISTORY="Letzte Ereignisse"; L.CHR_NOEVENTS="Noch nichts Erwähnenswertes."
    L.CHR_DAYS_HOURS="%d Tage, %d Std"; L.CHR_HOURS_MIN="%d Std, %d Min"

    L.T_NEWBIE="Frischling"; L.T_WANDERER="Wanderer"; L.T_GOURMET="Der Genießer"
    L.T_THROAT="Die durstige Kehle"; L.T_VETERAN="Veteran von Azeroth"
    L.T_UNBLEMISHED="Der Unbescholtene"; L.T_RECKLESS="Der Tollkühne"

    L.EV_DEATH="Gestorben (%s)"; L.EV_DEPENDENCY="Entwickelt: %s"; L.EV_LEVEL="Stufe %d erreicht"
    L.EV_WEIGHT="Gewicht jetzt %s"; L.EV_FIRST="Die Reise beginnt."

    L.LBL_PRESENCE="Auftreten"
    L.TIP_DEPS="Abhängigkeiten:"; L.TIP_NODEPS="Keine Abhängigkeiten"
    L.TIP_NEARBY="In der Nähe: %d Reisende mit dem Addon"
    L.TIP_CLICK="Links: Menü  |  Rechts: Einstellungen"
end

setmetatable(L, { __index = function(_, k) return k end })
