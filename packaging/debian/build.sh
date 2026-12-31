#!/usr/bin/env bash
# Builds the .deb from the checkout it sits in: ./build.sh 2026.12.26 [output folder]

set -euo pipefail

version=${1:?Usage: build.sh <version> [output folder]}
out=$(realpath -- "${2:-.}")
cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.."

root=$(mktemp -d)
trap 'rm -rf -- "$root"' EXIT
chmod 755 "$root"

install -d "$root/DEBIAN" "$root/usr/share/icons"
cp -RP Kaze-{dark,light,twilight}{,-sidebar} "$root/usr/share/icons/"
chmod -R u=rwX,go=rX "$root/usr"
install -Dm644 packaging/debian/copyright "$root/usr/share/doc/kaze-icon-theme/copyright"

cat > "$root/DEBIAN/control" <<EOF
Package: kaze-icon-theme
Version: $version
Architecture: all
Maintainer: niruxx <niruxx@users.noreply.github.com>
Installed-Size: $(du -sk "$root/usr" | cut -f1)
Depends: hicolor-icon-theme
Recommends: breeze-icon-theme
Section: x11
Priority: optional
Homepage: https://github.com/2O48/Kaze
Description: Refresh of the KDE Breeze icons
 Kaze is an unofficial refresh of KDE's Breeze icons. It comes in dark, light
 and twilight variants.
EOF

dpkg-deb --root-owner-group -Zxz --build "$root" "$out/kaze-icon-theme_${version}_all.deb"
