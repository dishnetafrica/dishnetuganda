# devsnap109.sh — the step boundary of 5.18.109's rehearsal (wip/derive-5.18.109/rehearsal/MAP-rehearse.md §7.1), for the
# development runs and the record alike. Sourced, never run on its own: it only DEFINES two functions — devsnap109, which
# devres109 calls once the step's own text has run to the next "# ══ STEP109 <id> ══" line (or, in part 2, once the 109
# cut's piece for the step has been sourced), and tmprule109, the /tmp rule (decided, round 4), which devsnap109 applies at
# the boundary, devres109's devres_tmpend at the step's EXIT and seq109.sh after the step's process has ended and when it
# recovers an interrupted attempt — one definition for all four (seq109.sh sources this file for it). devsnap109 writes the
# step's snapshot and its PENDING record, then exits 0:
#   0. the step's own outcome at the boundary: /root/dnb-5.18.109 (repair-093.sh's default folder — every run here gives
#      DNB_REPAIR_LOG_DIR) read through the harness's OWN check, so that a FAIL there is counted and lands in the harness's
#      failure list and files like any other (round 1 finding 14), and an absent folder is a pass;
#   1. the book checkpointed (sqx, the chain's own reader);
#   2. each server process naming $SB — argv, env, cwd, out, err, owner — recorded, the clock read (fnow104), then the
#      servers stopped (devsnap108 44–58, copied) — before the /tmp reading, so that what a server wrote is read too;
#   3. /tmp (decided, round 4): the snapshot carries ONLY what it is told to carry — $SB and the start snapshot's own
#      entries still there (its tmp.new) — and nothing else, by rule rather than by exclusion. Every other entry made
#      during the step (one the listing devres109 took at the step's start does not hold, less devres109's DR109_TMPX) is
#      read by tmprule109: the step's OWN (owner the harness's or the book's, made after the step's start, under a name the
#      step's own processes use — devres109's DR109_TMPOWN —, held by no live process) is never tarred and is removed at
#      the step's EXIT by devres_tmpend (named in the log, tmp.own); any OTHER is one FAIL through the harness's own check,
#      naming each (tmp.foreign) — counted BEFORE the shell is saved and the record written, so that the snapshot's
#      counters and the record's agree — and is never tarred and never removed;
#   4. the boundary note (PASS, FAILN, this step's own counts);
#   5. the shell — options, shopt, functions and every variable but the specials, the read-only ones, the machinery's own
#      (DS109_*, DR109_*, SEQ109_*, and seq109.sh's WT and SNAP2 — round 4: no machinery state is carried), every RH109_*
#      (the step's inputs: RH109_MODE, RH109_SCRIPT, RH109_SCRIPT_SHA256, RH109_STEP, RH109_RESTORED, RH109_H12PROOF,
#      RH109_CLK0, RH109_WORK — each given afresh to the next step, never restored over its environment) and
#      REHEARSE_MEASURE109 — devsnap108's rule (wip/rehearsal-5.18.108/dev/devsnap108.sh 33–43, copied); the traps with the
#      EXIT trap as the CHAIN set it: devres109 wrapped it in "devres_keep; … ; devres_tmpend", and those two tokens are
#      taken out here — devres_keep asserted exactly once wherever the chain's own wrapping left it (each release's infra
#      puts its cleanup IN FRONT: at 109.0 "cleanup109; devres_keep; …"; round 1 finding 5), devres_tmpend exactly once and
#      LAST (nothing of the chain appends; round 4) — so the snapshot holds the chain's trap (cleanup109 first after step
#      109.0) and the next devres109 wraps it once again;
#   6. ASSERTED (round 3): no entry the snapshot carries is, or holds, one of the machinery's own folders — the step's work
#      folder, its keep, the snapshot being written, the records; then $SB and the carried entries tarred with numeric
#      owners (devsnap108 59–64, re-pointed);
#   7. where (SB), clock (devres109 resumes it at this reading plus 60 s), and the snapshot's own identity: step (this step's
#      id), mode (dev or record) and source (interim or committed) — what devres109 asserts before it starts the next step
#      from here (round 1 finding 12);
#   8. $DR109_REC/step-<id>.pending, written to a temporary name and renamed: MODE, SCRIPT_SOURCE, PASS, FAILN, FAIL_PRE109,
#      the step's own passed and failed counts, its start and end UTC, the sha256 of the harness, of the script under
#      rehearsal (re-read now, and said where it differs from the one 109-0a read), of the machinery that ran it (round 4:
#      SEQ109_SHA256, DEVRES109_SHA256, DEVSNAP109_SHA256 — post109.sh compares them with the record's declaration), of the
#      step's log as it stands at the boundary and its length in bytes (LOG_SHA256_AT_BOUNDARY, LOG_BYTES_AT_BOUNDARY —
#      post109.sh proves the boundary's log a prefix of the final one) and of the snapshot's tar, the snapshot it started
#      from and that snapshot's step, and the /tmp reading's counts (TMP_OWN, TMP_FOREIGN). It is NOT the record yet
#      (decided, round 3: the record window): seq109.sh appends LOG_SHA256_FINAL, LOG_LINES_FINAL, LOG_BYTES_FINAL and
#      EXIT_STATUS once the step's process has exited — its EXIT work (devres_keep, cleanup109, the chain's cleanup,
#      devres_tmpend) done — and renames it to step-<id>.done as its very last act, and only where that exit was 0 and the
#      /tmp reading after it holds nothing new (round 4); a reboot or a kill inside that window leaves no .done, and the
#      step is run again whole;
#   9. exit 0 (the harness's own EXIT trap runs after, as at any exit: the snapshot is taken first).
# Records and snapshots go where devres109 was told (DR109_REC, DR109_OUT): outside the worktree and outside the /tmp entries
# a snapshot carries, which devres109 asserts.
#
# tmprule109 TMP0 START UIDS OWNRX XRX CARRY [KNOWN] [END] — the /tmp rule (decided, round 4). For every entry of /tmp now
# that the listing TMP0 (taken at the step's start, LC_ALL=C sorted, one name a line) does not hold — less the names XRX
# matches (devres109's DR109_TMPX: this session's and the release suite's), the container's environment-manager-* logs,
# every path the file CARRY lists (the snapshot's carry: $SB and the start snapshot's entries) and every path the file
# KNOWN lists (already reported) — one line:
#   own <path> t=<epoch>        the step's: its owner one of UIDS, made at or after START (its birth time; its change time
#                               where the file system keeps none) and — given END — not after END, its name matching OWNRX
#                               (devres109's DR109_TMPOWN: the names the step's own processes use), a file, a folder or a
#                               symbolic link (never a socket or a FIFO), and neither held open nor used as a working folder
#                               by any live process
#   foreign <path> uid=<u> t=<epoch> type=<t> why=<the first test it failed: owner|before-start|after-end|name|type|inuse>
# A line "unread tmprule109" (status 1) where its inputs are not whole. Reads only; removes, moves and tars nothing.
tmprule109() {
  local t0="${1:-}" st="${2:-}" uids=" ${3:-} " own="${4:-}" x="${5:-}" carry="${6:-}" known="${7:-}" en="${8:-}" n e u b k why held
  case "$st" in ''|*[!0-9]*) echo "unread tmprule109"; return 1 ;; esac
  case "$en" in *[!0-9]*) echo "unread tmprule109"; return 1 ;; esac
  [ -f "$t0" ] && [ -n "$own" ] && [ -n "$x" ] || { echo "unread tmprule109"; return 1; }
  held="$(for e in /proc/[0-9]*; do ls -l "$e/cwd" "$e/fd" 2>/dev/null; done | grep -oE ' -> /tmp/[^/ ]+' | sed 's/^ -> //' | LC_ALL=C sort -u)"
  while IFS= read -r n; do
    [ -n "$n" ] || continue
    e="/tmp/$n"
    [ -e "$e" ] || [ -L "$e" ] || continue
    case "$n" in environment-manager-*) continue ;; esac
    grep -qE -- "$x" <<<"$e" && continue
    [ -n "$carry" ] && [ -f "$carry" ] && grep -qxF -- "$e" "$carry" && continue
    [ -n "$known" ] && [ -f "$known" ] && grep -qxF -- "$e" "$known" && continue
    u="$(stat -c %u -- "$e" 2>/dev/null)"; b="$(stat -c %W -- "$e" 2>/dev/null)"
    case "$b" in ''|0|-|*[!0-9]*) b="$(stat -c %Z -- "$e" 2>/dev/null)" ;; esac
    case "$b" in ''|*[!0-9]*) b=0 ;; esac
    k="$(stat -c %F -- "$e" 2>/dev/null | tr ' ' '_')"
    why=""
    case "$uids" in *" $u "*) ;; *) why="owner" ;; esac
    [ -n "$why" ] || [ "$b" -ge "$st" ] || why="before-start"
    [ -n "$why" ] || [ -z "$en" ] || [ "$b" -le "$en" ] || why="after-end"
    [ -n "$why" ] || grep -qE -- "$own" <<<"$n" || why="name"
    [ -n "$why" ] || case "$k" in regular_file|regular_empty_file|directory|symbolic_link) ;; *) why="type" ;; esac
    [ -n "$why" ] || ! grep -qxF -- "$e" <<<"$held" || why="inuse"
    if [ -z "$why" ]; then printf 'own %s t=%s\n' "$e" "$b"
    else printf 'foreign %s uid=%s t=%s type=%s why=%s\n' "$e" "${u:-?}" "$b" "${k:-?}" "$why"; fi
  done < <(LC_ALL=C comm -13 "$t0" <(ls -A /tmp | LC_ALL=C sort))
  return 0
}
devsnap109() {
  local DS109_DIR="${1:-}" DS109_P DS109_C DS109_DD DS109_V DS109_D DS109_F DS109_T DS109_ID="${DR109_STEP:-}" DS109_N DS109_S DS109_M DS109_L DS109_R DS109_FL
  [ -n "$DS109_DIR" ] && [ -d "$DS109_DIR" ] && [ -z "$(ls -A "$DS109_DIR" 2>/dev/null)" ] || { echo "devsnap109: the snapshot folder must be given, and empty ($DS109_DIR)"; exit 2; }
  [ -n "$DS109_ID" ] && [ -n "${DR109_REC:-}" ] && [ -d "$DR109_REC" ] || { echo "devsnap109: DR109_STEP and DR109_REC must be set (devres109's)"; exit 2; }
  [ -n "${DR109_TMPX:-}" ] && [ -n "${DR109_TMPOWN:-}" ] && [ -n "${DR109_TMPUIDS:-}" ] && [ -n "${DR109_START_EPOCH:-}" ] && [ -s "${DR109_TMP0:-/nonexistent}" ] \
    && [ -n "${DR109_WORK:-}" ] && [ -n "${DR109_KEEP:-}" ] || { echo "devsnap109: DR109_TMPX, DR109_TMPOWN, DR109_TMPUIDS, DR109_START_EPOCH, DR109_TMP0, DR109_WORK and DR109_KEEP must be set (devres109's) — no record is written"; exit 2; }
  [ ! -e "$DR109_REC/step-$DS109_ID.done" ] && [ ! -e "$DR109_REC/step-$DS109_ID.pending" ] || { echo "devsnap109: step $DS109_ID has a record already (done or pending) — a step is never run twice (MAP-rehearse §7.4)"; exit 2; }
  declare -F check >/dev/null || { echo "devsnap109: the harness's check() is not defined — no record is written"; exit 3; }
  # ── 0. the step's own outcome at the boundary, through the harness's own check ──
  DS109_T="${ROOTOUT109:-/root/dnb-${V109_EARLY:-5.18.109}}"
  check "$( [ -e "$DS109_T" ] && echo present || echo absent)" absent \
    "STEP109 $DS109_ID $DS109_T absent at the step's end — no tool of the release wrote outside the sandbox (repair-093.sh's default folder; every run here gives DNB_REPAIR_LOG_DIR); where present, read what wrote it before anything"
  # ── 1. the book ──
  declare -F sqx >/dev/null && sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
  # ── 2. the servers (devsnap108 44–58), the clock, then the servers stopped ──
  : > "$DS109_DIR/servers"
  for DS109_P in $(pgrep -f -- ' -S ' 2>/dev/null); do
    [ -d "/proc/$DS109_P" ] || continue
    DS109_C="$(tr '\0' '\n' < "/proc/$DS109_P/cmdline" 2>/dev/null)"
    if grep -qF -- "$SB" <<<"$DS109_C" || ls -l "/proc/$DS109_P/fd" 2>/dev/null | grep -qF -- "$SB"; then
      DS109_DD="$DS109_DIR/server.$DS109_P"; mkdir -p "$DS109_DD"
      cp "/proc/$DS109_P/cmdline" "$DS109_DD/argv"; cp "/proc/$DS109_P/environ" "$DS109_DD/env"
      readlink "/proc/$DS109_P/cwd" > "$DS109_DD/cwd"; readlink "/proc/$DS109_P/fd/1" > "$DS109_DD/out"; readlink "/proc/$DS109_P/fd/2" > "$DS109_DD/err"
      stat -c %u "/proc/$DS109_P" > "$DS109_DD/owner"; echo "$DS109_P" >> "$DS109_DIR/servers"
    fi
  done
  # the clock is read BEFORE the servers stop (fnow104 reads a file, not a server; the order only keeps the reading close to the tar)
  { declare -F fnow104 >/dev/null && fnow104; } > "$DS109_DIR/clock" 2>/dev/null
  for DS109_P in $(cat "$DS109_DIR/servers"); do kill "$DS109_P" 2>/dev/null; done
  sleep 2
  for DS109_P in $(cat "$DS109_DIR/servers"); do kill -9 "$DS109_P" 2>/dev/null; done
  # ── 3. /tmp (decided, round 4): the carry by rule — $SB and the start snapshot's entries still there — and every other
  #       entry made during the step read by tmprule109: the step's own never tarred (removed at EXIT by devres_tmpend), any
  #       other one FAIL naming it, never tarred, never removed ──
  ls -A /tmp | LC_ALL=C sort > "$DS109_DIR/tmp.after"
  { printf '%s\n' "$SB"
    [ -s "${DR109_SNAP:-/nonexistent}/tmp.new" ] && cat "$DR109_SNAP/tmp.new"
  } | grep -vE -- "$DR109_TMPX" | while IFS= read -r DS109_T; do [ -n "$DS109_T" ] && { [ -e "$DS109_T" ] || [ -L "$DS109_T" ]; } && printf '%s\n' "$DS109_T"; done | LC_ALL=C sort -u > "$DS109_DIR/tmp.new"
  DS109_R="$(tmprule109 "$DR109_TMP0" "$DR109_START_EPOCH" "$DR109_TMPUIDS" "$DR109_TMPOWN" "$DR109_TMPX" "$DS109_DIR/tmp.new")"
  sed -n 's/^own \([^ ]*\) .*$/\1/p' <<<"$DS109_R" > "$DS109_DIR/tmp.own"
  sed -n 's/^foreign \([^ ]*\) .*$/\1/p' <<<"$DS109_R" > "$DS109_DIR/tmp.foreign"
  DS109_FL="$(grep '^foreign ' <<<"$DS109_R" | sed 's/^foreign //' | paste -sd';' -)"
  [ ! -s "$DS109_DIR/tmp.own" ] || echo "  note  RH-NOTE STEP109 $DS109_ID /tmp: $(grep -c . "$DS109_DIR/tmp.own") entr(y/ies) made during the step by its own processes — not carried by the snapshot, removed at the step's EXIT (devres_tmpend): $(paste -sd' ' "$DS109_DIR/tmp.own")"
  check "$(case "$DS109_R" in 'unread tmprule109'*) echo unread ;; *) echo "${DS109_FL:-none}" ;; esac)" "none" \
    "STEP109 $DS109_ID /tmp at the boundary (decided, round 4): no entry made during the step but by the step's own processes (owner the harness's or the book's, made since the step began, a name the step's processes use, held by none) — any other is named here, never carried by the snapshot and never removed"
  # ── 4. the boundary note ──
  echo "  note  STEP109 $DS109_ID boundary: PASS=${PASS:-?} FAILN=${FAILN:-?} — this step $(( ${PASS:-0} - ${DR109_PASS0:-0} )) passed, $(( ${FAILN:-0} - ${DR109_FAILN0:-0} )) failed; the snapshot next"
  # ── 5. the shell (devsnap108 33–43); the EXIT trap without devres109's two tokens ──
  trap -p > "$DS109_DIR/trap.all"
  python3 -I - "$DS109_DIR/trap.all" "$DS109_DIR/trap.sh" <<'PY' || { echo "devsnap109: the EXIT trap does not hold devres109's two tokens exactly once each, devres_tmpend last ($(grep -c 'devres_keep' "$DS109_DIR/trap.all") devres_keep, $(grep -c 'devres_tmpend' "$DS109_DIR/trap.all") devres_tmpend) — no record is written"; exit 3; }
import sys
src, dst = sys.argv[1:3]
lines = open(src, encoding='utf-8').read().split('\n')
ex = [i for i, l in enumerate(lines) if l.startswith('trap -- ') and l.endswith(' EXIT')]
assert len(ex) == 1, ('EXIT traps', len(ex))
tok, tail = 'devres_keep; ', "; devres_tmpend' EXIT"
l = lines[ex[0]]
assert l.count(tok) == 1 and l.endswith(tail) and l.count('devres_tmpend') == 1, 'devres_keep once, devres_tmpend once and last'
assert sum(x.count('devres_keep') for x in lines) == 1 and sum(x.count('devres_tmpend') for x in lines) == 1, 'a token elsewhere'
m = l.replace(tok, '', 1)
m = m[:len(m) - len(tail)] + "' EXIT"
assert m.count('devres_') == 0 and len(m) == len(l) - len(tok) - len('; devres_tmpend') and m != "trap -- '' EXIT"
lines[ex[0]] = m
open(dst, 'w', encoding='utf-8').write('\n'.join(lines))
PY
  rm -f "$DS109_DIR/trap.all"
  set +o > "$DS109_DIR/setopts.sh"; shopt -p > "$DS109_DIR/shopt.sh"
  declare -f > "$DS109_DIR/funcs.sh"
  : > "$DS109_DIR/vars.sh"
  for DS109_V in $(compgen -v); do
    case "$DS109_V" in BASH|BASH_*|BASHOPTS|BASHPID|SHELLOPTS|PPID|UID|EUID|GROUPS|RANDOM|SRANDOM|SECONDS|LINENO|FUNCNAME|PIPESTATUS|HISTCMD|EPOCHREALTIME|EPOCHSECONDS|OPTIND|OPTARG|OPTERR|SHLVL|PWD|OLDPWD|COLUMNS|LINES|_|DS109_*|DR109_*|SEQ109_*|WT|SNAP2|DIRSTACK|HOSTNAME|HOSTTYPE|MACHTYPE|OSTYPE|IFS|PS1|PS2|PS4|COMP_WORDBREAKS|HISTFILE|HISTSIZE|HISTFILESIZE|MAILCHECK|TERM|RH109_*|REHEARSE_MEASURE109) continue ;; esac
    DS109_D="$(declare -p "$DS109_V" 2>/dev/null)" || continue
    DS109_F="$(awk '{print $2; exit}' <<<"$DS109_D")"; [[ "$DS109_F" == -*r* ]] && continue   # read-only: not restorable
    printf '%s\n' "$DS109_D" >> "$DS109_DIR/vars.sh"
  done
  # ── 6. the machinery's own folders never in the carry (round 3); then the tar of $SB and the carry ──
  DS109_M=""
  for DS109_V in "$DR109_WORK" "$DR109_KEEP" "$DS109_DIR" "$DR109_REC" "${DR109_ATT:-}" "${DR109_LOG:-}"; do
    [ -n "$DS109_V" ] || continue
    DS109_L="$(readlink -m -- "$DS109_V")"
    while IFS= read -r DS109_T; do
      [ -n "$DS109_T" ] || continue
      case "$DS109_L/" in "$(readlink -m -- "$DS109_T")"/*) DS109_M="$DS109_M $DS109_T:holds:$DS109_V" ;; esac
    done < "$DS109_DIR/tmp.new"
    case "$DS109_L/" in "$(readlink -m -- "$SB")"/*) DS109_M="$DS109_M $SB:holds:$DS109_V" ;; esac
  done
  [ -z "$DS109_M" ] || { echo "devsnap109: the snapshot would carry a folder of the machinery's own —$DS109_M — no record is written (round 3: a step's own files never enter a snapshot)"; exit 3; }
  grep -qxF -- "$SB" "$DS109_DIR/tmp.new" || { echo "devsnap109: the sandbox $SB is not on disk — no record is written"; exit 3; }
  tar --numeric-owner -cpPf "$DS109_DIR/files.tar" $(cat "$DS109_DIR/tmp.new") || { echo "devsnap109: the tar failed — no record is written"; exit 3; }
  # ── 7. where, clock, and the snapshot's own identity ──
  echo "SB=$SB" > "$DS109_DIR/where"
  [ -s "$DS109_DIR/clock" ] && grep -qxE '[0-9]{9,11}' "$DS109_DIR/clock" || { echo "devsnap109: the clock could not be read (fnow104) — no record is written"; exit 3; }
  printf '%s\n' "$DS109_ID" > "$DS109_DIR/step"; printf '%s\n' "${MODE109:-unset}" > "$DS109_DIR/mode"; printf '%s\n' "${SCRIPT_SOURCE109:-unset}" > "$DS109_DIR/source"
  date -u +%Y-%m-%dT%H:%M:%SZ > "$DS109_DIR/step.end"
  printf 'PASS=%s FAILN=%s FAIL_PRE109=%s\n' "${PASS:-?}" "${FAILN:-?}" "${FAIL_PRE109:-?}" > "$DS109_DIR/chain.counts"
  # ── 8. the step's PENDING record, atomically (seq109.sh finalizes it into step-<id>.done after the process exits) ──
  DS109_S="$(sha256sum < "${SRC109:-/nonexistent}" 2>/dev/null | cut -c1-64)"
  DS109_N="$DR109_REC/.step-$DS109_ID.pending.tmp"
  {
    printf 'STEP=%s\n' "$DS109_ID"
    printf 'MODE=%s\n' "${MODE109:-unset}"
    printf 'SCRIPT_SOURCE=%s\n' "${SCRIPT_SOURCE109:-unset}"
    printf 'PERSONA=%s\nSTATIC_GUARD=%s\n' "${PERSONA109:-unset}" "${VBM109:-unset}"
    printf 'PASS=%s\nFAILN=%s\nFAIL_PRE109=%s\n' "${PASS:-?}" "${FAILN:-?}" "${FAIL_PRE109:-unset}"
    printf 'STEP_PASSED=%s\nSTEP_FAILED=%s\n' "$(( ${PASS:-0} - ${DR109_PASS0:-0} ))" "$(( ${FAILN:-0} - ${DR109_FAILN0:-0} ))"
    printf 'START_UTC=%s\nEND_UTC=%s\n' "${DR109_START:-?}" "$(cat "$DS109_DIR/step.end")"
    printf 'HARNESS_SHA256=%s\n' "$(sha256sum < "$0" | cut -c1-64)"
    printf 'SCRIPT_SHA256=%s\n' "${DS109_S:-none}"
    [ "${DS109_S:-none}" = "${SCRIPT_SHA109:-}" ] || printf 'SCRIPT_CHANGED_SINCE_109_0A=%s\n' "${SCRIPT_SHA109:-unset}"
    printf 'SEQ109_SHA256=%s\n' "$( [ -n "${DR109_SEQ:-}" ] && [ -f "$DR109_SEQ" ] && sha256sum < "$DR109_SEQ" | cut -c1-64 || echo none)"
    printf 'DEVRES109_SHA256=%s\n' "$(sha256sum < "${DR109_SELF:-/nonexistent}" 2>/dev/null | cut -c1-64)"
    printf 'DEVSNAP109_SHA256=%s\n' "$(sha256sum < "${DR109_DEVSNAP:-/nonexistent}" 2>/dev/null | cut -c1-64)"
    if [ -n "${DR109_LOG:-}" ] && [ -f "$DR109_LOG" ]; then
      DS109_L="$(stat -c %s "$DR109_LOG")"   # the hash covers exactly these bytes, whatever is written after them
      printf 'LOG_BYTES_AT_BOUNDARY=%s\n' "$DS109_L"
      printf 'LOG_SHA256_AT_BOUNDARY=%s\n' "$(head -c "$DS109_L" "$DR109_LOG" | sha256sum | cut -c1-64)"
    else
      printf 'LOG_BYTES_AT_BOUNDARY=none\nLOG_SHA256_AT_BOUNDARY=none\n'
    fi
    printf 'SNAP_TAR_SHA256=%s\n' "$(sha256sum < "$DS109_DIR/files.tar" | cut -c1-64)"
    printf 'SNAP=%s\nSTARTED_FROM=%s\nSTARTED_FROM_STEP=%s\n' "$DS109_DIR" "$(basename "${DR109_SNAP:-?}")" "$(cat "${DR109_SNAP:-/nonexistent}/step" 2>/dev/null || echo snap2)"
    printf 'CLOCK=%s\n' "$(cat "$DS109_DIR/clock")"
    printf 'TMP_CARRIED=%s\nTMP_OWN=%s\nTMP_FOREIGN=%s\n' "$(grep -c . "$DS109_DIR/tmp.new")" "$(grep -c . "$DS109_DIR/tmp.own")" "$(grep -c . "$DS109_DIR/tmp.foreign")"
  } > "$DS109_N" && mv -f "$DS109_N" "$DR109_REC/step-$DS109_ID.pending" || { echo "devsnap109: the pending record could not be written"; exit 3; }
  echo "devsnap109: step $DS109_ID — $(cat "$DS109_DIR/chain.counts"); $(wc -l < "$DS109_DIR/servers") server(s); files.tar $(du -h "$DS109_DIR/files.tar" | cut -f1); /tmp entries carried $(wc -l < "$DS109_DIR/tmp.new"), the step's own $(wc -l < "$DS109_DIR/tmp.own") (removed at EXIT), other $(wc -l < "$DS109_DIR/tmp.foreign") (each a FAIL above); pending record $DR109_REC/step-$DS109_ID.pending (seq109.sh makes it the .done once this process has exited)"
  exit 0
}
