#!/usr/bin/env python3
"""Draws assets/cover.png (630 by 500, itch.io's cover size) from the game's own font sheet: the name, and
the warehouse at a tilt around a guy who is not moving."""
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sheet = Image.open(os.path.join(ROOT, "assets", "dinobyte", "dbyte_1x.png")).convert("RGBA")
BLUE, GREEN, RED, GRAY, YELLOW, WHITE = (0, 0, 170), (0, 170, 0), (170, 0, 0), (170, 170, 170), (255, 255, 0), (255, 255, 255)
INK = {"#": BLUE, "*": GREEN, "$": RED, ".": YELLOW, "@": WHITE}
LEVEL = ["##########", "#       ##", "# $    ###", "#. ## . ##", "# ####  ##",
         "#   #   ##", "#$$ #. ###", "# # # $@##", "# .    ###", "##########"]


def put(img, ch, x, y, scale, color):
    c = ord(ch)
    mask = sheet.crop((c % 16 * 6, c // 16 * 8, c % 16 * 6 + 6, c // 16 * 8 + 8)).getchannel("A")
    img.paste(color, (x, y), mask.resize((6 * scale, 8 * scale), Image.NEAREST))


def text(img, s, y, scale, color):
    x = (630 - len(s) * 6 * scale) // 2
    for i, ch in enumerate(s):
        put(img, ch, x + i * 6 * scale, y, scale, color)


img = Image.new("RGB", (630, 500), (0, 0, 0))
floor = Image.new("RGB", (500, 500), (0, 0, 0))
S = 3  # cells of 27 by 27, the 18 pixel letters in the middle
for r, line in enumerate(LEVEL):
    for c, ch in enumerate(line):
        if ch not in " @":
            put(floor, ch, 115 + c * 27 + 4, 115 + r * 27 + 1, S, INK[ch])
guy = (115 + 7 * 27 + 13, 115 + 7 * 27 + 13)
floor = floor.rotate(-14, Image.BICUBIC, center=guy)
img.paste(floor.crop((0, 80, 500, 430)), (65, 145))
put(img, "@", 65 + guy[0] - 12, 145 + guy[1] - 80 - 16, 4, WHITE)
text(img, "SOKOBAN", 14, 8, GREEN)
text(img, "(but you move the warehouse,", 84, 3, YELLOW)
text(img, "not the guy)", 110, 3, YELLOW)
out = os.path.join(ROOT, "assets", "cover.png")
img.save(out, optimize=True)
print("wrote", out)
