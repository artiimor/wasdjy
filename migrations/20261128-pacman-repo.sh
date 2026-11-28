# Our pacman repo [wasdjy] (issue #9): the wasdjy-desktop metapackage and the packages that replace
# what install.sh used to download or build by hand (macOS cursor, hyprbars, Plymouth theme)
. "$REPO/lib/wasdjy.sh"
repo_setup || exit 1
# sobrio was copied by hand (files no package owns): wasdjy-plymouth takes them over
sudo pacman -Syu --needed --noconfirm --overwrite '/usr/share/plymouth/themes/sobrio/*' wasdjy-desktop
# The user copies, now in /usr from the packages (desktopmode.lua loads the packaged hyprbars first)
# The old build is loaded in Hyprland: unload it, or the next reload loads the packaged one next to it
hyprctl plugin unload "$HOME/.local/lib/hyprland/hyprbars.so" &>/dev/null || true
rm -rf "$HOME/.local/lib/hyprland/hyprbars.so" "$HOME/.local/share/icons/macOS"
