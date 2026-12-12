// fixed-window-size.uc.js
// Forces new browser windows to open at a fixed percentage of the screen,
// centered on the available display area.
//
// The FIRST browser window (startup / session restore) keeps its
// default size and position so your main working window stays as-is.
// Popup windows, DevTools, and other non-browser chromes are ignored.
//
// Size is per machine, read from Firefox prefs at each window open, so a
// host sets its own values in the profile's user.js (or about:config):
//   user_pref("fws.widthPct", 30);   // percent of available screen width
//   user_pref("fws.heightPct", 90);  // percent of available screen height
//   user_pref("fws.minW", 600);      // floor, in CSS pixels
//   user_pref("fws.minH", 600);
// Prefs are integers because Firefox has no float pref type. Unset prefs
// fall back to the defaults below.
//
// Uses Services.wm.addListener (nsIWindowMediator) -- the only API that
// reliably intercepts window opens from autoconfig context.
// See docs/traps/ for why Services.obs / loadSubScript do not work here.

var _fwsWatcher = {
  _first: false,
  _defaults: { widthPct: 40, heightPct: 67, minW: 600, minH: 600 },

  _pref: function(name) {
    return Services.prefs.getIntPref("fws." + name, _fwsWatcher._defaults[name]);
  },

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
      let w = Math.max(Math.round(sw * _fwsWatcher._pref("widthPct") / 100), _fwsWatcher._pref("minW"));
      let h = Math.max(Math.round(sh * _fwsWatcher._pref("heightPct") / 100), _fwsWatcher._pref("minH"));
      domWindow.resizeTo(w, h);

      let sl = domWindow.screen.availLeft;
      let st = domWindow.screen.availTop;
      let left = sl + Math.round((sw - w) / 2);
      let top = st + Math.round((sh - h) / 2);
      domWindow.moveTo(left, top);
    }, { once: true });
  },
  onCloseWindow: function() {},
};

Services.wm.addListener(_fwsWatcher);
