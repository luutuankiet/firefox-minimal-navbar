---
symptom: "A callback or listener registered in autoconfig.cfg stops working after Firefox startup, or works intermittently across restarts"
area: autoconfig
verified: 2026-09-20
---

# let/const in autoconfig.cfg causes callbacks to fail after scope exit

## Symptom

A listener object, state flag, or config value declared with `let` or `const` at
the top level of `autoconfig.cfg` is referenced in a callback. The callback
either never fires, fires once then stops, or throws `ReferenceError` on second
use. The issue is intermittent: it may appear to work at first but fail after a
restart.

## Mechanism

`autoconfig.cfg` executes like a function: variables declared with `let` or
`const` are scoped to that execution and become eligible for garbage collection
once it returns. Callbacks and event listeners registered during that execution
(e.g., `Services.wm.addListener`, `addEventListener`) close over those
variables, but the GC can collect the objects once the autoconfig scope exits,
before any windows open.

`var` at the top level of autoconfig creates a property on the global scope,
which persists for the browser session.

## Fix

Use `var` for anything that must outlive autoconfig execution:

```javascript
// WRONG -- _listener is GC-eligible after autoconfig returns
let _listener = { onOpenWindow: function() { ... } };
Services.wm.addListener(_listener);

// RIGHT -- survives the full session
var _listener = { onOpenWindow: function() { ... } };
Services.wm.addListener(_listener);
```

For state flags referenced by callbacks:

```javascript
var _fwsWatcher = {
  _first: false,      // state that must persist
  onOpenWindow: function(aXULWindow) {
    // ... references _fwsWatcher._first ...
  },
  onCloseWindow: function() {},
};
Services.wm.addListener(_fwsWatcher);
```

## How to verify

Open `about:config` after restarting Firefox. A persistent `var`-declared value
set via `pref()` inside the listener should be present and update on each new
window. A `let`-declared listener that was GC'd will produce no updates.
