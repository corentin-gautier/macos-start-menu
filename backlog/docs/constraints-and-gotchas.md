---
id: doc-5
title: "Constraints and gotchas"
type: other
---

## Never the active app

The panel is non-activating, so Start Menu never becomes the active app. Consequences:

- Native tooltips don't show: `TooltipLayer` draws them from the hover frames.
- `NSAlert` gets no keyboard: confirmations are drawn inside the panel.
- SwiftUI `onHover` drops out after menus: hover is hit-tested by hand (`Hover.swift`). Don't use `onHover`.

## Scrolling performance

- Icons rasterized once to a 2x bitmap (`IconCache`, preloaded in the background).
- Hover frames via `onGeometryChange` into a plain registry, not preferences.
- Glass highlight only behind the active tile.
- Keep per-tile work out of the scroll path.

## Pins and drag

- Nothing drags out of the menu; pinning is by context menu or Finder drop.
- Pin reordering is a hand-made `DragGesture` (hidden tile, floating copy, live moves hit-tested on hover frames). An AppKit drag session lagged on drop and broke the next drag.

## Privacy prompts

- Spotlight hides Desktop/Documents/Downloads until the app has folder access.
- File icons come from the type, never the file: no access prompt.
- Pinned paths are never checked for existence.

## Power actions

- Use loginwindow events `logo`, `rrst`, `rsdn` (show the system confirmation). Never `rlgo`, `rest`, `shut`: they act without confirmation.
- First Restart / Shut Down: macOS may ask to let Start Menu control "loginwindow".

## Uninstall matching

Leftovers in `~/Library` match:

- the bundle ID, exact or `id.` prefix, unless another installed app owns the longer ID;
- or, in Application Support, Caches and Logs only, the exact app name (4+ chars, generic vendor names excluded).

Everything goes to the Trash. Keep matching strict: a false positive deletes another app's data.

## Localization

- Every UI string goes through `L("English text")` or a SwiftUI literal.
- `Resources/<lang>.lproj/Localizable.strings`, keys = English text, ten languages. A new string goes in all ten files.
- Pane names come from the System Settings extensions' `InfoPlist.loctable`.
- Website: one page per language in `docs/<lang>/` with hreflang links.

## Swift

- Swift 5 language mode (tools 5.10).
- Long chained closures can hit the type-checker time limit: split them.

## Other

- `README.md` is for users; implementation notes stay out of it.
- Accessibility is needed for the key tap and for posting ⌥⌘⎋.
