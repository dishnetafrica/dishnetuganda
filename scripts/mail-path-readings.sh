#!/usr/bin/env bash
#
# mail-path-readings.sh — READ ONLY. The readings that must come before any step of the mail website's durable path
# (root docs/mail-website-path-design-2026-12-12.md §4 R). Run as root on the host:
#
#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && bash scripts/mail-path-readings.sh
#
# R1  the mail container and whether the two relays point at it now
# R2  the two relay units, in full
# R3  Traefik's static configuration — THE GATE: forwardedHeaders / trustedIPs / proxyProtocol on its entrypoints
# R4  Traefik's route files (names, sizes, hashes), the live mail route in full, and watcher errors in its log
# R5  Docker's version and networking on this host
# R6  who else talks to 172.17.0.1:8092 and :8090, and to Stalwart's 8080 inside its network
# R7  Stalwart's HTTP, security, listener and allow-list settings   } signed in as the recovery admin INSIDE the
# R8  Stalwart's block list (the gateway's record in full)            } container over its loopback, as on 12 Dec
# R9  counts from Stalwart's own log (blocked connections by port, bans, header-less requests)
# R10 three harmless baseline probes on /healthz/live (110 quick requests through the website, one from the host to
#     8090, 110 inside the container) — they touch only in-memory rate counters
#
# It changes nothing anywhere, restarts nothing, writes no setting and no file outside its log. It prints no password,
# key, token, hash or e-mail address, no public IP address (each is replaced by a placeholder), and only the NAMES of
# environment variables. The signed-in reads use the credential the container was started with: the container's own
# shell hands it to curl on standard input, never on a command line, never on the host.
#
# The log: /root/dnb-mail/mail-path-readings-<UTC>.log, mode 600. Send back the LOG FILE (cat it), not the terminal.
# It takes about three minutes (R6 samples for a minute; R10 sends its requests).
# Exit: 0 every part read; 3 something could not be read; 1 refused.
set -uo pipefail
umask 077

CONTAINER="${STALWART_CONTAINER:-stalwart}"
NETWORK="${STALWART_NETWORK:-dishnet-mail_default}"
PUBLIC="${STALWART_PUBLIC:-https://mail.dishnetuganda.com}"
MAILHOST="${MAIL_HOST:-mail.dishnetuganda.com}"
GW_PUBLISH="${STALWART_HTTP:-http://172.17.0.1:8090}"
RELAY="${RELAY_ADDR:-172.17.0.1:8092}"
TRAEFIK_DIR="${TRAEFIK_DIR:-/etc/easypanel/traefik/config}"
DAEMON_JSON="${DOCKER_DAEMON_JSON:-/etc/docker/daemon.json}"
SAMPLES="${R6_SAMPLES:-3}"; SAMPLE_GAP="${R6_GAP:-30}"; PROBES="${R10_PROBES:-110}"
LOG_DIR="${DNB_MAIL_LOG_DIR:-/root/dnb-mail}"

refuse() { printf 'mail-path-readings: REFUSED — %s. Nothing was changed.\n' "$*" >&2; exit 1; }
# Masks: password-like values, basic-auth user lines, hashes, e-mail addresses, and every IPv4 address outside the
# private (RFC 1918), loopback and link-local ranges.
mask() {
  sed -E -e 's/((pass(word)?|secret|token|apikey|api_key|key|auth|credential|users?)[A-Za-z_-]*["'"'"']?[[:space:]]*[=:][[:space:]]*)[^ ,}]+/\1<masked>/Ig' \
         -e 's/\$(apr1|2[aby]?|5|6|argon2[a-z]*)\$[^ ,"'"'"']+/<hash>/g' \
         -e 's/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}/<email>/g' \
    | python3 -c '
import ipaddress, re, sys
LOCAL = [ipaddress.ip_network(n) for n in ("10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16", "127.0.0.0/8", "169.254.0.0/16", "0.0.0.0/32", "192.0.2.0/24")]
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
sec() { printf '\n== %s ==\n' "$*"; }

[ "$#" -eq 0 ] || refuse "it takes no arguments"
for c in docker curl python3 ss systemctl nsenter; do command -v "$c" >/dev/null 2>&1 || refuse "$c is not available here"; done
docker inspect "$CONTAINER" >/dev/null 2>&1 </dev/null || refuse "no container named '$CONTAINER'"
mkdir -p "$LOG_DIR" && chmod 700 "$LOG_DIR" || refuse "the log folder $LOG_DIR could not be made"
LOG="$LOG_DIR/mail-path-readings-$(date -u +%Y%m%dT%H%M%SZ).log"
( umask 077; : > "$LOG" ) && chmod 600 "$LOG" || refuse "the log file $LOG could not be made"
TMPD="$(mktemp -d)" || refuse "no temporary folder"
trap 'rm -rf "${TMPD:?}"' EXIT

# A signed-in admin-API call inside the container over its loopback; $1 is the JSON body (no secret). Prints the body
# then the HTTP code on a last line.
INNER='{ printf "user = \""; printf "%s" "$STALWART_RECOVERY_ADMIN" | sed -e "s/[\\\\\"]/\\\\&/g"; printf "\"\n"; } | curl -sS --max-time 60 -K - -H "Content-Type: application/json" --data-binary "$1" -w "\n%{http_code}" http://127.0.0.1:8080/jmap'
cjmap() { docker exec "$CONTAINER" sh -c "$INNER" sh "$1" </dev/null > "$TMPD/cj.raw" 2>/dev/null; sed '$d' "$TMPD/cj.raw" > "$2"; tail -n 1 "$TMPD/cj.raw" | tr -cd '0-9'; }

{
  rc=0; unread() { [ "$rc" -eq 0 ] && rc=3; }
  R3="UNKNOWN"; R3WHY=""; RELAYS="UNKNOWN"; FLAG="unread"; GWBLOCK="unread"
  printf '== mail-path-readings — %s — read only ==\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf '  this script %s\n' "$(sha256sum "$0" | cut -c1-12)"

  # ── R1 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
  sec "R1 — the mail container, and whether the relays point at it now"
  PID="$(docker inspect -f '{{.State.Pid}}' "$CONTAINER" </dev/null 2>/dev/null | tr -cd '0-9')"
  docker inspect -f '  image {{.Image}} · PID {{.State.Pid}} · started {{.State.StartedAt}} · restarts {{.RestartCount}}' "$CONTAINER" </dev/null 2>/dev/null | cut -c1-160
  docker inspect -f '{{range $n, $v := .NetworkSettings.Networks}}{{$n}}={{$v.IPAddress}} gw={{$v.Gateway}} {{end}}' "$CONTAINER" </dev/null 2>/dev/null > "$TMPD/nets"
  printf '  networks: %s\n' "$(cat "$TMPD/nets")"
  CIP="$(sed -nE "s/.*$NETWORK=([0-9.]+) .*/\1/p" "$TMPD/nets")"; CGW="$(sed -nE "s/.*$NETWORK=[0-9.]+ gw=([0-9.]+).*/\1/p" "$TMPD/nets")"
  printf '  %s IPAM: %s\n' "$NETWORK" "$(docker network inspect -f '{{json .IPAM.Config}}' "$NETWORK" </dev/null 2>/dev/null | cut -c1-200) (a subnet listed in the compose file would show there too; compare with dishnet-mail/docker-compose.yml)"
  ps -eo pid=,args= 2>/dev/null | awk '$2 ~ /(^|\/)(socat|nsenter)$/' | mask | cut -c1-220 | sed 's/^/  process /'
  b_ok=no; a_ok=no
  ps -eo args= 2>/dev/null | grep -E '^socat .*TCP-LISTEN:8092' | grep -qF "TCP:$CIP:8095" && b_ok=yes
  [ -n "$PID" ] && nsenter -t "$PID" -n ss -ltnpH 2>/dev/null | awk '$4 ~ /:8095$/' | grep -q socat && a_ok=yes
  printf '  relay-b targets the container'"'"'s address now (%s:8095): %s · relay-a listens on 8095 inside the container'"'"'s network now: %s\n' "${CIP:-?}" "$b_ok" "$a_ok"
  [ "$a_ok$b_ok" = yesyes ] && RELAYS=current || RELAYS="NOT current (a=$a_ok b=$b_ok)"

  # ── R2 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
  sec "R2 — the two relay units, in full"
  systemctl cat stalwart-relay-a stalwart-relay-b 2>&1 | mask | cut -c1-220 | sed 's/^/  /'
  systemctl show -p Id -p UnitFileState -p ActiveState -p Restart -p RestartUSec -p After -p Requires -p BindsTo -p PartOf -p ActiveEnterTimestamp -p DropInPaths \
    stalwart-relay-a stalwart-relay-b 2>/dev/null | mask | cut -c1-220 | sed 's/^/  /'

  # ── R3 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
  sec "R3 — Traefik's static configuration (THE GATE)"
  TSVC="$(docker service ls --format '{{.Name}} {{.Image}}' </dev/null 2>/dev/null | awk 'tolower($2) ~ /traefik/ { print $1; exit }')"
  : > "$TMPD/static"
  if [ -z "$TSVC" ]; then
    printf '  no swarm service runs a traefik image: NOT READ\n'; unread; R3WHY="Traefik's service was not found"
  else
    printf '  service %s · image %s\n' "$TSVC" "$(docker service inspect -f '{{.Spec.TaskTemplate.ContainerSpec.Image}}' "$TSVC" </dev/null 2>/dev/null | sed 's/@.*//')"
    docker service inspect -f '{{range .Spec.TaskTemplate.ContainerSpec.Args}}{{println .}}{{end}}' "$TSVC" </dev/null 2>/dev/null > "$TMPD/args"
    printf '  its arguments (%s):\n' "$(grep -c . "$TMPD/args")"; mask < "$TMPD/args" | cut -c1-200 | sed 's/^/    /'
    docker service inspect -f '{{range .Spec.TaskTemplate.ContainerSpec.Env}}{{println .}}{{end}}' "$TSVC" </dev/null 2>/dev/null > "$TMPD/env"
    printf '  its environment, names only: %s\n' "$(sed 's/=.*//' "$TMPD/env" | tr '\n' ' ' | cut -c1-300)"
    grep -iE '^TRAEFIK_(ENTRYPOINTS_[A-Z0-9]+_(FORWARDEDHEADERS|PROXYPROTOCOL|HTTP_MIDDLEWARES)|EXPERIMENTAL_FASTPROXY)' "$TMPD/env" | mask | sed 's/^/    gate-relevant: /'
    docker service inspect -f '{{range .Spec.TaskTemplate.ContainerSpec.Mounts}}{{.Source}} -> {{.Target}}{{println}}{{end}}' "$TSVC" </dev/null 2>/dev/null > "$TMPD/mounts"
    printf '  its mounts:\n'; sed 's/^/    /' "$TMPD/mounts"
    # the static file: --configFile=…, else a mounted traefik.(yml|yaml|toml|json)
    cf="$(grep -oiE -- '--configfile[= ]+[^ ]+' "$TMPD/args" | head -n1 | sed -E 's/--configfile[= ]+//I')"
    src=""
    while read -r s _ t; do
      case "$t" in "$cf"|*/traefik.yml|*/traefik.yaml|*/traefik.toml|*/traefik.json) src="$s"; [ -n "$cf" ] && [ "$t" = "$cf" ] && break ;; esac
      if [ -n "$cf" ] && [ -d "$s" ] && [ "${cf#"$t"/}" != "$cf" ]; then src="$s/${cf#"$t"/}"; break; fi
    done < "$TMPD/mounts"
    if [ -n "$src" ] && [ -f "$src" ]; then
      printf '  static file: %s (%s bytes, sha256 %s) — the lines that matter:\n' "$src" "$(wc -c < "$src")" "$(sha256sum < "$src" | cut -c1-12)"
      cp "$src" "$TMPD/static"
      grep -niE 'entrypoints|forwardedheaders|trustedips|insecure|proxyprotocol|middlewares|fastproxy|experimental|address|^\s*(http|https|web|websecure)\s*[:=]' "$src" | mask | cut -c1-200 | sed 's/^/    /'
    else
      printf '  static file: none found (configFile %s) — the arguments and environment above are the configuration\n' "${cf:-not given}"
    fi
    # The gate, over arguments, environment and the static file — conservative: ANY mention of forwardedHeaders,
    # trustedIPs, proxyProtocol, or (in the static file or arguments) an entrypoint middleware stops the design until
    # a person has read the lines shown here. Traefik's defaults (none of these) are what the design relies on.
    cat "$TMPD/args" "$TMPD/env" "$TMPD/static" > "$TMPD/all"
    grep -niE 'forwardedheaders|trustedips|proxyprotocol|middlewares' "$TMPD/all" > "$TMPD/gatehits" || true
    if [ -s "$TMPD/gatehits" ]; then
      R3="STOP"; R3WHY="Traefik's static configuration names $(grep -oiE 'forwardedheaders|trustedips|proxyprotocol|middlewares' "$TMPD/gatehits" | tr 'A-Z' 'a-z' | sort -u | tr '\n' ' ')— read these lines before any step:"
      printf '  the lines that stop the gate:\n'; mask < "$TMPD/gatehits" | cut -c1-200 | sed 's/^/    ! /'
    elif [ -z "$src" ] && ! grep -qiE 'entrypoints' "$TMPD/args" "$TMPD/env"; then R3="UNKNOWN"; R3WHY="no static file found and no entrypoint arguments: where Traefik reads its entrypoints is not established"
    else R3="PASS"; R3WHY="no forwardedHeaders, trustedIPs, proxyProtocol or entrypoint middleware anywhere in Traefik's static configuration"; fi
    printf '  R3 GATE: %s — %s\n' "$R3" "$R3WHY"
  fi

  # ── R4 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
  sec "R4 — Traefik's route files"
  if [ -d "$TRAEFIK_DIR" ]; then
    for f in "$TRAEFIK_DIR"/*; do [ -f "$f" ] && printf '  %-34s %7s bytes · %s · sha256 %s\n' "$(basename "$f")" "$(wc -c < "$f")" "$(date -u -r "$f" +%Y-%m-%dT%H:%MZ)" "$(sha256sum < "$f" | cut -c1-12)"; done
    mf="$(grep -l "$MAILHOST" "$TRAEFIK_DIR"/*.y*ml 2>/dev/null | head -n1)"
    if [ -n "$mf" ]; then
      printf '  the mail route file %s in full (masked):\n' "$(basename "$mf")"; mask < "$mf" | cut -c1-200 | sed 's/^/    | /'
    else printf '  no route file names %s: NOT READ\n' "$MAILHOST"; unread; fi
    printf '  mentions across the folder: %s routers for %s · ":8090" %s · ":8092" %s · "Forwarded" %s · "stalwart-strip-forwarded" %s\n' \
      "$(cat "$TRAEFIK_DIR"/*.y*ml 2>/dev/null | grep -cF "Host(\`$MAILHOST\`)")" "$MAILHOST" \
      "$(cat "$TRAEFIK_DIR"/*.y*ml 2>/dev/null | grep -c ':8090')" "$(cat "$TRAEFIK_DIR"/*.y*ml 2>/dev/null | grep -c ':8092')" \
      "$(cat "$TRAEFIK_DIR"/*.y*ml 2>/dev/null | grep -c 'Forwarded')" "$(cat "$TRAEFIK_DIR"/*.y*ml 2>/dev/null | grep -c 'stalwart-strip-forwarded')"
  else printf '  %s is not here: NOT READ\n' "$TRAEFIK_DIR"; unread; fi
  [ -n "$TSVC" ] && printf '  Traefik log, last 24 h: "Error occurred during watcher callback" %s times\n' \
    "$(docker service logs --since 24h "$TSVC" </dev/null 2>&1 | grep -c 'Error occurred during watcher callback')"

  # ── R5 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
  sec "R5 — Docker and the network on this host"
  printf '  docker %s · %s\n' "$(docker version --format '{{.Server.Version}}' </dev/null 2>/dev/null)" "$(iptables -V 2>/dev/null)"
  if [ -f "$DAEMON_JSON" ]; then printf '  %s: %s\n' "$DAEMON_JSON" "$(tr -d '\n' < "$DAEMON_JSON" | mask | cut -c1-300)"; else printf '  %s: none (Docker defaults: userland proxy on)\n' "$DAEMON_JSON"; fi
  printf '  nat DOCKER: %s RETURN rules · rules for 8090/8092: %s\n' "$(iptables -t nat -S DOCKER 2>/dev/null | grep -c -- '-j RETURN')" \
    "$(iptables -t nat -S DOCKER 2>/dev/null | grep -cE -- '--dport (8090|8092)\b')"
  printf '  route to the container: %s\n' "$(ip route get "${CIP:-172.20.0.2}" 2>/dev/null | head -n1 | mask)"
  printf '  listeners on 8090/8092: %s\n' "$(ss -ltnpH 2>/dev/null | awk '$4 ~ /:(8090|8092)$/ { p = $6; sub(/.*\(\("/, "", p); sub(/".*/, "", p); printf "%s(%s) ", $4, p }')"
  if [ -n "$TSVC" ]; then
    tid="$(docker ps -q -f "name=$TSVC" </dev/null 2>/dev/null | head -n1)"
    printf '  Traefik task'"'"'s networks: %s\n' "$(docker inspect -f '{{range $n, $v := .NetworkSettings.Networks}}{{$n}}={{$v.IPAddress}} {{end}}' "$tid" </dev/null 2>/dev/null)"
  fi
  mine="$(hostname -I 2>/dev/null)"; ans="$(getent ahostsv4 "$MAILHOST" 2>/dev/null | awk '{print $1}' | sort -u)"
  allmine=yes; [ -z "$ans" ] && allmine=unknown
  for a in $ans; do case " $mine " in *" $a "*) ;; *) allmine=no ;; esac; done
  printf '  every address %s resolves to is this host: %s (no means something sits in front of Traefik)\n' "$MAILHOST" "$allmine"

  # ── R6 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
  sec "R6 — who talks to ${RELAY} and to the 8090 publish (${SAMPLES} samples, ${SAMPLE_GAP} s apart)"
  docker ps -q </dev/null 2>/dev/null | xargs -r docker inspect -f '{{.Name}}{{range .NetworkSettings.Networks}} {{.IPAddress}}{{end}}' 2>/dev/null | sed 's#^/##' > "$TMPD/cmap"
  name_of() { local n; n="$(awk -v a="$1" '{ for (i = 2; i <= NF; i++) if ($i == a) { print $1; exit } }' "$TMPD/cmap")"; printf '%s' "${n:-$1}"; }
  i=1
  while [ "$i" -le "$SAMPLES" ]; do
    for port in 8092 8090; do
      peers="$(ss -tnH state established "( sport = :$port )" 2>/dev/null | awk '{print $4}' | sed -E 's/:[0-9]+$//; s/^\[|\]$//g' | sort | uniq -c | awk '{print $2"x"$1}')"
      out=""; for p in $peers; do out="$out $(name_of "${p%x*}")(${p##*x})"; done
      printf '  sample %s, port %s: %s\n' "$i" "$port" "$(printf '%s' "${out:- none}" | mask)"
    done
    [ "$i" -lt "$SAMPLES" ] && sleep "$SAMPLE_GAP"; i=$((i + 1))
  done
  if [ -n "$PID" ]; then
    printf '  inside the container'"'"'s network, connections to 8080 by peer: %s\n' "$(nsenter -t "$PID" -n ss -tnH state established '( sport = :8080 )' 2>/dev/null | awk '{print $4}' | sed -E 's/:[0-9]+$//' | sort | uniq -c | awk '{printf "%s(%s) ", $2, $1}' | mask)"
    printf '  listening on 8095 inside it: %s\n' "$(nsenter -t "$PID" -n ss -ltnpH 2>/dev/null | awk '$4 ~ /:8095$/ { p = $6; sub(/.*\(\("/, "", p); sub(/".*/, "", p); printf "%s(%s) ", $4, p }')"
  fi
  printf '  containers whose environment or labels mention 8090, 8092 or %s (names only):\n' "$MAILHOST"
  hits=0
  for c in $(docker ps --format '{{.Names}}' </dev/null 2>/dev/null); do
    k="$(docker inspect -f '{{range .Config.Env}}{{println .}}{{end}}{{range $k, $v := .Config.Labels}}{{$k}}={{$v}}{{println}}{{end}}' "$c" </dev/null 2>/dev/null \
      | grep -E "8090|8092|$MAILHOST" | sed 's/=.*//' | tr '\n' ' ')"
    [ -n "$k" ] && { hits=1; printf '    %s: %s\n' "$c" "$k"; }
  done
  [ "$hits" = 1 ] || printf '    none\n'
  printf '  files under /etc/cron*, /var/spool/cron, /etc/systemd/system naming 8090 or 8092: %s\n' \
    "$(grep -rlE '8090|8092' /etc/cron* /var/spool/cron /etc/systemd/system 2>/dev/null | tr '\n' ' ')"

  # ── R7 / R8 ─────────────────────────────────────────────────────────────────────────────────────────────────────
  sec "R7 — Stalwart's settings (signed in inside the container over loopback)"
  pre="$(docker exec "$CONTAINER" sh -c 'command -v curl >/dev/null 2>&1 && command -v sed >/dev/null 2>&1 && case "${STALWART_RECOVERY_ADMIN:-}" in ?*:?*) echo ready ;; *) echo no-admin ;; esac' </dev/null 2>/dev/null)"
  if [ "$pre" != ready ]; then
    printf '  not read: the container has no curl, sed or recovery admin (%s)\n' "${pre:-no answer}"; unread
  else
    code="$(cjmap '{"using":["urn:ietf:params:jmap:core","urn:stalwart:jmap"],"methodCalls":[["x:Http/get",{"ids":["singleton"]},"h"],["x:Security/get",{"ids":["singleton"]},"s"],["x:SystemSettings/get",{"ids":["singleton"]},"y"],["x:NetworkListener/get",{"ids":null},"l"],["x:AllowedIp/get",{"ids":null},"a"],["x:BlockedIp/get",{"ids":null},"b"]]}' "$TMPD/s.json")"
    printf '  one request, six reads: HTTP %s\n' "${code:-none}"
    SSHIP="$(printf '%s' "${SSH_CLIENT:-}" | awk '{print $1}')"
    python3 - "$TMPD/s.json" "$CGW" "$SSHIP" > "$TMPD/s.out" <<'PY' || { printf '  the answer could not be read: NOT READ\n'; unread; }
import ipaddress, json, re, sys
LOCAL = [ipaddress.ip_network(n) for n in ("10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16", "127.0.0.0/8", "169.254.0.0/16", "fc00::/7", "::1/128", "fe80::/10")]
def local(a):
    try:
        n = ipaddress.ip_network(str(a), strict=False)
    except ValueError:
        return False
    return any(n.version == l.version and n.subnet_of(l) for l in LOCAL)
def clean(v, k=80):
    return re.sub(r"[^A-Za-z0-9 ._:/*,=\[\]{}()-]", "", json.dumps(v) if not isinstance(v, str) else v)[:k]
resp = {c: (n, a) for n, a, c in json.load(open(sys.argv[1]))["methodResponses"]}
gw, sship = sys.argv[2], sys.argv[3]
def got(c):
    n, a = resp.get(c, ("error", {"type": "missing"}))
    if n == "error":
        print("  %s: the server answered an error: %s" % (c, clean(a.get("type")))); return None
    return a.get("list") or []
h = got("h")
if h is not None:
    x = h[0] if h else {}
    print("  Http: useXForwarded %s · rateLimitAnonymous %s · rateLimitAuthenticated %s · allowedEndpoints %s · response header names %s"
          % (x.get("useXForwarded"), clean(x.get("rateLimitAnonymous")), clean(x.get("rateLimitAuthenticated")),
             "default" if x.get("allowedEndpoints") in (None, "200", {"else": "200"}) else "CUSTOMISED: " + clean(x.get("allowedEndpoints")),
             clean(sorted((x.get("responseHeaders") or {}).keys()) if isinstance(x.get("responseHeaders"), dict) else x.get("responseHeaders"))))
    print("FLAG=%s" % ("true" if x.get("useXForwarded") is True else "false"))
s = got("s")
if s is not None:
    x = s[0] if s else {}
    keys = [k for k in sorted(x) if re.search(r"(Rate|Period)$", k)]
    print("  Security: " + " · ".join("%s %s" % (k, clean(x.get(k), 40)) for k in keys)[:600])
    sp = x.get("scanBanPaths")
    print("  scanBanPaths: %s" % (("%d patterns" % len(sp)) if isinstance(sp, (list, dict)) else clean(sp)))
y = got("y")
if y is not None:
    x = y[0] if y else {}
    print("  SystemSettings.proxyTrustedNetworks: %s" % (clean(x.get("proxyTrustedNetworks")) or "empty"))
l = got("l")
if l is not None:
    for x in l:
        print("  listener %s: bind %s · protocol %s · TLS %s · its proxy networks %s" % (clean(x.get("name"), 30), clean(x.get("bind"), 60),
              clean(x.get("protocol"), 20), clean(x.get("useTls", x.get("tlsImplicit")), 10), clean(x.get("overrideProxyTrustedNetworks")) or "none"))
a = got("a")
if a is not None:
    print("  AllowedIp: %d records; private ones: %s" % (len(a), ", ".join(clean(r.get("address"), 40) for r in a if local(r.get("address"))) or "none"))
b = got("b")
if b is not None:
    by = {}
    for r in b:
        k = clean(r.get("reason"), 30); by[k] = by.get(k, 0) + 1
    print("  BlockedIp (R8): %d records (by reason: %s); public ones counted, not named: %d"
          % (len(b), ", ".join("%s %d" % kv for kv in sorted(by.items())), sum(1 for r in b if not local(r.get("address")))))
    g = [r for r in b if str(r.get("address")).split("/")[0] == gw]
    for r in g:
        print("  the gateway's record IN FULL: id %s · address %s · reason %s · createdAt %s · expiresAt %s"
              % (clean(r.get("id"), 20), clean(r.get("address")), clean(r.get("reason")), clean(r.get("createdAt")), clean(r.get("expiresAt")) or "never"))
    print("GWBLOCK=%s" % ("yes" if g else "no"))
    others = [r for r in b if local(r.get("address")) and str(r.get("address")).split("/")[0] != gw]
    print("  other private addresses blocked: %s" % (", ".join(clean(r.get("address"), 40) for r in others) or "none"))
    if g:
        since = str(g[0].get("createdAt", ""))
        print("  records created after the gateway's (%s): %d" % (since[:19], sum(1 for r in b if str(r.get("createdAt", "")) > since)))
    print("  the address you are connected from (SSH) is blocked: %s" % ("not known" if not sship else ("YES" if any(str(r.get("address")).split("/")[0] == sship for r in b) else "no")))
PY
    grep -v -E '^(FLAG|GWBLOCK)=' "$TMPD/s.out"
    FLAG="$(sed -n 's/^FLAG=//p' "$TMPD/s.out")"; FLAG="${FLAG:-unread}"
    GWBLOCK="$(sed -n 's/^GWBLOCK=//p' "$TMPD/s.out")"; GWBLOCK="${GWBLOCK:-unread}"
  fi

  # ── R9 ──────────────────────────────────────────────────────────────────────────────────────────────────────────
  sec "R9 — Stalwart's own log, last 7 days (counts)"
  docker logs --since 168h "$CONTAINER" 2>&1 </dev/null > "$TMPD/slog" || true
  printf '  lines: %s\n' "$(grep -c . "$TMPD/slog")"
  printf '  refused connections from %s by local port: %s\n' "${CGW:-?}" \
    "$(grep -E 'ip-blocked|IpBlocked' "$TMPD/slog" | grep -F "${CGW:-172.20.0.1}" | grep -oE 'localPort = [0-9]+|local_port[ =:]+[0-9]+' | grep -oE '[0-9]+$' | sort | uniq -c | awk '{printf "%s(%s) ", $2, $1}')"
  for ev in 'ip-blocked' 'scan-ban' 'authentication-ban' 'x-forwarded-missing'; do
    printf '  %-20s %s\n' "$ev" "$(grep -c -- "$ev" "$TMPD/slog")"
    grep -m1 -- "$ev" "$TMPD/slog" | mask | cut -c1-220 | sed 's/^/      sample: /'
  done

  # ── R10 ─────────────────────────────────────────────────────────────────────────────────────────────────────────
  sec "R10 — baseline probes on /healthz/live (harmless: only in-memory rate counters)"
  n=0; : > "$TMPD/pw"
  while [ "$n" -lt "$PROBES" ]; do curl -s -m 10 -o /dev/null -w '%{http_code}\n' "$PUBLIC/healthz/live" >> "$TMPD/pw" 2>/dev/null; n=$((n + 1)); done
  printf '  P-web, %s requests through %s: %s\n' "$PROBES" "$PUBLIC" "$(sort "$TMPD/pw" | uniq -c | awk '{printf "%s x %s  ", $1, $2}')"
  printf '  P-gw, one request to %s/healthz/live from the host: HTTP %s\n' "$GW_PUBLISH" "$(curl -s -m 8 -o /dev/null -w '%{http_code}' "$GW_PUBLISH/healthz/live" 2>/dev/null; printf ' exit=%s' "$?")"
  pc="$(docker exec "$CONTAINER" sh -c 'i=0; while [ $i -lt "$1" ]; do curl -s -m 5 -o /dev/null -w "%{http_code}\n" -H "X-Forwarded-For: 192.0.2.10" http://127.0.0.1:8080/healthz/live; i=$((i + 1)); done' sh "$PROBES" </dev/null 2>/dev/null | sort | uniq -c | awk '{printf "%s x %s  ", $1, $2}')"
  printf '  P-ctl, %s requests inside the container carrying X-Forwarded-For: 192.0.2.10 (a test address): %s\n' "$PROBES" "${pc:-no answer}"

  sec "summary"
  printf '  R3 TRAEFIK GATE: %s — %s\n' "$R3" "$R3WHY"
  printf '  relays point at the current container: %s\n' "$RELAYS"
  printf '  Stalwart useXForwarded: %s · the gateway (%s) is blocked: %s\n' "$FLAG" "${CGW:-?}" "$GWBLOCK"
  printf '\nexit %s (0 every part read; 3 something could not be read)\n' "$rc"
} 2>&1 | tee -a "$LOG"
printf '\nThe log: %s — send back the LOG FILE (cat it), not the terminal.\n' "$LOG"
exit "$(sed -nE 's/^exit ([0-9]) .*/\1/p' "$LOG" | tail -n1)"
