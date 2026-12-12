#!/bin/bash
# stalwart-relay-watch — keeps the mail website's two relays pointed at the running `stalwart` container.
#
# Installed as /usr/local/sbin/stalwart-relay-watch and run by stalwart-relay-watch.service, by
# scripts/mail-relay-watch-install.sh (root docs/mail-website-path-design-2026-12-12.md, "edge protection").
#
# Why: the website reaches Stalwart through stalwart-relay-b (172.17.0.1:8092 → the container's address, port 8095) and
# stalwart-relay-a (8095 inside the container's network → Stalwart's loopback 8080). Both read the container's PID and
# address only when they start, so after any restart or recreate of the container they point at a network that is gone
# and the website stops answering. This loop looks every INTERVAL seconds and, when the container is running but
# relay-a has no listener on 8095 inside the container's CURRENT network, or relay-b's socat targets another address,
# restarts both relays — at most once every MIN_GAP seconds. While the container is not running it does nothing.
#
# It changes nothing else: no container, no Stalwart setting, no Traefik file. One line per decision goes to the journal
# (journalctl -u stalwart-relay-watch); no address but the container's private one is printed.
set -u
CONTAINER="${STALWART_CONTAINER:-stalwart}"
INTERVAL="${INTERVAL:-10}"
MIN_GAP="${MIN_GAP:-30}"
MAX_LOOPS="${MAX_LOOPS:-0}"        # 0 = for ever (a test sets a number)
last=0; n=0; said=""

state() {
  docker inspect -f '{{.State.Running}} {{.State.Pid}} {{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}' "$CONTAINER" 2>/dev/null
}
check() { # → "a=yes|no b=yes|no pid ip" or "down"
  local s running pid ip a b
  s="$(state)" || { echo down; return; }
  read -r running pid ip <<<"$s"
  case "$running:$pid:$ip" in true:[1-9]*:[0-9]*) ;; *) echo down; return ;; esac
  a=no; nsenter -t "$pid" -n ss -ltnH 'sport = :8095' 2>/dev/null | grep -q . && a=yes
  b=no; pgrep -a -f '^socat TCP-LISTEN:8092' 2>/dev/null | grep -qF "TCP:$ip:8095" && b=yes
  echo "a=$a b=$b $pid $ip"
}

echo "stalwart-relay-watch: watching container $CONTAINER every ${INTERVAL}s (restarts at most every ${MIN_GAP}s); now: $(check)"
while :; do
  n=$((n + 1)); [ "$MAX_LOOPS" -gt 0 ] && [ "$n" -gt "$MAX_LOOPS" ] && break
  sleep "$INTERVAL"
  c="$(check)"
  case "$c" in
    down) [ "$said" = down ] || echo "stalwart-relay-watch: the container is not running; waiting"; said=down; continue ;;
    "a=yes b=yes "*) [ "$said" = ok ] || echo "stalwart-relay-watch: relays current ($c)"; said=ok; continue ;;
  esac
  now="$(date +%s)"
  if [ $((now - last)) -lt "$MIN_GAP" ]; then said=waiting; continue; fi
  echo "stalwart-relay-watch: relays stale ($c): restarting stalwart-relay-a and stalwart-relay-b"
  systemctl restart stalwart-relay-a stalwart-relay-b && echo "stalwart-relay-watch: restarted" || echo "stalwart-relay-watch: restart FAILED (exit $?)"
  last="$now"; said=restarted
done
