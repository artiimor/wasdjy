# The dock and minimizing are gone: bring back the windows left minimized (nothing could restore
# them afterwards) and delete the old files and state
if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]]; then
	ws="$(hyprctl activeworkspace -j | python3 -c 'import json, sys; print(max(json.load(sys.stdin)["id"], 1))')"
	for w in $(hyprctl clients -j | python3 -c 'import json, sys
print(*[c["address"] for c in json.load(sys.stdin) if c["workspace"]["name"] == "special:minimized"])'); do
		hyprctl dispatch "hl.dsp.window.move({ workspace = $ws, follow = false, window = 'address:$w' })" >/dev/null
	done
fi
qs="$HOME/.config/quickshell"
rm -f "$qs/modules/Dock.qml" "$qs/services/DesktopMode.qml" "$qs/services/Hypr.qml" "$qs/components/StateList.qml"
state="$HOME/.local/state"
rm -f "$state/dock-apps" "$state/dock-autohide" "$state/desktop-workspaces" "$state/desktop-scrolling"
