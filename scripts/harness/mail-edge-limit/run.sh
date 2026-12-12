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
# The live file as read on 12 Dec: the repository's dishnet-mail/traefik-mail.yml with the backend port 8092.
sed 's/8090/8092/' "$REPO/dishnet-mail/traefik-mail.yml" > "$W/live.yml"
[ "$(sha256sum < "$W/live.yml" | cut -c1-12)" = de7586424217 ] || { echo "the rebuilt live file is not the one read on 12 Dec"; exit 2; }
cat > "$W/bin/docker" <<'X'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_DIR/docker.calls"
[ "$1 $2" = "service logs" ] && { cat "$FAKE_DIR/tlog" 2>/dev/null; exit 0; }
exit 1
X
chmod +x "$W/bin/docker"
export PATH="$W/bin:$PATH" FAKE_DIR="$W"
PORT=$((20000 + RANDOM % 20000))
reset() { cp "$W/live.yml" "$W/traefik/traefik-mail.yml"; : > "$W/tlog"; : > "$W/mode"; rm -rf "${W:?}/logs"; mkdir -p "$W/logs"; restart_traefik; }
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
ok "$(has '10 more carrying a forged X-Forwarded-For: 10 x 429')" "A1 a forged X-Forwarded-For does not escape"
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
ok "$(rcis 1)" "A6 exit 1"; ok "$(has 'the limit is not live as intended')" "A6 caught"; ok "$(live_is de7586424217)" "A6 the file is back"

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

echo "A10 — a period whose ttl would outlast the readers' 300 s tick: refused"
reset; APPLY_ENV="LIMIT_PERIOD=5m"; apply YES; APPLY_ENV=""
ok "$(rcis 1)" "A10 exit 1"; ok "$(has 'does not leave the mailbox readers a full bucket')" "A10 refused"; ok "$(live_is de7586424217)" "A10 unchanged"

echo "A11 — Basic not limited (only the path branch works): undone"
reset; echo nobasic > "$W/mode"; apply YES
ok "$(rcis 1)" "A11 exit 1"; ok "$(has 'a Basic request was not limited')" "A11 caught"; ok "$(live_is de7586424217)" "A11 the file is back"

echo "A13 — a rule that limits every request (no password too): undone"
reset; echo limitall > "$W/mode"; apply YES
ok "$(rcis 1)" "A13 exit 1"; ok "$(has 'a request without a password was limited')" "A13 caught"; ok "$(live_is de7586424217)" "A13 the file is back"

echo "A12 — the fake's idle reset: after its ttl a drained visitor gets the burst back (instrument check)"
reset; APPLY_ENV="LIMIT_PERIOD=1m LIMIT_AVERAGE=9"; apply YES; APPLY_ENV=""
ok "$(rcis 0)" "A12 applied with average 9 per 1m (ttl 7 s)"
sleep 8; n200=0; for i in $(seq 12); do c="$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$PORT/api/auth/x")"; [ "$c" = 404 ] && n200=$((n200+1)); done
ok "$([ "$n200" = 10 ] && echo 1 || echo 0)" "A12 a full burst of 10 again after the ttl ($n200 of 12 through)"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
