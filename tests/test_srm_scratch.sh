# tests/test_srm_scratch.sh — allowed temp path, work directory, missing mktemp, signals
# Sourced by tests/run_dry_run.sh. One subject: run_test_srm_scratch.
# shellcheck shell=sh

run_test_srm_scratch() {
# TP-SRM-05 existing temp directory is allowed and remains
mkdir -p "$SCRATCH/leaf"
printf 'keep\n' > "$SCRATCH/leaf/file"
err="$SCRATCH/err"
out=$(srm "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-05 allow exit" 0 "$ec"
assert_contains "TP-SRM-05 says exists" "$out" "exists (dir)"
assert_contains "TP-SRM-05 says allowed" "$out" "Removal is allowed"
assert_contains "TP-SRM-05 says nothing removed" "$out" "Nothing was removed"
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-05 file still exists"
else
    t_fail "TP-SRM-05 file was removed"
fi

# TP-SRM-36 scratch directory stays searchable.
# mktemp -d applies umask, so 0177 leaves the directory at 0600.
# A mktemp that returns 0600 is the same failure. A 0600 directory cannot
# hold the path list, and removal of that directory fails.
srm36_work_now() {
    find /dev/shm/cache /tmp/cache "${HOME}/.cache" \
        -maxdepth 3 -type d -name 'safe-rm-work.*' -mmin -2 \
        2>/dev/null | sort
}
_real_mktemp=$(command -v mktemp 2>/dev/null || true)
_wrap="${SCRATCH}/mktemp-bin"
mkdir -p "$_wrap"
if [ -n "$_real_mktemp" ] && [ -x "$_real_mktemp" ]; then
    cat > "${_wrap}/mktemp" << EOF
#!/bin/sh
_dir=0
for _a in "\$@"; do
    [ "\$_a" = "-d" ] && _dir=1
done
if [ "\$_dir" -eq 1 ]; then
    _name=\$("${_real_mktemp}" "\$@") || exit 1
    chmod 0600 "\$_name" || exit 1
    printf '%s\\n' "\$_name"
    exit 0
fi
exec "${_real_mktemp}" "\$@"
EOF
    chmod 0755 "${_wrap}/mktemp"
    _srm36_before=$(srm36_work_now)
    out=$(PATH="${_wrap}:${PATH}" srm "$SCRATCH/leaf" 2>"$err")
    ec=$?
    assert_eq "TP-SRM-36 mode 0600 dry-run exit" 0 "$ec"
    assert_contains "TP-SRM-36 mode 0600 allows the path" "$out" "Removal is allowed"
    assert_not_contains "TP-SRM-36 mode 0600 no permission denied" "$(cat "$err")" "Permission denied"
    _srm36_after=$(srm36_work_now)
    if [ "$_srm36_before" = "$_srm36_after" ]; then
        t_pass "TP-SRM-36 mode 0600 scratch directory was removed"
    else
        t_fail "TP-SRM-36 mode 0600 left a scratch directory"
    fi
else
    t_fail "TP-SRM-36 mktemp missing"
fi
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-36 mode 0600 file still exists"
else
    t_fail "TP-SRM-36 mode 0600 file was removed"
fi
_srm36_before=$(srm36_work_now)
out=$(umask 0177; srm "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-36 umask 0177 dry-run exit" 0 "$ec"
assert_contains "TP-SRM-36 umask 0177 allows the path" "$out" "Removal is allowed"
assert_not_contains "TP-SRM-36 umask 0177 no permission denied" "$(cat "$err")" "Permission denied"
_srm36_after=$(srm36_work_now)
if [ "$_srm36_before" = "$_srm36_after" ]; then
    t_pass "TP-SRM-36 umask 0177 scratch directory was removed"
else
    t_fail "TP-SRM-36 umask 0177 left a scratch directory"
fi
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-36 umask 0177 file still exists"
else
    t_fail "TP-SRM-36 umask 0177 file was removed"
fi
unset _real_mktemp _wrap _srm36_before _srm36_after

# TP-SRM-40 the temp maker may be absent. The scratch directory is then
# a subdirectory of the cache folder, mode 0700, including under umask 0177.
_srm40_before=$(srm36_work_now)
out=$(umask 0177; SRM_MKTEMP_BIN= srm "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-40 absent mktemp dry-run exit" 0 "$ec"
assert_contains "TP-SRM-40 absent mktemp allows the path" "$out" "Removal is allowed"
assert_not_contains "TP-SRM-40 absent mktemp no permission denied" "$(cat "$err")" "Permission denied"
assert_not_contains "TP-SRM-40 absent mktemp no scratch failure" "$(cat "$err")" "Could not create a scratch directory"
_srm40_after=$(srm36_work_now)
if [ "$_srm40_before" = "$_srm40_after" ]; then
    t_pass "TP-SRM-40 absent mktemp scratch directory was removed"
else
    t_fail "TP-SRM-40 absent mktemp left a scratch directory"
fi
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-40 absent mktemp file still exists"
else
    t_fail "TP-SRM-40 absent mktemp file was removed"
fi
_srm40_stub="${SCRATCH}/mktemp-missing"
mkdir -p "$_srm40_stub"
cat > "${_srm40_stub}/mktemp" << 'EOF'
#!/bin/sh
printf 'called\n' >> "${SRM40_MARK:?}"
exit 127
EOF
chmod 0755 "${_srm40_stub}/mktemp"
_srm40_mark="${SCRATCH}/mktemp-called"
: > "$_srm40_mark"
_srm40_before=$(srm36_work_now)
out=$(umask 0177; SRM40_MARK="$_srm40_mark" PATH="${_srm40_stub}:${PATH}" srm "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-40 failing mktemp dry-run exit" 0 "$ec"
assert_contains "TP-SRM-40 failing mktemp allows the path" "$out" "Removal is allowed"
assert_not_contains "TP-SRM-40 failing mktemp no permission denied" "$(cat "$err")" "Permission denied"
if [ -s "$_srm40_mark" ]; then
    t_pass "TP-SRM-40 failing mktemp was invoked"
else
    t_fail "TP-SRM-40 failing mktemp was not invoked"
fi
_srm40_after=$(srm36_work_now)
if [ "$_srm40_before" = "$_srm40_after" ]; then
    t_pass "TP-SRM-40 failing mktemp scratch directory was removed"
else
    t_fail "TP-SRM-40 failing mktemp left a scratch directory"
fi
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-40 failing mktemp file still exists"
else
    t_fail "TP-SRM-40 failing mktemp file was removed"
fi
unset _srm40_before _srm40_after _srm40_stub _srm40_mark

# TP-SRM-42 a stop signal leaves the process. An empty scratch directory is
# not an empty operand. This process's cache leaf is removed on exit.
# Nothing is executed. The allowed path remains.
srm42_login=$(id -un 2>/dev/null || echo "unknown")
case "$srm42_login" in
    *[!A-Za-z0-9._-]*)
        srm42_login=$(printf '%s' "$srm42_login" | tr -c 'A-Za-z0-9._-' '_')
        ;;
esac
[ -n "$srm42_login" ] || srm42_login="unknown"
srm42_find_leaf() {
    _srm42_p=$1
    for _srm42_c in \
        "/dev/shm/cache/cache-safe-rm-${srm42_login}-${_srm42_p}" \
        "/tmp/cache/cache-safe-rm-${srm42_login}-${_srm42_p}" \
        "${HOME}/.cache/cache-safe-rm-${_srm42_p}"
    do
        if [ -d "$_srm42_c" ]; then
            printf '%s\n' "$_srm42_c"
            return 0
        fi
    done
    return 1
}
srm42_wait_hold() {
    _srm42_p=$1
    _srm42_i=0
    while [ "$_srm42_i" -lt 40 ]; do
        _srm42_leaf=$(srm42_find_leaf "$_srm42_p" 2>/dev/null || true)
        if [ -n "$_srm42_leaf" ] && find "$_srm42_leaf" -maxdepth 2 -type f -name hold 2>/dev/null | grep -q .; then
            printf '%s\n' "$_srm42_leaf"
            return 0
        fi
        _srm42_i=$((_srm42_i + 1))
        sleep 0.2
    done
    return 1
}
srm42_stop() {
    _srm42_stop=$1
    if [ -n "$_srm42_stop" ]; then
        kill -TERM "$_srm42_stop" 2>/dev/null || true
        wait "$_srm42_stop" 2>/dev/null || true
    fi
}

sh "$SAFE_RM" --dry-run rm --dry-run "$SCRATCH/leaf" >"$SCRATCH/srm42-plain.out" 2>"$SCRATCH/srm42-plain.err" &
srm42_pid=$!
wait "$srm42_pid"
srm42_ec=$?
assert_eq "TP-SRM-42 dry-run exit" 0 "$srm42_ec"
if srm42_find_leaf "$srm42_pid" >/dev/null 2>&1; then
    t_fail "TP-SRM-42 dry-run left the cache leaf"
else
    t_pass "TP-SRM-42 dry-run cache leaf was removed"
fi
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-42 dry-run file still exists"
else
    t_fail "TP-SRM-42 dry-run file was removed"
fi

srm42_fifo="$SCRATCH/srm42-signal.fifo"
rm -f "$srm42_fifo"
mkfifo "$srm42_fifo" || t_fail "TP-SRM-42 signal fifo"
SRM_SIGNAL_HOLD="$srm42_fifo" sh "$SAFE_RM" --dry-run rm --dry-run "$SCRATCH/leaf" >"$SCRATCH/srm42-signal.out" 2>"$SCRATCH/srm42-signal.err" &
srm42_pid=$!
srm42_leaf=$(srm42_wait_hold "$srm42_pid" || true)
if [ -z "$srm42_leaf" ]; then
    srm42_stop "$srm42_pid"
    t_fail "TP-SRM-42 signal did not reach the hold"
else
    srm42_mode=$(stat -c %a "$srm42_leaf" 2>/dev/null || echo "")
    assert_eq "TP-SRM-42 cache leaf mode 0700" "700" "$srm42_mode"
    kill -TERM "$srm42_pid"
    wait "$srm42_pid"
    srm42_ec=$?
    assert_eq "TP-SRM-42 signal exit" 1 "$srm42_ec"
    srm42_err=$(cat "$SCRATCH/srm42-signal.err")
    assert_contains "TP-SRM-42 signal says it stopped" "$srm42_err" "A signal interrupted the remove check"
    assert_not_contains "TP-SRM-42 signal is not an empty path" "$srm42_err" "empty path"
    assert_not_contains "TP-SRM-42 signal does not write /flags" "$srm42_err" "/flags"
    assert_not_contains "TP-SRM-42 signal does not write /path" "$srm42_err" "/path."
    assert_not_contains "TP-SRM-42 signal does not report a missing directory" "$srm42_err" "Directory nonexistent"
    if srm42_find_leaf "$srm42_pid" >/dev/null 2>&1; then
        t_fail "TP-SRM-42 signal left the cache leaf"
    else
        t_pass "TP-SRM-42 signal cache leaf was removed"
    fi
fi
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-42 signal file still exists"
else
    t_fail "TP-SRM-42 signal file was removed"
fi

srm42_fifo="$SCRATCH/srm42-gone.fifo"
rm -f "$srm42_fifo"
mkfifo "$srm42_fifo" || t_fail "TP-SRM-42 scratch fifo"
SRM_SIGNAL_HOLD="$srm42_fifo" sh "$SAFE_RM" --dry-run rm --dry-run "$SCRATCH/leaf" >"$SCRATCH/srm42-gone.out" 2>"$SCRATCH/srm42-gone.err" &
srm42_pid=$!
srm42_leaf=$(srm42_wait_hold "$srm42_pid" || true)
if [ -z "$srm42_leaf" ]; then
    srm42_stop "$srm42_pid"
    t_fail "TP-SRM-42 scratch removal did not reach the hold"
else
    srm42_work=$(find "$srm42_leaf" -maxdepth 1 -type d -name 'safe-rm-work.*' 2>/dev/null | head -n 1)
    case "$srm42_work" in
        "$srm42_leaf"/safe-rm-work.*)
            scratch_rm -rf -- "$srm42_work"
            ;;
        *)
            t_fail "TP-SRM-42 scratch directory was not under the cache leaf"
            srm42_work=
            ;;
    esac
    printf '\n' > "$srm42_fifo" &
    srm42_writer=$!
    wait "$srm42_pid"
    srm42_ec=$?
    kill "$srm42_writer" 2>/dev/null || true
    wait "$srm42_writer" 2>/dev/null || true
    assert_eq "TP-SRM-42 missing scratch exit" 1 "$srm42_ec"
    srm42_err=$(cat "$SCRATCH/srm42-gone.err")
    assert_contains "TP-SRM-42 missing scratch says it is gone" "$srm42_err" "scratch directory for the remove check is gone"
    assert_not_contains "TP-SRM-42 missing scratch is not an empty path" "$srm42_err" "empty path"
    assert_not_contains "TP-SRM-42 missing scratch does not write /flags" "$srm42_err" "/flags"
    assert_not_contains "TP-SRM-42 missing scratch does not write /path" "$srm42_err" "/path."
    if srm42_find_leaf "$srm42_pid" >/dev/null 2>&1; then
        t_fail "TP-SRM-42 missing scratch left the cache leaf"
    else
        t_pass "TP-SRM-42 missing scratch cache leaf was removed"
    fi
fi
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-42 missing scratch file still exists"
else
    t_fail "TP-SRM-42 missing scratch file was removed"
fi
unset srm42_login srm42_pid srm42_ec srm42_leaf srm42_mode srm42_err srm42_work srm42_writer srm42_fifo
unset -f srm42_find_leaf srm42_wait_hold srm42_stop
}
