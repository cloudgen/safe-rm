#!/bin/sh
# =============================================================================
# tests/run.sh — CI entrypoint for selfmanaged
# =============================================================================
#
# GENERAL PURPOSE:
# Run the product test suite in a non-interactive, network-isolated-friendly
# way suitable for local development and GitHub Actions.
#
# Usage:
#   ./tests/run.sh
#   sh tests/run.sh
#   sh tests/run.sh menu
#   sh tests/run.sh uname
#
# Domain subjects: all, surface, scratch, paths, switches, about, menu,
# swap, termux, verbal, uname, place, two-layer.
# Type 0 subjects: cli, lifecycle. Those run only with all, cli, or lifecycle.
#
# Exit 0 when all assertions pass; non-zero when any fail.
#
# Requirements: POSIX sh, curl, python3 (local channel), sha256sum, grep
# =============================================================================

set -u

TESTS_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${TESTS_ROOT}/.." && pwd)
export TESTS_ROOT REPO_ROOT
SCRIPT="${REPO_ROOT}/src/selfmanaged"
export SCRIPT

# Domain proof for safe-rm runs first, while HOME is still the login home.
# tests/run_dry_run.sh never removes for real.
# TP-SRM-39 execs a fixture origin-rm that does not unlink.
# One subject name runs that subject alone.
_subject=${1:-all}
case "${_subject}" in
    all|surface|scratch|paths|switches|about|menu|swap|termux|verbal|uname)
        if ! sh "${TESTS_ROOT}/run_dry_run.sh" "${_subject}"; then
            exit 1
        fi
        ;;
esac
case "${_subject}" in
    all|place)
        if ! sh "${TESTS_ROOT}/test_place_setup.sh"; then
            exit 1
        fi
        ;;
esac
case "${_subject}" in
    all|two-layer)
        if ! sh "${TESTS_ROOT}/test_two_layer.sh"; then
            exit 1
        fi
        ;;
esac
case "${_subject}" in
    all|cli|lifecycle) ;;
    surface|scratch|paths|switches|about|menu|swap|termux|verbal|uname|place|two-layer)
        exit 0
        ;;
    *)
        printf 'Unknown subject: %s\n' "${_subject}" >&2
        exit 2
        ;;
esac

# shellcheck source=helpers.sh
. "${TESTS_ROOT}/helpers.sh"
# shellcheck source=test_cli.sh
. "${TESTS_ROOT}/test_cli.sh"
# shellcheck source=test_install_lifecycle.sh
. "${TESTS_ROOT}/test_install_lifecycle.sh"

PASS=0
FAIL=0
SKIP=0

_cleanup() {
    ci_stop_channel 2>/dev/null || true
    ci_cleanup_env 2>/dev/null || true
}
trap _cleanup EXIT INT HUP TERM

printf 'selfmanaged CI tests\n'
printf 'script: %s\n' "${SCRIPT}"

if [ ! -f "${SCRIPT}" ]; then
    printf 'ERROR: ship unit missing: %s\n' "${SCRIPT}" >&2
    exit 2
fi
if [ ! -x "${SCRIPT}" ]; then
    chmod +x "${SCRIPT}" 2>/dev/null || true
fi

case "${_subject}" in
    all|cli) run_test_cli ;;
esac
case "${_subject}" in
    all|lifecycle) run_test_install_lifecycle ;;
esac

printf '\n== summary ==\n'
printf 'PASS=%s FAIL=%s SKIP=%s\n' "${PASS}" "${FAIL}" "${SKIP}"

if [ "${FAIL}" -gt 0 ]; then
    printf 'RESULT: FAILED\n' >&2
    exit 1
fi

printf 'RESULT: OK\n'
exit 0
