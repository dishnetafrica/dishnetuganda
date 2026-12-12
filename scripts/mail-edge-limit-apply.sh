#!/usr/bin/env bash
#
# mail-edge-limit-apply.sh — edge protection, part 2: Traefik limits the requests that carry a password to the mail
# website, per visitor connection (root docs/mail-website-path-design-2026-12-12.md §7b). Run as root:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/mail-edge-limit-apply.sh
#
# Why: the website reaches Stalwart through relays that make every visitor loopback to it, and Stalwart never slows
# or bans loopback, so password guessing through https://mail.dishnetuganda.com is unlimited today.
#
# What it changes: ONE file, /etc/easypanel/traefik/config/traefik-mail.yml. It adds, and changes nothing else:
#   - a router `stalwart-auth` for mail.dishnetuganda.com, above the existing one, for the requests that carry a
#     password — Stalwart's sign-in (POST /api/auth…, which also carries the two-step code) and any request with Basic
#     authentication (how mail programs and the plugin's mailbox readers sign in) — to the same backend;
#   - a middleware `stalwart-auth-limit`: AVG per PERIOD per visitor with a burst of BURST, counted by the
#     connection Traefik sees (never by a header, so a forged X-Forwarded-For cannot dodge it). Over the limit Traefik
#     answers 429 itself; Stalwart's sign-in page then says "Temporary server failure" — wait two minutes and retry.
#   Not limited: the web screen, its token refresh (a refused refresh would sign the person out), Bearer requests.
#
# Before the YES it refuses unless the live file is exactly the one read on 12 Dec 19:24 UTC (sha256 de7586424217…);
# if any OTHER file Traefik reads mentions mail.dishnetuganda.com or the new names (another route would bypass or
# pre-empt the limit); unless Traefik publishes 443 in host mode (otherwise Traefik would not see each visitor's own
# address and everyone could share one allowance); and unless the website answers now (so a later failure is the
# change's, not an outage's).
# It keeps a copy of the live file OUTSIDE Traefik's folder (/root/dnb-mail/kept/, mode 600), writes the new file
# beside it as .tmp (Traefik loads only .yml/.yaml/.toml) and moves it into place; Traefik reloads it in about 2 s
# without a restart. Then it checks: the website still answers; Traefik logs no error about this file; 20 quick
# password-path requests without credentials meet Traefik's 429 after the burst; 10 more carrying a forged
# X-Forwarded-For still meet it (the same visitor); a Basic request is limited; a Bearer request and one with no
# credential are not. If any check fails it puts the
# kept copy back and says UNDONE. The test requests carry no usable password: GET /api/auth/… is not Stalwart's
# sign-in (that is POST), and the Basic one has no colon, sent to /.well-known/jmap, which never reads it. They spend
# this server's own allowance for about two minutes, so the plugin's mailbox readers may skip one run (they lose
# nothing and retry).
#
# The way back is its own command, scripts/mail-edge-limit-rollback.sh (never in the same paste as this one).
# The log: /root/dnb-mail/mail-edge-limit-apply-<UTC>.log, mode 600 — send back the LOG FILE (cat it).
# If the run is interrupted (Ctrl-C, the connection drops) after the change and before its checks finish, it puts the
# kept copy back. A run that was stopped some other way is reported as IN PLACE BUT NEVER VERIFIED on the next run.
# Exit: 0 applied and verified (or already applied and verified); 2 you did not type YES (nothing changed);
#       1 refused, undone, or never verified; 3 the undo itself failed (the log says how to put the kept copy back).
set -uo pipefail
umask 077

TDIR="${TRAEFIK_DIR:-/etc/easypanel/traefik/config}"
F="$TDIR/traefik-mail.yml"
PUBLIC="${STALWART_PUBLIC:-https://mail.dishnetuganda.com}"
HOSTNAME_="${MAIL_HOST:-mail.dishnetuganda.com}"
TSVC="${TRAEFIK_SERVICE:-easypanel-traefik}"
EXPECT_PRE="${EXPECT_PRE:-de7586424217}"          # the live file read by scripts/mail-path-readings.sh, 12 Dec 19:24 UTC
# Traefik 3.6's limiter refills 1 token per PERIOD/AVG and drops a bucket idle for 1+int(PERIOD/AVG) seconds (the
# ttl), which then comes back FULL — so the real ceiling is about BURST per ttl. AVG=1, PERIOD=2m, BURST=10: ttl 121 s,
# about 10 password requests per 2 minutes from one address (about 7,100 a day; unlimited today). A person's sign-in
# needs 2 to 6 (password, two-step code, retries); the mailbox readers 5 to 8 per 300 s tick, and the ttl must stay
# below that tick so each tick finds a full bucket — checked below.
AVG="${LIMIT_AVERAGE:-1}"; PERIOD="${LIMIT_PERIOD:-2m}"; BURST="${LIMIT_BURST:-10}"
SETTLE="${SETTLE_SECONDS:-8}"
LOG_DIR="${DNB_MAIL_LOG_DIR:-/root/dnb-mail}"; KEPT="$LOG_DIR/kept"

LOG=""
say() { printf '%s\n' "$*" | tee -a "${LOG:-/dev/null}"; }
refuse() { say "mail-edge-limit-apply: REFUSED — $*. Nothing was changed."; exit 1; }
[ "$#" -eq 0 ] || refuse "it takes no arguments"
for c in python3 curl sha256sum docker timeout cmp stat; do command -v "$c" >/dev/null 2>&1 || refuse "$c is not available here"; done
mkdir -p "$KEPT" && chmod 700 "$LOG_DIR" "$KEPT" || refuse "the folder $KEPT could not be made"
LOG="$LOG_DIR/mail-edge-limit-apply-$(date -u +%Y%m%dT%H%M%SZ).log"
( : > "$LOG" ) && chmod 600 "$LOG" || { LOG=""; refuse "the log file could not be made"; }
TMPD="$(mktemp -d)" || refuse "no temporary folder"
trap 'rm -rf "${TMPD:?}"' EXIT
done_log() { printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"; }

say "== mail-edge-limit-apply — $(date -u +%Y-%m-%dT%H:%M:%SZ) =="
say "  this script $(sha256sum "$0" | cut -c1-12)"
[ -f "$F" ] || refuse "$F is not here"
FMODE="$(stat -c %a "$F")" || refuse "the mode of $F could not be read"
PRE="$(sha256sum < "$F" | cut -c1-64)"
say "  the live route file: $(wc -c < "$F") bytes, sha256 ${PRE:0:12}"
case "$AVG:$BURST:$PERIOD" in [1-9]:[1-9]*:[1-9]m|[1-9]:[1-9]*:[1-9][0-9]m) ;; *) refuse "the limit $AVG per $PERIOD, burst $BURST is not of the expected form" ;; esac
TTL=$(( 1 + ${PERIOD%m} * 60 / AVG ))
[ "$BURST" -ge 8 ] && [ "$BURST" -le 20 ] && [ "$TTL" -lt 300 ] \
  || refuse "the limit $AVG per $PERIOD, burst $BURST does not leave the mailbox readers a full bucket each 300 s tick (ttl ${TTL} s)"
# the host as a whole name (webmail.dishnetuganda.com is a different site), or the new names
HOST_RE="(^|[^A-Za-z0-9.-])$(printf '%s' "$HOSTNAME_" | sed 's/[.]/[.]/g')|stalwart-auth"
# -R follows symbolic links, as Traefik does; Traefik matches the extension in any case
others="$(grep -RlE --include='*.[Yy][Mm][Ll]' --include='*.[Yy][Aa][Mm][Ll]' --include='*.[Tt][Oo][Mm][Ll]' "$HOST_RE" "$TDIR" 2>/dev/null)"; grc=$?
[ "$grc" -le 1 ] || refuse "the files in $TDIR could not be searched (grep exit $grc)"
others="$(printf '%s\n' "$others" | grep -vxF "$F")"
[ -z "$others" ] || refuse "another file Traefik reads mentions $HOSTNAME_ or stalwart-auth: $(printf '%s' "$others" | tr '\n' ' ')"
say "  no other file in $TDIR mentions $HOSTNAME_ or stalwart-auth"
# Traefik keys the limit on the address of the connection it accepts: only host-mode publishing gives it the visitor's
ports="$(timeout 30 docker service inspect "$TSVC" --format '{{range .Endpoint.Spec.Ports}}{{.PublishedPort}}/{{.Protocol}}={{.PublishMode}} {{end}}' 2>/dev/null </dev/null)" \
  || refuse "the Traefik service $TSVC could not be read"
case " $ports " in *" 443/tcp=host "*) ;; *) refuse "Traefik does not publish 443 in host mode (${ports:-nothing}): it would not see each visitor's own address" ;; esac
say "  Traefik publishes: ${ports}— 443 in host mode, so it sees each visitor's own address"
v6="$(timeout 10 getent ahostsv6 "$HOSTNAME_" 2>/dev/null | awk '{print $1}' | grep -v '^::ffff:' | sort -u | tr '\n' ' ')"
say "  IPv6 address of $HOSTNAME_: ${v6:-none found}$([ -n "$v6" ] && echo '(IPv6 visitors are counted per /64)')"
web0="$(curl -s -m 15 -o /dev/null -w '%{http_code}' "$PUBLIC/healthz/live")"; acc0="$(curl -s -m 15 -o /dev/null -w '%{http_code}' "$PUBLIC/account/")"
say "  the website now: /healthz/live $web0 · /account/ $acc0"
[ "$web0" = 200 ] && [ "$acc0" = 200 ] || refuse "the website does not answer 200 now, before any change — wait a minute and run again"

# Build the new file from the live one by asserted insertions; print the expected result's hash.
python3 - "$F" "$TMPD/new.yml" "$HOSTNAME_" "$AVG" "$BURST" "$PERIOD" > "$TMPD/build" 2>&1 <<'PY'
import sys
src, dst, host, avg, burst, period = sys.argv[1:7]
s = open(src, encoding="utf-8").read()
def need(cond, why):
    if not cond:
        print("BUILD-REFUSED " + why); sys.exit(3)
need(s.count("\n  services:\n") == 1, "the file does not have exactly one '  services:' line")
need("\n  middlewares:\n" not in s, "the file already has a middlewares section")
need("stalwart-auth" not in s, "the file already names stalwart-auth")
need("{{" not in s, "the file contains '{{' (Traefik renders every route file as a template)")
need(s.count('rule: "Host(`%s`)"' % host) == 1, "the file does not have exactly one router for %s" % host)
need(s.count("    stalwart-http:\n      rule: ") == 1, "the stalwart-http router is not where expected")
router = (
    "    stalwart-auth:\n"
    "      # Added 12 Dec 2026 by scripts/mail-edge-limit-apply.sh (edge protection): the requests that carry a password\n"
    "      # (Stalwart's sign-in POST /api/auth..., and any Basic authentication), limited per visitor connection.\n"
    # SINGLE-quoted: a double-quoted \s is a YAML error, and one YAML error makes Traefik reject the whole folder
    "      rule: 'Host(`%s`) && (PathPrefix(`/api/auth`) || HeaderRegexp(`Authorization`, `(?i)^\\s*basic\\s`))'\n"
    '      entryPoints: ["https"]\n'
    "      priority: 100\n"
    "      service: stalwart-http\n"
    '      middlewares: ["stalwart-auth-limit"]\n'
    "      tls:\n"
    "        certResolver: letsencrypt\n"
    "  middlewares:\n"
    "    stalwart-auth-limit:\n"
    "      rateLimit:\n"
    "        # counted per visitor connection (Traefik's RemoteAddr), never a header; IPv6 grouped per /64\n"
    "        average: %s\n"
    "        period: %s\n"
    "        burst: %s\n"
    "        sourceCriterion:\n"
    "          ipStrategy:\n"
    "            ipv6Subnet: 64\n"
) % (host, int(avg), period, int(burst))
new = s.replace("\n  services:\n", "\n" + router + "  services:\n", 1)
need(new.count("stalwart-auth") == 3 and new.count("stalwart-auth-limit") == 2 and "{{" not in new, "the insertion did not land once")
need(new.replace(router, "", 1) == s and new.count(router) == 1, "the new file is not the old one plus the insertion")
try:
    import yaml
    d = yaml.safe_load(new)
    r = d["http"]["routers"]; m = d["http"]["middlewares"]
    need(set(r) == {"webmail", "stalwart-http", "stalwart-auth"}, "routers are not exactly webmail, stalwart-http, stalwart-auth")
    need(r["stalwart-auth"]["service"] == "stalwart-http" and r["stalwart-auth"]["middlewares"] == ["stalwart-auth-limit"], "stalwart-auth is not wired as intended")
    rl = m["stalwart-auth-limit"]["rateLimit"]
    need(rl.get("sourceCriterion") == {"ipStrategy": {"ipv6Subnet": 64}} and rl["average"] == int(avg) and rl["burst"] == int(burst) and rl["period"] == period, "the limit is not as intended")
    need(r["stalwart-auth"]["rule"] == "Host(`%s`) && (PathPrefix(`/api/auth`) || HeaderRegexp(`Authorization`, `(?i)^\\s*basic\\s`))" % host, "the rule did not survive YAML as written")
    need(r["stalwart-auth"].get("tls", {}).get("certResolver") == "letsencrypt" and r["stalwart-auth"].get("entryPoints") == ["https"] and r["stalwart-auth"].get("priority") == 100, "tls, entrypoint or priority not as intended")
    need(d["http"]["services"] == yaml.safe_load(s)["http"]["services"], "services changed")
    print("YAML-CHECKED")
except ImportError:
    print("YAML-NOT-AVAILABLE")
open(dst, "w", encoding="utf-8").write(new)
print("BUILT")
PY
brc=$?
if ! grep -q '^BUILT$' "$TMPD/build"; then
  VER_KNOWN="$(ls -t "$KEPT"/traefik-mail.yml.*.verified 2>/dev/null | head -n1)"
  POST_KNOWN="$(ls -t "$KEPT"/traefik-mail.yml.*.post-limit.sha256 2>/dev/null | head -n1)"
  if [ -n "$VER_KNOWN" ] && [ "$(cat "$VER_KNOWN")" = "$PRE" ]; then
    say "RESULT: nothing changed — already applied and verified (the live file is the one this script wrote)"; done_log; exit 0
  fi
  if [ -n "$POST_KNOWN" ] && [ "$(cat "$POST_KNOWN")" = "$PRE" ]; then
    say "RESULT: IN PLACE BUT NEVER VERIFIED — an earlier run was stopped before its checks finished."
    say "  Run scripts/mail-edge-limit-rollback.sh (type ROLLBACK), then this script again."; done_log; exit 1
  fi
  refuse "the new file could not be built: $(sed -n 's/^BUILD-REFUSED //p' "$TMPD/build" | head -n1) (exit $brc)"
fi
say "  the new file: built from the live one plus $(diff "$F" "$TMPD/new.yml" | grep -c '^>') added lines; $(grep -q YAML-CHECKED "$TMPD/build" && echo 'checked as YAML' || echo 'YAML not checkable here (PyYAML missing); text checks passed')"
[ "${PRE:0:12}" = "$EXPECT_PRE" ] || refuse "the live file is not the one read on 12 Dec (sha256 ${PRE:0:12}, expected $EXPECT_PRE): someone changed it — send the readings again"
POST="$(sha256sum < "$TMPD/new.yml" | cut -c1-64)"

say ""
say "  About to change ONE file, $F — these lines are added, nothing else changes:"
diff "$F" "$TMPD/new.yml" | sed -n 's/^> /    + /p' | tee -a "$LOG"
say "  Traefik reloads it in about 2 s; nothing is restarted."
say "  Note: apps that send the password with EVERY request (calendar or contacts sync, JMAP or DAV programs) are"
say "  limited the same way: $BURST requests at once, then $AVG per $PERIOD."
printf '  Type YES to go ahead: '
read -r answer || answer=""
printf '%s\n' "  answer: $( [ "$answer" = YES ] && echo YES || echo '<not YES>')" >> "$LOG"
if [ "$answer" != YES ]; then say "RESULT: you did not type YES — nothing changed"; done_log; exit 2; fi

TS="$(date -u +%Y%m%dT%H%M%SZ)"; T0="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
KEEP="$KEPT/traefik-mail.yml.$TS.pre-limit"
cp -p "$F" "$KEEP" && chmod 600 "$KEEP" && [ "$(sha256sum < "$KEEP" | cut -c1-64)" = "$PRE" ] || refuse "the copy of the live file could not be kept"
say "  kept: $KEEP (sha256 ${PRE:0:12})"
put() { # FILE → the live file, via .tmp in the same folder, then mv (atomic); nothing moves unless the copy is exact
  cp -- "$1" "$F.tmp" && chmod "$FMODE" "$F.tmp" && cmp -s -- "$1" "$F.tmp" && mv -f -- "$F.tmp" "$F" && return 0
  rm -f -- "$F.tmp"; return 1
}
undo() { # put the kept copy back — and say so only if the live file IS the kept copy afterwards
  trap '' INT TERM HUP
  say "  undoing: $*"
  [ "$(sha256sum < "$F" | cut -c1-64)" = "$PRE" ] || put "$KEEP"
  local now; now="$(sha256sum < "$F" | cut -c1-64)"
  if [ "$now" = "$PRE" ]; then
    say "  the live file is the kept copy again (sha256 ${PRE:0:12})"
    say "RESULT: UNDONE — the route file is as it was (send the log)"; done_log; exit 1
  fi
  say "RESULT: UNDO FAILED — the live file is sha256 ${now:0:12}, NOT the kept copy. Put it back by hand: cp $KEEP $F"
  done_log; exit 3
}
trap 'undo "interrupted before the checks finished"' INT TERM HUP
put "$TMPD/new.yml" || undo "the new file could not be put in place"
[ "$(sha256sum < "$F" | cut -c1-64)" = "$POST" ] || undo "the live file is not the new one after the move"
printf '%s\n' "$POST" > "$KEPT/traefik-mail.yml.$TS.post-limit.sha256" || undo "the record of the new file could not be written"
say "  in place: sha256 ${POST:0:12}; waiting ${SETTLE} s for Traefik to reload"
sleep "$SETTLE"

# ── checks ───────────────────────────────────────────────────────────────────────────────────────────────────────────
timeout 60 docker service logs --since "$T0" "$TSVC" > "$TMPD/tlog" 2>&1 </dev/null || undo "Traefik's log could not be read (the checks need it)"
# only Traefik's own errors and warnings count (an access-log or debug line naming the router is not a problem)
grep -E ' (ERR|WRN|FTL|ERROR|WARN|FATAL) |level=(error|warn|warning|fatal)|"level":"(error|warn|warning|fatal)"' "$TMPD/tlog" \
  | grep -iE 'watcher callback|field not found|stalwart-auth|traefik-mail' > "$TMPD/terr"
terr="$(grep -c . "$TMPD/terr")"
say "  Traefik's log since the change: $(grep -c . "$TMPD/tlog") lines read, $terr errors or warnings about this file"
[ "$terr" = 0 ] || { cut -c1-200 "$TMPD/terr" | head -n 3 | sed 's/^/    /' | tee -a "$LOG"; undo "Traefik reported a problem with the new file"; }
web="$(curl -s -m 15 -o /dev/null -w '%{http_code}' "$PUBLIC/healthz/live")"; acc="$(curl -s -m 15 -o /dev/null -w '%{http_code}' "$PUBLIC/account/")"
say "  the website: /healthz/live $web · /account/ $acc"
[ "$web" = 200 ] && [ "$acc" = 200 ] || undo "the website does not answer as before"
probe() { # N [extra curl args...] → the status codes, one per line
  local n="$1" i=0; shift
  while [ "$i" -lt "$n" ]; do curl -s -m 10 -o /dev/null -w '%{http_code}\n' "$@"; i=$((i + 1)); done
}
probe 20 "$PUBLIC/api/auth/dnb-limit-probe" > "$TMPD/p1"
probe 10 -H "X-Forwarded-For: 192.0.2.77" "$PUBLIC/api/auth/dnb-limit-probe" > "$TMPD/p2"
# one more without the forged header, at once: refused if the allowance is still spent, so a p2 that passed means the
# header escaped; passed if something refilled every allowance mid-check (another Traefik reload)
again="$(curl -s -m 10 -o /dev/null -w '%{http_code}' "$PUBLIC/api/auth/dnb-limit-probe")"
# /.well-known/jmap answers 307 without reading Authorization; 'dGVzdA==' is "test", no colon, never a credential
basic="$(curl -s -m 10 -o /dev/null -w '%{http_code}' -H 'Authorization: Basic dGVzdA==' "$PUBLIC/.well-known/jmap")"
bearer="$(curl -s -m 10 -o /dev/null -w '%{http_code}' -H 'Authorization: Bearer dnb-limit-probe' "$PUBLIC/.well-known/jmap")"
plain="$(curl -s -m 10 -o /dev/null -w '%{http_code}' "$PUBLIC/.well-known/jmap")"
c1="$(grep -c '^429$' "$TMPD/p1")"; f1="$(head -n1 "$TMPD/p1")"; c2="$(grep -c '^429$' "$TMPD/p2")"
say "  20 sign-in-path requests without credentials: $(sort "$TMPD/p1" | uniq -c | awk '{printf "%s x %s  ", $1, $2}')(first: $f1)"
say "  10 more carrying a forged X-Forwarded-For: $(sort "$TMPD/p2" | uniq -c | awk '{printf "%s x %s  ", $1, $2}')· one more without it: $again"
say "  a Basic request now: $basic (429 expected: the same visitor) · a Bearer request: $bearer · none: $plain (anything but 429 expected)"
[ "$c1" -gt 0 ] || undo "nothing was limited: Traefik had not applied the new file ${SETTLE} s after the change, or ignored its router"
[ "$f1" != 429 ] && [ "$c1" -ge 5 ] || undo "the limit is not live as intended (first $f1, $c1 of 20 refused)"
if [ "$c2" -lt 8 ]; then  # a forged header escaped — or the allowance was refilled mid-check: tell them apart
  [ "$again" = 429 ] || undo "the allowance was refilled during the check (another Traefik reload?), so nothing is known yet — run again in a few minutes"
  undo "a forged X-Forwarded-For escaped the limit ($c2 of 10 refused)"
fi
[ "$basic" = 429 ] || undo "a Basic request was not limited ($basic)"
[ "$bearer" != 429 ] && [ "$plain" != 429 ] || undo "a request without a password was limited (Bearer $bearer, none $plain)"
printf '%s\n' "$POST" > "$KEPT/traefik-mail.yml.$TS.verified" || undo "the record of the verified file could not be written"
trap - INT TERM HUP
say "RESULT: APPLIED — password requests to the mail website are limited per visitor: $BURST at once, then $AVG per $PERIOD."
say "  This server's own allowance is spent for about two minutes; the plugin's mailbox readers may skip one run."
say "  Apps that send the password with every request (calendar or contacts sync) are limited the same way."
done_log
exit 0
