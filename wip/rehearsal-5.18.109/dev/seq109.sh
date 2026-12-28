#!/usr/bin/env bash
# seq109.sh — 5.18.109's rehearsal, step by step, each step ALONE (wip/derive-5.18.109/rehearsal/MAP-rehearse.md §7.1–§7.4;
# known limit 6), development and record alike. A trial must not overlap the release suite (suite_resume.sh), the scheduled
# same-window cashbook check (cut109/cashbook_window.sh), any test run, another rehearsal or a deploy script: each step waits
# for quiet first, and while anything of BUSYRX runs beside it its /tmp sweep removes nothing and the step is not finalized. Launch it detached, so that a session's end does not end it — the output
# file lies directly in RH109_HOME, which exists before the launch (round 3: <mode>/ is made by seq109 itself, too late for
# the launching shell's redirect):
#   mkdir -p <RH109_HOME>
#   RH109_HOME=<rh109 folder> SNAP2=<snap2> WT=<the chain's worktree> [RH109_SCRIPT=… RH109_SCRIPT_SHA256=…] \
#     setsid -f nohup bash seq109.sh dev|record >> <RH109_HOME>/seq109-<mode>.out 2>&1 < /dev/null
# To stop it cleanly between steps: create <RH109_HOME>/<mode>/STOP — it is read before every step and while waiting for
# quiet, and the sequence then ends with exit 0, nothing of the next step begun; remove the file and launch again to resume.
# (SIGTERM is logged and ignored — a chain's cleanup may kill a recycled pid — and SIGHUP is ignored: the STOP file is the
# way to stop it.) Two more forms, each doing that one thing and nothing else, each refused while a sequence of the mode
# holds its lock:
#   RH109_HOME=<rh109 folder> bash seq109.sh dev --recover-hand <its attempt file>
#       a hand run of devres109.sh (the measuring run, H12's proof), once it has ended — normally (its attempt file is then
#       filed and nothing of it is left to move: "nothing of the attempt left") or not (a reboot, a kill) — recovered by the
#       same rule as an interrupted step below; refused while a rehearsal, a test runner or a deploy script that is not
#       the attempt's own runs (each named);
#   RH109_HOME=<rh109 folder> SNAP2=<snap2> WT=<worktree> bash seq109.sh dev --retry <id>
#       (development only, round 4) a re-trial of step <id> after an edit, committed: the records of <id> and of every
#       later step (.done, logs, out/ copies, attempt files) moved into logs/retried-<n>/, each kept run evidence kept as
#       keep-<step>.retried-<n> (never deleted), those steps' snapshots removed (said); refused unless <id>'s start
#       snapshot is still kept — development keeps snap2, P2.6's and the LATEST TWO done steps' (round 4), so the latest
#       done step, or the next, can always be re-tried; an earlier one means a re-trial from P2.6 (--retry 109.0) or snap2
#       (--retry P2.1). Then launch the sequence as above: it resumes at <id>.
# WHERE (round 4): RH109_HOME defaults to /home/user/rh109 — outside the worktree, outside /tmp, outside every session
# scratchpad. In record mode an RH109_HOME or SNAP2 under a session scratchpad (/tmp/claude-*: "a reboot or routine
# cleanup can clear it") is REFUSED; in development it is said in the status. So, once, before the record (about 2.2 GB;
# measure df first — each step snapshot is about 2.5 GB, and the record keeps snap2, P2.6's and the latest done step's):
#   mkdir -p /home/user/rh109 && cp -a <scratchpad>/b108rh/snap2 /home/user/rh109/snap2   (then SNAP2=/home/user/rh109/snap2)
# RH109_HOME must lie outside the worktree (decided, round 2: nothing is written into the worktree while the sequence
# runs), and outside every /tmp entry a snapshot reads (devres109 asserts it for every folder it is given). Under it, one
# folder a mode — dev/ and record/ — each holding snaps/, rec/ (the step records), logs/, out/ (each record and its log's
# tail, the files post109.sh copies), att/ (the attempt files), run-<UTC>-<pid>/ (this sequence's copy of itself and of the
# machinery) and seq109.status; interrupted attempts go to attempts/.
# PRECONDITION and ORDER (round 3). devres109 forwards the sandbox's clone to the chain's worktree WT (the R snap2 names),
# which must be clean and on a branch the clone can fast-forward to — in development mode too. So WT is moved to
# 5.18.109's branch and the draft harness (scripts/harness/deploy-5.18.109/: rehearse.sh, rh109q.py, rh109-seed.php,
# rh109-read.php) and this machinery (wip/rehearsal-5.18.109/dev/: devres109.sh, devsnap109.sh, seq109.sh, post109.sh)
# are COMMITTED there before the first development step, and every later edit is committed before the next development
# trial. The order: part 2 in development (this sequence, dev, on the interim build: it stops before 109.0) → the
# measuring run by hand from dev/snaps/P2.6 → persona109.py --dry-run, persona109.py, derive twice, commit → development
# trials of 109.0, A1 … Z (this sequence again, dev; each step's edits committed before its trial; a step already
# recorded is re-tried with --retry <id> above) → VB109_WANT and VBX109_WANT written from the readers' output on the final
# script, commit → the record (this sequence, record: part 2, then part 3) → post109.sh record.
# The steps, in §7.2's order: part 2 — P2.1 … P2.6 (5.18.108's own sections through the 109 cut, from snap2), then part 3 —
# 109.0 (109-0, 109-infra, 109-pre, S0), A1, A1b, A2, A3, B1, B2, B2b, B3, B4, C, C2, D, E, F, F2, G, H1, H2, H2b, I, Z.
# For each:
#   - a step whose record ($REC/step-<id>.done) exists is skipped: it is never run again, whatever its FAILs (§7.4) — in
#     development only --retry moves a record aside;
#   - before it, an attempt whose devres109 still runs (an orphan step a killed sequence left) is waited for, named at once
#     and every ten minutes; then an interrupted attempt of any step is RECOVERED (round 4: before the wait for quiet, so
#     that its own orphans — which match that wait's patterns — are stopped by the rule below instead of being waited on); then quiet:
#     nothing else runs — no rehearsal (any …/rehearse.sh, devres109), no tests/run.sh or php test_*.php, no release-suite
#     runner (suite_resume.sh, suite_pass.sh), and no process matching deploy-5\.18\.[0-9]+\.sh (the owner's tools refuse
#     while one does: §1 fact 8) — two quiet minutes in a row; what it waits on is named in the status at once and every
#     ten minutes. Every pattern is written so that it cannot match its own text ([x] classes), as seq108's were;
#   - each step runs in a SESSION of its own (setsid; devres109 asserts it leads it), with GIT_OPTIONAL_LOCKS=0; while it
#     runs, once a minute, any process of those patterns that is neither the step's (it or a descendant) nor this
#     sequence's is named in the status — in a record the step's record is then NOT finalized (round 4: it ran beside
#     something), in development it is said;
#   - development: part 2 runs on the interim build (RH109_SCRIPT and RH109_SCRIPT_SHA256, passed through to the steps)
#     before the script is derived and committed; the sequence STOPS before 109.0 while partT records no PERSONA
#     measurement — the measuring run comes next, by hand, from P2.6's snapshot (devres109.sh's header) — and a later start
#     resumes at 109.0 (on the committed script once RH109_SCRIPT is no longer given). No step waits on another;
#   - THE RECORD WINDOW (decided, round 3): devsnap109 writes the step's record as step-<id>.pending at the boundary; once
#     the step's process has exited NORMALLY — no signal, its sandbox gone, no recorded server left; any process of its
#     own session still alive stopped and named — and no process still holds its log open, this script appends LOG_SHA256_FINAL, LOG_LINES_FINAL,
#     LOG_BYTES_FINAL and EXIT_STATUS to it and renames it step-<id>.done, as the very last act of the record — and ONLY
#     where (round 4) the exit status is 0, the step's EXIT sweep of /tmp ran (TMPEND in its attempt file), nothing made
#     after the boundary was reported foreign by it or is found by this script's own reading of /tmp by the same rule
#     (devsnap109.sh's tmprule109; an entry of the step's own still there is removed and said), and — in a record — no
#     foreign process was seen beside it and none of its own session outlived it (each stopped and named either way; in
#     development each is said and the record finalized all the same). Otherwise the .pending is moved aside as logs/step-<id>.pending-<why>-<n>, the
#     reason said, and the step is handled as a stop below: it runs again whole at a later start. A step.pending found at a
#     start is an attempt interrupted inside the window: moved aside (logs/step-<id>.pending-attempt-<n>, with the debris a
#     cut write leaves — step-<id>.pending.fin, .step-<id>.pending.tmp), and the step runs again WHOLE. What follows a .done
#     (the attempt file filed, the out/ copies, a snapshot pruned, the keep removed) is redone idempotently whenever a
#     recorded step is met at a start;
#   - an INTERRUPTED step (a reboot, a SIGKILL, an OOM kill — exit status 128 or more, or its sandbox or a recorded server
#     still there after it ended — while this script lives or not): its attempt file is KEPT
#     (round 3), and the next start RECOVERS it before anything else, by its attempt file alone: in the SAME BOOT only
#     (round 4: BOOT_ID; a pid recorded under another boot is never signalled) its recorded servers (pid AND start time)
#     and the processes of its own session that started with or after it (its session id; devres109 led it) are stopped,
#     each named; any OTHER process naming its sandbox or its machinery's run folder stops the sequence (named, never
#     killed — a process the step put into a session of its own, as script(1) and run109's setsid -w do, ends here and is
#     stopped by hand); then its sandbox, its start snapshot's /tmp entries and the /tmp entries the RULE proves its own —
#     its owners, made between its start and its last sign of life (its log's or its attempt file's last change, plus two
#     minutes), a name its processes use, a file, folder or link held by no process — are moved aside under
#     $RH109_HOME/attempts/<mode>-<step>-<n>/ with its keep and its attempt file, each named; every other new /tmp entry is
#     named as NOT the attempt's and left; its partial log is kept as step-<id>.attempt-<n>.log, never a result; and the
#     step runs again WHOLE from its start snapshot (§7.4). A start snapshot's sandbox or /tmp entry found on disk with NO
#     attempt file is a leftover, never taken for an attempt: said, and the sequence stops;
#   - a step that STOPS without a record and was not interrupted (a placeholder's exit 70, a guard's refusal, a refused
#     finalize): its log is renamed at once step-<id>.stopped-<n>.log (rc and last line in the status), its attempt file
#     filed beside it, its keep kept as keep-<id>.stopped-<n> (removed for a placeholder: nothing of the step ran), and the
#     sequence STOPS — a later step needs this one's snapshot;
#   - snapshots kept: snap2, P2.6's (snap3: where the measuring run and H12's proof start — kept always, decided), the one
#     being written, and the latest done step's — in development the latest TWO (round 4: --retry); any other is deleted
#     once a newer step's record exists;
#   - a recorded step's run evidence (keep-<id>: devres_keep's copy, without the Git trees) is kept when its record counts
#     a FAIL (round 3), and removed otherwise; a keep-<id> found before a step's run is never deleted (round 4): it is kept
#     as keep-<id>.prev-<n>;
#   - each step's record and the tail of its log go to $BASE/out/ (the tail rewritten whenever it differs, through a
#     temporary name) — never into the worktree; post109.sh copies them into wip/rehearsal-5.18.109/record/<mode>/ after
#     the last step, for the engineer to commit (this script commits nothing).
# This script runs from a COPY of itself (round 3: bash reads a running script as it goes, so an edit or a checkout of the
# worktree's copy would change the running loop): at start it copies itself and the machinery (devres109.sh, devsnap109.sh)
# into $BASE/run-<UTC>-<pid>/ and execs the copy (the folder is removed again where the lock is refused). The harness and
# its helpers are read from the worktree at every step. It reads devsnap109.sh's tmprule109 (the one /tmp rule).
# record mode: the record (§7.3 item 5) — on the committed script, harness AND machinery, declared before it starts: this
# file itself byte for byte the worktree's committed wip/rehearsal-5.18.109/dev/seq109.sh (round 4: refused before its copy
# otherwise), the worktree clean, its scripts/deploy-5.18.109.sh and harness committed, the declaration ($REC/declared.txt:
# the commit, the harness's and the script's sha256, the sha256 of seq109.sh, devres109.sh and devsnap109.sh as copied,
# snap2, the start) written before the first step and compared at every later start; and BEFORE EVERY STEP the worktree
# clean again, at the declared commit, and snap2 the declared one. Every status read of the worktree skips git's optional
# index lock (GIT_OPTIONAL_LOCKS=0). REHEARSE_MEASURE109 and RH109_H12PROOF are refused: those runs are made by hand, never
# by the sequence; RH109_SCRIPT is refused in record mode. Development records and snapshots never serve the record.
set -u
MODE="${1:-}"; case "$MODE" in dev|record) ;; *) echo "seq109: dev|record [--recover-hand <attempt file> | --retry <step>]"; exit 64 ;; esac
HANDATT=""; RETRY=""
case "${2:-}" in
  '') ;;
  --recover-hand) HANDATT="${3:-}"; [ -n "$HANDATT" ] && [ -f "$HANDATT" ] || { echo "seq109: --recover-hand takes a hand run's attempt file (devres109's DR109_ATT)"; exit 64; } ;;
  --retry) RETRY="${3:-}"; [ -n "$RETRY" ] || { echo "seq109: --retry takes a step id"; exit 64; } ;;
  *) echo "seq109: unknown option '${2}' (dev|record [--recover-hand <attempt file> | --retry <step>])"; exit 64 ;;
esac
RH109_HOME="${RH109_HOME:-/home/user/rh109}"
mkdir -p "$RH109_HOME" || { echo "seq109: $RH109_HOME could not be made"; exit 2; }
RH109_HOME="$(cd "$RH109_HOME" && pwd -P)"
STEPS="P2.1 P2.2 P2.3 P2.4 P2.5 P2.6 109.0 A1 A1b A2 A3 B1 B2 B2b B3 B4 C C2 D E F F2 G H1 H2 H2b I Z"
BASE="$RH109_HOME/$MODE"; SNAPS="$BASE/snaps"; REC="$BASE/rec"; LOGS="$BASE/logs"; OUTD="$BASE/out"; ATT="$BASE/att"; ST="$BASE/seq109.status"
mkdir -p "$SNAPS" "$REC" "$LOGS" "$OUTD" "$ATT" "$RH109_HOME/attempts" || { echo "seq109: $BASE could not be made"; exit 2; }
say() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >> "$ST"; }
kv() { sed -n "s/^$2=//p" "$1" 2>/dev/null | tail -n1; }
num() { case "${1:-}" in ''|*[!0-9]*) echo x ;; *) echo "$1" ;; esac; }
statf() { sed -E 's/^.*\) //' "/proc/$1/stat" 2>/dev/null | awk -v f="$2" '{print $f}'; }   # statf PID N — /proc/<pid>/stat's field N+2 (after comm)
ticks() { statf "$1" 20; }   # its start time (field 22)
sidof() { statf "$1" 4; }    # its session (field 6)
bootid() { cat /proc/sys/kernel/random/boot_id 2>/dev/null; }
alive() { [ -n "${1:-}" ] && [ -n "${2:-}" ] && [ "$(ticks "$1")" = "$2" ] && [ "$(statf "$1" 1)" != Z ]; }   # alive PID TICKS — that very process, not a zombie
sameboot() { [ -n "$(kv "$1" BOOT_ID)" ] && [ "$(kv "$1" BOOT_ID)" = "$(bootid)" ]; }                            # sameboot ATT
stamp() { date -u +%Y%m%dT%H%M%SZ; }
# the patterns of "something else runs" — written so that none matches its own text ([x] classes)
BUSYRX='scripts/harness/[^ ]+/rehearse[.]sh|devres10[9][.]sh|tests/run[.]sh|php test_[a-z0-9_]+[.]php|suite_resum[e][.]sh|suite_pas[s][.]sh|deploy-5[.]18[.][0-9]+[.]s[h]'
busy() { pgrep -f -- "$BUSYRX" >/dev/null; }
busylist() { pgrep -af -- "$BUSYRX" 2>/dev/null | while read -r p a; do printf '%s ticks=%s %s\n' "$p" "$(ticks "$p")" "${a:0:140}"; done; }   # "pid ticks= args" a line
durable() {   # durable NAME PATH — round 4: never a session scratchpad in a record; said in development
  case "$(readlink -m -- "$2")/" in
    /tmp/claude-*)
      if [ "$MODE" = record ]; then echo "seq109: $1 ($2) lies under a session scratchpad, which a reboot or routine cleanup can clear — the record's folders are durable (/home/user/rh109: this file's header)"; exit 2; fi
      say "WARNING: $1 ($2) lies under a session scratchpad — fine for a development trial; the record refuses it (/home/user/rh109)" ;;
  esac
}
durable RH109_HOME "$RH109_HOME"
SELF="$(readlink -f -- "${BASH_SOURCE[0]}")"
# tmprule109, the one /tmp rule (devsnap109.sh's): from this copy's folder once running, from beside this file before
SNAPDEF="$(dirname "$SELF")/devsnap109.sh"
# members ATT — the live processes PROVABLY the attempt's own (round 4): of its session (devres109 led it), started with or
# after its devres109, in the same boot — "pid ticks args" a line; nothing where the boot differs or it led no session
members() {
  local a="$1" sid dt p t
  sameboot "$a" && [ "$(kv "$a" SID_LEADER)" = yes ] || return 0
  sid="$(kv "$a" SID)"; dt="$(kv "$a" DEVRES_TICKS)"
  case "$sid" in ''|*[!0-9]*) return 0 ;; esac
  case "$dt" in ''|*[!0-9]*) return 0 ;; esac
  for p in /proc/[0-9]*; do
    p="${p#/proc/}"; [ "$p" != "$$" ] || continue
    [ "$(sidof "$p")" = "$sid" ] || continue
    t="$(ticks "$p")"; [ -n "$t" ] && [ "$t" -ge "$dt" ] && [ "$(statf "$p" 1)" != Z ] || continue
    printf '%s %s %s\n' "$p" "$t" "$(tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null | cut -c1-140)"
  done
}
# stopmembers ATT — its own session's live processes (members) stopped, TERM then KILL by pid AND start time; their list
# printed ('; '-joined), nothing where none lives
stopmembers() {
  local m p t o
  m="$(members "$1")"; [ -n "$m" ] || return 0
  while read -r p t o; do kill "$p" 2>/dev/null; done <<<"$m"
  sleep 2 9>&-
  while read -r p t o; do alive "$p" "$t" && kill -9 "$p" 2>/dev/null; done <<<"$m"
  paste -sd';' - <<<"$m"
}
# recover_one ATT NAME — one attempt, by its attempt file (round 4): refused while its devres109 still runs; in the same boot
# its recorded servers and its own session's processes stopped (pid AND start time; never any other process); any other
# process naming its sandbox or its run folder's devres109.sh stops the sequence (named, never killed); then its sandbox,
# its start snapshot's /tmp entries and the /tmp entries tmprule109 proves its own within [its start, its last sign of life]
# moved, with its keep (where it lies under RH109_HOME) and the attempt file, into attempts/NAME-<n>/ — each named; every
# other new /tmp entry named as not the attempt's and left. 0 recovered, 1 the sequence must stop (said).
recover_one() {
  local a="$1" nm="$2" s start sbx keep run p t m o last f lst rr left="" n dest e moved=0 names=""
  s="$(kv "$a" STEP)"; start="$(kv "$a" SNAP)"; sbx="$(kv "$a" SB)"; keep="$(kv "$a" KEEP)"; run="$(kv "$a" RUN)"
  [ -n "$s" ] && [ -n "$sbx" ] || { say "recovery: the attempt file $a names no step or no sandbox — STOPPED, nothing touched"; return 1; }
  declare -F tmprule109 >/dev/null || { say "recovery: tmprule109 is not defined ($SNAPDEF) — STOPPED, nothing touched"; return 1; }
  if sameboot "$a"; then
    if alive "$(kv "$a" DEVRES_PID)" "$(kv "$a" DEVRES_TICKS)"; then say "step $s: the attempt $(basename "$a") is still running (devres109 pid $(kv "$a" DEVRES_PID), its start time matching) — STOPPED, nothing touched"; return 1; fi
    while read -r p t; do
      alive "$p" "$t" || continue
      kill "$p" 2>/dev/null; sleep 2 9>&-; alive "$p" "$t" && kill -9 "$p" 2>/dev/null
      say "step $s: the interrupted attempt's own server $p (recorded at its fork with its start time) stopped"
    done < <(sed -n 's/^SERVER=//p' "$a")
    m="$(stopmembers "$a")"
    [ -z "$m" ] || say "step $s: the interrupted attempt's own session $(kv "$a" SID) — its process(es) started with or after it in this boot — stopped: $m"
  else
    say "step $s: the attempt ran in another boot (its BOOT_ID $(kv "$a" BOOT_ID), this one $(bootid)) — none of its recorded pids is this boot's: nothing signalled"
  fi
  o="$( { pgrep -f -- "$sbx"; [ -z "$run" ] || pgrep -f -- "$run/devres109.sh"; } 2>/dev/null | grep -vx "$$" | sort -u | while read -r p; do printf '%s %s\n' "$p" "$(tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null | cut -c1-120)"; done | paste -sd';' -)"
  [ -z "$o" ] || { say "step $s: process(es) still name the sandbox $sbx or the run folder ${run:-?} and are not provably the attempt's — $o — STOPPED; read what they are, stop them by hand, then start again"; return 1; }
  last=0; for f in "$(kv "$a" LOG)" "$a"; do [ -n "$f" ] && [ -e "$f" ] || continue; t="$(stat -c %Y -- "$f")"; [ "$t" -gt "$last" ] && last="$t"; done
  last=$((last + 120))
  lst="$(mktemp -p "$BASE")" || { say "step $s: no list file could be made — STOPPED"; return 1; }
  { printf '%s\n' "$sbx"; [ -z "$start" ] || grep -v '^/tmp/environment-manager-' "$start/tmp.new" 2>/dev/null; } | awk 'NF && !seen[$0]++' > "$lst"
  if [ -n "$(kv "$a" TMPUIDS)" ]; then
    rr="$(tmprule109 "$(kv "$a" TMP0)" "$(kv "$a" START_EPOCH)" "$(kv "$a" TMPUIDS)" "$(kv "$a" TMPOWN)" "$(kv "$a" TMPX)" "$lst" "" "$last")"
    case "$rr" in 'unread tmprule109'*) left="its new /tmp entries could not be read (tmprule109 unread: TMP0, START_EPOCH, TMPOWN or TMPX missing) — only its sandbox and its start snapshot's entries are taken" ;;
      *) sed -n 's/^own \([^ ]*\) .*$/\1/p' <<<"$rr" >> "$lst"; left="$(sed -n 's/^foreign //p' <<<"$rr" | paste -sd';' -)" ;; esac
  else
    left="it ended before its owners were recorded (no TMPUIDS): only its sandbox and its start snapshot's entries are taken"
  fi
  n=1; while [ -e "$RH109_HOME/attempts/$nm-$n" ]; do n=$((n + 1)); done
  dest="$RH109_HOME/attempts/$nm-$n"; mkdir -p "$dest/tmp" || { rm -f "$lst"; say "step $s: $dest could not be made — STOPPED"; return 1; }
  while IFS= read -r e; do
    [ -n "$e" ] && { [ -e "$e" ] || [ -L "$e" ]; } || continue
    if [ "$e" = "$sbx" ]; then mv "$e" "$dest/sb" || { rm -f "$lst"; say "step $s: the sandbox $e could not be moved aside — STOPPED"; return 1; }
    else mv "$e" "$dest/tmp/" || { rm -f "$lst"; say "step $s: $e could not be moved aside — STOPPED"; return 1; }; fi
    moved=$((moved + 1)); names="$names ${e}"
  done < "$lst"
  rm -f "$lst"
  case "$keep/" in "$RH109_HOME"/?*) [ -d "$keep" ] && mv "$keep" "$dest/keep" && names="$names keep:$keep" ;; esac
  mv "$a" "$dest/" || { say "step $s: the attempt file $a could not be filed — STOPPED"; return 1; }
  say "step $s: the attempt recovered into $dest — $( [ "$moved" = 0 ] && echo "nothing of the attempt left on disk" || echo "$moved sandbox and /tmp entr(y/ies) moved aside:$names"); its attempt file filed there$( [ -z "$left" ] || echo "; NOT the attempt's, left in place: $left")"
  return 0
}
command -v flock >/dev/null || { echo "seq109: flock (util-linux) is needed for the sequence's lock"; exit 2; }
command -v setsid >/dev/null || { echo "seq109: setsid (util-linux) is needed: each step runs in a session of its own"; exit 2; }
lock() { exec 9>"$BASE/seq109.lock" && flock -n 9; }   # fd 9 is closed for every child that outlives a moment (9>&-), so no process left behind can hold it
# hand recovery: one attempt file of a hand run of devres109 (the measuring run, H12's proof), and nothing else — refused
# while this mode's sequence runs (its lock), or while anything busy() names runs that is not provably the attempt's (each
# named: round 4)
if [ -n "$HANDATT" ]; then
  # shellcheck disable=SC1090
  [ -s "$SNAPDEF" ] && . "$SNAPDEF" && declare -F tmprule109 >/dev/null || { echo "seq109: no devsnap109.sh beside this file ($SNAPDEF) — its tmprule109 is the /tmp rule"; exit 2; }
  lock || { echo "seq109: a sequence of $MODE holds its lock — recover a hand run only while none runs"; exit 2; }
  HM="$(members "$HANDATT" | cut -d' ' -f1)"
  HB="$(busylist | while read -r p rest; do grep -qx -- "$p" <<<"$HM" || printf '%s %s\n' "$p" "$rest"; done | paste -sd';' -)"
  [ -z "$HB" ] || { echo "seq109: a rehearsal, devres109, a test runner or a deploy script that is not the attempt's runs now — $HB — recover a hand run only when none does"; exit 2; }
  recover_one "$HANDATT" "hand-$(kv "$HANDATT" STEP)" || { echo "seq109: the hand run's attempt was NOT recovered — see $ST"; exit 3; }
  echo "seq109: the hand run's attempt recovered — see $ST"; exit 0
fi
for v in REHEARSE_MEASURE109 RH109_H12PROOF; do
  [ -z "${!v:-}" ] || { echo "seq109: $v is set — that run is made by hand from P2.6's snapshot (devres109.sh's header), never by the sequence"; exit 2; }
done
if [ "$MODE" = record ]; then
  for v in RH109_SCRIPT RH109_SCRIPT_SHA256; do [ -z "${!v:-}" ] || { echo "seq109: $v is set — the record rehearses the COMMITTED script"; exit 2; }; done
fi
SNAP2="${SNAP2:?snap2, the chain2 snapshot of devsnap108}"
SNAP2="$(cd "$SNAP2" && pwd -P)" || { echo "seq109: no snap2 $SNAP2"; exit 2; }
durable SNAP2 "$SNAP2"
WT="${WT:?the worktree of the chain, the R that snap2 names}"
WT="$(cd "$WT" && pwd -P)" || { echo "seq109: no worktree $WT"; exit 2; }
case "$RH109_HOME/" in "$WT"/*) echo "seq109: RH109_HOME ($RH109_HOME) lies inside the worktree — nothing of a run is written there"; exit 2 ;; esac
H="$WT/scripts/harness/deploy-5.18.109/rehearse.sh"; DEVDIR="$WT/wip/rehearsal-5.18.109/dev"
# --retry <id> (development only, round 4): the records of <id> and every later step moved aside; nothing else
if [ -n "$RETRY" ]; then
  [ "$MODE" = dev ] || { echo "seq109: --retry is development's alone — a record is never re-tried (§7.4)"; exit 2; }
  case " $STEPS " in *" $RETRY "*) ;; *) echo "seq109: --retry takes one of: $STEPS"; exit 64 ;; esac
  lock || { echo "seq109: a sequence of $MODE holds its lock — move records aside only while none runs"; exit 2; }
  [ -e "$REC/step-$RETRY.done" ] || { echo "seq109: step $RETRY has no record to re-try — launch the sequence: it resumes at the first step without one"; exit 2; }
  RP=""; for v in $STEPS; do [ "$v" = "$RETRY" ] && break; RP="$v"; done
  if [ -z "$RP" ]; then RS="$SNAP2"; else RS="$SNAPS/$RP"; [ -e "$REC/step-$RP.done" ] || { echo "seq109: step $RP before it has no record"; exit 2; }; fi
  [ -s "$RS/files.tar" ] || { echo "seq109: step $RETRY's start snapshot ($RS) is no longer kept — development keeps snap2, P2.6's and the latest two done steps': re-try from 109.0 (P2.6's) or P2.1 (snap2) instead"; exit 2; }
  N=1; while [ -e "$LOGS/retried-$N" ]; do N=$((N + 1)); done; RD="$LOGS/retried-$N"; mkdir -p "$RD" || { echo "seq109: $RD could not be made"; exit 2; }
  ON=""
  for v in $STEPS; do
    [ -n "$ON" ] || [ "$v" = "$RETRY" ] || continue; ON=1
    for f in "$REC/step-$v.done" "$REC/step-$v.pending" "$REC/step-$v.pending.fin" "$REC/.step-$v.pending.tmp" "$LOGS/step-$v.log" "$LOGS/step-$v.att" "$OUTD/step-$v.done" "$OUTD/step-$v.log-tail.txt"; do
      [ ! -e "$f" ] || mv "$f" "$RD/" || { echo "seq109: $f could not be moved into $RD — stopped half-way: read $RD"; exit 3; }
    done
    [ ! -d "$BASE/keep-$v" ] || mv "$BASE/keep-$v" "$BASE/keep-$v.retried-$N"
    if [ -d "$SNAPS/$v" ]; then rm -rf "${SNAPS:?}/$v"; say "--retry $RETRY: the snapshot of step $v removed (it is made again)"; fi
  done
  say "--retry $RETRY: the records from step $RETRY on moved into $RD (their run evidence kept as keep-<step>.retried-$N); the next launch runs from $RETRY, from $(basename "$RS")"
  echo "seq109: records from step $RETRY on moved into $RD — launch the sequence to re-try"; exit 0
fi
# ── run from a copy of this script (round 3); in a record, this file must be the committed one (round 4) ──
if [ -z "${SEQ109_RUN:-}" ]; then
  if [ "$MODE" = record ]; then
    cmp -s "$SELF" "$DEVDIR/seq109.sh" || { echo "seq109: record mode runs the worktree's own wip/rehearsal-5.18.109/dev/seq109.sh, byte for byte — not $SELF"; exit 2; }
  fi
  CP="$BASE/run-$(stamp)-$$"; mkdir -p "$CP" || { echo "seq109: $CP could not be made"; exit 2; }
  cp "$SELF" "$CP/seq109.sh" && bash -n "$CP/seq109.sh" || { say "seq109 REFUSED: this script could not be copied to $CP, or its copy does not parse"; rm -rf "${CP:?}"; exit 2; }
  export SEQ109_RUN="$CP"
  exec bash "$CP/seq109.sh" "$@"
fi
CP="$SEQ109_RUN"
[ "$SELF" = "$(readlink -f -- "$CP/seq109.sh")" ] || { say "seq109 REFUSED: SEQ109_RUN ($CP) is not the copy this process runs ($SELF)"; exit 2; }
lock || { say "seq109 REFUSED: another sequence of $MODE holds its lock ($BASE/seq109.lock) — one at a time; this run's copy removed"; case "$CP" in "$BASE"/run-*) rm -rf -- "$CP" ;; esac; exit 2; }
trap 'say "SIGTERM received and ignored (a recycled pid? — to stop the sequence, create $BASE/STOP)"' TERM
trap '' HUP
stopnow() { [ ! -e "$BASE/STOP" ] || { say "STOP ($BASE/STOP present): the sequence stopped cleanly $1 — nothing of that step begun; remove the file and launch again to resume"; exit 0; }; }
quiet_wait() {   # quiet_wait WHEN — two quiet minutes in a row; what it waits on named at once and every ten minutes (round 4)
  local n=0 w=0
  while :; do
    stopnow "$1"
    if busy; then n=0; [ $((w % 10)) -ne 0 ] || say "$1: waiting for quiet — $(busylist | paste -sd';' -)"; w=$((w + 1)); else n=$((n + 1)); [ "$n" -ge 2 ] && break; fi
    sleep 60 9>&-
  done
  say "$1 quiet"
}
# the machinery is COPIED at start beside this script's copy; the harness and its helpers are read from the worktree at every
# step — record mode checks before every step that the worktree is clean and at the declared commit
cp "$DEVDIR/devres109.sh" "$DEVDIR/devsnap109.sh" "$CP/" && bash -n "$CP/devres109.sh" && bash -n "$CP/devsnap109.sh" && [ -s "$H" ] && bash -n "$H" \
  || { say "seq109 REFUSED: the machinery could not be copied or does not parse ($DEVDIR, $H)"; exit 2; }
SNAPDEF="$CP/devsnap109.sh"
# shellcheck disable=SC1090
. "$SNAPDEF" && declare -F tmprule109 >/dev/null || { say "seq109 REFUSED: $SNAPDEF defines no tmprule109"; exit 2; }
[ -s "$SNAP2/files.tar" ] && [ -s "$SNAP2/vars.sh" ] && [ -s "$SNAP2/chain.end" ] || { say "seq109 REFUSED: snap2 is not whole ($SNAP2)"; exit 2; }
MSHA="$(sha256sum < "$CP/seq109.sh" | cut -c1-64) $(sha256sum < "$CP/devres109.sh" | cut -c1-64) $(sha256sum < "$CP/devsnap109.sh" | cut -c1-64)"
clean_at() {   # clean_at — record mode: the worktree clean, the committed script and harness there, HEAD the declared commit, snap2 and the machinery the declared ones
  [ -z "$(GIT_OPTIONAL_LOCKS=0 git -C "$WT" status --porcelain)" ] || { say "seq109 REFUSED: the record runs a clean worktree ($WT)"; return 1; }
  git -C "$WT" cat-file -e "HEAD:scripts/deploy-5.18.109.sh" 2>/dev/null && git -C "$WT" cat-file -e "HEAD:scripts/harness/deploy-5.18.109/rehearse.sh" 2>/dev/null \
    || { say "seq109 REFUSED: the record runs the COMMITTED script and harness"; return 1; }
  [ ! -e "$REC/declared.txt" ] || [ "$(kv "$REC/declared.txt" COMMIT)" = "$(git -C "$WT" rev-parse HEAD)" ] \
    || { say "seq109 REFUSED: the record was declared on $(kv "$REC/declared.txt" COMMIT); the worktree is at $(git -C "$WT" rev-parse HEAD) — a record never changes what it rehearses"; return 1; }
  [ ! -e "$REC/declared.txt" ] || [ "$(kv "$REC/declared.txt" SNAP2)" = "$SNAP2" ] \
    || { say "seq109 REFUSED: the record was declared on snap2 $(kv "$REC/declared.txt" SNAP2), not $SNAP2 — a record is resumed on the snap2 it began from"; return 1; }
  [ ! -e "$REC/declared.txt" ] || [ "$(kv "$REC/declared.txt" SEQ109_SHA256) $(kv "$REC/declared.txt" DEVRES109_SHA256) $(kv "$REC/declared.txt" DEVSNAP109_SHA256)" = "$MSHA" ] \
    || { say "seq109 REFUSED: the record was declared with other machinery (seq109, devres109, devsnap109 sha256 differ from this run's copies) — a record never changes what runs it"; return 1; }
}
if [ "$MODE" = record ]; then
  clean_at || exit 2
  if [ ! -e "$REC/declared.txt" ]; then
    set -- $MSHA
    printf 'DECLARED=%s\nCOMMIT=%s\nHARNESS_SHA256=%s\nSCRIPT_SHA256=%s\nSEQ109_SHA256=%s\nDEVRES109_SHA256=%s\nDEVSNAP109_SHA256=%s\nSNAP2=%s\n' "$(date -u +%FT%TZ)" "$(git -C "$WT" rev-parse HEAD)" \
      "$(sha256sum < "$H" | cut -c1-64)" "$(sha256sum < "$WT/scripts/deploy-5.18.109.sh" | cut -c1-64)" "$1" "$2" "$3" "$SNAP2" > "$REC/declared.txt"
    say "record DECLARED: $(tr '\n' ' ' < "$REC/declared.txt")"
  fi
fi
partt_measured() {   # partt_measured — partT records PERSONA (both PERSONA_MEASURED_ON and PERSONA_MEASURED_PHP non-empty)
  python3 -I - "$WT/wip/derive-5.18.109/partT.py" <<'PY' 2>/dev/null
import ast, sys
v = {}
for n in ast.parse(open(sys.argv[1], encoding='utf-8').read()).body:
    if isinstance(n, ast.Assign) and isinstance(n.value, ast.Constant) and isinstance(n.value.value, str):
        for t in n.targets:
            if getattr(t, 'id', '') in ('PERSONA_MEASURED_ON', 'PERSONA_MEASURED_PHP'):
                v[t.id] = n.value.value
print('measured' if v.get('PERSONA_MEASURED_ON') and v.get('PERSONA_MEASURED_PHP') else 'unmeasured')
PY
}
# recover S START — before step S runs (and before the wait for quiet, round 4): every attempt file found is recovered
# (recover_one), or filed where its step holds a .done already (it ended normally; only its filing was cut short); then,
# with no attempt file left, anything of the start snapshot's still on disk — its sandbox, its /tmp entries — is a LEFTOVER
# that no attempt file names: never taken for an interrupted attempt (round 3), said, and the sequence stops
recover() {
  local s="$1" start="$2" a sbx e left=""
  for a in "$ATT"/*.env; do
    [ -f "$a" ] || continue
    if [ -e "$REC/step-$(kv "$a" STEP).done" ]; then mv -f "$a" "$LOGS/step-$(kv "$a" STEP).att"; say "step $(kv "$a" STEP): its attempt file filed (the step is recorded; only the filing was cut short)"; continue; fi
    recover_one "$a" "$MODE-$(kv "$a" STEP)" || return 1
  done
  sbx="$(sed -n 's/^SB=//p' "$start/where")"
  [ -n "$sbx" ] || { say "step $s: its start snapshot names no sandbox — STOPPED"; return 1; }
  [ ! -e "$sbx" ] || left="$left $sbx"
  for e in $(cat "$start/tmp.new" 2>/dev/null); do case "$e" in /tmp/environment-manager-*) continue ;; esac; [ ! -e "$e" ] || left="$left $e"; done
  [ -z "$left" ] || { say "step $s: LEFTOVER(S) on disk that no attempt file names —$left — not an interrupted attempt of this sequence: STOPPED; read what made them, then move them aside by hand"; return 1; }
  return 0
}
# wait_attempts WHEN — an attempt whose devres109 still runs (same boot, pid AND start time: an orphan step left by a killed
# sequence) is waited for, never recovered while it runs (round 3's walk); named at once and every ten minutes
wait_attempts() {
  local w=0 a l
  while :; do
    stopnow "$1"; l=""
    for a in "$ATT"/*.env; do
      [ -f "$a" ] && sameboot "$a" && alive "$(kv "$a" DEVRES_PID)" "$(kv "$a" DEVRES_TICKS)" && l="$l $(kv "$a" STEP):$(kv "$a" DEVRES_PID)"
    done
    [ -n "$l" ] || return 0
    [ $((w % 10)) -ne 0 ] || say "$1: an attempt still runs (step:pid —$l) — waiting for it to end before its recovery"
    w=$((w + 1)); sleep 60 9>&-
  done
}
# interrupted S START RC — 0 where an attempt that ended did not end by a normal stop: an exit status of 128 or more (a
# signal: SIGKILL, an OOM kill), its sandbox still on disk, another boot (round 4), or a recorded server still alive. A
# process of its own session still alive after a normal end is not an interruption: it is stopped and named after the step
# (stopmembers), and a record is then not finalized
interrupted() {
  local a="$ATT/$1.env" sbx p t
  [ "$3" -ge 128 ] 2>/dev/null && return 0
  sbx="$(sed -n 's/^SB=//p' "$2/where")"; [ -n "$sbx" ] && [ -e "$sbx" ] && return 0
  [ -f "$a" ] || return 1
  sameboot "$a" || return 0
  while read -r p t; do alive "$p" "$t" && return 0; done < <(sed -n 's/^SERVER=//p' "$a")
  return 1
}
# foreignbusy STEPPID — busy()'s processes that are neither the step's (it or a descendant) nor this sequence's own: "pid
# args", '; '-joined; "unread" where /proc could not be read (round 4)
foreignbusy() {
  python3 -I - "$1" "$$" "$BUSYRX" <<'PY' 2>/dev/null || echo unread
import os, re, sys
step, me, rx = sys.argv[1], sys.argv[2], re.compile(sys.argv[3])
def ppid(p):
    with open('/proc/%s/status' % p, encoding='ascii', errors='replace') as f:
        for l in f:
            if l.startswith('PPid:'):
                return l.split()[1]
    return '0'
out = []
for p in os.listdir('/proc'):
    if not p.isdigit():
        continue
    try:
        a = open('/proc/%s/cmdline' % p, 'rb').read().replace(b'\0', b' ').decode('utf-8', 'replace').strip()
    except OSError:
        continue
    if not a or not rx.search(a):
        continue
    q, chain = p, []
    try:
        while q not in ('0', '1') and len(chain) < 4096:
            chain.append(q)
            q = ppid(q)
    except OSError:
        continue
    if step in chain or me in chain:
        continue
    out.append('%s %s' % (p, a[:120]))
print('; '.join(out))
PY
}
logheld() {   # logheld FILE — the pids holding FILE open, comma-joined, or nothing
  local f p; f="$(readlink -f -- "$1")"
  for p in /proc/[0-9]*; do ls -l "$p/fd" 2>/dev/null | awk -v f="$f" '$NF == f { x = 1 } END { exit !x }' && printf '%s,' "${p#/proc/}"; done | sed 's/,$//'
}
# tmpverify S START — /tmp after a step that was not interrupted (round 4), by tmprule109 against the step's own start
# listing: an entry of the step's own still there is removed here and said (the step's EXIT sweep did not); three lines:
# END=<done|unread|missing|noatt> (the step's own sweep, its TMPEND) OWN=<n removed here> FOREIGN=<entries, '; '-joined|none|unread>
# — the boundary's own report (the snapshot's tmp.foreign, counted in the record) and the sweep's (TMPFOREIGN) not repeated
tmpverify() {
  local s="$1" start="$2" a="$ATT/$1.env" carry known r l e own=0 fl="" end en
  en="$(stat -c %Y -- "$LOGS/step-$1.log" 2>/dev/null)"   # round 4's check: an entry made after the step ended is never its own
  [ -f "$a" ] || { printf 'END=noatt\nOWN=0\nFOREIGN=unread\n'; return 0; }
  end="$(sed -n 's/^TMPEND=\([a-z]*\).*$/\1/p' "$a" | tail -n1)"
  carry="$SNAPS/$s/tmp.new"; [ -s "$carry" ] || carry="$start/tmp.new"
  known="$(mktemp -p "$BASE")" || { printf 'END=%s\nOWN=0\nFOREIGN=unread\n' "${end:-missing}"; return 0; }
  { cat "$SNAPS/$s/tmp.foreign" 2>/dev/null; sed -n 's/^TMPFOREIGN=\([^ ]*\).*$/\1/p' "$a"; } > "$known"
  r="$(tmprule109 "$(kv "$a" TMP0)" "$(kv "$a" START_EPOCH)" "$(kv "$a" TMPUIDS)" "$(kv "$a" TMPOWN)" "$(kv "$a" TMPX)" "$carry" "$known" "$en")"
  rm -f "$known"
  case "$r" in 'unread tmprule109'*) printf 'END=%s\nOWN=0\nFOREIGN=unread\n' "${end:-missing}"; return 0 ;; esac
  while IFS= read -r l; do
    case "$l" in
      'own '*) e="${l#own }"; e="${e%% t=*}"
        if [ -n "${FOREIGNP:-}" ]; then fl="${fl:+$fl; }$e (looks like the step's own, but other runs went beside it: not removed)"; continue; fi
        case "$e" in /tmp/?*) rm -rf -- "$e" ;; esac
        if [ -e "$e" ] || [ -L "$e" ]; then fl="${fl:+$fl; }$e (the step's own, could not be removed)"
        else own=$((own + 1)); say "step $s: its own /tmp entry $e was still there after its EXIT — removed now (its EXIT sweep did not)"; fi ;;
      'foreign '*) fl="${fl:+$fl; }${l#foreign }" ;;
    esac
  done <<<"$r"
  printf 'END=%s\nOWN=%s\nFOREIGN=%s\n' "${end:-missing}" "$own" "${fl:-none}"
}
# finalize S RC — the record window closed (round 3): the step's process has exited 0 and every round-4 reading held; once
# no process holds its log open the final fields are appended to step-S.pending (atomically) and it is renamed step-S.done —
# the very last act of the record. 1: not finalized (said; the .pending is left, and the next start moves it aside and runs
# the step again whole)
finalize() {
  local s="$1" rc="$2" f="$REC/step-$1.pending" log="$LOGS/step-$1.log" i=0 h
  h="$(logheld "$log")"
  while [ -n "$h" ] && [ "$i" -lt 30 ]; do sleep 1 9>&-; i=$((i + 1)); h="$(logheld "$log")"; done
  [ -z "$h" ] || { say "step $s: its log is still held open by pid(s) $h 30 s after the step's process ended — NOT finalized (step-$s.pending left: the next start moves it aside and runs the step again whole) — STOPPED"; return 1; }
  { cat "$f"; printf 'LOG_SHA256_FINAL=%s\nLOG_LINES_FINAL=%s\nLOG_BYTES_FINAL=%s\nEXIT_STATUS=%s\n' "$(sha256sum < "$log" | cut -c1-64)" "$(grep -c '' "$log")" "$(stat -c %s "$log")" "$rc"; } > "$f.fin" \
    && mv -f "$f.fin" "$f" || { say "step $s: its pending record could not be completed — STOPPED"; return 1; }
  mv -f "$f" "$REC/step-$s.done" || { say "step $s: its pending record could not be renamed .done — STOPPED"; return 1; }   # the very last act of the record
  return 0
}
# house S — what follows a record, idempotent (after finalize, and whenever a recorded step is met at a start): the attempt
# file filed, the record and its log's tail in out/ (the tail through a temporary name, rewritten whenever it differs: round
# 4), the step's run evidence kept where its record counts a FAIL
house() {
  local s="$1" r="$REC/step-$1.done" k="$BASE/keep-$1" sf t="$OUTD/.step-$1.log-tail.txt.tmp"
  [ ! -f "$ATT/$s.env" ] || mv -f "$ATT/$s.env" "$LOGS/step-$s.att"
  cmp -s "$r" "$OUTD/step-$s.done" || cp "$r" "$OUTD/"
  if tail -n 40 "$LOGS/step-$s.log" > "$t" 2>/dev/null; then cmp -s "$t" "$OUTD/step-$s.log-tail.txt" || mv -f "$t" "$OUTD/step-$s.log-tail.txt"; fi
  rm -f "$t"
  sf="$(num "$(kv "$r" STEP_FAILED)")"
  if [ -d "$k" ]; then
    if [ "$sf" = 0 ]; then rm -rf "${k:?}"; else HOUSEKEPT="$k"; fi
  fi
}
prune() {   # prune OLD NEW — the snapshot OLD removed once a record's snapshot NEW exists — never snap2 or snap3, never outside snaps/
  [ -n "$1" ] && [ "$1" != "$SNAP2" ] && [ "$1" != "$SNAPS/P2.6" ] && [ "$1" != "$2" ] && [ -d "$1" ] && [ -s "$2/files.tar" ] || return 0
  case "$1" in "$SNAPS"/?*) rm -rf "${1:?}"; say "the snapshot $(basename "$1") removed — $(basename "$2")'s holds the next start (snap2 and snap3 kept$( [ "$MODE" = dev ] && echo ", and the one before it: --retry"))" ;; esac
}
advance() {   # advance NEW — a record's snapshot NEW: a record keeps the latest done step's, development the latest two (round 4)
  if [ "$MODE" = dev ]; then prune "$PREV2" "$1"; PREV2="$PREV"; else prune "$PREV" "$1"; fi
  PREV="$1"
}
stopped() {   # stopped S RC — the step ended without a record and was not interrupted: log, attempt file and keep filed; STOP
  local s="$1" rc="$2" n=1 last
  while [ -e "$LOGS/step-$s.stopped-$n.log" ] || [ -e "$BASE/keep-$s.stopped-$n" ]; do n=$((n + 1)); done
  last="$(tail -n1 "$LOGS/step-$s.log" | cut -c1-120)"
  mv "$LOGS/step-$s.log" "$LOGS/step-$s.stopped-$n.log"; [ ! -f "$ATT/$s.env" ] || mv "$ATT/$s.env" "$LOGS/step-$s.stopped-$n.att"
  rm -rf "${SNAPS:?}/$s"
  if [ "$rc" = 70 ]; then rm -rf "${K:?}"; else mv "$K" "$BASE/keep-$s.stopped-$n"; fi
  say "step $s end rc=$rc WITHOUT a record — STOPPED ($( [ "$rc" = 70 ] && echo "a placeholder: not built yet" || echo "last: $last"); its log step-$s.stopped-$n.log$( [ "$rc" = 70 ] || echo ", its run evidence keep-$s.stopped-$n"))"
  exit 3
}
say "seq109 start ($MODE, pid $$, from its copy $CP): harness $(sha256sum < "$H" | cut -c1-16), seq109 ${MSHA:0:16}, devres109 $(cut -d' ' -f2 <<<"$MSHA" | cut -c1-16), devsnap109 $(cut -d' ' -f3 <<<"$MSHA" | cut -c1-16)$( [ -n "${RH109_SCRIPT:-}" ] && echo ", the interim build ${RH109_SCRIPT_SHA256:0:16}…")"
PREV=""; PREV2=""   # the snapshot the next step starts from; in development, the one before it too
for S in $STEPS; do
  stopnow "before step $S"
  if [ -e "$REC/step-$S.done" ]; then
    HOUSEKEPT=""; house "$S"
    say "step $S: recorded already ($(kv "$REC/step-$S.done" STEP_PASSED) passed, $(kv "$REC/step-$S.done" STEP_FAILED) failed$( [ -n "$HOUSEKEPT" ] && echo "; its run evidence kept at $HOUSEKEPT")) — skipped"
    advance "$(kv "$REC/step-$S.done" SNAP)"; continue
  fi
  START="${PREV:-$SNAP2}"
  [ "$S" = P2.1 ] && START="$SNAP2"
  [ -s "$START/files.tar" ] || { say "step $S: its start snapshot ($START) is missing — STOPPED"; exit 3; }
  if [ "$MODE" = dev ] && [ "$S" = 109.0 ] && [ "$(partt_measured)" != measured ]; then
    say "step 109.0: STOPPED before it — partT records no PERSONA measurement yet. Next, by hand: the measuring run from $SNAPS/P2.6 (devres109.sh's header), persona109.py --dry-run, persona109.py, derive twice, commit; then start this sequence again (it resumes here)"
    exit 0
  fi
  if [ "$MODE" = record ]; then clean_at || exit 2; fi
  # an attempt whose devres109 still runs is waited for first (it may yet write its pending record)
  wait_attempts "before step $S"
  # an unfinalized record — the record window, interrupted — and the debris a cut write leaves: never resumed, the step runs
  # again whole (round 3; round 4: step-S.pending.fin and .step-S.pending.tmp moved aside with it)
  if [ -e "$REC/step-$S.pending" ] || [ -e "$REC/step-$S.pending.fin" ] || [ -e "$REC/.step-$S.pending.tmp" ]; then
    N=1; while [ -e "$LOGS/step-$S.pending-attempt-$N" ] || [ -e "$LOGS/step-$S.pending.fin-attempt-$N" ] || [ -e "$LOGS/.step-$S.pending.tmp-attempt-$N" ]; do N=$((N + 1)); done
    for f in "step-$S.pending" "step-$S.pending.fin" ".step-$S.pending.tmp"; do
      [ ! -e "$REC/$f" ] || mv "$REC/$f" "$LOGS/$f-attempt-$N" || { say "step $S: $REC/$f could not be moved aside — STOPPED"; exit 3; }
    done
    say "step $S: an unfinalized record (written at its boundary, never renamed .done: the attempt was interrupted inside the record window) and its debris moved aside as logs/*step-$S.pending*-attempt-$N — the step runs again whole"
  fi
  # an earlier attempt of any step (no record): recovered BEFORE the wait for quiet (round 4: its own orphans are stopped by
  # the rule, not waited on), its log kept, named, never a result
  recover "$S" "$START" || exit 3
  quiet_wait "before step $S"
  if [ -e "$LOGS/step-$S.log" ]; then
    N=1; while [ -e "$LOGS/step-$S.attempt-$N.log" ]; do N=$((N + 1)); done
    mv "$LOGS/step-$S.log" "$LOGS/step-$S.attempt-$N.log"; say "step $S: an interrupted attempt's log kept as step-$S.attempt-$N.log (not a result)"
  fi
  rm -rf "${SNAPS:?}/$S"; mkdir -p "$SNAPS/$S"; K="$BASE/keep-$S"
  if [ -e "$K" ]; then N=1; while [ -e "$K.prev-$N" ]; do N=$((N + 1)); done; mv "$K" "$K.prev-$N"; say "step $S: a keep-$S found before its run kept as keep-$S.prev-$N (never deleted)"; fi
  mkdir -p "$K"
  say "step $S start from $(basename "$START")"
  ( cd "$WT" && exec setsid --wait env GIT_OPTIONAL_LOCKS=0 DR109_SETSID=1 DR109_BUSYRX="$BUSYRX" DR109_SEQ="$CP/seq109.sh" RH109_MODE="$MODE" DR109_SNAP="$START" DR109_STEP="$S" DR109_OUT="$SNAPS/$S" DR109_KEEP="$K" \
      DR109_REC="$REC" DR109_LOG="$LOGS/step-$S.log" DR109_ATT="$ATT/$S.env" bash -c ". $CP/devres109.sh" "$H" ) > "$LOGS/step-$S.log" 2>&1 < /dev/null 9>&- &   # the lock never passes to the step
  SPID=$!; SPT="$(ticks "$SPID")"; FOREIGNP=""; I=0
  while alive "$SPID" "$SPT"; do
    sleep 5 9>&-; I=$((I + 1)); [ $((I % 12)) -eq 1 ] || continue
    FB="$(foreignbusy "$SPID")"
    case "$FB" in '') ;; unread) say "step $S: the processes beside it could not be read this minute" ;;
      *) FOREIGNP="${FOREIGNP:+$FOREIGNP; }$FB"; say "step $S: while it runs, NOT the step's and not this sequence's — $FB" ;; esac
  done
  wait "$SPID"; RC=$?
  # the record window (round 3): a pending record becomes the record only where the attempt ended normally; killed inside
  # its EXIT work, the pending record and the attempt file are LEFT: the next start moves the one aside, recovers the other,
  # and runs the step again whole
  if interrupted "$S" "$START" "$RC"; then
    say "step $S end rc=$RC$( [ -e "$REC/step-$S.pending" ] && echo " — INTERRUPTED INSIDE THE RECORD WINDOW" || echo " WITHOUT a record — INTERRUPTED") (a signal, another boot, or its sandbox or a recorded server still there): $( [ -e "$REC/step-$S.pending" ] && echo "step-$S.pending, ")its attempt file $ATT/$S.env, its log and what it left are KEPT for the next start's recovery — STOPPED"
    exit 3
  fi
  LP="$(stopmembers "$ATT/$S.env")"
  [ -z "$LP" ] || say "step $S: process(es) of its own session still alive after it ended — stopped (pid AND start time): $LP"
  TV="$(tmpverify "$S" "$START")"; TVE="$(sed -n 's/^END=//p' <<<"$TV")"; TVF="$(sed -n 's/^FOREIGN=//p' <<<"$TV")"
  TSF="$(sed -n 's/^TMPFOREIGN=//p' "$ATT/$S.env" 2>/dev/null | paste -sd';' -)"
  [ "$TVF" = none ] && [ -z "$TSF" ] || say "step $S: /tmp after it — made during the step and not its own: ${TSF:+[its EXIT sweep] $TSF }$( [ "$TVF" = none ] || echo "[read now] $TVF") (round 4: never carried, never removed)"
  if [ -e "$REC/step-$S.pending" ]; then
    WHY=""
    [ "$RC" = 0 ] || WHY="rc$RC"
    [ "$TVE" = done ] || WHY="${WHY:+$WHY,}tmpend-$TVE"
    [ "$TVF" = none ] && [ -z "$TSF" ] || WHY="${WHY:+$WHY,}tmp"
    if [ -n "$FOREIGNP" ]; then
      if [ "$MODE" = record ]; then WHY="${WHY:+$WHY,}proc"; else say "step $S (development): it ran beside $FOREIGNP — finalized all the same; a record would not be"; fi
    fi
    if [ -n "$LP" ]; then
      if [ "$MODE" = record ]; then WHY="${WHY:+$WHY,}procleft"; else say "step $S (development): it left process(es) of its own session behind (stopped above) — finalized all the same; a record would not be"; fi
    fi
    if [ -z "$WHY" ]; then
      finalize "$S" "$RC" || exit 3
      HOUSEKEPT=""; house "$S"
      say "step $S end rc=$RC: $(kv "$REC/step-$S.done" STEP_PASSED) passed, $(kv "$REC/step-$S.done" STEP_FAILED) failed (cumulative PASS=$(kv "$REC/step-$S.done" PASS) FAILN=$(kv "$REC/step-$S.done" FAILN))$( [ -n "$HOUSEKEPT" ] && echo " — its run evidence kept at $HOUSEKEPT (a FAIL is read from its runs' full outputs)")"
      advance "$SNAPS/$S"
      continue
    fi
    N=1; while [ -e "$LOGS/step-$S.pending-$WHY-$N" ]; do N=$((N + 1)); done
    mv "$REC/step-$S.pending" "$LOGS/step-$S.pending-$WHY-$N" || { say "step $S: its pending record could not be moved aside — STOPPED"; exit 3; }
    say "step $S: its pending record NOT finalized ($WHY — round 4: only an exit 0, its EXIT sweep done, nothing foreign in /tmp after its boundary and, in a record, nothing foreign beside it and nothing of its own session left behind) — moved aside as logs/step-$S.pending-$WHY-$N; the step runs again whole at a later start"
  fi
  stopped "$S" "$RC"
done
say "seq109 done ($MODE) — every step recorded; next: post109.sh $MODE (the RESULT, and the record's files into the worktree)"
