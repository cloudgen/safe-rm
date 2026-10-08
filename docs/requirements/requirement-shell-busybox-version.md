**file**: docs/requirements/requirement-shell-busybox-version.md
**Status**: Active (Version 1.0.0)
**Philosophy**: CIAO **v2.10.2** / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered / Over-protect)

## 1. Purpose

This requirement names how safe-rm tells a BusyBox multi-call binary from a standalone applet, and which line is the BusyBox version. The applet script itself (`busybox rm`, toybox `toybox rm`, and the Termux coreutils samples) stays in `requirement-domain-safe-rm` §2.0.3. Ship unit `1.0.21` does not read or print the BusyBox version.

### 1.1 Human-facing

**In one sentence:** You look at the BusyBox box with no tool named, and you leave a single-tool build as that tool.

| Box | Meaning | Example |
|-----|---------|---------|
| You / this login | You ask which BusyBox is installed | The first line of `busybox` with no arguments |
| The kit | A pocket of tools, or one tool with no family name | `busybox rm`, or a remover that is already the remover |
| Not this file | How the guard starts `rm` | The applet script stays in the domain requirement |

| Includes | Excludes |
|----------|----------|
| The version line and the standalone-versus-multi-call split | The `exec` line that starts `rm` |
| Honesty that ship unit `1.0.21` does not print the version | A test that expects version text the program does not print |

| Surface | What you open | What for |
|---------|---------------|----------|
| `src/safe-rm` | ship unit | live behavior |
| `safe-rm help` | command | the menu, not this version line |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| Read the multi-call version | The first line of the box, with no tool named | `busybox` |
| Meet a standalone remover | That file is the remover. There is no box to wrap | leave the regular file |

## 2. Core Rules / Requirements (Mandatory)

1. **Version line.** Run `busybox` with no arguments. The first line is the version. Shape: `BusyBox vN.N.N (…) multi-call binary`.
2. **Not the applet text.** `busybox rm --version` and `busybox APPLET --version` are the applet’s own text. They are not the version line.
3. **Not the Termux switch.** Do not pass `--coreutils-prog` to BusyBox. Do not read a version from `busybox rm --version` in place of the no-argument line.
4. **Multi-call.** A symlink whose target is `busybox` is the multi-call binary. The applet is chosen from the start name. The script that starts `rm` stays in the domain requirement.
5. **Standalone.** `CONFIG_FEATURE_INDIVIDUAL` makes each applet its own executable. That build has no multi-call `busybox` binary. A regular file that already is the applet is not wrapped as `busybox rm` and is not treated as Termux coreutils.
6. **Toybox.** Toybox stays `toybox rm`. It is not this version line.
7. **Ship unit honesty.** Ship unit `1.0.21` does not read or print the BusyBox version. This requirement is the law for that read. It is not a claim that the read is in the program.

### 2.1 Implementation Notes (this project)

| Fact | Value |
|------|--------|
| Product | `safe-rm` |
| Ship unit | `src/safe-rm` |
| Version of the ship unit | `1.0.21` |
| Version read | Not in the ship unit. The program does not parse `BusyBox vN.N.N` |
| Applet script | Domain requirement §2.0.3. BusyBox sample is `busybox rm`. Toybox sample is `toybox rm` |
| Termux coreutils | Domain requirement §2.0.3. Complying call is `coreutils --coreutils-prog=rm`. Failed sample error is `invalid option -- 'f'` |
| Proof of the version line | Not in the product suite until the ship unit prints the line |

### 2.2 Why This Requirement Exists (Direct CIAO Alignment)

- **CIAO Principle 2 – Intentional** (https://github.com/cloudgen/ciao): the version has one command, `busybox` with no arguments.
- **CIAO Principle 3 – Anti-fragile**: a standalone applet stays usable when the multi-call binary is absent.
- **CIAO Principle 21 – Dual policies**: the law is written, and the ship unit is described as it is.

## Under command line for normal user only

When the product runs on Termux, Git Bash, Windows cmd, or the same class, this login stays this login.

**This requirement:** Reading `busybox` with no arguments does not call `sudo`, does not wrap `apt`, and does not create an account. On Termux the same login may have BusyBox, toybox, or Termux coreutils. Git Bash and Windows cmd do not gain a BusyBox version read by being detected. The applet script on Termux stays the domain requirement.

| MUST | MUST NOT |
|------|----------|
| Read a later BusyBox version from `busybox` with no arguments | Read it from `busybox rm --version` |
| Leave a standalone regular file as that file | Pass `--coreutils-prog` to BusyBox, or wrap that file as `busybox rm` |
| Keep this login on Termux, Git Bash, and Windows cmd | Call `sudo` to learn the version |

## 3. Design Principles (CIAO / CIAO-Lite)

- **Caution** (Principle 1): Do not wrap a file until you know a multi-call binary exists.
- **Intentional** (Principle 2): One version command, no applet name.
- **Anti-fragile** (Principle 3): Standalone builds stay unwrapped.
- **Over-protect** (Principle 4 / CIAO-Lite O · Principle 20): Do not mark the version proved while the program does not print it.
- **21 Dual policies**: The law and the ship-unit gap are both written.

## 4. Protection Rule (Sacred)

**Future AI assistants or maintainers MUST NOT**:

- Claim ship unit `1.0.21` reads or prints the BusyBox version.
- Read that version from `busybox rm --version`.
- Pass `--coreutils-prog` to BusyBox or toybox.
- Wrap a standalone applet as `busybox rm`.
- Treat a standalone regular file as Termux coreutils.
- Add a product test that expects the version line while the ship unit does not print it.
- Move the applet `exec` samples out of the domain requirement into this file.
- Exec a real `rm` that unlinks a directory to prove this law.
- Bump the ship-unit version because this requirement was added.

## 5. Design-time verification

| Case | Expect |
|------|--------|
| Version line | Not in the product suite. Ship unit `1.0.21` does not print `BusyBox vN.N.N`. When a later ship unit prints the first line of `busybox` with no arguments, the suite records that line. The fixture does not unlink. |
| Applet script | Stays on the domain requirement. `TP-SRM-30` covers the Termux layout, including BusyBox `busybox rm` and toybox `toybox rm`, and executes nothing in the fixture. |

Runner for the existing layout proof: `tests/run_dry_run.sh`. This requirement adds no new runner.

## 6. Related artifacts

| Artifact | Role |
|----------|------|
| `docs/requirements/index.md` | Registry |
| `docs/requirements/requirement-domain-safe-rm.md` | Applet script (`busybox rm`, toybox, Termux coreutils samples) |
| `docs/requirements/requirement-shell-script-coding.md` | POSIX coding-style home |
| `src/safe-rm` | Ship unit `1.0.21`. Does not read or print the BusyBox version |

## Terminologies

Copied substance for the words this requirement uses. No harness paths.

### BusyBox coreutils

**Definition:** BusyBox coreutils is the set of BusyBox applets that stand in for coreutils tools. A multi-call binary is started as `busybox APPLET` (for remove, `busybox rm`) or by a symlink whose name is the applet. It does not accept `--coreutils-prog`. The version line is the first line of `busybox` with no arguments, of the shape `BusyBox vN.N.N (…) multi-call binary`. A standalone or individual build (`CONFIG_FEATURE_INDIVIDUAL`) makes each applet its own executable. That build has no multi-call `busybox` binary. A regular file that already is the applet is not wrapped as `busybox APPLET` and is not treated as Termux coreutils.

**Human daily-life explanation:** BusyBox coreutils is a pocket kit. You say the kit’s name and then the tool: `busybox rm`. Some kits are one tool with no family name on the box. You read the version by looking at the box with no tool named.

**Daily-life example:** Looking at the multi-call box with no arguments shows a first line `BusyBox vN.N.N (…) multi-call binary`. A standalone remover is the remover itself. Wrapping that file as `busybox rm` looks for a box that is not there.

### Termux coreutils

**Definition:** Termux coreutils is the GNU coreutils multi-call binary as Termux ships it, typically `$PREFIX/bin/coreutils`. The binary chooses the applet from the name it was started as. A name it does not know, including `origin-rm` and `coreutils`, does not launch `rm`. The complying call names the applet before option parsing: `coreutils --coreutils-prog=rm`. A call of the form `coreutils rm` leaves a later switch such as `-f` as an option of the `coreutils` binary. That binary then prints `invalid option -- 'f'` and a try-help line. `$TERMUX_VERSION` is the Termux app and environment version. An empty value means this process was not started as that Termux environment. It is not the GNU coreutils package version. The package version is a separate read, after `coreutils --coreutils-prog=rm --version` or the package manager.

**Human daily-life explanation:** Termux coreutils is one handle with many tools inside it. You name the tool before you give it an order, or the handle treats the order as its own and says the option is invalid.

**Daily-life example:** `coreutils --coreutils-prog=rm -f` names the remover first, so `-f` belongs to the remover. `coreutils rm -f` makes the handle answer `invalid option -- 'f'` and a line that says to try `--help`.

## 7. Status history

| Date | Status | Notes |
|------|--------|-------|
| 2026-10-07 | Active 1.0.0 | Names the BusyBox version line and the standalone applet. Ship unit `1.0.21` does not read or print that version. The applet script stays in the domain requirement. |

**Last Updated**: 2026-10-07
**Owner**: safe-rm project maintainers
**Alignment**: Registry `docs/requirements/index.md`; CIAO (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
