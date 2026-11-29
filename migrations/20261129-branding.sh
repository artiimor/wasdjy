# Branding (issue #10): the system is named wasdjy in /etc/os-release (also after upgrades, with a
# pacman hook) and ReGreet uses the desktop's GTK theme, icons and cursor
. "$REPO/lib/wasdjy.sh"
os_release_setup
# ReGreet only if its step was done, and only the [GTK] lines: install.sh customized the rest
# (greeting, clock). Each "key = value" of the repo's [GTK] replaces that key's line
conf=/etc/greetd/regreet.toml
[[ -f "$conf" ]] || exit 0
args=()
while IFS= read -r line; do
	args+=(-e "/^\[GTK\]/,/^\[/s|^${line%% = *} = .*|$line|")
done < <(sed -n '/^\[GTK\]/,/^\[/{/^[a-z_]* = /p}' "$REPO/system/etc/greetd/regreet.toml")
sudo sed -i "${args[@]}" "$conf"
