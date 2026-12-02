#!/bin/sh
# Builds Tint.app (release, stripped, ad-hoc signed).
set -e
cd "$(dirname "$0")"
APP=build/Tint.app
rm -rf build && mkdir -p "$APP/Contents/MacOS"
swiftc -O -swift-version 5 -target arm64-apple-macos13 main.swift -o build/tint-arm64
swiftc -O -swift-version 5 -target x86_64-apple-macos13 main.swift -o build/tint-x86
lipo -create build/tint-arm64 build/tint-x86 -output "$APP/Contents/MacOS/Tint"
rm build/tint-arm64 build/tint-x86
strip -x "$APP/Contents/MacOS/Tint"
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Tint</string>
<key>CFBundleIdentifier</key><string>org.local.tint</string>
<key>CFBundleExecutable</key><string>Tint</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
EOF
codesign --force -s - "$APP"
du -sh "$APP"
