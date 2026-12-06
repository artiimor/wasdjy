# Maintenance

Keeping wasdjy up to date, restoring a broken config and finding out what is wrong. Five commands cover it:
`wasdjy-update`, `wasdjy-refresh`, `wasdjy-doctor`, `wasdjy-apps` and `wasdjy-migrate`.

- [Updating](#updating)
- [Migrations](#migrations)
- [Restoring an app's config: `wasdjy-refresh`](#restoring-an-apps-config-wasdjy-refresh)
- [Re-applying without copying](#re-applying-without-copying)
- [Checking the install: `wasdjy-doctor`](#checking-the-install-wasdjy-doctor)
- [Optional apps: `wasdjy-apps`](#optional-apps-wasdjy-apps)
- [Troubleshooting](#troubleshooting)
- [Uninstalling](#uninstalling)

## Updating

**Open it**: run `wasdjy-update` in a terminal, or pick *Update* in the system menu (Super+M) or "Update wasdjy"
in the launcher.

```sh
wasdjy-update          # asks before pacman -Syu
wasdjy-update --yes    # without asking (-y also works)
```

It does three things, in order:

1. `git pull --ff-only` in `~/.local/share/wasdjy` and lists the new commits. Local commits or changes in the repo
   make the pull fail, and then nothing is updated.
2. Offers `sudo pacman -Syu`. CachyOS's snap-pac already takes a snapper snapshot around every pacman transaction
   (on plain Arch, install snap-pac if you want that). It also updates the wasdjy packages, e.g. `wasdjy-hyprbars`
   for a new Hyprland.
3. If the repo changed (or a migration that failed last time is still pending), runs `install.sh --update`: only
   steps 3 and 4 of the [installer](install.md), without asking. That runs the pending [migrations](#migrations),
   copies the files (keeping [yours](customizing.md)) and re-applies your theme and profile, which reloads Hyprland
   and Quickshell.

To re-run the full installer instead (answer "no" to the steps you don't need):

```sh
cd ~/.local/share/wasdjy && git pull && ./install.sh
```

## Migrations

Migrations are one-off scripts in [`migrations/`](../migrations/) that bring an existing install up to date:
renamed files, a new package, a setting that copying the files doesn't re-apply. Each runs once per machine, in
name order (the names start with the date). `wasdjy-update` runs them for you; you can also run them by hand:

```sh
wasdjy-migrate              # run the ones not applied yet
wasdjy-migrate --pending    # exit 0 if one is pending, 1 if none (runs nothing)
wasdjy-migrate --mark-all   # mark all as applied without running them (what a fresh install does)
```

The applied ones are listed in `~/.local/state/wasdjy/migrations`. One that fails stops the run, is not marked,
and is retried the next time. The convention for writing one is in
[`migrations/README.md`](../migrations/README.md).

## Restoring an app's config: `wasdjy-refresh`

```sh
wasdjy-refresh                 # list the apps (the files and folders in the repo's .config)
wasdjy-refresh quickshell      # restore ~/.config/quickshell from the repo
wasdjy-refresh --all hypr      # same, also resetting the machine and user files
```

It copies `~/.config/<app>` from the repo like the installer does. `monitors.lua`, `variables.lua`, `inputs.lua`,
`themes/current` and the `user.*` files are kept, unless you pass `--all`. Whatever it overwrites goes to
`~/.local/state/wasdjy/backup/<date>`. Then it re-applies your theme and profile.

## Re-applying without copying

If the files are fine but the result looks wrong, re-apply without touching `~/.config`:

```sh
wasdjy-theme --reapply     # colors
wasdjy-config --reapply    # profile (icons, Qt, GTK, Hyprland reload, Quickshell restart)
hyprctl reload             # Hyprland config
```

`hyprbars` must match the Hyprland version: `wasdjy-hyprbars` is rebuilt for each Hyprland release, so
`sudo pacman -Syu` updates both together.

## Checking the install: `wasdjy-doctor`

**Open it**: `wasdjy-doctor` in a terminal, *Doctor* in the system menu (Super+M) or "Check wasdjy" in the launcher.

![wasdjy-doctor listing its checks with green ticks, warnings and failures](../screenshots/doctor-terminal.png)

It checks:

- **Packages**: the wasdjy repo in `/etc/pacman.conf` and the installer's package lists
  ([`lib/packages.sh`](../lib/packages.sh), without the optional apps).
- **Services**: NetworkManager, bluetooth and power-profiles-daemon, plus greetd, keyd and NetworkManager-dispatcher
  if you installed them. Not enabled fails; enabled but not running is a warning.
- **Configuration**: broken symlinks, a valid `themes/current`, and apps in `~/.config` that differ from the repo
  (your machine and user files don't count).
- **Migrations**: pending ones.
- **Desktop**: inside Hyprland, `hyprctl configerrors` and `hyprbars` loaded; Quickshell running.

Each line is ✓ (fine), ✗ (fails) or ! (warning), with a hint to fix it, e.g. `wasdjy-refresh <app>` for an app that
differs from the repo. `whitesur-icon-theme` also counts as installed if you copied it to
`~/.local/share/icons/WhiteSur`.

Then it lists what it knows how to fix and asks before doing it (`wasdjy-doctor --yes` doesn't ask):

- the wasdjy repo (and, without it, the AUR packages, built like the installer does);
- missing packages (`sudo pacman -S --needed`);
- services not enabled (`sudo systemctl enable --now`);
- pending migrations (`wasdjy-migrate`);
- inside Hyprland, a stopped Quickshell.

Apps that differ from the repo aren't touched (that would overwrite your changes), nor broken symlinks, the theme,
`hyprbars` or config errors: you only get the hint. After fixing it checks again, and exits with 1 if something
still fails (warnings don't count), 0 otherwise.

## Optional apps: `wasdjy-apps`

**Open it**: `wasdjy-apps` in a terminal, *Install apps* in the system menu (Super+M) or, in Mac mode, the bar's
System popup. No app here comes preinstalled.

![wasdjy-apps: an fzf list of sections and then of apps to install](../screenshots/apps-terminal.png)

Pick a section, then *All* or some of its apps (Space or Tab marks several, Enter installs the marked ones or the
highlighted one, Esc goes back). Sections and apps:

| Section | Apps |
|---|---|
| Office | OnlyOffice |
| Photos | GIMP |
| Video | Kdenlive |
| Recording and streaming | OBS Studio |
| Chat and video calls | Discord, Telegram, Zoom |
| Games | Steam, Heroic, Lutris |
| Wireless projection | GNOME Network Displays |

Missing packages come from pacman if the synced repos have them, otherwise from the AUR. It never runs
`pacman -Sy` (that would be a partial upgrade); if a download fails, run `wasdjy-update` first. Steam is in
`multilib`, which you have to enable yourself in `/etc/pacman.conf`.

## Troubleshooting

Start with [`wasdjy-doctor`](#checking-the-install-wasdjy-doctor). If it doesn't point at the problem:

| Problem | Fix |
|---|---|
| No titlebars / `hyprbars` version mismatch after updating Hyprland | `sudo pacman -Syu`: `wasdjy-hyprbars` is rebuilt for each Hyprland release (a brand-new one may take a while). Without it, everything else works. |
| An app's config is broken after editing it | `wasdjy-refresh <app>` restores it from the repo (your old copy goes to the backup). |
| Mac mode looks exactly like Normal mode | macshell isn't at `~/.config/quickshell/macshell/`: `wasdjy-refresh quickshell`. |
| Missing icons in Mac mode | Sur inherits from WhiteSur: check that `whitesur-icon-theme` is installed. |
| Super shortcuts do nothing, or Alt and Super are swapped on a non-ThinkPad keyboard | `hypr/config/keyd.lua` rebinds keyd at startup, only when `/etc/keyd/thinkpad.conf` exists. If you don't want the swap, remove that file and run `keyd bind reset`; if you run keyd with your own configs that include `thinkpad.conf`, remove `require("config.keyd")` from `hyprland.lua`. If you're not in the `keyd` group, log out and back in after the installer adds you. |
| Bar, launcher or wallpaper missing | Start Quickshell by hand to see errors: `qs` (and `qs -p ~/.config/quickshell/macshell` in Mac mode). |
| Colors look wrong or half-applied | `wasdjy-theme --reapply`, then reopen GTK/Qt apps and btop. |
| Qt apps ignore the theme | They need `QT_QPA_PLATFORMTHEME=qt6ct` (set in `uwsm/env`, read by `environment.lua`); log in through the uwsm session. |
| Cursor is Adwaita instead of macOS | `wasdjy-cursor` wasn't installed: `sudo pacman -S wasdjy-cursor` and re-run the installer's step 3. |
| Lock screen closed and the screen is red | `misc.allow_session_lock_restore` is enabled: run `qs ipc call lock lock` from a TTY, or `hyprlock`. |
| Wi-Fi / Bluetooth menus don't open | Check `networkmanager-dmenu` and `bzmenu` are installed and NetworkManager / bluetooth services are enabled (`wasdjy-doctor`, installer step 6). |
| Brave still draws its own window buttons | Close Brave and re-run the installer (it only edits Brave's preferences while Brave is closed), or enable "Use system title bar and borders" in `brave://settings/appearance`. |

## Uninstalling

There's no uninstall script: see [Uninstalling / reverting](install.md#uninstalling--reverting) for the steps.

## Related

[Installation in detail](install.md) · [Customizing](customizing.md) (what an update keeps) ·
[Keybindings](keybindings.md) · [Development](development.md)
