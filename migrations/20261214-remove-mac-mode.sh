# Mac Mode is gone: back to the normal desktop. Stop macshell, delete the profile state,
# macshell itself, its Qt colors and the Sur icons (and their folder-color variants).
# install.sh step 4 then re-applies the theme and the GTK/Qt look (Papirus, Fusion).
state="$HOME/.local/state"
conf="$HOME/.config"
was_mac=0
if [[ "$(cat "$state/desktop-profile" 2>/dev/null)" == mac* ]] || [[ -d "$conf/quickshell/macshell" ]]; then
	was_mac=1
fi
if ((was_mac)) && command -v qs >/dev/null && [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
	# Stop macshell and restart the usual Quickshell, which then shows its own bar
	for _ in $(seq 30); do
		qs list -p "$conf/quickshell/macshell" 2>/dev/null | grep -q 'Process ID' || break
		qs kill -p "$conf/quickshell/macshell" >/dev/null 2>&1 || true
		sleep 0.1
	done
	rm -f "$state/desktop-profile"
	if qs list -p "$conf/quickshell" 2>/dev/null | grep -q 'Process ID'; then
		qs kill -p "$conf/quickshell" >/dev/null 2>&1 || true
	fi
	hyprctl dispatch "hl.dsp.exec_cmd('qs')" >/dev/null 2>&1 || true
fi
rm -f "$state/desktop-profile" "$state/macshell-bar"
rm -rf "$conf/quickshell/macshell"
rm -f "$conf/qt6ct/colors/mac-dark.conf" "$conf/qt6ct/colors/mac-light.conf"
rm -rf "$HOME/.local/share/icons"/{Sur,Sur-Transparente,wasdjy-Sur-*,WhiteSur}
