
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
      "registered|unregistered|parses|0|1|weakened|0|0|-|0|none" \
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
# Git, no file of the sandbox's data folders or records, neither pattern file — each reading's control 108's range. ──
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
  "109-infra j 109's own numbers ($PR109<NN>) proved free: in no harness ($NHC109 file(s) of 108's range found by the same reading), no test or fixture of this checkout, nowhere in the pin's or the baseline's tree in Git (108's range in the clone's own harness at HEAD: $NGC109), no file of the sandbox's data or records ($NDC109 file(s) of 106's range found in the data folder by the same reading), and in neither pattern file"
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
