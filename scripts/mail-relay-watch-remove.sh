#!/usr/bin/env bash
#
# mail-relay-watch-remove.sh — the way back from scripts/mail-relay-watch-install.sh. Run as root, ONLY if the watcher
# has to go (never in the same paste as the install):
#
#   cd /opt/dishnet && bash scripts/mail-relay-watch-remove.sh
#
# After a typed ROLLBACK it stops and disables stalwart-relay-watch, keeps copies of its two files in
# /root/dnb-mail/kept/ (mode 600) and removes them. The two relays and everything else are left exactly as they are.
# The log: /root/dnb-mail/mail-relay-watch-remove-<UTC>.log, mode 600.
# Exit: 0 removed (or nothing to remove); 2 you did not type ROLLBACK (nothing changed); 1 refused.
set -uo pipefail
umask 077
SBIN="${SBIN_DIR:-/usr/local/sbin}"; UNITDIR="${SYSTEMD_DIR:-/etc/systemd/system}"
DST_SH="$SBIN/stalwart-relay-watch"; DST_UNIT="$UNITDIR/stalwart-relay-watch.service"
LOG_DIR="${DNB_MAIL_LOG_DIR:-/root/dnb-mail}"; KEPT="$LOG_DIR/kept"
LOG=""
say() { printf '%s\n' "$*" | tee -a "${LOG:-/dev/null}"; }
refuse() { say "mail-relay-watch-remove: REFUSED — $*. Nothing was changed."; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
command -v systemctl >/dev/null 2>&1 || refuse "systemctl is not available here"
mkdir -p "$KEPT" && chmod 700 "$LOG_DIR" "$KEPT" || refuse "the folder $KEPT could not be made"
LOG="$LOG_DIR/mail-relay-watch-remove-$(date -u +%Y%m%dT%H%M%SZ).log"
( : > "$LOG" ) && chmod 600 "$LOG" || { LOG=""; refuse "the log file could not be made"; }
say "== mail-relay-watch-remove — $(date -u +%Y-%m-%dT%H:%M:%SZ) =="
if [ ! -f "$DST_SH" ] && [ ! -f "$DST_UNIT" ]; then
  say "RESULT: nothing to remove — the watcher is not installed"; exit 0
fi
say "  About to stop and disable stalwart-relay-watch and remove $DST_SH and $DST_UNIT (copies kept in $KEPT)."
say "  The relays and everything else stay as they are."
printf '  Type ROLLBACK to go ahead: '
read -r answer || answer=""
printf '%s\n' "  answer: $( [ "$answer" = ROLLBACK ] && echo ROLLBACK || echo '<not ROLLBACK>')" >> "$LOG"
[ "$answer" = ROLLBACK ] || { say "RESULT: you did not type ROLLBACK — nothing changed"; exit 2; }
ts="$(date -u +%Y%m%dT%H%M%SZ)"
[ -f "$DST_SH" ] && cp -p "$DST_SH" "$KEPT/stalwart-relay-watch.$ts" && chmod 600 "$KEPT/stalwart-relay-watch.$ts"
[ -f "$DST_UNIT" ] && cp -p "$DST_UNIT" "$KEPT/stalwart-relay-watch.service.$ts" && chmod 600 "$KEPT/stalwart-relay-watch.service.$ts"
systemctl disable --now stalwart-relay-watch >/dev/null 2>&1
rm -f "${DST_SH:?}" "${DST_UNIT:?}"; systemctl daemon-reload >/dev/null 2>&1
say "  the watcher: $(systemctl is-active stalwart-relay-watch 2>/dev/null) · files present: $([ -e "$DST_SH" ] || [ -e "$DST_UNIT" ] && echo yes || echo no)"
say "  the relays: relay-a $(systemctl is-active stalwart-relay-a 2>/dev/null) · relay-b $(systemctl is-active stalwart-relay-b 2>/dev/null)"
say "RESULT: REMOVED — copies kept in $KEPT"
exit 0
