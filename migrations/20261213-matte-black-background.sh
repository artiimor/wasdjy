# matte-black now ships its own default.jpg. Anyone who had "pepes" saved for it keeps the
# old meadow instead of the new default: drop that choice so the first background wins.
python3 - "$HOME/.local/state/theme-backgrounds" <<'PY'
import json, sys
p = sys.argv[1]
try:
    with open(p) as f:
        s = json.load(f)
except (OSError, ValueError):
    sys.exit(0)
if s.get("matte-black") == "pepes":
    del s["matte-black"]
    with open(p, "w") as f:
        json.dump(s, f, indent=1)
PY
