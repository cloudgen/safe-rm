# tests/test_srm_switches.sh — JSON, unknown command, origin-rm switches, lifecycle verbs
# Sourced by tests/run_dry_run.sh. One subject: run_test_srm_switches.
# shellcheck shell=sh

run_test_srm_switches() {
srm_need_leaf
# TP-SRM-14 JSON allow
out=$(srm_json "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-14 json exit" 0 "$ec"
assert_contains "TP-SRM-14 dry_run true" "$out" '"dry_run":"true"'
assert_contains "TP-SRM-14 removed false" "$out" '"removed":"false"'
assert_contains "TP-SRM-14 verdict allow" "$out" '"verdict":"allow"'
assert_contains "TP-SRM-14 exists true" "$out" '"exists":"true"'

# TP-SRM-15 JSON refuse
out=$(srm_json /usr/bin 2>"$err")
ec=$?
assert_eq "TP-SRM-15 json refuse exit" 1 "$ec"
assert_contains "TP-SRM-15 json verdict refuse" "$out" '"verdict":"refuse"'
assert_contains "TP-SRM-15 json removed false" "$out" '"removed":"false"'
assert_contains "TP-SRM-15 stderr STOP" "$(cat "$err")" "STOP"

# TP-SRM-16 no path
out=$(srm 2>"$err")
ec=$?
assert_eq "TP-SRM-16 no path exit" 1 "$ec"
assert_contains "TP-SRM-16 no path message" "$(cat "$err")" "No path was given"

# TP-SRM-17 unknown command still fails and is not a remove
out=$(sh "$SAFE_RM" nosuch 2>"$err")
ec=$?
assert_eq "TP-SRM-17 unknown exit" 1 "$ec"
assert_contains "TP-SRM-17 unknown points at help" "$(cat "$err")" "help"

# Command name rm: a symlink whose basename is rm. Switches are origin-rm's.
ln -s "$SAFE_RM" "$SCRATCH/rm"

# TP-SRM-21 rm -rf of an allowed folder
out=$("$SCRATCH/rm" -rf --dry-run "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-21 -rf exit" 0 "$ec"
assert_contains "TP-SRM-21 -rf allowed" "$out" "Removal is allowed"
assert_not_contains "TP-SRM-21 -rf is not unknown" "$(cat "$err")" "Unknown command"
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-21 file still exists"
else
    t_fail "TP-SRM-21 file was removed"
fi

# TP-SRM-22 other origin-rm switches
out=$("$SCRATCH/rm" --preserve-root=all --one-file-system --interactive=never -rf --dry-run "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-22 other switches exit" 0 "$ec"
assert_contains "TP-SRM-22 other switches allowed" "$out" "Removal is allowed"
assert_not_contains "TP-SRM-22 other switches are not unknown" "$(cat "$err")" "Unknown"
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-22 file still exists"
else
    t_fail "TP-SRM-22 file was removed"
fi

# TP-SRM-23 rm -rf of the login home is still refused
out=$("$SCRATCH/rm" -rf --dry-run "$HOME" 2>"$err")
ec=$?
assert_eq "TP-SRM-23 home exit" 1 "$ec"
assert_contains "TP-SRM-23 home refused" "$(cat "$err")" "STOP"
if [ -d "$HOME" ]; then
    t_pass "TP-SRM-23 home still exists"
else
    t_fail "TP-SRM-23 home was removed"
fi

# TP-SRM-24 safe-rm rm -rf with another switch
out=$(sh "$SAFE_RM" rm -rf --preserve-root --dry-run "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-24 verb -rf exit" 0 "$ec"
assert_contains "TP-SRM-24 verb -rf allowed" "$out" "Removal is allowed"
assert_not_contains "TP-SRM-24 verb -rf is not unknown" "$(cat "$err")" "Unknown"
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-24 file still exists"
else
    t_fail "TP-SRM-24 file was removed"
fi

# Command named rm with no path is the remove, not the menu.
out=$("$SCRATCH/rm" --debug --dry-run </dev/null 2>"$err")
ec=$?
assert_eq "TP-SRM-25 no path exit" 1 "$ec"
assert_contains "TP-SRM-25 no path message" "$(cat "$err")" "No path was given"
assert_not_contains "TP-SRM-25 is not the menu" "$out$(cat "$err")" "Choice:"

# TP-SRM-27 lifecycle verbs are switches. On safe-rm the bare word is that
# command. On the command named rm only the --switch is that command, and a
# bare word is a path checked with --dry-run. No live remove of a link.
ver=$(grep '^VERSION="' "$SAFE_RM" | head -n1 | cut -d'"' -f2)
out=$(sh "$SAFE_RM" --version 2>"$err")
ec=$?
assert_eq "TP-SRM-27 --version exit" 0 "$ec"
assert_contains "TP-SRM-27 --version names safe-rm" "$out" "safe-rm version ${ver}"
assert_not_contains "TP-SRM-27 --version is not GNU" "$out$(cat "$err")" "GNU coreutils"

out=$(sh "$SAFE_RM" --json --version 2>"$err")
ec=$?
assert_eq "TP-SRM-27 json --version exit" 0 "$ec"
assert_contains "TP-SRM-27 json --version value" "$out" "\"version\":\"${ver}\""

out=$(sh "$SAFE_RM" --help 2>/dev/null)
assert_contains "TP-SRM-27 --help lists --self-install" "$out" "--self-install"
assert_contains "TP-SRM-27 --help lists --version" "$out" "--version"
assert_contains "TP-SRM-27 --help lists --about" "$out" "--about"
assert_contains "TP-SRM-27 --help lists --version-check" "$out" "--version-check"
assert_contains "TP-SRM-27 --help lists --self-update" "$out" "--self-update"
assert_contains "TP-SRM-27 --help lists --self-uninstall" "$out" "--self-uninstall"
assert_contains "TP-SRM-27 --help lists --install" "$out" "--install"
assert_contains "TP-SRM-27 --help lists --menu" "$out" "--menu"
assert_contains "TP-SRM-27 --help lists --main" "$out" "--main"
assert_contains "TP-SRM-27 --help lists --setup" "$out" "--setup"
assert_contains "TP-SRM-27 --help lists --restore" "$out" "--restore"
assert_contains "TP-SRM-27 --help lists --reset" "$out" "--reset"
assert_contains "TP-SRM-27 --help lists --rm" "$out" "--rm"

out=$(sh "$SAFE_RM" --about 2>/dev/null)
assert_contains "TP-SRM-27 --about remove guard" "$out" "Remove guard:"

out=$(TTY=0 sh "$SAFE_RM" --menu </dev/null 2>/dev/null)
assert_contains "TP-SRM-27 --menu off a terminal is help" "$out" "--self-install"

out=$("$SCRATCH/rm" --version 2>"$err")
ec=$?
assert_eq "TP-SRM-27 rm --version exit" 0 "$ec"
assert_contains "TP-SRM-27 rm --version names safe-rm" "$out" "safe-rm version ${ver}"
assert_not_contains "TP-SRM-27 rm --version is not GNU" "$out$(cat "$err")" "GNU coreutils"

out=$("$SCRATCH/rm" --help 2>/dev/null)
assert_contains "TP-SRM-27 rm --help lists --setup" "$out" "--setup"
assert_contains "TP-SRM-27 rm --help says bare version is a path" "$out" "rm version removes a link named version"

out=$(sh "$SAFE_RM" rm --version 2>"$err")
ec=$?
assert_eq "TP-SRM-27 safe-rm rm --version exit" 0 "$ec"
assert_contains "TP-SRM-27 safe-rm rm --version names safe-rm" "$out" "safe-rm version ${ver}"

out=$("$SCRATCH/rm" --about 2>/dev/null)
assert_contains "TP-SRM-27 rm --about remove guard" "$out" "Remove guard:"

# Bare words on the command named rm are paths. A symlink named version
# stays in place under --dry-run. --version above is still this program.
# -restore stays a command and is not invoked here.
printf 'keep\n' > "$SCRATCH/link-target"
for name in help version about version-check self-update self-uninstall self-install install menu main setup restore reset; do
    ln -s link-target "$SCRATCH/$name"
    out=$(cd "$SCRATCH" && "$SCRATCH/rm" --dry-run "$name" 2>"$err")
    ec=$?
    assert_eq "TP-SRM-27 rm ${name} exit" 0 "$ec"
    assert_contains "TP-SRM-27 rm ${name} is a path" "$out" "Dry-run: ${name} exists"
    assert_not_contains "TP-SRM-27 rm ${name} is not a command" "$out$(cat "$err")" "safe-rm version"
    if [ -L "$SCRATCH/$name" ]; then
        t_pass "TP-SRM-27 link ${name} still exists"
    else
        t_fail "TP-SRM-27 link ${name} was removed"
    fi
done

out=$(cd "$SCRATCH" && "$SCRATCH/rm" --version 2>"$err")
ec=$?
assert_eq "TP-SRM-27 rm --version beside the link exit" 0 "$ec"
assert_contains "TP-SRM-27 rm --version beside the link" "$out" "safe-rm version ${ver}"
if [ -L "$SCRATCH/version" ]; then
    t_pass "TP-SRM-27 rm --version left the link"
else
    t_fail "TP-SRM-27 rm --version removed the link"
fi

out=$(cd "$SCRATCH" && sh "$SAFE_RM" --dry-run rm version 2>"$err")
ec=$?
assert_eq "TP-SRM-27 safe-rm rm version exit" 0 "$ec"
assert_contains "TP-SRM-27 safe-rm rm version is a path" "$out" "Dry-run: version exists"
assert_not_contains "TP-SRM-27 safe-rm rm version is not the version command" "$out$(cat "$err")" "safe-rm version"
if [ -L "$SCRATCH/version" ]; then
    t_pass "TP-SRM-27 safe-rm rm version left the link"
else
    t_fail "TP-SRM-27 safe-rm rm version removed the link"
fi

out=$("$SCRATCH/rm" --dry-run "$SCRATCH/version" 2>"$err")
ec=$?
assert_eq "TP-SRM-27 path version exit" 0 "$ec"
assert_contains "TP-SRM-27 path version allowed" "$out" "Removal is allowed"
assert_not_contains "TP-SRM-27 path version is not the version command" "$out" "safe-rm version"
if [ -L "$SCRATCH/version" ]; then
    t_pass "TP-SRM-27 path version still exists"
else
    t_fail "TP-SRM-27 path version was removed"
fi

out=$("$SCRATCH/rm" --version "$SCRATCH/missing-leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-27 mixed exit" 1 "$ec"
assert_contains "TP-SRM-27 mixed says command" "$(cat "$err")" "--version"
assert_contains "TP-SRM-27 mixed nothing removed" "$(cat "$err")" "Nothing was removed"

out=$("$SCRATCH/rm" --dry-run -- version 2>"$err")
ec=$?
assert_eq "TP-SRM-27 end-of-options exit" 0 "$ec"
assert_not_contains "TP-SRM-27 end-of-options is not the version command" "$out$(cat "$err")" "safe-rm version"

out=$(sh "$SAFE_RM" --rm --dry-run "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-27 --rm exit" 0 "$ec"
assert_contains "TP-SRM-27 --rm allowed" "$out" "Removal is allowed"
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-27 --rm file still exists"
else
    t_fail "TP-SRM-27 --rm file was removed"
fi
}
