#!/usr/bin/env python3
"""
png_to_tga.py - PNG/JPG -> WoW-Bestiarium-TGA (byte-genau wie die vorhandenen Tafeln).

Erzeugt: unkomprimiertes TrueColor-TGA (Typ 2), 512x512, 24-bit, Origin TOP-LEFT
(Descriptor 0x20), KEIN Alpha. BGR-Pixelreihenfolge, Zeilen von oben nach unten.

Nutzung:
    python3 png_to_tga.py <datei_oder_ordner> [zielordner]

  - Einzeldatei:  python3 png_to_tga.py kodo.png .
  - Ordner:       python3 png_to_tga.py ./pngs  ./Textures/Bestiary
Transparente Bereiche werden auf einen Pergamentton geflacht.
"""
import sys, os
from PIL import Image

SIZE = 512
PARCHMENT = (239, 230, 208)  # Pergamentton fuer transparente Flaechen

def to_tga(src, dst):
    im = Image.open(src)
    if im.mode in ("RGBA", "LA", "P"):
        im = im.convert("RGBA")
        bg = Image.new("RGB", im.size, PARCHMENT)
        bg.paste(im, mask=im.split()[-1])
        im = bg
    else:
        im = im.convert("RGB")
    if im.size != (SIZE, SIZE):
        im = im.resize((SIZE, SIZE), Image.LANCZOS)
    px = im.load()
    hdr = bytes([0,0,2, 0,0,0,0,0, 0,0,0,0,
                 SIZE & 0xFF, SIZE >> 8, SIZE & 0xFF, SIZE >> 8, 24, 0x20])
    body = bytearray(SIZE * SIZE * 3)
    i = 0
    for y in range(SIZE):           # top-left origin -> Zeile 0 oben
        for x in range(SIZE):
            r, g, b = px[x, y]
            body[i] = b; body[i+1] = g; body[i+2] = r   # TGA = BGR
            i += 3
    with open(dst, "wb") as f:
        f.write(hdr); f.write(body)
    return dst

def main():
    if len(sys.argv) < 2:
        print(__doc__); sys.exit(1)
    src = sys.argv[1]
    out = sys.argv[2] if len(sys.argv) > 2 else "."
    os.makedirs(out, exist_ok=True)
    if os.path.isdir(src):
        files = [f for f in os.listdir(src) if f.lower().endswith((".png",".jpg",".jpeg"))]
        for f in files:
            key = os.path.splitext(f)[0].lower()
            dst = os.path.join(out, key + ".tga")
            to_tga(os.path.join(src, f), dst)
            print("ok:", dst)
    else:
        key = os.path.splitext(os.path.basename(src))[0].lower()
        dst = os.path.join(out, key + ".tga")
        to_tga(src, dst)
        print("ok:", dst)

if __name__ == "__main__":
    main()
