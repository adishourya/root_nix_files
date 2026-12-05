"""Martian Mono as a Limine menu font: a CP437 bitmap font, 256 glyphs of 8x16 dots, one byte
per row. Limine only takes 8-dot-wide bitmap fonts, so printable ASCII is drawn from the TTF
into that grid; every other glyph (box drawing for the menu's tree, arrows) is kept from
Limine's built-in font. Usage: limine-font.py <font.ttf> <limine gterm.c> <size px> <out>"""
import re
import sys

from PIL import Image, ImageDraw, ImageFont

W, H = 8, 16
ttf, gterm, size, out = sys.argv[1], sys.argv[2], float(sys.argv[3]), sys.argv[4]

# Limine's built-in font: the first `builtin_font[] = { ... }` array in common/lib/gterm.c
src = open(gterm).read()
body = src[src.index("builtin_font[] = {"):]
body = body[: body.index("};")]
builtin = bytes(int(x, 16) for x in re.findall(r"0x[0-9a-fA-F]{2}", body))
assert len(builtin) == 256 * H, len(builtin)

font = ImageFont.truetype(ttf, size)
ascent, descent = font.getmetrics()
# baseline so that cap height + descenders sit inside the 16 rows, like the VGA font
baseline = round((H + ascent - descent) / 2) - 1

glyphs = bytearray(builtin)
for code in range(0x21, 0x7F):
    img = Image.new("L", (W * 4, H * 4), 0)
    d = ImageDraw.Draw(img)
    ch = chr(code)
    adv = font.getlength(ch)
    # draw at 4x offset grid then sample: centre the advance in the 8-dot cell
    d.text(((W - adv) / 2 + W, baseline + H), ch, font=font, fill=255, anchor="ls")
    cell = img.crop((W, H, 2 * W, 2 * H))
    rows = []
    for y in range(H):
        b = 0
        for x in range(W):
            if cell.getpixel((x, y)) >= 110:
                b |= 0x80 >> x
        rows.append(b)
    glyphs[code * H:(code + 1) * H] = bytes(rows)
glyphs[0x20 * H:0x21 * H] = bytes(H)  # space

open(out, "wb").write(bytes(glyphs))
