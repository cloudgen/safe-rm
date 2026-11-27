# tests/test_srm_about.sh — about, cache chains, quiet refusal
# Sourced by tests/run_dry_run.sh. One subject: run_test_srm_about.
# shellcheck shell=sh

run_test_srm_about() {
# TP-SRM-18 about mentions the guard
out=$(sh "$SAFE_RM" about 2>/dev/null)
assert_contains "TP-SRM-18 about remove guard" "$out" "Remove guard:"

# TP-CACHE-01 / TP-CACHE-02 cache folder.
# about is not a remove path. This block does not assign HOME.
login=$(id -un 2>/dev/null || echo "unknown")
case "$login" in
    *[!A-Za-z0-9._-]*)
        login=$(printf '%s' "$login" | tr -c 'A-Za-z0-9._-' '_')
        ;;
esac
[ -n "$login" ] || login="unknown"
app=safe-rm
json=$(sh "$SAFE_RM" --json about 2>/dev/null)
ec=$?
assert_eq "TP-CACHE-01 about json exit" 0 "$ec"
assert_contains "TP-CACHE-01 cache_used" "$json" '"cache_used"'
assert_contains "TP-CACHE-01 cache_preferred" "$json" '"cache_preferred"'
assert_contains "TP-CACHE-01 cache_fallback" "$json" '"cache_fallback"'
assert_contains "TP-CACHE-01 cache_fallback_2" "$json" '"cache_fallback_2"'
assert_contains "TP-CACHE-01 persistence_storage" "$json" '"persistence_storage"'
assert_contains "TP-CACHE-01 effective_storage" "$json" '"effective_storage"'
assert_not_contains "TP-CACHE-01 no CHECKSUM" "$json" "CHECKSUM"
hum=$(sh "$SAFE_RM" about 2>/dev/null)
assert_contains "TP-CACHE-01 human used" "$hum" "Cache folder used:"
assert_contains "TP-CACHE-01 human preferred" "$hum" "Cache folder (preferred):"
assert_contains "TP-CACHE-01 human 1st" "$hum" "Cache folder (1st fallback):"
assert_contains "TP-CACHE-01 human 2nd" "$hum" "Cache folder (2nd fallback):"
assert_contains "TP-CACHE-01 human persistence" "$hum" "Persistence storage:"
assert_not_contains "TP-CACHE-01 no Storage (effective)" "$hum" "Storage (effective)"
assert_not_contains "TP-CACHE-01 no Storage (fallback)" "$hum" "Storage (fallback)"
pref=$(printf '%s' "$json" | sed -n 's/.*"cache_preferred":"\([^"]*\)".*/\1/p' | head -n1)
pid="${pref##*-}"
case "$pref" in
    /dev/shm/cache/cache-${app}-${login}-[0-9]*)
        t_pass "TP-CACHE-02 cache_preferred is shm login process leaf"
        ;;
    *)
        t_fail "TP-CACHE-02 cache_preferred unexpected: ${pref:-empty}"
        ;;
esac
fb=$(printf '%s' "$json" | sed -n 's/.*"cache_fallback":"\([^"]*\)".*/\1/p' | head -n1)
assert_eq "TP-CACHE-02 cache_fallback 1st" "/tmp/cache/cache-${app}-${login}-${pid}" "$fb"
fb2=$(printf '%s' "$json" | sed -n 's/.*"cache_fallback_2":"\([^"]*\)".*/\1/p' | head -n1)
assert_eq "TP-CACHE-02 cache_fallback 2nd" "${HOME}/.cache/cache-${app}-${pid}" "$fb2"
used=$(printf '%s' "$json" | sed -n 's/.*"cache_used":"\([^"]*\)".*/\1/p' | head -n1)
eff=$(printf '%s' "$json" | sed -n 's/.*"effective_storage":"\([^"]*\)".*/\1/p' | head -n1)
sdir=$(printf '%s' "$json" | sed -n 's/.*"storage_dir":"\([^"]*\)".*/\1/p' | head -n1)
assert_eq "TP-CACHE-02 cache_used matches effective" "$eff" "$used"
assert_eq "TP-CACHE-02 storage_dir is 1st fallback" "$fb" "$sdir"
if [ -n "$eff" ] && [ ! -d "$eff" ]; then
    t_pass "TP-CACHE-02 effective cache directory was removed on exit"
else
    t_fail "TP-CACHE-02 effective cache still present: ${eff:-empty}"
fi
case "$eff" in
    /dev/shm/${app}|/dev/shm/${app}-*)
        t_fail "TP-CACHE-02 effective cache must not be a ram-drive project shape: ${eff}"
        ;;
    *)
        t_pass "TP-CACHE-02 effective cache is not a ram-drive project shape"
        ;;
esac
errc=$(SRM_CACHE_SKIP=preferred sh "$SAFE_RM" about 2>&1 >/dev/null)
assert_not_contains "TP-CACHE-02 silent cache fallback" "$errc" "fallback"
assert_not_contains "TP-CACHE-02 silent cache fallback error" "$errc" "Cannot create cache"
skip_hum=$(SRM_CACHE_SKIP=preferred sh "$SAFE_RM" about 2>/dev/null)
assert_not_contains "TP-CACHE-02 no warn on skip" "$skip_hum" "[WARN]"
assert_not_contains "TP-CACHE-02 no error on skip" "$skip_hum" "[ERROR]"
skip=$(SRM_CACHE_SKIP=preferred sh "$SAFE_RM" --json about 2>/dev/null)
skip_eff=$(printf '%s' "$skip" | sed -n 's/.*"effective_storage":"\([^"]*\)".*/\1/p' | head -n1)
skip_fb=$(printf '%s' "$skip" | sed -n 's/.*"cache_fallback":"\([^"]*\)".*/\1/p' | head -n1)
skip_pref=$(printf '%s' "$skip" | sed -n 's/.*"cache_preferred":"\([^"]*\)".*/\1/p' | head -n1)
assert_eq "TP-CACHE-02 skipped preferred uses 1st fallback" "$skip_fb" "$skip_eff"
if [ -n "$skip_eff" ] && [ ! -d "$skip_eff" ]; then
    t_pass "TP-CACHE-02 skipped preferred cache leaf was removed on exit"
else
    t_fail "TP-CACHE-02 skipped preferred cache leaf still present: ${skip_eff:-empty}"
fi
if [ -n "$skip_pref" ] && [ "$skip_pref" != "$skip_eff" ]; then
    t_pass "TP-CACHE-02 skipped preferred still names the preferred path"
else
    t_fail "TP-CACHE-02 preferred path should stay visible when unused"
fi
gb=$(sh "$SAFE_RM" --uname-s MINGW64_NT-10.0 --json about 2>/dev/null)
gb_pref=$(printf '%s' "$gb" | sed -n 's/.*"cache_preferred":"\([^"]*\)".*/\1/p' | head -n1)
gb_pid="${gb_pref##*-}"
assert_eq "TP-CACHE-02 gitbash preferred" "/tmp/cache/cache-${app}-${login}-${gb_pid}" "$gb_pref"
gb_fb=$(printf '%s' "$gb" | sed -n 's/.*"cache_fallback":"\([^"]*\)".*/\1/p' | head -n1)
assert_eq "TP-CACHE-02 gitbash 1st fallback" "${HOME}/AppData/Local/Temp/cache-${app}-${gb_pid}" "$gb_fb"
assert_contains "TP-CACHE-02 gitbash json has empty cache_fallback_2" "$gb" '"cache_fallback_2":""'
gb_fb2=$(printf '%s' "$gb" | sed -n 's/.*"cache_fallback_2":"\([^"]*\)".*/\1/p' | head -n1)
assert_eq "TP-CACHE-02 gitbash no 2nd fallback" "" "$gb_fb2"
gb_eff=$(printf '%s' "$gb" | sed -n 's/.*"effective_storage":"\([^"]*\)".*/\1/p' | head -n1)
if [ -n "$gb_eff" ] && [ ! -d "$gb_eff" ]; then
    t_pass "TP-CACHE-02 gitbash cache leaf was removed on exit"
else
    t_fail "TP-CACHE-02 gitbash cache leaf still present: ${gb_eff:-empty}"
fi
mac=$(sh "$SAFE_RM" --uname-s Darwin --json about 2>/dev/null)
mac_pref=$(printf '%s' "$mac" | sed -n 's/.*"cache_preferred":"\([^"]*\)".*/\1/p' | head -n1)
mac_pid="${mac_pref##*-}"
assert_eq "TP-CACHE-02 mac preferred" "/tmp/cache/cache-${app}-${login}-${mac_pid}" "$mac_pref"
mac_fb=$(printf '%s' "$mac" | sed -n 's/.*"cache_fallback":"\([^"]*\)".*/\1/p' | head -n1)
assert_eq "TP-CACHE-02 mac 1st fallback" "${HOME}/Library/Caches/cache-${app}-${mac_pid}" "$mac_fb"
mac_fb2=$(printf '%s' "$mac" | sed -n 's/.*"cache_fallback_2":"\([^"]*\)".*/\1/p' | head -n1)
assert_eq "TP-CACHE-02 mac 2nd fallback" "${HOME}/cache/cache-${app}-${mac_pid}" "$mac_fb2"
mac_eff=$(printf '%s' "$mac" | sed -n 's/.*"effective_storage":"\([^"]*\)".*/\1/p' | head -n1)
if [ -n "$mac_eff" ] && [ ! -d "$mac_eff" ]; then
    t_pass "TP-CACHE-02 mac cache leaf was removed on exit"
else
    t_fail "TP-CACHE-02 mac cache leaf still present: ${mac_eff:-empty}"
fi
hum_l=$(sh "$SAFE_RM" about 2>/dev/null)
used_line=$(printf '%s\n' "$hum_l" | sed -n 's/.*Cache folder used: //p' | head -n1)
pref_line=$(printf '%s\n' "$hum_l" | sed -n 's/.*Cache folder (preferred): //p' | head -n1)
assert_eq "TP-CACHE-02 used matches preferred when preferred works" "$pref_line" "$used_line"
assert_contains "TP-CACHE-02 linux about preferred path" "$hum_l" "/dev/shm/cache/cache-${app}-${login}-"
assert_contains "TP-CACHE-02 linux about 2nd path" "$hum_l" "/.cache/cache-${app}-"
hum_gb=$(sh "$SAFE_RM" --uname-s MINGW64_NT-10.0 about 2>/dev/null)
assert_contains "TP-CACHE-02 gitbash about 1st" "$hum_gb" "AppData/Local/Temp/cache-${app}-"
assert_not_contains "TP-CACHE-02 gitbash about omits 2nd" "$hum_gb" "Cache folder (2nd fallback)"
hum_mac=$(sh "$SAFE_RM" --uname-s Darwin about 2>/dev/null)
assert_contains "TP-CACHE-02 mac about 1st" "$hum_mac" "Library/Caches/cache-${app}-"
assert_contains "TP-CACHE-02 mac about 2nd path" "$hum_mac" "Cache folder (2nd fallback): ${HOME}/cache/cache-${app}-"
persist=$(printf '%s' "$json" | sed -n 's/.*"persistence_storage":"\([^"]*\)".*/\1/p' | head -n1)
assert_eq "TP-CACHE-02 persistence_storage path" "${HOME}/.local/${app}" "$persist"
if [ -n "$persist" ] && [ -d "$persist" ]; then
    t_pass "TP-CACHE-02 persistence storage directory exists"
else
    t_fail "TP-CACHE-02 persistence storage missing: ${persist:-empty}"
fi
case "$persist" in
    */.local/bin|*/.local/bin/)
        t_fail "TP-CACHE-02 persistence must not be USER_BIN: ${persist}"
        ;;
    *)
        t_pass "TP-CACHE-02 persistence is not the install bin directory"
        ;;
esac
j2=$(sh "$SAFE_RM" --json about 2>/dev/null)
p2=$(printf '%s' "$j2" | sed -n 's/.*"cache_preferred":"\([^"]*\)".*/\1/p' | head -n1)
p2="${p2##*-}"
if [ -n "$pid" ] && [ -n "$p2" ] && [ "$pid" != "$p2" ]; then
    t_pass "TP-CACHE-02 each process has its own cache leaf"
else
    t_fail "TP-CACHE-02 cache leaf pid reused (${pid:-empty} vs ${p2:-empty})"
fi

# TP-CACHE-03 scratch file names stay mktemp names inside the cache directory.
lib=$(mktemp /tmp/safe-rm-lib.XXXXXX) || exit 2
awk '
    /^app_main "\$@"$/ { print "# app_main stripped"; next }
    { print }
' "$SAFE_RM" > "$lib"
leaf=$(sh -c '. "$1"; util_mktemp tmp' sh "$lib" 2>/dev/null) || leaf=""
case "$leaf" in
    /dev/shm/cache/cache-${app}-${login}-[0-9]*/${app}.tmp.*)
        base=${leaf##*/}
        case "$base" in
            *.\$\$|${app}.\$\$)
                t_fail "TP-CACHE-03 scratch file uses a dollar name: ${base}"
                ;;
            *)
                t_pass "TP-CACHE-03 scratch file is an mktemp name under the cache leaf"
                ;;
        esac
        ;;
    *)
        t_fail "TP-CACHE-03 scratch file unexpected: ${leaf:-empty}"
        ;;
esac
if [ -n "$leaf" ] && [ -f "$leaf" ]; then
    scratch_rm -f -- "$leaf"
fi
dollars=$(printf '%s%s' '$' '$')
bad=$(sh -c '. "$1"; util_mktemp "$2"' sh "$lib" "x${dollars}y" 2>&1 >/dev/null) || true
assert_contains "TP-CACHE-03 refuses a dollar file name" "$bad" "refuse predictable"
fb=$(sh -c '. "$1"; SRM_MKTEMP_BIN= util_mktemp tmp' sh "$lib" 2>/dev/null) || fb=""
case "$fb" in
    /dev/shm/cache/cache-${app}-${login}-[0-9]*/${app}.tmp.*)
        base=${fb##*/}
        case "$base" in
            *'$$'*)
                t_fail "TP-CACHE-03 absent mktemp uses a dollar name: ${base}"
                ;;
            *)
                mode=$(stat -c '%a' "$fb" 2>/dev/null || echo "")
                if [ "$mode" = "600" ]; then
                    t_pass "TP-CACHE-03 absent mktemp writes a mode-0600 file under the cache leaf"
                else
                    t_fail "TP-CACHE-03 absent mktemp mode ${mode:-empty} for ${fb}"
                fi
                ;;
        esac
        ;;
    *)
        t_fail "TP-CACHE-03 absent mktemp unexpected: ${fb:-empty}"
        ;;
esac
if [ -n "$fb" ] && [ -f "$fb" ]; then
    scratch_rm -f -- "$fb"
fi
unset fb base mode
scratch_rm -f -- "$lib"

# TP-SRM-19 quiet still shows the refusal
out=$(sh "$SAFE_RM" --quiet --dry-run rm --dry-run /usr/bin 2>"$err")
ec=$?
assert_eq "TP-SRM-19 quiet exit" 1 "$ec"
assert_contains "TP-SRM-19 quiet still shows error" "$(cat "$err")" "[ERROR]"

}
