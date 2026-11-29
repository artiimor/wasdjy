# First-run welcome wizard (issue #11): it shows while ~/.local/state/wasdjy/welcome is missing.
# Existing installs are already set up: create the marker so they don't see it
mkdir -p "$HOME/.local/state/wasdjy"
touch "$HOME/.local/state/wasdjy/welcome"
