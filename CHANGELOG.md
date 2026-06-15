# Living Azeroth – Changelog

## 0.60.0 – 2026-06-14 – Bild-Großansicht + Buch-Sound

- **Klick auf das Kreaturen-Bild** öffnet die Tafel jetzt in **großer 512er-Ansicht** (mittig, abgedunkelter Hintergrund, Klick schließt).
- **Buch-/Blätter-Sound** beim Aufschlagen des Buchs, beim Umblättern (Eintrag anklicken) und beim Großziehen eines Bildes (mit Client-Fallbacks).

## 0.59.1 – 2026-06-14 – Trophäen-Anzeige entwirrt

- In der Forscher-Bilanz wird pro Kategorie nur noch die **höchste erreichte Stufe** gezeigt (statt „10 …" UND „25 …" untereinander) – plus das nächste Ziel. Die Chat-Meldungen beim Erreichen jeder Stufe bleiben.

## 0.59.0 – 2026-06-14 – Erzfeind richtig gedacht + Buch-Specials zentriert

- **Erzfeind neu definiert:** zählt jetzt der, der DICH am knappsten überleben ließ – das Buch trackt den Schaden, den Kreaturen DIR zufügen (größter Treffer + tiefster HP-Stand). Anzeige: „ließ dich auf X% sinken". (Vorher fälschlich = meist-erlegtes Wesen.)
- **Gefährlichste Beute** zählt nur noch tatsächlich erlegte Wesen.
- **Forscher-Bilanz & Eintrag des Tages** stehen oben im Buch jetzt **zentriert** und in der Titelschrift (MORPHEUS), klar abgesetzt vom Kreatur-Verzeichnis.

## 0.58.2 – 2026-06-14 – Buch-Verzeichnis: Specials sauber abgesetzt

- Forscher-Bilanz & Eintrag des Tages sind jetzt durch eine Trennlinie („—— Kreaturen ——") klar vom Kreatur-Verzeichnis getrennt.
- Eintrag des Tages zeigt keinen überlaufenden Namen mehr; Selektions-Marker (») jetzt auch dort.

## 0.58.1 – 2026-06-14 – Fix: Kojote/Schakal sind Hundeartige (Wolf), keine Hyänen

- „Kojote" und „Schakal" aus der **Hyänen**-Familie entfernt und der **Wolf**-Familie zugeordnet – beides sind Caniden, keine Hyänen. Heilt rückwirkend beim /reload.

## 0.58.0 – 2026-06-14 – Buch-Specials: Forscher-Bilanz, Trophäen, Eintrag des Tages, Ungejagt-Marker

- **Forscher-Bilanz** (eigene Seite oben im Inhaltsverzeichnis): Gattungen-Fortschritt in %, verzeichnete Wesen, Erlegungen gesamt, **Erzfeind** (meist-erlegtes Wesen), **gefährlichste Beute** (höchstes Level), bereiste Zonen, Tage im Felde + Trophäen-Liste.
- **Trophäen/Meilensteine**: Chat-Ping bei 10/25/50 Gattungen, 100/500/1000 Erlegungen und der ersten vollständig erforschten Gattung (Stufe 3). Werden pro Charakter gespeichert.
- **Eintrag des Tages**: täglich-rotierend ein entdecktes Wesen direkt anspringbar.
- **„· ungejagt"-Marker** im Verzeichnis für Wesen, die du gesehen, aber noch nie erlegt hast (Hardcore-Hinweis).
- Fortschritts-% auch in der Verzeichnis-Kopfzeile. Alles aus vorhandenen Daten (Kills/Zonen/Level/Tage), kein neuer Speicher nötig außer der Trophäen-Merkliste.

## 0.57.0 – 2026-06-14 – Ghul- & Wildtier-Skizzen final

- **Ghul-Tafel** durch die neue, schön-widerliche Skizze ersetzt (gilt für alle Ghule: Seuchenverbreiter, Knochenkauer, Hirnfresser, Fleischfresser …).
- **Wildtier-Fallback-Tafel** bekommt eine eigene Skizze (statt Unbekannt-Platzhalter).
- md5-verifizierter Deploy, LuaJIT-Parse.

## 0.56.0 – 2026-06-14 – Schluss mit "Unbekannt": Kreaturtyp-Tabelle gegen offizielle deDE-Strings korrigiert

- **Ursache gefunden** (gegen wowpedia API_UnitCreatureType, deDE-Spalte geprüft): die Typ->Tafel-Tabelle kannte **„Wildtier" (Beast) gar nicht** und hatte Critter falsch als „niederes tier" statt **„Kleintier"** – darum landeten Bestien und z. B. das Huhn unter „Unbekannt".
- **Komplett neu gemappt:** alle 14 deutschen Typen (Wildtier, Kleintier, Dämon, Drachkin, Elementar, Gaswolke, Riese, Humanoid, Mechanisch, Haustier, Nicht spezifiziert, Totem, Untoter, Ungezähmtes Tier).
- **Generische „Wildtier"-Tafel** als Fallback + Resolve gibt jetzt **immer** eine Tafel zurück → **„Unbekanntes Wesen" erscheint nicht mehr**. Heilt rückwirkend beim /reload; sobald ein Wesen anvisiert wird, ordnet es sich exakt ein.

## 0.55.0 – 2026-06-14 – Erkennungs-Audit: Worg/Worgen-Bug + Lücken geschlossen

- **Bugfix Worg/Worgen:** Die Worgen-Familie matchte auf „Worg" und schnappte sich dadurch Worg-**Bestien** (z. B. „Worg der Blutäxte", „Worgwelpe") und machte sie zu Worgen-Humanoiden. Keyword jetzt „**Worgen**" (exakt) → Worg-Bestien lösen wieder über die Wildtier-Familie (Wolf) auf.
- **Lücken geschlossen** (gegen die 2839-Namen-DB auf Kollisionen geprüft):
  - Dämon: + Höllenhund, Inferno, Schreckenslord (= Mal'Ganis & Co.), Mannoroc
  - Naga: + Myrmidone, Sirene
  - Raptor: + Ravasaur
- Befund des Audits: die Erkennung ist bereits sehr breit (56 Familien, hunderte Keywords). Weitere Blind-Erweiterung birgt Fehltreffer-Risiko (wie bei der 0.46-Bereinigung) – daher gezielt statt pauschal.

## 0.54.0 – 2026-06-14 – Ghul-Erkennung erweitert (Seuchenverbreiter & Co.)

- **Ghul-Familie** erkennt jetzt auch **Seuchenverbreiter, Knochenkauer, Hirnfresser, Fleischfresser** – allesamt Ghule, die vorher als Zombie/Unbekannt einsortiert wurden.
- **Konflikt entschärft:** Die Wurm-Familie matcht nur noch „Fleischfressender" (der Wurm), damit der Ghul „Fleischfresser" nicht fälschlich zur Wurm-Tafel wandert.
- Heilt rückwirkend per Re-Resolve beim /reload.

## 0.53.0 – 2026-06-14 – Wurm-Familie + bessere Oger/Defias/Zombie-Skizzen

- **Neue Familie: Würmer** 🪱 (`worm`) – Fleischfressender Wurm & Co. landen jetzt auf einer eigenen Tafel statt unter „Unbekannt". Match über „Fleischfress…/Nervenwurm/Schlundwurm/Made" (bewusst NICHT bare „Wurm", sonst würde Frostwurm/Lindwurm = Drache getroffen).
- **Skizzen ersetzt** (waren hässlich): Oger, Defias, Zombie.
- LuaJIT-Parse + md5-Deploy. Heilt rückwirkend per Re-Resolve beim /reload.

## 0.52.0 – 2026-06-14 – Ghul-vs-Zombie-Fix

- **Erkennung:** Die generischen Keywords „Verfaulter"/„Verrotteter" aus der **Zombie**-Familie entfernt – sie fingen u. a. den „Verfaulten Ghul" weg, der korrekt zur **Ghul**-Tafel gehört (wie schon bei der 0.46-Affix-Bereinigung). Ghule bleiben jetzt Ghule.
- Heilt rückwirkend per Re-Resolve beim nächsten /reload.

## 0.51.0 – 2026-06-14 – Bessere Skizzen (Eber/Skelett) + restliche Verlies-Bosse

- **Eber** und **Skelett**: Familien-Tafeln durch sauberere Skizzen ersetzt (Eber war mies, Skelett zu „verfault" – jetzt klare Knochen).
- **3 neue Verlies-Bosse** mit eigener Tafel + Lore: **Bazil Thredd** (Defias-Anführer), **Targorr der Schreckliche** (Ork-Henker der Blackrock), **Dextren Ward** (Defias-Schläger). Damit ist „Das Verlies" mit Kam Deepfury & Hamhock komplett.
- LuaJIT-Parse + md5-verifizierter Deploy.

## 0.50.1 – 2026-06-14 – Bugfix: Alt-Einträge heilen automatisch (Re-Resolve beim Login)

- **Kernproblem behoben:** Verzeichnete Wesen wurden bei einer veralteten Einordnung festgehalten (`fam` wurde nur gesetzt, wenn leer). Dadurch blieben z. B. **Splitterfäuste-Oger unter „Mensch", Huhn unter „Unbekannt", Hamhock/Kam Deepfury ohne eigene Tafel, Stitches unter „Skelett"** hängen.
- **Neu:** `ns:BestiaryReresolve()` läuft bei jedem **PLAYER_LOGIN** und löst jeden gespeicherten Namen erneut gegen den aktuellen Index auf → neue Einträge/Keywords (Kleintiere, Verlies-Bosse, Stitches, Splitterfäuste→Oger) greifen **rückwirkend**, ohne neu erlegen zu müssen.
- `upsertBeast` aktualisiert `fam` jetzt auch beim Re-Kill auf den besten aktuellen Match (vorher nur wenn leer).
- Heißt für dich: einmal `/reload`, und Huhn, Hamhock, Kam Deepfury, Stitches & die Splitterfäuste springen auf ihre korrekte Tafel.

## 0.50.0 – 2026-06-14 – Große Skizzen-Welle: Bosse, Clans, Kleintiere & neue Mobs

**Eigene Tafeln (KI, sauberer Sepia-Stil, wasserzeichenfrei):**
- **17 Dungeon-Bosse** sauber neu bzw. erstmals eigen: VanCleef, Herod, Mograine, Weißsträhne, Doan, Rivendare, Gandling, Drakkisath, Thermaplugg, Theradras, Amnennar, Mutanus, Hogger + neu **Charlga, Gahz'rilla, Thaurissan, Eranikus**.
- **17 Clans** mit eigener Tafel (vorher geteilte Familientafel): Troll-Stämme (Gurubashi/Blutskalp/Schädelspalter = Dschungel, Hakkari-Blutkult, Sandwüter, Frostmähne, Amani/Moosschinder = Wald), Gnoll-Rudel (×4), Quilboar (×2), Gordok-Oger, Blaukiemen-Murloc, Syndikat.
- **8 Kleintiere als NEUE Einträge** (eigene Seite + Lore): Huhn, Kuh, Schaf, Schwein, Kaninchen, Frosch, Hirsch, Eichhörnchen (`LA_Bestiary_Critters.lua`).
- **3 neue Mobs**: Kam Deepfury (Dunkeleisenzwerg) + Hamhock (Oger-Magier) aus dem **Sturmwind-Verlies**, sowie **Stitches/„Kleiner"** (Abscheulichkeit, Dämmerwald, Abercrombies Werk) – `LA_Bestiary_Named4.lua`.

**Erkennung:** „Splitterfäuste"-Oger (Feuertreiber/Feuerwirker/Zuchtmeister der Splitterfäuste) lösen bereits korrekt auf die Oger-Tafel auf. Stitches matcht exakt auf „Kleiner" (kein Substring) + „Stitches".
- Alle Tafeln byte-genaue 512×512-TGA; LuaJIT-Parse + md5-verifizierter Deploy.

## 0.49.0 – 2026-06-14 – Eigene Skizzen für alle 25 namhaften Wesen

- **25 benannte NPCs** haben jetzt eine **eigene Bestiarium-Tafel** statt der geteilten Familien-Skizze – einheitlicher KI-generierter Sepia-Federzeichnungs-Stil (wasserzeichenfrei):
  - Weltbosse/Drachen: Lord Kazzak, Azuregos + die 4 Albtraumdrachen Ysondre/Lethon/Emeriss/Taerar (teilen bewusst eine grüne Drachentafel)
  - Dungeon-Bosse: Omokk, Voone, Zornesschmied, Kirtonos, Incendius, Magmus, Ironaya, Grimlok, Aku'mai, Emberseer, Arugal, Wyrmthalak, Archaedas
  - Rares: Bangalash, Humar, Lupos, Gesharahan, Mor'Ladim, Eliza
- Tafeln als byte-genaue 512×512-TGA in Textures\\Bestiary; tex der Einträge auf den eigenen Key umgestellt.
- LuaJIT-Parse + md5-verifizierter Deploy.

## 0.48.0 – 2026-06-14 – Kategorie-Audit: 7 falsche Kreaturtypen korrigiert + Konsistenz

**Typ-Korrekturen (gegen warcraft.wiki.gg + Wowhead Classic geprüft):**
- **Worgen, Harpyie, Yeti**: standen als „Bestie (Humanoid)" – in Classic sind alle drei **Humanoid** (Worgen & Yeti sind sogar die skinbaren Humanoid-Ausnahmen). Jetzt „Humanoid (Bestie)" / „Humanoid (geflügelt)" / „Humanoid (Wildmensch)".
- **Dunkelmeister Gandling** (Scholomance): war „Untoter" – ist ein **lebender menschlicher Nekromant** des Kults der Verdammten → „Mensch". Eigene Skizze (OWNTEX) bleibt, nur Lore „untoter Lehrmeister“→„Lehrmeister“.
- **Archaedas & Ironaya** (Uldaman): waren „Konstrukt" – titanische Steinwächter sind in-game vom Typ **Riese**.
- **Magmus** (Schwarzfelstiefen): war „Konstrukt" – ein **Molten Giant**, Typ **Riese**.

**Konsistenz:**
- **Fraktions-Labels typ-führend vereinheitlicht:** Gnoll-/Quilboar-/Murloc-/Syndikat-Stämme führen jetzt mit „Humanoid (…)", Gordok-Oger mit „Riese (…)" – konsistent zu den Troll-Stämmen, die das schon taten. (Reines Anzeige-Label; Erkennung/LEX unberührt.)
- **Spinne, Skorpid, Rieseninsekt** trugen nur „Gliederfüßer" → jetzt „Wildtier (Gliederfüßer)", da in-game **Wildtiere (Beast)** (wie der Krebs-Eintrag). Schreibweise „Gliederfuesser"→„Gliederfüßer" vereinheitlicht.

**Geprüft & korrekt belassen:** Oger=Riese, Satyr=Dämon, Naga/Zentaur/Furbolg/Murloc/Kobold/Quilboar=Humanoid, Basilisk/Krokilisk/Hydra/Corehound=Beast, Theradras=Elementar; Silithid (Insektoid-Flavor) & Ooze (Classic hat keinen eigenen Ooze-Typ) bewusst belassen.
- Alle **115 Einträge** auditiert; LuaJIT-Parse aller geänderten Module bestätigt.

## 0.47.0 – 2026-06-14 – Lore-Audit (10+ Quellen) + Quilboar-Erkennungs-Bugfix + Platzhalter

**Detektion (wichtig):**
- **Quilboar-Bug behoben:** Die Quilboar-Familie kannte das offizielle deutsche Mobwort **„Stacheleber"** nicht, und die Razormane-Sippe war als „Klingenhauer" falsch hinterlegt (offiziell **„Klingenmähnen"**). Folge: auf deutschem Client landeten generische Quilboar + die ganze Klingenmähnen-Sippe unter **„Mensch"** (Humanoid-Fallback) – derselbe Bug wie früher bei Makrura/Splitterfäuste. Jetzt erfasst: „Stacheleber", „Klingenmähne(n)", „Borstennacken". Gegen die offizielle deDE-Lokalisierung (MaNGOS-DB) verifiziert; selbst „Klingenmähneneber" löst korrekt zu Quilboar auf (schlägt die Eber-Familie).

**Lore-Korrekturen (gegen WoW-Wikis + offizielle deutsche DB geprüft):**
- VanCleef: Stadt über den Todesminen ist **Mondbrunn** (war „Mooshang").
- Mutanus: der Druide heißt **Naralex** (Nachtelf), nicht „Nalpak"; Mutanus ist eine **Manifestation von Naralex' Albtraum** (hat ihn nicht „verschlungen").
- Imperator Thaurissan: Ragnaros wurde von seinem **Vorfahren** (Hexenthane Thaurissan) im Krieg der Drei Hämmer beschworen, nicht von Dagran; **König Magni** (war „Magnis").
- Lord Kazzak: Classic-korrekt – in der **Schändung** der Verwüsteten Lande; bewacht das Dunkle Portal NICHT (öffnet es erst später). Name „Lord Kazzak" (war „Verdammnislord" = BC-Version).
- Grimlok (Uldaman): ein **Troll, der die Troggs befehligt** (kein „Steintroll"), mit dressiertem Basilisk.
- Gesharahan: lebt in der **Frischwasseroase** (war „See der Höhlen des Wehklagens" – das ist Trigore).
- Aku'mai: am **Zoramstrand/Eschental** (war „Dunkelküste"); dreiköpfige Hydra bestätigt ✓.
- Charlga **Klingenflanke** (deDE), war „Klingenfaust".
- deDE-Klannamen korrigiert: Smolderthorn = **Gluthauer** (Voone), Spirestone = **Felsspitzoger** (Omokk).
- Magmus: Torwächter zum **Thronsaal Thaurissans** (war „zu Ragnaros' Reich").
- Wetlands einheitlich **Sumpfland** (war teils „Feuchtgebiet").
- Gegengeprüft & korrekt belassen: King Bangalash (weißer Tiger ✓), Aku'mai (Hydra ✓).

**Skizzen/Platzhalter:**
- Audit: alle **115 Bestiarium-Einträge** lösen auf eine vorhandene Skizze auf – kein blanker Eintrag.
- „UNBEKANNT"-Fallback (`unknown.tga`) nutzt jetzt eine echte **Platzhalter-Sepia-Skizze** aus dem Ordner „Platzhalter Skizza" statt der generischen Tafel.

**Code:** keine doppelten Keys; alle Module sauber (LuaJIT-Parse via Read-Tool gegengeprüft – die bash-„Fehler" sind bekannte torn-write-Artefakte des Mounts, keine echten Syntaxfehler).

## 0.46.1 – 2026-06-14 – DB-Prüfung: Fehlklassifikationen durch Affix-Kollisionen behoben
- Alle **336 Erkennungs-Keywords gegen 23.439 deutsche DB-Namen** getestet. Befund: ein paar kurze Keywords matchten als Wortendung/-anfang fremde Begriffe.
- **Behoben** (entfernt – reine Falschtreffer, DB-verifiziert kein echter Verlust): „Tiger" (fing „-tiger"-Adjektive wie *wütiger/rostiger*; KEINE echte Kreatur endet auf -tiger), „Affe" (→ Gir**affe**), „Imp" (→ **Imp**erator; deDE-Imps heißen „Wichtel"), „Rabe" (→ **Rabe**nklaue), „Maus" (→ Fleder**maus**), „Ente" (→ Elem**ente**). Spezifische Keywords (Gorilla, Panther, Löwe, Wichtel, Aaskrähe …) bleiben – Abdeckung unverändert.
- Restliche Überlappungen (z. B. „Welpe", „Kröte"→Schildkröte) werden durch die Erkennungs-Priorität überstimmt (Fraktion/Boss/spezifische Familie zuerst).

## 0.46.0 – 2026-06-14 – Forscher-Modus: Fähigkeiten aus dem Kampflog + nur gesehene Orte
- **Fähigkeiten:** Das Buch liest den Kampflog mit – wirkt eine bereits verzeichnete Kreatur im Kampf eine Fähigkeit (Zauber/Aura/Treffer), wird sie ihr zugeschrieben (dedupliziert, max. 16 pro Wesen).
- **Nur selbst gesehene Orte:** Jeder benannte Eintrag sammelt ausschließlich die Zonen, in denen DU das Wesen angetroffen hast (akkumuliert) – keine pauschalen Spawn-Listen mehr.
- **Anzeige:** Der NPC-Eintrag führt mit „Eigene Beobachtungen" (Gesehen in / Fähigkeiten), darunter „— Zur Familie —" als Kontext. Das Buch baut sich aus deinem eigenen Erleben auf, wie das Feldtagebuch eines Forschers.
- **Platzhalter-Skizzen:** Ordner „Platzhalter Skizza" als Fallback-Konvention etabliert; eingesetzte Platzhalter werden in der Memory-Merkliste geführt (aktuell keine nötig – alles bebildert).
- Validiert via LuaJIT (Anzeige parst sauber; Erfassungs-Logik – Zonen-Akkumulation, Fähigkeiten-Dedupe, Kampflog-Auswertung – im Test korrekt).

## 0.45.0 – 2026-06-14 – Bugfix Splitterfäuste (Oger) + Bio-Welle 3 (Zonen-Rares)
- **Fix:** Oger-Klans galten im Spiel als *Humanoide* und landeten auf der Mensch-Tafel. „Splitterfäuste" (jetzt korrekt mit Umlaut!) + weitere Klans (Felsfäuste, Dünenfäuste, Quetschgrat, Steinkeule, Mosh'Ogg …) sind jetzt Oger-Keywords → korrekt bei den Ogern. Bereits falsch verzeichnete Einträge heilen sich beim nächsten Erlegen.
- **Bio-Welle 3** (`Systems/LA_Bestiary_Named3.lua`): **König Bangalash** (Schlingendorntal), **Humar der Rudellord** (Brachland), **Lupos** (Düsterwald), **Gesharahan** (Brachland-See), **Hochlord Omokk** (LBRS) – je eigene 3-Stufen-Lore. LuaJIT-geprüft.

## 0.44.0 – 2026-06-14 – Eigene Bios: Welle 2 (restliche Dungeon-Endbosse)
- **9 weitere benannte Endbosse** mit eigener 3-Stufen-Lore – neue Datei `Systems/LA_Bestiary_Named2.lua`:
  - **Kriegsmeister Voone** (LBRS), **General Zornesschmied**, **Lord Incendius**, **Magmus** (Schwarzfelstiefen), **Kirtonos der Herold** (Scholomance), **Ironaya** + **Grimlok** (Uldaman), **Aku'mai** (Tiefschwarzgrotte), **Pyrowächter Emberseer** (UBRS).
- DB-verifizierte/Eigennamen-Keywords; LuaJIT-geprüft (LEX vollständig, Token-Priorität sauber, generische Familien unberührt).

## 0.43.0 – 2026-06-14 – Eigene Bios: Welle 1 (Rares + Weltbosse + Endbosse)
- **11 berühmte benannte Einzelwesen** mit recherchierter, EIGENER 3-Stufen-Lore (eine Stelle, eine Geschichte) statt Familienbrei – neue Datei `Systems/LA_Bestiary_Named.lua`:
  - Rares: **Mor'Ladim, Eliza** (Düsterwald).
  - Weltbosse: **Verdammnislord Kazzak** (Verwüstete Lande), **Azuregos** (Azshara), die vier Albtraum-Drachen **Ysondre/Lethon/Emeriss/Taerar**.
  - Endbosse: **Erzmagier Arugal** (Burg Schattenfang), **Oberanführer Wyrmthalak** (LBRS), **Archaedas** (Uldaman).
- Teilen sich die Familien-Skizze, matchen aber per Eigennamen VOR der Familie. Deutsche Namen DB-verifiziert; LuaJIT-geprüft (LEX vollständig, Token-Priorität sauber, generische Familien unberührt).

## 0.42.0 – 2026-06-14 – Benannte Mobs zeigen echten Titel (gegen den Familienbrei, Teil 1)
- **Systemisch:** Aus dem Classic-DB-Dump **2.870 echte deutsche Kreatur-Titel** extrahiert (`Data/LA_CreatureInfo.lua`). Ein benannter Mob zeigt im Bestiarium jetzt SEINE echte Rolle (z. B. „Hauptmann der Blutfalken", „Anführer des Schattenhammers") statt der generischen Familien-Klassifikation.
- Apostroph-Namen (Cho'gall, Kor'kron …) sauber verarbeitet; geprüft via LuaJIT (Datei lädt, 2.870 Einträge).
- Titellose Bosse (Mor'Ladim & Co.) bleiben den **bespoke 3-Stufen-Bios** vorbehalten – Teil 2, folgt wellenweise (recherchiert pro Kreatur).

## 0.41.2 – 2026-06-14 – Bugfix: Makrura landeten unter „Mensch"
- **Makrura** (krebs-/hummerartige Küstenwesen, im Spiel als *Humanoide* eingestuft) fielen über den Typ-Fallback auf die Mensch-Tafel. „Makrura" (+ „Hummer") sind jetzt Krebs-Keywords → sie werden korrekt als Gliederfüßer/Krebse erkannt. Bereits falsch verzeichnete Einträge heilen sich beim nächsten Antreffen selbst (Familie war leer → wird neu gesetzt). Geprüft: kein Fehl-Treffer bei Wachen/Defias.

## 0.41.1 – 2026-06-14 – Minimap-Buttons: Leucht-Ring statt Funken
- Die orbitalen Funken sind weg. Stattdessen hat jeder Minimap-Button einen **sanft pulsierenden, farbigen Leucht-Ring** hinterm Icon – Farbe passend zum Knopf: **Bestiarium = warmes Bernstein, Tagebuch = sanftes Blau**.

## 0.41.0 – 2026-06-14 – HUD-Look (Minimap-Stil) + Effekt-Reihe mit Zustands-Ringen
- **HUD-Hintergrund/Rahmen entfernt** – die Symbole stehen frei.
- **Bedürfnis-Symbole im Minimap-Knopf-Look** (runder Knopf + Metallrand) mit klar sichtbarem **farbigem Glimmer-Ring**, der den Zustand zeigt (grün = gut → rot = kritisch) und sanft pulsiert. Ohne HUD-Hintergrund liest sich der Zustands-Ring jetzt deutlich.
- **Effekt-Reihe wertet Zustände aus:** RP-Buffs **und aktive Krankheiten** erscheinen unter dem HUD mit Zustands-Ring – **schädlich = rot, hilfreich = warm/grün**. Krankheiten haben dafür eigene Icons bekommen (Erkältung/Magen/Sonnenstich/Fieber/Infektion).

## 0.40.1 – 2026-06-14 – HUD: Icons immer sichtbar, Glimmer-Ringe, Zahlen auf Hover
- **Korrektur:** Das HUD ist nicht mehr komplett unsichtbar. Die **Icons bleiben immer sichtbar**; jedes trägt einen **farbigen, sanft glimmernden Ring**, der den Zustand auf einen Blick zeigt (grün = gut → rot = kritisch, eigene Glimmer-Phase pro Icon).
- **Nur Zahlen + Detail-Tooltip erscheinen beim Hovern** (`SetHUDValuesShown`); die Ringe sind dafür etwas kräftiger, da die Zahlen standardmäßig aus sind.

## 0.40.0 – 2026-06-14 – Minimap & HUD umgebaut
- **Neuer Tagebuch-Minimap-Button** (Abenteuerbuch) mit Feder-/Tintenfass-Icon (`INV_Inscription_Tradeskill01`): Linksklick öffnet das Tagebuch, frei über den ganzen Bildschirm verschiebbar, mit den langsamen Farbfunken (Bernstein/Eisblau/Violett).
- **Living-Azeroth-Hauptbutton entfernt** – die Werte (Hunger/Durst/Müdigkeit/…) erscheinen jetzt nur noch beim Hovern übers HUD.
- **HUD nur bei Hover sichtbar:** im Ruhezustand unsichtbar, blendet beim Drüberfahren sanft ein und nach dem Verlassen wieder aus.
- **Konfiguration per Rechtsklick aufs HUD** (ersetzt den Rechtsklick des entfernten LA-Buttons).
- Bestiarium-Button bleibt; alle Minimap-Knöpfe tragen dieselbe ruhige, farbige Funken-Animation.

## 0.39.0 – 2026-06-14 – Tagebuch: sauberere Texte, kein Abschneiden, Chat-Notiz
- **Kein Mitten-im-Wort-Abschneiden mehr:** Die Seitenfüllung rechnet die Leerzeile zwischen Einträgen real (~22 px statt 12) und hält einen Sicherheitsrand → WoW kappt den letzten Eintrag nicht mehr mit „…" (Ursache des „Meine S…"-Effekts).
- **Putz-Pass auf JEDEN Eintrag** (mechanische Schlusskorrektur, keine KI nötig): entfernt nie aufgelöste `{Platzhalter}`, Leerzeichen vor Satzzeichen und Doppel-Leerzeichen, setzt den Satzanfang groß und sorgt für einen sauberen Schlusspunkt – behebt die häufigsten „ergibt-keinen-Sinn"-Patzer.
- **Chat-Meldung bei neuem Eintrag:** „Living Azeroth – Neuer Eintrag im Abenteuerbuch." (20 s Spam-Schutz; abschaltbar über `cfg.diaryAnnounce = false`).
- Hinweis: Eine echte semantische Grammatik-KI ist im Addon nicht möglich (kein Internet zur Laufzeit). Für die inhaltliche Kohärenz einzelner Fragmente lässt sich der Fragment-Pool gezielt überarbeiten.

## 0.38.1 – 2026-06-14 – Minimap: ruhigere, farbige Funken + neue Icons
- **Funken farblich gemischt** statt nur Gold: Bernstein, Eisblau, Violett – ein Funke je Farbe.
- **Deutlich langsamer** (Orbit-, Wobble- und Twinkle-Tempo runtergesetzt) → entspannter, ruhiger Schwebe-Look.
- **Neue, thematische Icons:** Living Azeroth → Weltkarte (`INV_Misc_Map02`), Bestiarium → Bestien-Symbol (`Ability_Hunter_BeastTaming`) – schöner und klar voneinander (und von QuestTomes Buch) unterscheidbar.

## 0.38.0 – 2026-06-14 – Minimap-Buttons: frei beweglich + Funken-Animation
- **Beide Minimap-Buttons (Living Azeroth + Bestiarium) sind jetzt frei über den ganzen Bildschirm ziehbar** (StartMoving an UIParent, SetClampedToScreen) statt am Minimap-Rand eingerastet. Die Position wird gespeichert (`minimapPoint` / `bestiaryPoint`); Fallback bleibt der Minimap-Rand.
- **Schwebe-Funken-Animation auf BEIDEN Buttons** – 3 golden funkelnde Lichter mit Orbit, Radius-Wobble und Twinkle, identisch zum Stil von QuestTome. Gemeinsame Helfer `attachSparks`, `styleButton`, `makeDraggable` (kein Code-Dopplung).
- Linksklick wie gehabt (LA: Menü / Rechtsklick: Konfig; Bestiarium: Buch öffnen), Ziehen verschiebt frei.
- Validiert via LuaJIT: parst sauber, beide Buttons bauen im Stubtest fehlerfrei.

## 0.37.1 – 2026-06-14 – Hogger + zwei Trollstämme mit eigener Tafel
- **Neuer Boss-Eintrag: Hogger** (Anführer der Flusspfoten-Gnolle, Wald von Elwynn) – eigene Lore + eigene Tafel.
- **Gurubashi** (Loa-Verehrung) und **Amani** (Troll-Zeremonie) bekamen eigene Tafeln aus Pack-Ritualbildern statt der geteilten Troll-Tafel.
- Damit haben **18 Boss-/Fraktions-Einträge** eine eigene Tafel; übrige Sub-Stämme ohne passendes Pack-Bild teilen weiter ihre Familien-Tafel (jederzeit per bespoke-Skizze ergänzbar).

## 0.37.0 – 2026-06-14 – Eigene Skizzen pro Boss/Fraktion (aus WoW-Pack-Art)
- **15 Einträge bekamen eine EIGENE Tafel** statt der geteilten Familien-Skizze – lokal aus den gemalten 2D-Warcraft-Bildern des WoW-Packs (CK2-Mod) zu einheitlichen Sepia-512²-Tafeln verarbeitet:
  - Bosse (12): van Cleef (Defias-Bandit), Herod (Krieger), Mograine (Paladin), Weißsträhne (Priesterin), Doan (Magier), Baron Totenschwur (Todesritter), Gandling (Nekromant), Drakkisath (schwarzer Drache), Thermaplugg (Tüftler-Gnom), Theradras (Erdelementar), Amnennar (Lich), Mutanus (Murloc-Ungeheuer).
  - Fraktionen (3): Hakkari (Hakkar), Gordok (Ogermagier), Blaukiemen (Murloc-Seher).
- Verfahren rein lokal & autonom (keine externen Dienste/Credits): Pack-Bild → Cover-Crop → Sepia → Rahmen → 512²-TGA → eigener tex-Key via Override-Loop. Per-key gegen die generische Familie verifiziert (Charlga/Eranikus etc. bleiben korrekt auf der Familien-Tafel).
- Einträge ohne passendes Pack-Bild behalten ihre Familien-Tafel; bespoke-Art kann später ergänzt werden.
- Hinweis: Pack-Art ist Fan-Mod-Material – für den privaten Gebrauch ok, jederzeit durch eigene Skizzen ersetzbar.

## 0.36.0 – 2026-06-14 – Fraktionen Welle C + Rest-Bosse
- **Fraktionen Welle C (3, DB-verifiziert):** Syndikat (Mensch, Alterac), Gordok (Oger, Düsterbruch), Blaukiemen (Murloc, Sümpfe) – eigene Tafel + 3-Stufen-Lore, je über die Familien-Skizze (human/ogre/fishman) bebildert.
- **6 weitere Dungeon-Bosse als Einzeleinträge:** Mekgineur Thermaplugg (Gnomeregan), Prinzessin Theradras (Maraudon), Amnennar der Kältebringer (Razorfen Downs), Mutanus der Verschlinger (Höhlen des Wehklagens), Imperator Thaurissan (Schwarzfelstiefen), Eranikus (Versunkener Tempel) – eigene Lore + Familien-Skizze.
- Stand jetzt: **17 Fraktionen + 16 ikonische Bosse** als eigene Einträge; jeder Eintrag ist über seine Familien-Tafel bebildert (per-NPC-Anzeige listet darüber hinaus jeden erlegten Mob/Boss/Rare automatisch).
- Token-Priorität validiert (alle neuen Keys matchen ihren Eintrag, keine Kollision mit generischen Familien); deutsche Namen aus dem Classic-DB-Dump (Syndikat, Gordok, Blaukiemen).

## 0.35.3 – 2026-06-14 – Alle Bestiarium-Skizzen vollständig (0 Lücken)
- **Letzte 4 Lücken gefüllt:** Windschlange, Schimäre, Silithid, Niederes Getier (Hase) – über Higgsfield (`soul_2`) im Sepia-Tinten-Bestiarium-Stil generiert, zugeschnitten (beim Hasen das reingerenderte Kauderwelsch-Textband entfernt), sepia-getönt, gerahmt und als 512²-TGA verdrahtet.
- Zusammen mit Teufelssaurier (CK2-Mod) und Riese (`riese.jpg`) sind damit **alle ~55 Familien-Tafeln bebildert – keine „unknown"-Platzhalter mehr** (56 TGAs im Bestiarium-Ordner).
- Pipeline dokumentiert: Higgsfield generiert → Bild in den Skizzen-Ordner → Zuschnitt/Sepia/512²-TGA → tex-Verdrahtung.

## 0.35.2 – 2026-06-14 – Skizze Riese + Bild-Pipeline (Higgsfield)
- **Skizze Riese verdrahtet:** aus `riese.jpg` (Skizzen-Ordner) eine keulenschwingende Riesen-Tafel zugeschnitten, sepia-getönt und als 512²-TGA eingebaut. Offene Lücken damit **6 → 4** (es fehlen noch: Windschlange, Schimäre, Silithid, Niederes Getier).
- **Skizzen-Pipeline gefunden:** Higgsfield-Bildgenerator (Modell `soul_2`, ~0,12 Credits/Bild) erzeugt Sepia-Tinten-Bestiarium-Skizzen im passenden Stil. Die 4 Rest-Lücken sind bereits generiert; Einbau erfolgt nach Ablage im Skizzen-Ordner (manueller Download-Schritt, da Binär-Bytes nicht direkt in die Sandbox holbar sind).
- Verfahren wie bei `devilsaur`/`giant`: Skizzen-Bild → Zuschnitt → Sepia → 512²-TGA → tex-Verdrahtung.

## 0.35.1 – 2026-06-14 – Fraktionen Welle B + erste Skizze aus dem WoW-Pack
- **Gnoll-Rudel einzeln (4):** Flusspfoten (Riverpaw), Rotkammgnolle (Redridge), Moosfelle (Mosshide), Schattenfelle (Shadowhide) – eigene Tafel + 3-Stufen-Lore, gemeinsame Gnoll-Skizze. Deutsche Namen DB-verifiziert; Keyword bewusst „Rotkammgnoll" (nicht „Rotkamm"), damit Zonen-NPCs des Rotkammgebirges NICHT fälschlich als Gnoll getaggt werden.
- **Quilboar-Stämme einzeln (2):** Klingenhauer (Razormane), Borstennacken (Bristleback) – eigene Tafel + Lore, gemeinsame Quilboar-Skizze.
- **Skizze Teufelssaurier:** aus dem WoW-Pack (Guardians-of-Azeroth-Mod, `devilsaur.tga`) zu einer Sepia-512²-Pergamenttafel verarbeitet und verdrahtet – eine der 6 offenen Lücken gefüllt (jetzt 5). Stopgap, jederzeit durch eine Canva-Skizze ersetzbar.
- **WoW-Pack-Befund:** Die 4,7-GB-UI-Texturen + Icons taugen NICHT als Bestiarium-Tafeln (Stil + Urheberrecht); nur die gemalten 2D-Eventbilder des CK2-Mods passen teilweise – und davon deckt sauber nur der Teufelssaurier eine echte Lücke ab.
- Validiert via LuaJIT: Token-Priorität aller 14 Fraktionen fehlerfrei, keine Zonen-False-Positives.

## 0.35.0 – 2026-06-14 – Fraktionen & Dungeon-Bosse als eigene Einträge
- **Trollstämme einzeln (8):** Gurubashi, Hakkari-Kult, Blutskalp, Schädelspalter, Sandwüter, Frostmähne, **Amani**, **Moosschinder** – jeder Stamm eine eigene Tafel mit eigener 3-Stufen-Lore, alle teilen sich die Troll-Skizze. Deutsche Stammesnamen gegen den Classic-Server-DB-Dump verifiziert (Sandfury=Sandwüter, Mossflayer=Moosschinder, Bloodscalp=Blutskalp, Skullsplitter=Schädelspalter …). Neue Datei `Systems/LA_Bestiary_Factions.lua`.
- **10 ikonische Dungeon-Bosse als Einzeleinträge** mit eigener Lore + Familien-Skizze: Edwin van Cleef (Todesminen); Herod, Kommandant Mograine, Hochinquisitorin Weißsträhne, Arkanist Doan (Scharlachrotes Kloster); Baron Totenschwur (Stratholme); Dunkelmeister Gandling (Scholomance); Charlga Klingenfaust (Razorfen Kraul); Gahz'rilla (Zul'Farrak); General Drakkisath (Obere Schwarzfelsspitze). Neue Datei `Systems/LA_Bestiary_Bosses.lua`.
- **Detektions-Priorität:** Fraktions- und Boss-Einträge werden vorne in `ns.BESTIARY` eingefügt → der Stammes-/Bossname matcht VOR der generischen Familie (z. B. „Baron Totenschwur" → Boss-Tafel, „Waldtroll" → generische Trolltafel). Eigennamen wurden so gewählt, dass sie auf dem deutschen Client greifen (erhaltene Eigennamen + übersetzte wie Totenschwur/Weißsträhne).
- Hinweis: Dank per-NPC-Anzeige erscheint ohnehin **jeder** erlegte Boss/Rare als eigener Eintrag unter seiner Familie; diese Tafeln heben die Headliner zusätzlich auf bespoke Lore.
- Validiert via LuaJIT: Syntax sauber, Token-Priorität bestätigt (alle 10 Bosse + Amani/Moosschinder matchen korrekt, generische Familien bleiben unberührt).

## 0.34.2 – 2026-06-13 – Bugfix: Bestiarium-Absturz endgültig + Datei-Reparatur
- **Wahre Ursache des „Font not set"-Absturzes gefunden & behoben:** Nicht `rpageFS` allein war schuld – die Schriftdatei `Fonts\LA_Book.ttf` (IM FELL English) wird vom WoW-Fontrenderer gar nicht geladen, obwohl sie eine gültige TrueType-Datei ist. Dadurch blieb **jeder** template-lose FontString des Bestiariums ohne Schrift und warf beim ersten `SetText` den Fehler – der Crash trat nach 0.34.1 weiterhin auf (Live-Fehler-DB: zuletzt 2026-06-13 20:43). Die Diary-Seiten waren nur deshalb immun, weil sie über `CreateFontString(..., "GameFontHighlight")` eine Fallback-Schrift erben.
- **Fix:** Beim Laden wird `LA_Book.ttf` einmalig getestet (`SetFont` + `GetFont`-Probe). Lädt sie nicht, fällt `BOOKFONT` automatisch auf `STANDARD_TEXT_FONT` (FRIZQT) zurück – das Bestiarium ist dann lesbar statt abzustürzen. Lädt die TTF, ändert sich optisch nichts. Selbstheilend: sobald eine ladbare TTF hinterlegt ist, greift wieder die Buchschrift.
- **Empfehlung:** `LA_Book.ttf` als WoW-kompatible TrueType-Variante neu exportieren (mit Windows-Unicode-cmap (3,1), Format „TrueType outlines" `0x00010000`, keine OpenType/CFF-Tabellen) – dann erscheint wieder die Antiqua statt FRIZQT.
- **Datei-Reparatur:** `UI\LA_Bestiarium.lua` endete mit 197 Null-Bytes (Cloud-Sync-/Speicher-Artefakt). Der Code war vollständig und unbeschädigt; nur das Padding wurde entfernt (16.451 → 16.254 Bytes). WoW verkraftet das zwar, Editoren/Git stolpern aber darüber.

## 0.34.1 – 2026-06-13 – Bugfix: Bestiarium „Font not set"
- **Absturz beim Öffnen des Bestiariums behoben:** Ein übrig gebliebener, font-loser Platzhalter-FontString (`rpageFS`, Rest des alten Seitenzahl-Layouts) warf bei `SetText` den Fehler „FontString:SetText(): Font not set". Der tote Platzhalter wurde komplett entfernt (Deklaration, Erzeugung und beide `SetText`-Aufrufe).

## 0.34.0 – 2026-06-13 – Kreaturen-Lexikon vollständig (alle 55 Familien)
- **Restliche 33 Familien voll ausgeschrieben** (Wellen 3+4): Troll, Basilisk, Kodo, Skorpid, Yeti, Schlamm, Raubkatze, Schlange, Schildkröte, Hyäne, Gorilla, Strauchläufer, Fledermaus, Aasvogel, Rieseninsekt, Mensch, Zombie, Drachkin, Dämon, Konstrukt, Krebs, Eule, Windschlange, Schimäre, Teufelssaurier, Donnerechse, Hydra, Hai, Zhevra, Kernhund, Silithid, Riese, Niederes Getier.
- Damit haben **alle ~55 Familien** den vollen 3-Stufen-Lexikon-Eintrag (Erscheinung & Verbreitung → Wesen & Gefahr → Herkunft & Chronik). Die Legacy-Fallback-Darstellung wird praktisch nicht mehr gebraucht.
- Inhalt durchgehend Warcraft-treu und familienbezogen formuliert, „Gefahr" als Spannweite der Familie.

## 0.33.0 – 2026-06-13 – Kreaturen-Lexikon: Welle 2 (+12 Familien)
- **12 weitere Familien voll ausgeschrieben** (3-Stufen-Lexikon wie Welle 1): Oger, Naga, Harpyie, Satyr, Ghul, Schemen, Worgen, Defias, Zentaur, Schweinsork (Quilboar), Furbolg, Elementar. Damit haben **22 der ~55 Familien** den vollen Lexikon-Eintrag; der Rest läuft weiter auf der Legacy-Darstellung (lore/attrs/Chronik).
- Inhalt Warcraft-treu: Herkunft, Rolle, Stärken/Schwächen und Besonderheiten – durchgehend familienbezogen formuliert, „Gefahr" als Spannweite der Familie.
- **UI-Politur:** gesperrte Sektionen zeigen jetzt die korrekte Rest-Kill-Zahl bis zur *jeweiligen* Stufe (Stufe 2 vs. Stufe 3) statt zweimal derselben Zahl.

## 0.32.0 – 2026-06-13 – Bestiarium wird zum Kreaturen-Lexikon
- **Linke Buchseite = Inhaltsverzeichnis** aller Familien (alphabetisch, scrollbar): entdeckte Familien sind anklickbar und öffnen rechts den vollen Eintrag, unentdeckte erscheinen als „???". Fortschrittszähler „entdeckt: X / N". Pergament-/Buch-Look bleibt erhalten.
- **Rechte Seite = echter Lexikon-Eintrag** je Familie: Skizze + lateinischer Name + Klassifikation („Aus der Familie der …") + in DREI Stufen gestaffelter Inhalt.
- **Familienbezogene Formulierung & Gefahr:** Einträge lesen klar als Gattungstafel, nicht als ein konkretes Einzeltier; der „Gefahr"-Wert beschreibt die Spannweite der Familie (z. B. „einzeln gering, im Rudel ernst") statt eines harten Einzelwerts.
- **Kill-gekoppelte Freischaltung (pro Familie summiert):** Stufe 1 ab Entdeckung (Aussehen, Verbreitung, Klassifikation); Stufe 2 ab 5 Erlegungen (Verhalten, Stärken, Schwächen, Gefahr); Stufe 3 ab 20 Erlegungen (Herkunft, Lore/Geschichte). Gesperrte Stufen zeigen „??? (noch N erlegen …)".
- **Wiki-recherchierter Inhalt, Welle 1 (10 Familien):** Wolf, Bär, Eber, Spinne, Murloc, Kobold, Gnoll, Raptor, Krokilisk, Skelett – je mit Herkunft, Rolle, Stärken/Schwächen und Besonderheiten. Additiv in neuer Datei `Systems/LA_Bestiary_Lex.lua` (`ns.BESTIARY_LEX`).
- **Abwärtskompatibel:** Familien ohne ausgeschriebenen Lexikon-Eintrag (die übrigen ~45) fallen automatisch auf die bisherige lore/attrs/Chronik-Darstellung zurück – das Buch bleibt in jeder Welle vollständig nutzbar. Weitere Wellen folgen.

## 0.31.0 – 2026-06-13 – Bestiarium: Vollständigkeit gegen Classic Era
- **13 neue Gattungen/Typen** schließen die letzten kanonischen Lücken gegenüber WoW Classic Era (1.15): Krebs, Eule, Windschlange, Schimäre, Teufelssaurier, Donnerechse, Hydra, Hai, Zhevra, Kernhund, Silithid, Riese und Niederes Getier (Critter). Damit fällt praktisch kein begegnetes Wesen mehr ungewollt auf die „Unbekannt"-Tafel.
- **Additiv als dritte Welle** in `Systems/LA_Bestiary_Extra.lua` (EXTRA3/STUDY3): Erkennung über Namens-Schlüsselwörter (de/en) plus erweitertes `FAMILY_KEY`-Mapping in `LA_Bestiary.lua` (Krebs, Eule/Raubvogel, Windschlange → eigene Tafel statt Schlange, Schimäre, Teufelssaurier, Kernhund, Silithid). Jede Gattung mit Lore + 3-stufigem Chronik-Wissen, exakt im Muster der bestehenden Tafeln.
- **Kreaturtyp-Fallback (neu):** Benannte Elites/Bosse, die weder per Namens-Schlüsselwort noch per Wildtier-Familie matchen (z. B. **Mor Ladim**), bekommen jetzt eine passende Tafel anhand ihres Kreaturtyps – Untoter → Untoten-Tafel, Humanoid → Mensch, dazu Riese, Dämon, Drachkin, Elementar, Mechanisch, Critter. Reihenfolge: Familie › Kreaturtyp › Unbekannt. (Reine Wildtiere ohne erkannte Familie bleiben „Unbekannt" – dafür gibt es keine eindeutige Tier-Skizze.)
- **Prinzip unverändert:** EINE Skizze pro Gattung/Familie – jeder benannte Mob bekommt seine eigene Seite, teilt sich aber Skizze + Lore seiner erkannten Familie. (Tausende Einzel-Mob-Skizzen sind technisch unmöglich – das ist der einzige gangbare Weg.)
- **Skizzen-Status:** Die 13 neuen Tafeln sowie **Kodo** und **Skorpid** (aus 0.30) zeigen vorerst die „Unbekannt"-Tafel. Sobald eine `<key>.tga` (512×512, 24-bit, Origin top-left, kein Alpha) in `Textures\Bestiary\` liegt, in der jeweiligen Zeile `tex` von `…\\unknown` auf `…\\<key>` umstellen – sonst keine Codeänderung nötig.

## 0.30.0 – 2026-06-13 – Bestiarium: 10 neue Gattungen
- **Zehn neue kuratierte Gattungen** mit Lore + 3-stufigem Chronik-Wissen: Krokilisk, Basilisk, Kodo, Skorpid, Zentaur, Schweinsork (Quilboar), Furbolg, Yeti, Elementar, Schlamm (Ooze). Decken Wesen ab, die beim Leveln bisher oft auf die „Unbekannt"-Tafel fielen; passende Namens-Schlüsselwörter de+en inkl. Fraktionsnamen (Kolkar/Galak, Razorfen-Stämme, Wendigo usw.).
- **Additiv über eigene Datei `Systems/LA_Bestiary_Extra.lua`** eingebunden (hängt an `ns.BESTIARY` / `ns.BESTIARY_STUDY` an). Die große `LA_Bestiary.lua` bleibt unangetastet — robust und reversibel.
- **Skizzen (Stand 0.31 nachgetragen):** 8 der 10 Gattungen haben inzwischen ihre eigene Sepia-Skizze (Krokilisk, Basilisk, Zentaur, Schweinsork, Furbolg, Yeti, Elementar, Schlamm). Nur **Kodo** und **Skorpid** zeigen noch die „Unbekannt"-Tafel. Skizze nachrüsten: PNG → `png_to_tga.py` → `<key>.tga`, dann in der jeweiligen Zeile `tex` von `…\\unknown` auf `…\\<key>` umstellen.

## 0.29.0 – 2026-06-13 – Dynamisches Bestiarium (jeder NPC ein eigener Eintrag)
- **Grundlegende Umstellung:** Das Bestiarium fasst Wesen NICHT mehr zu festen Gattungen zusammen. Jeder eigenständig benannte NPC bekommt jetzt eine **eigene Seite** - „Grüner Emerit" und „Giftweberspinne" sind zwei verschiedene Einträge, auch wenn beide Spinnen sind. Das Buch füllt sich live, wie eine Landkarte, die man aufdeckt - keine feste Liste mehr.
- **Skizze & Chronik aus der Gattung:** Jeder Eintrag nutzt die Skizze und das Chronik-Wissen seiner erkannten Gattung (alle Spinnen-NPCs zeigen die Spinnen-Tafel), behält aber seinen echten Namen, seine eigene Fundzone, Stufe und seinen eigenen Erlegungs-Zähler. Die progressive Aufdeckung (3 / 10 / 25 Erlegungen) gilt pro NPC.
- **Erkennung:** Name-Schlüsselwörter (inkl. Fraktionen wie „Flusspfoten" → Gnoll), sonst die Wildtier-Familie vom Spiel (Spinne/Wolf/Bär/Eber/Raptor). Greift nichts, wird das Wesen trotzdem verzeichnet - mit „Unbekannt"-Tafel und dem echten Kreaturentyp (z.B. „Mechanisch" für Erntegolems).
- Spieler/Pets werden nicht mehr fälschlich verzeichnet (nur echte Kreaturen).
- **Wichtig:** Wegen des neuen Datenformats bitte einmal `/la bestiarium reset` ausführen, um Alt-Einträge zu bereinigen.

## 0.28.2 – 2026-06-13 – Bestiarium-Erkennung deutlich robuster
- **Wildtier-Familie als Fallback:** Erkennt ein Wesen nicht über den Namen, fragt das Addon jetzt die vom Spiel gelieferte Wildtier-Familie ab (`UnitCreatureFamily`). Damit werden **alle** Spinnen, Wölfe, Bären, Eber und Raptoren automatisch verzeichnet - egal wie der Mob konkret heißt ("Giftweberspinne", "Grüner Emerit" usw.). Über einen Namens-Cache zählen auch die Erlegungen solcher Wesen korrekt mit.
- **Fraktions-Namen für Humanoide:** Gnolle werden jetzt auch über Rudelnamen erkannt ("Bandit der Flusspfoten" = Riverpaw → Gnoll), nicht nur über das Wort "Gnoll".
- Hinweis: Konstrukte/Golems (z.B. "Ernteschnitter"), Elementare, Drachkin und Dämonen sowie seltenere Wildtier-Familien (Katze, Schlange, Krokilisk …) haben noch keinen eigenen Eintrag - die brauchen je eine eigene illustrierte Tafel.

## 0.28.1 – 2026-06-13 – Bugfix Bestiarium-Erkennung
- **Falsche Zuordnung behoben:** Eine „Giftweberspinne" wurde als „Eber" verzeichnet, weil das Muster „Eber" mitten im Wort (»w-eber«) traf. Die Namens-Erkennung zerlegt den Mob-Namen jetzt in Wörter und matcht nur am Wort-Anfang oder -Ende (deutsche Komposita wie „Schwarzbär", „Gebirgseber" funktionieren weiter, Fehltreffer im Wortinneren nicht mehr).
- **Neu:** `/la bestiarium reset` löscht alle verzeichneten Wesen (um solche Fehl-Einträge sauber loszuwerden).

## 0.28.0 – 2026-06-13 – "Bestiarium: Forschung & Buch-Knopf"
- **Progressive Aufdeckung (wie ein Forschungs-Tagebuch):** Ein verzeichnetes Wesen gibt sein Wissen nicht auf einmal preis. Bei Erstsichtung gibt es nur eine kurze Feldnotiz; mit jeder weiteren **Erlegung** (Schwellen bei 3 / 10 / 25) schaltet sich ein tieferer, **lore-getreuer Chronik-Eintrag** zur echten Warcraft-Geschichte frei. Eigenschaften erscheinen ebenfalls schrittweise (Rest als „???"), mit Hinweis, wie viele Erlegungen bis zur nächsten Erkenntnis fehlen.
- **Eigener Bestiarium-Minimap-Knopf:** Buch-Icon, **frei um die Minimap ziehbar** (eigene Position, getrennt vom Haupt-Knopf). Klick öffnet das Bestiarium, Tooltip zeigt den Sammel-Fortschritt (verzeichnet X / N).
- Erlegungen verzeichnen das Wesen jetzt auch ohne vorheriges Anvisieren (z.B. bei AoE).
- Rechte Buchseite ist nun scrollbar (Mausrad), damit das wachsende Wissen Platz hat.
- **Buch-Layout korrigiert:** Titel „Bestiarium" sitzt jetzt oben mittig auf der linken Seite (nicht mehr über der Buchfalz). Seitenzahlen wie in einem echten Buch - je eine Zahl mittig unten auf jeder Seite (links ungerade, rechts gerade) statt einer Zahl in der Falz.

## 0.27.0 – 2026-06-13 – "Bestiarium"
- **Neues System: Bestiarium.** Ein kuratiertes Kreaturen-Buch im Stil des Tagebuchs (gleiche Pergament-Textur + Schrift). Einträge schalten **nur durch echte Begegnung** frei (Anvisieren / Erlegen) – nie zufällig. Linke Seite: handgezeichnete Tinte-Skizze als eingeklebte Tafel. Rechte Seite: Feldnotiz + Fundumstände (Tag, Zone, Anzahl Erlegungen).
- **18 Kreaturen:** Murloc, Kobold, Gnoll, Wolf, Bär, Eber, Riesenspinne, Defias-Schurke, Skelett, Ghul, Schemen, Worgen, Oger, Raptor, Waldtroll, Naga, Harpyie, Satyr. Jeweils mit lateinischem Pseudo-Namen, Lore und Feldnotiz-Block (Typ, Gefahr, Lebensraum, Verhalten, Achtung).
- **Eigenschaften-Block & Layout:** Rechte Buchseite zeigt Feldnotiz + Eigenschaften, Fundumstände als Fußnote. Größere Skizzen-Tafel mit doppeltem Tinte-Rahmen + Ornamenten.
- **Art-Pipeline:** Skizzen als TGA in `Textures\Bestiary\` (512×512, 24-bit, top-left – WoW lädt kein PNG), einheitlicher Sepia-Tinte-Stil ohne eingebackenen Text. Neue Skizzen via Canva generiert + nach TGA konvertiert.
- **Bedienung:** `/la bestiarium` öffnet das Buch. `/la bestiarium reveal` schaltet zur Vorschau alle Einträge frei (Debug).
- Neue Dateien: `Systems\LA_Bestiary.lua`, `UI\LA_Bestiarium.lua`. Match-Namen locale-robust (deutsche + englische Mob-Namen).

## 0.26.0 – "Der wandernde Geist"
- **Zweite Eventklasse kompositorisch.** Die introspektiven Tagebuchtexte – Träume, Ortserinnerungen, flüchtige Gedanken und innere Konflikte – liefen bisher über den klassischen Pfad mit nur **3 festen Zeilen je Ereignis**. Bei einem Pool von 3–9 Zeilen sind ab dem 10. Eintrag Wiederholungen mathematisch unvermeidbar. Jetzt nutzen sie dieselbe kompositorische Engine wie Reise/Lagerfeuer:
  - **Anfang + Kern + Abschluss** aus tiefen Pools (je ~10 open / 5–8 core / ~10 close) → **800–1320 einzigartige Varianten je Ereignis** statt 3–9.
  - **Tonrein durch `noColor`:** Introspektive Events bekommen *keinen* zustandsbasierten Wetter-Einschub – ein heiterer „Die Sonne brennt"-Zusatz in einem Trauer-Traum wäre ein Stilbruch. Der color-Layer bleibt den weltlichen Ereignissen vorbehalten.
  - **Platzhalter-Garantie durch `needs`:** Erinnerungen nennen *immer* den Ort, Personen-Träume und Wiedersehen *immer* den Namen – verifiziert über 500 Kombinationen ohne einen einzigen Ausfall. Der erzwungene Anfang variiert trotzdem (4–10 platzhaltertragende open-Bausteine je Pool).
- **Wiederholung gemessen, nicht behauptet:** Über 50 Durchläufe à 20 Einträge je Ereignis sank die Dubletten-Rate von vorher **11–14/20** auf **Ø 1–1,6/20** (Worst-Case-Ausreißer 5). ~90–95 % aller Einträge sind einzigartig, selbst bei 20× demselben Ereignistyp.
- **Sinn systematisch validiert:** Ein eigener Prüfer kontrolliert jede Zeile (Satzende, keine Doppel-Leerzeichen, korrekte Platzhalter) und jede zufällige Anfang-Kern-Abschluss-Kombination auf Lesbarkeit. Ein gefundener Grammatikbruch (Plural/Singular bei vermissten Gefährten) wurde behoben.
- DE/EN exakt gleichwertig erweitert. Neue Regressionstests (Sektion 31): Varianz-Schwellen je Gehirn-Event, noColor-Pflicht, Namens-/Orts-Garantie über 100 Träume, echte Engine-Varianz über 40 Würfe. **248 Tests grün in beiden Locales.**

## 0.25.0 – "Tiefere Stimme"

## 0.25.0 – "Tiefere Stimme"
- **Satz-Engine rund vervierfacht.** Der bedeutungstragende Kernsatz jedes Ereignisses war bisher der Engpass (nur 3–4 Varianten pro Ton) – dadurch wiederholte sich das Tagebuch sichtbar nach ~20 Einträgen. Jetzt:
  - **Kernsätze** (core/neutral) je Haupt-Ereignis von 3–4 auf **10** (Reise, Lagerfeuer) bzw. **6–7** (alle übrigen) erhöht, plus erweiterte bright/dark/poetic/blunt-Töne.
  - **Anfänge** (open) und **Abschlüsse** (close) je Ereignis auf **6–10** aufgestockt.
  - **Atmosphärische Einschübe** (_color: night/cold/heat/hungry/weary/group/solo/generic) verdoppelt auf **60 Zeilen**.
  - Ergebnis: die meisten Ereignisse erreichen jetzt **2.000–9.000 einzigartige Kombinationen** statt ~230–475. Zusammen mit Phrasen-Gedächtnis (40) und LRU-Auswahl bleibt das Buch weit über die alte Echo-Grenze hinaus frisch.
- DE/EN exakt gleichwertig erweitert; neuer Regressionstest prüft Pool-Tiefe und misst echte Dubletten über 25 Einträge.


## 0.24.0 – "Der tiefere Geist"
Drei neue Schichten über dem Gedächtnis:
- **Personen-Träume:** Der Kopf träumt jetzt von den Menschen, die ihm am nächsten sind (Bindung ≥ 60), nicht nur von Orten. Lebende Gefährten werden ersehnt ("wir gingen einfach, und der Weg war leicht"), gefallene betrauert ("im Traum waren sie noch hier, und das Erwachen war der grausame Teil"). Bei schlechter Verfassung kippt selbst die Sehnsucht ins Schwere.
- **Gewohnheiten:** Das Gehirn erkennt eigene Routinen (abends im Gasthaus, ordentlich essen) und merkt, wenn ein Tag aus dem Rhythmus fällt – "Sonst beschließe ich den Tag am Feuer unter Menschen. Heute nicht, und ich spürte die Form dieser Lücke." Kommentiert die Abweichung genau einmal, nicht jeden Folgetag.
- **Innere Konflikte:** Zwei Züge, die einander widersprechen – Einsiedler & Anführer, Kämpfer & Andächtiger, Nachtschwärmer & Frühaufsteher, Rastlos & Stammgast, Trinker & zäh – erzeugen ein Grübeln in eigener Stimme ("Ich führe, weil jemand muss, und ich ziehe mich zurück, weil ich muss"). Langer Cooldown, damit aus Tiefe kein Gejammer wird.


## 0.23.0 – "Das Gedächtnis"
Der Charakter denkt jetzt selbst.
- **Episodisches Gedächtnis:** Markante Erlebnisse (Tod, Beinahe-Tod, große Beute, Charakterzüge, Dungeon-Läufe, Meilensteine) werden als Erinnerungsanker gespeichert. Kehrt der Charakter an einen solchen Ort zurück, ruft der Ort die Erinnerung wach – "Ich kenne diesen Ort. Ich bin hier gestorben." (mit Cooldown pro Zone, nie als Tapete).
- **Wiedersehen:** Vertraute Gefährten (Bindung ≥ 30) werden nach über einer Woche Abwesenheit im Tagebuch begrüßt – "Manche Knoten knüpft der Weg zweimal."
- **Träume:** Nach 4+ Stunden Abwesenheit verarbeitet der Kopf das Erlebte beim Einloggen – düster bei Stress, Trauer oder Tiefmoral, hell bei guter Verfassung, absurd ohne Stoff (Philosophie-Streit mit einem Murloc inklusive).
- **Emotions-Schicht:** Starke Momente hinterlassen kurzlebige Gefühle (Furcht, Trauer, Stolz, Dankbarkeit), die die Stimme des Tagebuchs färben, ohne die Moral anzufassen – das Gefühl folgt dem Ereignis.
- **Spontane Gedanken:** Aus Zustands-Kombinationen (hungrig in der Nacht, Kälte in Einsamkeit, Gluthitze, lange Straße, gute Gesellschaft, stille Zufriedenheit) entstehen ungefragte Einträge – selten, das Gehirn denkt, es plappert nicht.
- Discord-Einladung im Update-Fenster verlinkt.


## 0.22.0
- **`/la wesen`** – das Charakterblatt: zeigt Auftreten (nach außen), Veranlagung (Setup-Wahl) und jeden durch das Spiel gewachsenen Zug samt Wirkung. Unentdeckte Pfade bleiben geheim, nur ihre Anzahl wird verraten. (Klärt die drei Ebenen: Auftreten ≠ Veranlagung ≠ Züge.)
- **Echte Buchschrift:** Das Tagebuch ist jetzt in *IM Fell English* gesetzt – einer digitalisierten Antiqua des 17. Jahrhunderts mit echter Groß-/Kleinschreibung (liegt dem Addon bei, SIL Open Font License). Engerer Satz, kein Kapitälchen-Effekt mehr.
- **Migration alter Einträge:** Bestehende Tagebücher werden einmalig auf die Spieluhr-Tage umgerechnet – Tag 1 beginnt beim ersten Eintrag, jeder Mitternachtssprung der Spieluhr zählt hoch. Alte Echtzeit-Tage ("Tag 5" nach zwei Stunden) verschwinden.


## 0.21.0
**Tagebuch**
- **Echte Buchschrift:** Der Fließtext ist jetzt in Morpheus gesetzt (WoWs eigene Buch- und Briefschrift), ohne Interface-Schatten, mit Zeilendurchschuss – liest sich wie Tinte auf Papier statt UI-Text.
- **Spieluhr-Tage:** Der Tagebuch-Tag schlägt um Mitternacht der Spieluhr um. "Tag" und "Uhrzeit" im Eintragskopf passen jetzt immer zusammen (vorher: Echtzeit-Tage gegen Spieluhr-Stunden).
- **Skizzen:** Höhepunkte werden illustriert wie in einem alten Reisetagebuch – neue Gebiete bekommen eine Kartenskizze, Dungeon-Läufe einen Bosskopf, erbeutete Schätze werden selbst "abgezeichnet" (Item-Symbol), Charakterzüge, Festmähler, Meilensteine und der Tod haben eigene Vignetten.
- **Anti-Wiederholung verschärft:** Phrasen-Gedächtnis 25→40; bei erschöpften Pools wird die am LÄNGSTEN zurückliegende Variante gewählt (LRU) statt zufällig wiederholt; Reflexionen feuern seltener (P1 0,8→0,5; P2 0,35→0,25); die Reflexions-Pools (v. a. der Alltagszustand) wurden kräftig erweitert.

**Charakternetz: 15 → 30 verborgene Pfade**
- Neu: **Schwimmer**, **Frühaufsteher** (Morgenstunden heben die Stimmung), **Angler** (jeder Wurf beruhigt), **Koch** (Handwerk am Feuer entspannt), **Feuerhüter** (eigene Feuer wirken stärker), **vom Tod gezeichnet** (der Tod erschüttert weniger), **Feilscher** (Händlerbesuche erfreuen), **Duellant**, **Anführer** (stärkt den Gruppenzusammenhalt), **Weltenbummler** (zweite Stufe des Wanderers – Entdeckungen +2 Moral), **Reiter** (Reisen stresst weniger), **Schatzjäger** (Beute-Highlights heben die Laune), **andächtig** (/beten senkt Stress), **Tänzer** (/tanzen hebt die Moral), **wetterfest** (Extremklima −30 % Stress).
- Quellen: Schwimm-/Sattel-/Anführer-/Morgen-/Extremklima-Minuten, Angel-Würfe und Kochvorgänge (Spruch-IDs), Händlerbesuche, Duelle, Gesten (/beten, /tanzen), überstandene Tode.

## 0.20.0 (Auszug)

**Kompositorische Satz-Engine**
- Tagebuchsätze entstehen jetzt aus Fragmenten: [Einstieg] + Kern + [Färbung] + [Ausklang]. Der Kern trägt das Ereignis (tongefiltert nach Rasse/Stress/Moral), die Färbung den Augenblick (Nacht, Kälte, Hitze, Hunger, Müdigkeit, Gesellschaft, Einsamkeit). Ergebnis: **tausende Satzkombinationen pro Ereignis** statt drei fester Sätze – bei voller Anti-Wiederholung über die Phrasen-Erinnerung. Betroffen: Gebietsentdeckung, Lagerfeuer, Stufenaufstieg, Beinahe-Tod, eigene/fremde Beute, Festmahl, Charakterzug-Momente.
- `ns:NarrVariantCount(kind)` verrät die Kombinationszahl je Ereignis.

**Charakternetz: 6 → 15 verborgene Pfade**
- Neu: **Kämpfer** (150 Gefechte – Kampfketten stressen 20 % weniger), **Nachtschwärmer** (3 h nachts draußen – Nacht stresst gar nicht mehr), **Stammgast** (4 h Gasthaus – ruht dort schneller), **Einsiedler** (10 h allein – Einsamkeit verliert ihren Stachel), **rastlose Seele** (6 h Dauerreise – Reisen hebt sogar die Stimmung), **Tiefengänger** (10 Dungeon-Läufe – Beinahe-Tode schlagen schwächer ein), **großzügiges Herz** (10 × Anerkennung verschenkt – Geben hebt die eigene Moral), **Naschkatze** (20 × Süßes – Zucker tröstet, macht aber schneller abhängig), **zäh wie Leder** (3 Krankheiten überstanden – wird seltener krank).
- Alle Pfade entstehen unbewusst durchs Spielen; jeder Erwerb bekommt seinen Tagebuch-Moment.

**Sonstiges**
- Patch-Notes-Text im Update-Fenster auf 0.20 aktualisiert.

## 0.19.0
**Neue Systeme**
- **Item-Datenbank (offizielle Blizzard-API):** 4039 Verbrauchsgüter aus Classic Era 1.15.8 und TBC 2.5.5 mit verlässlicher Klassifizierung (Speise/Getränk/Trank/Elixier/Fläschchen, Qualität, Stufe) und Eigenschafts-Flags (Alkohol, Koffein, Süß, Deftig, Snack, Festmahl). Die Namens-Heuristik bleibt als Fallback für unbekannte IDs erhalten.
- **Tränke & Elixiere mit Magenwirkung:** Jeder Trank ist ein Schluck Flüssigkeit – kleiner Magen-/Durstbeitrag zusätzlich zu den RP-Effekten (Heilung→Moral, Beruhigung→Stress, Schutz→Wärme, Elixier/Fläschchen→Alchemie-Gewöhnung).
- **Moral-Homöostase:** Die Stimmung kehrt exponentiell zu einer persönlichen *Grundhaltung* zurück, statt stumpf zu verfallen (behebt: "Moral klebt bei −100"). Die Grundhaltung selbst driftet langsam dem gelebten Schnitt hinterher: Wer lange gut lebt, wird resilienter; wer chronisch leidet, verdüstert. Startwert je Persönlichkeit (Gesellig +8, Abenteurer/Gelassen +5, Einzelgänger 0).
- **Dynamische Charakterzüge:** Taten werden gezählt – ab Schwellen wächst eine Eigenschaft zu, mit Tagebuch-Auftritt und Systemwirkung: Wanderer (Dauerreisen −30 % Stress), Beschützer (Moralgewinn in Gruppe), Überlebenskünstler (Beinahe-Tode schlagen schwächer ein), Herzmensch, Genießer (+Moral bei Festmählern), Trinker (Alkohol macht schneller abhängig).
- **Beute-Highlights:** Drops ab blauer Qualität landen mit Original-Itemlink (Seltenheitsfarbe) im Tagebuch – inklusive wer sie bekam und was der Charakter dabei fühlte.

**Tagebuch-Engine v2**
- Einträge tragen jetzt **Tag, Uhrzeit und Ort** ("Tag 5 – 14:32 Uhr, Westfall").
- **Gruppen werden als Einheit erzählt:** Erste gemeinsame Dungeons/Lagerfeuer mit mehreren Leuten ergeben EINEN Eintrag ("mit X, Y und Z") statt einer Zeile pro Person.
- **Dungeon-Läufe als eine Erzählung:** Betreten bis Verlassen wird zu einem zusammenhängenden Fließtext – Gruppengefühl, Gefechtszahl, Beinahe-Tode, Rettungen, Beute, Schlussreflexion.

**Balance**
- Hunger/Durst/Müdigkeit zehren deutlich langsamer und skalieren mit Aktivität (Rast 0,55×, Schlafpose 0,5×, Kampf 1,35×, Marsch 1,2×).
- Stress: Quellen abgeschwächt (Kampf 3→2, Mangel 1,0→0,6, Nacht 0,5→0,3, Einsamkeit 0,6→0,4, Reise 0,5→0,35, Kette 2→1,5), Grundabbau erhöht (1,5→2,0).

## 0.18.1
- Buch-Textur ohne weißen Rand (Ecken-Floodfill + Alpha-Erosion).
- Buch-Layout wie ein echtes Buch: Kolumnentitel auf der linken Seite, Seitenzahlen pro Seite.
- Patch-Notes-Fenster (einmal pro Version) mit kopierbaren Patreon- und Discord-Links.

## 0.18.0
- Stress-Umbau mit Moral-Moderation; Geisteszustände (u. a. "äußerlich ruhig, innerlich leer", "unter Druck, ungebrochen").
- Beziehungssystem (Bond 0–100, Meilensteine, Rettungserkennung, Gruppenzustand) – funktioniert ohne Addon beim Gegenüber.
- Prozedurales Tagebuch (P1/P2/P3, Anti-Repetition, Ton nach Rasse/Klasse/Stress/Moral, Kapitel) mit Buch-UI.
- Magen als Puffer (Wohlgefühl), Speisengrößen (Snack/Teller/Festmahl), Süßes sättigt schlechter.
