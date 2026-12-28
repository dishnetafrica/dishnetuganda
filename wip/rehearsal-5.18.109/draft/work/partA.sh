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
