
# ── The runs (MAP-rehearse §3.1). run109 [--type KEY=ANSWER]… [--ahead WORD] [--notty] [--hold FILE] [--script FILE]
# [--env K=V]… OPTION… — run108's form (S108H 1132–1165) on this release's folders: the script's exit status kept
# ($R109/rc/run-<n>.rc — PASSED and PASSED — 093 NOT WHOLE 0, FAILED or NO-GO 1, NOT YET 3, an option error 64), the run's
# state before it (backups, state files, LK key, read by quiet109), RH106_TOUCH set (stamp_copy's touch on the clock, and
# the touch hooks), GUARD_SECONDS=3, DNB_RECORDS the chain's records (5.18.109 reads PREV_STATE in $RECS/dnb-5.18.108),
# DNB_SALES_LOG_DIR and — new — DNB_REPAIR_LOG_DIR in the sandbox (repair-093.sh's default is under /root).
# Every answer is TYPED BY PROMPT: the attestation drains type-ahead from /dev/tty for 0.2 s before it asks (fw_tag; MAP-
# rehearse §1 fact 4), so run108's answer written at the start would be drained. The typist (typist109.py, below) reads the
# run's own stream and writes each ANSWER only once its KEY — a registered text — has appeared there after the previous
# one. It runs BESIDE the run, never inside its pipeline: it writes into a FIFO the pseudo-terminal's input reads, and the
# moment the run ends run109 marks it done and stops it — so a run that ends before a prompt (a stage-A NO-GO, a declined
# attestation, a B1 refusal) never waits for a key. Every key a run did not reach is written to that run's own file
# $R109/rc/run-<n>.unanswered (empty when every key was answered; the case asserts it); only a key the typist waited 300 s
# for while the run was still alive is a wait failure (wait104.fail), and then the FIFO is closed, so the script reads end
# of input. --ahead WORD is written the moment the stage-A GO line is in the stream (the type-ahead case, N10c). --notty runs
# under setsid with stdin /dev/null and no controlling terminal: /dev/tty cannot be opened (N10d). The stream file is
# always set (R109_STREAM, or the run's own under logs/). Every run keeps A13's four lines and its verdict, and R18's lines
# (design §B.10: for reading only — no case is re-run; a locks=dropped is a FAIL of its case). ──
TYPIST109="$H109/typist109.py"
cat > "$TYPIST109" <<'PY'
# typist109.py STREAM HOLD AHEAD GOKEY FAILFILE LABEL DONE UNANSWERED [KEY=ANSWER]… — writes each ANSWER (and a newline) to
# stdout (the FIFO the pseudo-terminal's input reads) only once KEY has appeared in STREAM after the previous key; HOLD (a
# file, or -) delays the last answer until it exists; AHEAD (a word, or -) is written as soon as GOKEY appears, before any
# key. DONE is the file run109 makes the moment the run has ended: the typist then stops waiting at once and writes nothing
# more. Whatever it ends by — every answer written, DONE, SIGTERM, a wait over 300 s — it writes UNANSWERED: one line for
# each answer not written ("ahead", "hold" or "key<n>=<KEY>"), nothing when all were. A wait over 300 s is a wait failure
# (FAILFILE) only while DONE does not exist — the run was still alive when its prompt did not come. A KEY is split from its
# ANSWER at the last "=" (no answer holds one).
import os, signal, sys, time
st, hold, ahead, gokey, failf, label, done, unans = sys.argv[1:9]
pairs = [a.rsplit('=', 1) for a in sys.argv[9:]]
out = sys.stdout.buffer
pos = 0
said = {'ahead': ahead == '-', 'hold': True, 'keys': 0}
def finish(code):
    left = []
    if not said['ahead']:
        left.append('ahead')
    if hold != '-' and not said['hold']:
        left.append('hold')
    for n in range(said['keys'], len(pairs)):
        left.append('key%d=%s' % (n + 1, pairs[n][0] if len(pairs[n]) == 2 else '?'))
    try:
        with open(unans, 'w') as f:
            f.write(''.join(x + '\n' for x in left))
    except OSError:
        pass
    sys.exit(code)
signal.signal(signal.SIGTERM, lambda s, f: finish(0))
def stream():
    try:
        with open(st, 'rb') as f:
            return f.read().decode('utf-8', 'replace')
    except OSError:
        return ''
def wait(test, step):
    t0 = time.time()
    while time.time() - t0 < 300.0:
        if os.path.exists(done):
            return 'done'
        if test():
            return 'yes'
        time.sleep(step)
    return 'done' if os.path.exists(done) else 'timeout'
def seen(key):
    def f():
        global pos
        i = stream().find(key, pos)
        if i >= 0:
            pos = i + len(key)
            return True
        return False
    return f
def fail(why, r):
    if r == 'timeout':
        with open(failf, 'a') as f:
            f.write('typist109:%s:%s\n' % (label, why))
    finish(0)
def say(word):
    try:
        out.write((word + '\n').encode('utf-8'))
        out.flush()
    except (BrokenPipeError, OSError):
        finish(0)
if any(len(p) != 2 or not p[0] for p in pairs):
    with open(failf, 'a') as f:
        f.write('typist109:%s:pairs\n' % label)
    finish(0)
if ahead != '-':
    r = wait(seen(gokey), 0.01)
    if r != 'yes':
        fail('ahead', r)
    say(ahead); said['ahead'] = True
for n, (k, a) in enumerate(pairs):
    r = wait(seen(k), 0.05)
    if r != 'yes':
        fail('key%d' % (n + 1), r)
    if hold != '-' and n == len(pairs) - 1:
        said['hold'] = False
        r = wait(lambda: os.path.exists(hold), 0.05)
        if r != 'yes':
            fail('hold', r)
        said['hold'] = True
    say(a); said['keys'] = n + 1
time.sleep(1.0)
finish(0)
PY
chmod 644 "$TYPIST109"
keysum109() { if [ -e "$LKF109" ]; then sha256sum < "$LKF109" | cut -c1-16; else echo nokey; fi; }
backups109() { ls -d "$OUT109"/backup-* 2>/dev/null | wc -l | tr -d ' '; }
states109() { ls -1 "$OUT109/state-$V109.env"* "$OUT109"/rollback-state-* 2>/dev/null | wc -l | tr -d ' '; }
run109() {
  local types=() ahead="-" notty="" script="$DEPLOY109" extra=() hold="-" n tag o cmd e0 c0 st fifo typ i
  while :; do case "${1:-}" in
    --type) types+=("$2"); shift 2 ;; --ahead) ahead="$2"; shift 2 ;; --notty) notty=1; shift ;;
    --hold) hold="$2"; shift 2 ;; --script) script="$2"; shift 2 ;; --env) extra+=("$2"); shift 2 ;; *) break ;; esac; done
  : > "$SB/docker.log"; : > "$U99/requests.log"; : > "$U99/limits.log"
  n=$(( $(cat "$SB/runs" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$SB/runs"; tag="$(printf '%03d' "$n")"; echo "$tag" > "$R109/rc/last"
  printf '%s|%s|%s\n' "$(backups109)" "$(states109)" "$(keysum109)" > "$R109/rc/run-$tag.pre"
  date -u +%s > "$R109/rc/run-$tag.t0"
  vt_host > "$R109/vault/run-$tag.before"; : > "$R109/exec/run-$tag.rec"; : > "$R109/scan/run-$tag.hits"; : > "$R109/tok/run-$tag.tok"; e0="$(evo_calls)"; c0="$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)"
  st="${R109_STREAM:-$R109/logs/stream-run-$tag.txt}"; : > "$st"; printf '%s\n' "$st" > "$R109/rc/run-$tag.stream"
  cmd="$(printf '%q ' env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT109" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 DN_DATA_DIR="$DATA" \
         DNB_SALES_LOG_DIR="$SALES104" DNB_REPAIR_LOG_DIR="$OUT109" DNB_REPORT_DIR="$REPORT104" RH106_TOUCH=1 \
         FAKE_EXEC_LOG="$R109/exec/run-$tag.rec" FAKE_TMP_SCAN="$SCAN96" FAKE_TMP_HITS="$R109/scan/run-$tag.hits" FAKE_TOK_HITS="$R109/tok/run-$tag.tok" \
         ${extra[@]+"${extra[@]}"} bash "$script" --plugin-base "$PLUGIN_BASE" "$@")"
  if [ -n "$notty" ]; then
    o="$(setsid -w bash -c "$cmd" < /dev/null 2>&1 | tee "$st" | tr -d '\r'; echo "${PIPESTATUS[0]}" > "$R109/rc/run-$tag.rc")"; : > "$R109/rc/run-$tag.unanswered"
  else
    # the typist BESIDE the run (round 1's typist sat in the run's pipeline, so a run that ended before its prompt still
    # waited 300 s a key for it): it writes into a FIFO that script(1) reads as the pseudo-terminal's input; once the
    # pipeline has returned, the done mark stops it at once, and SIGTERM after a second at most
    fifo="$R109/rc/run-$tag.fifo"; rm -f "$fifo" "$R109/rc/run-$tag.done" "$R109/rc/run-$tag.unanswered"; mkfifo -m 600 "$fifo"
    python3 -I "$TYPIST109" "$st" "$hold" "$ahead" "$(qtv109 inf109.goev)" "$R104/wait104.fail" "run109-$tag" "$R109/rc/run-$tag.done" "$R109/rc/run-$tag.unanswered" \
      ${types[@]+"${types[@]}"} > "$fifo" 2>/dev/null &
    typ=$!
    o="$(SHELL=/bin/bash script -qec "$cmd" /dev/null < "$fifo" 2>&1 | tee "$st" | tr -d '\r'; echo "${PIPESTATUS[0]}" > "$R109/rc/run-$tag.rc")"
    : > "$R109/rc/run-$tag.done"
    for i in 1 2 3 4 5 6 7 8 9 10; do kill -0 "$typ" 2>/dev/null || break; sleep 0.1; done
    kill -TERM "$typ" 2>/dev/null; wait "$typ" 2>/dev/null; rm -f "$fifo"
    [ -f "$R109/rc/run-$tag.unanswered" ] || echo "typist:none" > "$R109/rc/run-$tag.unanswered"
  fi
  date -u +%s > "$R109/rc/run-$tag.t1"
  echo "$(( $(evo_calls) - e0 )) $( [ "$(n103 "$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)")" -gt "$(n103 "$c0")" ] && echo cron || echo nocron)" > "$R109/evo/run-$tag.n"
  vt_host > "$R109/vault/run-$tag.after"; cp "$U99/requests.log" "$R109/ucrm/run-$tag.req"; cp "$U99/limits.log" "$R109/ucrm/run-$tag.lim"
  case "$o" in *"$(qtv109 inf109.unkopt)"*) echo "run109-$n" >> "$SB/bad-runs" ;; esac
  if [ -n "${R109_MUTANT_OUT:-}" ]; then printf '%s\n' "$o" > "$R109/mutants/run-$tag.txt"; else printf '%s\n' "$o" > "$R109/run-$tag.txt"; fi
  a13keep109 "run-$tag" "$o" >/dev/null; r18keep109 "run-$tag" "$o" >/dev/null
  # H14 (.noowner109, MAP-seed's) is armed for one whole run and spent when that run ends
  if [ -e "$SB/.noowner109" ]; then rm -f "$SB/.noowner109"; echo "run-$tag" >> "$SB/noowner109.spent"; fi
  [ -z "${REHEARSE_KEEP:-}" ] || printf '%s\n' "$o" > "$REHEARSE_KEEP/run109-$tag-$(basename "$script" .sh)$(printf '%s' "$*" | tr -c 'A-Za-z0-9-' '_').txt"
  printf '%s' "$o"
}
run109c() { run109 --env "LD_PRELOAD=$CLKPRE104" --env "RH104_CLOCK_FILE=$CLKF104" "$@"; }   # under the rehearsal's clock
# run_line109c WORD LINE — a command line exactly as a summary printed it, under the clock, WORD written at the start (the
# owner's tools read their one word with no drain); its exit status kept as run109's (S108H 1167–1185, carried, with
# DNB_REPAIR_LOG_DIR). FW_WORDING_CMD is never run with the header's git pull: fwline109 gives the line to run.
run_line109c() {
  local n tag o cmd e0 c0
  : > "$SB/docker.log"; : > "$U99/requests.log"; : > "$U99/limits.log"
  n=$(( $(cat "$SB/runs" 2>/dev/null || echo 0) + 1 )); echo "$n" > "$SB/runs"; tag="$(printf '%03d' "$n")"; echo "$tag" > "$R109/rc/last"
  printf '%s|%s|%s\n' "$(backups109)" "$(states109)" "$(keysum109)" > "$R109/rc/run-$tag.pre"
  date -u +%s > "$R109/rc/run-$tag.t0"
  vt_host > "$R109/vault/run-$tag.before"; : > "$R109/exec/run-$tag.rec"; : > "$R109/scan/run-$tag.hits"; : > "$R109/tok/run-$tag.tok"; e0="$(evo_calls)"; c0="$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)"
  cmd="$(printf '%q ' env PATH="$SB/datebin:$SB/bin:$PATH" FAKE_TODAY="$AFTER94" DNB_OUT="$OUT109" DNB_RECORDS="$RECS" DNB_WEBSITE="$WEB_OK" GUARD_SECONDS=3 DN_DATA_DIR="$DATA" PLUGIN_BASE="$PLUGIN_BASE" \
         DNB_SALES_LOG_DIR="$SALES104" DNB_REPAIR_LOG_DIR="$OUT109" DNB_REPORT_DIR="$REPORT104" LD_PRELOAD="$CLKPRE104" RH104_CLOCK_FILE="$CLKF104" RH106_TOUCH=1 \
         FAKE_EXEC_LOG="$R109/exec/run-$tag.rec" FAKE_TMP_SCAN="$SCAN96" FAKE_TMP_HITS="$R109/scan/run-$tag.hits" FAKE_TOK_HITS="$R109/tok/run-$tag.tok" bash -c "$2")"
  o="$(printf '%s\n' "$1" | SHELL=/bin/bash script -qec "$cmd" /dev/null 2>&1 | tr -d '\r'; echo "${PIPESTATUS[1]}" > "$R109/rc/run-$tag.rc")"
  date -u +%s > "$R109/rc/run-$tag.t1"
  echo "$(( $(evo_calls) - e0 )) $( [ "$(n103 "$(grep -c . "$R104/logs/cron104.runs" 2>/dev/null)")" -gt "$(n103 "$c0")" ] && echo cron || echo nocron)" > "$R109/evo/run-$tag.n"
  vt_host > "$R109/vault/run-$tag.after"; cp "$U99/requests.log" "$R109/ucrm/run-$tag.req"; cp "$U99/limits.log" "$R109/ucrm/run-$tag.lim"
  case "$o" in *"$(qtv109 inf109.unkopt)"*) echo "run109-$n" >> "$SB/bad-runs" ;; esac
  printf '%s\n' "$o" > "$R109/run-$tag.txt"
  a13keep109 "run-$tag" "$o" >/dev/null; r18keep109 "run-$tag" "$o" >/dev/null
  printf '%s' "$o"
}
# fwline109 LINE — FW_WORDING_CMD as printed, made runnable here: the printed line must equal cmd109 FW_WORDING_CMD, and
# " && git pull origin <BRANCH>" is taken out, asserted exactly once (S108H 4484–4486's rule: never the header's git pull);
# what it prints is the rest. Any other line: the harness's own fault (anchor-missing) and a marker that runs nothing.
fwline109() {
  local want pull; want="$(cmd109 FW_WORDING_CMD)"; pull=" && git pull origin $BRANCH109"
  if [ -n "$1" ] && [ "$1" = "$want" ] && [ "$(grep -oF -- "$pull" <<<"$1" | grep -c .)" = 1 ]; then printf '%s' "${1/"$pull"/}"
  else echo "fwline109:${1:0:40}" >> "$SB/anchor-missing"; printf 'false # <fwline109 refused>'; fi
}
last109() { cat "$R109/rc/last" 2>/dev/null || echo none; }
rc109() { cat "$R109/rc/run-$(last109).rc" 2>/dev/null || echo none; }
secs109() { local t="$(last109)"; echo $(( $(cat "$R109/rc/run-$t.t1" 2>/dev/null || echo 0) - $(cat "$R109/rc/run-$t.t0" 2>/dev/null || echo 0) )); }
stream109() { cat "$(cat "$R109/rc/run-${1:-$(last109)}.stream" 2>/dev/null)" 2>/dev/null; }   # stream109 [TAG] — the run's own stream, as the typist read it
unans109() { local f="$R109/rc/run-${1:-$(last109)}.unanswered"; [ -f "$f" ] || { echo unread; return 0; }; tr '\n' ',' < "$f" | sed 's/,$//; s/^$/none/'; }   # unans109 [TAG] — the answers a run did not reach: none, or ahead,hold,key<n>=…
fresh109() {   # the run folder as a new run finds it: the state files, the key files and the row digests kept; every log and sheet moved aside
  find "$OUT109" -mindepth 1 -maxdepth 1 -name '*.log' -exec mv -t "$R109/logs/" {} + 2>/dev/null
  find "$OUT109" -mindepth 1 -maxdepth 1 -name 'cash-*.txt' -exec mv -t "$R109/sheets/" {} + 2>/dev/null
  find "$OUT109" -mindepth 1 -maxdepth 1 ! -name "state-$V109.env*" ! -name 'rollback-state-*' ! -name 'ql-key-*' ! -name 'cih-rows-*' ! -name "lk-key-$V109" ! -name 'repair-093.lock' -exec rm -rf {} +; base_log; }
tidy109() {   # tidy109 CASE — a deploy's backup, state files and LK key moved into the case's own folder, so the next deploy is a first deploy again
  local d="$R109/case/$(tag106 "$1")"; mkdir -p "$d"
  find "$OUT109" -mindepth 1 -maxdepth 1 \( -name 'backup-*' -o -name "state-$V109.env*" -o -name 'rollback-state-*' -o -name "lk-key-$V109" -o -name 'cih-rows-*' \) -exec mv -t "$d/" {} + 2>/dev/null; :
}
went109() { echo "$(has "$1" "$(qtv109 inf109.goev)")$(has "$1" "$(qtv109 inf109.typedeploy)")"; }   # the run reached DEPLOY's question
tagged109() { echo "$(has "$1" "$(qtv109 tag109.prompt)")"; }                                          # the run reached the attestation's question
quiet109() {   # quiet109 — what the latest run changed: LIVE|backups added|state files added|samekey or keymoved|the data's digest
  local p; p="$(cat "$R109/rc/run-$(last109).pre" 2>/dev/null)"
  echo "$(live)|$(( $(backups109) - $(n103 "$(cut -d'|' -f1 <<<"$p")") ))|$(( $(states109) - $(n103 "$(cut -d'|' -f2 <<<"$p")") ))|$( [ -n "$p" ] && [ "$(keysum109)" = "$(cut -d'|' -f3 <<<"$p")" ] && echo samekey || echo keymoved)|$(data94)"
}
nogo109() {   # nogo109 LABEL EXPECTED-TEXT OUTPUT DATA-DIGEST LIVE — refused at stage A with that text, "Nothing was changed", exit 1, never a question; nothing changed
  check "$(has "$3" "$2")$(has "$3" "$(qtv109 inf109.nochg)")$(went109 "$3")$(tagged109 "$3")|$(rc109)|$(quiet109)" "yesyesnonono|1|$5|0|0|samekey|$4" "$1"
}
nogo109b() {   # nogo109b LABEL EXPECTED-TEXT OUTPUT — a B1 refusal (NS-B1, EVU-B1): the attestation answered, DEPLOY typed, then that text
               # with "Nothing was copied" and "Nothing further was done", exit 1; the baseline still serving, no file of the release on
               # disk, no copy time recorded; of backups only the one stage A made at GO (before the question), none after it
  check "$(has "$3" "$2")$(has "$3" "$(qtv109 inf109.nocopy)")$(has "$3" "$(qtv109 p4.further)")$(went109 "$3")$(tagged109 "$3")|$(rc109)|$(live)|$(installed109 "$B109F")|$(cut -d'|' -f2 <<<"$(quiet109)")|$(grep -c '^COPY_AT=' "$STATE109" 2>/dev/null)" \
        "yesyesyesyesyesyes|1|$B109|0|1|0" "$1"
}
checkgo109() { echo "$(has "$1" "  $V109$(qtv109 inf109.checkgo)")$(has "$1" "$(unq109 inf109.will)")$(went109 "$1")$(tagged109 "$1")$(fails "$1")|$(cut -d'|' -f2-4 <<<"$(quiet109)")|$(rc109)"; }   # GO: yesyesnonono0|0|0|samekey|0
unq109() { local t; t="$(qtv109 "$1")" || { printf '<unq109 %s unregistered>' "$1"; return 1; }; sed 's/\\"/"/g' <<<"$t"; }   # unq109 KEY — a registered text whose \" the script's echo prints as "
sget109() { sed -n "s/^$2=//p" "$1" 2>/dev/null | tail -1; }                   # sget109 FILE KEY — the last value a state file records for KEY (the last line wins)
# decided (F17, MAP-seed open question 5, read from the script's own text, never assumed): lk_rows_judge (I109:8847–8877)
# compares the whole _schema_checks set across the copy — the same set is ok ("every _schema_checks row unchanged"), the
# set plus exactly 093:6/6 is ok where MG-G1 read 093 absent, anything else is `bad` (a FAIL, never bad093). A 093 PARTIAL
# that writes NO _schema_checks row (rh109-seed p093trg) therefore leaves LK-CA2 ok — it counts neither as a FAIL nor as
# bad093 — and the run's verdict is MG-CA1's and MG-CA2's (bad093): PASSED — 093 NOT WHOLE, exit 0, keyed as MG093_WHY
# says. H12's stray table (stray093) makes the self-check count its name, so the row reads 6/6: LK-CA2 "but one added".
verd109() {   # verd109 OUTPUT — the run's verdict as read: PASSED, PASSED093 (PASSED — 093 NOT WHOLE), FAILED:<n>, NOTYET, or none
  local m n v="${V109//./\\.}"
  for m in "$MW_DEP109" "$MW_RB109" "$MW_AFTER109"; do grep -qxF -- "  $V109 ($m$(qtv109 inf109.passed)" <<<"$1" && { echo PASSED; return 0; }; done
  [ -z "$(p093n109 "$1")" ] || { echo PASSED093; return 0; }
  n="$(grep -oE "^  $v \(($MW_DEP109|$MW_RB109|$MW_AFTER109)\): [0-9]+$(qtv109 inf109.failedw)" <<<"$1" | head -1 | grep -oE "[0-9]+$(qtv109 inf109.failedw)\$" | grep -oE '^[0-9]+')"
  if [ -n "$n" ]; then echo "FAILED:$n"
  elif grep -qF -- "  $V109$(qtv109 inf109.notyet)" <<<"$1"; then echo NOTYET
  else echo none; fi
}
p093n109() {   # p093n109 OUTPUT — the count the NOT WHOLE verdict line names (PASSED — 093 NOT WHOLE, deploy or --after-only), or nothing
  python3 -I -c 'import sys
o, v, ms, a, b = sys.argv[1:6]
for m in ms.split(","):
    pre = "  %s (%s%s" % (v, m, a)
    for l in o.split("\n"):
        if l.startswith(pre) and l.endswith(b) and l[len(pre):len(l) - len(b)].isdigit():
            print(l[len(pre):len(l) - len(b)])
            sys.exit(0)' "$1" "$V109" "$MW_DEP109,$MW_AFTER109" "$(qtv109 v109.p093a)" "$(qtv109 v109.p093b)" 2>/dev/null
}
why109() {   # why109 OUTPUT — the keyed closing line's form (MAP-rehearse §3.5 1; the script's MG093_WHY): B, U, R, W, other or none —
             # read from the first line holding "DO NOT ROLL BACK FOR THIS — nothing reads 093; ": the NOT WHOLE closing line, NOT
             # YET's 093 line or FAILED's 093 clause, whichever the run printed
  local d w; d="$(qtv109 v109.dnrb)"; w="$(grep -F -- "${d#  }" <<<"$1" | head -1)"
  [ -n "$w" ] || { echo none; return 0; }
  if grep -qF -- "$(qtv109 mg9.whyb)" <<<"$w"; then echo B; elif grep -qF -- "$(qtv109 mg9.whyu)" <<<"$w"; then echo U
  elif grep -qF -- "$(qtv109 mg9.whyr)" <<<"$w"; then echo R
  elif grep -qF -- "$(sed -nE 's/^MG093_WHY="(.*)"$/\1/p' <<<"$(qtv109 mg9.whyw)")" <<<"$w"; then echo W; else echo other; fi
}
dfail109() { [ "$(n103 "$(fails "$1")")" -gt 0 ] && echo some || echo none; }
# dep109 [WORD] — a plain deploy under the clock, the attestation answered WORD (NOTAGGED by default) at its prompt and DEPLOY at
# its own (S1 when PASSED); DEP109 its output, DEPT109 its tag, DEPRC109 its exit status
dep109() { fresh109; DEP109="$(run109c --type "$(qtv109 tag109.prompt)=${1:-NOTAGGED}" --type "$(qtv109 inf109.typedeploy)=DEPLOY")"; DEPT109="$(last109)"; DEPRC109="$(rc109)"; }
aft109() {   # aft109 LABEL VERDICT [STEP=STATE…] — 5.18.109's --after-only under the clock (S108H's aft108, one release on): PASSED (exit 0,
             # no FAIL), PASSED093 (exit 0, no FAIL of FAIL's class — 093's are bad093's, counted apart — and the NOT WHOLE line), NOTYET
             # (exit 3, the NOT YET line, no PASSED), FAILED (exit 1, a FAIL); each pair as named, the rest OFF; Evolution not called.
             # The caller runs master106 first unless its case is "before any pass". AFT109 its output, AFTT109 its tag, AFTRC109 its
             # exit status; the closing line's form is the case's (why109)
  local lab="$1" want="$2" e0 f v got exp; shift 2; idle104; e0="$(evo_calls)"
  fresh109; AFT109="$(run109c --after-only)"; AFTT109="$(last109)"; AFTRC109="$(rc109)"
  f="$(fails "$AFT109")"; v="$(verd109 "$AFT109")"
  case "$want" in
    PASSED) got="$f|$v|$AFTRC109"; exp="0|PASSED|0" ;;
    PASSED093) got="$( [ "$(n103 "$f")" -gt 0 ] && echo some || echo none)|$v|$AFTRC109"; exp="some|PASSED093|0" ;;
    NOTYET) got="$v|$AFTRC109"; exp="NOTYET|3" ;;
    FAILED) got="$( [ "$(n103 "$f")" -gt 0 ] && echo some || echo none)|${v%%:*}|$AFTRC109"; exp="some|FAILED|1" ;;
    *) got="verdict:$want"; exp="PASSED|PASSED093|NOTYET|FAILED" ;;
  esac
  check "$got|$(q105 stcmp "$(onall109 "$AFT109")" "$(expect109 "$@")")|$(( $(evo_calls) - e0 ))" "$exp|same|0" \
    "$lab $V109's --after-only under the clock ($(kday104 "$(fnow104)")): $want (exit status $AFTRC109) — each pair as the step stands$( [ $# -gt 0 ] && echo " ($*)"), the rest OFF — Evolution not called"
}
rbcopy109() { grep -l '^RB_COPY_AT=[0-9]' "$OUT109"/rollback-state-*.env 2>/dev/null | wc -l | tr -d ' '; }
rbset109() { ls -1 "$OUT109"/rollback-state-*.env 2>/dev/null | wc -l | tr -d ' '; }
rbx109() {   # rbx109 LABEL — back to 5.18.108 after a deploy of 5.18.109: ROLLBACK typed at its prompt, under the clock (S108H's rbx108):
             # PASSED, exit 0, $B109 serving, every file 5.18.109 changes $BV109's again, every ladder key and every key of the
             # script's $X list as before it (dgr109 at both ends), its record written; rb_pre109 read before the question, LK-RB1
             # every key as before it, NO restore line (RD39); then qcheck106. RBX109_OUT, RBX109_T, RBX109_REC
  local o k0 k1 d0 d1 r0
  k0="$(dgr109)"; r0="$(ls -1 "$OUT109"/rollback-state-*.env 2>/dev/null)"
  fresh109; o="$(run109c --type "$(qtv109 inf109.typerb)=ROLLBACK" --rollback)"; RBX109_OUT="$o"; RBX109_T="$(last109)"
  RBX109_REC="$(ls -1 "$OUT109"/rollback-state-*.env 2>/dev/null | grep -vxF -f <(printf '%s\n' "$r0") | tail -1)"; RBX109_REC="${RBX109_REC:-none}"
  k1="$(dgr109)"; d0="${k0%%:*}"; d1="${k1%%:*}"
  check "$(fails "$o")$(has "$o" "  $V109 ($MW_RB109$(qtv109 inf109.passed)")|$(rc109)|$(live)|$(installed109 "$B109F")|$( [ "$d1" = "$d0" ] && echo kept)|${#d0}:${k0#*:}|${#d1}:${k1#*:}|$( [ "$RBX109_REC" != none ] && echo record)" \
        "0yes|0|$B109|0|kept|16:-:k|16:-:k|record" "$1 the rollback, ROLLBACK typed at its prompt, under the clock: PASSED (exit 0) — $B109 serving, every file $V109 changes $BV109's again, every ladder key and every key of the script's LK list as before it (one lk reading at each end, its digest 16 characters and no place unread; its control, an undecodable stand-in for kyc_config.json, read unread=k), its record written"
  check "$(has "$o" "$(qtv109 inf109.rbhdr)")|$(has "$o" "$(qtv109 inf109.okp)$(qtv109 inf109.lkrb1ok)")|$(grep -ciE 'qf-wording-restore|QF_RESTORE_CMD|INTERIM SENTENCE AFTER THE ROLLBACK' <<<"$o")" "yes|yes|0" \
    "$1' rb_pre109 read the ladder, the five switches and the tax texts before ROLLBACK; LK-RB1 every ladder key, in every place, as before it; no restore line (RD39)"
  qcheck106 "$1''"
}
rbno109() {   # rbno109 [ANSWER] [--env K=V] — a --rollback under the clock answered ANSWER (no by default) at its prompt: not confirmed, nothing changed;
              # RBNO109 its output; asserted by the caller with rbq109
  local a=no; [ "${1:-}" = "" ] || { case "$1" in --*) ;; *) a="$1"; shift ;; esac; }
  D94R_109="$(data94)"; RBC0_109="$(rbcopy109)"; RKS0_109="$(keysum109)"; RST0_109="$(sha256sum < "$STATE109" 2>/dev/null | cut -c1-16)"
  fresh109; RBNO109="$(run109c --type "$(qtv109 inf109.typerb)=$a" "$@" --rollback)"
}
rbq109() {   # rbq109 LABEL — the latest rbno109 not confirmed, nothing changed: $P109 serving, the data folder's digest as before, no record with a copy time
  check "$(has "$RBNO109" "$(qtv109 inf109.stopp)$(qtv109 inf109.notconfw)")$(has "$RBNO109" "$(qtv109 inf109.nochg)")|$(rc109)|$(live)|$(data94)|$(rbcopy109)|$(keysum109)|$(sha256sum < "$STATE109" 2>/dev/null | cut -c1-16)" \
        "yesyes|1|$P109|$D94R_109|$RBC0_109|$RKS0_109|$RST0_109" "$1 not confirmed: 'Nothing was changed', exit 1, $P109 serving, the data folder's digest as before, the LK key file and the deploy's state file unchanged, no new rollback record with a copy time"
}
# The held runs (S108H 1267–1288; MAP-seed §5 1271–1284): the script waits at a question while an ACTION runs — every key a
# registered text. hold109 starts the ACTION once KEY is in the run's stream (1 s later at ME-CA1's poll line) and lets the
# typist write the LAST answer only once the ACTION has ended; every earlier answer is typed at its own prompt. Like the
# typist, the watcher stops the moment the run ends: a run that ends before KEY leaves HOLDRC109 "ended" (the action never
# ran) and is no wait failure; only KEY not seen in 300 s while the run was alive is (wait104.fail, HOLDRC109 "noline"). So a hold at
# "Type DEPLOY" acts after the attestation's answer was typed (csb1run109, v1run109); rbhold109 holds at "Type ROLLBACK";
# pollrun109 at ME-CA1's poll line in --after-only.
hold109() {   # hold109 LABEL KEY [--type K=A]… [--ahead W] [--script S] [--opt OPTION] -- ACTION… — HOLDOUT109, HOLDRC109 (ACTION's), HOLDSAW109
  local lab="$1" key="$2" scr="$DEPLOY109" opt="" st hf op t pass=(); shift 2
  while :; do case "${1:-}" in --type) pass+=(--type "$2"); shift 2 ;; --ahead) pass+=(--ahead "$2"); shift 2 ;; --script) scr="$2"; shift 2 ;; --opt) opt="$2"; shift 2 ;; --) shift; break ;; *) break ;; esac; done
  t="$(tag106 "$lab")"; st="$R109/logs/stream-$t.txt"; hf="$R109/logs/hold-$t"; rm -f "$hf" "$R109/logs/act-$t.rc" "$R109/logs/saw-$t" "$R109/logs/done-$t"; : > "$st"
  ( i=0; while ! grep -qF -- "$key" "$st" 2>/dev/null && [ ! -e "$R109/logs/done-$t" ] && [ "$i" -lt 6000 ]; do sleep 0.05; i=$((i+1)); done
    if grep -qF -- "$key" "$st" 2>/dev/null; then : > "$R109/logs/saw-$t"; [ "$key" != "$(qtv109 inf109.mewait)" ] || sleep 1
      "$@" > "$R109/logs/act-$t.txt" 2>&1; echo "$?" > "$R109/logs/act-$t.rc"
    elif [ -e "$R109/logs/done-$t" ]; then echo ended > "$R109/logs/act-$t.rc"
    else echo "hold109:$lab:noline" >> "$R104/wait104.fail"; echo noline > "$R109/logs/act-$t.rc"; fi
    : > "$hf" ) & op=$!
  fresh109
  if [ -n "$opt" ]; then HOLDOUT109="$(R109_STREAM="$st" run109c ${pass[@]+"${pass[@]}"} --hold "$hf" --script "$scr" "$opt")"
  else HOLDOUT109="$(R109_STREAM="$st" run109c ${pass[@]+"${pass[@]}"} --hold "$hf" --script "$scr")"; fi
  : > "$R109/logs/done-$t"; wait "$op" 2>/dev/null
  HOLDRC109="$(cat "$R109/logs/act-$t.rc" 2>/dev/null)"; HOLDSAW109="$( [ -e "$R109/logs/saw-$t" ] && echo yes || echo no)"
}
csb1run109() { local lab="$1" scr="$2"; shift 2; [ "${1:-}" = -- ] && shift   # csb1run109 LABEL SCRIPT -- ACTION… — NOTAGGED at its prompt, the hold at Type DEPLOY
  hold109 "$lab" "$(qtv109 inf109.typedeploy)" --type "$(qtv109 tag109.prompt)=NOTAGGED" --type "$(qtv109 inf109.typedeploy)=DEPLOY" --script "$scr" -- "$@"; }
rbhold109() { local lab="$1" ans="$2"; shift 2; [ "${1:-}" = -- ] && shift   # rbhold109 LABEL ANSWER -- ACTION…
  hold109 "$lab" "$(qtv109 inf109.typerb)" --type "$(qtv109 inf109.typerb)=$ans" --opt --rollback -- "$@"; }
pollrun109() { local lab="$1" scr="$2"; shift 2; [ "${1:-}" = -- ] && shift   # pollrun109 LABEL SCRIPT -- ACTION…
  hold109 "$lab" "$(qtv109 inf109.mewait)" --script "$scr" --opt --after-only -- "$@"; }
v1run109() {   # v1run109 LABEL [SCRIPT] [--redeploy] [--also ACTION-WORD] — .redirect109 armed at the DEPLOY hold (after the attestation),
               # then V1 FAIL, ROLLING BACK, RB109's LK-RB1 against the deploy's LK-B1, the stop naming $B109, exit 1, H9′ spent, $B109
               # serving, NO restore line (RD39); then qcheck106. The cases' own forms (N17b with .noboot109, N17c with .rbfail109) arm
               # beside it through --also. V1RD109 its output, V1RDT109 its tag
  local lab="$1" scr="" opt="" act=(arm109); shift
  while [ $# -gt 0 ]; do case "$1" in --redeploy) opt=--redeploy ;; --also) act=(arm109also "$2"); shift ;; *) scr="$1" ;; esac; shift; done
  local tp=(--type "$(qtv109 tag109.prompt)=NOTAGGED" --type "$(qtv109 inf109.typedeploy)=DEPLOY")
  if [ -n "$scr" ]; then R109_MUTANT_OUT=1 hold109 "$lab" "$(qtv109 inf109.typedeploy)" "${tp[@]}" --script "$scr" ${opt:+--opt "$opt"} -- "${act[@]}"
  else hold109 "$lab" "$(qtv109 inf109.typedeploy)" "${tp[@]}" ${opt:+--opt "$opt"} -- "${act[@]}"; fi
  V1RD109="$HOLDOUT109"; V1RDT109="$(last109)"
  check "$HOLDSAW109|$HOLDRC109|$(has "$V1RD109" "$(qtv109 inf109.failp)$(qtv109 inf109.v1fail)")|$(has "$V1RD109" "$(qtv109 inf109.rollhd)$BV109$(qtv109 inf109.rolltail)")|$(has "$V1RD109" "$(qtv109 inf109.okp)$(qtv109 inf109.lkrb1ok)$(qtv109 inf109.lkrb1v1)")|$(has "$V1RD109" "$(qtv109 inf109.stopp)$(qtv109 inf109.v1stop)$B109$(qtv109 inf109.v1stop2)$BV109")|$(rc109)|$(live)|$(grep -ciE 'qf-wording-restore|QF_RESTORE_CMD' <<<"$V1RD109")" \
        "yes|0|yes|yes|yes|yes|1|$B109|0" \
    "$lab V1 through H9′ (armed at the DEPLOY hold, after NOTAGGED): the sign-in page fails V1 after the copy — V1 FAIL, ROLLING BACK with every switch kept (K, Q and W.1 as found, $BV109's own; Part QF, E, V and U read off stage A to the copy), LK-RB1 against the deploy's LK-B1, the stop naming $B109; exit 1, $B109 serving; no restore line (RD39)"
  qcheck106 "$lab q"   # V1's automatic rollback copied (RB_COPY_AT): the --check A14 asks for before any later deploy-mode run
}
arm109also() { arm109; case "${1:-}" in noboot) nb109 on ;; rbfail) armrb109 ;; *) echo "arm109also:${1:-}" >> "$SB/anchor-missing" ;; esac; }
# A13's and R18's lines (S108H 1289–1316, carried): kept by run, a case may keep them again under its own name. FOR READING ONLY.
a13keep109() {
  local f l n v w
  l="$(grep -F -A3 -- "$(qtv109 inf109.a13line)" <<<"$2" | head -4)"
  [ -n "$l" ] || { echo none; return 0; }
  n="$(grep -c . <<<"$l")"
  if grep -qF -- "$(qtv109 inf109.okp)$(qtv109 inf109.a13ok)" <<<"$2"; then v=ok; elif grep -qF -- "$(qtv109 inf109.a13no)" <<<"$2"; then v=nogo; else v=none; fi
  if grep -qF -- "$(qtv109 inf109.locksdrop)" <<<"$l"; then w=dropped; elif [ "$n" != 4 ]; then w=partial; elif [ "$v" = ok ]; then w=held; else w=stopped; fi
  f="$R109/a13/$(tag106 "$1")"
  { printf '%s\n' "$l"; echo "verdict=$v"; [ "$v" != nogo ] || grep -F -- "$(qtv109 inf109.a13no)" <<<"$2" | head -1 | cut -c1-400; echo "reading=$w"; } > "$f"
  echo "$w"
}
r18keep109() {
  local f l w
  l="$(grep -F -e "$(qtv109 inf109.okp)$(qtv109 inf109.r18sp)" -e "$(qtv109 inf109.failp)$(qtv109 inf109.r18sp)" -e "$(qtv109 inf109.notep)$(qtv109 inf109.r18sp)" <<<"$2")"
  [ -n "$l" ] || { echo none; return 0; }
  if grep -qF -- "$(qtv109 inf109.locksdrop)" <<<"$l"; then w=dropped
  elif grep -qF -- "$(qtv109 inf109.failp)$(qtv109 inf109.r18sp)" <<<"$l"; then w=bad
  elif grep -qF -- "$(qtv109 inf109.okp)$(qtv109 inf109.r18ok)" <<<"$l"; then w=held
  else w=none; fi
  f="$R109/r18/$(tag106 "$1")"; { printf '%s\n' "$l" | cut -c1-400; echo "reading=$w"; } > "$f"
  echo "$w"
}
a13sum109() { grep -lx 'reading=dropped' "$R109/a13"/* 2>/dev/null | grep -c . | tr -d ' '; }
r18sum109() { grep -lx 'reading=dropped' "$R109/r18"/* 2>/dev/null | grep -c . | tr -d ' '; }
# dredeploy109 LABEL — a --redeploy after a rollback, NOTAGGED and DEPLOY typed at their prompts, under the clock (S1′): PASSED, $P109
# serving, every file as the pin has it, REDEPLOY 1; MG-G1 093 present and whole (a redeploy after a rollback), MG-CA1 whole,
# NS-G1 and EVU-G1 ok, NS-B1 ok after DEPLOY, R7 the ledger's last row the same, LK-CA2 exact. DRD109, DRDT109
dredeploy109() {
  fresh109; DRD109="$(run109c --type "$(qtv109 tag109.prompt)=NOTAGGED" --type "$(qtv109 inf109.typedeploy)=DEPLOY" --redeploy)"; DRDT109="$(last109)"
  check "$(verd109 "$DRD109")|$(rc109)|$(went109 "$DRD109")|$(live)|$(installed109 "$P109F")|$(sget109 "$STATE109" REDEPLOY)|$(sget109 "$STATE109" FW_TAG | cut -d@ -f1)" \
        "PASSED|0|yesyes|$P109|0|1|NOTAGGED" "$1 the --redeploy, NOTAGGED and DEPLOY typed at their prompts, under the clock: PASSED, $P109 serving, every file installed as the pin has it, its state file's REDEPLOY 1 and FW_TAG NOTAGGED"
  check "$(has "$DRD109" "$(qtv109 inf109.okp)$(qtr109 inf109.mg1pre '${MIG109_LAST_MD5:0:16}' "${PIN093MD5_109:0:16}" '${MIG109_SC##*:}' "$SC093_109")")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.nsg1)$(qtv109 inf109.nsok)")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.evug1) $(qtv109 inf109.evuok)")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.nsb1)$(qtv109 inf109.nsok)$(qtv109 inf109.nsb1tail)")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.r7id)$(qtv109 inf109.dbthe)$(qtv109 inf109.r7when)$(sed -E 's/\$\(.*$//' <<<"$(qtv109 inf109.dbjcolon)")$(qtv109 inf109.dbjsame)")|$(has "$DRD109" "$(qtv109 inf109.okp)$(qtv109 inf109.lkca2)$(qtv109 inf109.scunch)$(qtv109 inf109.acrosscopy)")" \
        "yes|yes|yes|yes|yes|yes" \
    "$1' MG-G1 093 present and whole (a redeploy after a rollback); NS-G1 and EVU-G1 off in all four places; NS-B1 the same after DEPLOY; R7 the ledger's last row the same; LK-CA2 every _schema_checks row unchanged"
}

# ── 109-infra e — what the chain leaves behind, before 109 touches a stand-in (S108H 1349–1368): LEFT109 is LEFT108's reading
# and 109's own triggers beside it, so it holds every one LEFT108 does; no weakened copy in the clone by name; 108's three
# docker and touch counters read at infra 0 (none fires under 109). ──
LEFT109() {   # LEFT109 — the chain's, 107's, 108's and this release's triggers still armed, comma-joined, or none
  local f out="" l8
  l8="$(LEFT108)"; [ "$l8" = none ] || out=",$l8"
  for f in "$SB/web/.redirect109" "$SB/web/.noboot109" "$SB/.rbfail109" "$SB/.rbfail109.seen" "$SB/.dhfail109" "$SB/.sc109touch" \
           "$SB/.plant093touch109" "$SB/.part093touch109" "$SB/.part093keep109" "$SB/.o093touch" "$SB/.noowner109"; do
    [ -e "$f" ] && out="$out,${f#$SB/}"
  done
  [ -n "${DHB109:-}" ] && [ -e "$DHB109/.rh109-dhfail-blocker" ] && out="$out,dhfail109-blocker"
  # the plants in the live book a case must take away itself: H12's stray table (stray093) and F17c's trigger (p093trg)
  if [ -n "${DATA:-}" ] && [ -f "$DATA/plugin.sqlite3" ]; then
    l8="$(python3 -I -c 'import sqlite3, sys
c = sqlite3.connect("file:%s?mode=ro" % sys.argv[1], uri=True, timeout=15); c.execute("PRAGMA query_only = ON")
t = c.execute("SELECT count(*) FROM sqlite_master WHERE type = '"'"'table'"'"' AND name = '"'"'idx_wph_conv'"'"'").fetchone()[0]
g = c.execute("SELECT count(*) FROM sqlite_master WHERE type = '"'"'trigger'"'"' AND name = '"'"'rh109_p093'"'"'").fetchone()[0]
print(",".join((["idx_wph_conv-table"] if t else []) + (["rh109_p093"] if g else [])))' "$DATA/plugin.sqlite3" 2>/dev/null || echo book-unread)"
    [ -z "$l8" ] || out="$out,$l8"
  fi
  echo "${out#,}" | sed 's/^$/none/'
}
WN0_109="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"
cp "$DEPLOY108" "$REPO/scripts/.zz109ctl.sh"; WN1_109="$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)"; rm -f "$REPO/scripts/.zz109ctl.sh"
check "$(LEFT109)|$WN0_109:$(( WN1_109 - WN0_109 )):$(find "$REPO/scripts" -maxdepth 1 -name '.*.sh' ! -name '.qpin.sh' 2>/dev/null | grep -c .)|$(wleft108)|$( [ -f "$SB/rbfail108.fired" ] && [ -f "$SB/dhfail108.fired" ] && [ -f "$SB/sc108touch.fired" ] && echo counters)" "none|0:1:0|none|counters" \
  "109-infra e nothing the chain armed is left armed: no trigger of the chain's, 107's or 108's; no weakened copy in the clone by name (every scripts/.NAME.sh but the quarantine's .qpin.sh, its control a copy planted and counted, then removed; 108's own reading, wleft108, the same); 108's three hook counters read for 109-10"

# ── 109-infra f — the stand-in web server still on the rehearsal's clock (S108H 1370–1378, carried): one server, opcache off,
# the clock's preload and file in its environment, its PHP time and SQLite time within 2 s of the clock. A restored shell's
# server (devres109) is re-spawned with its own environment, so the same reading holds there. The clock's lead: from
# scratch, at least an hour ahead of the wall clock (S108H's reading); in a resumed step (devres109 exports RH109_CLK0, the
# snapshot's own reading), at or past that reading — the resume puts the clock there plus 60 s whatever the wall clock reads,
# so a step made after the wall clock overtook the chain's reads the same (MAP-rehearse §7.1 item 4; round 1 finding 19). ──
WSP109="$(pgrep -f -- "-S 127.0.0.1:$WPORT -t $SB/web" 2>/dev/null)"; WSN109="$(grep -c . <<<"$WSP109")"; WSP109="$(head -n1 <<<"$WSP109")"
C1_109="$(cpr107)"; F1_109="$(fnow104)"; W1_109="$(date -u +%s)"
check "$WSN109|$(tr '\0' '\n' < "/proc/${WSP109:-0}/cmdline" 2>/dev/null | grep -cxF 'opcache.enable=0')|$(tr '\0' '\n' < "/proc/${WSP109:-0}/environ" 2>/dev/null | grep -cxF "LD_PRELOAD=$CLKPRE104")|$(tr '\0' '\n' < "/proc/${WSP109:-0}/environ" 2>/dev/null | grep -cxF "RH104_CLOCK_FILE=$CLKF104")|$(nr106 "${C1_109%% *}" "$F1_109")|$(nr106 "${C1_109##* }" "$F1_109")|$(if [ -n "${RH109_CLK0:-}" ]; then [ "$F1_109" -ge "$RH109_CLK0" ] 2>/dev/null && echo ahead; else [ $(( F1_109 - W1_109 )) -ge 3600 ] && echo ahead; fi)|$(pubget page=rh107b_probe)|$(standin_page customer_login)" \
      "1|1|1|1|near|near|ahead|rh107-boot-hooks-ready|200" \
  "109-infra f the stand-in web server carried on the rehearsal's clock: one server, opcache off, the clock's preload and file in its environment; its PHP time and SQLite time within 2 s of the clock, $( [ -n "${RH109_CLK0:-}" ] && echo "$(( F1_109 - RH109_CLK0 )) s past the snapshot's own reading (a resumed step), $(( (F1_109 - W1_109) / 86400 )) day(s) from the wall clock" || echo "$(( (F1_109 - W1_109) / 86400 )) day(s) ahead of the wall clock"); the sign-in page answers 200"

# ── 109-infra g — W.8 carried (S108H 1380–1383). ──
check "$(grep -cF -- "--clear-groups -- env PATH=$W8P107); fi" "$SB/bin/docker")|$(grep -cF -- "--clear-groups --); fi" "$SB/bin/docker")|$(env PATH="$SB/bin:$PATH" bash "$SB/bin/docker" exec -u 1000:1000 ucrm printenv PATH 2>/dev/null)" \
      "1|0|$W8P107" "109-infra g W.8 carried: the stand-in docker's -u line in its fixed form once, the old form nowhere, and -u runs with the container's PATH"
