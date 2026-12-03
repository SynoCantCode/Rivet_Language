# make_icon.py: turns rivet_icon.txt (a square of characters) into rivet.svg for VS Code
# and rivet_preview.png, a big copy so you can see the pixels
# the square can be any size: VS Code scales the icon to fit, so an odd size like 15 keeps a
# shape with a centre pixel exactly in the middle
# run it from this folder: python make_icon.py

import os
import re

HERE = os.path.dirname(os.path.abspath(__file__))


def read_icon(path):
    # gives back the colour list and the rows of pixels
    colours = {}
    rows = []
    for line in open(path, encoding="utf-8"):
        line = line.rstrip("\r\n")
        # a colour line like  g = #AEB9C5
        m = re.match(r"^(\S) = (#[0-9A-Fa-f]{6})$", line)
        if m:
            colours[m.group(1)] = m.group(2)
            continue
        # a pixel row has no spaces and is not a comment
        if line != "" and not line.startswith("#") and " " not in line:
            rows.append(line)
    return colours, rows


def check(colours, rows):
    # stops with a clear message if the grid is not a square
    size = len(rows)
    for y, row in enumerate(rows):
        if len(row) != size:
            raise SystemExit("row %d has %d characters but there are %d rows, it must be a square" % (y + 1, len(row), size))
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c != "." and c not in colours:
                raise SystemExit("row %d column %d: %s has no colour in the colour list" % (y + 1, x + 1, c))


def write_svg(colours, rows, path):
    # one 1 x 1 square per pixel, and the picture is exactly the square's size
    size = len(rows)
    out = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="16" height="16" shape-rendering="crispEdges">' % (size, size)]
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
    size = len(rows)
    img = Image.new("RGB", (size * scale, size * scale))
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
