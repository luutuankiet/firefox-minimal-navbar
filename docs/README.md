# Documentation

Every page here is written for a maintainer six months from now who opened
exactly this file from a search result and has nothing else loaded.

This index is generated. Run `scripts/gen-docs-index.sh` after adding or
renaming a page; `--check` fails if it is stale.

<!-- BEGIN GENERATED INDEX -- edit the pages, not this block -->

## Where things live

One page per area of the system. Read before going looking for where
something is implemented.

| page | covers | verified |
|---|---|---|
| [autoconfig runtime](architecture/autoconfig-runtime.md) | how Firefox loads autoconfig.cfg, what APIs are available, and how userChromeJS scripts reach the browser | 2026-09-20 |

## Traps

Failure modes that produce no error message, indexed by the symptom you
would observe. Read before debugging behaviour that is wrong but not
crashing.

| symptom | page | area | verified |
|---|---|---|---|
| A callback or listener registered in autoconfig.cfg stops working after Firefox startup, or works intermittently across restarts | [AUTOCONFIG_VAR_SCOPING](traps/AUTOCONFIG_VAR_SCOPING.md) | autoconfig | 2026-09-20 |
| Services.scriptloader.loadSubScript throws 'Trying to load untrusted URI' for a profile file:// path, but no error is shown for app-bundle paths | [LOAD_SUBSCRIPT_UNTRUSTED_URI](traps/LOAD_SUBSCRIPT_UNTRUSTED_URI.md) | autoconfig | 2026-09-20 |
| Services.obs.addObserver registered in autoconfig.cfg compiles without error but the observe() callback is never called | [OBSERVER_NEVER_FIRES_FROM_AUTOCONFIG](traps/OBSERVER_NEVER_FIRES_FROM_AUTOCONFIG.md) | autoconfig | 2026-09-20 |
| Script detects the wrong Firefox profile -- finds a 'default' profile that Firefox release does not actually use | [PROFILES_INI_DEFAULT_FLAG_WRONG_PROFILE](traps/PROFILES_INI_DEFAULT_FLAG_WRONG_PROFILE.md) | install | 2026-09-20 |

## Reference

Simply true, and expensive to re-derive.

| page | summary | verified |
|---|---|---|
| [relative window size calculation](reference/screen-size-calculation.md) | how fixed-window-size.uc.js computes target dimensions from screen.availWidth/availHeight | 2026-09-20 |

## Decisions

Why the repo is the way it is. A merged decision is immutable -- supersede
it with a new one rather than editing it.

- [Inline script assembly instead of runtime loadSubScript](adr/0001-inline-assembly-over-loadsubscript.md)

<!-- END GENERATED INDEX -->
