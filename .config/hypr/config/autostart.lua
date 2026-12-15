-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function()
	-- With uwsm the systemd/D-Bus environment is already set up by uwsm (and --all would push
	-- session variables uwsm doesn't want there); without uwsm the portals need it
	if not UWSM then
		hl.exec_cmd("dbus-update-activation-environment --systemd --all")
	end
	-- Quickshell (~/.config/quickshell = wasdjy-bar): bar, wallpaper, notifications,
	-- launcher and lock screen. Replaces waybar, hyprpaper, swaync, swayosd-server, wofi and hyprlock
	hl.exec_cmd("qs & hypridle")
	hl.exec_cmd("hyprsunset")
	-- Polkit agent (user unit shipped by hyprpolkitagent, run under uwsm's session)
	hl.exec_cmd("systemctl --user start hyprpolkitagent.service")
	-- Title bars: loads the hyprbars built by hyprpm (desktopmode.lua configures it)
	hl.exec_cmd("hyprpm reload")
	-- Bluetooth pairing agent: without one BlueZ rejects pair() from the bar ("No agent available")
	hl.exec_cmd("bt-agent -c NoInputNoOutput")
	hl.exec_cmd("wl-paste --type text --watch cliphist store & wl-paste --type image --watch cliphist store")
end)
