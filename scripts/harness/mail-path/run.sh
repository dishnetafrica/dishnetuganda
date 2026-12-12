#!/usr/bin/env bash
# The rehearsal of scripts/mail-path-readings.sh on a fake root: fake docker (container, network, service, logs, exec),
# ss, nsenter, systemctl, ps, iptables, ip, hostname and getent, a fake Traefik folder and static file, and the fake
# Stalwart listener of the mail-webui rehearsal. Fictitious data only; nothing of a server is touched.
#   bash scripts/harness/mail-path/run.sh [SCRIPTS_DIR]
# Prints one line per assertion and "N passed, M failed"; exit 0 only when none failed.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SD="${1:-$HERE/../..}"; SD="$(cd "$SD" && pwd)"
W="$(mktemp -d)" || exit 2; [ -d "${W:?}" ] || exit 2
SRV=""
cleanup() { [ -n "$SRV" ] && kill "$SRV" 2>/dev/null; rm -rf "${W:?}"; }
trap cleanup EXIT
PASS=0; FAIL=0
ok() { if [ "$1" = "1" ]; then PASS=$((PASS + 1)); echo "  ok   $2"; else FAIL=$((FAIL + 1)); echo "  FAIL $2"; fi; }
ADMINPW="FICTITIOUS-adminpw-9Qw"; SECRETENV="FICTITIOUS-envsecret-77"; EMAIL="owner@example.com"; HASH='$apr1$FICTIT$IOUSHASHVALUE'
PUB1="203.0.113.77"; PUB2="198.51.100.23"

mkdir -p "$W/bin" "$W/ctbin" "$W/logs" "$W/traefik" "$W/tstatic"
REALCURL="$(command -v curl)"
printf '#!/usr/bin/env bash\nprintf "%%s%%s\\n" "${FAKE_IN_CT:+[ct] }" "$*" >> "$FAKE_DIR/curl.calls"\nexec %q "$@"\n' "$REALCURL" > "$W/bin/curl"
chmod +x "$W/bin/curl"
for t in sed tr cat head tail bash sort uniq; do ln -s "$(command -v "$t")" "$W/ctbin/$t"; done
ln -s "$W/bin/curl" "$W/ctbin/curl"

cat > "$W/bin/docker" <<'X'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_DIR/docker.calls"
last="${@: -1}"
case "$1" in
  inspect)
    case "$*" in
      *State.Pid*Image*|*"image {{.Image}}"*) echo "  image sha256:0123 · PID 5150 · started 2026-12-09T06:40:26Z · restarts 0" ;;
      *State.Pid*) echo 5150 ;;
      *"Gateway"*) echo "dishnet-mail_default=172.20.0.2 gw=172.20.0.1 " ;;
      *"{{.Name}}"*) printf '/stalwart 172.20.0.2\n/easypanel-traefik.1.abc 10.0.1.5 172.18.0.3\n/roundcube 172.20.0.3\n' ;;
      *"Networks"*) echo "ingress=10.0.0.9 docker_gwbridge=172.18.0.3 " ;;
      *Config.Env*) if [ "$last" = roundcube ]; then printf 'MAIL_URL=https://mail.dishnetuganda.com\nOTHER=1\n'; else echo "PATH=/usr/bin"; fi ;;
      *) [ "$last" = stalwart ] || [ "$last" = abc123 ] || exit 1 ;;
    esac ;;
  network) echo '[{"Subnet":"172.20.0.0/16","Gateway":"172.20.0.1"}]' ;;
  service)
    case "$2" in
      ls) [ -f "$FAKE_DIR/no-traefik" ] || echo "easypanel-traefik traefik:3.6.7" ;;
      inspect) case "$*" in
                 *ContainerSpec.Image*) echo "traefik:3.6.7@sha256:abc" ;;
                 *ContainerSpec.Args*) cat "$FAKE_DIR/targs" 2>/dev/null ;;
                 *ContainerSpec.Env*) printf 'TRAEFIK_PILOT_TOKEN=%s\nTZ=UTC\n' "$FAKE_SECRETENV" ;;
                 *Mounts*) printf '%s -> /etc/traefik\n/etc/easypanel/traefik/config -> /data/config\n' "$FAKE_DIR/tstatic" ;;
               esac ;;
      logs) printf 'time="x" level=info msg="Configuration loaded"\n' ;;
    esac ;;
  ps) case "$*" in *"-q -f"*) echo abc123 ;; *"-q"*) printf 'c1\nc2\nc3\n' ;; *Names*) printf 'stalwart\nroundcube\neasypanel-traefik.1.abc\n' ;; esac ;;
  version) echo "27.5.1" ;;
  logs) printf '2026-12-10T01:00:00Z INFO IP address blocked (security.ip-blocked) remoteIp = 172.20.0.1, localPort = 465\n2026-12-10T01:00:01Z INFO IP address blocked (security.ip-blocked) remoteIp = 172.20.0.1, localPort = 8080\n2026-12-10T01:00:02Z INFO IP address blocked (security.ip-blocked) remoteIp = 172.20.0.1, localPort = 465\n2026-12-11T02:00:00Z INFO Scan ban (security.scan-ban) remoteIp = %s, path = /wp-login.php\n' "$FAKE_PUB2" ;;
  exec) shift; [ "$1" = stalwart ] || exit 1; shift
        [ "$1" = sh ] && [ "$2" = -c ] || exit 1
        script="${3//127.0.0.1:8080/127.0.0.1:$FAKE_PORT}"; shift 3
        adm="$(cat "$FAKE_DIR/ct.admin" 2>/dev/null)"
        if [ -n "$adm" ]; then exec env -i PATH="$FAKE_DIR/ctbin" FAKE_DIR="$FAKE_DIR" FAKE_IN_CT=1 STALWART_RECOVERY_ADMIN="$adm" /bin/sh -c "$script" "$@"
        else exec env -i PATH="$FAKE_DIR/ctbin" FAKE_DIR="$FAKE_DIR" FAKE_IN_CT=1 /bin/sh -c "$script" "$@"; fi ;;
  *) exit 1 ;;
esac
X
cat > "$W/bin/ss" <<'X'
#!/usr/bin/env bash
# as real ss: with a state filter, the State column is left out (the peer is the 4th field)
echo "ss $* ns=${FAKE_NS:-host}" >> "$FAKE_DIR/docker.calls"
if [ -n "${FAKE_NS:-}" ]; then
  case "$*" in *-ltnpH*) echo 'LISTEN 0 5 0.0.0.0:8095 0.0.0.0:* users:(("socat",pid=4237,fd=5))' ;;
               *established*) printf '0 0 127.0.0.1:8080 127.0.0.1:40001\n0 0 127.0.0.1:8080 127.0.0.1:40002\n' ;; esac
  exit 0
fi
case "$*" in
  *-ltnpH*) printf 'LISTEN 0 5 172.17.0.1:8092 0.0.0.0:* users:(("socat",pid=4238,fd=5))\nLISTEN 0 5 172.17.0.1:8090 0.0.0.0:* users:(("docker-proxy",pid=999,fd=4))\n' ;;
  *":8092"*) printf '0 0 172.17.0.1:8092 172.18.0.3:51000\n0 0 172.17.0.1:8092 172.18.0.3:51002\n' ;;
  *":8090"*) printf '0 0 172.17.0.1:8090 %s:41000\n' "$FAKE_PUB1" ;;
esac
X
cat > "$W/bin/nsenter" <<'X'
#!/usr/bin/env bash
echo "nsenter $*" >> "$FAKE_DIR/docker.calls"
[ "$1" = -t ] && [ "$3" = -n ] || exit 1
shift 3; FAKE_NS=1 exec "$@"
X
cat > "$W/bin/systemctl" <<'X'
#!/usr/bin/env bash
echo "systemctl $*" >> "$FAKE_DIR/docker.calls"
case "$1" in
  cat) printf '# /etc/systemd/system/stalwart-relay-a.service\n[Service]\nExecStart=/bin/sh -c '"'"'exec nsenter -t $(docker inspect -f "{{.State.Pid}}" stalwart) -n socat TCP-LISTEN:8095,fork,reuseaddr TCP:127.0.0.1:8080'"'"'\nRestart=always\n# /etc/systemd/system/stalwart-relay-b.service\n[Service]\nExecStart=/bin/sh -c '"'"'exec socat TCP-LISTEN:8092,bind=172.17.0.1,fork,reuseaddr TCP:$(docker inspect -f "{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}" stalwart):8095'"'"'\n' ;;
  show) printf 'Id=stalwart-relay-a.service\nUnitFileState=enabled\nRestart=always\n\nId=stalwart-relay-b.service\nUnitFileState=enabled\nRestart=always\n' ;;
  *) exit 1 ;;
esac
X
cat > "$W/bin/ps" <<'X'
#!/usr/bin/env bash
case "$*" in
  *pid=,args=*) printf ' 4237 socat TCP-LISTEN:8095,fork,reuseaddr TCP:127.0.0.1:8080\n 4238 socat TCP-LISTEN:8092,bind=172.17.0.1,fork,reuseaddr TCP:%s:8095\n' "${FAKE_RELAY_IP:-172.20.0.2}" ;;
  *args=*) printf 'socat TCP-LISTEN:8095,fork,reuseaddr TCP:127.0.0.1:8080\nsocat TCP-LISTEN:8092,bind=172.17.0.1,fork,reuseaddr TCP:%s:8095\n' "${FAKE_RELAY_IP:-172.20.0.2}" ;;
esac
X
cat > "$W/bin/iptables" <<'X'
#!/usr/bin/env bash
echo "iptables $*" >> "$FAKE_DIR/docker.calls"
case "$*" in -V) echo "iptables v1.8.10 (nf_tables)" ;; *DOCKER*) printf -- '-A DOCKER -i docker0 -j RETURN\n-A DOCKER -i br-mail -j RETURN\n' ;; esac
X
printf '#!/usr/bin/env bash\necho "172.20.0.2 dev br-mail src 172.20.0.1 uid 0"\n' > "$W/bin/ip"
printf '#!/usr/bin/env bash\necho "%s 10.16.0.9 172.17.0.1"\n' "$PUB2" > "$W/bin/hostname"
printf '#!/usr/bin/env bash\necho "%s STREAM mail.dishnetuganda.com"\n' "$PUB2" > "$W/bin/getent"
chmod +x "$W/bin/"*
export PATH="$W/bin:$PATH" FAKE_DIR="$W" FAKE_SECRETENV="$SECRETENV" FAKE_PUB1="$PUB1" FAKE_PUB2="$PUB2"

# Traefik's folder: the mail route (with a basic-auth hash and a public address that must not be printed) and another
printf 'http:\n  routers:\n    stalwart-http:\n      rule: "Host(`mail.dishnetuganda.com`)"\n      service: stalwart-http\n  middlewares:\n    auth:\n      basicAuth:\n        users: ["u:%s"]\n  services:\n    stalwart-http:\n      loadBalancer:\n        servers:\n          - url: "http://172.17.0.1:8092"\n# old: %s\n' "$HASH" "$PUB1" > "$W/traefik/traefik-mail.yml"
printf 'http: {}\n' > "$W/traefik/main.yaml"

PORT=$((20000 + RANDOM % 20000)); export FAKE_PORT="$PORT"; ST="$W/state.json"
python3 -I "$HERE/../mail-webui/fake_stalwart.py" "$PORT" "$ST" & SRV=$!
setstate() { printf '%s' "$1" > "$ST"; : > "$ST.requests"; }
BASEST='{"webui":"1","cimd":false,"passwords":{"admin":"'"$ADMINPW"'"},"http":{"useXForwarded":false,"rateLimitAnonymous":{"count":100,"period":"1m"},"allowedEndpoints":"200"},"security":{"authBanRate":{"count":100},"authBanPeriod":null,"scanBanPeriod":null,"scanBanPaths":["*.php*","*/wp-*"]},"system":{"proxyTrustedNetworks":[]},"listeners":[{"name":"http","bind":["[::]:8080"],"protocol":"http","useTls":false}],"allowed":[],"blocked":[{"id":"bgw1","address":"172.20.0.1","reason":"portScanning","createdAt":"2026-09-09T03:48:17Z","expiresAt":null},{"id":"b2","address":"'"$PUB1"'","reason":"portScanning","createdAt":"2026-10-01T00:00:00Z"}]}'
setstate "$BASEST"
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/healthz/live" && break; sleep 0.1; done
printf 'admin:%s' "$ADMINPW" > "$W/ct.admin"

run() {
  : > "$W/curl.calls"; : > "$W/docker.calls"; : > "$ST.requests"
  env STALWART_PUBLIC="http://127.0.0.1:$PORT" STALWART_HTTP="http://127.0.0.1:9" TRAEFIK_DIR="$W/traefik" DOCKER_DAEMON_JSON="$W/daemon.json" \
    R6_SAMPLES=2 R6_GAP=0 R10_PROBES=5 DNB_MAIL_LOG_DIR="$W/logs" SSH_CLIENT="$PUB1 50000 22" "$@" bash "$SD/mail-path-readings.sh" > "$W/out" 2>&1
  echo $? > "$W/rc"; LOGF="$(ls -t "$W/logs"/mail-path-readings-*.log 2>/dev/null | head -n1)"
}
has() { grep -qF -- "$1" "$W/out" && echo 1 || echo 0; }
hasnt() { grep -qF -- "$1" "$W/out" && echo 0 || echo 1; }
rcis() { [ "$(cat "$W/rc")" = "$1" ] && echo 1 || echo 0; }
clean() { grep -rqF -e "$ADMINPW" -e "$SECRETENV" -e "$EMAIL" -e 'IOUSHASHVALUE' -e "$PUB1" -e "$PUB2" "$W/out" "$W/logs" "$W/docker.calls" "$W/curl.calls" && echo 0 || echo 1; }

echo "P1 — the expected server: Traefik on defaults (PASS), relays current, gateway blocked, the option off"
printf -- '--configFile=/etc/traefik/traefik.yml\n--certificatesresolvers.letsencrypt.acme.email=%s\n' "$EMAIL" > "$W/targs"
printf 'entryPoints:\n  http:\n    address: ":80"\n  https:\n    address: ":443"\nproviders:\n  file:\n    directory: /data/config\n    watch: true\ncertificatesResolvers:\n  letsencrypt:\n    acme:\n      email: %s\n' "$EMAIL" > "$W/tstatic/traefik.yml"
run
ok "$(rcis 0)" "P1 exit 0"
ok "$(has 'R3 TRAEFIK GATE: PASS')" "P1 the gate passes on Traefik's defaults"
ok "$(has 'relays point at the current container: current')" "P1 the relays are current"
ok "$(has 'Stalwart useXForwarded: false · the gateway (172.20.0.1) is blocked: yes')" "P1 the option and the gateway's block are summarised"
ok "$(has 'the gateway'"'"'s record IN FULL: id bgw1 · address 172.20.0.1 · reason portScanning · createdAt 2026-09-09T03:48:17Z')" "P1 the gateway's record in full"
ok "$(has 'Http: useXForwarded False · rateLimitAnonymous')" "P1 the HTTP settings are read"
ok "$(has 'allowedEndpoints default')" "P1 allowedEndpoints read as default"
ok "$(has 'SystemSettings.proxyTrustedNetworks: []')" "P1 no proxy-trusted networks"
ok "$(has 'listener http: bind')" "P1 the listeners are read"
ok "$(has 'the address you are connected from (SSH) is blocked: YES')" "P1 the SSH address's block is said as yes/no"
ok "$(has 'refused connections from 172.20.0.1 by local port: 465(2) 8080(1)')" "P1 refused gateway connections grouped by port"
ok "$(has 'P-web, 5 requests through http://127.0.0.1:'"$PORT"': 5 x 200')" "P1 the website probe"
ok "$(has 'P-gw, one request to http://127.0.0.1:9/healthz/live from the host: HTTP 000 exit=7')" "P1 the gateway probe"
ok "$(has 'P-ctl, 5 requests inside the container carrying X-Forwarded-For: 192.0.2.10 (a test address): 5 x 200')" "P1 the in-container probe"
ok "$(has 'sample 1, port 8092:  easypanel-traefik.1.abc(2)')" "P1 the 8092 peers are named by container"
ok "$(has 'listening on 8095 inside it: 0.0.0.0:8095(socat)')" "P1 the 8095 listener inside the container's network"
ok "$(has 'connections to 8080 by peer: 127.0.0.1(2)')" "P1 the in-container peers on 8080"
ok "$(has 'sample 1, port 8090:  <public-ip>(1)')" "P1 a public peer is masked"
ok "$(has 'roundcube: MAIL_URL')" "P1 a container naming the mail host is listed by key name"
ok "$(hasnt 'https://mail.dishnetuganda.com OTHER')" "P1 its value is not printed"
ok "$(has 'TRAEFIK_PILOT_TOKEN TZ')" "P1 Traefik's environment by names only"
ok "$(has 'the mail route file traefik-mail.yml in full (masked):')" "P1 the mail route file is shown"
ok "$(has 'users: <masked>')" "P1 its basic-auth line is masked"
ok "$(clean)" "P1 no password, environment value, e-mail, hash or public address anywhere (terminal, log, docker/curl lines)"
ok "$([ "$(stat -c %a "$LOGF")" = 600 ] && echo 1 || echo 0)" "P1 the log is mode 600"
ok "$(grep -q '/set' "$ST.requests" && echo 0 || echo 1)" "P1 no change is asked of Stalwart (no /set)"
ok "$(grep -qE '^(restart|stop|start|pull|rm|compose|run|create|kill|update|service (update|rm|scale))|systemctl (start|stop|restart|enable|disable|reload|daemon)|iptables .*-[AIDRF] ' "$W/docker.calls" && echo 0 || echo 1)" "P1 nothing started, stopped, changed or added"
ok "$(grep -v '^\[ct\]' "$W/curl.calls" | grep -q jmap && echo 0 || echo 1)" "P1 the signed-in reads run only inside the container"
ok "$(grep -qE ' (-u|--user) ' <(grep '^\[ct\]' "$W/curl.calls") && echo 0 || echo 1)" "P1 no credential on an in-container curl command line"

echo "P2 — Traefik trusts forwarded headers: the gate STOPS and shows why"
printf 'entryPoints:\n  https:\n    address: ":443"\n    forwardedHeaders:\n      insecure: true\n' > "$W/tstatic/traefik.yml"
run
ok "$(has 'R3 TRAEFIK GATE: STOP')" "P2 STOP"
ok "$(has '! ')" "P2 the stopping lines are shown"
ok "$(has 'forwardedheaders')" "P2 the reason names forwardedHeaders"

echo "P3 — trustedIPs on the command line: STOP"
printf -- '--entrypoints.https.address=:443\n--entrypoints.https.forwardedheaders.trustedips=0.0.0.0/0\n' > "$W/targs"; : > "$W/tstatic/traefik.yml"; rm -f "${W:?}/tstatic/traefik.yml"
run
ok "$(has 'R3 TRAEFIK GATE: STOP')" "P3 STOP on trustedIPs in the arguments"

echo "P4 — no static file and no entrypoint arguments: UNKNOWN, never PASS"
: > "$W/targs"; run
ok "$(has 'R3 TRAEFIK GATE: UNKNOWN')" "P4 UNKNOWN"
ok "$(hasnt 'R3 TRAEFIK GATE: PASS')" "P4 not PASS"

echo "P5 — the relays point at an old address: NOT current"
printf -- '--configFile=/etc/traefik/traefik.yml\n' > "$W/targs"; printf 'entryPoints:\n  https:\n    address: ":443"\n' > "$W/tstatic/traefik.yml"
run FAKE_RELAY_IP=172.20.0.9
ok "$(has 'relays point at the current container: NOT current (a=yes b=no)')" "P5 a stale relay target is caught"

echo "P6 — no recovery admin: R7/R8 not read, exit 3"
rm -f "${W:?}/ct.admin"; run
ok "$(rcis 3)" "P6 exit 3"
ok "$(has 'not read: the container has no curl, sed or recovery admin (no-admin)')" "P6 says why"
ok "$(grep -q jmap "$W/curl.calls" && echo 0 || echo 1)" "P6 no sign-in attempted"
printf 'admin:%s' "$ADMINPW" > "$W/ct.admin"

echo "P7 — no Traefik service: R3 not read, exit 3, never PASS"
touch "$W/no-traefik"; run; rm -f "${W:?}/no-traefik"
ok "$(rcis 3)" "P7 exit 3"
ok "$(hasnt 'R3 TRAEFIK GATE: PASS')" "P7 not PASS"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
