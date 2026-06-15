-- LA_Bestiary_Named2.lua  (Bio-Welle 2)
-- Weitere benannte Einzelwesen (restliche Dungeon-Endbosse) mit eigener,
-- recherchierter 3-Stufen-Lore. Vorne in ns.BESTIARY eingefügt -> Eigenname
-- schlägt die generische Familie. Skizze = Familien-Tafel.

local ADDON, ns = ...
if not ns or type(ns.BESTIARY) ~= "table" then return end
local TEX = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\"

local NAMED = {
    { key="boss_voone", name="Kriegsmeister Voone", latin="Endboss · Untere Schwarzfelsspitze", family="Boss (Troll · Gluthauer)", tex=TEX.."boss_voone",
      match={ names={ "Voone" } } },
    { key="boss_angerforge", name="General Zornesschmied", latin="Boss · Schwarzfelstiefen", family="Boss (Dunkeleisenzwerg)", tex=TEX.."boss_angerforge",
      match={ names={ "Zornesschmied", "Angerforge" } } },
    { key="boss_kirtonos", name="Kirtonos der Herold", latin="Boss · Scholomance", family="Boss (Dämon · Herold)", tex=TEX.."boss_kirtonos",
      match={ names={ "Kirtonos" } } },
    { key="boss_incendius", name="Lord Incendius", latin="Boss · Schwarzfelstiefen", family="Boss (Elementar · Feuer)", tex=TEX.."boss_incendius",
      match={ names={ "Incendius" } } },
    { key="boss_magmus", name="Magmus", latin="Boss · Schwarzfelstiefen", family="Boss (Riese · Magma)", tex=TEX.."boss_magmus",
      match={ names={ "Magmus" } } },
    { key="boss_ironaya", name="Ironaya", latin="Boss · Uldaman", family="Boss (Riese · Titanenwächterin)", tex=TEX.."boss_ironaya",
      match={ names={ "Ironaya" } } },
    { key="boss_grimlok", name="Grimlok", latin="Boss · Uldaman", family="Boss (Troll · Trogg-Anführer)", tex=TEX.."boss_grimlok",
      match={ names={ "Grimlok" } } },
    { key="boss_akumai", name="Aku'mai", latin="Endboss · Tiefschwarzgrotte", family="Boss (Bestie der Tiefe)", tex=TEX.."boss_akumai",
      match={ names={ "Aku" } } },
    { key="boss_emberseer", name="Pyrowächter Emberseer", latin="Boss · Obere Schwarzfelsspitze", family="Boss (Elementar · Feuer)", tex=TEX.."boss_emberseer",
      match={ names={ "Emberseer" } } },
}

ns.BESTIARY_LEX = ns.BESTIARY_LEX or {}
local LEX = ns.BESTIARY_LEX

LEX.boss_voone = {
    classification = "Boss der Unteren Schwarzfelsspitze – Kriegsmeister der Gluthauer-Trolle (Troll).",
    appearance  = "Hünenhafter Schwarzfels-Troll in Kriegsbemalung, mit Wurfäxten und Speeren.",
    distribution= "Die Untere Schwarzfelsspitze (LBRS) im Schwarzfels.",
    behavior    = "Führt die Gluthauer-Trolle, die sich den Schwarzfels mit Orks und Drakoniern teilen; deckt Gegner mit Wurfwaffen ein.",
    strengths   = "Wurfäxte, Betäubungswürfe und seine Troll-Kriegerschar.",
    weaknesses  = "Feuer hemmt die Troll-Regeneration; ohne seine Schar bedrängbar.",
    danger      = "Sehr hoch: einer der Endbosse der LBRS.",
    origin      = "Voone ist der Kriegsmeister der Gluthauer-Trolle (Smolderthorn) im Schwarzfels.",
    history     = "Die Gluthauer dienen dem Schwarzfels als Söldner und Wachen unter Voones Kommando.",
}
LEX.boss_angerforge = {
    classification = "Boss der Schwarzfelstiefen – General der Dunkeleisenzwerge (Zwerg).",
    appearance  = "Breitschultriger Dunkeleisen-General in glühender Plattenrüstung.",
    distribution= "Die Schwarzfelstiefen (BRT), Kommandozentrale der Dunkeleisen-Armee.",
    behavior    = "Befehligt die Garnison, ruft Verstärkung und schlägt mit feuergehärteten Waffen.",
    strengths   = "Schwere Rüstung, Feuerhiebe und herbeigerufene Soldaten.",
    weaknesses  = "Auf seine Garnison angewiesen; allein gestellt bezwingbar.",
    danger      = "Sehr hoch: einer der harten Bosse der Schwarzfelstiefen.",
    origin      = "Zornesschmied führt das Heer Imperator Thaurissans in den Tiefen des Schwarzfels.",
    history     = "Ein Schlüsselkommandant des Dunkeleisen-Reichs, das dem Feuerlord Ragnaros dient.",
}
LEX.boss_kirtonos = {
    classification = "Boss von Scholomance – geflügelter Herold der Nekromanten (Dämon).",
    appearance  = "Eine geflügelte, vampirische Schreckgestalt, die sich aus einem Menschenleib erhebt.",
    distribution= "Die Nekromantenschule Scholomance unter Caer Darrow.",
    behavior    = "Wird über ein Ritual beschworen, stürzt aus der Luft herab und saugt Lebenskraft.",
    strengths   = "Flug, Lebensentzug und versteinernder Schrecken.",
    weaknesses  = "An die Beschwörung gebunden; geweihte Magie trifft ihn hart.",
    danger      = "Sehr hoch: ein früher, tückischer Scholomance-Boss.",
    origin      = "Kirtonos dient als geflügelter Herold den Nekromanten von Scholomance.",
    history     = "Seine Beschwörung an der Kerzenpforte ist berüchtigt – wer das Ritual stört, weckt den Herold.",
}
LEX.boss_incendius = {
    classification = "Boss der Schwarzfelstiefen – Feuerelementar (Elementar).",
    appearance  = "Ein lodernder Elementar aus Magma und Zorn, ganz aus Glut geformt.",
    distribution= "Die Schwarzfelstiefen (BRT), in den heißen Hallen nahe dem Magma.",
    behavior    = "Schleudert Feuer und entzündet den Boden; ein Diener der Flammen Ragnaros'.",
    strengths   = "Feuermagie, Flächenbrand und elementare Zähigkeit.",
    weaknesses  = "Feuerschutz entschärft ihn; Frostmagie trifft hart.",
    danger      = "Hoch: ein feuriger Brocken auf dem Weg durch die Schwarzfelstiefen.",
    origin      = "Incendius ist ein Feuerelementar im Dienst des Dunkeleisen-Reichs.",
    history     = "Eines von vielen Flammenwesen, die seit Ragnaros' Beschwörung den Schwarzfels durchglühen.",
}
LEX.boss_magmus = {
    classification = "Boss der Schwarzfelstiefen – glühender Steinkoloss (Riese).",
    appearance  = "Ein massiger Koloss aus geschmolzenem Gestein, dessen Risse wie Lava glühen.",
    distribution= "Die Schwarzfelstiefen – Torwächter zum Thronsaal Imperator Thaurissans.",
    behavior    = "Bewacht den Weg in die Tiefe; stampft, schleudert Feuer und versperrt das Tor.",
    strengths   = "Steinhaut, Feuerschläge und schiere Masse.",
    weaknesses  = "Träge; massierter Schaden bringt den Koloss zu Fall.",
    danger      = "Sehr hoch: der Torwächter zu den heißesten Tiefen des Schwarzfels.",
    origin      = "Magmus wurde geschaffen, den Zugang zum kaiserlichen Thronsaal zu hüten.",
    history     = "Wer zum Imperator vordringen will, muss erst den glühenden Wächter bezwingen.",
}
LEX.boss_ironaya = {
    classification = "Boss von Uldaman – titanische Wächterin (Riese).",
    appearance  = "Eine gewaltige steinerne Wächterin der Titanen, erwacht aus langer Starre.",
    distribution= "Die titanische Ausgrabungsstätte Uldaman.",
    behavior    = "Erwacht, sobald ihr Siegel gebrochen wird, und schlägt mit steinernen Fäusten.",
    strengths   = "Steinhaut, erschütternde Schläge und titanische Größe.",
    weaknesses  = "Langsam; zwischen ihren Hieben verwundbar.",
    danger      = "Sehr hoch: eine der Wächterinnen, die Uldamans Erbe schützen.",
    origin      = "Von den Titanen geschaffen, um die Geheimnisse Uldamans zu bewachen.",
    history     = "Lange versiegelt – sie erwacht erst, wenn Sterbliche zu tief in das Titanen-Erbe vordringen.",
}
LEX.boss_grimlok = {
    classification = "Boss von Uldaman – ein Troll, der über die Troggs herrscht (Troll).",
    appearance  = "Ein Troll, der – einzigartig – eine Schar Troggs befehligt; an seiner Seite ein abgerichteter Basilisk.",
    distribution= "Die Tiefen von Uldaman, wo sich Troggs in den Titanenhallen eingenistet haben.",
    behavior    = "Hält die Troggs durch Einschüchterung bei der Stange; sein dressierter Basilisk versteinert Aufmüpfige.",
    strengths   = "Schläue, Blitzmagie, seine Trogg-Schar und ein abgerichteter Basilisk.",
    weaknesses  = "Ohne seine Schar bedrängbar; Feuer hemmt seine Regeneration.",
    danger      = "Hoch: der Trollanführer inmitten der Titanen-Ruinen Uldamans.",
    origin      = "Grimlok herrscht als einziger Troll über eine Schar Troggs in den Hallen Uldamans.",
    history     = "Ein seltenes Bild: ein Troll, der eine ganze Trogg-Sippe in den heiligen Hallen der Titanen befehligt.",
}
LEX.boss_akumai = {
    classification = "Endboss der Tiefschwarzgrotte – Bestie der Tiefe (Hydra).",
    appearance  = "Ein gewaltiges, mehrköpfiges Wasserungetüm, vom Schattenhammer als Gott verehrt.",
    distribution= "Die Tiefschwarzgrotte (Blackfathom Deeps) am Zoramstrand in Eschental.",
    behavior    = "Lauert im Wasser des heiligen Beckens und schlägt mit mehreren Mäulern und Gift zu.",
    strengths   = "Mehrere Köpfe, Gift und die Wucht eines Tiefen-Ungetüms.",
    weaknesses  = "An sein Becken gebunden; massierter Schaden bezwingt es.",
    danger      = "Sehr hoch: Endboss der Tiefschwarzgrotte.",
    origin      = "Aku'mai, Brut eines alten Ungetüms, wird vom Schattenhammer in Blackfathom verehrt.",
    history     = "Naga und Schattenhammer hüten das Becken, in dem die Bestie haust.",
}
LEX.boss_emberseer = {
    classification = "Boss der Oberen Schwarzfelsspitze – feuriger Wächter der Brut (Elementar).",
    appearance  = "Ein in Flammen gehülltes Wächterwesen, an Ketten arkaner Energie gebunden.",
    distribution= "Die Obere Schwarzfelsspitze (UBRS), in der Brutkammer der Drachen.",
    behavior    = "Wird von Orks angefacht und bricht los, sobald er frei ist – dann speit er Feuer.",
    strengths   = "Feuermagie, Flammenausbruch und wachsende Kraft, je länger er angefacht wird.",
    weaknesses  = "Während der Beschwörung verwundbar; Feuerschutz dämpft ihn.",
    danger      = "Sehr hoch: ein Schlüsselwächter auf dem Weg durch die UBRS.",
    origin      = "Emberseer wird von den Schwarzfels-Orks angefacht, um die Drachenbrut auszubrüten.",
    history     = "Sein Feuer wärmt die Eier des schwarzen Schwarms – wer ihn entfesselt, weckt einen Flammenzorn.",
}

for i = #NAMED, 1, -1 do table.insert(ns.BESTIARY, 1, NAMED[i]) end
ns._bestIndex = nil
