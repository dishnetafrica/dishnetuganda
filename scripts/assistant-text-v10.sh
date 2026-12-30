#!/usr/bin/env bash
#
# assistant-text-v10.sh — root docs/76 §K step 2 (Q, 5.18.107): the assistant's settings text (bot_custom_instructions)
# from v9 to v10. Run as root on the host, on its own, once K is on and before Q is switched on:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/assistant-text-v10.sh
#
# What v10 is: v9 (live since 23 Nov, sha256 fca936af7760…) with exactly the four edits of root docs/76 §K step 2 —
#   1. QUOTATIONS FOR A NEW STARLINK CONNECTION begins: when <<QUOTATION>> is offered, write it last and type no figure;
#      when the prompt says QUOTATION ALREADY SENT, give no figure and follow that block; only otherwise the rest;
#   2. in that paragraph, "quote that option in full and offer the other in one short line" becomes "give both options
#      in full even when the customer has already chosen one" (decision O11 (a));
#   3. DATA PLANS begins: when the prompt says QUOTATION ALREADY SENT, give no figure and follow that block;
#   4. NAME AND EMAIL gains: never in a reply that carries <<QUOTATION>>; ask in the next reply instead.
# The text itself is not in this file (this repository is public): the script reads the saved v9 from the server,
# applies the four edits there, each to an anchor that must occur exactly once, and saves only a result whose sha256
# is V10 below — byte for byte the text reviewed. Anything else stops it with nothing changed.
#
# It refuses, changing nothing, unless: the installed plugin is 5.18.107; no run of deploy-5.18.107.sh is going; the
# install is Uganda; ai_hardware_expert is on (§K: "if it is off … do not save v10"); K (quoted_no_prices_enabled) is
# on (§K's order); and the saved text is v9 — or already v10, which it reports and leaves.
#
# Before it saves, it keeps the v9 text it replaces in /root/dnb-sales/assistant-text-v9-kept.txt (mode 0600), read
# from the server and checked by its sha256. The save writes kyc_config.json (what the assistant reads) and mirrors it
# into the store row (what the settings screens read); both are read back and must be v10. The mirror can fail on its
# own (PluginConfig::mirrorToStore is best effort, e.g. a locked book): then it says so and exits 1, and running it again
# with the file already v10 saves v10 once more, to mirror it — never anything else. Only scripts/assistant-text-v9-restore.sh puts it back — its own command,
# never run with this one, and it asks you to type RESTORE. The text is never printed: sizes and sha256 prefixes only.
#
# Its log: /root/dnb-sales/assistant-text-v10-<UTC>.log (mode 0600) — send back the LOG FILE, never the terminal.
# Exit: 0 saved (or already v10), 1 refused or failed (nothing changed unless it says so).
set -uo pipefail
umask 077

PLUGIN="dishnet-hybrid-sudan"
CONTAINER="${UCRM_CONTAINER:-ucrm}"
IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"
PLUGINS_IN="$(dirname "$IN_CONTAINER")"
LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"
KEPT="$LOG_DIR/assistant-text-v9-kept.txt"
V9="fca936af7760d69e6ac2698e67e753f27fbe4864fc1693c04f5c3157667ec583"
V10="fb5bf654fb7f97305ac433dc2380e66ecf858a3ef37f2736f322c6c800d0bc2f"
EXPECTED_VERSION="5.18.107"

# The status: tenant, the three readings §K needs, and the saved text's sha256 — never the text.
read -r -d '' PHP_STATUS <<'PHP'
require_once $argv[1] . "/lib/PluginConfig.php"; require_once $argv[1] . "/lib/QuoteInPlay.php"; require_once $argv[1] . "/lib/ConnectionQuote.php";
$c = PluginConfig::read($argv[1], $argv[2]);
$t = trim((string)($c["bot_custom_instructions"] ?? ""));
$m = json_decode((string)@file_get_contents($argv[1] . "/manifest.json"), true);
$ver = is_array($m) ? (string)($m["information"]["version"] ?? $m["version"] ?? "") : "";
$ug = "no"; try { $ug = StaffJobsGate::applies($c, $argv[2]) ? "yes" : "no"; } catch (\Throwable $e) { $ug = "unread"; }
$ss = "absent"; if (is_file($argv[2] . "/plugin.sqlite3")) { try { require_once $argv[1] . "/lib/StoreInterface.php"; require_once $argv[1] . "/lib/JsonStore.php"; require_once $argv[1] . "/lib/SqliteStore.php";
  $r = SqliteStore::create($argv[2])->load("kyc_config.json"); $ss = hash("sha256", trim((string)((is_array($r) ? $r : [])["bot_custom_instructions"] ?? ""))); } catch (\Throwable $e) { $ss = "unread"; } }
echo "version=", $ver, "\n", "uganda=", $ug, "\n",
     "hw=", filter_var($c["ai_hardware_expert"] ?? false, FILTER_VALIDATE_BOOLEAN) ? "on" : "off", "\n",
     "k=", QuoteInPlay::on($c, $argv[2]) ? "on" : "off", "\n",
     "q=", ConnectionQuote::on($c, $argv[2]) ? "on" : "off", "\n",
     "sa=", filter_var($c["ai_sales_on_all_numbers"] ?? false, FILTER_VALIDATE_BOOLEAN) ? "on" : "off", "\n",
     "bytes=", strlen($t), "\n", "sha=", hash("sha256", $t), "\n", "store=", $ss, "\n";
PHP

# The saved text, raw, for the kept copy — stdout only, nothing else on it.
read -r -d '' PHP_DUMP <<'PHP'
require_once $argv[1] . "/lib/PluginConfig.php";
echo trim((string)(PluginConfig::read($argv[1], $argv[2])["bot_custom_instructions"] ?? ""));
PHP

# The save, in one of two modes. save: v9 on stdin (the kept file), the four edits, the result's sha256 against V10, the
# saved text read again and still v9, then PluginConfig::saveOverrides. mirror: the file already v10 and the store row
# not, so v10 (read from the file, checked by its sha256) is saved once more for saveOverrides to mirror it. Either way
# the file and the store row are read back and must both be v10.
read -r -d '' PHP_SAVE <<'PHP'
require_once $argv[1] . "/lib/PluginConfig.php";
[$v9, $v10, $mode] = [$argv[3], $argv[4], $argv[5]];
$storeText = function () use ($argv) {
    if (!is_file($argv[2] . "/plugin.sqlite3")) return null;
    try { require_once $argv[1] . "/lib/StoreInterface.php"; require_once $argv[1] . "/lib/JsonStore.php"; require_once $argv[1] . "/lib/SqliteStore.php";
          $r = SqliteStore::create($argv[2])->load("kyc_config.json"); return trim((string)((is_array($r) ? $r : [])["bot_custom_instructions"] ?? "")); }
    catch (\Throwable $e) { return null; }
};
$cur = trim((string)(PluginConfig::read($argv[1], $argv[2])["bot_custom_instructions"] ?? ""));
if ($mode === "mirror") {
    if (hash("sha256", $cur) !== $v10) { echo "STOP: the saved text is not v10 (now sha256 ", substr(hash("sha256", $cur), 0, 12), "); nothing was changed\n"; exit(1); }
    $n = $cur;
} else {
$t = trim((string)stream_get_contents(STDIN));
if (hash("sha256", $t) !== $v9) { echo "STOP: the kept v9 did not arrive intact (", strlen($t), " bytes); nothing was changed\n"; exit(1); }
$E = [
  ['QUOTATIONS FOR A NEW STARLINK CONNECTION. When you quote',
   'QUOTATIONS FOR A NEW STARLINK CONNECTION. When you are offered <<QUOTATION>>, write it as the last thing and type no figure; when the prompt says QUOTATION ALREADY SENT, give no figure and follow that block; only otherwise use the rest of this paragraph. When you quote'],
  ['if the customer has already chosen one plan or kit, quote that option in full and offer the other in one short line.',
   'give both options in full even when the customer has already chosen one.'],
  ['DATA PLANS. When a customer asks',
   'DATA PLANS. When the prompt says QUOTATION ALREADY SENT, give no figure and follow that block. When a customer asks'],
  ['record both exactly as typed.',
   'record both exactly as typed. Never in a reply that carries <<QUOTATION>>; ask in the next reply instead.'],
];
$n = $t;
foreach ($E as $i => [$a, $b]) {
    $k = substr_count($n, $a);
    if ($k !== 1) { echo "STOP: edit ", $i + 1, "'s anchor occurs ", $k, " time(s), not once; nothing was changed\n"; exit(1); }
    $n = str_replace($a, $b, $n);
}
if (hash("sha256", $n) !== $v10) { echo "STOP: the edited text is not the reviewed v10 (sha256 ", substr(hash("sha256", $n), 0, 12), "); nothing was changed\n"; exit(1); }
if (hash("sha256", $cur) !== $v9) { echo "STOP: the saved text changed while this ran (now sha256 ", substr(hash("sha256", $cur), 0, 12), "); nothing was changed\n"; exit(1); }
}
[$ok, $err] = PluginConfig::saveOverrides($argv[2], ["bot_custom_instructions" => $n]);
if (!$ok) { echo "FAILED: the save was refused (", $err, ")\n"; exit(1); }
$back = trim((string)(PluginConfig::read($argv[1], $argv[2])["bot_custom_instructions"] ?? ""));
$st = $storeText();
echo "saved: bot_custom_instructions, ", strlen($back), " bytes, sha256 ", substr(hash("sha256", $back), 0, 12), "; read back ", $back === $n ? "identical: v10" : "DIFFERENT",
     "; the store row ", $st === null ? "NOT READ" : ($st === $n ? "identical: v10" : "DIFFERENT (sha256 " . substr(hash("sha256", $st), 0, 12) . ")"), "\n";
if ($back === $n && $st !== $n) echo "  The file the assistant reads is v10; the copy the settings screens read is not. Run this command again: it saves v10 once more to mirror it.\n";
exit($back === $n && $st === $n ? 0 : 1);
PHP

refuse() { printf 'assistant-text-v10: REFUSED — %s. Nothing was changed.\n' "$*"; exit 1; }
kv() { sed -n "s/^$1=//p" <<<"$2" | head -n1; }

main() {
  printf '== assistant text v9 → v10 (root docs/76 §K step 2) — %s — %s ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(hostname)"
  command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
  command -v sha256sum >/dev/null 2>&1 || refuse "sha256sum is not available here"
  command -v pgrep >/dev/null 2>&1 || refuse "pgrep is not available here (it tells whether a deploy run is going)"
  if pgrep -f 'deploy-5\.18\.107\.sh' >/dev/null 2>&1; then refuse "a process naming scripts/deploy-5.18.107.sh is running (a run of it, or a program showing that file) — wait until it has ended"; fi
  docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/PluginConfig.php" </dev/null 2>/dev/null || refuse "the plugin is not installed in the '$CONTAINER' container"

  # The data directory and the book's owner, exactly as scripts/sales-followup.sh finds them; never <plugin>/data.
  local PDD OWNER
  PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
  if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
  [ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found"
  docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
  OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
  case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — the plugin's own user must own it" ;; esac
  local X=(docker exec -u "$OWNER" "$CONTAINER" php -d display_errors=stderr -r)

  local S; S="$("${X[@]}" "$PHP_STATUS" "$IN_CONTAINER" "$PDD" </dev/null)" || refuse "the settings could not be read"
  local VER UG HW K Q SA BY SH SS
  VER="$(kv version "$S")"; UG="$(kv uganda "$S")"; HW="$(kv hw "$S")"; K="$(kv k "$S")"; Q="$(kv q "$S")"; SA="$(kv sa "$S")"
  BY="$(kv bytes "$S")"; SH="$(kv sha "$S")"; SS="$(kv store "$S")"
  printf '  installed %s · Uganda %s · ai_hardware_expert %s · K %s · Q %s · sales on all numbers %s\n' "${VER:-?}" "${UG:-?}" "${HW:-?}" "${K:-?}" "${Q:-?}" "${SA:-?}"
  printf '  saved text  %s bytes, sha256 %s%s · the store row %s%s\n' "${BY:-?}" "${SH:0:12}" "$( [ "$SH" = "$V9" ] && echo ' (v9)'; [ "$SH" = "$V10" ] && echo ' (v10)')" "${SS:0:12}" "$( [ "$SS" = "$V9" ] && echo ' (v9)'; [ "$SS" = "$V10" ] && echo ' (v10)')"
  [ "$VER" = "$EXPECTED_VERSION" ] || refuse "the installed plugin is ${VER:-unread}, not $EXPECTED_VERSION"
  [ "$UG" = yes ] || refuse "this install does not read as Uganda (${UG:-unread})"
  case "$SH" in [0-9a-f]*) [ "${#SH}" -eq 64 ] || refuse "the saved text's sha256 could not be read" ;; *) refuse "the saved text's sha256 could not be read" ;; esac
  if [ "$SH" = "$V10" ]; then
    local KN; if [ -f "$KEPT" ] && [ "$(sha256sum < "$KEPT" | cut -c1-64)" = "$V9" ]; then KN=", and the v9 kept in $KEPT"; elif [ -e "$KEPT" ]; then KN=" — NOTE: $KEPT is NOT v9 by its sha256, so the restore would refuse"; else KN=" — NOTE: no kept v9 at $KEPT"; fi
    if [ "$SS" = "$V10" ]; then printf '  unchanged: the saved text is already v10, in the file and the store row%s\n' "$KN"; return 0; fi
    printf '  the file is v10 and the store row is not (%s): saving v10 once more, to mirror it%s\n' "${SS:0:12}" "$KN"
    docker exec -u "$OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PHP_SAVE" "$IN_CONTAINER" "$PDD" "$V9" "$V10" mirror </dev/null
    local MR=$?; [ "$MR" -le 1 ] || { printf '  FAILED: the mirror ended with exit %s — read the lines above\n' "$MR"; MR=1; }
    return "$MR"
  fi
  [ "$SH" = "$V9" ] || refuse "the saved text is not v9 (sha256 ${SH:0:12}): it was changed since 23 Nov — v10 is made only from v9"
  [ "$HW" = on ] || refuse "ai_hardware_expert is off — the quotation can never be offered (root docs/76 §K step 2: do not switch Q on, and do not save v10)"
  [ "$K" = on ] || refuse "K (quoted_no_prices_enabled) is off — §K's order is K, then Q with v10"

  # Keep v9: read it from the server into a file of mode 0600, check it by its sha256, and keep it under its own name.
  mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the folder $LOG_DIR could not be made"
  local TMP="$KEPT.new.$$"
  ( umask 077; "${X[@]}" "$PHP_DUMP" "$IN_CONTAINER" "$PDD" </dev/null > "$TMP" ) || { rm -f "$TMP"; refuse "the saved text could not be read for the kept copy"; }
  [ "$(sha256sum < "$TMP" | cut -c1-64)" = "$V9" ] || { rm -f "$TMP"; refuse "the text read for the kept copy is not v9"; }
  if [ -e "$KEPT" ]; then
    [ "$(sha256sum < "$KEPT" | cut -c1-64)" = "$V9" ] || { rm -f "$TMP"; refuse "$KEPT exists and is not v9 — look at it before anything else"; }
    rm -f "$TMP"; printf '  kept      v9 already in %s (mode %s), unchanged\n' "$KEPT" "$(stat -c %a "$KEPT")"
  else
    mv "$TMP" "$KEPT" && chmod 600 "$KEPT" || { rm -f "$TMP"; refuse "the kept copy could not be written"; }
    printf '  kept      v9 in %s (mode %s, %s bytes, sha256 %s)\n' "$KEPT" "$(stat -c %a "$KEPT")" "$(stat -c %s "$KEPT")" "${V9:0:12}"
  fi

  # The save, from the kept file.
  docker exec -i -u "$OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PHP_SAVE" "$IN_CONTAINER" "$PDD" "$V9" "$V10" save < "$KEPT"
  local RC=$?; [ "$RC" -le 1 ] || { printf '  FAILED: the save ended with exit %s — read the lines above\n' "$RC"; RC=1; }
  if [ "$RC" -eq 0 ]; then
    printf '  v10 is saved. Q (connection_quote_enabled) is %s.\n' "$Q"
    printf '  Should v9 ever be needed again (before a rollback of 5.18.107, or by your decision): scripts/assistant-text-v9-restore.sh,\n'
    printf '  its own command, never with any other; it asks you to type RESTORE.\n'
  fi
  return "$RC"
}

mkdir -p "$LOG_DIR" 2>/dev/null && chmod 700 "$LOG_DIR" 2>/dev/null || { echo "assistant-text-v10: REFUSED — the folder $LOG_DIR could not be made. Nothing was changed."; exit 1; }
LOG="$LOG_DIR/assistant-text-v10-$(date -u +%Y%m%dT%H%M%SZ).log"
main "$@" 2>&1 | tee -a "$LOG"
RC=${PIPESTATUS[0]}
chmod 600 "$LOG" 2>/dev/null
printf '  exit %s · this log: %s (mode 0600) — send back this LOG FILE, never a copy of the terminal\n' "$RC" "$LOG" | tee -a "$LOG"
exit "$RC"
