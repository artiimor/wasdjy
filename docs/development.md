# Development

How the repo is laid out and how its pieces are built.

## Repository layout

| Path | What |
|---|---|
| `install.sh` | Installer ([Installation](install.md)) |
| `bin/` | The `wasdjy-*` commands, in the `PATH` |
| `lib/` | `themelib.py` (shared by the Python scripts; optional translations go in `i18n/`), `wasdjy.sh` (shared by the bash scripts), `packages.sh` (package lists), `hardware.sh` (GPU, monitors, CachyOS presets) |
| `.config/` | Dotfiles, copied to `~/.config` ([Hyprland](hyprland.md), [themes](themes.md), [terminal](terminal.md), [Neovim](neovim.md)) |
| `.local/share/applications/` | Web apps and the Update / Check launchers |
| `.bashrc`, `.bash_profile`, `.profile` | Shell files |
| `system/etc/` | greetd, keyd, NetworkManager, faillock, udev, modprobe, tmpfiles and pacman hook files |
| `system/usr/` | os-release generator, login and boot images, Plymouth theme |
| `migrations/` | One-off scripts for existing installs |
| `pkg/` | The wasdjy pacman repo |
| `iso/` | The install ISO |
| `docs/`, `screenshots/` | These pages and their images |

The bar is not here: it lives in [wasdjy-bar](bar.md#working-on-the-bar).

## Commands

| Command | What |
|---|---|
| `wasdjy-theme` | Apply and list [themes](themes.md) |
| `wasdjy-background` | Change the [wallpaper](themes.md#backgrounds) |
| `wasdjy-screenshot` | Capture an area (**Super+Shift+P**) |
| `wasdjy-update`, `wasdjy-doctor`, `wasdjy-refresh`, `wasdjy-migrate` | [Maintenance](maintenance.md) |
| `wasdjy-bar-sync` | Install the [bar](bar.md#working-on-the-bar) |

## Runtime state

Not in the repo. It lives in `~/.local/state/`:

| File | Content |
|---|---|
| `desktop-layout-default`, `desktop-workspaces-default` | [Layouts](layouts.md) |
| `theme-backgrounds` | Chosen wallpaper per theme |
| `wasdjy/migrations` | Applied migrations |
| `wasdjy/bar-files` | Files copied from the bar |
| `wasdjy/backup/<date>/` | What installs, updates and refreshes overwrote |

## Migrations

A change that copying the files does not apply to existing installs needs a script in
[`migrations/`](../migrations/): a renamed or moved file, a new package, a setting outside `~/.config`.
[`wasdjy-migrate`](maintenance.md#migrations) runs them from step 3 of the installer, before the files are copied.

| Rule | Detail |
|---|---|
| Name | `YYYYMMDD-description.sh`; alphabetical order is run order |
| Idempotent | Running it twice must not break anything |
| Shell | Run with `bash -euo pipefail`, from any directory: no shebang or execute bit needed |
| Variables | `REPO` (the repo) and `HOME`. `sudo` asks for the password |
| Failure | A non-zero exit stops the run; it is not marked and is retried next time |
| Fresh installs | All are marked as applied without running |

## Packages

A signed pacman repo, `[wasdjy]` (x86_64), served from the GitHub release
[`repo`](https://github.com/artiimor/wasdjy/releases/tag/repo). Its public key is
[`pkg/wasdjy.gpg`](../pkg/wasdjy.gpg); `install.sh` adds the repo and trusts the key.

| Package | What it is |
|---|---|
| `wasdjy-desktop` | Metapackage: depends on the `DESKTOP`, `TERMINAL`, `FONTS`, `SYSTEM` and `WASDJY` lists of [`lib/packages.sh`](../lib/packages.sh), with `APPS` as optdepends |
| `wasdjy-plymouth` | The `sobrio` Plymouth theme, from `system/usr/share/plymouth/themes/sobrio` |
| `wasdjy-qmltermwidget` | The themes as `QMLTermWidget` color schemes, for the terminal inside the bar. Generated at build time from each `.config/themes/<theme>/theme.json` by [`schemes.py`](../pkg/wasdjy-qmltermwidget/schemes.py). `qmltermwidget` itself comes from Arch |
| AUR mirrors | Every name in `WASDJY` without a `pkg/<name>` folder, built from its AUR repo: `bzmenu`, `whitesur-icon-theme`, `qview`, `swash`, `spotatui-bin`, `ttf-monaco-nerd-font-git` |

### How it is built

[`pkg/build.sh`](../pkg/build.sh) does everything.
[The Packages workflow](../.github/workflows/packages.yml) runs it in an Arch container on pushes to master that
touch a package, daily (so AUR updates reach the mirrors) and by hand.

It skips packages whose file is already in the release. It builds and signs the rest, updates `wasdjy.db` and
deletes the replaced versions. Without the `PACKAGER_GPG_KEY` secret (pull requests, forks) it only builds.

Locally (needs base-devel, git and github-cli):

```bash
pkg/build.sh wasdjy-plymouth                              # build only, into a temp dir
PACKAGER_GPG_KEY="$(cat private.asc)" pkg/build.sh        # build and publish everything
```

### Versions

Nothing to bump by hand: our own packages take as `pkgver` the number of commits that touched them. A package with
an epoch cannot be served (GitHub renames `:` in release files), so `build.sh` reports it as failed.

### Signing key

Created once, in a throwaway GNUPGHOME (it never touches `~/.gnupg`):

```bash
export GNUPGHOME="$(mktemp -d)"
gpg --batch --passphrase '' --quick-gen-key "wasdjy repo" ed25519 sign never
gpg --armor --export "wasdjy repo" >pkg/wasdjy.gpg
gpg --armor --export-secret-keys "wasdjy repo" | gh secret set PACKAGER_GPG_KEY -R artiimor/wasdjy
gpgconf --kill gpg-agent
find "$GNUPGHOME" -type f -exec shred -u {} +
rm -rf "$GNUPGHOME"; unset GNUPGHOME
```

Then commit `pkg/wasdjy.gpg` and run the workflow. Changing the key means repeating this, plus a migration so that
every install trusts the new one.

## Install ISO

[`iso/build.sh`](../iso/build.sh) builds it from Arch's `releng` profile (archiso) plus
[`iso/airootfs`](../iso/airootfs): the [installer](install.md#install-from-the-iso) `wasdjy-install` and a
"safe graphics" boot entry.

```sh
iso/build.sh        # -> iso/out/wasdjy-<date>-x86_64.iso
```

It needs Docker (a privileged `archlinux` container). As root on Arch with `archiso` installed it runs directly.
The [ISO workflow](../.github/workflows/iso.yml) is started by hand (Actions → ISO → Run workflow) and publishes the
result to the [`iso` release](https://github.com/artiimor/wasdjy/releases/tag/iso).
