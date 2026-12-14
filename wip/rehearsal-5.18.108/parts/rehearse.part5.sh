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
