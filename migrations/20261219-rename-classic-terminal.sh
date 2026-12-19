# Theme terminal-clasico is now classic-terminal and terminal-clasico-oscuro is gone: the old dirs stay in
# ~/.config after copying, and the active theme link and the saved backgrounds point at the old names.
T="$HOME/.config/themes"
S="$HOME/.local/state/theme-backgrounds"
for old in terminal-clasico-oscuro terminal-clasico; do
	[[ "$(readlink "$T/current")" == "$old" ]] && ln -sfn classic-terminal "$T/current"
	[[ -f "$S" ]] && sed -i "/\"$old\"/d" "$S"
	if [[ "$old" == terminal-clasico && -d "$T/$old" ]]; then
		mkdir -p "$T/classic-terminal"
		cp -an "$T/$old/." "$T/classic-terminal/"
	fi
	rm -rf "$T/$old"
done
