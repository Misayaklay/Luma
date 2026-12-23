#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
./test.sh
app=dist/Luma.app
mkdir -p dist .build
if [[ -e "$app" ]];then mv "$app" "$(mktemp -d .build/previous.XXXXXXXX)/Luma.backup";fi
mkdir -p "$app/Contents/"{MacOS,Resources}
cp Info.plist "$app/Contents/"
clang -Wall -Werror -O2 -fobjc-arc -mmacosx-version-min=14.0 -arch arm64 -arch x86_64 main.m -framework Cocoa -framework Carbon -framework ServiceManagement -framework ImageIO -o "$app/Contents/MacOS/Luma"
for mode in '' Dark;do cp "Design/KeyStroke/ICNS/J8$mode.icns" "$app/Contents/Resources/Luma$mode.icns";done
./sign-build.sh
