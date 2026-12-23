#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ "${1:-}" != --package-only ]]; then ./build.sh; fi
version=$(plutil -extract CFBundleShortVersionString raw Info.plist)
name="Luma-$version-macOS-universal.dmg"
stage=$(mktemp -d "$PWD/.build/image.XXXXXXXX")
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/root"
ditto --norsrc dist/Luma.app "$stage/root/Luma.app"
ln -s /Applications "$stage/root/Applications"
cp README.md "$stage/root/使用说明.txt"

hdiutil create -quiet -fs HFS+ -format UDZO -volname "Luma $version" -srcfolder "$stage/root" "$stage/$name"
hdiutil verify -quiet "$stage/$name"
mv "$stage/$name" "dist/$name"
(cd dist && shasum -a 256 "$name" > "$name.sha256" && shasum -a 256 -c "$name.sha256")
