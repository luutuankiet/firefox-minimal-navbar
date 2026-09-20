---
name: codebase-map
description: Where behaviour lives in this repo -- a per-area map of which files own what, so you can open the right file instead of searching for it. Use before hunting for where something is implemented, before adding a script, and when a change seems to need edits in more places than expected.
---

# Where things live

This repo is small but its key behaviour lives in files that interact with
the Firefox app bundle in non-obvious ways. The pages below map each area.

**Pick the area, open that one page, then go straight to the file.** Do not
read every page -- that defeats the point.

<!-- BEGIN GENERATED INDEX -- edit the pages, not this block -->

## Where things live

One page per area of the system. Read before going looking for where
something is implemented.

| page | covers | verified |
|---|---|---|
| [autoconfig runtime](../../../docs/architecture/autoconfig-runtime.md) | how Firefox loads autoconfig.cfg, what APIs are available, and how userChromeJS scripts reach the browser | 2026-09-20 |

<!-- END GENERATED INDEX -->

The same table, browsable, is [docs/README.md](../../../docs/README.md).

## How to read a line range

Every entry is `file -- lines -- what lives there`. **The line numbers are a
starting point, not an address.** They drift with every commit that touches the
file above them, and nothing regenerates them.

So: jump to roughly that line, confirm by what the code says, not by the
number. If a range is off by more than a screen, fix it in the page and
re-date it.

The largest files here are `userChromeJS/install-autoconfig.sh` (~60 lines)
and `userChromeJS/fixed-window-size.uc.js` (~40 lines). Neither is big enough
to need line-range navigation -- open the file and read it.

## What this map does not tell you

It tells you **where**, not **why it is dangerous**. The most fragile path in
this repo is anything touching the autoconfig context: APIs that appear to
work silently fail. Those are catalogued by symptom in the `repo-maintenance`
skill and in [docs/README.md](../../../docs/README.md). Before changing any
`autoconfig.cfg` content or adding a new `.uc.js` script, look there first.

## Keeping it accurate

- **Re-date what you touch.** If you worked in an area and the page was right,
  bump `verified:`. If it was wrong, fix it and bump.
- **Add an area when you create one, not later.**

To add a page: frontmatter `title`, `covers`, `verified`. Then run
`scripts/gen-docs-index.sh`. The block above is generated -- hand edits to it
are overwritten.
