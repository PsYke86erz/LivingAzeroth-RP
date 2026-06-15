-- LA_Bestiary_Named4.lua  (NEU in v0.50)
-- Sturmwind-Verlies (Kam Deepfury, Hamhock) + Stitches/Kleiner (Dämmerwald).
local ADDON, ns = ...
if not ns or type(ns.BESTIARY) ~= "table" then return end
local TEX = "Interface\\AddOns\\LivingAzeroth\\Textures\\Bestiary\\"

local NAMED = {
  { key="boss_kamdeepfury", name="Kam Deepfury", latin="Boss · Das Verlies", family="Boss (Dunkeleisenzwerg)", tex=TEX.."boss_kamdeepfury",
    match={ names={ "Deepfury","Tiefenzorn" } } },
  { key="boss_hamhock", name="Hamhock", latin="Boss · Das Verlies", family="Boss (Oger-Magier)", tex=TEX.."boss_hamhock",
    match={ names={ "Hamhock" } } },
  { key="named_stitches", name="Stitches", latin="Rare-Elite · Dämmerwald", family="Abscheulichkeit (Untoter)", tex=TEX.."named_stitches",
    match={ names={ "Stitches","Kleiner" } } },
  { key="boss_bazthredd", name="Bazil Thredd", latin="Endboss · Das Verlies", family="Boss (Mensch · Defias)", tex=TEX.."boss_bazthredd",
    match={ names={ "Thredd","Bazil" } } },
  { key="boss_targorr", name="Targorr der Schreckliche", latin="Boss · Das Verlies", family="Boss (Ork · Blackrock)", tex=TEX.."boss_targorr",
    match={ names={ "Targorr" } } },
  { key="boss_dextren", name="Dextren Ward", latin="Boss · Das Verlies", family="Boss (Mensch · Defias)", tex=TEX.."boss_dextren",
    match={ names={ "Dextren" } } },
}

ns.BESTIARY_LEX = ns.BESTIARY_LEX or {}
local LEX = ns.BESTIARY_LEX
LEX.boss_kamdeepfury = {
  classification="Boss des Sturmwind-Verlieses – Dunkeleisenzwerg (Humanoid).",
  appearance="Breitschultriger Dunkeleisenzwerg mit rußigem Bart, vernarbt von Schmiedefeuer und Kerkerhaft.",
  distribution="Das Verlies unter der Stadt Sturmwind.",
  behavior="Geht mit Schild und schwerer Waffe vor, betäubt und hält stand wie ein Krieger.",
  strengths="Schildhiebe, Betäubung und die Zähigkeit der Dunkeleisensippe.",
  weaknesses="Allein und eingesperrt – ohne Gefolge bezwingbar.",
  danger="Hoch für seine Stufe: ein Mini-Boss des Verlieses.",
  origin="Kam Tiefenzorn organisierte die Sprengung einer Brücke des Thandolspanns und kam dafür ins Verlies.",
  history="Anders als die meisten Insassen gehört er nicht den Defias an – Garmason fordert seinen Kopf.",
}
LEX.boss_hamhock = {
  classification="Boss des Sturmwind-Verlieses – zweiköpfiger Oger-Magier (Humanoid).",
  appearance="Ein massiger Oger mit zwei tuskbewehrten Köpfen, zwischen den Händen knistert Blitzmagie.",
  distribution="Das Verlies unter Sturmwind.",
  behavior="Ruft Blutrausch über Verbündete und schleudert Kettenblitze in die Gruppe.",
  strengths="Kettenblitz, Blutrausch und rohe Ogerkraft.",
  weaknesses="Auf Mitstreiter angewiesen; isoliert schnell zu fällen.",
  danger="Hoch für seine Stufe: ein Mini-Boss des Verlieses.",
  origin="Wie er ins Verlies kam, ist unklar – Gerüchte machen ihn zu einem gefangenen Splitterfaust-Oger aus dem Dämmerwald.",
  history="Einer der Aufrührer, die sich beim Ausbruch im Verlies den Defias anschlossen.",
}
LEX.named_stitches = {
  classification="Wandelnde Abscheulichkeit des Dämmerwalds (Untoter) – aus vielen Leichen zusammengenäht.",
  appearance="Ein riesiges, aufgedunsenes Flickwesen mit offenem Bauch, groben Nähten und baumelnden Gedärmen.",
  distribution="Patrouilliert die Straße durch den Dämmerwald, rund um Dunkelhain.",
  behavior="Stapft unbeirrt seine Route ab und walzt nieder, was ihm in den Weg gerät; sein Gestank lähmt.",
  strengths="Schiere Masse, ein vergifteter Hieb und untote Unermüdlichkeit.",
  weaknesses="Langsam und stur – mit Tempo und Abstand auszuspielen.",
  danger="Hoch: ein wandelnder Schrecken, der manchen Reisenden auf der Straße überrascht.",
  origin="Geschenk des Einbalsamierers: der Leichenfledderer Abercrombie nähte Stitches aus den Toten des Dämmerwalds.",
  history="Im deutschen Azeroth schlicht Kleiner genannt – ein bitterer Scherz für ein so gewaltiges Ungetüm.",
}

LEX.boss_bazthredd = {
  classification="Endboss des Sturmwind-Verlieses – Defias-Anführer (Mensch).",
  appearance="Hagerer, narbiger Schurke in dunklem Leder, zwei Dolche griffbereit.",
  distribution="Das Verlies unter Sturmwind, tief in den Zellen.",
  behavior="Zettelt den Aufstand an, ruft Defias-Schläger und kämpft mit Klingen aus dem Hinterhalt.",
  strengths="Dolche, Hinterhalt und die Treue seiner Defias-Insassen.",
  weaknesses="Ohne seine Schläger schnell gestellt.",
  danger="Hoch: der eigentliche Endboss des Verlieses.",
  origin="Bazil Thredd führt die eingekerkerten Defias und entfachte den Aufstand im Verlies.",
  history="Aufseher Thelwater setzt alles daran, den Anführer des Aufruhrs zur Strecke zu bringen.",
}
LEX.boss_targorr = {
  classification="Boss des Sturmwind-Verlieses – Ork-Henker des Blackrock-Klans (Humanoid).",
  appearance="Bulliger, vernarbter Ork mit zwei schweren Äxten und finsterem Blick.",
  distribution="Das Verlies unter Sturmwind.",
  behavior="Wirbelt mit beiden Äxten, gerät in Raserei und teilt rasend schnell Schläge aus.",
  strengths="Doppelhieb, Raserei und die Brutalität eines Henkers.",
  weaknesses="Blinde Wut – kontrolliert man die Gruppe, fällt er.",
  danger="Hoch für seine Stufe: ein Mini-Boss des Verlieses.",
  origin="Targorr diente den Blackrock-Orks unter Gath'Ilzogg als oberster Henker, berüchtigt für seine Grausamkeit.",
  history="Gefangen und ins Verlies geworfen; Wache Berton aus Seenhain fordert seinen Kopf.",
}
LEX.boss_dextren = {
  classification="Boss des Sturmwind-Verlieses – Defias-Schläger (Mensch).",
  appearance="Massiger, kahler Schläger mit Streitkolben und vernarbten Fäusten.",
  distribution="Das Verlies unter Sturmwind.",
  behavior="Prügelt sich brachial durch jeden, der seinen Mitinsassen zu nahe kommt.",
  strengths="Rohe Kraft und ein wuchtiger Kolbenhieb.",
  weaknesses="Langsam und stumpf – gut auf Distanz zu halten.",
  danger="Hoch für seine Stufe: einer der Verlies-Bosse.",
  origin="Dextren Ward ist einer der gefürchtetsten Defias-Schläger im Verlies.",
  history="Teil von Bazil Thredds Aufstand hinter den Gittern Sturmwinds.",
}

for i=#NAMED,1,-1 do table.insert(ns.BESTIARY,1,NAMED[i]) end
ns._bestIndex = nil
