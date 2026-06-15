-- LA_Bestiary_Named.lua  (NEU in v0.43 – Bio-Welle 1)
-- Berühmte BENANNTE Einzelwesen (Zonen-Rares + Weltbosse + restliche Dungeon-Endbosse)
-- mit EIGENER, recherchierter 3-Stufen-Lore statt Familienbrei. Jede taucht an EINER
-- Stelle auf und hat ihre eigene Geschichte. Sie teilen sich die Skizze ihrer Familie,
-- werden aber – wie Bosse/Fraktionen – VORNE in ns.BESTIARY eingefügt, damit ihr
-- Eigenname vor der generischen Familie matcht.

local ADDON, ns = ...
if not ns or type(ns.BESTIARY) ~= "table" then return end
local TEX = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\"

local NAMED = {
    { key="named_morladim", name="Mor'Ladim", latin="Rare · Düsterwald", family="Untoter (Rabenhügel)", tex=TEX.."named_morladim",
      match={ names={ "Ladim" } } },
    { key="named_eliza", name="Eliza", latin="Rare-Elite · Düsterwald", family="Untote (Rabenhügel)", tex=TEX.."named_eliza",
      match={ names={ "Eliza" } } },
    { key="boss_kazzak", name="Lord Kazzak", latin="Weltboss · Verwüstete Lande", family="Dämon (Brennende Legion)", tex=TEX.."boss_kazzak",
      match={ names={ "Kazzak" } } },
    { key="boss_azuregos", name="Azuregos", latin="Weltboss · Azshara", family="Drachkin (Blauer Schwarm)", tex=TEX.."boss_azuregos",
      match={ names={ "Azuregos" } } },
    { key="boss_ysondre", name="Ysondre", latin="Weltboss · Feralas", family="Drachkin (Grüner Albtraum)", tex=TEX.."boss_ysondre",
      match={ names={ "Ysondre" } } },
    { key="boss_lethon", name="Lethon", latin="Weltboss · Hinterland", family="Drachkin (Grüner Albtraum)", tex=TEX.."boss_lethon",
      match={ names={ "Lethon" } } },
    { key="boss_emeriss", name="Emeriss", latin="Weltboss · Düsterwald", family="Drachkin (Grüner Albtraum)", tex=TEX.."boss_emeriss",
      match={ names={ "Emeriss" } } },
    { key="boss_taerar", name="Taerar", latin="Weltboss · Eschental", family="Drachkin (Grüner Albtraum)", tex=TEX.."boss_taerar",
      match={ names={ "Taerar" } } },
    { key="boss_arugal", name="Erzmagier Arugal", latin="Endboss · Burg Schattenfang", family="Boss (Mensch · Magier)", tex=TEX.."boss_arugal",
      match={ names={ "Arugal" } } },
    { key="boss_wyrmthalak", name="Oberanführer Wyrmthalak", latin="Endboss · Untere Schwarzfelsspitze", family="Boss (Drachkin · Drakonid)", tex=TEX.."boss_wyrmthalak",
      match={ names={ "Wyrmthalak" } } },
    { key="boss_archaedas", name="Archaedas", latin="Endboss · Uldaman", family="Boss (Riese · Titanenwächter)", tex=TEX.."boss_archaedas",
      match={ names={ "Archaedas" } } },
}

ns.BESTIARY_LEX = ns.BESTIARY_LEX or {}
local LEX = ns.BESTIARY_LEX

LEX.named_morladim = {
    classification = "Ruheloser Untoter des Rabenhügels (Familie: Untote) – zu Lebzeiten ein Mensch.",
    appearance  = "Hochgewachsenes Skelett in den Resten einer Ritterrüstung, ein schweres Schwert in knochiger Faust.",
    distribution= "Allein auf dem Rabenhügel-Friedhof in Düsterwald – nirgends sonst.",
    behavior    = "Wandelt rastlos zwischen den Gräbern und greift jedes Lebewesen an, ohne Freund von Feind zu trennen.",
    strengths   = "Untote Zähigkeit, ein wuchtiger Hieb und die blinde Wut eines Verfluchten.",
    weaknesses  = "Ziellos und stur; heiliges Licht trifft ihn hart.",
    danger      = "Hoch für sein Gebiet: ein Elite-Schrecken, der manchen Düsterwald-Reisenden überrascht.",
    origin      = "Einst Morgan Ladimore, ein Paladin Sturmwinds – heimgekehrt aus dem Krieg, die Familie tot, der Verstand zerbrochen.",
    history     = "Gram und dunkle Magie machten aus dem trauernden Vater den Mor'Ladim, der seine eigene Tochter nicht mehr erkennt.",
}
LEX.named_eliza = {
    classification = "Untote Braut des Rabenhügels (Familie: Untote) – aus Gram und Magie erweckt.",
    appearance  = "Eine bleiche Frau im verfallenen Brautkleid, stets von untoten Dienern umringt.",
    distribution= "Ein einsames Grab nahe Rabenhügel in Düsterwald.",
    behavior    = "Ruht in ihrem Grab, bis Lebende es wagen, sie zu wecken – dann erhebt sie sich mit ihren Häschern.",
    strengths   = "Schattenmagie und ihre allgegenwärtigen untoten Diener.",
    weaknesses  = "An ihr Grab gebunden; ohne ihre Diener verwundbar.",
    danger      = "Hoch: ein optionaler Elite-Schrecken Düsterwalds für mutige Gruppen.",
    origin      = "Eine tragische Gestalt, die der Verfall Düsterwalds aus dem Tod zurückriss.",
    history     = "Grab und Ruf der untoten Braut gehören zum Schauer-Mythos des Düsterwalds.",
}
LEX.boss_kazzak = {
    classification = "Weltboss der Verwüsteten Lande – Lord der Brennenden Legion (Dämon).",
    appearance  = "Gewaltiger gehörnter Dämonenlord mit feuriger Klinge, hünenhaft und rußschwarz.",
    distribution= "Die Verwüsteten Lande – die Schändung (Tainted Scar) im Südwesten.",
    behavior    = "Terrorisiert die Verwüsteten Lande als Vorhut der Legion, ruft Höllenbestien und nährt sich an der Lebenskraft Gefallener.",
    strengths   = "Dämonische Macht, Schattenmagie und das Aufsaugen von Seelen, das ihn im Kampf stärkt.",
    weaknesses   = "Nur einer geschlossenen Schlachtgruppe gewachsen; sein Hochmut ist seine Blöße.",
    danger      = "Extrem: ein Weltboss, der ganze Schlachtzüge fordert.",
    origin      = "Lord Kazzak führt die Reste der Legion in den Verwüsteten Landen; später öffnet er mit einem Relikt das Dunkle Portal erneut und zieht nach Außerland.",
    history     = "Sein Name fällt jedem, der die Verwüsteten Lande durchquert – wenige stellen sich ihm.",
}
LEX.boss_azuregos = {
    classification = "Weltboss von Azshara – Wächter des blauen Drachenschwarms (Drachkin).",
    appearance  = "Ein gewaltiger blauer Drache, schimmernd wie Eis und Arkanglanz.",
    distribution= "Die Küsten und Hügel von Azshara.",
    behavior    = "Hütet die arkanen Geheimnisse des Aspekts Malygos und duldet keine Sterblichen, die zu tief graben.",
    strengths   = "Arkan- und Frostmagie, Drachengröße und ein Bann, der Flüchtende einholt.",
    weaknesses  = "Einzelgänger ohne Schwarm; nur als Weltboss-Gruppe zu bezwingen.",
    danger      = "Extrem: einer der ersten Weltbosse Azeroths.",
    origin      = "Von Malygos eingesetzt, die arkanen Energien der Welt zu überwachen.",
    history     = "Seine Beute ist legendär – ihn zu stellen schweißt eine ganze Gemeinschaft zusammen.",
}
LEX.boss_ysondre = {
    classification = "Weltboss – grüner Drache des Smaragdgrünen Albtraums (Drachkin).",
    appearance  = "Eine kranke grüne Drachin, von Albtraum-Ranken und Verderbnis zerfressen.",
    distribution= "Streift durch Feralas und taucht unangekündigt auf.",
    behavior    = "Wirkt Schlaf- und Albtraummagie und reißt Sterbliche mit in den Wachalbtraum.",
    strengths   = "Natur- und Schattenmagie, Drachenkraft und beschworene Albtraum-Schemen.",
    weaknesses  = "Vom Albtraum getrieben statt klar geführt; eine Schlachtgruppe kann sie brechen.",
    danger      = "Extrem: ein roamender Weltboss, der ganze Zonen in Aufruhr versetzt.",
    origin      = "Einst eine Leutnantin des grünen Aspekts Ysera, vom Smaragdgrünen Albtraum verdorben.",
    history     = "Eine der vier Albtraum-Drachen, die aus dem Smaragdgrünen Traum in die wache Welt brachen.",
}
LEX.boss_lethon = {
    classification = "Weltboss – grüner Drache des Smaragdgrünen Albtraums (Drachkin).",
    appearance  = "Ein verdorbener grüner Drache, dessen Schatten die Lebenskraft seiner Gegner abzieht.",
    distribution= "Streift durch das Hinterland und taucht unangekündigt auf.",
    behavior    = "Saugt mit Schattenkraft Leben ab und ruft Schemen aus dem Geist seiner Opfer.",
    strengths   = "Schattenmagie, Lebensentzug und Drachengröße.",
    weaknesses  = "Vom Albtraum gezeichnet; massierter Druck zwingt ihn nieder.",
    danger      = "Extrem: ein roamender Weltboss.",
    origin      = "Ein Leutnant Yseras, vom Albtraum verdorben.",
    history     = "Einer der vier Albtraum-Drachen, die den Schlaf des grünen Schwarms in Schrecken verkehrten.",
}
LEX.boss_emeriss = {
    classification = "Weltboss – grüner Drache des Smaragdgrünen Albtraums (Drachkin).",
    appearance  = "Ein faulender grüner Drache, von dem Verwesung und giftiger Nebel ausgehen.",
    distribution= "Streift durch Düsterwald und taucht unangekündigt auf.",
    behavior    = "Verbreitet Fäulnis und Seuche; sein bloßes Erscheinen vergiftet das Land.",
    strengths   = "Gift- und Seuchenmagie, Drachenkraft und verrottende Wolken.",
    weaknesses  = "Krank und vom Albtraum zerfressen; eine starke Gruppe kann ihn erlegen.",
    danger      = "Extrem: ein roamender Weltboss.",
    origin      = "Ein Leutnant Yseras, vom Albtraum verdorben.",
    history     = "Einer der vier Albtraum-Drachen aus dem Smaragdgrünen Traum.",
}
LEX.boss_taerar = {
    classification = "Weltboss – grüner Drache des Smaragdgrünen Albtraums (Drachkin).",
    appearance  = "Ein zerrissener grüner Drache, der sich in Schatten-Abbilder seiner selbst aufspaltet.",
    distribution= "Streift durch das Eschental und taucht unangekündigt auf.",
    behavior    = "Spaltet sich in Schemen auf und versetzt seine Gegner in albtraumhafte Furcht.",
    strengths   = "Albtraummagie, Furcht und seine aufgespaltenen Schatten-Abbilder.",
    weaknesses  = "Im aufgespaltenen Zustand verwundbar; gemeinsam niederzuringen.",
    danger      = "Extrem: ein roamender Weltboss.",
    origin      = "Ein Leutnant Yseras, vom Albtraum verdorben.",
    history     = "Einer der vier Albtraum-Drachen, die aus dem Traum in die wache Welt einbrachen.",
}
LEX.boss_arugal = {
    classification = "Endboss von Burg Schattenfang – wahnsinniger Erzmagier (Mensch).",
    appearance  = "Hagerer Magier in zerfetzter Robe, von Wahnsinn und Schattenmagie gezeichnet.",
    distribution= "Burg Schattenfang hoch über dem Silberwald.",
    behavior    = "Beschwört und befehligt die Worgen, die er einst rief; teleportiert und schleudert Schattenblitze.",
    strengths   = "Schattenmagie, Worgen-Diener und teleportierende Flucht.",
    weaknesses  = "Wahnsinnig und allein an der Spitze seiner Festung; sein Tod befreit den Silberwald ein Stück.",
    danger      = "Sehr hoch: Endboss von Burg Schattenfang.",
    origin      = "Arugal rief die Worgen aus einer anderen Welt herbei – die Bestien wandten sich gegen alle.",
    history     = "Sein Frevel brachte die Worgen-Plage über den Silberwald; sein Geist spukt bis heute.",
}
LEX.boss_wyrmthalak = {
    classification = "Endboss der Unteren Schwarzfelsspitze – drakonischer Heerführer (Drachkin).",
    appearance  = "Mächtiger Drakonid in schwarzer Rüstung, halb Drache halb Krieger.",
    distribution= "Die Untere Schwarzfelsspitze (LBRS) im Schwarzfels.",
    behavior    = "Befehligt die Schwarzfels-Drakonier; speit Feuer und ruft seine Leibgarde.",
    strengths   = "Feueratem, drakonische Wucht und seine Wachen.",
    weaknesses  = "Massierte Gruppe und Feuerschutz brechen ihn.",
    danger      = "Sehr hoch: Endboss der Unteren Schwarzfelsspitze.",
    origin      = "Wyrmthalak führt die Reste von Nefarians Brut in der Unteren Schwarzfelsspitze.",
    history     = "Ein Statthalter des schwarzen Schwarms im Herzen des Schwarzfels.",
}
LEX.boss_archaedas = {
    classification = "Endboss von Uldaman – titanischer Wächter-Koloss (Riese).",
    appearance  = "Gewaltiger steinerner Titanenwächter, erwacht aus uralter Starre.",
    distribution= "Die titanische Ausgrabungsstätte Uldaman.",
    behavior    = "Erwacht, wenn Eindringlinge das Erbe der Titanen stören, und erweckt steinerne Wächter um sich.",
    strengths   = "Steinhaut, erweckte Wächter und ein erderschütternder Schlag.",
    weaknesses  = "Träge; zwischen seinen Erweckungen verwundbar.",
    danger      = "Sehr hoch: Endboss von Uldaman, Hüter eines Titanen-Erbes.",
    origin      = "Von den Titanen geschaffen, um Uldaman und seine Geheimnisse zu bewachen.",
    history     = "Er schläft, bis Sterbliche zu tief graben – dann erhebt sich der Koloss.",
}

for i = #NAMED, 1, -1 do table.insert(ns.BESTIARY, 1, NAMED[i]) end
ns._bestIndex = nil
