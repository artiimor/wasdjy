# "Increase contrast" is gone: delete its state, the Ghostty tabs css, the old
# contrast-set link and the GTK high-contrast setting it turned on.
rm -f "$HOME/.local/state/increased-contrast" "$HOME/.local/state/increased-contrast.json" \
	"$HOME/.config/ghostty/mac-contrast.css" "$HOME/.config/themes/contrast-set"
if command -v gsettings >/dev/null && [[ "$(gsettings get org.gnome.desktop.a11y.interface high-contrast 2>/dev/null)" == true ]]; then
	gsettings reset org.gnome.desktop.a11y.interface high-contrast || true
fi
