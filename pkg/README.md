# wasdjy pacman repo

A signed pacman repo, `[wasdjy]`, served from the GitHub release [`repo`](https://github.com/artiimor/wasdjy/releases/tag/repo) (x86_64):

```ini
[wasdjy]
Server = https://github.com/artiimor/wasdjy/releases/download/repo
```

Its public key is `pkg/wasdjy.gpg`. `install.sh` adds the repo and trusts the key.

## Packages

| Package | What it is |
|---|---|
| `wasdjy-desktop` | Metapackage: depends on the `DESKTOP`, `TERMINAL`, `FONTS`, `SYSTEM` and `WASDJY` lists of [`lib/packages.sh`](../lib/packages.sh), with `APPS` as optdepends |
| `wasdjy-cursor` | The black macOS cursor ([apple_cursor](https://github.com/ful1e5/apple_cursor)), in `/usr/share/icons/macOS` |
| `wasdjy-plymouth` | The `sobrio` Plymouth theme, from `system/usr/share/plymouth/themes/sobrio` (`install.sh` makes it the default) |
| `wasdjy-hyprbars` | hyprbars with the patches `.config/hypr/hyprbars-*.patch`, built for the current Hyprland, in `/usr/lib/wasdjy/hyprbars.so` |
| AUR mirrors | Every name in `WASDJY` without a `pkg/<name>` dir, built from its AUR git repo: `bzmenu`, `whitesur-icon-theme`, `qview`, `swash` |

## How it's built

[`build.sh`](build.sh) does everything, and [`.github/workflows/packages.yml`](../.github/workflows/packages.yml)
runs it in an Arch container on every push to master that touches a package, every day (a new Hyprland
rebuilds `wasdjy-hyprbars`, AUR updates reach the mirrors) and by hand (Actions, Run workflow).

For each package it asks `makepkg --packagelist` for the file it would make and skips it if the release
already has it. It builds the rest, signs them, adds them to the downloaded `wasdjy.db`, uploads the packages
and then the db, and deletes the versions they replaced. Without the `PACKAGER_GPG_KEY` secret (pull requests,
forks) it only builds.

Locally (needs base-devel, git, github-cli and hyprland):

```bash
pkg/build.sh wasdjy-cursor                                # build only, into a temp dir
PACKAGER_GPG_KEY="$(cat private.asc)" pkg/build.sh        # build and publish everything
```

## Versions

Nothing to bump by hand for our packages: `wasdjy-desktop` and `wasdjy-plymouth` take as pkgver the number of
commits that touched them, and `wasdjy-hyprbars` takes the installed Hyprland's version as pkgver and the
commits that touched its patches as pkgrel. Pushing the change is enough. `wasdjy-cursor` is the exception:
a new upstream version means editing its `pkgver` and `sha256sums`.

GitHub renames `:` in release assets, so a package with an epoch can't be served: `build.sh` skips it as failed.

## Signing key

Created once, by hand, in a throwaway GNUPGHOME (it never touches `~/.gnupg`):

```bash
export GNUPGHOME="$(mktemp -d)"
gpg --batch --passphrase '' --quick-gen-key "wasdjy repo" ed25519 sign never
gpg --armor --export "wasdjy repo" >pkg/wasdjy.gpg
gpg --armor --export-secret-keys "wasdjy repo" | gh secret set PACKAGER_GPG_KEY -R artiimor/wasdjy
gpgconf --kill gpg-agent
find "$GNUPGHOME" -type f -exec shred -u {} +
rm -rf "$GNUPGHOME"; unset GNUPGHOME
```

Then commit `pkg/wasdjy.gpg` and run the workflow. Changing the key means repeating this, and every
installation has to trust the new `pkg/wasdjy.gpg` (a migration).
