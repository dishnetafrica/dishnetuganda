#!/usr/bin/env bash
#
# mail-socat-check.sh — READ ONLY. The mail website (https://mail.dishnetuganda.com) reaches the Stalwart container
# through a `socat` process listening on 172.17.0.1:8092 (the live Traefik route's backend, found 12 Dec 2026), which
# nothing in this repository sets up. This says:
#
#   1. which process that is, as which user, since when, with what command line (anything password-like masked);
#   2. what started it — a systemd service (and whether it is enabled at boot), a login session (started by hand), a
#      container — and every other place on this host that names socat or port 8092 (systemd units, cron, rc.local);
#      from that: whether it COMES BACK AFTER A REBOOT;
#   3. where it forwards to, and whether that is an address the mail container keeps when it is recreated (the next
#      `docker compose up -d` recreates it once, because the image was pinned on 12 Dec);
#   4. whether it works now (the sign-in discovery through 8092), and how the container's own publish, 8090, answers;
#   5. why 8090 might reset connections: the server's list of blocked addresses — counted by reason, with only the
#      private (Docker and loopback) ones named. That one read is signed in, as the recovery admin, INSIDE the
#      container over its own loopback (which Stalwart never bans), with the credential the container was started with
#      (never on the host, never on a command line, never printed).
#
# Run as root on the host:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/mail-socat-check.sh
#
# It changes nothing, restarts nothing, stops nothing and sends no mail. It prints no password, key or token, and no
# public IP address (those are counted, never named).
# The log: /root/dnb-mail/mail-socat-check-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# Exit: 0 every part read; 3 something could not be read; 1 refused.
set -uo pipefail
umask 077

CONTAINER="${STALWART_CONTAINER:-stalwart}"
PORT="${SOCAT_PORT:-8092}"
GW="${SOCAT_ADDR:-172.17.0.1}"
PUBLISH="${STALWART_HTTP:-http://172.17.0.1:8090}"
PROC="${PROC_ROOT:-/proc}"
ETC="${ETC_ROOT:-/etc}"
LIBSD="${LIB_SYSTEMD:-/lib/systemd/system}"
LOG_DIR="${DNB_MAIL_LOG_DIR:-/root/dnb-mail}"

refuse() { printf 'mail-socat-check: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
# Anything password-like in a command line or a file line is masked; so is every IPv4 address outside the private
# (RFC 1918), loopback and link-local ranges.
mask() {
  sed -E 's/((pass(word)?|secret|token|key|auth)[A-Za-z_-]*[=:])[^ ,"]+/\1<masked>/Ig' \
    | python3 -c '
import ipaddress, re, sys
LOCAL = [ipaddress.ip_network(n) for n in ("10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16", "127.0.0.0/8", "169.254.0.0/16", "0.0.0.0/32")]
def m(x):
    s = x.group(0)
    try:
        a = ipaddress.ip_address(s)
    except ValueError:
        return s
    return s if any(a in n for n in LOCAL) else "<public-ip>"
for line in sys.stdin:
    sys.stdout.write(re.sub(r"\b(?:\d{1,3}\.){3}\d{1,3}\b", m, line))'
}

[ "$#" -eq 0 ] || refuse "it takes no arguments"
for c in docker curl python3 ss ps; do command -v "$c" >/dev/null 2>&1 || refuse "$c is not available here"; done
mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/mail-socat-check-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
TMPD="$(mktemp -d)" || refuse "no temporary folder"
trap 'rm -rf "$TMPD"' EXIT

{
  rc=0; unread() { [ "$rc" -eq 0 ] && rc=3; }
  REBOOT="UNKNOWN"; WHY=""; RECREATE="UNKNOWN"; RWHY=""
  printf '== mail-socat-check — %s — read only ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  this script %s\n' "$(sha256sum "$0" | cut -c1-12)"

  printf '\n== 1 — what listens on %s:%s ==\n' "$GW" "$PORT"
  ss -ltnpH 2>/dev/null | awk -v p=":$PORT" 'substr($4, length($4) - length(p) + 1) == p' > "$TMPD/ss"
  if [ ! -s "$TMPD/ss" ]; then
    printf '  NOTHING listens on port %s now: the mail website cannot be reaching the server through it\n' "$PORT"
    REBOOT="NOT RUNNING"; WHY="nothing listens on $PORT"
  fi
  PIDS="$(grep -oE 'pid=[0-9]+' "$TMPD/ss" | cut -d= -f2 | sort -un)"
  for pid in $PIDS; do
    comm="$(ps -o comm= -p "$pid" 2>/dev/null | head -n1)"
    printf '  listener %s — process %s (%s), user %s, started %s\n' "$(awk '{print $4}' "$TMPD/ss" | head -n1)" "$pid" "${comm:-?}" \
      "$(ps -o user= -p "$pid" 2>/dev/null | tr -d ' ')" "$(ps -o lstart= -p "$pid" 2>/dev/null | sed 's/  */ /g')"
    if [ -r "$PROC/$pid/cmdline" ]; then
      tr '\0' ' ' < "$PROC/$pid/cmdline" > "$TMPD/cmd.$pid"
      printf '  its command line: %s\n' "$(mask < "$TMPD/cmd.$pid" | cut -c1-300)"
    else
      printf '  its command line: NOT READ\n'; unread
    fi
    # the parents, up to pid 1
    chain=""; p="$pid"; n=0
    while [ -n "$p" ] && [ "$p" != 0 ] && [ "$n" -lt 12 ]; do
      pp="$(ps -o ppid= -p "$p" 2>/dev/null | tr -d ' ')"; [ -z "$pp" ] && break
      chain="$chain ← $(ps -o comm= -p "$pp" 2>/dev/null | head -n1)($pp)"; [ "$pp" = 1 ] && break; p="$pp"; n=$((n + 1))
    done
    printf '  started by:%s\n' "${chain:- ?}"

    printf '\n== 2 — what started it, and does it come back after a reboot ==\n'
    cg="$(cat "$PROC/$pid/cgroup" 2>/dev/null | sed -n 's/^0:://p; s/^[0-9]*:name=systemd://p' | head -n1)"
    printf '  its control group: %s\n' "${cg:-<not read>}"
    unit="$(printf '%s' "$cg" | tr '/' '\n' | grep -E '\.(service|scope)$' | tail -n1)"
    case "$unit" in
      session-*.scope)
        REBOOT="NO"; WHY="it was started by hand from a login session ($unit); nothing starts it again after a reboot" ;;
      docker-*.scope)
        cid="${unit#docker-}"; cid="${cid%.scope}"
        nm="$(docker ps --no-trunc --format '{{.ID}} {{.Names}}' </dev/null 2>/dev/null | awk -v c="$cid" '$1 == c { print $2 }')"
        pol="$(docker inspect -f '{{.HostConfig.RestartPolicy.Name}}' "${nm:-$cid}" </dev/null 2>/dev/null)"
        printf '  it runs in container %s, restart policy %s\n' "${nm:-?}" "${pol:-?}"
        case "$pol" in always|unless-stopped) REBOOT="YES"; WHY="its container $nm restarts with Docker ($pol)" ;;
          *) REBOOT="NO"; WHY="its container ${nm:-?} has restart policy '${pol:-none}'" ;; esac ;;
      *.service)
        en="$(systemctl is-enabled "$unit" 2>/dev/null | head -n1)"
        printf '  systemd unit %s: enabled at boot: %s · %s\n' "$unit" "${en:-?}" \
          "$(systemctl show -p FragmentPath -p Restart -p ActiveState "$unit" 2>/dev/null | tr '\n' ' ' | cut -c1-200)"
        case "$en" in enabled|enabled-runtime|static|alias) REBOOT="YES"; WHY="systemd unit $unit is $en" ;;
          transient|generated) REBOOT="NO"; WHY="systemd unit $unit is $en (made by systemd-run or at run time, not kept)" ;;
          *) REBOOT="NO"; WHY="systemd unit $unit is '${en:-unknown}', not enabled at boot" ;; esac ;;
      *) REBOOT="UNKNOWN"; WHY="its control group names no service, session or container" ;;
    esac
    break   # one listener is all there is to say about; a second would be printed in part 1's list
  done
  [ -n "$PIDS" ] || printf '\n== 2 — what started it ==\n  no process to look at\n'
  printf '  other places on this host that name socat or port %s (each could start it at boot):\n' "$PORT"
  found=0; places=""
  for f in "$ETC"/systemd/system/*.service "$ETC"/systemd/system/*/*.service "$LIBSD"/*.service "$ETC"/rc.local \
           "$ETC"/crontab "$ETC"/cron.d/* "$ETC"/supervisor/conf.d/* "$ETC"/network/if-up.d/*; do
    [ -f "$f" ] || continue
    if grep -qE "socat|[^0-9]$PORT([^0-9]|$)" "$f" 2>/dev/null; then
      found=1; places="$places $f"; printf '    %s:\n' "$f"; grep -nE "socat|[^0-9]$PORT([^0-9]|$)" "$f" | mask | cut -c1-200 | sed 's/^/      /'
    fi
  done
  if crontab -l >/dev/null 2>&1; then
    if crontab -l 2>/dev/null | grep -qE "socat|[^0-9]$PORT([^0-9]|$)"; then
      found=1; places="$places root-crontab"; printf '    root crontab:\n'; crontab -l 2>/dev/null | grep -nE "socat|[^0-9]$PORT([^0-9]|$)" | mask | cut -c1-200 | sed 's/^/      /'
    fi
  fi
  [ "$found" = 1 ] || printf '    none\n'
  if [ "$REBOOT" != YES ] && [ "$found" = 1 ]; then
    REBOOT="MAYBE"; WHY="${WHY:+$WHY — }but$places name socat or port $PORT (see above): one of them may start it at boot"
  fi

  printf '\n== 3 — where it forwards to, and does that survive a recreate of the mail container ==\n'
  tgt=""
  for pid in $PIDS; do [ -f "$TMPD/cmd.$pid" ] && tgt="$(grep -oE '(TCP4?|TCP6?)(-CONNECT)?:[^ ,]+:[0-9]+' "$TMPD/cmd.$pid" | tail -n1)"; break; done
  printf '  target: %s\n' "${tgt:-<not read>}"
  docker inspect -f '{{range $n, $v := .NetworkSettings.Networks}}{{$n}}={{$v.IPAddress}} {{end}}' "$CONTAINER" </dev/null 2>/dev/null > "$TMPD/nets" || true
  printf '  the mail container'"'"'s addresses now: %s\n' "$(cat "$TMPD/nets")"
  printf '  its publish: %s\n' "$(docker port "$CONTAINER" 8080 </dev/null 2>/dev/null | tr '\n' ' ')"
  th="$(printf '%s' "$tgt" | sed -E 's/^[A-Z0-9-]+://; s/:[0-9]+$//')"; tp="${tgt##*:}"
  if [ -z "$tgt" ]; then RECREATE="UNKNOWN"; RWHY="the target could not be read"
  elif grep -qE "=$th( |$)" "$TMPD/nets" && [ -n "$th" ]; then
    RECREATE="AT RISK"; RWHY="it points at the container's own address $th on its Docker network; Docker may give a recreated container another address"
  elif [ "$th:$tp" = "172.17.0.1:8090" ] || [ "$th:$tp" = "127.0.0.1:8090" ]; then
    RECREATE="YES"; RWHY="it points at the container's published port, which a recreate keeps"
  else
    case "$th" in [A-Za-z]*) RECREATE="YES, if the name resolves"; RWHY="it points at the name $th" ;;
      *) RECREATE="UNKNOWN"; RWHY="it points at $th:$tp, which is neither the container's address nor its publish" ;; esac
  fi

  printf '\n== 4 — does it work now ==\n'
  printf '  %s:%s/api/discover/admin: HTTP %s\n' "$GW" "$PORT" "$(curl -s -m 8 -o /dev/null -w '%{http_code}' "http://$GW:$PORT/api/discover/admin" 2>/dev/null; printf ' exit=%s' "$?")"
  printf '  %s/api/discover/admin (the container'"'"'s own publish): HTTP %s\n' "$PUBLISH" "$(curl -s -m 8 -o /dev/null -w '%{http_code}' "$PUBLISH/api/discover/admin" 2>/dev/null; printf ' exit=%s' "$?")"

  printf '\n== 5 — the server'"'"'s blocked addresses (signed in inside the container over loopback; read only) ==\n'
  INNER='{ printf "user = \""; printf "%s" "$STALWART_RECOVERY_ADMIN" | sed -e "s/[\\\\\"]/\\\\&/g"; printf "\"\n"; } | curl -sS --max-time 60 -K - -H "Content-Type: application/json" --data-binary "$1" -w "\n%{http_code}" http://127.0.0.1:8080/jmap'
  pre="$(docker exec "$CONTAINER" sh -c 'command -v curl >/dev/null 2>&1 && command -v sed >/dev/null 2>&1 && case "${STALWART_RECOVERY_ADMIN:-}" in ?*:?*) echo ready ;; *) echo no-admin ;; esac' </dev/null 2>/dev/null)"
  if [ "$pre" != ready ]; then
    printf '  not read: the container has no curl, sed or recovery admin (%s)\n' "${pre:-no answer}"; unread
  else
    docker exec "$CONTAINER" sh -c "$INNER" sh '{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:BlockedIp/get",{"ids":null},"0"]]}' </dev/null > "$TMPD/b.raw" 2>/dev/null
    code="$(tail -n 1 "$TMPD/b.raw" | tr -cd '0-9')"; sed '$d' "$TMPD/b.raw" > "$TMPD/b.json"
    printf '  x:BlockedIp/get: HTTP %s\n' "${code:-none}"
    python3 - "$TMPD/b.json" "$(cat "$TMPD/nets")" <<'PY' || { printf '  its answer could not be read: NOT READ\n'; unread; }
import ipaddress, json, re, sys
r = json.load(open(sys.argv[1]))["methodResponses"][0]
if r[0] == "error":
    print("  the server answered an error: %s" % re.sub(r"[^A-Za-z0-9 ._:-]", "", str(r[1].get("type")))[:60]); sys.exit(0)
lst = r[1].get("list") or []
LOCAL = [ipaddress.ip_network(n) for n in ("10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16", "127.0.0.0/8", "169.254.0.0/16", "fc00::/7", "::1/128", "fe80::/10")]
gws = set()
for part in sys.argv[2].split():
    ip = part.split("=")[-1]
    try:
        gws.add(str(ipaddress.ip_network(ip + "/16", strict=False).network_address + 1))
    except ValueError:
        pass
gws.update(["172.17.0.1"])
by, private, public = {}, [], 0
for b in lst:
    reason = re.sub(r"[^A-Za-z0-9]", "", str(b.get("reason", "?")))[:30] or "?"
    by[reason] = by.get(reason, 0) + 1
    a = str(b.get("address", ""))
    try:
        net = ipaddress.ip_network(a, strict=False)
    except ValueError:
        continue
    if any(net.version == n.version and net.subnet_of(n) for n in LOCAL):
        private.append((a, reason, str(b.get("createdAt", ""))[:19], str(b.get("expiresAt")) if b.get("expiresAt") else "never"))
    else:
        public += 1
print("  blocked addresses: %d (by reason: %s)" % (len(lst), ", ".join("%s %d" % kv for kv in sorted(by.items())) or "none"))
print("  public addresses among them: %d (not named)" % public)
if private:
    print("  PRIVATE addresses blocked (Docker or loopback — these can cut the server off from its own proxies):")
    for a, reason, c, e in private:
        print("    %s · %s · since %s · expires %s%s" % (a, reason, c, e, "  ← a Docker gateway" if a.split("/")[0] in gws else ""))
else:
    print("  no private address is blocked")
PY
  fi

  printf '\n== verdict ==\n'
  printf '  COMES BACK AFTER A REBOOT: %s — %s\n' "$REBOOT" "${WHY:-}"
  printf '  STILL RIGHT AFTER THE MAIL CONTAINER IS RECREATED: %s — %s\n' "$RECREATE" "${RWHY:-}"
  printf '\nexit %s (0 every part read; 3 something could not be read)\n' "$rc"
} 2>&1 | tee -a "$LOG"
printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"
exit "$(sed -nE 's/^exit ([0-9]) .*/\1/p' "$LOG" | tail -n1)"
