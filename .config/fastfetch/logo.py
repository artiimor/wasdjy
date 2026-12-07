#!/usr/bin/env python3
# ASCII-art wasdjy logo for fastfetch (logo.txt), made from the SVG in system/usr/share/pixmaps.
# 24-bit color: white = the W, cyan = the accents. Two styles:
#   ascii (default): density ramp  .:-=+*#%@  by coverage of each cell
#   blocks: half blocks ▀▄█ (finer, but not really ASCII)
# Usage: python3 logo.py [ascii|blocks] [px-per-column]   (needs rsvg-convert)
import os, re, struct, subprocess, sys, zlib

HERE = os.path.dirname(os.path.abspath(__file__))
SVG = os.path.expanduser("~/.local/share/wasdjy/system/usr/share/pixmaps/wasdjy.svg")  # also from the ~/.config copy
STYLE = sys.argv[1] if len(sys.argv) > 1 else "ascii"
CELL = int(sys.argv[2]) if len(sys.argv) > 2 else (20 if STYLE == "ascii" else 14)
SIZE = 1248


def decode_png(data):
    pos, idat, w, h, bpp = 8, b"", 0, 0, 4
    while pos < len(data):
        n, t = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if t == b"IHDR":
            w, h = struct.unpack(">II", body[:8])
        elif t == b"IDAT":
            idat += body
        pos += 12 + n
    raw, stride, rows, prev = zlib.decompress(idat), w * bpp, [], bytearray(w * bpp)
    for y in range(h):
        f, line = raw[y * (stride + 1)], bytearray(raw[y * (stride + 1) + 1:(y + 1) * (stride + 1)])
        for i in range(stride):
            a = line[i - bpp] if i >= bpp else 0
            b = prev[i]
            c = prev[i - bpp] if i >= bpp else 0
            if f == 1: line[i] = (line[i] + a) & 255
            elif f == 2: line[i] = (line[i] + b) & 255
            elif f == 3: line[i] = (line[i] + (a + b) // 2) & 255
            elif f == 4:
                p = a + b - c
                pa, pb, pc = abs(p - a), abs(p - b), abs(p - c)
                line[i] = (line[i] + (a if pa <= pb and pa <= pc else b if pb <= pc else c)) & 255
        rows.append(line)
        prev = line
    return w, h, rows


png = subprocess.run(["rsvg-convert", "-w", str(SIZE), "-h", str(SIZE), SVG], check=True, capture_output=True).stdout
w, h, rows = decode_png(png)


def px(x, y):
    r, g, b, a = rows[y][x * 4:x * 4 + 4]
    return (r, g, b, a)


def block(x0, y0):
    """Classifies a CELL x CELL block: None (empty), 'w' or 'c', by dominant color."""
    n = {"w": 0, "c": 0}
    for y in range(y0, min(y0 + CELL, h)):
        for x in range(x0, min(x0 + CELL, w)):
            r, g, b, a = px(x, y)
            if a > 128:
                n["w" if r > 128 else "c"] += 1
    t = n["w"] + n["c"]
    if t < CELL * CELL * 0.35:
        return None
    return "w" if n["w"] >= n["c"] else "c"


# Without the frame or the name: just the emblem (y 340..790 of the 1248 canvas)
X0, X1, Y0, Y1 = 250, 1000, 340, 790
COL = {"w": "255;255;255", "c": "0;239;239"}
RAMP = " .:-=+*#%@"


def cell(x0, y0):
    """(char, color) of a CELL x 2*CELL block: ramp by coverage, color by dominant."""
    n = {"w": 0, "c": 0}
    for y in range(y0, min(y0 + CELL * 2, h)):
        for x in range(x0, min(x0 + CELL, w)):
            r, g, b, a = px(x, y)
            if a > 128:
                n["w" if r > 128 else "c"] += 1
    t = n["w"] + n["c"]
    cov = t / (CELL * CELL * 2)
    if cov < 0.08:
        return " ", None
    return RAMP[min(len(RAMP) - 1, 1 + int(cov * (len(RAMP) - 1)))], ("w" if n["w"] >= n["c"] else "c")


lines = []
for y in range(Y0, Y1, CELL * 2):
    out = ""
    if STYLE == "ascii":
        for x in range(X0, X1, CELL):
            ch, col = cell(x, y)
            out += ch if col is None else f"\x1b[38;2;{COL[col]}m{ch}"
    for x in (range(X0, X1, CELL) if STYLE != "ascii" else ()):
        top, bot = block(x, y), block(x, y + CELL)
        if top is None and bot is None:
            out += " "
        elif top == bot:
            out += f"\x1b[38;2;{COL[top]}m█"
        elif bot is None:
            out += f"\x1b[38;2;{COL[top]}m▀"
        elif top is None:
            out += f"\x1b[38;2;{COL[bot]}m▄"
        else:
            out += f"\x1b[38;2;{COL[top]};48;2;{COL[bot]}m▀\x1b[49m"
    out = re.sub(r"(\x1b\[38;2;[\d;]+m)((?:[█▀▄ ]\x1b\[38;2;[\d;]+m)*)", lambda m: m.group(0), out)
    # drop a color escape that repeats the previous one
    res, last = "", None
    for tok in re.split(r"(\x1b\[[\d;]*m)", out):
        if tok.startswith("\x1b["):
            if tok == last: continue
            last = tok
        res += tok
    lines.append(res.rstrip() + "\x1b[0m")
while lines and not lines[-1].replace("\x1b[0m", "").strip():
    lines.pop()
open(os.path.join(HERE, "logo.txt"), "w").write("\n".join(lines) + "\n")
