# Maintenance

| Command | What it does |
|---|---|
| `wasdjy-update` | Updates wasdjy and the system |
| `wasdjy-doctor` | Checks the install and offers to fix it |
| `wasdjy-refresh <app>` | Restores an app's config from the repo |
| `wasdjy-migrate` | Runs pending migrations (the update does it for you) |

## Updating

Run `wasdjy-update`, or **Update wasdjy** in the launcher. Add `--yes` (`-y`) to skip the questions.

1. `git pull --ff-only` in `~/.local/share/wasdjy`, then lists the new commits. If local commits or changes there
   make it fail, nothing is updated.
2. Offers `sudo pacman -Syu`. On CachyOS, snap-pac takes a snapshot around it (on plain Arch, install `snap-pac`).
3. Rebuilds the title bar plugin if Hyprland changed.
4. If the repo changed or a migration is pending, runs `install.sh --update`: [migrations](#migrations), copy of the
   files (keeping [yours](customizing.md)) and theme. Otherwise it only updates the bar.

To run the full installer again (answer "no" to what you do not need):

```sh
cd ~/.local/share/wasdjy && git pull && ./install.sh
```

## Migrations

Migrations are one-off scripts that bring an existing install up to date: renamed files, new packages, settings that
copying files does not apply. Each runs once per machine, in name order.

```sh
wasdjy-migrate              # run the pending ones
wasdjy-migrate --pending    # exit 0 if one is pending, 1 if none
wasdjy-migrate --mark-all   # mark all as applied without running them
```

Applied ones are listed in `~/.local/state/wasdjy/migrations`. A failing one stops the run and is retried next time.
To write one, see [Development](development.md#migrations).

## Restore an app's config

```sh
wasdjy-refresh                 # list the apps
wasdjy-refresh nvim            # restore ~/.config/nvim
wasdjy-refresh --all hypr      # also reset your machine and user files
```

Without `--all`, [your files](customizing.md#what-an-update-keeps) are kept. Whatever is overwritten goes to the
backup. Then the theme is applied again. The bar is not in the list: use `wasdjy-bar-sync`.

## Apply again without copying

```sh
wasdjy-theme --reapply     # colors, light or dark GTK, Qt and icons
hyprctl reload             # Hyprland config
```

## Check the install

Run `wasdjy-doctor`, or **Check wasdjy** in the launcher.

![wasdjy-doctor listing its checks](../screenshots/doctor-terminal.png)

| Check | What it looks at | Can fix |
|---|---|---|
| Packages | The wasdjy repo and the package lists (without optional apps) | Yes |
| Services | NetworkManager, bluetooth, power-profiles-daemon; greetd, keyd and the time zone dispatcher if installed | Enables them |
| Configuration | Broken links, active theme, apps that differ from the repo | No, prints a hint |
| Migrations | Pending ones | Yes |
| Desktop | Hyprland config errors, title bar plugin, Quickshell running | Only starts Quickshell |

It asks before fixing (`--yes` does not), checks again and exits with 1 if something still fails. Warnings do not
count.

## Troubleshooting

Start with `wasdjy-doctor`. Each feature page has its own table.

| Problem | What to do |
|---|---|
| No title bars after updating Hyprland | `hyprpm update && hyprpm reload`; log out and in if Hyprland was upgraded. |
| An app's config broke after editing | `wasdjy-refresh <app>` |
| No bar, launcher or wallpaper | Run `qs` in a terminal to read the errors. |
| Colors half applied | `wasdjy-theme --reapply`, then reopen apps. |
| Qt apps ignore the theme | They need `QT_QPA_PLATFORMTHEME=qt6ct`: log in through the uwsm session. |
| Red screen after the lock screen died | From a TTY, run `hyprlock`, or restart `qs` and run `qs ipc call lock lock`. |
| Brave draws its own window buttons | Close Brave and run the installer again, or enable "Use system title bar and borders" in `brave://settings/appearance`. |
| Alt and Super are swapped where they should not be | See [keyd](keybindings.md#keyboard-remapping-keyd). |

To remove wasdjy, see [Uninstall](install.md#uninstall).
