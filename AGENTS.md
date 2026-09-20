# AGENTS.md

Context for AI agents working on this repo.

## What this repo is

A Firefox profile customization kit. The repo root IS the profile's
`chrome/` directory. There are two layers:

1. **userChrome.css** -- a pure CSS stylesheet that hides the navigation
   toolbar at rest and shows it on hover. No build step, no extensions.
   Firefox reads it at startup when
   `toolkit.legacyUserProfileCustomizations.stylesheets` is `true`.

2. **userChromeJS** -- privileged JavaScript that runs inside Firefox via
   the autoconfig mechanism. Source scripts live in `userChromeJS/*.uc.js`.
   At install time, `install-autoconfig.sh` concatenates them into a
   single `autoconfig.cfg` and writes it into the Firefox app bundle.
   The app bundle is wiped by Firefox updates -- re-run the installer.

## Read TRAPS.md first

Before touching any autoconfig or userChromeJS code, read `TRAPS.md`.
It documents three APIs that look correct but silently fail in autoconfig
context (Firefox 156+). Getting this wrong costs hours of debugging with
no error messages.

## Repo layout

```
chrome/                                    (= profile's chrome/ dir)
├── userChrome.css                         # toolbar auto-hide CSS
├── userChromeJS/
│   ├── fixed-window-size.uc.js            # relative-size new windows
│   ├── install-autoconfig.sh              # assembles + installs cfg
│   └── install-loader.sh                  # (legacy, replaced)
├── TRAPS.md                               # broken APIs, workarounds
├── AGENTS.md                              # this file
├── README.md
├── LICENSE                                # MPL-2.0
└── .gitignore
```

Files NOT tracked (local to the profile):
- `userContent.css` -- legacy content stylesheet, inactive
- `_disabled-edgyarc/` -- archived old theme
- `chrome/firefox-csshacks/` -- third-party CSS snippets
- `fixed-window-size.uc.js` (at root) -- old standalone copy, unused

## How autoconfig works (the real version)

Read TRAPS.md for what does NOT work. Here is what does:

1. `Firefox.app/Contents/Resources/defaults/pref/autoconfig.js`
   -- pref file that tells Firefox to load `autoconfig.cfg`.

2. `Firefox.app/Contents/Resources/autoconfig.cfg`
   -- assembled by `install-autoconfig.sh` from all `userChromeJS/*.uc.js`
   files. Each script is wrapped in a `try/catch`. Runs at app startup
   with chrome privileges (`Services`, `Ci`, `Cu` available).
   `general.config.sandbox_enabled = false` is required.

3. Scripts use `Services.wm.addListener()` (nsIWindowMediator) to
   intercept window events. NOT `Services.obs.addObserver` -- see TRAPS.md.

4. Variables that must outlive autoconfig execution use `var`, never
   `let`/`const` -- see TRAPS.md.

**Both files in steps 1 and 2 are destroyed by Firefox updates.**
Re-run `install-autoconfig.sh` or `~/scripts/firefox-autoconfig.sh`.

## fixed-window-size.uc.js -- design

- New browser windows open at **40% screen width, 67% screen height**,
  with a floor of 600x600. Dimensions are relative to
  `screen.availWidth` / `screen.availHeight`.
- First browser window (startup/restore) is exempt -- keeps natural size.
- Non-browser windows (popups, DevTools, etc.) are exempt.
- Detection uses `windowtype="navigator:browser"` on the document element.
- Uses `Services.wm.addListener` with `onOpenWindow`, resizes on `load`.

## Common tasks

- **After a Firefox update**: run `~/scripts/firefox-autoconfig.sh`
  or `cd` here and run `./userChromeJS/install-autoconfig.sh`.
- **Change window size percentages**: edit `_widthPct`, `_heightPct`,
  `_minW`, `_minH` in `userChromeJS/fixed-window-size.uc.js`, then
  re-run the installer. Quit and reopen Firefox.
- **Add a new userChromeJS script**: write a `.uc.js` file in
  `userChromeJS/`. Use `var` for persistent state, use
  `Services.wm.addListener` for window events. Re-run installer.
- **Debug**: Browser Console (Cmd+Shift+J). Errors from autoconfig
  appear prefixed `[autoconfig]`.
- **Check if autoconfig is active**: `about:config` --
  `general.config.filename` should be `autoconfig.cfg`.

## Profile detection

The wrapper at `~/scripts/firefox-autoconfig.sh` auto-detects the
profile by parsing `[Install*]` sections in `profiles.ini` -- NOT the
`Default=1` flag on `[Profile*]` sections. See TRAPS.md trap #4.
