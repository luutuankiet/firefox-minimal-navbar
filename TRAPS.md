# TRAPS.md

Things that look like they should work but do not. Discovered the hard way
on Firefox 156+ (macOS). Save yourself the debugging.

## 1. `loadSubScript` rejects profile URIs

**Broken since**: Firefox 156 (possibly earlier)

`Services.scriptloader.loadSubScript()` with a `file://` URI pointing
into the profile directory throws:

```
Trying to load untrusted URI
```

The autoconfig context has chrome privileges, but `loadSubScript`
applies a separate URI trust check that rejects profile-directory paths.
App-bundle paths still work -- only profile paths are blocked.

**Workaround**: Do not load `.uc.js` files at runtime. Instead, inline
script bodies directly into `autoconfig.cfg`. The install script in this
repo concatenates `userChromeJS/*.uc.js` into the cfg at install time.

## 2. `Services.obs.addObserver("domwindowopened")` never fires

**Context**: autoconfig (the cfg file executed at app startup)

Registering an observer on the `"domwindowopened"` topic via
`Services.obs.addObserver()` from autoconfig context compiles without
error, but the observer's `observe()` method is never called. This
happens regardless of whether the observer is scoped (IIFE) or global
(`var`).

Two factors:
- **Garbage collection**: An observer created in an IIFE is eligible for
  GC as soon as the autoconfig scope exits, before any windows open.
- **Dispatch isolation**: Even when the observer is kept alive at global
  scope, `Services.obs` does not dispatch `"domwindowopened"` to
  observers registered in the autoconfig execution context. The
  mechanism appears to use a different dispatch path than normal chrome
  code.

**Workaround**: Use `Services.wm.addListener()` (nsIWindowMediator)
instead. The `onOpenWindow` callback on a window-mediator listener fires
reliably from autoconfig context and survives the full browser session.

```javascript
var _listener = {
  onOpenWindow: function(aXULWindow) {
    let domWindow = aXULWindow
      .QueryInterface(Ci.nsIInterfaceRequestor)
      .getInterface(Ci.nsIDOMWindow);
    domWindow.addEventListener("load", function() {
      // domWindow is now fully loaded
    }, { once: true });
  },
  onCloseWindow: function() {},
};
Services.wm.addListener(_listener);
```

## 3. Autoconfig scope and variable lifetime

Variables declared with `let` or `const` at the top level of
`autoconfig.cfg` are scoped to the cfg execution and are garbage
collected after it returns. Callbacks registered during execution (event
listeners, observers) that reference those variables will either fail
silently or throw.

**Rule**: Use `var` for anything that must survive past autoconfig
execution -- listener objects, state flags, config values. `var` at the
top level of autoconfig creates a property on the global scope that
persists.

## 4. Finding the correct default profile

`profiles.ini` has a `Default=1` flag on one profile entry, but that is
not necessarily the profile Firefox release actually uses. Firefox writes
`[Install<hash>]` sections -- one per Firefox edition (release, nightly,
ESR). The `Default=` line inside the Install section is the authoritative
path.

To find the right profile programmatically, parse the `[Install*]`
sections, not the `[Profile*]` sections.
