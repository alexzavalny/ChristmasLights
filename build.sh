#!/bin/sh
set -eu
cd "$(dirname "$0")"
app="Christmas Lights.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
swiftc -O -target "$(uname -m)-apple-macosx14.0" main.swift Lights.swift ModeSwitch.swift -o "$app/Contents/MacOS/ChristmasLights"
xcrun actool "$PWD/AppIcon.icon" --platform macosx --minimum-deployment-target 14.0 \
    --app-icon AppIcon --compile "$PWD/$app/Contents/Resources" \
    --output-partial-info-plist "$PWD/$app/Contents/Info.plist"
/usr/libexec/PlistBuddy -c 'Merge Info.plist' "$app/Contents/Info.plist"
cp LightsTemplate.svg "$app/Contents/Resources/"
codesign --force --sign - "$app"
