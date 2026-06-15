-- LA_Bestiary_Bosses.lua  (NEU in v0.35)
-- Ikonische Dungeon-Endbosse als EIGENE Bestiarium-Einträge mit eigener Lore.
-- Sie teilen sich die Skizze ihrer Familie (VanCleef -> Defias-Tafel, Rivendare ->
-- Untoten/Skelett-Tafel usw.), bekommen aber eine bespoke 3-Stufen-Chronik.
-- Erkennung über distinktive Eigennamen-Token, die im Deutschen erhalten bleiben
-- (Cleef, Mograine, Gandling ...) plus die wenigen uebersetzten (Totenschwur,
-- Weißsträhne). VORNE in ns.BESTIARY eingefuegt -> Bossname schlaegt die Familie.
-- Hinweis: dank der per-NPC-Anzeige erscheint OHNEHIN jeder erlegte Boss; diese
-- Datei hebt die Headliner auf eigene, ausgeschriebene Lore.

local ADDON, ns = ...
if not ns or type(ns.BESTIARY) ~= "table" then return end
local TEX = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\"

local BOSSES = {
    { key="boss_vancleef", name="Edwin van Cleef", latin="Endboss · Die Todesminen", family="Boss (Mensch · Defias)", tex=TEX.."defias",
      match={ names={ "Cleef", "VanCleef" } } },
    { key="boss_herod", name="Herod", latin="Boss · Scharlachrotes Kloster", family="Boss (Mensch · Scharlachroter Kreuzzug)", tex=TEX.."human",
      match={ names={ "Herod" } } },
    { key="boss_mograine", name="Kommandant Mograine", latin="Boss · Scharlachrotes Kloster", family="Boss (Mensch · Scharlachroter Kreuzzug)", tex=TEX.."human",
      match={ names={ "Mograine" } } },
    { key="boss_whitemane", name="Hochinquisitorin Weißsträhne", latin="Boss · Scharlachrotes Kloster", family="Boss (Mensch · Scharlachroter Kreuzzug)", tex=TEX.."human",
      match={ names={ "Weißsträhne", "Whitemane" } } },
    { key="boss_doan", name="Arkanist Doan", latin="Boss · Scharlachrotes Kloster", family="Boss (Mensch · Scharlachroter Kreuzzug)", tex=TEX.."human",
      match={ names={ "Doan" } } },
    { key="boss_rivendare", name="Baron Totenschwur", latin="Endboss · Stratholme", family="Boss (Untoter · Geißel)", tex=TEX.."skeleton",
      match={ names={ "Totenschwur", "Rivendare" } } },
    { key="boss_gandling", name="Dunkelmeister Gandling", latin="Endboss · Scholomance", family="Boss (Mensch · Geißel)", tex=TEX.."skeleton",
      match={ names={ "Gandling" } } },
    { key="boss_charlga", name="Charlga Klingenflanke", latin="Endboss · Razorfen Kraul", family="Boss (Quilboar)", tex=TEX.."quilboar",
      match={ names={ "Klingenflanke", "Charlga", "Razorflank" } } },
    { key="boss_gahzrilla", name="Gahz'rilla", latin="Boss · Zul'Farrak", family="Boss (Hydra-Loa)", tex=TEX.."hydra",
      match={ names={ "Gahz", "Gahzrilla" } } },
    { key="boss_drakkisath", name="General Drakkisath", latin="Endboss · Obere Schwarzfelsspitze", family="Boss (Drachkin · Schwarze Brut)", tex=TEX.."dragonkin",
      match={ names={ "Drakkisath" } } },
    { key="boss_thermaplugg", name="Mekgineur Thermaplugg", latin="Endboss · Gnomeregan", family="Boss (Gnom · Mechanisch)", tex=TEX.."golem",
      match={ names={ "Thermaplugg" } } },
    { key="boss_theradras", name="Prinzessin Theradras", latin="Endboss · Maraudon", family="Boss (Elementar)", tex=TEX.."elemental",
      match={ names={ "Theradras" } } },
    { key="boss_amnennar", name="Amnennar der Kältebringer", latin="Endboss · Razorfen Downs", family="Boss (Untoter · Lich)", tex=TEX.."skeleton",
      match={ names={ "Amnennar" } } },
    { key="boss_mutanus", name="Mutanus der Verschlinger", latin="Endboss · Höhlen des Wehklagens", family="Boss (Murloc)", tex=TEX.."fishman",
      match={ names={ "Mutanus" } } },
    { key="boss_thaurissan", name="Imperator Thaurissan", latin="Endboss · Schwarzfelstiefen", family="Boss (Dunkeleisenzwerg)", tex=TEX.."human",
      match={ names={ "Thaurissan" } } },
    { key="boss_eranikus", name="Eranikus", latin="Endboss · Versunkener Tempel", family="Boss (Drachkin · Grüner Schwarm)", tex=TEX.."dragonkin",
      match={ names={ "Eranikus" } } },
    { key="boss_hogger", name="Hogger", latin="Boss · Wald von Elwynn", family="Boss (Gnoll)", tex=TEX.."gnoll",
      match={ names={ "Hogger" } } },
}

ns.BESTIARY_LEX = ns.BESTIARY_LEX or {}
local LEX = ns.BESTIARY_LEX

LEX.boss_vancleef = {
    classification = "Endboss der Todesminen – Anführer der Defias-Bruderschaft (Mensch).",
    appearance  = "Maskierter Schurke mit zwei Hakenschwertern und rotem Tuch; einst Sturmwinds Meister-Steinmetz.",
    distribution= "Die Todesminen tief unter Mondbrunn in Westfall – an Bord seines Belagerungsschiffs.",
    behavior    = "Befehligt die Defias mit eiskaltem Verstand und ruft seine Leibwächter, wenn es eng wird.",
    strengths   = "Zwei Klingen, Tempo und ein ganzes Verbrechersyndikat im Rücken.",
    weaknesses  = "Auf seine Bruderschaft angewiesen; allein gestellt ein sterblicher Mensch.",
    danger      = "Sehr hoch: der erste große Endboss vieler Helden – ohne Gruppe nicht zu schaffen.",
    origin      = "VanCleef führte die Steinmetze, die Sturmwind nach dem Ersten Krieg wieder aufbauten – um den Lohn geprellt, gründete er die Defias.",
    history     = "In den Todesminen baute er ein gewaltiges Belagerungsschiff, um sich an Sturmwind zu rächen – bis Abenteurer ihn stellten.",
}
LEX.boss_herod = {
    classification = "Boss der Waffenkammer im Scharlachroten Kloster – Champion des Kreuzzugs (Mensch).",
    appearance  = "Schwer gepanzerter Hüne mit gewaltigem Zweihänder und dem Scharlachrot-Wappen auf der Brust.",
    distribution= "Die Waffenkammer des Scharlachroten Klosters in Tirisfal.",
    behavior    = "Stürmt mit wirbelnder Klinge und ruft am Ende eine ganze Halle Skelette zu Hilfe.",
    strengths   = "Brachiale Nahkampfwucht und sein berüchtigter Wirbelwind, der ganze Gruppen zerlegt.",
    weaknesses  = "Stur und gradlinig; nach dem Skelett-Sturm ist er erledigt.",
    danger      = "Hoch: sein Wirbelwind ist für unvorsichtige Gruppen ein Wipe-Klassiker.",
    origin      = "Herod ist der Waffenmeister-Champion des fanatischen Scharlachroten Kreuzzugs.",
    history     = "Sein Ruf »Mehr Fußvolk!« und der Skelett-Sturm nach seinem Fall sind Klosters-Legende.",
}
LEX.boss_mograine = {
    classification = "Boss der Kathedrale im Scharlachroten Kloster – Kommandant des Kreuzzugs (Mensch).",
    appearance  = "Junger Ritter in scharlachroter Rüstung – Sohn des berühmten Highlords Mograine.",
    distribution= "Die Kathedrale des Scharlachroten Klosters, an der Seite von Hochinquisitorin Weißsträhne.",
    behavior    = "Kämpft Seite an Seite mit Weißsträhne; fällt er, erweckt sie ihn wieder.",
    strengths   = "Ritterliche Schlagkraft und die Auferstehung durch Weißsträhne – man muss beide brechen.",
    weaknesses  = "An Weißsträhnes Magie gebunden; ohne sie bleibt er liegen.",
    danger      = "Hoch: der Doppelkampf mit Weißsträhne ist die Härteprobe der Kathedrale.",
    origin      = "Renault Mograine, Sohn von Alexandros Mograine – ein verblendeter Diener des Scharlachroten Kreuzzugs.",
    history     = "Die Mograines sind eine Tragödie um das Aschenbringer-Schwert und Verrat in der eigenen Familie.",
}
LEX.boss_whitemane = {
    classification = "Boss der Kathedrale im Scharlachroten Kloster – Hochinquisitorin (Mensch).",
    appearance  = "Hohepriesterin in Scharlachrot und Weiß mit langer weißer Mähne und Streitkolben.",
    distribution= "Die Kathedrale des Scharlachroten Klosters in Tirisfal.",
    behavior    = "Heilt und erweckt Mograine und betäubt die Gruppe mit heiliger Magie.",
    strengths   = "Mächtige Heilung, Wiederbelebung und Massenbann – sie hält den Kampf endlos in Gang.",
    weaknesses  = "Zerbrechlich im Nahkampf; fällt sie zuerst, bricht der Doppelkampf.",
    danger      = "Hoch: ihre Heilkette macht den Kathedralen-Endkampf zur Geduldsprobe.",
    origin      = "Sally Weißsträhne, fanatische Hochinquisitorin des Scharlachroten Kreuzzugs.",
    history     = "Ihr Erweckungsruf für Mograine ist eine der bekanntesten Boss-Mechaniken des klassischen Spiels.",
}
LEX.boss_doan = {
    classification = "Boss der Bibliothek im Scharlachroten Kloster – Arkanist (Mensch).",
    appearance  = "Verschrobener Magier in roter Robe inmitten verbotener Bücher.",
    distribution= "Die Bibliothek des Scharlachroten Klosters in Tirisfal.",
    behavior    = "Wirft Arkanfeuer und zündet am Ende eine gewaltige Detonation hinter einem Schild.",
    strengths   = "Arkanmagie und seine Schild-Detonation, die ungeschützte Gruppen auslöscht.",
    weaknesses  = "In Reichweite verwundbar; hinter Säulen lässt sich seine Explosion überleben.",
    danger      = "Hoch: seine Detonation ist ein klassischer Anfänger-Wipe.",
    origin      = "Doan hütet das verbotene magische Wissen des Scharlachroten Kreuzzugs in der Klosterbibliothek.",
    history     = "Sein Buch und die Schild-Explosion sind Bibliotheks-Legende.",
}
LEX.boss_rivendare = {
    classification = "Endboss von Stratholme – Todesritter der Geißel (Untoter).",
    appearance  = "Untoter Baron in schwarzer Rüstung auf einem Skelett-Streitross.",
    distribution= "Die Untotenstadt Stratholme in den Östlichen Pestländern.",
    behavior    = "Befehligt die Geißel von Stratholme; sein Todesross ist die begehrteste Trophäe.",
    strengths   = "Untote Zähigkeit, Todesmagie und seine Leibgarde aus Skeletten.",
    weaknesses  = "Heiliges Licht und geweihte Magie treffen ihn hart.",
    danger      = "Sehr hoch: Endboss einer der härtesten Klassik-Instanzen, im Lauf gegen die Zeit.",
    origin      = "Baron Totenschwur war ein Lord Lordaerons, der sich der Geißel anschloss und Stratholme beherrscht.",
    history     = "Sein Zügel des Todesrosses ist eine der seltensten Reittier-Beuten Azeroths.",
}
LEX.boss_gandling = {
    classification = "Endboss von Scholomance – Schuldirektor der Nekromantenschule (Mensch).",
    appearance  = "Hagerer Lehrmeister in dunkler Robe, das Antlitz von Nekromantie gezeichnet.",
    distribution= "Die Nekromantenschule Scholomance unter Caer Darrow.",
    behavior    = "Versetzt Helden mitten im Kampf in verschlossene Klassenzimmer voller Schüler-Untoter.",
    strengths   = "Nekromantie, Teleport-Fallen und ein ganzes Schulhaus an Dienern.",
    weaknesses  = "Erst nach Durchqueren seiner Schule stellbar; geweihte Magie schwächt ihn.",
    danger      = "Sehr hoch: Endboss von Scholomance, berüchtigt für seine Teleport-Mechanik.",
    origin      = "Gandling leitet die Nekromantenschule der Geißel, die neue Todesbeschwörer heranzieht.",
    history     = "Unter ihm lehrt Scholomance die dunklen Künste – ein Hort der Geißel im Herzen Lordaerons.",
}
LEX.boss_charlga = {
    classification = "Endboss von Razorfen Kraul – Matriarchin der Schweinsorks (Quilboar).",
    appearance  = "Alte Quilboar-Seherin mit Stab, Stacheln und dunklen Voodoo-Fetischen.",
    distribution= "Das Dornengeflecht von Razorfen Kraul im Brachland.",
    behavior    = "Herrscht über die Borstenhaut-Quilboar; ruft Naturgeister und Ketten-Blitze.",
    strengths   = "Schamanen- und Voodoo-Magie, Blitze und ihre fanatische Sippe.",
    weaknesses  = "Im Nahkampf bedrängbar; ohne ihre Sippe verliert sie Rückhalt.",
    danger      = "Hoch: Endboss von Razorfen Kraul, gefährlich durch ihre Blitzmagie.",
    origin      = "Charlga Klingenflanke ist die Matriarchin der Razorfen-Quilboar und Dienerin dunkler Mächte.",
    history     = "Sie hält ein Bruchstück von Agamaggans Macht und herrscht mit Schrecken über das Dornenlabyrinth.",
}
LEX.boss_gahzrilla = {
    classification = "Boss von Zul'Farrak – beschworener Hydra-Loa (Bestie).",
    appearance  = "Gewaltige mehrköpfige Elektro-Hydra, von den Sandwütern als Gott verehrt.",
    distribution= "Die Trollstadt Zul'Farrak in der Wüste von Tanaris.",
    behavior    = "Von den Sandtrollen beschworen; speit Blitze und wächst mit jedem Treffer.",
    strengths   = "Mehrere Köpfe, Blitzschlag und die schiere Größe eines Loa.",
    weaknesses  = "An die Beschwörung gebunden; massierter Schaden bezwingt ihn.",
    danger      = "Sehr hoch: ein als Gottheit verehrter Hydra-Loa, Höhepunkt von Zul'Farrak.",
    origin      = "Gahz'rilla ist der Hydra-Loa der Sandwüter-Trolle, mit dem Hammer von Zul'Farrak gerufen.",
    history     = "Die Sandtrolle beschwören ihn an ihrem heiligen Brunnen – wer den Hammer schwingt, weckt einen Gott.",
}
LEX.boss_drakkisath = {
    classification = "Endboss der Oberen Schwarzfelsspitze – Anführer der schwarzen Brut (Drachkin).",
    appearance  = "Gewaltiger drakonischer General, halb Drache halb Krieger, in schwarzem Schuppenpanzer.",
    distribution= "Die Obere Schwarzfelsspitze (UBRS) tief im Schwarzfels.",
    behavior    = "Befehligt Nefarians Brut; speit Feuer und schlägt mit drakonischer Wucht.",
    strengths   = "Feueratem, drakonische Zähigkeit und eine Festung voll Brut um sich.",
    weaknesses  = "Massierte Gruppe und Feuerschutz brechen seine Verteidigung.",
    danger      = "Sehr hoch: Endboss der UBRS und Torwächter zu Nefarians Macht.",
    origin      = "Drakkisath dient dem schwarzen Drachen Nefarian und bewacht dessen Brutexperimente.",
    history     = "Sein Blut öffnet den Weg zu Onyxias und Nefarians Reich – ein Schlüsselwächter des schwarzen Schwarms.",
}

LEX.boss_thermaplugg = {
    classification = "Endboss von Gnomeregan – wahnsinniger Mekgineur (Gnom/Mechanisch).",
    appearance  = "Verstrahlter Lepragnom-Erfinder, umgeben von Bomben, Schaltpulten und seinem Walzbot.",
    distribution= "Die verstrahlte Stadt Gnomeregan unter Dun Morogh.",
    behavior    = "Verteidigt sein Schaltpult mit Wellen von Bomben und herbeigerufenen Maschinen.",
    strengths   = "Endlose Bomben, mechanische Diener und sein verschanztes Schaltpult.",
    weaknesses  = "Größenwahnsinnig; ohne seine Maschinen ein gebrechlicher Gnom.",
    danger      = "Sehr hoch: Endboss von Gnomeregan, berüchtigt für seinen Bomben-Wahnsinn.",
    origin      = "Thermaplugg war mitverantwortlich für die Radiationsflutung Gnomeregans und krönte sich zum Herrn der Ruine.",
    history     = "Heute thront er über der verseuchten Stadt, die er selbst dem Untergang weihte.",
}
LEX.boss_theradras = {
    classification = "Endboss von Maraudon – Erdfürstin und Elementarwesen (Elementar).",
    appearance  = "Gewaltige steinerne Elementar-Prinzessin, Tochter der Steinmutter Therazane.",
    distribution= "Die Kristallhöhlen von Maraudon in Desolace.",
    behavior    = "Sie hütet das verseuchte Herz Maraudons und schleudert Stein und Gift gegen Eindringlinge.",
    strengths   = "Erd- und Giftmagie, steinerne Zähigkeit und der verderbte Naturgeist Maraudons.",
    weaknesses  = "An Maraudon gebunden; ihr Tod beginnt die Heilung des verseuchten Tals.",
    danger      = "Sehr hoch: Endboss von Maraudon, eine Elementar-Fürstin von titanischer Kraft.",
    origin      = "Theradras ist die Tochter Therazanes; ihre Liebe zum Halbgott Zaetar gebar die verfluchten Zentauren.",
    history     = "Im Tod hält sie Zaetars Geist und das verderbte Herz Maraudons – ein tragisches Kapitel der Elementare.",
}
LEX.boss_amnennar = {
    classification = "Endboss von Razorfen Downs – Lich der Geißel (Untoter).",
    appearance  = "Frostumwoberer Lich in zerschlissener Robe, das Antlitz von Eis und Tod gezeichnet.",
    distribution= "Die Untotenwarren von Razorfen Downs im südlichen Brachland.",
    behavior    = "Er verwandelte die Quilboar-Gruft in eine Geißel-Bastion und erweckt die Toten.",
    strengths   = "Frost- und Todesmagie, beschworene Untote und lichhafte Zähigkeit.",
    weaknesses  = "Feuer und heiliges Licht trotzen seinem Frost; an Razorfen Downs gebunden.",
    danger      = "Sehr hoch: erster Lich, dem viele Helden begegnen – Endboss von Razorfen Downs.",
    origin      = "Amnennar wurde vom Lichkönig entsandt, um im Süden einen Brückenkopf der Geißel zu errichten.",
    history     = "Seine Ankunft machte aus einer Quilboar-Gruft eine gefürchtete Festung der Untoten.",
}
LEX.boss_mutanus = {
    classification = "Endboss der Höhlen des Wehklagens – Murloc-Schrecken (Murloc).",
    appearance  = "Riesiger, bleicher Murloc (Albino) mit gewaltigen Klauen und Maul – weit größer als seine Artgenossen.",
    distribution= "Die Höhlen des Wehklagens im Brachland.",
    behavior    = "Eine Ausgeburt von Naralex' Albtraum; er soll dessen Erwachen mit aller Gewalt verhindern.",
    strengths   = "Schiere Größe, Murloc-Zähigkeit und die Wut eines Ungeheuers.",
    weaknesses  = "Allein und tief verborgen; einmal gestellt, kämpft er ohne Rückhalt.",
    danger      = "Hoch: Endboss der Höhlen des Wehklagens, ein Murloc von ungeheurer Größe.",
    origin      = "Mutanus manifestierte sich aus dem Albtraum, der den schlafenden Druiden Naralex umfängt.",
    history     = "Helden steigen hinab, um den schlafenden Druiden Naralex zu wecken – und müssen erst Mutanus bezwingen.",
}
LEX.boss_thaurissan = {
    classification = "Endboss der Schwarzfelstiefen – Imperator der Dunkeleisenzwerge (Zwerg).",
    appearance  = "Mächtiger Dunkeleisen-Imperator in feuriger Rüstung, an der Seite seiner Gemahlin Moira.",
    distribution= "Der Kaisersitz in den Schwarzfelstiefen, tief im Schwarzfels.",
    behavior    = "Er herrscht über die Dunkeleisenzwerge und ruft Feuermagie und seine Gemahlin in die Schlacht.",
    strengths   = "Feuermagie, Imperatoren-Leibgarde und die Macht des dienstbaren Feuerlords.",
    weaknesses  = "Auf Garde und Magie angewiesen; sein Tod stürzt das Dunkeleisenreich in Wirren.",
    danger      = "Sehr hoch: Endboss der Schwarzfelstiefen und Herrscher der Dunkeleisenzwerge.",
    origin      = "Sein Vorfahr, der Hexenthane Thaurissan, beschwor im Krieg der Drei Hämmer versehentlich Ragnaros – ein Frevel, der die Dunkeleisenzwerge in Knechtschaft des Feuerlords brachte.",
    history     = "Seine Gemahlin Moira, Tochter König Magni Bronzebarts, macht seinen Tod zur Tragödie zwischen den Zwergenvölkern.",
}
LEX.boss_eranikus = {
    classification = "Endboss des Versunkenen Tempels – verderbter grüner Drache (Drachkin).",
    appearance  = "Gewaltiger grüner Drache, von Albtraum und Verderbnis gezeichnet.",
    distribution= "Der Tempel von Atal'Hakkar (Versunkener Tempel) im Sumpfland.",
    behavior    = "Sein verderbter Geist hütet den Tempel; er speit Gift und Schatten gegen Eindringlinge.",
    strengths   = "Drachenkraft, Gift- und Schattenmagie und die Verderbnis des Smaragdgrünen Traums.",
    weaknesses  = "Von Albtraum und Hakkars Kult gefangen; seine Befreiung ist letztlich seine Erlösung.",
    danger      = "Sehr hoch: Endboss des Versunkenen Tempels, ein gefallener Wächterdrache.",
    origin      = "Eranikus, ein Leutnant des grünen Aspekts Ysera, wurde im Tempel von Verderbnis und Albtraum gefangen.",
    history     = "Erst Jahre später findet er Erlösung – im Tempel aber begegnet man seinem verderbten Schatten.",
}

LEX.boss_hogger = {
    classification = "Berüchtigter Gnoll-Anführer im Wald von Elwynn (Gnoll) – Schrecken aller Jungabenteurer.",
    appearance  = "Ein ungewöhnlich großer, kräftiger Gnoll in Lederharnisch mit schwerer Axt.",
    distribution= "Nördlicher Wald von Elwynn, an der Lichtung von Fargodeep, inmitten seines Rudels.",
    behavior    = "Führt ein Flusspfoten-Rudel; bei niedriger Gesundheit ruft er Verstärkung und gerät in Wut.",
    strengths   = "Kräftiger Nahkampf, sein Rudel und eine für sein Level berüchtigte Zähigkeit.",
    weaknesses  = "Ohne sein Rudel bezwingbar – wurde aber dennoch unzähligen Helden zum Verhängnis.",
    danger      = "Berüchtigt: der wohl bekannteste niedrigstufige »Boss« Azeroths, Grab vieler Anfänger.",
    origin      = "Hogger ist der Anführer der Flusspfoten-Gnolle im Königreich Sturmwind.",
    history     = "Sein Name ist Kult – kaum ein Sturmwind-Held, der nicht einmal an Hogger gescheitert wäre.",
}

-- Eigene Skizzen (aus WoW-Pack-Art zu Sepia-Tafeln verarbeitet) statt geteilter Familien-Tafel
local OWNTEX = {
  boss_vancleef=1, boss_herod=1, boss_mograine=1, boss_whitemane=1, boss_doan=1,
  boss_rivendare=1, boss_gandling=1, boss_drakkisath=1, boss_thermaplugg=1,
  boss_theradras=1, boss_amnennar=1, boss_mutanus=1, boss_hogger=1,
  boss_charlga=1, boss_gahzrilla=1, boss_thaurissan=1, boss_eranikus=1,
}
for _,e in ipairs(BOSSES) do if OWNTEX[e.key] then e.tex = TEX .. e.key end end

-- vorne einfuegen -> Boss-Namen matchen vor der generischen Familie
for i = #BOSSES, 1, -1 do table.insert(ns.BESTIARY, 1, BOSSES[i]) end
ns._bestIndex = nil
