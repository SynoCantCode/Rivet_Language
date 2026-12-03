# make_rivets.py: writes rivet icon ideas as 16 x 16 pixel grids (.txt) for make_options.py
# the dome is shaded by math: light comes from the top left

import math
import os

HERE = os.path.dirname(os.path.abspath(__file__))

CHROME = {"w": "#F4F7FA", "l": "#C9D1DA", "s": "#9AA5B1", "m": "#6E7A87", "d": "#4A5460"}
ONE = {"g": "#AEB9C5"}


def shade(nx, ny, nz):
    # brightness of a dome point facing (nx, ny, nz), light from the top left and front
    lx, ly, lz = -0.55, -0.55, 0.63
    light = nx * lx + ny * ly + nz * lz
    # a small bright spot where the surface faces the light straight on
    if light > 0.93:
        return "w"
    if light > 0.70:
        return "l"
    if light > 0.40:
        return "s"
    if light > 0.10:
        return "m"
    return "d"


def front_view(one_colour):
    # the rivet head seen from the front: a round dome
    rows = []
    cx = cy = 7.5
    r = 7.2
    for y in range(16):
        row = ""
        for x in range(16):
            dx, dy = x - cx, y - cy
            dist = math.hypot(dx, dy)
            if dist > r:
                row += "."
            elif one_colour:
                # a see-through ring a little inside the edge, like the rim of the head
                row += "." if r - 2.4 < dist < r - 1.4 else "g"
            else:
                nx, ny = dx / r, dy / r
                nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
                row += shade(nx, ny, nz)
        rows.append(row)
    return rows


def side_view(one_colour):
    # the rivet from the side: a dome cap on top of a straight shank
    rows = ["." * 16 for _ in range(16)]
    cx = 7.5
    r = 7.0
    top = 7  # the flat bottom of the cap
    for y in range(1, top + 1):
        row = list(rows[y])
        for x in range(16):
            dx = x - cx
            dy = top - y + 0.5
            if dx * dx / (r * r) + dy * dy / 36.0 <= 1.0:
                if one_colour:
                    row[x] = "g"
                else:
                    nx = dx / r
                    ny = -dy / 6.0
                    nz = math.sqrt(max(0.0, 1 - nx * nx - ny * ny))
                    row[x] = shade(nx, ny, nz)
        rows[y] = "".join(row)
    for y in range(top + 1, 15):
        row = list(rows[y])
        for x in range(6, 10):
            if one_colour:
                # a see-through gap under the cap so the two parts read apart
                row[x] = "." if y == top + 1 else "g"
            else:
                row[x] = {6: "l", 7: "s", 8: "m", 9: "d"}[x]
        rows[y] = "".join(row)
    return rows


def write(name, title, palette, rows):
    lines = ["# " + title]
    lines += ["%s = %s" % (k, v) for k, v in palette.items()]
    lines.append("#")
    lines += rows
    with open(os.path.join(HERE, name + ".txt"), "w", newline="\n") as f:
        f.write("\n".join(lines) + "\n")


for old in os.listdir(HERE):
    if old.endswith(".txt"):
        os.remove(os.path.join(HERE, old))
write("1_head_chrome", "rivet head from the front, chrome dome", CHROME, front_view(False))
write("2_head_one", "rivet head from the front, one colour with a rim", ONE, front_view(True))
write("3_side_chrome", "rivet from the side, chrome", CHROME, side_view(False))
write("4_side_one", "rivet from the side, one colour", ONE, side_view(True))
print("wrote 4 rivet ideas")
