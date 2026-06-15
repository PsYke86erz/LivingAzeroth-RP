-- LA_Bestiary.lua  (NEU in v0.27 - Beta)
-- Das Bestiarium: ein kuratierter Kreaturen-Satz. Einträge schalten NUR frei,
-- wenn der Spieler dem Wesen REAL begegnet (Anvisieren / Erlegen) - niemals
-- zufällig. So wird das Buch zum persönlichen, erspielten Monster-Tagebuch.
--
-- Bild-Skizzen liegen als TGA in Textures\Bestiary\ (WoW lädt kein PNG).
-- Erweiterung: einfach weitere Einträge in ns.BESTIARY ergänzen.

local ADDON, ns = ...

----------------------------------------------------------------------
-- KURATIERTER SATZ (erweiterbar)
----------------------------------------------------------------------
ns.BESTIARY = {
    {
        key    = "fishman",
        name   = "Murloc",
        latin  = "Homo Aquaticus Palustris",
        family = "Amphibischer Humanoid",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\fishman",
        -- Name-Teilstring (locale-robust: Murlocs heißen de/en "Murloc").
        match  = { names = { "Murloc" } },
        lore   = "Ein aufrecht gehender Fischmensch der Küsten und Sümpfe. "
              .. "Geschwätzig in seiner gurgelnden Sprache, jähzornig im Rudel. "
              .. "Wer einen stört, weckt selten nur einen einzigen.",
        -- Eigenschaften (geordnet, erscheinen als Feldnotiz-Block im Buch)
        attrs  = {
            { "Typ",        "Amphibischer Humanoid" },
            { "Gefahr",     "Mäßig – im Rudel hoch" },
            { "Lebensraum", "Küsten, Sümpfe, Seeufer" },
            { "Verhalten",  "Rudeltier, territorial" },
            { "Achtung",    "Alarmiert seine Artgenossen" },
        },
    },
    {
        key    = "kobold",
        name   = "Kobold",
        latin  = "Cuniculus Subterraneus",
        family = "Höhlen-Humanoid",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\kobold",
        match  = { names = { "Kobold" } },
        lore   = "Ein scheues, rattenartiges Höhlenwesen mit einer Kerze auf dem Kopf. "
              .. "Gräbt unermüdlich nach Erz und flieht, sobald die Übermacht fehlt. "
              .. "Allein harmlos – in der Mine schnell ein ganzer Schwarm.",
        attrs  = {
            { "Typ",        "Höhlen-Humanoid" },
            { "Gefahr",     "Gering – im Schwarm lästig" },
            { "Lebensraum", "Minen, Höhlen, Stollen" },
            { "Verhalten",  "Gräber, feige" },
            { "Achtung",    "»Ihr nehmt keine Kerze!«" },
        },
    },
    {
        key    = "gnoll",
        name   = "Gnoll",
        latin  = "Hyaenus Praedo",
        family = "Hyänenartiger Humanoid",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\gnoll",
        match  = { names = { "Gnoll", "Flusspfoten", "Mosshaut", "Rotpfoten" } },
        lore   = "Ein hyänenköpfiger Plünderer der Wegränder. Lacht, wenn er zuschlägt, "
              .. "und jagt im Rudel. Wo einer lauert, warten meist drei weitere im Gebüsch.",
        attrs  = {
            { "Typ",        "Hyänenartiger Humanoid" },
            { "Gefahr",     "Mäßig" },
            { "Lebensraum", "Ebenen, Wälder, Wegelager" },
            { "Verhalten",  "Rudeljäger, hinterhältig" },
            { "Achtung",    "Lauert selten allein" },
        },
    },
    {
        key    = "wolf",
        name   = "Wolf",
        latin  = "Canis Lupus Silvarum",
        family = "Raubtier (Säuger)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\wolf",
        match  = { names = { "Wolf", "Schakal", "Kojote", "Wolfshund" } },
        lore   = "Der graue Jäger der Wälder, lautlos bis zum letzten Satz. Einzeln "
              .. "berechenbar, im Rudel eine Naturgewalt mit Zähnen. Das erste Heulen "
              .. "ist eine Warnung - das zweite gilt schon dir.",
        attrs  = {
            { "Typ",        "Raubtier (Säuger)" },
            { "Gefahr",     "Gering - im Rudel ernst" },
            { "Lebensraum", "Wälder, Ebenen, Gebirge" },
            { "Verhalten",  "Rudeljäger" },
            { "Achtung",    "Wittert Blut über weite Strecken" },
        },
    },
    {
        key    = "bear",
        name   = "Bär",
        latin  = "Ursus Sylvaticus",
        family = "Raubtier (Säuger)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\bear",
        match  = { names = { "Bär", "Bear" } },
        lore   = "Eine wandelnde Wand aus Muskeln und schlechter Laune. Meist träge, "
              .. "bis man ihm zu nahe kommt oder zwischen ihn und sein Fressen gerät. "
              .. "Wer wegrennt, lehrt ihn nur, dass Beute rennt.",
        attrs  = {
            { "Typ",        "Raubtier (Säuger)" },
            { "Gefahr",     "Mäßig - hoch aus der Nähe" },
            { "Lebensraum", "Wälder, Höhlen" },
            { "Verhalten",  "Einzelgänger, territorial" },
            { "Achtung",    "Schneller als er aussieht" },
        },
    },
    {
        key    = "boar",
        name   = "Eber",
        latin  = "Sus Ferox",
        family = "Wildtier (Säuger)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\boar",
        match  = { names = { "Eber", "Keiler", "Wildschwein", "Boar" } },
        lore   = "Ein borstiges Fass auf Hufen, mit Hauern wie Krummdolche. Stur, "
              .. "reizbar und überraschend flink, wenn der Kopf einmal unten ist. "
              .. "Man jagt ihn nicht - man weicht ihm aus, bis es zu spät ist.",
        attrs  = {
            { "Typ",        "Wildtier (Säuger)" },
            { "Gefahr",     "Gering" },
            { "Lebensraum", "Wälder, Lichtungen" },
            { "Verhalten",  "Pflanzenfresser, jähzornig" },
            { "Achtung",    "Stürmt geradeaus" },
        },
    },
    {
        key    = "spider",
        name   = "Riesenspinne",
        latin  = "Aranea Gigantea",
        family = "Wildtier (Gliederfüßer)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\spider",
        match  = { names = { "Spinne", "Webspinner", "Tarantel", "Spider" } },
        lore   = "Acht Beine, zu viele Augen und Geduld ohne Ende. Sie spinnt, wartet "
              .. "und schlägt zu, wenn das Netz zittert. Das Gift lähmt zuerst - "
              .. "gefressen wird in Ruhe.",
        attrs  = {
            { "Typ",        "Wildtier (Gliederfüßer)" },
            { "Gefahr",     "Mäßig" },
            { "Lebensraum", "Höhlen, Wälder, Ruinen" },
            { "Verhalten",  "Lauerjäger" },
            { "Achtung",    "Gift lähmt; selten allein" },
        },
    },
    {
        key    = "defias",
        name   = "Defias-Schurke",
        latin  = "Homo Praedo Larvatus",
        family = "Mensch (Gesetzloser)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\defias",
        match  = { names = { "Defias" } },
        lore   = "Einst Maurer und Soldaten, um ihren Lohn geprellt - heute Klingen mit "
              .. "rotem Tuch vorm Gesicht. Sie kämpfen aus Groll, nicht aus Tollkühnheit, "
              .. "und das macht sie gefährlich. Hinter der Maske steckt fast immer ein "
              .. "verbittertes Gesicht.",
        attrs  = {
            { "Typ",        "Mensch (Gesetzloser)" },
            { "Gefahr",     "Mäßig" },
            { "Lebensraum", "Westfall, Straßen, Verstecke" },
            { "Verhalten",  "Banditen, hinterhältig" },
            { "Achtung",    "Kämpfen in Banden" },
        },
    },
    {
        key    = "skeleton",
        name   = "Skelett",
        latin  = "Mortuus Ossium",
        family = "Untoter",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\skeleton",
        match  = { names = { "Skelett", "Skeleton", "Gerippe" } },
        lore   = "Klappernde Knochen, von fremdem Willen aufgerichtet. Es kennt weder "
              .. "Furcht noch Müdigkeit und hört erst auf, wenn das letzte Gebein "
              .. "zerschlagen ist. Was es einst war, hat es längst vergessen.",
        attrs  = {
            { "Typ",        "Untoter" },
            { "Gefahr",     "Mäßig" },
            { "Lebensraum", "Friedhöfe, Krypten, Ruinen" },
            { "Verhalten",  "Willenlos, unermüdlich" },
            { "Achtung",    "Kennt keinen Schmerz" },
        },
    },
    {
        key    = "ghoul",
        name   = "Ghul",
        latin  = "Cadaver Vorax",
        family = "Untoter",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\ghoul",
        match  = { names = { "Ghul", "Ghoul", "Seuchenverbreiter", "Knochenkauer", "Hirnfresser", "Fleischfresser" } },
        lore   = "Ein hungriges Stück Verwesung mit Krallen. Schneller, als ein Leichnam "
              .. "sein dürfte, getrieben vom Drang, lebendes Fleisch zu zerreißen. Der "
              .. "Gestank kündigt ihn an, bevor man ihn sieht.",
        attrs  = {
            { "Typ",        "Untoter" },
            { "Gefahr",     "Mäßig" },
            { "Lebensraum", "Pestland, Krypten, Schlachtfelder" },
            { "Verhalten",  "Aasfresser, rasend" },
            { "Achtung",    "Greift gierig an" },
        },
    },
    {
        key    = "wraith",
        name   = "Schemen",
        latin  = "Spectrum Errans",
        family = "Untoter (Geist)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\wraith",
        match  = { names = { "Schemen", "Gespenst", "Phantom", "Wraith" } },
        lore   = "Ein kalter Schleier, der einmal ein Mensch war. Es gleitet lautlos heran "
              .. "und nimmt mehr als nur Leben - auch Wärme und Mut. Klingen finden wenig "
              .. "Halt in dem, was kaum noch Körper ist.",
        attrs  = {
            { "Typ",        "Untoter (Geist)" },
            { "Gefahr",     "Mäßig" },
            { "Lebensraum", "Verfluchte Orte, Dämmerwald" },
            { "Verhalten",  "Schwebt, hinterrücks" },
            { "Achtung",    "Eisige Berührung" },
        },
    },
    {
        key    = "worgen",
        name   = "Worgen",
        latin  = "Lupus Bipedalis",
        family = "Humanoid (Bestie)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\worgen",
        match  = { names = { "Worgen" } },
        lore   = "Ein Fluch in Fell und Zähnen, halb Mensch, halb Wolf, ganz Wut. Aus den "
              .. "Schatten des Dämmerwalds bricht er hervor, bevor das Knurren verklingt. "
              .. "Wer einen sieht, hat die anderen schon im Rücken.",
        attrs  = {
            { "Typ",        "Humanoid (Bestie)" },
            { "Gefahr",     "Hoch" },
            { "Lebensraum", "Dämmerwald, verwunschene Wälder" },
            { "Verhalten",  "Rudeljäger, rasend" },
            { "Achtung",    "Greift aus dem Hinterhalt" },
        },
    },
    {
        key    = "ogre",
        name   = "Oger",
        latin  = "Gigas Monoculus",
        family = "Riese (Humanoid)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\ogre",
        match  = { names = { "Oger", "Ogre",
                              "Splitterfäuste", "Splitterfaust", "Splinterfist",
                              "Felsfäuste", "Felsfaust", "Boulderfist",
                              "Dünenfäuste", "Dünenfaust", "Dunemaul",
                              "Quetschgrat", "Crushridge", "Steinkeule", "Stonemaul", "Mosh" } },
        lore   = "Zwei Meter schlechte Laune mit einer Keule. Was ihm an Verstand fehlt, "
              .. "macht er mit Masse und roher Kraft wett. Ein einziger Treffer richtet "
              .. "mehr aus als jede Klugheit.",
        attrs  = {
            { "Typ",        "Riese (Humanoid)" },
            { "Gefahr",     "Hoch" },
            { "Lebensraum", "Hügel, Lager, Ruinen" },
            { "Verhalten",  "Brutal, träge" },
            { "Achtung",    "Ein Schlag genügt" },
        },
    },
    {
        key    = "raptor",
        name   = "Raptor",
        latin  = "Raptor Venatrix",
        family = "Reptil (Bestie)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\raptor",
        match  = { names = { "Raptor", "Ravasaur" } },
        lore   = "Ein gefiederter Jäger mit Sichelkralle und kaltem Blick. Schnell, listig "
              .. "und nie wirklich allein - das eine, das du siehst, lenkt nur ab. Bis du "
              .. "das zweite hörst, ist es zu spät.",
        attrs  = {
            { "Typ",        "Reptil (Bestie)" },
            { "Gefahr",     "Mäßig - hoch im Rudel" },
            { "Lebensraum", "Steppen, Küsten, Dschungel" },
            { "Verhalten",  "Rudeljäger, listig" },
            { "Achtung",    "Umkreist die Beute" },
        },
    },
    {
        key    = "troll",
        name   = "Waldtroll",
        latin  = "Trollus Silvae",
        family = "Humanoid",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\troll",
        match  = { names = { "Troll" } },
        lore   = "Hager, hochgewachsen und zäh wie altes Wurzelholz. Heilt Wunden, die "
              .. "andere fällen würden, fast im Gehen. Sein Aberglaube ist so scharf wie "
              .. "seine Speerspitze.",
        attrs  = {
            { "Typ",        "Humanoid" },
            { "Gefahr",     "Mäßig" },
            { "Lebensraum", "Dschungel, Ruinen, Wälder" },
            { "Verhalten",  "Stammeskrieger" },
            { "Achtung",    "Regeneriert Wunden" },
        },
    },
    {
        key    = "naga",
        name   = "Naga",
        latin  = "Serpens Maritimus",
        family = "Humanoid (Reptil)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\naga",
        match  = { names = { "Naga", "Myrmidone", "Sirene" } },
        lore   = "Einst stolze Elfen, vom Meer und alter Magie verwandelt. Halb Mensch, "
              .. "halb Schlange, ganz Hochmut. Sie kommen aus der Brandung, wenn man sie "
              .. "am wenigsten erwartet.",
        attrs  = {
            { "Typ",        "Humanoid (Reptil)" },
            { "Gefahr",     "Hoch" },
            { "Lebensraum", "Küsten, Ruinen, Tiefen" },
            { "Verhalten",  "Magisch, hochmütig" },
            { "Achtung",    "Schlägt aus dem Wasser zu" },
        },
    },
    {
        key    = "harpy",
        name   = "Harpyie",
        latin  = "Harpyia Garra",
        family = "Humanoid (geflügelt)",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\harpy",
        match  = { names = { "Harpyie", "Harpy" } },
        lore   = "Gefiedertes Unheil mit Krallen und schriller Stimme. Sie stiehlt, was "
              .. "glänzt, und greift aus der Luft an, wo niemand sie erwartet. Wo eine "
              .. "kreischt, sammelt sich rasch ein Schwarm.",
        attrs  = {
            { "Typ",        "Humanoid (geflügelt)" },
            { "Gefahr",     "Mäßig" },
            { "Lebensraum", "Klippen, Hochland" },
            { "Verhalten",  "Diebisch, Schwarmtier" },
            { "Achtung",    "Angriff aus der Luft" },
        },
    },
    {
        key    = "satyr",
        name   = "Satyr",
        latin  = "Faunus Maleficus",
        family = "Dämon",
        tex    = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\satyr",
        match  = { names = { "Satyr" } },
        lore   = "Bocksbeinig, gehörnt und durchtrieben bis ins Mark. Was einst Nachtelf "
              .. "war, hat sich der Verderbnis verschrieben und genießt jede Bosheit. "
              .. "Sein Lachen ist das Letzte, was man hören will.",
        attrs  = {
            { "Typ",        "Dämon" },
            { "Gefahr",     "Mäßig - hoch" },
            { "Lebensraum", "Verdorbene Wälder" },
            { "Verhalten",  "Hinterhältig, magisch" },
            { "Achtung",    "Flucht und Fluch im Wechsel" },
        },
    },
}

----------------------------------------------------------------------
-- FORSCHUNG: je mehr man von einer Art erlegt, desto mehr Chronik-Wissen
-- schaltet frei (lore-getreu zur Warcraft-Geschichte). Schwellen = Erlegungen.
-- BESTIARY_TIERS[1]=0 => Basis-Notiz (e.lore) bei Erstsichtung; danach die
-- drei Chronik-Einträge bei 3 / 10 / 25 Erlegungen.
----------------------------------------------------------------------
ns.BESTIARY_TIERS = { 0, 3, 10, 25 }

ns.BESTIARY_STUDY = {
    fishman = {
        "Ihre gurgelnde Sprache - das berüchtigte »Mrrglglgl« - ist mehr als Lärm: Murlocs verständigen sich damit erstaunlich koordiniert und rufen blitzschnell ihr ganzes Rudel herbei.",
        "Gelehrte streiten, ob Murlocs zu den ältesten Völkern Azeroths zählen. Sicher ist nur: Man findet sie an Küsten rund um die Welt, von Westfall bis an fremdeste Gestade.",
        "Manche Murloc-Stämme verehren finstere Mächte aus der Tiefe und stehen in dunkler Verbindung zu den Naga und noch älteren Schrecken der Meere.",
    },
    kobold = {
        "Ihr trotziges »Ihr nehmt keine Kerze!« ist berüchtigt. Die Kerze auf dem Kopf ist kein Schmuck, sondern Grubenlicht - Kobolde scheuen die Dunkelheit nicht, sie schuften darin.",
        "Kobolde graben zwanghaft nach Erz und Mineralien. Wo sie sich einnisten, ist eine Mine schnell verseucht - Bergbaugilden zahlen gut für ihre Vertreibung.",
        "Trotz ihrer Feigheit sind Kobold-Baue überraschend tief verzweigt. Wer zu weit gräbt, stößt auf immer größere Schwärme - und manchmal auf das, wovor selbst Kobolde fliehen.",
    },
    gnoll = {
        "Ihr meckerndes Lachen begleitet jeden Hieb. Gnolle leben in losen Rudeln und plündern Reisende, Höfe und Karawanen entlang der Wege.",
        "Stämme wie die Riedklauen Westfalls folgen oft einem größeren, stärkeren Anführer. Fällt er, zerfällt das Rudel rasch in zänkische Einzelgänger.",
        "Gnolle sind keine bloßen Tiere - sie schmieden Waffen, schlagen Lager und kennen einfache Taktik. Diese Mischung aus Hyäne und List wurde schon manchem zum Verhängnis.",
    },
    wolf = {
        "Im Rudel jagen Wölfe nach klarer Ordnung: hetzen, umkreisen, reißen. Das Heulen hält das Rudel über weite Strecken zusammen.",
        "In Azeroths Wildnis dienen viele Wölfe Jägern und Orcs als treue Begleiter - gezähmt loyal, wild jedoch ein gefürchteter Räuber der Wälder.",
        "Manche Schläge sind weit größer und gerissener als gewöhnliche Wölfe. Die Worge des Dämmerwalds zeigen, wie nah Wolf und Fluch beieinanderliegen.",
    },
    bear = {
        "Bären sind Einzelgänger und meiden den Kampf - bis Reviergrenzen oder Junge bedroht sind. Dann kennen sie keine Gnade.",
        "In den Wäldern gelten Bären als Sinnbild roher Naturkraft. Nachtelfen-Druiden ehren sie und nehmen im Kampf ihre Gestalt an.",
        "Uralte Bärenahnen - Geister der Wildnis - sollen tief in den Wäldern hausen, weit größer und klüger als jedes gewöhnliche Tier.",
    },
    boar = {
        "Eber sind Pflanzenfresser, doch jähzornig - eine falsche Bewegung, und der gesenkte Kopf mit den Hauern wird zur Waffe.",
        "In den Ebenen der Tauren gilt die Eberjagd als ehrenvoller Ritus, der Mut und Geschick des Jägers beweist.",
        "Manche Eber wachsen zu gewaltiger Größe - die Großeber und uralten Keiler der Wildnis fürchtet selbst ein erfahrener Jäger.",
    },
    spider = {
        "Riesenspinnen lähmen ihre Beute mit Gift und betten sie in Gespinste, um in Ruhe zu fressen. Ihre Netze durchziehen Höhlen und vergessene Winkel.",
        "In Düsterbruch und den dunklen Wäldern wachsen sie zu monströser Größe. Wo eine sitzt, hängen meist Dutzende Eierkokons in der Finsternis.",
        "Spinnenartige Schrecken lauern überall in Azeroth - von den Höhlen Teldrassils bis in eisige Tiefen, wo weit Größeres webt als bloße Spinnen.",
    },
    defias = {
        "Die Defias-Bruderschaft waren einst die Steinmetze, die Sturmwind nach dem Krieg wieder aufbauten - um ihren Lohn geprellt, schworen sie Rache.",
        "Angeführt von Edwin VanCleef wurde aus betrogenen Handwerkern ein schlagkräftiges Verbrechersyndikat, das ganz Westfall im Griff hält.",
        "In den Tiefen der Todesminen bauen die Defias an einem gewaltigen Belagerungsschiff - ihr Groll richtet sich gegen Sturmwind selbst.",
    },
    skeleton = {
        "Skelette sind willenlose Hüllen, von Nekromantie aufgerichtet. Sie bewachen Krypten und Friedhöfe, ohne je zu ermüden.",
        "Viele dienten einst der Geißel oder uralten Flüchen. Der dunkle Wille, der sie hält, sitzt selten im Knochen - sondern in einem Meister dahinter.",
        "Zerschlägt man die Gebeine, ist der Spuk oft nur vertagt: Solange die dunkle Magie quillt, richtet sich neues Gerippe aus altem Staub auf.",
    },
    ghoul = {
        "Ghule sind aus Leichen erschaffene Fresser, getrieben von unstillbarem Hunger nach lebendem Fleisch.",
        "Sie sind das Fußvolk der Geißel - in Massen losgelassen, um Lordaeron und die Pestländer zu überrennen.",
        "Manche Ghule behalten Fetzen ihres einstigen Verstandes - ein Funke Bewusstsein im rasenden Hunger macht sie nur grausiger.",
    },
    wraith = {
        "Schemen sind körperlose Reste gequälter Seelen, an verfluchte Orte gebunden. Ihre Berührung raubt Wärme und Lebenskraft.",
        "Besonders im Dämmerwald, wo dunkle Magie das Land vergiftete, gehen sie um - Echos derer, die dort eines unguten Todes starben.",
        "Klingen finden kaum Halt in ihrem Nebel; erst Licht oder geweihte Magie löst sie auf - bis der Fluch neue Schemen gebiert.",
    },
    worgen = {
        "Worgen sind keine bloßen Bestien, sondern Opfer eines uralten Fluchs, der Mensch und Wolf verschmilzt.",
        "Im Dämmerwald wurden sie vom Nachtbann-Zirkel beschworen - eine Beschwörung, die rasch außer Kontrolle geriet.",
        "Der Fluch stammt von den Druiden der Sense und ihrem Pakt mit uralten Mächten. Wer gebissen wird, läuft Gefahr, selbst zur Bestie zu werden.",
    },
    ogre = {
        "Oger sind brutal und träge zugleich; rohe Kraft ersetzt ihnen jede Feinheit. Ein einziger Keulenhieb genügt oft.",
        "Einst dienten Oger der alten Horde als Schlachtvieh - von den Orcs aus einer anderen Welt, Draenor, mitgebracht.",
        "Manche Oger tragen zwei Köpfe und werden zu Maguren - Magier von erstaunlicher, wenn auch wahnsinniger Begabung.",
    },
    raptor = {
        "Raptoren jagen in koordinierten Rudeln und umkreisen ihre Beute - die Sichelkralle ist ihre tödlichste Waffe.",
        "Die Trolle der Echsenkessel zähmen Raptoren als Reittiere und Kampfbestien - eine uralte, blutige Bindung.",
        "Manche Stämme verehren gewaltige Raptoren als heilige Tiere; ihre Anführer reiten Bestien von erschreckender Größe.",
    },
    troll = {
        "Trolle regenerieren Wunden mit unheimlicher Geschwindigkeit - nur Feuer hält ihre Heilkraft sicher auf.",
        "Waldtrolle wie die Amani hegen uralten Hass auf Elfen und Menschen, seit ihr einst riesiges Reich zerschlagen wurde.",
        "Ihre Voodoo-Priester rufen Loa und finstere Geister an; hinter dem Aberglauben steckt echte, gefährliche Macht.",
    },
    naga = {
        "Naga waren einst hochgeborene Nachtelfen, die beim Untergang von Zin-Azshari in den Fluten versanken - und verwandelt zurückkehrten.",
        "Königin Azshara herrscht bis heute über sie, aus den Tiefen des Mahlstroms. Ihr Hochmut überdauerte zehntausend Jahre unter Wasser.",
        "Naga dienen alten Mächten und graben nach versunkenen Artefakten der Vergangenheit - ihre Rückkehr an die Küsten verheißt selten Gutes.",
    },
    harpy = {
        "Harpyien sind diebische Schwarmwesen, die aus der Luft angreifen und alles Glänzende forttragen.",
        "In Kalimdor gelten sie als Plage der Nachtelfen; Sippen wie die Windklingen nisten auf unzugänglichen Klippen.",
        "Der Legende nach entstammen sie verfluchten Töchtern einer alten Halbgöttin - ihr Hass auf Schönheit und Ordnung ist uralt.",
    },
    satyr = {
        "Satyrn waren einst Nachtelfen, die sich dem Verrat verschrieben und im Pakt mit der Brennenden Legion ihre Gestalt verloren.",
        "Sie meistern dunkle Magie, fluchen und schwächen ihre Feinde aus dem Hinterhalt - reine Bosheit aus Lust an der Verderbnis.",
        "Viele folgen noch immer Xavius, dem ersten Satyr; ihre verdorbenen Haine sind offene Wunden im Leib der Wälder.",
    },
}

-- Wie viele Stufen sind bei dieser Erlegungs-Zahl frei (1..#TIERS)?
function ns:BestiaryUnlocked(kills)
    local u = 1
    for i = 1, #ns.BESTIARY_TIERS do
        if (kills or 0) >= ns.BESTIARY_TIERS[i] then u = i end
    end
    return u
end

-- Nächste Schwelle (Erlegungen) oder nil, wenn voll erforscht.
function ns:BestiaryNextThreshold(kills)
    local u = ns:BestiaryUnlocked(kills)
    return ns.BESTIARY_TIERS[u + 1]
end

----------------------------------------------------------------------
-- INDEX + DB-ZUGRIFF
----------------------------------------------------------------------
local function buildIndex()
    if ns._bestIndex then return ns._bestIndex end
    local idx = { byKey = {}, names = {} }
    for _, e in ipairs(ns.BESTIARY) do
        idx.byKey[e.key] = e
        if e.match and e.match.names then
            for _, n in ipairs(e.match.names) do
                idx.names[#idx.names + 1] = { pat = n:lower(), entry = e }
            end
        end
    end
    ns._bestIndex = idx
    return idx
end

local function db()
    local c = LivingAzerothCharDB
    if not c then return nil end
    c.bestiary = c.bestiary or {}
    return c.bestiary
end

local function dayNow()
    local st = LivingAzerothCharDB and LivingAzerothCharDB.stats
    local born = (st and st.born) or time()
    return math.floor((time() - born) / 86400) + 1
end

-- Wildtier-Familie (vom Spiel lokalisiert geliefert) -> Bestiarium-Schlüssel.
-- Fängt JEDES Wildtier ab, egal wie der Mob konkret heißt ("Giftweberspinne",
-- "Grüner Emerit" usw.) - der Name muss die Gattung nicht enthalten.
local FAMILY_KEY = {
    ["wolf"] = "wolf", ["bär"] = "bear", ["bear"] = "bear",
    ["spinne"] = "spider", ["spider"] = "spider",
    ["eber"] = "boar", ["boar"] = "boar",
    ["raptor"] = "raptor",
    -- zweite Welle: Wildtier-Familien -> Gattungs-Tafeln (aus LA_Bestiary_Extra)
    ["katze"] = "cat", ["cat"] = "cat",
    ["schlange"] = "serpent", ["serpent"] = "serpent", ["windnatter"] = "windserpent",
    ["schildkröte"] = "turtle", ["turtle"] = "turtle",
    ["hyäne"] = "hyena", ["hyena"] = "hyena",
    ["gorilla"] = "gorilla",
    ["strauchläufer"] = "tallstrider", ["tallstrider"] = "tallstrider",
    ["fledermaus"] = "bat", ["bat"] = "bat",
    ["krokilisk"] = "krokilisk", ["crocolisk"] = "krokilisk",
    ["basilisk"] = "basilisk",
    ["kodo"] = "kodo",
    ["skorpid"] = "scorpid", ["scorpid"] = "scorpid",
    ["käfer"] = "insect", ["wespe"] = "insect",
    ["geier"] = "carrionbird", ["aasvogel"] = "carrionbird", ["carrion bird"] = "carrionbird",
    -- dritte Welle (v0.31): weitere Wildtier-/Bestien-Familien -> Gattungs-Tafeln (aus LA_Bestiary_Extra)
    ["krebs"] = "crab", ["crab"] = "crab",
    ["eule"] = "owl", ["owl"] = "owl", ["raubvogel"] = "owl", ["bird of prey"] = "owl",
    ["windschlange"] = "windserpent", ["wind serpent"] = "windserpent",
    ["chimära"] = "chimaera", ["chimäre"] = "chimaera", ["chimaera"] = "chimaera",
    ["teufelssaurier"] = "devilsaur", ["devilsaur"] = "devilsaur",
    ["kernhund"] = "corehound", ["core hound"] = "corehound",
    ["silithid"] = "silithid",
}

-- Laufzeit-Cache: einmal über Familie/Name aufgelöste Mob-Namen merken, damit
-- spätere Erlegungen (Combat-Log liefert nur den Namen) korrekt mitzählen.
local nameCache = {}

-- Komposita-bewusst: deutsche Mob-Namen kleben den Typ ans Wort-ENDE
-- ("Schwarzbär", "Gebirgseber") oder an den Anfang ("Spinnenbrut"). Wir zerlegen
-- den Namen in Wörter (Umlaut-Bytes inklusive) und treffen nur, wenn ein Wort mit
-- dem Muster BEGINNT, ENDET oder gleich ist. Damit matcht "Eber" NICHT mehr
-- mitten in "Giftweberspinne".
local function tokenMatch(low)
    local toks = {}
    for w in low:gmatch("[%a\128-\255]+") do toks[#toks + 1] = w end
    for _, m in ipairs(buildIndex().names) do
        local pat, plen = m.pat, #m.pat
        for _, tok in ipairs(toks) do
            if tok == pat
                or (#tok > plen and (tok:sub(1, plen) == pat or tok:sub(-plen) == pat)) then
                return m.entry
            end
        end
    end
    return nil
end

local function matchByName(name)
    if not name then return nil end
    local low = name:lower()
    local cached = nameCache[low]
    if cached then return cached end
    return tokenMatch(low)
end

-- Auflösung über ein echtes Unit-Token (Ziel): erst Name, dann Wildtier-Familie.
-- Familie nur für Wildtiere verfügbar (sonst nil) - deckt aber alle Bestien ab.
local function entryForUnit(unit)
    local name = UnitName(unit)
    local e = matchByName(name)
    if e then return e end
    local fam = UnitCreatureFamily and UnitCreatureFamily(unit)
    if fam then
        local key = FAMILY_KEY[fam:lower()]
        if key then
            local idx = buildIndex().byKey[key]
            if idx and name then nameCache[name:lower()] = idx end
            return idx
        end
    end
    return nil
end

----------------------------------------------------------------------
-- API
----------------------------------------------------------------------
-- DYNAMISCHES BESTIARIUM: JEDER eigenständig benannte NPC ist ein EIGENER
-- Eintrag (wie eine Landkarte, die man aufdeckt). Skizze + Chronik-Lore kommen
-- aus der erkannten Gattung (z.B. Spinnen-NPCs nutzen die Spinnen-Tafel), der
-- Eintrag selbst ist aber pro Name - "Grüner Emerit" und "Giftweberspinne" sind
-- zwei Seiten. Keine 5000 fixen Einträge: das Buch füllt sich live.

-- Generische Tafel für (noch) nicht einordbare Wesen (Golems, Elementare, ...).
ns.BESTIARY_UNKNOWN = {
    key = "unknown", name = "Unbekanntes Wesen", latin = "Creatura Ignota",
    family = "noch unbestimmt",
    tex = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\unknown",
    lore = "Ein Wesen, das sich (noch) keiner bekannten Gattung zuordnen lässt. "
        .. "Vielleicht bringen weitere Begegnungen Klarheit - oder es bleibt ein "
        .. "Rätsel deiner Reise.",
    attrs = { { "Typ", "noch unbestimmt" } },
}

-- Gattungs-Vorlage (Skizze/Lore/Attrs) zu einem Schlüssel; sonst die Unbekannt-Tafel.
function ns:BestiaryTemplate(key)
    if key then
        local t = buildIndex().byKey[key]
        if t then return t end
    end
    return ns.BESTIARY_UNKNOWN
end

-- Schlüssel der erkannten Gattung (oder nil) - über Unit (Name + Wildtier-Familie).
local function keyForUnit(unit)
    local e = entryForUnit(unit)
    return e and e.key or nil
end
-- ... oder nur über den Namen (Combat-Log liefert kein Unit).
local function keyForName(name)
    local e = matchByName(name)
    return e and e.key or nil
end

-- Aktuelle Zone in die "gesehen in"-Liste des Eintrags aufnehmen (akkumuliert -
-- das Buch kennt nur Orte, an denen DU das Wesen wirklich angetroffen hast).
local function markZone(rec)
    if not rec then return end
    local z = (GetRealZoneText and GetRealZoneText()) or nil
    if z and z ~= "" then rec.zones = rec.zones or {}; rec.zones[z] = true end
end

-- Eintrag anlegen/aktualisieren. Schlüssel = klein geschriebener NPC-Name.
local function upsertBeast(name, key, level, ctype)
    local d = db(); if not d or not name or name == "" then return end
    local id = name:lower()
    local rec = d[id]
    if not rec then
        rec = {
            name      = name,
            fam       = key,            -- Gattungs-Schlüssel (nil = noch unbekannt)
            ctype     = ctype,          -- Kreaturentyp vom Spiel (Humanoid/Wildtier/...)
            firstDay  = dayNow(),
            firstZone = (GetRealZoneText and GetRealZoneText()) or "?",
            zones     = {},             -- alle selbst gesehenen Orte
            count     = 0,
        }
        d[id] = rec
        ns.Print(("|cffd4a017Bestiarium:|r Neuer Eintrag - %s."):format(name))
        if ns.LogEvent then ns:LogEvent(("Im Bestiarium verzeichnet: %s."):format(name)) end
        if ns.RefreshBestiary then ns:RefreshBestiary() end
    else
        if key then rec.fam = key end   -- spätere/bessere Erkennung: immer auf aktuellen Match
        if ctype and not rec.ctype then rec.ctype = ctype end
        if not rec.name then rec.name = name end
    end
    markZone(rec)
    if level and level > 0 then rec.lastLevel = level end
    return rec
end

-- Fähigkeits-Erfassung: was eine Kreatur im Kampf wirkt, wird ihr zugeschrieben
-- (nur für bereits verzeichnete Wesen - also solche, die du selbst angetroffen hast).
local ABILITY_SUBS = {
    SPELL_CAST_SUCCESS = true, SPELL_CAST_START = true, SPELL_AURA_APPLIED = true,
    SPELL_DAMAGE = true, RANGE_DAMAGE = true, SPELL_HEAL = true, SPELL_MISSED = true,
}
local MAX_ABILITIES = 16
local function recordAbility(srcName, spellName)
    local d = db(); if not d then return end
    local rec = d[srcName:lower()]
    if not rec then return end
    rec.abilities = rec.abilities or {}
    if rec.abilities[spellName] == nil then
        local n = 0; for _ in pairs(rec.abilities) do n = n + 1 end
        if n >= MAX_ABILITIES then return end
        rec.abilities[spellName] = true
        if ns.RefreshBestiary then ns:RefreshBestiary() end
    end
end

-- Debug/Vorschau: je ein Beispiel-Eintrag pro bekannter Gattung.
function ns:BestiaryRevealAll()
    for _, e in ipairs(ns.BESTIARY) do upsertBeast(e.name, e.key, nil, nil) end
    ns.Print("Bestiarium: je ein Vorschau-Eintrag pro Gattung freigeschaltet.")
end

-- Zurücksetzen: löscht alle verzeichneten Wesen.
function ns:BestiaryReset()
    local c = LivingAzerothCharDB
    if c then c.bestiary = {} end
    if ns.RefreshBestiary then ns:RefreshBestiary() end
    ns.Print("Bestiarium: alle Einträge zurückgesetzt.")
end

-- Heilt Alt-Datensätze: löst jeden verzeichneten Namen erneut gegen den AKTUELLEN
-- Index auf, damit neue Einträge/Keywords (Kleintiere, Verlies-Bosse, Stitches,
-- Splitterfäuste->Oger ...) rückwirkend greifen, ohne dass man neu erlegen muss.
function ns:BestiaryReresolve()
    local d = db(); if not d then return 0 end
    local n = 0
    for id, rec in pairs(d) do
        local k = keyForName(rec.name or id)
        if k and rec.fam ~= k then rec.fam = k; n = n + 1 end
    end
    if n > 0 and ns.RefreshBestiary then ns:RefreshBestiary() end
    return n
end

----------------------------------------------------------------------
-- SAMMLUNGS-FORTSCHRITT & TROPHÄEN
----------------------------------------------------------------------
local MILESTONES = {
    { id="g10",   kind="genera", at=10,   text="10 Gattungen entdeckt" },
    { id="g25",   kind="genera", at=25,   text="25 Gattungen entdeckt" },
    { id="g50",   kind="genera", at=50,   text="50 Gattungen entdeckt" },
    { id="k100",  kind="kills",  at=100,  text="100 Erlegungen" },
    { id="k500",  kind="kills",  at=500,  text="500 Erlegungen" },
    { id="k1000", kind="kills",  at=1000, text="1000 Erlegungen" },
    { id="stage3",kind="stage3", at=1,    text="Erste Gattung vollständig erforscht" },
}
local function genusKills()
    local d = db(); local gk, kills = {}, 0
    if d then for _, rec in pairs(d) do
        local k = ns.BestiaryResolveKey and ns:BestiaryResolveKey(rec) or rec.fam
        kills = kills + (rec.count or 0)
        if k and k ~= "unknown" and k ~= "wildtier" then gk[k] = (gk[k] or 0) + (rec.count or 0) end
    end end
    return gk, kills
end
function ns:BestiaryProgress()
    local gk, kills = genusKills()
    local g = 0; for _ in pairs(gk) do g = g + 1 end
    local t3 = (ns.LEX_TIERS and ns.LEX_TIERS[3]) or 20
    local stage3 = false
    for _, v in pairs(gk) do if v >= t3 then stage3 = true; break end end
    return g, kills, stage3
end
function ns:BestiaryCheckMilestones(announce)
    local c = LivingAzerothCharDB; if not c then return end
    c.bestiaryTrophies = c.bestiaryTrophies or {}
    local g, kills, stage3 = ns:BestiaryProgress()
    for _, m in ipairs(MILESTONES) do
        local hit = (m.kind == "genera" and g >= m.at)
                 or (m.kind == "kills"  and kills >= m.at)
                 or (m.kind == "stage3" and stage3)
        if hit and not c.bestiaryTrophies[m.id] then
            c.bestiaryTrophies[m.id] = true
            if announce then
                ns.Print(("|cffd4a017Trophäe errungen:|r %s."):format(m.text))
                if ns.LogEvent then ns:LogEvent(("Bestiarium-Trophäe: %s."):format(m.text)) end
            end
        end
    end
end
function ns:BestiaryTrophyList()
    local c = LivingAzerothCharDB; local tro = (c and c.bestiaryTrophies) or {}
    local earned = {}
    for _, m in ipairs(MILESTONES) do if tro[m.id] then earned[#earned+1] = m.text end end
    return earned, #MILESTONES
end

----------------------------------------------------------------------
-- ERFASSUNG: Begegnung über Target, Erlegen über Combat-Log
----------------------------------------------------------------------
-- Erzfeind-Tracking: wer DICH am haertesten/knappsten erwischt hat.
local playerGUID
local DMG_SUBS = { SWING_DAMAGE=true, SPELL_DAMAGE=true, RANGE_DAMAGE=true, SPELL_PERIODIC_DAMAGE=true }
local function recordPlayerHit(srcName, amount)
    if not srcName or not amount or amount <= 0 then return end
    local rec = upsertBeast(srcName, keyForName(srcName), nil, nil)
    if not rec then return end
    if amount > (rec.maxHit or 0) then rec.maxHit = amount end
    local hp    = UnitHealth and UnitHealth("player")
    local hpmax = UnitHealthMax and UnitHealthMax("player")
    if hp and hpmax and hpmax > 0 then
        local pct = math.floor(hp / hpmax * 100 + 0.5)
        if not rec.lowPct or pct < rec.lowPct then rec.lowPct = pct end
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
f:RegisterEvent("PLAYER_LOGIN")
f:SetScript("OnEvent", function(_, event)
    if event == "PLAYER_LOGIN" then
        playerGUID = UnitGUID and UnitGUID("player")
        if ns.BestiaryReresolve then ns:BestiaryReresolve() end
        if ns.BestiaryCheckMilestones then ns:BestiaryCheckMilestones(false) end
        return
    end
    if event == "PLAYER_TARGET_CHANGED" then
        if UnitExists("target") and not UnitIsPlayer("target") and UnitCanAttack("player", "target") then
            local ctype = UnitCreatureType and UnitCreatureType("target")
            upsertBeast(UnitName("target"), keyForUnit("target"),
                        UnitLevel and UnitLevel("target") or nil, ctype)
        end
    elseif event == "COMBAT_LOG_EVENT_UNFILTERED" then
        local _, sub, _, srcGUID, srcName, _, _, destGUID, destName, _, _, _, spellName = CombatLogGetCurrentEventInfo()
        -- nur echte Kreaturen (keine Spieler/Pets) verzeichnen
        if sub == "PARTY_KILL" and destName and destGUID and destGUID:find("^Creature") then
            local rec = upsertBeast(destName, keyForName(destName), nil, nil)
            if rec then
                rec.count = (rec.count or 0) + 1
                if ns.RefreshBestiary then ns:RefreshBestiary() end
                if ns.BestiaryCheckMilestones then ns:BestiaryCheckMilestones(true) end
            end
        elseif ABILITY_SUBS[sub] and spellName and srcName and srcGUID and srcGUID:find("^Creature") then
            recordAbility(srcName, spellName)   -- Fähigkeit der verzeichneten Kreatur zuschreiben
        end
        if DMG_SUBS[sub] and destGUID and playerGUID and destGUID == playerGUID
           and srcGUID and srcName and srcGUID:find("^Creature") then
            local info = { CombatLogGetCurrentEventInfo() }
            local amount = (sub == "SWING_DAMAGE") and info[12] or info[15]
            recordPlayerHit(srcName, amount)
        end
    end
end)
