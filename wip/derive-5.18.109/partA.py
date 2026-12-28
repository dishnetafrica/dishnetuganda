# Part A — identity (root docs/81 §R.6.3 RD1–RD4, §R.6.5 RVC-14): the pin (one commit on 3767406, 5.18.109,
# release/5.18.109), the baseline (3767406, 5.18.108, live since the copy of 18 Dec 19:33:49 UTC), the run's folder
# (/root/dnb-5.18.109: OUT and every literal path that means it), the three sha256 lists and the delta's counts, the chain
# of earlier state files shifted by one and gaining a twelfth entry (RD3: PREV_STATE moves by itself; PREV2 = 5.18.107
# … PREV11 = 5.18.98, and PREV12 = 5.18.97 added so that 5.18.97's STRAY_Q_FAILED record stays in reach — the rule
# 5.18.106 through 5.18.108 followed), A14's loop, its three messages and its ok line, its comments and the header's
# state-file paths following, COPY_MARK kept on workers/AiReplyWorker.php (RD2: in 5.18.109's delta, changed, and at
# 3767406), QC-RB1's words and control with MigrationRunner's migrations glob revived (RD4), what reaches the added
# top-level test (glob_reach: tests/run.sh's glob, and no other wildcard), and the constants' comments that name a
# release. Carried from wip/derive-5.18.108/partA.py and re-pointed (wip/derive-5.18.109/MAP.md, partA).
# 5.18.108's edits are not re-run (§R.6.1): every anchor below is 5.18.108's own text. Every list, count and sha256 is
# read off Git (3767406 → the pin) and off the source's own lists, never typed; the numbers below are cut 2's (d351a5b,
# §R.5, §R.6.6), asserted equal to what Git gives at the pin, never written from them — a difference is refused, never
# adjusted:
#   PREV_KEPT_SHA256S    (5.18.108's kept ∪ its pinned) − 5.18.109's delta, at 3767406's sha, asserted identical at the
#                        pin: 483 — 5.18.108's 492 kept less the 23 that 5.18.109 changes, its 52 pinned less the 38
#   PREV_CHANGED_SHA256S exactly 5.18.109's 86 changed files, at 3767406's sha (Q-G1 reads them as live 5.18.108; RB puts
#                        them back): 23 of 5.18.108's kept, 38 of its delta, 25 in neither
#   PIN_SHA256S          5.18.109's 105 at the pin (cut 2): 86 changed, 19 added (three lib classes, migration 093 and 15 tests —
#                        asserted)
# The source's own lists are asserted first — 492, 52 and 41, each file at the sha Git gives it (771a3c1's for the kept
# and the changed, 3767406's for the pinned), its EXPECTED_ADDED and EXPECTED_CHANGED Git's 771a3c1 → 3767406 delta — so
# a different source is refused.
# The ctx keys this part hands on name the source's baseline and lists by role, not by release ("base_src", "n_src"):
# 5.18.108's "base106" and "n107" are not set, so a part still reading them fails loudly instead of reading 771a3c1 under
# an old name.
# The copy window (root docs/81 §R.6.6; the review of cut 2: CRIT-1, TEXT-TRUTH-07), closed rather than accepted:
# cw_place puts the lib classes 5.18.109 adds in place before deploy-hybrid.sh, each by its pinned sha256, and V4's
# comment names the window. Every fact either text states is read off Git here (CW_TOP, CW_ROUTER,
# CW_DH); partZ's Z36 judges the result through ctx["cw"].
import fnmatch, os, posixpath, re, subprocess, textwrap
from d109lib import sha_at, delta, git

N_KEPT_108, N_PIN_108, N_CHANGED_108 = 492, 52, 41      # 5.18.108's own lists, as its derivation left them (asserted)
N_ADDED_108_SRC = 11                                    # 5.18.108's own added files (three lib classes, 8 tests)
N_FROM_KEPT, N_FROM_PIN, N_NEITHER, N_KEPT_109 = 23, 38, 25, 483  # the 86 changed are 23 kept, 38 delta, 25 neither (cut 2: cut 1's 19, 38, 15 and 487; F-AC1 adds 4 kept and 10 in neither)
N_ADDED_109, N_CHANGED_109 = 19, 86                     # the delta at the pin (cut 2, 28 Dec: cut 1's 17 and 72, and F-AC1's 2 and 14)
N_RT_CHANGED, N_RT_ADDED = 36, 4                        # 40 of the 105 are runtime files (SAFETY.md and manifest.json aside); cut 2: F-AC1's 9 changed (CustomerDataTools, UcrmCustomerDataGateway, WaAutoReplyService, api_whatsapp, wa_inbox, pwa/support.html, collect_payment, api_crm_sync, ShadowCompare) and BalanceSign
VERSIONS = ("5.18.107", "5.18.108", "5.18.109")         # the source's baseline, the source, the pin (asserted)
SRC_BASE_FULL = "771a3c12fd92cf195ed51b480becd8e21b9939ed"   # 5.18.107's release commit: the source's own baseline (RD1)
# the three lib classes and the migration 5.18.109 adds (RD5); every other added file is a test, and nothing under
# migrations/ is changed (089–092 carried, unchanged since 771a3c1)
LIB_ADDED = ["lib/BalanceSign.php", "lib/CustomerStanding.php", "lib/ExistingCustomer.php"]   # cut 2: F-AC1's BalanceSign
# the copy window (root docs/81 §R.6.6; the review of cut 2, CRIT-1, TEXT-TRUTH-07): the runtime files 5.18.109
# changes that load lib/BalanceSign.php unconditionally at their top (asserted below to be exactly these four), and the
# API router that requires the first of them after its sign-in guard
CW_TOP = ["includes/api/api_whatsapp.php", "lib/CustomerDataTools.php", "lib/ShadowCompare.php", "lib/WaAutoReplyService.php"]
CW_ROUTER = ("includes/api_handlers.php", "    // AUTH GUARD — Bearer token or browser session required below",
             "    require __DIR__ . '/api/api_whatsapp.php';")
CW_WORDS = {3: "three", 4: "four"}
# cw_place as the script carries it (@N@: the count of the lib classes, from Git); its lines are partZ's Z36 marks
CW_FN = r'''cw_place() {   # the copy window: stage B, after the pin's checkout, right before deploy-hybrid.sh
  local rel want why="" srcs="" n=0 own placed="" back=""
  for rel in $EXPECTED_ADDED; do
    case "$rel" in lib/*.php) ;; *) continue ;; esac
    n=$((n + 1)); srcs="$srcs ./$rel"
    want="$(printf '%s\n' "$PIN_SHA256S" | awk -v f="$rel" '$2 == f { print $1 }')"
    { [ -n "$want" ] && [ "$(sha256sum "$REPO/$PLUGIN/$rel" 2>/dev/null | cut -c1-64)" = "$want" ]; } || why="$why $rel"
  done
  [ "$n" = "@N@" ] || why=" (EXPECTED_ADDED names $n lib classes, not @N@)$why"
  [ -z "$why" ] || why="in the checkout, not the pin's by sha256:$why — none was placed"
  if [ -z "$why" ]; then
    own="$(stat -c '%u:%g' "$DEST" 2>/dev/null || true)"; placed=1
    if tar -C "$REPO/$PLUGIN" -cf - $srcs | tar -C "$DEST" --no-overwrite-dir -xf -; then
      for rel in $srcs; do
        rel="${rel#./}"; [ -z "$own" ] || chown "$own" "$DEST/$rel" 2>/dev/null || true
        want="$(printf '%s\n' "$PIN_SHA256S" | awk -v f="$rel" '$2 == f { print $1 }')"
        [ "$(sha256sum "$DEST/$rel" 2>/dev/null | cut -c1-64)" = "$want" ] || why="$why $rel"
      done
      [ -z "$why" ] || why="placed, but not the pin's by sha256 as installed:$why"
    else why="the tar that places them did not complete"; fi
  fi
  if [ -z "$why" ]; then ok "the $n lib classes $EXPECTED_VERSION adds are in place before the copy, each the pin's by its sha256 in the checkout and as installed: no file the copy brings can require a class that has not landed (the copy window, root docs/81 §R.6.6)"; return 0; fi
  if [ -n "$DEPLOY_REF" ]; then
    if git -C "$REPO" checkout -q "$DEPLOY_REF"; then back="; the checkout is back on $DEPLOY_REF"
    else back="; the checkout could not be returned to $DEPLOY_REF — run: cd $REPO && git checkout $DEPLOY_REF"; fi
  fi
  stop "NO-GO: the lib classes $EXPECTED_VERSION adds could not be put in place before the copy ($why). deploy-hybrid.sh did not run: the container still serves $BASELINE_COMMIT ($BASELINE_VERSION), and no other file was copied$( [ -n "$placed" ] && echo "; what was placed of the classes stays on disk, named by no file $BASELINE_COMMIT tracks (QC-RB1), so it changes nothing that runs, and the next deploy's copy replaces it — that run's BR1 counts it among the files $EXPECTED_VERSION adds already on disk, as it counts what a rollback leaves")$back"
}
'''
CW_CO = ('    git -C "$REPO" checkout -q "$EXPECTED_PLUGIN_COMMIT" || stop "git checkout $EXPECTED_PLUGIN_COMMIT failed — nothing '
         'was deployed"\n  fi\n')
CW_COPY = "  bash \"$REPO/scripts/deploy-hybrid.sh\" 2>&1 | sed 's/^/     /'; RC=${PIPESTATUS[0]}\n"
CW_CALL = ("  cw_place   # the copy window, closed (root docs/81 §R.6.6): the lib classes 5.18.109 adds first, each by its "
           "pinned sha256; a failure stops here")
CW_MARK_PREFIXES = ("  for rel in $EXPECTED_ADDED; do", '    case "$rel" in lib/*.php)', '    want="$(printf',
                    '    { [ -n "$want" ] && [ "$(sha256sum "$REPO/$PLUGIN/$rel"',
                    '    if tar -C "$REPO/$PLUGIN" -cf - $srcs | tar -C "$DEST" --no-overwrite-dir -xf -; then',
                    '        [ "$(sha256sum "$DEST/$rel"', '  if [ -z "$why" ]; then ok "', '  stop "NO-GO: ')
CW_V4_OLD = ("# does — never by more of its text. No fatal is known in 5.18.95 or in 5.18.96, so none is expected from a run "
             "that\n# began before the copy either: any fatal fails, after a rollback too.\n")
CW_V4_BAD = '  else bad "V4 ${V4_N_NEW} fatal line(s) of $PLUGIN since $V4_SINCE (time, file:line):'
# deploy-hybrid.sh at the pin, the checkout it runs from: its source, its destination, the owner it keeps, its one tar
# and its chown, each once and in this order. cw_place's tar, destination and owner are these (asserted below)
CW_DH = ("scripts/deploy-hybrid.sh", ('SRC="$REPO/$PLUGIN"', 'DEST="$MOUNT/ucrm/data/plugins/$PLUGIN"',
         "OWNER=\"$(stat -c '%u:%g' \"$DEST\")\"",
         'tar -C "$SRC" --exclude=./data --exclude=./.git -cf - . \\\n  | tar -C "$DEST" --no-overwrite-dir -xf -\n',
         'chown -R "$OWNER" "$DEST" 2>/dev/null'))
# the stage-A gate that lets a deploy go on only over live 3767406: cw_place's stop says the container still serves it
BR1_CW = (
    ('left by an earlier $EXPECTED_VERSION and its rollback (deploy-hybrid.sh never deletes) — the copy replaces them")"',
     'left by an earlier $EXPECTED_VERSION and its rollback (deploy-hybrid.sh never deletes), or placed by a deploy of it '
     'that the copy window stopped (cw_place) — the copy replaces them")"'),
    ('although --redeploy was not asked for: an earlier $EXPECTED_VERSION was deployed here and rolled back. This run is a '
     'deploy after that rollback all the same: the copy replaces those files; that rollback wrote no setting, and a switch '
     'turned off before it by your own command',
     'although --redeploy was not asked for: an earlier $EXPECTED_VERSION was deployed here and rolled back, or a deploy of '
     'it was stopped at the copy window (cw_place) after placing some or all of its lib classes. This run is a deploy after '
     'that all the same: the copy replaces those files; a rollback writes no setting, and a switch turned off before one by '
     'your own command'),
    # the note's last clause (the review of round 5, E): --redeploy changes no check, but more than the run's name, its
    # log's and a --check's command — with_flags puts it in every command a refusal prints, and it leaves this note out
    ("comes back on only by yours (root docs/77 §QF.15.3 QD14) — --redeploy changes only the run's name, its log's and the "
     "deploy command a --check prints",
     "comes back on only by yours (root docs/77 §QF.15.3 QD14) — --redeploy changes no check: it changes the run's name, "
     "its log's and the commands the run prints (a --check's deploy command and a refusal's), records itself in the state "
     "file, and leaves this note out"),
)
CW_GATE = '    elif [ "$LIVE_BEFORE" != "$BASELINE_COMMIT" ]; then\n      stop "NO-GO: the container serves '
MIG_ADDED = "migrations/093_price_hi_lead_ask.sql"
# 5.18.108's three, for the kept prose: the two 5.18.109 does not change stay held by their sha256
LIB_108 = ["lib/FeeProducts.php", "lib/PaymentClaim.php", "lib/QuoteYes.php"]
# 5.18.107's nine: 5.18.108 changed two (ConnectionQuote, QuoteInPlay), 5.18.109 changes exactly ConnectionQuote
LIB_107 = ["lib/BurstMerge.php", "lib/ConnectionQuote.php", "lib/NoAiAlert.php", "lib/NoAiGuard.php", "lib/NoAiList.php",
           "lib/QuoteInPlay.php", "lib/QuotedAlert.php", "lib/QuotedFloor.php", "lib/TopicRule.php"]
COPY_MARK = "workers/AiReplyWorker.php"                 # QD1, kept (RD2): in 5.18.109's delta too, changed, at 3767406
# QC-RB1's words are the basenames of the files 5.18.109 adds (N_ADDED_109 of them), read off Git; none names a 3767406
# file and none is part of another, so none is qualified
QC_CONTROL = "tests/fixtures/r109_revert.php"
# cut 2, F-AC1: the one added test outside quote_followup/ and fixtures/, reached at 3767406 only by tests/run.sh's own glob
# (asserted from Git below: glob_reach finds no other wildcard that can match it) — a test run, never the server's own
# jobs, and never by name (the sweep: no 3767406 file names it)
TOP_TESTS_ADDED = ["tests/test_balance_sign.php"]
RUN_SH_GLOB = ("tests/run.sh", "for t in test_*.php; do")
# glob_reach's planted controls (review DERIVATION-6): (texts, the files it must name for TOP_TESTS_ADDED[0]) — a folder
# in a variable with a pattern naming test files; the same line as a comment; a pattern beside its own __DIR__; a
# shell glob after the script's cd up to the plugin; the same glob after a cd that stays in another folder; a
# pattern naming no test file beside dirname(__DIR__) and dirname(__DIR__, 2), which only the folder's resolution finds
GLOB_REACH_CONTROLS = [
    ({"cron/a.php": "<?php\nforeach (glob($root . '/tests/test_*.php') ?: [] as $f) require $f;\n"}, ["cron/a.php"]),
    ({"cron/a.php": "<?php\n// foreach (glob($root . '/tests/test_*.php') ?: [] as $f) require $f;\n"}, []),
    ({"tests/a.php": "<?php\nforeach (glob(__DIR__ . '/*.php') ?: [] as $f) require $f;\n"}, ["tests/a.php"]),
    ({"tools/a.sh": 'cd "$(dirname "$0")/.."\nfor t in tests/test_*.php; do php "$t"; done\n'}, ["tools/a.sh"]),
    ({"sub/tests/a.sh": 'cd "$(dirname "$0")/.."\nfor t in tests/test_*.php; do php "$t"; done\n'}, []),
    ({"tests/sub/a.php": "<?php\nforeach (glob(dirname(__DIR__) . '/*.php') ?: [] as $f) require $f;\n"}, ["tests/sub/a.php"]),
    ({"tests/sub/b/a.php": "<?php\nforeach (glob(dirname(__DIR__, 2) . '/*.php') ?: [] as $f) require $f;\n"},
     ["tests/sub/b/a.php"]),
]
# the loaders at 3767406 that reach the added files by glob, never by name: the quote_followup runner (tests only), and
# — revived from 5.18.107 (RD4, RVC-14) — MigrationRunner's migrations glob, which reaches 093
QC_TEST_GLOBS = {
    "tests/test_quote_followup.php": [
        "foreach (glob(__DIR__ . '/quote_followup/*.php') ?: [] as $f) {",
        "    if (preg_match('/^[A-Z]{1,2}_[a-z0-9_]+\\.php$/', basename($f))) require $f;",
        "    foreach (glob(__DIR__ . '/quote_followup/mutants_*.php') ?: [] as $f) {",
        "        if (preg_match('/^mutants_[A-Z]{1,2}\\.php$/', basename($f))) require $f;"],
}
QC_MIG_GLOB = ("lib/MigrationRunner.php", "        $files = glob($this->migrationsDir . '/*.sql');")
# what stays held by sha256 in the new kept list (each at 3767406's sha, identical at the pin): exactly 5.18.108's HELD
# less HELD_LEAVES, its files that 5.18.109 changes (RD4, §R.6.5 RVC-14: RD4's four, and since cut 2
# includes/api/api_whatsapp.php — HELD_LEAVES, below)
HELD = ["cron/master.php", "lib/MigrationRunner.php", "lib/SqliteStore.php", "lib/SalesFollowupChecks.php",
        "migrations/089_quote_followups.sql", "migrations/090_wa_voice.sql", "migrations/091_wa_offers.sql",
        "migrations/092_wa_no_ai.sql",
        "lib/QuoteDailyList.php", "tools/sales_followup_report.php", "lib/QuoteSendEvidence.php", "lib/PhoneNumber.php",
        "lib/TenantProfile.php", "lib/PluginConfig.php", "lib/ConfigVault.php", "lib/ContactOptOut.php",
        "lib/CashbookService.php", "tests/test_quote_followup.php", "lib/PluginLog.php", "cron/followup_close.php",
        "lib/FollowUpService.php", "cron/event_processor.php", "lib/NotificationService.php", "evo_webhook.php",
        "cron/wa_watchdog.php", "lib/SalesFollowupLadder.php", "public.php", "tabs/engage/wa_ai_setup.php",
        "includes/navigation.php", "lib/EvolutionApiService.php",
        "lib/QuoteAgentCopy.php", "lib/QuotationService.php", "lib/CustomerEmailDispatcher.php", "lib/BurstMerge.php",
        "cron/followup_send.php"]
# beside HELD, not in it (RVC-14 keeps HELD 5.18.108's list): the files later parts' carried statements rely on being
# unchanged — webhook.php (RD17's AC-CA2 compares identical files again; RD18's LM: it rejoins the kept list),
# lib/QuoteInPlay.php and 5.18.108's two lib classes 5.18.109 keeps (the kept prose names them): each asserted in the new
# kept list and outside the delta
KEPT_ALSO = ["webhook.php", "lib/QuoteInPlay.php", "lib/PaymentClaim.php", "lib/QuoteYes.php"]
# the four that leave HELD (RD4): each must be in the delta — the reason they leave; and, since cut 2, a fifth: F-AC1
# changes includes/api/api_whatsapp.php (it loads lib/BalanceSign.php and wa_crm_client_info and wa_customer_360 carry a
# state). The carried statements on it are R6's two greps — InboxReplyRoute::decide four times, 5.18.85's sender line
# absent — and both hold at cut 2 exactly as at 3767406 (measured, 28 Dec; partB's grep sweep and partZ's Z33 judge them)
HELD_LEAVES = ["lib/QuoteTaxLine.php", "tools/sales_followup.php", "tests/test_catalogue_direct.php",
               "tests/test_wa_send_budget.php", "includes/api/api_whatsapp.php"]
# held by constants of their own, not by the kept list (MAIN_PIN_SHA256, T1's own file): never in the delta either
HELD_ELSEWHERE = ["main.php", "tests/test_cash_in_hand_p3b.php"]
# what leaves the kept list (changed by 5.18.109, so re-pointed): exactly the files of 5.18.108's kept list in the delta
LEAVES = ["tests/test_master_104.php", "tests/test_wa_send_budget.php", "tests/test_catalogue_direct.php",
          "tests/test_quote_from_ucrm.php", "tests/log_mask/_lib.php", "lib/DishNetTools.php", "lib/QuoteTaxLine.php",
          "lib/WinBack.php", "tests/catalogue_direct/E_send_quote.php", "tests/quote_followup/mutants_N.php",
          "tests/quote_followup/mutants_U.php", "tests/quote_from_ucrm/F_send_quote.php", "tests/test_airtel_money.php",
          "tests/test_bank_store.php", "tests/test_kit_tax_note.php", "tests/test_sales_numbers.php",
          "tools/sales_followup.php", "tests/quote_followup/QP_prompt.php", "tests/quote_followup/X_noai.php",
          # cut 2, F-AC1: four more files of 5.18.108's kept list in the delta. LM's LN-04 block in WaAutoReplyService
          # stands once at cut 2 and its old block nowhere, as at 3767406 (measured, 28 Dec); R6's api_whatsapp greps hold
          "includes/api/api_whatsapp.php", "lib/WaAutoReplyService.php", "tabs/engage/wa_inbox.php",
          "tests/wa_offers/J_south_sudan.php"]
# the files the carried comments below speak for as unchanged (BK3's CEO page and More menu, the cash-in-hand tool, the
# Cashbook, master, and A22's five — A22's comment says 5.18.109 changes none of them): none may be in the delta
NOT_IN_DELTA = ["tabs/admin/ceo_dashboard.php", "tabs/sales/more_menu.php", "tools/cash_in_hand.php", "lib/CashbookService.php",
                "cron/master.php", "public.php", "includes/routes.php", "tabs/admin/efris.php",
                "tabs/admin/starlink_suspensions.php", "tabs/help/runbook.php"]
NUM = {2: "two", 6: "six", 7: "seven", 8: "eight", 9: "nine", 10: "ten", 11: "eleven", 12: "twelve"}
# The two lines of the source's header that name 5.18.108's folder and are partH's to rewrite (its owner-step prose):
# partA's folder guard allows exactly these, each once, beside A14's state file; partZ's Z14 sweeps the whole result
# (CRITIC.md C15: partH owns the two lines; the final guard is Z14's)
PARTH_FOLDER_LINES = [
    "# /root/dnb-5.18.108, the second printed only where LK-AO reads Part Q's switch, connection_quote_enabled, on; then the",
    "# each its own command, alone, with text between, each set_config command logging itself in /root/dnb-5.18.108 (root",
]


def const(doc, name):
    got = re.findall(rf'(?m)^{name}="([^"]*)"', doc.t)
    if len(got) != 1:
        raise SystemExit(f"PART A: {name} is assigned {len(got)} times in the source")
    return got[0]


def count_const(doc, name):
    got = re.findall(rf"(?m)^{name}=([0-9]+)$", doc.t)
    if len(got) != 1:
        raise SystemExit(f"PART A: {name} is assigned {len(got)} times in the source")
    return int(got[0])


def block(doc, name):
    """The (sha256, file) pairs of one SUMS heredoc, in order; every line must be '<sha256>  <file>'."""
    t = doc.t
    head = name + '="$(cat <<\'SUMS\'\n'
    if t.count(head) != 1:
        raise SystemExit(f"PART A: {name}'s heredoc found {t.count(head)} times")
    i = t.index(head) + len(head)
    j = t.index("\nSUMS\n)\"", i)
    out = []
    for ln in t[i:j].split("\n"):
        s, sep, f = ln.partition("  ")
        if not sep or not re.fullmatch(r"[0-9a-f]{64}", s) or not f or " " in f:
            raise SystemExit(f"PART A: {name} holds a line that is not '<sha256>  <file>': {ln[:100]!r}")
        out.append((s, f))
    return out


def replace_block(doc, name, text):
    t = doc.t
    head = name + '="$(cat <<\'SUMS\'\n'
    if t.count(head) != 1:
        raise SystemExit(f"PART A: {name}'s heredoc found {t.count(head)} times")
    i = t.index(head) + len(head)
    j = t.index("\nSUMS\n)\"", i)
    doc.t = t[:i] + text + t[j:]
    k = doc.t.index(head) + len(head)
    if not (doc.t[k:k + len(text)] == text and doc.t[k + len(text):].startswith("\nSUMS\n)\"")):
        raise SystemExit(f"PART A: {name}'s heredoc does not hold exactly the lines written")
    doc.log.append((f"SUMS {name}", 1))


def sums(repo, commit, plugin, files):
    return "\n".join(f"{sha_at(repo, commit, plugin + '/' + f)}  {f}" for f in files)


def wrap(text, lead):
    """Comment lines of at most 120 characters, each starting with lead; no word is broken."""
    out = textwrap.wrap(text, width=120, initial_indent=lead, subsequent_indent=lead, break_long_words=False,
                        break_on_hyphens=False)
    if any(len(ln) > 120 for ln in out):
        raise SystemExit(f"PART A: a comment line is longer than 120 characters: {[l for l in out if len(l) > 120][0]!r}")
    return "\n".join(out)


def flat(t):
    """The text with every comment line's continuation joined to the line before it, as one reads a paragraph."""
    return re.sub(r"\n#\s+", " ", t)


def enum(items, last):
    return ", ".join(items[:-1]) + f" {last} " + items[-1] if len(items) > 1 else items[0]


def is_runtime(f):
    return not f.startswith("tests/") and f not in ("SAFETY.md", "manifest.json")


def code_texts(repo, commit, plugin):
    """{path under the plugin: text} for every *.php and *.sh file COMMIT tracks there, data/ aside, in one read."""
    want = []
    for r in git(repo, "ls-tree", "-r", "-z", commit, "--", plugin).decode().split("\0"):   # -z: paths unquoted
        if not r:
            continue
        meta, path = r.split("\t", 1)
        rel = path[len(plugin) + 1:]
        if meta.split()[1] == "blob" and re.search(r"\.(php|sh)$", rel) and not rel.startswith("data/"):
            want.append((rel, meta.split()[2]))
    out = subprocess.run(["git", "-C", repo, "cat-file", "--batch"], input="".join(s + "\n" for _, s in want).encode(),
                         check=True, capture_output=True).stdout
    texts, i = {}, 0
    for rel, s in want:
        j = out.index(b"\n", i)
        h = out[i:j].split()
        if len(h) != 3 or h[0].decode() != s or h[1] != b"blob":
            raise SystemExit(f"PART A: git cat-file did not give {rel}")
        n = int(h[2])
        texts[rel] = out[j + 1:j + 1 + n].decode("utf-8", "replace")
        i = j + 1 + n + 1
    if i != len(out) or not texts:
        raise SystemExit("PART A: git cat-file gave other than the files asked for")
    return texts


GR_WILD = re.compile(r"[^\s'\"`;|&()<>]*[*?][^\s'\"`;|&()<>]*")     # a word holding * or ?
GR_VAR = re.compile(r"\$\{[^}]*\}|\{\$[^}]*\}|\$[A-Za-z_][A-Za-z0-9_]*")    # a variable inside a PHP string
GR_CD = re.compile(r'^\s*cd "\$\(dirname "\$0"\)((?:/\.\.)*)"\s*$')         # a script's cd to its own folder or above


def _gr_match(parts, pat, whole):
    """Path parts matched one by one (a * never crosses a /): all of them, or the last ones only (whole=False)."""
    if whole:
        return len(parts) == len(pat) and all(fnmatch.fnmatchcase(a, b) for a, b in zip(parts, pat))
    k = min(len(pat), len(parts))
    return k > 0 and all(fnmatch.fnmatchcase(a, b) for a, b in zip(parts[-k:], pat[-k:]))


def glob_reach(texts, targets):
    """{target: the (file, line) of every wildcard in TEXTS' code that can match it}, a target being a path under the
    plugin. Whole comment lines are passed over (# in a shell script; //, #, * and /* … */ in PHP). PHP's wildcards
    are read inside its quoted strings, and outside them where they name test files; a shell script's on the whole
    line. A folder written as __DIR__ or dirname(__DIR__[, n]) just before the string, or a shell script's
    cd "$(dirname "$0")…" before a relative word (any other cd forgets it), is resolved, and the whole path must
    match; a folder held in a variable is not known, so the wildcard is judged on its own last parts, and only when
    it names test files ("test" in it): one over a variable folder that does not is not judged (review DERIVATION-6)."""
    tps, hits = {tg: tg.split("/") for tg in targets}, {tg: set() for tg in targets}
    for rel, t in sorted(texts.items()):
        sh, cwd, blk = rel.endswith(".sh"), None, False
        for no, l in enumerate(t.split("\n"), 1):
            s = l.strip()
            if sh:
                if s.startswith("#"):
                    continue
                m = GR_CD.match(l)
                if m:
                    cwd = posixpath.normpath(posixpath.join(posixpath.dirname(rel), m.group(1).lstrip("/") or "."))
                elif re.search(r"(?:^|[\s;&|(])cd\s", l):
                    cwd = None
                pieces = [(l[:w.start()], w.group(0)) for w in GR_WILD.finditer(l)]
            else:
                if blk:
                    blk = "*/" not in s
                    continue
                if s.startswith("/*"):
                    blk = "*/" not in s[2:]
                    continue
                if s.startswith(("//", "#", "*")) or ("*" not in l and "?" not in l):
                    continue
                pieces = [("", w.group(0)) for w in GR_WILD.finditer(l) if "test" in w.group(0)]
                for q in re.finditer(r"'((?:[^'\\]|\\.)*)'|\"((?:[^\"\\]|\\.)*)\"", l):
                    segs = [q.group(1)] if q.group(1) is not None else GR_VAR.split(q.group(2))
                    for k, sg in enumerate(segs):
                        lead = l[:q.start()] if k == 0 else "$"
                        pieces += [(lead, w.group(0)) for w in GR_WILD.finditer(sg)]
            for lead, tok in pieces:
                folder = None
                if sh:
                    if cwd is not None and re.search(r"(?:^|[\s=])$", lead) and not tok.startswith(("/", "$", "~")):
                        folder = cwd
                else:
                    d = re.search(r"(?:dirname\(__DIR__(?:,\s*([0-9]))?\)|(__DIR__))\s*\.\s*$", lead)
                    if d and tok.startswith("/"):
                        folder = posixpath.dirname(rel)
                        for _ in range(0 if d.group(2) else int(d.group(1) or 1)):
                            folder = posixpath.dirname(folder)
                for tg, tp in tps.items():
                    if folder is not None:
                        ok = _gr_match(tp, posixpath.normpath(posixpath.join(folder, tok.lstrip("/"))).split("/"), True)
                    else:
                        pat = tok.split("/")
                        pat = pat[1:] if pat[0] == "" else ["*" + pat[0]] + pat[1:]
                        ok = "test" in tok and _gr_match(tp, [p for p in pat if p], False)
                    if ok:
                        hits[tg].add((rel, no))
    return {tg: sorted(h) for tg, h in hits.items()}


def apply(doc, ctx):
    repo, plugin, base, pin = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"]

    # ── the source: 5.18.108's script, pinned to 3767406, cut on its own baseline 771a3c1 ──
    v_older, v_old = const(doc, "BASELINE_VERSION"), const(doc, "EXPECTED_VERSION")
    vs = re.findall(r'"version":\s*"(5\.[0-9.]+)"', git(repo, "show", f"{pin}:{plugin}/manifest.json").decode())
    if len(vs) != 1:
        raise SystemExit(f"PART A: the pin's manifest.json names {len(vs)} release versions")
    v_new = vs[0]
    if (v_older, v_old, v_new) != VERSIONS:
        raise SystemExit(f"PART A: the versions are {v_older}/{v_old}/{v_new}, not {'/'.join(VERSIONS)}")
    if const(doc, "EXPECTED_PLUGIN_COMMIT_FULL") != base or const(doc, "EXPECTED_PLUGIN_COMMIT") != base[:7]:
        raise SystemExit("PART A: the source is not pinned to 3767406 — it is not 5.18.108's script")
    base_src = const(doc, "BASELINE_COMMIT_FULL")
    if base_src != SRC_BASE_FULL or const(doc, "BASELINE_COMMIT") != base_src[:7]:
        raise SystemExit("PART A: the source's baseline is not 771a3c1 (5.18.107's release commit)")
    if git(repo, "rev-parse", base + "^").decode().strip() != base_src:
        raise SystemExit("PART A: 3767406's parent is not the source's own baseline")
    if git(repo, "rev-parse", pin + "^").decode().strip() != base:
        raise SystemExit("PART A: the pin is not one commit on 3767406")
    for c in (base, pin):          # the short hashes the script carries name these commits and no other
        r = subprocess.run(["git", "-C", repo, "rev-parse", "-q", "--verify", c[:7] + "^{commit}"], capture_output=True)
        if r.returncode != 0 or r.stdout.decode().strip() != c:
            raise SystemExit(f"PART A: {c[:7]} does not name {c} alone")
    if const(doc, "RELEASE_BRANCH") != f"release/{v_old}":
        raise SystemExit("PART A: the source's RELEASE_BRANCH is not release/5.18.108")

    # ── the source's own lists: 492 kept, 52 pinned, 41 changed, each as Git gives it ──
    kept108, pin108, chg108 = block(doc, "PREV_KEPT_SHA256S"), block(doc, "PIN_SHA256S"), block(doc, "PREV_CHANGED_SHA256S")
    got = (len(kept108), len(pin108), len(chg108))
    if got != (count_const(doc, "PREV_KEPT_N"), count_const(doc, "PIN_SHA_N"), count_const(doc, "PREV_CHANGED_N")) \
            or got != (N_KEPT_108, N_PIN_108, N_CHANGED_108):
        raise SystemExit(f"PART A: 5.18.108's lists are {got[0]}/{got[1]}/{got[2]}, not {N_KEPT_108}/{N_PIN_108}/{N_CHANGED_108} "
                         "(or its counts constants say otherwise)")
    a108, c108 = delta(repo, base_src, base, plugin)
    if (len(a108), len(c108)) != (N_ADDED_108_SRC, N_CHANGED_108):
        raise SystemExit(f"PART A: Git's 771a3c1 → 3767406 delta is {len(a108)} added and {len(c108)} changed, not 11 and 41")
    kf, pf, cf = [f for _, f in kept108], [f for _, f in pin108], [f for _, f in chg108]
    if pf != sorted(c108) + sorted(a108) or sorted(cf) != sorted(c108) \
            or const(doc, "EXPECTED_ADDED").split() != sorted(a108) or const(doc, "EXPECTED_CHANGED").split() != sorted(c108):
        raise SystemExit("PART A: the source's PIN_SHA256S, PREV_CHANGED_SHA256S, EXPECTED_ADDED or EXPECTED_CHANGED is not "
                         "Git's 771a3c1 → 3767406 delta")
    for s, f in pin108:
        if sha_at(repo, base, f"{plugin}/{f}") != s:
            raise SystemExit(f"PART A: the source pins {f} at a sha 3767406 does not give it")
    for s, f in chg108:
        if sha_at(repo, base_src, f"{plugin}/{f}") != s:
            raise SystemExit(f"PART A: the source's PREV_CHANGED holds {f} at a sha 771a3c1 does not give it")
    for s, f in kept108:
        if sha_at(repo, base_src, f"{plugin}/{f}") != s:
            raise SystemExit(f"PART A: the source's PREV_KEPT holds {f} at a sha 771a3c1 does not give it")
    if set(kf) & set(pf):
        raise SystemExit(f"PART A: a file is both kept and pinned in the source: {sorted(set(kf) & set(pf))[:3]}")
    if sorted(f for f in a108 if f.startswith("lib/")) != sorted(LIB_108):
        raise SystemExit("PART A: 5.18.108's added lib classes are not the three LIB_108 names")
    if [f for f in a108 + c108 if f.startswith("migrations/")]:
        raise SystemExit("PART A: the source's delta holds a migrations/ path — 5.18.108 added no migration (QD3)")

    # ── 5.18.109's delta, from Git ──
    added, changed = delta(repo, base, pin, plugin)
    d109 = set(added) | set(changed)
    if (len(added), len(changed)) != (N_ADDED_109, N_CHANGED_109):
        raise SystemExit(f"PART A: Git reports {len(added)} added and {len(changed)} changed, not {N_ADDED_109} and {N_CHANGED_109}")
    if sorted(f for f in added if not f.startswith("tests/")) != sorted(LIB_ADDED + [MIG_ADDED]):
        raise SystemExit(f"PART A: 5.18.109's added files outside tests/ are not the three lib classes and migration 093: "
                         f"{sorted(f for f in added if not f.startswith('tests/'))}")
    if [f for f in added + changed if f.startswith("migrations/")] != [MIG_ADDED] or MIG_ADDED not in added:
        raise SystemExit("PART A: 5.18.109's migrations/ paths are not exactly 093, added (RD5: one additive migration; "
                         "089–092 carried, unchanged)")
    rt_c, rt_a = [f for f in changed if is_runtime(f)], [f for f in added if is_runtime(f)]
    if (len(rt_c), len(rt_a)) != (N_RT_CHANGED, N_RT_ADDED):
        raise SystemExit(f"PART A: 5.18.109's runtime files are {len(rt_c)} changed and {len(rt_a)} added, not "
                         f"{N_RT_CHANGED} and {N_RT_ADDED}")
    for f in NOT_IN_DELTA + HELD + HELD_ELSEWHERE + KEPT_ALSO:
        if f in d109:
            raise SystemExit(f"PART A: 5.18.109 changes {f} — a carried comment or a held file would be wrong")
    for f in HELD_LEAVES:
        if f not in changed:
            raise SystemExit(f"PART A: {f} is not a file 5.18.109 changes (RD4 says it leaves HELD because it does)")
    for f in LEAVES:
        if f not in changed:
            raise SystemExit(f"PART A: {f} is not a file 5.18.109 changes (MAP partA says it leaves the kept list)")
    from_kept = [f for f in kf if f in d109]
    from_pin = [f for f in pf if f in d109]
    neither = [f for f in changed if f not in kf and f not in pf]
    if sorted(from_kept) != sorted(LEAVES):
        raise SystemExit(f"PART A: the files leaving 5.18.108's kept list are {sorted(from_kept)}, not LEAVES")
    if (len(from_kept), len(from_pin), len(neither)) != (N_FROM_KEPT, N_FROM_PIN, N_NEITHER) \
            or sorted(from_kept + from_pin + neither) != sorted(changed):
        raise SystemExit(f"PART A: the changed files are {len(from_kept)} of 5.18.108's kept, {len(from_pin)} of its delta and "
                         f"{len(neither)} in neither (not {N_FROM_KEPT}, {N_FROM_PIN} and {N_NEITHER}), or one is counted twice")
    if any(f in kf or f in pf for f in added):
        raise SystemExit("PART A: an added file is listed by 5.18.108")
    kept_a = [f for f in kf if f not in d109]
    kept_b = [f for f in pf if f not in d109]
    kept_all = kept_a + kept_b
    if len(kept_all) != N_KEPT_109 or len(set(kept_all)) != len(kept_all) \
            or len(kept_b) != N_PIN_108 - N_FROM_PIN or len(kept_a) != N_KEPT_108 - N_FROM_KEPT:
        raise SystemExit(f"PART A: the new kept list holds {len(kept_all)} files ({len(set(kept_all))} distinct), not "
                         f"({N_KEPT_108} − {N_FROM_KEPT}) + ({N_PIN_108} − {N_FROM_PIN}) = {N_KEPT_109}")
    for f in HELD + KEPT_ALSO:
        if f not in kept_all:
            raise SystemExit(f"PART A: {f} is not in the new kept list (MAP partA, RVC-14)")
    p108 = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "derive-5.18.108", "partA.py")
    h108 = re.findall(r'"([^"]+)"', open(p108, encoding="utf-8").read().split("\nHELD = [", 1)[1].split("]", 1)[0])
    if sorted(HELD) != sorted(set(h108) - set(HELD_LEAVES)) or not set(HELD_LEAVES) <= set(h108):
        raise SystemExit(f"PART A: HELD is not wip/derive-5.18.108/partA.py's list less exactly the {len(HELD_LEAVES)} of "
                         f"HELD_LEAVES ({', '.join(HELD_LEAVES)}; RD4, RVC-14)")
    # A0's own rule, asserted here first: a kept file is the same file in both release commits
    for f in kept_all:
        if sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART A: kept file differs between {base[:7]} and the pin: {f}")
    for f in kept_a:               # 5.18.108 kept them too: 771a3c1's bytes still
        if sha_at(repo, base_src, f"{plugin}/{f}") != sha_at(repo, base, f"{plugin}/{f}"):
            raise SystemExit(f"PART A: a file of 5.18.108's kept list differs between 771a3c1 and 3767406: {f}")
    for f in changed:
        if sha_at(repo, base, f"{plugin}/{f}") == sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART A: Git calls {f} changed, but its bytes are the same")
    for f in added:
        r = subprocess.run(["git", "-C", repo, "cat-file", "-e", f"{base}:{plugin}/{f}"], capture_output=True)
        if r.returncode == 0:
            raise SystemExit(f"PART A: an added file exists at {base[:7]}: {f}")
    for f in kept_all + changed + added:
        if any(ch in f for ch in " *?[]"):
            raise SystemExit(f"PART A: a path A0 would word-split wrongly: {f!r}")
    # RD2: the mark is changed (stamp_copy stamps it), not added, and exists at 3767406
    r = subprocess.run(["git", "-C", repo, "cat-file", "-e", f"{base}:{plugin}/{COPY_MARK}"], capture_output=True)
    if COPY_MARK not in changed or COPY_MARK in added or r.returncode != 0:
        raise SystemExit(f"PART A: {COPY_MARK} is not a file 5.18.109 changes that exists at 3767406 (RD2)")
    lib108_kept = [f for f in LIB_108 if f in kept_b]
    lib108_moved = [f for f in LIB_108 if f in d109]
    if sorted(lib108_kept + lib108_moved) != sorted(LIB_108) or lib108_moved != ["lib/FeeProducts.php"]:
        raise SystemExit(f"PART A: of 5.18.108's three lib classes 5.18.109 changes {lib108_moved}, not FeeProducts alone — "
                         "the kept prose would be wrong")
    lib107_moved = [f for f in LIB_107 if f in d109]
    lib107_kept_a = [f for f in LIB_107 if f in kept_a]
    if lib107_moved != ["lib/ConnectionQuote.php"] or "lib/QuoteInPlay.php" not in kept_b \
            or sorted(lib107_kept_a + lib107_moved + ["lib/QuoteInPlay.php"]) != sorted(LIB_107):
        raise SystemExit(f"PART A: of 5.18.107's nine lib classes 5.18.109 changes {lib107_moved}, not ConnectionQuote alone, "
                         "or the other eight are not seven in 5.18.108's kept list and QuoteInPlay in its delta")
    n_a, n_c, n_k = len(added), len(changed), len(kept_all)
    n_tests_added = n_a - len(LIB_ADDED) - 1
    if n_tests_added != len([f for f in added if f.startswith("tests/")]):
        raise SystemExit("PART A: the added files are not the three lib classes, migration 093 and tests")
    ctx.update(added=added, changed=changed, kept=kept_all, n_added=n_a, n_changed=n_c, n_kept=n_k, n_pin=n_a + n_c,
               from_kept=from_kept, from_pin=from_pin, neither=neither, runtime_changed=rt_c, runtime_added=rt_a,
               base_src=base_src, v_older=v_older, v_old=v_old, v_new=v_new, mig_added=MIG_ADDED, lib_added=LIB_ADDED,
               n_src=(len(kf), len(pf), len(cf), len(a108)))

    # ── the three lists and their counts ──
    replace_block(doc, "PREV_KEPT_SHA256S", sums(repo, base, plugin, kept_all))
    replace_block(doc, "PREV_CHANGED_SHA256S", sums(repo, base, plugin, sorted(changed)))
    replace_block(doc, "PIN_SHA256S", sums(repo, pin, plugin, sorted(changed) + sorted(added)))
    doc.sub(f"PREV_KEPT_N={N_KEPT_108}\n", f"PREV_KEPT_N={n_k}\n", why="PREV_KEPT_N")
    doc.sub(f"PREV_CHANGED_N={N_CHANGED_108}\n", f"PREV_CHANGED_N={n_c}\n", why="PREV_CHANGED_N")
    doc.sub(f"PIN_SHA_N={N_PIN_108}\n", f"PIN_SHA_N={n_a + n_c}\n", why="PIN_SHA_N")
    doc.line('EXPECTED_ADDED="', 'EXPECTED_ADDED="' + " ".join(sorted(added)) + '"', why="EXPECTED_ADDED")
    doc.line('EXPECTED_CHANGED="', 'EXPECTED_CHANGED="' + " ".join(sorted(changed)) + '"', why="EXPECTED_CHANGED")

    # ── the pin and the baseline (RD1) ──
    # F-AC11 on the older WhatsApp auto-reply and in the tools API, as the comment below says it (the review of cut 2:
    # TEXT-TRUTH-09): a balance the auto-reply could not read hands the chat to the accounts team — needs_human, the
    # reply, one accounts alert and no field-engineer job (M7: false passed, alertStaff returns before the job); the
    # tools API's account keeps a balance of 0 beside balance_state unknown
    wap = git(repo, "show", f"{pin}:{plugin}/lib/WaAutoReplyService.php").decode()
    dtp = git(repo, "show", f"{pin}:{plugin}/lib/DishNetTools.php").decode()
    if "BalanceSign" in git(repo, "show", f"{base}:{plugin}/lib/WaAutoReplyService.php").decode() \
            or wap.count("if ($answer['action'] === 'balance_unavailable') {") != 1 \
            or wap.count("$this->updateConvState($conv['id'], 'needs_human');\n        $this->sendReply($phone, "
                         "$reply, 'accounts', $conv['id']);\n        $this->alertStaff('accounts', $phone, $displayName "
                         "?? 'Customer', $alert, $fieldJob);") != 1 \
            or wap.count("Please check it and reply.', false);") != 1 or wap.count("        if (!$fieldJob) return;") != 1 \
            or dtp.count("$state   = BalanceSign::stateOf($live);") != 1 or dtp.count("$balance = $live ?? 0.0;") != 1 \
            or dtp.count("'balance'      => $balance,") != 1:
        raise SystemExit("PART A: the pin's older auto-reply does not hand an unread balance to the accounts team with "
                         "one alert, or its tools API does not keep 0 beside an unknown state — EXPECTED_PLUGIN_COMMIT's "
                         "comment would be false")
    doc.line(f'EXPECTED_PLUGIN_COMMIT="{base[:7]}"',
             f'EXPECTED_PLUGIN_COMMIT="{pin[:7]}"   # 5.18.109 (release) — on Uganda, Part FW and O15 in force from the copy with no switch (root docs/80, docs/81): the quotation\'s tax line reworded and the support product Part FW withholds kept from every reader, the follow-up scan\'s strip, the prompt\'s two Uganda edits; O15 does nothing while ai_plan_exclude_ids is absent; on both tenants, uCRM\'s balance read the right way round by lib/BalanceSign.php and one it could not read shown as not available — on the older WhatsApp auto-reply, the chat handed to the accounts team with that team\'s staff alert only, no field-engineer job, and the tools API\'s account still giving a balance of 0 beside balance_state unknown (F-AC1, F-AC11, root docs/82 §AC.16: South Sudan takes it only after N-AC18); Parts E, V and U built and off — existing_customer_enabled, winback_ended_enabled and customer_standing_enabled, absent live, any one on is NO-GO — and with Part V off today\'s win-back makes no uCRM request (5.18.108\'s asks uCRM each day); {len(rt_c)} runtime files changed and {len(rt_a)} added (three lib classes and migration 093, applied at the copy\'s first boot and read by nothing); Part QF\'s two switches stay off (NS-G1, NS-B1); the deploy and its rollback write no setting',
             why="EXPECTED_PLUGIN_COMMIT")
    doc.line(f'EXPECTED_PLUGIN_COMMIT_FULL="{base}"',
             f'EXPECTED_PLUGIN_COMMIT_FULL="{pin}"   # the same commit in full: A0 refuses a short hash that names any other',
             why="EXPECTED_PLUGIN_COMMIT_FULL")
    doc.sub(f'EXPECTED_VERSION="{v_old}"\n', f'EXPECTED_VERSION="{v_new}"\n', why="EXPECTED_VERSION")
    doc.line(f'BASELINE_COMMIT="{base_src[:7]}"',
             f'BASELINE_COMMIT="{base[:7]}"          # 5.18.108 (release, Part QF; live since the copy of 18 Dec 19:33:49 UTC, its second --after-only PASSED at 20:18:45 UTC and the quarantine\'s --check of 20:23:35 UTC PASSED — root docs/07, 18 Dec; Part QF\'s switch-on suspended, root docs/77 §QF.15.9) — what the server runs first, and the rollback (K, Q and W.1 on, Part QF\'s two switches as they were; Parts E, V and U\'s switches turned off first by the owner\'s own commands, ai_plan_exclude_ids kept, unread by 5.18.108; the rollback writes nothing); G3 and V3j require ECO Bank\'s switch ON and a statement kept on it, as 5.18.108\'s did',
             why="BASELINE_COMMIT")
    doc.sub(f'BASELINE_COMMIT_FULL="{base_src}"\n', f'BASELINE_COMMIT_FULL="{base}"\n', why="BASELINE_COMMIT_FULL")
    doc.sub(f'BASELINE_VERSION="{v_older}"\n', f'BASELINE_VERSION="{v_old}"\n', why="BASELINE_VERSION")
    doc.sub("R5 checks every file from Release A through 5.18.107 is installed as pinned",
            "R5 checks every file from Release A through 5.18.108 is installed as pinned", why="RELEASE_A_BASE")
    doc.sub('RELEASE_BRANCH="release/5.18.108"  #', 'RELEASE_BRANCH="release/5.18.109"  #', why="RELEASE_BRANCH")

    # ── the run's folder: OUT, and every literal path that means it (RD1) ──
    doc.sub('OUT="${DNB_OUT:-/root/dnb-5.18.108}"', 'OUT="${DNB_OUT:-/root/dnb-5.18.109}"', why="OUT")
    doc.subs([
        ("#            /root/dnb-5.18.108/cash-<mode>-<UTC stamp>.txt, mode 0600, in a folder of mode 700. It holds the book's cash in\n",
         "#            /root/dnb-5.18.109/cash-<mode>-<UTC stamp>.txt, mode 0600, in a folder of mode 700. It holds the book's cash in\n"),
        ("#            /root/dnb-5.18.108/lk-key-5.18.108 (mode 0600) — the map on the sheet and in the state file, never a value\n",
         "#            /root/dnb-5.18.109/lk-key-5.18.109 (mode 0600) — the map on the sheet and in the state file, never a value\n"),
        ("#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && git fetch origin release/5.18.108 && mkdir -p /root/dnb-5.18.108 && bash scripts/deploy-5.18.108.sh 2>&1 | ( umask 077; exec tee /root/dnb-5.18.108/deploy-$(date -u +%Y%m%dT%H%M%SZ).log )\n",
         "#   cd /opt/dishnet && git pull origin claude/study-this-jhe2eg && git fetch origin release/5.18.109 && mkdir -p /root/dnb-5.18.109 && bash scripts/deploy-5.18.109.sh 2>&1 | ( umask 077; exec tee /root/dnb-5.18.109/deploy-$(date -u +%Y%m%dT%H%M%SZ).log )\n"),
        ("#   cd /opt/dishnet && bash scripts/deploy-5.18.108.sh --after-only 2>&1 | ( umask 077; exec tee /root/dnb-5.18.108/after-$(date -u +%Y%m%dT%H%M%SZ).log )\n",
         "#   cd /opt/dishnet && bash scripts/deploy-5.18.109.sh --after-only 2>&1 | ( umask 077; exec tee /root/dnb-5.18.109/after-$(date -u +%Y%m%dT%H%M%SZ).log )\n"),
        ("a backup under /root/dnb-5.18.108/,", "a backup under /root/dnb-5.18.109/,"),
        ("# The run's cash sheet, on the host: /root/dnb-5.18.108/cash-<mode>-<stamp>.txt, mode 0600, in a folder of mode 700 — the\n",
         "# The run's cash sheet, on the host: /root/dnb-5.18.109/cash-<mode>-<stamp>.txt, mode 0600, in a folder of mode 700 — the\n"),
    ], why="the run's folder")

    # ── the kept list's prose, and the other lists' ──
    named_a = ["cron/master.php", "lib/SalesFollowupChecks.php", "lib/MigrationRunner.php", "migrations/089_quote_followups.sql",
               "migrations/090_wa_voice.sql", "migrations/091_wa_offers.sql", "migrations/092_wa_no_ai.sql",
               "cron/followup_close.php", "lib/FollowUpService.php", "tools/sales_followup_report.php",
               "cron/event_processor.php", "lib/NotificationService.php", "lib/SalesFollowupLadder.php", "evo_webhook.php",
               "cron/wa_watchdog.php", "cron/followup_send.php"] + lib107_kept_a
    named_b = ["webhook.php", "lib/Handover.php", "prices.php", "shop.php", "web_chat.php", "tools/ai_eval.php",
               "lib/QuoteInPlay.php"] + lib108_kept
    for f in named_a:
        if f not in kept_a:
            raise SystemExit(f"PART A: the kept prose names {f} among 5.18.108's kept files, which it is not")
    for f in named_b:
        if f not in kept_b:
            raise SystemExit(f"PART A: the kept prose names {f} among 5.18.108's release files, which it is not")
    kept_prose = "\n".join([
        "# 5.18.109 (Q-G1, Q-CA1, RB) — the files of 5.18.108 this release must leave exactly as they are, each with the sha256",
        f"# release/5.18.108 ({base[:7]}) gives it, pinned here so that no other 5.18.108 can pass for it (root docs/81 §R.6 RD4):",
        wrap(f"the {len(kept_a)} of 5.18.108's own kept list that 5.18.109 does not change — all but the {len(from_kept)} it does "
             f"({', '.join(from_kept)}): cron/master.php, lib/SalesFollowupChecks.php, lib/MigrationRunner.php, migrations "
             "089–092, cron/followup_close.php, lib/FollowUpService.php, the report's seven inputs, cron/event_processor.php, "
             "lib/NotificationService.php, lib/SalesFollowupLadder.php, evo_webhook.php, cron/wa_watchdog.php, "
             f"cron/followup_send.php and {NUM[len(lib107_kept_a)]} of the nine lib classes 5.18.107 added "
             f"({', '.join(lib107_kept_a)}) among them — then the {len(kept_b)} of 5.18.108's own release files that 5.18.109 "
             f"does not change — all but the {len(from_pin)} it does ({', '.join(from_pin)}): webhook.php, lib/Handover.php, "
             "prices.php, shop.php, web_chat.php, tools/ai_eval.php, lib/QuoteInPlay.php and "
             f"{NUM[len(lib108_kept)]} of the three lib classes 5.18.108 added ({', '.join(lib108_kept)}) among them, so "
             "that what 5.18.108 put live is held by its sha256 and not only by the delta's. A0 finds them in both release "
             "commits from Git; Q-G1 installed before anything changes; Q-CA1 installed after the copy; RB after a rollback.",
             "# ")])
    doc.lines_between("# 5.18.108 (Q-G1, Q-CA1, RB) — the files of 5.18.107 this release must leave exactly as they are, each with the sha256",
                      "# changes; Q-CA1 installed after the copy; RB after a rollback.", kept_prose, why="kept prose")
    doc.must("rollback.\nPREV_KEPT_SHA256S=\"$(cat <<'SUMS'\n", 1, why="kept prose ends on the list")
    if flat(doc.t).count("Q-CA1 installed after the copy; RB after a rollback.\nPREV_KEPT_SHA256S=") != 1:
        raise SystemExit("PART A: the kept list's prose does not end on its last sentence")
    doc.lines_between("# 5.18.108 (Q-G1, RB) — every file 5.18.108 changes, with the sha256 release/5.18.107 (771a3c1) gives it: what the live",
                      "# 11 files 5.18.108 adds (8 tests and three lib classes) have no 5.18.107 form (A0 refuses one listed here).",
        wrap(f"5.18.109 (Q-G1, RB) — every file 5.18.109 changes, with the sha256 release/5.18.108 ({base[:7]}) gives it: what "
             "the live plugin must hold before anything changes (Q-G1: live 5.18.108), and what a rollback must put back (RB). "
             f"A0 finds them in 5.18.108's release commit from Git: {len(from_kept)} of them were in 5.18.108's kept list, "
             f"{len(from_pin)} in its delta and {len(neither)} in neither. The {n_a} files 5.18.109 adds "
             f"({n_tests_added} tests, three lib classes and migration 093) have no 5.18.108 form (A0 refuses one listed here).",
             "# "),
        why="changed prose")
    doc.must("here).\nPREV_CHANGED_SHA256S=\"$(cat <<'SUMS'\n", 1, why="changed prose ends on the list")
    if flat(doc.t).count("(A0 refuses one listed here).\nPREV_CHANGED_SHA256S=") != 1:
        raise SystemExit("PART A: the changed list's prose does not end on its last sentence")
    doc.lines_between(f"# 5.18.108 — the release's own files, each with the sha256 the release commit ({base[:7]}) gives it: the delta,",
                      "# R1 and Q-CA1 installed.",
        f"# 5.18.109 — the release's own files, each with the sha256 the release commit ({pin[:7]}) gives it: the delta,\n"
        f"# exactly, its {n_a} added files (three lib classes, migration 093 and {n_tests_added} tests) among them — A0 reads them\n"
        "# in Git, R1 and Q-CA1 installed.", why="pin prose")
    doc.must("# in Git, R1 and Q-CA1 installed.\nPIN_SHA256S=\"$(cat <<'SUMS'\n", 1, why="pin prose ends on the list")
    doc.lines_between(f"# The release's own files, and nothing else: {len(a108)} added, {len(c108)} changed — {len(a108) + len(c108)}, each by its sha256",
                      "# holds a space or a glob character.",
        f"# The release's own files, and nothing else: {n_a} added, {n_c} changed — {n_a + n_c}, each by its sha256\n"
        "# (PIN_SHA256S). Anything outside this list in the pin is another build. A0 word-splits both lists: no path in them\n"
        "# holds a space or a glob character.", why="delta prose")
    doc.must("# holds a space or a glob character.\nEXPECTED_ADDED=\"", 1, why="delta prose ends on the lists")

    # ── the earlier state files: PREV_STATE is $BASELINE_VERSION's by itself; one more release back (RD3) ──
    doc.must('PREV_STATE="${DNB_PREV_OUT:-${DNB_RECORDS:-/root}/dnb-$BASELINE_VERSION}/state-$BASELINE_VERSION.env"\n', 1)
    old = re.findall(r'(?m)^PREV([0-9]+)_VERSION="([^"]+)"$', doc.t)
    if [int(n) for n, _ in old] != list(range(2, 12)) or old[-1][1] != "5.18.97" or old[0][1] != "5.18.106":
        raise SystemExit(f"PART A: the source's chain is {old}, not PREV2 = 5.18.106 … PREV11 = 5.18.97")
    for n, v in old:
        if doc.t.count(f'PREV{n}_STATE="${{DNB_PREV{n}_OUT:-${{DNB_RECORDS:-/root}}/dnb-$PREV{n}_VERSION}}/state-$PREV{n}_VERSION.env"\n') != 1:
            raise SystemExit(f"PART A: PREV{n}_STATE is not the source's one form")
    chain = [v_older] + [v for _, v in old]           # PREV2 … PREV12: 5.18.107 … 5.18.97
    if chain[-1] != "5.18.97" or len(chain) != 11:
        raise SystemExit(f"PART A: the new chain is {chain}")
    ctx.update(prev_chain=chain)
    chain_text = "\n".join(f'PREV{i}_VERSION="{v}"\nPREV{i}_STATE="${{DNB_PREV{i}_OUT:-${{DNB_RECORDS:-/root}}/dnb-$PREV{i}_VERSION}}/state-$PREV{i}_VERSION.env"'
                           for i, v in enumerate(chain, 2))
    doc.lines_between("# 5.18.99 — and, since 5.18.102, the releases back to 5.18.97 — since 5.18.108 5.18.106's, 5.18.105's, 5.18.104's,",
                      'PREV11_STATE="${DNB_PREV11_OUT:-${DNB_RECORDS:-/root}/dnb-$PREV11_VERSION}/state-$PREV11_VERSION.env"',
        wrap("5.18.99 — and, since 5.18.102, the releases back to 5.18.97 — since 5.18.109 "
             + enum([v + "'s" for v in chain], "and")
             + f", two to {NUM[len(chain) + 1]} releases back (their R19 and RB write the same line; PREV{len(chain) + 1} keeps "
             "5.18.97's STRAY_Q_FAILED record in reach, as PREV11 did in 5.18.108 — root docs/81 §R.6 RD3): a failure any "
             "of them recorded is not forgotten by deploying the releases after it and then this. Read, never written. "
             "PREV_STATE, above, is 5.18.108's (production's COPY_AT of 18 Dec 19:33:49 UTC among its lines).", "# ")
        + "\n" + chain_text, why="prev chain")
    # A14: one more release back, in the loop, in the three messages that name the chain, and in the ok line
    doc.sub('"$PREV10_STATE" "$PREV10_STATE".prev-* "$PREV11_STATE" "$PREV11_STATE".prev-*; do',
            '"$PREV10_STATE" "$PREV10_STATE".prev-* "$PREV11_STATE" "$PREV11_STATE".prev-* "$PREV12_STATE" "$PREV12_STATE".prev-*; do',
            why="A14 loop")
    doc.sub("of $PREV9_VERSION's, of $PREV10_VERSION's or of $PREV11_VERSION's",
            "of $PREV9_VERSION's, of $PREV10_VERSION's, of $PREV11_VERSION's or of $PREV12_VERSION's", 3, why="A14 messages")
    doc.sub("no failure recorded by this script's runs, " + enum(["$BASELINE_VERSION's"] + [f"$PREV{i}_VERSION's" for i in range(2, 12)], "or")
            + " after it",
            "no failure recorded by this script's runs, " + enum(["$BASELINE_VERSION's"] + [f"$PREV{i}_VERSION's" for i in range(2, 13)], "or")
            + " after it", why="A14 ok line names the whole chain")
    doc.must('"$PREV12_STATE" "$PREV12_STATE".prev-*', 1)
    doc.must('PREV12_VERSION="5.18.97"\n', 1)
    doc.mustnot('PREV11_VERSION="5.18.97"')
    for i in range(2, 13):
        doc.must(f'"$PREV{i}_STATE" "$PREV{i}_STATE".prev-*', 1, why="A14 loop reads every link")
    a14_texts = [l for l in doc.t.split("\n") if "NO-GO (A14): a run of this script, of $BASELINE_VERSION's" in l
                 or l.startswith('  [ -z "$Q_FAIL_IN" ] || note "A14 a run of this script') or l.startswith('  ok "A14 the stray store')]
    if len(a14_texts) != 4:
        raise SystemExit(f"PART A: A14's texts that name the chain found {len(a14_texts)} times, not 4")
    for l in a14_texts:            # every A14 text names the same chain the loop reads (partZ repeats it)
        for i in range(2, 13):
            if f"$PREV{i}_VERSION's" not in l:
                raise SystemExit(f"PART A: an A14 text does not name $PREV{i}_VERSION: {l[:120]!r}")
    # what follows by itself (PREV_STATE is 5.18.108's): the copy loop and its note
    doc.must('for f in "$PREV_STATE" "$PREV_STATE".prev-*; do\n', 1, why="A14 PREV_COPY loop")
    doc.must('  else note "A14 no copy time of $BASELINE_VERSION\'s deploy is recorded in $PREV_STATE or beside it:', 1)
    # A14's comments: the chain, and the copies the quarantine's rule 3 asks about
    a14_paths = [f"/root/dnb-{v}/state-{v}.env" for v in [v_old] + chain]
    doc.lines_between("# beside it — and in the previous release's own, 5.18.107's, and the ten before, 5.18.106's, 5.18.105's, 5.18.104's,",
                      "# ones kept beside each) — is not",
        wrap(f"beside it — and in the previous release's own, {v_old}'s, and the {NUM[len(chain)]} before, "
             + enum([v + "'s" for v in chain], "and")
             + " (their R19 and RB record the same line, in " + ", ".join(a14_paths)
             + " and the ones kept beside each) — is not", "# "), why="A14 chain comment")
    doc.must("— is not\n# forgotten by deploying again: what showed it may be gone by now,\n", 1)
    if flat(doc.t).count(f"{a14_paths[-1]} and the ones kept beside each) — is not forgotten by deploying again") != 1:
        raise SystemExit("PART A: A14's chain comment does not read on into its next line")
    doc.subs([
        ("# Since 5.18.95 — the quarantine's rule 3: after any plugin upload, rollback or restore, its --check. 5.18.107's deploy is one,\n"
         "# so a deploy goes on only once a --check that began after 5.18.107's latest copy (COPY_AT in its state file, or in one a later\n",
         "# Since 5.18.95 — the quarantine's rule 3: after any plugin upload, rollback or restore, its --check. 5.18.108's deploy is one,\n"
         "# so a deploy goes on only once a --check that began after 5.18.108's latest copy (COPY_AT in its state file, or in one a later\n"),
    ], why="A14 copy comments")
    doc.subs([
        ("# Since 5.18.97 (its review): and after this script's own latest copy of the plugin — a deploy of 5.18.108 (COPY_AT in its\n",
         "# Since 5.18.97 (its review): and after this script's own latest copy of the plugin — a deploy of 5.18.109 (COPY_AT in its\n"),
        ("# or a deploy over a rolled-back 5.18.108, goes on only once a --check that began after that rollback has PASSED — and\n"
         "# 5.18.107's own copy (30 Nov 13:44:12 UTC) is followed by the quarantine's --check begun 30 Nov 19:17:06 UTC, which\n"
         "# PASSED (PREV_COPY, above; root docs/07, 30 Nov).\n",
         "# or a deploy over a rolled-back 5.18.109, goes on only once a --check that began after that rollback has PASSED — and\n"
         "# 5.18.108's own copy (18 Dec 19:33:49 UTC) is followed by the quarantine's --check of 18 Dec 20:23:35 UTC, which\n"
         "# PASSED (PREV_COPY, above; root docs/07, 18 Dec).\n"),
    ], why="A14 own-copy comment")
    # the header's paragraph: the same chain, the same files, rewrapped up to the line that names this script's state file
    doc.lines_between("#            any run of that script holds its folder's lock; while a failure recorded by this script's runs, 5.18.107's,",
                      "#            the copy, RB after a rollback; a failure is recorded in",
        wrap("any run of that script holds its folder's lock; while a failure recorded by this script's runs, "
             + enum([v + "'s" for v in [v_old] + chain], "or") + " (STRAY_Q_FAILED in "
             + enum([p + "*" for p in a14_paths], "or")
             + ") is newer than the newest passing --check; and unless that --check began after 5.18.108's own copy (COPY_AT in "
             "its state files: the quarantine's rule 3) and after this script's own latest copy — a deploy of 5.18.109 (COPY_AT) "
             "or a rollback of it (RB_COPY_AT, in its rollback-state-*.env), so that a --redeploy after a rollback waits for a "
             "--check after it. Nothing here opens, moves, copies or writes the kept file or anything at the old name. R19 after "
             "the copy, RB after a rollback; a failure is recorded in", "#            "), why="header A14 paths")
    doc.must("recorded in\n#            this script's state file (STRAY_Q_FAILED).\n", 1, why="the header's paragraph goes on into its next line")
    if flat(doc.t).count("a failure is recorded in this script's state file (STRAY_Q_FAILED).") != 1:
        raise SystemExit("PART A: the header's A14 paragraph does not read on into its next line")
    for v in [v_old] + chain:
        doc.must(f"/root/dnb-{v}/state-{v}.env*", 1, why="the header names each state file")
        doc.must(f"/root/dnb-{v}/state-{v}.env,", 1 if v != chain[-1] else 0, why="the A14 comment names each state file")
    # no literal of the source's own folder is left but the state file A14 reads and the two header lines partH rewrites
    allowed = ["/root/dnb-5.18.108/state-5.18.108.env"]
    for ln in PARTH_FOLDER_LINES:
        doc.must(ln + "\n", 1, why="the two folder lines partH rewrites")
    for m in re.finditer(r"/root/dnb-5\.18\.108", doc.t):
        ls = doc.t.rfind("\n", 0, m.start()) + 1
        le = doc.t.find("\n", m.start())
        if not (any(doc.t.startswith(a, m.start()) for a in allowed) or doc.t[ls:le] in PARTH_FOLDER_LINES):
            raise SystemExit(f"PART A: a literal of 5.18.108's folder is left: {doc.t[m.start():m.start() + 60]!r}")
    doc.mustnot("dnb-5.18.108/lk-key")
    ctx.update(parth_folder_lines=PARTH_FOLDER_LINES)

    # ── the copy's time mark: kept on workers/AiReplyWorker.php (RD2), its comments re-dated ──
    doc.subs([
        ("# The copy's time is the time stamp_copy gives a file this release changes: workers/AiReplyWorker.php since 5.18.108\n"
         "# (root docs/77 §QF.15.3 QD1; cron/followup_send.php, 5.18.106's and 5.18.107's mark, is a file 5.18.108 keeps byte for\n"
         "# byte, and stamp_copy stamps only the delta) — COPY_AT, R19 and A14 read the right moment; V4 reads from the\n"
         "# deploy's start (DEPLOY_STARTED).\n",
         "# The copy's time is the time stamp_copy gives a file this release changes: workers/AiReplyWorker.php since 5.18.108,\n"
         "# changed by 5.18.109 too (root docs/81 §R.6 RD2; stamp_copy stamps only the delta) — COPY_AT, R19 and A14 read the\n"
         "# right moment; V4 reads from the deploy's start (DEPLOY_STARTED).\n"),
        ("  # The copy's own time, as stamp_copy gave workers/AiReplyWorker.php (COPY_MARK, a file 5.18.108 changes):\n",
         "  # The copy's own time, as stamp_copy gave workers/AiReplyWorker.php (COPY_MARK, a file 5.18.109 changes):\n"),
        ("after a rollback the 11 that 5.18.108 adds are left on disk", f"after a rollback the {n_a} that 5.18.109 adds are left on disk"),
    ], why="copy mark")
    doc.must(f'COPY_MARK="{COPY_MARK}"\n', 1)
    doc.must("(COPY_MARK since 5.18.108; 5.18.107 and 5.18.106 off cron/followup_send.php,", 1, why="the rollback's history comment, true still")
    doc.must('utc_of "$COPY_AT";; esac ) — R19 judges from it"', 1)
    doc.mustnot("R19 and V4 judge from it")
    doc.mustnot("which R19 and V4\n  # read;")
    doc.mustnot("a file 5.18.108 changes):")

    # ── the copy window, closed (root docs/81 §R.6.6; the review of cut 2: CRIT-1, TEXT-TRUTH-07) ──
    # deploy-hybrid.sh's tar writes file by file; cut 2 loads lib/BalanceSign.php at the top of four files it changes,
    # one of them on the API router's path. cw_place puts the lib classes 5.18.109 adds in place first, each by its
    # pinned sha256; V4 stays strict and its comment names the window. Every fact either text states is read off Git.
    if sorted(f for f in added if f.startswith("lib/") and f.endswith(".php")) != sorted(LIB_ADDED) \
            or len(LIB_ADDED) not in CW_WORDS or len(CW_TOP) not in CW_WORDS:
        raise SystemExit("PART A: the lib classes 5.18.109 adds are not LIB_ADDED's — cw_place would place others")
    cls_rx = "|".join(re.escape(f.split("/")[-1]) for f in LIB_ADDED)
    top_rx = re.compile(r"^(?:require|include)(?:_once)?\b[^\n]*/(" + cls_rx + r")'")
    any_rx = re.compile(r"\b(?:require|include)(?:_once)?\b[^;\n]*/(?:" + cls_rx + r")'")
    cls_files = [f.split("/")[-1] for f in LIB_ADDED]
    cw_tops, cw_later, cw_other = [], [], []
    for f in rt_c:
        if not f.endswith(".php"):
            continue
        for ln in git(repo, "show", f"{pin}:{plugin}/{f}").decode().split("\n"):
            m = top_rx.match(ln)
            if m:
                cw_tops.append((f, m.group(1)))
            elif any_rx.search(ln):
                cw_later.append(f)
            elif any(c in ln or f"'{c[:-4]}'" in ln or f'"{c[:-4]}"' in ln for c in cls_files):
                cw_other.append(f)   # named in a form neither reader reads (another quote, a split line, a list of
                                     # class names a loop requires): refused
    if sorted(cw_tops) != sorted((f, "BalanceSign.php") for f in CW_TOP) or not cw_later or cw_other:
        raise SystemExit(f"PART A: the runtime files 5.18.109 changes that load an added class unconditionally at their top are "
                         f"{sorted(cw_tops)}, not CW_TOP's four, each lib/BalanceSign.php once, or none loads one later in "
                         f"its code, or {sorted(set(cw_other))} name one in a form these readers do not read — the copy "
                         "window's comments would be wrong")
    for f in CW_TOP:
        if f not in changed or "BalanceSign" in git(repo, "show", f"{base}:{plugin}/{f}").decode():
            raise SystemExit(f"PART A: {f} is not a file 5.18.109 changes, or names BalanceSign at {base[:7]} already")
    rl = git(repo, "show", f"{pin}:{plugin}/{CW_ROUTER[0]}").decode().split("\n")
    if rl.count(CW_ROUTER[1]) != 1 or rl.count(CW_ROUTER[2]) != 1 or rl.index(CW_ROUTER[1]) > rl.index(CW_ROUTER[2]):
        raise SystemExit("PART A: the pin's API router does not require includes/api/api_whatsapp.php once, after its "
                         "sign-in guard")
    dh = git(repo, "show", f"{pin}:{CW_DH[0]}").decode()
    dh_at = [dh.find(x) for x in CW_DH[1]]
    if any(dh.count(x) != 1 for x in CW_DH[1]) or dh_at != sorted(dh_at) or dh.count(f'PLUGIN="{plugin}"\n') != 1:
        raise SystemExit("PART A: the pin's scripts/deploy-hybrid.sh does not copy $REPO/$PLUGIN into the plugin's folder "
                         "with one tar, keeping the destination's owner — cw_place would not copy as it does")
    doc.must(f'PLUGIN="{plugin}"\n', 1, why="the copy window: the script's plugin is deploy-hybrid.sh's")
    doc.must(CW_DH[1][1] + "\n", 1, why="the copy window: the script's destination is deploy-hybrid.sh's")
    doc.must(CW_GATE, 1, why="the copy window: a deploy goes on only over live 3767406, as cw_place's stop says")
    r = subprocess.run(["git", "-C", repo, "grep", "-l", "-E", "-e", r"(glob|scandir)\([^)]*lib", base, "--", plugin,
                        f":(exclude){plugin}/tests"], capture_output=True)
    if r.returncode != 1 or r.stdout.strip():
        raise SystemExit(f"PART A: a file {base[:7]} tracks reads lib/ by a glob: {r.stdout.decode()[:200]}")
    cw_fn = CW_FN.replace("@N@", str(len(LIB_ADDED)))
    if "@N@" in cw_fn or cw_fn.count("\n}\n") != 1 or not cw_fn.endswith("\n}\n"):
        raise SystemExit("PART A: cw_place is not one function, its count filled")
    cw_marks = []
    for p in CW_MARK_PREFIXES:
        ls = [l for l in cw_fn.split("\n") if l.startswith(p)]
        if len(ls) != 1:
            raise SystemExit(f"PART A: cw_place's line {p!r} is not there once")
        cw_marks.append(ls[0] + "\n")
    if [cw_fn.index(m) for m in cw_marks] != sorted(cw_fn.index(m) for m in cw_marks):
        raise SystemExit("PART A: cw_place's lines are not in their order")
    four, three = CW_WORDS[len(CW_TOP)], CW_WORDS[len(LIB_ADDED)]
    cw_c = wrap(
        "5.18.109 (root docs/81 §R.6.6; the review of cut 2): the copy window, closed rather than accepted. "
        "deploy-hybrid.sh's tar writes the pin file by file, in the order the checkout's folders list them, and of the "
        f"files 5.18.109 changes {four} load lib/BalanceSign.php unconditionally at their top: {CW_TOP[0]}, which the API "
        f"router ({CW_ROUTER[0]}) requires after its sign-in guard, {CW_TOP[1]}, {CW_TOP[2]} and {CW_TOP[3]}; others "
        "load the classes 5.18.109 adds later in their code. One written before the class it needs would fail each "
        "request that reaches it until the class lands, and V4 would then fail a correct deploy. So cw_place puts the "
        f"{three} lib classes 5.18.109 adds in place first, alone: by deploy-hybrid.sh's own tar, with the destination's "
        "owner as deploy-hybrid.sh gives it, each read by its pinned sha256 (PIN_SHA256S) in the checkout before and as "
        f"installed after. No file {base[:7]} tracks names one (QC-RB1, BR1) or reads lib/ by a glob, so until the copy "
        "they change nothing that runs. A failure stops here, before deploy-hybrid.sh, with the checkout put back: only "
        "what was placed of the classes stays, and the next deploy's copy replaces it. The derivation reads each of these "
        "facts off Git (partA).", "# ")
    st_l = [l for l in doc.t.split("\n") if l.startswith("stamp_copy() { ")]
    if len(st_l) != 1:
        raise SystemExit("PART A: stamp_copy is not defined on one line, once")
    doc.sub(st_l[0] + "\n", st_l[0] + "\n\n" + cw_c + "\n" + cw_fn, why="the copy window: cw_place, after stamp_copy")
    doc.sub(CW_CO + CW_COPY, CW_CO + CW_CALL + "\n" + CW_COPY, why="the copy window: cw_place right before deploy-hybrid.sh")
    cw_v4 = wrap(
        "does — never by more of its text. No fatal is known in 5.18.95 or in 5.18.96, and any fatal fails, after a "
        "rollback too. One window was known, and is closed rather than accepted (root docs/81 §R.6.6): deploy-hybrid.sh's "
        f"tar writes file by file, and {four} files 5.18.109 changes load lib/BalanceSign.php unconditionally at their "
        f"top, {CW_TOP[0]} among them, which the API router requires after its sign-in guard; one written before that "
        "class would fail each request that reaches it until the class lands. cw_place (stage B) puts the lib classes "
        "5.18.109 adds in place first, each by its pinned sha256, so no file the copy brings can require a class that "
        "has not landed, and V4 stays strict. It does not cover a changed file that calls a new method of another "
        "changed file not yet copied (root docs/81 §R.6.6, open).", "# ") + "\n"
    doc.sub(CW_V4_OLD, cw_v4, why="V4's comment: the copy window named, and closed")
    for s in (cw_c + "\n" + cw_fn, CW_CO + CW_CALL + "\n" + CW_COPY, cw_v4, CW_V4_BAD):
        doc.must(s, 1, why="the copy window as written")
    doc.mustnot("so none is expected from a run that")
    ctx.update(cw={"call": CW_CALL, "co": CW_CO, "copy": CW_COPY, "marks": tuple(cw_marks),
                   "dest": cw_marks[5].rstrip("\n"), "v4": cw_v4, "v4_bad": CW_V4_BAD})
    # BR1's two texts on the files 5.18.109 adds found on disk: since cw_place they can also be what a deploy the copy
    # window stopped placed (some or all of the lib classes; its NO-GO says the next run's BR1 counts them). 5.18.108's
    # words named a rollback alone, which would be untrue after such a stop (the review of round 4, CW-R1).
    for old, new in BR1_CW:
        doc.sub(old, new, why="BR1's words: a rollback, or a deploy the copy window stopped")

    # ── QC-RB1: the words are the basenames of the files 5.18.109 adds; the control is the pin's layer file (RD4) ──
    bases = sorted(re.sub(r"\.(php|sql)$", "", f.split("/")[-1]) for f in added)
    if len(set(bases)) != len(bases):
        raise SystemExit("PART A: two added files share a basename")
    words = bases
    if len(words) != N_ADDED_109 or any(not re.fullmatch(r"[A-Za-z0-9_]+", w) for w in words) \
            or any(o != w and o in w for o in words for w in words):
        raise SystemExit(f"PART A: QC-RB1's words are not {N_ADDED_109} distinct names, none part of another: {words}")
    args = ["git", "-C", repo, "grep", "-l", "-F"]
    for w in words:
        args += ["-e", w]
    r = subprocess.run(args + [base, "--", plugin], capture_output=True)
    if r.returncode != 1 or r.stdout.strip():
        raise SystemExit(f"PART A: 3767406 already names a word of QC-RB1's, or git grep failed: {r.stdout.decode()[:200]}")
    if QC_CONTROL not in added:
        raise SystemExit(f"PART A: QC-RB1's control {QC_CONTROL} is not a file 5.18.109 adds (its sha256 is pinned through PIN_SHA256S)")
    ctl_text = git(repo, "show", f"{pin}:{plugin}/{QC_CONTROL}").decode()
    ctl_n = sum(1 for ln in ctl_text.split("\n") if any(w in ln for w in words))
    if ctl_n < len(words) or any(w not in ctl_text for w in words):
        raise SystemExit("PART A: QC-RB1's control does not name each of its words")
    # what reaches the added files at 3767406 — naming is not reaching: the quote_followup runner loads the new sections by
    # glob (tests only), 3767406's MigrationRunner globs migrations/*.sql (093 is applied by it at its first boot when
    # absent — a rollback before the copy's first boot — and passed over once applied), and no 3767406 file requires one of
    # the three lib classes (the sweep above: no 3767406 file names one)
    for f, globs in QC_TEST_GLOBS.items():
        gl = git(repo, "show", f"{base}:{plugin}/{f}").decode().split("\n")
        if any(gl.count(g) != 1 for g in globs) or f not in kept_all:
            raise SystemExit(f"PART A: 3767406's {f} does not load its section folder by the expected globs, or is not kept")
    mr = git(repo, "show", f"{base}:{plugin}/{QC_MIG_GLOB[0]}").decode().split("\n")
    if mr.count(QC_MIG_GLOB[1]) != 1 or QC_MIG_GLOB[0] not in kept_all:
        raise SystemExit("PART A: 3767406's MigrationRunner does not glob migrations/*.sql, or is not kept")
    test_added = [f for f in added if f.startswith("tests/")]
    for f in test_added:
        b = f.split("/")[-1]
        if f.startswith("tests/quote_followup/") and not (re.fullmatch(r"[A-Z]{1,2}_[a-z0-9_]+\.php", b)
                                                          or re.fullmatch(r"mutants_[A-Z]{1,2}\.php", b)):
            raise SystemExit(f"PART A: {f} is not reached by the runner's two globs")
        if not (f.startswith("tests/quote_followup/") or f.startswith("tests/fixtures/") or f in TOP_TESTS_ADDED):
            raise SystemExit(f"PART A: {f} is a test outside quote_followup/ and fixtures/ — the reach note would be wrong")
    if sorted(f for f in test_added if f.startswith("tests/test_")) != sorted(TOP_TESTS_ADDED) \
            or any(not re.fullmatch(r"tests/test_[a-z0-9_]+\.php", f) for f in TOP_TESTS_ADDED):
        raise SystemExit("PART A: the added top-level tests are not TOP_TESTS_ADDED, or one is not a test_*.php")
    if git(repo, "show", f"{base}:{plugin}/{RUN_SH_GLOB[0]}").decode().split("\n").count(RUN_SH_GLOB[1]) != 1:
        raise SystemExit("PART A: 3767406's tests/run.sh does not glob test_*.php once — the reach note would be wrong")
    # "alone" (partT's BASE_DIFFERS note; review DERIVATION-6): of every wildcard in the code of 3767406 and of the
    # files 5.18.109 adds — what a rollback leaves on disk — only tests/run.sh's can match an added top-level test. Its
    # controls: the quote_followup runner's own glob found, alone, for a new section by its __DIR__ folder, and
    # GLOB_REACH_CONTROLS' planted lines, each judged as planted
    texts = code_texts(repo, base, plugin)
    texts.update({f: git(repo, "show", f"{pin}:{plugin}/{f}").decode() for f in added if re.search(r"\.(php|sh)$", f)})
    qr = "tests/test_quote_followup.php"
    qf = [f for f in added if re.fullmatch(r"tests/quote_followup/[A-Z]{1,2}_[a-z0-9_]+\.php", f)]
    if not qf or qr not in texts or RUN_SH_GLOB[0] not in texts:
        raise SystemExit("PART A: glob_reach's control has no new quote_followup section, or a runner is not read")
    reach = glob_reach(texts, TOP_TESTS_ADDED + qf[:1])
    rs_no = texts[RUN_SH_GLOB[0]].split("\n").index(RUN_SH_GLOB[1]) + 1
    if any(reach[f] != [(RUN_SH_GLOB[0], rs_no)] for f in TOP_TESTS_ADDED):
        raise SystemExit(f"PART A: a wildcard other than tests/run.sh's can reach an added top-level test, or that one does "
                         f"not: {[(f, reach[f]) for f in TOP_TESTS_ADDED]}")
    if reach[qf[0]] != [(qr, texts[qr].split("\n").index(QC_TEST_GLOBS[qr][0]) + 1)]:
        raise SystemExit(f"PART A: glob_reach does not find the quote_followup runner's glob alone for {qf[0]} (its "
                         f"control): {reach[qf[0]]}")
    for planted, want in GLOB_REACH_CONTROLS:
        if [h[0] for h in glob_reach(planted, TOP_TESTS_ADDED[:1])[TOP_TESTS_ADDED[0]]] != want:
            raise SystemExit(f"PART A: glob_reach misjudges its planted control {sorted(planted)} (it should name {want})")
    ctx.update(top_test_reach={f: [h[0] for h in reach[f]] for f in TOP_TESTS_ADDED})
    r = subprocess.run(["git", "-C", repo, "grep", "-l", "-E", "-e", "quote_followup/|catalogue_direct/", base, "--",
                        f"{plugin}/*.php", f":(exclude){plugin}/tests"], capture_output=True)
    if r.returncode != 1 or r.stdout.strip():
        raise SystemExit(f"PART A: a runtime file of 3767406 names a test section folder: {r.stdout.decode()[:200]}")
    for f in (const(doc, "T1_TEST"), const(doc, "T4_TEST")):
        if f in d109:
            raise SystemExit(f"PART A: the server-run test {f} is in 5.18.109's delta")
        t1 = git(repo, "show", f"{base}:{plugin}/{f}").decode()
        if "quote_followup" in t1 or "catalogue_direct" in t1 or "r109_revert" in t1 or "fw_prompt" in t1:
            raise SystemExit(f"PART A: the server-run test {f} names a 5.18.109 test folder or file")
    ctx.update(qc_rb1_words=words, qc_rb1_ctl=ctl_n, qc_rb1_control=QC_CONTROL)
    new_block = (
        wrap(f"QC-RB1 — carried from 5.18.103, re-pointed to 5.18.109 (root docs/81 §R.6 RD4): no file {base[:7]} tracks names "
             f"what 5.18.109 adds and leaves. 5.18.109 adds {n_a} files — {len(test_added)} tests, three lib classes and "
             f"{MIG_ADDED} — and they stay on disk (deploy-hybrid.sh never deletes; counted above). The words are their "
             "basenames, read off Git by the derivation (derive109.py, partA); none names a "
             f"{base[:7]} file and none is part of another, so none is qualified; the derivation also asserts that no file "
             f"{base[:7]} tracks names one. One reader for every file (qc_rb1_n, as text, from its input): every file "
             f"{base[:7]} tracks under the plugin, data/ aside, as installed, must name none — a tracked file missing on disk "
             "fails, so the sweep never passes over a file it did not read — beside its control, the pin's "
             f"{QC_CONTROL} from Git (its sha256 pinned in PIN_SHA256S), which names them on its pinned count of lines "
             f"({ctl_n}). Fixed words and counts only. Naming is not reaching: 093 is reached by {base[:7]}'s MigrationRunner "
             "glob (migrations/*.sql), passed over once applied, and applied by it if absent at a rollback (RVC-14); the new "
             f"test sections are reached by {base[:7]}'s test glob (tests/test_quote_followup.php), and "
             f"{', '.join(TOP_TESTS_ADDED)} by {base[:7]}'s {RUN_SH_GLOB[0]} glob (test_*.php) — "
             f"tests only; the three lib classes are required by no file of {base[:7]}'s (the sweep shows none names one); no "
             "server-run test (T1, T4) names a 5.18.109 test file (the derivation asserts these from Git), and the ok line "
             "says so.", "# ") + "\n"
        "QC_RB1_WORDS=\"$(cat <<'WORDS'\n" + "\n".join(words) + "\nWORDS\n)\"\n"
        "QC_RB1_E=(); while IFS= read -r qr1_w; do [ -n \"$qr1_w\" ] && QC_RB1_E+=(-e \"$qr1_w\"); done <<< \"$QC_RB1_WORDS\"\n"
        "qc_rb1_n() { grep -cF \"${QC_RB1_E[@]}\" 2>/dev/null || true; }   # qc_rb1_n <INPUT — the lines of INPUT naming any of the words, or nothing when INPUT could not be read: one reader, pin and installed\n"
        "QCRB1_BAD=\"\"; QCRB1_SW_N=0; QCRB1_SW_HIT=0; QCRB1_SW_MISS=0\n"
        f"[ \"${{#QC_RB1_E[@]}}\" = \"{2 * len(words)}\" ] || QCRB1_BAD=\"$QCRB1_BAD words:$(( ${{#QC_RB1_E[@]}} / 2 ))/{len(words)}\"\n"
        f"qr1_ctl=\"$(git -C \"$REPO\" show \"$EXPECTED_PLUGIN_COMMIT:$PLUGIN/{QC_CONTROL}\" 2>/dev/null | qc_rb1_n)\"\n"
        "case \"$qr1_ctl\" in\n"
        f"  {ctl_n})\n"
        "    while IFS= read -r -d '' qr1_rel; do\n"
        "      qr1_rel=\"${qr1_rel#\"$PLUGIN\"/}\"\n"
        "      case \"$qr1_rel\" in data/*) continue ;; esac\n"
        "      QCRB1_SW_N=$((QCRB1_SW_N + 1))\n"
        "      if [ ! -f \"$DEST/$qr1_rel\" ]; then QCRB1_SW_MISS=$((QCRB1_SW_MISS + 1)); [ \"$QCRB1_SW_MISS\" -gt 5 ] || QCRB1_BAD=\"$QCRB1_BAD $qr1_rel:missing\"; continue; fi\n"
        "      qr1_in=\"$(qc_rb1_n <\"$DEST/$qr1_rel\")\"\n"
        "      [ \"$qr1_in\" = \"0\" ] || { QCRB1_SW_HIT=$((QCRB1_SW_HIT + 1)); [ \"$QCRB1_SW_HIT\" -gt 5 ] || QCRB1_BAD=\"$QCRB1_BAD $qr1_rel:names-a-word×${qr1_in:-?}\"; }\n"
        "    done < <(git -C \"$REPO\" ls-tree -r -z --name-only \"$BASELINE_COMMIT\" -- \"$PLUGIN\" 2>/dev/null)\n"
        "    [ \"$QCRB1_SW_N\" -gt 0 ] || QCRB1_BAD=\"$QCRB1_BAD sweep:no-file-of-$BASELINE_COMMIT-listed\"\n"
        "    [ \"$QCRB1_SW_HIT\" -le 5 ] || QCRB1_BAD=\"$QCRB1_BAD sweep:$QCRB1_SW_HIT-files-name-one-in-all\"\n"
        "    [ \"$QCRB1_SW_MISS\" -le 5 ] || QCRB1_BAD=\"$QCRB1_BAD sweep:$QCRB1_SW_MISS-files-missing-in-all\" ;;\n"
        f"  *) QCRB1_BAD=\"$QCRB1_BAD sweep(the-control:the-pin-{QC_CONTROL}-reads-${{qr1_ctl:-?}}-not-{ctl_n})\" ;;\n"
        "esac\n"
        "if [ -z \"$QCRB1_BAD\" ]; then ok \"QC-RB1 no file $BASELINE_COMMIT tracks names one of the files $EXPECTED_VERSION adds and leaves on disk: none of the $QCRB1_SW_N files $BASELINE_COMMIT tracks, as installed, names one of its $(printf '%s\\n' \"$QC_RB1_WORDS\" | grep -c .) words (the basenames of its three lib classes, migration 093 and its tests), each read as text — beside the control, the pin's "
        f"{QC_CONTROL}, which names them on its pinned count of lines. A note: 093 is reached by $BASELINE_COMMIT's MigrationRunner glob, and applied by it if absent at a rollback; $BASELINE_COMMIT's test runner (tests/test_quote_followup.php) loads the new test sections by glob, and {', '.join(TOP_TESTS_ADDED)} is reached by $BASELINE_COMMIT's {RUN_SH_GLOB[0]} glob (test_*.php) — tests only; the three lib classes are required by no file of $BASELINE_COMMIT's; and no server-run test (T1, T4) names a 5.18.109 test file\"\n"
        "else bad \"QC-RB1 $BASELINE_VERSION's installed code names what $EXPECTED_VERSION leaves, or its readers could not see the release:$QCRB1_BAD — the rollback leaves the files $EXPECTED_VERSION adds in place, so nothing installed may name them. Send the log file\"; fi\n")
    doc.between("# QC-RB1 — carried from 5.18.103, re-pointed to 5.18.108 (root docs/77 §QF.15.1): no file 771a3c1 tracks names what\n",
                "# The quoting records, as they are: quote_refused* on applications,",
                new_block + "# The quoting records, as they are: quote_refused* on applications,", keep_ends=False, why="QC-RB1")
    doc.must(new_block, 1, why="QC-RB1 as written")
    okl = [l for l in new_block.split("\n") if l.startswith('if [ -z "$QCRB1_BAD" ]; then ok "QC-RB1 ')]
    if len(okl) != 1 or any(okl[0].count(f"{f} is reached by $BASELINE_COMMIT's {RUN_SH_GLOB[0]} glob (test_*.php)") != 1
                            for f in TOP_TESTS_ADDED):
        raise SystemExit("PART A: QC-RB1's ok line does not say once what reaches each added top-level test, as its "
                         "comment says it does (review RUNTIME-B-2)")
    doc.mustnot("tests/fixtures/r108_revert.php from Git, which names them")
    doc.mustnot("r108_revert\nWORDS")
    doc.mustnot("5.18.108 test file")
    doc.mustnot("adds no migration; no server-run test")

    # ── the constants' comments that name a release ──
    doc.subs([
        ("a file 5.18.97 through 5.18.108 do not change (R6, R23.6, RB)", "a file 5.18.97 through 5.18.109 do not change (R6, R23.6, RB)"),
        ("command with its own log: kept by 5.18.100 through 5.18.108, before the deploy, while the release before this one is live.",
         "command with its own log: kept by 5.18.100 through 5.18.109, before the deploy, while the release before this one is live."),
        ("# copied by the backup (5.18.95's rule, kept). 5.18.108 changes nothing of it and reads nothing of it.",
         "# copied by the backup (5.18.95's rule, kept). 5.18.109 changes nothing of it and reads nothing of it."),
        ("# — a regression since 5.18.96; 5.18.108 changes none of their files (public.php is 5.18.107's, with its tab and\n",
         "# — a regression since 5.18.96; 5.18.109 changes none of their files (public.php is 5.18.107's, with its tab and\n"),
        # V4's comment: 5.18.108's V4 found no fatal (root docs/07, 18 Dec)
        ("# V4: every fatal since the deploy started fails, as in 5.18.95 — none is known in 5.18.98 through 5.18.107.\n",
         "# V4: every fatal since the deploy started fails, as in 5.18.95 — none is known in 5.18.98 through 5.18.108.\n"),
    ], why="constants comments")
    doc.must("# permission maps, kept by its sha256) —\n"
             "# and must leave every one of them in place: the photo\n", 1, why="A22's comment reads on")
    doc.mustnot("5.18.107 changes public.php only in its tab and permission maps")
