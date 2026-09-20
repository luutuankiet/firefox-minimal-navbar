---
symptom: "Script detects the wrong Firefox profile -- finds a 'default' profile that Firefox release does not actually use"
area: install
verified: 2026-09-20
---

# profiles.ini Default=1 flag does not point to the active release profile

## Symptom

A script or detection routine reads `profiles.ini`, finds the `[Profile*]` entry
with `Default=1`, and uses that path. The resulting profile is not the one Firefox
release actually opens -- it is typically an older bare `default` profile that
Firefox created before the per-install profile system was introduced.

Installing `autoconfig.cfg` into the wrong profile's chrome/ directory has no
visible effect.

## Mechanism

Firefox maintains two kinds of entries in `profiles.ini`:

- `[Profile0]`, `[Profile1]`, ... -- legacy per-profile entries. One carries
  `Default=1`, but this is a legacy field populated before Firefox 67 introduced
  per-install profiles.
- `[Install<hash>]` -- one per Firefox installation (release, nightly, ESR, etc.).
  The `Default=` line inside each Install section is the path that edition
  **actually uses**, and it overrides any `[Profile*]` Default flag.

Example from a real `profiles.ini`:

```ini
[Profile1]
Name=default
IsRelative=1
Path=Profiles/ouvkt0ab.default
Default=1                              # <- legacy, NOT what release uses

[Install2656FF1E876E9973]
Default=Profiles/gnhr1xsx.default-release-1735618853380   # <- actual release profile
Locked=1
```

## Fix

Parse the `[Install*]` sections, not the `[Profile*]` sections. To find the
profile for the currently installed Firefox release:

```bash
# Find the Default= path in any [Install*] section
while IFS= read -r line; do
  if [[ "$line" =~ ^\[Install ]]; then in_install=true
  elif [[ "$line" =~ ^\[ ]]; then in_install=false
  elif $in_install && [[ "$line" =~ ^Default= ]]; then
    echo "${line#Default=}"
  fi
done < "$HOME/Library/Application Support/Firefox/profiles.ini"
```

The wrapper at `~/scripts/firefox-autoconfig.sh` implements this and
additionally checks that the detected profile contains
`chrome/userChromeJS/install-autoconfig.sh` before using it.

## How to verify

Open `about:support` in Firefox. The *Profile Folder* row shows the path Firefox
release is actually using. Compare it to what `Default=1` points to -- they will
differ on most machines that have been through a Firefox 67+ upgrade.
