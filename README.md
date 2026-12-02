# Tint

Tiny macOS menu bar color picker. Pick a color anywhere on screen with a global shortcut; it is copied to the clipboard in your chosen format.

- Menu bar icon with recent picks (click to copy again)
- Formats: HEX, hex, bare HEX, rgb(), rgba(), hsl(), SwiftUI, NSColor, UIColor, Flutter
- Global shortcut presets (default ⌃⌥C)
- Optional Dock mode instead of menu bar
- ~300 KB universal binary, no dependencies

## Build

```sh
./build.sh
cp -r build/Tint.app /Applications/
```

Requires macOS 13+ and Xcode command line tools.
