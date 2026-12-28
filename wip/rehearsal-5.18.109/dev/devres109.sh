# devres109.sh — one step of 5.18.109's rehearsal from its start snapshot (wip/derive-5.18.109/rehearsal/MAP-rehearse.md
# §7.1, §7.4), for the development runs and the record alike; devres108.sh (wip/rehearsal-5.18.108/dev/devres108.sh)
# re-pointed, its pieces copied where they are carried and named by its line ranges.
#   RH109_MODE=dev|record [RH109_SCRIPT=<interim> RH109_SCRIPT_SHA256=<sha256>]  (dev only; see rehearse.sh's 109-0a)
#   DR109_SNAP=<the start snapshot> DR109_STEP=<id> DR109_OUT=<an empty folder: the step's snapshot> \
#   DR109_KEEP=<an empty folder: the run's evidence> DR109_REC=<the records folder> [DR109_LOG=<the step's log>] \
#   [DR109_ATT=<the attempt file seq109.sh reads after an interruption>] [DR109_SETSID=1] [DR109_SEQ=<seq109.sh's copy>] \
#     setsid --wait bash -c '. <worktree>/wip/rehearsal-5.18.109/dev/devres109.sh' <worktree>/scripts/harness/deploy-5.18.109/rehearse.sh
# so that $0 is 5.18.109's rehearsal in the worktree the snapshot's clone was made from (the chain's $R). Every folder it is
# given lies OUTSIDE that worktree (asserted): nothing is written into the worktree while a step runs (decided, round 2).
# Every folder it is given also lies OUTSIDE the /tmp entries devsnap109 snapshots (asserted, round 3): under /tmp only an
# entry DR109_TMPX names (this session's claude-*, the release suite's own …) may hold them — the durable place is
# RH109_HOME=/home/user/rh109 (seq109.sh's header, round 4) — so that nothing of the machinery's can enter a snapshot.
# THE SESSION (round 4): launched as above, by setsid, the step is the leader of a session of its own; with DR109_SETSID=1
# (seq109.sh passes it; give it to a hand run too) anything else is refused before the attempt file exists. Its session id,
# its start time and the boot it ran in (BOOT_ID) go into the attempt file, so that a recovery can stop exactly the
# processes of that session that started with or after it in the same boot — provably the attempt's — and signals
# nothing recorded under another boot. A process the step put into a session of its own (script(1)'s child, run109's
# setsid -w) is outside that rule: after a SIGKILL of the step it is named (it names the sandbox) and stopped by hand.
# GIT_OPTIONAL_LOCKS=0 is exported for the whole step (round 4): no git status or diff the chain's guards make in the
# chain's worktree writes that worktree's index; it skips only git's opportunistic index refresh and changes no git output,
# the deploy script's git included.
# PRECONDITION (round 3): devres_forward below needs the chain's worktree $R — the R snap2 names — CLEAN and on a branch the
# sandbox's clone can fast-forward to, in development mode too. So before the first development step that worktree is moved
# to 5.18.109's branch with the draft harness, its three helpers and this machinery COMMITTED there, and every later edit is
# committed before the next development trial (rehearse.sh's header gives the whole order).
# Two development runs are made by hand with it, step 109.0 from P2.6's snapshot (snap3), each writing NO record (make
# <RH109_HOME>/measure/att and <RH109_HOME>/measure/rec first: the attempt file and the records folder must exist):
#   the measuring run:  RH109_MODE=dev RH109_SCRIPT=<interim> RH109_SCRIPT_SHA256=<sha256> REHEARSE_MEASURE109=<interim>
#                       DR109_SNAP=<RH109_HOME>/dev/snaps/P2.6 DR109_STEP=109.0 DR109_OUT=<empty> DR109_KEEP=<empty>
#                       DR109_REC=<RH109_HOME>/measure/rec DR109_ATT=<RH109_HOME>/measure/att/109.0.env DR109_SETSID=1
#                       setsid --wait bash -c … > <RH109_HOME>/measure/measure-<UTC>.log 2>&1
#                       — stops after 109-pre10 with "MEASURE ONLY"; then persona109.py on that log (MAP-rehearse §4);
#   H12's proof alone:  the same with RH109_H12PROOF=1 in place of REHEARSE_MEASURE109 (its own empty folders, and
#                       DR109_ATT=<RH109_HOME>/measure/att/109.0-h12.env) — stops after 109-infra h's two proofs with
#                       "H12 PROOF ONLY" (decided: H12's proof is its own step).
#   Either, once it has ended — normally or not (a reboot, a kill): `bash seq109.sh dev --recover-hand <its attempt file>`
#   files its attempt file and recovers what it left by the same rule as the sequence's own steps (only the processes that
#   file proves the attempt's — its recorded servers and its own session, by pid, start time and boot; its sandbox and its
#   own /tmp entries moved aside under <RH109_HOME>/attempts/hand-109.0-<n>/) — before any other run of the step.
# It:
#   1. checks the snapshot is the one this step starts from (round 1 finding 12): P2.1 from snap2 (devsnap108's: chain.end,
#      no clock, no step file); every other step from the snapshot of the step before it in §7.2's order (its step file),
#      made in the same mode (its mode file), and in a record from a committed-script snapshot (its source file); the
#      measuring run and H12's proof are 109.0's, in development mode, from P2.6's (snap3); and that no unfinalized record
#      of this step stands (step-<id>.pending: seq109.sh moves one aside before it runs the step again, whole);
#   2. lists /tmp (LC_ALL=C: the step's start listing, tmp.before in the keep) and refuses if the snapshot's $SB, or any
#      /tmp entry it holds, exists (an earlier step's sandbox not removed: seq109.sh moves an interrupted attempt's aside
#      first) — BEFORE the attempt file exists, so that a recovery never takes a leftover for this attempt's; then writes
#      the attempt file (DR109_ATT: the step, the snapshot, its SB, this process, its start time and session, the boot,
#      this machinery's folder, the keep, the /tmp listing and the two /tmp patterns — everything seq109.sh's recovery
#      reads); then unpacks the snapshot, under a TEMPORARY EXIT trap until the chain's own is restored (round 4): a refusal
#      in between stops what was re-spawned and removes what was unpacked, so it reads as a normal stop, never an
#      interruption;
#   3. re-records the quarantine's identities for the unpacked inodes (devres108 17–36, copied);
#   4. restores the shell (devsnap109.sh sourced again right after it: tmprule109 and devsnap109 this folder's, never a
#      snapshot's) and re-spawns the servers, every *PID* variable mapped old → new and every other numeric pid dropped
#      (devres108 37–84, copied: review 2's rule); each re-spawned server's pid and start time into the attempt file AT ITS
#      FORK (round 4: a kill in the old two-second window left them unrecorded); the owners of the step's /tmp entries
#      (TMPUIDS: root, the harness's, and the book's) after it;
#   5. puts the sandbox clock at the snapshot's own reading plus 60 s, by rewriting the offset file the clock shim reads
#      (decided: resuming never jumps the clock by the wall time the snapshot lay on disk), and asserts fnow104 − reading
#      ∈ [60,120]; exports that reading as RH109_CLK0 (109-infra f reads the clock against it). snap2 (devsnap108's) has
#      no clock file: its reading is chain.end plus the offset its tar holds. At P2.1 it prints the reading's lead on the
#      wall clock, because 5.18.108's own 108-infra f asks for an hour's lead (the known limit rehearse.sh's header names);
#   6. exports RH109_RESTORED=1, RH109_STEP, RH109_MODE and RH109_WORK — the step's own work folder, $DR109_KEEP/work109:
#      the cut body below and every temporary file of the harness's own (its quoted-text reading, the static guard's
#      plants, the part-2 cut) are made there, never under /tmp, and the folder is removed at EXIT (decided, round 3: a
#      step's own temporary files never enter a snapshot or pile up);
#   7. wraps the restored EXIT trap ONCE as "devres_keep; <the chain's>; devres_tmpend" (asserted: the snapshot's own trap
#      holds neither — devsnap109 took both out —, is one line and does not end in a separator): devres_keep first (the
#      run's evidence, idempotent: a destination already there is left), devres_tmpend LAST, once the chain's cleanup has
#      removed the sandbox (decided, round 4): every /tmp entry made during the step and not carried is read by
#      tmprule109 — the step's own removed and named, any other named loudly (TMP109 FAIL; a TMPFOREIGN line in the attempt
#      file, so that seq109.sh does not finalize the record) and left — then TMPEND into the attempt file;
#   8. runs the harness: its text above the 109 cut's sourcing block (109-0's early guards: the mode, the script, the pins,
#      partB/partT, the quoted texts, the static guard — read again at every step, MAP-rehearse §7.4), then
#        part 2 (P2.1–P2.6): the sourcing block itself, which sources that step's piece of the 109 cut (E4), then devsnap109;
#        part 3 (109.0, A1 … Z): NOT the sourcing block — the text from "# ══ STEP109 <id> ══" to the next such line (to
#        the end for Z), then devsnap109.
# devsnap109 writes the step's record as step-<id>.PENDING; it becomes step-<id>.done only when seq109.sh, the step's
# process having exited 0 — its EXIT work (devres_keep, cleanup109, the chain's cleanup, devres_tmpend) done and its log
# final — appends the final fields and renames it, as its very last act (decided, round 3: a reboot inside that window
# leaves no .done, and the step is run again whole). A step that stops before its boundary (a placeholder's exit 70, the
# measuring run's MEASURE ONLY, H12's proof alone, a refusal) writes no record: seq109.sh then stops, and a later run of
# the step is a whole new attempt from the same start snapshot.
set -u
export GIT_OPTIONAL_LOCKS=0
DR109_STEPS="P2.1 P2.2 P2.3 P2.4 P2.5 P2.6 109.0 A1 A1b A2 A3 B1 B2 B2b B3 B4 C C2 D E F F2 G H1 H2 H2b I Z"   # MAP-rehearse §7.2, in order
DR109_START="$(date -u +%Y-%m-%dT%H:%M:%SZ)"; DR109_START_EPOCH="$(date -u -d "$DR109_START" +%s)"
# the /tmp entries devsnap109 never snapshots and never reads, by name: this session's own and some of the release suite's
# (not all: its other names FAIL by name at the boundary, which is the loud way, and a trial must not overlap it anyway)
# (devsnap108 59–64's list); defined here once — devsnap109 reads it, and the attempt file carries it for seq109.sh
DR109_TMPX='^/tmp/(claude-|environment-manager-|cc-socks$|code-sign$|codesign-|dn-test-vaults\.|dn_fu_|dn_intake_|bk-tb2-|php[A-Za-z0-9]{6}$)'
# the names the step's OWN processes give a /tmp entry (decided, round 4: an entry made during the step and matching one —
# owner and time aside — is the step's and is removed at its EXIT; one matching none is reported, never removed), each
# from its source: mktemp's default (the chain, the harness, the deploy scripts' and the repair's mktemp -d); 5.18.99's
# rh99-k.* (its cleanup99 removes them); the deploy scripts' own folders and files (scripts/deploy-5.18.108.sh:
# /tmp/dnb-$EXPECTED_VERSION-<kind>-$TS-$$[-$RANDOM], /tmp/dnb_<name>.$$; older releases' dnb-backup-*, dnb-report-*);
# the product's own at the pin d8aa5ce and at 3767406 (sys_get_temp_dir(): DishNetTools' 60-s catalogue cache,
# DualReadCashPosition's mismatch file, StarlinkMailWorker's lock, api/index.php's rcpt_ tempnam, cron_lte_sync's log,
# api_cron_debug's dishnet-backup-<date>.zip, post_sync's and main.php's backup copies, DishNetTestSuite's folder); SQLite's
# etilqs_* temporary files where one outlives its process. A name a step's process gives that is not here is reported at
# the boundary (one FAIL naming it): added here, with its source, only once it is read
DR109_TMPOWN='^(tmp\.[A-Za-z0-9]{10}|rh99-k\.[A-Za-z0-9]+|dnb-5\.18\.[0-9]+-[a-z0-9]+-[0-9]{8}T[0-9]{6}Z-[0-9]+(-[0-9]+)?|dnb_[a-z0-9_]+\.[0-9]+|dnb-(backup|report)-[A-Za-z0-9._-]+|dishnet_catalogue_[0-9a-f]{16}\.json|dishnet_ledger_mismatches\.json|dishnet_starlink_mail\.lock|rcpt_[A-Za-z0-9]{6}|lte_sync\.log|dishnet-backup-[0-9-]+\.zip|backup_[A-Za-z0-9._-]+|dishnet_backup_[A-Za-z0-9._-]+\.[0-9]+|dishnet_tests_[0-9]+|etilqs_[A-Za-z0-9]+)$'
devres_listable() {   # devres_listable PATH — the top-level /tmp entry holding PATH that devsnap109 would snapshot, or nothing
  local x; x="$(readlink -m -- "$1")"
  case "$x" in /tmp/?*) x="/tmp/$(printf '%s' "$x" | cut -d/ -f3)"; grep -qE "$DR109_TMPX" <<<"$x" || printf '%s' "$x" ;; esac
}
devres_ticks() { sed -E 's/^.*\) //' "/proc/$1/stat" 2>/dev/null | awk '{print $20}'; }   # devres_ticks PID — its start time (/proc/<pid>/stat field 22)
[ -n "${DR109_SNAP:-}" ] && [ -s "$DR109_SNAP/files.tar" ] && [ -s "$DR109_SNAP/vars.sh" ] && [ -s "$DR109_SNAP/where" ] || { echo "devres109: DR109_SNAP must name a snapshot (devsnap108's snap2 or devsnap109's)"; exit 2; }
case " $DR109_STEPS " in *" ${DR109_STEP:-none} "*) ;; *) echo "devres109: DR109_STEP must be one of: $DR109_STEPS"; exit 2 ;; esac
for DR109_V in DR109_OUT DR109_KEEP; do
  [ -n "${!DR109_V:-}" ] && [ -d "${!DR109_V}" ] && [ -z "$(ls -A "${!DR109_V}" 2>/dev/null)" ] || { echo "devres109: $DR109_V must name an empty folder"; exit 2; }
done
[ -n "${DR109_REC:-}" ] && [ -d "$DR109_REC" ] || { echo "devres109: DR109_REC must name the records folder (make it first)"; exit 2; }
[ -z "${DR109_ATT:-}" ] || [ -d "$(dirname "$DR109_ATT")" ] || { echo "devres109: DR109_ATT's folder $(dirname "$DR109_ATT") does not exist (make it first)"; exit 2; }
[ ! -e "$DR109_REC/step-$DR109_STEP.done" ] || { echo "devres109: step $DR109_STEP has a record — a step whose record exists is never run again (MAP-rehearse §7.4)"; exit 2; }
[ ! -e "$DR109_REC/step-$DR109_STEP.pending" ] || { echo "devres109: step $DR109_STEP has an unfinalized record (step-$DR109_STEP.pending: an attempt interrupted between its boundary and seq109.sh's finalizing) — seq109.sh moves it aside and runs the step again whole; never resumed by hand"; exit 2; }
case "$0" in /*/scripts/harness/deploy-5.18.109/rehearse.sh) ;; *) echo "devres109: \$0 must be 5.18.109's rehearsal by its absolute path ($0)"; exit 2 ;; esac
DR109_WT="$(cd "$(dirname "$0")/../../.." && pwd -P)"
DR109_WORK="$DR109_KEEP/work109"
# this file, the devsnap109.sh beside it and seq109.sh's copy (round 4: their sha256 go into the step's record)
DR109_SELF="$(readlink -f -- "${BASH_SOURCE[0]}")"; DR109_DEVSNAP="$(dirname "$DR109_SELF")/devsnap109.sh"; DR109_SEQ="${DR109_SEQ:-}"
[ -s "$DR109_DEVSNAP" ] || { echo "devres109: no devsnap109.sh beside this file ($DR109_DEVSNAP)"; exit 2; }
# the session and the boot (round 4)
DR109_SID="$(sed -E 's/^.*\) //' "/proc/$$/stat" 2>/dev/null | awk '{print $4}')"; DR109_BOOT="$(cat /proc/sys/kernel/random/boot_id 2>/dev/null)"
DR109_LEADER=no; [ "$DR109_SID" = "$$" ] && DR109_LEADER=yes
[ -n "$DR109_BOOT" ] && [ -n "$DR109_SID" ] || { echo "devres109: this process's session or the boot id could not be read"; exit 2; }
[ "${DR109_SETSID:-}" != 1 ] || [ "$DR109_LEADER" = yes ] || { echo "devres109: DR109_SETSID=1, but this process ($$) does not lead its own session ($DR109_SID) — launch it through setsid (the header's line)"; exit 2; }
# nothing of a step is written into the worktree (decided, round 2), nor into a /tmp entry a snapshot would carry (round 3):
# every folder given lies outside the worktree, and every folder the step WRITES — its snapshot, keep, records, log, attempt
# file and work folder (the start snapshot is only read) — outside the /tmp entries devsnap109 snapshots
for DR109_V in DR109_SNAP DR109_OUT DR109_KEEP DR109_REC DR109_LOG DR109_ATT DR109_WORK; do
  [ -n "${!DR109_V:-}" ] || continue
  DR109_X="$(readlink -m -- "${!DR109_V}")"
  case "$DR109_X/" in "$DR109_WT"/*) echo "devres109: $DR109_V (${!DR109_V}) lies inside the worktree $DR109_WT — snapshots, records and logs live outside it (RH109_HOME, /home/user/rh109)"; exit 2 ;; esac
  [ "$DR109_V" != DR109_SNAP ] || continue
  DR109_Y="$(devres_listable "${!DR109_V}")"
  [ -z "$DR109_Y" ] || { echo "devres109: $DR109_V (${!DR109_V}) lies inside $DR109_Y, a /tmp entry devsnap109 would read — the machinery's folders live outside that set (RH109_HOME, /home/user/rh109)"; exit 2; }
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
case "$DR109_SB" in /tmp/?*) ;; *) echo "devres109: the snapshot's sandbox ($DR109_SB) is not a /tmp entry"; exit 2 ;; esac
ls -A /tmp | LC_ALL=C sort > "$DR109_KEEP/tmp.before"; DR109_TMP0="$DR109_KEEP/tmp.before"
mkdir -m 700 "$DR109_WORK" || { echo "devres109: the work folder $DR109_WORK could not be made"; exit 2; }
# ── 2. the sandbox and its /tmp entries must not be on disk (refused BEFORE the attempt file exists, so that a recovery
#       never takes a leftover for this attempt's); then the attempt file; then unpack (devres108 10–16, carried: the
#       container's environment-manager-* logs are never the chain's, never unpacked), under the temporary trap ──
for DR109_P in "$DR109_SB" $(cat "$DR109_SNAP/tmp.new" 2>/dev/null); do case "$DR109_P" in /tmp/environment-manager-*) continue ;; esac
  [ ! -e "$DR109_P" ] || { echo "devres109: $DR109_P exists — an earlier step's sandbox was not removed (seq109.sh moves an interrupted attempt's aside, under the rh109 folder's attempts/; a leftover no attempt file names stops it)"; exit 2; }; done
if [ -n "${DR109_ATT:-}" ]; then
  { printf 'STEP=%s\nMODE=%s\nSNAP=%s\nSB=%s\nSTART_UTC=%s\nSTART_EPOCH=%s\nDEVRES_PID=%s\nDEVRES_TICKS=%s\nBOOT_ID=%s\nSID=%s\nSID_LEADER=%s\nRUN=%s\nKEEP=%s\nTMP0=%s\nWORK=%s\nREC=%s\nLOG=%s\nTMPX=%s\nTMPOWN=%s\n' \
      "$DR109_STEP" "$DR109_MODE" "$DR109_SNAP" "$DR109_SB" "$DR109_START" "$DR109_START_EPOCH" "$$" "$(devres_ticks "$$")" "$DR109_BOOT" "$DR109_SID" "$DR109_LEADER" \
      "$(dirname "$DR109_SELF")" "$DR109_KEEP" "$DR109_TMP0" "$DR109_WORK" "$DR109_REC" "${DR109_LOG:-}" "$DR109_TMPX" "$DR109_TMPOWN"; } > "$DR109_ATT" \
    || { echo "devres109: the attempt file could not be written ($DR109_ATT)"; exit 2; }
fi
declare -A DR109_TICKS=()
devres_abort() {   # the TEMPORARY EXIT trap (round 4), from the unpack until the chain's own trap is restored: the servers
                   # re-spawned so far stopped (pid AND start time), the unpacked sandbox and the start snapshot's entries
                   # removed — a refusal in between then reads as a normal stop (seq109.sh), never an interruption
  local p
  for p in "${!DR109_TICKS[@]}"; do [ -n "${DR109_TICKS[$p]}" ] && [ "$(devres_ticks "$p")" = "${DR109_TICKS[$p]}" ] && kill -9 "$p" 2>/dev/null; done
  case "${DR109_SB:-}" in /tmp/?*) rm -rf -- "$DR109_SB" ;; esac
  for p in $(cat "$DR109_SNAP/tmp.new" 2>/dev/null); do case "$p" in /tmp/environment-manager-*) ;; /tmp/?*) rm -rf -- "$p" ;; esac; done
  [ -z "${DR109_ATT:-}" ] || printf 'DEVRES_ABORTED=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$DR109_ATT"
  return 0
}
DR109_ABORT_DEF="$(declare -f devres_abort)"
trap devres_abort EXIT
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
# ── 4. the shell, this folder's devsnap109.sh again, the servers, the pids (devres108 37–84, copied) ──
# shellcheck disable=SC1091
. "$DR109_SNAP/setopts.sh" 2>/dev/null; . "$DR109_SNAP/shopt.sh" 2>/dev/null
. "$DR109_SNAP/vars.sh"; . "$DR109_SNAP/funcs.sh"
eval "$DR109_ABORT_DEF"   # the snapshot's funcs.sh may hold an older devres_abort: this file's stands
unset -f devsnap109 tmprule109
# shellcheck disable=SC1090
. "$DR109_DEVSNAP"
declare -F devsnap109 >/dev/null && declare -F tmprule109 >/dev/null || { echo "devres109: devsnap109.sh beside this file defined no devsnap109 or no tmprule109"; exit 2; }
[ "$SB" = "$DR109_SB" ] || { echo "devres109: the restored SB is not the snapshot's"; exit 2; }
declare -A DR109_MAP=()
for DR109_P in $(cat "$DR109_SNAP/servers"); do
  DR109_D="$DR109_SNAP/server.$DR109_P"
  mapfile -d '' -t DR109_ARGV < "$DR109_D/argv"; mapfile -d '' -t DR109_ENV < "$DR109_D/env"
  DR109_U="$(cat "$DR109_D/owner")"; DR109_PRE=()
  [ "$DR109_U" = "0" ] || DR109_PRE=(setpriv --reuid "$DR109_U" --regid "$(id -g "$DR109_U" 2>/dev/null || echo "$DR109_U")" --clear-groups --)
  ( cd "$(cat "$DR109_D/cwd")" && exec "${DR109_PRE[@]}" env -i "${DR109_ENV[@]}" "${DR109_ARGV[@]}" >> "$(cat "$DR109_D/out")" 2>> "$(cat "$DR109_D/err")" ) &
  DR109_MAP[$DR109_P]=$!
  # recorded AT ITS FORK (round 4): the start time is fixed then, and exec keeps it; only these, by pid AND start time, are
  # ever stopped by seq109.sh's recovery beside the step's own session
  DR109_TICKS[$!]="$(devres_ticks "$!")"
  [ -z "${DR109_ATT:-}" ] || printf 'SERVER=%s %s\n' "$!" "${DR109_TICKS[$!]:--}" >> "$DR109_ATT"
  echo "  devres109: server $DR109_P → $! (${DR109_ARGV[*]:0:4})"
done
sleep 2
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
# the owners a /tmp entry of the step's own may have (round 4): root (this harness, the deploy scripts) and the book's (the
# product and the readers run as it; seed109's setpriv) — read from the restored book, never typed
DR109_TMPUIDS="0 $(stat -c %u -- "${DATA:-/nonexistent}/plugin.sqlite3" 2>/dev/null)"
case "$DR109_TMPUIDS" in "0 "[0-9]*) ;; *) echo "devres109: the book's owner could not be read (${DATA:-DATA unset}/plugin.sqlite3) — the /tmp rule needs it"; exit 2 ;; esac
[ -z "${DR109_ATT:-}" ] || printf 'TMPUIDS=%s\n' "$DR109_TMPUIDS" >> "$DR109_ATT"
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
# ── 6. the restored shell's marks; the step's starting counts; the step's own work folder ──
export RH109_RESTORED=1 RH109_STEP="$DR109_STEP" RH109_MODE="$DR109_MODE" RH109_CLK0="$DR109_CLK" RH109_WORK="$DR109_WORK"
[ -z "${REHEARSE_MEASURE109:-}" ] || export REHEARSE_MEASURE109
DR109_PASS0="${PASS:-0}"; DR109_FAILN0="${FAILN:-0}"
# ── 7. the trap, wrapped ONCE: devres_keep first, so the run's evidence is kept before the chain's own cleanup removes the
#       sandbox (devres108 85–95; devres_keep leaves a destination already there — round 1 finding 5 —, copies 109's own
#       folder without the four trees it holds from Git, and removes the step's work folder, round 3); devres_tmpend last
#       (round 4), once the chain's cleanup has removed the sandbox ──
devres_keep() {
  local v e
  for v in R107 OUT107 R108 OUT108 H108 R109 OUT109; do
    [ -n "${!v:-}" ] && [ -e "${!v}" ] && [ ! -e "$DR109_KEEP/$v" ] && cp -a "${!v}" "$DR109_KEEP/$v" 2>/dev/null
  done
  if [ -n "${H109:-}" ] && [ -d "$H109" ] && [ ! -e "$DR109_KEEP/H109" ]; then
    mkdir -p "$DR109_KEEP/H109"
    for e in "$H109"/* "$H109"/.[!.]*; do
      [ -e "$e" ] || continue
      case "${e##*/}" in base109|pin|ref|basekb) continue ;; esac
      cp -a "$e" "$DR109_KEEP/H109/" 2>/dev/null
    done
  fi
  [ -f "$SB/anchor-missing" ] && [ ! -e "$DR109_KEEP/anchor-missing" ] && cp -a "$SB/anchor-missing" "$DR109_KEEP/"
  [ -f "$SB/bad-runs" ] && [ ! -e "$DR109_KEEP/bad-runs" ] && cp -a "$SB/bad-runs" "$DR109_KEEP/"
  [ -n "${DR109_WORK:-}" ] && [ "${DR109_WORK%/work109}" = "$DR109_KEEP" ] && rm -rf -- "$DR109_WORK"
  return 0
}
# devres_tmpend — at the step's EXIT, LAST (decided, round 4): every /tmp entry made during the step that the snapshot does
# not carry and the boundary did not already name (devsnap109's tmp.foreign), read by tmprule109 — the step's OWN removed
# and named; any OTHER named loudly ("TMP109 FAIL": after the boundary it cannot be counted in the record, so it goes into
# the attempt file as TMPFOREIGN, and seq109.sh does not finalize the record) and left; then TMPEND, which seq109.sh reads to
# know this sweep ran (it reads /tmp again itself, by the same rule)
devres_tmpend() {
  local r l e carry n_own=0 n_for=0 conc=""
  # round 4's check, new problem 2: the 'own' test cannot tell this step's entries from a concurrent root process's of the
  # same names, so nothing is removed while any process matching seq109.sh's BUSYRX runs outside this step's own session
  # (the release suite, the scheduled cashbook check, another rehearsal, a deploy script): each 'own' entry is then named
  # TMPFOREIGN … concurrent and left, and seq109.sh does not finalize — a trial must not overlap any of those
  if [ -n "${DR109_BUSYRX:-}" ]; then
    conc="$(ps -eo pid=,sid=,args= 2>/dev/null | awk -v me="$(ps -o sid= -p $$ 2>/dev/null | tr -d ' ')" -v rx="$DR109_BUSYRX" '$2 != me { a=$0; sub(/^ *[0-9]+ +[0-9]+ +/, "", a); if (a ~ rx) printf "%s %s; ", $1, substr(a, 1, 80) }')"
  fi
  carry="$DR109_SNAP/tmp.new"; [ ! -s "${DR109_OUT:-/nonexistent}/tmp.new" ] || carry="$DR109_OUT/tmp.new"
  r="$(tmprule109 "${DR109_TMP0:-}" "${DR109_START_EPOCH:-}" "${DR109_TMPUIDS:-}" "${DR109_TMPOWN:-}" "${DR109_TMPX:-}" "$carry" "${DR109_OUT:-/nonexistent}/tmp.foreign" 2>/dev/null)" \
    || { echo "devres109: TMP109 the step's /tmp could not be read at EXIT (${r:-no answer}) — seq109.sh reads it after the step"; [ -z "${DR109_ATT:-}" ] || printf 'TMPEND=unread\n' >> "$DR109_ATT"; return 0; }
  while IFS= read -r l; do
    case "$l" in
      'own '*)
        e="${l#own }"; e="${e%% t=*}"
        if [ -n "$conc" ]; then
          n_for=$((n_for + 1)); echo "devres109: TMP109 FAIL — $e looks like the step's own, but another run is going (${conc%; }) — not removed"
          [ -z "${DR109_ATT:-}" ] || printf 'TMPFOREIGN=%s concurrent\n' "$e" >> "$DR109_ATT"
          continue
        fi
        case "$e" in /tmp/?*) rm -rf -- "$e" ;; esac
        if [ -e "$e" ] || [ -L "$e" ]; then
          n_for=$((n_for + 1)); echo "devres109: TMP109 FAIL — $e, the step's own, could not be removed at EXIT"
          [ -z "${DR109_ATT:-}" ] || printf 'TMPFOREIGN=%s notremoved\n' "$e" >> "$DR109_ATT"
        else
          n_own=$((n_own + 1)); echo "  devres109: removed at EXIT the step's own /tmp entry $e"
        fi ;;
      'foreign '*)
        n_for=$((n_for + 1)); echo "devres109: TMP109 FAIL — ${l#foreign }: made during the step after its boundary, and not the step's own — never carried, never removed; seq109.sh does not finalize this step's record"
        [ -z "${DR109_ATT:-}" ] || printf 'TMPFOREIGN=%s\n' "${l#foreign }" >> "$DR109_ATT" ;;
    esac
  done <<<"$r"
  [ -z "${DR109_ATT:-}" ] || printf 'TMPEND=done own=%s foreign=%s\n' "$n_own" "$n_for" >> "$DR109_ATT"
  return 0
}
. "$DR109_SNAP/trap.sh"
eval "set -- $(trap -p EXIT)"; DR109_EXIT="${3:-}"
case "$DR109_EXIT" in
  *devres_*) echo "devres109: the snapshot's EXIT trap already holds a devres_ token — not a trap devsnap109 saved"; exit 2 ;;
  ''|*';'|*' '|*$'\n'*|*'&') echo "devres109: the snapshot's EXIT trap is empty, spans lines or ends in a separator ('${DR109_EXIT:0:80}') — not the chain's"; exit 2 ;;
esac
trap -- "devres_keep; ${DR109_EXIT}; devres_tmpend" EXIT
# ── the clone forwarded to this worktree's head: $R must be this worktree, on its branch, clean (devres108 96–110). The
#    status read never takes git's optional index lock (round 3; and GIT_OPTIONAL_LOCKS=0 is exported above, round 4) ──
# PART 2'S CHECKOUT (round 5, 28 Dec — measured in the first development trial, P2.1's 108-pre4/pre6): a part-2 step
#    replays 5.18.108's own sections on the checkout 5.18.108's record ran them on, P2BASE109 (bb8420c, its part 2 trial
#    r3), never past it. Since 246a725 HEAD has retired the four wording wrappers, and S108H (:955) copies 3302c88's live
#    six wording files into the clone; on a clone forwarded past 246a725 those copies are four locally edited tracked
#    files, and 5.18.107's and 5.18.108's scripts refuse such a checkout ("STOP: the checkout has 4 locally edited tracked
#    files"; exit 1, nothing changed). At P2BASE109 the six are 3302c88's byte for byte, and the two deploy scripts part 2
#    copies in are this worktree's (each asserted below, before the forward), so the copies change nothing Git sees. Part 3
#    (109.0 on, and the hand runs from P2.6) forwards to this worktree's branch as before: a fast-forward that retires the
#    wrappers, as production's checkout pull does before 5.18.109 is deployed. ──
P2BASE109=bb8420c88409c841e0910b980a5654253fcf82e4
P2WORD109="scripts/tax-wording-now.sh scripts/tax-wording-restore.sh scripts/tax-wording.php scripts/qf-wording-switch-on.sh scripts/qf-wording-restore.sh scripts/qf-wording.php"
devres_forward() {
  local wt br h f tgt
  wt="$(cd "$(dirname "$0")/../../.." && pwd)"
  [ "$R" = "$wt" ] || { echo "devres109: the chain's checkout $R is not this worktree $wt"; exit 2; }
  br="$(git -C "$R" symbolic-ref --short HEAD 2>/dev/null)" || { echo "devres109: $R is not on a branch"; exit 2; }
  [ -z "$(GIT_OPTIONAL_LOCKS=0 git -C "$R" status --porcelain)" ] || { echo "devres109: $R is not clean — commit the harness, its helpers and this machinery there before a development trial (the precondition above)"; exit 2; }
  git -C "$REPO" fetch -q "$R" '+refs/heads/*:refs/remotes/origin/*' || { echo "devres109: the clone's branches could not be refreshed from $R"; exit 2; }
  case "$DR109_STEP" in
    P2.[1-6])
      git -C "$R" merge-base --is-ancestor "$P2BASE109" HEAD || { echo "devres109: part 2's checkout $P2BASE109 is not an ancestor of $br"; exit 2; }
      for f in $P2WORD109; do
        cmp -s <(git -C "$R" show "$P2BASE109:$f" 2>/dev/null) <(git -C "$R" show "3302c88:$f" 2>/dev/null) || { echo "devres109: $f at part 2's checkout ${P2BASE109:0:7} is not 3302c88's — the copies S108H makes would be edits"; exit 2; }
      done
      for f in scripts/deploy-5.18.108.sh scripts/deploy-5.18.107.sh; do
        cmp -s <(git -C "$R" show "$P2BASE109:$f" 2>/dev/null) <(git -C "$R" show "HEAD:$f" 2>/dev/null) || { echo "devres109: $f at part 2's checkout ${P2BASE109:0:7} is not this worktree's — the copy S108H makes would be an edit"; exit 2; }
      done
      git -C "$REPO" merge-base --is-ancestor HEAD "$P2BASE109" 2>/dev/null || { echo "devres109: the clone's HEAD $(git -C "$REPO" rev-parse --short HEAD) is not an ancestor of part 2's checkout ${P2BASE109:0:7}"; exit 2; }
      git -C "$REPO" merge -q --ff-only "$P2BASE109" || { echo "devres109: the clone could not be fast-forwarded to part 2's checkout ${P2BASE109:0:7}"; exit 2; }
      tgt="part 2's checkout, 5.18.108's record commit" ;;
    *)
      git -C "$REPO" fetch -q "$R" "$br" && git -C "$REPO" merge -q --ff-only FETCH_HEAD || { echo "devres109: the clone could not be fast-forwarded to $br"; exit 2; }
      tgt="$br" ;;
  esac
  h="$(git -C "$REPO" rev-parse --short HEAD)"; [ "${#h}" -le 7 ] || git -C "$REPO" config core.abbrev 7
  [ -z "$(GIT_OPTIONAL_LOCKS=0 git -C "$REPO" status --porcelain --untracked-files=no)" ] || { echo "devres109: the clone has locally edited tracked files after the forward: $(GIT_OPTIONAL_LOCKS=0 git -C "$REPO" status --porcelain --untracked-files=no | tr '\n' ' ')"; exit 2; }
  echo "  devres109: the clone at $(git -C "$REPO" rev-parse --short HEAD) ($tgt)"
}
devres_forward
# ── 8. the harness text for this step: above the sourcing block, then the block (part 2) or the step's own text (part 3),
#       then devsnap109 — every boundary asserted (the block's two lines once each; every STEP109 marker once, in §7.2's
#       order, the first after the block). The body is written into the step's work folder, never under /tmp (round 3) ──
DR109_BODY="$DR109_WORK/body-$DR109_STEP.sh"
python3 -I - "$0" "$DR109_BODY" "$DR109_STEP" "$DR109_STEPS" "$DR109_OUT" <<'PY' || { echo "devres109: the rehearsal could not be cut for step $DR109_STEP"; exit 2; }
import sys
src, dst, step, steps, out = sys.argv[1:6]
lines = open(src, encoding='utf-8').read().split('\n')
first = 'H109_PREFIX="$(mktemp -p "${RH109_WORK:-${TMPDIR:-/tmp}}")"'
a = [i for i, l in enumerate(lines) if l.startswith(first)]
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
echo "  devres109: step $DR109_STEP ($DR109_MODE) from $(basename "$DR109_SNAP") (${DR109_SSTEP:-snap2}; PASS=$DR109_PASS0 FAILN=$DR109_FAILN0), started $DR109_START; session $DR109_SID (leader: $DR109_LEADER); its work folder $DR109_WORK"
# shellcheck disable=SC1090
. "$DR109_BODY"
