# AGENTS.md

Context for AI agents working on this repo.

## What this repo is

A Firefox profile customization kit. The repo root IS the profile's
`chrome/` directory. There are two layers:

1. **userChrome.css** -- a pure CSS stylesheet that hides the navigation
   toolbar at rest and shows it on hover (but never while the URL results
   dropdown is open). No build step, no extensions.
   Firefox reads it at startup when
   `toolkit.legacyUserProfileCustomizations.stylesheets` is `true`.

2. **userChromeJS** -- privileged JavaScript that runs inside Firefox via
   the autoconfig mechanism (macOS and Linux). Source scripts live in `userChromeJS/*.uc.js`.
   At install time, `install-autoconfig.sh` concatenates them into a
   single `autoconfig.cfg` and writes it into the Firefox app bundle.
   The app bundle is wiped by Firefox updates -- re-run the installer.

## Read the traps catalogue first

Before touching any autoconfig or userChromeJS code, scan
[docs/traps/](docs/traps/). It documents APIs that look correct but
silently fail in autoconfig context (Firefox 156+). Getting this wrong
costs hours of debugging with no error messages.

## Repo layout

```
chrome/                                    (= profile's chrome/ dir)
├── userChrome.css                         # toolbar auto-hide CSS
├── userChromeJS/
│   ├── fixed-window-size.uc.js            # relative-size new windows
│   └── install-autoconfig.sh              # assembles + installs cfg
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

## How autoconfig works

Two files in `Firefox.app/Contents/Resources/`, both destroyed by updates,
both recreated by `userChromeJS/install-autoconfig.sh`:

1. `defaults/pref/autoconfig.js` -- pref file pointing Firefox at the cfg
2. `autoconfig.cfg` -- assembled at install time from `userChromeJS/*.uc.js`

Scripts use `Services.wm.addListener()`. `Services.obs` and `loadSubScript`
do not work from autoconfig context -- see [docs/traps/](docs/traps/).
Variables must be `var`, not `let`/`const`. See [docs/architecture/autoconfig-runtime.md](docs/architecture/autoconfig-runtime.md).

## fixed-window-size.uc.js -- design

- New browser windows open at **40% screen width, 67% screen height**,
  with a floor of 600x600, unless the machine overrides them with the
  integer prefs `fws.widthPct`, `fws.heightPct`, `fws.minW`, `fws.minH`
  (set in the profile's `user.js`; read at every window open). Dimensions are relative to
  `screen.availWidth` / `screen.availHeight`.
- New windows are **centered** on the available display area using
  `screen.availLeft` / `screen.availTop` as origin (respects menubar and Dock).
- First browser window (startup/restore) is exempt -- keeps natural size and position.
- Non-browser windows (popups, DevTools, etc.) are exempt.
- Detection uses `windowtype="navigator:browser"` on the document element.
- Uses `Services.wm.addListener` with `onOpenWindow`, resizes and repositions on `load`.

## Common tasks

- **After a Firefox update**: run `~/scripts/firefox-autoconfig.sh`
  or `cd` here and run `./userChromeJS/install-autoconfig.sh`.
- **Change window size percentages**: set the `fws.*` prefs in this
  machine's `user.js` (see README). No re-install; restart Firefox.
  Change the defaults in `_defaults` only for every machine at once.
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
`Default=1` flag on `[Profile*]` sections. See
[docs/traps/PROFILES_INI_DEFAULT_FLAG_WRONG_PROFILE.md](docs/traps/PROFILES_INI_DEFAULT_FLAG_WRONG_PROFILE.md).

<!-- Standard block. Everything above belongs to this project; everything below is
     the pointer every repo laid out this way carries. -->

## Documentation

Indexed in [docs/README.md](docs/README.md). Every page is self-contained -- it
assumes you opened that one file and have nothing else loaded.

| where | what | read it |
|---|---|---|
| [architecture/](docs/architecture/) | where behaviour lives, one page per area | before going looking for something |
| [traps/](docs/traps/) | failure modes with no error message, indexed by symptom | before debugging something wrong but not crashing |
| [reference/](docs/reference/) | simply true, expensive to re-derive | when you need the detail |
| [adr/](docs/adr/) | why the repo is the way it is | before changing something that looks odd |

## Before you wrap up

Leave the repo holding what this session cost you to find out. Four rules.

1. **Sort it, and expect most of it to go nowhere.** A next action is an issue. A
   durable, expensive-to-re-derive fact is a page. A choice that was hard to
   reverse, surprising without context and a real trade-off is a decision record
   under `docs/adr/`. Status, dates, version pins and plans are none of those --
   delete them.
2. **A doc is the last resort.** Type error -> test -> comment at the site -> doc.
   Name the single line you would have commented instead; if you can name it,
   comment it and stop.
3. **Verify against running code before writing, and date the page `verified:`.**
   Anything remembered from earlier in the session is stale until re-read. Deleting
   a draft because the problem is already fixed is a success.
4. **Append, never rewrite.** Supersede a merged decision record with a new one
   naming what it replaces. A trap filename is an identifier quoted elsewhere:
   edit the body, never the name.

Then run `scripts/gen-docs-index.sh`. Never hand-maintain an index.
