**file**: docs/requirements/requirement-shell-alpine-busybox.md
**Status**: Active (Version 1.0.1)
**Philosophy**: CIAO **v2.10.2** / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered / Over-protect)

## 1. Purpose

This requirement names how safe-rm treats Alpine when `/bin` and `/usr/bin` are different directories and the system `rm` is BusyBox. The same filename rule covers an operating system whose userspace is BusyBox. `/bin/rm` is a filename-selected applet: changing that filename changes the command. Renaming the symlink, and renaming it then wrapping the new file in a script named `rm`, are the same failure. The before/after path table stays in `requirement-domain-safe-rm` §2.0.2. The applet script shape (`busybox rm`) stays in that file’s §2.0.3. The BusyBox version line stays in `requirement-shell-busybox-version`. Ship unit `1.0.21` already follows the Alpine table. Adding the filename rule does not change `VERSION`.

### 1.1 Human-facing

**In one sentence:** On Alpine, and on a BusyBox operating system, `/bin/rm` stays a BusyBox link until setup points it at this program, a missing `/usr/bin/rm` stays missing, and the remover runs `busybox rm` while `busybox` keeps its own filename.

| Box | Meaning | Example |
|-----|---------|---------|
| You / this login | You run setup. Measure 2 still belongs to root when `/usr/bin/rm` is absent | `safe-rm setup` |
| The kit | BusyBox at `/bin/rm`, a symlink. A renamed copy, and a script named `rm` that runs that copy, are the same failure | `busybox rm` |
| Not this file | The full before/after grid, and the version line | Domain §2.0.2, and `busybox` with no arguments |

| Includes | Excludes |
|----------|----------|
| Both paths, the absent `/usr/bin/rm`, and the BusyBox symlink left in place | Creating `/usr/bin/rm` because that directory had no `rm` |
| `/bin/origin-rm` running `busybox rm`, and restore putting the symlink back | Reading or printing the BusyBox version |

| Surface | What you open | What for |
|---------|---------------|----------|
| `src/safe-rm` | ship unit | live behavior |
| `safe-rm setup` | command | the Alpine swap |
| `safe-rm restore` | command | the BusyBox symlink back at `/bin/rm` |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| Set up on Alpine | `/bin/rm` becomes the guard. `/bin/origin-rm` runs `busybox rm`. `/usr/bin/rm` stays absent | `safe-rm setup` |
| Put BusyBox back | `/bin/rm` is the BusyBox symlink again. `/bin/origin-rm` and `/bin/safe-rm` are gone | `safe-rm restore` |

## 2. Core Rules / Requirements (Mandatory)

1. **Different paths.** On Alpine, `/bin` and `/usr/bin` are different directories. The system `rm` is BusyBox. The command people type is `/bin/rm`, a symlink to BusyBox. `/usr/bin/rm` is often absent. Setup treats that host as normal.
2. **Check both.** Setup checks `/usr/bin/rm` and `/bin/rm`. No `rm` in `/usr/bin` does not cancel `/bin/rm`.
3. **Leave the missing path missing.** When `/usr/bin/rm` is absent, it stays absent. `/usr/bin/origin-rm` and `/usr/bin/safe-rm` stay absent.
4. **Leave the symlink.** A symlink to BusyBox is not renamed to `origin-rm`. BusyBox chooses the applet from the start name, so a file named `origin-rm` would not remove anything. Renaming that symlink and writing a script named `rm` that runs the renamed file is the same failure: BusyBox still sees the new filename. The same rule covers every other coreutils applet on that binary (`cp`, `mv`, `ls`, and the rest), and it covers an operating system whose userspace is BusyBox. `/bin/origin-rm` is a new regular file that runs `busybox rm` while `/bin/busybox` keeps its filename. The stored link text is what restore puts back. The script shape stays in the domain requirement §2.0.3. On this host the BusyBox file is `/bin/busybox`. A standalone regular file may still be moved (rule 9).
5. **After setup.** `/bin/rm` is a symlink to `/bin/safe-rm`. `/bin/safe-rm` is this program, mode `0755`. `/bin/origin-rm` is the remover. The full before/after grid stays in the domain requirement §2.0.2.
6. **Restore.** `restore` puts the BusyBox symlink back at `/bin/rm` and removes `/bin/origin-rm` and `/bin/safe-rm`.
7. **Same directory.** A host where `/bin` and `/usr/bin` are the same directory stays on the domain requirement §2.0.1. One `rm` and one `origin-rm` cover both names.
8. **Neither path.** When `/usr/bin/rm` and `/bin/rm` are both absent, setup writes nothing and exits non-zero.
9. **Regular file beside an empty directory.** A regular `rm` in the directory that has one is moved to `origin-rm` there. The empty directory is not written. The Alpine case in rule 4 is the BusyBox symlink, under the same both-paths check.
10. **Who runs measure 2.** Measure 2 still belongs to root when `/usr/bin/rm` is absent. This login does not move `/bin/rm` in the unprivileged process. Who may run it is `requirement-actor-role-subject`.
11. **Version line stays put.** The BusyBox version and the standalone-versus-multi-call split are `requirement-shell-busybox-version`. This file does not read `busybox` with no arguments and does not pass `--coreutils-prog`.
12. **Ship unit.** Ship unit `1.0.21` already follows this layout. Adding this requirement does not change that program.

### Failed to comply

These setups fail this requirement:

- Setup stops because `/usr/bin` has no `rm` while `/bin/rm` exists.
- Setup creates `/usr/bin/rm`, `/usr/bin/origin-rm`, or `/usr/bin/safe-rm` when `/usr/bin/rm` was absent.
- Setup renames the BusyBox symlink to `/bin/origin-rm`.
- Setup renames that symlink and writes a script named `rm` that runs the renamed file.

A complying setup on the BusyBox fixture says the empty path has no original `rm`, keeps BusyBox `rm` as `origin-rm`, and points `rm` at `safe-rm`. Nothing in that fixture is executed.

### 2.1 Implementation Notes (this project)

| Fact | Value |
|------|--------|
| Product | `safe-rm` |
| Ship unit | `src/safe-rm` |
| Version of the ship unit | `1.0.21` |
| Alpine table | Domain requirement §2.0.2. This file names the rules. That section keeps the grid |
| Applet script | Domain requirement §2.0.3. Marker `# safe-rm busybox-origin`. Exec is `busybox rm` |
| Version line | `requirement-shell-busybox-version`. Ship unit `1.0.21` does not read or print it |
| Who runs measure 2 | `requirement-actor-role-subject`. Root, including when `/usr/bin/rm` is absent |
| Proof | `TP-SRM-29` in `tests/run_dry_run.sh`. Two fixture directories under `/tmp/safe-rm-swap.*`. Nothing in the fixture is executed |
| Same-directory host | Stays on domain §2.0.1. This requirement does not install the tree |

### 2.2 Why This Requirement Exists (Direct CIAO Alignment)

- **CIAO Principle 2 – Intentional** (https://github.com/cloudgen/ciao): Alpine has one layout, both paths checked, the missing path left missing.
- **CIAO Principle 3 – Anti-fragile**: an empty `/usr/bin` does not hide a BusyBox `rm` in `/bin`.
- **CIAO Principle 10 – Least privilege**: measure 2 stays with root. This login does not move `/bin/rm`.
- **CIAO Principle 21 – Dual policies**: the law is written, and ship unit `1.0.21` is described as already following the table.

## Under command line for normal user only

When the product runs on Termux, Git Bash, Windows cmd, or the same class, this login stays this login.

**This requirement:** Alpine is a Linux host with `/bin` and `/usr/bin` apart. Measure 2 on that host still belongs to root. It is the same internal re-exec the domain requirement already names for Linux. It does not create an account. Termux, Git Bash, and Windows cmd do not use this Alpine table. On those hosts `/bin/rm` and `/usr/bin/rm` stay untouched, and this requirement does not call `sudo`.

| MUST | MUST NOT |
|------|----------|
| On Alpine, check `/bin/rm` and `/usr/bin/rm`, and leave an absent `/usr/bin/rm` absent | Create `/usr/bin/rm` because `/usr/bin` had no `rm` |
| On Alpine, write `/bin/origin-rm` so it runs `busybox rm` while `busybox` keeps its filename | Rename the BusyBox symlink to `origin-rm`, or rename it and wrap the new file in a script named `rm` |
| Keep measure 2 with root on that Linux host | Move `/bin/rm` from the unprivileged process |
| On Termux, Git Bash, and Windows cmd, leave `/bin/rm` and `/usr/bin/rm` untouched | Call `sudo` on those hosts to apply this table |

## 3. Design Principles (CIAO / CIAO-Lite)

- **Caution** (Principle 1): Look at both directories before deciding there is no `rm`.
- **Intentional** (Principle 2): Alpine keeps one command path, `/bin/rm`, and one remover script, `/bin/origin-rm`.
- **Anti-fragile** (Principle 3): A missing `/usr/bin/rm` is a normal Alpine fact.
- **Over-protect** (Principle 4 / CIAO-Lite O · Principle 20): The BusyBox file stays the BusyBox file. The remover is a new script.
- **10 Least privilege**: Root runs measure 2. This login does not.
- **21 Dual policies**: The table in the domain requirement and this file’s rules say the same layout. Ship unit `1.0.21` already follows it.

## 4. Protection Rule (Sacred)

**Future AI assistants or maintainers MUST NOT**:

- Stop setup because `/usr/bin` has no `rm` while `/bin/rm` exists.
- Create `/usr/bin/rm` when that path was absent.
- Rename a BusyBox symlink to `origin-rm`.
- Rename that symlink and wrap the new file in a script that uses the name `rm`. That wrapper is the same failure. `exec -a` does not repair it.
- Treat a host where `/bin` and `/usr/bin` are the same directory as this Alpine table.
- Move the before/after grid out of the domain requirement §2.0.2 into this file as a second grid.
- Paste the applet `exec` samples from the domain requirement §2.0.3 into this file.
- Pass `--coreutils-prog` to BusyBox, or read the version from `busybox rm --version`.
- Claim ship unit `1.0.21` reads or prints the BusyBox version.
- Exec a real `rm` that unlinks a directory to prove this law.
- Bump the ship-unit version because this requirement was added.
- Apply this table on Termux, Git Bash, or Windows cmd, or call `sudo` there to do it.

## 5. Design-time verification

| Case | Expect |
|------|--------|
| Empty first directory, regular `rm` in the second | Setup exits 0. The empty directory is not written. The regular file is moved to `origin-rm`. `restore` puts that file back. Nothing in the fixture is executed. `TP-SRM-29` |
| Empty first directory, BusyBox symlink in the second | Setup exits 0. The symlink is not renamed. `origin-rm` contains `safe-rm busybox-origin` and runs `busybox rm`. `rm` points at `safe-rm`. `restore` puts the symlink back and removes `origin-rm` and `safe-rm`. The BusyBox file’s inode stays. Nothing in the fixture is executed. `TP-SRM-29` |
| Neither path | Setup exits non-zero, names both paths, and writes no guard. `TP-SRM-29` |
| Same directory | Stays on domain §2.0.1. One `origin-rm` covers both names |

Runner: `tests/run_dry_run.sh`. This requirement adds no new runner. The fixture directories are under `/tmp/safe-rm-swap.*`.

## 6. Related artifacts

| Artifact | Role |
|----------|------|
| `docs/requirements/index.md` | Registry |
| `docs/requirements/requirement-domain-safe-rm.md` | Before/after table §2.0.2. Applet script §2.0.3 |
| `docs/requirements/requirement-shell-busybox-version.md` | BusyBox version line and standalone applet. Ship unit `1.0.21` does not read or print that version |
| `docs/requirements/requirement-actor-role-subject.md` | Measure 2 stays with root when `/usr/bin/rm` is absent |
| `src/safe-rm` | Ship unit `1.0.21`. Already follows this layout |
| `tests/run_dry_run.sh` | `TP-SRM-29` |

## Terminologies

Copied substance for the words this requirement uses. No harness paths.

### BusyBox coreutils

**Definition:** BusyBox coreutils is the set of BusyBox applets that stand in for coreutils tools. A multi-call binary is started as `busybox APPLET` (for remove, `busybox rm`) or by a symlink whose name is the applet. It does not accept `--coreutils-prog`. The version line is the first line of `busybox` with no arguments, of the shape `BusyBox vN.N.N (…) multi-call binary`. A standalone or individual build (`CONFIG_FEATURE_INDIVIDUAL`) makes each applet its own executable. That build has no multi-call `busybox` binary. A regular file that already is the applet is not wrapped as `busybox APPLET` and is not treated as Termux coreutils. On Alpine, and on an operating system whose userspace is BusyBox, `rm` is a symlink to that multi-call binary. That symlink is a filename-selected applet: changing the filename changes the command. Renaming the symlink cannot keep `rm`. Renaming it and wrapping the new file in a script that uses the name `rm` is the same situation. A script that runs `busybox rm` while `busybox` keeps its own filename is not that rename.

**Human daily-life explanation:** BusyBox coreutils is a pocket kit. You say the kit’s name and then the tool: `busybox rm`. On Alpine, and on a BusyBox operating system, the door marked `rm` is a filename-selected applet on that kit. Scratch the door’s name off and it is no longer the remover. A paper sign that keeps `rm` and opens the scratched door is the same scratch. Some kits are one tool with no family name on the box. You read the version by looking at the box with no tool named.

**Daily-life example:** Looking at the multi-call box with no arguments shows a first line `BusyBox vN.N.N (…) multi-call binary`. A standalone remover is the remover itself. Wrapping that file as `busybox rm` looks for a box that is not there. Renaming the `rm` door to `saved-rm`, then hanging a sign named `rm` that opens `saved-rm`, still shows the kit the name `saved-rm`.

### Filename-selected applet

**Definition:** A filename-selected applet is a coreutils-style command whose tool is chosen from the filename it was started as. Termux coreutils is one shared program of this kind. BusyBox coreutils on Alpine, or on an operating system whose userspace is BusyBox, is another. Toybox uses the same filename rule. The rule covers each tool that lives on that shared program, including `rm`, `cp`, `mv`, and `ls`. Changing the filename changes the command. Renaming the file to another name cannot keep the old command. Renaming the file and wrapping it in a script that uses the original name is the same situation: the program that runs still sees the new filename. A standalone executable that does not choose its tool from the filename is not a filename-selected applet. That file may be moved.

**Human daily-life explanation:** A filename-selected applet is a door label, not a separate machine. The label `rm` is the remover. Paint a different label on that door and the room is no longer the remover. A new door painted `rm` that only opens the renamed door still lands in the renamed room. That is the same situation.

**Daily-life example:** The remover door says `rm` and opens a shared kit (Termux coreutils, or BusyBox on Alpine or a BusyBox operating system). Scratch out `rm` and write `saved-rm`, and the kit no longer removes files as `rm`. Hang a paper sign that says `rm` and points at `saved-rm`, and the kit still reads `saved-rm`. The paper sign does not put the old room back. The same thing happens to `cp`, `mv`, and `ls` on that kit.

## 7. Status history

| Date | Status | Notes |
|------|--------|-------|
| 2026-10-07 | Active 1.0.0 | Names the Alpine different-path BusyBox layout. The before/after table stays in the domain requirement §2.0.2. Ship unit `1.0.21` already follows that table. |
| 2026-10-08 | Active 1.0.1 | `/bin/rm` on Alpine, and `rm` on a BusyBox operating system, is a filename-selected applet. Renaming the symlink, and renaming it then wrapping the new file in a script named `rm`, are the same failure. `/bin/origin-rm` runs `busybox rm` while `busybox` keeps its filename. Ship unit stays `1.0.21`. |

**Last Updated**: 2026-10-08
**Owner**: safe-rm project maintainers
**Alignment**: Registry `docs/requirements/index.md`; CIAO (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
