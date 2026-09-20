# AGENTS.md

Context for AI agents working on this repo.

## What this repo is

A Firefox profile customization kit. Everything here goes into
`<profile>/chrome/` or into the Firefox app bundle. There are two layers:

1. **userChrome.css** — a pure CSS stylesheet that hides the navigation
   toolbar at rest and shows it on hover. No build step, no extensions.
   Firefox reads it at startup when
   `toolkit.legacyUserProfileCustomizations.stylesheets` is `true`.

2. **userChromeJS** — privileged JavaScript that runs inside Firefox via
   the autoconfig mechanism. Scripts live in `<profile>/chrome/*.uc.js`
   and are loaded by a generic loader installed into the Firefox app
   bundle. The loader is wiped on every Firefox update and must be
   reinstalled.

## Repo layout

```
firefox-minimal-navbar/
├── userChrome.css                        # toolbar auto-hide CSS
├── userChromeJS/
│   ├── fixed-window-size.uc.js           # forces new windows to 900×900
│   └── install-loader.sh                 # installs autoconfig into Firefox.app
├── README.md
├── AGENTS.md                             # this file
└── LICENSE                               # MPL-2.0
```

## How the autoconfig / userChromeJS loader works

Firefox's autoconfig mechanism:

1. `Firefox.app/Contents/Resources/defaults/pref/autoconfig.js`
   — a pref file that tells Firefox to load `autoconfig.cfg`.
   Sets three prefs:
   - `general.config.filename` = `"autoconfig.cfg"`
   - `general.config.obscure_value` = `0`
   - `general.config.sandbox_enabled` = `false`

2. `Firefox.app/Contents/Resources/autoconfig.cfg`
   — runs at app startup with chrome privileges. Our version enumerates
   `<profile>/chrome/*.uc.js` and loads each via
   `Services.scriptloader.loadSubScript()`.

3. `<profile>/chrome/fixed-window-size.uc.js` (and any future `.uc.js`)
   — the actual scripts. They run in the autoconfig's global scope at
   startup time, with access to `Services`, `Ci`, `Cu`, etc.

**The files in step 1 and 2 live inside the app bundle** and are destroyed
by Firefox updates. `install-loader.sh` recreates them. The `.uc.js` files
in the profile's `chrome/` directory are NOT affected by updates.

## Target profile

Active profile on the author's machine:

```
~/Library/Application Support/Firefox/Profiles/gnhr1xsx.default-release-1735618853380
```

## fixed-window-size.uc.js — design decisions

- **900×900 fixed size** for new browser windows (Cmd+N, open-in-new-window).
- **First browser window is exempt** — it keeps its startup/restored size
  so the main working window stays large.
- **Non-browser windows are exempt** — popups, DevTools, bookmarks manager,
  etc. keep their natural sizes.
- Detection uses `windowtype="navigator:browser"` on the document element
  and a `firstBrowserWindowSeen` flag.
- The observer is registered via `Services.obs.addObserver` on the
  `"domwindowopened"` topic, which fires for every new chrome window.
- Resize happens on `DOMContentLoaded` (after the document element has its
  attributes but before the window is fully rendered).

## Modifying the window size

Edit `TARGET_WIDTH` and `TARGET_HEIGHT` at the top of
`fixed-window-size.uc.js`. The values are in CSS/logical pixels (not
physical/retina pixels). On a 2400×1350 logical display, 900×900 is
roughly 37.5% × 66.7%.

## Common tasks for agents

- **Change the new-window size**: edit the two constants in
  `fixed-window-size.uc.js`, copy to profile chrome/, restart Firefox.
- **Add a new userChromeJS script**: write a `.uc.js` file, place it in
  `userChromeJS/` in the repo and in `<profile>/chrome/`. The loader
  picks up any `.uc.js` file automatically.
- **Debug a .uc.js script**: open the Browser Console (Cmd+Shift+J).
  Errors from autoconfig appear there prefixed `[autoconfig]`.
- **Check if the loader is installed**: `about:config` →
  `general.config.filename` should be `autoconfig.cfg`.
