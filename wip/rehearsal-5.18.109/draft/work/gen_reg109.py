# gen_reg109.py — DRAFTING AID ONLY (never part of the harness): writes the qt109 registry block for rehearse.sh.
# Every count is str.count on the interim build I109 (the script under rehearsal), never typed; S108H's 456 entries are
# classified as MAP-rehearse §1 fact 3 does (same / re-counted / inverted / still 0 / gone) and the totals asserted.
import json, re, sys
I109, OUT = sys.argv[1], sys.argv[2]
s = open(I109, encoding='utf-8').read()
ents = json.load(open('reg108.json'))['ents']

def key109(k):
    if k.startswith('inf108.'):
        return 'inf109.' + k[len('inf108.'):]
    if '.' not in k and k.endswith('108'):
        return k[:-3] + '109'
    return k

def q(t):
    # a bash word holding t exactly: '...' where it can, else $'...'
    if all(c not in t for c in '\n\t\r\0') and not any(ord(c) < 32 for c in t):
        return "'" + t.replace("'", "'\\''") + "'"
    out = []
    for c in t:
        if c == '\\': out.append('\\\\')
        elif c == "'": out.append("\\'")
        elif c == '\n': out.append('\\n')
        elif c == '\t': out.append('\\t')
        elif ord(c) < 32: out.append('\\x%02x' % ord(c))
        else: out.append(c)
    return "$'" + ''.join(out) + "'"

same, rec, inv, still0, gone = [], [], [], [], []
for k, t, c in ents:
    n = s.count(t)
    if n == c:
        (still0 if c == 0 else same).append((k, t, c, n))
    elif c == 0:
        inv.append((k, t, c, n))
    elif n == 0:
        gone.append((k, t, c, n))
    else:
        rec.append((k, t, c, n))
assert (len(same), len(rec), len(inv), len(still0), len(gone)) == (274, 20, 6, 7, 149), \
    (len(same), len(rec), len(inv), len(still0), len(gone))

# 5.18.109's own texts this part's machinery reads (build step 1: the runners, the hooks, 109-pre, PERSONA, reset109);
# the cases' own (build step 3) are added beside them later. Each counted here on I109.
NEW = [
 # the attestation (FW-G1 e) and the typist's keys
 ('tag109.prompt', '  Type NOTAGGED or LISTED (anything else stops here, with nothing changed): '),
 ('tag109.q', 'Type NOTAGGED if no client in uCRM carries the "No Auto Reply" tag.'),
 ('tag109.ok', 'FW-G1 (e) attested '),
 ('tag109.decl', 'FW-G1 (e) declined at '),
 ('tag109.nogo', 'NO-GO (FW-G1 e): the '),
 ('tag109.drain', 'while [ "$n" -lt 999 ] && IFS= read -r -s -n 1 -t 0.2 x 2>/dev/null </dev/tty; do n=$((n + 1)); done'),
 ('tag109.state', "printf 'FW_TAG=%s\\nFW_B=%s\\nFW_WHP=%s\\nFW_KITP=%s\\nFW_FEEP=%s\\nFW_KITPL=%s\\n'"),
 ('inf109.will', '  The deploy itself, when you choose to run it — its own command, alone; it runs stage A again, then asks the \\"No Auto Reply\\" question (FW-G1 e: type NOTAGGED, or LISTED), then asks you to type DEPLOY:'),
 # the verdicts (RD35) and the keyed closing line (MG093_WHY, four forms)
 ('v109.p093a', '): PASSED — 093 NOT WHOLE: every other check passed, and '),
 ('v109.p093b', " of migration 093's failed (the lead above)."),
 ('v109.dnrb', '  DO NOT ROLL BACK FOR THIS — nothing reads 093; '),
 ('v109.dnrbt', '; send the log file (not a copy of the terminal, and never the cash sheet).'),
 ('v109.ny093', ' of its checks failed (the lead above). DO NOT ROLL BACK FOR THIS — nothing reads 093; '),
 ('mg9.whyb', 'a rollback cannot repair it and would block every redeploy until its repair'),
 ('mg9.whyu', 'whether a boot has applied 093 is not established — not yet applied, the runner applies it at the next boot under either release; applied and not whole, a rollback cannot repair it and every redeploy refuses until its repair; --after-only reads it again'),
 ('mg9.whyr', 'whether it is whole is not established — if it is not, a rollback cannot repair it and every redeploy refuses until its repair; --after-only reads it again'),
 ('mg9.whyw', 'MG093_WHY="the runner applies it at the next boot under either release; --after-only reads it again"'),
 ('mg9.state', "printf 'MG_G1=%s\\nQF_COPY_UNIX=%s\\n'"),
 # refusals after DEPLOY (NS-B1, EVU-B1)
 ('inf109.nocopy', 'Nothing was copied'),
 # the rollback's and V1's texts, 5.18.109's (S108H's rbhdr, rolltail, v1stop2 and dbjok are gone: fact 3)
 ('inf109.rbhdr', 'B. Before ROLLBACK: the ladder, the switches of Parts QF, E, V and U and the tax texts as they stand (LK-RB0, RB109; read-only — the rollback writes nothing and keeps every switch; root docs/81 §R.6 RD19)'),
 ('inf109.rolltail', "'s own; quote_fees_enabled and connection_quote_full_enabled read off from stage A to the copy (NS-G1, NS-B1), and Parts E, V and U's three switches (EVU-G1, EVU-B1): this run placed no Part QF quotation and put none of Parts E, V and U in force"),
 ('inf109.v1stop2', "); RB109 above reads the put-back — every switch of the sales follow-up kept as it was, nothing written, 5.18.105's masked lines still masked under "),
 ('inf109.dbjcolon', ': the migration ledger $( [ "$mg" = "applied" ] && echo "'),
 ('inf109.dbjsame', 'its last row the same ('),
 ('inf109.dbjapp', 'moved by exactly 093, applied at a boot ('),
 # stage A on S0 (109-pre11, reset109) and a redeploy (dredeploy109)
 ('inf109.mg1abs', "MG-G1 the copy's migration ledger has no 093, and the book none of its objects and no column ("),
 ('inf109.mg1pre', "MG-G1 the copy's migration ledger holds 093 whole — its checksum ${MIG109_LAST_MD5:0:16}…, its _schema_checks row ${MIG109_SC##*:} of ${MIG109_SC##*:}, its five objects and its column as the pin's 093 makes them, no row after it — a redeploy after a rollback: no boot applies it again"),
 ('inf109.qfg2a', "QF-G2 on a copy, 089 → 090 → 091 → 092 → 093 through the pin's MigrationRunner: 093 "),
 ('inf109.neg093', '  negative control (093) '),
 ('inf109.evuok', "existing_customer_enabled, winback_ended_enabled and customer_standing_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row"),
 ('inf109.evun1', "EVU-N1 the other five new keys — Part E's four settings and O15's ai_plan_exclude_ids — reported, never judged (root docs/81 §R.6 RD8; LK-B1 and LK-CA1 keep them as found): "),
 ('inf109.wbnone', "WB-N1 win-back today, on QF-G1's copy (read-only; counts only): "),
 ('inf109.fwa', 'FW-G1 (a) the three tax texts as the workers read them: '),
 ('inf109.fwn1on', 'FW-N1 FOLLOWUP_ENABLED AND FOLLOWUP_AUTO_SEND READ ON AS THE WORKERS READ THEM: '),
 ('inf109.fwoff', 'FW-G1 THE SUPPORT PRODUCT PART FW WITHHOLDS IS NOT KEPT OFF THE FORMS (above)'),
 ('inf109.a10', "A10 D3 the pin's assistant builds exactly $BASELINE_VERSION's prompt with Part FW's two declared Uganda wordings put in"),
 # PERSONA (pre10): the script's own boundaries and calls (S108H's pstate108, pexa108, pexb108, pa10108, chkpin108 are gone)
 ('pstate109', "persona_state() {   # persona_state BASE_ROOT OTHER_ROOT [FIXTURE] — the comparison (PERSONA_SIGNATURE's form)"),
 ('pexa109', '  a="$(docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$1" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "" "${3:-}" "$FW_PROMPT_SHA" 2>/dev/null </dev/null)"'),
 ('pexb109', '  docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -r "$PERSONA_PHP" "$2" "$IN_CONTAINER" "$PDD_IN" "$MAP_SALT" "$a" "" "" 2>/dev/null </dev/null || echo "?"'),
 ('pa10109', '  PS_A="$(persona_state "$BASE_ROOT" "$PIN_ROOT" "$PIN_ROOT/$FW_PROMPT")"'),
 ('pr16109', 'PS_R="$(persona_state "$BASE_ROOT" "$IN_CONTAINER" "$PIN_ROOT/$FW_PROMPT")"'),
 ('prb109', 'PS_RB="$(persona_state "$BASE_ROOT" "$IN_CONTAINER")"'),
 ('chkpin109', '   && git -C "$REPO" archive "$EXPECTED_PLUGIN_COMMIT" "${CHK_PARTS_A[@]}" "$PLUGIN/$AP_TEST" "$PLUGIN/$LEGAL_TEST" "$PLUGIN/$FW_PROMPT" | tar --no-same-owner -xf - -C "$CHK_HOST/pin" \\'),
 ('fwprompt109', 'FW_PROMPT="tests/fixtures/fw_prompt.php"; FW_PROMPT_SHA="'),
 ('phpheredoc109', '\nPHP\n)"'),
 ('inf109.evulist', "        $EVU = ['existing_customer_enabled', 'winback_ended_enabled', 'customer_standing_enabled'];"),
 # 109-pre11's readings of stage A on S0 (FW-G1 (b)–(d) as fw_bcd says them, FW-N1's two lower-case forms, QF-G2's 093
 # clause, EVU-G1's code, SA's plan note) — templates rendered with qtr109, never typed
 ('inf109.evug1', 'EVU-G1'),
 ('inf109.qfg2b', 'applied, ok, its own migration.log OK with its $MIG109_STMTS statements'),
 ('inf109.fwbw', '$n product(s) in uCRM bear the name of the support product Part FW withholds, $a of them archived exactly true'),
 ('inf109.fwkw', 'kept off the forms: $kh of $kt hidden on the uCRM catalogue screen'),
 ('inf109.fwcw', "the standard quotation records in force: $s0 — $s1 carrying a kit, $s2 the kit's one-time fee, $s3 the withheld support product"),
 ('inf109.fwyw', 'the hardware list (kyc_devices, $y3 row(s)): $y0 named like the withheld support product — $y1 active as includes/api/api_retailer.php reads them, $y2 as api/index.php reads them (a missing is_active counts)'),
 ('inf109.fwn1off', "FW-N1 followup_enabled reads off as the workers read it (PluginConfig::read, cron/followup_run.php's rule): no enquiry follow-up is drafted or sent while it stays off — "),
 ('inf109.fwn1draft', 'FW-N1 followup_enabled on and followup_auto_send off as the workers read them: '),
 ('inf109.fwt', 'about 300 enquiry follow-ups a month that the old wording closed as escalated become due again from the copy'),
 ('inf109.wbcw', '$c claim(s) (WB<service id>) in the last 45 days, the most the maintenance job keeps ($ca in all)'),
 # 109-pre11e: the two stage calls a weakened copy takes out (SA and FW ask uCRM nothing of their own) — the call and the
 # first words of its comment, so that the replacement keeps the rest of the line a comment
 ('sacall109', '  sa_stage "$sub"   # '),
 ('fwcall109', '  fw_stage "$sub"   # '),
]
out = []
keys = set()
def emit(k, t, n, note=''):
    assert k not in keys, k
    keys.add(k)
    assert t and not t.endswith('\n'), k
    out.append('qt109 %s %s %d%s' % (k, q(t), n, note))

out.append('# ┄┄ (1) carried from S108H by key, its count the same on 5.18.109\'s script (274; MAP-rehearse §1 fact 3) ┄┄')
for k, t, c, n in same: emit(key109(k), t, n)
out.append('# ┄┄ (2) re-counted on 5.18.109\'s script (20): the registered count S108H gave is kept in the comment, the new one measured ┄┄')
for k, t, c, n in rec: emit(key109(k), t, n, '   # S108H %d' % c)
out.append('# ┄┄ (3) registered at 0 by S108H and present now (6): 5.18.109 revives 5.18.107\'s machinery (MG_G1=, MG_CA2_SEEN= are written again) — inverted ┄┄')
for k, t, c, n in inv: emit(key109(k), t, n, '   # S108H 0: inverted')
out.append('# ┄┄ (4) registered at 0 by S108H and still 0 (7): absences kept ┄┄')
for k, t, c, n in still0: emit(key109(k), t, n)
NEWLINES = []
for k, t in NEW:
    n = s.count(t)
    NEWLINES.append((k, t, n))
out.append("# ┄┄ (5) 5.18.109's own texts read by the guards, the runners, the hooks, 109-pre and reset109 (build step 1); each counted on the script ┄┄")
for k, t, n in NEWLINES:
    emit(k, t, n)
open(OUT, 'w', encoding='utf-8').write('\n'.join(out) + '\n')
zero = [k for k, t, n in NEWLINES if n == 0]
print('carried', len(same) + len(rec) + len(inv) + len(still0), 'new', len(NEWLINES), 'zero-new', zero)
print('GONE', ' '.join(k for k, t, c, n in gone))
for k, t, n in NEWLINES: print(n, k)
