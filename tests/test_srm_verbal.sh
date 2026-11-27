# tests/test_srm_verbal.sh — caller line, protection error, coreutils prog
# Sourced by tests/run_dry_run.sh. One subject: run_test_srm_verbal.
# shellcheck shell=sh

run_test_srm_verbal() {
# TP-SRM-39. The success line names the caller and each path.
# origin-rm here exits 0 and does not unlink. The host remover is not used.
REPORT_SWAP=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
cat > "$REPORT_SWAP/origin-rm" << EOF
#!/bin/sh
printf '%s\n' "\$@" >> "${REPORT_SWAP}/stub.log"
exit 0
EOF
chmod 0755 "$REPORT_SWAP/origin-rm"
printf 'keep\n' > "$REPORT_SWAP/leaf"
printf 'keep\n' > "$REPORT_SWAP/leaf-b"
cat > "$REPORT_SWAP/caller.sh" << EOF
#!/bin/sh
sh "$SAFE_RM" "\$@"
EOF
chmod 0755 "$REPORT_SWAP/caller.sh"
cat > "$REPORT_SWAP/rc.sh" << EOF
sh "$SAFE_RM" rm --verbal -- "$REPORT_SWAP/leaf"
EOF
usr_before=$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)

out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$REPORT_SWAP/caller.sh" rm -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-41 default exit" 0 "$ec"
assert_eq "TP-SRM-41 default stdout empty" "" "$out"
assert_not_contains "TP-SRM-41 default hides the caller line" "$out" "Caller"
assert_not_contains "TP-SRM-41 default hides the OK mark" "$out" "[OK]"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-41 default leaf still exists"
else
    t_fail "TP-SRM-41 default leaf was removed"
fi
assert_contains "TP-SRM-41 fixture received the path" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "$REPORT_SWAP/leaf"
assert_not_contains "TP-SRM-41 default did not forward --verbal" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "--verbal"
assert_eq "TP-SRM-39 system rm unchanged" "$usr_before" "$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)"

: > "$REPORT_SWAP/stub.log"
out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$REPORT_SWAP/caller.sh" --verbal rm -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-39 caller exit" 0 "$ec"
assert_contains "TP-SRM-39 names the caller and the path" "$out" "Caller ${REPORT_SWAP}/caller.sh removed ${REPORT_SWAP}/leaf."
assert_contains "TP-SRM-39 keeps the OK mark" "$out" "[OK]"
assert_not_contains "TP-SRM-39 plain line has no italic" "$out" "$(printf '\033[3m')"
assert_not_contains "TP-SRM-41 --verbal before rm is not forwarded" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "--verbal"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-39 leaf still exists"
else
    t_fail "TP-SRM-39 leaf was removed"
fi
assert_contains "TP-SRM-39 fixture received the path" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "$REPORT_SWAP/leaf"

out=$(TTY=1 SRM_SWAP_ROOT="$REPORT_SWAP" sh "$REPORT_SWAP/caller.sh" rm --verbal -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-39 italic exit" 0 "$ec"
assert_contains "TP-SRM-39 italic caller" "$out" "$(printf '\033[3m')${REPORT_SWAP}/caller.sh$(printf '\033[0m')"
assert_contains "TP-SRM-39 italic path" "$out" "$(printf '\033[3m')${REPORT_SWAP}/leaf$(printf '\033[0m')"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-39 italic leaf still exists"
else
    t_fail "TP-SRM-39 italic leaf was removed"
fi

out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$REPORT_SWAP/caller.sh" rm --verbal -- "$REPORT_SWAP/leaf" "$REPORT_SWAP/leaf-b" 2>"$err")
ec=$?
assert_eq "TP-SRM-39 two paths exit" 0 "$ec"
assert_contains "TP-SRM-39 two paths" "$out" "Caller ${REPORT_SWAP}/caller.sh removed ${REPORT_SWAP}/leaf, ${REPORT_SWAP}/leaf-b."
if [ -f "$REPORT_SWAP/leaf-b" ]; then
    t_pass "TP-SRM-39 second leaf still exists"
else
    t_fail "TP-SRM-39 second leaf was removed"
fi

out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh -c 'sh "$1" rm --verbal -- "$2"' sh "$SAFE_RM" "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-39 sh -c exit" 0 "$ec"
assert_contains "TP-SRM-39 sh -c names a script ancestor" "$out" "run_dry_run.sh"
assert_contains "TP-SRM-39 sh -c names the path" "$out" "removed ${REPORT_SWAP}/leaf."
assert_not_contains "TP-SRM-39 sh -c does not call the path the caller" "$out" "Caller ${REPORT_SWAP}/leaf removed"

out=$(SRM_SWAP_ROOT="$REPORT_SWAP" bash --noprofile --rcfile "$REPORT_SWAP/rc.sh" -ic true </dev/null 2>"$err")
ec=$?
assert_eq "TP-SRM-39 rcfile exit" 0 "$ec"
assert_contains "TP-SRM-39 rcfile names the startup script" "$out" "Caller ${REPORT_SWAP}/rc.sh removed ${REPORT_SWAP}/leaf."

out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$REPORT_SWAP/caller.sh" rm --json -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-39 json exit" 0 "$ec"
assert_contains "TP-SRM-39 json removed" "$out" '"removed":"true"'
assert_contains "TP-SRM-39 json names the caller" "$out" "Caller ${REPORT_SWAP}/caller.sh removed ${REPORT_SWAP}/leaf."
assert_not_contains "TP-SRM-39 json has no italic" "$out" "$(printf '\033[3m')"
assert_not_contains "TP-SRM-41 json has no OK mark" "$out" "[OK]"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-39 json leaf still exists"
else
    t_fail "TP-SRM-39 json leaf was removed"
fi

: > "$REPORT_SWAP/stub.log"
out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$REPORT_SWAP/caller.sh" rm --quiet -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-39 quiet exit" 0 "$ec"
assert_not_contains "TP-SRM-39 quiet hides the caller line" "$out" "Caller"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-39 quiet leaf still exists"
else
    t_fail "TP-SRM-39 quiet leaf was removed"
fi

: > "$REPORT_SWAP/stub.log"
out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$REPORT_SWAP/caller.sh" rm --verbal --quiet -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-41 verbal quiet exit" 0 "$ec"
assert_not_contains "TP-SRM-41 verbal quiet hides the caller line" "$out" "Caller"
assert_not_contains "TP-SRM-41 verbal quiet hides the OK mark" "$out" "[OK]"
assert_contains "TP-SRM-41 verbal quiet still removed" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "$REPORT_SWAP/leaf"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-41 verbal quiet leaf still exists"
else
    t_fail "TP-SRM-41 verbal quiet leaf was removed"
fi

: > "$REPORT_SWAP/stub.log"
out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$REPORT_SWAP/caller.sh" rm -- / 2>"$err")
ec=$?
assert_eq "TP-SRM-39 refuse exit" 1 "$ec"
assert_contains "TP-SRM-39 refuse stops" "$(cat "$err")" "Nothing was removed"
assert_not_contains "TP-SRM-39 refuse has no caller line" "$out" "Caller"
if [ -s "$REPORT_SWAP/stub.log" ]; then
    t_fail "TP-SRM-39 refuse exec'd the fixture"
else
    t_pass "TP-SRM-39 refuse did not exec the fixture"
fi
if [ -d / ]; then
    t_pass "TP-SRM-39 root remains"
else
    t_fail "TP-SRM-39 root missing"
fi

out=$(sh "$SAFE_RM" help 2>/dev/null)
assert_contains "TP-SRM-39 help names the caller line" "$out" "names the caller and each path"
assert_contains "TP-SRM-41 help names --verbal" "$out" "--verbal"
assert_contains "TP-SRM-41 help says the line is hidden by default" "$out" "hidden by default"

assert_eq "TP-SRM-39 system rm still unchanged" "$usr_before" "$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)"

case "$REPORT_SWAP" in
    /tmp/safe-rm-swap.*)
        scratch_rm -rf -- "$REPORT_SWAP"
        ;;
esac
unset REPORT_SWAP usr_before

# TP-SRM-43. The remover exits non-zero. One error names the path and $0.
# The fixture's own text is not shown. The listed path remains.
REPORT_SWAP=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
cat > "$REPORT_SWAP/origin-rm" << EOF
#!/bin/sh
printf '%s\n' "\$@" >> "${REPORT_SWAP}/stub.log"
printf '%s\n' "invalid option -- f" >&2
exit 3
EOF
chmod 0755 "$REPORT_SWAP/origin-rm"
printf 'keep\n' > "$REPORT_SWAP/leaf"
printf 'keep\n' > "$REPORT_SWAP/leaf-b"

out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$SAFE_RM" rm -f -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-43 exit is the remover status" 3 "$ec"
assert_eq "TP-SRM-43 stdout empty" "" "$out"
assert_eq "TP-SRM-43 one protection line" "[ERROR] Due to protection, ${REPORT_SWAP}/leaf cannot be removed and requested by ${SAFE_RM}." "$(cat "$err")"
assert_not_contains "TP-SRM-43 hides the remover text" "$(cat "$err")" "invalid option"
assert_not_contains "TP-SRM-43 drops the old remover sentence" "$(cat "$err")" "The remover failed"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-43 leaf still exists"
else
    t_fail "TP-SRM-43 leaf was removed"
fi
assert_contains "TP-SRM-43 fixture received -f" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "-f"
assert_contains "TP-SRM-43 fixture received the path" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "$REPORT_SWAP/leaf"

: > "$REPORT_SWAP/stub.log"
out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$SAFE_RM" rm -- "$REPORT_SWAP/leaf" "$REPORT_SWAP/leaf-b" 2>"$err")
ec=$?
assert_eq "TP-SRM-43 two paths exit" 3 "$ec"
assert_eq "TP-SRM-43 two paths one line" "[ERROR] Due to protection, ${REPORT_SWAP}/leaf, ${REPORT_SWAP}/leaf-b cannot be removed and requested by ${SAFE_RM}." "$(cat "$err")"
if [ -f "$REPORT_SWAP/leaf-b" ]; then
    t_pass "TP-SRM-43 second leaf still exists"
else
    t_fail "TP-SRM-43 second leaf was removed"
fi

out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$SAFE_RM" rm --json -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-43 json exit" 3 "$ec"
assert_contains "TP-SRM-43 json sentence" "$out" "Due to protection, ${REPORT_SWAP}/leaf cannot be removed and requested by ${SAFE_RM}."
assert_not_contains "TP-SRM-43 json has no ERROR mark" "$out" "[ERROR]"
assert_not_contains "TP-SRM-43 json stderr has no remover text" "$(cat "$err")" "invalid option"
assert_not_contains "TP-SRM-43 json hides the human line" "$(cat "$err")" "Due to protection"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-43 json leaf still exists"
else
    t_fail "TP-SRM-43 json leaf was removed"
fi

out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$SAFE_RM" rm --quiet -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-43 quiet exit" 3 "$ec"
assert_eq "TP-SRM-43 quiet still shows the line" "[ERROR] Due to protection, ${REPORT_SWAP}/leaf cannot be removed and requested by ${SAFE_RM}." "$(cat "$err")"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-43 quiet leaf still exists"
else
    t_fail "TP-SRM-43 quiet leaf was removed"
fi

case "$REPORT_SWAP" in
    /tmp/safe-rm-swap.*)
        scratch_rm -rf -- "$REPORT_SWAP"
        ;;
esac
unset REPORT_SWAP usr_before

# TP-SRM-44. Termux coreutils warns "invalid option -- 'f'" when a script
# runs `coreutils rm -f`. The guard calls `coreutils --coreutils-prog=rm`.
# The fixture logs its arguments and does not unlink. The listed path remains.
REPORT_SWAP=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
cat > "$REPORT_SWAP/coreutils" << EOF
#!/bin/sh
printf '%s\n' "\$@" >> "${REPORT_SWAP}/stub.log"
if [ "\${1-}" != "--coreutils-prog=rm" ]; then
    printf '%s\n' "invalid option -- f" >&2
    exit 1
fi
exit 0
EOF
chmod 0755 "$REPORT_SWAP/coreutils"
cat > "$REPORT_SWAP/origin-rm" << EOF
#!/bin/sh
# safe-rm applet-origin
# link: coreutils
exec '${REPORT_SWAP}/coreutils' rm "\$@"
EOF
chmod 0755 "$REPORT_SWAP/origin-rm"
printf 'keep\n' > "$REPORT_SWAP/leaf"

out=$(SRM_SWAP_ROOT="$REPORT_SWAP" sh "$SAFE_RM" rm -f -- "$REPORT_SWAP/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-44 exit" 0 "$ec"
assert_eq "TP-SRM-44 stdout empty" "" "$out"
assert_not_contains "TP-SRM-44 no Termux warning" "$(cat "$err")" "invalid option"
assert_not_contains "TP-SRM-44 success is not a protection error" "$(cat "$err")" "Due to protection"
assert_contains "TP-SRM-44 calls --coreutils-prog" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "--coreutils-prog=rm"
assert_contains "TP-SRM-44 forwards -f" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "-f"
assert_contains "TP-SRM-44 forwards the path" "$(cat "$REPORT_SWAP/stub.log" 2>/dev/null || true)" "$REPORT_SWAP/leaf"
if [ -f "$REPORT_SWAP/leaf" ]; then
    t_pass "TP-SRM-44 leaf still exists"
else
    t_fail "TP-SRM-44 leaf was removed"
fi

case "$REPORT_SWAP" in
    /tmp/safe-rm-swap.*)
        scratch_rm -rf -- "$REPORT_SWAP"
        ;;
esac
unset REPORT_SWAP
}
