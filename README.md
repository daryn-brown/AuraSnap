# ✨ AuraSnap

AuraSnap is a lightweight macOS window manager built for people who want fast, predictable window snapping without a heavy desktop overlay.

It runs as a background-only menu bar app, listens for global shortcuts, and uses native macOS Accessibility APIs to move and resize windows with minimal overhead.

## 🚀 What It Does

- 🧲 Snap the frontmost window to the left half of the screen
- 🧲 Snap the frontmost window to the right half of the screen
- 🧲 Snap the frontmost window to the top half of the screen
- 🧲 Snap the frontmost window to the bottom half of the screen
- 🎛️ Adjust window gap spacing from Preferences
- 🧠 Remember recent layout actions for lightweight history
- 🍎 Stay out of the Dock as a background-only menu bar agent

## ⌨️ Default Shortcuts

AuraSnap uses:

- `Command + Option + Left Arrow`
- `Command + Option + Right Arrow`
- `Command + Option + Up Arrow`
- `Command + Option + Down Arrow`

## 🪶 Why AuraSnap

- Native AppKit architecture
- Accessibility-first window control
- No polling loop
- Background-only `LSUIElement` app
- Built with modern Swift Concurrency
- Designed for low idle CPU and tight memory usage

## 🛠️ Current Status

AuraSnap currently includes the first working vertical slice:

- Menu bar control surface
- Preferences window
- Accessibility permission flow
- Global shortcut monitoring
- Native screen geometry calculations
- Frontmost window snapping via `AXUIElement`

## 📸 How It Works

1. Launch AuraSnap.
2. Grant Accessibility access when prompted.
3. Use the keyboard shortcuts to snap the active window instantly.
4. Open Preferences to tune the gap size.

## 🔐 Permissions

AuraSnap needs macOS Accessibility permission to control other app windows.

If access has not been granted yet, AuraSnap can:

- prompt for permission
- open the correct System Settings pane

## 🧭 Roadmap

- 🗂️ Smarter layout presets
- 🪟 Multi-window workflows
- 🧩 App-aware snapping suggestions
- ⚡ More layout shapes and custom bindings
- 💾 Expanded layout history and restore actions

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

## ❤️ Built for macOS

AuraSnap is intentionally focused on native macOS behavior, performance, and predictable window control with no third-party windowing layer in the middle.
