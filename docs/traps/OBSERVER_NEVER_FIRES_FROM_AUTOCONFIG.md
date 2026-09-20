---
symptom: "Services.obs.addObserver registered in autoconfig.cfg compiles without error but the observe() callback is never called"
area: autoconfig
verified: 2026-09-20
---

# Services.obs.addObserver does not fire from autoconfig context

## Symptom

An observer registered on `"domwindowopened"` (or other topics) via
`Services.obs.addObserver()` inside `autoconfig.cfg` compiles without error and
shows no exception. But the `observe()` method is never invoked, no matter how
many browser windows open. Putting the observer in an IIFE or at the top level
makes no difference.

## Mechanism

Two factors combine:

1. **Garbage collection**: An observer created inside an IIFE `(function(){})()` is
   eligible for GC as soon as the autoconfig scope returns, before any windows
   open. Using `var` at top level keeps it alive, but still does not fix the issue.

2. **Dispatch isolation**: Even with a persistent `var`-scoped observer,
   `Services.obs` does not dispatch `"domwindowopened"` to observers registered in
   the autoconfig execution context. The observer service's dispatch path for that
   topic does not reach the autoconfig global.

This was verified on Firefox 156 (macOS). Using `let` or `const` instead of `var`
makes GC more likely but is not the root cause -- the dispatch isolation exists
regardless.

## Fix

Use `Services.wm.addListener()` (nsIWindowMediator) instead. The `onOpenWindow`
callback fires reliably from autoconfig context and survives the full browser
session:

```javascript
var _listener = {
  onOpenWindow: function(aXULWindow) {
    let domWindow = aXULWindow
      .QueryInterface(Ci.nsIInterfaceRequestor)
      .getInterface(Ci.nsIDOMWindow);
    domWindow.addEventListener("load", function() {
      // domWindow.document is fully loaded here
      let wtype = domWindow.document.documentElement.getAttribute("windowtype");
      // act on navigator:browser windows
    }, { once: true });
  },
  onCloseWindow: function() {},
};
Services.wm.addListener(_listener);
```

Note: `var`, not `let`/`const`. See `AUTOCONFIG_VAR_SCOPING.md`.

## How to verify

Add a `Cu.reportError('[test] onOpenWindow fired')` inside `onOpenWindow`. Open
the Browser Console (Cmd+Shift+J) and press Cmd+N. The message should appear.
If using `Services.obs` instead, no message appears regardless.
