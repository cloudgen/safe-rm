# tests/test_srm_swap.sh — swap, reset, busybox, Termux prefix setup
# Sourced by tests/run_dry_run.sh. One subject: run_test_srm_swap.
# shellcheck shell=sh

run_test_srm_swap() {
srm_need_leaf
# TP-SRM-SWAP-01 layout only. The fixture rm is never executed.
# This block does not remove a directory. It moves one regular file inside
# /tmp/safe-rm-swap.* and puts it back.
# HOME and SRM_SUDO stay inside this block so measure 1 does not edit the
# login rc and a failed measure 2 does not prompt for a password.
_saved_home=${HOME-}
LAYER_HOME=$(mktemp -d /tmp/safe-rm-place.XXXXXX) || exit 2
export HOME="${LAYER_HOME}"
export SRM_SUDO=false
usr_before=$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)
out=$(sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-SWAP-01 non-admin setup exit" 1 "$ec"
assert_contains "TP-SRM-SWAP-01 non-admin left the system rm" "$(cat "$err")" "/usr/bin/rm and /bin/rm were not moved."
usr_after=$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)
assert_eq "TP-SRM-SWAP-01 system rm unchanged" "$usr_before" "$usr_after"
out=$(sh "$SAFE_RM" reset 2>"$err")
ec=$?
assert_eq "TP-SRM-38 non-admin reset exit" 1 "$ec"
assert_contains "TP-SRM-38 non-admin left the system rm" "$(cat "$err")" "/usr/bin/rm and /bin/rm were not reset."
usr_after=$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)
assert_eq "TP-SRM-38 system rm unchanged" "$usr_before" "$usr_after"
if [ -f "${LAYER_HOME}/.local/bin/safe-rm" ]; then
    t_pass "TP-SRM-SWAP-01 measure 1 kept the home guard"
else
    t_fail "TP-SRM-SWAP-01 measure 1 missed the home guard"
fi

SWAP=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
printf '#!/bin/sh\nexit 0\n' > "$SWAP/rm"
chmod 0755 "$SWAP/rm"
origin_before=$(stat -c '%d:%i' "$SWAP/rm")
out=$(SRM_SWAP_ROOT="$SWAP" sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-SWAP-01 setup exit" 0 "$ec"
assert_contains "TP-SRM-SWAP-01 moved rm" "$out" "Moved ${SWAP}/rm to ${SWAP}/origin-rm"
if [ -L "$SWAP/rm" ]; then
    t_pass "TP-SRM-SWAP-01 rm is a symlink"
else
    t_fail "TP-SRM-SWAP-01 rm is not a symlink"
fi
assert_contains "TP-SRM-SWAP-01 link target" "$(readlink "$SWAP/rm")" "${SWAP}/safe-rm"
if [ -f "$SWAP/safe-rm" ]; then
    t_pass "TP-SRM-SWAP-01 safe-rm installed"
else
    t_fail "TP-SRM-SWAP-01 safe-rm missing"
fi
origin_after=$(stat -c '%d:%i' "$SWAP/origin-rm" 2>/dev/null || true)
assert_eq "TP-SRM-SWAP-01 origin-rm is the original file" "$origin_before" "$origin_after"
if [ -d "$SWAP/origin-rm" ]; then
    t_fail "TP-SRM-SWAP-01 origin-rm is a directory"
else
    t_pass "TP-SRM-SWAP-01 origin-rm is not a directory"
fi
out=$(SRM_SWAP_ROOT="$SWAP" sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-SWAP-01 second setup exit" 0 "$ec"
assert_contains "TP-SRM-SWAP-01 second setup sees origin" "$out" "Already swapped"
origin_again=$(stat -c '%d:%i' "$SWAP/origin-rm" 2>/dev/null || true)
assert_eq "TP-SRM-SWAP-01 second setup did not move again" "$origin_after" "$origin_again"

# A stale guard is replaced. origin-rm stays. The command named rm accepts -rf.
printf '#!/bin/sh\nprintf "STALE\\n"\nexit 9\n' > "$SWAP/safe-rm"
chmod 0755 "$SWAP/safe-rm"
out=$(SRM_SWAP_ROOT="$SWAP" sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-26 refresh exit" 0 "$ec"
assert_contains "TP-SRM-26 replaced the guard" "$out" "Replaced ${SWAP}/safe-rm"
origin_refresh=$(stat -c '%d:%i' "$SWAP/origin-rm" 2>/dev/null || true)
assert_eq "TP-SRM-26 origin-rm was not moved" "$origin_again" "$origin_refresh"
if grep -q 'srm_invoked_as_rm' "$SWAP/safe-rm"; then
    t_pass "TP-SRM-26 guard is this program"
else
    t_fail "TP-SRM-26 guard is still the stub"
fi
out=$("$SWAP/rm" -rf --dry-run "$SCRATCH/leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-26 -rf exit" 0 "$ec"
assert_contains "TP-SRM-26 -rf allowed" "$out" "Removal is allowed"
assert_not_contains "TP-SRM-26 -rf is not unknown" "$(cat "$err")" "Unknown command"
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-26 file still exists"
else
    t_fail "TP-SRM-26 file was removed"
fi

origin_reset=$(stat -c '%d:%i' "$SWAP/origin-rm" 2>/dev/null || true)
out=$(SRM_SWAP_ROOT="$SWAP" sh "$SAFE_RM" reset 2>"$err")
ec=$?
assert_eq "TP-SRM-38 reset exit" 0 "$ec"
assert_contains "TP-SRM-38 pointed rm" "$out" "Pointed ${SWAP}/rm at ${SWAP}/origin-rm"
assert_eq "TP-SRM-38 link target" "origin-rm" "$(readlink "$SWAP/rm" 2>/dev/null || true)"
assert_eq "TP-SRM-38 origin-rm stayed" "$origin_reset" "$(stat -c '%d:%i' "$SWAP/origin-rm" 2>/dev/null || true)"
if [ -f "$SWAP/safe-rm" ]; then
    t_pass "TP-SRM-38 safe-rm stayed"
else
    t_fail "TP-SRM-38 safe-rm was removed"
fi
if [ -e "${LAYER_HOME}/.local/bin/rm" ]; then
    t_pass "TP-SRM-38 home rm stayed"
else
    t_fail "TP-SRM-38 home rm was removed"
fi
out=$(SRM_SWAP_ROOT="$SWAP" sh "$SAFE_RM" reset 2>"$err")
ec=$?
assert_eq "TP-SRM-38 second reset exit" 0 "$ec"
assert_eq "TP-SRM-38 second link target" "origin-rm" "$(readlink "$SWAP/rm" 2>/dev/null || true)"
RESET_MISS=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
printf '#!/bin/sh\nexit 0\n' > "$RESET_MISS/rm"
chmod 0755 "$RESET_MISS/rm"
miss_before=$(stat -c '%d:%i' "$RESET_MISS/rm")
out=$(SRM_SWAP_ROOT="$RESET_MISS" sh "$SAFE_RM" reset 2>"$err")
ec=$?
assert_eq "TP-SRM-38 missing origin exit" 1 "$ec"
assert_contains "TP-SRM-38 missing origin changed nothing" "$(cat "$err")" "Nothing was changed."
assert_eq "TP-SRM-38 missing origin left rm" "$miss_before" "$(stat -c '%d:%i' "$RESET_MISS/rm" 2>/dev/null || true)"
if [ -L "$RESET_MISS/rm" ]; then
    t_fail "TP-SRM-38 missing origin replaced rm"
else
    t_pass "TP-SRM-38 missing origin left a regular rm"
fi

out=$(SRM_SWAP_ROOT="$SWAP" sh "$SAFE_RM" restore 2>"$err")
ec=$?
assert_eq "TP-SRM-SWAP-01 restore exit" 0 "$ec"
assert_contains "TP-SRM-SWAP-01 restored" "$out" "Restored ${SWAP}/rm"
if [ -f "$SWAP/rm" ] && [ ! -L "$SWAP/rm" ]; then
    t_pass "TP-SRM-SWAP-01 rm is the original file again"
else
    t_fail "TP-SRM-SWAP-01 rm was not restored"
fi
restored=$(stat -c '%d:%i' "$SWAP/rm" 2>/dev/null || true)
assert_eq "TP-SRM-SWAP-01 restored inode" "$origin_before" "$restored"
if [ -e "$SWAP/origin-rm" ]; then
    t_fail "TP-SRM-SWAP-01 origin-rm still exists"
else
    t_pass "TP-SRM-SWAP-01 origin-rm removed by restore"
fi
if [ -e "$SWAP/safe-rm" ]; then
    t_fail "TP-SRM-SWAP-01 safe-rm still exists"
else
    t_pass "TP-SRM-SWAP-01 safe-rm removed by restore"
fi
case "$SWAP" in
    /tmp/safe-rm-swap.*)
        scratch_rm -rf -- "$SWAP"
        ;;
esac
case "$RESET_MISS" in
    /tmp/safe-rm-swap.*)
        scratch_rm -rf -- "$RESET_MISS"
        ;;
esac
unset RESET_MISS

# TP-SRM-29: /usr/bin/rm may be absent. /bin/rm may be the rm people type.
# Two fixture directories. Neither is executed. BusyBox stays a symlink
# target; origin-rm is the small program that runs busybox rm.
REG_U=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
REG_B=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
printf '#!/bin/sh\nexit 0\n' > "$REG_B/rm"
chmod 0755 "$REG_B/rm"
reg_before=$(stat -c '%d:%i' "$REG_B/rm")
out=$(SRM_SWAP_ROOT="$REG_U" SRM_SWAP_BIN="$REG_B" sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-29 regular other-path exit" 0 "$ec"
assert_contains "TP-SRM-29 names the empty rm" "$out" "No original rm at ${REG_U}/rm"
assert_contains "TP-SRM-29 moves the rm that exists" "$out" "Moved ${REG_B}/rm to ${REG_B}/origin-rm"
if [ -e "$REG_U/rm" ] || [ -e "$REG_U/safe-rm" ] || [ -e "$REG_U/origin-rm" ]; then
    t_fail "TP-SRM-29 empty directory was written"
else
    t_pass "TP-SRM-29 empty directory was not written"
fi
if [ -L "$REG_B/rm" ]; then
    t_pass "TP-SRM-29 other-path rm is a symlink"
else
    t_fail "TP-SRM-29 other-path rm is not a symlink"
fi
assert_eq "TP-SRM-29 other-path origin inode" "$reg_before" "$(stat -c '%d:%i' "$REG_B/origin-rm" 2>/dev/null || true)"
out=$(SRM_SWAP_ROOT="$REG_U" SRM_SWAP_BIN="$REG_B" sh "$SAFE_RM" restore 2>"$err")
ec=$?
assert_eq "TP-SRM-29 regular restore exit" 0 "$ec"
assert_eq "TP-SRM-29 regular restored inode" "$reg_before" "$(stat -c '%d:%i' "$REG_B/rm" 2>/dev/null || true)"

BB_U=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
BB_B=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
printf '#!/bin/sh\nexit 0\n' > "$BB_B/busybox"
chmod 0755 "$BB_B/busybox"
ln -s busybox "$BB_B/rm"
bb_before=$(stat -c '%d:%i' "$BB_B/busybox")
out=$(SRM_SWAP_ROOT="$BB_U" SRM_SWAP_BIN="$BB_B" sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-29 busybox exit" 0 "$ec"
assert_contains "TP-SRM-29 busybox skips empty rm" "$out" "No original rm at ${BB_U}/rm"
assert_contains "TP-SRM-29 busybox keeps the applet" "$out" "Kept BusyBox rm as ${BB_B}/origin-rm"
assert_contains "TP-SRM-29 busybox points rm" "$out" "Pointed ${BB_B}/rm at ${BB_B}/safe-rm"
if [ -e "$BB_U/rm" ] || [ -e "$BB_U/safe-rm" ] || [ -e "$BB_U/origin-rm" ]; then
    t_fail "TP-SRM-29 busybox wrote the empty directory"
else
    t_pass "TP-SRM-29 busybox left the empty directory alone"
fi
assert_contains "TP-SRM-29 busybox link target" "$(readlink "$BB_B/rm")" "${BB_B}/safe-rm"
assert_contains "TP-SRM-29 origin names busybox" "$(cat "$BB_B/origin-rm")" "safe-rm busybox-origin"
assert_contains "TP-SRM-29 origin runs busybox rm" "$(cat "$BB_B/origin-rm")" "${BB_B}/busybox"
assert_eq "TP-SRM-29 busybox inode unchanged" "$bb_before" "$(stat -c '%d:%i' "$BB_B/busybox" 2>/dev/null || true)"
out=$(SRM_SWAP_ROOT="$BB_U" SRM_SWAP_BIN="$BB_B" sh "$SAFE_RM" reset 2>"$err")
ec=$?
assert_eq "TP-SRM-38 busybox reset exit" 0 "$ec"
assert_eq "TP-SRM-38 busybox link target" "origin-rm" "$(readlink "$BB_B/rm" 2>/dev/null || true)"
assert_contains "TP-SRM-38 busybox origin stayed" "$(cat "$BB_B/origin-rm")" "safe-rm busybox-origin"
if [ -e "$BB_U/rm" ] || [ -e "$BB_U/origin-rm" ]; then
    t_fail "TP-SRM-38 busybox reset wrote the empty directory"
else
    t_pass "TP-SRM-38 busybox reset left the empty directory alone"
fi
out=$(SRM_SWAP_ROOT="$BB_U" SRM_SWAP_BIN="$BB_B" sh "$SAFE_RM" restore 2>"$err")
ec=$?
assert_eq "TP-SRM-29 busybox restore exit" 0 "$ec"
assert_eq "TP-SRM-29 busybox link restored" "busybox" "$(readlink "$BB_B/rm" 2>/dev/null || true)"
assert_eq "TP-SRM-29 busybox still the same file" "$bb_before" "$(stat -c '%d:%i' "$BB_B/busybox" 2>/dev/null || true)"
if [ -e "$BB_B/origin-rm" ]; then
    t_fail "TP-SRM-29 busybox origin-rm still exists"
else
    t_pass "TP-SRM-29 busybox origin-rm removed"
fi
if [ -e "$BB_B/safe-rm" ]; then
    t_fail "TP-SRM-29 busybox safe-rm still exists"
else
    t_pass "TP-SRM-29 busybox safe-rm removed"
fi

EMPTY_U=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
EMPTY_B=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
out=$(SRM_SWAP_ROOT="$EMPTY_U" SRM_SWAP_BIN="$EMPTY_B" sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-29 neither path exit" 1 "$ec"
assert_contains "TP-SRM-29 neither path names both" "$(cat "$err")" "No original rm at ${EMPTY_U}/rm or ${EMPTY_B}/rm"
assert_contains "TP-SRM-29 neither path moved nothing" "$(cat "$err")" "Nothing was moved"
if [ -e "$EMPTY_U/safe-rm" ] || [ -e "$EMPTY_B/safe-rm" ]; then
    t_fail "TP-SRM-29 neither path installed a guard"
else
    t_pass "TP-SRM-29 neither path installed nothing"
fi

for _sd in "$REG_U" "$REG_B" "$BB_U" "$BB_B" "$EMPTY_U" "$EMPTY_B"; do
    case "$_sd" in
        /tmp/safe-rm-swap.*)
            scratch_rm -rf -- "$_sd"
            ;;
    esac
done
unset _sd REG_U REG_B BB_U BB_B EMPTY_U EMPTY_B reg_before bb_before

# TP-SRM-30 Termux. which rm is $PREFIX/bin/rm
# (/data/data/com.termux/files/usr/bin/rm). The fixture stands in for
# that prefix. Nothing in the fixture is executed. /usr/bin/rm stays.
usr_before=$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)
out=$(sh "$SAFE_RM" help 2>"$err")
assert_contains "TP-SRM-30 help names the Termux rm" "$out" "/data/data/com.termux/files/usr/bin/rm"
assert_contains "TP-SRM-30 help says no sudo" "$out" "No sudo"

out=$(SRM_TERMUX_PREFIX=/tmp/not-a-swap sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-30 foreign prefix exit" 1 "$ec"
assert_contains "TP-SRM-30 foreign prefix left the system rm" "$(cat "$err")" "/usr/bin/rm and /bin/rm were not moved."
assert_not_contains "TP-SRM-30 foreign prefix is not an admin-login error" "$(cat "$err")" "needs an admin login"
assert_eq "TP-SRM-30 foreign prefix left system rm" "$usr_before" "$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)"

TX=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
mkdir -p "$TX/bin"
out=$(SRM_TERMUX_PREFIX="$TX" sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-30 empty prefix exit" 1 "$ec"
assert_contains "TP-SRM-30 empty prefix names the rm" "$(cat "$err")" "No original rm at ${TX}/bin/rm"
assert_contains "TP-SRM-30 empty prefix moved nothing" "$(cat "$err")" "Nothing was moved"
assert_not_contains "TP-SRM-30 empty prefix is not the admin error" "$(cat "$err")" "needs an admin login"
if [ -e "$TX/bin/safe-rm" ] || [ -e "$TX/bin/origin-rm" ]; then
    t_fail "TP-SRM-30 empty prefix wrote a guard"
else
    t_pass "TP-SRM-30 empty prefix wrote nothing"
fi

printf '#!/bin/sh\nexit 0\n' > "$TX/bin/rm"
chmod 0755 "$TX/bin/rm"
tx_before=$(stat -c '%d:%i' "$TX/bin/rm")
out=$(SRM_TERMUX_PREFIX="$TX" sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-30 regular exit" 0 "$ec"
assert_contains "TP-SRM-30 moved prefix rm" "$out" "Moved ${TX}/bin/rm to ${TX}/bin/origin-rm"
assert_contains "TP-SRM-30 pointed prefix rm" "$out" "Pointed ${TX}/bin/rm at ${TX}/bin/safe-rm"
assert_not_contains "TP-SRM-30 regular is not the admin error" "$out$(cat "$err")" "needs an admin login"
if [ -L "$TX/bin/rm" ]; then
    t_pass "TP-SRM-30 prefix rm is a symlink"
else
    t_fail "TP-SRM-30 prefix rm is not a symlink"
fi
assert_contains "TP-SRM-30 prefix link target" "$(readlink "$TX/bin/rm")" "${TX}/bin/safe-rm"
assert_eq "TP-SRM-30 origin inode" "$tx_before" "$(stat -c '%d:%i' "$TX/bin/origin-rm" 2>/dev/null || true)"
assert_eq "TP-SRM-30 regular left system rm" "$usr_before" "$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)"
if [ -d "$TX/bin/origin-rm" ]; then
    t_fail "TP-SRM-30 origin-rm is a directory"
else
    t_pass "TP-SRM-30 origin-rm is not a directory"
fi
out=$(SRM_TERMUX_PREFIX="$TX" sh "$SAFE_RM" setup 2>"$err")
ec=$?
assert_eq "TP-SRM-30 second setup exit" 0 "$ec"
assert_contains "TP-SRM-30 second setup sees origin" "$out" "Already swapped"
assert_eq "TP-SRM-30 second setup did not move again" "$tx_before" "$(stat -c '%d:%i' "$TX/bin/origin-rm" 2>/dev/null || true)"
out=$(SRM_TERMUX_PREFIX="$TX" sh "$SAFE_RM" restore 2>"$err")
ec=$?
assert_eq "TP-SRM-30 restore exit" 0 "$ec"
assert_contains "TP-SRM-30 restored" "$out" "Restored ${TX}/bin/rm"
assert_eq "TP-SRM-30 restored inode" "$tx_before" "$(stat -c '%d:%i' "$TX/bin/rm" 2>/dev/null || true)"
if [ -e "$TX/bin/origin-rm" ]; then
    t_fail "TP-SRM-30 origin-rm still exists"
else
    t_pass "TP-SRM-30 origin-rm removed by restore"
fi
if [ -e "$TX/bin/safe-rm" ]; then
    t_fail "TP-SRM-30 safe-rm still exists"
else
    t_pass "TP-SRM-30 safe-rm removed by restore"
fi
if [ -f "$TX/bin/rm" ] && [ ! -L "$TX/bin/rm" ]; then
    t_pass "TP-SRM-30 restored rm is the original file"
else
    t_fail "TP-SRM-30 restored rm is not the original file"
fi

for _kind in toybox coreutils; do
    KD=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
    mkdir -p "$KD/bin"
    printf '#!/bin/sh\nexit 0\n' > "$KD/bin/${_kind}"
    chmod 0755 "$KD/bin/${_kind}"
    ln -s "${_kind}" "$KD/bin/rm"
    kd_before=$(stat -c '%d:%i' "$KD/bin/${_kind}")
    out=$(SRM_TERMUX_PREFIX="$KD" sh "$SAFE_RM" setup 2>"$err")
    ec=$?
    assert_eq "TP-SRM-30 ${_kind} exit" 0 "$ec"
    assert_contains "TP-SRM-30 ${_kind} keeps the applet" "$out" "Kept ${_kind} rm as ${KD}/bin/origin-rm"
    assert_contains "TP-SRM-30 ${_kind} link target" "$(readlink "$KD/bin/rm")" "${KD}/bin/safe-rm"
    assert_contains "TP-SRM-30 ${_kind} origin marker" "$(cat "$KD/bin/origin-rm")" "safe-rm applet-origin"
    assert_contains "TP-SRM-30 ${_kind} origin runs rm" "$(cat "$KD/bin/origin-rm")" "${KD}/bin/${_kind}"
    if [ "${_kind}" = "coreutils" ]; then
        assert_contains "TP-SRM-30 coreutils uses --coreutils-prog" "$(cat "$KD/bin/origin-rm")" "--coreutils-prog=rm"
        printf '%s\n' '#!/bin/sh' '# safe-rm applet-origin' '# link: coreutils' "exec '${KD}/bin/coreutils' rm \"\$@\"" > "$KD/bin/origin-rm"
        chmod 0755 "$KD/bin/origin-rm"
        out=$(SRM_TERMUX_PREFIX="$KD" sh "$SAFE_RM" setup 2>"$err")
        ec=$?
        assert_eq "TP-SRM-30 coreutils refresh exit" 0 "$ec"
        assert_contains "TP-SRM-30 coreutils refresh rewrites the call" "$(cat "$KD/bin/origin-rm")" "--coreutils-prog=rm"
        assert_not_contains "TP-SRM-30 coreutils refresh drops plain rm" "$(cat "$KD/bin/origin-rm")" "coreutils' rm"
        assert_eq "TP-SRM-30 coreutils refresh left the applet" "$kd_before" "$(stat -c '%d:%i' "$KD/bin/coreutils" 2>/dev/null || true)"
    else
        assert_not_contains "TP-SRM-30 ${_kind} is not coreutils prog" "$(cat "$KD/bin/origin-rm")" "--coreutils-prog"
    fi
    assert_eq "TP-SRM-30 ${_kind} inode unchanged" "$kd_before" "$(stat -c '%d:%i' "$KD/bin/${_kind}" 2>/dev/null || true)"
    assert_eq "TP-SRM-30 ${_kind} left system rm" "$usr_before" "$(stat -c '%d:%i' /usr/bin/rm 2>/dev/null || true)"
    out=$(SRM_TERMUX_PREFIX="$KD" sh "$SAFE_RM" restore 2>"$err")
    ec=$?
    assert_eq "TP-SRM-30 ${_kind} restore exit" 0 "$ec"
    assert_eq "TP-SRM-30 ${_kind} link restored" "${_kind}" "$(readlink "$KD/bin/rm" 2>/dev/null || true)"
    assert_eq "TP-SRM-30 ${_kind} still the same file" "$kd_before" "$(stat -c '%d:%i' "$KD/bin/${_kind}" 2>/dev/null || true)"
    if [ -e "$KD/bin/origin-rm" ]; then
        t_fail "TP-SRM-30 ${_kind} origin-rm still exists"
    else
        t_pass "TP-SRM-30 ${_kind} origin-rm removed"
    fi
    if [ -e "$KD/bin/safe-rm" ]; then
        t_fail "TP-SRM-30 ${_kind} safe-rm still exists"
    else
        t_pass "TP-SRM-30 ${_kind} safe-rm removed"
    fi
    case "$KD" in
        /tmp/safe-rm-swap.*)
            scratch_rm -rf -- "$KD"
            ;;
    esac
done

case "$TX" in
    /tmp/safe-rm-swap.*)
        scratch_rm -rf -- "$TX"
        ;;
esac
unset _kind KD kd_before TX tx_before usr_before
if [ -n "${_saved_home}" ]; then
    export HOME="${_saved_home}"
else
    unset HOME
fi
unset SRM_SUDO _saved_home
case "${LAYER_HOME}" in
    /tmp/safe-rm-place.*)
        scratch_rm -rf -- "${LAYER_HOME}"
        ;;
esac
unset LAYER_HOME
}
