#!/usr/bin/env bash
# seq109.sh — 5.18.109's rehearsal, step by step, each step ALONE (wip/derive-5.18.109/rehearsal/MAP-rehearse.md §7.1–§7.4;
# known limit 6), development and record alike. Launch it detached, so that a session's end does not end it:
#   RH109_HOME=<rh109 folder> SNAP2=<snap2> WT=<the chain's worktree> [RH109_SCRIPT=… RH109_SCRIPT_SHA256=…] \
#     setsid -f nohup bash seq109.sh dev|record >> <RH109_HOME>/<mode>/seq109.out 2>&1 < /dev/null
# RH109_HOME defaults to the scratchpad's rh109 folder (/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-
# ebc146471ab5/scratchpad/rh109); it must lie outside the worktree (decided, round 2: nothing is written into the worktree
# while the sequence runs). Under it, one folder a mode — dev/ and record/ — each holding snaps/, rec/ (the step records),
# logs/, out/ (each record and its log's tail, the files post109.sh copies), att/ (the attempt files) and seq109.status;
# interrupted steps' sandboxes go to attempts/.
# The steps, in §7.2's order: part 2 — P2.1 … P2.6 (5.18.108's own sections through the 109 cut, from snap2), then part 3 —
# 109.0 (109-0, 109-infra, 109-pre, S0), A1, A2, A3, B1, B2, B3, B4, C, D, E, F, G, H1, H2, I, Z. For each:
#   - a step whose record ($REC/step-<id>.done) exists is skipped: it is never run again, whatever its FAILs (§7.4);
#   - before it, quiet: nothing else runs — no rehearsal (any …/rehearse.sh, devres109), no tests/run.sh or php
#     test_*.php, no release-suite runner (suite_resume.sh, suite_pass.sh), and no process matching deploy-5\.18\.[0-9]+\.sh
#     (the owner's tools refuse while one does: §1 fact 8) — two quiet minutes in a row. Every pattern is written so that
#     it cannot match its own text ([x] classes), as seq108's were;
#   - development: part 2 runs on the interim build (RH109_SCRIPT and RH109_SCRIPT_SHA256, passed through to the steps)
#     before the script is derived and committed; the sequence STOPS before 109.0 while partT records no PERSONA
#     measurement — the measuring run comes next, by hand, from P2.6's snapshot (devres109.sh's header) — and a later start
#     resumes at 109.0 (on the committed script once RH109_SCRIPT is no longer given). No step waits on another;
#   - an interrupted step (a reboot, a SIGKILL: no record, its attempt file left) is RECOVERED before it is run again: only
#     its own recorded servers (pid and start time both matching) are stopped if still alive; any other process naming its
#     sandbox stops the sequence (said, never killed); its sandbox and the start snapshot's /tmp entries are moved aside
#     under $RH109_HOME/attempts/<mode>-<step>-<n>/; its partial log is kept as step-<id>.attempt-<n>.log, named in the
#     status as an interrupted attempt, never a result; and the step runs again WHOLE from its start snapshot (§7.4);
#   - it ends with a record (its counts read from the record; LOG_SHA256_FINAL and LOG_LINES_FINAL appended once its process
#     has exited) or without one: then the sequence STOPS — a later step needs this one's snapshot — and says why;
#   - snapshots kept: snap2, P2.6's (snap3: where the measuring run and H12's proof start — kept always, decided), the
#     latest done step's and the one being written; any other is deleted once the newer step's record exists (about 2.5 GB
#     each; 26 GB free);
#   - each step's record and the tail of its log go to $BASE/out/ — never into the worktree; post109.sh copies them into
#     wip/rehearsal-5.18.109/record/<mode>/ after the last step, for the engineer to commit (this script commits nothing).
# record mode: the record (§7.3 item 5) — on the committed script and harness, declared before it starts: the worktree
# clean, its scripts/deploy-5.18.109.sh and harness committed, the declaration ($REC/declared.txt: the commit, the
# harness's and the script's sha256, snap2, the start) written before the first step; and BEFORE EVERY STEP the worktree
# clean again and at the declared commit (the machinery devres109.sh/devsnap109.sh is copied at start; the harness and its
# helpers are read from the worktree at every step, so the per-step reading is what keeps them the declared ones).
# REHEARSE_MEASURE109 and RH109_H12PROOF are refused: those runs are made by hand, never by the sequence; RH109_SCRIPT is
# refused in record mode. Development records and snapshots never serve the record (its own folders).
# A SIGTERM (a chain's cleanup killing a recycled pid) is logged and ignored; SIGHUP is ignored; a reboot kills it, and the
# next start recovers the interrupted step and resumes there.
set -u
MODE="${1:-}"; case "$MODE" in dev|record) ;; *) echo "seq109: dev or record"; exit 64 ;; esac
for v in REHEARSE_MEASURE109 RH109_H12PROOF; do
  [ -z "${!v:-}" ] || { echo "seq109: $v is set — that run is made by hand from P2.6's snapshot (devres109.sh's header), never by the sequence"; exit 2; }
done
if [ "$MODE" = record ]; then
  for v in RH109_SCRIPT RH109_SCRIPT_SHA256; do [ -z "${!v:-}" ] || { echo "seq109: $v is set — the record rehearses the COMMITTED script"; exit 2; }; done
fi
RH109_HOME="${RH109_HOME:-/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/rh109}"
SNAP2="${SNAP2:?snap2, the chain2 snapshot of devsnap108}"
WT="${WT:?the worktree of the chain, the R that snap2 names}"
WT="$(cd "$WT" && pwd -P)" || { echo "seq109: no worktree $WT"; exit 2; }
mkdir -p "$RH109_HOME" || { echo "seq109: $RH109_HOME could not be made"; exit 2; }
RH109_HOME="$(cd "$RH109_HOME" && pwd -P)"
case "$RH109_HOME/" in "$WT"/*) echo "seq109: RH109_HOME ($RH109_HOME) lies inside the worktree — nothing of a run is written there"; exit 2 ;; esac
STEPS="P2.1 P2.2 P2.3 P2.4 P2.5 P2.6 109.0 A1 A2 A3 B1 B2 B3 B4 C D E F G H1 H2 I Z"
BASE="$RH109_HOME/$MODE"; SNAPS="$BASE/snaps"; REC="$BASE/rec"; LOGS="$BASE/logs"; OUTD="$BASE/out"; ATT="$BASE/att"; ST="$BASE/seq109.status"
mkdir -p "$SNAPS" "$REC" "$LOGS" "$OUTD" "$ATT" "$RH109_HOME/attempts" || { echo "seq109: $BASE could not be made"; exit 2; }
H="$WT/scripts/harness/deploy-5.18.109/rehearse.sh"; DEVDIR="$WT/wip/rehearsal-5.18.109/dev"
say() { printf '%s %s\n' "$(date -u +%FT%TZ)" "$*" >> "$ST"; }
trap 'say "SIGTERM received and ignored (a recycled pid?)"' TERM
trap '' HUP
busy() { pgrep -f 'scripts/harness/[^ ]+/rehearse[.]sh|devres10[9][.]sh|tests/run[.]sh|php test_[a-z0-9_]+[.]php|suite_resum[e][.]sh|suite_pas[s][.]sh|deploy-5[.]18[.][0-9]+[.]s[h]' >/dev/null; }
quiet_wait() { local n=0; while :; do if busy; then n=0; else n=$((n + 1)); [ "$n" -ge 2 ] && break; fi; sleep 60; done; say "$1 quiet"; }
kv() { sed -n "s/^$2=//p" "$1" 2>/dev/null | tail -n1; }
ticks() { sed -E 's/^.*\) //' "/proc/$1/stat" 2>/dev/null | awk '{print $20}'; }   # ticks PID — its start time (/proc/<pid>/stat field 22)
# the machinery is COPIED at start (bash reads a script while it runs); the harness and its helpers are read from the worktree
# at every step — record mode checks before every step that the worktree is clean and at the declared commit
CP="$BASE/run-$(date -u +%Y%m%dT%H%M%SZ)"; mkdir -p "$CP"
cp "$DEVDIR/devres109.sh" "$DEVDIR/devsnap109.sh" "$CP/" && bash -n "$CP/devres109.sh" && bash -n "$CP/devsnap109.sh" && [ -s "$H" ] && bash -n "$H" \
  || { say "seq109 REFUSED: the machinery could not be copied or does not parse ($DEVDIR, $H)"; exit 2; }
[ -s "$SNAP2/files.tar" ] && [ -s "$SNAP2/vars.sh" ] && [ -s "$SNAP2/chain.end" ] || { say "seq109 REFUSED: snap2 is not whole ($SNAP2)"; exit 2; }
clean_at() {   # clean_at — record mode: the worktree clean, the committed script and harness there, HEAD the declared commit
  [ -z "$(git -C "$WT" status --porcelain)" ] || { say "seq109 REFUSED: the record runs a clean worktree ($WT)"; return 1; }
  git -C "$WT" cat-file -e "HEAD:scripts/deploy-5.18.109.sh" 2>/dev/null && git -C "$WT" cat-file -e "HEAD:scripts/harness/deploy-5.18.109/rehearse.sh" 2>/dev/null \
    || { say "seq109 REFUSED: the record runs the COMMITTED script and harness"; return 1; }
  [ ! -e "$REC/declared.txt" ] || [ "$(kv "$REC/declared.txt" COMMIT)" = "$(git -C "$WT" rev-parse HEAD)" ] \
    || { say "seq109 REFUSED: the record was declared on $(kv "$REC/declared.txt" COMMIT); the worktree is at $(git -C "$WT" rev-parse HEAD) — a record never changes what it rehearses"; return 1; }
}
if [ "$MODE" = record ]; then
  clean_at || exit 2
  if [ ! -e "$REC/declared.txt" ]; then
    printf 'DECLARED=%s\nCOMMIT=%s\nHARNESS_SHA256=%s\nSCRIPT_SHA256=%s\nSNAP2=%s\n' "$(date -u +%FT%TZ)" "$(git -C "$WT" rev-parse HEAD)" \
      "$(sha256sum < "$H" | cut -c1-64)" "$(sha256sum < "$WT/scripts/deploy-5.18.109.sh" | cut -c1-64)" "$SNAP2" > "$REC/declared.txt"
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
# recover S START — an interrupted attempt of step S (its attempt file, or its start snapshot's sandbox still on disk)
recover() {
  local s="$1" start="$2" a sbx p t n dest e alive=""
  sbx="$(sed -n 's/^SB=//p' "$start/where")"
  for a in "$ATT"/*.env; do
    [ -f "$a" ] || continue
    p="$(kv "$a" DEVRES_PID)"; t="$(kv "$a" DEVRES_TICKS)"
    if [ -n "$p" ] && [ -n "$t" ] && [ "$(ticks "$p")" = "$t" ]; then say "step $s: the attempt $(basename "$a") is still running (pid $p) — STOPPED, nothing touched"; return 1; fi
    while read -r p t; do
      [ -n "$p" ] && [ -n "$t" ] && [ "$(ticks "$p")" = "$t" ] || continue
      kill "$p" 2>/dev/null; sleep 2; [ "$(ticks "$p")" = "$t" ] && kill -9 "$p" 2>/dev/null
      say "step $s: the interrupted attempt's own server $p (recorded with its start time) stopped"
    done < <(sed -n 's/^SERVER=//p' "$a")
  done
  [ -n "$sbx" ] || { say "step $s: its start snapshot names no sandbox — STOPPED"; return 1; }
  alive="$(pgrep -f -- "$sbx" 2>/dev/null | grep -vx "$$" | paste -sd, -)"
  [ -z "$alive" ] || { say "step $s: process(es) $alive still name the sandbox $sbx and were not started by a recorded attempt — STOPPED; stop them by hand after reading what they are"; return 1; }
  if [ -e "$sbx" ] || [ -n "$(for e in $(cat "$start/tmp.new" 2>/dev/null); do [ -e "$e" ] && echo x; done)" ]; then
    n=1; while [ -e "$RH109_HOME/attempts/$MODE-$s-$n" ]; do n=$((n + 1)); done
    dest="$RH109_HOME/attempts/$MODE-$s-$n"; mkdir -p "$dest/tmp"
    [ ! -e "$sbx" ] || mv "$sbx" "$dest/sb" || { say "step $s: the sandbox $sbx could not be moved aside — STOPPED"; return 1; }
    for e in $(cat "$start/tmp.new" 2>/dev/null); do case "$e" in /tmp/environment-manager-*) continue ;; esac; [ -e "$e" ] && mv "$e" "$dest/tmp/"; done
    for a in "$ATT"/*.env; do [ -f "$a" ] && mv "$a" "$dest/"; done
    say "step $s: the interrupted attempt's sandbox and /tmp entries moved aside to $dest"
  else
    for a in "$ATT"/*.env; do [ -f "$a" ] && mv "$a" "$LOGS/$(basename "$a" .env).att-$(date -u +%Y%m%dT%H%M%SZ)"; done
  fi
  return 0
}
say "seq109 start ($MODE, pid $$): harness $(sha256sum < "$H" | cut -c1-16), devres109 $(sha256sum < "$CP/devres109.sh" | cut -c1-16)$( [ -n "${RH109_SCRIPT:-}" ] && echo ", the interim build ${RH109_SCRIPT_SHA256:0:16}…")"
PREV=""   # the snapshot the next step starts from
for S in $STEPS; do
  if [ -e "$REC/step-$S.done" ]; then
    say "step $S: recorded already ($(kv "$REC/step-$S.done" STEP_PASSED) passed, $(kv "$REC/step-$S.done" STEP_FAILED) failed) — skipped"
    PREV="$(kv "$REC/step-$S.done" SNAP)"; continue
  fi
  START="${PREV:-$SNAP2}"
  [ "$S" = P2.1 ] && START="$SNAP2"
  [ -s "$START/files.tar" ] || { say "step $S: its start snapshot ($START) is missing — STOPPED"; exit 3; }
  if [ "$MODE" = dev ] && [ "$S" = 109.0 ] && [ "$(partt_measured)" != measured ]; then
    say "step 109.0: STOPPED before it — partT records no PERSONA measurement yet. Next, by hand: the measuring run from $SNAPS/P2.6 (devres109.sh's header), persona109.py --dry-run, persona109.py, derive twice, commit; then start this sequence again (it resumes here)"
    exit 0
  fi
  if [ "$MODE" = record ]; then clean_at || exit 2; fi
  # an earlier attempt of this step (no record): recovered, its log kept, named, never a result
  recover "$S" "$START" || exit 3
  if [ -e "$LOGS/step-$S.log" ]; then
    N=1; while [ -e "$LOGS/step-$S.attempt-$N.log" ]; do N=$((N + 1)); done
    mv "$LOGS/step-$S.log" "$LOGS/step-$S.attempt-$N.log"; say "step $S: an interrupted attempt kept as step-$S.attempt-$N.log (not a result)"
  fi
  rm -rf "${SNAPS:?}/$S"; mkdir -p "$SNAPS/$S"; K="$BASE/keep-$S"; rm -rf "${K:?}"; mkdir -p "$K"
  quiet_wait "before step $S"
  say "step $S start from $(basename "$START")"
  ( cd "$WT" && RH109_MODE="$MODE" DR109_SNAP="$START" DR109_STEP="$S" DR109_OUT="$SNAPS/$S" DR109_KEEP="$K" DR109_REC="$REC" DR109_LOG="$LOGS/step-$S.log" \
      DR109_ATT="$ATT/$S.env" bash -c ". $CP/devres109.sh" "$H" ) > "$LOGS/step-$S.log" 2>&1 < /dev/null
  RC=$?
  if [ ! -e "$REC/step-$S.done" ]; then
    say "step $S end rc=$RC WITHOUT a record — STOPPED ($( [ "$RC" = 70 ] && echo "a placeholder: not built yet" || echo "last: $(tail -n1 "$LOGS/step-$S.log" | cut -c1-120)"))"
    rm -rf "${SNAPS:?}/$S"; [ -f "$ATT/$S.env" ] && mv "$ATT/$S.env" "$LOGS/step-$S.att-$(date -u +%Y%m%dT%H%M%SZ)"; exit 3
  fi
  # the step's process has exited: its log is final — its sha256 and line count appended to the record, atomically
  { cat "$REC/step-$S.done"; printf 'LOG_SHA256_FINAL=%s\nLOG_LINES_FINAL=%s\nEXIT_STATUS=%s\n' "$(sha256sum < "$LOGS/step-$S.log" | cut -c1-64)" "$(grep -c '' "$LOGS/step-$S.log")" "$RC"; } > "$REC/.step-$S.done.fin" \
    && mv -f "$REC/.step-$S.done.fin" "$REC/step-$S.done"
  [ -f "$ATT/$S.env" ] && mv "$ATT/$S.env" "$LOGS/step-$S.att"
  say "step $S end rc=$RC: $(kv "$REC/step-$S.done" STEP_PASSED) passed, $(kv "$REC/step-$S.done" STEP_FAILED) failed (cumulative PASS=$(kv "$REC/step-$S.done" PASS) FAILN=$(kv "$REC/step-$S.done" FAILN))"
  cp "$REC/step-$S.done" "$OUTD/" && tail -n 40 "$LOGS/step-$S.log" > "$OUTD/step-$S.log-tail.txt"
  # snapshots kept: snap2, P2.6's (snap3), this step's (now the latest done), and none other — the previous step's goes once
  # this record exists, unless it is snap2 or snap3
  if [ -n "$PREV" ] && [ "$PREV" != "$SNAP2" ] && [ "$PREV" != "$SNAPS/P2.6" ] && [ -d "$PREV" ]; then
    case "$PREV" in "$SNAPS"/*) rm -rf "${PREV:?}"; say "step $S: the previous snapshot $(basename "$PREV") removed (snap2 and snap3 kept)" ;; esac
  fi
  PREV="$SNAPS/$S"; rm -rf "${K:?}"
done
say "seq109 done ($MODE) — every step recorded; next: post109.sh $MODE (the RESULT, and the record's files into the worktree)"
