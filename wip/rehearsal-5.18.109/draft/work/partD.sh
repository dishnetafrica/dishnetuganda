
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
# proved free at 109-infra j. The control is 108's range, literal in 108's rehearsal.
PR109='+2567001090'
RX109='(^|[^0-9])(\+?256|0)?7001090[0-9]{2}([^0-9]|$)|0700 109 0[0-9]{2}'; RXC109="$RX108"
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
