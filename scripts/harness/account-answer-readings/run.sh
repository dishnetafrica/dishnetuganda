#!/usr/bin/env bash
#
# run.sh — the harness for scripts/account-answer-readings.{sh,php} (Part AC's blocking readings, root docs/82 §AC.14),
# as root, from any folder. It leaves nothing behind. Run it ALONE: never beside a release suite pass or a rehearsal.
#
# A sandbox install: the INSTALLED plugin tree (git archive 3767406), its ucrm.json, a data folder with kyc_config.json,
# webhook_log.json and a WAL-mode book built with the plugin's own migrations by build.php (fictitious records; planted
# PLANT_* strings and 700 000 3xx numbers that must never be printed), a fake uCRM (ucrm.php under php -S) that logs
# every request, and a fake `docker` that runs `exec -u UID:GID -e K=V` through setpriv as uid 1000 and logs its
# arguments. Scenarios:
#   S1  --owes 48901 --credit 48902: each reading's expected lines; privacy; read-only (the plugin tree and the book
#       unchanged, -wal and -shm aside); uCRM asked GET only, on the reader's paths, with the plugin's key, as often as
#       the reader says; the reader run as uid 1000; the log mode 600 in a folder of 700, and the same as the terminal
#   S2  --owes 48904 alone   S3 signpos   S4 map16   S5 newestfirst   S6 susp3   S7 nofilter   S8 owesnone (exit 3)
#   S9  settings + feeline   S10 clients500   S11 uCRM down   S12 a book with none of the tables
#   S13 wrong arguments: refused, no log, docker never asked   S14 a root-owned book: refused   S15 the mask and stderr
# N-AC18, F-AC1's check, with --f-ac1 (it runs alone: no other reading, and uCRM asked for clients only):
#   F1  the default install: each of its five parts as expected; read-only; the log named for --f-ac1
#   F2–F13 one switch or line each (the settings and the book variants of build.php): the registry in effect with the
#       account row's ai off, or paused; South Sudan; ai_enabled off; no instance, the legacy key, a shared instance;
#       shopbot_ai_url; no provider key; the store row's switches on; F12 the privacy case (names, instances, numbers,
#       tokens and bodies planted on extra lines); no store row
#   F14–F17 the sign: a zero balance, a mixed sign, list rows without accountOutstanding, the single record disagreeing
#   F18 a genuine zero on the accounts line, beside a control that is not zero
#   F19–F24 (round 1) the older path's two readers by the store row's key and provider and the accounts switch; a shared
#       number the registry refuses; owing list rows with no balance; a client owing exactly 0.01
#   I1–I7 an empty or unreadable source is INCONCLUSIVE or NOT READ, never zero: no traffic since 5 Dec (a busy website
#       chat beside it), an empty client list, nobody owing, a store row that is not JSON, uCRM down, a book with no
#       tables, a settings file unreadable; and (round 1) I8 balances that show no direction, I9 a registry whose trail
#       cannot be read, I10 a book that cannot be opened
#   G1  (round 1) the error-log redirect refused, forced in a copy: routing() not called, nothing read as in effect
#   (round 2) G2 the redirect pointed at a file the reader cannot open, forced in a copy; S16 an --owes client whose
#       balance reads 0; F25 owing clients with no balance beside an AGREES; F26 a message of 4 Dec and older history
#       stored since 5 Dec; I11 single records with no balance; I12 a client whose own read fails; I13 a build with no
#       channel registry (ChannelRegistry.php held out of the tree)
#   (round 3) F27 the assistant's other two switches and the settings' provider, the older path answering by
#       wa_auto_reply_enabled alone; F28 a balance under uCRM's key balance; I14 a feed record the reader cannot read;
#       I15 a book with no events table; G3 the line ids that cannot be marked as said (forced in a copy); G4 the open
#       probe alone refusing (forced in a copy); G5 the redirect removed in a copy, the marked ids alone keeping the id out;
#       G6 the ids not marked in a copy, the redirect alone keeping it out
#   (round 4) F29 the accounts switch on and its feed off; I16 no feed record (nothing wrote one); F30 list rows with
#       no accountCredit; F31 a balance that fits neither relation; F32 a store table with no row id 0
#   (round 5) G7 a line created between the two reads of the table, by a second connection of the reader's own
#       process (forced in a copy, the redirect removed as in G5): the one snapshot keeps it from routing()
# then weakened copies, each of which must reach its last line and be caught: of the reader (R1–R11, and N-AC18's
# R12–R66, R45 being N-AC1's) and of the wrapper (X1–X9). The sandbox's plugin tree belongs to uid 1000, the reader's user, so a write
# would show in S1 and F1. Every timestamp N-AC18 counts is fixed (build.php's docblock says which are relative, and why).
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRCREPO="$(cd "$HERE/../../.." && pwd)"
COMMIT=3767406
PLUGIN=dishnet-hybrid-sudan
WRAP="$SRCREPO/scripts/account-answer-readings.sh"; READ="$SRCREPO/scripts/account-answer-readings.php"
[ "$(id -u)" = 0 ] || { echo "run as root (it drops to uid 1000 for the container's user)"; exit 2; }
for c in setpriv curl php python3 git; do command -v "$c" >/dev/null || { echo "$c is needed"; exit 2; }; done
git -C "$SRCREPO" cat-file -e "$COMMIT^{commit}" 2>/dev/null || { echo "this checkout lacks $COMMIT"; exit 2; }

SB="$(mktemp -d /tmp/aard-XXXXXX)"; chmod 755 "$SB"
UPID=""
cleanup() { [ -n "$UPID" ] && kill "$UPID" 2>/dev/null; wait 2>/dev/null; rm -rf "${SB:?}"; }
trap cleanup EXIT
PASS=0; FAIL=0
ok()    { PASS=$((PASS + 1)); echo "  ok   $1"; }
bad()   { FAIL=$((FAIL + 1)); echo "  FAIL $1"; [ -n "${2:-}" ] && printf '%s\n' "$2" | sed 's/^/       /' | head -30; return 0; }
check() { if [ "$1" = "$2" ]; then ok "$3"; else bad "$3" "got [$1], wanted [$2]"; fi; }
has()   { if grep -qF -- "$2" <<< "$OUT"; then ok "$1: $2"; else bad "$1: $2" "not found"; fi; }
hasre() { if grep -qE -- "$2" <<< "$OUT"; then ok "$1: /$2/"; else bad "$1: /$2/" "not found"; fi; }

# ── the sandbox ──
mkdir -p "$SB/plugins" "$SB/bin" "$SB/logs" "$SB/ucrm-state"
git -C "$SRCREPO" archive "$COMMIT" "$PLUGIN" | tar -x -C "$SB/plugins" || { echo "archive failed"; exit 2; }
chown -R 1000:1000 "$SB/plugins"
P="$SB/plugins/$PLUGIN"; D="$SB/plugins/.$PLUGIN-data"
PORT=$(( 20000 + RANDOM % 20000 ))
: > "$SB/ucrm.log"; chmod 666 "$SB/ucrm.log"
start_ucrm() { UCRM_LOG="$SB/ucrm.log" UCRM_STATE="$SB/ucrm-state" php -S "127.0.0.1:$PORT" "$HERE/ucrm.php" >/dev/null 2>&1 & UPID=$!
               for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/api/v2.1/products" && break; sleep 0.1; done; : > "$SB/ucrm.log"; }
stop_ucrm() { [ -n "$UPID" ] && { kill "$UPID" 2>/dev/null; wait "$UPID" 2>/dev/null; }; UPID=""; }
build() { php -d log_errors=0 "$HERE/build.php" "$P" "$D" "http://127.0.0.1:$PORT" "$@" >/dev/null || { echo "build.php failed"; exit 2; }
          chown -R 1000:1000 "$D"; }
state() { rm -f "$SB/ucrm-state/"*; local f; for f in "$@"; do : > "$SB/ucrm-state/$f"; done; }
cat > "$SB/bin/docker" <<SH
#!/usr/bin/env bash
printf '%s\n' "\$*" >> "$SB/docker.log"
[ "\$1" = exec ] || { echo "fake docker: only exec" >&2; exit 1; }; shift
user=""; envs=(); while :; do case "\$1" in -u) user="\$2"; shift 2 ;; -e) envs+=("\$2"); shift 2 ;; -i) shift ;; *) break ;; esac; done
[ "\$1" = ucrm ] || { echo "Error: No such container: \$1" >&2; exit 1; }; shift
E=(env -i PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin HOME=/tmp "\${envs[@]}")
if [ -n "\$user" ]; then exec setpriv --reuid="\${user%%:*}" --regid="\${user##*:}" --clear-groups "\${E[@]}" "\$@"; else exec "\${E[@]}" "\$@"; fi
SH
chmod 755 "$SB/bin/docker"

# ── the helpers ──
snap() { (cd "$SB/plugins" && find . -type f ! -name 'plugin.sqlite3-wal' ! -name 'plugin.sqlite3-shm' -print0 | sort -z | xargs -0 sha256sum); }
run_wrap() {  # $1 = the wrapper (it reads the reader beside it); the rest = its arguments
  local w="$1"; shift; rm -f "$SB/logs/"account-answer-readings-*.log; : > "$SB/docker.log"; : > "$SB/ucrm.log"
  OUT="$(PATH="$SB/bin:$PATH" IN_CONTAINER="$P" DNB_SALES_LOG_DIR="$SB/logs" bash "$w" "$@" 2>&1 </dev/null)"; RC=$?
  LOGF="$(ls "$SB/logs/"account-answer-readings-*.log 2>/dev/null | head -1)"; LOGT="$( [ -n "$LOGF" ] && cat "$LOGF")"
}
ended() { grep -qF '== done' <<< "$OUT" && grep -qF '== exit ' <<< "$OUT"; }
leaks() {  # $1 = text: every planted string, fictitious number, amount, id or address it holds (the cat line excluded)
  local t; t="$(grep -v '^The log: ' <<< "$1")"; local leaked="" s
  for s in $(grep -ohE 'PLANT_[A-Za-z0-9_]+' "$HERE/build.php" "$HERE/ucrm.php" | sort -u); do grep -qF "$s" <<< "$t" && leaked="$leaked $s"; done
  for s in '700 000 3' 0700000 127.0.0.1 "$PORT" 2235542 5017771 3117771 1117771 2117771 4117771 3291177 2549117 4370361 '<digits>'; do
    grep -qF -- "$s" <<< "$t" && leaked="$leaked $s"; done
  grep -qE '(^|[^0-9])(489|482|610|630|700|799)[0-9]{2}([^0-9]|$)' <<< "$t" && leaked="$leaked an-id"
  printf '%s' "${leaked:- none}"
}
privacy() { check "$(leaks "$OUT")" " none" "$1: nothing planted, no number, no amount, no id, no address"; }
ALLOWED='^GET /api/v2\.1/(clients|clients/[0-9]+|clients/services|invoices|payments|products|billing|suspend|options)(\?[^ ]*)? key=PLANT_APPKEY_x9$'
COPIES="$(cat <<'PY'
import sys
C = {
 'R1': ('php', [("$neg = ($a1[MINUS] ?? 0) + ($a2['+'] ?? 0); $pos = ($a1['+'] ?? 0) + ($a2[MINUS] ?? 0);",
                 "$pos = ($a1[MINUS] ?? 0) + ($a2['+'] ?? 0); $neg = ($a1['+'] ?? 0) + ($a2[MINUS] ?? 0);")]),
 'R2': ('php', [("if (!preg_match(self::PATHS, $path)) {", "if (!preg_match('#.#', $path)) {"),
                ("    [$prods, $note, $p] = pages($crm, 'products', 200, 50);", "    $crm->get('clients/48901/notes'); [$prods, $note, $p] = pages($crm, 'products', 200, 50);")]),
 'R3': ('php', [("return !empty($ct['phone']) ? (string)$ct['phone'] : (string)$ct['phones'][0]['number'];", "return (string)($ct['phone'] ?? '');")]),
 'R4': ('php', [("if (CustomerIdentity::same($raw, $phone)) $out[$cid][$where] = true;", "$out[$cid][$where] = true;")]),
 'R5': ('php', [("if ($statuses !== null && ($st === null || !in_array($st, $statuses, true))) continue;", "")]),
 'R6': ('php', [("($x === max($t) ? 'newest' : ($x === min($t) ? 'oldest' : 'neither'))", "($x === min($t) ? 'newest' : ($x === max($t) ? 'oldest' : 'neither'))")]),
 'R7': ('php', [("            if (isset($seen[$k])) continue;\n", "            continue;\n")]),
 'R8': ('php', [(" AND m.created_at >= datetime('now', '-90 days')", "")]),
 'R9': ('php', [("'SELECT client_id, state FROM sl_suspension_state'", "'SELECT client_id, original_pass_24 AS state FROM sl_suspension_state'")]),
 'R10': ('php', [("$types[] = $k . ' ' . typeOf($v);", "$types[] = $k . ' ' . json_encode($v);")]),
 'R11': ('php', [("exit($missed > 0 || $partial > 0 || $inconclusive > 0 ||", "exit($missed > 0 || $partial > 0 ||")]),
 # N-AC18 (F-AC1's check): one or more per part
 'R12': ('php', [("$enabled = ChannelRegistry::enabled($config, $data);", "$enabled = $flag;")]),
 'R13': ('php', [("$label = fac1Id($id);", "$label = (string)$r['display_name'];")]),
 'R14': ('php', [("const FAC1_SINCE = '2026-12-05 00:00:00';", "const FAC1_SINCE = '2000-01-01 00:00:00';")]),
 'R15': ('php', [("if ($all === 0) {", "if (false) {")]),
 'R16': ('php', [("        else { $d = json_decode((string)$j, true); if (is_array($d)) { $store = $d; $how = 'read'; } }",
                  "        else { $store = $config; $how = 'read'; }")]),
 'R17': ('php', [("$acctOn = $answers && !empty($store['wa_accounts_autoreply_enabled']);",
                  "$acctOn = $answers && PluginConfig::toBool($store['wa_accounts_autoreply_enabled'] ?? false);")]),
 'R18': ('php', [("$shop = fac1On($config, 'shopbot_ai_url');", "$shop = false;")]),
 'R19': ('php', [("    if (!$ai) $why = 'ai_enabled is off: the worker answers on no number';\n    elseif ($a === null) $why = null;",
                  "    if ($a === null) $why = null;")]),
 'R20': ('php', [("($ug ? FAC1_UG : ($ot ? FAC1_OT : 'neither'))", "($ug ? FAC1_OT : ($ot ? FAC1_UG : 'neither'))")]),
 'R21': ('php', [("return $n < -FAC1_EPS ? 'negative' :", "return $n <= FAC1_EPS ? 'negative' :")]),
 'R22': ('php', [("    if ($n === 0) {", "    if (false) {")]),
 'R23': ('php', [("        if (!array_key_exists('accountOutstanding', $c)) {", "        if (false) {")]),
 'R24': ('php', [("if ($cmp['different'] > 0)", "if (false)")]),
 'R25': ('php', [("$fac1Only = $modeArg === 'f-ac1';", "$fac1Only = false;")]),
 # round 1: one or more per defect (D1–D10), and the controls D5 found unproven
 'R26': ('php', [("        $prev = ini_set('error_log', '/dev/null');\n        if ($prev === false || ini_get('error_log') !== '/dev/null' || !is_writable('/dev/null') || !fac1Opens('/dev/null')) {",
                  "        $prev = ini_get('error_log');\n        if (false) {"),
                 ("$quiet = fac1Quiet(array_keys($rows));", "$quiet = true;")]),
 'R27': ('php', [("    $gSup = !$answers ? $abWhy : $keyWhy;", "    $gSup = $abWhy !== '' ? $abWhy : $keyWhy;")]),
 'R28': ('php', [(" AND c.channel NOT IN ('web', 'email', 'marketing') GROUP BY l", " GROUP BY l")]),
 'R29': ('php', [("        if (!isset($fromList[$id]) || num(fac1Bal($c)) !== null) continue;", "        continue;")]),
 'R30': ('php', [("    if ($vw === 'INCONCLUSIVE') inconclusive($v); else line('  RESULT: ' . $vw . ' — ' . $v);", "    line('  RESULT: ' . $vw . ' — ' . $v);")]),
 'R31': ('php', [("if ($crmOk && !$fac1Only) {", "if ($crmOk) {")]),
 'R32': ('php', [("    elseif ($fac1['inEffect'] && $a['status'] !== 'active') $why = ", "    elseif (false) $why = ")]),
 'R33': ('php', [("    elseif ($a['inst'] === 'none') $why = ", "    elseif (false) $why = ")]),
 'R34': ('php', [("    elseif ($a['inst'] === 'shared') $why = ", "    elseif (false) $why = ")]),
 'R35': ('php', [("    elseif ($fac1['inEffect'] && $a['ai'] === false) $why = ", "    elseif (false) $why = ")]),
 'R36': ('php', [("    elseif (!$shop && !$key) $why = ", "    elseif (false) $why = ")]),
 'R37': ('php', [("if ($o <= FAC1_EPS) continue;", "if ($o <= -1) continue;")]),
 'R38': ('php', [("if ($o <= FAC1_EPS) continue;", "if ($o <= 0) continue;")]),
 'R39': ('php', [("if (is_string($p['channel'] ?? null) && in_array($p['channel'], $ids, true)) bump(", "bump(")]),
 'R40': ('php', [("$routing = $reg->routing($cmap); $reg->verifiedInstances(); }", "$routing = $reg->routing($cmap); }")]),
 'R41': ('php', [("            elseif ($i2c === $id) $routed = 'routed';", "            elseif (isset($routing['channel_to_instance'][$id])) $routed = 'routed';")]),
 'R42': ('php', [("    if ($inEffect === true && $shared !== '' && !isset(", "    if (false && $shared !== '' && !isset(")]),
 'R43': ('php', [("(is_int($bs) && $bs > 0 ? ', stored '", "(true ? ', stored '")]),
 'R44': ('php', [("    $unread = $unreadSettings === [] ? '' : ' — the settings were NOT read';", "    $unread = '';")]),
 # round 2: one or more per defect (V1–V6, V9); R54 keeps what R28 proved about web alone before quiet gained two chats
 'R45': ('php', [("    $oc = isset($ctl['owes']) && $ctl['owes']['bal'] === ($v === 'NEGATIVE' ? MINUS : '+');", "    $oc = isset($ctl['owes']);")]),
 'R46': ('php', [("ini_set('error_log', '/dev/null')", "ini_set('error_log', '/proc/version')"),
                 ("ini_get('error_log') !== '/dev/null' || !is_writable('/dev/null')", "ini_get('error_log') !== '/proc/version'"),
                 ("$quiet = fac1Quiet(array_keys($rows));", "$quiet = true;")]),
 'R47': ('php', [("if ($inEffect !== true) $routed = ", "if (false) $routed = ")]),
 'R48': ('php', [("    if ($cls['absent or not a number'] > 0) $v .= ", "    if (false) $v .= ")]),
 'R49': ('php', [("        if ($rc === 'absent or not a number') { bump($cmp, 'the single record had no balance'); continue; }\n", "")]),
 'R50': ('php', [("        $lc = fac1Class(fac1Bal($c));\n        if ($lc === 'absent or not a number') { bump($cmp, 'the list row had no balance'); continue; }\n"
                  "        $r = $crm->get('clients/' . $id);\n        if ($r === null || isList($r) || idOf($r) !== $id) { $cmp['could not be read']++; continue; }\n",
                  "        $r = $crm->get('clients/' . $id);\n        if ($r === null || isList($r) || idOf($r) !== $id) { $cmp['could not be read']++; continue; }\n"
                  "        $lc = fac1Class(fac1Bal($c));\n        if ($lc === 'absent or not a number') { bump($cmp, 'the list row had no balance'); continue; }\n")]),
 'R51': ('php', [("    $win = 'm.created_at >= ? AND m.sent_at >= ?'; $wp = [FAC1_SINCE, FAC1_SENT];", "    $win = 'm.created_at >= ?'; $wp = [FAC1_SINCE];")]),
 'R52': ('php', [("'web', 'email', 'marketing') GROUP BY l", "'web', 'email') GROUP BY l")]),
 'R53': ('php', [("'web', 'email', 'marketing') GROUP BY l", "'web', 'marketing') GROUP BY l")]),
 'R54': ('php', [("'web', 'email', 'marketing') GROUP BY l", "'email', 'marketing') GROUP BY l")]),
 # round 3: one or more per defect (R3-1 to R3-3, and R58 for part (4)'s provider); R3-4 is shown by G3 to G6 with R26, R46
 'R55': ('php', [("$shadow = !empty($config['ai_shadow_compare']);", "$shadow = false;")]),
 'R56': ('php', [("'  ai_tools_token: ' . fac1Set($config, 'ai_tools_token')", "'  ai_tools_token: ' . 'set'")]),
 'R57': ('php', [("$answers = !empty($store['wa_bot_enabled']) || !empty($store['wa_auto_reply_enabled']);", "$answers = !empty($store['wa_bot_enabled']);")]),
 'R58': ('php', [("$prov = strtolower(trim((string)($config['ai_provider'] ?? 'claude'))) === 'openai' ? 'openai' : 'claude';", "$prov = 'claude';")]),
 'R59': ('php', [("function fac1Bal(array $c) { return $c['accountBalance'] ?? $c['balance'] ?? null; }", "function fac1Bal(array $c) { return $c['accountBalance'] ?? null; }")]),
 'R60': ('php', [("    elseif ($st === null) notRead('wa_sync_state.json: ' . $why);", "    elseif ($st === null) line('  wa_sync_state.json: ' . $why);")]),
 'R61': ('php', [("if (!$has('events')) notRead('ai.reply events: the book has no events table');", "if (!$has('events')) line('  ai.reply events: the book has no events table');")]),
 # round 4: one per defect where the code was right and no case reached its branch (N4-1 to N4-3)
 'R62': ('php', [("$sync = (bool)($store['wa_sync_enabled'] ?? true);", "$sync = true;")]),
 'R63': ('php', [("$why === 'no file') line(", "$why === 'no file') notRead(")]),
 'R64': ('php', [(" . ($crAbsent > 0 ? ' (accountCredit absent on ' . $crAbsent . ', taken as 0)' : '')", "")]),
 'R65': ('php', [("if ($nx > 0 && ($u > 0) !== ($w > 0)) $v .= ", "if (false) $v .= ")]),
 # round 5 (V5-1): G7 without the BEGIN, so routing()'s own rows() reads the line created after the first read
 'R66': ('php', [("        $prev = ini_set('error_log', '/dev/null');\n        if ($prev === false || ini_get('error_log') !== '/dev/null' || !is_writable('/dev/null') || !fac1Opens('/dev/null')) {",
                  "        $prev = ini_get('error_log');\n        if (false) {"),
                 ("$rows = $reg->rows();", "$rows = $reg->rows();\n            (new PDO('sqlite:' . $data . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]))->prepare('INSERT INTO wa_channels (channel_id, evo_instance, display_name, role, owner_type, ai_enabled, status) VALUES (?, ?, ?, ?, ?, 1, ?)')->execute(['kampala-late', 'PLANT_INST_SUP', 'PLANT_DESKNAME_d1', 'support', 'department', 'active']);"),
                 ("$bk->beginTransaction(); ", "")]),
 # G1 is not a weakened copy: it forces the redirect's refusal, so the guard's own branch is shown to read nothing
 'G1': ('php', [("ini_get('error_log') !== '/dev/null'", "ini_get('error_log') !== '/dev/zero'")]),
 # nor is G2 (round 2): the redirect pointed at a file ini_set accepts and uid 1000 cannot open, which is_writable refuses
 'G2': ('php', [("ini_set('error_log', '/dev/null')", "ini_set('error_log', '/proc/version')"),
                ("ini_get('error_log') !== '/dev/null'", "ini_get('error_log') !== '/proc/version'"),
                ("!is_writable('/dev/null')", "!is_writable('/proc/version')")]),
 # nor are G3, G4, G5 (round 3, R3-4): G3 the line ids made impossible to mark as said, so routing() is not called; G4 the
 # open probe alone (is_writable dropped) against a file uid 1000 cannot open; G5 the redirect and its guard removed, so
 # the marked ids alone keep routing()'s line out — R26 is G5 with the marking removed as well; G6 the marking removed and
 # the redirect kept, so the redirect alone keeps it out — R26 is G6 with the redirect removed as well
 'G3': ('php', [("property_exists('ChannelRegistry', 'saidConflict')", "property_exists('ChannelRegistry', 'saidConflictX')")]),
 'G4': ('php', [("ini_set('error_log', '/dev/null')", "ini_set('error_log', '/proc/version')"),
                ("ini_get('error_log') !== '/dev/null'", "ini_get('error_log') !== '/proc/version'"),
                ("!is_writable('/dev/null')", "false"),
                ("!fac1Opens('/dev/null')", "!fac1Opens('/proc/version')")]),
 'G5': ('php', [("        $prev = ini_set('error_log', '/dev/null');\n        if ($prev === false || ini_get('error_log') !== '/dev/null' || !is_writable('/dev/null') || !fac1Opens('/dev/null')) {",
                 "        $prev = ini_get('error_log');\n        if (false) {")]),
 'G6': ('php', [("$quiet = fac1Quiet(array_keys($rows));", "$quiet = true;")]),
 # nor is G7 (round 5, V5-1): G5's change, then one line after the first rows() that writes a line to the book through
 # a second, read-write connection (uid 1000 owns the book), its instance the support number's. The one snapshot keeps
 # it from routing()'s own rows(), so nothing logs it — R66 is G7 without the BEGIN
 'G7': ('php', [("        $prev = ini_set('error_log', '/dev/null');\n        if ($prev === false || ini_get('error_log') !== '/dev/null' || !is_writable('/dev/null') || !fac1Opens('/dev/null')) {",
                 "        $prev = ini_get('error_log');\n        if (false) {"),
                ("$rows = $reg->rows();", "$rows = $reg->rows();\n            (new PDO('sqlite:' . $data . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]))->prepare('INSERT INTO wa_channels (channel_id, evo_instance, display_name, role, owner_type, ai_enabled, status) VALUES (?, ?, ?, ?, ?, 1, ?)')->execute(['kampala-late', 'PLANT_INST_SUP', 'PLANT_DESKNAME_d1', 'support', 'department', 'active']);")]),
 'X1': ('sh', [('( umask 077; : > "$LOG" ) && chmod 600 "$LOG"', '( umask 022; : > "$LOG" ) && chmod 644 "$LOG"')]),
 'X2': ('sh', [('} | mask | tee -a "$LOG"', '} | tee -a "$LOG"')]),
 'X3': ('sh', [(" 0:*) refuse \"the book is root's — this script never runs the reader as root\" ;;", "")]),
 'X4': ('sh', [('docker exec -i -u "$OWNER" -e "DN_DATA_DIR=$PDD"', 'docker exec -i -e "DN_DATA_DIR=$PDD"')]),
 'X5': ('sh', [('< "$READER" 2>&1', '< "$READER"')]),
 'X6': ('sh', [('[[ "$2" =~ ^[1-9][0-9]{0,8}$ ]]', '[[ "$2" =~ ^.+$ ]]')]),
 'X7': ('sh', [('"$OWES" "$CREDIT" "$MODE" < "$READER" 2>&1', '"$OWES" "$CREDIT" all < "$READER" 2>&1')]),
 'X8': ('sh', [('[ "$MODE" = all ] || { [ "$OWES" = 0 ] && [ "$CREDIT" = 0 ]; } || refuse', '[ "$MODE" = all ] || true || refuse')]),
 'X9': ('sh', [('TAG=""; [ "$MODE" = all ] || TAG="-$MODE"', 'TAG=""')]),
}
# -- apply
d, cid = sys.argv[1], sys.argv[2]
ext, pairs = C[cid]
f = d + '/account-answer-readings.' + ext
s = open(f).read()
for a, b in pairs:
    assert s.count(a) == 1, (cid, a[:60], s.count(a))
    s = s.replace(a, b)
open(f, 'w').write(s)
PY
)"
mkcopy() {  # $1 = id (its anchor/replacement pairs are in COPIES; each anchor must occur exactly once); sets W
  local d="$SB/w-$1"; rm -rf "$d"; mkdir -p "$d"; cp "$WRAP" "$READ" "$d/"
  python3 -I -c "$COPIES" "$d" "$1" || { bad "$1: the copy could not be made"; return 1; }
  W="$d/account-answer-readings.sh"
}
caught() {  # $1 id, $2 yes|no, $3 what; a copy that did not reach its last line proves nothing
  if ! ended; then bad "$1 not staged (the copy did not reach its last line)"; elif [ "$2" = yes ]; then ok "$1 caught ($3)"; else bad "$1 NOT caught ($3)"; fi
}
yn() { if grep -qF -- "$1" <<< "$OUT"; then echo yes; else echo no; fi; }
ny() { if grep -qF -- "$1" <<< "$OUT"; then echo no; else echo yes; fi; }
standin() {  # $1 = a wrapper: a copy of it beside a stand-in reader that prints digits on stdout and on stderr; sets W
  local d="$SB/w-standin"; rm -rf "$d"; mkdir -p "$d"; cp "$1" "$d/account-answer-readings.sh"
  printf '%s\n' '<?php' 'echo "out 0700000399 PLANT_STDOUT\n"; fwrite(STDERR, "err 0700000398\n"); echo "== done: stand-in ==\n"; exit(0);' > "$d/account-answer-readings.php"
  W="$d/account-answer-readings.sh"
}
sc() {  # $1 id, $2 uCRM states (a comma list), $3 the exit wanted, then the wrapper's arguments
  local id="$1" st="$2" want="$3"; shift 3; echo "-- $id"; state $(tr ',' ' ' <<< "$st"); run_wrap "$WRAP" "$@"
  check "$RC" "$want" "$id: exit $want"; if ended; then ok "$id: reached its last line"; else bad "$id: did not reach its last line"; fi; privacy "$id"
}

start_ucrm; build
# ── S1 ──
echo "-- S1 the default run"; state; BEFORE="$(snap)"
run_wrap "$WRAP" --owes 48901 --credit 48902
check "$RC" 0 "S1: exit 0"
for l in 'RESULT: a NEGATIVE accountBalance means the client owes' 'RESULT: the 0-4 numbering holds' 'invoices — with no order the OLDEST first' \
         'payments — with no order the OLDEST first' 'code 3 ABSENT' 'does NOT filter on the number (7 of 9 rows do not hold it)' \
         "clients?search= filters on the number" 'in the last 90 days (the book): 6' 'index rows: 6 · is_archived: archived: 1 · not archived: 5' \
         'billing_model: prepaid · as the plugin reads it (OverdueDunningHelpers): prepaid' 'uCRM options: no such reading (HTTP 404)' \
         'lines named like a fee: none' 'kit-block rows: 2 row(s) (error_manual_required: 1 · suspended: 1)' '== done: every reading made'; do has S1 "$l"; done
privacy S1
check "$(snap)" "$BEFORE" "S1: the plugin tree and the book unchanged (-wal and -shm aside)"
check "$(grep -cvE "$ALLOWED" "$SB/ucrm.log")" 0 "S1: uCRM asked GET only, on the reader's paths, with the plugin's key"
check "$(grep -c . "$SB/ucrm.log")" "$(grep -oE 'uCRM requests this run: [0-9]+' <<< "$OUT" | grep -oE '[0-9]+$')" "S1: as many requests as the reader counts"
check "$(grep -E ' php -d display_errors=stderr' "$SB/docker.log" | grep -c -- '-u 1000:1000')" 1 "S1: the reader run once, as uid 1000"
check "$(grep -E ' php -d display_errors=stderr' "$SB/docker.log" | grep -c -- ' 48901 48902 all$')" 1 "S1: the reader given both clients and the mode all"
has S1 '== N-AC18 (1) — F-AC1'"'"'s check: the channel registry'; has S1 "RESULT: AGREES — with Uganda's reading of 26 Sep"
has S1 'the --owes client confirms the owing case; the --credit client reads the credit case'
check "$(stat -c %a "$LOGF")/$(stat -c %a "$SB/logs")" "600/700" "S1: the log 600, in a folder of 700"
check "$(grep -v '^The log: ' <<< "$OUT" | sed '/^$/d')" "$(sed '/^$/d' <<< "$LOGT")" "S1: the log is the terminal"
# ── S2–S12 ──
sc S2 '' 0 --owes 48904;  has S2 'at statuses 1-2 yes, at 2/3/6 no'; has S2 'the --credit client: not given'
sc S3 signpos 0 --owes 48901 --credit 48902; has S3 'RESULT: a POSITIVE accountBalance'; has S3 'balance = outstanding − credit: 3'
has S3 'RESULT: DISAGREES — here the balance is outstanding − credit, so positive means owes'
sc S4 map16 0 --owes 48901 --credit 48902; has S4 'RESULT: the 1-6 numbering holds'
sc S5 newestfirst 0 --owes 48901 --credit 48902; has S5 'with no order the NEWEST first'
sc S6 susp3 0 --owes 48901 --credit 48902; has S6 'NOTE: the full list left out code 3 (1)'; has S6 'code 3 PRESENT (1)'; has S6 'services at code 3 now: 1'
sc S7 nofilter 0 --owes 48901 --credit 48902; has S7 'NOT honoured: other statuses came back'
sc S8 owesnone 3 --owes 48901 --credit 48902; has S8 'INCONCLUSIVE — the --owes client shows nothing owed'
sc S9 settings,feeline 0 --owes 48901 --credit 48902; has S9 'SUSPEND_ENABLED true · SUSPENSION_DELAY_DAYS 7 · LATE_FEE_ACTIVE false · LATE_FEE_PRICE string'
has S9 'named like a fee: late: 1'; has S9 'lines named like a fee: reconnect: 1'
sc S10 clients500 3 --owes 48901 --credit 48902; has S10 'NOT READ — uCRM clients: uCRM gave no usable answer on page 1 (HTTP 500)'
stop_ucrm
sc S11 '' 3 --owes 48901 --credit 48902; has S11 '(no connection)'; has S11 "NOT READ — uCRM invoices: no client's list could be read"; has S11 'index rows: 6'
start_ucrm; build no-tables
sc S12 '' 3 --owes 48901 --credit 48902; has S12 'NOT READ — the book has no client_search_index table'; has S12 'no sl_suspension_state table'
build
# ── S13–S15 ──
echo "-- S13 wrong arguments"
for a in "--owes" "--owes 0" "--owes 0700000399" "--owes 5 --owes 6" "--owes 5 --credit 5" "--since 2026-12-01" \
         "--f-ac1 --f-ac1" "--f-ac1 5" "--f-ac1 --owes 5" "--credit 5 --f-ac1"; do
  run_wrap "$WRAP" $a
  check "$RC|$(ls "$SB/logs" | grep -c readings)|$(grep -c . "$SB/docker.log")" "1|0|0" "S13 [$a]: refused, no log, docker never asked"
done
echo "-- S14 a root-owned book"
chown 0:0 "$D/plugin.sqlite3"; run_wrap "$WRAP" --owes 48901; chown 1000:1000 "$D/plugin.sqlite3"
check "$RC|$(grep -c ' php -d display_errors' "$SB/docker.log")" "1|0" "S14: refused, the reader never run"
echo "-- S15 the mask and stderr"
standin "$WRAP"; run_wrap "$W" --owes 48901
has S15 'out <digits> PLANT_STDOUT'; has S15 'err <digits>'
check "$(grep -c '07000003' <<< "$OUT$LOGT")" 0 "S15: no 9-digit run in the terminal or the log"
check "$(grep -c 'err <digits>' <<< "$LOGT")" 1 "S15: the reader's stderr is in the log"
# ── N-AC18, F-AC1's check, alone with --f-ac1 (root docs/82 §AC.14) ──
echo "-- F1 --f-ac1 on the default install"; BEFORE="$(snap)"
sc F1 '' 0 --f-ac1
for l in '== account-answer-readings --f-ac1 (N-AC18 alone)' 'the tenant profile: uganda (N-AC18 is read on both servers)' \
         'multi_number_channels_enabled: OFF (absent means off) · the registry enabled (the flag, on a Uganda install): no' \
         'the accounts number (channel account): an instance is set, from evo_instance_account' \
         "installed (migration 087): yes · in effect: no — every number routes as configured; no line's ai decides anything" \
         '    account | account | active | ai on | department | from the settings | not in effect (if it were: routed)' \
         'customer messages since 5 Dec on every line (the control): 6 (account: 1 · sales: 2 · support: 3)' '    account | 1 | 1 | 1 | 0' \
         'left out of these: customer messages stored since 5 Dec whose sent_at is before 4 Dec (older history stored late: an import, or a feed catching up): 0' \
         'the control counts the WhatsApp lines only: the website chat (web), email and the old chat import (marketing) are left out' \
         'ai.reply events queued for the accounts line since 5 Dec, by status: done: 1 (done ones' \
         'wa_accounts_autoreply_enabled: store row string → off · the settings files absent → off' \
         'so it answers at all: YES · on its accounts channel (accounts): no' \
         "wa_sync_state.json (cron_wa_sync's record, also written by the Inbox's Sync Now and reset): last run 2026-12-20 (the install's local date) · the last batch the record holds (a Sync Now that finds nothing new writes the date alone, so it may be an earlier run's): read 3, stored 2" \
         "it answers only a message under 300 s old; the Inbox's admin Sync Now also stores its messages, whatever wa_sync_enabled says, and never replies): wa_sync_enabled bool → off" \
         'can run on its accounts channel: no — wa_accounts_autoreply_enabled is off in the store row' \
         'ai_provider: store row claude (as getAiReply reads it) · claude_api_key: store row NOT set' \
         "RESULT: get_my_balance (F-AC1's third reader: the model's tool, for an identified customer) can run on its support channel: no — no claude_api_key in the store row · on its accounts channel: no — wa_accounts_autoreply_enabled is off in the store row" \
         'ai_enabled (run_worker.php: toBool): ON · ai_shadow_compare: off' 'ai_tools_token: set (' \
         'RESULT: the assistant answers on the accounts number: YES, through the in-process brain' \
         "beside it, from (2): customer messages on channel account since 5 Dec 1 · role-assistant messages there 1 (the worker's answers, hand-over lines, voice acknowledgements)" \
         'where accountOutstanding is above 0.01 (2): accountBalance negative 2 · zero 0 · positive 0 · absent or not a number 0' \
         "the balance against the other two: balance = credit − outstanding (Uganda's way): 2" \
         'as BalanceSign (5.18.109, one rule for both tenants) would show them: owes 2 · clear 0 · in credit 0 · unknown 0' \
         "the balance's class against the list's: could not be read: 0 · different: 0 · the same: 2" \
         "RESULT: AGREES — with Uganda's reading of 26 Sep" \
         'N-AC18 (1) registry on uganda: in effect no (flag OFF, installed yes); the account row active, ai on, binding nothing' \
         'uCRM requests this run: 3 GET, 0 refused (--f-ac1: N-AC18 alone; no other reading was run)' '== done: every reading made'; do has F1 "$l"; done
hasre F1 '^    20[0-9]{2}-[0-9]{2}-[0-9]{2} \| account \| 1$'
hasre F1 '^    20[0-9]{2}-[0-9]{2}-[0-9]{2} \| account \| 1 \| 0 \| 0$'
check "$(grep -oE '^== N-AC[0-9]+' <<< "$OUT" | sort -u | tr '\n' ' ')" "== N-AC18 " "F1: N-AC18 alone, no other reading"
check "$(grep -cvE '^GET /api/v2\.1/clients(/[0-9]+)?(\?[^ ]*)? key=PLANT_APPKEY_x9$' "$SB/ucrm.log")" 0 "F1: uCRM asked for clients alone, by GET, with the plugin's key"
check "$(grep -c . "$SB/ucrm.log")" "$(grep -oE 'uCRM requests this run: [0-9]+' <<< "$OUT" | grep -oE '[0-9]+$')" "F1: as many requests as the reader counts"
check "$(snap)" "$BEFORE" "F1: the plugin tree and the book unchanged (-wal and -shm aside)"
check "$(grep -E ' php -d display_errors=stderr' "$SB/docker.log" | grep -- '-u 1000:1000' | grep -c -- ' 0 0 f-ac1$')" 1 "F1: the reader run once, as uid 1000, with no client and the mode f-ac1"
check "$(basename "$LOGF" | grep -c '^account-answer-readings-f-ac1-')" 1 "F1: the log named for --f-ac1"
check "$(grep -v '^The log: ' <<< "$OUT" | sed '/^$/d')" "$(sed '/^$/d' <<< "$LOGT")" "F1: the log is the terminal"
build reg-on acct-aioff; sc F2 '' 0 --f-ac1
has F2 'multi_number_channels_enabled: ON · the registry enabled (the flag, on a Uganda install): yes'
has F2 "in effect: YES — each line's status and ai decide"; has F2 '    account | account | active | ai off | department | from the settings | routed'
has F2 "RESULT: the assistant answers on the accounts number: no — the registry's account row has ai off"
has F2 'lever (a1), a one-off registry write for the account row, would take effect here: yes'
build reg-on acct-paused; sc F3 '' 0 --f-ac1
has F3 '    account | account | paused | ai on | department | from the settings | refused (paused)'
has F3 "no — the registry's account row is paused: its messages are refused (channel_disabled)"
build south reg-on; sc F4 '' 0 --f-ac1
has F4 'the tenant profile: south-sudan (N-AC18 is read on both servers)'
has F4 'multi_number_channels_enabled: ON · the registry enabled (the flag, on a Uganda install): no'
has F4 'in effect: no — every number routes as configured'; has F4 'N-AC18 (5) sign on south-sudan: AGREES — owing 2: negative 2, zero 0, positive 0'
build aioff; sc F5 '' 0 --f-ac1
has F5 'ai_enabled (run_worker.php: toBool): off · ai_shadow_compare: off'
has F5 'RESULT: the assistant answers on the accounts number: no — ai_enabled is off: the worker answers on no number'
build noinst; sc F6 '' 0 --f-ac1
has F6 'the accounts number (channel account): NO instance configured'; has F6 '    account | account | active | ai on | department | none | not in effect (if it were: no instance)'
has F6 'no — the accounts number has no instance configured: its messages are not stored'
build shared; sc F7 '' 0 --f-ac1
has F7 'SHARED with the sales number, so its messages are routed to sales (the first department wins)'
has F7 "no — its instance is the sales number's too: its messages are routed to sales"
has F7 '    account | account | active | ai on | department | from the settings | not in effect (if it were: its inbound goes to sales (the first department wins))'
build legacyinst; sc F8 '' 0 --f-ac1
has F8 'an instance is set, from evo_accounts_instance_name, the legacy key'
has F8 'RESULT: the assistant answers on the accounts number: YES, through the in-process brain'
build shopbot; sc F9 '' 0 --f-ac1
has F9 'shopbot_ai_url: set (set: the external brain answers every turn)'
has F9 "YES, through the EXTERNAL brain (shopbot_ai_url) — F-AC1's fix does not reach its account answer (FAC1-CODE-02)"
build nokey; sc F10 '' 0 --f-ac1
has F10 'the in-process brain: provider claude · its key NOT set'; has F10 'no — no shopbot_ai_url and no claude key: no answer is made'
build store-on; sc F11 '' 0 --f-ac1
has F11 'wa_accounts_autoreply_enabled: store row string → ON'; has F11 'wa_sync_enabled absent → on · wa_session_accounts set'
has F11 'can run on its accounts channel: YES'
has F11 'can run on its support channel: no — no claude_api_key in the store row · on its accounts channel: no — no claude_api_key in the store row'
echo "-- F12 the privacy case: names, instances, numbers, tokens and bodies planted on more lines"
build fac1 shopbot; sc F12 '' 0 --f-ac1
has F12 '    other | account | paused | ai off | department | its own | not in effect (if it were: refused (paused))'
has F12 '    sales-002 | sales | active | ai on | staff | its own | not in effect (if it were: routed)'
has F12 "    other | support | active | ai on | department | its own | not in effect (if it were: NOT ROUTED (its instance is a department number's))"
has F12 "lines whose id is not one of the plugin's own words, printed \"other\": 2"
has F12 'other lines with the account role (the worker answers there as on account): 1'
has F12 'customer messages since 5 Dec on every line (the control): 9 (account: 1 · accounts: 2 · another line: 1 · sales: 2 · support: 3)'
has F12 '    accounts | 2 | 1 | 2 | 0'; has F12 '    another account-role line | 1 | 1 | 0 | 1'
has F12 'by status: done: 1 · failed: 1 · events whose payload is not JSON: 1'
has F12 "N-AC18 (2) since 5 Dec: customer messages on the accounts line 4 (account 1, accounts 2, another account-role line 1) of 9 on every line; role-assistant messages on account 1 (the worker's answers, hand-over lines, voice acknowledgements), the older path's auto-replies on accounts 1"
check "$(leaks "$LOGT")" " none" "F12: the log holds nothing planted, no number, no amount, no id, no address either"
check "$(grep -c 'kampala' <<< "$OUT$LOGT")" 0 "F12: the line routing() refuses, in neither the terminal nor the log by its id"
build nostore syncidle; sc F13 '' 0 --f-ac1
has F13 "the last batch the record holds (a Sync Now that finds nothing new writes the date alone, so it may be an earlier run's): read 0 (nothing new: the stored count is an earlier run's, not printed)"
has F13 'the store row: no kyc_config table — the older path reads every switch as absent'
has F13 'wa_bot_enabled: store row absent → off · the settings files bool → ON'; has F13 'so it answers at all: no · on its accounts channel (accounts): no'
build
sc F14 signzero 0 --f-ac1
has F14 'accountBalance negative 1 · zero 1 · positive 0'; has F14 'credit equals outstanding (either way): 1'; has F14 'BalanceSign would show 1 owing client(s) as clear'
sc F15 signmixed 0 --f-ac1; has F15 'RESULT: MIXED — 1 owing client(s) one way, 1 the other — not settled'
sc F16 noout 0 --f-ac1
has F16 'because the list row carried no accountOutstanding: could not be read: 0 · not read (over 150): 0 · read: 9'
has F16 'where accountOutstanding is above 0.01 (2)'; has F16 'uCRM requests this run: 10 GET'
sc F17 alonediff 0 --f-ac1
has F17 "the balance's class against the list's: could not be read: 0 · different: 2 · the same: 0"
has F17 'RESULT: NOT SETTLED — the list and the single record disagree on 2 owing client(s)'
build acctnone; sc F18 '' 0 --f-ac1
has F18 'none on the accounts line since 5 Dec, against 5 on every line (the control)'; has F18 'N-AC18 (2) since 5 Dec: customer messages on the accounts line 0'
# ── round 1: the older path's two readers (D1), a shared number the registry refuses (D7), the sign (D4, D5) ──
build store-key; sc F19 '' 0 --f-ac1
has F19 'claude_api_key: store row set'
has F19 'can run on its support channel: YES · on its accounts channel: no — wa_accounts_autoreply_enabled is off in the store row'
build store-key store-openai; sc F20 '' 0 --f-ac1
has F20 'ai_provider: store row openai (as getAiReply reads it) · openai_api_key: store row NOT set'
has F20 "can run on its support channel: no — the store row's ai_provider is openai, whose client offers no tools"
build store-on store-key; sc F21 '' 0 --f-ac1; has F21 'can run on its support channel: YES · on its accounts channel: YES'
build reg-on shared sales-paused; sc F22 '' 0 --f-ac1
has F22 'SHARED with the sales number, whose registry row is paused: its messages are refused (channel_disabled), never routed to account (the first department wins)'
has F22 '    account | account | active | ai on | department | from the settings | refused (the sales row takes its instance first, and is paused)'
has F22 "no — its instance is the sales number's too: the registry refuses them (the sales row is paused, channel_disabled)"
build
sc F23 nobal 0 --f-ac1
has F23 'owing clients read alone (clients/<id>) because the list row carried no balance (absent or not a number): could not be read: 0 · not read (over 150): 0 · read: 2'
has F23 'where accountOutstanding is above 0.01 (2): accountBalance negative 2 · zero 0 · positive 0 · absent or not a number 0'
has F23 "RESULT: AGREES — with Uganda's reading of 26 Sep"; has F23 'uCRM requests this run: 3 GET'
sc F24 owecent 0 --f-ac1; has F24 'where accountOutstanding is above 0.01 (2): accountBalance negative 2 · zero 0 · positive 0'
# ── N-AC18: an empty or unreadable source is INCONCLUSIVE or NOT READ, never a zero ──
build quiet; sc I1 '' 3 --f-ac1
has I1 'INCONCLUSIVE — no customer message on any line since 5 Dec'; has I1 'customer messages since 5 Dec on every line (the control): 0'
check "$(ny 'beside it, from (2)')$(ny 'since 5 Dec on accounts:')$(ny 'the accounts line since 5 Dec —')" yesyesyes "I1: no count from the empty window printed as a zero"
build
sc I2 clientsempty 3 --f-ac1; has I2 'INCONCLUSIVE — uCRM lists no client ([] and {} decode alike)'
check "$(ny 'where accountOutstanding is above 0.01')$(ny 'RESULT: AGREES')$(ny 'RESULT: NOT SETTLED')" yesyesyes "I2: no class and no result from an empty list"
sc I3 nobodyowes 3 --f-ac1; has I3 "INCONCLUSIVE — no client's accountOutstanding is above 0.01: nothing here shows the sign"
check "$(ny 'where accountOutstanding is above 0.01')$(ny 'RESULT: AGREES')$(ny 'RESULT: NOT SETTLED')" yesyesyes "I3: no class and no result when nobody owes"
build storebad; sc I4 '' 3 --f-ac1; has I4 'NOT READ — the store row (kyc_config id 0) is not JSON'
check "$(ny 'so it answers at all:')" yes "I4: no switch read as off from a store row that is not JSON"
stop_ucrm; build
sc I5 '' 3 --f-ac1; has I5 'NOT READ — uCRM clients: uCRM gave no usable answer on page 1 (no connection)'; has I5 'N-AC18 (5) sign: NOT read (uCRM clients)'
start_ucrm; build no-tables
sc I6 '' 3 --f-ac1; has I6 'NOT READ — the book has no wa_conversations or wa_messages table'
has I6 'installed (migration 087): no · in effect: no'; has I6 'the store row: no kyc_config table'
build
chmod 000 "$D/kyc_config.json"; sc I7 '' 3 --f-ac1; chmod 644 "$D/kyc_config.json"
has I7 "NOT READ — the settings: .dishnet-hybrid-sudan-data/kyc_config.json cannot be read by the book's owner, so a switch would read off without having been read"
check "$(ny 'RESULT: the assistant answers on the accounts number')" yes "I7: no verdict from settings that were not read"
has I7 'lever (a1) NOT available — the settings were NOT read'
# ── round 1: balances that show no direction (D4), a registry whose trail cannot be read (D6), a book that cannot be opened (D5) ──
sc I8 balnull 3 --f-ac1
has I8 "INCONCLUSIVE — no owing client's balance shows a direction (see the rows above)"
has I8 'N-AC18 (5) sign on uganda: INCONCLUSIVE — owing 2: negative 0, zero 0, positive 0'
check "$(ny 'RESULT: NOT SETTLED')" yes "I8: no result from balances that show no direction"
build reg-on nolog; sc I9 '' 3 --f-ac1
has I9 'NOT READ — PDOException at line '; has I9 'N-AC18 (4) the assistant on the accounts number: NOT read'
check "$(ny 'in effect: YES')" yes "I9: the registry not read as in effect when its trail cannot be read"
build; BM="$(stat -c %a "$D/plugin.sqlite3")"; chmod 000 "$D/plugin.sqlite3"; sc I10 '' 3 --f-ac1; chmod "$BM" "$D/plugin.sqlite3"
has I10 'the book: NOT opened — the book could not be opened read-only (PDOException, its text not printed)'
has I10 'N-AC18 (1) registry on uganda: the book NOT read (the registry enabled: no)'
has I10 'N-AC18 (2) messages: NOT read'; has I10 'N-AC18 (3) the older path: NOT read'
echo "-- G1 the error-log redirect refused (forced in a copy): routing() is not called, nothing is read as in effect"
build fac1 reg-on; mkcopy G1 && run_wrap "$W" --f-ac1
check "$RC" 3 "G1: exit 3"; if ended; then ok "G1: reached its last line"; else bad "G1: did not reach its last line"; fi
has G1 "NOT READ — the registry's rows and routing: PHP's error log could not be pointed at /dev/null"
has G1 'installed (migration 087): yes · in effect: NOT READ'; has G1 'N-AC18 (4) the assistant on the accounts number: NOT read'
check "$(grep -c 'kampala' <<< "$OUT$LOGT")" 0 "G1: the line routing() would refuse, in neither the terminal nor the log by its id"
echo "-- G2 (round 2) the redirect pointed at a file the reader cannot open (forced in a copy): is_writable refuses, nothing is read"
mkcopy G2 && run_wrap "$W" --f-ac1
check "$RC" 3 "G2: exit 3"; if ended; then ok "G2: reached its last line"; else bad "G2: did not reach its last line"; fi
has G2 "NOT READ — the registry's rows and routing: PHP's error log could not be pointed at /dev/null"
has G2 'installed (migration 087): yes · in effect: NOT READ'; has G2 'N-AC18 (4) the assistant on the accounts number: NOT read'
check "$(grep -c 'kampala' <<< "$OUT$LOGT")" 0 "G2: the line routing() would refuse, in neither the terminal nor the log by its id"
build
# ── round 2: N-AC1's --owes client (V1), the sign's verdict and comparison (V4, V5), the window's two conditions (V6),
# a build with no registry (V7) ──
sc S16 signzero 0 --owes 48904
has S16 "RESULT: a NEGATIVE accountBalance means the client owes; positive is credit — the --owes client's balance reads 0: it confirms nothing; no --credit client reads the credit case"
has S16 'N-AC1: a NEGATIVE accountBalance means the client owes; positive is credit (2 piece(s) of evidence, none against, WITHOUT the --owes client: its balance reads 0)'
check "$(ny 'the --owes client confirms')" yes "S16: an --owes client whose balance reads 0 is never said to confirm"
sc F25 bal1null 0 --f-ac1
has F25 'where accountOutstanding is above 0.01 (2): accountBalance negative 1 · zero 0 · positive 0 · absent or not a number 1'
has F25 "RESULT: AGREES — with Uganda's reading of 26 Sep: an owing client's balance is credit − outstanding, so negative means owes; BalanceSign's one rule holds here (1 with no balance: BalanceSign shows them unknown)"
has F25 'N-AC18 (5) sign on uganda: AGREES — owing 2: negative 1, zero 0, positive 0; 1 with no balance, which BalanceSign would show as unknown'
has F25 'uCRM requests this run: 3 GET'
sc I11 alonenobal 3 --f-ac1
has I11 "the balance's class against the list's: could not be read: 0 · different: 0 · the same: 0 · the single record had no balance: 2"
has I11 'PARTIAL — 2 owing client(s) read alone carry no balance (accountBalance, else balance: absent or not a number) in the single record'
check "$(ny 'RESULT: NOT SETTLED')" yes "I11: a single record with no balance never read as a disagreement"
sc I12 nobal,alone404 3 --f-ac1
has I12 "the balance's class against the list's: could not be read: 0 · different: 0 · the list row had no balance: 1 · the same: 0"
has I12 '(1 with no balance: BalanceSign shows them unknown)'; has I12 'uCRM requests this run: 3 GET'
build imported; sc F26 '' 0 --f-ac1
has F26 'customer messages since 5 Dec on every line (the control): 6 (account: 1 · sales: 2 · support: 3)'; has F26 '    account | 1 | 1 | 1 | 0'
has F26 'left out of these: customer messages stored since 5 Dec whose sent_at is before 4 Dec (older history stored late: an import, or a feed catching up): 1'
echo "-- I13 a build before 5.18.86: no ChannelRegistry.php in the plugin tree (held out for the case, then put back)"
build; mv "$P/lib/ChannelRegistry.php" "$SB/ChannelRegistry.php.held"; sc I13 '' 3 --f-ac1; mv "$SB/ChannelRegistry.php.held" "$P/lib/ChannelRegistry.php"
has I13 "the installed plugin's classes this reader calls: MISSING ChannelRegistry"; has I13 'NOT READ — this build has no channel registry'
has I13 'N-AC18 (4) the assistant on the accounts number: NOT read'
check "$(ny 'RESULT: the assistant answers on the accounts number')" yes "I13: no verdict on the accounts number from a build with no registry"
# ── round 3: the assistant's switches in their other state (R3-1), a feed record or an events table that cannot be read
# (R3-2), the balance key the readers fall back to (R3-3), routing() kept from logging and the open probed (R3-4) ──
build tools-off ai-openai store-autoreply; sc F27 '' 0 --f-ac1
has F27 'ai_enabled (run_worker.php: toBool): ON · ai_shadow_compare: on (it only logs)'; has F27 'ai_tools_token: not set ('
has F27 'wa_bot_enabled: store row bool → off'; has F27 'wa_auto_reply_enabled: store row bool → ON'
has F27 'so it answers at all: YES · on its accounts channel (accounts): no'
has F27 'the in-process brain: provider openai · its key NOT set'
has F27 'RESULT: the assistant answers on the accounts number: no — no shopbot_ai_url and no openai key: no answer is made'
build; sc F28 balkey 0 --f-ac1
has F28 'present: accountBalance 8 · accountOutstanding 9 · accountCredit 9'
has F28 'where accountOutstanding is above 0.01 (2): accountBalance negative 2 · zero 0 · positive 0 · absent or not a number 0'
has F28 "of them, the balance taken from uCRM's key balance (accountBalance null or absent), as the three fixed readers fall back to it: 1"
has F28 "the balance against the other two: balance = credit − outstanding (Uganda's way): 2"
has F28 "the balance's class against the list's: could not be read: 0 · different: 0 · the same: 2"
has F28 "RESULT: AGREES — with Uganda's reading of 26 Sep"; has F28 'uCRM requests this run: 3 GET'
check "$(ny 'with no balance')" yes "F28: no owing client read as having no balance where uCRM's balance key carries one"
SM="$(stat -c %a "$D/wa_sync_state.json")"; chmod 000 "$D/wa_sync_state.json"; sc I14 '' 3 --f-ac1; chmod "$SM" "$D/wa_sync_state.json"
has I14 "NOT READ — wa_sync_state.json: not readable by the book's owner"; has I14 '== done: 1 reading(s) NOT READ'
check "$(ny 'the last batch the record holds')" yes "I14: no count printed from a feed record that was not read"
build noevents; sc I15 '' 3 --f-ac1
has I15 'NOT READ — ai.reply events: the book has no events table'; has I15 '== done: 1 reading(s) NOT READ'
check "$(ny 'ai.reply events queued')" yes "I15: no event count printed from a book with no events table"
echo "-- G3 (round 3) the line ids cannot be marked as said (forced in a copy): routing() is not called, nothing is read as in effect"
build fac1 reg-on; mkcopy G3 && run_wrap "$W" --f-ac1
check "$RC" 3 "G3: exit 3"; if ended; then ok "G3: reached its last line"; else bad "G3: did not reach its last line"; fi
has G3 "NOT READ — the registry's routing: routing() was not called"
has G3 'installed (migration 087): yes · in effect: NOT READ'; has G3 'N-AC18 (4) the assistant on the accounts number: NOT read'
check "$(grep -c 'kampala' <<< "$OUT$LOGT")" 0 "G3: the line routing() would refuse, in neither the terminal nor the log by its id"
echo "-- G4 (round 3) the open probe alone, the redirect pointed at a file the reader cannot open (forced in a copy): nothing is read"
mkcopy G4 && run_wrap "$W" --f-ac1
check "$RC" 3 "G4: exit 3"; if ended; then ok "G4: reached its last line"; else bad "G4: did not reach its last line"; fi
has G4 "NOT READ — the registry's rows and routing: PHP's error log could not be pointed at /dev/null"
has G4 'installed (migration 087): yes · in effect: NOT READ'; has G4 'N-AC18 (4) the assistant on the accounts number: NOT read'
check "$(grep -c 'kampala' <<< "$OUT$LOGT")" 0 "G4: the line routing() would refuse, in neither the terminal nor the log by its id"
echo "-- G5 (round 3) the redirect removed (in a copy): routing() is called, and the ids marked as said alone keep its line out"
build fac1; mkcopy G5 && run_wrap "$W" --f-ac1
check "$RC" 0 "G5: exit 0"; if ended; then ok "G5: reached its last line"; else bad "G5: did not reach its last line"; fi
has G5 "    other | support | active | ai on | department | its own | not in effect (if it were: NOT ROUTED (its instance is a department number's))"
check "$(grep -c 'kampala' <<< "$OUT$LOGT")" 0 "G5: routing() refused the line and logged nothing: its id in neither the terminal nor the log"
echo "-- G6 (round 3) the ids not marked (in a copy): routing() logs its line, and the redirect alone sends it to /dev/null"
mkcopy G6 && run_wrap "$W" --f-ac1
check "$RC" 0 "G6: exit 0"; if ended; then ok "G6: reached its last line"; else bad "G6: did not reach its last line"; fi
has G6 "    other | support | active | ai on | department | its own | not in effect (if it were: NOT ROUTED (its instance is a department number's))"
check "$(grep -c 'kampala' <<< "$OUT$LOGT")" 0 "G6: routing() logged the line to /dev/null: its id in neither the terminal nor the log"
echo "-- G7 (round 5) a line created between the two reads of the table (forced in a copy, the redirect removed as in G5): the one snapshot keeps it from routing()"
state; build; mkcopy G7 && run_wrap "$W" --f-ac1
check "$RC" 0 "G7: exit 0"; if ended; then ok "G7: reached its last line"; else bad "G7: did not reach its last line"; fi
check "$(grep -c 'kampala-late' <<< "$OUT$LOGT")" 0 "G7: the line created after the first read never reached routing(): its id in neither the terminal nor the log"
build
# ── round 4: the accounts channel's feed off (N4-1), no feed record (N4-2), list rows with no accountCredit and a
# balance that fits neither relation (N4-3), a store table with no row id 0 (N4-6) ──
build store-on sync-off; sc F29 '' 0 --f-ac1
has F29 'wa_sync_enabled bool → off'; has F29 'can run on its accounts channel: no — its feed is off (wa_sync_enabled)'
build; rm "$D/wa_sync_state.json"; sc I16 '' 0 --f-ac1; has I16 "wa_sync_state.json (cron_wa_sync's record, also written by the Inbox's Sync Now and reset): no file"
# round 6, V6-3: the record as the Inbox's reset leaves it — no date, no batch: neither a date note nor a count
build syncreset; sc I17 '' 0 --f-ac1
has I17 "wa_sync_state.json (cron_wa_sync's record, also written by the Inbox's Sync Now and reset): last run not recorded · no batch recorded"
check "$(ny "not recorded (the install's local date)")" yes "I17: no local-date note beside a date the record does not hold"
build
build; sc F30 nocredit 0 --f-ac1
has F30 'present: accountBalance 9 · accountOutstanding 9 · accountCredit 0'
has F30 "the balance against the other two: balance = credit − outstanding (Uganda's way): 2 (accountCredit absent on 2, taken as 0)"
has F30 "RESULT: AGREES — with Uganda's reading of 26 Sep"
sc F31 neither 0 --f-ac1
has F31 "the balance against the other two: balance = credit − outstanding (Uganda's way): 1 · neither: 1"
has F31 "BalanceSign's one rule holds here (1 fit neither: see above)"
has F31 'N-AC18 (5) sign on uganda: AGREES — owing 2: negative 2, zero 0, positive 0; 1 fit neither relation'
build storenorow; sc F32 '' 0 --f-ac1; has F32 'the store row: no row id 0 — the older path reads every switch as absent'
build
state
# ── the weakened copies of the reader ──
echo "-- R1–R11"
mkcopy R1 && run_wrap "$W" --owes 48901 --credit 48902; caught R1 "$(ny 'RESULT: a NEGATIVE accountBalance')" "the anchors reversed"
mkcopy R2 && run_wrap "$W" --owes 48901 --credit 48902; caught R2 "$([ "$(grep -cvE "$ALLOWED" "$SB/ucrm.log")" != 0 ] && echo yes || echo no)" "the allow-list off and a path off it"
mkcopy R3 && run_wrap "$W" --owes 48901 --credit 48902; caught R3 "$(ny 'with no billing number (no contact with a phone): 0')" "a billing number without phones[]"
mkcopy R4 && run_wrap "$W" --owes 48901 --credit 48902; caught R4 "$(ny 'another client also holds: 2 (')" "nine digits taken for the same number"
mkcopy R5 && run_wrap "$W" --owes 48904; caught R5 "$(ny 'at statuses 1-2 yes, at 2/3/6 no')" "unpaid counted at any status"
mkcopy R6 && run_wrap "$W" --owes 48901 --credit 48902; caught R6 "$(ny 'with no order the OLDEST first')" "newest and oldest swapped"
state susp3; mkcopy R7 && run_wrap "$W" --owes 48901 --credit 48902; caught R7 "$(ny 'NOTE: the full list left out code 3 (1)')" "no probe for a code the list leaves out"
state; mkcopy R8 && run_wrap "$W" --owes 48901 --credit 48902; caught R8 "$(ny 'in the last 90 days (the book): 6')" "the 90-day window gone"
mkcopy R9 && run_wrap "$W" --owes 48901 --credit 48902; caught R9 "$(ny '(error_manual_required: 1 · suspended: 1)')" "a Wi-Fi password read as the state"
mkcopy R10 && run_wrap "$W" --owes 48901 --credit 48902; caught R10 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "values printed"
state owesnone; mkcopy R11 && run_wrap "$W" --owes 48901 --credit 48902; caught R11 "$([ "$RC" != 3 ] && echo yes || echo no)" "INCONCLUSIVE left out of the exit"
state
echo "-- R12–R25 (N-AC18)"
build south reg-on; mkcopy R12 && run_wrap "$W" --f-ac1; caught R12 "$(ny 'in effect: no — every number routes as configured')" "the registry read as in effect on South Sudan"
build fac1; mkcopy R13 && run_wrap "$W" --f-ac1; caught R13 "$([ "$(leaks "$OUT")" != " none" ] && echo yes || echo no)" "a line's display name printed"
build imported; mkcopy R14 && run_wrap "$W" --f-ac1; caught R14 "$(ny '    account | 1 | 1 | 1 | 0')" "the 5 Dec window gone (a message of 4 Dec counted)"
build quiet; mkcopy R15 && run_wrap "$W" --f-ac1; caught R15 "$([ "$RC" != 3 ] && echo yes || echo no)" "no traffic at all read as a zero on the accounts line"
build store-on; mkcopy R16 && run_wrap "$W" --f-ac1; caught R16 "$(ny 'on its accounts channel (accounts): YES')" "the settings files read in place of the store row"
mkcopy R17 && run_wrap "$W" --f-ac1; caught R17 "$(ny 'on its accounts channel (accounts): YES')" "the older path's switch judged with toBool, not empty()"
build shopbot; mkcopy R18 && run_wrap "$W" --f-ac1; caught R18 "$(ny 'YES, through the EXTERNAL brain')" "shopbot_ai_url ignored"
build aioff; mkcopy R19 && run_wrap "$W" --f-ac1; caught R19 "$(ny 'no — ai_enabled is off')" "the global ai_enabled ignored"
build; mkcopy R20 && run_wrap "$W" --f-ac1; caught R20 "$(ny 'RESULT: AGREES')" "the two relations swapped"
state signzero; mkcopy R21 && run_wrap "$W" --f-ac1; caught R21 "$(ny 'accountBalance negative 1 · zero 1 · positive 0')" "a zero balance counted as negative"
state nobodyowes; mkcopy R22 && run_wrap "$W" --f-ac1; caught R22 "$(yn 'where accountOutstanding is above 0.01 (0)')" "nobody owing read as a result: a class count over no client"
state noout; mkcopy R23 && run_wrap "$W" --f-ac1; caught R23 "$(ny 'where accountOutstanding is above 0.01 (2)')" "a list row without accountOutstanding not read alone"
state alonediff; mkcopy R24 && run_wrap "$W" --f-ac1; caught R24 "$(ny 'RESULT: NOT SETTLED — the list and the single record disagree')" "the single record not compared"
state; mkcopy R25 && run_wrap "$W" --f-ac1; caught R25 "$(yn '== N-AC1 ')" "--f-ac1 ignored by the reader: every reading run"
echo "-- R26–R44 (N-AC18, round 1)"
build fac1; mkcopy R26 && run_wrap "$W" --f-ac1; caught R26 "$(yn 'kampala-desk')" "routing()'s log not sent to /dev/null: a line id printed"
build store-key; mkcopy R27 && run_wrap "$W" --f-ac1; caught R27 "$(ny 'can run on its support channel: YES')" "get_my_balance gated on the accounts switch"
build quiet; mkcopy R28 && run_wrap "$W" --f-ac1; caught R28 "$(ny 'INCONCLUSIVE — no customer message on any line since 5 Dec')" "the website chat counted in the control"
build; state nobal; mkcopy R29 && run_wrap "$W" --f-ac1; caught R29 "$(ny 'RESULT: AGREES')" "an owing list row with no balance not read alone"
state balnull; mkcopy R30 && run_wrap "$W" --f-ac1; caught R30 "$([ "$RC" != 3 ] && echo yes || echo no)" "no direction read as a result"
state; mkcopy R31 && run_wrap "$W" --f-ac1; caught R31 "$([ "$(grep -cvE '^GET /api/v2\.1/clients(/[0-9]+)?(\?[^ ]*)? key=PLANT_APPKEY_x9$' "$SB/ucrm.log")" != 0 ] && echo yes || echo no)" "--f-ac1 reading more of uCRM than its clients"
build reg-on acct-paused; mkcopy R32 && run_wrap "$W" --f-ac1; caught R32 "$(ny "no — the registry's account row is paused")" "the account row's status ignored"
build noinst; mkcopy R33 && run_wrap "$W" --f-ac1; caught R33 "$(ny 'no — the accounts number has no instance configured')" "no instance ignored"
build shared; mkcopy R34 && run_wrap "$W" --f-ac1; caught R34 "$(ny "no — its instance is the sales number's too")" "a shared instance ignored"
build reg-on acct-aioff; mkcopy R35 && run_wrap "$W" --f-ac1; caught R35 "$(ny "no — the registry's account row has ai off")" "the account row's ai ignored"
build nokey; mkcopy R36 && run_wrap "$W" --f-ac1; caught R36 "$(ny 'no — no shopbot_ai_url and no claude key')" "no brain key ignored"
build; state owecent; mkcopy R37 && run_wrap "$W" --f-ac1; caught R37 "$(ny 'where accountOutstanding is above 0.01 (2)')" "a client owing nothing counted as owing"
mkcopy R38 && run_wrap "$W" --f-ac1; caught R38 "$(ny 'where accountOutstanding is above 0.01 (2)')" "0.01 counted as owing (BalanceSign's threshold not kept)"
state; mkcopy R39 && run_wrap "$W" --f-ac1; caught R39 "$(ny 'by status: done: 1 (done ones')" "every ai.reply event counted, not the accounts line's"
build reg-on nolog; mkcopy R40 && run_wrap "$W" --f-ac1; caught R40 "$(yn 'in effect: YES')" "the verified instances not read: a registry forStore cannot build read as in effect"
build shared; mkcopy R41 && run_wrap "$W" --f-ac1; caught R41 "$(ny '| from the settings | not in effect (if it were: its inbound goes to sales (the first department wins))')" "a department sharing an earlier one's instance printed as routed"
build reg-on shared sales-paused; mkcopy R42 && run_wrap "$W" --f-ac1; caught R42 "$(ny 'the registry refuses them (the sales row is paused')" "the registry's refusal of a shared instance ignored"
build nostore syncidle; mkcopy R43 && run_wrap "$W" --f-ac1; caught R43 "$(yn 'stored 2')" "an earlier run's stored count printed beside a run that read nothing"
build; chmod 000 "$D/kyc_config.json"; mkcopy R44 && run_wrap "$W" --f-ac1; chmod 644 "$D/kyc_config.json"
caught R44 "$(ny '— the settings were NOT read')" "the owner's line silent on settings that were not read"
echo "-- R45–R54 (round 2)"
state signzero; mkcopy R45 && run_wrap "$W" --owes 48904; caught R45 "$(yn 'the --owes client confirms the owing case')" "an --owes client said to confirm whatever its balance"
state; build fac1; mkcopy R46 && run_wrap "$W" --f-ac1; caught R46 "$(yn 'kampala-desk')" "the redirect's target not proved writable: routing()'s log falls back to stderr"
build; mkcopy R47 && run_wrap "$W" --f-ac1; caught R47 "$(ny '    account | account | active | ai on | department | from the settings | not in effect (if it were: routed)')" "the routed column printed as in effect with the registry off"
state bal1null; mkcopy R48 && run_wrap "$W" --f-ac1; caught R48 "$(ny '(1 with no balance: BalanceSign shows them unknown)')" "owing clients with no balance left out of the verdict"
state alonenobal; mkcopy R49 && run_wrap "$W" --f-ac1; caught R49 "$(yn 'RESULT: NOT SETTLED')" "a single record with no balance counted as a disagreement"
state nobal alone404; mkcopy R50 && run_wrap "$W" --f-ac1; caught R50 "$(ny 'uCRM requests this run: 3 GET')" "a client whose own read failed asked for again"
state; build imported; mkcopy R51 && run_wrap "$W" --f-ac1; caught R51 "$(ny '    account | 1 | 1 | 1 | 0')" "a message stored since 5 Dec but sent before it counted"
build quiet; mkcopy R52 && run_wrap "$W" --f-ac1; caught R52 "$(ny 'INCONCLUSIVE — no customer message on any line since 5 Dec')" "the old chat import (marketing) counted in the control"
mkcopy R53 && run_wrap "$W" --f-ac1; caught R53 "$(ny 'INCONCLUSIVE — no customer message on any line since 5 Dec')" "e-mail counted in the control"
mkcopy R54 && run_wrap "$W" --f-ac1; caught R54 "$(ny 'INCONCLUSIVE — no customer message on any line since 5 Dec')" "the website chat (web) counted in the control"
echo "-- R55–R61 (round 3)"
build tools-off ai-openai store-autoreply
mkcopy R55 && run_wrap "$W" --f-ac1; caught R55 "$(ny 'ai_shadow_compare: on (it only logs)')" "ai_shadow_compare read as off whatever it holds"
mkcopy R56 && run_wrap "$W" --f-ac1; caught R56 "$(ny 'ai_tools_token: not set (')" "ai_tools_token printed as set whatever it holds"
mkcopy R57 && run_wrap "$W" --f-ac1; caught R57 "$(ny 'so it answers at all: YES')" "the older path's wa_auto_reply_enabled ignored: it answers by either switch"
mkcopy R58 && run_wrap "$W" --f-ac1; caught R58 "$(ny 'the in-process brain: provider openai · its key NOT set')" "the settings' ai_provider ignored: the claude key read for an openai brain"
build; state balkey; mkcopy R59 && run_wrap "$W" --f-ac1; caught R59 "$(ny 'accountBalance negative 2 · zero 0 · positive 0 · absent or not a number 0')" "uCRM's balance key not read where accountBalance is absent"
state; SM="$(stat -c %a "$D/wa_sync_state.json")"; chmod 000 "$D/wa_sync_state.json"; mkcopy R60 && run_wrap "$W" --f-ac1; chmod "$SM" "$D/wa_sync_state.json"
caught R60 "$([ "$RC" != 3 ] && echo yes || echo no)" "a feed record that cannot be read printed as a plain line: the run exits 0"
build noevents; mkcopy R61 && run_wrap "$W" --f-ac1; caught R61 "$([ "$RC" != 3 ] && echo yes || echo no)" "a book with no events table printed as a plain line: the run exits 0"
echo "-- R62–R65 (round 4)"
build store-on sync-off; mkcopy R62 && run_wrap "$W" --f-ac1; caught R62 "$(ny 'its feed is off (wa_sync_enabled)')" "the store row's wa_sync_enabled ignored: the accounts channel read as fed while its feed is off"
build; rm "$D/wa_sync_state.json"; mkcopy R63 && run_wrap "$W" --f-ac1; caught R63 "$([ "$RC" = 3 ] && echo yes || echo no)" "no record: the feed never wrote one; read as NOT READ, the run exits 3"
build; state nocredit; mkcopy R64 && run_wrap "$W" --f-ac1; caught R64 "$(ny '(accountCredit absent on 2, taken as 0)')" "list rows with no accountCredit taken as 0 without saying so"
state neither; mkcopy R65 && run_wrap "$W" --f-ac1; caught R65 "$(ny '(1 fit neither: see above)')" "an owing client whose balance fits neither relation left out of the verdict's words"
echo "-- R66 (round 5)"
state; build; mkcopy R66 && run_wrap "$W" --f-ac1; caught R66 "$(yn 'kampala-late')" "the two reads of the table not one snapshot: a line created between them reaches routing() unmarked, which logs its id"
build; state
# ── the weakened copies of the wrapper ──
echo "-- X1–X8"
mkcopy X1 && run_wrap "$W" --owes 48901; caught X1 "$([ "$(stat -c %a "$LOGF")" != 600 ] && echo yes || echo no)" "the log readable by others"
mkcopy X2 && standin "$W" && run_wrap "$W" --owes 48901; caught X2 "$(yn '0700000399')" "no mask"
chown 0:0 "$D/plugin.sqlite3"; mkcopy X3 && run_wrap "$W" --owes 48901; chown 1000:1000 "$D/plugin.sqlite3"
caught X3 "$([ "$RC" != 1 ] && echo yes || echo no)" "a root-owned book read as root"
mkcopy X4 && run_wrap "$W" --owes 48901; caught X4 "$([ "$(grep -E ' php -d display_errors' "$SB/docker.log" | grep -c -- '-u 1000:1000')" = 0 ] && echo yes || echo no)" "the reader run as root"
mkcopy X5 && standin "$W" && run_wrap "$W" --owes 48901; caught X5 "$([ "$(grep -c 'err <digits>' <<< "$LOGT")" = 0 ] && echo yes || echo no)" "the reader's stderr not in the log"
mkcopy X6 && run_wrap "$W" --owes 0700000399
if [ "$RC" != 1 ]; then ok "X6 caught (an id with a leading 0 passed to the reader: exit $RC)"; else bad "X6 NOT caught (an id with a leading 0 still refused)"; fi
mkcopy X7 && run_wrap "$W" --f-ac1; caught X7 "$(yn '== N-AC1 ')" "--f-ac1 not passed to the reader: every reading run"
mkcopy X8 && run_wrap "$W" --f-ac1 --owes 48901
if [ "$RC" != 1 ]; then ok "X8 caught (--f-ac1 with a client passed to the reader: exit $RC)"; else bad "X8 NOT caught (--f-ac1 with a client still refused)"; fi
mkcopy X9 && run_wrap "$W" --f-ac1; caught X9 "$([ "$(basename "$LOGF" | grep -c '^account-answer-readings-f-ac1-')" = 0 ] && echo yes || echo no)" "the log not named for --f-ac1"

echo
echo "== harness: $PASS ok, $FAIL failed =="
[ "$FAIL" = 0 ] && echo "== ALL PASSED ==" || echo "== FAILURES =="
[ "$FAIL" = 0 ]
