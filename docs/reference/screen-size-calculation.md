---
title: relative window size calculation
summary: how fixed-window-size.uc.js computes target dimensions from screen.availWidth/availHeight
verified: 2026-09-20
---

# Relative window size calculation

`fixed-window-size.uc.js` uses `screen.availWidth` and `screen.availHeight`
(available area after subtracting dock and menu bar) rather than hardcoded
pixels, so new windows land at a consistent proportion on any screen size.

## Constants (in userChromeJS/fixed-window-size.uc.js)

| constant | value | meaning |
|---|---|---|
| `_widthPct` | `0.40` | 40% of available screen width |
| `_heightPct` | `0.67` | 67% of available screen height |
| `_minW` | `600` | minimum width in CSS pixels |
| `_minH` | `600` | minimum height in CSS pixels |

## Formula

```javascript
let w = Math.max(Math.round(sw * _widthPct), _minW);
let h = Math.max(Math.round(sh * _heightPct), _minH);
domWindow.resizeTo(w, h);
```

## Example outputs

| screen (logical px) | computed w | computed h |
|---|---|---|
| 2400x1350 (external 4K) | 960 | 904 |
| 1512x982 (MacBook 14") | 605 | 658 |
| 1440x900 (MacBook 13") | 600 (floor) | 603 |

All values are CSS/logical pixels, not physical/Retina pixels.

## Changing the values

Edit `_widthPct`, `_heightPct`, `_minW`, `_minH` in
`userChromeJS/fixed-window-size.uc.js`, then re-run the installer:

```sh
./userChromeJS/install-autoconfig.sh
```

Restart Firefox for the change to take effect.
