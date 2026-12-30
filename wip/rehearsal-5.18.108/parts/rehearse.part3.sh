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
check "$(for f108 in scripts/tax-wording-now.sh scripts/tax-wording.php; do git -C "$H108_ROOT" show "HEAD:$f108" 2>/dev/null | cmp -s - "$REPO/$f108" && echo same; done | paste -sd, -)|$(grep -c . <<<"$TWPAT108")|$(pgrep -f -- "$TWPAT108" | grep -c .)|$( [ "$(pgrep -f -- "$PGC108" | grep -c .)" -ge 1 ] && echo read)|$(grep -cF -- "$TWSAV108" "$TWN108")$(grep -cF -- "$TWDONE108" "$TWN108")|$( [ -e "$KEPT108" ] && echo kept || echo none)|$TW0_108|${#QFS108}|$( [ "$TWS108" = "$QFS108" ] && echo interim)" \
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
