---
id: doc-3
title: "Architecture"
type: specification
---

Swift package (`Package.swift`, tools 5.10, Swift 5 mode), one executable target in `Sources/StartMenu`, AppKit + SwiftUI, no Xcode project. Resources: `Resources/` (Info.plist, entitlements, icon, `*.lproj`).

## Flow

```mermaid
flowchart LR
  K["CommandKeyMonitor<br/>CGEventTap"] --> P["StartPanelController<br/>NSPanel"]
  P --> M["StartMenuModel<br/>sections, rows"]
  M --> V["StartMenuView<br/>SwiftUI"]
  S["Catalogs and sources"] --> M
```

## Main types

| Type | Role |
| --- | --- |
| `CommandKeyMonitor` | Listen-only event tap (needs Accessibility). Fires on a lone tap of the `TriggerKey`; side keys told apart by key code |
| `AppleMenuClickMonitor` | Optional; the only tap that blocks events: left clicks over the Apple logo of the on-screen menu bar |
| `StartPanelController` | Owns the borderless, non-activating `StartPanel` (`.popUpMenu` level), top-left of the screen under the mouse; arrows, Return, Escape, ⌘Q via a local key monitor; hides on `windowDidResignKey` |
| `StartMenuModel` | Builds `sections` (each with a `SectionStyle`: tiles, rows, two columns) from the query or `SortMode`; a flat result list plus `rows` drive arrow navigation; pin drag (`dragPin`) |
| `StartMenuView` | One layout, two `UIStyle`s (`.glass`, `.classic`); `ResultView` draws every result kind |
| `Hover.swift` | Hand-made hover: `.hoverFrame(id)` → `HoverRegistry`, `TrackingHostingView` reports the mouse |

## Data sources

| Type | Source |
| --- | --- |
| `AppCatalog` | App folders read directly, never Spotlight |
| `AppCategory` | Bundle ID rules, then `LSApplicationCategoryType`, then install folder |
| `SettingsCatalog` | Hand-written list of System Settings extension bundle IDs with EN/FR keywords; `SystemPaneNames` reads localized names from macOS |
| `FolderCatalog` | Standard folders |
| `RecentFiles` | `NSMetadataQuery` on `kMDItemLastUsedDate` |
| `ShortcutCatalog` | `shortcuts list` / `run` |
| `Calculator` | Hand-written parser (no `NSExpression`) |
| `WebSearchEngine` | Engine list and URLs |
| `Search` | Normalization (case, diacritics, width) and scoring |
| `UsageStore` | App activations (NSWorkspace) for Recent / Most used; Spotlight usage only as fallback |
| `RunningApps` | Running dot, Quit / Force Quit |
| `UpdateChecker` | `CFBundleShortVersionString` vs latest GitHub release |

## System actions

| Type | Role |
| --- | --- |
| `SystemActions` | Restart, Shut Down, Log Out via loginwindow Apple events with confirmation; Lock via private `SACLockScreenImmediate`; Force Quit posts ⌥⌘⎋ |
| `AppUninstaller`, `Leftovers` | Uninstall to the Trash; Finder AppleScript fallback for protected items |
| `LoginItem` | `SMAppService.mainApp`, registered once |
| `Dock` | Hide the Dock option |

## Identity and pins

- View identities are `StartResult.id`, never indices (indices left stale tiles).
- Pins are `StartResult.id` strings; Finder drops become `file:` / `folder:` paths, never checked for existence (avoids privacy prompts).
