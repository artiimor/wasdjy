-- Programs started with Hyprland

hl.on("hyprland.start", function()
	-- uwsm sets up the systemd/D-Bus environment itself; without it the portals need this
	if not UWSM then
		hl.exec_cmd("dbus-update-activation-environment --systemd --all")
	end
	-- Quickshell (wasdjy-bar): bar, wallpaper, notifications, launcher and lock screen
	hl.exec_cmd("qs & hypridle")
	hl.exec_cmd("hyprsunset")
	-- Polkit agent
	hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
	-- Title bars (hyprbars built by hyprpm)
	hl.exec_cmd("hyprpm reload")
	-- Bluetooth pairing agent (BlueZ rejects pairing from the bar without one)
	hl.exec_cmd("bt-agent -c NoInputNoOutput")
	hl.exec_cmd("wl-paste --type text --watch cliphist store & wl-paste --type image --watch cliphist store")
end)
