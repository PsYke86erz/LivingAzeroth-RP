-- LA_Bestiary_Named3.lua  (Bio-Welle 3 – Zonen-Rares + Auftakt-Boss)
-- Berühmte Open-World-Rares mit eigener, recherchierter Lore. Vorne eingefügt.

local ADDON, ns = ...
if not ns or type(ns.BESTIARY) ~= "table" then return end
local TEX = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\"

local NAMED = {
    { key="named_bangalash", name="König Bangalash", latin="Rare · Schlingendorntal", family="Raubkatze (weißer Tiger)", tex=TEX.."named_bangalash",
      match={ names={ "Bangalash" } } },
    { key="named_humar", name="Humar der Rudellord", latin="Rare · Brachland", family="Raubkatze (schwarzer Löwe)", tex=TEX.."named_humar",
      match={ names={ "Humar" } } },
    { key="named_lupos", name="Lupos", latin="Rare · Düsterwald", family="Wolf (Worg)", tex=TEX.."named_lupos",
      match={ names={ "Lupos" } } },
    { key="named_gesharahan", name="Gesharahan", latin="Rare · Brachland", family="Hydra (Seeungetüm)", tex=TEX.."named_gesharahan",
      match={ names={ "Gesharahan" } } },
    { key="boss_omokk", name="Hochlord Omokk", latin="Boss · Untere Schwarzfelsspitze", family="Boss (Oger · Felsspitz)", tex=TEX.."boss_omokk",
      match={ names={ "Omokk" } } },
}

ns.BESTIARY_LEX = ns.BESTIARY_LEX or {}
local LEX = ns.BESTIARY_LEX

LEX.named_bangalash = {
    classification = "Seltener Beutekönig des Schlingendorntals (Familie: Raubkatzen) – ein weißer Tiger.",
    appearance  = "Ein gewaltiger weißer Tiger mit schwarzen Streifen, größer als jedes gewöhnliche Dschungelraubtier.",
    distribution= "Das nördliche Schlingendorntal, sein angestammtes Jagdrevier.",
    behavior    = "Ein einzelgängerischer Apex-Jäger, der sein Revier gegen jeden Eindringling verteidigt.",
    strengths   = "Tödliche Pranken, Sprungkraft und die Schläue eines alten Jägers.",
    weaknesses  = "Allein und ortsgebunden; eine vorbereitete Gruppe bezwingt ihn.",
    danger      = "Hoch: eine begehrte Großwild-Trophäe von Nesingwarys Jägern.",
    origin      = "Bangalash ist der größte und älteste Tiger seines Reviers – ein König unter den Raubkatzen des Dschungels.",
    history     = "Sein Fell ist eine Trophäe, auf die Hemet Nesingwarys Safari ausdrücklich Jagd macht.",
}
LEX.named_humar = {
    classification = "Seltener schwarzer Löwe des Brachlandes (Familie: Raubkatzen).",
    appearance  = "Ein prächtiger schwarzer Löwe, dunkler und größer als die gewöhnlichen Steppenlöwen.",
    distribution= "Das Brachland, wo er einsam durch die Steppe streift.",
    behavior    = "Ein stolzer Einzelgänger, der sein Revier mit Gebrüll und Pranke behauptet.",
    strengths   = "Kraft, Schnelligkeit und die Präsenz eines Rudelführers ohne Rudel.",
    weaknesses  = "Allein; geschickte Jäger können ihn stellen – oder zähmen.",
    danger      = "Mäßig bis hoch: ein begehrtes Ziel, besonders für Jäger, die ihn als Gefährten wollen.",
    origin      = "Humar ist der berühmteste schwarze Löwe des Brachlandes.",
    history     = "Unter Jägern gilt er als Trophäe und legendärer Tierbegleiter zugleich.",
}
LEX.named_lupos = {
    classification = "Seltener Worg des Düsterwalds (Familie: Wölfe).",
    appearance  = "Ein großer, narbenübersäter schwarzer Worg mit glühenden Augen.",
    distribution= "Die Wälder um Rabenhügel in Düsterwald.",
    behavior    = "Streift einsam durch den finsteren Wald und fällt über alles her, was ihm begegnet.",
    strengths   = "Schnelligkeit, kräftiger Biss und die Zähigkeit eines alten Raubtiers.",
    weaknesses  = "Einzelgänger; ortsgebunden und stellbar.",
    danger      = "Mäßig: ein seltener Schrecken der Düsterwald-Pfade.",
    origin      = "Lupos ist ein besonders großer Worg, der im Schatten des Düsterwalds heimisch wurde.",
    history     = "Sein Fell ist eine begehrte Beute der Reisenden, die sich in den Wald wagen.",
}
LEX.named_gesharahan = {
    classification = "Seltene Hydra des Brachland-Sees (Familie: Hydra).",
    appearance  = "Eine gewaltige mehrköpfige Hydra, die aus den Tümpeln der Frischwasseroase emporbricht.",
    distribution= "Die Frischwasseroase (Lushwater Oasis) im nördlichen Brachland.",
    behavior    = "Lauert unter der Wasseroberfläche und schlägt mit mehreren Köpfen zu, wenn Beute ans Ufer kommt.",
    strengths   = "Mehrere Mäuler, Gift und die Wucht eines Seeungetüms.",
    weaknesses  = "An ihren See gebunden; an Land im Nachteil.",
    danger      = "Hoch: ein seltenes Ungetüm, das mancher Reisende unterschätzt.",
    origin      = "Gesharahan haust seit jeher in den Pools der Frischwasseroase.",
    history     = "Quilboar und Wagemutige meiden das tiefe Wasser, in dem die Hydra lauert.",
}
LEX.boss_omokk = {
    classification = "Auftakt-Boss der Unteren Schwarzfelsspitze – Oger-Hochlord (Oger).",
    appearance  = "Massiger Oger-Hochlord in grober Rüstung, Anführer der Felsspitzoger.",
    distribution= "Der Eingangsbereich der Unteren Schwarzfelsspitze (LBRS).",
    behavior    = "Herrscht über die Felsspitzoger, die sich den Schwarzfels mit Orks und Trollen teilen.",
    strengths   = "Rohe Ogerkraft, schwere Hiebe und seine Oger-Leibwache.",
    weaknesses  = "Stumpf; ohne seine Wache bezwingbar.",
    danger      = "Sehr hoch: einer der ersten Bosse der LBRS.",
    origin      = "Omokk führt die Felsspitzoger, die im Schwarzfels Unterschlupf fanden.",
    history     = "Sein Thron bewacht den Auftakt zur Unteren Schwarzfelsspitze.",
}

for i = #NAMED, 1, -1 do table.insert(ns.BESTIARY, 1, NAMED[i]) end
ns._bestIndex = nil
