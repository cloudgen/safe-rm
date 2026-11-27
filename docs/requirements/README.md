# Requirements

Authoritative product and engineering requirements for this project live here.

**Current state (2026-11-27 — ship unit `1.0.23` reads the host through `util_uname`; `--uname-s WORD` and `--uname-a WORD` overlay those lines and are not commands; `--rc-root DIR` is the shell startup folder and does not replace `HOME`; Darwin, `MINGW*`, `MSYS*`, and `CYGWIN*` skip measure 2; the domain suite is one subject per script; domain `1.2.30`; script-coding `1.0.2`; CLI interface `1.2.11`; zero-arguments `1.3.4`; storage `1.1.4`; 2026-10-08 — a filename-selected applet changes when its filename changes; Termux coreutils, BusyBox on Alpine or a BusyBox operating system, toybox, and coreutils commands such as `rm` are included; renaming the file, and renaming it then wrapping the new name in a script that uses the old name, are the same failure; domain `1.2.29`; shell law `requirement-shell-alpine-busybox` `1.0.1`; shell law `requirement-shell-busybox-version` `1.0.1`; the remover script calls `busybox rm`, `toybox rm`, or `coreutils --coreutils-prog=rm` while the shared program keeps its filename; a standalone regular file may be moved; ship unit stays `1.0.22`; 2026-10-07 — shell law `requirement-shell-multiple-appname` `1.0.1` names the two start names as a multiple-start-names application; the pair table is the start-name verb table; `safe-rm about` is `rm --about`; a bare word on `rm` is a path; CLI interface `1.2.10` points at that pair list and still lists each command; domain `1.2.28` points at it and §2.1.1 still owns forwarding; ship unit stays `1.0.22`; shell law `requirement-shell-zero-cli-verb` `1.0.0` names the no-command route; this well-known shell opens the numbered menu when the start name contains `safe-rm` and a person is at a terminal; `--debug` is still no command; domain `1.2.27` points at that requirement; ship unit stays `1.0.22`; `requirement-shell-cli-zero-arguments` is `1.3.3` and still owns non-interactive place; ship unit `1.0.22` names the invoker in the protection error, `Due to protection, <path> cannot be removed and requested by <invoker>`, and the invoker is `$0` (domain `1.2.26`); shell law `requirement-shell-alpine-busybox` `1.0.0` names the Alpine different-path BusyBox layout; `/bin/rm` is a BusyBox symlink and `/usr/bin/rm` is often absent; domain `1.2.25` points at that requirement and §2.0.2 still owns the before/after table; ship unit `1.0.21` already follows it; shell law `requirement-shell-busybox-version` `1.0.0` names the BusyBox version line and the standalone applet; ship unit `1.0.21` does not read or print that version; domain `1.2.24` points at that requirement and still owns the applet script; domain `1.2.23` writes the Termux coreutils call as sample code, `coreutils --coreutils-prog=rm`, and the failed-to-comply sample error `invalid option -- 'f'` (ship unit stays `1.0.21`); safe-rm 1.0.21 prints one error when the remover exits non-zero, `Due to protection, <path> cannot be removed`, and hides the remover's own text (domain `1.2.22`); safe-rm 1.0.20 adds front row **5** language, thirteen codes, leaf `${HOME}/.local/${APP_NAME}/language` (domain `1.2.21` only points at that requirement); safe-rm 1.0.19 does not read `/etc/passwd` or `getent passwd` onto the refusal list; the login home, `/home`, and a folder under `/home` outside this login stay refused (domain `1.2.20`); safe-rm 1.0.18 leaves a remove on `INT`, `HUP`, or `TERM`, refuses a missing scratch directory instead of calling it an empty path, and removes this process's cache leaf on exit (domain `1.2.19`, storage `1.1.2`); safe-rm 1.0.17 hides the finished-remove success line unless `--verbal` (domain `1.2.18`); safe-rm 1.0.16 implements domain law through 1.2.11, the 1.2.13 scratch-directory mode `0700`, the 1.2.14 refusal of a final `.` or `..`, the 1.2.15 `reset` that points the system `rm` at an existing `origin-rm`, the 1.2.16 success line that names the caller and each path, and the 1.2.17 fallback that uses a mode-`0700` subdirectory of the cache folder when `mktemp` is absent or cannot create a directory; storage law is `1.1.2`; domain law 1.2.12 and self-install 1.2.1 add the PATH block that puts `/usr/local/bin` next when `/bin` is ahead of it, and that block is not in the ship unit yet):** **One** Active class requirement (`requirement-class-software-dev`), **eighteen** Active shell requirements (actor-role-subject, **alpine-busybox**, automatic-checksum, **busybox-version**, CLI default-interaction, CLI interface, **cli-language**, **cli-self-install**, **cli-storage**, CLI zero-arguments, idempotency, interactive vs noninteractive, modular design, **multiple-appname**, output, **script-coding**, self-management, **zero-cli-verb**), and **one** Active domain SSOT (`requirement-domain-safe-rm`). Registry: `index.md` (must stay in sync). Ship unit `src/safe-rm`. Product version SSOT: `VERSION="1.0.23"` in that file. Do **not** invent additional requirement paths without a real ownership gap — verify on disk and register new files in `index.md` in the same change.

## Purpose

- **Plan mode** designs work by reading and **updating** these docs — not only the session `plan.md`.
- **Implement** delivers code and docs that **trace** to requirement IDs.
- **Review** verifies delivery against requirements **and** defensive (CIAO) checklists.

## Layout

| Path | Role |
|------|------|
| `docs/requirements/index.md` | Registry of all requirements (IDs, status, owners) — keep in sync with files |
| `docs/requirements/requirement-*.md` | CIAO-style project requirements (flat; primary live convention) |
| `docs/requirements/<area>/<REQ-ID>.md` | Optional council-style `REQ-<AREA>-<NNN>` files |

Suggested areas (if using subdirs): `product/`, `platform/`, `security/`, `ops/` — create as needed.

## ID scheme

- **Primary live convention:** `requirement-<topic>.md` or `requirement-<language>-<topic>.md` (e.g. `requirement-shell-cli-interface.md`, `requirement-class-software-dev.md`).
- Optional council-style: `REQ-<AREA>-<NNN>` (example: `REQ-PLAT-001`) if using area subdirs.
- IDs/keys are stable. Prefer status/`supersedes` over renumbering.
- Record every key in `index.md` when created or status changes.

## Status values

Live product law on this project uses the **file header Status** (and matching registry **Status** column):

| Status | Meaning |
|--------|---------|
| `Active` | Normative product law — implement and review against it |
| `Draft` | Proposed; not yet approved as binding law |
| `Deprecated` | No longer active; keep file for history |
| `Superseded` | Replaced by another requirement key (link it) |

Legacy/council synonyms sometimes seen in older docs (`approved`, `in-progress`, `done`) map to **Active** when the file is registered and binding. Prefer **Active** for this registry.

## Plan-mode rules (mandatory)

When planning non-trivial work:

1. Search `docs/requirements/` (and `index.md`) for related requirements.
2. Decide: **new requirement**, **update existing**, or **no requirements impact** (state why).
3. Apply requirement file changes **before** or as part of finishing the plan.
4. Session plan (`plan.md`) must list affected REQ-IDs and whether each is create / update / no-change.
5. Do not implement against unstated intent — if behavior is required, it belongs in a requirement file.

## Implementation rules

- Every non-trivial PR/change set cites one or more REQ-IDs in commit/PR/summary when requirements exist.
- Do not invent requirements only in code comments; promote durable intent here.
- **No placeholders** in requirement files: no `TBD`/`TODO` acceptance criteria, hollow sections, or stub “later” text. See `AGENTS.md` → **No-placeholder policy**.
- Product source comments cite only **live** `requirement-*.md` files (never invent basenames).

## Review rules

- Requirements changes and code/docs delivery use the project’s plan/implement/code-review/security checklist process.
- Empty registry is valid for genesis; do not invent requirements to “fill” the index.
- Software-development class requires Active `requirement-class-software-dev.md` in the registry.
