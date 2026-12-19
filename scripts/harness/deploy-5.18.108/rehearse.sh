#!/usr/bin/env bash
#
# Rehearse scripts/deploy-5.18.108.sh — on Uganda the AI quotation carries the staff order summary's fields (Part QF, root
# docs/77: the fees, the monthly support, the payment lines and Reply YES), deployed over 5.18.107 as production runs it NOW
# (QD31: K, Q and W.1 on, the interim tax sentences of 11 Dec in force, 092 in the ledger since 30 Nov, the settings text as
# found). Its new gates and readings (root docs/77 §QF.15.3, QD1–QD34): Part QF's two switches off at a deploy in all four
# places their readers read (NS-G1 at stage A, NS-B1 once DEPLOY is typed; K, Q and W.1 reported, never judged), 092 present
# and whole (MG-G1; MG-CA1 and NA-CA1 after the copy, with no first apply and no wait, QD5), the archived uCRM service plans
# (SA's notes, SA-G1's refusal of an archived plan a kit names, SA-CA1 after the copy), the ladder's and Part QF's keys kept
# as found (LK-G1, LK-B1, LK-AO, LK-RB0, LK-RB1), master's own record after the copy (ME-CA1, ME-CA2), the prompts'
# comparison (PERSONA: A10, R16, RB; QD23, measured here), and the rollback that writes nothing (rb_pre108: the off commands,
# the tax texts, the settings text, the open YES windows; the put-back paragraph; V1). The script under rehearsal is derived
# from 5.18.107's by asserted edits (wip/derive-5.18.108/), pinned to the release commit; every pin is read from it here and
# every expectation computed from Git, from the release's own code or from the script's own texts — each text registered
# once with its count and counted in the script before any case (design §B.9) — never a commit, a count of files, a hash or
# a line number written.
#
# The design is wip/rehearsal-5.18.108/design.md (binding), built on the two maps beside it: map-mechanics.md (M8, the
# machinery one release on) and map-cases.md (the cases, 108-pre to 108-10); root docs/77 §QF.15 (QD1–QD34) and §QF.16 (the
# owner's switch-on session, whose printed steps 108-9 runs as printed). Where a map and the script differ the script is
# right, and the design says how each is read.
#
# The sandbox is the previous release's rehearsal's, built by its own code: scripts/harness/deploy-5.18.107/rehearse.sh,
# read up to just before 107-10 (its sweeps) — the cut asserted (M8 §1.1, §1.4), its one folder line re-pointed — and run
# here as it is, which builds every earlier sandbox the same way (5.18.106's cut before 106-10, and so down to the
# quarantine's, the root of the chain). When this file's own sections begin, 107-9's --redeploy has left 5.18.107 serving,
# steps 1–6 on, K '0', Q absent, W.1 '0', 092 applied. 108-pre makes production's state now (QD31) through the real
# writers — 5.18.107's own printed set_config and switch-tool lines, scripts/tax-wording-now.sh as the owner ran it — and
# the stand-in uCRM's catalogue with two archived plans; then the snapshot every reset returns to, and PERSONA.
#
# Two sandbox mechanics every 108 section leans on (M8 §1.2, §2.5). Every clock is the rehearsal's: the stand-in web server
# runs on it (107-infra f's relaunch, carried), so a stamp a boot writes compares with COPY_AT and QF_COPY_UNIX on one
# clock, never the kernel's. And the store is booted only where a case means it to be — V1's first request after a copy, or
# a named boot (master106, a stand-in request, a hook), each asserted; 5.18.108 has no first apply (QD5), so it has no boot
# hook of its own, and 107's (.boot107, .rbfail107) are asserted never to fire under it.
#
# Run it ALONE (design §B.10; known limit 6, root docs/07 26 Oct): A13 and R18 read locks=dropped when another process
# changes its locks while /proc/locks is read, so neither the release suite nor another rehearsal may run beside it. Every
# deploy-mode case keeps A13's four "retry job … | locks=" lines and its verdict, every PASSED expectation R18's — for
# reading, never to excuse: no case is ever re-run, and a locks=dropped is a FAIL of the case it stopped. The chain's
# inherited failures (FAIL_PRE108) are reported, never absorbed.
#
# The development runner: the block that sources the chain — from the one line that begins H108_PREFIX="$(mktemp)" to the
# one line that is exactly rm -f "$H108_PREFIX" — can be skipped by a runner that restores the chain's shell from a snapshot
# (wip/rehearsal-5.18.108/dev/: devsnap108.sh, taken over 5.18.107's rehearsal cut the same way, and devres108.sh);
# everything after it works in either shell. A development trial is never a record (design §E).
#
# PERSONA is measured by a measuring run, never by the record run (design §B.1): REHEARSE_MEASURE108=<file> takes the
# derivation's interim build (DERIVE_ALLOW_EXPECTED=1) as DEPLOY108's source in place of the committed script, requires
# partT's PERSONA_MEASURED_ON and PERSONA_MEASURED_PHP empty, and stops after 108-pre's RH-NOTE: MEASURE ONLY — not a record
# of 5.18.108's rehearsal. Without it the committed script is rehearsed, and partT must hold the measurement, made on a commit
# whose tree outside tests/ is the pin's.
#
# Everything runs in a sandbox; it never touches this checkout, the server or the network, and refuses to run where the
# server could be. Everything seeded is fictitious: every text an RH108SECRET- value, every phone a number of this
# rehearsal's own range (+2567001080NN, proved free here), beside the chain's; the archived plans' names RH108SECRET- values
# kept in a 0600 file. The one real name it handles, a kit's plan name, is read at run time from the pin's catalogue in Git
# into a 0600 file, never typed, and asserted absent from every output and log the script writes (design §B.5).
#
#   bash scripts/harness/deploy-5.18.108/rehearse.sh            REHEARSE_KEEP=<dir> keeps every run's full output
#   REHEARSE_MEASURE108=<interim build> bash scripts/harness/deploy-5.18.108/rehearse.sh    the measuring run (never a record)
set -u
# ── 108-0 the guards (design §C; R7's 107-0 one release on) ──────────────────────────────────────────────────────────────
for f in /data/ucrm /opt/dishnet /var/run/docker.sock /run/docker.sock; do
  [ -e "$f" ] && { echo "refusing: $f exists — this looks like the server, and this rehearsal must never run there"; exit 2; }
done
H108_DIR="$(cd "$(dirname "$0")" && pwd)"
H108_ROOT="$(cd "$H108_DIR/../../.." && pwd)"
case "$H108_DIR/:$(pwd -P)/" in */data/ucrm/*|*/opt/dishnet/*|*/root/dnb-*) echo "refusing: a server path ($H108_DIR, $(pwd -P))"; exit 2 ;; esac
F108=scripts/deploy-5.18.108.sh; F107_108=scripts/deploy-5.18.107.sh
V108_EARLY="${F108#scripts/deploy-}"; V108_EARLY="${V108_EARLY%.sh}"   # the release this file rehearses, read off the script's own name
# ── 108-0a the script under rehearsal: the committed one, or — the measuring run alone (design §B.1) — the interim build
# REHEARSE_MEASURE108 names, taken as DEPLOY108's source in its place. SRC108 is that source (108-infra copies it into the
# clone); MEASURE108 is non-empty only in the measuring run. ──
MEASURE108=""
if [ -n "${REHEARSE_MEASURE108:-}" ]; then
  MEASURE108="$(readlink -e -- "$REHEARSE_MEASURE108" 2>/dev/null)" || MEASURE108=""
  [ -n "$MEASURE108" ] && [ -f "$MEASURE108" ] && [ -r "$MEASURE108" ] && [ -s "$MEASURE108" ] \
    || { echo "refusing: REHEARSE_MEASURE108 names no readable, non-empty file (${REHEARSE_MEASURE108}) — the measuring run takes the derivation's interim build"; exit 2; }
  SRC108="$MEASURE108"
else
  SRC108="$H108_ROOT/$F108"
  [ -f "$SRC108" ] || { echo "refusing: the checkout has no $F108"; exit 2; }
  git -C "$H108_ROOT" ls-files --error-unmatch "$F108" >/dev/null 2>&1 || { echo "refusing: $F108 is not committed — commit it, then rehearse (an interim build is measured only, with REHEARSE_MEASURE108)"; exit 2; }
  git -C "$H108_ROOT" diff --quiet HEAD -- "$F108" || { echo "refusing: $F108 differs from the committed one — commit it, then rehearse"; exit 2; }
fi
# ── 108-0b the pins, each read from the script (R7:50–56 one release on; design §C): the release commit in short and full
# form, the full one the checkout's own object and the short one resolving to it, on the release branch the script names
# (local until the owner's word: the local branch or origin's, whichever holds it); T1's count; the version the script's
# own name gives. ──
sv108e() { sed -nE "s/^$2=\"([^\"]*)\".*/\1/p" "$1" 2>/dev/null | head -1; }   # sv108e FILE NAME — a quoted value the script states at a line's start
P108_EARLY="$(sv108e "$SRC108" EXPECTED_PLUGIN_COMMIT)"; P108F_EARLY="$(sv108e "$SRC108" EXPECTED_PLUGIN_COMMIT_FULL)"
T1_EARLY108="$(sv108e "$SRC108" T1_SIGNATURE)"; REL108_EARLY="$(sv108e "$SRC108" RELEASE_BRANCH)"
case "$P108_EARLY" in __*|'') echo "refusing: $F108 is not pinned to a release commit (${P108_EARLY:-none})"; exit 2;; esac
case "$P108F_EARLY" in *[!0-9a-f]*|'') echo "refusing: $F108's full pin is not a commit in hexadecimal (${P108F_EARLY:-none})"; exit 2 ;; esac
case "$P108F_EARLY" in "$P108_EARLY"*) [ "${#P108F_EARLY}" = "40" ] || { echo "refusing: $F108 does not pin its release commit in full"; exit 2; } ;;
  *) echo "refusing: $F108's full pin does not begin with its short one"; exit 2 ;; esac
case "$T1_EARLY108" in [1-9]*' passed, 0 failed rc=0') ;; *) echo "refusing: $F108 does not pin T1's count (T1_SIGNATURE=${T1_EARLY108:-none})"; exit 2;; esac
[ "$(sv108e "$SRC108" EXPECTED_VERSION)" = "$V108_EARLY" ] && [ "$REL108_EARLY" = "release/$V108_EARLY" ] \
  || { echo "refusing: the script names version $(sv108e "$SRC108" EXPECTED_VERSION) and branch ${REL108_EARLY:-none}, not $V108_EARLY and release/$V108_EARLY"; exit 2; }
[ "$(git -C "$H108_ROOT" rev-parse -q --verify "$P108F_EARLY^{commit}" 2>/dev/null)" = "$P108F_EARLY" ] \
  && [ "$(git -C "$H108_ROOT" rev-parse -q --verify "$P108_EARLY^{commit}" 2>/dev/null)" = "$P108F_EARLY" ] \
  || { echo "refusing: the checkout does not hold $V108_EARLY's pin $P108F_EARLY, or $P108_EARLY does not name it alone"; exit 2; }
[ -n "$(git -C "$H108_ROOT" for-each-ref --contains "$P108F_EARLY" --format='%(refname)' "refs/heads/$REL108_EARLY" "refs/remotes/origin/$REL108_EARLY" 2>/dev/null)" ] \
  || { echo "refusing: $P108_EARLY is not on $REL108_EARLY (neither the local branch nor origin's holds it)"; exit 2; }
# 5.18.107's script present and pinned to the commit 5.18.108 names as its baseline, its version the baseline's — each read
# from both scripts, never written (R7:115–119 one release on; design §C)
[ -f "$H108_ROOT/$F107_108" ] || { echo "refusing: the checkout has no $F107_108"; exit 2; }
B108_EARLY="$(sv108e "$SRC108" BASELINE_COMMIT)"; B108F_EARLY="$(sv108e "$SRC108" BASELINE_COMMIT_FULL)"
[ -n "$B108_EARLY" ] && [ "$(sv108e "$H108_ROOT/$F107_108" EXPECTED_PLUGIN_COMMIT)" = "$B108_EARLY" ] && [ "$(sv108e "$H108_ROOT/$F107_108" EXPECTED_PLUGIN_COMMIT_FULL)" = "$B108F_EARLY" ] \
  && [ "$(sv108e "$SRC108" BASELINE_VERSION)" = "$(sv108e "$H108_ROOT/$F107_108" EXPECTED_VERSION)" ] \
  || { echo "refusing: $F107_108 is not pinned to the baseline $F108 names (${B108_EARLY:-none})"; exit 2; }
# ── 108-0c the derivation's measured values (root docs/77 §QF.15.7; M8 §4.3): partB's MEASURED read as R7 read 5.18.107's —
# the driver refuses to write while any is expected, so a committed script carries none — and partT's PERSONA measurement,
# read with Python's ast from the derivation's own file: each of PERSONA_MEASURED_ON and PERSONA_MEASURED_PHP assigned
# exactly once, at module level, to a string. The record run needs both set — the commit in full, 40 hexadecimal
# characters, whose plugin tree outside tests/ is the pin's (partT's own rule, partT.py's tree(), re-read here with git
# ls-tree), and the PHP it ran on in design §B.2's form (8.1.x, or 8.3.x — its reason); the measuring run needs both empty (design §B.1: the script's bytes cannot
# tell, so the guard reads partT). ──
MSR108_EARLY="$(python3 -I - "$H108_ROOT/wip/derive-5.18.108/partB.py" <<'PY' 2>/dev/null
import ast, sys
src = open(sys.argv[1], encoding='utf-8').read()
tree = ast.parse(src)
for node in tree.body:
    if isinstance(node, ast.Assign) and any(getattr(t, 'id', '') == 'MEASURED' for t in node.targets):
        names = [k.value for k in node.value.keys]
        states = [v.elts[1].value for v in node.value.values]
        bad = [n for n, s in zip(names, states) if s != 'measured']
        print('measured=%d expected=%s' % (len(names) - len(bad), ','.join(bad) or '-'))
        break
PY
)"
case "$MSR108_EARLY" in "measured="[1-9]*" expected=-") ;; *) echo "refusing: the derivation's MEASURED table reads ${MSR108_EARLY:-unread} — an interim build of partB's values is never rehearsed"; exit 2 ;; esac
PT108_EARLY="$(python3 -I - "$H108_ROOT/wip/derive-5.18.108/partT.py" <<'PY' 2>/dev/null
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
# design §B.2: the PHP it ran on, "8.1.x" (production's), or "8.3.x — <the reason 8.1 could not run>" — nothing else
phpc = ('empty' if php == '' else 'blank' if not php.strip() else 'set' if re.fullmatch(r'8\.1\.\d+', php)
        or re.fullmatch(r'8\.3\.\d+ — \S.{20,}', php) else 'unformed')
print('on=%s php=%s' % (on if re.fullmatch(r'[0-9a-f]{40}', on) else 'empty' if on == '' else 'malformed', phpc))
PY
)"
PLUG108_EARLY="$(sv108e "$SRC108" PLUGIN)"
[ -n "$PLUG108_EARLY" ] || { echo "refusing: $F108 names no plugin folder (PLUGIN)"; exit 2; }
tree108e() { git -C "$H108_ROOT" ls-tree -r "$1" -- "$PLUG108_EARLY" 2>/dev/null | awk -F'\t' -v t="$PLUG108_EARLY/tests/" 'index($2, t) != 1'; }   # tree108e COMMIT — partT's tree rule: the plugin's tree outside tests/, Git's own lines
PON108_EARLY=""
if [ -n "$MEASURE108" ]; then
  [ "$PT108_EARLY" = "on=empty php=empty" ] \
    || { echo "refusing: REHEARSE_MEASURE108 measures PERSONA, but partT reads ${PT108_EARLY:-unread} — the measuring run is made before partT records a measurement, never after (design §B.1); rehearse the committed script instead"; exit 2; }
else
  PON108_EARLY="${PT108_EARLY#on=}"; PON108_EARLY="${PON108_EARLY%% *}"
  case "$PT108_EARLY|$PON108_EARLY" in "on=$PON108_EARLY php=set|"*) ;; *) PON108_EARLY="" ;; esac
  case "$PON108_EARLY" in *[!0-9a-f]*|'') PON108_EARLY="" ;; esac
  [ "${#PON108_EARLY}" = "40" ] \
    || { echo "refusing: partT's PERSONA measurement reads ${PT108_EARLY:-unread} — PERSONA_SIGNATURE is not measured: make the measuring run (REHEARSE_MEASURE108=<the interim build>), record it in partT, derive, commit (design §B.1, §D.2; M8 §4.3)"; exit 2; }
  # the reading's positive control: the pin's plugin tree is read, and the filter takes tests/ out of it and leaves the rest
  NTA108_EARLY="$(git -C "$H108_ROOT" ls-tree -r "$P108F_EARLY" -- "$PLUG108_EARLY" 2>/dev/null | grep -c .)"; NTR108_EARLY="$(tree108e "$P108F_EARLY" | grep -c .)"
  git -C "$H108_ROOT" cat-file -e "$PON108_EARLY^{commit}" 2>/dev/null && [ "${NTR108_EARLY:-0}" -ge 1 ] 2>/dev/null && [ "${NTA108_EARLY:-0}" -gt "${NTR108_EARLY:-0}" ] 2>/dev/null \
    && [ "$(tree108e "$PON108_EARLY" | sha256sum | cut -c1-64)" = "$(tree108e "$P108F_EARLY" | sha256sum | cut -c1-64)" ] \
    || { echo "refusing: partT's PERSONA was measured on ${PON108_EARLY:0:7}, whose plugin tree outside tests/ is not the pin's ${P108_EARLY} (or could not be read: ${NTR108_EARLY:-?} of ${NTA108_EARLY:-?} lines) — measure again (partT's own rule)"; exit 2; }
fi
# ── 108-0d the helpers beside this file (rh108q.py, its readers; rh108-seed.php, its plants through the release's own
# classes), each parsing; no bytecode cache beside them. ──
for f108 in rh108q.py rh108-seed.php; do [ -f "$H108_DIR/$f108" ] || { echo "refusing: this rehearsal's helper $f108 is not beside it"; exit 2; }; done
python3 -I -c 'import ast, sys; ast.parse(open(sys.argv[1]).read())' "$H108_DIR/rh108q.py" 2>/dev/null || { echo "refusing: rh108q.py does not parse"; exit 2; }
php -l "$H108_DIR/rh108-seed.php" >/dev/null 2>&1 || { echo "refusing: rh108-seed.php does not parse"; exit 2; }
[ ! -e "$H108_DIR/__pycache__" ] || { echo "refusing: a __pycache__ beside the helpers — remove it"; exit 2; }
# ── 108-0e the three wording scripts the committed ones: tracked, and the working copy HEAD's — 108-pre and 108-9 run them as
# the owner runs them (design §C; R7:121–124's form). ──
for f108 in scripts/tax-wording-now.sh scripts/qf-wording-switch-on.sh scripts/qf-wording-restore.sh; do
  git -C "$H108_ROOT" ls-files --error-unmatch "$f108" >/dev/null 2>&1 || { echo "refusing: $f108 is not committed — commit it, then rehearse"; exit 2; }
  git -C "$H108_ROOT" diff --quiet HEAD -- "$f108" || { echo "refusing: $f108 differs from the committed one — commit it, then rehearse"; exit 2; }
done

# ── 108-0q the quoted texts (design §B.9). Every text a case expects the script to print, and every anchor a weakened copy,
# a plant or a control replaces in a copy of the script, is registered ONCE, in the registry below, as
#     qt108 KEY 'TEXT' COUNT
# — COUNT how many times that literal text occurs in 5.18.108's script, counted on the script with Python (str.count, the
# text as the script writes it, its variables unexpanded), never guessed — and quoted in a check only as "$(qtv108 KEY)".
# qtcheck108 counts every registered text in the script with Python and the run refuses, before the chain is built and so
# before any case, naming each KEY with both counts where one differs: a text that drifted stops the run at once, never as a
# case's FAIL hours later. Its own control in the same reading: the first registered text that holds, given its count plus
# one, and the same text with a line that is not in the script appended, given 1 — both must be named, and nothing else
# beside the real differences. An empty registry is refused: the parts' lines are not in place. ──
declare -A QT108=() QTN108=(); QTK108=()
qt108() {   # qt108 KEY 'TEXT' COUNT — register one quoted text: a plain key, once; a text, non-empty and not ending in a newline; its count
  [ "$#" -eq 3 ] || { echo "refusing: qt108 takes KEY TEXT COUNT (${1:-no key}: $# argument(s))"; exit 2; }
  case "$1" in ''|*[!A-Za-z0-9_.-]*) echo "refusing: qt108's key '$1' is not a plain word"; exit 2 ;; esac
  [ -z "${QT108[$1]+set}" ] || { echo "refusing: qt108 $1 is registered twice"; exit 2; }
  case "$2" in '') echo "refusing: qt108 $1 registers an empty text"; exit 2 ;; *$'\n') echo "refusing: qt108 $1's text ends in a newline (a \$( … ) would drop it)"; exit 2 ;; esac
  case "$3" in ''|*[!0-9]*) echo "refusing: qt108 $1's count '$3' is not a number"; exit 2 ;; esac
  QT108[$1]="$2"; QTN108[$1]="$3"; QTK108+=("$1")
}
qtv108() {   # qtv108 KEY — the registered text; an unregistered KEY is the harness's own fault: said, recorded in anchor-missing, never a match
  if [ -n "${1:-}" ] && [ -n "${QT108[$1]+set}" ]; then printf '%s' "${QT108[$1]}"; return 0; fi
  echo "qtv108: ${1:-no key} is not registered" >&2
  if [ -n "${SB:-}" ] && [ -d "$SB" ]; then echo "qtv108:${1:-}" >> "$SB/anchor-missing"; fi
  printf '<qtv108 %s unregistered>' "${1:-}"; return 1
}
qtcheck108() {   # qtcheck108 FILE — every registered text counted in FILE: "n=<texts> bad=<KEY:found/registered,…|-> control=<caught|missed|none>"
  local d o k
  [ -f "${1:-}" ] || { echo "n=0 bad=nofile control=none"; return 0; }
  d="$(mktemp)" || { echo "n=0 bad=notmp control=none"; return 0; }
  for k in ${QTK108[@]+"${QTK108[@]}"}; do printf '%s\0%s\0%s\0' "$k" "${QT108[$k]}" "${QTN108[$k]}" >> "$d"; done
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
    ctl = bad_of(ents + [('qtctl108', t, c + 1), ('qtctl108x', t + '\nRH108-QTCTL-NOT-IN-THE-SCRIPT\n', 1)])
    control = 'caught' if ctl == bad + ['qtctl108:%d/%d' % (c, c + 1), 'qtctl108x:0/1'] else 'missed'
print('n=%d bad=%s control=%s' % (len(ents), ','.join(bad) or '-', control))
PY
)"; rm -f "$d"
  printf '%s\n' "${o:-n=0 bad=unread control=none}"
}
# ┄┄ 108-0q the registry: every part's qt108 lines, and nothing else, from this line to the line "the registry ends" ┄┄
qt108 vtail108 'main "$@"; exit $?' 1
qt108 inf108.okp '  ok    ' 1
qt108 inf108.notep '  note  ' 1
qt108 inf108.failp '  FAIL  ' 2
qt108 inf108.stopp '  STOP: ' 1
qt108 inf108.goev '  GO — evidence recorded, backup in ' 1
qt108 inf108.typedeploy '  Type DEPLOY to deploy ' 1
qt108 inf108.typerb '  Type ROLLBACK to put ' 1
qt108 inf108.mewait '  ME-CA1 waiting up to ' 1
qt108 inf108.nochg '  Nothing was changed. Send the log file.' 1
qt108 inf108.checkgo ' (check): GO — stage A holds. Send this LOG FILE back (not a copy of the terminal, and never the cash sheet).' 1
qt108 inf108.passed '): PASSED. Send this LOG FILE back (not a copy of the terminal, and never the cash sheet).' 2
qt108 inf108.notyet ' (after-only): NOT YET — ' 1
qt108 inf108.failedw ' FAILED' 17
qt108 inf108.modeafter '--after-only) MODE="after";' 1
qt108 inf108.moderb '--rollback) MODE="rollback";' 1
qt108 inf108.modedeploy 'MODE="deploy";' 1
qt108 inf108.notconfw 'not confirmed' 2
qt108 inf108.unkopt 'unknown option: ' 1
qt108 inf108.mgg1ok 'MG-G1 the copy'\''s migration ledger holds 092 whole — its checksum ' 1
qt108 inf108.mgca1ok 'MG-CA1 092 on a fresh copy after the copy, still whole: in the migration ledger with its checksum ' 1
qt108 inf108.nsg1 'NS-G1' 50
qt108 inf108.nsb1 'NS-B1' 25
qt108 inf108.nsok ' quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place'\''s own value against the off values, the rule'\''s controls holding (an in-memory '\''1'\'' reads on in each place, off values read off)' 1
qt108 inf108.nsb1tail ', read again after DEPLOY, before the copy' 1
qt108 inf108.nsfnote ' K'\''s, Q'\''s and W.1'\''s switches as found — reported, never judged (root docs/77 §QF.15.3 QD10; LK-B1 and LK-CA1 keep them as found): ' 1
qt108 inf108.r7id 'R7' 41
qt108 inf108.dbthe ' the database ' 19
qt108 inf108.r7when 'since this run'\''s stage A' 1
qt108 inf108.dbjok ': the migration ledger its last row the same (' 1
qt108 inf108.r7call 'db_judge R7 "${DBS_A:-}" "$DBS_R" "since this run'\''s stage A" strict' 1
qt108 inf108.lkca2 'LK-CA2' 21
qt108 inf108.scunch ' every _schema_checks row unchanged ' 1
qt108 inf108.acrosscopy 'across the copy' 4
qt108 inf108.lkca2call 'lk_rows_judge LK-CA2 "$LK_ROWS_B" "$o" "across the copy"' 1
qt108 inf108.v1fail 'V1 the sign-in page on the public address → ' 1
qt108 inf108.rollhd '  ROLLING BACK — the public address must never redirect. Every switch kept — K, Q and W.1 as found, ' 1
qt108 inf108.rolltail ''\''s own; quote_fees_enabled and connection_quote_full_enabled read off from stage A to the copy (NS-G1, NS-B1): this run placed no Part QF quotation' 1
qt108 inf108.v1stop 'rolled back (serves ' 1
qt108 inf108.v1stop2 '); RB108 above reads the put-back — every switch of the sales follow-up kept as it was, nothing written, 5.18.105'\''s masked lines still masked under ' 1
qt108 inf108.rbhdr 'B. Before ROLLBACK: the ladder, Part QF'\''s switches and texts as they stand (LK-RB0, RB108; read-only — the rollback writes nothing and keeps every switch; root docs/77 §QF.15.3 QD14)' 1
qt108 inf108.lkrb1ok 'LK-RB1 every ladder key, in every place, reads after the rollback exactly as before it' 1
qt108 inf108.lkrb1v1 ' (V1'\''s automatic rollback: against the deploy'\''s LK-B1)' 1
qt108 inf108.rb125 'RB107 waiting 125 s' 0
qt108 inf108.saplans 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own): ' 2
qt108 inf108.satrue ' archived exactly true (ids ' 1
qt108 inf108.sag1none 'SA-G1 none of the ' 1
qt108 inf108.sag1zero 'SA-G1 no uCRM service plan reads archived exactly true' 1
qt108 inf108.a13line '  retry job       live ' 1
qt108 inf108.a13ok 'A13 the pin'\''s retry job — the live ' 1
qt108 inf108.a13no 'NO-GO: the pin'\''s retry job does not stop on Uganda, does not keep South Sudan exactly as it is, or costs master its lock on the live database — or the check could not be made:' 1
qt108 inf108.locksdrop 'locks=dropped' 2
qt108 inf108.r18sp 'R18 ' 6
qt108 inf108.r18ok 'R18 the installed retry job, on throwaway layouts: on Uganda it leaves ' 1
qt108 inf108.logw 'LOGW() { printf '\''2>&1 | ( umask 077; exec tee %s/%s-$(date -u +%%Y%%m%%dT%%H%%M%%SZ).log )'\'' "$OUT" "$1"; }' 1
qt108 inf108.aftercmd 'AFTER_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --after-only $(LOGW after)"' 1
qt108 inf108.rbcmd 'ROLLBACK_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --rollback $(LOGW rollback)"' 1
qt108 inf108.rdcmd 'REDEPLOY_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --redeploy $(LOGW redeploy)"' 1
qt108 inf108.acon1 'note "AC-ON1 OFF — not judged (agent-cc is off)"' 1
qt108 inf108.xlist '        $X = [' 1
qt108 inf108.nslist '        $NS = ['\''quote_fees_enabled'\'', '\''connection_quote_full_enabled'\''];' 1
qt108 inf108.nsflist '        $NSF = ['\''quoted_no_prices_enabled'\'', '\''connection_quote_enabled'\'', '\''ai_burst_merge_enabled'\''];' 1
qt108 inf108.dhcall 'bash "$REPO/scripts/deploy-hybrid.sh" 2>&1 | sed '\''s/^/     /'\''; RC=${PIPESTATUS[0]}' 1
qt108 inf108.dhcheck 'bash "$REPO/scripts/deploy-hybrid.sh" --check' 1
qt108 inf108.livecommit 'live_commit() { docker exec "$CONTAINER" cat "$IN_CONTAINER/.deployed-commit"' 1
qt108 inf108.v1get 'http GET "$PLUGIN_BASE?page=customer_login" -L' 1
qt108 inf108.stamptouch '[ -f "$DEST/$rel" ] && touch -c "$DEST/$rel"' 1
qt108 inf108.redeploystate 'REDEPLOY=%s' 1
qt108 inf108.mig107sha 'MIG107_SHA="' 1
qt108 inf108.mig107md5 'MIG107_LAST_MD5="' 1
qt108 inf108.mig107sc 'MIG107_SC="' 1
qt108 pphpo108 'PERSONA_PHP="$(cat <<'\''PHP'\''' 1
qt108 phpend108 $'\nPHP\n)"\npersona_state() {' 1
qt108 pstate108 'persona_state() {   # persona_state BASE_ROOT OTHER_ROOT — the comparison (PERSONA_SIGNATURE'\''s form)' 1
qt108 pexa108 '  a="$(docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$1" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "" 2>/dev/null </dev/null)"' 1
qt108 pexb108 '  docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$2" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "$a" 2>/dev/null </dev/null || echo "?"' 1
qt108 pa10108 '  PS_A="$(persona_state "$BASE_ROOT" "$PIN_ROOT")"' 1
qt108 pinst108 'persona_state "$BASE_ROOT" "$IN_CONTAINER"' 2
qt108 chkparts108 'CHK_PARTS="$PLUGIN/lib $PLUGIN/cron $PLUGIN/migrations $PLUGIN/profiles $PLUGIN/cron_starlink_block_retry.php $PLUGIN/tools/starlink_hardware.json $PLUGIN/cron_*.php $PLUGIN/run_worker.php $PLUGIN/$LOCK_TEST $PLUGIN/$MAIN"' 1
qt108 chkread108 'read -r -a CHK_PARTS_A <<< "$CHK_PARTS"' 1
qt108 chkpin108 '   && git -C "$REPO" archive "$EXPECTED_PLUGIN_COMMIT" "${CHK_PARTS_A[@]}" "$PLUGIN/$AP_TEST" "$PLUGIN/$LEGAL_TEST" | tar --no-same-owner -xf - -C "$CHK_HOST/pin" \' 1
qt108 chkbase108 '   && git -C "$REPO" archive "$BASELINE_COMMIT" "${CHK_PARTS_A[@]}" | tar --no-same-owner -xf - -C "$CHK_HOST/base" \' 1
qt108 chkmode108 '   && chmod -R a+rX "$CHK_HOST" \' 1
qt108 mg1a108 'MG-G1 the copy'\''s migration ledger holds 092 whole — its checksum ${MIG107_LAST_MD5:0:16}…, its _schema_checks row 5 of 5, its five objects as the pin'\''s 092 makes them — applied at ' 1
qt108 mg1b108 ' UTC by the ledger'\''s own record: $EXPECTED_VERSION adds no migration, and no boot applies 092 again' 1
qt108 qfg2108 '092 already in the copy'\''s ledger since $BASELINE_VERSION'\''s first boot (MG-G1), passed over, no line logged, and whole on the copy (' 1
qt108 neg092108 'negative control (092)' 0
qt108 a14prev108 '; it began after $BASELINE_VERSION'\''s copy ($(utc_of "$PREV_COPY"))' 1
qt108 a14none108 'A14 no copy time of $BASELINE_VERSION'\''s deploy is recorded in ' 1
qt108 nsok108 ' quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place'\''s own value against the off values, the rule'\''s controls holding (an in-memory '\''1'\'' reads on in each place, off values read off)' 1
qt108 nsfnote108 '$c K'\''s, Q'\''s and W.1'\''s switches as found — reported, never judged (root docs/77 §QF.15.3 QD10; LK-B1 and LK-CA1 keep them as found): ' 1
qt108 nsfon108 '$(ns_say "$f") read on' 1
qt108 nsfkeys108 '$NSF = ['\''quoted_no_prices_enabled'\'', '\''connection_quote_enabled'\'', '\''ai_burst_merge_enabled'\''];' 1
qt108 nsread108 '$c the pin'\''s own readers over PluginConfig::read, as the jobs read them: FeeProducts::on (fees), FeeProducts::fullOn (full), FeeProducts::on over the store row first as the staff summary reads it (feesrow); K'\''s, Q'\''s and W.1'\''s QuoteInPlay::on, ConnectionQuote::on, BurstMerge::on — $(qf_kv "$o" nsread) (1 on, 0 off; a note)' 1
qt108 nsyes108 'NS-G1 the three YES settings, set per place, by key name (none acts while connection_quote_full_enabled is off): $( [ "$t" = "-" ] && echo "none set" || ns_say "$t")' 1
qt108 noneset108 'echo "none set"' 1
qt108 satxt108 'SA the settings text (bot_custom_instructions, trimmed; never the text, never a hash): ' 1
qt108 satxto108 'other) echo "not v10 as the workers read it — its sha256 prefix is not the recorded $SA_TXT_V10" ;;' 1
qt108 sarow108 '; the store row: ' 1
qt108 sarowo108 'other) echo "not v10" ;;' 1
qt108 satail108 '. v10 is $BASELINE_VERSION'\''s own, and $EXPECTED_VERSION'\''s full layout relies on its deferral to the code-built QUOTATION block — a note (root docs/77 §QF.15.3 QD17)' 1
qt108 sajg108 'SA StaffJobsGate::applies reads Uganda as the workers read it (PluginConfig::read) — the gate every $EXPECTED_VERSION part needs, the archived plans'\'' skip among them' 1
qt108 saplans108 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own)' 2
qt108 saplanst108 ': $rows, $t archived exactly true (ids $ids), $li of them in the assistant'\''s plan list today ($BASELINE_VERSION leaves out only isActive false)' 1
qt108 sanoflag108 '; $nf with no archived flag at all' 2
qt108 saother108 'SA $ot uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false (IDS $(kv "$o" otherids)): ' 1
qt108 sag1108 'SA-G1 none of the $t plan(s) read archived exactly true is a plan Part Q'\''s catalogue gives a kit (its $SA_KITS kits'\'' plans, from the pin'\''s catalogue, matched as ConnectionQuote matches them) — Part Q'\''s quotation keeps its plans after the copy' 1
qt108 a10108 'A10 D3 the pin'\''s assistant builds exactly $BASELINE_VERSION'\''s prompt on this server'\''s own configuration for all twelve conversations — the three numbers, a known and an unknown customer, the website chat, e-mail, and every kind of owner — and for the control, an owner named, which the comparison sees differ from a department'\''s conversation (prompts hashed and compared, never printed or sent)' 1
qt108 sacall108 '  sa_stage "$sub"   # SA, SA-G1 — 5.18.108 (root docs/77 §QF.15.3 QD17, QD18): stage A'\''s notes on this copy, through the pin'\''s code, and the archived plans; SA-G1 refuses where one is a kit'\''s plan (nothing changed)' 1
qt108 p4.bdl1 'NO-GO: the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. Nothing was changed. $PUTBACK_HAZARD' 1
qt108 p4.bdmv 'NO-GO (Q-G1): the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. Nothing was read and nothing was changed. $PUTBACK_HAZARD' 1
qt108 p4.bdrb 'the container'\''s record says $BASELINE_COMMIT ($BASELINE_VERSION), but these installed files are not $BASELINE_VERSION'\''s:$BASE_DIFFERS — a copy that did not complete (a deploy that stopped part-way), or an edit by hand. This command rolls back only a deploy the record shows, so it changes nothing here. $PUTBACK_HAZARD' 1
qt108 p4.mfl1 'NO-GO: the container'\''s record says $BASELINE_COMMIT, but the installed manifest says $EXPECTED_VERSION: a copy of $EXPECTED_VERSION that did not complete (a deploy that stopped part-way). Nothing was changed. $PUTBACK_HAZARD' 1
qt108 p4.putdep ' Put $BASELINE_VERSION back by hand first, with its own command, below — then run this script again, and send both logs:$PUTBACK_SHOW' 2
qt108 p4.putmv ' Put $BASELINE_VERSION back by hand first, with its own command, below — then run this again, and send both logs:$PUTBACK_SHOW' 1
qt108 p4.putrb ' Put $BASELINE_VERSION back by hand, with its own command, below — then run this command again, and send both logs:$PUTBACK_SHOW' 1
qt108 p4.rbnote 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt108 p4.hazard 'The put-back below copies 5.18.107'\''s files and counts nothing. It changes nothing of the uCRM catalogue (its files are the same in both releases; its settings and its switch stay as an admin left them) and nothing of the web-direct applications: 5.18.107 quotes each itself, by its stored uCRM ids, and one it refuses says why on its Orders card. Quote none of them in uCRM by hand because of this put-back. It runs no switch tool and writes no setting: every step of the sales follow-up keeps running as its switch says.' 1
qt108 p4.pbhead '  BEFORE ANY PUT-BACK BY HAND (IT WRITES NOTHING): Part QF'\''"'\''"'\''s two switches off, connection_quote_full_enabled first, each its own command, alone, each with its own log in %s (root docs/77 §QF.15.3 QD14). tools/set_config.php installed now, by sha256 on the host against the pin'\''"'\''"'\''s and %s'\''"'\''"'\''s: %s.' 1
qt108 p4.pbws 'case "$s" in pin) ws="runs" ;; base) ws="is refused (unmanaged)" ;; *) ws="may be refused" ;; esac' 1
qt108 p4.pbword 'pb_word() { case "$1" in pin) printf "the pin'\''s" ;; base) printf "%s'\''s" "${BASELINE_COMMIT:0:7}" ;; neither) printf '\''neither (an edit by hand)'\'' ;; *) printf '\''not read'\'' ;; esac; }' 1
qt108 p4.pbkq 'kq="$( [ "$q" = "on" ] && echo "reads on" || echo "cannot be read")"' 1
qt108 p4.pbkey '  %s %s (the run'\''"'\''"'\''s latest reading of the keys): once %s'\''"'\''"'\''s tools are installed none can turn it off. Its own command, alone, with its own log — it %s:' 1
qt108 p4.pbsaved '  It prints the line "  %s = 0" once it has saved; without that line take nothing as saved.' 1
qt108 p4.pbfeesref ' It is refused, with nothing saved, until connection_quote_full_enabled = 0 has saved.' 1
qt108 p4.pbrep ' A refusal changes nothing and saves nothing; the repair is %s'\''"'\''"'\''s own set_config from the release commit, against the data folder — it writes the KYC file and the store row together; never a hand edit of one file — its own command, alone:' 1
qt108 p4.pbrepsaved '  It prints the line "  %s = 0" once it has saved.' 1
qt108 p4.pbrest '  Then, only if root docs/77 §QF.16 step 6'\''"'\''"'\''s wording was saved, QD25'\''"'\''"'\''s restore of the kept tax texts, its own command, alone — it asks you to type RESTORE, refuses (changing nothing) while a deploy script runs or where there is no kept copy, and runs on %s'\''"'\''"'\''s tree and on %s'\''"'\''"'\''s alike:' 1
qt108 p4.pbkb '  Then the two Knowledge Base rows back on the AI Knowledge Base screen, from the kept file it names.' 1
qt108 p4.pbpre ' (Stage A refused before the pin was staged: the keys were not read, so both switches'\''"'\''"'\'' lines print.)' 1
qt108 p4.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt108 p4.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt108 p4.fullrep 'QF_FULL_REPAIR_CMD="git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c '\''d=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r'\'' _ $PDD_IN $PLUGIN connection_quote_full_enabled 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW repair-connection_quote_full_enabled)"' 1
qt108 p4.feesrep 'QF_FEES_REPAIR_CMD="git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c '\''d=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r'\'' _ $PDD_IN $PLUGIN quote_fees_enabled 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW repair-quote_fees_enabled)"' 1
qt108 p4.restcmd 'QF_RESTORE_CMD="cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)"' 1
qt108 p4.putcmd 'PUTBACK_CMD="( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) $(LOGW putback)"' 1
qt108 p4.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt108 p4.stopfmt 'printf '\''\n  STOP: %s\n'\'' "$*"' 1
qt108 p4.putshow 'PUTBACK_SHOW="$(printf '\''\n      %s'\'' "$PUTBACK_CMD")"' 1
qt108 p4.pbqw 'if rb_qw_interim "${RB_PRE_QW:-}"; then printf' 1
qt108 p4.mgabs 'NO-GO (MG-G1): the book'\''s migration ledger has no 092 and the book none of its objects ($o), although $BASELINE_VERSION is live by its record, its manifest and its files (BR1): its code has not opened this book yet, and its runner applies 092 the first time it does. Open the plugin in uCRM once, then run this again. Nothing was changed. Send the log file' 1
qt108 p4.mgnot 'NO-GO (MG-G1): the book holds a 092 that is not whole ($o) — present with other bytes, or without its _schema_checks row 5 of 5, or with objects other than the pin'\''s 092 makes. The runner never re-runs a file it has recorded, so a deploy over it repairs nothing: where its table was not made, no Uganda customer gets an AI reply. Its repair is a separate step the owner authorises (root docs/76 §T.10, known limits), never this script. Nothing was changed. Send the log file' 1
qt108 p4.mgabslab '"mig092=0 cks=- sc=missing objects=0/5 objsql=none table=0 at=-")' 1
qt108 p4.mgabsa 'cih_drop "$sub"; stop "NO-GO (MG-G1): the book'\''s migration ledger has no 092' 1
qt108 p4.mgprlab '"mig092=1 cks=${MIG107_LAST_MD5:0:16} sc=5/5 objects=5/5 objsql=same table=1 at="*) MG_G1=present' 1
qt108 p4.qfg2no 'NO-GO (QF-G2): the one migration trial (089 → 090 → 091 → 092 through the pin'\''s runner, on a copy), its list readings or Part V'\''s negative control did not read as reviewed:' 1
qt108 p4.qfg2pair '(MG-G1:${MG_G1:-not-read})' 1
qt108 p4.qfg2trial '092-on-the-trial-copy(${QF_G2_MG:-unread})' 1
qt108 p4.mgg1w 'printf '\''MG_G1=%s' 0
qt108 p4.mgca2w 'printf '\''MG_CA2_SEEN=' 0
qt108 p4.nsline 'NO-GO ($c): $(ns_say "$n") reads on (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s the store row; no value is read out). $EXPECTED_VERSION'\''s two switches stay off at the deploy and are turned on after it — quote_fees_enabled, then connection_quote_full_enabled, after the uCRM surcharge and plans and a PASSED --after-only (root docs/77 §QF.16). No $BASELINE_VERSION file names either key: its set_config refuses both as unmanaged and the switch tool'\''s set as undeclared; only a generic writer can carry one. $(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf '\''%s'\'' "WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). " ;; esac)The repair is $EXPECTED_VERSION'\''s own set_config, run from the release checkout against the data folder — it writes the KYC file and the store row together — connection_quote_full_enabled off first, then quote_fees_enabled, each its own command (root docs/77 §QF.15.3 QD14); never a hand edit of one file, which would leave the store row on; never this script$( [ "$c" = "NS-B1" ] && echo "; it was turned on during this run, after stage A"). $done. Send the log file' 1
qt108 p4.nscasep '$(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf '\''%s'\'' "WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). " ;; esac)' 1
qt108 p4.nscaps 'WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). ' 1
qt108 p4.nspdanc '$(case ",$n," in *:p*|*:d*|*+p*|*+d*) printf' 1
qt108 p4.nsb1p '$( [ "$c" = "NS-B1" ] && echo "; it was turned on during this run, after stage A")' 1
qt108 p4.nsb1t '; it was turned on during this run, after stage A' 1
qt108 p4.nsdone 'done="$( [ "$c" = "NS-B1" ] && echo "Nothing was copied" || echo "Nothing was changed")"' 1
qt108 p4.nsctlno 'NO-GO ($c): NOT ESTABLISHED — THE SWITCH RULE'\''S CONTROLS DID NOT HOLD (nsctl=$(qf_kv "$o" nsctl))' 1
qt108 p4.nsctlanc '$v === '\''false'\'' || $v === '\''off'\'' || $v === '\''no'\''; };' 1
qt108 p4.lkheld '; a setting held by a config.json is a note, compared after the copy (LK-CA1)' 1
qt108 p4.lkdis 'file and store disagree on: %s; held by a config.json: ' 1
qt108 p4.lkb1line 'NO-GO (LK-B1): a ladder key changed during this run — the switch tool was run meanwhile; nothing was copied (${d:-the readings differ}; the hashes on the sheet). Send the log file' 1
qt108 p4.lkb1ok 'LK-B1 after DEPLOY, before the copy: every ladder key in the four places reads exactly as at LK-G1' 1
qt108 p4.wait6 'waiting 6 s (busy_timeout plus 1 s) after LK-B1 before the baselines' 1
qt108 p4.nsb1call 'ns_check NS-B1 "$o"' 1
qt108 p4.further '  Nothing further was done. Send the log file.' 1
qt108 p4.sanone 'SA the uCRM service plans, as QL-G1 read them once through the plugin'\''s own client (service-plans?limit=500; no request of SA'\''s own): $rows, none archived exactly true' 1
qt108 p4.sakitno 'NO-GO (SA-G1): NOT ESTABLISHED — $t uCRM SERVICE PLAN(S) READ archived EXACTLY true (IDS $ids), AND PART Q'\''S CATALOGUE COULD NOT BE READ TO SAY WHETHER ONE OF THEM IS A KIT'\''S PLAN (its kits'\'' plans read: ${kn:-none}, $SA_KITS expected — the pin'\''s assets/shop/catalogue.json, from Git). FROM THE COPY AN ARCHIVED KIT PLAN WOULD MAKE PART Q REFUSE ON EVERY TURN. Nothing was changed. Send the log file' 1
qt108 p4.sag1kit 'NO-GO (SA-G1): THE uCRM SERVICE PLAN(S) #$(printf '\''%s'\'' "$k" | sed '\''s/,/, #/g'\'') READ archived EXACTLY true AND CARRY THE NAME OF A PLAN PART Q'\''S CATALOGUE GIVES A KIT — FROM THE COPY, ON UGANDA, $EXPECTED_VERSION LEAVES THEM OUT OF THE ASSISTANT'\''S PLAN LIST, SO PART Q'\''S QUOTATION WOULD REFUSE ON EVERY TURN. THE DEPLOY WAITS FOR THE OWNER'\''S DECISION (root docs/77 §QF.15.3 QD18; §QF.16, before the deploy, step 1). By id, never the name. Nothing was changed. Send the log file' 1
qt108 p4.sag1kp '$(printf '\''%s'\'' "$k" | sed '\''s/,/, #/g'\'')' 1
qt108 p4.sanr1 'SA THE uCRM SERVICE PLANS'\'' archived FLAGS WERE NOT READ AT STAGE A (' 1
qt108 p4.sanr2 'QL-G1'\''s raw read of service-plans?limit=500 through the plugin'\''s own client kept no rows: no quoting organization in force, or that client read nothing' 1
qt108 p4.sanr3 ') — NOT ESTABLISHED, SA-G1 TOO: N-QF13 (scripts/part-e-readings.sh, read-only) SAYS WHICH PLANS READ archived EXACTLY true, BEFORE THE DEPLOY (root docs/77 §QF.16, before the deploy, step 1); SA-CA1 judges nothing after the copy' 1
qt108 p4.satrue 'if ($r['\''archived'\''] === true) {' 1
qt108 p4.satv10a 'SA_TXT_V10="' 1
qt108 p4.sakitsa 'SA_KITS=' 1
qt108 p4.satxtv10 'v10) echo "v10 as the workers read it — its sha256 prefix is the recorded $SA_TXT_V10" ;;' 1
qt108 p4.sarowv10 'v10) echo "v10" ;;' 1
qt108 p4.notv9 'NOT v9' 0
qt108 p4.saotherw 'uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false' 1
qt108 p4.n5tail ' — against reminder_hour (QF-N1); slow_jobs and max_cycle_s only where a [master] line is read, their positive control, else NOT-ESTABLISHED (root docs/77 §QF.15.3 QD19)' 1
qt108 p4.n5cont 'if (strpos($l, '\''] [master] '\'') === false) continue;' 1
qt108 p4.n5echo 'echo '\''durations='\'', $d === [] ? '\''-'\'' : implode('\'','\'', $d), '\'' reminders_last_run='\'', $rem, '\'' log='\'', $lr, '\'' master_lines='\'', $lr === '\''read'\'' ? $ml : '\''NOT-ESTABLISHED'\'',' 1
qt108 p4.n5echo2 ''\'' max_cycle_s='\'', (!$est || $max < 0) ? '\''NOT-ESTABLISHED'\'' : $max, '\'' slow_jobs='\'', $est ? $slow : '\''NOT-ESTABLISHED'\'';' 1
qt108 p4.katal 'if (($it['\''kind'\''] ?? '\'''\'') === '\''kit'\'' && in_array((string)($it['\''option'\''] ?? '\'''\''), ['\''standard'\'', '\''mini'\''], true) && $pn !== '\'''\'') $kits[ShopCatalogue::nameKey($pn)] = true;' 1
qt108 p5.serves 'the container serves ${LIVE_BEFORE:-?}, not $EXPECTED_PLUGIN_COMMIT' 1
qt108 p5.rbnothing 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt108 p5.lkrb1nj 'LK-RB1 not judged: this run rolled nothing back — the container already served $BASELINE_COMMIT ($BASELINE_VERSION) when it began' 1
qt108 p5.rbmaster 'RB108 the installed $MASTER is $BASELINE_VERSION'\''s byte for byte (sha256 ' 1
qt108 p5.rbqfoff 'RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place after the rollback (NS-G1'\''s rule, its control held): Part QF leaves nothing on, and a later --redeploy is not refused for them' 1
qt108 p5.rbqwa 'RB108 the three tax texts read QF-O12'\''s interim sentence after the rollback (' 1
qt108 p5.rbqwn '): nothing to restore' 3
qt108 p5.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt108 p5.lmrb1 ' entries'\'' new block once and its old block nowhere after the rollback — 5.18.105'\''s masked lines still in place under $BASELINE_VERSION, counted as blocks' 1
qt108 p5.rbps 'the assistant'\''s prompt is $BASELINE_VERSION'\''s, byte for byte, on this server'\''s own configuration — every conversation and the control ($PS_RB)' 1
qt108 p5.guard '  …     waiting %ss for the first requests on the code now installed' 1
qt108 p5.dhstop 'deploy-hybrid.sh stopped before it wrote the container'\''s record (' 1
qt108 p5.dhnoverify 'deploy did not verify (rc=$RC): the container'\''s record still names $BASELINE_COMMIT ($BASELINE_VERSION), so the copy itself did not complete — some installed files may already be $EXPECTED_VERSION'\''s, and the --rollback command, which rolls back only a deploy the record shows, refuses over them.' 1
qt108 p5.hazard 'The put-back below copies 5.18.107'\''s files and counts nothing. It changes nothing of the uCRM catalogue (its files are the same in both releases; its settings and its switch stay as an admin left them) and nothing of the web-direct applications: 5.18.107 quotes each itself, by its stored uCRM ids, and one it refuses says why on its Orders card. Quote none of them in uCRM by hand because of this put-back. It runs no switch tool and writes no setting: every step of the sales follow-up keeps running as its switch says.' 1
qt108 p5.pbhead 'BEFORE ANY PUT-BACK BY HAND (IT WRITES NOTHING): Part QF' 1
qt108 p5.pbkeys 'latest reading of the keys): once ' 1
qt108 p5.pbrestore 'Then, only if root docs/77 §QF.16 step 6' 2
qt108 p5.pbns ' NS-G1 and NS-B1 read quote_fees_enabled and connection_quote_full_enabled off before the copy (K, Q and W.1 are kept as found), so nothing here needs repair unless a switch was changed during the run, which the header forbids.' 1
qt108 p5.pbcmd '( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) ' 1
qt108 p5.further '  Nothing further was done. Send the log file.' 1
qt108 p5.mgwarn 'MG-CA1 migration.log holds $wl checksum WARNING line(s) for 092 — the copy'\''s own rewrite of the same bytes, which a boot read mid-write and passed over' 1
qt108 p5.mgwarnt ' checksum WARNING line(s) for 092 — the copy'\''s own rewrite of the same bytes, which a boot read mid-write and passed over' 1
qt108 p5.r1anchor '  if [ -n "$ok1" ] && [ -n "$ok2" ] && [ "$r1" = "ok" ]; then' 1
qt108 p5.naok 'NA-CA1 wa_no_ai reads the way the worker reads it, through the installed NoAiList on a fresh copy: ' 1
qt108 p5.sa1on '        $in[-1] = ['\''id'\'' => -1, '\''name'\'' => '\''p-1'\'', '\''price'\'' => 1, '\''archived'\'' => true];' 1
qt108 p5.sa2on '        $in[-2] = ['\''id'\'' => -2, '\''name'\'' => '\''p-2'\'', '\''price'\'' => 1, '\''archived'\'' => 1];' 1
qt108 p5.saw '  w="-1"; [ "$SA_ARCH" = "-" ] || w="-1,$SA_ARCH"' 1
qt108 p5.sactl1 'SA-CA1 the control did not hold: the planted row read archived true was not left out (' 1
qt108 p5.sactl2 'SA-CA1 the control did not hold: the planted row read archived 1 was left out (' 1
qt108 p5.sanot 'SA-CA1 the installed code does not leave out exactly the plans stage A read archived exactly true ($SA_ARCH, beside the planted control -1): ' 1
qt108 p5.saok 'SA-CA1 on stage A'\''s own rows of the uCRM service plans (' 1
qt108 p5.saokn 'each leave out exactly the ${SA_ARCH_N:-?} plan(s) stage A read archived exactly true' 1
qt108 p5.saokids ' (ids $SA_ARCH)' 1
qt108 p5.saokkeep ' and keep every other; the planted archived true row left out by both and the planted archived 1 kept by both (the controls)' 1
qt108 p5.sacache '. The assistant'\''s list follows after its 60-second catalogue cache; the website up to 10 minutes after the copy (public_prices_cache.json; browsers max-age=300; root docs/77 §QF.15.3 QD18, QD34)' 1
qt108 p5.saaftc ' The website reads the change up to 10 minutes after the copy (public_prices_cache.json; browsers max-age=300; root docs/77 §QF.15.3 QD34)' 1
qt108 p5.sanone ': $rows, none archived exactly true' 1
qt108 p5.mgnotwhole 'MG-CA1 092 on a fresh copy after the copy is not whole (' 1
qt108 p5.nathrew 'NA-CA1 wa_no_ai does not read the way the worker reads it, through the installed NoAiList (' 1
qt108 p5.nathrewt '): probe 1 threw' 1
qt108 p5.lead '  NO UGANDA CUSTOMER GETS AN AI REPLY: THE ASSISTANT-OFF LIST (wa_no_ai, 5.18.107'\''S MIGRATION 092) CANNOT BE READ THE' 1
qt108 p5.failna ' — a failure after the copy means the rollback (root docs/76 §M, carried; root docs/77 §QF.15.3 QD7), never an automatic one: Part QF'\''s two switches off first where either reads on (QD14), then the rollback command, each alone, at the end of this summary. Send this LOG FILE back (never the cash sheet).' 1
qt108 p5.failplain ' — send the log file (never the cash sheet); do not roll back on your own unless staff or customers are affected.' 1
qt108 p5.mgsay '  case "$NA_CA1_R|$NA_P1" in "bad|?"*) MG_SAY=na ;; esac' 1
qt108 p5.ledchg ' the migration ledger CHANGED ' 1
qt108 p5.r7none '$EXPECTED_VERSION adds no migration, and this run applies none' 1
qt108 p5.scchg ' a _schema_checks row changed ' 1
qt108 p5.scnone ') — none may be added or changed: neither $EXPECTED_VERSION'\''s first boot nor a rollback to $BASELINE_VERSION applies a migration' 1
qt108 p5.scsep ' → ' 105
qt108 p5.qcrb2 'QC-RB2 counted after it, on a copy of the book, for the record only: ' 1
qt108 p5.v1notdone 'the automatic rollback did not complete — it did not verify (live=' 1
qt108 p5.v1nd2 '): $EXPECTED_VERSION may still serve, or some installed files may already be $BASELINE_VERSION'\''s, and the public address may still redirect.' 1
qt108 p5.lkb1 'LK-B1 after DEPLOY, before the copy: every ladder key in the four places reads exactly as at LK-G1, key by key and place by place (' 1
qt108 p5.wait6 '  …     waiting 6 s (busy_timeout plus 1 s) after LK-B1 before the baselines (root docs/74 §H.4.4)' 1
qt108 p5.qfg1b 'QF-G1 the baseline, read-only from the live book just before the copy: ' 1
qt108 p5.gave '  gave the $n installed file(s) this release changes or adds the time of this copy, ' 1
qt108 p5.copyat '  copy            at ' 1
qt108 p5.r19 ' — R19 judges from it' 1
qt108 p5.servesok 'container serves $LIVE_AFTER' 1
qt108 p5.lkca1 'LK-CA1 after the copy every ladder key, switch, record key and setting alike, reads in the four places exactly as at LK-B1 — the deploy kept every switch as found (' 1
qt108 p5.menopoll '; the deploy run makes no poll, and no full cycle may have begun yet: --after-only judges it; ' 1
qt108 p5.me2ai 'run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by $EXPECTED_VERSION' 1
qt108 p5.me2im 'cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION' 1
qt108 p5.lmca1 ' entries'\'' new block once and its old block nowhere — 5.18.105'\''s masked lines, which $EXPECTED_VERSION keeps byte for byte, in place, counted as blocks' 1
qt108 p5.lmsinks 'the sinks the masked lines write, records stamped 60 s or more after the copy and of them those holding a run of 9 or more digits (records/with-digits; a stamp that names no zone read in the plugin'\''s zone, $tz, and the reader'\''s control held: ' 1
qt108 p5.lmsinksno 'the sinks the masked lines write: NOT ESTABLISHED — the plugin'\''s zone could not be read or the reader'\''s control did not hold (zone ${tz:-not reported}): ' 1
qt108 p5.whlog 'webhook_log.json' 4
qt108 p5.zone 'return $z === null ? null : (new DateTime($v, $z))->getTimestamp();' 1
qt108 p5.rkey ''\''logged_at'\'', '\''when'\'', '\''received_at'\''] as $k) {' 1
qt108 p5.acca1 'AC-CA1 through the installed QuoteAgentCopy on a copy, its own vault read: on() reads ' 1
qt108 p5.acca2 'AC-CA2 on a copy of the book, through the installed code and $BASELINE_VERSION' 1
qt108 p5.r16 'R16 D3 the installed assistant builds exactly $BASELINE_VERSION' 1
qt108 p5.saafter 'SA-CA1 judges the archived plans'\'' skip in the deploy run, on stage A'\''s own rows of the uCRM service plans — no uCRM request of its own; --after-only reads none.' 1
qt108 p5.vnca4a 'VN-CA4 judges what the deploy wrote in the deploy run, against VN-G6'\''s baseline at the copy'\''s start, which only that run reads (root docs/77 §QF.15.3 QD8)' 1
qt108 p5.vnca4d 'VN-CA4 Part V after the copy, against VN-G6'\''s baseline at the copy'\''s start (' 1
qt108 p5.nottaken 'not taken' 3
qt108 p5.mgca2 'MG-CA2' 3
qt108 p5.waitupto 'waiting up to' 1
qt108 p5.afterwait 'after a wait of' 0
qt108 p5.kmg 'MG_G1=' 2
qt108 p5.kmc 'MG_CA2_SEEN=' 0
qt108 p5.kbd 'BD_A=' 0
qt108 p6.skip 'the container already serves $EXPECTED_PLUGIN_COMMIT — skipping the deploy, running the checks' 1
qt108 p6.chk '--check is stage A before a deploy, and the container already serves $EXPECTED_PLUGIN_COMMIT ($EXPECTED_VERSION) — run --after-only instead, its own command, alone:' 1
qt108 p6.ownhd '  the owner'\''s steps root docs/77 §QF.16 — $EXPECTED_VERSION serves, this --after-only PASSED and LK-AO reads both of' 1
qt108 p6.ownp '  the owner'\''s steps root docs/77 §QF.16 — ' 3
qt108 p6.step0 '                    0. First N-QF13 (scripts/part-e-readings.sh, read-only, its own command, its log in' 1
qt108 p6.step0w '  echo "                    0. First N-QF13 (scripts/part-e-readings.sh, read-only, its own command, its log in"' 1
qt108 p6.s1 '                    1. The surcharge: the one uCRM surcharge §QF.16 step 1 gives, created on uCRM'\''s screen.' 1
qt108 p6.s2 '                    2. The plans (QF-O15): a. rename the two plans step 2a names; b. at once, create the two new' 1
qt108 p6.s2c '                    public_prices_cache.json, and max-age=300 in browsers (QD34) — each showing what step 2'\''s' 1
qt108 p6.s3 '                    3. The monthly billing check (QF-O3): N-QF13 says the surcharge'\''s price is ' 1
qt108 p6.s4 '                    4. The standard quotation records (QF-CK3): every one in force that carries a kit names both fee' 1
qt108 p6.s5 '                    5. Switch on (root docs/77 §QF.8.1): quote_fees_enabled, then connection_quote_full_enabled —' 1
qt108 p6.s6 '                    6. The wording, once both switches read on: QD25'\''s save, scripts/qf-wording-switch-on.sh, its own' 1
qt108 p6.s7 '                    7. The checks: --after-only again (check it, above) — LK-AO then names the switch-on and the' 1
qt108 p6.s7c '                    10 minutes after step 2c, lists no inactive or archived plan (its cache; QD34); the first chat,' 1
qt108 p6.dnbai '                    scripts/dnb-ai-check.sh (read-only, its log in /root/dnb-ai), after the 60-second catalogue' 1
qt108 p6.then2 '                    Then, only once that line has printed, the second — Part Q'\''s switch, connection_quote_enabled,' 1
qt108 p6.qon 'if [ "$QF_AO_Q" = "on" ]; then' 1
qt108 p6.full2no '                    The second, connection_quote_full_enabled, is not printed: Part Q'\''s switch does not read on.' 1
qt108 p6.bothoff '  both read off in every place by the run'\''s latest reading of the keys — nothing to switch off now.' 1
qt108 p6.redepcap 'THIS INSTALL WAS ROLLED BACK AND REDEPLOYED: IF THE SWITCH-ON SESSION RAN BEFORE THE ROLLBACK,' 1
qt108 p6.onlyif '  Only if it is ever needed. A fault in Part QF after the switch-on — the quotation block, the fees or the YES' 1
qt108 p6.feespromise '                    It prints the line \"  quote_fees_enabled = 1\" once it has saved; without that line take' 1
qt108 p6.fullpromise '                    It prints the line \"  connection_quote_full_enabled = 1\" once it has saved.' 1
qt108 p6.cmd.feeson 'QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt108 p6.cmd.fullon 'QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt108 p6.cmd.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt108 p6.cmd.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt108 p6.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt108 p6.qnot '                    PART Q'\''S SWITCH, connection_quote_enabled, DOES NOT READ ON (LK-AO: $QF_AO_Q), AND Q MUST BE ON' 1
qt108 p6.dnr '                    both commands while both of Part QF'\''s switches read off. DO NOT RUN THE LINE BELOW FROM THIS LOG:' 1
qt108 p6.nonepr '  the owner'\''s steps root docs/77 §QF.16 — none printed: LK-AO reads quote_fees_enabled $QF_AO_FEES and' 1
qt108 p6.nonepr2 '                    connection_quote_full_enabled $QF_AO_FULL.' 1
qt108 p6.notread '                    Not read (LK-AO'\''s reading: unread=$(kv "${LK_AO_LINE:-}" unread) nsctl=$(kv "${LK_AO_LINE:-}" nsctl)): no uCRM step and no' 1
qt108 p6.notread2 '                    command is printed. Run --after-only again' 1
qt108 p6.lkunr ''\'' unread='\'', $unread === [] ? '\''-'\'' : implode('\'','\'', $unread),' 1
qt108 p6.kqoff '[ "$(kv "$1" unread)" = "-" ] && printf '\''off'\'' || printf '\''unread'\''' 1
qt108 p6.offon '                    connection_quote_full_enabled on with quote_fees_enabled off is not a state set_config makes (it' 1
qt108 p6.lkao 'LK-AO the ladder'\''s keys changed since the deploy (${at:-?}): $(lk_diff "$m" "$(lk_map "$o")") — the operator'\''s steps; now: ' 1
qt108 p6.done '  the owner'\''s steps root docs/77 §QF.16 — the switch-on is done (LK-AO): quote_fees_enabled and' 1
qt108 p6.rbq '  connection_quote_full_enabled $rbq1, quote_fees_enabled $rbq2 by the run'\''s latest reading of the keys (a switch' 1
qt108 p6.then '  then quote_fees_enabled, refused, with nothing saved, until that line has been printed:' 1
qt108 p6.pbtail 's tools are installed none can turn it off. Its own command, alone, with its own log — it ' 1
qt108 p6.pbruns 'pin) ws="runs" ;;' 1
qt108 p6.pbkq 'echo "reads on" || echo "cannot be read"' 1
qt108 p6.ac2 'AC-CA2 on a copy of the book, through the installed code and $BASELINE_VERSION'\''s, uCRM the pin'\''s recording fake and the pin'\''s fake relay on 127.0.0.1 — the copy first made unable to reach a live system (' 1
qt108 p6.r16 'R16 D3 the installed assistant builds exactly $BASELINE_VERSION'\''s prompt on this server'\''s own configuration for all twelve conversations and for the control, an owner named — which the comparison sees differ from a department'\''s conversation — prompts hashed and compared, never printed or sent' 1
qt108 p6.wchg '; Part QF'\''s two switches as LK-AO reads them: quote_fees_enabled $(rb_kq "${LK_AO_LINE:-}" quote_fees_enabled), connection_quote_full_enabled $(rb_kq "${LK_AO_LINE:-}" connection_quote_full_enabled)' 1
qt108 p7.me1 'ME-CA1' 37
qt108 p7.me2 'ME-CA2' 24
qt108 p7.pass 'ME-CA1 PASS — each follow-up job started in a cycle that began after the copy and returned to master: ' 1
qt108 p7.clause 'errors master caught are not judged — master records duration_ms 0 or more for a job that threw, so a caught throw reads PASS here; no log of master'\''s is read (root docs/77 §QF.15.3 QD20)' 1
qt108 p7.cj107 'caught errors judged from plugin.log' 0
qt108 p7.fail1 'ME-CA1 FAIL —${v#fail} started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at ' 1
qt108 p7.missed ' ran again between two reads of the poll (a newer last_run): the poll missed the window' 1
qt108 p7.ny 'ME-CA1 NOT YET — ' 2
qt108 p7.waitp '  wait  ' 1
qt108 p7.nocyc 'master did not start a new cycle within the poll'\''s bound:${v#nocycle} still read duration_ms -1' 1
qt108 p7.again '; run it again after ' 2
qt108 p7.nyowner 'The owner'\''s steps (root docs/77 §QF.16) wait for a PASSED --after-only.' 1
qt108 p7.nythen 'Then --after-only again, its own command, alone, with its own log:' 1
qt108 p7.unread 'ME-CA1 NOT ESTABLISHED — MASTER'\''S OWN RECORD COULD NOT BE READ FROM THE LIVE STORE (' 1
qt108 p7.me2unread 'ME-CA2 $j NOT ESTABLISHED — master'\''s own record could not be read (ME-CA1'\''s read: ' 1
qt108 p7.nocopy 'ME-CA1 NOT ESTABLISHED — THE COPY'\''S TIME IS NOT KNOWN (${cu:-unset}), SO MASTER'\''S OWN RECORD IS NOT READ AGAINST IT; ME-CA2 likewise; a note, which holds back nothing' 1
qt108 p7.lmnocopy '$c the copy'\''s time is not known (${cu:-unset}) — the logs since the copy are not counted' 1
qt108 p7.lmon 'c="$( [ "$MODE" = "after" ] && echo LM-ON || echo LM-CA2)"' 1
qt108 p7.me2fail 'ME-CA2 FAIL — $j ($why) started after the copy and never returned to master (duration_ms -1), and a later cycle has begun (an entry at ' 1
qt108 p7.whyai 'run_worker.php, which loads workers/AiReplyWorker.php and through it lib/DishNetAiBrain.php, both changed by $EXPECTED_VERSION' 1
qt108 p7.whyim 'cron/inbound_mail.php, which loads lib/DishNetAiBrain.php, changed by $EXPECTED_VERSION' 1
qt108 p7.me2run 'ME-CA2 $j ($why): running since ' 1
qt108 p7.me2runt ', no later cycle yet — FAIL-only, a note' 1
qt108 p7.me2ret 'ME-CA2 $j ($why): started after the copy and returned to master — ' 1
qt108 p7.me2before 'ME-CA2 $j ($why): not started since the copy — ' 1
qt108 p7.me2noent 'ME-CA2 $j ($why): no entry in master'\''s own record — not judged; a note' 1
qt108 p7.me2jobs 'ME2_JOBS="ai_reply inbound_mail"' 1
qt108 p7.me2elif 'elif [ "$n" -gt "$l" ]; then bad "ME-CA2 FAIL' 1
qt108 rb8.offpre 'RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place (NS-G1'\''s rule, on LK-RB0; its control held): nothing of Part QF'\''s to turn off before the rollback' 1
qt108 rb8.capson '$k READS ON IN $(rb_qf_at "$1" "$k")' 1
qt108 rb8.capsun '$k COULD NOT BE READ' 1
qt108 rb8.capstail ' (NS-G1'\''S RULE, ON LK-RB0): ONCE $BASELINE_VERSION'\''S TOOLS ARE INSTALLED NONE CAN TURN IT OFF, AND A REDEPLOY REFUSES WHILE IT READS ON. ANSWER ANYTHING BUT ROLLBACK BELOW — NOTHING HAS BEEN CHANGED — TURN PART QF OFF NOW WITH $EXPECTED_VERSION'\''S OWN set_config, connection_quote_full_enabled FIRST, EACH ITS OWN COMMAND, ALONE, EACH WITH ITS OWN LOG IN $OUT, THEN RUN THE ROLLBACK AGAIN (root docs/77 §QF.15.3 QD14):' 1
qt108 rb8.pdpre 'RB108 THE COMMANDS BELOW WRITE k AND s ONLY: WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE — RUNNING THE ROLLBACK AGAIN WILL READ IT ON AGAIN (root docs/77 §QF.15.3 QD14)' 1
qt108 rb8.pdprew '*[+]p[+]*|*[+]d[+]*) note "RB108 THE COMMANDS BELOW WRITE k AND s ONLY' 1
qt108 rb8.saved0 'RB108 it prints the line \"  connection_quote_full_enabled = 0\" once it has saved; without that line take nothing as saved' 2
qt108 rb8.saved1 'RB108 it prints the line \"  quote_fees_enabled = 0\" once it has saved; without that line take nothing as saved' 2
qt108 rb8.then '  then quote_fees_enabled, its own command, alone — refused, with nothing saved, until the line above has been printed:' 2
qt108 rb8.say 'Part QF as LK-RB0 read it: connection_quote_full_enabled $q1, quote_fees_enabled $q2; K, Q and W.1 kept as they are' 1
qt108 rb8.prompt '  Type ROLLBACK to put %s (%s) back over live %s — %s; nothing written, every switch of the sales follow-up kept as it is — anything else to stop: ' 1
qt108 rb8.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt108 rb8.qwint 'RB108 the three tax texts read QF-O12'\''s interim sentence as the workers read them ($(rb_qw_say "$w"); its sha256 prefix $QF_INTERIM_SHA): nothing to restore' 1
qt108 rb8.qwcaps 'THE THREE TAX TEXTS ARE NOT ALL QF-O12'\''S INTERIM SENTENCE AS THE WORKERS READ THEM ($(rb_qw_say "$w")): UNDER $BASELINE_VERSION THE SWITCH-ON WORDING NAMES FEES ITS QUOTATION LEAVES OUT (root docs/77 §QF.8.2). ANSWER ANYTHING BUT ROLLBACK BELOW — NOTHING HAS BEEN CHANGED — THEN, ONCE PART QF'\''S TWO SWITCHES READ OFF, PUT THE KEPT TEXTS BACK WITH root docs/77 §QF.15.3 QD25'\''S RESTORE, ITS OWN COMMAND, ALONE, THEN RUN THE ROLLBACK AGAIN:' 1
qt108 rb8.rstnote 'RB108 it shows the texts now and the kept copy, lengths and sha256 only, and asks you to type RESTORE; it refuses, changing nothing, while a deploy script runs — so answer this question first — and where there is no kept copy (the switch-on wording was never saved). It logs in $OUT and in its own /root/dnb-sales/qf-wording-restore-<UTC>.log. Then put the two Knowledge Base rows back on the AI Knowledge Base screen, from the kept file it names (root docs/77 §QF.16)' 1
qt108 rb8.txtother 'RB108 the settings text does not read v10 as the workers read it (${RB_PRE_TXT:-not read}): a note — v10 is $BASELINE_VERSION'\''s own, and the rollback changes nothing of it; this script prints no command that writes bot_custom_instructions' 1
qt108 rb8.txtv10 'RB108 the settings text reads v10 as the workers read it (its sha256 prefix the recorded $SA_TXT_V10): v10 is $BASELINE_VERSION'\''s own — nothing to restore' 1
qt108 rb8.yesn 'RB108 the open YES windows: $(kv "$o" nyes) of the assistant'\''s $(kv "$o" ctl) replies in the last $yh hours (connection_quote_yes_hours: $yhs) carry a quotation record (cq), in $(kv "$o" convs) conversation(s)$( [ "$(kv "$o" unparsed)" = "0" ] || echo "; $(kv "$o" unparsed) whose time does not parse, not counted") — under $BASELINE_VERSION, as under $EXPECTED_VERSION with connection_quote_full_enabled off, a YES or a payment claim to these is answered by the model and handed to no one. A note: counts only' 1
qt108 rb8.yesind 'RB108 the open YES windows are INDETERMINATE: no reply of the assistant'\''s at all in the last $yh hours (connection_quote_yes_hours: $yhs), so a count of $(kv "$o" nyes) says nothing' 1
qt108 rb8.yesctl 'nyes=*" ctl=0 "*)' 1
qt108 rb8.yescq 'if ((int)$r['\''cq'\''] === 1) { $n++; $cv[(int)$r['\''conversation_id'\'']] = 1; }' 1
qt108 rb8.plans 'RB108 if root docs/77 §QF.16 step 2 was done: $BASELINE_VERSION reads a plan'\''s isActive only, never archived, so after the rollback the renamed, archived old plans are listed again beside the new ones — in the assistant'\''s plan list and, up to 10 minutes later (public_prices_cache.json), the public price feed. The remedy is step 2'\''s undo, in uCRM, by the owner, in its order: first take the exact names off the new plans — deleted where no service uses them, otherwise renamed and archived — and only then rename the old ones back and un-archive them; never archiving alone, which $BASELINE_VERSION and the staff summary ignore (QD30). This script reads and changes nothing in uCRM; a note, never a refusal' 1
qt108 rb8.unread '[ "$(kv "$1" unread)" = "-" ] && printf '\''off'\'' || printf '\''unread'\''' 1
qt108 rb8.qwcall '"$PDD_IN" "$QF_INTERIM_SHA" 2>/dev/null </dev/null)"' 1
qt108 rb8.satxtcall 'RB_PRE_TXT="$(kv "$(qf_php sa "$sub/code" "$sub" "$SA_TXT_V10")" txt)"' 1
qt108 rb8.container 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt108 rb8.fulloff 'QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt108 rb8.feesoff 'QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt108 rb8.feeson 'QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt108 rb8.fullon 'QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt108 rb8.fullrep 'QF_FULL_REPAIR_CMD="git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c '\''d=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r'\'' _ $PDD_IN $PLUGIN connection_quote_full_enabled 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW repair-connection_quote_full_enabled)"' 1
qt108 rb8.feesrep 'QF_FEES_REPAIR_CMD="git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c '\''d=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r'\'' _ $PDD_IN $PLUGIN quote_fees_enabled 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW repair-quote_fees_enabled)"' 1
qt108 rb8.restore 'QF_RESTORE_CMD="cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)"' 1
qt108 rb8.putback 'PUTBACK_CMD="( cd $REPO && git checkout $BASELINE_COMMIT && { bash scripts/deploy-hybrid.sh; git checkout -; } ) $(LOGW putback)"' 1
qt108 rb8.nonepr 'echo "  the owner'\''s steps root docs/77 §QF.16 — none printed: LK-AO reads quote_fees_enabled $QF_AO_FEES and"' 1
qt108 rb8.nonepr2 'echo "                    connection_quote_full_enabled $QF_AO_FULL."' 1
qt108 rb8.half0 'echo "                    The switch-on is half done (root docs/77 §QF.16 step 5), or a fault was remedied by switching"' 1
qt108 rb8.half1 'echo "                    connection_quote_full_enabled off alone (QD32): no uCRM step and no command is printed here."' 1
qt108 rb8.rbblk 'echo "  connection_quote_full_enabled $rbq1, quote_fees_enabled $rbq2 by the run'\''s latest reading of the keys (a switch"' 1
qt108 rb8.redep1 'echo "                    THIS INSTALL WAS ROLLED BACK AND REDEPLOYED: IF THE SWITCH-ON SESSION RAN BEFORE THE ROLLBACK,"' 1
qt108 rb8.redep2 'echo "                    STEPS 1–4 MAY ALREADY BE DONE — READ N-QF13 FIRST (STEP 0)."' 1
qt108 rb8.redepw '"$(sed -n '\''s/^REDEPLOY=//p'\'' "$STATE" 2>/dev/null | tail -n1)" = "1"' 1
qt108 rb8.ownhdr 'echo "  the owner'\''s steps root docs/77 §QF.16 — $EXPECTED_VERSION serves, this --after-only PASSED and LK-AO reads both of"' 1
qt108 rb8.deployagain 'echo "  deploy again      only once the cause of the rollback is understood, with Part QF'\''s two switches off —"' 1
qt108 rb8.offpost 'RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place after the rollback (NS-G1'\''s rule, its control held): Part QF leaves nothing on, and a later --redeploy is not refused for them' 1
qt108 rb8.capspost ' AFTER THE ROLLBACK (NS-G1'\''S RULE; p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s THE STORE ROW): $BASELINE_VERSION'\''S set_config CANNOT TURN IT OFF — IT IS NOT ONE OF THE SETTINGS THAT TOOL MANAGES — AND A REDEPLOY OF $EXPECTED_VERSION REFUSES WHILE IT READS ON. THE REPAIR IS $EXPECTED_VERSION'\''S OWN set_config, FROM THE RELEASE COMMIT, AGAINST THE DATA FOLDER: IT WRITES THE KYC FILE AND THE STORE ROW TOGETHER. NEVER A HAND EDIT OF ONE FILE — THE STORE ROW WOULD STAY ON. connection_quote_full_enabled FIRST, EACH ITS OWN COMMAND, ALONE, EACH WITH ITS OWN LOG IN $OUT (root docs/77 §QF.15.3 QD14):' 1
qt108 rb8.pdpost 'RB108 THE REPAIR WRITES k AND s ONLY: WHERE A SWITCH READS ON IN p OR d AS WELL, SEND THE LOG FILE BEFORE ANYTHING ELSE — THIS SCRIPT NEVER WRITES EITHER' 1
qt108 rb8.pdpostw '*[+]p[+]*|*[+]d[+]*) note "RB108 THE REPAIR WRITES k AND s ONLY' 1
qt108 rb8.rbthen 'RB108 then ' 1
qt108 rb8.thenrb 'after the quarantine'\''s own --check (next, at the end of this log), the --redeploy printed there reads NS-G1 at its stage A before it asks you to type DEPLOY — answer anything but DEPLOY there if you only want that reading (by then it has taken its backup and begun its state file) —' 1
qt108 rb8.qwintpost 'RB108 the three tax texts read QF-O12'\''s interim sentence after the rollback ($(rb_qw_say "$w")): nothing to restore' 1
qt108 rb8.qwcapspost 'THE THREE TAX TEXTS ARE NOT ALL QF-O12'\''S INTERIM SENTENCE AFTER THE ROLLBACK ($(rb_qw_say "$w")): UNDER $BASELINE_VERSION THE SWITCH-ON WORDING NAMES FEES ITS QUOTATION LEAVES OUT (root docs/77 §QF.8.2) — ONCE THIS RUN HAS ENDED AND BEFORE ANY --redeploy, PUT THE KEPT TEXTS BACK WITH QD25'\''S RESTORE, ITS OWN COMMAND, ALONE:' 1
qt108 rb8.master 'RB108 the installed $MASTER is $BASELINE_VERSION'\''s byte for byte (sha256 ' 1
qt108 rb8.lmrb1 'LM-RB1 the installed files hold each of the ' 1
qt108 rb8.rbps 'RB the assistant'\''s prompt is $BASELINE_VERSION'\''s, byte for byte, on this server'\''s own configuration — every conversation and the control ($PS_RB)' 1
qt108 rb8.rbacross 'across the rollback' 10
qt108 rb8.rbcall 'db_judge RB "${DBS_A:-}" "$DBS_RB" "across the rollback" strict' 1
qt108 rb8.rbnoth 'the container already serves $BASELINE_COMMIT ($BASELINE_VERSION) — nothing to roll back; running the rollback checks' 1
qt108 rb8.lkrb1nj 'LK-RB1 not judged: this run rolled nothing back — the container already served $BASELINE_COMMIT ($BASELINE_VERSION) when it began' 1
qt108 rb8.notver 'the rollback did not verify (live=$(live_commit)). ' 1
qt108 rb8.notverstop 'stop "the rollback did not verify (live=$(live_commit)). $PUTBACK_HAZARD$(pb_para rb) Put $BASELINE_VERSION back by hand, with its own command:$PUTBACK_SHOW"' 1
qt108 rb8.hazard 'The put-back below copies 5.18.107'\''s files and counts nothing.' 1
qt108 rb8.nfd '  Nothing further was done. Send the log file.' 1
qt108 rb8.pbhead '  BEFORE ANY PUT-BACK BY HAND (IT WRITES NOTHING): Part QF' 1
qt108 rb8.pbtoolline 'tools/set_config.php installed now, by sha256 on the host against the pin'\''"'\''"'\''s and %s'\''"'\''"'\''s: %s.' 1
qt108 rb8.pbint '  The three tax texts read QF-O12'\''"'\''"'\''s interim sentence (rb_pre108): nothing to restore.' 1
qt108 rb8.pbrb ' rb_pre108 printed the off commands and the wording before ROLLBACK; if a switch was left on and %s'\''"'\''"'\''s tools are now installed, the repair — %s'\''"'\''"'\''s own set_config from the release commit, printed above beside a command that does not run — is the route that remains.' 1
qt108 rb8.nsnogo 'NO-GO ($c): $(ns_say "$n") reads on (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s the store row; no value is read out). ' 1
qt108 rb8.nspd 'WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). ' 1
qt108 rb8.applied '092 already in the copy'\''s ledger, applied by an earlier deploy' 0
qt108 rb8.bhdr 'B. The rollback: the documented deploy of ' 1
qt108 p8.osh 'the owner'\''s steps root docs/77 §QF.16 — ' 3
qt108 p8.offoff ' serves, this --after-only PASSED and LK-AO reads both of' 1
qt108 p8.rdcap1 'THIS INSTALL WAS ROLLED BACK AND REDEPLOYED: IF THE SWITCH-ON SESSION RAN BEFORE THE ROLLBACK,' 1
qt108 p8.rdcap2 'STEPS 1–4 MAY ALREADY BE DONE — READ N-QF13 FIRST (STEP 0).' 1
qt108 p8.step0 '0. First N-QF13 (scripts/part-e-readings.sh, read-only, its own command, its log in' 1
qt108 p8.step5 '5. Switch on (root docs/77 §QF.8.1): quote_fees_enabled, then connection_quote_full_enabled —' 1
qt108 p8.qwson 'QD25'\''s save, scripts/qf-wording-switch-on.sh, its own' 1
qt108 p8.thenq 'Then, only once that line has printed, the second — Part Q'\''s switch, connection_quote_enabled,' 1
qt108 p8.bothoff '  both read off in every place by the run'\''s latest reading of the keys — nothing to switch off now.' 1
qt108 p8.ondone 'the switch-on is done (LK-AO): quote_fees_enabled and' 1
qt108 p8.noagain 'connection_quote_full_enabled both read on; no step is printed again. A fault after the' 1
qt108 p8.rbon '  connection_quote_full_enabled $rbq1, quote_fees_enabled $rbq2 by the run'\''s latest reading of the keys (a switch' 1
qt108 p8.thenfees 'echo "  then quote_fees_enabled, refused, with nothing saved, until that line has been printed:"' 1
qt108 p8.feeson '--key quote_fees_enabled --value 1' 1
qt108 p8.fullon '--key connection_quote_full_enabled --value 1' 1
qt108 p8.fulloff '--key connection_quote_full_enabled --value 0' 1
qt108 p8.feesoff '--key quote_fees_enabled --value 0' 1
qt108 p8.rstfrag 'bash scripts/qf-wording-restore.sh' 1
qt108 p8.feeson1 '  quote_fees_enabled = 1' 1
qt108 p8.fullon1 '  connection_quote_full_enabled = 1' 1
qt108 p8.fulloff0 '  connection_quote_full_enabled = 0' 3
qt108 p8.feesoff0 '  quote_fees_enabled = 0' 2
qt108 p8.acca2 'AC-CA2 on a copy of the book, through the installed code and ' 1
qt108 p8.r16 'R16 D3 the installed assistant builds exactly ' 1
qt108 p8.rboff 'RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place (NS-G1'\''s rule, on LK-RB0; its control held): nothing of Part QF'\''s to turn off before the rollback' 1
qt108 p8.rbqw 'THE THREE TAX TEXTS ARE NOT ALL QF-O12'\''S INTERIM SENTENCE AS THE WORKERS READ THEM (' 1
qt108 p8.qwsay 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' 1
qt108 p8.rbint 'RB108 the three tax texts read QF-O12'\''s interim sentence as the workers read them (' 1
qt108 p8.rbint2 '; its sha256 prefix $QF_INTERIM_SHA): nothing to restore' 1
qt108 p8.hdrsent 'The new log lines carry no phone number, price or amount' 1
qt108 p8.wmg1 'printf '\''MG_G1=%s' 0
qt108 p8.wbda 'printf '\''BD_A=%s' 0
qt108 p8.wmgca2 'MG_CA2_SEEN' 0
qt108 p8.ctr 'CONTAINER="${UCRM_CONTAINER:-ucrm}"' 1
qt108 p8.inc 'IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"' 1
qt108 p8.pereads 'scripts/part-e-readings.sh' 10
qt108 p8.aicheck 'scripts/dnb-ai-check.sh' 6
qt108 p8.asgfeeson '  QF_FEES_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-quote_fees_enabled)"' 1
qt108 p8.asgfullon '  QF_FULL_ON_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 1 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW seton-connection_quote_full_enabled)"' 1
qt108 p8.asgfulloff '  QF_FULL_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key connection_quote_full_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-connection_quote_full_enabled)"' 1
qt108 p8.asgfeesoff '  QF_FEES_OFF_CMD="docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER php $IN_CONTAINER/tools/set_config.php --key quote_fees_enabled --value 0 2>&1 | sed '\''/^  AI SETTINGS\$/,\$d'\'' $(LOGW setoff-quote_fees_enabled)"' 1
qt108 p8.asgrst 'QF_RESTORE_CMD="cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)"' 1
# ┄┄ 108-0q the registry ends ┄┄
QTR108="$(qtcheck108 "$SRC108")"
case "$QTR108" in
  "n=${#QTK108[@]} bad=- control=caught") [ "${#QTK108[@]}" -ge 1 ] || { echo "refusing: no quoted text is registered"; exit 2; } ;;
  "n=0 "*) echo "refusing: no quoted text is registered ($QTR108) — every part's qt108 lines belong between the registry's two marker lines (design §B.9)"; exit 2 ;;
  *" control=caught") echo "refusing: quoted text(s) no longer occur in $F108 as registered — $(printf '%s' "${QTR108#* bad=}" | sed -E 's/ control=.*$//; s/([^,:]+):([0-9]+)\/([0-9]+)/\1 found \2 time(s), registered \3/g; s/,/; /g') — the script changed under the case that quotes it: re-count the text on the script, or fix the case, never the check (design §B.9)"; exit 2 ;;
  *) echo "refusing: the quoted-text reading did not hold its own control ($QTR108) — a registered text given a wrong count must be named"; exit 2 ;;
esac

# ── 108-0s the static guard (design §B.8; map-cases 10k; M8 §2.6). 5.18.107's reader (rh107q.py verbs107, rh106q.py's
# rules) reads 5.18.108's script as lk=1 qftool=0 wrapper=0 verbs=0 cmds=- printed-only=0: QD15 retired the wrapper's three
# printed commands (BD_OFF_CMD, BD_DRAIN_CMD, W1_ON_CMD), and the one line naming $QF_WRAPPER prints its "show". This
# rehearsal's reader (rh108q.py verbs108) reads the same four counts by the same rules and, beyond them, that 5.18.108 RUNS
# no writer: no set_config --key outside display text (setrun=0) but Q-CA6's carried refusal on a throwaway data folder of
# its own (probe=1, 5.18.102's: DN_DATA_DIR="$d", --value disabled), no wording script run (wording=0); and that its seven
# display variables — owner_cmds' six and QF_RESTORE_CMD, in the order the script assigns them — are each used only to be
# printed (echo or printf, or a case whose two arms are each one printf; the variable in double quotes, in no $( … ); the
# line's unquoted words running nothing). The expected line was measured on the interim build I4 (13 Dec) and stands for
# the final script, whose bytes are I4's where PERSONA's values hold (M8 §4.3). Its control, one plant per display variable
# inserted before the script's last line (its anchor a registered text): QF_FEES_ON_CMD's command and QF_RESTORE_CMD's
# script run by their own text (the setrun and wording rules), and the five others run through the variable — eval, bare,
# printed into a shell, printed from inside $( sh -c … ), one case arm running it — each of which must be refused on the
# reading's field that names it; R7's three inherited plants (qf_tool run with a writing verb, the wrapper run, the
# switch tool run by its path), each refused on its own inherited field; QF_FEES_ON_CMD's command chained after an echo on
# one line, refused on setrun (review 1, P123-1: a print is text only as its line's last command); and an inert line (the
# control on the control) that must change nothing. ──
VB108_WANT='lk=1 qftool=0 wrapper=0 verbs=0 setrun=0 probe=1 wording=0 cmds=QF_RESTORE_CMD,QF_FULL_OFF_CMD,QF_FEES_OFF_CMD,QF_FEES_ON_CMD,QF_FULL_ON_CMD,QF_FULL_REPAIR_CMD,QF_FEES_REPAIR_CMD printed-only=7'
VBX108_WANT='lk=1 qftool=0 wrapper=0 verbs=0 cmds=- printed-only=0'
VBC108_WANT='inert:same,feeson:setrun,chained:setrun,fullon:printed-only,fulloff:printed-only,feesoff:printed-only,fullrepair:printed-only,feesrepair:printed-only,restore:wording,qftool:qftool,wrapper:wrapper,verbs:verbs'
VB108_EARLY="$(python3 -I "$H108_DIR/rh108q.py" verbs108 "$SRC108" 2>/dev/null)"
[ "$VB108_EARLY" = "$VB108_WANT" ] || { echo "refusing: $F108's static guard reads $VB108_EARLY (want $VB108_WANT)"; exit 2; }
[ -f "$H108_DIR/../deploy-5.18.107/rh107q.py" ] || { echo "refusing: 5.18.107's rehearsal's reader is not beside this one"; exit 2; }
VBX108_EARLY="$(python3 -I "$H108_DIR/../deploy-5.18.107/rh107q.py" verbs107 "$SRC108" 2>/dev/null)"
[ "$VBX108_EARLY" = "$VBX108_WANT" ] || { echo "refusing: 5.18.107's reader reads $F108's static guard as $VBX108_EARLY (want $VBX108_WANT)"; exit 2; }
VBD108="$(mktemp -d)"
VBC108="$(python3 -I - "$SRC108" "$VBD108" "$H108_DIR/rh108q.py" "$VB108_WANT" "$(qtv108 vtail108)" <<'PY'
import subprocess, sys
src, d, q, want, tailtext = sys.argv[1:6]
s = open(src, encoding='utf-8').read()
tail = '\n' + tailtext + '\n'
assert tailtext and s.count(tail) == 1 and s.endswith(tail), 'tail'
plants = {'inert': '  : rh108-inert\n',
          'feeson': '  docker exec -u "$DB_OWNER" -e DN_DATA_DIR="$PDD_IN" "$CONTAINER" php "$IN_CONTAINER/tools/set_config.php" --key quote_fees_enabled --value 1 >/dev/null 2>&1\n',
          # review 1, P123-1: the same command chained after an echo on one line — a print is text only as its line's last command
          'chained': '  echo "x"; php "$IN_CONTAINER/tools/set_config.php" --key quote_fees_enabled --value 1\n',
          'fullon': '  eval "$QF_FULL_ON_CMD"\n',
          'fulloff': '  $QF_FULL_OFF_CMD\n',
          'feesoff': '  printf \'%s\\n\' "$QF_FEES_OFF_CMD" | sh\n',
          'fullrepair': '  echo "$(sh -c "$QF_FULL_REPAIR_CMD")"\n',
          'feesrepair': '  case "$k" in quote_fees_enabled) bash -c "$QF_FEES_REPAIR_CMD" ;; *) printf \'\\n      %s\' "$QF_FEES_REPAIR_CMD" ;; esac\n',
          'restore': '  ( cd "$REPO" && bash scripts/qf-wording-restore.sh )\n',
          # R7's three inherited plants, on rh108q.py's copy of rh107q.py's rules (build-notes: ten plants)
          'qftool': '  qf_tool "$PIN_ROOT" on chase\n',
          'wrapper': '  "$QF_WRAPPER" on chase\n',
          'verbs': '  php "$IN_CONTAINER/$QF_TOOL" on chase\n'}
fields = lambda line: [w.split('=', 1) for w in line.split(' ')]
w = dict(fields(want))
out = []
for k, line in plants.items():
    t = s[:-len(tail)] + '\n' + line + tail.lstrip('\n')
    assert t.count(line) == 1 and t.endswith(tail) and len(t) == len(s) + len(line), k
    f = '%s/%s.sh' % (d, k)
    open(f, 'w', encoding='utf-8').write(t)
    r = subprocess.run([sys.executable, '-I', q, 'verbs108', f], capture_output=True, text=True).stdout.strip()
    if r == want:
        out.append('%s:same' % k)
        continue
    g = dict(x for x in fields(r) if len(x) == 2)
    diff = [n for n, _ in fields(want) if g.get(n) != w[n]]
    out.append('%s:%s' % (k, diff[0] if diff else 'other'))
print(','.join(out))
PY
)"; rm -rf "${VBD108:?}"
[ "$VBC108" = "$VBC108_WANT" ] || { echo "refusing: the static guard's control did not hold ($VBC108; want $VBC108_WANT)"; exit 2; }

# ── 108-cut: 5.18.107's rehearsal, up to just before 107-10 (M8 §1.1, §1.4; R7's 107-cut one release on) ────────────────
H107_HARNESS108="$H108_DIR/../deploy-5.18.107/rehearse.sh"
[ -f "$H107_HARNESS108" ] || { echo "refusing: 5.18.107's rehearsal is not beside this one"; exit 2; }
H108_PREFIX="$(mktemp)"
python3 -I - "$H107_HARNESS108" "$H108_PREFIX" <<'PY' || { echo "refusing: the previous release's rehearsal could not be cut before its last section (its sweeps)"; rm -f "$H108_PREFIX"; exit 2; }
import sys
src, dst = sys.argv[1], sys.argv[2]
anchor = 'echo; echo "== 107-10. what the rehearsal left behind, over 104\'s, 105\'s, 106\'s and 107\'s records alike: the sweeps, the fixtures\' leftovers, the chain\'s failure files =="'
lines = open(src, encoding='utf-8').read().split('\n')
at = [i for i, l in enumerate(lines) if l == anchor]
assert len(at) == 1, len(at)
assert at[0] > 1900, at[0]
# the last section heading before the anchor is 107-9's; the last code line before the anchor's box comment is 107-9zz's
# check, its label once in the cut; between it and the anchor, comment lines only (M8 §1.1)
heads = [i for i in range(at[0]) if lines[i].startswith('echo; echo "== 107-')]
assert heads and lines[heads[-1]].startswith('echo; echo "== 107-9. the final redeploy (NS-G1 GO with \'0\')'), (lines[heads[-1]][:60] if heads else 'none')
body = lines[heads[-1]:at[0]]
code = [l for l in body if l.strip() and not l.lstrip().startswith('#')]
label = '"107-9zz the exit: '
assert code[-1].startswith('check ') and label in code[-1], code[-1][:60]
cut = '\n'.join(lines[:at[0]])
assert cut.count(label) == 1, cut.count(label)
tail_i = max(i for i, l in enumerate(lines[:at[0]]) if label in l)
assert all((not l.strip()) or l.lstrip().startswith('#') for l in lines[tail_i + 1:at[0]]), 'code between the last check and the anchor'
pre = cut + '\n'
# The one edit: 5.18.107's rehearsal finds its helpers beside itself ($0's folder); sourced from here, $0 is this file, so its
# one line naming that folder points at its own folder instead — asserted: the line once, the line after it H107_ROOT's, in
# its guards (at least 40 lines before it — there are 44 — and before the line naming 5.18.106's rehearsal, its cut),
# replaced once, the new line once and the old line nowhere, the length as the arithmetic gives it.
old_dir = 'H107_DIR="$(cd "$(dirname "$0")" && pwd)"\n'
new_dir = 'H107_DIR="$(cd "$(dirname "$0")/../deploy-5.18.107" && pwd)"\n'
assert pre.count(old_dir) == 1, pre.count(old_dir)
assert pre.count(new_dir) == 0, pre.count(new_dir)
i_old = pre.index(old_dir)
assert pre[i_old + len(old_dir):].startswith('H107_ROOT='), 'H107_ROOT does not follow'
assert pre[:i_old].count('\n') >= 40, pre[:i_old].count('\n')
assert pre.count('\nH106_HARNESS107=') == 1 and i_old < pre.index('\nH106_HARNESS107='), 'not in the guards'
pre2 = pre.replace(old_dir, new_dir, 1)
assert pre2.count(new_dir) == 1 and pre2.count(old_dir) == 0 and len(pre2) == len(pre) + len(new_dir) - len(old_dir)
# (a) each the start of exactly one line of the cut: M8 §1.4's variables, R7's own guards (so sourcing the cut runs them,
# M8 §1.1's end), and every 107 function head of M8 §1.3, written as name() {
need = ('H106_HARNESS107=', 'DEPLOY107=', 'OUT107="$SB/out107"; mkdir -p "$OUT107"; STATE107=', 'R107=', 'H107=', 'L2ON107=',
        'ONP107=', 'CM107=', 'ADDED107=', 'CHANGED107=', 'P107="$(sv107', 'B107="$(sv107', 'REL107=', 'PR107=', 'RX107=',
        'FORMS107=', 'NM107F=', 'SNAP107=', 'KEEP107=', 'AN107=', 'STK107=', 'P107R=', 'BDOFF107=', 'W1ON107=', 'KOFF107=',
        'K9ON_107=', 'TX107=', 'SETTXT107=', 'LAD107=', 'NAS107=', 'TRAP0_107=', 'EVO0_107=', 'AM0_107=', 'ST0_107=',
        'WL0_107=', 'TZ7_107=', 'FAIL_PRE107=',
        '# ── 107-0 the guards ', 'for f in /data/ucrm /opt/dishnet /var/run/docker.sock /run/docker.sock; do', 'P107_EARLY=',
        'T1_EARLY107=', 'MSR107_EARLY=', 'VB107_EARLY=', 'VBX107_EARLY=', 'VBC107=', 'B107_EARLY=', 'W8ROOT107=',
        'H107_PREFIX="$(mktemp)"', '. "$H107_PREFIX"', 'rm -f "$H107_PREFIX"')
fns = ('sv107e', 'sv107', 'q107', 'kv107', 'jv107', 'nsd107', 'printed107', 'hasid107', 'clkfwd107', 'mstamp107', 'cpr107',
       'boot107', 'seed107', 'seedk107', 'sd107', 'pinroot107', 'ledger107', 'ledgerx107', 'log107', 'bookdig107', 'ms107',
       'logsha107', 'kept107', 'fxs107', 'fxb107', 'fxsh107', 'nskept107', 'rbcopy107',
       'LOGW107', 'digest107', 'left107', 'installed107', 'onall107', 'expect107', 'keysum107', 'backups107', 'states107',
       'run107', 'run107c', 'run_line107c', 'last107', 'rc107', 'secs107', 'fresh107', 'tidy107', 'went107', 'quiet107',
       'nogo107', 'checkgo107', 'sget107', 'aft107', 'rbx107', 'hold107', 'csb1run107', 'rbhold107', 'pollrun107', 'LEFT107',
       'arm107', 'anc107', 'weak107', 'ancc107', 'mutant107', 'snap107', 'snapeq107', 'reset107', 'ph107', 'cleanup107',
       'ao107', 'sdrop107', 'sback107', 'back4_107', 'schedL107', 'schedat107', 'schedath107', 'rbno107', 'rbq107',
       'worker107', 'verd107', 'dep107', 'dfail107', 'pin092_107', 'mig3_107', 'arm4_107', 'rbset107', 'dredeploy107',
       'plant2_107', 'v1run107')
assert len(fns) == len(set(fns)) == 87, len(fns)
for x in need + tuple(f + '() {' for f in fns):
    assert ('\n' + pre2).count('\n' + x) == 1, x   # each the start of exactly one line
open(dst, 'w', encoding='utf-8').write(pre2)
PY
# shellcheck disable=SC1090
. "$H108_PREFIX"
rm -f "$H108_PREFIX"
# (b) the functions 108 calls through the 107 layer, after sourcing (or restoring): M8 §1.3's 107 functions, R7's own list of
# the 106/105/104 layer's (R7:190–200), and the chain's stand-in helpers M8 §1.3 names beside them
for f108 in sv107e sv107 q107 kv107 jv107 nsd107 printed107 hasid107 clkfwd107 mstamp107 cpr107 boot107 seed107 seedk107 sd107 \
            pinroot107 ledger107 ledgerx107 log107 bookdig107 ms107 logsha107 kept107 fxs107 fxb107 fxsh107 nskept107 rbcopy107 \
            LOGW107 digest107 left107 installed107 onall107 expect107 keysum107 backups107 states107 run107 run107c run_line107c \
            last107 rc107 secs107 fresh107 tidy107 went107 quiet107 nogo107 checkgo107 sget107 aft107 rbx107 hold107 csb1run107 \
            rbhold107 pollrun107 LEFT107 arm107 anc107 weak107 ancc107 mutant107 snap107 snapeq107 reset107 ph107 cleanup107 ao107 \
            sdrop107 sback107 back4_107 schedL107 schedat107 schedath107 rbno107 rbq107 worker107 verd107 dep107 dfail107 \
            pin092_107 mig3_107 arm4_107 rbset107 dredeploy107 plant2_107 v1run107 \
            run106 run106c run_line106c fresh106 tidy106 installed106 left106 nogo106 checkgo106 weak106 anc106 ancc106 keep106 back106 \
            mark106 cut106 aft106 rbx106 qcheck106 dredeploy106 v1run106 csb1run106 master106 sender106 seed106 seed106r plant106 \
            setcfg106 setrc106 sget106 q106 kv106 cond106 dpre106 dstdrop106 cleanup106 expect106 onall106 quiet106 went106 last106 \
            rc106 sv106 sweep106 nr106 tst106 lock106 unlock106 refuse106 refused106 evopost106 uo106 tl106 sweep105 spent99 backups106 states106 keyf106 keysum106 \
            run104 fresh104 weak104 live104 sf104 sf104c sfrc104 clk_set104 clk_to104 fnow104 kat104 kday104 kdow104 dsnap104 drest104 \
            kv104 q104 master104 sched104 ledger104 owner104 sv104 install_commit idle104 base_log onst104 dk104 pubget v1read102 \
            check has okline noteline failline fails printed live inst_ver data94 kept_state evo_calls vt_host qj n103 \
            run105 run105c fresh105 tidy105 weak105 anc105 aft105 rbx105 onall105 on105 lk105 lkmap105 counts105 digest105 q105 kv105 \
            ref105 jf105 sv105 sqx standin_page u99_set u99_state_102; do
  declare -F "$f108" >/dev/null || { echo "refusing: the rehearsals this one runs did not define $f108()"; exit 2; }
done
# (b2) the quarantine's --check one real second on (18 Dec, the record's part 2, trial r2): A14 takes a --check as begun
# after a copy only by the second, and refuses one begun in the copy's own second, rightly — their order cannot be told.
# On an idle machine 108-8o's --check began in its rollback's copy second (both 18:00:11 on the clock), the --redeploy
# after it refused at A14, and 8j onwards followed from that. The clock is real time plus an offset (rh104-clock.c), so
# one real second first puts every --check from here on in a later second than any copy already made. Defined here,
# after the chain: the sections it already ran are untouched.
eval "qcheck106_now108() $(declare -f qcheck106 | tail -n +2)"
qcheck106() { sleep 1; qcheck106_now108 "$@"; }
# (c) non-empty: M8 §1.3's 107 variables (NSK107, LX4_107 and MS0_107 assigned mid-line, so read here only) and R7's own
# list (R7:201–205); and 107's phone list, which 108-infra extends
for v108 in P107 P107F V107 B107 B107F BV107 REL107 DEPLOY107 OUT107 STATE107 LKF107 R107 H107 ONP107 L2ON107 ADDED107 CHANGED107 \
            CM107 ALLCSV107 SETCSV107 STEPMAP107 LAD107 KON107 QON107 W1ON107 K9ON_107 KOFF107 QOFF107 BDOFF107 BDDR107 \
            PR107 RX107 FORMS107 NM107F NAMES104 TX107 SETTXT107 P107R TZ7_107 NAS107 SNAP107 KEEP107 STK107 NSK107 AN107 \
            AM0_107 WF0_107 BR0_107 ST0_107 WL0_107 WF0X_107 LX4_107 MS0_107 EVO0_107 FAIL_PRE107 TRAP0_107 \
            SB REPO R P PD DATA VAULT RECS PLUGIN_BASE WEB_OK AFTER94 SCAN96 U99 PHPBIN IN_CONTAINER DATE_TS98 EVO_URL \
            CLKPRE104 CLKF104 R104 SALES104 REPORT104 \
            DEPLOY106 OUT106 STATE106 LKF106 R106 H106 P106 P106F V106 B106 B106F BV106 REL106 CM106 ADDED106 ONP106 L1ON106 L2ON106 \
            LIM106 PR106 FORMS106 NM106F EVO0_106 AM0_106 RF4_106 J1A106 ALLCSV105 SETCSV105 STEPMAP105; do
  [ -n "${!v108:-}" ] || { echo "refusing: the rehearsals this one runs did not set $v108"; exit 2; }
done
[ -s "$R107/phones107.txt" ] || { echo "refusing: the rehearsals this one runs left no 107 phone list ($R107/phones107.txt)"; exit 2; }
# the re-point took effect: the 107 layer found its helpers in its own folder, and both layers name one checkout
[ "$H107_DIR" = "$(cd "$H108_DIR/../deploy-5.18.107" && pwd)" ] && [ "$H107_ROOT" = "$H108_ROOT" ] \
  || { echo "refusing: the 107 layer's folder is $H107_DIR and its checkout $H107_ROOT — not 5.18.107's rehearsal beside this one, in this checkout"; exit 2; }
FAIL_PRE108=$FAILN   # the earlier rehearsals' failures, before this release's own sections: the last line names them (design §B.10)

# ══════════════════════════════════════════════════════════════════════════════════════
# 5.18.108's own rehearsal, on the sandbox built above.
# ══════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-0. the guards, read before the chain was built and read again here: the script and its pins, partB and partT, the quoted texts, the static guard, the cut =="
check "$( [ "$(git -C "$REPO" rev-parse -q --verify "$P108_EARLY^{commit}" 2>/dev/null)" = "$P108F_EARLY" ] && echo full)|$( [ "$B108F_EARLY" = "$P107F" ] && echo base107)|$( case "$MSR108_EARLY" in "measured="[1-9]*" expected=-") echo measured ;; *) echo "$MSR108_EARLY" ;; esac)" \
      "full|base107|measured" \
  "108-0a $( [ -n "$MEASURE108" ] && echo "the measuring run's interim build" || echo "the committed $F108") pinned to $P108_EARLY (its full form the clone's object), its baseline $B108_EARLY 5.18.107's own pin — the chain's P107, read from both scripts; partB's MEASURED all measured"
if [ -n "$MEASURE108" ]; then
  check "$(python3 -I - "$H108_ROOT/wip/derive-5.18.108/partT.py" <<'PY' 2>/dev/null
import ast, sys
tree = ast.parse(open(sys.argv[1], encoding='utf-8').read())
v = {t.id: n.value.value for n in tree.body if isinstance(n, ast.Assign) for t in n.targets
     if getattr(t, 'id', '') in ('PERSONA_MEASURED_ON', 'PERSONA_MEASURED_PHP') and isinstance(n.value, ast.Constant)}
print('%s|%s' % (v.get('PERSONA_MEASURED_ON', '?') or 'empty', v.get('PERSONA_MEASURED_PHP', '?') or 'empty'))
PY
)" "empty|empty" "108-0b MEASURE ONLY: partT records no PERSONA measurement yet, so this run measures it and stops after 108-pre's RH-NOTE (design §B.1)"
  echo "  note  RH-NOTE 108-0: MEASURE ONLY — REHEARSE_MEASURE108 names the interim build $MEASURE108 (sha256 $(sha256sum < "$MEASURE108" | cut -c1-16)…); this run is not a record of 5.18.108's rehearsal (design §B.1, §E)"
else
  check "$( [ "$(tree108e "$PON108_EARLY" | sha256sum | cut -c1-64)" = "$(tree108e "$P108F_EARLY" | sha256sum | cut -c1-64)" ] && echo pintree)|$( [ "$(tree108e "$P108F_EARLY" | grep -c .)" -lt "$(git -C "$H108_ROOT" ls-tree -r "$P108F_EARLY" -- "$PLUG108_EARLY" | grep -c .)" ] && echo filtered)" \
        "pintree|filtered" \
    "108-0b partT's PERSONA measured on ${PON108_EARLY:0:7}, whose plugin tree outside tests/ is the pin's (partT's own rule, re-read with git ls-tree; the filter took tests/ out), its PHP recorded"
fi
check "$(qtcheck108 "$SRC108")" "n=${#QTK108[@]} bad=- control=caught" \
  "108-0q the ${#QTK108[@]} registered quoted texts each occur in the script as often as registered (design §B.9); the reading's control: a registered text given its count plus one, and a text not in the script, both named"
check "$(python3 -I "$H108_DIR/rh108q.py" verbs108 "$SRC108" 2>/dev/null)|$(python3 -I "$H107_DIR/rh107q.py" verbs107 "$SRC108" 2>/dev/null)|$VBC108" \
      "$VB108_WANT|$VBX108_WANT|$VBC108_WANT" \
  "108-0s the static guard: no switch-tool verb, no set_config outside display text but Q-CA6's throwaway refusal, no wording script run; the seven display variables printed only; 5.18.107's reader the same four counts; each of the eleven plants refused on its own field, the inert one changing nothing"
check "$( [ "$H107_DIR" = "$(cd "$H108_DIR/../deploy-5.18.107" && pwd)" ] && echo repointed)|$( [ "$H107_ROOT" = "$H108_ROOT" ] && echo oneroot)|$(n103 "$FAIL_PRE108")" \
      "repointed|oneroot|$FAIL_PRE108" \
  "108-cut 5.18.107's rehearsal cut before 107-10, its one folder line re-pointed, sourced (or restored); its functions and variables in place; FAIL_PRE108 a count"
echo "  note  RH-NOTE 108-cut: the chain's failures before 5.18.108's own sections: FAIL_PRE108=$FAIL_PRE108 — reported with their attribution at 108-10 (wip/rehearsal-5.18.108/dev/chain1-failures.md), never absorbed (design §B.10)"
# ══════════════════════════════════════════════════════════════════════════════════════
# 108-infra — 5.18.108's machinery, one release on from 5.18.107's (R7:212–806; M8 §2.1–§2.7; design §B.6, §B.9, §B.10,
# §B.12, §C, §F). Every text the script prints that a reading here expects is a registered quoted text, used only as
# "$(qtv108 KEY)" (design §B.9; the keys inf108.*, their counts checked at 108-0q before the chain is built); where a line
# holds a variable, the registered fragments that hold none are composed with the values this rehearsal reads from the
# script and from Git. Every insertion into a stand-in is asserted — its anchor's count, the order, the replacement's count,
# the result — and has its control; every reading its positive control. The states the helpers leave (design §F):
# reset108 → S0 (108-pre's snapshot, 771a3c1 serving); dep108 → S1 when PASSED; dredeploy108 → S1′; rbx108 and v1run108 →
# 771a3c1 serving.
# ══════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-infra. 5.18.108's own: the script in the clone, its folders, runners and readers, the chain's clock and W.8 carried, the hooks, the weakened copies, the snapshot, its own numbers, A13's and R18's lines kept =="
# ── 108-infra 0 — what this part reaches through the chain beyond 108-cut's lists (M8 §1.3): each defined, each set ──
for f108 in tag106 ug102 tables104 qrun104c; do declare -F "$f108" >/dev/null || { echo "refusing: the rehearsals this one runs did not define $f108()"; exit 2; }; done
for v108 in MOUNT PLUGINS WPORT W8P107 APPKEY99 U99_URL; do [ -n "${!v108:-}" ] || { echo "refusing: the rehearsals this one runs did not set $v108"; exit 2; }; done
[ -f "$H107/boot.php" ] || { echo "refusing: 5.18.107's boot.php ($H107/boot.php) is not in the sandbox"; exit 2; }
# the chain's failure files and the stand-ins' counters as 108's sections find them — 108-10 reads each against these
AM0_108="$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")"; WF0_108="$(n103 "$(grep -c . "$R104/wait104.fail" 2>/dev/null)")"
BR0_108="$(n103 "$(grep -c '^run108-' "$SB/bad-runs" 2>/dev/null)")"
ST0_108="$(git -C "$R" status --porcelain 2>/dev/null | sha256sum | cut -c1-16)"   # this checkout as the rehearsal found it
WL0_108="$(n103 "$(grep -c . "$SB/web.log" 2>/dev/null)")"; WF0X_108="$(n103 "$(grep -cE 'Fatal error|Parse error' "$SB/web.log" 2>/dev/null)")"
BF0_108="$(n103 "$(grep -c . "$SB/boot107.fired" 2>/dev/null)")"; RF0_108="$(n103 "$(grep -c . "$SB/rbfail107.fired" 2>/dev/null)")"   # design §B.6: never fire under 108

# ── 108-infra a — the script under rehearsal into the clone (design §A, §B.1, §C; R7:217–233 one release on): the committed
# script — or, in the measuring run alone, the interim build REHEARSE_MEASURE108 names (SRC108, 108-0a), never "$R/$F108"
# there — copied, and compared byte for byte; its registered texts counted in the copy exactly as in its source (108-0q's
# reading, QTR108). The three wording scripts and the files they call (tax-wording-restore.sh, tax-wording.php,
# qf-wording.php) as the checkout's HEAD has them: 108-pre and 108-9 run them as the owner does. 5.18.107's script as
# committed. Every pin read from the copy, never written; the mode words of the verdict lines read from the script's own
# option parsing (inf108.mode*), so that a composed verdict line is the script's. ──
DEPLOY108="$REPO/$F108"
[ "$R" = "$H108_ROOT" ] || { echo "refusing: the chain's checkout ($R) is not this rehearsal's ($H108_ROOT)"; exit 2; }
if [ -z "$MEASURE108" ]; then
  [ "$SRC108" = "$R/$F108" ] || { echo "refusing: a record run rehearses $R/$F108, not $SRC108"; exit 2; }
  git -C "$R" ls-files --error-unmatch "$F108" >/dev/null 2>&1 || { echo "refusing: $F108 is not committed — commit it, then rehearse"; exit 2; }
  git -C "$R" diff --quiet HEAD -- "$F108" || { echo "refusing: $F108 differs from the committed one — commit it, then rehearse"; exit 2; }
fi
cp "$SRC108" "$DEPLOY108"
WD108="scripts/tax-wording-now.sh scripts/tax-wording-restore.sh scripts/tax-wording.php scripts/qf-wording-switch-on.sh scripts/qf-wording-restore.sh scripts/qf-wording.php"
for f108 in $WD108; do git -C "$R" show "3302c88:$f108" > "$REPO/$f108"; done   # 5.18.109 (FW-21): the record commit's, retired at HEAD
cmp -s "$R/$F107_108" "$REPO/$F107_108" || cp -p "$R/$F107_108" "$REPO/$F107_108"   # only if it differs, its time kept: 108-infra e reads -newer than it
sv108() { sed -nE "s/^$2=\"([^\"]*)\".*/\1/p; t; s/^$2=([^ \";]+).*/\1/p" "${1:-$DEPLOY108}" | head -1; }   # sv108 FILE NAME — a value the script states ("" for DEPLOY108)
P108="$(sv108 "" EXPECTED_PLUGIN_COMMIT)"; P108F="$(sv108 "" EXPECTED_PLUGIN_COMMIT_FULL)"; V108="$(sv108 "" EXPECTED_VERSION)"
B108="$(sv108 "" BASELINE_COMMIT)"; B108F="$(sv108 "" BASELINE_COMMIT_FULL)"; BV108="$(sv108 "" BASELINE_VERSION)"
REL108="$(sv108 "" RELEASE_BRANCH)"
git -C "$REPO" fetch -q origin "refs/heads/$REL108:refs/remotes/origin/$REL108" 2>/dev/null || true
if ! git -C "$REPO" cat-file -e "$P108F^{commit}" 2>/dev/null; then
  # the release branch not pushed: the checkout's own branch that holds the pin (read from Git, never named here)
  for b108 in $(git -C "$R" for-each-ref --contains "$P108F" --format='%(refname:short)' refs/heads 2>/dev/null | head -3); do
    git -C "$REPO" fetch -q origin "refs/heads/$b108:refs/remotes/origin/$b108" 2>/dev/null && break
  done
fi
git -C "$REPO" cat-file -e "$P108F^{commit}" 2>/dev/null || { echo "refusing: the clone does not hold $V108's pin $P108F"; exit 2; }
MW_AFTER108="$(sed -nE 's/^.*MODE="([a-z]+)";$/\1/p' <<<"$(qtv108 inf108.modeafter)")"; MW_RB108="$(sed -nE 's/^.*MODE="([a-z]+)";$/\1/p' <<<"$(qtv108 inf108.moderb)")"
MW_DEP108="$(sed -nE 's/^.*MODE="([a-z]+)";$/\1/p' <<<"$(qtv108 inf108.modedeploy)")"
# 5.18.108's baseline is the chain's P107 — read from both scripts, as R7:233–234 read 107's against P106 (M8 §1.3)
check "$(cmp -s "$SRC108" "$DEPLOY108" && echo copied)|$( [ "$(qtcheck108 "$DEPLOY108")" = "$QTR108" ] && echo texts)|$(for f108 in $WD108; do git -C "$R" show "HEAD:$f108" 2>/dev/null | cmp -s - "$REPO/$f108" && echo x; done | grep -c x)|$P108|$( [ "$(git -C "$REPO" rev-parse "$P108^{commit}" 2>/dev/null)" = "$P108F" ] && echo full)|$( [ "$P108F|$B108F" = "$P108F_EARLY|$B108F_EARLY" ] && echo early)|$B108|$( [ "$B108F" = "$P107F" ] && echo base107)|$BV108|$( [ "$(git -C "$REPO" rev-parse "$P108F^" 2>/dev/null)" = "$B108F" ] && echo on107)|$V108|$MW_AFTER108,$MW_RB108,$MW_DEP108|$(inst_ver)|$(live)" \
      "copied|texts|$(wc -w <<<"$WD108")|${P108F:0:${#P108}}|full|early|${P107F:0:${#B108}}|base107|$V107|on107|$V108_EARLY|after,rollback,deploy|$V107|$P107" \
  "108-infra a $( [ -n "$MEASURE108" ] && echo "the measuring run's interim build (MEASURE ONLY)" || echo "the committed script") in the clone, byte for byte, its ${#QTK108[@]} registered texts counted there as in its source; the wording scripts as HEAD has them; pinned to $P108 (its full form the clone's), one commit on $B108 — 5.18.107's own pin, read from both scripts — $V108 after $BV108; $(inst_ver) serving (107-9's --redeploy)"

# ── 108-infra b — the run folder, this rehearsal's own folder, its readers and its plants (M8 §2.1, §2.8; R7:235–254,
# 738–806 one release on). Defined here, before the hooks: the H10 hook calls rh108-seed.php, and its control reads the book.
# The helpers run from copies in the sandbox (the store's user reads them there), compared with the checkout's. ──
OUT108="$SB/out108"; mkdir -p "$OUT108"; STATE108="$OUT108/state-$V108.env"; LKF108="$OUT108/lk-key-$V108"
R108="$SB/r108"; mkdir -p "$R108/logs" "$R108/mutants" "$R108/sheets" "$R108/exec" "$R108/scan" "$R108/vault" "$R108/tok" "$R108/ucrm" "$R108/evo" "$R108/case" "$R108/rc" "$R108/kept" "$R108/boot" "$R108/snap" "$R108/a13" "$R108/r18" "$R108/alone"
H108="$SB/rh108"; mkdir -p "$H108/v" "$H108/ref" "$H108/pin"; cp "$H108_DIR/rh108q.py" "$H108_DIR/rh108-seed.php" "$H108/"; chmod 755 "$H108"; chmod 644 "$H108"/rh108*
chown 1000:1000 "$H108/v" "$R108/boot"; chmod 700 "$H108/v"
KEEP108="$R108/kept"; chown 1000:1000 "$KEEP108"; chmod 700 "$KEEP108"   # every plant keeps first here (rh108-seed.php refuses an undo whose keep is not there)
git -C "$REPO" archive "$P108F" "$P" | tar -xf - -C "$H108/pin"; chown -R 1000:1000 "$H108/pin"
pinroot108() { echo "$H108/pin/$P"; }   # the pin's code root (Git's tree, in this rehearsal's folder)
pin092_108() { echo "$(pinroot108)/migrations/092_wa_no_ai.sql"; }   # the pin's own 092 — 771a3c1's too: 5.18.108 adds and changes no migration
PIN092SHA108="$(sha256sum < "$(pin092_108)" 2>/dev/null | cut -c1-64)"; PIN092MD5_108="$(md5sum < "$(pin092_108)" 2>/dev/null | cut -c1-32)"
LOGW108() { printf '2>&1 | ( umask 077; exec tee %s/%s-%s.log )' "$OUT108" "$1" "$DATE_TS98"; }   # the script's LOGW (inf108.logw), as it prints it under FAKE_TODAY
EXP_AFTER108="cd $REPO && bash $F108 --after-only $(LOGW108 after)"          # AFTER_CMD (inf108.aftercmd)
EXP_ROLLBACK108="cd $REPO && bash $F108 --rollback $(LOGW108 rollback)"      # ROLLBACK_CMD (inf108.rbcmd)
EXP_REDEPLOY108="cd $REPO && bash $F108 --redeploy $(LOGW108 redeploy)"      # REDEPLOY_CMD (inf108.rdcmd)
q108() { python3 -I "$H108/rh108q.py" "$@"; }        # this rehearsal's own readers (rh108q.py)
kv108() { q105 kv "$1" "$2"; }                        # one key=value field of a line, by the chain's reader
# 108's readers of the live book, its log and the stand-in uCRM (rh108q.py, read-only: mode=ro, query_only; R7:791–800's
# shape). The book is checkpointed first, so a reader sees what the WAL holds. A reader that fails prints one line: its
# own unread:<Error> (exit 3), else unread.
ledger108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 ledger "$DATA/plugin.sqlite3" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }    # mig092=N wa_no_ai=table|renamed|none
ledgerx108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 ledgerx "$DATA/plugin.sqlite3" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }  # … rows= obj092= last= (design §B.3)
log108() { q108 log092 "$DATA/migration.log" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }                                                               # migration.log, per line
bookdig108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 bookdig "$DATA/plugin.sqlite3" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }  # the book's logical digest
ms108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 sched "$DATA/plugin.sqlite3" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }   # budget= entries= (master's own record)
evst108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 evstat "$DATA/plugin.sqlite3" "$@" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }   # evst108 ID… — <id>:<status>:<attempts>
logsha108() { sha256sum < "$DATA/migration.log" 2>/dev/null | cut -c1-16; }
uplans108() { q108 plans108 "${1:-$U99/state.json}" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }   # uplans108 [JSON] — the stand-in's plans by SA's own rule: ids and counts only
ureq108() { q108 planreq108 "$R108/ucrm/run-$1.req" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }    # ureq108 TAG — a run's service-plans requests, in order (design §B.12's N)
blk108() { q108 blocks108 "$@" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }                       # blk108 FILE… — the one-block rule over kept outputs (map-cases 9h)
kept108() { find "$KEEP108" -mindepth 1 2>/dev/null | wc -l | tr -d ' '; }   # what is still kept: 0 once every plant is undone (108-10f)
printed108() { grep -F -- "$2" <<<"$1" | grep -E '^      ' | head -1 | sed -E 's/^ {6}//'; }   # printed108 OUTPUT FRAGMENT — the first command line the script printed (six spaces) holding FRAGMENT
jv108() { python3 -I -c 'import json, sys
try:
    d = json.load(open(sys.argv[1], encoding="utf-8"))
except Exception:
    print("unread"); sys.exit(0)
print(json.dumps(d[sys.argv[2]]) if isinstance(d, dict) and sys.argv[2] in d else "absent")' "$DATA/kyc_config.json" "$1"; }   # jv108 KEY — k's value (kyc_config.json), as JSON, or absent
js108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; python3 -I -c 'import json, sqlite3, sys
try:
    c = sqlite3.connect("file:%s?mode=ro" % sys.argv[1], uri=True, timeout=15); c.execute("PRAGMA query_only = ON")
    r = c.execute("SELECT data FROM kyc_config WHERE id = 0").fetchone()
    d = json.loads(r[0]) if r else {}
except Exception:
    print("unread"); sys.exit(0)
print(json.dumps(d[sys.argv[2]]) if isinstance(d, dict) and sys.argv[2] in d else "absent")' "$DATA/plugin.sqlite3" "$1"; }   # js108 KEY — the store row's value (s: kyc_config, id 0), as JSON, or absent
# 108's own numbers (+2567001080NN; M8 §2.7, design §A) and its mark: set here, before the first plant; proved free at 108-infra j
PR108='+2567001080'
RX108='(^|[^0-9])(\+?256|0)?7001080[0-9]{2}([^0-9]|$)|0700 108 0[0-9]{2}'; RXC108='(^|[^0-9])(\+?256|0)?7001060[0-9]{2}([^0-9]|$)'   # the control: 106's range, literal in 106's rehearsal (M8 §2.7)
ph108() { case "${1:-}" in [0-9][0-9]) printf '%s%s\n' "$PR108" "$1" ;; *) echo "ph108:${1:-}" >> "$SB/anchor-missing"; return 1 ;; esac; }   # ph108 NN
seed108() {   # seed108 CODE-ROOT OPS-JSON — rh108-seed.php over the live data folder, as the store's user, under the clock, RH108_RANGE
              # given to that run alone (design §B.7); one line of JSON, or none(<why>)
  local o v="$H108/v/seed-vault.json"
  rm -f "$v"; [ ! -f "$VAULT" ] || { cp "$VAULT" "$v"; chown 1000:1000 "$v"; chmod 600 "$v"; }
  [ -f "$v" ] || { printf '{}\n' > "$v"; chown 1000:1000 "$v"; chmod 600 "$v"; }
  o="$(cd "$H108/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env DN_VAULT_FILE="$v" RH108_RANGE="${PR108#+}" LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" \
        http_proxy= https_proxy= HTTP_PROXY= HTTPS_PROXY= NO_PROXY='*' "$PHPBIN" -d log_errors=0 "$H108/rh108-seed.php" "$1" "$DATA" "$2" 2>"$H108/v/seed.err")"
  rm -f "$v"
  case "$o" in '{'*) printf '%s' "$o" ;; *) echo "none($(head -c 160 "$H108/v/seed.err" | tr -c 'A-Za-z0-9 :._(),-' '_'))" ;; esac
}
sd108() { python3 -I -c 'import json,sys; d=json.loads(sys.argv[1]); print(d.get(sys.argv[2], ""))' "$1" "$2" 2>/dev/null; }   # sd108 JSON KEY — one field of a seed's answer
seedk108() { seed108 "$1" "[{\"op\":\"$2\",\"keep\":\"$KEEP108\",\"tag\":\"$3\"${4:+,$4}}]"; }   # seedk108 ROOT OP TAG [JSON-FIELDS] — one op with this rehearsal's keep folder and TAG
# The pin's ladder, read by the RELEASE's own code from Git (R7:245–254): lib/SalesFollowupLadder.php is not in 771a3c1 →
# ba8f787's delta (M8 §2.1), so allKeys(), settingKeys() and the step map read as 5.18.107's — read, never assumed. The
# script's own LK reading reads beyond them the keys of its $X list — K's and Q's switches and texts, Part QF's two
# switches, its three YES settings and the two fact texts (QD12) — and NS-G1 judges $NS and reports $NSF (QD10): the three
# lists read here from the script's own lines (each the start of exactly one line, its names its quoted words), so that
# digest108 — "every ladder key as before" — reads what the script's LK-AO, LK-RB0 and LK-RB1 read, never the ladder's
# lists alone. Its control: a copy of k with one key of the $X list alone changed moves digest108 and leaves the ladder's
# own reading as it was.
git -C "$REPO" archive "$P108F" "$P/lib" "$P/tools" | tar -xf - -C "$H108/ref"; chown -R 1000:1000 "$H108/ref"
LAD108="$(ref105 ladder "$H108/ref/$P")"
ALLCSV108="$(jf105 "$LAD108" all)"; SETCSV108="$(jf105 "$LAD108" settings)"; STEPMAP108="$(jf105 "$LAD108" stepmap)"
XL108="$(python3 -I - "$DEPLOY108" "$(qtv108 inf108.xlist)" "$(qtv108 inf108.nslist)" "$(qtv108 inf108.nsflist)" <<'PY' 2>/dev/null
import re, sys
lines = open(sys.argv[1], encoding='utf-8').read().split('\n')
out = []
for start in sys.argv[2:5]:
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
XCSV108="$(cut -d'|' -f1 <<<"$XL108")"; NSCSV108="$(cut -s -d'|' -f2 <<<"$XL108")"; NSFCSV108="$(cut -s -d'|' -f3 <<<"$XL108")"
csvl108() { tr ',' '\n' <<<"$1" | grep . | sort -u; }   # csvl108 CSV — one name a line, sorted, once each
SETX108="$SETCSV108$(comm -23 <(csvl108 "$XCSV108") <(csvl108 "$ALLCSV108,$SETCSV108") | sed 's/^/,/' | tr -d '\n')"   # the ladder's settings, then the $X list's other names
lkl108() { q105 lk "$DATA/plugin.sqlite3" "$1" "$PD/data/config.json" "$DATA/config.json" "$ALLCSV108" "$2" "$STEPMAP108"; }   # lkl108 KYC SETCSV — lk105's whole line: its counts, unread= and digest= (review 4, S-4)
dg108() { kv105 "$(lkl108 "$1" "$2")" digest; }   # dg108 KYC SETCSV — lk105's digest
digest108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; dg108 "$DATA/kyc_config.json" "$SETX108"; }   # digest108 — every ladder key and every key of the script's $X list, in the four places
dgr108() {   # dgr108 — digest108's reading and what makes it a reading (review 4, S-4): DIGEST:UNREAD:CONTROL from ONE lk reading.
             # lk drops a place it cannot read out of the digest and names it only in unread=, so two equal digests say "kept"
             # only where each is 16 characters and unread is - (an absent file is a reading; an undecodable one is not); the
             # CONTROL, the same reading with an undecodable stand-in for kyc_config.json (0600 in the sandbox's v/, removed at
             # once), must name k
  local l f c; sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; l="$(lkl108 "$DATA/kyc_config.json" "$SETX108")"
  f="$H108/v/dgr-ctl.json"; ( umask 077; printf 'RH108 not json {' > "$f" ); c="$(kv105 "$(lkl108 "$f" "$SETX108")" unread)"; rm -f "$f"; [ -e "$f" ] && c="$c+left"   # its removal read (review 5, D-2)
  echo "$(kv105 "$l" digest):$(kv105 "$l" unread):$c"
}
DGK108="$(comm -23 <(csvl108 "$XCSV108") <(csvl108 "$ALLCSV108,$SETCSV108") | head -1)"; DGF108="$H108/v/digest-ctl.json"
python3 -I - "$DATA/kyc_config.json" "$DGK108" "$DGF108" <<'PY' 2>/dev/null
import json, os, sys
src, key, dst = sys.argv[1:4]
d = json.load(open(src, encoding='utf-8')) if os.path.exists(src) else {}
assert isinstance(d, dict) and key
d[key] = 'RH108SECRET-digest-control-' + ('y' if d.get(key) == 'RH108SECRET-digest-control-x' else 'x')
fd = os.open(dst, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600); os.write(fd, json.dumps(d).encode()); os.close(fd)
PY
sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
DGC108="$(a="$(dg108 "$DATA/kyc_config.json" "$SETX108")"; b="$(dg108 "$DGF108" "$SETX108")"; c="$(dg108 "$DATA/kyc_config.json" "$SETCSV108")"; e="$(dg108 "$DGF108" "$SETCSV108")"
           if [ "${#a}" = 16 ] && [ "$a" != "$b" ] && [ "$c" = "$e" ]; then echo caught; else echo "missed:${#a}"; fi)"; rm -f "$DGF108"
check "$( [ -n "$ALLCSV108" ] && [ -n "$SETCSV108" ] && echo read)|$( [ "$ALLCSV108" = "$ALLCSV107" ] && echo all107)|$( [ "$SETCSV108" = "$SETCSV107" ] && echo set107)|$( [ "$STEPMAP108" = "$STEPMAP107" ] && echo steps107)|$(git -C "$REPO" diff --quiet "$B108F" "$P108F" -- "$P/lib/SalesFollowupLadder.php" && echo same || echo changed)|$( [ -n "$XCSV108" ] && [ -n "$NSCSV108" ] && [ -n "$NSFCSV108" ] && echo xread)|$(comm -23 <(csvl108 "$NSCSV108") <(csvl108 "$XCSV108") | grep -c .)|$(comm -23 <(csvl108 "$NSFCSV108") <(csvl108 "$XCSV108,$SETCSV108") | grep -c .)|$( [ -n "$DGK108" ] && echo wider)|$DGC108|$(cmp -s "$H108_DIR/rh108q.py" "$H108/rh108q.py" && cmp -s "$H108_DIR/rh108-seed.php" "$H108/rh108-seed.php" && echo helpers)|$( [ "${#PIN092SHA108}" = 64 ] && echo pin)" \
      "read|all107|set107|steps107|same|xread|0|0|wider|caught|helpers|pin" \
  "108-infra b the pin's ladder read by its own code from Git, its keys, settings and steps 5.18.107's (SalesFollowupLadder.php not in the delta); the script's \$X list ($(csvl108 "$XCSV108" | grep -c .) keys) read from its one line, holding both of NS-G1's switches, NS-G1's reported three among it or the ladder's settings; digest108 reads them too — a key of the \$X list alone changed in a copy of k moves it and not the ladder's own reading; the helpers and the pin's tree in the sandbox"

# ── 108-infra c — the script's lists are Git's delta (R7:255–259; M8 §2.1): EXPECTED_ADDED and EXPECTED_CHANGED against
# 771a3c1 → ba8f787, each count from Git, never typed; COPY_MARK one of the files the release changes. ──
CM108="$(sv108 "" COPY_MARK)"
ADDED108="$(sed -n 's/^EXPECTED_ADDED="\(.*\)"$/\1/p' "$DEPLOY108")"; NA108=$(wc -w <<<"$ADDED108")
CHANGED108="$(sed -n 's/^EXPECTED_CHANGED="\(.*\)"$/\1/p' "$DEPLOY108")"; NC108=$(wc -w <<<"$CHANGED108")
GA108="$(git -C "$REPO" diff --name-only --diff-filter=A "$B108F" "$P108F" -- "$P" | grep -c .)"; GM108="$(git -C "$REPO" diff --name-only --diff-filter=M "$B108F" "$P108F" -- "$P" | grep -c .)"
check "$NA108|$NC108|$(git -C "$REPO" diff --name-only --diff-filter=DR "$B108F" "$P108F" -- "$P" | grep -c .)|$(tr ' ' '\n' <<<"$CHANGED108" | grep -cxF -- "$CM108")|$(git -C "$REPO" diff --name-only "$B108F" "$P108F" -- "$P/$CM108" | grep -c .)" \
      "$GA108|$GM108|0|1|1" \
  "108-infra c the script's lists are Git's delta: $NA108 added, $NC108 changed, none deleted or renamed; COPY_MARK ($CM108) one of the files the release changes"
left108() { local f n=0; for f in $ADDED108; do [ -e "$PD/$f" ] && n=$((n+1)); done; echo "$n"; }   # 5.18.108's added files on disk
installed108() {   # installed108 COMMIT — the files $BV108 → $V108 adds or changes outside tests/ that are NOT installed as COMMIT has them
                   # (computed from Git over --diff-filter=AM, never typed; a file COMMIT lacks is not judged — R7:270–279)
  local f rel bad=0
  for f in $(git -C "$REPO" diff --name-only --diff-filter=AM "$B108F" "$P108F" -- "$P" | grep -v "^$P/tests/"); do
    rel="${f#$P/}"
    if git -C "$REPO" cat-file -e "$1:$f" 2>/dev/null; then
      [ "$(git -C "$REPO" show "$1:$f" | sha256sum | cut -c1-64)" = "$(sha256sum "$PD/$rel" 2>/dev/null | cut -c1-64)" ] || bad=$((bad+1))
    fi
  done
  echo "$bad"
}

# ── 108-infra d — the --after-only's step pairs, read from the script as R7:281 read 5.18.107's (onst104's reader), none of
# 5.18.107's lost; steps 1–6 on as production runs them (L2ON108, M8 §2.1). ──
ONP108="QF-ON0:ack QF-ON3:ledger $(grep -oE 'qf_on_one "\$(sub|1)" [A-Z]+-ON[0-9] [a-z-]+ ' "$DEPLOY108" | awk '{print $3 ":" $4}' | grep -v '^QF-ON0:' | sort -u | paste -sd' ' -) $(for p108 in $(sv108 "" VN_STEPS); do printf '%s:%s ' "${p108##*:}" "${p108%%:*}"; done)$(grep -qF -- "$(qtv108 inf108.acon1)" "$DEPLOY108" && echo AC-ON1:agent-cc)"
check "$( [ "$(wc -w <<<"$ONP108")" -ge "$(wc -w <<<"$ONP107")" ] && echo some)|$(for p108 in $ONP107; do grep -qwF -- "$p108" <<<"$ONP108" || echo "lost:$p108"; done | paste -sd, -)" "some|" \
  "108-infra d the --after-only's step pairs read from the script ($(wc -w <<<"$ONP108") pairs): every one of 5.18.107's kept"
onall108() { local p; for p in $ONP108; do printf '%s=%s ' "$p" "$(onst104 "$1" "${p%%:*}" "${p#*:}")"; done | sed 's/ $//'; }
expect108() {   # expect108 STEP=STATE… — the line onall108 must read: every pair off but the steps named
  local p s out="" e
  for p in $ONP108; do e=off; for s in "$@"; do case "$s" in *=*) [ "${p#*:}" = "${s%%=*}" ] && e="${s#*=}" ;; esac; done; out="$out $p=$e"; done
  echo "${out# }"
}
L2ON108="$L2ON107"   # steps 1–6 on, the chase in claim mode: production's state (QD31), as 107-9 hands it over

# ── The runs. run108 [--answer WORD] [--hold FILE] [--script FILE] [--env K=V]… OPTION… — run107's form on this release's
# folders (R7:299–339; M8 §2.1): the script's exit status kept ($R108/rc/run-<n>.rc — PASSED 0, FAILED or NO-GO 1, NOT YET 3),
# the run's state before it (backups, state files, LK key, read by quiet108), RH106_TOUCH set (stamp_copy's touch on the
# clock, and the H2 and H10 hooks), GUARD_SECONDS=3, DNB_RECORDS the chain's records (5.18.108 reads PREV_STATE in
# $RECS/dnb-5.18.107, M8 §2.1). Every run keeps A13's four lines and its verdict, and R18's lines, where its output holds
# them (design §B.10: for reading only — no case is re-run; a locks=dropped is a FAIL of its case). ──
keysum108() { if [ -e "$LKF108" ]; then sha256sum < "$LKF108" | cut -c1-16; else echo nokey; fi; }
backups108() { ls -d "$OUT108"/backup-* 2>/dev/null | wc -l | tr -d ' '; }
states108() { ls -1 "$OUT108/state-$V108.env"* "$OUT108"/rollback-state-* 2>/dev/null | wc -l | tr -d ' '; }
run108() {
  local answer="" script="$DEPLOY108" extra=() hold="" n tag o cmd e0 c0
  while :; do case "${1:-}" in --answer) answer="$2"; shift 2 ;; --hold) hold="$2"; shift 2 ;; --script) script="$2"; shift 2 ;; --env) extra+=("$2"); shift 2 ;; *) break ;; esac; done
  : > "$SB/docker.log"; : > "$U99/requests.log"; : > "$U99/limits.log"
  n=$(( $(cat "$SB/runs" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$SB/runs"; tag="$(printf '%03d' "$n")"; echo "$tag" > "$R108/rc/last"
  printf '%s|%s|%s\n' "$(backups108)" "$(states108)" "$(keysum108)" > "$R108/rc/run-$tag.pre"
  date -u +%s > "$R108/rc/run-$tag.t0"
  vt_host > "$R108/vault/run-$tag.before"; : > "$R108/exec/run-$tag.rec"; : > "$R108/scan/run-$tag.hits"; : > "$R108/tok/run-$tag.tok"; e0="$(evo_calls)"; c0="$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)"
  cmd="$(printf '%q ' env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT108" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 DN_DATA_DIR="$DATA" \
         DNB_SALES_LOG_DIR="$SALES104" DNB_REPORT_DIR="$REPORT104" RH106_TOUCH=1 \
         FAKE_EXEC_LOG="$R108/exec/run-$tag.rec" FAKE_TMP_SCAN="$SCAN96" FAKE_TMP_HITS="$R108/scan/run-$tag.hits" FAKE_TOK_HITS="$R108/tok/run-$tag.tok" \
         ${extra[@]+"${extra[@]}"} bash "$script" --plugin-base "$PLUGIN_BASE" "$@")"
  if [ -n "$hold" ]; then
    o="$( { i=0; while [ ! -e "$hold" ] && [ "$i" -lt 6000 ]; do sleep 0.05; i=$((i+1)); done; [ -e "$hold" ] || echo "run108-hold:$tag" >> "$R104/wait104.fail"; printf '%s\n' "$answer"; } \
          | SHELL=/bin/bash script -qec "$cmd" /dev/null 2>&1 | tee "${R108_STREAM:-/dev/null}" | tr -d '\r'; echo "${PIPESTATUS[1]}" > "$R108/rc/run-$tag.rc")"
  else o="$(printf '%s\n' "$answer" | SHELL=/bin/bash script -qec "$cmd" /dev/null 2>&1 | tee "${R108_STREAM:-/dev/null}" | tr -d '\r'; echo "${PIPESTATUS[1]}" > "$R108/rc/run-$tag.rc")"; fi
  date -u +%s > "$R108/rc/run-$tag.t1"
  echo "$(( $(evo_calls) - e0 )) $( [ "$(n103 "$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)")" -gt "$(n103 "$c0")" ] && echo cron || echo nocron)" > "$R108/evo/run-$tag.n"
  vt_host > "$R108/vault/run-$tag.after"; cp "$U99/requests.log" "$R108/ucrm/run-$tag.req"; cp "$U99/limits.log" "$R108/ucrm/run-$tag.lim"
  case "$o" in *"$(qtv108 inf108.unkopt)"*) echo "run108-$n" >> "$SB/bad-runs" ;; esac
  if [ -n "${R108_MUTANT_OUT:-}" ]; then printf '%s\n' "$o" > "$R108/mutants/run-$tag.txt"; else printf '%s\n' "$o" > "$R108/run-$tag.txt"; fi
  a13keep108 "run-$tag" "$o" >/dev/null; r18keep108 "run-$tag" "$o" >/dev/null
  [ -z "${REHEARSE_KEEP:-}" ] || printf '%s\n' "$o" > "$REHEARSE_KEEP/run108-$tag-${answer:-none}-$(basename "$script" .sh)$(printf '%s' "$*" | tr -c 'A-Za-z0-9-' '_').txt"
  printf '%s' "$o"
}
run108c() { run108 --env "LD_PRELOAD=$CLKPRE104" --env "RH104_CLOCK_FILE=$CLKF104" "$@"; }   # under the rehearsal's clock
run_line108c() {   # run_line108c WORD LINE — a command line exactly as a summary printed it, under the clock, WORD typed; its exit status kept as run108's
  local n tag o cmd e0 c0
  : > "$SB/docker.log"; : > "$U99/requests.log"; : > "$U99/limits.log"
  n=$(( $(cat "$SB/runs" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$SB/runs"; tag="$(printf '%03d' "$n")"; echo "$tag" > "$R108/rc/last"
  printf '%s|%s|%s\n' "$(backups108)" "$(states108)" "$(keysum108)" > "$R108/rc/run-$tag.pre"
  date -u +%s > "$R108/rc/run-$tag.t0"
  vt_host > "$R108/vault/run-$tag.before"; : > "$R108/exec/run-$tag.rec"; : > "$R108/scan/run-$tag.hits"; : > "$R108/tok/run-$tag.tok"; e0="$(evo_calls)"; c0="$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)"
  cmd="$(printf '%q ' env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT108" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 DN_DATA_DIR="$DATA" PLUGIN_BASE="$PLUGIN_BASE" \
         DNB_SALES_LOG_DIR="$SALES104" DNB_REPORT_DIR="$REPORT104" LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" RH106_TOUCH=1 \
         FAKE_EXEC_LOG="$R108/exec/run-$tag.rec" FAKE_TMP_SCAN="$SCAN96" FAKE_TMP_HITS="$R108/scan/run-$tag.hits" FAKE_TOK_HITS="$R108/tok/run-$tag.tok" bash -c "$2")"
  o="$(printf '%s\n' "$1" | SHELL=/bin/bash script -qec "$cmd" /dev/null 2>&1 | tr -d '\r'; echo "${PIPESTATUS[1]}" > "$R108/rc/run-$tag.rc")"
  date -u +%s > "$R108/rc/run-$tag.t1"
  echo "$(( $(evo_calls) - e0 )) $( [ "$(n103 "$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)")" -gt "$(n103 "$c0")" ] && echo cron || echo nocron)" > "$R108/evo/run-$tag.n"
  vt_host > "$R108/vault/run-$tag.after"; cp "$U99/requests.log" "$R108/ucrm/run-$tag.req"; cp "$U99/limits.log" "$R108/ucrm/run-$tag.lim"
  case "$o" in *"$(qtv108 inf108.unkopt)"*) echo "run108-$n" >> "$SB/bad-runs" ;; esac
  printf '%s\n' "$o" > "$R108/run-$tag.txt"
  a13keep108 "run-$tag" "$o" >/dev/null; r18keep108 "run-$tag" "$o" >/dev/null
  printf '%s' "$o"
}
last108() { cat "$R108/rc/last" 2>/dev/null || echo none; }                    # the tag of the latest run108 / run_line108c
rc108() { cat "$R108/rc/run-$(last108).rc" 2>/dev/null || echo none; }         # its exit status
secs108() { local t="$(last108)"; echo $(( $(cat "$R108/rc/run-$t.t1" 2>/dev/null || echo 0) - $(cat "$R108/rc/run-$t.t0" 2>/dev/null || echo 0) )); }   # its real duration
fresh108() {   # the run folder as a new run finds it: the state files, the key files and the row digests kept; every log and sheet moved aside
  find "$OUT108" -mindepth 1 -maxdepth 1 -name '*.log' -exec mv -t "$R108/logs/" {} + 2>/dev/null
  find "$OUT108" -mindepth 1 -maxdepth 1 -name 'cash-*.txt' -exec mv -t "$R108/sheets/" {} + 2>/dev/null
  find "$OUT108" -mindepth 1 -maxdepth 1 ! -name "state-$V108.env*" ! -name 'rollback-state-*' ! -name 'ql-key-*' ! -name 'cih-rows-*' ! -name "lk-key-$V108" -exec rm -rf {} +; base_log; }
tidy108() {   # tidy108 CASE — a deploy's backup, state files and LK key moved into the case's own folder, so the next deploy is a first deploy again
  local d="$R108/case/$(tag106 "$1")"; mkdir -p "$d"
  find "$OUT108" -mindepth 1 -maxdepth 1 \( -name 'backup-*' -o -name "state-$V108.env*" -o -name 'rollback-state-*' -o -name "lk-key-$V108" -o -name 'cih-rows-*' \) -exec mv -t "$d/" {} + 2>/dev/null; :
}
went108() { echo "$(has "$1" "$(qtv108 inf108.goev)")$(has "$1" "$(qtv108 inf108.typedeploy)")"; }   # the run reached the question
quiet108() {   # quiet108 — what the latest run changed: LIVE|backups added|state files added|samekey or keymoved|the data's digest
  local p; p="$(cat "$R108/rc/run-$(last108).pre" 2>/dev/null)"
  echo "$(live)|$(( $(backups108) - $(n103 "$(cut -d'|' -f1 <<<"$p")") ))|$(( $(states108) - $(n103 "$(cut -d'|' -f2 <<<"$p")") ))|$( [ -n "$p" ] && [ "$(keysum108)" = "$(cut -d'|' -f3 <<<"$p")" ] && echo samekey || echo keymoved)|$(data94)"
}
nogo108() {   # nogo108 LABEL EXPECTED-TEXT OUTPUT DATA-DIGEST LIVE — refused with that text ("$(qtv108 KEY)"), "Nothing was changed", exit 1, never the question; nothing changed
  check "$(has "$3" "$2")$(has "$3" "$(qtv108 inf108.nochg)")$(went108 "$3")|$(rc108)|$(quiet108)" "yesyesnono|1|$5|0|0|samekey|$4" "$1"
}
checkgo108() { echo "$(has "$1" "  $V108$(qtv108 inf108.checkgo)")$(went108 "$1")$(fails "$1")|$(cut -d'|' -f2-4 <<<"$(quiet108)")|$(rc108)"; }   # GO: yesnono0|0|0|samekey|0
sget108() { sed -n "s/^$2=//p" "$1" 2>/dev/null | tail -1; }                   # sget108 FILE KEY — the last value a state file records for KEY
verd108() {   # verd108 OUTPUT — the run's verdict line as read (a deploy, a redeploy, a rollback or an --after-only): PASSED, FAILED:<n>, NOTYET, or none
  local m n v="${V108//./\\.}"
  for m in "$MW_DEP108" "$MW_RB108" "$MW_AFTER108"; do grep -qxF -- "  $V108 ($m$(qtv108 inf108.passed)" <<<"$1" && { echo PASSED; return 0; }; done
  n="$(grep -oE "^  $v \(($MW_DEP108|$MW_RB108|$MW_AFTER108)\): [0-9]+$(qtv108 inf108.failedw)" <<<"$1" | head -1 | grep -oE "[0-9]+$(qtv108 inf108.failedw)\$" | grep -oE '^[0-9]+')"
  if [ -n "$n" ]; then echo "FAILED:$n"
  elif grep -qF -- "  $V108$(qtv108 inf108.notyet)" <<<"$1"; then echo NOTYET
  else echo none; fi
}
dep108() { fresh108; DEP108="$(run108c --answer DEPLOY)"; DEPT108="$(last108)"; DEPRC108="$(rc108)"; }   # dep108 — a plain deploy under the clock, DEPLOY typed (S1 when PASSED)
dfail108() { [ "$(n103 "$(fails "$1")")" -gt 0 ] && echo some || echo none; }   # dfail108 OUTPUT — some FAIL line, or none
aft108() {   # aft108 LABEL VERDICT [STEP=STATE…] — 5.18.108's --after-only under the clock (R7:361–377 one release on): PASSED (exit 0,
             # no FAIL), NOTYET (exit 3, no FAIL, the NOT YET line, no PASSED) or FAILED (exit 1, a FAIL); each pair as named, the
             # rest OFF; Evolution not called. The caller runs master106 first unless its case is "before any pass". AFT108 its
             # output, AFTT108 its tag, AFTRC108 its exit status — call directly
  local lab="$1" want="$2" e0 f p y x got exp; shift 2; idle104; e0="$(evo_calls)"
  fresh108; AFT108="$(run108c --after-only)"; AFTT108="$(last108)"; AFTRC108="$(rc108)"
  f="$(fails "$AFT108")"; p="$(has "$AFT108" "  $V108 ($MW_AFTER108$(qtv108 inf108.passed)")"; y="$(has "$AFT108" "  $V108$(qtv108 inf108.notyet)")"
  x="$(grep -E "^  ${V108//./\\.} \($MW_AFTER108\): [0-9]+$(qtv108 inf108.failedw)" <<<"$AFT108" | grep -c .)"
  case "$want" in
    PASSED) got="$f|$p$y$x|$AFTRC108"; exp="0|yesno0|0" ;;
    NOTYET) got="$f|$p$y$x|$AFTRC108"; exp="0|noyes0|3" ;;
    FAILED) got="$( [ "$(n103 "$f")" -gt 0 ] && echo some || echo none)|$p$y$x|$AFTRC108"; exp="some|nono1|1" ;;
    *) got="verdict:$want"; exp="PASSED|NOTYET|FAILED" ;;
  esac
  check "$got|$(q105 stcmp "$(onall108 "$AFT108")" "$(expect108 "$@")")|$(( $(evo_calls) - e0 ))" "$exp|same|0" \
    "$lab $V108's --after-only under the clock ($(kday104 "$(fnow104)")): $want (exit status $AFTRC108) — each pair as the step stands$( [ $# -gt 0 ] && echo " ($*)"), the rest OFF — Evolution not called"
}
rbcopy108() { grep -l '^RB_COPY_AT=[0-9]' "$OUT108"/rollback-state-*.env 2>/dev/null | wc -l | tr -d ' '; }   # rollback records holding a copy time (a declined rollback's has none)
rbset108() { ls -1 "$OUT108"/rollback-state-*.env 2>/dev/null | wc -l | tr -d ' '; }                         # rollback records, any
rbx108() {   # rbx108 LABEL — back to 5.18.107 after a deploy of 5.18.108: ROLLBACK typed, under the clock (R7:378–391 one release on; M8
             # §2.2): PASSED, exit 0, $B108 serving, every file 5.18.108 changes $BV108's again, every ladder key and every key of the
             # script's $X list as before it (dgr108 at both ends: digest108's reading, 16 characters, no place unread, and its
             # control — review 4, S-4); rb_pre108 read before the question, LK-RB1 every key as before it; then
             # qcheck106. No wait is judged here (review 1, P123-2): RB107's drain text is registered at count 0, so its absence
             # from the output measures nothing; 8j judges the wait by timing stage B from its header (rb8.bhdr) to the ROLLBACK
             # question in the run's own stream (rbpret108, part 7) — under 125 s; the typed-less-declined difference (SECJ108)
             # is recorded only (review 3, F78-2).
             # RBX108_OUT its output, RBX108_T its tag, RBX108_REC the record it wrote (or none) — call it directly, from a state
             # whose rollback PASSES (rb_pre108's other readings are the cases')
  local o k0 k1 d0 d1 r0
  k0="$(dgr108)"; r0="$(ls -1 "$OUT108"/rollback-state-*.env 2>/dev/null)"
  fresh108; o="$(run108c --answer ROLLBACK --rollback)"; RBX108_OUT="$o"; RBX108_T="$(last108)"
  RBX108_REC="$(ls -1 "$OUT108"/rollback-state-*.env 2>/dev/null | grep -vxF -f <(printf '%s\n' "$r0") | tail -1)"; RBX108_REC="${RBX108_REC:-none}"
  k1="$(dgr108)"; d0="${k0%%:*}"; d1="${k1%%:*}"
  check "$(fails "$o")$(has "$o" "  $V108 ($MW_RB108$(qtv108 inf108.passed)")|$(rc108)|$(live)|$(installed108 "$B108F")|$( [ "$d1" = "$d0" ] && echo kept)|${#d0}:${k0#*:}|${#d1}:${k1#*:}|$( [ "$RBX108_REC" != none ] && echo record)" \
        "0yes|0|$B108|0|kept|16:-:k|16:-:k|record" "$1 the rollback, ROLLBACK typed, under the clock: PASSED (exit 0) — $B108 serving, every file $V108 changes $BV108's again, every ladder key and every key of the script's LK list as before it (this rehearsal's reading: one lk reading at each end, its digest 16 characters and no place unread — a place lk cannot read drops out of the digest — its control, an undecodable stand-in for kyc_config.json, read unread=k; review 4, S-4), its record written"
  check "$(has "$o" "$(qtv108 inf108.rbhdr)")|$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.lkrb1ok)")" "yes|yes" \
    "$1' rb_pre108 read the ladder and Part QF before ROLLBACK; LK-RB1 every ladder key, in every place, as before it"
  qcheck106 "$1''"
}
rbno108() {   # rbno108 [ANSWER] [--env K=V] — a --rollback under the clock answered ANSWER (no by default): not confirmed, nothing changed;
              # RBNO108 its output; asserted by the caller with rbq108 (R7:1393 one release on)
  local a=no; [ "${1:-}" = "" ] || { case "$1" in --*) ;; *) a="$1"; shift ;; esac; }
  D94R_108="$(data94)"; RBC0_108="$(rbcopy108)"; RKS0_108="$(keysum108)"; RST0_108="$(sha256sum < "$STATE108" 2>/dev/null | cut -c1-16)"
  fresh108; RBNO108="$(run108c --answer "$a" "$@" --rollback)"
}
rbq108() {   # rbq108 LABEL — the latest rbno108 not confirmed, nothing changed: $P108 serving, the data folder's digest as before, no record with a copy time
  check "$(has "$RBNO108" "$(qtv108 inf108.stopp)$(qtv108 inf108.notconfw)")$(has "$RBNO108" "$(qtv108 inf108.nochg)")|$(rc108)|$(live)|$(data94)|$(rbcopy108)|$(keysum108)|$(sha256sum < "$STATE108" 2>/dev/null | cut -c1-16)" \
        "yesyes|1|$P108|$D94R_108|$RBC0_108|$RKS0_108|$RST0_108" "$1 not confirmed: 'Nothing was changed', exit 1, $P108 serving, the data folder's digest as before, the LK key file and the deploy's state file unchanged, no new rollback record with a copy time"
}
# The held runs (R7:392–409; M8 §2.3): the script waits at a question (or a line) while an ACTION runs — every key a registered
# text. csb1run108 holds at "Type DEPLOY" and records the ACTION's own exit status (NS-B1's plants are fixture writers there:
# 5.18.107's set_config refuses both of Part QF's switches as unmanaged); rbhold108 at "Type ROLLBACK"; pollrun108 at ME-CA1's
# poll line, in --after-only, acting 1 s after it and never acting when the line does not come.
hold108() {   # hold108 LABEL KEY ANSWER [--script S] [--opt OPTION] -- ACTION… — the shared shape; HOLDOUT108 the output, HOLDRC108 ACTION's exit status, HOLDSAW108 yes|no
  local lab="$1" key="$2" ans="$3" scr="$DEPLOY108" opt="" st hf op t; shift 3
  while :; do case "${1:-}" in --script) scr="$2"; shift 2 ;; --opt) opt="$2"; shift 2 ;; --) shift; break ;; *) break ;; esac; done
  t="$(tag106 "$lab")"; st="$R108/logs/stream-$t.txt"; hf="$R108/logs/hold-$t"; rm -f "$hf" "$R108/logs/act-$t.rc" "$R108/logs/saw-$t"; : > "$st"
  ( i=0; while ! grep -qF -- "$key" "$st" 2>/dev/null && [ "$i" -lt 6000 ]; do sleep 0.05; i=$((i+1)); done
    if grep -qF -- "$key" "$st" 2>/dev/null; then : > "$R108/logs/saw-$t"; [ "$key" != "$(qtv108 inf108.mewait)" ] || sleep 1
      "$@" > "$R108/logs/act-$t.txt" 2>&1; echo "$?" > "$R108/logs/act-$t.rc"
    else echo "hold108:$lab:noline" >> "$R104/wait104.fail"; echo noline > "$R108/logs/act-$t.rc"; fi
    : > "$hf" ) & op=$!
  fresh108
  if [ -n "$opt" ]; then HOLDOUT108="$(R108_STREAM="$st" run108c --answer "$ans" --hold "$hf" --script "$scr" "$opt")"
  else HOLDOUT108="$(R108_STREAM="$st" run108c --answer "$ans" --hold "$hf" --script "$scr")"; fi
  wait "$op" 2>/dev/null
  HOLDRC108="$(cat "$R108/logs/act-$t.rc" 2>/dev/null)"; HOLDSAW108="$( [ -e "$R108/logs/saw-$t" ] && echo yes || echo no)"
}
csb1run108() { local lab="$1" scr="$2"; shift 2; [ "${1:-}" = -- ] && shift; hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY --script "$scr" -- "$@"; }       # csb1run108 LABEL SCRIPT -- ACTION…
rbhold108() { local lab="$1" ans="$2"; shift 2; [ "${1:-}" = -- ] && shift; hold108 "$lab" "$(qtv108 inf108.typerb)" "$ans" --opt --rollback -- "$@"; }     # rbhold108 LABEL ANSWER -- ACTION…
pollrun108() { local lab="$1" scr="$2"; shift 2; [ "${1:-}" = -- ] && shift; hold108 "$lab" "$(qtv108 inf108.mewait)" '' --script "$scr" --opt --after-only -- "$@"; }   # pollrun108 LABEL SCRIPT -- ACTION…
# A13's and R18's lines (design §B.10; M8 §6): every deploy-mode run keeps A13's four "retry job … | locks=" lines and its
# verdict, and every run R18's lines, in $R108/a13/<case> and $R108/r18/<case> — run108 and run_line108c keep them by run
# ("run-<tag>"), a case may keep them again under its own name. FOR READING ONLY: no case is ever re-run, a locks=dropped is
# a FAIL of its case, and the rehearsal runs alone (known limit 6); the kept lines say at once what such a FAIL met.
a13keep108() {   # a13keep108 CASE OUTPUT — prints held (four lines, none dropped, A13 ok), dropped (a locks=dropped among them), stopped (A13's NO-GO), partial, or none (A13 not reached)
  local f l n v w
  l="$(grep -F -A3 -- "$(qtv108 inf108.a13line)" <<<"$2" | head -4)"
  [ -n "$l" ] || { echo none; return 0; }
  n="$(grep -c . <<<"$l")"
  if grep -qF -- "$(qtv108 inf108.okp)$(qtv108 inf108.a13ok)" <<<"$2"; then v=ok; elif grep -qF -- "$(qtv108 inf108.a13no)" <<<"$2"; then v=nogo; else v=none; fi
  if grep -qF -- "$(qtv108 inf108.locksdrop)" <<<"$l"; then w=dropped; elif [ "$n" != 4 ]; then w=partial; elif [ "$v" = ok ]; then w=held; else w=stopped; fi
  f="$R108/a13/$(tag106 "$1")"
  { printf '%s\n' "$l"; echo "verdict=$v"; [ "$v" != nogo ] || grep -F -- "$(qtv108 inf108.a13no)" <<<"$2" | head -1 | cut -c1-400; echo "reading=$w"; } > "$f"
  echo "$w"
}
r18keep108() {   # r18keep108 CASE OUTPUT — R18's ok, FAIL and note lines kept; prints held (its ok on the throwaway layouts, none dropped), dropped, bad, or none
  local f l w
  l="$(grep -F -e "$(qtv108 inf108.okp)$(qtv108 inf108.r18sp)" -e "$(qtv108 inf108.failp)$(qtv108 inf108.r18sp)" -e "$(qtv108 inf108.notep)$(qtv108 inf108.r18sp)" <<<"$2")"
  [ -n "$l" ] || { echo none; return 0; }
  if grep -qF -- "$(qtv108 inf108.locksdrop)" <<<"$l"; then w=dropped
  elif grep -qF -- "$(qtv108 inf108.failp)$(qtv108 inf108.r18sp)" <<<"$l"; then w=bad
  elif grep -qF -- "$(qtv108 inf108.okp)$(qtv108 inf108.r18ok)" <<<"$l"; then w=held
  else w=none; fi
  f="$R108/r18/$(tag106 "$1")"; { printf '%s\n' "$l" | cut -c1-400; echo "reading=$w"; } > "$f"
  echo "$w"
}
a13sum108() { grep -lx 'reading=dropped' "$R108/a13"/* 2>/dev/null | grep -c . | tr -d ' '; }   # how many kept A13 readings met locks=dropped (108-10)
r18sum108() { grep -lx 'reading=dropped' "$R108/r18"/* 2>/dev/null | grep -c . | tr -d ' '; }   # how many kept R18 readings met locks=dropped (108-10)
# dredeploy108 LABEL — a --redeploy after a rollback, DEPLOY typed, under the clock (R7:1753–1762 one release on; M8 §2.2; design
# §F's S1′): PASSED, $P108 serving, every file as the pin has it, its state file's REDEPLOY 1; MG-G1 present and whole (no
# first apply: QD5 retired 5.18.107's "applied by an earlier deploy" note and 092's negative control), MG-CA1 one fresh-copy
# reading, NS-G1 ok on Part QF's two switches with K's, Q's and W.1's reported, NS-B1 ok once DEPLOY is typed, R7 the
# ledger's last row the same, LK-CA2 exact. DRD108 its output, DRDT108 its tag.
dredeploy108() {
  fresh108; DRD108="$(run108c --answer DEPLOY --redeploy)"; DRDT108="$(last108)"
  check "$(verd108 "$DRD108")|$(rc108)|$(went108 "$DRD108")|$(live)|$(installed108 "$P108F")|$(sget108 "$STATE108" REDEPLOY)" \
        "PASSED|0|yesyes|$P108|0|1" "$1 the --redeploy, DEPLOY typed, under the clock: PASSED, $P108 serving, every file installed as the pin has it, its state file's REDEPLOY 1"
  check "$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.mgg1ok)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.mgca1ok)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.nsg1)$(qtv108 inf108.nsok)")|$(has "$DRD108" "$(qtv108 inf108.notep)$(qtv108 inf108.nsg1)$(qtv108 inf108.nsfnote)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.nsb1)$(qtv108 inf108.nsok)$(qtv108 inf108.nsb1tail)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.r7id)$(qtv108 inf108.dbthe)$(qtv108 inf108.r7when)$(qtv108 inf108.dbjok)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.lkca2)$(qtv108 inf108.scunch)$(qtv108 inf108.acrosscopy)")" \
        "yes|yes|yes|yes|yes|yes|yes" \
    "$1' MG-G1 092 present and whole; MG-CA1 whole on one fresh copy; NS-G1 Part QF's two switches off in all four places, K's, Q's and W.1's reported; NS-B1 the same after DEPLOY; R7 the ledger's last row the same; LK-CA2 every _schema_checks row unchanged"
}
# v1run108 LABEL [SCRIPT] [--redeploy] — a deploy (or a --redeploy) whose V1 redirects (M8 §2.2; map-cases 8n): .redirect108
# armed at the DEPLOY hold (csb1run108's shape: before the copy the installed manifest is 5.18.107's, so nothing redirects
# earlier), then V1 FAIL, ROLLING BACK with every switch kept, RB108's LK-RB1 against the deploy's LK-B1, the stop naming
# $B108, exit 1, H9 spent, $B108 serving; then qcheck106. A weakened copy's output kept apart (mutants/). GUARD is not
# reached (M8 §5.2). The not-verified forms (8n′, 8o) arm .rbfail108 as well and are the cases' own (armrb108).
v1run108() {
  local lab="$1" scr="" opt=""; shift
  while [ $# -gt 0 ]; do case "$1" in --redeploy) opt=--redeploy ;; *) scr="$1" ;; esac; shift; done
  if [ -n "$scr" ] && [ -n "$opt" ]; then R108_MUTANT_OUT=1 hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY --script "$scr" --opt "$opt" -- arm108
  elif [ -n "$scr" ]; then R108_MUTANT_OUT=1 hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY --script "$scr" -- arm108
  elif [ -n "$opt" ]; then hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY --opt "$opt" -- arm108
  else hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY -- arm108; fi
  V1RD108="$HOLDOUT108"; V1RDT108="$(last108)"
  check "$HOLDSAW108|$HOLDRC108|$(has "$V1RD108" "$(qtv108 inf108.failp)$(qtv108 inf108.v1fail)")|$(has "$V1RD108" "$(qtv108 inf108.rollhd)$BV108$(qtv108 inf108.rolltail)")|$(has "$V1RD108" "$(qtv108 inf108.okp)$(qtv108 inf108.lkrb1ok)$(qtv108 inf108.lkrb1v1)")|$(has "$V1RD108" "$(qtv108 inf108.stopp)$(qtv108 inf108.v1stop)$B108$(qtv108 inf108.v1stop2)$BV108")|$(rc108)|$(spent99 .redirect108)|$(live)" \
        "yes|0|yes|yes|yes|yes|1|spent|$B108" \
    "$lab V1 through H9 (.redirect108 armed at the DEPLOY hold): the sign-in page redirects once after the copy — V1 FAIL, ROLLING BACK with every switch kept (K, Q and W.1 as found, $BV108's own; Part QF read off stage A to the copy), LK-RB1 against the deploy's LK-B1, the stop naming $B108; exit 1, H9 spent, $B108 serving"
  qcheck106 "$lab q"   # V1's automatic rollback copied (RB_COPY_AT): the --check A14 asks for before any later deploy-mode run
}

# ── 108-infra e — what the chain leaves behind, before 108 touches a stand-in (R7:410–434's shape; M8 §1.2): 107-10f's leftover
# reading is cut with 107-10, so it is made here — no trigger of the chain's or 107's armed (LEFT107), no index lock, no
# weakened copy left — by name, every scripts/.NAME.sh but the quarantine's .qpin.sh (review 4, S-1), and none of 5.18.107's
# script newer than it; each its control a copy planted, counted (1) and removed. LEFT108 is LEFT107's
# reading and 108's own triggers beside it, so it holds every one LEFT107 does (108-10f). The counters of 107's two docker
# hooks are read here: neither fires under 108 (design §B.6), asserted at 108-10 against these. ──
LEFT108() {   # LEFT108 — the chain's, 107's and this release's triggers still armed, comma-joined, or none
  local f out="" l7
  l7="$(LEFT107)"; [ "$l7" = none ] || out=",$l7"
  for f in "$SB/web/.redirect108" "$SB/.rbfail108" "$SB/.rbfail108.seen" "$SB/.dhfail108" "$SB/.sc108touch"; do
    [ -e "$f" ] && out="$out,${f#$SB/}"
  done
  [ -n "${DHB108:-}" ] && [ -e "$DHB108/.rh108-dhfail-blocker" ] && out="$out,dhfail108-blocker"
  echo "${out#,}" | sed 's/^$/none/'
}
WC0_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY107" 2>/dev/null | grep -c .)"
WN0_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"   # review 4, S-1: by name, as wleft108 (part 5) reads them — DEPLOY107's mtime is the 107 chain's last typed checkout (107-9a's --redeploy), so a copy 107-1…107-8 left is older than it and -newer cannot see it
cp "$DEPLOY107" "$REPO/scripts/.zz108ctl.sh"; WC1_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY107" 2>/dev/null | grep -c .)"; WN1_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"; rm -f "$REPO/scripts/.zz108ctl.sh"
check "$(LEFT108)|$WN0_108:$(( WN1_108 - WN0_108 )):$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)|$WC0_108:$WC1_108:$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY107" 2>/dev/null | grep -c .)|$( [ -f "$SB/boot107.fired" ] && [ -f "$SB/rbfail107.fired" ] && echo counters)" "none|0:1:0|0:1:0|counters" \
  "108-infra e nothing the chain armed is left armed (107-10f's reading, cut with 107-10, made here): no trigger, no index lock, no weakened copy left in the clone — by name, every scripts/.NAME.sh but the quarantine's .qpin.sh (wleft108's reading, written here because part 5 defines it; review 4, S-1: DEPLOY107's mtime is the 107 chain's last typed checkout, so a copy 107-1…107-8 left is older than it), and none newer than 5.18.107's script — each its control a copy planted and counted (1), then removed; 107's two docker counters read ($BF0_108 and $RF0_108 line(s)) for 108-10"

# ── 108-infra f — the stand-in web server still on the rehearsal's clock (M8 §1.2: 107-infra f's relaunch, carried; design
# header): one server for the stand-in's port, run with opcache off and the clock's preload, its PHP time and SQLite time
# within 2 s of the clock — the clock days ahead of the wall clock, so "near" is the clock's and never the kernel's. A
# restored shell's server (devres108) is re-spawned with its own environment, so the same reading holds there. ──
WSP108="$(pgrep -f -- "-S 127.0.0.1:$WPORT -t $SB/web" 2>/dev/null)"; WSN108="$(grep -c . <<<"$WSP108")"; WSP108="$(head -n1 <<<"$WSP108")"
C1_108="$(cpr107)"; F1_108="$(fnow104)"; W1_108="$(date -u +%s)"
check "$WSN108|$(tr '\0' '\n' < "/proc/${WSP108:-0}/cmdline" 2>/dev/null | grep -cxF 'opcache.enable=0')|$(tr '\0' '\n' < "/proc/${WSP108:-0}/environ" 2>/dev/null | grep -cxF "LD_PRELOAD=$CLKPRE104")|$(tr '\0' '\n' < "/proc/${WSP108:-0}/environ" 2>/dev/null | grep -cxF "RH104_CLOCK_FILE=$CLKF104")|$(nr106 "${C1_108%% *}" "$F1_108")|$(nr106 "${C1_108##* }" "$F1_108")|$( [ $(( F1_108 - W1_108 )) -ge 3600 ] && echo ahead)|$(pubget page=rh107b_probe)|$(standin_page customer_login)" \
      "1|1|1|1|near|near|ahead|rh107-boot-hooks-ready|200" \
  "108-infra f the stand-in web server carried on the rehearsal's clock: one server, opcache off, the clock's preload and file in its environment; its PHP time and SQLite time within 2 s of the clock, $(( (F1_108 - W1_108) / 86400 )) day(s) ahead of the wall clock; the sign-in page answers 200"

# ── 108-infra g — W.8 carried (R7:486–512's reading, no edit: 107-infra g applied it in either shell): the stand-in docker's
# fixed line once and the old one nowhere, and -u runs with the container's PATH. ──
check "$(grep -cF -- "--clear-groups -- env PATH=$W8P107); fi" "$SB/bin/docker")|$(grep -cF -- "--clear-groups --); fi" "$SB/bin/docker")|$(env PATH="$SB/bin:$PATH" bash "$SB/bin/docker" exec -u 1000:1000 ucrm printenv PATH 2>/dev/null)" \
      "1|0|$W8P107" "108-infra g W.8 carried: the stand-in docker's -u line in its fixed form once, the old form nowhere, and -u runs with the container's PATH"

# ── 108-infra h — the boots and the hooks (design §B.6; M8 §2.3, §2.4). No .boot108: 5.18.108 has no first apply (QD5), and
# 107's .boot107 and .rbfail107 never fire under it (their counters read at 108-infra e, asserted at 108-10). ──
# boot108 LABEL — one boot of the installed store, under the clock: $H107/boot.php is generic (R7:514–520), so this is
# boot107 writing to $R108/boot (M8 §2.3), its own counter on disk (a boot inside $( … ) still numbers its file).
boot108() {
  local o n; n=$(( $(cat "$R108/boot/.n" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$R108/boot/.n"
  o="$(cd "$H108/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" "$PHPBIN" -d log_errors=0 "$H107/boot.php" "$PD" "$DATA" 2>&1)"
  printf '%s\n' "$o" > "$R108/boot/boot108-$n-$(tag106 "$1").out"
  case "$o" in booted) echo booted ;; *) echo "notbooted:$(head -c 80 <<<"$o" | tr -c 'A-Za-z0-9 :._-' '_')" ;; esac
}
# The triggers' own arming (each a file the stand-in spends; LEFT108 lists any left) and the blocker's removal.
arm108() { printf 'x\n' > "$SB/web/.redirect108"; chmod 644 "$SB/web/.redirect108"; }   # arm108 — H9 (no lock half in 108: review 4, S-5)
armrb108() { rm -f "$SB/.rbfail108.seen"; : > "$SB/.rbfail108"; }    # H7: the next rollback's record read wrong once
armdh108() { : > "$SB/.dhfail108"; }                                   # H8: deploy-hybrid's copy stopped before its record
armsc108() { : > "$SB/.sc108touch"; }                                  # H10: a _schema_checks row at stamp_copy's touch
DHB108="$PD/$(tr ' ' '\n' <<<"$ADDED108" | grep . | grep -v '^tests/' | head -1)"   # H8's blocker: a folder where the release adds its first library (5.18.91's 1ad)
dhunblock108() {   # dhunblock108 — H8's blocker removed where it is the hook's own (only its marker inside): removed, absent, or other (never touched)
  if [ -f "$DHB108/.rh108-dhfail-blocker" ] && [ -d "$DHB108" ] && [ "$(ls -A "$DHB108")" = ".rh108-dhfail-blocker" ]; then rm -rf "$DHB108"; echo removed
  elif [ -e "$DHB108" ]; then echo other; else echo absent; fi
}
DC108="$IN_CONTAINER/.deployed-commit"
# H7 and H8, in the stand-in docker (M8 §2.4), after .rbfail107's block, before `row() { grep "^$1|" `. H7 (.rbfail108): a
# rollback's record read wrong once — a read naming $P108 seen, then one naming $P107 answers 0000000, once (map-cases 8n′,
# 8o). H8 (.dhfail108, design §B.6, on 5.18.91's rc=2 precedent): at deploy-hybrid's own read of the /data mount — the exact
# call, and only when the docker's parent command line names deploy-hybrid.sh without --check (stage A's "--check says"
# runs deploy-hybrid.sh --check: marked dhcheck and passed through) — one folder made where the release adds its first
# library, so the copy's tar fails on that one file and deploy-hybrid (set -euo pipefail) stops before it writes the record
# (map-cases 5h). Consumed; counted; the blocker holds only its marker.
cat > "$SB/docker108.hook" <<'HOOK'
# ── 5.18.108's rehearsal: H7 (.rbfail108, a rollback's record read wrong once) and H8 (.dhfail108, deploy-hybrid's copy stopped before its record) ──
if [ "$*" = "exec ucrm cat @DC@" ] && [ -f "@SB@/.rbfail108" ]; then
  _rh_r8="$(tail -n1 "@PD@/.deployed-commit" 2>/dev/null | tr -cd '0-9a-f')"
  if [ "$_rh_r8" = "@P108@" ]; then : > "@SB@/.rbfail108.seen"
  elif [ "$_rh_r8" = "@P107@" ] && [ -f "@SB@/.rbfail108.seen" ]; then rm -f "@SB@/.rbfail108" "@SB@/.rbfail108.seen"; echo fired >> "@SB@/rbfail108.fired"; echo 0000000; exit 0; fi
fi
if [ "${1:-}" = inspect ] && [ -f "@SB@/.dhfail108" ] && [ "$*" = 'inspect ucrm --format {{range .Mounts}}{{if eq .Destination "/data"}}{{.Source}}{{end}}{{end}}' ]; then
  case "$(ps -o args= -p "$PPID" 2>/dev/null)" in
    *deploy-hybrid.sh\ --check*) echo dhcheck >> "@SB@/dhfail108.passed" ;;
    *deploy-hybrid.sh*) rm -f "@SB@/.dhfail108"; mkdir -p "@BLOCK@" && : > "@BLOCK@/.rh108-dhfail-blocker"; echo fired >> "@SB@/dhfail108.fired" ;;
    *) echo notdh >> "@SB@/dhfail108.passed" ;;
  esac
fi
HOOK
python3 -I - "$SB/bin/docker" "$SB/docker108.hook" "$SB" "$PD" "$P108" "$P107" "$DHB108" "$DC108" <<'PY' || echo "fakedocker:hook108" >> "$SB/anchor-missing"
import sys
p, hook, sb, pd, p108, p107, block, dc = sys.argv[1:9]
assert p108 and p107 and p108 != p107 and all(c in '0123456789abcdef' for c in p108 + p107), (p108, p107)
for v in (sb, pd, block, dc):
    assert v.startswith('/') and '"' not in v and "'" not in v and '@' not in v and ' ' not in v, v
assert block.startswith(pd + '/') and block != pd + '/', 'the blocker is not a file of the plugin folder'
s = open(p).read()
h = (open(hook).read().replace('@SB@', sb).replace('@PD@', pd).replace('@P108@', p108).replace('@P107@', p107)
     .replace('@BLOCK@', block).replace('@DC@', dc))
assert '@' not in h, 'a placeholder left'
lines = s.split('\n')
at = [i for i, l in enumerate(lines) if l.startswith('row() { grep "^$1|" ')]
assert len(at) == 1, len(at)
assert s.count('.rbfail108') == 0 and s.count('.dhfail108') == 0 and s.count('.rbfail107') == 5 and s.count('.boot107') == 2, (s.count('.rbfail107'), s.count('.boot107'))
lines[at[0]:at[0]] = h.rstrip('\n').split('\n')
s2 = '\n'.join(lines)
assert len(s2) == len(s) + len(h.rstrip('\n')) + 1
assert s2.count('.rbfail108') == h.count('.rbfail108') == 6 and s2.count('.dhfail108') == h.count('.dhfail108') == 3 and s2.count('row() { grep "^$1|" ') == 1
assert s2.count('.rbfail107') == 5 and s2.count('.boot107') == 2, 'the 107 hooks changed'
assert s2.rindex('.rbfail107') < s2.index('.rbfail108') < s2.index('.dhfail108') < s2.index('row() { grep "^$1|" '), 'order'
open(p, 'w').write(s2)
PY
rm -f "$SB/docker108.hook"; : > "$SB/rbfail108.fired"; : > "$SB/dhfail108.fired"; : > "$SB/dhfail108.passed"
# H7's control (R7:614–622's shape): unarmed the record read truly; armed, a read naming $P108 then one naming $P107 answers
# 0000000 once, then the record again; .boot107 and .rbfail107 never fire; the record put back.
cp -p "$PD/.deployed-commit" "$SB/dc108.kept"
H7A_108="$(dk104 exec ucrm cat "$DC108" | tail -n1)"
armrb108; printf '%s\n' "$P108" > "$PD/.deployed-commit"
H7B_108="$(dk104 exec ucrm cat "$DC108" | tail -n1):$( [ -f "$SB/.rbfail108.seen" ] && echo seen)"
printf '%s\n' "$P107" > "$PD/.deployed-commit"; H7C_108="$(dk104 exec ucrm cat "$DC108" | tail -n1)"; H7D_108="$(dk104 exec ucrm cat "$DC108" | tail -n1)"
cp -p "$SB/dc108.kept" "$PD/.deployed-commit"; rm -f "$SB/dc108.kept" "$SB/.rbfail108" "$SB/.rbfail108.seen"
check "$(bash -n "$SB/bin/docker" && echo parses)|$H7A_108|$H7B_108|$H7C_108|$H7D_108|$(grep -c . "$SB/rbfail108.fired")|$(( $(n103 "$(grep -c . "$SB/boot107.fired")") - BF0_108 )):$(( $(n103 "$(grep -c . "$SB/rbfail107.fired")") - RF0_108 ))|$(live)" \
      "parses|$P107|$P108:seen|0000000|$P107|1|0:0|$P107" \
  "108-infra h H7 in the stand-in docker: unarmed, the record read truly; .rbfail108 armed, a read naming $P108 then one naming $P107 answers 0000000 once, then the record again; 107's .boot107 and .rbfail107 never fire; the record put back"
: > "$SB/rbfail108.fired"
# H8's control: the mount read unarmed from deploy-hybrid (nothing made); armed, from deploy-hybrid.sh --check (passed,
# dhcheck, still armed), from this rehearsal itself (passed, notdh, still armed), from deploy-hybrid's deploy (the blocker
# made once, spent); every read answers the mount; the blocker removed; and deploy-hybrid's own text as the hook relies on it:
# the read once, in that form, and under set -euo pipefail the record written after the copy's tar.
DHF108='{{range .Mounts}}{{if eq .Destination "/data"}}{{.Source}}{{end}}{{end}}'
dhrun108() { bash -c 'exec -a "$3" bash -c '\''env PATH="$1/bin:$PATH" bash "$1/bin/docker" inspect ucrm --format "$2" | head -1'\'' _ "$1" "$2"' _ "$SB" "$DHF108" "$1" 2>/dev/null; }   # dhrun108 ARGV0 — the mount read from a process whose command line begins ARGV0
DHO108="$(python3 -I - "$REPO/scripts/deploy-hybrid.sh" <<'PY' 2>/dev/null
import sys
s = open(sys.argv[1], encoding='utf-8').read()
a, b, c = 'set -euo pipefail\n', '  | tar -C "$DEST" --no-overwrite-dir -xf -\n', 'echo "$HEAD" > "$DEST/.deployed-commit"\n'
print('ordered' if all(s.count(x) == 1 for x in (a, b, c)) and s.index(a) < s.index(b) < s.index(c) else 'unread')
PY
)"
H8A_108="$(dhrun108 'bash scripts/deploy-hybrid.sh')|$(grep -c . "$SB/dhfail108.fired")|$( [ -e "$DHB108" ] && echo blocked || echo absent)"
armdh108
H8B_108="$(dhrun108 'bash scripts/deploy-hybrid.sh --check')|$(grep -cx dhcheck "$SB/dhfail108.passed")|$( [ -e "$SB/.dhfail108" ] && echo unspent || echo spent)|$( [ -e "$DHB108" ] && echo blocked || echo absent)"
H8C_108="$(dk104 inspect ucrm --format "$DHF108")|$(grep -cx notdh "$SB/dhfail108.passed")|$( [ -e "$SB/.dhfail108" ] && echo unspent || echo spent)"
H8D_108="$(dhrun108 'bash scripts/deploy-hybrid.sh')|$(grep -c . "$SB/dhfail108.fired")|$( [ -e "$SB/.dhfail108" ] && echo unspent || echo spent)|$( [ -f "$DHB108/.rh108-dhfail-blocker" ] && echo blocked || echo absent)"
H8E_108="$(dhunblock108)|$( [ -e "$DHB108" ] && echo blocked || echo absent)"
rm -f "$SB/.dhfail108"
check "$H8A_108|$H8B_108|$H8C_108|$H8D_108|$H8E_108|$(left108)|$(grep -cF -- "--format '$DHF108'" "$REPO/scripts/deploy-hybrid.sh")|$DHO108" \
      "$MOUNT|0|absent|$MOUNT|1|unspent|absent|$MOUNT|1|unspent|$MOUNT|1|spent|blocked|removed|absent|0|1|ordered" \
  "108-infra h H8 in the stand-in docker: unarmed, deploy-hybrid's mount read makes nothing; .dhfail108 armed, the read from deploy-hybrid.sh --check and from this rehearsal passes (still armed), from deploy-hybrid's deploy it makes one folder at ${DHB108#$PD/} and is spent — every read answering the mount; the folder removed, none of $V108's files on disk; deploy-hybrid writes its record after the copy's tar, under set -euo pipefail"
: > "$SB/dhfail108.fired"; : > "$SB/dhfail108.passed"
# H9 — .redirect108 (M8 §2.4; R7:640–663's shape): a probe page, and a 302 on the sign-in page only while the installed
# manifest says 5.18.108 and the trigger can be spent — after the deploy's copy, since V1 probes later. No .redirect108lock
# half (review 4, S-5; design §B.6): 106's index lock (106-7e: the put-back's own checkout made to refuse) is needed by no
# case of 108's — 8n′ and 8o arm H7 — and the stand-in, run as uid 1000, could not create it in the root-owned clone's .git
# without 106's chmod o+w (v1run106), so its firing could never be shown; the insertion is asserted to name no index lock,
# and lock106's 'absent' at 108-10f has its own planted control. Inserted after .redirect107's line, before
# `$page = …`; 107's stays unarmed (its manifest is the baseline now). The script's V1 is that GET, following (inf108.v1get).
PB0_108="$(pubget page=rh108_probe | grep -c 'rh108-triggers-ready')"
python3 -I - "$SB/web/public.php" "$V108" "$REPO" <<'PY' || echo "standin:triggers108" >> "$SB/anchor-missing"
import sys
p, v108, repo = sys.argv[1:4]
assert v108 and repo.startswith('/') and "'" not in repo and '\\' not in repo, (v108, repo)
s = open(p).read()
old = "$page = $_GET['page'] ?? '';\n"
lk = repo + "/.git/index.lock"
assert s.count(old) == 1 and s.count('redirect108') == 0 and s.count('rh108_probe') == 0 and s.count("'.redirect107'") == 1 and s.count('rh107_probe') == 1, (s.count(old), s.count('redirect108'), s.count("'.redirect107'"))
new = ("if (($_GET['page'] ?? '') === 'rh108_probe') { echo 'rh108-triggers-ready'; exit; }\n"
       "if (($_GET['page'] ?? '') === 'customer_login' && !isset($_GET['rh108v1']) && strpos((string)@file_get_contents($root . '/manifest.json'), '\"" + v108 + "\"') !== false && $spend('.redirect108')) { header('Location: ?page=customer_login&rh108v1=1', true, 302); exit; }\n")
s2 = s.replace(old, new + old, 1)
assert s2.count("'.redirect108'") == 1 and s2.count("'.redirect108lock'") == 0 and s2.count('rh108_probe') == 1 and s2.count(old) == 1 and len(s2) == len(s) + len(new)
assert s2.count(lk) == s.count(lk) and s2.index("'.redirect107'") < s2.index("'.redirect108'") < s2.index(old), 'order'
open(p, 'w').write(s2)
PY
for i in $(seq 1 60); do grep -q 'rh108-triggers-ready' <<<"$(pubget page=rh108_probe)" && break; sleep 0.1; done   # PHP re-reads the edited file (opcache off)
arm108
TR108="$(v1read102)|$( [ -e "$SB/web/.redirect108" ] && echo unspent || echo spent)"
rm -f "$SB/web/.redirect108"
check "$PB0_108|$(pubget page=rh108_probe)|$( [ "$(inst_ver)" != "$V108" ] && echo not108)|$TR108|$(grep -cF "'.redirect108lock'" "$SB/web/public.php"):$(grep -cF "'.redirect107lock'" "$SB/web/public.php")|$(standin_page customer_login)" "0|rh108-triggers-ready|not108|200:0|unspent|0:1|200" \
  "108-infra h H9 the stand-in carries .redirect108 (its probe answers, as it did not before the edit): armed while $(inst_ver)'s manifest is installed, the sign-in page does not redirect (200:0) and it is not spent — it fires only once $V108 is installed (8n arms it at its moment); the stand-in holds no .redirect108lock half (0), 107's half still there (1, the reading's control) — review 4, S-5; design §B.6"
# H10 — .sc108touch (design §B.6; map-cases 4f): at stamp_copy's touch, inside the date folder's RH106_TOUCH branch after H2,
# one _schema_checks row added through rh108-seed.php's sc_add (the pin's classes, as the store's user, under the clock, its
# keep in KEEP108), consumed, counted, its answer to a file; then the touch stamps as before. The script's stamp_copy is that
# touch (inf108.stamptouch).
cat > "$SB/touch108.hook" <<'HOOK'
  if [ -f "@SB@/.sc108touch" ]; then
    rm -f "@SB@/.sc108touch"
    _rh_v8="@H108@/v/sc108-vault.json"; rm -f "$_rh_v8"
    if [ -f "@VAULT@" ]; then cp "@VAULT@" "$_rh_v8"; else printf '{}\n' > "$_rh_v8"; fi
    chown 1000:1000 "$_rh_v8"; chmod 600 "$_rh_v8"
    ( cd "@H108@/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env DN_VAULT_FILE="$_rh_v8" RH108_RANGE="@RANGE@" LD_PRELOAD="@CLKPRE@" RH104_CLOCK_FILE="@CLKF@" http_proxy= https_proxy= HTTP_PROXY= HTTPS_PROXY= NO_PROXY='*' "@PHP@" -d log_errors=0 "@H108@/rh108-seed.php" "@ROOT@" "@DATA@" '[{"op":"sc_add","keep":"@KEEP@","tag":"sc108touch"}]'; echo ) >> "@R108@/boot/sc108touch.out" 2>> "@H108@/v/sc108touch.err"
    rm -f "$_rh_v8"
    echo fired >> "@SB@/sc108touch.fired"
  fi
HOOK
python3 -I - "$SB/datebin/touch" "$SB/touch108.hook" "$SB" "$H108" "$VAULT" "${PR108#+}" "$CLKPRE104" "$CLKF104" "$PHPBIN" "$(pinroot108)" "$DATA" "$KEEP108" "$R108" <<'PY' || echo "datebin:touch108" >> "$SB/anchor-missing"
import sys
p, hook, sb, h108, vault, rng, clkpre, clkf, php, root, data, keep, r108 = sys.argv[1:14]
for v in (sb, h108, vault, clkpre, clkf, php, root, data, keep, r108):
    assert v.startswith('/') and '"' not in v and "'" not in v and '@' not in v, v
assert rng.isdigit() and len(rng) == 10, rng
s = open(p).read()
h = (open(hook).read().replace('@SB@', sb).replace('@H108@', h108).replace('@VAULT@', vault).replace('@RANGE@', rng)
     .replace('@CLKPRE@', clkpre).replace('@CLKF@', clkf).replace('@PHP@', php).replace('@ROOT@', root)
     .replace('@DATA@', data).replace('@KEEP@', keep).replace('@R108@', r108))
assert '@' not in h, 'a placeholder left'
branch = 'if [ -n "${RH106_TOUCH:-}" ] && [ "${1:-}" = -c ] && [ "$#" -ge 2 ]; then\n'
anchor = '  for a in "${@:2}"; do case "$a" in -*) exec '
assert s.count(branch) == 1 and s.count(anchor) == 1 and s.count('.sc108touch') == 0, (s.count(branch), s.count(anchor), s.count('.sc108touch'))
assert s.count('.plant092touch107') == 2 and s.count('.alter092touch107') == 2, 'H2 is not in place'
assert s.index(branch) < s.index('.plant092touch107') < s.index('.alter092touch107') < s.index(anchor), 'order before'
i = s.index(anchor)
s2 = s[:i] + h + s[i:]
assert len(s2) == len(s) + len(h) and s2.count('.sc108touch') == h.count('.sc108touch') == 2 and s2.count(anchor) == 1 and s2.count(branch) == 1
assert s2.rindex('.alter092touch107') < s2.index('.sc108touch') < s2.index(anchor), 'order after'
open(p, 'w').write(s2)
PY
rm -f "$SB/touch108.hook"; : > "$SB/sc108touch.fired"; : > "$R108/boot/sc108touch.out"
# H2's .alter092touch107, its control inverted (design §B.6; M8 §2.4): 5.18.107's 092 is on disk now (107-infra h read nofile
# under 5.18.106), so the trigger lands — one comment line appended to the installed 092, spent, no boot, the clock unmoved
# — and the file is put back at the pin's bytes. It is 4c′'s plant.
P092_108="$PD/migrations/092_wa_no_ai.sql"; TCF108="$H108/touch.ctl"; : > "$TCF108"
AF0_108="$(n103 "$(grep -c . "$SB/alter092touch107.fired" 2>/dev/null)")"; PF1_108="$(n103 "$(grep -c . "$SB/plant092touch107.fired" 2>/dev/null)")"
H2S0_108="$(sha256sum < "$P092_108" 2>/dev/null | cut -c1-64)"; H2L0_108="$(n103 "$(wc -l < "$P092_108" 2>/dev/null | tr -d ' ')")"; H2O0_108="$(head -n1 "$CLKF104")"
cp -p "$P092_108" "$SB/a092.kept108"
: > "$SB/.alter092touch107"
env PATH="$SB/datebin:$PATH" RH106_TOUCH=1 LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" touch -c "$TCF108"
H2A_108="$(( $(n103 "$(grep -c . "$SB/alter092touch107.fired")") - AF0_108 ))|$(tail -n1 "$SB/alter092touch107.fired")|$( [ -e "$SB/.alter092touch107" ] && echo unspent || echo spent)|$( [ "$(sha256sum < "$P092_108" | cut -c1-64)" != "$H2S0_108" ] && echo altered)|$(( $(n103 "$(wc -l < "$P092_108" | tr -d ' ')") - H2L0_108 ))|$(tail -n1 "$P092_108" | grep -c '^-- RH107SECRET-')|$(( $(n103 "$(grep -c . "$SB/plant092touch107.fired")") - PF1_108 ))|$(head -n1 "$CLKF104")"
cp -p "$SB/a092.kept108" "$P092_108"; rm -f "$SB/a092.kept108" "$SB/.alter092touch107"
check "$(bash -n "$SB/datebin/touch" && echo parses)|$H2S0_108|$H2A_108|$(sha256sum < "$P092_108" | cut -c1-64)" \
      "parses|$PIN092SHA108|1|fired|spent|altered|1|1|0|$H2O0_108|$PIN092SHA108" \
  "108-infra h H2's .alter092touch107 with 092 on disk ($V107 serving, its 092 the pin's bytes): it lands at the touch — one comment line appended, recorded fired, spent, no boot, the clock unmoved — and the file is put back at the pin's sha256 (107's control, nofile, inverted)"
# H10's control: unarmed the touch changes nothing; armed, it adds one _schema_checks row through sc_add (kept first), is spent
# and counted; sc_back puts the book back by its logical digest and empties the keep.
SCB0_108="$(bookdig108)"
env PATH="$SB/datebin:$PATH" RH106_TOUCH=1 LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" touch -c "$TCF108"
SCA_108="$(grep -c . "$SB/sc108touch.fired")|$( [ "$(bookdig108)" = "$SCB0_108" ] && echo same)"
armsc108
env PATH="$SB/datebin:$PATH" RH106_TOUCH=1 LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" touch -c "$TCF108"
SC1_108="$(grep . "$R108/boot/sc108touch.out" 2>/dev/null | tail -n1)"
SCB_108="$(grep -c . "$SB/sc108touch.fired")|$( [ -e "$SB/.sc108touch" ] && echo unspent || echo spent)|$(sd108 "$SC1_108" op)|$(sd108 "$SC1_108" kept)|$( [ "$(bookdig108)" != "$SCB0_108" ] && echo changed)|$( [ "$(kept108)" -ge 1 ] && echo kept)"
SC2_108="$(seedk108 "$(pinroot108)" sc_back sc108touch)"
check "$( [ "${#SCB0_108}" = 16 ] && echo read)|$SCA_108|$SCB_108|$(sd108 "$SC2_108" op)|$(sd108 "$SC2_108" since)|$( [ "$(bookdig108)" = "$SCB0_108" ] && echo back)|$(kept108)" \
      "read|0|same|1|spent|sc_add|_schema_checks|changed|kept|sc_back|as-planted|back|0" \
  "108-infra h H10 the date folder's touch: unarmed it changes nothing; .sc108touch armed, it adds one _schema_checks row through rh108-seed.php's sc_add (kept first, as the store's user, under the clock), is spent and counted; sc_back puts the book back (its logical digest) and the keep is empty"
: > "$SB/sc108touch.fired"; : > "$R108/boot/sc108touch.out"; rm -f "$TCF108"
# H11 — plans_500_nth (design §B.12; map-cases 3n): one asserted insertion into the stand-in uCRM's router, before 5.18.102's
# own service-plans answer, after its limits.log line: the Nth service-plans request recorded in requests.log since it was last
# emptied (run108 empties it before every run) answers 500, and only that one; N is a case's, measured from a control run's
# record (ureq108), never typed. 5.18.103's products_500_at is its precedent; plans_500 (every request) is unchanged.
UB0_108="$(u99_state_102)"
python3 -I - "$U99/rh99-ucrm.php" <<'PY' || echo "ucrm108:nth" >> "$SB/anchor-missing"
import sys
p = sys.argv[1]; s = open(p, encoding='utf-8').read()
old = "if ($p === '/service-plans') {\n    if (!empty($st['plans_500']))"
assert s.count(old) == 1, s.count(old)
assert s.count('rh108') == 0 and s.count('plans_500_nth') == 0 and s.count("'/rh103/ping'") == 1
add = r'''// 5.18.108's rehearsal (an asserted insertion before 5.18.102's own service-plans answer; design §B.12): plans_500_nth — the
// ordinal, counted in requests.log (emptied before every run), of the one service-plans request that answers 500: SA-G1's
// rows not read (3n). Its N is measured in the case from a control run's record. plans_500 (every request) is unchanged.
if ($p === '/rh108/ping') $out(['rh108' => 'plans-nth-ready']);
if ($p === '/service-plans' && is_int($st['plans_500_nth'] ?? null)) {
    $n108 = 0; foreach ((array)@file($dir . '/requests.log') as $l108) if (preg_match('#^[A-Z]+ /service-plans[? ]#', (string)$l108)) $n108++;
    if ($n108 === $st['plans_500_nth']) $out(['code' => 500, 'message' => 'Internal Server Error'], 500);
}
'''
s2 = s.replace(old, add + old, 1)
assert s2.count(old) == 1 and s2.count("'/rh108/ping'") == 1 and s2.count('plans_500_nth') == 3 and len(s2) == len(s) + len(add)
assert s2.index("'/rh108/ping'") < s2.index(old) and s2.count("'/rh103/ping'") == 1, 'order'
open(p, 'w', encoding='utf-8').write(s2)
PY
for i in $(seq 1 60); do [ "$(curl -s --noproxy '*' -H "X-Auth-App-Key: $APPKEY99" "$U99_URL/api/v2.1/rh108/ping" 2>/dev/null)" = '{"rh108":"plans-nth-ready"}' ] && break; sleep 0.1; done   # PHP re-reads the edited router
u99sp108() { ug102 -H "X-Auth-App-Key: $APPKEY99" "$U99_URL/api/v2.1/$1?limit=500"; }   # u99sp108 PATH — one list read through the plugin's key: its HTTP code
u99_set 'plans_500_nth=2'; : > "$U99/requests.log"; : > "$U99/limits.log"
UN108="$(u99sp108 service-plans)|$(u99sp108 products)|$(u99sp108 service-plans)|$(u99sp108 service-plans)"
UR108="$(q108 planreq108 "$U99/requests.log" 2>/dev/null)"
u99_set; : > "$U99/requests.log"; : > "$U99/limits.log"
check "$UB0_108|$UN108|$(kv108 "$UR108" n)|$(u99sp108 service-plans)|$(u99sp108 service-plans)|$(u99_state_102)" "base|200|200|500|200|3|200|200|base" \
  "108-infra h H11 the stand-in uCRM learns plans_500_nth: with 2 set, the second service-plans read since the record was emptied answers 500 and the first and third 200, a Products read between them not counted (this rehearsal's reader counts the 3 service-plans requests); with its base state every read 200 again"
: > "$U99/requests.log"; : > "$U99/limits.log"

# ── 108-infra i — the weakened copies of 5.18.108's script (R7:664–704; M8 §2.6): each anchor the script's own text and a
# registered quoted text found once in it (design §B.9 — anc108 records an anchor that is not one), read into a file of its
# own, its replacement beside it; each copy asserts its anchor once, its replacement once, and the result, at
# $REPO/scripts/.NAME.sh; ancc108 is the control of the controls over every anchor set. Its own control: a copy on a
# registered text parses, its anchor gone, its replacement once, and is removed; an unregistered text is named. ──
AN108="$SB/anchors108"; rm -rf "$AN108"; mkdir -p "$AN108"
ancreg108() {   # ancreg108 TEXT — the key of a registered quoted text equal to TEXT and registered at count 1, or unregistered
  local k; for k in ${QTK108[@]+"${QTK108[@]}"}; do [ "${QT108[$k]}" = "$1" ] && [ "${QTN108[$k]}" = 1 ] && { echo "$k"; return 0; }; done
  echo unregistered; return 1
}
anc108() { ancreg108 "$2" >/dev/null || echo "anc108:$1:unregistered" >> "$SB/anchor-missing"; printf '%s' "$2" > "$AN108/$1.a"; printf '%s' "$3" > "$AN108/$1.b"; }   # anc108 KEY "$(qtv108 QKEY)" REPLACEMENT
weak108() {   # weak108 NAME KEY… — a copy of the script in the clone's scripts/ with each KEY's anchor replaced, asserted; prints its path
  local name="$1" k dst="$REPO/scripts/.$1.sh"; shift
  cp "$DEPLOY108" "$dst"
  for k in "$@"; do
    python3 -I - "$dst" "$AN108/$k.a" "$AN108/$k.b" <<'PY' || echo "weak108:$k" >> "$SB/anchor-missing"
import sys
f, fa, fb = sys.argv[1:4]
s = open(f, encoding='utf-8').read(); a = open(fa, encoding='utf-8').read(); b = open(fb, encoding='utf-8').read()
assert a and a != b and s.count(a) == 1, (a[:70], s.count(a))
s2 = s.replace(a, b, 1)
assert s2.count(b) == 1 + s.count(b) and len(s2) == len(s) - len(a) + len(b) and (a in b or s2.count(a) == 0)
open(f, 'w', encoding='utf-8').write(s2)
PY
  done
  bash -n "$dst" 2>/dev/null || echo "weak108:$name:syntax" >> "$SB/anchor-missing"
  # review 1 (P5-1's verdict): a copy that came out byte for byte the script would run as a mutant and prove nothing
  ! cmp -s "$dst" "$DEPLOY108" || echo "weak108:$name:unchanged" >> "$SB/anchor-missing"
  echo "$dst"
}
ancc108() {   # ancc108 — bad|n|keys over every anchor anc108 has set: each the script's own text, found in it once, its replacement different
  python3 -I - "$DEPLOY108" "$AN108" <<'PY'
import os, sys
s = open(sys.argv[1], encoding='utf-8').read(); d = sys.argv[2]
keys = sorted(f[:-2] for f in os.listdir(d) if f.endswith('.a'))
bad = [k for k in keys if (lambda a, b: not a or a == b or s.count(a) != 1)(open(os.path.join(d, k + '.a'), encoding='utf-8').read(), open(os.path.join(d, k + '.b'), encoding='utf-8').read())]
print('%d|%d|%s' % (len(bad), len(keys), ','.join(bad) or '-'))
PY
}
mutant108() {   # mutant108 NAME KEY… -- RUNNER-ARGS… — a weakened copy run once by run108c, its output in MUT108 (kept apart in
                # mutants/), the copy removed after; the caller asserts its case's own observable
  local name="$1" k=() mw; shift
  while [ $# -gt 0 ] && [ "$1" != -- ]; do k+=("$1"); shift; done; [ "${1:-}" = -- ] && shift
  mw="$(weak108 "$name" "${k[@]}")"
  MUT108="$(R108_MUTANT_OUT=1 run108c --script "$mw" "$@")"; MUTT108="$(last108)"; MUTRC108="$(rc108)"
  rm -f "$mw"
}
WK0_108="$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")"
anc108 zz108ctl "$(qtv108 inf108.rolltail)" "RH108SECRET-weak-control"
WKP108="$(weak108 zz108ctl zz108ctl)"
WKR108="$(bash -n "$WKP108" 2>/dev/null && echo parses)|$(grep -cF -- "$(qtv108 inf108.rolltail)" "$WKP108")|$(grep -c 'RH108SECRET-weak-control' "$WKP108")|$(cmp -s "$WKP108" "$DEPLOY108" && echo same || echo weakened)"
rm -f "$WKP108" "$AN108/zz108ctl.a" "$AN108/zz108ctl.b"
check "$( [ "$(ancreg108 "$(qtv108 inf108.rolltail)")" != unregistered ] && echo registered)|$(ancreg108 'RH108SECRET-not-a-registered-text')|$WKR108|$(ancc108)|$(( $(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)") - WK0_108 ))|$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)" \
      "registered|unregistered|parses|0|1|weakened|0|0|-|0|0" \
  "108-infra i the weakened copies: an anchor is a registered text found once (an unregistered one is named); a copy on one parses, its anchor gone and its replacement once, and is removed — no anchor missing, no copy left, no anchor set"

# ── The snapshot S0 and the reset (M8 §2.5; design §F; R7:705–737 one release on). snap108 is taken once, by 108-pre at its
# end: the book with its store row (dsnap104: the data folder and the vault), migration.log and the three config files, and
# the stand-in uCRM's base.json and state.json, which hold the archived plans (design §B.5; 0600 copies, in $R108/snap). ──
SNAP108="$R108/snap/pre"
snap108() {   # snap108 — taken once, at the end of 108-pre
  rm -rf "$SNAP108"; mkdir -p "$SNAP108"; chmod 700 "$SNAP108"; dsnap104 pre108 >/dev/null 2>&1
  local f; for f in "$DATA/migration.log" "$DATA/config.json" "$DATA/kyc_config.json" "$PD/data/config.json" "$U99/base.json" "$U99/state.json"; do
    printf '%s\n' "$f" >> "$SNAP108/paths"
    if [ -e "$f" ]; then cp -p "$f" "$SNAP108/$(sha256sum <<<"$f" | cut -c1-16)"; sha256sum < "$f" | cut -c1-64 >> "$SNAP108/shas"; else echo absent >> "$SNAP108/shas"; fi
  done
}
snapeq108() {   # snapeq108 — same, or the files that differ from the snapshot (by sha256)
  local i=0 f w out=""
  while IFS= read -r f; do i=$((i+1)); w="$(sed -n "${i}p" "$SNAP108/shas")"
    if [ "$w" = absent ]; then [ -e "$f" ] && out="$out,${f##*/}:present"; else [ "$(sha256sum < "$f" 2>/dev/null | cut -c1-64)" = "$w" ] || out="$out,${f##*/}"; fi
  done < "$SNAP108/paths"
  echo "${out#,}" | sed 's/^$/same/'
}
reset108() {   # reset108 LABEL — S0 from anywhere: 5.18.107 installed as Git has it (P107, asserted the script's baseline), the snapshot
               # back (the book by drest104, the files and the stand-in's state by sha256), keep entries a case left superseded by the
               # snapshot (moved aside, said), the deploy's records moved aside, the quarantine's --check; then a --check of the script:
               # the record names $P107, 092 on disk at the pin's sha256, the snapshot's files, the stand-in at its base, no trigger
               # left; MG-G1 present and whole, NS-G1 ok, SA's notes as the snapshot's plans give them (ids read from its base.json,
               # never typed), and GO with nothing changed. RESET108_OUT the --check's output
  local lab="$1" i f o dr kp d sa sae tids
  [ -s "$SNAP108/paths" ] || { check "nosnap" "snap108" "$lab reset108: 108-pre's snapshot is taken first"; return 1; }
  [ "$P107" = "$B108" ] || { check "P107:$P107" "B108:$B108" "$lab reset108 installs the script's baseline, the chain's P107"; return 1; }
  install_commit "$P107" >/dev/null 2>&1; chown -R 1000:1000 "$PD" 2>/dev/null   # the short form: deploy-hybrid writes %h, and the script reads the record against it
  dr="$(drest104 pre108 2>/dev/null)"
  i=0; while IFS= read -r f; do i=$((i+1))
    if [ "$(sed -n "${i}p" "$SNAP108/shas")" = absent ]; then rm -f "$f"; else cp -p "$SNAP108/$(sha256sum <<<"$f" | cut -c1-16)" "$f"; fi
  done < "$SNAP108/paths"
  rm -f "$U99"/flip-seen-*
  kp="$(kept108)"
  if [ "$kp" != 0 ]; then
    d="$R108/case/$(tag106 "$lab")/kept-superseded"; mkdir -p "$d"; find "$KEEP108" -mindepth 1 -maxdepth 1 -exec mv -t "$d/" {} +
    echo "  note  RH-NOTE $lab: reset108 found $kp kept entr(y/ies) a case did not put back; the snapshot superseded them (moved, for the record, to $d)"
  fi
  tidy108 "$lab"; qcheck106 "$lab q"
  tids="$(kv108 "$(uplans108 "$U99/base.json")" trueids)"
  fresh108; o="$(run108c --check)"; RESET108_OUT="$o"
  if [ "${tids:--}" = "-" ]; then sa="$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.sag1zero)")"; sae=yes
  else sa="$(has "$o" "$(qtv108 inf108.satrue)$tids)")$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.sag1none)")"; sae=yesyes; fi
  check "$(tail -n1 "$PD/.deployed-commit" | tr -cd '0-9a-f')|$dr|$(sha256sum < "$PD/migrations/092_wa_no_ai.sql" 2>/dev/null | cut -c1-64)|$(snapeq108)|$(u99_state_102)|$(LEFT108)|$(kept108)|$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.mgg1ok)")|$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.nsg1)$(qtv108 inf108.nsok)")|$(has "$o" "$(qtv108 inf108.notep)$(qtv108 inf108.saplans)")|$sa|$(checkgo108 "$o")" \
        "$P107|same|same|same|$PIN092SHA108|same|base|none|0|yes|yes|yes|$sae|yesnono0|0|0|samekey|0" \
    "$lab S0 the reset: $P107 installed as Git has it (its record), 092 on disk at the pin's sha256, 108-pre's snapshot back — the book, the files, the stand-in uCRM's state — no trigger and nothing kept; a --check of the script reads MG-G1 present and whole, NS-G1 ok, SA's notes as the snapshot's plans give them (archived exactly true: ${tids:--}), and GO with nothing changed"
}

# ── 108-infra j — 108's own numbers (+2567001080NN; M8 §2.7, design §A, §C), proved free here, never assumed (R7:752–766 one
# release on): no harness of this checkout (5.18.108's own folder aside), no test or fixture of this checkout, nothing in the
# pin's or the baseline's whole tree in Git, no file of the sandbox's data folders or records, and neither pattern file holds
# any of them — each reading's control 106's range, found by the same reading (in Git, in the clone's own harness at HEAD). ──
sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
NH108="$(grep -rlE --exclude-dir=deploy-5.18.108 "$RX108" "$H108_ROOT/scripts/harness" 2>/dev/null | wc -l | tr -d ' ')"
NHC108="$(grep -rlE --exclude-dir=deploy-5.18.108 "$RXC108" "$H108_ROOT/scripts/harness" 2>/dev/null | wc -l | tr -d ' ')"
NT108="$(if [ -d "$H108_ROOT/$P/tests" ]; then grep -rlE "$RX108" "$H108_ROOT/$P/tests" 2>/dev/null | wc -l | tr -d ' '; else echo notests; fi)"
NG108="$(for c108 in "$P108F" "$B108F"; do git -C "$REPO" grep -lE "$RX108" "$c108" -- 2>/dev/null | wc -l | tr -d ' '; done | paste -sd, -)"
NGC108="$(git -C "$REPO" grep -lE "$RXC108" HEAD -- scripts/harness 2>/dev/null | wc -l | tr -d ' ')"
ND108="$(grep -rlaE "$RX108" "$DATA" "$PD/data" "$RECS" 2>/dev/null | wc -l | tr -d ' ')"
NDC108="$(grep -rlaE "$RXC108" "$DATA" 2>/dev/null | wc -l | tr -d ' ')"
NP108="$(cat "$NAMES104" "$FORMS107" 2>/dev/null | grep -cE "$RX108")"
check "$NH108|$( [ "$(n103 "$NHC108")" -ge 1 ] && echo read)|$NT108|$NG108|$( [ "$(n103 "$NGC108")" -ge 1 ] && echo read)|$ND108|$( [ "$(n103 "$NDC108")" -ge 1 ] && echo read)|$NP108" "0|read|0|0,0|read|0|read|0" \
  "108-infra j 108's own numbers ($PR108<NN>) proved free: in no harness ($NHC108 file(s) of 106's range found by the same reading), no test or fixture of this checkout, nowhere in the pin's or the baseline's tree in Git (106's range found by the same reading in the clone's own harness at HEAD: $NGC108), no file of the sandbox's data or records ($NDC108 of 106's range found there), and in neither pattern file"
# ── 108-infra k — the 100 numbers beside the chain's, in their written forms (R7:767–771 one release on) ──
for i108 in $(seq -w 0 99); do n108="$(ph108 "$i108")"; grep -qxF -- "$n108" "$NAMES104" || printf '%s\n' "$n108" >> "$NAMES104"; done
{ cat "$R107/phones107.txt" 2>/dev/null; for i108 in $(seq -w 0 99); do ph108 "$i108"; done; } | grep . | sort -u > "$R108/phones108.txt"
FORMS108="$R108/forms108.pat"; PH4_108="$(q105 phones4 "$R108/phones108.txt" "$FORMS108")"
NM108F="$R108/names108.pat"; { cat "$NM107F" 2>/dev/null; echo 'RH108SECRET-'; } | grep . | sort -u > "$NM108F"; chmod 600 "$NM108F"
check "$(kv108 "$PH4_108" n)|$( [ "$(kv108 "$PH4_108" forms)" = "$(( 5 * $(n103 "$(kv108 "$PH4_108" n)") ))" ] && echo five)|$(stat -c %a "$FORMS108")|$(grep -cxF 'RH108SECRET-' "$NM108F")|$(grep -cxF 'RH107SECRET-' "$NM108F")|$(grep -cE "$RX108" "$NAMES104")" \
      "$(( $(tr -cd '0-9\n' < "$R107/phones107.txt" 2>/dev/null | grep -E '^256[0-9]{9}$' | sort -u | grep -c .) + 100 ))|five|600|1|1|100" \
  "108-infra k the 100 numbers of 108's range beside 107's and the chain's (counted once whatever their written form), each in its four written forms and its last nine digits, into a 0600 pattern file; RH108SECRET- added to the names pattern beside RH107SECRET-; the 100 appended to the chain's names pattern"

# ── 108-infra l — the pin's 092 read from Git's tree (R7:1535–1538 one release on): its sha256 the script's MIG107_SHA, its md5
# the script's MIG107_LAST_MD5 (the checksum the runner records), each read from the script, never typed; 5.18.108 changes
# no migration; 5.18.107's installed 092 the pin's bytes. NA-CA1's sentinel carried from 5.18.107 (swept at 108-10). ──
NAS108="$(sv108 "" NA_SENTINEL_1)"
SC092_108="$(sv108 "" MIG107_SC)"; SC092_108="${SC092_108##*:}"   # 092's _schema_checks row: N of N (the script's own count of its five objects)
check "$(grep -oE "$(qtv108 inf108.mig107sha)[0-9a-f]{64}" "$DEPLOY108" | head -1 | sed 's/^.*"//')|$(grep -oE "$(qtv108 inf108.mig107md5)[0-9a-f]{32}" "$DEPLOY108" | head -1 | sed 's/^.*"//')|$(git -C "$REPO" diff --quiet "$B108F" "$P108F" -- "$P/migrations" && echo nomig)|$(sha256sum < "$PD/migrations/092_wa_no_ai.sql" 2>/dev/null | cut -c1-64)|$( case "$SC092_108" in [1-9]*) echo read ;; *) echo "unread:$SC092_108" ;; esac)|$( [ -n "$NAS108" ] && [ "$NAS108" = "$NAS107" ] && echo carried)" \
      "$PIN092SHA108|$PIN092MD5_108|nomig|$PIN092SHA108|read|carried" \
  "108-infra l the pin's 092 from Git's tree: its sha256 the script's MIG107_SHA, its md5 the script's MIG107_LAST_MD5; no migration in the delta; 5.18.107's installed 092 the pin's bytes; its _schema_checks count ($SC092_108) and NA-CA1's sentinel read from the script, the sentinel 5.18.107's"

# ── 108-infra m — the EXIT trap: this release's triggers and stand-in state first (M8 §2.8), then the chain's own cleanup (the
# trap as the chain set it, or as a development runner restored it); the stand-in uCRM's state back to its base, so a real
# kit-plan name planted for 3m (design §B.5) never outlives its case; the blocker removed where it is the hook's. ──
cleanup108() {
  [ -n "${SB:-}" ] && rm -f "$SB/web/.redirect108" "$SB/.rbfail108" "$SB/.rbfail108.seen" "$SB/.dhfail108" "$SB/.sc108touch"
  [ -n "${DHB108:-}" ] && dhunblock108 >/dev/null 2>&1
  [ -n "${U99:-}" ] && [ -f "$U99/base.json" ] && u99_set >/dev/null 2>&1
  return 0
}
TRAP0_108="$(trap -p EXIT | sed -E "s/^trap -- '(.*)' EXIT\$/\1/")"
case "$TRAP0_108" in ''|trap*|*"'"*) echo "trap108:unread" >> "$SB/anchor-missing" ;; *) trap -- "cleanup108; $TRAP0_108" EXIT ;; esac
check "$( [ -n "$TRAP0_108" ] && trap -p EXIT | grep -cF -- "cleanup108; $TRAP0_108")|$(case "$TRAP0_108" in *cleanup107*) echo chain ;; *) echo nochain ;; esac)|$(LEFT108)|$( [ "$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")" = "$AM0_108" ] && echo noanchormiss)" "1|chain|none|noanchormiss" \
  "108-infra m the EXIT trap runs cleanup108 first, then the chain's (cleanup107 first in it); every 108 hook inserted with its anchor found (no anchor-missing line since 108-infra began); nothing armed"
# Alone (design §B.10; known limit 6): another rehearsal or a release-suite pass running beside this one is what makes A13 and
# R18 read locks=dropped. Read here and kept, and judged (build notes, part 2): a run beside another is not clean; 108-10
# reads it again.
# The reading is alone108 (review 1, P8-2), here and at 108-10-0: one pgrep of the pattern, each pid it returned walked up
# /proc/<pid>/status's PPid. $$ and every pid descending from it are this run's own (own=: the reading's control, ≥1 — a
# pattern that misses this invocation fails it, never reads 0); an ancestor of $$ is the run's launcher (launcher=: a shell
# or wrapper whose command line names the path — said, never judged); a pid gone before it was read was a fork of the
# reading itself (never counted); anything else is another process (other=, judged 0), an unreadable ancestry included.
# The reading it replaces excluded $$ and its direct children only, so the pipeline's own subshell and the fork of its
# pgrep were counted: it could never read 0.
alone108() {   # alone108 — other=N own=N launcher=N by one pgrep (above); unread, every field, where Python could not answer
  python3 -I - "$$" $(pgrep -f -- 'scripts/harness/[^ ]+/rehearse\.sh|tests/run\.sh|tests/test_[a-z0-9_]+\.php' 2>/dev/null) <<'PY' 2>/dev/null || echo 'other=unread own=unread launcher=unread'
import sys
top, pids = sys.argv[1], sys.argv[2:]
def ppid(p):
    with open('/proc/%s/status' % p, encoding='ascii', errors='replace') as f:
        for l in f:
            if l.startswith('PPid:'):
                return l.split()[1]
    raise OSError('no PPid')
def ups(p):                         # p's ancestors, nearest first, to 0 (bounded)
    a = []
    while p != '0' and len(a) < 4096:
        p = ppid(p); a.append(p)
    return a
try:
    mine = set(ups(top))
except OSError:
    mine = set()                    # this run's own ancestry unread: no launcher excused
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
            continue                # gone before it was read: a fork of this very reading, never counted
        o += 1; continue            # alive, its ancestry unread: counted against
    if top in a:
        s += 1
    elif p in mine:
        u += 1
    else:
        o += 1
print('other=%d own=%d launcher=%d' % (o, s, u))
PY
}
ALONE108="$(alone108)"
printf 'infra %s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$ALONE108" > "$R108/alone/infra"
echo "  note  RH-NOTE 108-infra: $(kv108 "$ALONE108" other) other rehearsal or release-suite process(es) running as 108's own sections begin ($ALONE108; design §B.10: every run alone; a locks=dropped kept by a13keep108 or r18keep108 is a FAIL of its case, never re-run)"
check "$(kv108 "$ALONE108" other)|$( [ "$(n103 "$(kv108 "$ALONE108" own)")" -ge 1 ] && echo read)" "0|read" \
  "108-infra o this rehearsal runs alone: no other rehearsal and no release-suite process beside it as 108's own sections begin (design §B.10; known limit 6, root docs/07 26 Oct); the reading's control: this rehearsal's own process found by the same pattern in the same pgrep (review 1, P8-2)"
EVO0_108="$(evo_calls)"   # Evolution's requests before 108-pre: a run's are summed at 108-10a

# ── 108-infra n — this rehearsal's own readers answer on the live book, its log and the stand-in uCRM (R7:801–806 one release on),
# each with its positive control: the book's digest and migration.log's sha256 read, the keep folder empty, the ledger holding
# 092 and wa_no_ai (5.18.107 applied it, 30 Nov in production; QD31), 092's objects as many as its self-check counts, the
# ledger's last row the baseline's last migration in Git, and the stand-in's plans read by SA's rule as many as its state
# holds, none flagged (102's base: no archived key — 108-pre plants the two archived rows). ──
B0X_108="$(bookdig108)"; L0X_108="$(logsha108)"; LX0_108="$(ledgerx108)"; UP0_108="$(uplans108)"
NPL108="$(python3 -I -c 'import json, sys; d = json.load(open(sys.argv[1])); p = d.get("plans", []) if isinstance(d, dict) else None; print(len(p) if isinstance(p, (list, dict)) else "notlist")' "$U99/state.json" 2>/dev/null)"
MIGL108="$(git -C "$REPO" ls-tree --name-only "$B108F" -- "$P/migrations/" | sed 's#.*/##' | grep -E '^[0-9]{3}_.*\.sql$' | sort | tail -1 | cut -c1-3)"
check "$( [ "${#B0X_108}" = 16 ] && echo read)|$( [ "${#L0X_108}" = 16 ] && echo read)|$(kept108)|$(ledger108)|$(kv108 "$LX0_108" obj092)|$(kv108 "$LX0_108" sc092)|$(kv108 "$LX0_108" last)|$(kv108 "$UP0_108" rows)|$(kv108 "$UP0_108" noflag)|$(kv108 "$UP0_108" true)|$(kv108 "$UP0_108" plans_500)|$(kv108 "$UP0_108" nth)" \
      "read|read|0|mig092=1 wa_no_ai=table|$SC092_108|$SC092_108/$SC092_108|$MIGL108|$NPL108|$NPL108|0|0|-" \
  "108-infra n this rehearsal's own readers answer: the book's digest and migration.log's sha256, the keep folder empty; the ledger holds 092 and wa_no_ai, 092's $SC092_108 objects and its _schema_checks row whole, its last row $MIGL108 (the baseline's last migration in Git); the stand-in's $NPL108 plans read by SA's own rule, none flagged archived"
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-pre — production's state now (root docs/77 §QF.15.3 QD31), through the real writers; PERSONA measured (QD23); a
# 5.18.108 --check on that state; the snapshot every reset returns to (map-cases 108-pre; design §B.1–§B.5, §F step 1;
# M8 §3, §4). Entry: 107-9zz's exit (M8 §1.2) — 5.18.107 serving, K '0', Q absent, W.1 '0', 092 applied, the RH107SECRET-
# settings text. Exit, S0: ai_hardware_expert, K, Q and W.1 on in the file and the store row (K, Q and W.1 by 5.18.107's own
# printed commands, in production's order of 1 Dec), the interim tax sentences of 11 Dec (scripts/tax-wording-now.sh, as the
# owner ran it), two archived plans in the stand-in uCRM (A archived exactly true, B archived 1); then snap108. The
# measuring run (REHEARSE_MEASURE108, design §B.1) stops after pre10's RH-NOTE: MEASURE ONLY.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-pre. production's state now (QD31): $BV108 serving; ai_hardware_expert, K, Q and W.1 on through the real writers, the interim tax sentences, two archived uCRM plans; PERSONA measured; a $V108 --check GO on it; the snapshot =="
# What 108-pre calls from 108-infra and from the chain beyond part 1's (b) and (c) lists — said here once, before any write.
for f108 in run108c run_line108c last108 rc108 fresh108 checkgo108 jv108 q108 anc108 mutant108 a13keep108 snap108 snapeq108 \
            owner104 aft107 master106 qcheck106 u99_set u99_state_102 sv108e qtv108; do
  declare -F "$f108" >/dev/null || { echo "refusing: 108-pre needs $f108(), which neither 108-infra nor the chain defined"; exit 2; }
done
for v108 in DEPLOY108 P108 P108F V108 B108 B108F BV108 R108 H108 OUT108 IN_CONTAINER PDD104_IN APPKEY99 U99_URL RXC107 KON107 QON107 W1ON107; do
  [ -n "${!v108:-}" ] || { echo "refusing: 108-pre needs $v108, which neither 108-infra nor the chain set"; exit 2; }
done
[ -d "$H108/pin/$P" ] || { echo "refusing: 108-infra left no pin tree at $H108/pin/$P"; exit 2; }

# ── 108-pre's readers and renderer (each read-only; none prints a value but a switch's own) ─────────────────────────────────
qtr108() {   # qtr108 [echo:]KEY [PLACEHOLDER VALUE]… — a registered text (design §B.9) rendered: each PLACEHOLDER, written exactly
             # as the script writes it ($NAME, ${…} or $( … )), replaced by VALUE wherever it stands, in the order given; with
             # echo:, the literal that the one `echo "…"` inside the registered text prints, rendered the same way. A
             # placeholder the text does not hold, or a "$" left after, is the harness's own fault: said in anchor-missing,
             # and a marker printed that matches nothing, so the check that quotes it fails
  local k="${1#echo:}" e=no t; [ "$1" != "$k" ] && e=yes; shift
  t="$(qtv108 "$k")" || { printf '<qtr108 %s unregistered>' "$k"; return 1; }
  python3 -I - "$e" "$t" "$@" <<'PY' 2>/dev/null || { echo "qtr108:$k" >> "$SB/anchor-missing"; printf '<qtr108 %s unrendered>' "$k"; return 1; }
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
kvs108() {   # kvs108 KIND KEY… — each KEY as found in kyc_config.json (KIND kjv, ksha: place k) or in the store row (sjv, ssha: the
             # book's kyc_config row 0, where saveOverrides mirrors k — read-only, mode=ro, query_only, after a checkpoint),
             # "|"-joined: …jv its value as JSON (jv107's form), …sha its sha256 prefix of 12 (never the value); absent where the
             # place lacks the key, norow where the book has no row, unread where nothing could be read
  sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
  python3 -I - "$1" "$DATA/kyc_config.json" "$DATA/plugin.sqlite3" "${@:2}" <<'PY' 2>/dev/null || echo unread
import hashlib, json, sqlite3, sys
kind, kf, db, keys = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4:]
assert kind in ('kjv', 'ksha', 'sjv', 'ssha') and keys
if kind[0] == 'k':
    d = json.load(open(kf, encoding='utf-8'))
else:
    c = sqlite3.connect('file:%s?mode=ro' % db, uri=True, timeout=15)
    c.execute('PRAGMA query_only = ON')
    r = c.execute('SELECT data FROM kyc_config WHERE id = 0').fetchone()
    if r is None:
        print('|'.join('norow' for _ in keys))
        sys.exit(0)
    d = json.loads(r[0])
assert isinstance(d, dict)
def one(k):
    if k not in d:
        return 'absent'
    v = d[k]
    if kind.endswith('jv'):
        return json.dumps(v)
    return hashlib.sha256((v if isinstance(v, str) else json.dumps(v)).encode('utf-8')).hexdigest()[:12]
print('|'.join(one(k) for k in keys))
PY
}
ahe108() {   # ahe108 — ai_hardware_expert as the workers read it (design §B.4): the INSTALLED code's PluginConfig::read over the live
             # files, its vault where ConfigVault::path names it (PERSONA_PHP's own read), through the stand-in docker as the
             # book's owner, and the brain's own test (filter_var … FILTER_VALIDATE_BOOLEAN, lib/DishNetAiBrain.php). ctl= the same
             # test on an in-memory '1', then '0' (onoff: the test reads); keys= how many settings the read returned (it read)
  dk104 exec -u "$(owner104)" ucrm php -d display_errors=stderr -r '
[$i, $d] = array_slice($argv, 1, 2);
try {
    require_once $i . "/lib/ConfigVault.php";
    putenv("DN_VAULT_FILE=" . ConfigVault::path($i, $d));
    require_once $i . "/lib/PluginConfig.php";
    $c = PluginConfig::read($i, $d);
    $t = function (array $x): string { return filter_var($x["ai_hardware_expert"] ?? false, FILTER_VALIDATE_BOOLEAN) ? "on" : "off"; };
    echo "ahe=", $t($c), " ctl=", $t(["ai_hardware_expert" => "1"] + $c), $t(["ai_hardware_expert" => "0"] + $c), " keys=", count($c);
} catch (Throwable $e) { echo "?", get_class($e); }' "$IN_CONTAINER" "$PDD104_IN" </dev/null || echo "?exec"
}
lkao108() { sed -n "s/^  note  LK-AO the ladder's keys changed since the deploy ([^)]*): \(.*\) — the operator's steps; now: .*/\1/p" <<<"$1" | head -1; }   # lkao108 OUTPUT — 5.18.107's LK-AO list of the keys changed since the deploy (S7's lk_diff: key@place, sorted)
lkx108() { local k p; for k in "$@"; do for p in k s; do echo "$k@$p"; done; done | LC_ALL=C sort | paste -sd' ' -; }   # lkx108 KEY… — that list as expected: each KEY in the file and the store row
migc108() {   # migc108 COMMIT [last] — the plugin's migration .sql files at COMMIT, read from Git: how many, or the last by name
  git -C "$REPO" ls-tree -r --name-only "$1" -- "$P/migrations" 2>/dev/null | grep -E "^$P/migrations/[^/]+\.sql\$" | LC_ALL=C sort \
    | if [ "${2:-}" = last ]; then tail -1 | sed 's#.*/##'; else grep -c .; fi
}

# ── pre0 — what 107-9zz handed over (M8 §1.2): 5.18.107 serving, 5.18.108's baseline the chain's own P107, K '0', Q absent and
# W.1 '0' in the file and in the store row. The book's migration ledger as production's (design §B.3: asserted, never
# noted): its rows as many as 5.18.107's migration .sql files in Git (B108F), its last 092 — the last file, the one the script
# names — and 5.18.108 adds none (its own tree's count and last the same); 092 whole by this rehearsal's own reader (rh108q.py
# ledgerx: its _schema_checks row 5/5, its five objects). A different count means the rehearsal does not model production. ──
LX0_108="$(sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 ledgerx "$DATA/plugin.sqlite3" 2>/dev/null)"
NMB108="$(migc108 "$B108F")"; LMB108="$(migc108 "$B108F" last)"
check "$(live)|$(inst_ver)|$( [ "$B108F" = "$P107F" ] && [ "$B108" = "$P107" ] && echo base107)|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)" \
      "$P107|$V107|base107|\"0\"|absent|\"0\"|\"0\"|absent|\"0\"" \
  "108-pre0 what 107-9zz handed over: $P107 ($V107) serving — $V108's baseline, the chain's own P107 read from both scripts; K '0', Q absent, W.1 '0' in kyc_config.json and in the store row alike"
check "$(kv107 "$LX0_108" mig092)|$(kv107 "$LX0_108" wa_no_ai)|$(kv107 "$LX0_108" sc092)|$(kv107 "$LX0_108" obj092)|$(kv107 "$LX0_108" rows)|$(kv107 "$LX0_108" last)|$( [ "$(n103 "$NMB108")" -ge 1 ] && echo read)|$LMB108|$(migc108 "$P108F")|$(migc108 "$P108F" last)" \
      "1|table|5/5|5|$NMB108|${LMB108:0:3}|read|$(sv108e "$DEPLOY108" MIG107_LAST)|$NMB108|$LMB108" \
  "108-pre0' the book's migration ledger as production's (design §B.3): $NMB108 rows, as many as $BV108's migration .sql files in Git ($B108), its last ${LMB108:0:3} — the last file, the one the script names (MIG107_LAST); $V108's tree the same count and the same last (no migration added); 092 whole by this rehearsal's reader: its _schema_checks row 5/5, its five objects"
echo "  note  RH-NOTE 108-pre0: $RECS/dnb-$BV108 (where $V108's PREV_STATE and A14 read $BV108's records) $( [ -e "$RECS/dnb-$BV108/state-$BV108.env" ] && echo "holds a state file" || echo "is absent — as 5.18.107's rehearsal left it (M8 §1.2: it made no link); A14 then notes that no copy time is recorded, where production reads 30 Nov 13:44:12 UTC") — read, never made here"

# ── pre0d — 5.18.108's PREV_STATE and A14 read the baseline's records at <records>/dnb-5.18.107 (build notes, part 3):
# production has 30 Nov's state file there, so the chain's own 5.18.107 run folder is linked, as 106-pre1d linked 105's
# (R6, its pre1d). Should a STRAY_Q_FAILED line in it make A14 refuse, that is a finding about the sandbox, never worked around. ──
if [ -e "$RECS/dnb-$BV108" ] && [ ! -L "$RECS/dnb-$BV108" ]; then echo "rh108:records-dnb-$BV108-not-a-link" >> "$SB/anchor-missing"; else ln -sfn "$OUT107" "$RECS/dnb-$BV108"; fi
check "$(readlink "$RECS/dnb-$BV108")|$(grep -c '^COPY_AT=[0-9]' "$RECS/dnb-$BV108/state-$BV108.env" 2>/dev/null | awk '{print ($1 > 0) ? "copyat" : "none"}')" "$OUT107|copyat" \
  "108-pre0d $RECS/dnb-$BV108 is 5.18.107's run folder, its state file carrying the copy's COPY_AT — where $V108's PREV_STATE and A14 read their baseline's records"
# ── pre0b — ai_hardware_expert (design §B.4): on in production since before K, Q and W.1 (root docs/07, 1 Dec); PERSONA and
# Part Q's offer read it. Read first as the workers read it; where it does not read on, turned on with 5.18.107's own
# set_config, the writer production used — K's own printed command (KON107, 107-7z's PASSED --after-only) with its key
# replaced in both its places (the --key and its log's name) and nothing else, asserted. Its output line is the tool's own. ──
AHE0_108="$(ahe108)"; AHON108=""; OAH108=""
case "$(kv107 "$AHE0_108" ahe)" in
  off)
    AHON108="$(python3 -I - "$KON107" <<'PY' 2>/dev/null
import sys
s, a, b = sys.argv[1], 'quoted_no_prices_enabled', 'ai_hardware_expert'
assert s.count(a) == 2 and s.count('--key %s --value 1' % a) == 1 and s.count('seton-%s-' % a) == 1 and b not in s, s.count(a)
t = s.replace(a, b)
assert t.count(b) == 2 and a not in t and len(t) == len(s) + 2 * (len(b) - len(a))
print(t)
PY
)" || echo "pre108:ahe-line" >> "$SB/anchor-missing"
    [ -z "$AHON108" ] || OAH108="$(run_line108c "" "$AHON108")"
    check "$( [ -n "$AHON108" ] && echo derived)|$(rc108)|$(has "$OAH108" '  ai_hardware_expert = 1')|$(jv108 ai_hardware_expert)|$(kvs108 sjv ai_hardware_expert)" 'derived|0|yes|"1"|"1"' \
      "108-pre0b ai_hardware_expert did not read on: turned on with $BV108's own set_config — K's printed command with only its key changed (asserted) — '  ai_hardware_expert = 1', exit 0, '1' in kyc_config.json and in the store row" ;;
  on) echo "  note  RH-NOTE 108-pre0b: ai_hardware_expert already reads on as the workers read it — nothing written" ;;
  *) check "$AHE0_108" "ahe=on|off" "108-pre0b ai_hardware_expert could not be read as the workers read it" ;;
esac
AHE1_108="$(ahe108)"
check "$(kv107 "$AHE1_108" ahe)|$(kv107 "$AHE1_108" ctl)|$( [ "$(n103 "$(kv107 "$AHE1_108" keys)")" -ge 1 ] && echo read)" "on|onoff|read" \
  "108-pre0c ai_hardware_expert reads on as the workers read it — the installed PluginConfig::read, the brain's own test; the test's control (an in-memory '1' on, '0' off) and $(kv107 "$AHE1_108" keys) settings read"

# ── pre1 — K on: 5.18.107's printed command, run as printed (M8 §3.1; map-cases pre1; production 1 Dec, before v10). ──
OK1_108="$(run_line108c "" "$KON107")"
check "$(rc108)|$(has "$OK1_108" '  quoted_no_prices_enabled = 1')|$(jv108 quoted_no_prices_enabled)|$(kvs108 sjv quoted_no_prices_enabled)" '0|yes|"1"|"1"' \
  "108-pre1 K on through $BV108's set_config, run as printed (107-7z's line): '  quoted_no_prices_enabled = 1', exit 0, '1' in kyc_config.json and in the store row"
# ── pre2 — v10: not plantable (M8 §3.2). v10's and v9's bytes are production's, in no file of this repository, and
# scripts/assistant-text-v10.sh refuses unless the saved text is v9; the RH107SECRET- text 107-pre5 planted stays — read here
# in both places by this rehearsal's reader, which is that reader's positive control (it reads a value it knows). SA reads it
# "not v10" (108-3q). ──
check "$(kvs108 ksha bot_custom_instructions)|$(kvs108 ssha bot_custom_instructions)" "${TX107:0:12}|${TX107:0:12}" \
  "108-pre2 the settings text is still the RH107SECRET- text 107-pre5 planted, in kyc_config.json and the store row (its sha256 prefix, never the text)"
echo "  note  RH-NOTE 108-pre2: v10 is not planted — its bytes are production's, in no file here, and scripts/assistant-text-v10.sh refuses unless the text is v9 (also production's); the RH107SECRET- text stays, so SA reads 'not v10' (108-3q) and v10's own branch is shown only by a reader control (M8 §3.2)"
# ── pre3 — Q on, as printed. ──
OQ3_108="$(run_line108c "" "$QON107")"
check "$(rc108)|$(has "$OQ3_108" '  connection_quote_enabled = 1')|$(jv108 connection_quote_enabled)|$(kvs108 sjv connection_quote_enabled)" '0|yes|"1"|"1"' \
  "108-pre3 Q on through $BV108's set_config, run as printed (107-7z's line): '  connection_quote_enabled = 1', exit 0, '1' in kyc_config.json and in the store row"
# ── pre4 — 5.18.107's --after-only (production's, after K, v10 and Q): master's close pass first (master106), then aft107,
# PASSED with steps 1–6 judged; its LK-AO names exactly K's and Q's switches, file and store row, as changed since 107-9a's
# deploy recorded them (K absent then — 107-8Rk' cleared it — Q absent). The text is 5.18.107's (S7's lk_ao), quoted as R7
# quotes 5.18.107's texts, its form counted in S7 here (the reading's control). ──
master106 "108-pre4a"
aft107 "108-pre4" PASSED $L2ON107
check "$(grep -cF "LK-AO the ladder's keys changed since the deploy (\${at:-?}): \$(lk_diff \"\$m\" \"\$(lk_map \"\$o\")\") — the operator's steps; now: " "$DEPLOY107")|$(lkao108 "$AFT107")" \
      "1|$(lkx108 quoted_no_prices_enabled connection_quote_enabled)" \
  "108-pre4' $BV108's LK-AO names exactly K's and Q's switches as changed since 107-9a's deploy, each in the file and the store row (S7's lk_diff list; W.1 '0' as recorded then)"
# ── pre5 — W.1 on, as printed (production: 1 Dec 07:00:06 UTC): the pin's wrapper, its switch tool's own SET line. ──
OW5_108="$(run_line108c "" "$W1ON107")"
check "$(rc108)|$(has "$OW5_108" 'SET ai_burst_merge_enabled = 1')|$(jv108 ai_burst_merge_enabled)|$(kvs108 sjv ai_burst_merge_enabled)" '0|yes|"1"|"1"' \
  "108-pre5 W.1 on through the wrapper, run as printed: 'SET ai_burst_merge_enabled = 1', exit 0, '1' in kyc_config.json and in the store row"
# ── pre6 — the final 5.18.107 --after-only (production, 1 Dec): PASSED, LK-AO naming exactly the three switches, file and
# store row; K, Q and W.1 '1' in both places (NS-G1's note in 108's --check reads them so); the quarantine's own --check
# after it, as A14 of every later deploy-mode run needs one begun after the last copy (M8 §1.2). ──
master106 "108-pre6a"
aft107 "108-pre6" PASSED $L2ON107
check "$(lkao108 "$AFT107")|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)" \
      "$(lkx108 ai_burst_merge_enabled connection_quote_enabled quoted_no_prices_enabled)|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"" \
  "108-pre6' $BV108's final --after-only, LK-AO: exactly the three switches changed since the deploy, each in the file and the store row; K, Q and W.1 '1' in kyc_config.json and the store row — production's state of 1 Dec"
qcheck106 "108-pre6\""

# ── pre7 — the interim tax sentences (owner, 11 Dec): scripts/tax-wording-now.sh run as the owner ran it (M8 §3.3), YES typed,
# never with git pull. First: the clone's copy and its PHP are the committed ones (108-0e read the checkout's), no deploy
# script runs by the tool's own pattern (read from the tool; its control, this rehearsal's own process, found by the same
# reading), no kept copy yet, the three keys unset in kyc_config.json, and the interim sentence's prefix the script's
# QF_INTERIM_SHA and the tool's own TW_NEW alike. The tool's texts are its own (quoted, each counted once in the tool). ──
TWN108="$REPO/scripts/tax-wording-now.sh"; KEPT108="$SALES104/tax-wording-kept.json"
TWPAT108="$(sed -nE "s/.*pgrep -f '([^']+)'.*/\1/p" "$TWN108" 2>/dev/null)"
PGC108="$(printf '%s/%s' "$(basename "$(dirname "$0")")" "$(basename "$0")" | sed 's/\./\\./g')"
QFS108="$(sv108e "$DEPLOY108" QF_INTERIM_SHA)"
TWS108="$(python3 -I -c 'import hashlib, re, sys
m = re.findall(r"^const TW_NEW\s*=\s*\"([^\"\\\\]*)\";$", open(sys.argv[1], encoding="utf-8").read(), re.M)
print(hashlib.sha256(m[0].encode("utf-8")).hexdigest()[:12] if len(m) == 1 else "unread:%d" % len(m))' "$REPO/scripts/tax-wording.php" 2>/dev/null)"
TWSAV108='== saved: the assistant uses the new sentence from its next reply =='; TWDONE108='All three already carry the new sentence: nothing to do.'
TW0_108="$(jv108 ai_fact_kit_taxes)|$(jv108 ai_fact_prices)|$(jv108 connection_quote_tax_line)"
check "$(for f108 in scripts/tax-wording-now.sh scripts/tax-wording.php; do git -C "$H108_ROOT" show "3302c88:$f108" 2>/dev/null | cmp -s - "$REPO/$f108" && echo same; done | paste -sd, -)|$(grep -c . <<<"$TWPAT108")|$(pgrep -f -- "$TWPAT108" | grep -c .)|$( [ "$(pgrep -f -- "$PGC108" | grep -c .)" -ge 1 ] && echo read)|$(grep -cF -- "$TWSAV108" "$TWN108")$(grep -cF -- "$TWDONE108" "$TWN108")|$( [ -e "$KEPT108" ] && echo kept || echo none)|$TW0_108|${#QFS108}|$( [ "$TWS108" = "$QFS108" ] && echo interim)" \
      "same,same|1|0|read|11|none|absent|absent|absent|12|interim" \
  "108-pre7-0 before the owner's command: the clone's tax-wording-now.sh and tax-wording.php the committed ones; no deploy script runs by the tool's own pattern (this rehearsal's own process found by the same reading); no kept copy yet; the three tax keys unset in kyc_config.json; the interim sentence's sha256 prefix the script's QF_INTERIM_SHA and the tool's own TW_NEW alike"
OTW7_108="$(run_line108c "YES" "cd $REPO && bash scripts/tax-wording-now.sh")"; RTW7_108="$(rc108)"
KS7_108="$(sha256sum < "$KEPT108" 2>/dev/null | cut -c1-16)"
check "$RTW7_108|$(has "$OTW7_108" "$TWSAV108")|$(stat -c %a "$KEPT108" 2>/dev/null)|$(python3 -I -c 'import json, sys
v = json.load(open(sys.argv[1], encoding="utf-8"))["values"]
print("n=%d unset=%d" % (len(v), sum(1 for x in v.values() if x is None)))' "$KEPT108" 2>/dev/null)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kvs108 ssha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)" \
      "0|yes|600|n=3 unset=3|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108" \
  "108-pre7 the interim tax sentences through scripts/tax-wording-now.sh as the owner ran it, YES typed: saved, exit 0; its kept copy mode 600 holding the three values as found — unset here; the three keys at the interim sentence's sha256 prefix $QFS108 in kyc_config.json and the store row"
echo "  note  RH-NOTE 108-pre7: the kept copy ($KEPT108) holds the sandbox's values, unset — production's were a 92- and a 79-byte text naming UCC, never planted here; the copy is swept at 108-10 (design §B.11)"
OTW7B_108="$(run_line108c "YES" "cd $REPO && bash scripts/tax-wording-now.sh")"
check "$(rc108)|$(has "$OTW7B_108" "$TWDONE108")|$(has "$OTW7B_108" "$TWSAV108")|$(sha256sum < "$KEPT108" 2>/dev/null | cut -c1-16)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)" \
      "0|yes|no|$KS7_108|$QFS108|$QFS108|$QFS108" \
  "108-pre7' the control: the same command again — 'nothing to do', exit 0, nothing saved, the kept copy unchanged, the three keys as the first run left them"

# ── pre8 — the archived plans (design §B.5; M8 §3.4 plant 1, production's state, persistent): the stand-in uCRM's base.json
# rewritten by asserted Python — its plans kept row for row, every other key as it was, mode 0600 kept, an atomic replace —
# with A {archived: true, isActive: true} and B {archived: 1}, each modelled on a base row (its periods: the prices 102 seeded
# and sweeps, so no new amount), each with an RH108SECRET- name; the two names into a 0600 NAMES108, never printed. Then
# u99_set. After pre6, so that 5.18.107's own QL and QC readings above read the catalogue they always read. ──
NAMES108="$SB/names108.pat"; PA108=1081; PB108=1082
PL0_108="$(q108 plans108 "$U99/base.json" 2>/dev/null)"; N0P108="$(kv107 "$PL0_108" rows)"
check "$(u99_state_102)|$( [ "$(n103 "$N0P108")" -ge 2 ] && echo read)|$(kv107 "$PL0_108" true)|$(kv107 "$PL0_108" other)|$(kv107 "$PL0_108" noflag)|$( [ -e "$NAMES108" ] && echo names || echo none)" \
      "base|read|0|0|$N0P108|none" \
  "108-pre8-0 the stand-in uCRM before the plant: its state its base; $N0P108 service plans read by this rehearsal's reader of SA's rule, none archived, every one with no flag at all (102's rows); no names file yet"
PW8_108="$(python3 -I - "$U99/base.json" "$NAMES108" "$PA108" "$PB108" <<'PY' 2>/dev/null
import json, os, secrets, sys
base, names, ia, ib = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4])
st = json.loads(open(base, 'rb').read().decode('utf-8'))
assert (os.stat(base).st_mode & 0o777) == 0o600, oct(os.stat(base).st_mode)
assert not os.path.exists(names), names
plans = st['plans']
assert isinstance(plans, list) and len(plans) >= 2 and all(isinstance(p, dict) for p in plans), 'plans'
ids = [p.get('id') for p in plans]
assert ia not in ids and ib not in ids and len(set(ids)) == len(ids), ids
assert all('archived' not in p and 'isActive' not in p for p in plans), 'flags'
na = 'RH108SECRET-Plan-Archived-' + secrets.token_hex(3)
nb = 'RH108SECRET-Plan-ArchivedOne-' + secrets.token_hex(3)
a = dict(plans[0], id=ia, name=na, archived=True, isActive=True)
b = dict(plans[1], id=ib, name=nb, archived=1)
fd = os.open(names, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600); os.write(fd, (na + '\n' + nb + '\n').encode('utf-8')); os.close(fd)
t = base + '.tmp108'
fd = os.open(t, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600); os.write(fd, json.dumps(dict(st, plans=plans + [a, b])).encode('utf-8')); os.close(fd)
os.replace(t, base)
chk = json.loads(open(base, 'rb').read().decode('utf-8'))
assert (os.stat(base).st_mode & 0o777) == 0o600 and not os.path.exists(t)
assert chk['plans'][:len(plans)] == plans and chk['plans'][len(plans):] == [a, b], 'rows'
assert {k: v for k, v in chk.items() if k != 'plans'} == {k: v for k, v in st.items() if k != 'plans'}, 'keys'
assert chk['plans'][-2]['archived'] is True and type(chk['plans'][-1]['archived']) is int and chk['plans'][-1]['archived'] == 1
print('added=2 rows=%d' % len(chk['plans']))
PY
)" || echo "pre108:base" >> "$SB/anchor-missing"
u99_set
PL8_108="$(q108 plans108 "$U99/state.json" 2>/dev/null)"
SV8_108="$(curl -s --noproxy '*' -H "X-Auth-App-Key: $APPKEY99" "$U99_URL/api/v2.1/service-plans?limit=500" 2>/dev/null | python3 -I -c 'import json, sys
r = json.load(sys.stdin); a = [x for x in r if isinstance(x, dict) and x.get("id") == int(sys.argv[1])]; b = [x for x in r if isinstance(x, dict) and x.get("id") == int(sys.argv[2])]
print("n=%d a=%s b=%s" % (len(r), "%r/%r" % (a[0].get("archived"), a[0].get("isActive")) if len(a) == 1 else "none", "%s:%r" % (type(b[0].get("archived")).__name__, b[0].get("archived")) if len(b) == 1 else "none"))' "$PA108" "$PB108" 2>/dev/null)"
check "$PW8_108|$(u99_state_102)|$PL8_108|$SV8_108|$(stat -c %a "$NAMES108" 2>/dev/null)|$(grep -c '^RH108SECRET-' "$NAMES108" 2>/dev/null)|$(grep -cFf "$NAMES108" "$U99/state.json" 2>/dev/null)" \
      "added=2 rows=$(( $(n103 "$N0P108") + 2 ))|base|rows=$(( $(n103 "$N0P108") + 2 )) true=1 trueids=$PA108 listed=1 other=1 otherids=$PB108 false=0 noflag=$N0P108 plans_500=0 nth=-|n=$(( $(n103 "$N0P108") + 2 )) a=True/True b=int:1|600|2|1" \
  "108-pre8 the archived plans planted (asserted: rows kept, every other key as it was, mode 0600, atomic): #$PA108 archived exactly true and isActive true, #$PB108 archived 1 — the stand-in serves $(( $(n103 "$N0P108") + 2 )) plans with the flags as planted, read by SA's rule (rh108q.py plans108) and over HTTP; the two RH108SECRET- names in a 0600 file, found in the stand-in's state (the control of every later 'none printed')"

# ── pre9 — the number range (M8 §2.7; design §C): proved free and taken by 108-infra before any stand-in was touched (build
# notes: it needs the sandbox, as R7's 107-infra j). Read again here, at S0, after 108-pre's own writes: the 100 numbers in
# the chain's names pattern and in phones108.txt, the 0600 forms file, RH108SECRET- in the names pattern; none of the range
# in the data folder, the records or the stand-in uCRM; the control, 106's range (the chain's own regex, RXC107), still found
# by the same reading. ──
NP9_108="$(for i108 in $(seq -w 0 99); do grep -qxF -- "${PR108:-unset}$i108" "$NAMES104" 2>/dev/null && echo x; done | grep -c .)"
NF9_108="$(for i108 in $(seq -w 0 99); do grep -qxF -- "${PR108:-unset}$i108" "$R108/phones108.txt" 2>/dev/null && echo x; done | grep -c .)"
ND9_108="$( [ -n "${RX108:-}" ] && grep -rlaE "$RX108" "$DATA" "$PD/data" "$RECS" "$U99" 2>/dev/null | wc -l | tr -d ' ')"
NDC9_108="$(grep -rlaE "$RXC107" "$DATA" 2>/dev/null | wc -l | tr -d ' ')"
check "$( [ -n "${PR108:-}" ] && [ -n "${RX108:-}" ] && echo set)|$NP9_108|$NF9_108|$ND9_108|$( [ "$(n103 "$NDC9_108")" -ge 1 ] && echo read)|$(stat -c %a "${FORMS108:-/nonexistent}" 2>/dev/null)|$(grep -cxF 'RH108SECRET-' "${NM108F:-/nonexistent}" 2>/dev/null)" \
      "set|100|100|0|read|600|1" \
  "108-pre9 108's own numbers (${PR108:-?}<NN>, 108-infra's) read again at S0: all 100 in the names pattern and in phones108.txt, the forms file 0600, RH108SECRET- in the names pattern; none in the data folder, the records or the stand-in uCRM after 108-pre's writes — 106's range found there by the same reading ($NDC9_108 file(s))"

# ── pre10 — PERSONA measured (QD23; design §B.1, §B.2; M8 §4.2). The SCRIPT'S OWN persona_state, cut from DEPLOY108 with its
# PERSONA_PHP (from the line PERSONA_PHP="$(cat <<'PHP' to the function's closing brace; every boundary a registered text,
# both docker exec lines among them), run as the script runs it: through the stand-in docker as the book's owner, with
# IN_CONTAINER and the data folder as the script derives them (ucrm.json names no pluginDataDir here, so <plugins>/.<plugin>-
# data, PDD104_IN), a fresh MAP_SALT, under the rehearsal's clock as run108c runs the script. Its roots as the script makes
# them: git archive of CHK_PARTS — the script's own line, registered — at 771a3c1 (BASE_ROOT) and at the pin with the two
# tests it adds (PIN_ROOT), root's, a+rX. Four comparisons, BASE_ROOT against: (a) PIN_ROOT — A10's form, PERSONA_SIGNATURE;
# (a') the pin's whole tree, as 5.18.108 is installed — R16's form, which the one PERSONA_SIGNATURE must also be, so (a) and
# (a') must read the same; (b) the installed tree, 771a3c1 now — RB's form, PERSONA_RB_SIGNATURE; (n) the negative control,
# a copy of BASE_ROOT whose brain appends a line to every prompt (an asserted edit), which must read every case differing.
# The state it reads is production's now (pre10-0); the PHP is read through the same exec path. ──
check "$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kv107 "$(ahe108)" ahe)|$(kvs108 ksha bot_custom_instructions)|$(live)" \
      "\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|$QFS108|$QFS108|$QFS108|on|${TX107:0:12}|$P107" \
  "108-pre10-0 the state PERSONA reads: K, Q and W.1 '1' in the file and the store row, the interim tax sentences, ai_hardware_expert on, the RH107SECRET- settings text, $P107 serving"
PFRAG108="$(python3 -I - "$DEPLOY108" "$(qtv108 pphpo108)" "$(qtv108 phpend108)" "$(qtv108 pstate108)" "$(qtv108 pexa108)" "$(qtv108 pexb108)" <<'PY' 2>/dev/null
import sys
src, opn, end, head, ea, eb = sys.argv[1:7]
s = open(src, encoding='utf-8').read()
assert s.count('\n' + opn + '\n') == 1, 'open'
i = s.index('\n' + opn + '\n') + 1
assert s.count(end) == 1, 'end'
j = s.index(end, i)
assert s[i:j].count('\nPHP\n') == 0, 'an earlier PHP line'          # the heredoc's first closing line is the registered one
k = j + len(end) - len('persona_state() {')
assert s[k:].startswith(head), 'head'                               # nothing between the heredoc's close and the function
e = s.index('\n}\n', k)
frag = s[i:e + 3]
fn = frag[frag.index(head):]
body = frag[len(opn) + 1:frag.index('\nPHP\n)"\n')]
assert fn.count(ea) == 1 and fn.count(eb) == 1, 'exec lines'
assert body.count('\n') > 20 and 'promptPreview' in body and '\nPHP\n' not in body, 'body'
sys.stdout.write(frag)
PY
)" || echo "pre108:persona-cut" >> "$SB/anchor-missing"
PLG108="$(sv108e "$DEPLOY108" PLUGIN)"; P10D108="$H108/persona108"; rm -rf "$P10D108"; mkdir -p "$P10D108/base" "$P10D108/pin" "$P10D108/neg"
CHKP108="$(qtv108 chkparts108)"; CHKP108="${CHKP108#CHK_PARTS=\"}"; CHKP108="${CHKP108%\"}"
for v108 in PLUGIN LOCK_TEST MAIN; do CHKP108="${CHKP108//\$$v108/$(sv108e "$DEPLOY108" "$v108")}"; done
read -r -a CHKA108 <<< "$CHKP108"
P10A108="$( { git -C "$REPO" archive "$B108F" "${CHKA108[@]}" > "$P10D108/base.tar" && tar --no-same-owner -xf "$P10D108/base.tar" -C "$P10D108/base" && echo base; } 2>/dev/null)|$( { git -C "$REPO" archive "$P108F" "${CHKA108[@]}" "$PLG108/$(sv108e "$DEPLOY108" AP_TEST)" "$PLG108/$(sv108e "$DEPLOY108" LEGAL_TEST)" > "$P10D108/pin.tar" && tar --no-same-owner -xf "$P10D108/pin.tar" -C "$P10D108/pin" && echo pin; } 2>/dev/null)"
rm -f "$P10D108/base.tar" "$P10D108/pin.tar"
P10B108="$P10D108/base/$PLG108"; P10P108="$P10D108/pin/$PLG108"; P10N108="$P10D108/neg/$PLG108"
cp -a "$P10B108" "$P10D108/neg/" 2>/dev/null
P10E108="$(python3 -I - "$P10N108/lib/DishNetAiBrain.php" <<'PY' 2>/dev/null
import sys
f = sys.argv[1]
s = open(f, encoding='utf-8').read()
a = '        return $this->buildSystemPrompt($context);\n'
b = '        return $this->buildSystemPrompt($context) . "\\nRH108SECRET-persona-control";\n'
assert s.count(a) == 1 and s.count(b) == 0, s.count(a)
t = s.replace(a, b, 1)
assert t.count(b) == 1 and t.count(a) == 0 and len(t) == len(s) - len(a) + len(b)
open(f, 'w', encoding='utf-8').write(t)
print('neg')
PY
)" || echo "pre108:persona-neg" >> "$SB/anchor-missing"
chmod -R a+rX "$P10D108"; chmod 755 "$P10D108"
bs108() { sha256sum < "$1" 2>/dev/null | cut -c1-16; }                                                          # bs108 FILE — its sha256 prefix
gs108() { git -C "$REPO" show "$1:$P/lib/DishNetAiBrain.php" 2>/dev/null | sha256sum | cut -c1-16; }            # gs108 COMMIT — the brain's, from Git
PO108="$(owner104)"; PSALT108="$(od -An -N24 -tx1 /dev/urandom | tr -d ' \n')"
pers108() {   # pers108 BASE OTHER — the script's own persona_state, run as the script runs it (above)
  env PATH="$SB/datebin:$SB/bin:$PATH" LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" DB_OWNER="$PO108" CONTAINER=ucrm \
      IN_CONTAINER="$IN_CONTAINER" PDD_IN="$PDD104_IN" MAP_SALT="$PSALT108" \
      bash -c "$PFRAG108"$'\n''persona_state "$1" "$2"' pers108 "$1" "$2" 2>/dev/null
}
pshape108() {   # pshape108 LINE [neg] — persona_state's line read: ok (cases=N, same + differs = N, control=same, base-ignores=no);
                # with neg, caught (same=0, all N differ, control=differs, base-ignores=no); else what it read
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
check "$( [ -n "$PFRAG108" ] && echo cut)|$( [ "${#CHKA108[@]}" -ge 1 ] && case "$CHKP108" in *'$'*) echo unexpanded ;; *) echo parts ;; esac)|$P10A108|$P10E108|$(php -l "$P10N108/lib/DishNetAiBrain.php" >/dev/null 2>&1 && echo lint)|$(bs108 "$P10B108/lib/DishNetAiBrain.php")|$(bs108 "$P10P108/lib/DishNetAiBrain.php")|$(bs108 "$H108/pin/$P/lib/DishNetAiBrain.php")|$(bs108 "$PD/lib/DishNetAiBrain.php")|$( [ "$(gs108 "$B108F")" != "$(gs108 "$P108F")" ] && echo changed)|$( [ -e "$H108/pin/$P/assets/shop/network.json" ] && [ ! -e "$P10P108/assets/shop/network.json" ] && echo shapes)|$(setpriv --reuid "${PO108%%:*}" --regid "${PO108#*:}" --clear-groups -- sh -c 'test -r "$1" && test -r "$2" && test -r "$3" && echo readable' _ "$P10B108/lib/DishNetAiBrain.php" "$P10P108/lib/DishNetAiBrain.php" "$P10N108/lib/DishNetAiBrain.php" 2>/dev/null)|$(dk104 exec ucrm php -r '$u=@json_decode((string)@file_get_contents($argv[1]),true); echo rtrim((string)($u["pluginDataDir"]??""),"/");' "$IN_CONTAINER/ucrm.json" </dev/null)|$( [ -f "$PD/ucrm.json" ] && [ -f "$DATA/plugin.sqlite3" ] && [ "$PDD104_IN" = "$(dirname "$IN_CONTAINER")/.$P-data" ] && echo pdd)|$(case "$PO108" in 0:*|'') echo "owner:$PO108" ;; *:*) echo owner ;; *) echo "owner:$PO108" ;; esac)" \
      "cut|parts|base|pin|neg|lint|$(gs108 "$B108F")|$(gs108 "$P108F")|$(gs108 "$P108F")|$(gs108 "$B108F")|changed|shapes|readable||pdd|owner" \
  "108-pre10a the measurement's means: the script's own PERSONA_PHP and persona_state cut from it; CHK_PARTS as the script states it, its names expanded from the script; the roots as the script makes them — 771a3c1's and the pin's (with its two tests), each brain Git's own; the pin's whole tree and the installed 771a3c1 likewise, the whole tree carrying files the script's copy does not (two shapes); the negative control's brain edited once and still PHP; every root readable by the book's owner; the data folder as the script derives it (no pluginDataDir in ucrm.json); the owner not root"
PSA108="$(pers108 "$P10B108" "$P10P108")"; PSR108="$(pers108 "$P10B108" "$H108/pin/$P")"
PSB108="$(pers108 "$P10B108" "$IN_CONTAINER")"; PSN108="$(pers108 "$P10B108" "$P10N108")"
check "$(pshape108 "$PSA108")|$( [ "$PSA108" = "$PSR108" ] && echo a10r16 || echo "r16:$PSR108")|$(pshape108 "$PSB108")|$(pshape108 "$PSN108" neg)" "ok|a10r16|ok|caught" \
  "108-pre10 PERSONA measured by the script's own persona_state on production's state now: A10's form (771a3c1 against the pin's copy) $PSA108 — its controls holding (control=same base-ignores=no); R16's form (against the pin's whole tree, as installed) the same, so one PERSONA_SIGNATURE serves both; RB's form (against the installed 771a3c1) $PSB108, its controls holding; the negative control (a brain that changes every prompt) caught: every case differs"
PV108="$(env PATH="$SB/datebin:$SB/bin:$PATH" docker exec -u "$PO108" ucrm php -r 'echo PHP_VERSION;' 2>/dev/null </dev/null)"
PHPS108="$(for d108 in /usr/local/sbin /usr/local/bin /usr/sbin /usr/bin /sbin /bin; do ls -1d "$d108"/php[0-9]* 2>/dev/null; done | xargs -r readlink -f 2>/dev/null | grep -E '/php[0-9]+\.[0-9]+$' | LC_ALL=C sort -u | paste -sd' ' -)"
PROD108="$(python3 -I - "$H108_ROOT/wip/derive-5.18.108/partT.py" <<'PY' 2>/dev/null
import ast, re, sys
v = {t.id: n.value.value for n in ast.parse(open(sys.argv[1], encoding='utf-8').read()).body if isinstance(n, ast.Assign)
     for t in n.targets if getattr(t, 'id', '') == 'PERSONA_PROV' and isinstance(n.value, ast.Constant)}
m = re.findall(r'production runs PHP ([0-9]+\.[0-9]+\.[0-9]+)', v.get('PERSONA_PROV', ''))
print(m[0] if len(m) == 1 else '')
PY
)"
PHPTXT108="$PV108 — no PHP ${PROD108%.*} in the rehearsal's container (${PHPS108// /, } only; the stand-in docker runs the host's php); production runs $PROD108"
check "$(case "$PV108" in 8.3.[0-9]*) echo 8.3 ;; *) echo "php:$PV108" ;; esac)|$(tr ' ' '\n' <<<"$PHPS108" | grep -c "/php${PV108%.*}\$")|$( [ -n "$PROD108" ] && tr ' ' '\n' <<<"$PHPS108" | grep -c "/php${PROD108%.*}\$")" "8.3|1|0" \
  "108-pre10' the PHP the measurement ran on, read through the same exec path: $PV108 — 8.3.x, its binary among those the stand-in's PATH holds ($PHPS108), none of production's ${PROD108%.*} (partT's own record: production runs $PROD108) — a changed container is said, never absorbed (design §B.2)"
if [ -z "$MEASURE108" ]; then
  # the record run: the committed script carries the measurement, and partT records it — both read here, never typed
  PT10_108="$(python3 -I - "$H108_ROOT/wip/derive-5.18.108/partT.py" <<'PY' 2>/dev/null
import ast, sys
v = {}
for n in ast.parse(open(sys.argv[1], encoding='utf-8').read()).body:
    if isinstance(n, ast.Assign):
        for t in n.targets:
            if getattr(t, 'id', '') in ('PERSONA', 'PERSONA_MEASURED_PHP'):
                v[t.id] = ast.literal_eval(n.value)
p = v.get('PERSONA', {})
print('%s|%s|%s' % (p.get('PERSONA_SIGNATURE', '?'), p.get('PERSONA_RB_SIGNATURE', '?'), v.get('PERSONA_MEASURED_PHP', '?')))
PY
)"
  check "$PSA108|$PSB108|$PHPTXT108" "$(sv108e "$DEPLOY108" PERSONA_SIGNATURE)|$(sv108e "$DEPLOY108" PERSONA_RB_SIGNATURE)|$(cut -d'|' -f3- <<<"$PT10_108")" \
    "108-pre10\" the record run's cross-check: the measurement is what the committed $F108 pins — PERSONA_SIGNATURE and PERSONA_RB_SIGNATURE — and the PHP text partT recorded"
  check "$PT10_108" "$PSA108|$PSB108|$PHPTXT108" "108-pre10\"' partT's PERSONA holds the same two values and the same PHP text (the derivation's record, read with Python's ast)"
fi
rm -rf "$P10D108"
check "$( [ -e "$P10D108" ] && echo left || echo gone)" "gone" "108-pre10* the measuring roots removed, the negative control's brain with them"
echo "  note  RH-NOTE PERSONA (for the derivation's record): PERSONA_SIGNATURE=\"$PSA108\" PERSONA_RB_SIGNATURE=\"$PSB108\" PERSONA_MEASURED_ON=\"$P108F\" PERSONA_MEASURED_PHP=\"$PHPTXT108\" — measured with K, Q and W.1 on in the file and the store row, the interim tax sentences, ai_hardware_expert on (QD23, QD31)$( [ -n "$MEASURE108" ] && { [ "$PSA108|$PSB108" = "$(sv108e "$DEPLOY108" PERSONA_SIGNATURE)|$(sv108e "$DEPLOY108" PERSONA_RB_SIGNATURE)" ] && echo "; the interim build's carried values hold: partT changes no line of the script" || echo "; the interim build's carried values do NOT hold: partT records these, and the derivation changes both lines and their provenance"; })"
if [ -n "$MEASURE108" ]; then
  echo
  echo "RESULT: $PASS passed, $FAILN failed — of them $FAIL_PRE108 before $V108's own sections (the earlier rehearsals' chain), $(( FAILN - FAIL_PRE108 )) since"
  echo "MEASURE ONLY — not a record of $V108's rehearsal"
  [ "$FAILN" = "$FAIL_PRE108" ]; exit $?
fi

# ── pre11 — a 5.18.108 --check on this state: GO (map-cases pre11). Every reading through a registered text (design §B.9),
# rendered with this rehearsal's own values — never the script's — where the script's text holds a variable: MG-G1 present
# (its checksum the ledger's own, read by rh108q.py), QF-G2 passing 092 over and no negative-control line (5.18.107's,
# retired by QD5 — the same reading finds it in 5.18.107's own runs); NS-G1's ok and its three notes (K, Q and W.1 as found,
# in the order the script's own reader lists them; the readers; no YES setting); SA's settings text, StaffJobsGate, the
# archived plans by id (A's in the plans note, B's in the capitals), SA-G1 ok on the pin's two kits' plans (SA_KITS, the
# pin's catalogue alike); A10 ok — the cross-check of pre10's measurement. No plant name in the output. A13's lines kept. ──
SATV108="$(sv108e "$DEPLOY108" SA_TXT_V10)"
SAK108="$(python3 -I -c 'import re, sys
m = re.findall(r"(?:^|; )SA_KITS=([0-9]+)(?=;|$)", open(sys.argv[1], encoding="utf-8").read(), re.M)
print(m[0] if len(m) == 1 else "unread:%d" % len(m))' "$DEPLOY108" 2>/dev/null)"
KITS108="$(git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null | python3 -I -c 'import json, sys
d = json.load(sys.stdin); it = d.get("items") if isinstance(d, dict) else None
print(sum(1 for i in it if isinstance(i, dict) and i.get("kind") == "kit" and isinstance(i.get("plan"), str) and i["plan"].strip()) if isinstance(it, list) else "unread")' 2>/dev/null)"
NSFK108="$(qtv108 nsfkeys108 | grep -oE "'[a-z_]+'" | tr -d "'" | paste -sd' ' -)"
NSFM108="$(for k108 in $NSFK108; do printf '%s in k, s; ' "$k108"; done | sed 's/; $//')"   # ns_say's rendering of key:k+s,… (the script's ns_say)
fresh108; O11_108="$(run108c --check)"; T11_108="$(last108)"; A13P11_108="$(a13keep108 "108-pre11" "$O11_108")"   # kept for reading, and judged just below
check "$A13P11_108" "held" \
  "108-pre11a A13 on this --check: its four retry-job readings kept in \$R108/a13/108-pre11, master's locks held in each (design §B.10: a locks=dropped here is a FAIL, never re-run)"
CK11_108="$(sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; kv107 "$(q108 ledgerx "$DATA/plugin.sqlite3" 2>/dev/null)" cks092)"
check "$(checkgo108 "$O11_108")" "yesnono0|0|0|samekey|0" \
  "108-pre11 a $V108 --check on production's state now (S0, before its snapshot): GO — stage A holds, exit 0; nothing changed (no backup, no state file, the LK key as it was)"
check "$( [ "${#CK11_108}" = 16 ] && echo read)|$(okline "$O11_108" MG-G1 "$(qtr108 mg1a108 '${MIG107_LAST_MD5:0:16}' "$CK11_108")" "$(qtr108 mg1b108 '$EXPECTED_VERSION' "$V108")")|$(okline "$O11_108" QF-G2 "$(qtr108 qfg2108 '$BASELINE_VERSION' "$BV108")")|$(grep -cF -- "$(qtv108 neg092108)" <<<"$O11_108")|$( [ "$(grep -lF -- "$(qtv108 neg092108)" "$R107"/run-*.txt 2>/dev/null | grep -c .)" -ge 1 ] && echo read107)" \
      "read|yes|yes|0|read107" \
  "108-pre11a MG-G1: the copy's ledger holds 092 whole, its checksum the ledger's own ($CK11_108…), $V108 adding no migration and no boot applying 092 again; QF-G2 passes 092 over (no line logged); no 'negative control (092)' line — 5.18.107's, retired (QD5), which the same reading finds in 5.18.107's own runs"
check "$(okline "$O11_108" NS-G1 "$(qtv108 nsok108)")|$(noteline "$O11_108" NS-G1 "$(qtr108 nsfnote108 '$c' NS-G1)$(qtr108 nsfon108 '$(ns_say "$f")' "$NSFM108")")|$(noteline "$O11_108" NS-G1 "$(qtr108 nsread108 '$c' NS-G1 '$(qf_kv "$o" nsread)' 'fees:0,full:0,feesrow:0,qip:1,cq:1,bm:1')")|$(noteline "$O11_108" NS-G1 "$(qtr108 nsyes108 '$( [ "$t" = "-" ] && echo "none set" || ns_say "$t")' "$(qtr108 echo:noneset108)")")|$(wc -w <<<"$NSFK108" | tr -d ' ')" \
      "yes|yes|yes|yes|3" \
  "108-pre11b NS-G1: quote_fees_enabled and connection_quote_full_enabled off in all four places; K's, Q's and W.1's switches as found — on in k and s, reported, never judged ($NSFM108); the pin's readers: Part QF's off, K's, Q's and W.1's on (fees:0,full:0,feesrow:0,qip:1,cq:1,bm:1); no YES setting set"
check "$(noteline "$O11_108" SA "$(qtv108 satxt108)$(qtr108 echo:satxto108 '$SA_TXT_V10' "$SATV108")$(qtv108 sarow108)$(qtr108 echo:sarowo108)$(qtr108 satail108 '$BASELINE_VERSION' "$BV108" '$EXPECTED_VERSION' "$V108")")|$(noteline "$O11_108" SA "$(qtr108 sajg108 '$EXPECTED_VERSION' "$V108")")|$(noteline "$O11_108" SA "$(qtv108 saplans108)$(qtr108 saplanst108 '$BASELINE_VERSION' "$BV108" '$rows' "$(kv107 "$PL8_108" rows)" '$ids' "$(kv107 "$PL8_108" trueids)" '$li' "$(kv107 "$PL8_108" listed)" '$t' "$(kv107 "$PL8_108" true)")$(qtr108 sanoflag108 '$nf' "$(kv107 "$PL8_108" noflag)")")|$(noteline "$O11_108" SA "$(qtr108 saother108 '$(kv "$o" otherids)' "$(kv107 "$PL8_108" otherids)" '$ot' "$(kv107 "$PL8_108" other)")")|$(okline "$O11_108" SA-G1 "$(qtr108 sag1108 '$SA_KITS' "$SAK108" '$t' "$(kv107 "$PL8_108" true)")")|$( [ "$SAK108" = "$KITS108" ] && [ "$(n103 "$KITS108")" -ge 1 ] && echo kits)" \
      "yes|yes|yes|yes|yes|kits" \
  "108-pre11c SA: the settings text 'not v10' as the workers read it and in the store row — a plain note (QD17); StaffJobsGate reads Uganda; the plans by id — #$PA108 archived exactly true and in the plan list today, the rest with no flag; #$PB108 in capitals, archived in another form (QD18, QD34); SA-G1 ok on the pin's $KITS108 kits' plans (SA_KITS $SAK108, the pin's catalogue alike)"
check "$(okline "$O11_108" A10 "$(qtr108 a10108 '$BASELINE_VERSION' "$BV108")")|$(grep -cFf "$NAMES108" <<<"$O11_108")|$(grep -c 'RH108SECRET-' <<<"$O11_108")|$(grep -cFf "$NAMES108" "$U99/state.json" 2>/dev/null)" "yes|0|0|1" \
  "108-pre11d A10 ok: the pin builds exactly $BV108's prompt on this configuration — pre10's measurement holds in the script itself; the plants' names in no line of the output (control: the same reading finds them in the stand-in's state)"
# ── pre11e — SA asks uCRM nothing of its own (design §B.12; map-cases pre11). A 5.18.107 --check cannot be the control here: with
# 5.18.107 serving, 5.18.107's --check stops at once (S7: "--check is stage A before a deploy"). So the control is 5.18.108's
# own --check with SA's stage taken out — a weakened copy, its anchor the sa_stage call (registered) — whose service-plans
# requests, by method, keys and client in order (rh108q.py planreq108 over the stand-in's requests.log), must be the
# --check's exactly; that the weakening bit, by SA's lines absent from it. PLANREQ108 is kept for 108-3n (§B.12's N). ──
anc108 sacall108 "$(qtv108 sacall108)" '  :   # rh108: SA'"'"'s stage taken out (108-pre11e: SA asks uCRM nothing of its own)'
fresh108; mutant108 pre11e-nosa sacall108 -- --check; A13P11E_108="$(a13keep108 "108-pre11e" "${MUT108:-}")"
PLANREQ108="$(q108 planreq108 "$R108/ucrm/run-$T11_108.req" 2>/dev/null)"; PRQM108="$(q108 planreq108 "$R108/ucrm/run-${MUTT108:-none}.req" 2>/dev/null)"
check "$( [ "$(n103 "$(kv107 "$PLANREQ108" n)")" -ge 1 ] && echo read)|$( [ "$PLANREQ108" = "$PRQM108" ] && echo same || echo "differs:$PRQM108")|$(checkgo108 "${MUT108:-}")|$(noteline "${MUT108:-}" SA "$(qtr108 sajg108 '$EXPECTED_VERSION' "$V108")")|$(okline "${MUT108:-}" SA-G1)|$(grep -cFf "$NAMES108" <<<"${MUT108:-}")" \
      "read|same|yesnono0|0|0|samekey|0|no|no|0" \
  "108-pre11e SA adds no uCRM request: the --check's service-plans requests ($PLANREQ108) exactly those of a copy with SA's stage taken out, which is GO too and carries none of SA's lines (the weakening bit)"
# ── pre11f — A14 reads 5.18.107's copy time (build notes, part 3; review 4, C-pre11-A14). PC11_108 is the copy time the
# script takes: the latest COPY_AT in $RECS/dnb-5.18.107's state file or beside it — 5.18.107's own record, linked at
# pre0d — re-read here by the script's rule (COPY_AT= lines, digits only, the largest). A14's ok line on pre11's --check
# must name it, as utc_of renders it, as the copy the quarantine's --check began after, and A14's "no copy time" note must
# be absent: the clause is that note's positive control in the same state, the two being the script's two branches. The
# control on the control: the same --check with DNB_PREV_OUT at an empty folder of this rehearsal's own takes the other
# branch — GO, the note naming that folder's state file, the ok line without the copy — so the absent note is a reading
# that bites. The folder is only read, and stays empty. ──
PC11_108="$(for pf11_108 in "$RECS/dnb-$BV108/state-$BV108.env" "$RECS/dnb-$BV108/state-$BV108.env".prev-*; do [ -f "$pf11_108" ] && sed -n 's/^COPY_AT=//p' "$pf11_108"; done 2>/dev/null | grep -xE '[0-9]+' | sort -n | tail -1)"
PCU11_108="$(date -u -d "@${PC11_108:-none}" +%Y-%m-%dT%H:%M:%SZ 2>/dev/null)"   # utc_of's form (deploy :2723)
PE11_108="$R108/case/108-pre11f/prev-empty"; mkdir -p "$PE11_108"
fresh108; O11F_108="$(run108c --env "DNB_PREV_OUT=$PE11_108" --check)"; a13keep108 "108-pre11f" "$O11F_108" >/dev/null
check "$( [ "$(n103 "$PC11_108")" -ge 1 ] && [ -n "$PCU11_108" ] && echo read)|$(okline "$O11_108" A14 "$(qtr108 a14prev108 '$BASELINE_VERSION' "$BV108" '$(utc_of "$PREV_COPY")' "$PCU11_108")")|$(noteline "$O11_108" A14 "$(qtr108 a14none108 '$BASELINE_VERSION' "$BV108")")|$( [ -d "$PE11_108" ] && find "$PE11_108" -mindepth 1 2>/dev/null | grep -c .)|$(checkgo108 "$O11F_108")|$(noteline "$O11F_108" A14 "$(qtr108 a14none108 '$BASELINE_VERSION' "$BV108")$PE11_108/state-$BV108.env")|$(okline "$O11F_108" A14)|$(okline "$O11F_108" A14 "$(qtr108 a14prev108 '$BASELINE_VERSION' "$BV108" '$(utc_of "$PREV_COPY")' "$PCU11_108")")" \
      "read|yes|no|0|yesnono0|0|0|samekey|0|yes|yes|no" \
  "108-pre11f A14 on pre11's --check reads $BV108's copy time through pre0d's link: its ok line says the quarantine's --check began after $BV108's copy ($PCU11_108 — COPY_AT $PC11_108, the latest in $RECS/dnb-$BV108's state file or beside it), and no 'no copy time' note; the control on the control, the same --check with DNB_PREV_OUT at an empty folder (empty after it): GO, A14's note naming that folder's state file, its ok line without the copy"

# ── pre12 — the snapshot (design §F, S0; M8 §2.5): snap108 — the book with its store row, the data folder and the vault (dsnap104
# pre108), migration.log and the settings files by sha256, and, new, the stand-in uCRM's base.json and state.json; read back
# the same. Its control: the stand-in's state moved by its own writer (u99_set) is named by snapeq108, and put back reads the
# same again. ──
snap108
check "$(snapeq108)|$( [ -d "$R104/dsnap/pre108/data" ] && echo snap)" "same|snap" \
  "108-pre12 the snapshot every reset108 returns to (S0): the book and the data folder by 104's dsnap104, migration.log, the settings files and the stand-in uCRM's base and state by sha256 — read back the same"
u99_set 'plans_500=true'; SN12_108="$(snapeq108)"; u99_set
check "$(case "$SN12_108" in *state.json*) echo seen ;; *) echo "missed:$SN12_108" ;; esac)|$(snapeq108)|$(u99_state_102)|$(q108 plans108 "$U99/state.json" 2>/dev/null)" "seen|same|base|$PL8_108" \
  "108-pre12' the snapshot's control: the stand-in's state moved by its own writer is named (state.json), and put back by u99_set the snapshot reads the same, the plans as planted"
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-1, 108-2, 108-3 — stage A on production's state now (design §F step 2: S0 → S0; map-cases 108-1 to 108-3, as the
# script words them: where a map and the script differ, the script is right). Every case is a run that stops in stage A, a
# --check, or a deploy refused once DEPLOY is typed (NS-B1, LK-B1): none copies. Each plant is kept first and put back
# before the next — a plugin file, migration.log and plugin.log in STK108; rh108-seed.php's in KEEP108; rh107-seed.php's
# forms of 092 (partial, checksum, rename: map-cases 2d–2f, its existing ops) in KEEP107; the settings-file fixtures in
# NSK107. Every text a case expects of the script is a registered quoted text (design §B.9; the keys p4.*, each counted in
# the script at 108-0q), rendered with this rehearsal's own values where the script's line holds a variable: qtr108 (part 3),
# and here pf108 (a printf format) and qtc108 (a display variable's assignment); the few texts of 5.18.107's own tools
# (set_config's saved line) are quoted as 108-pre quotes them. Every weakened copy's anchor is a registered text of count 1
# (anc108). The section ends in S0 by reset108, asserted again in its own closing check (108-3z).
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-1. BASE_DIFFERS and the put-back paragraph, both new in $V108: a part-way tree refused at stage A in each mode and its paragraph read whole — tools/set_config.php the pin's, $BV108's beside another file, edited by hand; the manifest; each tree planted and put back =="
# What 108-1 to 108-3 call beyond part 1's lists — from 108-infra, 108-pre and the chain — said here once, before any plant.
for f108 in nogo108 checkgo108 quiet108 went108 run108c run_line108c last108 rc108 fresh108 tidy108 mutant108 anc108 weak108 \
            ancc108 csb1run108 hold108 reset108 snapeq108 LEFT108 installed108 a13keep108 seedk108 sd108 kept108 boot108 ledger108 \
            ledgerx108 log108 bookdig108 logsha108 jv108 js108 kvs108 lkx108 qtr108 qtv108 uplans108 ureq108 digest108 LOGW108 \
            pinroot108 states108 backups108 keysum108 rbset108 kv108 fxs107 fxb107 fxsh107 nskept107 seedk107 sd107 kept107 \
            pinroot107 mstamp107 fnow104 owner104 u99_set u99_state_102 sd106 data94 live inst_ver has okline noteline n103 tag106; do
  declare -F "$f108" >/dev/null || { echo "refusing: 108-1 to 108-3 need $f108(), which neither an earlier part nor the chain defined"; exit 2; }
done
for v108 in KOFF107 KON107 TX107 NSK107 TZ7_107 AN108 KEEP108 PL8_108 PA108 PB108 SAK108 NSFK108 PLANREQ108 SATV108 NAMES108 \
            PIN092MD5_108 PIN092SHA108 CHANGED108 PDD104_IN IN_CONTAINER OUT108 STATE108 B108 B108F BV108 V108 P108 P108F P107 \
            REPO PD DATA U99 P H108 R108 SB DEPLOY108 DEPLOY107 AFTER94 RECS WEB_OK PLUGIN_BASE SALES104 REPORT104 CLKPRE104 CLKF104; do
  [ -n "${!v108:-}" ] || { echo "refusing: 108-1 to 108-3 need $v108, which neither an earlier part nor the chain set"; exit 2; }
done

# ── 108-1's to 108-3's own helpers ──────────────────────────────────────────────────────────────────────────────────────
STK108="$R108/stk"; mkdir -p "$STK108"; chmod 700 "$STK108"   # a plugin file, migration.log or plugin.log kept before a plant (R7's STK107 one release on)
pk108() {   # pk108 TAG FILE — FILE kept first (cp -p: its bytes, owner, mode and time — or its absence), before a plant
  rm -f "${STK108:?}/${1:?}" "${STK108:?}/${1:?}.absent"; printf '%s\n' "$2" > "$STK108/$1.path"
  if [ -e "$2" ]; then cp -p "$2" "$STK108/$1"; else : > "$STK108/$1.absent"; fi
}
pb108() {   # pb108 TAG — the file put back as kept (taken away where it was absent), the keep removed: same, or what differs
  local f r; f="$(cat "$STK108/$1.path" 2>/dev/null)"; [ -n "$f" ] || { echo "nokeep:$1"; return 1; }
  if [ -e "$STK108/$1.absent" ]; then rm -f -- "${f:?}"; if [ -e "$f" ]; then r=present; else r=same; fi
  else cp -p "$STK108/$1" "$f"
    if cmp -s "$STK108/$1" "$f" && [ "$(stat -c '%u:%g:%a' "$STK108/$1")" = "$(stat -c '%u:%g:%a' "$f")" ]; then r=same; else r=differs; fi; fi
  rm -f "${STK108:?}/${1:?}" "${STK108:?}/${1:?}.absent" "${STK108:?}/${1:?}.path"; echo "$r"
}
stk108() { find "$STK108" -mindepth 1 2>/dev/null | wc -l | tr -d ' '; }   # what STK108 still keeps: 0 once every plant is put back
pf108() {   # pf108 KEY ARG… — a registered printf format of the script's (single-quoted there, its ' written '"'"'), rendered as
            # printf prints it: each %s the next ARG, exactly as many ARGs as it holds; a format holding another conversion, an
            # escape or a "$" is not one this reads — the harness's own fault: anchor-missing, and a marker that matches nothing
  local k="$1" t; shift
  t="$(qtv108 "$k")" || { printf '<pf108 %s unregistered>' "$k"; return 1; }
  python3 -I - "$t" "$@" <<'PY' 2>/dev/null || { echo "pf108:$k" >> "$SB/anchor-missing"; printf '<pf108 %s unrendered>' "$k"; return 1; }
import sys
t, a = sys.argv[1].replace("'\"'\"'", "'"), sys.argv[2:]
parts = t.split('%s')
assert len(parts) - 1 == len(a), (len(parts) - 1, len(a))
assert all('%' not in p and '\\' not in p and '$' not in p for p in parts), 'another conversion, an escape or a $'
sys.stdout.write(parts[0] + ''.join(x + p for x, p in zip(a, parts[1:])))
PY
}
qtc108() {  # qtc108 KEY PLACEHOLDER VALUE… — a registered display-variable assignment (NAME="…", one line of the script) rendered
            # as bash assigns it: each PLACEHOLDER ($NAME or $( … ), written as the script writes it, each found in it) replaced by
            # its VALUE, and the double quotes' own escapes (\$ \" \\ \`) undone in the script's text alone; a placeholder not in
            # it, or a $ or ` left unescaped, is the harness's own fault: anchor-missing, and a marker that matches nothing
  local k="$1" t; shift
  t="$(qtv108 "$k")" || { printf '<qtc108 %s unregistered>' "$k"; return 1; }
  python3 -I - "$t" "$@" <<'PY' 2>/dev/null || { echo "qtc108:$k" >> "$SB/anchor-missing"; printf '<qtc108 %s unrendered>' "$k"; return 1; }
import re, sys
t, a = sys.argv[1], sys.argv[2:]
m = re.fullmatch(r'[A-Z][A-Z0-9_]*="(.*)"', t, re.S)
assert m and a and len(a) % 2 == 0, 'one assignment, placeholder and value pairs'
t = m.group(1)
ph = dict(zip(a[0::2], a[1::2]))
assert len(ph) == len(a) // 2 and all(p.startswith('$') and t.count(p) >= 1 for p in ph), 'a placeholder not in it'
seg = re.split('(' + '|'.join(re.escape(p) for p in sorted(ph, key=len, reverse=True)) + ')', t)
out = []
for i, x in enumerate(seg):
    if i % 2:
        out.append(ph[x])
        continue
    assert not re.search(r'(?<!\\)[$`]', x), 'an unescaped $ or ` left'
    out.append(re.sub(r'\\([$`"\\])', r'\1', x))
sys.stdout.write(''.join(out))
PY
}
stopblk108() { awk -v s="$(qtv108 inf108.stopp)" -v e="$(qtv108 inf108.nochg)" '!f && index($0, s) == 1 { f = 1 } f { print } f && $0 == e { exit }' <<<"$1"; }   # stopblk108 OUTPUT — the stop's block, its "  STOP: " line to the "Nothing was changed" line after it
six108() { awk -v s="$(qtv108 inf108.stopp)" 'index($0, s) == 1 { f = 1 } f && /^      / { n++ } END { print n + 0 }' <<<"$1"; }   # six108 OUTPUT — the six-space (command) lines the stop's block holds
blkcmp108() {   # blkcmp108 GOT WANT — same, or the first line that differs, where, and a few characters of each (the script's own output)
  python3 -I -c 'import sys
a, b = sys.argv[1].split("\n"), sys.argv[2].split("\n")
if a == b:
    print("same"); sys.exit(0)
i = next((i for i in range(min(len(a), len(b))) if a[i] != b[i]), min(len(a), len(b)))
g = a[i] if i < len(a) else "<none>"; w = b[i] if i < len(b) else "<none>"
j = next((k for k in range(min(len(g), len(w))) if g[k] != w[k]), min(len(g), len(w)))
print("line%d@%d:got[%s]want[%s]" % (i + 1, j, g[max(0, j - 24):j + 40], w[max(0, j - 24):j + 40]))' "$1" "$2"
}
line108() {   # line108 LINE — a command line as a summary printed it, run as run_line108c runs it (its environment, under the clock), with
              # nothing typed and none of the run bookkeeping: the ACTION of a held run, while the held run owns the run counter, its
              # exit-status files and the stand-ins' records (run_line108c would take them over). Its output; its exit status
  env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT108" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 \
      DN_DATA_DIR="$DATA" PLUGIN_BASE="$PLUGIN_BASE" DNB_SALES_LOG_DIR="$SALES104" DNB_REPORT_DIR="$REPORT104" LD_PRELOAD="$CLKPRE104" \
      RH104_CLOCK_FILE="$CLKF104" RH106_TOUCH=1 bash -c "$1" </dev/null 2>&1
}

# ── 108-1-0 the entry: S0, as 108-pre's snapshot left it — read once here; each later "as at S0" is against these ──
D0_108="$(data94)"; B0_108="$(bookdig108)"; L0_108="$(logsha108)"; LX0_108="$(ledgerx108)"; DG0_108="$(digest108)"; DGR0_108="$(dgr108)"; OK0_108="$(kv108 "$(log108)" ok)"
check "$(live)|$(inst_ver)|$(installed108 "$B108F")|$(sha256sum < "$PD/migrations/092_wa_no_ai.sql" | cut -c1-64)|$(snapeq108)|$(kv108 "$LX0_108" mig092)|$(kv108 "$LX0_108" sc092)|$(kv108 "$LX0_108" obj092)|$(kept108)|$(kept107)|$(nskept107)|$(stk108)|$(LEFT108)|$(u99_state_102)|$( [ "${#B0_108}" = 16 ] && [ "${#L0_108}" = 16 ] && [ "${#DG0_108}" = 16 ] && echo read)|${DGR0_108#*:}" \
      "$P107|$BV108|0|$PIN092SHA108|same|1|5/5|5|0|0|0|0|none|base|read|-:k" \
  "108-1-0 the entry, S0 (108-pre's end): $P107 ($BV108) serving, every file $V108 changes $BV108's, 092 on disk at the pin's sha256 and whole in the book (its ledger row, its _schema_checks row 5/5, its five objects), the snapshot's files as taken, nothing kept in any keep folder, no trigger armed, the stand-in uCRM at its base; the book's digest, migration.log's and every ladder and \$X key's read — no place unread (dgr108: unread -, its undecodable control k; review 5, V-2)"
# The words and the commands pb_para prints, from the registered texts (each the script's own line, counted at 108-0q): the
# K/Q wording by the tools reading (pb_para's ws), the reading as said (pb_word), "cannot be read" (stage A: no LK reading
# yet), the container, and the six commands — owner_cmds' two offs and two repairs, QF_RESTORE_CMD and PUTBACK_CMD — as their
# lines assign them, with the values the script reads: the book's owner (owner104, the script's own stat), the data folder
# as it derives it (no pluginDataDir in ucrm.json: PDD104_IN, 108-pre10a), the pin, the baseline, this run's folder (LOGW108).
# p4.stopfmt, p4.putshow and p4.pbqw are ties: the stop's own frame, PUTBACK_CMD's line, and the restore printed while no
# rb_pre108 reading exists — the shape this composition relies on, each counted at 108-0q.
PBWS108="$(qtv108 p4.pbws)"; PBW108="$(qtv108 p4.pbword)"
PBSRUN108="$(sed -nE 's/^.* pin\) ws="([^"]+)" ;;.*$/\1/p' <<<"$PBWS108")"; PBSREF108="$(sed -nE 's/^.* base\) ws="([^"]+)" ;;.*$/\1/p' <<<"$PBWS108")"
PBSMAY108="$(sed -nE 's/^.*\*\) ws="([^"]+)" ;;.*$/\1/p' <<<"$PBWS108")"
PBWPIN108="$(sed -nE 's/^.* pin\) printf "([^"]+)" ;;.*$/\1/p' <<<"$PBW108")"; PBWBASE108="$(sed -nE 's/^.* base\) printf "%s([^"]+)" .*$/\1/p' <<<"$PBW108")"
PBWNEI108="$(sed -nE "s/^.* neither\\) printf '([^']+)' ;;.*\$/\\1/p" <<<"$PBW108")"
PBKQNO108="$(sed -nE 's/^.*\|\| echo "([^"]+)"\)"$/\1/p' <<<"$(qtv108 p4.pbkq)")"
CTR108="$(sed -nE 's/^CONTAINER="\$\{UCRM_CONTAINER:-([^}]+)\}"$/\1/p' <<<"$(qtv108 p4.container)")"; OWN108="$(owner104)"
lwn108() { sed -nE 's/^.*\$\(LOGW ([a-z0-9_-]+)\)"$/\1/p' <<<"$(qtv108 "$1")"; }   # lwn108 KEY — the name a registered assignment's LOGW logs under
cmd108() {   # cmd108 KEY — the command a registered display-variable assignment holds, as the script assigns it here
  local n; n="$(lwn108 "$1")"
  case "$1" in
    p4.fulloff|p4.feesoff) qtc108 "$1" '$DB_OWNER' "$OWN108" '$PDD_IN' "$PDD104_IN" '$IN_CONTAINER' "$IN_CONTAINER" '$CONTAINER' "$CTR108" "\$(LOGW $n)" "$(LOGW108 "$n")" ;;
    p4.fullrep|p4.feesrep) qtc108 "$1" '$REPO' "$REPO" '$EXPECTED_PLUGIN_COMMIT' "$P108" '$PLUGIN' "$P" '$DB_OWNER' "$OWN108" '$CONTAINER' "$CTR108" '$PDD_IN' "$PDD104_IN" "\$(LOGW $n)" "$(LOGW108 "$n")" ;;
    p4.restcmd) qtc108 "$1" '$REPO' "$REPO" "\$(LOGW $n)" "$(LOGW108 "$n")" ;;
    p4.putcmd) qtc108 "$1" '$REPO' "$REPO" '$BASELINE_COMMIT' "$B108" "\$(LOGW $n)" "$(LOGW108 "$n")" ;;
    *) echo "cmd108:$1" >> "$SB/anchor-missing"; printf '<cmd108 %s>' "$1" ;;
  esac
}
CFOFF108="$(cmd108 p4.fulloff)"; CQOFF108="$(cmd108 p4.feesoff)"; CFREP108="$(cmd108 p4.fullrep)"; CQREP108="$(cmd108 p4.feesrep)"
CREST108="$(cmd108 p4.restcmd)"; CPUT108="$(cmd108 p4.putcmd)"
check "$( [ -n "$PBSRUN108" ] && [ -n "$PBSREF108" ] && [ -n "$PBSMAY108" ] && [ "$PBSRUN108" != "$PBSREF108" ] && [ "$PBSREF108" != "$PBSMAY108" ] && echo ws)|$( [ -n "$PBWPIN108" ] && [ -n "$PBWBASE108" ] && [ -n "$PBWNEI108" ] && echo words)|$( [ -n "$PBKQNO108" ] && echo kq)|$(case "$OWN108" in [0-9]*:[0-9]*) echo owner ;; *) echo "owner:$OWN108" ;; esac)|$( [ -n "$CTR108" ] && echo container)|$(for c108 in "$CFOFF108" "$CQOFF108" "$CFREP108" "$CQREP108" "$CREST108" "$CPUT108"; do case "$c108" in ''|'<'*) echo x ;; esac; done | grep -c .)|$(printf '%s\n' "$CFOFF108" "$CQOFF108" "$CFREP108" "$CQREP108" "$CREST108" "$CPUT108" | sort -u | grep -c .)" \
      "ws|words|kq|owner|container|0|6" \
  "108-1-0' the put-back paragraph's words and commands read from the script's own registered lines: three distinct wordings by set_config's reading, the reading's words, 'cannot be read' for a stage-A refusal, the container ($CTR108), the book's owner ($OWN108), and the six commands it prints — two offs, two repairs, QD25's restore, the put-back — rendered as their lines assign them, each distinct"
check "$(for f108 in tools/set_config.php webhook.php manifest.json; do tr ' ' '\n' <<<"$CHANGED108" | grep -cxF -- "$f108"; done | paste -sd, -)|$(for f108 in tools/set_config.php webhook.php manifest.json; do git -C "$REPO" cat-file -e "$B108F:$P/$f108" 2>/dev/null && [ "$(sha256sum < "$(pinroot108)/$f108" | cut -c1-64)" = "$(git -C "$REPO" show "$P108F:$P/$f108" | sha256sum | cut -c1-64)" ] && [ "$(git -C "$REPO" show "$B108F:$P/$f108" | sha256sum | cut -c1-64)" != "$(git -C "$REPO" show "$P108F:$P/$f108" | sha256sum | cut -c1-64)" ] && echo x; done | grep -c .)" \
      "1,1,1|3" \
  "108-1-0'' tools/set_config.php, webhook.php and manifest.json each a file $V108 changes (the script's EXPECTED_CHANGED, Git's delta): $BV108 has each, and the pin's tree in the sandbox each as Git has it at $P108 — the plants below are Git's own bytes"
pbx108() {   # pbx108 KIND DIFFERS READING [WS] — the block the script prints when stage A refuses a part-way tree, from "  STOP: " to
             # "Nothing was changed", composed from the registered texts: KIND dep, mv or rb (BASE_DIFFERS in a deploy or --check,
             # --move-list-only, --rollback) or mf (the manifest says $V108); DIFFERS the files it names; READING pin, base or
             # neither — tools/set_config.php by sha256 (pb_tool) — and WS the wording of the two switches' lines (by default the
             # script's own for that reading; a weakened copy's is given). Stage A reads no key, so both switches' lines print
  local kind="$1" dif="$2" rd="$3" ws="${4:-}" w l1 tl k l
  case "$rd" in pin) w="$PBWPIN108" ;; base) w="${B108:0:7}$PBWBASE108" ;; *) w="$PBWNEI108" ;; esac
  [ -n "$ws" ] || case "$rd" in pin) ws="$PBSRUN108" ;; base) ws="$PBSREF108" ;; *) ws="$PBSMAY108" ;; esac
  case "$kind" in
    dep) l1="$(qtr108 p4.bdl1 '$BASE_DIFFERS' "$dif" '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108" '$PUTBACK_HAZARD' "$(qtv108 p4.hazard)")"; tl=p4.putdep ;;
    mv) l1="$(qtr108 p4.bdmv '$BASE_DIFFERS' "$dif" '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108" '$PUTBACK_HAZARD' "$(qtv108 p4.hazard)")"; tl=p4.putmv ;;
    rb) l1="$(qtr108 p4.bdrb '$BASE_DIFFERS' "$dif" '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108" '$PUTBACK_HAZARD' "$(qtv108 p4.hazard)")"; tl=p4.putrb ;;
    mf) l1="$(qtr108 p4.mfl1 '$BASELINE_COMMIT' "$B108" '$EXPECTED_VERSION' "$V108" '$PUTBACK_HAZARD' "$(qtv108 p4.hazard)")"; tl=p4.putdep ;;
    *) l1="<pbx108 $kind>"; tl=p4.putdep ;;
  esac
  printf '%s\n' "$(qtv108 inf108.stopp)$l1" "" "$(pf108 p4.pbhead "$OUT108" "${B108:0:7}" "$w")"
  for k in connection_quote_full_enabled quote_fees_enabled; do
    printf '%s\n' "$(pf108 p4.pbkey "$k" "$PBKQNO108" "$BV108" "$ws")"
    if [ "$k" = connection_quote_full_enabled ]; then printf '      %s\n' "$CFOFF108"; else printf '      %s\n' "$CQOFF108"; fi
    l="$(pf108 p4.pbsaved "$k")"; [ "$k" = connection_quote_full_enabled ] || l="$l$(qtv108 p4.pbfeesref)"
    if [ "$ws" = "$PBSRUN108" ]; then printf '%s\n' "$l"
    else
      printf '%s\n' "$l$(pf108 p4.pbrep "$V108")"
      if [ "$k" = connection_quote_full_enabled ]; then printf '      %s\n' "$CFREP108"; else printf '      %s\n' "$CQREP108"; fi
      printf '%s\n' "$(pf108 p4.pbrepsaved "$k")"
    fi
  done
  printf '%s\n' "$(pf108 p4.pbrest "$V108" "$BV108")" "      $CREST108" "$(qtv108 p4.pbkb)$(pf108 p4.pbpre)$(qtr108 "$tl" '$BASELINE_VERSION' "$BV108" '$PUTBACK_SHOW' '')" \
                "      $CPUT108" "$(qtv108 inf108.nochg)"
}
PBSW108="$(python3 -I -c 'import re, sys
m = re.fullmatch(r"(.* pin\) ws=)(\"[^\"]+\")( ;; base\) ws=)(\"[^\"]+\")( ;; .*)", sys.argv[1])
print(m.group(1) + m.group(4) + m.group(3) + m.group(2) + m.group(5) if m else "")' "$PBWS108")"   # the wording's weakened copy: the pin's and the baseline's words swapped

# ── 1a — tools/set_config.php the pin's (a part-way copy that replaced it): the deploy stops at BASE_DIFFERS before any
# question, nothing changed; the reading the pin's, both off commands worded as running, no refusal sentence and no repair.
# Its weakened copy swaps the pin's and the baseline's words: it prints the repair here, and none on 1b's tree — caught on both. ──
pk108 t108-1a "$PD/tools/set_config.php"; cp -p "$(pinroot108)/tools/set_config.php" "$PD/tools/set_config.php"
D94_108="$(data94)"; fresh108; O1A108="$(run108c)"; X1A108="$(pbx108 dep " tools/set_config.php" pin)"
nogo108 "108-1a tools/set_config.php the pin's: the deploy refused at BASE_DIFFERS (NO-GO, exit 1), never the question, nothing changed" "$(head -n1 <<<"$X1A108")" "$O1A108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1A108")" "$X1A108")|$(grep -cF -- "$(pf108 p4.pbrep "$V108")" <<<"$O1A108")|$(grep -cxF -- "      $CFREP108" <<<"$O1A108"),$(grep -cxF -- "      $CQREP108" <<<"$O1A108")|$(six108 "$O1A108")" \
      "same|0|0,0|4" \
  "108-1a' its block line for line as composed from the script's own texts: the NO-GO naming tools/set_config.php, PUTBACK_HAZARD ('copies $BV108's files and counts nothing'); pb_para pre — the tools reading 'the pin's', each switch 'cannot be read' and 'it runs:' with its off command alone, connection_quote_full_enabled first, the fees line refused until the first has saved; no refusal sentence, no repair; QD25's restore alone, the stage-A sentence; then PUTBACK_CMD alone — four command lines, each on its own"
anc108 pbswap108 "$PBWS108" "$PBSW108"
mutant108 w108-1a-swap pbswap108 --
check "$(blkcmp108 "$(stopblk108 "$MUT108")" "$(pbx108 dep " tools/set_config.php" pin "$PBSREF108")")|$(grep -cxF -- "      $CFREP108" <<<"$MUT108"),$(grep -cxF -- "      $CQREP108" <<<"$MUT108")|$MUTRC108" \
      "same|1,1|1" "108-1a-w a weakened copy swapping the pin's and $BV108's set_config wordings words the pin's set_config 'is refused (unmanaged)' and prints both repairs over this tree — caught (the script prints none)"
check "$(pb108 t108-1a)|$(installed108 "$B108F")|$(data94)" "same|0|$D0_108" "108-1a* put back: tools/set_config.php $BV108's again (bytes, owner, mode), every file $BV108's, the data as at S0"
# ── 1b — tools/set_config.php the baseline's, another file mixed (webhook.php the pin's): the reading $BV108's, each off command
# worded 'is refused (unmanaged)' beside the refusal sentence and the repair, each its own command; the weakened copy prints
# no repair over the same tree — caught. ──
pk108 t108-1b "$PD/webhook.php"; cp -p "$(pinroot108)/webhook.php" "$PD/webhook.php"
D94_108="$(data94)"; fresh108; O1B108="$(run108c)"; X1B108="$(pbx108 dep " webhook.php" base)"
nogo108 "108-1b webhook.php the pin's, set_config $BV108's: the deploy refused at BASE_DIFFERS, nothing changed" "$(head -n1 <<<"$X1B108")" "$O1B108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1B108")" "$X1B108")|$(grep -cF -- "$(pf108 p4.pbrep "$V108")" <<<"$O1B108")|$(grep -cxF -- "      $CFREP108" <<<"$O1B108"),$(grep -cxF -- "      $CQREP108" <<<"$O1B108")|$(six108 "$O1B108")" \
      "same|2|1,1|6" \
  "108-1b' its block line for line: the NO-GO naming webhook.php; the tools reading '${B108:0:7}'s'; each switch 'it is refused (unmanaged):', its off command alone, then 'A refusal changes nothing and saves nothing' and $V108's own set_config from the release commit, each switch's repair alone with its saved line; QD25's restore; PUTBACK_CMD — six command lines, each on its own"
mutant108 w108-1b-swap pbswap108 --
check "$(blkcmp108 "$(stopblk108 "$MUT108")" "$(pbx108 dep " webhook.php" base "$PBSRUN108")")|$(grep -cxF -- "      $CFREP108" <<<"$MUT108"),$(grep -cxF -- "      $CQREP108" <<<"$MUT108")|$MUTRC108" \
      "same|0,0|1" "108-1b-w the same weakened copy over this tree words $BV108's set_config 'runs' and prints no repair — caught (the script prints both)"
check "$(pb108 t108-1b)|$(installed108 "$B108F")|$(data94)" "same|0|$D0_108" "108-1b* put back: webhook.php $BV108's again, every file $BV108's, the data as at S0"
# ── 1c — tools/set_config.php edited by hand (one line appended, RH108SECRET-): neither; 'it may be refused', with the repair ──
pk108 t108-1c "$PD/tools/set_config.php"; printf '\n// RH108SECRET- an edit by hand (108-1c)\n' >> "$PD/tools/set_config.php"
D94_108="$(data94)"; fresh108; O1C108="$(run108c)"; X1C108="$(pbx108 dep " tools/set_config.php" neither)"
nogo108 "108-1c tools/set_config.php edited by hand: the deploy refused at BASE_DIFFERS, nothing changed" "$(head -n1 <<<"$X1C108")" "$O1C108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1C108")" "$X1C108")|$(grep -cxF -- "      $CFREP108" <<<"$O1C108"),$(grep -cxF -- "      $CQREP108" <<<"$O1C108")" "same|1,1" \
  "108-1c' its block line for line: the tools reading 'neither (an edit by hand)', each switch 'it may be refused:' with its off command, the refusal sentence and the repair beside it"
check "$(pb108 t108-1c)|$(installed108 "$B108F")|$(data94)" "same|0|$D0_108" "108-1c* put back: tools/set_config.php $BV108's again"
# ── 1d, 1f — over 1a's tree: --rollback (the record names $B108: nothing to roll back, and it changes nothing here) and
# --move-list-only (Q-G1: nothing read), each with the same paragraph, the reading the pin's ──
pk108 t108-1d "$PD/tools/set_config.php"; cp -p "$(pinroot108)/tools/set_config.php" "$PD/tools/set_config.php"
D94_108="$(data94)"; RS0_108="$(rbset108)"; fresh108; O1D108="$(run108c --rollback)"; X1D108="$(pbx108 rb " tools/set_config.php" pin)"
nogo108 "108-1d the rollback over 1a's tree: stopped (exit 1), nothing changed" "$(head -n1 <<<"$X1D108")" "$O1D108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1D108")" "$X1D108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 p4.rbnote '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108")" <<<"$O1D108")|$(( $(rbset108) - RS0_108 ))" \
      "same|1|0" "108-1d' the rollback first notes $B108 already serving (nothing to roll back), then refuses the part-way tree — 'this command rolls back only a deploy the record shows, so it changes nothing here' — with the same paragraph (pb_para pre) and PUTBACK_CMD alone, line for line; no rollback record written"
D94_108="$(data94)"; fresh108; O1F108="$(run108c --move-list-only)"; X1F108="$(pbx108 mv " tools/set_config.php" pin)"
nogo108 "108-1f --move-list-only over 1a's tree: NO-GO (Q-G1), nothing changed" "$(head -n1 <<<"$X1F108")" "$O1F108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1F108")" "$X1F108")" "same" \
  "108-1f' --move-list-only: NO-GO (Q-G1) in its carried form — nothing was read and nothing was changed — with the same paragraph and PUTBACK_CMD alone, line for line"
check "$(pb108 t108-1d)|$(installed108 "$B108F")|$(data94)" "same|0|$D0_108" "108-1d* put back: tools/set_config.php $BV108's again"
# ── 1e — the manifest says $V108 (the pin's manifest.json), the record still $B108: refused before BASE_DIFFERS, the paragraph
# beside it, the reading $BV108's set_config ──
pk108 t108-1e "$PD/manifest.json"; cp -p "$(pinroot108)/manifest.json" "$PD/manifest.json"
check "$(inst_ver)|$(live)" "$V108|$P107" "108-1e0 the pin's manifest.json installed over $BV108's (Git's bytes): the installed manifest says $V108, the record still $P107"
D94_108="$(data94)"; fresh108; O1E108="$(run108c)"; X1E108="$(pbx108 mf "" base)"
nogo108 "108-1e the manifest says $V108: the deploy refused, nothing changed" "$(head -n1 <<<"$X1E108")" "$O1E108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1E108")" "$X1E108")|$(has "$O1E108" "$(head -n1 <<<"$(pbx108 dep " manifest.json" base)")")" "same|no" \
  "108-1e' 'the installed manifest says $V108: a copy of $V108 that did not complete', with the paragraph (set_config $BV108's: refused, with the repair) and PUTBACK_CMD alone, line for line — this stop comes before BASE_DIFFERS, which is never printed"
check "$(pb108 t108-1e)|$(inst_ver)|$(installed108 "$B108F")|$(data94)" "same|$BV108|0|$D0_108" "108-1e* put back: manifest.json $BV108's again"
check "$(installed108 "$B108F")|$(inst_ver)|$(live)|$(stk108)|$(data94)|$(snapeq108)|$(ancc108)" "0|$BV108|$P107|0|$D0_108|same|0|$(ls "$AN108"/*.a 2>/dev/null | grep -c .)|-" \
  "108-1z S0 again: every file $BV108's, $P107 serving, nothing kept, the data and the snapshot's files as at S0; every anchor so far the script's own text, found once, its replacement different (the control of the controls)"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-2 — MG-G1: 092 present and whole, or a refusal (root docs/77 §QF.15.3 QD3–QD5; map-cases 108-2). Each plant a FIXTURE
# (no writer makes these states), the book kept first and put back; H1 (.noboot107) armed wherever a boot of $BV108's runner
# would apply 092 again or run it over the objects, so each plant holds through its run — asserted after every one.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-2. MG-G1 (QD3–QD5): 092 present and whole, or a refusal that changes nothing — absent and the remedy as worded, objects without a ledger row, some objects, a partial 092, other bytes, a renamed table; QF-G2's pairing and its trial copy the second floor =="
MGA108="$(qtr108 mg1a108 '${MIG107_LAST_MD5:0:16}' "${PIN092MD5_108:0:16}")"; MGB108="$(qtr108 mg1b108 '$EXPECTED_VERSION' "$V108")"   # MG-G1's ok line, before and after its time
MGNO108="$(t="$(qtv108 p4.mgnot)"; printf '%s' "${t%%: the book*}:")"   # both MG-G1 refusals' common head
iso108() { date -u -d "@$1" +%Y-%m-%dT%H:%M:%S 2>/dev/null || echo unread; }   # iso108 EPOCH — the ledger's applied_at as the mg reading writes it (UTC, T)
mgat108() {   # mgat108 OUTPUT — the time MG-G1's ok line says 092 was applied at, or none
  local l; l="$(grep -F -- "$(qtv108 inf108.okp)$MGA108" <<<"$1" | head -n1)"; [ -n "$l" ] || { echo none; return 0; }
  l="${l#*"$MGA108"}"; printf '%s' "${l%%"$MGB108"*}"
}
mgo108() {   # mgo108 OUTPUT — the reading ("$o") an MG-G1 refusal names, cut at the registered texts' own "($o)", or none
  python3 -I -c 'import sys
out, stp = sys.argv[1], sys.argv[2]
pre = [stp + t[:t.index("($o)") + 1] for t in sys.argv[3:]]
for l in out.split("\n"):
    for p in pre:
        if l.startswith(p):
            r = l[len(p):]
            print(r[:r.index(")")] if ")" in r else "unclosed"); sys.exit(0)
print("none")' "$1" "$(qtv108 inf108.stopp)" "$(qtv108 p4.mgnot)" "$(qtv108 p4.mgabs)" 2>/dev/null || echo unread
}
nb108() { if [ "$1" = on ]; then : > "$SB/web/.noboot107"; chmod 644 "$SB/web/.noboot107"; else rm -f "${SB:?}/web/.noboot107"; fi; }   # nb108 on|off — H1 (.noboot107): the stand-in answers 503 and boots nothing
# ── 2a — present and whole (S0): GO; MG-G1's ok line names the ledger's own applied_at; QF-G2 passes 092 over; the file and
# the store row agree on every LK key (the control 3c's one disagreement reads against). No MG_G1= is written by any mode —
# QD5 retired 5.18.107's writer; the same reading finds it in 5.18.107's own script. ──
fresh108; O2A108="$(run108c --check)"; T2A108="$(last108)"; a13keep108 "108-2a" "$O2A108" >/dev/null
AT2A108="$(mgat108 "$O2A108")"
check "$(checkgo108 "$O2A108")|$(okline "$O2A108" MG-G1 "$MGA108$AT2A108$MGB108")|$( [ "$AT2A108" = "$(iso108 "$(kv108 "$LX0_108" at092)")" ] && echo ledger)|$(okline "$O2A108" QF-G2 "$(qtr108 qfg2108 '$BASELINE_VERSION' "$BV108")")|$(grep -cF -- "$(qtv108 neg092108)" <<<"$O2A108")|$( [ "$(grep -lF -- "$(qtv108 neg092108)" "$R107"/run-*.txt 2>/dev/null | grep -c .)" -ge 1 ] && echo read107)|$(noteline "$O2A108" LK-G1 "$(pf108 p4.lkdis -)")" \
      "yesnono0|0|0|samekey|0|yes|ledger|yes|0|read107|yes" \
  "108-2a 092 present and whole (S0): GO, nothing changed; MG-G1's ok line — its checksum, 5 of 5, its five objects — names the ledger's own applied_at ($AT2A108, this rehearsal's reader's); QF-G2 passes 092 over, no line logged; no 'negative control (092)' line — $BV108's, retired (QD5): $V108's script holds none (108-0q), the script's static truth, and the same reading finds it in $BV108's own runs; LK-G1: file and store disagree on no key"
check "$(grep -cF -- "$(qtv108 p4.mgg1w)" "$DEPLOY108")|$(grep -cF -- "$(qtv108 p4.mgca2w)" "$DEPLOY108")|$( [ "$(grep -cF -- "$(qtv108 p4.mgg1w)" "$DEPLOY107")" -ge 1 ] && [ "$(grep -cF -- "$(qtv108 p4.mgca2w)" "$DEPLOY107")" -ge 1 ] && echo read107)|$(states108)" "0|0|read107|0" \
  "108-2a' MG_G1= and MG_CA2_SEEN= are written by no line of $V108's script (QD5) — the same reading finds 5.18.107's writers in its own script — and the --check left no state file"
# ── 2b — absent (rh108-seed ledger092 absent: the five objects dropped, the two rows deleted, the book kept first), H1 armed
# so no boot of $BV108's runner applies it again during the run: MG-G1's "open the plugin in uCRM once", nothing changed, and
# the plant held. Its weakened copy (the stop made a no-op) reaches QF-G2's pairing instead — caught. ──
nb108 on
X2B108="$(seedk108 "$(pinroot108)" ledger092 l108-2b '"what":"absent"')"
check "$(sd108 "$X2B108" fixture)|$(sd108 "$X2B108" kept)|$(sd108 "$X2B108" mig092)|$(sd108 "$X2B108" sc)|$(sd108 "$X2B108" objects)|$(sd108 "$X2B108" table)|$(ledger108)|$(logsha108)" \
      "1|book|0|missing|0/5|0|mig092=0 wa_no_ai=none|$L0_108" "108-2b0 092 absent, a FIXTURE: its five objects dropped, its _schema_checks row and ledger row deleted, the book kept first; migration.log untouched; H1 armed (no boot)"
RD2B108="$(sed -nE 's/^"(.*)"\)$/\1/p' <<<"$(qtv108 p4.mgabslab)")"   # the reading the script's own case takes as absent
D94_108="$(data94)"; fresh108; O2B108="$(run108c --check)"; a13keep108 "108-2b" "$O2B108" >/dev/null
nogo108 "108-2b MG-G1 refuses 092 absent: 'its code has not opened this book yet … Open the plugin in uCRM once, then run this again', naming its reading, nothing changed" \
  "$(qtv108 inf108.stopp)$(qtr108 p4.mgabs '$o' "$RD2B108" '$BASELINE_VERSION' "$BV108")" "$O2B108" "$D94_108" "$P107"
check "$(mgo108 "$O2B108")|$(ledger108)|$(logsha108)" "$RD2B108|mig092=0 wa_no_ai=none|$L0_108" "108-2b' the reading named is the one the script's own case takes as absent; after the run 092 is still absent and migration.log unchanged: the plant held — no boot during the run"
MGABSW108="$(python3 -I -c 'import sys; a = sys.argv[1]; i = a.index("stop \""); print("MG_G1=absent; : " + a[i + 5:])' "$(qtv108 p4.mgabsa)")"
anc108 mgabs108 "$(qtv108 p4.mgabsa)" "$MGABSW108"
mutant108 w108-2b-mg mgabs108 -- --check; a13keep108 "108-2b-w" "$MUT108" >/dev/null
check "$(has "$MUT108" "$(qtv108 inf108.stopp)$MGNO108")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtv108 p4.qfg2no)")|$(has "$MUT108" "$(qtr108 p4.qfg2pair '${MG_G1:-not-read}' absent)")|$MUTRC108|$(ledger108)" \
      "no|yes|yes|1|mig092=0 wa_no_ai=none" "108-2b-w a weakened copy whose absent branch sets MG_G1=absent and stops nothing: no MG-G1 refusal, and QF-G2 stops on its pairing (MG-G1:absent) — caught (the script stops at MG-G1's own words); the live book untouched (the trial is on a copy)"
# ── 2b′ — the remedy as worded: H1 disarmed, the plugin opened once (boot108: $BV108's runner on the live book) — 092 applied
# again, one OK line logged, a later applied_at; the --check GO, naming that time. Then the plant's keep put back (the book
# as kept — moved since: the boot changed it) and reset108 (migration.log's added line goes with the snapshot). ──
nb108 off
BT2B108="$(boot108 "108-2b-remedy")"; LX2B108="$(ledgerx108)"
check "$BT2B108|$(kv108 "$LX2B108" mig092)|$(kv108 "$LX2B108" sc092)|$(kv108 "$LX2B108" obj092)|$( [ "$(n103 "$(kv108 "$LX2B108" at092)")" -gt "$(n103 "$(kv108 "$LX0_108" at092)")" ] && echo later)|$(( $(n103 "$(kv108 "$(log108)" ok)") - $(n103 "$OK0_108") ))" \
      "booted|1|5/5|5|later|1" "108-2b'0 'open the plugin once': one boot of the installed store ($BV108's runner) applies 092 again — one ledger row, its _schema_checks row 5/5, its five objects, a later applied_at — and logs one OK line"
fresh108; O2BB108="$(run108c --check)"; a13keep108 "108-2b-remedy" "$O2BB108" >/dev/null
check "$(checkgo108 "$O2BB108")|$(okline "$O2BB108" MG-G1 "$MGA108$(iso108 "$(kv108 "$LX2B108" at092)")$MGB108")|$(mgat108 "$O2BB108" | grep -cxF -- "$AT2A108")" \
      "yesnono0|0|0|samekey|0|yes|0" "108-2b' the remedy as worded holds: the --check GO, MG-G1 whole, naming the new applied_at — never S0's"
U2B108="$(seedk108 "$(pinroot108)" ledger092_undo l108-2b '"what":"absent"')"
check "$(sd108 "$U2B108" put_back)|$(sd108 "$U2B108" since)|$(kept108)" "book|moved|0" "108-2b'* the plant's keep put back: the book as kept (since=moved — the boot changed it after the plant, as the remedy does)"
reset108 "108-2b-reset"
check "$(bookdig108)|$(logsha108)|$(ledgerx108)|$(kept108)|$(LEFT108)" "$B0_108|$L0_108|$LX0_108|0|none" "108-2b'** S0 again by reset108: the book, migration.log (its added OK line gone with the snapshot) and the ledger as at S0, nothing kept, no trigger armed"
# ── 2c, 2c′ — a 092 that is not whole without a ledger row (QF.15.7: never "open the plugin once"): its objects kept (2c), or
# only the table and its index (2c′); H1 armed (a boot would run 092 over the objects). 2c's weakened copy widens the
# absent branch to any object count: it reads the "open the plugin" wording — caught. ──
nb108 on
X2C108="$(seedk108 "$(pinroot108)" ledger092 l108-2c '"what":"noledger"')"
RD2C108="mig092=$(sd108 "$X2C108" mig092) cks=- sc=$(sd108 "$X2C108" sc) objects=$(sd108 "$X2C108" objects) objsql=same table=$(sd108 "$X2C108" table) at=-"
check "$(sd108 "$X2C108" fixture)|$(sd108 "$X2C108" objects)|$(sd108 "$X2C108" table)|$(ledger108)" "1|5/5|1|mig092=0 wa_no_ai=table" "108-2c0 092's objects with no ledger row and no _schema_checks row, a FIXTURE, the book kept first"
D94_108="$(data94)"; fresh108; O2C108="$(run108c --check)"; a13keep108 "108-2c" "$O2C108" >/dev/null
nogo108 "108-2c MG-G1 refuses objects without a ledger row as not whole — never 'open the plugin once' — naming its reading, nothing changed" "$(qtv108 inf108.stopp)$(qtr108 p4.mgnot '$o' "$RD2C108")" "$O2C108" "$D94_108" "$P107"
check "$(mgo108 "$O2C108")|$(ledger108)|$(logsha108)" "$RD2C108|mig092=0 wa_no_ai=table|$L0_108" "108-2c' the reading named ($RD2C108); the plant held, migration.log unchanged"
anc108 mglab108 "$(qtv108 p4.mgabslab)" "$(sed -E 's/objects=.*$/objects="*)/' <<<"$(qtv108 p4.mgabslab)")"
mutant108 w108-2c-lab mglab108 -- --check; a13keep108 "108-2c-w" "$MUT108" >/dev/null
check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.mgabs '$o' "$RD2C108" '$BASELINE_VERSION' "$BV108")")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.mgnot '$o' "$RD2C108")")|$MUTRC108" \
      "yes|no|1" "108-2c-w a weakened copy whose absent branch takes any object count reads 'open the plugin in uCRM once' over objects that exist — caught (the script says not whole)"
U2C108="$(seedk108 "$(pinroot108)" ledger092_undo l108-2c '"what":"noledger"')"
check "$(sd108 "$U2C108" since)|$(ledger108)|$(bookdig108)|$(kept108)" "as-planted|mig092=1 wa_no_ai=table|$B0_108|0" "108-2c* put back: the book as kept, as at S0"
X2CC108="$(seedk108 "$(pinroot108)" ledger092 l108-2cc '"what":"someobjects"')"
RD2CC108="mig092=$(sd108 "$X2CC108" mig092) cks=- sc=$(sd108 "$X2CC108" sc) objects=$(sd108 "$X2CC108" objects) objsql=differs table=$(sd108 "$X2CC108" table) at=-"
check "$(sd108 "$X2CC108" fixture)|$(sd108 "$X2CC108" objects)|$(sd108 "$X2CC108" table)|$(ledger108)" "1|2/5|1|mig092=0 wa_no_ai=table" "108-2c'0 092's three triggers dropped and its two rows deleted, its table and index kept, a FIXTURE"
D94_108="$(data94)"; fresh108; O2CC108="$(run108c --check)"; a13keep108 "108-2c2" "$O2CC108" >/dev/null
nogo108 "108-2c' MG-G1 refuses some objects as not whole, nothing changed" "$(qtv108 inf108.stopp)$(qtr108 p4.mgnot '$o' "$RD2CC108")" "$O2CC108" "$D94_108" "$P107"
check "$(mgo108 "$O2CC108")|$(ledger108)" "$RD2CC108|mig092=0 wa_no_ai=table" "108-2c'' the reading named ($RD2CC108); the plant held"
U2CC108="$(seedk108 "$(pinroot108)" ledger092_undo l108-2cc '"what":"someobjects"')"
check "$(sd108 "$U2CC108" since)|$(ledger108)|$(bookdig108)|$(kept108)" "as-planted|mig092=1 wa_no_ai=table|$B0_108|0" "108-2c'* put back: as at S0"
# ── 2d, 2e, 2f — a 092 the runner recorded: its _schema_checks row taken out (partial), its ledger checksum another md5,
# its table renamed — rh107-seed.php's own forms (the book or the row kept first in KEEP107; map-cases: its existing ops).
# Each refused as not whole, naming its reading. The weakened copy accepts any recorded 092 as whole: MG-G1 then reads ok
# and QF-G2 stops on its trial copy's reading, the same reading — caught on all three (the trial copy a second floor). ──
MGPW108="$(python3 -I -c 'import sys; a = sys.argv[1]; print(a[:a.index(" ") + 1] + a[a.index("\"*)"):])' "$(qtv108 p4.mgprlab)")"
anc108 mgpr108 "$(qtv108 p4.mgprlab)" "$MGPW108"
for c108 in partial:2d checksum:2e rename:2f; do
  w108="${c108%%:*}"; l108="108-${c108##*:}"
  X108="$(seedk107 "$(pinroot107)" ledger092 "f108-${c108##*:}" "\"what\":\"$w108\"")"; LXF108="$(ledgerx108)"
  case "$w108" in
    partial) RD108="mig092=1 cks=${PIN092MD5_108:0:16} sc=missing objects=5/5 objsql=same table=1 at=$AT2A108"; P108W="$(kv108 "$LXF108" sc092)|$(sd107 "$X108" removed)"; P108E="missing|1" ;;
    checksum) RD108="mig092=1 cks=$(sd107 "$X108" now) sc=5/5 objects=5/5 objsql=same table=1 at=$AT2A108"; P108W="$(sd107 "$X108" was)|$(kv108 "$LXF108" cks092)"; P108E="${PIN092MD5_108:0:16}|$(sd107 "$X108" now)" ;;
    rename) RD108="mig092=1 cks=${PIN092MD5_108:0:16} sc=5/5 objects=$(kv108 "$LXF108" obj092)/5 objsql=differs table=0 at=$AT2A108"; P108W="$(sd107 "$X108" table)|$(ledger108)|$(kv108 "$LXF108" obj092)"; P108E="0|mig092=1 wa_no_ai=renamed|4" ;;   # review 1, P4-1: built as the others are, never read back from the run — the ledger's obj092 (pinned 4 in 2f0: the table renamed, its index and three triggers kept), so the pin's five against four, differs
  esac
  check "$(sd107 "$X108" fixture)|$P108W|$(kv108 "$LXF108" mig092)" "1|$P108E|1" "${l108}0 092 $( case "$w108" in partial) echo "recorded without its _schema_checks row" ;; checksum) echo "recorded with another md5 in the ledger" ;; *) echo "recorded, its table renamed (its index and three triggers kept: 4 of the five names)" ;; esac ), a FIXTURE of rh107-seed.php's (the book or the row kept first)"
  D94_108="$(data94)"; fresh108; O108="$(run108c --check)"; a13keep108 "$l108" "$O108" >/dev/null
  nogo108 "$l108 MG-G1 refuses a recorded 092 that is not whole, naming its reading, nothing changed" "$(qtv108 inf108.stopp)$(qtr108 p4.mgnot '$o' "$RD108")" "$O108" "$D94_108" "$P107"
  check "$(mgo108 "$O108")|$(kv108 "$RD108" mig092)|$(kv108 "$RD108" cks)|$(kv108 "$RD108" sc)|$(kv108 "$RD108" table)|$(kv108 "$RD108" at)" \
        "$RD108|1|$( [ "$w108" = checksum ] && sd107 "$X108" now || echo "${PIN092MD5_108:0:16}")|$( [ "$w108" = partial ] && echo missing || echo 5/5)|$( [ "$w108" = rename ] && echo 0 || echo 1)|$AT2A108" \
    "${l108}' the reading named: mig092=1, the checksum the ledger holds, $( [ "$w108" = partial ] && echo "sc=missing" || echo "sc=5/5"), $( [ "$w108" = rename ] && echo "table=0" || echo "table=1"), applied at S0's time"
  mutant108 "w108-${c108##*:}-pr" mgpr108 -- --check; a13keep108 "$l108-w" "$MUT108" >/dev/null
  check "$(has "$MUT108" "$(qtv108 inf108.stopp)$MGNO108")|$(okline "$MUT108" MG-G1 "$MGA108")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtv108 p4.qfg2no)")|$(has "$MUT108" "$(qtr108 p4.qfg2trial '${QF_G2_MG:-unread}' "$RD108")")|$MUTRC108" \
        "no|yes|yes|yes|1" "${l108}-w a weakened copy accepting any recorded 092 as whole: MG-G1 reads ok over it, and QF-G2 stops on 092 on its trial copy, the same reading — caught; the trial copy's reading is a second floor"
  U108="$(seedk107 "$(pinroot107)" ledger092_undo "f108-${c108##*:}" "\"what\":\"$w108\"")"
  check "$(sd107 "$U108" fixture)|$(ledgerx108)|$(bookdig108)|$(logsha108)|$(kept107)" "1|$LX0_108|$B0_108|$L0_108|0" "${l108}* put back: the ledger, the book and migration.log as at S0, nothing kept"
done
nb108 off
check "$(ledgerx108)|$(bookdig108)|$(logsha108)|$(kept108)|$(kept107)|$(snapeq108)|$(LEFT108)|$(live)|$(ancc108)" "$LX0_108|$B0_108|$L0_108|0|0|same|none|$P107|0|$(ls "$AN108"/*.a 2>/dev/null | grep -c .)|-" \
  "108-2z S0 again: 092 whole as at S0, the book and migration.log as at S0, nothing kept, the snapshot's files, H1 disarmed, $P107 serving; every anchor so far the script's own text, once"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-3 — stage A's new readings (map-cases 108-3): NS-G1 on Part QF's two switches in each of the four places, K, Q and W.1
# reported and never judged (QD10, QD11); NS-B1 at the DEPLOY hold; the archived uCRM service plans (SA, SA-G1; QD18);
# QF-N5 on master's own lines (QD19); the settings text (QD17). 3h and 3j′ turn K off and on again with 5.18.107's own
# printed lines (design §F step 2); every other plant is a FIXTURE, said so, kept first and put back.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-3. stage A's new readings: NS-G1 on Part QF's two switches in each place (K, Q and W.1 reported, never judged), NS-B1 at the DEPLOY hold, the archived uCRM plans (SA, SA-G1), QF-N5 on master's own lines, the settings text =="
nsm108() { local k o=""; for k in "$@"; do o="$o; $k in k, s"; done; printf '%s' "${o#; }"; }   # nsm108 KEY… — ns_say's words for each KEY on in k and s
NSCAPS108="$(qtv108 p4.nscaps)"; NSB1T108="$(qtv108 p4.nsb1t)"
NSCOPIED108="$(sed -nE 's/^.*&& echo "([^"]+)" \|\| echo "[^"]+"\)"$/\1/p' <<<"$(qtv108 p4.nsdone)")"; NSCHANGED108="$(sed -nE 's/^.*\|\| echo "([^"]+)"\)"$/\1/p' <<<"$(qtv108 p4.nsdone)")"
nsno108() {   # nsno108 CODE NS-SAY caps|nocaps — NS-G1's (or NS-B1's) refusal of a switch on, as the script words it: the registered
              # line rendered — the places as ns_say says them, the p/d capitals sentence or none, NS-B1's tail, its own "$done"
  qtr108 p4.nsline "$(qtv108 p4.nscasep)" "$( [ "$3" = caps ] && printf '%s' "$NSCAPS108")" "$(qtv108 p4.nsb1p)" "$( [ "$1" = NS-B1 ] && printf '%s' "$NSB1T108")" \
         '$(ns_say "$n")' "$2" '$EXPECTED_VERSION' "$V108" '$BASELINE_VERSION' "$BV108" '$done' "$( if [ "$1" = NS-B1 ]; then printf '%s' "$NSCOPIED108"; else printf '%s' "$NSCHANGED108"; fi)" '$c' "$1"
}
check "$( [ -n "$NSCOPIED108" ] && [ -n "$NSCHANGED108" ] && [ "$NSCOPIED108" != "$NSCHANGED108" ] && echo words)|$(case "$(qtv108 p4.nscasep)" in *"$NSCAPS108"*) echo caps ;; esac)|$(case "$(qtv108 p4.nsb1p)" in *"$NSB1T108"*) echo tail ;; esac)|$(case "$(qtv108 p4.nscasep)" in "$(qtv108 p4.nspdanc)"*) echo anchor ;; esac)|$(case "$(qtv108 p4.nsline)" in *"$(qtv108 p4.nscasep)"*"$(qtv108 p4.nsb1p)"*) echo line ;; esac)|$(case "$(nsno108 NS-G1 'quote_fees_enabled in p' caps)" in '<'*|*'$'*) echo unrendered ;; *"$NSCAPS108"*) echo rendered ;; esac)" \
      "words|caps|tail|anchor|line|rendered" \
  "108-3-0 NS-G1's and NS-B1's refusal line read from the script's one registered line, its p/d capitals sentence and NS-B1's tail inside it, its 'Nothing was copied'/'Nothing was changed' its own; the p/d weakened copy's anchor the start of that sentence's case; the line renders whole"
NSPDW108="$(t="$(qtv108 p4.nspdanc)"; printf '%s' "${t%% in *} in *:x*) printf")"   # the p/d wording's weakened copy (map-cases 108-3): the capitals sentence keyed on no place
anc108 nspd108 "$(qtv108 p4.nspdanc)" "$NSPDW108"
# ── 3a, 3b — a switch on in p, in d (each a FIXTURE: no release writes these files, and $BV108's tools refuse both keys): NO-GO
# naming key and place, never a value, with the capitals sentence (send the log first: the repair writes k and s only), no
# command printed; LK-G1 holds the setting as a note. Their weakened copy loses the capitals sentence on both — caught. ──
for c108 in p:quote_fees_enabled:3a d:connection_quote_full_enabled:3b; do
  pl108="${c108%%:*}"; k108="${c108#*:}"; k108="${k108%%:*}"; l108="108-${c108##*:}"
  X108="$(fxs107 "$pl108" "ns${c108##*:}108" "{\"$k108\":\"1\"}")"
  D94_108="$(data94)"; fresh108; O108="$(run108c --check)"; a13keep108 "$l108" "$O108" >/dev/null
  nogo108 "$l108 NS-G1 refuses $k108 on in $pl108 (a FIXTURE, '1'): naming the key and the place, never a value, nothing changed" \
    "$(qtv108 inf108.stopp)$(nsno108 NS-G1 "$k108 in $pl108" caps)" "$O108" "$D94_108" "$P107"
  check "$(sd106 "$X108" 0 fixture)|$(noteline "$O108" LK-G1 "$(qtv108 p4.lkheld)")|$(six108 "$O108")" "true|yes|0" \
    "${l108}' the capitals sentence (WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE), the repair named in prose and no command line printed; LK-G1 notes the setting held by a config.json, compared after the copy"
  mutant108 "w108-${c108##*:}-pd" nspd108 -- --check; a13keep108 "$l108-w" "$MUT108" >/dev/null
  check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(nsno108 NS-G1 "$k108 in $pl108" nocaps)")|$(grep -cF -- "$NSCAPS108" <<<"$MUT108")|$MUTRC108" "yes|0|1" \
    "${l108}-w a weakened copy keying the capitals sentence on no place refuses the same plant without it — caught (the script prints it)"
  check "$(sd106 "$(fxb107 "$pl108" "ns${c108##*:}108")" 0 fixture)|$(nskept107)|$(snapeq108)|$(data94)" "true|0|same|$D0_108" "${l108}* put back: the file byte for byte, nothing kept"
done
# ── 3c — k alone ('yes': on): NO-GO without the capitals sentence; LK-G1 names the one key where the file and the store row
# disagree (2a read none) ──
X3C108="$(fxs107 k ns3c108 '{"quote_fees_enabled":"yes"}')"
D94_108="$(data94)"; fresh108; O3C108="$(run108c --check)"; a13keep108 "108-3c" "$O3C108" >/dev/null
nogo108 "108-3c NS-G1 refuses quote_fees_enabled on in k alone (a FIXTURE, 'yes'), nothing changed" "$(qtv108 inf108.stopp)$(nsno108 NS-G1 'quote_fees_enabled in k' nocaps)" "$O3C108" "$D94_108" "$P107"
check "$(sd106 "$X3C108" 0 fixture)|$(noteline "$O3C108" LK-G1 "$(pf108 p4.lkdis quote_fees_enabled)")|$(grep -cF -- "$NSCAPS108" <<<"$O3C108")|$(six108 "$O3C108")" "true|yes|0|0" \
  "108-3c' no capitals sentence (k and s are the repair's own places), no command line; LK-G1: file and store disagree on quote_fees_enabled alone"
check "$(sd106 "$(fxb107 k ns3c108)" 0 fixture)|$(nskept107)|$(snapeq108)|$(data94)" "true|0|same|$D0_108" "108-3c* put back"
# ── 3d — the store row alone, an integer (rh108-seed store_keys108, through the store's own save(): a FIXTURE) ──
X3D108="$(seedk108 "$PD" store_keys108 ns3d108 '"keys":{"connection_quote_full_enabled":1}')"
check "$(sd108 "$X3D108" fixture)|$(sd108 "$X3D108" places)|$(sd108 "$X3D108" file)|$(js108 connection_quote_full_enabled)|$(jv108 connection_quote_full_enabled)" "1|s|unchanged|1|absent" \
  "108-3d0 connection_quote_full_enabled 1 (an integer) in the store row alone, a FIXTURE: kyc_config.json unchanged"
D94_108="$(data94)"; fresh108; O3D108="$(run108c --check)"; a13keep108 "108-3d" "$O3D108" >/dev/null
nogo108 "108-3d NS-G1 refuses connection_quote_full_enabled on in s (the store row the staff summary reads first), nothing changed" "$(qtv108 inf108.stopp)$(nsno108 NS-G1 'connection_quote_full_enabled in s' nocaps)" "$O3D108" "$D94_108" "$P107"
U3D108="$(seedk108 "$PD" store_keys108_undo ns3d108)"
check "$(sd108 "$U3D108" since)|$(js108 connection_quote_full_enabled)|$(bookdig108)|$(kept108)|$(snapeq108)" "as-planted|absent|$B0_108|0|same" "108-3d* put back: the store row's text byte for byte (the book's digest as at S0)"
# ── 3e — both switches on in k and s through PluginConfig::saveOverrides — the generic writer the refusal names (rh108-seed
# setk108; its boot may log a carried WARNING: migration.log kept first and put back) ──
pk108 mlog3e108 "$DATA/migration.log"
X3E108="$(seedk108 "$PD" setk108 ns3e108 '"keys":{"quote_fees_enabled":"1","connection_quote_full_enabled":"1"}')"
check "$(sd108 "$X3E108" fixture)|$(sd108 "$X3E108" places)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" '0|k,s|"1"|"1"|"1"|"1"' \
  "108-3e0 both switches '1' in kyc_config.json and the store row together, through the release's own saveOverrides ($(sd108 "$X3E108" boot_warnings) carried WARNING line(s) its boot logged; migration.log kept first)"
D94_108="$(data94)"; fresh108; O3E108="$(run108c --check)"; a13keep108 "108-3e" "$O3E108" >/dev/null
nogo108 "108-3e NS-G1 refuses both switches on in k and s, by key and place, nothing changed" "$(qtv108 inf108.stopp)$(nsno108 NS-G1 'quote_fees_enabled in k, s; connection_quote_full_enabled in k, s' nocaps)" "$O3E108" "$D94_108" "$P107"
U3E108="$(seedk108 "$PD" setk108_undo ns3e108)"
check "$(sd108 "$U3E108" since_k)|$(sd108 "$U3E108" since_s)|$(pb108 mlog3e108)|$(logsha108)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(bookdig108)|$(snapeq108)|$(kept108)" \
      "as-planted|as-planted|same|$L0_108|absent|absent|$B0_108|same|0" "108-3e* put back: kyc_config.json and the store row byte for byte, migration.log as at S0, nothing kept"
# ── 3f — off values left present, each place by its own writer: p '0', d 'off', k 'false' and '', s 0 for both: NS-G1 ok
# (not presence), GO; LK-G1 holds the settings in p and d as notes ──
X3FP108="$(fxs107 p ns3fp108 '{"quote_fees_enabled":"0"}')"; X3FD108="$(fxs107 d ns3fd108 '{"connection_quote_full_enabled":"off"}')"
X3FK108="$(fxs107 k ns3fk108 '{"quote_fees_enabled":"false","connection_quote_full_enabled":""}')"
X3FS108="$(seedk108 "$PD" store_keys108 ns3fs108 '"keys":{"quote_fees_enabled":0,"connection_quote_full_enabled":0}')"
fresh108; O3F108="$(run108c --check)"; a13keep108 "108-3f" "$O3F108" >/dev/null
check "$(sd106 "$X3FP108" 0 fixture)$(sd106 "$X3FD108" 0 fixture)$(sd106 "$X3FK108" 0 fixture)|$(sd108 "$X3FS108" places)|$(checkgo108 "$O3F108")|$(okline "$O3F108" NS-G1 "$(qtv108 nsok108)")|$(noteline "$O3F108" LK-G1 "$(qtv108 p4.lkheld)")" \
      "truetruetrue|s|yesnono0|0|0|samekey|0|yes|yes" \
  "108-3f off values left present — p '0', d 'off', k 'false' and '', s 0 (each place's own FIXTURE writer): NS-G1 reads both off in all four places (an off value present is off), GO, nothing changed; LK-G1 notes the settings held by a config.json"
U3FS108="$(seedk108 "$PD" store_keys108_undo ns3fs108)"
check "$(sd108 "$U3FS108" since)|$(sd106 "$(fxb107 k ns3fk108)" 0 fixture)$(sd106 "$(fxb107 d ns3fd108)" 0 fixture)$(sd106 "$(fxb107 p ns3fp108)" 0 fixture)|$(nskept107)|$(kept108)|$(snapeq108)|$(bookdig108)" "as-planted|truetruetrue|0|0|same|$B0_108" "108-3f* put back, each place byte for byte"
# ── 3g — the rule's control: a weakened copy counting '1' among the off values — its in-memory '1' then reads off and NS-G1
# refuses NOT ESTABLISHED on S0, which 2a's --check read GO: the GO depends on the control ──
NSCW108="$(python3 -I -c 'import sys; a = sys.argv[1]; assert a.endswith("; };"); print(a[:-4] + " || $v === \x271\x27; };")' "$(qtv108 p4.nsctlanc)")"
anc108 nsctl108 "$(qtv108 p4.nsctlanc)" "$NSCW108"
mutant108 w108-3g-ctl nsctl108 -- --check; a13keep108 "108-3g" "$MUT108" >/dev/null
check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.nsctlno '$(qf_kv "$o" nsctl)' bad '$c' NS-G1)")|$(has "$MUT108" "  $V108$(qtv108 inf108.checkgo)")|$MUTRC108|$(has "$O2A108" "  $V108$(qtv108 inf108.checkgo)")" \
      "yes|no|1|yes" "108-3g a weakened copy counting '1' as off: NS-G1 refuses NOT ESTABLISHED — the switch rule's controls did not hold (nsctl=bad) — on the state 2a read GO: caught, and the GO rests on the control"
# ── 3i — a YES setting set (connection_quote_yes_hours, k and s, through saveOverrides): GO, noted per place by key name ──
pk108 mlog3i108 "$DATA/migration.log"
X3I108="$(seedk108 "$PD" setk108 ns3i108 '"keys":{"connection_quote_yes_hours":"24"}')"
fresh108; O3I108="$(run108c --check)"; a13keep108 "108-3i" "$O3I108" >/dev/null
check "$(sd108 "$X3I108" places)|$(checkgo108 "$O3I108")|$(noteline "$O3I108" NS-G1 "$(qtr108 nsyes108 '$( [ "$t" = "-" ] && echo "none set" || ns_say "$t")' 'connection_quote_yes_hours in k, s')")" "k,s|yesnono0|0|0|samekey|0|yes" \
  "108-3i a YES setting set in k and s (connection_quote_yes_hours): GO — none acts while connection_quote_full_enabled is off — and NS-G1 notes it by key name and place, never a value"
U3I108="$(seedk108 "$PD" setk108_undo ns3i108)"
check "$(sd108 "$U3I108" since_k)|$(sd108 "$U3I108" since_s)|$(pb108 mlog3i108)|$(logsha108)|$(snapeq108)|$(bookdig108)|$(kept108)" "as-planted|as-planted|same|$L0_108|same|$B0_108|0" "108-3i* put back"
# ── 3h — K off by $BV108's own printed line (107-8's KOFF107, as printed), never judged (QD10): GO, K's switch gone from the
# note of the three as found. Then K on again by its printed line (KON107): every key's value and the data as at S0 (after
# 3i, so that no byte-level reading follows it before 108-3z's reset) ──
OK3H108="$(run_line108c "" "$KOFF107")"; RK3H108="$(rc108)"
check "$RK3H108|$(has "$OK3H108" '  quoted_no_prices_enabled = 0')|$(jv108 quoted_no_prices_enabled)|$(kvs108 sjv quoted_no_prices_enabled)" '0|yes|"0"|"0"' "108-3h0 K off by $BV108's set_config, its printed line run as printed: '  quoted_no_prices_enabled = 0', exit 0, '0' in kyc_config.json and in the store row"
fresh108; O3H108="$(run108c --check)"; a13keep108 "108-3h" "$O3H108" >/dev/null
check "$(checkgo108 "$O3H108")|$(okline "$O3H108" NS-G1 "$(qtv108 nsok108)")|$(noteline "$O3H108" NS-G1 "$(qtr108 nsfnote108 '$c' NS-G1)$(qtr108 nsfon108 '$(ns_say "$f")' "$(nsm108 $(for k108 in $NSFK108; do [ "$k108" = quoted_no_prices_enabled ] || echo "$k108"; done))")")" \
      "yesnono0|0|0|samekey|0|yes|yes" "108-3h K off is the owner's, never judged: GO, NS-G1 ok on Part QF's two switches, and the note of K's, Q's and W.1's switches as found lists Q's and W.1's alone"
OK3HB108="$(run_line108c "" "$KON107")"
check "$(rc108)|$(has "$OK3HB108" '  quoted_no_prices_enabled = 1')|$(jv108 quoted_no_prices_enabled)|$(kvs108 sjv quoted_no_prices_enabled)|$(digest108)|$(data94)|$(r="$(dgr108)"; echo "${r#*:}")" "0|yes|\"1\"|\"1\"|$DG0_108|$D0_108|-:k" \
  "108-3h* K on again by its printed line: '1' in both places; every ladder and \$X key's value in the four places and the data as at S0, no place unread (dgr108)"
echo "  note  RH-NOTE 108-3h: after K off and on by $BV108's own set_config, the snapshot's files read $(snapeq108) and the book's digest $( [ "$(bookdig108)" = "$B0_108" ] && echo "as at S0" || echo "moved") — the values are S0's (above); the bytes are the writer's, and 108-3z's reset108 returns S0 byte for byte"
# ── NS-B1 at the DEPLOY hold (I4: ns_check NS-B1 in qf_keep_and_baseline, before LK-B1's comparison and its 6 s pause) ──
LKB1P108="$(sed -E 's/\$\{d:-.*$//' <<<"$(qtv108 p4.lkb1line)")"   # LK-B1's refusal, up to its list of keys
# 3j — Part QF's switch turned on in k while the run waits at Type DEPLOY (a FIXTURE writer: $BV108's set_config refuses it)
D94_108="$(data94)"
csb1run108 "108-3j" "$DEPLOY108" -- fxsh107 k nsb1108 '{"connection_quote_full_enabled":"1"}'; a13keep108 "108-3j" "$HOLDOUT108" >/dev/null
check "$HOLDSAW108|$HOLDRC108|$(went108 "$HOLDOUT108")|$(has "$HOLDOUT108" "$(qtv108 inf108.stopp)$(nsno108 NS-B1 'connection_quote_full_enabled in k' nocaps)")|$(has "$HOLDOUT108" "$(qtv108 p4.further)")|$(has "$HOLDOUT108" "$(qtv108 p4.lkb1ok)")|$(has "$HOLDOUT108" "$LKB1P108")|$(has "$HOLDOUT108" "$(qtv108 p4.wait6)")|$(rc108)|$(live)|$(installed108 "$B108F")" \
      "yes|0|yesyes|yes|yes|no|no|no|1|$P107|0" \
  "108-3j NS-B1: connection_quote_full_enabled on in k after stage A (a FIXTURE at Type DEPLOY): refused after DEPLOY — 'it was turned on during this run, after stage A. Nothing was copied' — 'Nothing further was done', exit 1; no LK-B1 line, no 6 s pause; $P107 serving, every file $BV108's"
tidy108 "108-3j"
check "$(sd106 "$(fxb107 k nsb1108)" 0 fixture)|$(nskept107)|$(data94)|$(states108)|$(backups108)|$(keysum108)" "true|0|$D94_108|0|0|nokey" "108-3j* put back: the data as before the run; the refused deploy's state file, backup and LK key moved into its case folder"
anc108 nsb1108 "$(qtv108 p4.nsb1call)" ": $(qtv108 p4.nsb1call)"
WK3J108="$(weak108 w108-3j-nsb1 nsb1108)"; D94_108="$(data94)"
R108_MUTANT_OUT=1 csb1run108 "108-3j-w" "$WK3J108" -- fxsh107 k nsb1w108 '{"connection_quote_full_enabled":"1"}'
rm -f -- "${WK3J108:?}"
check "$HOLDSAW108|$HOLDRC108|$(has "$HOLDOUT108" "$(qtv108 inf108.stopp)$(nsno108 NS-B1 'connection_quote_full_enabled in k' nocaps)")|$(has "$HOLDOUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.lkb1line '${d:-the readings differ}' 'connection_quote_full_enabled@k')")|$(rc108)|$(live)|$(installed108 "$B108F")" \
      "yes|0|no|yes|1|$P107|0" "108-3j-w a weakened copy with NS-B1 made a no-op: the same plant is refused by LK-B1's words instead (connection_quote_full_enabled@k) — caught (the script refuses it as NS-B1); nothing copied"
tidy108 "108-3j-w"
check "$(sd106 "$(fxb107 k nsb1w108)" 0 fixture)|$(nskept107)|$(data94)|$(states108)|$(backups108)" "true|0|$D94_108|0|0" "108-3j-w* put back"
# 3j′ — the control: K off by its printed line at the same hold — NS-B1 ok on Part QF's switches, then LK-B1 refuses the
# ladder key that changed (K, file and store row), nothing copied; K on again by its printed line after
csb1run108 "108-3jp" "$DEPLOY108" -- line108 "$KOFF107"; a13keep108 "108-3jp" "$HOLDOUT108" >/dev/null
check "$HOLDSAW108|$HOLDRC108|$(grep -cxF '  quoted_no_prices_enabled = 0' "$R108/logs/act-$(tag106 "108-3jp").txt" 2>/dev/null)|$(has "$HOLDOUT108" "$(qtv108 inf108.okp)$(qtv108 inf108.nsb1)$(qtv108 inf108.nsok)$(qtv108 inf108.nsb1tail)")|$(has "$HOLDOUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.lkb1line '${d:-the readings differ}' "$(lkx108 quoted_no_prices_enabled)")")|$(has "$HOLDOUT108" "$(qtv108 p4.wait6)")|$(rc108)|$(live)|$(installed108 "$B108F")" \
      "yes|0|1|yes|yes|no|1|$P107|0" \
  "108-3j' K off by its printed line at the DEPLOY hold ('  quoted_no_prices_enabled = 0'): NS-B1 ok on Part QF's two switches, read again after DEPLOY, never judging K; LK-B1 then refuses the ladder key that changed, in the file and the store row — nothing copied, exit 1, $P107 serving"
tidy108 "108-3jp"
OK3J108="$(run_line108c "" "$KON107")"
check "$(rc108)|$(has "$OK3J108" '  quoted_no_prices_enabled = 1')|$(jv108 quoted_no_prices_enabled)|$(kvs108 sjv quoted_no_prices_enabled)|$(digest108)|$(data94)|$(states108)|$(backups108)|$(r="$(dgr108)"; echo "${r#*:}")" "0|yes|\"1\"|\"1\"|$DG0_108|$D0_108|0|0|-:k" \
  "108-3j'* K on again by its printed line; every key's value and the data as at S0, no place unread (dgr108); the refused deploy's records in its case folder"
# ── SA, SA-G1 (QD18) — the rows QL-G1's own raw read of service-plans?limit=500 keeps (no request of SA's own), on the stand-in
# uCRM's state (u99_set, its base back after each case); the kits' plans from the pin's catalogue. The one real name a case
# needs — the plan the pin's standard kit names — is read here from Git into a 0600 KITN108 (design §B.5), never typed, with
# its spelling variant for 3m′, and every output is searched for both. ──
PC108=1083   # plan C's id (beside 108-pre's A and B)
KITN108="$SB/kitn108.pat"
pl3_108() {   # pl3_108 none|kit|kitvar|kit1 — the stand-in's plans for 3l and 3m: its base without A and B; or the base with plan C, a
              # copy of a base row with no flag, carrying the standard kit's plan name (kitvar: its spelling variant) and archived
              # true (kit1: archived 1). JSON, for u99_set; never printed
  python3 -I - "$U99/base.json" "$KITN108" "$PA108" "$PB108" "$PC108" "$1" <<'PY' 2>/dev/null
import json, sys
base, kn, ia, ib, ic, form = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5]), sys.argv[6]
rows = json.load(open(base, encoding='utf-8'))['plans']
assert isinstance(rows, list) and sum(1 for r in rows if isinstance(r, dict) and r.get('id') in (ia, ib)) == 2 and all(r.get('id') != ic for r in rows)
if form == 'none':
    print(json.dumps([r for r in rows if r.get('id') not in (ia, ib)]))
    sys.exit(0)
assert form in ('kit', 'kitvar', 'kit1'), form
names = [l for l in open(kn, encoding='utf-8').read().split('\n') if l]
assert len(names) == 2
src = [r for r in rows if isinstance(r, dict) and 'archived' not in r and 'isActive' not in r][0]
print(json.dumps(rows + [dict(src, id=ic, name=names[1] if form == 'kitvar' else names[0], archived=1 if form == 'kit1' else True)]))
PY
}
loose108() {   # loose108 — the stand-in's plans read archived by PHP's loose == true (the sa-true copy's rule): true=, trueids=, listed=
  python3 -I -c 'import json, sys
rows = json.load(open(sys.argv[1], encoding="utf-8")).get("plans", [])
f = lambda v: v is None or v is False or (type(v) in (int, float) and v == 0) or v in ("", "0") or v == [] or v == {}
t = [r for r in rows if isinstance(r, dict) and "archived" in r and not f(r["archived"])]
li = sum(1 for r in t if not ("isActive" in r and r["isActive"] is not None and f(r["isActive"])))
print("true=%d trueids=%s listed=%d" % (len(t), ",".join(str(x) for x in sorted(int(r.get("id", 0)) for r in t)) or "-", li))' "$U99/state.json" 2>/dev/null || echo unread
}
sapl108() {   # sapl108 PLANS-READING [TRUE-READING] — SA's plans note as the script words it for that reading (uplans108's), its
              # archived-true counts from TRUE-READING where given (loose108's): the registered note rendered
  local r="$1" t="${2:-$1}"
  printf '%s' "$(qtv108 saplans108)$(qtr108 saplanst108 '$BASELINE_VERSION' "$BV108" '$rows' "$(kv108 "$r" rows)" '$ids' "$(kv108 "$t" trueids)" '$li' "$(kv108 "$t" listed)" '$t' "$(kv108 "$t" true)")$(qtr108 sanoflag108 '$nf' "$(kv108 "$r" noflag)")"
}
SAG1NO108="$(t="$(qtv108 p4.sag1kit)"; printf '%s' "${t%%:*}")"   # "NO-GO (SA-G1)", both SA-G1 refusals' head
PL0S108="$(uplans108)"
check "$PL0S108|$(u99_state_102)|$(grep -cFf "$NAMES108" "$U99/state.json")" "$PL8_108|base|1" "108-3k0 the stand-in at S0's plans (108-pre8's A archived exactly true and B archived 1), its base; the plants' names in its state (the control of every 'none printed' below)"
# ── 3k — production's form, on 2a's --check (made on S0): A by id in the plans note, B in the capitals of the other forms,
# SA-G1 ok on the pin's kits' plans; no plan name printed. Two weakened copies on the same state: SA_KITS one more (a READER
# CONTROL: NOT ESTABLISHED where a plan reads exactly true), and archived read loosely (B counted true) — each caught ──
check "$(noteline "$O2A108" SA "$(sapl108 "$PL8_108")")|$(noteline "$O2A108" SA "$(qtr108 saother108 '$(kv "$o" otherids)' "$(kv108 "$PL8_108" otherids)" '$ot' "$(kv108 "$PL8_108" other)")")|$(okline "$O2A108" SA-G1 "$(qtr108 sag1108 '$SA_KITS' "$SAK108" '$t' "$(kv108 "$PL8_108" true)")")|$(grep -cFf "$NAMES108" <<<"$O2A108")" \
      "yes|yes|yes|0" "108-3k production's form (2a's --check, S0): SA's plans note names #$PA108 archived exactly true and in the plan list today; #$PB108 in capitals, archived in another form; SA-G1 ok on the pin's $SAK108 kits' plans; no plant name printed"
anc108 sakits108 "$(qtv108 p4.sakitsa)" "$(qtv108 p4.sakitsa)$(( $(n103 "$SAK108") + 1 )); : "
mutant108 w108-3k-kits sakits108 -- --check; a13keep108 "108-3k-kits" "$MUT108" >/dev/null
check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.sakitno '${kn:-none}' "$SAK108" '$SA_KITS' "$(( $(n103 "$SAK108") + 1 ))" '$ids' "$(kv108 "$PL8_108" trueids)" '$t' "$(kv108 "$PL8_108" true)")")|$MUTRC108" \
      "yes|1" "108-3k-kits a READER CONTROL (SA_KITS one more than the catalogue's kits): SA-G1 refuses NOT ESTABLISHED where a plan reads archived exactly true — the catalogue's count is the reading's positive control, and it bites"
anc108 satrue108 "$(qtv108 p4.satrue)" "$(t="$(qtv108 p4.satrue)"; printf '%s' "${t/===/==}")"
mutant108 w108-3k-true satrue108 -- --check; a13keep108 "108-3k-true" "$MUT108" >/dev/null; LO3K108="$(loose108)"
check "$(noteline "$MUT108" SA "$(sapl108 "$PL8_108" "$LO3K108")")|$(grep -cF -- "$(qtv108 p4.saotherw)" <<<"$MUT108")|$(okline "$MUT108" SA-G1 "$(qtr108 sag1108 '$SA_KITS' "$SAK108" '$t' "$(kv108 "$LO3K108" true)")")|$(checkgo108 "$MUT108")|$( [ "$(n103 "$(kv108 "$LO3K108" true)")" -gt "$(n103 "$(kv108 "$PL8_108" true)")" ] && echo more)" \
      "yes|0|yes|yesnono0|0|0|samekey|0|more" "108-3k-true a weakened copy reading archived loosely (== true): #$PB108's 1 counts as true — $(kv108 "$LO3K108" trueids) — and the other forms' capitals vanish: caught (the script counts exactly true)"
# ── 3l — none archived: SA's 'none archived exactly true' note and SA-G1's ok; the sa-kits control does not bite here ──
u99_set "plans=$(pl3_108 none)"; PL3L108="$(uplans108)"
check "$(u99_state_102)|$(kv108 "$PL3L108" true)|$(kv108 "$PL3L108" other)|$(kv108 "$PL3L108" rows)" "changed|0|0|$(kv108 "$PL8_108" noflag)" "108-3l0 the stand-in serves the base's plans without A and B: none with an archived flag"
fresh108; O3L108="$(run108c --check)"; a13keep108 "108-3l" "$O3L108" >/dev/null
check "$(checkgo108 "$O3L108")|$(noteline "$O3L108" SA "$(qtr108 p4.sanone '$rows' "$(kv108 "$PL3L108" rows)")$(qtr108 sanoflag108 '$nf' "$(kv108 "$PL3L108" noflag)")")|$(okline "$O3L108" SA-G1 "$(qtv108 inf108.sag1zero)")" \
      "yesnono0|0|0|samekey|0|yes|yes" "108-3l none archived: GO; SA 'none archived exactly true', the rows with no flag counted; SA-G1 ok — no plan reads archived exactly true"
mutant108 w108-3l-kits sakits108 -- --check; a13keep108 "108-3l-kits" "$MUT108" >/dev/null
check "$(checkgo108 "$MUT108")|$(okline "$MUT108" SA-G1 "$(qtv108 inf108.sag1zero)")" "yesnono0|0|0|samekey|0|yes" "108-3l-kits the same READER CONTROL here: GO — it bites only where a plan reads archived exactly true"
# ── 3m, 3m′, 3m″ — plan C archived exactly true carrying the standard kit's plan name (KITN108, read from the pin's catalogue in
# Git; 3m′ its spelling varied: case changed, spaces doubled — ShopCatalogue::nameKey's matter); then C archived 1, and the
# loose weakened copy over it. The stand-in at its base after each. ──
KN3_108="$(python3 -I - "$KITN108" <(git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null) <<'PY' 2>/dev/null
import json, os, sys
dst, cat = sys.argv[1], sys.argv[2]
d = json.load(open(cat, encoding='utf-8'))
it = [i for i in d.get('items', []) if isinstance(i, dict) and i.get('kind') == 'kit' and i.get('option') == 'standard' and isinstance(i.get('plan'), str) and i['plan'].strip()]
assert len(it) == 1, len(it)
n = it[0]['plan'].strip()
v = n.swapcase().replace(' ', '  ')
assert v != n and '\n' not in n and 'RH108SECRET' not in n
fd = os.open(dst, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
os.write(fd, (n + '\n' + v + '\n').encode('utf-8')); os.close(fd)
print('written=2')
PY
)"
check "$KN3_108|$(stat -c %a "$KITN108" 2>/dev/null)|$(grep -c . "$KITN108" 2>/dev/null)" "written=2|600|2" \
  "108-3m0 the plan the pin's one standard kit names (the script's own kit rule, p4.katal: kind kit, option standard or mini), read from its catalogue in Git, and its spelling variant, into a 0600 file — never typed, never printed"
for c108 in kit:3m kitvar:3m2 kit1:3m3; do
  f108="${c108%%:*}"; l108="108-${c108##*:}"
  u99_set "plans=$(pl3_108 "$f108")"; PL108="$(uplans108)"
  check "$(u99_state_102)|$(kv108 "$PL108" true)|$(kv108 "$PL108" trueids)|$(kv108 "$PL108" otherids)|$( [ "$(grep -cFf "$KITN108" "$U99/state.json")" -ge 1 ] && echo planted)" \
        "changed|$( [ "$f108" = kit1 ] && echo "1|$PA108|$PB108,$PC108" || echo "2|$PA108,$PC108|$PB108")|planted" \
    "${l108}0 plan #$PC108 planted in the stand-in, carrying the kit's plan name$( [ "$f108" = kitvar ] && echo ' spelled otherwise (case, spaces)'), archived $( [ "$f108" = kit1 ] && echo 1 || echo 'exactly true')"
  D94_108="$(data94)"; fresh108; O108="$(run108c --check)"; a13keep108 "$l108" "$O108" >/dev/null
  if [ "$f108" = kit1 ]; then
    check "$(checkgo108 "$O108")|$(noteline "$O108" SA "$(qtr108 saother108 '$(kv "$o" otherids)' "$(kv108 "$PL108" otherids)" '$ot' "$(kv108 "$PL108" other)")")|$(okline "$O108" SA-G1 "$(qtr108 sag1108 '$SA_KITS' "$SAK108" '$t' "$(kv108 "$PL108" true)")")|$(grep -cFf "$KITN108" <<<"$O108")|$(grep -cFf "$NAMES108" <<<"$O108")" \
          "yesnono0|0|0|samekey|0|yes|yes|0|0" "${l108} the kit's plan name archived 1: no SA-G1 refusal — #$PC108 named among the other forms in capitals, SA-G1 ok on the plans read exactly true; no plan name printed"
    mutant108 w108-3m3-true satrue108 -- --check; a13keep108 "$l108-true" "$MUT108" >/dev/null
    check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.sag1kit "$(qtv108 p4.sag1kp)" "$PC108" '$EXPECTED_VERSION' "$V108")")|$MUTRC108|$(grep -cFf "$KITN108" <<<"$MUT108")" "yes|1|0" \
      "${l108}-true the loose weakened copy over the same plans refuses #$PC108 as an archived kit plan — caught (the script leaves archived 1 to the owner)"
  else
    nogo108 "$l108 SA-G1 refuses an archived-true plan carrying a kit's plan name$( [ "$f108" = kitvar ] && echo ', spelled otherwise'): by id, never the name, nothing changed" \
      "$(qtv108 inf108.stopp)$(qtr108 p4.sag1kit "$(qtv108 p4.sag1kp)" "$PC108" '$EXPECTED_VERSION' "$V108")" "$O108" "$D94_108" "$P107"
    check "$(noteline "$O108" SA "$(sapl108 "$PL108")")|$(grep -cFf "$KITN108" <<<"$O108")|$(grep -cFf "$NAMES108" <<<"$O108")" "yes|0|0" \
      "${l108}' SA's plans note names #$PA108 and #$PC108 by id; neither the kit's plan name nor a plant's name printed (the control: both in the stand-in's state)"
  fi
  u99_set
  check "$(u99_state_102)|$(grep -cFf "$KITN108" "$U99/state.json")" "base|0" "${l108}* the stand-in at its base at once: the kit's plan name nowhere in its state"
done
# ── 3n — the rows not read: the plugin's own client's second service-plans request of the run (QL-G1's raw read; its first is
# the resolver's — the clients' order is the script's, its own client first), measured on 2a's --check and 108-pre11's, never
# typed, answers 500 (plans_500_nth, 108-infra h H11): SA NOT ESTABLISHED, SA-G1 too — a note, GO, never a refusal ──
UR2A108="$(ureq108 "$T2A108")"
N3N108="$(python3 -I -c 'import sys
r = sys.argv[1]
seq = r.split(" seq=", 1)[1].split(",") if " seq=" in r else []
app = [i + 1 for i, e in enumerate(seq) if e.endswith(":app-key")]
print(app[1] if len(app) >= 2 else "unread")' "$UR2A108" 2>/dev/null)"
check "$( [ "$UR2A108" = "$PLANREQ108" ] && echo pre11)|$(case "$N3N108" in [1-9]*) echo read ;; *) echo "unread:$N3N108" ;; esac)" "pre11|read" \
  "108-3n0 the run's service-plans requests read from 2a's record ($UR2A108), the same as 108-pre11's; the plugin's own client's second — QL-G1's raw read — is the run's request number $N3N108"
u99_set "plans_500_nth=$N3N108"
check "$(kv108 "$(uplans108)" nth)" "$N3N108" "108-3n1 the stand-in answers 500 to that request alone (plans_500_nth=$N3N108)"
fresh108; O3N108="$(run108c --check)"; T3N108="$(last108)"; a13keep108 "108-3n" "$O3N108" >/dev/null
check "$(checkgo108 "$O3N108")|$(noteline "$O3N108" SA "$(qtv108 p4.sanr1)$(qtv108 p4.sanr2)$(qtv108 p4.sanr3)")|$(has "$O3N108" "$(qtv108 inf108.okp)SA-G1 ")|$(has "$O3N108" "$SAG1NO108")|$( [ "$(n103 "$(kv108 "$(ureq108 "$T3N108")" n)")" -ge "$(n103 "$N3N108")" ] && echo asked)" \
      "yesnono0|0|0|samekey|0|yes|no|no|asked" "108-3n QL-G1's raw read of the plans answered 500: SA's capitals — the archived flags NOT READ AT STAGE A, NOT ESTABLISHED, SA-G1 TOO, N-QF13 named — and no SA-G1 line; GO (never a refusal, QF.15.7)"
u99_set
check "$(u99_state_102)|$(uplans108)" "base|$PL8_108" "108-3n* the stand-in at its base, its plans as at S0"
# ── QF-N5 (QD19) — master's own lines alone count (13 Dec, root docs/77 QD19; design §B.15): plugin.log ($IN_CONTAINER/data/
# plugin.log), kept first and put back; master's stamp in master's own zone (mstamp107). 3o as found (one line of another
# job where there is none); 3o′ a SLOW JOB line in another's form (the 30 Nov defect); 3p two [master] lines; 3p′ both. The
# weakened copy takes the "continue" line out: every line then counts, and 3p′ reads the other form's slow job too —
# caught. p4.n5echo and p4.n5echo2 tie the reading's field names and its NOT-ESTABLISHED rule to the script. ──
PLOG108="$PD/data/plugin.log"; pk108 plog108 "$PLOG108"
P5F108="$( [ -e "$PLOG108" ] && echo found || echo absent)"
[ -e "$PLOG108" ] || { printf '[%s] [sales_followup] RH108SECRET- a line of another job (108-3o)\n' "$(mstamp107 "$(fnow104)")" > "$PLOG108"; chown --reference="$PD/data" "$PLOG108"; }
cp -p "$PLOG108" "$STK108/plog-3o"
MK108="$(python3 -I -c 'import re, sys; m = re.search(r"strpos\(\$l, \x27([^\x27]+)\x27\)", sys.argv[1]); print(m.group(1) if m else "")' "$(qtv108 p4.n5cont)")"   # master_log()'s own form, as the script's reader keys on it
S5F108="$(grep -c 'SLOW JOB' "$STK108/plog-3o" 2>/dev/null)"
ST5_108="$(mstamp107 "$(fnow104)")"
L5X108="[$ST5_108] [cron] SLOW JOB followup_run 400s"; L5C108="[${ST5_108}${MK108}Cycle complete in 7.5s"; L5S108="[${ST5_108}${MK108}SLOW JOB followup_run 412s"
plog108() { cp -p "$STK108/plog-3o" "$PLOG108"; [ "$#" -eq 0 ] || printf '%s\n' "$@" >> "$PLOG108"; }   # plog108 [LINE…] — 3o's log with LINE… appended
check "$P5F108:$( [ -n "$MK108" ] && echo marker)|$(grep -cF -- "$MK108" "$PLOG108")|$(grep -c . "$PLOG108" | sed 's/^[1-9][0-9]*$/lines/')|$(grep -cF -- "$MK108" <<<"$L5X108")$(grep -cF -- "$MK108" <<<"$L5C108")$(grep -cF -- "$MK108" <<<"$L5S108")" \
      "$P5F108:marker|0|lines|011" "108-3o0 plugin.log as found ($P5F108$( [ "$P5F108" = absent ] && echo ', one line of another job written'): kept first, no line in master's own form; the planted SLOW JOB line in another's form, the two in master's"
N5T108="$(qtv108 p4.n5tail)"
for c108 in 3o: 3o2:X 3p:CS 3p2:CSX; do
  l108="108-${c108%%:*}"; a108=(); case "${c108#*:}" in *C*) a108+=("$L5C108") ;; esac; case "${c108#*:}" in *S*) a108+=("$L5S108") ;; esac; case "${c108#*:}" in *X*) a108+=("$L5X108") ;; esac
  plog108 ${a108[@]+"${a108[@]}"}
  fresh108; O108="$(run108c --check)"; a13keep108 "$l108" "$O108" >/dev/null
  case "${c108#*:}" in *C*) w108=" log=read master_lines=2 max_cycle_s=7.5 slow_jobs=1$N5T108" ;; *) w108=" log=read master_lines=0 max_cycle_s=NOT-ESTABLISHED slow_jobs=NOT-ESTABLISHED$N5T108" ;; esac
  check "$(checkgo108 "$O108")|$(noteline "$O108" QF-N5 "$w108")" "yesnono0|0|0|samekey|0|yes" \
    "$l108 QF-N5 with $( case "${c108#*:}" in '') echo 'no [master] line: master_lines=0 and both readings NOT-ESTABLISHED' ;; X) echo "a SLOW JOB line in another's form alone: still master_lines=0, NOT-ESTABLISHED" ;; CS) echo 'two [master] lines: master_lines=2 max_cycle_s=7.5 slow_jobs=1' ;; *) echo "both [master] lines and the other form's: slow_jobs=1 — only master's own lines count" ;; esac); a note, GO"
done
anc108 n5cont108 "$(qtv108 p4.n5cont)" '// rh108: the continue line taken out (108-3p2-w)'
mutant108 w108-3p2-cont n5cont108 -- --check; a13keep108 "108-3p2-w" "$MUT108" >/dev/null
check "$(noteline "$MUT108" QF-N5 " slow_jobs=$(( 2 + $(n103 "$S5F108") ))$N5T108")|$(checkgo108 "$MUT108")" "yes|yesnono0|0|0|samekey|0" \
  "108-3p2-w a weakened copy counting every line as master's reads the other form's slow job too ($(( 2 + $(n103 "$S5F108") )) over 3p′'s log) — caught (the script counts master's one)"
rm -f -- "${STK108:?}/plog-3o"
check "$(pb108 plog108)|$(stk108)" "same|0" "108-3p* plugin.log back as found ($P5F108)"
# ── The settings text (QD17) — 3q on 2a's --check (S0): 'not v10' as the workers read it and in the store row, a plain note in
# lower case; 5.18.107's capitals 'NOT v9' gone (the same reading finds them in 5.18.107's own script). 3q′ a READER CONTROL: a
# copy whose recorded prefix is the planted text's reads v10 in both places, GO ──
check "$(noteline "$O2A108" SA "$(qtv108 satxt108)$(qtr108 echo:satxto108 '$SA_TXT_V10' "$SATV108")$(qtv108 sarow108)$(qtr108 echo:sarowo108)$(qtr108 satail108 '$BASELINE_VERSION' "$BV108" '$EXPECTED_VERSION' "$V108")")|$(grep -cF -- "$(qtv108 p4.notv9)" <<<"$O2A108")|$(grep -cF -- "$(qtv108 p4.notv9)" "$DEPLOY108")|$( [ "$(grep -cF -- "$(qtv108 p4.notv9)" "$DEPLOY107")" -ge 1 ] && echo read107)" \
      "yes|0|0|read107" "108-3q the settings text 'not v10' as the workers read it and in the store row — a plain note, lower case (QD17); no 'NOT v9' anywhere in $V108's script or output (5.18.107's capitals, found in its own script)"
anc108 sav10108 "$(qtv108 p4.satv10a)" "$(qtv108 p4.satv10a)${TX107:0:12}\"; : \""
mutant108 w108-3q-v10 sav10108 -- --check; a13keep108 "108-3q-v10" "$MUT108" >/dev/null
check "$(noteline "$MUT108" SA "$(qtv108 satxt108)$(qtr108 echo:p4.satxtv10 '$SA_TXT_V10' "${TX107:0:12}")$(qtv108 sarow108)$(qtr108 echo:p4.sarowv10)$(qtr108 satail108 '$BASELINE_VERSION' "$BV108" '$EXPECTED_VERSION' "$V108")")|$(checkgo108 "$MUT108")" "yes|yesnono0|0|0|samekey|0" \
  "108-3q' a READER CONTROL (a copy recording the planted text's prefix, ${TX107:0:12}): the same reading says v10 as the workers read it and in the store row — the comparison is live; GO"
# ── 108-3z — S0 again, byte for byte: reset108 (it asserts S0 by its own --check), then every keep empty, no trigger, no copy
# left, the stand-in at its base, the kit's plan name in none of its state, every anchor the script's own (design §F: the
# next step starts from S0) ──
reset108 "108-3z"
check "$(snapeq108)|$(bookdig108)|$(logsha108)|$(ledgerx108)|$(digest108)|$(data94)|$(live)|$(installed108 "$B108F")|$(kept108)|$(kept107)|$(nskept107)|$(stk108)|$(LEFT108)|$(u99_state_102)|$(grep -cFf "$KITN108" "$U99/state.json")|$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)|$(ancc108)" \
      "same|$B0_108|$L0_108|$LX0_108|$DG0_108|$D0_108|$P107|0|0|0|0|0|none|base|0|0|0|$(ls "$AN108"/*.a 2>/dev/null | grep -c .)|-" \
  "108-3z the exit, S0 (design §F step 2's end, step 3's start): the snapshot's files, the book, migration.log, the ledger, every ladder and \$X key and the data as at S0; $P107 serving, every file $BV108's; nothing kept in any keep folder, no trigger armed, no weakened copy left, the stand-in uCRM at its base with no plan name of the pin's in it; every anchor of 108-1 to 108-3 the script's own text, once"
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-5 (part one), 108-4 (part one), 108-8's V1 rollbacks, then 108-4's D1 — design §F steps 3–5 (map-cases 108-4, 108-5,
# 108-8 8n and 8n′; design §B.6, §B.10, §B.16; M8 §2.2–§2.5, §5.2). Step 3 (S0 → S0): a deploy not confirmed (5a), the
# --after-only (5d) and the --rollback (5e, RB_NOTHING) while 5.18.107 serves, then the copy that did not complete (5h,
# .dhfail108 armed at the DEPLOY hold) and reset108. Step 4 (S0 → S0): the variant deploys, each reset108 → deploy → judged,
# every plant kept first and put back — 4c and 4c′ (MG-CA1's transient-WARNING note, and the same note withheld once H2
# alters the installed 092: QD6's known limit, design §B.16), 4d1–4d3 (SA-CA1's controls and comparison, weakened), 4d4
# (108-3l's uCRM state: none archived), 4e and 4e′ (NA-CA1 throwing, with its lead; a ledger checksum changed, with none),
# 4f (.sc108touch: LK-CA2 exact) — then 8n and 8n′ (V1's automatic rollback: verified, and not, .rbfail108). Step 5
# (S0 → S1): D1 — 4a, with 4b's late records written at the hold, 4g and 4h in it — master's close pass, the --after-only
# (4i, 4d5, 4b's LM-ON), 4b's two weakened copies, the records put back; the closing check reads S1. Every text a reading
# expects is a registered quoted text (design §B.9: this part's keys p5.*, part 2's inf108.* and part 3's where they serve),
# rendered with this rehearsal's values where the script's holds a variable (qtr108); every weakened copy's anchor one of
# them at count 1. Every deploy-mode case keeps A13's lines under its own name and asserts them held, every run that reaches
# stage R R18's (design §B.10: no case is re-run; a locks=dropped is that case's FAIL). Where map-cases and the script
# differ the script is right: 4a's GUARD wait comes before stage R (the script's V section), not after it.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-5 (part one). from S0, nothing deployed: DEPLOY not typed, --after-only and --rollback while $BV108 serves, and a copy that did not complete (.dhfail108) =="
# What these sections call from the earlier parts and the chain — said here once, before any run.
for f108 in reset108 tidy108 fresh108 run108c last108 rc108 hold108 csb1run108 v1run108 mutant108 weak108 anc108 a13keep108 r18keep108 \
            verd108 went108 quiet108 aft108 sget108 installed108 seedk108 sd108 kept108 log108 ledger108 ledgerx108 printed108 LOGW108 \
            states108 backups108 keysum108 armdh108 armsc108 armrb108 arm108 dhunblock108 LEFT108 snapeq108 qtr108 qtv108 jv108 js108 \
            uplans108 kv108 sv108 ph108 pinroot107 pinroot108 seedk107 sd107 kept107 kv107 nsd107 master106 qcheck106 idle104 fnow104 \
            mstamp107 order106 noteline okline failline spent99 u99_set u99_state_102 tag106 n103 has fails check live inst_ver data94; do
  declare -F "$f108" >/dev/null || { echo "refusing: 108-5's sections need $f108(), which the earlier parts and the chain did not define"; exit 2; }
done
for v108 in DEPLOY108 STATE108 OUT108 R108 KEEP108 KEEP107 P108 P108F V108 B108 B108F BV108 MW_DEP108 L2ON108 GA108 GM108 CM108 CM107 \
            P092_108 PIN092SHA108 PIN092MD5_108 SC092_108 MIGL108 DHB108 PA108 PB108 NAMES108 TZ7_107 U99 PD DATA REPO P SB; do
  [ -n "${!v108:-}" ] || { echo "refusing: 108-5's sections need $v108, which the earlier parts and the chain did not set"; exit 2; }
done

# ── this part's own small helpers and renderings (the hold actions plant through the chain's own writers; all else reads) ──
STK108="${STK108:-$R108/stk}"; mkdir -p "$STK108"; chmod 700 "$STK108"   # files kept by cp -p before a hook changes them (another part may name it first)
GS108="$(declare -f run108 | grep -oE 'GUARD_SECONDS=[0-9]+' | head -1 | cut -d= -f2)"   # run108's own GUARD_SECONDS (108-infra), read, never typed
GW108="$(qtv108 p5.guard)"; GW108="${GW108%%"%s"*}$GS108${GW108#*"%s"}"                # the GUARD line as the script prints it under run108
QW3_108="$(qtv108 p5.qwsay)"; QW3_108="${QW3_108//"%s"/interim}"                        # rb_qw_say's three words, all interim (108-pre7's sentences)
R7OK108="$(qtv108 inf108.r7id)$(qtv108 inf108.dbthe)$(qtv108 inf108.r7when)$(qtv108 inf108.dbjok)"   # R7's ok, as dredeploy108 composes it
PBX108="$(qtr108 p5.pbcmd '$REPO' "$REPO" '$BASELINE_COMMIT' "$B108")$(LOGW108 putback)"     # PUTBACK_CMD as the script prints it (its LOGW tail, 108-infra's LOGW108)
SCS108="$(qtv108 p5.scsep)"                                                             # the script's own " → " between a reading before and one after
fc108() { n103 "$(grep -c . "$SB/$1.fired" 2>/dev/null)"; }   # fc108 HOOK — how many times a stand-in hook has recorded firing
hl108() {   # hl108 NAME CMD… — a hold action's one seed call, its one line kept in $R108/logs/hold-NAME.json; succeeds only on a line of JSON
  local n="$1"; shift
  "$@" > "$R108/logs/hold-$n.json" 2>&1
  case "$(head -c1 "$R108/logs/hold-$n.json" 2>/dev/null)" in '{') return 0 ;; *) return 1 ;; esac
}
hj108() { head -n1 "$R108/logs/hold-$1.json" 2>/dev/null; }   # hj108 NAME — the line hl108 kept
aw108() {   # aw108 TAG [alter] — 4c's hold action (map-cases 4c): migration.log kept, then one checksum WARNING for 092 appended in the
            # runner's own format (rh107-seed log_keep, log_add: fixtures, said so); with alter, H2 armed as well — 4c′: at
            # stamp_copy's touch it appends one comment line to the installed 092 (108-infra h, its control inverted)
  hl108 "$1-keep" seedk107 "$(pinroot107)" log_keep "$1" && hl108 "$1-add" seedk107 "$(pinroot107)" log_add "$1" '"line":"warning092"' || return 1
  [ "${2:-}" != alter ] || : > "$SB/.alter092touch107"
}
pbv108() {   # pbv108 OUTPUT — the put-back paragraph after a copy (pb_para deploy|v1): its head|a switch line|QD25's restore|the NS
             # sentence|PUTBACK_CMD alone on its line|PUTBACK_HAZARD — expected yes|no|yes|yes|alone|yes where LK-B1 read both off
  echo "$(has "$1" "$(qtv108 p5.pbhead)")|$(has "$1" "$(qtv108 p5.pbkeys)")|$(has "$1" "$(qtv108 p5.pbrestore)")|$(has "$1" "$(qtv108 p5.pbns)")|$( [ "$(printed108 "$1" "$(qtr108 p5.pbcmd '$REPO' "$REPO" '$BASELINE_COMMIT' "$B108")")" = "$PBX108" ] && echo alone || echo other)|$(has "$1" "$(qtv108 p5.hazard)")"
}
vd108() { case "$(verd108 "$1")" in FAILED:[1-9]*) echo failed ;; *) verd108 "$1" ;; esac; }   # vd108 OUTPUT — failed for any FAILED verdict, else the verdict as read
w092_108() { n103 "$(kv107 "$(log108)" warning)"; }                                            # w092_108 — migration.log's checksum WARNING lines for 092
wleft108() {   # wleft108 — the weakened copies in the clone, by name: every scripts/.NAME.sh but the quarantine's pinned copy
               # .qpin.sh (quarantine-stray-store's qpin, kept by design for the whole chain; 5.18.104:4402 filters it the same way —
               # review 3, F45-1), never -newer "$DEPLOY108", which a deploy's checkout writes back after a copy made before the run
               # (review 1, P5-2); then its control, a copy planted, counted and removed — N:1
  local n0 n1
  n0="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"
  cp "$DEPLOY108" "$REPO/scripts/.zz108ctl5.sh"; n1="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"; rm -f "$REPO/scripts/.zz108ctl5.sh"
  echo "$n0:$(( n1 - n0 ))"
}
check "$( [ -n "$GS108" ] && case "$GW108" in *'%s'*) echo unrendered ;; *) echo guard ;; esac)|$(case "$QW3_108" in *'%s'*|'') echo unrendered ;; *) echo words ;; esac)|$(case "$PBX108" in *'<qtr108'*|'') echo unrendered ;; *) echo putback ;; esac)|$(case "$R7OK108" in *'<qtv108'*) echo unregistered ;; *) echo r7 ;; esac)|$(kept108)|$(kept107)" \
      "guard|words|putback|r7|0|0" \
  "108-5-0 this part's renderings from registered texts: the GUARD line with run108's own ${GS108:-?} s, rb_qw_say's three words, PUTBACK_CMD with the clone and $B108 and LOGW108's tail, R7's ok; nothing kept as it begins"

# ── S0 (design §F: 108-3's exit; reset108 returns to it from anywhere and says what a case left kept) ──
reset108 "108-5-S0"

# ── 5a — DEPLOY not typed (map-cases 5a): a deploy answered no at its question. Stage A runs whole (A13 among it), the backup,
# the state file and the LK key are written before the question (the run's own records), then "not confirmed" — nothing
# changed: 5.18.107 serving, every file 5.18.108 changes still 5.18.107's, the data as before; no LK-B1 pause (0 s). ──
D5A_108="$(data94)"
fresh108; O5A_108="$(run108c --answer no)"
check "$(has "$O5A_108" "$(qtv108 inf108.stopp)$(qtv108 inf108.notconfw)")$(has "$O5A_108" "$(qtv108 inf108.nochg)")$(went108 "$O5A_108")|$(fails "$O5A_108")|$(rc108)|$(quiet108)|$(installed108 "$B108F")|$(has "$O5A_108" "$(qtv108 p5.wait6)")|$(a13keep108 "108-5a" "$O5A_108")" \
      "yesyesyesyes|0|1|$B108|1|1|keymoved|$D5A_108|0|no|held" \
  "108-5a a deploy answered no at Type DEPLOY: 'not confirmed' and 'Nothing was changed', exit 1, after the GO line and the question — $B108 serving, every file $V108 changes still $BV108's, the data as before, no LK-B1 pause (0 s); the backup, the state file and the LK key it wrote before the question are its own records; A13's lines kept, held"
tidy108 "108-5a"   # its records into its case folder: what follows reads a run folder as a first run finds it

# ── 5d — --after-only while 5.18.107 serves (map-cases 5d): the mode's own stop, before stage A's readings. ──
D5D_108="$(data94)"
fresh108; O5D_108="$(run108c --after-only)"
check "$(has "$O5D_108" "$(qtv108 inf108.stopp)$(qtr108 p5.serves '${LIVE_BEFORE:-?}' "$B108" '$EXPECTED_PLUGIN_COMMIT' "$P108")")$(has "$O5D_108" "$(qtv108 inf108.nochg)")$(went108 "$O5D_108")|$(fails "$O5D_108")|$(rc108)|$(quiet108)|$(a13keep108 "108-5d" "$O5D_108")" \
      "yesyesnono|0|1|$B108|0|0|samekey|$D5D_108|none" \
  "108-5d --after-only while $B108 serves: '$(qtr108 p5.serves '${LIVE_BEFORE:-?}' "$B108" '$EXPECTED_PLUGIN_COMMIT' "$P108")', 'Nothing was changed', exit 1 — no question, no backup, no state file, the LK key as it was, the data as before; A13 not reached"

# ── 5e — --rollback while 5.18.107 serves (map-cases 5e; RB_NOTHING, 5.18.107's own form one release on: R7 107-8Rd*): nothing
# to roll back, no question, no backup and so no GUARD, no record; rb108 says LK-RB1 is not judged and reads master, Part QF's
# two switches and the three tax texts absolutely; RB's PERSONA prints its form — 108-pre10's RB measurement, cross-checked
# through the script's own PERSONA_RB_SIGNATURE. PASSED, exit 0. ──
D5E_108="$(data94)"
fresh108; O5E_108="$(run108c --rollback)"
check "$(rc108)|$(verd108 "$O5E_108")|$(fails "$O5E_108")|$(has "$O5E_108" "$(qtv108 inf108.notep)$(qtr108 p5.rbnothing '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108")")|$(has "$O5E_108" "$(qtv108 inf108.notep)$(qtr108 p5.lkrb1nj '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108")")|$(has "$O5E_108" "$(qtv108 inf108.typerb)")|$(has "$O5E_108" "$GW108")|$(quiet108)|$(a13keep108 "108-5e" "$O5E_108")" \
      "0|PASSED|0|yes|yes|no|no|$B108|0|0|samekey|$D5E_108|none" \
  "108-5e --rollback while $B108 serves (RB_NOTHING): 'nothing to roll back; running the rollback checks', LK-RB1 not judged (no ROLLBACK typed, no reading from before a put-back), no question, no GUARD wait (no backup), no record written, the data as before — PASSED, exit 0"
check "$(has "$O5E_108" "$(qtv108 inf108.okp)$(qtr108 p5.rbmaster '$MASTER' "$(sv108 "" MASTER)" '$BASELINE_VERSION' "$BV108")")|$(has "$O5E_108" "$(qtv108 inf108.notep)$(qtv108 p5.rbqfoff)")|$(has "$O5E_108" "$(qtv108 inf108.notep)$(qtv108 p5.rbqwa)$QW3_108$(qtv108 p5.rbqwn)")|$(okline "$O5E_108" LM-RB1 "$(qtr108 p5.lmrb1 '$BASELINE_VERSION' "$BV108")")|$(okline "$O5E_108" RB "$(qtr108 p5.rbps '$BASELINE_VERSION' "$BV108" '$PS_RB' "$(sv108 "" PERSONA_RB_SIGNATURE)")")" \
      "yes|yes|yes|yes|yes" \
  "108-5e' rb108 with nothing rolled back: master $BV108's byte for byte; Part QF's two switches off in every place (9137's note); the three tax texts QF-O12's interim sentence, nothing to restore (9163's); LM-RB1 the masked lines in place; RB's PERSONA $BV108's prompt, its form the script's PERSONA_RB_SIGNATURE (108-pre10's RB measurement)"

# ── 5h — the copy did not complete (map-cases 5h; design §B.6, 5.18.91's rc=2 precedent): .dhfail108 armed at the DEPLOY hold
# (H8: at deploy-hybrid's own read of the /data mount it makes one folder where the release adds its first library, so the
# copy's tar fails on that file, goes on with the rest and exits 2, and deploy-hybrid — set -euo pipefail — stops before it
# writes the record). The script says so at once, takes no wait on the container, and stops with PUTBACK_HAZARD, the put-back
# paragraph (pb_para deploy: no switch line, LK-B1 having read both off; QD25's restore; the NS sentence) and PUTBACK_CMD
# alone. rc=2 is tar's fatal status under deploy-hybrid's set -e (5.18.91's 1ad). No GUARD (stopped before V). ──
DH5H0_108="$(fc108 dhfail108)"
csb1run108 "108-5h" "$DEPLOY108" -- armdh108; O5H_108="$HOLDOUT108"
check "$HOLDSAW108|$HOLDRC108|$(( $(fc108 dhfail108) - DH5H0_108 ))|$( [ -e "$SB/.dhfail108" ] && echo unspent || echo spent)|$( [ -f "$DHB108/.rh108-dhfail-blocker" ] && echo blocked || echo absent)|$(rc108)|$(fails "$O5H_108")|$(live)|$(went108 "$O5H_108")|$(a13keep108 "108-5h" "$O5H_108")" \
      "yes|0|1|spent|blocked|1|0|$B108|yesyes|held" \
  "108-5h .dhfail108 armed at the DEPLOY hold (H8): it fires once, at deploy-hybrid's read of the mount, and is spent — the copy's tar meets the folder at ${DHB108#$PD/} and deploy-hybrid stops before its record: exit 1, no FAIL line, the record still names $B108; A13 held"
check "$(has "$O5H_108" "$(qtv108 inf108.notep)$(qtv108 p5.dhstop)")|$(has "$O5H_108" "$(qtv108 inf108.stopp)$(qtr108 p5.dhnoverify '$RC' 2 '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108" '$EXPECTED_VERSION' "$V108")")|$(has "$O5H_108" "$(qtv108 p5.further)")|$(pbv108 "$O5H_108")|$(has "$O5H_108" "$(qtv108 inf108.okp)$(qtr108 p5.servesok '$LIVE_AFTER' "$P108")")|$(has "$O5H_108" "$GW108")" \
      "yes|yes|yes|yes|no|yes|yes|alone|yes|no|no" \
  "108-5h' 'deploy-hybrid.sh stopped before it wrote the container's record', then the stop 'deploy did not verify (rc=2): the container's record still names $B108 ($BV108), so the copy itself did not complete …' and 'Nothing further was done'; PUTBACK_HAZARD; pb_para deploy — its head, no switch line (LK-B1 read both off), QD25's restore, the NS sentence; PUTBACK_CMD alone on its line; no 'container serves', no GUARD wait"
echo "  note  RH-NOTE 108-5h: the partial copy as the blocker left it — $(installed108 "$B108F") file(s) $V108 changes or adds now not $BV108's (GNU tar went on past the one file it could not write, then exited 2; deploy-hybrid stopped before its record) — 5.18.91's 1ad; the owner's put-back is the printed command, the harness's is reset108 (install_commit)"
check "$(dhunblock108)|$(LEFT108)" "removed|none" "108-5h* the blocker taken away (the hook's own folder, only its marker inside); no trigger left armed"
reset108 "108-5h**"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# Step 4 — the variant deploys, each from S0 (reset108), DEPLOY typed under the clock, judged; every plant kept first and put
# back before the next. A FAILED deploy leaves 5.18.108 serving (a failure after the copy means the rollback, never an
# automatic one); the next reset108 installs 5.18.107 as Git has it.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-4 (part one). the variant deploys, each from S0: MG-CA1's transient-WARNING note and its withholding (QD6), SA-CA1's controls and none archived, NA-CA1 throwing and a checksum changed, LK-CA2 exact; then 108-8's V1 rollback, verified and not =="

# ── 4c — MG-CA1's transient-WARNING note (QD6; map-cases 4c): a checksum WARNING for 092 in migration.log, planted at the hold
# (the log kept first). MG-CA1 and NA-CA1 hold and the installed 092 reads the pin's sha256, so the note names the count —
# the planted line beside those before it (no boot logs one: the copy rewrites 092 with the same bytes). PASSED. ──
reset108 "108-4c-S0"
N4C_108="$(w092_108)"
csb1run108 "108-4c" "$DEPLOY108" -- aw108 l4c108; O4C_108="$HOLDOUT108"
check "$HOLDSAW108|$HOLDRC108|$(sd107 "$(hj108 l4c108-keep)" fixture)$(sd107 "$(hj108 l4c108-add)" fixture)|$(verd108 "$O4C_108")|$(rc108)|$(live)|$(installed108 "$P108F")|$(a13keep108 "108-4c" "$O4C_108")|$(r18keep108 "108-4c" "$O4C_108")" \
      "yes|0|11|PASSED|0|$P108|0|held|held" \
  "108-4c migration.log kept, one checksum WARNING for 092 appended at the DEPLOY hold (rh107-seed, fixtures): the deploy PASSED (exit 0), $P108 serving, every file as the pin has it; A13 and R18 held"
check "$(okline "$O4C_108" MG-CA1 "$(qtv108 inf108.mgca1ok)")|$(okline "$O4C_108" NA-CA1 "$(qtv108 p5.naok)")|$(noteline "$O4C_108" MG-CA1 "$(qtr108 p5.mgwarn '$wl' "$(( N4C_108 + 1 ))")")" \
      "yes|yes|yes" \
  "108-4c' MG-CA1 and NA-CA1 ok on a fresh copy, so the note names migration.log's $(( N4C_108 + 1 )) checksum WARNING line(s) for 092 ($N4C_108 before the plant, one planted) as the copy's own rewrite of the same bytes, read mid-write — the installed 092 at the pin's sha256, the note's own reading"
check "$(sd107 "$(seedk107 "$(pinroot107)" log_back l4c108)" fixture)|$(kept107)" "1|0" "108-4c* migration.log back from its keep; nothing kept"

# ── 4c′ — the note withheld (QD6; design §B.16, a known limit): 4c's plant, and H2 armed at the hold. At stamp_copy's touch H2
# appends one comment line to the installed 092 (092 is on disk now, 108-infra h), so the note's own reading (r1) is bad and
# the note is withheld while MG-CA1 and NA-CA1 hold — the positive control that r1 alone withheld it. An installed 092
# changed after the copy fails no check: the ledger (MG-CA1) and the reader (NA-CA1) bind the book, the file binds only this
# note, and R1 reads only the delta. Asserted: the note withheld; recorded: the rest. The installed 092 kept by cp -p first. ──
reset108 "108-4c'-S0"
N4P_108="$(w092_108)"; AF4P_108="$(fc108 alter092touch107)"; cp -p "$P092_108" "$STK108/092-4cp"
csb1run108 "108-4c'" "$DEPLOY108" -- aw108 l4cp108 alter; O4P_108="$HOLDOUT108"
check "$HOLDSAW108|$HOLDRC108|$(sd107 "$(hj108 l4cp108-add)" fixture)|$(( $(fc108 alter092touch107) - AF4P_108 ))|$( [ -e "$SB/.alter092touch107" ] && echo unspent || echo spent)|$( [ "$(sha256sum < "$P092_108" | cut -c1-64)" != "$PIN092SHA108" ] && echo altered)|$(tail -n1 "$P092_108" | grep -c '^-- RH107SECRET-')|$(live)|$(a13keep108 "108-4c'" "$O4P_108")" \
      "yes|0|1|1|spent|altered|1|$P108|held" \
  "108-4c'0 4c's plant at the hold and H2 armed beside it: H2 lands once at stamp_copy's touch and is spent — the installed 092 one comment line longer, not the pin's sha256; $P108 serving; A13 held"
check "$(noteline "$O4P_108" MG-CA1 "$(qtv108 p5.mgwarnt)")|$(okline "$O4P_108" MG-CA1 "$(qtv108 inf108.mgca1ok)")|$(okline "$O4P_108" NA-CA1 "$(qtv108 p5.naok)")" "no|yes|yes" \
  "108-4c' the note withheld (QD6): MG-CA1 and NA-CA1 hold on a fresh copy, so the one condition that failed is the note's own reading of the installed 092 (r1) — design §B.16"
echo "  note  RH-NOTE 108-4c' (design §B.16; root docs/77 §QF.15.3 QD6, a known limit): with the installed 092 changed after the copy the run reads $(verd108 "$O4P_108") (exit $(rc108)), $(fails "$O4P_108") FAIL line(s)$( [ "$(n103 "$(fails "$O4P_108")")" = 0 ] || echo " ($(grep -E '^  FAIL  ' <<<"$O4P_108" | awk '{print $2}' | sort -u | paste -sd, -))"); migration.log holds $(w092_108) checksum WARNING line(s) for 092 ($N4P_108 before, one planted; the rest the boots' own over the changed file) — the ledger and the reader bind the book, the file binds only the withheld note; R1 reads only the delta"
cp -p "$STK108/092-4cp" "$P092_108" && rm -f "$STK108/092-4cp"
check "$(sha256sum < "$P092_108" | cut -c1-64)|$( [ -e "$STK108/092-4cp" ] && echo left || echo gone)|$(sd107 "$(seedk107 "$(pinroot107)" log_back l4cp108)" fixture)|$(kept107)|$(LEFT108)" "$PIN092SHA108|gone|1|0|none" \
  "108-4c'* the installed 092 back at the pin's sha256 (cp -p from its keep), migration.log back from its keep; nothing kept, no trigger left"
# its weakened copy (map-cases 4c′): the note's condition without r1 — the same plants print the note: caught
reset108 "108-4c'w-S0"
anc108 c4cr1 "$(qtv108 p5.r1anchor)" '  if [ -n "$ok1" ] && [ -n "$ok2" ]; then'
cp -p "$P092_108" "$STK108/092-4cw"; WK4C_108="$(weak108 c4c-r1 c4cr1)"
R108_MUTANT_OUT=1 csb1run108 "108-4c'*" "$WK4C_108" -- aw108 l4cw108 alter; O4W_108="$HOLDOUT108"; WL4C_108="$(wleft108)"; rm -f "$WK4C_108"
check "$HOLDSAW108|$HOLDRC108|$( [ "$(sha256sum < "$P092_108" | cut -c1-64)" != "$PIN092SHA108" ] && echo altered)|$(noteline "$O4W_108" MG-CA1 "$(qtv108 p5.mgwarnt)")|$(a13keep108 "108-4c'*" "$O4W_108")" "yes|0|altered|yes|held" \
  "108-4c'** a weakened copy whose note no longer asks r1 prints the note over the same changed 092 — caught: r1 is what withholds it"
cp -p "$STK108/092-4cw" "$P092_108" && rm -f "$STK108/092-4cw"
check "$(sha256sum < "$P092_108" | cut -c1-64)|$(sd107 "$(seedk107 "$(pinroot107)" log_back l4cw108)" fixture)|$(kept107)|$(LEFT108)|$WL4C_108|$(wleft108)" "$PIN092SHA108|1|0|none|1:1|0:1" \
  "108-4c'*** the installed 092 and migration.log back; nothing kept, no trigger left, no weakened copy left in the clone — read by name (the copy counted after its run's checkout, before its rm), each reading's planted control counted"

# ── 4d1–4d3 — SA-CA1's controls and its comparison, weakened (map-cases 4d1–4d3): each a deploy from S0 that FAILS on exactly
# SA-CA1's one line, the copy's anchor the script's own (registered) line. ──
SA1_108="$(qtv108 p5.sa1on)"; anc108 c4d1 "$SA1_108" "$(printf '%s' "$SA1_108" | sed "s/'archived' => true]/'archived' => false]/")"
SA2_108="$(qtv108 p5.sa2on)"; anc108 c4d2 "$SA2_108" "$(printf '%s' "$SA2_108" | sed "s/'archived' => 1]/'archived' => true]/")"
anc108 c4d3 "$(qtv108 p5.saw)" '  w="-1"; : "$SA_ARCH"'   # review 1, P5-1: never a prefix of its own anchor (weak108 asserts the replacement once more after it); count 0 in the script
reset108 "108-4d1-S0"
fresh108; mutant108 c4d1-sa1 c4d1 -- --answer DEPLOY
check "$(failline "${MUT108:-}" SA-CA1 "$(qtv108 p5.sactl1)")|$(verd108 "${MUT108:-}")|$(fails "${MUT108:-}")|${MUTRC108:-}|$(live)|$(a13keep108 "108-4d1" "${MUT108:-}")" "yes|FAILED:1|1|1|$P108|held" \
  "108-4d1 SA-CA1's positive control weakened (its planted archived true row made false): the deploy FAILS on SA-CA1 alone — 'the planted row read archived true was not left out' — caught"
reset108 "108-4d2-S0"
fresh108; mutant108 c4d2-sa2 c4d2 -- --answer DEPLOY
check "$(failline "${MUT108:-}" SA-CA1 "$(qtv108 p5.sactl2)")|$(verd108 "${MUT108:-}")|$(fails "${MUT108:-}")|${MUTRC108:-}|$(live)|$(a13keep108 "108-4d2" "${MUT108:-}")" "yes|FAILED:1|1|1|$P108|held" \
  "108-4d2 SA-CA1's negative control weakened (its planted archived 1 row made true): the deploy FAILS on SA-CA1 alone — 'the planted row read archived 1 was left out' (only true may count) — caught"
reset108 "108-4d3-S0"
TID4D3_108="$(kv108 "$(uplans108)" trueids)"
fresh108; mutant108 c4d3-saw c4d3 -- --answer DEPLOY
check "$(failline "${MUT108:-}" SA-CA1 "$(qtr108 p5.sanot '$SA_ARCH' "$TID4D3_108")")|$(verd108 "${MUT108:-}")|$(fails "${MUT108:-}")|${MUTRC108:-}|$(live)|$(a13keep108 "108-4d3" "${MUT108:-}")" "yes|FAILED:1|1|1|$P108|held" \
  "108-4d3 SA-CA1's comparison weakened (the expected list the planted control alone): the deploy FAILS on SA-CA1 alone — the installed code leaves out #$TID4D3_108 too, beside -1 — caught"

# ── 4d4 — none archived (map-cases 4d4): 108-3l's uCRM state — the snapshot's plans without the two archived rows 108-pre8
# planted (their ids part 3's, the rows read from base.json) — then a deploy: SA's 'none archived', SA-G1 ok, SA-CA1 ok on
# 0 plan(s) (no ids: split and feed leave out only the planted control). PASSED. The stand-in's state back to its base. ──
reset108 "108-4d4-S0"
PL4D4_108="$(python3 -I - "$U99/base.json" "$PA108" "$PB108" <<'PY' 2>/dev/null
import json, sys
d = json.loads(open(sys.argv[1], 'rb').read().decode('utf-8'))
ids = (int(sys.argv[2]), int(sys.argv[3]))
p = d.get('plans') if isinstance(d, dict) else None
assert isinstance(p, list) and sum(1 for r in p if isinstance(r, dict) and r.get('id') in ids) == 2, 'plans'
q = [r for r in p if not (isinstance(r, dict) and r.get('id') in ids)]
assert len(q) == len(p) - 2 and all('archived' not in r for r in q if isinstance(r, dict)), 'rows'
print(json.dumps(q))
PY
)" || echo "p5:4d4-plans" >> "$SB/anchor-missing"
UB4D4_108="$(uplans108 "$U99/base.json")"
u99_set "plans=$PL4D4_108"; UP4D4_108="$(uplans108)"; N4D4_108="$(kv108 "$UP4D4_108" rows)"
check "$(u99_state_102)|$N4D4_108|$(kv108 "$UP4D4_108" true)|$(kv108 "$UP4D4_108" other)|$(kv108 "$UP4D4_108" noflag)" \
      "changed|$(( $(n103 "$(kv108 "$UB4D4_108" rows)") - 2 ))|0|0|$(( $(n103 "$(kv108 "$UB4D4_108" rows)") - 2 ))" \
  "108-4d4-0 108-3l's uCRM state: the snapshot's plans without #$PA108 and #$PB108 — $N4D4_108 plans, none archived, every one with no flag (this rehearsal's reader of SA's rule)"
fresh108; O4D4_108="$(run108c --answer DEPLOY)"
check "$(verd108 "$O4D4_108")|$(rc108)|$(live)|$(noteline "$O4D4_108" SA "$(qtv108 saplans108)$(qtr108 p5.sanone '$rows' "$N4D4_108")$(qtr108 sanoflag108 '$nf' "$N4D4_108")")|$(has "$O4D4_108" "$(qtv108 inf108.okp)$(qtv108 inf108.sag1zero)")|$(okline "$O4D4_108" SA-CA1 "$(qtv108 p5.saok)" "$(qtr108 p5.saokn '${SA_ARCH_N:-?}' "$(kv108 "$UP4D4_108" true)")$(qtv108 p5.saokkeep)$(qtv108 p5.sacache)")|$(a13keep108 "108-4d4" "$O4D4_108")|$(r18keep108 "108-4d4" "$O4D4_108")" \
      "PASSED|0|$P108|yes|yes|yes|held|held" \
  "108-4d4 none archived: SA reads $N4D4_108 plans, none archived exactly true, every one with no flag; SA-G1 no plan reads archived exactly true; SA-CA1 the installed code leaves out exactly the 0 plan(s) and keeps every other, its two controls holding, the assistant's 60-second cache and the website's named (public_prices_cache.json, max-age=300; QD18, QD34) — PASSED, $P108 serving; A13 and R18 held"
u99_set
check "$(u99_state_102)|$(uplans108)" "base|$UB4D4_108" "108-4d4* the stand-in uCRM's state back to its base (u99_set): the archived rows as 108-pre8 planted them"

# ── 4e — NA-CA1 throws: the one lead kept (QD7; map-cases 4e). wa_no_ai renamed at the hold (rh107-seed ledger092 rename, the
# book kept first): stage A read 092 whole, after the copy MG-CA1 reads it not whole (table=0), NA-CA1's probe 1 throws, R7
# the ledger the same; the FAILED summary leads in capitals — no Uganda customer gets an AI reply — and its verdict names the
# rollback, never an automatic one. The book back from its keep. ──
reset108 "108-4e-S0"
csb1run108 "108-4e" "$DEPLOY108" -- hl108 r4e108 seedk107 "$(pinroot107)" ledger092 r4e108 '"what":"rename"'; O4E_108="$HOLDOUT108"
V4E_108="$(verd108 "$O4E_108")"; N4E_108="${V4E_108#FAILED:}"
check "$HOLDSAW108|$HOLDRC108|$(sd107 "$(hj108 r4e108)" fixture)|$(sd107 "$(hj108 r4e108)" table)|$(vd108 "$O4E_108")|$(rc108)|$(live)|$(a13keep108 "108-4e" "$O4E_108")|$(r18keep108 "108-4e" "$O4E_108")" \
      "yes|0|1|0|failed|1|$P108|held|held" \
  "108-4e wa_no_ai renamed at the DEPLOY hold (rh107-seed, the book kept first): the deploy FAILED after the copy, exit 1, $P108 serving; A13 and R18 held"
check "$(failline "$O4E_108" MG-CA1 "$(qtv108 p5.mgnotwhole)" 'table=0')|$(failline "$O4E_108" NA-CA1 "$(qtv108 p5.nathrew)" "$(qtv108 p5.nathrewt)")|$(okline "$O4E_108" R7 "$R7OK108")|$(grep -cxF -- "$(qtv108 p5.lead)" <<<"$O4E_108")|$(has "$O4E_108" "  $V108 ($MW_DEP108): $N4E_108$(qtv108 inf108.failedw)$(qtv108 p5.failna)")" \
      "yes|yes|yes|1|yes" \
  "108-4e' MG-CA1 not whole on a fresh copy (table=0); NA-CA1 'does not read the way the worker reads it … probe 1 threw'; R7 the ledger's last row the same; the summary's capitals 'NO UGANDA CUSTOMER GETS AN AI REPLY …' (QD7) and the verdict '$N4E_108 FAILED — a failure after the copy means the rollback …, never an automatic one …'"
check "$(sd107 "$(seedk107 "$(pinroot107)" ledger092_undo r4e108 '"what":"rename"')" fixture)|$(ledger108)|$(kept107)" "1|mig092=1 wa_no_ai=table|0" \
  "108-4e* the book back from its keep, wa_no_ai with it; nothing kept"
# its weakened copy (map-cases 4e): MG_SAY never set — the same plant, NA-CA1 still FAILS, and the lead is gone: caught
reset108 "108-4e-w-S0"   # review 1, P5-3: its own labels — tag106 maps ' and * alike, so "108-4e*" shared 4e′'s case, A13 and hold files
anc108 c4esay "$(qtv108 p5.mgsay)" '  case "$NA_CA1_R|$NA_P1" in "bad|?"*) MG_SAY="" ;; esac'
WK4E_108="$(weak108 c4e-say c4esay)"
R108_MUTANT_OUT=1 csb1run108 "108-4e-w" "$WK4E_108" -- hl108 r4ew108 seedk107 "$(pinroot107)" ledger092 r4ew108 '"what":"rename"'; O4EW_108="$HOLDOUT108"; WL4E_108="$(wleft108)"; rm -f "$WK4E_108"
check "$HOLDSAW108|$HOLDRC108|$(failline "$O4EW_108" NA-CA1 "$(qtv108 p5.nathrew)" "$(qtv108 p5.nathrewt)")|$(grep -cxF -- "$(qtv108 p5.lead)" <<<"$O4EW_108")|$(has "$O4EW_108" "$(qtv108 p5.failna)")|$(has "$O4EW_108" "$(qtv108 p5.failplain)")|$(a13keep108 "108-4e-w" "$O4EW_108")" \
      "yes|0|yes|0|no|yes|held" \
  "108-4e** a weakened copy that never sets the lead: NA-CA1's probe 1 still throws, but no capitals and the plain verdict — caught"
check "$(sd107 "$(seedk107 "$(pinroot107)" ledger092_undo r4ew108 '"what":"rename"')" fixture)|$(ledger108)|$(kept107)|$WL4E_108|$(wleft108)" "1|mig092=1 wa_no_ai=table|0|1:1|0:1" \
  "108-4e*** the book back from its keep; nothing kept, no weakened copy left in the clone — read by name (the copy counted after its run's checkout, before its rm), each reading's planted control counted"

# ── 4e′ — a checksum change, no lead (map-cases 4e′): 092's ledger checksum rewritten at the hold (rh107-seed ledger092
# checksum, the original kept): MG-CA1 not whole (its cks the planted one), R7 the ledger CHANGED since stage A, NA-CA1 ok,
# no capitals; the verdict the plain one. The checksum back. ──
reset108 "108-4e'-S0"
csb1run108 "108-4e'" "$DEPLOY108" -- hl108 r4ec108 seedk107 "$(pinroot107)" ledger092 r4ec108 '"what":"checksum"'; O4EC_108="$HOLDOUT108"
X4EC_108="$(hj108 r4ec108)"; LX4EC_108="$(ledgerx108)"
check "$HOLDSAW108|$HOLDRC108|$(sd107 "$X4EC_108" fixture)|$( [ "$(sd107 "$X4EC_108" was)" = "${PIN092MD5_108:0:16}" ] && [ -n "$(sd107 "$X4EC_108" now)" ] && [ "$(sd107 "$X4EC_108" now)" != "$(sd107 "$X4EC_108" was)" ] && echo other)|$(vd108 "$O4EC_108")|$(rc108)|$(live)|$(a13keep108 "108-4e'" "$O4EC_108")" \
      "yes|0|1|other|failed|1|$P108|held" \
  "108-4e' 092's ledger checksum rewritten at the DEPLOY hold from the pin's md5 to another (rh107-seed, the original kept): the deploy FAILED after the copy, exit 1, $P108 serving; A13 held"
check "$(failline "$O4EC_108" MG-CA1 "$(qtv108 p5.mgnotwhole)" "cks=$(sd107 "$X4EC_108" now)")|$(failline "$O4EC_108" R7 "$(qtv108 p5.ledchg)$(qtv108 inf108.r7when) (" "$SCS108$(kv108 "$LX4EC_108" rows):$(sv108 "" MIG107_LAST):$(sd107 "$X4EC_108" now)" "$(qtr108 p5.r7none '$EXPECTED_VERSION' "$V108")")|$(okline "$O4EC_108" NA-CA1 "$(qtv108 p5.naok)")|$(grep -cxF -- "$(qtv108 p5.lead)" <<<"$O4EC_108")|$(has "$O4EC_108" "$(qtv108 p5.failplain)")" \
      "yes|yes|yes|0|yes" \
  "108-4e'' MG-CA1 not whole (cks the planted one); R7 'the migration ledger CHANGED since this run's stage A' (to the planted checksum) — $V108 adds no migration and this run applies none; NA-CA1 ok; no capitals, the plain verdict ('do not roll back on your own unless staff or customers are affected')"
check "$(sd107 "$(seedk107 "$(pinroot107)" ledger092_undo r4ec108 '"what":"checksum"')" fixture)|$(kv108 "$(ledgerx108)" cks092)|$(kept107)" "1|${PIN092MD5_108:0:16}|0" \
  "108-4e'* 092's ledger checksum back (the pin's md5); nothing kept"

# ── 4f — LK-CA2 exact only (QD5; map-cases 4f; the live counterpart of keepcheck's K4b): .sc108touch armed at the hold — at
# stamp_copy's touch, after the copy's baseline, one _schema_checks row through rh108-seed sc_add (kept first): LK-CA2 FAILS,
# the row in its after-list and not its before-list. R7 the ledger the same. sc_back after. ──
reset108 "108-4f-S0"
SC4F0_108="$(fc108 sc108touch)"
csb1run108 "108-4f" "$DEPLOY108" -- armsc108; O4F_108="$HOLDOUT108"
SC4F_108="$(grep . "$R108/boot/sc108touch.out" 2>/dev/null | tail -n1)"; SCR4F_108="$(sd108 "$SC4F_108" row)"
check "$HOLDSAW108|$HOLDRC108|$(( $(fc108 sc108touch) - SC4F0_108 ))|$( [ -e "$SB/.sc108touch" ] && echo unspent || echo spent)|$(sd108 "$SC4F_108" op)|$(sd108 "$SC4F_108" kept)|$( [ -n "$SCR4F_108" ] && echo row)|$(vd108 "$O4F_108")|$(rc108)|$(live)|$(a13keep108 "108-4f" "$O4F_108")|$(r18keep108 "108-4f" "$O4F_108")" \
      "yes|0|1|spent|sc_add|_schema_checks|row|failed|1|$P108|held|held" \
  "108-4f .sc108touch armed at the DEPLOY hold: H10 fires once at stamp_copy's touch and is spent — one _schema_checks row through sc_add ($SCR4F_108), the table kept first; the deploy FAILED, exit 1, $P108 serving; A13 and R18 held"
LK4F_108="$(grep -F -- "$(qtv108 inf108.failp)$(qtv108 inf108.lkca2)$(qtv108 p5.scchg)$(qtv108 inf108.acrosscopy) (" <<<"$O4F_108" | head -1)"
SCX4F_108="${LK4F_108#*"$(qtv108 inf108.acrosscopy) ("}"; SCX4F_108="${SCX4F_108%%"$(qtr108 p5.scnone '$EXPECTED_VERSION' "$V108" '$BASELINE_VERSION' "$BV108")"*}"
check "$( [ -n "$LK4F_108" ] && echo fail)|$(has "$LK4F_108" "$(qtr108 p5.scnone '$EXPECTED_VERSION' "$V108" '$BASELINE_VERSION' "$BV108")")|$(tr ' ' '\n' <<<"${SCX4F_108#*"$SCS108"}" | grep -cxF -- "${SCR4F_108:-none}")|$(tr ' ' '\n' <<<"${SCX4F_108%%"$SCS108"*}" | grep -cxF -- "${SCR4F_108:-none}")|$(okline "$O4F_108" R7 "$R7OK108")" \
      "fail|yes|1|0|yes" \
  "108-4f' LK-CA2 'a _schema_checks row changed across the copy … none may be added or changed: neither $V108's first boot nor a rollback to $BV108 applies a migration' — the planted row in its after-list and not its before-list (exact equality, QD5); R7 the ledger's last row the same"
SB4F_108="$(seedk108 "$(pinroot108)" sc_back sc108touch)"
check "$(sd108 "$SB4F_108" op)|$(sd108 "$SB4F_108" since)|$(kept108)|$(LEFT108)" "sc_back|as-planted|0|none" "108-4f* _schema_checks put back row for row (sc_back), as the hook left it; nothing kept, no trigger left"

# ── 8n — V1's automatic rollback (map-cases 8n): .redirect108 armed at the DEPLOY hold (v1run108: V1 FAIL, ROLLING BACK with
# every switch kept, LK-RB1 against the deploy's LK-B1, the stop 'rolled back (serves 771a3c1)', exit 1, H9 spent, 771a3c1
# serving, then the quarantine's --check). Beside it: QC-RB2's note, rb108's Part QF off and tax texts interim, LM-RB1, the
# copy time recorded in the deploy's state file, no GUARD wait (6 s: GUARD comes after V). ──
reset108 "108-8n-S0"
v1run108 "108-8n"
check "$(has "$V1RD108" "$(qtv108 inf108.notep)$(qtv108 p5.qcrb2)")|$(has "$V1RD108" "$(qtv108 inf108.notep)$(qtv108 p5.rbqfoff)")|$(has "$V1RD108" "$(qtv108 inf108.notep)$(qtv108 p5.rbqwa)$QW3_108$(qtv108 p5.rbqwn)")|$(okline "$V1RD108" LM-RB1 "$(qtr108 p5.lmrb1 '$BASELINE_VERSION' "$BV108")")|$(has "$V1RD108" "$GW108")|$(fails "$V1RD108")|$(case "$(sget108 "$STATE108" RB_COPY_AT)" in [0-9]*) echo copied ;; *) echo none ;; esac)|$(a13keep108 "108-8n" "$V1RD108")|$(LEFT108)" \
      "yes|yes|yes|yes|no|1|copied|held|none" \
  "108-8n' V1's automatic rollback, beside v1run108's own reading: QC-RB2 counted after it; RB108 Part QF's two switches off in every place, the three tax texts interim (nothing to restore); LM-RB1 the masked lines in place; no GUARD wait; V1's FAIL the only FAIL; the put-back's copy time in the deploy's state file; A13 held; no trigger left"

# ── 8n′ — not verified (map-cases 8n′): .redirect108 and .rbfail108 armed at the DEPLOY hold. V1 redirects, the rollback runs,
# and the record's first read naming 771a3c1 after one naming 5.18.108 answers 0000000 once (H7), so the put-back does not
# verify: the stop 'the automatic rollback did not complete …', PUTBACK_HAZARD, pb_para v1 (no switch line, QD25's restore,
# the NS sentence) and PUTBACK_CMD alone; no RB108. The record itself names 771a3c1 (live= read after H7 is spent). ──
reset108 "108-8n'-S0"
RF8N_108="$(fc108 rbfail108)"
arm8nb108() { arm108 && armrb108; }   # 8n′'s hold action: H9 and H7 together
hold108 "108-8n'" "$(qtv108 inf108.typedeploy)" DEPLOY -- arm8nb108; O8NB_108="$HOLDOUT108"
check "$HOLDSAW108|$HOLDRC108|$(has "$O8NB_108" "$(qtv108 inf108.failp)$(qtv108 inf108.v1fail)")|$(has "$O8NB_108" "$(qtv108 inf108.rollhd)$BV108$(qtv108 inf108.rolltail)")|$(has "$O8NB_108" "$(qtv108 inf108.stopp)$(qtv108 p5.v1notdone)$B108$(qtr108 p5.v1nd2 '$EXPECTED_VERSION' "$V108" '$BASELINE_VERSION' "$BV108")")|$(has "$O8NB_108" "$(qtv108 inf108.lkrb1ok)")|$(has "$O8NB_108" "$(qtv108 inf108.stopp)$(qtv108 inf108.v1stop)")|$(has "$O8NB_108" "$(qtv108 p5.further)")|$(fails "$O8NB_108")|$(rc108)|$(spent99 .redirect108)|$(( $(fc108 rbfail108) - RF8N_108 ))|$(LEFT108)|$(live)|$(case "$(sget108 "$STATE108" RB_COPY_AT)" in [0-9]*) echo copied ;; *) echo none ;; esac)|$(a13keep108 "108-8n'" "$O8NB_108")" \
      "yes|0|yes|yes|yes|no|no|yes|1|1|spent|1|none|$B108|copied|held" \
  "108-8n' .redirect108 and .rbfail108 armed at the DEPLOY hold: V1 FAIL, ROLLING BACK with every switch kept, then — H7 firing once — 'the automatic rollback did not complete — it did not verify (live=$B108): $V108 may still serve …', no LK-RB1 and no 'rolled back', 'Nothing further was done'; exit 1, V1's FAIL the only one, H9 and H7 spent, the record naming $B108, its copy time recorded; A13 held"
check "$(pbv108 "$O8NB_108")|$(has "$O8NB_108" "$(qtv108 p5.qcrb2)")" "yes|no|yes|yes|alone|yes|yes" \
  "108-8n'' pb_para v1: its head, no switch line (LK-B1 read both off), QD25's restore, the NS sentence, PUTBACK_CMD alone on its line, PUTBACK_HAZARD; QC-RB2's count in the stop"
qcheck106 "108-8n' q"   # the put-back copied (RB_COPY_AT): the quarantine's own --check, as v1run108 makes after 8n

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# Step 5 — D1 (S0 → S1): the first deploy, PASSED, 4b's four records written into webhook_log.json at the hold (the file
# kept first); then master's close pass and the --after-only; 4b's two weakened copies as --after-only; the records put back.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-4. D1: $V108 over $BV108 — the first deploy, PASSED, 4b's late records at the hold; master's close pass and the --after-only (S0 → S1) =="
reset108 "108-4a-S0"
WL4B0_108="$( [ -e "$DATA/webhook_log.json" ] && sha256sum < "$DATA/webhook_log.json" | cut -c1-64 || echo absent)"
W4BL108=2; W4BD108=1   # of 4b's four records: those read 60 s or more after the copy (W1, W4), and of them those holding a run of digits (W1) — the plant's own design (map-cases 4b)
act4b108() {   # 4b's hold action (QD21; map-cases 4b): four records put in front of webhook_log.json in whLog's own shape, the file
               # kept first (rh108-seed whlog_add, a fixture), stamped from the clock now: W1 now+900 s in the plugin's zone naming
               # none, its message holding a number of 108's range; W2 the same instant as UTC's wall clock naming none (read in
               # the plugin's zone, 3 h early); W3 now-3600 s; W4 W2's wall clock naming +00:00 (late)
  local e u; e="$(fnow104)"; u="$(TZ=UTC date -d "@$(( e + 900 ))" '+%Y-%m-%d %H:%M:%S')"
  hl108 w4b seedk108 "$(pinroot108)" whlog_add w4b "\"records\":[{\"received_at\":\"$(mstamp107 "$(( e + 900 ))")\",\"message\":\"RH108SECRET- W1 a late record from $(ph108 81)\"},{\"received_at\":\"$u\",\"message\":\"RH108SECRET- W2 the same instant as UTC naming no zone\"},{\"received_at\":\"$(mstamp107 "$(( e - 3600 ))")\",\"message\":\"RH108SECRET- W3 an early record\"},{\"received_at\":\"$u+00:00\",\"message\":\"RH108SECRET- W4 a late record naming its zone\"}]"
}
csb1run108 "108-4a" "$DEPLOY108" -- act4b108; O4A_108="$HOLDOUT108"; T4A_108="$(last108)"
X4B_108="$(hj108 w4b)"; LX4A_108="$(ledgerx108)"; UP4A_108="$(uplans108)"
check "$HOLDSAW108|$HOLDRC108|$(sd108 "$X4B_108" op)|$(sd108 "$X4B_108" records)|$(sd108 "$X4B_108" kept)|$(sd108 "$X4B_108" fixture)|$(verd108 "$O4A_108")|$(fails "$O4A_108")|$(rc108)|$(went108 "$O4A_108")|$(live)|$(installed108 "$P108F")|$(cat "$R108/evo/run-$T4A_108.n" 2>/dev/null)|$(a13keep108 "108-4a" "$O4A_108")|$(r18keep108 "108-4a" "$O4A_108")|$(grep -cFf "$NAMES108" <<<"$O4A_108")" \
      "yes|0|whlog_add|4|webhook_log.json|1|PASSED|0|0|yesyes|$P108|0|0 nocron|held|held|0" \
  "108-4a D1, DEPLOY typed under the clock, 4b's four records written at the hold (webhook_log.json kept first): PASSED (exit 0), no FAIL, $P108 serving, every file as the pin has it; Evolution not called; A13 and R18 held; no archived plan's name printed"
check "$(order106 "$O4A_108" "$(qtv108 inf108.okp)$(qtv108 inf108.nsb1)$(qtv108 inf108.nsok)$(qtv108 inf108.nsb1tail)" "$(qtv108 inf108.okp)$(qtv108 p5.lkb1)" "$(qtv108 p5.wait6)" "$(qtv108 inf108.okp)$(qtv108 p5.qfg1b)" "$(qtr108 p5.gave '$n' "$(( GA108 + GM108 ))")" "$(qtv108 p5.copyat)" "$(qtv108 inf108.okp)$(qtr108 p5.servesok '$LIVE_AFTER' "$P108")" "$GW108" "$(qtv108 inf108.okp)$(qtv108 inf108.mgca1ok)" "$(qtv108 inf108.okp)$(qtv108 p5.naok)" "$(qtv108 inf108.okp)$R7OK108" "$(qtv108 inf108.okp)$(qtr108 p5.r16 '$BASELINE_VERSION' "$BV108")" "$(qtv108 inf108.okp)$(qtv108 p5.saok)" "  $V108 ($MW_DEP108$(qtv108 inf108.passed)")" "ordered" \
  "108-4a' in the script's order, each line once: NS-B1 ok after DEPLOY, LK-B1 ok, its 6 s pause, QF-G1's baseline; stamp_copy giving the $(( GA108 + GM108 )) files of the delta (Git's) the copy's time; the copy's line; container serves $P108; the GUARD wait (before stage R — the script's V section); MG-CA1 ok on one fresh copy, NA-CA1 ok, R7 strict, R16 ok, SA-CA1 ok; PASSED"
CA4A_108="$(sget108 "$STATE108" COPY_AT)"; CU4A_108="$(sget108 "$STATE108" QF_COPY_UNIX)"
check "$(case "$CA4A_108|$CU4A_108" in *[!0-9\|]*|'|'*|*'|') echo unread ;; *) [ "$CU4A_108" -le "$CA4A_108" ] && echo ordered || echo reversed ;; esac)|$( [ "$(stat -c %Y "$PD/$CM108" 2>/dev/null)" = "$CA4A_108" ] && echo mark)|$(grep -F -- "$(qtv108 p5.copyat)" <<<"$O4A_108" | grep -cF -- "$(qtv108 p5.r19)")|$(git -C "$REPO" diff --name-only "$B108F" "$P108F" -- "$P/$CM107" | grep -c .)|$( [ "$(n103 "$(stat -c %Y "$PD/$CM107" 2>/dev/null)")" -lt "$(n103 "$CU4A_108")" ] && echo untouched)|$(grep -c '^REDEPLOY=$' "$STATE108")|$(grep -cE "^($(qtv108 p5.kmg)|$(qtv108 p5.kmc)|$(qtv108 p5.kbd))" "$STATE108")" \
      "ordered|mark|1|0|untouched|1|0" \
  "108-4a'' the copy's time (QD1): QF_COPY_UNIX ($CU4A_108) at or before COPY_AT ($CA4A_108), COPY_AT the mtime of $CM108 (COPY_MARK); the copy line 'R19 judges from it'; $CM107 (5.18.107's mark) not in the delta and not given the copy's time; the state file REDEPLOY empty and none of MG_G1, MG_CA2_SEEN or BD_A (QD5, QD15)"
check "$(okline "$O4A_108" R7 "$R7OK108$(kv108 "$LX4A_108" rows):$(sv108 "" MIG107_LAST):$(kv108 "$LX4A_108" cks092)")|$(okline "$O4A_108" LK-CA1 "$(qtv108 p5.lkca1)")|$(okline "$O4A_108" LK-CA2 "$(qtv108 inf108.scunch)$(qtv108 inf108.acrosscopy) (")|$(okline "$O4A_108" SA-CA1 "$(qtv108 p5.saok)" "$(qtr108 p5.saokn '${SA_ARCH_N:-?}' "$(kv108 "$UP4A_108" true)")$(qtr108 p5.saokids '$SA_ARCH' "$(kv108 "$UP4A_108" trueids)")$(qtv108 p5.saokkeep)$(qtv108 p5.sacache)")|$(noteline "$O4A_108" ME-CA1 "$(qtv108 p5.menopoll)")|$(grep -c "^$(qtv108 inf108.notep)ME-CA2 " <<<"$O4A_108")|$(grep -c "^$(qtv108 inf108.failp)ME-CA2 " <<<"$O4A_108")|$(noteline "$O4A_108" ME-CA2 "$(qtr108 p5.me2ai '$EXPECTED_VERSION' "$V108")")|$(noteline "$O4A_108" ME-CA2 "$(qtr108 p5.me2im '$EXPECTED_VERSION' "$V108")")|$(okline "$O4A_108" LM-CA1 "$(qtr108 p5.lmca1 '$EXPECTED_VERSION' "$V108")")|$(okline "$O4A_108" AC-CA1 "$(qtv108 p5.acca1)")|$(has "$O4A_108" "$(qtv108 inf108.okp)$(qtv108 inf108.r18ok)")" \
      "yes|yes|yes|yes|yes|$(wc -w <<<"$(sv108 "" ME2_JOBS)" | tr -d ' ')|0|yes|yes|yes|yes|yes" \
  "108-4a''' stage R (4g): R7 the ledger's last row the same, its row the book's own ($(kv108 "$LX4A_108" rows) rows, $(sv108 "" MIG107_LAST)); LK-CA1 every key as at LK-B1; LK-CA2 every _schema_checks row unchanged across the copy; SA-CA1 exactly the $(kv108 "$UP4A_108" true) plan(s) read archived exactly true (#$(kv108 "$UP4A_108" trueids)), the controls holding, the assistant's 60-second cache and the website's named (public_prices_cache.json, max-age=300; QD18, QD34); ME-CA1 a NOT YET note (the deploy run makes no poll); ME-CA2 one note per job of ME2_JOBS, no FAIL; LM-CA1, AC-CA1 and R18 ok"
check "$(okline "$O4A_108" AC-CA2 "$(qtr108 p5.acca2 '$BASELINE_VERSION' "$BV108")")|$(git -C "$REPO" diff --quiet "$B108F" "$P108F" -- "$P/webhook.php" && echo same || echo differ)|$(noteline "$O4A_108" VN-CA4 "$(qtv108 p5.vnca4d)")|$(grep -F -- "$(qtv108 inf108.notep)VN-CA4 " <<<"$O4A_108" | grep -cF -- "$(qtv108 p5.nottaken)")|$(has "$O4A_108" "$(qtv108 p5.mgca2)")|$(has "$O4A_108" "$(qtv108 p5.waitupto)")|$(has "$O4A_108" "$(qtv108 p5.afterwait)")|$( [ "$(grep -lF -- "$(qtv108 p5.afterwait)" "$R107"/run-*.txt 2>/dev/null | grep -c .)" -ge 1 ] && echo read107)" \
      "yes|differ|yes|0|no|no|no|read107" \
  "108-4h AC-CA2 ok (QD22): cases 5 and 6 read the same although the two webhook.php files differ (Git: $BV108 → $V108); VN-CA4's deploy note against the baseline at the copy's start, never 'not taken'; no MG-CA2 and no 'waiting up to' anywhere (QD5); no 'after a wait of' — $BV108's MG-CA1 wait, retired (QD5, QD6): $V108's script holds none (108-0q), the script's static truth, never a finding about D1, and the same reading finds it in a run file of $BV108's own under $R107 (107-5h's deploy printed it)"
check "$(noteline "$O4A_108" LM-CA2 "$(qtr108 p5.lmsinks '$tz' "$TZ7_107")" "$(qtv108 p5.whlog):$W4BL108/$W4BD108 ")" "yes" \
  "108-4b LM-CA2 (QD21): webhook_log.json $W4BL108/$W4BD108 — W1 and W4 read late, W1 with its digits; W2 (UTC's wall clock naming no zone, read in $TZ7_107) and W3 early — the reader's control held, its zone the plugin's ($TZ7_107)"
master106 "108-4g-m"
aft108 "108-4i" PASSED $L2ON108
check "$(noteline "$AFT108" LM-ON "$(qtr108 p5.lmsinks '$tz' "$TZ7_107")" "$(qtv108 p5.whlog):$W4BL108/$W4BD108 ")|$(noteline "$AFT108" SA-CA1 "$(qtv108 p5.saafter)$(qtv108 p5.saaftc)")|$(noteline "$AFT108" VN-CA4 "$(qtv108 p5.vnca4a)")|$(grep -F -- "$(qtv108 inf108.notep)VN-CA4 " <<<"$AFT108" | grep -cF -- "$(qtv108 p5.nottaken)")|$(r18keep108 "108-4i" "$AFT108")|$(grep -cFf "$NAMES108" <<<"$AFT108")" \
      "yes|yes|yes|0|held|0" \
  "108-4i the --after-only after master's close pass: LM-ON the same webhook_log.json $W4BL108/$W4BD108 (COPY_AT from the state file); 4d5 SA-CA1 'judges the archived plans' skip in the deploy run … --after-only reads none', the website's cache named (public_prices_cache.json, max-age=300; QD34); 4i VN-CA4 'judges what the deploy wrote in the deploy run …', never 'not taken'; R18 held; no archived plan's name printed"
# 4b's two weakened copies (map-cases 4b), each as an --after-only (LM-ON shares the reader): the zone dropped, and received_at
# dropped from the stamp's keys — each turns the reader's control and reads NOT ESTABLISHED: caught
anc108 c4bzone "$(qtv108 p5.zone)" 'return (new DateTime($v))->getTimestamp();'
anc108 c4bkey "$(qtv108 p5.rkey)" "'logged_at', 'when'] as \$k) {"
for w108 in zone key; do
  idle104; fresh108; mutant108 "c4b-$w108" "c4b$w108" -- --after-only
  check "$(noteline "${MUT108:-}" LM-ON "$(qtr108 p5.lmsinksno '${tz:-not reported}' "$TZ7_107")")|$(noteline "${MUT108:-}" LM-ON "$(qtr108 p5.lmsinks '$tz' "$TZ7_107")")" "yes|no" \
    "108-4b*$w108 a weakened copy ($( [ "$w108" = zone ] && echo "a stamp naming no zone read in the process's own zone" || echo "received_at no longer a stamp's key")): LM-ON reads NOT ESTABLISHED — the reader's control did not hold — never its counts — caught"
done
X4BB_108="$(seedk108 "$(pinroot108)" whlog_back w4b)"
check "$(sd108 "$X4BB_108" op)|$(sd108 "$X4BB_108" since)|$( [ -e "$DATA/webhook_log.json" ] && sha256sum < "$DATA/webhook_log.json" | cut -c1-64 || echo absent)|$(kept108)|$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)" \
      "whlog_back|as-planted|$WL4B0_108|0|0" \
  "108-4b** webhook_log.json put back byte for byte with its mode (whlog_back, as the plant left it); nothing kept; no weakened copy left in the clone"
echo "  note  RH-NOTE 108-4b: 4b′ (a real record posted through the web stand-in after the copy) is optional in map-cases and is not made here; LM-CA2's and LM-ON's counts are judged on the planted records alone"

# ── S1 (design §F, step 5's exit; step 6 starts from it): 5.18.108 serving after a first deploy, REDEPLOY empty; K, Q and W.1
# '1' as found; Part QF's two switches absent in the file and the store row, as the snapshot holds them; 092 whole in the
# ledger, its last row; the stand-in uCRM at its base; nothing kept, no trigger armed. ──
LXS1_108="$(ledgerx108)"
check "$(live)|$(inst_ver)|$(installed108 "$P108F")|$(sget108 "$STATE108" REDEPLOY)|$(nsd107)|$(jv108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 quote_fees_enabled)|$(js108 connection_quote_full_enabled)|$(kv108 "$LXS1_108" mig092)|$(kv108 "$LXS1_108" sc092)|$(kv108 "$LXS1_108" last)|$(u99_state_102)|$(kept108)|$(kept107)|$(LEFT108)" \
      "$P108|$V108|0||\"1\"|\"1\"|\"1\"|absent|absent|absent|absent|1|$SC092_108/$SC092_108|$MIGL108|base|0|0|none" \
  "108-S1 step 5's exit, S1: $P108 ($V108) serving after a first deploy, every file as the pin has it, REDEPLOY empty; K, Q and W.1 '1' as found; Part QF's two switches absent in kyc_config.json and the store row; 092 in the ledger whole, its last row $MIGL108; the stand-in uCRM at its base; nothing kept, no trigger armed"
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# STEP 6 of design §F — on S1: 5.18.108 serving after D1, its state file's REDEPLOY empty, master's close pass and two PASSED
# --after-only runs behind it (step 5: master106, 4i, 4d5). 108-5's two cases that need that install — 5b, a deploy over it,
# and 5c, a --check over it; then 108-7 entire — ME-CA1 and ME-CA2 (QD20): the retired log half, the poll (a later cycle, a
# missed window, no cycle), an unreadable record, no copy time, ME-CA2 per job, its notes and outside its two jobs, and two
# weakened copies; then 108-6 on S1 (QD24): the owner's steps keyed on LK-AO — off/off with Q on (6a, two weakened copies),
# Q off with 5.18.107's own printed line and on again (6c), the refused order run as printed (6d′), LK-AO unread in both of
# design §B.14's forms (6g), off/on planted through the generic writer and undone (6f), and last Part QF's two switches on
# through 6a's own printed commands, run as printed (6d). Exit: S1 with Part QF on (108-6z), the state step 7 starts from.
# Every text a case expects is a registered quoted text (design §B.9; keys p6.* and p7.*, counted at 108-0q), rendered with
# qtr108 where the script's line holds a variable; every plant kept first and put back; no case is ever re-run (§B.10).
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-5 (part two). on S1 ($V108 serving after D1): a deploy over its own install (5b), a --check over it (5c) =="
# What step 6 calls from 108-infra, 108-pre and the chain — said here once, before any write.
for f108 in run108c run_line108c last108 rc108 secs108 fresh108 aft108 verd108 went108 quiet108 nogo108 sget108 printed108 jv108 js108 \
            kvs108 keysum108 lkao108 lkx108 qtr108 qtv108 anc108 ancc108 mutant108 pollrun108 a13keep108 r18keep108 blk108 kv108 ms108 \
            kept108 seedk108 sd108 pinroot108 installed108 onall108 expect108 LEFT108 LOGW108 owner104 master106 idle104 seedk107 sd107 \
            schedL107 schedath107 clkfwd107 mstamp107 kept107 nsd107 q105 tag106 okline noteline failline has check fails live inst_ver \
            data94 n103; do
  declare -F "$f108" >/dev/null || { echo "refusing: step 6 needs $f108(), which neither 108-infra, 108-pre nor the chain defined"; exit 2; }
done
for v108 in DEPLOY108 DEPLOY107 P108 P108F V108 BV108 STATE108 OUT108 R108 KEEP108 KEEP107 L2ON108 EXP_AFTER108 QOFF107 QON107 P107R \
            R107 TZ7_107 NAMES108 NAMES102 AMOUNTS102 KITS108 U99 DATA PD IN_CONTAINER PDD104_IN DATE_TS98 REPO P SB; do
  [ -n "${!v108:-}" ] || { echo "refusing: step 6 needs $v108, which neither 108-infra, 108-pre nor the chain set"; exit 2; }
done

# ── step 6's readers and renderers (each read-only; none prints a value but a switch's own) ──────────────────────────────
STK7_108="$R108/stk7"; mkdir -p "$STK7_108"; chmod 700 "$STK7_108"   # what step 6 keeps of its own: plugin.log, the state file, <data>/config.json
cntp6_108() { E="$2" awk 'index($0, ENVIRON["E"]) == 1 { n++ } END { print n + 0 }' <<<"$1"; }   # cntp6_108 OUTPUT PREFIX — how many lines begin with PREFIX
lnx6_108() { E="$2" awk -v a="${3:-0}" 'NR > a && $0 == ENVIRON["E"] { print NR; f = 1; exit } END { if (!f) print 0 }' <<<"$1"; }   # lnx6_108 OUTPUT LINE [AFTER] — the number of the first line after line AFTER that is exactly LINE; 0 if none
lnp6_108() { E="$2" awk -v a="${3:-0}" 'NR > a && index($0, ENVIRON["E"]) == 1 { print NR; f = 1; exit } END { if (!f) print 0 }' <<<"$1"; }   # lnp6_108 OUTPUT PREFIX [AFTER] — … the first that begins with PREFIX; 0 if none
ord6_108() { local p=0 x; for x in "$@"; do [ "$x" -gt "$p" ] 2>/dev/null || { echo "unordered:$*" | tr ' ' ','; return 0; }; p="$x"; done; echo ordered; }   # ord6_108 N… — "ordered" when every line number is above the one before it (and none is 0)
okid6_108() { okline "$1" "${2%% *}" "$2"; }   # okid6_108 OUTPUT TEXT — an ok line of the check TEXT names first (its first word), carrying TEXT
own6_108() { A="$(qtv108 p6.ownp)" B="$(qtv108 p6.onlyif)" awk 'index($0, ENVIRON["B"]) == 1 { f = 0 } index($0, ENVIRON["A"]) == 1 { f = 1 } f' <<<"$1"; }   # own6_108 OUTPUT — the owner's-steps block: its header to the line before "Only if it is ever needed"
kitpat6_108() {   # kitpat6_108 — the kits' plan names (design §B.5), one a line, for grep -f alone, never printed: every kit's plan from the
                  # pin's catalogue (kitcat6_108), on every call, and KITN108's two lines where 108-3m left them — the standard kit's plan
                  # and its spelling variant, one kit's plan and not the kits' (review 1, P6-1)
  kitcat6_108
  if [ -n "${KITN108:-}" ] && [ -f "$KITN108" ] && [ -s "$KITN108" ]; then cat "$KITN108"; fi
  return 0
}
kitcat6_108() {   # kitcat6_108 — every kit's plan in the pin's catalogue, one a line: read from Git into a pipe (items of kind kit, field
                  # plan; never typed, never written, never printed)
  git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null | python3 -I -c 'import json, sys
d = json.load(sys.stdin); it = d.get("items") if isinstance(d, dict) else None
for i in (it if isinstance(it, list) else []):
    if isinstance(i, dict) and i.get("kind") == "kit" and isinstance(i.get("plan"), str) and i["plan"].strip():
        print(i["plan"].strip())' 2>/dev/null
}
names6_108() { printf '%s:%s:%s' "$(grep -cFf "$NAMES108" <<<"$1")" "$(grep -cFf "$NAMES102" <<<"$1")" "$(grep -cFf <(kitpat6_108) <<<"$1")"; }   # names6_108 OUTPUT — the archived plans' names (NAMES108), the stand-in catalogue's (NAMES102), the kits' plans: how many lines hold any, each
amt6_108() {   # amt6_108 TEXT — how many of the stand-in catalogue's amounts (AMOUNTS102, 102's seed) TEXT holds, each by its whole part, plain or grouped
  python3 -I - "$AMOUNTS102" "$1" <<'PY' 2>/dev/null || echo unread
import sys
a = [l.strip() for l in open(sys.argv[1], encoding='utf-8') if l.strip()]
t = sys.argv[2]
print(sum(1 for x in a if x.split('.')[0] in t or '{:,}'.format(int(x.split('.')[0])) in t))
PY
}
blk6_108() {   # blk6_108 FILE — the one-block rule over one kept output (rh108q.py blocks108): mixed:adjacent:named, then the set_config lines and the repairs it classifies
  local b k; b="$(blk108 "$1")"; k=",$(kv108 "$b" kinds),"
  printf '%s:%s:%s setcfg=%s repair=%s' "$(kv108 "$b" mixed)" "$(kv108 "$b" adjacent)" "$(kv108 "$b" named)" \
    "$(n103 "$(sed -nE 's/.*,setcfg:([0-9]+),.*/\1/p' <<<"$k")")" "$(n103 "$(sed -nE 's/.*,repair:([0-9]+),.*/\1/p' <<<"$k")")"
}
off6_108() { case "$1" in absent|'"0"'|'""'|0|false|null|'"false"'|'"off"'|'"no"') echo off ;; *) echo "on:$1" ;; esac; }   # off6_108 JSON — NS-G1's off values (5.18.107's rule, carried): off, or on:<the JSON>
# The owner's commands as the script assigns them (owner_cmds; each assignment a registered text), rendered with this
# rehearsal's values — the book's owner (owner104), the data folder as the script derives it (PDD104_IN, 108-pre10a), the
# container the script names by default, the installed folder, and the script's LOGW (LOGW108) — asserted: each placeholder
# once, nothing else unexpanded. What 6a's output must print, alone on its line; what 6d runs is read from that output.
CTN6_108="$(qtv108 p6.container | sed -nE 's/^CONTAINER="\$\{UCRM_CONTAINER:-([a-z0-9_.-]+)\}"$/\1/p')"
qfc6_108() {   # qfc6_108 QKEY — the command a registered owner_cmds assignment prints
  local t l
  t="$(qtv108 "$1")" || { printf '<qfc6_108 %s unregistered>' "$1"; return 1; }
  l="$(sed -nE 's/.*\$\(LOGW ([a-z_-]+)\).*/\1/p' <<<"$t")"
  python3 -I - "$t" "$(owner104)" "$PDD104_IN" "$CTN6_108" "$IN_CONTAINER" "${l:-none}" "$(LOGW108 "${l:-none}")" <<'PY' 2>/dev/null \
    || { echo "qfc6_108:$1" >> "$SB/anchor-missing"; printf '<qfc6_108 %s unrendered>' "$1"; return 1; }
import re, sys
t, own, pdd, ctn, inc, lg, logw = sys.argv[1:8]
m = re.fullmatch(r'QF_[A-Z_]+_CMD="(.*)"', t, re.S)
assert m and own and pdd and ctn and inc and lg != 'none' and logw.startswith('2>&1 | '), 'shape'
b = m.group(1)
for ph, v in (('$DB_OWNER', own), ('$PDD_IN', pdd), ('$IN_CONTAINER', inc), ('$CONTAINER', ctn), ('$(LOGW %s)' % lg, '\0')):
    assert b.count(ph) == 1, ph
    b = b.replace(ph, v)
assert '$' not in b.replace('\\$', ''), 'unexpanded'
sys.stdout.write(b.replace('\\$', '$').replace('\0', logw))
PY
}
EFON6_108="$(qfc6_108 p6.cmd.feeson)"; EFUON6_108="$(qfc6_108 p6.cmd.fullon)"; EFUOFF6_108="$(qfc6_108 p6.cmd.fulloff)"; EFOFF6_108="$(qfc6_108 p6.cmd.feesoff)"
FEP6_108="$(qtv108 p6.feespromise | sed -nE 's/.*\\"(  [a-z_]+ = 1)\\".*/\1/p')"; FUP6_108="$(qtv108 p6.fullpromise | sed -nE 's/.*\\"(  [a-z_]+ = 1)\\".*/\1/p')"   # set_config's line once it saved, as the script promises it
KQON6_108="$(qtv108 p6.pbkq | sed -nE 's/^echo "([^"]+)" \|\| echo "([^"]+)"$/\1/p')"; KQUN6_108="$(qtv108 p6.pbkq | sed -nE 's/^echo "([^"]+)" \|\| echo "([^"]+)"$/\2/p')"   # pb_para's words for on and for not read
WSR6_108="$(qtv108 p6.pbruns | sed -nE 's/^pin\) ws="([^"]+)" ;;$/\1/p')"   # pb_para's word for the installed set_config at the pin's sha256
wchg6_108() { qtr108 p6.wchg '$(rb_kq "${LK_AO_LINE:-}" quote_fees_enabled)' "$1" '$(rb_kq "${LK_AO_LINE:-}" connection_quote_full_enabled)' "$2"; }   # wchg6_108 FEES FULL — the summary's "what changed" words on Part QF's two switches (printed in every --after-only, whatever its verdict)
rbq6_108() { qtr108 p6.rbq '$rbq1' "$1" '$rbq2' "$2"; }   # rbq6_108 FULL FEES — the rollback block's line naming both, where either does not read off
pbl6_108() { PX="  $2 $3" SX="$BV108'$(qtv108 p6.pbtail)$WSR6_108:" awk 'index($0, ENVIRON["PX"]) == 1 && length($0) >= length(ENVIRON["SX"]) && substr($0, length($0) - length(ENVIRON["SX"]) + 1) == ENVIRON["SX"] { n++ } END { print n + 0 }' <<<"$1"; }   # pbl6_108 OUTPUT KEY WORDS — pb_para's lines for KEY read as WORDS, the command beside them worded as running
check "$CTN6_108|$(for x108 in "$EFON6_108" "$EFUON6_108" "$EFUOFF6_108" "$EFOFF6_108"; do case "$x108" in "docker exec -u $(owner104) -e DN_DATA_DIR=$PDD104_IN $CTN6_108 php $IN_CONTAINER/tools/set_config.php --key "*" 2>&1 | sed '/^  AI SETTINGS\$/,\$d' 2>&1 | ( umask 077; exec tee $OUT108/"*) echo r ;; *) echo x ;; esac; done | paste -sd '' -)|$(printf '%s\n' "$EFON6_108" "$EFUON6_108" "$EFUOFF6_108" "$EFOFF6_108" | sort -u | grep -c .)|$FEP6_108|$FUP6_108|$KQON6_108|$KQUN6_108|$WSR6_108" \
      "ucrm|rrrr|4|  quote_fees_enabled = 1|  connection_quote_full_enabled = 1|reads on|cannot be read|runs" \
  "108-6r the owner's four Part QF commands rendered from the script's own assignments (owner_cmds) with this rehearsal's values — four distinct lines, each through the installed set_config as the book's owner on the data folder, its output cut at the settings listing and logged in $OUT108; set_config's saved line as the script promises it for each switch on; pb_para's words, read from the script"

# ── 108-S1 — step 6 begins on S1 (design §F): what step 5 left — 5.18.108 serving, every file the pin's, the deploy's state
# file holding its copy time and REDEPLOY empty; K, Q and W.1 '1' in the file and the store row as production has them;
# Part QF's two switches off in both (NS-G1's off values); nothing kept by any plant, no trigger armed. Its readings are
# what 108-6z compares the exit with. ──
CU6_108="$(sget108 "$STATE108" COPY_AT)"; ST6_108="$(sha256sum < "$STATE108" 2>/dev/null | cut -c1-16)"; KS6_108="$(keysum108)"
CF6_108="$DATA/config.json"; CFS6_108="$( [ -e "$CF6_108" ] && sha256sum < "$CF6_108" | cut -c1-64 || echo absent)"
MS6_108="$(ms108)"; MB6_108="$(kv108 "$MS6_108" budget)"
QF06_108="$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)"
check "$(live)|$(inst_ver)|$(installed108 "$P108F")|$(sget108 "$STATE108" REDEPLOY)|$(case "$CU6_108" in [1-9]*) echo read ;; *) echo "unread:$CU6_108" ;; esac)|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(for x108 in $(tr '|' ' ' <<<"$QF06_108"); do off6_108 "$x108"; done | paste -sd, -)|$(kept108)|$(kept107)|$(LEFT108)|$(case "$MB6_108" in absent|[0-9]*) echo read ;; *) echo "unread:$MB6_108" ;; esac)|$( [ "${#KS6_108}" = 16 ] && echo key)" \
      "$P108|$V108|0||read|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|off,off,off,off|0|0|none|read|key" \
  "108-S1 step 6 begins on S1 (design §F): $P108 ($V108) serving, every file the pin's; the deploy's state file with its copy time and REDEPLOY empty, its LK key kept; K, Q and W.1 '1' in kyc_config.json and the store row; Part QF's two switches off in both; nothing kept, nothing armed; master_budget_seconds read ($MB6_108)"

# ── 5b — a deploy typed over 5.18.108's own install (map-cases 5b): the script notes that the container already serves the
# pin, skips the deploy and runs the checks as --after-only does — never the question (answered "no", so that a script
# that wrongly asked would stop, nothing changed); PASSED, the after-only form, every step pair as it stands, the owner's
# steps after it; nothing written — no backup, no state file, the LK key and the state file as they were. A13 not reached
# (stage A is not run), R18's lines kept. ──
D5B_108="$(data94)"
idle104; fresh108; O5B_108="$(run108c --answer no)"; T5B_108="$(last108)"
check "$(has "$O5B_108" "$(qtv108 inf108.notep)$(qtr108 p6.skip '$EXPECTED_PLUGIN_COMMIT' "$P108")")|$(went108 "$O5B_108")|$(verd108 "$O5B_108")|$(rc108)|$(quiet108)|$(sha256sum < "$STATE108" | cut -c1-16)|$(q105 stcmp "$(onall108 "$O5B_108")" "$(expect108 $L2ON108)")|$(has "$O5B_108" "$(qtr108 p6.ownhd '$EXPECTED_VERSION' "$V108")")|$(a13keep108 108-5b "$O5B_108")|$(r18keep108 108-5b "$O5B_108")" \
      "yes|nono|PASSED|0|$P108|0|0|samekey|$D5B_108|$ST6_108|same|yes|none|held" \
  "108-5b a deploy over $V108's own install: 'the container already serves $P108 — skipping the deploy, running the checks', never the question; PASSED in the --after-only form (exit 0), each step pair as it stands ($L2ON108), the owner's steps after it; nothing written — no backup, no state file, the LK key and the state file as they were; A13 not reached, R18 held"

# ── 5c — a --check over 5.18.108's own install (map-cases 5c): refused at once, before stage A, naming the pin and the release,
# with the --after-only command alone on the next line; nothing changed. ──
D5C_108="$(data94)"
idle104; fresh108; O5C_108="$(run108c --check)"; T5C_108="$(last108)"
X5C_108="$(qtv108 inf108.stopp)$(qtr108 p6.chk '$EXPECTED_PLUGIN_COMMIT' "$P108" '$EXPECTED_VERSION' "$V108")"
nogo108 "108-5c a --check over $V108's own install: refused before stage A — '--check is stage A before a deploy, and the container already serves $P108 ($V108) — run --after-only instead', 'Nothing was changed', exit 1, never the question, nothing changed" \
  "$X5C_108" "$O5C_108" "$D5C_108" "$P108"
check "$(LX="$X5C_108" awk 'f { print; exit } $0 == ENVIRON["LX"] { f = 1 }' <<<"$O5C_108")|$(grep -cxF -- "      $EXP_AFTER108" <<<"$O5C_108")|$(sha256sum < "$STATE108" | cut -c1-16)|$(a13keep108 108-5c "$O5C_108")|$(fails "$O5C_108")" \
      "      $EXP_AFTER108|1|$ST6_108|none|0" \
  "108-5c' the --after-only command alone on the line after the STOP, once (AFTER_CMD, its own log); the state file as it was; A13 not reached; no FAIL line"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-7 — ME-CA1 and ME-CA2 on S1 (map-cases 108-7; root docs/77 §QF.15.3 QD20). 5.18.108's ME-CA1 reads master's own record
# alone: errors master caught are not judged and plugin.log is never read (5.18.107's caught-error half retired). The poll
# and ME-CA2 (FAIL-only, on ai_reply and inbound_mail, each on a line of its own) as 5.18.107's rehearsal exercised them
# (R7 107-7), one release on. Every master_schedule plant through rh107-seed.php's sched ops (any job name; the store's own
# save(), the row kept first in KEEP107 and put back byte for byte) — rh108-seed.php carries no sched op; the budget likewise;
# plugin.log and the state file kept in step 6's own folder. The job names are master's, as R7 names them; ME-CA2's two are
# read from the script (ME2_JOBS).
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-7. on S1: ME-CA1 reads master's own record alone (the log half retired), the poll (a later cycle, a missed window, no cycle), an unreadable record, no copy time; ME-CA2 per job, its notes, outside its two; the weakened copies =="
ao7_108() { idle104; fresh108; AO7_108="$(run108c --after-only)"; AOT7_108="$(last108)"; AORC7_108="$(rc108)"; }   # one --after-only under the clock: AO7_108, AOT7_108, AORC7_108
ao7v108() {   # ao7v108 — the latest ao7_108 read as aft108 and 6g read a run (review 1, P6-2; review 4, S-3): its verdict as read
              # (verd108), then whether its exit status and its FAIL lines agree with it — PASSED 0 and none, NOT YET 3 and none,
              # FAILED:<n> 1 and n, no verdict line refused (6g's E6G_108): VERDICT|agree, or VERDICT|disagree:RC:FAILS. 7c, 7d
              # and 7e2–7e5 expect PASSED|agree: each of their readings is a note "which holds back nothing" (the script's
              # words; map-cases 108-7: note), and the script's one notyet call is ME-CA1's wait
  local v e g; v="$(verd108 "$AO7_108")"; g="$AORC7_108:$(fails "$AO7_108")"
  case "$v" in PASSED) e="0:0" ;; NOTYET) e="3:0" ;; FAILED:[1-9]*) e="1:${v#FAILED:}" ;; *) e="refused:$v" ;; esac
  if [ "$g" = "$e" ]; then echo "$v|agree"; else echo "$v|disagree:$g"; fi
}
sdrop7_108() {   # sdrop7_108 TAG KEY… — the deploy's state file kept as TAG (bytes and mode), then every KEY= line taken out, each asserted present first (R7's sdrop107 on STATE108)
  local t="${1:?}" k; shift; cp -p "$STATE108" "${STK7_108:?}/$t"
  for k in "$@"; do grep -q "^$k=" "$STATE108" || echo "sdrop7_108:$t:$k" >> "$SB/anchor-missing"; sed -i "/^$k=/d" "$STATE108"; done
}
sback7_108() { local t="${1:?}"; cp -p "${STK7_108:?}/$t" "$STATE108" && rm -f -- "${STK7_108:?}/$t"; }   # sback7_108 TAG — the state file put back as kept
me2plant7_108() {   # me2plant7_108 TAG SET-JSON — one master_schedule plant (rh107-seed's sched: the row kept first, read back before it answers): op|read
  local k; k="$(seedk107 "$P107R" sched "$1" "$2")"; printf '%s\n' "$k" > "$R108/logs/me2plant-$1.json"
  echo "$(sd107 "$k" op)|$( [ "$(n103 "$(sd107 "$k" entries)")" -ge 1 ] && echo read)"
}
me2back7_108() { sd107 "$(seedk107 "$P107R" sched_back "$1")" fixture; }   # me2back7_108 TAG — master_schedule's row put back byte for byte: 1
ME2J7_108="$(qtv108 p7.me2jobs | sed -nE 's/^ME2_JOBS="([a-z_ ]+)"$/\1/p')"; JA7_108="${ME2J7_108%% *}"; JI7_108="${ME2J7_108##* }"   # ME-CA2's two jobs, as the script names them
ME1ID7_108="$(qtv108 p7.me1)"; ME2ID7_108="$(qtv108 p7.me2)"; PJ7_108=followup_send   # the check names; the follow-up job schedL107 plants at (L, -1) (R7:1338)
WHYAI7_108="$(qtr108 p7.whyai '$EXPECTED_VERSION' "$V108")"; WHYIM7_108="$(qtr108 p7.whyim '$EXPECTED_VERSION' "$V108")"
why7_108() { if [ "$1" = "$JA7_108" ]; then printf '%s' "$WHYAI7_108"; elif [ "$1" = "$JI7_108" ]; then printf '%s' "$WHYIM7_108"; else printf '<why7_108 %s>' "$1"; fi; }   # why7_108 JOB — the script's own words for what the job loads
me2_7_108() { qtr108 "$1" '$j' "$2" '$why' "$(why7_108 "$2")"; }   # me2_7_108 QKEY JOB — an ME-CA2 text rendered for JOB
check "$(case "$CU6_108" in [1-9]*) echo read ;; *) echo unread ;; esac)|$(case "$TZ7_107" in */*) echo zone ;; *) echo unread ;; esac)|$(wc -w <<<"$ME2J7_108" | tr -d ' ')|$( [ "$JA7_108" != "$JI7_108" ] && echo two)|$( [ -n "$WHYAI7_108" ] && [ -n "$WHYIM7_108" ] && [ "$WHYAI7_108" != "$WHYIM7_108" ] && echo whys)|$(kept107)" \
      "read|zone|2|two|whys|0" \
  "108-7-0 the deploy's COPY_AT from its state file, master's zone ($TZ7_107, 107-7-0's dn_tz()); ME-CA2's two jobs read from the script ($ME2J7_108), each with the script's own words for what it loads; nothing kept by the 107 seed"

# 7a — PASS: master's close pass (a real one), then the --after-only: ME-CA1 PASS with its clause — errors master caught are not
# judged, no log of master's read; 5.18.107's "caught errors judged from plugin.log" nowhere (the same reading finds it in
# 5.18.107's own runs, 107-7a's)
master106 "108-7a0"
aft108 "108-7a" PASSED $L2ON108
check "$(okline "$AFT108" "$ME1ID7_108" "$(qtv108 p7.pass)" "$(qtv108 p7.clause)")|$(grep -cF -- "$(qtv108 p7.cj107)" <<<"$AFT108")|$( [ "$(grep -lF -- "$(qtv108 p7.cj107)" "$R107"/run-*.txt 2>/dev/null | grep -c .)" -ge 1 ] && echo read107)" "yes|0|read107" \
  "108-7a ME-CA1 PASS — each follow-up job started after the copy and returned to master — its clause saying errors master caught are not judged and no log of master's is read (QD20); 5.18.107's caught-error clause nowhere (found by the same reading in 5.18.107's own runs)"
# 7a′ — the retired log half: R7's [master] lines in master's own format and zone (a FIXTURE: a cycle complete before the copy,
# the four follow-up jobs after it and a complete cycle), then an ERROR of followup_send after that cycle with an RH108SECRET-
# text — 107-7a′ read FAIL here; 5.18.108 reads no log of master's: PASS, exit 0. plugin.log kept first, put back after.
PLOG7_108="$PD/data/plugin.log"; PLS7_108="$( [ -e "$PLOG7_108" ] && sha256sum < "$PLOG7_108" | cut -c1-64 || echo absent)"
if [ -e "$PLOG7_108" ]; then cp -p "$PLOG7_108" "$STK7_108/plog"; else : > "$STK7_108/plog.absent"; fi
{ printf '[%s] [master] RUN followup_close\n' "$(mstamp107 $((CU6_108 - 120)))"; printf '[%s] [master] Cycle complete in 1s\n' "$(mstamp107 $((CU6_108 - 60)))"
  for j108 in followup_close followup_scan followup_run followup_send; do printf '[%s] [master] RUN %s\n' "$(mstamp107 $((CU6_108 + 60)))" "$j108"; done
  printf '[%s] [master] Cycle complete in 2s\n' "$(mstamp107 $((CU6_108 + 62)))"
  printf '[%s] [master] ERROR followup_send: RH108SECRET- a thrown error\n' "$(mstamp107 $((CU6_108 + 90)))"; } >> "$PLOG7_108"
chown 1000:1000 "$PLOG7_108"
PLN7_108="$(grep -c '\] \[master\] ERROR followup_send: RH108SECRET-' "$PLOG7_108")"
aft108 "108-7a'" PASSED $L2ON108
check "$PLN7_108|$(okline "$AFT108" "$ME1ID7_108" "$(qtv108 p7.pass)" "$(qtv108 p7.clause)")|$(grep -cF -- "$(qtv108 p7.cj107)" <<<"$AFT108")" "1|yes|0" \
  "108-7a' [master] lines planted in plugin.log (a FIXTURE in master's own format and zone), a followup_send ERROR after the straddling cycle among them: ME-CA1 still PASS, exit 0 — 5.18.108 reads no log of master's (107-7a' read FAIL here)"
if [ -e "${STK7_108:?}/plog.absent" ]; then rm -f -- "${PLOG7_108:?}" "${STK7_108:?}/plog.absent"; else cp -p "${STK7_108:?}/plog" "$PLOG7_108" && rm -f -- "${STK7_108:?}/plog"; fi
check "$( [ -e "$PLOG7_108" ] && sha256sum < "$PLOG7_108" | cut -c1-64 || echo absent)|$(ls -A "$STK7_108" | grep -c .)" "$PLS7_108|0" "108-7a* plugin.log back as it was (its sha256), nothing left kept"

# 7b — the poll (R7 107-7b one release on). The plant: followup_send at (L, -1), L the clock's now, after the copy, with no later
# entry (schedL107: master_schedule's row through the store's save(), kept first). The script waits ("ME-CA1 waiting up to");
# pollrun108 acts 1 s after that line: a later cycle written (cycle: FAIL), followup_send re-dispatched (missed: NOT YET), or
# with master_budget_seconds 0 the clock moved past the bound (nocycle: NOT YET, the summary's NOT YET form, AFTER_CMD alone).
for c108 in cycle missed nocycle; do
  K7_108="$(schedL107 "s108-7b-$c108")"
  check "$(sd107 "$K7_108" op)|$( [ "$(n103 "$(sd107 "$K7_108" entries)")" -ge 1 ] && echo read)" "sched|read" \
    "108-7bk-$c108 the (L, -1) plant on $PJ7_108 took (rh107-seed's sched, the row kept first; read back before it answers)"
  idle104
  case "$c108" in
    cycle)   pollrun108 "108-7b-$c108" "$DEPLOY108" -- schedath107 "a108-7b-$c108" event_processor -30 5 ;;
    missed)  pollrun108 "108-7b-$c108" "$DEPLOY108" -- schedath107 "a108-7b-$c108" "$PJ7_108" -30 5 ;;
    nocycle) K0_108="$(seedk107 "$P107R" budget g108-7b '"seconds":0')"
             check "$(sd107 "$K0_108" budget)" "0" "108-7b0 master_budget_seconds 0 in the store's kyc_config row (a small budget, said so: the poll's bound is then 360 s)"
             pollrun108 "108-7b-$c108" "$DEPLOY108" -- clkfwd107 420 ;;
  esac
  T7_108="$(secs108)"; A7_108="$(( $(cat "$R108/rc/run-$(last108).t1" 2>/dev/null || echo 0) - $(stat -c %Y "$R108/logs/act-$(tag106 "108-7b-$c108").rc" 2>/dev/null || echo 0) ))"   # from the ACTION's end to the run's
  case "$c108" in
    cycle)   check "$HOLDSAW108|$HOLDRC108|$(rc108)|$(has "$HOLDOUT108" "$(qtv108 inf108.mewait)")|$(failline "$HOLDOUT108" "$ME1ID7_108" "$(qtr108 p7.fail1 '${v#fail}' " $PJ7_108")")|$(verd108 "$HOLDOUT108")" \
                   "yes|0|1|yes|yes|FAILED:1" \
               "108-7b (L, -1) then a later cycle written while the poll waits: 'ME-CA1 waiting up to', then ME-CA1 FAIL — $PJ7_108 started after the copy and never returned to master, and a later cycle has begun; FAILED, exit 1" ;;
    missed)  check "$HOLDSAW108|$HOLDRC108|$(rc108)|$(has "$HOLDOUT108" "$(qtv108 p7.waitp)$(qtv108 p7.ny) $PJ7_108$(qtv108 p7.missed)")|$(verd108 "$HOLDOUT108")" \
                   "yes|0|3|yes|NOTYET" \
               "108-7b' (L, -1) then $PJ7_108 re-dispatched between two reads of the poll: ME-CA1 NOT YET — the poll missed the window; NOT YET, exit 3" ;;
    nocycle) check "$HOLDSAW108|$HOLDRC108|$(rc108)|$(has "$HOLDOUT108" "$(qtv108 p7.waitp)$(qtv108 p7.ny)$(qtr108 p7.nocyc '${v#nocycle}' " $PJ7_108")")|$(has "$HOLDOUT108" "  $V108$(qtv108 inf108.notyet)")|$(has "$HOLDOUT108" "$(qtv108 p7.again)")|$(has "$HOLDOUT108" "$(qtv108 p7.nyowner)")|$(TX="$(qtv108 p7.nythen)" awk 'f { print; exit } index($0, ENVIRON["TX"]) { f = 1 }' <<<"$HOLDOUT108")|$(cntp6_108 "$HOLDOUT108" "$(qtv108 p6.ownp)")" \
                   "yes|0|3|yes|yes|yes|yes|      $EXP_AFTER108|0" \
               "108-7b'' (L, -1) and no new cycle within the bound (the clock moved past it, said so): ME-CA1 NOT YET, master did not start one; the summary NOT YET (exit 3), 'run it again after', the owner's steps waiting for a PASSED --after-only, the --after-only command alone on the line after 'Then --after-only again'; no owner's steps"
             check "$(sd107 "$(seedk107 "$P107R" budget_back g108-7b)" budget)" "$MB6_108" "108-7b0' master_budget_seconds back as it was" ;;
  esac
  check "$( [ "$A7_108" -ge 0 ] && [ "$A7_108" -lt 120 ] && echo quick)|$(sd107 "$(seedk107 "$P107R" sched_back "s108-7b-$c108")" fixture)" "quick|1" \
    "108-7b-$c108* ${A7_108} s from the action to the run's end (${T7_108} s in all): the poll read the change and never waited out its bound (360 s at the least); master_schedule's row back byte for byte"
  [ "$c108" = nocycle ] || rm -f -- "${KEEP107:?}/a108-7b-$c108.meta" "${KEEP107:?}/a108-7b-$c108.orig"   # the action's own keep, overtaken by the row's put-back
done
check "$(kept107)|$(kv108 "$(ms108)" budget)" "0|$MB6_108" "108-7b* nothing kept by the poll cases; master_budget_seconds as before 108-7"

# 7c — master's record unreadable (a FIXTURE: the row made text that does not decode — no RH108SECRET- mark, as R7's 107-7c, so
# that no freed page of the book carries one): ME-CA1 NOT ESTABLISHED in capitals, never a PASS; ME-CA2 NOT ESTABLISHED for each
K7C_108="$(seedk107 "$P107R" sched_raw s108-7c '"raw":"RH108 not json {"')"
ao7_108
check "$(sd107 "$K7C_108" fixture)|$(noteline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.unread)")|$(noteline "$AO7_108" "$ME2ID7_108" "$(qtr108 p7.me2unread '$j' "$JA7_108")")|$(noteline "$AO7_108" "$ME2ID7_108" "$(qtr108 p7.me2unread '$j' "$JI7_108")")|$(okline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.pass)")|$(failline "$AO7_108" "$ME1ID7_108")|$(failline "$AO7_108" "$ME2ID7_108")|$(ao7v108)" \
      "1|yes|yes|yes|no|no|no|PASSED|agree" \
  "108-7c master_schedule's row unreadable (a FIXTURE): ME-CA1 NOT ESTABLISHED — MASTER'S OWN RECORD COULD NOT BE READ, never a PASS; ME-CA2 NOT ESTABLISHED for $JA7_108 and for $JI7_108, each a note; no FAIL of either — notes that hold back nothing, so PASSED (exit $AORC7_108, $(fails "$AO7_108") FAIL line(s)), the verdict, its exit status and its FAIL lines agreeing (review 4, S-3)"
check "$(sd107 "$(seedk107 "$P107R" sched_back s108-7c)" fixture)|$(kept107)" "1|0" "108-7c* the row back byte for byte, nothing kept"

# 7d — the copy's time not known: COPY_AT taken out of the deploy's state file (kept first, put back): ME-CA1 NOT ESTABLISHED in
# capitals — ME-CA2 likewise, so no ME-CA2 line at all; LM-ON says the copy's time is not known (its log counts not made)
sdrop7_108 s7d COPY_AT
ao7_108
LMON7_108="$(qtv108 p7.lmon | sed -nE 's/.*&& echo ([A-Z0-9-]+) \|\|.*/\1/p')"
check "$(grep -c '^COPY_AT=' "$STATE108")|$(noteline "$AO7_108" "$ME1ID7_108" "$(qtr108 p7.nocopy '${cu:-unset}' unset)")|$(noteline "$AO7_108" "$LMON7_108" "$(qtr108 p7.lmnocopy '${cu:-unset}' unset '$c' "$LMON7_108")")|$(grep -cE "^  (ok    |FAIL  |note  )$ME2ID7_108 " <<<"$AO7_108")|$(okline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.pass)")|$(failline "$AO7_108" "$ME1ID7_108")|$(ao7v108)" \
      "0|yes|yes|0|no|no|PASSED|agree" \
  "108-7d COPY_AT taken out of the deploy's state file (kept first): ME-CA1 NOT ESTABLISHED — THE COPY'S TIME IS NOT KNOWN (unset), ME-CA2 likewise (no ME-CA2 line), never a PASS; $LMON7_108: the copy's time is not known — notes that hold back nothing, so PASSED (exit $AORC7_108, $(fails "$AO7_108") FAIL line(s)), the verdict, its exit status and its FAIL lines agreeing (review 4, S-3)"
sback7_108 s7d
check "$(sha256sum < "$STATE108" | cut -c1-16)|$(sget108 "$STATE108" COPY_AT)|$(ls -A "$STK7_108" | grep -c .)" "$ST6_108|$CU6_108|0" "108-7d* the state file back byte for byte, its COPY_AT as before"

# 7e1 — ME-CA2 FAIL, per job: the job at (now−30, −1) and event_processor at (now, 5), a later cycle begun: a FAIL of its own line,
# naming what the job loads, the other job not failed, ME-CA1 still PASS; FAILED by that one line, exit 1
for j108 in "$JA7_108" "$JI7_108"; do
  o108="$( [ "$j108" = "$JA7_108" ] && echo "$JI7_108" || echo "$JA7_108")"; t108="s108-7e1-$(tr '_' '-' <<<"$j108")"
  check "$(me2plant7_108 "$t108" "\"set\":{\"$j108\":{\"ago_s\":30,\"duration_ms\":-1},\"event_processor\":{\"ago_s\":0,\"duration_ms\":5}}")" "sched|read" \
    "108-7e1k-$j108 the plant took: $j108 at (now−30, −1) and event_processor at (now, 5), a later cycle (the row kept first; read back before it answers)"
  ao7_108
  check "$AORC7_108|$(fails "$AO7_108")|$(failline "$AO7_108" "$ME2ID7_108" "$(me2_7_108 p7.me2fail "$j108")")|$(failline "$AO7_108" "$ME2ID7_108" "$(me2_7_108 p7.me2fail "$o108")")|$(okline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.pass)")" \
        "1|1|yes|no|yes" \
    "108-7e1-$j108 ME-CA2 FAIL — $j108 ($(why7_108 "$j108")) started after the copy and never returned to master, and a later cycle has begun: its own line, the only FAIL (exit 1); $o108 not failed; ME-CA1 still PASS"
  check "$(me2back7_108 "$t108")" "1" "108-7e1-$j108* master_schedule's row back byte for byte"
done
# 7e2–7e5 — ME-CA2's notes, FAIL-only (the two jobs in turn): running since, no later cycle (2); started after the copy and returned
# (3); not started since the copy (4: at the copy's time less 60 s); no entry (5: the entry dropped) — each a note, no FAIL
for c108 in 2 3 4 5; do
  case "$c108" in 2|4) j108="$JA7_108" ;; *) j108="$JI7_108" ;; esac; t108="s108-7e$c108"
  case "$c108" in
    2) s108="\"set\":{\"$j108\":{\"ago_s\":0,\"duration_ms\":-1}}"; k7_108=p7.me2run; w7_108="running since the clock's now, nothing later" ;;
    3) s108="\"set\":{\"$j108\":{\"ago_s\":0,\"duration_ms\":5}}"; k7_108=p7.me2ret; w7_108="returned at the clock's now" ;;
    4) s108="\"set\":{\"$j108\":{\"at\":$(( CU6_108 - 60 )),\"duration_ms\":5}}"; k7_108=p7.me2before; w7_108="last run 60 s before the copy" ;;
    5) s108="\"drop\":[\"$j108\"]"; k7_108=p7.me2noent; w7_108="its entry dropped" ;;
  esac
  check "$(me2plant7_108 "$t108" "$s108")" "sched|read" "108-7e${c108}k the plant on $j108 took ($w7_108; the row kept first)"
  ao7_108
  if [ "$c108" = 2 ]; then n7_108="$(noteline "$AO7_108" "$ME2ID7_108" "$(me2_7_108 "$k7_108" "$j108")" "$(qtv108 p7.me2runt)")"
  else n7_108="$(noteline "$AO7_108" "$ME2ID7_108" "$(me2_7_108 "$k7_108" "$j108")")"; fi
  check "$n7_108|$(failline "$AO7_108" "$ME2ID7_108")|$(okline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.pass)")|$(ao7v108)" "yes|no|yes|PASSED|agree" \
    "108-7e$c108 ME-CA2 on $j108, $w7_108: its own note, as the script words it — FAIL-only, no ME-CA2 FAIL; ME-CA1 PASS — the note holds back nothing, so PASSED (exit $AORC7_108, $(fails "$AO7_108") FAIL line(s)), the verdict, its exit status and its FAIL lines agreeing (review 4, S-3)"
  check "$(me2back7_108 "$t108")" "1" "108-7e$c108* master_schedule's row back byte for byte"
done
# 7e6 — outside the two (the known limit, 107-7d1's FAIL then): quote_chase and notify_retry at (now−30, −1) with a later cycle —
# no ME-CA2 FAIL line: PASSED
check "$(me2plant7_108 s108-7e6 '"set":{"quote_chase":{"ago_s":30,"duration_ms":-1},"notify_retry":{"ago_s":30,"duration_ms":-1},"event_processor":{"ago_s":0,"duration_ms":5}}')" "sched|read" \
  "108-7e6k the plant took: quote_chase and notify_retry at (now−30, −1), event_processor at (now, 5)"
aft108 "108-7e6" PASSED $L2ON108
check "$(failline "$AFT108" "$ME2ID7_108")|$(okline "$AFT108" "$ME1ID7_108" "$(qtv108 p7.pass)")" "no|yes" \
  "108-7e6 quote_chase and notify_retry never returned while a later cycle began: no ME-CA2 FAIL — ME-CA2 judges $ME2J7_108 alone (QD20; 107-7d1 read FAIL on quote_chase) — PASSED"
check "$(me2back7_108 s108-7e6)|$(kept107)" "1|0" "108-7e6* master_schedule's row back byte for byte, nothing kept"
# The weakened copies (map-cases 108-7): ME2_JOBS holding the first job alone — 7e1's plant on the second is missed, PASSED;
# the FAIL branch never taken — 7e1's plant on the first reads as running, a note. Each anchor a registered text found once.
anc108 p7-me2jobs "$(qtv108 p7.me2jobs)" "ME2_JOBS=\"$JA7_108\""
A7E_108="$(qtv108 p7.me2elif)"; anc108 p7-me2elif "$A7E_108" "elif false; then${A7E_108#*; then}"
check "$(me2plant7_108 s108-7w1 "\"set\":{\"$JI7_108\":{\"ago_s\":30,\"duration_ms\":-1},\"event_processor\":{\"ago_s\":0,\"duration_ms\":5}}")" "sched|read" "108-7w1k 7e1's plant on $JI7_108 again"
idle104; fresh108; mutant108 c7-me2jobs p7-me2jobs -- --after-only
check "$MUTRC108|$(failline "$MUT108" "$ME2ID7_108" "$(me2_7_108 p7.me2fail "$JI7_108")")|$(grep -cF -- "$WHYIM7_108" <<<"$MUT108")|$(okline "$MUT108" "$ME1ID7_108" "$(qtv108 p7.pass)")" "0|no|0|yes" \
  "108-7w1 a weakened copy whose ME2_JOBS holds $JA7_108 alone: $JI7_108's FAIL is missed — no line of it, PASSED (exit 0) — caught by 108-7e1-$JI7_108"
check "$(me2back7_108 s108-7w1)" "1" "108-7w1* master_schedule's row back byte for byte"
check "$(me2plant7_108 s108-7w2 "\"set\":{\"$JA7_108\":{\"ago_s\":30,\"duration_ms\":-1},\"event_processor\":{\"ago_s\":0,\"duration_ms\":5}}")" "sched|read" "108-7w2k 7e1's plant on $JA7_108 again"
idle104; fresh108; mutant108 c7-me2elif p7-me2elif -- --after-only
check "$MUTRC108|$(failline "$MUT108" "$ME2ID7_108" "$(me2_7_108 p7.me2fail "$JA7_108")")|$(noteline "$MUT108" "$ME2ID7_108" "$(me2_7_108 p7.me2run "$JA7_108")" "$(qtv108 p7.me2runt)")" "0|no|yes" \
  "108-7w2 a weakened copy whose ME-CA2 FAIL branch is never taken: $JA7_108 at (L, −1) under a later cycle reads 'running since …, no later cycle yet', a note, PASSED — caught by 108-7e1-$JA7_108"
check "$(me2back7_108 s108-7w2)|$(kept107)|$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)" "1|0|0" "108-7w* master_schedule's row back byte for byte, nothing kept, no weakened copy left"
# 7z — master's close pass, then a PASSED --after-only; the exit as 108-7 found it
master106 "108-7z0"
aft108 "108-7z" PASSED $L2ON108
check "$(kv108 "$(ms108)" budget)|$(kept107)|$(kept108)|$(ls -A "$STK7_108" | grep -c .)|$(sha256sum < "$STATE108" | cut -c1-16)|$(live)" "$MB6_108|0|0|0|$ST6_108|$P108" \
  "108-7zz the exit: master_budget_seconds as before 108-7, nothing kept by either seed, nothing of step 6's own kept, the deploy's state file as step 5 left it, $P108 serving, a PASSED --after-only"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-6 on S1 — --after-only and the owner's steps keyed on LK-AO (map-cases 108-6; root docs/77 §QF.15.3 QD24; §QF.16). The
# owner's steps print only after a PASSED --after-only, by LK-AO's reading of Part QF's two switches: both off — the steps
# from step 0, step 5's two commands alone with text between, the second only where Part Q reads on; both on — the
# switch-on is done; one on, or not read — that state named, no uCRM step and no command. Each case runs master's close
# pass first (before its plant, so that master never runs on a planted or switched-on state), so that ME-CA1 reads PASS.
# The commands 6d′ and 6d run are the ones 6a's run printed.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-6. on S1: the owner's steps keyed on LK-AO (QD24) — off/off with Q on (6a), Q off (6c), the refused order (6d′), LK-AO unread in both forms (6g), off/on planted (6f), then both on, as printed (6d) =="
# 6a — off/off, Q on: the steps from step 0, in order, step 5's two commands each alone with text between (fees, then — Part Q
# reading on — full), no REDEPLOY capitals, no name, plan or amount; the two reading scripts on prose lines only; the rollback
# block's "both read off"; every command alone (the one-block rule)
master106 "108-6a0"
aft108 "108-6a" PASSED $L2ON108
O6A_108="$AFT108"; T6A_108="$AFTT108"; F6A_108="$R108/run-$T6A_108.txt"
FON6_108="$(printed108 "$O6A_108" "$EFON6_108")"; FUON6_108="$(printed108 "$O6A_108" "$EFUON6_108")"   # what 6d′ and 6d run: as 6a's run printed them
L1_108="$(lnx6_108 "$O6A_108" "      $EFON6_108")"; L2_108="$(lnp6_108 "$O6A_108" "$(qtv108 p6.then2)" "$L1_108")"; L3_108="$(lnx6_108 "$O6A_108" "      $EFUON6_108" "$L2_108")"
check "$(has "$O6A_108" "$(qtr108 p6.ownhd '$EXPECTED_VERSION' "$V108")")|$(cntp6_108 "$O6A_108" "$(qtv108 p6.ownp)")|$(for k108 in p6.step0 p6.s1 p6.s2 p6.s2c p6.s3 p6.s4 p6.s5 p6.s6 p6.s7 p6.s7c; do cntp6_108 "$O6A_108" "$(qtv108 "$k108")"; done | paste -sd, -)|$(ord6_108 "$(lnp6_108 "$O6A_108" "$(qtv108 p6.step0)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s1)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s5)")" "$L1_108" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s7)")")|$(ord6_108 "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s2)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s2c)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s3)")")|$(ord6_108 "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s7)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s7c)")")|$(has "$O6A_108" "$(qtv108 p6.redepcap)")|$(has "$O6A_108" "$(qtr108 p6.qnot '$QF_AO_Q' off)")|$(has "$O6A_108" "$(qtv108 p6.full2no)")" \
      "yes|1|1,1,1,1,1,1,1,1,1,1|ordered|ordered|ordered|no|no|no" \
  "108-6a the owner's steps after a PASSED --after-only with LK-AO reading both of Part QF's switches off and Part Q on: the header, step 0 (N-QF13 first) and steps 1–7 once each, in order; step 2's sentence naming the feed's cache (public_prices_cache.json, max-age=300) and step 7's naming 'its cache', once each and in place — the first after step 2's line and before step 3's, the second after step 7's (QD34; review 5, D-1); no REDEPLOY capitals (REDEPLOY empty); no Q-off note"
check "$FON6_108|$FUON6_108|$(grep -cxF -- "      $EFON6_108" <<<"$O6A_108")|$(grep -cxF -- "      $EFUON6_108" <<<"$O6A_108")|$(ord6_108 "$L1_108" "$L2_108" "$L3_108")|$(has "$O6A_108" "$(qtv108 p6.feespromise | sed 's/\\"/"/g')")|$(has "$O6A_108" "$(qtv108 p6.fullpromise | sed 's/\\"/"/g')")" \
      "$EFON6_108|$EFUON6_108|1|1|ordered|yes|yes" \
  "108-6a' step 5's two commands as the script assigns them (owner_cmds), each alone on its line once: quote_fees_enabled's, then the sentence 'Then, only once that line has printed, the second', then connection_quote_full_enabled's — each followed by the line it prints once saved"
check "$(has "$O6A_108" "$(wchg6_108 off off)")|$(has "$O6A_108" "$(qtv108 p6.bothoff)")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$O6A_108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$O6A_108")|$(pbl6_108 "$O6A_108" connection_quote_full_enabled "$KQON6_108")|$(pbl6_108 "$O6A_108" quote_fees_enabled "$KQON6_108")" \
      "yes|yes|0|0|0|0" \
  "108-6a\" the summary: Part QF's two switches as LK-AO reads them, off and off; the rollback block's 'both read off in every place … nothing to switch off now' — no off command, and none in the put-back paragraph"
B6A_108="$(own6_108 "$O6A_108")"
check "$(names6_108 "$O6A_108")|$( [ "$(grep -cFf "$NAMES108" "$U99/state.json" 2>/dev/null)" -ge 1 ] && echo read):$( [ "$(grep -cFf "$NAMES102" "$U99/state.json" 2>/dev/null)" -ge 1 ] && echo read):$(kitcat6_108 | grep -cxFf <(kitpat6_108)):$( { [ "$KITS108" -ge 1 ] && [ "$(git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null | grep -cFf <(kitpat6_108))" -ge "$KITS108" ]; } 2>/dev/null && echo live)|$(amt6_108 "$B6A_108")|$( [ "$(amt6_108 "$(cat "$U99/state.json" 2>/dev/null)")" -ge 1 ] 2>/dev/null && echo read)|$( [ "$(grep -c . <<<"$B6A_108")" -ge 40 ] && echo block)|$(blk6_108 "$F6A_108")|$(cntp6_108 "$O6A_108" "$(qtv108 p6.dnbai)")" \
      "0:0:0|read:read:$KITS108:live|0|read|block|0:0:0 setcfg=2 repair=0|1" \
  "108-6a* no product name, plan name or amount: the archived plans' names, the stand-in catalogue's and the kits' plans (every kit's in the pin's catalogue, and KITN108's variant; read at run time, never typed) in no line, none of the catalogue's amounts in the owner's steps — each reading finding them in the stand-in's state, and the kits' patterns covering all $KITS108 of the pin's catalogue's kit plans (a set check against part 3's count, not two line counts) and found in that catalogue in Git, at least $KITS108 lines (review 1, P6-1); the one-block rule (rh108q.py blocks108): no line with two commands, no two command lines together, scripts/part-e-readings.sh and scripts/dnb-ai-check.sh on no command line — on prose lines (step 0's, step 2's checks), the two set_config lines its own"
r18keep108 "108-6a" "$O6A_108" >/dev/null
# 6a's weakened copies: the second command printed only when Part Q reads "x" — the full command missing; the step-0 line taken out
anc108 p6-qfaoq "$(qtv108 p6.qon)" "$(qtv108 p6.qon | sed 's/= "on"/= "x"/')"
anc108 p6-step0 "$(qtv108 p6.step0w)" '  : rh108-step0-taken-out'
idle104; fresh108; mutant108 c6a-qfaoq p6-qfaoq -- --after-only
check "$(verd108 "$MUT108")|$(grep -cxF -- "      $EFUON6_108" <<<"$MUT108")|$(has "$MUT108" "$(qtv108 p6.full2no)")|$(grep -cxF -- "      $EFON6_108" <<<"$MUT108")" "PASSED|0|yes|1" \
  "108-6aw1 a weakened copy whose second command prints only where Part Q reads 'x': connection_quote_full_enabled's command is missing, 'is not printed' in its place — caught by 108-6a'"
idle104; fresh108; mutant108 c6a-step0 p6-step0 -- --after-only
check "$(verd108 "$MUT108")|$(cntp6_108 "$MUT108" "$(qtv108 p6.step0)")|$(cntp6_108 "$MUT108" "$(qtv108 p6.s1)")" "PASSED|0|1" \
  "108-6aw2 a weakened copy with the step-0 line taken out: N-QF13 first is missing, step 1 still printed — caught by 108-6a"

# 6c — Part Q off with 5.18.107's own printed line (107-8b's), run as printed: the installed set_config is now 5.18.108's (the
# pin's, by sha256), which manages Q. The off/off steps then say in capitals that Q must be on first, print quote_fees_enabled's
# command for reference only, and say the second is not printed; LK-AO names Q in the file and the store row. Then Q on again,
# as printed (107-7z's line).
master106 "108-6c0"
OQ6C_108="$(run_line108c "" "$QOFF107")"; RQ6C_108="$(rc108)"
check "$RQ6C_108|$(has "$OQ6C_108" '  connection_quote_enabled = 0')|$(jv108 connection_quote_enabled)|$(js108 connection_quote_enabled)|$( [ "$(sha256sum < "$PD/tools/set_config.php" 2>/dev/null | cut -c1-64)" = "$(git -C "$REPO" show "$P108F:$P/tools/set_config.php" 2>/dev/null | sha256sum | cut -c1-64)" ] && echo pin)" \
      '0|yes|"0"|"0"|pin' \
  "108-6c0 Q off through $BV108's printed line (107-8b's), run as printed — the installed set_config, $V108's (the pin's sha256): '  connection_quote_enabled = 0', exit 0, '0' in kyc_config.json and the store row"
aft108 "108-6c" PASSED $L2ON108
check "$(lkao108 "$AFT108")|$(has "$AFT108" "$(qtr108 p6.ownhd '$EXPECTED_VERSION' "$V108")")|$(ord6_108 "$(lnp6_108 "$AFT108" "$(qtr108 p6.qnot '$QF_AO_Q' off)")" "$(lnp6_108 "$AFT108" "$(qtv108 p6.dnr)")" "$(lnx6_108 "$AFT108" "      $FON6_108")" "$(lnp6_108 "$AFT108" "$(qtv108 p6.full2no)")")|$(grep -cxF -- "      $FON6_108" <<<"$AFT108")|$(grep -cxF -- "      $EFUON6_108" <<<"$AFT108")|$(cntp6_108 "$AFT108" "$(qtv108 p6.then2)")|$(has "$AFT108" "$(wchg6_108 off off)")|$(has "$AFT108" "$(qtv108 p6.bothoff)")" \
      "$(lkx108 connection_quote_enabled)|yes|ordered|1|0|0|yes|yes" \
  "108-6c Q off: LK-AO names connection_quote_enabled in the file and the store row as changed since the deploy; the off/off steps, then PART Q'S SWITCH … DOES NOT READ ON (LK-AO: off), AND Q MUST BE ON, 'DO NOT RUN THE LINE BELOW FROM THIS LOG', quote_fees_enabled's command for reference only (6a's, once), 'The second … is not printed'; no full command, no 'Then, only once'"
OQ6C2_108="$(run_line108c "" "$QON107")"
check "$(rc108)|$(has "$OQ6C2_108" '  connection_quote_enabled = 1')|$(jv108 connection_quote_enabled)|$(js108 connection_quote_enabled)" '0|yes|"1"|"1"' \
  "108-6c' Q on again through $BV108's printed line (107-7z's), run as printed: '  connection_quote_enabled = 1', exit 0, '1' in kyc_config.json and the store row"

# 6d′ — the refused order: connection_quote_full_enabled's command as 6a printed it, run first, quote_fees_enabled off: the
# installed set_config's own refusal (the pin's text, once in it), nothing saved — k and s as they were; the command logged
# itself. Its exit status is the printed pipeline's — tee's (RH-NOTE).
SCNY6_108='Not yet: quote_fees_enabled is off. Switch quote_fees_enabled on first, then this. Nothing was saved.'   # the pin's tools/set_config.php's own refusal, counted once in it below
QF6D0_108="$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)"
O6DR_108="$(run_line108c "" "$FUON6_108")"; RDR6_108="$(rc108)"
LG6DR_108="$(ls -1t "$OUT108"/seton-connection_quote_full_enabled-*.log 2>/dev/null | head -1)"
check "$(git -C "$REPO" show "$P108F:$P/tools/set_config.php" 2>/dev/null | grep -cF -- "$SCNY6_108")|$(grep -cF -- "$SCNY6_108" "$PD/tools/set_config.php" 2>/dev/null)|$RDR6_108|$(has "$O6DR_108" "$SCNY6_108")|$(has "$O6DR_108" "$FUP6_108")|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$( [ -n "$LG6DR_108" ] && grep -cF -- "$SCNY6_108" "$LG6DR_108")" \
      "1|1|0|yes|no|$QF6D0_108|1" \
  "108-6d′ connection_quote_full_enabled's command, as 6a printed it, run first: set_config's own refusal (the pin's text, once in it and in the installed tool) — 'Not yet: quote_fees_enabled is off … Nothing was saved', never '= 1'; both switches as they were in kyc_config.json and the store row; the refusal in the command's own log"
echo "  note  RH-NOTE 108-6d′: the printed command's exit status is its pipeline's — tee's, $RDR6_108 — while set_config itself exits 1 on the refusal; map-cases 6d′'s 'exit 1' is set_config's own, which the printed command does not carry (the script is right). The refusal and 'nothing saved' are what it shows"

# 6g — LK-AO unread (design §B.14), two forms. The real plant: <data>/config.json made text that does not decode (a FIXTURE, kept
# first, put back after; no RH108SECRET- mark), so the LK reading reads d unread — rb_kq: unread, never off. What the script
# really does is asserted: the summary's words (unread, unread) and the rollback block's and the put-back paragraph's off
# commands, in every verdict (both print whenever the mode is not a rollback); no step-0 line, no uCRM step and no switch-on
# command in any; the owner's-steps "none printed … Not read" only after a PASSED run — otherwise no owner's steps at all;
# which checks FAILed is recorded, and the verdict, its exit status and its FAIL lines are asserted to agree (review 1, P6-2).
# The reader control: a weakened copy whose LK reading says unread=d with nothing planted, so
# the PASSED and unread print path runs; and the map's weakened copy on top of it (rb_kq reading off for a place not read):
# the off/off steps print — caught.
master106 "108-6g0"
CF6K_108="$STK7_108/config6g"
if [ -e "$CF6_108" ]; then cp -p "$CF6_108" "$CF6K_108"; printf 'RH108 not json {' > "$CF6_108"
else : > "$CF6K_108.absent"; printf 'RH108 not json {' > "$CF6_108"; chown 1000:1000 "$CF6_108"; chmod 644 "$CF6_108"; fi
check "$(python3 -I -c 'import json, sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$CF6_108" >/dev/null 2>&1 && echo decodes || echo undecodable)|$(setpriv --reuid 1000 --regid 1000 --clear-groups -- test -r "$CF6_108" && echo readable)|$( { [ -e "$CF6K_108" ] || [ -e "$CF6K_108.absent" ]; } && echo kept)" \
      "undecodable|readable|kept" "108-6g0 <data>/config.json made text that does not decode (a FIXTURE, kept first — or its absence recorded), readable by the book's owner"
idle104; fresh108; O6G_108="$(run108c --after-only)"; T6G_108="$(last108)"; RC6G_108="$(rc108)"; V6G_108="$(verd108 "$O6G_108")"
F6G_108="$(grep -E '^  FAIL  ' <<<"$O6G_108" | awk '{ print $2 }' | LC_ALL=C sort -u | paste -sd, -)"
if [ -e "${CF6K_108:?}.absent" ]; then rm -f -- "${CF6_108:?}" "${CF6K_108:?}.absent"; else cp -p "${CF6K_108:?}" "$CF6_108" && rm -f -- "${CF6K_108:?}"; fi
check "$( [ -e "$CF6_108" ] && sha256sum < "$CF6_108" | cut -c1-64 || echo absent)|$(ls -A "$STK7_108" | grep -c .)" "$CFS6_108|0" "108-6g* <data>/config.json back as it was (its sha256, or absent as it was), nothing left kept"
mkdir -p "$R108/case/108-6g"; printf 'verdict=%s rc=%s fails=%s\n' "$V6G_108" "$RC6G_108" "${F6G_108:--}" > "$R108/case/108-6g/fails"
case "$V6G_108" in PASSED) W6G_108="1|yes|yes|yes" ;; *) W6G_108="0|no|no|no" ;; esac
case "$V6G_108" in PASSED) E6G_108="0:0" ;; NOTYET) E6G_108="3:0" ;; FAILED:[1-9]*) E6G_108="1:${V6G_108#FAILED:}" ;; *) E6G_108="refused:$V6G_108" ;; esac   # the exit status and the FAIL lines the verdict read must carry (aft108's agreement; review 1, P6-2): PASSED 0 and none, NOT YET 3 and none, FAILED:<n> 1 and n; no verdict line refused
check "$RC6G_108:$(fails "$O6G_108")|$(cntp6_108 "$O6G_108" "$(qtv108 p6.ownp)")|$(has "$O6G_108" "$(qtr108 p6.nonepr '$QF_AO_FEES' unread)")|$(has "$O6G_108" "$(qtr108 p6.notread '$(kv "${LK_AO_LINE:-}" unread)' d '$(kv "${LK_AO_LINE:-}" nsctl)' ok)")|$(has "$O6G_108" "$(qtv108 p6.notread2)")|$(cntp6_108 "$O6G_108" "$(qtv108 p6.step0)")|$(cntp6_108 "$O6G_108" "$(qtv108 p6.s1)")|$(grep -cxF -- "      $EFON6_108" <<<"$O6G_108")|$(grep -cxF -- "      $EFUON6_108" <<<"$O6G_108")|$(has "$O6G_108" "$(wchg6_108 unread unread)")|$(has "$O6G_108" "$(rbq6_108 unread unread)")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$O6G_108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$O6G_108")|$(pbl6_108 "$O6G_108" connection_quote_full_enabled "$KQUN6_108")|$(pbl6_108 "$O6G_108" quote_fees_enabled "$KQUN6_108")" \
      "$E6G_108|$W6G_108|0|0|0|0|yes|yes|2|2|1|1" \
  "108-6g the real plant, read $V6G_108 (exit $RC6G_108, $(fails "$O6G_108") FAIL line(s) — the three agreeing, as aft108 asserts: PASSED 0 and none, NOT YET 3 and none, FAILED:<n> 1 and n; review 1, P6-2): Part QF's two switches as LK-AO reads them, unread and unread — never off; no step 0, no uCRM step, no switch-on command; the rollback block and the put-back paragraph naming both as not read, each off command alone; $( [ "$V6G_108" = PASSED ] && echo "PASSED, so 'none printed … unread' and 'Not read (… unread=d nsctl=ok)'" || echo "not PASSED, so no owner's steps at all") (design §B.14)"
echo "  note  RH-NOTE 108-6g: with <data>/config.json undecodable the --after-only read $V6G_108 (exit $RC6G_108); its FAIL lines' checks: ${F6G_108:-none} — kept in $R108/case/108-6g/fails (design §B.14; map-cases 6g's open question)"
A6G_108="$(qtv108 p6.lkunr)"; anc108 p6-lkunr "$A6G_108" "${A6G_108%%\$unread*}'d',"
K6G_108="$(qtv108 p6.kqoff)"; K6G_108R="${K6G_108#*&& }"; anc108 p6-kqoff "$K6G_108" "${K6G_108R%% ||*}   # rh108-kqoff"
idle104; fresh108; mutant108 c6g-lkunr p6-lkunr -- --after-only
check "$(verd108 "$MUT108")|$(has "$MUT108" "$(qtr108 p6.nonepr '$QF_AO_FEES' unread)")|$(has "$MUT108" "$(qtr108 p6.nonepr2 '$QF_AO_FULL' unread)")|$(has "$MUT108" "$(qtr108 p6.notread '$(kv "${LK_AO_LINE:-}" unread)' d '$(kv "${LK_AO_LINE:-}" nsctl)' ok)")|$(has "$MUT108" "$(qtv108 p6.notread2)")|$(cntp6_108 "$MUT108" "$(qtv108 p6.step0)")|$(cntp6_108 "$MUT108" "$(qtv108 p6.s1)")|$(grep -cxF -- "      $EFON6_108" <<<"$MUT108")|$(grep -cxF -- "      $EFUON6_108" <<<"$MUT108")|$(has "$MUT108" "$(wchg6_108 unread unread)")|$(has "$MUT108" "$(rbq6_108 unread unread)")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$MUT108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$MUT108")|$(pbl6_108 "$MUT108" connection_quote_full_enabled "$KQUN6_108")|$(pbl6_108 "$MUT108" quote_fees_enabled "$KQUN6_108")|$(blk6_108 "$R108/mutants/run-$MUTT108.txt")" \
      "PASSED|yes|yes|yes|yes|0|0|0|0|yes|yes|2|2|1|1|0:0:0 setcfg=4 repair=0" \
  "108-6g' the reader control — a weakened copy whose LK reading says unread=d, nothing planted: PASSED, and the owner's steps 'none printed: LK-AO reads quote_fees_enabled unread and connection_quote_full_enabled unread', 'Not read (LK-AO's reading: unread=d nsctl=ok): no uCRM step and no command is printed'; no step 0, no uCRM step, no switch-on command; the rollback block and the put-back paragraph naming both, each off command alone"
idle104; fresh108; mutant108 c6g-kqoff p6-lkunr p6-kqoff -- --after-only
check "$(verd108 "$MUT108")|$(has "$MUT108" "$(qtr108 p6.ownhd '$EXPECTED_VERSION' "$V108")")|$(cntp6_108 "$MUT108" "$(qtv108 p6.step0)")|$(grep -cxF -- "      $EFON6_108" <<<"$MUT108")|$(has "$MUT108" "$(qtv108 p6.notread2)")|$(has "$MUT108" "$(wchg6_108 off off)")" "PASSED|yes|1|1|no|yes" \
  "108-6g\" the map's weakened copy on the reader control — rb_kq reading off where a place was not read: the off/off steps print, step 0 and the switch-on command among them — caught by 108-6g'"

# 6f — off/on, a state set_config never makes (it refuses that order): planted with rh108-seed.php's setk108 — k and s together
# through the release's own PluginConfig::saveOverrides, the generic writer (both kept first) — connection_quote_full_enabled '1',
# quote_fees_enabled '0'; LK-AO names both, the owner's steps name the state and print nothing; the rollback block names both,
# its two off commands each alone, the put-back paragraph connection_quote_full_enabled's alone. Then undone, byte for byte.
master106 "108-6f0"
QF6F0_108="$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)"
K6F_108="$(seedk108 "$(pinroot108)" setk108 p108-6f '"keys":{"connection_quote_full_enabled":"1","quote_fees_enabled":"0"}')"
check "$(sd108 "$K6F_108" op)|$(sd108 "$K6F_108" places)|$(sd108 "$K6F_108" fixture)|$(sd108 "$K6F_108" kept)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(case "$(sd108 "$K6F_108" boot_warnings)" in [0-9]*) echo counted ;; *) echo unread ;; esac)" \
      'setk108|k,s|0|k,s|"1"|"1"|"0"|"0"|counted' \
  "108-6f0 off/on planted through PluginConfig::saveOverrides (setk108, the generic writer; both places kept first): connection_quote_full_enabled '1', quote_fees_enabled '0' in kyc_config.json and the store row — the seed's boot counted its carried WARNING(s): $(sd108 "$K6F_108" boot_warnings)"
aft108 "108-6f" PASSED $L2ON108
check "$(lkao108 "$AFT108")|$(cntp6_108 "$AFT108" "$(qtv108 p6.ownp)")|$(has "$AFT108" "$(qtr108 p6.nonepr '$QF_AO_FEES' off)")|$(has "$AFT108" "$(qtr108 p6.nonepr2 '$QF_AO_FULL' on)")|$(has "$AFT108" "$(qtv108 p6.offon)")|$(cntp6_108 "$AFT108" "$(qtv108 p6.step0)")|$(cntp6_108 "$AFT108" "$(qtv108 p6.s1)")|$(grep -cxF -- "      $EFON6_108" <<<"$AFT108")|$(grep -cxF -- "      $EFUON6_108" <<<"$AFT108")|$(has "$AFT108" "$(wchg6_108 off on)")|$(has "$AFT108" "$(rbq6_108 on off)")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$AFT108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$AFT108")|$(pbl6_108 "$AFT108" connection_quote_full_enabled "$KQON6_108")|$(pbl6_108 "$AFT108" quote_fees_enabled "$KQON6_108")" \
      "$(lkx108 connection_quote_full_enabled quote_fees_enabled)|1|yes|yes|yes|0|0|0|0|yes|yes|2|1|1|0" \
  "108-6f off/on: LK-AO names both switches in the file and the store row; the owner's steps 'none printed: LK-AO reads quote_fees_enabled off and connection_quote_full_enabled on' — 'not a state set_config makes … no uCRM step and no command is printed'; the rollback block names both, each off command alone; the put-back paragraph connection_quote_full_enabled's alone, its command worded as running"
K6FU_108="$(seedk108 "$(pinroot108)" setk108_undo p108-6f)"
check "$(sd108 "$K6FU_108" op)|$(sd108 "$K6FU_108" since_k)|$(sd108 "$K6FU_108" since_s)|$(kept108)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" \
      "setk108_undo|as-planted|as-planted|0|$QF6F0_108" \
  "108-6f* undone: kyc_config.json and the store row's text put back byte for byte, each found as planted; nothing kept; both switches as before"

# 6d — on/on: Part QF's two switches on through 6a's own printed commands, run as printed, in their order — each prints the line
# the script promised; then the PASSED --after-only: LK-AO names exactly the two switches in the file and the store row (QD12),
# the switch-on done with no step printed again, the rollback block naming both on with their off commands, each alone, a line
# of text between, the put-back paragraph naming both with no repair; AC-CA2 and R16 ok with both live switches on (QD22, QD23)
master106 "108-6d0"
O6D1_108="$(run_line108c "" "$FON6_108")"
check "$(rc108)|$(has "$O6D1_108" "$FEP6_108")|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)" '0|yes|"1"|"1"' \
  "108-6d1 quote_fees_enabled on through 6a's printed command, run as printed: '  quote_fees_enabled = 1' (the line the script promises), exit 0, '1' in kyc_config.json and the store row"
O6D2_108="$(run_line108c "" "$FUON6_108")"
check "$(rc108)|$(has "$O6D2_108" "$FUP6_108")|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" '0|yes|"1"|"1"' \
  "108-6d2 connection_quote_full_enabled on through 6a's printed command, run as printed, the first saved: '  connection_quote_full_enabled = 1', exit 0, '1' in kyc_config.json and the store row"
aft108 "108-6d" PASSED $L2ON108
O6D_108="$AFT108"; F6D_108="$R108/run-$AFTT108.txt"
LR1_108="$(lnp6_108 "$O6D_108" "$(rbq6_108 on on)")"; LR2_108="$(lnx6_108 "$O6D_108" "      $EFUOFF6_108" "$LR1_108")"; LR3_108="$(lnp6_108 "$O6D_108" "$(qtv108 p6.then)" "$LR2_108")"; LR4_108="$(lnx6_108 "$O6D_108" "      $EFOFF6_108" "$LR3_108")"
check "$(grep -cF -- "$(qtv108 p6.lkao)" "$DEPLOY108")|$(lkao108 "$O6D_108")|$(has "$O6D_108" "$(qtv108 p6.done)")|$(cntp6_108 "$O6D_108" "$(qtv108 p6.ownp)")|$(cntp6_108 "$O6D_108" "$(qtv108 p6.step0)")|$(cntp6_108 "$O6D_108" "$(qtv108 p6.s1)")|$(grep -cxF -- "      $EFON6_108" <<<"$O6D_108")|$(grep -cxF -- "      $EFUON6_108" <<<"$O6D_108")|$(has "$O6D_108" "$(qtv108 p6.redepcap)")|$(has "$O6D_108" "$(wchg6_108 on on)")" \
      "1|$(lkx108 connection_quote_full_enabled quote_fees_enabled)|yes|1|0|0|0|0|no|yes" \
  "108-6d LK-AO (the script's own line, read by 108-pre's reader) names exactly quote_fees_enabled and connection_quote_full_enabled, each in the file and the store row, as changed since the deploy (QD12); 'the switch-on is done (LK-AO)', no step and no switch-on command printed again; no REDEPLOY capitals; the summary reads both on"
check "$(ord6_108 "$LR1_108" "$LR2_108" "$LR3_108" "$LR4_108")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$O6D_108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$O6D_108")|$(pbl6_108 "$O6D_108" connection_quote_full_enabled "$KQON6_108")|$(pbl6_108 "$O6D_108" quote_fees_enabled "$KQON6_108")|$(blk6_108 "$F6D_108")" \
      "ordered|2|2|1|1|0:0:0 setcfg=4 repair=0" \
  "108-6d' the rollback block: 'connection_quote_full_enabled on, quote_fees_enabled on by the run's latest reading', connection_quote_full_enabled's off command, the line between, quote_fees_enabled's — each alone, in that order; the put-back paragraph names both as reading on, each command worded as running (the installed set_config the pin's), no repair; the one-block rule holds"
check "$(okid6_108 "$O6D_108" "$(qtr108 p6.ac2 '$BASELINE_VERSION' "$BV108")")|$(okid6_108 "$O6D_108" "$(qtr108 p6.r16 '$BASELINE_VERSION' "$BV108")")|$(r18keep108 108-6d "$O6D_108")" "yes|yes|held" \
  "108-6d\" with both live switches on: AC-CA2 ok — the drive runs under its own configuration (QD22); R16 ok — the installed assistant builds $BV108's prompt on this configuration, K, Q and Part QF on (PERSONA, QD23); R18 held"

# ── 108-6z — the exit, S1 with Part QF on (design §F step 6 → step 7): 5.18.108 serving, every file the pin's, the deploy's state
# file and LK key as step 5 left them (REDEPLOY empty); Part QF's two switches '1' in kyc_config.json and the store row, set by
# the owner's own printed commands; K, Q and W.1 '1' in both; <data>/config.json and master_budget_seconds as found; nothing kept
# by any seed or by step 6, nothing armed, no weakened copy left, every anchor set one found once in the script ──
check "$(live)|$(inst_ver)|$(installed108 "$P108F")|$(sget108 "$STATE108" REDEPLOY)|$(sha256sum < "$STATE108" | cut -c1-16)|$(keysum108)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$( [ -e "$CF6_108" ] && sha256sum < "$CF6_108" | cut -c1-64 || echo absent)|$(kv108 "$(ms108)" budget)|$(kept108)|$(kept107)|$(ls -A "$STK7_108" | grep -c .)|$(LEFT108)|$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)|$(ancc108 | cut -d'|' -f1)" \
      "$P108|$V108|0||$ST6_108|$KS6_108|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|$CFS6_108|$MB6_108|0|0|0|none|0|0" \
  "108-6z the exit, S1 with Part QF on (design §F, step 7's start): $P108 serving, every file the pin's, the deploy's state file and LK key as step 5 left them (REDEPLOY empty); quote_fees_enabled and connection_quote_full_enabled '1' in kyc_config.json and the store row, by the owner's own printed commands; K, Q and W.1 '1' in both; <data>/config.json and master_budget_seconds as found; nothing kept, nothing armed, no weakened copy left, every anchor found once"
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-8 — the rollback (root docs/77 §QF.15.3 QD14–QD17, QD25, QD29, QD30; map-cases 108-8, with 5f, 5g, 6b and 6e, whose
# states these steps make): design §F steps 7–10. Entry (step 6's exit): S1 — 5.18.108 serving after D1 (its state file's
# REDEPLOY empty), K, Q and W.1 '1', the interim tax sentences, Part QF's two switches '1' in k and s (6d, by 5.18.108's
# own printed set_config lines). Exit (step 11's entry): 5.18.107 serving after a typed rollback that left both switches
# on, repaired as printed — Part QF '0' in k and s, K, Q and W.1 '1', the texts interim, nothing kept, no trigger armed, no
# kept wording copy.
#   step 7  the rollback answered anything but ROLLBACK (rbno108, rbq108): both on (8b); on in p as well (8d, planted and
#           put back); connection_quote_full_enabled off as printed, the --after-only (6e); quote_fees_enabled alone on (8c),
#           then off as printed; both off (8a); a place unread (8e, planted and put back — on 8a's state, see below); the
#           readers' controls (8f's, 8g); the open YES windows and their control (8h, with two weakened copies); 8i in every
#           rb_pre108; the wording saved as root docs/77 §QF.16 step 6 gives it (the switches on as printed by a PASSED
#           --after-only, scripts/qf-wording-switch-on.sh with YES typed through the pty), QD14's whole order read before a
#           rollback, the switches off as printed, 8f, QD25's restore as printed with RESTORE typed → S1, Part QF '0'
#   step 8  8o (.rbfail108: a typed rollback that does not verify), the quarantine's --check, a --redeploy; 8j (typed, both
#           off: RB_COPY_AT, no 125 s wait); 5f (a --redeploy → S1′); master's pass; 6b (the REDEPLOY capitals, a weakened copy)
#   step 9  8m: the wording saved, the switches off as printed, not restored, ROLLBACK typed; QD25's restore printed after
#           the put-back, run as printed under 5.18.107 with RESTORE typed; RB_NOTHING; a --redeploy → S1′
#   step 10 8k: both on as printed, ROLLBACK typed anyway; 5g (a --redeploy refused while on); 8k1–8k4, the repairs as
#           printed, the refused order first, each with 8k5's nothing-left-behind readings; 8l (p planted: the rollback's
#           p/d note, a --check refusing on p, put back); 8k6 → 5.18.107 serving, Part QF '0'
# 8e is read on the off pair, not on 8b's state: rb_kq answers "on" for a switch some place reads on BEFORE it looks at an
# unread place (the script, "case ",$(kv "$1" ns)," in *",$2:"*) printf 'on'"), so with both '1' in k and s an undecodable
# <data>/config.json changes nothing rb_pre108 says — the unread path, and its weakened copy, are reached only off.
# Every printed command is run exactly as a run printed it (run_line108c), each first compared with its own assignment in
# the script rendered with the sandbox's values (rbcmd108, whose control is 108-infra's own composition of AFTER_CMD,
# ROLLBACK_CMD and REDEPLOY_CMD), so a command printed otherwise is named before anything runs it. A printed command line
# ends in its log's tee: its exit status is tee's, 0, whatever the tool said — a refusal is read from the tool's own words
# and from k and s unchanged, never from the line's exit status. Every text a check expects is a registered text (the keys
# rb8.*; design §B.9), rendered where the script's line holds a variable (qtr108, or a printf format through rbpf108).
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-8. the rollback (QD14–QD17, QD25, QD29, QD30): declined with Part QF on, on in p, half on, off and unread; the wording saved and restored as printed; a typed rollback not verified; the typed rollbacks, the redeploys and the REDEPLOY capitals; both switches left on through a rollback and their repair, as printed (design §F steps 7–10) =="
# What 108-8 calls from the earlier parts and the chain — said here once, before any run.
for f108 in run108c run_line108c last108 rc108 fresh108 rbno108 rbq108 rbx108 rbcopy108 rbset108 dredeploy108 aft108 verd108 \
            nogo108 checkgo108 mutant108 anc108 qtv108 qtr108 kvs108 jv108 js108 printed108 sget108 sv108 a13keep108 r18keep108 \
            armrb108 LEFT108 kept108 seedk108 sd108 pinroot108 ph108 installed108 ledgerx108 ledger108 fxs107 fxb107 nskept107 \
            seed106r sd106 master106 qcheck106 idle104 owner104 dk104 fnow104 clkfwd107 nsd107 sqx data94 live inst_ver okline has fails \
            check n103; do
  declare -F "$f108" >/dev/null || { echo "refusing: 108-8 needs $f108(), which no earlier part or the chain defined"; exit 2; }
done
for v108 in DEPLOY108 P108 P108F V108 B108 B108F BV108 OUT108 STATE108 R108 KEEP108 NSK107 SALES104 REPO P PD DATA VAULT \
            IN_CONTAINER PDD104_IN QFS108 TX107 L2ON108 EXP_AFTER108 EXP_ROLLBACK108 EXP_REDEPLOY108 DATE_TS98 CM108 ALLCSV108 \
            SETX108 SB; do
  [ -n "${!v108:-}" ] || { echo "refusing: 108-8 needs $v108, which no earlier part or the chain set"; exit 2; }
done

# ── 108-8's renderers and readers (read-only; none prints a value but a switch's own) ────────────────────────────────────
rbpf108() {   # rbpf108 KEY ARG… — a registered printf format (the script's single-quoted text, each '"'"' an apostrophe), printed as
              # the script prints it, its %s the ARGs
  local t; t="$(qtv108 "$1")" || { printf '<rbpf108 %s unregistered>' "$1"; return 1; }; shift
  t="$(sed "s/'\"'\"'/'/g" <<<"$t")"
  # shellcheck disable=SC2059
  printf "$t" "$@"
}
rbunq108() { local t; t="$(qtv108 "$1")" || { printf '<rbunq108 %s unregistered>' "$1"; return 1; }; sed 's/\\"/"/g' <<<"$t"; }   # rbunq108 KEY — a registered text whose \" the script's note prints as "
rbcmd108() {   # rbcmd108 'NAME="…"' — one of the script's display-variable assignments, rendered as the script prints it: \$, \" and \\
               # unescaped; each $NAME the value the sandbox gives the script — DB_OWNER the book's owner (owner104, as the script
               # reads it), PDD_IN, CONTAINER, IN_CONTAINER, REPO, PLUGIN, EXPECTED_PLUGIN_COMMIT, EXPECTED_VERSION, BASELINE_COMMIT
               # — and each $(LOGW MODE) as LOGW108 prints it; any other expansion, or none at all, prints a marker matching nothing
  python3 -I - "$1" "${OWN108:-}" "$PDD104_IN" "${CT108:-}" "$IN_CONTAINER" "$REPO" "$P" "$P108" "$V108" "$B108" "$OUT108" "$DATE_TS98" <<'PY' 2>/dev/null || printf '<rbcmd108 unrendered>'
import re, sys
t = sys.argv[1]
v = dict(zip(('DB_OWNER', 'PDD_IN', 'CONTAINER', 'IN_CONTAINER', 'REPO', 'PLUGIN', 'EXPECTED_PLUGIN_COMMIT', 'EXPECTED_VERSION',
              'BASELINE_COMMIT'), sys.argv[2:11]))
out, ts = sys.argv[11], sys.argv[12]
m = re.fullmatch(r'[A-Z][A-Z0-9_]*="(.*)"', t, re.S)
assert m and all(v.values()) and out and ts, 'form'
body = m.group(1)
assert '"' not in body.replace('\\"', ''), 'an unescaped double quote'
n = [0]
def sub(x):
    n[0] += 1
    if x.group(1) is not None:
        return x.group(1)
    if x.group(2) is not None:
        return '2>&1 | ( umask 077; exec tee %s/%s-%s.log )' % (out, x.group(2), ts)
    return v[x.group(3)]
r = re.sub(r'\\([$"\\`])|\$\(LOGW ([A-Za-z0-9_.-]+)\)|\$([A-Z][A-Z0-9_]*)', sub, body)
assert n[0] >= 2 and '\\' not in r and '\n' not in r, 'expansion'
sys.stdout.write(r)
PY
}
rbcmdx108() {   # rbcmdx108 KEY — rbcmd108 of a registered assignment; one that does not render is the harness's own fault (anchor-missing)
  local t r; t="$(qtv108 "$1")" || { printf '<rbcmdx108 %s unregistered>' "$1"; return 1; }
  r="$(rbcmd108 "$t")"; case "$r" in '<'*) echo "rbcmdx108:$1" >> "$SB/anchor-missing" ;; esac; printf '%s' "$r"
}
rbcaps108() {   # rbcaps108 FULL FEES — rb_qf_caps's words for Part QF's two switches, connection_quote_full_enabled first: each off
                # (left out), on:<places> or unread, joined as the script joins them
  local out="" sep="" k w
  for k in connection_quote_full_enabled quote_fees_enabled; do
    case "$k" in connection_quote_full_enabled) w="$1" ;; *) w="$2" ;; esac
    case "$w" in
      off) continue ;;
      on:*) out="$out$sep$(qtr108 rb8.capson '$(rb_qf_at "$1" "$k")' "${w#on:}" '$k' "$k")" ;;
      *) out="$out$sep$(qtr108 rb8.capsun '$k' "$k")" ;;
    esac
    sep="; "
  done
  printf '%s' "$out"
}
rbcapsln108() {   # rbcapsln108 pre|post FULL FEES — the capitals line, whole: rb_pre108's before the question (pre), rb108's after the put-back (post)
  local t
  if [ "$1" = pre ]; then t="$(qtr108 rb8.capstail '$BASELINE_VERSION' "$BV108" '$EXPECTED_VERSION' "$V108" '$OUT' "$OUT108")"
  else t="$(qtr108 rb8.capspost '$BASELINE_VERSION' "$BV108" '$EXPECTED_VERSION' "$V108" '$OUT' "$OUT108")"; fi
  printf '%s%s%s' "$(qtv108 inf108.notep)" "$(rbcaps108 "$2" "$3")" "$t"
}
rbask108() { rbpf108 rb8.prompt "$BV108" "$B108" "$P108" "$(qtr108 rb8.say '$q1' "$1" '$q2' "$2")"; }   # rbask108 Q1 Q2 — the ROLLBACK question as rb_pre108 leaves it (the typed answer follows it on its line)
rbbefore108() { awk -v k="$(qtv108 inf108.typerb)" 'index($0, k) { exit } { print }' <<<"$1"; }    # rbbefore108 OUTPUT — up to the ROLLBACK question: rb_pre108
rbafter108() { awk -v k="$(qtv108 inf108.typerb)" 'f || index($0, k) { f = 1; print }' <<<"$1"; }  # rbafter108 OUTPUT — from the question on: the put-back and rb108
rbln108() { local n; n="$(grep -nxF -- "$2" <<<"$1" | head -1 | cut -d: -f1)"; echo "${n:-0}"; }    # rbln108 OUTPUT LINE — the first line number holding LINE whole, or 0
# The open YES windows (QD29): rb_pre108's line read back from the run (its prefix the registered text's own), then rendered
# again from its registered text with the values read, and found whole — so a reading is the script's own line, never a guess.
RBYP108="$(qtv108 rb8.yesn)"; RBYP108="$(qtv108 inf108.notep)${RBYP108%%:*}"
RBUP108="$(sed -nE 's/.*echo "; \$\(kv "\$o" unparsed\)( [^"]+)"\).*/\1/p' <<<"$(qtv108 rb8.yesn)")"   # the counted line's unparsed clause, as its echo writes it
rbyes108() {   # rbyes108 OUTPUT — "count|N|C|V|U|YH|YHS" (N with a quotation record of C replies in V conversations, U not parsed, the
               # window YH hours, YHS its setting's word) or "ind|N|YH|YHS" (INDETERMINATE: no reply at all in the window), or none
  local l; l="$(grep -F -- "$RBYP108" <<<"$1" | head -1)"
  python3 -I -c 'import re, sys
l = sys.argv[1]
m = re.match(r"  note  RB108 the open YES windows: (\d+) of the assistant\x27s (\d+) replies in the last (\d+) hours \(connection_quote_yes_hours: (.+?)\) carry a quotation record \(cq\), in (\d+) conversation\(s\)(?:; (\d+) whose time does not parse, not counted)? — ", l)
n = re.fullmatch(r"  note  RB108 the open YES windows are INDETERMINATE: no reply of the assistant\x27s at all in the last (\d+) hours \(connection_quote_yes_hours: (.+?)\), so a count of (\d+) says nothing", l)
print("count|%s|%s|%s|%s|%s|%s" % (m.group(1), m.group(2), m.group(5), m.group(6) or "0", m.group(3), m.group(4)) if m
      else "ind|%s|%s|%s" % (n.group(3), n.group(1), n.group(2)) if n else "none")' "$l" 2>/dev/null || echo none
}
rbyesln108() {   # rbyesln108 N C V U YH YHS — the counted line, whole, from its registered text
  printf '%s%s' "$(qtv108 inf108.notep)" "$(qtr108 rb8.yesn '$( [ "$(kv "$o" unparsed)" = "0" ] || echo "; $(kv "$o" unparsed) whose time does not parse, not counted")' "$( [ "$4" = 0 ] || printf '; %s%s' "$4" "$RBUP108")" '$(kv "$o" nyes)' "$1" '$(kv "$o" ctl)' "$2" '$(kv "$o" convs)' "$3" '$yhs' "$6" '$yh' "$5" '$BASELINE_VERSION' "$BV108" '$EXPECTED_VERSION' "$V108")"
}
rbyesind108() { printf '%s%s' "$(qtv108 inf108.notep)" "$(qtr108 rb8.yesind '$yhs' "$3" '$yh' "$2" '$(kv "$o" nyes)' "$1")"; }   # rbyesind108 N YH YHS — the INDETERMINATE line, whole
# What a printed command changes in the four places (map-cases 8k3's "the LK map changes only at that key"): every key of the
# LK reading — the ladder's and the script's $X list (ALLCSV108, SETX108) — in k, s, p and d, each as key@place=<sha256 prefix
# of its JSON value>, sorted; never a value. And what a repair could leave behind (8k5).
rbkmap108() {
  sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
  python3 -I - "$DATA/kyc_config.json" "$DATA/plugin.sqlite3" "$PD/data/config.json" "$DATA/config.json" "$ALLCSV108,$SETX108" <<'PY' 2>/dev/null || echo unread
import hashlib, json, os, sqlite3, sys
kf, db, pf, df, names = sys.argv[1:6]
want = set(n for n in names.split(',') if n)
def fread(f):
    if not os.path.exists(f):
        return {}
    d = json.load(open(f, encoding='utf-8'))
    assert isinstance(d, dict)
    return d
c = sqlite3.connect('file:%s?mode=ro' % db, uri=True, timeout=15)
c.execute('PRAGMA query_only = ON')
r = c.execute('SELECT data FROM kyc_config WHERE id = 0').fetchone()
s = json.loads(r[0]) if r else {}
assert want and isinstance(s, dict)
out = []
for p, d in (('k', fread(kf)), ('s', s), ('p', fread(pf)), ('d', fread(df))):
    for k in d:
        if k in want:
            out.append('%s@%s=%s' % (k, p, hashlib.sha256(json.dumps(d[k], sort_keys=True).encode('utf-8')).hexdigest()[:16]))
print('\n'.join(sorted(out)))
PY
}
rbkmoved108() { comm -3 <(printf '%s\n' "$1" | LC_ALL=C sort) <(printf '%s\n' "$2" | LC_ALL=C sort) | tr -d '\t' | sed 's/=.*$//' | grep . | LC_ALL=C sort -u | paste -sd' ' -; }   # rbkmoved108 BEFORE AFTER — the key@place entries that differ
rblb108() {   # rblb108 — "N|D|V|S|M|F|L": N tmp.* folders the book's owner has in the stand-in exec's TMPDIR (the harness's own,
              # which the stand-in's -u path keeps; D their names' digest), V vault.json files under them, S and M the live vault's
              # sha256 prefix and mtime, F the data folder's file names' digest (after a checkpoint), L the migration ledger's digest
  local t="${TMPDIR:-/tmp}" u="${OWN108%%:*}" l
  l="$(find "$t" -mindepth 1 -maxdepth 1 -type d -name 'tmp.*' -uid "$u" 2>/dev/null | LC_ALL=C sort)"
  sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
  printf '%s|%s|%s|%s|%s|%s|%s' "$(grep -c . <<<"$l")" "$(sha256sum <<<"$l" | cut -c1-16)" \
    "$(find "$t" -mindepth 2 -maxdepth 2 -path "$t/tmp.*/vault.json" 2>/dev/null | grep -c .)" \
    "$(sha256sum < "$VAULT" 2>/dev/null | cut -c1-16)" "$(stat -c %Y "$VAULT" 2>/dev/null)" \
    "$(find "$DATA" -mindepth 1 -printf '%P\n' 2>/dev/null | LC_ALL=C sort | sha256sum | cut -c1-16)" "$(ledgerx108 | sha256sum | cut -c1-16)"
}
rbpret108() {   # rbpret108 STREAM — review 1, P7-3: run in the background while a --rollback tees STREAM (R108_STREAM), until
                # STREAM.end appears: "D Q", D the seconds from stage B's header (rb8.bhdr) to the ROLLBACK question (inf108.typerb)
                # — rb_pre108, where 5.18.107's RB107 waited 125 s before the question, and nothing of stage A before it or of the
                # put-back after it — and Q the wall clock's second the question was seen; late when the question was already
                # there at the header's first sight (nothing measured), unread when either never came
  local a b h="" q i=0; a="$(qtv108 rb8.bhdr)"; b="$(qtv108 inf108.typerb)"
  while :; do
    if [ -z "$h" ] && grep -qF -- "$a" "$1" 2>/dev/null; then h="$(date -u +%s)"; ! grep -qF -- "$b" "$1" 2>/dev/null || { echo late; return 0; }; fi
    if [ -n "$h" ] && grep -qF -- "$b" "$1" 2>/dev/null; then q="$(date -u +%s)"; echo "$(( q - h )) $q"; return 0; fi
    [ ! -e "$1.end" ] && [ "$i" -lt 12000 ] || break
    sleep 0.05; i=$((i+1))
  done
  echo unread
}

# ── 108-8-0 the commands this section runs, each rendered from its own assignment in the script (design §B.9: the assignment a
# registered text; never typed). The renderer's control: AFTER_CMD, ROLLBACK_CMD and REDEPLOY_CMD rendered equal 108-infra's
# own compositions of them (EXP_*108), and a name the sandbox does not give, or nothing to expand, is refused. ──
OWN108="$(owner104)"
CT108="$(sed -nE 's/^CONTAINER="\$\{UCRM_CONTAINER:-([a-z0-9_.-]+)\}"$/\1/p' <<<"$(qtv108 rb8.container)")"
MST108="$(sv108 "" MASTER)"; PSRB108="$(sv108 "" PERSONA_RB_SIGNATURE)"; SAV108="$(sv108 "" SA_TXT_V10)"
EXFULLOFF108="$(rbcmdx108 rb8.fulloff)"; EXFEESOFF108="$(rbcmdx108 rb8.feesoff)"; EXFEESON108="$(rbcmdx108 rb8.feeson)"; EXFULLON108="$(rbcmdx108 rb8.fullon)"
EXFULLREP108="$(rbcmdx108 rb8.fullrep)"; EXFEESREP108="$(rbcmdx108 rb8.feesrep)"; EXRST108="$(rbcmdx108 rb8.restore)"; EXPB108="$(rbcmdx108 rb8.putback)"
check "$(case "$OWN108" in 0:*|'') echo "owner:$OWN108" ;; *:*) echo owner ;; *) echo "owner:$OWN108" ;; esac)|$( [ -n "$CT108" ] && [ -z "${UCRM_CONTAINER:-}" ] && dk104 exec "$CT108" true && echo container)|$( [ "$(sv108 "" PLUGIN)" = "$P" ] && echo plugin)|$( [ "$(rbcmdx108 inf108.aftercmd)" = "$EXP_AFTER108" ] && [ "$(rbcmdx108 inf108.rbcmd)" = "$EXP_ROLLBACK108" ] && [ "$(rbcmdx108 inf108.rdcmd)" = "$EXP_REDEPLOY108" ] && echo control)|$(rbcmd108 'X_CMD="cd $RH108_NO_SUCH_NAME && true"' | grep -c '^<')$(rbcmd108 'X_CMD="nothing to expand"' | grep -c '^<')|$(for x108 in "$EXFULLOFF108" "$EXFEESOFF108" "$EXFEESON108" "$EXFULLON108" "$EXFULLREP108" "$EXFEESREP108" "$EXRST108" "$EXPB108"; do case "$x108" in ''|'<'*) echo bad ;; esac; done | grep -c .)|$(has "$EXFULLOFF108" '--key connection_quote_full_enabled --value 0')$(has "$EXFEESOFF108" '--key quote_fees_enabled --value 0')$(has "$EXFEESON108" '--key quote_fees_enabled --value 1')$(has "$EXFULLON108" '--key connection_quote_full_enabled --value 1')|$(has "$EXFULLREP108" " $PDD104_IN $P connection_quote_full_enabled 2>&1 ")$(has "$EXFEESREP108" " $PDD104_IN $P quote_fees_enabled 2>&1 ")|$(has "$EXRST108" "cd $REPO && bash scripts/qf-wording-restore.sh ")$(has "$EXPB108" "git checkout $B108 ")" \
      "owner|container|plugin|control|11|0|yesyesyesyes|yesyes|yesyes" \
  "108-8-0 the printed commands this section runs, each rendered from its own assignment in the script with the sandbox's values — the book's owner ($OWN108, never root), the container the script names (the stand-in knows it), the plugin folder it names: Part QF's six set_config lines, QD25's restore and the put-back; the renderer's control — AFTER_CMD, ROLLBACK_CMD and REDEPLOY_CMD equal 108-infra's own compositions, a name the sandbox does not give and an assignment with nothing to expand each refused"

# ══ step 7 — the rollback answered anything but ROLLBACK: rb_pre108 before the question, read-only, never a refusal ══════
echo; echo "== 108-8 (step 7). declined rollbacks — Part QF on, on in p, half on, off, a place unread; the readers' controls; the open YES windows; the wording saved, QD14's order read, the switches off and the wording restored, each as printed =="
check "$(live)|$(inst_ver)|$(sget108 "$STATE108" REDEPLOY)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kvs108 ssha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kept108)|$(nskept107)|$(LEFT108)|$( [ -e "$SALES104/qf-wording-kept.json" ] && echo kept || echo none)" \
      "$P108|$V108||\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108|0|0|none|none" \
  "108-8-1 the entry (step 6's exit, S1): $P108 ($V108) serving after D1 (REDEPLOY empty); Part QF's two switches '1' in kyc_config.json and the store row (6d, as printed); K, Q and W.1 '1'; the interim tax sentences in both places; nothing kept, no trigger armed, no kept wording copy"
RBP108=()   # every rb_pre108 this section reads (8i: the plans note in each, and no drain's wait in any)

# ── 8b — both on in k and s (6d's state, made by 5.18.108's own printed set_config lines) ──
rbno108; O8B_108="$RBNO108"; RBP108+=("$O8B_108")
check "$(has "$O8B_108" "$(qtv108 inf108.rbhdr)")|$(grep -cxF -- "$(rbcapsln108 pre on:k+s on:k+s)" <<<"$O8B_108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$O8B_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(rbunq108 rb8.saved0)" <<<"$O8B_108")|$(grep -cxF -- "$(qtv108 rb8.then)" <<<"$O8B_108")|$(grep -cxF -- "      $EXFEESOFF108" <<<"$O8B_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(rbunq108 rb8.saved1)" <<<"$O8B_108")|$(has "$O8B_108" "$(qtv108 inf108.notep)$(qtv108 rb8.pdpre)")|$(has "$O8B_108" "$(qtv108 inf108.notep)$(qtv108 rb8.offpre)")|$(has "$O8B_108" "$(rbask108 on on)")" \
      "yes|1|1|1|1|1|1|no|no|yes" \
  "108-8b both on in k and s (6d's state), the rollback answered no: rb_pre108 says in capitals that each READS ON IN k+s, that once $BV108's tools are installed none can turn it off and a redeploy refuses — answer anything but ROLLBACK; connection_quote_full_enabled's off command alone and its 'it prints the line' note, the line that the second is refused until the first has printed, quote_fees_enabled's off command alone and its note; no p/d note, no off note; the question says on, on"
rbq108 "108-8b'"
F8B_108="$(printed108 "$O8B_108" '--key connection_quote_full_enabled --value 0')"; E8B_108="$(printed108 "$O8B_108" '--key quote_fees_enabled --value 0')"
check "$( [ "$F8B_108" = "$EXFULLOFF108" ] && echo full)|$( [ "$E8B_108" = "$EXFEESOFF108" ] && echo fees)|$(a="$(rbln108 "$O8B_108" "      $EXFULLOFF108")"; b="$(rbln108 "$O8B_108" "      $EXFEESOFF108")"; [ "$a" -ge 1 ] && [ "$a" -lt "$b" ] && echo order)" "full|fees|order" \
  "108-8b\" the two printed commands are $V108's own assignments rendered with the sandbox's values — the lines 6d's --after-only printed from the same assignments — connection_quote_full_enabled's first (QD14)"

# ── 8d — the switch on in p as well (a generic writer's state, which no command repairs): its own capitals ──
X8D_108="$(fxs107 p c8d '{"connection_quote_full_enabled":"1"}')"
check "$(sd106 "$X8D_108" 0 fixture)|$(nskept107)" "true|$( [ "$(sd106 "$X8D_108" 0 was)" = present ] && echo 2 || echo 1)" "108-8d0 the plant (a FIXTURE): connection_quote_full_enabled '1' in <plugin>/data/config.json (p), beside k and s, the file kept first — its record, and its bytes where it was there (review 1, P7-2: 2 or 1 by the seed's own 'was')"
rbno108; O8D_108="$RBNO108"; RBP108+=("$O8D_108")
check "$(grep -cxF -- "$(rbcapsln108 pre on:p+k+s on:k+s)" <<<"$O8D_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.pdpre)" <<<"$O8D_108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$O8D_108")|$(grep -cxF -- "      $EXFEESOFF108" <<<"$O8D_108")|$(has "$O8D_108" "$(rbask108 on on)")" \
      "1|1|1|1|yes" \
  "108-8d on in p as well, answered no: the capitals name connection_quote_full_enabled READS ON IN p+k+s and quote_fees_enabled k+s, and RB108 says in capitals that the commands write k and s only — where a switch reads on in p or d, send the log file first, a rollback run again reads it on again; both commands still printed, each alone"
rbq108 "108-8d'"
anc108 rb8pdpre "$(qtv108 rb8.pdprew)" '*[+]x[+]*) note "RB108 THE COMMANDS BELOW WRITE k AND s ONLY'
fresh108; mutant108 c8d-pd rb8pdpre -- --answer no --rollback
check "$(has "$MUT108" "$(qtv108 inf108.notep)$(qtv108 rb8.pdpre)")|$(grep -cxF -- "$(rbcapsln108 pre on:p+k+s on:k+s)" <<<"$MUT108")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtv108 inf108.notconfw)")" "no|1|yes" \
  "108-8d\" a weakened copy whose p/d pattern matches nothing: the capitals still name p+k+s, the p/d note is gone — caught (the copy reached the same question)"
check "$(sd106 "$(fxb107 p c8d)" 0 fixture)|$(nskept107)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" 'true|0|"1"|"1"' \
  "108-8d* p put back by the fixture, nothing kept; k and s still '1'"

# ── 6e — QD32's remedy: connection_quote_full_enabled off alone, as printed; the --after-only's reading of one on ──
O6E_108="$(run_line108c "" "$F8B_108")"
check "$(rc108)|$(has "$O6E_108" '  connection_quote_full_enabled = 0')|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)" '0|yes|"0"|"0"|"1"|"1"' \
  "108-6e0 connection_quote_full_enabled off alone (QD32's remedy) — the line 8b printed, run as printed ($V108's set_config): '  connection_quote_full_enabled = 0', '0' in k and s; quote_fees_enabled still '1'"
master106 "108-6e1"
aft108 "108-6e" PASSED $L2ON108
r18keep108 "108-6e" "$AFT108" >/dev/null
check "$(grep -cxF -- "$(qtr108 echo:rb8.nonepr '$QF_AO_FEES' on)" <<<"$AFT108")|$(grep -cxF -- "$(qtr108 echo:rb8.nonepr2 '$QF_AO_FULL' off)" <<<"$AFT108")|$(grep -cxF -- "$(qtr108 echo:rb8.half0)" <<<"$AFT108")|$(grep -cxF -- "$(qtr108 echo:rb8.half1)" <<<"$AFT108")|$(grep -cxF -- "$(qtr108 echo:rb8.ownhdr '$EXPECTED_VERSION' "$V108")" <<<"$AFT108")|$(grep -cxF -- "      $EXFEESON108" <<<"$AFT108")$(grep -cxF -- "      $EXFULLON108" <<<"$AFT108")" \
      "1|1|1|1|0|00" \
  "108-6e the --after-only with one on: the owner's steps 'none printed: LK-AO reads quote_fees_enabled on and connection_quote_full_enabled off' — the switch-on half done, or a fault remedied by connection_quote_full_enabled off alone (QD32): no uCRM step and no command; no steps header and no switch-on command"
check "$(grep -cxF -- "$(qtr108 echo:rb8.rbblk '$rbq1' off '$rbq2' on)" <<<"$AFT108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$AFT108")|$(grep -cxF -- "      $EXFEESOFF108" <<<"$AFT108")" "1|1|2" \
  "108-6e' its rollback block names 'connection_quote_full_enabled off, quote_fees_enabled on by the run's latest reading of the keys' and prints both off commands (one off, set to 0 again, stays off); the put-back paragraph prints quote_fees_enabled's again — none for the switch that reads off"

# ── 8c — quote_fees_enabled alone on (6e's state); then off, as printed ──
rbno108; O8C_108="$RBNO108"; RBP108+=("$O8C_108")
check "$(grep -cxF -- "$(rbcapsln108 pre off on:k+s)" <<<"$O8C_108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$O8C_108")|$(grep -cxF -- "$(qtv108 rb8.then)" <<<"$O8C_108")|$(grep -cxF -- "      $EXFEESOFF108" <<<"$O8C_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(rbunq108 rb8.saved0)" <<<"$O8C_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(rbunq108 rb8.saved1)" <<<"$O8C_108")|$(has "$O8C_108" "$(rbask108 off on)")" \
      "1|0|0|1|0|1|yes" \
  "108-8c quote_fees_enabled alone on, answered no: the capitals name it alone, k+s; its off command alone with its note — no connection_quote_full_enabled line and no 'then' line; the question says off, on"
rbq108 "108-8c'"
E8C_108="$(printed108 "$O8C_108" '--key quote_fees_enabled --value 0')"
O8C2_108="$(run_line108c "" "$E8C_108")"
check "$( [ "$E8C_108" = "$EXFEESOFF108" ] && echo same)|$(rc108)|$(has "$O8C2_108" '  quote_fees_enabled = 0')|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" \
      'same|0|yes|"0"|"0"|"0"|"0"' \
  "108-8c* quote_fees_enabled off by the line 8c printed, run as printed: '  quote_fees_enabled = 0' — both switches '0' in k and s"

# ── 8a — the off pair ('0' present, as printed) ──
rbno108; O8A_108="$RBNO108"; RBP108+=("$O8A_108")
QWI108="$(rbpf108 rb8.qwsay interim interim interim)"
check "$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.offpre)" <<<"$O8A_108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$O8A_108")$(grep -cxF -- "      $EXFEESOFF108" <<<"$O8A_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.qwint '$(rb_qw_say "$w")' "$QWI108" '$QF_INTERIM_SHA' "$QFS108")" <<<"$O8A_108")|$(grep -cxF -- "      $EXRST108" <<<"$O8A_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.txtother '${RB_PRE_TXT:-not read}' other '$BASELINE_VERSION' "$BV108")" <<<"$O8A_108")|$(has "$O8A_108" "$(rbask108 off off)")" \
      "1|00|1|0|1|yes" \
  "108-8a both off, answered no: 'nothing of Part QF's to turn off before the rollback' (NS-G1's rule, its control held), no off command; the three tax texts read QF-O12's interim sentence (prefix $QFS108): nothing to restore, no restore command; the settings text not v10 (other) — a note; the question says off, off"
rbq108 "108-8a'"

# ── 8e — a place unread (F3): <data>/config.json made undecodable, on the off pair (the header says why), planted and put back ──
X8E_108="$(seed106r "[{\"op\":\"fx_file\",\"place\":\"d\",\"keep\":\"$NSK107\",\"tag\":\"u8e\",\"raw\":\"RH106SECRET- RH108SECRET- not json {\",\"plugin\":\"$PD\"}]")"   # review 1, P7-1: rh106-seed.php refuses any raw text without its own RH106SECRET- mark (rh106_bad); RH108SECRET- is this harness's
check "$(sd106 "$X8E_108" 0 fixture)|$(sd106 "$X8E_108" 0 place)|$(python3 -I -c 'import json, sys
try:
    json.load(open(sys.argv[1], encoding="utf-8")); print("decodes")
except Exception:
    print("undecodable")' "$DATA/config.json")|$(nskept107)" "true|d|undecodable|$( [ "$(sd106 "$X8E_108" 0 was)" = present ] && echo 2 || echo 1)" \
  "108-8e0 the plant (a FIXTURE, F3): <data>/config.json (d) a file that does not decode, kept first — its record, and its bytes where it was there (review 1, P7-2)"
rbno108; O8E_108="$RBNO108"; RBP108+=("$O8E_108")
check "$(has "$O8E_108" "$(qtv108 inf108.rbhdr)")|$(grep -cxF -- "$(rbcapsln108 pre unread unread)" <<<"$O8E_108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$O8E_108")|$(grep -cxF -- "$(qtv108 rb8.then)" <<<"$O8E_108")|$(grep -cxF -- "      $EXFEESOFF108" <<<"$O8E_108")|$(has "$O8E_108" "$(qtv108 inf108.notep)$(qtv108 rb8.offpre)")|$(has "$O8E_108" "$(qtv108 inf108.notep)$(qtv108 rb8.pdpre)")|$(has "$O8E_108" "$(rbask108 unread unread)")" \
      "yes|1|1|1|1|no|no|yes" \
  "108-8e a place unread, both '0' in k and s, answered no: rb_pre108 is reached, and since $V108 a place not read is never 'off' — connection_quote_full_enabled COULD NOT BE READ; quote_fees_enabled COULD NOT BE READ, in capitals, both off commands each alone; no off note, no p/d note; the question says unread, unread"
rbq108 "108-8e'"
echo "  note  RH-NOTE 108-8e: beside rb_pre108, what the declined rollback read with <data>/config.json undecodable (design §B.14: recorded as the script did it, never foretold) — FAIL lines before the question: $(fails "$O8E_108")$( [ "$(fails "$O8E_108")" = 0 ] || printf ' (%s)' "$(grep -E '^  FAIL  ' <<<"$O8E_108" | cut -c9- | awk '{ print $1 }' | LC_ALL=C sort | uniq -c | awk '{ printf "%s%s x%s", (NR > 1 ? ", " : ""), $2, $1 }')"); the tax texts: $(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.qwint '$(rb_qw_say "$w")' "$QWI108" '$QF_INTERIM_SHA' "$QFS108")" <<<"$O8E_108") interim line(s), $(grep -cxF -- "      $EXRST108" <<<"$O8E_108") restore command(s)"
anc108 rb8unread "$(qtv108 rb8.unread)" "printf 'off'   # rh108: a place not read taken as off"
fresh108; mutant108 c8e-unread rb8unread -- --answer no --rollback
check "$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.offpre)" <<<"$MUT108")|$(grep -cxF -- "$(rbcapsln108 pre unread unread)" <<<"$MUT108")|$(has "$MUT108" "$(rbask108 off off)")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtv108 inf108.notconfw)")" "1|0|yes|yes" \
  "108-8e\" a weakened copy whose rb_kq takes a place not read as off: on the same plant it says both read off and asks off, off — caught (the copy reached the same question)"
X8EB_108="$(fxb107 d u8e)"
check "$(sd106 "$X8EB_108" 0 fixture)|$(nskept107)|$( [ -e "$DATA/config.json" ] && sha256sum < "$DATA/config.json" | cut -c1-16 || echo absent)" "true|0|$(sd106 "$X8E_108" 0 before)" \
  "108-8e* <data>/config.json put back by the fixture, its bytes as before the plant (or absent, as it was), nothing kept"

# ── 8f's reader control and 8g, on 8a's state (the texts interim, the settings text the RH107SECRET- one): weakened copies
# that change only a comparison, each a READER CONTROL, never a production reading ──
anc108 rb8qwsha "$(qtv108 rb8.qwcall)" '"$PDD_IN" "000000000000" 2>/dev/null </dev/null)"'
fresh108; mutant108 c8f-sha rb8qwsha -- --answer no --rollback
QWO108="$(rbpf108 rb8.qwsay other other other)"
check "$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.qwcaps '$(rb_qw_say "$w")' "$QWO108" '$BASELINE_VERSION' "$BV108")" <<<"$MUT108")|$(grep -cxF -- "      $EXRST108" <<<"$MUT108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.rstnote '$OUT' "$OUT108")" <<<"$MUT108")|$(has "$MUT108" "$(qtv108 inf108.notep)$(qtr108 rb8.qwint '$(rb_qw_say "$w")' "$QWI108" '$QF_INTERIM_SHA' "$QFS108")")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtv108 inf108.notconfw)")" "1|1|1|no|yes" \
  "108-8f-0 8f's reader control on 8a's state: a copy whose tax-text reader compares with a prefix no text has reads all three 'other' — the capitals, QD25's restore alone and its note — so the comparison that reads 'interim' in 8a is live"
SAA108="$(qtv108 rb8.satxtcall)"; SAP108='"$SA_TXT_V10"'
anc108 rb8sav "$SAA108" "${SAA108/"$SAP108"/\"${TX107:0:12}\"}"
fresh108; mutant108 c8g-v10 rb8sav -- --answer no --rollback
check "$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.txtv10 '$SA_TXT_V10' "$SAV108" '$BASELINE_VERSION' "$BV108")" <<<"$MUT108")|$(has "$MUT108" "$(qtv108 inf108.notep)$(qtr108 rb8.txtother '${RB_PRE_TXT:-not read}' other '$BASELINE_VERSION' "$BV108")")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtv108 inf108.notconfw)")" "1|no|yes" \
  "108-8g the settings text's v10 branch (QD17): a copy whose rb_pre108 compares the text with the planted RH107SECRET- text's own prefix reads 'v10 … nothing to restore' — the note names the script's recorded prefix, the comparison the copy's — the branch 8a's 'not v10' note leaves"

# ── 8h — the open YES windows (QD29) and their control: 8a's reading first; the plant through ConversationService (book kept) ──
YB108="$(rbyes108 "$O8A_108")"; YT108="${YB108%%|*}"; YN0_108=""; YC0_108=""; YV0_108=""; YU0_108=""; YH0_108=""; YHS0_108=""; YBL108="none"
case "$YT108" in
  count) IFS='|' read -r _ YN0_108 YC0_108 YV0_108 YU0_108 YH0_108 YHS0_108 <<<"$YB108"; YBL108="$(rbyesln108 "$YN0_108" "$YC0_108" "$YV0_108" "$YU0_108" "$YH0_108" "$YHS0_108")" ;;
  ind) IFS='|' read -r _ YN0_108 YH0_108 YHS0_108 <<<"$YB108"; YC0_108=0; YV0_108=0; YBL108="$(rbyesind108 "$YN0_108" "$YH0_108" "$YHS0_108")" ;;
esac
check "$(case "$YT108" in count|ind) echo read ;; *) echo "$YT108" ;; esac)|$(grep -cxF -- "$YBL108" <<<"$O8A_108")|$YHS0_108|$( [ "$(n103 "$YH0_108")" -ge 3 ] && echo hours)|$( [ "$YT108" = count ] || [ "$(n103 "$YN0_108")" = 0 ] && echo consistent)|$( [ -n "$RBUP108" ] && echo clause)" \
      "read|1|default|hours|consistent|clause" \
  "108-8h0 the open YES windows as 8a's rollback read them, before any plant ($YT108: ${YN0_108:-?} with a quotation record of ${YC0_108:-?} replies in the last ${YH0_108:-?} hours, connection_quote_yes_hours ${YHS0_108:-?}) — the line read back and found whole as its registered text renders"
anc108 rb8yesctl "$(qtv108 rb8.yesctl)" 'nyes=*" ctl=X "*)'
anc108 rb8yescq "$(qtv108 rb8.yescq)" "if (true) { \$n++; \$cv[(int)\$r['conversation_id']] = 1; }"
if [ "$YT108" = ind ]; then
  # INDETERMINATE prints no count of the rows whose time does not parse: read on the same state by the copy with that branch
  # taken out (8h's control's own weakened copy, below) — a measuring copy, said so
  fresh108; mutant108 c8h-base rb8yesctl -- --answer no --rollback
  YBM108="$(rbyes108 "$MUT108")"; IFS='|' read -r YMT108 YMN108 YMC108 YMV108 YU0_108 YMH108 YMHS108 <<<"$YBM108"
  check "$YMT108|$YMN108|$YMC108|$YMV108|$YMH108|$YMHS108|$(grep -cxF -- "$(rbyesln108 "$YMN108" 0 0 "$YU0_108" "$YH0_108" "$YHS0_108")" <<<"$MUT108")" \
        "count|$YN0_108|0|0|$YH0_108|$YHS0_108|1" \
    "108-8h0' the base's count of replies whose time does not parse, which the INDETERMINATE line does not print, read by the copy with that branch taken out (a measuring copy, never a production reading): ${YU0_108:-?}"
fi
YO108=$(( ($(n103 "$YH0_108") + 8) * 3600 ))   # Y4: eight hours outside the window, whatever the window reads
Y8H_108="$(seedk108 "$(pinroot108)" cq_add y8h "\"rows\":[{\"phone\":\"$(ph108 71)\",\"name\":\"RH108SECRET- a customer\",\"cq\":1,\"form\":\"plain\",\"ago_s\":3600},{\"phone\":\"$(ph108 72)\",\"name\":\"RH108SECRET- a customer\",\"cq\":1,\"form\":\"escaped\",\"ago_s\":7200},{\"phone\":\"$(ph108 73)\",\"name\":\"RH108SECRET- a customer\",\"cq\":0,\"form\":\"plain\",\"ago_s\":3600},{\"phone\":\"$(ph108 74)\",\"name\":\"RH108SECRET- a customer\",\"cq\":1,\"form\":\"plain\",\"ago_s\":$YO108},{\"phone\":\"$(ph108 75)\",\"name\":\"RH108SECRET- a customer\",\"cq\":1,\"form\":\"plain\",\"sent_at\":\"RH108 not a time\"}]")"
check "$(sd108 "$Y8H_108" op)|$(sd108 "$Y8H_108" kept)|$(sd108 "$Y8H_108" rows)|$(sd108 "$Y8H_108" cq_rows)|$(sd108 "$Y8H_108" escaped)|$(sd108 "$Y8H_108" unparsed)|$(sd108 "$Y8H_108" convs)|$( [ "$(kept108)" -ge 1 ] && echo kept)" \
      "cq_add|book|5|4|1|1|5|kept" \
  "108-8h1 the plant (FIXTURES through ConversationService::storeMessage, the book kept first): five assistant replies on five of 108's numbers — Y1 with a quotation record an hour ago, Y2 with one in the escaped form two hours ago, Y3 with none an hour ago, Y4 with one outside the window, Y5 with one and a time that does not parse"
rbno108; O8H_108="$RBNO108"; RBP108+=("$O8H_108")
YX108="$(rbyesln108 $(( $(n103 "$YN0_108") + 2 )) $(( $(n103 "$YC0_108") + 3 )) $(( $(n103 "$YV0_108") + 2 )) $(( $(n103 "$YU0_108") + 1 )) "$YH0_108" "$YHS0_108")"
check "$(grep -cxF -- "$YX108" <<<"$O8H_108")|$(rbyes108 "$O8H_108" | cut -d'|' -f1)" "1|count" \
  "108-8h the open YES windows with the plant, answered no: two more with a quotation record (Y1, Y2 — both forms) of three more replies (Y3 counted, Y4 outside the window), in two more conversations, and one more whose time does not parse, not counted (Y5) — counts only, a note"
rbq108 "108-8h'"
fresh108; mutant108 c8h-cq rb8yescq -- --answer no --rollback
YW108="$(rbyes108 "$MUT108")"
check "$(cut -d'|' -f1 <<<"$YW108")|$( [ "$(cut -d'|' -f2 <<<"$YW108")" = "$(cut -d'|' -f3 <<<"$YW108")" ] && echo every)|$(cut -d'|' -f3 <<<"$YW108")|$(grep -cxF -- "$YX108" <<<"$MUT108")" "count|every|$(( $(n103 "$YC0_108") + 3 ))|0" \
  "108-8h\" a weakened copy that counts every reply as carrying a quotation record: its count equals the replies' — caught"
YHK0_108="$(jv108 connection_quote_yes_hours)|$(js108 connection_quote_yes_hours)"
S8H_108="$(seedk108 "$(pinroot108)" setk108 c8h '"keys":{"connection_quote_yes_hours":"1"}')"
check "$(sd108 "$S8H_108" op)|$(sd108 "$S8H_108" places)|$(sd108 "$S8H_108" fixture)|$(jv108 connection_quote_yes_hours)|$(js108 connection_quote_yes_hours)" 'setk108|k,s|0|"1"|"1"' \
  "108-8h2 the control's setting: connection_quote_yes_hours '1' in k and s through PluginConfig::saveOverrides (the generic writer), both kept first"
clkfwd107 3700
rbno108; O8HC_108="$RBNO108"; RBP108+=("$O8HC_108")
check "$(grep -cxF -- "$(rbyesind108 0 1 set)" <<<"$O8HC_108")|$(rbyes108 "$O8HC_108" | cut -d'|' -f1)" "1|ind" \
  "108-8h2' the control (the clock past the one-hour window, said so): no reply of the assistant's at all in the last 1 hours (connection_quote_yes_hours: set) — INDETERMINATE, so a count of 0 says nothing, never 'none open'"
rbq108 "108-8h2\""
fresh108; mutant108 c8h-ctl rb8yesctl -- --answer no --rollback
check "$(grep -cxF -- "$(rbyesind108 0 1 set)" <<<"$MUT108")|$(grep -cxF -- "$(rbyesln108 0 0 0 $(( $(n103 "$YU0_108") + 1 )) 1 set)" <<<"$MUT108")" "0|1" \
  "108-8h2* a weakened copy without the INDETERMINATE branch prints its count of 0 of 0 replies as a reading — caught"
B8H_108="$(seedk108 "$(pinroot108)" cq_back y8h)"; U8H_108="$(seedk108 "$(pinroot108)" setk108_undo c8h)"
check "$(sd108 "$B8H_108" op)|$(sd108 "$B8H_108" since)|$(sd108 "$U8H_108" op)|$(sd108 "$U8H_108" since_k)|$(sd108 "$U8H_108" since_s)|$(jv108 connection_quote_yes_hours)|$(js108 connection_quote_yes_hours)|$(kept108)" \
      "cq_back|moved|setk108_undo|as-planted|already|$YHK0_108|0" \
  "108-8h* put back in the map's order: the book first ('moved' — the control's store row was written after the plant), its whole store row with it, so the setting's undo finds k as planted and the store row already back; nothing kept"

# ── the wording, as root docs/77 §QF.16 step 6 gives it: the switches on as a PASSED --after-only prints them, then
# scripts/qf-wording-switch-on.sh with YES typed through the pty (never with git pull) ──
master106 "108-8w0"
aft108 "108-8w" PASSED $L2ON108
r18keep108 "108-8w" "$AFT108" >/dev/null
FON7_108="$(printed108 "$AFT108" '--key quote_fees_enabled --value 1')"; UON7_108="$(printed108 "$AFT108" '--key connection_quote_full_enabled --value 1')"
check "$( [ "$FON7_108" = "$EXFEESON108" ] && echo fees)|$( [ "$UON7_108" = "$EXFULLON108" ] && echo full)|$(grep -cxF -- "$(qtr108 echo:rb8.ownhdr '$EXPECTED_VERSION' "$V108")" <<<"$AFT108")|$(grep -cxF -- "$(qtr108 echo:rb8.redep1)" <<<"$AFT108")$(grep -cxF -- "$(qtr108 echo:rb8.redep2)" <<<"$AFT108")" \
      "fees|full|1|00" \
  "108-8w the --after-only with both off: the owner's steps, step 5's two set_config commands printed, each its own assignment; no REDEPLOY capitals (REDEPLOY empty — 6b's control)"
O7F_108="$(run_line108c "" "$FON7_108")"; R7F_108="$(rc108)"; O7U_108="$(run_line108c "" "$UON7_108")"; R7U_108="$(rc108)"
check "$R7F_108|$(has "$O7F_108" '  quote_fees_enabled = 1')|$R7U_108|$(has "$O7U_108" '  connection_quote_full_enabled = 1')|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" \
      '0|yes|0|yes|"1"|"1"|"1"|"1"' "108-8w1 step 5 as printed, in its order: '  quote_fees_enabled = 1', then '  connection_quote_full_enabled = 1' — both '1' in k and s"
QWV108="$(python3 -I - "$REPO/scripts/qf-wording.php" <<'PY' 2>/dev/null
import hashlib, re, sys
s = open(sys.argv[1], encoding='utf-8').read()
out = []
for k in ('ai_fact_kit_taxes', 'ai_fact_prices'):
    m = re.findall(r"^\s*'%s'\s*=>\s*\"([^\"\\$]*)\",$" % k, s, re.M)
    out.append(hashlib.sha256(m[0].encode('utf-8')).hexdigest()[:12] if len(m) == 1 else 'unread:%d' % len(m))
print('|'.join(out))
PY
)"
QWSAV108='== saved: the assistant uses the two texts from its next reply =='
QWPAT108="$(sed -nE "s/.*pgrep -f '([^']+)'.*/\1/p" "$REPO/scripts/qf-wording-switch-on.sh" | head -1)"
check "$(grep -cF -- "$QWSAV108" "$REPO/scripts/qf-wording-switch-on.sh")|$(tr '|' '\n' <<<"$QWV108" | grep -cE '^[0-9a-f]{12}$')|$(tr '|' '\n' <<<"$QWV108" | grep -cxF -- "$QFS108")|$( [ -n "$QWPAT108" ] && pgrep -f -- "$QWPAT108" | grep -c .)|$( [ -e "$SALES104/qf-wording-kept.json" ] && echo kept || echo none)" \
      "1|2|0|0|none" "108-8w2-0 before step 6: the tool's own words (counted in it), the two switch-on texts' sha256 prefixes read from scripts/qf-wording.php (neither the interim sentence's), no deploy script running by the tool's own pattern, no kept copy"
OW7_108="$(run_line108c "YES" "cd $REPO && bash scripts/qf-wording-switch-on.sh")"; RW7_108="$(rc108)"
check "$RW7_108|$(has "$OW7_108" "$QWSAV108")|$(stat -c %a "$SALES104/qf-wording-kept.json" 2>/dev/null)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kvs108 ssha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)" \
      "0|yes|600|$QWV108|$QFS108|$QWV108|$QFS108" \
  "108-8w2 step 6 as the owner runs it, YES typed: saved, exit 0; the kept copy mode 600; ai_fact_kit_taxes and ai_fact_prices the switch-on texts in k and s, connection_quote_tax_line still the interim sentence"

# ── 8f0 — QD14's whole order, read before a rollback: the switches on and the wording saved, answered no ──
rbno108; O8F0_108="$RBNO108"; RBP108+=("$O8F0_108")
QWX108="$(rbpf108 rb8.qwsay other other interim)"; QWXL108="$(qtv108 inf108.notep)$(qtr108 rb8.qwcaps '$(rb_qw_say "$w")' "$QWX108" '$BASELINE_VERSION' "$BV108")"
check "$(grep -cxF -- "$(rbcapsln108 pre on:k+s on:k+s)" <<<"$O8F0_108")|$(grep -cxF -- "$QWXL108" <<<"$O8F0_108")|$(grep -cxF -- "      $EXRST108" <<<"$O8F0_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.rstnote '$OUT' "$OUT108")" <<<"$O8F0_108")|$(a="$(rbln108 "$O8F0_108" "      $EXFULLOFF108")"; b="$(rbln108 "$O8F0_108" "      $EXFEESOFF108")"; c="$(rbln108 "$O8F0_108" "      $EXRST108")"; [ "$a" -ge 1 ] && [ "$a" -lt "$b" ] && [ "$b" -lt "$c" ] && echo ordered)|$(has "$O8F0_108" "$(rbask108 on on)")" \
      "1|1|1|1|ordered|yes" \
  "108-8f0 the switches on and the wording saved, answered no: rb_pre108 prints QD14's whole order, each command alone — connection_quote_full_enabled off, quote_fees_enabled off, then QD25's restore, beside the capitals that the texts are not all the interim sentence (other, other, interim)"
rbq108 "108-8f0'"
F8F_108="$(printed108 "$O8F0_108" '--key connection_quote_full_enabled --value 0')"; E8F_108="$(printed108 "$O8F0_108" '--key quote_fees_enabled --value 0')"
O8FF_108="$(run_line108c "" "$F8F_108")"; R8FF_108="$(rc108)"; O8FE_108="$(run_line108c "" "$E8F_108")"; R8FE_108="$(rc108)"
check "$( [ "$F8F_108|$E8F_108" = "$EXFULLOFF108|$EXFEESOFF108" ] && echo printed)|$R8FF_108|$(has "$O8FF_108" '  connection_quote_full_enabled = 0')|$R8FE_108|$(has "$O8FE_108" '  quote_fees_enabled = 0')|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" \
      'printed|0|yes|0|yes|"0"|"0"|"0"|"0"' "108-8f1 the switches off as 8f0 printed them, in its order, each alone: both '0' in k and s"

# ── 8f — the wording saved, the switches off: the texts' capitals and QD25's restore; then the restore as printed ──
rbno108; O8F_108="$RBNO108"; RBP108+=("$O8F_108")
check "$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.offpre)" <<<"$O8F_108")|$(grep -cxF -- "$QWXL108" <<<"$O8F_108")|$(grep -cxF -- "      $EXRST108" <<<"$O8F_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.rstnote '$OUT' "$OUT108")" <<<"$O8F_108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$O8F_108")$(grep -cxF -- "      $EXFEESOFF108" <<<"$O8F_108")|$(has "$O8F_108" "$(rbask108 off off)")" \
      "1|1|1|1|00|yes" \
  "108-8f the wording saved, both off, answered no: Part QF reads off; THE THREE TAX TEXTS ARE NOT ALL QF-O12'S INTERIM SENTENCE (ai_fact_kit_taxes other, ai_fact_prices other, connection_quote_tax_line interim) — answer anything but ROLLBACK; QD25's restore alone and its note; no off command"
rbq108 "108-8f'"
RST7_108="$(printed108 "$O8F_108" 'scripts/qf-wording-restore.sh')"
TWRST108='== restored. The copy is renamed '; TWSW108='THE TWO PART QF SWITCHES DO NOT BOTH READ OFF'; TWVER108=' — installed $VER =='
KR0_108="$(ls -1 "$SALES104"/qf-wording-kept-restored-*.json 2>/dev/null | LC_ALL=C sort)"
check "$( [ "$RST7_108" = "$EXRST108" ] && echo printed)|$(grep -cF -- "$TWRST108" "$REPO/scripts/qf-wording-restore.sh")$(grep -cF -- "$TWSW108" "$REPO/scripts/qf-wording-restore.sh")$(grep -cF -- "$TWVER108" "$REPO/scripts/qf-wording-restore.sh")|$(stat -c %a "$SALES104/qf-wording-kept.json" 2>/dev/null)" "printed|111|600" \
  "108-8f\" the restore 8f printed is QF_RESTORE_CMD's own; the restore's own words counted in it; the kept copy there"
ORS7_108="$(run_line108c "RESTORE" "$RST7_108")"
KR1_108="$(comm -13 <(printf '%s\n' "$KR0_108") <(ls -1 "$SALES104"/qf-wording-kept-restored-*.json 2>/dev/null | LC_ALL=C sort) | grep .)"
check "$(has "$ORS7_108" "$TWRST108$SALES104/qf-wording-kept-restored-")|$(has "$ORS7_108" "$TWSW108")|$(has "$ORS7_108" "${TWVER108/\$VER/$V108}")|$( [ -e "$SALES104/qf-wording-kept.json" ] && echo kept || echo gone)|$(grep -c . <<<"$KR1_108")|$(stat -c %a "$KR1_108" 2>/dev/null)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kvs108 ssha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)" \
      "yes|no|yes|gone|1|600|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108" \
  "108-8f* QD25's restore as printed, RESTORE typed, on $V108's tree: restored, the copy renamed qf-wording-kept-restored-<UTC>.json (mode 600), no switch warning (both read off); the three texts the interim sentence again in k and s"
rbno108; O7Z_108="$RBNO108"; RBP108+=("$O7Z_108"); SECD108="$(secs108)"
check "$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.offpre)" <<<"$O7Z_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.qwint '$(rb_qw_say "$w")' "$QWI108" '$QF_INTERIM_SHA' "$QFS108")" <<<"$O7Z_108")|$(grep -cxF -- "      $EXRST108" <<<"$O7Z_108")|$(has "$O7Z_108" "$(rbask108 off off)")" "1|1|0|yes" \
  "108-8f** a declined rollback afterwards: nothing of Part QF's to turn off, the texts the interim sentence — nothing to restore, no restore command"
rbq108 "108-8f**'"
check "$(live)|$(sget108 "$STATE108" REDEPLOY)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(nsd107)|$(kvs108 ssha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kept108)|$(nskept107)|$(LEFT108)|$( [ -e "$SALES104/qf-wording-kept.json" ] && echo kept || echo none)" \
      "$P108||\"0\"|\"0\"|\"0\"|\"0\"|\"1\"|\"1\"|\"1\"|$QFS108|$QFS108|$QFS108|0|0|none|none" \
  "108-8-7z step 7's exit (S1): $P108 serving after D1, Part QF '0' in k and s (as printed), K, Q and W.1 '1', the texts interim; nothing kept, no trigger, no kept wording copy"

# ══ step 8 — a typed rollback not verified, the typed rollback with both off, the redeploy, the REDEPLOY capitals ══════
echo; echo "== 108-8 (step 8). 8o: a typed rollback whose record reads wrong once (.rbfail108); the quarantine's --check, a --redeploy; 8j: the typed rollback, both off; 5f: a --redeploy (S1′); 6b: the REDEPLOY capitals =="
RFB0_108="$(n103 "$(grep -c . "$SB/rbfail108.fired" 2>/dev/null)")"; RC0_108="$(rbcopy108)"
armrb108
fresh108; O8O_108="$(run108c --answer ROLLBACK --rollback)"; RBP108+=("$O8O_108")
check "$(rc108)|$(( $(n103 "$(grep -c . "$SB/rbfail108.fired" 2>/dev/null)") - RFB0_108 ))|$(LEFT108)|$(live)|$(installed108 "$B108F")|$(( $(rbcopy108) - RC0_108 ))|$(verd108 "$O8O_108")|$(has "$O8O_108" "$(qtv108 inf108.typerb)")" \
      "1|1|none|$B108|0|1|none|yes" \
  "108-8o a typed rollback whose record reads wrong once (H7, .rbfail108 armed): ROLLBACK typed, $BV108's files copied, the hook spent once, exit 1 — $B108 serving by its record, every file $V108 changes $BV108's, one rollback record with its copy time"
check "$(has "$O8O_108" "$(qtv108 inf108.stopp)$(qtr108 rb8.notver '$(live_commit)' "$B108")$(qtv108 rb8.hazard)")|$(has "$O8O_108" "$(qtv108 rb8.nfd)")|$(has "$O8O_108" "$(qtv108 rb8.pbhead)")|$(has "$O8O_108" "$(rbpf108 rb8.pbtoolline "${B108:0:7}" "${B108:0:7}'s")")|$(has "$O8O_108" "$(rbpf108 rb8.pbint)$(rbpf108 rb8.pbrb "$BV108" "$V108")")|$(grep -cxF -- "      $EXPB108" <<<"$O8O_108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$O8O_108")$(grep -cxF -- "      $EXFEESOFF108" <<<"$O8O_108")$(grep -cxF -- "      $EXRST108" <<<"$O8O_108")" \
      "yes|yes|yes|yes|yes|1|000" \
  "108-8o' its stop: 'the rollback did not verify (live=$B108)', PUTBACK_HAZARD, then pb_para rb — set_config $BV108's by sha256 on the host, no switch line (LK-RB0 read both off), the tax texts interim: nothing to restore, the repair the route that remains — and PUTBACK_CMD alone; 'Nothing further was done'; no off command and no restore anywhere in the run"
qcheck106 "108-8o q"   # its copy wrote RB_COPY_AT before the verify failed: A14 of the --redeploy below needs the quarantine's --check after it
dredeploy108 "108-8o-RD"; a13keep108 "108-8o-RD" "$DRD108" >/dev/null; r18keep108 "108-8o-RD" "$DRD108" >/dev/null

# ── 8j — a typed rollback with both off (rbx108: PASSED, the files, the keys, LK-RB1, no 125 s wait; then qcheck106) ──
# review 1, P7-3 and P7-4: before it, the 8o-RD redeploy's COPY_AT and the clock; while it runs, stage B up to the ROLLBACK
# question timed from the run's own stream (rbpret108 — a wait before the question is in a declined run too, so typed less
# declined cancels it); after it, the clock again: RB_COPY_AT is judged on the clock, never against the file it was read from
RD8J108="$(sget108 "$STATE108" COPY_AT)"; T0C8J108="$(fnow104)"; ST8J108="$R108/logs/stream-108-8j.txt"; : > "$ST8J108"; rm -f "$ST8J108.end"
rbpret108 "$ST8J108" > "$R108/logs/rbpre-108-8j.txt" 2>/dev/null & PT8J108=$!
R108_STREAM="$ST8J108" rbx108 "108-8j"; RBP108+=("$RBX108_OUT"); T1C8J108="$(fnow104)"
: > "$ST8J108.end"; wait "$PT8J108" 2>/dev/null; rm -f "$ST8J108.end"
PRE8J108="$(cat "$R108/logs/rbpre-108-8j.txt" 2>/dev/null)"; PQ8J108="${PRE8J108#* }"; PRE8J108="${PRE8J108%% *}"
SECJ108=$(( $(n103 "$(cat "$R108/rc/run-$RBX108_T.t1" 2>/dev/null)") - $(n103 "$(cat "$R108/rc/run-$RBX108_T.t0" 2>/dev/null)") ))
RCA108="$(sget108 "$RBX108_REC" RB_COPY_AT)"
check "$(has "$RBX108_OUT" "$(qtv108 inf108.okp)$(qtr108 rb8.master '$MASTER' "$MST108" '$BASELINE_VERSION' "$BV108")")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.offpost)" <<<"$RBX108_OUT")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.qwintpost '$(rb_qw_say "$w")' "$QWI108")" <<<"$RBX108_OUT")|$(has "$RBX108_OUT" "$(qtv108 inf108.okp)$(qtv108 rb8.lmrb1)")|$(has "$RBX108_OUT" "$(qtv108 inf108.okp)RB$(qtv108 inf108.dbthe)$(qtv108 rb8.rbacross)$(qtv108 inf108.dbjok)")|$(grep -cxF -- "$(qtv108 inf108.okp)$(qtr108 rb8.rbps '$BASELINE_VERSION' "$BV108" '$PS_RB' "$PSRB108")" <<<"$RBX108_OUT")" \
      "yes|1|1|yes|yes|1" \
  "108-8j after the put-back, both off: RB108 master $BV108's byte for byte; Part QF read off in every place after the rollback (a later --redeploy is not refused for them); the three tax texts interim — nothing to restore; LM-RB1 ok; RB the database across the rollback, the ledger's last row the same; RB the prompt $BV108's ($PSRB108, the script's PERSONA_RB_SIGNATURE)"
check "$(case "$RCA108" in ''|*[!0-9]*) echo "unread:$RCA108" ;; *) echo "$RCA108|$( [ "$RCA108" -ge $(( T0C8J108 - 2 )) ] && [ "$RCA108" -le $(( T1C8J108 + 2 )) ] && echo clock || echo "off:$T0C8J108-$T1C8J108")|$(case "$RD8J108" in ''|*[!0-9]*) echo "rd:unread" ;; *) [ "$RCA108" -gt "$RD8J108" ] && echo after || echo "before:$RD8J108" ;; esac)" ;; esac)|$(case "$PRE8J108" in ''|*[!0-9]*) echo "unread:$PRE8J108" ;; *) [ "$PRE8J108" -lt 125 ] && echo nowait || echo "slow:$PRE8J108" ;; esac)" \
      "$(stat -c %Y "$PD/$CM108" 2>/dev/null)|clock|after|nowait" \
  "108-8j' its record's RB_COPY_AT is $CM108's mtime (the mark, never the date fallback), on the rehearsal's clock within the typed rollback — stamp_copy's touch on the clock, a wall-clock stamp an hour or more before it (108-infra f) — and after the 8o-RD redeploy's COPY_AT (review 1, P7-4); stage B up to the ROLLBACK question — rb_pre108, where $BV108's RB107 waited — took less than 125 s, read from the run's own stream (review 1, P7-3): no RB107 wait (QD15)"
echo "  note  RH-NOTE 108-8j: the typed rollback ran ${SECJ108} s — stage B up to the question ${PRE8J108:-?} s of it, from the question to the run's end $(t1="$(cat "$R108/rc/run-$RBX108_T.t1" 2>/dev/null)"; case "$PQ8J108" in ''|*[!0-9]*) echo '?' ;; *) [ "$(n103 "$t1")" -gt 0 ] && echo $(( t1 - PQ8J108 )) || echo '?' ;; esac) s — and the declined rollback that ended step 7 ${SECD108:-?} s: recorded, never judged against 125 s (review 1, P7-3: $BV108's RB107 waited inside rb_pre107, before the question, so a typed run less a declined one cancels it)"

# ── 5f — a --redeploy after a typed rollback (S1′) ──
dredeploy108 "108-5f"; a13keep108 "108-5f" "$DRD108" >/dev/null; r18keep108 "108-5f" "$DRD108" >/dev/null
check "$(okline "$DRD108" QF-G2 "$(qtr108 qfg2108 '$BASELINE_VERSION' "$BV108")")|$(has "$DRD108" "$(qtv108 rb8.applied)")|$( [ "$(grep -lF -- "$(qtv108 rb8.applied)" "$R107"/run-*.txt 2>/dev/null | grep -c .)" -ge 1 ] && echo read107)|$(grep -cF -- "$(qtv108 neg092108)" <<<"$DRD108")|$( [ "$(grep -lF -- "$(qtv108 neg092108)" "$R107"/run-*.txt 2>/dev/null | grep -c .)" -ge 1 ] && echo read107)|$(sget108 "$STATE108" REDEPLOY)|$(live)" "yes|no|read107|0|read107|1|$P108" \
  "108-5f' the --redeploy's stage A: QF-G2 passes 092 over (since $BV108's first boot, MG-G1); no '092 already in the copy's ledger, applied by an earlier deploy' and no 'negative control (092)' — $BV108's, retired (QD5): $V108's script holds neither (108-0q), the script's static truth, and the same reading finds each in a run file of $BV108's own under $R107 (its redeploys print both; dredeploy107 asserted them); REDEPLOY 1 in the state file; $P108 serving — S1′"

# ── 6b — the REDEPLOY capitals in the owner's steps (REDEPLOY=1), and the weakened copy that reads another value ──
master106 "108-6b0"
aft108 "108-6b" PASSED $L2ON108
r18keep108 "108-6b" "$AFT108" >/dev/null
F6B_108="$(printed108 "$AFT108" '--key quote_fees_enabled --value 1')"; U6B_108="$(printed108 "$AFT108" '--key connection_quote_full_enabled --value 1')"
check "$(grep -cxF -- "$(qtr108 echo:rb8.ownhdr '$EXPECTED_VERSION' "$V108")" <<<"$AFT108")|$(grep -cxF -- "$(qtr108 echo:rb8.redep1)" <<<"$AFT108")|$(grep -cxF -- "$(qtr108 echo:rb8.redep2)" <<<"$AFT108")|$( [ "$F6B_108" = "$EXFEESON108" ] && echo fees)|$( [ "$U6B_108" = "$EXFULLON108" ] && echo full)" \
      "1|1|1|fees|full" \
  "108-6b the --after-only after the redeploy: THIS INSTALL WAS ROLLED BACK AND REDEPLOYED … STEPS 1–4 MAY ALREADY BE DONE — READ N-QF13 FIRST (STEP 0) — 'may', never 'were'; step 5's two commands as 108-8w's"
RDA108="$(qtv108 rb8.redepw)"; anc108 rb8redep "$RDA108" "${RDA108%\"1\"}\"x\""
idle104; fresh108; mutant108 c6b-redep rb8redep -- --after-only
check "$MUTRC108|$(grep -cxF -- "$(qtr108 echo:rb8.ownhdr '$EXPECTED_VERSION' "$V108")" <<<"$MUT108")|$(grep -cxF -- "$(qtr108 echo:rb8.redep1)" <<<"$MUT108")$(grep -cxF -- "$(qtr108 echo:rb8.redep2)" <<<"$MUT108")" "0|1|00" \
  "108-6b' a weakened copy reading REDEPLOY against another value: PASSED, the owner's steps printed, the capitals gone — caught"

# ══ step 9 — 8m: the wording saved, the switches off, not restored, ROLLBACK typed; the restore after the put-back ══════
echo; echo "== 108-8 (step 9). 8m: the wording saved, the switches off as printed, not restored, ROLLBACK typed; QD25's restore printed after the put-back, run as printed under $BV108; RB_NOTHING; a --redeploy =="
O9F_108="$(run_line108c "" "$F6B_108")"; R9F_108="$(rc108)"; O9U_108="$(run_line108c "" "$U6B_108")"; R9U_108="$(rc108)"
check "$R9F_108|$(has "$O9F_108" '  quote_fees_enabled = 1')|$R9U_108|$(has "$O9U_108" '  connection_quote_full_enabled = 1')|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" \
      '0|yes|0|yes|"1"|"1"|"1"|"1"' "108-8m0 step 5 as 6b printed it, in its order: both '1' in k and s"
OW9_108="$(run_line108c "YES" "cd $REPO && bash scripts/qf-wording-switch-on.sh")"; RW9_108="$(rc108)"
check "$RW9_108|$(has "$OW9_108" "$QWSAV108")|$(stat -c %a "$SALES104/qf-wording-kept.json" 2>/dev/null)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kvs108 ssha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)" \
      "0|yes|600|$QWV108|$QFS108|$QWV108|$QFS108" "108-8m1 step 6 again, YES typed: saved, a fresh kept copy (the last one was renamed by 108-8f*), the switch-on texts in k and s"
O9XF_108="$(run_line108c "" "$F8F_108")"; O9XE_108="$(run_line108c "" "$E8F_108")"
check "$(has "$O9XF_108" '  connection_quote_full_enabled = 0')|$(has "$O9XE_108" '  quote_fees_enabled = 0')|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$( [ -e "$SALES104/qf-wording-kept.json" ] && echo kept)" \
      "yes|yes|\"0\"|\"0\"|\"0\"|\"0\"|$QWV108|$QFS108|kept" "108-8m2 the switches off as 108-8f0 printed them, the wording NOT restored: the switch-on texts stay, the kept copy with them"
rbx108 "108-8m"; RBP108+=("$RBX108_OUT")
PRE9_108="$(rbbefore108 "$RBX108_OUT")"; POST9_108="$(rbafter108 "$RBX108_OUT")"
check "$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.offpre)" <<<"$PRE9_108")|$(grep -cxF -- "$QWXL108" <<<"$PRE9_108")|$(grep -cxF -- "      $EXRST108" <<<"$PRE9_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.offpost)" <<<"$POST9_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.qwcapspost '$(rb_qw_say "$w")' "$QWX108" '$BASELINE_VERSION' "$BV108")" <<<"$POST9_108")|$(grep -cxF -- "      $EXRST108" <<<"$POST9_108")" \
      "1|1|1|1|1|1" \
  "108-8m the rollback typed with the wording not restored: before the question rb_pre108's capitals and QD25's restore; after the put-back, Part QF off, THE THREE TAX TEXTS ARE NOT ALL QF-O12'S INTERIM SENTENCE AFTER THE ROLLBACK (other, other, interim) — once this run has ended, QD25's restore, its own command, alone"
RST9_108="$(printed108 "$POST9_108" 'scripts/qf-wording-restore.sh')"
KR2_108="$(ls -1 "$SALES104"/qf-wording-kept-restored-*.json 2>/dev/null | LC_ALL=C sort)"
ORS9_108="$(run_line108c "RESTORE" "$RST9_108")"
KR3_108="$(comm -13 <(printf '%s\n' "$KR2_108") <(ls -1 "$SALES104"/qf-wording-kept-restored-*.json 2>/dev/null | LC_ALL=C sort) | grep .)"
check "$( [ "$RST9_108" = "$EXRST108" ] && echo printed)|$(has "$ORS9_108" "$TWRST108$SALES104/qf-wording-kept-restored-")|$(has "$ORS9_108" "${TWVER108/\$VER/$BV108}")|$(has "$ORS9_108" "$TWSW108")|$( [ -e "$SALES104/qf-wording-kept.json" ] && echo kept || echo gone)|$(grep -c . <<<"$KR3_108")|$(stat -c %a "$KR3_108" 2>/dev/null)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kvs108 ssha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(live)" \
      "printed|yes|yes|no|gone|1|600|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108|$B108" \
  "108-8m' QD25's restore as printed after the put-back, RESTORE typed, run under $BV108 ('installed $BV108': on $BV108's tree alike): restored, the copy renamed (mode 600), the texts the interim sentence in k and s"
RS9_108="$(rbset108)"; fresh108; ON9_108="$(run108c --rollback)"
check "$(rc108)|$(verd108 "$ON9_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.rbnoth '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108")" <<<"$ON9_108")|$(has "$ON9_108" "$(qtv108 inf108.notep)$(qtr108 rb8.lkrb1nj '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108")")|$(has "$ON9_108" "$(qtv108 inf108.typerb)")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.qwintpost '$(rb_qw_say "$w")' "$QWI108")" <<<"$ON9_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.offpost)" <<<"$ON9_108")|$(rbset108)|$(live)" \
      "0|PASSED|1|yes|no|1|1|$RS9_108|$B108" \
  "108-8m\" --rollback with $BV108 serving (RB_NOTHING): nothing to roll back, LK-RB1 not judged, no question, no record; RB108 reads the texts the interim sentence — nothing to restore — and Part QF off; PASSED"
dredeploy108 "108-8m-RD"; a13keep108 "108-8m-RD" "$DRD108" >/dev/null; r18keep108 "108-8m-RD" "$DRD108" >/dev/null

# ══ step 10 — 8k: both left on through a typed rollback; 5g; the repairs as printed; 8l; 8k6 → 5.18.107, Part QF '0' ═══
echo; echo "== 108-8 (step 10). 8k: both on as printed, ROLLBACK typed anyway; 5g: the --redeploy refused while on; 8k1–8k5: the repairs as printed, the refused order first, nothing left behind; 8l: p planted; 8k6 =="
O10F_108="$(run_line108c "" "$F6B_108")"; R10F_108="$(rc108)"; O10U_108="$(run_line108c "" "$U6B_108")"; R10U_108="$(rc108)"
check "$R10F_108|$(has "$O10F_108" '  quote_fees_enabled = 1')|$R10U_108|$(has "$O10U_108" '  connection_quote_full_enabled = 1')|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" \
      '0|yes|0|yes|"1"|"1"|"1"|"1"' "108-8k0 both on as 6b printed them: '1' in k and s"
rbx108 "108-8k"; RBP108+=("$RBX108_OUT")
PRE10_108="$(rbbefore108 "$RBX108_OUT")"; POST10_108="$(rbafter108 "$RBX108_OUT")"
check "$(grep -cxF -- "$(rbcapsln108 pre on:k+s on:k+s)" <<<"$PRE10_108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$PRE10_108")|$(grep -cxF -- "$(qtv108 rb8.then)" <<<"$PRE10_108")|$(grep -cxF -- "      $EXFEESOFF108" <<<"$PRE10_108")|$(has "$RBX108_OUT" "$(rbask108 on on)")" "1|1|1|1|yes" \
  "108-8k' before the question, as 8b: both READS ON IN k+s in capitals, the off commands each alone in QD14's order; the question says on, on — ROLLBACK typed anyway"
check "$(grep -cxF -- "$(rbcapsln108 post on:k+s on:k+s)" <<<"$POST10_108")|$(grep -cxF -- "      $EXFULLREP108" <<<"$POST10_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(rbunq108 rb8.saved0)" <<<"$POST10_108")|$(grep -cxF -- "$(qtv108 rb8.then)" <<<"$POST10_108")|$(grep -cxF -- "      $EXFEESREP108" <<<"$POST10_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(rbunq108 rb8.saved1)" <<<"$POST10_108")|$(has "$POST10_108" "$(qtv108 inf108.notep)$(qtv108 rb8.rbthen)$(qtv108 rb8.thenrb)")|$(grep -cxF -- "$(qtr108 echo:rb8.deployagain)" <<<"$POST10_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.pdpost)" <<<"$POST10_108")|$(grep -cxF -- "      $EXFULLOFF108" <<<"$POST10_108")$(grep -cxF -- "      $EXFEESOFF108" <<<"$POST10_108")" \
      "1|1|1|1|1|1|yes|1|0|00" \
  "108-8k after the put-back: both READ ON IN k+s AFTER THE ROLLBACK in capitals — $BV108's set_config cannot turn them off, a redeploy refuses; the repair, $V108's own set_config from the release commit against the data folder, connection_quote_full_enabled's first, each alone with its note, the 'then' line between; then the quarantine's --check before the --redeploy; the 'deploy again' paragraph; no p/d note (k and s only)"
FR10_108="$(printed108 "$POST10_108" 'repair-connection_quote_full_enabled')"; ER10_108="$(printed108 "$POST10_108" 'repair-quote_fees_enabled')"; F10_108="$(printed108 "$PRE10_108" '--key connection_quote_full_enabled --value 0')"
check "$( [ "$FR10_108" = "$EXFULLREP108" ] && echo full)|$( [ "$ER10_108" = "$EXFEESREP108" ] && echo fees)|$( [ "$F10_108" = "$EXFULLOFF108" ] && echo off)" "full|fees|off" \
  "108-8k\" the repairs and the off command 8k printed are the script's own assignments (QF_FULL_REPAIR_CMD, QF_FEES_REPAIR_CMD, QF_FULL_OFF_CMD)"

# ── 5g — a --redeploy while both read on in k and s: NS-G1 refuses at stage A, before the question ──
D94G_108="$(data94)"; fresh108; O5G_108="$(run108c --answer DEPLOY --redeploy)"; a13keep108 "108-5g" "$O5G_108" >/dev/null
nogo108 "108-5g" "$(qtr108 rb8.nsnogo '$(ns_say "$n")' "quote_fees_enabled in k, s; connection_quote_full_enabled in k, s" '$c' NS-G1)" "$O5G_108" "$D94G_108" "$B108"
check "$(has "$O5G_108" "$(qtv108 rb8.nspd)")|$(jv108 quote_fees_enabled)|$(js108 connection_quote_full_enabled)" 'no|"1"|"1"' \
  "108-5g' NS-G1 names quote_fees_enabled in k, s and connection_quote_full_enabled in k, s — no p/d capitals (k and s only); the keys unchanged"

# ── 8k1–8k4 — the repairs as printed, under 5.18.107; 8k5 — nothing left behind by each ──
OWNT108=' is not one of the settings this tool manages.'; NYT108='Not yet: connection_quote_full_enabled is on. Switch it off first, then this. Nothing was saved.'
check "$(git -C "$REPO" show "$B108F:$P/tools/set_config.php" 2>/dev/null | grep -cF -- "$OWNT108")|$(git -C "$REPO" show "$B108F:$P/tools/set_config.php" 2>/dev/null | grep -cF -- connection_quote_full_enabled)|$(git -C "$REPO" show "$P108F:$P/tools/set_config.php" 2>/dev/null | grep -cF -- "$NYT108")" "1|0|1" \
  "108-8k1-0 the two tools' own words, counted in each from Git: $BV108's set_config's refusal of a key it does not manage (and it names connection_quote_full_enabled nowhere), $V108's order rule"
KM0_108="$(rbkmap108)"
O8K1_108="$(run_line108c "" "$F10_108")"
check "$(rc108)|$(grep -cxF -- "  \"connection_quote_full_enabled\"$OWNT108" <<<"$O8K1_108")|$(has "$O8K1_108" '  connection_quote_full_enabled = 0')|$(rbkmoved108 "$KM0_108" "$(rbkmap108)")|$( [ "$(grep -c '@k=' <<<"$KM0_108")" -ge 3 ] && echo read)" "0|1|no||read" \
  "108-8k1 QF_FULL_OFF_CMD as printed before the question, run now that $BV108's set_config is installed: '\"connection_quote_full_enabled\" is not one of the settings this tool manages', nothing saved — no LK key moved in k, s, p or d (the line's exit status is its tee's)"
LB0_108="$(rblb108)"
CTD108="$(dk104 exec -u "$OWN108" "$CT108" sh -c 'mktemp -d')"
LBC_108="$(rblb108)"
case "$CTD108" in "${TMPDIR:-/tmp}"/tmp.?*) rm -rf -- "$CTD108" ;; esac
check "$(( $(n103 "$(cut -d'|' -f1 <<<"$LBC_108")") - $(n103 "$(cut -d'|' -f1 <<<"$LB0_108")") ))|$( [ "$(cut -d'|' -f2 <<<"$LBC_108")" != "$(cut -d'|' -f2 <<<"$LB0_108")" ] && echo seen)|$( [ "$(rblb108)" = "$LB0_108" ] && echo back)|$(for x108 in 4 5 6 7; do [ -n "$(cut -d'|' -f"$x108" <<<"$LB0_108")" ] && echo r; done | grep -c .)" "1|seen|back|4" \
  "108-8k5-0 8k5's reading and its control: a folder made by mktemp -d as the book's owner through the stand-in's own exec path is seen (one more, the list moved), and after its removal the reading is as before; the live vault, the data folder's names and the ledger each read"
KM1_108="$(rbkmap108)"; LB1_108="$(rblb108)"
O8K2_108="$(run_line108c "" "$ER10_108")"; KA2_108="$(rbkmap108)"   # review 1, P7-5: the reading after it kept, so both carry 8k1's read control
check "$(grep -cxF -- "  $NYT108" <<<"$O8K2_108")|$(has "$O8K2_108" '  quote_fees_enabled = 0')|$(rbkmoved108 "$KM1_108" "$KA2_108")|$( [ "$(grep -c '@k=' <<<"$KM1_108")" -ge 3 ] && [ "$(grep -c '@k=' <<<"$KA2_108")" -ge 3 ] && echo read)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$( [ "$(rblb108)" = "$LB1_108" ] && echo nothing)" '1|no||read|"1"|"1"|nothing' \
  "108-8k2 QF_FEES_REPAIR_CMD first (the refused order): 'Not yet: connection_quote_full_enabled is on …', nothing saved — no LK key moved in k, s, p or d, both readings read (review 1, P7-5: two readings that failed alike would move nothing); k and s '1'; 8k5: no tmp folder or vault left, the live vault, the data folder's names and the ledger as before"
KM2_108="$(rbkmap108)"; LB2_108="$(rblb108)"
O8K3_108="$(run_line108c "" "$FR10_108")"
check "$(has "$O8K3_108" '  connection_quote_full_enabled = 0')|$(rbkmoved108 "$KM2_108" "$(rbkmap108)")|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$( [ "$(rblb108)" = "$LB2_108" ] && echo nothing)" \
      'yes|connection_quote_full_enabled@k connection_quote_full_enabled@s|"0"|"0"|"1"|"1"|nothing' \
  "108-8k3 QF_FULL_REPAIR_CMD as printed: '  connection_quote_full_enabled = 0' — the LK reading moves at that key alone, in k and s; 8k5: nothing left behind"
KM3_108="$(rbkmap108)"; LB3_108="$(rblb108)"
O8K4_108="$(run_line108c "" "$ER10_108")"
check "$(has "$O8K4_108" '  quote_fees_enabled = 0')|$(rbkmoved108 "$KM3_108" "$(rbkmap108)")|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$( [ "$(rblb108)" = "$LB3_108" ] && echo nothing)" \
      'yes|quote_fees_enabled@k quote_fees_enabled@s|"0"|"0"|nothing' \
  "108-8k4 QF_FEES_REPAIR_CMD as printed, now in its order: '  quote_fees_enabled = 0' — that key alone moves, in k and s; both '0'; 8k5: nothing left behind"

# ── 8l — the repair writes k and s only: p planted (a generic writer's), the rollback's capitals, a --check refusing on p ──
X8L_108="$(fxs107 p q8l '{"quote_fees_enabled":"1"}')"
check "$(sd106 "$X8L_108" 0 fixture)|$(nskept107)" "true|$( [ "$(sd106 "$X8L_108" 0 was)" = present ] && echo 2 || echo 1)" "108-8l0 the plant (a FIXTURE): quote_fees_enabled '1' in <plugin>/data/config.json (p), after both repairs, kept first — its record, and its bytes where it was there (review 1, P7-2)"
RS10_108="$(rbset108)"; fresh108; O8L_108="$(run108c --rollback)"
check "$(rc108)|$(verd108 "$O8L_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.rbnoth '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108")" <<<"$O8L_108")|$(grep -cxF -- "$(rbcapsln108 post off on:p)" <<<"$O8L_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.pdpost)" <<<"$O8L_108")|$(grep -cxF -- "      $EXFEESREP108" <<<"$O8L_108")|$(grep -cxF -- "      $EXFULLREP108" <<<"$O8L_108")$(grep -cxF -- "$(qtv108 rb8.then)" <<<"$O8L_108")|$(rbset108)" \
      "0|PASSED|1|1|1|1|00|$RS10_108" \
  "108-8l --rollback with $BV108 serving (RB_NOTHING) and p planted: quote_fees_enabled READS ON IN p AFTER THE ROLLBACK, and RB108 THE REPAIR WRITES k AND s ONLY — where a switch reads on in p or d as well, send the log file first; quote_fees_enabled's repair alone; PASSED, no record"
anc108 rb8pdpost "$(qtv108 rb8.pdpostw)" '*[+]x[+]*) note "RB108 THE REPAIR WRITES k AND s ONLY'
fresh108; mutant108 c8l-pd rb8pdpost -- --rollback
check "$(has "$MUT108" "$(qtv108 inf108.notep)$(qtv108 rb8.pdpost)")|$(grep -cxF -- "$(rbcapsln108 post off on:p)" <<<"$MUT108")|$(grep -cxF -- "      $EXFEESREP108" <<<"$MUT108")" "no|1|1" \
  "108-8l' a weakened copy whose p/d pattern matches nothing: the capitals and the repair still printed, the p/d note gone — caught"
D94L_108="$(data94)"; fresh108; O8LC_108="$(run108c --check)"; a13keep108 "108-8l-check" "$O8LC_108" >/dev/null
nogo108 "108-8l\"" "$(qtr108 rb8.nsnogo '$(ns_say "$n")' "quote_fees_enabled in p" '$c' NS-G1)" "$O8LC_108" "$D94L_108" "$B108"
check "$(has "$O8LC_108" "$(qtv108 rb8.nspd)")" "yes" \
  "108-8l\"' after both repairs a --check still refuses on p, with 3a's capitals sentence: the repair writes k and s only, and this script writes neither (design §B.13)"
check "$(sd106 "$(fxb107 p q8l)" 0 fixture)|$(nskept107)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)" 'true|0|"0"|"0"' "108-8l* p put back by the fixture, nothing kept; k and s '0'"

# ── 8k6 — RB_NOTHING reads both off; a --check reads NS-G1 ok with '0' present: the GO a redeploy needs ──
RS11_108="$(rbset108)"; fresh108; O8K6_108="$(run108c --rollback)"
check "$(rc108)|$(verd108 "$O8K6_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.rbnoth '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108")" <<<"$O8K6_108")|$(has "$O8K6_108" "$(qtv108 inf108.notep)$(qtr108 rb8.lkrb1nj '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108")")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtv108 rb8.offpost)" <<<"$O8K6_108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 rb8.qwintpost '$(rb_qw_say "$w")' "$QWI108")" <<<"$O8K6_108")|$(has "$O8K6_108" "$(qtv108 inf108.typerb)")|$(rbset108)|$(live)" \
      "0|PASSED|1|yes|1|1|no|$RS11_108|$B108" \
  "108-8k6 --rollback (RB_NOTHING) after the repairs: Part QF read off in every place after the rollback — a later --redeploy is not refused for them; LK-RB1 not judged; the texts interim; PASSED, no question, no record"
fresh108; O8K6C_108="$(run108c --check)"; a13keep108 "108-8k6-check" "$O8K6C_108" >/dev/null
check "$(checkgo108 "$O8K6C_108")|$(has "$O8K6C_108" "$(qtv108 inf108.okp)$(qtv108 inf108.nsg1)$(qtv108 inf108.nsok)")|$(has "$O8K6C_108" "$(qtv108 inf108.notep)$(qtv108 inf108.nsg1)$(qtv108 inf108.nsfnote)")" \
      "yesnono0|0|0|samekey|0|yes|yes" \
  "108-8k6' a $V108 --check with '0' present in k and s: NS-G1 ok, K's, Q's and W.1's switches reported as found — GO, nothing changed: what the --redeploy of step 11 needs"

# ── 8i — the plans note in every rb_pre108 this section read (QD30), and no drain's wait in any (QD15) ──
PLN108="$(qtv108 inf108.notep)$(qtr108 rb8.plans '$BASELINE_VERSION' "$BV108")"
check "$( [ "${#RBP108[@]}" -ge 1 ] && echo some)|$(for o108 in "${RBP108[@]}"; do grep -cxF -- "$PLN108" <<<"$o108"; done | LC_ALL=C sort -u | paste -sd, -)|$(for o108 in "${RBP108[@]}"; do grep -cF -- "$(qtv108 inf108.rb125)" <<<"$o108"; done | LC_ALL=C sort -u | paste -sd, -)" "some|1|0" \
  "108-8i every rb_pre108 of this section (${#RBP108[@]}: declined, typed and not verified) holds QD30's note once — after §QF.16 step 2, take the exact names off the new plans first, then rename the old ones back and un-archive them, never archiving alone — and none waits for a drain"

# ── the exit (design §F step 10 → step 11's entry, map-cases 9a) ──
check "$(live)|$(inst_ver)|$(installed108 "$B108F")|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(kvs108 ssha ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)|$(ledger108)|$(kept108)|$(nskept107)|$(LEFT108)|$( [ -e "$SALES104/qf-wording-kept.json" ] && echo kept || echo none)" \
      "$B108|$BV108|0|\"0\"|\"0\"|\"0\"|\"0\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108|$QFS108|mig092=1 wa_no_ai=table|0|0|none|none" \
  "108-8zz the exit (step 11's entry): $B108 ($BV108) serving, every file $V108 changes $BV108's; Part QF's two switches '0' in kyc_config.json and the store row (the repairs, as printed); K, Q and W.1 '1'; the interim tax sentences in both places; 092 in the ledger; nothing kept, no trigger armed, no kept wording copy"
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-9 — the final --redeploy and the owner's steps run as printed; the one-block rule (map-cases 108-9; design §F step 11,
# §B.17). Entry: step 10's exit (108-8k6) — 5.18.107 serving after 8k's typed rollback, Part QF '0' in kyc_config.json and
# the store row (8k's repairs, run as printed), the three tax texts QF-O12's interim sentence (8m's restore), K, Q and W.1
# '1'. The --redeploy (NS-G1 GO with '0' present; its record REDEPLOY=1), master's pass and the PASSED --after-only with the
# owner's steps; then those steps as the owner runs them, each printed command alone with its own log, through run_line108c —
# step 5's two set_config commands, step 6's wording (scripts/qf-wording-switch-on.sh, YES typed through the pty), step 7's
# --after-only — and QD14's order as printed: connection_quote_full_enabled off, quote_fees_enabled off (both from step 7's
# summary), then QD25's restore as a declined rollback prints it (RESTORE typed). scripts/part-e-readings.sh and
# scripts/dnb-ai-check.sh are never run here — they read production's uCRM and the live AI (design §B.17) — only read on
# prose lines; steps 1–4 act in uCRM and are text. Every printed command is also held against the script's own assignment of
# it, rendered with this sandbox's values (cmd9_108), so a line equal to it is the command 6a and 6d printed too. Exit (S1′):
# 5.18.108 serving after a --redeploy, K, Q and W.1 '1', Part QF '0' in the file and the store row, the texts interim,
# nothing kept, no trigger armed — the owner's steps done and undone.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-9. the final --redeploy (NS-G1 GO with '0' present), the PASSED --after-only and the owner's steps run as printed — step 5's two set_config commands, step 6's wording, step 7's --after-only — then QD14's order and the restore; the one-block rule =="
# What 108-9 and 108-10 call from the earlier parts and the chain beyond part 1's (b) and (c) lists — said here once, before
# any run. KITN108 is 108-3m's (design §B.5: the standard kit's plan and its 3m′ spelling, read from Git into a 0600 file,
# never typed); the kits' full set, KITA108, is built below from 108-6's kitpat6_108 (review 3, F78-1).
# stk108, STK108 and STK7_108 are 108-10f's (review 1, P8-1); alone108 is 108-10-0's (review 1, P8-2); wleft108 is part 5's
# (4c′, 4e), read again at 108-10f (review 4, S-1).
for f108 in dredeploy108 aft108 rbno108 rbq108 run_line108c run108c mutant108 anc108 blk108 printed108 jv108 js108 kvs108 qtr108 \
            lkao108 lkx108 kept108 LEFT108 LOGW108 installed108 sget108 fresh108 a13keep108 r18keep108 a13sum108 r18sum108 ledgerx108 \
            ancc108 q108 kv108 owner104 dk104 master106 qcheck106 idle104 nsd107 kept107 nskept107 LEFT107 ancc106 ancc107 sweep106 \
            sweep105 uo106 tl106 refused106 evo_calls lock106 q105 sqx u99_state_102 noteline stk108 alone108 wleft108; do
  declare -F "$f108" >/dev/null || { echo "refusing: 108-9 needs $f108(), which no earlier part defined"; exit 2; }
done
for v108 in QFS108 NSFM108 L2ON108 NAMES108 KITN108 SALES104 PDD104_IN IN_CONTAINER OUT108 STATE108 LKF108 R108 SNAP108 \
            FORMS108 NM108F NM107F RX108 RX107 KEEP108 AM0_108 WF0_108 BR0_108 ST0_108 WL0_108 BF0_108 RF0_108 ALONE108 EVO0_108 \
            VB108_WANT H107_HARNESS108 H104_HARNESS105 SRC108 EXP_ROLLBACK108 LX4_107 STK107 STK108 STK7_108 OUT104 OUT107 LKF107 FORMS107; do
  [ -n "${!v108:-}" ] || { echo "refusing: 108-9 needs $v108, which no earlier part set"; exit 2; }
done
# Every kit's plan name, for the searches below (review 1, P6-1's root cause here too): KITN108 holds the standard kit's
# plan and 108-3m′'s spelling of it only, so 108-9c and 108-10c search the full set 108-6's kitpat6_108 builds from the
# pin's catalogue in Git (every kit's plan, and KITN108's lines), written once to a 0600 file, never printed. Its controls:
# every catalogue kit plan is one of its lines (a set, not two line counts that happen to agree), and it is live against
# the catalogue blob itself.
declare -F kitpat6_108 kitcat6_108 >/dev/null || { echo "refusing: 108-9 needs 108-6's kitpat6_108 and kitcat6_108"; exit 2; }
KITA108="$SB/kita108.pat"; ( umask 077; kitpat6_108 > "$KITA108" ); chmod 600 "$KITA108"
check "$(kitcat6_108 | grep -cxFf "$KITA108")|$(n103 "$(git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null | grep -cFf "$KITA108")" | awk -v k="$KITS108" '{ print ($1 >= k) ? "live" : "dead:" $1 }')|$(stat -c %a "$KITA108")" "$KITS108|live|600" \
  "108-9-0k the kits' plan names for the searches below: every kit plan of the pin's catalogue ($KITS108) among them, live against the catalogue in Git, mode 600 — never printed"
# The display commands as this sandbox makes the script print them (cmd9_108 KEY): the script's own assignment — owner_cmds'
# four and QF_RESTORE_CMD, each a registered text — rendered with the values the script derives here: the book's owner and
# the data folder as it derives them (owner104, PDD104_IN: ucrm.json names no pluginDataDir, 108-pre10a), the container's
# name and the plugin's folder in it as its own defaults state them (neither given in the environment, asserted), the
# clone, the pin, the plugin, and LOGW as the script's under FAKE_TODAY (LOGW108); every other "$" the assignment's own,
# escaped. A printed line equal to it is that command, whichever run printed it.
CTR9_108="$(sed -nE 's/^CONTAINER="\$\{UCRM_CONTAINER:-([A-Za-z0-9_.-]+)\}"$/\1/p' <<<"$(qtv108 p8.ctr)")"
INC9_108="$(sed -nE 's#^IN_CONTAINER="\$\{IN_CONTAINER:-(/[^"$]*)\$PLUGIN\}"$#\1#p' <<<"$(qtv108 p8.inc)")"; INC9_108="${INC9_108:+$INC9_108$P}"
cmd9_108() {   # cmd9_108 KEY — one display variable rendered (above); unrendered: said in anchor-missing, and a marker that matches nothing
  python3 -I - "$(qtv108 "$1")" "$(owner104)" "$PDD104_IN" "$CTR9_108" "$INC9_108" "$REPO" "$P108" "$P" "$(LOGW108 @NAME@)" <<'PY' 2>/dev/null \
    || { echo "cmd9_108:$1" >> "$SB/anchor-missing"; printf '<cmd9_108 %s unrendered>' "$1"; return 1; }
import re, sys
t, owner, pdd, ctr, inc, repo, p108, plug, logw = sys.argv[1:10]
m = re.fullmatch(r' *(QF_[A-Z_]+_CMD)="(.*)"', t)
assert m and '\n' not in t, 'assignment'
for v in (owner, pdd, ctr, inc, repo, p108, plug):
    assert v and '$' not in v and '\\' not in v and '\0' not in v, 'value'
assert logw.count('@NAME@') == 1, 'logw'
b = m.group(2)
names = re.findall(r'\$\(LOGW ([A-Za-z0-9_-]+)\)', b)
assert len(names) == 1, names
b = b.replace('$(LOGW %s)' % names[0], '\0', 1)
vals = {'DB_OWNER': owner, 'PDD_IN': pdd, 'CONTAINER': ctr, 'IN_CONTAINER': inc, 'REPO': repo,
        'EXPECTED_PLUGIN_COMMIT': p108, 'PLUGIN': plug}
b = re.sub(r'(?<!\\)\$([A-Z_]+)(?![A-Za-z0-9_])', lambda x: vals[x.group(1)], b)   # an unknown variable: KeyError, refused
assert not re.search(r'(?<!\\)\$', b), 'a variable left'
b = re.sub(r'\\([$`"\\])', r'\1', b)
assert b.count('\0') == 1
sys.stdout.write(b.replace('\0', logw.replace('@NAME@', names[0])))
PY
}
qw9_108() {   # qw9_108 ksha|ssha — the three tax texts in the file (ksha) or the store row (ssha), as words: interim (QF-O12's sentence, by
              # the script's QF_INTERIM_SHA), other, or absent/norow/unread — never a value
  local r x o=""; r="$(kvs108 "$1" ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line)"
  for x in ${r//|/ }; do case "$x" in "$QFS108") o="$o,interim" ;; absent|norow|unread) o="$o,$x" ;; *) o="$o,other" ;; esac; done
  echo "${o#,}"
}
FEESONX9_108="$(cmd9_108 p8.asgfeeson)"; FULLONX9_108="$(cmd9_108 p8.asgfullon)"; FULLOFFX9_108="$(cmd9_108 p8.asgfulloff)"
FEESOFFX9_108="$(cmd9_108 p8.asgfeesoff)"; RSTX9_108="$(cmd9_108 p8.asgrst)"
check "$( [ -n "$CTR9_108" ] && dk104 exec "$CTR9_108" true && echo ctr)|$( [ -n "$INC9_108" ] && [ "$INC9_108" = "$IN_CONTAINER" ] && echo inc)|$(env | grep -cE '^(UCRM_CONTAINER|IN_CONTAINER)=')|$(case "$(owner104)" in 0:*|'') echo root ;; *:*) echo owner ;; *) echo unread ;; esac)|$(grep -cF -- "$(qtv108 p8.feeson)" <<<"$FEESONX9_108")$(grep -cF -- "$(qtv108 p8.fullon)" <<<"$FULLONX9_108")$(grep -cF -- "$(qtv108 p8.fulloff)" <<<"$FULLOFFX9_108")$(grep -cF -- "$(qtv108 p8.feesoff)" <<<"$FEESOFFX9_108")$(grep -cF -- "$(qtv108 p8.rstfrag)" <<<"$RSTX9_108")|$(printf '%s\n' "$FEESONX9_108" "$FULLONX9_108" "$FULLOFFX9_108" "$FEESOFFX9_108" "$RSTX9_108" | grep -cF -e "cd $REPO && bash scripts/" -e 'docker exec -u ')" \
      "ctr|inc|0|owner|11111|5" \
  "108-9-0 the five display commands of the owner's steps and the rollback (owner_cmds' four, QF_RESTORE_CMD) rendered from the script's own assignments: its container (the stand-in answers to it) and plugin folder as its defaults state them, neither given in the environment; the book's owner not root; each rendering holding its own key or script once"

# ── 9a — step 10's exit, read (map-cases 9a). ──
check "$(live)|$(inst_ver)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(qw9_108 ksha)|$(qw9_108 ssha)|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$( [ -e "$SALES104/qf-wording-kept.json" ] && echo kept || echo none)|$(kept108)|$(LEFT108)" \
      "$B108|$BV108|\"0\"|\"0\"|\"0\"|\"0\"|interim,interim,interim|interim,interim,interim|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|none|0|none" \
  "108-9a step 10's exit: $B108 ($BV108) serving after 8k's typed rollback; Part QF '0' in kyc_config.json and in the store row (8k's repairs, as printed); the three tax texts QF-O12's interim sentence in both (8m's restore); K, Q and W.1 '1' in both; no kept wording copy; nothing kept, no trigger armed"

# ── 9b — the final --redeploy (dredeploy108: PASSED, REDEPLOY 1, MG-G1 present, MG-CA1, NS-G1 and NS-B1 ok, R7 the same,
# LK-CA2 exact), NS-G1 GO with '0' present (9a) and K's, Q's and W.1's reported on; no negative-control line (QD5); the
# --redeploy writes no switch. A13's and R18's lines kept under the case's name. ──
dredeploy108 "108-9b"
a13keep108 "108-9b" "$DRD108" >/dev/null; r18keep108 "108-9b" "$DRD108" >/dev/null
check "$(noteline "$DRD108" NS-G1 "$(qtr108 nsfnote108 '$c' NS-G1)$(qtr108 nsfon108 '$(ns_say "$f")' "$NSFM108")")|$(grep -cF -- "$(qtv108 neg092108)" <<<"$DRD108")|$( [ "$(grep -lF -- "$(qtv108 neg092108)" "$R107"/run-*.txt 2>/dev/null | grep -c .)" -ge 1 ] && echo read107)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(nsd107)" \
      "yes|0|read107|\"0\"|\"0\"|\"0\"|\"0\"|\"1\"|\"1\"|\"1\"" \
  "108-9b'' NS-G1 GO with '0' present for both of Part QF's switches in kyc_config.json and the store row; K's, Q's and W.1's switches reported on ($NSFM108), never judged; no 'negative control (092)' line — $BV108's, retired (QD5): $V108's script holds none (108-0q), the script's static truth, and the same reading finds it in $BV108's own runs; the --redeploy wrote no switch — Part QF still '0' in both places, K, Q and W.1 '1'"

# ── 9c — master's pass, then the PASSED --after-only: the owner's steps, LK-AO reading both of Part QF's switches off — the
# REDEPLOY capitals ('MAY', never 'were') and step 0, step 5's two commands (fees, then full: Part Q's switch reads on),
# step 6 naming the wording script; no name of a plan or a product; the two reading scripts on prose lines only; the
# rollback block's 'nothing to switch off'; the put-back paragraph's QD25 restore all the same — pb_para prints it on every
# --after-only summary, the wording saved or not (review 1, P8-3). ──
master106 "108-9c0"
aft108 "108-9c" PASSED $L2ON108
AFT9C_108="$AFT108"; T9C_108="$AFTT108"; r18keep108 "108-9c" "$AFT9C_108" >/dev/null
FEESON9_108="$(printed108 "$AFT9C_108" "$(qtv108 p8.feeson)")"; FULLON9_108="$(printed108 "$AFT9C_108" "$(qtv108 p8.fullon)")"
RSTC9_108="$(printed108 "$AFT9C_108" "$(qtv108 p8.rstfrag)")"   # the put-back paragraph's restore, the wording not saved (review 1, P8-3)
check "$(has "$AFT9C_108" "  $(qtv108 p8.osh)$V108$(qtv108 p8.offoff)")|$(has "$AFT9C_108" "$(qtv108 p8.rdcap1)")$(has "$AFT9C_108" "$(qtv108 p8.rdcap2)")|$(has "$AFT9C_108" "$(qtv108 p8.step0)")|$(has "$AFT9C_108" "$(qtv108 p8.step5)")|$( [ -n "$FEESON9_108" ] && [ "$FEESON9_108" = "$FEESONX9_108" ] && echo fees)|$(has "$AFT9C_108" "$(qtv108 p8.thenq)")|$( [ -n "$FULLON9_108" ] && [ "$FULLON9_108" = "$FULLONX9_108" ] && echo full)|$(has "$AFT9C_108" "$(qtv108 p8.qwson)")|$(has "$AFT9C_108" "$(qtv108 p8.bothoff)")|$( [ -n "$RSTC9_108" ] && [ "$RSTC9_108" = "$RSTX9_108" ] && echo restore)" \
      "yes|yesyes|yes|yes|fees|yes|full|yes|yes|restore" \
  "108-9c the owner's steps after the PASSED --after-only (root docs/77 §QF.16): LK-AO reads both of Part QF's switches off; the REDEPLOY capitals — this install was rolled back and redeployed (REDEPLOY=1), steps 1–4 'MAY' be done, N-QF13 first; step 0; step 5's two commands, quote_fees_enabled's, then — Part Q's switch reading on — connection_quote_full_enabled's, each the script's own assignment as rendered here (the lines 6a printed); step 6 naming qf-wording-switch-on.sh; the rollback block: both off, nothing to switch off; the put-back paragraph QD25's restore all the same, the script's own assignment as rendered here — pb_para prints it on every --after-only summary, the wording saved or not (review 1, P8-3)"
BL9C_108="$(blk108 "$R108/run-$T9C_108.txt")"
check "$(grep -cFf "$NAMES108" <<<"$AFT9C_108")|$(grep -cFf "$KITA108" <<<"$AFT9C_108")|$( [ -s "${NAMES102:-}" ] && { grep -cFf "$NAMES102" <<<"$AFT9C_108"; :; } || echo unread)|$(kv108 "$BL9C_108" named)|$(has "$AFT9C_108" "$(qtv108 p8.pereads)")$(has "$AFT9C_108" "$(qtv108 p8.aicheck)")|$(grep -cFf "$NAMES108" "$U99/state.json")|$( [ "$(n103 "$(git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null | grep -cFf "$KITA108")")" -ge "$KITS108" ] && [ -s "$KITN108" ] && [ "$(grep -cxFf "$KITA108" "$KITN108")" = "$(grep -c . "$KITN108")" ] && echo kits)|$( [ -s "${NAMES102:-}" ] && [ "$(n103 "$(grep -cFf "$NAMES102" "$U99/base.json")")" -ge 1 ] && echo products)" \
      "0|0|0|0|yesyes|1|kits|products" \
  "108-9c' no name in the owner's steps (each step points to root docs/77 §QF.16): none of the archived plans' names, none of the kits' plan names (KITA108: every kit plan of the pin's catalogue and KITN108's lines, never printed — review 3, F6-2), none of the stand-in uCRM's product and plan names — each reading's control finding its names where they are (the stand-in's state, the pin's catalogue in Git, the stand-in's base); scripts/part-e-readings.sh and scripts/dnb-ai-check.sh named on prose lines only, never on a command line (QD24)"

# ── 9d — step 5 as printed: quote_fees_enabled's command, then connection_quote_full_enabled's, each alone, each with its own
# log in the run folder (the printed LOGW), as the book's owner through the installed set_config (5.18.108's). ──
lnew9_108() { ls -1t "$OUT108"/"$1"-*.log 2>/dev/null | head -1; }   # lnew9_108 NAME — the newest log a printed command of that name tee'd into the run folder
NFE0_108="$(ls -1 "$OUT108"/seton-quote_fees_enabled-*.log 2>/dev/null | grep -c .)"; NFU0_108="$(ls -1 "$OUT108"/seton-connection_quote_full_enabled-*.log 2>/dev/null | grep -c .)"
OFE9_108="$(run_line108c "" "$FEESON9_108")"; RFE9_108="$(rc108)"
SFE9_108="$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)"
OFU9_108="$(run_line108c "" "$FULLON9_108")"; RFU9_108="$(rc108)"
check "$RFE9_108|$(has "$OFE9_108" "$(qtv108 p8.feeson1)")|$SFE9_108|$RFU9_108|$(has "$OFU9_108" "$(qtv108 p8.fullon1)")|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(nsd107)" \
      '0|yes|"1"|"1"|"0"|"0"|0|yes|"1"|"1"|"1"|"1"|"1"|"1"|"1"' \
  "108-9d step 5 as printed, each command alone with its own log: quote_fees_enabled's first — '  quote_fees_enabled = 1' (the line the step says it prints), exit 0, '1' in kyc_config.json and the store row, connection_quote_full_enabled still '0' in both — then connection_quote_full_enabled's — '  connection_quote_full_enabled = 1', both '1' in both places; K, Q and W.1 untouched"
check "$(( $(ls -1 "$OUT108"/seton-quote_fees_enabled-*.log 2>/dev/null | grep -c .) - NFE0_108 ))|$(( $(ls -1 "$OUT108"/seton-connection_quote_full_enabled-*.log 2>/dev/null | grep -c .) - NFU0_108 ))|$(stat -c %a "$(lnew9_108 seton-quote_fees_enabled)" 2>/dev/null)|$(stat -c %a "$(lnew9_108 seton-connection_quote_full_enabled)" 2>/dev/null)|$(grep -cF -- "$(qtv108 p8.feeson1)" "$(lnew9_108 seton-quote_fees_enabled)" 2>/dev/null)$(grep -cF -- "$(qtv108 p8.fullon1)" "$(lnew9_108 seton-connection_quote_full_enabled)" 2>/dev/null)" \
      "1|1|600|600|11" \
  "108-9d' each wrote its own log in the run folder (the printed LOGW), mode 600, holding the line it printed"

# ── 9e — step 6: scripts/qf-wording-switch-on.sh as the owner runs it — its own command, alone, YES typed through the pty, its
# log in the sales log folder (DNB_SALES_LOG_DIR, run_line108c's) — never with the header's git pull (M8 §3.3). The tool's
# lines are its own, each counted in it (the reading's control); the two texts it saves read from its PHP (QW_SAVE), by
# sha256 prefix only. ──
KQ9_108="$SALES104/qf-wording-kept.json"; QWS9_108='== saved: the assistant uses the two texts from its next reply =='
QWT9_108="$(python3 -I - "$REPO/scripts/qf-wording.php" <<'PY' 2>/dev/null
import hashlib, re, sys
s = open(sys.argv[1], encoding='utf-8').read()
o = []
for k in ('ai_fact_kit_taxes', 'ai_fact_prices'):
    m = re.findall(r"^\s*'%s'\s*=>\s*\"([^\"\\]*)\",?\s*$" % k, s, re.M)
    o.append(hashlib.sha256(m[0].encode('utf-8')).hexdigest()[:12] if len(m) == 1 else 'unread')
print('|'.join(o))
PY
)"
NQW0_108="$(ls -1 "$SALES104"/qf-wording-switch-on-*.log 2>/dev/null | grep -c .)"
check "$(for f108 in scripts/qf-wording-switch-on.sh scripts/qf-wording.php; do git -C "$H108_ROOT" show "HEAD:$f108" 2>/dev/null | cmp -s - "$REPO/$f108" && echo same; done | paste -sd, -)|$(grep -cF -- "$QWS9_108" "$REPO/scripts/qf-wording-switch-on.sh")|$(grep -cF -- 'bash scripts/qf-wording-switch-on.sh' "$REPO/scripts/qf-wording-switch-on.sh")|$(case "$QWT9_108" in *unread*|'') echo unread ;; *) echo read ;; esac)|$( [ -e "$KQ9_108" ] && echo kept || echo none)|$(inst_ver)|$(qw9_108 ksha)" \
      "same,same|1|1|read|none|$V108|interim,interim,interim" \
  "108-9e-0 before step 6: the clone's qf-wording-switch-on.sh and qf-wording.php the committed ones; its command as its own header gives it, the script 9c's step 6 names; its two texts read from its PHP (sha256 prefixes only); no kept copy yet; $V108 installed; the three tax texts interim"
OQW9_108="$(run_line108c "YES" "cd $REPO && bash scripts/qf-wording-switch-on.sh")"; RQW9_108="$(rc108)"
KQS9_108="$(python3 -I - "$KQ9_108" <<'PY' 2>/dev/null
import hashlib, json, sys
v = json.load(open(sys.argv[1], encoding='utf-8'))['values']
print(','.join('absent' if v.get(k) is None else hashlib.sha256(str(v[k]).encode('utf-8')).hexdigest()[:12]
               for k in ('ai_fact_kit_taxes', 'ai_fact_prices', 'connection_quote_tax_line')))
PY
)"
check "$RQW9_108|$(has "$OQW9_108" "$QWS9_108")|$(stat -c %a "$KQ9_108" 2>/dev/null)|$KQS9_108|$(kvs108 ksha ai_fact_kit_taxes ai_fact_prices)|$(kvs108 ssha ai_fact_kit_taxes ai_fact_prices)|$(kvs108 ksha connection_quote_tax_line)|$(kvs108 ssha connection_quote_tax_line)|$(( $(ls -1 "$SALES104"/qf-wording-switch-on-*.log 2>/dev/null | grep -c .) - NQW0_108 ))|$(jv108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)" \
      "0|yes|600|$QFS108,$QFS108,$QFS108|$QWT9_108|$QWT9_108|$QFS108|$QFS108|1|\"1\"|\"1\"" \
  "108-9e step 6 as the owner runs it, YES typed: saved, exit 0; its kept copy mode 600, holding the three texts in force just before — each QF-O12's interim sentence by its sha256 prefix, never shown; ai_fact_kit_taxes and ai_fact_prices now the tool's two switch-on texts, connection_quote_tax_line unchanged, in kyc_config.json and the store row alike; its own log in the sales log folder; both switches still on"

# ── 9f — step 7: master's pass, then the --after-only — PASSED with both switches on and the wording saved: LK-AO names the
# switch-on and the wording as changes since the --redeploy (QD12), the owner's steps read on/on, AC-CA2 ok with both on
# (QD22), R16 ok (PERSONA with K, Q and Part QF on); the summary's rollback block prints both off commands, the prose line
# between, and the put-back paragraph QD25's restore. ──
master106 "108-9f0"
aft108 "108-9f" PASSED $L2ON108
AFT9F_108="$AFT108"; T9F_108="$AFTT108"; r18keep108 "108-9f" "$AFT9F_108" >/dev/null
FULLOFF9_108="$(printed108 "$AFT9F_108" "$(qtv108 p8.fulloff)")"; FEESOFF9_108="$(printed108 "$AFT9F_108" "$(qtv108 p8.feesoff)")"
RSTP9_108="$(printed108 "$AFT9F_108" "$(qtv108 p8.rstfrag)")"; BL9F_108="$(blk108 "$R108/run-$T9F_108.txt")"
check "$(lkao108 "$AFT9F_108")|$(has "$AFT9F_108" "  $(qtv108 p8.osh)$(qtv108 p8.ondone)")|$(has "$AFT9F_108" "$(qtv108 p8.noagain)")|$(printed108 "$AFT9F_108" "$(qtv108 p8.feeson)" | grep -c .)$(printed108 "$AFT9F_108" "$(qtv108 p8.fullon)" | grep -c .)|$(has "$AFT9F_108" "$(qtv108 inf108.okp)$(qtv108 p8.acca2)$BV108's")|$(has "$AFT9F_108" "$(qtv108 inf108.okp)$(qtv108 p8.r16)$BV108's prompt")" \
      "$(lkx108 ai_fact_kit_taxes ai_fact_prices connection_quote_full_enabled quote_fees_enabled)|yes|yes|00|yes|yes" \
  "108-9f step 7, the checks: $V108's --after-only PASSED with both switches on and the wording saved — LK-AO names exactly the switch-on and the wording as changed since the --redeploy, each in the file and the store row; the owner's steps read on/on (the switch-on is done), no step printed again; AC-CA2 ok with both live switches on (QD22); R16 ok — the installed assistant's prompts $BV108's with K, Q and Part QF on (PERSONA)"
check "$(has "$AFT9F_108" "$(qtr108 p8.rbon '$rbq1' on '$rbq2' on)")|$( [ -n "$FULLOFF9_108" ] && [ "$FULLOFF9_108" = "$FULLOFFX9_108" ] && echo full)|$(has "$AFT9F_108" "$(qtr108 echo:p8.thenfees)")|$( [ -n "$FEESOFF9_108" ] && [ "$FEESOFF9_108" = "$FEESOFFX9_108" ] && echo fees)|$( [ -n "$RSTP9_108" ] && [ "$RSTP9_108" = "$RSTX9_108" ] && echo restore)|$(kv108 "$BL9F_108" mixed)|$(kv108 "$BL9F_108" adjacent)" \
      "yes|full|yes|fees|restore|0|0" \
  "108-9f' the summary's rollback block reads both on by the run's latest reading of the keys and prints connection_quote_full_enabled's off command, the prose line, then quote_fees_enabled's — each the script's own assignment as rendered here; the put-back paragraph prints QD25's restore, as every --after-only summary does (9c's too, the wording not saved: pb_para reads no rb_pre108 in that mode — review 1, P8-3; the wording's state is read by 9g'' against 9g5); one block each: no line holding two commands, none beside another"
# 9h's control on the control needs both switches on, which 9g ends: its run is made here and read at 9h — the prose line
# between the summary's two off commands taken out of a copy of the script (its anchor the script's own line, registered,
# once), an --after-only of the copy on this state after master's pass, its output kept apart (mutants/), the copy removed.
anc108 p8w9h "$(qtv108 p8.thenfees)" ': rh108-9h-the-prose-line-taken-out'
master106 "108-9h-ctl"
idle104; fresh108; mutant108 9h-noprose p8w9h -- --after-only
MUT9H_108="${MUT108:-}"; MUTT9H_108="${MUTT108:-none}"

# ── 9g — QD14's order, as printed by step 7's summary: connection_quote_full_enabled off, then quote_fees_enabled off, each
# alone with its own log; then a rollback answered no (nothing changed: rbq108 at once, before anything else runs), whose
# rb_pre108 prints QD25's restore alone — run as printed, RESTORE typed; then a rollback answered no again reads the texts
# interim. ──
OFO9_108="$(run_line108c "" "$FULLOFF9_108")"; RFO9_108="$(rc108)"
SFO9_108="$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)"
OFF9_108="$(run_line108c "" "$FEESOFF9_108")"; RFF9_108="$(rc108)"
check "$RFO9_108|$(has "$OFO9_108" "$(qtv108 p8.fulloff0)")|$SFO9_108|$RFF9_108|$(has "$OFF9_108" "$(qtv108 p8.feesoff0)")|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(nsd107)|$(qw9_108 ksha)" \
      '0|yes|"0"|"0"|"1"|"1"|0|yes|"0"|"0"|"0"|"0"|"1"|"1"|"1"|other,other,interim' \
  "108-9g QD14's order as step 7's summary printed it, each command alone with its own log: connection_quote_full_enabled off first — '  connection_quote_full_enabled = 0', '0' in the file and the store row, quote_fees_enabled still '1' — then quote_fees_enabled — '  quote_fees_enabled = 0', both '0' in both places; K, Q and W.1 '1'; the wording still saved"
rbno108
rbq108 "108-9g'"
RST9_108="$(printed108 "$RBNO108" "$(qtv108 p8.rstfrag)")"; QWO9_108="$(printf "$(qtv108 p8.qwsay)" other other interim)"
check "$(has "$RBNO108" "$(qtv108 inf108.notep)$(qtv108 p8.rboff)")|$(printed108 "$RBNO108" "$(qtv108 p8.fulloff)" | grep -c .)$(printed108 "$RBNO108" "$(qtv108 p8.feesoff)" | grep -c .)|$(has "$RBNO108" "$(qtv108 inf108.notep)$(qtv108 p8.rbqw)$QWO9_108)")|$( [ -n "$RST9_108" ] && [ "$RST9_108" = "$RSTX9_108" ] && [ "$RST9_108" = "$RSTP9_108" ] && echo restore)" \
      "yes|00|yes|restore" \
  "108-9g'' the rollback answered no: rb_pre108 reads both switches off (nothing of Part QF's to turn off, no off command printed) and, in capitals, the three tax texts not all QF-O12's interim sentence ($QWO9_108), then QD25's restore alone — the command 9f's put-back paragraph printed, the script's own assignment as rendered here"
QRS9_108='== restored. The copy is renamed '; QRC9_108='THE TWO PART QF SWITCHES DO NOT BOTH READ OFF'   # the restore's own lines, each counted in it
NRS0_108="$(ls -1 "$SALES104"/qf-wording-kept-restored-*.json 2>/dev/null | grep -c .)"; NRL0_108="$(ls -1 "$OUT108"/qf-wording-restore-*.log 2>/dev/null | grep -c .)"
ORS9_108="$(run_line108c "RESTORE" "$RST9_108")"
RSN9_108="$(ls -1t "$SALES104"/qf-wording-kept-restored-*.json 2>/dev/null | head -1)"
check "$(has "$ORS9_108" "$QRS9_108")$(grep -cF -- "$QRS9_108" "$REPO/scripts/qf-wording-restore.sh")|$(has "$ORS9_108" "$QRC9_108")$(grep -cF -- "$QRC9_108" "$REPO/scripts/qf-wording-restore.sh")|$(qw9_108 ksha)|$(qw9_108 ssha)|$( [ -e "$KQ9_108" ] && echo kept || echo none)|$(( $(ls -1 "$SALES104"/qf-wording-kept-restored-*.json 2>/dev/null | grep -c .) - NRS0_108 ))|$(stat -c %a "$RSN9_108" 2>/dev/null)|$(( $(ls -1 "$OUT108"/qf-wording-restore-*.log 2>/dev/null | grep -c .) - NRL0_108 ))|$(jv108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)" \
      "yes1|no1|interim,interim,interim|interim,interim,interim|none|1|600|1|\"0\"|\"0\"" \
  "108-9g''' QD25's restore as the rollback printed it, alone, RESTORE typed: restored — no capitals, both switches reading off — the three tax texts QF-O12's interim sentence again in the file and the store row; the kept copy renamed qf-wording-kept-restored-<UTC>.json, mode 600, none left under the name a later switch-on refuses over; its log in the run folder (the printed LOGW)"
rbno108
rbq108 "108-9g4"
check "$(has "$RBNO108" "$(qtv108 inf108.notep)$(qtv108 p8.rbint)$(printf "$(qtv108 p8.qwsay)" interim interim interim)$(qtr108 p8.rbint2 '$QF_INTERIM_SHA' "$QFS108")")|$(printed108 "$RBNO108" "$(qtv108 p8.rstfrag)" | grep -c .)|$(has "$RBNO108" "$(qtv108 inf108.notep)$(qtv108 p8.rboff)")" \
      "yes|0|yes" \
  "108-9g5 a rollback answered no again: rb_pre108 reads the three tax texts QF-O12's interim sentence as the workers read them (its sha256 prefix $QFS108) — nothing to restore, no restore printed — and Part QF off"

# ── 9h — the one-block rule (map-cases 9h; design §B.8; QD24) over every run's output this release's runners kept, with the
# reader's own control (a line holding two commands and a command line naming a reading script, in a file of this case's
# own, removed) and the control on the control made after 9f. ──
BL9_108="$(blk108 "$R108"/run-*.txt)"; BLM9_108="$(blk108 "$R108/mutants/run-$MUTT9H_108.txt")"
BCD9_108="$(mktemp -d "$R108/blk9ctl.XXXXXX")"
printf '  a prose line\n      %s\n  a prose line\n      %s; %s\n' "$(qtv108 p8.pereads)" "$EXP_ROLLBACK108" "$RSTX9_108" > "$BCD9_108/run-ctl.txt"
BLC9_108="$(blk108 "$BCD9_108/run-ctl.txt")"; rm -rf "${BCD9_108:?}"
check "$(kv108 "$BL9_108" mixed)|$(kv108 "$BL9_108" adjacent)|$(kv108 "$BL9_108" named)|$( [ "$(n103 "$(kv108 "$BL9_108" cmds)")" -gt 0 ] && echo read)|$(kv108 "$BLC9_108" mixed)$(kv108 "$BLC9_108" named)$(kv108 "$BLC9_108" adjacent)" \
      "0|0|0|read|110" \
  "108-9h the one-block rule over every run's output ($(kv108 "$BL9_108" files) files, $(kv108 "$BL9_108" cmds) command lines — $(kv108 "$BL9_108" kinds)): no line holding two commands of the eight kinds, no two command lines without a prose line between, neither reading script on a command line (QD24: plain text only); the reader's own control — a line holding a rollback and the restore, a command line naming scripts/part-e-readings.sh — read as one of each"
check "$(kv108 "$BLM9_108" mixed)|$( [ "$(n103 "$(kv108 "$BLM9_108" adjacent)")" -ge 1 ] && echo caught)|$(has "$MUT9H_108" "$(qtr108 echo:p8.thenfees)")|$( [ -n "$FULLOFF9_108" ] && [ "$(printed108 "$MUT9H_108" "$(qtv108 p8.fulloff)")" = "$FULLOFF9_108" ] && [ "$(printed108 "$MUT9H_108" "$(qtv108 p8.feesoff)")" = "$FEESOFF9_108" ] && echo both)|$(kv108 "$BL9F_108" adjacent)|$(find "$REPO/scripts" -maxdepth 1 -name '.9h-noprose.sh' 2>/dev/null | grep -c .)" \
      "0|caught|no|both|0|0" \
  "108-9h' the control on the control: with the prose line between the summary's two off commands taken out of a copy, an --after-only of the copy with both switches on (made after 9f) prints the two commands with nothing between them — the rule reads adjacent ($(kv108 "$BLM9_108" adjacent)) where the unweakened run on the same state read 0; the copy removed"

# ── 9z — master's pass, the PASSED --after-only (off/off, the REDEPLOY capitals again), and the exit state, S1′. ──
master106 "108-9z0"
aft108 "108-9z" PASSED $L2ON108
AFT9Z_108="$AFT108"; r18keep108 "108-9z" "$AFT9Z_108" >/dev/null
check "$(has "$AFT9Z_108" "  $(qtv108 p8.osh)$V108$(qtv108 p8.offoff)")|$(has "$AFT9Z_108" "$(qtv108 p8.rdcap1)")$(has "$AFT9Z_108" "$(qtv108 p8.rdcap2)")|$(live)|$(installed108 "$P108F")|$(sget108 "$STATE108" REDEPLOY)|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(qw9_108 ksha)|$(qw9_108 ssha)|$( [ -e "$KQ9_108" ] && echo kept || echo none)|$(kept108)|$(LEFT108)" \
      "yes|yesyes|$P108|0|1|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"0\"|\"0\"|\"0\"|\"0\"|interim,interim,interim|interim,interim,interim|none|0|none" \
  "108-9zz the PASSED --after-only read both of Part QF's switches off again and printed the REDEPLOY capitals again (review 1, P8-4); the exit (S1′): $P108 ($V108) serving after the --redeploy, every file as the pin has it, its record REDEPLOY 1; K, Q and W.1 '1' in kyc_config.json and the store row; Part QF '0' in both; the three tax texts QF-O12's interim sentence in both; no kept wording copy; nothing kept, no trigger armed — the owner's steps done and undone"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-10 — what the rehearsal left behind, over 104's to 108's records alike (map-cases 108-10; design §B.10, §B.11; M8
# §1.2, §2.8). 5.18.107's 107-10 is cut with its rehearsal (108-cut), so what it judged — over 104's to 107's records — is
# judged here again, with 108's beside them, by this file's own lines: 107's four lists re-read from its rehearsal and 104's
# three from 5.18.104's, each its own definition, sourced unchanged. Every file this section plants is a CONTROL of a
# reading (zz108ctl, zz-control, key-control, tmp.rh108ctl…, .zz108ctl10.sh, and the two trigger files of LEFT108's
# control), said so where it is planted, removed at once and asserted gone in 108-10f. The control file holds one of 108's
# own numbers (from FORMS108, never newly made) and one of the archived plans' RH108SECRET- names (NAMES108) — never a real
# name: the kits' plan names (KITN108) are proved live against the pin's catalogue in Git instead (design §B.5). QL's
# sheets (0600) may carry plan names by design: counted, never printed.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-10. what the rehearsal left behind, over 104's to 108's records alike: run alone, A13's and R18's lines, the sweeps, the fixtures' leftovers, the chain's failure files, the end state, the static readings =="
# 108-10-0 — run alone (design §B.10; build notes: a check, not a note): no other rehearsal and no release-suite process as
# 108's sections began (108-infra's ALONE108) nor now, by the same reading (alone108, part 2); its control this rehearsal's
# own process found by that reading's own pattern in the same pgrep (own=, ≥1 — review 1, P8-2: 108-pre7's PGC108 was another
# pattern, so a reading that matched nothing could still read 0). Then A13's and R18's kept lines, summarised: none met locks=dropped (a
# FAIL of the case it stopped, never re-run), and each reading read some.
ALONE10_108="$(alone108)"
printf '108-10 %s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$ALONE10_108" > "$R108/alone/108-10"
check "$(kv108 "$ALONE108" other)|$(kv108 "$ALONE10_108" other)|$( [ "$(n103 "$(kv108 "$ALONE10_108" own)")" -ge 1 ] && echo read)" "0|0|read" \
  "108-10-0 run alone (design §B.10): no other rehearsal or release-suite process as $V108's sections began nor now ($ALONE10_108: a launcher, an ancestor of this run, said, never judged); the reading's control: this rehearsal's own process found by the same pattern in the same pgrep (review 1, P8-2)"
A13S_108="$(for w108 in held stopped partial dropped none; do printf '%s:%s ' "$w108" "$(grep -lx "reading=$w108" "$R108/a13"/* 2>/dev/null | grep -c .)"; done | sed 's/ $//')"
R18S_108="$(for w108 in held bad dropped none; do printf '%s:%s ' "$w108" "$(grep -lx "reading=$w108" "$R108/r18"/* 2>/dev/null | grep -c .)"; done | sed 's/ $//')"
check "$(a13sum108)|$(r18sum108)|$( [ "$(grep -lx 'reading=held' "$R108/a13"/* 2>/dev/null | grep -c .)" -ge 1 ] && echo held)|$( [ "$(grep -lx 'reading=held' "$R108/r18"/* 2>/dev/null | grep -c .)" -ge 1 ] && echo held)" "0|0|held|held" \
  "108-10-0' A13's and R18's lines, kept for reading (design §B.10): of $(ls -1 "$R108/a13" 2>/dev/null | grep -c .) A13 readings ($A13S_108) and $(ls -1 "$R108/r18" 2>/dev/null | grep -c .) R18 readings ($R18S_108), none met locks=dropped; each reading held somewhere"
# 108-10a — Evolution (107-10a's reading, carried, 108's runs beside): no run of 5.18.108's, 5.18.107's, 5.18.106's or
# 5.18.105's script called it, every run summed; the cron stand-in ran its worker during none of them; every request since
# 105 began on the stand-in's own base paths; outside every run, since 106-pre, no fewer calls than the sends the stand-in
# refused for J1's numbers (106-6), and since 105 began no fewer than 105's drives counted
EVP108="${EVO_URL:-}"; EVP108="/${EVP108#http://*/}"
EVQ108="${EVF106:-}"; EVQ108="/${EVQ108#http://*/}"
EVA108=$(( $(evo_calls) - EVO0_106 )); EVA5_108=$(( EVO0_106 - EVO0_105 )); RFJ108=$(( $(refused106) - $(n103 "${RF4_106:-}") ))
EVN108="$(cat "$R108"/evo/run-*.n "$R107"/evo/run-*.n "$R106"/evo/run-*.n "$R105"/evo/run-*.n 2>/dev/null | awk '{s += $1} $2 == "cron" {c++} END {printf "%d|%d\n", s, c}')"
check "$EVN108|$(tail -n +"$(( EVO0_105 + 1 ))" "$SB/evo/requests.log" 2>/dev/null | grep -cvE "^(GET|POST) ($EVP108|$EVQ108)/")|$( [ -n "${RF4_106:-}" ] && [ "$RFJ108" -ge 15 ] && [ "$EVA108" -ge "$RFJ108" ] && echo ge)|$( [ -n "${EVODRV105:-}" ] && [ "$EVA5_108" -ge "$(n103 "${EVODRV105:-}")" ] && echo ge)|$( [ "$(ls "$R108"/evo/run-*.n 2>/dev/null | grep -c .)" -gt 0 ] && echo read)" \
      "0|0|0|ge|ge|read" \
  "108-10a Evolution: no run of $V108's script, $V107's, $V106's or $V105's called it ($(ls "$R108"/evo/run-*.n "$R107"/evo/run-*.n "$R106"/evo/run-*.n "$R105"/evo/run-*.n 2>/dev/null | wc -l | tr -d ' ') runs read, every one summed, $(ls "$R108"/evo/run-*.n 2>/dev/null | wc -l | tr -d ' ') of them $V108's); the cron stand-in ran its worker during none of them; every request on the stand-in's own base paths; outside every run, calls at least the sends refused for J1's numbers ($RFJ108) and 105's drives' own; $(( $(evo_calls) - EVO0_108 )) since 108-pre, master's cycles among them"
# 108-10b — uCRM (107-10b's reading, carried, 108's runs beside): every run's request record GETs only, no token copy left at the
# next call — 108's, 107's, 106's, 105's and 104's; nothing of any of them left in /tmp. Then each GO --check and each PASSED
# deploy or --redeploy of 5.18.108's asked service-plans?limit=500 as often as a 5.18.107 run of the same kind did (map-cases
# 10b: SA and SA-CA1 add no request — 108-pre11e proved it for the --check against SA taken out): the counts read by
# rh108q.py planreq108 from each run's own record, run by run; 108's among 107's, both read. The CONTROL a planted POST and
# a planted token copy, each found, removed.
SCN10_108="$R108/scan10"; mkdir -p "$SCN10_108"; chmod 700 "$SCN10_108"
spq108() {   # spq108 RDIR VERSION — "check:<n,…> deploy:<n,…>": the service-plans requests (planreq108's n=) of each GO --check, and of each
             # PASSED deploy or --redeploy, of VERSION's script among RDIR's run terminals; each distinct count once
  local f t n c="" d=""
  for f in "$1"/run-*.txt; do
    [ -f "$f" ] || continue; t="${f##*/run-}"; t="${t%.txt}"
    if grep -qxF -- "  $2$(qtv108 inf108.checkgo)" "$f"; then n="$(kv108 "$(q108 planreq108 "$1/ucrm/run-$t.req" 2>/dev/null)" n)"; c="$c ${n:-unread}"
    elif grep -qxF -- "  $2 ($MW_DEP108$(qtv108 inf108.passed)" "$f"; then n="$(kv108 "$(q108 planreq108 "$1/ucrm/run-$t.req" 2>/dev/null)" n)"; d="$d ${n:-unread}"; fi
  done
  printf 'check:%s deploy:%s\n' "$(tr ' ' '\n' <<<"$c" | grep . | sort -u | paste -sd, -)" "$(tr ' ' '\n' <<<"$d" | grep . | sort -u | paste -sd, -)"
}
sub108() {   # sub108 KIND A B — sub when A's counts of KIND are among B's (both read), else what was read
  local a b; a="$(sed -nE "s/^(.* )?$1:([^ ]*).*$/\2/p" <<<"$2")"; b="$(sed -nE "s/^(.* )?$1:([^ ]*).*$/\2/p" <<<"$3")"
  [ -n "$a" ] && [ -n "$b" ] || { echo "empty:${a:--}/${b:--}"; return 0; }
  if [ -z "$(comm -23 <(tr ',' '\n' <<<"$a" | sort -u) <(tr ',' '\n' <<<"$b" | sort -u))" ]; then echo sub; else echo "not:$a/$b"; fi
}
SPQ8_108="$(spq108 "$R108" "$V108")"; SPQ7_108="$(spq108 "$R107" "$V107")"
UO10_108="$(uo106 "$R108"/ucrm/run-*.req "$R107"/ucrm/run-*.req "$R106"/ucrm/run-*.req "$R105"/ucrm/run-*.req "$R104"/ucrm/run-*.req)"
TK10_108="$(tl106 "$R108"/tok/run-*.tok "$R107"/tok/run-*.tok "$R106"/tok/run-*.tok "$R105"/tok/run-*.tok "$R104"/tok/run-*.tok)"
printf 'GET /organizations app-key\nPOST /clients app-key\n' > "$SCN10_108/zz-control.req"; printf '0 x\n1 remote\n1 y\n' > "$SCN10_108/zz-control.tok"
check "$UO10_108|$TK10_108|$(ls -d /tmp/dnb-$V108-* /tmp/dnb-$V107-* /tmp/dnb-$V106-* /tmp/dnb-$V105-* /tmp/dnb-$V104-* /tmp/dnb-report-* 2>/dev/null | wc -l | tr -d ' ')|$(for d108 in "$R108" "$R107" "$R106" "$R105" "$R104"; do ls "$d108"/ucrm/run-*.req 2>/dev/null | grep -c . | awk '{printf "%s", ($1 > 0) ? "r" : "-"}'; done)|$(uo106 "$SCN10_108/zz-control.req")$(tl106 "$SCN10_108/zz-control.tok")|$(sub108 check "$SPQ8_108" "$SPQ7_108")|$(sub108 deploy "$SPQ8_108" "$SPQ7_108")" \
      "0|0|0|rrrrr|11|sub|sub" \
  "108-10b uCRM asked GETs only in every run of $V108, $V107, $V106, $V105 and $V104; no token copy left; nothing of any of them in /tmp; each GO --check and each PASSED deploy of $V108's asked service-plans as often as a $V107 run of the same kind ($V108: $SPQ8_108; $V107: $SPQ7_108) — SA and SA-CA1 add no request; controls: a planted POST and a planted token copy left, each found"
rm -f "$SCN10_108/zz-control.req" "$SCN10_108/zz-control.tok"
# 108-10c — the records. 107's four lists, re-read from 5.18.107's rehearsal after its 107-10 heading (cut with it) — each its
# one definition, a continued line joined, asserted, sourced unchanged; 104's three from 5.18.104's rehearsal the same way
# (107-10c''s reading); 106's and 105's in the shell (sweep106, sweep105). 108's own: every terminal, mutant terminal, sheet,
# log (the printed commands' logs — seton-*, setoff-*, repair-*, qf-wording-restore-* — among them), stream, state and
# rollback record, row digest and case file (their backups, and the keep entries reset108 moved aside — copies of the data,
# by design — aside), the held actions' output, the request records, the boots' and the hook's output files, A13's and R18's
# kept lines; the wording scripts' logs in the sales log folder (design §B.11: no list covers them); the kept JSONs apart
# (tax-wording-kept.json, qf-wording-kept*.json: the sandbox's own values, 0600). Scanned: every record but the sheets with
# the chain's names and every RH1xxSECRET- mark (NM108F), every number of the chain's ranges and 108's in its four forms and
# last nine digits (FORMS108), the archived plans' names (NAMES108) and the kits' plan names (KITA108, every kit plan and
# KITN108's lines) — none; the sheets of every release with the chain's names (NM107F) and the numbers (FORMS108) — none — and
# NAMES108 and KITA108 COUNTED, never printed (design §B.5); the kept JSONs with 108's range, RH108SECRET-, NAMES108 and
# KITA108 — none (map-cases 10c). KITC108 controls KITN108 and KITA108 alike (review 3, F6-1). A
# CONTROL file holding one of each planted through every list and found by its scans; removed.
L107F_108="$(mktemp)"
python3 -I - "$H107_HARNESS108" "$L107F_108" <<'PY' || echo "rh108:lists107" >> "$SB/anchor-missing"
import sys
src, dst = sys.argv[1], sys.argv[2]
lines = open(src, encoding='utf-8').read().split('\n')
head = 'echo; echo "== 107-10. what the rehearsal left behind, over 104\'s, 105\'s, 106\'s and 107\'s records alike: the sweeps, the fixtures\' leftovers, the chain\'s failure files =="'
at = [i for i, l in enumerate(lines) if l == head]
assert len(at) == 1, len(at)
out = []
for name in ('sweep107', 'sweepx107', 'sweepall107', 'sweepx106_107'):
    k = [i for i, l in enumerate(lines) if l.startswith(name + '() { ')]
    assert len(k) == 1 and k[0] > at[0], (name, k)
    d = [lines[k[0]]]
    while d[-1].endswith('\\'):
        d.append(lines[k[0] + len(d)])
    body = '\n'.join(d)
    assert len(d) <= 2 and body.endswith('; }') and body.count('() {') == 1, name
    assert ('$R107' in body or '$R106' in body) if name != 'sweepall107' else ('sweep107;' in body and 'sweepx107;' in body), name
    out.append(body)
open(dst, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
PY
# shellcheck disable=SC1090
. "$L107F_108"; rm -f "$L107F_108"
L104F_108="$(mktemp)"
python3 -I - "$H104_HARNESS105" "$L104F_108" <<'PY' || echo "rh108:lists104" >> "$SB/anchor-missing"
import sys
src, dst = sys.argv[1], sys.argv[2]
lines = open(src, encoding='utf-8').read().split('\n')
at = [i for i, l in enumerate(lines) if l == 'echo; echo "== 104-10. what the rehearsal left behind, and what it never reached =="']
assert len(at) == 1, len(at)
out = []
for name in ('sweep_files104', 'sheets104', 'reqs104'):
    k = [i for i, l in enumerate(lines) if l.startswith(name + '() { ')]
    assert len(k) == 1 and k[0] > at[0], (name, k)
    l = lines[k[0]]
    assert l.endswith('; }') and l.count('() {') == 1 and '$R104' in l, name
    out.append(l)
open(dst, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
PY
# shellcheck disable=SC1090
. "$L104F_108"; rm -f "$L104F_108"
sweep108() { { ls "$R108"/run-*.txt "$R108"/mutants/*.txt "$R108"/sheets/* "$R108"/logs/*.log "$R108"/logs/stream-*.txt "$OUT108"/state-* "$OUT108"/rollback-state-* "$OUT108"/cih-rows-* "$OUT108"/*.log "$OUT108"/cash-*.txt; \
               find "$R108/case" -type f ! -path '*/backup-*/*' ! -path '*/kept-superseded/*' 2>/dev/null; } 2>/dev/null | grep -v '/lk-key' | sort -u; }
sweepx108() { ls -1 "$R108"/logs/act-*.txt "$R108"/logs/*.json "$R108"/ucrm/run-*.req "$R108"/ucrm/run-*.lim "$R108"/boot/*.out "$R108"/a13/* "$R108"/r18/* "$R108"/alone/* 2>/dev/null; }
sweepall108() { { sweep108; sweepx108; } | sort -u; }
sweep104_108() { { sweep_files104; sheets104; ls -1 "$OUT104"/cash-*.txt 2>/dev/null; reqs104; } | sort -u; }
wlogs108() { ls -1 "$SALES104"/tax-wording-now-*.log "$SALES104"/qf-wording-switch-on-*.log "$SALES104"/qf-wording-restore-*.log 2>/dev/null; }
keptj108() { ls -1 "$SALES104"/tax-wording-kept*.json "$SALES104"/qf-wording-kept*.json 2>/dev/null | sort -u; }
allrec108() { { sweepall108; sweepall107; sweep106; sweepx106_107; sweep105; sweep104_108; wlogs108; } 2>/dev/null | sort -u; }
SHRX108='/sheets/[^/]+$|/cash-[^/]*\.txt$'   # a sheet, by its path: in a sheets folder, or a cash sheet in a run or case folder
recs108() { allrec108 | grep -vE "$SHRX108"; }
shts108() { allrec108 | grep -E "$SHRX108"; }
nhit108() { xargs -r grep -lF -f "$1" 2>/dev/null | wc -l | tr -d ' '; }   # nhit108 PATFILE — of the files named on stdin, how many PATFILE's lines find
NHR108="$(recs108 | nhit108 "$NM108F")"; FHR108="$(recs108 | nhit108 "$FORMS108")"; N8R108="$(recs108 | nhit108 "$NAMES108")"; KTR108="$(recs108 | nhit108 "$KITA108")"
NHS108="$(shts108 | nhit108 "$NM107F")"; FHS108="$(shts108 | nhit108 "$FORMS108")"; N8S108="$(shts108 | nhit108 "$NAMES108")"; KTS108="$(shts108 | nhit108 "$KITA108")"
KJ108="$(keptj108 | xargs -r grep -lE "$RX108" 2>/dev/null | wc -l | tr -d ' ')$(keptj108 | xargs -r grep -lF 'RH108SECRET-' 2>/dev/null | wc -l | tr -d ' ')$(keptj108 | nhit108 "$NAMES108")$(keptj108 | nhit108 "$KITA108")"
SM108="$(ls -1 "$R108"/sheets/* "$OUT108"/cash-*.txt 2>/dev/null | xargs -r stat -c %a | sort -u | paste -sd, -)"; KM108="$(keptj108 | xargs -r stat -c %a | sort -u | paste -sd, -)"
LR108="$(for l108 in sweep108 sweepx108 sweep107 sweepx107 sweep106 sweepx106_107 sweep105 sweep_files104 sheets104 reqs104 wlogs108 keptj108; do "$l108" 2>/dev/null | grep -c . | awk '{printf "%s", ($1 > 0) ? "y" : "n"}'; done)"
NRC108="$(recs108 | grep -c .)"; NSC108="$(shts108 | grep -c .)"; NKJ108="$(keptj108 | grep -c .)"
printf 'RH107SECRET-control RH108SECRET-control %s %s\n' "$(head -n1 "$NAMES108")" "$(grep -m1 -F '7001080' "$FORMS108")" > "$SCN10_108/control.txt"; chmod 600 "$SCN10_108/control.txt"
mkdir -p "$R104/sheets" "$R104/ucrm"
CR108=("$R108/run-zz108ctl.txt" "$R108/boot/zz108ctl.out" "$R107/run-zz108ctl.txt" "$R106/run-zz108ctl.txt" "$R105/run-zz108ctl.txt" "$R104/run-zz108ctl.txt" "$R104/ucrm/run-zz108ctl.req" "$SALES104/qf-wording-restore-zz108ctl.log")
CS108=("$R108/sheets/cash-zz108ctl.txt" "$R104/sheets/cash-zz108ctl.txt"); CK108=("$SALES104/qf-wording-kept-zz108ctl.json")
for f108 in "${CR108[@]}" "${CS108[@]}" "${CK108[@]}"; do cp "$SCN10_108/control.txt" "$f108"; done
CTL108="$(recs108 | grep -F 'zz108ctl' | grep -c .)$(recs108 | grep -F 'zz108ctl' | nhit108 "$NM108F")$(recs108 | grep -F 'zz108ctl' | nhit108 "$FORMS108")$(recs108 | grep -F 'zz108ctl' | nhit108 "$NAMES108") $(shts108 | grep -F 'zz108ctl' | grep -c .)$(shts108 | grep -F 'zz108ctl' | nhit108 "$NM107F")$(shts108 | grep -F 'zz108ctl' | nhit108 "$FORMS108") $(keptj108 | grep -F 'zz108ctl' | grep -c .)$(keptj108 | grep -F 'zz108ctl' | xargs -r grep -lE "$RX108" 2>/dev/null | wc -l | tr -d ' ')$(keptj108 | grep -F 'zz108ctl' | xargs -r grep -lF 'RH108SECRET-' 2>/dev/null | wc -l | tr -d ' ')$(keptj108 | grep -F 'zz108ctl' | nhit108 "$NAMES108")"
rm -f "${CR108[@]}" "${CS108[@]}" "${CK108[@]}"
KITC108="$( [ -s "$KITN108" ] && [ "$(stat -c %a "$KITN108")" = 600 ] && ! grep -qx '' "$KITN108" && [ "$(n103 "$(git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null | grep -cFf "$KITN108")")" -ge 1 ] \
  && [ -s "$KITA108" ] && [ "$(stat -c %a "$KITA108")" = 600 ] && ! grep -qx '' "$KITA108" && [ "$(kitcat6_108 | grep -cxFf "$KITA108")" = "$KITS108" ] \
  && [ "$(n103 "$(git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null | grep -cFf "$KITA108")")" -ge "$KITS108" ] && [ "$(grep -cxFf "$KITA108" "$KITN108")" = "$(grep -c . "$KITN108")" ] && echo kitn)|$( [ "$(stat -c %a "$NAMES108" 2>/dev/null)" = 600 ] && ! grep -qx '' "$NAMES108" && [ "$(n103 "$(grep -cFf "$NAMES108" "$U99/base.json")")" -ge 1 ] && echo names)"
check "$NHR108|$FHR108|$N8R108|$KTR108|$NHS108|$FHS108|$KJ108|$SM108|$KM108|$LR108|$CTL108|$KITC108" \
      "0|0|0|0|0|0|0000|600|600|yyyyyyyyyyyy|8888 222 1111|kitn|names" \
  "108-10c no planted name (the chain's names, RH104/106/107/108SECRET-), no fixture number (the chain's ranges and $V108's, each in its four forms and its last nine digits), none of the archived plans' names and none of the kits' plan names in any record of $V108's, $V107's, $V106's, $V105's or $V104's but the sheets ($NRC108 files: terminals, logs — the printed commands' and the wording scripts' among them — state and rollback records, row digests, case files, held actions, request records, boot outputs, A13's and R18's lines); the sheets ($NSC108, each of $V108's mode 600) none of the chain's names and no number — of them $N8S108 hold an archived plan's name and $KTS108 a kit's plan name, QL's by design (counted, never printed); the kept JSONs ($NKJ108, mode 600) none of 108's range, its mark or a plan name; every list read some; the control found through each; KITN108 (0600) live against the pin's catalogue and NAMES108 (0600) against the stand-in's base"
# 108-10d — the LK key files 5.18.107 and 5.18.108 wrote (the run folders' and the case folders'), each mode 0600 and read; no
# key's value in any record of 108's, 107's, 106's, 105's or 104's, the wording logs and the kept JSONs among them; the
# CONTROL a copy of the keys, found
KL10_108="$( { [ -e "$LKF107" ] && echo "$LKF107"; find "$R107/case" -type f -name "lk-key-$V107" 2>/dev/null; [ -e "$LKF108" ] && echo "$LKF108"; find "$R108/case" -type f -name "lk-key-$V108" 2>/dev/null; } | sort -u)"
: > "$SCN10_108/key.pat"; chmod 600 "$SCN10_108/key.pat"; SK10_108=""
for f108 in $KL10_108; do SK10_108="$SK10_108 $(q105 secret "$f108" "$SCN10_108/key1.pat" | tr ' ' '/')"; [ -f "$SCN10_108/key1.pat" ] && cat "$SCN10_108/key1.pat" >> "$SCN10_108/key.pat"; rm -f "$SCN10_108/key1.pat"; done
SK10_108="${SK10_108# }"
KH10_108="$( { allrec108; keptj108; } 2>/dev/null | sort -u | xargs -r grep -lF -f "$SCN10_108/key.pat" 2>/dev/null | wc -l | tr -d ' ')"
cp "$SCN10_108/key.pat" "$SCN10_108/key-control.txt"
check "$(grep -c "/lk-key-$V107\$" <<<"$KL10_108" | awk '{print ($1 >= 1) ? "k107" : "none"}')|$(grep -c "/lk-key-$V108\$" <<<"$KL10_108" | awk '{print ($1 >= 1) ? "k108" : "none"}')|$(tr ' ' '\n' <<<"$SK10_108" | grep -vcx 'mode=600/key=read')|$KH10_108|$(grep -lF -f "$SCN10_108/key.pat" "$SCN10_108/key-control.txt" 2>/dev/null | wc -l | tr -d ' ')" "k107|k108|0|0|1" \
  "108-10d every LK key file $V107 and $V108 wrote ($(grep -c . <<<"$KL10_108") file(s), $(sort -u "$SCN10_108/key.pat" | grep -c .) key value(s)) mode 0600 and read; no key's value in any record of 108's, 107's, 106's, 105's or 104's; the control found"
rm -f "$SCN10_108/key.pat" "$SCN10_108/key-control.txt"
# 108-10e — the stand-in's /tmp (map-cases 10e; 8k5; cih_done): no sa-plans.json left (SA's rows, in the run's own folder, which
# cih_done removes) and no folder of the repair's mktemp — uid 1000's tmp.*, holding a vault.json or the plugin's tree — in
# /tmp or the stand-in exec's TMPDIR; the CONTROL such a folder made, holding both, found (2), removed
T10E_108="${TMPDIR:-/tmp}"
tmpl108() { { find /tmp "$T10E_108" -maxdepth 2 -name sa-plans.json 2>/dev/null
              find /tmp "$T10E_108" -mindepth 1 -maxdepth 1 -type d -name 'tmp.*' -user 1000 2>/dev/null | while IFS= read -r d108; do { [ -e "$d108/vault.json" ] || [ -e "$d108/$P" ]; } && echo "$d108"; done; } | sort -u | grep -c .; }
TL0_108="$(tmpl108)"
TCD108="$(mktemp -d /tmp/tmp.rh108ctlXXXXXX)"; chown 1000:1000 "$TCD108"; : > "$TCD108/vault.json"; : > "$TCD108/sa-plans.json"
TL1_108="$(tmpl108)"; rm -rf "${TCD108:?}"
check "$TL0_108|$TL1_108|$(tmpl108)" "0|2|0" \
  "108-10e no sa-plans.json and no folder of the repair's mktemp (uid 1000's tmp.*, with a vault copy or the plugin's tree) left in the stand-in's /tmp ($T10E_108 its exec's TMPDIR); the control — such a folder, holding both — found, removed"
# 108-10e' — the numbers and marks in the plugin's data folders and the records (107-10e's reading, carried, 108's beside): 107's
# numbers and its RH107SECRET- marker in no file but the book — the marker once in kyc_config.json, 107-pre5's settings text,
# kept by design (108-pre2) — the marker in the book's live store row (the control); 108's numbers in no file but the book;
# each range's reading found live in its own pattern file (FORMS107, FORMS108: the book's freed pages are no control after
# 108's writes). 108's RH108SECRET- names are uCRM's (the archived plans), which the plugin may cache from uCRM by design: not
# judged in the data folders (the records above judge them).
sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
ND7_108="$( { grep -rlaE --exclude='plugin.sqlite3*' "$RX107" "$DATA" "$PD/data" "$RECS"; grep -rlaF --exclude='plugin.sqlite3*' 'RH107SECRET-' "$DATA" "$PD/data" "$RECS" | grep -vxF "$DATA/kyc_config.json"; } 2>/dev/null | sort -u)"
ND8_108="$(grep -rlaE --exclude='plugin.sqlite3*' "$RX108" "$DATA" "$PD/data" "$RECS" 2>/dev/null | sort -u)"
check "$(grep -c . <<<"$ND7_108")|$(grep -caF 'RH107SECRET-' "$DATA/kyc_config.json" 2>/dev/null)|$(grep -caE "$RX107" "$DATA/kyc_config.json" 2>/dev/null)|$( [ "$(n103 "$(grep -cE "$RX107" "$FORMS107" 2>/dev/null)")" -ge 1 ] && echo forms107)|$( [ "$(n103 "$(grep -caF 'RH107SECRET-' "$DATA/plugin.sqlite3" 2>/dev/null)")" -ge 1 ] && echo marker)|$(grep -c . <<<"$ND8_108")|$(grep -caE "$RX108" "$DATA/kyc_config.json" 2>/dev/null)|$( [ "$(n103 "$(grep -cE "$RX108" "$FORMS108" 2>/dev/null)")" -ge 1 ] && echo forms108)" \
      "0|1|0|forms107|marker|0|0|forms108" \
  "108-10e' $V107's numbers and its RH107SECRET- marker in no file of the plugin's data folders or the records but the book — the marker once in kyc_config.json, the settings text kept by design, with none of 107's numbers ($(grep -c . <<<"$ND7_108") other file(s)$( [ -n "$ND7_108" ] && printf ': %s' "$(xargs -r -n1 basename <<<"$ND7_108" | paste -sd, -)")); the marker in the book's store row (the control); $V108's numbers ($PR108<NN>) in no file of them but the book ($(grep -c . <<<"$ND8_108") file(s)$( [ -n "$ND8_108" ] && printf ': %s' "$(xargs -r -n1 basename <<<"$ND8_108" | paste -sd, -)")); each range's reading found live in its own pattern file"
# 108-10f — the fixtures' leftovers, each asserted gone: every trigger of the chain's, 107's and 108's (LEFT108, which holds
# every one LEFT107 does — its CONTROL a trigger of each planted (no run between, none can fire), both read, removed); the
# clone's index lock (its CONTROL one planted, read, removed — review 4, S-5); the weakened copies — every
# $REPO/scripts/.NAME.sh but the quarantine's .qpin.sh, by name (wleft108; review 4, S-1: every typed run's checkout writes
# both scripts back, so a copy made before 108-9b's --redeploy is older than either), and every one newer than this
# release's script or 5.18.107's (107-10f was cut; each reading's CONTROL one planted, counted, removed); the keep folders
# empty (108's seed keep, its file keep STK108
# and step 6's STK7_108 — review 1, P8-1 — 107's, its state-file keep and 107-3's NS keep) and nothing kept (kept108 0);
# every control this section planted gone; NA-CA1's sentinel row gone; 071's
# ledger checksum as 107-4 read it; migration.log's mode as 108-pre's snapshot; H2 never refused; no planted [master] line of
# 107-7's or 108-7's left in plugin.log; neither range nor touch flag in the rehearsal's own environment; 107's two docker
# hooks never fired under 108 (design §B.6); the stand-in uCRM's state and base 108-pre's (the archived plans), no kit plan
# name in either (design §B.5). The cases whose keep entries reset108 moved aside are listed.
snapsha108() { local i; i="$(grep -nxF -- "$1" "$SNAP108/paths" 2>/dev/null | head -1 | cut -d: -f1)"; if [ -n "$i" ]; then sed -n "${i}p" "$SNAP108/shas"; else echo unread; fi; }   # snapsha108 PATH — the sha256 108-pre's snapshot recorded for PATH (snap108's own record), or unread
WC0_10_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)"; WD0_10_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY107" 2>/dev/null | grep -c .)"
cp "$DEPLOY108" "$REPO/scripts/.zz108ctl10.sh"; touch "$REPO/scripts/.zz108ctl10.sh"
WC1_10_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)"; WD1_10_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY107" 2>/dev/null | grep -c .)"
rm -f "$REPO/scripts/.zz108ctl10.sh"
WL10_108="$(wleft108)"   # review 4, S-1: the copies by name (part 5's reading, N:1) — the -newer counts above cannot see a copy made before 108-9b's --redeploy, whose checkout wrote both scripts back
LK0_10_108="$(lock106)"; : > "$REPO/.git/index.lock"; LK1_10_108="$(lock106):$(LEFT108)"; LK2_10_108="$(unlock106)"   # review 4, S-5: the clone's index lock as lock106 and LEFT108 (through LEFT107) read it — its control one planted, read, removed at once
: > "$SB/.plant092touch107"; : > "$SB/.sc108touch"
LS7_108="$(LEFT107)"; LS8_108="$(LEFT108)"
rm -f "$SB/.plant092touch107" "$SB/.sc108touch"
SUP108="$(for x108 in ${LS7_108//,/ }; do case ",$LS8_108," in *",$x108,"*) ;; *) echo "lost:$x108" ;; esac; done | paste -sd, -)"
check "$LS7_108|$LS8_108|${SUP108:-holds}|$(LEFT107)|$(LEFT108)|$LK0_10_108:$LK1_10_108:$LK2_10_108|$WL10_108|$WC0_10_108:$WC1_10_108:$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)|$WD0_10_108:$WD1_10_108:$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY107" 2>/dev/null | grep -c .)|$(kept108)|$(stk108)|$(ls -A "$STK7_108" 2>/dev/null | grep -c .)|$(kept107)|$(ls -A "$STK107" 2>/dev/null | grep -c .)|$(nskept107)|$(ls "${CR108[@]}" "${CS108[@]}" "${CK108[@]}" 2>/dev/null | grep -c .)|$(ls -d /tmp/tmp.rh108ctl* 2>/dev/null | grep -c .)" \
      ".plant092touch107|.plant092touch107,.sc108touch|holds|none|none|absent:present:index.lock:absent|0:1|0:1:0|0:1:0|0|0|0|0|0|0|0|0" \
  "108-10f the fixtures' leftovers gone: LEFT108 holds every trigger LEFT107 does (the control: one of 107's and one of 108's planted, both read, removed); no trigger of the chain's, 107's or 108's armed — .redirect108, .rbfail108, .dhfail108, .sc108touch, .noboot107 and .alter092touch107 among them — no index lock (lock106 and LEFT108 through LEFT107 — the control: one planted, read present by both, removed by unlock106; review 4, S-5); no weakened copy left — by name, every scripts/.NAME.sh but the quarantine's .qpin.sh (wleft108, its planted control counted once; review 4, S-1: 108-9b's --redeploy checkout wrote both scripts back, so a copy steps 7–10 left would be older than either), and none newer than either script (the control planted, counted against both, removed); nothing kept in any keep folder (108's three — the seed's, STK108, STK7_108 — and 107's three); every control this section planted gone"
KS10_108="$(find "$R108/case" -mindepth 2 -maxdepth 2 -type d -name kept-superseded 2>/dev/null | sed -E 's#^.*/case/([^/]+)/kept-superseded$#\1#' | sort | paste -sd, -)"
check "$(kv108 "$(ledgerx108)" sentinel)|$(kv108 "$(ledgerx108)" cks071)|$(stat -c %a "$DATA/migration.log")|$(grep -c . "$SB/plant092touch107.refused" 2>/dev/null)|$(n103 "$(grep -c 'RH107SECRET- a thrown error' "$PD/data/plugin.log" 2>/dev/null)")|$(n103 "$(grep -c 'RH108SECRET-' "$PD/data/plugin.log" 2>/dev/null)")|$(env | grep -cE '^(RH108_RANGE|RH107_RANGE|RH106_TOUCH)=')|$(( $(n103 "$(grep -c . "$SB/boot107.fired" 2>/dev/null)") - BF0_108 )):$(( $(n103 "$(grep -c . "$SB/rbfail107.fired" 2>/dev/null)") - RF0_108 ))|$(u99_state_102)|$( [ "$(sha256sum < "$U99/state.json" 2>/dev/null | cut -c1-64)" = "$(snapsha108 "$U99/state.json")" ] && echo state108)|$( [ "$(sha256sum < "$U99/base.json" 2>/dev/null | cut -c1-64)" = "$(snapsha108 "$U99/base.json")" ] && echo base108)|$(cat "$U99/state.json" "$U99/base.json" 2>/dev/null | grep -cFf "$KITN108")" \
      "0|$(kv107 "$LX4_107" cks071)|$(stat -c %a "$SNAP108/$(sha256sum <<<"$DATA/migration.log" | cut -c1-16)" 2>/dev/null)|0|0|0|0|0:0|base|state108|base108|0" \
  "108-10f' NA-CA1's sentinel row gone; 071's checksum as 107-4 read it (ledger071 undone); migration.log's mode as 108-pre's snapshot; H2 never refused a backward clock; no planted [master] line of 107-7's or 108-7's left in plugin.log; neither range nor touch flag in the rehearsal's own environment; 107's .boot107 and .rbfail107 never fired under $V108 (design §B.6); the stand-in uCRM's state its base and both 108-pre's (the archived plans, by sha256), no kit plan name in either (design §B.5)"
echo "  note  RH-NOTE 108-10f: the keep entries a case left were moved aside by reset108 (the snapshot superseded them, said there) for ${KS10_108:-no case} — copies of the data, by design outside the sweeps; a case that states it puts back its own plant must not be among them (build notes, part 2)"
rm -rf "${SCN10_108:?}"
# 108-10g — the stand-in web server's log (107-10g's reading, carried): no new Fatal or Parse error since 107-infra f's relaunch
# (WF0X_107), which 108-infra f carried; the log grew since 108's sections began; every boot output of 107's and 108's says
# booted (H10's seed answers, $R108/boot/sc108touch.out, are not a boot's output)
WF1X_108="$(grep -cE 'Fatal error|Parse error' "$SB/web.log" 2>/dev/null)"
BO10_108="$(for f108 in "$R107"/boot/*.out "$R108"/boot/boot108-*.out; do [ -s "$f108" ] || continue; grep -qvxE 'booted|' "$f108" && echo "${f108##*/}"; done | paste -sd, -)"
check "$(( $(n103 "$WF1X_108") - $(n103 "$WF0X_107") ))|$( [ "$(grep -c . "$SB/web.log")" -gt "$(n103 "$WL0_108")" ] && echo grew)|${BO10_108:-all-booted}|$( [ "$(ls "$R107"/boot/*.out "$R108"/boot/boot108-*.out 2>/dev/null | grep -c .)" -ge 1 ] && echo read)" "0|grew|all-booted|read" \
  "108-10g the stand-in's log: no new Fatal or Parse error since its relaunch on the clock (it grew since $V108's sections began: every request was logged); every boot output of 107's and 108's ($(ls "$R107"/boot/*.out "$R108"/boot/boot108-*.out 2>/dev/null | grep -c .)) says booted"
# 108-10h' — 106's sections' failure files (106-10g/h, judged by 107-10h, which is cut): from 106's baselines (AM0_106, WF0_106,
# BR0_106) to 107's (AM0_107, WF0_107, BR0_107), and the control of the controls over every anchor 106's copies set (ancc106)
AMS6_108=$(( AM0_107 - $(n103 "${AM0_106:-}") )); WFS6_108=$(( WF0_107 - $(n103 "${WF0_106:-}") )); AC6_108="$(ancc106)"
check "$( [ -n "${AM0_106:-}" ] && [ -n "${WF0_106:-}" ] && echo set || echo unset)|$AMS6_108|$(( $(n103 "$(grep -c '^run106-' "$SB/bad-runs" 2>/dev/null)") - $(n103 "${BR0_106:-}") ))|$WFS6_108|$( [ "$AMS6_108" -gt 0 ] && tail -n +$(( $(n103 "${AM0_106:-}") + 1 )) "$SB/anchor-missing" 2>/dev/null | head -n "$AMS6_108" | paste -sd, -)|$(cut -d'|' -f1,3 <<<"$AC6_108")" \
      "set|0|0|0||0|-" \
  "108-10h' $V106's sections (106-10g and 106-10h, judged by 107-10h, cut with 107-10): every asserted edit and anchor found, no run of 106's runners given an unknown option, no bounded wait timed out; every anchor 106's copies set ($(cut -d'|' -f2 <<<"$AC6_108")) still its script's own text, once"
# 108-10h — 107's sections' failure files (107-10i, cut): from 107-infra's baselines to 108-infra's, and ancc107
AMS7_108=$(( AM0_108 - AM0_107 )); WFS7_108=$(( WF0_108 - WF0_107 )); AC7_108="$(ancc107)"
check "$AMS7_108|$(( $(n103 "$(grep -c '^run107-' "$SB/bad-runs" 2>/dev/null)") - BR0_107 ))|$WFS7_108|$( [ "$AMS7_108" -gt 0 ] && tail -n +$(( AM0_107 + 1 )) "$SB/anchor-missing" 2>/dev/null | head -n "$AMS7_108" | paste -sd, -)|$(cut -d'|' -f1,3 <<<"$AC7_108")" "0|0|0||0|-" \
  "108-10h $V107's sections (107-10i, cut with 107-10, judged here): every asserted edit, anchor and plant found, no run of 107's runners given an unknown option, no bounded wait timed out; every anchor 107's copies set ($(cut -d'|' -f2 <<<"$AC7_108")) still its script's own text, once, its replacement different"
# 108-10i — 108's own: anchor-missing, wait104.fail and bad-runs against 108-infra's baselines; ancc108 over every anchor 108's
# copies set
AM1_108="$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")"; WF1_108="$(n103 "$(grep -c . "$R104/wait104.fail" 2>/dev/null)")"
BR1_108="$(n103 "$(grep -c '^run108-' "$SB/bad-runs" 2>/dev/null)")"; AC108="$(ancc108)"
check "$(( AM1_108 - AM0_108 ))|$(( BR1_108 - BR0_108 ))|$(( WF1_108 - WF0_108 ))|$(tail -n +$(( AM0_108 + 1 )) "$SB/anchor-missing" 2>/dev/null | paste -sd, -)|$(cut -d'|' -f1,3 <<<"$AC108")" "0|0|0||0|-" \
  "108-10i $V108's own sections: every asserted edit, anchor, plant, registered text and rendering found, no run of 108's runners given an unknown option, no bounded wait timed out; every anchor its weakened copies set ($(cut -d'|' -f2 <<<"$AC108")) still the script's own text, found in it once, its replacement different"
# 108-10j — the end state: 108-9 left 5.18.108 serving after its --redeploy, every file 5.18.108 changes as the pin has it, K, Q
# and W.1 '1', Part QF '0' in the file and the store row, the three tax texts interim; this checkout's status exactly as the
# rehearsal found it (107-infra's reading and 108-infra's alike); the chain's own failures reported
check "$(live)|$(installed108 "$P108F")|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(qw9_108 ksha)|$(qw9_108 ssha)|$(git -C "$R" status --porcelain 2>/dev/null | sha256sum | cut -c1-16)|$( [ "$ST0_108" = "$ST0_107" ] && echo found107)" \
      "$P108|0|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"0\"|\"0\"|\"0\"|\"0\"|interim,interim,interim|interim,interim,interim|$ST0_108|found107" \
  "108-10j the end state: $P108 ($(inst_ver)) serving, every file $V108 changes as the pin has it, K, Q and W.1 '1', Part QF '0' and the three tax texts interim in kyc_config.json and the store row; this checkout's status exactly as the rehearsal found it"
echo "  note  RH-NOTE 108-10j: FAIL_PRE108=$FAIL_PRE108 — the earlier rehearsals' chain failed $FAIL_PRE108 check(s) before $V108's own sections (108-cut); reported here and in the last line, never absorbed into $V108's own ($(( FAILN - FAIL_PRE108 )) failed since). Their attribution is the chain's (known limit 10: the development branches 98-0, 99-0 and 100-0 look for are absent; wip/rehearsal-5.18.108/dev/chain1-failures.md for the development chain); any other is a finding of the run that met it, never re-run (design §B.10)"
# 108-10k — static (map-cases 10k; design §B.8): the release script as rehearsed, unchanged since 108-infra copied it, read by
# this rehearsal's reader exactly as 108-0s read it — no switch-tool verb, set_config only inside display text but Q-CA6's
# throwaway refusal, no wording script run, the seven display variables in the script's order, each printed only (part 1's
# VB108_WANT, measured on the release script); no state or rollback record of 5.18.108's holds MG_G1=, MG_CA2_SEEN= or BD_A=
# (QD5, QD15: their writers retired — each registered at count 0), while 5.18.107's records hold them (the reading's
# control) and 108's hold QF_COPY_UNIX=; the header's sentence on the new log lines present.
SF10_108="$( { ls -1 "$OUT108"/state-"$V108".env* "$OUT108"/rollback-state-*.env; find "$R108/case" -type f \( -name "state-$V108.env*" -o -name 'rollback-state-*.env' \); } 2>/dev/null | sort -u)"
SF7_10_108="$( { ls -1 "$OUT107"/state-"$V107".env* "$OUT107"/rollback-state-*.env; find "$R107/case" -type f \( -name "state-$V107.env*" -o -name 'rollback-state-*.env' \); } 2>/dev/null | sort -u)"
check "$(q108 verbs108 "$DEPLOY108" 2>/dev/null)|$(cmp -s "$SRC108" "$DEPLOY108" && echo unchanged)|$( [ "$(grep -c . <<<"$SF10_108")" -ge 1 ] && echo read)|$(xargs -r grep -lE '^(MG_G1|MG_CA2_SEEN|BD_A)=' <<<"$SF10_108" 2>/dev/null | grep -c .)|$( [ "$(xargs -r grep -l '^QF_COPY_UNIX=' <<<"$SF10_108" 2>/dev/null | grep -c .)" -ge 1 ] && echo copy)|$( [ "$(xargs -r grep -lE '^(MG_G1|BD_A)=' <<<"$SF7_10_108" 2>/dev/null | grep -c .)" -ge 1 ] && echo found107)|$(for k108 in p8.wmg1 p8.wbda p8.wmgca2; do printf '%s' "$(grep -cF -- "$(qtv108 "$k108")" "$DEPLOY108")"; done):$(for k108 in p8.wmg1 p8.wbda p8.wmgca2; do [ "$(n103 "$(grep -cF -- "$(qtv108 "$k108")" "$DEPLOY107")")" -ge 1 ] && printf y || printf n; done)|$(grep -cF -- "$(qtv108 p8.hdrsent)" "$DEPLOY108")" \
      "$VB108_WANT|unchanged|read|0|copy|found107|000:yyy|1" \
  "108-10k static: $F108 as rehearsed (unchanged since 108-infra copied it) reads as 108-0s read it — no switch-tool verb, set_config only in display text but Q-CA6's throwaway refusal, no wording script run, the seven display variables printed only; none of its $(grep -c . <<<"$SF10_108") state and rollback records holds MG_G1=, MG_CA2_SEEN= or BD_A= — their writers gone from the script, each found in $V107's, whose records hold them (the control) — and they hold QF_COPY_UNIX=; the header's sentence on the new log lines present"

echo
echo "RESULT: $PASS passed, $FAILN failed — of them $FAIL_PRE108 before $V108's own sections (the earlier rehearsals' chain)"
[ "$FAILN" = 0 ]
