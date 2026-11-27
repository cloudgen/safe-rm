# Shared helpers for the safe-rm domain suite.
# Sourced by tests/run_dry_run.sh. One subject is one run_test_srm_* function.
# shellcheck shell=sh

srm_lib_init() {
    TESTS_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
    REPO_ROOT=$(CDPATH= cd -- "${TESTS_ROOT}/.." && pwd)
    SAFE_RM="${REPO_ROOT}/src/safe-rm"
    PASS=0
    FAIL=0
    SCRATCH=
    REPORT_SWAP=
    err=
}

scratch_rm() {
    if [ -x /usr/bin/origin-rm ]; then
        /usr/bin/origin-rm "$@"
    elif [ -x /bin/origin-rm ]; then
        /bin/origin-rm "$@"
    else
        /bin/rm "$@"
    fi
}

cleanup() {
    case "${SCRATCH-}" in
        /tmp/safe-rm-dry.*)
            if [ -n "${HOME-}" ] && [ "$SCRATCH" = "$HOME" ]; then
                return 0
            fi
            scratch_rm -rf -- "$SCRATCH"
            ;;
    esac
    case "${REPORT_SWAP-}" in
        /tmp/safe-rm-swap.*)
            if [ -n "${HOME-}" ] && [ "$REPORT_SWAP" = "$HOME" ]; then
                return 0
            fi
            scratch_rm -rf -- "$REPORT_SWAP"
            ;;
    esac
}

t_pass() { PASS=$((PASS + 1)); printf '  PASS  %s\n' "$*"; }
t_fail() { FAIL=$((FAIL + 1)); printf '  FAIL  %s\n' "$*" >&2; }

assert_eq() {
    if [ "$2" = "$3" ]; then
        t_pass "$1"
    else
        t_fail "$1 (expected '$2' actual '$3')"
    fi
}

assert_contains() {
    case "$2" in
        *"$3"*) t_pass "$1" ;;
        *) t_fail "$1 (missing '$3')" ;;
    esac
}

assert_not_contains() {
    case "$2" in
        *"$3"*) t_fail "$1 (unexpected '$3')" ;;
        *) t_pass "$1" ;;
    esac
}

srm() {
    sh "$SAFE_RM" --dry-run rm --dry-run "$@"
}

srm_json() {
    sh "$SAFE_RM" --json --dry-run rm --dry-run "$@"
}

srm_need_leaf() {
    mkdir -p "$SCRATCH/leaf"
    if [ ! -f "$SCRATCH/leaf/file" ]; then
        printf 'keep\n' > "$SCRATCH/leaf/file"
    fi
}

srm_suite_begin() {
    SCRATCH=$(mktemp -d /tmp/safe-rm-dry.XXXXXX) || exit 2
    err="$SCRATCH/err"
    : > "$err"
    trap cleanup EXIT INT HUP TERM
    printf 'safe-rm dry-run tests\n'
    printf 'script: %s\n' "$SAFE_RM"
    if [ ! -f "$SAFE_RM" ]; then
        printf 'ERROR: missing %s\n' "$SAFE_RM" >&2
        exit 2
    fi
}

srm_suite_end() {
    printf '\n== summary ==\n'
    printf 'PASS=%s FAIL=%s\n' "$PASS" "$FAIL"
    if [ "$FAIL" -gt 0 ]; then
        printf 'RESULT: FAILED\n' >&2
        exit 1
    fi
    printf 'RESULT: OK\n'
    exit 0
}
