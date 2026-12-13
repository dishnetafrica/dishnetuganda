# Part DV — the named display variables (root docs/77 §QF.15.3 QD14, QD15, QD24, QD25, QD28, QD32; root docs/76 §T.8's
# rule, carried): one variable per new printed command, each assigned exactly once and expanded only inside display
# text — keepcheck108.py's DISPLAY_VARS is this same list, read by K1 and K5. Carried from wip/derive-5.18.107/partDV.py,
# whose edits are spent (they turned partR's 5.18.107 literals into variables); what is reused is its mechanism and its
# result checks, re-pointed. 5.18.108's:
#   QF_RESTORE_CMD                          QD25's restore of the three tax texts the switch-on wording kept — printed by
#                                           rb_pre108 and the put-back paragraph where needed (QD14); top level, beside
#                                           QF_WRAPPER, where 5.18.107's three wrapper commands were
#   QF_FULL_OFF_CMD, QF_FEES_OFF_CMD        QD14's off pair before a rollback (rb_pre108, pb_para, the summary's rollback
#                                           paragraph), connection_quote_full_enabled first; QF_FULL_OFF_CMD alone is also
#                                           QD32's remedy for a Part QF fault (the summary says so; partH may print it)
#   QF_FEES_ON_CMD, QF_FULL_ON_CMD          QD24's on pair, §QF.16 step 5, quote_fees_enabled first (partH prints them)
#   QF_FULL_REPAIR_CMD, QF_FEES_REPAIR_CMD  QD14's repair after a rollback that left a switch on: 5.18.108's own set_config
#                                           from the release commit against the data folder (rb108, pb_para)
# Retired (QD15; K and Q on, kept by the rollback, their switch-on spent): BD_OFF_CMD, BD_DRAIN_CMD, W1_ON_CMD, K_OFF_CMD,
# Q_OFF_CMD, K_ON_CMD, Q_ON_CMD. The six set_config commands are assigned by owner_cmds — partR carries 5.18.107's byte for
# byte and this part rewrites it — which assigns nothing while the book's owner or the data folder is not known. Every
# printing site expands a variable directly in echo's or printf's arguments: never through another assignment, never as
# a command word. K5 accepts each only in its known form: QF_RESTORE_CMD by its literal right-hand side (DV_RHS), the four
# on/off ones by 5.18.107's set_config form (DV_OWNER), the two repairs by REPAIR_RHS below (a form keepcheck108 adds).
import re
from d108lib import git

DISPLAY_VARS = ["QF_RESTORE_CMD", "QF_FULL_OFF_CMD", "QF_FEES_OFF_CMD", "QF_FEES_ON_CMD", "QF_FULL_ON_CMD",
                "QF_FULL_REPAIR_CMD", "QF_FEES_REPAIR_CMD"]
RETIRED_VARS = ["BD_OFF_CMD", "BD_DRAIN_CMD", "W1_ON_CMD", "K_OFF_CMD", "Q_OFF_CMD", "K_ON_CMD", "Q_ON_CMD"]
LEFT_FOR_PARTH = ["K_ON_CMD", "Q_ON_CMD", "W1_ON_CMD"]   # expanded once each in 5.18.107's owner steps, which partH rewrites
# (variable, key, value, log label) — the four on/off commands, in K5's DV_OWNER form
OWNER_FORMS = [("QF_FULL_OFF_CMD", "connection_quote_full_enabled", "0", "setoff"),
               ("QF_FEES_OFF_CMD", "quote_fees_enabled", "0", "setoff"),
               ("QF_FEES_ON_CMD", "quote_fees_enabled", "1", "seton"),
               ("QF_FULL_ON_CMD", "connection_quote_full_enabled", "1", "seton")]
REPAIR_FORMS = [("QF_FULL_REPAIR_CMD", "connection_quote_full_enabled"), ("QF_FEES_REPAIR_CMD", "quote_fees_enabled")]
# expansions ("$VAR" followed by its closing quote) before partH runs: partR's sites only
# QF_RESTORE_CMD: rb_pre108, pb_para, and rb108 after the put-back (the derivation's review, S4)
BEFORE_PARTH = {"QF_RESTORE_CMD": 3, "QF_FULL_OFF_CMD": 3, "QF_FEES_OFF_CMD": 3, "QF_FEES_ON_CMD": 0, "QF_FULL_ON_CMD": 0,
                "QF_FULL_REPAIR_CMD": 2, "QF_FEES_REPAIR_CMD": 2}
OWNER_CMDS_SITES = 6   # rb_pre108, rb108, pb_para, the summary's rollback paragraph — and partH's two, still 5.18.107's

RESTORE_RHS = "cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)"
SC = "php $IN_CONTAINER/tools/set_config.php --key"
CUT = "2>&1 | sed '/^  AI SETTINGS\\$/,\\$d'"


def owner_rhs(key, val, lab):
    """K5's DV_OWNER form, as 5.18.107 printed K's and Q's commands."""
    return f"docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER {SC} {key} --value {val} {CUT} $(LOGW {lab}-{key})"


# The repair (QD14): the release commit's lib/, profiles/ and tools/ from Git, into a folder of the book's owner's own in
# the container's /tmp (mktemp), its tools/set_config.php run there against the LIVE data folder (DN_DATA_DIR) with a vault
# of its own in that folder (DN_VAULT_FILE: PluginConfig::load refreshes the vault it names, and the live one must not be
# refreshed from a tree that holds no plugin configuration), the folder removed after, its exit status kept; output cut
# where the settings listing begins; its own log in $OUT. Written once here with __KEY__; the escapes are the shell's own
# inside a double-quoted assignment, so the printed command reads 'd=$(mktemp -d) && …'.
REPAIR_RHS = (r"""git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c 'd=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r' _ $PDD_IN $PLUGIN __KEY__ """
              + CUT + " $(LOGW repair-__KEY__)")

TOP_107 = (
    "# 5.18.107 (root docs/76 §T.8): the named display variables — one per new printed command, each assigned exactly once\n"
    "# and expanded only inside display text (K1 and K5 read the same list): §T.7 step 4's switch-off and drain reading, and\n"
    "# §T.9's owner step 3; owner_cmds (with the rollback's helpers) assigns the four set_config commands once the book's\n"
    "# owner is known. Printed alone on their lines, never run by this script.\n"
    "BD_OFF_CMD=\"cd $REPO && bash $QF_WRAPPER set ai_burst_merge_enabled 0\"\n"
    "BD_DRAIN_CMD=\"cd $REPO && bash $QF_WRAPPER --check burst-drain\"\n"
    "W1_ON_CMD=\"cd $REPO && bash $QF_WRAPPER set ai_burst_merge_enabled 1\"\n")
TOP_108 = (
    "# 5.18.108 (root docs/77 §QF.15.3 QD14, QD25; root docs/76 §T.8's rule, carried): the named display variables — one per\n"
    "# new printed command, each assigned exactly once and expanded only inside display text (K1 and K5 read the same list):\n"
    "# here QD25's restore of the three tax texts the switch-on wording kept (rb_pre108 and the put-back paragraph print it\n"
    "# where needed), its log in $OUT beside the one it keeps in /root/dnb-sales; owner_cmds (with the rollback's helpers)\n"
    "# assigns the six set_config commands once the book's owner and the data folder are known. Printed alone on their\n"
    "# lines, never run by this script. 5.18.107's three wrapper commands retired with the drain (root docs/77 §QF.15.3 QD15).\n"
    f"QF_RESTORE_CMD=\"{RESTORE_RHS}\"\n")

OWNER_CMDS_107 = (
    "# owner_cmds — 5.18.107 (root docs/76 §T.7 step 5, §T.8, §T.9 steps 1 and 2): the owner's own set_config commands, as\n"
    "# the book's owner on the live data folder, each with its output cut where the settings listing begins and its own log:\n"
    "# K_OFF_CMD and Q_OFF_CMD turn K's and Q's switches off (--value 0), K_ON_CMD and Q_ON_CMD turn them on (--value 1).\n"
    "# Named display variables, each assigned here and nowhere else; printed alone on their lines, never run by this script.\n"
    "# Returns 1, assigning nothing, while the book's owner or the data folder is not known.\n"
    "owner_cmds() {\n"
    "  [ -n \"${DB_OWNER:-}\" ] && [ -n \"${PDD_IN:-}\" ] || return 1\n"
    f"  K_OFF_CMD=\"{owner_rhs('quoted_no_prices_enabled', '0', 'setoff')}\"\n"
    f"  Q_OFF_CMD=\"{owner_rhs('connection_quote_enabled', '0', 'setoff')}\"\n"
    f"  K_ON_CMD=\"{owner_rhs('quoted_no_prices_enabled', '1', 'seton')}\"\n"
    f"  Q_ON_CMD=\"{owner_rhs('connection_quote_enabled', '1', 'seton')}\"\n"
    "}\n")
OWNER_CMDS_108 = (
    "# owner_cmds — 5.18.108 (root docs/77 §QF.15.3 QD14, QD24, QD32): the owner's own set_config commands for Part QF's two\n"
    "# switches, as the book's owner on the live data folder, each with its output cut where the settings listing begins\n"
    "# and its own log in $OUT (LOGW; never /root/dnb-sales, the wrapper's folder). QF_FULL_OFF_CMD and QF_FEES_OFF_CMD turn\n"
    "# them off (--value 0, connection_quote_full_enabled first: 5.18.108's set_config refuses the other order — and the\n"
    "# first alone is QD32's remedy for a Part QF fault); QF_FEES_ON_CMD and QF_FULL_ON_CMD turn them on (--value 1,\n"
    "# quote_fees_enabled first) — each through the installed tools/set_config.php, 5.18.108's while it serves.\n"
    "# QF_FULL_REPAIR_CMD and QF_FEES_REPAIR_CMD are the repair after a rollback that left one on: 5.18.108's own set_config\n"
    "# from the release commit (its lib/, profiles/ and tools/ from Git into a folder of the owner's own in the container's\n"
    "# /tmp, removed after) against the live data folder, with a vault of its own in that folder, so it writes the KYC file\n"
    "# and the store row and nothing else — never a hand edit of one file. Named display variables, each assigned here and\n"
    "# nowhere else; printed alone on their lines, never run by this script. Returns 1, assigning nothing, while the book's\n"
    "# owner or the data folder is not known.\n"
    "owner_cmds() {\n"
    "  [ -n \"${DB_OWNER:-}\" ] && [ -n \"${PDD_IN:-}\" ] || return 1\n"
    + "".join(f"  {v}=\"{owner_rhs(k, val, lab)}\"\n" for v, k, val, lab in OWNER_FORMS)
    + "".join(f"  {v}=\"{REPAIR_RHS.replace('__KEY__', k)}\"\n" for v, k in REPAIR_FORMS)
    + "}\n")


def apply(doc, ctx):
    repo, plugin, base, pin, dev = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"], ctx["dev"]
    show = lambda c, f: git(repo, "show", f"{c}:{plugin}/{f}").decode()

    # ── from Git: what each form rests on ──
    sp, sb = show(pin, "tools/set_config.php"), show(base, "tools/set_config.php")
    for k in ("quote_fees_enabled", "connection_quote_full_enabled"):
        if sp.count(f"'{k}' => ['bool',") != 1 or k in sb:
            raise SystemExit(f"partDV: {k} is not managed by the pin's set_config alone — the on/off forms rest on it")
    for s, what in (("    echo \"\\n  AI SETTINGS\\n\\n\";", "the settings listing's heading (the cut)"),
                    ("else                 echo \"\\n  \" . $key . \" = \" . $new . \"\\n\";", "the saved line ('It prints the line')"),
                    ("Not yet: quote_fees_enabled is off. Switch quote_fees_enabled on first, then this. Nothing was saved.", "the on order"),
                    ("Not yet: connection_quote_full_enabled is on. Switch it off first, then this. Nothing was saved.", "the off order"),
                    ("$root = dirname(__DIR__);", "its root, the folder above tools/ (the repair's tree)"),
                    ("$dataDir = cliDataDir($root);", "its data folder, cliDataDir's")):
        if sp.count(s) != 1:
            raise SystemExit(f"partDV: the pin's set_config does not hold {what} once")
    if "if ($explicit !== '') return rtrim($explicit, '/');" not in show(pin, "lib/bootstrap_data.php") \
            or "$explicit = (string)getenv('DN_DATA_DIR');" not in show(pin, "lib/bootstrap_data.php"):
        raise SystemExit("partDV: the pin's cliDataDir does not take DN_DATA_DIR first — the repair's data folder rests on it")
    cv = show(pin, "lib/ConfigVault.php")
    if "$override = (string)getenv('DN_VAULT_FILE');" not in cv or "if ($override !== '') return $override;" not in cv:
        raise SystemExit("partDV: the pin's ConfigVault::path does not take DN_VAULT_FILE first — the repair's own vault rests on it")
    pc = show(pin, "lib/PluginConfig.php")
    if "[$ok, $err] = self::writeKycFile($path, $existing);" not in pc or "self::mirrorToStore($dataDir, $existing, $cleared);" not in pc:
        raise SystemExit("partDV: the pin's saveOverrides does not write the KYC file and the store row together (QD14)")
    trees = git(repo, "ls-tree", "-d", "--name-only", pin, f"{plugin}/lib", f"{plugin}/profiles", f"{plugin}/tools").decode().split()
    if sorted(trees) != sorted(f"{plugin}/{d}" for d in ("lib", "profiles", "tools")):
        raise SystemExit("partDV: the pin does not hold lib/, profiles/ and tools/ as trees — the repair's archive names them")
    # QD25's restore, as the development branch carries it (a root script, never in the release commit)
    rs = git(dev, "show", "HEAD:scripts/qf-wording-restore.sh").decode()
    for s, what in (("#   cd /opt/dishnet && bash scripts/qf-wording-restore.sh\n", "its own command, as its header gives it"),
                    ('[ "$#" -eq 0 ] || refuse "it takes no arguments"', "no argument"),
                    ("pgrep -f 'deploy-5\\.18\\.[0-9]+\\.sh'", "its refusal while a deploy script runs"),
                    ('case "$VER" in 5.18.108|5.18.107) ;;', "both trees"),
                    ('LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"', "its own log folder"),
                    ("Type RESTORE", "its typed RESTORE")):
        if rs.count(s) != 1:
            raise SystemExit(f"partDV: scripts/qf-wording-restore.sh does not hold {what} once")
    if re.search(r"deploy-5\.18\.[0-9]+\.sh", "tee /root/dnb-5.18.108/qf-wording-restore-20261211T000000Z.log"):
        raise SystemExit("partDV: the restore's own log name would match its own deploy-script refusal")
    git(dev, "cat-file", "-e", "HEAD:scripts/qf-wording.php")
    if "tax-wording-restore" in TOP_108 + OWNER_CMDS_108:
        raise SystemExit("partDV: scripts/tax-wording-restore.sh is not QD25's restore (it brings back the texts of before 11 Dec)")

    # ── the top level: the three wrapper commands out, the restore in ──
    doc.sub(TOP_107, TOP_108, why="DV: the top-level display variables (QD15, QD25)")
    # ── owner_cmds: K's and Q's four out, Part QF's six in (partR carried 5.18.107's byte for byte) ──
    doc.sub(OWNER_CMDS_107, OWNER_CMDS_108, why="DV: owner_cmds for Part QF's two switches (QD14, QD24)")

    # ── the result ──
    t = doc.t
    for v in DISPLAY_VARS:
        n = len(re.findall(rf"(?m)^\s*{v}=", t))
        if n != 1:
            raise SystemExit(f"partDV: {v} is assigned {n} times, not once")
    for v, k, val, lab in OWNER_FORMS:
        if t.count(f"  {v}=\"{owner_rhs(k, val, lab)}\"\n") != 1:
            raise SystemExit(f"partDV: {v} does not hold its DV_OWNER form")
    for v, k in REPAIR_FORMS:
        if t.count(f"  {v}=\"{REPAIR_RHS.replace('__KEY__', k)}\"\n") != 1:
            raise SystemExit(f"partDV: {v} does not hold the repair's form")
    if t.count(f"\nQF_RESTORE_CMD=\"{RESTORE_RHS}\"\n") != 1:
        raise SystemExit("partDV: QF_RESTORE_CMD does not hold its command")
    for v, n in BEFORE_PARTH.items():
        got = len(re.findall(rf"\$\{{?{v}\}}?\"", t))
        if got != n:
            raise SystemExit(f"partDV: {v} is expanded {got} times, expected {n} before partH")
    for v in RETIRED_VARS:
        if re.search(rf"(?m)^\s*{v}=", t):
            raise SystemExit(f"partDV: {v} is still assigned")
        got = len(re.findall(rf"\$\{{?{v}\b", t))
        if got != (1 if v in LEFT_FOR_PARTH else 0):
            raise SystemExit(f"partDV: {v} is expanded {got} times — expected {'once (partH rewrites it)' if v in LEFT_FOR_PARTH else 'nowhere'}")
    n = len(re.findall(r"(?m)^\s*(?:el)?if owner_cmds; then$", t))
    if n != OWNER_CMDS_SITES:
        raise SystemExit(f"partDV: owner_cmds is the condition of {n} sites, not {OWNER_CMDS_SITES} before partH")
    # the off pair is printed full first at each of its three sites; the on pair nowhere yet (partH's)
    fo = [m.start() for m in re.finditer(r"\$QF_FULL_OFF_CMD\"", t)]
    fe = [m.start() for m in re.finditer(r"\$QF_FEES_OFF_CMD\"", t)]
    seq = [x for _, x in sorted([(p, "full") for p in fo] + [(p, "fees") for p in fe])]
    if seq != ["full", "fees"] * 3:
        raise SystemExit(f"partDV: the off pair is not printed full, then fees, at three sites: {seq}")
    for s in ("--key quoted_no_prices_enabled --value", "--key connection_quote_enabled --value", "$(LOGW setoff-quoted_no_prices_enabled)",
              "bash $QF_WRAPPER set ai_burst_merge_enabled", "bash $QF_WRAPPER --check burst-drain", "K_OFF_CMD and Q_OFF_CMD turn"):
        doc.mustnot(s, why="a 5.18.107-only display command partDV replaced")
    for s in ("/root/dnb-sales/", "tax-wording-restore"):
        if s in OWNER_CMDS_108.split("owner_cmds() {")[1] or s in RESTORE_RHS:
            raise SystemExit(f"partDV: a command names {s!r}")
