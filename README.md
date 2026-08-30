# StickyDock

A native macOS sticky-notes app. Notes dock as thin colored tabs on the trailing edge of
the screen; hover to fan them out into labeled tabs, click one to open it in a floating
note-editor panel.

## Install

Grab the latest DMG from the [Releases page](https://github.com/mmynk/sticky-dock/releases),
open it, and drag StickyDock into Applications.

The build is unsigned and not notarized, so the first time you open it macOS will refuse
with something like "StickyDock can't be opened because it is from an unidentified
developer." To get past this (one-time only):

- Right-click (or Control-click) `StickyDock.app` in Applications, choose **Open**, then
  confirm **Open** in the dialog that appears, or
- Run `xattr -cr /Applications/StickyDock.app` in Terminal.

StickyDock is an accessory app — no Dock icon, no `Cmd+Q`. Quit it from the menu-bar icon's
**Quit StickyDock** item, and relaunch from Applications or Spotlight.

## Building from source

Requires Xcode and [xcodegen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
xcodegen generate
open StickyDock.xcodeproj
```

Or build from the command line:

```bash
xcodebuild -project StickyDock.xcodeproj -scheme StickyDock -configuration Debug build
```

See `AGENTS.md` for architecture notes and other dev commands.
