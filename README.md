# firefox-minimal-navbar

<img width="1044" height="767" alt="image" src="https://github.com/user-attachments/assets/0f62076c-4799-4e36-b79b-fb8edb22ea7c" />



A single `userChrome.css` that empties the Firefox navigation toolbar until you
point at it. Idle, the toolbar shows one thing: the page URL, centred, as plain
text with no field box around it. On hover, everything comes back instantly.

It is deliberately **tab- and sidebar-neutral** — not one rule in the file
matches a tab, the tab strip, or the sidebar. That is the whole point: it
composes with Firefox's own **native vertical tabs** instead of fighting them,
so the tab tiles and favicons stay exactly where Firefox puts them.

## What you get

| State | Toolbar shows |
|---|---|
| Idle | Centred URL text only |
| Pointer over the toolbar | All buttons, full opacity, no animation delay |
| Typing in the URL bar | Results dropdown, centred, 70% of window width; buttons stay hidden even with the pointer over the dropdown |

Hidden while idle: extension buttons, identity/permission icons, the tracking
protection shield, the bookmark star, page actions (reader mode etc.),
stop/reload, downloads, the account button, and the URL bar's field background.

## Requirements

- **Firefox 136 or newer** — that is where vertical tabs and the redesigned
  sidebar reached the release channel. Older builds can still use this file;
  you just do not get the vertical-tab half of the setup.
- No extensions. No theme. One CSS file.

## Install

**1. Allow Firefox to load user stylesheets.**

Open `about:config`, accept the warning, search for:

```
toolkit.legacyUserProfileCustomizations.stylesheets
```

Set it to `true`. This is off by default and nothing below works without it.

**2. Find your profile folder.**

Open `about:support` and click **Open Directory** next to *Profile Folder*.
Typical locations:

| OS | Path |
|---|---|
| macOS | `~/Library/Application Support/Firefox/Profiles/<id>.default-release/` |
| Linux | `~/.mozilla/firefox/<id>.default-release/` |
| Windows | `%APPDATA%\Mozilla\Firefox\Profiles\<id>.default-release\` |

**3. Drop the file in.**

Create a folder named `chrome` inside the profile folder if it is not already
there, and save [`userChrome.css`](./userChrome.css) into it:

```
<profile>/chrome/userChrome.css
```

Or from a terminal:

```sh
cd "<your profile folder>"
mkdir -p chrome
curl -o chrome/userChrome.css \
  https://raw.githubusercontent.com/luutuankiet/firefox-minimal-navbar/main/userChrome.css
```

**4. Fully quit and reopen Firefox.** Closing the window is not enough —
`Cmd+Q` / `Ctrl+Q`, or *File → Exit*. `userChrome.css` is read once at startup.

## Turning on native vertical tabs

This is plain Firefox, not part of the CSS — but it is the half of the setup
that makes the minimal toolbar worth having, since it moves tabs out of the top
chrome entirely.

**Settings → General → Browser Layout → Vertical tabs.**

On a build where that toggle is missing, set these in `about:config` instead:

```
sidebar.revamp        = true
sidebar.verticalTabs  = true
```

The sidebar launcher can stay collapsed to a narrow icon rail; hovering expands
it. Combined with the toolbar above, the browser at rest is a URL and a column
of favicons.

## about:config reference

Everything this repo needs, in one place. Open `about:config`, accept the
warning, paste the name, set the value. Booleans that do not exist yet must be
created as **Boolean** with the `+` button.

**Required — the file does nothing without it:**

| Pref | Value | Why |
|---|---|---|
| `toolkit.legacyUserProfileCustomizations.stylesheets` | `true` | Makes Firefox read `chrome/userChrome.css` at all |

**For the vertical-tab half of the setup** (skip if the Settings toggle already
did it for you):

| Pref | Value | Why |
|---|---|---|
| `sidebar.revamp` | `true` | The redesigned sidebar |
| `sidebar.verticalTabs` | `true` | Moves tabs into that sidebar |

**Optional — cosmetic, not required by the CSS:**

| Pref | Value | Effect |
|---|---|---|
| `browser.toolbars.bookmarks.visibility` | `never` | No bookmarks bar, so the toolbar really is just the URL |
| `widget.macos.sidebar-blend-mode.behind-window` | `false` | macOS only — stops the sidebar picking up window vibrancy, keeping favicons crisp |

That is the complete list. There are no custom preference gates in this
stylesheet — no `uc.tweak.*`, no `af.*`, nothing to toggle. Every rule is
unconditional, so what you read in the file is what you get.

## Coming from EdgyArc-fr or Sidebery?

This file was extracted from exactly that setup, so the migration is worth
spelling out.

**Remove the old stylesheets first.** A leftover `chrome/` folder full of theme
CSS will keep styling tabs and the sidebar and will fight the native vertical
tab strip — that theme's tab geometry is written for a horizontal strip, and in
a vertical launcher it offsets the tab tile and pushes favicons off centre.
Move the whole thing aside rather than deleting it, so you can pick pieces back
out later:

```sh
cd "<your profile folder>/chrome"
mkdir -p _disabled-theme
mv EdgyArc-fr content global icons toolbar tweaks custom.css _disabled-theme/
```

Then replace `userChrome.css` with the one from this repo — the old one is just
a list of `@import`s pointing into the folders you moved.

**These prefs become inert.** Nothing reads them once the theme is gone. They
are harmless, but you can right-click → *Reset* each one in `about:config` for
a clean profile:

```
af.edgyarc.centered-url
af.edgyarc.edge-sidebar
af.edgyarc.minimal-navbar
af.edgyarc.separate-extended-urlbar
af.edgyarc.show-sidebar-header
af.edgyarc.sidebar-always-collapsed
uc.tweak.af.sidebar-always-collapsed
uc.tweak.floating-tabs
uc.tweak.hide-forward-button
uc.tweak.hide-tabs-bar
uc.tweak.hide-tabs-bar.always
uc.tweak.rounded-corners
```

EdgyArc-fr also asked for `svg.context-properties.content.enabled`,
`layout.css.color-mix.enabled`, `layout.css.light-dark.enabled`,
`layout.css.has-selector.enabled`, and on macOS
`widget.macos.titlebar-blend-mode.behind-window`. None are needed here — the
three `layout.css.*` ones ship enabled by default in current Firefox anyway.
Leaving them set does no harm.

**These extensions become redundant.** Native vertical tabs replace both:

| Extension | Why it was needed | Now |
|---|---|---|
| [Sidebery](https://addons.mozilla.org/firefox/addon/sidebery/) | Provided the vertical tab tree | Firefox does it natively |
| [UserChrome Toggle](https://addons.mozilla.org/firefox/addon/userchrome-toggle/) | Drove the theme's sidebar auto-hide/collapse | The native launcher collapses on its own |

Keep Sidebery if you want tab *trees* or grouping it does better — it coexists
fine, since nothing in this file touches the sidebar either way.

## How it works

The whole effect is one selector: a guard on the toolbar that matches when it
is not hovered *or* when the URL results dropdown is open, wrapping a list of child elements that get `opacity: 0` and `width: 0.1px`:

```css
:root[windowtype="navigator:browser"]:not([customizing])
  #nav-bar.browser-toolbar:is(:not(:hover), :has(#urlbar[open])) {
  /* ...button list... */
  opacity: 0 !important;
  width: 0.1px !important;
  transition: opacity 0ms linear, width 0ms 0ms linear !important;
}
```

Four details that matter:

- **Width collapses, not just opacity.** Invisible buttons that still occupy
  their slots would keep the URL pinned off-centre.
- **`#urlbar-background` is in the hidden list**, so the address reads as bare
  centred text rather than sitting inside a visible field.
- **`:not([customizing])`** keeps everything visible while the *Customize
  Toolbar* screen is open — otherwise you would be dragging invisible buttons.
- **`:has(#urlbar[open])` keeps buttons hidden while you type.** The results
  dropdown is a child of `#nav-bar`, so a pointer resting over it counts as
  hovering the toolbar. Without this guard, every keystroke re-renders the
  results, the buttons pop back in, and the dropdown width flickers.

The remaining rules centre the URL text, keep the search dropdown wide and
centred once it expands, and force an opaque background on native dialogs
(`alert`, `confirm`, HTTP auth) so platform vibrancy cannot wash out their
text. That last block is independent — delete it if you do not need it.

## Uninstall

Delete `<profile>/chrome/userChrome.css` and restart Firefox. Optionally set
`toolkit.legacyUserProfileCustomizations.stylesheets` back to `false`.

## Troubleshooting

| Symptom | Cause |
|---|---|
| Nothing changed | `toolkit.legacyUserProfileCustomizations.stylesheets` is still `false`, or Firefox was not fully quit |
| Still nothing | File is at `<profile>/userChrome.css` instead of `<profile>/chrome/userChrome.css` |
| Buttons vanish permanently | Another `userChrome.css` or a theme is loaded alongside this one |
| Tabs or sidebar look wrong | Not from this file — nothing here targets them. Check for a browser theme or a second stylesheet |

## Credits

The auto-hide block is adapted from the `af.edgyarc.minimal-navbar` section of
[EdgyArc-fr](https://github.com/artsyfriedchicken/EdgyArc-fr) by
artsyfriedchicken, licensed MPL-2.0. This repository extracts that one
behaviour and drops the rest of the theme, whose tab geometry assumes a
horizontal tab strip and misaligns tab tiles and favicons in a vertical
launcher. If you want the full themed browser and horizontal tabs, use
EdgyArc-fr directly — it is the better choice for that.

## License

[MPL-2.0](./LICENSE), matching upstream.

## userChromeJS -- fixed new-window size

New browser windows (Cmd+N, "Open Link in New Window") open at a
**relative size**, centered (default 40% screen width, 67% height,
minimum 600x600, configurable per machine) instead of inheriting the current window's dimensions. The first window
on startup keeps its natural size so your main working window stays
large. Popups and DevTools are not affected.

This uses Firefox's **autoconfig** mechanism to run privileged JS at
startup. See `TRAPS.md` for pitfalls discovered during development --
several APIs that look correct silently fail in this context.

### Install

This repo is designed to live directly inside your Firefox profile's
`chrome/` directory.

**1. Find your profile folder.**

Open `about:support` in Firefox, find *Profile Folder*, click
*Open Directory*. Or parse `profiles.ini` -- see *Finding your profile*
below.

**2. Clone into the profile's `chrome/` folder.**

If `chrome/` already exists, back up and remove it first, or `git init`
inside it and add this repo as a remote.

```sh
cd "<your profile folder>"
git clone https://github.com/luutuankiet/firefox-minimal-navbar.git chrome
```

**3. Run the installer.**

```sh
cd chrome
./userChromeJS/install-autoconfig.sh
```

This assembles all `userChromeJS/*.uc.js` scripts into a single
`autoconfig.cfg` and writes it (plus a pref file) into the Firefox
install:

| OS | written to | notes |
|---|---|---|
| macOS | `/Applications/Firefox.app/Contents/Resources/` | wiped by every Firefox update, re-run after updating |
| Linux | `/usr/lib/firefox/` (Mozilla's .deb) | uses `sudo`; the files are not owned by the package, so updates leave them in place |

Set `FIREFOX_DIR` to point at another install location.

**4. Fully quit and reopen Firefox** (Cmd+Q on macOS, close every
window on Linux, then relaunch).

### Verify

Open `about:config` and confirm `general.config.filename` is set to
`autoconfig.cfg`. Then press Cmd+N -- the new window should be smaller
than your current one.

### After a Firefox update

Firefox updates wipe the app bundle and destroy `autoconfig.cfg`. Run:

```sh
~/scripts/firefox-autoconfig.sh
```

Or, if you are in the profile's chrome/ directory:

```sh
./userChromeJS/install-autoconfig.sh
```

The scripts in your profile's `chrome/` directory are not affected by
updates -- only the assembled cfg in the app bundle needs reinstalling.

### Ergonomic wrapper

Copy `~/scripts/firefox-autoconfig.sh` from this session (or write your
own). It auto-detects the active Firefox profile by parsing
`profiles.ini` and calls `install-autoconfig.sh`. One command, no
arguments needed.

### Changing the window size (per machine)

The size comes from integer Firefox prefs, so each machine sets its own
without touching the repo. Put them in the profile's `user.js` (or set
them in `about:config`), then restart Firefox. No re-install needed.

```js
user_pref("fws.widthPct", 50);   // percent of available screen width
user_pref("fws.heightPct", 90);  // percent of available screen height
user_pref("fws.minW", 600);      // floor, CSS pixels
user_pref("fws.minH", 600);
```

Any pref left unset falls back to 40 / 67 / 600 / 600.

### Finding your profile

The `Default=1` flag in `profiles.ini` is **not reliable** -- it points
to a generic "default" profile that Firefox release may not actually use.
The authoritative source is the `[Install<hash>]` section:

```
[Install2656FF1E876E9973]
Default=Profiles/gnhr1xsx.default-release-1735618853380
```

Open `about:support` in Firefox for the definitive answer, or let the
`~/scripts/firefox-autoconfig.sh` wrapper handle detection
automatically.
