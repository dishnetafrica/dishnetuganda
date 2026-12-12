#!/usr/bin/env bash
#
# mail-webui-diagnose.sh — READ ONLY. Why nobody can sign in at https://mail.dishnetuganda.com (Stalwart's web screen
# says "Sign-in is not configured: the identity provider does not support client metadata documents …"). Run as root
# on the host:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/mail-webui-diagnose.sh
#
# What it reads, all without signing in: the mail container (image, start time, the version its log announces), which
# web screen the server hands out on /account/ and /admin/, the server's sign-in discovery answer, and the server's own
# log lines about downloading its web screen. It also compares, here on the host and never over the network, the admin
# password in dishnet-mail/.env, the recovery-admin password the running container was started with, and the password
# that sat in this public repository (dishnet-mail/cleanup-and-probe.sh, 10 Sep – 12 Dec): it says only "same" or
# "different". It makes NO sign-in attempt: Stalwart bans an address for good after too many failed sign-ins as
# "admin" (scanners count too), and the address it would ban here is the one the whole mail website comes through.
# It changes nothing, restarts nothing, runs nothing inside the container, pulls no image and sends no mail.
#
# What it prints: versions, HTTP codes, yes/no, counts, github.com download addresses. Never a password, a token, a
# mailbox or a message. IPv4 addresses in log lines are masked.
#
# The log: /root/dnb-mail/mail-webui-diagnose-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# Exit: 0 every part read; 3 something could not be read; 1 refused.
set -uo pipefail
umask 077

CONTAINER="${STALWART_CONTAINER:-stalwart}"
API="${STALWART_HTTP:-http://172.17.0.1:8090}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
MAILDIR="${MAIL_DIR:-$REPO/dishnet-mail}"
LOG_DIR="${DNB_MAIL_LOG_DIR:-/root/dnb-mail}"

refuse() { printf 'mail-webui-diagnose: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
maskip() { sed -E 's/\b([0-9]{1,3}\.){3}[0-9]{1,3}\b/<ip>/g'; }

[ "$#" -eq 0 ] || refuse "it takes no arguments"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
command -v curl >/dev/null 2>&1 || refuse "curl is not available here"
command -v python3 >/dev/null 2>&1 || refuse "python3 is not available here"
docker inspect "$CONTAINER" >/dev/null 2>&1 </dev/null || refuse "no container named '$CONTAINER'"

mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/mail-webui-diagnose-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
TMPD="$(mktemp -d)" || refuse "no temporary folder"
trap 'rm -rf "$TMPD"' EXIT

# Three passwords, compared here and never sent anywhere or printed.
pw_of() { local v="$1"; v="${v%\"}"; v="${v#\"}"; v="${v%\'}"; v="${v#\'}"; case "$v" in *:*) printf '%s' "${v#*:}" ;; esac; }
ENV_PASS=""; [ -f "$MAILDIR/.env" ] && ENV_PASS="$(pw_of "$(grep -E '^STALWART_ADMIN=' "$MAILDIR/.env" | tail -n1 | sed 's/^STALWART_ADMIN=//')")"
CT_PASS="$(pw_of "$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$CONTAINER" </dev/null 2>/dev/null | sed -n 's/^STALWART_RECOVERY_ADMIN=//p' | tail -n1)")"
BURNED="$(git -C "$REPO" log --all -p -- dishnet-mail/cleanup-and-probe.sh 2>/dev/null </dev/null \
  | sed -nE 's/^[-+ ]AUTH="admin:\$\{STALWART_PASS:-([^}]+)\}".*/\1/p' | head -n1)"
same() { [ -n "$1" ] && [ -n "$2" ] && [ "$1" = "$2" ] && echo SAME || echo different; }

{
  rc=0; WEBUI=""; CIMD="unread"
  unread() { [ "$rc" -eq 0 ] && rc=3; }
  printf '== mail-webui-diagnose — %s — read only, no sign-in attempted ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  this script %s · the checkout %s\n' "$(sha256sum "$0" | cut -c1-12)" "$(git -C "$REPO" rev-parse --short HEAD 2>/dev/null)"

  printf '\n== 1 — the mail container ==\n'
  docker inspect -f '  image asked for: {{.Config.Image}}
  image in use: {{.Image}}
  container created: {{.Created}}
  started: {{.State.StartedAt}} · status {{.State.Status}} · restarts {{.RestartCount}}' "$CONTAINER" </dev/null 2>&1 | cut -c1-120
  img="$(docker inspect -f '{{.Image}}' "$CONTAINER" </dev/null 2>/dev/null)"
  printf '  the image in use: built %s · digest %s\n' \
    "$(docker image inspect -f '{{.Created}}' "$img" </dev/null 2>/dev/null)" \
    "$(docker image inspect -f '{{if .RepoDigests}}{{index .RepoDigests 0}}{{end}}' "$img" </dev/null 2>/dev/null | sed 's/.*@//' | tr -cd 'a-z0-9:' | cut -c1-80)"
  printf '  its labels: %s\n' "$(docker image inspect -f '{{json .Config.Labels}}' "$img" </dev/null 2>/dev/null \
    | python3 -c 'import json,sys,re; d=json.load(sys.stdin) or {}; print(" · ".join("%s=%s" % (k.split(".")[-1], re.sub(r"[^A-Za-z0-9.:_-]", "", str(v))[:40]) for k, v in sorted(d.items()) if k.split(".")[-1] in ("version", "revision", "created")) or "<none>")' 2>/dev/null || echo '<none>')"
  printf '  stalwart images on this host (one not "in use" above would be used by the next recreate): tag | built | id\n'
  docker images stalwartlabs/stalwart --format '    {{.Tag}} | {{.CreatedAt}} | {{.ID}}' </dev/null 2>/dev/null | head -n 8
  printf '  CONFIG_PATH set in the container: %s\n' \
    "$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$CONTAINER" </dev/null 2>/dev/null | grep -q '^CONFIG_PATH=' && echo yes || echo no)"
  printf '  the version its log announces at start (as far back as the log goes):\n'
  docker logs "$CONTAINER" --timestamps 2>&1 </dev/null | grep -i -E 'Starting Stalwart|server\.startup' | tail -n 3 | maskip | cut -c1-240 | sed 's/^/    /'

  printf '\n== 2 — the web screen the server hands out (no sign-in) ==\n'
  for pfx in account admin; do
    code="$(curl -s -m 20 -o "$TMPD/$pfx.html" -w '%{http_code}' "$API/$pfx/")"
    printf '  /%s/ answers HTTP %s\n' "$pfx" "$code"
  done
  code="$(curl -s -m 20 -o "$TMPD/app.json" -w '%{http_code}' "$API/account/stalwart-app.json")"
  if [ "$code" = 200 ] && python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$TMPD/app.json" 2>/dev/null; then
    python3 - "$TMPD/app.json" <<'PYV'
import json, re, sys
d = json.load(open(sys.argv[1]))
clean = lambda v: re.sub(r"[^0-9A-Za-z.\-]", "", str(v))[:20]
print("  web screen version (stalwart-app.json): %s · needs a server of at least %s" % (clean(d.get("version")), clean(d.get("minServerVersion"))))
PYV
    WEBUI="$(python3 -c 'import json,sys; print(str(json.load(open(sys.argv[1])).get("version","?")).split(".")[0][:3])' "$TMPD/app.json" 2>/dev/null)"
  else
    printf '  stalwart-app.json: HTTP %s, not JSON (a 1.x web screen has no such file and the server answers with its page; 2.x has it)\n' "$code"
  fi
  js="$(sed -nE 's/.*<script[^>]*type="module"[^>]*src="([^"]+)".*/\1/p' "$TMPD/account.html" | head -n1)"
  case "$js" in
    ''|*://*|*..*) printf '  the page names no script of its own: NOT READ\n'; unread ;;
    *) js="${js#./}"; js="${js#/account/}"; js="${js#/}"
       code="$(curl -s -m 30 -o "$TMPD/main.js" -w '%{http_code}' "$API/account/$js")"
       m2="$(grep -c 'client metadata documents' "$TMPD/main.js" 2>/dev/null)"; m1="$(grep -c 'stalwart-webui' "$TMPD/main.js" 2>/dev/null)"
       printf '  its script: HTTP %s · carries the 2.x sign-in message: %s · carries the 1.x client name: %s\n' "$code" \
         "$([ "${m2:-0}" -gt 0 ] && echo yes || echo no)" "$([ "${m1:-0}" -gt 0 ] && echo yes || echo no)"
       if [ -z "$WEBUI" ]; then
         if [ "${m2:-0}" -gt 0 ]; then WEBUI=2; elif [ "${m1:-0}" -gt 0 ]; then WEBUI=1; fi
       fi ;;
  esac
  printf '  the page carries an oauth-client-id: %s\n' \
    "$(sed -nE 's/.*<meta name="oauth-client-id" content="([^"]*)".*/\1/p' "$TMPD/account.html" | head -n1 | sed 's/^$/<empty>/' | tr -cd 'A-Za-z0-9<>._-' | cut -c1-40)"

  printf '\n== 3 — the server'"'"'s sign-in discovery (what the sign-in page asks first; no password) ==\n'
  code="$(curl -s -m 20 -o "$TMPD/disc.json" -w '%{http_code}' "$API/api/discover/admin")"
  printf '  /api/discover/admin answers HTTP %s\n' "$code"
  if python3 - "$TMPD/disc.json" <<'PYD' 2>/dev/null; then
import json, sys
d = json.load(open(sys.argv[1]))
print("  keys (%d): %s" % (len(d), ", ".join(sorted(d.keys()))[:600]))
print("  client_id_metadata_document_supported: %s" % d.get("client_id_metadata_document_supported", "<absent>"))
PYD
    CIMD="$(python3 -c 'import json,sys; print("yes" if json.load(open(sys.argv[1])).get("client_id_metadata_document_supported") is True else "no")' "$TMPD/disc.json")"
  else
    printf '  its answer is not JSON: NOT READ\n'; unread
  fi

  printf '\n== 4 — the admin passwords, compared here (never sent, never printed) ==\n'
  printf '  dishnet-mail/.env STALWART_ADMIN: %s\n' "$([ -n "$ENV_PASS" ] && { [ "$ENV_PASS" = CHANGE_ME ] && echo 'present, still CHANGE_ME' || echo present; } || echo 'missing or not user:password')"
  printf '  the running container'"'"'s recovery admin (STALWART_RECOVERY_ADMIN): %s\n' "$([ -n "$CT_PASS" ] && echo set || echo 'NOT set')"
  printf '  .env and the running container: %s\n' "$(same "$ENV_PASS" "$CT_PASS")"
  if [ -z "$BURNED" ]; then
    printf '  the password that was public in this repository: not found in this checkout'"'"'s Git history — NOT COMPARED\n'; unread
  else
    printf '  the running container'"'"'s recovery admin and the password that was public in this repository: %s\n' "$(same "$CT_PASS" "$BURNED")"
    printf '  .env and the password that was public in this repository: %s\n' "$(same "$ENV_PASS" "$BURNED")"
  fi

  printf '\n== 5 — the server'"'"'s own log about the web screen (as far back as the log goes; IPv4 masked) ==\n'
  if ! docker logs "$CONTAINER" --since 1m >/dev/null 2>&1 </dev/null; then
    printf '  the container log could not be read: NOT READ\n'; unread
  else
    docker logs "$CONTAINER" --timestamps 2>&1 </dev/null \
      | grep -i -E 'webui|application-(updated|unpacked)|application (updated|unpacked)|application bundle' > "$TMPD/applog" || true
    printf '  matching lines: %s; the last 12:\n' "$(grep -c . "$TMPD/applog")"
    tail -n 12 "$TMPD/applog" | maskip | cut -c1-300 | sed 's/^/    /'
  fi

  printf '\n== verdict ==\n'
  printf '  web screen handed out: %s.x · discovery offers client metadata documents: %s\n' "${WEBUI:-?}" "$CIMD"
  if [ "$WEBUI" = 2 ] && [ "$CIMD" = no ]; then
    printf '  CAUSE CONFIRMED: this server does not offer client metadata documents (only Stalwart 0.16 servers lack them) but hands\n'
    printf '  out web screen 2.x, which needs them. That is exactly the sign-in message. Fix: scripts/mail-webui-fix.sh.\n'
  elif [ "$WEBUI" = 1 ]; then
    printf '  The server already hands out web screen 1.x: the sign-in message must come from somewhere else (a cached page in the\n'
    printf '  browser? try a private window). Send the log.\n'
  elif [ "$CIMD" = yes ]; then
    printf '  The server offers client metadata documents (Stalwart 1.x behaviour): the cause is NOT the one expected. Send the log.\n'
  else
    printf '  NOT DECIDED: a part above could not be read. Send the log.\n'
  fi
  [ -z "$CT_PASS" ] && printf '  The container has no recovery admin: the fix script cannot sign in with it. Send the log.\n'
  if [ -n "$BURNED" ] && { [ "$(same "$CT_PASS" "$BURNED")" = SAME ] || [ "$(same "$ENV_PASS" "$BURNED")" = SAME ]; }; then
    printf '  URGENT: an admin password on this server is the one that was public in the repository. Change it right after the fix.\n'
  fi
  printf '\nexit %s (0 every part read; 3 something could not be read)\n' "$rc"
} 2>&1 | tee -a "$LOG"
printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"
exit "$(sed -nE 's/^exit ([0-9]) .*/\1/p' "$LOG" | tail -n1)"
