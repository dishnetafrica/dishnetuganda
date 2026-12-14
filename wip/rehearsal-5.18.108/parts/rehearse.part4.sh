# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-1, 108-2, 108-3 — stage A on production's state now (design §F step 2: S0 → S0; map-cases 108-1 to 108-3, as the
# script words them: where a map and the script differ, the script is right). Every case is a run that stops in stage A, a
# --check, or a deploy refused once DEPLOY is typed (NS-B1, LK-B1): none copies. Each plant is kept first and put back
# before the next — a plugin file, migration.log and plugin.log in STK108; rh108-seed.php's in KEEP108; rh107-seed.php's
# forms of 092 (partial, checksum, rename: map-cases 2d–2f, its existing ops) in KEEP107; the settings-file fixtures in
# NSK107. Every text a case expects of the script is a registered quoted text (design §B.9; the keys p4.*, each counted in
# the script at 108-0q), rendered with this rehearsal's own values where the script's line holds a variable: qtr108 (part 3),
# and here pf108 (a printf format) and qtc108 (a display variable's assignment); the few texts of 5.18.107's own tools
# (set_config's saved line) are quoted as 108-pre quotes them. Every weakened copy's anchor is a registered text of count 1
# (anc108). The section ends in S0 by reset108, asserted again in its own closing check (108-3z).
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-1. BASE_DIFFERS and the put-back paragraph, both new in $V108: a part-way tree refused at stage A in each mode and its paragraph read whole — tools/set_config.php the pin's, $BV108's beside another file, edited by hand; the manifest; each tree planted and put back =="
# What 108-1 to 108-3 call beyond part 1's lists — from 108-infra, 108-pre and the chain — said here once, before any plant.
for f108 in nogo108 checkgo108 quiet108 went108 run108c run_line108c last108 rc108 fresh108 tidy108 mutant108 anc108 weak108 \
            ancc108 csb1run108 hold108 reset108 snapeq108 LEFT108 installed108 a13keep108 seedk108 sd108 kept108 boot108 ledger108 \
            ledgerx108 log108 bookdig108 logsha108 jv108 js108 kvs108 lkx108 qtr108 qtv108 uplans108 ureq108 digest108 LOGW108 \
            pinroot108 states108 backups108 keysum108 rbset108 kv108 fxs107 fxb107 fxsh107 nskept107 seedk107 sd107 kept107 \
            pinroot107 mstamp107 fnow104 owner104 u99_set u99_state_102 sd106 data94 live inst_ver has okline noteline n103 tag106; do
  declare -F "$f108" >/dev/null || { echo "refusing: 108-1 to 108-3 need $f108(), which neither an earlier part nor the chain defined"; exit 2; }
done
for v108 in KOFF107 KON107 TX107 NSK107 TZ7_107 AN108 KEEP108 PL8_108 PA108 PB108 SAK108 NSFK108 PLANREQ108 SATV108 NAMES108 \
            PIN092MD5_108 PIN092SHA108 CHANGED108 PDD104_IN IN_CONTAINER OUT108 STATE108 B108 B108F BV108 V108 P108 P108F P107 \
            REPO PD DATA U99 P H108 R108 SB DEPLOY108 DEPLOY107 AFTER94 RECS WEB_OK PLUGIN_BASE SALES104 REPORT104 CLKPRE104 CLKF104; do
  [ -n "${!v108:-}" ] || { echo "refusing: 108-1 to 108-3 need $v108, which neither an earlier part nor the chain set"; exit 2; }
done

# ── 108-1's to 108-3's own helpers ──────────────────────────────────────────────────────────────────────────────────────
STK108="$R108/stk"; mkdir -p "$STK108"; chmod 700 "$STK108"   # a plugin file, migration.log or plugin.log kept before a plant (R7's STK107 one release on)
pk108() {   # pk108 TAG FILE — FILE kept first (cp -p: its bytes, owner, mode and time — or its absence), before a plant
  rm -f "${STK108:?}/${1:?}" "${STK108:?}/${1:?}.absent"; printf '%s\n' "$2" > "$STK108/$1.path"
  if [ -e "$2" ]; then cp -p "$2" "$STK108/$1"; else : > "$STK108/$1.absent"; fi
}
pb108() {   # pb108 TAG — the file put back as kept (taken away where it was absent), the keep removed: same, or what differs
  local f r; f="$(cat "$STK108/$1.path" 2>/dev/null)"; [ -n "$f" ] || { echo "nokeep:$1"; return 1; }
  if [ -e "$STK108/$1.absent" ]; then rm -f -- "${f:?}"; if [ -e "$f" ]; then r=present; else r=same; fi
  else cp -p "$STK108/$1" "$f"
    if cmp -s "$STK108/$1" "$f" && [ "$(stat -c '%u:%g:%a' "$STK108/$1")" = "$(stat -c '%u:%g:%a' "$f")" ]; then r=same; else r=differs; fi; fi
  rm -f "${STK108:?}/${1:?}" "${STK108:?}/${1:?}.absent" "${STK108:?}/${1:?}.path"; echo "$r"
}
stk108() { find "$STK108" -mindepth 1 2>/dev/null | wc -l | tr -d ' '; }   # what STK108 still keeps: 0 once every plant is put back
pf108() {   # pf108 KEY ARG… — a registered printf format of the script's (single-quoted there, its ' written '"'"'), rendered as
            # printf prints it: each %s the next ARG, exactly as many ARGs as it holds; a format holding another conversion, an
            # escape or a "$" is not one this reads — the harness's own fault: anchor-missing, and a marker that matches nothing
  local k="$1" t; shift
  t="$(qtv108 "$k")" || { printf '<pf108 %s unregistered>' "$k"; return 1; }
  python3 -I - "$t" "$@" <<'PY' 2>/dev/null || { echo "pf108:$k" >> "$SB/anchor-missing"; printf '<pf108 %s unrendered>' "$k"; return 1; }
import sys
t, a = sys.argv[1].replace("'\"'\"'", "'"), sys.argv[2:]
parts = t.split('%s')
assert len(parts) - 1 == len(a), (len(parts) - 1, len(a))
assert all('%' not in p and '\\' not in p and '$' not in p for p in parts), 'another conversion, an escape or a $'
sys.stdout.write(parts[0] + ''.join(x + p for x, p in zip(a, parts[1:])))
PY
}
qtc108() {  # qtc108 KEY PLACEHOLDER VALUE… — a registered display-variable assignment (NAME="…", one line of the script) rendered
            # as bash assigns it: each PLACEHOLDER ($NAME or $( … ), written as the script writes it, each found in it) replaced by
            # its VALUE, and the double quotes' own escapes (\$ \" \\ \`) undone in the script's text alone; a placeholder not in
            # it, or a $ or ` left unescaped, is the harness's own fault: anchor-missing, and a marker that matches nothing
  local k="$1" t; shift
  t="$(qtv108 "$k")" || { printf '<qtc108 %s unregistered>' "$k"; return 1; }
  python3 -I - "$t" "$@" <<'PY' 2>/dev/null || { echo "qtc108:$k" >> "$SB/anchor-missing"; printf '<qtc108 %s unrendered>' "$k"; return 1; }
import re, sys
t, a = sys.argv[1], sys.argv[2:]
m = re.fullmatch(r'[A-Z][A-Z0-9_]*="(.*)"', t, re.S)
assert m and a and len(a) % 2 == 0, 'one assignment, placeholder and value pairs'
t = m.group(1)
ph = dict(zip(a[0::2], a[1::2]))
assert len(ph) == len(a) // 2 and all(p.startswith('$') and t.count(p) >= 1 for p in ph), 'a placeholder not in it'
seg = re.split('(' + '|'.join(re.escape(p) for p in sorted(ph, key=len, reverse=True)) + ')', t)
out = []
for i, x in enumerate(seg):
    if i % 2:
        out.append(ph[x])
        continue
    assert not re.search(r'(?<!\\)[$`]', x), 'an unescaped $ or ` left'
    out.append(re.sub(r'\\([$`"\\])', r'\1', x))
sys.stdout.write(''.join(out))
PY
}
stopblk108() { awk -v s="$(qtv108 inf108.stopp)" -v e="$(qtv108 inf108.nochg)" '!f && index($0, s) == 1 { f = 1 } f { print } f && $0 == e { exit }' <<<"$1"; }   # stopblk108 OUTPUT — the stop's block, its "  STOP: " line to the "Nothing was changed" line after it
six108() { awk -v s="$(qtv108 inf108.stopp)" 'index($0, s) == 1 { f = 1 } f && /^      / { n++ } END { print n + 0 }' <<<"$1"; }   # six108 OUTPUT — the six-space (command) lines the stop's block holds
blkcmp108() {   # blkcmp108 GOT WANT — same, or the first line that differs, where, and a few characters of each (the script's own output)
  python3 -I -c 'import sys
a, b = sys.argv[1].split("\n"), sys.argv[2].split("\n")
if a == b:
    print("same"); sys.exit(0)
i = next((i for i in range(min(len(a), len(b))) if a[i] != b[i]), min(len(a), len(b)))
g = a[i] if i < len(a) else "<none>"; w = b[i] if i < len(b) else "<none>"
j = next((k for k in range(min(len(g), len(w))) if g[k] != w[k]), min(len(g), len(w)))
print("line%d@%d:got[%s]want[%s]" % (i + 1, j, g[max(0, j - 24):j + 40], w[max(0, j - 24):j + 40]))' "$1" "$2"
}
line108() {   # line108 LINE — a command line as a summary printed it, run as run_line108c runs it (its environment, under the clock), with
              # nothing typed and none of the run bookkeeping: the ACTION of a held run, while the held run owns the run counter, its
              # exit-status files and the stand-ins' records (run_line108c would take them over). Its output; its exit status
  env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT108" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 \
      DN_DATA_DIR="$DATA" PLUGIN_BASE="$PLUGIN_BASE" DNB_SALES_LOG_DIR="$SALES104" DNB_REPORT_DIR="$REPORT104" LD_PRELOAD="$CLKPRE104" \
      RH104_CLOCK_FILE="$CLKF104" RH106_TOUCH=1 bash -c "$1" </dev/null 2>&1
}

# ── 108-1-0 the entry: S0, as 108-pre's snapshot left it — read once here; each later "as at S0" is against these ──
D0_108="$(data94)"; B0_108="$(bookdig108)"; L0_108="$(logsha108)"; LX0_108="$(ledgerx108)"; DG0_108="$(digest108)"; DGR0_108="$(dgr108)"; OK0_108="$(kv108 "$(log108)" ok)"
check "$(live)|$(inst_ver)|$(installed108 "$B108F")|$(sha256sum < "$PD/migrations/092_wa_no_ai.sql" | cut -c1-64)|$(snapeq108)|$(kv108 "$LX0_108" mig092)|$(kv108 "$LX0_108" sc092)|$(kv108 "$LX0_108" obj092)|$(kept108)|$(kept107)|$(nskept107)|$(stk108)|$(LEFT108)|$(u99_state_102)|$( [ "${#B0_108}" = 16 ] && [ "${#L0_108}" = 16 ] && [ "${#DG0_108}" = 16 ] && echo read)|${DGR0_108#*:}" \
      "$P107|$BV108|0|$PIN092SHA108|same|1|5/5|5|0|0|0|0|none|base|read|-:k" \
  "108-1-0 the entry, S0 (108-pre's end): $P107 ($BV108) serving, every file $V108 changes $BV108's, 092 on disk at the pin's sha256 and whole in the book (its ledger row, its _schema_checks row 5/5, its five objects), the snapshot's files as taken, nothing kept in any keep folder, no trigger armed, the stand-in uCRM at its base; the book's digest, migration.log's and every ladder and \$X key's read — no place unread (dgr108: unread -, its undecodable control k; review 5, V-2)"
# The words and the commands pb_para prints, from the registered texts (each the script's own line, counted at 108-0q): the
# K/Q wording by the tools reading (pb_para's ws), the reading as said (pb_word), "cannot be read" (stage A: no LK reading
# yet), the container, and the six commands — owner_cmds' two offs and two repairs, QF_RESTORE_CMD and PUTBACK_CMD — as their
# lines assign them, with the values the script reads: the book's owner (owner104, the script's own stat), the data folder
# as it derives it (no pluginDataDir in ucrm.json: PDD104_IN, 108-pre10a), the pin, the baseline, this run's folder (LOGW108).
# p4.stopfmt, p4.putshow and p4.pbqw are ties: the stop's own frame, PUTBACK_CMD's line, and the restore printed while no
# rb_pre108 reading exists — the shape this composition relies on, each counted at 108-0q.
PBWS108="$(qtv108 p4.pbws)"; PBW108="$(qtv108 p4.pbword)"
PBSRUN108="$(sed -nE 's/^.* pin\) ws="([^"]+)" ;;.*$/\1/p' <<<"$PBWS108")"; PBSREF108="$(sed -nE 's/^.* base\) ws="([^"]+)" ;;.*$/\1/p' <<<"$PBWS108")"
PBSMAY108="$(sed -nE 's/^.*\*\) ws="([^"]+)" ;;.*$/\1/p' <<<"$PBWS108")"
PBWPIN108="$(sed -nE 's/^.* pin\) printf "([^"]+)" ;;.*$/\1/p' <<<"$PBW108")"; PBWBASE108="$(sed -nE 's/^.* base\) printf "%s([^"]+)" .*$/\1/p' <<<"$PBW108")"
PBWNEI108="$(sed -nE "s/^.* neither\\) printf '([^']+)' ;;.*\$/\\1/p" <<<"$PBW108")"
PBKQNO108="$(sed -nE 's/^.*\|\| echo "([^"]+)"\)"$/\1/p' <<<"$(qtv108 p4.pbkq)")"
CTR108="$(sed -nE 's/^CONTAINER="\$\{UCRM_CONTAINER:-([^}]+)\}"$/\1/p' <<<"$(qtv108 p4.container)")"; OWN108="$(owner104)"
lwn108() { sed -nE 's/^.*\$\(LOGW ([a-z0-9_-]+)\)"$/\1/p' <<<"$(qtv108 "$1")"; }   # lwn108 KEY — the name a registered assignment's LOGW logs under
cmd108() {   # cmd108 KEY — the command a registered display-variable assignment holds, as the script assigns it here
  local n; n="$(lwn108 "$1")"
  case "$1" in
    p4.fulloff|p4.feesoff) qtc108 "$1" '$DB_OWNER' "$OWN108" '$PDD_IN' "$PDD104_IN" '$IN_CONTAINER' "$IN_CONTAINER" '$CONTAINER' "$CTR108" "\$(LOGW $n)" "$(LOGW108 "$n")" ;;
    p4.fullrep|p4.feesrep) qtc108 "$1" '$REPO' "$REPO" '$EXPECTED_PLUGIN_COMMIT' "$P108" '$PLUGIN' "$P" '$DB_OWNER' "$OWN108" '$CONTAINER' "$CTR108" '$PDD_IN' "$PDD104_IN" "\$(LOGW $n)" "$(LOGW108 "$n")" ;;
    p4.restcmd) qtc108 "$1" '$REPO' "$REPO" "\$(LOGW $n)" "$(LOGW108 "$n")" ;;
    p4.putcmd) qtc108 "$1" '$REPO' "$REPO" '$BASELINE_COMMIT' "$B108" "\$(LOGW $n)" "$(LOGW108 "$n")" ;;
    *) echo "cmd108:$1" >> "$SB/anchor-missing"; printf '<cmd108 %s>' "$1" ;;
  esac
}
CFOFF108="$(cmd108 p4.fulloff)"; CQOFF108="$(cmd108 p4.feesoff)"; CFREP108="$(cmd108 p4.fullrep)"; CQREP108="$(cmd108 p4.feesrep)"
CREST108="$(cmd108 p4.restcmd)"; CPUT108="$(cmd108 p4.putcmd)"
check "$( [ -n "$PBSRUN108" ] && [ -n "$PBSREF108" ] && [ -n "$PBSMAY108" ] && [ "$PBSRUN108" != "$PBSREF108" ] && [ "$PBSREF108" != "$PBSMAY108" ] && echo ws)|$( [ -n "$PBWPIN108" ] && [ -n "$PBWBASE108" ] && [ -n "$PBWNEI108" ] && echo words)|$( [ -n "$PBKQNO108" ] && echo kq)|$(case "$OWN108" in [0-9]*:[0-9]*) echo owner ;; *) echo "owner:$OWN108" ;; esac)|$( [ -n "$CTR108" ] && echo container)|$(for c108 in "$CFOFF108" "$CQOFF108" "$CFREP108" "$CQREP108" "$CREST108" "$CPUT108"; do case "$c108" in ''|'<'*) echo x ;; esac; done | grep -c .)|$(printf '%s\n' "$CFOFF108" "$CQOFF108" "$CFREP108" "$CQREP108" "$CREST108" "$CPUT108" | sort -u | grep -c .)" \
      "ws|words|kq|owner|container|0|6" \
  "108-1-0' the put-back paragraph's words and commands read from the script's own registered lines: three distinct wordings by set_config's reading, the reading's words, 'cannot be read' for a stage-A refusal, the container ($CTR108), the book's owner ($OWN108), and the six commands it prints — two offs, two repairs, QD25's restore, the put-back — rendered as their lines assign them, each distinct"
check "$(for f108 in tools/set_config.php webhook.php manifest.json; do tr ' ' '\n' <<<"$CHANGED108" | grep -cxF -- "$f108"; done | paste -sd, -)|$(for f108 in tools/set_config.php webhook.php manifest.json; do git -C "$REPO" cat-file -e "$B108F:$P/$f108" 2>/dev/null && [ "$(sha256sum < "$(pinroot108)/$f108" | cut -c1-64)" = "$(git -C "$REPO" show "$P108F:$P/$f108" | sha256sum | cut -c1-64)" ] && [ "$(git -C "$REPO" show "$B108F:$P/$f108" | sha256sum | cut -c1-64)" != "$(git -C "$REPO" show "$P108F:$P/$f108" | sha256sum | cut -c1-64)" ] && echo x; done | grep -c .)" \
      "1,1,1|3" \
  "108-1-0'' tools/set_config.php, webhook.php and manifest.json each a file $V108 changes (the script's EXPECTED_CHANGED, Git's delta): $BV108 has each, and the pin's tree in the sandbox each as Git has it at $P108 — the plants below are Git's own bytes"
pbx108() {   # pbx108 KIND DIFFERS READING [WS] — the block the script prints when stage A refuses a part-way tree, from "  STOP: " to
             # "Nothing was changed", composed from the registered texts: KIND dep, mv or rb (BASE_DIFFERS in a deploy or --check,
             # --move-list-only, --rollback) or mf (the manifest says $V108); DIFFERS the files it names; READING pin, base or
             # neither — tools/set_config.php by sha256 (pb_tool) — and WS the wording of the two switches' lines (by default the
             # script's own for that reading; a weakened copy's is given). Stage A reads no key, so both switches' lines print
  local kind="$1" dif="$2" rd="$3" ws="${4:-}" w l1 tl k l
  case "$rd" in pin) w="$PBWPIN108" ;; base) w="${B108:0:7}$PBWBASE108" ;; *) w="$PBWNEI108" ;; esac
  [ -n "$ws" ] || case "$rd" in pin) ws="$PBSRUN108" ;; base) ws="$PBSREF108" ;; *) ws="$PBSMAY108" ;; esac
  case "$kind" in
    dep) l1="$(qtr108 p4.bdl1 '$BASE_DIFFERS' "$dif" '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108" '$PUTBACK_HAZARD' "$(qtv108 p4.hazard)")"; tl=p4.putdep ;;
    mv) l1="$(qtr108 p4.bdmv '$BASE_DIFFERS' "$dif" '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108" '$PUTBACK_HAZARD' "$(qtv108 p4.hazard)")"; tl=p4.putmv ;;
    rb) l1="$(qtr108 p4.bdrb '$BASE_DIFFERS' "$dif" '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108" '$PUTBACK_HAZARD' "$(qtv108 p4.hazard)")"; tl=p4.putrb ;;
    mf) l1="$(qtr108 p4.mfl1 '$BASELINE_COMMIT' "$B108" '$EXPECTED_VERSION' "$V108" '$PUTBACK_HAZARD' "$(qtv108 p4.hazard)")"; tl=p4.putdep ;;
    *) l1="<pbx108 $kind>"; tl=p4.putdep ;;
  esac
  printf '%s\n' "$(qtv108 inf108.stopp)$l1" "" "$(pf108 p4.pbhead "$OUT108" "${B108:0:7}" "$w")"
  for k in connection_quote_full_enabled quote_fees_enabled; do
    printf '%s\n' "$(pf108 p4.pbkey "$k" "$PBKQNO108" "$BV108" "$ws")"
    if [ "$k" = connection_quote_full_enabled ]; then printf '      %s\n' "$CFOFF108"; else printf '      %s\n' "$CQOFF108"; fi
    l="$(pf108 p4.pbsaved "$k")"; [ "$k" = connection_quote_full_enabled ] || l="$l$(qtv108 p4.pbfeesref)"
    if [ "$ws" = "$PBSRUN108" ]; then printf '%s\n' "$l"
    else
      printf '%s\n' "$l$(pf108 p4.pbrep "$V108")"
      if [ "$k" = connection_quote_full_enabled ]; then printf '      %s\n' "$CFREP108"; else printf '      %s\n' "$CQREP108"; fi
      printf '%s\n' "$(pf108 p4.pbrepsaved "$k")"
    fi
  done
  printf '%s\n' "$(pf108 p4.pbrest "$V108" "$BV108")" "      $CREST108" "$(qtv108 p4.pbkb)$(pf108 p4.pbpre)$(qtr108 "$tl" '$BASELINE_VERSION' "$BV108" '$PUTBACK_SHOW' '')" \
                "      $CPUT108" "$(qtv108 inf108.nochg)"
}
PBSW108="$(python3 -I -c 'import re, sys
m = re.fullmatch(r"(.* pin\) ws=)(\"[^\"]+\")( ;; base\) ws=)(\"[^\"]+\")( ;; .*)", sys.argv[1])
print(m.group(1) + m.group(4) + m.group(3) + m.group(2) + m.group(5) if m else "")' "$PBWS108")"   # the wording's weakened copy: the pin's and the baseline's words swapped

# ── 1a — tools/set_config.php the pin's (a part-way copy that replaced it): the deploy stops at BASE_DIFFERS before any
# question, nothing changed; the reading the pin's, both off commands worded as running, no refusal sentence and no repair.
# Its weakened copy swaps the pin's and the baseline's words: it prints the repair here, and none on 1b's tree — caught on both. ──
pk108 t108-1a "$PD/tools/set_config.php"; cp -p "$(pinroot108)/tools/set_config.php" "$PD/tools/set_config.php"
D94_108="$(data94)"; fresh108; O1A108="$(run108c)"; X1A108="$(pbx108 dep " tools/set_config.php" pin)"
nogo108 "108-1a tools/set_config.php the pin's: the deploy refused at BASE_DIFFERS (NO-GO, exit 1), never the question, nothing changed" "$(head -n1 <<<"$X1A108")" "$O1A108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1A108")" "$X1A108")|$(grep -cF -- "$(pf108 p4.pbrep "$V108")" <<<"$O1A108")|$(grep -cxF -- "      $CFREP108" <<<"$O1A108"),$(grep -cxF -- "      $CQREP108" <<<"$O1A108")|$(six108 "$O1A108")" \
      "same|0|0,0|4" \
  "108-1a' its block line for line as composed from the script's own texts: the NO-GO naming tools/set_config.php, PUTBACK_HAZARD ('copies $BV108's files and counts nothing'); pb_para pre — the tools reading 'the pin's', each switch 'cannot be read' and 'it runs:' with its off command alone, connection_quote_full_enabled first, the fees line refused until the first has saved; no refusal sentence, no repair; QD25's restore alone, the stage-A sentence; then PUTBACK_CMD alone — four command lines, each on its own"
anc108 pbswap108 "$PBWS108" "$PBSW108"
mutant108 w108-1a-swap pbswap108 --
check "$(blkcmp108 "$(stopblk108 "$MUT108")" "$(pbx108 dep " tools/set_config.php" pin "$PBSREF108")")|$(grep -cxF -- "      $CFREP108" <<<"$MUT108"),$(grep -cxF -- "      $CQREP108" <<<"$MUT108")|$MUTRC108" \
      "same|1,1|1" "108-1a-w a weakened copy swapping the pin's and $BV108's set_config wordings words the pin's set_config 'is refused (unmanaged)' and prints both repairs over this tree — caught (the script prints none)"
check "$(pb108 t108-1a)|$(installed108 "$B108F")|$(data94)" "same|0|$D0_108" "108-1a* put back: tools/set_config.php $BV108's again (bytes, owner, mode), every file $BV108's, the data as at S0"
# ── 1b — tools/set_config.php the baseline's, another file mixed (webhook.php the pin's): the reading $BV108's, each off command
# worded 'is refused (unmanaged)' beside the refusal sentence and the repair, each its own command; the weakened copy prints
# no repair over the same tree — caught. ──
pk108 t108-1b "$PD/webhook.php"; cp -p "$(pinroot108)/webhook.php" "$PD/webhook.php"
D94_108="$(data94)"; fresh108; O1B108="$(run108c)"; X1B108="$(pbx108 dep " webhook.php" base)"
nogo108 "108-1b webhook.php the pin's, set_config $BV108's: the deploy refused at BASE_DIFFERS, nothing changed" "$(head -n1 <<<"$X1B108")" "$O1B108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1B108")" "$X1B108")|$(grep -cF -- "$(pf108 p4.pbrep "$V108")" <<<"$O1B108")|$(grep -cxF -- "      $CFREP108" <<<"$O1B108"),$(grep -cxF -- "      $CQREP108" <<<"$O1B108")|$(six108 "$O1B108")" \
      "same|2|1,1|6" \
  "108-1b' its block line for line: the NO-GO naming webhook.php; the tools reading '${B108:0:7}'s'; each switch 'it is refused (unmanaged):', its off command alone, then 'A refusal changes nothing and saves nothing' and $V108's own set_config from the release commit, each switch's repair alone with its saved line; QD25's restore; PUTBACK_CMD — six command lines, each on its own"
mutant108 w108-1b-swap pbswap108 --
check "$(blkcmp108 "$(stopblk108 "$MUT108")" "$(pbx108 dep " webhook.php" base "$PBSRUN108")")|$(grep -cxF -- "      $CFREP108" <<<"$MUT108"),$(grep -cxF -- "      $CQREP108" <<<"$MUT108")|$MUTRC108" \
      "same|0,0|1" "108-1b-w the same weakened copy over this tree words $BV108's set_config 'runs' and prints no repair — caught (the script prints both)"
check "$(pb108 t108-1b)|$(installed108 "$B108F")|$(data94)" "same|0|$D0_108" "108-1b* put back: webhook.php $BV108's again, every file $BV108's, the data as at S0"
# ── 1c — tools/set_config.php edited by hand (one line appended, RH108SECRET-): neither; 'it may be refused', with the repair ──
pk108 t108-1c "$PD/tools/set_config.php"; printf '\n// RH108SECRET- an edit by hand (108-1c)\n' >> "$PD/tools/set_config.php"
D94_108="$(data94)"; fresh108; O1C108="$(run108c)"; X1C108="$(pbx108 dep " tools/set_config.php" neither)"
nogo108 "108-1c tools/set_config.php edited by hand: the deploy refused at BASE_DIFFERS, nothing changed" "$(head -n1 <<<"$X1C108")" "$O1C108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1C108")" "$X1C108")|$(grep -cxF -- "      $CFREP108" <<<"$O1C108"),$(grep -cxF -- "      $CQREP108" <<<"$O1C108")" "same|1,1" \
  "108-1c' its block line for line: the tools reading 'neither (an edit by hand)', each switch 'it may be refused:' with its off command, the refusal sentence and the repair beside it"
check "$(pb108 t108-1c)|$(installed108 "$B108F")|$(data94)" "same|0|$D0_108" "108-1c* put back: tools/set_config.php $BV108's again"
# ── 1d, 1f — over 1a's tree: --rollback (the record names $B108: nothing to roll back, and it changes nothing here) and
# --move-list-only (Q-G1: nothing read), each with the same paragraph, the reading the pin's ──
pk108 t108-1d "$PD/tools/set_config.php"; cp -p "$(pinroot108)/tools/set_config.php" "$PD/tools/set_config.php"
D94_108="$(data94)"; RS0_108="$(rbset108)"; fresh108; O1D108="$(run108c --rollback)"; X1D108="$(pbx108 rb " tools/set_config.php" pin)"
nogo108 "108-1d the rollback over 1a's tree: stopped (exit 1), nothing changed" "$(head -n1 <<<"$X1D108")" "$O1D108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1D108")" "$X1D108")|$(grep -cxF -- "$(qtv108 inf108.notep)$(qtr108 p4.rbnote '$BASELINE_COMMIT' "$B108" '$BASELINE_VERSION' "$BV108")" <<<"$O1D108")|$(( $(rbset108) - RS0_108 ))" \
      "same|1|0" "108-1d' the rollback first notes $B108 already serving (nothing to roll back), then refuses the part-way tree — 'this command rolls back only a deploy the record shows, so it changes nothing here' — with the same paragraph (pb_para pre) and PUTBACK_CMD alone, line for line; no rollback record written"
D94_108="$(data94)"; fresh108; O1F108="$(run108c --move-list-only)"; X1F108="$(pbx108 mv " tools/set_config.php" pin)"
nogo108 "108-1f --move-list-only over 1a's tree: NO-GO (Q-G1), nothing changed" "$(head -n1 <<<"$X1F108")" "$O1F108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1F108")" "$X1F108")" "same" \
  "108-1f' --move-list-only: NO-GO (Q-G1) in its carried form — nothing was read and nothing was changed — with the same paragraph and PUTBACK_CMD alone, line for line"
check "$(pb108 t108-1d)|$(installed108 "$B108F")|$(data94)" "same|0|$D0_108" "108-1d* put back: tools/set_config.php $BV108's again"
# ── 1e — the manifest says $V108 (the pin's manifest.json), the record still $B108: refused before BASE_DIFFERS, the paragraph
# beside it, the reading $BV108's set_config ──
pk108 t108-1e "$PD/manifest.json"; cp -p "$(pinroot108)/manifest.json" "$PD/manifest.json"
check "$(inst_ver)|$(live)" "$V108|$P107" "108-1e0 the pin's manifest.json installed over $BV108's (Git's bytes): the installed manifest says $V108, the record still $P107"
D94_108="$(data94)"; fresh108; O1E108="$(run108c)"; X1E108="$(pbx108 mf "" base)"
nogo108 "108-1e the manifest says $V108: the deploy refused, nothing changed" "$(head -n1 <<<"$X1E108")" "$O1E108" "$D94_108" "$P107"
check "$(blkcmp108 "$(stopblk108 "$O1E108")" "$X1E108")|$(has "$O1E108" "$(head -n1 <<<"$(pbx108 dep " manifest.json" base)")")" "same|no" \
  "108-1e' 'the installed manifest says $V108: a copy of $V108 that did not complete', with the paragraph (set_config $BV108's: refused, with the repair) and PUTBACK_CMD alone, line for line — this stop comes before BASE_DIFFERS, which is never printed"
check "$(pb108 t108-1e)|$(inst_ver)|$(installed108 "$B108F")|$(data94)" "same|$BV108|0|$D0_108" "108-1e* put back: manifest.json $BV108's again"
check "$(installed108 "$B108F")|$(inst_ver)|$(live)|$(stk108)|$(data94)|$(snapeq108)|$(ancc108)" "0|$BV108|$P107|0|$D0_108|same|0|$(ls "$AN108"/*.a 2>/dev/null | grep -c .)|-" \
  "108-1z S0 again: every file $BV108's, $P107 serving, nothing kept, the data and the snapshot's files as at S0; every anchor so far the script's own text, found once, its replacement different (the control of the controls)"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-2 — MG-G1: 092 present and whole, or a refusal (root docs/77 §QF.15.3 QD3–QD5; map-cases 108-2). Each plant a FIXTURE
# (no writer makes these states), the book kept first and put back; H1 (.noboot107) armed wherever a boot of $BV108's runner
# would apply 092 again or run it over the objects, so each plant holds through its run — asserted after every one.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-2. MG-G1 (QD3–QD5): 092 present and whole, or a refusal that changes nothing — absent and the remedy as worded, objects without a ledger row, some objects, a partial 092, other bytes, a renamed table; QF-G2's pairing and its trial copy the second floor =="
MGA108="$(qtr108 mg1a108 '${MIG107_LAST_MD5:0:16}' "${PIN092MD5_108:0:16}")"; MGB108="$(qtr108 mg1b108 '$EXPECTED_VERSION' "$V108")"   # MG-G1's ok line, before and after its time
MGNO108="$(t="$(qtv108 p4.mgnot)"; printf '%s' "${t%%: the book*}:")"   # both MG-G1 refusals' common head
iso108() { date -u -d "@$1" +%Y-%m-%dT%H:%M:%S 2>/dev/null || echo unread; }   # iso108 EPOCH — the ledger's applied_at as the mg reading writes it (UTC, T)
mgat108() {   # mgat108 OUTPUT — the time MG-G1's ok line says 092 was applied at, or none
  local l; l="$(grep -F -- "$(qtv108 inf108.okp)$MGA108" <<<"$1" | head -n1)"; [ -n "$l" ] || { echo none; return 0; }
  l="${l#*"$MGA108"}"; printf '%s' "${l%%"$MGB108"*}"
}
mgo108() {   # mgo108 OUTPUT — the reading ("$o") an MG-G1 refusal names, cut at the registered texts' own "($o)", or none
  python3 -I -c 'import sys
out, stp = sys.argv[1], sys.argv[2]
pre = [stp + t[:t.index("($o)") + 1] for t in sys.argv[3:]]
for l in out.split("\n"):
    for p in pre:
        if l.startswith(p):
            r = l[len(p):]
            print(r[:r.index(")")] if ")" in r else "unclosed"); sys.exit(0)
print("none")' "$1" "$(qtv108 inf108.stopp)" "$(qtv108 p4.mgnot)" "$(qtv108 p4.mgabs)" 2>/dev/null || echo unread
}
nb108() { if [ "$1" = on ]; then : > "$SB/web/.noboot107"; chmod 644 "$SB/web/.noboot107"; else rm -f "${SB:?}/web/.noboot107"; fi; }   # nb108 on|off — H1 (.noboot107): the stand-in answers 503 and boots nothing
# ── 2a — present and whole (S0): GO; MG-G1's ok line names the ledger's own applied_at; QF-G2 passes 092 over; the file and
# the store row agree on every LK key (the control 3c's one disagreement reads against). No MG_G1= is written by any mode —
# QD5 retired 5.18.107's writer; the same reading finds it in 5.18.107's own script. ──
fresh108; O2A108="$(run108c --check)"; T2A108="$(last108)"; a13keep108 "108-2a" "$O2A108" >/dev/null
AT2A108="$(mgat108 "$O2A108")"
check "$(checkgo108 "$O2A108")|$(okline "$O2A108" MG-G1 "$MGA108$AT2A108$MGB108")|$( [ "$AT2A108" = "$(iso108 "$(kv108 "$LX0_108" at092)")" ] && echo ledger)|$(okline "$O2A108" QF-G2 "$(qtr108 qfg2108 '$BASELINE_VERSION' "$BV108")")|$(grep -cF -- "$(qtv108 neg092108)" <<<"$O2A108")|$( [ "$(grep -lF -- "$(qtv108 neg092108)" "$R107"/run-*.txt 2>/dev/null | grep -c .)" -ge 1 ] && echo read107)|$(noteline "$O2A108" LK-G1 "$(pf108 p4.lkdis -)")" \
      "yesnono0|0|0|samekey|0|yes|ledger|yes|0|read107|yes" \
  "108-2a 092 present and whole (S0): GO, nothing changed; MG-G1's ok line — its checksum, 5 of 5, its five objects — names the ledger's own applied_at ($AT2A108, this rehearsal's reader's); QF-G2 passes 092 over, no line logged; no 'negative control (092)' line — $BV108's, retired (QD5): $V108's script holds none (108-0q), the script's static truth, and the same reading finds it in $BV108's own runs; LK-G1: file and store disagree on no key"
check "$(grep -cF -- "$(qtv108 p4.mgg1w)" "$DEPLOY108")|$(grep -cF -- "$(qtv108 p4.mgca2w)" "$DEPLOY108")|$( [ "$(grep -cF -- "$(qtv108 p4.mgg1w)" "$DEPLOY107")" -ge 1 ] && [ "$(grep -cF -- "$(qtv108 p4.mgca2w)" "$DEPLOY107")" -ge 1 ] && echo read107)|$(states108)" "0|0|read107|0" \
  "108-2a' MG_G1= and MG_CA2_SEEN= are written by no line of $V108's script (QD5) — the same reading finds 5.18.107's writers in its own script — and the --check left no state file"
# ── 2b — absent (rh108-seed ledger092 absent: the five objects dropped, the two rows deleted, the book kept first), H1 armed
# so no boot of $BV108's runner applies it again during the run: MG-G1's "open the plugin in uCRM once", nothing changed, and
# the plant held. Its weakened copy (the stop made a no-op) reaches QF-G2's pairing instead — caught. ──
nb108 on
X2B108="$(seedk108 "$(pinroot108)" ledger092 l108-2b '"what":"absent"')"
check "$(sd108 "$X2B108" fixture)|$(sd108 "$X2B108" kept)|$(sd108 "$X2B108" mig092)|$(sd108 "$X2B108" sc)|$(sd108 "$X2B108" objects)|$(sd108 "$X2B108" table)|$(ledger108)|$(logsha108)" \
      "1|book|0|missing|0/5|0|mig092=0 wa_no_ai=none|$L0_108" "108-2b0 092 absent, a FIXTURE: its five objects dropped, its _schema_checks row and ledger row deleted, the book kept first; migration.log untouched; H1 armed (no boot)"
RD2B108="$(sed -nE 's/^"(.*)"\)$/\1/p' <<<"$(qtv108 p4.mgabslab)")"   # the reading the script's own case takes as absent
D94_108="$(data94)"; fresh108; O2B108="$(run108c --check)"; a13keep108 "108-2b" "$O2B108" >/dev/null
nogo108 "108-2b MG-G1 refuses 092 absent: 'its code has not opened this book yet … Open the plugin in uCRM once, then run this again', naming its reading, nothing changed" \
  "$(qtv108 inf108.stopp)$(qtr108 p4.mgabs '$o' "$RD2B108" '$BASELINE_VERSION' "$BV108")" "$O2B108" "$D94_108" "$P107"
check "$(mgo108 "$O2B108")|$(ledger108)|$(logsha108)" "$RD2B108|mig092=0 wa_no_ai=none|$L0_108" "108-2b' the reading named is the one the script's own case takes as absent; after the run 092 is still absent and migration.log unchanged: the plant held — no boot during the run"
MGABSW108="$(python3 -I -c 'import sys; a = sys.argv[1]; i = a.index("stop \""); print("MG_G1=absent; : " + a[i + 5:])' "$(qtv108 p4.mgabsa)")"
anc108 mgabs108 "$(qtv108 p4.mgabsa)" "$MGABSW108"
mutant108 w108-2b-mg mgabs108 -- --check; a13keep108 "108-2b-w" "$MUT108" >/dev/null
check "$(has "$MUT108" "$(qtv108 inf108.stopp)$MGNO108")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtv108 p4.qfg2no)")|$(has "$MUT108" "$(qtr108 p4.qfg2pair '${MG_G1:-not-read}' absent)")|$MUTRC108|$(ledger108)" \
      "no|yes|yes|1|mig092=0 wa_no_ai=none" "108-2b-w a weakened copy whose absent branch sets MG_G1=absent and stops nothing: no MG-G1 refusal, and QF-G2 stops on its pairing (MG-G1:absent) — caught (the script stops at MG-G1's own words); the live book untouched (the trial is on a copy)"
# ── 2b′ — the remedy as worded: H1 disarmed, the plugin opened once (boot108: $BV108's runner on the live book) — 092 applied
# again, one OK line logged, a later applied_at; the --check GO, naming that time. Then the plant's keep put back (the book
# as kept — moved since: the boot changed it) and reset108 (migration.log's added line goes with the snapshot). ──
nb108 off
BT2B108="$(boot108 "108-2b-remedy")"; LX2B108="$(ledgerx108)"
check "$BT2B108|$(kv108 "$LX2B108" mig092)|$(kv108 "$LX2B108" sc092)|$(kv108 "$LX2B108" obj092)|$( [ "$(n103 "$(kv108 "$LX2B108" at092)")" -gt "$(n103 "$(kv108 "$LX0_108" at092)")" ] && echo later)|$(( $(n103 "$(kv108 "$(log108)" ok)") - $(n103 "$OK0_108") ))" \
      "booted|1|5/5|5|later|1" "108-2b'0 'open the plugin once': one boot of the installed store ($BV108's runner) applies 092 again — one ledger row, its _schema_checks row 5/5, its five objects, a later applied_at — and logs one OK line"
fresh108; O2BB108="$(run108c --check)"; a13keep108 "108-2b-remedy" "$O2BB108" >/dev/null
check "$(checkgo108 "$O2BB108")|$(okline "$O2BB108" MG-G1 "$MGA108$(iso108 "$(kv108 "$LX2B108" at092)")$MGB108")|$(mgat108 "$O2BB108" | grep -cxF -- "$AT2A108")" \
      "yesnono0|0|0|samekey|0|yes|0" "108-2b' the remedy as worded holds: the --check GO, MG-G1 whole, naming the new applied_at — never S0's"
U2B108="$(seedk108 "$(pinroot108)" ledger092_undo l108-2b '"what":"absent"')"
check "$(sd108 "$U2B108" put_back)|$(sd108 "$U2B108" since)|$(kept108)" "book|moved|0" "108-2b'* the plant's keep put back: the book as kept (since=moved — the boot changed it after the plant, as the remedy does)"
reset108 "108-2b-reset"
check "$(bookdig108)|$(logsha108)|$(ledgerx108)|$(kept108)|$(LEFT108)" "$B0_108|$L0_108|$LX0_108|0|none" "108-2b'** S0 again by reset108: the book, migration.log (its added OK line gone with the snapshot) and the ledger as at S0, nothing kept, no trigger armed"
# ── 2c, 2c′ — a 092 that is not whole without a ledger row (QF.15.7: never "open the plugin once"): its objects kept (2c), or
# only the table and its index (2c′); H1 armed (a boot would run 092 over the objects). 2c's weakened copy widens the
# absent branch to any object count: it reads the "open the plugin" wording — caught. ──
nb108 on
X2C108="$(seedk108 "$(pinroot108)" ledger092 l108-2c '"what":"noledger"')"
RD2C108="mig092=$(sd108 "$X2C108" mig092) cks=- sc=$(sd108 "$X2C108" sc) objects=$(sd108 "$X2C108" objects) objsql=same table=$(sd108 "$X2C108" table) at=-"
check "$(sd108 "$X2C108" fixture)|$(sd108 "$X2C108" objects)|$(sd108 "$X2C108" table)|$(ledger108)" "1|5/5|1|mig092=0 wa_no_ai=table" "108-2c0 092's objects with no ledger row and no _schema_checks row, a FIXTURE, the book kept first"
D94_108="$(data94)"; fresh108; O2C108="$(run108c --check)"; a13keep108 "108-2c" "$O2C108" >/dev/null
nogo108 "108-2c MG-G1 refuses objects without a ledger row as not whole — never 'open the plugin once' — naming its reading, nothing changed" "$(qtv108 inf108.stopp)$(qtr108 p4.mgnot '$o' "$RD2C108")" "$O2C108" "$D94_108" "$P107"
check "$(mgo108 "$O2C108")|$(ledger108)|$(logsha108)" "$RD2C108|mig092=0 wa_no_ai=table|$L0_108" "108-2c' the reading named ($RD2C108); the plant held, migration.log unchanged"
anc108 mglab108 "$(qtv108 p4.mgabslab)" "$(sed -E 's/objects=.*$/objects="*)/' <<<"$(qtv108 p4.mgabslab)")"
mutant108 w108-2c-lab mglab108 -- --check; a13keep108 "108-2c-w" "$MUT108" >/dev/null
check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.mgabs '$o' "$RD2C108" '$BASELINE_VERSION' "$BV108")")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.mgnot '$o' "$RD2C108")")|$MUTRC108" \
      "yes|no|1" "108-2c-w a weakened copy whose absent branch takes any object count reads 'open the plugin in uCRM once' over objects that exist — caught (the script says not whole)"
U2C108="$(seedk108 "$(pinroot108)" ledger092_undo l108-2c '"what":"noledger"')"
check "$(sd108 "$U2C108" since)|$(ledger108)|$(bookdig108)|$(kept108)" "as-planted|mig092=1 wa_no_ai=table|$B0_108|0" "108-2c* put back: the book as kept, as at S0"
X2CC108="$(seedk108 "$(pinroot108)" ledger092 l108-2cc '"what":"someobjects"')"
RD2CC108="mig092=$(sd108 "$X2CC108" mig092) cks=- sc=$(sd108 "$X2CC108" sc) objects=$(sd108 "$X2CC108" objects) objsql=differs table=$(sd108 "$X2CC108" table) at=-"
check "$(sd108 "$X2CC108" fixture)|$(sd108 "$X2CC108" objects)|$(sd108 "$X2CC108" table)|$(ledger108)" "1|2/5|1|mig092=0 wa_no_ai=table" "108-2c'0 092's three triggers dropped and its two rows deleted, its table and index kept, a FIXTURE"
D94_108="$(data94)"; fresh108; O2CC108="$(run108c --check)"; a13keep108 "108-2c2" "$O2CC108" >/dev/null
nogo108 "108-2c' MG-G1 refuses some objects as not whole, nothing changed" "$(qtv108 inf108.stopp)$(qtr108 p4.mgnot '$o' "$RD2CC108")" "$O2CC108" "$D94_108" "$P107"
check "$(mgo108 "$O2CC108")|$(ledger108)" "$RD2CC108|mig092=0 wa_no_ai=table" "108-2c'' the reading named ($RD2CC108); the plant held"
U2CC108="$(seedk108 "$(pinroot108)" ledger092_undo l108-2cc '"what":"someobjects"')"
check "$(sd108 "$U2CC108" since)|$(ledger108)|$(bookdig108)|$(kept108)" "as-planted|mig092=1 wa_no_ai=table|$B0_108|0" "108-2c'* put back: as at S0"
# ── 2d, 2e, 2f — a 092 the runner recorded: its _schema_checks row taken out (partial), its ledger checksum another md5,
# its table renamed — rh107-seed.php's own forms (the book or the row kept first in KEEP107; map-cases: its existing ops).
# Each refused as not whole, naming its reading. The weakened copy accepts any recorded 092 as whole: MG-G1 then reads ok
# and QF-G2 stops on its trial copy's reading, the same reading — caught on all three (the trial copy a second floor). ──
MGPW108="$(python3 -I -c 'import sys; a = sys.argv[1]; print(a[:a.index(" ") + 1] + a[a.index("\"*)"):])' "$(qtv108 p4.mgprlab)")"
anc108 mgpr108 "$(qtv108 p4.mgprlab)" "$MGPW108"
for c108 in partial:2d checksum:2e rename:2f; do
  w108="${c108%%:*}"; l108="108-${c108##*:}"
  X108="$(seedk107 "$(pinroot107)" ledger092 "f108-${c108##*:}" "\"what\":\"$w108\"")"; LXF108="$(ledgerx108)"
  case "$w108" in
    partial) RD108="mig092=1 cks=${PIN092MD5_108:0:16} sc=missing objects=5/5 objsql=same table=1 at=$AT2A108"; P108W="$(kv108 "$LXF108" sc092)|$(sd107 "$X108" removed)"; P108E="missing|1" ;;
    checksum) RD108="mig092=1 cks=$(sd107 "$X108" now) sc=5/5 objects=5/5 objsql=same table=1 at=$AT2A108"; P108W="$(sd107 "$X108" was)|$(kv108 "$LXF108" cks092)"; P108E="${PIN092MD5_108:0:16}|$(sd107 "$X108" now)" ;;
    rename) RD108="mig092=1 cks=${PIN092MD5_108:0:16} sc=5/5 objects=$(kv108 "$LXF108" obj092)/5 objsql=differs table=0 at=$AT2A108"; P108W="$(sd107 "$X108" table)|$(ledger108)|$(kv108 "$LXF108" obj092)"; P108E="0|mig092=1 wa_no_ai=renamed|4" ;;   # review 1, P4-1: built as the others are, never read back from the run — the ledger's obj092 (pinned 4 in 2f0: the table renamed, its index and three triggers kept), so the pin's five against four, differs
  esac
  check "$(sd107 "$X108" fixture)|$P108W|$(kv108 "$LXF108" mig092)" "1|$P108E|1" "${l108}0 092 $( case "$w108" in partial) echo "recorded without its _schema_checks row" ;; checksum) echo "recorded with another md5 in the ledger" ;; *) echo "recorded, its table renamed (its index and three triggers kept: 4 of the five names)" ;; esac ), a FIXTURE of rh107-seed.php's (the book or the row kept first)"
  D94_108="$(data94)"; fresh108; O108="$(run108c --check)"; a13keep108 "$l108" "$O108" >/dev/null
  nogo108 "$l108 MG-G1 refuses a recorded 092 that is not whole, naming its reading, nothing changed" "$(qtv108 inf108.stopp)$(qtr108 p4.mgnot '$o' "$RD108")" "$O108" "$D94_108" "$P107"
  check "$(mgo108 "$O108")|$(kv108 "$RD108" mig092)|$(kv108 "$RD108" cks)|$(kv108 "$RD108" sc)|$(kv108 "$RD108" table)|$(kv108 "$RD108" at)" \
        "$RD108|1|$( [ "$w108" = checksum ] && sd107 "$X108" now || echo "${PIN092MD5_108:0:16}")|$( [ "$w108" = partial ] && echo missing || echo 5/5)|$( [ "$w108" = rename ] && echo 0 || echo 1)|$AT2A108" \
    "${l108}' the reading named: mig092=1, the checksum the ledger holds, $( [ "$w108" = partial ] && echo "sc=missing" || echo "sc=5/5"), $( [ "$w108" = rename ] && echo "table=0" || echo "table=1"), applied at S0's time"
  mutant108 "w108-${c108##*:}-pr" mgpr108 -- --check; a13keep108 "$l108-w" "$MUT108" >/dev/null
  check "$(has "$MUT108" "$(qtv108 inf108.stopp)$MGNO108")|$(okline "$MUT108" MG-G1 "$MGA108")|$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtv108 p4.qfg2no)")|$(has "$MUT108" "$(qtr108 p4.qfg2trial '${QF_G2_MG:-unread}' "$RD108")")|$MUTRC108" \
        "no|yes|yes|yes|1" "${l108}-w a weakened copy accepting any recorded 092 as whole: MG-G1 reads ok over it, and QF-G2 stops on 092 on its trial copy, the same reading — caught; the trial copy's reading is a second floor"
  U108="$(seedk107 "$(pinroot107)" ledger092_undo "f108-${c108##*:}" "\"what\":\"$w108\"")"
  check "$(sd107 "$U108" fixture)|$(ledgerx108)|$(bookdig108)|$(logsha108)|$(kept107)" "1|$LX0_108|$B0_108|$L0_108|0" "${l108}* put back: the ledger, the book and migration.log as at S0, nothing kept"
done
nb108 off
check "$(ledgerx108)|$(bookdig108)|$(logsha108)|$(kept108)|$(kept107)|$(snapeq108)|$(LEFT108)|$(live)|$(ancc108)" "$LX0_108|$B0_108|$L0_108|0|0|same|none|$P107|0|$(ls "$AN108"/*.a 2>/dev/null | grep -c .)|-" \
  "108-2z S0 again: 092 whole as at S0, the book and migration.log as at S0, nothing kept, the snapshot's files, H1 disarmed, $P107 serving; every anchor so far the script's own text, once"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-3 — stage A's new readings (map-cases 108-3): NS-G1 on Part QF's two switches in each of the four places, K, Q and W.1
# reported and never judged (QD10, QD11); NS-B1 at the DEPLOY hold; the archived uCRM service plans (SA, SA-G1; QD18);
# QF-N5 on master's own lines (QD19); the settings text (QD17). 3h and 3j′ turn K off and on again with 5.18.107's own
# printed lines (design §F step 2); every other plant is a FIXTURE, said so, kept first and put back.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-3. stage A's new readings: NS-G1 on Part QF's two switches in each place (K, Q and W.1 reported, never judged), NS-B1 at the DEPLOY hold, the archived uCRM plans (SA, SA-G1), QF-N5 on master's own lines, the settings text =="
nsm108() { local k o=""; for k in "$@"; do o="$o; $k in k, s"; done; printf '%s' "${o#; }"; }   # nsm108 KEY… — ns_say's words for each KEY on in k and s
NSCAPS108="$(qtv108 p4.nscaps)"; NSB1T108="$(qtv108 p4.nsb1t)"
NSCOPIED108="$(sed -nE 's/^.*&& echo "([^"]+)" \|\| echo "[^"]+"\)"$/\1/p' <<<"$(qtv108 p4.nsdone)")"; NSCHANGED108="$(sed -nE 's/^.*\|\| echo "([^"]+)"\)"$/\1/p' <<<"$(qtv108 p4.nsdone)")"
nsno108() {   # nsno108 CODE NS-SAY caps|nocaps — NS-G1's (or NS-B1's) refusal of a switch on, as the script words it: the registered
              # line rendered — the places as ns_say says them, the p/d capitals sentence or none, NS-B1's tail, its own "$done"
  qtr108 p4.nsline "$(qtv108 p4.nscasep)" "$( [ "$3" = caps ] && printf '%s' "$NSCAPS108")" "$(qtv108 p4.nsb1p)" "$( [ "$1" = NS-B1 ] && printf '%s' "$NSB1T108")" \
         '$(ns_say "$n")' "$2" '$EXPECTED_VERSION' "$V108" '$BASELINE_VERSION' "$BV108" '$done' "$( if [ "$1" = NS-B1 ]; then printf '%s' "$NSCOPIED108"; else printf '%s' "$NSCHANGED108"; fi)" '$c' "$1"
}
check "$( [ -n "$NSCOPIED108" ] && [ -n "$NSCHANGED108" ] && [ "$NSCOPIED108" != "$NSCHANGED108" ] && echo words)|$(case "$(qtv108 p4.nscasep)" in *"$NSCAPS108"*) echo caps ;; esac)|$(case "$(qtv108 p4.nsb1p)" in *"$NSB1T108"*) echo tail ;; esac)|$(case "$(qtv108 p4.nscasep)" in "$(qtv108 p4.nspdanc)"*) echo anchor ;; esac)|$(case "$(qtv108 p4.nsline)" in *"$(qtv108 p4.nscasep)"*"$(qtv108 p4.nsb1p)"*) echo line ;; esac)|$(case "$(nsno108 NS-G1 'quote_fees_enabled in p' caps)" in '<'*|*'$'*) echo unrendered ;; *"$NSCAPS108"*) echo rendered ;; esac)" \
      "words|caps|tail|anchor|line|rendered" \
  "108-3-0 NS-G1's and NS-B1's refusal line read from the script's one registered line, its p/d capitals sentence and NS-B1's tail inside it, its 'Nothing was copied'/'Nothing was changed' its own; the p/d weakened copy's anchor the start of that sentence's case; the line renders whole"
NSPDW108="$(t="$(qtv108 p4.nspdanc)"; printf '%s' "${t%% in *} in *:x*) printf")"   # the p/d wording's weakened copy (map-cases 108-3): the capitals sentence keyed on no place
anc108 nspd108 "$(qtv108 p4.nspdanc)" "$NSPDW108"
# ── 3a, 3b — a switch on in p, in d (each a FIXTURE: no release writes these files, and $BV108's tools refuse both keys): NO-GO
# naming key and place, never a value, with the capitals sentence (send the log first: the repair writes k and s only), no
# command printed; LK-G1 holds the setting as a note. Their weakened copy loses the capitals sentence on both — caught. ──
for c108 in p:quote_fees_enabled:3a d:connection_quote_full_enabled:3b; do
  pl108="${c108%%:*}"; k108="${c108#*:}"; k108="${k108%%:*}"; l108="108-${c108##*:}"
  X108="$(fxs107 "$pl108" "ns${c108##*:}108" "{\"$k108\":\"1\"}")"
  D94_108="$(data94)"; fresh108; O108="$(run108c --check)"; a13keep108 "$l108" "$O108" >/dev/null
  nogo108 "$l108 NS-G1 refuses $k108 on in $pl108 (a FIXTURE, '1'): naming the key and the place, never a value, nothing changed" \
    "$(qtv108 inf108.stopp)$(nsno108 NS-G1 "$k108 in $pl108" caps)" "$O108" "$D94_108" "$P107"
  check "$(sd106 "$X108" 0 fixture)|$(noteline "$O108" LK-G1 "$(qtv108 p4.lkheld)")|$(six108 "$O108")" "true|yes|0" \
    "${l108}' the capitals sentence (WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE), the repair named in prose and no command line printed; LK-G1 notes the setting held by a config.json, compared after the copy"
  mutant108 "w108-${c108##*:}-pd" nspd108 -- --check; a13keep108 "$l108-w" "$MUT108" >/dev/null
  check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(nsno108 NS-G1 "$k108 in $pl108" nocaps)")|$(grep -cF -- "$NSCAPS108" <<<"$MUT108")|$MUTRC108" "yes|0|1" \
    "${l108}-w a weakened copy keying the capitals sentence on no place refuses the same plant without it — caught (the script prints it)"
  check "$(sd106 "$(fxb107 "$pl108" "ns${c108##*:}108")" 0 fixture)|$(nskept107)|$(snapeq108)|$(data94)" "true|0|same|$D0_108" "${l108}* put back: the file byte for byte, nothing kept"
done
# ── 3c — k alone ('yes': on): NO-GO without the capitals sentence; LK-G1 names the one key where the file and the store row
# disagree (2a read none) ──
X3C108="$(fxs107 k ns3c108 '{"quote_fees_enabled":"yes"}')"
D94_108="$(data94)"; fresh108; O3C108="$(run108c --check)"; a13keep108 "108-3c" "$O3C108" >/dev/null
nogo108 "108-3c NS-G1 refuses quote_fees_enabled on in k alone (a FIXTURE, 'yes'), nothing changed" "$(qtv108 inf108.stopp)$(nsno108 NS-G1 'quote_fees_enabled in k' nocaps)" "$O3C108" "$D94_108" "$P107"
check "$(sd106 "$X3C108" 0 fixture)|$(noteline "$O3C108" LK-G1 "$(pf108 p4.lkdis quote_fees_enabled)")|$(grep -cF -- "$NSCAPS108" <<<"$O3C108")|$(six108 "$O3C108")" "true|yes|0|0" \
  "108-3c' no capitals sentence (k and s are the repair's own places), no command line; LK-G1: file and store disagree on quote_fees_enabled alone"
check "$(sd106 "$(fxb107 k ns3c108)" 0 fixture)|$(nskept107)|$(snapeq108)|$(data94)" "true|0|same|$D0_108" "108-3c* put back"
# ── 3d — the store row alone, an integer (rh108-seed store_keys108, through the store's own save(): a FIXTURE) ──
X3D108="$(seedk108 "$PD" store_keys108 ns3d108 '"keys":{"connection_quote_full_enabled":1}')"
check "$(sd108 "$X3D108" fixture)|$(sd108 "$X3D108" places)|$(sd108 "$X3D108" file)|$(js108 connection_quote_full_enabled)|$(jv108 connection_quote_full_enabled)" "1|s|unchanged|1|absent" \
  "108-3d0 connection_quote_full_enabled 1 (an integer) in the store row alone, a FIXTURE: kyc_config.json unchanged"
D94_108="$(data94)"; fresh108; O3D108="$(run108c --check)"; a13keep108 "108-3d" "$O3D108" >/dev/null
nogo108 "108-3d NS-G1 refuses connection_quote_full_enabled on in s (the store row the staff summary reads first), nothing changed" "$(qtv108 inf108.stopp)$(nsno108 NS-G1 'connection_quote_full_enabled in s' nocaps)" "$O3D108" "$D94_108" "$P107"
U3D108="$(seedk108 "$PD" store_keys108_undo ns3d108)"
check "$(sd108 "$U3D108" since)|$(js108 connection_quote_full_enabled)|$(bookdig108)|$(kept108)|$(snapeq108)" "as-planted|absent|$B0_108|0|same" "108-3d* put back: the store row's text byte for byte (the book's digest as at S0)"
# ── 3e — both switches on in k and s through PluginConfig::saveOverrides — the generic writer the refusal names (rh108-seed
# setk108; its boot may log a carried WARNING: migration.log kept first and put back) ──
pk108 mlog3e108 "$DATA/migration.log"
X3E108="$(seedk108 "$PD" setk108 ns3e108 '"keys":{"quote_fees_enabled":"1","connection_quote_full_enabled":"1"}')"
check "$(sd108 "$X3E108" fixture)|$(sd108 "$X3E108" places)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" '0|k,s|"1"|"1"|"1"|"1"' \
  "108-3e0 both switches '1' in kyc_config.json and the store row together, through the release's own saveOverrides ($(sd108 "$X3E108" boot_warnings) carried WARNING line(s) its boot logged; migration.log kept first)"
D94_108="$(data94)"; fresh108; O3E108="$(run108c --check)"; a13keep108 "108-3e" "$O3E108" >/dev/null
nogo108 "108-3e NS-G1 refuses both switches on in k and s, by key and place, nothing changed" "$(qtv108 inf108.stopp)$(nsno108 NS-G1 'quote_fees_enabled in k, s; connection_quote_full_enabled in k, s' nocaps)" "$O3E108" "$D94_108" "$P107"
U3E108="$(seedk108 "$PD" setk108_undo ns3e108)"
check "$(sd108 "$U3E108" since_k)|$(sd108 "$U3E108" since_s)|$(pb108 mlog3e108)|$(logsha108)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(bookdig108)|$(snapeq108)|$(kept108)" \
      "as-planted|as-planted|same|$L0_108|absent|absent|$B0_108|same|0" "108-3e* put back: kyc_config.json and the store row byte for byte, migration.log as at S0, nothing kept"
# ── 3f — off values left present, each place by its own writer: p '0', d 'off', k 'false' and '', s 0 for both: NS-G1 ok
# (not presence), GO; LK-G1 holds the settings in p and d as notes ──
X3FP108="$(fxs107 p ns3fp108 '{"quote_fees_enabled":"0"}')"; X3FD108="$(fxs107 d ns3fd108 '{"connection_quote_full_enabled":"off"}')"
X3FK108="$(fxs107 k ns3fk108 '{"quote_fees_enabled":"false","connection_quote_full_enabled":""}')"
X3FS108="$(seedk108 "$PD" store_keys108 ns3fs108 '"keys":{"quote_fees_enabled":0,"connection_quote_full_enabled":0}')"
fresh108; O3F108="$(run108c --check)"; a13keep108 "108-3f" "$O3F108" >/dev/null
check "$(sd106 "$X3FP108" 0 fixture)$(sd106 "$X3FD108" 0 fixture)$(sd106 "$X3FK108" 0 fixture)|$(sd108 "$X3FS108" places)|$(checkgo108 "$O3F108")|$(okline "$O3F108" NS-G1 "$(qtv108 nsok108)")|$(noteline "$O3F108" LK-G1 "$(qtv108 p4.lkheld)")" \
      "truetruetrue|s|yesnono0|0|0|samekey|0|yes|yes" \
  "108-3f off values left present — p '0', d 'off', k 'false' and '', s 0 (each place's own FIXTURE writer): NS-G1 reads both off in all four places (an off value present is off), GO, nothing changed; LK-G1 notes the settings held by a config.json"
U3FS108="$(seedk108 "$PD" store_keys108_undo ns3fs108)"
check "$(sd108 "$U3FS108" since)|$(sd106 "$(fxb107 k ns3fk108)" 0 fixture)$(sd106 "$(fxb107 d ns3fd108)" 0 fixture)$(sd106 "$(fxb107 p ns3fp108)" 0 fixture)|$(nskept107)|$(kept108)|$(snapeq108)|$(bookdig108)" "as-planted|truetruetrue|0|0|same|$B0_108" "108-3f* put back, each place byte for byte"
# ── 3g — the rule's control: a weakened copy counting '1' among the off values — its in-memory '1' then reads off and NS-G1
# refuses NOT ESTABLISHED on S0, which 2a's --check read GO: the GO depends on the control ──
NSCW108="$(python3 -I -c 'import sys; a = sys.argv[1]; assert a.endswith("; };"); print(a[:-4] + " || $v === \x271\x27; };")' "$(qtv108 p4.nsctlanc)")"
anc108 nsctl108 "$(qtv108 p4.nsctlanc)" "$NSCW108"
mutant108 w108-3g-ctl nsctl108 -- --check; a13keep108 "108-3g" "$MUT108" >/dev/null
check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.nsctlno '$(qf_kv "$o" nsctl)' bad '$c' NS-G1)")|$(has "$MUT108" "  $V108$(qtv108 inf108.checkgo)")|$MUTRC108|$(has "$O2A108" "  $V108$(qtv108 inf108.checkgo)")" \
      "yes|no|1|yes" "108-3g a weakened copy counting '1' as off: NS-G1 refuses NOT ESTABLISHED — the switch rule's controls did not hold (nsctl=bad) — on the state 2a read GO: caught, and the GO rests on the control"
# ── 3i — a YES setting set (connection_quote_yes_hours, k and s, through saveOverrides): GO, noted per place by key name ──
pk108 mlog3i108 "$DATA/migration.log"
X3I108="$(seedk108 "$PD" setk108 ns3i108 '"keys":{"connection_quote_yes_hours":"24"}')"
fresh108; O3I108="$(run108c --check)"; a13keep108 "108-3i" "$O3I108" >/dev/null
check "$(sd108 "$X3I108" places)|$(checkgo108 "$O3I108")|$(noteline "$O3I108" NS-G1 "$(qtr108 nsyes108 '$( [ "$t" = "-" ] && echo "none set" || ns_say "$t")' 'connection_quote_yes_hours in k, s')")" "k,s|yesnono0|0|0|samekey|0|yes" \
  "108-3i a YES setting set in k and s (connection_quote_yes_hours): GO — none acts while connection_quote_full_enabled is off — and NS-G1 notes it by key name and place, never a value"
U3I108="$(seedk108 "$PD" setk108_undo ns3i108)"
check "$(sd108 "$U3I108" since_k)|$(sd108 "$U3I108" since_s)|$(pb108 mlog3i108)|$(logsha108)|$(snapeq108)|$(bookdig108)|$(kept108)" "as-planted|as-planted|same|$L0_108|same|$B0_108|0" "108-3i* put back"
# ── 3h — K off by $BV108's own printed line (107-8's KOFF107, as printed), never judged (QD10): GO, K's switch gone from the
# note of the three as found. Then K on again by its printed line (KON107): every key's value and the data as at S0 (after
# 3i, so that no byte-level reading follows it before 108-3z's reset) ──
OK3H108="$(run_line108c "" "$KOFF107")"; RK3H108="$(rc108)"
check "$RK3H108|$(has "$OK3H108" '  quoted_no_prices_enabled = 0')|$(jv108 quoted_no_prices_enabled)|$(kvs108 sjv quoted_no_prices_enabled)" '0|yes|"0"|"0"' "108-3h0 K off by $BV108's set_config, its printed line run as printed: '  quoted_no_prices_enabled = 0', exit 0, '0' in kyc_config.json and in the store row"
fresh108; O3H108="$(run108c --check)"; a13keep108 "108-3h" "$O3H108" >/dev/null
check "$(checkgo108 "$O3H108")|$(okline "$O3H108" NS-G1 "$(qtv108 nsok108)")|$(noteline "$O3H108" NS-G1 "$(qtr108 nsfnote108 '$c' NS-G1)$(qtr108 nsfon108 '$(ns_say "$f")' "$(nsm108 $(for k108 in $NSFK108; do [ "$k108" = quoted_no_prices_enabled ] || echo "$k108"; done))")")" \
      "yesnono0|0|0|samekey|0|yes|yes" "108-3h K off is the owner's, never judged: GO, NS-G1 ok on Part QF's two switches, and the note of K's, Q's and W.1's switches as found lists Q's and W.1's alone"
OK3HB108="$(run_line108c "" "$KON107")"
check "$(rc108)|$(has "$OK3HB108" '  quoted_no_prices_enabled = 1')|$(jv108 quoted_no_prices_enabled)|$(kvs108 sjv quoted_no_prices_enabled)|$(digest108)|$(data94)|$(r="$(dgr108)"; echo "${r#*:}")" "0|yes|\"1\"|\"1\"|$DG0_108|$D0_108|-:k" \
  "108-3h* K on again by its printed line: '1' in both places; every ladder and \$X key's value in the four places and the data as at S0, no place unread (dgr108)"
echo "  note  RH-NOTE 108-3h: after K off and on by $BV108's own set_config, the snapshot's files read $(snapeq108) and the book's digest $( [ "$(bookdig108)" = "$B0_108" ] && echo "as at S0" || echo "moved") — the values are S0's (above); the bytes are the writer's, and 108-3z's reset108 returns S0 byte for byte"
# ── NS-B1 at the DEPLOY hold (I4: ns_check NS-B1 in qf_keep_and_baseline, before LK-B1's comparison and its 6 s pause) ──
LKB1P108="$(sed -E 's/\$\{d:-.*$//' <<<"$(qtv108 p4.lkb1line)")"   # LK-B1's refusal, up to its list of keys
# 3j — Part QF's switch turned on in k while the run waits at Type DEPLOY (a FIXTURE writer: $BV108's set_config refuses it)
D94_108="$(data94)"
csb1run108 "108-3j" "$DEPLOY108" -- fxsh107 k nsb1108 '{"connection_quote_full_enabled":"1"}'; a13keep108 "108-3j" "$HOLDOUT108" >/dev/null
check "$HOLDSAW108|$HOLDRC108|$(went108 "$HOLDOUT108")|$(has "$HOLDOUT108" "$(qtv108 inf108.stopp)$(nsno108 NS-B1 'connection_quote_full_enabled in k' nocaps)")|$(has "$HOLDOUT108" "$(qtv108 p4.further)")|$(has "$HOLDOUT108" "$(qtv108 p4.lkb1ok)")|$(has "$HOLDOUT108" "$LKB1P108")|$(has "$HOLDOUT108" "$(qtv108 p4.wait6)")|$(rc108)|$(live)|$(installed108 "$B108F")" \
      "yes|0|yesyes|yes|yes|no|no|no|1|$P107|0" \
  "108-3j NS-B1: connection_quote_full_enabled on in k after stage A (a FIXTURE at Type DEPLOY): refused after DEPLOY — 'it was turned on during this run, after stage A. Nothing was copied' — 'Nothing further was done', exit 1; no LK-B1 line, no 6 s pause; $P107 serving, every file $BV108's"
tidy108 "108-3j"
check "$(sd106 "$(fxb107 k nsb1108)" 0 fixture)|$(nskept107)|$(data94)|$(states108)|$(backups108)|$(keysum108)" "true|0|$D94_108|0|0|nokey" "108-3j* put back: the data as before the run; the refused deploy's state file, backup and LK key moved into its case folder"
anc108 nsb1108 "$(qtv108 p4.nsb1call)" ": $(qtv108 p4.nsb1call)"
WK3J108="$(weak108 w108-3j-nsb1 nsb1108)"; D94_108="$(data94)"
R108_MUTANT_OUT=1 csb1run108 "108-3j-w" "$WK3J108" -- fxsh107 k nsb1w108 '{"connection_quote_full_enabled":"1"}'
rm -f -- "${WK3J108:?}"
check "$HOLDSAW108|$HOLDRC108|$(has "$HOLDOUT108" "$(qtv108 inf108.stopp)$(nsno108 NS-B1 'connection_quote_full_enabled in k' nocaps)")|$(has "$HOLDOUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.lkb1line '${d:-the readings differ}' 'connection_quote_full_enabled@k')")|$(rc108)|$(live)|$(installed108 "$B108F")" \
      "yes|0|no|yes|1|$P107|0" "108-3j-w a weakened copy with NS-B1 made a no-op: the same plant is refused by LK-B1's words instead (connection_quote_full_enabled@k) — caught (the script refuses it as NS-B1); nothing copied"
tidy108 "108-3j-w"
check "$(sd106 "$(fxb107 k nsb1w108)" 0 fixture)|$(nskept107)|$(data94)|$(states108)|$(backups108)" "true|0|$D94_108|0|0" "108-3j-w* put back"
# 3j′ — the control: K off by its printed line at the same hold — NS-B1 ok on Part QF's switches, then LK-B1 refuses the
# ladder key that changed (K, file and store row), nothing copied; K on again by its printed line after
csb1run108 "108-3jp" "$DEPLOY108" -- line108 "$KOFF107"; a13keep108 "108-3jp" "$HOLDOUT108" >/dev/null
check "$HOLDSAW108|$HOLDRC108|$(grep -cxF '  quoted_no_prices_enabled = 0' "$R108/logs/act-$(tag106 "108-3jp").txt" 2>/dev/null)|$(has "$HOLDOUT108" "$(qtv108 inf108.okp)$(qtv108 inf108.nsb1)$(qtv108 inf108.nsok)$(qtv108 inf108.nsb1tail)")|$(has "$HOLDOUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.lkb1line '${d:-the readings differ}' "$(lkx108 quoted_no_prices_enabled)")")|$(has "$HOLDOUT108" "$(qtv108 p4.wait6)")|$(rc108)|$(live)|$(installed108 "$B108F")" \
      "yes|0|1|yes|yes|no|1|$P107|0" \
  "108-3j' K off by its printed line at the DEPLOY hold ('  quoted_no_prices_enabled = 0'): NS-B1 ok on Part QF's two switches, read again after DEPLOY, never judging K; LK-B1 then refuses the ladder key that changed, in the file and the store row — nothing copied, exit 1, $P107 serving"
tidy108 "108-3jp"
OK3J108="$(run_line108c "" "$KON107")"
check "$(rc108)|$(has "$OK3J108" '  quoted_no_prices_enabled = 1')|$(jv108 quoted_no_prices_enabled)|$(kvs108 sjv quoted_no_prices_enabled)|$(digest108)|$(data94)|$(states108)|$(backups108)|$(r="$(dgr108)"; echo "${r#*:}")" "0|yes|\"1\"|\"1\"|$DG0_108|$D0_108|0|0|-:k" \
  "108-3j'* K on again by its printed line; every key's value and the data as at S0, no place unread (dgr108); the refused deploy's records in its case folder"
# ── SA, SA-G1 (QD18) — the rows QL-G1's own raw read of service-plans?limit=500 keeps (no request of SA's own), on the stand-in
# uCRM's state (u99_set, its base back after each case); the kits' plans from the pin's catalogue. The one real name a case
# needs — the plan the pin's standard kit names — is read here from Git into a 0600 KITN108 (design §B.5), never typed, with
# its spelling variant for 3m′, and every output is searched for both. ──
PC108=1083   # plan C's id (beside 108-pre's A and B)
KITN108="$SB/kitn108.pat"
pl3_108() {   # pl3_108 none|kit|kitvar|kit1 — the stand-in's plans for 3l and 3m: its base without A and B; or the base with plan C, a
              # copy of a base row with no flag, carrying the standard kit's plan name (kitvar: its spelling variant) and archived
              # true (kit1: archived 1). JSON, for u99_set; never printed
  python3 -I - "$U99/base.json" "$KITN108" "$PA108" "$PB108" "$PC108" "$1" <<'PY' 2>/dev/null
import json, sys
base, kn, ia, ib, ic, form = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5]), sys.argv[6]
rows = json.load(open(base, encoding='utf-8'))['plans']
assert isinstance(rows, list) and sum(1 for r in rows if isinstance(r, dict) and r.get('id') in (ia, ib)) == 2 and all(r.get('id') != ic for r in rows)
if form == 'none':
    print(json.dumps([r for r in rows if r.get('id') not in (ia, ib)]))
    sys.exit(0)
assert form in ('kit', 'kitvar', 'kit1'), form
names = [l for l in open(kn, encoding='utf-8').read().split('\n') if l]
assert len(names) == 2
src = [r for r in rows if isinstance(r, dict) and 'archived' not in r and 'isActive' not in r][0]
print(json.dumps(rows + [dict(src, id=ic, name=names[1] if form == 'kitvar' else names[0], archived=1 if form == 'kit1' else True)]))
PY
}
loose108() {   # loose108 — the stand-in's plans read archived by PHP's loose == true (the sa-true copy's rule): true=, trueids=, listed=
  python3 -I -c 'import json, sys
rows = json.load(open(sys.argv[1], encoding="utf-8")).get("plans", [])
f = lambda v: v is None or v is False or (type(v) in (int, float) and v == 0) or v in ("", "0") or v == [] or v == {}
t = [r for r in rows if isinstance(r, dict) and "archived" in r and not f(r["archived"])]
li = sum(1 for r in t if not ("isActive" in r and r["isActive"] is not None and f(r["isActive"])))
print("true=%d trueids=%s listed=%d" % (len(t), ",".join(str(x) for x in sorted(int(r.get("id", 0)) for r in t)) or "-", li))' "$U99/state.json" 2>/dev/null || echo unread
}
sapl108() {   # sapl108 PLANS-READING [TRUE-READING] — SA's plans note as the script words it for that reading (uplans108's), its
              # archived-true counts from TRUE-READING where given (loose108's): the registered note rendered
  local r="$1" t="${2:-$1}"
  printf '%s' "$(qtv108 saplans108)$(qtr108 saplanst108 '$BASELINE_VERSION' "$BV108" '$rows' "$(kv108 "$r" rows)" '$ids' "$(kv108 "$t" trueids)" '$li' "$(kv108 "$t" listed)" '$t' "$(kv108 "$t" true)")$(qtr108 sanoflag108 '$nf' "$(kv108 "$r" noflag)")"
}
SAG1NO108="$(t="$(qtv108 p4.sag1kit)"; printf '%s' "${t%%:*}")"   # "NO-GO (SA-G1)", both SA-G1 refusals' head
PL0S108="$(uplans108)"
check "$PL0S108|$(u99_state_102)|$(grep -cFf "$NAMES108" "$U99/state.json")" "$PL8_108|base|1" "108-3k0 the stand-in at S0's plans (108-pre8's A archived exactly true and B archived 1), its base; the plants' names in its state (the control of every 'none printed' below)"
# ── 3k — production's form, on 2a's --check (made on S0): A by id in the plans note, B in the capitals of the other forms,
# SA-G1 ok on the pin's kits' plans; no plan name printed. Two weakened copies on the same state: SA_KITS one more (a READER
# CONTROL: NOT ESTABLISHED where a plan reads exactly true), and archived read loosely (B counted true) — each caught ──
check "$(noteline "$O2A108" SA "$(sapl108 "$PL8_108")")|$(noteline "$O2A108" SA "$(qtr108 saother108 '$(kv "$o" otherids)' "$(kv108 "$PL8_108" otherids)" '$ot' "$(kv108 "$PL8_108" other)")")|$(okline "$O2A108" SA-G1 "$(qtr108 sag1108 '$SA_KITS' "$SAK108" '$t' "$(kv108 "$PL8_108" true)")")|$(grep -cFf "$NAMES108" <<<"$O2A108")" \
      "yes|yes|yes|0" "108-3k production's form (2a's --check, S0): SA's plans note names #$PA108 archived exactly true and in the plan list today; #$PB108 in capitals, archived in another form; SA-G1 ok on the pin's $SAK108 kits' plans; no plant name printed"
anc108 sakits108 "$(qtv108 p4.sakitsa)" "$(qtv108 p4.sakitsa)$(( $(n103 "$SAK108") + 1 )); : "
mutant108 w108-3k-kits sakits108 -- --check; a13keep108 "108-3k-kits" "$MUT108" >/dev/null
check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.sakitno '${kn:-none}' "$SAK108" '$SA_KITS' "$(( $(n103 "$SAK108") + 1 ))" '$ids' "$(kv108 "$PL8_108" trueids)" '$t' "$(kv108 "$PL8_108" true)")")|$MUTRC108" \
      "yes|1" "108-3k-kits a READER CONTROL (SA_KITS one more than the catalogue's kits): SA-G1 refuses NOT ESTABLISHED where a plan reads archived exactly true — the catalogue's count is the reading's positive control, and it bites"
anc108 satrue108 "$(qtv108 p4.satrue)" "$(t="$(qtv108 p4.satrue)"; printf '%s' "${t/===/==}")"
mutant108 w108-3k-true satrue108 -- --check; a13keep108 "108-3k-true" "$MUT108" >/dev/null; LO3K108="$(loose108)"
check "$(noteline "$MUT108" SA "$(sapl108 "$PL8_108" "$LO3K108")")|$(grep -cF -- "$(qtv108 p4.saotherw)" <<<"$MUT108")|$(okline "$MUT108" SA-G1 "$(qtr108 sag1108 '$SA_KITS' "$SAK108" '$t' "$(kv108 "$LO3K108" true)")")|$(checkgo108 "$MUT108")|$( [ "$(n103 "$(kv108 "$LO3K108" true)")" -gt "$(n103 "$(kv108 "$PL8_108" true)")" ] && echo more)" \
      "yes|0|yes|yesnono0|0|0|samekey|0|more" "108-3k-true a weakened copy reading archived loosely (== true): #$PB108's 1 counts as true — $(kv108 "$LO3K108" trueids) — and the other forms' capitals vanish: caught (the script counts exactly true)"
# ── 3l — none archived: SA's 'none archived exactly true' note and SA-G1's ok; the sa-kits control does not bite here ──
u99_set "plans=$(pl3_108 none)"; PL3L108="$(uplans108)"
check "$(u99_state_102)|$(kv108 "$PL3L108" true)|$(kv108 "$PL3L108" other)|$(kv108 "$PL3L108" rows)" "changed|0|0|$(kv108 "$PL8_108" noflag)" "108-3l0 the stand-in serves the base's plans without A and B: none with an archived flag"
fresh108; O3L108="$(run108c --check)"; a13keep108 "108-3l" "$O3L108" >/dev/null
check "$(checkgo108 "$O3L108")|$(noteline "$O3L108" SA "$(qtr108 p4.sanone '$rows' "$(kv108 "$PL3L108" rows)")$(qtr108 sanoflag108 '$nf' "$(kv108 "$PL3L108" noflag)")")|$(okline "$O3L108" SA-G1 "$(qtv108 inf108.sag1zero)")" \
      "yesnono0|0|0|samekey|0|yes|yes" "108-3l none archived: GO; SA 'none archived exactly true', the rows with no flag counted; SA-G1 ok — no plan reads archived exactly true"
mutant108 w108-3l-kits sakits108 -- --check; a13keep108 "108-3l-kits" "$MUT108" >/dev/null
check "$(checkgo108 "$MUT108")|$(okline "$MUT108" SA-G1 "$(qtv108 inf108.sag1zero)")" "yesnono0|0|0|samekey|0|yes" "108-3l-kits the same READER CONTROL here: GO — it bites only where a plan reads archived exactly true"
# ── 3m, 3m′, 3m″ — plan C archived exactly true carrying the standard kit's plan name (KITN108, read from the pin's catalogue in
# Git; 3m′ its spelling varied: case changed, spaces doubled — ShopCatalogue::nameKey's matter); then C archived 1, and the
# loose weakened copy over it. The stand-in at its base after each. ──
KN3_108="$(python3 -I - "$KITN108" <(git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null) <<'PY' 2>/dev/null
import json, os, sys
dst, cat = sys.argv[1], sys.argv[2]
d = json.load(open(cat, encoding='utf-8'))
it = [i for i in d.get('items', []) if isinstance(i, dict) and i.get('kind') == 'kit' and i.get('option') == 'standard' and isinstance(i.get('plan'), str) and i['plan'].strip()]
assert len(it) == 1, len(it)
n = it[0]['plan'].strip()
v = n.swapcase().replace(' ', '  ')
assert v != n and '\n' not in n and 'RH108SECRET' not in n
fd = os.open(dst, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
os.write(fd, (n + '\n' + v + '\n').encode('utf-8')); os.close(fd)
print('written=2')
PY
)"
check "$KN3_108|$(stat -c %a "$KITN108" 2>/dev/null)|$(grep -c . "$KITN108" 2>/dev/null)" "written=2|600|2" \
  "108-3m0 the plan the pin's one standard kit names (the script's own kit rule, p4.katal: kind kit, option standard or mini), read from its catalogue in Git, and its spelling variant, into a 0600 file — never typed, never printed"
for c108 in kit:3m kitvar:3m2 kit1:3m3; do
  f108="${c108%%:*}"; l108="108-${c108##*:}"
  u99_set "plans=$(pl3_108 "$f108")"; PL108="$(uplans108)"
  check "$(u99_state_102)|$(kv108 "$PL108" true)|$(kv108 "$PL108" trueids)|$(kv108 "$PL108" otherids)|$( [ "$(grep -cFf "$KITN108" "$U99/state.json")" -ge 1 ] && echo planted)" \
        "changed|$( [ "$f108" = kit1 ] && echo "1|$PA108|$PB108,$PC108" || echo "2|$PA108,$PC108|$PB108")|planted" \
    "${l108}0 plan #$PC108 planted in the stand-in, carrying the kit's plan name$( [ "$f108" = kitvar ] && echo ' spelled otherwise (case, spaces)'), archived $( [ "$f108" = kit1 ] && echo 1 || echo 'exactly true')"
  D94_108="$(data94)"; fresh108; O108="$(run108c --check)"; a13keep108 "$l108" "$O108" >/dev/null
  if [ "$f108" = kit1 ]; then
    check "$(checkgo108 "$O108")|$(noteline "$O108" SA "$(qtr108 saother108 '$(kv "$o" otherids)' "$(kv108 "$PL108" otherids)" '$ot' "$(kv108 "$PL108" other)")")|$(okline "$O108" SA-G1 "$(qtr108 sag1108 '$SA_KITS' "$SAK108" '$t' "$(kv108 "$PL108" true)")")|$(grep -cFf "$KITN108" <<<"$O108")|$(grep -cFf "$NAMES108" <<<"$O108")" \
          "yesnono0|0|0|samekey|0|yes|yes|0|0" "${l108} the kit's plan name archived 1: no SA-G1 refusal — #$PC108 named among the other forms in capitals, SA-G1 ok on the plans read exactly true; no plan name printed"
    mutant108 w108-3m3-true satrue108 -- --check; a13keep108 "$l108-true" "$MUT108" >/dev/null
    check "$(has "$MUT108" "$(qtv108 inf108.stopp)$(qtr108 p4.sag1kit "$(qtv108 p4.sag1kp)" "$PC108" '$EXPECTED_VERSION' "$V108")")|$MUTRC108|$(grep -cFf "$KITN108" <<<"$MUT108")" "yes|1|0" \
      "${l108}-true the loose weakened copy over the same plans refuses #$PC108 as an archived kit plan — caught (the script leaves archived 1 to the owner)"
  else
    nogo108 "$l108 SA-G1 refuses an archived-true plan carrying a kit's plan name$( [ "$f108" = kitvar ] && echo ', spelled otherwise'): by id, never the name, nothing changed" \
      "$(qtv108 inf108.stopp)$(qtr108 p4.sag1kit "$(qtv108 p4.sag1kp)" "$PC108" '$EXPECTED_VERSION' "$V108")" "$O108" "$D94_108" "$P107"
    check "$(noteline "$O108" SA "$(sapl108 "$PL108")")|$(grep -cFf "$KITN108" <<<"$O108")|$(grep -cFf "$NAMES108" <<<"$O108")" "yes|0|0" \
      "${l108}' SA's plans note names #$PA108 and #$PC108 by id; neither the kit's plan name nor a plant's name printed (the control: both in the stand-in's state)"
  fi
  u99_set
  check "$(u99_state_102)|$(grep -cFf "$KITN108" "$U99/state.json")" "base|0" "${l108}* the stand-in at its base at once: the kit's plan name nowhere in its state"
done
# ── 3n — the rows not read: the plugin's own client's second service-plans request of the run (QL-G1's raw read; its first is
# the resolver's — the clients' order is the script's, its own client first), measured on 2a's --check and 108-pre11's, never
# typed, answers 500 (plans_500_nth, 108-infra h H11): SA NOT ESTABLISHED, SA-G1 too — a note, GO, never a refusal ──
UR2A108="$(ureq108 "$T2A108")"
N3N108="$(python3 -I -c 'import sys
r = sys.argv[1]
seq = r.split(" seq=", 1)[1].split(",") if " seq=" in r else []
app = [i + 1 for i, e in enumerate(seq) if e.endswith(":app-key")]
print(app[1] if len(app) >= 2 else "unread")' "$UR2A108" 2>/dev/null)"
check "$( [ "$UR2A108" = "$PLANREQ108" ] && echo pre11)|$(case "$N3N108" in [1-9]*) echo read ;; *) echo "unread:$N3N108" ;; esac)" "pre11|read" \
  "108-3n0 the run's service-plans requests read from 2a's record ($UR2A108), the same as 108-pre11's; the plugin's own client's second — QL-G1's raw read — is the run's request number $N3N108"
u99_set "plans_500_nth=$N3N108"
check "$(kv108 "$(uplans108)" nth)" "$N3N108" "108-3n1 the stand-in answers 500 to that request alone (plans_500_nth=$N3N108)"
fresh108; O3N108="$(run108c --check)"; T3N108="$(last108)"; a13keep108 "108-3n" "$O3N108" >/dev/null
check "$(checkgo108 "$O3N108")|$(noteline "$O3N108" SA "$(qtv108 p4.sanr1)$(qtv108 p4.sanr2)$(qtv108 p4.sanr3)")|$(has "$O3N108" "$(qtv108 inf108.okp)SA-G1 ")|$(has "$O3N108" "$SAG1NO108")|$( [ "$(n103 "$(kv108 "$(ureq108 "$T3N108")" n)")" -ge "$(n103 "$N3N108")" ] && echo asked)" \
      "yesnono0|0|0|samekey|0|yes|no|no|asked" "108-3n QL-G1's raw read of the plans answered 500: SA's capitals — the archived flags NOT READ AT STAGE A, NOT ESTABLISHED, SA-G1 TOO, N-QF13 named — and no SA-G1 line; GO (never a refusal, QF.15.7)"
u99_set
check "$(u99_state_102)|$(uplans108)" "base|$PL8_108" "108-3n* the stand-in at its base, its plans as at S0"
# ── QF-N5 (QD19) — master's own lines alone count (13 Dec, root docs/77 QD19; design §B.15): plugin.log ($IN_CONTAINER/data/
# plugin.log), kept first and put back; master's stamp in master's own zone (mstamp107). 3o as found (one line of another
# job where there is none); 3o′ a SLOW JOB line in another's form (the 30 Nov defect); 3p two [master] lines; 3p′ both. The
# weakened copy takes the "continue" line out: every line then counts, and 3p′ reads the other form's slow job too —
# caught. p4.n5echo and p4.n5echo2 tie the reading's field names and its NOT-ESTABLISHED rule to the script. ──
PLOG108="$PD/data/plugin.log"; pk108 plog108 "$PLOG108"
P5F108="$( [ -e "$PLOG108" ] && echo found || echo absent)"
[ -e "$PLOG108" ] || { printf '[%s] [sales_followup] RH108SECRET- a line of another job (108-3o)\n' "$(mstamp107 "$(fnow104)")" > "$PLOG108"; chown --reference="$PD/data" "$PLOG108"; }
cp -p "$PLOG108" "$STK108/plog-3o"
MK108="$(python3 -I -c 'import re, sys; m = re.search(r"strpos\(\$l, \x27([^\x27]+)\x27\)", sys.argv[1]); print(m.group(1) if m else "")' "$(qtv108 p4.n5cont)")"   # master_log()'s own form, as the script's reader keys on it
S5F108="$(grep -c 'SLOW JOB' "$STK108/plog-3o" 2>/dev/null)"
ST5_108="$(mstamp107 "$(fnow104)")"
L5X108="[$ST5_108] [cron] SLOW JOB followup_run 400s"; L5C108="[${ST5_108}${MK108}Cycle complete in 7.5s"; L5S108="[${ST5_108}${MK108}SLOW JOB followup_run 412s"
plog108() { cp -p "$STK108/plog-3o" "$PLOG108"; [ "$#" -eq 0 ] || printf '%s\n' "$@" >> "$PLOG108"; }   # plog108 [LINE…] — 3o's log with LINE… appended
check "$P5F108:$( [ -n "$MK108" ] && echo marker)|$(grep -cF -- "$MK108" "$PLOG108")|$(grep -c . "$PLOG108" | sed 's/^[1-9][0-9]*$/lines/')|$(grep -cF -- "$MK108" <<<"$L5X108")$(grep -cF -- "$MK108" <<<"$L5C108")$(grep -cF -- "$MK108" <<<"$L5S108")" \
      "$P5F108:marker|0|lines|011" "108-3o0 plugin.log as found ($P5F108$( [ "$P5F108" = absent ] && echo ', one line of another job written'): kept first, no line in master's own form; the planted SLOW JOB line in another's form, the two in master's"
N5T108="$(qtv108 p4.n5tail)"
for c108 in 3o: 3o2:X 3p:CS 3p2:CSX; do
  l108="108-${c108%%:*}"; a108=(); case "${c108#*:}" in *C*) a108+=("$L5C108") ;; esac; case "${c108#*:}" in *S*) a108+=("$L5S108") ;; esac; case "${c108#*:}" in *X*) a108+=("$L5X108") ;; esac
  plog108 ${a108[@]+"${a108[@]}"}
  fresh108; O108="$(run108c --check)"; a13keep108 "$l108" "$O108" >/dev/null
  case "${c108#*:}" in *C*) w108=" log=read master_lines=2 max_cycle_s=7.5 slow_jobs=1$N5T108" ;; *) w108=" log=read master_lines=0 max_cycle_s=NOT-ESTABLISHED slow_jobs=NOT-ESTABLISHED$N5T108" ;; esac
  check "$(checkgo108 "$O108")|$(noteline "$O108" QF-N5 "$w108")" "yesnono0|0|0|samekey|0|yes" \
    "$l108 QF-N5 with $( case "${c108#*:}" in '') echo 'no [master] line: master_lines=0 and both readings NOT-ESTABLISHED' ;; X) echo "a SLOW JOB line in another's form alone: still master_lines=0, NOT-ESTABLISHED" ;; CS) echo 'two [master] lines: master_lines=2 max_cycle_s=7.5 slow_jobs=1' ;; *) echo "both [master] lines and the other form's: slow_jobs=1 — only master's own lines count" ;; esac); a note, GO"
done
anc108 n5cont108 "$(qtv108 p4.n5cont)" '// rh108: the continue line taken out (108-3p2-w)'
mutant108 w108-3p2-cont n5cont108 -- --check; a13keep108 "108-3p2-w" "$MUT108" >/dev/null
check "$(noteline "$MUT108" QF-N5 " slow_jobs=$(( 2 + $(n103 "$S5F108") ))$N5T108")|$(checkgo108 "$MUT108")" "yes|yesnono0|0|0|samekey|0" \
  "108-3p2-w a weakened copy counting every line as master's reads the other form's slow job too ($(( 2 + $(n103 "$S5F108") )) over 3p′'s log) — caught (the script counts master's one)"
rm -f -- "${STK108:?}/plog-3o"
check "$(pb108 plog108)|$(stk108)" "same|0" "108-3p* plugin.log back as found ($P5F108)"
# ── The settings text (QD17) — 3q on 2a's --check (S0): 'not v10' as the workers read it and in the store row, a plain note in
# lower case; 5.18.107's capitals 'NOT v9' gone (the same reading finds them in 5.18.107's own script). 3q′ a READER CONTROL: a
# copy whose recorded prefix is the planted text's reads v10 in both places, GO ──
check "$(noteline "$O2A108" SA "$(qtv108 satxt108)$(qtr108 echo:satxto108 '$SA_TXT_V10' "$SATV108")$(qtv108 sarow108)$(qtr108 echo:sarowo108)$(qtr108 satail108 '$BASELINE_VERSION' "$BV108" '$EXPECTED_VERSION' "$V108")")|$(grep -cF -- "$(qtv108 p4.notv9)" <<<"$O2A108")|$(grep -cF -- "$(qtv108 p4.notv9)" "$DEPLOY108")|$( [ "$(grep -cF -- "$(qtv108 p4.notv9)" "$DEPLOY107")" -ge 1 ] && echo read107)" \
      "yes|0|0|read107" "108-3q the settings text 'not v10' as the workers read it and in the store row — a plain note, lower case (QD17); no 'NOT v9' anywhere in $V108's script or output (5.18.107's capitals, found in its own script)"
anc108 sav10108 "$(qtv108 p4.satv10a)" "$(qtv108 p4.satv10a)${TX107:0:12}\"; : \""
mutant108 w108-3q-v10 sav10108 -- --check; a13keep108 "108-3q-v10" "$MUT108" >/dev/null
check "$(noteline "$MUT108" SA "$(qtv108 satxt108)$(qtr108 echo:p4.satxtv10 '$SA_TXT_V10' "${TX107:0:12}")$(qtv108 sarow108)$(qtr108 echo:p4.sarowv10)$(qtr108 satail108 '$BASELINE_VERSION' "$BV108" '$EXPECTED_VERSION' "$V108")")|$(checkgo108 "$MUT108")" "yes|yesnono0|0|0|samekey|0" \
  "108-3q' a READER CONTROL (a copy recording the planted text's prefix, ${TX107:0:12}): the same reading says v10 as the workers read it and in the store row — the comparison is live; GO"
# ── 108-3z — S0 again, byte for byte: reset108 (it asserts S0 by its own --check), then every keep empty, no trigger, no copy
# left, the stand-in at its base, the kit's plan name in none of its state, every anchor the script's own (design §F: the
# next step starts from S0) ──
reset108 "108-3z"
check "$(snapeq108)|$(bookdig108)|$(logsha108)|$(ledgerx108)|$(digest108)|$(data94)|$(live)|$(installed108 "$B108F")|$(kept108)|$(kept107)|$(nskept107)|$(stk108)|$(LEFT108)|$(u99_state_102)|$(grep -cFf "$KITN108" "$U99/state.json")|$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)|$(ancc108)" \
      "same|$B0_108|$L0_108|$LX0_108|$DG0_108|$D0_108|$P107|0|0|0|0|0|none|base|0|0|0|$(ls "$AN108"/*.a 2>/dev/null | grep -c .)|-" \
  "108-3z the exit, S0 (design §F step 2's end, step 3's start): the snapshot's files, the book, migration.log, the ledger, every ladder and \$X key and the data as at S0; $P107 serving, every file $BV108's; nothing kept in any keep folder, no trigger armed, no weakened copy left, the stand-in uCRM at its base with no plan name of the pin's in it; every anchor of 108-1 to 108-3 the script's own text, once"
