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
