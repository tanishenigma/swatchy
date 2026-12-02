#!/bin/sh
# Builds Swatchy.app (release, stripped, ad-hoc signed).
set -e
cd "$(dirname "$0")"
APP=build/Swatchy.app
rm -rf build && mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp assets/Swatchy.icns "$APP/Contents/Resources/"
swiftc -O -swift-version 5 -target arm64-apple-macos13 main.swift -o build/swatchy-arm64
swiftc -O -swift-version 5 -target x86_64-apple-macos13 main.swift -o build/swatchy-x86
lipo -create build/swatchy-arm64 build/swatchy-x86 -output "$APP/Contents/MacOS/Swatchy"
rm build/swatchy-arm64 build/swatchy-x86
strip -x "$APP/Contents/MacOS/Swatchy"
cat > "$APP/Contents/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Swatchy</string>
<key>CFBundleIdentifier</key><string>org.local.swatchy</string>
<key>CFBundleIconFile</key><string>Swatchy</string>
<key>CFBundleExecutable</key><string>Swatchy</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.1.0</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
EOF
codesign --force -s - "$APP"
du -sh "$APP"
