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
