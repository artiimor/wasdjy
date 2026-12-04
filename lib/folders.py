# Folder icons in the color of the theme: an icon theme in
# ~/.local/share/icons/wasdjy-<base>-<color> that inherits Papirus(-Dark/-Light) and
# only replaces its blue folders with the Papirus variant closest to ui.accent (or the
# one named in theme.json's "folders"). Mac Mode does the same over Sur, with the
# colored folders of WhiteSur. Just symlinks and an index.theme; used by
# wasdjy-config. The color is part of the name so open apps notice the change.
import configparser
import math
import os
import re
import shutil

from themelib import HOME, load_theme, rgb

SYSTEM_ICONS = os.environ.get("WASDJY_ICONS_DIR", "/usr/share/icons")  # overridden by the tests

# Front color of each Papirus folder variant
COLORS = {
    "adwaita": "#93c0ea", "black": "#4f4f4f", "bluegrey": "#607d8b", "blue": "#5294e2",
    "breeze": "#57b8ec", "brown": "#ae8e6c", "carmine": "#a30002", "cyan": "#00bcd4",
    "darkcyan": "#45abb7", "deeporange": "#eb6637", "green": "#87b158", "grey": "#8e8e8e",
    "indigo": "#5c6bc0", "magenta": "#ca71df", "nordic": "#81a1c1", "orange": "#ee923a",
    "palebrown": "#d1bfae", "paleorange": "#eeca8f", "pink": "#f06292", "red": "#e25252",
    "teal": "#16a085", "violet": "#7e57c2", "white": "#e4e4e4", "yellow": "#f9bd30",
}
BLUE = re.compile(r"^(folder|user)-blue(?=[-.])")

# The same for WhiteSur ("blue" is its default, uncolored name)
WHITESUR = {
    "blue": "#60c0f0", "green": "#b3ee96", "grey": "#8f8f8f", "orange": "#ffae70",
    "pink": "#ff85bd", "purple": "#e791f3", "red": "#ff8180", "yellow": "#ffd485",
}
WHITESUR_BLUE = re.compile(r"^(?=(default-)?(folder|user)[-.])(default-)?")


def _oklab(h):
    r, g, b = (v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
               for v in (c / 255 for c in rgb(h)))
    l, m, s = (x ** (1 / 3) for x in (0.4122 * r + 0.5363 * g + 0.0514 * b,
                                      0.2119 * r + 0.6807 * g + 0.1074 * b,
                                      0.0883 * r + 0.2817 * g + 0.6300 * b))
    return (0.2105 * l + 0.7936 * m - 0.0041 * s, 1.9780 * l - 2.4286 * m + 0.4506 * s,
            0.0259 * l + 0.7828 * m - 0.8087 * s)


def closest(accent, colors=COLORS):
    # Greys get a grey folder by lightness; colors go by hue first, then saturation and
    # lightness, so a pale lavender stays violet instead of turning light blue
    light, a, b = _oklab(accent)
    chroma, hue = math.hypot(a, b), math.atan2(b, a)
    grey = chroma < 0.03

    def distance(name):
        l2, a2, b2 = _oklab(colors[name])
        if grey:
            return abs(light - l2)
        turn = abs(math.remainder(hue - math.atan2(b2, a2), math.tau)) / math.pi
        return 6 * turn ** 2 + 8 * (chroma - math.hypot(a2, b2)) ** 2 + 0.15 * (light - l2) ** 2
    greys = ("black", "grey", "white")
    return min((n for n in colors if (n in greys) == grey), key=distance)


def _build(base, color, src, blue, repl, dest):
    # Overrides the places icons of src that are blue (name matching `blue`) with `repl`
    index = configparser.ConfigParser(interpolation=None)
    index.optionxform = str
    index.read(f"{src}/index.theme")
    tmp = f"{dest}.tmp"
    shutil.rmtree(tmp, ignore_errors=True)
    dirs = []
    for d in index.sections():
        if "places" not in d.split("/") or not os.path.isdir(f"{src}/{d}"):
            continue
        links = {}
        for entry in os.listdir(f"{src}/{d}"):
            target = os.path.realpath(f"{src}/{d}/{entry}")
            folder, name = os.path.split(target)
            if blue.match(name):
                new = os.path.join(folder, blue.sub(repl, name))
                if os.path.exists(new):
                    links[entry] = new
        if links:
            os.makedirs(f"{tmp}/{d}")
            for entry, target in links.items():
                os.symlink(target, f"{tmp}/{d}/{entry}")
            dirs.append(d)
    if not dirs:
        return False
    out = configparser.ConfigParser(interpolation=None)
    out.optionxform = str
    out["Icon Theme"] = {"Name": os.path.basename(dest), "Comment": f"{base} with {color} folders",
                         "Inherits": f"{base},breeze,hicolor", "Directories": ",".join(dirs)}
    for d in dirs:
        out[d] = index[d]
    with open(f"{tmp}/index.theme", "w") as f:
        out.write(f, space_around_delimiters=False)
    shutil.rmtree(dest, ignore_errors=True)
    os.rename(tmp, dest)
    return True


def icon_theme(base):
    # Name of the icon theme to use for the active color theme; base itself if there is
    # no theme, the source icons aren't installed or their blue is already the closest one
    mac = base.startswith("Sur")
    try:
        t = load_theme()
        color = t.get("folders") or closest(t["ui"]["accent"])
        if mac:  # WhiteSur has fewer colors
            color = closest(COLORS[color] if t.get("folders") else t["ui"]["accent"], WHITESUR)
    except (OSError, ValueError, KeyError):
        return base
    if color == "blue" or color not in (WHITESUR if mac else COLORS):
        return base
    if mac:
        src, blue, repl = f"{HOME}/.local/share/icons/WhiteSur", WHITESUR_BLUE, f"{color}-"
        if not os.path.isdir(src):
            src = f"{SYSTEM_ICONS}/WhiteSur"
    else:
        src, blue, repl = f"{SYSTEM_ICONS}/{base}", BLUE, rf"\1-{color}"
    name = f"wasdjy-{base}-{color}"
    dest = f"{HOME}/.local/share/icons/{name}"
    if os.path.isfile(f"{dest}/index.theme") or _build(base, color, src, blue, repl, dest):
        return name
    return base
