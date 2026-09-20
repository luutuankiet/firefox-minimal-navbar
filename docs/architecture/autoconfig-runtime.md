---
title: autoconfig runtime
covers: how Firefox loads autoconfig.cfg, what APIs are available, and how userChromeJS scripts reach the browser
verified: 2026-09-20
---

# autoconfig runtime

## Where this lives

Two files in the Firefox app bundle, both at
`/Applications/Firefox.app/Contents/Resources/`:

| file | path | purpose |
|---|---|---|
| pref file | `defaults/pref/autoconfig.js` | tells Firefox to load the cfg |
| cfg | `autoconfig.cfg` | assembled script, runs at startup |

Both are wiped by every Firefox update. `userChromeJS/install-autoconfig.sh`
recreates them.

## Execution model

`autoconfig.cfg` runs once at app startup, very early -- before any browser
windows open. It has chrome privileges: `Services`, `Ci`, `Cu`, `Cc` are all
available. The sandbox is disabled by
`general.config.sandbox_enabled = false` in the pref file.

The first line of the cfg is always skipped (legacy BOM handling). Line 1 is
a comment placeholder:

```
// First line is always skipped by Firefox (legacy BOM handling).
```

## What the cfg contains

The install script (`userChromeJS/install-autoconfig.sh`) assembles the cfg by
concatenating all `userChromeJS/*.uc.js` source files. Each script is wrapped:

```javascript
// --- script-name.uc.js ---
try {
  // ...script body...
} catch(e) { Cu.reportError('[autoconfig] script-name.uc.js: ' + e); }
```

## Working APIs in autoconfig context

| API | works | notes |
|---|---|---|
| `Services.wm.addListener()` | yes | reliable way to intercept window opens |
| `Services.obs.addObserver()` | no | observer never fires -- see `OBSERVER_NEVER_FIRES_FROM_AUTOCONFIG.md` |
| `Services.scriptloader.loadSubScript()` (profile paths) | no | throws untrusted URI -- see `LOAD_SUBSCRIPT_UNTRUSTED_URI.md` |
| `var` declarations | yes | persist on global scope for the session |
| `let` / `const` declarations | unreliable | GC-eligible after cfg returns -- see `AUTOCONFIG_VAR_SCOPING.md` |

## Window listener pattern

The reliable pattern for intercepting new browser windows:

```javascript
var _myListener = {
  onOpenWindow: function(aXULWindow) {
    let domWindow = aXULWindow
      .QueryInterface(Ci.nsIInterfaceRequestor)
      .getInterface(Ci.nsIDOMWindow);
    domWindow.addEventListener("load", function() {
      let wtype = domWindow.document.documentElement.getAttribute("windowtype");
      if (wtype !== "navigator:browser") return;
      // act on the window
    }, { once: true });
  },
  onCloseWindow: function() {},
};
Services.wm.addListener(_myListener);
```

## Debugging

Errors from autoconfig scripts appear in the Browser Console (Cmd+Shift+J)
prefixed `[autoconfig]`. To confirm autoconfig is active:
`about:config` -> `general.config.filename` should be `autoconfig.cfg`.
