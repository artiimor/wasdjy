# Package lists, shared by install.sh (steps 1 and 2) and bin/wasdjy-doctor.
# Sourced with its absolute path: . "$REPO/lib/packages.sh"
# shellcheck disable=SC2034 # used by whoever sources it

# Desktop: Hyprland + Quickshell and what the binds and the bar use
# (fd, libqalculate and python-gobject: macshell's Spotlight and clipboard)
DESKTOP=(
	hyprland quickshell uwsm xdg-desktop-portal-hyprland
	hypridle hyprlock hyprsunset hyprshot hyprpicker grim slurp
	cliphist wl-clipboard brightnessctl playerctl ddcutil
	pipewire-pulse wireplumber pavucontrol power-profiles-daemon upower
	networkmanager networkmanager-dmenu bluez bluez-utils
	gnome-keyring seahorse libnotify xdg-user-dirs unicode-emoji
	dolphin kde-cli-tools ffmpegthumbs ffmpegthumbnailer qview gnome-calculator gnome-text-editor swash
	qt6ct breeze nwg-look adw-gtk-theme papirus-icon-theme
	fd libqalculate python-gobject
)
# Terminal, shell and Neovim
TERMINAL=(
	ghostty starship btop fastfetch bash-completion fzf eza bat
	neovim lazygit ripgrep tree-sitter-cli nodejs npm micro
	python python-defusedxml git base-devel rsync
)
FONTS=(
	ttf-jetbrains-mono-nerd otf-geist-mono-nerd inter-font cantarell-fonts
	# More monospace Nerd Fonts for wasdjy-font (Super+T, Font)
	ttf-firacode-nerd ttf-hack-nerd ttf-cascadia-code-nerd ttf-sourcecodepro-nerd
	ttf-ubuntu-mono-nerd otf-commit-mono-nerd ttf-mononoki-nerd ttf-ibmplex-mono-nerd
	ttf-0xproto-nerd ttf-martian-mono-nerd ttf-roboto-mono-nerd
	noto-fonts noto-fonts-emoji noto-fonts-cjk
)
# Login and boot
SYSTEM=(greetd greetd-regreet cage plymouth keyd)
# Not in the repos: built from AUR
# whitesur-icon-theme: base of the Mac Mode Sur icons
AUR=(bzmenu whitesur-icon-theme)
# Opcionales
APPS=(firefox brave-bin spotify-launcher discord proton-pass proton-vpn-gtk-app claude-code github-cli)
