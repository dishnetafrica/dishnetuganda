#!/usr/bin/env bash
# The rehearsal of the relay watcher (dishnet-mail/stalwart-relay-watch.sh), its installer and its removal, on fakes:
# docker, nsenter, ss, pgrep, systemctl and journalctl answer from a state file; the installer writes into temporary
# folders. Nothing of a server is touched.
#   bash scripts/harness/mail-relay-watch/run.sh [REPO_DIR]
# Prints one line per assertion and "N passed, M failed"; exit 0 only when none failed.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
R="${1:-$HERE/../../..}"; R="$(cd "$R" && pwd)"
W="$(mktemp -d)" || exit 2; [ -d "${W:?}" ] || exit 2
trap 'rm -rf "${W:?}"' EXIT
PASS=0; FAIL=0
ok() { if [ "$1" = "1" ]; then PASS=$((PASS + 1)); echo "  ok   $2"; else FAIL=$((FAIL + 1)); echo "  FAIL $2"; fi; }
mkdir -p "$W/bin" "$W/sbin" "$W/unit" "$W/logs"
# state: running pid ip relayA_netns_pid relayB_target_ip restart_fails
S="$W/state"
st() { printf '%s %s %s %s %s %s\n' "$1" "$2" "$3" "$4" "$5" "${6:-0}" > "$S"; }
cat > "$W/bin/docker" <<'X'
#!/usr/bin/env bash
read -r run pid ip a b f < "$FAKE_DIR/state"
[ "$1" = inspect ] || exit 1
[ "${@: -1}" = stalwart ] || exit 1
case "$*" in *State.Running*) [ "$run" = gone ] && exit 1; echo "$run $pid $ip" ;; *) [ "$run" = gone ] && exit 1; echo ok ;; esac
X
cat > "$W/bin/nsenter" <<'X'
#!/usr/bin/env bash
[ "$1" = -t ] && [ "$3" = -n ] || exit 1
FAKE_NS="$2" exec "${@:4}"
X
cat > "$W/bin/ss" <<'X'
#!/usr/bin/env bash
read -r run pid ip a b f < "$FAKE_DIR/state"
[ -n "${FAKE_NS:-}" ] && [ "$FAKE_NS" = "$a" ] && echo "LISTEN 0 5 0.0.0.0:8095 0.0.0.0:*"
exit 0
X
cat > "$W/bin/pgrep" <<'X'
#!/usr/bin/env bash
read -r run pid ip a b f < "$FAKE_DIR/state"
echo "4238 socat TCP-LISTEN:8092,bind=172.17.0.1,fork,reuseaddr TCP:$b:8095"
X
cat > "$W/bin/systemctl" <<'X'
#!/usr/bin/env bash
echo "systemctl $*" >> "$FAKE_DIR/calls"
read -r run pid ip a b f < "$FAKE_DIR/state"
case "$1" in
  restart) [ "$f" = 1 ] && exit 1; printf '%s %s %s %s %s %s\n' "$run" "$pid" "$ip" "$pid" "$ip" "$f" > "$FAKE_DIR/state" ;;
  is-enabled) case "$2" in stalwart-relay-a|stalwart-relay-b) cat "$FAKE_DIR/relays.enabled" 2>/dev/null || echo enabled ;;
                stalwart-relay-watch) [ -f "$FAKE_DIR/watch.enabled" ] && echo enabled || echo disabled ;; esac ;;
  is-active) case "$2" in stalwart-relay-watch) [ -f "$FAKE_DIR/watch.active" ] && echo active || echo inactive ;; *) echo active ;; esac ;;
  enable) [ -f "$FAKE_DIR/enable.fails" ] && exit 1; touch "$FAKE_DIR/watch.enabled" "$FAKE_DIR/watch.active" ;;
  disable) rm -f "$FAKE_DIR/watch.enabled" "$FAKE_DIR/watch.active" ;;
  daemon-reload) : ;;
  *) exit 1 ;;
esac
X
printf '#!/usr/bin/env bash\necho "stalwart-relay-watch: watching container stalwart every 10s (restarts at most every 30s); now: a=yes b=yes 2659 172.20.0.2"\n' > "$W/bin/journalctl"
chmod +x "$W/bin/"*
export PATH="$W/bin:$PATH" FAKE_DIR="$W"
WATCH="$R/dishnet-mail/stalwart-relay-watch.sh"
watch() { : > "$W/calls"; env INTERVAL=0 MIN_GAP="${2:-0}" MAX_LOOPS="$1" bash "$WATCH" > "$W/wout" 2>&1; }
restarts() { grep -c '^systemctl restart stalwart-relay-a stalwart-relay-b$' "$W/calls"; }
wh() { grep -qF -- "$1" "$W/wout" && echo 1 || echo 0; }

echo "W1 — relays current: nothing restarted"
st true 2659 172.20.0.2 2659 172.20.0.2; watch 3
ok "$([ "$(restarts)" = 0 ] && echo 1 || echo 0)" "W1 no restart"
ok "$(wh 'relays current (a=yes b=yes 2659 172.20.0.2)')" "W1 said current"

echo "W2 — the container restarted (new PID, same address): one restart, then current"
st true 3001 172.20.0.2 2659 172.20.0.2; watch 4
ok "$([ "$(restarts)" = 1 ] && echo 1 || echo 0)" "W2 exactly one restart"
ok "$(wh 'relays stale (a=no b=yes 3001 172.20.0.2)')" "W2 relay-a seen stale"
ok "$(wh 'relays current (a=yes b=yes 3001 172.20.0.2)')" "W2 current afterwards"

echo "W3 — recreated (new PID and address): one restart"
st true 3002 172.20.0.5 2659 172.20.0.2; watch 4
ok "$([ "$(restarts)" = 1 ] && echo 1 || echo 0)" "W3 exactly one restart"
ok "$(wh 'relays stale (a=no b=no 3002 172.20.0.5)')" "W3 both seen stale"

echo "W4 — the container is down or gone: nothing restarted"
st false 0 '' 2659 172.20.0.2; watch 3
ok "$([ "$(restarts)" = 0 ] && echo 1 || echo 0)" "W4 no restart while it is stopped"
ok "$(wh 'the container is not running; waiting')" "W4 said waiting"
st gone 0 '' 2659 172.20.0.2; watch 3
ok "$([ "$(restarts)" = 0 ] && echo 1 || echo 0)" "W4 no restart while it does not exist"

echo "W5 — a restart that does not help is not repeated before MIN_GAP"
st true 3003 172.20.0.2 2659 172.20.0.2 1; watch 6 3600
ok "$([ "$(restarts)" = 1 ] && echo 1 || echo 0)" "W5 one restart in the gap, not six"
ok "$(wh 'restart FAILED')" "W5 the failure is said"

echo "I1 — install, YES typed"
st true 2659 172.20.0.2 2659 172.20.0.2; rm -f "$W"/watch.* "$W"/enable.fails; : > "$W/calls"
inst() { printf '%s\n' "$1" | env SBIN_DIR="$W/sbin" SYSTEMD_DIR="$W/unit" DNB_MAIL_LOG_DIR="$W/logs" SETTLE_SECONDS=0 bash "$R/scripts/mail-relay-watch-install.sh" > "$W/out" 2>&1; echo $? > "$W/rc"; }
has() { grep -qF -- "$1" "$W/out" && echo 1 || echo 0; }
rcis() { [ "$(cat "$W/rc")" = "$1" ] && echo 1 || echo 0; }
inst YES
ok "$(rcis 0)" "I1 exit 0"
ok "$(has 'RESULT: INSTALLED')" "I1 INSTALLED"
ok "$(cmp -s "$WATCH" "$W/sbin/stalwart-relay-watch" && [ -x "$W/sbin/stalwart-relay-watch" ] && echo 1 || echo 0)" "I1 the script installed, identical and executable"
ok "$(cmp -s "$R/dishnet-mail/stalwart-relay-watch.service" "$W/unit/stalwart-relay-watch.service" && echo 1 || echo 0)" "I1 the unit installed, identical"
ok "$(grep -q '^systemctl enable --now stalwart-relay-watch$' "$W/calls" && echo 1 || echo 0)" "I1 enabled and started"
ok "$(grep -qE 'systemctl (restart|stop|disable) stalwart-relay-[ab]' "$W/calls" && echo 0 || echo 1)" "I1 the relays are not touched"

echo "I2 — run again: nothing changed"
inst YES
ok "$(rcis 0)" "I2 exit 0"; ok "$(has 'already installed')" "I2 already installed"

echo "I3 — a different watcher already there: refused"
echo "# changed" >> "$W/sbin/stalwart-relay-watch"; inst YES
ok "$(rcis 1)" "I3 exit 1"; ok "$(has 'a different stalwart-relay-watch is already installed')" "I3 refused"
rm -f "$W/sbin/stalwart-relay-watch" "$W/unit/stalwart-relay-watch.service" "$W"/watch.*

echo "I4 — anything but YES changes nothing"
inst yes
ok "$(rcis 2)" "I4 exit 2"; ok "$([ -e "$W/sbin/stalwart-relay-watch" ] && echo 0 || echo 1)" "I4 nothing installed"

echo "I5 — the relays are not enabled services: refused"
echo disabled > "$W/relays.enabled"; inst YES; rm -f "$W/relays.enabled"
ok "$(rcis 1)" "I5 exit 1"; ok "$(has 'is not an enabled service here')" "I5 refused"

echo "I6 — the service cannot be started: undone, files removed"
touch "$W/enable.fails"; inst YES; rm -f "$W/enable.fails"
ok "$(rcis 1)" "I6 exit 1"; ok "$(has 'RESULT: UNDONE')" "I6 UNDONE"
ok "$([ -e "$W/sbin/stalwart-relay-watch" ] || [ -e "$W/unit/stalwart-relay-watch.service" ] && echo 0 || echo 1)" "I6 no file left behind"

echo "R1 — removal, ROLLBACK typed"
inst YES
rem() { printf '%s\n' "$1" | env SBIN_DIR="$W/sbin" SYSTEMD_DIR="$W/unit" DNB_MAIL_LOG_DIR="$W/logs" bash "$R/scripts/mail-relay-watch-remove.sh" > "$W/out" 2>&1; echo $? > "$W/rc"; }
rem no
ok "$(rcis 2)" "R1 anything but ROLLBACK: exit 2"; ok "$([ -e "$W/sbin/stalwart-relay-watch" ] && echo 1 || echo 0)" "R1 nothing removed then"
: > "$W/calls"; rem ROLLBACK
ok "$(rcis 0)" "R1 exit 0"; ok "$(has 'RESULT: REMOVED')" "R1 REMOVED"
ok "$([ -e "$W/sbin/stalwart-relay-watch" ] || [ -e "$W/unit/stalwart-relay-watch.service" ] && echo 0 || echo 1)" "R1 both files gone"
ok "$(cmp -s "$WATCH" "$(ls "$W/logs/kept"/stalwart-relay-watch.2* 2>/dev/null | head -n1)" && echo 1 || echo 0)" "R1 a copy of the script kept, identical"
ok "$(cmp -s "$R/dishnet-mail/stalwart-relay-watch.service" "$(ls "$W/logs/kept"/stalwart-relay-watch.service.* 2>/dev/null | head -n1)" && echo 1 || echo 0)" "R1 a copy of the unit kept, identical"
ok "$(grep -qE 'systemctl (restart|stop|disable) stalwart-relay-[ab]' "$W/calls" && echo 0 || echo 1)" "R1 the relays are not touched"

echo
echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
