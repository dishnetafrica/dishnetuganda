# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# STEP 6 of design §F — on S1: 5.18.108 serving after D1, its state file's REDEPLOY empty, master's close pass and two PASSED
# --after-only runs behind it (step 5: master106, 4i, 4d5). 108-5's two cases that need that install — 5b, a deploy over it,
# and 5c, a --check over it; then 108-7 entire — ME-CA1 and ME-CA2 (QD20): the retired log half, the poll (a later cycle, a
# missed window, no cycle), an unreadable record, no copy time, ME-CA2 per job, its notes and outside its two jobs, and two
# weakened copies; then 108-6 on S1 (QD24): the owner's steps keyed on LK-AO — off/off with Q on (6a, two weakened copies),
# Q off with 5.18.107's own printed line and on again (6c), the refused order run as printed (6d′), LK-AO unread in both of
# design §B.14's forms (6g), off/on planted through the generic writer and undone (6f), and last Part QF's two switches on
# through 6a's own printed commands, run as printed (6d). Exit: S1 with Part QF on (108-6z), the state step 7 starts from.
# Every text a case expects is a registered quoted text (design §B.9; keys p6.* and p7.*, counted at 108-0q), rendered with
# qtr108 where the script's line holds a variable; every plant kept first and put back; no case is ever re-run (§B.10).
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-5 (part two). on S1 ($V108 serving after D1): a deploy over its own install (5b), a --check over it (5c) =="
# What step 6 calls from 108-infra, 108-pre and the chain — said here once, before any write.
for f108 in run108c run_line108c last108 rc108 secs108 fresh108 aft108 verd108 went108 quiet108 nogo108 sget108 printed108 jv108 js108 \
            kvs108 keysum108 lkao108 lkx108 qtr108 qtv108 anc108 ancc108 mutant108 pollrun108 a13keep108 r18keep108 blk108 kv108 ms108 \
            kept108 seedk108 sd108 pinroot108 installed108 onall108 expect108 LEFT108 LOGW108 owner104 master106 idle104 seedk107 sd107 \
            schedL107 schedath107 clkfwd107 mstamp107 kept107 nsd107 q105 tag106 okline noteline failline has check fails live inst_ver \
            data94 n103; do
  declare -F "$f108" >/dev/null || { echo "refusing: step 6 needs $f108(), which neither 108-infra, 108-pre nor the chain defined"; exit 2; }
done
for v108 in DEPLOY108 DEPLOY107 P108 P108F V108 BV108 STATE108 OUT108 R108 KEEP108 KEEP107 L2ON108 EXP_AFTER108 QOFF107 QON107 P107R \
            R107 TZ7_107 NAMES108 NAMES102 AMOUNTS102 KITS108 U99 DATA PD IN_CONTAINER PDD104_IN DATE_TS98 REPO P SB; do
  [ -n "${!v108:-}" ] || { echo "refusing: step 6 needs $v108, which neither 108-infra, 108-pre nor the chain set"; exit 2; }
done

# ── step 6's readers and renderers (each read-only; none prints a value but a switch's own) ──────────────────────────────
STK7_108="$R108/stk7"; mkdir -p "$STK7_108"; chmod 700 "$STK7_108"   # what step 6 keeps of its own: plugin.log, the state file, <data>/config.json
cntp6_108() { E="$2" awk 'index($0, ENVIRON["E"]) == 1 { n++ } END { print n + 0 }' <<<"$1"; }   # cntp6_108 OUTPUT PREFIX — how many lines begin with PREFIX
lnx6_108() { E="$2" awk -v a="${3:-0}" 'NR > a && $0 == ENVIRON["E"] { print NR; f = 1; exit } END { if (!f) print 0 }' <<<"$1"; }   # lnx6_108 OUTPUT LINE [AFTER] — the number of the first line after line AFTER that is exactly LINE; 0 if none
lnp6_108() { E="$2" awk -v a="${3:-0}" 'NR > a && index($0, ENVIRON["E"]) == 1 { print NR; f = 1; exit } END { if (!f) print 0 }' <<<"$1"; }   # lnp6_108 OUTPUT PREFIX [AFTER] — … the first that begins with PREFIX; 0 if none
ord6_108() { local p=0 x; for x in "$@"; do [ "$x" -gt "$p" ] 2>/dev/null || { echo "unordered:$*" | tr ' ' ','; return 0; }; p="$x"; done; echo ordered; }   # ord6_108 N… — "ordered" when every line number is above the one before it (and none is 0)
okid6_108() { okline "$1" "${2%% *}" "$2"; }   # okid6_108 OUTPUT TEXT — an ok line of the check TEXT names first (its first word), carrying TEXT
own6_108() { A="$(qtv108 p6.ownp)" B="$(qtv108 p6.onlyif)" awk 'index($0, ENVIRON["B"]) == 1 { f = 0 } index($0, ENVIRON["A"]) == 1 { f = 1 } f' <<<"$1"; }   # own6_108 OUTPUT — the owner's-steps block: its header to the line before "Only if it is ever needed"
kitpat6_108() {   # kitpat6_108 — the kits' plan names (design §B.5), one a line, for grep -f alone, never printed: every kit's plan from the
                  # pin's catalogue (kitcat6_108), on every call, and KITN108's two lines where 108-3m left them — the standard kit's plan
                  # and its spelling variant, one kit's plan and not the kits' (review 1, P6-1)
  kitcat6_108
  if [ -n "${KITN108:-}" ] && [ -f "$KITN108" ] && [ -s "$KITN108" ]; then cat "$KITN108"; fi
  return 0
}
kitcat6_108() {   # kitcat6_108 — every kit's plan in the pin's catalogue, one a line: read from Git into a pipe (items of kind kit, field
                  # plan; never typed, never written, never printed)
  git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null | python3 -I -c 'import json, sys
d = json.load(sys.stdin); it = d.get("items") if isinstance(d, dict) else None
for i in (it if isinstance(it, list) else []):
    if isinstance(i, dict) and i.get("kind") == "kit" and isinstance(i.get("plan"), str) and i["plan"].strip():
        print(i["plan"].strip())' 2>/dev/null
}
names6_108() { printf '%s:%s:%s' "$(grep -cFf "$NAMES108" <<<"$1")" "$(grep -cFf "$NAMES102" <<<"$1")" "$(grep -cFf <(kitpat6_108) <<<"$1")"; }   # names6_108 OUTPUT — the archived plans' names (NAMES108), the stand-in catalogue's (NAMES102), the kits' plans: how many lines hold any, each
amt6_108() {   # amt6_108 TEXT — how many of the stand-in catalogue's amounts (AMOUNTS102, 102's seed) TEXT holds, each by its whole part, plain or grouped
  python3 -I - "$AMOUNTS102" "$1" <<'PY' 2>/dev/null || echo unread
import sys
a = [l.strip() for l in open(sys.argv[1], encoding='utf-8') if l.strip()]
t = sys.argv[2]
print(sum(1 for x in a if x.split('.')[0] in t or '{:,}'.format(int(x.split('.')[0])) in t))
PY
}
blk6_108() {   # blk6_108 FILE — the one-block rule over one kept output (rh108q.py blocks108): mixed:adjacent:named, then the set_config lines and the repairs it classifies
  local b k; b="$(blk108 "$1")"; k=",$(kv108 "$b" kinds),"
  printf '%s:%s:%s setcfg=%s repair=%s' "$(kv108 "$b" mixed)" "$(kv108 "$b" adjacent)" "$(kv108 "$b" named)" \
    "$(n103 "$(sed -nE 's/.*,setcfg:([0-9]+),.*/\1/p' <<<"$k")")" "$(n103 "$(sed -nE 's/.*,repair:([0-9]+),.*/\1/p' <<<"$k")")"
}
off6_108() { case "$1" in absent|'"0"'|'""'|0|false|null|'"false"'|'"off"'|'"no"') echo off ;; *) echo "on:$1" ;; esac; }   # off6_108 JSON — NS-G1's off values (5.18.107's rule, carried): off, or on:<the JSON>
# The owner's commands as the script assigns them (owner_cmds; each assignment a registered text), rendered with this
# rehearsal's values — the book's owner (owner104), the data folder as the script derives it (PDD104_IN, 108-pre10a), the
# container the script names by default, the installed folder, and the script's LOGW (LOGW108) — asserted: each placeholder
# once, nothing else unexpanded. What 6a's output must print, alone on its line; what 6d runs is read from that output.
CTN6_108="$(qtv108 p6.container | sed -nE 's/^CONTAINER="\$\{UCRM_CONTAINER:-([a-z0-9_.-]+)\}"$/\1/p')"
qfc6_108() {   # qfc6_108 QKEY — the command a registered owner_cmds assignment prints
  local t l
  t="$(qtv108 "$1")" || { printf '<qfc6_108 %s unregistered>' "$1"; return 1; }
  l="$(sed -nE 's/.*\$\(LOGW ([a-z_-]+)\).*/\1/p' <<<"$t")"
  python3 -I - "$t" "$(owner104)" "$PDD104_IN" "$CTN6_108" "$IN_CONTAINER" "${l:-none}" "$(LOGW108 "${l:-none}")" <<'PY' 2>/dev/null \
    || { echo "qfc6_108:$1" >> "$SB/anchor-missing"; printf '<qfc6_108 %s unrendered>' "$1"; return 1; }
import re, sys
t, own, pdd, ctn, inc, lg, logw = sys.argv[1:8]
m = re.fullmatch(r'QF_[A-Z_]+_CMD="(.*)"', t, re.S)
assert m and own and pdd and ctn and inc and lg != 'none' and logw.startswith('2>&1 | '), 'shape'
b = m.group(1)
for ph, v in (('$DB_OWNER', own), ('$PDD_IN', pdd), ('$IN_CONTAINER', inc), ('$CONTAINER', ctn), ('$(LOGW %s)' % lg, '\0')):
    assert b.count(ph) == 1, ph
    b = b.replace(ph, v)
assert '$' not in b.replace('\\$', ''), 'unexpanded'
sys.stdout.write(b.replace('\\$', '$').replace('\0', logw))
PY
}
EFON6_108="$(qfc6_108 p6.cmd.feeson)"; EFUON6_108="$(qfc6_108 p6.cmd.fullon)"; EFUOFF6_108="$(qfc6_108 p6.cmd.fulloff)"; EFOFF6_108="$(qfc6_108 p6.cmd.feesoff)"
FEP6_108="$(qtv108 p6.feespromise | sed -nE 's/.*\\"(  [a-z_]+ = 1)\\".*/\1/p')"; FUP6_108="$(qtv108 p6.fullpromise | sed -nE 's/.*\\"(  [a-z_]+ = 1)\\".*/\1/p')"   # set_config's line once it saved, as the script promises it
KQON6_108="$(qtv108 p6.pbkq | sed -nE 's/^echo "([^"]+)" \|\| echo "([^"]+)"$/\1/p')"; KQUN6_108="$(qtv108 p6.pbkq | sed -nE 's/^echo "([^"]+)" \|\| echo "([^"]+)"$/\2/p')"   # pb_para's words for on and for not read
WSR6_108="$(qtv108 p6.pbruns | sed -nE 's/^pin\) ws="([^"]+)" ;;$/\1/p')"   # pb_para's word for the installed set_config at the pin's sha256
wchg6_108() { qtr108 p6.wchg '$(rb_kq "${LK_AO_LINE:-}" quote_fees_enabled)' "$1" '$(rb_kq "${LK_AO_LINE:-}" connection_quote_full_enabled)' "$2"; }   # wchg6_108 FEES FULL — the summary's "what changed" words on Part QF's two switches (printed in every --after-only, whatever its verdict)
rbq6_108() { qtr108 p6.rbq '$rbq1' "$1" '$rbq2' "$2"; }   # rbq6_108 FULL FEES — the rollback block's line naming both, where either does not read off
pbl6_108() { PX="  $2 $3" SX="$BV108'$(qtv108 p6.pbtail)$WSR6_108:" awk 'index($0, ENVIRON["PX"]) == 1 && length($0) >= length(ENVIRON["SX"]) && substr($0, length($0) - length(ENVIRON["SX"]) + 1) == ENVIRON["SX"] { n++ } END { print n + 0 }' <<<"$1"; }   # pbl6_108 OUTPUT KEY WORDS — pb_para's lines for KEY read as WORDS, the command beside them worded as running
check "$CTN6_108|$(for x108 in "$EFON6_108" "$EFUON6_108" "$EFUOFF6_108" "$EFOFF6_108"; do case "$x108" in "docker exec -u $(owner104) -e DN_DATA_DIR=$PDD104_IN $CTN6_108 php $IN_CONTAINER/tools/set_config.php --key "*" 2>&1 | sed '/^  AI SETTINGS\$/,\$d' 2>&1 | ( umask 077; exec tee $OUT108/"*) echo r ;; *) echo x ;; esac; done | paste -sd '' -)|$(printf '%s\n' "$EFON6_108" "$EFUON6_108" "$EFUOFF6_108" "$EFOFF6_108" | sort -u | grep -c .)|$FEP6_108|$FUP6_108|$KQON6_108|$KQUN6_108|$WSR6_108" \
      "ucrm|rrrr|4|  quote_fees_enabled = 1|  connection_quote_full_enabled = 1|reads on|cannot be read|runs" \
  "108-6r the owner's four Part QF commands rendered from the script's own assignments (owner_cmds) with this rehearsal's values — four distinct lines, each through the installed set_config as the book's owner on the data folder, its output cut at the settings listing and logged in $OUT108; set_config's saved line as the script promises it for each switch on; pb_para's words, read from the script"

# ── 108-S1 — step 6 begins on S1 (design §F): what step 5 left — 5.18.108 serving, every file the pin's, the deploy's state
# file holding its copy time and REDEPLOY empty; K, Q and W.1 '1' in the file and the store row as production has them;
# Part QF's two switches off in both (NS-G1's off values); nothing kept by any plant, no trigger armed. Its readings are
# what 108-6z compares the exit with. ──
CU6_108="$(sget108 "$STATE108" COPY_AT)"; ST6_108="$(sha256sum < "$STATE108" 2>/dev/null | cut -c1-16)"; KS6_108="$(keysum108)"
CF6_108="$DATA/config.json"; CFS6_108="$( [ -e "$CF6_108" ] && sha256sum < "$CF6_108" | cut -c1-64 || echo absent)"
MS6_108="$(ms108)"; MB6_108="$(kv108 "$MS6_108" budget)"
QF06_108="$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)"
check "$(live)|$(inst_ver)|$(installed108 "$P108F")|$(sget108 "$STATE108" REDEPLOY)|$(case "$CU6_108" in [1-9]*) echo read ;; *) echo "unread:$CU6_108" ;; esac)|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$(for x108 in $(tr '|' ' ' <<<"$QF06_108"); do off6_108 "$x108"; done | paste -sd, -)|$(kept108)|$(kept107)|$(LEFT108)|$(case "$MB6_108" in absent|[0-9]*) echo read ;; *) echo "unread:$MB6_108" ;; esac)|$( [ "${#KS6_108}" = 16 ] && echo key)" \
      "$P108|$V108|0||read|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|off,off,off,off|0|0|none|read|key" \
  "108-S1 step 6 begins on S1 (design §F): $P108 ($V108) serving, every file the pin's; the deploy's state file with its copy time and REDEPLOY empty, its LK key kept; K, Q and W.1 '1' in kyc_config.json and the store row; Part QF's two switches off in both; nothing kept, nothing armed; master_budget_seconds read ($MB6_108)"

# ── 5b — a deploy typed over 5.18.108's own install (map-cases 5b): the script notes that the container already serves the
# pin, skips the deploy and runs the checks as --after-only does — never the question (answered "no", so that a script
# that wrongly asked would stop, nothing changed); PASSED, the after-only form, every step pair as it stands, the owner's
# steps after it; nothing written — no backup, no state file, the LK key and the state file as they were. A13 not reached
# (stage A is not run), R18's lines kept. ──
D5B_108="$(data94)"
idle104; fresh108; O5B_108="$(run108c --answer no)"; T5B_108="$(last108)"
check "$(has "$O5B_108" "$(qtv108 inf108.notep)$(qtr108 p6.skip '$EXPECTED_PLUGIN_COMMIT' "$P108")")|$(went108 "$O5B_108")|$(verd108 "$O5B_108")|$(rc108)|$(quiet108)|$(sha256sum < "$STATE108" | cut -c1-16)|$(q105 stcmp "$(onall108 "$O5B_108")" "$(expect108 $L2ON108)")|$(has "$O5B_108" "$(qtr108 p6.ownhd '$EXPECTED_VERSION' "$V108")")|$(a13keep108 108-5b "$O5B_108")|$(r18keep108 108-5b "$O5B_108")" \
      "yes|nono|PASSED|0|$P108|0|0|samekey|$D5B_108|$ST6_108|same|yes|none|held" \
  "108-5b a deploy over $V108's own install: 'the container already serves $P108 — skipping the deploy, running the checks', never the question; PASSED in the --after-only form (exit 0), each step pair as it stands ($L2ON108), the owner's steps after it; nothing written — no backup, no state file, the LK key and the state file as they were; A13 not reached, R18 held"

# ── 5c — a --check over 5.18.108's own install (map-cases 5c): refused at once, before stage A, naming the pin and the release,
# with the --after-only command alone on the next line; nothing changed. ──
D5C_108="$(data94)"
idle104; fresh108; O5C_108="$(run108c --check)"; T5C_108="$(last108)"
X5C_108="$(qtv108 inf108.stopp)$(qtr108 p6.chk '$EXPECTED_PLUGIN_COMMIT' "$P108" '$EXPECTED_VERSION' "$V108")"
nogo108 "108-5c a --check over $V108's own install: refused before stage A — '--check is stage A before a deploy, and the container already serves $P108 ($V108) — run --after-only instead', 'Nothing was changed', exit 1, never the question, nothing changed" \
  "$X5C_108" "$O5C_108" "$D5C_108" "$P108"
check "$(LX="$X5C_108" awk 'f { print; exit } $0 == ENVIRON["LX"] { f = 1 }' <<<"$O5C_108")|$(grep -cxF -- "      $EXP_AFTER108" <<<"$O5C_108")|$(sha256sum < "$STATE108" | cut -c1-16)|$(a13keep108 108-5c "$O5C_108")|$(fails "$O5C_108")" \
      "      $EXP_AFTER108|1|$ST6_108|none|0" \
  "108-5c' the --after-only command alone on the line after the STOP, once (AFTER_CMD, its own log); the state file as it was; A13 not reached; no FAIL line"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-7 — ME-CA1 and ME-CA2 on S1 (map-cases 108-7; root docs/77 §QF.15.3 QD20). 5.18.108's ME-CA1 reads master's own record
# alone: errors master caught are not judged and plugin.log is never read (5.18.107's caught-error half retired). The poll
# and ME-CA2 (FAIL-only, on ai_reply and inbound_mail, each on a line of its own) as 5.18.107's rehearsal exercised them
# (R7 107-7), one release on. Every master_schedule plant through rh107-seed.php's sched ops (any job name; the store's own
# save(), the row kept first in KEEP107 and put back byte for byte) — rh108-seed.php carries no sched op; the budget likewise;
# plugin.log and the state file kept in step 6's own folder. The job names are master's, as R7 names them; ME-CA2's two are
# read from the script (ME2_JOBS).
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-7. on S1: ME-CA1 reads master's own record alone (the log half retired), the poll (a later cycle, a missed window, no cycle), an unreadable record, no copy time; ME-CA2 per job, its notes, outside its two; the weakened copies =="
ao7_108() { idle104; fresh108; AO7_108="$(run108c --after-only)"; AOT7_108="$(last108)"; AORC7_108="$(rc108)"; }   # one --after-only under the clock: AO7_108, AOT7_108, AORC7_108
ao7v108() {   # ao7v108 — the latest ao7_108 read as aft108 and 6g read a run (review 1, P6-2; review 4, S-3): its verdict as read
              # (verd108), then whether its exit status and its FAIL lines agree with it — PASSED 0 and none, NOT YET 3 and none,
              # FAILED:<n> 1 and n, no verdict line refused (6g's E6G_108): VERDICT|agree, or VERDICT|disagree:RC:FAILS. 7c, 7d
              # and 7e2–7e5 expect PASSED|agree: each of their readings is a note "which holds back nothing" (the script's
              # words; map-cases 108-7: note), and the script's one notyet call is ME-CA1's wait
  local v e g; v="$(verd108 "$AO7_108")"; g="$AORC7_108:$(fails "$AO7_108")"
  case "$v" in PASSED) e="0:0" ;; NOTYET) e="3:0" ;; FAILED:[1-9]*) e="1:${v#FAILED:}" ;; *) e="refused:$v" ;; esac
  if [ "$g" = "$e" ]; then echo "$v|agree"; else echo "$v|disagree:$g"; fi
}
sdrop7_108() {   # sdrop7_108 TAG KEY… — the deploy's state file kept as TAG (bytes and mode), then every KEY= line taken out, each asserted present first (R7's sdrop107 on STATE108)
  local t="${1:?}" k; shift; cp -p "$STATE108" "${STK7_108:?}/$t"
  for k in "$@"; do grep -q "^$k=" "$STATE108" || echo "sdrop7_108:$t:$k" >> "$SB/anchor-missing"; sed -i "/^$k=/d" "$STATE108"; done
}
sback7_108() { local t="${1:?}"; cp -p "${STK7_108:?}/$t" "$STATE108" && rm -f -- "${STK7_108:?}/$t"; }   # sback7_108 TAG — the state file put back as kept
me2plant7_108() {   # me2plant7_108 TAG SET-JSON — one master_schedule plant (rh107-seed's sched: the row kept first, read back before it answers): op|read
  local k; k="$(seedk107 "$P107R" sched "$1" "$2")"; printf '%s\n' "$k" > "$R108/logs/me2plant-$1.json"
  echo "$(sd107 "$k" op)|$( [ "$(n103 "$(sd107 "$k" entries)")" -ge 1 ] && echo read)"
}
me2back7_108() { sd107 "$(seedk107 "$P107R" sched_back "$1")" fixture; }   # me2back7_108 TAG — master_schedule's row put back byte for byte: 1
ME2J7_108="$(qtv108 p7.me2jobs | sed -nE 's/^ME2_JOBS="([a-z_ ]+)"$/\1/p')"; JA7_108="${ME2J7_108%% *}"; JI7_108="${ME2J7_108##* }"   # ME-CA2's two jobs, as the script names them
ME1ID7_108="$(qtv108 p7.me1)"; ME2ID7_108="$(qtv108 p7.me2)"; PJ7_108=followup_send   # the check names; the follow-up job schedL107 plants at (L, -1) (R7:1338)
WHYAI7_108="$(qtr108 p7.whyai '$EXPECTED_VERSION' "$V108")"; WHYIM7_108="$(qtr108 p7.whyim '$EXPECTED_VERSION' "$V108")"
why7_108() { if [ "$1" = "$JA7_108" ]; then printf '%s' "$WHYAI7_108"; elif [ "$1" = "$JI7_108" ]; then printf '%s' "$WHYIM7_108"; else printf '<why7_108 %s>' "$1"; fi; }   # why7_108 JOB — the script's own words for what the job loads
me2_7_108() { qtr108 "$1" '$j' "$2" '$why' "$(why7_108 "$2")"; }   # me2_7_108 QKEY JOB — an ME-CA2 text rendered for JOB
check "$(case "$CU6_108" in [1-9]*) echo read ;; *) echo unread ;; esac)|$(case "$TZ7_107" in */*) echo zone ;; *) echo unread ;; esac)|$(wc -w <<<"$ME2J7_108" | tr -d ' ')|$( [ "$JA7_108" != "$JI7_108" ] && echo two)|$( [ -n "$WHYAI7_108" ] && [ -n "$WHYIM7_108" ] && [ "$WHYAI7_108" != "$WHYIM7_108" ] && echo whys)|$(kept107)" \
      "read|zone|2|two|whys|0" \
  "108-7-0 the deploy's COPY_AT from its state file, master's zone ($TZ7_107, 107-7-0's dn_tz()); ME-CA2's two jobs read from the script ($ME2J7_108), each with the script's own words for what it loads; nothing kept by the 107 seed"

# 7a — PASS: master's close pass (a real one), then the --after-only: ME-CA1 PASS with its clause — errors master caught are not
# judged, no log of master's read; 5.18.107's "caught errors judged from plugin.log" nowhere (the same reading finds it in
# 5.18.107's own runs, 107-7a's)
master106 "108-7a0"
aft108 "108-7a" PASSED $L2ON108
check "$(okline "$AFT108" "$ME1ID7_108" "$(qtv108 p7.pass)" "$(qtv108 p7.clause)")|$(grep -cF -- "$(qtv108 p7.cj107)" <<<"$AFT108")|$( [ "$(grep -lF -- "$(qtv108 p7.cj107)" "$R107"/run-*.txt 2>/dev/null | grep -c .)" -ge 1 ] && echo read107)" "yes|0|read107" \
  "108-7a ME-CA1 PASS — each follow-up job started after the copy and returned to master — its clause saying errors master caught are not judged and no log of master's is read (QD20); 5.18.107's caught-error clause nowhere (found by the same reading in 5.18.107's own runs)"
# 7a′ — the retired log half: R7's [master] lines in master's own format and zone (a FIXTURE: a cycle complete before the copy,
# the four follow-up jobs after it and a complete cycle), then an ERROR of followup_send after that cycle with an RH108SECRET-
# text — 107-7a′ read FAIL here; 5.18.108 reads no log of master's: PASS, exit 0. plugin.log kept first, put back after.
PLOG7_108="$PD/data/plugin.log"; PLS7_108="$( [ -e "$PLOG7_108" ] && sha256sum < "$PLOG7_108" | cut -c1-64 || echo absent)"
if [ -e "$PLOG7_108" ]; then cp -p "$PLOG7_108" "$STK7_108/plog"; else : > "$STK7_108/plog.absent"; fi
{ printf '[%s] [master] RUN followup_close\n' "$(mstamp107 $((CU6_108 - 120)))"; printf '[%s] [master] Cycle complete in 1s\n' "$(mstamp107 $((CU6_108 - 60)))"
  for j108 in followup_close followup_scan followup_run followup_send; do printf '[%s] [master] RUN %s\n' "$(mstamp107 $((CU6_108 + 60)))" "$j108"; done
  printf '[%s] [master] Cycle complete in 2s\n' "$(mstamp107 $((CU6_108 + 62)))"
  printf '[%s] [master] ERROR followup_send: RH108SECRET- a thrown error\n' "$(mstamp107 $((CU6_108 + 90)))"; } >> "$PLOG7_108"
chown 1000:1000 "$PLOG7_108"
PLN7_108="$(grep -c '\] \[master\] ERROR followup_send: RH108SECRET-' "$PLOG7_108")"
aft108 "108-7a'" PASSED $L2ON108
check "$PLN7_108|$(okline "$AFT108" "$ME1ID7_108" "$(qtv108 p7.pass)" "$(qtv108 p7.clause)")|$(grep -cF -- "$(qtv108 p7.cj107)" <<<"$AFT108")" "1|yes|0" \
  "108-7a' [master] lines planted in plugin.log (a FIXTURE in master's own format and zone), a followup_send ERROR after the straddling cycle among them: ME-CA1 still PASS, exit 0 — 5.18.108 reads no log of master's (107-7a' read FAIL here)"
if [ -e "${STK7_108:?}/plog.absent" ]; then rm -f -- "${PLOG7_108:?}" "${STK7_108:?}/plog.absent"; else cp -p "${STK7_108:?}/plog" "$PLOG7_108" && rm -f -- "${STK7_108:?}/plog"; fi
check "$( [ -e "$PLOG7_108" ] && sha256sum < "$PLOG7_108" | cut -c1-64 || echo absent)|$(ls -A "$STK7_108" | grep -c .)" "$PLS7_108|0" "108-7a* plugin.log back as it was (its sha256), nothing left kept"

# 7b — the poll (R7 107-7b one release on). The plant: followup_send at (L, -1), L the clock's now, after the copy, with no later
# entry (schedL107: master_schedule's row through the store's save(), kept first). The script waits ("ME-CA1 waiting up to");
# pollrun108 acts 1 s after that line: a later cycle written (cycle: FAIL), followup_send re-dispatched (missed: NOT YET), or
# with master_budget_seconds 0 the clock moved past the bound (nocycle: NOT YET, the summary's NOT YET form, AFTER_CMD alone).
for c108 in cycle missed nocycle; do
  K7_108="$(schedL107 "s108-7b-$c108")"
  check "$(sd107 "$K7_108" op)|$( [ "$(n103 "$(sd107 "$K7_108" entries)")" -ge 1 ] && echo read)" "sched|read" \
    "108-7bk-$c108 the (L, -1) plant on $PJ7_108 took (rh107-seed's sched, the row kept first; read back before it answers)"
  idle104
  case "$c108" in
    cycle)   pollrun108 "108-7b-$c108" "$DEPLOY108" -- schedath107 "a108-7b-$c108" event_processor -30 5 ;;
    missed)  pollrun108 "108-7b-$c108" "$DEPLOY108" -- schedath107 "a108-7b-$c108" "$PJ7_108" -30 5 ;;
    nocycle) K0_108="$(seedk107 "$P107R" budget g108-7b '"seconds":0')"
             check "$(sd107 "$K0_108" budget)" "0" "108-7b0 master_budget_seconds 0 in the store's kyc_config row (a small budget, said so: the poll's bound is then 360 s)"
             pollrun108 "108-7b-$c108" "$DEPLOY108" -- clkfwd107 420 ;;
  esac
  T7_108="$(secs108)"; A7_108="$(( $(cat "$R108/rc/run-$(last108).t1" 2>/dev/null || echo 0) - $(stat -c %Y "$R108/logs/act-$(tag106 "108-7b-$c108").rc" 2>/dev/null || echo 0) ))"   # from the ACTION's end to the run's
  case "$c108" in
    cycle)   check "$HOLDSAW108|$HOLDRC108|$(rc108)|$(has "$HOLDOUT108" "$(qtv108 inf108.mewait)")|$(failline "$HOLDOUT108" "$ME1ID7_108" "$(qtr108 p7.fail1 '${v#fail}' " $PJ7_108")")|$(verd108 "$HOLDOUT108")" \
                   "yes|0|1|yes|yes|FAILED:1" \
               "108-7b (L, -1) then a later cycle written while the poll waits: 'ME-CA1 waiting up to', then ME-CA1 FAIL — $PJ7_108 started after the copy and never returned to master, and a later cycle has begun; FAILED, exit 1" ;;
    missed)  check "$HOLDSAW108|$HOLDRC108|$(rc108)|$(has "$HOLDOUT108" "$(qtv108 p7.waitp)$(qtv108 p7.ny) $PJ7_108$(qtv108 p7.missed)")|$(verd108 "$HOLDOUT108")" \
                   "yes|0|3|yes|NOTYET" \
               "108-7b' (L, -1) then $PJ7_108 re-dispatched between two reads of the poll: ME-CA1 NOT YET — the poll missed the window; NOT YET, exit 3" ;;
    nocycle) check "$HOLDSAW108|$HOLDRC108|$(rc108)|$(has "$HOLDOUT108" "$(qtv108 p7.waitp)$(qtv108 p7.ny)$(qtr108 p7.nocyc '${v#nocycle}' " $PJ7_108")")|$(has "$HOLDOUT108" "  $V108$(qtv108 inf108.notyet)")|$(has "$HOLDOUT108" "$(qtv108 p7.again)")|$(has "$HOLDOUT108" "$(qtv108 p7.nyowner)")|$(TX="$(qtv108 p7.nythen)" awk 'f { print; exit } index($0, ENVIRON["TX"]) { f = 1 }' <<<"$HOLDOUT108")|$(cntp6_108 "$HOLDOUT108" "$(qtv108 p6.ownp)")" \
                   "yes|0|3|yes|yes|yes|yes|      $EXP_AFTER108|0" \
               "108-7b'' (L, -1) and no new cycle within the bound (the clock moved past it, said so): ME-CA1 NOT YET, master did not start one; the summary NOT YET (exit 3), 'run it again after', the owner's steps waiting for a PASSED --after-only, the --after-only command alone on the line after 'Then --after-only again'; no owner's steps"
             check "$(sd107 "$(seedk107 "$P107R" budget_back g108-7b)" budget)" "$MB6_108" "108-7b0' master_budget_seconds back as it was" ;;
  esac
  check "$( [ "$A7_108" -ge 0 ] && [ "$A7_108" -lt 120 ] && echo quick)|$(sd107 "$(seedk107 "$P107R" sched_back "s108-7b-$c108")" fixture)" "quick|1" \
    "108-7b-$c108* ${A7_108} s from the action to the run's end (${T7_108} s in all): the poll read the change and never waited out its bound (360 s at the least); master_schedule's row back byte for byte"
  [ "$c108" = nocycle ] || rm -f -- "${KEEP107:?}/a108-7b-$c108.meta" "${KEEP107:?}/a108-7b-$c108.orig"   # the action's own keep, overtaken by the row's put-back
done
check "$(kept107)|$(kv108 "$(ms108)" budget)" "0|$MB6_108" "108-7b* nothing kept by the poll cases; master_budget_seconds as before 108-7"

# 7c — master's record unreadable (a FIXTURE: the row made text that does not decode — no RH108SECRET- mark, as R7's 107-7c, so
# that no freed page of the book carries one): ME-CA1 NOT ESTABLISHED in capitals, never a PASS; ME-CA2 NOT ESTABLISHED for each
K7C_108="$(seedk107 "$P107R" sched_raw s108-7c '"raw":"RH108 not json {"')"
ao7_108
check "$(sd107 "$K7C_108" fixture)|$(noteline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.unread)")|$(noteline "$AO7_108" "$ME2ID7_108" "$(qtr108 p7.me2unread '$j' "$JA7_108")")|$(noteline "$AO7_108" "$ME2ID7_108" "$(qtr108 p7.me2unread '$j' "$JI7_108")")|$(okline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.pass)")|$(failline "$AO7_108" "$ME1ID7_108")|$(failline "$AO7_108" "$ME2ID7_108")|$(ao7v108)" \
      "1|yes|yes|yes|no|no|no|PASSED|agree" \
  "108-7c master_schedule's row unreadable (a FIXTURE): ME-CA1 NOT ESTABLISHED — MASTER'S OWN RECORD COULD NOT BE READ, never a PASS; ME-CA2 NOT ESTABLISHED for $JA7_108 and for $JI7_108, each a note; no FAIL of either — notes that hold back nothing, so PASSED (exit $AORC7_108, $(fails "$AO7_108") FAIL line(s)), the verdict, its exit status and its FAIL lines agreeing (review 4, S-3)"
check "$(sd107 "$(seedk107 "$P107R" sched_back s108-7c)" fixture)|$(kept107)" "1|0" "108-7c* the row back byte for byte, nothing kept"

# 7d — the copy's time not known: COPY_AT taken out of the deploy's state file (kept first, put back): ME-CA1 NOT ESTABLISHED in
# capitals — ME-CA2 likewise, so no ME-CA2 line at all; LM-ON says the copy's time is not known (its log counts not made)
sdrop7_108 s7d COPY_AT
ao7_108
LMON7_108="$(qtv108 p7.lmon | sed -nE 's/.*&& echo ([A-Z0-9-]+) \|\|.*/\1/p')"
check "$(grep -c '^COPY_AT=' "$STATE108")|$(noteline "$AO7_108" "$ME1ID7_108" "$(qtr108 p7.nocopy '${cu:-unset}' unset)")|$(noteline "$AO7_108" "$LMON7_108" "$(qtr108 p7.lmnocopy '${cu:-unset}' unset '$c' "$LMON7_108")")|$(grep -cE "^  (ok    |FAIL  |note  )$ME2ID7_108 " <<<"$AO7_108")|$(okline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.pass)")|$(failline "$AO7_108" "$ME1ID7_108")|$(ao7v108)" \
      "0|yes|yes|0|no|no|PASSED|agree" \
  "108-7d COPY_AT taken out of the deploy's state file (kept first): ME-CA1 NOT ESTABLISHED — THE COPY'S TIME IS NOT KNOWN (unset), ME-CA2 likewise (no ME-CA2 line), never a PASS; $LMON7_108: the copy's time is not known — notes that hold back nothing, so PASSED (exit $AORC7_108, $(fails "$AO7_108") FAIL line(s)), the verdict, its exit status and its FAIL lines agreeing (review 4, S-3)"
sback7_108 s7d
check "$(sha256sum < "$STATE108" | cut -c1-16)|$(sget108 "$STATE108" COPY_AT)|$(ls -A "$STK7_108" | grep -c .)" "$ST6_108|$CU6_108|0" "108-7d* the state file back byte for byte, its COPY_AT as before"

# 7e1 — ME-CA2 FAIL, per job: the job at (now−30, −1) and event_processor at (now, 5), a later cycle begun: a FAIL of its own line,
# naming what the job loads, the other job not failed, ME-CA1 still PASS; FAILED by that one line, exit 1
for j108 in "$JA7_108" "$JI7_108"; do
  o108="$( [ "$j108" = "$JA7_108" ] && echo "$JI7_108" || echo "$JA7_108")"; t108="s108-7e1-$(tr '_' '-' <<<"$j108")"
  check "$(me2plant7_108 "$t108" "\"set\":{\"$j108\":{\"ago_s\":30,\"duration_ms\":-1},\"event_processor\":{\"ago_s\":0,\"duration_ms\":5}}")" "sched|read" \
    "108-7e1k-$j108 the plant took: $j108 at (now−30, −1) and event_processor at (now, 5), a later cycle (the row kept first; read back before it answers)"
  ao7_108
  check "$AORC7_108|$(fails "$AO7_108")|$(failline "$AO7_108" "$ME2ID7_108" "$(me2_7_108 p7.me2fail "$j108")")|$(failline "$AO7_108" "$ME2ID7_108" "$(me2_7_108 p7.me2fail "$o108")")|$(okline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.pass)")" \
        "1|1|yes|no|yes" \
    "108-7e1-$j108 ME-CA2 FAIL — $j108 ($(why7_108 "$j108")) started after the copy and never returned to master, and a later cycle has begun: its own line, the only FAIL (exit 1); $o108 not failed; ME-CA1 still PASS"
  check "$(me2back7_108 "$t108")" "1" "108-7e1-$j108* master_schedule's row back byte for byte"
done
# 7e2–7e5 — ME-CA2's notes, FAIL-only (the two jobs in turn): running since, no later cycle (2); started after the copy and returned
# (3); not started since the copy (4: at the copy's time less 60 s); no entry (5: the entry dropped) — each a note, no FAIL
for c108 in 2 3 4 5; do
  case "$c108" in 2|4) j108="$JA7_108" ;; *) j108="$JI7_108" ;; esac; t108="s108-7e$c108"
  case "$c108" in
    2) s108="\"set\":{\"$j108\":{\"ago_s\":0,\"duration_ms\":-1}}"; k7_108=p7.me2run; w7_108="running since the clock's now, nothing later" ;;
    3) s108="\"set\":{\"$j108\":{\"ago_s\":0,\"duration_ms\":5}}"; k7_108=p7.me2ret; w7_108="returned at the clock's now" ;;
    4) s108="\"set\":{\"$j108\":{\"at\":$(( CU6_108 - 60 )),\"duration_ms\":5}}"; k7_108=p7.me2before; w7_108="last run 60 s before the copy" ;;
    5) s108="\"drop\":[\"$j108\"]"; k7_108=p7.me2noent; w7_108="its entry dropped" ;;
  esac
  check "$(me2plant7_108 "$t108" "$s108")" "sched|read" "108-7e${c108}k the plant on $j108 took ($w7_108; the row kept first)"
  ao7_108
  if [ "$c108" = 2 ]; then n7_108="$(noteline "$AO7_108" "$ME2ID7_108" "$(me2_7_108 "$k7_108" "$j108")" "$(qtv108 p7.me2runt)")"
  else n7_108="$(noteline "$AO7_108" "$ME2ID7_108" "$(me2_7_108 "$k7_108" "$j108")")"; fi
  check "$n7_108|$(failline "$AO7_108" "$ME2ID7_108")|$(okline "$AO7_108" "$ME1ID7_108" "$(qtv108 p7.pass)")|$(ao7v108)" "yes|no|yes|PASSED|agree" \
    "108-7e$c108 ME-CA2 on $j108, $w7_108: its own note, as the script words it — FAIL-only, no ME-CA2 FAIL; ME-CA1 PASS — the note holds back nothing, so PASSED (exit $AORC7_108, $(fails "$AO7_108") FAIL line(s)), the verdict, its exit status and its FAIL lines agreeing (review 4, S-3)"
  check "$(me2back7_108 "$t108")" "1" "108-7e$c108* master_schedule's row back byte for byte"
done
# 7e6 — outside the two (the known limit, 107-7d1's FAIL then): quote_chase and notify_retry at (now−30, −1) with a later cycle —
# no ME-CA2 FAIL line: PASSED
check "$(me2plant7_108 s108-7e6 '"set":{"quote_chase":{"ago_s":30,"duration_ms":-1},"notify_retry":{"ago_s":30,"duration_ms":-1},"event_processor":{"ago_s":0,"duration_ms":5}}')" "sched|read" \
  "108-7e6k the plant took: quote_chase and notify_retry at (now−30, −1), event_processor at (now, 5)"
aft108 "108-7e6" PASSED $L2ON108
check "$(failline "$AFT108" "$ME2ID7_108")|$(okline "$AFT108" "$ME1ID7_108" "$(qtv108 p7.pass)")" "no|yes" \
  "108-7e6 quote_chase and notify_retry never returned while a later cycle began: no ME-CA2 FAIL — ME-CA2 judges $ME2J7_108 alone (QD20; 107-7d1 read FAIL on quote_chase) — PASSED"
check "$(me2back7_108 s108-7e6)|$(kept107)" "1|0" "108-7e6* master_schedule's row back byte for byte, nothing kept"
# The weakened copies (map-cases 108-7): ME2_JOBS holding the first job alone — 7e1's plant on the second is missed, PASSED;
# the FAIL branch never taken — 7e1's plant on the first reads as running, a note. Each anchor a registered text found once.
anc108 p7-me2jobs "$(qtv108 p7.me2jobs)" "ME2_JOBS=\"$JA7_108\""
A7E_108="$(qtv108 p7.me2elif)"; anc108 p7-me2elif "$A7E_108" "elif false; then${A7E_108#*; then}"
check "$(me2plant7_108 s108-7w1 "\"set\":{\"$JI7_108\":{\"ago_s\":30,\"duration_ms\":-1},\"event_processor\":{\"ago_s\":0,\"duration_ms\":5}}")" "sched|read" "108-7w1k 7e1's plant on $JI7_108 again"
idle104; fresh108; mutant108 c7-me2jobs p7-me2jobs -- --after-only
check "$MUTRC108|$(failline "$MUT108" "$ME2ID7_108" "$(me2_7_108 p7.me2fail "$JI7_108")")|$(grep -cF -- "$WHYIM7_108" <<<"$MUT108")|$(okline "$MUT108" "$ME1ID7_108" "$(qtv108 p7.pass)")" "0|no|0|yes" \
  "108-7w1 a weakened copy whose ME2_JOBS holds $JA7_108 alone: $JI7_108's FAIL is missed — no line of it, PASSED (exit 0) — caught by 108-7e1-$JI7_108"
check "$(me2back7_108 s108-7w1)" "1" "108-7w1* master_schedule's row back byte for byte"
check "$(me2plant7_108 s108-7w2 "\"set\":{\"$JA7_108\":{\"ago_s\":30,\"duration_ms\":-1},\"event_processor\":{\"ago_s\":0,\"duration_ms\":5}}")" "sched|read" "108-7w2k 7e1's plant on $JA7_108 again"
idle104; fresh108; mutant108 c7-me2elif p7-me2elif -- --after-only
check "$MUTRC108|$(failline "$MUT108" "$ME2ID7_108" "$(me2_7_108 p7.me2fail "$JA7_108")")|$(noteline "$MUT108" "$ME2ID7_108" "$(me2_7_108 p7.me2run "$JA7_108")" "$(qtv108 p7.me2runt)")" "0|no|yes" \
  "108-7w2 a weakened copy whose ME-CA2 FAIL branch is never taken: $JA7_108 at (L, −1) under a later cycle reads 'running since …, no later cycle yet', a note, PASSED — caught by 108-7e1-$JA7_108"
check "$(me2back7_108 s108-7w2)|$(kept107)|$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)" "1|0|0" "108-7w* master_schedule's row back byte for byte, nothing kept, no weakened copy left"
# 7z — master's close pass, then a PASSED --after-only; the exit as 108-7 found it
master106 "108-7z0"
aft108 "108-7z" PASSED $L2ON108
check "$(kv108 "$(ms108)" budget)|$(kept107)|$(kept108)|$(ls -A "$STK7_108" | grep -c .)|$(sha256sum < "$STATE108" | cut -c1-16)|$(live)" "$MB6_108|0|0|0|$ST6_108|$P108" \
  "108-7zz the exit: master_budget_seconds as before 108-7, nothing kept by either seed, nothing of step 6's own kept, the deploy's state file as step 5 left it, $P108 serving, a PASSED --after-only"

# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
# 108-6 on S1 — --after-only and the owner's steps keyed on LK-AO (map-cases 108-6; root docs/77 §QF.15.3 QD24; §QF.16). The
# owner's steps print only after a PASSED --after-only, by LK-AO's reading of Part QF's two switches: both off — the steps
# from step 0, step 5's two commands alone with text between, the second only where Part Q reads on; both on — the
# switch-on is done; one on, or not read — that state named, no uCRM step and no command. Each case runs master's close
# pass first (before its plant, so that master never runs on a planted or switched-on state), so that ME-CA1 reads PASS.
# The commands 6d′ and 6d run are the ones 6a's run printed.
# ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
echo; echo "== 108-6. on S1: the owner's steps keyed on LK-AO (QD24) — off/off with Q on (6a), Q off (6c), the refused order (6d′), LK-AO unread in both forms (6g), off/on planted (6f), then both on, as printed (6d) =="
# 6a — off/off, Q on: the steps from step 0, in order, step 5's two commands each alone with text between (fees, then — Part Q
# reading on — full), no REDEPLOY capitals, no name, plan or amount; the two reading scripts on prose lines only; the rollback
# block's "both read off"; every command alone (the one-block rule)
master106 "108-6a0"
aft108 "108-6a" PASSED $L2ON108
O6A_108="$AFT108"; T6A_108="$AFTT108"; F6A_108="$R108/run-$T6A_108.txt"
FON6_108="$(printed108 "$O6A_108" "$EFON6_108")"; FUON6_108="$(printed108 "$O6A_108" "$EFUON6_108")"   # what 6d′ and 6d run: as 6a's run printed them
L1_108="$(lnx6_108 "$O6A_108" "      $EFON6_108")"; L2_108="$(lnp6_108 "$O6A_108" "$(qtv108 p6.then2)" "$L1_108")"; L3_108="$(lnx6_108 "$O6A_108" "      $EFUON6_108" "$L2_108")"
check "$(has "$O6A_108" "$(qtr108 p6.ownhd '$EXPECTED_VERSION' "$V108")")|$(cntp6_108 "$O6A_108" "$(qtv108 p6.ownp)")|$(for k108 in p6.step0 p6.s1 p6.s2 p6.s2c p6.s3 p6.s4 p6.s5 p6.s6 p6.s7 p6.s7c; do cntp6_108 "$O6A_108" "$(qtv108 "$k108")"; done | paste -sd, -)|$(ord6_108 "$(lnp6_108 "$O6A_108" "$(qtv108 p6.step0)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s1)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s5)")" "$L1_108" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s7)")")|$(ord6_108 "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s2)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s2c)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s3)")")|$(ord6_108 "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s7)")" "$(lnp6_108 "$O6A_108" "$(qtv108 p6.s7c)")")|$(has "$O6A_108" "$(qtv108 p6.redepcap)")|$(has "$O6A_108" "$(qtr108 p6.qnot '$QF_AO_Q' off)")|$(has "$O6A_108" "$(qtv108 p6.full2no)")" \
      "yes|1|1,1,1,1,1,1,1,1,1,1|ordered|ordered|ordered|no|no|no" \
  "108-6a the owner's steps after a PASSED --after-only with LK-AO reading both of Part QF's switches off and Part Q on: the header, step 0 (N-QF13 first) and steps 1–7 once each, in order; step 2's sentence naming the feed's cache (public_prices_cache.json, max-age=300) and step 7's naming 'its cache', once each and in place — the first after step 2's line and before step 3's, the second after step 7's (QD34; review 5, D-1); no REDEPLOY capitals (REDEPLOY empty); no Q-off note"
check "$FON6_108|$FUON6_108|$(grep -cxF -- "      $EFON6_108" <<<"$O6A_108")|$(grep -cxF -- "      $EFUON6_108" <<<"$O6A_108")|$(ord6_108 "$L1_108" "$L2_108" "$L3_108")|$(has "$O6A_108" "$(qtv108 p6.feespromise | sed 's/\\"/"/g')")|$(has "$O6A_108" "$(qtv108 p6.fullpromise | sed 's/\\"/"/g')")" \
      "$EFON6_108|$EFUON6_108|1|1|ordered|yes|yes" \
  "108-6a' step 5's two commands as the script assigns them (owner_cmds), each alone on its line once: quote_fees_enabled's, then the sentence 'Then, only once that line has printed, the second', then connection_quote_full_enabled's — each followed by the line it prints once saved"
check "$(has "$O6A_108" "$(wchg6_108 off off)")|$(has "$O6A_108" "$(qtv108 p6.bothoff)")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$O6A_108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$O6A_108")|$(pbl6_108 "$O6A_108" connection_quote_full_enabled "$KQON6_108")|$(pbl6_108 "$O6A_108" quote_fees_enabled "$KQON6_108")" \
      "yes|yes|0|0|0|0" \
  "108-6a\" the summary: Part QF's two switches as LK-AO reads them, off and off; the rollback block's 'both read off in every place … nothing to switch off now' — no off command, and none in the put-back paragraph"
B6A_108="$(own6_108 "$O6A_108")"
check "$(names6_108 "$O6A_108")|$( [ "$(grep -cFf "$NAMES108" "$U99/state.json" 2>/dev/null)" -ge 1 ] && echo read):$( [ "$(grep -cFf "$NAMES102" "$U99/state.json" 2>/dev/null)" -ge 1 ] && echo read):$(kitcat6_108 | grep -cxFf <(kitpat6_108)):$( { [ "$KITS108" -ge 1 ] && [ "$(git -C "$REPO" show "$P108F:$P/assets/shop/catalogue.json" 2>/dev/null | grep -cFf <(kitpat6_108))" -ge "$KITS108" ]; } 2>/dev/null && echo live)|$(amt6_108 "$B6A_108")|$( [ "$(amt6_108 "$(cat "$U99/state.json" 2>/dev/null)")" -ge 1 ] 2>/dev/null && echo read)|$( [ "$(grep -c . <<<"$B6A_108")" -ge 40 ] && echo block)|$(blk6_108 "$F6A_108")|$(cntp6_108 "$O6A_108" "$(qtv108 p6.dnbai)")" \
      "0:0:0|read:read:$KITS108:live|0|read|block|0:0:0 setcfg=2 repair=0|1" \
  "108-6a* no product name, plan name or amount: the archived plans' names, the stand-in catalogue's and the kits' plans (every kit's in the pin's catalogue, and KITN108's variant; read at run time, never typed) in no line, none of the catalogue's amounts in the owner's steps — each reading finding them in the stand-in's state, and the kits' patterns covering all $KITS108 of the pin's catalogue's kit plans (a set check against part 3's count, not two line counts) and found in that catalogue in Git, at least $KITS108 lines (review 1, P6-1); the one-block rule (rh108q.py blocks108): no line with two commands, no two command lines together, scripts/part-e-readings.sh and scripts/dnb-ai-check.sh on no command line — on prose lines (step 0's, step 2's checks), the two set_config lines its own"
r18keep108 "108-6a" "$O6A_108" >/dev/null
# 6a's weakened copies: the second command printed only when Part Q reads "x" — the full command missing; the step-0 line taken out
anc108 p6-qfaoq "$(qtv108 p6.qon)" "$(qtv108 p6.qon | sed 's/= "on"/= "x"/')"
anc108 p6-step0 "$(qtv108 p6.step0w)" '  : rh108-step0-taken-out'
idle104; fresh108; mutant108 c6a-qfaoq p6-qfaoq -- --after-only
check "$(verd108 "$MUT108")|$(grep -cxF -- "      $EFUON6_108" <<<"$MUT108")|$(has "$MUT108" "$(qtv108 p6.full2no)")|$(grep -cxF -- "      $EFON6_108" <<<"$MUT108")" "PASSED|0|yes|1" \
  "108-6aw1 a weakened copy whose second command prints only where Part Q reads 'x': connection_quote_full_enabled's command is missing, 'is not printed' in its place — caught by 108-6a'"
idle104; fresh108; mutant108 c6a-step0 p6-step0 -- --after-only
check "$(verd108 "$MUT108")|$(cntp6_108 "$MUT108" "$(qtv108 p6.step0)")|$(cntp6_108 "$MUT108" "$(qtv108 p6.s1)")" "PASSED|0|1" \
  "108-6aw2 a weakened copy with the step-0 line taken out: N-QF13 first is missing, step 1 still printed — caught by 108-6a"

# 6c — Part Q off with 5.18.107's own printed line (107-8b's), run as printed: the installed set_config is now 5.18.108's (the
# pin's, by sha256), which manages Q. The off/off steps then say in capitals that Q must be on first, print quote_fees_enabled's
# command for reference only, and say the second is not printed; LK-AO names Q in the file and the store row. Then Q on again,
# as printed (107-7z's line).
master106 "108-6c0"
OQ6C_108="$(run_line108c "" "$QOFF107")"; RQ6C_108="$(rc108)"
check "$RQ6C_108|$(has "$OQ6C_108" '  connection_quote_enabled = 0')|$(jv108 connection_quote_enabled)|$(js108 connection_quote_enabled)|$( [ "$(sha256sum < "$PD/tools/set_config.php" 2>/dev/null | cut -c1-64)" = "$(git -C "$REPO" show "$P108F:$P/tools/set_config.php" 2>/dev/null | sha256sum | cut -c1-64)" ] && echo pin)" \
      '0|yes|"0"|"0"|pin' \
  "108-6c0 Q off through $BV108's printed line (107-8b's), run as printed — the installed set_config, $V108's (the pin's sha256): '  connection_quote_enabled = 0', exit 0, '0' in kyc_config.json and the store row"
aft108 "108-6c" PASSED $L2ON108
check "$(lkao108 "$AFT108")|$(has "$AFT108" "$(qtr108 p6.ownhd '$EXPECTED_VERSION' "$V108")")|$(ord6_108 "$(lnp6_108 "$AFT108" "$(qtr108 p6.qnot '$QF_AO_Q' off)")" "$(lnp6_108 "$AFT108" "$(qtv108 p6.dnr)")" "$(lnx6_108 "$AFT108" "      $FON6_108")" "$(lnp6_108 "$AFT108" "$(qtv108 p6.full2no)")")|$(grep -cxF -- "      $FON6_108" <<<"$AFT108")|$(grep -cxF -- "      $EFUON6_108" <<<"$AFT108")|$(cntp6_108 "$AFT108" "$(qtv108 p6.then2)")|$(has "$AFT108" "$(wchg6_108 off off)")|$(has "$AFT108" "$(qtv108 p6.bothoff)")" \
      "$(lkx108 connection_quote_enabled)|yes|ordered|1|0|0|yes|yes" \
  "108-6c Q off: LK-AO names connection_quote_enabled in the file and the store row as changed since the deploy; the off/off steps, then PART Q'S SWITCH … DOES NOT READ ON (LK-AO: off), AND Q MUST BE ON, 'DO NOT RUN THE LINE BELOW FROM THIS LOG', quote_fees_enabled's command for reference only (6a's, once), 'The second … is not printed'; no full command, no 'Then, only once'"
OQ6C2_108="$(run_line108c "" "$QON107")"
check "$(rc108)|$(has "$OQ6C2_108" '  connection_quote_enabled = 1')|$(jv108 connection_quote_enabled)|$(js108 connection_quote_enabled)" '0|yes|"1"|"1"' \
  "108-6c' Q on again through $BV108's printed line (107-7z's), run as printed: '  connection_quote_enabled = 1', exit 0, '1' in kyc_config.json and the store row"

# 6d′ — the refused order: connection_quote_full_enabled's command as 6a printed it, run first, quote_fees_enabled off: the
# installed set_config's own refusal (the pin's text, once in it), nothing saved — k and s as they were; the command logged
# itself. Its exit status is the printed pipeline's — tee's (RH-NOTE).
SCNY6_108='Not yet: quote_fees_enabled is off. Switch quote_fees_enabled on first, then this. Nothing was saved.'   # the pin's tools/set_config.php's own refusal, counted once in it below
QF6D0_108="$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)"
O6DR_108="$(run_line108c "" "$FUON6_108")"; RDR6_108="$(rc108)"
LG6DR_108="$(ls -1t "$OUT108"/seton-connection_quote_full_enabled-*.log 2>/dev/null | head -1)"
check "$(git -C "$REPO" show "$P108F:$P/tools/set_config.php" 2>/dev/null | grep -cF -- "$SCNY6_108")|$(grep -cF -- "$SCNY6_108" "$PD/tools/set_config.php" 2>/dev/null)|$RDR6_108|$(has "$O6DR_108" "$SCNY6_108")|$(has "$O6DR_108" "$FUP6_108")|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$( [ -n "$LG6DR_108" ] && grep -cF -- "$SCNY6_108" "$LG6DR_108")" \
      "1|1|0|yes|no|$QF6D0_108|1" \
  "108-6d′ connection_quote_full_enabled's command, as 6a printed it, run first: set_config's own refusal (the pin's text, once in it and in the installed tool) — 'Not yet: quote_fees_enabled is off … Nothing was saved', never '= 1'; both switches as they were in kyc_config.json and the store row; the refusal in the command's own log"
echo "  note  RH-NOTE 108-6d′: the printed command's exit status is its pipeline's — tee's, $RDR6_108 — while set_config itself exits 1 on the refusal; map-cases 6d′'s 'exit 1' is set_config's own, which the printed command does not carry (the script is right). The refusal and 'nothing saved' are what it shows"

# 6g — LK-AO unread (design §B.14), two forms. The real plant: <data>/config.json made text that does not decode (a FIXTURE, kept
# first, put back after; no RH108SECRET- mark), so the LK reading reads d unread — rb_kq: unread, never off. What the script
# really does is asserted: the summary's words (unread, unread) and the rollback block's and the put-back paragraph's off
# commands, in every verdict (both print whenever the mode is not a rollback); no step-0 line, no uCRM step and no switch-on
# command in any; the owner's-steps "none printed … Not read" only after a PASSED run — otherwise no owner's steps at all;
# which checks FAILed is recorded, and the verdict, its exit status and its FAIL lines are asserted to agree (review 1, P6-2).
# The reader control: a weakened copy whose LK reading says unread=d with nothing planted, so
# the PASSED and unread print path runs; and the map's weakened copy on top of it (rb_kq reading off for a place not read):
# the off/off steps print — caught.
master106 "108-6g0"
CF6K_108="$STK7_108/config6g"
if [ -e "$CF6_108" ]; then cp -p "$CF6_108" "$CF6K_108"; printf 'RH108 not json {' > "$CF6_108"
else : > "$CF6K_108.absent"; printf 'RH108 not json {' > "$CF6_108"; chown 1000:1000 "$CF6_108"; chmod 644 "$CF6_108"; fi
check "$(python3 -I -c 'import json, sys; json.load(open(sys.argv[1], encoding="utf-8"))' "$CF6_108" >/dev/null 2>&1 && echo decodes || echo undecodable)|$(setpriv --reuid 1000 --regid 1000 --clear-groups -- test -r "$CF6_108" && echo readable)|$( { [ -e "$CF6K_108" ] || [ -e "$CF6K_108.absent" ]; } && echo kept)" \
      "undecodable|readable|kept" "108-6g0 <data>/config.json made text that does not decode (a FIXTURE, kept first — or its absence recorded), readable by the book's owner"
idle104; fresh108; O6G_108="$(run108c --after-only)"; T6G_108="$(last108)"; RC6G_108="$(rc108)"; V6G_108="$(verd108 "$O6G_108")"
F6G_108="$(grep -E '^  FAIL  ' <<<"$O6G_108" | awk '{ print $2 }' | LC_ALL=C sort -u | paste -sd, -)"
if [ -e "${CF6K_108:?}.absent" ]; then rm -f -- "${CF6_108:?}" "${CF6K_108:?}.absent"; else cp -p "${CF6K_108:?}" "$CF6_108" && rm -f -- "${CF6K_108:?}"; fi
check "$( [ -e "$CF6_108" ] && sha256sum < "$CF6_108" | cut -c1-64 || echo absent)|$(ls -A "$STK7_108" | grep -c .)" "$CFS6_108|0" "108-6g* <data>/config.json back as it was (its sha256, or absent as it was), nothing left kept"
mkdir -p "$R108/case/108-6g"; printf 'verdict=%s rc=%s fails=%s\n' "$V6G_108" "$RC6G_108" "${F6G_108:--}" > "$R108/case/108-6g/fails"
case "$V6G_108" in PASSED) W6G_108="1|yes|yes|yes" ;; *) W6G_108="0|no|no|no" ;; esac
case "$V6G_108" in PASSED) E6G_108="0:0" ;; NOTYET) E6G_108="3:0" ;; FAILED:[1-9]*) E6G_108="1:${V6G_108#FAILED:}" ;; *) E6G_108="refused:$V6G_108" ;; esac   # the exit status and the FAIL lines the verdict read must carry (aft108's agreement; review 1, P6-2): PASSED 0 and none, NOT YET 3 and none, FAILED:<n> 1 and n; no verdict line refused
check "$RC6G_108:$(fails "$O6G_108")|$(cntp6_108 "$O6G_108" "$(qtv108 p6.ownp)")|$(has "$O6G_108" "$(qtr108 p6.nonepr '$QF_AO_FEES' unread)")|$(has "$O6G_108" "$(qtr108 p6.notread '$(kv "${LK_AO_LINE:-}" unread)' d '$(kv "${LK_AO_LINE:-}" nsctl)' ok)")|$(has "$O6G_108" "$(qtv108 p6.notread2)")|$(cntp6_108 "$O6G_108" "$(qtv108 p6.step0)")|$(cntp6_108 "$O6G_108" "$(qtv108 p6.s1)")|$(grep -cxF -- "      $EFON6_108" <<<"$O6G_108")|$(grep -cxF -- "      $EFUON6_108" <<<"$O6G_108")|$(has "$O6G_108" "$(wchg6_108 unread unread)")|$(has "$O6G_108" "$(rbq6_108 unread unread)")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$O6G_108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$O6G_108")|$(pbl6_108 "$O6G_108" connection_quote_full_enabled "$KQUN6_108")|$(pbl6_108 "$O6G_108" quote_fees_enabled "$KQUN6_108")" \
      "$E6G_108|$W6G_108|0|0|0|0|yes|yes|2|2|1|1" \
  "108-6g the real plant, read $V6G_108 (exit $RC6G_108, $(fails "$O6G_108") FAIL line(s) — the three agreeing, as aft108 asserts: PASSED 0 and none, NOT YET 3 and none, FAILED:<n> 1 and n; review 1, P6-2): Part QF's two switches as LK-AO reads them, unread and unread — never off; no step 0, no uCRM step, no switch-on command; the rollback block and the put-back paragraph naming both as not read, each off command alone; $( [ "$V6G_108" = PASSED ] && echo "PASSED, so 'none printed … unread' and 'Not read (… unread=d nsctl=ok)'" || echo "not PASSED, so no owner's steps at all") (design §B.14)"
echo "  note  RH-NOTE 108-6g: with <data>/config.json undecodable the --after-only read $V6G_108 (exit $RC6G_108); its FAIL lines' checks: ${F6G_108:-none} — kept in $R108/case/108-6g/fails (design §B.14; map-cases 6g's open question)"
A6G_108="$(qtv108 p6.lkunr)"; anc108 p6-lkunr "$A6G_108" "${A6G_108%%\$unread*}'d',"
K6G_108="$(qtv108 p6.kqoff)"; K6G_108R="${K6G_108#*&& }"; anc108 p6-kqoff "$K6G_108" "${K6G_108R%% ||*}   # rh108-kqoff"
idle104; fresh108; mutant108 c6g-lkunr p6-lkunr -- --after-only
check "$(verd108 "$MUT108")|$(has "$MUT108" "$(qtr108 p6.nonepr '$QF_AO_FEES' unread)")|$(has "$MUT108" "$(qtr108 p6.nonepr2 '$QF_AO_FULL' unread)")|$(has "$MUT108" "$(qtr108 p6.notread '$(kv "${LK_AO_LINE:-}" unread)' d '$(kv "${LK_AO_LINE:-}" nsctl)' ok)")|$(has "$MUT108" "$(qtv108 p6.notread2)")|$(cntp6_108 "$MUT108" "$(qtv108 p6.step0)")|$(cntp6_108 "$MUT108" "$(qtv108 p6.s1)")|$(grep -cxF -- "      $EFON6_108" <<<"$MUT108")|$(grep -cxF -- "      $EFUON6_108" <<<"$MUT108")|$(has "$MUT108" "$(wchg6_108 unread unread)")|$(has "$MUT108" "$(rbq6_108 unread unread)")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$MUT108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$MUT108")|$(pbl6_108 "$MUT108" connection_quote_full_enabled "$KQUN6_108")|$(pbl6_108 "$MUT108" quote_fees_enabled "$KQUN6_108")|$(blk6_108 "$R108/mutants/run-$MUTT108.txt")" \
      "PASSED|yes|yes|yes|yes|0|0|0|0|yes|yes|2|2|1|1|0:0:0 setcfg=4 repair=0" \
  "108-6g' the reader control — a weakened copy whose LK reading says unread=d, nothing planted: PASSED, and the owner's steps 'none printed: LK-AO reads quote_fees_enabled unread and connection_quote_full_enabled unread', 'Not read (LK-AO's reading: unread=d nsctl=ok): no uCRM step and no command is printed'; no step 0, no uCRM step, no switch-on command; the rollback block and the put-back paragraph naming both, each off command alone"
idle104; fresh108; mutant108 c6g-kqoff p6-lkunr p6-kqoff -- --after-only
check "$(verd108 "$MUT108")|$(has "$MUT108" "$(qtr108 p6.ownhd '$EXPECTED_VERSION' "$V108")")|$(cntp6_108 "$MUT108" "$(qtv108 p6.step0)")|$(grep -cxF -- "      $EFON6_108" <<<"$MUT108")|$(has "$MUT108" "$(qtv108 p6.notread2)")|$(has "$MUT108" "$(wchg6_108 off off)")" "PASSED|yes|1|1|no|yes" \
  "108-6g\" the map's weakened copy on the reader control — rb_kq reading off where a place was not read: the off/off steps print, step 0 and the switch-on command among them — caught by 108-6g'"

# 6f — off/on, a state set_config never makes (it refuses that order): planted with rh108-seed.php's setk108 — k and s together
# through the release's own PluginConfig::saveOverrides, the generic writer (both kept first) — connection_quote_full_enabled '1',
# quote_fees_enabled '0'; LK-AO names both, the owner's steps name the state and print nothing; the rollback block names both,
# its two off commands each alone, the put-back paragraph connection_quote_full_enabled's alone. Then undone, byte for byte.
master106 "108-6f0"
QF6F0_108="$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)"
K6F_108="$(seedk108 "$(pinroot108)" setk108 p108-6f '"keys":{"connection_quote_full_enabled":"1","quote_fees_enabled":"0"}')"
check "$(sd108 "$K6F_108" op)|$(sd108 "$K6F_108" places)|$(sd108 "$K6F_108" fixture)|$(sd108 "$K6F_108" kept)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(case "$(sd108 "$K6F_108" boot_warnings)" in [0-9]*) echo counted ;; *) echo unread ;; esac)" \
      'setk108|k,s|0|k,s|"1"|"1"|"0"|"0"|counted' \
  "108-6f0 off/on planted through PluginConfig::saveOverrides (setk108, the generic writer; both places kept first): connection_quote_full_enabled '1', quote_fees_enabled '0' in kyc_config.json and the store row — the seed's boot counted its carried WARNING(s): $(sd108 "$K6F_108" boot_warnings)"
aft108 "108-6f" PASSED $L2ON108
check "$(lkao108 "$AFT108")|$(cntp6_108 "$AFT108" "$(qtv108 p6.ownp)")|$(has "$AFT108" "$(qtr108 p6.nonepr '$QF_AO_FEES' off)")|$(has "$AFT108" "$(qtr108 p6.nonepr2 '$QF_AO_FULL' on)")|$(has "$AFT108" "$(qtv108 p6.offon)")|$(cntp6_108 "$AFT108" "$(qtv108 p6.step0)")|$(cntp6_108 "$AFT108" "$(qtv108 p6.s1)")|$(grep -cxF -- "      $EFON6_108" <<<"$AFT108")|$(grep -cxF -- "      $EFUON6_108" <<<"$AFT108")|$(has "$AFT108" "$(wchg6_108 off on)")|$(has "$AFT108" "$(rbq6_108 on off)")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$AFT108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$AFT108")|$(pbl6_108 "$AFT108" connection_quote_full_enabled "$KQON6_108")|$(pbl6_108 "$AFT108" quote_fees_enabled "$KQON6_108")" \
      "$(lkx108 connection_quote_full_enabled quote_fees_enabled)|1|yes|yes|yes|0|0|0|0|yes|yes|2|1|1|0" \
  "108-6f off/on: LK-AO names both switches in the file and the store row; the owner's steps 'none printed: LK-AO reads quote_fees_enabled off and connection_quote_full_enabled on' — 'not a state set_config makes … no uCRM step and no command is printed'; the rollback block names both, each off command alone; the put-back paragraph connection_quote_full_enabled's alone, its command worded as running"
K6FU_108="$(seedk108 "$(pinroot108)" setk108_undo p108-6f)"
check "$(sd108 "$K6FU_108" op)|$(sd108 "$K6FU_108" since_k)|$(sd108 "$K6FU_108" since_s)|$(kept108)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" \
      "setk108_undo|as-planted|as-planted|0|$QF6F0_108" \
  "108-6f* undone: kyc_config.json and the store row's text put back byte for byte, each found as planted; nothing kept; both switches as before"

# 6d — on/on: Part QF's two switches on through 6a's own printed commands, run as printed, in their order — each prints the line
# the script promised; then the PASSED --after-only: LK-AO names exactly the two switches in the file and the store row (QD12),
# the switch-on done with no step printed again, the rollback block naming both on with their off commands, each alone, a line
# of text between, the put-back paragraph naming both with no repair; AC-CA2 and R16 ok with both live switches on (QD22, QD23)
master106 "108-6d0"
O6D1_108="$(run_line108c "" "$FON6_108")"
check "$(rc108)|$(has "$O6D1_108" "$FEP6_108")|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)" '0|yes|"1"|"1"' \
  "108-6d1 quote_fees_enabled on through 6a's printed command, run as printed: '  quote_fees_enabled = 1' (the line the script promises), exit 0, '1' in kyc_config.json and the store row"
O6D2_108="$(run_line108c "" "$FUON6_108")"
check "$(rc108)|$(has "$O6D2_108" "$FUP6_108")|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)" '0|yes|"1"|"1"' \
  "108-6d2 connection_quote_full_enabled on through 6a's printed command, run as printed, the first saved: '  connection_quote_full_enabled = 1', exit 0, '1' in kyc_config.json and the store row"
aft108 "108-6d" PASSED $L2ON108
O6D_108="$AFT108"; F6D_108="$R108/run-$AFTT108.txt"
LR1_108="$(lnp6_108 "$O6D_108" "$(rbq6_108 on on)")"; LR2_108="$(lnx6_108 "$O6D_108" "      $EFUOFF6_108" "$LR1_108")"; LR3_108="$(lnp6_108 "$O6D_108" "$(qtv108 p6.then)" "$LR2_108")"; LR4_108="$(lnx6_108 "$O6D_108" "      $EFOFF6_108" "$LR3_108")"
check "$(grep -cF -- "$(qtv108 p6.lkao)" "$DEPLOY108")|$(lkao108 "$O6D_108")|$(has "$O6D_108" "$(qtv108 p6.done)")|$(cntp6_108 "$O6D_108" "$(qtv108 p6.ownp)")|$(cntp6_108 "$O6D_108" "$(qtv108 p6.step0)")|$(cntp6_108 "$O6D_108" "$(qtv108 p6.s1)")|$(grep -cxF -- "      $EFON6_108" <<<"$O6D_108")|$(grep -cxF -- "      $EFUON6_108" <<<"$O6D_108")|$(has "$O6D_108" "$(qtv108 p6.redepcap)")|$(has "$O6D_108" "$(wchg6_108 on on)")" \
      "1|$(lkx108 connection_quote_full_enabled quote_fees_enabled)|yes|1|0|0|0|0|no|yes" \
  "108-6d LK-AO (the script's own line, read by 108-pre's reader) names exactly quote_fees_enabled and connection_quote_full_enabled, each in the file and the store row, as changed since the deploy (QD12); 'the switch-on is done (LK-AO)', no step and no switch-on command printed again; no REDEPLOY capitals; the summary reads both on"
check "$(ord6_108 "$LR1_108" "$LR2_108" "$LR3_108" "$LR4_108")|$(grep -cxF -- "      $EFUOFF6_108" <<<"$O6D_108")|$(grep -cxF -- "      $EFOFF6_108" <<<"$O6D_108")|$(pbl6_108 "$O6D_108" connection_quote_full_enabled "$KQON6_108")|$(pbl6_108 "$O6D_108" quote_fees_enabled "$KQON6_108")|$(blk6_108 "$F6D_108")" \
      "ordered|2|2|1|1|0:0:0 setcfg=4 repair=0" \
  "108-6d' the rollback block: 'connection_quote_full_enabled on, quote_fees_enabled on by the run's latest reading', connection_quote_full_enabled's off command, the line between, quote_fees_enabled's — each alone, in that order; the put-back paragraph names both as reading on, each command worded as running (the installed set_config the pin's), no repair; the one-block rule holds"
check "$(okid6_108 "$O6D_108" "$(qtr108 p6.ac2 '$BASELINE_VERSION' "$BV108")")|$(okid6_108 "$O6D_108" "$(qtr108 p6.r16 '$BASELINE_VERSION' "$BV108")")|$(r18keep108 108-6d "$O6D_108")" "yes|yes|held" \
  "108-6d\" with both live switches on: AC-CA2 ok — the drive runs under its own configuration (QD22); R16 ok — the installed assistant builds $BV108's prompt on this configuration, K, Q and Part QF on (PERSONA, QD23); R18 held"

# ── 108-6z — the exit, S1 with Part QF on (design §F step 6 → step 7): 5.18.108 serving, every file the pin's, the deploy's state
# file and LK key as step 5 left them (REDEPLOY empty); Part QF's two switches '1' in kyc_config.json and the store row, set by
# the owner's own printed commands; K, Q and W.1 '1' in both; <data>/config.json and master_budget_seconds as found; nothing kept
# by any seed or by step 6, nothing armed, no weakened copy left, every anchor set one found once in the script ──
check "$(live)|$(inst_ver)|$(installed108 "$P108F")|$(sget108 "$STATE108" REDEPLOY)|$(sha256sum < "$STATE108" | cut -c1-16)|$(keysum108)|$(jv108 quote_fees_enabled)|$(js108 quote_fees_enabled)|$(jv108 connection_quote_full_enabled)|$(js108 connection_quote_full_enabled)|$(nsd107)|$(kvs108 sjv quoted_no_prices_enabled connection_quote_enabled ai_burst_merge_enabled)|$( [ -e "$CF6_108" ] && sha256sum < "$CF6_108" | cut -c1-64 || echo absent)|$(kv108 "$(ms108)" budget)|$(kept108)|$(kept107)|$(ls -A "$STK7_108" | grep -c .)|$(LEFT108)|$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' -newer "$DEPLOY108" 2>/dev/null | grep -c .)|$(ancc108 | cut -d'|' -f1)" \
      "$P108|$V108|0||$ST6_108|$KS6_108|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|\"1\"|$CFS6_108|$MB6_108|0|0|0|none|0|0" \
  "108-6z the exit, S1 with Part QF on (design §F, step 7's start): $P108 serving, every file the pin's, the deploy's state file and LK key as step 5 left them (REDEPLOY empty); quote_fees_enabled and connection_quote_full_enabled '1' in kyc_config.json and the store row, by the owner's own printed commands; K, Q and W.1 '1' in both; <data>/config.json and master_budget_seconds as found; nothing kept, nothing armed, no weakened copy left, every anchor found once"
