---
symptom: "Services.scriptloader.loadSubScript throws 'Trying to load untrusted URI' for a profile file:// path, but no error is shown for app-bundle paths"
area: autoconfig
verified: 2026-09-20
---

# loadSubScript rejects profile-directory URIs

## Symptom

`Services.scriptloader.loadSubScript()` called with a `file://` URI pointing
into the Firefox profile directory (e.g.
`file:///Users/.../Profiles/abc.default/chrome/script.uc.js`) throws:

```
Trying to load untrusted URI
```

Scripts in the app bundle (`/Applications/Firefox.app/Contents/Resources/`)
load without error. Profile-directory paths do not, even though the calling
code has chrome privileges.

## Mechanism

`loadSubScript` applies a URI trust check independent of the caller's privilege
level. As of Firefox 156 (macOS), profile-directory `file://` URIs are
classified as untrusted. The check is in the JS loader, not in the autoconfig
sandbox, so `general.config.sandbox_enabled = false` does not affect it.

## Fix

Do not load `.uc.js` files at runtime. Instead, inline script bodies directly
into `autoconfig.cfg` at install time. The install script in this repo
(`userChromeJS/install-autoconfig.sh`) concatenates all `userChromeJS/*.uc.js`
files into the cfg, wrapping each in a `try/catch`:

```javascript
// --- script.uc.js ---
try {
  // ...script body...
} catch(e) { Cu.reportError('[autoconfig] script.uc.js: ' + e); }
```

Re-run `./userChromeJS/install-autoconfig.sh` after every change to a `.uc.js`
file.

## How to verify

Open `about:config` and confirm `general.config.filename` is `autoconfig.cfg`.
Open the Browser Console (Cmd+Shift+J) after restarting Firefox -- if the trap
fires you will see the `Trying to load untrusted URI` error there.
