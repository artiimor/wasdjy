#!/usr/bin/env bash
# Installs this desktop on a freshly installed CachyOS (or plain Arch Linux).
#
#   git clone https://github.com/artiimor/wasdjy.git ~/.local/share/wasdjy
#   ~/.local/share/wasdjy/install.sh            asks before each step
#   ~/.local/share/wasdjy/install.sh --yes      does everything without asking
#   ~/.local/share/wasdjy/install.sh --update   only steps 3 and 4, without asking (used by wasdjy-update)
#
# The repo lives in ~/.local/share/wasdjy and its bin/ (wasdjy-theme, wasdjy-config...) goes
# in the PATH (uwsm/env, .profile). Cloned somewhere else (e.g. ~/src/wasdjy), step 3 links
# ~/.local/share/wasdjy to it.
#
# Steps (each one can be skipped):
#   0. CachyOS desktop presets (cachyos-hyprland-settings...): their untouched leftovers in ~
#      go to the backup and the package is uninstalled, with its unused dependencies
#   1. Desktop packages: our signed pacman repo [wasdjy] and its wasdjy-desktop metapackage
#      (if that fails, one by one with pacman and the AUR)
#   1b. GPU: missing drivers and NVIDIA variables if it's the primary one (not on hybrids)
#   2. Extra apps (Firefox, Brave, Spotify, Proton...)
#   3. Files: ~/.local/share/wasdjy, pending migrations (bin/wasdjy-migrate), .config (with macshell), .bashrc, webapps, Sur icons -> ~ (whatever gets replaced goes to ~/.local/state/wasdjy/backup/<date>) and bash as shell
#   4. Color theme (wasdjy-theme) and Mac Mode / Normal Mode profile (wasdjy-config)
#   5. Removes GTK/Brave's own window buttons (the title bars are hyprbars, package wasdjy-hyprbars)
#   6. System (sudo): wasdjy name (os-release), greetd + ReGreet, Plymouth "sobrio", keyd (ThinkPad), automatic
#      time zone, more password attempts before lockout (faillock), power profile
#      based on the power source (udev), services
#
# Run it as your user, not as root: it asks for sudo when needed.
# Safe to re-run: pacman uses --needed, whatever is overwritten goes to ~/.local/state/wasdjy/backup
# and monitors.lua, variables.lua, inputs.lua, the user.* files and the chosen theme are kept if they already exist.

set -euo pipefail

REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WASDJY_DIR="$HOME/.local/share/wasdjy"
# Color theme: the one you already have (not lost when re-running the install), otherwise mac-claro-contraste
THEME="$(basename "$(readlink "$HOME/.config/themes/current" 2>/dev/null)" 2>/dev/null)"
[[ -f "$REPO/.config/themes/$THEME/theme.json" ]] || THEME="mac-claro-contraste"
YES=0 UPDATE=0
case "${1:-}" in
--yes | -y) YES=1 ;;
# --update: files, theme and migrations of an existing install, without asking
--update) YES=1 UPDATE=1 ;;
esac

# t (translated messages), step, info, warn, ask, repo_setup and aur_install, from the repo itself
# (~/.local/share/wasdjy may not exist yet)
# shellcheck source=lib/wasdjy.sh
. "$REPO/lib/wasdjy.sh"

# Package lists (DESKTOP, TERMINAL, FONTS, SYSTEM, WASDJY, APPS)
# shellcheck source=lib/packages.sh
. "$REPO/lib/packages.sh"

# ---------------------------------------------------------------- utilities

if [[ $EUID -eq 0 ]]; then
	echo "$(t "Run it as your user, not as root.")" >&2
	exit 1
fi
if ! command -v pacman >/dev/null; then
	echo "$(t "This is for CachyOS/Arch (pacman not found).")" >&2
	exit 1
fi

BACKUP="$HOME/.local/state/wasdjy/backup/$(date +%Y%m%d-%H%M%S)"
ME="$(id -un)"

# Asks for sudo once and keeps it alive (AUR builds can take a while).
# Not with --update: steps 3 and 4 hardly need it
if ((!UPDATE)); then
	sudo -v
	while sleep 60; do sudo -n true; done 2>/dev/null &
	SUDO_KEEPALIVE=$!
	trap 'kill "$SUDO_KEEPALIVE" 2>/dev/null' EXIT
fi

# Backup of a file from /etc (or similar) before overwriting it
backup_sys() {
	local f
	for f; do
		# sudo only for reading: the copy belongs to the user
		# shellcheck disable=SC2024
		[[ -e "$f" ]] && mkdir -p "$BACKUP/system${f%/*}" && sudo cat "$f" >"$BACKUP/system$f"
	done
	return 0
}

# install_sys SRC DST: installs a system file (644), first backing up whatever was there
install_sys() {
	backup_sys "$2"
	sudo install -Dm644 "$1" "$2"
}

regen_initramfs() {
	info "$(t "regenerating the initramfs...")"
	if command -v limine-mkinitcpio >/dev/null; then
		sudo limine-mkinitcpio
	else
		sudo mkinitcpio -P
	fi
}

# mark_explicit PKG...: the installed ones become "explicitly installed", so they don't turn into
# orphans (pacman -Qdtq) when whatever pulled them in as a dependency goes (e.g. a CachyOS preset)
mark_explicit() {
	local inst=()
	(($#)) && mapfile -t inst < <(pacman -Qq "$@" 2>/dev/null)
	((${#inst[@]})) && { sudo pacman -D --asexplicit "${inst[@]}" >/dev/null || true; }
	return 0
}

# Installs with pacman whatever is in the repos; for the rest it warns (e.g. packages
# only in CachyOS on plain Arch) and tries an AUR helper if there is one
pacman_install() {
	local p ok=() missing=()
	for p; do
		if pacman -Si "$p" &>/dev/null || pacman -Qq "$p" &>/dev/null; then ok+=("$p"); else missing+=("$p"); fi
	done
	if ((${#ok[@]})) && ! sudo pacman -S --needed --noconfirm "${ok[@]}"; then
		warn "$(t "pacman failed (a conflict, e.g. pulseaudio or tuned-ppd?). Trying one by one")"
		for p in "${ok[@]}"; do
			sudo pacman -S --needed --noconfirm "$p" &>/dev/null || warn "$(t "could not install %1" "$p")"
		done
	fi
	# --needed skips what's already there, maybe only as a dependency of something else
	mark_explicit "${ok[@]}"
	((${#missing[@]})) && { warn "$(t "not in your repos: %1" "${missing[*]}")"; aur_install "${missing[@]}"; }
	return 0
}

# ~/.local/share/wasdjy -> this repo, if it was cloned somewhere else. A symlink pointing
# elsewhere is replaced; a real folder (another clone) is left alone with a warning
link_repo() {
	[[ "$(realpath "$WASDJY_DIR" 2>/dev/null)" == "$(realpath "$REPO")" ]] && return 0
	if [[ -e "$WASDJY_DIR" && ! -L "$WASDJY_DIR" ]]; then
		warn "$(t "%1 already exists and is not this repo: the wasdjy-* commands will run from there" "$WASDJY_DIR")"
		return 0
	fi
	mkdir -p "${WASDJY_DIR%/*}"
	ln -sfn "$REPO" "$WASDJY_DIR"
	info "$(t "%1 -> %2" "~/.local/share/wasdjy" "$REPO")"
}

# Old names (~/.config/themes/theme-set...), still used by binds or scripts of your own:
# symlinks to bin/wasdjy-*. The old copies (and their themelib.py and i18n/) go to $BACKUP.
# Temporary, while migrating: they will be removed in a future version
OLD_SCRIPTS=(theme config background font contrast)
compat_links() {
	local d="$HOME/.config/themes" n f
	mkdir -p "$d"
	for f in "$d/themelib.py" "$d/i18n"; do
		[[ -e "$f" && ! -L "$f" ]] && mkdir -p "$BACKUP/.config/themes" && mv "$f" "$BACKUP/.config/themes/"
	done
	for n in "${OLD_SCRIPTS[@]}"; do
		f="$d/$n-set"
		[[ -e "$f" && ! -L "$f" ]] && mkdir -p "$BACKUP/.config/themes" && mv "$f" "$BACKUP/.config/themes/"
		ln -sfn "$WASDJY_DIR/bin/wasdjy-$n" "$f"
	done
	return 0
}

# gen_monitors FILE: writes a monitors.lua with one rule per connected screen.
# Outputs come from hyprctl if Hyprland is running, otherwise from /sys/class/drm.
# Scale guessed by resolution (internal eDP/LVDS/DSI panel = laptop); if it doesn't divide
# the resolution exactly, "auto". If nothing is detected the file is left alone (the general rule stays)
gen_monitors() {
	local out="$1" f name mode w h s rules=""
	local -A seen=()
	while read -r name mode; do
		[[ -n "$name" && -z "${seen[$name]:-}" && "$mode" =~ ^([0-9]+)x([0-9]+) ]] || continue
		seen[$name]=1 w=${BASH_REMATCH[1]} h=${BASH_REMATCH[2]} s=1
		if [[ "$name" =~ ^(eDP|LVDS|DSI) ]]; then
			if ((w >= 3200)); then s=2; elif ((w >= 2560)); then s=1.6; fi
		elif ((w >= 3840)); then
			s=1.5
		fi
		awk -v w="$w" -v h="$h" -v s="$s" 'BEGIN { x = w / s; y = h / s; exit !(x == int(x) && y == int(y)) }' || s=auto
		rules+=$'\n'"hl.monitor({ output = \"$name\", mode = \"preferred\", position = \"auto\", scale = \"$s\" })"
	done < <(
		if [[ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]] && command -v jq >/dev/null; then
			hyprctl monitors all -j 2>/dev/null | jq -r '.[] | "\(.name) \(.width)x\(.height)"'
		else
			for f in /sys/class/drm/card*-*/status; do
				[[ "$(cat "$f" 2>/dev/null)" == connected ]] || continue
				f="${f%/status}" name="${f##*/card}"
				echo "${name#*-} $(head -1 "$f/modes" 2>/dev/null)"
			done
		fi
	)
	[[ -n "$rules" ]] || return 0
	cat >"$out" <<-EOF
		-- Monitor wiki https://wiki.hypr.land/Configuring/Basics/Monitors/
		-- Created by install.sh with the screens present at the first install;
		-- from here on it's yours (names: hyprctl monitors all). Scale is a rough guess.

		-- General rule (output "" = any screen, e.g. one plugged in later)
		hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
		$rules
	EOF
	info "$(t "monitors.lua generated with: %1" "${!seen[*]}")"
}

# CachyOS editions bring their own desktop config: cachyos-hyprland-settings, -kde-, -niri-,
# -gnome-settings... (all of them provide cachyos-desktop-settings). They put it in /etc/skel,
# which was copied into your ~ when the user was created (Hyprland, waybar, mako, GTK, Qt,
# Kvantum...), and KDE/GNOME also add an sddm.conf.d and a system dconf database.
# Leftovers in ~ still identical to the /etc/skel copy that this repo doesn't ship go to
# $BACKUP (the ones it ships are replaced, with backup, in step 3); the ones you edited stay,
# with a warning. Then the package is uninstalled, with the dependencies nothing else uses
# (the edition's shell: noctalia, waybar...)
cachyos_presets() {
	local p f rel pkgs=() moved=() edited=()
	local -a all
	mapfile -t all < <(pacman -Qqs '^cachyos-' 2>/dev/null)
	for p in "${all[@]}"; do
		# not grep -q: it would exit early and, with pipefail, pacman's SIGPIPE would hide the match
		LC_ALL=C pacman -Qi "$p" | grep -E '^Provides +:.*\bcachyos-desktop-settings\b' >/dev/null && pkgs+=("$p")
	done
	if ((!${#pkgs[@]})); then
		info "$(t "no CachyOS desktop preset installed")"
		return 0
	fi
	info "$(t "installed: %1 (its config may clash with this one)" "${pkgs[*]}")"
	ask "$(t "Move its untouched leftovers in ~ to the backup and uninstall it (and its unused dependencies)?")" || return 0
	while IFS= read -r f; do
		rel="${f#/etc/skel/}"
		[[ -f "$f" && -f "$HOME/$rel" && ! -L "$HOME/$rel" && ! -e "$REPO/$rel" ]] || continue
		if cmp -s "$f" "$HOME/$rel"; then
			mkdir -p "$(dirname "$BACKUP/$rel")" && mv "$HOME/$rel" "$BACKUP/$rel" && moved+=("~/$rel")
		else
			edited+=("~/$rel")
		fi
	done < <(pacman -Qlq "${pkgs[@]}" | grep '^/etc/skel/.')
	((${#moved[@]})) && info "$(t "%1 leftovers moved to %2" "${#moved[@]}" "$BACKUP")"
	((${#edited[@]})) && warn "$(t "edited by you, left in place: %1" "${edited[*]}")"
	# Its dependencies that nothing else uses go too (its shell, e.g. noctalia; -tt: also the ones
	# only optionally required, noctalia-greeter wants noctalia); this desktop's packages are
	# marked explicit first so they stay. Without COLUMNS: pacman would wrap "Depends On" to it even in a pipe
	local deps=() unused=()
	mapfile -t deps < <(env -u COLUMNS LC_ALL=C pacman -Qi "${pkgs[@]}" | sed -n 's/^Depends On *: //p' | tr -s ' ' '\n' | sed 's/[<>=].*//')
	mark_explicit "${DESKTOP[@]}" "${TERMINAL[@]}" "${FONTS[@]}" "${SYSTEM[@]}" "${WASDJY[@]}" "${APPS[@]}"
	if ! sudo pacman -R --noconfirm "${pkgs[@]}"; then
		warn "$(t "could not uninstall %1 (does another package require it?)" "${pkgs[*]}")"
		return 0
	fi
	mapfile -t unused < <(comm -12 <(pacman -Qdttq | sort) <(printf '%s\n' "${deps[@]}" | sort -u))
	if ((${#unused[@]})); then
		info "$(t "its dependencies nothing else uses: %1" "${unused[*]}")"
		sudo pacman -Rns --noconfirm "${unused[@]}" || warn "$(t "could not uninstall %1" "${unused[*]}")"
	fi
	return 0
}

# GPU: detects GPUs over PCI (class 0x03xx) and offers the missing drivers.
# NVIDIA only gets environment variables if it's the primary one (the only one, or the one the
# firmware used at boot: boot_vga). On a hybrid (iGPU + NVIDIA) forcing them breaks the session.
# The variables go to ~/.config/uwsm/env.d/gpu, regenerated on every run.
gpu_setup() {
	local d nvidia=0 old=0 intel=0 amd=0 primary=0 pkgs=() nv=() k
	local env="$HOME/.config/uwsm/env.d/gpu" mark="# Generado por install.sh: NVIDIA es la gráfica principal"
	for d in /sys/bus/pci/devices/*; do
		[[ -r "$d/class" && "$(<"$d/class")" == 0x03* ]] || continue
		case "$(<"$d/vendor")" in
		0x10de)
			nvidia=1
			[[ "$(cat "$d/boot_vga" 2>/dev/null)" == 1 ]] && primary=1
			# Turing (RTX 20/GTX 16) and newer have device IDs from 0x1e00 on: the only ones the
			# open module supports. Older ones (Pascal, Volta, Maxwell...) need a legacy branch
			(($(<"$d/device") < 0x1e00)) && old=1
			;;
		0x8086) intel=1 ;;
		0x1002) amd=1 ;;
		esac
	done
	((nvidia && !intel && !amd)) && primary=1
	info "$(t "detected:%1" "$( ((nvidia)) && printf ' NVIDIA')$( ((intel)) && printf ' Intel')$( ((amd)) && printf ' AMD')")"
	((intel)) && pkgs+=(intel-media-driver) # Intel VA-API (mesa already ships AMD's)
	if ((nvidia)); then
		if pacman -Qq nvidia-utils &>/dev/null; then
			info "$(t "NVIDIA drivers already installed (%1)" "$(pacman -Q nvidia-utils)")"
		elif command -v chwd >/dev/null; then
			# CachyOS: chwd picks the right driver for the card
			ask "$(t "Install the NVIDIA drivers with chwd?")" && { sudo chwd -a || warn "$(t "%1 failed" chwd)"; }
		elif ((old)); then
			# Pre-Turing: the open module doesn't work and nvidia-utils blacklists nouveau
			# (no graphics after reboot). Their branch (nvidia-580xx) is only in the AUR: stays on nouveau
			warn "$(t "NVIDIA older than RTX 20/GTX 16: staying on nouveau (the open driver doesn't support it)")"
			info "$(t "proprietary driver for it, from the AUR: %1" "nvidia-580xx-dkms nvidia-580xx-utils")"
		else
			# Arch: open module with the headers of each installed kernel
			nv=(nvidia-open-dkms nvidia-utils egl-wayland libva-nvidia-driver)
			# only headers that are in the repos: nothing derived from the system goes to AUR
			for k in /usr/lib/modules/*/pkgbase; do
				[[ -r "$k" ]] && pacman -Si "$(<"$k")-headers" &>/dev/null && nv+=("$(<"$k")-headers")
			done
			ask "$(t "Install %1?" "${nv[*]}")" && { sudo pacman -S --needed --noconfirm "${nv[@]}" || warn "$(t "could not install the NVIDIA drivers")"; }
		fi
	fi
	((${#pkgs[@]})) && ask "$(t "Install %1?" "${pkgs[*]}")" && pacman_install "${pkgs[@]}"
	# Without the proprietary driver installed, the variables would break GLX and VA-API (nouveau)
	if ((primary)) && ! pacman -Qq nvidia-utils &>/dev/null; then
		warn "$(t "NVIDIA without the proprietary driver: its environment variables are not set")"
		primary=0
	fi

	if ((primary)); then
		mkdir -p "${env%/*}"
		[[ -L "$env" ]] && rm -f "$env" # don't write through a symlink (stow...)
		printf '%s\n' "$mark" "export LIBVA_DRIVER_NAME=nvidia" \
			"export __GLX_VENDOR_LIBRARY_NAME=nvidia" "export NVD_BACKEND=direct" >"$env"
		info "$(t "NVIDIA variables in %1" "~/.config/uwsm/env.d/gpu")"
	else
		((nvidia)) && info "$(t "NVIDIA in a hybrid: no global variables (the iGPU draws the desktop)")"
		# only deleted if this script generated it
		[[ -f "$env" ]] && head -1 "$env" | grep -qxF "$mark" && rm -f "$env"
	fi
	return 0
}

# Steps 1, 1b and 2 (packages): not with --update (wasdjy-update runs pacman -Syu itself)
if ((!UPDATE)); then

	# ---------------------------------------------------------------- 0. CachyOS presets

	step "$(t "0. CachyOS desktop presets")"
	cachyos_presets

	# ---------------------------------------------------------------- 1. packages

	step "$(t "1. Desktop packages")"
	info "$(t "%1 desktop, %2 terminal, %3 fonts, %4 login/boot, wasdjy repo: %5" "${#DESKTOP[@]}" "${#TERMINAL[@]}" "${#FONTS[@]}" "${#SYSTEM[@]}" "${WASDJY[*]}")"
	if ask "$(t "Install the packages?")" && ! { repo_setup && sudo pacman -Syu --needed --noconfirm wasdjy-desktop; }; then
		# Without the repo: whatever is in yours, the rest from AUR (our own wasdjy-* exist only in the repo)
		warn "$(t "could not install %1: installing the packages one by one" wasdjy-desktop)"
		sudo pacman -Syu --noconfirm || warn "$(t "could not update the system, continuing")"
		mirrors=()
		for p in "${WASDJY[@]}"; do [[ "$p" == wasdjy-* ]] || mirrors+=("$p"); done
		pacman_install "${DESKTOP[@]}" "${TERMINAL[@]}" "${FONTS[@]}" "${SYSTEM[@]}" "${mirrors[@]}"
	fi

	step "$(t "1b. Graphics (GPU)")"
	gpu_setup

	# ---------------------------------------------------------------- 2. apps

	step "$(t "2. Extra apps")"
	info "${APPS[*]}"
	if ask "$(t "Install the apps?")"; then
		pacman_install "${APPS[@]}"
	fi

fi

# ---------------------------------------------------------------- 3. files

step "$(t "3. Configuration files")"
info "$(t "%1 -> ~/.config, .bashrc, .bash_profile, .profile, webapps, Sur icons" "$REPO/.config")"
info "$(t "%1 -> %2 (wasdjy-* commands)" "$REPO" "~/.local/share/wasdjy")"
info "$(t "whatever gets overwritten is saved in %1" "$BACKUP")"
if ask "$(t "Copy them?")"; then
	command -v rsync >/dev/null || sudo pacman -S --needed --noconfirm rsync
	link_repo
	# monitors.lua: if it doesn't exist yet (first install) it is generated with the detected screens
	mon="$HOME/.config/hypr/config/monitors.lua"
	[[ -e "$mon" ]] && mon=""
	# Migrations (migrations/, see bin/wasdjy-migrate), before copying the new files: a fresh
	# install is already up to date (all marked as applied); an existing one runs the pending ones
	if [[ -n "$mon" ]]; then
		"$REPO/bin/wasdjy-migrate" --mark-all
	elif ! "$REPO/bin/wasdjy-migrate"; then
		again="$0"
		((UPDATE)) && again=wasdjy-update
		warn "$(t "stopping: fix the migration and run %1 again" "$again")"
		exit 1
	fi
	copy_tree "$REPO/.config" "$HOME/.config"
	# The bar is its own repo: cloned/updated and merged into ~/.config/quickshell
	"$REPO/bin/wasdjy-bar-sync" || warn "$(t "could not get wasdjy-bar (no network?): the bar will be missing")"
	[[ -z "$mon" ]] || gen_monitors "$mon"
	copy_tree "$REPO/.local/share/applications" "$HOME/.local/share/applications"
	copy_tree "$REPO/.local/share/icons" "$HOME/.local/share/icons"
	# Icon cache: without it, every GTK app walks all its directories at start-up
	if command -v gtk-update-icon-cache >/dev/null; then
		for d in "$REPO"/.local/share/icons/*/; do
			gtk-update-icon-cache -q -f -t "$HOME/.local/share/icons/$(basename "$d")" || true
		done
	fi
	# -c: like copy_tree, but a backup is only kept if the content changes (not the date)
	rsync -ac --backup --backup-dir="$BACKUP" "$REPO"/{.bashrc,.bash_profile,.profile} "$HOME/"
	fix_home
	compat_links
	chmod +x "$REPO/bin/"* "$HOME/.config/quickshell/scripts/"* 2>/dev/null || true
	# Cursor: the black macOS arrow (package wasdjy-cursor); without it, Adwaita.
	# ~/.icons/default is for X11 apps
	cursor=macOS
	if [[ ! -d /usr/share/icons/macOS ]]; then
		cursor=Adwaita
		warn "$(t "the macOS cursor (%1) is not installed; using Adwaita" wasdjy-cursor)"
		sed -i 's/^gtk-cursor-theme-name=macOS/gtk-cursor-theme-name=Adwaita/' \
			"$HOME/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-4.0/settings.ini"
		# hypr/config/environment.lua reads uwsm/env: changing it here is enough
		sed -i 's/^export XCURSOR_THEME="macOS".*/export XCURSOR_THEME="Adwaita"/' "$HOME/.config/uwsm/env"
	fi
	mkdir -p "$HOME/.icons/default"
	printf '[Icon Theme]\nName=Default\nInherits=%s\n' "$cursor" >"$HOME/.icons/default/index.theme"
	gsettings set org.gnome.desktop.interface cursor-theme "$cursor" 2>/dev/null || true
	xdg-user-dirs-update 2>/dev/null || true
	[[ -d "$BACKUP" ]] && info "$(t "backups of the previous files in %1" "$BACKUP")"
fi

# CachyOS sets fish as the default shell; this repo's config is for bash (.bashrc)
if ((!UPDATE)) && [[ "$(getent passwd "$ME" | cut -d: -f7)" != */bash ]] && ask "$(t "Use bash as your shell (instead of fish)?")"; then
	sudo chsh -s /bin/bash "$ME"
	info "$(t "shell changed to bash: takes effect on your next login")"
fi

# ---------------------------------------------------------------- 4. theme

step "$(t "4. Color theme")"
# From the repo itself: the PATH doesn't have bin/ until the next login
if [[ -d "$HOME/.config/themes" ]] && ask "$(t "Apply the %1 theme?" "$THEME")"; then
	"$REPO/bin/wasdjy-theme" "$THEME" || warn "$(t "%1 failed; run it again inside Hyprland" wasdjy-theme)"
fi
# Desktop profile (Super+Shift+T): the one you already had; on a fresh install, "mac".
# Adjusts GTK/Qt icons and qt6ct to that profile (the repo ships them as in "mac")
if [[ -d "$HOME/.config/themes" ]]; then
	"$REPO/bin/wasdjy-config" --reapply || warn "$(t "%1 failed; run it again inside Hyprland" wasdjy-config)"
fi

# --update ends here: the window buttons and the system parts aren't touched
((UPDATE)) && exit 0

# ---------------------------------------------------------------- 5. window buttons

step "$(t "5. Title bars (patched hyprbars)")"
# The close/minimize/maximize buttons come from hyprbars (macOS style):
# the ones drawn by the apps themselves are removed so they don't show twice
if ask "$(t "Remove the window buttons drawn by GTK and Brave (keeping only the hyprbars ones)?")"; then
	# GTK 4 / libadwaita reads it from here; GTK 3 from gtk-3.0/settings.ini (step 3)
	gsettings set org.gnome.desktop.wm.preferences button-layout 'appmenu:' 2>/dev/null || true
	# Brave: "Use system title bar and borders" (brave://settings/appearance).
	# With Brave open the change is lost when it closes, so it's only touched when closed
	prefs="$HOME/.config/BraveSoftware/Brave-Browser/Default/Preferences"
	if pgrep -x brave >/dev/null; then
		warn "$(t "Brave is open: close it and repeat this step, or enable it in brave://settings/appearance")"
	elif [[ -f "$prefs" ]]; then
		python3 - "$prefs" <<-'EOF'
			import json, sys
			p = sys.argv[1]
			import os
			with open(p) as f:
				d = json.load(f)
			d.setdefault("browser", {})["custom_chrome_frame"] = False
			with open(p + ".tmp", "w") as f:
				json.dump(d, f, separators=(",", ":"))
			os.replace(p + ".tmp", p)
		EOF
		info "$(t "Brave will use the system title bar")"
	else
		info "$(t "Brave has no profile yet: open it once and repeat this step")"
	fi
fi

# ---------------------------------------------------------------- 6. system

step "$(t "6. System (sudo)")"
S="$REPO/system"

# /etc/os-release: "wasdjy (based on CachyOS)", keeping the base's ID (see system/usr/lib/wasdjy/os-release)
if ask "$(t "Identify the system as wasdjy (/etc/os-release)?")"; then
	backup_sys /etc/os-release
	os_release_setup || warn "$(t "could not write %1" /etc/os-release)"
fi

if ask "$(t "Log in with greetd + ReGreet (replaces SDDM or whatever login manager you have)?")"; then
	for f in config.toml regreet.toml regreet.css environments; do
		install_sys "$S/etc/greetd/$f" "/etc/greetd/$f"
	done
	sudo install -Dm644 "$S/usr/share/backgrounds/greeter.jpg" /usr/share/backgrounds/greeter.jpg
	# Greeting: the hostname. Clock language: the system date locale (localectl: LC_TIME
	# or, if not set, LANG) without ".UTF-8", e.g. "es_ES", and its format translated to that language
	loc="$(localectl status 2>/dev/null | grep -oP '\b(LC_TIME|LANG)=\S+' | sort -r | head -1)" || true
	loc="${loc#*=}"
	loc="${loc:-${LC_TIME:-${LANG:-}}}"
	loc="${loc%%[.@]*}"
	[[ "$loc" =~ ^[a-z]{2,3}_[A-Z]{2}$ ]] || loc=en_US
	clock="$(LC_ALL="" LC_MESSAGES="" LANG="$loc" t "%A, %B %d  ·  %H:%M" 2>/dev/null)"
	sudo sed -i -e "s|^greeting_msg = .*|greeting_msg = \"$(cat /etc/hostname 2>/dev/null || uname -n)\"|" \
		-e "s|^format = .*|format = \"$clock\"|" -e "s|^locale = .*|locale = \"$loc\"|" /etc/greetd/regreet.toml
	# Whatever login manager is active is disabled so greetd takes display-manager.service
	cur="$(basename "$(readlink /etc/systemd/system/display-manager.service 2>/dev/null)" .service)"
	if [[ -n "$cur" && "$cur" != greetd ]]; then
		sudo systemctl disable "$cur" || warn "$(t "could not disable %1" "$cur")"
	fi
	sudo systemctl enable greetd || warn "$(t "could not enable greetd: check display-manager.service")"
	# Greeter of the CachyOS Hyprland edition, unused now that greetd runs ReGreet
	if pacman -Qq noctalia-greeter &>/dev/null; then
		sudo pacman -Rns --noconfirm noctalia-greeter || warn "$(t "could not uninstall %1" noctalia-greeter)"
	fi
fi

if ask "$(t "Plymouth boot theme \"sobrio\" (neutral grey)?")"; then
	# canalla: the old theme, copied by hand
	sudo rm -rf /usr/share/plymouth/themes/canalla
	if sudo pacman -S --needed --noconfirm wasdjy-plymouth; then
		sudo plymouth-set-default-theme sobrio
		grep -qw plymouth /etc/mkinitcpio.conf 2>/dev/null ||
			warn "$(t "the plymouth hook is missing from /etc/mkinitcpio.conf (and 'splash' from the kernel command line): without them it won't show")"
		regen_initramfs
	else
		warn "$(t "could not install %1" wasdjy-plymouth)"
	fi
fi

# Limine: logo as wallpaper and own branding, in a block of limine.conf delimited by markers
# (re-runnable). The entries are left alone: limine-entry-tool only touches those.
if command -v limine &>/dev/null && ask "$(t "Limine boot menu with the wasdjy logo?")"; then
	ESP="$(sed -n 's/^ESP_PATH="\(.*\)"/\1/p' /etc/default/limine 2>/dev/null | tail -1)"
	ESP="${ESP:-/boot}"
	if sudo test -f "$ESP/limine.conf"; then
		backup_sys "$ESP/limine.conf"
		sudo install -Dm644 "$S/usr/share/backgrounds/limine.png" "$ESP/wasdjy.png"
		tmp="$(mktemp)"
		sudo sed '/^# wasdjy begin$/,/^# wasdjy end$/d' "$ESP/limine.conf" >"$tmp"
		{
			printf '# wasdjy begin\nwallpaper: boot():/wasdjy.png\nwallpaper_style: centered\nbackdrop: 000000\n'
			printf 'interface_branding: wasdjy\ninterface_branding_color: 6\n# wasdjy end\n'
			cat "$tmp"
		} | sudo tee "$ESP/limine.conf" >/dev/null
		rm -f "$tmp"
	else
		warn "$(t "could not find %1" "$ESP/limine.conf")"
	fi
fi

# keyd: thinkpad.conf is for the ThinkPad internal keyboard. Detected via DMI: on a
# ThinkPad the default answer is yes; on other machines it's no (also with --yes).
# hypr/config/keyd.lua only changes keyd if /etc/keyd/thinkpad.conf exists.
KEYD_Q="$(t "Laptop keyboard with keyd: swap Alt and Super, and CapsLock as Control (made for ThinkPad)?")"
KEYD=0
if grep -qsi thinkpad /sys/class/dmi/id/product_version /sys/class/dmi/id/product_family; then
	info "$(t "ThinkPad detected")"
	ask "$KEYD_Q" && KEYD=1
elif ((!YES)); then
	read -rp "    $(t "%1 (this doesn't look like a ThinkPad) [y/N]" "$KEYD_Q") " r || r=""
	[[ "$r" =~ ^[sSyY] ]] && KEYD=1
else
	info "$(t "this doesn't look like a ThinkPad: skipping keyd")"
fi
if ((KEYD)); then
	install_sys "$S/etc/keyd/thinkpad.conf" /etc/keyd/thinkpad.conf
	sudo systemctl enable --now keyd
	# hypr/config/keyd.lua changes the map with "keyd bind": the keyd group is required
	if getent group keyd >/dev/null && ! id -nG "$ME" | grep -qw keyd; then
		sudo usermod -aG keyd "$ME"
		info "$(t "added to the keyd group: takes effect on your next login")"
	fi
fi

# When connecting to a network, NetworkManager sets the location's time zone (see the script header)
info "$(t "automatic time zone: sends your public IP to ipinfo.io when you connect (not over VPN)")"
if ask "$(t "Automatic time zone based on the network?")"; then
	backup_sys /etc/NetworkManager/dispatcher.d/90-timezone
	# NetworkManager only runs root scripts nobody else can write
	sudo install -Dm755 "$S/etc/NetworkManager/dispatcher.d/90-timezone" /etc/NetworkManager/dispatcher.d/90-timezone
	# On Arch the service that runs those scripts isn't enabled by default
	sudo systemctl enable NetworkManager-dispatcher.service
fi

# faillock: 10 failures in a row lock the account for 10 min (default 3); affects sudo and the lock screen
if ask "$(t "Allow 10 password attempts before locking the account (instead of 3)?")"; then
	install_sys "$S/etc/security/faillock.conf" /etc/security/faillock.conf
fi

# Automatic power profile: power-saver on battery, balanced when plugged in (laptops only)
if grep -qsx Battery /sys/class/power_supply/*/type &&
	ask "$(t "Power saver profile on battery and balanced when plugged in?")"; then
	install_sys "$S/etc/udev/rules.d/90-power-profile.rules" /etc/udev/rules.d/90-power-profile.rules
	# Fails without a running udev (the ISO installer runs this in a chroot): the rule applies on boot anyway
	sudo udevadm control --reload 2>/dev/null || true
fi

# Less RAM: huge pages only on request and a smaller GPU page pool (see the file headers).
# The ttm module loads from the initramfs, so its option needs a new one (applies on reboot)
if ask "$(t "Reduce RAM use (huge pages on request, smaller GPU page pool)?")"; then
	install_sys "$S/etc/tmpfiles.d/wasdjy-memory.conf" /etc/tmpfiles.d/wasdjy-memory.conf
	# Read-only /sys in a chroot (the ISO installer): it applies on boot anyway
	sudo systemd-tmpfiles --create /etc/tmpfiles.d/wasdjy-memory.conf 2>/dev/null || true
	install_sys "$S/etc/modprobe.d/wasdjy-ttm.conf" /etc/modprobe.d/wasdjy-ttm.conf
	regen_initramfs
fi

if ask "$(t "Enable services (NetworkManager, bluetooth, power-profiles-daemon)?")"; then
	sudo systemctl enable --now NetworkManager bluetooth power-profiles-daemon
fi

# ---------------------------------------------------------------- end

step "$(t "Done")"
[[ -d "$BACKUP" ]] && info "$(t "backups of what was overwritten (including /etc) in %1" "$BACKUP")"
info "$(t "Reboot and log into the Hyprland (uwsm) session.")"
info "$(t "Things you will probably want to change:")"
info "$(t "  ~/.config/hypr/config/monitors.lua and variables.lua  monitors and default apps")"
info "$(t "  ~/.config/hypr/config/inputs.lua                      keyboard layout")"
info "$(t "  Super+T                                               change theme")"
