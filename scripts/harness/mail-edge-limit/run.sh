#!/usr/bin/env bash
# The rehearsal of scripts/mail-edge-limit-apply.sh and scripts/mail-edge-limit-rollback.sh: a temporary Traefik
# folder holding the live mail route file as read on 12 Dec (rebuilt byte for byte: 1130 bytes, sha256 de7586424217…),
# a fake Traefik (fake_traefik.py) that re-reads it on every request, and a fake `docker service logs`. Nothing of a
# server is touched.   bash scripts/harness/mail-edge-limit/run.sh [SCRIPTS_DIR]
# Prints one line per assertion and "N passed, M failed"; exit 0 only when none failed.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SD="${1:-$HERE/../..}"; SD="$(cd "$SD" && pwd)"
REPO="$(cd "$HERE/../../.." && pwd)"
W="$(mktemp -d)" || exit 2; [ -d "${W:?}" ] || exit 2
SRV=""
cleanup() { [ -n "$SRV" ] && kill "$SRV" 2>/dev/null; rm -rf "${W:?}"; }
trap cleanup EXIT
PASS=0; FAIL=0; APPLY_ENV=""
ok() { if [ "$1" = "1" ]; then PASS=$((PASS + 1)); echo "  ok   $2"; else FAIL=$((FAIL + 1)); echo "  FAIL $2"; fi; }
mkdir -p "$W/bin" "$W/traefik" "$W/logs"
# The live file as read on 12 Dec 19:24 UTC, frozen here (the repository's dishnet-mail/traefik-mail.yml has mirrored
# the live file AFTER the limit since 13 Dec, sha256 3681d1dc36de).
cp "$HERE/live-pre-limit-2026-12-12.yml" "$W/live.yml"
[ "$(sha256sum < "$W/live.yml" | cut -c1-12)" = de7586424217 ] || { echo "the rebuilt live file is not the one read on 12 Dec"; exit 2; }
cat > "$W/bin/docker" <<'X'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_DIR/docker.calls"
dm="$(cat "$FAKE_DIR/dmode" 2>/dev/null)"
if [ "$1 $2" = "service logs" ]; then
  case "$dm" in *logsfail*) echo "Error response from daemon: service easypanel-traefik not found"; exit 1 ;; esac
  cat "$FAKE_DIR/tlog" 2>/dev/null; exit 0
fi
if [ "$1 $2" = "service inspect" ]; then
  case "$dm" in *inspectfail*) exit 1 ;; *ingress*) echo "80/tcp=ingress 443/tcp=ingress "; exit 0 ;; esac
  echo "80/tcp=host 443/tcp=host "; exit 0
fi
exit 1
X
chmod +x "$W/bin/docker"
printf '#!/bin/sh\nexit 2\n' > "$W/bin/getent"; chmod +x "$W/bin/getent"   # no DNS lookups from the rehearsal
# a cp that fails on copies to *.tmp — all of them (cpfail=all) or all but the first (cpfail=after1) — leaving the target empty
cat > "$W/bin/cp" <<'X'
#!/usr/bin/env bash
last="${@: -1}"
case "$last" in *.tmp)
  m="$(cat "$FAKE_DIR/cpfail" 2>/dev/null)"; n="$(cat "$FAKE_DIR/cpcount" 2>/dev/null || echo 0)"; echo $((n + 1)) > "$FAKE_DIR/cpcount"
  if [ "$m" = all ] || { [ "$m" = after1 ] && [ "$n" -ge 1 ]; }; then : > "$last"; echo "cp: error writing '$last': No space left on device" >&2; exit 1; fi ;;
esac
exec /bin/cp "$@"
X
chmod +x "$W/bin/cp"
export PATH="$W/bin:$PATH" FAKE_DIR="$W"
PORT=$((20000 + RANDOM % 20000))
reset() { /bin/cp "$W/live.yml" "$W/traefik/traefik-mail.yml"; chmod 644 "$W/traefik/traefik-mail.yml"; : > "$W/tlog"; : > "$W/mode"; : > "$W/dmode"; : > "$W/cpfail"; rm -f "$W/cpcount"; rm -rf "${W:?}/logs"; mkdir -p "$W/logs"; restart_traefik; }
restart_traefik() {  # a fresh fake Traefik: empty buckets
  [ -n "$SRV" ] && kill "$SRV" 2>/dev/null && wait "$SRV" 2>/dev/null
  python3 -I "$HERE/fake_traefik.py" "$PORT" "$W/traefik/traefik-mail.yml" "$W/mode" & SRV=$!
  for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/healthz/live" && break; sleep 0.1; done
}
apply() { printf '%s\n' "$1" | env $APPLY_ENV TRAEFIK_DIR="$W/traefik" STALWART_PUBLIC="http://127.0.0.1:$PORT" DNB_MAIL_LOG_DIR="$W/logs" SETTLE_SECONDS=0 \
  bash "$SD/mail-edge-limit-apply.sh" > "$W/out" 2>&1; echo $? > "$W/rc"; LOGF="$(ls -t "$W/logs"/mail-edge-limit-apply-*.log 2>/dev/null | head -n1)"; }
rollback() { printf '%s\n' "$1" | env TRAEFIK_DIR="$W/traefik" STALWART_PUBLIC="http://127.0.0.1:$PORT" DNB_MAIL_LOG_DIR="$W/logs" SETTLE_SECONDS=0 \
  bash "$SD/mail-edge-limit-rollback.sh" > "$W/out" 2>&1; echo $? > "$W/rc"; }
has() { grep -qF -- "$1" "$W/out" && echo 1 || echo 0; }
rcis() { [ "$(cat "$W/rc")" = "$1" ] && echo 1 || echo 0; }
live_is() { [ "$(sha256sum < "$W/traefik/traefik-mail.yml" | cut -c1-12)" = "$1" ] && echo 1 || echo 0; }
nofiles() { ls "$W/traefik" | grep -qv '^traefik-mail.yml$' && echo 0 || echo 1; }

echo "A1 — the limit applied, YES typed"
reset; apply YES
ok "$(rcis 0)" "A1 exit 0"
ok "$(has 'RESULT: APPLIED')" "A1 APPLIED"
ok "$(python3 -c '
import sys, yaml
d = yaml.safe_load(open(sys.argv[1])); old = yaml.safe_load(open(sys.argv[2]))
r = d["http"]["routers"]["stalwart-auth"]; m = d["http"]["middlewares"]["stalwart-auth-limit"]["rateLimit"]
ok = (r["priority"] == 100 and r["service"] == "stalwart-http" and r["tls"] == {"certResolver": "letsencrypt"} and r["entryPoints"] == ["https"]
      and m == {"average": 1, "period": "2m", "burst": 10, "sourceCriterion": {"ipStrategy": {"ipv6Subnet": 64}}}
      and d["http"]["services"] == old["http"]["services"]
      and {k: v for k, v in d["http"]["routers"].items() if k != "stalwart-auth"} == old["http"]["routers"])
print(1 if ok else 0)' "$W/traefik/traefik-mail.yml" "$W/live.yml")" "A1 the new file: the router and the limit as intended, everything old unchanged"
ok "$(grep -qF "HeaderRegexp(\`Authorization\`, \`(?i)^\\s*basic\\s\`)" "$W/traefik/traefik-mail.yml" && grep -q "^      rule: 'Host" "$W/traefik/traefik-mail.yml" && echo 1 || echo 0)" "A1 the rule is single-quoted and matches Basic after spaces"
ok "$(cmp -s "$W/live.yml" "$(ls "$W/logs/kept"/traefik-mail.yml.*.pre-limit | head -n1)" && echo 1 || echo 0)" "A1 the live file kept, identical, outside Traefik's folder"
ok "$([ "$(stat -c %a "$(ls "$W/logs/kept"/traefik-mail.yml.*.pre-limit | head -n1)")" = 600 ] && echo 1 || echo 0)" "A1 the kept copy is mode 600"
ok "$(nofiles)" "A1 no other file left in Traefik's folder (no .tmp, no backup)"
ok "$(has '20 sign-in-path requests without credentials: 10 x 404  10 x 429  (first: 404)')" "A1 the limit proved: 10 through, then 429"
ok "$(has '10 more carrying a forged X-Forwarded-For: 10 x 429  · one more without it: 429')" "A1 a forged X-Forwarded-For does not escape"
ok "$(has 'a Basic request now: 429')" "A1 Basic is limited"
ok "$(has 'a Bearer request: 307 · none: 307')" "A1 Bearer and no password are not limited"
ok "$(has 'no other file in')" "A1 checked that no other file routes the mail site"
ok "$([ "$(stat -c %a "$LOGF")" = 600 ] && echo 1 || echo 0)" "A1 the log is mode 600"
ok "$(grep -qE '^(service (update|rm|scale)|restart|stop|kill|rm|exec|run)' "$W/docker.calls" 2>/dev/null && echo 0 || echo 1)" "A1 docker only reads Traefik's log"

echo "A2 — run again: already applied, nothing changed"
POSTH="$(sha256sum < "$W/traefik/traefik-mail.yml" | cut -c1-12)"; apply YES
ok "$(rcis 0)" "A2 exit 0"; ok "$(has 'already applied')" "A2 already applied"; ok "$(live_is "$POSTH")" "A2 the file is unchanged"

echo "R1 — the rollback"
rollback no
ok "$(rcis 2)" "R1 anything but ROLLBACK: exit 2"; ok "$(live_is "$POSTH")" "R1 nothing changed then"
rollback ROLLBACK
ok "$(rcis 0)" "R1 exit 0"; ok "$(has 'RESULT: ROLLED BACK')" "R1 ROLLED BACK"
ok "$(live_is de7586424217)" "R1 the live file is exactly the one read on 12 Dec again"
ok "$(nofiles)" "R1 no other file left in Traefik's folder"
rollback ROLLBACK
ok "$(has 'nothing to roll back')" "R1 a second rollback has nothing to do"

echo "R2 — the rollback refuses when the file changed since the apply"
reset; apply YES; echo "# hand edit" >> "$W/traefik/traefik-mail.yml"; H2="$(sha256sum < "$W/traefik/traefik-mail.yml" | cut -c1-12)"; rollback ROLLBACK
ok "$(rcis 1)" "R2 exit 1"; ok "$(has 'is not the one the apply wrote')" "R2 refused"; ok "$(live_is "$H2")" "R2 nothing overwritten"

echo "A3 — anything but YES changes nothing"
reset; apply yes
ok "$(rcis 2)" "A3 exit 2"; ok "$(live_is de7586424217)" "A3 the file unchanged"; ok "$([ -d "$W/logs/kept" ] && ls "$W/logs/kept" | grep -q pre-limit && echo 0 || echo 1)" "A3 nothing kept (nothing done)"

echo "A4 — the live file is not the one read on 12 Dec: refused"
reset; sed -i 's/priority: 10$/priority: 11/' "$W/traefik/traefik-mail.yml"; H4="$(sha256sum < "$W/traefik/traefik-mail.yml" | cut -c1-12)"; apply YES
ok "$(rcis 1)" "A4 exit 1"; ok "$(has 'is not the one read on 12 Dec')" "A4 refused"; ok "$(live_is "$H4")" "A4 unchanged"

echo "A5 — Traefik reports a problem with the file: undone"
reset; printf 'time="x" level=error msg="Error occurred during watcher callback: traefik-mail.yml: field not found"\n' > "$W/tlog"; apply YES
ok "$(rcis 1)" "A5 exit 1"; ok "$(has 'RESULT: UNDONE')" "A5 UNDONE"; ok "$(live_is de7586424217)" "A5 the file is back"; ok "$(nofiles)" "A5 nothing left behind"

echo "A6 — the router fails open (Traefik ignores it): undone"
reset; echo nolimit > "$W/mode"; apply YES
ok "$(rcis 1)" "A6 exit 1"; ok "$(has 'nothing was limited')" "A6 caught"; ok "$(live_is de7586424217)" "A6 the file is back"

echo "A6b — the very first request is already refused (an allowance spent before the check): undone"
reset; echo prespent > "$W/mode"; apply YES
ok "$(rcis 1)" "A6b exit 1"; ok "$(has 'the limit is not live as intended (first 429')" "A6b caught"; ok "$(live_is de7586424217)" "A6b the file is back"

echo "A7 — a limiter keyed on X-Forwarded-For: undone"
reset; echo xffkey > "$W/mode"; apply YES
ok "$(rcis 1)" "A7 exit 1"; ok "$(has 'a forged X-Forwarded-For escaped the limit')" "A7 caught"; ok "$(live_is de7586424217)" "A7 the file is back"

echo "A8 — the website breaks once the router is there: undone"
reset; echo brokenaccount > "$W/mode"; apply YES
ok "$(rcis 1)" "A8 exit 1"; ok "$(has 'the website does not answer as before')" "A8 caught"; ok "$(live_is de7586424217)" "A8 the file is back"

echo "A9 — another file Traefik reads routes the mail site: refused before the YES"
reset; mkdir -p "$W/traefik/sub"; printf 'http:\n  routers:\n    other:\n      rule: "Host(`mail.dishnetuganda.com`)"\n' > "$W/traefik/sub/other.yml"; apply YES
ok "$(rcis 1)" "A9 exit 1"; ok "$(has 'another file Traefik reads mentions')" "A9 refused"; ok "$([ "$(has 'Type YES')" = 0 ] && echo 1 || echo 0)" "A9b the question was never asked" ; ok "$(live_is de7586424217)" "A9 unchanged"
rm -rf "${W:?}/traefik/sub"
echo "A9c — a file routing only webmail.dishnetuganda.com is not mistaken for the mail site"
reset; printf 'http:\n  routers:\n    wm:\n      rule: "Host(`webmail.dishnetuganda.com`)"\n' > "$W/traefik/zz-webmail.yml"; apply no
ok "$(rcis 2)" "A9c reached the question (exit 2 on no)"; ok "$(has 'no other file in')" "A9c no other file counted"
rm -f "$W/traefik/zz-webmail.yml"

echo "A9d — the search itself fails: refused, never counted as nothing found"
reset; APPLY_ENV="MAIL_HOST=mail(.dishnetuganda.com"; apply YES; APPLY_ENV=""
ok "$(rcis 1)" "A9d exit 1"; ok "$(has 'could not be searched')" "A9d refused"; ok "$(live_is de7586424217)" "A9d unchanged"

echo "A9e — another route file that is only a symbolic link: still found (Traefik follows links)"
reset; mkdir -p "$W/elsewhere"; printf 'http:\n  routers:\n    other:\n      rule: "Host(`mail.dishnetuganda.com`)"\n' > "$W/elsewhere/other.yml"; ln -s "$W/elsewhere/other.yml" "$W/traefik/zz-other.yml"; apply YES
ok "$(rcis 1)" "A9e exit 1"; ok "$(has 'another file Traefik reads mentions')" "A9e refused"; ok "$(live_is de7586424217)" "A9e unchanged"
rm -f "$W/traefik/zz-other.yml"; rm -rf "${W:?}/elsewhere"

echo "A10 — a period whose ttl would outlast the readers' 300 s tick: refused"
reset; APPLY_ENV="LIMIT_PERIOD=5m"; apply YES; APPLY_ENV=""
ok "$(rcis 1)" "A10 exit 1"; ok "$(has 'does not leave the mailbox readers a full bucket')" "A10 refused"; ok "$(live_is de7586424217)" "A10 unchanged"

echo "A11 — Basic not limited (only the path branch works): undone"
reset; echo nobasic > "$W/mode"; apply YES
ok "$(rcis 1)" "A11 exit 1"; ok "$(has 'a Basic request was not limited')" "A11 caught"; ok "$(live_is de7586424217)" "A11 the file is back"

echo "A13 — a rule that limits every request (no password too): undone"
reset; echo limitall > "$W/mode"; apply YES
ok "$(rcis 1)" "A13 exit 1"; ok "$(has 'a request without a password was limited')" "A13 caught"; ok "$(live_is de7586424217)" "A13 the file is back"

echo "A14 — an access-log or debug line naming the router is not a problem"
reset; printf '%s\n' 'easypanel-traefik.1.x@h | 203.0.113.9 - - [12/Dec/2026:20:00:00 +0000] "POST /api/auth HTTP/2.0" 200 9 "-" "-" 1 "stalwart-auth@file" "http://172.17.0.1:8092" 3ms' 'easypanel-traefik.1.x@h | 2026-12-12T20:00:00Z DBG Creating middleware middlewareName=stalwart-auth-limit@file' > "$W/tlog"; apply YES
ok "$(rcis 0)" "A14 exit 0"; ok "$(has 'RESULT: APPLIED')" "A14 APPLIED"; ok "$(has '2 lines read, 0 errors or warnings')" "A14 lines read, none counted"

echo "A15 — Traefik's log cannot be read: undone, never 'clean'"
reset; echo logsfail > "$W/dmode"; apply YES
ok "$(rcis 1)" "A15 exit 1"; ok "$(has "Traefik's log could not be read")" "A15 caught"; ok "$(live_is de7586424217)" "A15 the file is back"

echo "A16 — Traefik cannot be read, or publishes 443 through the swarm ingress: refused before the YES"
reset; echo inspectfail > "$W/dmode"; apply YES
ok "$(rcis 1)" "A16 exit 1 (cannot read)"; ok "$(has 'could not be read')" "A16 refused (cannot read)"; ok "$(live_is de7586424217)" "A16 unchanged"
reset; echo ingress > "$W/dmode"; apply YES
ok "$(rcis 1)" "A16b exit 1 (ingress)"; ok "$(has 'does not publish 443 in host mode')" "A16b refused (ingress)"; ok "$([ "$(has 'Type YES')" = 0 ] && echo 1 || echo 0)" "A16b the question was never asked"

echo "A17 — the website is already down before any change: refused, nothing kept"
reset; echo down > "$W/mode"; apply YES
ok "$(rcis 1)" "A17 exit 1"; ok "$(has 'does not answer 200 now, before any change')" "A17 refused"; ok "$([ -d "$W/logs/kept" ] && ls "$W/logs/kept" | grep -q pre-limit && echo 0 || echo 1)" "A17 nothing kept"

echo "A18 — the allowance is refilled mid-check (another reload): undone with that reason, not a false header finding"
reset; echo midreset > "$W/mode"; apply YES
ok "$(rcis 1)" "A18 exit 1"; ok "$(has 'refilled during the check')" "A18 the right reason"; ok "$([ "$(has 'forged X-Forwarded-For escaped')" = 0 ] && echo 1 || echo 0)" "A18 no false header finding"; ok "$(live_is de7586424217)" "A18 the file is back"

echo "A19 — interrupted (TERM) after the change, before the checks finished: undone"
reset
( printf 'YES\n' | env TRAEFIK_DIR="$W/traefik" STALWART_PUBLIC="http://127.0.0.1:$PORT" DNB_MAIL_LOG_DIR="$W/logs" SETTLE_SECONDS=4 \
    bash "$SD/mail-edge-limit-apply.sh" > "$W/out" 2>&1; echo $? > "$W/rc" ) &
bgp=$!
for _ in $(seq 100); do grep -q 'waiting 4 s' "$W/out" 2>/dev/null && break; sleep 0.1; done
pkill -TERM -f "bash $SD/mail-edge-limit-apply.sh" ; wait "$bgp"
ok "$(rcis 1)" "A19 exit 1"; ok "$(has 'interrupted before the checks finished')" "A19 the reason"; ok "$(has 'RESULT: UNDONE')" "A19 UNDONE"; ok "$(live_is de7586424217)" "A19 the file is back"

echo "A20 — a run stopped some other way (no verified record): the next run says NEVER VERIFIED, changes nothing"
reset; apply YES; rm -f "$W/logs/kept"/*.verified; H20="$(sha256sum < "$W/traefik/traefik-mail.yml" | cut -c1-12)"; apply YES
ok "$(rcis 1)" "A20 exit 1"; ok "$(has 'IN PLACE BUT NEVER VERIFIED')" "A20 said so"; ok "$(live_is "$H20")" "A20 unchanged"

echo "A21 — the copy to .tmp fails (disk full): nothing empty goes live"
reset; echo all > "$W/cpfail"; apply YES
ok "$(rcis 1)" "A21 exit 1"; ok "$(has 'RESULT: UNDONE')" "A21 UNDONE"; ok "$(live_is de7586424217)" "A21 the live file is the old one, not empty"; ok "$(nofiles)" "A21 no .tmp left"

echo "A22 — the undo's own copy fails: UNDO FAILED (exit 3), never a false UNDONE"
reset; echo after1 > "$W/cpfail"; echo brokenaccount > "$W/mode"; apply YES
ok "$(rcis 3)" "A22 exit 3"; ok "$(has 'RESULT: UNDO FAILED')" "A22 said so"; ok "$(has 'Put it back by hand: cp ')" "A22 says how"; ok "$([ "$(has 'RESULT: UNDONE')" = 0 ] && echo 1 || echo 0)" "A22 no false UNDONE"; ok "$([ -s "$W/traefik/traefik-mail.yml" ] && echo 1 || echo 0)" "A22 the live file is not empty"

echo "R3 — the rollback's copy fails: refused, the limited file stays (never empty)"
reset; apply YES; H3="$(sha256sum < "$W/traefik/traefik-mail.yml" | cut -c1-12)"; echo all > "$W/cpfail"; rollback ROLLBACK
ok "$(rcis 1)" "R3 exit 1"; ok "$(has 'could not be put back')" "R3 refused"; ok "$(live_is "$H3")" "R3 the limited file is still live"; ok "$(nofiles)" "R3 no .tmp left"
: > "$W/cpfail"

echo "R4 — the rollback when Traefik's log cannot be read: NOT VERIFIED, never 'clean'"
reset; apply YES; echo logsfail > "$W/dmode"; rollback ROLLBACK
ok "$(rcis 1)" "R4 exit 1"; ok "$(has 'ROLLED BACK BUT NOT VERIFIED')" "R4 said so"; ok "$(live_is de7586424217)" "R4 the file is back"

echo "A12 — the fake's idle reset: after its ttl a drained visitor gets the burst back (instrument check)"
reset; APPLY_ENV="LIMIT_PERIOD=1m LIMIT_AVERAGE=9"; apply YES; APPLY_ENV=""
ok "$(rcis 0)" "A12 applied with average 9 per 1m (ttl 7 s)"
sleep 8; n200=0; for i in $(seq 12); do c="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/api/auth/x")"; [ "$c" = 404 ] && n200=$((n200+1)); done
ok "$([ "$n200" = 10 ] && echo 1 || echo 0)" "A12 a full burst of 10 again after the ttl ($n200 of 12 through)"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
