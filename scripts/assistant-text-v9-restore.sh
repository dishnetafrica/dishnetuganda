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
# you to type RESTORE: any other answer ends it with "nothing was changed", and it never takes a default. Only then
# does it write the kept text back (the file and the store row) and read it back identical.
#
# If Q (connection_quote_enabled) is on, it says so in capitals: v9's QUOTATIONS paragraph is written for a turn with
# no <<QUOTATION>>; outside a rollback, switch Q off first. It is never refused for it.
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

read -r -d '' PHP_STATUS <<'PHP'
require_once $argv[1] . "/lib/PluginConfig.php"; require_once $argv[1] . "/lib/ConnectionQuote.php";
$c = PluginConfig::read($argv[1], $argv[2]);
$t = trim((string)($c["bot_custom_instructions"] ?? ""));
echo "q=", ConnectionQuote::on($c, $argv[2]) ? "on" : "off", "\n", "bytes=", strlen($t), "\n", "sha=", hash("sha256", $t), "\n";
PHP

read -r -d '' PHP_RESTORE <<'PHP'
require_once $argv[1] . "/lib/PluginConfig.php";
[$v9, $v10] = [$argv[3], $argv[4]];
$t = trim((string)stream_get_contents(STDIN));
if (hash("sha256", $t) !== $v9) { echo "STOP: the kept v9 did not arrive intact (", strlen($t), " bytes); nothing was changed\n"; exit(1); }
$cur = trim((string)(PluginConfig::read($argv[1], $argv[2])["bot_custom_instructions"] ?? ""));
if (hash("sha256", $cur) !== $v10) { echo "STOP: the saved text changed while this ran (now sha256 ", substr(hash("sha256", $cur), 0, 12), "); nothing was changed\n"; exit(1); }
[$ok, $err] = PluginConfig::saveOverrides($argv[2], ["bot_custom_instructions" => $t]);
if (!$ok) { echo "FAILED: the save was refused (", $err, ")\n"; exit(1); }
$back = trim((string)(PluginConfig::read($argv[1], $argv[2])["bot_custom_instructions"] ?? ""));
echo "restored: bot_custom_instructions, ", strlen($back), " bytes, sha256 ", substr(hash("sha256", $back), 0, 12), "; read back ", $back === $t ? "identical: v9" : "DIFFERENT", "\n";
exit($back === $t ? 0 : 1);
PHP

refuse() { printf 'assistant-text-v9-restore: REFUSED — %s. Nothing was changed.\n' "$*"; exit 1; }
kv() { sed -n "s/^$1=//p" <<<"$2" | head -n1; }

main() {
  printf '== assistant text v10 → v9, the restore (root docs/76 §K step 2) — %s — %s ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$(hostname)"
  command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
  command -v sha256sum >/dev/null 2>&1 || refuse "sha256sum is not available here"
  if pgrep -f 'deploy-5\.18\.107\.sh' >/dev/null 2>&1; then refuse "a run of scripts/deploy-5.18.107.sh is going — wait until it has ended"; fi
  [ -r "$TTY_IN" ] && { : < "$TTY_IN"; } 2>/dev/null || refuse "it asks you to type RESTORE: run it in a terminal"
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

  local S Q BY SH
  S="$(docker exec -u "$OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PHP_STATUS" "$IN_CONTAINER" "$PDD" </dev/null)" || refuse "the settings could not be read"
  Q="$(kv q "$S")"; BY="$(kv bytes "$S")"; SH="$(kv sha "$S")"
  printf '  saved text  %s bytes, sha256 %s%s · Q %s · kept v9 %s (sha256 %s)\n' "${BY:-?}" "${SH:0:12}" "$( [ "$SH" = "$V9" ] && echo ' (v9)'; [ "$SH" = "$V10" ] && echo ' (v10)')" "${Q:-?}" "$KEPT" "${V9:0:12}"
  if [ "$SH" = "$V9" ]; then printf '  unchanged: the saved text is already v9\n'; return 0; fi
  [ "$SH" = "$V10" ] || refuse "the saved text is neither v10 nor v9 (sha256 ${SH:0:12}): it was changed since the v10 save — look at it first"
  [ "$Q" = on ] && printf '  Q IS ON: V9 IS WRITTEN FOR A TURN WITH NO <<QUOTATION>>. OUTSIDE A ROLLBACK OF 5.18.107, SWITCH Q OFF FIRST.\n'

  local ANS=""
  printf '  Type RESTORE to put v9 back, anything else to stop: '
  IFS= read -r ANS < "$TTY_IN" || ANS=""
  printf '\n'
  [ "$ANS" = "RESTORE" ] || { printf '  not confirmed: nothing was changed\n'; return 2; }

  docker exec -i -u "$OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PHP_RESTORE" "$IN_CONTAINER" "$PDD" "$V9" "$V10" < "$KEPT"
}

mkdir -p "$LOG_DIR" 2>/dev/null && chmod 700 "$LOG_DIR" 2>/dev/null || { echo "assistant-text-v9-restore: REFUSED — the folder $LOG_DIR could not be made. Nothing was changed."; exit 1; }
LOG="$LOG_DIR/assistant-text-v9-restore-$(date -u +%Y%m%dT%H%M%SZ).log"
main "$@" 2>&1 | tee -a "$LOG"
RC=${PIPESTATUS[0]}
chmod 600 "$LOG" 2>/dev/null
printf '  exit %s · this log: %s (mode 0600) — send back this LOG FILE, never a copy of the terminal\n' "$RC" "$LOG" | tee -a "$LOG"
exit "$RC"
