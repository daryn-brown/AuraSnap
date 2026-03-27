# ✨ AuraSnap

<p align="center">
  <a href="https://github.com/daryn-brown/AuraSnap/releases/latest/download/AuraSnap-macOS.dmg">
    <img src="https://img.shields.io/badge/Download-Latest%20macOS%20DMG-0A84FF?style=for-the-badge&logo=apple" alt="Download AuraSnap for macOS">
  </a>
  <a href="https://github.com/daryn-brown/AuraSnap/releases">
    <img src="https://img.shields.io/badge/View-All%20Releases-1F2937?style=for-the-badge&logo=github" alt="View AuraSnap releases">
  </a>
</p>

AuraSnap is a lightweight macOS window manager built for people who want fast, predictable window snapping without a heavy desktop overlay.

It runs as a background-only menu bar app, listens for global shortcuts, and uses native macOS Accessibility APIs to move and resize windows with minimal overhead.

Minimum supported OS: macOS 15.0

## 🚀 What It Does

- 🧲 Snap the frontmost window to left, right, top, and bottom halves
- 🧲 Snap the frontmost window into all four screen quarters
- 🗖 Maximize the active window
- 🎯 Center the active window in a 70% layout
- ↩️ Restore the most recent snapped window to its previous frame
- 🎛️ Adjust window gap spacing from Preferences
- 🧠 Remember recent layout actions for lightweight history
- 🍎 Stay out of the Dock as a background-only menu bar agent

## ⌨️ Default Shortcuts

Half layouts:

- `Command + Option + Left Arrow`
- `Command + Option + Right Arrow`
- `Command + Option + Up Arrow`
- `Command + Option + Down Arrow`

Quarter layouts:

- `Command + Option + Shift + Left Arrow` for top-left
- `Command + Option + Shift + Up Arrow` for top-right
- `Command + Option + Shift + Down Arrow` for bottom-left
- `Command + Option + Shift + Right Arrow` for bottom-right

Utility actions:

- `Command + Option + Return` to maximize
- `Command + Option + C` to center the active window
- `Command + Option + Z` to restore the previous frame

## 🪶 Why AuraSnap

- Native AppKit architecture
- Accessibility-first window control
- No polling loop
- Background-only `LSUIElement` app
- Built with modern Swift Concurrency
- Designed for low idle CPU and tight memory usage

## 📦 Downloading AuraSnap

The button at the top of this README points to the latest packaged macOS DMG from GitHub Releases.

Current tester flow:

- Download `AuraSnap-macOS.dmg`
- Open the DMG
- Drag `AuraSnap.app` into `Applications`
- Launch the app and grant Accessibility access

Important first-run note:

- The automated release package is currently a tester build and is not notarized yet
- macOS may warn the first time it is opened
- If that happens, right-click `AuraSnap.app`, choose `Open`, and confirm once

## 🛠️ Current Status

AuraSnap currently includes:

- Menu bar control surface
- Preferences window
- Accessibility permission flow
- Native global shortcut monitoring
- Native screen geometry calculations
- Frontmost window snapping via `AXUIElement`
- Half, quarter, maximize, center, and restore actions
- Lightweight layout history stored in user defaults

## 📸 How It Works

1. Launch AuraSnap.
2. Grant Accessibility access when prompted.
3. Use the keyboard shortcuts to snap the active window instantly.
4. Use restore to jump the last snapped window back to its prior frame.
5. Open Preferences to tune the gap size or trigger layouts manually.

## 🔐 Permissions

AuraSnap needs macOS Accessibility permission to control other app windows.

If access has not been granted yet, AuraSnap can:

- prompt for permission
- open the correct System Settings pane

## 🧭 Roadmap

- 🪟 Multi-window workflows
- 🧩 App-aware snapping suggestions
- ⚡ Custom bindings
- 💾 Expanded layout history
- 🖥️ Better multi-display awareness

## 🏗️ Development

Requirements:

- Xcode
- macOS with Accessibility enabled for the app

Build from the command line:

```bash
DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer \
xcodebuild -project AuraSnap.xcodeproj \
  -scheme AuraSnap \
  -configuration Debug \
  build
```

Package a shareable DMG locally:

```bash
chmod +x scripts/package_release.sh
./scripts/package_release.sh
```

This creates:

```text
dist/AuraSnap-macOS.dmg
```

For CI and GitHub Releases, the repo includes `.github/workflows/package-release.yml`, which builds the app on macOS and uploads the DMG as a release asset.

## ❤️ Built for macOS

AuraSnap is intentionally focused on native macOS behavior, performance, and predictable window control with no third-party windowing layer in the middle.
