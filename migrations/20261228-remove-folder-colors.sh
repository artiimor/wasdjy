# Folder icons no longer follow the theme color: back to plain Papirus and drop the generated themes
if compgen -G "$HOME/.local/share/icons/wasdjy-Papirus*" >/dev/null; then
	"$REPO/bin/wasdjy-theme" --reapply
	rm -rf "$HOME"/.local/share/icons/wasdjy-Papirus*
fi
