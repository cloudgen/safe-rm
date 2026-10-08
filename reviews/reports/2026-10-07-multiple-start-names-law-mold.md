# Multiple start names law mold — safe-rm — 2026-10-07

## Verdict

**Pass** for the portable law mold, the blank checklist, and the proof mold. The ship unit was not edited. `VERSION` stays `1.0.22`. This review did not re-run the suite. Existing product proof is `TP-SRM-27` in `tests/run_dry_run.sh`. The blank checklist stays blank. This report is the filled walk.

## Class gate

Software-development. One Active `requirement-class-software-dev.md`. Pass. Registry stays **20** Active (1 class, **18** shell, 1 domain). No new requirement file.

## Lessons loaded

| Lesson | This review |
|--------|-------------|
| L-REQ-CIAO-URL-01 | Open. This change did not retarget organization URLs. |
| L-CSUM-01 | Partial. Companion digest and help/about were not in scope. |
| L-MENU-01 | Closed. No command on the product name stays the numbered menu. No command on the remover name stays the remove. Not re-tested in this review. |
| L-BOOT-01 | Closed. The mold keeps bootstrap on `app_main`, including a shell-interpreter start name. The ship unit was not edited. |
| L-CITE-01 | Closed. The mold says product source cites the live requirement. No ship-unit comment was added. |
| L-START-01 | Recorded below. The failure mode is already covered by `requirement-shell-multiple-appname` 1.0.1 and `TP-SRM-27`. |

## What was added

| ID | File | Role |
|----|------|------|
| `LM-SHELL-MULTIPLE-START-NAMES` 1.0.0 | `docs/templates/requirements/template-shell-multiple-start-names.md` | Law mold. Start-name verb table and a POSIX dispatcher sample |
| `CL-SHELL-MULTIPLE-START-NAMES` | `docs/templates/checklists/checklist-shell-multiple-start-names.md` | Blank gate |
| `PM-SHELL-MULTIPLE-START-NAMES-TEST-PLAN` 1.0.0 | `docs/templates/tests/template-shell-multiple-start-names-test-plan.md` | Proof mold. No second runner |

`SK-SHELL-MULTIPLE-START-NAMES` is 1.0.1 and cites those three IDs. The sample uses `{{APP_NAME}}` and `{{APPLET_NAME}}`. BusyBox rows stay in the mold as the multi-call example. Product law `requirement-shell-multiple-appname` 1.0.1 lists only `safe-rm` and `rm`, because this program does not exec BusyBox.

## Checklist walk

Walked `CL-SHELL-MULTIPLE-START-NAMES` against the mold and against the existing product law. Boxes on the blank form stay unchecked.

| Gate | Result |
|------|--------|
| Start name is the basename of `$0` | Pass. Mold §3.1. Product compare is `srm_invoked_as_rm`: basename equal to `rm` |
| Exact equality does not treat a leading-dash basename as the applet | Pass. Mold sample. Product `rm` test does not strip a dash |
| One row per start name per routed verb, plus no command | Pass. Mold table. Product pair table is that card for `safe-rm` and `rm` |
| Product word and `--` switch are the same command | Pass. `safe-rm about` is `rm --about` |
| Applet bare word is an operand | Pass in law. `TP-SRM-27` dry-runs each bare lifecycle word on the command named `rm` and leaves the link |
| Applet with no command is not the product menu | Pass in law. `TP-SRM-25` expects “No path was given” and no `Choice:` |
| A switch mixed with another token removes nothing | Pass in law. `TP-SRM-27` mixed `--version` plus a path exits 1 |
| Shell-interpreter `$0` still enters `app_main` | Pass. Mold rule. Ship unit not edited |
| One `APP_NAME`, one README display name | Pass. `safe-rm` stays the display name |
| BusyBox rows only when the product execs BusyBox | Pass. Product requirement omits them. Mold keeps them as the class example |
| Help says the split | Pass in existing help text asserted by `TP-SRM-27` (`rm version removes a link named version`) |
| Under command line for normal user only | Pass on the mold. The specialized requirement already has that heading. This review did not edit it |
| Product source cites the requirement, not the mold | Pass. Ship unit was not edited |
| Fixture or dry run. No real remover. No real directory removal | Pass. Proof mold forbids both. `TP-SRM-27` uses `--dry-run` and checks the link still exists |
| No session login in the law notes | Pass. The mold keeps a portable owner token and does not name this login |

## Proof

`TP-SRM-27` in `tests/run_dry_run.sh` already covers the product pairs: `--version` and `--help` on both start names, bare lifecycle words as dry-run paths, a mixed switch that removes nothing, and `safe-rm rm version` as a path. An earlier run of that suite on this checkout recorded PASS=794 FAIL=0, including `TP-SRM-27` and `TP-SRM-04`. This review did not run the suite again and does not add a runner.

The proof mold says to cite that existing TP id. BusyBox call cases stay on `PM-SHELL-BUSYBOX-COREUTILS-TEST-PLAN` and are not asserted as this product’s start-name rows.

## Not done

The checkout is not installed. The live guard and any phone copy stay the installed version until a later install. `src/safe-rm` and `src/safe-rm.sha256` were not changed. Domain law stays 1.2.28. Interface law stays 1.2.10. No filled copy was written under `docs/checklists/`.
