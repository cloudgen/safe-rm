# tests/test_srm_menu.sh — numbered menu, language, path board
# Sourced by tests/run_dry_run.sh. One subject: run_test_srm_menu.
# shellcheck shell=sh

run_test_srm_menu() {
ver=$(grep '^VERSION="' "$SAFE_RM" | head -n1 | cut -d'"' -f2)

# TP-CLI-EMPTY-01 / TP-CLI-17 / TP-CLI-SRM-01 front board
out=$(printf '9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-EMPTY-01 menu exit" 0 "$ec"
out_dbg=$(printf '9\n' | TTY=1 sh "$SAFE_RM" --debug 2>&1)
ec_dbg=$?
assert_eq "TP-CLI-EMPTY-01 --debug menu exit" 0 "$ec_dbg"
assert_contains "TP-CLI-EMPTY-01 --debug opens the menu" "$out_dbg" "remove-guard"
case "$out_dbg" in
    *"not installed yet"*) t_fail "TP-CLI-EMPTY-01 --debug offered install" ;;
    *) t_pass "TP-CLI-EMPTY-01 --debug does not offer install" ;;
esac
assert_contains "TP-CLI-EMPTY-01 names remove-guard" "$out" "remove-guard"
assert_contains "TP-CLI-EMPTY-01 names self-management" "$out" "self-management"
assert_contains "TP-CLI-EMPTY-01 exit row" "$out" "9. Exit"
assert_contains "TP-CLI-17 bold short" "$out" "$(printf '\033[1mremove-guard\033[0m')"
assert_contains "TP-CLI-17 italic explain" "$out" "$(printf '\033[3;37mcheck a path and remove it only when it is allowed\033[0m')"
assert_contains "TP-CLI-17 italic version" "$out" "$(printf '\033[3m%s\033[0m' "$ver")"
case "$out" in
    *"not installed yet"*) t_fail "TP-CLI-EMPTY-01 still offers install" ;;
    *) t_pass "TP-CLI-EMPTY-01 does not offer install" ;;
esac
case "$out" in
    *"11."*) t_fail "TP-CLI-SRM-01 front lists 11" ;;
    *) t_pass "TP-CLI-SRM-01 front omits 11" ;;
esac
case "$out" in
    *"82."*) t_fail "TP-CLI-SRM-01 front lists a lifecycle row" ;;
    *) t_pass "TP-CLI-SRM-01 front omits lifecycle rows" ;;
esac

out=$(printf '9\n' | TTY=1 sh "$SAFE_RM" --json menu 2>&1)
ec=$?
assert_eq "TP-CLI-17 menu --json on a TTY exit" 0 "$ec"
assert_contains "TP-CLI-17 menu --json still draws the list" "$out" "self-management"
case "$out" in
    *'"command":"help"'*) t_fail "TP-CLI-17 menu --json on a TTY is JSON help" ;;
    *) t_pass "TP-CLI-17 menu --json on a TTY is not JSON help" ;;
esac

# TP-CLI-19 bad pick reprints this layer
out=$(printf '3\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-19 bad pick exit" 0 "$ec"
assert_contains "TP-CLI-19 names the pick" "$out" "Not a menu choice '3'"
case "$out" in
    *"Unknown command"*) t_fail "TP-CLI-19 treated as unknown argv" ;;
    *) t_pass "TP-CLI-19 is not unknown argv" ;;
esac
n=$(printf '%s\n' "$out" | grep -c 'this CLI install, version, update, uninstall' || true)
assert_eq "TP-CLI-19 reprints the front board" "2" "$n"

# TP-CLI-21 finished 82 redisplays the front board
out=$(printf '8\n82\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-21 version leaf exit" 0 "$ec"
assert_contains "TP-CLI-21 version ran" "$out" "$ver"
n=$(printf '%s\n' "$out" | grep -c 'this CLI install, version, update, uninstall' || true)
assert_eq "TP-CLI-21 front board after the leaf" "2" "$n"

# TP-CLI-22 self-management rows; off-TTY menu is help
out=$(printf '8\n0\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-22 submenu exit" 0 "$ec"
assert_contains "TP-CLI-22 lists 87 self-install" "$out" "87."
assert_contains "TP-CLI-22 lists back" "$out" "0. Back"
case "$out" in
    *"81."*) t_fail "TP-CLI-22 printed reserved 81" ;;
    *) t_pass "TP-CLI-22 omits reserved 81" ;;
esac
out=$(sh "$SAFE_RM" menu </dev/null 2>&1)
ec=$?
assert_eq "TP-CLI-22 off-tty menu exit" 0 "$ec"
assert_contains "TP-CLI-22 off-tty menu is help" "$out" "Usage:"
case "$out" in
    *"82."*) t_fail "TP-CLI-22 off-tty menu drew 82" ;;
    *) t_pass "TP-CLI-22 off-tty menu does not draw 82" ;;
esac

# TP-CLI-24 menu language. HOME is under the suite scratch directory so the
# language leaf is not this login's file. No path is removed.
LANG_HOME="${SCRATCH}/langhome"
mkdir -p "$LANG_HOME"
_saved_lang_home=${HOME-}
export HOME="$LANG_HOME"
_lang_file="${LANG_HOME}/.local/safe-rm/language"

out=$(printf '9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-24 English front exit" 0 "$ec"
assert_contains "TP-CLI-24 front row 5" "$out" "5."
assert_contains "TP-CLI-24 language explain" "$out" "display language for this menu"
assert_contains "TP-CLI-24 English choice" "$out" "Choice: "
assert_contains "TP-CLI-24 English exit" "$out" "9. Exit"
out=$(sh "$SAFE_RM" help </dev/null 2>&1)
assert_contains "TP-CLI-24 English help Usage" "$out" "Usage:"
assert_contains "TP-CLI-24 help names 5 language" "$out" "5 language"
assert_contains "TP-CLI-24 help names 52" "$out" "52 Simplified Chinese"
assert_contains "TP-CLI-24 help names 60" "$out" "60 Japanese"

out=$(printf '5\n0\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-24 back exit" 0 "$ec"
assert_contains "TP-CLI-24 language row 51" "$out" "51."
assert_contains "TP-CLI-24 language row 63" "$out" "63."
assert_contains "TP-CLI-24 language back" "$out" "0. Back"
if [ -f "$_lang_file" ]; then
    t_fail "TP-CLI-24 back wrote the language file"
else
    t_pass "TP-CLI-24 back does not write the language file"
fi
case "$out" in
    *"50."*) t_fail "TP-CLI-24 printed reserved 50" ;;
    *) t_pass "TP-CLI-24 omits reserved 50" ;;
esac
case "$out" in
    *"64."*) t_fail "TP-CLI-24 printed reserved 64" ;;
    *) t_pass "TP-CLI-24 omits reserved 64" ;;
esac
case "$out" in
    *"69."*) t_fail "TP-CLI-24 printed reserved 69" ;;
    *) t_pass "TP-CLI-24 omits reserved 69" ;;
esac

out=$(printf '5\n50\n64\n69\n0\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-24 reserved exit" 0 "$ec"
assert_contains "TP-CLI-24 reserved 50" "$out" "Unknown menu choice '50'"
assert_contains "TP-CLI-24 reserved 64" "$out" "Unknown menu choice '64'"
assert_contains "TP-CLI-24 reserved 69" "$out" "Unknown menu choice '69'"
if [ -f "$_lang_file" ]; then
    t_fail "TP-CLI-24 reserved wrote the language file"
else
    t_pass "TP-CLI-24 reserved does not write the language file"
fi

out=$(printf '5\n52\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-24 pick 52 exit" 0 "$ec"
assert_contains "TP-CLI-24 pick 52 still shows English first" "$out" "remove-guard"
assert_contains "TP-CLI-24 pick 52 redraws Simplified Chinese" "$out" "删除防护"
assert_contains "TP-CLI-24 pick 52 saved" "$out" "菜单语言是简体中文"
_got=$(head -n 1 "$_lang_file" 2>/dev/null || true)
assert_eq "TP-CLI-24 pick 52 file" "zh-Hans" "$_got"
_mode=$(stat -c '%a' "$_lang_file" 2>/dev/null || stat -f '%OLp' "$_lang_file")
assert_eq "TP-CLI-24 language file mode" "600" "$_mode"

out=$(printf '9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
assert_contains "TP-CLI-24 later run is Simplified Chinese" "$out" "删除防护"
assert_not_contains "TP-CLI-24 later run drops English remove-guard" "$out" "remove-guard"

out=$(printf '删除防护\n0\n离开\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-24 translated category exit" 0 "$ec"
assert_contains "TP-CLI-24 translated remove opens 11" "$out" "11."
assert_contains "TP-CLI-24 translated back" "$out" "0. 返回"

printf 'nope\n' > "$_lang_file"
chmod 0600 "$_lang_file"
out=$(printf '9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
assert_contains "TP-CLI-24 unrecognized stays English" "$out" "remove-guard"
assert_not_contains "TP-CLI-24 unrecognized is not Chinese" "$out" "删除防护"
_got=$(head -n 1 "$_lang_file" 2>/dev/null || true)
assert_eq "TP-CLI-24 unrecognized line kept" "nope" "$_got"

printf 'zh-Hans\n' > "$_lang_file"
chmod 0600 "$_lang_file"
out=$(printf '9\n' | SRM_LANG=ja TTY=1 sh "$SAFE_RM" 2>&1)
assert_contains "TP-CLI-24 SRM_LANG Japanese" "$out" "削除ガード"
_got=$(head -n 1 "$_lang_file" 2>/dev/null || true)
assert_eq "TP-CLI-24 SRM_LANG does not rewrite" "zh-Hans" "$_got"
out=$(printf '9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
assert_contains "TP-CLI-24 next run follows the file" "$out" "删除防护"
assert_not_contains "TP-CLI-24 next run drops the override" "$out" "削除ガード"

while IFS='|' read -r _n _code _saved _short; do
    [ -n "${_n}" ] || continue
    out=$(printf '5\n%s\n9\n' "${_n}" | TTY=1 sh "$SAFE_RM" 2>&1)
    ec=$?
    assert_eq "TP-CLI-24 row ${_n} exit" 0 "$ec"
    assert_contains "TP-CLI-24 row ${_n} saved" "$out" "${_saved}"
    assert_contains "TP-CLI-24 row ${_n} redraw" "$out" "${_short}"
    _got=$(head -n 1 "$_lang_file" 2>/dev/null || true)
    assert_eq "TP-CLI-24 row ${_n} file" "${_code}" "$_got"
done <<'EOF'
51|en|Menu language is English|remove-guard
52|zh-Hans|菜单语言是简体中文|删除防护
53|zh-Hant|選單語言是繁體中文|刪除防護
54|es|El idioma del menú es español|guarda
55|ar|لغة القائمة هي العربية|حماية-الحذف
56|fr|La langue du menu est le français|garde
57|pt|O idioma do menu é português|guarda
58|ru|Язык меню — русский|защита
59|de|Die Menüsprache ist Deutsch|Schutz
60|ja|メニューの言語は日本語|削除ガード
61|ko|메뉴 언어는 한국어|삭제-가드
62|nl|De menutaal is Nederlands|bewaking
63|el|Η γλώσσα του μενού είναι ελληνικά|φρουρά
EOF

out=$(printf '5\nenglish\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
_got=$(head -n 1 "$_lang_file" 2>/dev/null || true)
assert_eq "TP-CLI-24 alias english" "en" "$_got"
assert_contains "TP-CLI-24 alias english saved" "$out" "Menu language is English"
out=$(printf '5\n简体中文\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
_got=$(head -n 1 "$_lang_file" 2>/dev/null || true)
assert_eq "TP-CLI-24 alias simplified short name" "zh-Hans" "$_got"
out=$(printf '5\n日本語\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
_got=$(head -n 1 "$_lang_file" 2>/dev/null || true)
assert_eq "TP-CLI-24 alias Japanese short name" "ja" "$_got"

out=$(SRM_LANG=ja sh "$SAFE_RM" help </dev/null 2>&1)
assert_contains "TP-CLI-24 Japanese help heading" "$out" "使い方:"
assert_not_contains "TP-CLI-24 Japanese help is not Usage" "$out" "Usage:"
out=$(SRM_LANG=ko sh "$SAFE_RM" help </dev/null 2>&1)
assert_contains "TP-CLI-24 Korean help heading" "$out" "사용법:"
out=$(SRM_LANG=ja sh "$SAFE_RM" about </dev/null 2>&1)
assert_contains "TP-CLI-24 Japanese about title" "$out" "概要 / 診断"
assert_contains "TP-CLI-24 Japanese cache label" "$out" "使用中のキャッシュフォルダ:"
out=$(SRM_LANG=ko sh "$SAFE_RM" about </dev/null 2>&1)
assert_contains "TP-CLI-24 Korean about title" "$out" "개요 / 진단"
assert_contains "TP-CLI-24 Korean cache label" "$out" "사용 중인 캐시 폴더:"
out=$(sh "$SAFE_RM" --json about </dev/null 2>&1)
assert_contains "TP-CLI-24 JSON about stays English" "$out" '"cache_used"'
assert_contains "TP-CLI-24 JSON about remove_guard stays English" "$out" '"remove_guard":"on"'
assert_contains "TP-CLI-24 JSON about dry_run_switch stays English" "$out" '"dry_run_switch":"--dry-run"'
case "$out" in
    *'概要'*) t_fail "TP-CLI-24 JSON about followed the menu language" ;;
    *) t_pass "TP-CLI-24 JSON about does not follow the menu language" ;;
esac

out=$(sh "$SAFE_RM" language </dev/null 2>&1)
ec=$?
assert_eq "TP-CLI-24 language is not a verb" 1 "$ec"
assert_contains "TP-CLI-24 language verb refused" "$out" "Unknown command or flag: language"

if [ -n "${_saved_lang_home}" ]; then
    export HOME="${_saved_lang_home}"
else
    unset HOME
fi
unset _saved_lang_home _lang_file _got _mode _n _code _saved _short

# TP-CLI-SRM-01 rm lives under 1 as 11
out=$(printf '1\n0\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-SRM-01 remove-guard exit" 0 "$ec"
assert_contains "TP-CLI-SRM-01 lists 11 rm" "$out" "11."
assert_contains "TP-CLI-SRM-01 remove-guard back" "$out" "0. Back"

# TP-CLI-SRM-02 path board. Choices are Back, an empty custom path, or a
# bad number. No folder is chosen, so the remover is not called.
PICK="${SCRATCH}/pick"
EMPTY="${SCRATCH}/nofolders"
mkdir -p "${PICK}/alpha" "${PICK}/beta" "${PICK}/leaf one" "${PICK}/.hidden" "${EMPTY}"
printf 'x\n' > "${PICK}/note.txt"
printf 'x\n' > "${EMPTY}/note.txt"
_b_alpha=$(printf '\033[1malpha\033[0m')
_b_beta=$(printf '\033[1mbeta\033[0m')
_b_leaf=$(printf '\033[1mleaf one\033[0m')
_b_custom=$(printf '\033[1mcustom-path\033[0m')

out=$(cd "$PICK" && printf '1\n11\n0\n0\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-SRM-02 list exit" 0 "$ec"
assert_contains "TP-CLI-SRM-02 current path" "$out" "Current path: ${PICK}"
assert_contains "TP-CLI-SRM-02 alpha is 1" "$out" "1. ${_b_alpha}"
assert_contains "TP-CLI-SRM-02 beta is 2" "$out" "2. ${_b_beta}"
assert_contains "TP-CLI-SRM-02 spaced name is 3" "$out" "3. ${_b_leaf}"
assert_contains "TP-CLI-SRM-02 shows the spaced path" "$out" "${PICK}/leaf one"
assert_contains "TP-CLI-SRM-02 custom-path is 4" "$out" "4. ${_b_custom}"
assert_contains "TP-CLI-SRM-02 custom explain" "$out" "type a path"
assert_contains "TP-CLI-SRM-02 path back" "$out" "0. Back"
n=$(printf '%s\n' "$out" | grep -c 'check each path and remove only when every path is allowed' || true)
assert_eq "TP-CLI-SRM-02 back returns to remove-guard" "2" "$n"
case "$out" in
    *note.txt*) t_fail "TP-CLI-SRM-02 listed a file" ;;
    *) t_pass "TP-CLI-SRM-02 omits files" ;;
esac
case "$out" in
    *".hidden"*) t_fail "TP-CLI-SRM-02 listed a dotfolder" ;;
    *) t_pass "TP-CLI-SRM-02 omits dotfolders" ;;
esac
if [ -d "${PICK}/alpha" ] && [ -d "${PICK}/beta" ] && [ -d "${PICK}/leaf one" ]; then
    t_pass "TP-CLI-SRM-02 folders still present"
else
    t_fail "TP-CLI-SRM-02 a folder was removed"
fi

out=$(cd "$PICK" && printf '1\n11\n4\n\n0\n0\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-SRM-02 empty custom exit" 0 "$ec"
assert_contains "TP-CLI-SRM-02 custom asks Path" "$out" "Path: "
assert_contains "TP-CLI-SRM-02 empty path error" "$out" "No path was given"
n=$(printf '%s\n' "$out" | grep -c 'Current path:' || true)
assert_eq "TP-CLI-SRM-02 empty path reprints the path board" "2" "$n"
if [ -d "${PICK}/alpha" ]; then
    t_pass "TP-CLI-SRM-02 empty path removed nothing"
else
    t_fail "TP-CLI-SRM-02 empty path removed a folder"
fi

out=$(cd "$PICK" && printf '1\n11\n99\n0\n0\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-SRM-02 bad pick exit" 0 "$ec"
assert_contains "TP-CLI-SRM-02 bad pick names 99" "$out" "Not a menu choice '99'"
n=$(printf '%s\n' "$out" | grep -c 'Current path:' || true)
assert_eq "TP-CLI-SRM-02 bad pick reprints the path board" "2" "$n"

out=$(cd "$EMPTY" && printf '1\n11\n0\n0\n9\n' | TTY=1 sh "$SAFE_RM" 2>&1)
ec=$?
assert_eq "TP-CLI-SRM-02 no-folder exit" 0 "$ec"
assert_contains "TP-CLI-SRM-02 no-folder custom is 1" "$out" "1. ${_b_custom}"
case "$out" in
    *"2. "*) t_fail "TP-CLI-SRM-02 no-folder listed a second row" ;;
    *) t_pass "TP-CLI-SRM-02 no-folder has no second folder row" ;;
esac
unset _b_alpha _b_beta _b_leaf _b_custom
}
