# Window buttons move into the header of GTK apps and Brave (they were removed by the installer)
if [[ "$(gsettings get org.gnome.desktop.wm.preferences button-layout 2>/dev/null)" == "'appmenu:'" ]]; then
	. "$REPO/lib/wasdjy.sh"
	window_buttons_setup
fi
