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
