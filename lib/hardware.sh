# Hardware helpers of install.sh: CachyOS presets, GPU drivers and monitors.
# Sourced by install.sh after lib/packages.sh. They use its helpers (ask, info, warn, pacman_install...)
# and its variables ($BACKUP, $REPO, $YES).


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
	info "monitors.lua generated with: ${!seen[*]}"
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
		info "no CachyOS desktop preset installed"
		return 0
	fi
	info "installed: ${pkgs[*]} (its config may clash with this one)"
	ask "Move its untouched leftovers in ~ to the backup and uninstall it (and its unused dependencies)?" || return 0
	while IFS= read -r f; do
		rel="${f#/etc/skel/}"
		[[ -f "$f" && -f "$HOME/$rel" && ! -L "$HOME/$rel" && ! -e "$REPO/$rel" ]] || continue
		if cmp -s "$f" "$HOME/$rel"; then
			mkdir -p "$(dirname "$BACKUP/$rel")" && mv "$HOME/$rel" "$BACKUP/$rel" && moved+=("~/$rel")
		else
			edited+=("~/$rel")
		fi
	done < <(pacman -Qlq "${pkgs[@]}" | grep '^/etc/skel/.')
	((${#moved[@]})) && info "${#moved[@]} leftovers moved to $BACKUP"
	((${#edited[@]})) && warn "edited by you, left in place: ${edited[*]}"
	# Its dependencies that nothing else uses go too (its shell, e.g. noctalia; -tt: also the ones
	# only optionally required, noctalia-greeter wants noctalia); this desktop's packages are
	# marked explicit first so they stay. Without COLUMNS: pacman would wrap "Depends On" to it even in a pipe
	local deps=() unused=()
	mapfile -t deps < <(env -u COLUMNS LC_ALL=C pacman -Qi "${pkgs[@]}" | sed -n 's/^Depends On *: //p' | tr -s ' ' '\n' | sed 's/[<>=].*//')
	mark_explicit "${DESKTOP[@]}" "${TERMINAL[@]}" "${FONTS[@]}" "${SYSTEM[@]}" "${WASDJY[@]}" "${APPS[@]}"
	if ! sudo pacman -R --noconfirm "${pkgs[@]}"; then
		warn "could not uninstall ${pkgs[*]} (does another package require it?)"
		return 0
	fi
	mapfile -t unused < <(comm -12 <(pacman -Qdttq | sort) <(printf '%s\n' "${deps[@]}" | sort -u))
	if ((${#unused[@]})); then
		info "its dependencies nothing else uses: ${unused[*]}"
		sudo pacman -Rns --noconfirm "${unused[@]}" || warn "could not uninstall ${unused[*]}"
	fi
	return 0
}

# Omarchy brings its own desktop: omarchy-* packages (omarchy-keyring, omarchy-nvim, omarchy-walker...),
# the launcher/bar/notification stack it configures (walker, elephant, waybar, mako, swayosd, swaybg,
# alacritty, its TUIs) and a repo in ~/.local/share/omarchy plus its dotfiles in ~/.config. This desktop
# replaces all of that, so leaving it around means two desktops fighting over ~/.config/hypr and uwsm.
# 1. Uninstalls the omarchy-* packages and the stack this desktop replaces (never anything in our lists)
# 2. Moves its folders (and the old hyprlang *.conf of ~/.config/hypr) to $BACKUP; the ones this repo ships
#    are replaced, with backup, in step 3
# 3. Offers (only when interactive, default no) to uninstall the apps Omarchy installs by default
# What it never touches: /etc (sddm autologin, limine, snapper, the [omarchy] repo in pacman.conf): it only warns
omarchy_cleanup() {
	local p d rel f
	local -a installed pkgs=() apps=() moved=() dirs=() left=()
	local -A ours=()
	local stack=(walker mako waybar swayosd swaybg alacritty impala bluetui wiremix
		xdg-terminal-exec aether tobi-try python-terminaltexteffects cliamp)
	local bloat=(1password-beta 1password-cli kdenlive libreoffice-fresh obs-studio obsidian typora
		signal-desktop xournalpp pinta localsend ttf-ia-writer chromium evince nautilus nautilus-python
		sushi lazydocker dotnet-runtime-9.0 yaru-icon-theme)
	mapfile -t installed < <(pacman -Qq 2>/dev/null)
	for p in "${DESKTOP[@]}" "${TERMINAL[@]}" "${FONTS[@]}" "${SYSTEM[@]}" "${WASDJY[@]}" "${APPS[@]}"; do ours[$p]=1; done
	for p in "${installed[@]}"; do
		[[ -n "${ours[$p]:-}" ]] && continue
		case "$p" in
		omarchy-* | elephant | elephant-*) pkgs+=("$p") ;;
		esac
	done
	for p in "${stack[@]}"; do
		[[ -z "${ours[$p]:-}" ]] && pacman -Qq "$p" &>/dev/null && pkgs+=("$p")
	done
	for p in "${bloat[@]}"; do
		[[ -z "${ours[$p]:-}" ]] && pacman -Qq "$p" &>/dev/null && apps+=("$p")
	done
	for d in .config/omarchy .local/share/omarchy .config/walker .config/elephant .config/waybar .config/mako \
		.config/swayosd .config/alacritty; do
		[[ -e "$HOME/$d" && ! -e "$REPO/$d" ]] && dirs+=("$d")
	done
	if ((!${#pkgs[@]} && !${#dirs[@]})) && [[ ! -d "$HOME/.local/share/omarchy" ]]; then
		info "no Omarchy found"
		return 0
	fi
	info "Omarchy packages: ${pkgs[*]:-none}"
	info "Omarchy folders in ~: ${dirs[*]:-none}"
	ask "Uninstall them and move the folders to the backup?" || return 0
	# The old hyprlang config (hyprland.conf and what it sources) would sit next to our hyprland.lua
	if [[ -f "$REPO/.config/hypr/hyprland.lua" ]]; then
		while IFS= read -r -d '' f; do
			dirs+=("${f#"$HOME"/}")
		done < <(find "$HOME/.config/hypr" -maxdepth 1 -type f -name '*.conf' -print0 2>/dev/null)
	fi
	for d in "${dirs[@]}"; do
		rel="$d"
		mkdir -p "$(dirname "$BACKUP/$rel")" && mv "$HOME/$rel" "$BACKUP/$rel" && moved+=("~/$rel")
	done
	((${#moved[@]})) && info "moved to $BACKUP: ${moved[*]}"
	# This desktop's packages are marked explicit first so removing Omarchy's meta-packages doesn't drag them out
	mark_explicit "${DESKTOP[@]}" "${TERMINAL[@]}" "${FONTS[@]}" "${SYSTEM[@]}" "${WASDJY[@]}" "${APPS[@]}"
	omarchy_remove "${pkgs[@]}"
	if ((${#apps[@]})); then
		info "apps Omarchy installs by default: ${apps[*]}"
		if ((!${YES:-0})); then
			read -rp "    Uninstall these apps too? [y/N] " p
			[[ "$p" =~ ^[sSyY] ]] && omarchy_remove "${apps[@]}"
		else
			info "left alone (--yes never removes apps; run install.sh without it to choose)"
		fi
	fi
	for f in /etc/sddm.conf.d /etc/sddm.conf; do [[ -e "$f" ]] && left+=("$f"); done
	grep -qx '\[omarchy\]' /etc/pacman.conf 2>/dev/null && left+=("the [omarchy] repo in /etc/pacman.conf")
	((${#left[@]})) && warn "left in place, check them by hand: ${left[*]}"
	info "reboot after the install so no Omarchy process is left running"
	return 0
}

# omarchy_remove PKG...: pacman -Rns of all of them; if one blocks the batch (another package needs it), one by one
omarchy_remove() {
	local p
	(($#)) || return 0
	sudo pacman -Rns --noconfirm "$@" && return 0
	warn "pacman refused the batch (something needs one of them): trying one by one"
	for p; do
		sudo pacman -Rns --noconfirm "$p" &>/dev/null || warn "could not uninstall $p"
	done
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
	info "detected:$( ((nvidia)) && printf ' NVIDIA')$( ((intel)) && printf ' Intel')$( ((amd)) && printf ' AMD')"
	((intel)) && pkgs+=(intel-media-driver) # Intel VA-API (mesa already ships AMD's)
	if ((nvidia)); then
		if pacman -Qq nvidia-utils &>/dev/null; then
			info "NVIDIA drivers already installed ($(pacman -Q nvidia-utils))"
		elif command -v chwd >/dev/null; then
			# CachyOS: chwd picks the right driver for the card
			ask "Install the NVIDIA drivers with chwd?" && { sudo chwd -a || warn "chwd failed"; }
		elif ((old)); then
			# Pre-Turing: the open module doesn't work and nvidia-utils blacklists nouveau
			# (no graphics after reboot). Their branch (nvidia-580xx) is only in the AUR: stays on nouveau
			warn "NVIDIA older than RTX 20/GTX 16: staying on nouveau (the open driver doesn't support it)"
			info "proprietary driver for it, from the AUR: nvidia-580xx-dkms nvidia-580xx-utils"
		else
			# Arch: open module with the headers of each installed kernel
			nv=(nvidia-open-dkms nvidia-utils egl-wayland libva-nvidia-driver)
			# only headers that are in the repos: nothing derived from the system goes to AUR
			for k in /usr/lib/modules/*/pkgbase; do
				[[ -r "$k" ]] && pacman -Si "$(<"$k")-headers" &>/dev/null && nv+=("$(<"$k")-headers")
			done
			ask "Install ${nv[*]}?" && { sudo pacman -S --needed --noconfirm "${nv[@]}" || warn "could not install the NVIDIA drivers"; }
		fi
	fi
	((${#pkgs[@]})) && ask "Install ${pkgs[*]}?" && pacman_install "${pkgs[@]}"
	# Without the proprietary driver installed, the variables would break GLX and VA-API (nouveau)
	if ((primary)) && ! pacman -Qq nvidia-utils &>/dev/null; then
		warn "NVIDIA without the proprietary driver: its environment variables are not set"
		primary=0
	fi

	if ((primary)); then
		mkdir -p "${env%/*}"
		[[ -L "$env" ]] && rm -f "$env" # don't write through a symlink (stow...)
		printf '%s\n' "$mark" "export LIBVA_DRIVER_NAME=nvidia" \
			"export __GLX_VENDOR_LIBRARY_NAME=nvidia" "export NVD_BACKEND=direct" >"$env"
		info "NVIDIA variables in ~/.config/uwsm/env.d/gpu"
	else
		((nvidia)) && info "NVIDIA in a hybrid: no global variables (the iGPU draws the desktop)"
		# only deleted if this script generated it
		[[ -f "$env" ]] && head -1 "$env" | grep -qxF "$mark" && rm -f "$env"
	fi
	return 0
}
