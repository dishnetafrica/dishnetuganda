# guard.sh — sourced by run.sh FIRST, before it makes anything: this harness runs in a sandbox, never on the DishNet
# server (the pattern of scripts/harness/staff-login/guard.sh). It refuses, exit 2, unless:
#   - SPR_SANDBOX is exactly yes-this-is-not-the-server (the caller says this machine is a sandbox);
#   - neither /opt/dishnet (the server's checkout, a git tree: the deploy writes .deployed-commit under the uCRM data
#     mount, never there) nor /etc/easypanel/traefik/config exists (the server's marks);
#   - no real docker answers here: where a docker binary is found on a PATH without any harness folder, timeout must be
#     there too, `docker info` must FAIL, and fail only because no daemon can be reached (the socket absent, or the
#     connection refused) — a probe that answers, hangs (timeout's 124), cannot run (125-127, 137) or fails for any other
#     reason (a permission refused, say) is refused — and `docker ps -a` must list no container named ucrm.
# spr_fake_is_ours PORT PID NONCE — after the fake uCRM starts: true only if PID is alive and the server on PORT answers
# /__spr_nonce with NONCE, which only this run's fake-ucrm.php knows. Anything else answering there is not the fake.
spr_guard_fail() { echo "guard: REFUSED — $* — this harness runs only in a sandbox"; exit 2; }
[ "${SPR_SANDBOX:-}" = yes-this-is-not-the-server ] \
  || spr_guard_fail "set SPR_SANDBOX=yes-this-is-not-the-server to say this machine is a sandbox, not the DishNet server"
for spr_mark in /opt/dishnet /etc/easypanel/traefik/config; do
  [ -e "$spr_mark" ] && spr_guard_fail "$spr_mark exists: this looks like the DishNet server"
done
# the harness's fake docker never counts; built with the shell's own words, so that a PATH without tr, grep or paste
# cannot leave it empty (an empty one would find no docker, and pass)
spr_path=""; IFS=: read -r -a spr_dirs <<< "$PATH"
for spr_d in "${spr_dirs[@]}"; do [[ "$spr_d" =~ ^/tmp/sprd-[^/]+/bin/?$ ]] || spr_path="${spr_path:+$spr_path:}$spr_d"; done
spr_real_docker="$(PATH="$spr_path" command -v docker 2>/dev/null || true)"
if [ -n "$spr_real_docker" ]; then
  command -v timeout >/dev/null 2>&1 || spr_guard_fail "a docker binary is here ($spr_real_docker) and timeout is not: it cannot be probed safely"
  spr_err="$(timeout -k 5 20 "$spr_real_docker" info 2>&1 >/dev/null)"; spr_rc=$?
  [ "$spr_rc" = 0 ] && spr_guard_fail "a real docker answers here ($spr_real_docker info)"
  case "$spr_rc" in 124|125|126|127|137) spr_guard_fail "a docker here did not answer in time or could not run ($spr_real_docker info: exit $spr_rc)" ;; esac
  case "$spr_err" in
    *"Cannot connect to the Docker daemon"*|*"failed to connect to the docker API"*"connect: no such file or directory"*|*"failed to connect to the docker API"*"connect: connection refused"*) ;;
    *) spr_guard_fail "a docker here failed for a reason other than no daemon to reach ($spr_real_docker info: exit $spr_rc)" ;;
  esac
  timeout -k 5 20 "$spr_real_docker" ps -a --format '{{.Names}}' 2>/dev/null | grep -qx ucrm && spr_guard_fail "a container named ucrm is listed here"
fi
unset spr_mark spr_path spr_dirs spr_d spr_real_docker spr_err spr_rc
spr_fake_is_ours() {
  kill -0 "$2" 2>/dev/null || return 1
  [ "$(curl -s --max-time 5 "http://127.0.0.1:$1/__spr_nonce" 2>/dev/null)" = "$3" ]
}
