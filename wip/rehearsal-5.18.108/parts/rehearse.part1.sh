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
