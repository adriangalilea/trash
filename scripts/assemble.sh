#!/bin/sh
# Assemble only a build product. Installation signs a private copy.
#   scripts/assemble.sh <destination.app>     (VERSION in the environment;
#   BUNDLE_ID too when it is to be someone other than garden.untitled.trash)
# The bundle is the command itself (Contents/MacOS/trash) wearing an identity
# macOS can grant Full Disk Access to: when a terminal may not read the Trash,
# the command runs again as this app (Sources/trash/AsApp.swift).
set -e
dest="$1"
[ -n "$dest" ] || { echo "usage: scripts/assemble.sh <destination.app>"; exit 1; }
[ -n "$VERSION" ] || { echo "VERSION is not set"; exit 1; }
case "${BUNDLE_ID:-garden.untitled.trash}" in
  garden.untitled.trash) name=trash ;;
  garden.untitled.trash.dev) name="trash Dev" ;;
  *) echo "Unsupported trash bundle identifier" >&2; exit 1 ;;
esac
[ "$dest" = "dist/trash.app" ] && [ ! -L dist ] || { echo "Expected dist/trash.app in the checkout" >&2; exit 1; }
rm -rf "$dest"
mkdir -p "$dest/Contents/MacOS" "$dest/Contents/Resources"
ditto .build/release/trash "$dest/Contents/MacOS/trash"
# What the packages it links open at run time. A program that misses one stops
# the first time it reads it.
cp -R .build/release/*.bundle "$dest/Contents/Resources/"
ditto Resources/trash.icns"$dest/Contents/Resources/trash.icns"
# The glass icon (CFBundleIconName); the icns above is its flat fallback.
ditto Resources/Assets.car "$dest/Contents/Resources/Assets.car"
sed -e "s|__VERSION__|$VERSION|g" -e "s|__BUNDLE_ID__|${BUNDLE_ID:-garden.untitled.trash}|g" \
  bundle/Info.plist.in > "$dest/Contents/Info.plist"
plutil -replace CFBundleName -string "$name" "$dest/Contents/Info.plist"
