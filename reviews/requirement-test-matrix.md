# Requirement–test matrix — safe-rm

**Updated:** 2026-11-27. Ship unit `1.0.23`.

`./tests/run.sh` on that date: dry-run PASS=836 FAIL=0, place-setup PASS=38 FAIL=0, two-layer PASS=37 FAIL=0, Type 0 PASS=142 FAIL=0 SKIP=0.

Every TP row stays in `reviews/test-plan.md`. This file maps the requirements this change bumped.

| Requirement | Version | Proof | Status |
|-------------|---------|-------|--------|
| `requirement-shell-script-coding` | 1.0.2 | `TP-UNAME-01`. Syntax and `env -u HOME` stay `TP-CLI-01` and `TP-SETU-01` | have |
| `requirement-shell-cli-interface` | 1.2.11 | `TP-UNAME-02`, `TP-UNAME-04`. `--verbal` stays `TP-SRM-41` | have |
| `requirement-shell-cli-zero-arguments` | 1.3.4 | `TP-UNAME-01` (overlay with no verb is the menu), `TP-UNAME-04`. Quiet/JSON place stays `TP-LC-10` | have |
| `requirement-shell-cli-storage` | 1.1.4 | `TP-CACHE-01`, `TP-CACHE-02`, `TP-CACHE-03`. Mac and Git Bash chains in the about subject use `--uname-s`. `TP-UNAME-02` | have |
| `requirement-domain-safe-rm` | 1.2.30 | `TP-UNAME-01` through `TP-UNAME-04`. `TP-SRM-33` and `TP-SRM-34` use `--uname-s` and `--rc-root`. The rest of `TP-SRM-*` stays in the subject scripts | have. `TP-SRM-35` is still TODO |
| `requirement-shell-modular-function-design` | Active | Inventory names `util_uname`, `srm_rc_home`, and `srm_take_test_purpose` | have |

`TP-LC-31` and an `rc-test --root` verb are not claimed. `--rc-root` is the run-wide overlay.

Filled checklists stay off the published tree.
