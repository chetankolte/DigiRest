# DigiRest

A small, native macOS menu-bar utility that reminds you to follow the 20–20–20 eye-break rule.

## Goals

- Native SwiftUI menu-bar popover
- Local macOS notifications every 20 minutes
- Start, pause, and restart controls
- No backend, account, analytics, network access, or third-party dependencies
- Small app bundle built with Swift Package Manager

## Requirements

- macOS 13 (Ventura) or later
- Apple's Swift toolchain and macOS SDK
- VS Code is optional as the editor; Xcode is not required for the command-line build workflow

Install Apple's Command Line Tools from Terminal:

```bash
xcode-select --install
```

Verify the active developer directory and Swift compiler:

```bash
xcode-select -p
swift --version
```

When using only Command Line Tools, the selected developer directory should normally be:

```text
/Library/Developer/CommandLineTools
```

## Open in VS Code

From this directory, run:

```bash
code .
```

## Build

```bash
swift build -c release
```

## Create the macOS app bundle

```bash
./Scripts/build.sh
```

The app bundle is created under the hidden `.build/app-bundle/DigiRest.app` directory so Spotlight is less likely to show a second copy.

## Build and install for the current user

```bash
./Scripts/build.sh --install
```

This installs the app into:

```text
~/Applications/DigiRest.app
```

The installer also stops any running DigiRest or DigiRest process and removes the previous `~/Applications/DigiRest.app` installation, if present. The first time you start reminders, macOS asks for notification permission.

## Uninstall

Quit DigiRest from its menu-bar popover, then run:

```bash
rm -rf "$HOME/Applications/DigiRest.app"
```

To remove the local build files as well, run this from the project directory:

```bash
rm -rf .build
```

## Notes

- The app is a menu-bar utility and is hidden from the Dock and Force Quit window via `LSUIElement`. This is normal for macOS agent apps. Quit it from the dashboard using **Quit DigiRest** (or `Command-Q` while the dashboard is open). If it becomes unresponsive, use Activity Monitor or `killall DigiRest` in Terminal.
- macOS delivers the repeating local notification. The app does not need a server or network connection.
- This initial version uses a fixed 20-minute interval. It does not detect screen activity or automatically pause when the Mac is locked.
- For a personal local build, the script uses ad-hoc code signing. It is not configured for App Store distribution or distribution to other people.
