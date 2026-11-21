---
id: doc-4
title: "Build and release"
type: guide
---

Requirements: macOS 26+, Xcode or Command Line Tools (Swift 5.10+). Setup steps for users: the README.

## Scripts

| Command | Does |
| --- | --- |
| `swift build -c release` | Compile only |
| `scripts/setup-signing.sh` | Once: creates the local signing certificate |
| `scripts/build.sh` | Builds and signs `build/Start Menu.app` |
| `scripts/install.sh` | Build, copy to /Applications, launch |
| `scripts/uninstall.sh` | Removes app, LaunchAgent and Accessibility entry |
| `scripts/package.sh` | Zip, notarized |
| `scripts/dmg/make-dmg.sh` | DMG laid out by the Finder |
| `scripts/release.sh <version> "<notes>"` | Full release (below) |
| `scripts/screenshots.sh` | Regenerates website images |
| `scripts/make-icon.sh` | App icon |

## Signing

- "Developer ID Application" identity when present: hardened runtime, `Resources/StartMenu.entitlements` (Apple events).
- Otherwise the self-signed "Mac Start Menu Local Signing" certificate, so Accessibility survives rebuilds. Ad-hoc signing means re-granting it each build.
- Notarization uses the `notary` keychain profile (`NOTARY_PROFILE` to override).

## Release

`scripts/release.sh <version> "<notes>"`:

1. Sets `CFBundleShortVersionString` in `Resources/Info.plist` and `softwareVersion` in the website pages; commits and pushes.
2. Builds and notarizes DMG and zip.
3. Creates the GitHub release `v<version>` with `Start-Menu.dmg` and `Start-Menu.zip` (the website's Download button points to it).
4. Bumps version and sha256 of the cask in `corentin-gautier/homebrew-tap` (`~/Projects/homebrew-tap`, `TAP_DIR` to override).

## Website screenshots

- `scripts/screenshots.sh` regenerates `docs/img` (`glass-categories`, `glass-search`, `classic-list` webp, `og.jpg`) from the installed app; run `scripts/install.sh` first.
- Runs the app in demo mode (`STARTMENU_DEMO*`: generic account and recent files, pre-filled search, gradient backdrop), sets fixed pins and style, restores the user's defaults at the end.
- To change the shots, edit the script.

## Checking a change

No tests. `scripts/install.sh`, then `open "/Applications/Start Menu.app"` and `screencapture -x <file>`.
