-- LA_Bestiary_Factions.lua  (NEU in v0.35)
-- Fraktionen/Stämme als EIGENE Bestiarium-Einträge (eigene Seite + eigene Lore),
-- die sich aber die SKIZZE ihrer Familie teilen (z.B. alle Trollstämme -> Troll-Tafel).
-- So werden "Gurubashi", "Blutskalp" usw. getrennt gelistet, obwohl alle Trolle sind.
--
-- WICHTIG (Detektions-Priorität): Diese Einträge werden VORNE in ns.BESTIARY
-- eingefügt (table.insert(...,1,...)), damit die Fraktions-Schlüsselwörter beim
-- Namens-Matching VOR der generischen Familie ("Troll") greifen. Ein "Waldtroll"
-- ohne Stammesnamen fällt weiter auf die generische Troll-Tafel.
--
-- Geladen NACH LA_Bestiary_Lex.lua (siehe .toc), damit ns.BESTIARY_LEX existiert.

local ADDON, ns = ...
if not ns or type(ns.BESTIARY) ~= "table" then return end

local TROLL    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\troll"
local GNOLL    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\gnoll"
local QUILBOAR = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\quilboar"
local HUMAN    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\human"
local OGRE     = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\ogre"
local FISHMAN  = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\fishman"

----------------------------------------------------------------------
-- Welle A: Troll-Stämme (teilen sich die Troll-Skizze)
----------------------------------------------------------------------
local FACTIONS = {
    { key = "troll_gurubashi", name = "Gurubashi", latin = "Trollus Gurubashi",
      family = "Humanoid (Dschungeltroll)", tex = TROLL,
      match = { names = { "Gurubashi" } } },
    { key = "troll_hakkari", name = "Hakkari-Kult", latin = "Trollus Sacerdos Cruoris",
      family = "Humanoid (Dschungeltroll)", tex = TROLL,
      match = { names = { "Hakkari" } } },
    { key = "troll_bloodscalp", name = "Blutskalp", latin = "Trollus Sanguinis",
      family = "Humanoid (Dschungeltroll)", tex = TROLL,
      match = { names = { "Blutskalp", "Bloodscalp" } } },
    { key = "troll_skullsplitter", name = "Schädelspalter", latin = "Trollus Cranifragus",
      family = "Humanoid (Dschungeltroll)", tex = TROLL,
      match = { names = { "Schädelspalter", "Skullsplitter" } } },
    { key = "troll_sandfury", name = "Sandwüter", latin = "Trollus Harenae",
      family = "Humanoid (Sandtroll)", tex = TROLL,
      match = { names = { "Sandwüter", "Sandfury" } } },
    { key = "troll_frostmane", name = "Frostmähne", latin = "Trollus Glacialis",
      family = "Humanoid (Eistroll)", tex = TROLL,
      match = { names = { "Frostmähne", "Frostmane" } } },
    { key = "troll_amani", name = "Amani", latin = "Trollus Amani",
      family = "Humanoid (Waldtroll)", tex = TROLL,
      match = { names = { "Amani" } } },
    { key = "troll_mossflayer", name = "Moosschinder", latin = "Trollus Muscidus",
      family = "Humanoid (Waldtroll)", tex = TROLL,
      match = { names = { "Moosschinder", "Mossflayer" } } },
    -- Welle B: Gnoll-Rudel (teilen sich die Gnoll-Skizze)
    { key = "gnoll_riverpaw", name = "Flusspfoten", latin = "Gnoll Riparius",
      family = "Humanoid (Gnoll-Rudel)", tex = GNOLL,
      match = { names = { "Flusspfoten", "Riverpaw" } } },
    { key = "gnoll_redridge", name = "Rotkammgnolle", latin = "Gnoll Cristarubra",
      family = "Humanoid (Gnoll-Rudel)", tex = GNOLL,
      match = { names = { "Rotkammgnoll", "Rotkammgnolle" } } },
    { key = "gnoll_mosshide", name = "Moosfelle", latin = "Gnoll Muscidus",
      family = "Humanoid (Gnoll-Rudel)", tex = GNOLL,
      match = { names = { "Moosfell", "Mosshide" } } },
    { key = "gnoll_shadowhide", name = "Schattenfelle", latin = "Gnoll Umbratilis",
      family = "Humanoid (Gnoll-Rudel)", tex = GNOLL,
      match = { names = { "Schattenfell", "Shadowhide" } } },
    -- Welle B: Quilboar-Stämme (teilen sich die Quilboar-Skizze)
    { key = "quilboar_razormane", name = "Klingenmähnen", latin = "Quilboar Acutus",
      family = "Humanoid (Quilboar-Stamm)", tex = QUILBOAR,
      match = { names = { "Klingenmähne", "Klingenmähnen", "Klingenhauer", "Razormane" } } },
    { key = "quilboar_bristleback", name = "Borstennacken", latin = "Quilboar Saetiger",
      family = "Humanoid (Quilboar-Stamm)", tex = QUILBOAR,
      match = { names = { "Borstennacken", "Bristleback" } } },
    -- Welle C: Mensch / Oger / Murloc-Fraktionen (teilen sich die Familien-Skizze)
    { key = "human_syndicate", name = "Syndikat", latin = "Homo Coniuratus",
      family = "Humanoid (Syndikat)", tex = HUMAN,
      match = { names = { "Syndikat", "Syndicate" } } },
    { key = "ogre_gordok", name = "Gordok", latin = "Ogre Gordok",
      family = "Riese (Oger-Klan)", tex = OGRE,
      match = { names = { "Gordok" } } },
    { key = "murloc_bluegill", name = "Blaukiemen", latin = "Murloc Caeruleus",
      family = "Humanoid (Murloc-Stamm)", tex = FISHMAN,
      match = { names = { "Blaukiemen", "Bluegill" } } },
}

ns.BESTIARY_LEX = ns.BESTIARY_LEX or {}
local LEX = ns.BESTIARY_LEX

LEX.troll_gurubashi = {
    classification = "Aus dem Gurubashi-Stamm – Dschungeltrolle des alten Reiches (Familie: Trolle).",
    appearance  = "Hochgewachsene Dschungeltrolle mit blaugrüner Haut, Hauern und kriegerischer Bemalung; Speer, Voodoo-Fetische und Goldschmuck.",
    distribution= "Das Schlingendorntal, vor allem die Ruinen um Zul'Gurub und die Küsten.",
    behavior    = "Stolze Krieger und Voodoo-Anhänger; sie verteidigen die Ruinen ihres einst gewaltigen Reiches fanatisch.",
    strengths   = "Regeneration, die Voodoo-Magie ihrer Priester und schiere Zahl in den Tempelstädten.",
    weaknesses  = "Feuer hemmt ihre Heilung; ohne ihre Loa-Priester verlieren sie den Rückhalt.",
    danger      = "Als Stamm hoch: in Zul'Gurub eine organisierte Tempelmacht, kein bloßes Wegelagerer-Pack.",
    origin      = "Die Gurubashi gründeten eines der größten Trollreiche Azeroths, das vor Jahrtausenden im Bürgerkrieg zerfiel.",
    history     = "Heute dient ein Teil dem wiedererwachten Blutgott Hakkar in Zul'Gurub – alter Ruhm, verkommen zu blutigem Kult.",
}
LEX.troll_hakkari = {
    classification = "Aus dem Hakkari-Kult – Blutpriester der Gurubashi (Familie: Trolle).",
    appearance  = "Gurubashi-Trolle in priesterlichem Federn- und Schädelschmuck, gezeichnet vom Dienst am Blutgott.",
    distribution= "Zul'Gurub im Schlingendorntal – die Tempel und Opferstätten Hakkars.",
    behavior    = "Fanatische Priesterschaft; sie beschwören Loa, opfern Blut und treiben die Stämme in den Wahnsinn des Blutgottes.",
    strengths   = "Mächtige Voodoo- und Schattenmagie, Beschwörungen und der Beistand der Loa.",
    weaknesses  = "Stark von Ritual und Blutgott abhängig; zerschlägt man die Hohepriester, bricht der Kult.",
    danger      = "Als Stamm sehr hoch: die Hakkari sind die treibende magische Macht hinter Zul'Gurub.",
    origin      = "Der Kult erhob sich, als ein Teil der Gurubashi den Blutgott Hakkar nach Azeroth rief.",
    history     = "Die Beschwörung Hakkars spaltete das Reich; bis heute ringt man darum, den Seelenschinder zu bannen.",
}
LEX.troll_bloodscalp = {
    classification = "Aus dem Blutskalp-Stamm – Dschungeltrolle des Schlingendorntals (Familie: Trolle).",
    appearance  = "Wilde Dschungeltrolle, kriegerisch bemalt, mit Skalp-Trophäen und groben Waffen.",
    distribution= "Nördliches und westliches Schlingendorntal, in stetem Krieg mit den Schädelspaltern.",
    behavior    = "Aggressive Räuber und Kopfjäger; sie überfallen Reisende und bekriegen den Nachbarstamm ohne Unterlass.",
    strengths   = "Zahl, Hinterhalt und Troll-Regeneration; sie kennen den Dschungel wie kein anderer.",
    weaknesses  = "Der ewige Krieg mit den Schädelspaltern bindet ihre Kraft. Feuer stoppt ihre Heilung.",
    danger      = "Als Stamm mäßig bis hoch: im Rudel und auf eigenem Boden ernst für Durchreisende.",
    origin      = "Ein Splitterstamm des zerfallenen Gurubashi-Reiches, der sich im Dschungel ein eigenes Revier nahm.",
    history     = "Ihr endloser Krieg mit den Schädelspaltern um die Vorherrschaft im Tal ist berüchtigt.",
}
LEX.troll_skullsplitter = {
    classification = "Aus dem Schädelspalter-Stamm – Dschungeltrolle des Schlingendorntals (Familie: Trolle).",
    appearance  = "Dschungeltrolle mit Schädel-Schmuck und schweren Keulen; ihr Zeichen ist der gespaltene Schädel.",
    distribution= "Südliches Schlingendorntal, rund um ihre Dörfer; Erzfeinde der Blutskalpe.",
    behavior    = "Brutale Krieger und Kopfjäger; sie nehmen Trophäen und verteidigen ihr Gebiet erbittert.",
    strengths   = "Rohe Nahkampfwucht, Regeneration und Heimvorteil im dichten Dschungel.",
    weaknesses  = "Im Dauerkrieg mit den Blutskalpen gebunden; Feuer hemmt ihre Heilung.",
    danger      = "Als Stamm mäßig bis hoch: einzeln beherrschbar, in ihren Dörfern in Überzahl gefährlich.",
    origin      = "Wie die Blutskalpe ein Überrest des Gurubashi-Reiches, der eigene Wege ging.",
    history     = "Ihr Stammeskrieg und ihre Gurubashi-Artefakte machen sie zu festen Größen jeder Schlingendorntal-Reise.",
}
LEX.troll_sandfury = {
    classification = "Aus dem Sandwüter-Stamm – Sandtrolle der Wüste (Familie: Trolle).",
    appearance  = "Hagere Sandtrolle mit aschgrauer Haut, an Hitze angepasst; Knochen- und Goldschmuck.",
    distribution= "Zul'Farrak und die Wüste von Tanaris.",
    behavior    = "Fanatische Wüstenkrieger und Voodoo-Anhänger; sie verteidigen ihre Stadt Zul'Farrak gegen jeden Eindringling.",
    strengths   = "Voodoo-Magie, Wüstenhärte, Regeneration und die Beschwörung des Hydra-Loa Gahz'rilla.",
    weaknesses  = "An ihre Stadt gebunden; Feuer hemmt ihre Heilung, und ihr Hochmut führt sie in offene Fallen.",
    danger      = "Als Stamm hoch: Zul'Farrak ist eine dicht verteidigte Trollstadt, kein loses Lager.",
    origin      = "Ein an die Wüste angepasster Trollzweig, der sich Zul'Farrak als Hochburg schuf.",
    history     = "Berüchtigt für die Beschwörung Gahz'rillas und den verzweifelten Stand an der großen Pyramidentreppe.",
}
LEX.troll_frostmane = {
    classification = "Aus dem Frostmähne-Stamm – Eistrolle des Hochlands (Familie: Trolle).",
    appearance  = "Gedrungene, an Kälte angepasste Eistrolle mit hellblauer Haut und Fellkleidung.",
    distribution= "Dun Morogh – Höhlen und Lager rund um die Eisflussschlucht und das Gnomeregan-Umland.",
    behavior    = "Verbittert und territorial; sie führen einen Kleinkrieg gegen die Zwerge, die ihr Land besiedelten.",
    strengths   = "Kältehärte, Zahl in ihren Höhlen und die übliche Troll-Regeneration.",
    weaknesses  = "Technisch und zahlenmäßig den Zwergen unterlegen; Feuer hemmt ihre Heilung.",
    danger      = "Als Stamm gering bis mäßig: für niedrigstufige Helden im Startgebiet eine echte erste Bewährungsprobe.",
    origin      = "Ein Eistroll-Stamm, von den Zwergen aus angestammtem Dun-Morogh-Gebiet verdrängt.",
    history     = "Ihr Groll auf Eisenschmiede ist alt; sie sind eine der ersten Trollbegegnungen vieler Allianz-Helden.",
}

LEX.troll_amani = {
    classification = "Aus dem Amani-Stamm – Waldtrolle des einst mächtigen Amani-Reiches (Familie: Trolle).",
    appearance  = "Hochgewachsene Waldtrolle mit moosgrüner Haut, Federschmuck und Kriegsbemalung; Bögen, Speere und Voodoo-Fetische.",
    distribution= "Die Wälder des Ostens – die Hinterlande und die alten Grenzen zu Quel'Thalas.",
    behavior    = "Stolze, kriegerische Trolle mit altem Hass auf die Hochelfen, die ihr Reich einst brachen.",
    strengths   = "Waldkampf, gefürchtete Bogenschützen, Voodoo-Magie und Troll-Regeneration.",
    weaknesses  = "Feuer hemmt ihre Heilung; ihr Reich ist nur noch ein Schatten, die Stämme zersplittert.",
    danger      = "Als Stamm hoch: organisierte Waldtroll-Krieger mit jahrtausendealter Kriegstradition.",
    origin      = "Das Amani-Reich war das große Waldtroll-Imperium des Ostens, in den Trollkriegen gegen Hochelfen und Menschen zerschlagen.",
    history     = "Ihr Groll auf Quel'Thalas ist uralt; bis heute lauern Amani-Krieger in den Wäldern des Ostens.",
}
LEX.troll_mossflayer = {
    classification = "Aus dem Moosschinder-Stamm – Waldtrolle der Hinterlande (Familie: Trolle).",
    appearance  = "Düstere Waldtrolle mit dunkelgrüner Haut, von Verfall und dunklen Riten gezeichnet.",
    distribution= "Die östlichen Hinterlande, nahe den verfallenen Stätten an der Grenze zu den Pestländern.",
    behavior    = "Kannibalische, in Voodoo verstrickte Waldtrolle; viele sind der Nähe der Geißel verfallen.",
    strengths   = "Hinterhalt im Wald, Schattenjäger-Magie und kannibalische Rituale, die ihre Krieger stärken.",
    weaknesses  = "Feuer hemmt ihre Heilung; die Nähe zur Geißel hat den Stamm geschwächt und entzweit.",
    danger      = "Als Stamm mäßig bis hoch: im Wald und in Gruppen gefährlich, besonders ihre Schattenjäger.",
    origin      = "Ein Waldtroll-Stamm der Hinterlande, abgespalten vom alten Amani-Erbe.",
    history     = "Berüchtigt für Kannibalismus und dunkle Riten; manche Moosschinder enden selbst als Untote.",
}

LEX.gnoll_riverpaw = {
    classification = "Aus dem Flusspfoten-Rudel – Gnolle des Westens (Familie: Gnolle).",
    appearance  = "Hyänenartige Humanoide mit struppigem Fell, Lederfetzen und groben Waffen; ihr Zeichen ist die Pfote.",
    distribution= "Wald von Elwynn, Westfall und das Seenland – an Straßen, Lagern und Mühlen.",
    behavior    = "Organisierte Wegelagerer; sie überfallen Höfe und Reisende und paktieren in Westfall mit der Defias-Bruderschaft.",
    strengths   = "Zahl, Rudeltaktik und Schamanen, die ihre Krieger stärken.",
    weaknesses  = "Feige, sobald der Anführer fällt; einzeln leicht zu brechen.",
    danger      = "Als Rudel mäßig: für junge Helden die klassische erste Bewährung, in Überzahl aber ernst.",
    origin      = "Eines der ersten Gnoll-Rudel, dem Allianz-Helden im Königreich Sturmwind begegnen.",
    history     = "Ihre Allianz mit den Defias machte aus lästigen Räubern eine echte Plage Westfalls.",
}
LEX.gnoll_redridge = {
    classification = "Aus dem Rotkamm-Rudel – Gnolle des Rotkammgebirges (Familie: Gnolle).",
    appearance  = "Kräftige Gnolle mit rötlichem Fell, an die roten Felsen ihrer Heimat angepasst.",
    distribution= "Das Rotkammgebirge rund um Lakeshire und die Hänge des Sees.",
    behavior    = "Aggressive Plünderer, die Lakeshire bedrängen – oft Seite an Seite mit anderem Gesindel der Region.",
    strengths   = "Robuste Krieger, Rudelkampf und Heimvorteil in den Bergen.",
    weaknesses  = "Wenig Disziplin; ohne Alpha zerfällt das Rudel.",
    danger      = "Als Rudel mäßig: stetige Bedrohung für die Bauern und Soldaten von Lakeshire.",
    origin      = "Ein Gnoll-Rudel, das sich die roten Berge östlich von Elwynn zu eigen machte.",
    history     = "Teil der Dauerbelagerung Lakeshires, die viele Helden in ihren ersten Abenteuern kennenlernen.",
}
LEX.gnoll_mosshide = {
    classification = "Aus dem Moosfell-Rudel – Sumpfgnolle des Sumpflands (Familie: Gnolle).",
    appearance  = "Gnolle mit moosig-grünem, feuchtem Fell, an die Sümpfe angepasst.",
    distribution= "Das Sumpfland – Sümpfe, Ufer und feuchte Höhlen entlang der Küstenstraße.",
    behavior    = "Hinterhältige Sumpfräuber; sie lauern in Schilf und Morast und überfallen Reisende.",
    strengths   = "Tarnung im Sumpf, Rudeltaktik und zähe Naturverbundenheit.",
    weaknesses  = "Auf den Sumpf angewiesen; im offenen Gelände verlieren sie ihren Vorteil.",
    danger      = "Als Rudel mäßig: gefährlich im unübersichtlichen Morast, sonst beherrschbar.",
    origin      = "Ein an die Sümpfe des Sumpflands angepasstes Gnoll-Rudel.",
    history     = "Ihre Überfälle entlang der Menethil-Straße sind eine ständige Plage der Region.",
}
LEX.gnoll_shadowhide = {
    classification = "Aus dem Schattenfell-Rudel – dunkel gewandte Gnolle (Familie: Gnolle).",
    appearance  = "Gnolle mit dunklem Fell, gezeichnet von Schattenmagie; ihre Dunkelwirker tragen finstere Fetische.",
    distribution= "Höhlen und Schluchten des Rotkammgebirges, abseits der anderen Rudel.",
    behavior    = "Verdorbene Gnolle, die sich dunklen Mächten zuwandten; ihre Dunkelwirker und Meuchler sind gefürchtet.",
    strengths   = "Schattenmagie, Auftragsmörder und der Rückhalt finsterer Riten.",
    weaknesses  = "Klein an Zahl; bricht man ihre Dunkelwirker, verlieren sie ihre Kraft.",
    danger      = "Als Rudel mäßig bis hoch: ihre Magier und Meuchler machen sie gefährlicher als gewöhnliche Gnolle.",
    origin      = "Ein Gnoll-Rudel, das im Rotkammgebirge dunkler Magie verfiel.",
    history     = "Berüchtigt für ihre Dunkelwirker, die das Rudel mit Schatten- und Dämonenmagie stärken.",
}
LEX.quilboar_razormane = {
    classification = "Aus dem Klingenmähnen-Stamm – Quilboar des Brachlandes (Familie: Quilboar).",
    appearance  = "Aufrechte, eberartige Humanoide mit langen Stacheln und Knochenwaffen; ihre Schamanen tragen Geisterfetische.",
    distribution= "Das Brachland und die Dornenfeste – rund um ihre Pfähle, Brunnen und heiligen Dornen.",
    behavior    = "Aggressive, stammesgebundene Krieger; sie verteidigen ihre Brunnen und überfallen die Karawanen der Horde.",
    strengths   = "Stacheln, Schamanenmagie, Bestienmeister mit Ebern und schiere Stammeszahl.",
    weaknesses  = "Untereinander zerstritten; ohne Schamanen und Matriarchen verlieren sie Halt.",
    danger      = "Als Stamm hoch: organisierte Schamanen-Krieger, im Brachland eine ernste Macht.",
    origin      = "Die Quilboar stammen vom Halbgott Agamaggan ab; die Klingenmähnen sind einer ihrer mächtigsten Stämme.",
    history     = "Ihr Krieg gegen die Horde im Brachland und ihre heiligen Dornenfesten prägen die Region.",
}
LEX.quilboar_bristleback = {
    classification = "Aus dem Borstennacken-Stamm – Quilboar des Brachlandes (Familie: Quilboar).",
    appearance  = "Quilboar mit besonders dichtem Borstenkamm; Dornenwirker und Späher tragen grobe Knochenrüstung.",
    distribution= "Das südliche Brachland und Razorfen – um ihre Pfähle und Dornenbauten.",
    behavior    = "Räuberische Stammeskrieger; sie bekriegen Reisende und ringen mit den Klingenmähnen um die Dornenfesten.",
    strengths   = "Dornenwirker-Magie, Hinterhalt und zähe Stammesverbände.",
    weaknesses  = "Im Streit mit anderen Quilboar-Stämmen gebunden; einzeln beherrschbar.",
    danger      = "Als Stamm mäßig bis hoch: in ihren Dornenbauten und in Überzahl ernst.",
    origin      = "Ein Quilboar-Stamm aus der Linie Agamaggans, der sich das südliche Brachland nahm.",
    history     = "Ihr Name fällt jedem Brachland-Reisenden auf – die Borstennacken sind allgegenwärtig.",
}

LEX.human_syndicate = {
    classification = "Aus dem Syndikat – kriminelle Adelsfraktion von Alterac (Mensch).",
    appearance  = "Maskierte Schurken und Magier in dunkler Kleidung mit rotem Wappen – entmachtete Alterac-Adlige.",
    distribution= "Alteracgebirge, Vorgebirge des Hügellands und um Tarrens Mühle.",
    behavior    = "Ein Verbrechersyndikat aus gestürzten Adligen; sie rauben, morden und intrigieren um verlorene Macht.",
    strengths   = "Schurken, Magier und ein Netz aus Spionen und Auftragsmördern.",
    weaknesses  = "Söldnerisch und zerstritten; ohne Bezahlung bröckelt die Treue.",
    danger      = "Als Fraktion mäßig bis hoch: ihre Meuchler und Magier sind im Hügelland eine ständige Gefahr.",
    origin      = "Nach dem Fall Alteracs schlossen sich die verbliebenen Adligen zum Syndikat zusammen.",
    history     = "Verbündet mit Schwarzfels-Orks und anderem Gesindel kämpfen sie um die Rückkehr an die Macht.",
}
LEX.ogre_gordok = {
    classification = "Aus dem Gordok-Klan – herrschende Oger von Düsterbruch (Oger).",
    appearance  = "Mächtige ein- und zweiköpfige Oger in grober Rüstung; der stärkste aller Ogerklans.",
    distribution= "Düsterbruch (Dire Maul) in Feralas.",
    behavior    = "Sie herrschen über die anderen Klans nach dem Gesetz des Stärkeren – wer den König schlägt, wird selbst König.",
    strengths   = "Rohe Kraft, Zahl und Ogermagier; in Düsterbruch eine organisierte Macht.",
    weaknesses  = "Stumpf und hierarchisch; fällt der König, übernimmt der Sieger das Tor.",
    danger      = "Als Klan hoch: die Gordok beherrschen eine ganze Dungeon-Stadt.",
    origin      = "Die Gordok besetzten die Ruinen der alten Nachtelfenstadt Eldre'Thalas und machten sie zur Hochburg.",
    history     = "Wer den Gordok-König im Kampf bezwingt, darf sich selbst krönen – eine berüchtigte Düsterbruch-Tradition.",
}
LEX.murloc_bluegill = {
    classification = "Aus dem Blaukiemen-Stamm – Murlocs der Sümpfe (Familie: Murlocs).",
    appearance  = "Aufrecht watschelnde Fischwesen mit blauen Kiemen, großen Augen und Dreizack oder Netz.",
    distribution= "Das Sumpfland – an Tümpeln, Ufern und Ruinen.",
    behavior    = "Aggressive Uferräuber; sie überfallen in Rudeln und rufen mit gurgelndem Geschrei Verstärkung herbei.",
    strengths   = "Zahl, Amphibienleben und ihr Hilfegeschrei, das ganze Stämme alarmiert.",
    weaknesses  = "Einzeln schwach, an Wasser gebunden und leicht zu überrennen, wenn isoliert.",
    danger      = "Als Stamm mäßig: in Überzahl und nahe ihren Tümpeln lästig bis gefährlich.",
    origin      = "Einer der vielen Murloc-Stämme, deren Herkunft selbst Gelehrten ein Rätsel bleibt.",
    history     = "Berüchtigt dafür, dass ein einzelner Murloc mit seinem Geschrei den halben Sumpf herbeiruft.",
}

-- Eigene Skizzen (aus WoW-Pack-Art zu Sepia-Tafeln verarbeitet) statt geteilter Familien-Tafel
local TEXB = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\"
local OWNTEX = { troll_hakkari=1, troll_gurubashi=1, troll_bloodscalp=1, troll_skullsplitter=1,
  troll_sandfury=1, troll_frostmane=1, troll_amani=1, troll_mossflayer=1,
  gnoll_riverpaw=1, gnoll_redridge=1, gnoll_mosshide=1, gnoll_shadowhide=1,
  quilboar_razormane=1, quilboar_bristleback=1, ogre_gordok=1, murloc_bluegill=1, human_syndicate=1 }
for _,e in ipairs(FACTIONS) do if OWNTEX[e.key] then e.tex = TEXB .. e.key end end

-- VORNE einfügen (umgekehrte Reihenfolge -> Originalreihenfolge ganz vorn),
-- damit Stammes-Keywords vor der generischen "Troll"-Familie matchen.
for i = #FACTIONS, 1, -1 do
    table.insert(ns.BESTIARY, 1, FACTIONS[i])
end
ns._bestIndex = nil
