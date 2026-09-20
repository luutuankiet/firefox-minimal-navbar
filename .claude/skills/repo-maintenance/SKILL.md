---
name: repo-maintenance
description: This repo keeps a catalogue of its own traps -- failure modes that produce no error, so you find them by symptom, not by stack trace -- plus reference pages and decision records. Use before debugging behaviour that is wrong but not crashing, before editing autoconfig or userChromeJS code, and whenever you finish debugging something that cost more than an hour.
---

# Traps in this repo

Most of what has cost time here fails **silently**. There is no stack trace,
so the catalogue below is keyed on **the symptom you would observe**, not on
the subsystem at fault.

**Before you touch autoconfig or userChromeJS code, scan this table.**
Then open exactly one file. Each page is self-contained.

<!-- BEGIN GENERATED INDEX -- edit the pages, not this block -->

## Traps

Failure modes that produce no error message, indexed by the symptom you
would observe. Read before debugging behaviour that is wrong but not
crashing.

| symptom | page | area | verified |
|---|---|---|---|
| A callback or listener registered in autoconfig.cfg stops working after Firefox startup, or works intermittently across restarts | [AUTOCONFIG_VAR_SCOPING](../../../docs/traps/AUTOCONFIG_VAR_SCOPING.md) | autoconfig | 2026-09-20 |
| Services.scriptloader.loadSubScript throws 'Trying to load untrusted URI' for a profile file:// path, but no error is shown for app-bundle paths | [LOAD_SUBSCRIPT_UNTRUSTED_URI](../../../docs/traps/LOAD_SUBSCRIPT_UNTRUSTED_URI.md) | autoconfig | 2026-09-20 |
| Services.obs.addObserver registered in autoconfig.cfg compiles without error but the observe() callback is never called | [OBSERVER_NEVER_FIRES_FROM_AUTOCONFIG](../../../docs/traps/OBSERVER_NEVER_FIRES_FROM_AUTOCONFIG.md) | autoconfig | 2026-09-20 |
| Script detects the wrong Firefox profile -- finds a 'default' profile that Firefox release does not actually use | [PROFILES_INI_DEFAULT_FLAG_WRONG_PROFILE](../../../docs/traps/PROFILES_INI_DEFAULT_FLAG_WRONG_PROFILE.md) | install | 2026-09-20 |

## Reference

Simply true, and expensive to re-derive.

| page | summary | verified |
|---|---|---|
| [relative window size calculation](../../../docs/reference/screen-size-calculation.md) | how fixed-window-size.uc.js computes target dimensions from screen.availWidth/availHeight | 2026-09-20 |

## Decisions

Why the repo is the way it is. A merged decision is immutable -- supersede
it with a new one rather than editing it.

- [Inline script assembly instead of runtime loadSubScript](../../../docs/adr/0001-inline-assembly-over-loadsubscript.md)

<!-- END GENERATED INDEX -->

The same tables, browsable, are [docs/README.md](../../../docs/README.md).

## Adding a trap

Write one when you have just spent real time on something that would have
taken minutes if someone had told you. Three tests, all must pass:

1. **It has a symptom.** If a fact is merely true, it is reference, not a trap.
2. **Nothing cheaper catches it.** Stop at the first rung that holds:

   | rung | use when | this repo |
   |---|---|---|
   | make it a **type error** | expressible in the type system | no type checker |
   | make it a **test** | assertable behaviour | there is no test runner |
   | **comment at the site** | exactly one line where someone gets it wrong | yes, where obvious; cite inline |
   | **a doc** | mistake can be made from several files, or a file that does not exist yet | the catalogue above |

   Before adding one, say which single line you would have commented instead.
   If you can name it, comment it and stop.
3. **It is not already in the table.** Extend the existing file, not a new one.

Then:

- **Filename is the identifier.** `SCREAMING_SNAKE.md`, describing the symptom.
  Never renamed -- edit the body if understanding changes.
- **`symptom:` is the search key.** What a frustrated person would paste into a
  search box. If the console prints something, put the console text verbatim.
- **Date it.** `verified:` is the day someone last confirmed it in running code.
- **Regenerate**: `scripts/gen-docs-index.sh`.

## Writing the body

The reader has no other context loaded. Resolve every reference inline.
Lead with the symptom, then the mechanism, then the fix, then how to verify.
Include the evidence -- verbatim error text, measured values, quoted code.

## The other collections

| directory | what belongs there | frontmatter |
|---|---|---|
| `docs/traps/` | it has a symptom | `symptom`, `area`, `verified` |
| `docs/architecture/` | where behaviour lives | `title`, `covers`, `verified` |
| `docs/reference/` | simply true, no symptom | `title`, `summary`, `verified` |
| `docs/adr/` | why the repo is the way it is | none; `# ` heading is the entry |

## Decision records

`docs/adr/NNNN-kebab-slug.md`, sequential. Offer one only when **all three** hold:

1. **hard to reverse**
2. **surprising without context**
3. **the result of a real trade-off**

One to three sentences: the context, what was decided, why.

**A merged record is immutable.** Supersede with a new file naming what it
replaces. The old one stays readable.

## Removing a trap

If the underlying cause is fixed, **delete the file** and say so in the commit
message. Do not leave a "fixed in vX" note -- a stale trap costs a reader the
same time as a real one.
