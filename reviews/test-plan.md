# Test plan — safe-rm

Maps **baseline coverage** and **finding lock-in (TP-*)** to `tests/`.  
**Product suite:** `./tests/run_dry_run.sh` (`src/safe-rm`). One subject is one script. Subjects: `surface`, `scratch`, `paths`, `switches`, `about`, `menu`, `swap`, `termux`, `verbal`, `uname`.  
**Type 0 snapshot suite:** `./tests/run.sh` also runs that product suite, then the older snapshot suite.  
**Last update:** 2026-11-27 (ship unit 1.0.23. Domain suite is one subject per script. Dry-run PASS=836 FAIL=0. Place-setup PASS=38 FAIL=0. Two-layer PASS=37 FAIL=0. Type 0 PASS=142 FAIL=0 SKIP=0. `TP-UNAME-01` through `TP-UNAME-04` are in `tests/test_srm_uname.sh`. Host reads go through `util_uname`. `--uname-s` replaces `SRM_UNAME`. Prior 2026-10-08: ship unit 1.0.22. Dry-run suite PASS=794 FAIL=0. `TP-SRM-43` names the path and `$0` when the remover exits non-zero. `TP-SRM-44` calls Termux coreutils as `coreutils --coreutils-prog=rm`. Prior 2026-10-07 multiple start names: `TP-SRM-27` already in `tests/run_dry_run.sh`. Prior 2026-10-02 menu language 1.0.0: front **5**, thirteen codes, `TP-CLI-24`. Dry-run suite PASS=760 FAIL=0 on ship unit 1.0.20. Domain 1.2.21 points at that requirement and does not own the copy. Domain 1.2.20: the password database is not on the refusal list. The login home, `/home`, and a folder under `/home` outside this login stay refused. `TP-SRM-20` allows an account home outside that list. Domain 1.2.19: a stop signal during a remove leaves the process, a missing scratch directory is not an empty path, and the cache leaf is removed on exit. `TP-SRM-42` is in `tests/run_dry_run.sh`. Storage `1.1.2`. `TP-SRM-35` is still TODO. Ship unit 1.0.19)

Status: **have** = automated today · **TODO** = needed · **n/a** = not applicable / product choice

---

## Baseline coverage (Type 0 snapshot suite)

These rows are what `tests/test_cli.sh` asserts against the older snapshot. Product proof for `src/safe-rm` is the domain table below.

| Area | Coverage | Evidence |
|------|----------|----------|
| Syntax | have | `sh -n selfmanaged` |
| Companion digest matches ship unit | have | `selfmanaged.sha256` check in suite |
| version / help / about human + JSON | have | `tests/test_cli.sh` |
| help must not list CHECKSUM | have | test_cli |
| about must not include CHECKSUM | have | test_cli |
| about storage fields | **have** | effective_storage / storage_dir |
| Storage isolation / dir exists | **have** | test_cli after SM-STOR wire |
| Unknown command fail-closed | have | test_cli |
| quiet / env -u HOME | have | test_cli |
| Zero-arg Type O paths | have | test_cli + lifecycle |
| self-uninstall --json without --force | have | confirm_required |
| Install / re-install idempotent | have | test_install_lifecycle |
| version-check / self-update / checksum / downgrade | have | lifecycle |
| GLOBAL_BIN isolate under multi-install hosts | **have** | `ci_isolated_env` (1.2.2) |

**Baseline result (2026-07-16 origin fix):** PASS=102 FAIL=0 SKIP=0  
**Baseline re-run (2026-07-19 product review):** PASS=102 FAIL=0 SKIP=0  
**Baseline re-run (2026-08-11 1.2.2):** PASS=102 FAIL=0 SKIP=0  
**Baseline re-run (2026-09-02 1.2.3):** PASS=108 FAIL=0 SKIP=0  
**Baseline re-run (2026-09-06 1.2.4):** PASS=117 FAIL=0 SKIP=0  
**Baseline re-run (2026-09-27 1.3.1):** PASS=142 FAIL=0 SKIP=0

---

## safe-rm domain (`TP-SRM-*`)

**Suite entry:** `./tests/run_dry_run.sh`  
**Ship unit:** `src/safe-rm`  
**Law:** `requirement-domain-safe-rm`  
**Mode:** `--dry-run` only. The suite does not call a real remove.

| ID | Coverage | Evidence |
|----|----------|----------|
| `TP-SRM-01` .. `TP-SRM-04` | Syntax, version, help, digest | `tests/run_dry_run.sh` |
| `TP-SRM-05` .. `TP-SRM-06` | Allowed temporary path is not removed | same |
| `TP-SRM-07` .. `TP-SRM-13` | Login home, `/home`, `/usr/bin`, `/`, mixed command | same |
| `TP-SRM-20` | An account home outside the login home, `/home`, and the system directories is allowed and is not created or removed | same |
| `TP-SRM-14` .. `TP-SRM-19` | JSON, usage, unknown command, about, quiet | same |

---

## Finding-linked TP rows

| TP-ID | Related finding / lesson | Intent | Status | Target / notes |
|-------|--------------------------|--------|--------|----------------|
| TP-STOR-01 | SM-STOR-01, L-STOR-01 | Storage resolver invoked; root exists | **have** | test_cli about + dir exists |
| TP-STOR-02 | SM-STOR-02 | Product law documents storage | **have** | requirement-shell-cli-storage.md |
| TP-STOR-03 | SM-TEST-01 | Isolation: path under APP_NAME + user | **have** | test_cli isolation |
| TP-HYG-01 | SM-HYG-01 | Companion `*.tmp` not present | **have** | removed; gitignore `*.tmp` |
| TP-ID-01 | SM-ID-01 | `APP_NAME="…"` hard-assign | **have** | static + extractors |
| TP-OUT-01 | SM-OUT-01 | about JSON storage fields | **have** | test_cli |
| TP-CSUM-01 | SM-SEC-01, L-CSUM-01 | help/about never advertise CHECKSUM | **have** | test_cli |
| TP-BOOT-01 | L-BOOT-01 | Always reach app_main under pipe | **have** | Indirect via zero-arg |
| TP-UNIN-01 | L-UNIN-01 | self-uninstall --json no force → confirm_required | **have** | test_cli + lifecycle |
| TP-SETU-01 | L-SETU-01 | env -u HOME still works | **have** | test_cli |
| TP-CITE-TERM-01 | L-CITE-TERM-01 | Bootstrap footer cites requirements | **have** | static fix |
| TP-JSON-RAW-01 / TP-CLI-12 | L-JSON-RAW-01, SM-PLAN-01 | `out_json` `@key` raw nested | **have** | `tests/test_cli.sh` — unquoted array/object; string keys stay quoted; JSON=0 no-op |
| TP-CS-01 | coding-style REQ | No `util_sudo` / command-position `sudo` | **have** | `tests/test_cli.sh` static |
| TP-ISO-GLOBAL-01 | SM-REV-01 / gitlab-nginx specialize | Isolated GLOBAL_BIN for lifecycle | **have** | helpers + lifecycle/cli env |
| TP-INST-MAYBE-01 / TP-LC-10 | SM-BUG-01, L-INST-MAYBE-01 | Not installed + QUIET/JSON **through `inst_maybe_install`** must place or fail closed (not `return 0` skip) | **have** | `tests/test_install_lifecycle.sh` |
| TP-SI-01 | shell-cli-self-install | `self-install` with script `$0` copies; dead `SCRIPT_URL` still places | **have** | `tests/test_cli.sh` |
| TP-SI-02 | shell-cli-self-install | Local dest mode **0700** | **have** | `tests/test_cli.sh` |
| TP-SI-03 | shell-cli-self-install | NI empty argv is self-install (copy), not help | **have** | `tests/test_cli.sh` |
| TP-SI-04 | shell-cli-self-install | Interpreter `$0` (`sh -s`) uses channel download | **have** | `tests/test_cli.sh` |
| TP-SI-05 | shell-cli-self-install | Second `self-install` already-installed no-op | **have** | `tests/test_cli.sh` |
| TP-SI-06 | shell-cli-self-install | Help lists `self-install` | **have** | `tests/test_cli.sh` |
| TP-SI-07 | L-DEST-0711-01 | No live `chmod +x`; `inst_cli_dest_mode` names 0755/0700 | **have** | `tests/test_cli.sh` |
| TP-SI-08 | L-DEST-0711-01 | Isolated GLOBAL_BIN dest **0755**; leftover **0711** healed | **have** | `tests/test_cli.sh` |
| TP-CLI-EMPTY-01 | L-MENU-01 | Interactive empty argv (`TTY=1`, not quiet, not json) opens the numbered menu and does not place. Non-interactive empty argv stays TP-SI-03 on the bootstrap snapshot | **have** | `tests/run_dry_run.sh` (ship unit `src/safe-rm`) |
| TP-CLI-17 | L-MENU-01 | TTY row is bold short name + italic gray explain; header nametag | **have** | `tests/run_dry_run.sh` |
| TP-CLI-19 | L-MENU-01 | Bad pick reprints that layer; process stays up (`out_error`, not `out_die`) | **have** | `tests/run_dry_run.sh` |
| TP-CLI-21 | L-MENU-01 | Finished **82** redisplays the front board | **have** | `tests/run_dry_run.sh` |
| TP-CLI-22 | L-MENU-01 | Off-TTY `menu` is help. Under **8**, **87** is listed and **81** is omitted | **have** | `tests/run_dry_run.sh` |
| TP-CLI-24 | requirement-shell-cli-language 1.0.0 | Front **5**. Rows **51–63** save the language leaf under a scratch `HOME`. Back and reserved **50** / **64** / **69** do not write it. An unrecognized line stays English. `SRM_LANG` overrides and does not rewrite. Japanese and Korean help and about headings follow the language. JSON about stays English. `language` is not an argv verb. Nothing is removed | **have** | `tests/run_dry_run.sh` |
| TP-CLI-SRM-01 | L-MENU-01 | Front board has the remove-guard category plus **8** and **9**. `rm` is **11** under **1**, not on the front board | **have** | `tests/run_dry_run.sh` |
| TP-CLI-SRM-02 | L-MENU-01 | **11** lists subfolders of the current path, then **custom-path**, then **0** Back. Empty custom path and a bad pick reprint that board. Nothing is removed | **have** | `tests/run_dry_run.sh` |
| TP-SRM-SWAP-01 | domain 1.2.6 | Setup moves a fixture `rm` to `origin-rm` and points `rm` at this program. Second setup does not move again. `restore` reverses it. Non-admin setup moves nothing. No real directory remove | **have** | `tests/run_dry_run.sh` (`SRM_SWAP_ROOT=/tmp/safe-rm-swap.*`) |
| TP-SRM-29 | domain 1.2.6 §2.0.2 | An empty fixture directory does not stop setup. A regular `rm` in the other directory is moved. A BusyBox symlink is not renamed; `origin-rm` runs `busybox rm`. Nothing is executed | **have** | `tests/run_dry_run.sh` (`SRM_SWAP_ROOT` and `SRM_SWAP_BIN`) |
| TP-SRM-30 | domain 1.2.6 §2.0.3 | Termux `$PREFIX/bin/rm`. A regular file is moved. A `toybox` or `coreutils` symlink is not renamed. An empty `bin` does not ask for an admin login. `/usr/bin/rm` stays. Nothing is executed | **have** | `tests/run_dry_run.sh` (`SRM_TERMUX_PREFIX=/tmp/safe-rm-swap.*`) |
| TP-SRM-31 | domain 1.2.7 §2.0.4 | Termux blacklist. `$PREFIX/var` and the other prefix system directories are refused and remain. `$PREFIX/var/log` and `$PREFIX/share` are allowed and remain. `rm -rf $PREFIX/var --dry-run` refuses. Without the test prefix, `/var` is still refused. Nothing is executed | **have** | `tests/run_dry_run.sh` (`SRM_TERMUX_PREFIX=/tmp/safe-rm-swap.*`) |
| TP-SRM-32 | domain 1.2.8 | `self-install` and `self-update` run setup against `/tmp/safe-rm-swap.*`. The guard bytes are the placed file, including a newer download. Nothing is executed. The 1.2.8 non-root skip is superseded by domain 1.2.9 §2.0.5 | **have** | `tests/test_place_setup.sh` |
| TP-SRM-33 | domain 1.2.11 §2.0.5 | Measure 1 under a scratch `HOME`, as ship unit 1.0.11. The host line is `--uname-s Darwin`. Shell startup files use `--rc-root` on that home. Profile-ensure creates a missing `.profile` that sources `.bashrc` and keeps an existing marker. Path-ensure names `~/.local/bin` once in `.bashrc`. A second run does not append again. `sudo` is not called. Nothing is executed | **have** | `tests/test_two_layer.sh` |
| TP-SRM-35 | self-install 1.2.1 §2.7 | When `PATH` has `/bin` before `/usr/local/bin`, the line `export PATH="${HOME}/.local/bin:/usr/local/bin:$PATH"` is written once on `.bashrc`, `.zshrc`, `.zshenv`, `.profile`, and Fish. `${HOME}/.local/bin` stays first and `/usr/local/bin` stays ahead of `/usr/bin`. An existing `.profile` body stays. A second run does not append again. Nothing is executed | **TODO** | not in the suite yet |
| TP-SRM-36 | domain 1.2.13 | Remove-check scratch directory stays mode `0700` when `mktemp -d` returns `0600` and when umask is `0177`. Dry-run of an allowed directory still allows it. The scratch directory is not left behind. Nothing is executed | **have** | `tests/run_dry_run.sh` |
| TP-SRM-40 | domain 1.2.17 | Absent `mktemp`, and a temp maker that exits without creating a directory, still allow a dry-run of an allowed path. The scratch directory is a cache subdirectory, mode `0700`, including under umask `0177`. It is not left behind. The path remains. Nothing is executed | **have** | `tests/run_dry_run.sh` |
| TP-SRM-37 | domain 1.2.14 | From an allowed temporary directory, `.`, `..`, and `./` are refused and the directory remains. `./file` and `leaf/../leaf` stay allowed. `leaf/..` is refused. JSON class is `DENY-DOT`. `rm -- -rf` is a path. `rm -rf` with no path is not. Nothing is executed | **have** | `tests/run_dry_run.sh` |
| TP-SRM-38 | domain 1.2.15 | After setup, `reset` points the fixture `rm` at `origin-rm`. `origin-rm` and `safe-rm` stay. A missing `origin-rm` changes nothing. A non-admin `reset` leaves `/usr/bin/rm`. Nothing is executed | **have** | `tests/run_dry_run.sh` |
| TP-SRM-39 | domain 1.2.16 | With `--verbal`, a finished remove names the caller and each path. On a terminal those names are italic. `--json` keeps the sentence without `--verbal`. The fixture `origin-rm` exits 0 and does not unlink. The path remains. A refusal does not exec it | **have** | `tests/run_dry_run.sh` |
| TP-SRM-41 | domain 1.2.18 | Without `--verbal`, a finished remove prints no caller line and no `[OK]`. The fixture still receives the path and does not receive `--verbal`. `--verbal` with `--quiet` still hides the line. The path remains | **have** | `tests/run_dry_run.sh` |
| TP-SRM-42 | domain 1.2.19 | A stop signal during a remove exits `1` and does not report an empty path or `/flags`. A removed scratch directory says the scratch directory is gone. The cache leaf is mode `0700` while alive and is gone after exit. The path remains. Nothing is executed | **have** | `tests/run_dry_run.sh` |
| TP-SRM-43 | domain 1.2.26 | When the fixture `origin-rm` under `/tmp/safe-rm-swap.*` exits non-zero, stderr is one line naming the path and `$0`. Two paths stay in that line. The fixture's own text is hidden. The status is the fixture's status. `--json` puts the sentence in `message`. `--quiet` still shows the line. The path remains | **have** | `tests/run_dry_run.sh` |
| TP-SRM-44 | domain 1.2.22 | An origin script that runs `coreutils rm` is not executed. The guard execs `coreutils --coreutils-prog=rm` and forwards `-f` and the path. Stderr does not say `invalid option`. The fixture logs its arguments and does not unlink. The path remains | **have** | `tests/run_dry_run.sh` |
| TP-SRM-27 | L-START-01, `requirement-shell-multiple-appname` 1.0.1 | Product name accepts the word and the switch. Remover name accepts the switch. A bare lifecycle word is a dry-run path and the link stays. A switch mixed with a path removes nothing. No second runner. Portable cases stay on the multiple-start-names proof mold | **have** | `tests/run_dry_run.sh`. 2026-10-07 mold review did not re-run the suite |
| TP-SRM-34 | domain 1.2.11 §2.0.5 | Measure 2 under `/tmp/safe-rm-swap.*` with a sudo stand-in. Linux calls the stand-in for measure 2 only after measure 1. Darwin does not call it and leaves the fixture `/bin/rm`. A BusyBox symlink is not renamed. No real `sudo`. No host `/bin` write. Nothing is executed | **have** | `tests/test_two_layer.sh` (`SRM_SUDO` stand-in, `SRM_DELEGATE_MEASURE2=1`) |
| TP-CACHE-01 | storage 1.1.0 | `about` prints Cache folder used, preferred, 1st fallback, 2nd fallback, and Persistence storage. JSON has `cache_used`, `cache_preferred`, `cache_fallback`, `cache_fallback_2`, `persistence_storage`. No Storage (effective) label | **have** | `tests/run_dry_run.sh` |
| TP-CACHE-02 | storage 1.1.2 | Linux `/dev/shm/cache/cache-${APP_NAME}-${login}-$$`, then `/tmp/cache/...`, then `${HOME}/.cache/cache-${APP_NAME}-$$`. Git Bash and Mac chains. Silent skip. The leaf is removed when the process exits. Persistence `${HOME}/.local/${APP_NAME}` remains. Suite does not assign HOME | **have** | `tests/run_dry_run.sh` |
| TP-CACHE-03 | storage 1.1.1 | `util_mktemp` writes an mktemp name under the cache leaf, refuses a `$$` file-name template, and when the temp maker is absent writes a mode-`0600` file under that leaf | **have** | `tests/run_dry_run.sh` |
| TP-UNAME-01 | script-coding 1.0.2 | No `$(uname` and no backtick `uname` outside `util_uname`. `command -v uname` may stay. An overlay with no verb opens the menu. The run does not plant a file named `uname`. Human help lists the three switches under Test-purpose | **have** | `tests/test_srm_uname.sh` |
| TP-UNAME-02 | interface 1.2.11, storage 1.1.4 | `--uname-s` may follow the verb. The last WORD wins. Darwin selects the Mac cache chain. `MINGW64_NT-10.0` selects the Git Bash cache chain | **have** | `tests/test_srm_uname.sh` |
| TP-UNAME-03 | domain 1.2.30 | `--uname-a` containing Android is not a command. `--uname-s` is not forwarded. `--rc-root` receives the PATH line and the install home's `.bashrc` stays absent. The leaf stays | **have** | `tests/test_srm_uname.sh` |
| TP-UNAME-04 | interface 1.2.11, zero-arguments 1.3.4 | A missing, empty, or dash-leading WORD exits 1, names the switch, and includes `Next:`. `--json` makes that die `"type":"out_error"` | **have** | `tests/test_srm_uname.sh` |

---

## Rules

1. Closing a **bug** finding updates the matching TP to **have**.  
2. Do not mark TP **have** without a suite assertion (or documented static fix for cite/ID).  
3. Domain proof is `tests/run_dry_run.sh` (`TP-SRM-*`, `TP-UNAME-*`). One subject is one script. The Type 0 snapshot suite is not that proof.  
