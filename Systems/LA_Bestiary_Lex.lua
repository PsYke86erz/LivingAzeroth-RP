-- LA_Bestiary_Lex.lua  (NEU in v0.32)
-- Echtes Kreaturen-LEXIKON je FAMILIE (nicht je Einzeltier). Strukturierter,
-- in drei Stufen gestaffelter Inhalt, der mit der Kill-Zahl der Familie aufdeckt.
-- Wird additiv geladen (nach LA_Bestiary / _Extra). Die UI (LA_Bestiarium.lua)
-- nutzt diese Tabelle, wenn fuer einen Familien-Schluessel ein Eintrag existiert;
-- sonst faellt sie auf die alte lore/attrs/study-Darstellung zurueck.
--
-- Felder je Familie (alle familienbezogen formuliert):
--   Stufe 1 (ab Entdeckung):  classification ("Aus der Familie der ..."), appearance, distribution
--   Stufe 2 (ab 5 Erlegungen): behavior, strengths, weaknesses, danger (Gattungs-Spannweite)
--   Stufe 3 (ab 20 Erlegungen): origin, history
-- Noch nicht freigeschaltete Stufen zeigt die UI als "???".

local ADDON, ns = ...

----------------------------------------------------------------------
-- STAFFELUNG: 3 Stufen, an die summierte Kill-Zahl der FAMILIE gekoppelt.
----------------------------------------------------------------------
ns.LEX_TIERS = { 0, 5, 20 }   -- Stufe 1 ab Entdeckung, 2 ab 5, 3 ab 20 Erlegungen

function ns:LexStage(kills)
    local s = 1
    for i = 1, #ns.LEX_TIERS do
        if (kills or 0) >= ns.LEX_TIERS[i] then s = i end
    end
    return s            -- 1..3
end

function ns:LexNextThreshold(kills)
    local s = ns:LexStage(kills)
    return ns.LEX_TIERS[s + 1]   -- nil = voll erforscht
end

----------------------------------------------------------------------
-- INHALT (Welle 1 von ~6: 10 Familien). Schluessel = Bestiarium-Familienschluessel.
----------------------------------------------------------------------
ns.BESTIARY_LEX = ns.BESTIARY_LEX or {}
local LEX = ns.BESTIARY_LEX

LEX.wolf = {
    classification = "Aus der Familie der Wölfe – Raubtiere (Säuger), die zähmbaren Wildtiere des Jägers.",
    appearance  = "Schlanke, muskulöse Vierbeiner mit dichtem Fell von Grau über Schwarz bis Winterweiß, kräftigem Kiefer und stehenden Ohren. Größe und Färbung wechseln mit der Region.",
    distribution= "In fast jeder Klimazone Azeroths: die Wälder von Elwynn und Dun Morogh, die Steppen Kalimdors, das eisige Alterac und Winterquell.",
    behavior    = "Rudeljäger mit klarer Rangordnung; sie hetzen, umkreisen und reißen gemeinsam. Das Heulen hält das Rudel über weite Strecken zusammen und ruft Verstärkung.",
    strengths   = "Schnelligkeit, Ausdauer und Überzahl; ein geführtes Rudel ermüdet die Beute, statt sie offen zu stellen. Gezähmt teilen Wölfe ihr »Wütendes Heulen«, das Verbündete stärkt.",
    weaknesses  = "Einzeln berechenbar und kaum ein Gegner; ohne Rudel verlieren sie ihren größten Vorteil. Feuer und gehaltene Formation brechen ihre Hetz-Taktik.",
    danger      = "Als Familie gering bis ernst: ein einzelner Wolf ist Beiwerk, ein Rudel im freien Feld eine echte Bedrohung – die Gefahr skaliert mit der Zahl.",
    origin      = "Wölfe gehören zu den Urtieren Azeroths und sind tief mit Orcs und Tauren verwoben: der Frostwolfklan ritt und ehrte sie, Jäger zähmen sie seit jeher als treue Gefährten.",
    history     = "Aus Wölfen gingen durch Fluch und Magie die Worge hervor – die Bestien des Dämmerwalds zeigen, wie nah Wolf und Ungeheuer liegen. In der Wildnis gelten uralte, riesige Leitwölfe als Geister ihrer Art.",
}

LEX.bear = {
    classification = "Aus der Familie der Bären – kräftige Raubtiere (Säuger), durch Jäger zähmbar.",
    appearance  = "Massige Pelztiere mit breitem Schädel, schweren Tatzen und Schulterbuckel; von braunen Waldbären bis zu schwarzen und eisgrauen Hochlandschlägen.",
    distribution= "Wälder und Höhlen rund um Azeroth: Elwynn, Dun Morogh, Tirisfal, das Eschental, das Hochland und die kalten Nordwälder.",
    behavior    = "Einzelgänger und territorial; meist träge, bis Revier oder Junge bedroht sind. Dann zählt rohe Kraft und der Tatzenhieb.",
    strengths   = "Enorme Körperkraft und Zähigkeit, überraschend schnell auf kurze Distanz. Gezähmt sind sie zähe Beschützer mit dickem Fell.",
    weaknesses  = "Schwach im Ausdauerlauf und leicht auf Distanz zu halten; kämpfen allein, ohne Rudelhilfe. Reizbar, aber nicht listig.",
    danger      = "Als Familie mäßig, aus der Nähe hoch: ein gereizter Bär überwältigt einen unvorbereiteten Reisenden schnell.",
    origin      = "Bären sind ein Sinnbild roher Naturkraft. Nachtelfen-Druiden verehren sie und nehmen im Kampf Bärengestalt an; der Halbgott Ursoc gilt als ihr Urahn.",
    history     = "Uralte Bärenahnen – Geister der Wildnis – sollen tief in den Wäldern hausen, weit größer und klüger als jedes gewöhnliche Tier. In Düsterbruch wandelt der Geist Ursocs bis heute.",
}

LEX.boar = {
    classification = "Aus der Familie der Eber – jähzornige Wildtiere (Säuger), zähmbar.",
    appearance  = "Borstige, gedrungene Tiere mit Hauern und niedrigem Schwerpunkt; vom kleinen Frischling bis zum narbigen Großeber und Keiler.",
    distribution= "Lichtungen, Wälder und Ebenen fast überall – besonders Elwynn, Westfall, das Brachland und Mulgore.",
    behavior    = "Pflanzenfresser, aber reizbar und stur; gesenkter Kopf, dann ein gerader Sturmangriff. Sie weichen nicht aus, sie rammen.",
    strengths   = "Überraschende Wucht im Ansturm, dicke Haut und scharfe Hauer. Genügsam – gezähmte Eber fressen praktisch alles.",
    weaknesses  = "Gradlinig und vorhersehbar; kein Rudeltaktiker. Aus der Distanz gut auszumanövrieren.",
    danger      = "Als Familie gering, im Ansturm aber schmerzhaft: einzelne Großeber setzen einem niedrigstufigen Abenteurer ernsthaft zu.",
    origin      = "Eber sind klassisches Jagdwild. In den Ebenen der Tauren gilt die Eberjagd als ehrenvoller Reife-Ritus für junge Jäger.",
    history     = "Der Eber-Halbgott Agamaggan, dessen Dornen aus seinem Blut sprossen, prägt das Bild des Ebers – die Schweinsorks (Quilboar) beten ihn an. Manche Großeber wachsen zu legendärer Größe.",
}

LEX.spider = {
    classification = "Aus der Familie der Spinnen – Gliederfüßer, als »Spinnen«-Begleiter zähmbar.",
    appearance  = "Achtbeinige Lauerjäger mit gedrungenem Leib, vielen Augen und Beißklauen; von handgroß bis hundegroß, oft dunkel und behaart.",
    distribution= "Höhlen, Wälder und Ruinen weltweit: Teldrassil, der Dämmerwald, Düsterbruch, das Schlingendorntal und vergessene Verliese.",
    behavior    = "Geduldige Lauerjäger, die Netze spinnen, warten und zuschlagen, wenn das Netz zittert. Sie lähmen mit Gift und fressen in Ruhe.",
    strengths   = "Lähmendes Gift, Netze zum Fixieren der Beute und oft Auftreten in Menge. Gezähmt teilen sie ein »Netz«, das Gegner festhält.",
    weaknesses  = "Zerbrechlicher Chitinpanzer; Flächenschaden räumt die Brut schnell ab. Wenig Eigenheilung.",
    danger      = "Als Familie mäßig: das Gift schwächt mehr als der Biss, und selten ist nur eine da – die Gefahr liegt in der Zahl.",
    origin      = "Riesenspinnen sind ein Urbild des Schreckens in der Wildnis. In Düsterbruch und Teldrassil wachsen sie zu monströser Größe heran.",
    history     = "Spinnenartige Schrecken durchziehen ganz Azeroth bis hinab zu den nerubischen Reichen des Nordens – in eisigen Tiefen webt weit Größeres als bloße Spinnen.",
}

LEX.fishman = {
    classification = "Aus der Familie der Murlocs – amphibische Humanoide der Küsten.",
    appearance  = "Aufrecht gehende Fischmenschen mit Kiemen, Flossen und großen Mäulern; meist grün, blau oder grau, oft mit Speeren bewaffnet.",
    distribution= "Küsten, Sümpfe und Seeufer rund um die Welt – von Westfall und dem Schlingendorntal bis an fremdeste Gestade.",
    behavior    = "Rudeltiere, territorial und schnell alarmiert; ihre gurgelnde Sprache ruft koordiniert das ganze Lager herbei. Wer einen stört, weckt selten nur einen.",
    strengths   = "Überzahl, blitzschnelle Alarmierung und der Rückzug ins Wasser. Manche Stämme setzen Magie und Netze ein.",
    weaknesses  = "Einzeln schwach und feige; an Land langsamer. Lager lassen sich mit Vorsicht einzeln abtragen.",
    danger      = "Als Familie mäßig, im Rudel hoch: das Problem ist nie der eine Murloc, sondern die fünf, die er herbeiruft.",
    origin      = "Murlocs sind ein altes, weitverbreitetes Volk; Gelehrte streiten, ob sie zu den ältesten Bewohnern Azeroths zählen oder mit den N'raqi der Tiefe in Verbindung stehen.",
    history     = "Manche Murloc-Stämme verehren finstere Mächte aus dem Meer und stehen den Naga und noch älteren Schrecken der Tiefe nahe. Ihr »Mrrglglgl« ist berüchtigt.",
}

LEX.kobold = {
    classification = "Aus der Familie der Kobolde – kleine Höhlen-Humanoide.",
    appearance  = "Scheue, rattenartige Wesen mit gebeugter Haltung und einer brennenden Kerze auf dem Kopf – ihrem Grubenlicht.",
    distribution= "Minen, Höhlen und Stollen, vor allem im Wald von Elwynn, in Dun Morogh und überall, wo nach Erz gegraben wird.",
    behavior    = "Zwanghafte Gräber, feige im Einzelnen; sie fliehen, sobald die Übermacht fehlt, und kommen im Schwarm zurück.",
    strengths   = "Zahl und Heimvorteil im engen Stollen; in der Menge überrennen sie Eindringlinge.",
    weaknesses  = "Schwach, feige und schlecht bewaffnet; einzeln kaum eine Gefahr. Panik treibt sie auseinander.",
    danger      = "Als Familie gering – lästig im Schwarm, in der Mine schnell zu viele auf einmal.",
    origin      = "Kobolde sind eine Plage der Bergbaugilden; ihr trotziges »Ihr nehmt keine Kerze!« ist sprichwörtlich geworden.",
    history     = "Ihre Baue verzweigen sich überraschend tief. Wer zu weit gräbt, stößt auf immer größere Schwärme – und manchmal auf das, wovor selbst Kobolde fliehen.",
}

LEX.gnoll = {
    classification = "Aus der Familie der Gnolle – hyänenartige Humanoide.",
    appearance  = "Hyänenköpfige, bucklige Plünderer mit zottigem Fell, bewaffnet mit groben Knüppeln und Äxten.",
    distribution= "Wegränder, Ebenen und Wälder: Wald von Elwynn, Westfall, Rotkammgebirge, Silberwald und das Hügelland.",
    behavior    = "Rudeljäger und Wegelagerer; sie lachen meckernd beim Zuschlagen und überfallen Reisende, Höfe und Karawanen.",
    strengths   = "Rudeltaktik, einfache Waffen und ein Anführer, der das Rudel zusammenhält. Mehr List als bloßes Tier.",
    weaknesses  = "Zerfallen ohne Anführer rasch in zänkische Einzelgänger; undiszipliniert und gierig.",
    danger      = "Als Familie mäßig: einer ist beherrschbar, das Rudel im Hinterhalt eine ernste Gefahr für Reisende.",
    origin      = "Gnolle wie die Riedklauen Westfalls leben in losen, räuberischen Stämmen am Rand der zivilisierten Lande.",
    history     = "Sie sind keine bloßen Tiere – sie schmieden Waffen, schlagen Lager und kennen einfache Taktik. Stärkere Anführer wie Hogger wurden vielen Abenteurern zum Verhängnis.",
}

LEX.raptor = {
    classification = "Aus der Familie der Raptoren – flinke Reptilien (Bestien), zähmbar.",
    appearance  = "Zweibeinige, gefiederte Echsen mit Sichelkralle, kräftigen Hinterläufen und kaltem Blick.",
    distribution= "Steppen, Küsten und Dschungel: das Schlingendorntal, das Brachland, die Echsenkessel und Westfalls Küste.",
    behavior    = "Koordinierte Rudeljäger; das eine Tier, das man sieht, lenkt nur ab, während die anderen umkreisen.",
    strengths   = "Schnelligkeit, Sprungkraft und die tödliche Sichelkralle; im Rudel listig und abgestimmt.",
    weaknesses  = "Empfindlich gegen Flächenschaden und das Brechen ihrer Umkreisung; einzeln ihres Vorteils beraubt.",
    danger      = "Als Familie mäßig, im Rudel hoch: bis man den zweiten Raptor hört, ist es oft zu spät.",
    origin      = "Die Trolle der Echsenkessel zähmen Raptoren seit Urzeiten als Reit- und Kampfbestien – eine blutige, alte Bindung.",
    history     = "Manche Stämme verehren gewaltige Raptoren als heilige Tiere; ihre Anführer reiten Bestien von erschreckender Größe, wie den berüchtigten Tyrann des Dschungels.",
}

LEX.krokilisk = {
    classification = "Aus der Familie der Krokilisken – gepanzerte Reptilien (Bestien), zähmbar.",
    appearance  = "Krokodilähnliche Lauerjäger mit Panzerhaut, langem Maul und kräftigem Schwanz; reglos wie ein morscher Stamm.",
    distribution= "Sümpfe, Flussufer und Küsten: Westfall, das Sumpfland, die Düstermarschen und das Schlingendorntal.",
    behavior    = "Reglose Lauerjäger am Wasser; sie stoßen blitzschnell zu, wenn die Beute den Abstand unterschätzt. An Land träge.",
    strengths   = "Brechende Bisskraft, dicke Panzerhaut und Tarnung im Wasser. Gezähmt mindern sie mit »schlechter Haltung« die Heilung des Gegners.",
    weaknesses  = "Träge und langsam an Land; außerhalb des Wassers und auf Distanz leicht im Vorteil zu bekämpfen.",
    danger      = "Als Familie mäßig, aus dem Wasser hoch: wer am Ufer rastet, rastet selten lange.",
    origin      = "Krokilisken gehören zum Bild jeder Sumpfwildnis; Gerber schätzen ihre zähe, wetterfeste Haut für Rüstzeug.",
    history     = "In den Tiefen der Sümpfe wachsen einzelne Bullen zu gewaltiger Größe – uralte Krokilisken, die ihr Revier gegen ganze Abenteurergruppen verteidigen.",
}

LEX.skeleton = {
    classification = "Aus der Familie der Skelette – willenlose Untote.",
    appearance  = "Klappernde Knochengerippe, von fremdem Willen aufgerichtet; oft mit rostigen Klingen oder Bögen bewehrt.",
    distribution= "Friedhöfe, Krypten und Ruinen: Tirisfal, die Pestländer, der Dämmerwald und verfluchte Schlachtfelder.",
    behavior    = "Willenlos und unermüdlich; sie bewachen ihre Orte ohne Furcht und ohne Rast, bis das letzte Gebein zerschlagen ist.",
    strengths   = "Keine Furcht, keine Erschöpfung, kein Schmerz; oft in Massen und durch Nekromantie ersetzbar.",
    weaknesses  = "Spröde Knochen, anfällig für Wucht- und heilige Magie; der wahre Meister sitzt selten im Gebein selbst.",
    danger      = "Als Familie mäßig: das einzelne Gerippe ist beherrschbar, doch sie kommen in Zahl und stehen wieder auf.",
    origin      = "Skelette sind aus Leichen aufgerichtete Hüllen, das Fußvolk der Nekromantie und der Geißel des Lichkönigs.",
    history     = "Zerschlägt man die Gebeine, ist der Spuk oft nur vertagt – solange die dunkle Magie quillt, richtet sich neues Gerippe auf. Getriebene Untote wie Mor Ladim im Dämmerwald finden keine Ruhe.",
}

-- ===== Welle 2 (v0.33): 12 weitere Familien =====
LEX.ogre = {
    classification = "Aus der Familie der Oger – brutale Riesen-Humanoide.",
    appearance  = "Hünenhafte, fettleibige Schläger mit kleinem Kopf, mächtigen Armen und oft nur einem Auge; manche tragen zwei Köpfe. Bewaffnet mit Keulen oder bloßen Fäusten.",
    distribution= "Hügel, Lager und Ruinen: Loch Modan, das Schlingendorntal, das Arathihochland, die Düstermarschen und Feralas.",
    behavior    = "Träge und einfältig, aber jähzornig; sie verlassen sich auf rohe Masse statt auf List und prügeln nieder, was ihren Bau stört.",
    strengths   = "Gewaltige Körperkraft – ein einziger Keulenhieb wirft um. Maguren (Zweiköpfige) beherrschen zudem rohe Magie.",
    weaknesses  = "Langsam, schwerfällig und leicht zu überlisten; geringe Disziplin. Aus der Distanz gut auszuspielen.",
    danger      = "Als Familie hoch im Nahkampf: einzeln schon gefährlich, in ihren Lagern in Überzahl ernst – ihre Wucht verzeiht keinen Fehler.",
    origin      = "Oger kamen mit der alten Horde von Draenor nach Azeroth, gezüchtet als Schlachtvieh; ihre riesenhaften Ahnen sind die Gronn.",
    history     = "Manche Oger entwickeln zwei Köpfe und werden zu Maguren – Magier von erstaunlicher, wenn auch wahnsinniger Begabung. In Dire Maul herrschten ogermagische Dynastien über uraltes Elfenwissen.",
}

LEX.naga = {
    classification = "Aus der Familie der Naga – schlangenleibige Humanoide (Reptil) des Meeres.",
    appearance  = "Halb Mensch, halb Seeschlange, mit Schuppen, Flossenkämmen und oft mehreren Armen; die Frauen meist Hexen, die Männer bullige Krieger.",
    distribution= "Küsten, Ruinen und Tiefen: Azshara, die Inseln vor Kalimdor, versunkene Stätten und das Schlingendorntal.",
    behavior    = "Hochmütig und grausam; sie brechen aus der Brandung hervor, graben nach Artefakten und versklaven, was ihnen nützt.",
    strengths   = "Wasser-Element und Magie, Zähigkeit und Überzahl; sie schlagen aus dem Meer zu, wo niemand sie erwartet.",
    weaknesses  = "An Land langsamer und auf Feuchtigkeit angewiesen; ihr Hochmut macht sie unvorsichtig.",
    danger      = "Als Familie hoch: Naga-Trupps aus Hexen und Kriegern sind eine ernste Bedrohung, besonders nahe der Küste.",
    origin      = "Naga waren einst hochgeborene Nachtelfen, die beim Untergang von Zin-Azshari im Großen Mahlstrom versanken – und von Königin Azshara verwandelt zurückkehrten.",
    history     = "Azshara herrscht bis heute aus der Tiefe über sie; ihr Hochmut überdauerte zehntausend Jahre unter Wasser. Sie dienen alten Mächten und bergen versunkene Artefakte – ihre Rückkehr verheißt selten Gutes.",
}

LEX.harpy = {
    classification = "Aus der Familie der Harpyien – geflügelte Bestien-Humanoide (nur weiblich).",
    appearance  = "Weiblich, mit Vogelflügeln statt Armen, Krallenfüßen und schrillem Gekreisch; zerzaustes Gefieder in vielen Farben.",
    distribution= "Klippen und Hochland Kalimdors: das Steinkrallengebirge, die Ränder von Mulgore, das Eschental und das Brachland.",
    behavior    = "Diebische Schwarmwesen; sie greifen aus der Luft an, rauben alles Glänzende und kreisen ihre Beute ein.",
    strengths   = "Flug, Sturzangriffe und Schwarmstärke; sie kommen von oben, wo Bodenkämpfer wenig ausrichten.",
    weaknesses  = "Zerbrechlich im Einzelkampf, anfällig für Fernwaffen; ihre Gier macht sie berechenbar.",
    danger      = "Als Familie mäßig: einzelne sind beherrschbar, ein aufgescheuchter Schwarm aus der Luft wird schnell ernst.",
    origin      = "Harpyien sind eine alte Plage der Nachtelfen Kalimdors; Sippen wie die Windklingen nisten auf unzugänglichen Höhen.",
    history     = "Der Legende nach entstammen sie verfluchten Töchtern der Halbgöttin Aviana – ihr Hass auf Schönheit und Ordnung ist uralt und unversöhnlich.",
}

LEX.satyr = {
    classification = "Aus der Familie der Satyrn – dämonische Humanoide (nur männlich).",
    appearance  = "Bocksbeinig, gehörnt, mit purpurner oder grauer Haut und hämischem Grinsen; die verdorbene Gestalt einstiger Nachtelfen.",
    distribution= "Verdorbene Wälder: Eschental, Düsterbruch, der Dämmerwald, Azshara und Feralas.",
    behavior    = "Hinterhältig und durchtrieben; sie fluchen, schwächen aus dem Hinterhalt und genießen jede Bosheit.",
    strengths   = "Schattenmagie, Flüche und Tarnung; sie kämpfen mit List statt offener Kraft.",
    weaknesses  = "Feige im direkten Schlagabtausch; weichen lieber aus, als standzuhalten.",
    danger      = "Als Familie mäßig bis hoch: ihre Flüche und Hinterhalte sind gefährlicher als ihre Klingen.",
    origin      = "Satyrn waren Nachtelfen, die sich im Krieg der Ahnen dem Verrat und der Brennenden Legion verschrieben und dabei ihre Gestalt verloren.",
    history     = "Viele folgen noch immer Xavius, dem ersten Satyr, den Sargeras schuf; ihre verdorbenen Haine sind offene Wunden im Leib der alten Wälder.",
}

LEX.ghoul = {
    classification = "Aus der Familie der Ghule – rasende Untote.",
    appearance  = "Aus Leichen erschaffene Fresser mit klaffenden Mäulern, Krallen und faulendem Fleisch; schneller, als ein Leichnam sein dürfte.",
    distribution= "Pestland, Krypten und Schlachtfelder: die Westlichen und Östlichen Pestländer, Tirisfal, der Dämmerwald.",
    behavior    = "Getrieben von unstillbarem Hunger nach lebendem Fleisch; sie stürmen rasend und ohne Selbsterhaltung an.",
    strengths   = "Schnelligkeit, Zahl und Furchtlosigkeit; als Fußvolk der Geißel scheinbar endlos nachschiebbar.",
    weaknesses  = "Ungepanzert und kopflos im Angriff; heilige Magie und Feuer räumen sie schnell ab.",
    danger      = "Als Familie mäßig: der einzelne Ghul ist beherrschbar, eine losgelassene Meute überrennt Unvorbereitete.",
    origin      = "Ghule sind aus Pestopfern erhoben, das Fußvolk der Geißel des Lichkönigs, in Massen über Lordaeron losgelassen.",
    history     = "Manche behalten Fetzen ihres einstigen Verstandes – ein Funke Bewusstsein im rasenden Hunger macht sie nur grausiger. Kel'Thuzads Seuche schuf sie zuhauf.",
}

LEX.wraith = {
    classification = "Aus der Familie der Schemen – körperlose Geister (Untote).",
    appearance  = "Kalte Schleier aus Nebel und schwachem Licht, einst Menschen; kaum greifbar, mit eisiger Aura.",
    distribution= "Verfluchte Orte: der Dämmerwald, alte Schlachtfelder und Grüfte, wo dunkle Magie das Land vergiftete.",
    behavior    = "Sie gleiten lautlos heran und nehmen mehr als nur Leben – auch Wärme und Mut; an ihre Orte gebunden.",
    strengths   = "Schwer zu treffen (kaum Körper), eisige Berührung, die schwächt; Furcht als Waffe.",
    weaknesses  = "Klingen finden wenig Halt – doch Licht und geweihte Magie lösen sie auf.",
    danger      = "Als Familie mäßig: gefährlich durch ihre zehrende Berührung und das Auftreten an ohnehin düsteren Orten.",
    origin      = "Schemen sind körperlose Reste gequälter Seelen, an Stätten unguten Todes gebunden.",
    history     = "Besonders im Dämmerwald, wo dunkle Magie das Land vergiftete, gehen sie um – Echos derer, die dort elend starben. Erst Licht löst sie auf, bis der Fluch neue Schemen gebiert.",
}

LEX.worgen = {
    classification = "Aus der Familie der Worgen – bestialische Humanoide aus einem Fluch.",
    appearance  = "Halb Mensch, halb Wolf, ganz Wut: aufrecht gehende Wolfsbestien mit Reißzähnen, Klauen und gesträubtem Fell.",
    distribution= "Verwunschene Wälder: vor allem der Dämmerwald und die Schattenwälder rund um Gilneas.",
    behavior    = "Rasende Rudeljäger; sie brechen aus den Schatten hervor, bevor das Knurren verklingt.",
    strengths   = "Schnelligkeit, Kraft und Rudeltaktik; ihre Wildheit überrennt zögernde Gegner.",
    weaknesses  = "Blinde Wut macht sie unvorsichtig; gehaltene Formation und Feuer brechen ihren Ansturm.",
    danger      = "Als Familie hoch: wer einen sieht, hat die anderen meist schon im Rücken.",
    origin      = "Worgen sind keine bloßen Bestien, sondern Opfer eines uralten Fluchs, der Mensch und Wolf verschmilzt.",
    history     = "Im Dämmerwald wurden sie vom Nachtbann-Zirkel beschworen – eine Beschwörung, die rasch außer Kontrolle geriet. Der Fluch stammt von den Druiden der Sense; wer gebissen wird, läuft Gefahr, selbst zur Bestie zu werden.",
}

LEX.defias = {
    classification = "Aus der Familie der Defias – menschliche Gesetzlose (Bruderschaft).",
    appearance  = "Menschen mit rotem Tuch vorm Gesicht, in Leder, mit Dolch, Bogen oder Hammer; einst Maurer und Soldaten.",
    distribution= "Vor allem Westfall – Höfe, Straßen und die Todesminen – dazu Verstecke im Umland von Sturmwind.",
    behavior    = "Organisierte Banditen; sie kämpfen aus Groll in Banden, mit Hinterhalt und Tücke statt Tollkühnheit.",
    strengths   = "Taktik, Zahl und Handwerk – von Schützen bis zu Erntegolems; ein eingespieltes Syndikat statt wilder Räuber.",
    weaknesses  = "Menschlich verwundbar; ohne Anführer und Struktur zerfällt der Zusammenhalt.",
    danger      = "Als Familie mäßig: der einzelne Schurke ist beherrschbar, eine Bande mit Schützen und Golems eine ernste Sache.",
    origin      = "Die Defias-Bruderschaft waren die Steinmetze, die Sturmwind nach dem Ersten Krieg wieder aufbauten – um ihren Lohn geprellt, schworen sie Rache.",
    history     = "Angeführt von Edwin VanCleef wurde aus betrogenen Handwerkern ein schlagkräftiges Verbrechersyndikat; in den Tiefen der Todesminen bauten sie an einem gewaltigen Belagerungsschiff gegen Sturmwind selbst.",
}

LEX.centaur = {
    classification = "Aus der Familie der Zentauren – halb Mensch, halb Pferd, ganz Zorn (Humanoide).",
    appearance  = "Pferdeleib mit menschlichem Oberkörper, kriegerisch bemalt und mit Speeren, Bögen und Streitäxten bewehrt.",
    distribution= "Die Steppen Kalimdors: das Brachland, Desolace, die Ränder von Mulgore und Tausend Nadeln.",
    behavior    = "Nomadische Räuber in Khanaten (Sippen), die einander ebenso bekriegen wie alle Sesshaften; Frieden ist ihnen fremd.",
    strengths   = "Schnelligkeit, Wucht des Ansturms und Überzahl der Sippe; berittene Wucht ohne Reittier.",
    weaknesses  = "Zerstrittene Khanate schwächen sich gegenseitig; im engen Gelände verlieren sie ihren Lauf-Vorteil.",
    danger      = "Als Familie hoch: Zentauren-Sippen greifen in Überzahl an und überrennen Lager und Karawanen.",
    origin      = "Der Sage nach entstammen die Zentauren dem verfluchten Bund Zaetars, des Sohns von Cenarius, und der Erddrachin Theradras – aus Verrat geboren.",
    history     = "Khanate wie Galak, Kolkar, Magram und Gelkis bekriegen sich seit Generationen; den Tauren sind sie der ewige Erzfeind im Streit um dieselben Weidegründe.",
}

LEX.quilboar = {
    classification = "Aus der Familie der Schweinsorks (Quilboar) – bestachelte Eber-Humanoide.",
    appearance  = "Aufrecht gehende Eberkrieger mit Stacheln, Hauern und grober Rüstung; jähzornig und tief abergläubisch.",
    distribution= "Brachland und Dornenbaue: Razorfen Kraul und Razorfen Downs, dazu Mulgore und das Steinkrallengebirge.",
    behavior    = "Fanatische Stammeskrieger; sie verteidigen ihre Dornenbaue bis zuletzt und sehen in jedem Eindringling einen Feind.",
    strengths   = "Zähigkeit, Stacheln und Schamanenmagie; in ihren Bauen kämpfen sie mit Heimvorteil und Fanatismus.",
    weaknesses  = "Stur und in Aberglauben verstrickt; außerhalb ihrer Baue und ohne Matriarchin verlieren sie Halt.",
    danger      = "Als Familie mäßig, im Bau hoch: ihr Fanatismus macht jeden Vorstoß in ihr Gebiet teuer.",
    origin      = "Schweinsorks verehren Agamaggan, den uralten Eber-Halbgott, dessen Dornen aus seinem Blut sprossen; ihre Dornenbaue sind diesem Glauben nachempfunden.",
    history     = "Stämme wie Borstennacken und Klingenmähnen hausen in Razorfen; die Matriarchin Charlga Klingenflanke herrscht dort mit dunkler Magie. Hinter dem Aberglauben steckt echte Schamanenmacht.",
}

LEX.furbolg = {
    classification = "Aus der Familie der Furbolgs – bärenartige Humanoide.",
    appearance  = "Aufrecht gehende Bärenwesen mit dichtem Fell, eigentlich sanftmütig; viele tragen Stammesschmuck und Totems.",
    distribution= "Wälder Kalimdors: Eschental, Teldrassil, Winterquell, der Felwald und Azshara.",
    behavior    = "Von Natur friedlich und naturverbunden – doch viele Stämme sind dem Wahnsinn oder der Verderbnis verfallen und greifen nun jeden an.",
    strengths   = "Roher Nahkampf, Zähigkeit und Schamanenmagie; verdorbene Sippen kämpfen mit blinder Wut.",
    weaknesses  = "Unverdorbene meiden den Kampf; verdorbene sind kopflos und ohne Strategie.",
    danger      = "Als Familie mäßig: gefährlich vor allem dort, wo Verderbnis sonst friedliche Stämme gegen jeden aufbringt.",
    origin      = "Furbolgs waren einst ein weises, friedliches Volk in Eintracht mit dem Wald; viele sind heute von Wahnsinn oder der Verderbnis der Legion zerrüttet.",
    history     = "Der Stamm der Tiefenholz im Eschental gilt als verloren; die Zeitfänge bewachen bis heute den Tunnel nach Winterquell. Wer das Vertrauen eines unverdorbenen Stammes gewinnt, findet treue Verbündete und altes Naturwissen.",
}

LEX.elemental = {
    classification = "Aus der Familie der Elementare – rohe Naturgewalt in Gestalt gegossen (Elementarwesen).",
    appearance  = "Feuer, Wasser, Erde oder Wind, vom Willen einer fremden Macht in Form gezwungen; ohne Fleisch, ohne Blut.",
    distribution= "Wo die Elemente toben: die Brennende Steppe, Silithus, Un'Goro, das Sumpfland und beschworene Zirkel überall.",
    behavior    = "Gebunden und willenlos; sie kennen weder Schmerz noch Furcht, nur den Auftrag, der sie band.",
    strengths   = "Elementarschaden, kein Bluten, keine Furcht; je nach Element Feuer, Frost, Stein oder Sturm.",
    weaknesses  = "Anfällig für das Gegen-Element; bricht das bindende Band, zerfallen sie. Hexenmeister bändigen sie mit Bann.",
    danger      = "Als Familie hoch: ihr elementarer Zorn trifft hart und ohne Rücksicht; ein freier Elementar ist ein böses Omen.",
    origin      = "Elementare sind keine Tiere, sondern Splitter der Elementarebenen, in Azeroths Welt gezwungen; Schamanen bitten sie um Beistand, Magier zwingen sie mit Formel.",
    history     = "Jedes Element folgt einem fernen Herrn: das Feuer Ragnaros, die Erde Therazane, das Wasser Neptulon, der Wind Al'Akir. Wo das Gleichgewicht stört, brechen sie zornig hervor – die Feuer der Brennenden Steppe und die Wirbel Silithus' zeugen davon.",
}

-- ===== Welle 3+4 (v0.34): restliche 33 Familien – Lexikon vollständig =====
LEX.troll = {
    classification = "Aus der Familie der Trolle – hochgewachsene, zähe Humanoide.",
    appearance  = "Hager, langgliedrig, mit Hauern, Stoßzähnen und blauer, grüner oder grauer Haut; oft mit Voodoo-Schmuck.",
    distribution= "Dschungel, Ruinen und Wälder: das Schlingendorntal, die Echsenkessel, der Hinterland und uralte Tempel.",
    behavior    = "Stammeskrieger, abergläubisch und nachtragend; sie kämpfen mit Speer, Gift und Voodoo.",
    strengths   = "Schnelle Wundheilung (Regeneration), Zähigkeit und die Voodoo-Magie ihrer Priester.",
    weaknesses  = "Feuer hält ihre Heilkraft sicher auf; ohne Loa-Magie bluten sie wie jeder andere.",
    danger      = "Als Familie mäßig bis hoch: einzeln durch Regeneration zäh, im Stamm mit Hexendoktoren ernst.",
    origin      = "Waldtrolle wie die Amani hegen uralten Hass auf Elfen und Menschen, seit ihr einst riesiges Reich zerschlagen wurde.",
    history     = "Ihre Voodoo-Priester rufen Loa und finstere Geister an; in Zul'Gurub erhob sich diese Macht zu echter Bedrohung – Hakkar der Seelenschinder steht an ihrer dunklen Spitze.",
}
LEX.basilisk = {
    classification = "Aus der Familie der Basilisken – sechsbeinige Echsen (Bestien).",
    appearance  = "Plumpe, sechsbeinige Reptilien mit kristallenem Kamm und kaltem, stechendem Blick.",
    distribution= "Trockene Felssteppen und Höhlen quer über Azeroth: die Verwüsteten Lande und das Schlingendorntal in den Östlichen Königreichen; in Kalimdor Tanaris, Desolace, Azshara, Tausend Nadeln und das Steinkrallengebirge – im Ödland nur tief in Uldaman.",
    behavior    = "Träge Einzelgänger, reizbar bei Störung; sie verlassen sich auf ihren versteinernden Blick.",
    strengths   = "Der Versteinerungs-Blick, der Glieder schwer und kalt werden lässt, und dicke Echsenhaut.",
    weaknesses  = "Langsam und reviergebunden; erfahrene Jäger meiden den Blickkontakt und umgehen so die Hauptwaffe.",
    danger      = "Als Familie hoch: ihr Blick allein kann einen Kämpfer wehrlos machen, ehe der erste Schlag fällt.",
    origin      = "Basilisken sammeln sich in den Felssteppen; ihre kristallenen Kämme deuten auf eine alte Verbindung zu elementarer Erdmagie.",
    history     = "Magier streiten, ob die Versteinerung Gift, Zauber oder beides ist – in manchen Höhlen stehen Statuen, die keine Bildhauerhand je schuf.",
}
LEX.kodo = {
    classification = "Aus der Familie der Kodos – gepanzerte Riesenbestien der Steppe.",
    appearance  = "Wandelnde Berge mit Hornkamm, gepanzertem Schädel und schwerem Schritt; träge und gutmütig wirkend.",
    distribution= "Steppen Kalimdors: Mulgore, das Brachland, Desolace und Tausend Nadeln.",
    behavior    = "Geduldige Herdentiere; ruhig, solange man die Herde lässt – ein gereizter Bulle walzt nieder, was im Weg steht.",
    strengths   = "Schiere Masse und der Ansturm; ein Kodo-Trampeln erschüttert den Boden.",
    weaknesses  = "Träge und langsam zu wenden; einzeln und gereizt leicht abzulenken.",
    danger      = "Als Familie gering, im Ansturm hoch: ein Bulle in voller Fahrt ist ein lebender Rammbock.",
    origin      = "Kodos sind die Lasttiere der Tauren und der Horde – geduldig, treu und stark genug für ganze Karawanen.",
    history     = "In Desolace liegen die Kodo-Friedhöfe, zu denen alte Tiere zum Sterben ziehen; Kodo-Reiter der Horde führen die größten Bullen in die Schlacht.",
}
LEX.scorpid = {
    classification = "Aus der Familie der Skorpide – gepanzerte Wüsten-Gliederfüßer.",
    appearance  = "Scherenbewehrt, mit Panzerleib und einem Schwanz voll Gift; bodennah und schnell.",
    distribution= "Wüsten und Ödland: Durotar, Tanaris, Silithus, das Brachland und die Felsklippen.",
    behavior    = "Nächtliche Lauerjäger; sie vergraben sich im Sand und schlagen mit Schere und Stachel zu.",
    strengths   = "Panzer, Zwillingsscheren und ein lähmendes Gift, das über Zeit schwächt.",
    weaknesses  = "Sonnenscheu und reviergebunden; aus der Distanz vor dem Stich gut zu bekämpfen.",
    danger      = "Als Familie mäßig: das Gift schwächt langsam, doch in den Brutgebieten kommen sie selten allein.",
    origin      = "Skorpide gedeihen, wo das Leben sonst aufgibt; in Tanaris und Silithus wachsen sie zu erschreckender Größe.",
    history     = "Manche Gelehrte sehen eine Verwandtschaft zwischen Wüsten-Skorpiden und den Silithiden von Ahn'Qiraj – beide gedeihen im Tod der Wüste.",
}
LEX.yeti = {
    classification = "Aus der Familie der Yetis – zottige Hünen der kalten Höhen.",
    appearance  = "Massige, weiß- bis blaufellige Riesen mit Stoßzähnen und mächtigen Armen; langsam, aber furchtbar im Zorn.",
    distribution= "Berge und Kälte: Hillsbrad, Alterac, Feralas, das Hinterland und verschneite Höhen.",
    behavior    = "Territoriale Einzelgänger; langsam zu reizen, doch wer ihr Revier betritt, lernt ihren Zorn kennen.",
    strengths   = "Dickes Fell, das Treffer dämpft, und gewaltige Schlagkraft im Nahkampf.",
    weaknesses  = "Langsam und schwerfällig; aus der Distanz und in Bewegung gut zu bespielen.",
    danger      = "Als Familie hoch: ein einzelner Yeti kann einen unvorsichtigen Kämpfer schnell überwältigen.",
    origin      = "Yetis tragen ein Fell, in dem Pfeile steckenbleiben; Pelzjäger riskieren viel für ihre Beute – mancher kehrt nicht zurück.",
    history     = "Älteste Erzählungen sprechen von Wendigos – uralten, schlaueren Yetis, die ihre Reviere mit fast menschlicher List verteidigen.",
}
LEX.ooze = {
    classification = "Aus der Familie der Oozes – kriechende Massen aus Säure und Hunger.",
    appearance  = "Formlose, gallertartige Klumpen in Grün, Grau oder Schwarz; ohne Augen, ohne Gesicht.",
    distribution= "Höhlen, Sümpfe und verseuchte Orte: Maraudon, Un'Goro, die Sümpfe von Tanaris und verfallene Verliese.",
    behavior    = "Träge, aber unaufhaltsam; sie lösen auf, was sie berühren, und teilen sich, wenn man sie zerschlägt.",
    strengths   = "Säure, die Metall und Fleisch zersetzt, und das Teilen beim Zerschlagen.",
    weaknesses  = "Langsam und ziellos; mit genug Schaden auf einmal restlos aufzulösen.",
    danger      = "Als Familie mäßig: gefährlich für Ausrüstung und in der Masse, einzeln aber leicht zu meiden.",
    origin      = "Viele Oozes entstehen, wo Magie oder Fäulnis das Land vergiftet haben – in Maraudon und den verseuchten Winkeln Azeroths.",
    history     = "In Un'Goro kriechen Oozes von gewaltiger Größe; manche zeigen primitive Absichten – ein verstörender Gedanke für etwas, das nur aus Hunger zu bestehen scheint.",
}
LEX.cat = {
    classification = "Aus der Familie der Raubkatzen – geschmeidige Jäger (Wildtiere).",
    appearance  = "Muskulöse Großkatzen – Panther, Säbelzahntiger, Steppenlöwen – mit lautlosem Pfotentritt und scharfen Krallen.",
    distribution= "Wälder, Steppen und Dschungel: das Schlingendorntal, Teldrassil, das Brachland und Mulgore.",
    behavior    = "Einzelgängerische Lauerjäger; sie pirschen sich an und entscheiden den Kampf mit einem Sprung.",
    strengths   = "Tarnung, Geschwindigkeit und der Überraschungs-Sprung; gezähmt schnelle, tödliche Begleiter.",
    weaknesses  = "Wenig Panzerung; einmal entdeckt und auf Distanz gehalten, verlieren sie ihren Vorteil.",
    danger      = "Als Familie mäßig: der Hinterhalt ist gefährlicher als der offene Kampf.",
    origin      = "Große Katzen wie Panther und Säbelzahntiger werden von Jägern als loyale Gefährten gezähmt.",
    history     = "Die Nachtelfen reiten seit jeher Frost- und Nachtsäbler – eine Bindung zwischen Volk und Raubkatze, so alt wie Teldrassil selbst.",
}
LEX.serpent = {
    classification = "Aus der Familie der Schlangen – lautlose Reptilien (Wildtiere).",
    appearance  = "Lange, schuppige Leiber von der harmlosen Natter bis zur dicken Würgeschlange; manche mit Hauern, manche mit Gift.",
    distribution= "Sümpfe, Dschungel und Höhlen: die Düstermarschen, das Schlingendorntal, das Sumpfland und Feralas.",
    behavior    = "Lauern reglos im Gras und stoßen blitzschnell zu; manche würgen, viele beißen.",
    strengths   = "Tarnung und ein Gift, das wirkt, lange nachdem die Schlange weg ist.",
    weaknesses  = "Zerbrechlich und reviergebunden; ohne Hinterhalt schnell erledigt.",
    danger      = "Als Familie gering, das Gift mäßig: der Biss ist selten tödlich, schwächt aber nachhaltig.",
    origin      = "Viele Schlangen Azeroths tragen ein lähmendes Gift; die Trolle der Echsenkessel verehren Schlangen-Loa.",
    history     = "Im Tempel von Atal'Hakkar windet sich das Böse selbst: Hakkar der Seelenschinder, der gefiederte Schlangengott, dem ganze Trollreiche Blut opferten.",
}
LEX.turtle = {
    classification = "Aus der Familie der Schildkröten – gepanzerte, geduldige Reptilien (Wildtiere).",
    appearance  = "Gemächliche Panzerträger mit dickem Rückenschild; von der Sumpfschildkröte bis zum riesigen Panzerrücken.",
    distribution= "Seen, Küsten und Sümpfe: das Sumpfland, Tanaris, die Düstermarschen und Flussufer.",
    behavior    = "Friedlich und langsam, bis man sie reizt; ihr Panzer steckt weg, was anderes fällt.",
    strengths   = "Der Panzer, an dem Pfeile und Klingen abgleiten, und enorme Zähigkeit.",
    weaknesses  = "Langsam und kaum offensiv; aus der Distanz harmlos, nur geduldig zu knacken.",
    danger      = "Als Familie gering: eine Schildkröte ist kaum eine Bedrohung, eher eine Geduldsprobe.",
    origin      = "Riesenschildkröten tragen einen Panzer, der Pfeile abgleiten lässt; manche dienen Völkern als Reittier durchs Wasser.",
    history     = "An den Küsten von Tanaris leben uralte Panzerrücken; manche werden so groß, dass Seefahrer sie für Inseln halten.",
}
LEX.hyena = {
    classification = "Aus der Familie der Hyänen – meuternde Aasjäger (Wildtiere).",
    appearance  = "Bucklige, kräftige Hundeartige mit meckerndem Lachen und kräftigem Kiefer; oft räudig.",
    distribution= "Steppen, Brachland und Wüste: Durotar, das Brachland, Desolace und Tanaris.",
    behavior    = "Feige im Einzelnen, dreist in der Meute; sie folgen größeren Räubern und streiten ihnen die Beute ab.",
    strengths   = "Rudelstärke und ein Kiefer, der Knochen knackt; Ausdauer im Hetzen.",
    weaknesses  = "Einzeln feige und leicht zu vertreiben; ohne Meute kein Mut.",
    danger      = "Als Familie mäßig im Rudel: einzeln Beiwerk, in der Meute eine echte Plage.",
    origin      = "Hyänen folgen Karawanen und Räubern, um Reste zu ergattern; Goblin-Karawanen fürchten sie mehr als manchen Banditen.",
    history     = "Manche Hyänen werden von Gnollen als Kampftiere gehalten – eine zähnefletschende Verstärkung, die kein Gefangenenrecht kennt.",
}
LEX.gorilla = {
    classification = "Aus der Familie der Gorillas – kraftstrotzende Trupp-Tiere (Wildtiere).",
    appearance  = "Wände aus Muskeln und Fell, die trommelnd warnen, bevor sie zuschlagen; mächtige Arme.",
    distribution= "Dschungel: das Schlingendorntal und der Un'Goro-Krater.",
    behavior    = "Territorial, im Trupp lebend; sie warnen erst mit Brusttrommeln, dann mit vernichtenden Hieben.",
    strengths   = "Rohe Kraft und betäubende Schläge; im Trupp schwer zu überwältigen.",
    weaknesses  = "Langsam und gradlinig; aus der Distanz und einzeln gut auszuspielen.",
    danger      = "Als Familie hoch: ein gereizter Silberrücken setzt einem Kämpfer ernsthaft zu.",
    origin      = "Azeroths Gorillas sind erstaunlich klug und verteidigen ihr Revier mit Brusttrommeln und Hieben.",
    history     = "Im Schlingendorntal zähmen die Hexendoktoren der Schädelspalter-Trolle die stärksten Gorillas als Leibwächter.",
}
LEX.tallstrider = {
    classification = "Aus der Familie der Strauchläufer – flugunfähige Riesenvögel (Wildtiere).",
    appearance  = "Stelzenbeinige Laufvögel mit kräftigem Schnabel und buntem Gefieder; schnell wie ein Pferd.",
    distribution= "Steppen Kalimdors: Mulgore, das Brachland und Durotar.",
    behavior    = "Schreckhaft und schnell; treten mit den Krallen zu, wenn man sie stellt.",
    strengths   = "Tempo und ein harter Tritt; schwer zu fangen im offenen Gelände.",
    weaknesses  = "Wenig Panzerung; einmal gestellt, nicht sonderlich gefährlich.",
    danger      = "Als Familie gering bis mäßig: ein Tritt tut weh, mehr aber selten.",
    origin      = "Strauchläufer rennen schneller, als ihre staksigen Beine vermuten lassen; die Tauren ehren ihre Schnelligkeit und nutzen sie als Nahrung.",
    history     = "Verwandte Riesenvögel im Un'Goro-Krater zeigen, wie wild und urtümlich diese flugunfähigen Linien einst waren.",
}
LEX.bat = {
    classification = "Aus der Familie der Fledermäuse – nachtaktive Flugtiere (Wildtiere).",
    appearance  = "Ledrige Flügel, scharfe Zähne, oft in Schwärmen; von der kleinen Höhlenfledermaus bis zur Blutfledermaus.",
    distribution= "Höhlen, Wälder und Ruinen: Tirisfal, die Pestländer, das Sumpfland und finstere Verliese.",
    behavior    = "Nachtaktiv; gestört fliegen sie als kreischender Schwarm auf und verteidigen ihren Unterschlupf.",
    strengths   = "Flug, Schwarmstärke und Angriffe aus der Luft im Dunkeln.",
    weaknesses  = "Einzeln nur lästig; zerbrechlich und mit Licht leicht zu vertreiben.",
    danger      = "Als Familie gering: einzeln harmlos, ein aufgescheuchter Schwarm ein wirbelndes Ärgernis.",
    origin      = "Fledermäuse hausen in altem Gemäuer; die Verlassenen züchten in Tirisfal große Fledermäuse als Flugreittiere.",
    history     = "Tiefe Höhlen bergen riesige Blutfledermäuse, die sich vom Vieh – und Unvorsichtigen – nähren; in Düsterbruch sollen die größten hausen.",
}
LEX.carrionbird = {
    classification = "Aus der Familie der Aasvögel – geduldige Aasfresser der Lüfte (Wildtiere).",
    appearance  = "Geier- und krähenartige Vögel mit kahlem Hals und zerzaustem Gefieder; sie kreisen, wo etwas stirbt.",
    distribution= "Ödland, Wüste und Schlachtfelder: das Brachland, Tanaris, die Pestländer und der Schlund.",
    behavior    = "Sie jagen selten selbst – sie warten; wo ein Aasvogel kreist, ist der Tod schon nah.",
    strengths   = "Flug, Geduld und Schwarmstärke; manche werden dreist genug, Geschwächte nicht abzuwarten.",
    weaknesses  = "Schwach im direkten Kampf; aus der Distanz leicht vom Himmel zu holen.",
    danger      = "Als Familie gering: eher ein Omen als eine Bedrohung – bis der Schwarm sich traut.",
    origin      = "Aasvögel folgen Heeren und Raubtieren; ihr Kreisen am Himmel ist eine stumme Karte des Sterbens darunter.",
    history     = "Die Harpyien, halb Weib, halb Vogel, gelten manchem als finstere Verwandtschaft dieser Aasfresser – beide kreisen, beide rauben.",
}
LEX.insect = {
    classification = "Aus der Familie der Rieseninsekten – gepanzerte Gliederfüßer (Wespen, Käfer, Heuschrecken).",
    appearance  = "Summende, gepanzerte Insekten in Übergröße, mit Stachel, Beißzangen oder Facettenaugen.",
    distribution= "Sümpfe, Wälder und Wüsten: Feralas, Tanaris, das Sumpfland und Un'Goro.",
    behavior    = "Schwarmwesen, aggressiv bei Störung; was im Kleinen lästig ist, wird in Azeroths Maßstab gefährlich.",
    strengths   = "Panzer, oft Gift und schiere Zahl im Schwarm.",
    weaknesses  = "Einzeln zerbrechlich; Flächenschaden räumt Schwärme rasch ab.",
    danger      = "Als Familie gering bis mäßig: der einzelne Stich brennt, der Schwarm wird schnell ernst.",
    origin      = "Riesige Wespen und Käfer gedeihen, wo wilde Magie oder feuchte Hitze herrschen; ihr Stich brennt wie Feuer.",
    history     = "Die Silithiden von Silithus und Ahn'Qiraj sind ihre monströsen Vettern – eine Schwarmmacht unter dem Alten Gott C'Thun.",
}
LEX.human = {
    classification = "Aus der Familie der feindseligen Menschen – Gesetzlose, Söldner und Kultisten.",
    appearance  = "Gewöhnliche Menschen mit Klinge, Bogen oder Stab; gefährlich weniger durch Gestalt als durch Absicht.",
    distribution= "Straßen, Lager und Ruinen überall: das Hochland, das Rotkammgebirge, Westfall und die Wälder.",
    behavior    = "Bewaffnet und in Banden; sie nutzen Taktik, Tricks und manchmal Magie.",
    strengths   = "Verstand, Ausrüstung und Organisation; Schützen, Magier und Kämpfer kämpfen abgestimmt.",
    weaknesses  = "Menschlich verwundbar; fliehen oft bei niedriger Lebenskraft und ziehen Verstärkung.",
    danger      = "Als Familie mäßig: manchmal ist das gefährlichste Wesen Azeroths kein Monster, sondern ein Mensch mit schlechtem Gewissen – oder gar keinem.",
    origin      = "Vom Syndikat im Hochland bis zu den Schattenhammer-Kultisten ziehen organisierte Menschen im Verborgenen die Fäden.",
    history     = "Defias-Bruderschaft, Syndikat und Dämonenkulte eint eines – Groll oder Gier, die gewöhnliche Menschen zu Feinden ganzer Königreiche machten.",
}
LEX.zombie = {
    classification = "Aus der Familie der Zombies – langsame, willenlose Untote.",
    appearance  = "Wandelnde, verrottete Leichen mit schlurfendem Gang und leerem Blick.",
    distribution= "Pestländer und Friedhöfe: die Westlichen und Östlichen Pestländer, Tirisfal und verseuchte Dörfer.",
    behavior    = "Langsam, stumpf und unermüdlich; einzeln leicht, doch sie kommen in Scharen.",
    strengths   = "Zahl, Furchtlosigkeit und ein Biss, der die Seuche weiterträgt.",
    weaknesses  = "Langsam und ungeschickt; Feuer und heilige Magie räumen sie ab.",
    danger      = "Als Familie gering, in Masse hoch: der einzelne Zombie ist harmlos, die Horde überrennt ganze Dörfer.",
    origin      = "Geißelzombies sind willenlose Werkzeuge der Nekromantie, aus Pestopfern erhoben; ihr Biss trägt die Seuche weiter.",
    history     = "Die Seuche des Untodes war Kel'Thuzads Werk im Auftrag des Lichkönigs – aus ihr ging die Geißel hervor, die ein Königreich in eine Leichenwüste verwandelte.",
}
LEX.dragonkin = {
    classification = "Aus der Familie der Drachkin – geflügelte Drachenwesen (Drachkin).",
    appearance  = "Von der echsenhaften Brut über geflügelte Welpen bis zu drakonischen Kriegern; schuppig, oft odemspeiend.",
    distribution= "Berge, Sümpfe und Ödland: das Sumpfland, die Brennende Steppe, das Drachenödland und Drachenhorste.",
    behavior    = "Territorial und stolz; selbst die Brut speit, was Haut verbrennt oder vereist.",
    strengths   = "Flug, Odem-Angriffe (Feuer, Frost, Säure) und drakonische Zähigkeit.",
    weaknesses  = "Jung verwundbar; einzelne Welpen sind weit schwächer, als ihr großes Erbe vermuten lässt.",
    danger      = "Als Familie mäßig bis hoch: vom harmlosen Welpen bis zum tödlichen Drachen reicht die Spanne weit.",
    origin      = "Fünf Drachenschwärme prägen Azeroth – rot, blau, grün, bronze und schwarz –, jeder einem Aspekt verschworen.",
    history     = "Der schwarze Schwarm unter Todesschwinge ist verderbt; seine Brut in der Brennenden Steppe und im Drachenödland führt Krieg gegen alles Lebende.",
}
LEX.demon = {
    classification = "Aus der Familie der Dämonen – Wesen aus Feuer und Bosheit (Dämonen).",
    appearance  = "Vom kichernden Wichtel über die Sukkubus bis zur lodernden Höllenbestie; oft gehörnt, geflügelt oder brennend.",
    distribution= "Verderbte Orte und Beschwörungszirkel: der Felwald, die Brennende Steppe, Azshara und Dämonenruinen.",
    behavior    = "Bösartig und magisch; sie wollen nur Verderben und folgen dem Willen, der sie rief.",
    strengths   = "Schattenfeuer, Flüche und dämonische Zähigkeit; manche werden von Hexenmeistern beschworen.",
    weaknesses  = "Können von Hexenmeistern verbannt werden; an ihren Beschwörer oder Ort gebunden.",
    danger      = "Als Familie hoch: dämonische Magie und Feuer treffen hart, und sie kennen keine Gnade.",
    origin      = "Dämonen dienen der Brennenden Legion; Hexenmeister rufen die kleineren – Wichtel, Sukkuben, Höllenbestien – oft zu ihrem eigenen Verhängnis.",
    history     = "Die Legion unter Sargeras wütete im Krieg der Ahnen und der dritten Invasion; Archimonde und Mannoroth lehrten Azeroth, was Dämonenblut anrichtet.",
}
LEX.golem = {
    classification = "Aus der Familie der Konstrukte – Wächter aus Stein, Stahl und fremdem Willen (Mechanisch).",
    appearance  = "Steinerne Golems, Erntegolems und Schreittanks; kein Fleisch, nur Material und Mechanik.",
    distribution= "Minen, Werkstätten und Ruinen: Westfall (Erntegolems), Uldaman, Gnomeregan und Titanenanlagen.",
    behavior    = "Willenlos und unermüdlich; sie folgen ihrem Befehl, bis er erfüllt oder sie zerschlagen sind.",
    strengths   = "Schwere Hiebe, kein Schmerz, keine Furcht, keine Ermüdung.",
    weaknesses  = "Langsam und stur dem Befehl folgend; kein eigenes Urteil, leicht zu überlisten.",
    danger      = "Als Familie hoch: ihre Wucht ist verheerend, doch ihre Stumpfheit ist ausnutzbar.",
    origin      = "Konstrukte werden von Goblins, Zwergen oder Magiern gebaut; die Erntegolems Westfalls sind Defias-Werk, das sich gegen die Schöpfer wandte.",
    history     = "Die mächtigsten Konstrukte sind Titanenschmiede-Werk – Wächter aus der Frühzeit der Welt, geschaffen, um Azeroths tiefste Geheimnisse zu hüten (Uldaman, Uldum).",
}
LEX.crab = {
    classification = "Aus der Familie der Krebse – gepanzerte Küsten-Gliederfüßer (Wildtiere).",
    appearance  = "Breite, gepanzerte Leiber mit zwei kräftigen Scheren und vielen Beinen; von der Strandkrabbe bis zum Riesenkrebs.",
    distribution= "Küsten, Strände und Flussmündungen: Westfall, Azshara, das Sumpfland und die Inseln Kalimdors.",
    behavior    = "Territoriale Einzelgänger; sie zwicken alles, was zu nahe kommt, und stehen ihren Boden.",
    strengths   = "Panzer, der manchen Hieb wegsteckt, und Scheren, die klemmen und brechen.",
    weaknesses  = "Langsam und gradlinig; aus der Distanz und in Bewegung leicht im Vorteil.",
    danger      = "Als Familie gering: eine Krabbe ist Beiwerk, ein Riesenkrebs eine zähe Geduldsprobe.",
    origin      = "Krebse sind nicht zu häuten, doch ihr Panzerfleisch landet manch hungrigem Reisenden in der Pfanne.",
    history     = "In den Tiefen von Zul'Gurub und an versunkenen Küsten wachsen monströse Panzerwesen heran – riesenhafte Vettern der harmlosen Strandkrabben.",
}
LEX.owl = {
    classification = "Aus der Familie der Eulen – lautlose Nachtjäger (Wildtiere/Raubvögel).",
    appearance  = "Gefiederte Greifvögel mit großen Augen, weichem Gefieder und scharfen Krallen; tagsüber verschlafen.",
    distribution= "Wälder und Dämmerung: Teldrassil, die Eschenwälder, der Dämmerwald und das nächtliche Hochland.",
    behavior    = "Lautlose Jäger der Dämmerung; sie gleiten heran und schlagen, bevor die Beute den Flügelschlag hört.",
    strengths   = "Lautloser Flug, scharfe Sicht im Dunkeln und der überraschende Stoß aus der Luft.",
    weaknesses  = "Zerbrechlich und tagsüber träge; einzeln keine große Gefahr.",
    danger      = "Als Familie gering: gefährlich vor allem für Kleingetier, kaum für gerüstete Reisende.",
    origin      = "Eulen jagen Mäuse und Kleingetier im Schutz der Nacht; ihr Gefieder dämpft jeden Laut.",
    history     = "Die Nachtelfen achten Eulen als Tiere der Göttin Elune und Boten ihrer Priesterinnen; in Teldrassils Wipfeln nisten sie zu Hunderten.",
}
LEX.windserpent = {
    classification = "Aus der Familie der Windschlangen – geflügelte, blitzspeiende Flugschlangen (Wildtiere).",
    appearance  = "Lange, geflügelte Schlangenleiber, die durch die Luft gleiten, statt zu kriechen; mit zuckender Energie.",
    distribution= "Höhen und Dschungel: das Hinterland, das Schlingendorntal und die Höhen Zul'Gurubs.",
    behavior    = "Sie jagen aus der Höhe und schlagen mit ihrem Blitzodem zu, nicht mit Biss am Boden.",
    strengths   = "Flug und ein Blitzatem, der Haar und Nerven sträubt; Angriff aus sicherer Distanz.",
    weaknesses  = "Zerbrechlich, einmal am Boden festgesetzt; ohne Höhe verlieren sie ihren Vorteil.",
    danger      = "Als Familie mäßig: der Blitzschlag trifft hart, ehe man das Zischen hört.",
    origin      = "Die Trolle der Hinterlande verehren Windschlangen als Geschöpfe des Himmels; Hakkari-Stämme schmücken ihre Banner mit ihrem Bild.",
    history     = "Im Schlingendorntal und in Zul'Gurub hausen die größten Exemplare – Sturmschlangen, deren Blitzschlag einen Mann zu Boden wirft.",
}
LEX.chimaera = {
    classification = "Aus der Familie der Schimären – zweiköpfige Flugbestien (Wildtiere).",
    appearance  = "Zweiköpfige, geflügelte Ungetüme mit ledrigen Schwingen und zwei langen Hälsen.",
    distribution= "Klippen und Hochland Kalimdors: Feralas, Azshara und zerklüftete Höhen.",
    behavior    = "Hochmütig und territorial; sie herrschen über die Klippen, auf denen sie horsten.",
    strengths   = "Flug und doppelter Odem – Frost aus einem Maul, Gift aus dem anderen.",
    weaknesses  = "Schwerfällig am Boden; einzeln angreifbar, wenn man die Höhe nimmt.",
    danger      = "Als Familie hoch: zwei Köpfe bedeuten doppelten Verdruss und doppelten Atem.",
    origin      = "In Feralas und Azshara herrschen sie über zerklüftete Höhen; Nachtelfen kennen sie als stolze, ungezähmte Bestien des alten Kalimdor.",
    history     = "Die größten Schimären horsten unzugänglich auf den höchsten Gipfeln und dulden keinen Eindringling – wer ihren Horst stört, weckt eine Wut mit zwei Köpfen.",
}
LEX.devilsaur = {
    classification = "Aus der Familie der Teufelssaurier – turmhohe Urzeit-Räuber (Wildtiere).",
    appearance  = "Gewaltige zweibeinige Fleischfresser mit Kiefern wie ein Fallgatter und winzigen Armen.",
    distribution= "Der Un'Goro-Krater – ihr von der Zeit vergessenes Reich.",
    behavior    = "Apex-Räuber ohne Furcht; nichts in ihrem Revier jagt sie, alles flieht.",
    strengths   = "Schiere Größe, ein Biss, der die meisten Geschichten sofort beendet, und seltene, kostbare Haut.",
    weaknesses  = "Einzelgänger ohne Rudel; ihre Wucht ist gradlinig und mit Tempo auszuspielen.",
    danger      = "Als Familie sehr hoch: einer der gefährlichsten Landräuber Azeroths – ein Biss genügt oft.",
    origin      = "Teufelssaurier sind die größten Landräuber Azeroths; ihr Brüllen lässt den Boden zittern.",
    history     = "Forscher vermuten, dass Un'Goros Urzeitwelt von Titanenhand erhalten wurde – die Teufelssaurier wären lebende Echos einer Welt, wie sie vor Äonen war.",
}
LEX.thunderlizard = {
    classification = "Aus der Familie der Donnerechsen – bullige Steppen-Reptilien mit elektrischer Ladung (Wildtiere).",
    appearance  = "Massige Vierbeiner mit breitem, gepanzertem Kopf; ihr Stampfen scheint Gewitter heraufzubeschwören.",
    distribution= "Steppen Kalimdors: das Brachland, Desolace und Tausend Nadeln.",
    behavior    = "Träge Herdentiere, reizbar bei Störung; gereizt entladen sie ihre Ladung als Schock.",
    strengths   = "Masse, gepanzerter Schädel und ein elektrischer Schock bei Bedrängnis.",
    weaknesses  = "Langsam und herdengebunden; einzeln und auf Distanz beherrschbar.",
    danger      = "Als Familie mäßig: der Schock verkrampft Muskeln, doch ihr Temperament ist meist träge.",
    origin      = "Im Brachland ziehen Herden von Donnerschnauzen und Sturmschnauzen umher; Tauren-Jäger achten sie als Sinnbild der wilden Kraft der Ebene.",
    history     = "Schamanen sehen in den Donnerechsen ein Echo der Elementarkraft des Blitzes, in Fleisch gegossen – ein Tier, das ein Stück Sturm in sich trägt.",
}
LEX.hydra = {
    classification = "Aus der Familie der Hydren – mehrköpfige Wasser-Ungetüme (Wildtiere).",
    appearance  = "Massige, schlangenhälsige Leiber mit zwei oder drei Köpfen, Flossen und Reißzähnen.",
    distribution= "Seen, Sümpfe und Küsten: Dustwallow-Marsch, einsame Seeufer und Tiefgewässer.",
    behavior    = "Lauerjäger der Tiefe; sie brechen aus dem Wasser und beißen von mehreren Seiten zugleich.",
    strengths   = "Mehrere Köpfe, die gleichzeitig zuschlagen, und die Tarnung des Wassers.",
    weaknesses  = "Schwerfällig an Land; aus dem Wasser gelockt verlieren sie ihren Vorteil.",
    danger      = "Als Familie hoch: von mehreren Mäulern zugleich gebissen, ehe man sich versieht.",
    origin      = "Hydren lauern unter der Oberfläche; Fischer meiden Gewässer, in denen zu viele Wellen ohne Wind entstehen.",
    history     = "Alte Legenden erzählen von Riesenhydren mit unzähligen Köpfen, die ganze Seen beherrschen – schlägt man einen ab, so heißt es, wachse ein neuer nach.",
}
LEX.shark = {
    classification = "Aus der Familie der Haie – unermüdliche Wasser-Räuber (Wildtiere).",
    appearance  = "Stromlinienförmige Jäger mit Rückenflosse und Reihen von Zähnen; vom Riffhai bis zum Threshadon.",
    distribution= "Meere, Riffe und Tiefsee: die Küsten von Westfall, das offene Meer und versunkene Wracks.",
    behavior    = "Lautlose, rastlose Kreis-Jäger; sie wittern Blut und sind heran, ehe der Schatten aufschaut.",
    strengths   = "Geschwindigkeit im Wasser, Blutwitterung über weite Strecken und ein reißender Biss.",
    weaknesses  = "An Land hilflos; an Bord oder am Ufer ist man sicher.",
    danger      = "Als Familie hoch im Wasser: das Revier gehört ihnen, an Land sind sie keine Gefahr.",
    origin      = "Haie wittern Blut über weite Strecken und kreisen ihre Beute ein; manche Tiefseehaie erreichen die Größe eines Bootes.",
    history     = "In den lichtlosen Tiefen, wo Naga und Verschollenes hausen, sollen Haie von ungeheurer Größe schwimmen – stumme Könige eines Reichs ohne Landbewohner.",
}
LEX.zhevra = {
    classification = "Aus der Familie der Zhevras – zebrastreifige Steppenpferde (Wildtiere).",
    appearance  = "Schlanke, gestreifte Wildpferde mit nervösem Temperament und kräftigem Tritt.",
    distribution= "Das Brachland und die angrenzenden Steppen Kalimdors.",
    behavior    = "Schreckhafte Fluchttiere in Herden; beim ersten Zeichen von Gefahr stieben sie auseinander.",
    strengths   = "Tempo, Ausdauer und ein harter Hufschlag, wenn gestellt.",
    weaknesses  = "Keine echte Offensive; sie fliehen, statt zu kämpfen.",
    danger      = "Als Familie gering: kaum eine Bedrohung, eher eine flinke Questbeute.",
    origin      = "Zhevras durchstreifen das Brachland in nervösen Herden; ihr gestreiftes Fell ist eine beliebte Questbeute der Reisenden.",
    history     = "Die Tauren sehen in den Zhevra-Herden ein Zeichen gesunder Steppe – wo sie grasen, ist das Land noch nicht von Zentauren oder Dürre verheert.",
}
LEX.corehound = {
    classification = "Aus der Familie der Kernhunde – zweiköpfige Feuerbestien (Bestien).",
    appearance  = "Doppelköpfige Hundebestien mit glühender, rissiger Haut und Lava-Atem; ein Geschöpf reiner Glut.",
    distribution= "Die Feuertiefen unter dem Schwarzfels und der Geschmolzene Kern.",
    behavior    = "Rudeltiere, die nie ganz schlafen – solange ein Kopf wacht, steht der andere nie still.",
    strengths   = "Feuer-Atem, glühende Haut und die Fähigkeit, einen gefallenen Artgenossen wiederzuerwecken.",
    weaknesses  = "An Feuer gebunden; nur bezwungen, wenn man beide Köpfe bzw. das Rudel zugleich niederschlägt.",
    danger      = "Als Familie sehr hoch: ein Rudel zu durchschreiten heißt, durch flüssiges Feuer auf Beinen zu gehen.",
    origin      = "Kernhunde sind Geschöpfe des Feuerfürsten Ragnaros, gezüchtet in der Glut des Berges, und bewachen seine Brut.",
    history     = "Fällt ein Kopf, kann der andere ihn wiedererwecken – im Geschmolzenen Kern stellen sich ihre Rudel jedem Eindringling entgegen.",
}
LEX.silithid = {
    classification = "Aus der Familie der Silithiden – insektoide Schwarmwesen (Insektoide).",
    appearance  = "Gepanzerte Insektoide mit Mandibeln und Krallen, in Kasten von Arbeitern bis Brutwächtern; nie ein einzelnes Ich.",
    distribution= "Wüste und Brutstätten: Silithus, Tanaris und das Reich von Ahn'Qiraj.",
    behavior    = "Sie leben und kämpfen als Schwarm; wo eines gräbt, warten hundert unter der Düne.",
    strengths   = "Schwarmstärke, Panzer und das Ausbrechen aus dem Boden ohne Vorwarnung.",
    weaknesses  = "Das einzelne Tier ist schwach; ohne Schwarm verlieren sie ihre Bedrohung.",
    danger      = "Als Familie hoch im Schwarm: einzeln Beiwerk, in der Brut eine überwältigende Macht.",
    origin      = "Silithiden leben wie Insekten in gewaltigen Schwärmen mit Arbeitern, Kriegern und Brutwächtern; ihre Tunnel durchziehen Silithus.",
    history     = "Die Silithiden dienen dem Alten Gott C'Thun und dem Qiraji-Reich von Ahn'Qiraj – hinter ihrem Schwarmtrieb steht ein uralter, fremder Wille, vor dem ganz Kalimdor einst zitterte.",
}
LEX.giant = {
    classification = "Aus der Familie der Riesen – wandelnde Berge aus Stein und Sehnen (Riesen).",
    appearance  = "Turmhohe humanoide Gestalten aus Fels oder Fleisch; Bergriesen, Seeriesen und steinerne Wächter.",
    distribution= "Gebirge, Küsten und Ödland: das Hochland, die Höhen Kalimdors, einsame Küsten und Titanenanlagen.",
    behavior    = "Träge in der Ruhe, verheerend im Zorn; ein einziger Schritt erschüttert den Boden.",
    strengths   = "Schiere Größe und Kraft; Fäuste, die Schilde zerschmettern, und geworfene Felsbrocken.",
    weaknesses  = "Langsam und schwerfällig; was sie an Tempo missen, ist ihr Schwachpunkt.",
    danger      = "Als Familie hoch: ein einzelner Hieb wirft um, und ihre Reichweite ist gewaltig.",
    origin      = "Riesen überragen jeden Krieger um ein Mehrfaches; viele standen einst im Dienst der Titanen oder ihrer Werke.",
    history     = "Die ältesten Riesen sollen mit den Steinriesen der Frühzeit verwandt sein – aus der Zeit, als die Titanen Azeroths Gebirge formten und Hüter aus lebendem Fels erschufen.",
}
LEX.critter = {
    classification = "Aus der Familie des niederen Getiers – harmloses Kleingetier (Critter).",
    appearance  = "Hasen, Rehe, Frösche, Eichhörnchen, Schafe, Hühner – das leise Leben am Wegrand.",
    distribution= "Überall: Wälder, Felder, Wiesen und sogar die Gassen der Städte.",
    behavior    = "Scheu und friedlich; es greift nie an und flieht bei der kleinsten Störung.",
    strengths   = "Keine – außer Unscheinbarkeit; ihr Wert liegt im Leben, das sie der Welt geben.",
    weaknesses  = "Wehrlos; Beiwerk für Raubtiere und Wanderer gleichermaßen.",
    danger      = "Als Familie keine: niederes Getier ist nie eine Bedrohung, nur Teil der lebendigen Welt.",
    origin      = "Niederes Getier ist Beiwerk der lebendigen Welt; Raubtiere reißen es im Vorbeigehen.",
    history     = "Wo das Kleingetier verstummt und die Felder leer liegen, ist meist Übles im Anmarsch – das Schweigen der Hasen war schon manchem die erste Warnung.",
}
