# The guides that lived in ~/.config moved to the repo's docs/
rm -f "$HOME"/.config/hypr/{GUIA.md,GUIA-HYPRBARS.md,capturas/tiling.png} "$HOME/.config/themes/README.md"
rmdir "$HOME/.config/hypr/capturas" 2>/dev/null || true
