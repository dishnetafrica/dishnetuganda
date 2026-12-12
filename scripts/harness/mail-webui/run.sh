#!/usr/bin/env bash
# The rehearsal of scripts/mail-webui-diagnose.sh (and, once written, the fix), on a fake root: a fake `docker` and a
# fake Stalwart HTTP listener (fake_stalwart.py) with fictitious passwords only. Nothing of a server is touched.
#   bash scripts/harness/mail-webui/run.sh [SCRIPTS_DIR]
# SCRIPTS_DIR (default: this repository's scripts/) holds the scripts under test — a weakened copy's folder is passed
# here. Prints one line per assertion and "N passed, M failed"; exit 0 only when none failed.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SD="${1:-$HERE/../..}"; SD="$(cd "$SD" && pwd)"
W="$(mktemp -d)"; SRV=""
cleanup() { [ -n "$SRV" ] && kill "$SRV" 2>/dev/null; rm -rf "$W"; }
trap cleanup EXIT
PASS=0; FAIL=0
ok() { if [ "$1" = "1" ]; then PASS=$((PASS + 1)); echo "  ok   $2"; else FAIL=$((FAIL + 1)); echo "  FAIL $2"; fi; }

ENVPW="FICTITIOUS-envpw-7Qz"; BURNEDPW="FICTITIOUS-burned-3Kp"
# A fake checkout: the burned password in cleanup-and-probe.sh's history, then removed (as in this repository).
R="$W/repo"; mkdir -p "$R/dishnet-mail" "$R/scripts"
git -C "$R" init -q && git -C "$R" config user.email t@example.invalid && git -C "$R" config user.name t
printf '#!/bin/bash\nAUTH="admin:${STALWART_PASS:-%s}"\n' "$BURNEDPW" > "$R/dishnet-mail/cleanup-and-probe.sh"
git -C "$R" add -A && git -C "$R" commit -qm one
printf '#!/bin/bash\nAUTH="admin:${STALWART_PASS}"\n' > "$R/dishnet-mail/cleanup-and-probe.sh"
git -C "$R" commit -qam two
printf 'STALWART_ADMIN=admin:%s\n' "$ENVPW" > "$R/dishnet-mail/.env"
cp "$SD/mail-webui-diagnose.sh" "$R/scripts/"
[ -f "$SD/mail-webui-fix.sh" ] && cp "$SD/mail-webui-fix.sh" "$R/scripts/"

# The fake docker: inspect/image/images/exec/logs/restart for one container, "stalwart"; every call is recorded.
mkdir -p "$W/bin"
cat > "$W/bin/docker" <<'D'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_DIR/docker.calls"
case "$1" in
  inspect) [ "${@: -1}" = stalwart ] || exit 1
           case "$3" in *Config.Env*) cat "$FAKE_DIR/container.env" 2>/dev/null; exit 0 ;; esac
           f="$3"; f="${f//\{\{.Config.Image\}\}/stalwartlabs\/stalwart:latest}"; f="${f//\{\{.Image\}\}/sha256:0123456789ab}"
           f="${f//\{\{.Created\}\}/2026-09-12T08:00:00Z}"; f="${f//\{\{.State.StartedAt\}\}/2026-12-01T04:00:00Z}"
           f="${f//\{\{.State.Status\}\}/running}"; f="${f//\{\{.RestartCount\}\}/0}"; printf '%s\n' "$f" ;;
  image) case "$3" in *Created*) echo 2026-09-10T00:00:00Z ;; *RepoDigests*) echo stalwartlabs/stalwart@sha256:feedfacecafe0001 ;; *) echo "" ;; esac ;;
  images) echo "    latest | 2026-09-10 00:00:00 +0000 UTC | 0123456789ab" ;;
  exec) shift; while [ "${1#-}" != "$1" ]; do shift; done; [ "$1" = stalwart ] || exit 1; shift
        # "inside the container": the same machine, the container's environment, 127.0.0.1:8080 → the fake listener
        ctpath="$FAKE_DIR/ctbin"; [ -n "${FAKE_CT_NOCURL:-}" ] && ctpath="$FAKE_DIR/ctbin-nocurl"
        adm="$(sed -n 's/^STALWART_RECOVERY_ADMIN=//p' "$FAKE_DIR/container.env" 2>/dev/null)"
        if [ "$1" = sh ] && [ "$2" = -c ]; then
          script="${3//127.0.0.1:8080/127.0.0.1:$FAKE_PORT}"; shift 3
          if [ -n "$adm" ]; then exec env -i PATH="$ctpath" FAKE_DIR="$FAKE_DIR" FAKE_IN_CT=1 STALWART_RECOVERY_ADMIN="$adm" /bin/sh -c "$script" "$@"
          else exec env -i PATH="$ctpath" FAKE_DIR="$FAKE_DIR" FAKE_IN_CT=1 /bin/sh -c "$script" "$@"; fi
        fi
        if [ "$1" = curl ] && [ -z "${FAKE_CT_NOCURL:-}" ]; then
          case "$*" in
            *github.com/stalwartlabs/webui/releases/download/v1.0.11/webui.zip*)
              echo "[ct] $*" >> "$FAKE_DIR/curl.calls"
              [ -n "${FAKE_GITHUB_DOWN:-}" ] && { printf '000 0'; exit 6; }
              printf '200 1987654'; exit 0 ;;
          esac
          shift; a=(); for x in "$@"; do a+=("${x//127.0.0.1:8080/127.0.0.1:$FAKE_PORT}"); done
          FAKE_IN_CT=1 exec "$FAKE_DIR/bin/curl" "${a[@]}"
        fi
        exit 1 ;;
  port) echo "8080/tcp -> 172.17.0.1:8090" ;;
  logs) printf '2026-09-12T08:00:02Z INFO Starting Stalwart Server (server.startup) version = "0.16.21"\n'
        printf '2026-11-15T04:00:01Z INFO Application updated (resource.application-updated) url = "https://github.com/stalwartlabs/webui/releases/latest/download/webui.zip", remoteIp = 198.51.100.7\n' ;;
  restart) echo stalwart ;;
  *) exit 1 ;;
esac
D
chmod +x "$W/bin/docker"
# curl is the real one, behind a shim that records its arguments: a password must never be one of them (ps shows them).
REALCURL="$(command -v curl)"
printf '#!/usr/bin/env bash\nprintf "%%s%%s\\n" "${FAKE_IN_CT:+[ct] }" "$*" >> "$FAKE_DIR/curl.calls"\nexec %q "$@"\n' "$REALCURL" > "$W/bin/curl"
chmod +x "$W/bin/curl"
# the container's own PATH: curl (the recording shim), sed and the basics; and a variant without curl
mkdir -p "$W/ctbin" "$W/ctbin-nocurl"
for t in sed tr cat head tail bash; do ln -s "$(command -v "$t")" "$W/ctbin/$t"; ln -s "$(command -v "$t")" "$W/ctbin-nocurl/$t"; done
ln -s "$W/bin/curl" "$W/ctbin/curl"
export PATH="$W/bin:$PATH" FAKE_DIR="$W"
# a fake Traefik folder: the mail route, and a basic-auth line that must never be printed
mkdir -p "$W/traefik"
printf 'http:\n  routers:\n    stalwart-http:\n      rule: "Host(`mail.dishnetuganda.com`)"\n  middlewares:\n    a:\n      basicAuth:\n        users: ["u:$apr1$FICTITIOUS-HASH"]\n  services:\n    stalwart-http:\n      loadBalancer:\n        servers:\n          - url: "http://172.17.0.1:8090"\n' > "$W/traefik/traefik-mail.yml"
printf 'http:\n  routers:\n    other:\n      rule: "Host(`other.example.invalid`)"\n' > "$W/traefik/other.yml"
export TRAEFIK_DIR="$W/traefik"

PORT=$((20000 + RANDOM % 20000)); ST="$W/state.json"; export FAKE_PORT="$PORT"
state() { printf '%s' "$1" > "$ST"; : > "$ST.requests"; }
state '{"webui":"2","cimd":false,"passwords":{"admin":"'"$ENVPW"'"},"app":{"resourceUrl":"https://github.com/stalwartlabs/webui/releases/latest/download/webui.zip","enabled":true,"urlPrefix":["/admin","/account"],"autoUpdateFrequency":"30d","oauthClientId":null}}'
python3 -I "$HERE/fake_stalwart.py" "$PORT" "$ST" & SRV=$!
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/account/" && break; sleep 0.1; done

diag() { # extra env assignments...
  : > "$W/curl.calls"
  env STALWART_HTTP="http://127.0.0.1:$PORT" STALWART_PUBLIC="http://127.0.0.1:9" "$@" DNB_MAIL_LOG_DIR="$W/logs" bash "$R/scripts/mail-webui-diagnose.sh" > "$W/out" 2>&1
  echo $? > "$W/rc"; LOGF="$(ls -t "$W/logs"/mail-webui-diagnose-*.log 2>/dev/null | head -n1)"
}
has() { grep -qF -- "$1" "$W/out" && echo 1 || echo 0; }
hasnt() { grep -qF -- "$1" "$W/out" && echo 0 || echo 1; }
secret_free() { ! grep -rqF -e "$ENVPW" -e "$BURNEDPW" "$W/out" "$W/logs" "$W/docker.calls" "$W/curl.calls" && echo 1 || echo 0; }

ctenv() { printf 'STALWART_RECOVERY_ADMIN=%s\nPATH=/usr/local/bin\n' "$1" > "$W/container.env"; }
BASE16='{"webui":"2","cimd":false,"passwords":{"admin":"'"$ENVPW"'"},"app":{"resourceUrl":"https://github.com/stalwartlabs/webui/releases/latest/download/webui.zip","enabled":true,"urlPrefix":["/admin","/account"],"autoUpdateFrequency":"30d","oauthClientId":null}}'
PIN=https://github.com/stalwartlabs/webui/releases/download/v1.0.11/webui.zip
nreq() { grep -c "$1" "$ST.requests"; }
rcis() { [ "$(cat "$W/rc")" = "$1" ] && echo 1 || echo 0; }
stget() { python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(eval(sys.argv[2]))' "$ST" "$1"; }
quiet_docker() { grep -qE '^(restart|stop|start|pull|rm|compose|exec|run|create|kill|update)' "$W/docker.calls" && echo 0 || echo 1; }

echo "D1 — Stalwart 0.16 handing out web screen 2.x; .env and container agree, neither is the burned password"
state "$BASE16"; ctenv "admin:$ENVPW"; : > "$W/docker.calls"; diag
ok "$(rcis 0)" "D1 exit 0 (every part read)"
ok "$(has 'CAUSE CONFIRMED')" "D1 the cause is confirmed"
ok "$(has 'web screen version (stalwart-app.json): 2.2.0 · needs a server of at least 1.2.4')" "D1 the served web screen is 2.2.0"
ok "$(has 'client_id_metadata_document_supported: <absent>')" "D1 discovery offers no client metadata documents"
ok "$(has 'carries the 2.x sign-in message: yes · icons.svg (only 1.0.11 has it): 200 text/html')" "D1 the script carries the 2.x message and icons.svg is only the page"
ok "$(has 'version = "0.16.21"')" "D1 the version announced in the log is shown"
ok "$(has '.env and the running container: SAME')" "D1 .env and the container agree"
ok "$(has 'the running container'"'"'s recovery admin and the password that was public in this repository: different')" "D1 the container's password is not the burned one"
ok "$(hasnt 'URGENT')" "D1 no urgent line"
ok "$(has 'remoteIp = <ip>')" "D1 the log line's address is masked"
ok "$(hasnt '198.51.100.7')" "D1 no address is printed"
ok "$(secret_free)" "D1 neither password appears in the terminal, the log, a docker call or a curl command line"
ok "$([ "$(stat -c %a "$LOGF")" = 600 ] && echo 1 || echo 0)" "D1 the log file is mode 600"
ok "$([ "$(nreq jmap)" = 0 ] && echo 1 || echo 0)" "D1 NO sign-in attempt and no admin API call at all"
ok "$([ "$(nreq '"m": "POST"')" = 0 ] && echo 1 || echo 0)" "D1 no POST of any kind"
ok "$(grep -qF 'Authorization' "$W/curl.calls" "$ST.requests" && echo 0 || echo 1)" "D1 no credential header built"
ok "$(grep -qE '^(restart|stop|start|pull|rm|compose|run|create|kill|update)' "$W/docker.calls" && echo 0 || echo 1)" "D1 docker restarts, pulls, removes or creates nothing"
ok "$(grep -E '^exec' "$W/docker.calls" | grep -qvE '^exec stalwart (sh -c command -v curl |curl -s -m 8 -o /dev/null -w %\{http_code\} http://127\.0\.0\.1:8080/api/discover/admin$|curl -sSL -o /dev/null --max-time 90 )' && echo 0 || echo 1)" "D1 inside the container: only the presence check, one loopback GET and the GitHub check"
ok "$(grep '^\[ct\]' "$W/curl.calls" | grep -qE ' (-d|--data|--data-binary|-X|-K|-u) ' && echo 0 || echo 1)" "D1 no in-container request sends data, a method or a credential"
ok "$(has 'that digest is Docker Hub'"'"'s not in the table')" "D1 an unknown digest is said to be unknown"
ok "$(has 'published ports: 8080/tcp -> 172.17.0.1:8090')" "D1 the published port is shown"
ok "$(has 'Traefik traefik-mail.yml:')" "D1 the Traefik file holding the mail route is named"
ok "$(has 'url: "http://172.17.0.1:8090"')" "D1 its backend address is shown"
ok "$(hasnt 'other.yml')" "D1 a Traefik file without the mail host is not shown"
ok "$(hasnt 'FICTITIOUS-HASH')" "D1 no basic-auth line is printed"
ok "$(has 'inside the container, its own loopback 127.0.0.1:8080/api/discover/admin: HTTP 200')" "D1 the loopback answers"
ok "$(has 'the reads below use: http://127.0.0.1:'"$PORT")" "D1 the host address is used when it answers"
ok "$(has 'curl=yes sed=yes admin=set')" "D1 the fix's needs inside the container are reported"
ok "$(has 'downloaded to nowhere from inside the container: HTTP 200, 1987654 bytes')" "D1 the GitHub check is reported"

echo "D1b — the host address does not answer: the reads go through the public address"
state "$BASE16"; ctenv "admin:$ENVPW"; diag STALWART_HTTP="http://127.0.0.1:9" STALWART_PUBLIC="http://127.0.0.1:$PORT"
ok "$(has 'http://127.0.0.1:9/api/discover/admin from the host: HTTP 000 exit=7')" "D1b the host address is reported as not answering, with curl's exit code"
ok "$(has 'the reads below use: http://127.0.0.1:'"$PORT")" "D1b the public address is used"
ok "$(has 'CAUSE CONFIRMED')" "D1b the cause is confirmed through it"

echo "D2 — the running container's recovery admin IS the burned password"
state "$BASE16"; ctenv "admin:$BURNEDPW"; diag
ok "$(has 'recovery admin and the password that was public in this repository: SAME')" "D2 recognised as the burned one"
ok "$(has '.env and the running container: different')" "D2 .env and the container differ"
ok "$(has 'URGENT: an admin password on this server is the one that was public')" "D2 the urgent line is printed"
ok "$(secret_free)" "D2 neither password appears anywhere"
ok "$([ "$(nreq jmap)" = 0 ] && echo 1 || echo 0)" "D2 still no sign-in attempt"

echo "D3 — already web screen 1.x (fixed)"
state '{"webui":"1","cimd":false,"passwords":{},"app":null}'; ctenv "admin:$ENVPW"; diag
ok "$(has 'stalwart-app.json: HTTP 200, not JSON')" "D3 no stalwart-app.json on 1.x (the index page answers instead)"
ok "$(has 'carries the 2.x sign-in message: no · icons.svg (only 1.0.11 has it): 200 image/svg+xml')" "D3 1.x is told by icons.svg, not by a marker in the main script (as in the real zip)"
ok "$(has 'already hands out web screen 1.x')" "D3 the verdict says 1.x"
ok "$(hasnt 'CAUSE CONFIRMED')" "D3 no cause claimed"

echo "D4 — a server that offers client metadata documents (1.x behaviour) is not misread"
state '{"webui":"2","cimd":true,"passwords":{},"app":null}'; diag
ok "$(has 'client_id_metadata_document_supported: True')" "D4 discovery offers them"
ok "$(has 'the cause is NOT the one expected')" "D4 the verdict refuses the expected cause"
ok "$(hasnt 'CAUSE CONFIRMED')" "D4 no cause claimed"

echo "D5 — no recovery admin in the container, no .env"
state "$BASE16"; : > "$W/container.env"; mv "$R/dishnet-mail/.env" "$R/dishnet-mail/.env.away"; diag
mv "$R/dishnet-mail/.env.away" "$R/dishnet-mail/.env"
ok "$(has 'recovery admin (STALWART_RECOVERY_ADMIN): NOT set')" "D5 the missing recovery admin is named"
ok "$(has 'the fix script cannot sign in with it')" "D5 the verdict warns the fix cannot sign in"
ok "$(has 'CAUSE CONFIRMED')" "D5 the cause is still confirmed (it needs no password)"
ok "$(has 'missing or not user:password')" "D5 the missing .env entry is named"

echo "D6 — refusals"
env STALWART_CONTAINER=nosuch STALWART_HTTP="http://127.0.0.1:$PORT" DNB_MAIL_LOG_DIR="$W/logs" bash "$R/scripts/mail-webui-diagnose.sh" > "$W/out" 2>&1; rc=$?
ok "$([ $rc = 1 ] && echo 1 || echo 0)" "D6 no container: exit 1"
ok "$(has 'REFUSED')" "D6 the refusal is printed"
bash "$R/scripts/mail-webui-diagnose.sh" extra > "$W/out" 2>&1; rc=$?
ok "$([ $rc = 1 ] && echo 1 || echo 0)" "D6 an argument: exit 1"

fixrun() { # ANSWER [env...]
  local a="$1"; shift; : > "$W/curl.calls"; : > "$W/docker.calls"
  printf '%s\n' "$a" | env STALWART_HTTP="http://127.0.0.1:$PORT" STALWART_PUBLIC="http://127.0.0.1:9" "$@" DNB_MAIL_LOG_DIR="$W/logs" FIX_WAIT_SECONDS=0 bash "$R/scripts/mail-webui-fix.sh" > "$W/out" 2>&1
  echo $? > "$W/rc"; LOGF="$(ls -t "$W/logs"/mail-webui-fix-*.log 2>/dev/null | head -n1)"
}

echo "F1 — the fix on Stalwart 0.16 handing out 2.x, YES typed"
state "$BASE16"; ctenv "admin:$ENVPW"; fixrun YES
ok "$(rcis 0)" "F1 exit 0"
ok "$(has 'RESULT: FIXED')" "F1 FIXED"
ok "$(grep -qE 'signing keys: through http://127\.0\.0\.1:[0-9]+ ([0-9a-f]{12}) \([0-9]+ bytes\) · inside the container \1 ' "$W/out" && echo 1 || echo 0)" "F1 the signing keys match both ways and are reported as hashes"
ok "$(hasnt 'FICTITIOUS-PUBLIC-KEY')" "F1 the keys themselves are not printed"
ok "$(has 'is this container: same signing keys')" "F1 the same server is proved"
ok "$(has '1. the server is Stalwart 0.16 (no client metadata documents) and hands out web screen 2.x')" "F1 before: 0.16 and 2.x"
ok "$(has '7. now: web screen 1.x · /admin/icons.svg 200 image/svg+xml · /admin/ HTTP 200 · sign-in discovery HTTP 200')" "F1 after: 1.x, the 1.0.11-only file, /admin/ and discovery answer"
ok "$([ "$(stget 'd["app"]["resourceUrl"]')" = "$PIN" ] && echo 1 || echo 0)" "F1 the record now downloads v1.0.11"
ok "$([ "$(stget 'd["log"]')" = "['set [\"resourceUrl\"]', 'UpdateApps']" ] && echo 1 || echo 0)" "F1 exactly: one address change (resourceUrl only), then UpdateApps"
ok "$([ "$(stget 'd["app"]["enabled"], d["app"]["urlPrefix"], d["app"]["oauthClientId"]')" = "(True, ['/admin', '/account'], None)" ] && echo 1 || echo 0)" "F1 nothing else in the record changed (no oauthClientId set)"
ok "$([ "$(nreq jmap)" = 3 ] && echo 1 || echo 0)" "F1 exactly three admin-API calls: read, address, UpdateApps"
ok "$(grep -v '^\[ct\]' "$W/curl.calls" | grep -q jmap && echo 0 || echo 1)" "F1 no admin-API call from the host: every signed-in call runs inside the container"
ok "$([ "$(grep -c '^\[ct\] .*127.0.0.1:'"$PORT"'/jmap' "$W/curl.calls")" = 3 ] && echo 1 || echo 0)" "F1 the three signed-in calls go to the container's own loopback"
ok "$(grep -q 'github.com/stalwartlabs/webui/releases/download/v1.0.11/webui.zip' <(grep '^\[ct\]' "$W/curl.calls") && echo 1 || echo 0)" "F1 GitHub was checked from inside the container"
ok "$(has '3. from inside the container, GitHub'"'"'s web screen v1.0.11: HTTP 200, 1987654 bytes')" "F1 the GitHub check is reported"
ok "$(has '/admin/icons.svg 200 image/svg+xml')" "F1 the 1.0.11-only file answers as an image"
ok "$(grep -qE '^(restart|stop|start|pull|rm|compose|run|create|kill|update)' "$W/docker.calls" && echo 0 || echo 1)" "F1 docker restarts, pulls, removes or creates nothing"
ok "$(grep -E '^exec' "$W/docker.calls" | grep -qvE '^exec stalwart (sh -c |curl -sSL -o /dev/null --max-time 90 |curl -s -m 20 http://127\.0\.0\.1:8080/auth/jwks\.json$)' && echo 0 || echo 1)" "F1 docker exec runs only the loopback calls, the presence check and the GitHub check"
ok "$(secret_free)" "F1 the password appears in no output, log, docker call or curl command line"
ok "$([ "$(stat -c %a "$LOGF")" = 600 ] && echo 1 || echo 0)" "F1 the log is mode 600"
ok "$(grep -qx '  answer: YES' "$LOGF" && echo 1 || echo 0)" "F1 the log records the YES"

echo "F2 — anything but YES changes nothing"
state "$BASE16"; fixrun yes
ok "$(rcis 2)" "F2 exit 2"
ok "$(has 'you did not type YES — nothing changed')" "F2 says nothing changed"
ok "$([ "$(nreq 'Application/set')$(nreq 'Action/set')" = 00 ] && echo 1 || echo 0)" "F2 no change was asked of the server"
ok "$(grep -q 'answer: <not YES>' "$LOGF" && echo 1 || echo 0)" "F2 the log records the answer as not YES, not its text"

echo "F3 — a server that offers client metadata documents (1.x) is refused before any sign-in"
state '{"webui":"2","cimd":true,"passwords":{"admin":"'"$ENVPW"'"},"app":{"resourceUrl":"x","urlPrefix":["/admin","/account"]}}'; fixrun YES
ok "$(rcis 1)" "F3 exit 1"
ok "$(has 'this fix is for 0.16 only')" "F3 the refusal names why"
ok "$([ "$(nreq jmap)" = 0 ] && echo 1 || echo 0)" "F3 no sign-in attempted"

echo "F4 — an unexpected record (other prefixes) is refused"
state '{"webui":"2","cimd":false,"passwords":{"admin":"'"$ENVPW"'"},"app":{"resourceUrl":"https://github.com/stalwartlabs/webui/releases/latest/download/webui.zip","urlPrefix":["/portal"]}}'; fixrun YES
ok "$(rcis 1)" "F4 exit 1"
ok "$(has 'not the one expected: its prefixes are not /admin and /account')" "F4 the refusal names the prefixes"
ok "$([ "$(nreq 'Application/set')" = 0 ] && echo 1 || echo 0)" "F4 nothing changed"

echo "F5 — the server refuses UpdateApps and the screen does not change: CHANGED BUT NOT VERIFIED, exit 3"
state "${BASE16%\}},\"action_fails\":true}"; fixrun YES
ok "$(rcis 3)" "F5 exit 3"
ok "$(has '6. UpdateApps: HTTP 200, accepted: no')" "F5 the refusal is reported"
ok "$(has 'CHANGED BUT NOT VERIFIED')" "F5 not claimed as fixed"
ok "$(hasnt 'RESULT: FIXED')" "F5 no FIXED line"

echo "F6 — already pinned and handing out 1.x: nothing to do"
state '{"webui":"1","cimd":false,"passwords":{"admin":"'"$ENVPW"'"},"app":{"resourceUrl":"'"$PIN"'","enabled":true,"urlPrefix":["/admin","/account"]}}'; fixrun YES
ok "$(rcis 0)" "F6 exit 0"
ok "$(has 'already fixed')" "F6 already fixed"
ok "$(hasnt 'Type YES')" "F6 no question asked"
ok "$([ "$(nreq 'Application/set')$(nreq 'Action/set')" = 00 ] && echo 1 || echo 0)" "F6 nothing asked of the server"

echo "F7 — no recovery admin in the container: refused with NO sign-in attempt"
state "$BASE16"; printf 'PATH=/usr/local/bin\n' > "$W/container.env"; fixrun YES
ok "$(rcis 1)" "F7 exit 1"
ok "$(has 'was not started with a recovery admin')" "F7 the refusal names it"
ok "$([ "$(nreq jmap)" = 0 ] && echo 1 || echo 0)" "F7 no sign-in attempted"

echo "F8 — the container's credential is refused anyway: exactly ONE attempt, then stop"
state '{"webui":"2","cimd":false,"passwords":{"admin":"another"},"app":null}'; ctenv "admin:$ENVPW"; fixrun YES
ok "$(rcis 1)" "F8 exit 1"
ok "$(has 'sign-in over the container'"'"'s loopback answered HTTP 401')" "F8 the refusal names the 401"
ok "$([ "$(nreq jmap)" = 1 ] && echo 1 || echo 0)" "F8 exactly one sign-in attempt"
ok "$(secret_free)" "F8 no password printed"

echo "F10 — GitHub unreachable from the container: refused before any sign-in"
state "$BASE16"; ctenv "admin:$ENVPW"; fixrun YES FAKE_GITHUB_DOWN=1
ok "$(rcis 1)" "F10 exit 1"
ok "$(has 'cannot download web screen v1.0.11 from GitHub')" "F10 the refusal names GitHub"
ok "$([ "$(nreq jmap)" = 0 ] && echo 1 || echo 0)" "F10 no sign-in, no change"

echo "F11 — no curl in the container: refused before any sign-in"
state "$BASE16"; fixrun YES FAKE_CT_NOCURL=1
ok "$(rcis 1)" "F11 exit 1"
ok "$(has 'the container has no curl')" "F11 the refusal names curl"
ok "$([ "$(nreq jmap)" = 0 ] && echo 1 || echo 0)" "F11 no sign-in, no change"

echo "F12 — a password with a quote and a backslash still signs in (escaped for curl's config)"
QPW='FICTITIOUS-q"uo\te'; state '{"webui":"2","cimd":false,"passwords":{"admin":"FICTITIOUS-q\"uo\\te"},"app":{"resourceUrl":"https://github.com/stalwartlabs/webui/releases/latest/download/webui.zip","enabled":true,"urlPrefix":["/admin","/account"]}}'
ctenv "admin:$QPW"; fixrun YES
ok "$(rcis 0)" "F12 exit 0"
ok "$(grep -qF "$QPW" "$W/out" "$W/curl.calls" "$W/docker.calls" "$LOGF" && echo 0 || echo 1)" "F12 that password appears nowhere either"

echo "F13 — the host address does not answer: the fix reads through the public address, signs in only inside"
state "$BASE16"; ctenv "admin:$ENVPW"; fixrun YES STALWART_HTTP="http://127.0.0.1:9" STALWART_PUBLIC="http://127.0.0.1:$PORT"
ok "$(rcis 0)" "F13 exit 0"
ok "$(has 'reads without signing in go to: http://127.0.0.1:'"$PORT")" "F13 the public address is used for the reads"
ok "$(has 'RESULT: FIXED')" "F13 FIXED"
ok "$(grep -v '^\[ct\]' "$W/curl.calls" | grep -q jmap && echo 0 || echo 1)" "F13 still no admin-API call from the host"

echo "F14 — nothing answers at all: refused before anything"
state "$BASE16"; fixrun YES STALWART_HTTP="http://127.0.0.1:9" STALWART_PUBLIC="http://127.0.0.1:9"
ok "$(rcis 1)" "F14 exit 1"
ok "$(has 'answers the sign-in discovery')" "F14 the refusal says nothing answered"
ok "$([ "$(nreq jmap)" = 0 ] && echo 1 || echo 0)" "F14 no sign-in"

echo "F15 — the public address is served by ANOTHER server (other signing keys): refused before any sign-in"
ST2="$W/state2.json"; PORT2=$((PORT + 1))
printf '%s' '{"webui":"2","cimd":false,"passwords":{},"jwks":"FICTITIOUS-PUBLIC-KEY-B-9876543210","app":null}' > "$ST2"; : > "$ST2.requests"
python3 -I "$HERE/fake_stalwart.py" "$PORT2" "$ST2" & SRV2=$!
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT2/account/" && break; sleep 0.1; done
state "$BASE16"; ctenv "admin:$ENVPW"; fixrun YES STALWART_HTTP="http://127.0.0.1:9" STALWART_PUBLIC="http://127.0.0.1:$PORT2"
kill "$SRV2" 2>/dev/null
ok "$(rcis 1)" "F15 exit 1"
ok "$(has 'does not show the same signing keys as this container')" "F15 the refusal names the mismatch"
ok "$([ "$(nreq jmap)" = 0 ] && echo 1 || echo 0)" "F15 no sign-in, no change"
ok "$(grep -q . "$ST2.requests" && grep -q jmap "$ST2.requests" && echo 0 || echo 1)" "F15 the other server got no admin-API call either"

echo "F9 — the diagnose after the fix says 1.x"
state "$BASE16"; ctenv "admin:$ENVPW"; fixrun YES; diag
ok "$(has 'already hands out web screen 1.x')" "F9 the diagnose sees 1.x"
echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
