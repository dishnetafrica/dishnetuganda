# Part Z — rules over the whole result, last of the parts (root docs/77 §QF.15; 5.18.107's partZ, root docs/76 §T.8,
# carried where its subject survives, re-pointed). No edit: Z1–Z24 over the whole text, every failure reported together,
# then weakened copies of the result, each refused by its own rule alone and for its own reason (a message of that rule
# names it); every rule has at least one. Its constants are checked against what the parts before it hand over: partH's
# title, steps and headings (ctx h_*), partMG's retired names (mg108), partR's interim prefix (qf_interim_sha) and
# partDV's display variables.
#   Z1  the switch tool: show, --check and doctor only through qf_tool; $QF_WRAPPER and the tool's verbs only on echo
#       lines (and in QF_RESTORE_CMD's top-level assignment, which holds neither).
#   Z2  set_config with --key in code: Q-CA6's throwaway run and owner_cmds' six assignments alone — Part QF's on and off
#       pairs and the two repairs (root docs/77 §QF.15.3 QD14, QD24).
#   Z3  the rollback: rb_pre108 called once, just before ROLLBACK is typed; the prompt says nothing is written, beside
#       RB_PRE_SAY's reading; rb108 from V1 and RB alone; RB_NOTHING initialised once and set once; --rollback in its
#       order (QD16). 5.18.107's rb_pre107 and rb107 nowhere; RB107 once, as "RB107 as RB108" on the summary's names line.
#   Z4  no writer (§QF.15.4): no saveOverrides or writeKycFile in code; the one ->save( is SLR_PHP's throwaway store.
#   Z5  retired names in code: 5.18.104's to 5.18.106's machinery, and 5.18.107's that 5.18.108 retires — 092's first
#       apply (QD5), the drain and the K, Q and W.1 commands (QD15), v9's constant (QD17), ME_PHP's log half (QD20).
#   Z6  --clear-switches: the parser's label and its refusal on the next line, exit 64.
#   Z7  every code of 5.18.108's own and of 5.18.105's carried is printed by some check; the retired ones are not (RB107
#       only named as renamed); the summary's names line once, naming only 5.18.108's own.
#   Z8  no text says the masked lines write numbers again (5.18.105's D3, carried).
#   Z9  no judged grep reads a pipe; the here-strings 5.18.105 introduced stay (28 at 5.18.108: two of 092's and the
#       drain's went with their checks).
#   Z10 no slot left.
#   Z11 NOT YET: ME-CA1's alone (notyet called once, in me_say); the summary PASSED, NOT YET, FAILED in order, the NOT
#       YET branch printing --after-only alone; exit status 3.
#   Z12 ME-CA1's NOT ESTABLISHED a note (twice); ME-CA1 has a FAIL.
#   Z13 stage R: mg_after, qf_after, lm_after, me_ca1, qf_on, in order, each called once.
#   Z14 identity: the title, branch and run folder 5.18.108's (/root/dnb-5.18.108); a previous release's folder only as
#       its state file, a previous branch only as "release/5.18.107 (771a3c1)", no deploy script named but this one;
#       bf29cbd nowhere; 994d660 in code only as LM_CONTROL_COMMIT; 7835906 nowhere in code, printed only as the report
#       wrapper's pin; and every 5.18.107 is history, counted by kind (HIST) — the header, a comment line, a code line's
#       trailing comment, printed text — or BASELINE_VERSION's one value, never anything else in code.
#   Z15 printed commands: never two with no text between, in the header and the summary; the rollback's after the verdict.
#   Z16 the summary's obligations: §QF.16 step 5's two commands (quote_fees_enabled, then connection_quote_full_enabled)
#       once each, in order, after a PASSED --after-only alone (QD24); after the verdict, the owner's steps, ECO Bank's
#       block, the rollback, the put-back by hand, in order; check it prints --after-only twice before the --check; the
#       read-only readings and the wording's save named in plain text, never as a printed command, and
#       scripts/tax-wording-restore.sh only as the restore never to run (QD24, QD25).
#   Z17 the parts' texts that pin 5.18.108's reading of the carried ones (partT's and partH's), and none of the old.
#   Z18 names and wordings that do not survive, read with every echo continuation joined, so a phrase split across two
#       echo lines is seen whole — among them the four wordings earlier parts' checks left to this part.
#   Z19 an apostrophe in a ${NAME:-word} default only paired and with no $ between a pair (bash 5.2 reads a quote there).
#   Z20 the named display variables (partDV): each assigned once, and expanded only on a line that prints it.
#   Z21 092's first-apply paths gone (QD4, QD5; MAP partMG "Added"): no mig092=0 accepted (MG-G1's one absent reading
#       stops, NO-GO), no applied rule or sixth argument in db_judge, no one-row _schema_checks acceptance in
#       lk_rows_judge, no mgledger, no MG_CA2_SEEN.
#   Z22 Part QF's off pair and its repair in set_config's order (QD14): connection_quote_full_enabled first, then
#       quote_fees_enabled, at every printing site and in the put-back paragraph's key loop; the summary's pair before
#       the rollback command.
#   Z23 nothing private written in (QD24, §QF.16, the header's log rule): no name of the pin's catalogue more often than
#       5.18.107's script carried it (its fees and its kits' plans: never), no §QF.16 amount, no number of four or more
#       digits, e-mail address or capitalised word that 5.18.107's script did not carry (beyond NEW_WORDS, measured; and
#       beyond the pin's own short commit id, which Git gives and which can be all digits — cut 3's `3767406` is), no
#       credential assigned, never the merchant id's key; the owner's steps carry no run of four digits and no UGX. Every
#       name and amount is read from Git (the pin's catalogue; root docs/77 at the development HEAD), never typed here,
#       and no message shows one.
#   Z24 uCRM only through the GET-only wrapper (§QF.15.4: the script changes nothing in uCRM): DnbGetOnly refuses every
#       write; every CrmApiClient is wrapped at once, or read for its base URL alone.
import json, re
from d108lib import git

DISPLAY = re.compile(r'^\s*(?:echo|ok|bad|note|stop|hdr|notyet)\b')
SAYS = re.compile(r'\b(?:ok|bad|note|stop|echo|warn|notyet)\s+"')
SAID = re.compile(r'\b(?:ok|bad|note|stop|echo|warn|notyet|hdr)\s+"')   # printed text (Z14's history)
TRAIL = re.compile(r"\s{2,}(?:#|//) ")                                    # a code line's trailing comment
CMD = re.compile(r'\becho "      \S')       # a printed command: six spaces, then the command
TXT = re.compile(r'\becho "\s*[^\s"]')       # a printed line with text
HCMD = re.compile(r"#   (?:cd |\( umask )")  # a command in the header
QUIET = re.compile(r"(?<!\|)\|\s*grep\s+(?:-[A-Za-z]+\s+)*-[A-Za-z]*q")
HERE = "  if grep -q '^== sales follow-up report (READ-ONLY)' <<<\"$o\"; then"
PIPE = "  if printf '%s\\n' \"$o\" | grep -q '^== sales follow-up report (READ-ONLY)'; then"
HS_MIN = 28
PASSED = 'if [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]; then echo; echo "  $EXPECTED_VERSION ($MODE): PASSED.'
NY_ELIF = '\nelif [ "$FAIL" = "0" ]; then\n'
FAILED = '\nelse echo; echo "  $EXPECTED_VERSION ($MODE): $FAIL FAILED'
OWN_IF = 'if [ "$MODE" = "after" ] && [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ]; then\n'
ECO_IF = 'if [ "$MODE" != "rollback" ] && [ "$FAIL" = "0" ] && [ "$NOT_YET" = "0" ] && [ -n "${V3J_WBB:-}" ]; then\n'
AFTER = '  echo "      $AFTER_CMD"'
QCHECK = '  echo "      $QCHECK_CMD"'
ROLLBACK = '  echo "      $ROLLBACK_CMD"'
PUTBACK = '  printf \'%s\\n\' "$(pb_para sum)"\n  echo "      $PUTBACK_CMD"'
STAGE_R = ('\nmg_after "$(icode_build icode-mg "$EXPECTED_PLUGIN_COMMIT" 2>/dev/null || true)"   #', '\nqf_after "${ICODE_R:-}"\n',
           "\nlm_after   # LM-CA1", "\nme_ca1\n", '\n  qf_on "${ICODE_R:-}"\n')
# partH's (ctx h_title, h_steps, h_own, h_owner_head; apply() asserts them equal)
TITLE = "# deploy-5.18.108.sh — "
STEPS = ('  echo "      $QF_FEES_ON_CMD"', '  echo "      $QF_FULL_ON_CMD"')
OWN_CHECKS = "5.18.108'S OWN CHECKS (root docs/77 §QF.15)."
OWNER_HEAD = "  echo \"  the owner's steps root docs/77 §QF.16 — "
OWN_SCRIPTS = ("part-e-readings.sh", "dnb-ai-check.sh", "qf-wording-switch-on.sh", "tax-wording-restore.sh")   # QD24, QD25
NOTYET_CALL = 'notyet "ME-CA1 NOT YET — $why$w; $c; run it again after $ME_NY_AT"'
V1_RB = '        if [ "$QCV1_RB" = "ok" ]; then rb108   # RB108'
PROMPT_SAYS = ("nothing written, every switch of the sales follow-up kept as it is", '"${RB_PRE_SAY:-the Part QF switches not read}"')
# the names line's first line since the derivation's review (F4): 5.18.108's own two codes, the archived plans (QD18)
NAMES_LINE = ('echo "  names             SA-G1 and SA-CA1 are $EXPECTED_VERSION\'s own, the archived plans at stage A and after the '
              'copy"')
# partDV's (apply() asserts DISPLAY_VARS equal to partDV.DISPLAY_VARS)
DISPLAY_VARS = ("QF_RESTORE_CMD", "QF_FULL_OFF_CMD", "QF_FEES_OFF_CMD", "QF_FEES_ON_CMD", "QF_FULL_ON_CMD",
                "QF_FULL_REPAIR_CMD", "QF_FEES_REPAIR_CMD")
TOP_DV = ('QF_RESTORE_CMD="cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)"',)
SC_RUN = re.compile(r'set_config\.php(?:\\?")?\s+--key\b')
OWNER_SET = re.compile(r'\s*(?:QF_FULL_OFF_CMD|QF_FEES_OFF_CMD|QF_FEES_ON_CMD|QF_FULL_ON_CMD)="docker exec -u \$DB_OWNER ')
REPAIR_SET = re.compile(r'\s*(?:QF_FULL_REPAIR_CMD|QF_FEES_REPAIR_CMD)="git -C \$REPO archive \$EXPECTED_PLUGIN_COMMIT ')
CODE_RETIRED = ("qf_rb1", "qf_clear_and_baseline", "qf_byhand", "CLEAR_SWITCHES", "QF_RB1_START", "db_mig104", "QF_G4",
                "QF_CLEAR", "ac_rb_pre", "ac_rb1", "of_rb1", "vn_rb1", "AC_RB_ADMINS", "F_QG1", "off all", "owner_set_cmd",
                "as_rb1", "as_owner_cmd", "as_owner_text", "as_back_on", "as_after_verdict", "as_para", "as_show", "as_read",
                "as_u5", "uj_stage", "uj_after", "uj_on", "uj_fe_g1", "uj_judgeable", "uj_gate_a", "uj_u4", "cs_check",
                "cs_found", "cs_has", "UJ_A", "UJ_ON_GATE", "UJ_NY_SAY", "UJ_NY_AT", "AS_RB0_SAY", "AS_RB2_EFF", "rb_pre105",
                "rb105",
                # 5.18.107's, retired by 5.18.108: 092's first apply (partMG; mgledger and MG_CA2_SEEN are Z21's), the
                # drain and the K, Q and W.1 commands (partR, partDV), v9's constant and sa_bd (partSA), ME_PHP (partME)
                "neg092", "QF_G2_NEG092", "MG_WAIT", "MG_CA1_R", "MG_CA2_R", "db_mig107", "lk_mg_g1", "MIG107_STMTS",
                "MIG107_BAD", "MIG107_SEEN", "MIG107_SCB", "MIG107_SC2", "MIG107_NX", "rb_x_say", "RBSW_PHP", "rb_switch",
                "rb_drain", "rb_bd_say", "rb_bd_ids", "rb_bd_zero", "rb_bd_staff", "pb_ready", "PB_SW", "PB_BD", "PB_AT",
                "RB_DRAIN", "BD_A", "BD_OFF_CMD", "BD_DRAIN_CMD", "W1_ON_CMD", "K_OFF_CMD", "Q_OFF_CMD", "K_ON_CMD",
                "Q_ON_CMD", "sa_bd", "SA_TXT_V9", "ME_PHP", "me_php", "me_log", "ME_LOG", "ME_LOG_ERR", "ME_LOG_WHY")
Z5_RX = re.compile(r"(?<![\w-])(" + "|".join(re.escape(s) for s in CODE_RETIRED) + r")(?![\w])")
RETIRED_CODES = ("QF-G4", "QF-RB1", "QF-RB2", "QF-RB3", "VN-RB1", "VN-RB2", "VN-RB3", "VN-RB4", "VN-RB6", "OF-RB1", "AC-RB1",
                 "MG-CA2", "RB-X", "RB107")
RENAMED = {"RB107": "RB108"}   # named only as renamed (the names line's "RB107 as RB108")
NEW_CODES = ("MG-G1 MG-CA1 NA-G1 NA-CA1 NS-G1 NS-B1 SA SA-G1 SA-CA1 ME-CA1 ME-CA2 RB108 LK-G1 LK-B1 LK-CA1 LK-CA2 LK-ON LK-AO "
             "LK-RB0 LK-RB1 LM-G1 LM-G2 LM-CA1 LM-CA2 LM-ON LM-RB1").split()
T8_GONE = ("CS-G1", "CS-B1", "FE-G1", "UJ-", "AS-RB", "OWNER_AUTOSEND_CMD", "rb_pre106", "rb106", "RB106",
           "(the event processor, NotificationService", "reached by nothing", "read by nothing",
           # 5.18.107's (partMG's gone_text among them); "adds no migration" is true again and stays sayable (R7, QD3, QD5)
           "RB-X", "burst-drain", "adds only 092", "adds exactly one migration", "adds one migration, 092",
           "092 added once on a first deploy", "root docs/76 §K", "K's, Q's and W.1's switches off",
           "K's, Q's or W.1's switch reads on", "§K's switch-off and drain", "plugin.log count carried", "the seven other jobs",
           # owed to partZ: earlier parts' checks left them to the whole result, a later part having rewritten their region
           "root docs/76 §K's two commands", "the nine classes", "listed numbers get AI replies again",
           "ai_burst_merge_enabled read off since stage A")
HIST = {"H": 70, "C": 145, "T": 24, "P": 14, "V": 1}   # every 5.18.107 by kind (Z14), measured on the result: 254
MG_ABSENT = '"mig092=0 cks=- sc=missing objects=0/5 objsql=none table=0 at=-")'
MG_STOP = '      cih_drop "$sub"; stop "NO-GO (MG-G1): '
K4B_EQ = '  if [ "$sca" = "$scb" ]; then ok "$c every _schema_checks row unchanged $w ('
DJ_CALL = re.compile(r'\bdb_judge (?:R7|RB) "[^"]*" "[^"]*" "[^"]*" (?:strict|loose)\s*(?:;|#|$)')
Z21_GONE = ("mgledger", "MG_CA2_SEEN")
OFFX = re.compile(r"\$(QF_FULL_OFF_CMD|QF_FEES_OFF_CMD)\b")
REPX = re.compile(r"\$(QF_FULL_REPAIR_CMD|QF_FEES_REPAIR_CMD)\b")
KEY_LOOP = "for k in connection_quote_full_enabled quote_fees_enabled; do"
SUM_FULL, SUM_FEES = '\n    echo "      $QF_FULL_OFF_CMD"\n', '\n    echo "      $QF_FEES_OFF_CMD"\n'
DESIGN = "docs/77-uganda-quotation-fields-5-18-108-design.md"
NUM = re.compile(r"(?<![0-9A-Za-z_])\d{1,3}(?:,\d{3})+(?![0-9])|(?<![0-9A-Za-z_.])\d{4,}(?![0-9A-Za-z_])")
MAIL = re.compile(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}")
CRED = re.compile(r"(?i)[A-Za-z_]*(?:token|secret|passw(?:or)?d|api_?key|merchant)[A-Za-z_]*['\"]?\]?\s*(?:=>|=|:)\s*"
                  r"['\"][^'\"\s$]{6,}['\"]")
WORD = re.compile(r"(?<![A-Za-z0-9_])[A-Z][a-z]{2,}(?![A-Za-z0-9_])")
NEW_WORDS = ("Absent", "Dec", "Errors", "Finish", "Given", "Keep", "Switch", "Switching", "Three")   # measured, ordinary words
MERCHANT_KEY = "pay_airtel_merchant"
GETONLY = "final class DnbGetOnly\n{\n"
GET_POST = '    public function post(string $p, array $x = []) { $this->no("POST"); }'
GET_NO = 'private function no(string $m): void { $GLOBALS["dnbN"]["other"]++; throw new RuntimeException("GET only: "'
GET_TOK = '$tok = new DnbGetOnly(new CrmApiClient($kycBase, $tk, "x-auth-token"));'
RAW = '$raw = CrmApiClient::fromUcrm((string)($A["ucrm"] ?? ""), []);\n        $plug = new DnbGetOnly($raw);\n'
ONCE = {   # found exactly once
    "Z3": ('BASELINE_COMMIT="771a3c1"', "rb_pre108() {\n", "rb108() {\n", 'RB_NOTHING=""\n'),
    "Z7": (NAMES_LINE,),
    "Z9": (HERE,),
    "Z11": ("notyet() { NOT_YET=$((NOT_YET+1)); printf '  wait  %s\\n' \"$*\"; }", "notyet() {", "return 3",
            "PASS=0; FAIL=0; NOTE=0; NOT_YET=0", '$( [ "$NOT_YET" = "0" ] || echo ", $NOT_YET not yet")', PASSED, NY_ELIF,
            'echo; echo "  $EXPECTED_VERSION (after-only): NOT YET — ${ME_NY_SAY:-ME-CA1 above}; run it again after '
            '${ME_NY_AT:-the next master cycle}"', FAILED,
            '[ "$FAIL" = "0" ] || return 1      # FAILED: exit status 1\n[ "$NOT_YET" = "0" ] || return 3   # 5.18.106 '
            '(root docs/75 §L.5): NOT YET, exit status 3; PASSED 0\n}\n\nmain "$@"; exit $?'),
    "Z14": ('RELEASE_BRANCH="release/5.18.108"', 'OUT="${DNB_OUT:-/root/dnb-5.18.108}"', 'BASELINE_VERSION="5.18.107"\n',
            "bash scripts/deploy-5.18.108.sh 2>&1 | ( umask 077; exec tee /root/dnb-5.18.108/deploy-",
            "bash scripts/deploy-5.18.108.sh --after-only 2>&1 | ( umask 077; exec tee /root/dnb-5.18.108/after-",
            "(P1; its wrapper pinned to 7835906, 5.18.105's"),
    "Z15": (ROLLBACK, 'ROLLBACK_CMD="cd $REPO && bash scripts/deploy-$EXPECTED_VERSION.sh --rollback $(LOGW rollback)"'),
    "Z16": (OWN_IF, ECO_IF) + STEPS,
    "Z17": ("# BR1 — since 5.18.97 (SPEC §2.10b R1): the installed plugin is live 5.18.107 — every file 771a3c1 tracks",
            "# Q-G1 — 5.18.99 (SPEC-quote-company §6; 5.18.98's G1, carried): the live plugin is 5.18.107 —",
            "#   " + OWN_CHECKS, "deploy-5.18.108.sh — on Uganda, the AI quotation carries the staff summary's fields",
            'PERSONA_PHP passes "products" => [] and sets no turn, no quotation and no rule 8'),
    "Z24": (GETONLY, GET_POST, GET_NO, RAW),
}
NONE = {   # found nowhere
    "Z9": (PIPE,),
    "Z10": ("# ── SLOT ",),
    "Z14": ("deploy-5.18.106.sh", "/root/dnb-5.18.106/lk-key", "release/5.18.106, is cut", "5.18.105 must be the live plugin",
            "deploy 5.18.106 again", "while 5.18.105 is live", "/root/dnb-5.18.106/deploy-", "/root/dnb-5.18.106/after-",
            "deploy-5.18.107.sh", "/root/dnb-5.18.107/lk-key", "release/5.18.107, is cut", "5.18.106 must be the live plugin",
            "deploy 5.18.107 again", "while 5.18.106 is live", "/root/dnb-5.18.107/deploy-", "/root/dnb-5.18.107/after-",
            "bf29cbd"),
    "Z15": ("deploy-5.18.108.sh --rollback 2>&1",),
    "Z17": ("the installed plugin is live 5.18.105", "the live plugin is 5.18.105", "every file 7835906 tracks",
            "continue under 7835906", "rollback target (5.18.105 here)", "rollback target, 5.18.105", "5.18.106 changes nothing of",
            "5.18.106 does not change cash in hand", "5.18.106 changes no figure", "5.18.106 changes no file of the Cashbook's",
            "5.18.106'S OWN CHECKS (root docs/75", "AGAINST 5.18.105'S CODE", "the documented deploy of 5.18.105",
            "5.18.106's own first", "root docs/75 §F", "<CAP>", "<LIMIT>", "which 5.18.105 and 5.18.106 keep byte for byte",
            "copies 5.18.105's files", "5.18.106 changes neither lib/BrainContext.php",
            "the installed plugin is live 5.18.106", "the live plugin is 5.18.106", "rollback target (5.18.106 here)",
            "AGAINST 5.18.106'S CODE", "the documented deploy of 5.18.106", "5.18.107's own first", "copies 5.18.106's files",
            "5.18.107 changes lib/BrainContext.php and lib/DishNetAiBrain.php, but nothing these prompts",
            "only in the log lines it masks and their loader", "5.18.107 changes nothing of", "5.18.107'S OWN CHECKS (root docs/76",
            "5.18.106'S OWN CHECKS, RETIRED", "PERSONA_PHP does neither"),
    "Z21": Z21_GONE + ("MG_G1=absent", "absent|092"),
}
COUNTS = [("Z12", "ME-CA1 NOT ESTABLISHED — ", 2), ("Z16", '[ "$NOT_YET" = "0" ]', 5), ("Z16", AFTER, 3), ("Z17", OWNER_HEAD, 3)]
NRULES = 24


def _code(t):
    return [(n, l) for n, l in enumerate(t.split("\n"), 1) if not l.lstrip().startswith(("#", "//"))]


def _body(t, name):
    m = re.search(r"(?ms)^" + re.escape(name) + r"\(\) \{\n(.*?)^\}", t)
    return m.group(1) if m else ""


def _ordered(t, marks, start=0):
    p = [t.find(m, start) for m in marks]
    return min(p) >= 0 and p == sorted(p)


def _joined(t):
    """the text with every echo continuation joined: a line ending `"` then a line `echo "  …` read as one"""
    return re.sub(r'"\n[ \t]*echo "[ \t]*', " ", t)


def _defaults(l):
    """the words of the ${NAME:-word} (and :=, :+, :?) expansions on a line, one level of nesting read through"""
    return [m.group(1) for m in re.finditer(r"\$\{[A-Za-z_][A-Za-z0-9_]*:[-=+?]((?:[^{}]|\{[^{}]*\})*)\}", l)]


def _hist(t):
    """every 5.18.107 by kind — H the header, C a comment line, T a code line's trailing comment, P printed text, V
    BASELINE_VERSION's value — and the lines where it is none of them"""
    h = t.find("\nset -uo pipefail\n")
    h0 = t.count("\n", 0, h) + 1 if h >= 0 else 0
    n, x = {}, []
    for i, l in enumerate(t.split("\n")):
        if "5.18.107" not in l:
            continue
        for m in re.finditer(r"(?<![\d.])5\.18\.107(?!\d)", l):
            if i < h0:
                k = "H"
            elif l.lstrip().startswith(("#", "//")):
                k = "C"
            else:
                tm = TRAIL.search(l)
                k = "T" if tm and tm.start() < m.start() else "P" if SAID.search(l[:m.start()]) or \
                    l.startswith('PUTBACK_HAZARD="') else "V" if l == 'BASELINE_VERSION="5.18.107"' else "X"
                if k == "X":
                    x.append(i + 1)
            n[k] = n.get(k, 0) + 1
    return n, x


def rules(t, base):
    """Every rule over the text t, against base (_base: what 5.18.107's script carried, the pin's catalogue's names,
    §QF.16's amounts): [(rule, why)], empty when all hold."""
    bad = []
    B = lambda z, m: bad.append((z, m))
    L, CL = t.split("\n"), _code(t)
    for z, ss in ONCE.items():
        for s in ss:
            if t.count(s) != 1:
                B(z, f"{s.strip()[:60]!r} found {t.count(s)} times, not once")
    for z, ss in NONE.items():
        for s in ss:
            if s in t:
                B(z, f"{s.strip()[:60]!r} is in the text")
    for z, s, n in COUNTS:
        if t.count(s) != n:
            B(z, f"{s.strip()[:60]!r} found {t.count(s)} times, not {n}")
    # Z1 the switch tool
    calls = [(n, l) for n, l in CL if "qf_tool " in l and "qf_tool()" not in l]
    if len(calls) < 8:
        B("Z1", f"{len(calls)} qf_tool calls")
    for n, l in calls:
        v = re.findall(r'qf_tool "\$[A-Za-z0-9_]+(?:/ss)?" ([A-Za-z-]+)', l)
        if not v or set(v) - {"show", "--check", "doctor"}:
            B("Z1", f"line {n}: qf_tool {v or l.strip()[:60]}")
    for n, l in CL:
        if ("$QF_WRAPPER" not in l and "followup" not in l) or l.strip() in TOP_DV or l.lstrip().startswith("echo "):
            continue
        if "$QF_WRAPPER" in l or re.search(r"sales[-_]followup(\.php|\.sh)?\"? (on|off|skip|set|erase)\b", l):
            B("Z1", f"line {n}: the wrapper or the switch tool's verb outside printed text")
    # Z2 set_config with --key
    oc = _body(t, "owner_cmds")
    runs = [l for _, l in CL if "set_config" in l and SC_RUN.search(l) and not DISPLAY.match(l)]
    q6 = [l for l in runs if "--key ucrm_quote_organization_id --value disabled" in l and 'DN_DATA_DIR="$d"' in l]
    dv = [l for l in runs if OWNER_SET.match(l) and l in oc]
    rp = [l for l in runs if REPAIR_SET.match(l) and l in oc]
    if len(runs) != 7 or len(q6) != 1 or len(dv) != 4 or len(rp) != 2:
        B("Z2", f"{len(runs)} set_config runs with --key in code, not Q-CA6's and owner_cmds' six alone")
    # Z3 the rollback
    pre = [m.start() for m in re.finditer(r"(?m)^\s+rb_pre108\b(?!\(\))", t)]
    if len(pre) != 1 or not 0 < t.find("Type ROLLBACK", pre[0]) - pre[0] < 400:
        B("Z3", "rb_pre108 is not called once, just before ROLLBACK is typed")
    pr = [l for _, l in CL if l.lstrip().startswith("printf '  Type ROLLBACK to put")]
    if len(pr) != 1 or any(s not in pr[0] for s in PROMPT_SAYS):
        B("Z3", "the ROLLBACK prompt does not say that nothing is written, beside RB_PRE_SAY's reading")
    if len(re.findall(r"(?m)^(?:rb108[ \t]*$|.*then rb108 )", t)) != 2 or t.count(V1_RB) != 1:
        B("Z3", "rb108 is not called from V1 and RB alone")
    sets = [l.strip() for _, l in CL if "RB_NOTHING=" in l]
    if len(sets) != 2 or sets[0] != 'RB_NOTHING=""' or not sets[1].startswith("else RB_NOTHING=1; DEPLOY_STARTED="):
        B("Z3", "RB_NOTHING is not initialised once and set once, on the nothing-to-roll-back branch")
    rbm = t.find('elif [ "$MODE" = "rollback" ]; then\n  hdr "B. The rollback')
    if rbm < 0 or not _ordered(t, ("    rb_pre108   #", "printf '  Type ROLLBACK to put", '    if do_rollback; then ok "container serves',
                                   "  else RB_NOTHING=1;", "\nelse\n"), rbm):
        B("Z3", "--rollback is not rb_pre108, ROLLBACK, do_rollback, the nothing-to-roll-back branch, in order")
    if "rb_pre107" in t or "rb107" in t or t.count("RB107") != 1 or t.count("RB107 as RB108") != 1:
        B("Z3", "5.18.107's rollback names survive: rb_pre107 and rb107 nowhere, RB107 only as \"RB107 as RB108\" (QD16)")
    # Z4 no writer
    w = [(n, l) for n, l in CL if ("saveOverrides" in l or "writeKycFile" in l)
         and re.search(r"saveOverrides\s*\(|writeKycFile\s*\(", l) and not DISPLAY.match(l)]
    sv = [(n, l) for n, l in CL if "->save(" in l and not DISPLAY.match(l)]
    if w or len(sv) != 1 or "$s = SqliteStore::create($__live); $s->save(\"kyc_config.json\"" not in sv[0][1]:
        B("Z4", f"a writer in code (lines {[n for n, _ in w + sv][:4]}): no saveOverrides, no writeKycFile, one ->save( (SLR_PHP's)")
    # Z5 retired names in code (one alternation; the same word bounds for every name)
    hits = {}
    for n, l in CL:
        for m in Z5_RX.finditer(l):
            hits.setdefault(m.group(1), []).append(n)
    for s in CODE_RETIRED:
        if s in hits:
            B("Z5", f"the retired {s} in code, line(s) {hits[s][:4]}")
    # Z6 --clear-switches
    cs = [(n, l) for n, l in CL if "--clear-switches" in l]
    if len(cs) != 2 or not cs[0][1].startswith("    --clear-switches)   #") or cs[1][0] != cs[0][0] + 1 \
            or not cs[1][1].startswith('      echo "--clear-switches: refused') or not cs[1][1].endswith(">&2; exit 64 ;;"):
        B("Z6", "--clear-switches in code is not the parser's label and its refusal on the next line, exit 64")
    # Z7 the codes
    said = [l for _, l in CL if SAYS.search(l)]
    for c in RETIRED_CODES:
        n = [l[:40] for l in said if c in l and "retire" not in l and not (c in RENAMED and f"{c} as {RENAMED[c]}" in l)]
        if n:
            B("Z7", f"the retired {c} printed: {n[:2]}")
    sj = "\n".join(said)
    for c in NEW_CODES:
        if not re.search(r"(?<![\w-])" + re.escape(c) + r"(?![\w-])", sj):
            B("Z7", f"{c} is printed by no check")
    own = re.split(r", | and ", NAMES_LINE.split("names", 1)[1].strip().split(" are ")[0])
    if set(own) - set(NEW_CODES):
        B("Z7", f"the names line names {sorted(set(own) - set(NEW_CODES))}, not among 5.18.108's own")
    # Z8 no text says the masked lines write numbers again
    for p in (r"numbers( in)? again", "WRITES PHONE", "step-12 notice"):
        if re.search(p, t, re.I):
            B("Z8", f"{p!r} survives")
    # Z9 pipelines
    q = [n for n, l in CL if "grep" in l and QUIET.search(l)]
    hs = sum(1 for _, l in CL if "<<<" in l and re.search(r"grep\s+-[A-Za-z]*q[^|]*<<<", l))
    if q or not any(re.search(r"\|\s*drained\s+grep\s+-[A-Za-z]*q", l) for _, l in CL if "drained" in l) or hs < HS_MIN:
        B("Z9", f"a quiet grep reads from a pipe (lines {q[:6]}), or {hs} here-strings, not {HS_MIN} or more")
    # Z11 NOT YET
    ny = [l.strip() for _, l in CL if "notyet" in l and re.search(r'(?<![\w-])notyet\s+"', l)]
    if ny != [NOTYET_CALL] or NOTYET_CALL not in _body(t, "me_say"):
        B("Z11", f"notyet called {len(ny)} time(s), not once in me_say: NOT YET is ME-CA1's alone")
    i, j = t.find(NY_ELIF), t.find(FAILED)
    br = t[i:j] if 0 <= i < j else ""
    if not _ordered(t, (PASSED, NY_ELIF, FAILED)) or [l for l in br.split("\n") if CMD.search(l)] != [AFTER] \
            or re.search(r"QF_WRAPPER|set_config|ROLLBACK_CMD|PUTBACK_CMD|_ON_CMD|_OFF_CMD|_REPAIR_CMD|QF_RESTORE_CMD", br):
        B("Z11", "the summary is not PASSED, NOT YET, FAILED in order, the NOT YET branch printing --after-only alone")
    # Z12 ME-CA1
    for n, l in enumerate(L, 1):
        if "ME-CA1 NOT ESTABLISHED" in l and not l.lstrip().startswith("#") and 'note "ME-CA1 NOT ESTABLISHED — ' not in l:
            B("Z12", f"line {n}: ME-CA1's NOT ESTABLISHED is not a note")
    if not re.search(r'\bbad "ME-CA1 ', t):
        B("Z12", "ME-CA1 has no FAIL")
    # Z13 stage R
    if not _ordered(t, STAGE_R) or any(t.count(s) != 1 for s in STAGE_R) or any(
            sum(1 for _, l in CL if f in l and re.match(r"\s*" + f + r"\b(?!\(\))", l)) != 1
            for f in ("mg_after", "qf_after", "lm_after", "me_ca1", "qf_on")):
        B("Z13", "stage R is not mg_after, qf_after, lm_after, me_ca1, qf_on, in order, each called once")
    # Z14 identity
    for m in re.finditer(r"/root/dnb-5\.18\.(\d+)", t):
        v = m.group(1)
        if v != "108" and not t.startswith(f"/root/dnb-5.18.{v}/state-5.18.{v}.env", m.start()):
            B("Z14", f"a previous release's folder other than its state file: {t[m.start():m.start() + 50]!r}")
    for m in re.finditer(r"release/5\.18\.(\d+)", t):
        if m.group(1) != "108" and not t.startswith("release/5.18.107 (771a3c1)", m.start()):
            B("Z14", f"a previous release's branch other than release/5.18.107 (771a3c1): {t[m.start():m.start() + 40]!r}")
    for m in re.finditer(r"deploy-5\.18\.(\d+)\.sh", t):
        if m.group(1) != "108":
            B("Z14", f"a previous release's deploy script named: {t[m.start():m.start() + 30]!r}")
    c994 = [l for _, l in CL if "994d660" in l]
    c783 = [l for _, l in CL if "7835906" in l and not l.lstrip().startswith("echo ")]
    p783 = [l for _, l in CL if "7835906" in l and l.lstrip().startswith("echo ")]
    if not L[2].startswith(TITLE) or len(c994) != 1 \
            or not c994[0].startswith('LM_CONTROL_COMMIT="994d660628cc5b1b42bee648b44b58e389f44bf2"') or c783 \
            or len(p783) != 1 or "its wrapper pinned to 7835906" not in p783[0]:
        B("Z14", "the title is not 5.18.108's, 994d660 is in code beyond LM-G1's control, or 7835906 beyond the report's pin")
    hn, hx = _hist(t)
    if hx:
        B("Z14", f"5.18.107 in code that is not history, line(s) {hx[:4]}: only BASELINE_VERSION's value may name it there")
    if hn != HIST:
        B("Z14", f"5.18.107's history counts {hn}, not {HIST} (header, comment, trailing comment, printed, the value)")
    # Z15 printed commands: never two with no text between; the rollback's after the verdict
    def adj(k, lo, hi, is_text, is_cmd):
        for d in (-1, 1):
            q = k + d
            while lo <= q < hi and not is_text(L[q]):
                q += d
            if lo <= q < hi and is_cmd(L[q]):
                B("Z15", f"lines {k + 1} and {q + 1}: two printed commands with no text between")
    st, he = t.find("# Every command printed here stands alone on its line"), t.find("\nset -uo pipefail\n")
    s0, h0 = t.count("\n", 0, st), t.count("\n", 0, he)
    sc = [k for k in range(s0, len(L)) if re.match(r'\s*echo "      \S', L[k])] if st > 0 else []
    hc = [k for k in range(h0) if HCMD.match(L[k])] if he > 0 else []
    for k in sc:
        adj(k, s0, len(L), lambda l: not l.lstrip().startswith("#") and (TXT.search(l) or "printf '%s\\n' \"$(pb_para" in l),
            lambda l: CMD.search(l))
    for k in hc:
        adj(k, 0, h0, lambda l: re.match(r"#\s*\S", l), lambda l: HCMD.match(l))
    if len(sc) < 10 or len(hc) < 2 or not _ordered(t, (FAILED, ROLLBACK, PUTBACK)):
        B("Z15", f"{len(sc)} printed commands in the summary, {len(hc)} in the header, or the rollback's not after the verdict")
    # Z16 the summary's obligations
    i = t.find(OWN_IF)
    blk = t[i:t.find("\nfi\n", i)] if i >= 0 else ""
    if not _ordered(blk, STEPS) or any(blk.count(s) != 1 for s in STEPS) \
            or any(("set_config.php" in l or "QF_WRAPPER" in l) and not l.lstrip().startswith('echo "') for l in blk.split("\n")):
        B("Z16", "§QF.16 step 5's two commands are not printed once each, in order, after a PASSED --after-only alone")
    if not _ordered(t, (FAILED, OWN_IF, ECO_IF, ROLLBACK, PUTBACK, '\nmain "$@"; exit $?')):
        B("Z16", "after the verdict: not the owner's steps, ECO Bank's block, the rollback, the put-back by hand, in order")
    ck = t.find('  echo "  check it          --after-only, each run its own command')
    if ck < 0 or t[ck:t.find(QCHECK, ck)].count(AFTER) != 2:
        B("Z16", "check it does not print --after-only twice before the quarantine's --check")
    if any(CMD.search(l) and any(s in l for s in OWN_SCRIPTS) for _, l in CL) \
            or any("tax-wording-restore.sh" in l and "never" not in l for l in L):
        B("Z16", "a read-only reading, the wording's save or the wrong restore printed as a command, or "
                 "tax-wording-restore.sh named other than as never to run (QD24, QD25)")
    # Z18 names and wordings that do not survive
    jt = _joined(t)
    for s in T8_GONE:
        if s in jt:
            B("Z18", f"{s!r} survives (echo continuations joined)")
    # Z19 apostrophes in a default word
    for n, l in CL:
        if "${" not in l:
            continue
        for word in _defaults(l):
            k = word.count("'")
            if k and (k % 2 or re.search(r"'[^']*\$[^']*'", word)):
                B("Z19", f"line {n}: an apostrophe bash 5.2 reads as a quote in ${{…:-{word[:40]}…}}")
    # Z20 the display variables
    for v in DISPLAY_VARS:
        vl = [l for _, l in CL if v in l]
        a = [l for l in vl if re.match(rf"\s*{v}=", l)]
        u = [l for l in vl if re.search(rf"\${{?{v}\b", l)]
        if len(a) != 1:
            B("Z20", f"{v} is assigned {len(a)} times, not once")
        for l in u:
            s = l.lstrip()
            if not (re.search(r'\becho "      \$' + v + r'"', l) or re.search(r"\bprintf (?:'[^']*'|\"[^\"]*\")+ .*\"\$" + v + r"\"", l)) \
                    or re.search(r"\beval\b|\b(?:ba)?sh -c\b", l) or s.startswith("$" + v) or s.startswith('"$' + v):
                B("Z20", f"{v} expanded outside a line that prints it: {s[:80]!r}")
    # Z21 092's first-apply paths gone
    m0 = [(n, l) for n, l in CL if "mig092=0" in l]
    mv = {v for _, l in CL if "MG_G1=" in l for v in re.findall(r'\bMG_G1=("[^"]*"|[A-Za-z0-9_]*)', l)}
    if len(m0) != 1 or m0[0][1].strip() != MG_ABSENT or not L[m0[0][0]].startswith(MG_STOP) or "MG_G1=" in L[m0[0][0]] \
            or mv != {'""', "present"}:
        B("Z21", f"mig092=0 is accepted: {len(m0)} code line(s) read it, MG_G1 set to {sorted(mv)} — only MG-G1's one absent "
                 "reading, and it stops (NO-GO), QD4")
    i = t.find("\ndb_judge() {")
    j = t.find("\n}\n", i + 1) if i >= 0 else -1
    dj = [l for l in t[i + 1:j].split("\n")[1:] if not l.lstrip().startswith("#")] if 0 <= i < j else []
    dc = [l for _, l in CL if "db_judge" in l and re.search(r"\bdb_judge (?!ID\b)", l) and "db_judge()" not in l]
    if not dj or any(re.search(r"\$\{?6\b|\bapplied\b", l) for l in dj) or len(dc) != 3 or any(not DJ_CALL.search(l) for l in dc):
        B("Z21", f"db_judge holds an applied rule or a sixth argument, or is called otherwise than with five ({len(dc)} calls), QD5")
    lb = _body(t, "lk_rows_judge")
    if not lb or "elif" in lb or "MIG107_SC" in lb or lb.count(K4B_EQ) != 1:
        B("Z21", "lk_rows_judge accepts more than exact equality of _schema_checks (a one-row acceptance), QD5")
    # Z22 Part QF's off pair and its repair, in set_config's order
    seq = [m.group(1) for _, l in CL if "_OFF_CMD" in l for m in OFFX.finditer(l)]
    rep = [m.group(1) for _, l in CL if "_REPAIR_CMD" in l for m in REPX.finditer(l)]
    if seq != ["QF_FULL_OFF_CMD", "QF_FEES_OFF_CMD"] * 3:
        B("Z22", f"the off pair is printed {seq}, not connection_quote_full_enabled first at each of its three sites (QD14)")
    if rep != ["QF_FULL_REPAIR_CMD", "QF_FEES_REPAIR_CMD"] * 2:
        B("Z22", f"the repair pair is printed {rep}, not connection_quote_full_enabled first at each of its two sites (QD14)")
    if KEY_LOOP not in _body(t, "pb_para") or re.search(r"for k in quote_fees_enabled\b", t):
        B("Z22", "a key loop does not take connection_quote_full_enabled first (the put-back paragraph's among them)")
    a, b, c = t.find(SUM_FULL), t.find(SUM_FEES), t.find(ROLLBACK)
    if not 0 <= a < b < c or t.count(SUM_FULL) != 1 or t.count(SUM_FEES) != 1:
        B("Z22", "the summary's off pair is not connection_quote_full_enabled, then quote_fees_enabled, before the rollback command")
    # Z23 nothing private written in
    tl = t.lower()
    for k, (s, n) in enumerate(base["names"], 1):
        if tl.count(s) > n:
            B("Z23", f"a name of the pin's catalogue (#{k}) is in the text {tl.count(s)} times, more than 5.18.107's {n}")
    for k, (rx, n) in enumerate(base["amounts"], 1):
        if len(rx.findall(t)) > n:
            B("Z23", f"an amount of root docs/77 §QF.16 (#{k}) is in the text {len(rx.findall(t))} times, more than 5.18.107's {n}")
    nn = set(NUM.findall(t)) - base["nums"] - base["gitids"]   # the pin's short id is Git's, never a price or a phone
    if nn:
        B("Z23", f"{len(nn)} number(s) of four or more digits that 5.18.107's script did not carry — a price, an amount, a "
                 "phone number or a merchant id (none shown here)")
    if set(MAIL.findall(t)) - base["mails"]:
        B("Z23", "an e-mail address that 5.18.107's script did not carry (none shown here)")
    if CRED.search(t) or MERCHANT_KEY in t:
        B("Z23", "a credential assigned a value, or the merchant id's key, in the text (none shown here)")
    nw = set(WORD.findall(t)) - base["words"]
    if nw:
        B("Z23", f"{len(nw)} capitalised word(s) that 5.18.107's script did not carry, line(s) "
                 f"{[n for n, l in enumerate(L, 1) if set(WORD.findall(l)) & nw][:4]} — a name (none shown here)")
    if not blk or re.search(r"\d{4,}|UGX", blk):
        B("Z23", "the owner's steps carry a run of four or more digits or UGX — no price or amount there (QD24)")
    # Z24 uCRM through the GET-only wrapper alone
    i = t.find(GETONLY)
    cls = t[i:t.find("\n}\n", i)] if i >= 0 else ""
    fns = [(m.group(1), m.group(0)) for m in re.finditer(r"public function (\w+)\(.*", cls)]
    if sorted(f for f, _ in fns) != sorted(["__construct", "get", "getLastError", "getBaseUrl", "post", "patch", "put", "delete",
                                            "__call"]) \
            or any(("$this->c->" in l) != (f in ("get", "getLastError", "getBaseUrl")) for f, l in fns) \
            or any("$this->no(" not in l for f, l in fns if f in ("post", "patch", "put", "delete", "__call")):
        B("Z24", "DnbGetOnly passes on more than get, getLastError and getBaseUrl, or does not refuse a write")
    for n, l in CL:
        if "CrmApiClient" not in l:
            continue
        for m in re.finditer(r"new CrmApiClient\(", l):
            if not l[:m.start()].endswith(("new DnbGetOnly(", "$qlWrap(")):
                B("Z24", f"line {n}: a uCRM client not wrapped GET-only at once")
        for m in re.finditer(r"CrmApiClient::fromUcrm\(", l):
            s = l.lstrip()
            if not (s.startswith("grep -qF '") or s.startswith("$raw = CrmApiClient::fromUcrm(")
                    or re.search(r"\)->getBaseUrl\(\)", l[m.end():])):
                B("Z24", f"line {n}: a uCRM client not wrapped GET-only at once, nor read for its base URL alone")
    if {m.group(1) for _, l in CL if "$raw->" in l for m in re.finditer(r"\$raw->(\w+)\(", l)} - {"getBaseUrl"}:
        B("Z24", "the plugin's own client, unwrapped, is asked more than its base URL")
    return bad


def _rep(t, old, new):
    if t.count(old) != 1:
        raise SystemExit(f"PART Z CONTROL: its anchor is found {t.count(old)} times: {old[:80]!r}")
    return t.replace(old, new)


def _at(t, test, f):
    L = t.split("\n")
    k = [i for i, l in enumerate(L) if test(l)]
    if len(k) != 1:
        raise SystemExit(f"PART Z CONTROL: its line is found {len(k)} times")
    return "\n".join(L[:k[0]] + f(L[k[0]]) + L[k[0] + 1:])


ME = "\nme_ca1() {\n"
ins = lambda s: (lambda t: _rep(t, ME, ME + s + "\n"))
RB_DEF = "\nrb_pre108() {\n"
before_rb = lambda s: (lambda t: _rep(t, RB_DEF, "\n" + s + RB_DEF))
SUM_TXT = '    echo "  then quote_fees_enabled, refused, with nothing saved, until that line has been printed:"\n'
PB_LOOP = '  ' + KEY_LOOP + '\n    q="$(rb_kq "$ref" "$k")"'
DJ_MG = '  local mg="same"; [ "$bl" = "$nl" ] || mg="other"\n'
CONTROLS = [   # (rule, what, the reason its refusal names, the weakened copy)
    ("Z1", "the switch tool's on in code", "qf_tool", ins('  qf_tool "$sub" on chase')),
    ("Z1", "the wrapper run, not printed", "outside printed text", ins("  bash $QF_WRAPPER set ai_burst_merge_enabled 0")),
    ("Z2", "set_config with another key in code", "set_config runs",
     ins('  docker exec -u "$DB_OWNER" "$CONTAINER" php "$IN_CONTAINER/tools/set_config.php" --key followup_enabled --value 0')),
    ("Z3", "rb_pre108 not called", "rb_pre108 is not called once", lambda t: _at(t, lambda l: l.startswith("    rb_pre108   # "), lambda l: [])),
    ("Z3", "rb_pre108 called twice", "rb_pre108 is not called once", ins("  rb_pre108")),
    ("Z3", "rb108 a third time", "rb108 is not called", lambda t: _rep(t, STAGE_R[3], STAGE_R[3] + "rb108\n")),
    ("Z3", "5.18.107's rb_pre107 named again", "rollback names", before_rb("# rb_pre107, as before")),
    ("Z4", "a writer", "a writer",
     ins("  dxo php -r 'PluginConfig::saveOverrides(getenv(\"DN_DATA_DIR\"), [\"ai_burst_merge_enabled\" => \"0\"]);'")),
    ("Z5", "owner_set_cmd back", "owner_set_cmd", lambda t: _rep(t, "\nowner_cmds() {\n", "\nowner_set_cmd() { :; }\nowner_cmds() {\n")),
    ("Z5", "K_OFF_CMD back", "K_OFF_CMD", ins('  K_OFF_CMD=""')),
    ("Z6", "the refusal goes on", "--clear-switches",
     lambda t: _at(t, lambda l: l.startswith('      echo "--clear-switches: refused'), lambda l: [l.replace("; exit 64 ;;", " ;;")])),
    ("Z7", "NS-B1 printed by nothing", "printed by no check", lambda t: t.replace("NS-B1", "NS-BX")),
    ("Z7", "MG-CA2 printed again", "the retired MG-CA2", ins('  note "MG-CA2 the ledger read again"')),
    ("Z8", "numbers again", "survives", ins('  note "LM-RB1 THE MASKED LINES WRITE PHONE NUMBERS AGAIN"')),
    ("Z9", "a judged grep from a pipe", "quiet grep", lambda t: _rep(t, HERE, PIPE)),
    ("Z10", "a slot left open", "SLOT", ins("  # ── SLOT X ── open ──")),
    ("Z11", "NOT YET exits 0", "not once", lambda t: _rep(t, '[ "$NOT_YET" = "0" ] || return 3', '[ "$NOT_YET" = "0" ] || return 0')),
    ("Z11", "notyet outside ME-CA1", "notyet called", lambda t: _rep(t, "\nlk_ao() {\n", '\nlk_ao() {\n  notyet "LK-AO waits"\n')),
    ("Z11", "an owner's step in the NOT YET branch", "NOT YET branch",
     lambda t: _rep(t, NY_ELIF, NY_ELIF + '  echo "      cd $REPO && bash $QF_WRAPPER show"\n')),
    ("Z12", "a NOT ESTABLISHED made a pass", "not a note",
     lambda t: t.replace('note "ME-CA1 NOT ESTABLISHED — ', 'ok "ME-CA1 NOT ESTABLISHED — ', 1)),
    ("Z13", "ME-CA1 after the steps", "stage R", lambda t: _rep(_rep(t, STAGE_R[3], "\n"), STAGE_R[4], STAGE_R[4] + "me_ca1\n")),
    ("Z14", "the run's folder 5.18.107's", "previous release's folder",
     lambda t: _rep(t, 'OUT="${DNB_OUT:-/root/dnb-5.18.108}"', 'OUT="${DNB_OUT:-/root/dnb-5.18.107}"')),
    ("Z14", "7835906 in code", "7835906", ins('  BASELINE_X="7835906"')),
    ("Z14", "bf29cbd named again", "bf29cbd", before_rb("# bf29cbd, as before")),
    ("Z14", "5.18.107 in code that is not history", "not history", ins('  BASELINE_X="5.18.107"')),
    ("Z15", "the off pair with no text between", "no text between", lambda t: _rep(t, SUM_TXT, "    echo\n")),
    ("Z16", "ECO Bank's block after a NOT YET", "ECO Bank's block", lambda t: _rep(t, ECO_IF, ECO_IF.replace(' && [ "$NOT_YET" = "0" ]', ""))),
    ("Z16", "§QF.16 step 5's commands out of order", "step 5's two commands",
     lambda t: _rep(_rep(_rep(t, STEPS[0], "\0"), STEPS[1], STEPS[0]), "\0", STEPS[1])),
    ("Z16", "the wrong restore printed as a command", "printed as a command",
     ins('  echo "      cd $REPO && bash scripts/tax-wording-restore.sh"')),
    ("Z17", "a re-pointed text back", "is in the text", before_rb("# the live plugin is 5.18.106")),
    ("Z18", "a retired wording split across two echo lines", "echo continuations joined",
     ins('  echo "  the list stays, read by"\n  echo "  nothing, as before"')),
    ("Z18", "a wording owed to partZ back", "echo continuations joined",
     ins('  echo "  the owner reads the nine"\n  echo "  classes, as before"')),
    ("Z19", "an odd apostrophe in a default word", "apostrophe", ins('  note "ME-CA1 ${o:-master\'s record unread}"')),
    ("Z19", "a $ between two apostrophes in a default word", "apostrophe",
     ins('  note "ME-CA1 ${o:-the pin\'s $EXPECTED_VERSION\'s record}"')),
    ("Z20", "a display variable run as a command", "expanded outside", lambda t: _rep(t, TOP_DV[0] + "\n", TOP_DV[0] + '\n"$QF_RESTORE_CMD"\n')),
    ("Z20", "a display variable assigned twice", "assigned 2 times", lambda t: _rep(t, TOP_DV[0] + "\n", TOP_DV[0] + "\n" + TOP_DV[0] + "\n")),
    ("Z20", "a display variable in eval", "expanded outside", ins('  eval "$QF_FEES_ON_CMD"')),
    ("Z20", "the on pair's command run in code", "expanded outside", ins("  $QF_FULL_ON_CMD")),
    ("Z21", "092 absent accepted again", "mig092=0",
     lambda t: _rep(t, "\n    " + MG_ABSENT + "\n", '\n    "mig092=0 "*) MG_G1=absent; ok "MG-G1 092 absent — a first deploy" ;;\n    '
                    + MG_ABSENT + "\n")),
    ("Z21", "an applied rule back in db_judge", "db_judge", lambda t: _rep(t, DJ_MG, DJ_MG + '  [ "${6:-same}" = "applied" ] && mg="same"\n')),
    ("Z21", "the one-row acceptance back", "lk_rows_judge",
     lambda t: _at(t, lambda l: l.startswith(K4B_EQ), lambda l: [l, '  elif [ "${sca%,*}" = "$scb" ]; then ok "$c one _schema_checks row added $w"'])),
    ("Z21", "mgledger named again", "mgledger", before_rb("# mgledger, as before")),
    ("Z21", "MG_CA2_SEEN back", "MG_CA2_SEEN", ins('  MG_CA2_SEEN=""')),
    ("Z22", "the summary's off pair, fees first", "the off pair",
     lambda t: _rep(_rep(_rep(t, SUM_FULL, "\n\0\n"), SUM_FEES, SUM_FULL), "\n\0\n", SUM_FEES)),
    ("Z22", "the put-back paragraph's key loop, fees first", "key loop",
     lambda t: _rep(t, PB_LOOP, PB_LOOP.replace(KEY_LOOP, "for k in quote_fees_enabled connection_quote_full_enabled; do"))),
    ("Z23", "an e-mail address written in", "e-mail", ins('  note "ME-CA1 x@example.invalid"')),
    ("Z23", "a credential assigned", "credential", ins('  api_key="notarealvalue"')),
    ("Z23", "the merchant id's key named", "credential", ins('  note "ME-CA1 ' + MERCHANT_KEY + '"')),
    ("Z23", "a capitalised word 5.18.107 never carried", "capitalised word", ins('  note "ME-CA1 Zyxwvut"')),
    ("Z23", "UGX in the owner's steps", "owner's steps", lambda t: _rep(t, OWN_IF, OWN_IF + '  echo "  the amounts in UGX"\n')),
    ("Z24", "a uCRM client not wrapped", "not wrapped",
     lambda t: _rep(t, GET_TOK, GET_TOK.replace("new DnbGetOnly(new CrmApiClient(", "new CrmApiClient(").replace("));", ");"))),
    ("Z24", "the wrapper passing a POST on", "DnbGetOnly",
     lambda t: _rep(t, GET_POST, GET_POST.replace('$this->no("POST");', "return $this->c->post($p, $x);"))),
]


def _base(ctx):
    """What Z23 compares with: 5.18.107's script (ctx src_text) — its numbers, e-mail addresses and capitalised words —
    the pin's catalogue (every item's name and match strings, every kit's plan) and root docs/77 §QF.16's amounts, read
    from Git at the development HEAD. Nothing of it is typed here."""
    src = ctx["src_text"]
    sl = src.lower()
    cat = json.loads(git(ctx["repo"], "show", f"{ctx['pin_full']}:{ctx['plugin']}/assets/shop/catalogue.json").decode())
    names, fees, plans = {}, [], []
    for it in cat.get("items", []):
        if not isinstance(it, dict):
            continue
        vals = [it.get("name")] + list(it.get("match") or []) + ([it.get("plan")] if it.get("kind") == "kit" else [])
        for v in vals:
            if isinstance(v, str) and v.strip():
                names[v.strip().lower()] = sl.count(v.strip().lower())
        if it.get("kind") == "fee" and isinstance(it.get("name"), str) and it["name"].strip():
            fees.append(it["name"].strip().lower())
        if it.get("kind") == "kit" and isinstance(it.get("plan"), str) and it["plan"].strip():
            plans.append(it["plan"].strip().lower())
    if not fees or not plans or any(names[s] for s in fees + plans) or not re.fullmatch(r"[a-z0-9 ()+.,-]+", fees[0]):
        raise SystemExit("PART Z: the pin's catalogue gives no fee or no kit plan, or 5.18.107's script names one — Z23 would "
                         "judge nothing")
    d = git(ctx["dev"], "show", "HEAD:" + DESIGN).decode()
    i = d.find("\n### QF.16 ")
    j = d.find("\n### ", i + 1)
    am = sorted(set(re.findall(r"(?<![\d,])\d{1,3}(?:,\d{3})+(?![\d,])", d[i:j]))) if 0 <= i < j else []
    if not am:
        raise SystemExit("PART Z: root docs/77 §QF.16 gives no amount at the development HEAD — Z23 would judge nothing")
    amounts = []
    for a in am:
        for x in (a, a.replace(",", "")):
            rx = re.compile(r"(?<![0-9,])" + re.escape(x) + r"(?![0-9])")
            amounts.append((rx, len(rx.findall(src))))
    nums = set(NUM.findall(src))
    return {"names": sorted(names.items()), "amounts": amounts, "nums": nums, "mails": set(MAIL.findall(src)),
            "words": set(WORD.findall(src)) | set(NEW_WORDS), "fee": fees[0], "amount": am[0],
            "four": sorted(n for n in nums if re.fullmatch(r"\d{4}", n))[0],
            "newnum": next(str(k) for k in range(10000, 100000) if str(k) not in nums),
            "gitids": {ctx["pin_full"][:7]}}


def _private_controls(base):
    """Z23's weakened copies that plant what Git gives (a fee's name, lower case; a §QF.16 amount) or what 5.18.107's
    script never carried (a number) — in memory only, never written, never shown"""
    return [("Z23", "a fee's name of the pin's catalogue", "a name of the pin's catalogue", ins(f'  note "ME-CA1 {base["fee"]}"')),
            ("Z23", "an amount of §QF.16", "an amount of root docs/77", ins(f'  note "ME-CA1 {base["amount"]}"')),
            ("Z23", "a number 5.18.107's script never carried", "number(s) of four or more digits",
             ins(f'  note "ME-CA1 {base["newnum"]}"')),
            ("Z23", "four carried digits in the owner's steps", "owner's steps",
             lambda t: _rep(t, OWN_IF, OWN_IF + f'  echo "  by {base["four"]}"\n'))]


def apply(doc, ctx):
    import partDV
    if tuple(partDV.DISPLAY_VARS) != DISPLAY_VARS:
        raise SystemExit("PART Z: DISPLAY_VARS is not partDV's list")
    if (ctx.get("h_title"), tuple(ctx.get("h_steps") or ()), ctx.get("h_own"), ctx.get("h_owner_head")) != \
            (TITLE, STEPS, OWN_CHECKS, OWNER_HEAD):
        raise SystemExit("PART Z: the title, the owner's steps or the headings are not the ones partH printed")
    mg = ctx.get("mg108") or {}
    left = (set(mg.get("retired_code", ())) - set(CODE_RETIRED) - set(Z21_GONE)) | (set(mg.get("gone_text", ())) - set(T8_GONE))
    if not mg.get("retired_code") or not mg.get("gone_text") or left:
        raise SystemExit(f"PART Z: partMG's retired names are not all Z5's, Z18's or Z21's: {sorted(left)}")
    sha = ctx.get("qf_interim_sha") or ""
    if len(sha) != 12 or doc.t.count(f'QF_INTERIM_SHA="{sha}"   #') != 1 or doc.t.count(sha) != 1:
        raise SystemExit("PART Z: QF-O12's interim prefix (partR) is not QF_INTERIM_SHA's value alone")
    base = _base(ctx)
    bad = rules(doc.t, base)
    if bad:
        raise SystemExit(f"PART Z: {len(bad)} refusal(s): " + "; ".join(f"{z}: {m}" for z, m in bad[:30]))
    controls = CONTROLS + _private_controls(base)
    for z, what, why, weak in controls:
        got = rules(weak(doc.t), base)
        if sorted({g for g, _ in got}) != [z] or not any(why in m for g, m in got):
            raise SystemExit(f"PART Z CONTROL ({what}): refused for {sorted({g for g, _ in got}) or 'nothing'}, not {z} alone "
                             f"for its own reason ({why!r}): {[m[:100] for _, m in got][:3]}")
    if sorted({c[0] for c in controls}) != sorted(f"Z{k}" for k in range(1, NRULES + 1)):
        raise SystemExit("PART Z: a rule has no weakened copy")
    ctx.update(z_rules=NRULES, z_controls=len(controls))
