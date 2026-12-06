# Installation in detail

This page covers the requirements, what [`install.sh`](../install.sh) does step by step, a manual install and how
to revert it. The short version is in the [README](../README.md#install).

## Requirements

- **CachyOS or Arch Linux** (the installer needs `pacman`; it refuses to run without it). On plain Arch, the optional apps
  CachyOS ships prebuilt (`brave-bin`, `proton-pass`, `claude-code`) come from the AUR (with `makepkg` if there's no
  `paru`/`yay`), so the first install takes longer. Plymouth also needs the `plymouth` hook and `splash` on the kernel
  command line (the installer warns if they're missing).
- **Hyprland 0.57 or newer** (the config is Lua, which older versions don't support).
- A normal user with `sudo`. Don't run the installer as root (it refuses).
- Internet access for the packages. The installer adds the **wasdjy pacman repo** to `/etc/pacman.conf` (signed with
  [`pkg/wasdjy.gpg`](../pkg/wasdjy.gpg), served from this repo's GitHub releases) and installs the `wasdjy-desktop`
  metapackage, which pulls in the whole desktop plus our own packages (`wasdjy-hyprbars`, `wasdjy-cursor`,
  `wasdjy-plymouth`) and prebuilt AUR ones (`bzmenu`, `whitesur-icon-theme`…). Nothing is downloaded or built by hand.

When it finishes, reboot and pick the **Hyprland (uwsm-managed)** session. The repo stays in `~/.local/share/wasdjy`
(like Omarchy): its `bin/` holds the `wasdjy-*` commands and is added to the `PATH` by `~/.config/uwsm/env` (Hyprland
session) and `~/.profile` (TTY/ssh). Cloned somewhere else, the installer links `~/.local/share/wasdjy` to your clone.

After installing, log in: the first-run wizard ([Welcome and languages](welcome-languages.md)) opens by itself,
Super+/ shows the [keybindings](keybindings.md) and [`wasdjy-update`](maintenance.md#updating) keeps it up to date.

```sh
~/.local/share/wasdjy/install.sh            # asks before each step (Enter = yes)
~/.local/share/wasdjy/install.sh --yes      # does everything without asking (-y also works)
~/.local/share/wasdjy/install.sh --update   # only steps 3 and 4, without asking (what wasdjy-update runs)
```

## What `install.sh` does

| Step | What happens |
|---|---|
| **0. CachyOS desktop presets** | CachyOS editions install a package with their own desktop config (`cachyos-hyprland-settings`, `cachyos-kde-settings`, `cachyos-niri-settings`…, all providing `cachyos-desktop-settings`). It lives in `/etc/skel`, so it was copied into your home when your user was created (Hyprland, waybar, mako, wofi, GTK, Qt/Kvantum…); KDE and GNOME also add an `sddm.conf.d` and a system dconf database. If one is installed, it offers to move to the backup the leftovers in `~` that are still identical to the `/etc/skel` copy and that this repo doesn't ship (the ones it ships are replaced in step 3), warns about the ones you edited (they stay), and uninstalls the package along with its dependencies that nothing else uses (the edition's shell, e.g. Noctalia). The packages this desktop needs are marked as explicitly installed first, so they stay. |
| **1. Desktop packages** | Adds the [wasdjy repo](#the-wasdjy-repo) to `/etc/pacman.conf` and runs `pacman -Syu --needed wasdjy-desktop`, the metapackage that pulls in the desktop, terminal, font and login/boot groups plus the wasdjy ones ([packages](#packages)). If that fails (e.g. the repo is unreachable), it falls back to `pacman -Syu` and the lists one by one: packages missing from your repos (e.g. CachyOS-only ones on plain Arch) are reported and tried from the AUR (`paru`/`yay` if present, otherwise `makepkg`); if a batch conflicts, it retries one by one. Our own `wasdjy-*` packages only exist in the repo, so that fallback has no title bars, macOS cursor or Plymouth theme. |
| **1b. GPU** | Detects the graphics cards from PCI (`/sys/bus/pci/devices`). Intel: offers `intel-media-driver` (VA-API). NVIDIA: if `nvidia-utils` is already installed (CachyOS does it with `chwd`) nothing is installed; on CachyOS without drivers it offers `chwd -a`; on plain Arch it decides by the card's generation (PCI device ID): Turing/RTX 20/GTX 16 or newer (ID `0x1e00` and up) gets `nvidia-open-dkms nvidia-utils egl-wayland libva-nvidia-driver` plus the headers of each installed kernel that are in your repos (asked, yes with `--yes`); older cards (Pascal, Volta, Maxwell…) aren't supported by the open module and `nvidia-utils` would blacklist nouveau, leaving no graphics, so they stay on nouveau with a warning (their proprietary branch, `nvidia-580xx-dkms`, is only in the AUR). If NVIDIA is the primary GPU (the only one, or the boot GPU) and `nvidia-utils` is installed, it writes `LIBVA_DRIVER_NAME`, `__GLX_VENDOR_LIBRARY_NAME` and `NVD_BACKEND` to `~/.config/uwsm/env.d/gpu`; on hybrid laptops (Intel/AMD iGPU + NVIDIA) it doesn't, since forcing them breaks the session. The file is regenerated on every full run. |
| **2. Extra apps** (optional) | The `APPS` list in [`lib/packages.sh`](../lib/packages.sh) (Firefox, Brave, Spotify, Proton Pass, Proton VPN, Claude Code, GitHub CLI), installed the same way as step 1. |
| **3. Configuration files** | Links `~/.local/share/wasdjy` to the repo if it was cloned elsewhere, runs the pending [migrations](maintenance.md#migrations) (`wasdjy-migrate`; on a fresh install they're only marked as applied), replaces the old `~/.config/themes/*-set` copies with symlinks to `bin/wasdjy-*`, copies `.config/` → `~/.config/`, `.local/share/applications/` (web apps) → `~/.local/share/applications/`, `.local/share/icons/` (Sur icons) → `~/.local/share/icons/` (and builds their `icon-theme.cache` with `gtk-update-icon-cache`), and `.bashrc`, `.bash_profile`, `.profile` → `~`. [Details below](#step-3-in-detail). |
| **3b. Shell** | If your login shell isn't bash (CachyOS defaults to fish), offers `chsh -s /bin/bash`. |
| **4. Theme and profile** | Runs `wasdjy-theme <theme>` (your current theme if you already had one, otherwise **mac-claro-contraste**) and `wasdjy-config --reapply` (keeps your profile; Mac mode on a fresh install). |
| **5. Window buttons** | The title bars are `hyprbars` from the `wasdjy-hyprbars` package (step 1). Offers to remove the apps' own window buttons (GTK `button-layout`, and Brave's "use system title bar", only if Brave is closed). |
| **6. System (sudo)** | Each part is asked separately: **wasdjy name** (writes `/etc/os-release` from the base system's with `NAME="wasdjy"` and `PRETTY_NAME="wasdjy (based on CachyOS)"`, or Arch Linux, keeping `ID`, `ID_LIKE`, `LOGO` and the base URLs that tools rely on (`HOME_URL` points to wasdjy); the generator `/usr/lib/wasdjy/os-release` and the pacman hook `/etc/pacman.d/hooks/wasdjy-os-release.hook` redo it after upgrades that rewrite it); **greetd + ReGreet** (installs `system/etc/greetd/*` (the desktop's GTK theme, WhiteSur icons and macOS cursor) and the greeter background, sets the greeting to your hostname and the clock's locale and date format to the system's date locale (`LC_TIME`, or else `LANG`, from `localectl`), disables whatever display manager is active and enables greetd, and uninstalls `noctalia-greeter` if the CachyOS Hyprland edition left it); **Limine** (puts the logo as wallpaper and "wasdjy" branding in a marked block at the top of `limine.conf`, copying `wasdjy.png` to the ESP; entries are untouched); **Plymouth "sobrio"** (installs `wasdjy-plymouth`, sets it as default and regenerates the initramfs with `limine-mkinitcpio` or `mkinitcpio -P`); **keyd** (installs `system/etc/keyd/thinkpad.conf`: Alt/Super swap and CapsLock as Control; enables keyd and adds you to the `keyd` group. The default answer depends on the hardware: yes if a ThinkPad is detected via DMI, no otherwise, and `--yes` follows that default; see [keyd](keybindings.md#keyboard-remapping-keyd)); **automatic time zone** (installs the NetworkManager dispatcher script `system/etc/NetworkManager/dispatcher.d/90-timezone` and enables `NetworkManager-dispatcher`: on each connection it sends your public IP to ipinfo.io and sets the time zone it returns; it does nothing while a VPN is active); **password attempts** (installs `system/etc/security/faillock.conf` with `deny = 10`: 10 failed passwords lock the account for 10 minutes, instead of 3; it affects sudo and the lock screen); **power profile** (laptops only: installs `system/etc/udev/rules.d/90-power-profile.rules` and reloads udev; unplugging switches power-profiles-daemon to `power-saver` and plugging in to `balanced`. It only acts on plug/unplug events, so at boot the last profile stays, and if the daemon isn't running the rule just fails silently); **less RAM** (installs `system/etc/tmpfiles.d/wasdjy-memory.conf` and applies it now: transparent huge pages only for programs that request them, `madvise` instead of the kernel's `always`, which bloats every Qt/Electron program by tens of MB; and `system/etc/modprobe.d/wasdjy-ttm.conf`, which caps the TTM GPU page pool at 128 MB instead of half the RAM, regenerating the initramfs because it only applies when the module loads; it does nothing on GPUs without TTM); **services** (enables NetworkManager, bluetooth and power-profiles-daemon). Files it replaces under `/etc` are backed up to `~/.local/state/wasdjy/backup/<timestamp>/system/etc/...`. |

The script is safe to re-run: `pacman` uses `--needed`, overwritten files are backed up, and the machine and user
files are kept ([Customizing](customizing.md)). It asks for `sudo` once at the start and keeps it alive (not with
`--update`). A failed package or AUR build is only a warning. Its prompts follow your
[language](welcome-languages.md) (`[Y/n]`: `y`/`s` or Enter means yes).

### Step 3 in detail

- **Backups**: every file it would overwrite is first saved to `~/.local/state/wasdjy/backup/<YYYYmmdd-HHMMSS>/`,
  keeping the same relative path. Copying is done with `rsync -a --backup`, so nothing in your `~/.config` is deleted,
  only overwritten. What is kept and how to customize safely: [Customizing](customizing.md).
- **Monitors**: on a first install (no `monitors.lua` yet) it writes one with a rule per connected output, read
  from `hyprctl monitors` if Hyprland is running or from `/sys/class/drm` otherwise. Scale is a guess from the
  resolution (internal panel ≥ 2560 wide → 1.6, ≥ 3200 → 2; external 4K → 1.5; `auto` if it wouldn't divide evenly),
  plus a catch-all rule (`preferred`, `auto`, scale `auto`) for anything plugged in later. If nothing is detected
  the repo's catch-all-only file stays, which works on any machine.
- **Home path**: the few files that need an absolute path (`networkmanager-dmenu/config.ini` and the web app
  `.desktop` files) contain an `@HOME@` placeholder. The installer replaces it with your `$HOME` in those files only.
- **Cursor**: the black macOS cursor ([apple_cursor](https://github.com/ful1e5/apple_cursor)) comes from `wasdjy-cursor`
  (`/usr/share/icons/macOS`). If it isn't installed it switches GTK and `uwsm/env`
  (read by `hypr/config/environment.lua`) to Adwaita instead. It also writes `~/.icons/default/index.theme`
  (for X11 apps) and sets the GNOME cursor setting.
- Makes `bin/wasdjy-*` and the Quickshell scripts executable, and runs `xdg-user-dirs-update`.

### Packages

The lists live in [`lib/packages.sh`](../lib/packages.sh), shared by `install.sh`, `wasdjy-doctor` (which offers to install the missing ones)
and the `wasdjy-desktop` metapackage: `DESKTOP` (Hyprland, Quickshell and what the binds and the bar use), `TERMINAL`
(Ghostty, shell tools, Neovim), `FONTS` (Nerd Fonts for `wasdjy-font`, Inter, Noto), `SYSTEM` (greetd, ReGreet,
Plymouth, keyd), `WASDJY` (served by the wasdjy repo: our own packages and prebuilt AUR ones such as `bzmenu` and
`whitesur-icon-theme`) and the optional `APPS` of step 2 (optional dependencies of the metapackage).

### Optional apps

None of these comes with the desktop. *Install apps* in the system menu (in Mac mode, *Install apps…* in the System popup) or
`wasdjy-apps` in a terminal: pick a section, then *All* or mark some with Space / Tab, and Enter installs them. Esc goes back.

| Section | Apps |
|---|---|
| Office | OnlyOffice |
| Photos | GIMP |
| Video | Kdenlive |
| Recording and streaming | OBS Studio |
| Chat and video calls | Discord, Telegram, Zoom |
| Games | Steam, Heroic, Lutris |
| Wireless projection | GNOME Network Displays |

Each package comes from pacman if your repos have it and from the AUR otherwise. Steam needs the `multilib` repo
(it isn't enabled for you). If a download fails, update the system first (`wasdjy-update`).

GNOME Network Displays needs a Wi-Fi card with P2P support for Miracast. With a firewall such as `ufw` blocking
incoming connections, allow DHCP and its RTSP port (`sudo ufw allow 67/udp` and `sudo ufw allow 7236/tcp`).
Chromecast fetches the video from your computer on a random port, so that firewall also has to let the TV in
(`sudo ufw allow from <TV address>`).

### The wasdjy repo

A signed pacman repo built by this repo's CI (sources in [`pkg/`](../pkg)) and served from its GitHub releases.
`install.sh` (and `wasdjy-doctor` or a migration on existing installs) trusts the key [`pkg/wasdjy.gpg`](../pkg/wasdjy.gpg)
(`pacman-key --add` and `--lsign-key`) and appends to `/etc/pacman.conf`:

```ini
[wasdjy]
Server = https://github.com/artiimor/wasdjy/releases/download/repo
```

| Package | What it is |
|---|---|
| `wasdjy-desktop` | Metapackage: everything in the lists above (`APPS` as optional) |
| `wasdjy-hyprbars` | `hyprbars` with the local patches, in `/usr/lib/wasdjy/hyprbars.so`, rebuilt for each Hyprland version |
| `wasdjy-cursor` | The macOS cursor, in `/usr/share/icons/macOS` |
| `wasdjy-plymouth` | The Plymouth theme `sobrio` (doesn't set it as default: step 6 does) |

## Manual install

If you'd rather copy only some pieces:

```sh
git clone https://github.com/artiimor/wasdjy.git ~/.local/share/wasdjy
cd ~/.local/share/wasdjy
cp -r .config/* ~/.config/
cp .bashrc .bash_profile .profile ~/
export PATH="$HOME/.local/share/wasdjy/bin:$PATH"   # already in uwsm/env and .profile for later sessions
wasdjy-theme mac-claro-contraste  # or any other theme: generates the color files
wasdjy-config default         # or "mac"
```

Then replace the `@HOME@` placeholder yourself:
`grep -rlI '@HOME@' ~/.config ~/.local/share/applications | xargs -r sed -i "s|@HOME@|$HOME|g"`.

## Uninstalling / reverting

There's no uninstall script. To go back:

1. **Restore your old files** from the backup made by the run you want to undo:

   ```sh
   ls ~/.local/state/wasdjy/backup/                                  # one folder per run
   cp -a ~/.local/state/wasdjy/backup/<timestamp>/. ~/               # put the overwritten files back
   ```

   This restores only files that existed before and were overwritten; files the installer *added* stay where they are
   (remove them by hand if you want, e.g. `~/.config/quickshell`, `~/.config/themes`, `~/.config/hypr/config`).
2. **Undo the user-level extras** if you want:
   `rm -r ~/.icons/default`,
   `gsettings reset org.gnome.desktop.wm.preferences button-layout`, `chsh -s /usr/bin/fish` (CachyOS default shell).
3. **Undo the system parts** (sudo):
   - wasdjy name: `sudo rm /etc/pacman.d/hooks/wasdjy-os-release.hook /usr/lib/wasdjy/os-release` and restore `/etc/os-release` from the backup.
   - Login screen: `sudo systemctl disable greetd` and re-enable your previous display manager (e.g. `sudo systemctl enable sddm`).
   - Plymouth: `sudo plymouth-set-default-theme <another theme>` and regenerate the initramfs (`sudo limine-mkinitcpio` or `sudo mkinitcpio -P`).
   - Packages and repo: `sudo pacman -R wasdjy-desktop wasdjy-hyprbars wasdjy-cursor wasdjy-plymouth` (the rest of the
     desktop becomes orphans: `pacman -Qdtq`), then remove the `[wasdjy]` block from `/etc/pacman.conf`.
   - keyd: `sudo rm /etc/keyd/thinkpad.conf && sudo systemctl restart keyd` (or `sudo systemctl disable --now keyd`).
   - Automatic time zone: `sudo rm /etc/NetworkManager/dispatcher.d/90-timezone`.
   - Password attempts: restore `/etc/security/faillock.conf` from the backup (or set `deny = 3` again).
   - Power profile: `sudo rm /etc/udev/rules.d/90-power-profile.rules && sudo udevadm control --reload`.
   - Less RAM: `sudo rm /etc/tmpfiles.d/wasdjy-memory.conf /etc/modprobe.d/wasdjy-ttm.conf`, regenerate the initramfs and reboot.
4. Remove the state files in `~/.local/state/` listed in [Runtime state](development.md#runtime-state).

## Install ISO

[`iso/build.sh`](../iso/build.sh) builds it from Arch's `releng` profile (archiso) plus
[`iso/airootfs`](../iso/airootfs): the installer `wasdjy-install`, which starts by itself on tty1, and a
**safe graphics** boot entry (`nomodeset`) for cards whose kernel driver hangs the console. The
[ISO workflow](../.github/workflows/iso.yml) runs it by hand (Actions → ISO → Run workflow) and publishes the result to
the `iso` release.

```sh
iso/build.sh        # needs docker running (privileged archlinux container); as root on Arch with archiso, runs directly
                    # -> iso/out/wasdjy-<date>-x86_64.iso
```

`wasdjy-install` asks with menus ([gum](https://github.com/charmbracelet/gum); arrows, type to search, Esc to go back, twice in a search list):
keyboard layout (first, since the passwords are typed with it), network (cable by itself; a Wi-Fi list otherwise), the
disk (the whole disk is erased), user name and password, computer name, optional LUKS encryption (same password or
another one), language and time zone (guessed from your public IP with ipinfo.io), and a summary to confirm. Then it
writes an [archinstall](https://github.com/archlinux/archinstall) config and runs it unattended, in two steps shown live
on screen: the step, its phase, the time, the space written, the seconds since the last output (with a warning after
5 minutes of silence) and the tail of the output:

- **Disk**: GPT (MBR on BIOS) with a 2 GiB FAT32 `/boot` and the rest btrfs with zstd compression and the subvolumes
  `@` (`/`), `@home`, `@log` (`/var/log`) and `@pkg` (`/var/cache/pacman/pkg`); snapper with `root` and `home` configs
  and its timeline/cleanup timers.
- **Boot**: Limine (also installed at the removable path `EFI/BOOT`, for firmware that forgets boot entries), Plymouth.
- **System**: `linux` kernel, zram swap, NetworkManager, pipewire, bluetooth, the user in `wheel` with sudo, root
  without a password (locked).
- **Desktop** (second step, after archinstall): inside the new system and as the new user, it clones this repo to `~/.local/share/wasdjy` and runs
  `install.sh --yes` in its own D-Bus session, so its `gsettings` stick (sudo without a password only while it runs). The live system's `/sys` is the real hardware, so the
  GPU (step 1b) and monitor detection see the machine being installed. Its log is `/var/log/wasdjy-install.log` on the
  new system; if it fails the system still boots, and it can be retried from the installer or with `install.sh` after
logging in.

It never leaves you at a bare shell: Esc, a failure or the end bring a menu (retry, start over, see the logs, open a
shell, reboot, power off). Alt+F2 is a spare console (`root`, no password) to look around while it installs.
