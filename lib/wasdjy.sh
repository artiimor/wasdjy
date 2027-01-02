# Helpers shared by the bash scripts (install.sh and the bash bin/wasdjy-*).
# Sourced with its absolute path: . "$REPO/lib/wasdjy.sh"

bold=$'\e[1m' dim=$'\e[2m' accent=$'\e[35m' red=$'\e[31m' reset=$'\e[0m'

step() { printf '\n%s==>%s %s%s%s\n' "$accent" "$reset" "$bold" "$*" "$reset"; }
info() { printf '    %s%s%s\n' "$dim" "$*" "$reset"; }
warn() { printf '    %s!%s %s\n' "$red" "$reset" "$*"; }

# ask "question" -> 0 if yes (Enter = yes). YES=1 (--yes) answers yes without asking
ask() {
	((${YES:-0})) && return 0
	local r
	read -rp "    $1 [Y/n] " r
	[[ -z "$r" || "$r" =~ ^[sSyY] ]]
}

# Config files edited by hand (relative to ~/.config): if they already exist they aren't
# overwritten on re-runs (install.sh, wasdjy-refresh without --all)
KEEP=(hypr/config/monitors.lua hypr/config/variables.lua hypr/config/inputs.lua themes/current
	hypr/config/user.lua hypr/binds.txt ghostty/user.ghostty nvim/lua/user.lua)

# copy_tree SRC DST [ENTRY]: copies SRC -> DST (only SRC/ENTRY, a file or folder, if given),
# without the KEEP files that already exist in DST; whatever is overwritten is saved in
# $BACKUP with the same path
copy_tree() {
	local src="$1" dst="$2" rel="${2#"$HOME"/}" k excl=()
	mkdir -p "$dst"
	for k in "${KEEP[@]}"; do
		[[ -e "$dst/$k" || -L "$dst/$k" ]] && excl+=(--exclude "/$k")
	done
	[[ -n "${3:-}" ]] && excl+=(--include "/$3" --include "/$3/**" --exclude "*")
	rsync -a --backup --backup-dir="$BACKUP/$rel" "${excl[@]}" "$src/" "$dst/"
}

# The few files that need an absolute path contain @HOME@: it is replaced with your $HOME.
# Only the ones shipped by the repo ($REPO) are touched, nothing else in ~/.config
fix_home() {
	local f home="${HOME//&/\\&}"
	while IFS= read -rd '' f; do
		[[ -f "$HOME/$f" ]] && sed -i "s|@HOME@|$home|g" "$HOME/$f"
	done < <(cd "$REPO" && grep -rlIZ '@HOME@' .config .local 2>/dev/null)
	return 0
}

# aur_install PKG...: builds from AUR the ones not installed yet, with paru or yay if there is one,
# otherwise git clone + makepkg. A failure only warns (install.sh, wasdjy-doctor)
aur_install() {
	local pkg dir
	for pkg in "$@"; do
		if pacman -Qq "$pkg" &>/dev/null; then
			info "$pkg is already installed"
			continue
		fi
		if command -v paru >/dev/null; then
			paru -S --needed --noconfirm "$pkg" || warn "AUR: $pkg failed, continuing"
		elif command -v yay >/dev/null; then
			yay -S --needed --noconfirm "$pkg" || warn "AUR: $pkg failed, continuing"
		else
			dir="$(mktemp -d)"
			{ git clone --depth 1 "https://aur.archlinux.org/$pkg.git" "$dir/$pkg" &&
				(cd "$dir/$pkg" && makepkg -si --needed --noconfirm); } || warn "AUR: $pkg failed, continuing"
			rm -rf "$dir"
		fi
	done
	return 0
}

# Our signed pacman repo [wasdjy]: the packages of pkg/ (wasdjy-desktop,
# wasdjy-plymouth...), built by CI into the "repo" release
# (not grep -q: with pipefail, pacman-conf's SIGPIPE would hide the match)
repo_configured() { pacman-conf --repo-list 2>/dev/null | grep -x wasdjy >/dev/null; }

# repo_setup: trusts pkg/wasdjy.gpg and appends [wasdjy] to /etc/pacman.conf. Nothing if it's
# already there; non-zero (with a warning) if it fails (install.sh, wasdjy-doctor, migrations)
repo_setup() {
	local key="$REPO/pkg/wasdjy.gpg" fpr tmp url=https://github.com/artiimor/wasdjy/releases/download/repo
	repo_configured && return 0
	# Not published yet (or offline): adding it would make every pacman -Sy fail
	curl -fsIL --connect-timeout 10 -o /dev/null "$url/wasdjy.db" || {
		warn "the wasdjy repo is not reachable: $url"
		return 1
	}
	# Its fingerprint, with a throwaway homedir (gpg would create ~/.gnupg)
	tmp="$(mktemp -d)"
	fpr="$(gpg --homedir "$tmp" --show-keys --with-colons "$key" 2>/dev/null | awk -F: '/^fpr/{print $10; exit}')"
	rm -rf "$tmp"
	if [[ -n "$fpr" ]] && sudo pacman-key --add "$key" && sudo pacman-key --lsign-key "$fpr" &&
		printf '\n[wasdjy]\nServer = %s\n' "$url" |
		sudo tee -a /etc/pacman.conf >/dev/null; then
		info "wasdjy repo added to /etc/pacman.conf"
		return 0
	fi
	warn "could not set up the wasdjy repo (key $key)"
	return 1
}

# os_release_setup: names the system wasdjy in /etc/os-release ("wasdjy (based on CachyOS)") and
# installs the pacman hook that does it again after upgrades (install.sh step 6, migrations)
os_release_setup() {
	local s="$REPO/system" gen=/usr/lib/wasdjy/os-release hook=/etc/pacman.d/hooks/wasdjy-os-release.hook
	sudo install -Dm755 "$s$gen" "$gen" && sudo install -Dm644 "$s$hook" "$hook" && sudo "$gen"
}

# The official hyprbars (hyprwm/hyprland-plugins), built by hyprpm for the installed Hyprland
HYPRBARS_SO="/var/cache/hyprpm/$(id -un)/hyprland-plugins/hyprbars.so"

# hyprbars_ready: built for the installed Hyprland (the hash hyprpm saved) and enabled
hyprbars_ready() {
	local abi
	abi="$(Hyprland --version-json | python3 -c 'import json, sys; print(json.load(sys.stdin)["abiHash"])')"
	[[ -n "$abi" && -f "$HYPRBARS_SO" ]] && grep -qF "$abi" "${HYPRBARS_SO%/*/*}/state.toml" &&
		hyprpm list | grep -A1 'Plugin hyprbars' | grep 'enabled:.*true' >/dev/null
}

# hyprbars_setup: installs hyprpm and builds and enables hyprbars; after a Hyprland upgrade it
# rebuilds it (install.sh, wasdjy-update, migrations). The first time it needs a running Hyprland
# of the installed version (hyprpm add asks it), so not in the ISO installer or a TTY
hyprbars_setup() {
	local added=0
	command -v hyprpm >/dev/null || sudo pacman -S --needed --noconfirm hyprpm base-devel git || return 1
	# hyprpm asks for the sudo password even with nothing to do
	hyprbars_ready && return 0
	hyprpm list | grep hyprland-plugins >/dev/null && added=1
	((added)) || [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] || return 1
	# hyprpm installs the headers with sudo and swallows its error ("Headers missing"):
	# ask for the password now, with a terminal, so that sudo works inside it
	sudo -v || { warn "hyprpm needs sudo to install Hyprland's headers"; return 1; }
	# Its exit code also fails when it only can't load the plugin: hyprbars_ready decides.
	# A failed header install leaves a stale cache: purge it and try once more
	if ! hyprpm -v update; then
		warn "hyprpm update failed, purging its cache and retrying"
		hyprpm purge-cache
		hyprpm -v update || true
	fi
	# Its "Are you sure?" takes the default (yes) with no input
	((added)) || hyprpm add https://github.com/hyprwm/hyprland-plugins </dev/null || true
	hyprpm enable hyprbars || true
	hyprbars_ready
}

# Maximize and close in the header of GTK apps and Brave. GTK 4 reads the layout from here,
# GTK 3 from gtk-3.0/settings.ini
#
#   GTK: button layout = maximize, close
#   IF Brave is open          -> only warn (it would overwrite the change on exit)
#   ELSE IF it has a profile  -> own title bar + GTK theme
window_buttons_setup() {
	gsettings set org.gnome.desktop.wm.preferences button-layout 'appmenu:maximize,close' 2>/dev/null || true
	# Brave: its own title bar with the GTK theme. With Brave open the change is lost when it closes
	local prefs="$HOME/.config/BraveSoftware/Brave-Browser/Default/Preferences"
	if pgrep -x brave >/dev/null; then
		warn "Brave is open: in brave://settings/appearance turn off the system title bar and use the GTK theme"
	elif [[ -f "$prefs" ]]; then
		python3 - "$prefs" <<-'EOF'
			import json, os, sys
			p = sys.argv[1]
			with open(p) as f:
				d = json.load(f)
			d.setdefault("browser", {})["custom_chrome_frame"] = True
			d.setdefault("extensions", {}).setdefault("theme", {})["system_theme"] = 1
			with open(p + ".tmp", "w") as f:
				json.dump(d, f, separators=(",", ":"))
			os.replace(p + ".tmp", p)
		EOF
		info "Brave will draw its own title bar with the GTK theme"
	fi
}
