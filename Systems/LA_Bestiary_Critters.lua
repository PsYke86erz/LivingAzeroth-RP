-- LA_Bestiary_Critters.lua  (NEU in v0.50)
-- Normale Tiere Azeroths als EIGENE Kleintier-Eintraege (vorher generische
-- Niederes-Getier-Tafel). Vorne eingefuegt -> matchen vor dem generischen critter.
local ADDON, ns = ...
if not ns or type(ns.BESTIARY) ~= "table" then return end
local TEX = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\"

local CR = {
  { key="crit_deer", name="Reh", latin="Cervus Sylvaticus", family="Kleintier (Wild)", tex=TEX.."crit_deer",
    match={ names={ "Reh","Hirsch","Rehkitz","Deer","Stag" } },
    lore="Ein scheues Waldtier mit großen Augen, das beim kleinsten Geräusch flüchtet. Harmlos.",
    attrs={ {"Typ","Kleintier"},{"Gefahr","Keine"},{"Lebensraum","Wälder, Lichtungen"},{"Verhalten","Scheu, flüchtig"},{"Achtung","Schneller weg als du gucken kannst"} } },
  { key="crit_chicken", name="Huhn", latin="Gallus Domesticus", family="Kleintier (Geflügel)", tex=TEX.."crit_chicken",
    match={ names={ "Huhn","Henne","Küken","Chicken" } },
    lore="Gackerndes Federvieh der Höfe, das emsig den Boden nach Körnern abpickt.",
    attrs={ {"Typ","Kleintier"},{"Gefahr","Keine"},{"Lebensraum","Höfe, Dörfer"},{"Verhalten","Pickt, gackert"},{"Achtung","Das geheime Huhn-Emote"} } },
  { key="crit_cow", name="Kuh", latin="Bos Domesticus", family="Kleintier (Vieh)", tex=TEX.."crit_cow",
    match={ names={ "Kuh","Kalb","Rind","Cow" } },
    lore="Ein gemächlicher Wiederkäuer, der den ganzen Tag kaut und gleichmütig in die Ferne blickt.",
    attrs={ {"Typ","Kleintier"},{"Gefahr","Keine"},{"Lebensraum","Weiden, Höfe"},{"Verhalten","Kaut, döst"},{"Achtung","Muht vorwurfsvoll"} } },
  { key="crit_sheep", name="Schaf", latin="Ovis Domestica", family="Kleintier (Vieh)", tex=TEX.."crit_sheep",
    match={ names={ "Schaf","Lamm","Widder","Sheep" } },
    lore="Eine wandelnde Wolke aus Wolle, die blökend der Herde folgt.",
    attrs={ {"Typ","Kleintier"},{"Gefahr","Keine"},{"Lebensraum","Weiden, Hügel"},{"Verhalten","Herdentier, blökt"},{"Achtung","Polymorph lässt grüßen"} } },
  { key="crit_pig", name="Schwein", latin="Sus Domesticus", family="Kleintier (Vieh)", tex=TEX.."crit_pig",
    match={ names={ "Ferkel","Hausschwein","Schweinchen","Pig" } },
    lore="Ein rundliches Hofschwein, das grunzend im Schlamm nach Fressbarem wühlt. Nicht zu verwechseln mit dem wilden Eber.",
    attrs={ {"Typ","Kleintier"},{"Gefahr","Keine"},{"Lebensraum","Höfe, Suhlen"},{"Verhalten","Wühlt, grunzt"},{"Achtung","Liebt Matsch"} } },
  { key="crit_rabbit", name="Kaninchen", latin="Oryctolagus Minor", family="Kleintier", tex=TEX.."crit_rabbit",
    match={ names={ "Kaninchen","Häschen","Hase","Rabbit" } },
    lore="Ein flauschiger Hoppler mit wachen Ohren, der bei Gefahr im Zickzack davonschießt.",
    attrs={ {"Typ","Kleintier"},{"Gefahr","Keine"},{"Lebensraum","Wiesen, Wälder"},{"Verhalten","Hoppelt, äst"},{"Achtung","Zickzack-Flucht"} } },
  { key="crit_frog", name="Frosch", latin="Rana Palustris", family="Kleintier (Amphibie)", tex=TEX.."crit_frog",
    match={ names={ "Frosch","Laubfrosch","Frog" } },
    lore="Ein glitschiger Lurch am Wasserrand, der Fliegen schnappt und bei Sonnenuntergang ein Konzert anstimmt.",
    attrs={ {"Typ","Kleintier"},{"Gefahr","Keine"},{"Lebensraum","Teiche, Sümpfe"},{"Verhalten","Hüpft, quakt"},{"Achtung","Kein verwunschener Prinz"} } },
  { key="crit_squirrel", name="Eichhörnchen", latin="Sciurus Vulgaris", family="Kleintier", tex=TEX.."crit_squirrel",
    match={ names={ "Eichhörnchen","Squirrel" } },
    lore="Ein flinker Kletterer mit buschigem Schwanz, der Nüsse hortet und durch die Wipfel huscht.",
    attrs={ {"Typ","Kleintier"},{"Gefahr","Keine"},{"Lebensraum","Wälder, Bäume"},{"Verhalten","Klettert, hamstert"},{"Achtung","Versteckt mehr als es findet"} } },
  { key="worm", name="Fleischfressender Wurm", latin="Vermis Carnivorus", family="Wurm (Bestie)", tex=TEX.."worm",
    match={ names={ "Fleischfressender","Nervenwurm","Schlundwurm","Wucherwurm","Kriechwurm","Made" } },
    lore="Ein beinloser, segmentierter Schlund auf der Suche nach Aas und Fleisch. Aus der Erde schnellt er hoch, wo man ihn nicht erwartet.",
    attrs={ {"Typ","Wildtier (Wurm)"},{"Gefahr","Mäßig"},{"Lebensraum","Höhlen, Friedhöfe, verseuchte Erde"},{"Verhalten","Lauert vergraben, schnappt zu"},{"Achtung","Greift aus dem Boden an"} } },
  { key="wildtier", name="Wildwesen", latin="Bestia Indeterminata", family="Wildtier (unbestimmt)", tex=TEX.."wildtier",
    match={ names={} },
    lore="Ein wildes Geschöpf Azeroths, das noch keiner Gattung sicher zugeordnet ist. Sieh es dir genauer an, dann verrät die Tafel mehr.",
    attrs={ {"Typ","Wildtier"},{"Gefahr","unbekannt"},{"Lebensraum","Wildnis Azeroths"},{"Verhalten","noch nicht beobachtet"} } },
}

ns.BESTIARY_LEX = ns.BESTIARY_LEX or {}
local LEX = ns.BESTIARY_LEX
local function lex(k, cl, ap, di, be, st, we, da, og, hi)
  LEX[k]={ classification=cl, appearance=ap, distribution=di, behavior=be, strengths=st, weaknesses=we, danger=da, origin=og, history=hi }
end
lex("crit_deer","Aus der Familie der Rehe – harmloses Wild (Kleintier).","Schlanke Waldtiere mit braunem Fell, großen Ohren und wachen Augen.","Wälder ganz Azeroths: Elwynn, Teldrassil, Dämmerwald, Tirisfal.","Äst in der Dämmerung und flüchtet bei der kleinsten Störung.","Feines Gehör, Schnelligkeit und Tarnung im Unterholz.","Wehrlos – jeder Jäger ist ihm überlegen.","Keine: ein Reh greift nie an, es rennt nur.","Teil des natürlichen Waldlebens seit Anbeginn.","Beliebtes Wild der Jäger und vertrauter Anblick auf jeder Lichtung.")
lex("crit_chicken","Aus der Familie der Hühner – harmloses Hofgeflügel (Kleintier).","Gefiederte Zweibeiner mit Kamm und Schnabel, in Weiß, Braun und Schwarz.","Höfe und Dörfer überall: Sturmwind, Dun Morogh, Brill.","Pickt unermüdlich den Boden ab und gackert bei jeder Gelegenheit.","Es legt Eier – und ist erstaunlich schwer zu fangen.","Wehrlos und vergesslich.","Keine – außer für Körner.","Seit jeher Begleiter der Bauern Azeroths.","Berüchtigt für das geheime Huhn-Emote, das Sammler zur Verzweiflung treibt.")
lex("crit_cow","Aus der Familie der Rinder – friedliches Vieh (Kleintier).","Massige Wiederkäuer mit Hörnern und sanftem Blick, meist gefleckt.","Weiden und Höfe: Vorgebirge, Westfall, das Taurenland Mulgore.","Kaut, döst und zieht gemächlich von Grasbüschel zu Grasbüschel.","Geduld. Sehr viel Geduld.","Langsam, harmlos, leicht zu erschrecken.","Keine.","Domestiziert von Menschen und Taurenstämmen.","Liefert Milch, Leder und ein beruhigendes Muhen über die Felder.")
lex("crit_sheep","Aus der Familie der Schafe – wolliges Vieh (Kleintier).","Rundliche Wollknäuel auf dünnen Beinen, blökend und gesellig.","Weiden und Hügel: Vorgebirge, Hügel von Hügelsbrad, Elwynn.","Folgt blökend der Herde und grast den ganzen Tag.","Dicke Wolle gegen Kälte – sonst nichts.","Wehrlos und leicht abzulenken.","Keine.","Seit Generationen für Wolle und Fleisch gehalten.","Aus unerfindlichen Gründen das Lieblingsziel der Magier-Verwandlung.")
lex("crit_pig","Aus der Familie der Hausschweine – Hofvieh (Kleintier).","Rundliche, rosa bis fleckige Tiere mit Ringelschwanz und Rüssel.","Höfe und Suhlen: Westfall, Vorgebirge, Dörfer überall.","Wühlt grunzend im Schlamm nach allem Essbaren.","Ein guter Geruchssinn fürs Fressen.","Träge, harmlos – nicht der wilde Eber.","Keine.","Domestiziert; sein wilder Vetter, der Eber, blieb gefährlich.","Lieferant von Speck und heimlicher Star jeder Bauernhof-Idylle.")
lex("crit_rabbit","Aus der Familie der Kaninchen – flinkes Kleingetier (Kleintier).","Kleine Pelztiere mit langen Ohren und kräftigen Hinterläufen.","Wiesen und Wälder: Elwynn, Teldrassil, Schlingendorntal.","Äst vorsichtig und flieht im Zickzack, sobald Gefahr droht.","Tempo, Wendigkeit und gutes Gehör.","Vollkommen wehrlos.","Keine.","Teil des natürlichen Kleinlebens überall.","Putziger Anblick – und gelegentlich gesuchtes Sammelobjekt.")
lex("crit_frog","Aus der Familie der Frösche – harmlose Amphibien (Kleintier).","Glitschige Lurche mit feuchter Haut, Schwimmhäuten und Glupschaugen.","Teiche, Sümpfe und Ufer: Sumpfland, Düstermarschen, Brachland-Oasen.","Schnappt Insekten und stimmt bei Dämmerung ein Quaken an.","Sprungkraft und Tarnung im Schilf.","Wehrlos außerhalb des Wassers.","Keine.","Teil jedes gesunden Feuchtgebiets.","Trotz aller Märchen blieb jeder geküsste Frosch ein Frosch.")
lex("crit_squirrel","Aus der Familie der Eichhörnchen – flinkes Baumgetier (Kleintier).","Kleine Nager mit buschigem Schwanz, rotbraun bis grau.","Wälder mit altem Baumbestand: Elwynn, Eschental, Tirisfal.","Huscht durch die Wipfel und versteckt Nüsse für den Winter.","Kletterkunst und Schnelligkeit.","Winzig und wehrlos.","Keine.","Heimisch in jedem alten Wald Azeroths.","Vergräbt mehr Nüsse, als es je wiederfindet – und pflanzt so Wälder.")

lex("worm","Aus der Familie der Würmer – beinlose, fleischfressende Aaskriecher (Wildtier).","Lange, segmentierte Leiber ohne Gliedmaßen, mit ringförmigem Zahnmaul; blass und glitschig.","Höhlen, Friedhöfe und verseuchte Erde: die Pestländer, das Sumpfland, dunkle Grüfte.","Lauert vergraben und schnellt hoch, sobald sich Beute nähert; frisst Aas und Lebende.","Überraschungsangriff aus dem Boden und ein zermalmendes Schlundmaul.","Träge im offenen Feld; außerhalb seines Hinterhalts berechenbar.","Mäßig: einzeln lästig, in befallenen Höhlen aber eine Plage.","Gedeiht, wo Tod und Verwesung den Boden tränken.","Wo Geißel oder alte Schlachtfelder die Erde vergifteten, wimmelt es bald von diesen Kriechern.")

lex("wildtier","Ein noch nicht näher bestimmtes Wildtier Azeroths.","Gestalt und Merkmale werden mit jeder Beobachtung klarer.","Überall dort, wo wildes Leben gedeiht.","Verhält sich wie ein Tier seines Schlages – beobachte weiter.","Die Stärken zeigen sich erst bei näherer Betrachtung.","Auch die Schwächen offenbaren sich mit der Zeit.","Vorerst unbestimmt.","Ein Geschöpf der Wildnis, dessen Art noch zu klären ist.","Sobald du mehr über sein Verhalten weißt, ordnet das Buch es genauer ein.")

for i=#CR,1,-1 do table.insert(ns.BESTIARY,1,CR[i]) end
ns._bestIndex = nil
