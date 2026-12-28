# devsnap109.sh — the step boundary of 5.18.109's rehearsal (wip/derive-5.18.109/rehearsal/MAP-rehearse.md §7.1), for the
# development runs and the record alike. Sourced by devres109.sh, never run on its own: it defines devsnap109, which
# devres109 calls once the step's own text has run to the next "# ══ STEP109 <id> ══" line (or, in part 2, once the 109
# cut's piece for the step has been sourced). devsnap109 writes the step's snapshot and its record, then exits 0:
#   0. the step's own outcome at the boundary: /root/dnb-5.18.109 (repair-093.sh's default folder — every run here gives
#      DNB_REPAIR_LOG_DIR) read through the harness's OWN check, so that a FAIL there is counted and lands in the harness's
#      failure list and files like any other (round 1 finding 14), and an absent folder is a pass;
#   1. the book checkpointed (sqx, the chain's own reader);
#   2. the shell — options, shopt, functions and every variable but the specials, the read-only ones and the machinery's
#      own (DS109_*, DR109_*), and every RH109_* (the step's inputs: RH109_MODE, RH109_SCRIPT, RH109_SCRIPT_SHA256,
#      RH109_STEP, RH109_RESTORED, RH109_H12PROOF, RH109_CLK0 — each given afresh to the next step, never restored over its
#      environment) and REHEARSE_MEASURE109 — devsnap108's rule (wip/rehearsal-5.18.108/dev/devsnap108.sh 33–43, copied);
#      the traps with the EXIT trap as the CHAIN set it: devres109 wrapped it in "devres_keep; …", and that one token is
#      taken out here, asserted exactly once wherever it sits (round 1 finding 5), so the snapshot holds the chain's trap
#      (cleanup109 first after step 109.0) and the next devres109 wraps it once again — never a wrapper per step;
#   3. each server process naming $SB — argv, env, cwd, out, err, owner — recorded, then stopped (devsnap108 44–58, copied);
#   4. $SB and the /tmp entries the chain made (the start snapshot's list, those still there, and any the step made),
#      tarred with numeric owners (devsnap108 59–64, re-pointed);
#   5. where (SB), clock (the sandbox clock's reading now, fnow104 — devres109 resumes it at this reading plus 60 s), and
#      the snapshot's own identity: step (this step's id), mode (dev or record) and source (interim or committed) — what
#      devres109 asserts before it starts the next step from here (round 1 finding 12);
#   6. $DR109_REC/step-<id>.done, written to a temporary name and renamed: MODE, SCRIPT_SOURCE, PASS, FAILN, FAIL_PRE109,
#      the step's own passed and failed counts, its start and end UTC, the sha256 of the harness, of the script under
#      rehearsal (re-read now, and said where it differs from the one 109-0a read), of the step's log as it stands at the
#      boundary (LOG_SHA256_AT_BOUNDARY — the log grows after it: seq109.sh appends LOG_SHA256_FINAL once the step's
#      process has exited) and of the snapshot's tar, the snapshot it started from and that snapshot's step;
#   7. exit 0 (the harness's own EXIT trap runs after, as at any exit: the snapshot is taken first).
# Records and snapshots go where devres109 was told (DR109_REC, DR109_OUT): outside the worktree, which devres109 asserts.
devsnap109() {
  local DS109_DIR="${1:-}" DS109_P DS109_C DS109_DD DS109_V DS109_D DS109_F DS109_T DS109_ID="${DR109_STEP:-}" DS109_N DS109_S
  [ -n "$DS109_DIR" ] && [ -d "$DS109_DIR" ] && [ -z "$(ls -A "$DS109_DIR" 2>/dev/null)" ] || { echo "devsnap109: the snapshot folder must be given, and empty ($DS109_DIR)"; exit 2; }
  [ -n "$DS109_ID" ] && [ -n "${DR109_REC:-}" ] && [ -d "$DR109_REC" ] || { echo "devsnap109: DR109_STEP and DR109_REC must be set (devres109's)"; exit 2; }
  [ ! -e "$DR109_REC/step-$DS109_ID.done" ] || { echo "devsnap109: step $DS109_ID has a record already — a step is never run twice (MAP-rehearse §7.4)"; exit 2; }
  declare -F check >/dev/null || { echo "devsnap109: the harness's check() is not defined — no record is written"; exit 3; }
  # ── 0. the step's own outcome at the boundary, through the harness's own check ──
  DS109_T="${ROOTOUT109:-/root/dnb-${V109_EARLY:-5.18.109}}"
  check "$( [ -e "$DS109_T" ] && echo present || echo absent)" absent \
    "STEP109 $DS109_ID $DS109_T absent at the step's end — no tool of the release wrote outside the sandbox (repair-093.sh's default folder; every run here gives DNB_REPAIR_LOG_DIR); where present, read what wrote it before anything"
  echo "  note  STEP109 $DS109_ID boundary: PASS=${PASS:-?} FAILN=${FAILN:-?} — this step $(( ${PASS:-0} - ${DR109_PASS0:-0} )) passed, $(( ${FAILN:-0} - ${DR109_FAILN0:-0} )) failed; the snapshot next"
  # ── 1. the book ──
  declare -F sqx >/dev/null && sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
  # ── 2. the shell (devsnap108 33–43); the EXIT trap without devres109's wrapper ──
  trap -p > "$DS109_DIR/trap.all"
  python3 -I - "$DS109_DIR/trap.all" "$DS109_DIR/trap.sh" <<'PY' || { echo "devsnap109: the EXIT trap does not hold devres109's wrapper exactly once ($(grep -c 'devres_keep' "$DS109_DIR/trap.all") occurrence(s)) — no record is written"; exit 3; }
import sys
src, dst = sys.argv[1:3]
lines = open(src, encoding='utf-8').read().split('\n')
ex = [i for i, l in enumerate(lines) if l.startswith('trap -- ') and l.endswith(' EXIT')]
assert len(ex) == 1, ('EXIT traps', len(ex))
tok = 'devres_keep; '
l = lines[ex[0]]
assert l.count(tok) == 1 and sum(x.count('devres_keep') for x in lines) == 1, l.count(tok)
m = l.replace(tok, '', 1)
assert m.count('devres_keep') == 0 and len(m) == len(l) - len(tok)
lines[ex[0]] = m
open(dst, 'w', encoding='utf-8').write('\n'.join(lines))
PY
  rm -f "$DS109_DIR/trap.all"
  set +o > "$DS109_DIR/setopts.sh"; shopt -p > "$DS109_DIR/shopt.sh"
  declare -f > "$DS109_DIR/funcs.sh"
  : > "$DS109_DIR/vars.sh"
  for DS109_V in $(compgen -v); do
    case "$DS109_V" in BASH|BASH_*|BASHOPTS|BASHPID|SHELLOPTS|PPID|UID|EUID|GROUPS|RANDOM|SRANDOM|SECONDS|LINENO|FUNCNAME|PIPESTATUS|HISTCMD|EPOCHREALTIME|EPOCHSECONDS|OPTIND|OPTARG|OPTERR|SHLVL|PWD|OLDPWD|COLUMNS|LINES|_|DS109_*|DR109_*|DIRSTACK|HOSTNAME|HOSTTYPE|MACHTYPE|OSTYPE|IFS|PS1|PS2|PS4|COMP_WORDBREAKS|HISTFILE|HISTSIZE|HISTFILESIZE|MAILCHECK|TERM|RH109_*|REHEARSE_MEASURE109) continue ;; esac
    DS109_D="$(declare -p "$DS109_V" 2>/dev/null)" || continue
    DS109_F="$(awk '{print $2; exit}' <<<"$DS109_D")"; [[ "$DS109_F" == -*r* ]] && continue   # read-only: not restorable
    printf '%s\n' "$DS109_D" >> "$DS109_DIR/vars.sh"
  done
  # ── 3. the servers (devsnap108 44–58) ──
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
  # ── 4. the files: $SB and the chain's /tmp entries (devsnap108 59–64): the start snapshot's list, those still there, and
  #       the entries made since devres109 unpacked (its listing), less this session's and the release suite's by name ──
  ls -A /tmp | sort > "$DS109_DIR/tmp.after"
  { [ -s "${DR109_SNAP:-/nonexistent}/tmp.new" ] && cat "$DR109_SNAP/tmp.new"
    [ -s "${DR109_TMP0:-/nonexistent}" ] && comm -13 "$DR109_TMP0" "$DS109_DIR/tmp.after" | grep -v '^$' | sed 's#^#/tmp/#'
  } | grep -vE '^/tmp/(claude-|environment-manager-|cc-socks$|code-sign$|codesign-|dn-test-vaults\.|dn_fu_|dn_intake_|bk-tb2-|php[A-Za-z0-9]{6}$)' \
    | while IFS= read -r DS109_T; do [ -e "$DS109_T" ] && printf '%s\n' "$DS109_T"; done | LC_ALL=C sort -u > "$DS109_DIR/tmp.new"
  tar --numeric-owner -cpPf "$DS109_DIR/files.tar" "$SB" $(cat "$DS109_DIR/tmp.new") || { echo "devsnap109: the tar failed — no record is written"; exit 3; }
  # ── 5. where, clock, and the snapshot's own identity ──
  echo "SB=$SB" > "$DS109_DIR/where"
  [ -s "$DS109_DIR/clock" ] && grep -qxE '[0-9]{9,11}' "$DS109_DIR/clock" || { echo "devsnap109: the clock could not be read (fnow104) — no record is written"; exit 3; }
  printf '%s\n' "$DS109_ID" > "$DS109_DIR/step"; printf '%s\n' "${MODE109:-unset}" > "$DS109_DIR/mode"; printf '%s\n' "${SCRIPT_SOURCE109:-unset}" > "$DS109_DIR/source"
  date -u +%Y-%m-%dT%H:%M:%SZ > "$DS109_DIR/step.end"
  printf 'PASS=%s FAILN=%s FAIL_PRE109=%s\n' "${PASS:-?}" "${FAILN:-?}" "${FAIL_PRE109:-?}" > "$DS109_DIR/chain.counts"
  # ── 6. the step's record, atomically ──
  DS109_S="$(sha256sum < "${SRC109:-/nonexistent}" 2>/dev/null | cut -c1-64)"
  DS109_N="$DR109_REC/.step-$DS109_ID.done.tmp"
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
    printf 'LOG_SHA256_AT_BOUNDARY=%s\n' "$( [ -n "${DR109_LOG:-}" ] && [ -f "$DR109_LOG" ] && sha256sum < "$DR109_LOG" | cut -c1-64 || echo none)"
    printf 'SNAP_TAR_SHA256=%s\n' "$(sha256sum < "$DS109_DIR/files.tar" | cut -c1-64)"
    printf 'SNAP=%s\nSTARTED_FROM=%s\nSTARTED_FROM_STEP=%s\n' "$DS109_DIR" "$(basename "${DR109_SNAP:-?}")" "$(cat "${DR109_SNAP:-/nonexistent}/step" 2>/dev/null || echo snap2)"
    printf 'CLOCK=%s\n' "$(cat "$DS109_DIR/clock")"
  } > "$DS109_N" && mv -f "$DS109_N" "$DR109_REC/step-$DS109_ID.done" || { echo "devsnap109: the record could not be written"; exit 3; }
  echo "devsnap109: step $DS109_ID — $(cat "$DS109_DIR/chain.counts"); $(wc -l < "$DS109_DIR/servers") server(s); files.tar $(du -h "$DS109_DIR/files.tar" | cut -f1); /tmp entries $(wc -l < "$DS109_DIR/tmp.new"); record $DR109_REC/step-$DS109_ID.done"
  exit 0
}
