#!/bin/sh
# Installs the latest Swatchy release into /Applications.
# Usage: curl -fsSL https://raw.githubusercontent.com/tanishenigma/swatchy/main/install.sh | sh
set -e

URL="https://github.com/tanishenigma/swatchy/releases/latest/download/Swatchy.zip"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

echo "Downloading Swatchy..."
curl -fsSL "$URL" -o "$TMP/Swatchy.zip"
ditto -x -k "$TMP/Swatchy.zip" "$TMP"

pkill -x Swatchy 2>/dev/null || true
rm -rf /Applications/Swatchy.app
mv "$TMP/Swatchy.app" /Applications/

# The app is not notarized; clear quarantine so Gatekeeper does not block it.
xattr -dr com.apple.quarantine /Applications/Swatchy.app 2>/dev/null || true

open /Applications/Swatchy.app
echo "Swatchy installed. Look for the eyedropper icon in your menu bar."
