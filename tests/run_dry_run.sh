#!/bin/sh
# Domain suite for safe-rm. One subject is one run_test_srm_* function.
# Remove checks use --dry-run, except the verbal subject, which uses a
# fixture under /tmp/safe-rm-swap.* that does not unlink.
#
# Usage:
#   sh tests/run_dry_run.sh
#   sh tests/run_dry_run.sh menu
#   sh tests/run_dry_run.sh uname
#
# Subjects: all, surface, scratch, paths, switches, about, menu, swap,
# termux, verbal, uname.
set -u

TESTS_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=srm_lib.sh
. "${TESTS_ROOT}/srm_lib.sh"
# shellcheck source=test_srm_surface.sh
. "${TESTS_ROOT}/test_srm_surface.sh"
# shellcheck source=test_srm_scratch.sh
. "${TESTS_ROOT}/test_srm_scratch.sh"
# shellcheck source=test_srm_paths.sh
. "${TESTS_ROOT}/test_srm_paths.sh"
# shellcheck source=test_srm_switches.sh
. "${TESTS_ROOT}/test_srm_switches.sh"
# shellcheck source=test_srm_about.sh
. "${TESTS_ROOT}/test_srm_about.sh"
# shellcheck source=test_srm_menu.sh
. "${TESTS_ROOT}/test_srm_menu.sh"
# shellcheck source=test_srm_swap.sh
. "${TESTS_ROOT}/test_srm_swap.sh"
# shellcheck source=test_srm_termux.sh
. "${TESTS_ROOT}/test_srm_termux.sh"
# shellcheck source=test_srm_verbal.sh
. "${TESTS_ROOT}/test_srm_verbal.sh"
# shellcheck source=test_srm_uname.sh
. "${TESTS_ROOT}/test_srm_uname.sh"

srm_lib_init
srm_suite_begin

_subject=${1:-all}
case "${_subject}" in
    all)
        run_test_srm_surface
        run_test_srm_scratch
        run_test_srm_paths
        run_test_srm_switches
        run_test_srm_about
        run_test_srm_menu
        run_test_srm_swap
        run_test_srm_termux
        run_test_srm_verbal
        run_test_srm_uname
        ;;
    surface) run_test_srm_surface ;;
    scratch) run_test_srm_scratch ;;
    paths) run_test_srm_paths ;;
    switches) run_test_srm_switches ;;
    about) run_test_srm_about ;;
    menu) run_test_srm_menu ;;
    swap) run_test_srm_swap ;;
    termux) run_test_srm_termux ;;
    verbal) run_test_srm_verbal ;;
    uname) run_test_srm_uname ;;
    *)
        printf 'Unknown subject: %s\n' "${_subject}" >&2
        printf 'Subjects: all surface scratch paths switches about menu swap termux verbal uname\n' >&2
        exit 2
        ;;
esac

srm_suite_end
