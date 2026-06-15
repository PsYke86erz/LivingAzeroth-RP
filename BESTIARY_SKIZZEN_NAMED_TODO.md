# Bestiarium-Skizzen – Namens-NPCs ohne eigene Tafel (Stand v0.48)

25 benannte Wesen (Welt-/Endbosse + Zonen-Rares) teilen sich noch die **Familien-Skizze**
statt ein eigenes Porträt zu haben. Liste + Prompts unten. Workflow am Ende.

> Hinweis: Die ~18 Dungeon-Endbosse mit eigener Tafel (VanCleef, Herod, Mograine,
> Weißsträhne, Doan, Rivendare, Gandling, Drakkisath, Thermaplugg, Theradras, Amnennar,
> Mutanus, Thaurissan, Hogger …) haben via OWNTEX bereits eigene `.tga` – die fehlen NICHT.

## Einheitlicher Stil-Block (an JEDEN Prompt anhängen)

> Vintage naturalist field-guide ink illustration, single creature centered, detailed
> pen-and-ink linework with fine cross-hatching, monochrome sepia/black ink on aged blank
> parchment paper, subtle vignette, NO text, NO labels, NO border, NO frame, naturalist
> side-profile or three-quarter pose, 1:1 square.

## Motive (Dateiname = Schlüssel; Motiv-Prompt VOR den Stil-Block setzen)

| Datei | NPC | Motiv-Prompt |
|---|---|---|
| `boss_kazzak.png`    | Lord Kazzak          | a colossal eredar demonlord of the Burning Legion, towering muscular fel demon with great curved horns and hooved legs, wielding a massive axe, menacing |
| `boss_azuregos.png`  | Azuregos             | a colossal ancient blue dragon, vast leathery wings, long sinuous neck, ridged horns, swirling arcane aura |
| `boss_ysondre.png`   | Ysondre              | a great noble green dragon, broad wings, antler-like horns, emerald nature aura |
| `boss_lethon.png`    | Lethon               | a great green dragon, gaunt and shadowed, draining ghostly spirit-wisps around it, antler-like horns |
| `boss_emeriss.png`   | Emeriss              | a great green dragon, decayed and diseased, rotting hide oozing blight and spores, antler-like horns |
| `boss_taerar.png`    | Taerar               | a great green dragon wreathed in shadow, splitting into spectral shades, antler-like horns |
| `boss_wyrmthalak.png`| Oberanführer Wyrmthalak | a hulking drakonid warrior, scaled dragon-kin humanoid with wings and clawed hands, armored, wielding a blade |
| `boss_arugal.png`    | Erzmagier Arugal     | a gaunt wild-eyed human archmage in tattered robes, crackling arcane-shadow magic, worgen at his side |
| `boss_archaedas.png` | Archaedas            | a gigantic titan stone guardian, blocky rune-carved earthen colossus, glowing eyes, raising a massive fist |
| `boss_ironaya.png`   | Ironaya              | a colossal female titan stone guardian, rune-plated earthen body, awakened from ancient stone |
| `boss_magmus.png`    | Magmus               | a hulking molten giant, body of cracked blackened stone with lava glowing in the fissures, lumbering |
| `boss_incendius.png` | Lord Incendius       | a towering fire elemental lord, body of living flame and charred rock, blazing core |
| `boss_emberseer.png` | Pyrowächter Emberseer| a fiery elemental guardian wreathed in flame, bound by glowing arcane chains |
| `boss_kirtonos.png`  | Kirtonos der Herold  | a sinister winged dreadlord herald demon, bat-like wings, horned, gaunt, weaving shadow |
| `boss_omokk.png`     | Hochlord Omokk       | a massive ogre overlord, two-fisted brute in crude armor, broad tusked head, heavy club |
| `boss_voone.png`     | Kriegsmeister Voone  | a hulking jungle troll warmaster in war paint, lean and tall with tusks, hurling throwing axes |
| `boss_angerforge.png`| General Zornesschmied| a broad-shouldered dark iron dwarf general in glowing molten plate armor, heavy hammer, sooty beard |
| `boss_grimlok.png`   | Grimlok              | a wiry troll seer with bone fetishes and a staff, commanding a tamed six-legged basilisk |
| `boss_akumai.png`    | Aku'mai              | a gargantuan three-headed void hydra rising from dark water, long serpentine necks, finned crests |
| `named_gesharahan.png`| Gesharahan          | a large three-headed hydra rising from an oasis pool, serpentine necks, finned crest |
| `named_bangalash.png`| König Bangalash      | a massive white tiger with black stripes, powerful jungle apex predator, prowling |
| `named_humar.png`    | Humar der Rudellord  | a proud black-maned lion of the savanna, dark coat, muscular, roaring |
| `named_lupos.png`    | Lupos                | a large scarred black worg with glowing eyes, shaggy wolf-beast, snarling |
| `named_morladim.png` | Mor'Ladim            | a tall skeletal paladin knight in rusted plate armor, wielding a heavy sword, hollow glowing eyes |
| `named_eliza.png`    | Eliza                | a pale undead bride in a tattered wedding gown, gaunt and sorrowful, grasping undead hands around her |

## Workflow (so wird's eingebaut)

1. Bilder erzeugen (Motiv-Prompt + Stil-Block), als **PNG** exportieren, Dateiname = Schlüssel
   (`boss_kazzak.png`, `named_bangalash.png` …). Quadratisch, am besten schon ~512×512.
2. PNGs hier in den Chat hochladen (oder in den Upload-Ordner legen).
3. Ich erledige den Rest automatisch:
   - `python3 png_to_tga.py <pngs> Textures\Bestiary` → byte-konforme `<key>.tga` (512×512, 24-bit, BGR, top-left)
   - OWNTEX-Block in der jeweiligen Datei (`_Named.lua` / `_Named2.lua` / `_Named3.lua`) um die neuen Keys erweitern, damit das eigene Porträt die Familien-Tafel überschreibt
   - LuaJIT-Parse + md5-verifiziertes Deploy + Version-Bump + Changelog
