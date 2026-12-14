# The white, grafito, flexoki-light, basalt, everforest and lupine themes are gone: copying the files doesn't remove them from an existing
# install. Moved to the backup, not deleted (they may hold your own backgrounds). If one was
# the active theme, install.sh falls back to srcery.
backup="$HOME/.local/state/wasdjy/backup/removed-themes"
for theme in white grafito flexoki-light basalt everforest lupine; do
    if [[ -d "$HOME/.config/themes/$theme" ]]; then
        mkdir -p "$backup"
        mv "$HOME/.config/themes/$theme" "$backup/"
    fi
done
