# make_icon.py: turns rivet_icon.txt (16 x 16 characters) into rivet.svg for VS Code
# and rivet_preview.png, a big copy so you can see the pixels
# run it from this folder: python make_icon.py

import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))
SIZE = 16


def read_icon(path):
    # gives back the colour list and the 16 rows of pixels
    colours = {}
    rows = []
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\r\n")
        # a colour line like  # = #000000  or  @ = #FFFFFF
        m = re.match(r"^(\S) = (#[0-9A-Fa-f]{6})$", line)
        if m:
            colours[m.group(1)] = m.group(2)
            continue
        # a pixel row is exactly 16 characters and not a comment
        if len(line) == SIZE and not line.startswith("# "):
            rows.append(line)
    return colours, rows


def check(colours, rows):
    # stops with a clear message if the grid is wrong
    if len(rows) != SIZE:
        raise SystemExit("need 16 pixel rows of 16 characters, found %d" % len(rows))
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != "." and c not in colours:
                raise SystemExit("row %d column %d: %s has no colour in the colour list" % (y + 1, x + 1, c))


def write_svg(colours, rows, path):
    # one 1 x 1 square per pixel, so it stays sharp at 16 x 16
    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16" width="16" height="16" shape-rendering="crispEdges">']
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != ".":
                out.append('<rect x="%d" y="%d" width="1" height="1" fill="%s"/>' % (x, y, colours[c]))
    out.append("</svg>")
    with open(path, "w", newline="\n") as f:
        f.write("\n".join(out) + "\n")


def write_preview(colours, rows, path):
    # a 20x bigger picture with a checker board behind see-through pixels
    try:
        from PIL import Image
    except ImportError:
        print("no Pillow, skipping the preview (pip install pillow)")
        return
    scale = 20
    img = Image.new("RGB", (SIZE * scale, SIZE * scale))
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c == ".":
                grey = 200 if (x + y) % 2 == 0 else 160
                colour = (grey, grey, grey)
            else:
                h = colours[c]
                colour = (int(h[1:3], 16), int(h[3:5], 16), int(h[5:7], 16))
            for dy in range(scale):
                for dx in range(scale):
                    img.putpixel((x * scale + dx, y * scale + dy), colour)
    img.save(path)


colours, rows = read_icon(os.path.join(HERE, "rivet_icon.txt"))
check(colours, rows)
write_svg(colours, rows, os.path.join(HERE, "rivet.svg"))
write_preview(colours, rows, os.path.join(HERE, "rivet_preview.png"))
print("wrote rivet.svg and rivet_preview.png")
