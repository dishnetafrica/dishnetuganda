#!/usr/bin/env bash
#
# mail-webui-fix.sh — puts back the web screen that matches the mail server, so the admin and account pages at
# https://mail.dishnetuganda.com can sign in again. Run as root on the host, AFTER scripts/mail-webui-diagnose.sh said
# "CAUSE CONFIRMED":
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/mail-webui-fix.sh
#
# The cause, from Stalwart's own source: a Stalwart 0.16 server keeps its web screen as an "Application" record that,
# by default, downloads https://github.com/stalwartlabs/webui/releases/latest/download/webui.zip. Since 26 Oct 2026
# "latest" is web screen 2.x, made for Stalwart 1.x; its sign-in needs "client metadata documents", which no 0.16
# server offers, and stops with "Sign-in is not configured". Stalwart's own last 0.16 release pins web screen v1.0.11.
# This script does the same here, through the server's own admin API:
#
#   checks, nothing changed yet:
#   1. from the host, without signing in: the server is 0.16 (its sign-in discovery offers no client metadata
#      documents) and it hands out web screen 2.x;
#   2. inside the container: curl is there and the container was started with a recovery admin;
#   3. inside the container: GitHub hands out web screen v1.0.11 (downloaded to nowhere), because on older 0.16 builds
#      the server deletes its cached screen before downloading the new one;
#   4. inside the container, signed in as the recovery admin over the container's own loopback: the one web screen
#      record (prefixes /admin and /account) and its current download address;
#   then you type YES, and:
#   5. the record's download address is set to .../releases/download/v1.0.11/webui.zip (nothing else changes);
#   6. the server's own "UpdateApps" action downloads it;
#   7. from the host, without signing in: the server now hands out web screen 1.x — a file that only 1.0.11 has
#      (icons.svg) answers as an image, and the 2.x files answer as the page instead.
#
# Every signed-in call runs INSIDE the container against 127.0.0.1:8080 with the credential the container was started
# with (STALWART_RECOVERY_ADMIN). The container's own shell reads it and hands it to curl on standard input: it is never
# on the host, never on a command line, never printed. Stalwart never bans its loopback address, so a refused sign-in
# cannot lock anyone out (from anywhere else, too many failed sign-ins as "admin" ban an address for good, and here
# that would be the address the whole mail website comes through). The script restarts nothing, pulls no image, and
# changes no mail, account, domain or setting other than that one address.
#
# The log: /root/dnb-mail/mail-webui-fix-<UTC>.log, mode 600 — send back the LOG FILE (cat it), not the terminal.
# Exit: 0 fixed and verified (or nothing to do); 2 you did not type YES (nothing changed); 3 changed but not verified;
#       1 refused (nothing changed).
set -uo pipefail
umask 077

CONTAINER="${STALWART_CONTAINER:-stalwart}"
API="${STALWART_HTTP:-http://172.17.0.1:8090}"
PUBLIC="${STALWART_PUBLIC:-https://mail.dishnetuganda.com}"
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
done_log() { printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"; }

say "== mail-webui-fix — $(date -u +%Y-%m-%dT%H:%M:%SZ) =="
say "  this script $(sha256sum "$0" | cut -c1-12) · the checkout $(git -C "$REPO" rev-parse --short HEAD 2>/dev/null)"

# A signed-in admin-API call, run by the container's own shell against its loopback. $1 is the JSON body (no secret);
# the credential goes from the container's environment to curl's standard input as a config line, escaped for it.
# Prints the response body, then a last line with the HTTP code.
INNER='{ printf "user = \""; printf "%s" "$STALWART_RECOVERY_ADMIN" | sed -e "s/[\\\\\"]/\\\\&/g"; printf "\"\n"; } | curl -sS --max-time 120 -K - -H "Content-Type: application/json" --data-binary "$1" -w "\n%{http_code}" http://127.0.0.1:8080/jmap'
cjmap() { # BODY OUTFILE → prints the HTTP code
  docker exec "$CONTAINER" sh -c "$INNER" sh "$1" > "$TMPD/cj.raw" 2>/dev/null </dev/null
  sed '$d' "$TMPD/cj.raw" > "$2"; tail -n 1 "$TMPD/cj.raw" | tr -cd '0-9'
}
# What the server hands out on /account/, read without signing in. Prints "2", "1" or "?". Measured on the release
# zips (12 Dec): 2.2.0 has stalwart-app.json, no icons.svg, and the 2.x sign-in text in its main script; 1.0.11 has
# icons.svg, no stalwart-app.json, and keeps its client name in another script than the main one.
webui_major() {
  local ct js t
  t="$(date +%s%N)"
  ct="$(curl -s -m 20 -o "$TMPD/app.json" -w '%{http_code} %{content_type}' "$BASE/account/stalwart-app.json?t=$t")"
  if [ "${ct%% *}" = 200 ] && python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$TMPD/app.json" 2>/dev/null; then
    python3 -c 'import json,sys; print(str(json.load(open(sys.argv[1])).get("version","?")).split(".")[0][:3])' "$TMPD/app.json"; return
  fi
  ct="$(curl -s -m 20 -o /dev/null -w '%{http_code} %{content_type}' "$BASE/account/icons.svg?t=$t")"
  curl -s -m 20 -o "$TMPD/account.html" "$BASE/account/?t=$t"
  js="$(sed -nE 's/.*<script[^>]*type="module"[^>]*src="([^"]+)".*/\1/p' "$TMPD/account.html" | head -n1)"
  case "$js" in ''|*://*|*..*) echo "?"; return ;; esac
  js="${js#./}"; js="${js#/account/}"; js="${js#/}"
  curl -s -m 30 -o "$TMPD/main.js" "$BASE/account/$js"
  if grep -q 'client metadata documents' "$TMPD/main.js" 2>/dev/null; then echo 2
  elif [ -s "$TMPD/main.js" ] && case "$ct" in "200 image/svg+xml"*) true ;; *) false ;; esac; then echo 1
  else echo "?"; fi
}

# The reads without signing in go to the host's own published address, or, when that does not answer, to the public
# address through Traefik (as a browser does). They are GETs of the sign-in discovery and of the web screen's files.
BASE=""
for b in "$API" "$PUBLIC"; do
  [ "$(curl -s -m 8 -o /dev/null -w '%{http_code}' "$b/api/discover/admin" 2>/dev/null)" = 200 ] && { BASE="$b"; break; }
done
[ -n "$BASE" ] || refuse "neither $API nor $PUBLIC answers the sign-in discovery"
say "  reads without signing in go to: $BASE"
# Who serves 172.17.0.1:8092 (the live Traefik route's backend on 12 Dec): names and ports only.
say "  listening on :8092: $(ss -ltnpH 2>/dev/null | awk '$4 ~ /:8092$/ { p = $6; sub(/.*\(\("/, "", p); sub(/".*/, "", p); printf "%s(%s) ", $4, p }' | cut -c1-120)· containers publishing it: $(docker ps --format '{{.Names}} {{.Ports}}' </dev/null 2>/dev/null | awk '/:8092->/ { printf "%s ", $1 }' | cut -c1-120)"


# ── 1. From the host, without signing in ────────────────────────────────────────────────────────────────────────────
disc="$(curl -s -m 20 "$BASE/api/discover/admin" | python3 -c 'import json,sys; d=json.load(sys.stdin); print("yes" if d.get("client_id_metadata_document_supported") is True else "no")' 2>/dev/null)"
[ "$disc" = no ] || refuse "the server's sign-in discovery does not look like Stalwart 0.16 (client metadata documents: ${disc:-unreadable}); this fix is for 0.16 only — send the diagnose log instead"
before="$(webui_major)"
say "  1. the server is Stalwart 0.16 (no client metadata documents) and hands out web screen ${before}.x"

# ── 2. Inside the container: curl, and a recovery admin (presence only) ──────────────────────────────────────────────
pre="$(docker exec "$CONTAINER" sh -c 'command -v curl >/dev/null 2>&1 && echo curl=yes || echo curl=no; command -v sed >/dev/null 2>&1 && echo sed=yes || echo sed=no; case "${STALWART_RECOVERY_ADMIN:-}" in ?*:?*) echo admin=set ;; *) echo admin=unset ;; esac' </dev/null 2>/dev/null | tr -cd 'a-z=\n')"
say "  2. inside the container: $(printf '%s' "$pre" | tr '\n' ' ')"
case "$pre" in *curl=yes*) ;; *) refuse "the container has no curl, so the admin API cannot be reached over its loopback" ;; esac
case "$pre" in *sed=yes*) ;; *) refuse "the container has no sed" ;; esac
case "$pre" in *admin=set*) ;; *) refuse "the container was not started with a recovery admin (STALWART_RECOVERY_ADMIN); nothing was tried — send the diagnose log" ;; esac

# The server that answers $BASE must be this container: its public signing keys (jwks), read both ways, must match.
# They are public keys (nothing secret); only a short hash of each is printed.
JWP="$(curl -s -m 20 "$BASE/api/discover/admin" | python3 -c '
import json, sys, urllib.parse
u = json.load(sys.stdin).get("jwks_uri", "")
p = urllib.parse.urlparse(u).path
print(p if p.startswith("/") and all(c.isalnum() or c in "/._-" for c in p) else "")' 2>/dev/null)"
[ -n "$JWP" ] || refuse "the sign-in discovery names no signing-key address, so this container cannot be shown to be the server behind $BASE"
curl -s -m 20 -o "$TMPD/jw.pub" "$BASE$JWP"
docker exec "$CONTAINER" curl -s -m 20 "http://127.0.0.1:8080$JWP" </dev/null > "$TMPD/jw.ct" 2>/dev/null \
  || refuse "the container's own loopback did not answer its signing-key address"
jpub="$(sha256sum < "$TMPD/jw.pub" | cut -c1-12)"; jct="$(sha256sum < "$TMPD/jw.ct" | cut -c1-12)"
say "  signing keys: through $BASE $jpub ($(wc -c < "$TMPD/jw.pub") bytes) · inside the container $jct ($(wc -c < "$TMPD/jw.ct") bytes)"
[ "$jpub" = "$jct" ] || refuse "the server behind $BASE does not show the same signing keys as this container: it may be another server, and changing this one would not fix the page you see"
if [ "$(wc -c < "$TMPD/jw.pub")" -gt 40 ]; then
  say "  the server behind $BASE is this container: same signing keys"
else
  say "  the signing keys are empty both ways, so they cannot prove it is the same server; step 7 checks the result through $BASE"
fi

# ── 3. Inside the container: GitHub hands out v1.0.11 ───────────────────────────────────────────────────────────────
gh="$(docker exec "$CONTAINER" curl -sSL -o /dev/null --max-time 90 -w '%{http_code} %{size_download}' "$PINNED" </dev/null 2>/dev/null | tr -cd '0-9 ')"
say "  3. from inside the container, GitHub's web screen v1.0.11: HTTP ${gh%% *}, ${gh#* } bytes"
[ "${gh%% *}" = 200 ] && [ "${gh#* }" -gt 50000 ] 2>/dev/null || refuse "the container cannot download web screen v1.0.11 from GitHub right now, and on older 0.16 builds a failed download leaves the admin pages blank; try again later"

# ── 4. Inside the container, signed in over loopback: the record ────────────────────────────────────────────────────
code="$(cjmap '{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Application/get",{"ids":null},"0"]]}' "$TMPD/get.out")"
[ "$code" = 200 ] || refuse "the recovery admin's sign-in over the container's loopback answered HTTP ${code:-none} (a refusal there bans nobody); nothing else was tried — send the log"
python3 - "$TMPD/get.out" > "$TMPD/rec" <<'PY' || refuse "the web screen record is not the one expected: $(head -n1 "$TMPD/rec" 2>/dev/null)"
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
say "  4. the web screen record $RID downloads from: $shown"
if [ "$OLDURL" = "$PINNED" ] && [ "$before" = 1 ]; then
  say "RESULT: nothing changed — already fixed (pinned to v1.0.11 and handing out web screen 1.x)"
  done_log; exit 0
fi

# ── Ask ─────────────────────────────────────────────────────────────────────────────────────────────────────────────
say ""
say "  About to change ONE setting on the mail server: the web screen record's download address"
say "    from: $shown"
say "    to:   $PINNED"
say "  and then ask the server to download it (its own UpdateApps action). Mail, accounts and other settings are not"
say "  touched; the server is not restarted."
printf '  Type YES to go ahead: '
read -r answer || answer=""
printf '%s\n' "  answer: $( [ "$answer" = YES ] && echo YES || echo '<not YES>')" >> "$LOG"
if [ "$answer" != YES ]; then
  say "RESULT: you did not type YES — nothing changed"
  done_log; exit 2
fi

# ── 5. The address ──────────────────────────────────────────────────────────────────────────────────────────────────
code="$(cjmap "{\"using\":[\"urn:ietf:params:jmap:core\",\"urn:stalwart:jmap\"],\"methodCalls\":[[\"x:Application/set\",{\"update\":{\"$RID\":{\"resourceUrl\":\"$PINNED\"}}},\"0\"]]}" "$TMPD/set.out")"
ok="$(python3 -c '
import json, sys
r = json.load(open(sys.argv[1]))["methodResponses"][0]
print("yes" if r[0] == "x:Application/set" and sys.argv[2] in (r[1].get("updated") or {}) else "no")' "$TMPD/set.out" "$RID" 2>/dev/null)"
if [ "$code" != 200 ] || [ "$ok" != yes ]; then
  say "  5. setting the address: HTTP ${code:-none}, updated: ${ok:-no}"
  say "RESULT: REFUSED by the server — nothing was changed (send the log)"
  done_log; exit 1
fi
say "  5. the address is now v1.0.11 (HTTP $code, updated)"

# ── 6. Download it ──────────────────────────────────────────────────────────────────────────────────────────────────
code="$(cjmap '{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Action/set",{"create":{"u1":{"@type":"UpdateApps"}}},"0"]]}' "$TMPD/act.out")"
ok="$(python3 -c '
import json, sys
r = json.load(open(sys.argv[1]))["methodResponses"][0]
print("yes" if r[0] == "x:Action/set" and "u1" in (r[1].get("created") or {}) else "no")' "$TMPD/act.out" 2>/dev/null)"
say "  6. UpdateApps: HTTP ${code:-none}, accepted: ${ok:-no} (accepted is not proof; step 7 is)"

# ── 7. Verify, without signing in ───────────────────────────────────────────────────────────────────────────────────
now=""; t=0
while :; do
  now="$(webui_major)"; [ "$now" = 1 ] && break
  [ "$t" -ge "$WAIT" ] && break
  sleep 5; t=$((t + 5))
done
icon="$(curl -s -m 20 -o /dev/null -w '%{http_code} %{content_type}' "$BASE/admin/icons.svg?t=$(date +%s%N)")"
disc2="$(curl -s -m 20 -o /dev/null -w '%{http_code}' "$BASE/api/discover/admin")"
adm="$(curl -s -m 20 -o /dev/null -w '%{http_code}' "$BASE/admin/")"
say "  7. now: web screen ${now}.x · /admin/icons.svg ${icon} · /admin/ HTTP $adm · sign-in discovery HTTP $disc2"
case "$icon" in "200 image/svg+xml"*) iconok=yes ;; *) iconok=no ;; esac
if [ "$now" = 1 ] && [ "$iconok" = yes ] && [ "$disc2" = 200 ] && [ "$adm" = 200 ]; then
  say "RESULT: FIXED — web screen 1.x is back."
  say "  Open https://mail.dishnetuganda.com/account/login in a private window and sign in. Type the password ONCE and"
  say "  carefully: through the website a wrong password counts towards a permanent ban of the website's address."
  rc=0
else
  say "RESULT: CHANGED BUT NOT VERIFIED — the address is set to v1.0.11, but the server does not yet hand out web screen 1.x."
  say "  Send the log. Do not restart, recreate or pull anything."
  rc=3
fi
done_log
exit "$rc"
