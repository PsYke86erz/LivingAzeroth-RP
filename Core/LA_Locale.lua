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
    MOR_EUPHORIC="Euphoric", MOR_RADIANT="Radiant", MOR_CHEERFUL="Cheerful",
    MOR_COMPOSED="Composed", MOR_SETTLED="Settled", MOR_DOWNCAST="Downcast",
    MOR_SHAKEN="Shaken", MOR_DESPAIR="Despairing", MOR_BROKEN="Broken",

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
    DEP_ALCHEMY = "Alchemical Reliance", DEPA_ALCHEMY = "You yearn for another elixir...",
    DEP_TIP_ALCHEMY = "Alchemical - regular use can create reliance",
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

    -- Statur
    ST_THIN="Very thin", ST_WIRY="Wiry", ST_ATHLETIC="Athletic", ST_AVERAGE="Average build",
    ST_STURDY="Sturdy", ST_PLUMP="Plump", ST_PORTLY="Portly", ST_OBESE="Obese",
    LBL_STATURE="Stature", LBL_HEIGHT="Height",
    CL_FREEZING="Freezing", CL_COOL="Cool", CL_PLEASANT="Pleasant",
    CL_WARM="Warm", CL_SWEATING="Sweating", CL_OVERHEAT="Overheating",
    TIP_WARMTH="Warmth insulation", TIP_COLDPROT="Cold protection",
    WARMTH_LOW="Low", WARMTH_MED="Medium", WARMTH_GOOD="Good", WARMTH_HIGH="Very good",
    LBL_WEATHER="Weather",
    WTH_CLEAR="Clear", WTH_CLOUDY="Cloudy", WTH_RAIN="Rain", WTH_STORM="Thunderstorm",
    WTH_SNOW="Snow", WTH_BLIZZARD="Blizzard", WTH_FOG="Fog", WTH_SANDSTORM="Sandstorm",
    WTH_HEATHAZE="Heat haze", WTH_ASH="Ashfall",

    -- Persoenlichkeit
    P_SOLO="Loner", P_SOCIAL="Sociable", P_AMBITIOUS="Ambitious", P_CALM="Easy-going",
    P_ADVENTUROUS="Adventurous", P_HELPFUL="Helpful", P_DISTRUSTFUL="Distrustful",

    -- Krankheiten
    D_COLD="Cold", D_GUT="Upset Stomach", D_HEAT="Heatstroke", D_FEVER="Jungle Fever", D_INFECTION="Festering Wound",
    DA_COLD="You feel a cold coming on...", DA_GUT="Your stomach turns - that didn't sit well...",
    DA_HEAT="The heat is getting to you - you feel faint...", DA_FEVER="A feverish chill runs through you...",
    DA_INFECTION="A wound has become infected - you feel feverish.",
    DA_CURE="You feel healthy again (%s).",

    -- Setup
    SETUP_TITLE="Welcome to Living Azeroth",
    SETUP_INTRO="Set up your character once. These values are saved permanently.",
    SETUP_PERSONALITY="Personality:", SETUP_BODY="Body:",
    SETUP_AUTO="Automatic (race)", SETUP_MANUAL="Manual",
    SETUP_HEIGHT="Height (cm):", SETUP_WEIGHT="Weight (kg):",
    SETUP_CONFIRM="Confirm", SETUP_DONE="Set up: %s, %d cm, %d kg.",

    -- Update-Fenster
    UPD_VERSION="Version %s", UPD_PATCH="What's new in %s",
    UPD_BODY="New in 0.26: the second class of journal text - dreams, memories of places, stray thoughts and inner conflicts - now uses the same compositional engine as travel and campfire entries. Each of these once drew from just three fixed lines; now they assemble from deep pools of openings, cores and closings (most reach 800 to 1300 unique variants), kept tonally pure (no weather asides in a grief dream) and always naming the place or person they are about. The mind no longer repeats itself after a handful of entries.",
    UPD_SUPPORT="Enjoying the addon? Support its development:",
    UPD_COPY="(select the link and copy with Ctrl+C)", UPD_CLOSE="Close",
    TRAIT_GAINED="Your character has grown: |cffffd200%s|r",
    TRAIT_WANDERER="a wanderer", TRAIT_HELPER="a protector",
    TRAIT_SURVIVOR="a survivor", TRAIT_SOCIALITE="a people person",
    TRAIT_GOURMET="a gourmet", TRAIT_DRINKER="a drinker",
    TRAIT_FIGHTER="a fighter", TRAIT_NIGHTOWL="a night owl",
    TRAIT_REGULAR="a tavern regular", TRAIT_HERMIT="a hermit",
    TRAIT_RESTLESS="a restless soul", TRAIT_DEEPDELVER="a deep delver",
    TRAIT_GENEROUS="a generous heart", TRAIT_SWEETTOOTH="a sweet tooth",
    TRAIT_TOUGH="tough as old boots",
    TRAIT_SWIMMER="a swimmer", TRAIT_EARLYBIRD="an early bird",
    TRAIT_ANGLER="an angler", TRAIT_COOK="a cook",
    TRAIT_CAMPER="a fire-keeper", TRAIT_MARKED="marked by death",
    TRAIT_HAGGLER="a haggler", TRAIT_DUELIST="a duelist",
    TRAIT_LEADER="a leader", TRAIT_GLOBETROTTER="a globetrotter",
    TRAIT_RIDER="a rider", TRAIT_TREASUREHUNTER="a treasure hunter",
    TRAIT_DEVOUT="devout", TRAIT_DANCER="a dancer",
    TRAIT_WEATHERED="weathered",
    TRAITS_TITLE="Character", TRAITS_PRESENCE="Presence:", TRAITS_PERSONALITY="Disposition:",
    TRAITS_OWNED="Traits grown through play:", TRAITS_NONE="None yet - the road is still writing.",
    TRAITS_HIDDEN="%d hidden paths remain undiscovered.",
    PERS_SOCIAL="sociable", PERS_SOLO="loner", PERS_ADVENTUROUS="adventurous", PERS_CALM="calm", PERS_NONE="-",
    TRAITFX_WANDERER="long travels weigh 30% less", TRAITFX_HELPER="quiet morale gain while helping in groups",
    TRAITFX_SURVIVOR="near-death shakes you less", TRAITFX_SOCIALITE="company lifts you more",
    TRAITFX_GOURMET="feasts delight you doubly", TRAITFX_DRINKER="drink soothes - and hooks - faster",
    TRAITFX_FIGHTER="combat chains stress 20% less", TRAITFX_NIGHTOWL="the night no longer stresses you",
    TRAITFX_REGULAR="you settle faster in taverns", TRAITFX_HERMIT="solitude has lost its sting",
    TRAITFX_RESTLESS="the road itself lifts your spirits", TRAITFX_DEEPDELVER="the depths shake you less",
    TRAITFX_GENEROUS="giving lifts your own morale", TRAITFX_SWEETTOOTH="sweets comfort - and hook - you",
    TRAITFX_TOUGH="you fall ill less often", TRAITFX_SWIMMER="water is a joy, not a chore",
    TRAITFX_EARLYBIRD="morning hours lift your mood", TRAITFX_ANGLER="every cast calms you",
    TRAITFX_COOK="cooking eases your mind", TRAITFX_CAMPER="your fires warm deeper",
    TRAITFX_MARKED="death rattles you less", TRAITFX_HAGGLER="merchant visits please you",
    TRAITFX_DUELIST="duels thrill you", TRAITFX_LEADER="your lead binds the group",
    TRAITFX_GLOBETROTTER="discoveries delight you more", TRAITFX_RIDER="riding eases the road",
    TRAITFX_TREASUREHUNTER="rare finds lift your mood", TRAITFX_DEVOUT="prayer eases your burden",
    TRAITFX_DANCER="dancing lifts your heart", TRAITFX_WEATHERED="extreme weather bothers you less",

    -- Chronik (erweitert)
    CHR_SEC_CHAR="Character", CHR_SEC_FOOD="Diet", CHR_SEC_ACT="Activity", CHR_SEC_COND="Condition",
    CHR_FAVFOOD="Favorite food", CHR_FAVDRINK="Favorite drink", CHR_FAV="Favorites",
    CHR_DISTANCE="Distance traveled", CHR_PLAYED="Played", CHR_TOPCOND="Most common",
    CHR_STRESSMAX="Peak stress", CHR_MORALEMIN="Lowest morale", CHR_DAY="Day",
    CHR_VERFASSUNG="Condition", CHR_WESEN="Nature", CHR_NOW="Now", CHR_DISEASES="Ailments",
    EV_MILESTONE="Reached level %d - a milestone!", EV_DAYS="Spent %d days in Azeroth",
    EV_SICK="Fell ill: %s", EV_DUNGEON="Entered a dungeon for the first time.",
    MSG_COMMEND_RECV="|cff66ff66%s commends you.|r (+5 morale)",

    -- Buffs
    BUFF_BESCHWIPST="Tipsy", BUFF_BESCHWIPST_D="The world feels a bit warmer. (+morale over time)",
    BUFF_HELLWACH="Wide Awake", BUFF_HELLWACH_D="Awake and focused. (fatigue recovers even on the move)",
    BUFF_GESTAERKT="Well Fed", BUFF_GESTAERKT_D="A solid meal in your belly. (well-being)",
    BUFF_GESCHWAECHT="Weakened", BUFF_GESCHWAECHT_D="Death lingers in your bones. (you can't rest yet)",
    BUFF_GESAETTIGT="Eating", BUFF_GESAETTIGT_D="Enjoying a meal - satiety rising.",
    BUFF_ERFRISCHT="Drinking", BUFF_ERFRISCHT_D="Having a drink - thirst easing.",
    MSG_BUFF_GAINED="You feel %s.",
    MSG_MEAL_ENJOYED="You take your time and savor the meal in peace. (+morale)",
    TAB_CHRONICLE="Chronicle", TAB_MANUAL="Manual", TAB_DIARY="Journal",
    MANUAL_TEXT="|cffffd200Morale|r rises from quests, cheerful emotes, good meals and being commended; it drops in capitals, from lack of sleep and after death.\n\n|cffffd200Fatigue|r recovers best in inns and cities, and anywhere via /sleep or /lay. Coffee and tea keep you awake.\n\n|cffffd200Diseases|r: cold (chill/swimming), upset stomach (alcohol/sugar), heatstroke (heat), jungle fever (jungle fights). Cured by rest, time, hot drinks and the right potions.\n\n|cffffd200Clothing|r: full armor protects against cold - plate most, cloth least. Chest, legs and shoulders count most. Fur/winter gear adds warmth.\n\n|cffffd200Temperature|r priority: heat sources (inn/fire) > zone > clothing > movement > combat > disease > time of day. Moving and fighting warm you up. Nobody freezes by the fire.\n\n|cffffd200Dependencies|r build slowly from frequent use (alcohol, caffeine, sugar, arcane fare, elixirs). Taking a break wears them off again.\n\n|cffffd200Stress|r rises from need, extreme weather, night travel, long journeys, chained fights, fallen comrades and long loneliness; it falls in taverns, safe cities, by your campfire, while sleeping and in good company. High morale helps you unwind faster - low morale lets it gnaw.\n\n|cffffd200Journal|r (/la diary): your character writes an adventure book - shaped by race, class, stress, morale and the people who matter.",
}
ns.L = L

if GetLocale and GetLocale() == "deDE" then
    L.LBL_HUNGER="Hunger"; L.LBL_THIRST="Durst"; L.LBL_FATIGUE="Müdigkeit"
    L.LBL_STRESS="Stress"; L.LBL_MORALE="Moral"; L.LBL_TEMP="Temperatur"
    L.LBL_WEIGHT="Gewicht"

    L.COND_THRIVING="Blühend"; L.COND_WELL="Wohlauf"; L.COND_OK="Es geht"
    L.COND_POOR="Angeschlagen"; L.COND_BAD="Leidend"; L.COND_CRITICAL="Ausgezehrt"

    L.MOR_EUPHORIC="Euphorisch"; L.MOR_RADIANT="Strahlend"; L.MOR_CHEERFUL="Heiter"
    L.MOR_COMPOSED="Gefasst"; L.MOR_SETTLED="Gleichmütig"; L.MOR_DOWNCAST="Bedrückt"
    L.MOR_SHAKEN="Angeschlagen"; L.MOR_DESPAIR="Verzweifelt"; L.MOR_BROKEN="Gebrochen"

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
    L.DEP_ALCHEMY="Alchemistische Gewöhnung"; L.DEPA_ALCHEMY="Du sehnst dich nach dem nächsten Elixier..."
    L.DEP_TIP_ALCHEMY="Alchemistisch - regelmäßiger Gebrauch gewöhnt"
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

    L.ST_THIN="Sehr schlank"; L.ST_WIRY="Drahtig"; L.ST_ATHLETIC="Sportlich"; L.ST_AVERAGE="Normal gebaut"
    L.ST_STURDY="Kräftig"; L.ST_PLUMP="Mollig"; L.ST_PORTLY="Beleibt"; L.ST_OBESE="Fettleibig"
    L.LBL_STATURE="Statur"; L.LBL_HEIGHT="Größe"
    L.CL_FREEZING="Frierend"; L.CL_COOL="Kühl"; L.CL_PLEASANT="Angenehm"
    L.CL_WARM="Warm"; L.CL_SWEATING="Schwitzend"; L.CL_OVERHEAT="Überhitzt"
    L.TIP_WARMTH="Wärmeisolierung"; L.TIP_COLDPROT="Kälteschutz"
    L.WARMTH_LOW="Gering"; L.WARMTH_MED="Mittel"; L.WARMTH_GOOD="Gut"; L.WARMTH_HIGH="Sehr gut"
    L.LBL_WEATHER="Wetter"
    L.WTH_CLEAR="Klar"; L.WTH_CLOUDY="Bewölkt"; L.WTH_RAIN="Regen"; L.WTH_STORM="Gewitter"
    L.WTH_SNOW="Schnee"; L.WTH_BLIZZARD="Schneesturm"; L.WTH_FOG="Nebel"; L.WTH_SANDSTORM="Sandsturm"
    L.WTH_HEATHAZE="Hitzeflimmern"; L.WTH_ASH="Ascheregen"

    L.P_SOLO="Einzelgänger"; L.P_SOCIAL="Gesellig"; L.P_AMBITIOUS="Ehrgeizig"; L.P_CALM="Gelassen"
    L.P_ADVENTUROUS="Abenteuerlustig"; L.P_HELPFUL="Hilfsbereit"; L.P_DISTRUSTFUL="Misstrauisch"

    L.D_COLD="Erkältung"; L.D_GUT="Verdorbener Magen"; L.D_HEAT="Sonnenstich"; L.D_FEVER="Tropenfieber"; L.D_INFECTION="Wundfieber"
    L.DA_COLD="Du fühlst eine Erkältung aufziehen..."; L.DA_GUT="Dir dreht sich der Magen um - das lag schwer auf..."
    L.DA_HEAT="Die Hitze setzt dir zu - dir wird flau..."; L.DA_FEVER="Ein fiebriger Schauer durchläuft dich..."
    L.DA_INFECTION="Eine Wunde hat sich entzündet - dir wird fiebrig."
    L.DA_CURE="Du fühlst dich wieder gesund (%s)."

    L.SETUP_TITLE="Willkommen bei Living Azeroth"
    L.SETUP_INTRO="Richte deinen Charakter einmalig ein. Diese Werte werden dauerhaft gespeichert."
    L.SETUP_PERSONALITY="Persönlichkeit:"; L.SETUP_BODY="Körper:"
    L.SETUP_AUTO="Automatisch (Rasse)"; L.SETUP_MANUAL="Manuell"
    L.SETUP_HEIGHT="Größe (cm):"; L.SETUP_WEIGHT="Gewicht (kg):"
    L.SETUP_CONFIRM="Bestätigen"; L.SETUP_DONE="Eingerichtet: %s, %d cm, %d kg."

    L.UPD_VERSION="Version %s"; L.UPD_PATCH="Neu in Version %s"
    L.UPD_BODY="Neu in 0.26: Die zweite Klasse der Tagebuchtexte - Träume, Ortserinnerungen, flüchtige Gedanken und innere Konflikte - nutzt jetzt dieselbe kompositorische Engine wie Reise- und Lagerfeuer-Einträge. Jeder davon zog früher aus nur drei festen Zeilen; jetzt setzen sie sich aus tiefen Pools von Anfängen, Kernen und Abschlüssen zusammen (die meisten erreichen 800 bis 1300 einzigartige Varianten), tonrein gehalten (kein Wetter-Einschub in einem Trauer-Traum) und immer den Ort oder die Person nennend, um die es geht. Der Geist wiederholt sich nicht mehr nach einer Handvoll Einträge."
    L.UPD_SUPPORT="Gefällt dir das Addon? Unterstütze die Entwicklung:"
    L.UPD_COPY="(Link markieren und mit Strg+C kopieren)"; L.UPD_CLOSE="Schließen"
    L.TRAIT_GAINED="Dein Charakter hat sich entwickelt: |cffffd200%s|r"
    L.TRAIT_WANDERER="ein Wanderer"; L.TRAIT_HELPER="ein Beschützer"
    L.TRAIT_SURVIVOR="ein Überlebenskünstler"; L.TRAIT_SOCIALITE="ein Herzmensch"
    L.TRAIT_GOURMET="ein Genießer"; L.TRAIT_DRINKER="ein Trinker"
    L.TRAIT_FIGHTER="ein Kämpfer"; L.TRAIT_NIGHTOWL="ein Nachtschwärmer"
    L.TRAIT_REGULAR="ein Stammgast"; L.TRAIT_HERMIT="ein Einsiedler"
    L.TRAIT_RESTLESS="eine rastlose Seele"; L.TRAIT_DEEPDELVER="ein Tiefengänger"
    L.TRAIT_GENEROUS="ein großzügiges Herz"; L.TRAIT_SWEETTOOTH="eine Naschkatze"
    L.TRAIT_TOUGH="zäh wie Leder"
    L.TRAIT_SWIMMER="ein Schwimmer"; L.TRAIT_EARLYBIRD="ein Frühaufsteher"
    L.TRAIT_ANGLER="ein Angler"; L.TRAIT_COOK="ein Koch"
    L.TRAIT_CAMPER="ein Feuerhüter"; L.TRAIT_MARKED="vom Tod gezeichnet"
    L.TRAIT_HAGGLER="ein Feilscher"; L.TRAIT_DUELIST="ein Duellant"
    L.TRAIT_LEADER="ein Anführer"; L.TRAIT_GLOBETROTTER="ein Weltenbummler"
    L.TRAIT_RIDER="ein Reiter"; L.TRAIT_TREASUREHUNTER="ein Schatzjäger"
    L.TRAIT_DEVOUT="andächtig"; L.TRAIT_DANCER="ein Tänzer"
    L.TRAIT_WEATHERED="wetterfest"
    L.TRAITS_TITLE="Wesen"; L.TRAITS_PRESENCE="Auftreten:"; L.TRAITS_PERSONALITY="Veranlagung:"
    L.TRAITS_OWNED="Durch das Spiel gewachsene Züge:"; L.TRAITS_NONE="Noch keine - der Weg schreibt noch."
    L.TRAITS_HIDDEN="%d verborgene Pfade sind noch unentdeckt."
    L.PERS_SOCIAL="gesellig"; L.PERS_SOLO="Einzelgänger"; L.PERS_ADVENTUROUS="abenteuerlustig"; L.PERS_CALM="gelassen"; L.PERS_NONE="-"
    L.TRAITFX_WANDERER="Dauerreisen wiegen 30% leichter"; L.TRAITFX_HELPER="stiller Moralgewinn beim Helfen in Gruppen"
    L.TRAITFX_SURVIVOR="Beinahe-Tode erschüttern weniger"; L.TRAITFX_SOCIALITE="Gesellschaft trägt dich stärker"
    L.TRAITFX_GOURMET="Festmähler erfreuen doppelt"; L.TRAITFX_DRINKER="Trinken beruhigt - und bindet - schneller"
    L.TRAITFX_FIGHTER="Kampfketten stressen 20% weniger"; L.TRAITFX_NIGHTOWL="die Nacht stresst dich nicht mehr"
    L.TRAITFX_REGULAR="im Gasthaus findest du schneller Ruhe"; L.TRAITFX_HERMIT="Einsamkeit hat ihren Stachel verloren"
    L.TRAITFX_RESTLESS="das Unterwegssein selbst hebt die Stimmung"; L.TRAITFX_DEEPDELVER="die Tiefe erschüttert dich weniger"
    L.TRAITFX_GENEROUS="Geben hebt die eigene Moral"; L.TRAITFX_SWEETTOOTH="Süßes tröstet - und bindet"
    L.TRAITFX_TOUGH="du wirst seltener krank"; L.TRAITFX_SWIMMER="Wasser ist Freude, keine Last"
    L.TRAITFX_EARLYBIRD="Morgenstunden heben die Stimmung"; L.TRAITFX_ANGLER="jeder Wurf beruhigt"
    L.TRAITFX_COOK="Kochen entspannt"; L.TRAITFX_CAMPER="deine Feuer wärmen tiefer"
    L.TRAITFX_MARKED="der Tod erschüttert dich weniger"; L.TRAITFX_HAGGLER="Händlerbesuche erfreuen"
    L.TRAITFX_DUELIST="Duelle beleben dich"; L.TRAITFX_LEADER="deine Führung eint die Gruppe"
    L.TRAITFX_GLOBETROTTER="Entdeckungen erfreuen dich mehr"; L.TRAITFX_RIDER="im Sattel reist es sich leichter"
    L.TRAITFX_TREASUREHUNTER="seltene Funde heben die Laune"; L.TRAITFX_DEVOUT="Andacht nimmt dir Last ab"
    L.TRAITFX_DANCER="Tanzen hebt das Herz"; L.TRAITFX_WEATHERED="Extremwetter macht dir weniger aus"

    L.CHR_SEC_CHAR="Charakter"; L.CHR_SEC_FOOD="Ernährung"; L.CHR_SEC_ACT="Aktivität"; L.CHR_SEC_COND="Verfassung"
    L.CHR_FAVFOOD="Lieblingsessen"; L.CHR_FAVDRINK="Lieblingsgetränk"; L.CHR_FAV="Favoriten"
    L.CHR_DISTANCE="Zurückgelegte Strecke"; L.CHR_PLAYED="Spielzeit"; L.CHR_TOPCOND="Häufigste"
    L.CHR_STRESSMAX="Höchster Stress"; L.CHR_MORALEMIN="Niedrigste Moral"; L.CHR_DAY="Tag"
    L.CHR_VERFASSUNG="Verfassung"; L.CHR_WESEN="Wesen"; L.CHR_NOW="Zustand"; L.CHR_DISEASES="Krankheiten"
    L.EV_MILESTONE="Stufe %d erreicht - ein Meilenstein!"; L.EV_DAYS="%d Tage in Azeroth verbracht"
    L.EV_SICK="Erkrankt: %s"; L.EV_DUNGEON="Zum ersten Mal einen Dungeon betreten."
    L.MSG_COMMEND_RECV="|cff66ff66%s schenkt dir Anerkennung.|r (+5 Moral)"

    L.BUFF_BESCHWIPST="Beschwipst"; L.BUFF_BESCHWIPST_D="Die Welt ist ein bisschen wärmer. (+Moral über Zeit)"
    L.BUFF_HELLWACH="Hellwach"; L.BUFF_HELLWACH_D="Wach und konzentriert. (Müdigkeit erholt sich auch unterwegs)"
    L.BUFF_GESTAERKT="Gut gestärkt"; L.BUFF_GESTAERKT_D="Eine ordentliche Mahlzeit im Bauch. (Wohlbefinden)"
    L.BUFF_GESCHWAECHT="Geschwächt"; L.BUFF_GESCHWAECHT_D="Der Tod sitzt dir in den Knochen. (Du kommst noch nicht zur Ruhe)"
    L.BUFF_GESAETTIGT="Sättigung"; L.BUFF_GESAETTIGT_D="Du genießt eine Mahlzeit - die Sättigung steigt."
    L.BUFF_ERFRISCHT="Erfrischung"; L.BUFF_ERFRISCHT_D="Du trinkst etwas - der Durst lässt nach."
    L.MSG_BUFF_GAINED="Du fühlst dich %s."
    L.MSG_MEAL_ENJOYED="Du lässt dir Zeit und genießt die Mahlzeit in Ruhe. (+Moral)"
    L.TAB_CHRONICLE="Chronik"; L.TAB_MANUAL="Handbuch"; L.TAB_DIARY="Tagebuch"
    L.MANUAL_TEXT="|cffffd200Moral|r steigt durch Quests, fröhliche Emotes, gute Mahlzeiten und Anerkennung; sie sinkt in Hauptstädten, bei Schlafmangel und nach dem Tod.\n\n|cffffd200Müdigkeit|r regeneriert in Gasthäusern und Städten am besten, mit /sleep oder /lay überall. Kaffee und Tee halten wach.\n\n|cffffd200Krankheiten|r: Erkältung (Kälte/Schwimmen), verdorbener Magen (Alkohol/Zucker), Sonnenstich (Hitze), Tropenfieber (Dschungelkämpfe). Heilung durch Ruhe, Zeit, heiße Getränke und passende Tränke.\n\n|cffffd200Kleidung|r: Vollständige Rüstung schützt vor Kälte - Platte am meisten, Stoff am wenigsten. Brust, Beine und Schultern zählen am stärksten. Pelz/Winter wärmt zusätzlich.\n\n|cffffd200Temperatur|r-Priorität: Wärmequellen (Gasthaus/Feuer) > Gebiet > Kleidung > Bewegung > Kampf > Krankheit > Tageszeit. Bewegung und Kampf wärmen. Am Feuer friert niemand.\n\n|cffffd200Abhängigkeiten|r entstehen langsam durch häufigen Konsum (Alkohol, Koffein, Zucker, arkane Kost, Elixiere). Eine Pause baut sie wieder ab.\n\n|cffffd200Stress|r steigt durch Mangel, extremes Wetter, Nachtreisen, lange Märsche, Kampfketten, gefallene Gefährten und lange Einsamkeit; er sinkt in Tavernen, sicheren Städten, am eigenen Lagerfeuer, im Schlaf und in guter Gesellschaft. Hohe Moral lässt dich schneller zur Ruhe kommen - tiefe Moral lässt es nagen.\n\n|cffffd200Tagebuch|r (/la tagebuch): dein Charakter schreibt ein Abenteuerbuch - geprägt von Rasse, Klasse, Stress, Moral und den Menschen, die zählen."
end

setmetatable(L, { __index = function(_, k) return k end })
