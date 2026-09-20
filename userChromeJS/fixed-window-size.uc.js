// fixed-window-size.uc.js
// Forces new browser windows (Cmd+N, "Open Link in New Window", etc.)
// to open at a fixed 900x900 size.
//
// On a 2400x1350 logical display that is ~37.5% width x 66.7% height.
//
// The FIRST browser window (startup / session restore) keeps its
// default size so your main working window stays large.
// Popup windows, DevTools, and other non-browser chromes are ignored.
//
// Requires: Firefox autoconfig loader (see install-loader.sh).

(function () {
  "use strict";

  const TARGET_WIDTH = 900;
  const TARGET_HEIGHT = 900;

  let firstBrowserWindowSeen = false;

  Services.obs.addObserver(
    {
      observe(subject, topic) {
        if (topic !== "domwindowopened") return;

        let win = subject.QueryInterface(Ci.nsIDOMWindow);
        win.addEventListener(
          "DOMContentLoaded",
          function () {
            let dominated = win.document.documentElement;

            // Only act on normal browser windows
            if (dominated.getAttribute("windowtype") !== "navigator:browser")
              return;

            // Let the first browser window keep its natural size
            if (!firstBrowserWindowSeen) {
              firstBrowserWindowSeen = true;
              return;
            }

            win.resizeTo(TARGET_WIDTH, TARGET_HEIGHT);
          },
          { once: true }
        );
      },
    },
    "domwindowopened"
  );
})();
