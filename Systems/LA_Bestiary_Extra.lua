-- LA_Bestiary_Extra.lua  (NEU in v0.30)
-- Additive Erweiterung des kuratierten Bestiarium-Satzes. Laedt NACH
-- LA_Bestiary.lua (siehe .toc) und haengt weitere Gattungen an ns.BESTIARY
-- sowie deren Chronik-Wissen an ns.BESTIARY_STUDY. Bewusst als EIGENE Datei,
-- damit die grosse LA_Bestiary.lua unangetastet bleibt (robust + reversibel:
-- Datei + .toc-Zeile entfernen genuegt).
--
-- SKIZZEN: bis eine eigene <key>.tga existiert, zeigt der Eintrag die
-- "Unbekannt"-Tafel (unknown). Sketch ergaenzen -> in der jeweiligen Zeile
-- die tex von "...\\unknown" auf "...\\<key>" umstellen.

local ADDON, ns = ...
if not ns or type(ns.BESTIARY) ~= "table" then return end  -- nur wenn Basis geladen

local TEX = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\"

local EXTRA = {
    {
        key = "krokilisk", name = "Krokilisk", latin = "Crocodylus Paludis",
        family = "Reptil (Bestie)", tex = TEX .. "krokilisk",
        match = { names = { "Krokilisk", "Crocolisk", "Krokodil", "Saurzahn", "Sumpfschrecken" } },
        lore = "Ein gepanzerter Lauerjaeger der Suempfe und Kuesten. Reglos wie ein "
            .. "morscher Stamm, bis das Wasser sich teilt und die Kiefer zuschnappen. "
            .. "Wer am Ufer rastet, rastet selten lange.",
        attrs = {
            { "Typ", "Reptil (Bestie)" },
            { "Gefahr", "Maessig - hoch aus dem Wasser" },
            { "Lebensraum", "Suempfe, Flussufer, Kuesten" },
            { "Verhalten", "Lauerjaeger, traege an Land" },
            { "Achtung", "Bisskraft bricht Knochen" },
        },
    },
    {
        key = "basilisk", name = "Basilisk", latin = "Basiliscus Petrificans",
        family = "Reptil (Bestie)", tex = TEX .. "basilisk",
        match = { names = { "Basilisk", "Steinblick", "Versteiner" } },
        lore = "Eine sechsbeinige Echse mit kristallenem Kamm und kaltem, stechendem "
            .. "Blick. Sagen sprechen davon, dass dieser Blick Fleisch zu Stein erstarren "
            .. "laesst - und mancher Felsbrocken am Wegrand war einst ein Reisender.",
        attrs = {
            { "Typ", "Reptil (Bestie)" },
            { "Gefahr", "Hoch" },
            { "Lebensraum", "Oedland, Felssteppen, Hoehlen" },
            { "Verhalten", "Einzelgaenger, reizbar" },
            { "Achtung", "Versteinernder Blick" },
        },
    },
    {
        key = "kodo", name = "Kodo", latin = "Bestia Cornuta Magna",
        family = "Bestie (Reptil)", tex = TEX .. "kodo",
        match = { names = { "Kodo", "Bockhorn", "Hornkopf" } },
        lore = "Ein wandelnder Berg mit Hornkamm und gepanzertem Schaedel. Traege und "
            .. "gutmuetig, solange man die Herde in Ruhe laesst - doch ein gereizter "
            .. "Bulle walzt nieder, was sich ihm in den Weg stellt.",
        attrs = {
            { "Typ", "Bestie (Reptil)" },
            { "Gefahr", "Gering - hoch im Ansturm" },
            { "Lebensraum", "Steppen, Mulgore, Tausend Nadeln" },
            { "Verhalten", "Herdentier, traege" },
            { "Achtung", "Ein Ansturm walzt alles nieder" },
        },
    },
    {
        key = "scorpid", name = "Skorpid", latin = "Scorpio Desertus",
        family = "Wildtier (Gliederfüßer)", tex = TEX .. "scorpid",
        match = { names = { "Skorpid", "Scorpid", "Skorpion", "Stachelschwanz", "Giftzwicker" } },
        lore = "Gepanzert, scherenbewehrt und mit einem Schwanz voll Gift. Es jagt im "
            .. "heissen Sand und unter Steinen, wo der Stich kommt, bevor man die Schere "
            .. "sieht. Die Wueste verzeiht Unachtsamkeit nicht.",
        attrs = {
            { "Typ", "Wildtier (Gliederfüßer)" },
            { "Gefahr", "Maessig" },
            { "Lebensraum", "Wuesten, Durotar, Tanaris, Silithus" },
            { "Verhalten", "Lauerjaeger, naechtlich" },
            { "Achtung", "Gift schwaecht ueber Zeit" },
        },
    },
    {
        key = "centaur", name = "Zentaur", latin = "Hippanthropus Barbarus",
        family = "Humanoid", tex = TEX .. "centaur",
        match = { names = { "Zentaur", "Centaur", "Galak", "Kolkar", "Maraudon", "Magram", "Gelkis" } },
        lore = "Halb Mensch, halb Schlachtross, ganz Zorn. Die Zentauren ziehen in "
            .. "raeuberischen Sippen durch die Steppe und hassen alles Sesshafte. Ihre "
            .. "Speere kennen weder Gnade noch Frieden.",
        attrs = {
            { "Typ", "Humanoid" },
            { "Gefahr", "Hoch" },
            { "Lebensraum", "Steppen, Desolace, Tausend Nadeln" },
            { "Verhalten", "Nomadische Raeuber, Sippen" },
            { "Achtung", "Greifen in Ueberzahl an" },
        },
    },
    {
        key = "quilboar", name = "Schweinsork", latin = "Sus Spinosus Bellator",
        family = "Humanoid", tex = TEX .. "quilboar",
        match = { names = { "Stacheleber", "Klingenmähne", "Borstennacken", "Borstenhaut", "Quilboar", "Razormane", "Bristleback" } },
        lore = "Bestachelte Schweinskrieger, jaehzornig und tief im Aberglauben verwurzelt. "
            .. "Sie beten zu einem dornigen Eber-Gott und verteidigen ihre Dornenbaue mit "
            .. "fanatischer Wut. Wer ihren Boden betritt, ist ihr Feind.",
        attrs = {
            { "Typ", "Humanoid" },
            { "Gefahr", "Maessig - hoch im Bau" },
            { "Lebensraum", "Brachland, Dornenbaue, Mulgore" },
            { "Verhalten", "Stammeskrieger, fanatisch" },
            { "Achtung", "Verteidigen ihren Bau bis zuletzt" },
        },
    },
    {
        key = "furbolg", name = "Furbolg", latin = "Ursus Sapiens",
        family = "Humanoid (Baer)", tex = TEX .. "furbolg",
        match = { names = { "Furbolg" } },
        lore = "Ein baerenartiges Volk der Waelder, eigentlich friedlich und naturverbunden. "
            .. "Doch viele Staemme sind dem Wahnsinn oder der Verderbnis verfallen und greifen "
            .. "nun jeden an, der ihren Hainen zu nahe kommt.",
        attrs = {
            { "Typ", "Humanoid (Baer)" },
            { "Gefahr", "Maessig" },
            { "Lebensraum", "Waelder, Eschental, Felwald, Teldrassil" },
            { "Verhalten", "Stammesvolk, oft verdorben" },
            { "Achtung", "Roher Nahkampf, in Sippen" },
        },
    },
    {
        key = "yeti", name = "Yeti", latin = "Gigas Nivalis",
        family = "Humanoid (Wildmensch)", tex = TEX .. "yeti",
        match = { names = { "Yeti", "Wendigo", "Schneetreter", "Frostwolle" } },
        lore = "Ein zottiger Huene aus den kalten Hoehen, dem Frost und Klingen wenig anhaben. "
            .. "Langsam im Zorn, aber furchtbar, wenn er erst einmal zuschlaegt. Sein Bruellen "
            .. "hallt von den Gipfeln, lange bevor man ihn sieht.",
        attrs = {
            { "Typ", "Humanoid (Wildmensch)" },
            { "Gefahr", "Hoch" },
            { "Lebensraum", "Berge, Hillsbrad, Alterac, Feralas" },
            { "Verhalten", "Einzelgaenger, territorial" },
            { "Achtung", "Dickes Fell daempft Treffer" },
        },
    },
    {
        key = "elemental", name = "Elementar", latin = "Spiritus Elementaris",
        family = "Elementar", tex = TEX .. "elemental",
        match = { names = { "Elementar", "Elemental", "Geysir", "Lavabrocken", "Windwisp" } },
        lore = "Rohe Naturgewalt, in Gestalt gegossen - Feuer, Wasser, Erde oder Wind, vom "
            .. "Willen einer fremden Macht zusammengehalten. Es kennt kein Schmerz und keine "
            .. "Furcht, nur den Auftrag, der es band.",
        attrs = {
            { "Typ", "Elementar" },
            { "Gefahr", "Hoch" },
            { "Lebensraum", "Wo die Elemente toben - ueberall" },
            { "Verhalten", "Gebunden, willenlos" },
            { "Achtung", "Elementarschaden, kein Bluten" },
        },
    },
    {
        key = "ooze", name = "Schlamm", latin = "Gelatina Vorax",
        family = "Schlamm (Ooze)", tex = TEX .. "ooze",
        match = { names = { "Schlamm", "Schlick", "Ooze", "Schleim", "Kriechschlamm", "Gallerte" } },
        lore = "Eine kriechende Masse aus Saeure und Hunger, ohne Augen und ohne Gnade. Sie "
            .. "loest auf, was sie beruehrt, und teilt sich, wenn man sie zerschlaegt. Metall "
            .. "und Fleisch sind ihr einerlei.",
        attrs = {
            { "Typ", "Schlamm (Ooze)" },
            { "Gefahr", "Maessig" },
            { "Lebensraum", "Hoehlen, Sumpf, Un'Goro, Maraudon" },
            { "Verhalten", "Traege, frisst alles" },
            { "Achtung", "Saeure zersetzt Ausruestung" },
        },
    },
}

local STUDY = {
    krokilisk = {
        "Krokilisken liegen stundenlang reglos auf der Lauer und stossen erst zu, wenn die Beute am Ufer den Abstand unterschaetzt. Ihr Panzer steckt manchen Hieb weg, der einen Menschen faellen wuerde.",
        "An den Kuesten von Westfall bis ins Sumpfland gehoeren sie zum Bild der Wildnis. Jaeger schaetzen ihre dicke Haut - aus Krokiliskenleder wird zaehes, wetterfestes Ruestzeug gegerbt.",
        "In den Tiefen der Suempfe wachsen einzelne Bullen zu gewaltiger Groesse heran. Solch ein uralter Krokilisk verteidigt sein Revier gegen alles - selbst gegen ganze Abenteurergruppen.",
    },
    basilisk = {
        "Der versteinernde Blick des Basilisken ist mehr als Aberglaube: Wer ihm zu lange ins Auge sieht, fuehlt die Glieder schwer und kalt werden. Erfahrene Jaeger meiden den direkten Blickkontakt.",
        "Basilisken sammeln sich gern in den Felssteppen von Arathi und im Oedland. Ihre kristallenen Kaemme deuten auf eine alte Verbindung zu elementarer Erdmagie hin.",
        "Magier streiten, ob die Versteinerung ein Gift, ein Zauber oder beides ist. Sicher ist: In manchen Hoehlen stehen Statuen, die keine Bildhauerhand je geschaffen hat.",
    },
    kodo = {
        "Kodos sind die Lasttiere der Tauren und der Horde - geduldig, treu und stark genug, ganze Karawanen durch die Steppe zu ziehen. Ein gut behandelter Kodo dient ein Leben lang.",
        "In Desolace liegen die Kodo-Friedhoefe, zu denen alte Tiere zum Sterben ziehen. Geisterwandler und Pluenderer streiten um die Knochen und die Magie, die ihnen nachgesagt wird.",
        "Kodo-Reiter der Horde reiten die groessten Bullen in die Schlacht. Ihr Trommeln und Bruellen kann ganze Schlachtreihen erzittern lassen - ein lebender Rammbock aus Horn und Muskel.",
    },
    scorpid = {
        "Skorpide jagen vor allem nachts und vergraben sich tagsueber im Sand. Ihr Stich traegt ein laehmendes Gift, das die Beute schwaecht, lange bevor die Scheren zupacken.",
        "In Tanaris und Silithus wachsen sie zu erschreckender Groesse. Wo viele Skorpide hausen, ist oft auch eine Brutmutter nicht weit - und mit ihr ein ganzes Nest.",
        "Manche Gelehrte sehen eine Verwandtschaft zwischen den Wuesten-Skorpiden und den Silithiden von Ahn'Qiraj. Beide gedeihen dort, wo das Leben sonst laengst aufgegeben hat.",
    },
    centaur = {
        "Zentauren leben in Khanaten - kriegerischen Sippen wie den Galak, Kolkar oder Magram -, die einander ebenso bekriegen wie alle Fremden. Frieden ist ihnen ein Fremdwort.",
        "Die Tauren sehen in den Zentauren ihren ewigen Erzfeind. Seit Generationen kaempfen beide Voelker um dieselben Weidegruende der zentralen Steppen Kalimdors.",
        "Der Sage nach entstammen die Zentauren dem verfluchten Bund von Zaetar, dem Sohn des Halbgottes Cenarius, und der Erddrachin Theradras. Aus Verrat geboren, blieb der Verrat ihr Wesen.",
    },
    quilboar = {
        "Schweinsorks verehren Agamaggan, den uralten Eber-Halbgott, dessen Dornen einst aus seinem Blut sprossen. Ihre Dornenbaue sind diesem Glauben nachempfunden.",
        "Staemme wie die Borstennacken und die Klingenmähnen hausen in Razorfen - einem riesigen Dornengeflecht im Brachland. Charlga Klingenflanke, eine Matriarchin, herrscht dort mit dunkler Magie.",
        "Hinter ihrem Aberglauben steckt echte Schamanenmacht. Ihre Seher rufen Naturgeister an und verfluchen Eindringlinge - die Stacheln sind nur die offensichtlichste ihrer Waffen.",
    },
    furbolg = {
        "Furbolgs waren einst ein weises, friedliches Volk, das in Eintracht mit dem Wald lebte. Viele Staemme sind heute vom Wahnsinn oder von der Verderbnis der Legion zerruettet.",
        "Der Stamm der Tiefenholz im Eschental gilt als verloren, doch die Zeitfaenge bewachen bis heute den Tunnel zwischen Eschental und Winterquell - misstrauisch, aber nicht boese.",
        "Wer sich das Vertrauen eines unverdorbenen Furbolg-Stammes erarbeitet, gewinnt einen treuen Verbuendeten. Ihre Schamanen hueten altes Wissen ueber die wilden Geister Kalimdors.",
    },
    yeti = {
        "Yetis tragen ein Fell so dick, dass Pfeile darin steckenbleiben und Klingen abgleiten. In der Kaelte der Hoehen sind sie in ihrem Element, traege Riesen mit furchtbarer Schlagkraft.",
        "Von Hillsbrad ueber Alterac bis nach Feralas trifft man auf ihre Spuren. Pelzjaeger riskieren viel fuer ihr Fell - mancher kehrt von dieser Jagd nie zurueck.",
        "Aelteste Erzaehlungen sprechen von Wendigos - uralten, schlaueren Yetis, die ihre Reviere mit fast menschlicher List verteidigen. Ob Tier oder mehr, weiss niemand sicher.",
    },
    elemental = {
        "Elementare sind keine Tiere, sondern Splitter der Elementarebenen, in Azeroths Welt gezwungen. Schamanen bitten sie um Beistand; Magier zwingen sie mit Bann und Formel.",
        "Jedes Element folgt einem fernen Herrn: das Feuer Ragnaros, die Erde Therazane, das Wasser Neptulon, der Wind Al'Akir. Ein freier Elementar ist selten - und meist ein Zeichen, dass ein Band zerbrach.",
        "Wo das Gleichgewicht der Elemente gestoert wird, brechen sie zornig hervor. Die Wirbel von Silithus und die Feuer der Brennenden Steppe zeugen davon, was geschieht, wenn die Erde selbst erwacht.",
    },
    ooze = {
        "Oozes verdauen ihre Beute von aussen - ihre Saeure zersetzt Leder, Stahl und Fleisch gleichermassen. Zerschlaegt man sie, teilt sich die Masse oft nur in kleinere, ebenso hungrige Klumpen.",
        "Viele Oozes entstehen dort, wo Magie oder Faeulnis das Land vergiftet haben: in Maraudon, den Suempfen von Tanaris und den verseuchten Winkeln Azeroths.",
        "In Un'Goro und tiefer Wildnis kriechen Oozes von gewaltiger Groesse. Manche scheinen primitive Absichten zu zeigen - ein verstoerender Gedanke fuer etwas, das nur aus Hunger zu bestehen scheint.",
    },
}

for _, e in ipairs(EXTRA) do
    ns.BESTIARY[#ns.BESTIARY + 1] = e
end

ns.BESTIARY_STUDY = ns.BESTIARY_STUDY or {}
for k, v in pairs(STUDY) do
    ns.BESTIARY_STUDY[k] = v
end

-- Falls die Basis-Datei den Namens-Index bereits gecached hat, verwerfen,
-- damit er die neuen Gattungen mit aufnimmt.
ns._bestIndex = nil

----------------------------------------------------------------------
-- ZWEITE WELLE: 14 weitere Gattungen (eigene Sepia-Skizzen vorhanden).
----------------------------------------------------------------------
local EXTRA2 = {
    {
        key = "cat", name = "Raubkatze", latin = "Felis Predator",
        family = "Wildtier (Säuger)", tex = TEX .. "cat",
        match = { names = { "Panther", "Dschungeltiger", "Säbelzahntiger", "Löwe", "Säbelzahn", "Säbler", "Puma", "Raubkatze", "Steppenlöwe", "Berglöwe", "Wildkatze", "Jaguar" } },
        lore = "Geschmeidiger Jäger mit lautlosem Pfotentritt. Pirscht sich an, bis der Sprung sicher ist - dann hilft kein Weglaufen mehr.",
        attrs = {
            { "Typ", "Wildtier (Säuger)" }, { "Gefahr", "Mäßig" },
            { "Lebensraum", "Wälder, Steppen, Dschungel" },
            { "Verhalten", "Einzeljäger, lauernd" }, { "Achtung", "Springt aus dem Hinterhalt" },
        },
    },
    {
        key = "serpent", name = "Schlange", latin = "Serpens Venenata",
        family = "Wildtier (Reptil)", tex = TEX .. "serpent",
        match = { names = { "Schlange", "Viper", "Natter", "Kobra", "Python", "Würger", "Lindwurm" } },
        lore = "Lautlos im Gras, schnell im Zustoßen. Manche würgen, viele beißen - und ihr Gift wirkt, lange nachdem die Schlange weg ist.",
        attrs = {
            { "Typ", "Wildtier (Reptil)" }, { "Gefahr", "Gering - Gift mäßig" },
            { "Lebensraum", "Sümpfe, Dschungel, Höhlen" },
            { "Verhalten", "Lauert, beißt" }, { "Achtung", "Gift wirkt nach" },
        },
    },
    {
        key = "turtle", name = "Schildkröte", latin = "Testudo Gigantea",
        family = "Wildtier (Reptil)", tex = TEX .. "turtle",
        match = { names = { "Schildkröte", "Panzerrücken", "Schnappschildkröte", "Schnapper" } },
        lore = "Gemächlich, gepanzert, geduldig. Ihr Rückenpanzer steckt weg, was andere fällt - wer es eilig hat, beißt sich daran die Zähne aus.",
        attrs = {
            { "Typ", "Wildtier (Reptil)" }, { "Gefahr", "Gering" },
            { "Lebensraum", "Seen, Küsten, Sümpfe" },
            { "Verhalten", "Friedlich, zäh" }, { "Achtung", "Panzer dämpft Treffer" },
        },
    },
    {
        key = "hyena", name = "Hyäne", latin = "Hyaena Ridens",
        family = "Wildtier (Säuger)", tex = TEX .. "hyena",
        match = { names = { "Hyäne", "Tüpfelhyäne", "Fleckenhyäne" } },
        lore = "Lacht im Rudel, jagt in der Meute. Allein feige, in der Mehrzahl dreist genug, einem die Beute - oder das Bein - streitig zu machen.",
        attrs = {
            { "Typ", "Wildtier (Säuger)" }, { "Gefahr", "Mäßig im Rudel" },
            { "Lebensraum", "Steppen, Brachland, Wüste" },
            { "Verhalten", "Rudel, Aasfresser" }, { "Achtung", "Selten allein" },
        },
    },
    {
        key = "gorilla", name = "Gorilla", latin = "Gorilla Pugnax",
        family = "Wildtier (Säuger)", tex = TEX .. "gorilla",
        match = { names = { "Gorilla", "Riesenaffe", "Schimpanse" } },
        lore = "Eine Wand aus Muskeln und Fell, die trommelnd warnt, bevor sie zuschlägt. Wer die Warnung ignoriert, lernt sie auf die harte Tour.",
        attrs = {
            { "Typ", "Wildtier (Säuger)" }, { "Gefahr", "Hoch" },
            { "Lebensraum", "Dschungel, Un'Goro, Schlingendorntal" },
            { "Verhalten", "Territorial, im Trupp" }, { "Achtung", "Schläge betäuben" },
        },
    },
    {
        key = "tallstrider", name = "Strauchläufer", latin = "Avis Longipes",
        family = "Wildtier (Bestie)", tex = TEX .. "tallstrider",
        match = { names = { "Strauchläufer", "Strauchschreiter", "Moa", "Langbein" } },
        lore = "Ein flugunfähiger Riesenvogel auf Stelzenbeinen, schnell wie ein Pferd. Tritt mit den Krallen zu - ein Huftritt, nur mit Schnabel obendrauf.",
        attrs = {
            { "Typ", "Wildtier (Bestie)" }, { "Gefahr", "Gering - mäßig" },
            { "Lebensraum", "Mulgore, Brachland, Steppe" },
            { "Verhalten", "Schreckhaft, schnell" }, { "Achtung", "Tritt hart aus" },
        },
    },
    {
        key = "bat", name = "Fledermaus", latin = "Vespertilio Magna",
        family = "Wildtier (Bestie)", tex = TEX .. "bat",
        match = { names = { "Fledermaus", "Flughund", "Blutflügel" } },
        lore = "Lautlos aus der Dunkelheit, Zähne voran. Einzeln nur lästig, im Schwarm ein wirbelndes Chaos aus Flügeln und Bissen.",
        attrs = {
            { "Typ", "Wildtier (Bestie)" }, { "Gefahr", "Gering" },
            { "Lebensraum", "Höhlen, Wälder, Ruinen" },
            { "Verhalten", "Nachtaktiv, Schwarm" }, { "Achtung", "Greift aus der Luft" },
        },
    },
    {
        key = "carrionbird", name = "Aasvogel", latin = "Vultur Mortis",
        family = "Wildtier (Bestie)", tex = TEX .. "carrionbird",
        match = { names = { "Aasvogel", "Geier", "Bussard", "Aaskrähe", "Schreckenskrähe" } },
        lore = "Kreist geduldig, wo etwas stirbt. Es jagt selten selbst - es wartet. Und wo ein Aasvogel kreist, ist der Tod schon nah.",
        attrs = {
            { "Typ", "Wildtier (Bestie)" }, { "Gefahr", "Gering" },
            { "Lebensraum", "Ödland, Wüste, Schlachtfelder" },
            { "Verhalten", "Aasfresser, Schwarm" }, { "Achtung", "Stürzt aus der Höhe" },
        },
    },
    {
        key = "insect", name = "Rieseninsekt", latin = "Insectum Giganteum",
        family = "Wildtier (Gliederfüßer)", tex = TEX .. "insect",
        match = { names = { "Wespe", "Hornisse", "Käfer", "Heuschrecke", "Libelle", "Moskito", "Schwärmer" } },
        lore = "Summend, gepanzert, mit Stachel oder Beißzangen. Was im Kleinen lästig ist, wird in Azeroths Maßstab zur echten Gefahr.",
        attrs = {
            { "Typ", "Wildtier (Gliederfüßer)" }, { "Gefahr", "Gering - mäßig" },
            { "Lebensraum", "Sümpfe, Wälder, Wüsten" },
            { "Verhalten", "Schwarm, aggressiv" }, { "Achtung", "Stich/Biss vergiftet" },
        },
    },
    {
        key = "human", name = "Mensch", latin = "Homo Hostilis",
        family = "Mensch", tex = TEX .. "human",
        match = { names = { "Bandit", "Räuber", "Marodeur", "Wegelagerer", "Söldner", "Kultist", "Schmuggler", "Pirat", "Halunke", "Strauchdieb", "Syndikat" } },
        lore = "Manchmal ist das gefährlichste Wesen Azeroths kein Monster, sondern ein Mensch mit einer Klinge und einem schlechten Gewissen - oder gar keinem.",
        attrs = {
            { "Typ", "Mensch" }, { "Gefahr", "Mäßig" },
            { "Lebensraum", "Straßen, Lager, Ruinen" },
            { "Verhalten", "Bewaffnet, in Banden" }, { "Achtung", "Nutzt Taktik und Magie" },
        },
    },
    {
        key = "zombie", name = "Zombie", latin = "Cadaver Ambulans",
        family = "Untoter", tex = TEX .. "zombie",
        match = { names = { "Zombie", "Geißelzombie", "Wandelnde Leiche" } },
        lore = "Langsam, stumpf, unermüdlich. Einzeln leicht zu fällen, doch sie kommen in Scharen - und jeder Gefallene war einmal jemand.",
        attrs = {
            { "Typ", "Untoter" }, { "Gefahr", "Gering - hoch in Masse" },
            { "Lebensraum", "Pestland, Friedhöfe, Ruinen" },
            { "Verhalten", "Willenlos, Horde" }, { "Achtung", "Krankheit im Biss" },
        },
    },
    {
        key = "dragonkin", name = "Drachkin", latin = "Draco Minor",
        family = "Drachkin", tex = TEX .. "dragonkin",
        match = { names = { "Welpe", "Drache", "Drachkin", "Wyrm", "Drakonid", "Drachenbrut", "Flügeldrache" } },
        lore = "Von der Echse bis zum geflügelten Welpen - alle tragen sie das Erbe der großen Drachenschwärme. Schon die Kleinen speien, was Haut verbrennt.",
        attrs = {
            { "Typ", "Drachkin" }, { "Gefahr", "Mäßig - hoch" },
            { "Lebensraum", "Berge, Sümpfe, Drachenödland" },
            { "Verhalten", "Territorial, fliegend" }, { "Achtung", "Odem-Angriff" },
        },
    },
    {
        key = "demon", name = "Dämon", latin = "Daemonium",
        family = "Dämon", tex = TEX .. "demon",
        match = { names = { "Wichtel", "Teufelswache", "Sukkubus", "Höllenbestie", "Dämon", "Verdammnis", "Höllenhund", "Inferno", "Schreckenslord", "Mannoroc" } },
        lore = "Wesen aus Feuer und Bosheit, aus dem Wirbelnden Nether gerufen. Vom kichernden Wichtel bis zur lodernden Bestie - alle wollen nur Verderben.",
        attrs = {
            { "Typ", "Dämon" }, { "Gefahr", "Hoch" },
            { "Lebensraum", "Verderbte Orte, Beschwörungszirkel" },
            { "Verhalten", "Bösartig, magisch" }, { "Achtung", "Schattenfeuer & Flüche" },
        },
    },
    {
        key = "golem", name = "Konstrukt", latin = "Machina Custos",
        family = "Mechanisch / Konstrukt", tex = TEX .. "golem",
        match = { names = { "Golem", "Konstrukt", "Ernteschnitter", "Erntegolem", "Ackergolem", "Schreittank", "Automat", "Steingardist", "Wächter aus Stein" } },
        lore = "Kein lebendes Wesen, sondern Stein, Stahl und fremder Wille. Es kennt keine Furcht, keine Müdigkeit - nur den Befehl, der es antreibt.",
        attrs = {
            { "Typ", "Mechanisch / Konstrukt" }, { "Gefahr", "Hoch" },
            { "Lebensraum", "Minen, Werkstätten, Ruinen" },
            { "Verhalten", "Willenlos, unermüdlich" }, { "Achtung", "Schwere Hiebe, kein Schmerz" },
        },
    },
}

local STUDY2 = {
    cat = {
        "Große Katzen wie Panther und Säbelzahntiger werden von Jägern als Gefährten gezähmt - loyal, schnell und tödlich im Sprung.",
        "In den Dschungeln des Schlingendorntals streifen schwarze Panther und seltene Tiger; ihre Felle sind begehrte und teure Trophäen.",
        "Die Nachtelfen reiten seit jeher Frost- und Nachtsäbler - eine Bindung zwischen Volk und Raubkatze, so alt wie Teldrassil selbst.",
    },
    serpent = {
        "Viele Schlangen Azeroths tragen ein Gift, das schwächt oder lähmt - Heiler kennen die Kräuter dagegen, doch nicht immer rechtzeitig.",
        "Die Trolle der Echsenkessel verehren Schlangen-Loa und beschwören Schlangenwächter aus Krügen; Hakkars Diener tragen das Schlangenzeichen.",
        "Im Tempel von Atal'Hakkar windet sich das Böse selbst: Hakkar der Seelenschinder, der gefiederte Schlangengott, dem ganze Trollreiche Blut opferten.",
    },
    turtle = {
        "Riesenschildkröten tragen einen Panzer, der Pfeile und Klingen abgleiten lässt; ihre Ruhe täuscht über erstaunliche Kraft hinweg.",
        "An den Küsten von Tanaris und in den Sümpfen leben uralte Panzerrücken; manche werden so groß, dass Seefahrer sie für Inseln halten.",
        "Die größten Seeschildkröten dienen manchen Völkern als Reittier; ihr gemächlicher Gang trägt durch Wasser, wo Pferde längst ertränken.",
    },
    hyena = {
        "Hyänen folgen größeren Räubern und Karawanen, um Reste zu ergattern; ihr meckerndes Lachen kündigt selten Gutes an.",
        "Im Brachland und in Durotar streifen ganze Meuten; Goblin-Karawanen fürchten sie mehr als manchen Banditen.",
        "Manche Hyänen werden von Gnollen als Kampftiere gehalten - eine zähnefletschende Verstärkung, die kein Gefangenenrecht kennt.",
    },
    gorilla = {
        "Gorillas Azeroths sind erstaunlich klug und verteidigen ihr Revier mit Brust-Trommeln und vernichtenden Hieben.",
        "Im Schlingendorntal jagen die Hexendoktoren der Schädelspalter-Trolle Gorillas - und zähmen die stärksten als Leibwächter.",
        "Tiefer Dschungel birgt Riesenaffen von sagenhafter Größe; manche Forscher halten sie für Verwandte uralter, vergessener Wächter.",
    },
    tallstrider = {
        "Strauchläufer rennen schneller, als es ihre staksigen Beine vermuten lassen; die Tauren ehren ihre Schnelligkeit und nutzen sie als Nahrung.",
        "In Mulgore und im Brachland ziehen sie in losen Schwärmen; ihre Federn schmücken den Kopfschmuck mancher Tauren-Jäger.",
        "Verwandte Riesenvögel im Un'Goro-Krater zeigen, wie wild und urtümlich diese flugunfähigen Linien einst waren.",
    },
    bat = {
        "Fledermäuse hausen in Höhlen und altem Gemäuer; gestört, fliegen sie als kreischender Schwarm auf und verteidigen ihren Unterschlupf.",
        "Die Verlassenen züchten in Tirisfal große Fledermäuse als Flugreittiere - lautlose Boten zwischen den Pestländern.",
        "Tiefe Höhlen bergen riesige Blutfledermäuse, die sich vom Vieh - und Unvorsichtigen - nähren; in Düsterbruch sollen die größten hausen.",
    },
    carrionbird = {
        "Aasvögel folgen Heeren und Raubtieren; ihr Kreisen am Himmel ist eine stumme Karte des Sterbens darunter.",
        "Im Schlund und in den Ödlanden warten ganze Schwärme; manche werden so dreist, dass sie Geschwächte nicht erst abwarten lassen.",
        "Die Harpyien, halb Weib, halb Vogel, gelten manchem als finstere Verwandtschaft dieser Aasfresser - beide kreisen, beide rauben.",
    },
    insect = {
        "Riesige Wespen und Käfer gedeihen dort, wo wilde Magie oder feuchte Hitze herrschen; ihr Stich brennt wie Feuer.",
        "In den Sümpfen von Feralas und Tanaris schwirren Schwärme; ihre Panzer sind oft so hart, dass Klingen abprallen.",
        "Die Silithiden von Silithus und Ahn'Qiraj sind ihre monströsen Vettern - eine Schwarmmacht unter dem Alten Gott C'Thun, vor der ganz Kalimdor zittert.",
    },
    human = {
        "Gesetzlose, Söldner und Kultisten treiben überall ihr Unwesen; sie kämpfen mit Verstand, Tricks und manchmal Magie - gefährlicher als manche Bestie.",
        "Vom Syndikat im Hochland bis zu den Schattenhammer-Kultisten: organisierte Menschen ziehen im Verborgenen die Fäden und scheuen kein Verbrechen.",
        "Defias-Bruderschaft, Syndikat und Dämonenkulte eint eines - Groll oder Gier, die einst gewöhnliche Menschen zu Feinden ganzer Königreiche machten.",
    },
    zombie = {
        "Geißelzombies sind willenlose Werkzeuge der Nekromantie, aus Pestopfern erhoben; ihr Biss trägt die Seuche weiter.",
        "Die Pestländer Lordaerons sind ihr Reich - dort, wo die Geißel das Korn vergiftete und ganze Dörfer zu Wandelnden machte.",
        "Die Seuche des Untodes war Kel'Thuzads Werk im Auftrag des Lichkönigs - aus ihr ging die Geißel hervor, die ein Königreich in eine Leichenwüste verwandelte.",
    },
    dragonkin = {
        "Drachkin reichen vom kleinen Welpen bis zum mächtigen Drachen; selbst die Brut speit Feuer, Frost oder Säure, je nach Schwarm.",
        "Fünf Drachenschwärme prägen Azeroth - rot, blau, grün, bronze und schwarz -, jeder einem Aspekt und einer Aufgabe verschworen.",
        "Der schwarze Schwarm unter Todesschwinge ist verderbt; seine Brut in der Brennenden Steppe und im Drachenödland führt Krieg gegen alles Lebende.",
    },
    demon = {
        "Dämonen dienen der Brennenden Legion; Hexenmeister rufen die kleineren - Wichtel, Sukkuben, Höllenbestien - als Diener, oft zu ihrem eigenen Verhängnis.",
        "Satyrn, verderbte Haine und Schattenhammer-Kulte öffnen Tore für die Legion; wo grünes Feuer brennt, ist ein Dämon nicht weit.",
        "Die Legion unter Sargeras wütete im Krieg der Ahnen und in der dritten Invasion; Archimonde und Mannoroth lehrten Azeroth, was Dämonenblut anrichtet.",
    },
    golem = {
        "Konstrukte werden von Goblins, Zwergen oder Magiern gebaut; die Erntegolems Westfalls sind Defias-Werk, das sich gegen die eigenen Schöpfer wandte.",
        "Steinerne Wächter bewachen Titanen-Anlagen wie Uldaman; sie folgen uralten Befehlen und schlagen jeden nieder, der ohne Erlaubnis eindringt.",
        "Die mächtigsten Konstrukte sind Titanenschmiede-Werk - Wächter aus der Frühzeit der Welt, geschaffen, um Azeroths tiefste Geheimnisse zu hüten.",
    },
}

for _, e in ipairs(EXTRA2) do ns.BESTIARY[#ns.BESTIARY + 1] = e end
for k, v in pairs(STUDY2) do ns.BESTIARY_STUDY[k] = v end
ns._bestIndex = nil

----------------------------------------------------------------------
-- DRITTE WELLE (v0.31): Vollständigkeit gegen WoW Classic Era.
-- Schliesst die letzten kanonischen Kreatur-Familien/-Typen, die bisher
-- auf die "Unbekannt"-Tafel fielen (Krebs, Eule, Windschlange, Schimäre,
-- Teufelssaurier, Donnerechse, Hydra, Hai, Zhevra, Kernhund, Silithid,
-- Riese, Niederes Getier). Prinzip wie gehabt: EINE Tafel pro Familie,
-- jeder benannte Mob teilt sich Skizze+Lore seiner erkannten Familie.
-- SKIZZEN folgen: bis <key>.tga existiert, zeigt der Eintrag "unknown";
-- dann in der jeweiligen Zeile tex von "...\\unknown" auf "...\\<key>".
----------------------------------------------------------------------
local EXTRA3 = {
    {
        key = "crab", name = "Krebs", latin = "Cancer Litoralis",
        family = "Wildtier (Gliederfüßer)", tex = TEX .. "crab",
        match = { names = { "Krebs", "Krabbe", "Languste", "Einsiedlerkrebs", "Scherenklaue", "Felskrabbe", "Makrura", "Hummer" } },
        lore = "Gepanzert, scherenbewehrt und überraschend zäh. Der Krebs sitzt im "
            .. "Brandungssaum und an Flussmündungen, wo er alles zwickt, was ihm zu nahe "
            .. "kommt. Sein Panzer trotzt manchem Hieb, der weicheres Fleisch längst gefällt hätte.",
        attrs = {
            { "Typ", "Wildtier (Gliederfüßer)" }, { "Gefahr", "Gering" },
            { "Lebensraum", "Küsten, Strände, Flussmündungen" },
            { "Verhalten", "Einzelgänger, territorial" }, { "Achtung", "Schere klemmt, Panzer hält" },
        },
    },
    {
        key = "owl", name = "Eule", latin = "Strix Nocturna",
        family = "Wildtier (Raubvogel)", tex = TEX .. "owl",
        match = { names = { "Eule", "Käuzchen", "Uhu", "Schreckenskauz", "Nachteule" } },
        lore = "Lautloser Jäger der Dämmerung mit Augen wie Bernstein. Sie gleitet ohne "
            .. "ein Geräusch heran und schlägt die Krallen, bevor die Beute den Flügelschlag "
            .. "hört. Tagsüber ein verschlafener Ast-Schatten, nachts der Tod auf Federn.",
        attrs = {
            { "Typ", "Wildtier (Raubvogel)" }, { "Gefahr", "Gering" },
            { "Lebensraum", "Wälder, Teldrassil, Dämmerwald" },
            { "Verhalten", "Nachtjäger, lautlos" }, { "Achtung", "Greift lautlos aus der Luft" },
        },
    },
    {
        key = "windserpent", name = "Windschlange", latin = "Serpens Volans",
        family = "Wildtier (Bestie)", tex = TEX .. "windserpent",
        match = { names = { "Windschlange", "Windnatter", "Zephyrschlange", "Sturmschlange" } },
        lore = "Eine geflügelte Schlange, die durch die Lüfte gleitet und Blitze speit. "
            .. "Anders als ihre kriechenden Vettern jagt sie aus der Höhe und schlägt mit "
            .. "zuckender Energie zu. Wo Trolle herrschten, gilt sie oft als heilig.",
        attrs = {
            { "Typ", "Wildtier (Bestie)" }, { "Gefahr", "Mäßig" },
            { "Lebensraum", "Hinterland, Dschungel, Höhen" },
            { "Verhalten", "Flugjäger" }, { "Achtung", "Speit Blitze" },
        },
    },
    {
        key = "chimaera", name = "Schimäre", latin = "Chimaera Bicephala",
        family = "Wildtier (Bestie)", tex = TEX .. "chimaera",
        match = { names = { "Schimäre", "Chimära", "Chimaera", "Zwiekopf" } },
        lore = "Ein zweiköpfiges Flugmonstrum, das Frost aus einem Maul und Gift aus dem "
            .. "anderen speit. Hochmütig und reizbar, herrscht es über die Klippen, auf "
            .. "denen es horstet. Zwei Köpfe bedeuten doppelten Verdruss - und doppelten Atem.",
        attrs = {
            { "Typ", "Wildtier (Bestie)" }, { "Gefahr", "Hoch" },
            { "Lebensraum", "Feralas, Azshara, Klippen" },
            { "Verhalten", "Territorial, fliegend" }, { "Achtung", "Frost- und Giftodem" },
        },
    },
    {
        key = "devilsaur", name = "Teufelssaurier", latin = "Tyrannosaurus Crudelis",
        family = "Wildtier (Bestie)", tex = TEX .. "devilsaur",
        match = { names = { "Teufelssaurier", "Devilsaur", "Tyrannosaurus", "Urzeitschrecken" } },
        lore = "Der unangefochtene König von Un'Goro: ein turmhoher Fleischfresser mit "
            .. "Kiefern wie ein Fallgatter. Nichts in seinem Revier jagt ihn - alles flieht. "
            .. "Ein einziger Biss beendet die meisten Geschichten auf der Stelle.",
        attrs = {
            { "Typ", "Wildtier (Bestie)" }, { "Gefahr", "Sehr hoch" },
            { "Lebensraum", "Un'Goro-Krater" },
            { "Verhalten", "Apex-Räuber, einzelgängerisch" }, { "Achtung", "Ein Biss genügt" },
        },
    },
    {
        key = "thunderlizard", name = "Donnerechse", latin = "Saurus Fulminis",
        family = "Wildtier (Bestie)", tex = TEX .. "thunderlizard",
        match = { names = { "Donnerechse", "Donnerkopf", "Sturmschnauze", "Donnerschnauze", "Gewitterechse" } },
        lore = "Ein bulliges Reptil der Steppe, dessen Stampfen Gewitter heraufzubeschwören "
            .. "scheint. Es lädt sich mit Energie auf und entlädt sie als Schock, wenn es "
            .. "bedrängt wird. Träge, bis man es reizt - dann rollt der Donner.",
        attrs = {
            { "Typ", "Wildtier (Bestie)" }, { "Gefahr", "Mäßig" },
            { "Lebensraum", "Brachland, Steppe, Desolace" },
            { "Verhalten", "Herdentier, reizbar" }, { "Achtung", "Elektrischer Schock" },
        },
    },
    {
        key = "hydra", name = "Hydra", latin = "Hydra Multiceps",
        family = "Wildtier (Bestie)", tex = TEX .. "hydra",
        match = { names = { "Hydra", "Mehrkopf", "Sumpfhydra", "Seehydra" } },
        lore = "Ein mehrköpfiges Ungetüm der Tiefen, das aus Seen und Sümpfen emporbricht. "
            .. "Jeder Kopf jagt für sich, und doch ziehen alle am selben Strang Fleisch. "
            .. "Schlägt man einen nieder, schnappen die anderen umso wütender.",
        attrs = {
            { "Typ", "Wildtier (Bestie)" }, { "Gefahr", "Hoch" },
            { "Lebensraum", "Seen, Sümpfe, Küsten" },
            { "Verhalten", "Lauerjäger, mehrköpfig" }, { "Achtung", "Mehrere Mäuler zugleich" },
        },
    },
    {
        key = "shark", name = "Hai", latin = "Squalus Vorax",
        family = "Wildtier (Bestie)", tex = TEX .. "shark",
        match = { names = { "Hai", "Tigerhai", "Riesenhai", "Blauhai", "Threshadon" } },
        lore = "Lautlos, unermüdlich und immer hungrig. Der Hai zieht seine Kreise unter "
            .. "der Oberfläche und ist heran, ehe der Schatten zum Schwimmer aufschaut. "
            .. "Im Wasser gehört das Revier ihm allein.",
        attrs = {
            { "Typ", "Wildtier (Bestie)" }, { "Gefahr", "Hoch im Wasser" },
            { "Lebensraum", "Meere, Riffe, Tiefsee" },
            { "Verhalten", "Aasfresser & Räuber" }, { "Achtung", "Reißt unter Wasser" },
        },
    },
    {
        key = "zhevra", name = "Zhevra", latin = "Equus Zebrinus",
        family = "Wildtier (Säuger)", tex = TEX .. "zhevra",
        match = { names = { "Zhevra", "Zhevrahuf", "Zhevrafohlen" } },
        lore = "Ein zebraähnliches Steppenpferd mit nervösem Temperament. Schnell, "
            .. "schreckhaft und schwer zu fangen, jagt es übers Grasland davon, ehe ein "
            .. "Räuber zweimal zusetzt. Sein gestreiftes Fell ist begehrt - und schwer zu erbeuten.",
        attrs = {
            { "Typ", "Wildtier (Säuger)" }, { "Gefahr", "Gering" },
            { "Lebensraum", "Brachland, Steppe" },
            { "Verhalten", "Fluchttier, Herde" }, { "Achtung", "Tritt aus, wenn gestellt" },
        },
    },
    {
        key = "corehound", name = "Kernhund", latin = "Canis Igneus Bicephalus",
        family = "Bestie (Feuer)", tex = TEX .. "corehound",
        match = { names = { "Kernhund", "Lavahund", "Glutbestie", "Kernhündin" } },
        lore = "Eine zweiköpfige Bestie aus den Feuertiefen, deren Atem Lava ist. Solange "
            .. "ein Kopf wacht, steht der andere nie still - sie schläft nie ganz. Nur "
            .. "gemeinsam niedergeschlagen bleibt sie liegen.",
        attrs = {
            { "Typ", "Bestie (Feuer)" }, { "Gefahr", "Sehr hoch" },
            { "Lebensraum", "Feuertiefen, Geschmolzener Kern" },
            { "Verhalten", "Rudeltier, glühend" }, { "Achtung", "Erweckt gefallene Artgenossen" },
        },
    },
    {
        key = "silithid", name = "Silithid", latin = "Insectum Qiraji",
        family = "Schwarmkreatur (Insektoid)", tex = TEX .. "silithid",
        match = { names = { "Silithid", "Schwarmwache", "Säurekriecher", "Sandkriecher", "Schwarmhüter" } },
        lore = "Insektoide Schwarmwesen, die aus dem Sand brechen, wo das Leben sonst "
            .. "aufgibt. Sie kennen kein einzelnes Ich, nur den Schwarm und seinen Hunger. "
            .. "Wo eines gräbt, warten hundert unter der Düne.",
        attrs = {
            { "Typ", "Schwarmkreatur (Insektoid)" }, { "Gefahr", "Hoch im Schwarm" },
            { "Lebensraum", "Silithus, Tanaris, Ahn'Qiraj" },
            { "Verhalten", "Schwarm, gräbt" }, { "Achtung", "Bricht aus dem Boden" },
        },
    },
    {
        key = "giant", name = "Riese", latin = "Gigas Colossus",
        family = "Riese", tex = TEX .. "giant",
        match = { names = { "Riese", "Hüne", "Gigant", "Koloss", "Steinriese", "Seeriese", "Bergriese" } },
        lore = "Wandelnde Berge aus Stein und Sehnen, älter als die meisten Königreiche. "
            .. "Träge in der Ruhe, verheerend im Zorn - ein einziger Schritt erschüttert den "
            .. "Boden. Was sie an Schnelligkeit missen, machen sie mit schierer Größe wett.",
        attrs = {
            { "Typ", "Riese" }, { "Gefahr", "Hoch" },
            { "Lebensraum", "Gebirge, Küsten, Ödland" },
            { "Verhalten", "Einzelgänger, träge" }, { "Achtung", "Ein Hieb wirft um" },
        },
    },
    {
        key = "critter", name = "Niederes Getier", latin = "Bestiola Minima",
        family = "Niederes Tier (Critter)", tex = TEX .. "critter",
        match = { names = { "Reh", "Hirsch", "Hase", "Kaninchen", "Eichhörnchen", "Schaf", "Huhn", "Henne", "Frosch", "Kröte", "Ratte", "Stinktier", "Kuh", "Kalb", "Otter", "Fischotter" } },
        lore = "Das harmlose Kleingetier am Wegrand: Hasen, Rehe, Frösche, Eichhörnchen. "
            .. "Es greift nie an und flieht bei der kleinsten Störung. Doch ohne dieses "
            .. "leise Leben wäre Azeroth nur Kampf und Stille.",
        attrs = {
            { "Typ", "Niederes Tier (Critter)" }, { "Gefahr", "Keine" },
            { "Lebensraum", "Überall - Wald, Feld, Stadt" },
            { "Verhalten", "Scheu, friedlich" }, { "Achtung", "Wehrlos, nur Beiwerk" },
        },
    },
}

local STUDY3 = {
    crab = {
        "Krebse sind nicht zu häuten, doch ihr Panzerfleisch landet manch hungrigem Reisenden in der Pfanne. An jeder Küste Azeroths klappert es zwischen den Steinen.",
        "Von den Stränden Westfalls bis zu den Riffen von Azshara hocken sie im Gezeitenbereich. Die größten Felsenkrebse werden so groß wie ein Schild und ebenso schwer zu knacken.",
        "In den Tiefen von Zul'Gurub und an versunkenen Küsten wachsen monströse Panzerwesen heran - ferne, riesenhafte Vettern der harmlosen Strandkrebse, denen man besser nicht begegnet.",
    },
    owl = {
        "Eulen jagen Mäuse und Kleingetier im Schutz der Nacht; ihr Gefieder dämpft jeden Laut, sodass sie ihre Beute überraschen, ehe sie fliehen kann.",
        "Die Nachtelfen achten Eulen als Tiere der Göttin Elune und als Boten ihrer Priesterinnen. In Teldrassils Wipfeln nisten sie zu Hunderten.",
        "Manche Eulen wachsen zu gewaltigen Schreckenskäuzen heran, andere stehen den Druiden als Verbündete bei - die Grenze zwischen Tier und Wächtergeist verschwimmt im alten Wald.",
    },
    windserpent = {
        "Windschlangen winden sich durch die Luft, statt über den Boden zu kriechen, und entladen ihren Atem als zuckenden Blitz - ein Schlag, der Haar und Nerven sträubt.",
        "Die Trolle der Hinterlande verehren sie als Geschöpfe des Himmels; Hakkari-Stämme schmücken ihre Banner mit dem Bild der geflügelten Schlange.",
        "Im Schlingendorntal und in den Schwingen Zul'Gurubs hausen die größten Exemplare - Sturmschlangen, deren Blitzschlag einen Mann zu Boden wirft, ehe er das Zischen hört.",
    },
    chimaera = {
        "Schimären sind zweiköpfige Raubtiere der Lüfte; der eine Kopf speit Frost, der andere ätzendes Gift - selten ist man vor beidem zugleich sicher.",
        "In Feralas und Azshara herrschen sie über zerklüftete Höhen. Nachtelfen kennen sie seit jeher als stolze, ungezähmte Bestien des alten Kalimdor.",
        "Die größten Schimären horsten unzugänglich auf den höchsten Gipfeln und gebieten über ganze Schwärme; wer ihren Horst stört, weckt eine Wut mit zwei Köpfen und keinem Funken Gnade.",
    },
    devilsaur = {
        "Teufelssaurier sind die größten Landräuber Azeroths; ihr Brüllen lässt den Boden zittern und treibt alles Kleinere in Deckung.",
        "Im Un'Goro-Krater, einem von der Zeit vergessenen Urwald, stehen sie an der Spitze der Nahrungskette. Jäger zerlegen ihre seltene Haut zu kostbarem Leder.",
        "Forscher vermuten, dass Un'Goros Urzeitwelt von Titanenhand erhalten wurde - die Teufelssaurier wären dann lebende Echos einer Welt, wie sie vor Äonen war.",
    },
    thunderlizard = {
        "Donnerechsen tragen eine natürliche Ladung in sich; gereizt entladen sie einen Stoß, der Fell sträubt und Muskeln verkrampft.",
        "Im Brachland ziehen Herden von Donnerschnauzen und Sturmschnauzen umher. Tauren-Jäger achten sie als Sinnbild der wilden Kraft der Ebene.",
        "Schamanen sehen in den Donnerechsen ein Echo der Elementarkraft des Blitzes, in Fleisch gegossen - ein Tier, das ein Stück Sturm in sich trägt.",
    },
    hydra = {
        "Hydren lauern unter der Wasseroberfläche und stoßen mit mehreren Köpfen zugleich zu - ein Gegner, der von mehreren Seiten beißt, ehe man sich versieht.",
        "In den Sümpfen von Dustwallow und an einsamen Seeufern hausen sie. Fischer meiden Gewässer, in denen zu viele Wellen ohne Wind entstehen.",
        "Alte Legenden erzählen von Riesenhydren mit unzähligen Köpfen, die ganze Seen beherrschen - schlägt man einen ab, so heißt es, wachse ein neuer nach.",
    },
    shark = {
        "Haie wittern Blut über weite Strecken und kreisen ihre Beute ein. An Bord ist man sicher - im Wasser selten.",
        "Vor den Küsten und in versunkenen Wracks lauern sie; manche Tiefseehaie erreichen die Größe eines Bootes und fürchten weder Mensch noch Murloc.",
        "In den lichtlosen Tiefen, wo Naga und Verschollenes hausen, sollen Haie von ungeheurer Größe schwimmen - stumme Könige eines Reichs, das kein Landbewohner je sieht.",
    },
    zhevra = {
        "Zhevras durchstreifen das Brachland in nervösen Herden; beim ersten Anzeichen von Gefahr stieben sie auseinander wie aufgescheuchtes Wild.",
        "Ihr gestreiftes Fell ist eine beliebte Questbeute der Reisenden im Brachland - die Hufe gelten manchem Sammler als Glücksbringer.",
        "Die Tauren sehen in den Zhevra-Herden ein Zeichen gesunder Steppe; wo sie grasen, ist das Land noch nicht von Zentauren oder Dürre verheert.",
    },
    corehound = {
        "Kernhunde sind zweiköpfige Feuerbestien; fällt ein Kopf, kann der andere ihn wiedererwecken - man muss beide zugleich bezwingen.",
        "Sie streifen durch die Feuertiefen und den Geschmolzenen Kern unter dem Schwarzfels, wo sie Ragnaros' Brut bewachen.",
        "Geschöpfe des Feuerfürsten Ragnaros, gezüchtet in der Glut des Berges - ihr Rudel zu durchschreiten heißt, durch flüssiges Feuer auf zwei Beinen zu gehen.",
    },
    silithid = {
        "Silithiden leben wie Insekten in gewaltigen Schwärmen mit Arbeitern, Kriegern und Brutwächtern - ein einzelnes ist selten allein anzutreffen.",
        "In Silithus durchziehen ihre Tunnel das Land; die Kristalle und Hügel der Wüste markieren ihre unterirdischen Brutstätten.",
        "Die Silithiden dienen dem Alten Gott C'Thun und dem Qiraji-Reich von Ahn'Qiraj. Hinter ihrem Schwarmtrieb steht ein uralter, fremder Wille, vor dem ganz Kalimdor einst zitterte.",
    },
    giant = {
        "Riesen überragen jeden Krieger um ein Mehrfaches; ihre Fäuste zerschmettern Schilde, und manche schleudern Felsbrocken über weite Strecken.",
        "Bergriesen hausen in den Höhen Kalimdors, Seeriesen an einsamen Küsten. Viele standen einst im Dienst der Titanen oder ihrer Werke.",
        "Die ältesten Riesen sollen mit den Steinriesen der Frühzeit verwandt sein - Geschöpfe aus der Zeit, als die Titanen Azeroths Gebirge formten und Hüter aus lebendem Fels erschufen.",
    },
    critter = {
        "Niederes Getier ist Beiwerk der lebendigen Welt - Hasen, Rehe, Frösche und Eichhörnchen, die fliehen, sobald ein Schatten fällt. Raubtiere reißen sie im Vorbeigehen.",
        "Manch ein Wanderer hält inne, um das stille Leben am Wegrand zu grüßen - eine alte Gewohnheit derer, die in der Wildnis nicht verrohen wollen.",
        "So unscheinbar sie sind: Wo das Kleingetier verstummt und die Felder leer liegen, ist meist Übles im Anmarsch. Das Schweigen der Hasen war schon manchem die erste Warnung.",
    },
}

for _, e in ipairs(EXTRA3) do ns.BESTIARY[#ns.BESTIARY + 1] = e end
for k, v in pairs(STUDY3) do ns.BESTIARY_STUDY[k] = v end
ns._bestIndex = nil

----------------------------------------------------------------------
-- KREATURTYP-FALLBACK (v0.31): benannte Elites/Bosse (z.B. "Mor Ladim")
-- matchen oft weder per Namens-Schlüsselwort noch per Wildtier-Familie und
-- fielen bisher auf die "Unbekannt"-Tafel - obwohl ihr Kreaturtyp (Untoter,
-- Humanoid, Riese ...) bekannt ist. Dieser Fallback wählt eine passende
-- Gattungs-Tafel anhand des vom Spiel gelieferten Kreaturtyps (UnitCreatureType),
-- WENN Name + Familie nichts ergeben. Reihenfolge: Familie > Kreaturtyp > Unbekannt.
-- (Reine Wildtiere ohne erkannte Familie bleiben "Unbekannt" - es gibt keine
--  eine richtige Tier-Skizze; dafür ggf. das Namens-Schlüsselwort ergänzen.)
----------------------------------------------------------------------
ns.CTYPE_KEY = {
    -- Offizielle deDE-UnitCreatureType-Strings -> Bestiarium-Tafel (gegen wowpedia geprueft)
    ["untoter"] = "skeleton", ["untote"] = "skeleton", ["undead"] = "skeleton",
    ["humanoid"] = "human", ["humanoide"] = "human", ["humanoider"] = "human",
    ["dämon"] = "demon", ["dämonen"] = "demon", ["demon"] = "demon",
    ["drachkin"] = "dragonkin", ["drache"] = "dragonkin", ["drachen"] = "dragonkin", ["dragonkin"] = "dragonkin",
    ["elementar"] = "elemental", ["elemental"] = "elemental",
    ["riese"] = "giant", ["riesen"] = "giant", ["giant"] = "giant",
    ["mechanisch"] = "golem", ["mechanical"] = "golem", ["konstrukt"] = "golem",
    ["wildtier"] = "wildtier", ["bestie"] = "wildtier", ["beast"] = "wildtier",
    ["kleintier"] = "critter", ["niederes tier"] = "critter", ["kritter"] = "critter", ["critter"] = "critter", ["haustier"] = "critter",
    ["totem"] = "elemental",
    ["gaswolke"] = "elemental", ["gas cloud"] = "elemental",
    ["ungezähmtes tier"] = "wildtier", ["wild pet"] = "wildtier",
    ["nicht spezifiziert"] = "wildtier", ["not specified"] = "wildtier",
}

-- Bester Gattungs-Schlüssel für einen Datensatz: Familie zuerst, sonst Kreaturtyp.
function ns:BestiaryResolveKey(rec)
    if not rec then return nil end
    if rec.fam then return rec.fam end
    local ct = rec.ctype
    if ct and ct ~= "" then return ns.CTYPE_KEY[ct:lower()] or "wildtier" end
    return "wildtier"   -- absoluter Fallback: nie "Unbekanntes Wesen"
end
