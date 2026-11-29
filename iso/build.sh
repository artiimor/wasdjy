#!/usr/bin/env bash
# Builds the wasdjy install ISO: Arch's releng profile (archiso) plus iso/airootfs on top, which
# adds wasdjy-install (started on tty1) and a "safe graphics" (nomodeset) boot entry.
#
#   iso/build.sh      -> iso/out/wasdjy-<date>-x86_64.iso
#
# As root on Arch with archiso installed it runs mkarchiso directly (CI); otherwise it does that
# inside a privileged archlinux container (needs docker running and permission to use it).
set -euo pipefail

ISO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ $EUID -ne 0 || ! -d /usr/share/archiso/configs/releng ]]; then
	exec docker run --rm --privileged -v "$ISO:/iso" -e OWNER="$(id -u):$(id -g)" archlinux:latest \
		bash -c 'pacman -Syu --noconfirm --needed archiso >/dev/null && /iso/build.sh'
fi

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
prof="$work/profile"
cp -r /usr/share/archiso/configs/releng "$prof"
cp -r "$ISO/airootfs/." "$prof/airootfs/"

# Name and the installer's permissions (mkarchiso declares file_permissions as an associative array)
cat >>"$prof/profiledef.sh" <<-'EOF'
	iso_name="wasdjy"
	iso_label="WASDJY_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
	iso_publisher="wasdjy <https://github.com/artiimor/wasdjy>"
	iso_application="wasdjy install medium"
	file_permissions+=(["/usr/local/bin/wasdjy-install"]="0:0:755")
EOF

# gum: the installer's menus
echo gum >>"$prof/packages.x86_64"

# The installer on tty1, after releng's own .zlogin (accessibility, script= boot parameter)
echo '[[ "$(tty)" == /dev/tty1 ]] && wasdjy-install' >>"$prof/airootfs/root/.zlogin"

# Safe graphics: the same entry with nomodeset, for GPUs whose kernel driver hangs the console
# (e.g. some NVIDIA on nouveau). UEFI (systemd-boot) and BIOS (syslinux)
entries="$prof/efiboot/loader/entries"
sed -e 's/^title .*/& (safe graphics)/' -e 's/^sort-key .*/sort-key 01b/' -e 's/^options .*/& nomodeset/' \
	"$entries/01-archiso-linux.conf" >"$entries/01b-archiso-linux-nomodeset.conf"
cat >>"$prof/syslinux/archiso_sys-linux.cfg" <<-'EOF'

	LABEL archnomodeset
	MENU LABEL Arch Linux install medium (%ARCH%, BIOS, safe graphics)
	LINUX /%INSTALL_DIR%/boot/%ARCH%/vmlinuz-linux
	INITRD /%INSTALL_DIR%/boot/%ARCH%/initramfs-linux.img
	APPEND archisobasedir=%INSTALL_DIR% archisosearchuuid=%ARCHISO_UUID% nomodeset %KERNEL_PARAMS%
EOF

mkdir -p "$ISO/out"
mkarchiso -v -w "$work/build" -o "$ISO/out" "$prof"
[[ -n "${OWNER:-}" ]] && chown -R "$OWNER" "$ISO/out"
ls -lh "$ISO/out"
