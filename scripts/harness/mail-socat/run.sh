#!/usr/bin/env bash
# The rehearsal of scripts/mail-socat-check.sh on a fake root: fake ss, ps, systemctl, crontab and docker, a fake
# /proc and /etc, and the fake Stalwart listener of the mail-webui rehearsal. Fictitious data only.
#   bash scripts/harness/mail-socat/run.sh [SCRIPTS_DIR]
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
ADMINPW="FICTITIOUS-adminpw-5Rt"; PUB1="203.0.113.77"; PUB2="198.51.100.23"

mkdir -p "$W/bin" "$W/ctbin" "$W/logs"
REALCURL="$(command -v curl)"
printf '#!/usr/bin/env bash\nprintf "%%s%%s\\n" "${FAKE_IN_CT:+[ct] }" "$*" >> "$FAKE_DIR/curl.calls"\nexec %q "$@"\n' "$REALCURL" > "$W/bin/curl"
chmod +x "$W/bin/curl"
for t in sed tr cat head tail bash; do ln -s "$(command -v "$t")" "$W/ctbin/$t"; done
ln -s "$W/bin/curl" "$W/ctbin/curl"
cat > "$W/bin/ss" <<'X'
#!/usr/bin/env bash
cat "$FAKE_DIR/ss.out" 2>/dev/null
X
cat > "$W/bin/ps" <<'X'
#!/usr/bin/env bash
# ps -o FIELD= -p PID, from ps.tbl: pid|ppid|user|comm|lstart
f="${2%=}"; pid="$4"
line="$(grep "^$pid|" "$FAKE_DIR/ps.tbl" 2>/dev/null)" || exit 1
IFS='|' read -r p pp u c l <<<"$line"
case "$f" in comm) echo "$c" ;; ppid) echo "$pp" ;; user) echo "$u" ;; lstart) echo "$l" ;; *) exit 1 ;; esac
X
cat > "$W/bin/systemctl" <<'X'
#!/usr/bin/env bash
echo "systemctl $*" >> "$FAKE_DIR/docker.calls"
case "$1" in
  is-enabled) cat "$FAKE_DIR/unit.enabled" 2>/dev/null || echo disabled ;;
  show) printf 'FragmentPath=/etc/systemd/system/%s\nRestart=always\nActiveState=active\n' "${@: -1}" ;;
  *) exit 1 ;;
esac
X
cat > "$W/bin/crontab" <<'X'
#!/usr/bin/env bash
[ -f "$FAKE_DIR/crontab" ] && cat "$FAKE_DIR/crontab" || { echo "no crontab for root" >&2; exit 1; }
X
cat > "$W/bin/docker" <<'X'
#!/usr/bin/env bash
echo "$*" >> "$FAKE_DIR/docker.calls"
case "$1" in
  inspect) case "$3" in *Networks*) echo "dishnet-mail_default=172.20.0.2 " ;; *RestartPolicy*) echo unless-stopped ;; *) exit 1 ;; esac ;;
  port) echo "172.17.0.1:8090" ;;
  ps) echo "deadbeefcafe socat-box" ;;
  exec) shift; [ "$1" = stalwart ] || exit 1; shift
        [ "$1" = sh ] && [ "$2" = -c ] || exit 1
        script="${3//127.0.0.1:8080/127.0.0.1:$FAKE_PORT}"; shift 3
        adm="$(cat "$FAKE_DIR/ct.admin" 2>/dev/null)"
        if [ -n "$adm" ]; then exec env -i PATH="$FAKE_DIR/ctbin" FAKE_DIR="$FAKE_DIR" FAKE_IN_CT=1 STALWART_RECOVERY_ADMIN="$adm" /bin/sh -c "$script" "$@"
        else exec env -i PATH="$FAKE_DIR/ctbin" FAKE_DIR="$FAKE_DIR" FAKE_IN_CT=1 /bin/sh -c "$script" "$@"; fi ;;
  *) exit 1 ;;
esac
X
chmod +x "$W/bin/"*
export PATH="$W/bin:$PATH" FAKE_DIR="$W"
PORT=$((20000 + RANDOM % 20000)); export FAKE_PORT="$PORT"; ST="$W/state.json"
printf '%s' '{"webui":"1","cimd":false,"passwords":{"admin":"'"$ADMINPW"'"},"blocked":[]}' > "$ST"
python3 -I "$HERE/../mail-webui/fake_stalwart.py" "$PORT" "$ST" & SRV=$!
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$PORT/account/" && break; sleep 0.1; done

# world CGROUP CMDLINE: the socat process 4242 (under sshd), its cgroup and command line; a fresh fake /proc and /etc
world() {
  rm -rf "${W:?}/proc" "${W:?}/etc" "${W:?}/lib" "${W:?}/crontab" "${W:?}/unit.enabled"
  mkdir -p "$W/proc/4242" "$W/etc/systemd/system" "$W/lib"
  printf '0::%s\n' "$1" > "$W/proc/4242/cgroup"
  printf '%s' "$2" | tr ' ' '\0' > "$W/proc/4242/cmdline"
  printf 'LISTEN 0 5 127.0.0.1:%s 0.0.0.0:* users:(("socat",pid=4242,fd=5))\n' "$PORT" > "$W/ss.out"
  printf '4242|4100|root|socat|Wed Dec  9 06:41:02 2026\n4100|4000|root|bash|Wed Dec  9 06:40:58 2026\n4000|1|root|sshd|Wed Dec  9 06:40:50 2026\n1|0|root|systemd|Wed Dec  9 06:39:00 2026\n' > "$W/ps.tbl"
  printf 'admin:%s' "$ADMINPW" > "$W/ct.admin"
}
run() {
  : > "$W/curl.calls"; : > "$W/docker.calls"; : > "$ST.requests"
  env SOCAT_ADDR=127.0.0.1 SOCAT_PORT="$PORT" STALWART_HTTP="http://127.0.0.1:9" PROC_ROOT="$W/proc" ETC_ROOT="$W/etc" \
    LIB_SYSTEMD="$W/lib" DNB_MAIL_LOG_DIR="$W/logs" "$@" bash "$SD/mail-socat-check.sh" > "$W/out" 2>&1
  echo $? > "$W/rc"; LOGF="$(ls -t "$W/logs"/mail-socat-check-*.log 2>/dev/null | head -n1)"
}
has() { grep -qF -- "$1" "$W/out" && echo 1 || echo 0; }
hasnt() { grep -qF -- "$1" "$W/out" && echo 0 || echo 1; }
rcis() { [ "$(cat "$W/rc")" = "$1" ] && echo 1 || echo 0; }
clean() { grep -rqF -e "$ADMINPW" -e "$PUB1" -e "$PUB2" "$W/out" "$W/logs" "$W/docker.calls" "$W/curl.calls" && echo 0 || echo 1; }
blocked() { python3 - "$ST" "$1" <<'P'
import json, sys
d = json.load(open(sys.argv[1])); d["blocked"] = json.loads(sys.argv[2]); json.dump(d, open(sys.argv[1], "w"))
P
}
CMD1="socat TCP-LISTEN:8092,bind=172.17.0.1,reuseaddr,fork TCP:172.20.0.2:8080"

echo "S1 — started by hand from an SSH session, pointed at the container's own address; the Docker gateway is blocked"
world /user.slice/user-0.slice/session-31.scope "$CMD1"
blocked '[{"address":"172.20.0.1","reason":"authFailure","createdAt":"2026-12-09T06:30:00Z","expiresAt":null},{"address":"'"$PUB1"'","reason":"authFailure","createdAt":"2026-12-01T00:00:00Z"},{"address":"'"$PUB2"'","reason":"portScanning","createdAt":"2026-12-02T00:00:00Z"}]'
run
ok "$(rcis 0)" "S1 exit 0"
ok "$(has 'process 4242 (socat), user root, started Wed Dec 9 06:41:02 2026')" "S1 the process, its user and start time"
ok "$(has "its command line: $CMD1")" "S1 the command line"
ok "$(has 'started by: ← bash(4100) ← sshd(4000) ← systemd(1)')" "S1 the parent chain"
ok "$(has 'COMES BACK AFTER A REBOOT: NO — it was started by hand from a login session (session-31.scope)')" "S1 reboot verdict: NO"
ok "$(has 'target: TCP:172.20.0.2:8080')" "S1 the target is read"
ok "$(has 'STILL RIGHT AFTER THE MAIL CONTAINER IS RECREATED: AT RISK')" "S1 recreate verdict: AT RISK"
ok "$(has 'blocked addresses: 3 (by reason: authFailure 2, portScanning 1)')" "S1 blocked addresses counted by reason"
ok "$(has 'public addresses among them: 2 (not named)')" "S1 public ones counted"
ok "$(has '172.20.0.1 · authFailure · since 2026-12-09T06:30:00 · expires never  ← a Docker gateway')" "S1 the blocked Docker gateway is named"
ok "$(clean)" "S1 no password and no public address anywhere (terminal, log, docker or curl command lines)"
ok "$([ "$(stat -c %a "$LOGF")" = 600 ] && echo 1 || echo 0)" "S1 the log is mode 600"
ok "$(grep -q 'x:BlockedIp/get' "$ST.requests" && ! grep -q '/set' "$ST.requests" && echo 1 || echo 0)" "S1 one read of the blocked list, no write"
ok "$(grep -v '^\[ct\]' "$W/curl.calls" | grep -q jmap && echo 0 || echo 1)" "S1 the signed-in read runs only inside the container"
ok "$(grep -qE '^(restart|stop|start|pull|rm|compose|run|create|kill|update)|systemctl (start|stop|restart|enable|disable)' "$W/docker.calls" && echo 0 || echo 1)" "S1 nothing started, stopped or changed"
ok "$(has '127.0.0.1:'"$PORT"'/api/discover/admin: HTTP 200')" "S1 the forwarder answers"

echo "S2 — an enabled systemd service pointed at the publish"
world /system.slice/socat-mail.service "socat TCP-LISTEN:8092,bind=172.17.0.1,fork TCP:172.17.0.1:8090"
echo enabled > "$W/unit.enabled"
printf '[Service]\nExecStart=/usr/bin/socat TCP-LISTEN:8092 TCP:172.17.0.1:8090\n' > "$W/etc/systemd/system/socat-mail.service"
blocked '[]'; run
ok "$(has 'COMES BACK AFTER A REBOOT: YES — systemd unit socat-mail.service is enabled')" "S2 reboot verdict: YES"
ok "$(has 'STILL RIGHT AFTER THE MAIL CONTAINER IS RECREATED: YES')" "S2 recreate verdict: YES"
ok "$(has 'no private address is blocked')" "S2 nothing private blocked"
ok "$(has '/etc/systemd/system/socat-mail.service:')" "S2 the unit file is listed"

echo "S3 — nothing listens on the port"
world /user.slice/x "$CMD1"; : > "$W/ss.out"; run
ok "$(has 'NOTHING listens on port')" "S3 said plainly"
ok "$(has 'COMES BACK AFTER A REBOOT: NOT RUNNING')" "S3 verdict NOT RUNNING"

echo "S4 — by hand, but a disabled unit and the crontab name socat; password-like arguments are masked"
world /user.slice/user-0.slice/session-7.scope "socat TCP-LISTEN:8092,fork,password=FICTITIOUS-sockpw OPENSSL:172.20.0.2:8080,key=FICTITIOUS-keyfile"
printf '[Service]\nExecStart=/usr/bin/socat x\n' > "$W/etc/systemd/system/old-socat.service"
printf '@reboot /usr/bin/socat TCP-LISTEN:8092 TCP:%s:8080\n' "$PUB1" > "$W/crontab"
run
ok "$(has 'COMES BACK AFTER A REBOOT: MAYBE')" "S4 verdict MAYBE when a boot-time place names socat"
ok "$(has 'root crontab:')" "S4 the crontab line is listed"
ok "$(grep -qF -e 'FICTITIOUS-sockpw' -e 'FICTITIOUS-keyfile' "$W/out" "$LOGF" && echo 0 || echo 1)" "S4 password-like arguments are masked"
ok "$(has 'password=<masked>')" "S4 the mask is visible"
ok "$(grep -qF "$PUB1" "$W/out" "$LOGF" && echo 0 || echo 1)" "S4 a public address in a crontab line is masked"
ok "$(has 'TCP:<public-ip>:8080')" "S4 the address mask is visible"

echo "S5 — a transient systemd-run unit"
world /system.slice/run-u12.service "$CMD1"; echo transient > "$W/unit.enabled"; run
ok "$(has 'COMES BACK AFTER A REBOOT: NO — systemd unit run-u12.service is transient')" "S5 verdict NO for a transient unit"

echo "S6 — no recovery admin in the container: part 5 not read, exit 3, the rest still answered"
world /user.slice/user-0.slice/session-31.scope "$CMD1"; rm -f "${W:?}/ct.admin"; run
ok "$(rcis 3)" "S6 exit 3"
ok "$(has 'not read: the container has no curl, sed or recovery admin (no-admin)')" "S6 says why"
ok "$(grep -q jmap "$W/curl.calls" && echo 0 || echo 1)" "S6 no sign-in attempted"
ok "$(has 'COMES BACK AFTER A REBOOT: NO')" "S6 the reboot verdict still given"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
