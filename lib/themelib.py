# Shared by wasdjy-theme, wasdjy-config, wasdjy-background and wasdjy-font: paths, current theme,
# file writing, Quickshell notifications and translation (tr). The scripts live in
# ../bin (~/.local/share/wasdjy/bin, in the PATH) and import it after adding this folder to
# sys.path, setting sys.dont_write_bytecode = True first so no __pycache__ shows up here.
# The themes themselves (data, editable) stay in ~/.config/themes.
#
# Bash scripts (install.sh, quickshell/scripts/webapp...) translate with
#   python3 ~/.local/share/wasdjy/lib/themelib.py tr "Text %1" arg

import importlib.util
import json
import os
import subprocess
import sys
from importlib.machinery import SourceFileLoader

HOME = os.path.expanduser("~")
# The wasdjy-* scripts: ../bin next to this lib/ (realpath: also when run through a symlink)
BIN = os.path.join(os.path.dirname(os.path.dirname(os.path.realpath(__file__))), "bin")
CONF = f"{HOME}/.config"
THEMES = f"{CONF}/themes"
CURRENT = f"{THEMES}/current"

QUIET = dict(stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

# THEMES_NO_RELOAD=1: files are written but nothing outside is notified
# (Quickshell, Hyprland, terminals, Neovim, gsettings, notifications). For the
# tests: with a temporary HOME the user's files aren't touched, but gsettings would write
# to their real dconf. Everything goes through run_quiet(), except wasdjy-theme's reload_nvim(),
# which checks it itself
NO_RELOAD = bool(os.environ.get("THEMES_NO_RELOAD"))


# ── Idioma ───────────────────────────────────────────────────

_dict = None  # translations of the active language; loaded the first time they're needed


def tr(s, *args):
    # English text → active language (i18n/<language>.json next to this file; with no
    # file or no key, English). %1, %2... are replaced by args
    global _dict
    if _dict is None:
        _dict = {}
        env = next((v for v in (os.environ.get(k) for k in ("LC_ALL", "LC_MESSAGES", "LANG")) if v), "")
        lang = env.replace(".", "_").replace("@", "_").split("_")[0]
        if lang not in ("", "en", "C", "POSIX"):
            try:
                with open(f"{os.path.dirname(os.path.abspath(__file__))}/i18n/{lang}.json") as f:
                    _dict = json.load(f)
            except (OSError, ValueError):
                pass
    s = _dict.get(s, s)
    for i in range(len(args), 0, -1):  # from highest to lowest: %10 before %1
        s = s.replace(f"%{i}", str(args[i - 1]))
    return s


# ── Temas ────────────────────────────────────────────────────

def current_theme():
    # Name of the active theme (where the current link points), or None
    try:
        return os.path.basename(os.readlink(CURRENT))
    except OSError:
        return None


def list_themes():
    # Every folder with a theme.json is a theme
    return sorted(d for d in os.listdir(THEMES)
                  if os.path.isfile(f"{THEMES}/{d}/theme.json") and d != "current")


def load_theme(name="current"):
    with open(f"{THEMES}/{name}/theme.json") as f:
        return json.load(f)


def theme_light():
    # "light": true in the active theme's theme.json (without it, dark)
    try:
        return bool(load_theme().get("light"))
    except (OSError, ValueError):
        return False


def rgb(hexcolor):
    h = hexcolor.lstrip("#")
    return [int(h[i:i + 2], 16) for i in (0, 2, 4)]


def mix(a, b, k):
    # Color between a and b (k = 0 → a, k = 1 → b); keeps a's alpha if it has one
    out = "#" + "".join(f"{round(x + (y - x) * k):02x}" for x, y in zip(rgb(a), rgb(b)))
    return out + a.lstrip("#")[6:8]


# ── Archivos ─────────────────────────────────────────────────

def read_state(path):
    # Contents of a state file (~/.local/state/...), or None if it doesn't exist
    try:
        return open(path).read().strip()
    except OSError:
        return None


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        f.write(text)


def write_atomic(path, text):
    # Written separately and swapped in one go: readers never see it half-written
    tmp = path + ".tmp"
    write(tmp, text)
    os.replace(tmp, path)


def load_script(name):
    # Loads another wasdjy-* script from BIN (without .py) as a module, without __pycache__
    sys.dont_write_bytecode = True
    mod = name.replace("-", "_")
    loader = SourceFileLoader(mod, f"{BIN}/{name}")
    module = importlib.util.module_from_spec(importlib.util.spec_from_loader(mod, loader))
    loader.exec_module(module)
    return module


# ── Avisos ───────────────────────────────────────────────────

def run_quiet(cmd):
    if not NO_RELOAD:
        subprocess.run(cmd, **QUIET)


def qs_theme_reload():
    # Quickshell re-reads theme.json and asks wasdjy-background for the background:
    # the main one (wallpaper, lock) and the bar
    run_quiet(["qs", "ipc", "call", "theme", "reload"])
    # The bar (wasdjy-bar, merged into the same qs) has its own handler: two "theme" targets clash
    run_quiet(["qs", "ipc", "call", "bartheme", "reload"])


def reload_terminals():
    run_quiet(["pkill", "-USR2", "-x", "ghostty"])  # Ghostty re-reads its config


def notify(app, title, body):
    run_quiet(["notify-send", "-a", app, title, body])


if __name__ == "__main__" and sys.argv[1:2] == ["tr"] and len(sys.argv) > 2:
    print(tr(*sys.argv[2:]), end="")
elif __name__ == "__main__" and sys.argv[1:2] == ["trl"]:
    print(*map(tr, sys.argv[2:]), sep="\n")
