# Clippy

A lightweight clipboard history manager that lives in the macOS menu bar.

## Features

- Keeps the last 200 things you copied (text, rich text, images, files)
- Press **⌥⌘V** anywhere to open a Liquid Glass picker at your mouse pointer
- Type to search, ↑/↓ to move, Return or click to paste into the app you were using
- Skips passwords and other copies marked as concealed by password managers
- History is saved between launches
- Optional launch at login

## Install

```bash
brew install --cask aryangp/tap/clippy
```

Requires macOS 26 (Tahoe) or later.

### First launch

Clippy is not notarized by Apple, so macOS will block it the first time.
Allow it in **System Settings → Privacy & Security → Open Anyway**, or run:

```bash
xattr -dr com.apple.quarantine /Applications/Clippy.app
```

To paste into other apps, Clippy needs **Accessibility** permission
(System Settings → Privacy & Security → Accessibility).
After updating Clippy, remove it from that list and add it again.

## Build from source

Open `Clippy.xcodeproj` in Xcode and run the `Clippy` scheme.
