-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function()
	-- With uwsm the systemd/D-Bus environment is already set up by uwsm (and --all would push
	-- session variables uwsm doesn't want there); without uwsm the portals need it
	if not UWSM then
		hl.exec_cmd("dbus-update-activation-environment --systemd --all")
	end
	-- Quickshell (~/.config/quickshell): bar, wallpaper, notifications, OSD,
	-- launcher, lock screen and polkit. Replaces waybar, hyprpaper,
	-- swaync, swayosd-server, wofi, hyprlock and hyprpolkitagent
	hl.exec_cmd("qs & hypridle")
	hl.exec_cmd("hyprsunset")
	-- Title bars: loads the hyprbars built by hyprpm (desktopmode.lua configures it)
	hl.exec_cmd("hyprpm reload")
	-- Bluetooth pairing agent: without one BlueZ rejects pair() from the bar ("No agent available")
	hl.exec_cmd("bt-agent -c NoInputNoOutput")
	hl.exec_cmd("wl-paste --type text --watch cliphist store & wl-paste --type image --watch cliphist store")
end)
