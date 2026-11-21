---
id: doc-2
title: "Features"
type: specification
---

For users: background agent app, no Dock icon. macOS 26+. Languages: en, zh-Hans, hi, es, ar, fr, bn, pt, ru, ja (follows the Mac).

## Opening

- Lone tap of the trigger key (press and release within 0.45 s, no other key, click or modifier).
- Trigger keys: either ⌘ (default), right ⌘, left ⌘, either ⌥, right ⌥, 🌐 Globe.
- Option "Open on Apple Menu Click": a click on the Apple logo opens the menu instead; ⌥-click gives the real Apple menu. Off by default.
- With the app running, `open "/Applications/Start Menu.app"` also shows it.

## What the panel shows

- Pinned items, then recent files (last 30 days), then apps.
- Apps read from the app folders (no Spotlight noise). Grid or list (list shows the category).
- Dot under running apps; right-click: Quit, Force Quit.
- Bottom bar: account with avatar (opens Users & Groups), Lock, Log Out; App Store, Activity Monitor, Force Quit, System Settings, About This Mac; Sleep, Restart, Shut Down.
- Two styles: Liquid Glass (default) or Classic (flat fills).

## Search

The field is focused on open. Sources:

| Source | Notes |
| --- | --- |
| Apps | Ranked: exact, prefix, word prefix, initials, substring, then fuzzy (in-order letters, fewer gaps first) |
| System Settings panes | Hand-written list, EN and FR keywords ("wifi", "mode sombre") |
| Folders | Home, Desktop, Documents, Downloads, iCloud Drive, Trash…; French names work |
| Recent files | Desktop/Documents/Downloads only after the user grants folder access from the settings menu |
| Calculator | `12*7`, `2^10`, `20% of 85`; Return copies the result |
| Shortcuts | Run without opening the Shortcuts app |
| Search the web | Google default; other engines and AI assistants in the settings menu |
| Search files | Opens a Finder search on names and contents |

## Sorts

A–Z, Recent (Today, This week…), Most used, Categories. "Show Hidden Apps" in the sort menu lists hidden apps dimmed.

## Per-item actions (right-click)

- Pin / unpin (apps, settings, folders, files, shortcuts). Finder drop onto the menu pins too; drag a pin onto another to reorder.
- Rename an app (search finds both names; empty name restores).
- Hide an app (system apps can be hidden, not deleted).
- Show in Finder.
- Uninstall: confirmation inside the panel, quit if running, app and its `~/Library` leftovers to the Trash. Not for system apps; `/Library` untouched.

## Settings menu

Style, recent files access, web search engine, trigger key, Apple logo click, Open at Login, Hide the Dock (very long reveal delay; turning it off restores the previous Dock setting).

## Keys

| Key | Action |
| --- | --- |
| Trigger key alone | Open / close |
| Type | Search |
| Arrows | Move through results |
| Return | Open selection |
| Escape, click outside | Close |
| ⌘Q (open) | Quit the app |

## Updates and first launch

- Checks GitHub for a newer release at launch and once a day; a dot on the settings button links to it.
- First launch: registers as a login item, shows an onboarding card until Accessibility is granted, then a "ready" step. No restart needed.
