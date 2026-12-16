# The old ~/.config/themes/*-set links and the fastfetch Pepes are gone from the repo:
# copying the files never deletes, so they are removed here.
for n in theme config background font; do
	f="$HOME/.config/themes/$n-set"
	if [[ -L "$f" ]]; then rm -f "$f"; fi
done
rm -f "$HOME"/.config/fastfetch/pepe.py \
	"$HOME"/.config/fastfetch/pepe-*.txt \
	"$HOME"/.config/fastfetch/themed/pepe-*.txt
