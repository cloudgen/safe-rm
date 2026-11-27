# tests/test_srm_paths.sh — refusals, home folder, dot operands, mixed command
# Sourced by tests/run_dry_run.sh. One subject: run_test_srm_paths.
# shellcheck shell=sh

run_test_srm_paths() {
srm_need_leaf
# TP-SRM-06 missing path outside home: allowed verdict, still absent
missing="/tmp/safe-rm-no-such-file-dry"
if [ -e "$missing" ]; then
    t_fail "TP-SRM-06 fixture unexpectedly exists"
else
    out=$(srm "$missing" 2>"$err")
    ec=$?
    assert_eq "TP-SRM-06 missing exit" 0 "$ec"
    assert_contains "TP-SRM-06 does not exist" "$out" "does not exist"
    assert_contains "TP-SRM-06 would be allowed" "$out" "would be allowed"
    if [ -e "$missing" ]; then
        t_fail "TP-SRM-06 created the missing path"
    else
        t_pass "TP-SRM-06 still absent"
    fi
fi

# TP-SRM-07 login home refused and still present
out=$(srm "$HOME" 2>"$err")
ec=$?
assert_eq "TP-SRM-07 home exit" 1 "$ec"
assert_contains "TP-SRM-07 refuses home" "$(cat "$err")" "Refusing to remove"
assert_contains "TP-SRM-07 says STOP" "$(cat "$err")" "STOP"
if [ -d "$HOME" ]; then
    t_pass "TP-SRM-07 login home still exists"
else
    t_fail "TP-SRM-07 login home missing"
fi
out=$(srm "$HOME/." 2>"$err")
ec=$?
assert_eq "TP-SRM-07 home/. exit" 1 "$ec"
assert_contains "TP-SRM-07 home/. refused" "$(cat "$err")" "Refusing to remove"
out=$(srm "$HOME/.." 2>"$err")
ec=$?
assert_eq "TP-SRM-07 home/.. exit" 1 "$ec"
assert_contains "TP-SRM-07 home/.. refused" "$(cat "$err")" "Refusing to remove"

# TP-SRM-08 literal tokens
for token in '$HOME' '${HOME}' '~'; do
    out=$(srm "$token" 2>"$err")
    ec=$?
    assert_eq "TP-SRM-08 exit for $token" 1 "$ec"
    assert_contains "TP-SRM-08 refuses $token" "$(cat "$err")" "Refusing to remove"
done

# TP-SRM-09 /home and a non-existent user directory
out=$(srm /home 2>"$err")
ec=$?
assert_eq "TP-SRM-09 /home exit" 1 "$ec"
assert_contains "TP-SRM-09 /home refused" "$(cat "$err")" "Refusing to remove"
fake="/home/safe-rm-no-such-user"
existed=0
[ -e "$fake" ] && existed=1
out=$(srm "$fake" 2>"$err")
ec=$?
assert_eq "TP-SRM-09 fake user home exit" 1 "$ec"
assert_contains "TP-SRM-09 fake user home refused" "$(cat "$err")" "Refusing to remove"
assert_not_contains "TP-SRM-09 fake user home is not a passwd search" "$(cat "$err")" "/etc/passwd"
if [ "$existed" -eq 0 ] && [ -e "$fake" ]; then
    t_fail "TP-SRM-09 created $fake"
else
    t_pass "TP-SRM-09 fake user path not created"
fi

# TP-SRM-10 /usr/bin tree
out=$(srm /usr/bin 2>"$err")
ec=$?
assert_eq "TP-SRM-10 /usr/bin exit" 1 "$ec"
assert_contains "TP-SRM-10 /usr/bin refused" "$(cat "$err")" "/usr/bin"
if [ -d /usr/bin ]; then
    t_pass "TP-SRM-10 /usr/bin still exists"
else
    t_fail "TP-SRM-10 /usr/bin missing"
fi
out=$(srm /usr/bin/sh 2>"$err")
ec=$?
assert_eq "TP-SRM-10 /usr/bin/sh exit" 1 "$ec"
if [ -e /usr/bin/sh ] || [ -L /usr/bin/sh ]; then
    t_pass "TP-SRM-10 /usr/bin/sh still exists"
else
    t_fail "TP-SRM-10 /usr/bin/sh missing"
fi

# TP-SRM-11 filesystem root
out=$(srm / 2>"$err")
ec=$?
assert_eq "TP-SRM-11 / exit" 1 "$ec"
assert_contains "TP-SRM-11 root refused" "$(cat "$err")" "Refusing to remove"
if [ -d / ]; then
    t_pass "TP-SRM-11 / still exists"
else
    t_fail "TP-SRM-11 / missing"
fi

# TP-SRM-12 a folder inside the login home is allowed and remains
inside="$REPO_ROOT"
out=$(srm "$inside" 2>"$err")
ec=$?
assert_eq "TP-SRM-12 inside-home exit" 0 "$ec"
assert_contains "TP-SRM-12 inside-home allowed" "$out" "Removal is allowed"
assert_contains "TP-SRM-12 inside-home nothing removed" "$out" "Nothing was removed"
if [ -d "$inside" ]; then
    t_pass "TP-SRM-12 project directory still exists"
else
    t_fail "TP-SRM-12 project directory missing"
fi
cache="${HOME}/.cache"
cache_existed=0
[ -e "$cache" ] && cache_existed=1
out=$(srm "$cache" 2>"$err")
ec=$?
assert_eq "TP-SRM-12 cache exit" 0 "$ec"
if [ "$cache_existed" -eq 1 ]; then
    assert_contains "TP-SRM-12 cache allowed" "$out" "Removal is allowed"
    if [ -e "$cache" ]; then
        t_pass "TP-SRM-12 cache still exists"
    else
        t_fail "TP-SRM-12 cache was removed"
    fi
else
    assert_contains "TP-SRM-12 cache would be allowed" "$out" "would be allowed"
    if [ -e "$cache" ]; then
        t_fail "TP-SRM-12 cache was created"
    else
        t_pass "TP-SRM-12 cache still absent"
    fi
fi
out=$(srm '${HOME}/.cache' 2>"$err")
ec=$?
assert_eq "TP-SRM-12 literal cache exit" 0 "$ec"
assert_contains "TP-SRM-12 literal cache allowed" "$out" "allowed"

# TP-SRM-37 '.' and '..' are refused when the directory itself would be allowed.
# A '..' in the middle stays the resolved directory. A name that starts with
# '-' is a path after '--'. Nothing here is removed.
out=$(cd "$SCRATCH/leaf" && sh "$SAFE_RM" --dry-run rm --dry-run . 2>"$err")
ec=$?
assert_eq "TP-SRM-37 dot exit" 1 "$ec"
assert_contains "TP-SRM-37 dot refused" "$(cat "$err")" "'.' or '..'"
assert_contains "TP-SRM-37 dot STOP" "$(cat "$err")" "STOP"
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-37 dot left the file"
else
    t_fail "TP-SRM-37 dot removed the file"
fi
out=$(cd "$SCRATCH/leaf" && sh "$SAFE_RM" --dry-run rm --dry-run .. 2>"$err")
ec=$?
assert_eq "TP-SRM-37 dotdot exit" 1 "$ec"
assert_contains "TP-SRM-37 dotdot refused" "$(cat "$err")" "Refusing to remove"
if [ -d "$SCRATCH/leaf" ]; then
    t_pass "TP-SRM-37 dotdot left the directory"
else
    t_fail "TP-SRM-37 dotdot removed the directory"
fi
out=$(cd "$SCRATCH/leaf" && sh "$SAFE_RM" --dry-run rm --dry-run ./ 2>"$err")
ec=$?
assert_eq "TP-SRM-37 dot slash exit" 1 "$ec"
out=$(cd "$SCRATCH/leaf" && sh "$SAFE_RM" --dry-run rm --dry-run ./file 2>"$err")
ec=$?
assert_eq "TP-SRM-37 ./file exit" 0 "$ec"
assert_contains "TP-SRM-37 ./file allowed" "$out" "Removal is allowed"
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-37 ./file still exists"
else
    t_fail "TP-SRM-37 ./file was removed"
fi
out=$(srm "$SCRATCH/leaf/../leaf" 2>"$err")
ec=$?
assert_eq "TP-SRM-37 middle dotdot exit" 0 "$ec"
assert_contains "TP-SRM-37 middle dotdot allowed" "$out" "Removal is allowed"
if [ -d "$SCRATCH/leaf" ]; then
    t_pass "TP-SRM-37 middle dotdot left the directory"
else
    t_fail "TP-SRM-37 middle dotdot removed the directory"
fi
out=$(srm "$SCRATCH/leaf/.." 2>"$err")
ec=$?
assert_eq "TP-SRM-37 final dotdot exit" 1 "$ec"
assert_contains "TP-SRM-37 final dotdot refused" "$(cat "$err")" "'.' or '..'"
out=$(srm "$SCRATCH/leaf" . 2>"$err")
ec=$?
assert_eq "TP-SRM-37 mixed dot exit" 1 "$ec"
assert_contains "TP-SRM-37 mixed dot nothing removed" "$(cat "$err")" "Nothing was removed"
if [ -d "$SCRATCH/leaf" ]; then
    t_pass "TP-SRM-37 mixed dot left the allowed directory"
else
    t_fail "TP-SRM-37 mixed dot removed the allowed directory"
fi
json=$(cd "$SCRATCH/leaf" && sh "$SAFE_RM" --json --dry-run rm --dry-run . 2>"$err")
ec=$?
assert_eq "TP-SRM-37 json dot exit" 1 "$ec"
assert_contains "TP-SRM-37 json class" "$json" '"class":"DENY-DOT"'
assert_contains "TP-SRM-37 json verdict" "$json" '"verdict":"refuse"'
printf 'dash\n' > "$SCRATCH/-rf"
out=$(cd "$SCRATCH" && sh "$SAFE_RM" rm --dry-run -- -rf 2>"$err")
ec=$?
assert_eq "TP-SRM-37 hyphen path exit" 0 "$ec"
assert_contains "TP-SRM-37 hyphen path allowed" "$out" "Removal is allowed"
if [ -f "$SCRATCH/-rf" ]; then
    t_pass "TP-SRM-37 hyphen file still exists"
else
    t_fail "TP-SRM-37 hyphen file was removed"
fi
out=$(cd "$SCRATCH" && sh "$SAFE_RM" rm --dry-run -rf 2>"$err")
ec=$?
assert_eq "TP-SRM-37 bare -rf is a switch" 1 "$ec"
assert_contains "TP-SRM-37 bare -rf no path" "$(cat "$err")" "No path was given"
if [ -f "$SCRATCH/-rf" ]; then
    t_pass "TP-SRM-37 bare -rf left the file"
else
    t_fail "TP-SRM-37 bare -rf removed the file"
fi
help=$(sh "$SAFE_RM" help 2>/dev/null)
assert_contains "TP-SRM-37 help names --" "$help" "A name that starts with - is a path after --"
assert_contains "TP-SRM-37 help names dot" "$help" "'.' and '..' are refused"

# TP-SRM-20 an account home outside the remaining list is not refused
# because it appears in /etc/passwd. Dry-run only. The path is not created
# or removed. Homes under /home, the login home, and system directories
# stay on the list for those other reasons.
other=$(awk -F: -v h="$HOME" '
    $1 ~ /^#/ { next }
    $6 !~ /^\// { next }
    $6 == "/" || $6 == "/home" || $6 == h { next }
    index($6, "/home/") == 1 { next }
    index(h "/", $6 "/") == 1 { next }
    $6 == "/usr" || $6 == "/bin" || $6 == "/sbin" || $6 == "/etc" || $6 == "/var" || $6 == "/boot" || $6 == "/root" || $6 == "/lib" || $6 == "/lib64" || $6 == "/opt" || $6 == "/dev" || $6 == "/proc" || $6 == "/sys" { next }
    $6 == "/usr/bin" || index($6, "/usr/bin/") == 1 { next }
    { print $6; exit }
' /etc/passwd)
if [ -z "$other" ]; then
    t_fail "TP-SRM-20 no account home outside the remaining list"
else
    other_existed=0
    [ -e "$other" ] && other_existed=1
    out=$(srm "$other" 2>"$err")
    ec=$?
    assert_eq "TP-SRM-20 other home exit" 0 "$ec"
    assert_contains "TP-SRM-20 other home allowed" "$out" "allowed"
    assert_not_contains "TP-SRM-20 other home does not name passwd" "$(cat "$err")" "/etc/passwd"
    json=$(srm_json "$other" 2>"$err")
    assert_contains "TP-SRM-20 json class" "$json" '"class":"ALLOW"'
    assert_not_contains "TP-SRM-20 json is not an account-home class" "$json" "DENY-ACCOUNT-HOME"
    if [ "$other_existed" -eq 1 ]; then
        if [ -e "$other" ]; then
            t_pass "TP-SRM-20 other home still exists"
        else
            t_fail "TP-SRM-20 other home was removed"
        fi
    else
        if [ -e "$other" ]; then
            t_fail "TP-SRM-20 other home was created"
        else
            t_pass "TP-SRM-20 other home still absent"
        fi
    fi
fi

# TP-SRM-13 one allowed path plus one refused path removes nothing
out=$(srm "$SCRATCH/leaf" /usr/bin 2>"$err")
ec=$?
assert_eq "TP-SRM-13 mixed exit" 1 "$ec"
assert_contains "TP-SRM-13 mixed refuses" "$(cat "$err")" "Nothing was removed"
if [ -f "$SCRATCH/leaf/file" ]; then
    t_pass "TP-SRM-13 allowed path still exists"
else
    t_fail "TP-SRM-13 allowed path was removed"
fi
}
