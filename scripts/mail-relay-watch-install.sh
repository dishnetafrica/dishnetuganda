#!/usr/bin/env bash
#
# mail-relay-watch-install.sh — installs the relay watcher, so the mail website comes back by itself after the stalwart
# container restarts (root docs/mail-website-path-design-2026-12-12.md, "edge protection", part 1). Run as root:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/mail-relay-watch-install.sh
#
# It installs two files from this checkout — dishnet-mail/stalwart-relay-watch.sh as /usr/local/sbin/stalwart-relay-watch
# and dishnet-mail/stalwart-relay-watch.service as /etc/systemd/system/stalwart-relay-watch.service — after a typed YES,
# then enables and starts the service and checks that it runs and sees the relays current. It does not touch the two
# relays, the container, Stalwart or Traefik. Nothing restarts. If anything after the YES fails, it removes what it
# installed and says so.
#
# The way back is its own command, scripts/mail-relay-watch-remove.sh (never run together with this one).
# The log: /root/dnb-mail/mail-relay-watch-install-<UTC>.log, mode 600 — send back the LOG FILE (cat it).
# Exit: 0 installed and running (or already so); 2 you did not type YES (nothing changed); 1 refused or undone.
set -uo pipefail
umask 022

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
SRC_SH="$REPO/dishnet-mail/stalwart-relay-watch.sh"
SRC_UNIT="$REPO/dishnet-mail/stalwart-relay-watch.service"
SBIN="${SBIN_DIR:-/usr/local/sbin}"
UNITDIR="${SYSTEMD_DIR:-/etc/systemd/system}"
DST_SH="$SBIN/stalwart-relay-watch"; DST_UNIT="$UNITDIR/stalwart-relay-watch.service"
LOG_DIR="${DNB_MAIL_LOG_DIR:-/root/dnb-mail}"
SETTLE="${SETTLE_SECONDS:-15}"

LOG=""
say() { printf '%s\n' "$*" | tee -a "${LOG:-/dev/null}"; }
refuse() { say "mail-relay-watch-install: REFUSED — $*. Nothing was changed."; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
for c in systemctl docker nsenter ss pgrep sha256sum; do command -v "$c" >/dev/null 2>&1 || refuse "$c is not available here"; done
mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/mail-relay-watch-install-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || { LOG=""; refuse "the log file could not be made"; }

say "== mail-relay-watch-install — $(date -u +%Y-%m-%dT%H:%M:%SZ) =="
say "  this script $(sha256sum "$0" | cut -c1-12) · the checkout $(git -C "$REPO" rev-parse --short HEAD 2>/dev/null)"
[ -f "$SRC_SH" ] && [ -f "$SRC_UNIT" ] || refuse "the checkout lacks dishnet-mail/stalwart-relay-watch.sh or .service"
bash -n "$SRC_SH" || refuse "dishnet-mail/stalwart-relay-watch.sh does not parse"
H_SH="$(sha256sum < "$SRC_SH" | cut -c1-12)"; H_UNIT="$(sha256sum < "$SRC_UNIT" | cut -c1-12)"
for u in stalwart-relay-a stalwart-relay-b; do
  [ "$(systemctl is-enabled "$u" 2>/dev/null)" = enabled ] || refuse "$u is not an enabled service here (the watcher only makes sense beside it)"
done
docker inspect stalwart >/dev/null 2>&1 </dev/null || refuse "no container named stalwart"

# Already installed?
if [ -f "$DST_SH" ] || [ -f "$DST_UNIT" ]; then
  if [ "$(sha256sum < "$DST_SH" 2>/dev/null | cut -c1-12)" = "$H_SH" ] && [ "$(sha256sum < "$DST_UNIT" 2>/dev/null | cut -c1-12)" = "$H_UNIT" ] \
     && [ "$(systemctl is-active stalwart-relay-watch 2>/dev/null)" = active ]; then
    say "RESULT: nothing changed — already installed (script $H_SH, unit $H_UNIT) and running"
    printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"; exit 0
  fi
  refuse "a different stalwart-relay-watch is already installed ($DST_SH or $DST_UNIT); remove it first with scripts/mail-relay-watch-remove.sh"
fi

say "  the relays now: relay-a $(systemctl is-active stalwart-relay-a 2>/dev/null) · relay-b $(systemctl is-active stalwart-relay-b 2>/dev/null)"
say ""
say "  About to install and start ONE new service, stalwart-relay-watch:"
say "    $DST_SH   (from dishnet-mail/stalwart-relay-watch.sh, sha256 $H_SH)"
say "    $DST_UNIT   (sha256 $H_UNIT)"
say "  It restarts the two relays only when the stalwart container has restarted and they no longer reach it."
say "  Nothing else is changed and nothing is restarted now."
printf '  Type YES to go ahead: '
read -r answer || answer=""
printf '%s\n' "  answer: $( [ "$answer" = YES ] && echo YES || echo '<not YES>')" >> "$LOG"
if [ "$answer" != YES ]; then
  say "RESULT: you did not type YES — nothing changed"
  printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"; exit 2
fi

undo() {
  say "  undoing: $*"
  systemctl disable --now stalwart-relay-watch >/dev/null 2>&1
  rm -f "${DST_SH:?}" "${DST_UNIT:?}"; systemctl daemon-reload >/dev/null 2>&1
  say "RESULT: UNDONE — the watcher is not installed; the relays were not touched (send the log)"
  printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"; exit 1
}
install -m 0755 "$SRC_SH" "$DST_SH" && install -m 0644 "$SRC_UNIT" "$DST_UNIT" || undo "the files could not be written"
[ "$(sha256sum < "$DST_SH" | cut -c1-12)" = "$H_SH" ] && [ "$(sha256sum < "$DST_UNIT" | cut -c1-12)" = "$H_UNIT" ] || undo "the installed files differ from the checkout's"
say "  installed: $DST_SH ($H_SH), $DST_UNIT ($H_UNIT)"
systemctl daemon-reload || undo "systemctl daemon-reload failed"
systemctl enable --now stalwart-relay-watch >/dev/null 2>&1 || undo "the service could not be enabled and started"
sleep "$SETTLE"
act="$(systemctl is-active stalwart-relay-watch 2>/dev/null)"; en="$(systemctl is-enabled stalwart-relay-watch 2>/dev/null)"
first="$(journalctl -u stalwart-relay-watch --no-pager -o cat -n 20 2>/dev/null | grep -E '^stalwart-relay-watch:' | tail -n 3)"
say "  the watcher: $act, $en at boot"
printf '%s\n' "$first" | sed 's/^/    journal: /' | tee -a "$LOG"
[ "$act" = active ] && [ "$en" = enabled ] || undo "the watcher is not running ($act, $en)"
say "  the relays now: relay-a $(systemctl is-active stalwart-relay-a 2>/dev/null) · relay-b $(systemctl is-active stalwart-relay-b 2>/dev/null)"
say "RESULT: INSTALLED — stalwart-relay-watch is running and enabled at boot."
say "  To see it work: journalctl -u stalwart-relay-watch. It acts only after a restart of the stalwart container."
printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"
exit 0
