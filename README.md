<p align="center"><img src="assets/icon.png" width="128" alt="Swatchy app icon"></p>

# Swatchy: Free Menu Bar Color Picker for macOS

**Swatchy** is a free, simple and very light **color picker for Mac** that lives in your menu bar. Press a global keyboard shortcut, click any pixel on screen, and the color is copied to your clipboard as **HEX, RGB, HSL, SwiftUI, UIColor, NSColor or Flutter** code.

![Swatchy demo: picking a color from the screen and copying its HEX code from the macOS menu bar](assets/demo.gif)

Free and open source. Simple, with no setup and no account. Very light: a ~300 KB native universal binary for Apple Silicon and Intel, with no dependencies and no tracking.

## Install

Paste this in Terminal:

```sh
curl -fsSL https://raw.githubusercontent.com/tanishenigma/swatchy/main/install.sh | sh
```

That's it. Swatchy is installed to `/Applications` and opens in your menu bar.


### Other ways to install


**Homebrew**

```sh
brew tap tanishenigma/swatchy https://github.com/tanishenigma/swatchy
brew install --cask swatchy
```

If Homebrew asks you to trust the tap, run `brew trust tanishenigma/swatchy` and install again.

**Manual download**

Download `Swatchy.zip` from the [latest release](https://github.com/tanishenigma/swatchy/releases/latest), unzip it, and drag `Swatchy.app` to `/Applications`. On first launch, right-click it and choose **Open**.

</details>

## Features

- **Pick a color from anywhere on screen**: the native macOS eyedropper works across all apps, windows and displays.
- **Copy to clipboard instantly** in your chosen format.
- **Color history in the menu bar**: recent picks with swatches. Click one to copy it again.
- **Global keyboard shortcut**: choose a preset (default `⌃⌥C`) or record your own custom shortcut.
- **Many color formats**:

  | Format | Example |
  | --- | --- |
  | HEX | `#FF8800` |
  | hex (lowercase) | `#ff8800` |
  | HEX without `#` | `FF8800` |
  | RGB | `rgb(255, 136, 0)` |
  | RGBA | `rgba(255, 136, 0, 1)` |
  | HSL | `hsl(32, 100%, 50%)` |
  | SwiftUI | `Color(red: 1.000, green: 0.533, blue: 0.000)` |
  | NSColor | `NSColor(srgbRed: 1.000, green: 0.533, blue: 0.000, alpha: 1)` |
  | UIColor | `UIColor(red: 1.000, green: 0.533, blue: 0.000, alpha: 1)` |
  | Flutter | `Color(0xFFFF8800)` |

- **Menu bar or Dock mode**: run it as a menu bar app, or as a normal Dock app.
- **Adjustable history size** (1–30 colors) and optional sound on copy.
- **Tiny and fast**: native Swift (AppKit + SwiftUI), launches instantly.

## Usage

1. Press your shortcut (default `⌃⌥C`), or click the eyedropper icon in the menu bar and choose **Pick Color**.
2. Click any pixel on screen.
3. Paste. The color is already on your clipboard.

Open **Settings…** from the menu bar icon to change the copy format, the shortcut, the history size and the menu bar mode.

## Who it's for

Swatchy suits web developers, iOS and macOS developers, Flutter developers, and UI/UX designers. Use it when you need a quick **HEX color picker**, a **screen color picker**, or an **eyedropper tool for macOS** without opening a full design app.

## Requirements

- macOS 13 Ventura or later
- Apple Silicon or Intel Mac

## Build from source

Requires Xcode command line tools.

```sh
git clone https://github.com/tanishenigma/swatchy.git
cd swatchy
./build.sh
cp -r build/Swatchy.app /Applications/
```

## FAQ

**Is Swatchy free?**
Yes. Swatchy is free and open source.

**Does Swatchy need screen recording permission?**
macOS may ask the first time you pick a color. Allow it so the eyedropper can read screen pixels.

**How do I change the keyboard shortcut?**
Open **Settings…**, then choose a preset under **Global shortcut**, or choose **Custom…** and press your key combination.

**How do I uninstall Swatchy?**
Delete `Swatchy.app` from `/Applications`.

## Keywords

mac color picker, macos color picker, menu bar color picker, hex color picker, screen color picker, eyedropper for mac, color picker app, rgb color picker, hsl color picker, swiftui color picker, free color picker mac
