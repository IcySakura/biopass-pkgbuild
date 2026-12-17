#!/usr/bin/env bash
# Build and check the package in a throwaway Arch container (run as root there).
# Locally: podman run --rm -v "$PWD:/repo:ro" docker.io/library/archlinux:base-devel /repo/ci-build.sh
set -euo pipefail
src=$(cd "$(dirname "$0")" && pwd)
pacman -Syu --noconfirm --needed git >/dev/null
useradd -m builder
echo 'builder ALL=(ALL) NOPASSWD: /usr/bin/pacman' > /etc/sudoers.d/builder
cp -r "$src/biopass" /home/builder/pkg && chown -R builder: /home/builder/pkg
cd /home/builder/pkg
runuser -u builder -- makepkg --printsrcinfo | diff - .SRCINFO
runuser -u builder -- makepkg -s --noconfirm
pkg=$(ls biopass-*.pkg.tar.zst)
for f in usr/lib/security/libbiopass_pam.so usr/bin/biopass-helper; do
  bsdtar -tf "$pkg" | grep -qx "$f" || { echo "missing from package: $f"; exit 1; }
done
pacman -U --noconfirm "$pkg" >/dev/null
if ldd /usr/lib/security/libbiopass_pam.so /usr/bin/biopass-helper | grep 'not found'; then exit 1; fi
echo "OK: $pkg"
