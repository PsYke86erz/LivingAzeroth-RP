# Living Azeroth (v0.11.0)

## Neu in v0.11
- Keine Vollbild-Effekte mehr: Die Vignette/Verdunkelung wurde komplett
  entfernt. Auf Hardcore behindert so etwas die Sicht und kann toedlich sein -
  das Spielbild bleibt jetzt immer frei. Emotes (gaehnen, schmatzen...) bleiben.
- Koerpergewicht (RP-Gimmick): steigt durchs Essen (Suesses und Alkohol staerker),
  sinkt durch Bewegung (sauber ueber GetUnitSpeed erfasst). Daraus ergibt sich
  eine Kategorie: Untergewicht / Normalgewicht / Uebergewicht / Fettleibig.
  Werte sind in der Config justierbar (weightFoodGain / weightMoveBurn / Schwellen).
- Logbuch-Menue (Minimap-Button LINKSKLICK): zeigt Chronik (Titel + Statistik),
  das aktuelle Gewicht samt Kategorie und ein Ereignis-Logbuch (letzte Tode,
  Suchtentwicklung, Stufenaufstiege). Rechtsklick = Einstellungen.
- Sprache: vollstaendig auf Deutsch UND Englisch. Nicht-deutsche Clients sehen
  alles auf Englisch (Verfassung, Moral, Gewicht, Titel, Meldungen, Menue).
- Laeuft jetzt auf Classic Era 1.15 (Interface 11508) UND TBC 2.5.5 / Anniversary
  (Interface 20505) - eine TOC fuer beide Clients.


Immersives Survival-/RP-Framework fuer WoW Classic Era (1.15.8): Hunger, Durst,
Muedigkeit, Stress, Moral, Abhaengigkeiten, Temperatur/Kleidung, ein soziales
Netzwerk und ein sozialer Verfassungs-Spiegel. Greift NICHT ins Gameplay ein.

## Installation
1. Ordner `LivingAzeroth` nach `_classic_era_/Interface/AddOns/` kopieren.
2. `/reload` oder WoW neu starten.
3. Bei "Veraltet": Haekchen "Veraltete AddOns laden". Echten Build:
   `/dump select(4, GetBuildInfo())`, ggf. in die `.toc` eintragen.

## Sozialer Spiegel - Verfassung & Einheiten-Tooltip (NEU in 0.6)
Alle Werte werden zu einer Verfassung zusammengefasst:
Bluehend > Wohlauf > Angeschlagen > Ausgezehrt > Am Ende.
Diese Verfassung plus akuter Status (hungrig, durstig, erschoepft, angespannt,
frierend, schwitzend) wird ueber das Netzwerk geteilt.

Faehrst du mit der Maus ueber einen anderen Addon-Nutzer, steht in seinem Tooltip:
    Living Azeroth
    Verfassung: Ausgezehrt
      hungrig, frierend
    Wesen: Einzelgaenger

So wird aus sechs Einzelwerten ein echtes soziales Signal: du siehst, wem es
schlecht geht, und kannst reagieren. `/la who` listet alle in der Naehe samt
Verfassung und Status.

## Tag & Nacht, Chronik, Genesung (v0.10)
- Tag/Nacht: nachts (21-6 Uhr Serverzeit) wird man schneller muede - ausser man
  rastet in einer Taverne/Stadt - und es fuehlt sich kuehler an. Nutzt nur die
  Spieluhr (GetGameTime), keine unzuverlaessige Wetter-API.
- Chronik (/la chronik): zaehlt pro Charakter Mahlzeiten, Getraenke, Tode, aktive
  Tage und die laengste Straehne ohne Tod - und leitet daraus einen RP-Titel ab
  (Frischling, Wanderer, Der Geniesser, Veteran von Azeroth, Der Unbescholtene...).
- Genesung: direkt nach dem Tod ist man "Geschwaecht" (sichtbarer Buff, ~3 Min);
  in dieser Zeit kommt man nicht zur Ruhe und der Stress baut sich nicht ab.

## Sucht - schleichend, nicht sofort
Sucht kommt NICHT beim ersten Bissen. Zwei Stufen:
1. Gewoehnung: jeder Konsum eines "Lasters" erhoeht einen versteckten Zaehler.
   Unter der Schwelle (Standard 25 Konsume) passiert GAR NICHTS.
2. Sucht: erst oberhalb der Schwelle kann die Sucht wachsen - und auch dann nur
   mit kleiner Zufallschance pro Konsum. Pausiert man, baut sich die Gewoehnung
   wieder ab. Ergebnis: Sucht entsteht erst nach langer, regelmaessiger Nutzung.

Nur echte Laster machen suechtig (nicht "fast jedes Lebensmittel"):
- MANA    - hervorgezauberte/arkane Magier-Kost
- ALKOHOL - Bier, Wein, Schnaps
- KOFFEIN - Kaffee, Tee
- ZUCKER  - nur echte Suessigkeiten (Kuchen, Bonbon, Schokolade, Honig...)
Fleisch, Brot, Fisch, Obst, Wasser, Milch usw. machen NICHT suechtig - normale
Kost lindert bestehende Suechte sogar leicht.

## Moral reagiert auf die Umwelt (RP)
- In Hauptstaedten sinkt die Moral langsam (Laerm, Enge, Anonymitaet).
- Froehliche Emotes (/dance, /cheer, /laugh, /flirt, /applaud) heben sie.
- Tanzt/jubelt man neben einem anderen Addon-Nutzer: Extra-Bonus.

## Lebensmittel - datengetrieben statt Handarbeit
Keine 300-Zeilen-Liste. Essen vs. Trinken wird am ITEM-TOOLTIP erkannt:
"Mana" -> Getraenk, "Gesundheit/Leben" -> Essen. Das klassifiziert JEDES
Lebensmittel korrekt - Kochrezept-Ergebnisse, Fischgerichte, Festtags-Speisen,
egal wie sie heissen (auch z.B. Trichterwindentau, das namentlich nicht nach
Getraenk klingt). Werte aus dem benoetigten Level; Keyword-Erkennung (DE+EN)
nur noch fuer Sonderfaelle und als Rueckfall:
- Bier/Wein/Alkohol -> hebt Moral, "Beschwipst"
- Kaffee/Tee        -> macht wach, "Hellwach"
- Hervorgezaubertes -> arkane Abhaengigkeit
- Zuckriges         -> Zuckersucht
- Hochwertiges      -> Buff-Food ("Gut gestaerkt")
- echte Kost        -> entgiftet Abhaengigkeiten
Einzelwerte ueberschreiben: OVERRIDES in `Data/LA_Consumables.lua`.

## Temperatur & Kleidung (Layer 4)
Gefuehlte Temperatur = Zonenklima + Kleidungs-Isolation.
- Kalt: Dun Morogh, Alteracgebirge, Winterquell (+ Eis/Schnee/Frost im Namen)
- Heiss: Sengende Schlucht, Brennende Steppe, Tanaris, Un'Goro, Silithus, Oedland
- Gluehend: Lava/Geschmolzen/Blackrock/Magma im (Sub-)Zonennamen (Molten Core, Ragnaros)
- Kleidung: Pelz/Fell/Winter waermt, Leinen/Seide kuehlt, Platte staut Hitze.
  Warm in der Kaelte = angenehm, warm in der Lava = Backofen.
Effekte: Frier-/Schwitz-Emotes, blaue/orange Bildschirm-Toenung an den Extremen;
  Kaelte macht hungriger, Hitze durstiger. Schwimmen kuehlt aus (Meer = kalt).

## RP-Buffs (kein echter Spieleffekt)
Beschwipst (Moral ueber Zeit), Hellwach (Muedigkeit erholt sich unterwegs),
Gut gestaerkt. Icon-Reihe unter dem HUD mit Restzeit.

## HUD
Icon-Reihe (kreisrund) fuer Hunger, Durst, Muedigkeit, Stress, Moral, Temperatur. Icons dimmen
bei schlechtem Wert, Zahl faerbt sich gruen->rot, kritisch pulsiert. Frei
verschiebbar (ganzer Monitor), sperrbar, Tooltip mit allen Details.

## Befehle (`/la`)
menu, show/hide, lock/unlock, reset, minimap, effects, emotes,
presence <Typ>, commend <Name>, who, status, fill

## Selbst anpassen
- Icons: `UI/LA_HUD.lua` (ICON_DEFS), `UI/LA_Minimap.lua`
- Zonen-Temperaturen: `ZONE_TEMP` in `Systems/LA_Climate.lua`
- Keyword-Listen: oben in `Data/LA_Consumables.lua`
- Balancing: `ns.defaults.config` in `Core/LA_Core.lua`

## Bekannte Grenzen (ehrlich)
- Kein echter Blur (kein Shader-Zugriff) - Vignette als Ersatz.
- Konsum-Erkennung deckt jetzt Beutel, Aktionsleiste, Makros (/use) und Ausruestung ab.
- Konsum zaehlt sofort beim Anbeissen, nicht ueber den Ess-Channel verteilt.
- Zonen-Erkennung ueber lokalisierte Namen (DE+EN); andere Sprachen -> "gemaessigt".
- Sozialer Spiegel braucht beidseitig das Addon + Naehe (YELL-Reichweite).

## Struktur
    Core/      Util, Core (DB+Ticks), Events
    Data/      Consumables-Engine
    Systems/   Needs, Effects, Social, Stress, Dependency, Buffs, Climate
    UI/        HUD, Minimap, Tooltip, Config
