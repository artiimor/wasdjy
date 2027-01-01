# Installation

Install on top of an existing CachyOS or Arch Linux system with [`install.sh`](../install.sh), or erase a disk with
the [ISO](#install-from-the-iso).

## Requirements

| Need | Detail |
|---|---|
| CachyOS or Arch Linux | The installer needs `pacman` |
| Hyprland 0.57 or newer | The config is Lua |
| A normal user with `sudo` | The installer refuses to run as root |
| Internet | For the packages and the bar |

On plain Arch, the optional apps that CachyOS ships prebuilt (`brave-bin`, `proton-pass`, `claude-code`) come from
the AUR, so the first install takes longer.

## Install

As your user:

```sh
git clone https://github.com/artiimor/wasdjy.git ~/.local/share/wasdjy && ~/.local/share/wasdjy/install.sh
```

| Option | What |
|---|---|
| (none) | Asks before each step (`Enter` = yes) |
| `--yes`, `-y` | Does everything without asking |
| `--update` | Only steps 3 and 4, without asking (used by `wasdjy-update`) |

When it finishes, reboot and pick the **Hyprland (uwsm-managed)** session. Then see the
[keybindings](keybindings.md); [`wasdjy-update`](maintenance.md#updating) keeps everything up to date.

The repo stays in `~/.local/share/wasdjy`; if you cloned it elsewhere, the installer links it there. Its `bin/`
folder is added to the `PATH`.

The script is safe to run again: installed packages are skipped, overwritten files are backed up and
[your files](customizing.md#what-an-update-keeps) are kept.

## What the installer does

| Step | What |
|---|---|
| 0. CachyOS presets | Removes the desktop preset of your CachyOS edition, if any |
| 1. Packages | Adds the [wasdjy repo](development.md#packages) and installs `wasdjy-desktop` |
| 1b. Graphics | Installs missing GPU drivers |
| 2. Extra apps | Optional: Firefox, Brave, Spotify, Proton Pass, Proton VPN, Claude Code, GitHub CLI |
| 3. Files | Copies the configuration and the bar |
| 3b. Shell | Offers bash as your shell (CachyOS defaults to fish) |
| 4. Theme | Applies your current theme, or `srcery` |
| 5. Title bars | Builds the [title bar plugin](layouts.md#title-bars) and moves window buttons into GTK and Brave headers |
| 6. System | Optional system settings, asked one by one |

### Step 0: CachyOS presets

CachyOS editions install a package with their own desktop config (`cachyos-hyprland-settings`, `-kde-`, `-niri-`…),
copied into your home when your user was created. The installer offers to:

- move to the backup the leftovers in `~` that you never edited and that wasdjy does not ship;
- warn about the ones you edited (they stay);
- uninstall the package and the dependencies nothing else uses.

### Step 1: packages

The lists are in [`lib/packages.sh`](../lib/packages.sh), also used by `wasdjy-doctor`. The repo is trusted with
[`pkg/wasdjy.gpg`](../pkg/wasdjy.gpg) and added at the end of `/etc/pacman.conf`:

```ini
[wasdjy]
Server = https://github.com/artiimor/wasdjy/releases/download/repo
```

If the repo fails, packages are installed one by one with pacman and the AUR. The `wasdjy-*` packages only exist in
the repo, so the Plymouth theme and the bar's terminal colors are missing then.

### Step 1b: graphics

| Card | What happens |
|---|---|
| Intel | Offers `intel-media-driver` (video acceleration) |
| NVIDIA with drivers installed | Nothing to install |
| NVIDIA on CachyOS | Offers `chwd -a` |
| NVIDIA RTX 20 / GTX 16 or newer on Arch | Offers `nvidia-open-dkms` and the kernel headers |
| Older NVIDIA on Arch | Stays on nouveau, with a warning |

If NVIDIA is the primary GPU and its driver is installed, its variables are written to
`~/.config/uwsm/env.d/gpu`. Not on hybrid laptops.

### Step 3: files

| Source | Destination |
|---|---|
| `.config/` | `~/.config/` |
| [wasdjy-bar](bar.md#working-on-the-bar) | `~/.config/quickshell/` |
| `.local/share/applications/` | `~/.local/share/applications/` |
| `.bashrc`, `.bash_profile`, `.profile` | `~` |

- Before copying, pending [migrations](maintenance.md#migrations) run.
- Overwritten files go to `~/.local/state/wasdjy/backup/<date>/`. Nothing is deleted.
- On a first install, `monitors.lua` is written with one rule per connected screen and a guessed scale, plus a
  general rule for screens plugged in later.
- The cursor is set to Adwaita.

### Step 6: system

Each part is asked separately. Files replaced under `/etc` are backed up.

| Part | What it does |
|---|---|
| wasdjy name | `/etc/os-release` says "wasdjy (based on CachyOS)", or Arch Linux. A pacman hook keeps it |
| Login screen | greetd + ReGreet, replacing your display manager |
| Plymouth | Boot theme `sobrio`. It needs the `plymouth` hook and `splash` on the kernel command line |
| Limine | Logo and name on the boot menu; entries are untouched (only if Limine is installed) |
| keyd | Swaps Alt and Super, Caps Lock becomes Control. Default yes only on a ThinkPad ([details](keybindings.md#keyboard-remapping-keyd)) |
| Time zone | Set from your public IP (sent to ipinfo.io) on each network connection; not over VPN |
| Password attempts | Locks after 10 failures instead of 3 |
| Power profile | Laptops: `power-saver` on battery, `balanced` when plugged in, on plug and unplug |
| Less RAM | Huge pages only on request and a 128 MB GPU page pool; rebuilds the initramfs |
| Services | Enables NetworkManager, bluetooth and power-profiles-daemon |

## Install from the ISO

Download it from the [`iso` release](https://github.com/artiimor/wasdjy/releases/tag/iso), write it to a USB stick
and boot it. **The chosen disk is erased.** If the screen hangs, use the "safe graphics" boot entry.

The installer, `wasdjy-install`, starts by itself. It asks with menus (arrows, type to search, **Esc** to go back):

1. Keyboard layout (first, because passwords are typed with it).
2. Network: a cable connects by itself, otherwise pick a Wi-Fi network.
3. Disk to install to.
4. User, password, computer name and optional disk encryption (LUKS).
5. Language and time zone (guessed from your public IP with ipinfo.io).
6. A summary to confirm.

Then it runs unattended in two steps, showing progress and output on screen:

1. **Base system**, with [archinstall](https://github.com/archlinux/archinstall).
2. **Desktop**: clones this repo inside the new system and runs `install.sh --yes` as your user.

| What you get | Detail |
|---|---|
| Disk | GPT (MBR on BIOS), 2 GiB FAT32 `/boot`, the rest btrfs with zstd: `@`, `@home`, `@log`, `@pkg` |
| Snapshots | snapper for `/` and `/home`, with timeline and cleanup timers |
| Boot | Limine and Plymouth |
| System | `linux` kernel, zram swap, NetworkManager, PipeWire, Bluetooth |
| Users | Your user with sudo; root is locked |

If the desktop step fails, the system still boots: retry from the installer or run `install.sh` after logging in. Its
log is `/var/log/wasdjy-install.log` on the new system.

A failure, **Esc** or the end bring a menu (retry, start over, logs, shell, reboot, power off). **Alt+F2** is a spare
console (user `root`, no password). To build the ISO yourself, see [Development](development.md#install-iso).

## Manual install

To copy only some pieces:

```sh
git clone https://github.com/artiimor/wasdjy.git ~/.local/share/wasdjy
cd ~/.local/share/wasdjy
cp -r .config/* ~/.config/
cp .bashrc .bash_profile .profile ~/
export PATH="$HOME/.local/share/wasdjy/bin:$PATH"   # later sessions get it from uwsm/env and .profile
wasdjy-theme srcery                                 # generates the color files
wasdjy-bar-sync                                     # downloads the bar
grep -rlI '@HOME@' ~/.config | xargs -r sed -i "s|@HOME@|$HOME|g"
```

This installs no packages.

## Uninstall

There is no uninstall script.

**1. Restore your old files** from the backup of the run you want to undo:

```sh
ls ~/.local/state/wasdjy/backup/                          # one folder per run
cp -a ~/.local/state/wasdjy/backup/<timestamp>/. ~/       # put the overwritten files back
```

Files the installer *added* stay; remove them by hand (for example `~/.config/quickshell`, `~/.config/themes`).

**2. Undo user settings:**

```sh
rm -r ~/.icons/default
gsettings reset org.gnome.desktop.wm.preferences button-layout
chsh -s /usr/bin/fish                                     # the CachyOS default shell
hyprpm remove hyprland-plugins                            # title bars
```

**3. Undo the system parts** you installed (with sudo):

| Part | How |
|---|---|
| wasdjy name | `sudo rm /etc/pacman.d/hooks/wasdjy-os-release.hook /usr/lib/wasdjy/os-release`, then restore `/etc/os-release` from the backup |
| Login screen | `sudo systemctl disable greetd`, then enable your old one (for example `sudo systemctl enable sddm`) |
| Plymouth | `sudo plymouth-set-default-theme <theme>`, then rebuild the initramfs (`sudo limine-mkinitcpio` or `sudo mkinitcpio -P`) |
| keyd | `sudo rm /etc/keyd/thinkpad.conf && sudo systemctl restart keyd` |
| Time zone | `sudo rm /etc/NetworkManager/dispatcher.d/90-timezone` |
| Password attempts | Restore `/etc/security/faillock.conf` from the backup |
| Power profile | `sudo rm /etc/udev/rules.d/90-power-profile.rules && sudo udevadm control --reload` |
| Less RAM | `sudo rm /etc/tmpfiles.d/wasdjy-memory.conf /etc/modprobe.d/wasdjy-ttm.conf`, rebuild the initramfs, reboot |
| Packages and repo | `sudo pacman -R wasdjy-desktop wasdjy-plymouth wasdjy-qmltermwidget` (what they pulled in shows up in `pacman -Qdtq`), then remove the `[wasdjy]` block from `/etc/pacman.conf` |

**4. Remove the state files** listed in [Runtime state](development.md#runtime-state).
