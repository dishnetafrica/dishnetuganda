#!/usr/bin/env bash
#
# mail-webui-fix.sh — puts back the web screen that matches the mail server, so the admin and account pages at
# https://mail.dishnetuganda.com can sign in again. Run as root on the host, AFTER scripts/mail-webui-diagnose.sh said
# "CAUSE CONFIRMED":
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/mail-webui-fix.sh
#
# The cause, from Stalwart's own source: a Stalwart 0.16 server keeps its web screen as an "Application" record that,
# by default, downloads https://github.com/stalwartlabs/webui/releases/latest/download/webui.zip every 30 days. Since
# 26 Oct 2026 "latest" is web screen 2.x, made for Stalwart 1.x; its sign-in needs "client metadata documents", which
# 0.16 does not offer, and stops with "Sign-in is not configured". Stalwart's last 0.16 release pins the record to
# web screen v1.0.11 instead. This script does the same on this server, through the server's own admin API:
#
#   1. reads the record and checks it is the one expected (one record, prefixes /admin and /account);
#   2. asks you to type YES;
#   3. sets the record's download address to .../releases/download/v1.0.11/webui.zip (nothing else changes);
#   4. runs the server's own "UpdateApps" action, which deletes the cached web screen and downloads the new address;
#   5. checks over HTTP that the server now hands out web screen 1.x and that sign-in discovery still answers.
#
# It signs in ONCE, as the recovery admin, with the exact credential the running container was started with
# (STALWART_RECOVERY_ADMIN, read with docker inspect; never printed, never on a command line). That is the credential
# the server itself checks, so the sign-in cannot be a wrong password: Stalwart bans an address for good after too many
# failed sign-ins as "admin", and here that address is the one the whole mail website comes through. If that one
# sign-in is refused anyway, the script stops at once and tries nothing else. It restarts nothing, pulls no image, and
# changes no mail, account, domain or setting other than that one address. If step 3 is refused, nothing else is tried. The log: /root/dnb-mail/mail-webui-fix-<UTC>.log, mode 600 — send back the LOG
# FILE (cat it), not the terminal.
# Exit: 0 fixed and verified; 2 you did not type YES (nothing changed); 3 changed but not verified; 1 refused.
set -uo pipefail
umask 077

CONTAINER="${STALWART_CONTAINER:-stalwart}"
API="${STALWART_HTTP:-http://172.17.0.1:8090}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO="$(cd "$HERE/.." && pwd)"
LOG_DIR="${DNB_MAIL_LOG_DIR:-/root/dnb-mail}"
PINNED="https://github.com/stalwartlabs/webui/releases/download/v1.0.11/webui.zip"
WAIT="${FIX_WAIT_SECONDS:-90}"

refuse() { printf 'mail-webui-fix: REFUSED — %s. Nothing was changed.\n' "$*" | tee -a "${LOG:-/dev/null}" >&2; exit 1; }

[ "$#" -eq 0 ] || refuse "it takes no arguments"
command -v docker >/dev/null 2>&1 || refuse "docker is not available here"
command -v curl >/dev/null 2>&1 || refuse "curl is not available here"
command -v python3 >/dev/null 2>&1 || refuse "python3 is not available here"
docker inspect "$CONTAINER" >/dev/null 2>&1 </dev/null || refuse "no container named '$CONTAINER'"
mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/mail-webui-fix-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || { LOG=""; refuse "the log file could not be made"; }
TMPD="$(mktemp -d)" || refuse "no temporary folder"
trap 'rm -rf "$TMPD"' EXIT
say() { printf '%s\n' "$*" | tee -a "$LOG"; }

say "== mail-webui-fix — $(date -u +%Y-%m-%dT%H:%M:%SZ) =="
say "  this script $(sha256sum "$0" | cut -c1-12) · the checkout $(git -C "$REPO" rev-parse --short HEAD 2>/dev/null)"

# The recovery admin the running container was started with (Stalwart splits it at the first ":" and trims both halves).
ADMIN_USER=""; ADMIN_PASS=""
v="$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}' "$CONTAINER" </dev/null 2>/dev/null | sed -n 's/^STALWART_RECOVERY_ADMIN=//p' | tail -n1)"
case "$v" in *:*) ADMIN_USER="$(printf '%s' "${v%%:*}" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"; ADMIN_PASS="$(printf '%s' "${v#*:}" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')" ;; esac
unset v
[ -n "$ADMIN_USER" ] && [ -n "$ADMIN_PASS" ] || refuse "the running container has no recovery admin (STALWART_RECOVERY_ADMIN), so there is no credential the server is sure to accept; nothing was tried — send the diagnose log"
authcurl() { # curl with the password on stdin (a config file), never on the command line where ps would show it
  printf 'user = "%s:%s"\n' "$(printf '%s' "$ADMIN_USER" | sed 's/[\\"]/\\&/g')" "$(printf '%s' "$ADMIN_PASS" | sed 's/[\\"]/\\&/g')" \
    | curl -s -m 30 -K - "$@"
}
jmap() { # JSON-file → response file; prints the HTTP code
  authcurl -o "$2" -w '%{http_code}' -H 'Content-Type: application/json' --data-binary @"$1" "$API/jmap"
}
# What the server hands out on /account/: prints "2" (a 2.x web screen), "1" (1.x) or "?"
webui_major() {
  local code js
  code="$(curl -s -m 20 -H 'Cache-Control: no-cache' -o "$TMPD/app.json" -w '%{http_code}' "$API/account/stalwart-app.json?t=$(date +%s%N)")"
  if [ "$code" = 200 ] && python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$TMPD/app.json" 2>/dev/null; then
    python3 -c 'import json,sys; print(str(json.load(open(sys.argv[1])).get("version","?")).split(".")[0][:3])' "$TMPD/app.json"; return
  fi
  curl -s -m 20 -o "$TMPD/account.html" "$API/account/?t=$(date +%s%N)"
  js="$(sed -nE 's/.*<script[^>]*type="module"[^>]*src="([^"]+)".*/\1/p' "$TMPD/account.html" | head -n1)"
  case "$js" in ''|*://*|*..*) echo "?"; return ;; esac
  js="${js#./}"; js="${js#/account/}"; js="${js#/}"
  curl -s -m 30 -o "$TMPD/main.js" "$API/account/$js"
  if grep -q 'client metadata documents' "$TMPD/main.js" 2>/dev/null; then echo 2
  elif grep -q 'stalwart-webui' "$TMPD/main.js" 2>/dev/null; then echo 1
  else echo "?"; fi
}

# ── 1. Read and check (the two checks that need no sign-in come first) ───────────────────────────────────────────────
disc="$(curl -s -m 20 "$API/api/discover/admin" | python3 -c 'import json,sys; d=json.load(sys.stdin); print("yes" if d.get("client_id_metadata_document_supported") is True else "no")' 2>/dev/null)"
[ "$disc" = no ] || refuse "the server's sign-in discovery does not look like Stalwart 0.16 (client metadata documents: ${disc:-unreadable}); this fix is for 0.16 only — send the diagnose log instead"
before="$(webui_major)"
say "  before: the server hands out web screen ${before}.x · discovery offers client metadata documents: no (Stalwart 0.16)"
code="$(authcurl -o "$TMPD/session.json" -w '%{http_code}' "$API/jmap/session")"
[ "$code" = 200 ] || refuse "the recovery admin's one sign-in was not accepted (HTTP $code); nothing else was tried — send the log"
ACCT="$(python3 -c '
import json, sys
p = json.load(open(sys.argv[1])).get("primaryAccounts") or {}
print(p.get("urn:stalwart:jmap") or next(iter(p.values()), ""))' "$TMPD/session.json" 2>/dev/null)"
case "$ACCT" in ''|*[!A-Za-z0-9_-]*) refuse "the admin session names no account" ;; esac
printf '{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Application/get",{"accountId":"%s","ids":null},"0"]]}' "$ACCT" > "$TMPD/get.json"
code="$(jmap "$TMPD/get.json" "$TMPD/get.out")"
[ "$code" = 200 ] || refuse "reading the Application record answered HTTP $code"
python3 - "$TMPD/get.out" > "$TMPD/rec" <<'PY' || refuse "the Application record is not the one expected: $(cat "$TMPD/rec" 2>/dev/null | head -n1)"
import json, re, sys
r = json.load(open(sys.argv[1]))["methodResponses"][0]
if r[0] == "error":
    print("the server answered an error"); sys.exit(1)
apps = r[1].get("list") or []
if len(apps) != 1:
    print("%d records, expected exactly 1" % len(apps)); sys.exit(1)
a = apps[0]
pre = sorted(str(x).strip("/") for x in (a.get("urlPrefix") or []))
if pre != ["account", "admin"]:
    print("its prefixes are not /admin and /account"); sys.exit(1)
rid, url = str(a.get("id", "")), str(a.get("resourceUrl", ""))
if not re.fullmatch(r"[A-Za-z0-9_-]{1,40}", rid):
    print("its id is unreadable"); sys.exit(1)
print(rid); print(url)
PY
RID="$(sed -n 1p "$TMPD/rec")"; OLDURL="$(sed -n 2p "$TMPD/rec")"
case "$OLDURL" in https://github.com/stalwartlabs/webui/releases/*) shown="$OLDURL" ;; *) shown="<another address, not printed>" ;; esac
say "  the web screen record: $RID · downloads from: $shown"
if [ "$OLDURL" = "$PINNED" ] && [ "$before" = 1 ]; then
  say "  already pinned to v1.0.11 and handing out web screen 1.x: nothing to do."
  say "RESULT: nothing changed — already fixed"
  printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"; exit 0
fi

# ── 2. Ask ───────────────────────────────────────────────────────────────────────────────────────────────────────────
say ""
say "  About to change ONE setting on the mail server: the web screen record's download address"
say "    from: $shown"
say "    to:   $PINNED"
say "  and then ask the server to download it again (its own UpdateApps action). Mail, accounts and other settings"
say "  are not touched; the server is not restarted."
printf '  Type YES to go ahead: '
read -r answer || answer=""
printf '%s\n' "  answer: $( [ "$answer" = YES ] && echo YES || echo '<not YES>')" >> "$LOG"
if [ "$answer" != YES ]; then
  say "RESULT: you did not type YES — nothing changed"
  printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"; exit 2
fi

# ── 3. Change the address ───────────────────────────────────────────────────────────────────────────────────────────
printf '{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Application/set",{"accountId":"%s","update":{"%s":{"resourceUrl":"%s"}}},"0"]]}' \
  "$ACCT" "$RID" "$PINNED" > "$TMPD/set.json"
code="$(jmap "$TMPD/set.json" "$TMPD/set.out")"
ok="$(python3 -c '
import json, sys
r = json.load(open(sys.argv[1]))["methodResponses"][0]
print("yes" if r[0] == "x:Application/set" and sys.argv[2] in (r[1].get("updated") or {}) else "no")' "$TMPD/set.out" "$RID" 2>/dev/null)"
if [ "$code" != 200 ] || [ "$ok" != yes ]; then
  say "  setting the address: HTTP $code, updated: ${ok:-no}"
  say "RESULT: REFUSED by the server — nothing was changed (send the log)"
  printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"; exit 1
fi
say "  step 3: the address is now v1.0.11 (HTTP $code, updated)"

# ── 4. Download it again ─────────────────────────────────────────────────────────────────────────────────────────────
printf '{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Action/set",{"accountId":"%s","create":{"u1":{"@type":"UpdateApps"}}},"0"]]}' "$ACCT" > "$TMPD/act.json"
code="$(jmap "$TMPD/act.json" "$TMPD/act.out")"
ok="$(python3 -c '
import json, sys
r = json.load(open(sys.argv[1]))["methodResponses"][0]
print("yes" if r[0] == "x:Action/set" and "u1" in (r[1].get("created") or {}) else "no")' "$TMPD/act.out" 2>/dev/null)"
if [ "$code" = 200 ] && [ "$ok" = yes ]; then
  say "  step 4: UpdateApps accepted (HTTP $code)"
else
  say "  step 4: UpdateApps not accepted (HTTP $code); the address change alone also discards the cached web screen — checking"
fi

# ── 5. Verify ────────────────────────────────────────────────────────────────────────────────────────────────────────
now=""; t=0
while [ "$t" -le "$WAIT" ]; do
  now="$(webui_major)"; [ "$now" = 1 ] && break
  sleep 5; t=$((t + 5))
done
disc2="$(curl -s -m 20 -o /dev/null -w '%{http_code}' "$API/api/discover/admin")"
adm="$(curl -s -m 20 -o /dev/null -w '%{http_code}' "$API/admin/")"
say "  after: the server hands out web screen ${now}.x · /admin/ HTTP $adm · sign-in discovery HTTP $disc2"
if [ "$now" = 1 ] && [ "$disc2" = 200 ] && [ "$adm" = 200 ]; then
  say "RESULT: FIXED — web screen 1.x is back. Open https://mail.dishnetuganda.com/account/login in a private window"
  say "  and sign in. If mail-webui-diagnose printed URGENT, change the admin password straight away."
  rc=0
else
  say "RESULT: CHANGED BUT NOT VERIFIED — the address is set to v1.0.11, but the server does not yet hand out web screen 1.x."
  say "  Send the log. Do not restart or pull anything."
  rc=3
fi
printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"
exit "$rc"
