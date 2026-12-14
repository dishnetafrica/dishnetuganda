# ══════════════════════════════════════════════════════════════════════════════════════
# 108-infra — 5.18.108's machinery, one release on from 5.18.107's (R7:212–806; M8 §2.1–§2.7; design §B.6, §B.9, §B.10,
# §B.12, §C, §F). Every text the script prints that a reading here expects is a registered quoted text, used only as
# "$(qtv108 KEY)" (design §B.9; the keys inf108.*, their counts checked at 108-0q before the chain is built); where a line
# holds a variable, the registered fragments that hold none are composed with the values this rehearsal reads from the
# script and from Git. Every insertion into a stand-in is asserted — its anchor's count, the order, the replacement's count,
# the result — and has its control; every reading its positive control. The states the helpers leave (design §F):
# reset108 → S0 (108-pre's snapshot, 771a3c1 serving); dep108 → S1 when PASSED; dredeploy108 → S1′; rbx108 and v1run108 →
# 771a3c1 serving.
# ══════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-infra. 5.18.108's own: the script in the clone, its folders, runners and readers, the chain's clock and W.8 carried, the hooks, the weakened copies, the snapshot, its own numbers, A13's and R18's lines kept =="
# ── 108-infra 0 — what this part reaches through the chain beyond 108-cut's lists (M8 §1.3): each defined, each set ──
for f108 in tag106 ug102 tables104 qrun104c; do declare -F "$f108" >/dev/null || { echo "refusing: the rehearsals this one runs did not define $f108()"; exit 2; }; done
for v108 in MOUNT PLUGINS WPORT W8P107 APPKEY99 U99_URL; do [ -n "${!v108:-}" ] || { echo "refusing: the rehearsals this one runs did not set $v108"; exit 2; }; done
[ -f "$H107/boot.php" ] || { echo "refusing: 5.18.107's boot.php ($H107/boot.php) is not in the sandbox"; exit 2; }
# the chain's failure files and the stand-ins' counters as 108's sections find them — 108-10 reads each against these
AM0_108="$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")"; WF0_108="$(n103 "$(grep -c . "$R104/wait104.fail" 2>/dev/null)")"
BR0_108="$(n103 "$(grep -c '^run108-' "$SB/bad-runs" 2>/dev/null)")"
ST0_108="$(git -C "$R" status --porcelain 2>/dev/null | sha256sum | cut -c1-16)"   # this checkout as the rehearsal found it
WL0_108="$(n103 "$(grep -c . "$SB/web.log" 2>/dev/null)")"; WF0X_108="$(n103 "$(grep -cE 'Fatal error|Parse error' "$SB/web.log" 2>/dev/null)")"
BF0_108="$(n103 "$(grep -c . "$SB/boot107.fired" 2>/dev/null)")"; RF0_108="$(n103 "$(grep -c . "$SB/rbfail107.fired" 2>/dev/null)")"   # design §B.6: never fire under 108

# ── 108-infra a — the script under rehearsal into the clone (design §A, §B.1, §C; R7:217–233 one release on): the committed
# script — or, in the measuring run alone, the interim build REHEARSE_MEASURE108 names (SRC108, 108-0a), never "$R/$F108"
# there — copied, and compared byte for byte; its registered texts counted in the copy exactly as in its source (108-0q's
# reading, QTR108). The three wording scripts and the files they call (tax-wording-restore.sh, tax-wording.php,
# qf-wording.php) as the checkout's HEAD has them: 108-pre and 108-9 run them as the owner does. 5.18.107's script as
# committed. Every pin read from the copy, never written; the mode words of the verdict lines read from the script's own
# option parsing (inf108.mode*), so that a composed verdict line is the script's. ──
DEPLOY108="$REPO/$F108"
[ "$R" = "$H108_ROOT" ] || { echo "refusing: the chain's checkout ($R) is not this rehearsal's ($H108_ROOT)"; exit 2; }
if [ -z "$MEASURE108" ]; then
  [ "$SRC108" = "$R/$F108" ] || { echo "refusing: a record run rehearses $R/$F108, not $SRC108"; exit 2; }
  git -C "$R" ls-files --error-unmatch "$F108" >/dev/null 2>&1 || { echo "refusing: $F108 is not committed — commit it, then rehearse"; exit 2; }
  git -C "$R" diff --quiet HEAD -- "$F108" || { echo "refusing: $F108 differs from the committed one — commit it, then rehearse"; exit 2; }
fi
cp "$SRC108" "$DEPLOY108"
WD108="scripts/tax-wording-now.sh scripts/tax-wording-restore.sh scripts/tax-wording.php scripts/qf-wording-switch-on.sh scripts/qf-wording-restore.sh scripts/qf-wording.php"
for f108 in $WD108; do cp "$R/$f108" "$REPO/$f108"; done
cmp -s "$R/$F107_108" "$REPO/$F107_108" || cp -p "$R/$F107_108" "$REPO/$F107_108"   # only if it differs, its time kept: 108-infra e reads -newer than it
sv108() { sed -nE "s/^$2=\"([^\"]*)\".*/\1/p; t; s/^$2=([^ \";]+).*/\1/p" "${1:-$DEPLOY108}" | head -1; }   # sv108 FILE NAME — a value the script states ("" for DEPLOY108)
P108="$(sv108 "" EXPECTED_PLUGIN_COMMIT)"; P108F="$(sv108 "" EXPECTED_PLUGIN_COMMIT_FULL)"; V108="$(sv108 "" EXPECTED_VERSION)"
B108="$(sv108 "" BASELINE_COMMIT)"; B108F="$(sv108 "" BASELINE_COMMIT_FULL)"; BV108="$(sv108 "" BASELINE_VERSION)"
REL108="$(sv108 "" RELEASE_BRANCH)"
git -C "$REPO" fetch -q origin "refs/heads/$REL108:refs/remotes/origin/$REL108" 2>/dev/null || true
if ! git -C "$REPO" cat-file -e "$P108F^{commit}" 2>/dev/null; then
  # the release branch not pushed: the checkout's own branch that holds the pin (read from Git, never named here)
  for b108 in $(git -C "$R" for-each-ref --contains "$P108F" --format='%(refname:short)' refs/heads 2>/dev/null | head -3); do
    git -C "$REPO" fetch -q origin "refs/heads/$b108:refs/remotes/origin/$b108" 2>/dev/null && break
  done
fi
git -C "$REPO" cat-file -e "$P108F^{commit}" 2>/dev/null || { echo "refusing: the clone does not hold $V108's pin $P108F"; exit 2; }
MW_AFTER108="$(sed -nE 's/^.*MODE="([a-z]+)";$/\1/p' <<<"$(qtv108 inf108.modeafter)")"; MW_RB108="$(sed -nE 's/^.*MODE="([a-z]+)";$/\1/p' <<<"$(qtv108 inf108.moderb)")"
MW_DEP108="$(sed -nE 's/^.*MODE="([a-z]+)";$/\1/p' <<<"$(qtv108 inf108.modedeploy)")"
# 5.18.108's baseline is the chain's P107 — read from both scripts, as R7:233–234 read 107's against P106 (M8 §1.3)
check "$(cmp -s "$SRC108" "$DEPLOY108" && echo copied)|$( [ "$(qtcheck108 "$DEPLOY108")" = "$QTR108" ] && echo texts)|$(for f108 in $WD108; do git -C "$R" show "HEAD:$f108" 2>/dev/null | cmp -s - "$REPO/$f108" && echo x; done | grep -c x)|$P108|$( [ "$(git -C "$REPO" rev-parse "$P108^{commit}" 2>/dev/null)" = "$P108F" ] && echo full)|$( [ "$P108F|$B108F" = "$P108F_EARLY|$B108F_EARLY" ] && echo early)|$B108|$( [ "$B108F" = "$P107F" ] && echo base107)|$BV108|$( [ "$(git -C "$REPO" rev-parse "$P108F^" 2>/dev/null)" = "$B108F" ] && echo on107)|$V108|$MW_AFTER108,$MW_RB108,$MW_DEP108|$(inst_ver)|$(live)" \
      "copied|texts|$(wc -w <<<"$WD108")|${P108F:0:${#P108}}|full|early|${P107F:0:${#B108}}|base107|$V107|on107|$V108_EARLY|after,rollback,deploy|$V107|$P107" \
  "108-infra a $( [ -n "$MEASURE108" ] && echo "the measuring run's interim build (MEASURE ONLY)" || echo "the committed script") in the clone, byte for byte, its ${#QTK108[@]} registered texts counted there as in its source; the wording scripts as HEAD has them; pinned to $P108 (its full form the clone's), one commit on $B108 — 5.18.107's own pin, read from both scripts — $V108 after $BV108; $(inst_ver) serving (107-9's --redeploy)"

# ── 108-infra b — the run folder, this rehearsal's own folder, its readers and its plants (M8 §2.1, §2.8; R7:235–254,
# 738–806 one release on). Defined here, before the hooks: the H10 hook calls rh108-seed.php, and its control reads the book.
# The helpers run from copies in the sandbox (the store's user reads them there), compared with the checkout's. ──
OUT108="$SB/out108"; mkdir -p "$OUT108"; STATE108="$OUT108/state-$V108.env"; LKF108="$OUT108/lk-key-$V108"
R108="$SB/r108"; mkdir -p "$R108/logs" "$R108/mutants" "$R108/sheets" "$R108/exec" "$R108/scan" "$R108/vault" "$R108/tok" "$R108/ucrm" "$R108/evo" "$R108/case" "$R108/rc" "$R108/kept" "$R108/boot" "$R108/snap" "$R108/a13" "$R108/r18" "$R108/alone"
H108="$SB/rh108"; mkdir -p "$H108/v" "$H108/ref" "$H108/pin"; cp "$H108_DIR/rh108q.py" "$H108_DIR/rh108-seed.php" "$H108/"; chmod 755 "$H108"; chmod 644 "$H108"/rh108*
chown 1000:1000 "$H108/v" "$R108/boot"; chmod 700 "$H108/v"
KEEP108="$R108/kept"; chown 1000:1000 "$KEEP108"; chmod 700 "$KEEP108"   # every plant keeps first here (rh108-seed.php refuses an undo whose keep is not there)
git -C "$REPO" archive "$P108F" "$P" | tar -xf - -C "$H108/pin"; chown -R 1000:1000 "$H108/pin"
pinroot108() { echo "$H108/pin/$P"; }   # the pin's code root (Git's tree, in this rehearsal's folder)
pin092_108() { echo "$(pinroot108)/migrations/092_wa_no_ai.sql"; }   # the pin's own 092 — 771a3c1's too: 5.18.108 adds and changes no migration
PIN092SHA108="$(sha256sum < "$(pin092_108)" 2>/dev/null | cut -c1-64)"; PIN092MD5_108="$(md5sum < "$(pin092_108)" 2>/dev/null | cut -c1-32)"
LOGW108() { printf '2>&1 | ( umask 077; exec tee %s/%s-%s.log )' "$OUT108" "$1" "$DATE_TS98"; }   # the script's LOGW (inf108.logw), as it prints it under FAKE_TODAY
EXP_AFTER108="cd $REPO && bash $F108 --after-only $(LOGW108 after)"          # AFTER_CMD (inf108.aftercmd)
EXP_ROLLBACK108="cd $REPO && bash $F108 --rollback $(LOGW108 rollback)"      # ROLLBACK_CMD (inf108.rbcmd)
EXP_REDEPLOY108="cd $REPO && bash $F108 --redeploy $(LOGW108 redeploy)"      # REDEPLOY_CMD (inf108.rdcmd)
q108() { python3 -I "$H108/rh108q.py" "$@"; }        # this rehearsal's own readers (rh108q.py)
kv108() { q105 kv "$1" "$2"; }                        # one key=value field of a line, by the chain's reader
# 108's readers of the live book, its log and the stand-in uCRM (rh108q.py, read-only: mode=ro, query_only; R7:791–800's
# shape). The book is checkpointed first, so a reader sees what the WAL holds. A reader that fails prints one line: its
# own unread:<Error> (exit 3), else unread.
ledger108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 ledger "$DATA/plugin.sqlite3" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }    # mig092=N wa_no_ai=table|renamed|none
ledgerx108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 ledgerx "$DATA/plugin.sqlite3" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }  # … rows= obj092= last= (design §B.3)
log108() { q108 log092 "$DATA/migration.log" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }                                                               # migration.log, per line
bookdig108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 bookdig "$DATA/plugin.sqlite3" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }  # the book's logical digest
ms108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 sched "$DATA/plugin.sqlite3" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }   # budget= entries= (master's own record)
evst108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; q108 evstat "$DATA/plugin.sqlite3" "$@" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }   # evst108 ID… — <id>:<status>:<attempts>
logsha108() { sha256sum < "$DATA/migration.log" 2>/dev/null | cut -c1-16; }
uplans108() { q108 plans108 "${1:-$U99/state.json}" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }   # uplans108 [JSON] — the stand-in's plans by SA's own rule: ids and counts only
ureq108() { q108 planreq108 "$R108/ucrm/run-$1.req" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }    # ureq108 TAG — a run's service-plans requests, in order (design §B.12's N)
blk108() { q108 blocks108 "$@" 2>/dev/null || { [ $? -eq 3 ] || echo unread; }; }                       # blk108 FILE… — the one-block rule over kept outputs (map-cases 9h)
kept108() { find "$KEEP108" -mindepth 1 2>/dev/null | wc -l | tr -d ' '; }   # what is still kept: 0 once every plant is undone (108-10f)
printed108() { grep -F -- "$2" <<<"$1" | grep -E '^      ' | head -1 | sed -E 's/^ {6}//'; }   # printed108 OUTPUT FRAGMENT — the first command line the script printed (six spaces) holding FRAGMENT
jv108() { python3 -I -c 'import json, sys
try:
    d = json.load(open(sys.argv[1], encoding="utf-8"))
except Exception:
    print("unread"); sys.exit(0)
print(json.dumps(d[sys.argv[2]]) if isinstance(d, dict) and sys.argv[2] in d else "absent")' "$DATA/kyc_config.json" "$1"; }   # jv108 KEY — k's value (kyc_config.json), as JSON, or absent
js108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; python3 -I -c 'import json, sqlite3, sys
try:
    c = sqlite3.connect("file:%s?mode=ro" % sys.argv[1], uri=True, timeout=15); c.execute("PRAGMA query_only = ON")
    r = c.execute("SELECT data FROM kyc_config WHERE id = 0").fetchone()
    d = json.loads(r[0]) if r else {}
except Exception:
    print("unread"); sys.exit(0)
print(json.dumps(d[sys.argv[2]]) if isinstance(d, dict) and sys.argv[2] in d else "absent")' "$DATA/plugin.sqlite3" "$1"; }   # js108 KEY — the store row's value (s: kyc_config, id 0), as JSON, or absent
# 108's own numbers (+2567001080NN; M8 §2.7, design §A) and its mark: set here, before the first plant; proved free at 108-infra j
PR108='+2567001080'
RX108='(^|[^0-9])(\+?256|0)?7001080[0-9]{2}([^0-9]|$)|0700 108 0[0-9]{2}'; RXC108='(^|[^0-9])(\+?256|0)?7001060[0-9]{2}([^0-9]|$)'   # the control: 106's range, literal in 106's rehearsal (M8 §2.7)
ph108() { case "${1:-}" in [0-9][0-9]) printf '%s%s\n' "$PR108" "$1" ;; *) echo "ph108:${1:-}" >> "$SB/anchor-missing"; return 1 ;; esac; }   # ph108 NN
seed108() {   # seed108 CODE-ROOT OPS-JSON — rh108-seed.php over the live data folder, as the store's user, under the clock, RH108_RANGE
              # given to that run alone (design §B.7); one line of JSON, or none(<why>)
  local o v="$H108/v/seed-vault.json"
  rm -f "$v"; [ ! -f "$VAULT" ] || { cp "$VAULT" "$v"; chown 1000:1000 "$v"; chmod 600 "$v"; }
  [ -f "$v" ] || { printf '{}\n' > "$v"; chown 1000:1000 "$v"; chmod 600 "$v"; }
  o="$(cd "$H108/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env DN_VAULT_FILE="$v" RH108_RANGE="${PR108#+}" LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" \
        http_proxy= https_proxy= HTTP_PROXY= HTTPS_PROXY= NO_PROXY='*' "$PHPBIN" -d log_errors=0 "$H108/rh108-seed.php" "$1" "$DATA" "$2" 2>"$H108/v/seed.err")"
  rm -f "$v"
  case "$o" in '{'*) printf '%s' "$o" ;; *) echo "none($(head -c 160 "$H108/v/seed.err" | tr -c 'A-Za-z0-9 :._(),-' '_'))" ;; esac
}
sd108() { python3 -I -c 'import json,sys; d=json.loads(sys.argv[1]); print(d.get(sys.argv[2], ""))' "$1" "$2" 2>/dev/null; }   # sd108 JSON KEY — one field of a seed's answer
seedk108() { seed108 "$1" "[{\"op\":\"$2\",\"keep\":\"$KEEP108\",\"tag\":\"$3\"${4:+,$4}}]"; }   # seedk108 ROOT OP TAG [JSON-FIELDS] — one op with this rehearsal's keep folder and TAG
# The pin's ladder, read by the RELEASE's own code from Git (R7:245–254): lib/SalesFollowupLadder.php is not in 771a3c1 →
# ba8f787's delta (M8 §2.1), so allKeys(), settingKeys() and the step map read as 5.18.107's — read, never assumed. The
# script's own LK reading reads beyond them the keys of its $X list — K's and Q's switches and texts, Part QF's two
# switches, its three YES settings and the two fact texts (QD12) — and NS-G1 judges $NS and reports $NSF (QD10): the three
# lists read here from the script's own lines (each the start of exactly one line, its names its quoted words), so that
# digest108 — "every ladder key as before" — reads what the script's LK-AO, LK-RB0 and LK-RB1 read, never the ladder's
# lists alone. Its control: a copy of k with one key of the $X list alone changed moves digest108 and leaves the ladder's
# own reading as it was.
git -C "$REPO" archive "$P108F" "$P/lib" "$P/tools" | tar -xf - -C "$H108/ref"; chown -R 1000:1000 "$H108/ref"
LAD108="$(ref105 ladder "$H108/ref/$P")"
ALLCSV108="$(jf105 "$LAD108" all)"; SETCSV108="$(jf105 "$LAD108" settings)"; STEPMAP108="$(jf105 "$LAD108" stepmap)"
XL108="$(python3 -I - "$DEPLOY108" "$(qtv108 inf108.xlist)" "$(qtv108 inf108.nslist)" "$(qtv108 inf108.nsflist)" <<'PY' 2>/dev/null
import re, sys
lines = open(sys.argv[1], encoding='utf-8').read().split('\n')
out = []
for start in sys.argv[2:5]:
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
XCSV108="$(cut -d'|' -f1 <<<"$XL108")"; NSCSV108="$(cut -s -d'|' -f2 <<<"$XL108")"; NSFCSV108="$(cut -s -d'|' -f3 <<<"$XL108")"
csvl108() { tr ',' '\n' <<<"$1" | grep . | sort -u; }   # csvl108 CSV — one name a line, sorted, once each
SETX108="$SETCSV108$(comm -23 <(csvl108 "$XCSV108") <(csvl108 "$ALLCSV108,$SETCSV108") | sed 's/^/,/' | tr -d '\n')"   # the ladder's settings, then the $X list's other names
lkl108() { q105 lk "$DATA/plugin.sqlite3" "$1" "$PD/data/config.json" "$DATA/config.json" "$ALLCSV108" "$2" "$STEPMAP108"; }   # lkl108 KYC SETCSV — lk105's whole line: its counts, unread= and digest= (review 4, S-4)
dg108() { kv105 "$(lkl108 "$1" "$2")" digest; }   # dg108 KYC SETCSV — lk105's digest
digest108() { sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; dg108 "$DATA/kyc_config.json" "$SETX108"; }   # digest108 — every ladder key and every key of the script's $X list, in the four places
dgr108() {   # dgr108 — digest108's reading and what makes it a reading (review 4, S-4): DIGEST:UNREAD:CONTROL from ONE lk reading.
             # lk drops a place it cannot read out of the digest and names it only in unread=, so two equal digests say "kept"
             # only where each is 16 characters and unread is - (an absent file is a reading; an undecodable one is not); the
             # CONTROL, the same reading with an undecodable stand-in for kyc_config.json (0600 in the sandbox's v/, removed at
             # once), must name k
  local l f c; sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1; l="$(lkl108 "$DATA/kyc_config.json" "$SETX108")"
  f="$H108/v/dgr-ctl.json"; ( umask 077; printf 'RH108 not json {' > "$f" ); c="$(kv105 "$(lkl108 "$f" "$SETX108")" unread)"; rm -f "$f"; [ -e "$f" ] && c="$c+left"   # its removal read (review 5, D-2)
  echo "$(kv105 "$l" digest):$(kv105 "$l" unread):$c"
}
DGK108="$(comm -23 <(csvl108 "$XCSV108") <(csvl108 "$ALLCSV108,$SETCSV108") | head -1)"; DGF108="$H108/v/digest-ctl.json"
python3 -I - "$DATA/kyc_config.json" "$DGK108" "$DGF108" <<'PY' 2>/dev/null
import json, os, sys
src, key, dst = sys.argv[1:4]
d = json.load(open(src, encoding='utf-8')) if os.path.exists(src) else {}
assert isinstance(d, dict) and key
d[key] = 'RH108SECRET-digest-control-' + ('y' if d.get(key) == 'RH108SECRET-digest-control-x' else 'x')
fd = os.open(dst, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o600); os.write(fd, json.dumps(d).encode()); os.close(fd)
PY
sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
DGC108="$(a="$(dg108 "$DATA/kyc_config.json" "$SETX108")"; b="$(dg108 "$DGF108" "$SETX108")"; c="$(dg108 "$DATA/kyc_config.json" "$SETCSV108")"; e="$(dg108 "$DGF108" "$SETCSV108")"
           if [ "${#a}" = 16 ] && [ "$a" != "$b" ] && [ "$c" = "$e" ]; then echo caught; else echo "missed:${#a}"; fi)"; rm -f "$DGF108"
check "$( [ -n "$ALLCSV108" ] && [ -n "$SETCSV108" ] && echo read)|$( [ "$ALLCSV108" = "$ALLCSV107" ] && echo all107)|$( [ "$SETCSV108" = "$SETCSV107" ] && echo set107)|$( [ "$STEPMAP108" = "$STEPMAP107" ] && echo steps107)|$(git -C "$REPO" diff --quiet "$B108F" "$P108F" -- "$P/lib/SalesFollowupLadder.php" && echo same || echo changed)|$( [ -n "$XCSV108" ] && [ -n "$NSCSV108" ] && [ -n "$NSFCSV108" ] && echo xread)|$(comm -23 <(csvl108 "$NSCSV108") <(csvl108 "$XCSV108") | grep -c .)|$(comm -23 <(csvl108 "$NSFCSV108") <(csvl108 "$XCSV108,$SETCSV108") | grep -c .)|$( [ -n "$DGK108" ] && echo wider)|$DGC108|$(cmp -s "$H108_DIR/rh108q.py" "$H108/rh108q.py" && cmp -s "$H108_DIR/rh108-seed.php" "$H108/rh108-seed.php" && echo helpers)|$( [ "${#PIN092SHA108}" = 64 ] && echo pin)" \
      "read|all107|set107|steps107|same|xread|0|0|wider|caught|helpers|pin" \
  "108-infra b the pin's ladder read by its own code from Git, its keys, settings and steps 5.18.107's (SalesFollowupLadder.php not in the delta); the script's \$X list ($(csvl108 "$XCSV108" | grep -c .) keys) read from its one line, holding both of NS-G1's switches, NS-G1's reported three among it or the ladder's settings; digest108 reads them too — a key of the \$X list alone changed in a copy of k moves it and not the ladder's own reading; the helpers and the pin's tree in the sandbox"

# ── 108-infra c — the script's lists are Git's delta (R7:255–259; M8 §2.1): EXPECTED_ADDED and EXPECTED_CHANGED against
# 771a3c1 → ba8f787, each count from Git, never typed; COPY_MARK one of the files the release changes. ──
CM108="$(sv108 "" COPY_MARK)"
ADDED108="$(sed -n 's/^EXPECTED_ADDED="\(.*\)"$/\1/p' "$DEPLOY108")"; NA108=$(wc -w <<<"$ADDED108")
CHANGED108="$(sed -n 's/^EXPECTED_CHANGED="\(.*\)"$/\1/p' "$DEPLOY108")"; NC108=$(wc -w <<<"$CHANGED108")
GA108="$(git -C "$REPO" diff --name-only --diff-filter=A "$B108F" "$P108F" -- "$P" | grep -c .)"; GM108="$(git -C "$REPO" diff --name-only --diff-filter=M "$B108F" "$P108F" -- "$P" | grep -c .)"
check "$NA108|$NC108|$(git -C "$REPO" diff --name-only --diff-filter=DR "$B108F" "$P108F" -- "$P" | grep -c .)|$(tr ' ' '\n' <<<"$CHANGED108" | grep -cxF -- "$CM108")|$(git -C "$REPO" diff --name-only "$B108F" "$P108F" -- "$P/$CM108" | grep -c .)" \
      "$GA108|$GM108|0|1|1" \
  "108-infra c the script's lists are Git's delta: $NA108 added, $NC108 changed, none deleted or renamed; COPY_MARK ($CM108) one of the files the release changes"
left108() { local f n=0; for f in $ADDED108; do [ -e "$PD/$f" ] && n=$((n+1)); done; echo "$n"; }   # 5.18.108's added files on disk
installed108() {   # installed108 COMMIT — the files $BV108 → $V108 adds or changes outside tests/ that are NOT installed as COMMIT has them
                   # (computed from Git over --diff-filter=AM, never typed; a file COMMIT lacks is not judged — R7:270–279)
  local f rel bad=0
  for f in $(git -C "$REPO" diff --name-only --diff-filter=AM "$B108F" "$P108F" -- "$P" | grep -v "^$P/tests/"); do
    rel="${f#$P/}"
    if git -C "$REPO" cat-file -e "$1:$f" 2>/dev/null; then
      [ "$(git -C "$REPO" show "$1:$f" | sha256sum | cut -c1-64)" = "$(sha256sum "$PD/$rel" 2>/dev/null | cut -c1-64)" ] || bad=$((bad+1))
    fi
  done
  echo "$bad"
}

# ── 108-infra d — the --after-only's step pairs, read from the script as R7:281 read 5.18.107's (onst104's reader), none of
# 5.18.107's lost; steps 1–6 on as production runs them (L2ON108, M8 §2.1). ──
ONP108="QF-ON0:ack QF-ON3:ledger $(grep -oE 'qf_on_one "\$(sub|1)" [A-Z]+-ON[0-9] [a-z-]+ ' "$DEPLOY108" | awk '{print $3 ":" $4}' | grep -v '^QF-ON0:' | sort -u | paste -sd' ' -) $(for p108 in $(sv108 "" VN_STEPS); do printf '%s:%s ' "${p108##*:}" "${p108%%:*}"; done)$(grep -qF -- "$(qtv108 inf108.acon1)" "$DEPLOY108" && echo AC-ON1:agent-cc)"
check "$( [ "$(wc -w <<<"$ONP108")" -ge "$(wc -w <<<"$ONP107")" ] && echo some)|$(for p108 in $ONP107; do grep -qwF -- "$p108" <<<"$ONP108" || echo "lost:$p108"; done | paste -sd, -)" "some|" \
  "108-infra d the --after-only's step pairs read from the script ($(wc -w <<<"$ONP108") pairs): every one of 5.18.107's kept"
onall108() { local p; for p in $ONP108; do printf '%s=%s ' "$p" "$(onst104 "$1" "${p%%:*}" "${p#*:}")"; done | sed 's/ $//'; }
expect108() {   # expect108 STEP=STATE… — the line onall108 must read: every pair off but the steps named
  local p s out="" e
  for p in $ONP108; do e=off; for s in "$@"; do case "$s" in *=*) [ "${p#*:}" = "${s%%=*}" ] && e="${s#*=}" ;; esac; done; out="$out $p=$e"; done
  echo "${out# }"
}
L2ON108="$L2ON107"   # steps 1–6 on, the chase in claim mode: production's state (QD31), as 107-9 hands it over

# ── The runs. run108 [--answer WORD] [--hold FILE] [--script FILE] [--env K=V]… OPTION… — run107's form on this release's
# folders (R7:299–339; M8 §2.1): the script's exit status kept ($R108/rc/run-<n>.rc — PASSED 0, FAILED or NO-GO 1, NOT YET 3),
# the run's state before it (backups, state files, LK key, read by quiet108), RH106_TOUCH set (stamp_copy's touch on the
# clock, and the H2 and H10 hooks), GUARD_SECONDS=3, DNB_RECORDS the chain's records (5.18.108 reads PREV_STATE in
# $RECS/dnb-5.18.107, M8 §2.1). Every run keeps A13's four lines and its verdict, and R18's lines, where its output holds
# them (design §B.10: for reading only — no case is re-run; a locks=dropped is a FAIL of its case). ──
keysum108() { if [ -e "$LKF108" ]; then sha256sum < "$LKF108" | cut -c1-16; else echo nokey; fi; }
backups108() { ls -d "$OUT108"/backup-* 2>/dev/null | wc -l | tr -d ' '; }
states108() { ls -1 "$OUT108/state-$V108.env"* "$OUT108"/rollback-state-* 2>/dev/null | wc -l | tr -d ' '; }
run108() {
  local answer="" script="$DEPLOY108" extra=() hold="" n tag o cmd e0 c0
  while :; do case "${1:-}" in --answer) answer="$2"; shift 2 ;; --hold) hold="$2"; shift 2 ;; --script) script="$2"; shift 2 ;; --env) extra+=("$2"); shift 2 ;; *) break ;; esac; done
  : > "$SB/docker.log"; : > "$U99/requests.log"; : > "$U99/limits.log"
  n=$(( $(cat "$SB/runs" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$SB/runs"; tag="$(printf '%03d' "$n")"; echo "$tag" > "$R108/rc/last"
  printf '%s|%s|%s\n' "$(backups108)" "$(states108)" "$(keysum108)" > "$R108/rc/run-$tag.pre"
  date -u +%s > "$R108/rc/run-$tag.t0"
  vt_host > "$R108/vault/run-$tag.before"; : > "$R108/exec/run-$tag.rec"; : > "$R108/scan/run-$tag.hits"; : > "$R108/tok/run-$tag.tok"; e0="$(evo_calls)"; c0="$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)"
  cmd="$(printf '%q ' env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT108" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 DN_DATA_DIR="$DATA" \
         DNB_SALES_LOG_DIR="$SALES104" DNB_REPORT_DIR="$REPORT104" RH106_TOUCH=1 \
         FAKE_EXEC_LOG="$R108/exec/run-$tag.rec" FAKE_TMP_SCAN="$SCAN96" FAKE_TMP_HITS="$R108/scan/run-$tag.hits" FAKE_TOK_HITS="$R108/tok/run-$tag.tok" \
         ${extra[@]+"${extra[@]}"} bash "$script" --plugin-base "$PLUGIN_BASE" "$@")"
  if [ -n "$hold" ]; then
    o="$( { i=0; while [ ! -e "$hold" ] && [ "$i" -lt 6000 ]; do sleep 0.05; i=$((i+1)); done; [ -e "$hold" ] || echo "run108-hold:$tag" >> "$R104/wait104.fail"; printf '%s\n' "$answer"; } \
          | SHELL=/bin/bash script -qec "$cmd" /dev/null 2>&1 | tee "${R108_STREAM:-/dev/null}" | tr -d '\r'; echo "${PIPESTATUS[1]}" > "$R108/rc/run-$tag.rc")"
  else o="$(printf '%s\n' "$answer" | SHELL=/bin/bash script -qec "$cmd" /dev/null 2>&1 | tee "${R108_STREAM:-/dev/null}" | tr -d '\r'; echo "${PIPESTATUS[1]}" > "$R108/rc/run-$tag.rc")"; fi
  date -u +%s > "$R108/rc/run-$tag.t1"
  echo "$(( $(evo_calls) - e0 )) $( [ "$(n103 "$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)")" -gt "$(n103 "$c0")" ] && echo cron || echo nocron)" > "$R108/evo/run-$tag.n"
  vt_host > "$R108/vault/run-$tag.after"; cp "$U99/requests.log" "$R108/ucrm/run-$tag.req"; cp "$U99/limits.log" "$R108/ucrm/run-$tag.lim"
  case "$o" in *"$(qtv108 inf108.unkopt)"*) echo "run108-$n" >> "$SB/bad-runs" ;; esac
  if [ -n "${R108_MUTANT_OUT:-}" ]; then printf '%s\n' "$o" > "$R108/mutants/run-$tag.txt"; else printf '%s\n' "$o" > "$R108/run-$tag.txt"; fi
  a13keep108 "run-$tag" "$o" >/dev/null; r18keep108 "run-$tag" "$o" >/dev/null
  [ -z "${REHEARSE_KEEP:-}" ] || printf '%s\n' "$o" > "$REHEARSE_KEEP/run108-$tag-${answer:-none}-$(basename "$script" .sh)$(printf '%s' "$*" | tr -c 'A-Za-z0-9-' '_').txt"
  printf '%s' "$o"
}
run108c() { run108 --env "LD_PRELOAD=$CLKPRE104" --env "RH104_CLOCK_FILE=$CLKF104" "$@"; }   # under the rehearsal's clock
run_line108c() {   # run_line108c WORD LINE — a command line exactly as a summary printed it, under the clock, WORD typed; its exit status kept as run108's
  local n tag o cmd e0 c0
  : > "$SB/docker.log"; : > "$U99/requests.log"; : > "$U99/limits.log"
  n=$(( $(cat "$SB/runs" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$SB/runs"; tag="$(printf '%03d' "$n")"; echo "$tag" > "$R108/rc/last"
  printf '%s|%s|%s\n' "$(backups108)" "$(states108)" "$(keysum108)" > "$R108/rc/run-$tag.pre"
  date -u +%s > "$R108/rc/run-$tag.t0"
  vt_host > "$R108/vault/run-$tag.before"; : > "$R108/exec/run-$tag.rec"; : > "$R108/scan/run-$tag.hits"; : > "$R108/tok/run-$tag.tok"; e0="$(evo_calls)"; c0="$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)"
  cmd="$(printf '%q ' env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT108" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 DN_DATA_DIR="$DATA" PLUGIN_BASE="$PLUGIN_BASE" \
         DNB_SALES_LOG_DIR="$SALES104" DNB_REPORT_DIR="$REPORT104" LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" RH106_TOUCH=1 \
         FAKE_EXEC_LOG="$R108/exec/run-$tag.rec" FAKE_TMP_SCAN="$SCAN96" FAKE_TMP_HITS="$R108/scan/run-$tag.hits" FAKE_TOK_HITS="$R108/tok/run-$tag.tok" bash -c "$2")"
  o="$(printf '%s\n' "$1" | SHELL=/bin/bash script -qec "$cmd" /dev/null 2>&1 | tr -d '\r'; echo "${PIPESTATUS[1]}" > "$R108/rc/run-$tag.rc")"
  date -u +%s > "$R108/rc/run-$tag.t1"
  echo "$(( $(evo_calls) - e0 )) $( [ "$(n103 "$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)")" -gt "$(n103 "$c0")" ] && echo cron || echo nocron)" > "$R108/evo/run-$tag.n"
  vt_host > "$R108/vault/run-$tag.after"; cp "$U99/requests.log" "$R108/ucrm/run-$tag.req"; cp "$U99/limits.log" "$R108/ucrm/run-$tag.lim"
  case "$o" in *"$(qtv108 inf108.unkopt)"*) echo "run108-$n" >> "$SB/bad-runs" ;; esac
  printf '%s\n' "$o" > "$R108/run-$tag.txt"
  a13keep108 "run-$tag" "$o" >/dev/null; r18keep108 "run-$tag" "$o" >/dev/null
  printf '%s' "$o"
}
last108() { cat "$R108/rc/last" 2>/dev/null || echo none; }                    # the tag of the latest run108 / run_line108c
rc108() { cat "$R108/rc/run-$(last108).rc" 2>/dev/null || echo none; }         # its exit status
secs108() { local t="$(last108)"; echo $(( $(cat "$R108/rc/run-$t.t1" 2>/dev/null || echo 0) - $(cat "$R108/rc/run-$t.t0" 2>/dev/null || echo 0) )); }   # its real duration
fresh108() {   # the run folder as a new run finds it: the state files, the key files and the row digests kept; every log and sheet moved aside
  find "$OUT108" -mindepth 1 -maxdepth 1 -name '*.log' -exec mv -t "$R108/logs/" {} + 2>/dev/null
  find "$OUT108" -mindepth 1 -maxdepth 1 -name 'cash-*.txt' -exec mv -t "$R108/sheets/" {} + 2>/dev/null
  find "$OUT108" -mindepth 1 -maxdepth 1 ! -name "state-$V108.env*" ! -name 'rollback-state-*' ! -name 'ql-key-*' ! -name 'cih-rows-*' ! -name "lk-key-$V108" -exec rm -rf {} +; base_log; }
tidy108() {   # tidy108 CASE — a deploy's backup, state files and LK key moved into the case's own folder, so the next deploy is a first deploy again
  local d="$R108/case/$(tag106 "$1")"; mkdir -p "$d"
  find "$OUT108" -mindepth 1 -maxdepth 1 \( -name 'backup-*' -o -name "state-$V108.env*" -o -name 'rollback-state-*' -o -name "lk-key-$V108" -o -name 'cih-rows-*' \) -exec mv -t "$d/" {} + 2>/dev/null; :
}
went108() { echo "$(has "$1" "$(qtv108 inf108.goev)")$(has "$1" "$(qtv108 inf108.typedeploy)")"; }   # the run reached the question
quiet108() {   # quiet108 — what the latest run changed: LIVE|backups added|state files added|samekey or keymoved|the data's digest
  local p; p="$(cat "$R108/rc/run-$(last108).pre" 2>/dev/null)"
  echo "$(live)|$(( $(backups108) - $(n103 "$(cut -d'|' -f1 <<<"$p")") ))|$(( $(states108) - $(n103 "$(cut -d'|' -f2 <<<"$p")") ))|$( [ -n "$p" ] && [ "$(keysum108)" = "$(cut -d'|' -f3 <<<"$p")" ] && echo samekey || echo keymoved)|$(data94)"
}
nogo108() {   # nogo108 LABEL EXPECTED-TEXT OUTPUT DATA-DIGEST LIVE — refused with that text ("$(qtv108 KEY)"), "Nothing was changed", exit 1, never the question; nothing changed
  check "$(has "$3" "$2")$(has "$3" "$(qtv108 inf108.nochg)")$(went108 "$3")|$(rc108)|$(quiet108)" "yesyesnono|1|$5|0|0|samekey|$4" "$1"
}
checkgo108() { echo "$(has "$1" "  $V108$(qtv108 inf108.checkgo)")$(went108 "$1")$(fails "$1")|$(cut -d'|' -f2-4 <<<"$(quiet108)")|$(rc108)"; }   # GO: yesnono0|0|0|samekey|0
sget108() { sed -n "s/^$2=//p" "$1" 2>/dev/null | tail -1; }                   # sget108 FILE KEY — the last value a state file records for KEY
verd108() {   # verd108 OUTPUT — the run's verdict line as read (a deploy, a redeploy, a rollback or an --after-only): PASSED, FAILED:<n>, NOTYET, or none
  local m n v="${V108//./\\.}"
  for m in "$MW_DEP108" "$MW_RB108" "$MW_AFTER108"; do grep -qxF -- "  $V108 ($m$(qtv108 inf108.passed)" <<<"$1" && { echo PASSED; return 0; }; done
  n="$(grep -oE "^  $v \(($MW_DEP108|$MW_RB108|$MW_AFTER108)\): [0-9]+$(qtv108 inf108.failedw)" <<<"$1" | head -1 | grep -oE "[0-9]+$(qtv108 inf108.failedw)\$" | grep -oE '^[0-9]+')"
  if [ -n "$n" ]; then echo "FAILED:$n"
  elif grep -qF -- "  $V108$(qtv108 inf108.notyet)" <<<"$1"; then echo NOTYET
  else echo none; fi
}
dep108() { fresh108; DEP108="$(run108c --answer DEPLOY)"; DEPT108="$(last108)"; DEPRC108="$(rc108)"; }   # dep108 — a plain deploy under the clock, DEPLOY typed (S1 when PASSED)
dfail108() { [ "$(n103 "$(fails "$1")")" -gt 0 ] && echo some || echo none; }   # dfail108 OUTPUT — some FAIL line, or none
aft108() {   # aft108 LABEL VERDICT [STEP=STATE…] — 5.18.108's --after-only under the clock (R7:361–377 one release on): PASSED (exit 0,
             # no FAIL), NOTYET (exit 3, no FAIL, the NOT YET line, no PASSED) or FAILED (exit 1, a FAIL); each pair as named, the
             # rest OFF; Evolution not called. The caller runs master106 first unless its case is "before any pass". AFT108 its
             # output, AFTT108 its tag, AFTRC108 its exit status — call directly
  local lab="$1" want="$2" e0 f p y x got exp; shift 2; idle104; e0="$(evo_calls)"
  fresh108; AFT108="$(run108c --after-only)"; AFTT108="$(last108)"; AFTRC108="$(rc108)"
  f="$(fails "$AFT108")"; p="$(has "$AFT108" "  $V108 ($MW_AFTER108$(qtv108 inf108.passed)")"; y="$(has "$AFT108" "  $V108$(qtv108 inf108.notyet)")"
  x="$(grep -E "^  ${V108//./\\.} \($MW_AFTER108\): [0-9]+$(qtv108 inf108.failedw)" <<<"$AFT108" | grep -c .)"
  case "$want" in
    PASSED) got="$f|$p$y$x|$AFTRC108"; exp="0|yesno0|0" ;;
    NOTYET) got="$f|$p$y$x|$AFTRC108"; exp="0|noyes0|3" ;;
    FAILED) got="$( [ "$(n103 "$f")" -gt 0 ] && echo some || echo none)|$p$y$x|$AFTRC108"; exp="some|nono1|1" ;;
    *) got="verdict:$want"; exp="PASSED|NOTYET|FAILED" ;;
  esac
  check "$got|$(q105 stcmp "$(onall108 "$AFT108")" "$(expect108 "$@")")|$(( $(evo_calls) - e0 ))" "$exp|same|0" \
    "$lab $V108's --after-only under the clock ($(kday104 "$(fnow104)")): $want (exit status $AFTRC108) — each pair as the step stands$( [ $# -gt 0 ] && echo " ($*)"), the rest OFF — Evolution not called"
}
rbcopy108() { grep -l '^RB_COPY_AT=[0-9]' "$OUT108"/rollback-state-*.env 2>/dev/null | wc -l | tr -d ' '; }   # rollback records holding a copy time (a declined rollback's has none)
rbset108() { ls -1 "$OUT108"/rollback-state-*.env 2>/dev/null | wc -l | tr -d ' '; }                         # rollback records, any
rbx108() {   # rbx108 LABEL — back to 5.18.107 after a deploy of 5.18.108: ROLLBACK typed, under the clock (R7:378–391 one release on; M8
             # §2.2): PASSED, exit 0, $B108 serving, every file 5.18.108 changes $BV108's again, every ladder key and every key of the
             # script's $X list as before it (dgr108 at both ends: digest108's reading, 16 characters, no place unread, and its
             # control — review 4, S-4); rb_pre108 read before the question, LK-RB1 every key as before it; then
             # qcheck106. No wait is judged here (review 1, P123-2): RB107's drain text is registered at count 0, so its absence
             # from the output measures nothing; 8j judges the wait by timing stage B from its header (rb8.bhdr) to the ROLLBACK
             # question in the run's own stream (rbpret108, part 7) — under 125 s; the typed-less-declined difference (SECJ108)
             # is recorded only (review 3, F78-2).
             # RBX108_OUT its output, RBX108_T its tag, RBX108_REC the record it wrote (or none) — call it directly, from a state
             # whose rollback PASSES (rb_pre108's other readings are the cases')
  local o k0 k1 d0 d1 r0
  k0="$(dgr108)"; r0="$(ls -1 "$OUT108"/rollback-state-*.env 2>/dev/null)"
  fresh108; o="$(run108c --answer ROLLBACK --rollback)"; RBX108_OUT="$o"; RBX108_T="$(last108)"
  RBX108_REC="$(ls -1 "$OUT108"/rollback-state-*.env 2>/dev/null | grep -vxF -f <(printf '%s\n' "$r0") | tail -1)"; RBX108_REC="${RBX108_REC:-none}"
  k1="$(dgr108)"; d0="${k0%%:*}"; d1="${k1%%:*}"
  check "$(fails "$o")$(has "$o" "  $V108 ($MW_RB108$(qtv108 inf108.passed)")|$(rc108)|$(live)|$(installed108 "$B108F")|$( [ "$d1" = "$d0" ] && echo kept)|${#d0}:${k0#*:}|${#d1}:${k1#*:}|$( [ "$RBX108_REC" != none ] && echo record)" \
        "0yes|0|$B108|0|kept|16:-:k|16:-:k|record" "$1 the rollback, ROLLBACK typed, under the clock: PASSED (exit 0) — $B108 serving, every file $V108 changes $BV108's again, every ladder key and every key of the script's LK list as before it (this rehearsal's reading: one lk reading at each end, its digest 16 characters and no place unread — a place lk cannot read drops out of the digest — its control, an undecodable stand-in for kyc_config.json, read unread=k; review 4, S-4), its record written"
  check "$(has "$o" "$(qtv108 inf108.rbhdr)")|$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.lkrb1ok)")" "yes|yes" \
    "$1' rb_pre108 read the ladder and Part QF before ROLLBACK; LK-RB1 every ladder key, in every place, as before it"
  qcheck106 "$1''"
}
rbno108() {   # rbno108 [ANSWER] [--env K=V] — a --rollback under the clock answered ANSWER (no by default): not confirmed, nothing changed;
              # RBNO108 its output; asserted by the caller with rbq108 (R7:1393 one release on)
  local a=no; [ "${1:-}" = "" ] || { case "$1" in --*) ;; *) a="$1"; shift ;; esac; }
  D94R_108="$(data94)"; RBC0_108="$(rbcopy108)"; RKS0_108="$(keysum108)"; RST0_108="$(sha256sum < "$STATE108" 2>/dev/null | cut -c1-16)"
  fresh108; RBNO108="$(run108c --answer "$a" "$@" --rollback)"
}
rbq108() {   # rbq108 LABEL — the latest rbno108 not confirmed, nothing changed: $P108 serving, the data folder's digest as before, no record with a copy time
  check "$(has "$RBNO108" "$(qtv108 inf108.stopp)$(qtv108 inf108.notconfw)")$(has "$RBNO108" "$(qtv108 inf108.nochg)")|$(rc108)|$(live)|$(data94)|$(rbcopy108)|$(keysum108)|$(sha256sum < "$STATE108" 2>/dev/null | cut -c1-16)" \
        "yesyes|1|$P108|$D94R_108|$RBC0_108|$RKS0_108|$RST0_108" "$1 not confirmed: 'Nothing was changed', exit 1, $P108 serving, the data folder's digest as before, the LK key file and the deploy's state file unchanged, no new rollback record with a copy time"
}
# The held runs (R7:392–409; M8 §2.3): the script waits at a question (or a line) while an ACTION runs — every key a registered
# text. csb1run108 holds at "Type DEPLOY" and records the ACTION's own exit status (NS-B1's plants are fixture writers there:
# 5.18.107's set_config refuses both of Part QF's switches as unmanaged); rbhold108 at "Type ROLLBACK"; pollrun108 at ME-CA1's
# poll line, in --after-only, acting 1 s after it and never acting when the line does not come.
hold108() {   # hold108 LABEL KEY ANSWER [--script S] [--opt OPTION] -- ACTION… — the shared shape; HOLDOUT108 the output, HOLDRC108 ACTION's exit status, HOLDSAW108 yes|no
  local lab="$1" key="$2" ans="$3" scr="$DEPLOY108" opt="" st hf op t; shift 3
  while :; do case "${1:-}" in --script) scr="$2"; shift 2 ;; --opt) opt="$2"; shift 2 ;; --) shift; break ;; *) break ;; esac; done
  t="$(tag106 "$lab")"; st="$R108/logs/stream-$t.txt"; hf="$R108/logs/hold-$t"; rm -f "$hf" "$R108/logs/act-$t.rc" "$R108/logs/saw-$t"; : > "$st"
  ( i=0; while ! grep -qF -- "$key" "$st" 2>/dev/null && [ "$i" -lt 6000 ]; do sleep 0.05; i=$((i+1)); done
    if grep -qF -- "$key" "$st" 2>/dev/null; then : > "$R108/logs/saw-$t"; [ "$key" != "$(qtv108 inf108.mewait)" ] || sleep 1
      "$@" > "$R108/logs/act-$t.txt" 2>&1; echo "$?" > "$R108/logs/act-$t.rc"
    else echo "hold108:$lab:noline" >> "$R104/wait104.fail"; echo noline > "$R108/logs/act-$t.rc"; fi
    : > "$hf" ) & op=$!
  fresh108
  if [ -n "$opt" ]; then HOLDOUT108="$(R108_STREAM="$st" run108c --answer "$ans" --hold "$hf" --script "$scr" "$opt")"
  else HOLDOUT108="$(R108_STREAM="$st" run108c --answer "$ans" --hold "$hf" --script "$scr")"; fi
  wait "$op" 2>/dev/null
  HOLDRC108="$(cat "$R108/logs/act-$t.rc" 2>/dev/null)"; HOLDSAW108="$( [ -e "$R108/logs/saw-$t" ] && echo yes || echo no)"
}
csb1run108() { local lab="$1" scr="$2"; shift 2; [ "${1:-}" = -- ] && shift; hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY --script "$scr" -- "$@"; }       # csb1run108 LABEL SCRIPT -- ACTION…
rbhold108() { local lab="$1" ans="$2"; shift 2; [ "${1:-}" = -- ] && shift; hold108 "$lab" "$(qtv108 inf108.typerb)" "$ans" --opt --rollback -- "$@"; }     # rbhold108 LABEL ANSWER -- ACTION…
pollrun108() { local lab="$1" scr="$2"; shift 2; [ "${1:-}" = -- ] && shift; hold108 "$lab" "$(qtv108 inf108.mewait)" '' --script "$scr" --opt --after-only -- "$@"; }   # pollrun108 LABEL SCRIPT -- ACTION…
# A13's and R18's lines (design §B.10; M8 §6): every deploy-mode run keeps A13's four "retry job … | locks=" lines and its
# verdict, and every run R18's lines, in $R108/a13/<case> and $R108/r18/<case> — run108 and run_line108c keep them by run
# ("run-<tag>"), a case may keep them again under its own name. FOR READING ONLY: no case is ever re-run, a locks=dropped is
# a FAIL of its case, and the rehearsal runs alone (known limit 6); the kept lines say at once what such a FAIL met.
a13keep108() {   # a13keep108 CASE OUTPUT — prints held (four lines, none dropped, A13 ok), dropped (a locks=dropped among them), stopped (A13's NO-GO), partial, or none (A13 not reached)
  local f l n v w
  l="$(grep -F -A3 -- "$(qtv108 inf108.a13line)" <<<"$2" | head -4)"
  [ -n "$l" ] || { echo none; return 0; }
  n="$(grep -c . <<<"$l")"
  if grep -qF -- "$(qtv108 inf108.okp)$(qtv108 inf108.a13ok)" <<<"$2"; then v=ok; elif grep -qF -- "$(qtv108 inf108.a13no)" <<<"$2"; then v=nogo; else v=none; fi
  if grep -qF -- "$(qtv108 inf108.locksdrop)" <<<"$l"; then w=dropped; elif [ "$n" != 4 ]; then w=partial; elif [ "$v" = ok ]; then w=held; else w=stopped; fi
  f="$R108/a13/$(tag106 "$1")"
  { printf '%s\n' "$l"; echo "verdict=$v"; [ "$v" != nogo ] || grep -F -- "$(qtv108 inf108.a13no)" <<<"$2" | head -1 | cut -c1-400; echo "reading=$w"; } > "$f"
  echo "$w"
}
r18keep108() {   # r18keep108 CASE OUTPUT — R18's ok, FAIL and note lines kept; prints held (its ok on the throwaway layouts, none dropped), dropped, bad, or none
  local f l w
  l="$(grep -F -e "$(qtv108 inf108.okp)$(qtv108 inf108.r18sp)" -e "$(qtv108 inf108.failp)$(qtv108 inf108.r18sp)" -e "$(qtv108 inf108.notep)$(qtv108 inf108.r18sp)" <<<"$2")"
  [ -n "$l" ] || { echo none; return 0; }
  if grep -qF -- "$(qtv108 inf108.locksdrop)" <<<"$l"; then w=dropped
  elif grep -qF -- "$(qtv108 inf108.failp)$(qtv108 inf108.r18sp)" <<<"$l"; then w=bad
  elif grep -qF -- "$(qtv108 inf108.okp)$(qtv108 inf108.r18ok)" <<<"$l"; then w=held
  else w=none; fi
  f="$R108/r18/$(tag106 "$1")"; { printf '%s\n' "$l" | cut -c1-400; echo "reading=$w"; } > "$f"
  echo "$w"
}
a13sum108() { grep -lx 'reading=dropped' "$R108/a13"/* 2>/dev/null | grep -c . | tr -d ' '; }   # how many kept A13 readings met locks=dropped (108-10)
r18sum108() { grep -lx 'reading=dropped' "$R108/r18"/* 2>/dev/null | grep -c . | tr -d ' '; }   # how many kept R18 readings met locks=dropped (108-10)
# dredeploy108 LABEL — a --redeploy after a rollback, DEPLOY typed, under the clock (R7:1753–1762 one release on; M8 §2.2; design
# §F's S1′): PASSED, $P108 serving, every file as the pin has it, its state file's REDEPLOY 1; MG-G1 present and whole (no
# first apply: QD5 retired 5.18.107's "applied by an earlier deploy" note and 092's negative control), MG-CA1 one fresh-copy
# reading, NS-G1 ok on Part QF's two switches with K's, Q's and W.1's reported, NS-B1 ok once DEPLOY is typed, R7 the
# ledger's last row the same, LK-CA2 exact. DRD108 its output, DRDT108 its tag.
dredeploy108() {
  fresh108; DRD108="$(run108c --answer DEPLOY --redeploy)"; DRDT108="$(last108)"
  check "$(verd108 "$DRD108")|$(rc108)|$(went108 "$DRD108")|$(live)|$(installed108 "$P108F")|$(sget108 "$STATE108" REDEPLOY)" \
        "PASSED|0|yesyes|$P108|0|1" "$1 the --redeploy, DEPLOY typed, under the clock: PASSED, $P108 serving, every file installed as the pin has it, its state file's REDEPLOY 1"
  check "$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.mgg1ok)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.mgca1ok)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.nsg1)$(qtv108 inf108.nsok)")|$(has "$DRD108" "$(qtv108 inf108.notep)$(qtv108 inf108.nsg1)$(qtv108 inf108.nsfnote)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.nsb1)$(qtv108 inf108.nsok)$(qtv108 inf108.nsb1tail)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.r7id)$(qtv108 inf108.dbthe)$(qtv108 inf108.r7when)$(qtv108 inf108.dbjok)")|$(has "$DRD108" "$(qtv108 inf108.okp)$(qtv108 inf108.lkca2)$(qtv108 inf108.scunch)$(qtv108 inf108.acrosscopy)")" \
        "yes|yes|yes|yes|yes|yes|yes" \
    "$1' MG-G1 092 present and whole; MG-CA1 whole on one fresh copy; NS-G1 Part QF's two switches off in all four places, K's, Q's and W.1's reported; NS-B1 the same after DEPLOY; R7 the ledger's last row the same; LK-CA2 every _schema_checks row unchanged"
}
# v1run108 LABEL [SCRIPT] [--redeploy] — a deploy (or a --redeploy) whose V1 redirects (M8 §2.2; map-cases 8n): .redirect108
# armed at the DEPLOY hold (csb1run108's shape: before the copy the installed manifest is 5.18.107's, so nothing redirects
# earlier), then V1 FAIL, ROLLING BACK with every switch kept, RB108's LK-RB1 against the deploy's LK-B1, the stop naming
# $B108, exit 1, H9 spent, $B108 serving; then qcheck106. A weakened copy's output kept apart (mutants/). GUARD is not
# reached (M8 §5.2). The not-verified forms (8n′, 8o) arm .rbfail108 as well and are the cases' own (armrb108).
v1run108() {
  local lab="$1" scr="" opt=""; shift
  while [ $# -gt 0 ]; do case "$1" in --redeploy) opt=--redeploy ;; *) scr="$1" ;; esac; shift; done
  if [ -n "$scr" ] && [ -n "$opt" ]; then R108_MUTANT_OUT=1 hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY --script "$scr" --opt "$opt" -- arm108
  elif [ -n "$scr" ]; then R108_MUTANT_OUT=1 hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY --script "$scr" -- arm108
  elif [ -n "$opt" ]; then hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY --opt "$opt" -- arm108
  else hold108 "$lab" "$(qtv108 inf108.typedeploy)" DEPLOY -- arm108; fi
  V1RD108="$HOLDOUT108"; V1RDT108="$(last108)"
  check "$HOLDSAW108|$HOLDRC108|$(has "$V1RD108" "$(qtv108 inf108.failp)$(qtv108 inf108.v1fail)")|$(has "$V1RD108" "$(qtv108 inf108.rollhd)$BV108$(qtv108 inf108.rolltail)")|$(has "$V1RD108" "$(qtv108 inf108.okp)$(qtv108 inf108.lkrb1ok)$(qtv108 inf108.lkrb1v1)")|$(has "$V1RD108" "$(qtv108 inf108.stopp)$(qtv108 inf108.v1stop)$B108$(qtv108 inf108.v1stop2)$BV108")|$(rc108)|$(spent99 .redirect108)|$(live)" \
        "yes|0|yes|yes|yes|yes|1|spent|$B108" \
    "$lab V1 through H9 (.redirect108 armed at the DEPLOY hold): the sign-in page redirects once after the copy — V1 FAIL, ROLLING BACK with every switch kept (K, Q and W.1 as found, $BV108's own; Part QF read off stage A to the copy), LK-RB1 against the deploy's LK-B1, the stop naming $B108; exit 1, H9 spent, $B108 serving"
  qcheck106 "$lab q"   # V1's automatic rollback copied (RB_COPY_AT): the --check A14 asks for before any later deploy-mode run
}

# ── 108-infra e — what the chain leaves behind, before 108 touches a stand-in (R7:410–434's shape; M8 §1.2): 107-10f's leftover
# reading is cut with 107-10, so it is made here — no trigger of the chain's or 107's armed (LEFT107), no index lock, no
# weakened copy left — by name, every scripts/.NAME.sh but the quarantine's .qpin.sh (review 4, S-1), and none of 5.18.107's
# script newer than it; each its control a copy planted, counted (1) and removed. LEFT108 is LEFT107's
# reading and 108's own triggers beside it, so it holds every one LEFT107 does (108-10f). The counters of 107's two docker
# hooks are read here: neither fires under 108 (design §B.6), asserted at 108-10 against these. ──
LEFT108() {   # LEFT108 — the chain's, 107's and this release's triggers still armed, comma-joined, or none
  local f out="" l7
  l7="$(LEFT107)"; [ "$l7" = none ] || out=",$l7"
  for f in "$SB/web/.redirect108" "$SB/.rbfail108" "$SB/.rbfail108.seen" "$SB/.dhfail108" "$SB/.sc108touch"; do
    [ -e "$f" ] && out="$out,${f#$SB/}"
  done
  [ -n "${DHB108:-}" ] && [ -e "$DHB108/.rh108-dhfail-blocker" ] && out="$out,dhfail108-blocker"
  echo "${out#,}" | sed 's/^$/none/'
}
WC0_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY107" 2>/dev/null | grep -c .)"
WN0_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"   # review 4, S-1: by name, as wleft108 (part 5) reads them — DEPLOY107's mtime is the 107 chain's last typed checkout (107-9a's --redeploy), so a copy 107-1…107-8 left is older than it and -newer cannot see it
cp "$DEPLOY107" "$REPO/scripts/.zz108ctl.sh"; WC1_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY107" 2>/dev/null | grep -c .)"; WN1_108="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"; rm -f "$REPO/scripts/.zz108ctl.sh"
check "$(LEFT108)|$WN0_108:$(( WN1_108 - WN0_108 )):$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)|$WC0_108:$WC1_108:$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY107" 2>/dev/null | grep -c .)|$( [ -f "$SB/boot107.fired" ] && [ -f "$SB/rbfail107.fired" ] && echo counters)" "none|0:1:0|0:1:0|counters" \
  "108-infra e nothing the chain armed is left armed (107-10f's reading, cut with 107-10, made here): no trigger, no index lock, no weakened copy left in the clone — by name, every scripts/.NAME.sh but the quarantine's .qpin.sh (wleft108's reading, written here because part 5 defines it; review 4, S-1: DEPLOY107's mtime is the 107 chain's last typed checkout, so a copy 107-1…107-8 left is older than it), and none newer than 5.18.107's script — each its control a copy planted and counted (1), then removed; 107's two docker counters read ($BF0_108 and $RF0_108 line(s)) for 108-10"

# ── 108-infra f — the stand-in web server still on the rehearsal's clock (M8 §1.2: 107-infra f's relaunch, carried; design
# header): one server for the stand-in's port, run with opcache off and the clock's preload, its PHP time and SQLite time
# within 2 s of the clock — the clock days ahead of the wall clock, so "near" is the clock's and never the kernel's. A
# restored shell's server (devres108) is re-spawned with its own environment, so the same reading holds there. ──
WSP108="$(pgrep -f -- "-S 127.0.0.1:$WPORT -t $SB/web" 2>/dev/null)"; WSN108="$(grep -c . <<<"$WSP108")"; WSP108="$(head -n1 <<<"$WSP108")"
C1_108="$(cpr107)"; F1_108="$(fnow104)"; W1_108="$(date -u +%s)"
check "$WSN108|$(tr '\0' '\n' < "/proc/${WSP108:-0}/cmdline" 2>/dev/null | grep -cxF 'opcache.enable=0')|$(tr '\0' '\n' < "/proc/${WSP108:-0}/environ" 2>/dev/null | grep -cxF "LD_PRELOAD=$CLKPRE104")|$(tr '\0' '\n' < "/proc/${WSP108:-0}/environ" 2>/dev/null | grep -cxF "RH104_CLOCK_FILE=$CLKF104")|$(nr106 "${C1_108%% *}" "$F1_108")|$(nr106 "${C1_108##* }" "$F1_108")|$( [ $(( F1_108 - W1_108 )) -ge 3600 ] && echo ahead)|$(pubget page=rh107b_probe)|$(standin_page customer_login)" \
      "1|1|1|1|near|near|ahead|rh107-boot-hooks-ready|200" \
  "108-infra f the stand-in web server carried on the rehearsal's clock: one server, opcache off, the clock's preload and file in its environment; its PHP time and SQLite time within 2 s of the clock, $(( (F1_108 - W1_108) / 86400 )) day(s) ahead of the wall clock; the sign-in page answers 200"

# ── 108-infra g — W.8 carried (R7:486–512's reading, no edit: 107-infra g applied it in either shell): the stand-in docker's
# fixed line once and the old one nowhere, and -u runs with the container's PATH. ──
check "$(grep -cF -- "--clear-groups -- env PATH=$W8P107); fi" "$SB/bin/docker")|$(grep -cF -- "--clear-groups --); fi" "$SB/bin/docker")|$(env PATH="$SB/bin:$PATH" bash "$SB/bin/docker" exec -u 1000:1000 ucrm printenv PATH 2>/dev/null)" \
      "1|0|$W8P107" "108-infra g W.8 carried: the stand-in docker's -u line in its fixed form once, the old form nowhere, and -u runs with the container's PATH"

# ── 108-infra h — the boots and the hooks (design §B.6; M8 §2.3, §2.4). No .boot108: 5.18.108 has no first apply (QD5), and
# 107's .boot107 and .rbfail107 never fire under it (their counters read at 108-infra e, asserted at 108-10). ──
# boot108 LABEL — one boot of the installed store, under the clock: $H107/boot.php is generic (R7:514–520), so this is
# boot107 writing to $R108/boot (M8 §2.3), its own counter on disk (a boot inside $( … ) still numbers its file).
boot108() {
  local o n; n=$(( $(cat "$R108/boot/.n" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$R108/boot/.n"
  o="$(cd "$H108/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" "$PHPBIN" -d log_errors=0 "$H107/boot.php" "$PD" "$DATA" 2>&1)"
  printf '%s\n' "$o" > "$R108/boot/boot108-$n-$(tag106 "$1").out"
  case "$o" in booted) echo booted ;; *) echo "notbooted:$(head -c 80 <<<"$o" | tr -c 'A-Za-z0-9 :._-' '_')" ;; esac
}
# The triggers' own arming (each a file the stand-in spends; LEFT108 lists any left) and the blocker's removal.
arm108() { printf 'x\n' > "$SB/web/.redirect108"; chmod 644 "$SB/web/.redirect108"; }   # arm108 — H9 (no lock half in 108: review 4, S-5)
armrb108() { rm -f "$SB/.rbfail108.seen"; : > "$SB/.rbfail108"; }    # H7: the next rollback's record read wrong once
armdh108() { : > "$SB/.dhfail108"; }                                   # H8: deploy-hybrid's copy stopped before its record
armsc108() { : > "$SB/.sc108touch"; }                                  # H10: a _schema_checks row at stamp_copy's touch
DHB108="$PD/$(tr ' ' '\n' <<<"$ADDED108" | grep . | grep -v '^tests/' | head -1)"   # H8's blocker: a folder where the release adds its first library (5.18.91's 1ad)
dhunblock108() {   # dhunblock108 — H8's blocker removed where it is the hook's own (only its marker inside): removed, absent, or other (never touched)
  if [ -f "$DHB108/.rh108-dhfail-blocker" ] && [ -d "$DHB108" ] && [ "$(ls -A "$DHB108")" = ".rh108-dhfail-blocker" ]; then rm -rf "$DHB108"; echo removed
  elif [ -e "$DHB108" ]; then echo other; else echo absent; fi
}
DC108="$IN_CONTAINER/.deployed-commit"
# H7 and H8, in the stand-in docker (M8 §2.4), after .rbfail107's block, before `row() { grep "^$1|" `. H7 (.rbfail108): a
# rollback's record read wrong once — a read naming $P108 seen, then one naming $P107 answers 0000000, once (map-cases 8n′,
# 8o). H8 (.dhfail108, design §B.6, on 5.18.91's rc=2 precedent): at deploy-hybrid's own read of the /data mount — the exact
# call, and only when the docker's parent command line names deploy-hybrid.sh without --check (stage A's "--check says"
# runs deploy-hybrid.sh --check: marked dhcheck and passed through) — one folder made where the release adds its first
# library, so the copy's tar fails on that one file and deploy-hybrid (set -euo pipefail) stops before it writes the record
# (map-cases 5h). Consumed; counted; the blocker holds only its marker.
cat > "$SB/docker108.hook" <<'HOOK'
# ── 5.18.108's rehearsal: H7 (.rbfail108, a rollback's record read wrong once) and H8 (.dhfail108, deploy-hybrid's copy stopped before its record) ──
if [ "$*" = "exec ucrm cat @DC@" ] && [ -f "@SB@/.rbfail108" ]; then
  _rh_r8="$(tail -n1 "@PD@/.deployed-commit" 2>/dev/null | tr -cd '0-9a-f')"
  if [ "$_rh_r8" = "@P108@" ]; then : > "@SB@/.rbfail108.seen"
  elif [ "$_rh_r8" = "@P107@" ] && [ -f "@SB@/.rbfail108.seen" ]; then rm -f "@SB@/.rbfail108" "@SB@/.rbfail108.seen"; echo fired >> "@SB@/rbfail108.fired"; echo 0000000; exit 0; fi
fi
if [ "${1:-}" = inspect ] && [ -f "@SB@/.dhfail108" ] && [ "$*" = 'inspect ucrm --format {{range .Mounts}}{{if eq .Destination "/data"}}{{.Source}}{{end}}{{end}}' ]; then
  case "$(ps -o args= -p "$PPID" 2>/dev/null)" in
    *deploy-hybrid.sh\ --check*) echo dhcheck >> "@SB@/dhfail108.passed" ;;
    *deploy-hybrid.sh*) rm -f "@SB@/.dhfail108"; mkdir -p "@BLOCK@" && : > "@BLOCK@/.rh108-dhfail-blocker"; echo fired >> "@SB@/dhfail108.fired" ;;
    *) echo notdh >> "@SB@/dhfail108.passed" ;;
  esac
fi
HOOK
python3 -I - "$SB/bin/docker" "$SB/docker108.hook" "$SB" "$PD" "$P108" "$P107" "$DHB108" "$DC108" <<'PY' || echo "fakedocker:hook108" >> "$SB/anchor-missing"
import sys
p, hook, sb, pd, p108, p107, block, dc = sys.argv[1:9]
assert p108 and p107 and p108 != p107 and all(c in '0123456789abcdef' for c in p108 + p107), (p108, p107)
for v in (sb, pd, block, dc):
    assert v.startswith('/') and '"' not in v and "'" not in v and '@' not in v and ' ' not in v, v
assert block.startswith(pd + '/') and block != pd + '/', 'the blocker is not a file of the plugin folder'
s = open(p).read()
h = (open(hook).read().replace('@SB@', sb).replace('@PD@', pd).replace('@P108@', p108).replace('@P107@', p107)
     .replace('@BLOCK@', block).replace('@DC@', dc))
assert '@' not in h, 'a placeholder left'
lines = s.split('\n')
at = [i for i, l in enumerate(lines) if l.startswith('row() { grep "^$1|" ')]
assert len(at) == 1, len(at)
assert s.count('.rbfail108') == 0 and s.count('.dhfail108') == 0 and s.count('.rbfail107') == 5 and s.count('.boot107') == 2, (s.count('.rbfail107'), s.count('.boot107'))
lines[at[0]:at[0]] = h.rstrip('\n').split('\n')
s2 = '\n'.join(lines)
assert len(s2) == len(s) + len(h.rstrip('\n')) + 1
assert s2.count('.rbfail108') == h.count('.rbfail108') == 6 and s2.count('.dhfail108') == h.count('.dhfail108') == 3 and s2.count('row() { grep "^$1|" ') == 1
assert s2.count('.rbfail107') == 5 and s2.count('.boot107') == 2, 'the 107 hooks changed'
assert s2.rindex('.rbfail107') < s2.index('.rbfail108') < s2.index('.dhfail108') < s2.index('row() { grep "^$1|" '), 'order'
open(p, 'w').write(s2)
PY
rm -f "$SB/docker108.hook"; : > "$SB/rbfail108.fired"; : > "$SB/dhfail108.fired"; : > "$SB/dhfail108.passed"
# H7's control (R7:614–622's shape): unarmed the record read truly; armed, a read naming $P108 then one naming $P107 answers
# 0000000 once, then the record again; .boot107 and .rbfail107 never fire; the record put back.
cp -p "$PD/.deployed-commit" "$SB/dc108.kept"
H7A_108="$(dk104 exec ucrm cat "$DC108" | tail -n1)"
armrb108; printf '%s\n' "$P108" > "$PD/.deployed-commit"
H7B_108="$(dk104 exec ucrm cat "$DC108" | tail -n1):$( [ -f "$SB/.rbfail108.seen" ] && echo seen)"
printf '%s\n' "$P107" > "$PD/.deployed-commit"; H7C_108="$(dk104 exec ucrm cat "$DC108" | tail -n1)"; H7D_108="$(dk104 exec ucrm cat "$DC108" | tail -n1)"
cp -p "$SB/dc108.kept" "$PD/.deployed-commit"; rm -f "$SB/dc108.kept" "$SB/.rbfail108" "$SB/.rbfail108.seen"
check "$(bash -n "$SB/bin/docker" && echo parses)|$H7A_108|$H7B_108|$H7C_108|$H7D_108|$(grep -c . "$SB/rbfail108.fired")|$(( $(n103 "$(grep -c . "$SB/boot107.fired")") - BF0_108 )):$(( $(n103 "$(grep -c . "$SB/rbfail107.fired")") - RF0_108 ))|$(live)" \
      "parses|$P107|$P108:seen|0000000|$P107|1|0:0|$P107" \
  "108-infra h H7 in the stand-in docker: unarmed, the record read truly; .rbfail108 armed, a read naming $P108 then one naming $P107 answers 0000000 once, then the record again; 107's .boot107 and .rbfail107 never fire; the record put back"
: > "$SB/rbfail108.fired"
# H8's control: the mount read unarmed from deploy-hybrid (nothing made); armed, from deploy-hybrid.sh --check (passed,
# dhcheck, still armed), from this rehearsal itself (passed, notdh, still armed), from deploy-hybrid's deploy (the blocker
# made once, spent); every read answers the mount; the blocker removed; and deploy-hybrid's own text as the hook relies on it:
# the read once, in that form, and under set -euo pipefail the record written after the copy's tar.
DHF108='{{range .Mounts}}{{if eq .Destination "/data"}}{{.Source}}{{end}}{{end}}'
dhrun108() { bash -c 'exec -a "$3" bash -c '\''env PATH="$1/bin:$PATH" bash "$1/bin/docker" inspect ucrm --format "$2" | head -1'\'' _ "$1" "$2"' _ "$SB" "$DHF108" "$1" 2>/dev/null; }   # dhrun108 ARGV0 — the mount read from a process whose command line begins ARGV0
DHO108="$(python3 -I - "$REPO/scripts/deploy-hybrid.sh" <<'PY' 2>/dev/null
import sys
s = open(sys.argv[1], encoding='utf-8').read()
a, b, c = 'set -euo pipefail\n', '  | tar -C "$DEST" --no-overwrite-dir -xf -\n', 'echo "$HEAD" > "$DEST/.deployed-commit"\n'
print('ordered' if all(s.count(x) == 1 for x in (a, b, c)) and s.index(a) < s.index(b) < s.index(c) else 'unread')
PY
)"
H8A_108="$(dhrun108 'bash scripts/deploy-hybrid.sh')|$(grep -c . "$SB/dhfail108.fired")|$( [ -e "$DHB108" ] && echo blocked || echo absent)"
armdh108
H8B_108="$(dhrun108 'bash scripts/deploy-hybrid.sh --check')|$(grep -cx dhcheck "$SB/dhfail108.passed")|$( [ -e "$SB/.dhfail108" ] && echo unspent || echo spent)|$( [ -e "$DHB108" ] && echo blocked || echo absent)"
H8C_108="$(dk104 inspect ucrm --format "$DHF108")|$(grep -cx notdh "$SB/dhfail108.passed")|$( [ -e "$SB/.dhfail108" ] && echo unspent || echo spent)"
H8D_108="$(dhrun108 'bash scripts/deploy-hybrid.sh')|$(grep -c . "$SB/dhfail108.fired")|$( [ -e "$SB/.dhfail108" ] && echo unspent || echo spent)|$( [ -f "$DHB108/.rh108-dhfail-blocker" ] && echo blocked || echo absent)"
H8E_108="$(dhunblock108)|$( [ -e "$DHB108" ] && echo blocked || echo absent)"
rm -f "$SB/.dhfail108"
check "$H8A_108|$H8B_108|$H8C_108|$H8D_108|$H8E_108|$(left108)|$(grep -cF -- "--format '$DHF108'" "$REPO/scripts/deploy-hybrid.sh")|$DHO108" \
      "$MOUNT|0|absent|$MOUNT|1|unspent|absent|$MOUNT|1|unspent|$MOUNT|1|spent|blocked|removed|absent|0|1|ordered" \
  "108-infra h H8 in the stand-in docker: unarmed, deploy-hybrid's mount read makes nothing; .dhfail108 armed, the read from deploy-hybrid.sh --check and from this rehearsal passes (still armed), from deploy-hybrid's deploy it makes one folder at ${DHB108#$PD/} and is spent — every read answering the mount; the folder removed, none of $V108's files on disk; deploy-hybrid writes its record after the copy's tar, under set -euo pipefail"
: > "$SB/dhfail108.fired"; : > "$SB/dhfail108.passed"
# H9 — .redirect108 (M8 §2.4; R7:640–663's shape): a probe page, and a 302 on the sign-in page only while the installed
# manifest says 5.18.108 and the trigger can be spent — after the deploy's copy, since V1 probes later. No .redirect108lock
# half (review 4, S-5; design §B.6): 106's index lock (106-7e: the put-back's own checkout made to refuse) is needed by no
# case of 108's — 8n′ and 8o arm H7 — and the stand-in, run as uid 1000, could not create it in the root-owned clone's .git
# without 106's chmod o+w (v1run106), so its firing could never be shown; the insertion is asserted to name no index lock,
# and lock106's 'absent' at 108-10f has its own planted control. Inserted after .redirect107's line, before
# `$page = …`; 107's stays unarmed (its manifest is the baseline now). The script's V1 is that GET, following (inf108.v1get).
PB0_108="$(pubget page=rh108_probe | grep -c 'rh108-triggers-ready')"
python3 -I - "$SB/web/public.php" "$V108" "$REPO" <<'PY' || echo "standin:triggers108" >> "$SB/anchor-missing"
import sys
p, v108, repo = sys.argv[1:4]
assert v108 and repo.startswith('/') and "'" not in repo and '\\' not in repo, (v108, repo)
s = open(p).read()
old = "$page = $_GET['page'] ?? '';\n"
lk = repo + "/.git/index.lock"
assert s.count(old) == 1 and s.count('redirect108') == 0 and s.count('rh108_probe') == 0 and s.count("'.redirect107'") == 1 and s.count('rh107_probe') == 1, (s.count(old), s.count('redirect108'), s.count("'.redirect107'"))
new = ("if (($_GET['page'] ?? '') === 'rh108_probe') { echo 'rh108-triggers-ready'; exit; }\n"
       "if (($_GET['page'] ?? '') === 'customer_login' && !isset($_GET['rh108v1']) && strpos((string)@file_get_contents($root . '/manifest.json'), '\"" + v108 + "\"') !== false && $spend('.redirect108')) { header('Location: ?page=customer_login&rh108v1=1', true, 302); exit; }\n")
s2 = s.replace(old, new + old, 1)
assert s2.count("'.redirect108'") == 1 and s2.count("'.redirect108lock'") == 0 and s2.count('rh108_probe') == 1 and s2.count(old) == 1 and len(s2) == len(s) + len(new)
assert s2.count(lk) == s.count(lk) and s2.index("'.redirect107'") < s2.index("'.redirect108'") < s2.index(old), 'order'
open(p, 'w').write(s2)
PY
for i in $(seq 1 60); do grep -q 'rh108-triggers-ready' <<<"$(pubget page=rh108_probe)" && break; sleep 0.1; done   # PHP re-reads the edited file (opcache off)
arm108
TR108="$(v1read102)|$( [ -e "$SB/web/.redirect108" ] && echo unspent || echo spent)"
rm -f "$SB/web/.redirect108"
check "$PB0_108|$(pubget page=rh108_probe)|$( [ "$(inst_ver)" != "$V108" ] && echo not108)|$TR108|$(grep -cF "'.redirect108lock'" "$SB/web/public.php"):$(grep -cF "'.redirect107lock'" "$SB/web/public.php")|$(standin_page customer_login)" "0|rh108-triggers-ready|not108|200:0|unspent|0:1|200" \
  "108-infra h H9 the stand-in carries .redirect108 (its probe answers, as it did not before the edit): armed while $(inst_ver)'s manifest is installed, the sign-in page does not redirect (200:0) and it is not spent — it fires only once $V108 is installed (8n arms it at its moment); the stand-in holds no .redirect108lock half (0), 107's half still there (1, the reading's control) — review 4, S-5; design §B.6"
# H10 — .sc108touch (design §B.6; map-cases 4f): at stamp_copy's touch, inside the date folder's RH106_TOUCH branch after H2,
# one _schema_checks row added through rh108-seed.php's sc_add (the pin's classes, as the store's user, under the clock, its
# keep in KEEP108), consumed, counted, its answer to a file; then the touch stamps as before. The script's stamp_copy is that
# touch (inf108.stamptouch).
cat > "$SB/touch108.hook" <<'HOOK'
  if [ -f "@SB@/.sc108touch" ]; then
    rm -f "@SB@/.sc108touch"
    _rh_v8="@H108@/v/sc108-vault.json"; rm -f "$_rh_v8"
    if [ -f "@VAULT@" ]; then cp "@VAULT@" "$_rh_v8"; else printf '{}\n' > "$_rh_v8"; fi
    chown 1000:1000 "$_rh_v8"; chmod 600 "$_rh_v8"
    ( cd "@H108@/v" && setpriv --reuid 1000 --regid 1000 --clear-groups -- env DN_VAULT_FILE="$_rh_v8" RH108_RANGE="@RANGE@" LD_PRELOAD="@CLKPRE@" RH104_CLOCK_FILE="@CLKF@" http_proxy= https_proxy= HTTP_PROXY= HTTPS_PROXY= NO_PROXY='*' "@PHP@" -d log_errors=0 "@H108@/rh108-seed.php" "@ROOT@" "@DATA@" '[{"op":"sc_add","keep":"@KEEP@","tag":"sc108touch"}]'; echo ) >> "@R108@/boot/sc108touch.out" 2>> "@H108@/v/sc108touch.err"
    rm -f "$_rh_v8"
    echo fired >> "@SB@/sc108touch.fired"
  fi
HOOK
python3 -I - "$SB/datebin/touch" "$SB/touch108.hook" "$SB" "$H108" "$VAULT" "${PR108#+}" "$CLKPRE104" "$CLKF104" "$PHPBIN" "$(pinroot108)" "$DATA" "$KEEP108" "$R108" <<'PY' || echo "datebin:touch108" >> "$SB/anchor-missing"
import sys
p, hook, sb, h108, vault, rng, clkpre, clkf, php, root, data, keep, r108 = sys.argv[1:14]
for v in (sb, h108, vault, clkpre, clkf, php, root, data, keep, r108):
    assert v.startswith('/') and '"' not in v and "'" not in v and '@' not in v, v
assert rng.isdigit() and len(rng) == 10, rng
s = open(p).read()
h = (open(hook).read().replace('@SB@', sb).replace('@H108@', h108).replace('@VAULT@', vault).replace('@RANGE@', rng)
     .replace('@CLKPRE@', clkpre).replace('@CLKF@', clkf).replace('@PHP@', php).replace('@ROOT@', root)
     .replace('@DATA@', data).replace('@KEEP@', keep).replace('@R108@', r108))
assert '@' not in h, 'a placeholder left'
branch = 'if [ -n "${RH106_TOUCH:-}" ] && [ "${1:-}" = -c ] && [ "$#" -ge 2 ]; then\n'
anchor = '  for a in "${@:2}"; do case "$a" in -*) exec '
assert s.count(branch) == 1 and s.count(anchor) == 1 and s.count('.sc108touch') == 0, (s.count(branch), s.count(anchor), s.count('.sc108touch'))
assert s.count('.plant092touch107') == 2 and s.count('.alter092touch107') == 2, 'H2 is not in place'
assert s.index(branch) < s.index('.plant092touch107') < s.index('.alter092touch107') < s.index(anchor), 'order before'
i = s.index(anchor)
s2 = s[:i] + h + s[i:]
assert len(s2) == len(s) + len(h) and s2.count('.sc108touch') == h.count('.sc108touch') == 2 and s2.count(anchor) == 1 and s2.count(branch) == 1
assert s2.rindex('.alter092touch107') < s2.index('.sc108touch') < s2.index(anchor), 'order after'
open(p, 'w').write(s2)
PY
rm -f "$SB/touch108.hook"; : > "$SB/sc108touch.fired"; : > "$R108/boot/sc108touch.out"
# H2's .alter092touch107, its control inverted (design §B.6; M8 §2.4): 5.18.107's 092 is on disk now (107-infra h read nofile
# under 5.18.106), so the trigger lands — one comment line appended to the installed 092, spent, no boot, the clock unmoved
# — and the file is put back at the pin's bytes. It is 4c′'s plant.
P092_108="$PD/migrations/092_wa_no_ai.sql"; TCF108="$H108/touch.ctl"; : > "$TCF108"
AF0_108="$(n103 "$(grep -c . "$SB/alter092touch107.fired" 2>/dev/null)")"; PF1_108="$(n103 "$(grep -c . "$SB/plant092touch107.fired" 2>/dev/null)")"
H2S0_108="$(sha256sum < "$P092_108" 2>/dev/null | cut -c1-64)"; H2L0_108="$(n103 "$(wc -l < "$P092_108" 2>/dev/null | tr -d ' ')")"; H2O0_108="$(head -n1 "$CLKF104")"
cp -p "$P092_108" "$SB/a092.kept108"
: > "$SB/.alter092touch107"
env PATH="$SB/datebin:$PATH" RH106_TOUCH=1 LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" touch -c "$TCF108"
H2A_108="$(( $(n103 "$(grep -c . "$SB/alter092touch107.fired")") - AF0_108 ))|$(tail -n1 "$SB/alter092touch107.fired")|$( [ -e "$SB/.alter092touch107" ] && echo unspent || echo spent)|$( [ "$(sha256sum < "$P092_108" | cut -c1-64)" != "$H2S0_108" ] && echo altered)|$(( $(n103 "$(wc -l < "$P092_108" | tr -d ' ')") - H2L0_108 ))|$(tail -n1 "$P092_108" | grep -c '^-- RH107SECRET-')|$(( $(n103 "$(grep -c . "$SB/plant092touch107.fired")") - PF1_108 ))|$(head -n1 "$CLKF104")"
cp -p "$SB/a092.kept108" "$P092_108"; rm -f "$SB/a092.kept108" "$SB/.alter092touch107"
check "$(bash -n "$SB/datebin/touch" && echo parses)|$H2S0_108|$H2A_108|$(sha256sum < "$P092_108" | cut -c1-64)" \
      "parses|$PIN092SHA108|1|fired|spent|altered|1|1|0|$H2O0_108|$PIN092SHA108" \
  "108-infra h H2's .alter092touch107 with 092 on disk ($V107 serving, its 092 the pin's bytes): it lands at the touch — one comment line appended, recorded fired, spent, no boot, the clock unmoved — and the file is put back at the pin's sha256 (107's control, nofile, inverted)"
# H10's control: unarmed the touch changes nothing; armed, it adds one _schema_checks row through sc_add (kept first), is spent
# and counted; sc_back puts the book back by its logical digest and empties the keep.
SCB0_108="$(bookdig108)"
env PATH="$SB/datebin:$PATH" RH106_TOUCH=1 LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" touch -c "$TCF108"
SCA_108="$(grep -c . "$SB/sc108touch.fired")|$( [ "$(bookdig108)" = "$SCB0_108" ] && echo same)"
armsc108
env PATH="$SB/datebin:$PATH" RH106_TOUCH=1 LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" touch -c "$TCF108"
SC1_108="$(grep . "$R108/boot/sc108touch.out" 2>/dev/null | tail -n1)"
SCB_108="$(grep -c . "$SB/sc108touch.fired")|$( [ -e "$SB/.sc108touch" ] && echo unspent || echo spent)|$(sd108 "$SC1_108" op)|$(sd108 "$SC1_108" kept)|$( [ "$(bookdig108)" != "$SCB0_108" ] && echo changed)|$( [ "$(kept108)" -ge 1 ] && echo kept)"
SC2_108="$(seedk108 "$(pinroot108)" sc_back sc108touch)"
check "$( [ "${#SCB0_108}" = 16 ] && echo read)|$SCA_108|$SCB_108|$(sd108 "$SC2_108" op)|$(sd108 "$SC2_108" since)|$( [ "$(bookdig108)" = "$SCB0_108" ] && echo back)|$(kept108)" \
      "read|0|same|1|spent|sc_add|_schema_checks|changed|kept|sc_back|as-planted|back|0" \
  "108-infra h H10 the date folder's touch: unarmed it changes nothing; .sc108touch armed, it adds one _schema_checks row through rh108-seed.php's sc_add (kept first, as the store's user, under the clock), is spent and counted; sc_back puts the book back (its logical digest) and the keep is empty"
: > "$SB/sc108touch.fired"; : > "$R108/boot/sc108touch.out"; rm -f "$TCF108"
# H11 — plans_500_nth (design §B.12; map-cases 3n): one asserted insertion into the stand-in uCRM's router, before 5.18.102's
# own service-plans answer, after its limits.log line: the Nth service-plans request recorded in requests.log since it was last
# emptied (run108 empties it before every run) answers 500, and only that one; N is a case's, measured from a control run's
# record (ureq108), never typed. 5.18.103's products_500_at is its precedent; plans_500 (every request) is unchanged.
UB0_108="$(u99_state_102)"
python3 -I - "$U99/rh99-ucrm.php" <<'PY' || echo "ucrm108:nth" >> "$SB/anchor-missing"
import sys
p = sys.argv[1]; s = open(p, encoding='utf-8').read()
old = "if ($p === '/service-plans') {\n    if (!empty($st['plans_500']))"
assert s.count(old) == 1, s.count(old)
assert s.count('rh108') == 0 and s.count('plans_500_nth') == 0 and s.count("'/rh103/ping'") == 1
add = r'''// 5.18.108's rehearsal (an asserted insertion before 5.18.102's own service-plans answer; design §B.12): plans_500_nth — the
// ordinal, counted in requests.log (emptied before every run), of the one service-plans request that answers 500: SA-G1's
// rows not read (3n). Its N is measured in the case from a control run's record. plans_500 (every request) is unchanged.
if ($p === '/rh108/ping') $out(['rh108' => 'plans-nth-ready']);
if ($p === '/service-plans' && is_int($st['plans_500_nth'] ?? null)) {
    $n108 = 0; foreach ((array)@file($dir . '/requests.log') as $l108) if (preg_match('#^[A-Z]+ /service-plans[? ]#', (string)$l108)) $n108++;
    if ($n108 === $st['plans_500_nth']) $out(['code' => 500, 'message' => 'Internal Server Error'], 500);
}
'''
s2 = s.replace(old, add + old, 1)
assert s2.count(old) == 1 and s2.count("'/rh108/ping'") == 1 and s2.count('plans_500_nth') == 3 and len(s2) == len(s) + len(add)
assert s2.index("'/rh108/ping'") < s2.index(old) and s2.count("'/rh103/ping'") == 1, 'order'
open(p, 'w', encoding='utf-8').write(s2)
PY
for i in $(seq 1 60); do [ "$(curl -s --noproxy '*' -H "X-Auth-App-Key: $APPKEY99" "$U99_URL/api/v2.1/rh108/ping" 2>/dev/null)" = '{"rh108":"plans-nth-ready"}' ] && break; sleep 0.1; done   # PHP re-reads the edited router
u99sp108() { ug102 -H "X-Auth-App-Key: $APPKEY99" "$U99_URL/api/v2.1/$1?limit=500"; }   # u99sp108 PATH — one list read through the plugin's key: its HTTP code
u99_set 'plans_500_nth=2'; : > "$U99/requests.log"; : > "$U99/limits.log"
UN108="$(u99sp108 service-plans)|$(u99sp108 products)|$(u99sp108 service-plans)|$(u99sp108 service-plans)"
UR108="$(q108 planreq108 "$U99/requests.log" 2>/dev/null)"
u99_set; : > "$U99/requests.log"; : > "$U99/limits.log"
check "$UB0_108|$UN108|$(kv108 "$UR108" n)|$(u99sp108 service-plans)|$(u99sp108 service-plans)|$(u99_state_102)" "base|200|200|500|200|3|200|200|base" \
  "108-infra h H11 the stand-in uCRM learns plans_500_nth: with 2 set, the second service-plans read since the record was emptied answers 500 and the first and third 200, a Products read between them not counted (this rehearsal's reader counts the 3 service-plans requests); with its base state every read 200 again"
: > "$U99/requests.log"; : > "$U99/limits.log"

# ── 108-infra i — the weakened copies of 5.18.108's script (R7:664–704; M8 §2.6): each anchor the script's own text and a
# registered quoted text found once in it (design §B.9 — anc108 records an anchor that is not one), read into a file of its
# own, its replacement beside it; each copy asserts its anchor once, its replacement once, and the result, at
# $REPO/scripts/.NAME.sh; ancc108 is the control of the controls over every anchor set. Its own control: a copy on a
# registered text parses, its anchor gone, its replacement once, and is removed; an unregistered text is named. ──
AN108="$SB/anchors108"; rm -rf "$AN108"; mkdir -p "$AN108"
ancreg108() {   # ancreg108 TEXT — the key of a registered quoted text equal to TEXT and registered at count 1, or unregistered
  local k; for k in ${QTK108[@]+"${QTK108[@]}"}; do [ "${QT108[$k]}" = "$1" ] && [ "${QTN108[$k]}" = 1 ] && { echo "$k"; return 0; }; done
  echo unregistered; return 1
}
anc108() { ancreg108 "$2" >/dev/null || echo "anc108:$1:unregistered" >> "$SB/anchor-missing"; printf '%s' "$2" > "$AN108/$1.a"; printf '%s' "$3" > "$AN108/$1.b"; }   # anc108 KEY "$(qtv108 QKEY)" REPLACEMENT
weak108() {   # weak108 NAME KEY… — a copy of the script in the clone's scripts/ with each KEY's anchor replaced, asserted; prints its path
  local name="$1" k dst="$REPO/scripts/.$1.sh"; shift
  cp "$DEPLOY108" "$dst"
  for k in "$@"; do
    python3 -I - "$dst" "$AN108/$k.a" "$AN108/$k.b" <<'PY' || echo "weak108:$k" >> "$SB/anchor-missing"
import sys
f, fa, fb = sys.argv[1:4]
s = open(f, encoding='utf-8').read(); a = open(fa, encoding='utf-8').read(); b = open(fb, encoding='utf-8').read()
assert a and a != b and s.count(a) == 1, (a[:70], s.count(a))
s2 = s.replace(a, b, 1)
assert s2.count(b) == 1 + s.count(b) and len(s2) == len(s) - len(a) + len(b) and (a in b or s2.count(a) == 0)
open(f, 'w', encoding='utf-8').write(s2)
PY
  done
  bash -n "$dst" 2>/dev/null || echo "weak108:$name:syntax" >> "$SB/anchor-missing"
  # review 1 (P5-1's verdict): a copy that came out byte for byte the script would run as a mutant and prove nothing
  ! cmp -s "$dst" "$DEPLOY108" || echo "weak108:$name:unchanged" >> "$SB/anchor-missing"
  echo "$dst"
}
ancc108() {   # ancc108 — bad|n|keys over every anchor anc108 has set: each the script's own text, found in it once, its replacement different
  python3 -I - "$DEPLOY108" "$AN108" <<'PY'
import os, sys
s = open(sys.argv[1], encoding='utf-8').read(); d = sys.argv[2]
keys = sorted(f[:-2] for f in os.listdir(d) if f.endswith('.a'))
bad = [k for k in keys if (lambda a, b: not a or a == b or s.count(a) != 1)(open(os.path.join(d, k + '.a'), encoding='utf-8').read(), open(os.path.join(d, k + '.b'), encoding='utf-8').read())]
print('%d|%d|%s' % (len(bad), len(keys), ','.join(bad) or '-'))
PY
}
mutant108() {   # mutant108 NAME KEY… -- RUNNER-ARGS… — a weakened copy run once by run108c, its output in MUT108 (kept apart in
                # mutants/), the copy removed after; the caller asserts its case's own observable
  local name="$1" k=() mw; shift
  while [ $# -gt 0 ] && [ "$1" != -- ]; do k+=("$1"); shift; done; [ "${1:-}" = -- ] && shift
  mw="$(weak108 "$name" "${k[@]}")"
  MUT108="$(R108_MUTANT_OUT=1 run108c --script "$mw" "$@")"; MUTT108="$(last108)"; MUTRC108="$(rc108)"
  rm -f "$mw"
}
WK0_108="$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")"
anc108 zz108ctl "$(qtv108 inf108.rolltail)" "RH108SECRET-weak-control"
WKP108="$(weak108 zz108ctl zz108ctl)"
WKR108="$(bash -n "$WKP108" 2>/dev/null && echo parses)|$(grep -cF -- "$(qtv108 inf108.rolltail)" "$WKP108")|$(grep -c 'RH108SECRET-weak-control' "$WKP108")|$(cmp -s "$WKP108" "$DEPLOY108" && echo same || echo weakened)"
rm -f "$WKP108" "$AN108/zz108ctl.a" "$AN108/zz108ctl.b"
check "$( [ "$(ancreg108 "$(qtv108 inf108.rolltail)")" != unregistered ] && echo registered)|$(ancreg108 'RH108SECRET-not-a-registered-text')|$WKR108|$(ancc108)|$(( $(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)") - WK0_108 ))|$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)" \
      "registered|unregistered|parses|0|1|weakened|0|0|-|0|0" \
  "108-infra i the weakened copies: an anchor is a registered text found once (an unregistered one is named); a copy on one parses, its anchor gone and its replacement once, and is removed — no anchor missing, no copy left, no anchor set"

# ── The snapshot S0 and the reset (M8 §2.5; design §F; R7:705–737 one release on). snap108 is taken once, by 108-pre at its
# end: the book with its store row (dsnap104: the data folder and the vault), migration.log and the three config files, and
# the stand-in uCRM's base.json and state.json, which hold the archived plans (design §B.5; 0600 copies, in $R108/snap). ──
SNAP108="$R108/snap/pre"
snap108() {   # snap108 — taken once, at the end of 108-pre
  rm -rf "$SNAP108"; mkdir -p "$SNAP108"; chmod 700 "$SNAP108"; dsnap104 pre108 >/dev/null 2>&1
  local f; for f in "$DATA/migration.log" "$DATA/config.json" "$DATA/kyc_config.json" "$PD/data/config.json" "$U99/base.json" "$U99/state.json"; do
    printf '%s\n' "$f" >> "$SNAP108/paths"
    if [ -e "$f" ]; then cp -p "$f" "$SNAP108/$(sha256sum <<<"$f" | cut -c1-16)"; sha256sum < "$f" | cut -c1-64 >> "$SNAP108/shas"; else echo absent >> "$SNAP108/shas"; fi
  done
}
snapeq108() {   # snapeq108 — same, or the files that differ from the snapshot (by sha256)
  local i=0 f w out=""
  while IFS= read -r f; do i=$((i+1)); w="$(sed -n "${i}p" "$SNAP108/shas")"
    if [ "$w" = absent ]; then [ -e "$f" ] && out="$out,${f##*/}:present"; else [ "$(sha256sum < "$f" 2>/dev/null | cut -c1-64)" = "$w" ] || out="$out,${f##*/}"; fi
  done < "$SNAP108/paths"
  echo "${out#,}" | sed 's/^$/same/'
}
reset108() {   # reset108 LABEL — S0 from anywhere: 5.18.107 installed as Git has it (P107, asserted the script's baseline), the snapshot
               # back (the book by drest104, the files and the stand-in's state by sha256), keep entries a case left superseded by the
               # snapshot (moved aside, said), the deploy's records moved aside, the quarantine's --check; then a --check of the script:
               # the record names $P107, 092 on disk at the pin's sha256, the snapshot's files, the stand-in at its base, no trigger
               # left; MG-G1 present and whole, NS-G1 ok, SA's notes as the snapshot's plans give them (ids read from its base.json,
               # never typed), and GO with nothing changed. RESET108_OUT the --check's output
  local lab="$1" i f o dr kp d sa sae tids
  [ -s "$SNAP108/paths" ] || { check "nosnap" "snap108" "$lab reset108: 108-pre's snapshot is taken first"; return 1; }
  [ "$P107" = "$B108" ] || { check "P107:$P107" "B108:$B108" "$lab reset108 installs the script's baseline, the chain's P107"; return 1; }
  install_commit "$P107" >/dev/null 2>&1; chown -R 1000:1000 "$PD" 2>/dev/null   # the short form: deploy-hybrid writes %h, and the script reads the record against it
  dr="$(drest104 pre108 2>/dev/null)"
  i=0; while IFS= read -r f; do i=$((i+1))
    if [ "$(sed -n "${i}p" "$SNAP108/shas")" = absent ]; then rm -f "$f"; else cp -p "$SNAP108/$(sha256sum <<<"$f" | cut -c1-16)" "$f"; fi
  done < "$SNAP108/paths"
  rm -f "$U99"/flip-seen-*
  kp="$(kept108)"
  if [ "$kp" != 0 ]; then
    d="$R108/case/$(tag106 "$lab")/kept-superseded"; mkdir -p "$d"; find "$KEEP108" -mindepth 1 -maxdepth 1 -exec mv -t "$d/" {} +
    echo "  note  RH-NOTE $lab: reset108 found $kp kept entr(y/ies) a case did not put back; the snapshot superseded them (moved, for the record, to $d)"
  fi
  tidy108 "$lab"; qcheck106 "$lab q"
  tids="$(kv108 "$(uplans108 "$U99/base.json")" trueids)"
  fresh108; o="$(run108c --check)"; RESET108_OUT="$o"
  if [ "${tids:--}" = "-" ]; then sa="$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.sag1zero)")"; sae=yes
  else sa="$(has "$o" "$(qtv108 inf108.satrue)$tids)")$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.sag1none)")"; sae=yesyes; fi
  check "$(tail -n1 "$PD/.deployed-commit" | tr -cd '0-9a-f')|$dr|$(sha256sum < "$PD/migrations/092_wa_no_ai.sql" 2>/dev/null | cut -c1-64)|$(snapeq108)|$(u99_state_102)|$(LEFT108)|$(kept108)|$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.mgg1ok)")|$(has "$o" "$(qtv108 inf108.okp)$(qtv108 inf108.nsg1)$(qtv108 inf108.nsok)")|$(has "$o" "$(qtv108 inf108.notep)$(qtv108 inf108.saplans)")|$sa|$(checkgo108 "$o")" \
        "$P107|same|same|same|$PIN092SHA108|same|base|none|0|yes|yes|yes|$sae|yesnono0|0|0|samekey|0" \
    "$lab S0 the reset: $P107 installed as Git has it (its record), 092 on disk at the pin's sha256, 108-pre's snapshot back — the book, the files, the stand-in uCRM's state — no trigger and nothing kept; a --check of the script reads MG-G1 present and whole, NS-G1 ok, SA's notes as the snapshot's plans give them (archived exactly true: ${tids:--}), and GO with nothing changed"
}

# ── 108-infra j — 108's own numbers (+2567001080NN; M8 §2.7, design §A, §C), proved free here, never assumed (R7:752–766 one
# release on): no harness of this checkout (5.18.108's own folder aside), no test or fixture of this checkout, nothing in the
# pin's or the baseline's whole tree in Git, no file of the sandbox's data folders or records, and neither pattern file holds
# any of them — each reading's control 106's range, found by the same reading (in Git, in the clone's own harness at HEAD). ──
sqx "PRAGMA wal_checkpoint(TRUNCATE)" >/dev/null 2>&1
NH108="$(grep -rlE --exclude-dir=deploy-5.18.108 "$RX108" "$H108_ROOT/scripts/harness" 2>/dev/null | wc -l | tr -d ' ')"
NHC108="$(grep -rlE --exclude-dir=deploy-5.18.108 "$RXC108" "$H108_ROOT/scripts/harness" 2>/dev/null | wc -l | tr -d ' ')"
NT108="$(if [ -d "$H108_ROOT/$P/tests" ]; then grep -rlE "$RX108" "$H108_ROOT/$P/tests" 2>/dev/null | wc -l | tr -d ' '; else echo notests; fi)"
NG108="$(for c108 in "$P108F" "$B108F"; do git -C "$REPO" grep -lE "$RX108" "$c108" -- 2>/dev/null | wc -l | tr -d ' '; done | paste -sd, -)"
NGC108="$(git -C "$REPO" grep -lE "$RXC108" HEAD -- scripts/harness 2>/dev/null | wc -l | tr -d ' ')"
ND108="$(grep -rlaE "$RX108" "$DATA" "$PD/data" "$RECS" 2>/dev/null | wc -l | tr -d ' ')"
NDC108="$(grep -rlaE "$RXC108" "$DATA" 2>/dev/null | wc -l | tr -d ' ')"
NP108="$(cat "$NAMES104" "$FORMS107" 2>/dev/null | grep -cE "$RX108")"
check "$NH108|$( [ "$(n103 "$NHC108")" -ge 1 ] && echo read)|$NT108|$NG108|$( [ "$(n103 "$NGC108")" -ge 1 ] && echo read)|$ND108|$( [ "$(n103 "$NDC108")" -ge 1 ] && echo read)|$NP108" "0|read|0|0,0|read|0|read|0" \
  "108-infra j 108's own numbers ($PR108<NN>) proved free: in no harness ($NHC108 file(s) of 106's range found by the same reading), no test or fixture of this checkout, nowhere in the pin's or the baseline's tree in Git (106's range found by the same reading in the clone's own harness at HEAD: $NGC108), no file of the sandbox's data or records ($NDC108 of 106's range found there), and in neither pattern file"
# ── 108-infra k — the 100 numbers beside the chain's, in their written forms (R7:767–771 one release on) ──
for i108 in $(seq -w 0 99); do n108="$(ph108 "$i108")"; grep -qxF -- "$n108" "$NAMES104" || printf '%s\n' "$n108" >> "$NAMES104"; done
{ cat "$R107/phones107.txt" 2>/dev/null; for i108 in $(seq -w 0 99); do ph108 "$i108"; done; } | grep . | sort -u > "$R108/phones108.txt"
FORMS108="$R108/forms108.pat"; PH4_108="$(q105 phones4 "$R108/phones108.txt" "$FORMS108")"
NM108F="$R108/names108.pat"; { cat "$NM107F" 2>/dev/null; echo 'RH108SECRET-'; } | grep . | sort -u > "$NM108F"; chmod 600 "$NM108F"
check "$(kv108 "$PH4_108" n)|$( [ "$(kv108 "$PH4_108" forms)" = "$(( 5 * $(n103 "$(kv108 "$PH4_108" n)") ))" ] && echo five)|$(stat -c %a "$FORMS108")|$(grep -cxF 'RH108SECRET-' "$NM108F")|$(grep -cxF 'RH107SECRET-' "$NM108F")|$(grep -cE "$RX108" "$NAMES104")" \
      "$(( $(tr -cd '0-9\n' < "$R107/phones107.txt" 2>/dev/null | grep -E '^256[0-9]{9}$' | sort -u | grep -c .) + 100 ))|five|600|1|1|100" \
  "108-infra k the 100 numbers of 108's range beside 107's and the chain's (counted once whatever their written form), each in its four written forms and its last nine digits, into a 0600 pattern file; RH108SECRET- added to the names pattern beside RH107SECRET-; the 100 appended to the chain's names pattern"

# ── 108-infra l — the pin's 092 read from Git's tree (R7:1535–1538 one release on): its sha256 the script's MIG107_SHA, its md5
# the script's MIG107_LAST_MD5 (the checksum the runner records), each read from the script, never typed; 5.18.108 changes
# no migration; 5.18.107's installed 092 the pin's bytes. NA-CA1's sentinel carried from 5.18.107 (swept at 108-10). ──
NAS108="$(sv108 "" NA_SENTINEL_1)"
SC092_108="$(sv108 "" MIG107_SC)"; SC092_108="${SC092_108##*:}"   # 092's _schema_checks row: N of N (the script's own count of its five objects)
check "$(grep -oE "$(qtv108 inf108.mig107sha)[0-9a-f]{64}" "$DEPLOY108" | head -1 | sed 's/^.*"//')|$(grep -oE "$(qtv108 inf108.mig107md5)[0-9a-f]{32}" "$DEPLOY108" | head -1 | sed 's/^.*"//')|$(git -C "$REPO" diff --quiet "$B108F" "$P108F" -- "$P/migrations" && echo nomig)|$(sha256sum < "$PD/migrations/092_wa_no_ai.sql" 2>/dev/null | cut -c1-64)|$( case "$SC092_108" in [1-9]*) echo read ;; *) echo "unread:$SC092_108" ;; esac)|$( [ -n "$NAS108" ] && [ "$NAS108" = "$NAS107" ] && echo carried)" \
      "$PIN092SHA108|$PIN092MD5_108|nomig|$PIN092SHA108|read|carried" \
  "108-infra l the pin's 092 from Git's tree: its sha256 the script's MIG107_SHA, its md5 the script's MIG107_LAST_MD5; no migration in the delta; 5.18.107's installed 092 the pin's bytes; its _schema_checks count ($SC092_108) and NA-CA1's sentinel read from the script, the sentinel 5.18.107's"

# ── 108-infra m — the EXIT trap: this release's triggers and stand-in state first (M8 §2.8), then the chain's own cleanup (the
# trap as the chain set it, or as a development runner restored it); the stand-in uCRM's state back to its base, so a real
# kit-plan name planted for 3m (design §B.5) never outlives its case; the blocker removed where it is the hook's. ──
cleanup108() {
  [ -n "${SB:-}" ] && rm -f "$SB/web/.redirect108" "$SB/.rbfail108" "$SB/.rbfail108.seen" "$SB/.dhfail108" "$SB/.sc108touch"
  [ -n "${DHB108:-}" ] && dhunblock108 >/dev/null 2>&1
  [ -n "${U99:-}" ] && [ -f "$U99/base.json" ] && u99_set >/dev/null 2>&1
  return 0
}
TRAP0_108="$(trap -p EXIT | sed -E "s/^trap -- '(.*)' EXIT\$/\1/")"
case "$TRAP0_108" in ''|trap*|*"'"*) echo "trap108:unread" >> "$SB/anchor-missing" ;; *) trap -- "cleanup108; $TRAP0_108" EXIT ;; esac
check "$( [ -n "$TRAP0_108" ] && trap -p EXIT | grep -cF -- "cleanup108; $TRAP0_108")|$(case "$TRAP0_108" in *cleanup107*) echo chain ;; *) echo nochain ;; esac)|$(LEFT108)|$( [ "$(n103 "$(grep -c . "$SB/anchor-missing" 2>/dev/null)")" = "$AM0_108" ] && echo noanchormiss)" "1|chain|none|noanchormiss" \
  "108-infra m the EXIT trap runs cleanup108 first, then the chain's (cleanup107 first in it); every 108 hook inserted with its anchor found (no anchor-missing line since 108-infra began); nothing armed"
# Alone (design §B.10; known limit 6): another rehearsal or a release-suite pass running beside this one is what makes A13 and
# R18 read locks=dropped. Read here and kept, and judged (build notes, part 2): a run beside another is not clean; 108-10
# reads it again.
# The reading is alone108 (review 1, P8-2), here and at 108-10-0: one pgrep of the pattern, each pid it returned walked up
# /proc/<pid>/status's PPid. $$ and every pid descending from it are this run's own (own=: the reading's control, ≥1 — a
# pattern that misses this invocation fails it, never reads 0); an ancestor of $$ is the run's launcher (launcher=: a shell
# or wrapper whose command line names the path — said, never judged); a pid gone before it was read was a fork of the
# reading itself (never counted); anything else is another process (other=, judged 0), an unreadable ancestry included.
# The reading it replaces excluded $$ and its direct children only, so the pipeline's own subshell and the fork of its
# pgrep were counted: it could never read 0.
alone108() {   # alone108 — other=N own=N launcher=N by one pgrep (above); unread, every field, where Python could not answer
  python3 -I - "$$" $(pgrep -f -- 'scripts/harness/[^ ]+/rehearse\.sh|tests/run\.sh|tests/test_[a-z0-9_]+\.php' 2>/dev/null) <<'PY' 2>/dev/null || echo 'other=unread own=unread launcher=unread'
import sys
top, pids = sys.argv[1], sys.argv[2:]
def ppid(p):
    with open('/proc/%s/status' % p, encoding='ascii', errors='replace') as f:
        for l in f:
            if l.startswith('PPid:'):
                return l.split()[1]
    raise OSError('no PPid')
def ups(p):                         # p's ancestors, nearest first, to 0 (bounded)
    a = []
    while p != '0' and len(a) < 4096:
        p = ppid(p); a.append(p)
    return a
try:
    mine = set(ups(top))
except OSError:
    mine = set()                    # this run's own ancestry unread: no launcher excused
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
            continue                # gone before it was read: a fork of this very reading, never counted
        o += 1; continue            # alive, its ancestry unread: counted against
    if top in a:
        s += 1
    elif p in mine:
        u += 1
    else:
        o += 1
print('other=%d own=%d launcher=%d' % (o, s, u))
PY
}
ALONE108="$(alone108)"
printf 'infra %s %s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)" "$ALONE108" > "$R108/alone/infra"
echo "  note  RH-NOTE 108-infra: $(kv108 "$ALONE108" other) other rehearsal or release-suite process(es) running as 108's own sections begin ($ALONE108; design §B.10: every run alone; a locks=dropped kept by a13keep108 or r18keep108 is a FAIL of its case, never re-run)"
check "$(kv108 "$ALONE108" other)|$( [ "$(n103 "$(kv108 "$ALONE108" own)")" -ge 1 ] && echo read)" "0|read" \
  "108-infra o this rehearsal runs alone: no other rehearsal and no release-suite process beside it as 108's own sections begin (design §B.10; known limit 6, root docs/07 26 Oct); the reading's control: this rehearsal's own process found by the same pattern in the same pgrep (review 1, P8-2)"
EVO0_108="$(evo_calls)"   # Evolution's requests before 108-pre: a run's are summed at 108-10a

# ── 108-infra n — this rehearsal's own readers answer on the live book, its log and the stand-in uCRM (R7:801–806 one release on),
# each with its positive control: the book's digest and migration.log's sha256 read, the keep folder empty, the ledger holding
# 092 and wa_no_ai (5.18.107 applied it, 30 Nov in production; QD31), 092's objects as many as its self-check counts, the
# ledger's last row the baseline's last migration in Git, and the stand-in's plans read by SA's rule as many as its state
# holds, none flagged (102's base: no archived key — 108-pre plants the two archived rows). ──
B0X_108="$(bookdig108)"; L0X_108="$(logsha108)"; LX0_108="$(ledgerx108)"; UP0_108="$(uplans108)"
NPL108="$(python3 -I -c 'import json, sys; d = json.load(open(sys.argv[1])); p = d.get("plans", []) if isinstance(d, dict) else None; print(len(p) if isinstance(p, (list, dict)) else "notlist")' "$U99/state.json" 2>/dev/null)"
MIGL108="$(git -C "$REPO" ls-tree --name-only "$B108F" -- "$P/migrations/" | sed 's#.*/##' | grep -E '^[0-9]{3}_.*\.sql$' | sort | tail -1 | cut -c1-3)"
check "$( [ "${#B0X_108}" = 16 ] && echo read)|$( [ "${#L0X_108}" = 16 ] && echo read)|$(kept108)|$(ledger108)|$(kv108 "$LX0_108" obj092)|$(kv108 "$LX0_108" sc092)|$(kv108 "$LX0_108" last)|$(kv108 "$UP0_108" rows)|$(kv108 "$UP0_108" noflag)|$(kv108 "$UP0_108" true)|$(kv108 "$UP0_108" plans_500)|$(kv108 "$UP0_108" nth)" \
      "read|read|0|mig092=1 wa_no_ai=table|$SC092_108|$SC092_108/$SC092_108|$MIGL108|$NPL108|$NPL108|0|0|-" \
  "108-infra n this rehearsal's own readers answer: the book's digest and migration.log's sha256, the keep folder empty; the ledger holds 092 and wa_no_ai, 092's $SC092_108 objects and its _schema_checks row whole, its last row $MIGL108 (the baseline's last migration in Git); the stand-in's $NPL108 plans read by SA's own rule, none flagged archived"
