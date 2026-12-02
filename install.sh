#!/bin/sh
# Installs the latest Tint release into /Applications.
# Usage: curl -fsSL https://raw.githubusercontent.com/tanishenigma/tint/main/install.sh | sh
set -e

URL="https://github.com/tanishenigma/tint/releases/latest/download/Tint.zip"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "Downloading Tint..."
curl -fsSL "$URL" -o "$TMP/Tint.zip"
ditto -x -k "$TMP/Tint.zip" "$TMP"

pkill -x Tint 2>/dev/null || true
rm -rf /Applications/Tint.app
mv "$TMP/Tint.app" /Applications/

# The app is not notarized; clear quarantine so Gatekeeper does not block it.
xattr -dr com.apple.quarantine /Applications/Tint.app 2>/dev/null || true

open /Applications/Tint.app
echo "Tint installed. Look for the eyedropper icon in your menu bar."
