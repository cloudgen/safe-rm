# tests/test_srm_surface.sh — syntax, version, help, companion digest
# Sourced by tests/run_dry_run.sh. One subject: run_test_srm_surface.
# shellcheck shell=sh

run_test_srm_surface() {
# TP-SRM-01 syntax
sh -n "$SAFE_RM"
assert_eq "TP-SRM-01 sh -n" 0 "$?"

# TP-SRM-02 version
out=$(sh "$SAFE_RM" version 2>/dev/null)
ec=$?
assert_eq "TP-SRM-02 version exit" 0 "$ec"
assert_contains "TP-SRM-02 version names safe-rm" "$out" "safe-rm version $(grep '^VERSION="' "$SAFE_RM" | head -n1 | cut -d'"' -f2)"

# TP-SRM-03 help
out=$(sh "$SAFE_RM" help 2>/dev/null)
assert_contains "TP-SRM-03 help lists self-install" "$out" "self-install"
assert_contains "TP-SRM-32 help says place runs setup" "$out" "When this login may run setup, that setup runs"
assert_contains "TP-SRM-28 help says local install does not download" "$out" "does not download"
assert_contains "TP-SRM-28 help names the global bin" "$out" "/usr/local/bin/"
assert_contains "TP-SRM-28 help names the local bin" "$out" "\${HOME}/.local/bin/"
assert_contains "TP-SRM-03 help lists rm" "$out" "rm"
assert_contains "TP-SRM-03 help lists --dry-run" "$out" "--dry-run"
assert_contains "TP-SRM-03 help tells agents not to retry rm" "$out" "Do not retry with rm"
assert_contains "TP-SRM-03 help lists rm -rf" "$out" "rm -rf"

# TP-SRM-04 companion digest
if [ -f "${REPO_ROOT}/src/safe-rm.sha256" ]; then
    expected=$(tr -d ' \n\r\t' < "${REPO_ROOT}/src/safe-rm.sha256")
    actual=$(sha256sum "$SAFE_RM" | awk '{print $1}')
    assert_eq "TP-SRM-04 sha256 matches" "$expected" "$actual"
else
    t_fail "TP-SRM-04 sha256 file missing"
fi
}
