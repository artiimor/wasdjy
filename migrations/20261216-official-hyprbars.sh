# The patched hyprbars package is replaced by the official plugin, built by hyprpm
. "$REPO/lib/wasdjy.sh"
# First: if it fails, the old title bars stay and it is retried on the next update
hyprbars_setup || {
	warn "$(t "no title bars: run wasdjy-update from inside Hyprland (after upgrading it, log in again first)")"
	exit 1
}
if pacman -Qq wasdjy-hyprbars &>/dev/null; then
	# -dd: the installed wasdjy-desktop still depends on it (its next version doesn't)
	sudo pacman -Rdd --noconfirm wasdjy-hyprbars
fi
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
	hyprctl plugin unload /usr/lib/wasdjy/hyprbars.so &>/dev/null || true
	hyprpm reload || true
fi
rm -f "$HOME/.config/hypr"/hyprbars-*.patch
