# Living Azeroth

Immersives Hardcore-RP-/Survival-Addon für **WoW Classic Era (1.15.8)** und **TBC (2.5.5)**.
Dein Charakter hungert, dürstet, friert, freut sich, leidet, entwickelt Eigenschaften, knüpft Bindungen – und schreibt darüber ein Abenteuerbuch.

## Systeme im Überblick

**Bedürfnisse** – Hunger, Durst, Müdigkeit mit Magen-Puffer: Essen sättigt über Zeit, ein voller Teller hält länger als eine Banane, Süßes sättigt schlecht und setzt an. Verbrauch skaliert mit Aktivität (Rast/Schlaf zehrt kaum, Kampf und Marsch zehren). 4039 Verbrauchsgüter aus Era+TBC sind über die offizielle Blizzard-Item-Datenbank klassifiziert – inkl. Tränke, Elixiere, Fläschchen und Event-/Festtagskost; jeder Trank zählt als Schluck.

**Moral** – kehrt von selbst zu einer persönlichen *Grundhaltung* zurück (Homöostase) und wird von Erfolgen, Gesellschaft, Entdeckungen, Festmählern, Verlusten und Dauerstress bewegt. Die Grundhaltung driftet über Wochen dem gelebten Leben hinterher: Der Charakter, den du spielst, wird der Charakter, den du hast.

**Stress** – steigt durch Mangel, extremes Klima, Nachtreisen, Dauermärsche, Kampfketten, Verluste und lange Einsamkeit (Einzelgänger immun, Gesellige doppelt); sinkt in Tavernen, sicheren Städten, am eigenen Lagerfeuer, im Schlaf, bei Quests und in guter Gesellschaft. Moral moduliert den Abbau – nie Kampfwerte.

**Charakterzüge** – 30 verborgene Pfade, allein durchs Spielen: von Wanderer und Beschützer über Kämpfer, Nachtschwärmer, Einsiedler, Angler, Koch, Reiter, Anführer und Weltenbummler bis Feilscher, Tänzer, andächtig, wetterfest und „vom Tod gezeichnet". Jede Eigenschaft entsteht unbewusst aus gezählten Taten und Zeiten, moduliert spürbar Stress/Moral/Krankheit – und bekommt ihren Tagebuch-Moment.

**Beziehungen** – jeder Mitspieler bekommt Bindung (0–100), Meilensteine (erste Begegnung mit Ort, erster Dungeon, erstes Feuer, geteilter Beinahe-Tod) und Erwähnungs-Cooldowns. Funktioniert ohne Addon beim Gegenüber. Gruppenzustand (Zusammenhalt/Spannung/Vertrauen) färbt die Erzählung.

**Gedächtnis & Träume** – der Charakter erinnert sich an Orte seiner Tode, Triumphe und Abstiege, begrüßt vertraute Gesichter nach Wochen, träumt nach langer Abwesenheit das Erlebte und denkt zwischen zwei Schritten eigene Gedanken. Gefühle färben die Stimme des Buchs. Er träumt von engen Gefährten, erkennt eigene Gewohnheiten und grübelt über Widersprüche in sich selbst.

**Tagebuch** (`/la tagebuch`) – prozedurales Abenteuerbuch: Fließtext mit Tag, Uhrzeit, Ort; Ton nach Rasse, Klasse, Stress und Moral; Kapitel; Anti-Wiederholung. Sätze werden aus Fragmenten komponiert (Einstieg/Kern/Färbung/Ausklang, kontextsensitiv nach Nacht, Klima, Hunger, Gesellschaft) – tausende einzigartige Kombinationen pro Ereignis – jetzt auch für Träume, Erinnerungen und innere Konflikte (zweite Eventklasse seit 0.26 kompositorisch), tonrein und vollständig offline. Höhepunkte werden mit kleinen Skizzen illustriert (Karten, Bossköpfe, abgezeichnete Beute), die Tage folgen der Spieluhr, gesetzt in IM Fell English, einer echten Buchschrift des 17. Jahrhunderts (beiliegend, SIL OFL). Dungeon-Läufe werden als EINE Geschichte erzählt (Gruppe als Einheit, Gefechte, Rettungen, Beute), seltene Drops erscheinen in Seltenheitsfarbe samt Empfänger. Routine (Mahlzeiten, Scharmützel) wird zu einer Tageszeile verdichtet.

**Außerdem** – Krankheiten (moral-moduliert), Abhängigkeiten (Alkohol/Koffein/Zucker/Mana/Alchemie, Komfortverhalten bei Tiefmoral), Klima/Temperatur je Zone, Körpergewicht, Chronik, Logbuch, HUD.

## Befehle
`/la` Menü · `/la tagebuch` Abenteuerbuch · `/la chronik` · `/la status` · `/la wesen` Charakterblatt · `/la commend <Name>` · `/la hilfe` für alles Weitere.

## Technik
- SavedVariables: `LivingAzerothDB` (Account), `LivingAzerothCharDB` (Charakter).
- Patch-Notes-Fenster erscheint genau einmal pro neuer Version (Patreon/Discord-Links in `UI/LA_Update.lua` pflegbar).
- Item-DB: `Data/LA_ItemDB.lua`, generiert aus der Blizzard Game-Data-API (Namespaces `static-classic1x-eu`, `static-classic-eu`); Regeneration jederzeit möglich, Heuristik-Fallback für unbekannte IDs.
- Validierung: `luac5.1 -p` auf allen Dateien + Mock-Testsuite in deDE und enUS.

Ehrliche Grenzen: kein Magenknurren-Sound (keine passende Sound-API), nur das **eigene** Lagerfeuer ist erkennbar, Addon-Wetter wurde bewusst entfernt (simuliertes Wetter widerspricht dem sichtbaren Client-Wetter – Klima läuft über Zonenprofile und Tag/Nacht).
