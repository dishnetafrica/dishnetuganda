#!/usr/bin/env bash
#
# Rehearse scripts/deploy-5.18.109.sh — Part FW's wording and its kit fee on Uganda, O15's plan ids, the price-hi lead ask
# (migration 093) and Parts E, V and U, all off at the copy — deployed over 5.18.108 as production runs it NOW (root
# docs/81 §R.6.3 RD25, amended by §R.6.5 and §R.6.6): 3767406 serving, Part QF off in all four places (absent: production
# never set it), K, Q and W.1 on, v10's place held by the chain's settings text, 092 the ledger's last row, O-9's sentence
# at a fictitious amount reached the way the owner reached it (scripts/fee-amount-now.sh, YES typed), no E, V, U or O15
# key. The script under rehearsal is the derivation's (wip/derive-5.18.109/), pinned to the release commit; every pin is
# read from it here and every expectation computed from Git, from the release's own code or from the script's own texts —
# each text registered once with its count and counted in the script before any case (design §B.9, carried) — never a
# commit, a count of files, a hash or a line number written.
#
# The maps this is built from: wip/derive-5.18.109/rehearsal/MAP-rehearse.md (this file, piece by piece, with S108H —
# scripts/harness/deploy-5.18.108/rehearse.sh — as its source) and MAP-seed.md (the fixtures, rh109-seed.php, rh109q.py,
# rh109-read.php); the open questions answered for this build are recorded where each is applied (search "decided:").
# Where a map and the script differ the script is right; where a map and root docs/81 differ the design is right.
#
# The sandbox is the previous release's rehearsal's, built by its own code: S108H read up to just before 108-10 (its sweeps)
# — the cut asserted, its folder line re-pointed, and its two comparisons against HEAD's retired wording wrappers re-pointed
# to the commit its own clone copies them from (decided: E2/E3 in the 109 cut only; 5.18.108's harness is not changed) — and
# run here as it is, which builds every earlier sandbox the same way, down to the quarantine's, the root of the chain. When
# this file's own sections begin, 108-9's --redeploy has left 5.18.108 serving with Part QF '0' in k and s, the interim tax
# texts, K, Q and W.1 '1'. 109-pre makes production's state now through the real writers; then the snapshot S0 every reset
# returns to, PERSONA, and a 5.18.109 --check GO on it.
#
# RECORDED IN PARTS (root docs/77 §QF.15.8, R2; MAP-rehearse §7). Part 1 is chain2 (the 93–107 chain, 13–14 Dec, snap2),
# reused only while 109-0 reads from Git that nothing the chain runs changed and that no stage of it reads the working
# tree's plugin files beyond its tests/ (ch2rule109, CH-4: ch4rule109, below). Part 2 is 5.18.108's own sections through the
# 109 cut, run from snap2 with the cut's own sourcing block removed (E4), in six steps P2.1–P2.6 at 108's own section
# headings; P2.6's snapshot is snap3, kept always. Part 3 is this file's own sections, in the steps marked by the top-level
# lines "# ══ STEP109 <id> ══" (asserted once each). The step machinery is wip/rehearsal-5.18.109/dev/: devres109.sh
# restores a step's start snapshot (its sandbox, shell and servers; the clock at the snapshot's own reading plus 60 s),
# runs this file's guards (everything above the sourcing block), then the one step, then devsnap109 writes the step's
# snapshot and its PENDING record (step-<id>.pending), which seq109.sh makes the record (step-<id>.done) only once the
# step's process has exited — its EXIT work done, its log final — as its very last act (decided, round 3: a reboot inside
# that window leaves no .done, and the step runs again whole); seq109.sh runs the steps in order, alone, and post109.sh
# sums the records into the RESULT line — never from memory. Snapshots, step records and log tails live OUTSIDE this checkout (RH109_HOME/<mode>/,
# /home/user/rh109 — durable: a record refuses a session scratchpad, round 4; decided, round 2): nothing is written into the
# worktree while a step runs, and post109.sh copies the
# record into wip/rehearsal-5.18.109/record/<mode>/ only after the last step, as files for the engineer to commit. A step
# whose record exists is never run again, whatever its FAILs (design §B.10: no case is re-run to get a pass); an
# interrupted step is run again whole from its start snapshot (seq109.sh). Run whole (bash rehearse.sh), this file builds
# the chain from scratch and runs every section in one shell; the markers are then comments.
#
# THE MODES (decided, round 2). RH109_MODE=record (the default) rehearses the COMMITTED scripts/deploy-5.18.109.sh, with the
# static guard's two lines (VB109_WANT, VBX109_WANT) and partT's PERSONA measurement both required. RH109_MODE=dev takes the
# derivation's interim build by path and sha256 (RH109_SCRIPT, RH109_SCRIPT_SHA256) — or, with no RH109_SCRIPT, the
# committed script once it exists — and RECORDS the static guard and PERSONA as found ("not yet measured") instead of
# refusing: so part 2 and the measuring run are made before the script is derived and committed, and no step waits on
# another. A development record never stands for the record (seq109.sh keeps the two apart, post109.sh refuses a mixed
# record).
#
# THE PRECONDITION AND THE ORDER (round 3). Every step forwards the sandbox's clone to the chain's worktree — the R snap2
# names — and refuses unless that worktree is CLEAN and on a branch the clone can fast-forward to, in development mode too
# (devres109's devres_forward). So that worktree is moved to 5.18.109's branch, and this file, its three helpers
# (rh109q.py, rh109-seed.php, rh109-read.php) and the step machinery (wip/rehearsal-5.18.109/dev/: devres109.sh,
# devsnap109.sh, seq109.sh, post109.sh) are COMMITTED there before the first development step; every later edit is
# committed before the next development trial. The order, each its own act:
#   1. part 2 in development: seq109.sh dev on the interim build (RH109_SCRIPT, RH109_SCRIPT_SHA256) — it stops before 109.0;
#   2. the measuring run, by hand, from dev snap3 (REHEARSE_MEASURE109; devres109.sh's header);
#   3. persona109.py --dry-run, persona109.py, derive twice, commit the script and partT;
#   4. development trials of 109.0, A1 … Z: seq109.sh dev again, each step's edits committed before its trial;
#   5. VB109_WANT and VBX109_WANT written from the readers' output on the final script, commit;
#   6. the record: seq109.sh record (part 2, then part 3) → post109.sh record.
# A step's own temporary files — the cut body devres109 sources, this file's quoted-text reading, the static guard's
# plants, the part-2 cut — are made in the step's work folder (RH109_WORK, devres109's: under the step's keep, removed at
# EXIT), never under /tmp, so that none enters a snapshot or piles up across steps (decided, round 3); run whole, with no
# RH109_WORK, they are made in TMPDIR (or /tmp) and removed at once, as before.
# /tmp (decided, round 4): a step's snapshot carries ONLY $SB and its start snapshot's own entries — by rule, never by
# exclusion. Any other entry made during the step (by the product under rehearsal, PHP, SQLite, the deploy script, the
# chain's tools) is read by devsnap109.sh's tmprule109: the step's own — its owner root or the book's, made since the step
# began, a name the step's processes use (devres109's DR109_TMPOWN, each name with its source), held by no process — is
# removed at the step's EXIT and named; any other is ONE FAIL naming it at the boundary (or, made after it, a line that
# stops seq109.sh finalizing the record), never carried and never removed — so that nothing stops a later step silently.
# Every step also runs with GIT_OPTIONAL_LOCKS=0 (round 4): the 108 chain's guards, re-sourced at every part-2 step, read
# git status and git diff in the chain's worktree, which then never rewrites that worktree's index; git's output is the
# same, the deploy script's git included.
#
# THE MEASURING RUN (PERSONA, root docs/81 §R.6 RD16): a development run with REHEARSE_MEASURE109=<the interim build> (the
# same file as RH109_SCRIPT), made ONLY from P2.6's snapshot (snap3) by devres109 (RH109_RESTORED=1) — never from scratch,
# since the 108 chain prints its own "RH-NOTE PERSONA" line and persona109.py refuses a log holding two. It requires
# partT's PERSONA_MEASURED_ON and PERSONA_MEASURED_PHP empty and stops after 109-pre10 with one line beginning "MEASURE
# ONLY", writing no record. Then, by hand, each its own command: persona109.py --dry-run, persona109.py, derive twice,
# commit. RH109_H12PROOF=1 (development only) likewise runs step 109.0 from snap3 only as far as H12's two proofs (109-infra
# h) and stops, writing no record: H12's proof as its own step (decided).
#
# KNOWN LIMIT (the clock): a resumed step's sandbox clock is its snapshot's reading plus 60 s, while the wall clock runs on.
# chain2's clock read 42–46 days ahead of the wall clock on 13–14 Dec, so snap2's reading lies near the end of January 2027:
# 5.18.108's own 108-infra f ("ahead") in P2.1 holds only while the wall clock is behind it — devres109 prints the margin
# at P2.1's start. 109-infra f reads the resumed clock against the snapshot's own reading instead (RH109_CLK0).
#
# Run it ALONE (design §B.10; known limit 6): A13 and R18 read locks=dropped when another process changes its locks while
# /proc/locks is read; and the owner's tools this rehearsal runs as printed (scripts/fee-amount-now.sh, fw-wording.sh,
# repair-093.sh) refuse while any process's command line matches deploy-5\.18\.[0-9]+\.sh — an agent's shell included
# (MAP-rehearse §1 fact 8). Every deploy-mode run keeps A13's and R18's lines, for reading, never to excuse.
#
# The answers a deploy asks for are TYPED BY PROMPT (run109's typist): the attestation drains type-ahead before it asks
# (fw_tag), so every answer is written into the pty only once its prompt — a registered text — is in the run's own stream.
#
# Everything runs in a sandbox; it never touches this checkout, the server or the network, and refuses to run where the
# server could be. Everything seeded is fictitious: every text an RH109SECRET- value, every phone a number of this
# rehearsal's own range (+2567001090NN, proved free here), every amount one of the fictitious amounts below (never the
# figure production's tax texts carry). The real names it handles — the kit fee's, the support product's and the kits'
# products and plans — are read at run time from the pin's catalogue in Git into 0600 files, never typed, and asserted
# absent from every output and log the script writes, beside the logs that may carry them (design §B.5).
#
#   bash scripts/harness/deploy-5.18.109/rehearse.sh            REHEARSE_KEEP=<dir> keeps every run's full output
#   RH109_MODE=dev RH109_SCRIPT=<interim> RH109_SCRIPT_SHA256=<sha256> bash …/rehearse.sh   a development run, whole
#   (development and record alike, by step: wip/rehearsal-5.18.109/dev/seq109.sh — see its header)
set -u
# ── 109-0 the guards (S108H 63–189, one release on; MAP-rehearse §2) ─────────────────────────────────────────────────────
for f in /data/ucrm /opt/dishnet /var/run/docker.sock /run/docker.sock; do
  [ -e "$f" ] && { echo "refusing: $f exists — this looks like the server, and this rehearsal must never run there"; exit 2; }
done
H109_DIR="$(cd "$(dirname "$0")" && pwd)"
H109_ROOT="$(cd "$H109_DIR/../../.." && pwd)"
case "$H109_DIR/:$(pwd -P)/" in */data/ucrm/*|*/opt/dishnet/*|*/root/dnb-*) echo "refusing: a server path ($H109_DIR, $(pwd -P))"; exit 2 ;; esac
# the sourced 108 cut reads REHEARSE_MEASURE108 (S108H 76–86): set, it would measure 5.18.108's PERSONA inside this run
[ -z "${REHEARSE_MEASURE108:-}" ] || { echo "refusing: REHEARSE_MEASURE108 is set — the 108 cut this rehearsal runs would read it; this rehearsal measures with REHEARSE_MEASURE109 alone"; exit 2; }
F109=scripts/deploy-5.18.109.sh; F108_109=scripts/deploy-5.18.108.sh
V109_EARLY="${F109#scripts/deploy-}"; V109_EARLY="${V109_EARLY%.sh}"   # the release this file rehearses, read off the script's own name
# repair-093.sh's log folder defaults to /root/dnb-$V; every run here gives DNB_REPAIR_LOG_DIR, and the folder must never
# appear (MAP-rehearse §2, 63–71): read here before anything, again by devsnap109 at each step's end and at 109-10
ROOTOUT109="/root/dnb-$V109_EARLY"
[ ! -e "$ROOTOUT109" ] || { echo "refusing: $ROOTOUT109 exists before the run — a tool of this release wrote outside the sandbox, or the server's folder is here; remove it only after reading what wrote it"; exit 2; }
# ── 109-0a the mode and the script under rehearsal (decided, round 2: the development mode). RH109_MODE is record (the
# default) or dev:
#   record  the committed scripts/deploy-5.18.109.sh, tracked and HEAD's; RH109_SCRIPT, RH109_SCRIPT_SHA256,
#           REHEARSE_MEASURE109 and RH109_H12PROOF refused; 109-0s's two lines and partT's measurement required;
#   dev     the interim build by path AND sha256 — RH109_SCRIPT=<a file outside this checkout>, RH109_SCRIPT_SHA256=<its
#           64 hex>, the sha256 read here and compared, never trusted — or, with neither given, the committed script once
#           it exists; 109-0s's static guard and partT's PERSONA measurement are RECORDED as found, never enforced.
# The measuring run is a development run with REHEARSE_MEASURE109=<the interim build> (RH109_SCRIPT, where given, the same
# file), only in a shell restored from a snapshot (RH109_RESTORED=1, devres109's): from scratch the 108 chain's own RH-NOTE
# PERSONA line would share the log, and persona109.py refuses a log holding two (MAP-rehearse §1 fact 6, §4). SRC109 is the
# source, SCRIPT_SOURCE109 interim or committed, SCRIPT_SHA109 its sha256; MEASURE109 is non-empty in the measuring run
# alone. Every one is set here, unconditionally, so that no value restored from a snapshot survives into a step. ──
MODE109="${RH109_MODE:-record}"
case "$MODE109" in dev|record) ;; *) echo "refusing: RH109_MODE is dev or record (unset: record), not '$MODE109'"; exit 2 ;; esac
MEASURE109=""; SRC109=""; SCRIPT_SOURCE109=""; SCRIPT_SHA109=""
case "${RH109_H12PROOF:-}" in
  '') ;;
  1) [ "$MODE109" = dev ] || { echo "refusing: RH109_H12PROOF (H12's proofs alone, no record) is a development run — RH109_MODE=dev"; exit 2; }
     [ -z "${REHEARSE_MEASURE109:-}" ] || { echo "refusing: RH109_H12PROOF and REHEARSE_MEASURE109 are two different runs"; exit 2; } ;;
  *) echo "refusing: RH109_H12PROOF is 1 or unset (${RH109_H12PROOF})"; exit 2 ;;
esac
# RH109_WORK is devres109's alone (round 3: the step's work folder, where the harness's own temporary files are made): given
# only in a restored shell (RH109_RESTORED=1), and a folder that exists — a stray value in a whole run's environment is refused
[ -z "${RH109_WORK:-}" ] || { [ "${RH109_RESTORED:-}" = 1 ] && [ -d "$RH109_WORK" ]; } \
  || { echo "refusing: RH109_WORK ($RH109_WORK) is devres109's — the step's work folder, set by it with RH109_RESTORED=1 — not this run's"; exit 2; }
if [ "$MODE109" = record ]; then
  for v109 in RH109_SCRIPT RH109_SCRIPT_SHA256 REHEARSE_MEASURE109; do
    [ -z "${!v109:-}" ] || { echo "refusing: $v109 is set — a record rehearses the COMMITTED $F109; the interim build is a development input (RH109_MODE=dev)"; exit 2; }
  done
fi
if [ -n "${REHEARSE_MEASURE109:-}" ]; then
  MEASURE109="$(readlink -e -- "$REHEARSE_MEASURE109" 2>/dev/null)" || MEASURE109=""
  [ -n "$MEASURE109" ] && [ -f "$MEASURE109" ] && [ -r "$MEASURE109" ] && [ -s "$MEASURE109" ] \
    || { echo "refusing: REHEARSE_MEASURE109 names no readable, non-empty file (${REHEARSE_MEASURE109}) — the measuring run takes the derivation's interim build"; exit 2; }
  [ "${RH109_RESTORED:-}" = "1" ] \
    || { echo "refusing: REHEARSE_MEASURE109 is made only from a snapshot restored by devres109 (RH109_RESTORED=1), never from scratch — the 108 chain's own RH-NOTE PERSONA line would share the log, and persona109.py refuses it (MAP-rehearse §1 fact 6)"; exit 2; }
fi
if [ "$MODE109" = dev ] && [ -n "${RH109_SCRIPT:-$MEASURE109}" ]; then
  SRC109="$(readlink -e -- "${RH109_SCRIPT:-$MEASURE109}" 2>/dev/null)" || SRC109=""
  [ -n "$SRC109" ] && [ -f "$SRC109" ] && [ -r "$SRC109" ] && [ -s "$SRC109" ] \
    || { echo "refusing: RH109_SCRIPT names no readable, non-empty file (${RH109_SCRIPT:-$MEASURE109})"; exit 2; }
  [ -z "$MEASURE109" ] || [ "$SRC109" = "$MEASURE109" ] || { echo "refusing: REHEARSE_MEASURE109 ($MEASURE109) and RH109_SCRIPT ($SRC109) name different files"; exit 2; }
  case "$SRC109/" in "$H109_ROOT"/*) echo "refusing: RH109_SCRIPT names a file inside this checkout ($SRC109) — the interim build is the derivation's, outside it; the committed script is rehearsed with no RH109_SCRIPT"; exit 2 ;; esac
  case "${RH109_SCRIPT_SHA256:-}" in *[!0-9a-f]*|'') echo "refusing: RH109_SCRIPT_SHA256 must give the interim build's sha256, 64 hexadecimal digits (${RH109_SCRIPT_SHA256:-none})"; exit 2 ;; esac
  [ "${#RH109_SCRIPT_SHA256}" = 64 ] || { echo "refusing: RH109_SCRIPT_SHA256 is not 64 hexadecimal digits"; exit 2; }
  SCRIPT_SHA109="$(sha256sum < "$SRC109" | cut -c1-64)"
  [ "$SCRIPT_SHA109" = "$RH109_SCRIPT_SHA256" ] \
    || { echo "refusing: the interim build $SRC109 reads sha256 ${SCRIPT_SHA109:0:16}…, not the RH109_SCRIPT_SHA256 given (${RH109_SCRIPT_SHA256:0:16}…) — a development run names the build it rehearses by its bytes"; exit 2; }
  SCRIPT_SOURCE109=interim
else
  SRC109="$H109_ROOT/$F109"
  [ -f "$SRC109" ] || { echo "refusing: the checkout has no $F109 — until it is derived and committed, rehearse in development mode: RH109_MODE=dev RH109_SCRIPT=<the interim build> RH109_SCRIPT_SHA256=<its sha256> (and the measuring run with REHEARSE_MEASURE109, from snap3)"; exit 2; }
  git -C "$H109_ROOT" ls-files --error-unmatch "$F109" >/dev/null 2>&1 || { echo "refusing: $F109 is not committed — commit it, then rehearse (an interim build is rehearsed in development mode only)"; exit 2; }
  GIT_OPTIONAL_LOCKS=0 git -C "$H109_ROOT" diff --quiet HEAD -- "$F109" || { echo "refusing: $F109 differs from the committed one — commit it, then rehearse"; exit 2; }
  SCRIPT_SOURCE109=committed; SCRIPT_SHA109="$(sha256sum < "$SRC109" | cut -c1-64)"
fi
# ── 109-0b the pins, each read from the script (S108H 87–112, one release on): the release commit in short and full form,
# the full one the checkout's own object and the short one resolving to it alone, on the release branch the script names;
# T1's count; the version the script's own name gives. The baseline is 5.18.108's own pin, read from both scripts. ──
sv109e() { sed -nE "s/^$2=\"([^\"]*)\".*/\1/p" "$1" 2>/dev/null | head -1; }   # sv109e FILE NAME — a quoted value the script states at a line's start
P109_EARLY="$(sv109e "$SRC109" EXPECTED_PLUGIN_COMMIT)"; P109F_EARLY="$(sv109e "$SRC109" EXPECTED_PLUGIN_COMMIT_FULL)"
T1_EARLY109="$(sv109e "$SRC109" T1_SIGNATURE)"; REL109_EARLY="$(sv109e "$SRC109" RELEASE_BRANCH)"
case "$P109_EARLY" in __*|'') echo "refusing: $F109 is not pinned to a release commit (${P109_EARLY:-none})"; exit 2;; esac
case "$P109F_EARLY" in *[!0-9a-f]*|'') echo "refusing: $F109's full pin is not a commit in hexadecimal (${P109F_EARLY:-none})"; exit 2 ;; esac
case "$P109F_EARLY" in "$P109_EARLY"*) [ "${#P109F_EARLY}" = "40" ] || { echo "refusing: $F109 does not pin its release commit in full"; exit 2; } ;;
  *) echo "refusing: $F109's full pin does not begin with its short one"; exit 2 ;; esac
case "$T1_EARLY109" in [1-9]*' passed, 0 failed rc=0') ;; *) echo "refusing: $F109 does not pin T1's count (T1_SIGNATURE=${T1_EARLY109:-none})"; exit 2;; esac
[ "$(sv109e "$SRC109" EXPECTED_VERSION)" = "$V109_EARLY" ] && [ "$REL109_EARLY" = "release/$V109_EARLY" ] \
  || { echo "refusing: the script names version $(sv109e "$SRC109" EXPECTED_VERSION) and branch ${REL109_EARLY:-none}, not $V109_EARLY and release/$V109_EARLY"; exit 2; }
[ "$(git -C "$H109_ROOT" rev-parse -q --verify "$P109F_EARLY^{commit}" 2>/dev/null)" = "$P109F_EARLY" ] \
  && [ "$(git -C "$H109_ROOT" rev-parse -q --verify "$P109_EARLY^{commit}" 2>/dev/null)" = "$P109F_EARLY" ] \
  || { echo "refusing: the checkout does not hold $V109_EARLY's pin $P109F_EARLY, or $P109_EARLY does not name it alone"; exit 2; }
[ -n "$(git -C "$H109_ROOT" for-each-ref --contains "$P109F_EARLY" --format='%(refname)' "refs/heads/$REL109_EARLY" "refs/remotes/origin/$REL109_EARLY" 2>/dev/null)" ] \
  || { echo "refusing: $P109_EARLY is not on $REL109_EARLY (neither the local branch nor origin's holds it)"; exit 2; }
[ -f "$H109_ROOT/$F108_109" ] || { echo "refusing: the checkout has no $F108_109"; exit 2; }
B109_EARLY="$(sv109e "$SRC109" BASELINE_COMMIT)"; B109F_EARLY="$(sv109e "$SRC109" BASELINE_COMMIT_FULL)"
[ -n "$B109_EARLY" ] && [ "$(sv109e "$H109_ROOT/$F108_109" EXPECTED_PLUGIN_COMMIT)" = "$B109_EARLY" ] && [ "$(sv109e "$H109_ROOT/$F108_109" EXPECTED_PLUGIN_COMMIT_FULL)" = "$B109F_EARLY" ] \
  && [ "$(sv109e "$SRC109" BASELINE_VERSION)" = "$(sv109e "$H109_ROOT/$F108_109" EXPECTED_VERSION)" ] \
  || { echo "refusing: $F108_109 is not pinned to the baseline $F109 names (${B109_EARLY:-none})"; exit 2; }
# ── 109-0c the derivation's measured values (S108H 113–177; MAP-rehearse §1 fact 5). partB's MEASURED read with Python's
# ast, as 5.18.108's was, but in 5.18.109's shape: each entry's state is the NAME MEASURED_STATE (resolved here: assigned
# once, at module level, to the string "measured") or the literal "measured"; MEASURED_ON is the pin in full. S108H's
# reader (v.elts[1].value) would fail on a Name. partT's PERSONA measurement read as before: each of PERSONA_MEASURED_ON
# and PERSONA_MEASURED_PHP assigned once, at module level, to a string; the record run needs both set — the commit in full
# whose plugin tree outside tests/, tests/fixtures/fw_prompt.php counted in (partT's own rule), is the pin's — the
# measuring run needs both empty. ──
MSR109_EARLY="$(python3 -I - "$H109_ROOT/wip/derive-5.18.109/partB.py" <<'PY' 2>/dev/null
import ast, sys
tree = ast.parse(open(sys.argv[1], encoding='utf-8').read())
consts = {}
for node in tree.body:
    if isinstance(node, ast.Assign) and isinstance(node.value, ast.Constant) and isinstance(node.value.value, str):
        for t in node.targets:
            if isinstance(t, ast.Name):
                consts.setdefault(t.id, []).append(node.value.value)
state = consts.get('MEASURED_STATE', [])
on = consts.get('MEASURED_ON', [])
if state != ['measured'] or len(on) != 1:
    print('state=%s on=%s' % ('|'.join(state) or 'unread', len(on)))
    sys.exit(0)
meas = [n for n in tree.body if isinstance(n, ast.Assign) and any(getattr(t, 'id', '') == 'MEASURED' for t in n.targets)]
if len(meas) != 1 or not isinstance(meas[0].value, ast.Dict):
    print('measured=unread')
    sys.exit(0)
names, bad = [], []
for k, v in zip(meas[0].value.keys, meas[0].value.values):
    name = k.value if isinstance(k, ast.Constant) else '?'
    names.append(name)
    e = v.elts[1] if isinstance(v, ast.Tuple) and len(v.elts) >= 2 else None
    ok = (isinstance(e, ast.Name) and e.id == 'MEASURED_STATE') or (isinstance(e, ast.Constant) and e.value == 'measured')
    if not ok:
        bad.append(name)
print('measured=%d expected=%s on=%s' % (len(names) - len(bad), ','.join(bad) or '-', on[0]))
PY
)"
case "$MSR109_EARLY" in "measured="[1-9]*" expected=- on=$P109F_EARLY") ;; *) echo "refusing: the derivation's MEASURED table reads ${MSR109_EARLY:-unread} — every entry measured (its state MEASURED_STATE, \"measured\"), on the pin in full ($P109F_EARLY), or an interim build of partB's values is never rehearsed"; exit 2 ;; esac
PT109_EARLY="$(python3 -I - "$H109_ROOT/wip/derive-5.18.109/partT.py" <<'PY' 2>/dev/null
import ast, re, sys
tree = ast.parse(open(sys.argv[1], encoding='utf-8').read())
want = ('PERSONA_MEASURED_ON', 'PERSONA_MEASURED_PHP')
got = {w: [] for w in want}
for node in ast.walk(tree):
    tg = node.targets if isinstance(node, ast.Assign) else [node.target] if isinstance(node, (ast.AnnAssign, ast.AugAssign)) else []
    for t in tg:
        if getattr(t, 'id', '') in want:
            got[t.id].append(node)
val = {}
for w in want:
    ns = got[w]
    if len(ns) != 1 or ns[0] not in tree.body or not isinstance(ns[0], ast.Assign) \
            or not isinstance(ns[0].value, ast.Constant) or not isinstance(ns[0].value.value, str):
        print('unread:%s' % w)
        sys.exit(0)
    val[w] = ns[0].value.value
on, php = val['PERSONA_MEASURED_ON'], val['PERSONA_MEASURED_PHP']
phpc = ('empty' if php == '' else 'blank' if not php.strip() else 'set' if re.fullmatch(r'8\.1\.\d+', php)
        or re.fullmatch(r'8\.3\.\d+ — \S.{20,}', php) else 'unformed')
print('on=%s php=%s' % (on if re.fullmatch(r'[0-9a-f]{40}', on) else 'empty' if on == '' else 'malformed', phpc))
PY
)"
PLUG109_EARLY="$(sv109e "$SRC109" PLUGIN)"; FWP109_EARLY="$(sv109e "$SRC109" FW_PROMPT)"
[ -n "$PLUG109_EARLY" ] || { echo "refusing: $F109 names no plugin folder (PLUGIN)"; exit 2; }
case "$FWP109_EARLY" in tests/*.php) ;; *) echo "refusing: $F109 names no fixture under tests/ as FW_PROMPT (${FWP109_EARLY:-none})"; exit 2 ;; esac
# tree109e COMMIT — partT's tree rule (partT.py's tree(), the measured-tree rule): the plugin's tree outside tests/, the
# one fixture FW_PROMPT counted in; Git's own lines (MAP-rehearse §2, 161–176; partT's open question 1)
tree109e() { git -C "$H109_ROOT" ls-tree -r "$1" -- "$PLUG109_EARLY" 2>/dev/null | awk -F'\t' -v t="$PLUG109_EARLY/tests/" -v f="$PLUG109_EARLY/$FWP109_EARLY" 'index($2, t) != 1 || $2 == f'; }
# the rule's positive control: on the pin, the filtered tree holds exactly one tests/ line — the fixture's — and the whole
# tree holds more lines than the filtered one (the filter took the rest of tests/ out)
NTA109_EARLY="$(git -C "$H109_ROOT" ls-tree -r "$P109F_EARLY" -- "$PLUG109_EARLY" 2>/dev/null | grep -c .)"; NTR109_EARLY="$(tree109e "$P109F_EARLY" | grep -c .)"
NTT109_EARLY="$(tree109e "$P109F_EARLY" | awk -F'\t' -v t="$PLUG109_EARLY/tests/" 'index($2, t) == 1 { print $2 }')"
[ "$NTT109_EARLY" = "$PLUG109_EARLY/$FWP109_EARLY" ] && [ "${NTR109_EARLY:-0}" -ge 1 ] 2>/dev/null && [ "${NTA109_EARLY:-0}" -gt "${NTR109_EARLY:-0}" ] 2>/dev/null \
  || { echo "refusing: the measured-tree rule did not read as partT's on the pin (tests/ lines kept: ${NTT109_EARLY:-none}; ${NTR109_EARLY:-?} of ${NTA109_EARLY:-?} lines)"; exit 2; }
PON109_EARLY=""; PERSONA109=""   # measured (partT records it, on the pin's tree) or unmeasured (the measuring run, or development before it)
if [ -n "$MEASURE109" ]; then
  [ "$PT109_EARLY" = "on=empty php=empty" ] \
    || { echo "refusing: REHEARSE_MEASURE109 measures PERSONA, but partT reads ${PT109_EARLY:-unread} — the measuring run is made before partT records a measurement, never after; rehearse the committed script instead"; exit 2; }
  PERSONA109=unmeasured
elif [ "$MODE109" = dev ] && [ "$PT109_EARLY" = "on=empty php=empty" ]; then
  PERSONA109=unmeasured   # development before the measuring run: recorded at 109-0b as not yet measured, never refused
else
  PON109_EARLY="${PT109_EARLY#on=}"; PON109_EARLY="${PON109_EARLY%% *}"
  case "$PT109_EARLY|$PON109_EARLY" in "on=$PON109_EARLY php=set|"*) ;; *) PON109_EARLY="" ;; esac
  case "$PON109_EARLY" in *[!0-9a-f]*|'') PON109_EARLY="" ;; esac
  [ "${#PON109_EARLY}" = "40" ] \
    || { echo "refusing: partT's PERSONA measurement reads ${PT109_EARLY:-unread} — PERSONA_SIGNATURE is not measured: make the measuring run (RH109_MODE=dev, REHEARSE_MEASURE109=<the interim build>, from snap3), record it with persona109.py, derive twice, commit (MAP-rehearse §4)"; exit 2; }
  git -C "$H109_ROOT" cat-file -e "$PON109_EARLY^{commit}" 2>/dev/null \
    && [ "$(tree109e "$PON109_EARLY" | sha256sum | cut -c1-64)" = "$(tree109e "$P109F_EARLY" | sha256sum | cut -c1-64)" ] \
    || { echo "refusing: partT's PERSONA was measured on ${PON109_EARLY:0:7}, whose plugin tree outside tests/ (the fixture counted in) is not the pin's ${P109_EARLY} — measure again (partT's own rule)"; exit 2; }
  PERSONA109=measured
fi
# ── 109-0d the helpers beside this file (rh109q.py, its readers; rh109-seed.php, its plants through the release's own
# classes; rh109-read.php, its read-only PHP readers), each parsing; no bytecode cache beside them. ──
for f109 in rh109q.py rh109-seed.php rh109-read.php; do [ -f "$H109_DIR/$f109" ] || { echo "refusing: this rehearsal's helper $f109 is not beside it"; exit 2; }; done
python3 -I -c 'import ast, sys; ast.parse(open(sys.argv[1]).read())' "$H109_DIR/rh109q.py" 2>/dev/null || { echo "refusing: rh109q.py does not parse"; exit 2; }
for f109 in rh109-seed.php rh109-read.php; do php -l "$H109_DIR/$f109" >/dev/null 2>&1 || { echo "refusing: $f109 does not parse"; exit 2; }; done
[ ! -e "$H109_DIR/__pycache__" ] || { echo "refusing: a __pycache__ beside the helpers — remove it"; exit 2; }
# ── 109-0e the owner's tools this rehearsal runs as printed — each the committed one: tracked, and the working copy HEAD's
# (MAP-rehearse §1 fact 8, §2 184–189; MAP-seed §5 0e). The 108 chain's own 0e (its wrappers, retired at HEAD) still runs
# inside the cut. ──
TOOLS109="scripts/fee-amount-now.sh scripts/fee-amount-restore.sh scripts/fee-amount.php scripts/fw-wording.sh scripts/fw-wording.php scripts/repair-093.sh scripts/repair-093.php"
for f109 in $TOOLS109; do
  git -C "$H109_ROOT" ls-files --error-unmatch "$f109" >/dev/null 2>&1 || { echo "refusing: $f109 is not committed — commit it, then rehearse"; exit 2; }
  GIT_OPTIONAL_LOCKS=0 git -C "$H109_ROOT" diff --quiet HEAD -- "$f109" || { echo "refusing: $f109 differs from the committed one — commit it, then rehearse"; exit 2; }
done
# ── 109-0g chain2's reuse (decided: chain2 is part 1 only while this holds; MAP-rehearse §1 fact 2, §7.2; MAP-seed FX-12).
# Read from Git, never assumed. CH2 is the commit chain2 ran on — the clone's HEAD as 5.18.104's section recorded it
# (HEADB104), read from the restored shell, never typed; from scratch HEADB104 is this run's own HEAD and the reading is
# trivially the same. ch2rule109 COMMIT prints "chain=<files changed> plugin=<n> tests=<n> wt=<all>/<tests> named=<bad>/<seen>":
#   chain   every file the 93–107 chain runs or reads at run time — the WHOLE folders of the quarantine's harness and of
#           5.18.93's to 5.18.107's (every stage loads its helpers from its own folder, and a restored shell points
#           H10X_DIR at the worktree: rh10Xq.py, rh10X-seed.php, rh103-cat.php, rh104-clock.c, 107's boot.php …), their
#           deploy scripts, the quarantine's own script, deploy-hybrid.sh, and scripts/sales-followup.sh and
#           sales-followup-report.sh (harnesses 104–107 copy both from $R) — changed between COMMIT and HEAD (0);
#   ctl     the same diff over 5.18.108's harness folder, which changed since chain2 (its E2/E3 commit): at least 1, the
#           reading's control;
#   plugin  the plugin's files that changed between COMMIT and HEAD (said); tests: how many of them under tests/ (0);
#   wt      in the chain's harnesses at HEAD, every line naming the WORKING TREE's plugin (…_ROOT/$P or $R/$P) / those that
#           name its tests/ alone — equal, and at least one: the reading's control (5.18.106's and 5.18.107's number sweeps);
#   named   for each changed plugin file, the chain's lines naming it that read it otherwise than from a commit (git -C
#           "$REPO" … or the delta helper dl) / the lines naming it at all, through the list variable that holds it (0/≥0).
# Every install of the chain is install_commit (git archive of a commit), so a working-tree change it never names cannot
# reach it; the only working-tree plugin files a stage reads are $P/tests/ (5.18.106's and 5.18.107's number sweeps), safe
# while tests=0. ch4rule109 reads CH-4 (FIXTURES FS-12): every deploy script of the chain checks out a pinned commit before
# each of its two executed deploy-hybrid.sh runs — four checkout -q lines each, two forward and two returns — and runs it a
# third time as `--check` only (it installs nothing: FS-12). ──
ch2rule109() {
  python3 -I - "$H109_ROOT" "$1" "$PLUG109_EARLY" <<'PY' 2>/dev/null || echo 'chain=unread'
import re, subprocess, sys
root, at, P = sys.argv[1:4]
def git(*a):
    return subprocess.run(['git', '-C', root] + list(a), capture_output=True, text=True, check=True).stdout
hs = ['scripts/harness/quarantine-stray-store/rehearse.sh'] + ['scripts/harness/deploy-5.18.%d/rehearse.sh' % v for v in range(93, 108)]
dirs = ['scripts/harness/quarantine-stray-store'] + ['scripts/harness/deploy-5.18.%d' % v for v in range(93, 108)]
runs = dirs + ['scripts/deploy-5.18.%d.sh' % v for v in range(93, 108)] + ['scripts/quarantine-stray-store.sh', 'scripts/deploy-hybrid.sh',
                                                                          'scripts/sales-followup.sh', 'scripts/sales-followup-report.sh']
there = [r for r in runs if git('ls-tree', '--name-only', 'HEAD', '--', r).strip()]
assert len(there) == len(runs), ('a file of the chain is not at HEAD', sorted(set(runs) - set(there)))
chain = [l for l in git('diff', '--name-only', at, 'HEAD', '--', *runs).split('\n') if l]
ctl = [l for l in git('diff', '--name-only', at, 'HEAD', '--', 'scripts/harness/deploy-5.18.108').split('\n') if l]
plug = [l for l in git('diff', '--name-only', at, 'HEAD', '--', P).split('\n') if l]
tests = [l for l in plug if l.startswith(P + '/tests/')]
wt_all = wt_tests = 0
bad = seen = 0
texts = {h: git('show', 'HEAD:' + h) for h in hs if git('ls-tree', '--name-only', 'HEAD', '--', h).strip()}
WT = re.compile(r'(?:_ROOT|\$R|\$\{R\})/\$P\b')
for t in texts.values():
    for l in t.split('\n'):
        if l.lstrip().startswith('#'):
            continue
        if WT.search(l):
            wt_all += 1
            if all(m.group(0) and l[m.end():].startswith('/tests') for m in WT.finditer(l)):
                wt_tests += 1
for f in plug:
    tail = f[len(P) + 1:]
    for t in texts.values():
        L = t.split('\n')
        holders = [re.match(r'\s*([A-Z][A-Z0-9_]*)=', l) for l in L if tail in l and not l.lstrip().startswith('#')]
        for m in holders:
            seen += 1
            if not m:
                bad += 1
                continue
            v = m.group(1)
            uses = [l for l in L if re.search(r'\$\{?%s\b' % v, l) and not re.match(r'\s*%s=' % v, l) and not l.lstrip().startswith('#')]
            bad += sum(1 for l in uses if not ('git -C "$REPO"' in l or '<(dl ' in l or 'wc -w' in l))
print('chain=%d plugin=%d tests=%d wt=%d/%d named=%d/%d ctl=%d' % (len(chain), len(plug), len(tests), wt_all, wt_tests, bad, seen, len(ctl)))
PY
}
# ch4rule109 — CH-4 at HEAD (FIXTURES FS-12, measured 27 Dec): each scripts/deploy-5.18.N.sh, N = 93 … 107, holds exactly
# four code lines with "checkout -q": two forward ("$EXPECTED_PLUGIN_COMMIT", inside if [ -n "$PIN_CHECKOUT" ], and
# "$BASELINE_COMMIT") and two returns ("$ref", "$DEPLOY_REF"); exactly three code lines naming bash
# "$REPO/scripts/deploy-hybrid.sh" — two executed deploys (without --check), each one or two lines after a forward checkout
# with no function head between, and one `--check` (FS-12, measured 28 Dec: on the line that begins
# echo "  --check says:"; — it installs nothing, reading only the manifest's existence, the container's record and Git's
# history); and assigns PIN_CHECKOUT=1 once, at the top level. Prints "ch4=<scripts that hold>/<scripts> co= fwd= ret= dh=
# dhc= pin= bad=<N,…|->" — the totals the control (4, 2, 2, 2, 1 and 1 a script, computed from the count of scripts, never
# typed: over the fifteen, 60 checkout lines and 45 deploy-hybrid lines, 30 executed and 15 --check)
ch4rule109() {
  python3 -I - "$H109_ROOT" <<'PY' 2>/dev/null || echo 'ch4=unread'
import re, subprocess, sys
root = sys.argv[1]
def show(p):
    return subprocess.run(['git', '-C', root, 'show', 'HEAD:' + p], capture_output=True, text=True, check=True).stdout
tot = dict(co=0, fwd=0, ret=0, dh=0, dhc=0, pin=0)
good, bad, n = 0, [], 0
for v in range(93, 108):
    n += 1
    L = show('scripts/deploy-5.18.%d.sh' % v).split('\n')
    code = lambda l: l.strip() and not l.lstrip().startswith('#')
    co = [i for i, l in enumerate(L) if code(l) and 'checkout -q' in l]
    f1 = [i for i in co if 'checkout -q "$EXPECTED_PLUGIN_COMMIT"' in L[i]]
    f2 = [i for i in co if 'checkout -q "$BASELINE_COMMIT"' in L[i]]
    r1 = [i for i in co if 'checkout -q "$ref"' in L[i]]
    r2 = [i for i in co if 'checkout -q "$DEPLOY_REF"' in L[i]]
    dha = [i for i, l in enumerate(L) if code(l) and 'bash "$REPO/scripts/deploy-hybrid.sh"' in l]
    dh = [i for i in dha if 'deploy-hybrid.sh" --check' not in L[i]]
    dhc = [i for i in dha if 'bash "$REPO/scripts/deploy-hybrid.sh" --check' in L[i]]
    pin = [i for i, l in enumerate(L) if re.match(r'\s*PIN_CHECKOUT=', l)]
    tot['co'] += len(co); tot['fwd'] += len(f1) + len(f2); tot['ret'] += len(r1) + len(r2); tot['dh'] += len(dh); tot['dhc'] += len(dhc); tot['pin'] += len(pin)
    ok = len(co) == 4 and len(f1) == len(f2) == len(r1) == len(r2) == 1 and len(dh) == 2 and len(dhc) == 1 and len(dha) == 3 \
        and L[dhc[0]].lstrip().startswith('echo "  --check says:"; bash "$REPO/scripts/deploy-hybrid.sh" --check') \
        and len(pin) == 1 and L[pin[0]] == 'PIN_CHECKOUT=1'
    if ok:
        ok = any('if [ -n "$PIN_CHECKOUT" ]' in L[j] for j in range(max(0, f1[0] - 4), f1[0]))
    if ok:
        for f in (f1[0], f2[0]):
            after = [d for d in dh if 1 <= d - f <= 2 and not any(re.match(r'^[A-Za-z_][A-Za-z0-9_]*\(\) \{', L[j]) for j in range(f, d))]
            ok = ok and len(after) == 1
    if ok:
        good += 1
    else:
        bad.append(str(v))
print('ch4=%d/%d co=%d fwd=%d ret=%d dh=%d dhc=%d pin=%d bad=%s' % (good, n, tot['co'], tot['fwd'], tot['ret'], tot['dh'], tot['dhc'], tot['pin'], ','.join(bad) or '-'))
PY
}
CH4R109="$(ch4rule109)"
CH4N109="$(seq 93 107 | grep -c .)"   # the chain's deploy scripts, 5.18.93 … 5.18.107
CH4X109="ch4=$CH4N109/$CH4N109 co=$(( 4 * CH4N109 )) fwd=$(( 2 * CH4N109 )) ret=$(( 2 * CH4N109 )) dh=$(( 2 * CH4N109 )) dhc=$CH4N109 pin=$CH4N109 bad=-"
[ "$CH4R109" = "$CH4X109" ] || { echo "refusing: CH-4 does not hold at HEAD — a deploy script of the chain does not check out a pinned commit before each deploy-hybrid.sh run as measured ($CH4R109; want $CH4X109) — part 1 cannot be reused"; exit 2; }
CH2_109=""; CH2R109=""
if [ -n "${HEADB104:-}" ]; then
  CH2_109="$HEADB104"; CH2R109="$(ch2rule109 "$CH2_109")"
  case "$CH2R109" in "chain=0 plugin="*" tests=0 wt="*" ctl="[1-9]*) ;; *) echo "refusing: chain2's sandbox (its clone at ${CH2_109:0:7}) is not this checkout's, or the reading did not see 5.18.108's own changes: $CH2R109 — part 1 cannot be reused; run the chain again"; exit 2 ;; esac
  WTN109="${CH2R109#* wt=}"; WTN109="${WTN109%% *}"; NMD109="${CH2R109##* named=}"; NMD109="${NMD109%% *}"
  [ "${WTN109%/*}" = "${WTN109#*/}" ] && [ "${WTN109%/*}" -ge 1 ] 2>/dev/null && [ "${NMD109%/*}" = "0" ] \
    || { echo "refusing: a stage of the 93–107 chain reads the working tree's plugin beyond its tests/ ($CH2R109) — part 1 cannot be reused"; exit 2; }
fi

# ── 109-0q the quoted texts (design §B.9, carried as S108H 191–240 one release on). Every text a case expects the script to
# print, and every anchor a weakened copy, a plant or a control replaces in a copy of the script, is registered ONCE below,
# as  qt109 KEY 'TEXT' COUNT  — COUNT how many times that literal text occurs in 5.18.109's script, counted with Python
# (str.count, the text as the script writes it, its variables unexpanded), never guessed — and quoted in a check only as
# "$(qtv109 KEY)". qtcheck109 counts every registered text in the script and the run refuses, before the chain is built,
# naming each KEY with both counts where one differs; its own control in the same reading (a registered text given its
# count plus one, and a text not in the script, both named). The registry is S108H's 456, re-counted on 5.18.109's script
# (MAP-rehearse §1 fact 3): 274 carried by key with the same count, 20 re-counted, 6 inverted (registered at 0 by 5.18.108,
# present now: 5.18.109 writes MG_G1= and MG_CA2_SEEN= again), 7 still 0, and 149 gone — not registered here (their keys
# listed below); then 5.18.109's own texts. Keys: S108H's inf108.* become inf109.*, and a top-level key ending in 108 ends in
# 109; p4.* … rb8.* keep their names. ──
declare -A QT109=() QTN109=(); QTK109=()
qt109() {   # qt109 KEY 'TEXT' COUNT — register one quoted text: a plain key, once; a text, non-empty and not ending in a newline; its count
  [ "$#" -eq 3 ] || { echo "refusing: qt109 takes KEY TEXT COUNT (${1:-no key}: $# argument(s))"; exit 2; }
  case "$1" in ''|*[!A-Za-z0-9_.-]*) echo "refusing: qt109's key '$1' is not a plain word"; exit 2 ;; esac
  [ -z "${QT109[$1]+set}" ] || { echo "refusing: qt109 $1 is registered twice"; exit 2; }
  case "$2" in '') echo "refusing: qt109 $1 registers an empty text"; exit 2 ;; *$'\n') echo "refusing: qt109 $1's text ends in a newline (a \$( … ) would drop it)"; exit 2 ;; esac
  case "$3" in ''|*[!0-9]*) echo "refusing: qt109 $1's count '$3' is not a number"; exit 2 ;; esac
  QT109[$1]="$2"; QTN109[$1]="$3"; QTK109+=("$1")
}
qtv109() {   # qtv109 KEY — the registered text; an unregistered KEY is the harness's own fault: said, recorded in anchor-missing, never a match
  if [ -n "${1:-}" ] && [ -n "${QT109[$1]+set}" ]; then printf '%s' "${QT109[$1]}"; return 0; fi
  echo "qtv109: ${1:-no key} is not registered" >&2
  if [ -n "${SB:-}" ] && [ -d "$SB" ]; then echo "qtv109:${1:-}" >> "$SB/anchor-missing"; fi
  printf '<qtv109 %s unregistered>' "${1:-}"; return 1
}
qtcheck109() {   # qtcheck109 FILE — every registered text counted in FILE: "n=<texts> bad=<KEY:found/registered,…|-> control=<caught|missed|none>"
  local d o k
  [ -f "${1:-}" ] || { echo "n=0 bad=nofile control=none"; return 0; }
  d="$(mktemp -p "${RH109_WORK:-${TMPDIR:-/tmp}}")" || { echo "n=0 bad=notmp control=none"; return 0; }   # the step's work folder (round 3)
  for k in ${QTK109[@]+"${QTK109[@]}"}; do printf '%s\0%s\0%s\0' "$k" "${QT109[$k]}" "${QTN109[$k]}" >> "$d"; done
  o="$(python3 -I - "$1" "$d" <<'PY' 2>/dev/null
import sys
s = open(sys.argv[1], encoding='utf-8').read()
parts = open(sys.argv[2], 'rb').read().decode('utf-8').split('\0')
assert parts[-1] == '' and (len(parts) - 1) % 3 == 0, 'registry'
ents = [(parts[i], parts[i + 1], int(parts[i + 2])) for i in range(0, len(parts) - 1, 3)]
def bad_of(es):   # the one reading: each text's occurrences in the file, set against its registered count
    return ['%s:%d/%d' % (k, s.count(t), c) for k, t, c in es if s.count(t) != c]
bad = bad_of(ents)
held = [e for e in ents if s.count(e[1]) == e[2]]
control = 'none'
if held:
    k, t, c = held[0]
    ctl = bad_of(ents + [('qtctl109', t, c + 1), ('qtctl109x', t + '\nRH109-QTCTL-NOT-IN-THE-SCRIPT\n', 1)])
    control = 'caught' if ctl == bad + ['qtctl109:%d/%d' % (c, c + 1), 'qtctl109x:0/1'] else 'missed'
print('n=%d bad=%s control=%s' % (len(ents), ','.join(bad) or '-', control))
PY
)"; rm -f "$d"
  printf '%s\n' "${o:-n=0 bad=unread control=none}"
}
# The 149 texts S108H registered that 5.18.109's script no longer holds (MAP-rehearse §1 fact 3), by key — not registered
# here, named so that a later part cannot reuse one by accident: inf108.{dbjok,rolltail,v1stop2,rbhdr} phpend108 pstate108
# pexa108 pexb108 pa10108 chkpin108 mg1b108 qfg2108 sajg108 saplanst108 sag1108 a10108 sacall108; p4 (20); p5 (15); p6 (30);
# p7.{nyowner,me2jobs}; rb8 (44); p8 (21) — the whole list is gen_reg109's GONE line, kept with the build notes.
# unbuilt109 ID WHAT — a step of part 3 that build step 3 has not written yet (MAP-rehearse §7.3 item 3): reached, it FAILs
# loudly and stops the run with exit 70, so that no step can pass by being empty — never a skip, never a note. Defined here,
# above the sourcing block, so that every step's shell has it whatever snapshot it was restored from.
unbuilt109() {
  echo "  FAIL  STEP109 $1 NOT BUILT — $2: this step is a placeholder (build step 3 of MAP-rehearse §7.3 writes it); the run stops here, with nothing of the step done"
  FAILN=$(( ${FAILN:-0} + 1 ))
  echo; echo "RESULT: ${PASS:-0} passed, ${FAILN} failed — stopped at the unbuilt step $1"
  exit 70
}
# ┄┄ 109-0q the registry begins ┄┄
# ┄┄ (1) carried from S108H by key, its count the same on 5.18.109's script (274; MAP-rehearse §1 fact 3) ┄┄
qt109 vtail109 'main "$@"; exit $?' 1
qt109 inf109.okp '  ok    ' 1
qt109 inf109.notep '  note  ' 1
qt109 inf109.stopp '  STOP: ' 1
qt109 inf109.goev '  GO — evidence recorded, backup in ' 1
qt109 inf109.typedeploy '  Type DEPLOY to deploy ' 1
qt109 inf109.typerb '  Type ROLLBACK to put ' 1
qt109 inf109.mewait '  ME-CA1 waiting up to ' 1
qt109 inf109.nochg '  Nothing was changed. Send the log file.' 1
qt109 inf109.checkgo ' (check): GO — stage A holds. Send this LOG FILE back (not a copy of the terminal, and never the cash sheet).' 1
qt109 inf109.passed '): PASSED. Send this LOG FILE back (not a copy of the terminal, and never the cash sheet).' 2
qt109 inf109.notyet ' (after-only): NOT YET — ' 1
qt109 inf109.modeafter '--after-only) MODE="after";' 1
qt109 inf109.moderb '--rollback) MODE="rollback";' 1
qt109 inf109.modedeploy 'MODE="deploy";' 1
qt109 inf109.notconfw 'not confirmed' 2
qt109 inf109.unkopt 'unknown option: ' 1
qt109 inf109.mgg1ok 'MG-G1 the copy'\''s migration ledger holds 092 whole — its checksum ' 1
qt109 inf109.mgca1ok 'MG-CA1 092 on a fresh copy after the copy, still whole: in the migration ledger with its checksum ' 1
qt109 inf109.nsok ' quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place'\''s own value against the off values, the rule'\''s controls holding (an in-memory '\''1'\'' reads on in each place, off values read off)' 1
qt109 inf109.nsfnote ' K'\''s, Q'\''s and W.1'\''s switches as found — reported, never judged (root docs/77 §QF.15.3 QD10; LK-B1 and LK-CA1 keep them as found): ' 1
qt109 inf109.r7when 'since this run'\''s stage A' 1
qt109 inf109.r7call 'db_judge R7 "${DBS_A:-}" "$DBS_R" "since this run'\''s stage A" strict' 1
qt109 inf109.lkca2call 'lk_rows_judge LK-CA2 "$LK_ROWS_B" "$o" "across the copy"' 1
qt109 inf109.v1fail 'V1 the sign-in page on the public address → ' 1
qt109 inf109.rollhd '  ROLLING BACK — the public address must never redirect. Every switch kept — K, Q and W.1 as found, ' 1
qt109 inf109.v1stop 'rolled back (serves ' 1
qt109 inf109.lkrb1ok 'LK-RB1 every ladder key, in every place, reads after the rollback exactly as before it' 1
qt109 inf109.lkrb1v1 ' (V1'\''s automatic rollback: against the deploy'\''s LK-B1)' 1
qt109 inf109.saplans 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own): ' 2
qt109 inf109.satrue ' archived exactly true (ids ' 1
qt109 inf109.sag1none 'SA-G1 none of the ' 1
qt109 inf109.sag1zero 'SA-G1 no uCRM service plan reads archived exactly true' 1
qt109 inf109.a13line '  retry job       live ' 1
qt109 inf109.a13ok 'A13 the pin'\''s retry job — the live ' 1
qt109 inf109.a13no 'NO-GO: the pin'\''s retry job does not stop on Uganda, does not keep South Sudan exactly as it is, or costs master its lock on the live database — or the check could not be made:' 1
qt109 inf109.locksdrop 'locks=dropped' 2
qt109 inf109.r18sp 'R18 ' 6
qt109 inf109.r18ok 'R18 the installed retry job, on throwaway layouts: on Uganda it leaves ' 1
qt109 inf109.logw 'LOGW() { printf '\''2>&1 | ( umask 077; exec tee %s/%s-$(date -u +%%Y%%m%%dT%%H%%M%%SZ).log )'\'' "$OUT" "$1"; }' 1
qt109 inf109.aftercmd 'AFTER_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --after-only $(LOGW after)"' 1
qt109 inf109.rbcmd 'ROLLBACK_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --rollback $(LOGW rollback)"' 1
qt109 inf109.rdcmd 'REDEPLOY_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --redeploy $(LOGW redeploy)"' 1
qt109 inf109.acon1 'note "AC-ON1 OFF — not judged (agent-cc is off)"' 1
qt109 inf109.xlist '        $X = [' 1
qt109 inf109.nslist '        $NS = ['\''quote_fees_enabled'\'', '\''connection_quote_full_enabled'\''];' 1
qt109 inf109.nsflist '        $NSF = ['\''quoted_no_prices_enabled'\'', '\''connection_quote_enabled'\'', '\''ai_burst_merge_enabled'\''];' 1
qt109 inf109.dhcall 'bash "$REPO/scripts/deploy-hybrid.sh" 2>&1 | sed '\''s/^/     /'\''; RC=${PIPESTATUS[0]}' 1
qt109 inf109.dhcheck 'bash "$REPO/scripts/deploy-hybrid.sh" --check' 1
qt109 inf109.livecommit 'live_commit() { docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit"' 1
qt109 inf109.v1get 'http GET "$PLUGIN_BASE?page=customer_login" -L' 1
qt109 inf109.stamptouch '[ -f "$DEST/$rel" ] && touch -c "$DEST/$rel"' 1
qt109 inf109.redeploystate 'REDEPLOY=%s' 1
qt109 inf109.mig107sha 'MIG107_SHA="' 1
qt109 inf109.mig107md5 'MIG107_LAST_MD5="' 1
qt109 inf109.mig107sc 'MIG107_SC="' 1
qt109 pphpo109 'PERSONA_PHP="$(cat <<'\''PHP'\''' 1
qt109 pinst109 'persona_state "$BASE_ROOT" "$IN_CONTAINER"' 2
qt109 chkparts109 'CHK_PARTS="$PLUGIN/lib $PLUGIN/cron $PLUGIN/migrations $PLUGIN/profiles $PLUGIN/cron_starlink_block_retry.php $PLUGIN/tools/starlink_hardware.json $PLUGIN/cron_*.php $PLUGIN/run_worker.php $PLUGIN/$LOCK_TEST $PLUGIN/$MAIN"' 1
qt109 chkread109 'read -r -a CHK_PARTS_A <<< "$CHK_PARTS"' 1
qt109 chkbase109 '   && git -C "$REPO" archive "$BASELINE_COMMIT" "${CHK_PARTS_A[@]}" | tar --no-same-owner -xf - -C "$CHK_HOST/base" \' 1
qt109 chkmode109 '   && chmod -R a+rX "$CHK_HOST" \' 1
qt109 mg1a109 'MG-G1 the copy'\''s migration ledger holds 092 whole — its checksum ${MIG107_LAST_MD5:0:16}…, its _schema_checks row 5 of 5, its five objects as the pin'\''s 092 makes them — applied at ' 1
qt109 a14prev109 '; it began after $BASELINE_VERSION'\''s copy ($(utc_of "$PREV_COPY"))' 1
qt109 a14none109 'A14 no copy time of $BASELINE_VERSION'\''s deploy is recorded in ' 1
qt109 nsok109 ' quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place'\''s own value against the off values, the rule'\''s controls holding (an in-memory '\''1'\'' reads on in each place, off values read off)' 1
qt109 nsfnote109 '$c K'\''s, Q'\''s and W.1'\''s switches as found — reported, never judged (root docs/77 §QF.15.3 QD10; LK-B1 and LK-CA1 keep them as found): ' 1
qt109 nsfon109 '$(ns_say "$f") read on' 1
qt109 nsfkeys109 '$NSF = ['\''quoted_no_prices_enabled'\'', '\''connection_quote_enabled'\'', '\''ai_burst_merge_enabled'\''];' 1
qt109 nsread109 '$c the pin'\''s own readers over PluginConfig::read, as the jobs read them: FeeProducts::on (fees), FeeProducts::fullOn (full), FeeProducts::on over the store row first as the staff summary reads it (feesrow); K'\''s, Q'\''s and W.1'\''s QuoteInPlay::on, ConnectionQuote::on, BurstMerge::on — $(qf_kv "$o" nsread) (1 on, 0 off; a note)' 1
qt109 nsyes109 'NS-G1 the three YES settings, set per place, by key name (none acts while connection_quote_full_enabled is off): $( [ "$t" = "-" ] && echo "none set" || ns_say "$t")' 1
qt109 satxt109 'SA the settings text (bot_custom_instructions, trimmed; never the text, never a hash): ' 1
qt109 satxto109 'other) echo "not v10 as the workers read it — its sha256 prefix is not the recorded $SA_TXT_V10" ;;' 1
qt109 sarow109 '; the store row: ' 1
qt109 sarowo109 'other) echo "not v10" ;;' 1
qt109 satail109 '. v10 is $BASELINE_VERSION'\''s own, and $EXPECTED_VERSION'\''s full layout relies on its deferral to the code-built QUOTATION block — a note (root docs/77 §QF.15.3 QD17)' 1
qt109 saplans109 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own)' 2
qt109 sanoflag109 '; $nf with no archived flag at all' 2
qt109 saother109 'SA $ot uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false (IDS $(kv "$o" otherids)): ' 1
qt109 p4.bdl1 'NO-GO: the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. Nothing was changed. $PUTBACK_HAZARD' 1
qt109 p4.bdmv 'NO-GO (Q-G1): the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. Nothing was read and nothing was changed. $PUTBACK_HAZARD' 1
qt109 p4.bdrb 'the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. This command rolls back only a deploy the record shows, so it changes nothing here. $PUTBACK_HAZARD' 1
qt109 p4.mfl1 'NO-GO: the container'\''s record says $BASELINE_COMMIT, but the installed manifest says $EXPECTED_VERSION: a copy of $EXPECTED_VERSION that did not complete (a deploy that stopped part-way). Nothing was changed. $PUTBACK_HAZARD' 1
qt109 p4.putdep ' Put $BASELINE_VERSION back by hand first, with its own command, below — then run this script again, and send both logs:$PUTBACK_SHOW' 2
qt109 p4.putmv ' Put $BASELINE_VERSION back by hand first, with its own command, below — then run this again, and send both logs:$PUTBACK_SHOW' 1
qt109 p4.putrb ' Put $BASELINE_VERSION back by hand, with its own command, below — then run this command again, and send both logs:$PUTBACK_SHOW' 1
qt109 p4.rbnote 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt109 p4.pbword 'pb_word() { case "$1" in pin) printf "the pin'\''s" ;; base) printf "%s'\''s" "${BASELINE_COMMIT:0:7}" ;; neither) printf '\''neither (an edit by hand)'\'' ;; *) printf '\''not read'\'' ;; esac; }' 1
qt109 p4.pbkq 'kq="$( [ "$q" = "on" ] && echo "reads on" || echo "cannot be read")"' 1
qt109 p4.pbsaved '  It prints the line "  %s = 0" once it has saved; without that line take nothing as saved.' 1
qt109 p4.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt109 p4.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt109 p4.putcmd 'PUTBACK_CMD="( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) $(LOGW putback)"' 1
qt109 p4.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt109 p4.stopfmt 'printf '\''\n  STOP: %s\n'\'' "$*"' 1
qt109 p4.putshow 'PUTBACK_SHOW="$(printf '\''\n      %s'\'' "$PUTBACK_CMD")"' 1
qt109 p4.mgabs 'NO-GO (MG-G1): the book'\''s migration ledger has no 092 and the book none of its objects ($o), although $BASELINE_VERSION is live by its record, its manifest and its files (BR1): its code has not opened this book yet, and its runner applies 092 the first time it does. Open the plugin in uCRM once, then run this again. Nothing was changed. Send the log file' 1
qt109 p4.mgnot 'NO-GO (MG-G1): the book holds a 092 that is not whole ($o) — present with other bytes, or without its _schema_checks row 5 of 5, or with objects other than the pin'\''s 092 makes. The runner never re-runs a file it has recorded, so a deploy over it repairs nothing: where its table was not made, no Uganda customer gets an AI reply. Its repair is a separate step the owner authorises (root docs/76 §T.10, known limits), never this script. Nothing was changed. Send the log file' 1
qt109 p4.mgabslab '"mig092=0 cks=- sc=missing objects=0/5 objsql=none table=0 at=-")' 1
qt109 p4.mgabsa 'cih_drop "$sub"; stop "NO-GO (MG-G1): the book'\''s migration ledger has no 092' 1
qt109 p4.qfg2pair '(MG-G1:${MG_G1:-not-read})' 1
qt109 p4.qfg2trial '092-on-the-trial-copy(${QF_G2_MG:-unread})' 1
qt109 p4.nscasep '$(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf '\''%s'\'' "WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). " ;; esac)' 1
qt109 p4.nscaps 'WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). ' 1
qt109 p4.nspdanc '$(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf' 1
qt109 p4.nsb1p '$( [ "$c" = "NS-B1" ] && echo "; it was turned on during this run, after stage A")' 1
qt109 p4.nsdone 'done="$( [ "$c" = "NS-B1" ] && echo "Nothing was copied" || echo "Nothing was changed")"' 1
qt109 p4.nsctlno 'NO-GO ($c): NOT ESTABLISHED — THE SWITCH RULE'\''S CONTROLS DID NOT HOLD (nsctl=$(qf_kv "$o" nsctl))' 1
qt109 p4.nsctlanc '$v === '\''false'\'' || $v === '\''off'\'' || $v === '\''no'\''; };' 1
qt109 p4.lkheld '; a setting held by a config.json is a note, compared after the copy (LK-CA1)' 1
qt109 p4.lkdis 'file and store disagree on: %s; held by a config.json: ' 1
qt109 p4.lkb1line 'NO-GO (LK-B1): a ladder key changed during this run — the switch tool was run meanwhile; nothing was copied (${d:-the readings differ}; the hashes on the sheet). Send the log file' 1
qt109 p4.lkb1ok 'LK-B1 after DEPLOY, before the copy: every ladder key in the four places reads exactly as at LK-G1' 1
qt109 p4.wait6 'waiting 6 s (busy_timeout plus 1 s) after LK-B1 before the baselines' 1
qt109 p4.nsb1call 'ns_check NS-B1 "$o"' 1
qt109 p4.further '  Nothing further was done. Send the log file.' 1
qt109 p4.sanone 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own): $rows, none archived exactly true' 1
qt109 p4.sag1kp '$(printf '\''%s'\'' "$k" | sed '\''s/,/, #/g'\'')' 1
qt109 p4.sanr1 'SA THE uCRM SERVICE PLANS'\'' archived FLAGS WERE NOT READ AT STAGE A (' 1
qt109 p4.sanr2 'QL-G1'\''s raw read of service-plans?limit=500 through the plugin'\''s own client kept no rows: no quoting organization in force, or that client read nothing' 1
qt109 p4.satrue 'if ($r['\''archived'\''] === true) {' 1
qt109 p4.satv10a 'SA_TXT_V10="' 1
qt109 p4.sakitsa 'SA_KITS=' 1
qt109 p4.satxtv10 'v10) echo "v10 as the workers read it — its sha256 prefix is the recorded $SA_TXT_V10" ;;' 1
qt109 p4.sarowv10 'v10) echo "v10" ;;' 1
qt109 p4.saotherw 'uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false' 1
qt109 p4.n5tail ' — against reminder_hour (QF-N1); slow_jobs and max_cycle_s only where a [master] line is read, their positive control, else NOT-ESTABLISHED (root docs/77 §QF.15.3 QD19)' 1
qt109 p4.n5cont 'if (strpos($l, '\''] [master] '\'') === false) continue;' 1
qt109 p4.n5echo 'echo '\''durations='\'', $d === [] ? '\''-'\'' : implode('\'','\'', $d), '\'' reminders_last_run='\'', $rem, '\'' log='\'', $lr, '\'' master_lines='\'', $lr === '\''read'\'' ? $ml : '\''NOT-ESTABLISHED'\'',' 1
qt109 p4.n5echo2 ''\'' max_cycle_s='\'', (!$est || $max < 0) ? '\''NOT-ESTABLISHED'\'' : $max, '\'' slow_jobs='\'', $est ? $slow : '\''NOT-ESTABLISHED'\'';' 1
qt109 p4.katal 'if (($it['\''kind'\''] ?? '\'''\'') === '\''kit'\'' && in_array((string)($it['\''option'\''] ?? '\'''\''), ['\''standard'\'', '\''mini'\''], true) && $pn !== '\'''\'') $kits[ShopCatalogue::nameKey($pn)] = true;' 1
qt109 p5.serves 'the container serves ${LIVE_BEFORE:-?}, not $EXPECTED_PLUGIN_COMMIT' 1
qt109 p5.rbnothing 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt109 p5.lkrb1nj 'LK-RB1 not judged: this run rolled nothing back — the container already served $BASELINE_COMMIT ($BASELINE_VERSION) when it began' 1
qt109 p5.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt109 p5.lmrb1 ' entries'\'' new block once and its old block nowhere after the rollback — 5.18.105'\''s masked lines still in place under $BASELINE_VERSION, counted as blocks' 1
qt109 p5.rbps 'the assistant'\''s prompt is $BASELINE_VERSION'\''s, byte for byte, on this server'\''s own configuration — every conversation and the control ($PS_RB)' 1
qt109 p5.guard '  …     waiting %ss for the first requests on the code now installed' 1
qt109 p5.dhstop 'deploy-hybrid.sh stopped before it wrote the container'\''s record (' 1
qt109 p5.dhnoverify 'deploy did not verify (rc=$RC): the container'\''s record still names $BASELINE_COMMIT ($BASELINE_VERSION), so the copy itself did not complete — some installed files may already be $EXPECTED_VERSION'\''s, and the --rollback command, which rolls back only a deploy the record shows, refuses over them.' 1
qt109 p5.pbcmd '( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) ' 1
qt109 p5.further '  Nothing further was done. Send the log file.' 1
qt109 p5.mgwarn 'MG-CA1 migration.log holds $wl checksum WARNING line(s) for 092 — the copy'\''s own rewrite of the same bytes, which a boot read mid-write and passed over' 1
qt109 p5.mgwarnt ' checksum WARNING line(s) for 092 — the copy'\''s own rewrite of the same bytes, which a boot read mid-write and passed over' 1
qt109 p5.r1anchor '  if [ -n "$ok1" ] && [ -n "$ok2" ] && [ "$r1" = "ok" ]; then' 1
qt109 p5.naok 'NA-CA1 wa_no_ai reads the way the worker reads it, through the installed NoAiList on a fresh copy: ' 1
qt109 p5.sa1on '        $in[-1] = ['\''id'\'' => -1, '\''name'\'' => '\''p-1'\'', '\''price'\'' => 1, '\''archived'\'' => true];' 1
qt109 p5.sa2on '        $in[-2] = ['\''id'\'' => -2, '\''name'\'' => '\''p-2'\'', '\''price'\'' => 1, '\''archived'\'' => 1];' 1
qt109 p5.saw '  w="-1"; [ "$SA_ARCH" = "-" ] || w="-1,$SA_ARCH"' 1
qt109 p5.sactl1 'SA-CA1 the control did not hold: the planted row read archived true was not left out (' 1
qt109 p5.sactl2 'SA-CA1 the control did not hold: the planted row read archived 1 was left out (' 1
qt109 p5.sanot 'SA-CA1 the installed code does not leave out exactly the plans stage A read archived exactly true ($SA_ARCH, beside the planted control -1): ' 1
qt109 p5.saok 'SA-CA1 on stage A'\''s own rows of the uCRM service plans (' 1
qt109 p5.saokn 'each leave out exactly the ${SA_ARCH_N:-?} plan(s) stage A read archived exactly true' 1
qt109 p5.saokids ' (ids $SA_ARCH)' 1
qt109 p5.saokkeep ' and keep every other; the planted archived true row left out by both and the planted archived 1 kept by both (the controls)' 1
qt109 p5.sanone ': $rows, none archived exactly true' 1
qt109 p5.mgnotwhole 'MG-CA1 092 on a fresh copy after the copy is not whole (' 1
qt109 p5.nathrew 'NA-CA1 wa_no_ai does not read the way the worker reads it, through the installed NoAiList (' 1
qt109 p5.nathrewt '): probe 1 threw' 1
qt109 p5.lead '  NO UGANDA CUSTOMER GETS AN AI REPLY: THE ASSISTANT-OFF LIST (wa_no_ai, 5.18.107'\''S MIGRATION 092) CANNOT BE READ THE' 1
qt109 p5.failplain ' — send the log file (never the cash sheet); do not roll back on your own unless staff or customers are affected.' 1
qt109 p5.mgsay '  case "$NA_CA1_R|$NA_P1" in "bad|?"*) MG_SAY=na ;; esac' 1
qt109 p5.scchg ' a _schema_checks row changed ' 1
qt109 p5.qcrb2 'QC-RB2 counted after it, on a copy of the book, for the record only: ' 1
qt109 p5.v1notdone 'the automatic rollback did not complete — it did not verify (live=' 1
qt109 p5.v1nd2 '): $EXPECTED_VERSION may still serve, or some installed files may already be $BASELINE_VERSION'\''s, and the public address may still redirect.' 1
qt109 p5.lkb1 'LK-B1 after DEPLOY, before the copy: every ladder key in the four places reads exactly as at LK-G1, key by key and place by place (' 1
qt109 p5.wait6 '  …     waiting 6 s (busy_timeout plus 1 s) after LK-B1 before the baselines (root docs/74 §H.4.4)' 1
qt109 p5.qfg1b 'QF-G1 the baseline, read-only from the live book just before the copy: ' 1
qt109 p5.gave '  gave the $n installed file(s) this release changes or adds the time of this copy, ' 1
qt109 p5.copyat '  copy            at ' 1
qt109 p5.r19 ' — R19 judges from it' 1
qt109 p5.servesok 'container serves $LIVE_AFTER' 1
qt109 p5.lkca1 'LK-CA1 after the copy every ladder key, switch, record key and setting alike, reads in the four places exactly as at LK-B1 — the deploy kept every switch as found (' 1
qt109 p5.menopoll '; the deploy run makes no poll, and no full cycle may have begun yet: --after-only judges it; ' 1
qt109 p5.me2ai 'run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by $EXPECTED_VERSION' 1
qt109 p5.me2im 'cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION' 1
qt109 p5.lmca1 ' entries'\'' new block once and its old block nowhere — 5.18.105'\''s masked lines, which $EXPECTED_VERSION keeps byte for byte, in place, counted as blocks' 1
qt109 p5.lmsinks 'the sinks the masked lines write, records stamped 60 s or more after the copy and of them those holding a run of 9 or more digits (records/with-digits; a stamp that names no zone read in the plugin'\''s zone, $tz, and the reader'\''s control held: ' 1
qt109 p5.lmsinksno 'the sinks the masked lines write: NOT ESTABLISHED — the plugin'\''s zone could not be read or the reader'\''s control did not hold (zone ${tz:-not reported}): ' 1
qt109 p5.whlog 'webhook_log.json' 4
qt109 p5.zone 'return $z === null ? null : (new DateTime($v, $z))->getTimestamp();' 1
qt109 p5.rkey ''\''logged_at'\'', '\''when'\'', '\''received_at'\''] as $k) {' 1
qt109 p5.acca1 'AC-CA1 through the installed QuoteAgentCopy on a copy, its own vault read: on() reads ' 1
qt109 p5.acca2 'AC-CA2 on a copy of the book, through the installed code and $BASELINE_VERSION' 1
qt109 p5.r16 'R16 D3 the installed assistant builds exactly $BASELINE_VERSION' 1
qt109 p5.saafter 'SA-CA1 judges the archived plans'\'' skip in the deploy run, on stage A'\''s own rows of the uCRM service plans — no uCRM request of its own; --after-only reads none.' 1
qt109 p5.vnca4a 'VN-CA4 judges what the deploy wrote in the deploy run, against VN-G6'\''s baseline at the copy'\''s start, which only that run reads (root docs/77 §QF.15.3 QD8)' 1
qt109 p5.vnca4d 'VN-CA4 Part V after the copy, against VN-G6'\''s baseline at the copy'\''s start (' 1
qt109 p5.waitupto 'waiting up to' 1
qt109 p6.skip 'the container already serves $EXPECTED_PLUGIN_COMMIT — skipping the deploy, running the checks' 1
qt109 p6.chk '--check is stage A before a deploy, and the container already serves $EXPECTED_PLUGIN_COMMIT ($EXPECTED_VERSION) — run --after-only instead, its own command, alone:' 1
qt109 p6.then2 '                    Then, only once that line has printed, the second — Part Q'\''s switch, connection_quote_enabled,' 1
qt109 p6.full2no '                    The second, connection_quote_full_enabled, is not printed: Part Q'\''s switch does not read on.' 1
qt109 p6.feespromise '                    It prints the line \"  quote_fees_enabled = 1\" once it has saved; without that line take' 1
qt109 p6.fullpromise '                    It prints the line \"  connection_quote_full_enabled = 1\" once it has saved.' 1
qt109 p6.cmd.feeson 'QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt109 p6.cmd.fullon 'QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt109 p6.cmd.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt109 p6.cmd.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt109 p6.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt109 p6.dnr '                    both commands while both of Part QF'\''s switches read off. DO NOT RUN THE LINE BELOW FROM THIS LOG:' 1
qt109 p6.lkunr ''\'' unread='\'', $unread === [] ? '\''-'\'' : implode('\'','\'', $unread),' 1
qt109 p6.kqoff '[ "$(kv "$1" unread)" = "-" ] && printf '\''off'\'' || printf '\''unread'\''' 1
qt109 p6.offon '                    connection_quote_full_enabled on with quote_fees_enabled off is not a state set_config makes (it' 1
qt109 p6.lkao 'LK-AO the ladder'\''s keys changed since the deploy (${at:-?}): $(lk_diff "$m" "$(lk_map "$o")") — the operator'\''s steps; now: ' 1
qt109 p6.pbkq 'echo "reads on" || echo "cannot be read"' 1
qt109 p6.ac2 'AC-CA2 on a copy of the book, through the installed code and $BASELINE_VERSION'\''s, uCRM the pin'\''s recording fake and the pin'\''s fake relay on 127.0.0.1 — the copy first made unable to reach a live system (' 1
qt109 p7.me1 'ME-CA1' 37
qt109 p7.pass 'ME-CA1 PASS — each follow-up job started in a cycle that began after the copy and returned to master: ' 1
qt109 p7.clause 'errors master caught are not judged — master records duration_ms 0 or more for a job that threw, so a caught throw reads PASS here; no log of master'\''s is read (root docs/77 §QF.15.3 QD20)' 1
qt109 p7.fail1 'ME-CA1 FAIL —${v#fail} started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at ' 1
qt109 p7.missed ' ran again between two reads of the poll (a newer last_run): the poll missed the window' 1
qt109 p7.ny 'ME-CA1 NOT YET — ' 2
qt109 p7.waitp '  wait  ' 1
qt109 p7.nocyc 'master did not start a new cycle within the poll'\''s bound:${v#nocycle} still read duration_ms -1' 1
qt109 p7.again '; run it again after ' 2
qt109 p7.nythen 'Then --after-only again, its own command, alone, with its own log:' 1
qt109 p7.unread 'ME-CA1 NOT ESTABLISHED — MASTER'\''S OWN RECORD COULD NOT BE READ FROM THE LIVE STORE (' 1
qt109 p7.me2unread 'ME-CA2 $j NOT ESTABLISHED — master'\''s own record could not be read (ME-CA1'\''s read: ' 1
qt109 p7.nocopy 'ME-CA1 NOT ESTABLISHED — THE COPY'\''S TIME IS NOT KNOWN (${cu:-unset}), SO MASTER'\''S OWN RECORD IS NOT READ AGAINST IT; ME-CA2 likewise; a note, which holds back nothing' 1
qt109 p7.lmnocopy '$c the copy'\''s time is not known (${cu:-unset}) — the logs since the copy are not counted' 1
qt109 p7.lmon 'c="$( [ "$MODE" = "after" ] && echo LM-ON || echo LM-CA2)"' 1
qt109 p7.me2fail 'ME-CA2 FAIL — $j ($why) started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at ' 1
qt109 p7.whyai 'run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by $EXPECTED_VERSION' 1
qt109 p7.whyim 'cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION' 1
qt109 p7.me2run 'ME-CA2 $j ($why): running since ' 1
qt109 p7.me2runt ', no later cycle yet — FAIL-only, a note' 1
qt109 p7.me2ret 'ME-CA2 $j ($why): started after the copy and returned to master — ' 1
qt109 p7.me2before 'ME-CA2 $j ($why): not started since the copy — ' 1
qt109 p7.me2noent 'ME-CA2 $j ($why): no entry in master'\''s own record — not judged; a note' 1
qt109 p7.me2elif 'elif [ "$n" -gt "$l" ]; then bad "ME-CA2 FAIL' 1
qt109 rb8.capsun '$k COULD NOT BE READ' 1
qt109 rb8.prompt '  Type ROLLBACK to put %s (%s) back over live %s — %s; nothing written, every switch of the sales follow-up kept as it is — anything else to stop: ' 1
qt109 rb8.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt109 rb8.yesctl 'nyes=*" ctl=0 "*)' 1
qt109 rb8.yescq 'if ((int)$r['\''cq'\''] === 1) { $n++; $cv[(int)$r['\''conversation_id'\'']] = 1; }' 1
qt109 rb8.unread '[ "$(kv "$1" unread)" = "-" ] && printf '\''off'\'' || printf '\''unread'\''' 1
qt109 rb8.satxtcall 'RB_PRE_TXT="$(kv "$(qf_php sa "$sub/code" "$sub" "$SA_TXT_V10")" txt)"' 1
qt109 rb8.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt109 rb8.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt109 rb8.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt109 rb8.feeson 'QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt109 rb8.fullon 'QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt109 rb8.putback 'PUTBACK_CMD="( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) $(LOGW putback)"' 1
qt109 rb8.lmrb1 'LM-RB1 the installed files hold each of the ' 1
qt109 rb8.rbps 'RB the assistant'\''s prompt is $BASELINE_VERSION'\''s, byte for byte, on this server'\''s own configuration — every conversation and the control ($PS_RB)' 1
qt109 rb8.rbacross 'across the rollback' 10
qt109 rb8.rbcall 'db_judge RB "${DBS_A:-}" "$DBS_RB" "across the rollback" strict' 1
qt109 rb8.rbnoth 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt109 rb8.lkrb1nj 'LK-RB1 not judged: this run rolled nothing back — the container already served $BASELINE_COMMIT ($BASELINE_VERSION) when it began' 1
qt109 rb8.notver 'the rollback did not verify (live=$(live_commit)). ' 1
qt109 rb8.notverstop 'stop "the rollback did not verify (live=$(live_commit)). $PUTBACK_HAZARD$(pb_para rb) Put $BASELINE_VERSION back by hand, with its own command:$PUTBACK_SHOW"' 1
qt109 rb8.nfd '  Nothing further was done. Send the log file.' 1
qt109 rb8.pbtoolline 'tools/set_config.php installed now, by sha256 on the host against the pin'\''"'\''"'\''s and %s'\''"'\''"'\''s: %s.' 1
qt109 rb8.nspd 'WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). ' 1
qt109 rb8.bhdr 'B. The rollback: the documented deploy of ' 1
qt109 p8.thenq 'Then, only once that line has printed, the second — Part Q'\''s switch, connection_quote_enabled,' 1
qt109 p8.feeson '--key quote_fees_enabled --value 1' 1
qt109 p8.fullon '--key connection_quote_full_enabled --value 1' 1
qt109 p8.fulloff '--key connection_quote_full_enabled --value 0' 1
qt109 p8.feesoff '--key quote_fees_enabled --value 0' 1
qt109 p8.feeson1 '  quote_fees_enabled = 1' 1
qt109 p8.fullon1 '  connection_quote_full_enabled = 1' 1
qt109 p8.acca2 'AC-CA2 on a copy of the book, through the installed code and ' 1
qt109 p8.r16 'R16 D3 the installed assistant builds exactly ' 1
qt109 p8.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt109 p8.ctr 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt109 p8.inc 'IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"' 1
qt109 p8.asgfeeson '  QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt109 p8.asgfullon '  QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt109 p8.asgfulloff '  QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt109 p8.asgfeesoff '  QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
# ┄┄ (2) re-counted on 5.18.109's script (20): the registered count S108H gave is kept in the comment, the new one measured ┄┄
qt109 inf109.failp '  FAIL  ' 3   # S108H 2
qt109 inf109.failedw ' FAILED' 18   # S108H 17
qt109 inf109.nsg1 'NS-G1' 52   # S108H 50
qt109 inf109.nsb1 'NS-B1' 28   # S108H 25
qt109 inf109.nsb1tail ', read again after DEPLOY, before the copy' 2   # S108H 1
qt109 inf109.r7id 'R7' 59   # S108H 41
qt109 inf109.dbthe ' the database ' 20   # S108H 19
qt109 inf109.lkca2 'LK-CA2' 25   # S108H 21
qt109 inf109.scunch ' every _schema_checks row unchanged ' 2   # S108H 1
qt109 inf109.acrosscopy 'across the copy' 5   # S108H 4
qt109 noneset109 'echo "none set"' 2   # S108H 1
qt109 p4.nsb1t '; it was turned on during this run, after stage A' 2   # S108H 1
qt109 p5.scsep ' → ' 109   # S108H 105
qt109 p5.nottaken 'not taken' 7   # S108H 3
qt109 p5.mgca2 'MG-CA2' 39   # S108H 3
qt109 p5.kmg 'MG_G1=' 6   # S108H 2
qt109 p7.me2 'ME-CA2' 25   # S108H 24
qt109 rb8.nsnogo 'NO-GO ($c): $(ns_say "$n") reads on (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s the store row; no value is read out). ' 2   # S108H 1
qt109 p8.pereads 'scripts/part-e-readings.sh' 14   # S108H 10
qt109 p8.aicheck 'scripts/dnb-ai-check.sh' 7   # S108H 6
# ┄┄ (3) registered at 0 by S108H and present now (6): 5.18.109 revives 5.18.107's machinery (MG_G1=, MG_CA2_SEEN= are written again) — inverted ┄┄
qt109 p4.mgg1w 'printf '\''MG_G1=%s' 1   # S108H 0: inverted
qt109 p4.mgca2w 'printf '\''MG_CA2_SEEN=' 4   # S108H 0: inverted
qt109 p5.afterwait 'after a wait of' 1   # S108H 0: inverted
qt109 p5.kmc 'MG_CA2_SEEN=' 11   # S108H 0: inverted
qt109 p8.wmg1 'printf '\''MG_G1=%s' 1   # S108H 0: inverted
qt109 p8.wmgca2 'MG_CA2_SEEN' 14   # S108H 0: inverted
# ┄┄ (4) registered at 0 by S108H and still 0 (7): absences kept ┄┄
qt109 inf109.rb125 'RB107 waiting 125 s' 0
qt109 neg092109 'negative control (092)' 0
qt109 p4.notv9 'NOT v9' 0
qt109 p5.kbd 'BD_A=' 0
qt109 p7.cj107 'caught errors judged from plugin.log' 0
qt109 rb8.applied '092 already in the copy'\''s ledger, applied by an earlier deploy' 0
qt109 p8.wbda 'printf '\''BD_A=%s' 0
# ┄┄ (5) 5.18.109's own texts read by the guards, the runners, the hooks, 109-pre and reset109 (build step 1); each counted on the script ┄┄
qt109 tag109.prompt '  Type NOTAGGED or LISTED (anything else stops here, with nothing changed): ' 1
qt109 tag109.q 'Type NOTAGGED if no client in uCRM carries the "No Auto Reply" tag.' 1
qt109 tag109.ok 'FW-G1 (e) attested ' 1
qt109 tag109.decl 'FW-G1 (e) declined at ' 1
qt109 tag109.nogo 'NO-GO (FW-G1 e): the ' 1
qt109 tag109.drain 'while [ "$n" -lt 999 ] && IFS= read -r -s -n 1 -t 0.2 x 2>/dev/null </dev/tty; do n=$((n + 1)); done' 1
qt109 tag109.state 'printf '\''FW_TAG=%s\nFW_B=%s\nFW_WHP=%s\nFW_KITP=%s\nFW_FEEP=%s\nFW_KITPL=%s\n'\''' 1
qt109 inf109.will '  The deploy itself, when you choose to run it — its own command, alone; it runs stage A again, then asks the \"No Auto Reply\" question (FW-G1 e: type NOTAGGED, or LISTED), then asks you to type DEPLOY:' 1
qt109 v109.p093a '): PASSED — 093 NOT WHOLE: every other check passed, and ' 1
qt109 v109.p093b ' of migration 093'\''s failed (the lead above).' 1
qt109 v109.dnrb '  DO NOT ROLL BACK FOR THIS — nothing reads 093; ' 1
qt109 v109.dnrbt '; send the log file (not a copy of the terminal, and never the cash sheet).' 1
qt109 v109.ny093 ' of its checks failed (the lead above). DO NOT ROLL BACK FOR THIS — nothing reads 093; ' 1
qt109 mg9.whyb 'a rollback cannot repair it and would block every redeploy until its repair' 1
qt109 mg9.whyu 'whether a boot has applied 093 is not established — not yet applied, the runner applies it at the next boot under either release; applied and not whole, a rollback cannot repair it and every redeploy refuses until its repair; --after-only reads it again' 1
qt109 mg9.whyr 'whether it is whole is not established — if it is not, a rollback cannot repair it and every redeploy refuses until its repair; --after-only reads it again' 1
qt109 mg9.whyw 'MG093_WHY="the runner applies it at the next boot under either release; --after-only reads it again"' 1
qt109 mg9.state 'printf '\''MG_G1=%s\nQF_COPY_UNIX=%s\n'\''' 1
qt109 inf109.nocopy 'Nothing was copied' 6
qt109 inf109.rbhdr 'B. Before ROLLBACK: the ladder, the switches of Parts QF, E, V and U and the tax texts as they stand (LK-RB0, RB109; read-only — the rollback writes nothing and keeps every switch; root docs/81 §R.6 RD19)' 1
qt109 inf109.rolltail ''\''s own; quote_fees_enabled and connection_quote_full_enabled read off from stage A to the copy (NS-G1, NS-B1), and Parts E, V and U'\''s three switches (EVU-G1, EVU-B1): this run placed no Part QF quotation and put none of Parts E, V and U in force' 1
qt109 inf109.v1stop2 '); RB109 above reads the put-back — every switch of the sales follow-up kept as it was, nothing written, 5.18.105'\''s masked lines still masked under ' 1
qt109 inf109.dbjcolon ': the migration ledger $( [ "$mg" = "applied" ] && echo "' 1
qt109 inf109.dbjsame 'its last row the same (' 1
qt109 inf109.dbjapp 'moved by exactly 093, applied at a boot (' 1
qt109 inf109.mg1abs 'MG-G1 the copy'\''s migration ledger has no 093, and the book none of its objects and no column (' 1
qt109 inf109.mg1pre 'MG-G1 the copy'\''s migration ledger holds 093 whole — its checksum ${MIG109_LAST_MD5:0:16}…, its _schema_checks row ${MIG109_SC##*:} of ${MIG109_SC##*:}, its five objects and its column as the pin'\''s 093 makes them, no row after it — a redeploy after a rollback: no boot applies it again' 1
qt109 inf109.qfg2a 'QF-G2 on a copy, 089 → 090 → 091 → 092 → 093 through the pin'\''s MigrationRunner: 093 ' 1
qt109 inf109.neg093 '  negative control (093) ' 1
qt109 inf109.evuok 'existing_customer_enabled, winback_ended_enabled and customer_standing_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row' 1
qt109 inf109.evun1 'EVU-N1 the other five new keys — Part E'\''s four settings and O15'\''s ai_plan_exclude_ids — reported, never judged (root docs/81 §R.6 RD8; LK-B1 and LK-CA1 keep them as found): ' 1
qt109 inf109.wbnone 'WB-N1 win-back today, on QF-G1'\''s copy (read-only; counts only): ' 1
qt109 inf109.fwa 'FW-G1 (a) the three tax texts as the workers read them: ' 2
qt109 inf109.fwn1on 'FW-N1 FOLLOWUP_ENABLED AND FOLLOWUP_AUTO_SEND READ ON AS THE WORKERS READ THEM: ' 1
qt109 inf109.fwoff 'FW-G1 THE SUPPORT PRODUCT PART FW WITHHOLDS IS NOT KEPT OFF THE FORMS (above)' 1
qt109 inf109.a10 'A10 D3 the pin'\''s assistant builds exactly $BASELINE_VERSION'\''s prompt with Part FW'\''s two declared Uganda wordings put in' 1
qt109 pstate109 'persona_state() {   # persona_state BASE_ROOT OTHER_ROOT [FIXTURE] — the comparison (PERSONA_SIGNATURE'\''s form)' 1
qt109 pexa109 '  a="$(docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$1" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "" "${3:-}" "$FW_PROMPT_SHA" 2>/dev/null </dev/null)"' 1
qt109 pexb109 '  docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$2" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "$a" "" "" 2>/dev/null </dev/null || echo "?"' 1
qt109 pa10109 '  PS_A="$(persona_state "$BASE_ROOT" "$PIN_ROOT" "$PIN_ROOT/$FW_PROMPT")"' 1
qt109 pr16109 'PS_R="$(persona_state "$BASE_ROOT" "$IN_CONTAINER" "$PIN_ROOT/$FW_PROMPT")"' 1
qt109 prb109 'PS_RB="$(persona_state "$BASE_ROOT" "$IN_CONTAINER")"' 1
qt109 chkpin109 '   && git -C "$REPO" archive "$EXPECTED_PLUGIN_COMMIT" "${CHK_PARTS_A[@]}" "$PLUGIN/$AP_TEST" "$PLUGIN/$LEGAL_TEST" "$PLUGIN/$FW_PROMPT" | tar --no-same-owner -xf - -C "$CHK_HOST/pin" \' 1
qt109 fwprompt109 'FW_PROMPT="tests/fixtures/fw_prompt.php"; FW_PROMPT_SHA="' 1
qt109 phpheredoc109 $'\nPHP\n)"' 41
qt109 inf109.evulist '        $EVU = ['\''existing_customer_enabled'\'', '\''winback_ended_enabled'\'', '\''customer_standing_enabled'\''];' 1
qt109 inf109.evug1 'EVU-G1' 48
qt109 inf109.qfg2b 'applied, ok, its own migration.log OK with its $MIG109_STMTS statements' 1
qt109 inf109.fwbw '$n product(s) in uCRM bear the name of the support product Part FW withholds, $a of them archived exactly true' 1
qt109 inf109.fwkw 'kept off the forms: $kh of $kt hidden on the uCRM catalogue screen' 1
qt109 inf109.fwcw 'the standard quotation records in force: $s0 — $s1 carrying a kit, $s2 the kit'\''s one-time fee, $s3 the withheld support product' 1
qt109 inf109.fwyw 'the hardware list (kyc_devices, $y3 row(s)): $y0 named like the withheld support product — $y1 active as includes/api/api_retailer.php reads them, $y2 as api/index.php reads them (a missing is_active counts)' 1
qt109 inf109.fwn1off 'FW-N1 followup_enabled reads off as the workers read it (PluginConfig::read, cron/followup_run.php'\''s rule): no enquiry follow-up is drafted or sent while it stays off — ' 1
qt109 inf109.fwn1draft 'FW-N1 followup_enabled on and followup_auto_send off as the workers read them: ' 1
qt109 inf109.fwt 'about 300 enquiry follow-ups a month that the old wording closed as escalated become due again from the copy' 1
qt109 inf109.wbcw '$c claim(s) (WB<service id>) in the last 45 days, the most the maintenance job keeps ($ca in all)' 1
qt109 sacall109 '  sa_stage "$sub"   # ' 1
qt109 fwcall109 '  fw_stage "$sub"   # ' 1
# ┄┄ 109-0q the registry ends ┄┄
QTR109="$(qtcheck109 "$SRC109")"
case "$QTR109" in
  "n=${#QTK109[@]} bad=- control=caught") [ "${#QTK109[@]}" -ge 1 ] || { echo "refusing: no quoted text is registered"; exit 2; } ;;
  "n=0 "*) echo "refusing: no quoted text is registered ($QTR109) — every qt109 line belongs between the registry's two marker lines (design §B.9)"; exit 2 ;;
  *" control=caught") echo "refusing: quoted text(s) no longer occur in $F109 as registered — $(printf '%s' "${QTR109#* bad=}" | sed -E 's/ control=.*$//; s/([^,:]+):([0-9]+)\/([0-9]+)/\1 found \2 time(s), registered \3/g; s/,/; /g') — the script changed under the case that quotes it: re-count the text on the script, or fix the case, never the check (design §B.9)"; exit 2 ;;
  *) echo "refusing: the quoted-text reading did not hold its own control ($QTR109) — a registered text given a wrong count must be named"; exit 2 ;;
esac

# ── 109-0s the static guard (S108H 707–771, one release on; MAP-rehearse §2 707–771; HANDOFF "Display variables").
# This rehearsal's reader (rh109q.py verbs109) reads 5.18.109's script as: the four counts of 5.18.107's reader (lk, qftool,
# wrapper, verbs); no set_config --key outside display text (setrun=0) but the throwaway-folder runs counted apart (probe:
# Q-CA6's carried refusal and SC-CA1's refusal and control, each on a /tmp data folder of its own); no wording, repair or
# seed tool run (wording=0: scripts/fw-wording.sh, scripts/repair-093.sh, tools/seed_knowledge.php each printed only); and
# its twenty display variables — owner_cmds' nineteen and FW_WORDING_CMD, in the order the script assigns them — each used
# only to be printed. VB109_WANT is MEASURED on the final script by that reader and written here from its output, never
# composed by hand: the final script's bytes are the interim build's but for PERSONA's values, which no field reads
# (MAP-rehearse §1 fact 7). VBX109_WANT is 5.18.108's reader (rh108q.py verbs108) over 5.18.109's script, measured the same
# way. ENFORCED IN RECORD MODE ONLY (decided, round 2): there, both lines must be written and read equal, and the record
# refuses otherwise. In a development run (the interim build, part 2 before the script is committed, the measuring run) the
# readers' lines on the script under rehearsal are RECORDED — "not yet measured" while the two are placeholders, "equal" or
# "differs" once written — and the plant control below runs against that reading, so that its result is known before the
# record: never a refusal, never a deadlock between part 2, the measuring run, the derivation and the record.
# The control, one plant per display variable (twenty, named by the reading's own cmds= field and asserted to be exactly
# owner_cmds' assignments and FW_WORDING_CMD's, read from the script), each inserted before the script's last line (its
# anchor the registered vtail109): FW_WORDING_CMD's tool and QF_FEES_ON_CMD's set_config run by their own text (refused on
# wording and setrun), the eighteen others run through the variable in turn as eval, bare, printed into a shell, printed
# from inside $( sh -c … ), one case arm running it, and bash -c — each refused on printed-only; then R7's three inherited
# plants (qftool, wrapper, verbs), QF_FEES_ON_CMD's command chained after an echo on one line (setrun: a print is text only
# as its line's last command), and an inert line (the control on the control) that must change nothing. ──
VB109_WANT='@MEASURE: python3 -I scripts/harness/deploy-5.18.109/rh109q.py verbs109 <the final script> — its one line, written here@'
VBX109_WANT='@MEASURE: python3 -I scripts/harness/deploy-5.18.108/rh108q.py verbs108 <the final script> — its one line, written here@'
case "$VB109_WANT|$VBX109_WANT" in *@MEASURE*) VBM109=unmeasured ;; *) VBM109=measured ;; esac
[ "$MODE109" != record ] || [ "$VBM109" = measured ] \
  || { echo "refusing: the static guard's expected lines are not measured yet (VB109_WANT, VBX109_WANT) — a record needs both: run each reader on the final script (MAP-rehearse §2 707–771: measured, never typed) and write its line here"; exit 2; }
DV109="$(python3 -I - "$SRC109" <<'PY' 2>/dev/null
import re, sys
s = open(sys.argv[1], encoding='utf-8').read()
L = s.split('\n')
o = [i for i, l in enumerate(L) if l == 'owner_cmds() {']
assert len(o) == 1, 'owner_cmds'
e = next(i for i in range(o[0] + 1, len(L)) if L[i] == '}')
own = [re.match(r'  ([A-Z][A-Z0-9_]*_CMD)="', l).group(1) for l in L[o[0] + 1:e] if re.match(r'  [A-Z][A-Z0-9_]*_CMD="', l)]
top = [i for i, l in enumerate(L) if l.startswith('FW_WORDING_CMD="')]
assert len(own) == len(set(own)) == 19 and len(top) == 1, (len(own), len(top))
order = sorted([(o[0] + 1 + k, v) for k, v in enumerate(own)] + [(top[0], 'FW_WORDING_CMD')])
print(','.join(v for _, v in order))
PY
)"
VB109_EARLY="$(python3 -I "$H109_DIR/rh109q.py" verbs109 "$SRC109" 2>/dev/null)"
[ -f "$H109_DIR/../deploy-5.18.108/rh108q.py" ] || { echo "refusing: 5.18.108's rehearsal's reader is not beside this one"; exit 2; }
VBX109_EARLY="$(python3 -I "$H109_DIR/../deploy-5.18.108/rh108q.py" verbs108 "$SRC109" 2>/dev/null)"
# the reference the plant control is read against: the measured line in a record, the reading itself in a development run
if [ "$MODE109" = record ]; then VBREF109="$VB109_WANT"; else VBREF109="$VB109_EARLY"; fi
VBCMDS109="$(tr ' ' '\n' <<<"$VBREF109" | sed -n 's/^cmds=//p')"
VBDV109="$( [ -n "$DV109" ] && [ "$VBCMDS109" = "$DV109" ] && [ "$(tr ',' '\n' <<<"$DV109" | grep -c .)" = 20 ] && echo twenty || echo "cmds:${VBCMDS109:-none}/${DV109:-unread}")"
if [ "$MODE109" = record ]; then
  [ "$VBDV109" = twenty ] || { echo "refusing: the display variables the static guard reads (${VBCMDS109:-none}) are not owner_cmds' nineteen and FW_WORDING_CMD in the script's own order (${DV109:-unread})"; exit 2; }
  [ "$VB109_EARLY" = "$VB109_WANT" ] || { echo "refusing: $F109's static guard reads $VB109_EARLY (want $VB109_WANT)"; exit 2; }
  [ "$VBX109_EARLY" = "$VBX109_WANT" ] || { echo "refusing: 5.18.108's reader reads $F109's static guard as $VBX109_EARLY (want $VBX109_WANT)"; exit 2; }
fi
# the plants' expected fields, by plant kind (the design's, not a measurement): inert same; the two run by their own text on
# their rule's field; the chained command setrun; every other display variable printed-only; R7's three on their own field
VBC109_WANT="inert:same,fwwording:wording,feeson:setrun,chained:setrun$(tr ',' '\n' <<<"$DV109" | grep -vxE 'FW_WORDING_CMD|QF_FEES_ON_CMD' | tr 'A-Z' 'a-z' | sed 's/_cmd$//; s/$/:printed-only/; s/^/,/' | tr -d '\n'),qftool:qftool,wrapper:wrapper,verbs:verbs"
VBD109="$(mktemp -d -p "${RH109_WORK:-${TMPDIR:-/tmp}}")"   # the step's work folder (round 3: never a /tmp entry a snapshot carries)
VBC109="$(python3 -I - "$SRC109" "$VBD109" "$H109_DIR/rh109q.py" "$VBREF109" "$(qtv109 vtail109)" "$DV109" <<'PY'
import subprocess, sys
src, d, q, want, tailtext, dv = sys.argv[1:7]
s = open(src, encoding='utf-8').read()
tail = '\n' + tailtext + '\n'
assert tailtext and s.count(tail) == 1 and s.endswith(tail), 'tail'
forms = ['  eval "${V}"\n', '  ${V}\n', "  printf '%s\\n' \"${V}\" | sh\n", '  echo "$(sh -c "${V}")"\n',
         '  case "$k" in quote_fees_enabled) bash -c "${V}" ;; *) printf \'\\n      %s\' "${V}" ;; esac\n', '  bash -c "${V}"\n']
plants = {'inert': '  : rh109-inert\n',
          'fwwording': '  ( cd "$REPO" && bash scripts/fw-wording.sh )\n',
          'feeson': '  docker exec -u "$DB_OWNER" -e DN_DATA_DIR="$PDD_IN" "$CONTAINER" php "$IN_CONTAINER/tools/set_config.php" --key quote_fees_enabled --value 1 >/dev/null 2>&1\n',
          'chained': '  echo "x"; php "$IN_CONTAINER/tools/set_config.php" --key quote_fees_enabled --value 1\n'}
i = 0
for v in dv.split(','):
    if v in ('FW_WORDING_CMD', 'QF_FEES_ON_CMD'):
        continue
    plants[v.lower()[:-4]] = forms[i % len(forms)].replace('${V}', '$' + v)
    i += 1
plants.update({'qftool': '  qf_tool "$PIN_ROOT" on chase\n', 'wrapper': '  "$QF_WRAPPER" on chase\n',
               'verbs': '  php "$IN_CONTAINER/$QF_TOOL" on chase\n'})
fields = lambda line: [w.split('=', 1) for w in line.split(' ')]
w = dict(x for x in fields(want) if len(x) == 2)
out = []
for k, line in plants.items():
    t = s[:-len(tail)] + '\n' + line + tail.lstrip('\n')
    assert t.count(line) == 1 and t.endswith(tail) and len(t) == len(s) + len(line), k
    f = '%s/%s.sh' % (d, k)
    open(f, 'w', encoding='utf-8').write(t)
    r = subprocess.run([sys.executable, '-I', q, 'verbs109', f], capture_output=True, text=True).stdout.strip()
    if r == want:
        out.append('%s:same' % k)
        continue
    g = dict(x for x in fields(r) if len(x) == 2)
    diff = [x[0] for x in fields(want) if len(x) == 2 and g.get(x[0]) != w.get(x[0])]
    out.append('%s:%s' % (k, diff[0] if diff else 'other'))
print(','.join(out))
PY
)"; rm -rf "${VBD109:?}"
if [ "$MODE109" = record ]; then
  [ "$VBC109" = "$VBC109_WANT" ] || { echo "refusing: the static guard's control did not hold ($VBC109; want $VBC109_WANT)"; exit 2; }
else
  # recorded, never enforced: the reading, what it is against the written lines, and the control's result — re-read as a
  # check at 109-0 (step 109.0), where a control that did not hold is a FAIL of that step, never a refusal of every step
  echo "  note  RH-NOTE 109-0s (development, $SCRIPT_SOURCE109 ${SCRIPT_SHA109:0:16}…): VB109_WANT $( [ "$VBM109" = measured ] && { [ "$VB109_EARLY" = "$VB109_WANT" ] && [ "$VBX109_EARLY" = "$VBX109_WANT" ] && echo "measured and read equal" || echo "measured but read otherwise"; } || echo "not yet measured") — rh109q.py verbs109 reads: ${VB109_EARLY:-unread}; rh108q.py verbs108 reads: ${VBX109_EARLY:-unread}; the display variables $VBDV109; the plant control $( [ "$VBC109" = "$VBC109_WANT" ] && echo held || echo "did not hold ($VBC109)")"
fi

# ── 109-cut: S108H, up to just before 108-10 (MAP-rehearse §3.2; S108H's own 108-cut one release on). Four asserted edits,
# each its anchor's count, its replacement's count and the result's length:
#   E1  S108H finds its helpers beside itself ($0's folder); sourced from here, its one folder line points at its own folder
#   E2  108-infra a (S108H :972) compares the clone's six wording files with HEAD's; HEAD retired the four wrappers (246a725,
#       MAP-rehearse §1 fact 1), so it compares with the commit the clone copies them from (S108H :955's own, read there)
#   E3  108-9e-0 (S108H :4500) likewise
#   E4  in a step of part 2 only (RH109_STEP P2.<k>): S108H's own block that sources 5.18.107's cut is taken out — the
#       shell is snap2's — and only that step's own sections are sourced, after S108H's guards (its lines above that block):
#       P2.1 108-0 to 108-3z; P2.2 108-5 and 108-4 part one; P2.3 108-4 D1, 108-5 part two, 108-7; P2.4 108-6 and 108-8 to
#       step 7; P2.5 108-8 steps 8–10; P2.6 108-9 — each boundary S108H's own top-level heading, asserted once and in order.
# Then (a): each of the 108 variables, guards and function heads 109 reads starts exactly one line of what is sourced.
# A part-3 step restores its shell from a snapshot and skips this whole block, from its first line to its last (devres109).
# The cut is written into the step's work folder (RH109_WORK, devres109's; round 3), so that a part-2 step stopped inside
# the sourced cut leaves nothing under /tmp: devres109 removes that folder at EXIT. devres109 finds this block by its first
# line, exactly as written here, and by its last, rm -f "$H109_PREFIX" — each once. ──
H109_PREFIX="$(mktemp -p "${RH109_WORK:-${TMPDIR:-/tmp}}")"
H108_HARNESS109="$H109_DIR/../deploy-5.18.108/rehearse.sh"; RH109_P2STEP="${RH109_STEP:-}"
case "$RH109_P2STEP" in P2.[1-6]) ;; '') ;; *) echo "refusing: this block sources part 2 (RH109_STEP P2.1–P2.6) or the whole cut (no RH109_STEP); a part-3 step skips it (${RH109_P2STEP})"; rm -f "$H109_PREFIX"; exit 2 ;; esac
[ -f "$H108_HARNESS109" ] || { echo "refusing: 5.18.108's rehearsal is not beside this one"; rm -f "$H109_PREFIX"; exit 2; }
H109_CUTR="$(python3 -I - "$H108_HARNESS109" "$H109_PREFIX" "$RH109_P2STEP" <<'PY'
import re, sys
src, dst, step = sys.argv[1:4]
anchor = ('echo; echo "== 108-10. what the rehearsal left behind, over 104\'s to 108\'s records alike: run alone, A13\'s and R18\'s lines, '
          'the sweeps, the fixtures\' leftovers, the chain\'s failure files, the end state, the static readings =="')
lines = open(src, encoding='utf-8').read().split('\n')
at = [i for i, l in enumerate(lines) if l == anchor]
assert len(at) == 1 and at[0] > 4000, at
# the last section heading before the anchor is 108-9's; the last code line before the anchor is 108-9zz's check, its label
# once in the cut; between it and the anchor, comment lines only (S108H's own 108-cut rule, one release on)
heads = [i for i in range(at[0]) if lines[i].startswith('echo; echo "== 108-')]
assert heads and lines[heads[-1]].startswith('echo; echo "== 108-9. the final --redeploy'), 'the last heading'
label = '"108-9zz '
# the last code line before the anchor holds the label; the check it ends may span several lines (S108H's spans three:
# check "…" \, the expected value \, the label alone), so the lines before it that end in " \" are walked back over, and
# the first line of that run must begin "check "
li = max(i for i in range(heads[-1], at[0]) if lines[i].strip() and not lines[i].lstrip().startswith('#'))
assert label in lines[li], lines[li][:60]
j = li
while j - 1 > heads[-1] and lines[j - 1].endswith(' \\'):
    j -= 1
assert lines[j].startswith('check '), ('the check holding the label', lines[j][:60])
cut = '\n'.join(lines[:at[0]]) + '\n'
assert cut.count(label) == 1, cut.count(label)
tail_i = max(i for i, l in enumerate(lines[:at[0]]) if label in l)
assert tail_i == li, (tail_i, li)
assert all((not l.strip()) or l.lstrip().startswith('#') for l in lines[tail_i + 1:at[0]]), 'code between the last check and the anchor'
# E1
old_dir = 'H108_DIR="$(cd "$(dirname "$0")" && pwd)"\n'
new_dir = 'H108_DIR="$(cd "$(dirname "$0")/../deploy-5.18.108" && pwd)"\n'
assert cut.count(old_dir) == 1 and cut.count(new_dir) == 0, cut.count(old_dir)
i_old = cut.index(old_dir)
assert cut[i_old + len(old_dir):].startswith('H108_ROOT=') and cut[:i_old].count('\n') >= 40, 'E1 place'
assert cut.count('\nH107_HARNESS108=') == 1 and i_old < cut.index('\nH107_HARNESS108='), 'E1 not in the guards'
c1 = cut.replace(old_dir, new_dir, 1)
assert c1.count(new_dir) == 1 and c1.count(old_dir) == 0 and len(c1) == len(cut) + len(new_dir) - len(old_dir)
# E2, E3: the commit S108H's 108-infra a copies the six wording files from (its own line, :955), read there
m = re.findall(r'^for f108 in \$WD108; do git -C "\$R" show "([0-9a-f]{7,40}):\$f108" > "\$REPO/\$f108"; done', c1, re.M)
assert len(m) == 1, ('the copy line', len(m))
rec = m[0]
e2o, e2n = 'git -C "$R" show "HEAD:$f108"', 'git -C "$R" show "%s:$f108"' % rec
e3o, e3n = 'git -C "$H108_ROOT" show "HEAD:$f108"', 'git -C "$H108_ROOT" show "%s:$f108"' % rec
assert c1.count(e2o) == 1 and c1.count(e3o) == 1 and c1.count('show "HEAD:$f108"') == 2, (c1.count(e2o), c1.count(e3o))
assert c1.index(e2o) < c1.index('echo; echo "== 108-pre.') < c1.index('echo; echo "== 108-9. ') < c1.index(e3o), 'E2/E3 places'
n2 = c1.count(e2n); n3 = c1.count(e3n)
c2 = c1.replace(e2o, e2n, 1).replace(e3o, e3n, 1)
assert c2.count('show "HEAD:$f108"') == 0 and c2.count(e2n) == n2 + 1 and c2.count(e3n) == n3 + 1
assert len(c2) == len(c1) + len(e2n) - len(e2o) + len(e3n) - len(e3o)
L = c2.split('\n')
# (a): each the start of exactly one line of the cut — 108's guards, the 108 variables 109 reads, and every 108 function
# head 109 calls (MAP-rehearse §3.2)
need = ('# ── 108-0 the guards ', 'for f in /data/ucrm /opt/dishnet /var/run/docker.sock /run/docker.sock; do', 'P108_EARLY=',
        'MSR108_EARLY=', 'VB108_EARLY=', 'VBX108_EARLY=', 'VBC108=', 'B108_EARLY=', 'H107_HARNESS108=',
        'DEPLOY108="$REPO/$F108"', 'OUT108="$SB/out108"; mkdir -p "$OUT108"; STATE108=', 'R108="$SB/r108"', 'H108="$SB/rh108"',
        'P108="$(sv108 "" EXPECTED_PLUGIN_COMMIT)"', 'B108="$(sv108 "" BASELINE_COMMIT)"', 'KEEP108=', 'PR108=', 'TRAP0_108=',
        'EVO0_108=', 'FAIL_PRE108=', 'NAMES108=', 'KITA108=', 'SNAP108=', 'AN108=', 'STK108="$R108/stk"')
fns = ('sv108', 'q108', 'kv108', 'jv108', 'js108', 'kvs108', 'qtr108', 'seed108', 'sd108', 'seedk108', 'pinroot108', 'pin092_108',
       'ledger108', 'ledgerx108', 'log108', 'bookdig108', 'ms108', 'logsha108', 'uplans108', 'ureq108', 'blk108', 'kept108',
       'printed108', 'digest108', 'dgr108', 'left108', 'installed108', 'onall108', 'expect108', 'run108', 'run108c',
       'run_line108c', 'last108', 'rc108', 'fresh108', 'tidy108', 'went108', 'quiet108', 'nogo108', 'checkgo108', 'sget108',
       'verd108', 'dep108', 'aft108', 'rbx108', 'rbno108', 'rbq108', 'hold108', 'csb1run108', 'rbhold108', 'pollrun108',
       'a13keep108', 'r18keep108', 'dredeploy108', 'v1run108', 'LEFT108', 'boot108', 'arm108', 'armrb108', 'armdh108',
       'armsc108', 'dhunblock108', 'anc108', 'weak108', 'ancc108', 'mutant108', 'snap108', 'snapeq108', 'reset108',
       'ph108', 'cleanup108', 'alone108', 'ahe108', 'lkao108', 'lkx108', 'migc108', 'pk108', 'pb108', 'stk108', 'cmd9_108',
       'qw9_108', 'wleft108', 'pl3_108', 'loose108')
assert len(fns) == len(set(fns)), 'fns'
missing = [x for x in need + tuple(f + '() {' for f in fns) if ('\n' + c2).count('\n' + x) != 1]
assert not missing, ('(a)', missing[:6])
out = c2
if step:
    # E4: the block that sources 5.18.107's cut, from the one line that begins H108_PREFIX="$(mktemp)" to the one line that
    # is exactly rm -f "$H108_PREFIX" (devres108's own rule)
    a = [i for i, l in enumerate(L) if l.startswith('H108_PREFIX="$(mktemp)"')]
    b = [i for i, l in enumerate(L) if l == 'rm -f "$H108_PREFIX"']
    assert len(a) == 1 and len(b) == 1 and a[0] < b[0] and b[0] - a[0] > 20, ('E4', a, b)
    L4 = L[:a[0]] + L[b[0] + 1:]
    top = L[:a[0]]                          # S108H's guards, run again at every step's start
    B = ['echo; echo "== 108-5 (part one). ', 'echo; echo "== 108-4. D1: ', 'echo; echo "== 108-6. on S1: ',
         'echo; echo "== 108-8 (step 8). ', 'echo; echo "== 108-9. the final --redeploy']
    at4 = []
    for p in B:
        h = [i for i, l in enumerate(L4) if l.startswith(p)]
        assert len(h) == 1, ('boundary', p, len(h))
        at4.append(h[0])
    assert at4 == sorted(at4) and at4[0] > a[0], 'boundaries in order, after the guards'
    k = int(step.split('.')[1])
    bounds = [len(top)] + at4 + [len(L4)]
    piece = L4[bounds[k - 1]:bounds[k]] if k > 1 else L4[len(top):bounds[1]]
    assert piece and (k == 1 or piece[0].startswith(B[k - 2])), ('piece', step)
    out = '\n'.join(top + ['# ── 109-cut, part 2: ' + step + ' — S108H\'s own guards above, its sections below (E4) ──'] + piece) + '\n'
    assert out.count('H108_PREFIX="$(mktemp)"\n') == 0 and out.count('\n. "$H108_PREFIX"\n') == 0, 'E4 left a sourcing line'
open(dst, 'w', encoding='utf-8').write(out)
print('E1=1 E2=1 E3=1 rec=%s step=%s lines=%d' % (rec, step or 'whole', out.count('\n')))
PY
)" || { echo "refusing: S108H could not be cut as asserted (${H109_CUTR:-no reading}) — the 109 cut's anchors, edits or (a) did not hold"; rm -f "$H109_PREFIX"; exit 2; }
# shellcheck disable=SC1090
. "$H109_PREFIX"
rm -f "$H109_PREFIX"

# ══ STEP109 109.0 ══
# Step 109.0 (part 3's first; MAP-rehearse §7.2): 109-0 after the chain, 109-infra, 109-pre and snap109 (S0). Its start is
# snap3, 108's S1′ after its --redeploy. The measuring run is this step, stopped after 109-pre10 (MEASURE ONLY).
# (b) the functions 109 calls through the 108 layer and the chain, after sourcing (or restoring): the 108 heads (a) asserted
# in the cut, and the chain's own beyond them (S108H 840–859's lists, one release on, read where 109 calls them)
for f109 in check has okline noteline failline fails n103 live inst_ver data94 owner104 dk104 tag106 spent99 sqx q105 kv105 jf105 ref105 \
            kv107 nsd107 fxs107 fxb107 fxsh107 sd107 seedk107 nskept107 kept107 cpr107 boot107 LEFT107 \
            install_commit dsnap104 drest104 fnow104 clk_set104 clk_to104 kday104 idle104 master106 qcheck106 qcheck106_now108 \
            u99_set u99_state_102 ug102 pubget standin_page v1read102 evo_calls vt_host base_log cat103 nr106 onst104 \
            run108c run_line108c qtr108 kvs108 jv108 js108 cmd9_108 qw9_108 LEFT108 cleanup108 alone108 stk108 wleft108 \
            sv108 kv108 q108 pinroot108 snapeq108 pl3_108 loose108 ahe108 lkx108 migc108 master104 kwin106 kdow104 setcfg106 setrc106; do
  declare -F "$f109" >/dev/null || { echo "refusing: the rehearsals this one runs did not define $f109()"; exit 2; }
done
# (c) non-empty: what 109 reads of 108's sections and the chain's (MAP-rehearse §3.2)
for v109 in P108 P108F V108 B108 B108F BV108 REL108 DEPLOY108 OUT108 STATE108 LKF108 R108 H108 KEEP108 STK108 SNAP108 \
            NAMES108 KITA108 PR108 RX108 FORMS108 NM108F PA108 PB108 TRAP0_108 EVO0_108 FAIL_PRE108 ALLCSV108 SETCSV108 \
            STEPMAP108 L2ON108 \
            P107 P107F V107 TX107 RXC107 KON107 QON107 W1ON107 OUT107 R107 H107 \
            SB REPO R P PD DATA VAULT RECS PLUGIN_BASE WEB_OK AFTER94 SCAN96 U99 PHPBIN IN_CONTAINER DATE_TS98 EVO_URL \
            CLKPRE104 CLKF104 R104 SALES104 REPORT104 NAMES104 PDD104_IN APPKEY99 U99_URL ADMIN102 MOUNT PLUGINS WPORT W8P107 \
            HEADB104; do
  [ -n "${!v109:-}" ] || { echo "refusing: the rehearsals this one runs did not set $v109"; exit 2; }
done
[ -s "$R108/phones108.txt" ] || { echo "refusing: the rehearsals this one runs left no 108 phone list ($R108/phones108.txt)"; exit 2; }
# the re-point took effect: the 108 layer found its helpers in its own folder, and every layer names one checkout
[ "$H108_DIR" = "$(cd "$H109_DIR/../deploy-5.18.108" && pwd)" ] && [ "$H108_ROOT" = "$H109_ROOT" ] && [ "$H107_ROOT" = "$H109_ROOT" ] \
  || { echo "refusing: the 108 layer's folder is $H108_DIR and its checkout $H108_ROOT — not 5.18.108's rehearsal beside this one, in this checkout"; exit 2; }
FAIL_PRE109=$FAILN   # the earlier rehearsals' failures, before this release's own sections: the last line names them (design §B.10)

# ══════════════════════════════════════════════════════════════════════════════════════
# 5.18.109's own rehearsal, on the sandbox built above.
# ══════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 109-0. the guards, read before the chain was built and read again here: the script and its pins, partB and partT, the quoted texts, the static guard, the cut, chain2's reuse =="
check "$( [ "$(git -C "$REPO" rev-parse -q --verify "$P109_EARLY^{commit}" 2>/dev/null)" = "$P109F_EARLY" ] && echo full)|$( [ "$B109F_EARLY" = "$P108F" ] && echo base108)|$(case "$MSR109_EARLY" in "measured="[1-9]*" expected=- on=$P109F_EARLY") echo measured ;; *) echo "$MSR109_EARLY" ;; esac)" \
      "full|base108|measured" \
  "109-0a ($MODE109 mode) $( [ -n "$MEASURE109" ] && echo "the measuring run's interim build" || { [ "$SCRIPT_SOURCE109" = interim ] && echo "the interim build $SRC109 (sha256 ${SCRIPT_SHA109:0:16}…, as RH109_SCRIPT_SHA256 named it)" || echo "the committed $F109"; })) pinned to $P109_EARLY (its full form the clone's object), its baseline $B109_EARLY 5.18.108's own pin — the chain's P108, read from both scripts; partB's MEASURED all measured (its state the name MEASURED_STATE, resolved), on the pin in full"
if [ -n "$MEASURE109" ]; then
  check "$(python3 -I - "$H109_ROOT/wip/derive-5.18.109/partT.py" <<'PY' 2>/dev/null
import ast, sys
tree = ast.parse(open(sys.argv[1], encoding='utf-8').read())
v = {t.id: n.value.value for n in tree.body if isinstance(n, ast.Assign) for t in n.targets
     if getattr(t, 'id', '') in ('PERSONA_MEASURED_ON', 'PERSONA_MEASURED_PHP') and isinstance(n.value, ast.Constant)}
print('%s|%s' % (v.get('PERSONA_MEASURED_ON', '?') or 'empty', v.get('PERSONA_MEASURED_PHP', '?') or 'empty'))
PY
)|${RH109_RESTORED:-unset}" "empty|empty|1" "109-0b MEASURE ONLY: partT records no PERSONA measurement yet, and this shell was restored from a snapshot (RH109_RESTORED=1), so this run measures it and stops after 109-pre10 (MAP-rehearse §4)"
  echo "  note  RH-NOTE 109-0: MEASURE ONLY — REHEARSE_MEASURE109 names the interim build $MEASURE109 (sha256 $(sha256sum < "$MEASURE109" | cut -c1-16)…); this run is not a record of $V109_EARLY's rehearsal"
elif [ "$PERSONA109" = unmeasured ]; then
  check "$MODE109|$PERSONA109" "dev|unmeasured" \
    "109-0b development before the measuring run: partT records no PERSONA measurement yet — recorded here as not yet measured, never refused (decided, round 2); 109-pre10's cross-check against partT and the script is not run, and A10 reads the script's own unmeasured value"
  echo "  note  RH-NOTE 109-0: PERSONA NOT YET MEASURED — a development run on $SCRIPT_SOURCE109 ${SCRIPT_SHA109:0:16}…; the measuring run (REHEARSE_MEASURE109, from snap3) comes next, and no record is made before it"
else
  check "$( [ "$(tree109e "$PON109_EARLY" | sha256sum | cut -c1-64)" = "$(tree109e "$P109F_EARLY" | sha256sum | cut -c1-64)" ] && echo pintree)|$( [ "$(tree109e "$P109F_EARLY" | grep -c .)" -lt "$(git -C "$H109_ROOT" ls-tree -r "$P109F_EARLY" -- "$PLUG109_EARLY" | grep -c .)" ] && echo filtered)|$NTT109_EARLY" \
        "pintree|filtered|$PLUG109_EARLY/$FWP109_EARLY" \
    "109-0b partT's PERSONA measured on ${PON109_EARLY:0:7}, whose plugin tree outside tests/ — its one fixture counted in — is the pin's (partT's own rule, re-read with git ls-tree; the filter kept that one tests/ line and took the rest out)"
fi
check "$(qtcheck109 "$SRC109")" "n=${#QTK109[@]} bad=- control=caught" \
  "109-0q the ${#QTK109[@]} registered quoted texts each occur in the script as often as registered (S108H's re-counted, 5.18.109's own beside them); the reading's control: a registered text given its count plus one, and a text not in the script, both named"
if [ "$MODE109" = record ]; then
  check "$(python3 -I "$H109_DIR/rh109q.py" verbs109 "$SRC109" 2>/dev/null)|$(python3 -I "$H108_DIR/rh108q.py" verbs108 "$SRC109" 2>/dev/null)|$VBC109|$(tr ',' '\n' <<<"$DV109" | grep -c .)" \
        "$VB109_WANT|$VBX109_WANT|$VBC109_WANT|20" \
    "109-0s the static guard: no switch-tool verb, no set_config outside display text but the throwaway-folder probes, no wording, repair or seed tool run; the twenty display variables printed only; 5.18.108's reader its own counts; each plant refused on its own field, the inert one changing nothing"
else
  check "$VBDV109|$VBC109|$(tr ',' '\n' <<<"$DV109" | grep -c .)" "twenty|$VBC109_WANT|20" \
    "109-0s (development: the guard's two lines $( [ "$VBM109" = measured ] && echo "measured, read $( [ "$VB109_EARLY|$VBX109_EARLY" = "$VB109_WANT|$VBX109_WANT" ] && echo equal || echo otherwise)" || echo "not yet measured — recorded, never enforced")) the readers' cmds= field the script's twenty display variables in its own order; each plant refused on its own field against the reading of the script under rehearsal, the inert one changing nothing — the control known before the record"
fi
check "$( [ "$H108_DIR" = "$(cd "$H109_DIR/../deploy-5.18.108" && pwd)" ] && echo repointed)|$( [ "$H108_ROOT" = "$H109_ROOT" ] && echo oneroot)|$(kv105 "$H109_CUTR" E1):$(kv105 "$H109_CUTR" E2):$(kv105 "$H109_CUTR" E3):$(kv105 "$H109_CUTR" rec)|$(n103 "$FAIL_PRE109")" \
      "repointed|oneroot|1:1:1:$(grep -oE '^for f108 in \$WD108; do git -C "\$R" show "[0-9a-f]+' "$H108_HARNESS109" | grep -oE '[0-9a-f]+$')|$FAIL_PRE109" \
  "109-cut S108H cut before 108-10, its folder line re-pointed (E1), its two comparisons with HEAD's retired wrappers re-pointed to the commit its clone copies them from (E2, E3: each once, read off S108H's own copy line), sourced (or restored); its functions and variables in place; FAIL_PRE109 a count"
CH2X109="$(ch2rule109 "${HEADB104:-unset}")"
check "$(kv105 "$CH2X109" chain)|$(kv105 "$CH2X109" tests)|$(WT9="$(kv105 "$CH2X109" wt)"; [ "${WT9%/*}" = "${WT9#*/}" ] && [ "$(n103 "${WT9%/*}")" -ge 1 ] && echo tests-only)|$(N9="$(kv105 "$CH2X109" named)"; echo "${N9%/*}")|$( [ "$(n103 "$(kv105 "$CH2X109" ctl)")" -ge 1 ] && echo ctl)" \
      "0|0|tests-only|0|ctl" \
  "109-0g chain2's reuse, read from Git against the commit the chain's clone recorded (HEADB104, ${HEADB104:0:7}): nothing the 93–107 chain runs or reads at run time has changed since — the whole folders of the quarantine's and 5.18.93's to 5.18.107's harnesses (their helpers among them), their deploy scripts, deploy-hybrid.sh and the two sales-followup scripts (the reading's control: 5.18.108's own harness folder, $(kv105 "$CH2X109" ctl) changed file(s) by the same diff); of the plugin's $(kv105 "$CH2X109" plugin) changed file(s) none is under tests/; the only working-tree plugin reads of the chain are \$P/tests/ — every line naming the working tree's plugin names its tests/ alone ($(kv105 "$CH2X109" wt): 5.18.106's and 5.18.107's number sweeps), safe while tests=0; a changed file the chain names it reads from a commit only ($(kv105 "$CH2X109" named)) — every install is install_commit, so chain2 stands as part 1 (decided)"
check "$(ch4rule109)" "$CH4X109" \
  "109-0g CH-4 (FIXTURES FS-12): each of the chain's $CH4N109 deploy scripts at HEAD checks out a pinned commit before each of its two executed deploy-hybrid.sh runs — four checkout -q lines each, two forward (\$EXPECTED_PLUGIN_COMMIT inside if [ -n \"\$PIN_CHECKOUT\" ], \$BASELINE_COMMIT) and two returns (\$ref, \$DEPLOY_REF), PIN_CHECKOUT=1 assigned once at the top level — and runs it a third time as --check alone, on its '  --check says:' line (it installs nothing); the totals the control, computed from the count of scripts"
echo "  note  RH-NOTE 109-cut: the chain's failures before 5.18.109's own sections: FAIL_PRE109=$FAIL_PRE109 — chain2's three of known limit 10 (wip/rehearsal-5.18.108/dev/chain1-failures.md) and any of 5.18.108's own sections in part 2 (none expected: its 108-infra a and 108-9e-0 compare with the commit they copy from, E2 and E3), reported with their attribution at 109-10, never absorbed (design §B.10)"

# ══════════════════════════════════════════════════════════════════════════════════════
# 109-infra — 5.18.109's machinery, one release on from S108H's (S108H 917–1835; MAP-rehearse §2, §3). Every text the
# script prints that a reading here expects is a registered quoted text, used only as "$(qtv109 KEY)"; where a line holds
# a variable, the registered fragments that hold none are composed with the values this rehearsal reads from the script
# and from Git. Every insertion into a stand-in is asserted — its anchor's count, the order, the replacement's count, the
# result — and has its control; every reading its positive control. The states the helpers leave (MAP-rehearse §3.4):
# reset109 → S0 (109-pre's snapshot, 3767406 serving); dep109 → S1 when PASSED; dredeploy109 → S1′; rbx109 and v1run109 →
# 3767406 serving.
# ══════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 109-infra. 5.18.109's own: the script and the owner's tools in the clone, its folders, the typist and the runners, the readers, the hooks, the weakened copies, the snapshot, its own numbers, A13's and R18's lines kept =="
# ── 109-infra 0 — what this part reaches through the chain, and the baselines 109-10 reads against ──
for f109 in ug102 tables104 qrun104c; do declare -F "$f109" >/dev/null || { echo "refusing: the rehearsals this one runs did not define $f109()"; exit 2; }; done
[ -f "$H107/boot.php" ] || { echo "refusing: 5.18.107's boot.php ($H107/boot.php) is not in the sandbox"; exit 2; }
AM0_109="$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")"; WF0_109="$(n103 "$(grep -c . "$R104/wait104.fail" 2>/dev/null)")"
BR0_109="$(n103 "$(grep -c '^run109-' "$SB/bad-runs" 2>/dev/null)")"
ST0_109="$(GIT_OPTIONAL_LOCKS=0 git -C "$R" status --porcelain 2>/dev/null | sha256sum | cut -c1-16)"   # this checkout as the rehearsal found it (never git's optional index lock: nothing is written into the checkout)
WL0_109="$(n103 "$(grep -c . "$SB/web.log" 2>/dev/null)")"; WF0X_109="$(n103 "$(grep -cE 'Fatal error|Parse error' "$SB/web.log" 2>/dev/null)")"
# 107's and 108's hooks never fire under 109 (MAP-rehearse §2, 918–938): their counters read here, asserted at 109-10
BF0_109="$(n103 "$(grep -c . "$SB/boot107.fired" 2>/dev/null)")"; RF7_0_109="$(n103 "$(grep -c . "$SB/rbfail107.fired" 2>/dev/null)")"
RF0_109="$(n103 "$(grep -c . "$SB/rbfail108.fired" 2>/dev/null)")"; DF0_109="$(n103 "$(grep -c . "$SB/dhfail108.fired" 2>/dev/null)")"
SF0_109="$(n103 "$(grep -c . "$SB/sc108touch.fired" 2>/dev/null)")"

# ── 109-infra a — the script under rehearsal into the clone: the committed script — or, in the measuring run alone, the
# interim build REHEARSE_MEASURE109 names — copied, compared byte for byte, its registered texts counted in the copy exactly
# as in its source. The owner's tools this rehearsal runs as printed (TOOLS109, 109-0e) as the checkout's HEAD has them,
# each compared with HEAD's in the clone (MAP-rehearse §1 fact 8). 5.18.108's script as committed. Every pin read from the
# copy, never written; the mode words of the verdict lines read from the script's own option parsing. ──
DEPLOY109="$REPO/$F109"
[ "$R" = "$H109_ROOT" ] || { echo "refusing: the chain's checkout ($R) is not this rehearsal's ($H109_ROOT)"; exit 2; }
if [ "$SCRIPT_SOURCE109" = committed ]; then
  [ "$SRC109" = "$R/$F109" ] || { echo "refusing: the committed script is $R/$F109, not $SRC109"; exit 2; }
else
  [ "$MODE109" = dev ] && [ "$(sha256sum < "$SRC109" | cut -c1-64)" = "$SCRIPT_SHA109" ] || { echo "refusing: the interim build changed since 109-0a read it ($SRC109)"; exit 2; }
fi
cp "$SRC109" "$DEPLOY109"
for f109 in $TOOLS109; do git -C "$R" show "HEAD:$f109" > "$REPO/$f109"; done
cmp -s "$R/$F108_109" "$REPO/$F108_109" || cp -p "$R/$F108_109" "$REPO/$F108_109"
sv109() { sed -nE "s/^$2=\"([^\"]*)\".*/\1/p; t; s/^$2=([^ \";]+).*/\1/p" "${1:-$DEPLOY109}" | head -1; }   # sv109 FILE NAME — a value the script states ("" for DEPLOY109)
P109="$(sv109 "" EXPECTED_PLUGIN_COMMIT)"; P109F="$(sv109 "" EXPECTED_PLUGIN_COMMIT_FULL)"; V109="$(sv109 "" EXPECTED_VERSION)"
B109="$(sv109 "" BASELINE_COMMIT)"; B109F="$(sv109 "" BASELINE_COMMIT_FULL)"; BV109="$(sv109 "" BASELINE_VERSION)"
REL109="$(sv109 "" RELEASE_BRANCH)"; BRANCH109="$(sv109 "" BRANCH)"
git -C "$REPO" fetch -q origin "refs/heads/$REL109:refs/remotes/origin/$REL109" 2>/dev/null || true
if ! git -C "$REPO" cat-file -e "$P109F^{commit}" 2>/dev/null; then
  for b109 in $(git -C "$R" for-each-ref --contains "$P109F" --format='%(refname:short)' refs/heads 2>/dev/null | head -3); do
    git -C "$REPO" fetch -q origin "refs/heads/$b109:refs/remotes/origin/$b109" 2>/dev/null && break
  done
fi
git -C "$REPO" cat-file -e "$P109F^{commit}" 2>/dev/null || { echo "refusing: the clone does not hold $V109's pin $P109F"; exit 2; }
MW_AFTER109="$(sed -nE 's/^.*MODE="([a-z]+)";$/\1/p' <<<"$(qtv109 inf109.modeafter)")"; MW_RB109="$(sed -nE 's/^.*MODE="([a-z]+)";$/\1/p' <<<"$(qtv109 inf109.moderb)")"
MW_DEP109="$(sed -nE 's/^.*MODE="([a-z]+)";$/\1/p' <<<"$(qtv109 inf109.modedeploy)")"
check "$(cmp -s "$SRC109" "$DEPLOY109" && echo copied)|$( [ "$(qtcheck109 "$DEPLOY109")" = "$QTR109" ] && echo texts)|$(for f109 in $TOOLS109; do git -C "$R" show "HEAD:$f109" 2>/dev/null | cmp -s - "$REPO/$f109" && echo x; done | grep -c x)|$P109|$( [ "$(git -C "$REPO" rev-parse "$P109^{commit}" 2>/dev/null)" = "$P109F" ] && echo full)|$( [ "$P109F|$B109F" = "$P109F_EARLY|$B109F_EARLY" ] && echo early)|$B109|$( [ "$B109F" = "$P108F" ] && echo base108)|$BV109|$(git -C "$REPO" merge-base --is-ancestor "$B109F" "$P109F" 2>/dev/null && echo after108)|$V109|$MW_AFTER109,$MW_RB109,$MW_DEP109|$(inst_ver)|$(live)" \
      "copied|texts|$(wc -w <<<"$TOOLS109")|${P109F:0:${#P109}}|full|early|${P108F:0:${#B109}}|base108|$V108|after108|$V109_EARLY|after,rollback,deploy|$V108|$P108" \
  "109-infra a $( [ -n "$MEASURE109" ] && echo "the measuring run's interim build (MEASURE ONLY)" || { [ "$SCRIPT_SOURCE109" = interim ] && echo "the interim build (development)" || echo "the committed script"; }) in the clone, byte for byte, its ${#QTK109[@]} registered texts counted there as in its source; the owner's $(wc -w <<<"$TOOLS109") tools as HEAD has them; pinned to $P109 (its full form the clone's), on 5.18.108's own pin $B109 — read from both scripts — $V109 after $BV109; $(inst_ver) serving (108-9's --redeploy)"

# ── 109-infra b — the run folder, this rehearsal's own folder, its readers and its plants (S108H 976–1096, one release on).
# The helpers run from copies in the sandbox (the store's user reads them there), compared with the checkout's. ──
OUT109="$SB/out109"; mkdir -p "$OUT109"; STATE109="$OUT109/state-$V109.env"; LKF109="$OUT109/lk-key-$V109"
R109="$SB/r109"; mkdir -p "$R109/logs" "$R109/mutants" "$R109/sheets" "$R109/exec" "$R109/scan" "$R109/vault" "$R109/tok" "$R109/ucrm" "$R109/evo" "$R109/case" "$R109/rc" "$R109/kept" "$R109/boot" "$R109/snap" "$R109/a13" "$R109/r18" "$R109/alone" "$R109/stk"
H109="$SB/rh109"; mkdir -p "$H109/v" "$H109/ref" "$H109/pin"; cp "$H109_DIR/rh109q.py" "$H109_DIR/rh109-seed.php" "$H109_DIR/rh109-read.php" "$H109/"; chmod 755 "$H109"; chmod 644 "$H109"/rh109*
chown 1000:1000 "$H109/v" "$R109/boot"; chmod 700 "$H109/v"
KEEP109="$R109/kept"; chown 1000:1000 "$KEEP109"; chmod 700 "$KEEP109"   # every plant keeps first here (rh109-seed.php refuses an undo whose keep is not there)
STK109="$R109/stk"; chmod 700 "$STK109"                                    # a file kept before a plant (pk109)
git -C "$REPO" archive "$P109F" "$P" | tar -xf - -C "$H109/pin"; chown -R 1000:1000 "$H109/pin"
mkdir -p "$H109/basekb"; git -C "$REPO" archive "$B109F" "$P/tools/knowledge_seed.json" | tar -xf - -C "$H109/basekb"   # the baseline's seed, for kb109
pinroot109() { echo "$H109/pin/$P"; }   # the pin's code root (Git's tree, in this rehearsal's folder)
# the baseline's own tree from Git (3767406): the code root of every plant 109-pre makes through a release's classes, and
# the root fuwin109 reads followup_scan.php's text from (moved here from 109-pre so that 109-infra n reads it too)
rm -rf "$H109/base109"; mkdir -p "$H109/base109"; git -C "$REPO" archive "$B109F" "$P" | tar --no-same-owner -xf - -C "$H109/base109"; chown -R 1000:1000 "$H109/base109"; chmod -R a+rX "$H109/base109"
BASE109="$H109/base109/$P"
pin092_109() { echo "$(pinroot109)/migrations/092_wa_no_ai.sql"; }
MIG109P="$(sv109 "" MIG109_LAST_PATH)"   # migrations/093_….sql, read from the script
pin093_109() { echo "$(pinroot109)/$MIG109P"; }
PIN092SHA109="$(sha256sum < "$(pin092_109)" 2>/dev/null | cut -c1-64)"; PIN092MD5_109="$(md5sum < "$(pin092_109)" 2>/dev/null | cut -c1-32)"
PIN093SHA109="$(sha256sum < "$(pin093_109)" 2>/dev/null | cut -c1-64)"; PIN093MD5_109="$(md5sum < "$(pin093_109)" 2>/dev/null | cut -c1-32)"
LOGW109() { printf '2>&1 | ( umask 077; exec tee %s/%s-%s.log )' "$OUT109" "$1" "$DATE_TS98"; }   # the script's LOGW (inf109.logw), as it prints it under FAKE_TODAY
EXP_AFTER109="cd $REPO && bash $F109 --after-only $(LOGW109 after)"          # AFTER_CMD (inf109.aftercmd)
EXP_ROLLBACK109="cd $REPO && bash $F109 --rollback $(LOGW109 rollback)"      # ROLLBACK_CMD (inf109.rbcmd)
EXP_REDEPLOY109="cd $REPO && bash $F109 --redeploy $(LOGW109 redeploy)"      # REDEPLOY_CMD (inf109.rdcmd)
q109() { python3 -I "$H109/rh109q.py" "$@"; }        # this rehearsal's own readers (rh109q.py)
kv109() { q105 kv "$1" "$2"; }                        # one key=value field of a line, by the chain's reader
# 109's readers of the live book, its log and the stand-in uCRM (rh109q.py, read-only: mode=ro, query_only; MAP-seed §4).
# The book is checkpointed first. A reader that fails prints one line: its own unread:<Error> (exit 3), else unread.
rq109() { local m="$1"; shift; sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q109 "$m" "$@" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }   # rq109 MODE ARG… — one reader, unread on failure
ledger109() { rq109 ledger "$DATA/plugin.sqlite3"; }          # mig092= mig093= wa_no_ai= wa_price_hi=
ledgerx109() { rq109 ledgerx "$DATA/plugin.sqlite3"; }        # … rows= obj092= sc092= mig093= cks093= sc093= obj093= col093= after093= last=
logmig109() { rq109 logmig "$DATA/migration.log"; }           # migration.log per line: ok092= partial092= warning092= ok093= partial093= warning093= w071= pcause093= mk= mkt= size= okoff092= okoff093= paroff093= owner= lines= (no trim=)
bookdig109() { rq109 bookdig "$DATA/plugin.sqlite3"; }
ms109() { rq109 sched "$DATA/plugin.sqlite3"; }
evst109() { rq109 evstat "$DATA/plugin.sqlite3" "$@"; }
logsha109() { sha256sum < "$DATA/migration.log" 2>/dev/null | cut -c1-16; }
uplans109() { rq109 plans108 "${1:-$U99/state.json}"; }       # the stand-in's plans by SA's own rule (unchanged, RD11): ids and counts only
ureq109() { rq109 req109 "$R109/ucrm/run-$1.req" "${2:-service-plans}"; }   # ureq109 TAG [PATH] — a run's requests of one uCRM path, in order
blk109() { rq109 blocks109 "$@"; }                            # the one-block rule over kept outputs (N45)
prods109() { rq109 prods109 "${1:-$U99/state.json}" "${2:-$FWN109}"; }      # the stand-in's products by FW-G1's name rule (CAT: FWN109, or the pin's plugin root — its catalogue)
ucat109() { rq109 ucat109 "$DATA/plugin.sqlite3" "${PRODIDS109:--}"; }   # PRODIDS109: the planted products' ids, 109-pre2 (never a "pid" name: devres remaps those)   # the uCRM catalogue screen's records
kyc109() { rq109 kyc109 "$DATA/plugin.sqlite3" "$FWN109"; }  # the hardware list by FW-G1 (d)'s counters
# fuwin109 [DATA-DIR] — F16 (decided, round 2): what the four follow-up jobs could act on once the switches are on, by each
# job's own predicate, under the clock (rh109q.py fuwin: the scan's candidate SQL asserted to stand in followup_scan.php,
# sql=same); FUMAX109 the jobs' max age as THEY read it — rh109q.py fumax over p, d and k in PluginConfig's order (round 3;
# fumax109 below, read at 109-infra n and again at 109-pre6-0) — '-' where no file decides: the scan's own default, read
# from its text
fuwin109() { rq109 fuwin "${1:-$DATA}/plugin.sqlite3" "$(fnow104)" "${FUMAX109:--}" "$BASE109"; }
fumax109() { rq109 fumax "$DATA/kyc_config.json" "$PD/data/config.json" "$DATA/config.json" "$BASE109"; }   # fumax=<h|-|unusable> from=<p|d|k|default> unread=<places|-> scan=<default>
# fusent109 SINCE PHONES [DATA-DIR] — F16 option (c)'s reading (round 4): the follow-up SENDS of the case's own conversations
# since SINCE (an epoch on the clock: the pass's start), PHONES comma-joined digits as normalisePhone stores them — rh109q.py
# fusent: "fusent=read sends=<followup_sends rows on those phones' follow-ups, sent_at at or after SINCE> fus=<their
# follow-ups whose last_sent_at is at or after SINCE>"; mpost109 takes it right after a pass that declared (c)
fusent109() { rq109 fusent "${3:-$DATA}/plugin.sqlite3" "$1" "$2"; }
# places109 KEY… — each KEY's class in k, s, p and d (rh109q.py places109: KEY=k:<c>,s:<c>,p:<c>,d:<c>, c absent, empty, v0,
# v1, set, norow or unread; never a value). Not keys109 below, which prints the eight new keys in its own -/x form
places109() { rq109 places109 "$DATA/kyc_config.json" "$DATA/plugin.sqlite3" "$PD/data/config.json" "$DATA/config.json" "$@"; }
wb109() { rq109 wb109 "$DATA/plugin.sqlite3" "$(fnow104)" "$DEPLOY109"; }   # win-back claims and ledger rows by WB-N1's windows, under the clock; sql=same: the wb mode's SQL stands in the script
kb109() { rq109 kb109 "$DATA/plugin.sqlite3" "$H109/basekb/$P" "$(pinroot109)"; }   # the Knowledge Base's rows by key and source, against the baseline's seed and the pin's
qw109() { rq109 qw109 "$DATA/kyc_config.json" "$DATA/plugin.sqlite3" "${1:--}"; }   # qw109 [REF] — the three tax texts by rb_qw's classes; amt/ref compared, never printed
mg093r109() { rq109 mg093r "$DATA/plugin.sqlite3" "$(pinroot109)/migrations/017_wa_conversation_store.sql" "$(pin093_109)"; }   # 093's shape, in mg093's words
kept109() { find "$KEEP109" -mindepth 1 2>/dev/null | wc -l | tr -d ' '; }   # FILES, not tags: a case expecting a keep to stand reads the sum of its live tags' kept_files (a book keep is 3: .db, .meta, .after), never a typed number
printed109() { grep -F -- "$2" <<<"$1" | grep -E '^      ' | head -1 | sed -E 's/^ {6}//'; }   # printed109 OUTPUT FRAGMENT — the first command line the script printed (six spaces) holding FRAGMENT
# the eight new keys' places, read-only (MAP-rehearse §5 pre4): each key in p, d, k and s — absent, or a value's kind
# (present); its control is a copy of k with one key planted. keys109 [K-FILE] — "<key>:<p><d><k><s>,…" with - absent, x present, ? unread
EVU8_109="existing_customer_enabled winback_ended_enabled customer_standing_enabled existing_customer_scope existing_customer_reply_hours existing_customer_alert_cooldown_hours existing_customer_reply_text ai_plan_exclude_ids"
keys109() {
  sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
  python3 -I - "$PD/data/config.json" "$DATA/config.json" "${1:-$DATA/kyc_config.json}" "$DATA/plugin.sqlite3" $EVU8_109 <<'PY' 2>/dev/null || echo unread
import json, os, sqlite3, sys
p, d, k, db, keys = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5:]
def jf(f):
    if not os.path.exists(f):
        return {}
    try:
        v = json.load(open(f, encoding='utf-8'))
        return v if isinstance(v, dict) else None
    except Exception:
        return None
def st():
    try:
        c = sqlite3.connect('file:%s?mode=ro' % db, uri=True, timeout=15); c.execute('PRAGMA query_only = ON')
        r = c.execute('SELECT data FROM kyc_config WHERE id = 0').fetchone()
        v = json.loads(r[0]) if r else {}
        return v if isinstance(v, dict) else None
    except Exception:
        return None
P = [jf(p), jf(d), jf(k), st()]
print(','.join('%s:%s' % (n, ''.join('?' if x is None else ('x' if n in x else '-') for x in P)) for n in keys))
PY
}
# jv109/js109 — k's or the store row's value of KEY, as JSON, or absent (S108H's jv108/js108, re-pointed)
jv109() { jv108 "$@"; }
js109() { js108 "$@"; }
kvs109() { kvs108 "$@"; }
# 109's own numbers (+2567001090NN; MAP-rehearse §2 1722–1745; MAP-seed) and its mark: set here, before the first plant;
# proved free at 109-infra j. The control is 106's range (S108H's RXC108), literal in 106's rehearsal — not 108's: 108's
# harness builds each of its numbers from PR108 at run time, so its range is literal nowhere and read 0 (round 6: the first
# measuring run, 28 Dec).
PR109='+2567001090'
RX109='(^|[^0-9])(\+?256|0)?7001090[0-9]{2}([^0-9]|$)|0700 109 0[0-9]{2}'; RXC109="$RXC108"
ph109() { case "${1:-}" in [0-9][0-9]) printf '%s%s\n' "$PR109" "$1" ;; *) echo "ph109:${1:-}" >> "$SB/anchor-missing"; return 1 ;; esac; }   # ph109 NN
seed109() {   # seed109 CODE-ROOT OPS-JSON [DATA-DIR] — rh109-seed.php over the live data folder (or DATA-DIR), as the store's user, under
              # the clock, RH109_RANGE given to that run alone (S108H's seed108, re-pointed); one line of JSON, or none(<why>).
              # TMPDIR is the seed's own folder in the sandbox (round 3): even SQLite's unlinked temporary files stand there,
              # never under /tmp, where a snapshot would carry them (read109 likewise)
  local o v="$H109/v/seed-vault.json"
  rm -f "$v"; [ ! -f "$VAULT" ] || { cp "$VAULT" "$v"; chown 1000:1000 "$v"; chmod 600 "$v"; }
  [ -f "$v" ] || { printf '{}\n' > "$v"; chown 1000:1000 "$v"; chmod 600 "$v"; }
  o="$(cd "$H109/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env DN_VAULT_FILE="$v" RH109_RANGE="${PR109#+}" LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" TMPDIR="$H109/v" \
        http_proxy= https_proxy= HTTP_PROXY= HTTPS_PROXY= NO_PROXY='*' "$PHPBIN" -d log_errors=0 "$H109/rh109-seed.php" "$1" "${3:-$DATA}" "$2" 2>"$H109/v/seed.err")"
  rm -f "$v"
  case "$o" in '{'*) printf '%s' "$o" ;; *) echo "none($(head -c 160 "$H109/v/seed.err" | tr -c 'A-Za-z0-9 :._(),-' '_'))" ;; esac
}
sd109() { python3 -I -c 'import json,sys; d=json.loads(sys.argv[1]); print(d.get(sys.argv[2], ""))' "$1" "$2" 2>/dev/null; }   # sd109 JSON KEY — one field of a seed's answer
# seedcode109 ANSWER — a refusal's CODE, "family:word" (FIXTURES §1's list), read from seed109's none(…) — which carries the
# head of the seed's own stderr, where the code stands — or nothing where the answer is not a refusal. A case matches the
# code, never the prose
seedcode109() { case "$1" in none\(*) grep -oE '\((bootsafe|wbadd|fuadd|fuback|fuage|nd|mlogpad|mlog|ledger093|p093|settle|keep):[a-z]+' <<<"$1" | head -1 | tr -d '(' ;; esac; }
seedk109() { seed109 "$1" "[{\"op\":\"$2\",\"keep\":\"$KEEP109\",\"tag\":\"$3\"${4:+,$4}}]"; }   # seedk109 ROOT OP TAG [JSON-FIELDS] — one op with this rehearsal's keep folder and TAG
read109() {   # read109 MODE ROOT ARG… — rh109-read.php, read-only PHP through ROOT on a COPY in this rehearsal's folder, as the store's user, under the clock
  (cd "$H109/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" TMPDIR="$H109/v" "$PHPBIN" -d log_errors=0 "$H109/rh109-read.php" "$@" 2>/dev/null) || echo unread
}
# The pin's ladder, read by the RELEASE's own code from Git (S108H 1039–1096, carried), and the script's own lists: $X (the
# LK reading's keys — the eight new keys among them, RD10), $NS (NS-G1's two), $NSF (K, Q and W.1) and $EVU (EVU-G1's
# three), each the start of exactly one line, its names its quoted words. digest109 — "every ladder key and every key of
# the $X list as before" — reads what the script's LK-AO, LK-RB0 and LK-RB1 read; its control a copy of k with one key of
# the $X list alone changed.
git -C "$REPO" archive "$P109F" "$P/lib" "$P/tools" | tar -xf - -C "$H109/ref"; chown -R 1000:1000 "$H109/ref"
LAD109="$(ref105 ladder "$H109/ref/$P")"
ALLCSV109="$(jf105 "$LAD109" all)"; SETCSV109="$(jf105 "$LAD109" settings)"; STEPMAP109="$(jf105 "$LAD109" stepmap)"
XL109="$(python3 -I - "$DEPLOY109" "$(qtv109 inf109.xlist)" "$(qtv109 inf109.nslist)" "$(qtv109 inf109.nsflist)" "$(qtv109 inf109.evulist)" <<'PY' 2>/dev/null
import re, sys
lines = open(sys.argv[1], encoding='utf-8').read().split('\n')
out = []
for start in sys.argv[2:6]:
    at = [l for l in lines if l.startswith(start)]
    assert len(at) == 1, (start.strip()[:12], len(at))
    l = at[0]
    assert l.count('[') == 1 and l.count(']') == 1 and l.index('[') < l.index(']'), start.strip()[:12]
    body = l[l.index('['):l.index(']') + 1]
    names = re.findall(r"'([a-z0-9_]+)'", body)
    assert names and len(names) == len(set(names)) and 2 * len(names) == body.count("'"), start.strip()[:12]
    out.append(','.join(names))
print('|'.join(out))
PY
)"
XCSV109="$(cut -d'|' -f1 <<<"$XL109")"; NSCSV109="$(cut -s -d'|' -f2 <<<"$XL109")"; NSFCSV109="$(cut -s -d'|' -f3 <<<"$XL109")"; EVUCSV109="$(cut -s -d'|' -f4 <<<"$XL109")"
csvl109() { tr ',' '\n' <<<"$1" | grep . | sort -u; }   # csvl109 CSV — one name a line, sorted, once each
SETX109="$SETCSV109$(comm -23 <(csvl109 "$XCSV109") <(csvl109 "$ALLCSV109,$SETCSV109") | sed 's/^/,/' | tr -d '\n')"
lkl109() { q105 lk "$DATA/plugin.sqlite3" "$1" "$PD/data/config.json" "$DATA/config.json" "$ALLCSV109" "$2" "$STEPMAP109"; }
dg109() { kv105 "$(lkl109 "$1" "$2")" digest; }
digest109() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; dg109 "$DATA/kyc_config.json" "$SETX109"; }
dgr109() {   # dgr109 — digest109's reading and what makes it one: DIGEST:UNREAD:CONTROL from ONE lk reading (S108H's dgr108)
  local l f c; sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; l="$(lkl109 "$DATA/kyc_config.json" "$SETX109")"
  f="$H109/v/dgr-ctl.json"; ( umask 077; printf 'RH109 not json {' > "$f" ); c="$(kv105 "$(lkl109 "$f" "$SETX109")" unread)"; rm -f "$f"; [ -e "$f" ] && c="$c+left"
  echo "$(kv105 "$l" digest):$(kv105 "$l" unread):$c"
}
DGK109="$(tr ',' '\n' <<<"$EVUCSV109" | head -1)"; DGF109="$H109/v/digest-ctl.json"   # the control's key: one of the eight new keys, never a ladder key
python3 -I - "$DATA/kyc_config.json" "$DGK109" "$DGF109" <<'PY' 2>/dev/null
import json, os, sys
src, key, dst = sys.argv[1:4]
d = json.load(open(src, encoding='utf-8')) if os.path.exists(src) else {}
assert isinstance(d, dict) and key
d[key] = 'RH109SECRET-digest-control-' + ('y' if d.get(key) == 'RH109SECRET-digest-control-x' else 'x')
fd = os.open(dst, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600); os.write(fd, json.dumps(d).encode()); os.close(fd)
PY
sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
DGC109="$(a="$(dg109 "$DATA/kyc_config.json" "$SETX109")"; b="$(dg109 "$DGF109" "$SETX109")"; c="$(dg109 "$DATA/kyc_config.json" "$SETCSV109")"; e="$(dg109 "$DGF109" "$SETCSV109")"
           if [ "${#a}" = 16 ] && [ "$a" != "$b" ] && [ "$c" = "$e" ]; then echo caught; else echo "missed:${#a}"; fi)"; rm -f "$DGF109"
check "$( [ -n "$ALLCSV109" ] && [ -n "$SETCSV109" ] && echo read)|$( [ "$ALLCSV109" = "$ALLCSV108" ] && echo all108)|$( [ "$SETCSV109" = "$SETCSV108" ] && echo set108)|$( [ "$STEPMAP109" = "$STEPMAP108" ] && echo steps108)|$( [ -n "$XCSV109" ] && [ -n "$NSCSV109" ] && [ -n "$NSFCSV109" ] && [ -n "$EVUCSV109" ] && echo xread)|$(comm -23 <(csvl109 "$NSCSV109,$EVUCSV109") <(csvl109 "$XCSV109") | grep -c .)|$(for k109 in $EVU8_109; do grep -qxF -- "$k109" <(csvl109 "$XCSV109") || echo "$k109"; done | grep -c .)|$(comm -23 <(csvl109 "$NSFCSV109") <(csvl109 "$XCSV109,$SETCSV109") | grep -c .)|$DGC109|$(for f109 in rh109q.py rh109-seed.php rh109-read.php; do cmp -s "$H109_DIR/$f109" "$H109/$f109" && echo x; done | grep -c x)|$( [ "${#PIN092SHA109}" = 64 ] && [ "${#PIN093SHA109}" = 64 ] && echo pin)" \
      "read|all108|set108|steps108|xread|0|0|0|caught|3|pin" \
  "109-infra b the pin's ladder read by its own code from Git, its keys, settings and steps 5.18.108's; the script's \$X list ($(csvl109 "$XCSV109" | grep -c .) keys) read from its one line, holding NS-G1's two and EVU-G1's three switches and all eight new keys (RD10), NS-G1's reported three among it or the ladder's settings; digest109 reads them too — one of the new keys alone changed in a copy of k moves it and not the ladder's own reading; the three helpers and the pin's tree in the sandbox"

# ── 109-infra c — the script's lists are Git's delta (S108H 1097–1118): EXPECTED_ADDED and EXPECTED_CHANGED against
# 3767406 → the pin, each count from Git, never typed; COPY_MARK one of the files the release changes; 093 the one
# migration added. left109 must read 0 at every reset (install_commit removes added files). ──
CM109="$(sv109 "" COPY_MARK)"
ADDED109="$(sed -n 's/^EXPECTED_ADDED="\(.*\)"$/\1/p' "$DEPLOY109")"; NA109=$(wc -w <<<"$ADDED109")
CHANGED109="$(sed -n 's/^EXPECTED_CHANGED="\(.*\)"$/\1/p' "$DEPLOY109")"; NC109=$(wc -w <<<"$CHANGED109")
GA109="$(git -C "$REPO" diff --name-only --diff-filter=A "$B109F" "$P109F" -- "$P" | grep -c .)"; GM109="$(git -C "$REPO" diff --name-only --diff-filter=M "$B109F" "$P109F" -- "$P" | grep -c .)"
check "$NA109|$NC109|$(git -C "$REPO" diff --name-only --diff-filter=DR "$B109F" "$P109F" -- "$P" | grep -c .)|$(tr ' ' '\n' <<<"$CHANGED109" | grep -cxF -- "$CM109")|$(git -C "$REPO" diff --name-only "$B109F" "$P109F" -- "$P/$CM109" | grep -c .)|$(git -C "$REPO" diff --name-only --diff-filter=A "$B109F" "$P109F" -- "$P/migrations" | sed 's#.*/##' | paste -sd, -)|$(tr ' ' '\n' <<<"$ADDED109" | grep -cxF -- "$MIG109P")" \
      "$GA109|$GM109|0|1|1|${MIG109P##*/}|1" \
  "109-infra c the script's lists are Git's delta: $NA109 added, $NC109 changed, none deleted or renamed; COPY_MARK ($CM109) one of the files the release changes; ${MIG109P##*/} the one migration added, in EXPECTED_ADDED"
left109() { local f n=0; for f in $ADDED109; do [ -e "$PD/$f" ] && n=$((n+1)); done; echo "$n"; }   # 5.18.109's added files on disk
installed109() {   # installed109 COMMIT — the files $BV109 → $V109 adds or changes outside tests/ that are NOT installed as COMMIT has them
  local f rel bad=0
  for f in $(git -C "$REPO" diff --name-only --diff-filter=AM "$B109F" "$P109F" -- "$P" | grep -v "^$P/tests/"); do
    rel="${f#$P/}"
    if git -C "$REPO" cat-file -e "$1:$f" 2>/dev/null; then
      [ "$(git -C "$REPO" show "$1:$f" | sha256sum | cut -c1-64)" = "$(sha256sum "$PD/$rel" 2>/dev/null | cut -c1-64)" ] || bad=$((bad+1))
    fi
  done
  echo "$bad"
}

# ── 109-infra d — the --after-only's step pairs, read from the script (S108H 1119–1131): none of 5.18.108's lost. ──
ONP109="QF-ON0:ack QF-ON3:ledger $(grep -oE 'qf_on_one "\$(sub|1)" [A-Z]+-ON[0-9] [a-z-]+ ' "$DEPLOY109" | awk '{print $3 ":" $4}' | grep -v '^QF-ON0:' | sort -u | paste -sd' ' -) $(for p109 in $(sv109 "" VN_STEPS); do printf '%s:%s ' "${p109##*:}" "${p109%%:*}"; done)$(grep -qF -- "$(qtv109 inf109.acon1)" "$DEPLOY109" && echo AC-ON1:agent-cc)"
check "$( [ "$(wc -w <<<"$ONP109")" -ge "$(wc -w <<<"$ONP108")" ] && echo some)|$(for p109 in $ONP108; do grep -qwF -- "$p109" <<<"$ONP109" || echo "lost:$p109"; done | paste -sd, -)" "some|" \
  "109-infra d the --after-only's step pairs read from the script ($(wc -w <<<"$ONP109") pairs): every one of 5.18.108's kept"
onall109() { local p; for p in $ONP109; do printf '%s=%s ' "$p" "$(onst104 "$1" "${p%%:*}" "${p#*:}")"; done | sed 's/ $//'; }
expect109() { local p s out="" e; for p in $ONP109; do e=off; for s in "$@"; do case "$s" in *=*) [ "${p#*:}" = "${s%%=*}" ] && e="${s#*=}" ;; esac; done; out="$out $p=$e"; done; echo "${out# }"; }
L2ON109="$L2ON108"   # steps 1–6 on, the chase in claim mode: production's state, as 108-9 hands it over

# ── The runs (MAP-rehearse §3.1). run109 [--type KEY=ANSWER]… [--ahead WORD] [--notty] [--hold FILE] [--script FILE]
# [--env K=V]… OPTION… — run108's form (S108H 1132–1165) on this release's folders: the script's exit status kept
# ($R109/rc/run-<n>.rc — PASSED and PASSED — 093 NOT WHOLE 0, FAILED or NO-GO 1, NOT YET 3, an option error 64), the run's
# state before it (backups, state files, LK key, read by quiet109), RH106_TOUCH set (stamp_copy's touch on the clock, and
# the touch hooks), GUARD_SECONDS=3, DNB_RECORDS the chain's records (5.18.109 reads PREV_STATE in $RECS/dnb-5.18.108),
# DNB_SALES_LOG_DIR and — new — DNB_REPAIR_LOG_DIR in the sandbox (repair-093.sh's default is under /root).
# Every answer is TYPED BY PROMPT: the attestation drains type-ahead from /dev/tty for 0.2 s before it asks (fw_tag; MAP-
# rehearse §1 fact 4), so run108's answer written at the start would be drained. The typist (typist109.py, below) reads the
# run's own stream and writes each ANSWER only once its KEY — a registered text — has appeared there after the previous
# one. It runs BESIDE the run, never inside its pipeline: it writes into a FIFO the pseudo-terminal's input reads, and the
# moment the run ends run109 marks it done and stops it — so a run that ends before a prompt (a stage-A NO-GO, a declined
# attestation, a B1 refusal) never waits for a key. Every key a run did not reach is written to that run's own file
# $R109/rc/run-<n>.unanswered (empty when every key was answered; the case asserts it); only a key the typist waited 300 s
# for while the run was still alive is a wait failure (wait104.fail), and then the FIFO is closed, so the script reads end
# of input. --ahead WORD is written the moment the stage-A GO line is in the stream (the type-ahead case, N10c). --notty runs
# under setsid with stdin /dev/null and no controlling terminal: /dev/tty cannot be opened (N10d). The stream file is
# always set (R109_STREAM, or the run's own under logs/). Every run keeps A13's four lines and its verdict, and R18's lines
# (design §B.10: for reading only — no case is re-run; a locks=dropped is a FAIL of its case). ──
TYPIST109="$H109/typist109.py"
cat > "$TYPIST109" <<'PY'
# typist109.py STREAM HOLD AHEAD GOKEY FAILFILE LABEL DONE UNANSWERED [KEY=ANSWER]… — writes each ANSWER (and a newline) to
# stdout (the FIFO the pseudo-terminal's input reads) only once KEY has appeared in STREAM after the previous key; HOLD (a
# file, or -) delays the last answer until it exists; AHEAD (a word, or -) is written as soon as GOKEY appears, before any
# key. DONE is the file run109 makes the moment the run has ended: the typist then stops waiting at once and writes nothing
# more. Whatever it ends by — every answer written, DONE, SIGTERM, a wait over 300 s — it writes UNANSWERED: one line for
# each answer not written ("ahead", "hold" or "key<n>=<KEY>"), nothing when all were. A wait over 300 s is a wait failure
# (FAILFILE) only while DONE does not exist — the run was still alive when its prompt did not come. A KEY is split from its
# ANSWER at the last "=" (no answer holds one).
import os, signal, sys, time
st, hold, ahead, gokey, failf, label, done, unans = sys.argv[1:9]
pairs = [a.rsplit('=', 1) for a in sys.argv[9:]]
out = sys.stdout.buffer
pos = 0
said = {'ahead': ahead == '-', 'hold': True, 'keys': 0}
def finish(code):
    left = []
    if not said['ahead']:
        left.append('ahead')
    if hold != '-' and not said['hold']:
        left.append('hold')
    for n in range(said['keys'], len(pairs)):
        left.append('key%d=%s' % (n + 1, pairs[n][0] if len(pairs[n]) == 2 else '?'))
    try:
        with open(unans, 'w') as f:
            f.write(''.join(x + '\n' for x in left))
    except OSError:
        pass
    sys.exit(code)
signal.signal(signal.SIGTERM, lambda s, f: finish(0))
def stream():
    try:
        with open(st, 'rb') as f:
            return f.read().decode('utf-8', 'replace')
    except OSError:
        return ''
def wait(test, step):
    t0 = time.time()
    while time.time() - t0 < 300.0:
        if os.path.exists(done):
            return 'done'
        if test():
            return 'yes'
        time.sleep(step)
    return 'done' if os.path.exists(done) else 'timeout'
def seen(key):
    def f():
        global pos
        i = stream().find(key, pos)
        if i >= 0:
            pos = i + len(key)
            return True
        return False
    return f
def fail(why, r):
    if r == 'timeout':
        with open(failf, 'a') as f:
            f.write('typist109:%s:%s\n' % (label, why))
    finish(0)
def say(word):
    try:
        out.write((word + '\n').encode('utf-8'))
        out.flush()
    except (BrokenPipeError, OSError):
        finish(0)
if any(len(p) != 2 or not p[0] for p in pairs):
    with open(failf, 'a') as f:
        f.write('typist109:%s:pairs\n' % label)
    finish(0)
if ahead != '-':
    r = wait(seen(gokey), 0.01)
    if r != 'yes':
        fail('ahead', r)
    say(ahead); said['ahead'] = True
for n, (k, a) in enumerate(pairs):
    r = wait(seen(k), 0.05)
    if r != 'yes':
        fail('key%d' % (n + 1), r)
    if hold != '-' and n == len(pairs) - 1:
        said['hold'] = False
        r = wait(lambda: os.path.exists(hold), 0.05)
        if r != 'yes':
            fail('hold', r)
        said['hold'] = True
    say(a); said['keys'] = n + 1
time.sleep(1.0)
finish(0)
PY
chmod 644 "$TYPIST109"
keysum109() { if [ -e "$LKF109" ]; then sha256sum < "$LKF109" | cut -c1-16; else echo nokey; fi; }
backups109() { ls -d "$OUT109"/backup-* 2>/dev/null | wc -l | tr -d ' '; }
states109() { ls -1 "$OUT109/state-$V109.env"* "$OUT109"/rollback-state-* 2>/dev/null | wc -l | tr -d ' '; }
run109() {
  local types=() ahead="-" notty="" script="$DEPLOY109" extra=() hold="-" n tag o cmd e0 c0 st fifo typ i
  while :; do case "${1:-}" in
    --type) types+=("$2"); shift 2 ;; --ahead) ahead="$2"; shift 2 ;; --notty) notty=1; shift ;;
    --hold) hold="$2"; shift 2 ;; --script) script="$2"; shift 2 ;; --env) extra+=("$2"); shift 2 ;; *) break ;; esac; done
  : > "$SB/docker.log"; : > "$U99/requests.log"; : > "$U99/limits.log"
  n=$(( $(cat "$SB/runs" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$SB/runs"; tag="$(printf '%03d' "$n")"; echo "$tag" > "$R109/rc/last"
  printf '%s|%s|%s\n' "$(backups109)" "$(states109)" "$(keysum109)" > "$R109/rc/run-$tag.pre"
  date -u +%s > "$R109/rc/run-$tag.t0"
  vt_host > "$R109/vault/run-$tag.before"; : > "$R109/exec/run-$tag.rec"; : > "$R109/scan/run-$tag.hits"; : > "$R109/tok/run-$tag.tok"; e0="$(evo_calls)"; c0="$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)"
  st="${R109_STREAM:-$R109/logs/stream-run-$tag.txt}"; : > "$st"; printf '%s\n' "$st" > "$R109/rc/run-$tag.stream"
  cmd="$(printf '%q ' env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT109" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 DN_DATA_DIR="$DATA" \
         DNB_SALES_LOG_DIR="$SALES104" DNB_REPAIR_LOG_DIR="$OUT109" DNB_REPORT_DIR="$REPORT104" RH106_TOUCH=1 \
         FAKE_EXEC_LOG="$R109/exec/run-$tag.rec" FAKE_TMP_SCAN="$SCAN96" FAKE_TMP_HITS="$R109/scan/run-$tag.hits" FAKE_TOK_HITS="$R109/tok/run-$tag.tok" \
         ${extra[@]+"${extra[@]}"} bash "$script" --plugin-base "$PLUGIN_BASE" "$@")"
  if [ -n "$notty" ]; then
    o="$(setsid -w bash -c "$cmd" < /dev/null 2>&1 | tee "$st" | tr -d '\r'; echo "${PIPESTATUS[0]}" > "$R109/rc/run-$tag.rc")"; : > "$R109/rc/run-$tag.unanswered"
  else
    # the typist BESIDE the run (round 1's typist sat in the run's pipeline, so a run that ended before its prompt still
    # waited 300 s a key for it): it writes into a FIFO that script(1) reads as the pseudo-terminal's input; once the
    # pipeline has returned, the done mark stops it at once, and SIGTERM after a second at most
    fifo="$R109/rc/run-$tag.fifo"; rm -f "$fifo" "$R109/rc/run-$tag.done" "$R109/rc/run-$tag.unanswered"; mkfifo -m 600 "$fifo"
    python3 -I "$TYPIST109" "$st" "$hold" "$ahead" "$(qtv109 inf109.goev)" "$R104/wait104.fail" "run109-$tag" "$R109/rc/run-$tag.done" "$R109/rc/run-$tag.unanswered" \
      ${types[@]+"${types[@]}"} > "$fifo" 2>/dev/null &
    typ=$!
    o="$(SHELL=/bin/bash script -qec "$cmd" /dev/null < "$fifo" 2>&1 | tee "$st" | tr -d '\r'; echo "${PIPESTATUS[0]}" > "$R109/rc/run-$tag.rc")"
    : > "$R109/rc/run-$tag.done"
    for i in 1 2 3 4 5 6 7 8 9 10; do kill -0 "$typ" 2>/dev/null || break; sleep 0.1; done
    kill -TERM "$typ" 2>/dev/null; wait "$typ" 2>/dev/null; rm -f "$fifo"
    [ -f "$R109/rc/run-$tag.unanswered" ] || echo "typist:none" > "$R109/rc/run-$tag.unanswered"
  fi
  date -u +%s > "$R109/rc/run-$tag.t1"
  echo "$(( $(evo_calls) - e0 )) $( [ "$(n103 "$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)")" -gt "$(n103 "$c0")" ] && echo cron || echo nocron)" > "$R109/evo/run-$tag.n"
  vt_host > "$R109/vault/run-$tag.after"; cp "$U99/requests.log" "$R109/ucrm/run-$tag.req"; cp "$U99/limits.log" "$R109/ucrm/run-$tag.lim"
  case "$o" in *"$(qtv109 inf109.unkopt)"*) echo "run109-$n" >> "$SB/bad-runs" ;; esac
  if [ -n "${R109_MUTANT_OUT:-}" ]; then printf '%s\n' "$o" > "$R109/mutants/run-$tag.txt"; else printf '%s\n' "$o" > "$R109/run-$tag.txt"; fi
  a13keep109 "run-$tag" "$o" >/dev/null; r18keep109 "run-$tag" "$o" >/dev/null
  # H14 (.noowner109, MAP-seed's) is armed for one whole run and spent when that run ends
  if [ -e "$SB/.noowner109" ]; then rm -f "$SB/.noowner109"; echo "run-$tag" >> "$SB/noowner109.spent"; fi
  [ -z "${REHEARSE_KEEP:-}" ] || printf '%s\n' "$o" > "$REHEARSE_KEEP/run109-$tag-$(basename "$script" .sh)$(printf '%s' "$*" | tr -c 'A-Za-z0-9-' '_').txt"
  printf '%s' "$o"
}
run109c() { run109 --env "LD_PRELOAD=$CLKPRE104" --env "RH104_CLOCK_FILE=$CLKF104" "$@"; }   # under the rehearsal's clock
# run_line109c WORD LINE — a command line exactly as a summary printed it, under the clock, WORD written at the start (the
# owner's tools read their one word with no drain); its exit status kept as run109's (S108H 1167–1185, carried, with
# DNB_REPAIR_LOG_DIR). FW_WORDING_CMD is never run with the header's git pull: fwline109 gives the line to run.
run_line109c() {
  local n tag o cmd e0 c0
  : > "$SB/docker.log"; : > "$U99/requests.log"; : > "$U99/limits.log"
  n=$(( $(cat "$SB/runs" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$SB/runs"; tag="$(printf '%03d' "$n")"; echo "$tag" > "$R109/rc/last"
  printf '%s|%s|%s\n' "$(backups109)" "$(states109)" "$(keysum109)" > "$R109/rc/run-$tag.pre"
  date -u +%s > "$R109/rc/run-$tag.t0"
  vt_host > "$R109/vault/run-$tag.before"; : > "$R109/exec/run-$tag.rec"; : > "$R109/scan/run-$tag.hits"; : > "$R109/tok/run-$tag.tok"; e0="$(evo_calls)"; c0="$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)"
  cmd="$(printf '%q ' env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT109" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 DN_DATA_DIR="$DATA" PLUGIN_BASE="$PLUGIN_BASE" \
         DNB_SALES_LOG_DIR="$SALES104" DNB_REPAIR_LOG_DIR="$OUT109" DNB_REPORT_DIR="$REPORT104" LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" RH106_TOUCH=1 \
         FAKE_EXEC_LOG="$R109/exec/run-$tag.rec" FAKE_TMP_SCAN="$SCAN96" FAKE_TMP_HITS="$R109/scan/run-$tag.hits" FAKE_TOK_HITS="$R109/tok/run-$tag.tok" bash -c "$2")"
  o="$(printf '%s\n' "$1" | SHELL=/bin/bash script -qec "$cmd" /dev/null 2>&1 | tr -d '\r'; echo "${PIPESTATUS[1]}" > "$R109/rc/run-$tag.rc")"
  date -u +%s > "$R109/rc/run-$tag.t1"
  echo "$(( $(evo_calls) - e0 )) $( [ "$(n103 "$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)")" -gt "$(n103 "$c0")" ] && echo cron || echo nocron)" > "$R109/evo/run-$tag.n"
  vt_host > "$R109/vault/run-$tag.after"; cp "$U99/requests.log" "$R109/ucrm/run-$tag.req"; cp "$U99/limits.log" "$R109/ucrm/run-$tag.lim"
  case "$o" in *"$(qtv109 inf109.unkopt)"*) echo "run109-$n" >> "$SB/bad-runs" ;; esac
  printf '%s\n' "$o" > "$R109/run-$tag.txt"
  a13keep109 "run-$tag" "$o" >/dev/null; r18keep109 "run-$tag" "$o" >/dev/null
  printf '%s' "$o"
}
# fwline109 LINE — FW_WORDING_CMD as printed, made runnable here: the printed line must equal cmd109 FW_WORDING_CMD, and
# " && git pull origin <BRANCH>" is taken out, asserted exactly once (S108H 4484–4486's rule: never the header's git pull);
# what it prints is the rest. Any other line: the harness's own fault (anchor-missing) and a marker that runs nothing.
fwline109() {
  local want pull; want="$(cmd109 FW_WORDING_CMD)"; pull=" && git pull origin $BRANCH109"
  if [ -n "$1" ] && [ "$1" = "$want" ] && [ "$(grep -oF -- "$pull" <<<"$1" | grep -c .)" = 1 ]; then printf '%s' "${1/"$pull"/}"
  else echo "fwline109:${1:0:40}" >> "$SB/anchor-missing"; printf 'false # <fwline109 refused>'; fi
}
last109() { cat "$R109/rc/last" 2>/dev/null || echo none; }
rc109() { cat "$R109/rc/run-$(last109).rc" 2>/dev/null || echo none; }
secs109() { local t="$(last109)"; echo $(( $(cat "$R109/rc/run-$t.t1" 2>/dev/null || echo 0) - $(cat "$R109/rc/run-$t.t0" 2>/dev/null || echo 0) )); }
stream109() { cat "$(cat "$R109/rc/run-${1:-$(last109)}.stream" 2>/dev/null)" 2>/dev/null; }   # stream109 [TAG] — the run's own stream, as the typist read it
unans109() { local f="$R109/rc/run-${1:-$(last109)}.unanswered"; [ -f "$f" ] || { echo unread; return 0; }; tr '\n' ',' < "$f" | sed 's/,$//; s/^$/none/'; }   # unans109 [TAG] — the answers a run did not reach: none, or ahead,hold,key<n>=…
fresh109() {   # the run folder as a new run finds it: the state files, the key files and the row digests kept; every log and sheet moved aside
  find "$OUT109" -mindepth 1 -maxdepth 1 -name '*.log' -exec mv -t "$R109/logs/" {} + 2>/dev/null
  find "$OUT109" -mindepth 1 -maxdepth 1 -name 'cash-*.txt' -exec mv -t "$R109/sheets/" {} + 2>/dev/null
  find "$OUT109" -mindepth 1 -maxdepth 1 ! -name "state-$V109.env*" ! -name 'rollback-state-*' ! -name 'ql-key-*' ! -name 'cih-rows-*' ! -name "lk-key-$V109" ! -name 'repair-093.lock' -exec rm -rf {} +; base_log; }
tidy109() {   # tidy109 CASE — a deploy's backup, state files and LK key moved into the case's own folder, so the next deploy is a first deploy again
  local d="$R109/case/$(tag106 "$1")"; mkdir -p "$d"
  find "$OUT109" -mindepth 1 -maxdepth 1 \( -name 'backup-*' -o -name "state-$V109.env*" -o -name 'rollback-state-*' -o -name "lk-key-$V109" -o -name 'cih-rows-*' \) -exec mv -t "$d/" {} + 2>/dev/null; :
}
went109() { echo "$(has "$1" "$(qtv109 inf109.goev)")$(has "$1" "$(qtv109 inf109.typedeploy)")"; }   # the run reached DEPLOY's question
tagged109() { echo "$(has "$1" "$(qtv109 tag109.prompt)")"; }                                          # the run reached the attestation's question
quiet109() {   # quiet109 — what the latest run changed: LIVE|backups added|state files added|samekey or keymoved|the data's digest
  local p; p="$(cat "$R109/rc/run-$(last109).pre" 2>/dev/null)"
  echo "$(live)|$(( $(backups109) - $(n103 "$(cut -d'|' -f1 <<<"$p")") ))|$(( $(states109) - $(n103 "$(cut -d'|' -f2 <<<"$p")") ))|$( [ -n "$p" ] && [ "$(keysum109)" = "$(cut -d'|' -f3 <<<"$p")" ] && echo samekey || echo keymoved)|$(data94)"
}
nogo109() {   # nogo109 LABEL EXPECTED-TEXT OUTPUT DATA-DIGEST LIVE — refused at stage A with that text, "Nothing was changed", exit 1, never a question; nothing changed
  check "$(has "$3" "$2")$(has "$3" "$(qtv109 inf109.nochg)")$(went109 "$3")$(tagged109 "$3")|$(rc109)|$(quiet109)" "yesyesnonono|1|$5|0|0|samekey|$4" "$1"
}
nogo109b() {   # nogo109b LABEL EXPECTED-TEXT OUTPUT — a B1 refusal (NS-B1, EVU-B1): the attestation answered, DEPLOY typed, then that text
               # with "Nothing was copied" and "Nothing further was done", exit 1; the baseline still serving, no file of the release on
               # disk, no copy time recorded; of backups only the one stage A made at GO (before the question), none after it
  check "$(has "$3" "$2")$(has "$3" "$(qtv109 inf109.nocopy)")$(has "$3" "$(qtv109 p4.further)")$(went109 "$3")$(tagged109 "$3")|$(rc109)|$(live)|$(installed109 "$B109F")|$(cut -d'|' -f2 <<<"$(quiet109)")|$(grep -c '^COPY_AT=' "$STATE109" 2>/dev/null)" \
        "yesyesyesyesyesyes|1|$B109|0|1|0" "$1"
}
checkgo109() { echo "$(has "$1" "  $V109$(qtv109 inf109.checkgo)")$(has "$1" "$(unq109 inf109.will)")$(went109 "$1")$(tagged109 "$1")$(fails "$1")|$(cut -d'|' -f2-4 <<<"$(quiet109)")|$(rc109)"; }   # GO: yesyesnonono0|0|0|samekey|0
unq109() { local t; t="$(qtv109 "$1")" || { printf '<unq109 %s unregistered>' "$1"; return 1; }; sed 's/\\"/"/g' <<<"$t"; }   # unq109 KEY — a registered text whose \" the script's echo prints as "
sget109() { sed -n "s/^$2=//p" "$1" 2>/dev/null | tail -1; }                   # sget109 FILE KEY — the last value a state file records for KEY (the last line wins)
# decided (F17, MAP-seed open question 5, read from the script's own text, never assumed): lk_rows_judge (I109:8847–8877)
# compares the whole _schema_checks set across the copy — the same set is ok ("every _schema_checks row unchanged"), the
# set plus exactly 093:6/6 is ok where MG-G1 read 093 absent, anything else is `bad` (a FAIL, never bad093). A 093 PARTIAL
# that writes NO _schema_checks row (rh109-seed p093trg) therefore leaves LK-CA2 ok — it counts neither as a FAIL nor as
# bad093 — and the run's verdict is MG-CA1's and MG-CA2's (bad093): PASSED — 093 NOT WHOLE, exit 0, keyed as MG093_WHY
# says. H12's stray table (stray093) makes the self-check count its name, so the row reads 6/6: LK-CA2 "but one added".
verd109() {   # verd109 OUTPUT — the run's verdict as read: PASSED, PASSED093 (PASSED — 093 NOT WHOLE), FAILED:<n>, NOTYET, or none
  local m n v="${V109//./\\.}"
  for m in "$MW_DEP109" "$MW_RB109" "$MW_AFTER109"; do grep -qxF -- "  $V109 ($m$(qtv109 inf109.passed)" <<<"$1" && { echo PASSED; return 0; }; done
  [ -z "$(p093n109 "$1")" ] || { echo PASSED093; return 0; }
  n="$(grep -oE "^  $v \(($MW_DEP109|$MW_RB109|$MW_AFTER109)\): [0-9]+$(qtv109 inf109.failedw)" <<<"$1" | head -1 | grep -oE "[0-9]+$(qtv109 inf109.failedw)\$" | grep -oE '^[0-9]+')"
  if [ -n "$n" ]; then echo "FAILED:$n"
  elif grep -qF -- "  $V109$(qtv109 inf109.notyet)" <<<"$1"; then echo NOTYET
  else echo none; fi
}
p093n109() {   # p093n109 OUTPUT — the count the NOT WHOLE verdict line names (PASSED — 093 NOT WHOLE, deploy or --after-only), or nothing
  python3 -I -c 'import sys
o, v, ms, a, b = sys.argv[1:6]
for m in ms.split(","):
    pre = "  %s (%s%s" % (v, m, a)
    for l in o.split("\n"):
        if l.startswith(pre) and l.endswith(b) and l[len(pre):len(l) - len(b)].isdigit():
            print(l[len(pre):len(l) - len(b)])
            sys.exit(0)' "$1" "$V109" "$MW_DEP109,$MW_AFTER109" "$(qtv109 v109.p093a)" "$(qtv109 v109.p093b)" 2>/dev/null
}
why109() {   # why109 OUTPUT — the keyed closing line's form (MAP-rehearse §3.5 1; the script's MG093_WHY): B, U, R, W, other or none —
             # read from the first line holding "DO NOT ROLL BACK FOR THIS — nothing reads 093; ": the NOT WHOLE closing line, NOT
             # YET's 093 line or FAILED's 093 clause, whichever the run printed
  local d w; d="$(qtv109 v109.dnrb)"; w="$(grep -F -- "${d#  }" <<<"$1" | head -1)"
  [ -n "$w" ] || { echo none; return 0; }
  if grep -qF -- "$(qtv109 mg9.whyb)" <<<"$w"; then echo B; elif grep -qF -- "$(qtv109 mg9.whyu)" <<<"$w"; then echo U
  elif grep -qF -- "$(qtv109 mg9.whyr)" <<<"$w"; then echo R
  elif grep -qF -- "$(sed -nE 's/^MG093_WHY="(.*)"$/\1/p' <<<"$(qtv109 mg9.whyw)")" <<<"$w"; then echo W; else echo other; fi
}
dfail109() { [ "$(n103 "$(fails "$1")")" -gt 0 ] && echo some || echo none; }
# dep109 [WORD] — a plain deploy under the clock, the attestation answered WORD (NOTAGGED by default) at its prompt and DEPLOY at
# its own (S1 when PASSED); DEP109 its output, DEPT109 its tag, DEPRC109 its exit status
dep109() { fresh109; DEP109="$(run109c --type "$(qtv109 tag109.prompt)=${1:-NOTAGGED}" --type "$(qtv109 inf109.typedeploy)=DEPLOY")"; DEPT109="$(last109)"; DEPRC109="$(rc109)"; }
aft109() {   # aft109 LABEL VERDICT [STEP=STATE…] — 5.18.109's --after-only under the clock (S108H's aft108, one release on): PASSED (exit 0,
             # no FAIL), PASSED093 (exit 0, no FAIL of FAIL's class — 093's are bad093's, counted apart — and the NOT WHOLE line), NOTYET
             # (exit 3, the NOT YET line, no PASSED), FAILED (exit 1, a FAIL); each pair as named, the rest OFF; Evolution not called.
             # The caller runs master106 first unless its case is "before any pass". AFT109 its output, AFTT109 its tag, AFTRC109 its
             # exit status; the closing line's form is the case's (why109)
  local lab="$1" want="$2" e0 f v got exp; shift 2; idle104; e0="$(evo_calls)"
  fresh109; AFT109="$(run109c --after-only)"; AFTT109="$(last109)"; AFTRC109="$(rc109)"
  f="$(fails "$AFT109")"; v="$(verd109 "$AFT109")"
  case "$want" in
    PASSED) got="$f|$v|$AFTRC109"; exp="0|PASSED|0" ;;
    PASSED093) got="$( [ "$(n103 "$f")" -gt 0 ] && echo some || echo none)|$v|$AFTRC109"; exp="some|PASSED093|0" ;;
    NOTYET) got="$v|$AFTRC109"; exp="NOTYET|3" ;;
    FAILED) got="$( [ "$(n103 "$f")" -gt 0 ] && echo some || echo none)|${v%%:*}|$AFTRC109"; exp="some|FAILED|1" ;;
    *) got="verdict:$want"; exp="PASSED|PASSED093|NOTYET|FAILED" ;;
  esac
  check "$got|$(q105 stcmp "$(onall109 "$AFT109")" "$(expect109 "$@")")|$(( $(evo_calls) - e0 ))" "$exp|same|0" \
    "$lab $V109's --after-only under the clock ($(kday104 "$(fnow104)")): $want (exit status $AFTRC109) — each pair as the step stands$( [ $# -gt 0 ] && echo " ($*)"), the rest OFF — Evolution not called"
}
rbcopy109() { grep -l '^RB_COPY_AT=[0-9]' "$OUT109"/rollback-state-*.env 2>/dev/null | wc -l | tr -d ' '; }
rbset109() { ls -1 "$OUT109"/rollback-state-*.env 2>/dev/null | wc -l | tr -d ' '; }
rbx109() {   # rbx109 LABEL — back to 5.18.108 after a deploy of 5.18.109: ROLLBACK typed at its prompt, under the clock (S108H's rbx108):
             # PASSED, exit 0, $B109 serving, every file 5.18.109 changes $BV109's again, every ladder key and every key of the
             # script's $X list as before it (dgr109 at both ends), its record written; rb_pre109 read before the question, LK-RB1
             # every key as before it, NO restore line (RD39); then qcheck106. RBX109_OUT, RBX109_T, RBX109_REC
  local o k0 k1 d0 d1 r0
  k0="$(dgr109)"; r0="$(ls -1 "$OUT109"/rollback-state-*.env 2>/dev/null)"
  fresh109; o="$(run109c --type "$(qtv109 inf109.typerb)=ROLLBACK" --rollback)"; RBX109_OUT="$o"; RBX109_T="$(last109)"
  RBX109_REC="$(ls -1 "$OUT109"/rollback-state-*.env 2>/dev/null | grep -vxF -f <(printf '%s\n' "$r0") | tail -1)"; RBX109_REC="${RBX109_REC:-none}"
  k1="$(dgr109)"; d0="${k0%%:*}"; d1="${k1%%:*}"
  check "$(fails "$o")$(has "$o" "  $V109 ($MW_RB109$(qtv109 inf109.passed)")|$(rc109)|$(live)|$(installed109 "$B109F")|$( [ "$d1" = "$d0" ] && echo kept)|${#d0}:${k0#*:}|${#d1}:${k1#*:}|$( [ "$RBX109_REC" != none ] && echo record)" \
        "0yes|0|$B109|0|kept|16:-:k|16:-:k|record" "$1 the rollback, ROLLBACK typed at its prompt, under the clock: PASSED (exit 0) — $B109 serving, every file $V109 changes $BV109's again, every ladder key and every key of the script's LK list as before it (one lk reading at each end, its digest 16 characters and no place unread; its control, an undecodable stand-in for kyc_config.json, read unread=k), its record written"
  check "$(has "$o" "$(qtv109 inf109.rbhdr)")|$(has "$o" "$(qtv109 inf109.okp)$(qtv109 inf109.lkrb1ok)")|$(grep -ciE 'qf-wording-restore|QF_RESTORE_CMD|INTERIM SENTENCE AFTER THE ROLLBACK' <<<"$o")" "yes|yes|0" \
    "$1' rb_pre109 read the ladder, the five switches and the tax texts before ROLLBACK; LK-RB1 every ladder key, in every place, as before it; no restore line (RD39)"
  qcheck106 "$1''"
}
rbno109() {   # rbno109 [ANSWER] [--env K=V] — a --rollback under the clock answered ANSWER (no by default) at its prompt: not confirmed, nothing changed;
              # RBNO109 its output; asserted by the caller with rbq109
  local a=no; [ "${1:-}" = "" ] || { case "$1" in --*) ;; *) a="$1"; shift ;; esac; }
  D94R_109="$(data94)"; RBC0_109="$(rbcopy109)"; RKS0_109="$(keysum109)"; RST0_109="$(sha256sum < "$STATE109" 2>/dev/null | cut -c1-16)"
  fresh109; RBNO109="$(run109c --type "$(qtv109 inf109.typerb)=$a" "$@" --rollback)"
}
rbq109() {   # rbq109 LABEL — the latest rbno109 not confirmed, nothing changed: $P109 serving, the data folder's digest as before, no record with a copy time
  check "$(has "$RBNO109" "$(qtv109 inf109.stopp)$(qtv109 inf109.notconfw)")$(has "$RBNO109" "$(qtv109 inf109.nochg)")|$(rc109)|$(live)|$(data94)|$(rbcopy109)|$(keysum109)|$(sha256sum < "$STATE109" 2>/dev/null | cut -c1-16)" \
        "yesyes|1|$P109|$D94R_109|$RBC0_109|$RKS0_109|$RST0_109" "$1 not confirmed: 'Nothing was changed', exit 1, $P109 serving, the data folder's digest as before, the LK key file and the deploy's state file unchanged, no new rollback record with a copy time"
}
# The held runs (S108H 1267–1288; MAP-seed §5 1271–1284): the script waits at a question while an ACTION runs — every key a
# registered text. hold109 starts the ACTION once KEY is in the run's stream (1 s later at ME-CA1's poll line) and lets the
# typist write the LAST answer only once the ACTION has ended; every earlier answer is typed at its own prompt. Like the
# typist, the watcher stops the moment the run ends: a run that ends before KEY leaves HOLDRC109 "ended" (the action never
# ran) and is no wait failure; only KEY not seen in 300 s while the run was alive is (wait104.fail, HOLDRC109 "noline"). So a hold at
# "Type DEPLOY" acts after the attestation's answer was typed (csb1run109, v1run109); rbhold109 holds at "Type ROLLBACK";
# pollrun109 at ME-CA1's poll line in --after-only.
hold109() {   # hold109 LABEL KEY [--type K=A]… [--ahead W] [--script S] [--opt OPTION] -- ACTION… — HOLDOUT109, HOLDRC109 (ACTION's), HOLDSAW109
  local lab="$1" key="$2" scr="$DEPLOY109" opt="" st hf op t pass=(); shift 2
  while :; do case "${1:-}" in --type) pass+=(--type "$2"); shift 2 ;; --ahead) pass+=(--ahead "$2"); shift 2 ;; --script) scr="$2"; shift 2 ;; --opt) opt="$2"; shift 2 ;; --) shift; break ;; *) break ;; esac; done
  t="$(tag106 "$lab")"; st="$R109/logs/stream-$t.txt"; hf="$R109/logs/hold-$t"; rm -f "$hf" "$R109/logs/act-$t.rc" "$R109/logs/saw-$t" "$R109/logs/done-$t"; : > "$st"
  ( i=0; while ! grep -qF -- "$key" "$st" 2>/dev/null && [ ! -e "$R109/logs/done-$t" ] && [ "$i" -lt 6000 ]; do sleep 0.05; i=$((i+1)); done
    if grep -qF -- "$key" "$st" 2>/dev/null; then : > "$R109/logs/saw-$t"; [ "$key" != "$(qtv109 inf109.mewait)" ] || sleep 1
      "$@" > "$R109/logs/act-$t.txt" 2>&1; echo "$?" > "$R109/logs/act-$t.rc"
    elif [ -e "$R109/logs/done-$t" ]; then echo ended > "$R109/logs/act-$t.rc"
    else echo "hold109:$lab:noline" >> "$R104/wait104.fail"; echo noline > "$R109/logs/act-$t.rc"; fi
    : > "$hf" ) & op=$!
  fresh109
  if [ -n "$opt" ]; then HOLDOUT109="$(R109_STREAM="$st" run109c ${pass[@]+"${pass[@]}"} --hold "$hf" --script "$scr" "$opt")"
  else HOLDOUT109="$(R109_STREAM="$st" run109c ${pass[@]+"${pass[@]}"} --hold "$hf" --script "$scr")"; fi
  : > "$R109/logs/done-$t"; wait "$op" 2>/dev/null
  HOLDRC109="$(cat "$R109/logs/act-$t.rc" 2>/dev/null)"; HOLDSAW109="$( [ -e "$R109/logs/saw-$t" ] && echo yes || echo no)"
}
csb1run109() { local lab="$1" scr="$2"; shift 2; [ "${1:-}" = -- ] && shift   # csb1run109 LABEL SCRIPT -- ACTION… — NOTAGGED at its prompt, the hold at Type DEPLOY
  hold109 "$lab" "$(qtv109 inf109.typedeploy)" --type "$(qtv109 tag109.prompt)=NOTAGGED" --type "$(qtv109 inf109.typedeploy)=DEPLOY" --script "$scr" -- "$@"; }
rbhold109() { local lab="$1" ans="$2"; shift 2; [ "${1:-}" = -- ] && shift   # rbhold109 LABEL ANSWER -- ACTION…
  hold109 "$lab" "$(qtv109 inf109.typerb)" --type "$(qtv109 inf109.typerb)=$ans" --opt --rollback -- "$@"; }
pollrun109() { local lab="$1" scr="$2"; shift 2; [ "${1:-}" = -- ] && shift   # pollrun109 LABEL SCRIPT -- ACTION…
  hold109 "$lab" "$(qtv109 inf109.mewait)" --script "$scr" --opt --after-only -- "$@"; }
v1run109() {   # v1run109 LABEL [SCRIPT] [--redeploy] [--also ACTION-WORD] — .redirect109 armed at the DEPLOY hold (after the attestation),
               # then V1 FAIL, ROLLING BACK, RB109's LK-RB1 against the deploy's LK-B1, the stop naming $B109, exit 1, H9′ spent, $B109
               # serving, NO restore line (RD39); then qcheck106. The cases' own forms (N17b with .noboot109, N17c with .rbfail109) arm
               # beside it through --also. V1RD109 its output, V1RDT109 its tag
  local lab="$1" scr="" opt="" act=(arm109); shift
  while [ $# -gt 0 ]; do case "$1" in --redeploy) opt=--redeploy ;; --also) act=(arm109also "$2"); shift ;; *) scr="$1" ;; esac; shift; done
  local tp=(--type "$(qtv109 tag109.prompt)=NOTAGGED" --type "$(qtv109 inf109.typedeploy)=DEPLOY")
  if [ -n "$scr" ]; then R109_MUTANT_OUT=1 hold109 "$lab" "$(qtv109 inf109.typedeploy)" "${tp[@]}" --script "$scr" ${opt:+--opt "$opt"} -- "${act[@]}"
  else hold109 "$lab" "$(qtv109 inf109.typedeploy)" "${tp[@]}" ${opt:+--opt "$opt"} -- "${act[@]}"; fi
  V1RD109="$HOLDOUT109"; V1RDT109="$(last109)"
  check "$HOLDSAW109|$HOLDRC109|$(has "$V1RD109" "$(qtv109 inf109.failp)$(qtv109 inf109.v1fail)")|$(has "$V1RD109" "$(qtv109 inf109.rollhd)$BV109$(qtv109 inf109.rolltail)")|$(has "$V1RD109" "$(qtv109 inf109.okp)$(qtv109 inf109.lkrb1ok)$(qtv109 inf109.lkrb1v1)")|$(has "$V1RD109" "$(qtv109 inf109.stopp)$(qtv109 inf109.v1stop)$B109$(qtv109 inf109.v1stop2)$BV109")|$(rc109)|$(live)|$(grep -ciE 'qf-wording-restore|QF_RESTORE_CMD' <<<"$V1RD109")" \
        "yes|0|yes|yes|yes|yes|1|$B109|0" \
    "$lab V1 through H9′ (armed at the DEPLOY hold, after NOTAGGED): the sign-in page fails V1 after the copy — V1 FAIL, ROLLING BACK with every switch kept (K, Q and W.1 as found, $BV109's own; Part QF, E, V and U read off stage A to the copy), LK-RB1 against the deploy's LK-B1, the stop naming $B109; exit 1, $B109 serving; no restore line (RD39)"
  qcheck106 "$lab q"   # V1's automatic rollback copied (RB_COPY_AT): the --check A14 asks for before any later deploy-mode run
}
arm109also() { arm109; case "${1:-}" in noboot) nb109 on ;; rbfail) armrb109 ;; *) echo "arm109also:${1:-}" >> "$SB/anchor-missing" ;; esac; }
# A13's and R18's lines (S108H 1289–1316, carried): kept by run, a case may keep them again under its own name. FOR READING ONLY.
a13keep109() {
  local f l n v w
  l="$(grep -F -A3 -- "$(qtv109 inf109.a13line)" <<<"$2" | head -4)"
  [ -n "$l" ] || { echo none; return 0; }
  n="$(grep -c . <<<"$l")"
  if grep -qF -- "$(qtv109 inf109.okp)$(qtv109 inf109.a13ok)" <<<"$2"; then v=ok; elif grep -qF -- "$(qtv109 inf109.a13no)" <<<"$2"; then v=nogo; else v=none; fi
  if grep -qF -- "$(qtv109 inf109.locksdrop)" <<<"$l"; then w=dropped; elif [ "$n" != 4 ]; then w=partial; elif [ "$v" = ok ]; then w=held; else w=stopped; fi
  f="$R109/a13/$(tag106 "$1")"
  { printf '%s\n' "$l"; echo "verdict=$v"; [ "$v" != nogo ] || grep -F -- "$(qtv109 inf109.a13no)" <<<"$2" | head -1 | cut -c1-400; echo "reading=$w"; } > "$f"
  echo "$w"
}
r18keep109() {
  local f l w
  l="$(grep -F -e "$(qtv109 inf109.okp)$(qtv109 inf109.r18sp)" -e "$(qtv109 inf109.failp)$(qtv109 inf109.r18sp)" -e "$(qtv109 inf109.notep)$(qtv109 inf109.r18sp)" <<<"$2")"
  [ -n "$l" ] || { echo none; return 0; }
  if grep -qF -- "$(qtv109 inf109.locksdrop)" <<<"$l"; then w=dropped
  elif grep -qF -- "$(qtv109 inf109.failp)$(qtv109 inf109.r18sp)" <<<"$l"; then w=bad
  elif grep -qF -- "$(qtv109 inf109.okp)$(qtv109 inf109.r18ok)" <<<"$l"; then w=held
  else w=none; fi
  f="$R109/r18/$(tag106 "$1")"; { printf '%s\n' "$l" | cut -c1-400; echo "reading=$w"; } > "$f"
  echo "$w"
}
a13sum109() { grep -lx 'reading=dropped' "$R109/a13"/* 2>/dev/null | grep -c . | tr -d ' '; }
r18sum109() { grep -lx 'reading=dropped' "$R109/r18"/* 2>/dev/null | grep -c . | tr -d ' '; }
# dredeploy109 LABEL — a --redeploy after a rollback, NOTAGGED and DEPLOY typed at their prompts, under the clock (S1′): PASSED, $P109
# serving, every file as the pin has it, REDEPLOY 1; MG-G1 093 present and whole (a redeploy after a rollback), MG-CA1 whole,
# NS-G1 and EVU-G1 ok, NS-B1 ok after DEPLOY, R7 the ledger's last row the same, LK-CA2 exact. DRD109, DRDT109
dredeploy109() {
  fresh109; DRD109="$(run109c --type "$(qtv109 tag109.prompt)=NOTAGGED" --type "$(qtv109 inf109.typedeploy)=DEPLOY" --redeploy)"; DRDT109="$(last109)"
  check "$(verd109 "$DRD109")|$(rc109)|$(went109 "$DRD109")|$(live)|$(installed109 "$P109F")|$(sget109 "$STATE109" REDEPLOY)|$(sget109 "$STATE109" FW_TAG | cut -d@ -f1)" \
        "PASSED|0|yesyes|$P109|0|1|NOTAGGED" "$1 the --redeploy, NOTAGGED and DEPLOY typed at their prompts, under the clock: PASSED, $P109 serving, every file installed as the pin has it, its state file's REDEPLOY 1 and FW_TAG NOTAGGED"
  check "$(has "$DRD109" "$(qtv109 inf109.okp)$(qtr109 inf109.mg1pre '${MIG109_LAST_MD5:0:16}' "${PIN093MD5_109:0:16}" '${MIG109_SC##*:}' "$SC093_109")")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.nsg1)$(qtv109 inf109.nsok)")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.evug1) $(qtv109 inf109.evuok)")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.nsb1)$(qtv109 inf109.nsok)$(qtv109 inf109.nsb1tail)")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.r7id)$(qtv109 inf109.dbthe)$(qtv109 inf109.r7when)$(sed -E 's/\$\(.*$//' <<<"$(qtv109 inf109.dbjcolon)")$(qtv109 inf109.dbjsame)")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.lkca2)$(qtv109 inf109.scunch)$(qtv109 inf109.acrosscopy)")" \
        "yes|yes|yes|yes|yes|yes" \
    "$1' MG-G1 093 present and whole (a redeploy after a rollback); NS-G1 and EVU-G1 off in all four places; NS-B1 the same after DEPLOY; R7 the ledger's last row the same; LK-CA2 every _schema_checks row unchanged"
}

# ── 109-infra e — what the chain leaves behind, before 109 touches a stand-in (S108H 1349–1368): LEFT109 is LEFT108's reading
# and 109's own triggers beside it, so it holds every one LEFT108 does; no weakened copy in the clone by name; 108's three
# docker and touch counters read at infra 0 (none fires under 109). wleft108 prints N:1 — N copies left, its control's 1 —
# so "none left" reads 0:1 (round 6: the first measuring run read it, 28 Dec). ──
LEFT109() {   # LEFT109 — the chain's, 107's, 108's and this release's triggers still armed, comma-joined, or none
  local f out="" l8
  l8="$(LEFT108)"; [ "$l8" = none ] || out=",$l8"
  for f in "$SB/web/.redirect109" "$SB/web/.noboot109" "$SB/.rbfail109" "$SB/.rbfail109.seen" "$SB/.dhfail109" "$SB/.sc109touch" \
           "$SB/.plant093touch109" "$SB/.part093touch109" "$SB/.part093keep109" "$SB/.o093touch" "$SB/.noowner109"; do
    [ -e "$f" ] && out="$out,${f#$SB/}"
  done
  [ -n "${DHB109:-}" ] && [ -e "$DHB109/.rh109-dhfail-blocker" ] && out="$out,dhfail109-blocker"
  # the plants in the live book a case must take away itself: H12's stray table (stray093) and F17c's trigger (p093trg)
  if [ -n "${DATA:-}" ] && [ -f "$DATA/plugin.sqlite3" ]; then
    l8="$(python3 -I -c 'import sqlite3, sys
c = sqlite3.connect("file:%s?mode=ro" % sys.argv[1], uri=True, timeout=15); c.execute("PRAGMA query_only = ON")
t = c.execute("SELECT count(*) FROM sqlite_master WHERE type = '"'"'table'"'"' AND name = '"'"'idx_wph_conv'"'"'").fetchone()[0]
g = c.execute("SELECT count(*) FROM sqlite_master WHERE type = '"'"'trigger'"'"' AND name = '"'"'rh109_p093'"'"'").fetchone()[0]
print(",".join((["idx_wph_conv-table"] if t else []) + (["rh109_p093"] if g else [])))' "$DATA/plugin.sqlite3" 2>/dev/null || echo book-unread)"
    [ -z "$l8" ] || out="$out,$l8"
  fi
  echo "${out#,}" | sed 's/^$/none/'
}
WN0_109="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"
cp "$DEPLOY108" "$REPO/scripts/.zz109ctl.sh"; WN1_109="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"; rm -f "$REPO/scripts/.zz109ctl.sh"
check "$(LEFT109)|$WN0_109:$(( WN1_109 - WN0_109 )):$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)|$(wleft108)|$( [ -f "$SB/rbfail108.fired" ] && [ -f "$SB/dhfail108.fired" ] && [ -f "$SB/sc108touch.fired" ] && echo counters)" "none|0:1:0|0:1|counters" \
  "109-infra e nothing the chain armed is left armed: no trigger of the chain's, 107's or 108's; no weakened copy in the clone by name (every scripts/.NAME.sh but the quarantine's .qpin.sh, its control a copy planted and counted, then removed; 108's own reading, wleft108, the same); 108's three hook counters read for 109-10"

# ── 109-infra f — the stand-in web server still on the rehearsal's clock (S108H 1370–1378, carried): one server, opcache off,
# the clock's preload and file in its environment, its PHP time and SQLite time within 2 s of the clock. A restored shell's
# server (devres109) is re-spawned with its own environment, so the same reading holds there. The clock's lead: from
# scratch, at least an hour ahead of the wall clock (S108H's reading); in a resumed step (devres109 exports RH109_CLK0, the
# snapshot's own reading), at or past that reading — the resume puts the clock there plus 60 s whatever the wall clock reads,
# so a step made after the wall clock overtook the chain's reads the same (MAP-rehearse §7.1 item 4; round 1 finding 19). ──
WSP109="$(pgrep -f -- "-S 127.0.0.1:$WPORT -t $SB/web" 2>/dev/null)"; WSN109="$(grep -c . <<<"$WSP109")"; WSP109="$(head -n1 <<<"$WSP109")"
C1_109="$(cpr107)"; F1_109="$(fnow104)"; W1_109="$(date -u +%s)"
check "$WSN109|$(tr '\0' '\n' < "/proc/${WSP109:-0}/cmdline" 2>/dev/null | grep -cxF 'opcache.enable=0')|$(tr '\0' '\n' < "/proc/${WSP109:-0}/environ" 2>/dev/null | grep -cxF "LD_PRELOAD=$CLKPRE104")|$(tr '\0' '\n' < "/proc/${WSP109:-0}/environ" 2>/dev/null | grep -cxF "RH104_CLOCK_FILE=$CLKF104")|$(nr106 "${C1_109%% *}" "$F1_109")|$(nr106 "${C1_109##* }" "$F1_109")|$(if [ -n "${RH109_CLK0:-}" ]; then [ "$F1_109" -ge "$RH109_CLK0" ] 2>/dev/null && echo ahead; else [ $(( F1_109 - W1_109 )) -ge 3600 ] && echo ahead; fi)|$(pubget page=rh107b_probe)|$(standin_page customer_login)" \
      "1|1|1|1|near|near|ahead|rh107-boot-hooks-ready|200" \
  "109-infra f the stand-in web server carried on the rehearsal's clock: one server, opcache off, the clock's preload and file in its environment; its PHP time and SQLite time within 2 s of the clock, $( [ -n "${RH109_CLK0:-}" ] && echo "$(( F1_109 - RH109_CLK0 )) s past the snapshot's own reading (a resumed step), $(( (F1_109 - W1_109) / 86400 )) day(s) from the wall clock" || echo "$(( (F1_109 - W1_109) / 86400 )) day(s) ahead of the wall clock"); the sign-in page answers 200"

# ── 109-infra g — W.8 carried (S108H 1380–1383). ──
check "$(grep -cF -- "--clear-groups -- env PATH=$W8P107); fi" "$SB/bin/docker")|$(grep -cF -- "--clear-groups --); fi" "$SB/bin/docker")|$(env PATH="$SB/bin:$PATH" bash "$SB/bin/docker" exec -u 1000:1000 ucrm printenv PATH 2>/dev/null)" \
      "1|0|$W8P107" "109-infra g W.8 carried: the stand-in docker's -u line in its fixed form once, the old form nowhere, and -u runs with the container's PATH"

# ── 109-infra's renderers and keepers (S108H 2331–2440, carried): a registered text rendered with this rehearsal's values;
# a display variable rendered from the script's own assignment; a file kept before a plant and put back. ──
qtr109() {   # qtr109 [echo:]KEY [PLACEHOLDER VALUE]… — S108H's qtr108 on this registry: each PLACEHOLDER, as the script writes it, replaced by VALUE
  local k="${1#echo:}" e=no t; [ "$1" != "$k" ] && e=yes; shift
  t="$(qtv109 "$k")" || { printf '<qtr109 %s unregistered>' "$k"; return 1; }
  python3 -I - "$e" "$t" "$@" <<'PY' 2>/dev/null || { echo "qtr109:$k" >> "$SB/anchor-missing"; printf '<qtr109 %s unrendered>' "$k"; return 1; }
import re, sys
e, t, a = sys.argv[1], sys.argv[2], sys.argv[3:]
if e == 'yes':
    m = re.findall(r'echo "([^"]*)"', t)
    assert len(m) == 1, len(m)
    t = m[0]
assert len(a) % 2 == 0, 'pairs'
for ph, v in zip(a[0::2], a[1::2]):
    assert ph.startswith('$') and t.count(ph) >= 1, ph
    t = t.replace(ph, v)
assert '$' not in t, t[:80]
sys.stdout.write(t)
PY
}
CTR109="$(sed -nE 's/^CONTAINER="\$\{UCRM_CONTAINER:-([A-Za-z0-9_.-]+)\}"$/\1/p' <<<"$(qtv109 p8.ctr)")"
INC109="$(sed -nE 's#^IN_CONTAINER="\$\{IN_CONTAINER:-(/[^"$]*)\$PLUGIN\}"$#\1#p' <<<"$(qtv109 p8.inc)")"; INC109="${INC109:+$INC109$P}"
cmd109() {   # cmd109 VAR — one of the twenty display variables rendered from the script's own assignment (owner_cmds' line or the top-level
             # FW_WORDING_CMD line, once in the script), with the values the script derives here: the book's owner and the data folder
             # (owner104, PDD104_IN), its container and plugin folder as its defaults state them, the clone, the pin, the plugin, the
             # branch it names, LOGW as the script's under FAKE_TODAY (S108H's cmd9_108 widened from five to twenty); every other "$"
             # the assignment's own, escaped. A printed line equal to it is that command, whichever run printed it
  python3 -I - "$DEPLOY109" "$1" "$(owner104)" "$PDD104_IN" "$CTR109" "$INC109" "$REPO" "$P109" "$P" "$BRANCH109" "$(LOGW109 @NAME@)" <<'PY' 2>/dev/null \
    || { echo "cmd109:$1" >> "$SB/anchor-missing"; printf '<cmd109 %s unrendered>' "$1"; return 1; }
import re, sys
src, var, owner, pdd, ctr, inc, repo, p109, plug, branch, logw = sys.argv[1:12]
L = [l for l in open(src, encoding='utf-8').read().split('\n') if re.match(r' *%s="' % re.escape(var), l)]
assert len(L) == 1, (var, len(L))
m = re.fullmatch(r' *(%s)="(.*)"' % re.escape(var), L[0])
assert m, 'assignment'
for v in (owner, pdd, ctr, inc, repo, p109, plug, branch):
    assert v and '$' not in v and '\\' not in v and '\0' not in v, 'value'
assert logw.count('@NAME@') == 1, 'logw'
b = m.group(2)
names = re.findall(r'\$\(LOGW ([A-Za-z0-9_-]+)\)', b)
assert len(names) <= 1, names
if names:
    b = b.replace('$(LOGW %s)' % names[0], '\0', 1)
vals = {'DB_OWNER': owner, 'PDD_IN': pdd, 'CONTAINER': ctr, 'IN_CONTAINER': inc, 'REPO': repo,
        'EXPECTED_PLUGIN_COMMIT': p109, 'PLUGIN': plug, 'BRANCH': branch}
b = re.sub(r'(?<!\\)\$([A-Z_]+)(?![A-Za-z0-9_])', lambda x: vals[x.group(1)], b)   # an unknown variable: KeyError, refused
assert not re.search(r'(?<!\\)\$', b), 'a variable left'
b = re.sub(r'\\([$`"\\])', r'\1', b)
if names:
    assert b.count('\0') == 1
    b = b.replace('\0', logw.replace('@NAME@', names[0]))
sys.stdout.write(b)
PY
}
pk109() {   # pk109 TAG FILE — FILE kept first (cp -p: its bytes, owner, mode and time — or its absence), before a plant (S108H's pk108)
  rm -f "${STK109:?}/${1:?}" "${STK109:?}/${1:?}.absent"; printf '%s\n' "$2" > "$STK109/$1.path"
  if [ -e "$2" ]; then cp -p "$2" "$STK109/$1"; else : > "$STK109/$1.absent"; fi
}
pb109() {   # pb109 TAG — the file put back as kept (taken away where it was absent), the keep removed: same, or what differs
  local f r; f="$(cat "$STK109/$1.path" 2>/dev/null)"; [ -n "$f" ] || { echo "nokeep:$1"; return 1; }
  if [ -e "$STK109/$1.absent" ]; then rm -f -- "${f:?}"; if [ -e "$f" ]; then r=present; else r=same; fi
  else cp -p "$STK109/$1" "$f"
    if cmp -s "$STK109/$1" "$f" && [ "$(stat -c '%u:%g:%a' "$STK109/$1")" = "$(stat -c '%u:%g:%a' "$f")" ]; then r=same; else r=differs; fi; fi
  rm -f "${STK109:?}/${1:?}" "${STK109:?}/${1:?}.absent" "${STK109:?}/${1:?}.path"; echo "$r"
}
stk109() { find "$STK109" -mindepth 1 2>/dev/null | wc -l | tr -d ' '; }
DVR109="$(for v109 in ${DV109//,/ }; do x="$(cmd109 "$v109")"; case "$x" in '<cmd109'*) echo "unrendered:$v109" ;; *) echo ok ;; esac; done | sort | uniq -c | sed 's/^ *//' | paste -sd, -)"
check "$( [ -n "$CTR109" ] && dk104 exec "$CTR109" true && echo ctr)|$( [ -n "$INC109" ] && [ "$INC109" = "$IN_CONTAINER" ] && echo inc)|$(env | grep -cE '^(UCRM_CONTAINER|IN_CONTAINER)=')|$(case "$(owner104)" in 0:*|'') echo root ;; *:*) echo owner ;; *) echo unread ;; esac)|$DVR109|$(grep -cF -- " && git pull origin $BRANCH109 && " <<<"$(cmd109 FW_WORDING_CMD)")|$(cmd109 O15_SET_CMD | grep -cF -- "--key ai_plan_exclude_ids --value $(sv109 "" FW_O15_IDS) ")" \
      "ctr|inc|0|owner|20 ok|1|1" \
  "109-infra b′ the twenty display variables rendered from the script's own assignments (cmd109): its container (the stand-in answers to it) and plugin folder as its defaults state them, neither given in the environment; the book's owner not root; FW_WORDING_CMD holding the header's git pull once (run without it: fwline109), O15_SET_CMD the script's own ids (FW_O15_IDS, read from the script)"

# ── 109-infra h — the boots and the hooks (MAP-rehearse §3.3): carried and re-pointed (H7′ .rbfail109, H8′ .dhfail109, H9′
# .redirect109, H10′ .sc109touch, H11 plans_500_nth reused), revived from 5.18.107 (H1′ .noboot109, H2′ .plant093touch109),
# and new (H12 .part093touch109 with its variant .part093keep109; H13 .o093touch[=comment|shape]; H14 .noowner109). The
# names (decided, round 2): where MAP-rehearse and MAP-seed name a hook differently, MAP-seed's name binds unless
# MAP-rehearse §3.3 is the later amendment. For H12 it is — its open question 3 ("H12's real PARTIAL accepted only after
# its in-memory proof") was decided on §3.3's hook after both maps were committed (3d9be04) — so H12 is §3.3's stray093
# shape, and MAP-seed's p093trg is F17c's hold109 action, gated on the trigger shape's own proof (H12TRG109). For H13 and H14
# no later amendment covers them: MAP-seed's names bind — H13 .o093touch (F18: 093 from other bytes at the copy), H14
# .noowner109 (F23: owner_cmds unknown). MAP-rehearse's .mgread109 and .mg093read109 are withdrawn; F20 (b) and (c) take
# MAP-seed's means (a lock-holder at MG-CA1's wait line; 017 at mode 000 kept by pk109), which are their cases' and need no
# hook. Each hook is inserted by asserted Python at a registered anchor, its counter on disk, and has its control: unarmed
# it changes nothing; armed it fires once at its moment, then is spent (H14 for one whole run). 107's and 108's hooks never
# fire under 109. ──
boot109() {   # boot109 LABEL — one boot of the installed store, under the clock ($H107/boot.php is generic): booted, or the reason
  local o n; n=$(( $(cat "$R109/boot/.n" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$R109/boot/.n"
  o="$(cd "$H109/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" "$PHPBIN" -d log_errors=0 "$H107/boot.php" "$PD" "$DATA" 2>&1)"
  printf '%s\n' "$o" > "$R109/boot/boot109-$n-$(tag106 "$1").out"
  case "$o" in booted) echo booted ;; *) echo "notbooted:$(head -c 80 <<<"$o" | tr -c 'A-Za-z0-9 :._-' '_')" ;; esac
}
arm109() { printf 'x\n' > "$SB/web/.redirect109"; chmod 644 "$SB/web/.redirect109"; }   # H9′
nb109() { if [ "$1" = on ]; then : > "$SB/web/.noboot109"; chmod 644 "$SB/web/.noboot109"; else rm -f "${SB:?}/web/.noboot109"; fi; }   # H1′ on|off — never spent
armrb109() { rm -f "$SB/.rbfail109.seen"; : > "$SB/.rbfail109"; }   # H7′: the next rollback's record read wrong once
armdh109() { : > "$SB/.dhfail109"; }                                  # H8′: deploy-hybrid's copy stopped before its record
armsc109() { : > "$SB/.sc109touch"; }                                 # H10′: a _schema_checks row at stamp_copy's touch
armpl109() { : > "$SB/.plant093touch109"; }                           # H2′: one boot at stamp_copy's touch
armpt109() { : > "$SB/.part093touch109"; [ "${1:-}" != keep ] || : > "$SB/.part093keep109"; }   # H12 [keep]: 093 applied in part at stamp_copy's touch
armo093() { case "${1:-comment}" in comment|shape) printf '%s\n' "${1:-comment}" > "$SB/.o093touch" ;; *) echo "armo093:${1:-}" >> "$SB/anchor-missing"; return 1 ;; esac; }   # H13 [comment|shape] (MAP-seed's): the installed 093 file changed at stamp_copy's touch
armnoown109() { : > "$SB/.noowner109"; }                               # H14 (MAP-seed's): DB_OWNER's stat answers nothing, exit 1, for one whole run
DHB109="$PD/$(tr ' ' '\n' <<<"$ADDED109" | grep . | grep -v '^tests/' | head -1)"   # H8′'s blocker: a folder where the release adds its first runtime file
dhunblock109() {
  if [ -f "$DHB109/.rh109-dhfail-blocker" ] && [ -d "$DHB109" ] && [ "$(ls -A "$DHB109")" = ".rh109-dhfail-blocker" ]; then rm -rf "$DHB109"; echo removed
  elif [ -e "$DHB109" ]; then echo other; else echo absent; fi
}
DC109="$IN_CONTAINER/.deployed-commit"
# H7′, H8′ and H14 in the stand-in docker, after 108's block, before `row() { grep "^$1|" `. H14 answers the script's own
# DB_OWNER reading — exactly "docker exec ucrm stat -c %u:%g <PDD_IN>/plugin.sqlite3" (the script's line, its container's
# default name) — with nothing and exit 1 while armed, so owner_cmds returns 1; every other exec runs.
cat > "$SB/docker109.hook" <<'HOOK'
# ── 5.18.109's rehearsal: H7′ (.rbfail109), H8′ (.dhfail109) and H14 (.noowner109) ──
if [ "$*" = "exec ucrm cat @DC@" ] && [ -f "@SB@/.rbfail109" ]; then
  _rh_r9="$(tail -n1 "@PD@/.deployed-commit" 2>/dev/null | tr -cd '0-9a-f')"
  if [ "$_rh_r9" = "@P109@" ]; then : > "@SB@/.rbfail109.seen"
  elif [ "$_rh_r9" = "@P108@" ] && [ -f "@SB@/.rbfail109.seen" ]; then rm -f "@SB@/.rbfail109" "@SB@/.rbfail109.seen"; echo fired >> "@SB@/rbfail109.fired"; echo 0000000; exit 0; fi
fi
if [ "${1:-}" = inspect ] && [ -f "@SB@/.dhfail109" ] && [ "$*" = 'inspect ucrm --format {{range .Mounts}}{{if eq .Destination "/data"}}{{.Source}}{{end}}{{end}}' ]; then
  case "$(ps -o args= -p "$PPID" 2>/dev/null)" in
    *deploy-hybrid.sh\ --check*) echo dhcheck >> "@SB@/dhfail109.passed" ;;
    *deploy-hybrid.sh*) rm -f "@SB@/.dhfail109"; mkdir -p "@BLOCK@" && : > "@BLOCK@/.rh109-dhfail-blocker"; echo fired >> "@SB@/dhfail109.fired" ;;
    *) echo notdh >> "@SB@/dhfail109.passed" ;;
  esac
fi
if [ -f "@SB@/.noowner109" ] && [ "$*" = "exec ucrm stat -c %u:%g @PDDIN@/plugin.sqlite3" ]; then
  echo fired >> "@SB@/noowner109.fired"; exit 1
fi
HOOK
python3 -I - "$SB/bin/docker" "$SB/docker109.hook" "$SB" "$PD" "$P109" "$P108" "$DHB109" "$DC109" "$PDD104_IN" <<'PY' || echo "fakedocker:hook109" >> "$SB/anchor-missing"
import sys
p, hook, sb, pd, p109, p108, block, dc, pddin = sys.argv[1:10]
assert p109 and p108 and p109 != p108 and all(c in '0123456789abcdef' for c in p109 + p108), (p109, p108)
for v in (sb, pd, block, dc, pddin):
    assert v.startswith('/') and '"' not in v and "'" not in v and '@' not in v and ' ' not in v, v
assert block.startswith(pd + '/') and block != pd + '/', 'the blocker is not a file of the plugin folder'
s = open(p).read()
h = (open(hook).read().replace('@SB@', sb).replace('@PD@', pd).replace('@P109@', p109).replace('@P108@', p108)
     .replace('@BLOCK@', block).replace('@DC@', dc).replace('@PDDIN@', pddin))
assert '@' not in h, 'a placeholder left'
lines = s.split('\n')
at = [i for i, l in enumerate(lines) if l.startswith('row() { grep "^$1|" ')]
assert len(at) == 1, len(at)
assert s.count('.rbfail109') == 0 and s.count('.noowner109') == 0 and s.count('.rbfail108') == 6 and s.count('.dhfail108') == 3, (s.count('.rbfail108'), s.count('.dhfail108'))
lines[at[0]:at[0]] = h.rstrip('\n').split('\n')
s2 = '\n'.join(lines)
assert len(s2) == len(s) + len(h.rstrip('\n')) + 1
assert s2.count('.rbfail109') == h.count('.rbfail109') == 6 and s2.count('.dhfail109') == h.count('.dhfail109') == 3 and s2.count('.noowner109') == h.count('.noowner109') == 2
assert s2.count('.rbfail108') == 6 and s2.count('.dhfail108') == 3 and s2.count('row() { grep "^$1|" ') == 1, 'the 108 hooks changed'
assert s2.rindex('.dhfail108') < s2.index('.rbfail109') < s2.index('.dhfail109') < s2.index('.noowner109') < s2.index('row() { grep "^$1|" '), 'order'
open(p, 'w').write(s2)
PY
rm -f "$SB/docker109.hook"; : > "$SB/rbfail109.fired"; : > "$SB/dhfail109.fired"; : > "$SB/dhfail109.passed"; : > "$SB/noowner109.fired"; : > "$SB/noowner109.spent"
# H7′'s control (S108H 1452–1462's shape): unarmed the record read truly; armed, a read naming $P109 then one naming $P108
# answers 0000000 once, then the record again; 107's and 108's never fire; the record put back.
cp -p "$PD/.deployed-commit" "$SB/dc109.kept"
H7A_109="$(dk104 exec ucrm cat "$DC109" | tail -n1)"
armrb109; printf '%s\n' "$P109" > "$PD/.deployed-commit"
H7B_109="$(dk104 exec ucrm cat "$DC109" | tail -n1):$( [ -f "$SB/.rbfail109.seen" ] && echo seen)"
printf '%s\n' "$P108" > "$PD/.deployed-commit"; H7C_109="$(dk104 exec ucrm cat "$DC109" | tail -n1)"; H7D_109="$(dk104 exec ucrm cat "$DC109" | tail -n1)"
cp -p "$SB/dc109.kept" "$PD/.deployed-commit"; rm -f "$SB/dc109.kept" "$SB/.rbfail109" "$SB/.rbfail109.seen"
check "$(bash -n "$SB/bin/docker" && echo parses)|$H7A_109|$H7B_109|$H7C_109|$H7D_109|$(grep -c . "$SB/rbfail109.fired")|$(( $(n103 "$(grep -c . "$SB/rbfail108.fired")") - RF0_109 )):$(( $(n103 "$(grep -c . "$SB/rbfail107.fired")") - RF7_0_109 ))|$(live)" \
      "parses|$P108|$P109:seen|0000000|$P108|1|0:0|$P108" \
  "109-infra h H7′ in the stand-in docker: unarmed, the record read truly; .rbfail109 armed, a read naming $P109 then one naming $P108 answers 0000000 once, then the record again; 107's and 108's never fire; the record put back"
: > "$SB/rbfail109.fired"
# H8′'s control (S108H 1464–1487's shape)
DHF109='{{range .Mounts}}{{if eq .Destination "/data"}}{{.Source}}{{end}}{{end}}'
dhrun109() { bash -c 'exec -a "$3" bash -c '\''env PATH="$1/bin:$PATH" bash "$1/bin/docker" inspect ucrm --format "$2" | head -1'\'' _ "$1" "$2"' _ "$SB" "$DHF109" "$1" 2>/dev/null; }
H8A_109="$(dhrun109 'bash scripts/deploy-hybrid.sh')|$(grep -c . "$SB/dhfail109.fired")|$( [ -e "$DHB109" ] && echo blocked || echo absent)"
armdh109
H8B_109="$(dhrun109 'bash scripts/deploy-hybrid.sh --check')|$(grep -cx dhcheck "$SB/dhfail109.passed")|$( [ -e "$SB/.dhfail109" ] && echo unspent || echo spent)|$( [ -e "$DHB109" ] && echo blocked || echo absent)"
H8C_109="$(dk104 inspect ucrm --format "$DHF109")|$(grep -cx notdh "$SB/dhfail109.passed")|$( [ -e "$SB/.dhfail109" ] && echo unspent || echo spent)"
H8D_109="$(dhrun109 'bash scripts/deploy-hybrid.sh')|$(grep -c . "$SB/dhfail109.fired")|$( [ -e "$SB/.dhfail109" ] && echo unspent || echo spent)|$( [ -f "$DHB109/.rh109-dhfail-blocker" ] && echo blocked || echo absent)"
H8E_109="$(dhunblock109)|$( [ -e "$DHB109" ] && echo blocked || echo absent)"
rm -f "$SB/.dhfail109"
check "$H8A_109|$H8B_109|$H8C_109|$H8D_109|$H8E_109|$(left109)|$(( $(n103 "$(grep -c . "$SB/dhfail108.fired")") - DF0_109 ))" \
      "$MOUNT|0|absent|$MOUNT|1|unspent|absent|$MOUNT|1|unspent|$MOUNT|1|spent|blocked|removed|absent|0|0" \
  "109-infra h H8′ in the stand-in docker: unarmed, deploy-hybrid's mount read makes nothing; .dhfail109 armed, the read from deploy-hybrid.sh --check and from this rehearsal passes (still armed), from deploy-hybrid's deploy it makes one folder at ${DHB109#$PD/} (the release's first added runtime file) and is spent — every read answering the mount; the folder removed, none of $V109's files on disk; 108's H8 never fired"
: > "$SB/dhfail109.fired"; : > "$SB/dhfail109.passed"
# H14's control: unarmed, the script's DB_OWNER reading answers the book's owner (owner104's own reading); .noowner109
# armed, the same reading answers nothing with exit 1, twice (armed for a whole run: run109 spends it when its run ends),
# while a stat of another file still answers; removed, the owner again
NOW_109="$(dk104 exec ucrm stat -c %u:%g "$PDD104_IN/plugin.sqlite3" 2>/dev/null)"
H14A_109="$( [ -n "$NOW_109" ] && [ "$NOW_109" = "$(owner104)" ] && echo owner || echo "read:$NOW_109")"
armnoown109
H14B_109="$(dk104 exec ucrm stat -c %u:%g "$PDD104_IN/plugin.sqlite3" 2>/dev/null; echo "rc=$?")|$(dk104 exec ucrm stat -c %u:%g "$PDD104_IN/plugin.sqlite3" 2>/dev/null; echo "rc=$?")|$( [ -n "$(dk104 exec ucrm stat -c %u:%g "$PDD104_IN/kyc_config.json" 2>/dev/null)" ] && echo other)|$(grep -c . "$SB/noowner109.fired")|$( [ -e "$SB/.noowner109" ] && echo armed)"
rm -f "$SB/.noowner109"
H14C_109="$(dk104 exec ucrm stat -c %u:%g "$PDD104_IN/plugin.sqlite3" 2>/dev/null)"
check "$H14A_109|$H14B_109|$( [ "$H14C_109" = "$NOW_109" ] && echo owner)" "owner|rc=1|rc=1|other|2|armed|owner" \
  "109-infra h H14 (.noowner109, MAP-seed's) in the stand-in docker: unarmed, the script's own DB_OWNER reading answers the book's owner; armed, that reading answers nothing with exit 1, every time while armed (one whole run), a stat of another file untouched; removed, the owner again"
: > "$SB/noowner109.fired"
# H1′ and H9′ in the stand-in web's public.php (MAP-rehearse §3.3). H1′ after .noboot107's line, BEFORE the boot line, with
# rh109's probe beside it (a probe that never boots); H9′ after .redirect108's line, before `$page = …`. THE ORDER, measured
# from the code (decided; MAP-rehearse §3.3 H9′ and open question 4): the stand-in boots the store — SqliteStore::create,
# which runs the installed MigrationRunner — on its second statement, BEFORE $spend is defined and so before every redirect
# point, 102's to 109's, which use $spend: a redirected sign-in request boots first. So V1 redirected after the copy is V1
# after 093's boot (N17a); V1 before 093's boot needs .noboot109, whose 503 comes before the boot and before the redirect
# point, so .redirect109 beside it is never reached and stays unspent (N17b: V1 fails on the 503).
PB0_109="$(pubget page=rh109_probe | grep -c 'rh109-triggers-ready')"
H9ORD109="$(python3 -I - "$SB/web/public.php" "$V109" <<'PY' || echo "standin:triggers109" >> "$SB/anchor-missing"
import sys
p, v109 = sys.argv[1:3]
s = open(p).read()
nb7 = "if (is_file($web . '/.noboot107')) { http_response_code(503); echo 'rh107: the container is not answering (no boot)'; exit; }\n"
boot = "$store = SqliteStore::create($dataDir);\n"
spend = "$spend = function (string $t) use ($web): bool {"
old = "$page = $_GET['page'] ?? '';\n"
assert s.count(nb7) == 1 and s.count(boot) == 1 and s.count(spend) == 1 and s.count(old) == 1, (s.count(nb7), s.count(boot), s.count(spend), s.count(old))
assert s.count('rh109') == 0 and s.count('.redirect109') == 0 and s.count('.noboot109') == 0 and s.count("'.redirect108'") == 1
assert s.index(nb7) < s.index(boot) < s.index(spend) < s.index("'.redirect108'") < s.index(old), 'the order before'
h1 = ("if (($_GET['page'] ?? '') === 'rh109_probe') { echo 'rh109-triggers-ready'; exit; }\n"
      "if (is_file($web . '/.noboot109')) { http_response_code(503); echo 'rh109: the container is not answering (no boot)'; exit; }\n")
h9 = ("if (($_GET['page'] ?? '') === 'customer_login' && !isset($_GET['rh109v1']) && strpos((string)@file_get_contents($root . '/manifest.json'), '\"" + v109
      + "\"') !== false && $spend('.redirect109')) { header('Location: ?page=customer_login&rh109v1=1', true, 302); exit; }\n")
i = s.index(nb7) + len(nb7)
s1 = s[:i] + h1 + s[i:]
s2 = s1.replace(old, h9 + old, 1)
assert len(s2) == len(s) + len(h1) + len(h9) and s2.count(old) == 1 and s2.count("'.redirect109'") == 1 and s2.count("'/.noboot109'") == 1
o = [s2.index(x) for x in ('rh109_probe', "'/.noboot109'", boot, spend, "'.redirect108'", "'.redirect109'", old)]
assert o == sorted(o), 'the order after'
open(p, 'w').write(s2)
print('boot-first')
PY
)"
for i in $(seq 1 60); do grep -q 'rh109-triggers-ready' <<<"$(pubget page=rh109_probe)" && break; sleep 0.1; done   # PHP re-reads the edited file (opcache off)
nb109 on
H1A_109="$(curl -s --noproxy '*' -o /dev/null -w '%{http_code}' "$PLUGIN_BASE?page=customer_login")|$(pubget page=customer_login | grep -c 'rh109: the container is not answering')|$(pubget page=rh109_probe | grep -c 'rh109-triggers-ready')"
nb109 off
arm109
TR109="$(v1read102)|$( [ -e "$SB/web/.redirect109" ] && echo unspent || echo spent)"
rm -f "$SB/web/.redirect109"
check "$PB0_109|$H9ORD109|$H1A_109|$(standin_page customer_login)|$( [ "$(inst_ver)" != "$V109" ] && echo not109)|$TR109" "0|boot-first|503|1|1|200|not109|200:0|unspent" \
  "109-infra h H1′ and H9′ in the stand-in's public.php (its probe answers, as it did not before the edit): the order measured from the code — the boot before every redirect point (boot-first), .noboot109 and its probe before the boot; H1′ armed: 503 with its fixed body, no boot, the probe still answering; removed: 200; H9′ armed while $(inst_ver)'s manifest is installed: no redirect (200:0), unspent — it fires only once $V109 is installed"
# The touch hooks, in the date folder's RH106_TOUCH branch after 108's H10 (MAP-rehearse §3.3): H2′ one boot of the installed
# store, the clock 3 s on (107's H2 revived); H12 093 applied IN PART by the pin's runner — a table named as 093's last index
# made in the live book through rh109-seed.php (stray093, as the book's owner, kept first), one boot, the table dropped
# again (stray093_undo; .part093keep109 skips the drop: the other shape); H10′ one _schema_checks row through sc_add.
# H12 is inserted only once its proof (h12proof109, next) has held: a real PARTIAL is accepted only after it is shown,
# on a copy of the book made by the pin's runner, that the error is not one of the runner's safe ones, that the self-check
# row reads 6 of 6 (the stray table counted present), and that, the table dropped, repair-093's standing reads REPAIRABLE.
# h12proof109 — its own step (decided): never the live book; prints "partial=N safe=N sc=F/E led=ROWS:md5|other:last|other
# drop=VERDICT keep=VERDICT left=gone|left".
h12proof109() {
  local d="$H109/h12" b o r
  rm -rf "$d"; mkdir -p "$d/data" "$d/keep"; chown -R 1000:1000 "$d"; chmod -R 700 "$d"
  sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
  python3 -I - "$DATA/plugin.sqlite3" "$d/data/plugin.sqlite3" "$d/keep/plugin.sqlite3" <<'PY' 2>/dev/null || { echo "copy=failed"; rm -rf "$d"; return 0; }
import sqlite3, sys
src = sqlite3.connect('file:%s?mode=ro' % sys.argv[1], uri=True, timeout=15)
for dst in sys.argv[2:4]:
    c = sqlite3.connect(dst); src.backup(c); c.close()
PY
  chown 1000:1000 "$d"/data/plugin.sqlite3 "$d"/keep/plugin.sqlite3
  for b in data keep; do
    setpriv --reuid 1000 --regid 1000 --clear-groups -- env LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" "$PHPBIN" -d log_errors=0 -r '
[$root, $db, $log, $last] = array_slice($argv, 1, 4);
require_once $root . "/lib/MigrationRunner.php";
$p = new PDO("sqlite:" . $db); $p->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$p->exec("CREATE TABLE " . $last . " (rh109 INTEGER)");
$r = (new MigrationRunner($p, $root . "/migrations", $log))->run();
echo json_encode(array_values(array_filter($r, function ($x) { return strpos((string)($x["file"] ?? ""), "093_") === 0; })));' \
      "$(pinroot109)" "$d/$b/plugin.sqlite3" "$d/$b/migration.log" idx_wph_conv > "$d/$b.run" 2>/dev/null
  done
  python3 -I - "$d" "$(pinroot109)/lib/MigrationRunner.php" "$PIN093MD5_109" "${MIG109P##*/}" "$(sv109 "" MIG109_STMTS)" <<'PY' > "$d/proof" 2>/dev/null || echo "proof=unread" > "$d/proof"
import json, re, sqlite3, sys
d, runner, md5, mig, stmts = sys.argv[1:6]
src = open(runner, encoding='utf-8').read()
safe = re.findall(r"stripos\(\$err, '([^']+)'\)\s*!==\s*false", src)          # the runner's own safe list, read from the pin
assert len(safe) >= 4, safe
log = open(d + '/data/migration.log', encoding='utf-8').read().split('\n')
par = [l for l in log if '] PARTIAL: %s — ' % mig in l]
okl = [l for l in log if '] OK: %s ' % mig in l]
err = par[0].split(' skipped: ', 1)[1] if len(par) == 1 and ' skipped: ' in par[0] else ''
want = '%d ok, 1 skipped: ' % (int(stmts) - 1)
c = sqlite3.connect(d + '/data/plugin.sqlite3')
sc = c.execute("SELECT expected, found FROM _schema_checks WHERE migration = ?", (mig,)).fetchone()
rows = c.execute("SELECT count(*) FROM _migrations WHERE filename = ?", (mig,)).fetchone()[0]
ck = c.execute("SELECT checksum FROM _migrations WHERE filename = ? ORDER BY id DESC LIMIT 1", (mig,)).fetchone()
last = c.execute("SELECT filename FROM _migrations ORDER BY id DESC LIMIT 1").fetchone()[0]
print('partial=%d ok=%d form=%s safe=%d named=%s sc=%s led=%d:%s:%s' % (
    len(par), len(okl), 'yes' if len(par) == 1 and want in par[0] else 'no',
    sum(1 for x in safe if x.lower() in err.lower()), 'yes' if 'idx_wph_conv' in err else 'no',
    '%d/%d' % (sc[1], sc[0]) if sc else 'missing', rows, 'md5' if ck and ck[0] == md5 else 'other', 'last' if last == mig else 'other'))
c.execute('DROP TABLE idx_wph_conv'); c.commit(); c.close()
PY
  chown -R 1000:1000 "$d"
  for b in data keep; do
    r="$( (cd "$H109/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env DN_R093_MODE=status "$PHPBIN" -d log_errors=0 -- "$(pinroot109)" "$d/$b" < "$REPO/scripts/repair-093.php") 2>/dev/null | sed -n 's/^VERDICT //p' | tail -1)"
    printf '%s=%s ' "$( [ "$b" = data ] && echo drop || echo keep)" "${r:-unread}" >> "$d/verdicts"
  done
  o="$(cat "$d/proof") $(sed 's/ $//' "$d/verdicts" 2>/dev/null)"; rm -rf "$d"
  echo "$o left=$( [ -e "$d" ] && echo left || echo gone)"
}
H12P109="$(h12proof109)"
# The second reading of the same proof, by another means (rh109-read.php h12proof: a book IN MEMORY made by the pin's own
# runner from every pin migration but 093, then the plant, then 093 alone; repair-093.php's own standing() on its copies):
# neither reading is taken on trust — both must hold before H12 is built. The same reader proves the TRIGGER shape (rh109-
# seed's p093trg: no _schema_checks row for 093, the repair rolled back while the trigger stands), which gates F17b and
# F17c (H12TRG109; FIXTURES F17): where it does not hold, those cases are not run and each records one explicit FAIL — never
# a silent skip. Each reader's folder holds only the marker .rh109-copy, and is removed after. The expected lines are
# computed: pass1 the pin's migration files less 093 (Git's tree), ok the script's MIG109_STMTS less one, sc the script's
# MIG109_SC, objects the names 093's own self-check lists (its WHERE name IN (…)).
NMIG109="$(find "$(pinroot109)/migrations" -maxdepth 1 -type f -name '*.sql' 2>/dev/null | grep -c .)"
STM109="$(sv109 "" MIG109_STMTS)"; SCN109="$(sv109 "" MIG109_SC)"; SCN109="${SCN109##*:}"
NOB109="$(python3 -I -c 'import re, sys
m = re.findall(r"WHERE name IN \(([^)]*)\)", open(sys.argv[1], encoding="utf-8").read())
assert len(m) == 1
print(len(re.findall(r"'"'"'([a-z0-9_]+)'"'"'", m[0])))' "$(pin093_109)" 2>/dev/null)"
H12SX109="h12=ok shape=stray pass1=$(( $(n103 "$NMIG109") - 1 )) partial=1 ok=$(( $(n103 "$STM109") - 1 )) skipped=1 safe=no sc=$SCN109/$SCN109 objects=$(( $(n103 "$NOB109") - 1 ))/$NOB109 keep=UNREPAIRABLE kept_repair=- standing=REPAIRABLE repair=WHOLE"
H12TX109="h12=ok shape=trigger pass1=$(( $(n103 "$NMIG109") - 1 )) partial=1 ok=$(( $(n103 "$STM109") - 1 )) skipped=1 safe=no sc=missing objects=$NOB109/$NOB109 keep=- kept_repair=rolledback standing=REPAIRABLE repair=WHOLE"
for s109 in stray trigger; do
  d109="$H109/h12p-$s109"; rm -rf "$d109"; mkdir -m 700 "$d109"; : > "$d109/.rh109-copy"; chown -R 1000:1000 "$d109"
done
H12R109="$(read109 h12proof "$(pinroot109)" "$REPO/scripts/repair-093.php" "$H109/h12p-stray" stray)"
H12T109="$(read109 h12proof "$(pinroot109)" "$REPO/scripts/repair-093.php" "$H109/h12p-trigger" trigger)"
rm -rf "$H109/h12p-stray" "$H109/h12p-trigger"
H12OK109="$(case "$H12P109" in "partial=1 ok=0 form=yes safe=0 named=yes sc=$SCN109/$SCN109 led=1:md5:last drop=REPAIRABLE keep=UNREPAIRABLE left=gone") [ "$H12R109" = "$H12SX109" ] && echo held || echo "read109:${H12R109:0:80}" ;; *) echo "not:$H12P109" ;; esac)"
H12TRG109="$( [ "$H12T109" = "$H12TX109" ] && echo held || echo "read109:${H12T109:0:80}")"
check "$( [ "${#SCN109}" -ge 1 ] && [ "$(n103 "$NMIG109")" -ge 2 ] && [ "$(n103 "$NOB109")" -ge 2 ] && echo read)|$(ls -d "$H109"/h12p-* 2>/dev/null | grep -c .)" "read|0" \
  "109-infra h the proofs' expected lines computed (the pin's $NMIG109 migration files, MIG109_STMTS $STM109, MIG109_SC $SCN109, 093's own self-check naming $NOB109 objects); their folders removed"
check "$H12TRG109" "held" \
  "109-infra h the trigger shape's proof (rh109-read.php h12proof trigger, a book in memory made by the pin's own runner): 093 PARTIAL by the runner itself with no _schema_checks row (sc=missing, every object there), the repair rolled back while the trigger stands, the trigger dropped REPAIRABLE and repaired WHOLE — the gate of F17b and F17c (H12TRG109)"
check "$H12OK109" "held" \
  "109-infra h H12's proof, on two copies of the live book made by SQLite's backup (never the live one), 093 applied by the PIN's MigrationRunner over a table named as its last index: one PARTIAL line for 093 in the runner's own form ($(( $(n103 "$(sv109 "" MIG109_STMTS)") - 1 )) ok, 1 skipped), the error naming that index and none of the runner's own safe words (read from the pin), no OK line; 093 recorded once, at the pin's md5, the ledger's last row; its self-check row 6 of 6 — the stray table counted present; the table dropped, repair-093's standing (the committed tool's, status mode) REPAIRABLE; kept, UNREPAIRABLE; both copies removed"
if [ "${RH109_H12PROOF:-}" = 1 ]; then
  # H12's proof as its own step (decided): RH109_MODE=dev RH109_H12PROOF=1, step 109.0 from snap3 through devres109 —
  # 109-0, 109-infra a to h's proofs, then stop: no hook built, no 109-pre, no snapshot, no record
  echo; echo "RESULT: $PASS passed, $FAILN failed — of them $FAIL_PRE109 before $V109's own sections, $(( FAILN - FAIL_PRE109 )) since"
  echo "H12 PROOF ONLY — not a record of $V109's rehearsal: the stray shape $H12OK109, the trigger shape $H12TRG109"
  [ "$H12OK109|$H12TRG109" = "held|held" ]; exit $?
fi
cat > "$SB/touch109.hook" <<'HOOK'
  if [ -f "@SB@/.o093touch" ]; then
    _rh_m9="$(head -n1 "@SB@/.o093touch" 2>/dev/null)"; rm -f "@SB@/.o093touch"; _rh_f9="@PD@/@MIG@"
    if [ ! -f "$_rh_f9" ]; then echo "refused:absent" >> "@SB@/o093touch.fired"
    elif [ -e "@STK@/o093" ] || [ -e "@STK@/o093.path" ] || [ -e "@STK@/o093.absent" ]; then echo "refused:kept" >> "@SB@/o093touch.fired"
    else
      cp -p "$_rh_f9" "@STK@/o093" && printf '%s\n' "$_rh_f9" > "@STK@/o093.path"
      if python3 -I -c 'import sys
f, m = sys.argv[1], sys.argv[2]
s = open(f, encoding="utf-8").read()
assert s.endswith("\n")
if m == "shape":
    a, b = "CREATE INDEX IF NOT EXISTS idx_wph_due ON wa_price_hi(outcome, due_at);", "CREATE INDEX IF NOT EXISTS idx_wph_due ON wa_price_hi(due_at);"
    assert s.count(a) == 1 and s.count(b) == 0
    t = s.replace(a, b, 1)
    assert t.count(b) == 1 and len(t) == len(s) - len(a) + len(b)
else:
    assert m == "comment"
    t = s + "-- rh109 o093touch: one comment line, every statement unchanged\n"
open(f, "w", encoding="utf-8").write(t)' "$_rh_f9" "${_rh_m9:-comment}" 2>/dev/null; then echo "fired:${_rh_m9:-comment}" >> "@SB@/o093touch.fired"
      else echo "refused:edit" >> "@SB@/o093touch.fired"; fi
    fi
  fi
  if [ -f "@SB@/.plant093touch109" ]; then
    rm -f "@SB@/.plant093touch109"
    ( cd "@H109@/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env LD_PRELOAD="@CLKPRE@" RH104_CLOCK_FILE="@CLKF@" "@PHP@" -d log_errors=0 "@H107@/boot.php" "@PD@" "@DATA@" ) >> "@R109@/boot/h2.out" 2>&1
    _rh_o9="$(head -n1 "@CLKF@" 2>/dev/null)"
    case "$_rh_o9" in ''|*[!0-9-]*) echo unread >> "@SB@/plant093touch109.refused" ;; *) printf '%s\n' "$((_rh_o9 + 3))" > "@CLKF@.h2" && cat "@CLKF@.h2" > "@CLKF@" && rm -f "@CLKF@.h2" ;; esac
    echo fired >> "@SB@/plant093touch109.fired"
  fi
HOOK
cat > "$SB/touch109h12.hook" <<'HOOK'
  if [ -f "@SB@/.part093touch109" ]; then
    rm -f "@SB@/.part093touch109"; _rh_k9=""; [ ! -f "@SB@/.part093keep109" ] || { rm -f "@SB@/.part093keep109"; _rh_k9=keep; }
    _rh_v9="@H109@/v/h12-vault.json"; rm -f "$_rh_v9"
    if [ -f "@VAULT@" ]; then cp "@VAULT@" "$_rh_v9"; else printf '{}\n' > "$_rh_v9"; fi
    chown 1000:1000 "$_rh_v9"; chmod 600 "$_rh_v9"
    ( cd "@H109@/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env DN_VAULT_FILE="$_rh_v9" RH109_RANGE="@RANGE@" LD_PRELOAD="@CLKPRE@" RH104_CLOCK_FILE="@CLKF@" TMPDIR="@H109@/v" http_proxy= https_proxy= HTTP_PROXY= HTTPS_PROXY= NO_PROXY='*' "@PHP@" -d log_errors=0 "@H109@/rh109-seed.php" "@PD@" "@DATA@" '[{"op":"stray093","keep":"@KEEP@","tag":"h12"}]'; echo ) >> "@R109@/boot/h12.out" 2>> "@H109@/v/h12.err"
    ( cd "@H109@/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env LD_PRELOAD="@CLKPRE@" RH104_CLOCK_FILE="@CLKF@" "@PHP@" -d log_errors=0 "@H107@/boot.php" "@PD@" "@DATA@"; echo ) >> "@R109@/boot/h12.out" 2>&1
    if [ -z "$_rh_k9" ]; then
      ( cd "@H109@/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env DN_VAULT_FILE="$_rh_v9" RH109_RANGE="@RANGE@" LD_PRELOAD="@CLKPRE@" RH104_CLOCK_FILE="@CLKF@" TMPDIR="@H109@/v" http_proxy= https_proxy= HTTP_PROXY= HTTPS_PROXY= NO_PROXY='*' "@PHP@" -d log_errors=0 "@H109@/rh109-seed.php" "@PD@" "@DATA@" '[{"op":"stray093_undo","keep":"@KEEP@","tag":"h12"}]'; echo ) >> "@R109@/boot/h12.out" 2>> "@H109@/v/h12.err"
    fi
    rm -f "$_rh_v9"
    echo "fired${_rh_k9:+:$_rh_k9}" >> "@SB@/part093touch109.fired"
  fi
HOOK
cat > "$SB/touch109sc.hook" <<'HOOK'
  if [ -f "@SB@/.sc109touch" ]; then
    rm -f "@SB@/.sc109touch"
    _rh_v9="@H109@/v/sc109-vault.json"; rm -f "$_rh_v9"
    if [ -f "@VAULT@" ]; then cp "@VAULT@" "$_rh_v9"; else printf '{}\n' > "$_rh_v9"; fi
    chown 1000:1000 "$_rh_v9"; chmod 600 "$_rh_v9"
    ( cd "@H109@/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env DN_VAULT_FILE="$_rh_v9" RH109_RANGE="@RANGE@" LD_PRELOAD="@CLKPRE@" RH104_CLOCK_FILE="@CLKF@" TMPDIR="@H109@/v" http_proxy= https_proxy= HTTP_PROXY= HTTPS_PROXY= NO_PROXY='*' "@PHP@" -d log_errors=0 "@H109@/rh109-seed.php" "@ROOT@" "@DATA@" '[{"op":"sc_add","keep":"@KEEP@","tag":"sc109touch"}]'; echo ) >> "@R109@/boot/sc109touch.out" 2>> "@H109@/v/sc109touch.err"
    rm -f "$_rh_v9"
    echo fired >> "@SB@/sc109touch.fired"
  fi
HOOK
# the touch hooks inserted in three asserted blocks (round 1 finding 7): A — H13 and H2′ — and C — H10′ — whatever H12's
# proof reads; B — H12 — between them only where both its readings held. thook109 BLOCK — one block, at the anchor, asserted
thook109() {
  python3 -I - "$SB/datebin/touch" "$1" "$SB" "$H109" "$H107" "$VAULT" "${PR109#+}" "$CLKPRE104" "$CLKF104" "$PHPBIN" "$(pinroot109)" "$DATA" "$KEEP109" "$R109" "$PD" "$STK109" "$MIG109P" <<'PY'
import sys
p, hook, sb, h109, h107, vault, rng, clkpre, clkf, php, root, data, keep, r109, pd, stk, mig = sys.argv[1:18]
for v in (sb, h109, h107, vault, clkpre, clkf, php, root, data, keep, r109, pd, stk):
    assert v.startswith('/') and '"' not in v and "'" not in v and '@' not in v, v
assert rng.isdigit() and len(rng) == 10, rng
assert mig.startswith('migrations/') and mig.endswith('.sql') and '"' not in mig and "'" not in mig and '@' not in mig, mig
s = open(p).read()
h = (open(hook).read().replace('@SB@', sb).replace('@H109@', h109).replace('@H107@', h107).replace('@VAULT@', vault).replace('@RANGE@', rng)
     .replace('@CLKPRE@', clkpre).replace('@CLKF@', clkf).replace('@PHP@', php).replace('@ROOT@', root)
     .replace('@DATA@', data).replace('@KEEP@', keep).replace('@R109@', r109).replace('@PD@', pd).replace('@STK@', stk).replace('@MIG@', mig))
assert '@' not in h, 'a placeholder left'
branch = 'if [ -n "${RH106_TOUCH:-}" ] && [ "${1:-}" = -c ] && [ "$#" -ge 2 ]; then\n'
anchor = '  for a in "${@:2}"; do case "$a" in -*) exec '
assert s.count(branch) == 1 and s.count(anchor) == 1, (s.count(branch), s.count(anchor))
assert s.count('.sc108touch') == 2 and s.count('.plant092touch107') == 2, 'the 107 and 108 touch hooks are not in place'
names = ('.o093touch', '.plant093touch109', '.part093touch109', '.part093keep109', '.sc109touch')
mine = [n for n in names if h.count(n)]
assert mine and all(s.count(n) == 0 for n in mine), ('already inserted', mine)
assert s.index(branch) < s.rindex('.sc108touch') < s.index(anchor), 'order before'
i = s.index(anchor)
s2 = s[:i] + h + s[i:]
assert len(s2) == len(s) + len(h) and s2.count(anchor) == 1 and s2.count(branch) == 1
assert all(s2.count(n) == h.count(n) for n in mine), 'counts'
assert s2.rindex('.sc108touch') < s2.index(mine[0]) and s2.rindex(mine[-1]) < s2.index(anchor), 'order after'
open(p, 'w').write(s2)
PY
}
thook109 "$SB/touch109.hook" || echo "datebin:touch109:A" >> "$SB/anchor-missing"
if [ "$H12OK109" = held ]; then thook109 "$SB/touch109h12.hook" || echo "datebin:touch109:H12" >> "$SB/anchor-missing"; fi
thook109 "$SB/touch109sc.hook" || echo "datebin:touch109:C" >> "$SB/anchor-missing"
TORD109="$(python3 -I -c 'import sys
s = open(sys.argv[1]).read()
o = [s.find(n) for n in sys.argv[2:]]
print("ordered" if all(x >= 0 for x in o) and o == sorted(o) else "order:" + ",".join(map(str, o)))' "$SB/datebin/touch" '.sc108touch' '.o093touch' '.plant093touch109' $( [ "$H12OK109" = held ] && echo '.part093touch109') '.sc109touch' 'for a in "${@:2}"; do case "$a" in -*) exec ' 2>/dev/null)"
rm -f "$SB/touch109h12.hook" "$SB/touch109sc.hook"
rm -f "$SB/touch109.hook"
: > "$SB/plant093touch109.fired"; : > "$SB/plant093touch109.refused"; : > "$SB/part093touch109.fired"; : > "$SB/sc109touch.fired"; : > "$SB/o093touch.fired"
: > "$R109/boot/h2.out"; : > "$R109/boot/h12.out"; : > "$R109/boot/sc109touch.out"
TCF109="$H109/touch.ctl"; : > "$TCF109"
touch109() { env PATH="$SB/datebin:$PATH" RH106_TOUCH=1 LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" touch -c "$TCF109"; }   # stamp_copy's touch, once
# the touch hooks' controls, 3767406 installed (no 093 file: nothing to apply). A boot may write the book, so H12 is read by
# its own table's presence (stray109) and H10′ against a digest taken after the boots: unarmed the touch changes nothing; H2′
# boots once and moves the clock 3 s, spent; H12 makes its table and drops only that table again, spent — with keep, the
# table stays, and the seed's undo drops it (stray093_undo drops the one table it made and restores nothing else: a
# whole-book put-back would undo the boot's 093 in N14); H10′ adds one row, sc_back puts the book back
stray109() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; python3 -I -c 'import sqlite3, sys
c = sqlite3.connect("file:%s?mode=ro" % sys.argv[1], uri=True, timeout=15); c.execute("PRAGMA query_only = ON")
n = c.execute("SELECT count(*) FROM sqlite_master WHERE type = '"'"'table'"'"' AND name = '"'"'idx_wph_conv'"'"'").fetchone()[0]
print("present" if n else "absent")' "$DATA/plugin.sqlite3" 2>/dev/null || echo unread; }   # stray109 — H12's table in the live book: present, absent or unread
SCB0_109="$(bookdig109)"; O0_109="$(head -n1 "$CLKF104")"
touch109; TA_109="$(grep -c . "$SB/plant093touch109.fired")$(grep -c . "$SB/part093touch109.fired")$(grep -c . "$SB/sc109touch.fired")$(grep -c . "$SB/o093touch.fired")|$( [ "$(bookdig109)" = "$SCB0_109" ] && echo same)|$(head -n1 "$CLKF104")"
armpl109; touch109
TB_109="$(grep -c . "$SB/plant093touch109.fired")|$( [ -e "$SB/.plant093touch109" ] && echo unspent || echo spent)|$(head -n1 "$CLKF104")|$(grep -c '^booted$' "$R109/boot/h2.out")"
SCB2_109="$(bookdig109)"; armsc109; touch109
SC1_109="$(grep . "$R109/boot/sc109touch.out" 2>/dev/null | tail -n1)"
TF_109="$(grep -c . "$SB/sc109touch.fired")|$(sd109 "$SC1_109" op)|$( [ "$(bookdig109)" != "$SCB2_109" ] && echo changed)"
SC2_109="$(seedk109 "$(pinroot109)" sc_back sc109touch)"
check "$(bash -n "$SB/datebin/touch" && echo parses)|$TORD109|$( [ "${#SCB0_109}" = 16 ] && echo read)|$TA_109|$TB_109|$TF_109|$(sd109 "$SC2_109" op)|$( [ "$(bookdig109)" = "$SCB2_109" ] && echo back)|$(kept109)|$(( $(n103 "$(grep -c . "$SB/sc108touch.fired")") - SF0_109 ))" \
      "parses|ordered|read|0000|same|$O0_109|1|spent|$(( O0_109 + 3 ))|1|1|sc_add|changed|sc_back|back|0|0" \
  "109-infra h the touch hooks H2′ and H10′ (built whatever H12's proof reads), $(inst_ver) installed: unarmed, nothing (no boot, the book and the clock as they were); H2′ boots the installed store once and moves the clock 3 s, spent; H10′ adds one _schema_checks row (sc_add), sc_back puts the book back; the blocks in order after 108's; nothing kept; 108's H10 never fired"
# H13's control (.o093touch, MAP-seed's): with $(inst_ver) installed there is no 093 file, so armed it refuses and keeps
# nothing; then the pin's 093 is put on disk for the control alone (asserted to be the pin's bytes), and each form fires
# once: comment — one comment line appended, every other byte the pin's; shape — idx_wph_due's column list changed, once;
# each time the file kept first in pk109's own place and put back by pb109 (same); the file then removed (left109 0)
O093F109="$PD/$MIG109P"
armo093 comment; touch109
TO1_109="$(tail -n1 "$SB/o093touch.fired")|$( [ -e "$SB/.o093touch" ] && echo unspent || echo spent)|$(stk109)|$( [ -e "$O093F109" ] && echo present || echo absent)"
cp -p "$(pin093_109)" "$O093F109"; chown 1000:1000 "$O093F109"
TO0_109="$(cmp -s "$(pin093_109)" "$O093F109" && echo pin)"
armo093 comment; touch109
TO2_109="$(tail -n1 "$SB/o093touch.fired")|$( [ "$(md5sum < "$O093F109" | cut -c1-32)" != "$PIN093MD5_109" ] && echo md5)|$(head -c "$(stat -c %s "$(pin093_109)")" "$O093F109" | cmp -s - "$(pin093_109)" && echo prefix)|$(( $(grep -c '' "$O093F109") - $(grep -c '' "$(pin093_109)") ))|$(stk109)|$(pb109 o093)|$(stk109)"
armo093 shape; touch109
TO3_109="$(tail -n1 "$SB/o093touch.fired")|$(grep -cF 'CREATE INDEX IF NOT EXISTS idx_wph_due ON wa_price_hi(due_at);' "$O093F109")|$(grep -cF 'CREATE INDEX IF NOT EXISTS idx_wph_due ON wa_price_hi(outcome, due_at);' "$O093F109")|$(stk109)|$(pb109 o093)|$(cmp -s "$(pin093_109)" "$O093F109" && echo pin)"
rm -f "$O093F109"
check "$TO1_109|$TO0_109|$TO2_109|$TO3_109|$(left109)|$(stk109)" "refused:absent|spent|0|absent|pin|fired:comment|md5|prefix|1|2|same|0|fired:shape|1|0|2|same|pin|0|0" \
  "109-infra h H13 (.o093touch, MAP-seed's) at stamp_copy's touch: with no 093 on disk it refuses and keeps nothing; on the pin's 093 (put there for the control alone) comment appends one line and changes the md5, every other byte the pin's; shape changes idx_wph_due's columns, once; each time the file kept first in pk109's place and put back the same; the file removed — none of $V109's files on disk"
: > "$SB/o093touch.fired"
# H12's controls (TC, TD, TE) — only where H12 was built: its table made and dropped again, spent; with keep the table
# stays and the seed's undo drops it (stray093_undo drops the one table it made and restores nothing else: a whole-book
# put-back would undo the boot's 093 in N14)
if [ "$H12OK109" = held ]; then
  armpt109; touch109
  TC_109="$(grep -c . "$SB/part093touch109.fired")|$( [ -e "$SB/.part093touch109" ] && echo unspent || echo spent)|$(stray109)|$(kept109)|$(grep -c '"op":"stray093"' "$R109/boot/h12.out")$(grep -c '"op":"stray093_undo"' "$R109/boot/h12.out")"
  armpt109 keep; touch109
  TD_109="$(tail -n1 "$SB/part093touch109.fired")|$( [ -e "$SB/.part093keep109" ] && echo unspent || echo spent)|$(stray109)"
  TD2_109="$(seedk109 "$PD" stray093_undo h12)"
  TE_109="$(sd109 "$TD2_109" op)|$(stray109)|$(kept109)"
  check "$TC_109|$TD_109|$TE_109|$(kept109)" "1|spent|absent|0|11|fired:keep|spent|present|stray093_undo|absent|0|0" \
    "109-infra h H12 at stamp_copy's touch (built: both its readings held): it makes its table through rh109-seed.php, boots, and drops that table again, spent; with keep the table stays and the seed's undo drops it; nothing kept"
else
  check "H12 not built: its proof did not hold ($H12OK109)" "H12 built" \
    "109-infra h H12's controls not run — H12 not built: its proof did not hold (the cases that need .part093touch109 and .part093keep109 record their own FAIL the same way, never a silent skip)"
fi
: > "$SB/plant093touch109.fired"; : > "$SB/part093touch109.fired"; : > "$SB/sc109touch.fired"; : > "$R109/boot/h2.out"; : > "$R109/boot/h12.out"; : > "$R109/boot/sc109touch.out"; rm -f "$TCF109"
# H11 — plans_500_nth, reused: 108's insertion is still in the stand-in's router; its control read again (S108H 1609–1615)
u99sp109() { ug102 -H "X-Auth-App-Key: $APPKEY99" "$U99_URL/api/v2.1/$1?limit=500"; }
u99_set 'plans_500_nth=2'; : > "$U99/requests.log"; : > "$U99/limits.log"
UN109="$(u99sp109 service-plans)|$(u99sp109 products)|$(u99sp109 service-plans)|$(u99sp109 service-plans)"
u99_set; : > "$U99/requests.log"; : > "$U99/limits.log"
check "$(grep -c 'plans_500_nth' "$U99/rh99-ucrm.php")|$UN109|$(u99sp109 service-plans)|$(u99_state_102)" "3|200|200|500|200|200|base" \
  "109-infra h H11 reused: the stand-in uCRM's router still holds plans_500_nth (108's insertion); with 2 set the second service-plans read answers 500, the first and third 200, a products read between not counted; its base state every read 200"
: > "$U99/requests.log"; : > "$U99/limits.log"

# ── 109-infra i — the weakened copies of 5.18.109's script (S108H 1618–1672, carried): each anchor the script's own text and a
# registered quoted text found once in it; each copy asserts its anchor once, its replacement once and the result, at
# $REPO/scripts/.NAME.sh; ancc109 the control of the controls. Its own control: a copy on a registered text parses, its
# anchor gone, its replacement once, and is removed; an unregistered text is named. ──
AN109="$SB/anchors109"; rm -rf "$AN109"; mkdir -p "$AN109"
ancreg109() { local k; for k in ${QTK109[@]+"${QTK109[@]}"}; do [ "${QT109[$k]}" = "$1" ] && [ "${QTN109[$k]}" = 1 ] && { echo "$k"; return 0; }; done; echo unregistered; return 1; }
anc109() { ancreg109 "$2" >/dev/null || echo "anc109:$1:unregistered" >> "$SB/anchor-missing"; printf '%s' "$2" > "$AN109/$1.a"; printf '%s' "$3" > "$AN109/$1.b"; }   # anc109 KEY "$(qtv109 QKEY)" REPLACEMENT
weak109() {   # weak109 NAME KEY… — a copy of the script in the clone's scripts/ with each KEY's anchor replaced, asserted; prints its path
  local name="$1" k dst="$REPO/scripts/.$1.sh"; shift
  cp "$DEPLOY109" "$dst"
  for k in "$@"; do
    python3 -I - "$dst" "$AN109/$k.a" "$AN109/$k.b" <<'PY' || echo "weak109:$k" >> "$SB/anchor-missing"
import sys
f, fa, fb = sys.argv[1:4]
s = open(f, encoding='utf-8').read(); a = open(fa, encoding='utf-8').read(); b = open(fb, encoding='utf-8').read()
assert a and a != b and s.count(a) == 1, (a[:70], s.count(a))
s2 = s.replace(a, b, 1)
assert s2.count(b) == 1 + s.count(b) and len(s2) == len(s) - len(a) + len(b) and (a in b or s2.count(a) == 0)
open(f, 'w', encoding='utf-8').write(s2)
PY
  done
  bash -n "$dst" 2>/dev/null || echo "weak109:$name:syntax" >> "$SB/anchor-missing"
  ! cmp -s "$dst" "$DEPLOY109" || echo "weak109:$name:unchanged" >> "$SB/anchor-missing"
  echo "$dst"
}
ancc109() {
  python3 -I - "$DEPLOY109" "$AN109" <<'PY'
import os, sys
s = open(sys.argv[1], encoding='utf-8').read(); d = sys.argv[2]
keys = sorted(f[:-2] for f in os.listdir(d) if f.endswith('.a'))
bad = [k for k in keys if (lambda a, b: not a or a == b or s.count(a) != 1)(open(os.path.join(d, k + '.a'), encoding='utf-8').read(), open(os.path.join(d, k + '.b'), encoding='utf-8').read())]
print('%d|%d|%s' % (len(bad), len(keys), ','.join(bad) or '-'))
PY
}
mutant109() {   # mutant109 NAME KEY… -- RUNNER-ARGS… — a weakened copy run once by run109c, its output in MUT109 (kept apart in mutants/), the copy removed after
  local name="$1" k=() mw; shift
  while [ $# -gt 0 ] && [ "$1" != -- ]; do k+=("$1"); shift; done; [ "${1:-}" = -- ] && shift
  mw="$(weak109 "$name" "${k[@]}")"
  MUT109="$(R109_MUTANT_OUT=1 run109c --script "$mw" "$@")"; MUTT109="$(last109)"; MUTRC109="$(rc109)"
  rm -f "$mw"
}
WK0_109="$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")"
anc109 zz109ctl "$(qtv109 inf109.rolltail)" "RH109SECRET-weak-control"
WKP109="$(weak109 zz109ctl zz109ctl)"
WKR109="$(bash -n "$WKP109" 2>/dev/null && echo parses)|$(grep -cF -- "$(qtv109 inf109.rolltail)" "$WKP109")|$(grep -c 'RH109SECRET-weak-control' "$WKP109")|$(cmp -s "$WKP109" "$DEPLOY109" && echo same || echo weakened)"
rm -f "$WKP109" "$AN109/zz109ctl.a" "$AN109/zz109ctl.b"
check "$( [ "$(ancreg109 "$(qtv109 inf109.rolltail)")" != unregistered ] && echo registered)|$(ancreg109 'RH109SECRET-not-a-registered-text')|$WKR109|$(ancc109)|$(( $(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)") - WK0_109 ))|$(wleft108)" \
      "registered|unregistered|parses|0|1|weakened|0|0|-|0|0:1" \
  "109-infra i the weakened copies: an anchor is a registered text found once (an unregistered one is named); a copy on one parses, its anchor gone and its replacement once, and is removed — no anchor missing, no copy left, no anchor set"

# ── The snapshot S0 and the reset (MAP-rehearse §3.4; S108H 1674–1720). snap109 is taken once, by 109-pre at its end: the
# book with its store row (dsnap104: the data folder and the vault), migration.log and the three config files, the stand-in
# uCRM's base.json and state.json (the products and plans 109-pre plants), and the sales folder's fw-wording kept copy
# (absent at S0; fw-wording.sh keeps one on its first write and never overwrites it — MAP-seed FX-6). ──
SNAP109="$R109/snap/pre"
snap109() {
  rm -rf "$SNAP109"; mkdir -p "$SNAP109"; chmod 700 "$SNAP109"; dsnap104 pre109 >/dev/null 2>&1
  local f; for f in "$DATA/migration.log" "$DATA/config.json" "$DATA/kyc_config.json" "$PD/data/config.json" "$U99/base.json" "$U99/state.json" "$SALES104/fw-wording-kept.json"; do
    printf '%s\n' "$f" >> "$SNAP109/paths"
    if [ -e "$f" ]; then cp -p "$f" "$SNAP109/$(sha256sum <<<"$f" | cut -c1-16)"; sha256sum < "$f" | cut -c1-64 >> "$SNAP109/shas"; else echo absent >> "$SNAP109/shas"; fi
  done
}
snapeq109() {
  local i=0 f w out=""
  while IFS= read -r f; do i=$((i+1)); w="$(sed -n "${i}p" "$SNAP109/shas")"
    if [ "$w" = absent ]; then [ -e "$f" ] && out="$out,${f##*/}:present"; else [ "$(sha256sum < "$f" 2>/dev/null | cut -c1-64)" = "$w" ] || out="$out,${f##*/}"; fi
  done < "$SNAP109/paths"
  echo "${out#,}" | sed 's/^$/same/'
}
# ── F16's per-case rule, the plumbing (decided, round 3; FIXTURES F16 "Every case after S0"). From S0 on both follow-up
# switches are ON (production's RD14), so a master pass may open, draft and SEND a follow-up through the Evolution stand-in.
# Every master pass from S0 on is therefore bracketed BY CONSTRUCTION, never by each case remembering: at 109-pre12, once S0
# is taken, master104 — the chain's, which master106 and every other pass call — is wrapped once (mwrap109), so that each
# pass writes one line into $MPL109 — before it: fuwin109's window (win, cand, later, open, opendue, approved, approvedlive)
# and evo_calls; after it: master's exit status and evo_calls again. A file, because master104 is called inside $( … ), where
# no check can count. mpcheck109 asserts every pass recorded since its last reading: no candidate, no open follow-up due, no
# approved draft on a live conversation before it, and the Evolution stand-in not called by it — unless the case declared
# F16's option (c) for that pass (evoexp109), when the candidates and the calls are exactly its declared count. reset109
# reads it every time (no pass outlives the case that made it), and 109-10 last (evoz109).
# A case that brings an inbound message (a direction 'in' row: ConversationService::storeMessage moves last_customer_at)
# names ONE of F16's three options in its heading, before it is built — none of MAP-rehearse §6's cases does (FIXTURES F16's
# table; partH names each step's):
#   (a) within the schedule — every pass before its message's time + FollowUpPolicy::SCHEDULE[1]: mpcheck109 after each
#       pass (cand 0); its own conversations are the pass's later= (mplast109 later);
#   (b) aged out — fuage109 TAG NN… (its own numbers; refused where anything else lies in the window) before the pass that
#       could act, and fuageback109 TAG as its last act before reset109, no pass between;
#   (c) asserted — evoexp109 TAG N NN… before the pass (its N conversations by their numbers of 109's range, one each):
#       that pass must find exactly N candidates and send N — the Evolution stand-in called N times by it (REQUESTS PER
#       SEND NOT ESTABLISHED: one is assumed until the first (c) case measures it, and any other count FAILs there, loudly)
#       — and leave each of those conversations' follow-up row SENT (round 4: fusent109, read by mpost109 right after the
#       pass — N sends on their follow-ups since the pass began, N follow-ups whose last_sent_at is the pass's; asserted by
#       mpcheck109); the line "TAG N" goes into $EVX109, whose sum 109-10's Evolution reading expects (evoz109). The
#       follow-up then stays open with its next stage's due_at: the sending pass is the case's LAST before reset109, or the
#       case ages those conversations out (b) before another pass, or declares the next stage as another (c) — a later
#       pass otherwise finds opendue >= 1 and FAILs (mpcheck109).
# A case that brings an inbound message only to see Part E answer it (the stand-in's webhook) causes a reply through
# Evolution outside every run and every master pass: it declares it with evoout109 TAG N ("TAG N run" into $EVX109 — a
# run-like call of the case's, never a follow-up send; round 4) and asserts its own delta (evo_calls before and after,
# idle104 between); it still names its option above for any pass after it. A follow-up job run OUTSIDE master104 (a cron
# file through dk104 exec, tools/sales_followup.php) is bracketed by mpre109 LABEL before it and mpost109 RC after it, as
# master104's wrapper does, so that mpcheck109 asserts it like any pass.
MPL109="$R109/mpass109.log"; EVX109="$R109/evo-expected.txt"
mpre109() {   # mpre109 LABEL — one pass's "before", into $MPL109 (no check: inside $( … ) nothing counts); consumes a declared (c):
              # its count, its tag and its conversations' phones (round 4), with the pass's start on the clock (MPAT109, MPH109)
  local w x="0 - -"
  w="$(fuwin109)"
  if [ -f "$R109/mpass109.expect" ]; then x="$(cat "$R109/mpass109.expect")"; rm -f "$R109/mpass109.expect"; fi
  MPAT109="$(fnow104)"; MPH109="$(cut -d' ' -f3 <<<"$x")"
  printf 'label=%s at=%s e0=%s win=%s cand=%s later=%s open=%s opendue=%s approved=%s approvedlive=%s expect=%s etag=%s phones=%s' \
    "$(printf '%s' "$1" | tr -c 'A-Za-z0-9._-' '_' | cut -c1-60)" "$MPAT109" "$(evo_calls)" "$(kv109 "$w" win)" "$(kv109 "$w" cand)" "$(kv109 "$w" later)" \
    "$(kv109 "$w" open)" "$(kv109 "$w" opendue)" "$(kv109 "$w" approved)" "$(kv109 "$w" approvedlive)" "$(cut -d' ' -f1 <<<"$x")" "$(cut -d' ' -f2 <<<"$x")" "${MPH109:--}" >> "$MPL109"
}
mpost109() {   # mpost109 RC — the same line's "after": master's exit status, Evolution's count, and after a pass that declared (c)
               # the case's own follow-up sends since the pass began (fusent109: sends= fus=), else sends=- fus=-
  local f="sends=- fus=-"
  if [ -n "${MPH109:-}" ] && [ "$MPH109" != - ]; then
    f="$(fusent109 "${MPAT109:-0}" "$MPH109")"
    case "$f" in 'fusent=read '*) f="${f#fusent=read }" ;; *) f="sends=unread fus=unread" ;; esac
  fi
  MPH109=""
  printf ' rc=%s e1=%s %s\n' "${1:-none}" "$(evo_calls)" "$f" >> "$MPL109"
}
mplast109() { tail -n1 "$MPL109" 2>/dev/null | tr ' ' '\n' | sed -n "s/^${1:-label}=//p"; }   # mplast109 FIELD — the latest pass's reading of FIELD
mwrap109() {   # mwrap109 — master104 wrapped ONCE (from S0 on): the chain's own kept whole as master104_s0, the wrapper its one caller
  local src
  declare -F master104_s0 >/dev/null && return 0
  src="$(declare -f master104)" || return 1
  case "$src" in "master104 () "*) ;; *) return 1 ;; esac
  eval "master104_s0 ${src#master104 }" || return 1
  master104() { local r; mpre109 "$1"; r="$(master104_s0 "$@")"; mpost109 "$r"; printf '%s\n' "$r"; }
}
evoexp109() {   # evoexp109 TAG N NN… — F16 option (c), declared before the one pass that sends: N candidates, N sends, and the
                # case's N conversations (NN… its own numbers, one each, all different) each left with its follow-up row sent
                # (round 4: read by mpost109, asserted by mpcheck109); "TAG N" into $EVX109
  local t="${1:-}" n="${2:-}" p ph=""
  case "$n" in ''|*[!0-9]*|0) echo "evoexp109:$t:$n" >> "$SB/anchor-missing"; return 1 ;; esac
  shift 2
  [ "$#" = "$n" ] && [ "$(printf '%s\n' "$@" | sort -u | grep -c .)" = "$n" ] || { echo "evoexp109:$t:phones:$#:$n" >> "$SB/anchor-missing"; return 1; }
  for p in "$@"; do case "$p" in [0-9][0-9]) ph="$ph,$(ph109 "$p" | tr -cd '0-9')" ;; *) echo "evoexp109:$t:$p" >> "$SB/anchor-missing"; return 1 ;; esac; done
  [ ! -e "$R109/mpass109.expect" ] || { echo "evoexp109:$t:declared-twice" >> "$SB/anchor-missing"; return 1; }
  printf '%s %s %s\n' "$n" "$(tag106 "$t")" "${ph#,}" > "$R109/mpass109.expect"
  printf '%s %s\n' "$(tag106 "$t")" "$n" >> "$EVX109"
}
evoout109() {   # evoout109 TAG N — round 4: a reply through Evolution the case caused OUTSIDE every run and every master pass (the
                # stand-in's webhook, to see Part E answer): "TAG N run" into $EVX109 — a run-like call of the case's, never a
                # follow-up send, summed by evoz109 apart; the case asserts its own delta (evo_calls before and after, idle104)
  case "${2:-}" in ''|*[!0-9]*|0) echo "evoout109:${1:-}:${2:-}" >> "$SB/anchor-missing"; return 1 ;; esac
  printf '%s %s run\n' "$(tag106 "$1")" "$2" >> "$EVX109"
}
mpcheck109() {   # mpcheck109 LABEL — every master pass recorded since the last reading asserted, one check a pass; a (c) declared but never consumed FAILs
  local seen n=0 l x t xs
  [ -n "${EVOS0_109:-}" ] || return 0   # before S0 no pass is bracketed (109-pre6d brackets its own)
  seen="$(n103 "$(cat "$R109/mpass109.checked" 2>/dev/null)")"
  while IFS= read -r l; do
    n=$((n + 1)); [ "$n" -gt "$seen" ] || continue
    x="$(n103 "$(kv109 "$l" expect)")"; t="$(kv109 "$l" etag)"; xs="$x"; [ "$x" != 0 ] || xs=-
    check "$(kv109 "$l" cand)|$(kv109 "$l" opendue)|$(kv109 "$l" approvedlive)|$(( $(n103 "$(kv109 "$l" e1)") - $(n103 "$(kv109 "$l" e0)") ))|$(kv109 "$l" rc)|$(kv109 "$l" sends)|$(kv109 "$l" fus)" "$x|0|0|$x|0|$xs|$xs" \
      "$1 F16 master pass $(kv109 "$l" label) (the ${n}th since S0$( [ "$x" != 0 ] && echo ", option (c) of $t: $x follow-up(s) declared")): before it $( [ "$x" != 0 ] && echo "exactly the case's own $x candidate(s)" || echo "no candidate") by the scan's own SQL, no open follow-up due, no approved draft on a live conversation; the Evolution stand-in called $( [ "$x" != 0 ] && echo "exactly $x time(s) (one request a send: NOT ESTABLISHED until a (c) case measures it)" || echo "not at all") by the pass; master's exit status 0; $( [ "$x" != 0 ] && echo "after it each of the case's $x conversation(s) with its follow-up row SENT by it (fusent109: $x send(s), $x follow-up(s) last sent in the pass)" || echo "no send read (no (c) declared)")"
  done < <(cat "$MPL109" 2>/dev/null)
  echo "$n" > "$R109/mpass109.checked"
  if [ -e "$R109/mpass109.expect" ]; then
    check "declared-unused:$(cat "$R109/mpass109.expect" | tr ' ' ':')" "none" "$1 F16 option (c): a declared follow-up send was consumed by a master pass (evoexp109 before the pass, never left over)"
    rm -f "$R109/mpass109.expect"
  fi
}
fuage109() {   # fuage109 TAG NN… — F16 option (b): the case's own conversations, by its own numbers, aged out of the window (kept first); FUAGE109 the answer
  local t="$1" p ph=""; shift
  for p in "$@"; do case "$p" in [0-9][0-9]) ph="$ph,\"$p\"" ;; *) echo "fuage109:$t:$p" >> "$SB/anchor-missing"; return 1 ;; esac; done
  FUAGE109="$(seedk109 "$BASE109" fu_age "$t" "\"beyond_h\":48,\"phones\":[${ph#,}],\"jobs_root\":\"$PD\"")"
  check "$(sd109 "$FUAGE109" op)|$(sd109 "$FUAGE109" fuage)|$(sd109 "$FUAGE109" phones)|$(sd109 "$FUAGE109" win)|$(sd109 "$FUAGE109" openwin)|$(sd109 "$FUAGE109" approvedlive)|$(seedcode109 "$FUAGE109")" \
        "fu_age|aged|$(IFS=,; echo "$*")|0|0|0|" \
    "$t F16 option (b): the case's own conversation(s) — $# number(s) of 109's range — aged out of followup_scan's window by rh109-seed.php fu_age (kept first; refused where anything else lies in it), so that no pass of the case can open a follow-up on them"
}
fuageback109() {   # fuageback109 TAG — option (b)'s undo: the case's last act before reset109, no master pass between
  local b; b="$(seedk109 "$BASE109" fu_age_back "$1")"
  check "$(sd109 "$b" op)|$(sd109 "$b" kept_files)|$(seedcode109 "$b")" "fu_age_back|0|" \
    "$1 F16 option (b) undone as the case's last act before reset109: the book put back (fu_age_back), nothing left kept under its tag"
}
evoz109() {   # evoz109 LABEL — 109-10's Evolution reading from S0 on (round 3): every pass asserted first; then the calls OUTSIDE every run
              # since S0 equal the sum of $EVX109's counts (0 where it holds no line), and every line of it well formed
  local all runs exp expf expr f t
  mpcheck109 "$1"
  all=$(( $(n103 "$(evo_calls)") - $(n103 "${EVOS0_109:-}") ))
  runs="$(for f in "$R109"/evo/run-*.n; do [ -f "$f" ] || continue; t="${f##*/run-}"; t="${t%.n}"; case "$t" in ''|*[!0-9]*) continue ;; esac
            [ "$((10#$t))" -gt "$(n103 "${RUNS0_109:-}")" ] && cut -d' ' -f1 "$f"; done | awk '{s += $1} END {print s + 0}')"
  exp="$(awk '(NF == 2 || (NF == 3 && $3 == "run")) && $2 ~ /^[0-9]+$/ {s += $2} END {print s + 0}' "$EVX109" 2>/dev/null)"
  expf="$(awk 'NF == 2 && $2 ~ /^[0-9]+$/ {s += $2} END {print s + 0}' "$EVX109" 2>/dev/null)"
  expr="$(awk 'NF == 3 && $3 == "run" && $2 ~ /^[0-9]+$/ {s += $2} END {print s + 0}' "$EVX109" 2>/dev/null)"
  check "$(( all - $(n103 "$runs") ))|$(awk '!((NF == 2 || (NF == 3 && $3 == "run")) && $2 ~ /^[0-9]+$/)' "$EVX109" 2>/dev/null | grep -c .)|$( [ -n "${EVOS0_109:-}" ] && echo s0)" "$(n103 "$exp")|0|s0" \
    "$1 Evolution from S0 on (F16, rounds 3 and 4): $all call(s) since S0, $(n103 "$runs") of them inside runs; outside every run exactly what the cases declared in $EVX109 ($(grep -c . "$EVX109" 2>/dev/null) line(s), each 'TAG N' or 'TAG N run'): $(n103 "$expf") follow-up send(s) (option (c), evoexp109) and $(n103 "$expr") reply(ies) the cases caused through the stand-in's webhook (evoout109) — any other is a FAIL, its master pass named by mpcheck109's own line"
}
reset109() {   # reset109 LABEL — S0 from anywhere (MAP-rehearse §3.4): 3767406 installed as Git has it (B109, the script's baseline), the
               # repair's backups beside the book moved to the case folder and said (drest104 replaces the data folder whole), the
               # snapshot back (the book by drest104, the files and the stand-in's state by sha256), keep entries a case left moved aside
               # (said), the deploy's records moved aside, the quarantine's --check; then a 5.18.109 --check that asks nothing: the
               # record names the baseline, 092 on disk at the pin's sha256, NO 093 file (left109 0), the snapshot's files, the stand-in
               # at its base, no trigger left, nothing kept; MG-G1 093 absent, NS-G1 and EVU-G1 ok, EVU-N1 noted, SA's notes as the
               # snapshot's plans give them, the "will be asked" sentence and no attestation prompt; GO, nothing changed. RESET109_OUT
  local lab="$1" i f o dr kp d sa sae tids rb fw
  [ -s "$SNAP109/paths" ] || { check "nosnap" "snap109" "$lab reset109: 109-pre's snapshot is taken first"; return 1; }
  [ "$P108" = "$B109" ] || { check "P108:$P108" "B109:$B109" "$lab reset109 installs the script's baseline, the chain's P108"; return 1; }
  install_commit "$B109" >/dev/null 2>&1; chown -R 1000:1000 "$PD" 2>/dev/null
  d="$R109/case/$(tag106 "$lab")"; rb="$(find "$DATA" -maxdepth 1 -name 'repair-093-before-*' 2>/dev/null | grep -c .)"
  if [ "$rb" != 0 ]; then mkdir -p "$d/repair-backups"; find "$DATA" -maxdepth 1 -name 'repair-093-before-*' -exec mv -t "$d/repair-backups/" {} +
    echo "  note  RH-NOTE $lab: reset109 found $rb repair-093 backup(s) beside the book; moved, for the record, to $d/repair-backups"; fi
  dr="$(drest104 pre109 2>/dev/null)"
  i=0; while IFS= read -r f; do i=$((i+1))
    if [ "$(sed -n "${i}p" "$SNAP109/shas")" = absent ]; then rm -f "$f"; else cp -p "$SNAP109/$(sha256sum <<<"$f" | cut -c1-16)" "$f"; fi
  done < "$SNAP109/paths"
  rm -f "$U99"/flip-seen-*
  kp="$(kept109)"
  if [ "$kp" != 0 ]; then mkdir -p "$d/kept-superseded"; find "$KEEP109" -mindepth 1 -maxdepth 1 -exec mv -t "$d/kept-superseded/" {} +
    echo "  note  RH-NOTE $lab: reset109 found $kp kept entr(y/ies) a case did not put back; the snapshot superseded them (moved, for the record, to $d/kept-superseded)"; fi
  tidy109 "$lab"; qcheck106 "$lab q"
  tids="$(kv109 "$(uplans109 "$U99/base.json")" trueids)"
  fresh109; o="$(run109c --check)"; RESET109_OUT="$o"
  if [ "${tids:--}" = "-" ]; then sa="$(has "$o" "$(qtv109 inf109.okp)$(qtv109 inf109.sag1zero)")"; sae=yes
  else sa="$(has "$o" "$(qtv109 inf109.satrue)$tids)")$(has "$o" "$(qtv109 inf109.okp)$(qtv109 inf109.sag1none)")"; sae=yesyes; fi
  check "$(tail -n1 "$PD/.deployed-commit" | tr -cd '0-9a-f')|$dr|$(sha256sum < "$PD/migrations/092_wa_no_ai.sql" 2>/dev/null | cut -c1-64)|$( [ -e "$PD/$MIG109P" ] && echo 093file || echo no093)|$(left109)|$(snapeq109)|$(u99_state_102)|$(LEFT109)|$(kept109)|$(stk109)|$(has "$o" "$(qtv109 inf109.okp)$(qtv109 inf109.mg1abs)")|$(has "$o" "$(qtv109 inf109.okp)$(qtv109 inf109.nsg1)$(qtv109 inf109.nsok)")|$(has "$o" "$(qtv109 inf109.okp)$(qtv109 inf109.evug1) $(qtv109 inf109.evuok)")|$(has "$o" "$(qtv109 inf109.notep)$(qtv109 inf109.evun1)")|$(has "$o" "$(qtv109 inf109.notep)$(qtv109 inf109.saplans)")|$sa|$(checkgo109 "$o")" \
        "$B109|same|$PIN092SHA109|no093|0|same|base|none|0|0|yes|yes|yes|yes|yes|$sae|yesyesnonono0|0|0|samekey|0" \
    "$lab S0 the reset: $B109 installed as Git has it (its record), 092 on disk at the pin's sha256 and no 093 file (none of $V109's added files), 109-pre's snapshot back — the book, the files, the stand-in uCRM's state, the fw-wording kept copy absent — no trigger, nothing kept; a $V109 --check reads MG-G1 093 absent (a first deploy), NS-G1 and EVU-G1 ok, EVU-N1 noted, SA's notes as the snapshot's plans give them (archived exactly true: ${tids:--}), the \"No Auto Reply\" question named as one the deploy will ask and not asked, GO with nothing changed"
  # F16's per-case rule (round 3): S0's follow-up window empty again, under the clock as the case left it — so no case's
  # conversation reaches the next case; then every master pass the case ran asserted (mpcheck109). A helper that puts S1
  # back (build step 3) makes the same two readings.
  fw="$(fuwin109)"
  check "$(kv109 "$fw" win)|$(kv109 "$fw" cand)|$(kv109 "$fw" openwin)|$(kv109 "$fw" opendue)|$(kv109 "$fw" approvedlive)|$(kv109 "$fw" sql)" "0|0|0|0|0|same" \
    "$lab fw S0's follow-up window empty (rh109q.py fuwin, under the clock as the case left it): no conversation in it, no candidate by the scan's own SQL, no open follow-up live or due, no approved draft on a live conversation (F16)"
  mpcheck109 "$lab mp"
}

# ── 109-infra j — 109's own numbers (+2567001090NN) proved free here, never assumed (S108H 1722–1736, one release on): no
# harness of this checkout (5.18.109's own folder aside), no test or fixture, nothing in the pin's or the baseline's tree in
# Git, no file of the sandbox's data folders or records, neither pattern file — each reading's control 106's range (RXC109 above). ──
sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
NH109="$(grep -rlE --exclude-dir=deploy-5.18.109 "$RX109" "$H109_ROOT/scripts/harness" 2>/dev/null | wc -l | tr -d ' ')"
NHC109="$(grep -rlE --exclude-dir=deploy-5.18.109 "$RXC109" "$H109_ROOT/scripts/harness" 2>/dev/null | wc -l | tr -d ' ')"
NT109="$(if [ -d "$H109_ROOT/$P/tests" ]; then grep -rlE "$RX109" "$H109_ROOT/$P/tests" 2>/dev/null | wc -l | tr -d ' '; else echo notests; fi)"
NG109="$(for c109 in "$P109F" "$B109F"; do git -C "$REPO" grep -lE "$RX109" "$c109" -- 2>/dev/null | wc -l | tr -d ' '; done | paste -sd, -)"
NGC109="$(git -C "$REPO" grep -lE "$RXC109" HEAD -- scripts/harness 2>/dev/null | wc -l | tr -d ' ')"
ND109="$(grep -rlaE "$RX109" "$DATA" "$PD/data" "$RECS" 2>/dev/null | wc -l | tr -d ' ')"
NDC109="$(grep -rlaE "$RXC108" "$DATA" 2>/dev/null | wc -l | tr -d ' ')"   # the data reading's control: 106's range (S108H's RXC108), which 108-pre9 found in the data folder
NP109="$(cat "$NAMES104" "$FORMS108" 2>/dev/null | grep -cE "$RX109")"
check "$NH109|$( [ "$(n103 "$NHC109")" -ge 1 ] && echo read)|$NT109|$NG109|$( [ "$(n103 "$NGC109")" -ge 1 ] && echo read)|$ND109|$( [ "$(n103 "$NDC109")" -ge 1 ] && echo read)|$NP109" "0|read|0|0,0|read|0|read|0" \
  "109-infra j 109's own numbers ($PR109<NN>) proved free: in no harness ($NHC109 file(s) of 106's range found by the same reading), no test or fixture of this checkout, nowhere in the pin's or the baseline's tree in Git (106's range in the clone's own harness at HEAD: $NGC109), no file of the sandbox's data or records ($NDC109 file(s) of 106's range found in the data folder by the same reading), and in neither pattern file"
# ── 109-infra k — the 100 numbers beside the chain's, in their written forms (S108H 1737–1744) ──
for i109 in $(seq -w 0 99); do n109="$(ph109 "$i109")"; grep -qxF -- "$n109" "$NAMES104" || printf '%s\n' "$n109" >> "$NAMES104"; done
{ cat "$R108/phones108.txt" 2>/dev/null; for i109 in $(seq -w 0 99); do ph109 "$i109"; done; } | grep . | sort -u > "$R109/phones109.txt"
FORMS109="$R109/forms109.pat"; PH4_109="$(q105 phones4 "$R109/phones109.txt" "$FORMS109")"
NM109F="$R109/names109.pat"; { cat "$NM108F" 2>/dev/null; echo 'RH109SECRET-'; } | grep . | sort -u > "$NM109F"; chmod 600 "$NM109F"
check "$(kv109 "$PH4_109" n)|$( [ "$(kv109 "$PH4_109" forms)" = "$(( 5 * $(n103 "$(kv109 "$PH4_109" n)") ))" ] && echo five)|$(stat -c %a "$FORMS109")|$(grep -cxF 'RH109SECRET-' "$NM109F")|$(grep -cxF 'RH108SECRET-' "$NM109F")|$(grep -cE "$RX109" "$NAMES104")" \
      "$(( $(tr -cd '0-9\n' < "$R108/phones108.txt" 2>/dev/null | grep -E '^256[0-9]{9}$' | sort -u | grep -c .) + 100 ))|five|600|1|1|100" \
  "109-infra k the 100 numbers of 109's range beside 108's and the chain's, each in its four written forms and its last nine digits, into a 0600 pattern file; RH109SECRET- added to the names pattern beside RH108SECRET-; the 100 appended to the chain's names pattern"

# ── 109-infra l — the pin's 092 read from Git's tree, unchanged (S108H 1746–1753); l′ — the pin's 093: its sha256 the
# script's MIG109_SHA, its md5 the script's MIG109_LAST_MD5, its _schema_checks count the script's MIG109_SC (6), each read
# from the script, never typed; 093 the one migration in the delta; not on disk under 3767406 (MAP-rehearse §2 1746–1754). ──
NAS109="$(sv109 "" NA_SENTINEL_1)"
SC093_109="$(sv109 "" MIG109_SC)"; SC093_109="${SC093_109##*:}"
check "$(grep -oE "$(qtv109 inf109.mig107sha)[0-9a-f]{64}" "$DEPLOY109" | head -1 | sed 's/^.*"//')|$(grep -oE "$(qtv109 inf109.mig107md5)[0-9a-f]{32}" "$DEPLOY109" | head -1 | sed 's/^.*"//')|$(sha256sum < "$PD/migrations/092_wa_no_ai.sql" 2>/dev/null | cut -c1-64)|$( [ -n "$NAS109" ] && [ "$NAS109" = "$NAS108" ] && echo carried)" \
      "$PIN092SHA109|$PIN092MD5_109|$PIN092SHA109|carried" \
  "109-infra l the pin's 092 from Git's tree: its sha256 the script's MIG107_SHA, its md5 its MIG107_LAST_MD5; 5.18.108's installed 092 the pin's bytes; NA-CA1's sentinel carried"
check "$(grep -oE 'MIG109_SHA="[0-9a-f]{64}"' "$DEPLOY109" | head -1 | grep -oE '[0-9a-f]{64}')|$(grep -oE 'MIG109_LAST_MD5="[0-9a-f]{32}"' "$DEPLOY109" | head -1 | grep -oE '[0-9a-f]{32}')|$SC093_109|$(git -C "$REPO" diff --name-only --diff-filter=A "$B109F" "$P109F" -- "$P/migrations" | grep -c .)|$( [ -e "$PD/$MIG109P" ] && echo ondisk || echo absent)|$(kv109 "$(ledger109)" mig093)" \
      "$PIN093SHA109|$PIN093MD5_109|6|1|absent|0" \
  "109-infra l′ the pin's 093 from Git's tree: its sha256 the script's MIG109_SHA, its md5 its MIG109_LAST_MD5, its _schema_checks count $SC093_109 (MIG109_SC), each read from the script; the one migration in the delta; not on disk and not in the ledger under $(inst_ver)"

# ── 109-infra m — the EXIT trap: this release's triggers and stand-in state first, then the chain's own cleanup (the trap as the
# chain set it, or as a development runner restored it); the stand-in uCRM's state back to its base, so a real catalogue name
# planted for a case never outlives it; the blocker removed where it is the hook's; H12's stray table dropped where present;
# the 0600 names files (MAP-rehearse §2 1755–1835). ──
cleanup109() {
  local k
  [ -n "${SB:-}" ] && rm -f "$SB/web/.redirect109" "$SB/web/.noboot109" "$SB/.rbfail109" "$SB/.rbfail109.seen" "$SB/.dhfail109" "$SB/.sc109touch" \
                            "$SB/.plant093touch109" "$SB/.part093touch109" "$SB/.part093keep109" "$SB/.o093touch" "$SB/.noowner109"
  [ -n "${DHB109:-}" ] && dhunblock109 >/dev/null 2>&1
  # H13's changed 093 file put back where its keep is still there (pb109: the bytes, owner and mode it had)
  [ -n "${STK109:-}" ] && [ -e "$STK109/o093.path" ] && declare -F pb109 >/dev/null && pb109 o093 >/dev/null 2>&1
  # the two plants of the live book a case must take away itself: H12's stray table (seed's stray093_undo, its keep "h12"),
  # F17c's trigger (p093trg_undo, its keep "p093"); then, where either still stands, the same guarded Python drops exactly
  # that object — the table only as a TABLE (never 093's own index of that name), the trigger only as a trigger
  if [ -n "${DATA:-}" ] && [ -f "$DATA/plugin.sqlite3" ]; then
    k="$(python3 -I -c 'import sqlite3, sys
c = sqlite3.connect("file:%s?mode=ro" % sys.argv[1], uri=True, timeout=15)
t = c.execute("SELECT count(*) FROM sqlite_master WHERE type = '"'"'table'"'"' AND name = '"'"'idx_wph_conv'"'"'").fetchone()[0]
g = c.execute("SELECT count(*) FROM sqlite_master WHERE type = '"'"'trigger'"'"' AND name = '"'"'rh109_p093'"'"'").fetchone()[0]
print("%d%d" % (t, g))' "$DATA/plugin.sqlite3" 2>/dev/null)"
    if declare -F seedk109 >/dev/null; then
      [ "${k:0:1}" != 1 ] || seedk109 "$PD" stray093_undo h12 >/dev/null 2>&1
      [ "${k:1:1}" != 1 ] || seedk109 "$PD" p093trg_undo p093 >/dev/null 2>&1
    fi
    python3 -I -c 'import sqlite3, sys
c = sqlite3.connect(sys.argv[1], timeout=15)
if c.execute("SELECT count(*) FROM sqlite_master WHERE type = '"'"'table'"'"' AND name = '"'"'idx_wph_conv'"'"'").fetchone()[0]:
    c.execute("DROP TABLE idx_wph_conv")
if c.execute("SELECT count(*) FROM sqlite_master WHERE type = '"'"'trigger'"'"' AND name = '"'"'rh109_p093'"'"'").fetchone()[0]:
    c.execute("DROP TRIGGER rh109_p093")
c.commit()' "$DATA/plugin.sqlite3" >/dev/null 2>&1
  fi
  [ -n "${H109:-}" ] && rm -rf "$H109/fucopy" "$H109"/h12p-* "$H109/h12"
  [ -n "${U99:-}" ] && [ -f "$U99/base.json" ] && u99_set >/dev/null 2>&1
  [ -n "${NAMES109:-}" ] && rm -f "$NAMES109"; [ -n "${FWN109:-}" ] && rm -f "$FWN109"; [ -n "${AMOUNTS109:-}" ] && rm -f "$AMOUNTS109"; [ -n "${KITA109:-}" ] && rm -f "$KITA109"
  # every case's undo leaves kept109 at 0 (FIXTURES §1, binding): said here when the run ends otherwise
  if [ -n "${KEEP109:-}" ] && [ -d "$KEEP109" ] && [ "$(find "$KEEP109" -mindepth 1 2>/dev/null | grep -c .)" != 0 ]; then
    echo "  note  RH-NOTE cleanup109: $(find "$KEEP109" -mindepth 1 -maxdepth 1 2>/dev/null | grep -c .) kept entr(y/ies) left in $KEEP109 as the run ends — a case did not undo its plant"
  fi
  return 0
}
TRAP0_109="$(trap -p EXIT | sed -E "s/^trap -- '(.*)' EXIT\$/\1/")"
case "$TRAP0_109" in ''|trap*|*"'"*) echo "trap109:unread" >> "$SB/anchor-missing" ;; *cleanup109*) ;; *) trap -- "cleanup109; $TRAP0_109" EXIT ;; esac
check "$(trap -p EXIT | grep -c 'cleanup109; ')|$(case "$TRAP0_109" in *cleanup108*) echo chain ;; *) echo nochain ;; esac)|$(LEFT109)|$( [ "$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")" = "$AM0_109" ] && echo noanchormiss)" "1|chain|none|noanchormiss" \
  "109-infra m the EXIT trap runs cleanup109 first, then the chain's (cleanup108 first in it); every 109 hook inserted with its anchor found (no anchor-missing line since 109-infra began); nothing armed"
# Alone (design §B.10; known limit 6; MAP-rehearse §1 fact 8): alone109 is S108H's alone108 reading, widened — any process
# whose command line matches deploy-5\.18\.[0-9]+\.sh that is not this run's counts too, since the owner's tools refuse while
# one runs (an agent's shell naming a deploy script included). The patterns are written so they cannot match themselves.
alone109() {
  python3 -I - "$$" $(pgrep -f -- 'scripts/harness/[^ ]+/rehearse\.sh|tests/run\.sh|tests/test_[a-z0-9_]+\.php|deploy-5\.18\.[0-9]+\.sh' 2>/dev/null) <<'PY' 2>/dev/null || echo 'other=unread own=unread launcher=unread'
import sys
top, pids = sys.argv[1], sys.argv[2:]
def ppid(p):
    with open('/proc/%s/status' % p, encoding='ascii', errors='replace') as f:
        for l in f:
            if l.startswith('PPid:'):
                return l.split()[1]
    raise OSError('no PPid')
def ups(p):
    a = []
    while p != '0' and len(a) < 4096:
        p = ppid(p); a.append(p)
    return a
try:
    mine = set(ups(top))
except OSError:
    mine = set()
o = s = u = 0
for p in pids:
    if p == top:
        s += 1; continue
    try:
        a = ups(p)
    except OSError:
        try:
            ppid(p)
        except OSError:
            continue
        o += 1; continue
    if top in a:
        s += 1
    elif p in mine:
        u += 1
    else:
        o += 1
print('other=%d own=%d launcher=%d' % (o, s, u))
PY
}
ALONE109="$(alone109)"
printf 'infra %s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$ALONE109" > "$R109/alone/infra"
echo "  note  RH-NOTE 109-infra: $(kv109 "$ALONE109" other) other rehearsal, release-suite or deploy-script process(es) running as 109's own sections begin ($ALONE109)"
check "$(kv109 "$ALONE109" other)|$( [ "$(n103 "$(kv109 "$ALONE109" own)")" -ge 1 ] && echo read)" "0|read" \
  "109-infra o this rehearsal runs alone: no other rehearsal, release-suite process or process naming a deploy script (deploy-5.18.N.sh: the owner's tools refuse beside one) as 109's own sections begin; the reading's control: this rehearsal's own process found by the same pattern in the same pgrep"
EVO0_109="$(evo_calls)"   # Evolution's requests before 109-pre: a run's are summed at 109-10a

# ── 109-infra n — this rehearsal's own readers answer on the live book, its log and the stand-in uCRM, each with its positive
# control (S108H 1825–1835): the book's digest and migration.log's sha256 read, the keep folders empty, the ledger holding
# 092 and no 093, its last row the baseline's last migration in Git, the stand-in's plans as many as its state holds. ──
FUMX0_109="$(fumax109)"; FUMAX109="$(kv109 "$FUMX0_109" fumax)"   # the jobs' max age as they read it (round 3): fuwin109 reads with it from here on
B0X_109="$(bookdig109)"; L0X_109="$(logsha109)"; LX0_109="$(ledgerx109)"; UP0_109="$(uplans109)"; FW0_109="$(fuwin109)"
# round 4 (FIXTURES F1, FS-7): the pin's sentences read twice — through its classes in PHP (rh109-read.php sentences) and from
# their text in Python (rh109q.py sentences109) — each the other's control; 093's shape on the chain's book (rh109q.py
# mg093r: no 093 in the ledger, no object, no column, no table, the ledger's last the baseline's last migration in Git)
SNR0_109="$(read109 sentences "$(pinroot109)")"; SNQ0_109="$(rq109 sentences109 "$(pinroot109)")"; MG0_109="$(mg093r109)"; MGL0_109="$(migc108 "$B109F" last)"
NPL109="$(python3 -I -c 'import json, sys; d = json.load(open(sys.argv[1])); p = d.get("plans", []) if isinstance(d, dict) else None; print(len(p) if isinstance(p, (list, dict)) else "notlist")' "$U99/state.json" 2>/dev/null)"
MIGL109="$(migc108 "$B109F" last | cut -c1-3)"
check "$( [ "${#B0X_109}" = 16 ] && echo read)|$( [ "${#L0X_109}" = 16 ] && echo read)|$(kept109)|$(stk109)|$(kv109 "$LX0_109" mig092)|$(kv109 "$LX0_109" mig093)|$(kv109 "$LX0_109" last)|$(kv109 "$UP0_109" rows)|$(keys109 | tr ',' '\n' | grep -c ':----$')|$(kv109 "$FW0_109" fuwin)|$(kv109 "$FW0_109" sql)|$(kv109 "$FW0_109" now)|$(case "$FUMAX109" in -|[0-9]*) echo usable ;; *) echo "fumax:${FUMX0_109:0:80}" ;; esac)|$( [ -e "$DATA/.rh109-copy" ] && echo marker || echo nomarker)|$(case "$SNR0_109" in 'sentences=read fw='*) [ "$SNR0_109" = "$SNQ0_109" ] && echo agree || echo "differ:${SNQ0_109:0:60}" ;; *) echo "php:${SNR0_109:0:60}" ;; esac)|$MG0_109" \
      "read|read|0|0|1|0|$MIGL109|$NPL109|8|read|same|clock|usable|nomarker|agree|mig093=0 cks=- sc=missing objects=0/5 objsql=none col=0 colsql=none table=0 last=${MGL0_109:-unread} after=0 at=-" \
  "109-infra n this rehearsal's own readers answer: the book's digest and migration.log's sha256, the keep folders empty; the ledger holds 092 and no 093, its last row $MIGL109 (the baseline's last migration in Git); the stand-in's $NPL109 plans read by SA's own rule; the eight new keys absent in p, d, k and s; the jobs' max age read as they read it (rh109q.py fumax over p, d and k: $FUMX0_109); the follow-up window read with it (fuwin: the scan's own candidate SQL standing in 3767406's followup_scan.php, read under the clock — its positive control, an in-window thread found on a copy, is 109-pre6b's); the live data folder holds no copy marker (.rh109-copy: fu_add and fu_back act on a marked copy alone); the pin's sentences read the same through its classes (rh109-read.php sentences) and from their text (rh109q.py sentences109: ${SNR0_109:0:40}…), each the other's control (FS-7); 093's shape on this book as mg093r reads it — no 093 row, no object, no column, no table, the ledger's last ${MGL0_109:-unread} (the baseline's in Git)"

# ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 109-pre — production now (S0), through the real writers (wip/derive-5.18.109/rehearsal/MAP-rehearse.md §5; MAP-seed.md §6;
# root docs/81 §R.6 RD25). Entry: 108-9's exit (snap3) — 5.18.108 (3767406) serving, K, Q and W.1 '1' in the file and the
# store row, Part QF's two switches '0' (108-9g's offs), the interim tax sentences, 092 last, no 093. Exit, S0:
#   pre0   what 108-9 handed over, read; the eight new keys absent in p, d, k and s (the reading's control a planted copy)
#   pre0d  $RECS/dnb-5.18.108 → 108's run folder, so that 5.18.109's PREV_STATE and A14 read 5.18.108's records
#   pre0e  the quarantine's own --check after 5.18.108's copy, as production ran it (root docs/07, f28c1ce)
#   pre1   Part QF's two switches ABSENT, as production has them (FX-9: production never wrote them; the switch-on was
#          suspended): 5.18.108's own off commands, as 108-9 printed them, made their --clear form (asserted), full first.
#          The chain's '0'-present form stays a variant (qf0_109, F5a) — never S0
#   pre2   the stand-in uCRM's products: the fee (1091, UGX 271,828), the withheld support product (1092, UGX 61,803), the
#          two kits (1093, 1094, at the kit row's own price) named from the PIN's catalogue (never typed), and O15's two plans
#          at the script's FW_O15_IDS — fictitious prices, RH109SECRET- plan names; the names and amounts into 0600 files
#   pre2b  the catalogue screen's records through the installed release's own writers (cat103): the installation 9105, two
#          standard quotations carrying the kits (1093, 1094), no fee and no withheld product, the withheld product not
#          hidden — production's "records carry neither fee; FW step 2 not done" (FW-G1 c)
#   pre2c  the hardware list: no row named like the withheld product (F7: unrecorded in production, so S0 has none)
#   pre3   O-9 the way the owner reached it: scripts/fee-amount-now.sh, its header's command with the git pull taken out
#          (asserted), YES typed; its log mode 600; the control: the same command again — nothing to do
#   pre4   the eight new keys still absent after pre1–pre3
#   pre5   win-back as production reads it (notification_dedup present, 0 claims; wa_auto_sends with 0 winback rows) —
#          where the chain's book lacks notification_dedup, made by rh109-seed nd_make and settled into S0 (settle109
#          {"for":"nd_make"}: the seed's own names bind — there is no op nd_settle); a refusal matched by its code
#          ((nd:notmade): nd_make puts the book back itself — round 3), one FAIL, nothing kept
#   pre5b  the Knowledge Base as production holds it (3767406's own seed_knowledge.php, only where the book has none)
#   pre6   F16 (decided, round 2): production runs followup_enabled and followup_auto_send ON (RD14), so S0 does —
#          6-0  the switches, the jobs' max age as THEY read it (rh109q.py fumax: p, d, k in PluginConfig's order — round 3)
#               and the follow-up window (fuwin109, with that max age), read as the chain left them, recorded;
#          6a   every conversation the chain left inside followup_scan's window or newer, and every open enquiry follow-up's
#               copy of its stamp, aged out of the window through the seed's own op (fu_age, kept first, reading the max age
#               through the installed plugin root as the jobs do: jobs_root), then settled into S0 (settle109
#               {"for":"fu_age"}); the seed's max age and Python's asserted equal; every aged id and the exact shift
#               written to $R109/fu_age-pre6-age.ids (0600) and checked against the answer's own sha16 and counts; a
#               refusal matched by its code — one FAIL, nothing kept; read again by Python (fuwin: win=cand=later=openwin=
#               opendue=approvedlive=0, the scan's own SQL standing in its file);
#          6b   F16's revived follow-ups on a COPY of the book only ($H109/fucopy, removed in the step — where no master
#               pass, no range sweep and no snapshot looks): threads beyond the window, 3767406's follow-up run closes them
#               escalated, the pin's finds them due (each reader given the jobs' max age: max_h); and the window reader's
#               positive control, an in-window thread past the quiet hours found on the same copy; the live book never
#               holds 109's range;
#          6c   the switches turned on by 5.18.108's own set_config, each only where the chain's is not on;
#          6d   the control: one master pass with the four follow-up jobs due, in followup_send's sending hours — each RUN,
#               the Evolution stand-in not called, nothing in the window, the open follow-ups and approved drafts as before
#   pre7   the settings text (the RH107SECRET- text; v10 cannot be planted — S108H's note carried)
#   pre8   109's numbers read again after pre's writes; no copy marker in the live data folder
#   pre9   108's archived plans A and B still in the stand-in, with O15's two plans beside them
#   pre10  PERSONA measured (MAP-rehearse §4) — the measuring run stops here: MEASURE ONLY
#   pre11  a 5.18.109 --check on S0: GO (and 11e SA and FW ask uCRM nothing of their own, 11f A14 reads 5.18.108's copy)
#   pre12  snap109 — S0, every reset109 returns here; then F16's per-case rule from S0 on (round 3): every master pass
#          bracketed (master104 wrapped once: mwrap109), Evolution's count and the run counter at S0 recorded for 109-10
# Every fixture is fictitious: numbers of 109's own range only, RH109SECRET- names, the amounts the maps name.
# ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 109-pre. production now (S0, root docs/81 §R.6 RD25): $BV109 serving; Part QF's two switches absent; the stand-in uCRM's fee, withheld and kit products and O15's plans; the catalogue screen's two standards; O-9 reached as the owner reached it; win-back and the Knowledge Base as production reads them; the revived follow-ups on a copy; PERSONA measured; a $V109 --check GO; the snapshot =="
for f109 in run109c run_line109c last109 rc109 fresh109 checkgo109 a13keep109 jv109 kvs109 kvs108 q109 rq109 kv109 qtv109 qtr109 \
            cat103 seed109 seedk109 sd109 read109 owner104 dk104 u99_set u99_state_102 sv109 sv109e snap109 snapeq109 ahe108 migc108 \
            ledgerx109 keys109 prods109 ucat109 kyc109 wb109 kb109 qw109 uplans109 pinroot109 anc109 mutant109 okline noteline has fails \
            n103 live inst_ver check ph109 kept109 fuwin109 places109 setcfg106 setrc106 master104 kwin106 kdow104 clk_to104 fnow104 \
            idle104 evo_calls fumax109 seedcode109 mwrap109 mpre109 mpost109 mpcheck109 evoexp109 fuage109 fuageback109 evoz109; do
  declare -F "$f109" >/dev/null || { echo "refusing: 109-pre needs $f109(), which neither 109-infra nor the chain defined"; exit 2; }
done
for v109 in DEPLOY109 P109 P109F V109 B109 B109F BV109 BRANCH109 R109 H109 OUT109 OUT108 RECS IN_CONTAINER PDD104_IN APPKEY99 U99_URL \
            U99 DATA PD SALES104 FULLOFFX9_108 FEESOFFX9_108 TX107 PR109 RX109 RXC108 FORMS109 NM109F ADMIN102 EVU8_109 MIG109P KEEP109 \
            PL8_108 PA108 PB108 NAMES104 CLKPRE104 CLKF104 PHPBIN P108 P108F V108 F109 REPO P; do
  [ -n "${!v109:-}" ] || { echo "refusing: 109-pre needs $v109, which neither 109-infra nor the chain set"; exit 2; }
done
[ -d "$(pinroot109)" ] || { echo "refusing: 109-infra left no pin tree at $(pinroot109)"; exit 2; }
# the baseline's own tree from Git (3767406), the code root of every plant 109-pre makes through a release's classes: made at
# 109-infra b (fuwin109 reads it there too)
[ -n "${BASE109:-}" ] && [ -f "$BASE109/cron/followup_scan.php" ] || { echo "refusing: 109-infra b left no baseline tree at ${BASE109:-none}"; exit 2; }
QFS109="$(sv109 "" QF_INTERIM_SHA)"

# ── pre0 — what 108-9 handed over (MAP-rehearse §5 pre0): 3767406 (5.18.108) serving, the baseline 5.18.108's own pin; K, Q and
# W.1 '1' in k and s; Part QF's two switches '0' in k and s (108-9g's offs, FX-9); the three tax texts interim in k and s by
# this rehearsal's own reader (rh109q.py qw109: by class, never a text); ai_hardware_expert on as the workers read it; the
# migration ledger as production's — its rows as many as 3767406's migration files in Git, its last 092 — and no 093: not in
# the ledger, none of its objects, no column, no file on disk. ──
NMB109="$(migc108 "$B109F")"; LMB109="$(migc108 "$B109F" last)"
LX0_109="$(ledgerx109)"; QW0_109="$(qw109)"
check "$(live)|$(inst_ver)|$( [ "$B109F" = "$P108F" ] && echo base108)|$(kv109 "$LX0_109" rows)|$(kv109 "$LX0_109" last)|$(kv109 "$LX0_109" mig092)|$(kv109 "$LX0_109" sc092)|$(kv109 "$LX0_109" mig093)|$(kv109 "$LX0_109" obj093)|$(kv109 "$LX0_109" col093)|$(kv109 "$LX0_109" sc093)|$( [ -e "$PD/$MIG109P" ] && echo on-disk || echo no093)|$(migc108 "$P109F" last)" \
      "$P108|$V108|base108|$NMB109|${LMB109:0:3}|1|5/5|0|0|0|missing|no093|${MIG109P#migrations/}" \
  "109-pre0 what 108-9 handed over: $P108 ($V108) serving — $V109's baseline, 5.18.108's own pin; the migration ledger as production's: $NMB109 rows, as many as $BV109's migration files in Git, the last ${LMB109:0:3}, 092 recorded once and whole (5/5); no 093 — not in the ledger, none of its objects, no column, no _schema_checks row, no file on disk; the pin's last migration file 093 ($MIG109P)"
check "$(kvs109 kjv quote_fees_enabled connection_quote_full_enabled)|$(kvs109 sjv quote_fees_enabled connection_quote_full_enabled)|$(kvs109 kjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(kvs109 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(kv109 "$QW0_109" qw)|$(kv109 "$QW0_109" st)|$(kv109 "$QW0_109" sts)|$(kv109 "$QW0_109" ks)|$(kv109 "$QW0_109" one)|$(kv109 "$(ahe108)" ahe)" \
      '"0"|"0"|"0"|"0"|"1"|"1"|"1"|"1"|"1"|"1"|read|interim|interim|same|yes|on' \
  "109-pre0' the switches 108-9 left: Part QF's two '0' in kyc_config.json and the store row (108-9g's offs — production never wrote them, FX-9); K, Q and W.1 '1' in both; the three tax texts the interim sentence in both, one text (rh109q.py qw109, by class — its sha256 prefix the script's QF_INTERIM_SHA $QFS109); ai_hardware_expert on as the workers read it"
# the eight new keys (Parts E, V, U and O15) absent in p, d, k and s; the reading's control: a copy of k with one of them
# planted, read by the same reader, names exactly that key in exactly k
EXPK109="$(for k109 in $EVU8_109; do printf '%s:----,' "$k109"; done)"; EXPK109="${EXPK109%,}"
KP109="$H109/v/kprobe109.json"; rm -f "$KP109"
python3 -I - "$DATA/kyc_config.json" "$KP109" <<'PY' 2>/dev/null || echo "pre109:kprobe" >> "$SB/anchor-missing"
import json, os, sys
d = json.load(open(sys.argv[1], encoding='utf-8'))
assert isinstance(d, dict) and 'existing_customer_enabled' not in d
d['existing_customer_enabled'] = '1'
fd = os.open(sys.argv[2], os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600); os.write(fd, json.dumps(d).encode('utf-8')); os.close(fd)
PY
KX0_109="$(keys109)"; KC0_109="$(keys109 "$KP109")"; rm -f "$KP109"
check "$( [ "$(wc -w <<<"$EVU8_109")" = 8 ] && echo eight)|$KX0_109|$(cut -d, -f1 <<<"$KC0_109")|$(cut -d, -f2- <<<"$KC0_109")|$( [ -e "$KP109" ] && echo left || echo gone)" \
      "eight|$EXPK109|existing_customer_enabled:--x-|${EXPK109#*,}|gone" \
  "109-pre0'' the eight new keys of Parts E, V, U and O15 absent in all four places (<plugin>/data/config.json, <data>/config.json, kyc_config.json, the store row); the reading's control: a copy of kyc_config.json with existing_customer_enabled planted reads it in exactly that place and nothing else changed; the copy removed"

# ── pre0d — 5.18.109's PREV_STATE and A14 read the baseline's records at <records>/dnb-5.18.108 (S108H 1946–1951, one release
# on): production has 5.18.108's state file there, so 108's own run folder is linked. A STRAY_Q_FAILED line in it that made
# A14 refuse would be a finding about the sandbox, never worked around. ──
if [ -e "$RECS/dnb-$BV109" ] && [ ! -L "$RECS/dnb-$BV109" ]; then echo "rh109:records-dnb-$BV109-not-a-link" >> "$SB/anchor-missing"; else ln -sfn "$OUT108" "$RECS/dnb-$BV109"; fi
check "$(readlink "$RECS/dnb-$BV109")|$(grep -c '^COPY_AT=[0-9]' "$RECS/dnb-$BV109/state-$BV109.env" 2>/dev/null | awk '{print ($1 > 0) ? "copyat" : "none"}')" "$OUT108|copyat" \
  "109-pre0d $RECS/dnb-$BV109 is 5.18.108's run folder, its state file carrying the copy's COPY_AT — where $V109's PREV_STATE and A14 read their baseline's records"

# ── pre0e — the quarantine's own --check after 5.18.108's copy, as production holds it (round 7, 28 Dec): the owner ran it with
# 5.18.108 serving, after its deploy (root docs/07, f28c1ce: 18 Dec 20:23 UTC, PASSED, 9 ok, 0 failed). The chain's last such
# check (19:04:40Z on the sandbox clock) came before its last copy (19:10:42Z), so without this one A14 refuses every
# deploy-mode run — the step's first trial read exactly that. Production's state, modelled; nothing worked around. ──
qcheck106 "109-pre0e"

# ── pre1 — Part QF's two switches made ABSENT (FX-9; MAP-seed pre0q). 5.18.108's own off commands, as 108-9 printed them
# (cmd9_108's renderings, FULLOFFX9_108 and FEESOFFX9_108), each made the tool's own --clear form by asserted edits — its
# "--value 0" the "--clear" it documents, its log's name and folder this run's — nothing else changed; run as printed,
# connection_quote_full_enabled first (the order the tool enforces for switching off). The tool's own line is read from the
# installed tool, once, before it is expected. ──
qfclear109() {   # qfclear109 LINE KEY — the off command made its --clear form (above); a refusal is the harness's own fault
  python3 -I - "$1" "$2" "$OUT108/" "$OUT109/" <<'PY' 2>/dev/null || { echo "qfclear109:$2" >> "$SB/anchor-missing"; printf 'false # <qfclear109 refused>'; return 1; }
import sys
s, k, o8, o9 = sys.argv[1:5]
a, b = '--key %s --value 0 ' % k, '--key %s --clear ' % k
c, d = 'setoff-%s-' % k, 'clear-%s-' % k
assert s.count(a) == 1 and s.count(b) == 0 and s.count(c) == 1 and s.count(d) == 0 and s.count(o8) == 1 and s.count(o9) == 0, k
t = s.replace(a, b, 1).replace(c, d, 1).replace(o8, o9, 1)
assert t.count(b) == 1 and t.count(d) == 1 and t.count(o9) == 1 and '--value' not in t
assert len(t) == len(s) + (len(b) - len(a)) + (len(d) - len(c)) + (len(o9) - len(o8))
sys.stdout.write(t)
PY
}
qf0_109() {   # qf0_109 — the chain's '0'-present form (variant F5a, MAP-seed FX-9): 5.18.108's own off commands as 108-9 printed
              # them, their logs this run's, run as printed — full first. A variant for the cases (build step 3); never S0
  local l k o
  for k in connection_quote_full_enabled quote_fees_enabled; do
    case "$k" in connection_quote_full_enabled) l="$FULLOFFX9_108" ;; *) l="$FEESOFFX9_108" ;; esac
    l="$(python3 -I -c 'import sys
s, a, b = sys.argv[1:4]
assert s.count(a) == 1 and s.count(b) == 0
print(s.replace(a, b, 1), end="")' "$l" "$OUT108/" "$OUT109/" 2>/dev/null)" || { echo "qf0_109:$k" >> "$SB/anchor-missing"; return 1; }
    o="$(run_line109c "" "$l")"; grep -qxF "  $k = 0" <<<"$o" || { echo "qf0_109:$k:line" >> "$SB/anchor-missing"; return 1; }
  done
}
CLR109='" cleared — back to the default.\n"'   # set_config.php's own --clear line, read from the installed tool below
QFC1_109="$(qfclear109 "$FULLOFFX9_108" connection_quote_full_enabled)"; QFC2_109="$(qfclear109 "$FEESOFFX9_108" quote_fees_enabled)"
OQC1_109="$(run_line109c "" "$QFC1_109")"; RQC1_109="$(rc109)"
OQC2_109="$(run_line109c "" "$QFC2_109")"; RQC2_109="$(rc109)"
check "$(grep -cF -- "$CLR109" "$PD/tools/set_config.php" 2>/dev/null)|$(printf '%s\n%s\n' "$QFC1_109" "$QFC2_109" | grep -c -- '--clear')|$RQC1_109|$(grep -cxF '  connection_quote_full_enabled cleared — back to the default.' <<<"$OQC1_109")|$RQC2_109|$(grep -cxF '  quote_fees_enabled cleared — back to the default.' <<<"$OQC2_109")|$(kvs109 kjv quote_fees_enabled connection_quote_full_enabled)|$(kvs109 sjv quote_fees_enabled connection_quote_full_enabled)|$(kvs109 kjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)" \
      '1|2|0|1|0|1|absent|absent|absent|absent|"1"|"1"|"1"' \
  "109-pre1 Part QF's two switches made absent, as production has them (FX-9): $BV109's own off commands, as 108-9 printed them, made the tool's documented --clear form (asserted edits: the value, the log's name and folder), run as printed — connection_quote_full_enabled first: each '<key> cleared — back to the default.' (the installed tool's own line), exit 0; both absent in kyc_config.json and the store row; K, Q and W.1 untouched"
echo "  note  RH-NOTE 109-pre1: S0 holds Part QF's two switches absent (MAP-seed FX-9, open question 1: nothing records production's form; RD25 says only \"off\"); the chain's '0'-present form is kept as a variant (qf0_109, F5a) for the cases, never as S0"

# ── pre2 — the stand-in uCRM's products and O15's plans (MAP-seed pre1, F2, F3; S108H's pre8 pattern): base.json rewritten by
# asserted Python — every row kept, every other key as it was, mode 0600 kept, an atomic replace — with the fee (1091, a whole
# 271828: fee-amount.php's exact-name rule, asserted on the PIN's catalogue name), the withheld support product (1092, 61803),
# the two kits (1093, 1094: the kit row 9103 copied, its price kept — no new amount) named with the pin's catalogue's first
# match names, never typed, and O15's two plans at the script's FW_O15_IDS (their periods copied from a base row, so no new
# amount), RH109SECRET- names. The four product names into FWN109 (fee, withheld, standard kit, mini kit — rh109q.py's order),
# the kits' into KITA109, the plans' into NAMES109, the amounts' written forms — the fee's two prices and the withheld
# product's, each plain and with its thousands commas — into AMOUNTS109: each 0600, never printed. ──
FWN109="$R109/fwn109.pat"; KITA109="$R109/kita109.pat"; NAMES109="$R109/names109plants.pat"; AMOUNTS109="$R109/amounts109.pat"
AMT1_109=271828; AMT2_109=314159; AMTW_109=61803   # the fee's price, the price it is changed to (F2c), the withheld product's — fictitious (MAP-seed §7 F1, F2)
O15I109="$(sv109 "" FW_O15_IDS)"
git -C "$REPO" show "$P109F:$P/assets/shop/catalogue.json" > "$R109/pincat109.json" 2>/dev/null
PRW2_109="$(python3 -I - "$U99/base.json" "$FWN109" "$KITA109" "$NAMES109" "$AMOUNTS109" "$R109/pincat109.json" "$O15I109" "$AMT1_109" "$AMT2_109" "$AMTW_109" <<'PY' 2>/dev/null
import json, os, re, secrets, sys
base, fwn, kita, names, amounts, cat, o15s, a1, a2, aw = sys.argv[1:11]
a1, a2, aw = int(a1), int(a2), int(aw)
nk = lambda x: re.sub(r'\s+', ' ', str(x)).strip().lower()          # UcrmCatalogue's and fee-amount.php's name key
st = json.loads(open(base, 'rb').read().decode('utf-8'))
assert (os.stat(base).st_mode & 0o777) == 0o600, oct(os.stat(base).st_mode)
for f in (fwn, kita, names, amounts):
    assert not os.path.exists(f), f
c = json.loads(open(cat, 'rb').read().decode('utf-8'))
items = [i for i in c.get('items', []) if isinstance(i, dict)]
fee = [i for i in items if i.get('kind') == 'fee']
wh = [i for i in items if i.get('kind') == 'withheld']
kits = {i.get('option'): i for i in items if i.get('kind') == 'kit' and i.get('option') in ('standard', 'mini') and str(i.get('plan', '')).strip()}
assert len(fee) == 1 and len(wh) == 1 and sorted(kits) == ['mini', 'standard'], 'the pin catalogue'
fn, wn, ks, km = fee[0]['match'][0], wh[0]['match'][0], kits['standard']['match'][0], kits['mini']['match'][0]
assert nk(fn) == 'regulatory fee', 'fee-amount.php names exactly one product "regulatory fee"'
assert len({nk(fn), nk(wn), nk(ks), nk(km)}) == 4
prods, plans = st['products'], st['plans']
assert isinstance(prods, list) and isinstance(plans, list) and len(plans) >= 1
pid = [p.get('id') for p in prods]
assert not ({1091, 1092, 1093, 1094} & set(pid)) and len(set(pid)) == len(pid), 'ids'
assert all(nk(p.get('name', '')) not in (nk(fn), nk(wn), nk(ks), nk(km)) for p in prods if isinstance(p, dict)), 'names already there'
k0 = [p for p in prods if p.get('id') == 9103]
assert len(k0) == 1 and isinstance(k0[0].get('price'), (int, float)), 'the kit row'
new = [{'id': 1091, 'name': fn, 'price': a1, 'unit': 'piece', 'taxable': False, 'taxId': None, 'invoiceLabel': ''},
       {'id': 1092, 'name': wn, 'price': aw, 'unit': 'month', 'taxable': False, 'taxId': None, 'invoiceLabel': ''},
       dict(k0[0], id=1093, name=ks), dict(k0[0], id=1094, name=km)]
o15 = [int(x) for x in o15s.split(',')]
assert len(o15) == 2 and not (set(o15) & {p.get('id') for p in plans}), 'O15 ids'
assert 'archived' not in plans[0] and 'isActive' not in plans[0], 'the model row carries no flag'
pn = ['RH109SECRET-Plan-O15-%d-%s' % (i, secrets.token_hex(3)) for i in o15]
npl = [dict(plans[0], id=i, name=n) for i, n in zip(o15, pn)]
def w(f, lines):
    fd = os.open(f, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600); os.write(fd, ('\n'.join(lines) + '\n').encode('utf-8')); os.close(fd)
w(fwn, [fn, wn, ks, km]); w(kita, [ks, km]); w(names, pn)
w(amounts, [str(a1), '{:,}'.format(a1), str(a2), '{:,}'.format(a2), str(aw), '{:,}'.format(aw)])   # the withheld product's 61803 too: every "never printed" sweep looks for it
t = base + '.tmp109'
fd = os.open(t, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600); os.write(fd, json.dumps(dict(st, products=prods + new, plans=plans + npl)).encode('utf-8')); os.close(fd)
os.replace(t, base)
chk = json.loads(open(base, 'rb').read().decode('utf-8'))
assert (os.stat(base).st_mode & 0o777) == 0o600 and not os.path.exists(t)
assert chk['products'][:len(prods)] == prods and chk['products'][len(prods):] == new, 'products'
assert chk['plans'][:len(plans)] == plans and chk['plans'][len(plans):] == npl, 'plans'
assert {k: v for k, v in chk.items() if k not in ('products', 'plans')} == {k: v for k, v in st.items() if k not in ('products', 'plans')}, 'keys'
print('products=%d+4 plans=%d+2' % (len(prods), len(plans)))
PY
)" || echo "pre109:base" >> "$SB/anchor-missing"
u99_set
PRODIDS109="w=1092;k=1093,1094;f=1091"   # FW-G1's ids of the planted products, the fw mode's own form (ucat109); never a name
PR2_109="$(prods109)"; PRC2_109="$(prods109 "$U99/state.json" "$(pinroot109)")"
SV2_109="$(curl -s --noproxy '*' -H "X-Auth-App-Key: $APPKEY99" "$U99_URL/api/v2.1/products?limit=500" 2>/dev/null | python3 -I -c 'import json, sys
r = json.load(sys.stdin); ids = {x.get("id") for x in r if isinstance(x, dict)}
print("n=%d mine=%d" % (len(r), len(ids & {1091, 1092, 1093, 1094})))' 2>/dev/null)|$(curl -s --noproxy '*' -H "X-Auth-App-Key: $APPKEY99" "$U99_URL/api/v2.1/service-plans?limit=500" 2>/dev/null | python3 -I -c 'import json, sys
r = json.load(sys.stdin); ids = {x.get("id") for x in r if isinstance(x, dict)}
print("o15=%d" % len(ids & {int(i) for i in sys.argv[1].split(",")}))' "$O15I109" 2>/dev/null)"
check "$(sed -E 's/^products=([0-9]+)\+4 plans=([0-9]+)\+2$/added/' <<<"$PRW2_109")|$(u99_state_102)|$(kv109 "$PR2_109" prods)|$(kv109 "$PR2_109" kitfound)|$(kv109 "$PR2_109" wh)|$(kv109 "$PR2_109" whp)|$(kv109 "$PR2_109" kitp)|$(kv109 "$PR2_109" feep)|$(kv109 "$PR2_109" fee)|$(kv109 "$PR2_109" kits)|$(kv109 "$PR2_109" cat)|$(kv109 "$PRC2_109" cat)|$(kv109 "$PRC2_109" kitp)|$(kv109 "$PRC2_109" wh)|$(cut -d'|' -f2 <<<"$SV2_109")|$(sed -E 's/^n=[0-9]+ //' <<<"${SV2_109%%|*}")|$(stat -c %a "$FWN109" "$KITA109" "$NAMES109" "$AMOUNTS109" 2>/dev/null | paste -sd, -)|$(grep -c . "$FWN109" 2>/dev/null)|$(grep -c '^RH109SECRET-' "$NAMES109" 2>/dev/null)|$(grep -cxF -e "$AMTW_109" -e "$(python3 -I -c 'import sys; print("{:,}".format(int(sys.argv[1])))' "$AMTW_109" 2>/dev/null)" "$AMOUNTS109" 2>/dev/null)|$(grep -c . "$AMOUNTS109" 2>/dev/null)" \
      "added|base|read|2|1:0|1092|1093,1094|1091|1|2/2|names|ok|1093,1094|1:0|o15=2|mine=4|600,600,600,600|4|2|2|6" \
  "109-pre2 the stand-in uCRM's products and O15's plans planted (asserted: rows kept, every other key as it was, mode 0600, atomic): the fee #1091 and the withheld support product #1092 at fictitious prices, the two kits #1093 and #1094 at the kit row's own price, named by the pin's catalogue (FW-G1's name rule, rh109q.py prods109: fee 1, withheld 1 of them archived 0, the two kits found) — read the same through the pin's own catalogue (cat=ok); O15's two plans at the script's FW_O15_IDS ($O15I109); the stand-in serves them; the names and amounts only in 0600 files"

# ── pre2b — the uCRM catalogue screen's records (MAP-seed pre2, F6): what an admin saves through the INSTALLED release's own
# writers (cat103, 103's rh103-cat.php: UcrmCatalogue's install / saveStandard / endStandard, as the screen's post handler
# calls them, as the store's user): the installation 9105 where it is not set; the standard quotation records in force made
# exactly two — the first replaced by one carrying the standard kit (1093), the second (or a new one) carrying the mini kit
# (1094), each plan 501 with 9101 and the installation; any other in force ended. No fee, no withheld product, nothing
# hidden. The records in force are read first, read-only, by ids only. ──
UC0_109="$(sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; python3 -I - "$DATA/plugin.sqlite3" <<'PY' 2>/dev/null
import json, sqlite3, sys
c = sqlite3.connect('file:%s?mode=ro' % sys.argv[1], uri=True, timeout=15); c.execute('PRAGMA query_only = ON')
if not c.execute("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'ucrm_catalogue'").fetchone():
    print('table=absent std=- install=-'); sys.exit(0)
std, ins = [], []
for (d,) in c.execute('SELECT data FROM ucrm_catalogue ORDER BY id'):
    try:
        x = json.loads(d)
    except (TypeError, ValueError):
        continue
    if not isinstance(x, dict) or x.get('ended_at_ts') is not None:
        continue
    if x.get('kind') == 'standard':
        std.append(int(x.get('id', 0)))
    if x.get('kind') == 'install':
        ins.append(int(x.get('product_id', 0)))
print('table=present std=%s install=%s' % (','.join(map(str, std)) or '-', ','.join(map(str, ins)) or '-'))
PY
)"
CATOPS109="$(python3 -I - "$UC0_109" "${ADMIN102:-0}" <<'PY' 2>/dev/null
import json, re, sys
r, a = sys.argv[1], int(sys.argv[2])
m = re.fullmatch(r'table=(present|absent) std=([0-9,]+|-) install=([0-9,]+|-)', r)
assert m, r
std = [] if m.group(2) == '-' else [int(x) for x in m.group(2).split(',')]
ins = [] if m.group(3) == '-' else [int(x) for x in m.group(3).split(',')]
ops = []
if ins != [9105]:
    assert not ins, 'another installation in force'
    ops.append({'op': 'install', 'product': 9105, 'actor': a})
for i, hw in enumerate((1093, 1094)):
    ops.append({'op': 'standard', 'replace': std[i] if i < len(std) else None, 'plan': {'sp': 501, 'p': 9101},
                'hw': [{'p': hw, 'q': 1}], 'install': True, 'actor': a})
for x in std[2:]:
    ops.append({'op': 'end', 'id': x, 'actor': a})
print(json.dumps(ops))
PY
)" || echo "pre109:catops" >> "$SB/anchor-missing"
CAT2_109="$(cat103 "$PD" "${CATOPS109:-[]}")"; UC2_109="$(ucat109)"
# the kind each writer answered, in order, against the kind its op must answer (rh103-cat.php: install → set, standard →
# saved, end → ended); never gate — the catalogue's gate closed would refuse every op (MAP-seed FX-11)
CATK109="$(python3 -I - "${CATOPS109:-[]}" "$CAT2_109" <<'PY' 2>/dev/null
import json, sys
ops, ans = json.loads(sys.argv[1]), json.loads(sys.argv[2])
want = [{'install': 'set', 'standard': 'saved', 'end': 'ended'}[o['op']] for o in ops]
got = [str(k) for k in ans.get('kinds', [])]
print('kinds=%s gate=%d %s' % (','.join(got) or '-', got.count('gate'), 'same' if got == want and ans.get('ops') == len(ops) else 'want:' + (','.join(want) or '-')))
PY
)"
check "$(case "$CAT2_109" in '{"ops":'*) echo saved ;; *) echo "${CAT2_109:0:60}" ;; esac)|$(kv109 "$CATK109" gate)|${CATK109##* }|$(kv109 "$UC2_109" uc)|$(kv109 "$UC2_109" std)|$(kv109 "$UC2_109" kept)|$(kv109 "$UC2_109" force | tr ',' '\n' | grep -E '^(install|standard):' | paste -sd, -)" \
      "saved|0|same|present|2:2:0:0|0/1|install:1,standard:2" \
  "109-pre2b the uCRM catalogue screen's records through $BV109's own writers, as an admin saves them (from: $UC0_109; each writer's answer, in order: $(kv109 "$CATK109" kinds) — no gate): the installation 9105, exactly two standard quotation records in force, each carrying a kit (1093, 1094), neither the fee nor the withheld support product; the withheld product not hidden (kept off the forms 0 of 1) — production's \"records carry neither fee; FW step 2 not done\" (FW-G1 c)"
echo "  note  RH-NOTE 109-pre2b: the catalogue screen's records as read after the save — $(kv109 "$UC2_109" force), direct mode $(kv109 "$UC2_109" direct), hidden $(kv109 "$UC2_109" hidden) (ids, never a name)"

# ── pre2c — the hardware list (MAP-seed pre3, F7): no row named like the withheld support product — production's is
# unrecorded (open question 3), so S0 has none; F7's rows are a case's fixture (kyc_add). ──
KY2_109="$(kyc109)"
check "$(case "$KY2_109" in kyc=absent) echo none ;; kyc=0:0:0:[0-9]*) echo none ;; *) echo "$KY2_109" ;; esac)" "none" \
  "109-pre2c the hardware list holds no row named like the withheld support product (FW-G1 d's counters: $KY2_109) — production's is unrecorded (MAP-seed open question 3), so S0 has none"

# ── pre3 — O-9 the way the owner reached it (MAP-seed pre4, F11; RD25): scripts/fee-amount-now.sh run as the owner ran it —
# its header's own command with "cd /opt/dishnet" made this clone's and " && git pull origin <branch>" taken out (asserted,
# the branch the script's own), YES typed through the pseudo-terminal. First: no process matches the tool's own pattern
# (read from the tool), and that reading bites — a process planted under a deploy script's name is found by it, then gone;
# no log of the tool's yet; the three texts interim. After: its saved line (the tool's own, counted once in it), exit 0; the
# three texts in k and s Part O-9's sentence, one text, its amount the stand-in's fee price by round trip (compared, never
# printed); its log mode 600, holding the amount and the fee's name (F1 (b)'s positive control: counted, never printed).
# The control: the same command again — nothing to do, exit 0, nothing written. ──
FAN109="$REPO/scripts/fee-amount-now.sh"
FAH109="$(python3 -I - "$FAN109" "$REPO" "$BRANCH109" <<'PY' 2>/dev/null
import re, sys
s = open(sys.argv[1], encoding='utf-8').read(); repo, br = sys.argv[2], sys.argv[3]
m = re.findall(r'^#   (cd /opt/dishnet && git pull origin (\S+) && bash scripts/fee-amount-now\.sh)$', s, re.M)
assert len(m) == 1 and m[0][1] == br, m
h, a, b, p = m[0][0], 'cd /opt/dishnet', 'cd ' + repo, ' && git pull origin ' + br
assert h.count(a) == 1 and h.count(p) == 1
t = h.replace(a, b, 1).replace(p, '', 1)
assert t == 'cd %s && bash scripts/fee-amount-now.sh' % repo and len(t) == len(h) - len(a) + len(b) - len(p)
print(t)
PY
)" || { echo "pre109:fan-line" >> "$SB/anchor-missing"; FAH109='false # <fee-amount-now line refused>'; }
FAPAT109="$(sed -nE "s/.*pgrep -f '([^']+)'.*/\1/p" "$FAN109" 2>/dev/null)"
FASAV109='== saved: the assistant names the fee with its amount from its next reply =='
FADONE109='All three already carry the sentence with this amount: nothing to do.'
( exec -a "deploy-5.18.999.sh" sleep 30 ) & FACTL109=$!; sleep 0.3
FAP0C_109="$(pgrep -f -- "$FAPAT109" 2>/dev/null | grep -cx "$FACTL109")"; kill "$FACTL109" 2>/dev/null; wait "$FACTL109" 2>/dev/null
FAP0_109="$(pgrep -f -- "$FAPAT109" 2>/dev/null | grep -c .)"
QW3A_109="$(qw109)"
check "$(git -C "$H109_ROOT" show "HEAD:scripts/fee-amount-now.sh" 2>/dev/null | cmp -s - "$FAN109" && echo head)|$(grep -c . <<<"$FAPAT109")|$FAP0C_109|$FAP0_109|$(ls -1 "$SALES104"/fee-amount-now-*.log 2>/dev/null | grep -c .)|$(grep -cxF "  say \"$FASAV109\"" "$FAN109")|$(grep -cF "\"$FADONE109\"" "$FAN109")|$(kv109 "$QW3A_109" st)|$(kv109 "$QW3A_109" sts)" \
      "head|1|1|0|0|1|1|interim|interim" \
  "109-pre3-0 before the owner's command: the clone's fee-amount-now.sh is HEAD's; no process matches the tool's own pattern — and that reading bites (a process planted under a deploy script's name found by it, then stopped); no log of the tool's yet; its saved and nothing-to-do lines its own, once each; the three texts interim in k and s"
OFA3_109="$(run_line109c "YES" "$FAH109")"; RFA3_109="$(rc109)"
FAL3_109="$(ls -1t "$SALES104"/fee-amount-now-*.log 2>/dev/null | head -1)"; KS3_109="$(sha256sum < "$DATA/kyc_config.json" 2>/dev/null | cut -c1-16)"
QW3_109="$(qw109 "$AMT1_109")"
check "$RFA3_109|$(has "$OFA3_109" "$FASAV109")|$(stat -c %a "$FAL3_109" 2>/dev/null)|$( [ "$(grep -cFf "$AMOUNTS109" "$FAL3_109" 2>/dev/null)" -ge 1 ] && echo amount)|$( [ "$(grep -cF -- "$(head -1 "$FWN109")" "$FAL3_109" 2>/dev/null)" -ge 1 ] && echo name)|$(kv109 "$QW3_109" st)|$(kv109 "$QW3_109" sts)|$(kv109 "$QW3_109" ks)|$(kv109 "$QW3_109" one)|$(kv109 "$QW3_109" amt)|$(kv109 "$QW3_109" ref)" \
      "0|yes|600|amount|name|o9|o9|same|yes|same|eq" \
  "109-pre3 O-9 the way the owner reached it: scripts/fee-amount-now.sh, its header's command with the git pull taken out (asserted), YES typed — saved, exit 0; the three texts in kyc_config.json and the store row Part O-9's sentence, one text, its amount the stand-in's fee price (round trip, compared, never printed); its log mode 600, holding the amount and the fee's name (F1 (b)'s positive control, counted)"
OFA3B_109="$(run_line109c "YES" "$FAH109")"
check "$(rc109)|$(has "$OFA3B_109" "$FADONE109")|$(has "$OFA3B_109" "$FASAV109")|$(sha256sum < "$DATA/kyc_config.json" 2>/dev/null | cut -c1-16)|$(kv109 "$(qw109 "$AMT1_109")" ref)" \
      "0|yes|no|$KS3_109|eq" \
  "109-pre3' the control: the same command again — 'nothing to do', exit 0, nothing saved, kyc_config.json byte for byte as the first run left it"
echo "  note  RH-NOTE 109-pre3: the amount is fictitious (MAP-seed F2); production's (O-9, 19 Dec) is never planted here. fee-amount-now.sh keeps no copy of the texts it replaces (its own text: only scripts/fee-amount-restore.sh puts the interim sentence back) — MAP-rehearse §5's 'kept copy mode 600' does not hold, measured; its log is what F1 (b) reads"

# ── pre4 — the eight new keys still absent after pre1–pre3 (MAP-seed pre8): no writer of 5.18.108's writes them (its
# set_config refuses all eight). ──
check "$(keys109)" "$EXPK109" \
  "109-pre4 the eight new keys of Parts E, V, U and O15 still absent in all four places after pre1–pre3"

# ── pre5 — win-back as production reads it (MAP-seed pre6, F14): notification_dedup present with no WB claim, wa_auto_sends
# with no winback row, under the rehearsal's clock (rh109q.py wb109: the wb mode's own SQL, asserted to stand in the script).
# Where the chain's book has no notification_dedup, it is made the way production's was — NotificationService::dedupMark
# through 3767406's own class (rh109-seed.php nd_make, kept first), then accepted as S0 by settle109 {"for":"nd_make"} (its
# keep taken away once its state is asserted; the seed's own names bind — there is no op nd_settle). nd_make answers
# nd=already where the table is there after all: then nothing was kept and nothing is settled. ──
WB0_109="$(wb109)"
case "$(kv109 "$WB0_109" table)" in
  absent)
    ND5_109="$(seedk109 "$BASE109" nd_make pre5-nd)"
    case "$(sd109 "$ND5_109" nd)" in
      made)
        NS5_109="$(seedk109 "$BASE109" settle109 pre5-nd '"for":"nd_make"')"
        if [ "$(sd109 "$NS5_109" op)" = settle109 ]; then
          check "$(sd109 "$ND5_109" op)|$(sd109 "$NS5_109" op)|$(sd109 "$NS5_109" for)|$(sd109 "$NS5_109" claims)|$(kept109)" "nd_make|settle109|nd_make|0|0" \
            "109-pre5a notification_dedup was absent from the chain's book: made by 3767406's NotificationService::dedupMark (rh109-seed.php nd_make, kept first), then settled into S0 (settle109 for nd_make: no claim, the keep taken away)"
        else
          # settle109 refused ((settle:nd), (keep:otherdata)): nd_make's keep stands — the plant put back by nd_back, and S0
          # is not made of it (one FAIL; nothing kept)
          NB5_109="$(seedk109 "$BASE109" nd_back pre5-nd)"
          check "refused:$(seedcode109 "$NS5_109" | grep . || echo nocode)|$(sd109 "$NB5_109" op)|$(kept109)" "settled|nd_back|0" \
            "109-pre5a settle109 did not accept nd_make's plant (rh109-seed.php's refusal, by its code): the plant put back by nd_back, nothing kept — S0 holds no notification_dedup of this rehearsal's"
        fi ;;
      already)
        check "$(sd109 "$ND5_109" op)|$(sd109 "$ND5_109" nd)|$(kept109)" "nd_make|already|0" \
          "109-pre5a nd_make found notification_dedup there after all (nd=already): nothing kept, nothing settled" ;;
      *)
        # a refusal, matched by its CODE (round 3), in the seed's interface order (round 4): ONE FAIL naming the code (a
        # refusal with none reads refused:nocode); THEN kept109 0 asserted — (nd:notmade) puts the book back itself and a
        # refusal before the keep keeps nothing; and only where something is still kept (its put-back failed: its message
        # says so) nd_back, said, so that nothing of pre5-nd stands to pre12
        check "refused:$(seedcode109 "$ND5_109" | grep . || echo nocode)" "made|already" \
          "109-pre5a nd_make did not make notification_dedup (rh109-seed.php's refusal, by its code: ${ND5_109:0:120}) — S0 lacks the table"
        K5A_109="$(kept109)"
        check "$K5A_109" "0" \
          "109-pre5a′ after nd_make's refusal nothing is kept: (nd:notmade) puts the book back itself (round 3), and a refusal before the keep keeps nothing"
        if [ "$K5A_109" != 0 ]; then
          NB5_109="$(seedk109 "$BASE109" nd_back pre5-nd)"
          echo "  note  RH-NOTE 109-pre5a: $K5A_109 file(s) still kept after nd_make's refusal (its own put-back did not hold) — nd_back run: $(sd109 "$NB5_109" op)$(seedcode109 "$NB5_109" | sed 's/^/ refused /'); kept now $(kept109) (109-pre12 reads kept109 0 again)"
        fi ;;
    esac ;;
  present) echo "  note  RH-NOTE 109-pre5a: notification_dedup is in the chain's book already — nothing written" ;;
  *) check "$WB0_109" "wb=read table=present|absent" "109-pre5a win-back could not be read" ;;
esac
WB5_109="$(wb109)"
check "$(kv109 "$WB5_109" wb)|$(kv109 "$WB5_109" table)|$(kv109 "$WB5_109" claims)|$(kv109 "$WB5_109" claimsall)|$(kv109 "$WB5_109" ledgertable)|$(kv109 "$WB5_109" ledgern)|$(kv109 "$WB5_109" sql)|$(kv109 "$WB5_109" now)|$(kept109)" \
      "read|present|0|0|present|0|same|clock|0" \
  "109-pre5 win-back as production reads it (F14): notification_dedup present with no WB claim in 45 days or at all, wa_auto_sends with no winback row in 60 days — read under the rehearsal's clock by the wb mode's own SQL, which stands in the script (sql=same); nothing kept"

# ── pre5b — the Knowledge Base as production holds it (MAP-seed pre5, F15): 3767406's own tools/seed_knowledge.php (no flag),
# through the stand-in docker as the book's owner, only where the book holds no row; then rh109q.py kb109 against the
# baseline's seed and the pin's (Git): every row as seeded, FEE_REGULATORY absent, the three rows Part FW's seed changes
# still the baseline's. The expected counts are read from Git, never typed. The tool finds its data folder itself
# (getDataDir); that it found the live one is asserted — no second book made inside the plugin. ──
KBE109="$(python3 -I - "$H109/basekb/$P/tools/knowledge_seed.json" "$(pinroot109)/tools/knowledge_seed.json" <<'PY' 2>/dev/null
import json, sys
def seed(f):
    d = json.load(open(f, encoding='utf-8'))
    return {str(i['item_key']): (i.get('kind', 'fact'), i.get('title', i['item_key']), i.get('answer', ''), i.get('wa_answer', ''))
            for i in d.get('items', []) if isinstance(i, dict) and 'item_key' in i}
b, p = seed(sys.argv[1]), seed(sys.argv[2])
out = ['rows=%d' % len(b)]
for k in ('TBC_REGULATORY', 'RULE_NEVER_CALCULATE_TAX', 'FEE_REGULATORY', 'TOTAL_TO_GET_CONNECTED'):
    out.append('%s=%s' % (k, 'absent' if k not in b else ('seed:same-both' if b.get(k) == p.get(k) else 'seed:same-base')))
print(' '.join(out))
PY
)"
KB0_109="$(kb109)"; KBN0_109="$( [ -e "$PD/data/plugin.sqlite3" ] && echo inside || echo none)"
case "$(kv109 "$KB0_109" kb):$(kv109 "$KB0_109" rows)" in
  absent:*|read:0)
    OKB5_109="$(LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" dk104 exec -u "$(owner104)" ucrm php "$IN_CONTAINER/tools/seed_knowledge.php" </dev/null)"   # the tool's own docstring's command, as the book's owner, under the clock
    echo "  note  RH-NOTE 109-pre5b: the chain's book held no Knowledge Base row — 3767406's own seed_knowledge.php run as the book's owner ($(grep -c . <<<"$OKB5_109") line(s) of output, not quoted)" ;;
  read:*) echo "  note  RH-NOTE 109-pre5b: the chain's book holds a Knowledge Base already ($(kv109 "$KB0_109" rows) rows) — nothing written; read as found" ;;
esac
KB5_109="$(kb109)"
check "$(kv109 "$KB5_109" kb)|rows=$(kv109 "$KB5_109" rows)|$(kv109 "$KB5_109" seed)|$(kv109 "$KB5_109" edited)|TBC_REGULATORY=$(kv109 "$KB5_109" TBC_REGULATORY)|RULE_NEVER_CALCULATE_TAX=$(kv109 "$KB5_109" RULE_NEVER_CALCULATE_TAX)|FEE_REGULATORY=$(kv109 "$KB5_109" FEE_REGULATORY)|TOTAL_TO_GET_CONNECTED=$(kv109 "$KB5_109" TOTAL_TO_GET_CONNECTED)|$KBN0_109|$( [ -e "$PD/data/plugin.sqlite3" ] && echo inside || echo none)" \
      "read|$(cut -d' ' -f1 <<<"$KBE109")|$(sed -E 's/^rows=//; s/ .*//' <<<"$KBE109")|0|$(cut -d' ' -f2- <<<"$KBE109" | tr ' ' '|')|none|none" \
  "109-pre5b the Knowledge Base as production holds it (F15): as many rows as 3767406's seed holds, every one as seeded, none hand-edited; FEE_REGULATORY absent; the three rows Part FW's seed changes the baseline's ($KBE109, read from Git); no book made inside the plugin's folder"

# ── pre6 — the follow-ups (MAP-seed F16, FIXTURES F16 and §4 pre6-0 … 6d; decided, round 2). Production runs
# followup_enabled and followup_auto_send ON (RD14), so S0 does. Before they are turned on, every conversation the chain
# left inside followup_scan's window (or newer) is made ineligible — aged out through the seed's own op, recorded by its
# ids and asserted by two readers (the seed's in PHP, fuwin in Python) — so that on Uganda master's pass has nothing to
# open, draft or send; fu_add's revived threads are planted only on a copy, where no master pass, no range sweep and no
# snapshot looks; and a control reading after master's pass asserts the Evolution stand-in received nothing outside a run.
# The range-free reading at S0 is not broken by fu_add's threads: they are planted where it does not look (the copy,
# removed before the step ends), never excluded from it. ──
# pre6-0 — as the chain left them, recorded whatever they are; the jobs' max age as THEY read it (round 3: rh109q.py fumax
# over <plugin>/data/config.json, <data>/config.json and kyc_config.json in PluginConfig's order — not k alone), and the
# window read with it: fuwin's max_h is those hours ('-': no file decides, the scan's own default, fumax's scan=)
FE0_109="$(kvs109 kjv followup_enabled)|$(kvs109 sjv followup_enabled)"; FA0_109="$(kvs109 kjv followup_auto_send)|$(kvs109 sjv followup_auto_send)"
FUMX109="$(fumax109)"; FUMAX109="$(kv109 "$FUMX109" fumax)"
FW60_109="$(fuwin109)"; FUMAXN109="$(kv109 "$FW60_109" max_h)"
check "$(kv109 "$FW60_109" fuwin)|$(kv109 "$FW60_109" sql)|$(kv109 "$FW60_109" now)|$(case "$FUMAXN109" in ''|*[!0-9.]*) echo "max:$FUMAXN109" ;; *) echo hours ;; esac)|$(case "$FUMAX109" in -|[0-9]*) echo usable ;; *) echo "fumax:${FUMX109:0:80}" ;; esac)|$( [ -n "$FUMAXN109" ] && [ "$FUMAXN109" = "$( [ "$FUMAX109" = - ] && kv109 "$FUMX109" scan || echo "$FUMAX109")" ] && echo agree || echo "differs:$FUMAXN109")" \
      "read|same|clock|hours|usable|agree" \
  "109-pre6-0 the follow-up window read as the chain left it (rh109q.py fuwin, under the clock; the scan's own candidate SQL standing in followup_scan.php): $(cut -d' ' -f2- <<<"$FW60_109") — followup_enabled $FE0_109, followup_auto_send $FA0_109 (k|s); the jobs' max age as they read it (rh109q.py fumax: $FUMX109) — a number or the scan's own default, never unusable — and fuwin's max_h those hours ($FUMAXN109 h)"
echo "  note  RH-NOTE 109-pre6-0: as the chain left them — followup_enabled $FE0_109, followup_auto_send $FA0_109 (kyc_config.json|the store row); the jobs' max age $FUMX109; the window: $(cut -d' ' -f2- <<<"$FW60_109")"
# pre6a — every stamp inside the window or newer aged out, kept first; then settled into S0. The seed reads the max age as the
# jobs do (jobs_root: the installed plugin root, whose data/config.json PluginConfig reads first — round 3); its reading and
# Python's are asserted equal in both of its answering branches; where it aged, every aged id and the exact shift go into
# $R109/fu_age-pre6-age.ids (0600), checked against the answer's own sha16 and counts — the step's record of what moved,
# after settle109 has taken the kept book away. A refusal is matched by its CODE: one FAIL, and nothing may stay kept.
idsha109() { if [ "${1:--}" = - ]; then echo -; else printf %s "$1" | sha256sum | cut -c1-16; fi; }   # idsha109 LIST — the seed's sha16 of a comma-joined id list ('-' for none)
idsn109() { if [ "${1:--}" = - ]; then echo 0; else tr ',' '\n' <<<"$1" | grep -c .; fi; }          # idsn109 LIST — how many ids
FAG109="$(seedk109 "$BASE109" fu_age pre6-age '"beyond_h":48,"jobs_root":"'"$PD"'"')"
FAGC109="$(seedcode109 "$FAG109")"
case "$(sd109 "$FAG109" kept)" in
  book)
    FST109="$(seedk109 "$BASE109" settle109 pre6-age '"for":"fu_age","jobs_root":"'"$PD"'"')"
    if [ "$(sd109 "$FST109" op)" = settle109 ]; then
      check "$(sd109 "$FAG109" op)|$(sd109 "$FAG109" fuage)|$(sd109 "$FAG109" win)|$(sd109 "$FAG109" openwin)|$(sd109 "$FAG109" approvedlive)|$(sd109 "$FAG109" kept_files)|$(sd109 "$FST109" op)|$(sd109 "$FST109" for)|$(sd109 "$FST109" win)|$(sd109 "$FST109" openwin)|$(sd109 "$FST109" approvedlive)|$(sd109 "$FST109" max_age_h)|$(sd109 "$FST109" max_from)|$(sd109 "$FST109" kept_files)" \
            "fu_age|aged|0|0|0|3|settle109|fu_age|0|0|0|$(sd109 "$FAG109" max_age_h)|$(sd109 "$FAG109" max_from)|0" \
        "109-pre6a every conversation the chain left inside followup_scan's window or newer ($(sd109 "$FAG109" aged) conversation(s), $(sd109 "$FAG109" aged_fu) open follow-up copy(ies)) aged out of it through rh109-seed.php fu_age (the book kept first, three files; its own scan comparison), so none lies in it, no open enquiry follow-up's copy is live and no approved draft's conversation is live; then settled into S0 (settle109 for fu_age, the same three counts 0, reading the same max age, the keep taken away)"
      FAIDS109="$R109/fu_age-pre6-age.ids"
      ( umask 077; { printf 'shift_s=%s\n' "$(sd109 "$FAG109" shift_s)"; printf 'ids=%s\n' "$(sd109 "$FAG109" ids_all)"; printf 'fuids=%s\n' "$(sd109 "$FAG109" fuids_all)"; } > "$FAIDS109" )
      FAI1_109="$(sed -n 's/^ids=//p' "$FAIDS109")"; FAI2_109="$(sed -n 's/^fuids=//p' "$FAIDS109")"
      check "$(stat -c %a "$FAIDS109" 2>/dev/null)|$(grep -c . "$FAIDS109" 2>/dev/null)|$(idsha109 "$FAI1_109")|$(idsn109 "$FAI1_109")|$(idsha109 "$FAI2_109")|$(idsn109 "$FAI2_109")|$(sed -n 's/^shift_s=//p' "$FAIDS109")|$(case "$(sd109 "$FAG109" shift_s)" in ''|*[!0-9]*) echo unread ;; 0) echo zero ;; *) echo seconds ;; esac)" \
            "600|3|$(sd109 "$FAG109" ids_sha)|$(sd109 "$FAG109" aged)|$(sd109 "$FAG109" fuids_sha)|$(sd109 "$FAG109" aged_fu)|$(sd109 "$FAG109" shift_s)|seconds" \
        "109-pre6a″′ the record of what fu_age moved, in full (round 3): $FAIDS109 (0600, three lines) holds every aged conversation id and every aged open follow-up id — their sha16 the answer's own ids_sha and fuids_sha, as many as it aged — and the exact shift in seconds (old stamp = new + shift_s), so the step's record says which rows moved and by how much after settle109 has taken the kept book away"
      echo "  note  RH-NOTE 109-pre6a: fu_age moved $(sd109 "$FAG109" aged) conversation stamp(s) back by $(sd109 "$FAG109" shift_s) s (about $(sd109 "$FAG109" shift_h) h; ids in $FAIDS109, sha16 $(sd109 "$FAG109" ids_sha); the first 40: $(sd109 "$FAG109" ids)) and $(sd109 "$FAG109" aged_fu) open follow-up copy(ies) (sha16 $(sd109 "$FAG109" fuids_sha)); before: win $(sd109 "$FAG109" win0), openwin $(sd109 "$FAG109" openwin0), approvedlive $(sd109 "$FAG109" approvedlive0); the book's digest before $(sd109 "$FAG109" dig)"
    else
      # settle109 refused ((settle:fuage:…), (keep:otherdata)): fu_age's keep stands — the book put back by fu_age_back, the
      # FAIL recorded, and the window is NOT emptied into S0
      FAB109="$(seedk109 "$BASE109" fu_age_back pre6-age)"
      check "refused:$(seedcode109 "$FST109" | grep . || echo nocode)|$(sd109 "$FAB109" op)|$(kept109)" "settled|fu_age_back|0" \
        "109-pre6a settle109 did not accept fu_age's plant (rh109-seed.php's refusal, by its code): the book put back by fu_age_back, nothing kept — the follow-up window was NOT emptied into S0"
    fi ;;
  none)
    check "$(sd109 "$FAG109" op)|$(sd109 "$FAG109" fuage)|$(sd109 "$FAG109" kept_files)|$(kept109)" "fu_age|none|0|0" \
      "109-pre6a nothing the chain left lies inside followup_scan's window (fu_age: nothing to age, nothing kept, nothing settled)" ;;
  *)
    # a refusal, matched by its CODE (round 3), in the seed's interface order (round 4): ONE FAIL naming the code (a refusal
    # with none reads refused:nocode — never "unread", which is a reader's word); THEN kept109 0 asserted — (fuage:notmoved)
    # and (fuage:notaged:…) put the book back themselves and a refusal before the keep keeps nothing; and only where
    # something is still kept (its message then says it could NOT be put back) fu_age_back, said, so that nothing of
    # pre6-age stands to pre12
    check "refused:${FAGC109:-nocode}" "aged|none" \
      "109-pre6a fu_age did not empty the follow-up window (rh109-seed.php's refusal, by its code: ${FAG109:0:160})"
    K6A_109="$(kept109)"
    check "$K6A_109" "0" \
      "109-pre6a″′ after fu_age's refusal nothing is kept: (fuage:notmoved) and (fuage:notaged:…) put the book back themselves (round 3), and a refusal before the keep keeps nothing"
    if [ "$K6A_109" != 0 ]; then
      FAB109="$(seedk109 "$BASE109" fu_age_back pre6-age)"
      echo "  note  RH-NOTE 109-pre6a: $K6A_109 file(s) still kept after fu_age's refusal (its own put-back did not hold) — fu_age_back run: $(sd109 "$FAB109" op)$(seedcode109 "$FAB109" | sed 's/^/ refused /'); kept now $(kept109) (109-pre12 reads kept109 0 again)"
    fi ;;
esac
FW6A_109="$(fuwin109)"
# the jobs' max age read twice, the same (round 3), in both of fu_age's answering branches (aged and none)
case "$(sd109 "$FAG109" fuage)" in
  aged|none)
    check "$(sd109 "$FAG109" max_age_h)|$(sd109 "$FAG109" max_from)|$(sd109 "$FAG109" max_unread)|$(sd109 "$FAG109" cfgroot)" "$(kv109 "$FW6A_109" max_h)|$(kv109 "$FUMX109" from)|$(kv109 "$FUMX109" unread)|jobs" \
      "109-pre6a″ the jobs' max age read twice, the same: rh109-seed.php fu_age's (PluginConfig::read through the installed plugin root, jobs_root) and Python's (rh109q.py fuwin's max_h; fumax's from= and unread=) — so the PHP and the Python windows are one window" ;;
esac
check "$(kv109 "$FW6A_109" win)|$(kv109 "$FW6A_109" cand)|$(kv109 "$FW6A_109" later)|$(kv109 "$FW6A_109" openwin)|$(kv109 "$FW6A_109" opendue)|$(kv109 "$FW6A_109" approvedlive)|$(kv109 "$FW6A_109" sql)|$(kv109 "$FW6A_109" now)|$(kept109)" \
      "0|0|0|0|0|0|same|clock|0" \
  "109-pre6a' the second reader, in Python (rh109q.py fuwin, under the clock, the jobs' max age): no conversation inside the window, no candidate by the scan's own SQL, none waiting to become one, no open enquiry follow-up live or due, no approved draft on a live conversation; nothing kept"
# pre6b — F16's revived follow-ups, on the copy only; and the window reader's positive control on the same copy. Every
# fu_add reads the max age as the jobs do (jobs_root, round 3), and each read109 fu is given it (MAXAGE: FUMAX109)
FUC109="$H109/fucopy"; rm -rf "$FUC109"; mkdir -p "$FUC109"
sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
FUCP109="$(python3 -I - "$DATA/plugin.sqlite3" "$FUC109/plugin.sqlite3" <<'PY' 2>/dev/null
import sqlite3, sys
s = sqlite3.connect('file:%s?mode=ro' % sys.argv[1], uri=True, timeout=15)
d = sqlite3.connect(sys.argv[2])
s.backup(d); d.close(); s.close()
print('copied')
PY
)"
for f109 in kyc_config.json config.json; do [ ! -f "$DATA/$f109" ] || cp -p "$DATA/$f109" "$FUC109/$f109"; done
: > "$FUC109/.rh109-copy"; chown -R 1000:1000 "$FUC109"; chmod 700 "$FUC109"
AGO6B_109=$(( $(n103 "${FUMAXN109%%.*}") + 48 ))   # two days beyond the jobs' max age (fuwin's max_h)
FUA109="$(seed109 "$BASE109" "[{\"op\":\"fu_add\",\"keep\":\"$KEEP109\",\"tag\":\"pre6b-fu\",\"threads\":3,\"ago_h\":$AGO6B_109,\"jobs_root\":\"$PD\"}]" "$FUC109")"
FUB109="$(read109 fu "$BASE109" "$FUC109" "${FUMAX109:--}")"; FUP109="$(read109 fu "$(pinroot109)" "$FUC109" "${FUMAX109:--}")"
FUK109="$(seed109 "$BASE109" "[{\"op\":\"fu_back\",\"keep\":\"$KEEP109\",\"tag\":\"pre6b-fu\"}]" "$FUC109")"
FUI109="$(seed109 "$BASE109" "[{\"op\":\"fu_add\",\"keep\":\"$KEEP109\",\"tag\":\"pre6b-in\",\"threads\":1,\"ago_h\":30,\"jobs_root\":\"$PD\"}]" "$FUC109")"
FWC109="$(fuwin109 "$FUC109")"
FUIK109="$(seed109 "$BASE109" "[{\"op\":\"fu_back\",\"keep\":\"$KEEP109\",\"tag\":\"pre6b-in\"}]" "$FUC109")"
FWC2_109="$(fuwin109 "$FUC109")"
rm -rf "$FUC109"
check "$FUCP109|$(sd109 "$FUA109" op)|$(sd109 "$FUA109" window)|$(sd109 "$FUA109" copy)|$(sd109 "$FUA109" max_from)|$(sd109 "$FUA109" kept_files)|$(kv109 "$FUB109" fu)|$(kv109 "$FUB109" threads)|$(kv109 "$FUB109" esc)|$(kv109 "$FUB109" due)|$(kv109 "$FUB109" outwin)|$(kv109 "$FUB109" arity)|$(kv109 "$FUB109" max_h)|$(kv109 "$FUP109" threads)|$(kv109 "$FUP109" esc)|$(kv109 "$FUP109" due)|$(kv109 "$FUP109" outwin)|$(kv109 "$FUP109" arity)|$(kv109 "$FUP109" max_h)|$(sd109 "$FUK109" op)|$(sd109 "$FUK109" kept_files)" \
      "copied|fu_add|out|1|$(kv109 "$FUMX109" from)|3|read|3|3|0|3|3|$FUMAXN109|3|0|3|3|4|$FUMAXN109|fu_back|0" \
  "109-pre6b F16 on a copy of the book (never the live one): three enquiry threads planted by 3767406's own ConversationService ${AGO6B_109} h back, two days beyond the jobs' max age ($FUMAXN109 h, read as they read it) — so followup_scan would never open them — read by each release's own follow-up text rule, each reader given that max age (max_h): 3767406's (threadText with three arguments) closes all three escalated, the pin's (four) finds all three due — Part FW's strip; the plant put back, nothing left under its tag"
check "$(sd109 "$FUI109" op)|$(sd109 "$FUI109" window)|$(sd109 "$FUI109" past_quiet)|$(kv109 "$FWC109" win)|$(kv109 "$FWC109" cand)|$(kv109 "$FWC109" sql)|$(sd109 "$FUIK109" op)|$(kv109 "$FWC2_109" win)|$( [ -e "$FUC109" ] && echo left || echo gone)|$(kept109)|$(grep -rlaE "$RX109" "$DATA" 2>/dev/null | grep -c .)" \
      "fu_add|in|1|1|1|same|fu_back|0|gone|0|0" \
  "109-pre6b' the window reader's positive control, on the same copy: one thread planted 30 h back (inside the window, past the quiet hours: past_quiet) is the one conversation fuwin finds in the window and the one candidate the scan's own SQL counts — the same reading that reads 0 on the live book; put back, it reads 0 again; the copy removed, nothing kept, none of 109's numbers in the live data folder"
# pre6c — the switches on, as production runs them: 5.18.108's own set_config (the owner's printed form, setcfg106), each only
# where the chain's value is not on in both places
onv109() { case "${1:-}" in '"1"'|1|true|'"true"'|'"on"'|'"yes"') echo on ;; *) echo off ;; esac; }   # onv109 JSON — a switch's value in k, on or off (the set_config forms; anything else off)
for k109 in followup_enabled followup_auto_send; do
  if [ "$(onv109 "$(kvs109 kjv "$k109")")$(onv109 "$(kvs109 sjv "$k109")")" = onon ]; then
    echo "  note  RH-NOTE 109-pre6c: $k109 already on in kyc_config.json and the store row — not set again"
  else
    O6C_109="$(setcfg106 "$k109" 1)"
    check "$(setrc106)|$(grep -cxF "  $k109 = 1" <<<"$O6C_109")" "0|1" \
      "109-pre6c $k109 set to 1, as production runs it (RD14), through 5.18.108's installed set_config.php as the book's owner, under the clock: its line '  $k109 = 1', exit 0"
  fi
done
PL6C_109="$(places109 followup_enabled followup_auto_send)"
FE6_109="$(kvs109 kjv followup_enabled)|$(kvs109 sjv followup_enabled)"; FA6_109="$(kvs109 kjv followup_auto_send)|$(kvs109 sjv followup_auto_send)"
check "$(tr ' ' '\n' <<<"$PL6C_109" | sed -E 's/^([a-z_]+)=k:([a-z0-9]+),s:([a-z0-9]+),.*/\1:\2:\3/' | paste -sd, -)|$(onv109 "${FE6_109%%|*}")$(onv109 "${FE6_109#*|}")$(onv109 "${FA6_109%%|*}")$(onv109 "${FA6_109#*|}")" \
      "followup_enabled:v1:v1,followup_auto_send:v1:v1|onononon" \
  "109-pre6c both follow-up switches on in kyc_config.json and the store row (rh109q.py places109: $PL6C_109) — S0 as production runs it (RD14)"
# pre6d — the control: one master pass with the four follow-up jobs due, inside followup_send's sending hours (09:00 Kampala
# on the next date that is not a Sunday: H106's kwin106 — outside them no send could happen and the reading would prove
# nothing); each job RUN in master's own output; the Evolution stand-in not called; nothing in the window after. On Uganda
# followup_close ends with FollowUpService::expireStale (3767406 cron/followup_close.php:85–92; FollowUpService.php:218–239):
# up to 200 open enquiry follow-ups whose customer, by the row's copy AND the conversation's, wrote before staleBefore —
# every one fu_age aged, and any the chain left stale — close 'expired'. That is correct behaviour, so it is COUNTED, never
# assumed away (decided, round 4; fu_age is not changed for it): before the pass rh109q.py fuwin reads expire=, the rows
# expireStale's own query selects under the pass's clock and max age; after it the open enquiry follow-ups are fewer by
# exactly that, followup_close's own line says exactly that (closed=0 expired=<n>, no line where it closes none), and the
# approved drafts fall by exactly the approved drafts on the rows it expires (expireappr=; round 4's check)
clk_to104 "$(kwin106)" || true
idle104; E6D0_109="$(evo_calls)"; T6D_109="$(fnow104)"; FW6D0_109="$(fuwin109)"
R6D_109="$(master104 109-pre6d followup_close followup_scan followup_run followup_send)"; F6D_109="$R104/logs/master-109-pre6d.out"
idle104; E6D1_109="$(evo_calls)"; FW6D_109="$(fuwin109)"
X6D_109="$(kv109 "$FW6D0_109" expire)"; O6D0_109="$(kv109 "$FW6D0_109" open)"; A6D0_109="$(kv109 "$FW6D0_109" approved)"
# expireStale's rows may carry approved drafts (FS-13: H106 planted some), and fuwin counts approved drafts on OPEN rows
# only, so the approved drafts fall by exactly expireappr= (round 4's check, new problem 1); followup_close's own loop
# runs before expireStale, so a row it closes never reaches expireStale and closed=0 holds only while closable= is 0 —
# 109-pre6d-0 asserts that before the pass, by its own name, so a closable row cannot corrupt the close-line comparison
XA6D_109="$(kv109 "$FW6D0_109" expireappr)"; CL6D_109="$(kv109 "$FW6D0_109" closable)"
check "closable=${CL6D_109:-unread}" "closable=0" \
  "109-pre6d-0 before master's pass no open enquiry follow-up is one followup_close's own loop would close (rh109q.py fuwin's closable=, a lower bound; its whole reading: $FW6D0_109)"
XO6D_109="$(case "$X6D_109:$XA6D_109:$O6D0_109:$A6D0_109" in *[!0-9:]*|:*|*::*|*:) echo "unread:$X6D_109:$XA6D_109:$O6D0_109:$A6D0_109" ;; *) echo "$(( O6D0_109 - X6D_109 )):$(( A6D0_109 - XA6D_109 ))" ;; esac)"
XL6D_109="$(case "$X6D_109" in ''|*[!0-9]*) echo "unread:$X6D_109" ;; 0) echo none ;; *) echo "[followup_close] closed=0 expired=$X6D_109" ;; esac)"
FC6D_109="$(grep -oE '\[followup_close\] closed=[0-9]+( expired=[0-9]+)?' "$F6D_109" 2>/dev/null | tail -n1)"
check "$( [ "$(kdow104 "$T6D_109")" != 7 ] && echo weekday)|$(H6D=$(TZ=Africa/Kampala date -d "@$T6D_109" +%H); [ "$((10#$H6D))" -ge 8 ] && [ "$((10#$H6D))" -le 19 ] && echo window)|$R6D_109|$(for j109 in followup_close followup_scan followup_run followup_send; do grep -c "\] \[master\] RUN $j109\$" "$F6D_109" 2>/dev/null; done | paste -sd, -)|$(( E6D1_109 - E6D0_109 ))|$(kv109 "$FW6D_109" cand)|$(kv109 "$FW6D_109" opendue)|$(kv109 "$FW6D_109" approvedlive)|$(kv109 "$FW6D_109" open):$(kv109 "$FW6D_109" approved)|${FC6D_109:-none}" \
      "weekday|window|0|1,1,1,1|0|0|0|0|$XO6D_109|$XL6D_109" \
  "109-pre6d the control after master's pass ($(kday104 "$T6D_109") $(TZ=Africa/Kampala date -d "@$T6D_109" +%H:%M) Kampala, inside followup_send's sending hours, both switches on): followup_close, followup_scan, followup_run and followup_send each RUN in master's own output, exit 0; the Evolution stand-in received nothing; still no candidate, no open follow-up due, no approved draft on a live conversation; the open enquiry follow-ups fewer by exactly the ${X6D_109:-?} FollowUpService::expireStale closes (read before the pass by its own query: rh109q.py fuwin's expire=, the pass's clock and max age; ${O6D0_109:-?} before), followup_close's own line saying exactly that (closed=0 expired=${X6D_109:-?}, no line where it closes none), and the approved drafts fewer by exactly the ${XA6D_109:-?} on the rows it expires (${A6D0_109:-?} before; closable=${CL6D_109:-?}) — nothing opened, drafted or sent; 108-10a's Evolution reading (nothing outside a run) holds from S0 on"

# ── pre7 — the settings text (S108H's pre2, one release on): v10 cannot be planted — its bytes are production's, in no file of
# this repository — so the RH107SECRET- text 107-pre5 planted stays, read in both places (its sha256 prefix, never the text). ──
check "$(kvs109 ksha bot_custom_instructions)|$(kvs109 ssha bot_custom_instructions)" "${TX107:0:12}|${TX107:0:12}" \
  "109-pre7 the settings text is still the RH107SECRET- text 107-pre5 planted, in kyc_config.json and the store row (its sha256 prefix, never the text)"
echo "  note  RH-NOTE 109-pre7: v10 is not planted — its bytes are production's, in no file here; SA reads 'not v10' (a plain note, QD17)"

# ── pre8 — 109's own numbers read again at S0 (S108H's pre9, one release on): all 100 in the chain's names pattern and in
# phones109.txt, the forms file 0600, RH109SECRET- in the names pattern; none of the range in the data folders, the records
# or the stand-in uCRM after 109-pre's writes (the copy of pre6b removed) — the control, 106's range, still found in the data
# folder by the same reading. ──
NP8_109="$(for i109 in $(seq -w 0 99); do grep -qxF -- "$(ph109 "$i109")" "$NAMES104" 2>/dev/null && echo x; done | grep -c .)"
NF8_109="$(for i109 in $(seq -w 0 99); do grep -qxF -- "$(ph109 "$i109")" "$R109/phones109.txt" 2>/dev/null && echo x; done | grep -c .)"
ND8_109="$(grep -rlaE "$RX109" "$DATA" "$PD/data" "$RECS" "$U99" 2>/dev/null | wc -l | tr -d ' ')"
NDC8_109="$(grep -rlaE "$RXC108" "$DATA" 2>/dev/null | wc -l | tr -d ' ')"
check "$NP8_109|$NF8_109|$ND8_109|$( [ "$(n103 "$NDC8_109")" -ge 1 ] && echo read)|$(stat -c %a "$FORMS109" 2>/dev/null)|$(grep -cxF 'RH109SECRET-' "$NM109F" 2>/dev/null)|$( [ -e "$DATA/.rh109-copy" ] && echo marker || echo nomarker)" \
      "100|100|0|read|600|1|nomarker" \
  "109-pre8 109's own numbers ($PR109<NN>) read again at S0: all 100 in the names pattern and in phones109.txt, the forms file 0600, RH109SECRET- in the names pattern; none in the data folders, the records or the stand-in uCRM after 109-pre's writes — 106's range found in the data folder by the same reading; the live data folder holds no copy marker (.rh109-copy: fu_add and fu_back acted on the copy alone, round 3)"

# ── pre9 — 108's archived plans still in the stand-in (MAP-rehearse §5 pre9): A (#$PA108, archived exactly true) and B
# (#$PB108, archived 1) as 108-pre8 planted them, read by SA's own rule (rh109q.py plans109, unchanged — RD11), with O15's
# two plans beside them, no flag at all. The expected reading is 108-pre8's own (PL8_108) with those two rows added. ──
PL9X109="$(python3 -I -c 'import re, sys
r = sys.argv[1]
def bump(m): return "%s=%d" % (m.group(1), int(m.group(2)) + 2)
t, n = re.subn(r"\b(rows|noflag)=([0-9]+)\b", bump, r)
print(t if n == 2 else "unread")' "$PL8_108" 2>/dev/null)"
check "$(uplans109)" "$PL9X109" \
  "109-pre9 108's archived plans as 108-pre8 planted them — #$PA108 archived exactly true, #$PB108 archived 1 — with O15's two plans beside them, no flag at all (rh109q.py plans109, SA's rule unchanged: 108-pre8's reading with two rows more)"

# ── pre10 — PERSONA measured (MAP-rehearse §4; root docs/81 §R.6 RD16; QD23's rule). The SCRIPT'S OWN PERSONA_PHP and
# persona_state cut from DEPLOY109 — from the line PERSONA_PHP="$(cat <<'PHP' to the heredoc's first close after it, then
# exactly three "# " comment lines, then the function to its closing brace; every boundary a registered text, both docker
# exec lines among them — run as the script runs it: through the stand-in docker as the book's owner, IN_CONTAINER and the
# data folder as the script derives them, a fresh MAP_SALT, FW_PROMPT_SHA the script's own, under the rehearsal's clock.
# Its roots as the script makes them: CHK_PARTS — the script's own line — at 3767406 (BASE) and at the pin with AP_TEST,
# LEGAL_TEST and FW_PROMPT (PIN, the script's own line chkpin109). Comparisons, BASE against: PIN with PIN's fixture — A10's
# form, PERSONA_SIGNATURE; the pin's whole tree with the fixture — R16's form, which must read the same; the installed tree
# (3767406 now) with no fixture — RB's form, PERSONA_RB_SIGNATURE; NEG (BASE whose brain appends a line, asserted) — every
# case differing. The fixture's own controls: FXZ (a copy whose replacement 1 old text occurs nowhere, passed at its own
# sha) must refuse with a zero count, FXS (the real fixture under a wrong sha) must refuse as ?repl:fixture. ──
PL10_109="$(places109 quote_fees_enabled connection_quote_full_enabled followup_enabled followup_auto_send)"
check "$(tr ' ' '\n' <<<"$PL10_109" | grep -E '^(quote_fees_enabled|connection_quote_full_enabled)=' | sed -E 's/=.*,s:([a-z0-9]+),p:([a-z0-9]+),d:([a-z0-9]+)$/:\1:\2:\3/' | paste -sd, -)|$(kvs109 sjv quote_fees_enabled connection_quote_full_enabled)|$(kvs109 kjv quote_fees_enabled connection_quote_full_enabled)|$(kvs109 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(kv109 "$(qw109 "$AMT1_109")" st)|$(kv109 "$(ahe108)" ahe)|$(kvs109 ksha bot_custom_instructions)|$(keys109)|$(tr ' ' '\n' <<<"$PL10_109" | grep -E '^followup_' | sed -E 's/^([a-z_]+)=k:([a-z0-9]+),s:([a-z0-9]+),.*/\1:\2:\3/' | paste -sd, -)|$(live)" \
      "quote_fees_enabled:absent:absent:absent,connection_quote_full_enabled:absent:absent:absent|absent|absent|absent|absent|\"1\"|\"1\"|\"1\"|o9|on|${TX107:0:12}|$EXPK109|followup_enabled:v1:v1,followup_auto_send:v1:v1|$P108" \
  "109-pre10-0 the state PERSONA reads: Part QF's two switches absent in all four places (the store row, <plugin>/data/config.json and <data>/config.json by rh109q.py places109; kyc_config.json and the store row by kvs109 too); K, Q and W.1 '1'; O-9's sentence (by class and round trip, never a sha of the sentence); ai_hardware_expert on; the RH107SECRET- settings text; no E, V, U or O15 key; followup_enabled and followup_auto_send on (F16, round 2); $P108 serving"
PFRAG109="$(python3 -I - "$DEPLOY109" "$(qtv109 pphpo109)" "$(qtv109 phpheredoc109)" "$(qtv109 pstate109)" "$(qtv109 pexa109)" "$(qtv109 pexb109)" <<'PY' 2>/dev/null
import sys
src, opn, end, head, ea, eb = sys.argv[1:7]
s = open(src, encoding='utf-8').read()
assert s.count('\n' + opn + '\n') == 1, 'open'
i = s.index('\n' + opn + '\n') + 1
j = s.index(end + '\n', i)                     # the heredoc's first close after its opening: PERSONA_PHP's own
assert s[i:j].count('\nPHP\n') == 0 and s[i + len(opn) + 1:j].count('\n') > 20, 'body'
assert 'promptPreview' in s[i:j] and '$fixSha' in s[i:j], 'PERSONA_PHP'
k = j + len(end) + 1
L = s[k:].split('\n')
assert all(l.startswith('# ') for l in L[:3]) and L[3] == head, 'exactly three comment lines, then the function'
h = k + sum(len(l) + 1 for l in L[:3])
e = s.index('\n}\n', h)
fn = s[h:e + 3]
assert fn.count(ea) == 1 and fn.count(eb) == 1 and fn.count('docker exec') == 2, 'exec lines'
sys.stdout.write(s[i:k] + fn)
PY
)" || echo "pre109:persona-cut" >> "$SB/anchor-missing"
PLG109="$(sv109e "$DEPLOY109" PLUGIN)"; FWP109="$(sv109e "$DEPLOY109" FW_PROMPT)"; FWS109="$(sed -nE 's/^FW_PROMPT="[^"]*"; FW_PROMPT_SHA="([0-9a-f]{64})"$/\1/p' "$DEPLOY109" | head -1)"
P10D109="$H109/persona109"; rm -rf "$P10D109"; mkdir -p "$P10D109/base" "$P10D109/pin" "$P10D109/neg" "$P10D109/fx"
CHKP109="$(qtv109 chkparts109)"; CHKP109="${CHKP109#CHK_PARTS=\"}"; CHKP109="${CHKP109%\"}"
for v109 in PLUGIN LOCK_TEST MAIN; do CHKP109="${CHKP109//\$$v109/$(sv109e "$DEPLOY109" "$v109")}"; done
read -r -a CHKA109 <<< "$CHKP109"
P10A109="$( { git -C "$REPO" archive "$B109F" "${CHKA109[@]}" > "$P10D109/base.tar" && tar --no-same-owner -xf "$P10D109/base.tar" -C "$P10D109/base" && echo base; } 2>/dev/null)|$( { git -C "$REPO" archive "$P109F" "${CHKA109[@]}" "$PLG109/$(sv109e "$DEPLOY109" AP_TEST)" "$PLG109/$(sv109e "$DEPLOY109" LEGAL_TEST)" "$PLG109/$FWP109" > "$P10D109/pin.tar" && tar --no-same-owner -xf "$P10D109/pin.tar" -C "$P10D109/pin" && echo pin; } 2>/dev/null)"
rm -f "$P10D109/base.tar" "$P10D109/pin.tar"
P10B109="$P10D109/base/$PLG109"; P10P109="$P10D109/pin/$PLG109"; P10N109="$P10D109/neg/$PLG109"; P10F109="$P10P109/$FWP109"
cp -a "$P10B109" "$P10D109/neg/" 2>/dev/null
P10E109="$(python3 -I - "$P10N109/lib/DishNetAiBrain.php" <<'PY' 2>/dev/null
import sys
f = sys.argv[1]
s = open(f, encoding='utf-8').read()
a = '        return $this->buildSystemPrompt($context);\n'
b = '        return $this->buildSystemPrompt($context) . "\\nRH109SECRET-persona-control";\n'
assert s.count(a) == 1 and s.count(b) == 0, s.count(a)
t = s.replace(a, b, 1)
assert t.count(b) == 1 and t.count(a) == 0 and len(t) == len(s) - len(a) + len(b)
open(f, 'w', encoding='utf-8').write(t)
print('neg')
PY
)" || echo "pre109:persona-neg" >> "$SB/anchor-missing"
# FXZ: the pin's fixture with replacement 1's old text altered (one character appended inside it), so that it occurs in no
# conversation; its own sha passed for that call alone. The alteration is asserted: the old text once in the file, its
# altered form once after, nothing else changed.
cp -p "$P10F109" "$P10D109/fx/fw_prompt_zero.php" 2>/dev/null
P10Z109="$(python3 -I - "$P10D109/fx/fw_prompt_zero.php" <<'PY' 2>/dev/null
import re, sys
f = sys.argv[1]
s = open(f, encoding='utf-8').read()
m = re.search(r"FW_PROMPT_REPLACEMENTS\s*=\s*\[\s*\[\s*'((?:[^'\\]|\\.)*)'", s)
assert m, 'the first pair'
old = m.group(1)
new = old + ' RH109SECRET-zero'
assert s.count("'" + old + "'") == 1 and s.count("'" + new + "'") == 0
t = s[:m.start(1)] + new + s[m.end(1):]
assert t.count("'" + new + "'") == 1 and len(t) == len(s) + len(' RH109SECRET-zero')
open(f, 'w', encoding='utf-8').write(t)
print('zero')
PY
)" || echo "pre109:persona-fxz" >> "$SB/anchor-missing"
FXZS109="$(sha256sum < "$P10D109/fx/fw_prompt_zero.php" 2>/dev/null | cut -c1-64)"
chmod -R a+rX "$P10D109"; chmod 755 "$P10D109"
bs109() { sha256sum < "$1" 2>/dev/null | cut -c1-16; }                                                          # bs109 FILE — its sha256 prefix
gs109() { git -C "$REPO" show "$1:$P/$2" 2>/dev/null | sha256sum | cut -c1-16; }                                # gs109 COMMIT PATH — Git's, by sha256 prefix
PO109="$(owner104)"; PSALT109="$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')"
pers109() {   # pers109 BASE OTHER [FIXTURE [SHA]] — the script's own persona_state, run as the script runs it (above); SHA, for this
              # call only, the fixture's sha in FW_PROMPT_SHA's place (FXZ, FXS); else the script's own
  env PATH="$SB/datebin:$SB/bin:$PATH" LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" DB_OWNER="$PO109" CONTAINER=ucrm \
      IN_CONTAINER="$IN_CONTAINER" PDD_IN="$PDD104_IN" MAP_SALT="$PSALT109" FW_PROMPT_SHA="${4:-$FWS109}" \
      bash -c "$PFRAG109"$'\n''persona_state "$1" "$2" "$3"' pers109 "$1" "$2" "${3:-}" 2>/dev/null
}
pshape109() {   # pshape109 LINE [neg] — persona_state's line read (S108H's pshape108, unchanged): ok, caught, or what it read
  python3 -I -c 'import re, sys
r, neg = sys.argv[1], len(sys.argv) > 2
m = re.fullmatch(r"cases=([1-9][0-9]*) same=([0-9]+) differs=([^ ]+) control=(same|differs) base-ignores=(yes|no)", r)
if not m:
    print("unread:" + r[:60]); sys.exit(0)
n, s, d, c, b = int(m.group(1)), int(m.group(2)), m.group(3), m.group(4), m.group(5)
dl = [] if d == "-" else d.split(",")
if len(set(dl)) != len(dl) or s + len(dl) != n:
    print("inconsistent:" + r); sys.exit(0)
if neg:
    print("caught" if s == 0 and len(dl) == n and c == "differs" and b == "no" else "missed:" + r)
else:
    print("ok" if c == "same" and b == "no" else "controls:" + r)' "$@"
}
check "$( [ -n "$PFRAG109" ] && echo cut)|$( [ "${#CHKA109[@]}" -ge 1 ] && case "$CHKP109" in *'$'*) echo unexpanded ;; *) echo parts ;; esac)|$P10A109|$P10E109|$P10Z109|$(php -l "$P10N109/lib/DishNetAiBrain.php" >/dev/null 2>&1 && echo lint)|$(php -l "$P10D109/fx/fw_prompt_zero.php" >/dev/null 2>&1 && echo lint)|$(bs109 "$P10B109/lib/DishNetAiBrain.php")|$(bs109 "$P10P109/lib/DishNetAiBrain.php")|$(bs109 "$P10F109")|$( [ "$(sha256sum < "$P10F109" | cut -c1-64)" = "$FWS109" ] && echo fwsha)|$( [ "$FXZS109" != "$FWS109" ] && [ "${#FXZS109}" = 64 ] && echo fxzsha)|$(case "$PO109" in 0:*|'') echo root ;; *) echo owner ;; esac)" \
      "cut|parts|base|pin|neg|zero|lint|lint|$(gs109 "$B109F" lib/DishNetAiBrain.php)|$(gs109 "$P109F" lib/DishNetAiBrain.php)|$(gs109 "$P109F" "$FWP109")|fwsha|fxzsha|owner" \
  "109-pre10a the measurement's means: the script's own PERSONA_PHP and persona_state cut from it (three comment lines between, asserted); CHK_PARTS as the script states it, its names expanded from the script; the roots as the script makes them — 3767406's and the pin's (with AP_TEST, LEGAL_TEST and the fixture), each brain and the fixture Git's own, the fixture at the script's FW_PROMPT_SHA; the negative control's brain appending a line, the zero-count fixture's first old text altered — each linted; run as the book's owner"
PSA109="$(pers109 "$P10B109" "$P10P109" "$P10F109")"; PSR109="$(pers109 "$P10B109" "$H109/pin/$P" "$P10F109")"
PSB109="$(pers109 "$P10B109" "$IN_CONTAINER")"; PSN109="$(pers109 "$P10B109" "$P10N109")"
PSZ109="$(pers109 "$P10B109" "$P10P109" "$P10D109/fx/fw_prompt_zero.php" "$FXZS109")"
PSS109="$(pers109 "$P10B109" "$P10P109" "$P10F109" "$(printf '%064d' 0)")"
check "$(pshape109 "$PSA109")|$( [ "$PSA109" = "$PSR109" ] && echo a10r16 || echo "r16:$PSR109")|$(pshape109 "$PSB109")|$(pshape109 "$PSN109" neg)|$(case "$PSZ109" in '?repl:'*:0) echo zero ;; *) echo "fxz:${PSZ109:0:40}" ;; esac)|$PSS109" \
      "ok|a10r16|ok|caught|zero|?repl:fixture" \
  "109-pre10 PERSONA measured by the script's own persona_state on production's state now: A10's form (3767406 with Part FW's two declared replacements put in, against the pin's copy) $PSA109 — its controls holding; R16's form (against the pin's whole tree) the same, so one PERSONA_SIGNATURE serves both; RB's form (against the installed 3767406, no replacement) $PSB109; the negative control caught (every case differing); the fixture's controls: a replacement found nowhere refused with its zero count ($PSZ109), the real fixture under a wrong sha refused ($PSS109)"
PV109="$(env PATH="$SB/datebin:$SB/bin:$PATH" docker exec -u "$PO109" ucrm php -r 'echo PHP_VERSION;' 2>/dev/null </dev/null)"
PHPS109="$(for d109 in /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin; do ls -1d "$d109"/php[0-9]* 2>/dev/null; done | xargs -r readlink -f 2>/dev/null | grep -E '/php[0-9]+\.[0-9]+$' | LC_ALL=C sort -u | paste -sd' ' -)"
PROD109="$(python3 -I - "$H109_ROOT/wip/derive-5.18.109/partT.py" <<'PY' 2>/dev/null
import ast, re, sys
v = {t.id: n.value.value for n in ast.parse(open(sys.argv[1], encoding='utf-8').read()).body if isinstance(n, ast.Assign)
     for t in n.targets if getattr(t, 'id', '') == 'PERSONA_PROV' and isinstance(n.value, ast.Constant)}
m = re.findall(r'production runs PHP ([0-9]+\.[0-9]+\.[0-9]+)', v.get('PERSONA_PROV', ''))
print(m[0] if len(m) == 1 else '')
PY
)"
PHPTXT109="$PV109 — no PHP ${PROD109%.*} in the rehearsal's container (${PHPS109// /, } only; the stand-in docker runs the host's php); production runs $PROD109"
check "$(case "$PV109" in 8.3.[0-9]*) echo 8.3 ;; *) echo "php:$PV109" ;; esac)|$(tr ' ' '\n' <<<"$PHPS109" | grep -c "/php${PV109%.*}\$")|$( [ -n "$PROD109" ] && tr ' ' '\n' <<<"$PHPS109" | grep -c "/php${PROD109%.*}\$")|$(grep -cE '^8\.1\.[0-9]+$|^8\.3\.[0-9]+$' <<<"$PV109")" "8.3|1|0|1" \
  "109-pre10' the PHP the measurement ran on, read through the same exec path: $PV109 — 8.3.x, its binary among those the stand-in's PATH holds ($PHPS109), none of production's ${PROD109%.*} (partT's own record: production runs $PROD109) — a changed container is said, never absorbed; the text persona109.py checks: '$PHPTXT109'"
if [ "$PERSONA109" = measured ]; then
  # partT records the measurement and the script carries it — both read here, never typed (a record always; a development
  # run once the measuring run is recorded)
  PT10_109="$(python3 -I - "$H109_ROOT/wip/derive-5.18.109/partT.py" <<'PY' 2>/dev/null
import ast, sys
v = {}
for n in ast.parse(open(sys.argv[1], encoding='utf-8').read()).body:
    if isinstance(n, ast.Assign):
        for t in n.targets:
            if getattr(t, 'id', '') in ('PERSONA', 'PERSONA_MEASURED_PHP', 'PERSONA_MEASURED_ON'):
                v[t.id] = ast.literal_eval(n.value)
p = v.get('PERSONA', {})
print('%s|%s|%s|%s' % (p.get('PERSONA_SIGNATURE', '?'), p.get('PERSONA_RB_SIGNATURE', '?'), v.get('PERSONA_MEASURED_ON', '?'), v.get('PERSONA_MEASURED_PHP', '?')))
PY
)"
  check "$PSA109|$PSB109|$PHPTXT109" "$(sv109e "$DEPLOY109" PERSONA_SIGNATURE)|$(sv109e "$DEPLOY109" PERSONA_RB_SIGNATURE)|$(cut -d'|' -f4- <<<"$PT10_109")" \
    "109-pre10\" the record run's cross-check: the measurement is what the committed $F109 pins — PERSONA_SIGNATURE and PERSONA_RB_SIGNATURE — and the PHP text partT recorded"
  check "$PT10_109" "$PSA109|$PSB109|$P109F|$PHPTXT109" "109-pre10\"' partT's PERSONA holds the same two values, measured on the pin in full, with the same PHP text (the derivation's record, read with Python's ast)"
elif [ -z "$MEASURE109" ]; then
  echo "  note  RH-NOTE 109-pre10\": not run — a development run before the measuring run (partT records no PERSONA measurement yet); the values above are this run's reading, never the record's"
fi
rm -rf "$P10D109"
check "$( [ -e "$P10D109" ] && echo left || echo gone)" "gone" "109-pre10* the measuring roots removed, the negative control's brain and the zero-count fixture with them"
echo "  note  RH-NOTE PERSONA (for the derivation's record): PERSONA_SIGNATURE=\"$PSA109\" PERSONA_RB_SIGNATURE=\"$PSB109\" PERSONA_MEASURED_ON=\"$P109F\" PERSONA_MEASURED_PHP=\"$PHPTXT109\" — measured with QF off, K, Q and W.1 on, O-9's sentence at a fictitious amount, no E, V, U or O15 key (RD16, QD23)$( [ -n "$MEASURE109" ] && echo " — the interim build's own code, to be compared with the committed script's at the record run" || echo " — the committed script's own code, compared above")"
if [ -n "$MEASURE109" ]; then
  echo
  echo "RESULT: $PASS passed, $FAILN failed — of them $FAIL_PRE109 before $V109's own sections, $(( FAILN - FAIL_PRE109 )) since"
  echo "MEASURE ONLY — not a record of $V109's rehearsal"
  [ "$FAILN" = "$FAIL_PRE109" ]; exit $?
fi

# ── pre11 — a 5.18.109 --check on S0: GO (MAP-rehearse §5 pre11; MAP-seed pre11). Every reading through a registered text,
# rendered with this rehearsal's own values where the script's holds a variable: MG-G1 093 absent (a first deploy); QF-G2
# 093 applied on a copy with its statements and its negative-control line; NS-G1 ok; EVU-G1 ok, EVU-N1 noted; WB-N1 none;
# FW-G1 (a) O-9's sentence, one text; FW-G1 (b)–(d) as fw_bcd says them — the withheld product 1 present 0 archived, kept off
# 0 of 1, two standard records each carrying a kit and neither fee, no hardware-list row — so FW_OFFFORMS no, its capitals
# note; FW-N1 as pre6 found the switches; A10 ok; SA's notes; the "will be asked" sentence, no attestation prompt (a --check
# asks nothing); no FWN109 name and no AMOUNTS109 amount in the output (F1 (a)). A13's lines kept. ──
fresh109; O11_109="$(run109c --check)"; T11_109="$(last109)"; A13P11_109="$(a13keep109 "109-pre11" "$O11_109")"
check "$A13P11_109" "held" \
  "109-pre11a A13 on this --check: its four retry-job readings kept in \$R109/a13/109-pre11, master's locks held in each (a locks=dropped here is a FAIL, never re-run)"
check "$(checkgo109 "$O11_109")" "yesyesnonono0|0|0|samekey|0" \
  "109-pre11 a $V109 --check on production's state now (S0, before its snapshot): GO — stage A holds, exit 0, the deploy's two questions named in the \"will be asked\" sentence and neither asked; nothing changed (no backup, no state file, the LK key as it was)"
check "$(okline "$O11_109" MG-G1 "$(qtv109 inf109.mg1abs)")|$(okline "$O11_109" QF-G2 "$(qtv109 inf109.qfg2a)" "$(qtr109 inf109.qfg2b '$MIG109_STMTS' "$(sv109 "" MIG109_STMTS)")")|$(grep -cF -- "$(qtv109 inf109.neg093)" <<<"$O11_109")|$(okline "$O11_109" NS-G1 "$(qtv109 nsok109)")|$(okline "$O11_109" "$(qtv109 inf109.evug1)" "$(qtv109 inf109.evuok)")|$(noteline "$O11_109" EVU-N1 "$(qtv109 inf109.evun1)")" \
      "yes|yes|1|yes|yes|yes" \
  "109-pre11b MG-G1: the copy's ledger has no 093 (a first deploy); QF-G2 applies 093 on a copy with its $(sv109 "" MIG109_STMTS) statements, its negative control said once; NS-G1 ok (Part QF's two switches off in all four places — absent); EVU-G1 ok (Parts E, V and U's switches off in all four places); EVU-N1 reports the other five keys, never judged"
KY11_109="$(kyc109)"; Y3_11_109="${KY11_109##*:}"
check "$(noteline "$O11_109" WB-N1 "$(qtv109 inf109.wbnone)" "$(qtr109 inf109.wbcw '$ca' 0 '$c' 0)")|$(noteline "$O11_109" FW-G1 "$(qtv109 inf109.fwa)" "one text")|$(noteline "$O11_109" FW-G1 "$(qtr109 inf109.fwbw '$n' 1 '$a' 0)" "$(qtr109 inf109.fwkw '$kh' 0 '$kt' 1)" "$(qtr109 inf109.fwcw '$s0' 2 '$s1' 2 '$s2' 0 '$s3' 0)")|$(case "$KY11_109" in kyc=0:0:0:[0-9]*) noteline "$O11_109" FW-G1 "$(qtr109 inf109.fwyw '$y3' "$Y3_11_109" '$y0' 0 '$y1' 0 '$y2' 0)" ;; *) echo "kyc:$KY11_109" ;; esac)|$(grep -cF -- "  note  $(qtv109 inf109.fwoff)" <<<"$O11_109")" \
      "yes|yes|yes|yes|1" \
  "109-pre11c WB-N1: win-back today none (0 claims, 0 in all); FW-G1 (a): the three tax texts O-9's sentence, one text; FW-G1 (b)–(d) as fw_bcd says them — the withheld support product present once, archived 0, kept off the forms 0 of 1, two standard records in force each carrying a kit, neither the fee nor the withheld product, no hardware-list row named like it — so its capitals note: kept off the forms it is not (FW_OFFFORMS no)"
case "$(onv109 "$(cut -d'|' -f1 <<<"$FE6_109")"):$(onv109 "$(cut -d'|' -f1 <<<"$FA6_109")")" in
  on:on) FWN1K109=inf109.fwn1on ;;
  on:off) FWN1K109=inf109.fwn1draft ;;
  *) FWN1K109=inf109.fwn1off ;;
esac   # S0 holds both on (pre6c): FW-N1's production reading, in capitals; the other two are the variants' (F13)
check "$(noteline "$O11_109" FW-N1 "$(qtv109 "$FWN1K109")" "$(qtv109 inf109.fwt)")|$(okline "$O11_109" A10 "$(qtr109 inf109.a10 '$BASELINE_VERSION' "$BV109")")|$(noteline "$O11_109" SA "$(qtv109 satxt109)" "$(qtr109 echo:satxto109 '$SA_TXT_V10' "$(sv109 "" SA_TXT_V10)")")|$(grep -cFf "$FWN109" <<<"$O11_109")|$(grep -cFf "$AMOUNTS109" <<<"$O11_109")|$(grep -cFf "$NAMES109" <<<"$O11_109")|$(grep -c 'RH109SECRET-' <<<"$O11_109")|$(grep -cFf "$FWN109" "$U99/state.json" 2>/dev/null | awk '{print ($1 > 0) ? "seen" : "none"}')" \
      "yes|yes|yes|0|0|0|0|seen" \
  "109-pre11d FW-N1 as S0 holds the follow-up switches ($FE6_109 / $FA6_109: $FWN1K109 — both on, production's, in capitals), naming the follow-ups Part FW's strip revives; A10 ok — pre10's measurement holds in the script itself; SA's settings text 'not v10', a plain note; no product name, amount or plant name in any line of the output (control: the same reading finds the names in the stand-in's state)"
# SA-G1 as a capitals note (MAP-rehearse §5 pre11): 108's archived plans A and B are still in the stand-in, so SA-G1 names
# the plans archived exactly true by their ids and is said in capitals — reset109's own reading, the ids read from the
# stand-in's base by SA's rule (uplans109 trueids), never typed; with none, its own ok line instead
TIDS11_109="$(kv109 "$(uplans109 "$U99/base.json")" trueids)"
if [ "${TIDS11_109:--}" = "-" ]; then SA11_109="$(has "$O11_109" "$(qtv109 inf109.okp)$(qtv109 inf109.sag1zero)")"; SAE11_109=yes
else SA11_109="$(has "$O11_109" "$(qtv109 inf109.satrue)$TIDS11_109)")$(has "$O11_109" "$(qtv109 inf109.okp)$(qtv109 inf109.sag1none)")"; SAE11_109=yesyes; fi
check "$SA11_109|$( [ "${TIDS11_109:--}" != "-" ] && echo archived || echo none)" "$SAE11_109|archived" \
  "109-pre11g SA-G1 as a capitals note: the plans 108-pre8 archived exactly true named by their ids (${TIDS11_109:--}, read from the stand-in's base by SA's rule) — and the deploy goes on (GO above); its ok line on the rest"
# ── pre11e — SA and FW ask uCRM nothing of their own (MAP-seed pre11e; S108H's pre11e, one release on): the --check's
# products and service-plans requests, by method, keys and order (rh109q.py req109 over the stand-in's request record), equal
# those of a weakened copy with SA's and FW's stages taken out (their calls, registered anchors) — which is GO too and
# carries none of SA's or FW-G1's lines (the weakening bit). ──
anc109 sacall109 "$(qtv109 sacall109)" '  :   # rh109 pre11e: SA'"'"'s stage taken out — '
anc109 fwcall109 "$(qtv109 fwcall109)" '  :   # rh109 pre11e: FW'"'"'s stage taken out — '
fresh109; mutant109 pre11e-nosafw sacall109 fwcall109 -- --check; a13keep109 "109-pre11e" "${MUT109:-}" >/dev/null
RQP11_109="$(ureq109 "$T11_109" products)|$(ureq109 "$T11_109" service-plans)"; RQM11_109="$(ureq109 "${MUTT109:-none}" products)|$(ureq109 "${MUTT109:-none}" service-plans)"
check "$( [ "$(n103 "$(kv109 "${RQP11_109%%|*}" n)")" -ge 1 ] && [ "$(n103 "$(kv109 "${RQP11_109#*|}" n)")" -ge 1 ] && echo read)|$( [ "$RQP11_109" = "$RQM11_109" ] && echo same || echo "differs:$RQM11_109")|$(checkgo109 "${MUT109:-}")|$(noteline "${MUT109:-}" SA "$(qtv109 satxt109)")|$(grep -c '^  note  FW-G1 ' <<<"${MUT109:-}")" \
      "read|same|yesyesnonono0|0|0|samekey|0|no|0" \
  "109-pre11e SA and FW add no uCRM request: the --check's products and service-plans requests (rh109q.py req109: $RQP11_109) exactly those of a copy with SA's and FW's stages taken out — GO too, carrying none of SA's or FW-G1's lines (the weakening bit)"
# ── pre11f — A14 reads 5.18.108's copy time (S108H's pre11f, one release on): its ok line names the latest COPY_AT in
# $RECS/dnb-5.18.108's state file or beside it (pre0d's link), as utc_of renders it, and no "no copy time" note; the control
# on the control: the same --check with DNB_PREV_OUT at an empty folder of this rehearsal's takes the other branch. ──
PC11_109="$(for pf11_109 in "$RECS/dnb-$BV109/state-$BV109.env" "$RECS/dnb-$BV109/state-$BV109.env".prev-*; do [ -f "$pf11_109" ] && sed -n 's/^COPY_AT=//p' "$pf11_109"; done 2>/dev/null | grep -xE '[0-9]+' | sort -n | tail -1)"
PCU11_109="$(date -u -d "@${PC11_109:-none}" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null)"
PE11_109="$R109/case/109-pre11f/prev-empty"; mkdir -p "$PE11_109"
fresh109; O11F_109="$(run109c --env "DNB_PREV_OUT=$PE11_109" --check)"; a13keep109 "109-pre11f" "$O11F_109" >/dev/null
check "$( [ "$(n103 "$PC11_109")" -ge 1 ] && [ -n "$PCU11_109" ] && echo read)|$(okline "$O11_109" A14 "$(qtr109 a14prev109 '$BASELINE_VERSION' "$BV109" '$(utc_of "$PREV_COPY")' "$PCU11_109")")|$(noteline "$O11_109" A14 "$(qtr109 a14none109 '$BASELINE_VERSION' "$BV109")")|$( [ -d "$PE11_109" ] && find "$PE11_109" -mindepth 1 2>/dev/null | grep -c .)|$(checkgo109 "$O11F_109")|$(noteline "$O11F_109" A14 "$(qtr109 a14none109 '$BASELINE_VERSION' "$BV109")" "$PE11_109")|$(okline "$O11F_109" A14)|$(okline "$O11F_109" A14 "$(qtr109 a14prev109 '$BASELINE_VERSION' "$BV109" '$(utc_of "$PREV_COPY")' "$PCU11_109")")" \
      "read|yes|no|0|yesyesnonono0|0|0|samekey|0|yes|yes|no" \
  "109-pre11f A14 on pre11's --check reads $BV109's copy time through pre0d's link ($PCU11_109 — COPY_AT $PC11_109), and no 'no copy time' note; the control on the control, the same --check with DNB_PREV_OUT at an empty folder: GO, the note naming that folder, the ok line without the copy"

# ── pre12 — the snapshot (MAP-rehearse §3.4, S0): snap109 — the book and the data folder by 104's dsnap104 (pre109), migration.log,
# the settings files, the stand-in uCRM's base and state, the fw-wording kept copy (absent at S0) by sha256 — read back the
# same. Its control: the stand-in's state moved by its own writer is named, and put back by u99_set reads the same again. ──
snap109
check "$(snapeq109)|$( [ -d "$R104/dsnap/pre109/data" ] && echo snap)|$(kept109)|$( [ -e "$SALES104/fw-wording-kept.json" ] && echo kept || echo none)" "same|snap|0|none" \
  "109-pre12 the snapshot every reset109 returns to (S0): the book and the data folder by 104's dsnap104, migration.log, the settings files, the stand-in uCRM's base and state, the fw-wording kept copy (absent) by sha256 — read back the same; nothing kept"
PL12_109="$(uplans109)"; u99_set 'plans_500=true'; SN12_109="$(snapeq109)"; u99_set
check "$(case "$SN12_109" in *state.json*) echo seen ;; *) echo "missed:$SN12_109" ;; esac)|$(snapeq109)|$(u99_state_102)|$(uplans109)" "seen|same|base|$PL12_109" \
  "109-pre12' the snapshot's control: the stand-in's state moved by its own writer is named (state.json), and put back by u99_set the snapshot reads the same, the plans as planted"
# ── pre12″ — F16's per-case rule from S0 on (decided, round 3; FIXTURES F16 "Every case after S0"): Evolution's count and the
# run counter at S0 (109-10's reading counts from here: evoz109), no pass recorded and no follow-up send declared yet; then
# master104 — the chain's, which master106 calls — wrapped once (mwrap109), so that every master pass from S0 on records its
# window and Evolution's calls whoever runs it, asserted at every reset109 and at 109-10 (mpcheck109). The wrap's control: the
# chain's own body kept whole as master104_s0 and called by the wrapper alone, a second mwrap109 changing nothing; the
# bracket's own reading taken once at S0 on a control file — the window empty, Evolution read twice the same ──
EVOS0_109="$(evo_calls)"; RUNS0_109="$(n103 "$(cat "$SB/runs" 2>/dev/null)")"
rm -f "$MPL109" "$R109/mpass109.checked" "$R109/mpass109.expect"; : > "$EVX109"
M104A_109="$(declare -f master104 | tail -n +2)"
mwrap109; MW12_109=$?; mwrap109; MW12_109="$MW12_109:$?"
MPL12_109="$MPL109"; MPL109="$R109/mpass109.ctl"; rm -f "$MPL109"; mpre109 109-pre12-ctl; mpost109 0; MPC12_109="$(cat "$MPL109" 2>/dev/null)"; rm -f "$MPL109"; MPL109="$MPL12_109"
check "$MW12_109|$( [ -n "$M104A_109" ] && [ "$(declare -f master104_s0 | tail -n +2)" = "$M104A_109" ] && echo kept)|$(declare -f master104 | grep -c 'master104_s0 ')|$( [ "$(declare -f master106 | grep -c 'master104 ')" -ge 1 ] && echo via106)|$(kv109 "$MPC12_109" cand)|$(kv109 "$MPC12_109" opendue)|$(kv109 "$MPC12_109" approvedlive)|$( [ -n "$(kv109 "$MPC12_109" e0)" ] && [ "$(kv109 "$MPC12_109" e0)" = "$(kv109 "$MPC12_109" e1)" ] && echo evo)|$(kv109 "$MPC12_109" expect)|$( [ -e "$MPL109" ] && echo log || echo nolog)|$( [ -e "$R109/mpass109.ctl" ] && echo ctl || echo noctl)|$(grep -c . "$EVX109")|$( [ "$EVOS0_109" = "$(evo_calls)" ] && echo evo0)|$(kv109 "$MPC12_109" sends):$(kv109 "$MPC12_109" fus)" \
      "0:0|kept|1|via106|0|0|0|evo|0|nolog|noctl|0|evo0|-:-" \
  "109-pre12″ F16's per-case rule from S0 on (round 3): master104 — which master106 calls — wrapped once (a second wrap changes nothing), the chain's own kept whole as master104_s0 and called by the wrapper alone, so every master pass from here records its window and Evolution's calls ($MPL109), asserted at every reset109 and at 109-10 (mpcheck109); the bracket's own reading at S0, taken on a control file and removed: no candidate, nothing due, no approved draft live, Evolution read twice the same; no pass recorded yet and no follow-up send declared ($EVX109 empty), the bracket reading no send where none was declared (sends=- fus=-: round 4); Evolution's count at S0 $EVOS0_109, the run counter $RUNS0_109"

# ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# Part 3's steps after 109.0 (MAP-rehearse §6 N1–N46, §7.2's table). Each is marked by its own top-level line and holds, for
# now, only its heading and unbuilt109: build step 3 (§7.3 item 3) writes each one, tried from its development snapshot.
# Reached — by a whole run, or by devres109 STEP=<id> — a placeholder FAILs and stops the run (exit 70): no step passes by
# being empty, and seq109.sh writes no .done for a step that stopped so.
# What the cases built here must keep (rounds 2 and 3; FIXTURES §1, §3, §5 — the seed half's interface binds):
#   - a refusal of rh109-seed.php is matched by its CODE — seedcode109 ANSWER reads it from seed109's none(…) — never by its
#     prose. The complete list (FIXTURES §1): (bootsafe:apply:<f>) (bootsafe:warn:<f>) (bootsafe:noledger)
#     (bootsafe:nomigrations) (bootsafe:unread:<f>) (wbadd:ledger:off) (wbadd:ledger:notable) (wbadd:ledger:recorded:<n>:<m>)
#     (fuadd:notcopy) (fuadd:edge:<h>:<max>) (fuback:notcopy) (fuage:unparsed) (fuage:notug) (fuage:maxage) (fuage:notable)
#     (fuage:phone:<nn>:0) (fuage:others:<n>) (fuage:notinwin:<n>) (fuage:notmoved) (fuage:notaged:<w>:<ow>:<al>:<n>)
#     (nd:notmade) (mlogpad:long:<size>) (mlog:notlines) (ledger093:notwhole) (ledger093:notabsent) (p093:inledger)
#     (settle:for) (settle:nd) (settle:fuage:<w>:<ow>:<al>) (keep:kept) (keep:otherdata). A refusal whose answer carries
#     no code reads refused:nocode (round 4) — itself a finding, since every refusal a case relies on carries one (a code
#     the seed half gives a code-less path joins this list and FIXTURES §1). After a keep:
#     (wbadd:ledger:recorded) leaves its keep (cleared by wb_back); (fuage:notmoved), (fuage:notaged) and (nd:notmade) put
#     the book back themselves and keep nothing; (keep:otherdata), (fuback:notcopy) and (settle:…) leave the plant's own keep
#     standing — its undo is then the case's next act;
#   - kept109 counts FILES: it reads 0 after every case's undo, a consumed plant included (since=moved). Where a case expects
#     a keep to stand it reads the SUM of its live tags' kept_files (sd109 ANSWER kept_files; a book keep is 3 files —
#     .db, .meta, .after), never a typed number: F28b's kept109 is sd109 "$L93C109" kept_files (3), and with the positive
#     control's setk109 standing beside it that sum plus the setk109 answer's own kept_files. Only nd_make and fu_age are
#     ever settled (109-pre5a, 109-pre6a);
#   - F16's per-case rule (decided, round 3; FIXTURES F16; the plumbing defined beside reset109, installed at 109-pre12″):
#     from S0 on both follow-up switches are ON. Every master pass is bracketed by construction (mwrap109: its window and
#     Evolution's calls into $MPL109) and asserted by mpcheck109 — at every reset109, by the case right after its pass where
#     it wants the reading there, and at 109-10: before the pass cand 0, opendue 0, approvedlive 0, and Evolution not called
#     by it — unless the case is option (c). A case that brings an INBOUND message (any direction 'in' row:
#     ConversationService::storeMessage moves last_customer_at, pin lib/ConversationService.php:831–833) and then moves the
#     clock past FollowUpPolicy::SCHEDULE[1] and runs master names ONE option in its heading, before it is built:
#       (a) within the schedule — every pass before its message's time + SCHEDULE[1]; mpcheck109 after each pass, its own
#           conversations the pass's later= (mplast109 later);
#       (b) aged out — fuage109 <tag> NN… (that is seedk109 "$BASE109" fu_age <tag> '"beyond_h":48,"phones":["NN",…],
#           "jobs_root":"'"$PD"'"'; refused (fuage:others|notinwin|phone) where anything else lies in the window — a finding,
#           never aged away), after the readings that need the conversation and before the pass that could act; then
#           fuageback109 <tag> as the case's LAST act before reset109, no master pass between them;
#       (c) asserted — evoexp109 <tag> <n> <NN>… (its n conversations by their numbers, one each) before the one pass that
#           sends: that pass finds exactly n candidates, sends n, the Evolution stand-in called n times by it, and leaves
#           each of those conversations' follow-up row SENT — read by mpost109 right after the pass (fusent109: n sends, n
#           follow-ups last sent in it) and asserted by mpcheck109 (round 4); "<tag> <n>" stands in
#           $R109/evo-expected.txt. REQUESTS PER SEND are NOT ESTABLISHED: one Evolution request a send is assumed until
#           the first (c) case is built and measures it — a different count FAILs there, loudly, and is then measured,
#           never typed. After its sending pass the follow-up stays open with its next stage's due_at: that pass is the
#           case's last before reset109, or the case ages the conversations out by (b) before another pass, or declares
#           the next stage as another (c) — any other later pass reads opendue >= 1 and FAILs (mpcheck109).
#     A case that posts to the stand-in's webhook to see Part E answer accounts the reply that causes through Evolution —
#     outside every run and every master pass — with evoout109 <tag> <n> ("<tag> <n> run" in $R109/evo-expected.txt: a
#     run-like call of the case's, never a follow-up send; round 4) and asserts its own delta (evo_calls before and after,
#     idle104 between); it names its option for any pass after it all the same. Any follow-up job run OUTSIDE master104 (a
#     cron file through dk104 exec, tools/sales_followup.php) is bracketed by mpre109 <label> before it and mpost109 <rc>
#     after it, as master104's wrapper does, so that mpcheck109 asserts it like a pass.
#     Each step below names its cases' option on its own "F16:" line. None of MAP-rehearse §6's cases brings an inbound
#     message (FIXTURES F16's table; FS-17), so every line reads "none", with the reason; a case build step 3 adds that does
#     bring one changes its step's line first. A helper that puts S1 back (build step 3) makes reset109's two readings too:
#     fuwin109's window empty, then mpcheck109;
#   - 109-10's Evolution reading (step Z) is evoz109: every master pass asserted first, then the calls OUTSIDE every run since
#     S0 (Evolution's count and the run counter recorded at 109-pre12″) equal the sum of $R109/evo-expected.txt's counts —
#     follow-up sends ("<tag> <n>", evoexp109) and webhook replies ("<tag> <n> run", evoout109), said apart — (0 while it
#     holds no line) — any other call FAILs, its pass named by mpcheck109's own line;
#   - /tmp (decided, round 4): a step's snapshot carries only $SB and its start snapshot's own entries; an entry a case's
#     tool makes in /tmp is removed at the step's EXIT where it is the step's own by devsnap109.sh's tmprule109 (owner,
#     made since the step began, a name devres109's DR109_TMPOWN lists, held by none) and is otherwise one FAIL naming it at
#     the boundary — a case that runs a tool giving a new kind of /tmp name extends DR109_TMPOWN with its source, once read;
#   - a case that needs H12 (.part093touch109, .part093keep109; N14, N15) runs only where H12OK109 is held, F17b and F17c
#     only where H12TRG109 is held — otherwise each records ONE explicit FAIL naming the proof that did not hold, never a
#     silent skip; F17c's trigger is a hold109 action (seedk109 "$PD" p093trg p093), undone by p093trg_undo p093;
#   - F17a (round 3): a boot after each pad — boot109 f17a-1, f17a-2, f17a-3 (boot109 takes a LABEL); its rounds follow each
#     pad's OWN answer (p093_dropped_by_halving / p093_kept_by_halving — never assumed from P, since the runner writes its
#     trim line in front of what it keeps); before the next pad logmig109's paroff093 equals that pad's paroff093_after
#     ("readers disagree" otherwise); the pads are tagged pad, pad2, pad3 — at most three: where pad3 still answers
#     p093_kept_by_halving=1, F17a is NOT ESTABLISHED (one explicit line, never a pass and never a FAIL of the script); a
#     (mlogpad:long:<size>) refusal makes that round a boot with no pad, read before and after. ALWAYS undone before
#     reset109, in REVERSE order: mlog_back pad3, then pad2 (each where used), then pad. F20 (d) boots with boot109 f20d;
#   - an accepted setk109 or taxtext109 boots the root's store, and the boot's WARNING lines STAY in migration.log (the
#     answer's mlog=same|added:<n>|halved|moved; its undo puts back k and s, never the log): a case reads logmig109 or the
#     log's size before its first accepted one, and its reset109 puts the log back (pre12's snapshot);
#   - H13 is MAP-seed's .o093touch[=comment|shape] (armo093; the 093 file kept in pk109's place "o093", put back by
#     pb109 o093), H14 MAP-seed's .noowner109 (armnoown109, spent when its run ends); F20 (b) and (c) take MAP-seed's means
#     (a lock-holder at MG-CA1's wait line; 017 at mode 000 kept by pk109) — MAP-rehearse's .mgread109/.mg093read109 are
#     withdrawn;
#   - every typed run asserts the answers it did not reach (unans109 TAG: none, or ahead/hold/key<n>=…) and a held run its
#     HOLDRC109 (ended where the run ended before the hold's key);
#   - F28 (never a boot by accident): seedk109 "$(pinroot109)" setk109 bs '"keys":{"quote_fees_enabled":"0"}' refused with
#     (bootsafe:apply:093_price_hi_lead_ask.sql) on S0, its positive control on "$BASE109" then setk109_undo bs; on S1 after
#     ledger093 l93c absent (L93C109, its answer: kept109 then reads sd109 "$L93C109" kept_files, 3), or l93k cks
#     (bootsafe:warn), each undone with its ledger093_undo;
#   - "never printed" sweeps match AMOUNTS109's amounts as whole numbers (a digit on neither side), so that a hash or an
#     epoch holding the same digits is never read as a price.
# ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# ══ STEP109 A1 ══
# F16: none — N1–N3 bring no inbound message: tree swaps, ledger092/ledger093 plants (the ledger and schema, never wa_messages), --checks and refused deploys
echo; echo "== 109-A1. stage A: BASE_DIFFERS and MG-G1 (S0 → S0; N1–N3) =="
unbuilt109 A1 "stage A: BASE_DIFFERS and MG-G1 (N1–N3)"
# ══ STEP109 A2 ══
# F16: none — N4, N5 bring no inbound message: the switches through setk109, store_keys109 and the printed tools; Part E's four settings planted (F8), never a reply
echo; echo "== 109-A2. the switches (S0 → S0; N4–N5) =="
unbuilt109 A2 "the switches (N4–N5)"
# ══ STEP109 A3 ══
# F16: none — N6–N10 bring no inbound message: SA's plans (the stand-in), the tax texts (taxtext109), wb_add (notification_dedup claims, wa_auto_sends rows), F13's switch variants, the attestation
echo; echo "== 109-A3. stage A readings and the attestation (S0 → S0; N6–N10) =="
unbuilt109 A3 "stage A readings and the attestation (N6–N10)"
# ══ STEP109 B1 ══
# F16: none — N11, N12 bring no inbound message: deploys with hooks; boots by master106 (each pass bracketed: mpcheck109 at reset109)
echo; echo "== 109-B1. variant first deploys (S0 → deploy → reset, each; N11, N12) =="
unbuilt109 B1 "variant first deploys (N11, N12)"
# ══ STEP109 B2 ══
# F16: none — N13, N15, N16 bring no inbound message: deploys with hooks, mlog_add/mlog_pad, stray093
echo; echo "== 109-B2. variant first deploys (S0 → deploy → reset, each; N13, N15, N16) =="
unbuilt109 B2 "variant first deploys (N13, N15, N16)"
# ══ STEP109 B3 ══
# F16: none — N14 brings no inbound message: a deploy with H12, stray093 and its undo
echo; echo "== 109-B3. variant first deploys (S0 → deploy → reset; N14) =="
unbuilt109 B3 "variant first deploys (N14)"
# ══ STEP109 B4 ══
# F16: none — N17, N17a, N17b bring no inbound message: deploys with .noboot109/.redirect109/.rbfail109, p093trg
echo; echo "== 109-B4. variant first deploys (S0 → deploy → reset; N17, N17a, N17b — boot-first, measured at 109-infra h) =="
unbuilt109 B4 "variant first deploys (N17)"
# ══ STEP109 C ══
# F16: none — N18–N20 bring no inbound message: D1 with 4b's late webhook records (whlog_add writes webhook_log.json alone, never a conversation), 108-7's planted master log lines
echo; echo "== 109-C. D1 and S1 (S0 → S1; N18–N20) =="
unbuilt109 C "D1 and S1 (N18–N20)"
# ══ STEP109 D ══
# F16: none — N21–N23 bring no inbound message: the wording, Knowledge Base and O15 tools
echo; echo "== 109-D. the same-day steps, as printed (S1 → S1; N21–N23) =="
unbuilt109 D "the same-day steps, as printed (N21–N23)"
# ══ STEP109 E ══
# F16: none — N24–N27 bring no inbound message: EVU-ON reads LIVE_STATUSES and the tool's show; no customer writes
echo; echo "== 109-E. H0, H0b, the switch-on (S1 → S1; N24–N27) =="
unbuilt109 E "H0, H0b, the switch-on (N24–N27)"
# ══ STEP109 F ══
# F16: none — N28–N33 bring no inbound message: wb_add, the owner_cmds copy, taxtext109, the stand-in's plans, the store row, fw-wording.sh
echo; echo "== 109-F. the summary's classes (S1 with fixtures, each undone; N28–N33) =="
unbuilt109 F "the summary's classes (N28–N33)"
# ══ STEP109 G ══
# F16: none — N34 and its (h), 8h's YES windows (F27), bring no inbound message: cq_add stores the ASSISTANT's rows (direction out), so last_customer_at stays NULL and the scan's SQL never counts them
echo; echo "== 109-G. declined rollbacks (S1, each answered no; N34) =="
unbuilt109 G "declined rollbacks (N34)"
# ══ STEP109 H1 ══
# F16: none — N35–N38 bring no inbound message: rollbacks, redeploys, the printed switch commands
echo; echo "== 109-H1. typed rollbacks and redeploys (S1 → S1′; N35–N38) =="
unbuilt109 H1 "typed rollbacks and redeploys (N35–N38)"
# ══ STEP109 H2 ══
# F16: none — N39–N43 bring no inbound message: rollbacks, redeploys, the printed switch commands
echo; echo "== 109-H2. typed rollbacks and redeploys (N39–N43) =="
unbuilt109 H2 "typed rollbacks and redeploys (N39–N43)"
# ══ STEP109 I ══
# F16: none — N44, N45 bring no inbound message: the final redeploy and the one-block rule
echo; echo "== 109-I. the final redeploy and the one-block rule (N44–N45) =="
unbuilt109 I "the final redeploy and the one-block rule (N44–N45)"
# ══ STEP109 Z ══
# F16: none — N46 reads only; its Evolution reading is evoz109 (109-10a: outside every run since S0, exactly the sum of $R109/evo-expected.txt)
echo; echo "== 109-10. what the rehearsal left behind, over 104's to 109's records alike (N46) =="
unbuilt109 Z "109-10: run alone, A13's and R18's lines, the sweeps, the end state, the static readings, RESULT (N46)"
