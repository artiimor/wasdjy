#!/usr/bin/env bash
# Builds the wasdjy pacman repo and, with a signing key, publishes it to the GitHub release "repo".
# Packages: the pkg/<name> dirs, plus the WASDJY ones of lib/packages.sh without a dir, mirrored
# from their AUR git repos. A package whose file is already in the release isn't rebuilt.
#
#   pkg/build.sh [NAME...]     only those packages (default: all)
#
# Environment:
#   PACKAGER_GPG_KEY   armored private key; without it, build only (nothing is signed or uploaded)
#   GH_TOKEN           for gh (CI); locally, gh's own login
#   OUT                where to leave everything (default: a new temp dir)
# Needs base-devel, git, github-cli and hyprland (wasdjy-hyprbars takes its version from it).
set -euo pipefail

PKG="$(dirname "$(realpath "$0")")"
TAG=repo
DB=wasdjy
export GH_REPO="${GITHUB_REPOSITORY:-artiimor/wasdjy}"
OUT="${OUT:-$(mktemp -d)}"
export BUILDDIR="$OUT/build" PKGDEST="$OUT/pkgs" SRCDEST="$OUT/src"
mkdir -p "$BUILDDIR" "$PKGDEST" "$SRCDEST" "$OUT/aur" "$OUT/db"

# The system makepkg.conf without debug packages (they'd end up in the repo)
export MAKEPKG_CONF="$OUT/makepkg.conf"
{ cat /etc/makepkg.conf; echo 'OPTIONS+=(!debug)'; } >"$MAKEPKG_CONF"
[[ -d /etc/makepkg.conf.d ]] && ln -sfn /etc/makepkg.conf.d "$MAKEPKG_CONF.d"

# Signing key in a throwaway GNUPGHOME; makepkg --sign and repo-add use GPGKEY
if [[ -n "${PACKAGER_GPG_KEY:-}" ]]; then
	export GNUPGHOME="$OUT/gnupg"
	mkdir -m700 "$GNUPGHOME"
	trap 'gpgconf --kill gpg-agent; rm -rf "$GNUPGHOME"' EXIT
	gpg --batch --quiet --import <<<"$PACKAGER_GPG_KEY"
	GPGKEY="$(gpg --batch --with-colons --list-secret-keys | awk -F: '/^fpr/ {print $10; exit}')"
	export GPGKEY
fi

# shellcheck source=../lib/packages.sh
. "$PKG/../lib/packages.sh"
names=("$@")
((${#names[@]})) || names=(wasdjy-desktop "${WASDJY[@]}")

# What's already published (empty if the release doesn't exist yet)
assets="$(gh release view "$TAG" --json assets -q '.assets[].name' 2>/dev/null || true)"

built=() failed=()
for name in "${names[@]}"; do
	dir="$PKG/$name"
	if [[ ! -d "$dir" ]]; then
		dir="$OUT/aur/$name"
		rm -rf "$dir"
		git clone -q --depth 1 "https://aur.archlinux.org/$name.git" "$dir" || { failed+=("$name"); continue; }
	fi
	cd "$dir"
	mapfile -t files < <(makepkg --packagelist)
	# GitHub renames ':' (an epoch) in release assets: such a package can't be served
	if [[ "${files[*]}" == *:* ]]; then
		echo "$name: epoch ':' in its file name, unsupported" >&2
		failed+=("$name")
		continue
	fi
	todo=0
	for f in "${files[@]}"; do
		grep -qxF "$(basename "$f")" <<<"$assets" || todo=1
	done
	((todo)) || { echo "$name: already published"; continue; }
	# wasdjy-desktop: its depends are our own packages, which pacman can't install here
	nodeps=()
	[[ "$name" == wasdjy-desktop ]] && nodeps=(--nodeps)
	if makepkg -sf --noconfirm --needed "${nodeps[@]}" ${GPGKEY:+--sign}; then
		built+=("${files[@]}")
	else
		failed+=("$name")
	fi
done

if [[ -n "${GPGKEY:-}" && ${#built[@]} -gt 0 ]]; then
	cd "$OUT/db"
	gh release view "$TAG" >/dev/null 2>&1 ||
		gh release create "$TAG" --latest=false --title "wasdjy pacman repo" \
			--notes "pacman repo of wasdjy, built by .github/workflows/packages.yml. See pkg/README.md."
	# The current db (only a new release has none: a failed download must not reset it)
	if grep -qxF "$DB.db.tar.gz" <<<"$assets"; then
		gh release download "$TAG" --clobber -p "$DB.db.tar.gz" -p "$DB.files.tar.gz"
	fi
	repo-add --sign --key "$GPGKEY" "$DB.db.tar.gz" "${built[@]}"
	# Packages first, then the db that lists them. Release assets can't be symlinks: real copies
	gh release upload "$TAG" --clobber "${built[@]}" "${built[@]/%/.sig}"
	for f in "$DB".{db,files}; do
		rm -f "$f" "$f.sig"
		cp "$f.tar.gz" "$f" && cp "$f.tar.gz.sig" "$f.sig"
	done
	gh release upload "$TAG" --clobber "$DB".{db,files}{,.sig} "$DB".{db,files}.tar.gz{,.sig}
	# Remove the versions these replaced (name-ver-rel-arch.pkg.tar.zst: same name, other file)
	for f in "${built[@]}"; do
		new="$(basename "$f")"
		while read -r old; do
			o="${old%.sig}"
			[[ "$o" == *.pkg.tar.* && "${o%-*-*-*}" == "${new%-*-*-*}" && "$o" != "$new" ]] &&
				gh release delete-asset "$TAG" "$old" --yes
		done <<<"$assets"
	done
fi

echo "Packages in $PKGDEST"
((${#failed[@]} == 0)) || { echo "Failed: ${failed[*]}" >&2; exit 1; }
