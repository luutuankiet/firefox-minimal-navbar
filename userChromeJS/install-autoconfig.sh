#!/bin/bash
# install-autoconfig.sh
# Assembles userChromeJS scripts into autoconfig.cfg and installs them
# into the Firefox app bundle.
#
# Firefox updates wipe the app bundle (Contents/Resources/), so re-run
# this script after every update.
#
# Usage:
#   cd <profile>/chrome
#   ./userChromeJS/install-autoconfig.sh
#
# Or from anywhere via the ~/scripts/firefox-autoconfig.sh wrapper.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CHROME_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

FIREFOX_APP="/Applications/Firefox.app"
RESOURCES="$FIREFOX_APP/Contents/Resources"
PREF_DIR="$RESOURCES/defaults/pref"

if [ ! -d "$FIREFOX_APP" ]; then
  echo "ERROR: $FIREFOX_APP not found."
  echo "If Firefox is installed elsewhere, edit FIREFOX_APP at the top of this script."
  exit 1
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
mkdir -p "$PREF_DIR"
cat > "$PREF_DIR/autoconfig.js" << 'PREF'
pref("general.config.filename", "autoconfig.cfg");
pref("general.config.obscure_value", 0);
pref("general.config.sandbox_enabled", false);
PREF

# Write assembled autoconfig.cfg
printf '%s' "$CFG_CONTENT" > "$RESOURCES/autoconfig.cfg"

echo ""
echo "Done. Installed:"
echo "  $PREF_DIR/autoconfig.js"
echo "  $RESOURCES/autoconfig.cfg"
echo ""
echo "Quit Firefox (Cmd+Q) and reopen to activate."
