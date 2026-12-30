# devsnap108.sh — DEVELOPMENT ONLY (never the record run). Runs the chain exactly as 5.18.108's rehearsal will — 5.18.107's
# rehearsal cut just before 107-10 (its sweeps), its one folder line re-pointed — then saves the shell and the sandbox in
# $SNAP108 and stops the servers the chain started, so that devres108.sh can restore it for trials of 108's own sections.
# The design is devsnap105/106's (wip/rehearsal-5.18.106/map-mechanics.md §6), re-pointed one release on.
#   SNAP108=<empty dir> bash -c '. devsnap108.sh' <worktree>/scripts/harness/deploy-5.18.107/rehearse.sh
# so $0 is 5.18.107's rehearsal in the trial worktree.
[ -n "${SNAP108:-}" ] && [ -d "$SNAP108" ] && [ -z "$(ls -A "$SNAP108" 2>/dev/null)" ] || { echo "devsnap108: SNAP108 must name an empty folder"; exit 2; }
case "$0" in /*/scripts/harness/deploy-5.18.107/rehearse.sh) ;; *) echo "devsnap108: \$0 must be 5.18.107's rehearsal by its absolute path ($0)"; exit 2 ;; esac
ls -A /tmp | sort > "$SNAP108/tmp.before"
DS108_PRE="$(mktemp)"
python3 -I - "$0" "$DS108_PRE" <<'PY' || { echo "devsnap108: the cut failed"; rm -f "$DS108_PRE"; exit 2; }
import sys
src, dst = sys.argv[1], sys.argv[2]
anchor = 'echo; echo "== 107-10. what the rehearsal left behind, over 104\'s, 105\'s, 106\'s and 107\'s records alike: the sweeps, the fixtures\' leftovers, the chain\'s failure files =="'
lines = open(src, encoding='utf-8').read().split('\n')
at = [i for i, l in enumerate(lines) if l == anchor]
assert len(at) == 1 and at[0] > 1900, at
cut = '\n'.join(lines[:at[0]]) + '\n'
assert cut.count('"107-9zz the exit: ') == 1, 'the last check before the cut is not 107-9zz'
old = 'H107_DIR="$(cd "$(dirname "$0")" && pwd)"\n'
new = 'H107_DIR="$(cd "$(dirname "$0")/../deploy-5.18.107" && pwd)"   # devsnap108: re-pointed, as 5.18.108\'s rehearsal will\n'
assert cut.count(old) == 1 and cut[cut.index(old) + len(old):].startswith('H107_ROOT='), 'the folder line'
out = cut.replace(old, new, 1)
assert out.count(new) == 1 and out.count(old) == 0
open(dst, 'w', encoding='utf-8').write(out)
PY
date -u +%Y-%m-%dT%H:%M:%SZ > "$SNAP108/chain.start"
# shellcheck disable=SC1090
. "$DS108_PRE"
rm -f "$DS108_PRE"
date -u +%Y-%m-%dT%H:%M:%SZ > "$SNAP108/chain.end"
printf 'PASS=%s FAILN=%s FAIL_PRE107=%s\n' "${PASS:-?}" "${FAILN:-?}" "${FAIL_PRE107:-?}" > "$SNAP108/chain.counts"
# ── the shell: trap, options, shopt, functions, and every variable but the specials and the read-only ones ──
trap -p > "$SNAP108/trap.sh"
set +o > "$SNAP108/setopts.sh"; shopt -p > "$SNAP108/shopt.sh"
declare -f > "$SNAP108/funcs.sh"
: > "$SNAP108/vars.sh"
for DS108_V in $(compgen -v); do
  case "$DS108_V" in BASH|BASH_*|BASHOPTS|BASHPID|SHELLOPTS|PPID|UID|EUID|GROUPS|RANDOM|SRANDOM|SECONDS|LINENO|FUNCNAME|PIPESTATUS|HISTCMD|EPOCHREALTIME|EPOCHSECONDS|OPTIND|OPTARG|OPTERR|SHLVL|PWD|OLDPWD|COLUMNS|LINES|_|DS108_*|SNAP108|DIRSTACK|HOSTNAME|HOSTTYPE|MACHTYPE|OSTYPE|IFS|PS1|PS2|PS4|COMP_WORDBREAKS|HISTFILE|HISTSIZE|HISTFILESIZE|MAILCHECK|TERM) continue ;; esac
  DS108_D="$(declare -p "$DS108_V" 2>/dev/null)" || continue
  DS108_F="$(awk '{print $2; exit}' <<<"$DS108_D")"; [[ "$DS108_F" == -*r* ]] && continue   # read-only: not restorable
  printf '%s\n' "$DS108_D" >> "$SNAP108/vars.sh"
done
# ── the servers: every process with " -S " whose command line or descriptors name $SB — argv, env, cwd, out, err, owner ──
: > "$SNAP108/servers"
for DS108_P in $(pgrep -f -- ' -S ' 2>/dev/null); do
  [ -d "/proc/$DS108_P" ] || continue
  DS108_C="$(tr '\0' '\n' < "/proc/$DS108_P/cmdline" 2>/dev/null)"
  if grep -qF -- "$SB" <<<"$DS108_C" || ls -l "/proc/$DS108_P/fd" 2>/dev/null | grep -qF -- "$SB"; then
    DS108_DD="$SNAP108/server.$DS108_P"; mkdir -p "$DS108_DD"
    cp "/proc/$DS108_P/cmdline" "$DS108_DD/argv"; cp "/proc/$DS108_P/environ" "$DS108_DD/env"
    readlink "/proc/$DS108_P/cwd" > "$DS108_DD/cwd"; readlink "/proc/$DS108_P/fd/1" > "$DS108_DD/out"; readlink "/proc/$DS108_P/fd/2" > "$DS108_DD/err"
    stat -c %u "/proc/$DS108_P" > "$DS108_DD/owner"; echo "$DS108_P" >> "$SNAP108/servers"
  fi
done
for DS108_P in $(cat "$SNAP108/servers"); do kill "$DS108_P" 2>/dev/null; done
sleep 2
for DS108_P in $(cat "$SNAP108/servers"); do kill -9 "$DS108_P" 2>/dev/null; done
# ── the files: $SB and the /tmp entries the chain made, with numeric owners ──
ls -A /tmp | sort > "$SNAP108/tmp.after"
# not the chain's: this session's own files and the release suite's (it may run beside a development chain) — skipped by name
comm -13 "$SNAP108/tmp.before" "$SNAP108/tmp.after" | grep -v '^$' \
  | grep -vE '^(claude-|environment-manager-|cc-socks$|code-sign$|codesign-|dn-test-vaults\.|dn_fu_|dn_intake_|bk-tb2-|php[A-Za-z0-9]{6}$)' | sed 's#^#/tmp/#' > "$SNAP108/tmp.new"
tar --numeric-owner -cpPf "$SNAP108/files.tar" "$SB" $(cat "$SNAP108/tmp.new")
echo "SB=$SB" > "$SNAP108/where"
echo "devsnap108: chain $(cat "$SNAP108/chain.start") → $(cat "$SNAP108/chain.end"), $(cat "$SNAP108/chain.counts"); $(wc -l < "$SNAP108/servers") server(s); files.tar $(du -h "$SNAP108/files.tar" | cut -f1); new /tmp entries $(wc -l < "$SNAP108/tmp.new")"
exit 0
