**file**: docs/requirements/requirement-shell-multiple-appname.md
**Status**: Active (Version 1.0.1)
**Philosophy**: CIAO **v2.10.2** / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered / Over-protect)

## 1. Purpose

This requirement names the two start names of one program. That pattern is a multiple-start-names application: one file answers to more than one start name. The product name is `safe-rm`. The remover name is `rm`. They are not two products. A job you type as a word on `safe-rm` is the same job as a switch on `rm`. `safe-rm about` is `rm --about`. The same pair holds for every other command word. A bare word on `rm` is a path. The pair table below is the start-name verb table for this program. BusyBox is another multiple-start-names application, and its applet is chosen from the start name. This program does not exec BusyBox, so this table lists only `safe-rm` and `rm`. Ship unit `1.0.22` already does this. Adding this file does not change `VERSION`.

The README display name stays one name, `safe-rm`. The remover name is how the same file is started after setup. It is not a second display name and not a second `APP_NAME`.

### 1.1 Human-facing

**In one sentence:** One program answers to `safe-rm` and to `rm`; a job word on `safe-rm` is the dashed form of that word on `rm`, and a plain word after `rm` is a file name.

| Box | Meaning | Example |
|-----|---------|---------|
| You / this login | You start the same file under one of the two names | `safe-rm about` · `rm --about` |
| The product name | The start name is not exactly `rm` | `safe-rm version` and `safe-rm --version` are the version |
| The remover name | The start name is exactly `rm` | `rm --version` is the version. `rm version` is a path |

| Includes | Excludes |
|----------|----------|
| The pair for every command word, including `about` | A second product named `rm` |
| A bare word on `rm` as a path | Treating `rm about` as the diagnostics page |
| `-restore` on both names | A second `rm` verb when the start name is already `rm` |

| Surface | What you open | What for |
|---------|---------------|----------|
| `safe-rm about` | diagnostics | the product name accepts the word |
| `rm --about` | the same diagnostics | the remover name accepts the switch |
| `rm about` | a path named `about` | the word is not the diagnostics page |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| Ask for diagnostics under the product name | The word and the switch are the same job | `safe-rm about` or `safe-rm --about` |
| Ask for that same page under the remover name | Only the switch is the job | `rm --about` |
| Name a file `about` under the remover name | That word is a path | `rm about` |

## 2. Core Rules / Requirements (Mandatory)

1. **One program, two start names.** The file is `src/safe-rm`. `APP_NAME` stays `safe-rm`. The product name is any start whose basename is not exactly `rm`, including `safe-rm`, a path whose basename is `safe-rm`, and a shell interpreter (`curl | sh`). The remover name is a start whose basename is exactly `rm`. One leading dash does not make `-rm` the remover name. The script still enters `app_main`. This is not a gate that skips `app_main` when `$0` is a shell.
2. **Product name accepts the word and the switch.** On the product name, each command word and its `--` switch are the same command. `safe-rm about` and `safe-rm --about` are `about`. The same pair holds for every row in the table below.
3. **Remover name accepts the switch.** On the remover name, only the `--` form is that command. The bare word is a path, including a link. `rm --about` is `about`. `rm about` is a path named `about`. The same split holds for every row except the remove row.
4. **The pair table.** This table is the start-name verb table. Each row is one start name against one command: the accepted form on that name, and the route.

| On the product name | On the remover name | Command |
|---------------------|---------------------|---------|
| `safe-rm help`, `safe-rm --help` | `rm --help` | `help` |
| `safe-rm version`, `safe-rm --version` | `rm --version` | `version` |
| `safe-rm about`, `safe-rm --about` | `rm --about` | `about` |
| `safe-rm version-check`, `safe-rm --version-check` | `rm --version-check` | `version-check` |
| `safe-rm self-update`, `safe-rm --self-update` | `rm --self-update` | `self-update` |
| `safe-rm self-uninstall`, `safe-rm --self-uninstall` | `rm --self-uninstall` | `self-uninstall` |
| `safe-rm self-install`, `safe-rm --self-install` | `rm --self-install` | `self-install` |
| `safe-rm install`, `safe-rm --install` | `rm --install` | `install` |
| `safe-rm menu`, `safe-rm --menu` | `rm --menu` | `menu` |
| `safe-rm main`, `safe-rm --main` | `rm --main` | `main` |
| `safe-rm setup`, `safe-rm --setup` | `rm --setup` | `setup` |
| `safe-rm restore`, `safe-rm --restore`, `safe-rm -restore` | `rm --restore`, `rm -restore` | `restore` |
| `safe-rm reset`, `safe-rm --reset` | `rm --reset` | `reset` |
| `safe-rm rm`, `safe-rm --rm` | the start name is already the remove | the remove |

5. **`-restore`.** `-restore` is the 2023 token for `restore` on both start names. Its switch is `--restore`.
6. **No second remove verb.** On the remover name there is no second `rm` verb. `rm -rf test` is the remove. `safe-rm rm -rf test` is the same remove. `rm --rm` is not that command. Forwarding of remover switches, including `-rf`, stays in `requirement-domain-safe-rm` §2.1.1. This file does not repeat that table.
7. **A switch stands alone on the remover name.** A lifecycle `--` switch mixed with a path or a remover switch removes nothing and exits `1`. A bare lifecycle word on the remover name is one path. Nothing is removed for that path check until the remove law allows it. `--dry-run` still does not exec the remover.
8. **Other doors stay put.** No command on the product name stays `requirement-shell-zero-cli-verb` and `requirement-shell-cli-zero-arguments`. No command on the remover name, including `rm --debug` alone, is the remove with no path. `menu` and `main` stay commands. Off a terminal they stay on the zero-arguments requirement.
9. **Help says the split.** Help lists each command word and each `--` switch. It says that on the remover name `rm --version` is this version and `rm version` removes a link named `version`, and that the same split applies to every other command word. `origin-rm --version` stays the remover's own text.
10. **Ship unit.** Ship unit `1.0.22` already follows this table. `app_token_command` accepts each word and its switch. `srm_invoked_as_rm` is basename `$0` equal to `rm`, and that path runs before the menu. Adding this requirement does not change that code and does not change `VERSION`.

### Failed to comply

These lines fail this requirement:

- `rm about` opens diagnostics, or `rm --about` is forwarded to the remover as an unknown remover switch.
- `safe-rm about` is treated as a path named `about`.
- `rm version` prints this program's version, or `safe-rm version` removes a link named `version`.
- `rm --help` prints the remover's help. That text is `origin-rm --help`.
- The remover name opens the numbered menu because no path was given.
- A second display name `rm` is written beside `safe-rm` as if they were two products.

A complying `safe-rm about` and `rm --about` open the same diagnostics. A complying `rm version` is a path. Nothing in that check removes a directory. Proof is `TP-SRM-27`.

### 2.1 Implementation Notes (this project)

| Fact | Value |
|------|--------|
| Product | `safe-rm` |
| `APP_NAME` | `safe-rm` |
| Second start name | basename of `$0` equals `rm` |
| Ship unit | `src/safe-rm` |
| Version of the ship unit | `1.0.22` |
| Word and switch | `app_token_command` |
| Remover-name gate | `srm_invoked_as_rm`, then `srm_cmd_rm` |
| Remove forwarding | `requirement-domain-safe-rm` §2.1.1 |
| No-command product name | `requirement-shell-zero-cli-verb` |
| Proof | `TP-SRM-27` in `tests/run_dry_run.sh`. This requirement adds no new runner |

### 2.2 Why This Requirement Exists (Direct CIAO Alignment)

- **CIAO Principle 2 – Intentional** (https://github.com/cloudgen/ciao): two start names, one pair table, one handler per command.
- **CIAO Principle 3 – Anti-fragile**: the 2023 remover command line stays. `rm version` stays a path. `rm --version` stays this program.
- **CIAO Principle 6 – Single Point of Entry**: both names still enter `app_main`.
- **CIAO Principle 21 – Dual policies**: this file names the pairs. The interface still lists each command. The domain file still owns forwarding.

## Under command line for normal user only

When the product runs on Termux, Git Bash, Windows cmd, or the same class, this login stays this login.

**This requirement:** the two start names use the same pair table on those hosts. `safe-rm about` is still `rm --about`. A bare word on `rm` is still a path. This split does not call `sudo`. It does not add an admin-privilege verb or a dedicated account.

| MUST | MUST NOT |
|------|----------|
| Keep `safe-rm about` and `rm --about` as the same diagnostics page | Treat `rm about` as that page |
| Leave a bare word on `rm` as a path | Invent a second `APP_NAME` named `rm` |
| Leave forwarding and `sudo` on the domain requirement | Call `sudo` from this name split on Termux, Git Bash, Windows cmd, or macOS |

## 3. Design Principles (CIAO / CIAO-Lite)

- **Caution** (Principle 1): Read the start name before treating a word as a command.
- **Intentional** (Principle 2): Each row has one command. The product name has two spellings of it. The remover name has the switch.
- **Anti-fragile** (Principle 3): `rm -rf` of a folder stays the remover's command line. The lifecycle switch is not that line.
- **Over-protect** (Principle 4 / CIAO-Lite O · Principle 20): Do not collapse the two names into one spelling, and do not make `rm version` this program's version again.
- **6 Single entry**: Both names enter `app_main`.
- **21 Dual policies**: Interface and domain point here. They keep their own tables.

## 4. Protection Rule (Sacred)

**Future AI assistants or maintainers MUST NOT**:

- Treat the basename `rm` as a second product or a second `APP_NAME`.
- Accept a bare command word on the remover name (`rm about`, `rm version`, `rm help`, and the other words with no dashes).
- Reject the `--` form of that word on the remover name, or forward `rm --about` and `rm --version` to the remover.
- Reject the bare word on the product name (`safe-rm about` stays `about`).
- Require a second `rm` verb when the start name is already `rm`.
- Skip `app_main` because `$0` is a shell.
- Open the numbered menu for the remover name with no path.
- Move the remover-switch forwarding table into this file.
- Bump the ship-unit version because this requirement was added.
- Call `sudo` from this name split on Termux, Git Bash, Windows cmd, or macOS.
- Exec a real `rm` that unlinks a directory to prove a pair.

## 5. Design-time verification

| Case | Expect |
|------|--------|
| `safe-rm about` and `safe-rm --about` | Diagnostics. Not a path |
| `rm --about` | The same diagnostics. Not the remover's text |
| `rm about` and `rm version` | A path. Not this program's page |
| `rm --version` | This program's version. `origin-rm --version` stays the remover's text |
| `safe-rm rm -rf <path>` and `rm -rf <path>` | The same remove. No second `rm` verb on the remover name |
| Basename `rm`, no path | The remove with no path. Not the menu |

Runner: `TP-SRM-27` in `tests/run_dry_run.sh`. This requirement adds no new runner.

**Map:** `reviews/test-plan.md`

## 6. Related artifacts

| Artifact | Role |
|----------|------|
| `docs/requirements/index.md` | Registry |
| `docs/requirements/requirement-shell-cli-interface.md` | Command table. Each command is also its switch. The pair list for the two start names is this file |
| `docs/requirements/requirement-domain-safe-rm.md` | Remover switches, forwarding, and the bare-word path on the remover name (§2.1.1) |
| `docs/requirements/requirement-shell-zero-cli-verb.md` | No command on the product name |
| `docs/requirements/requirement-shell-cli-zero-arguments.md` | No command on the product name when nobody is answering |
| `src/safe-rm` | Ship unit `1.0.22`. Already follows the pair table |

## Terminologies

Copied substance for the words this requirement uses. No harness paths.

### App name

**Definition:** App name is the user-facing product / application name shown in the product root README header as the first half of the H1 (`# {{app_name}} - {{short_description}}`). Agents must collect it from the user (or confirm an existing README parse). After it is written into README.md, that file is the single source of truth for this display identity field for docs and agent reads.

**Human daily-life explanation:** App name is the short name painted on the product’s front sign (the left half of the README title). After it is written there, that sign is the one place agents trust for the display name.

**Daily-life example:** The café’s window says “Harbor Kettle.” That painted name is the App name. The back-room machine id may match it, but guests read the window.

### CLI routed-verb

**Definition:** A CLI routed-verb is a product command token (top-level subcommand, or a documented store/nested dest such as `vault account add`) that the product’s single dispatcher actually accepts and hands to a handler. Inventory is the dispatcher case/switch, not help text. Tokens that only appear in help, and tokens the dispatcher rejects as unknown, are not routed-verbs.

**Human daily-life explanation:** A CLI routed-verb is a command word the dispatcher actually accepts and hands to a handler. Words that only appear in help, or that the waiter rejects, are not routed-verbs.

**Daily-life example:** If saying “toast” at the counter really gets you toast, toast is a CLI routed-verb. A word only printed on a faded poster is not.

### Well-known CLI verb

**Definition:** A well-known CLI verb is a portable CLI routed-verb whose token and purpose class are shared across Type 0 self-managed products (and dest/LPU products when that domain is claimed). Every well-known CLI verb is exactly one of operational verb or test-purpose verb. Domain tokens (`start`, `backup`, `sync`, `run`, and the same kind) are routed-verbs when dispatched but are not this catalog.

**Human daily-life explanation:** A well-known CLI verb is a shared short word every similar tool is supposed to understand the same way—help, version, and the portable self-care words. Each is either a real errand or a practice drill, never both. Product-specific words like “start the oven” are different; they are not this shared catalog.

**Daily-life example:** Every kitchen gadget in the family agrees that “help” and “where-is-me” mean the same thing. “Simmer soup” is a local recipe word, not in that shared list.

### Start name

**Definition:** A start name is the basename of `$0`: the name this process was started as. A path whose last component is `safe-rm` has that start name. A symlink whose last component is another word has that other start name. `curl | sh` has the shell’s start name, because `$0` is the shell. One leading dash stays in the basename until a later route strips it. Exact equality to a word such as `rm` does not treat `-rm` as that word.

**Human daily-life explanation:** A start name is the name on the door you walked through. It is the name you said when you started the program, not the name painted on the front window.

**Daily-life example:** The window says “Harbor Kettle.” You came in through the door marked “kettle.” Kettle is the start name for that visit. The window name stays Harbor Kettle.

### Multiple start names

**Definition:** A multiple-start-names application is one program file that answers to more than one start name. The same command word or feature may take a different route under each start name. The kept list is the start-name verb table. BusyBox is one example: the start name `busybox` reads the next word as the applet, and a symlink whose name is `rm` selects the `rm` applet. Termux coreutils is another example: the applet is chosen from the start name, or named with `--coreutils-prog` when the start name is `coreutils`. Another shape keeps one dispatcher: the product start name accepts the verb word and its `--` switch; the applet start name accepts only the switch, because a bare word is an operand (`safe-rm about` is `rm --about`). The README app name stays one name. `APP_NAME` stays that one name.

**Human daily-life explanation:** A multiple-start-names application is one machine with more than one door. Each door can send the same request to a different counter. The painted name on the building stays one name.

**Daily-life example:** BusyBox is one building. The door marked `busybox` asks which tool you want next. The door marked `rm` is already the remover. Another building keeps one counter: the front door accepts “about” as a word, and the side door accepts only “--about,” because a plain word at the side door is a parcel name.

### Start-name verb table

**Definition:** A start-name verb table is the kept list for a multiple-start-names application. Each row is one start name against one command word or one feature that routes differently. The columns are start name, kind, verb or feature, accepted form, and route. Every start name has a row for every routed verb and for every feature the dispatcher treats differently, including no command. A missing cell is a gap. Help text is not this table. The command list that names each verb once is a different list. This table lists how each start name spells and routes that verb.

**Human daily-life explanation:** A start-name verb table is the card that says, for each door, what each request does. One row is one door and one request. If a door is missing a request, the card is unfinished.

**Daily-life example:** The front door’s row for “about” says the word and the dashed form both open the diagnostics page. The side door’s row says only the dashed form opens that page, and the plain word is a parcel. BusyBox’s row for the `rm` door says that door is already the remover.

## 7. Status history

| Date | Status | Notes |
|------|--------|-------|
| 2026-10-07 | Active 1.0.0 | Two start names. `safe-rm about` is `rm --about`. The same pair for every command word. A bare word on `rm` is a path. Ship unit `1.0.22` already follows the table. |
| 2026-10-07 | Active 1.0.1 | The pattern name is multiple start names. The pair table is the start-name verb table. The copied words for start name, multiple start names, and that table are in Terminologies. Ship unit `1.0.22` is unchanged. |

**Last Updated**: 2026-10-07
**Owner**: safe-rm project maintainers
**Alignment**: Registry `docs/requirements/index.md`; CIAO (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
