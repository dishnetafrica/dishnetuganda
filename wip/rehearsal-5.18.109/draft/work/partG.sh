
# ═══════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 109-pre — production now (S0), through the real writers (wip/derive-5.18.109/rehearsal/MAP-rehearse.md §5; MAP-seed.md §6;
# root docs/81 §R.6 RD25). Entry: 108-9's exit (snap3) — 5.18.108 (3767406) serving, K, Q and W.1 '1' in the file and the
# store row, Part QF's two switches '0' (108-9g's offs), the interim tax sentences, 092 last, no 093. Exit, S0:
#   pre0   what 108-9 handed over, read; the eight new keys absent in p, d, k and s (the reading's control a planted copy)
#   pre0d  $RECS/dnb-5.18.108 → 108's run folder, so that 5.18.109's PREV_STATE and A14 read 5.18.108's records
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
check "$(grep -cF -- "$CLR109" "$PD/tools/set_config.php" 2>/dev/null)|$(grep -c -- '--clear' <<<"$QFC1_109$QFC2_109")|$RQC1_109|$(grep -cxF '  connection_quote_full_enabled cleared — back to the default.' <<<"$OQC1_109")|$RQC2_109|$(grep -cxF '  quote_fees_enabled cleared — back to the default.' <<<"$OQC2_109")|$(kvs109 kjv quote_fees_enabled connection_quote_full_enabled)|$(kvs109 sjv quote_fees_enabled connection_quote_full_enabled)|$(kvs109 kjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)" \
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
