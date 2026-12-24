# Theme matte-black is now hell-black: the old dir stays in ~/.config after copying, and the
# active theme link and the saved backgrounds point at the old name.
T="$HOME/.config/themes"
S="$HOME/.local/state/theme-backgrounds"
[[ "$(readlink "$T/current")" == matte-black ]] && ln -sfn hell-black "$T/current"
[[ -f "$S" ]] && sed -i 's/matte-black/hell-black/g' "$S"
if [[ -d "$T/matte-black" ]]; then
	mkdir -p "$T/hell-black"
	cp -an "$T/matte-black/." "$T/hell-black/"
	rm -rf "$T/matte-black"
fi
