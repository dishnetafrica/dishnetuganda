#!/usr/bin/env bash
#
# mail-edge-limit-rollback.sh — the way back from scripts/mail-edge-limit-apply.sh: puts back the mail route file as
# it was before the limit. Run as root, ONLY if the limit has to go (never in the same paste as the apply):
#
#   cd /opt/dishnet && bash scripts/mail-edge-limit-rollback.sh
#
# It refuses unless the live /etc/easypanel/traefik/config/traefik-mail.yml is exactly the file the apply wrote (its
# recorded sha256): if anyone changed it since, nothing is overwritten. After a typed ROLLBACK it moves the kept copy
# back into place (via .tmp and mv; Traefik reloads in about 2 s), keeps the limited file in /root/dnb-mail/kept/, and
# checks that the website answers and Traefik logs no error about the file.
# The log: /root/dnb-mail/mail-edge-limit-rollback-<UTC>.log, mode 600.
# Exit: 0 rolled back and verified (or nothing to roll back); 2 you did not type ROLLBACK (nothing changed);
#       1 refused, or rolled back but not verified; 3 the file could not be put back (the log says how).
set -uo pipefail
umask 077
TDIR="${TRAEFIK_DIR:-/etc/easypanel/traefik/config}"; F="$TDIR/traefik-mail.yml"
PUBLIC="${STALWART_PUBLIC:-https://mail.dishnetuganda.com}"; TSVC="${TRAEFIK_SERVICE:-easypanel-traefik}"
SETTLE="${SETTLE_SECONDS:-8}"; LOG_DIR="${DNB_MAIL_LOG_DIR:-/root/dnb-mail}"; KEPT="$LOG_DIR/kept"
LOG=""
say() { printf '%s\n' "$*" | tee -a "${LOG:-/dev/null}"; }
refuse() { say "mail-edge-limit-rollback: REFUSED — $*. Nothing was changed."; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
mkdir -p "$KEPT" && chmod 700 "$LOG_DIR" "$KEPT" || refuse "the folder $KEPT could not be made"
LOG="$LOG_DIR/mail-edge-limit-rollback-$(date -u +%Y%m%dT%H%M%SZ).log"
( : > "$LOG" ) && chmod 600 "$LOG" || { LOG=""; refuse "the log file could not be made"; }
trap '[ -n "$LOG" ] && printf "\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n" "$LOG"' EXIT
say "== mail-edge-limit-rollback — $(date -u +%Y-%m-%dT%H:%M:%SZ) =="
[ -f "$F" ] || refuse "$F is not here"
FMODE="$(stat -c %a "$F")" || refuse "the mode of $F could not be read"
LIVE="$(sha256sum < "$F" | cut -c1-64)"
if ! grep -q 'stalwart-auth-limit' "$F"; then say "RESULT: nothing to roll back — the live file has no limit"; exit 0; fi
POSTF="$(ls -t "$KEPT"/traefik-mail.yml.*.post-limit.sha256 2>/dev/null | head -n1)"
[ -n "$POSTF" ] || refuse "no record of what the apply wrote is in $KEPT"
[ "$(cat "$POSTF")" = "$LIVE" ] || refuse "the live file (sha256 ${LIVE:0:12}) is not the one the apply wrote — someone changed it since"
PREF="${POSTF%.post-limit.sha256}.pre-limit"
[ -f "$PREF" ] || refuse "the kept copy $PREF is missing"
grep -q 'stalwart-auth' "$PREF" && refuse "the kept copy already names stalwart-auth"
PREH="$(sha256sum < "$PREF" | cut -c1-64)"
say "  About to put back $PREF (sha256 $(sha256sum < "$PREF" | cut -c1-12)) as $F."
say "  Traefik reloads it in about 2 s; nothing is restarted."
printf '  Type ROLLBACK to go ahead: '
read -r answer || answer=""
printf '%s\n' "  answer: $( [ "$answer" = ROLLBACK ] && echo ROLLBACK || echo '<not ROLLBACK>')" >> "$LOG"
[ "$answer" = ROLLBACK ] || { say "RESULT: you did not type ROLLBACK — nothing changed"; exit 2; }
T0="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
trap '' INT TERM HUP   # from here on, finish: a half-done rollback helps nobody
cp -p "$F" "$KEPT/traefik-mail.yml.$(date -u +%Y%m%dT%H%M%SZ).limited" && cp -- "$PREF" "$F.tmp" && chmod "$FMODE" "$F.tmp" \
  && cmp -s -- "$PREF" "$F.tmp" && mv -f -- "$F.tmp" "$F" || { rm -f -- "$F.tmp"; refuse "the kept copy could not be put back"; }
[ "$(sha256sum < "$F" | cut -c1-64)" = "$PREH" ] || { say "RESULT: NOT ROLLED BACK — the live file is not the kept copy. Put it back by hand: cp $PREF $F"; exit 3; }
say "  put back: sha256 ${PREH:0:12} (the kept copy); waiting ${SETTLE} s"
sleep "$SETTLE"
terr="unread"
if timeout 60 docker service logs --since "$T0" "$TSVC" > "$LOG_DIR/.rb-tlog.$$" 2>&1 </dev/null; then
  terr="$(grep -E ' (ERR|WRN|FTL|ERROR|WARN|FATAL) |level=(error|warn|warning|fatal)|"level":"(error|warn|warning|fatal)"' "$LOG_DIR/.rb-tlog.$$" \
    | grep -ciE 'watcher callback|field not found|stalwart-auth|traefik-mail')"
fi
rm -f "$LOG_DIR/.rb-tlog.$$"
web="$(curl -s -m 15 -o /dev/null -w '%{http_code}' "$PUBLIC/healthz/live")"
say "  Traefik's log since: ${terr:-0} errors or warnings about this file · the website: /healthz/live $web"
if [ "$web" = 200 ] && [ "${terr:-0}" = 0 ]; then say "RESULT: ROLLED BACK — the route file is as it was before the limit"; exit 0; fi
say "RESULT: ROLLED BACK BUT NOT VERIFIED — send the log"; exit 1
