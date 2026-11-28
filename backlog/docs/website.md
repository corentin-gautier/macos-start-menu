---
id: doc-6
title: "Website"
type: guide
---

The site in `docs/`, published at https://corentingautier.dev/macos-start-menu/. Static, hand-written, no build step.

## Pages

- One page per language: `docs/index.html` (English) and `docs/<lang>/index.html` (ar, bn, es, fr, hi, ja, pt, ru, zh), each with the full hreflang set, its own SoftwareApplication + FAQPage structured data and a language list in the footer. `docs/sitemap.xml` lists them all.
- The pages share one markup structure: a change to one is made to all ten (only the text differs). Arabic is `dir="rtl"`.
- `scripts/release.sh` updates `softwareVersion` in every page.

## Look

- Built on the shared design system (https://corentingautier.dev/design-system/, source in the portfolio repo): each page links `ds.css`, then `docs/style.css`, and the `lines.js` module (waves behind the hero title, two section rules). Dark only.
- `docs/style.css` holds only what is specific to the site: the keycaps (`.key`), the hero, the feature grid, the tips, the shortcuts table, the FAQ, the install steps and commands. Everything else (tokens, grid, header, type, chips, rows, cards, lists, footer) comes from the system: use its classes rather than adding CSS.
- Layout follows the system: 12-column grid, `.sec-head` opening every section, secondary content on the column 7 axis. Use logical properties so Arabic mirrors.
- `docs/src/og.html` renders `docs/img/og.jpg` (see Build and release › Website screenshots).
