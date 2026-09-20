// fixed-window-size.uc.js
// Forces new browser windows to open at a fixed percentage of the screen.
//
// The FIRST browser window (startup / session restore) keeps its
// default size so your main working window stays large.
// Popup windows, DevTools, and other non-browser chromes are ignored.
//
// Uses Services.wm.addListener (nsIWindowMediator) -- the only API that
// reliably intercepts window opens from autoconfig context.
// See TRAPS.md for why Services.obs / loadSubScript do not work here.

var _fwsWatcher = {
  _first: false,
  _widthPct: 0.40,
  _heightPct: 0.67,
  _minW: 600,
  _minH: 600,

  onOpenWindow: function(aXULWindow) {
    let domWindow = aXULWindow.QueryInterface(Ci.nsIInterfaceRequestor)
                              .getInterface(Ci.nsIDOMWindow);
    domWindow.addEventListener("load", function() {
      let wtype = domWindow.document.documentElement.getAttribute("windowtype");
      if (wtype !== "navigator:browser") return;

      if (!_fwsWatcher._first) {
        _fwsWatcher._first = true;
        return;
      }

      let sw = domWindow.screen.availWidth;
      let sh = domWindow.screen.availHeight;
      let w = Math.max(Math.round(sw * _fwsWatcher._widthPct), _fwsWatcher._minW);
      let h = Math.max(Math.round(sh * _fwsWatcher._heightPct), _fwsWatcher._minH);
      domWindow.resizeTo(w, h);
    }, { once: true });
  },
  onCloseWindow: function() {},
};

Services.wm.addListener(_fwsWatcher);
