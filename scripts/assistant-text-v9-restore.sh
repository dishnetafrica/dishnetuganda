#!/usr/bin/env bash
#
# assistant-text-v9-restore.sh — ONLY IF NEEDED (before a rollback of 5.18.107, or by the owner's decision): puts the
# assistant's settings text (bot_custom_instructions) back from v10 to v9, from the copy scripts/assistant-text-v10.sh
# kept. Root docs/76 §K step 2. Run as root on the host, in a terminal, on its own — never pasted with any other
# command (CLAUDE.md "Always"; root docs/44 §16.9):
#
#   cd /opt/dishnet && bash scripts/assistant-text-v9-restore.sh
#
# It refuses, changing nothing, unless: no run of deploy-5.18.107.sh is going; it runs in a terminal; the kept file
# /root/dnb-sales/assistant-text-v9-kept.txt is v9 by its sha256 (fca936af7760…); and the saved text is v10 by its
# sha256 (fb5bf654fb7f…) — or already v9, which it reports and leaves. Its sha256 guards alone cannot stop a joint
# paste (right after the v10 save the saved text IS v10 and the kept file IS v9), so before it changes anything it asks
# you to type RESTORE: any other answer ends it with "nothing was changed", and it never takes a default. The question
# is written to the terminal itself, so it shows even through a pipe. Only then does it write the kept text back: the
# file (what the assistant reads) and, mirrored, the store row (what the settings screens read); both are read back
# and must be v9. If the mirror fails on its own (a locked book), it says so and exits 1; run it again: with the file
# already v9 and the store row not, it asks RESTORE again and saves v9 once more, to mirror it.
#
# If Q (connection_quote_enabled) is on, it says so in capitals: v9's QUOTATIONS paragraph is written for a turn with
# no <<QUOTATION>>; outside a rollback, switch Q off first. It is never refused for it. Q is read only where 5.18.107's
# lib/ConnectionQuote.php is installed ("n/a" otherwise), so the restore also works on a plain 5.18.106 tree.
# DNB_TTY_IN / DNB_TTY_OUT / DNB_SALES_LOG_DIR exist for the rehearsal only; never set them on the server.
#
# Its log: /root/dnb-sales/assistant-text-v9-restore-<UTC>.log (mode 0600) — send back the LOG FILE.
# Exit: 0 restored (or already v9), 1 refused or failed, 2 not confirmed (nothing changed).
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
TTY_IN="${DNB_TTY_IN:-/dev/tty}"
TTY_OUT="${DNB_TTY_OUT:-/dev/tty}"

read -r -d '' PHP_STATUS <<'PHP'
require_once $argv[1] . "/lib/PluginConfig.php";
$c = PluginConfig::read($argv[1], $argv[2]);
$t = trim((string)($c["bot_custom_instructions"] ?? ""));
$q = "n/a"; if (is_file($argv[1] . "/lib/ConnectionQuote.php")) { try { require_once $argv[1] . "/lib/ConnectionQuote.php"; $q = ConnectionQuote::on($c, $argv[2]) ? "on" : "off"; } catch (\Throwable $e) { $q = "unread"; } }
$ss = "absent"; if (is_file($argv[2] . "/plugin.sqlite3")) { try { require_once $argv[1] . "/lib/StoreInterface.php"; require_once $argv[1] . "/lib/JsonStore.php"; require_once $argv[1] . "/lib/SqliteStore.php";
  $r = SqliteStore::create($argv[2])->load("kyc_config.json"); $ss = hash("sha256", trim((string)((is_array($r) ? $r : [])["bot_custom_instructions"] ?? ""))); } catch (\Throwable $e) { $ss = "unread"; } }
echo "q=", $q, "\n", "bytes=", strlen($t), "\n", "sha=", hash("sha256", $t), "\n", "store=", $ss, "\n";
PHP

read -r -d '' PHP_RESTORE <<'PHP'
require_once $argv[1] . "/lib/PluginConfig.php";
[$v9, $v10, $mode] = [$argv[3], $argv[4], $argv[5]];
$storeText = function () use ($argv) {
    if (!is_file($argv[2] . "/plugin.sqlite3")) return null;
    try { require_once $argv[1] . "/lib/StoreInterface.php"; require_once $argv[1] . "/lib/JsonStore.php"; require_once $argv[1] . "/lib/SqliteStore.php";
          $r = SqliteStore::create($argv[2])->load("kyc_config.json"); return trim((string)((is_array($r) ? $r : [])["bot_custom_instructions"] ?? "")); }
    catch (\Throwable $e) { return null; }
};
$t = trim((string)stream_get_contents(STDIN));
if (hash("sha256", $t) !== $v9) { echo "STOP: the kept v9 did not arrive intact (", strlen($t), " bytes); nothing was changed\n"; exit(1); }
$cur = trim((string)(PluginConfig::read($argv[1], $argv[2])["bot_custom_instructions"] ?? ""));
$want = $mode === "mirror" ? $v9 : $v10;
if (hash("sha256", $cur) !== $want) { echo "STOP: the saved text changed while this ran (now sha256 ", substr(hash("sha256", $cur), 0, 12), "); nothing was changed\n"; exit(1); }
[$ok, $err] = PluginConfig::saveOverrides($argv[2], ["bot_custom_instructions" => $t]);
if (!$ok) { echo "FAILED: the save was refused (", $err, ")\n"; exit(1); }
$back = trim((string)(PluginConfig::read($argv[1], $argv[2])["bot_custom_instructions"] ?? ""));
$st = $storeText();
echo "restored: bot_custom_instructions, ", strlen($back), " bytes, sha256 ", substr(hash("sha256", $back), 0, 12), "; read back ", $back === $t ? "identical: v9" : "DIFFERENT",
     "; the store row ", $st === null ? "NOT READ" : ($st === $t ? "identical: v9" : "DIFFERENT (sha256 " . substr(hash("sha256", $st), 0, 12) . ")"), "\n";
if ($back === $t && $st !== $t) echo "  The file the assistant reads is v9; the copy the settings screens read is not. Run this command again: it saves v9 once more to mirror it.\n";
exit($back === $t && $st === $t ? 0 : 1);
PHP

refuse() { printf 'assistant-text-v9-restore: REFUSED — %s. Nothing was changed.\n' "$*"; exit 1; }
kv() { sed -n "s/^$1=//p" <<<"$2" | head -n1; }

main() {
  printf '== assistant text v10 → v9, the restore (root docs/76 §K step 2) — %s — %s ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(hostname)"
  command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
  command -v sha256sum >/dev/null 2>&1 || refuse "sha256sum is not available here"
  command -v pgrep >/dev/null 2>&1 || refuse "pgrep is not available here (it tells whether a deploy run is going)"
  if pgrep -f 'deploy-5\.18\.107\.sh' >/dev/null 2>&1; then refuse "a process naming scripts/deploy-5.18.107.sh is running (a run of it, or a program showing that file). If it is the rollback waiting at its ROLLBACK question, answer anything but ROLLBACK there — nothing has been changed by it — then run this, then the rollback again"; fi
  [ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse "it asks you to type RESTORE: run it in a terminal"
  [ -f "$KEPT" ] || refuse "no kept v9 at $KEPT — the v10 save keeps it; without it there is nothing to restore"
  [ "$(sha256sum < "$KEPT" | cut -c1-64)" = "$V9" ] || refuse "$KEPT is not v9 by its sha256"
  docker exec "$CONTAINER" test -f "$IN_CONTAINER/lib/PluginConfig.php" </dev/null 2>/dev/null || refuse "the plugin is not installed in the '$CONTAINER' container"

  local PDD OWNER
  PDD="$(docker exec "$CONTAINER" php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" 2>/dev/null </dev/null || true)"
  if [ -z "$PDD" ] && docker exec "$CONTAINER" test -f "$PLUGINS_IN/.$PLUGIN-data/plugin.sqlite3" </dev/null 2>/dev/null; then PDD="$PLUGINS_IN/.$PLUGIN-data"; fi
  [ -n "$PDD" ] && [ "${PDD%/}" != "$IN_CONTAINER/data" ] || refuse "the plugin's data directory could not be found"
  docker exec "$CONTAINER" test -f "$PDD/plugin.sqlite3" </dev/null 2>/dev/null || refuse "no book at the data directory"
  OWNER="$(docker exec "$CONTAINER" stat -c '%u:%g' "$PDD/plugin.sqlite3" 2>/dev/null </dev/null || true)"
  case "$OWNER" in ''|*[!0-9:]*) refuse "the book's owner could not be read" ;; 0:*) refuse "the book is root's — the plugin's own user must own it" ;; esac

  local S Q BY SH SS MODE
  S="$(docker exec -u "$OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PHP_STATUS" "$IN_CONTAINER" "$PDD" </dev/null)" || refuse "the settings could not be read"
  Q="$(kv q "$S")"; BY="$(kv bytes "$S")"; SH="$(kv sha "$S")"; SS="$(kv store "$S")"
  printf '  saved text  %s bytes, sha256 %s%s · the store row %s%s · Q %s · kept v9 %s (sha256 %s)\n' "${BY:-?}" "${SH:0:12}" "$( [ "$SH" = "$V9" ] && echo ' (v9)'; [ "$SH" = "$V10" ] && echo ' (v10)')" "${SS:0:12}" "$( [ "$SS" = "$V9" ] && echo ' (v9)'; [ "$SS" = "$V10" ] && echo ' (v10)')" "${Q:-?}" "$KEPT" "${V9:0:12}"
  MODE=restore
  if [ "$SH" = "$V9" ]; then
    if [ "$SS" = "$V9" ]; then printf '  unchanged: the saved text is already v9, in the file and the store row\n'; return 0; fi
    printf '  the file is v9 and the store row is not (%s): RESTORE saves v9 once more, to mirror it\n' "${SS:0:12}"
    MODE=mirror
  else
  [ "$SH" = "$V10" ] || refuse "the saved text is neither v10 nor v9 (sha256 ${SH:0:12}): it was changed since the v10 save — look at it first"
  fi
  [ "$Q" = on ] && printf '  Q IS ON: V9 IS WRITTEN FOR A TURN WITH NO <<QUOTATION>>. OUTSIDE A ROLLBACK OF 5.18.107, ANSWER ANYTHING BUT RESTORE NOW AND SWITCH Q OFF FIRST.\n'

  local ANS=""
  printf '  the question goes to your terminal: type RESTORE to put v9 back, anything else to stop\n'
  printf '  Type RESTORE to put v9 back, anything else to stop: ' > "$TTY_OUT"
  IFS= read -r ANS < "$TTY_IN" || ANS=""
  [ "$ANS" = "RESTORE" ] || { printf '  the answer was not RESTORE: not confirmed, nothing was changed\n'; return 2; }
  printf '  the answer was RESTORE\n'

  docker exec -i -u "$OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PHP_RESTORE" "$IN_CONTAINER" "$PDD" "$V9" "$V10" "$MODE" < "$KEPT"
  local RC=$?; [ "$RC" -le 1 ] || { printf '  FAILED: the restore ended with exit %s — read the lines above\n' "$RC"; RC=1; }
  return "$RC"
}

mkdir -p "$LOG_DIR" 2>/dev/null && chmod 700 "$LOG_DIR" 2>/dev/null || { echo "assistant-text-v9-restore: REFUSED — the folder $LOG_DIR could not be made. Nothing was changed."; exit 1; }
LOG="$LOG_DIR/assistant-text-v9-restore-$(date -u +%Y%m%dT%H%M%SZ).log"
main "$@" 2>&1 | tee -a "$LOG"
RC=${PIPESTATUS[0]}
chmod 600 "$LOG" 2>/dev/null
printf '  exit %s · this log: %s (mode 0600) — send back this LOG FILE, never a copy of the terminal\n' "$RC" "$LOG" | tee -a "$LOG"
exit "$RC"
