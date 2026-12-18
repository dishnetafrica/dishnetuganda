# devres108.sh — DEVELOPMENT ONLY (never the record run). Restores devsnap108.sh's snapshot — the chain's sandbox, its shell
# and its servers — and runs 5.18.108's rehearsal from there: everything but the block that sources the chain (from the
# one line that begins H108_PREFIX="$(mktemp)" to the one line that is exactly rm -f "$H108_PREFIX"). The design is
# devres105/106's (wip/rehearsal-5.18.106/map-mechanics.md §6), one release on.
#   SNAP108=<snapshot> DR108_KEEP=<empty dir> bash -c '. devres108.sh' <worktree>/scripts/harness/deploy-5.18.108/rehearse.sh
# (DR108_KEEP, not KEEP108: the rehearsal's own KEEP108 is rh108-seed's keep folder inside the sandbox — review 1, P123-3)
[ -n "${SNAP108:-}" ] && [ -s "$SNAP108/files.tar" ] && [ -s "$SNAP108/vars.sh" ] || { echo "devres108: SNAP108 must name a devsnap108 snapshot"; exit 2; }
[ -n "${DR108_KEEP:-}" ] && [ -d "$DR108_KEEP" ] && [ -z "$(ls -A "$DR108_KEEP" 2>/dev/null)" ] || { echo "devres108: DR108_KEEP must name an empty folder (the run's evidence is kept there)"; exit 2; }
case "$0" in /*/scripts/harness/deploy-5.18.108/rehearse.sh) ;; *) echo "devres108: \$0 must be 5.18.108's rehearsal by its absolute path ($0)"; exit 2 ;; esac
DR108_SB="$(sed -n 's/^SB=//p' "$SNAP108/where")"
# The container's own environment-manager-*.diag.log files are not the chain's: one created beside a chain lands in
# tmp.new (snap2, 14 Dec, a container restart notice at 05:02) and is still written to. It is never checked and never
# unpacked over the live file.
for DR108_P in "$DR108_SB" $(cat "$SNAP108/tmp.new"); do case "$DR108_P" in /tmp/environment-manager-*) continue ;; esac
  [ ! -e "$DR108_P" ] || { echo "devres108: $DR108_P exists — remove the earlier trial's sandbox first"; exit 2; }; done
tar --numeric-owner -xpPf "$SNAP108/files.tar" --exclude='environment-manager-*' || { echo "devres108: the snapshot could not be unpacked"; exit 2; }
# ── the quarantine's identities, re-recorded for the unpacked inodes (Q_DATA_KEY, Q_KEY_BEFORE, Q_ENTS_AFTER, Q_KEPT_CTIME);
#    the record reads the last occurrence of a key, so the new values are appended; Q_ENTS_AFTER keeps its names and maps
#    each name's inode to the unpacked one, so an entry made or removed since the move still reads as it did ──
devres_qrec() {
  local rec src dd kept ea na e nm ino
  while IFS= read -r rec; do
    src="$(sed -n 's/^Q_SRC=//p' "$rec" | tail -n1)"; kept="$(sed -n 's/^Q_KEPT=//p' "$rec" | tail -n1)"
    [ -n "$src" ] && [ -n "$kept" ] || continue
    dd="$(dirname "$src")"
    [ -d "$dd" ] && printf 'Q_DATA_KEY=%s:%s\n' "$(stat -c '%d:%i' -- "$dd")" "$(stat -c '%w' -- "$dd" | tr ' ' '_')" >> "$rec"
    [ -e "$kept" ] && printf 'Q_KEY_BEFORE=%s\nQ_KEPT_CTIME=%s\n' "$(stat -c '%d:%i' -- "$kept")" "$(stat -c '%z' -- "$kept" | tr ' ' '_')" >> "$rec"
    ea="$(sed -n 's/^Q_ENTS_AFTER=//p' "$rec" | tail -n1)"
    if [ -n "$ea" ] && [ "$ea" != "nodir" ]; then
      na="$(printf '%s' "$ea" | tr '/' '\n' | while IFS= read -r e; do nm="${e#*:}"; ino="$(stat -c %i -- "$dd/$nm" 2>/dev/null)"; printf '%s:%s\n' "${ino:-${e%%:*}}" "$nm"; done | sort | paste -sd/ -)"
      printf 'Q_ENTS_AFTER=%s\n' "$na" >> "$rec"
    fi
    echo "  devres108: re-recorded $rec"
  done < <(find "$DR108_SB" -name quarantine.env -type f 2>/dev/null)
}
devres_qrec
# ── the shell: options, shopt, variables, functions ──
# shellcheck disable=SC1091
. "$SNAP108/setopts.sh" 2>/dev/null; . "$SNAP108/shopt.sh" 2>/dev/null
. "$SNAP108/vars.sh"; . "$SNAP108/funcs.sh"
[ "$SB" = "$DR108_SB" ] || { echo "devres108: the restored SB is not the snapshot's"; exit 2; }
# ── the servers, re-spawned as they were (argv, env, cwd, out, err, owner); every *PID* variable mapped old → new ──
declare -A DR108_MAP=()
for DR108_P in $(cat "$SNAP108/servers"); do
  DR108_D="$SNAP108/server.$DR108_P"
  mapfile -d '' -t DR108_ARGV < "$DR108_D/argv"; mapfile -d '' -t DR108_ENV < "$DR108_D/env"
  DR108_U="$(cat "$DR108_D/owner")"; DR108_PRE=()
  [ "$DR108_U" = "0" ] || DR108_PRE=(setpriv --reuid "$DR108_U" --regid "$(id -g "$DR108_U" 2>/dev/null || echo "$DR108_U")" --clear-groups --)
  ( cd "$(cat "$DR108_D/cwd")" && exec "${DR108_PRE[@]}" env -i "${DR108_ENV[@]}" "${DR108_ARGV[@]}" >> "$(cat "$DR108_D/out")" 2>> "$(cat "$DR108_D/err")" ) &
  DR108_MAP[$DR108_P]=$!
  echo "  devres108: server $DR108_P → $! (${DR108_ARGV[*]:0:4})"
done
sleep 2
for DR108_V in $(compgen -v | grep -i pid); do
  case "$DR108_V" in DR108_*|BASHPID|PPID) continue ;; esac
  DR108_X="$(declare -p "$DR108_V" 2>/dev/null)"
  case "$DR108_X" in "declare -a"*|"declare -A"*)
      eval "DR108_KEYS=(\"\${!$DR108_V[@]}\")"
      for DR108_K in "${DR108_KEYS[@]}"; do eval "DR108_OLD=\"\${$DR108_V[\$DR108_K]}\""; [ -n "${DR108_MAP[$DR108_OLD]:-}" ] && eval "$DR108_V[\$DR108_K]=\"\${DR108_MAP[\$DR108_OLD]}\""; done ;;
    *) DR108_OLD="${!DR108_V}"; for DR108_W in $DR108_OLD; do [ -n "${DR108_MAP[$DR108_W]:-}" ] && DR108_OLD="${DR108_OLD//$DR108_W/${DR108_MAP[$DR108_W]}}"; done
       printf -v "$DR108_V" '%s' "$DR108_OLD" ;;
  esac
done
# ── review 2 (M1-04, M2-03): a numeric pid the snapshot holds that was not re-spawned above names a chain process dead by
#    construction (devsnap108 stopped the servers, the chain's trap the rest), and PIDs wrap: the chain's cleanup would send
#    SIGTERM to whatever holds that number now. So only the re-spawned servers' pids are kept; every other numeric word of a
#    *PID* variable is dropped (a non-numeric one, a path or a name, is kept as it is), and the quarantine's shim.pids,
#    holders long gone, is removed. ──
declare -A DR108_NEW=(); for DR108_P in "${DR108_MAP[@]}"; do DR108_NEW[$DR108_P]=1; done
for DR108_V in $(compgen -v | grep -i pid); do
  case "$DR108_V" in DR108_*|BASHPID|PPID) continue ;; esac
  DR108_X="$(declare -p "$DR108_V" 2>/dev/null)"
  case "$DR108_X" in "declare -a"*|"declare -A"*)
      eval "DR108_KEYS=(\"\${!$DR108_V[@]}\")"
      for DR108_K in "${DR108_KEYS[@]}"; do eval "DR108_OLD=\"\${$DR108_V[\$DR108_K]}\""
        case "$DR108_OLD" in ''|*[!0-9]*) ;; *) [ -n "${DR108_NEW[$DR108_OLD]:-}" ] || eval "unset '$DR108_V[\$DR108_K]'" ;; esac; done ;;
    *) DR108_OLD=""; for DR108_W in ${!DR108_V}; do
         case "$DR108_W" in *[!0-9]*) ;; *) [ -n "${DR108_NEW[$DR108_W]:-}" ] || continue ;; esac
         DR108_OLD="${DR108_OLD:+$DR108_OLD }$DR108_W"; done
       printf -v "$DR108_V" '%s' "$DR108_OLD" ;;
  esac
done
rm -f "$SB/shim.pids"
echo "  devres108: pids kept — PIDS ${PIDS[*]:-none}; only the re-spawned servers"
# ── the trap, wrapped so the run's evidence is kept before the chain's own cleanup removes the sandbox ──
devres_keep() {
  local v
  for v in R107 OUT107 R108 OUT108 H108; do [ -n "${!v:-}" ] && [ -e "${!v}" ] && cp -a "${!v}" "$DR108_KEEP/${v}" 2>/dev/null; done
  [ -f "$SB/anchor-missing" ] && cp -a "$SB/anchor-missing" "$DR108_KEEP/"; [ -f "$SB/bad-runs" ] && cp -a "$SB/bad-runs" "$DR108_KEEP/"
  [ -n "${DR108_BODY:-}" ] && rm -f -- "$DR108_BODY"   # review 2 (M1-05): the cut body, a /tmp file, goes with the run
  return 0
}
. "$SNAP108/trap.sh"
eval "set -- $(trap -p EXIT)"; DR108_EXIT="${3:-}"
trap -- "devres_keep; ${DR108_EXIT}" EXIT
# ── the clone forwarded to this worktree's head: $R must be this worktree, on its branch, clean ──
devres_forward() {
  local wt br
  wt="$(cd "$(dirname "$0")/../../.." && pwd)"
  [ "$R" = "$wt" ] || { echo "devres108: the chain's checkout $R is not this worktree $wt"; exit 2; }
  br="$(git -C "$R" symbolic-ref --short HEAD 2>/dev/null)" || { echo "devres108: $R is not on a branch"; exit 2; }
  [ -z "$(git -C "$R" status --porcelain)" ] || { echo "devres108: $R is not clean"; exit 2; }
  # every branch of the checkout, as a fresh clone of it holds them (18 Dec): snap2's clone predates cut 3, so without
  # this 108-0a read the pin's short id unresolved before 108-infra fetched the release branch (trial 4, 15 Dec)
  git -C "$REPO" fetch -q "$R" '+refs/heads/*:refs/remotes/origin/*' || { echo "devres108: the clone's branches could not be refreshed from $R"; exit 2; }
  git -C "$REPO" fetch -q "$R" "$br" && git -C "$REPO" merge -q --ff-only FETCH_HEAD || { echo "devres108: the clone could not be fast-forwarded to $br"; exit 2; }
  local h; h="$(git -C "$REPO" rev-parse --short HEAD)"; [ "${#h}" -le 7 ] || git -C "$REPO" config core.abbrev 7
  echo "  devres108: the clone at $(git -C "$REPO" rev-parse --short HEAD) ($br)"
}
devres_forward
# ── 5.18.108's rehearsal without the block that sources the chain ──
DR108_BODY="$(mktemp)"
python3 -I - "$0" "$DR108_BODY" <<'PY' || { echo "devres108: the rehearsal could not be cut"; exit 2; }
import sys
src, dst = sys.argv[1], sys.argv[2]
lines = open(src, encoding='utf-8').read().split('\n')
a = [i for i, l in enumerate(lines) if l.startswith('H108_PREFIX="$(mktemp)"')]
b = [i for i, l in enumerate(lines) if l == 'rm -f "$H108_PREFIX"']
assert len(a) == 1 and len(b) == 1 and a[0] < b[0], (a, b)
open(dst, 'w', encoding='utf-8').write('\n'.join(lines[:a[0]] + lines[b[0] + 1:]))
PY
# shellcheck disable=SC1090
. "$DR108_BODY"
