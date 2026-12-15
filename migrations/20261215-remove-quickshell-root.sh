# wasdjy's own quickshell shell is gone: the bar (wasdjy-bar) is now the only shell and
# the polkit agent is hyprpolkitagent. Removes the old root shell's files (the bar's own
# files are replaced by wasdjy-bar-sync, which also deletes the old Bar.qml).
qs="$HOME/.config/quickshell"
[[ -d "$qs" ]] || exit 0
rm -f "$qs"/{shell,Theme,I18n}.qml "$qs"/GUIA.{md,html} \
	"$qs"/components/TextButton.qml \
	"$qs"/modules/{LockScreen,PolkitDialog}.qml \
	"$qs"/services/{Battery,Brightness,Idle,Lock}.qml
rm -rf "$qs"/{capturas,i18n,scripts}
rmdir "$qs"/{components,modules,services} 2>/dev/null || true
# Both polkit agents would fight over the session: make sure hyprpolkitagent is installed
pacman -Q hyprpolkitagent >/dev/null 2>&1 || sudo pacman -S --needed --noconfirm hyprpolkitagent
