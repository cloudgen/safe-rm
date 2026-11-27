# tests/test_srm_uname.sh — util_uname and test-purpose switches
# Primary REQs: requirement-shell-script-coding
# TP family: TP-UNAME-*
# shellcheck shell=sh

run_test_srm_uname() {
    # TP-UNAME-01: no $(uname or backtick uname outside the wrapper.
    _uu_bad=$(awk '
        {
            line = $0
            sub(/#.*/, "", line)
            if (line ~ /\$\(uname/) print NR ":" $0
            if (line ~ /`uname/) print NR ":" $0
        }
    ' "${SAFE_RM}" || true)
    if [ -z "${_uu_bad}" ]; then
        t_pass "TP-UNAME-01 no raw uname substitution in the ship unit"
    else
        t_fail "TP-UNAME-01 raw uname substitution: ${_uu_bad}"
    fi
    if grep -q '^util_uname()' "${SAFE_RM}" && grep -q 'command -v uname' "${SAFE_RM}"; then
        t_pass "TP-UNAME-01 util_uname and command -v uname are present"
    else
        t_fail "TP-UNAME-01 missing util_uname or command -v uname"
    fi

    out=$(printf '9\n' | TTY=1 sh "${SAFE_RM}" --uname-s Linux 2>&1)
    ec=$?
    assert_eq "TP-UNAME-01 overlay without a verb exit 0" 0 "${ec}"
    assert_contains "TP-UNAME-01 overlay without a verb is the menu" "${out}" "remove-guard"
    assert_not_contains "TP-UNAME-01 overlay is not a command" "${out}" "Unknown command"
    _plant=$(find "${SCRATCH}" -name uname -type f 2>/dev/null || true)
    if [ -n "${_plant}" ]; then
        t_fail "TP-UNAME-01 planted a regular file named uname"
    else
        t_pass "TP-UNAME-01 did not plant a regular file named uname"
    fi
    out=$(sh "${SAFE_RM}" help 2>/dev/null)
    assert_contains "TP-UNAME-01 help lists --uname-s" "${out}" "--uname-s"
    assert_contains "TP-UNAME-01 help lists --uname-a" "${out}" "--uname-a"
    assert_contains "TP-UNAME-01 help lists --rc-root" "${out}" "--rc-root"
    assert_contains "TP-UNAME-01 help keeps the switches apart" "${out}" "Test-purpose"

    # TP-UNAME-02: the switch may follow the verb. Cache kind reads that line.
    ver=$(grep '^VERSION="' "${SAFE_RM}" | head -n1 | cut -d'"' -f2)
    out=$(sh "${SAFE_RM}" version --uname-s Linux 2>&1)
    ec=$?
    assert_eq "TP-UNAME-02 switch after verb exit 0" 0 "${ec}"
    assert_contains "TP-UNAME-02 version still prints" "${out}" "${ver}"
    assert_not_contains "TP-UNAME-02 switch after verb is not a command" "${out}" "Unknown command"
    out=$(sh "${SAFE_RM}" --uname-s Foo --uname-s Linux version 2>&1)
    assert_contains "TP-UNAME-02 last overlay still runs version" "${out}" "${ver}"
    mac=$(sh "${SAFE_RM}" --json about --uname-s Darwin 2>/dev/null)
    assert_contains "TP-UNAME-02 Darwin selects the Mac cache chain" "${mac}" "/Library/Caches/cache-safe-rm-"
    gb=$(sh "${SAFE_RM}" --uname-s MINGW64_NT-10.0 --json about 2>/dev/null)
    assert_contains "TP-UNAME-02 MINGW selects the Git Bash cache chain" "${gb}" "/AppData/Local/Temp/cache-safe-rm-"

    # TP-UNAME-03: --uname-a is accepted and is not a command token.
    _host_m=$(uname -m 2>/dev/null || echo x86_64)
    _android_a="Linux localhost 0.0 ${_host_m} Android"
    out=$(sh "${SAFE_RM}" --uname-a "${_android_a}" version 2>&1)
    ec=$?
    assert_eq "TP-UNAME-03 --uname-a before verb exit 0" 0 "${ec}"
    assert_contains "TP-UNAME-03 version prints" "${out}" "${ver}"
    assert_not_contains "TP-UNAME-03 Android line is not a command" "${out}" "Unknown command"

    # The switch is not forwarded to the fixture remover.
    _fwd=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
    cat > "${_fwd}/origin-rm" << EOF
#!/bin/sh
printf '%s\n' "\$@" >> "${_fwd}/stub.log"
exit 0
EOF
    chmod 0755 "${_fwd}/origin-rm"
    printf 'keep\n' > "${_fwd}/leaf"
    out=$(SRM_SWAP_ROOT="${_fwd}" sh "${SAFE_RM}" --uname-s Linux rm -f -- "${_fwd}/leaf" 2>"${err}")
    ec=$?
    assert_eq "TP-UNAME-03 forward exit" 0 "${ec}"
    assert_not_contains "TP-UNAME-03 --uname-s is not forwarded" "$(cat "${_fwd}/stub.log" 2>/dev/null || true)" "--uname-s"
    assert_contains "TP-UNAME-03 path is forwarded" "$(cat "${_fwd}/stub.log" 2>/dev/null || true)" "${_fwd}/leaf"
    if [ -f "${_fwd}/leaf" ]; then
        t_pass "TP-UNAME-03 leaf still exists"
    else
        t_fail "TP-UNAME-03 leaf was removed"
    fi
    case "${_fwd}" in
        /tmp/safe-rm-swap.*) scratch_rm -rf -- "${_fwd}" ;;
    esac

    # --rc-root is the shell-note folder. The login home is not that folder.
    _rc=$(mktemp -d /tmp/safe-rm-swap.XXXXXX) || exit 2
    _binhome=$(mktemp -d /tmp/safe-rm-place.XXXXXX) || exit 2
    out=$(HOME="${_binhome}" SRM_SUDO=false sh "${SAFE_RM}" --uname-s Darwin --rc-root "${_rc}" setup 2>"${err}")
    ec=$?
    assert_eq "TP-UNAME-03 rc-root setup exit" 0 "${ec}"
    assert_contains "TP-UNAME-03 rc-root bashrc" "$(cat "${_rc}/.bashrc" 2>/dev/null || true)" 'export PATH="${HOME}/.local/bin:$PATH"'
    if [ -f "${_binhome}/.bashrc" ]; then
        t_fail "TP-UNAME-03 rc-root also wrote the install home bashrc"
    else
        t_pass "TP-UNAME-03 rc-root left the install home bashrc untouched"
    fi
    case "${_rc}" in
        /tmp/safe-rm-swap.*) scratch_rm -rf -- "${_rc}" ;;
    esac
    case "${_binhome}" in
        /tmp/safe-rm-place.*) scratch_rm -rf -- "${_binhome}" ;;
    esac

    # TP-UNAME-04: missing, empty, and dash-leading operands die with Next:.
    _err=$(sh "${SAFE_RM}" --uname-s 2>&1 >/dev/null)
    ec=$?
    assert_eq "TP-UNAME-04 missing --uname-s exit 1" 1 "${ec}"
    assert_contains "TP-UNAME-04 missing --uname-s names the switch" "${_err}" "--uname-s"
    assert_contains "TP-UNAME-04 missing --uname-s Next" "${_err}" "Next:"
    _err=$(sh "${SAFE_RM}" --uname-a "" 2>&1 >/dev/null)
    ec=$?
    assert_eq "TP-UNAME-04 empty --uname-a exit 1" 1 "${ec}"
    assert_contains "TP-UNAME-04 empty --uname-a names the switch" "${_err}" "--uname-a"
    assert_contains "TP-UNAME-04 empty --uname-a Next" "${_err}" "Next:"
    _err=$(sh "${SAFE_RM}" version --uname-s -nope 2>&1 >/dev/null)
    ec=$?
    assert_eq "TP-UNAME-04 dash-leading --uname-s exit 1" 1 "${ec}"
    assert_contains "TP-UNAME-04 dash-leading names the switch" "${_err}" "--uname-s"
    assert_contains "TP-UNAME-04 dash-leading Next" "${_err}" "Next:"
    _err=$(sh "${SAFE_RM}" --json --uname-a 2>&1 >/dev/null)
    ec=$?
    assert_eq "TP-UNAME-04 missing --uname-a under --json exit 1" 1 "${ec}"
    assert_contains "TP-UNAME-04 json die names the switch" "${_err}" "--uname-a"
    assert_contains "TP-UNAME-04 json die Next" "${_err}" "Next:"
    assert_contains "TP-UNAME-04 json die is out_error" "${_err}" '"type":"out_error"'
    _err=$(sh "${SAFE_RM}" --rc-root 2>&1 >/dev/null)
    ec=$?
    assert_eq "TP-UNAME-04 missing --rc-root exit 1" 1 "${ec}"
    assert_contains "TP-UNAME-04 missing --rc-root names the switch" "${_err}" "--rc-root"
    assert_contains "TP-UNAME-04 missing --rc-root Next" "${_err}" "Next:"

    unset _uu_bad out ec _plant ver mac gb _host_m _android_a _fwd _rc _binhome _err
}
