# make_options.py: draws every icon idea in this folder side by side into options.png
# each idea is one .txt in the same format as ../lang_icon.txt
# big copy on top, then the real 16 x 16 size on a dark and a light background

import os
import re
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
SIZE = 16


def read_icon(path):
    colours = {}
    rows = []
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\r\n")
        m = re.match(r"^(\S) = (#[0-9A-Fa-f]{6})$", line)
        if m:
            colours[m.group(1)] = m.group(2)
            continue
        if len(line) == SIZE and not line.startswith("# "):
            rows.append(line)
    assert len(rows) == SIZE, (path, len(rows))
    return colours, rows


def rgb(h):
    return (int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16))


def draw(colours, rows, scale, background):
    img = Image.new("RGB", (SIZE * scale, SIZE * scale), background)
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c == ".":
                if background is None:
                    continue
                continue
            img.paste(rgb(colours[c]), (x * scale, y * scale, (x + 1) * scale, (y + 1) * scale))
    return img


names = sorted(f for f in os.listdir(HERE) if f.endswith(".txt"))
cell = 16 * 14
sheet = Image.new("RGB", (len(names) * (cell + 30) + 30, cell + 170), (245, 245, 245))
pen = ImageDraw.Draw(sheet)
for i, name in enumerate(names):
    colours, rows = read_icon(os.path.join(HERE, name))
    x = 30 + i * (cell + 30)
    # big copy on a checker board
    board = Image.new("RGB", (cell, cell))
    for by in range(16):
        for bx in range(16):
            g = 205 if (bx + by) % 2 == 0 else 175
            board.paste((g, g, g), (bx * 14, by * 14, (bx + 1) * 14, (by + 1) * 14))
    big = draw(colours, rows, 14, None) if False else None
    for yy, row in enumerate(rows):
        for xx, c in enumerate(row):
            if c != ".":
                board.paste(rgb(colours[c]), (xx * 14, yy * 14, (xx + 1) * 14, (yy + 1) * 14))
    sheet.paste(board, (x, 20))
    pen.text((x, cell + 28), name[:-4], fill=(20, 20, 20))
    # real size and double size on a dark and a light background
    for j, back in enumerate([(30, 30, 30), (255, 255, 255)]):
        for k, scale in enumerate([1, 2]):
            tile = Image.new("RGB", (40, 40), back)
            small = Image.new("RGB", (16 * scale, 16 * scale), back)
            for yy, row in enumerate(rows):
                for xx, c in enumerate(row):
                    if c != ".":
                        small.paste(rgb(colours[c]), (xx * scale, yy * scale, (xx + 1) * scale, (yy + 1) * scale))
            tile.paste(small, ((40 - 16 * scale) // 2, (40 - 16 * scale) // 2))
            sheet.paste(tile, (x + k * 48 + j * 100, cell + 50))
sheet.save(os.path.join(HERE, "options.png"))
print("wrote options.png with", len(names), "ideas")
