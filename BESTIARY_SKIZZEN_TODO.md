# Bestiarium-Skizzen – offene Tafeln & Generier-Prompts (Stand v0.31)

15 Tafeln warten auf eine eigene Skizze: **Kodo, Skorpid** (aus 0.30) + **13 neue Familien** (0.31).
Alle sind im Code verdrahtet; `tex` zeigt noch auf `unknown`.

## Einheitlicher Stil-Block (an JEDEN Prompt anhängen)

> Vintage naturalist field-guide ink illustration, single creature centered, detailed
> pen-and-ink linework with fine cross-hatching, monochrome sepia/black ink on aged blank
> parchment paper, subtle vignette, NO text, NO labels, NO border, NO frame, naturalist
> side-profile or three-quarter pose, 1:1 square.

(Trifft den Look der vorhandenen 40 Tafeln – krokilisk / turtle / spider als Referenz.)

## Motive (Dateiname = Schlüssel)

| Datei | Motiv-Prompt (vor den Stil-Block setzen) |
|---|---|
| `kodo.tga` | a massive armored reptilian beast of the savanna, heavy bony horned crest on a broad skull, thick stumpy legs, lumbering bulk |
| `scorpid.tga` | a giant desert scorpion, raised segmented stinger tail, two large pincers, armored carapace |
| `crab.tga` | a large shore crab, two heavy claws, armored carapace, eight legs |
| `owl.tga` | a perched owl, soft feathered plumage, large round eyes, sharp talons |
| `windserpent.tga` | a winged flying serpent coiled in the air, two small wings, crackling energy along its body |
| `chimaera.tga` | a two-headed winged draconic beast, leathery wings, two long necks, clawed feet |
| `devilsaur.tga` | a towering tyrannosaur-like predator, massive jaws full of teeth, tiny arms, powerful hind legs |
| `thunderlizard.tga` | a bulky quadruped lizard of the steppe, broad armored head, sturdy legs, electric crackle |
| `hydra.tga` | a three-headed aquatic serpent-beast rising from water, long necks, fins |
| `shark.tga` | a large shark in side profile, dorsal fin, rows of teeth, sleek body |
| `zhevra.tga` | a zebra-striped wild steppe horse, mane, mid-stride |
| `corehound.tga` | a two-headed hound-beast of fire, cracked molten hide, ridged spine, two snarling heads |
| `silithid.tga` | a giant insectoid swarm creature, segmented chitin body, mandibles, multiple legs |
| `giant.tga` | a towering humanoid mountain giant of stone and sinew, holding a huge club or boulder |
| `critter.tga` | a small gentle woodland creature, a rabbit and a deer fawn together, harmless |

## Workflow

1. Pro Motiv ein Bild erzeugen (Motiv-Prompt + Stil-Block), als PNG exportieren, Dateiname = Schlüssel (`kodo.png` …).
2. Alle PNGs in einen Ordner legen, dann konvertieren:
   ```
   python3 png_to_tga.py ./pngs "E:\World of Warcraft\_classic_era_\Interface\AddOns\LivingAzeroth\Textures\Bestiary"
   ```
   → byte-konforme `<key>.tga` (512×512, 24-bit, top-left, kein Alpha).
3. `tex` umstellen im jeweiligen Eintrag (`Systems/LA_Bestiary_Extra.lua`):
   `tex = TEX .. "unknown"`  →  `tex = TEX .. "<key>"`
4. Fertig – Erkennung, Lore und Buchseiten laufen bereits; nur die Tafel wechselt.
