# guard.sh — sourced by run.sh FIRST, before it makes anything: this harness runs in a sandbox, never on the DishNet
# server (the pattern of scripts/harness/staff-login/guard.sh). It refuses, exit 2, unless:
#   - SPR_SANDBOX is exactly yes-this-is-not-the-server (the caller says this machine is a sandbox);
#   - neither /opt/dishnet/.deployed-commit nor /etc/easypanel/traefik/config exists (the server's marks);
#   - no real docker answers here: `docker info` from a PATH without any harness folder fails, and `docker ps -a`
#     lists no container named ucrm.
# spr_fake_is_ours PORT PID NONCE — after the fake uCRM starts: true only if PID is alive and the server on PORT answers
# /__spr_nonce with NONCE, which only this run's fake-ucrm.php knows. Anything else answering there is not the fake.
spr_guard_fail() { echo "guard: REFUSED — $* — this harness runs only in a sandbox"; exit 2; }
[ "${SPR_SANDBOX:-}" = yes-this-is-not-the-server ] \
  || spr_guard_fail "set SPR_SANDBOX=yes-this-is-not-the-server to say this machine is a sandbox, not the DishNet server"
for spr_mark in /opt/dishnet/.deployed-commit /etc/easypanel/traefik/config; do
  [ -e "$spr_mark" ] && spr_guard_fail "$spr_mark exists: this looks like the DishNet server"
done
spr_path="$(printf '%s' "$PATH" | tr ':' '\n' | grep -vE '^/tmp/sprd-[^/]+/bin/?$' | paste -sd: -)"   # the harness's fake docker never counts
spr_real_docker="$(PATH="$spr_path" command -v docker 2>/dev/null || true)"
if [ -n "$spr_real_docker" ]; then
  timeout 20 "$spr_real_docker" info >/dev/null 2>&1 && spr_guard_fail "a real docker answers here ($spr_real_docker info)"
  timeout 20 "$spr_real_docker" ps -a --format '{{.Names}}' 2>/dev/null | grep -qx ucrm && spr_guard_fail "a container named ucrm is listed here"
fi
unset spr_mark spr_path spr_real_docker
spr_fake_is_ours() {
  kill -0 "$2" 2>/dev/null || return 1
  [ "$(curl -s --max-time 5 "http://127.0.0.1:$1/__spr_nonce" 2>/dev/null)" = "$3" ]
}
