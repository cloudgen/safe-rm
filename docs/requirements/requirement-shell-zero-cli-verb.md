**file**: docs/requirements/requirement-shell-zero-cli-verb.md
**Status**: Active (Version 1.0.0)
**Philosophy**: CIAO **v2.10.2** / CIAO-Lite (Caution • Intentional • Anti-fragile • Over-engineered / Over-protect)

## 1. Purpose

This requirement names what safe-rm does when the line has no command after the program name. A switch such as `--debug` is still no command. This product is a well-known shell. When the start name contains `safe-rm` and a person is at a terminal, the numbered main menu opens. Ship unit `1.0.22` already does that, unless the start name is `rm`. A python, c, c++, rust, or nodejs program on that same line opens its text screen. Any other language opens help. This ship unit does not open a text screen. When nobody is there to answer, the place stays in `requirement-shell-cli-zero-arguments` and `requirement-shell-cli-self-install`.

### 1.1 Human-facing

**In one sentence:** When you name this program and name no job, `--debug` is still no job; at a terminal the numbered menu opens, and with nobody there to answer the program places itself.

| Box | Meaning | Example |
|-----|---------|---------|
| You / this login | You start the program and name no job | `safe-rm` |
| Still no job | Extra notes are not a job | `safe-rm --debug` |
| Not this door | A named job, or the command people type as `rm` | `safe-rm help`, `rm` |

| Includes | Excludes |
|----------|----------|
| No tokens, and a line that is only `--debug` | Counting `--debug` as a job |
| The numbered menu when a person is at a terminal and the start name contains `safe-rm` | A text screen from this shell program |
| Place when there is no terminal, or the line is quiet, or the line is json | Opening the menu for `safe-rm --json` with no job |

| Surface | What you open | What for |
|---------|---------------|----------|
| `src/safe-rm` | ship unit | the live route |
| `safe-rm` on a terminal | numbered menu | no job was named |
| `safe-rm --json` | place | no job, and nobody is answering |

| You do… | What it means | What you type |
|---------|---------------|---------------|
| Name no job at a terminal | The numbered menu opens. Debug notes may be on | `safe-rm` or `safe-rm --debug` |
| Name no job with nobody answering | The program places itself. The menu stays down | `safe-rm --json` |
| Type the remover name | That is the remove. This no-job route does not apply | `rm` |

## 2. Core Rules / Requirements (Mandatory)

1. **No command.** After global switches are consumed, no command token remains. `--debug` is not a command. One or more `--debug` tokens, and no other token, are still no command. `--quiet` and `--json` with no command are still no command, and they are not interactive.
2. **Interactive.** Interactive means a person at a terminal (`TTY=1`), not quiet, and not json. No terminal, or `--quiet`, or `--json`, is not interactive, even when a terminal is also open.
3. **This shell, start name contains `safe-rm`.** This product is a well-known shell. When the basename of `$0` contains `safe-rm` and the line is interactive, `app_main` opens the numbered main menu (`app_default`). It does not print help and it does not place.
4. **Other languages, same start-name test.** The language is the language the product is written in, not the characters inside `$0`. When that basename contains the program name and the line is interactive: python, c, c++, rust, and nodejs open the claimed text screen; any other unclassified language opens help. This ship unit is rule 3. It does not open a text screen.
5. **Start name does not contain `safe-rm`.** When the basename of `$0` is a shell interpreter (`curl | sh` and the same shape), an interactive line with no command still opens the numbered main menu. Bootstrap always calls `app_main "$@"`. There is no gate that skips `app_main` because `$0` is `sh`, `bash`, or another shell.
6. **Nobody answering.** A non-interactive line with no command follows `requirement-shell-cli-zero-arguments`: install-ensure (`inst_self_install`). It does not open the menu, a text screen, or help. Copy versus download stays in `requirement-shell-cli-self-install`. This file does not repeat that table.
7. **The command named `rm`.** When the basename of `$0` is `rm`, this no-command route does not apply. That command is the remove in `requirement-domain-safe-rm` §2.1.1, including no arguments and `--debug` alone. The script still calls `app_main`. This exception is not a gate that skips `app_main` for `curl | sh`.
8. **Named jobs.** `menu`, `main`, and `help` are commands. They are not this no-command route. Off a terminal, `menu` and `main` stay on `requirement-shell-cli-zero-arguments`.
9. **Ship unit.** Ship unit `1.0.22` already opens the numbered menu for an interactive line with no command, including `--debug` alone, unless the basename is `rm`. Adding this requirement does not change that route and does not change `VERSION`.

### Failed to comply

These lines fail this requirement:

- `safe-rm --debug` on a terminal prints help, or places, instead of the numbered menu.
- `safe-rm --json` with no command opens the numbered menu or a text screen.
- A pipe into `sh` never enters `app_main` because the start name is the shell.
- This shell program opens a text screen because a python program would.
- The command named `rm` with no path opens the numbered menu.

A complying interactive `safe-rm` and `safe-rm --debug` open the numbered menu. A complying `safe-rm --json` with no command places. Nothing in that check removes a directory.

### 2.1 Implementation Notes (this project)

| Fact | Value |
|------|--------|
| Product | `safe-rm` |
| Ship unit | `src/safe-rm` |
| Version of the ship unit | `1.0.22` |
| This product’s language | Well-known shell. Interactive no-command when `$0` contains `safe-rm` calls `app_default` |
| Text screen | Not this ship unit. Rule 4 is the contract for python, c, c++, rust, and nodejs |
| Non-interactive place | `requirement-shell-cli-zero-arguments` and `requirement-shell-cli-self-install`. This file does not repeat the copy-versus-download table |
| Basename `rm` | `requirement-domain-safe-rm` §2.1.1. The remove runs first |
| Bootstrap | Always `app_main "$@"`. No product-name gate |
| Proof | Existing empty-argv cases in `tests/`. This requirement adds no new runner |

### 2.2 Why This Requirement Exists (Direct CIAO Alignment)

- **CIAO Principle 2 – Intentional** (https://github.com/cloudgen/ciao): one no-command route, and `--debug` stays off the command count.
- **CIAO Principle 3 – Anti-fragile**: `curl | sh` still enters `app_main`. A working menu is not rewritten.
- **CIAO Principle 16 – Interactive**: a person at a terminal gets the numbered menu. Quiet, json, and no terminal do not wait on that menu.
- **CIAO Principle 21 – Dual policies**: the law is written, and ship unit `1.0.22` is described as already following the shell row.

## Under command line for normal user only

When the product runs on Termux, Git Bash, Windows cmd, or the same class, this login stays this login.

**This requirement:** the no-command route is the same on those hosts. An interactive line whose start name contains `safe-rm` opens the numbered menu. A non-interactive line places as this login. The place does not call `sudo` on Termux, Git Bash, Windows cmd, or macOS. That place rule stays in `requirement-shell-cli-zero-arguments`. This file does not add a privilege branch.

| MUST | MUST NOT |
|------|----------|
| On a terminal, open the numbered menu when no command was named and the start name contains `safe-rm` | Treat `--debug` as a command |
| When nobody is answering, place as this login | Open the menu for `--json` or `--quiet` with no command |
| Leave the command named `rm` on the remove | Call `sudo` from this no-command route on Termux, Git Bash, Windows cmd, or macOS |

## 3. Design Principles (CIAO / CIAO-Lite)

- **Caution** (Principle 1): Classify no-command, interactive, and the start name before choosing a door.
- **Intentional** (Principle 2): This shell opens the numbered menu. Other languages have their own door in rule 4.
- **Anti-fragile** (Principle 3): Bootstrap always calls `app_main`. The shell row already in `1.0.22` stays.
- **Over-protect** (Principle 4 / CIAO-Lite O · Principle 20): Non-interactive place is not replaced by the menu or by help.
- **16 Interactive**: Quiet and json do not draw the menu.
- **21 Dual policies**: This file and `requirement-shell-cli-zero-arguments` name the same shell row. Ship unit `1.0.22` already follows it.

## 4. Protection Rule (Sacred)

**Future AI assistants or maintainers MUST NOT**:

- Count `--debug` as a command.
- Open the numbered menu for `--json` or `--quiet` with no command.
- Open a text screen from this shell program.
- Skip `app_main` when `$0` is a shell interpreter.
- Treat the command named `rm` as this no-command route.
- Paste a second copy-versus-download table into this file.
- Rewrite `app_main` for style when the shell row already matches rules 3, 5, 6, and 7.
- Bump the ship-unit version because this requirement was added.
- Call `sudo` from this route on Termux, Git Bash, Windows cmd, or macOS.
- Exec a real `rm` that unlinks a directory to prove this route.

## 5. Design-time verification

| Case | Expect |
|------|--------|
| Interactive, no command, start name contains `safe-rm` | Numbered menu. `--debug` alone is the same menu. Not help. Not place |
| No terminal, or `--json`, or `--quiet`, no command | Install-ensure. Not the menu. Not a text screen |
| Basename `rm` | The remove. Not the menu. Not place |
| `curl \| sh` | `app_main` still runs |

Runner: the existing empty-argv cases. This requirement adds no new runner.

## 6. Related artifacts

| Artifact | Role |
|----------|------|
| `docs/requirements/index.md` | Registry |
| `docs/requirements/requirement-shell-cli-zero-arguments.md` | Empty-argv law. Non-interactive place. This file names the interactive shell row when `$0` contains `safe-rm` |
| `docs/requirements/requirement-shell-cli-self-install.md` | Copy versus download after that place. Not repeated here |
| `docs/requirements/requirement-shell-cli-default-interaction.md` | Numbered menu once the route is that menu |
| `docs/requirements/requirement-domain-safe-rm.md` | Basename `rm` is the remove (§2.1.1) |
| `src/safe-rm` | Ship unit `1.0.22`. Already follows the shell row |

## Terminologies

Copied substance for the words this requirement uses. No harness paths.

### Zero-cli-verb

**Definition:** A zero-cli-verb invocation is the shape in which, after global switches are parsed, no CLI routed-verb token remains. Overlay switches (`--debug`, `--quiet`, `--json`, `--force`, and the product’s other global flags) are allowed and do not count as a verb. A line with no tokens is a zero-cli-verb. A switch-only line is a zero-cli-verb. A line that still has a routed-verb token is not. A token that is neither a known switch nor a routed-verb is an unknown command, not a zero-cli-verb. This term is the shape, not the next action. Interactive zero-cli-verb (a person at a TTY, and not quiet, and not json) routes by the start name and the product’s implementation language. When the basename of `$0` contains the program name: a well-known shell product routes to the claimed main menu; python, c, c++, rust, and nodejs route to the claimed major TUI entry; any other unclassified language routes to help. When the basename of `$0` does not contain the program name (a shell interpreter, including curl | sh), the interactive line still opens the claimed main menu. Non-interactive zero-cli-verb (no TTY, or `--quiet`, or `--json`) does not open the menu, the text screen, or help as a substitute for the zero-argument law; it follows that law (Type O empty argv ensure, or Type N help). `--json` and `--quiet` make the line non-interactive even on a TTY.

**Human daily-life explanation:** A zero-cli-verb line is when you name the program and do not name a job. Switches such as “be quiet” or “show the extra notes” are still allowed — they are not the job. If a person is at the counter and the name you started already contains the program’s name, the counter follows the kind of program: a well-known shell opens the numbered board, a python, c, c++, rust, or nodejs program opens the text screen, and any other kind opens the help card. If you started it by reading the card into a shell (the start name is the shell, not the program), the person at the counter still gets the numbered board. If nobody is there to answer, the board, the text screen, and the help card stay down and the silent path runs.

**Daily-life example:** Saying only the restaurant’s name, or “the restaurant — and speak up,” still means you have not ordered a dish. When the sign you walked in under already says the restaurant’s name, a shell kitchen brings the numbered board, a python or rust kitchen brings the text screen, and an unclassified kitchen brings the help card. When you only spoke the order into an empty bowl (the start name is the shell), the host still brings the numbered board. Saying “the restaurant, no talking” is the same missing order, but nobody is there to read a board, a screen, or a help card.

### CLI default interaction

**Definition:** A CLI default interaction is an optional default function a software-development CLI runs when the product claims it: a TTY main menu whose choices are the human-readable column of the CLI routed-verb table (`short-descript: explain`). The front board must not list install / setup, self-managed routed-verbs, diagnostics (`version`, `about`), or any test-purpose verb as rows. Those verbs may appear only on a self-management submenu (parent 8, children 81…) when the hierarchy table claims that category. The menu path must not run off a TTY. The routed-verb `help` and gap names must not appear as numbered choices. `menu` / `main` must not list itself. Exit is the last extra row, numbered 9 / 99 / 999. The claimed TTY main menu must use invalid-choice retry at any menu layer: loud error, reprint, re-prompt, and must not terminate the process. When the menu is a nested tree, after a valid leaf finishes the CLI must redisplay the front board. Product law for the numbered tree lives in an independent requirement for that menu. This requirement only chooses when the no-command line opens that menu.

**Human daily-life explanation:** A CLI default interaction is an optional numbered front counter: when you walk up with no order (and the product claims this), you see live job names — not install, not self-update, not version, not test dishes. Off a real keyboard session it must not hang on that menu.

**Daily-life example:** A diner’s walk-up board lists today’s meals with numbers, plus a last-row Exit. You did not ask for a dish; the board is the CLI default interaction. If you say “3” and there is no dish 3, the host does not throw you out — they say that number is not on the board and let you pick again.

### Major TUI entry point

**Definition:** Major TUI entry point is the rule that the major entry of a claimed text screen is interactive mode with no positional command token. Flags that are not a command (`--debug`, `--quiet`, `--force` with no command, and peers of that kind) stay on that entry. `--json` with no command stays JSON help, not the text screen, unless a specialized zero-argument requirement overrides that line with install-ensure. Creating or keeping a text screen does not attach every CLI verb to that screen. A verb opens the screen only when a specialized requirement explicitly names that verb as using the text screen. This term does not choose the look of the board, the width of a glyph, or which tokens the dispatcher accepts.

**Human daily-life explanation:** A major TUI entry point is the walk-up board at a shop. You see that board when you name no dish. Naming a dish sends you to a different counter. A light switch that is not a dish (`--debug` and the same kind of flag) still leaves you at the walk-up board. Asking for the paper list with no dish (`--json` alone) is the paper list, not the board.

**Daily-life example:** You walk in and name no dish. The major TUI entry point is that board. You walk in and say only “more light.” You are still at that board. You name a dish. That order is not the board. It stays at the board only when the card already names that dish for the board.

### Interactive vs noninteractive

**Definition:** Interactive mode and non-interactive mode describe whether a CLI may assume a human operator at a terminal or must run under automation without prompts. Interactive mode: a human is driving the tool with a usable terminal. Non-interactive mode: no human is available to answer prompts (pipes, CI, curl | sh, or machine flags such as `--json` and often `--quiet`). The tool must never wait for user input and must apply safe automatic defaults.

**Human daily-life explanation:** Interactive mode and non-interactive mode say whether a person is at the counter to answer “salt?” or the tool must run like a silent dishwasher. In non-interactive mode the program people install must never hang waiting for a nod.

**Daily-life example:** Asking “more pepper?” while cooking is interactive mode; a written recipe a machine follows with no questions is non-interactive mode.

### Type O empty argv

**Definition:** Type O empty argv is the online-install ensure behavior of a zero-cli-verb line (no command token after flag parse; overlay switches such as `--debug` do not count as a verb): the dispatcher performs install-ensure — never default to full help — so classic curl | sh one-liners and re-runs stay coherent. The program with `--debug` and no command follows the same law as the program with no args when that line is non-interactive. An interactive zero-cli-verb is not this ensure path. That route is the zero-cli-verb route. `--json` with no command is still a zero-cli-verb and is non-interactive. The portable special case is JSON help on a TTY and off a TTY. A specialized zero-argument requirement may override that special case with install-ensure. This product does that override.

**Human daily-life explanation:** Type O empty argv means a non-interactive empty envelope is not “show the whole manual” — it means “place/ensure me.” Overlay switches such as `--debug` are still an empty envelope. If nobody is there to answer (a pipe, quiet, or json), no command still means install-ensure. If a person is at the counter and did not ask for quiet, the interactive route opens instead, and that is not Type O.

**Daily-life example:** Pouring a recipe card into the kitchen with no extra spoken words still means “put this tool in the drawer,” not “print the 40-page help.”

### CLI help

**Definition:** CLI help is the usage page of the verb `help`, and of `--help` / `-h` when the dispatcher treats those flags as the same page. It lists how to run the program. Help lists routed verbs. It does not route them. `help` stays off every numbered menu. Empty argv is this page only for a Type N product. Type O empty argv is install-ensure, not help. On this product, help is the no-command door only for an unclassified language when the start name contains the program name and the line is interactive. This ship unit is not that language.

**Human daily-life explanation:** CLI help is the card that says which words the tool accepts and what each word is for. It is the list, not the cook who makes the dish.

**Daily-life example:** You ask the kitchen timer “help.” It says “start, stop, about,” each in one line. It does not start the timer.

### Shell CLI self-install

**Definition:** Shell CLI self-install is the Type 0 shell-CLI place procedure for an online self-managed POSIX `/bin/sh` program. Non-interactive empty argv must route to CLI place/ensure only, not payload setup. The named verb `self-install` is that same ensure. When process `$0` is a readable script file (not a shell interpreter such as `/bin/sh`, `/bin/bash`, or `zsh`), place is a direct copy without download. The copy-versus-download table stays in `requirement-shell-cli-self-install`. This requirement does not repeat it.

**Human daily-life explanation:** Shell CLI self-install is the CLI putting itself in the utensil drawer. If you already hold the card, you photocopy it. If you only read the card aloud into an empty bowl, the bowl fetches a copy.

**Daily-life example:** You print a recipe card and run it. The card copies itself into the kitchen drawer. If you only read the card into an empty bowl, the bowl has to fetch a copy.

## 7. Status history

| Date | Status | Notes |
|------|--------|-------|
| 2026-10-07 | Active 1.0.0 | Names the no-command route. This well-known shell opens the numbered menu when `$0` contains `safe-rm` and the line is interactive. `--debug` is still no command. Ship unit `1.0.22` already follows that row. |

**Last Updated**: 2026-10-07
**Owner**: safe-rm project maintainers
**Alignment**: Registry `docs/requirements/index.md`; CIAO (https://github.com/cloudgen/ciao); CIAO-Lite (https://github.com/cloudgen/ciao-lite).
