#!/bin/bash
# install-autoconfig.sh
# Assembles userChromeJS scripts into autoconfig.cfg and installs them
# into the Firefox app bundle.
#
# macOS: Firefox updates wipe the app bundle (Contents/Resources/), so
# re-run this script after every update.
# Linux: writes into the Firefox install dir (default /usr/lib/firefox,
# the Mozilla .deb location) with sudo when that dir is not writable.
# Override the location with FIREFOX_DIR=/path/to/firefox.
#
# Usage:
#   cd <profile>/chrome
#   ./userChromeJS/install-autoconfig.sh
#
# Or from anywhere via the ~/scripts/firefox-autoconfig.sh wrapper.
#
# Window size is per machine: set fws.* prefs in the profile's user.js,
# see userChromeJS/fixed-window-size.uc.js. No re-install needed for that.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CHROME_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

case "$(uname -s)" in
  Darwin)
    RESOURCES="${FIREFOX_DIR:-/Applications/Firefox.app}/Contents/Resources"
    QUIT_HINT="Quit Firefox (Cmd+Q) and reopen to activate."
    ;;
  Linux)
    RESOURCES="${FIREFOX_DIR:-/usr/lib/firefox}"
    QUIT_HINT="Quit Firefox (all windows) and reopen to activate."
    ;;
  *)
    echo "ERROR: unsupported OS $(uname -s)."
    exit 1
    ;;
esac
PREF_DIR="$RESOURCES/defaults/pref"

if [ ! -d "$RESOURCES" ]; then
  echo "ERROR: $RESOURCES not found."
  echo "Set FIREFOX_DIR to your Firefox install location."
  exit 1
fi

# sudo only when the install dir is not ours (Linux system packages).
SUDO=""
if [ ! -w "$RESOURCES" ]; then
  SUDO="sudo"
fi

echo "Assembling autoconfig from $CHROME_DIR/userChromeJS/*.uc.js ..."

# Collect all .uc.js files
UC_FILES=("$CHROME_DIR"/userChromeJS/*.uc.js)
if [ ${#UC_FILES[@]} -eq 0 ]; then
  echo "ERROR: No .uc.js files found in $CHROME_DIR/userChromeJS/"
  exit 1
fi

# Build autoconfig.cfg by concatenating scripts, each in its own try/catch
CFG_CONTENT="// First line is always skipped by Firefox (legacy BOM handling).
"

for f in "${UC_FILES[@]}"; do
  fname="$(basename "$f")"
  echo "  Including: $fname"
  CFG_CONTENT+="
// --- $fname ---
try {
$(cat "$f")
} catch(e) { Cu.reportError('[autoconfig] $fname: ' + e); }
"
done

# Write pref file
$SUDO mkdir -p "$PREF_DIR"
$SUDO tee "$PREF_DIR/autoconfig.js" > /dev/null << 'PREF'
pref("general.config.filename", "autoconfig.cfg");
pref("general.config.obscure_value", 0);
pref("general.config.sandbox_enabled", false);
PREF

# Write assembled autoconfig.cfg
printf '%s' "$CFG_CONTENT" | $SUDO tee "$RESOURCES/autoconfig.cfg" > /dev/null

echo ""
echo "Done. Installed:"
echo "  $PREF_DIR/autoconfig.js"
echo "  $RESOURCES/autoconfig.cfg"
echo ""
echo "$QUIT_HINT"
