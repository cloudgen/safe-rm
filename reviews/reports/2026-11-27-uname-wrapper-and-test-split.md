# Review — uname wrapper and test split

**Date:** 2026-11-27  
**Ship unit:** `src/safe-rm` `1.0.23`  
**Verdict:** Pass

## Decision

The host line is specialized from the sibling `util_uname` shape. `--uname-s WORD` and `--uname-a WORD` overlay `uname -s` and `uname -a` for one run. `--rc-root DIR` is the shell startup folder for that run. The three switches are not commands. A missing, empty, or dash-leading word dies and names the switch, including `Next:`. `--json` makes that die `"type":"out_error"`. The word is data and is not evaluated. `-m`, `-o`, and `-r` stay the real `uname`. There is no `rc-test` verb and no `--uname-m`.

`SRM_CACHE_HOST` remains an explicit cache-chain override. `MSYSTEM` still selects Git Bash before the uname line. `SRM_TERMUX_PREFIX` still short-circuits Termux. `SRM_UNAME` is gone. The measure-2 child receives `SRM_UNAME_S` and `SRM_UNAME_A` because its argv is only the verb.

The domain suite is one subject per script, sourced by `tests/run_dry_run.sh`. `all` is one process. Subjects: surface, scratch, paths, switches, about, menu, swap, termux, verbal, uname.

Law: script-coding `1.0.2`, interface `1.2.11`, zero-arguments `1.3.4`, storage `1.1.4`, domain `1.2.30`. The filename-selected applet text already in the tree is domain `1.2.29`. That law does not change the ship unit.

## Proof

| Suite | Result |
|-------|--------|
| `tests/run_dry_run.sh` | PASS=836 FAIL=0 |
| `tests/test_place_setup.sh` | PASS=38 FAIL=0 |
| `tests/test_two_layer.sh` | PASS=37 FAIL=0 |
| Type 0 (`src/selfmanaged`) | PASS=142 FAIL=0 SKIP=0 |

`TP-UNAME-01` through `TP-UNAME-04` are in `tests/test_srm_uname.sh`. Companion `src/safe-rm.sha256` matches the ship unit (`TP-SRM-04`).

An earlier full run in the same session reported three scratch-directory mismatches (`TP-SRM-36`, `TP-SRM-40`) while other `safe-rm` processes could still have a `safe-rm-work.*` directory under the cache roots. The scratch subject alone, then a clean `./tests/run.sh`, both passed. Those three rows stay have.

## Checklist

- One subject, one script. The runner accepts that subject name.
- A fatal overlay names the switch and includes `Next:`.
- Tests do not plant a `PATH` file named `uname`.
- `--rc-root` is not a substitute for `HOME`. The Darwin setup case still sets `HOME` because the binary lands in `${HOME}/.local/bin`.
- `rc-test --root` / `TP-LC-31` stays unclaimed.
- Filled checklist files stay off the published tree.

## README

The menu fences were copied from a live terminal on `1.0.23`. Color codes were removed. The header is `**safe-rm**(*1.0.23*)`. Test-purpose switches were not passed. The language board is included. The self-install row on that terminal expanded the login home. The fence keeps `${HOME}` so the sample is the source token, not this machine's path.
