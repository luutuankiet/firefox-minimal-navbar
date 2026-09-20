#!/bin/bash
# install-loader.sh
# Installs the Firefox autoconfig loader that enables userChromeJS scripts
# (*.uc.js) in your profile's chrome/ directory.
#
# Run this ONCE after a fresh Firefox install, and AGAIN after every
# Firefox update — the update replaces the app bundle and wipes these files.
#
# Usage:
#   chmod +x userChromeJS/install-loader.sh
#   ./userChromeJS/install-loader.sh

set -euo pipefail

FIREFOX_APP="/Applications/Firefox.app"
RESOURCES="$FIREFOX_APP/Contents/Resources"
PREF_DIR="$RESOURCES/defaults/pref"

if [ ! -d "$FIREFOX_APP" ]; then
  echo "ERROR: $FIREFOX_APP not found."
  echo "If Firefox is installed elsewhere, edit FIREFOX_APP at the top of this script."
  exit 1
fi

echo "Installing Firefox autoconfig loader into $FIREFOX_APP ..."

# 1. Pref file — tells Firefox to read autoconfig.cfg
mkdir -p "$PREF_DIR"
cat > "$PREF_DIR/autoconfig.js" << 'PREF'
// Enable autoconfig / userChromeJS loader
pref("general.config.filename", "autoconfig.cfg");
pref("general.config.obscure_value", 0);
pref("general.config.sandbox_enabled", false);
PREF

# 2. Autoconfig loader — reads *.uc.js from <profile>/chrome/ at startup
cat > "$RESOURCES/autoconfig.cfg" << 'CFG'
// First line is always skipped by Firefox (legacy BOM handling).
try {
  let chromeDir = Services.dirsvc.get("ProfD", Ci.nsIFile);
  chromeDir.append("chrome");
  if (chromeDir.exists() && chromeDir.isDirectory()) {
    let entries = chromeDir.directoryEntries;
    while (entries.hasMoreElements()) {
      let file = entries.nextFile;
      if (file.leafName.endsWith(".uc.js")) {
        Services.scriptloader.loadSubScript(
          Services.io.newFileURI(file).spec
        );
      }
    }
  }
} catch (e) {
  Cu.reportError("[autoconfig] loader error: " + e);
}
CFG

echo ""
echo "Done. Files installed:"
echo "  $PREF_DIR/autoconfig.js"
echo "  $RESOURCES/autoconfig.cfg"
echo ""
echo "Next steps:"
echo "  1. Copy fixed-window-size.uc.js into your profile's chrome/ folder"
echo "     (the install script does NOT do this — the file lives in your profile)."
echo "  2. Fully quit Firefox (Cmd+Q) and reopen it."
echo ""
echo "To verify: open about:config and check that"
echo "  general.config.filename = autoconfig.cfg"
