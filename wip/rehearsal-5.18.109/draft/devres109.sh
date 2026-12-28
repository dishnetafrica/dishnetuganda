# devres109.sh — one step of 5.18.109's rehearsal from its start snapshot (wip/derive-5.18.109/rehearsal/MAP-rehearse.md
# §7.1, §7.4), for the development runs and the record alike; devres108.sh (wip/rehearsal-5.18.108/dev/devres108.sh)
# re-pointed, its pieces copied where they are carried and named by its line ranges.
#   RH109_MODE=dev|record [RH109_SCRIPT=<interim> RH109_SCRIPT_SHA256=<sha256>]  (dev only; see rehearse.sh's 109-0a)
#   DR109_SNAP=<the start snapshot> DR109_STEP=<id> DR109_OUT=<an empty folder: the step's snapshot> \
#   DR109_KEEP=<an empty folder: the run's evidence> DR109_REC=<the records folder> [DR109_LOG=<the step's log>] \
#   [DR109_ATT=<the attempt file seq109.sh reads after an interruption>] \
#     bash -c '. <worktree>/wip/rehearsal-5.18.109/dev/devres109.sh' <worktree>/scripts/harness/deploy-5.18.109/rehearse.sh
# so that $0 is 5.18.109's rehearsal in the worktree the snapshot's clone was made from (the chain's $R). Every folder it is
# given lies OUTSIDE that worktree (asserted): nothing is written into the worktree while a step runs (decided, round 2).
# Two development runs are made by hand with it, step 109.0 from P2.6's snapshot (snap3), each writing NO record:
#   the measuring run:  RH109_MODE=dev RH109_SCRIPT=<interim> RH109_SCRIPT_SHA256=<sha256> REHEARSE_MEASURE109=<interim>
#                       DR109_SNAP=<RH109_HOME>/dev/snaps/P2.6 DR109_STEP=109.0 DR109_OUT=<empty> DR109_KEEP=<empty>
#                       DR109_REC=<RH109_HOME>/measure/rec  … > <RH109_HOME>/measure/measure-<UTC>.log 2>&1
#                       — stops after 109-pre10 with "MEASURE ONLY"; then persona109.py on that log (MAP-rehearse §4);
#   H12's proof alone:  the same with RH109_H12PROOF=1 in place of REHEARSE_MEASURE109 — stops after 109-infra h's two
#                       proofs with "H12 PROOF ONLY" (decided: H12's proof is its own step).
# It:
#   1. checks the snapshot is the one this step starts from (round 1 finding 12): P2.1 from snap2 (devsnap108's: chain.end,
#      no clock, no step file); every other step from the snapshot of the step before it in §7.2's order (its step file),
#      made in the same mode (its mode file), and in a record from a committed-script snapshot (its source file); the
#      measuring run and H12's proof are 109.0's, in development mode, from P2.6's (snap3);
#   2. writes the attempt file first (DR109_ATT: the step, the snapshot, its SB, this process and its start time), so that
#      seq109.sh can recover a step a reboot or a SIGKILL interrupted; then unpacks the snapshot — refusing if its $SB, or
#      any /tmp entry it holds, exists (an earlier step's sandbox not removed: seq109.sh moves it aside first);
#   3. re-records the quarantine's identities for the unpacked inodes (devres108 17–36, copied);
#   4. restores the shell and re-spawns the servers, every *PID* variable mapped old → new and every other numeric pid
#      dropped (devres108 37–84, copied: review 2's rule); each re-spawned server's pid and start time into the attempt file;
#   5. puts the sandbox clock at the snapshot's own reading plus 60 s, by rewriting the offset file the clock shim reads
#      (decided: resuming never jumps the clock by the wall time the snapshot lay on disk), and asserts fnow104 − reading
#      ∈ [60,120]; exports that reading as RH109_CLK0 (109-infra f reads the clock against it). snap2 (devsnap108's) has
#      no clock file: its reading is chain.end plus the offset its tar holds. At P2.1 it prints the reading's lead on the
#      wall clock, because 5.18.108's own 108-infra f asks for an hour's lead (the known limit rehearse.sh's header names);
#   6. exports RH109_RESTORED=1, RH109_STEP and RH109_MODE;
#   7. wraps the restored EXIT trap ONCE in devres_keep (asserted: the snapshot's own trap holds none — devsnap109 took its
#      wrapper out), devres_keep itself idempotent (a destination already there is left);
#   8. runs the harness: its text above the 109 cut's sourcing block (109-0's early guards: the mode, the script, the pins,
#      partB/partT, the quoted texts, the static guard — read again at every step, MAP-rehearse §7.4), then
#        part 2 (P2.1–P2.6): the sourcing block itself, which sources that step's piece of the 109 cut (E4), then devsnap109;
#        part 3 (109.0, A1 … Z): NOT the sourcing block — the text from "# ══ STEP109 <id> ══" to the next such line (to
#        the end for Z), then devsnap109.
# A step that stops before its boundary (a placeholder's exit 70, the measuring run's MEASURE ONLY, H12's proof alone, a
# refusal) writes no record: seq109.sh then stops, and a later run of the step is a whole new attempt from the same start
# snapshot.
set -u
DR109_STEPS="P2.1 P2.2 P2.3 P2.4 P2.5 P2.6 109.0 A1 A2 A3 B1 B2 B3 B4 C D E F G H1 H2 I Z"   # MAP-rehearse §7.2, in order
DR109_START="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
[ -n "${DR109_SNAP:-}" ] && [ -s "$DR109_SNAP/files.tar" ] && [ -s "$DR109_SNAP/vars.sh" ] && [ -s "$DR109_SNAP/where" ] || { echo "devres109: DR109_SNAP must name a snapshot (devsnap108's snap2 or devsnap109's)"; exit 2; }
case " $DR109_STEPS " in *" ${DR109_STEP:-none} "*) ;; *) echo "devres109: DR109_STEP must be one of: $DR109_STEPS"; exit 2 ;; esac
for DR109_V in DR109_OUT DR109_KEEP; do
  [ -n "${!DR109_V:-}" ] && [ -d "${!DR109_V}" ] && [ -z "$(ls -A "${!DR109_V}" 2>/dev/null)" ] || { echo "devres109: $DR109_V must name an empty folder"; exit 2; }
done
[ -n "${DR109_REC:-}" ] && [ -d "$DR109_REC" ] || { echo "devres109: DR109_REC must name the records folder"; exit 2; }
[ ! -e "$DR109_REC/step-$DR109_STEP.done" ] || { echo "devres109: step $DR109_STEP has a record — a step whose record exists is never run again (MAP-rehearse §7.4)"; exit 2; }
case "$0" in /*/scripts/harness/deploy-5.18.109/rehearse.sh) ;; *) echo "devres109: \$0 must be 5.18.109's rehearsal by its absolute path ($0)"; exit 2 ;; esac
DR109_WT="$(cd "$(dirname "$0")/../../.." && pwd -P)"
# nothing of a step is written into the worktree (decided, round 2): every folder given lies outside it
for DR109_V in DR109_SNAP DR109_OUT DR109_KEEP DR109_REC DR109_LOG DR109_ATT; do
  [ -n "${!DR109_V:-}" ] || continue
  DR109_X="$(readlink -m -- "${!DR109_V}")"
  case "$DR109_X/" in "$DR109_WT"/*) echo "devres109: $DR109_V (${!DR109_V}) lies inside the worktree $DR109_WT — snapshots, records and logs live outside it (the scratchpad's rh109/)"; exit 2 ;; esac
done
# ── 1. the mode, and the snapshot this step starts from ──
DR109_MODE="${RH109_MODE:-record}"
case "$DR109_MODE" in dev|record) ;; *) echo "devres109: RH109_MODE is dev or record (unset: record)"; exit 2 ;; esac
for DR109_V in REHEARSE_MEASURE109 RH109_H12PROOF; do
  [ -z "${!DR109_V:-}" ] && continue
  [ "$DR109_STEP" = 109.0 ] && [ "$DR109_MODE" = dev ] || { echo "devres109: $DR109_V is step 109.0's alone, in development mode (it stops inside that step and writes no record)"; exit 2; }
done
DR109_PREV=""; for DR109_V in $DR109_STEPS; do [ "$DR109_V" = "$DR109_STEP" ] && break; DR109_PREV="$DR109_V"; done
DR109_SSTEP="$(cat "$DR109_SNAP/step" 2>/dev/null)"; DR109_SMODE="$(cat "$DR109_SNAP/mode" 2>/dev/null)"; DR109_SSRC="$(cat "$DR109_SNAP/source" 2>/dev/null)"
if [ -z "$DR109_PREV" ]; then
  [ ! -e "$DR109_SNAP/clock" ] && [ ! -e "$DR109_SNAP/step" ] && [ -s "$DR109_SNAP/chain.end" ] || { echo "devres109: P2.1 starts from snap2 (devsnap108's: chain.end, no clock, no step), not from $DR109_SNAP"; exit 2; }
else
  [ -s "$DR109_SNAP/clock" ] || { echo "devres109: $DR109_STEP starts from a step's snapshot (devsnap109's, with its clock)"; exit 2; }
  [ "$DR109_SSTEP" = "$DR109_PREV" ] || { echo "devres109: $DR109_STEP starts from step $DR109_PREV's snapshot, not from ${DR109_SSTEP:-an unnamed one} ($DR109_SNAP)"; exit 2; }
  [ "$DR109_SMODE" = "$DR109_MODE" ] || { echo "devres109: the snapshot was made in ${DR109_SMODE:-no} mode, this step runs in $DR109_MODE — the record and the development runs never share a snapshot"; exit 2; }
  [ "$DR109_MODE" != record ] || [ "$DR109_SSRC" = committed ] || { echo "devres109: a record step starts only from a snapshot made on the committed script (this one: ${DR109_SSRC:-unknown})"; exit 2; }
fi
DR109_SB="$(sed -n 's/^SB=//p' "$DR109_SNAP/where")"
ls -A /tmp | sort > "$DR109_KEEP/tmp.before"; DR109_TMP0="$DR109_KEEP/tmp.before"
# ── 2. the attempt file, then unpack (devres108 10–16, carried: the container's environment-manager-* logs are never the
#       chain's, never unpacked) ──
if [ -n "${DR109_ATT:-}" ]; then
  { printf 'STEP=%s\nMODE=%s\nSNAP=%s\nSB=%s\nSTART_UTC=%s\nDEVRES_PID=%s\nDEVRES_TICKS=%s\n' "$DR109_STEP" "$DR109_MODE" "$DR109_SNAP" "$DR109_SB" "$DR109_START" "$$" \
      "$(sed -E 's/^.*\) //' "/proc/$$/stat" 2>/dev/null | awk '{print $20}')"; } > "$DR109_ATT" || { echo "devres109: the attempt file could not be written ($DR109_ATT)"; exit 2; }
fi
for DR109_P in "$DR109_SB" $(cat "$DR109_SNAP/tmp.new" 2>/dev/null); do case "$DR109_P" in /tmp/environment-manager-*) continue ;; esac
  [ ! -e "$DR109_P" ] || { echo "devres109: $DR109_P exists — an earlier step's sandbox was not removed (seq109.sh moves an interrupted step's aside, under the rh109 folder's attempts/)"; exit 2; }; done
tar --numeric-owner -xpPf "$DR109_SNAP/files.tar" --exclude='environment-manager-*' || { echo "devres109: the snapshot could not be unpacked"; exit 2; }
# ── 3. the quarantine's identities (devres108 17–36, copied) ──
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
    echo "  devres109: re-recorded $rec"
  done < <(find "$DR109_SB" -name quarantine.env -type f 2>/dev/null)
}
devres_qrec
# ── 4. the shell, the servers, the pids (devres108 37–84, copied) ──
# shellcheck disable=SC1091
. "$DR109_SNAP/setopts.sh" 2>/dev/null; . "$DR109_SNAP/shopt.sh" 2>/dev/null
. "$DR109_SNAP/vars.sh"; . "$DR109_SNAP/funcs.sh"
[ "$SB" = "$DR109_SB" ] || { echo "devres109: the restored SB is not the snapshot's"; exit 2; }
declare -A DR109_MAP=()
for DR109_P in $(cat "$DR109_SNAP/servers"); do
  DR109_D="$DR109_SNAP/server.$DR109_P"
  mapfile -d '' -t DR109_ARGV < "$DR109_D/argv"; mapfile -d '' -t DR109_ENV < "$DR109_D/env"
  DR109_U="$(cat "$DR109_D/owner")"; DR109_PRE=()
  [ "$DR109_U" = "0" ] || DR109_PRE=(setpriv --reuid "$DR109_U" --regid "$(id -g "$DR109_U" 2>/dev/null || echo "$DR109_U")" --clear-groups --)
  ( cd "$(cat "$DR109_D/cwd")" && exec "${DR109_PRE[@]}" env -i "${DR109_ENV[@]}" "${DR109_ARGV[@]}" >> "$(cat "$DR109_D/out")" 2>> "$(cat "$DR109_D/err")" ) &
  DR109_MAP[$DR109_P]=$!
  echo "  devres109: server $DR109_P → $! (${DR109_ARGV[*]:0:4})"
done
sleep 2
# the re-spawned servers' pids and start times, for seq109.sh's recovery: only these are ever stopped by it
if [ -n "${DR109_ATT:-}" ]; then
  for DR109_P in "${DR109_MAP[@]}"; do
    printf 'SERVER=%s %s\n' "$DR109_P" "$(sed -E 's/^.*\) //' "/proc/$DR109_P/stat" 2>/dev/null | awk '{print $20}')" >> "$DR109_ATT"
  done
fi
for DR109_V in $(compgen -v | grep -i pid); do
  case "$DR109_V" in DR109_*|BASHPID|PPID) continue ;; esac
  DR109_X="$(declare -p "$DR109_V" 2>/dev/null)"
  case "$DR109_X" in "declare -a"*|"declare -A"*)
      eval "DR109_KEYS=(\"\${!$DR109_V[@]}\")"
      for DR109_K in "${DR109_KEYS[@]}"; do eval "DR109_OLD=\"\${$DR109_V[\$DR109_K]}\""; [ -n "${DR109_MAP[$DR109_OLD]:-}" ] && eval "$DR109_V[\$DR109_K]=\"\${DR109_MAP[\$DR109_OLD]}\""; done ;;
    *) DR109_OLD="${!DR109_V}"; for DR109_W in $DR109_OLD; do [ -n "${DR109_MAP[$DR109_W]:-}" ] && DR109_OLD="${DR109_OLD//$DR109_W/${DR109_MAP[$DR109_W]}}"; done
       printf -v "$DR109_V" '%s' "$DR109_OLD" ;;
  esac
done
declare -A DR109_NEW=(); for DR109_P in "${DR109_MAP[@]}"; do DR109_NEW[$DR109_P]=1; done
for DR109_V in $(compgen -v | grep -i pid); do
  case "$DR109_V" in DR109_*|BASHPID|PPID) continue ;; esac
  DR109_X="$(declare -p "$DR109_V" 2>/dev/null)"
  case "$DR109_X" in "declare -a"*|"declare -A"*)
      eval "DR109_KEYS=(\"\${!$DR109_V[@]}\")"
      for DR109_K in "${DR109_KEYS[@]}"; do eval "DR109_OLD=\"\${$DR109_V[\$DR109_K]}\""
        case "$DR109_OLD" in ''|*[!0-9]*) ;; *) [ -n "${DR109_NEW[$DR109_OLD]:-}" ] || eval "unset '$DR109_V[\$DR109_K]'" ;; esac; done ;;
    *) DR109_OLD=""; for DR109_W in ${!DR109_V}; do
         case "$DR109_W" in *[!0-9]*) ;; *) [ -n "${DR109_NEW[$DR109_W]:-}" ] || continue ;; esac
         DR109_OLD="${DR109_OLD:+$DR109_OLD }$DR109_W"; done
       printf -v "$DR109_V" '%s' "$DR109_OLD" ;;
  esac
done
rm -f "$SB/shim.pids"
echo "  devres109: pids kept — only the re-spawned servers"
# ── 5. the clock at the snapshot's own reading plus 60 s (decided). The offset file is the one the shim and fnow104 read
#       (CLKF104, restored with the shell); a devsnap109 snapshot carries its reading (clock), snap2 its chain.end and the
#       offset its tar holds ──
[ -n "${CLKF104:-}" ] && [ -f "$CLKF104" ] && declare -F fnow104 >/dev/null || { echo "devres109: the sandbox clock (CLKF104, fnow104) was not restored"; exit 2; }
if [ -s "$DR109_SNAP/clock" ]; then
  DR109_CLK="$(cat "$DR109_SNAP/clock")"
else
  DR109_OFF0="$(tr -cd '0-9-' < "$CLKF104")"; DR109_END="$(date -u -d "$(cat "$DR109_SNAP/chain.end")" +%s 2>/dev/null)"
  [ -n "$DR109_OFF0" ] && [ -n "$DR109_END" ] || { echo "devres109: snap2's clock could not be derived (chain.end, the offset)"; exit 2; }
  DR109_CLK=$(( DR109_END + DR109_OFF0 ))
fi
case "$DR109_CLK" in ''|*[!0-9]*) echo "devres109: the snapshot's clock reading is not a number ($DR109_CLK)"; exit 2 ;; esac
printf '%s\n' "$(( DR109_CLK + 60 - $(date -u +%s) ))" > "$CLKF104"
DR109_D=$(( $(fnow104) - DR109_CLK ))
[ "$DR109_D" -ge 60 ] && [ "$DR109_D" -le 120 ] || { echo "devres109: the clock reads $DR109_D s past the snapshot's reading, not 60–120"; exit 2; }
echo "  devres109: the clock at the snapshot's reading + ${DR109_D} s ($(date -u -d "@$DR109_CLK" +%FT%TZ)); its lead on the wall clock: $(( (DR109_CLK - $(date -u +%s)) / 3600 )) h"
if [ -z "$DR109_PREV" ] && [ $(( DR109_CLK + 60 - $(date -u +%s) )) -lt 3600 ]; then
  echo "  devres109: KNOWN LIMIT — snap2's clock no longer leads the wall clock by an hour: 5.18.108's own 108-infra f ('ahead') will read FAIL in this step (rehearse.sh's header)"
fi
# ── 6. the restored shell's marks; the step's starting counts ──
export RH109_RESTORED=1 RH109_STEP="$DR109_STEP" RH109_MODE="$DR109_MODE" RH109_CLK0="$DR109_CLK"
[ -z "${REHEARSE_MEASURE109:-}" ] || export REHEARSE_MEASURE109
DR109_PASS0="${PASS:-0}"; DR109_FAILN0="${FAILN:-0}"
# ── 7. the trap, wrapped ONCE so the run's evidence is kept before the chain's own cleanup removes the sandbox (devres108
#       85–95); devres_keep leaves a destination already there (round 1 finding 5: no copy nested in a copy) ──
devres_keep() {
  local v
  for v in R107 OUT107 R108 OUT108 H108 R109 OUT109 H109; do
    [ -n "${!v:-}" ] && [ -e "${!v}" ] && [ ! -e "$DR109_KEEP/$v" ] && cp -a "${!v}" "$DR109_KEEP/$v" 2>/dev/null
  done
  [ -f "$SB/anchor-missing" ] && [ ! -e "$DR109_KEEP/anchor-missing" ] && cp -a "$SB/anchor-missing" "$DR109_KEEP/"
  [ -f "$SB/bad-runs" ] && [ ! -e "$DR109_KEEP/bad-runs" ] && cp -a "$SB/bad-runs" "$DR109_KEEP/"
  [ -n "${DR109_BODY:-}" ] && rm -f -- "$DR109_BODY"
  return 0
}
. "$DR109_SNAP/trap.sh"
eval "set -- $(trap -p EXIT)"; DR109_EXIT="${3:-}"
case "$DR109_EXIT" in *devres_keep*) echo "devres109: the snapshot's EXIT trap already holds devres_keep — not a trap devsnap109 saved"; exit 2 ;; esac
trap -- "devres_keep; ${DR109_EXIT}" EXIT
# ── the clone forwarded to this worktree's head: $R must be this worktree, on its branch, clean (devres108 96–110) ──
devres_forward() {
  local wt br h
  wt="$(cd "$(dirname "$0")/../../.." && pwd)"
  [ "$R" = "$wt" ] || { echo "devres109: the chain's checkout $R is not this worktree $wt"; exit 2; }
  br="$(git -C "$R" symbolic-ref --short HEAD 2>/dev/null)" || { echo "devres109: $R is not on a branch"; exit 2; }
  [ -z "$(git -C "$R" status --porcelain)" ] || { echo "devres109: $R is not clean"; exit 2; }
  git -C "$REPO" fetch -q "$R" '+refs/heads/*:refs/remotes/origin/*' || { echo "devres109: the clone's branches could not be refreshed from $R"; exit 2; }
  git -C "$REPO" fetch -q "$R" "$br" && git -C "$REPO" merge -q --ff-only FETCH_HEAD || { echo "devres109: the clone could not be fast-forwarded to $br"; exit 2; }
  h="$(git -C "$REPO" rev-parse --short HEAD)"; [ "${#h}" -le 7 ] || git -C "$REPO" config core.abbrev 7
  echo "  devres109: the clone at $(git -C "$REPO" rev-parse --short HEAD) ($br)"
}
devres_forward
# ── 8. the harness text for this step: above the sourcing block, then the block (part 2) or the step's own text (part 3),
#       then devsnap109 — every boundary asserted (the block's two lines once each; every STEP109 marker once, in §7.2's
#       order, the first after the block) ──
. "$(dirname "${BASH_SOURCE[0]}")/devsnap109.sh"
declare -F devsnap109 >/dev/null || { echo "devres109: devsnap109.sh beside this file defined no devsnap109"; exit 2; }
DR109_BODY="$(mktemp)"
python3 -I - "$0" "$DR109_BODY" "$DR109_STEP" "$DR109_STEPS" "$DR109_OUT" <<'PY' || { echo "devres109: the rehearsal could not be cut for step $DR109_STEP"; exit 2; }
import sys
src, dst, step, steps, out = sys.argv[1:6]
lines = open(src, encoding='utf-8').read().split('\n')
a = [i for i, l in enumerate(lines) if l.startswith('H109_PREFIX="$(mktemp)"')]
b = [i for i, l in enumerate(lines) if l == 'rm -f "$H109_PREFIX"']
assert len(a) == 1 and len(b) == 1 and a[0] < b[0], ('the sourcing block', a, b)
part3 = [s for s in steps.split() if not s.startswith('P2.')]
at = []
for s in part3:
    m = [i for i, l in enumerate(lines) if l == '# ══ STEP109 %s ══' % s]
    assert len(m) == 1, ('marker', s, len(m))
    at.append(m[0])
assert at == sorted(at) and at[0] > b[0], 'the markers in order, the first after the sourcing block'
assert sum(1 for l in lines if l.startswith('# ══ STEP109 ')) == len(part3), 'no other marker'
top = lines[:a[0]]
if step.startswith('P2.'):
    body = top + lines[a[0]:b[0] + 1]
else:
    k = part3.index(step)
    body = top + lines[at[k]:(at[k + 1] if k + 1 < len(at) else len(lines))]
body.append('devsnap109 "%s"' % out.replace('"', ''))
open(dst, 'w', encoding='utf-8').write('\n'.join(body) + '\n')
print('devres109: step %s — %d line(s) above the block, %d of the step' % (step, len(top), len(body) - len(top) - 1))
PY
echo "  devres109: step $DR109_STEP ($DR109_MODE) from $(basename "$DR109_SNAP") (${DR109_SSTEP:-snap2}; PASS=$DR109_PASS0 FAILN=$DR109_FAILN0), started $DR109_START"
# shellcheck disable=SC1090
. "$DR109_BODY"
