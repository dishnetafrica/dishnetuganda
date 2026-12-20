# Part DV — the named display variables, for 5.18.109 (root docs/81 §R.6.3 RD19, RD22; §R.6.5 RD31, RD34, RD36–RD39,
# RVC-4, RVS-11; root docs/76 §T.8's rule, carried): one variable per printed write command, each assigned exactly once
# and expanded only inside display text — never run by the script, each printed alone with text between (root docs/44
# §16.9). Carried from wip/derive-5.18.108/partDV.py, whose edits are spent (they turned 5.18.107's top-level wrapper
# commands and owner_cmds into 5.18.108's); its mechanism, its forms and its Git assertions are reused, re-pointed
# (wip/derive-5.18.109/MAP.md, partDV; CRITIC.md §1 RD31, RD34, RD36–RD38, RVS-11; §4 item 8; HANDOFF.md "For partDV"
# and "Display variables"). Both anchors are 5.18.108's own text: owner_cmds, which partR carried byte for byte, and the
# top-level block partR left in place. 5.18.108's edits are not re-run (§R.6.1).
#   owner_cmds — its carried guard kept: it returns 1, assigning nothing, while the book's owner or the data folder is
#   not known; otherwise it assigns every variable below on every call (rb_var reads eight of them under set -u):
#     QF_FULL_OFF_CMD, QF_FEES_OFF_CMD, QF_FEES_ON_CMD,   Part QF's off and on pairs, byte for byte (RD7, RD19, RD22)
#       QF_FULL_ON_CMD
#     EC_OFF_CMD, WB_OFF_CMD, CS_OFF_CMD                   E, V and U at 0 through the installed set_config (RD19)
#     EC_REPAIR_CMD, WB_REPAIR_CMD, CS_REPAIR_CMD          the same through the pin's set_config from the release
#                                                          commit's git archive, in the owner's own mktemp folder,
#                                                          value 0, never --clear (RD8, RD31, RVC-4)
#     EC_ON_CMD, CS_ON_CMD, WB_ON_CMD                      H0, H0b and H0c (RD22, RD33)
#     O15_SET_CMD, O15_CLEAR_CMD                           ai_plan_exclude_ids: ctx["o15_ids"], never typed (RD38);
#                                                          cleared, RD34's remedy
#     KB1_DRY_CMD, KB1_CMD, KB2_DRY_CMD, KB2_CMD           tools/seed_knowledge.php --refresh-seeded --only=…
#                                                          [--dry-run] as the book's owner (RD37), the keys read from
#                                                          the release's own test of the two parts
#   FW_WORDING_CMD — at the top level, where 5.18.108's wording restore was: scripts/fw-wording.sh as its own header
#   gives it, with no LOGW (RVS-11). Measured: the release commit ships no fw-wording file and names the tool
#   scripts/fw-wording.sh (its set_config's help); it is a root script of the development branch, beside this one.
# Retired: QF_RESTORE_CMD and its block (RD39), QF_FULL_REPAIR_CMD and QF_FEES_REPAIR_CMD (RD7). Every assigned
# command that names tools/set_config.php carries the filter (RD36). This part prints nothing: the printing sites are
# partR's, partEVU's, partFW's and partH's (HANDOFF.md's table; ctx["dv109"]["printed_by"] for partZ and keepcheck109).
import json, re, textwrap
from d109lib import git

QF = ["connection_quote_full_enabled", "quote_fees_enabled"]                       # RD19's order: the full one first
EVU = ["existing_customer_enabled", "winback_ended_enabled", "customer_standing_enabled"]   # Parts E, V and U
O15_KEY = "ai_plan_exclude_ids"
SW8 = QF + ["quoted_no_prices_enabled", "connection_quote_enabled", "ai_burst_merge_enabled"] + EVU   # K1's switches
# 5.18.108's four, carried byte for byte: (variable, key, value, log label)
QF_CARRIED = [("QF_FULL_OFF_CMD", QF[0], "0", "setoff"), ("QF_FEES_OFF_CMD", QF[1], "0", "setoff"),
              ("QF_FEES_ON_CMD", QF[1], "1", "seton"), ("QF_FULL_ON_CMD", QF[0], "1", "seton")]
QF_REPAIR_108 = [("QF_FULL_REPAIR_CMD", QF[0]), ("QF_FEES_REPAIR_CMD", QF[1])]          # retired (RD7)
EVU_OFF = [("EC_OFF_CMD", EVU[0]), ("WB_OFF_CMD", EVU[1]), ("CS_OFF_CMD", EVU[2])]
EVU_REPAIR = [("EC_REPAIR_CMD", EVU[0]), ("WB_REPAIR_CMD", EVU[1]), ("CS_REPAIR_CMD", EVU[2])]
EVU_ON = [("EC_ON_CMD", EVU[0]), ("CS_ON_CMD", EVU[2]), ("WB_ON_CMD", EVU[1])]          # H0, H0b, H0c (RD22)
KB_VARS = [("KB1_DRY_CMD", 0, True), ("KB1_CMD", 0, False), ("KB2_DRY_CMD", 1, True), ("KB2_CMD", 1, False)]
RETIRED = ["QF_RESTORE_CMD", "QF_FULL_REPAIR_CMD", "QF_FEES_REPAIR_CMD"]
RETIRED_107 = ["BD_OFF_CMD", "BD_DRAIN_CMD", "W1_ON_CMD", "K_OFF_CMD", "Q_OFF_CMD", "K_ON_CMD", "Q_ON_CMD"]
# where each is printed (HANDOFF.md's table), for partZ and keepcheck109; this part asserts only what exists now
PRINTED_BY = {"QF_FULL_OFF_CMD": "rb_var (rb_pre109, pb_para, the summary, rb109)",
              "QF_FEES_OFF_CMD": "rb_var (rb_pre109, pb_para, the summary, rb109)",
              "QF_FEES_ON_CMD": "partH's switch-on step (RD22, RVS-12)", "QF_FULL_ON_CMD": "partH's switch-on step (RD22, RVS-12)",
              "EC_OFF_CMD": "rb_var (rb_pre109, pb_para, the summary)", "WB_OFF_CMD": "rb_var (rb_pre109, pb_para, the summary)",
              "CS_OFF_CMD": "rb_var (rb_pre109, pb_para, the summary)",
              "EC_REPAIR_CMD": "evu_repair (EVU-G1, EVU-B1) and rb_var (rb109, pb_para)",
              "WB_REPAIR_CMD": "evu_repair (EVU-G1, EVU-B1) and rb_var (rb109, pb_para)",
              "CS_REPAIR_CMD": "evu_repair (EVU-G1, EVU-B1) and rb_var (rb109, pb_para)",
              "EC_ON_CMD": "partH, H0", "CS_ON_CMD": "partH, H0b", "WB_ON_CMD": "partH, H0c (RD33, RVC-16)",
              "O15_SET_CMD": "partH's same-day step (RD22, RD38)", "O15_CLEAR_CMD": "partFW, O15-CA1's RD34 FAIL",
              "FW_WORDING_CMD": "partH (RD22, RD32)", "KB1_DRY_CMD": "partH (RD22, RD37)", "KB1_CMD": "partH (RD22, RD37)",
              "KB2_DRY_CMD": "partH (RD22, RD37)", "KB2_CMD": "partH (RD22, RD37)"}

SC = "php $IN_CONTAINER/tools/set_config.php --key"
CUT = "2>&1 | sed '/^  AI SETTINGS\\$/,\\$d'"            # RD36's filter, as the script's double quotes hold it
GUARD = '  [ -n "${DB_OWNER:-}" ] && [ -n "${PDD_IN:-}" ] || return 1\n'   # carried: the known-owner rule


def owner_rhs(key, val, lab):
    """5.18.108's DV_OWNER form (K5), carried: the installed set_config, as the book's owner, on the live data folder."""
    return f"docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER {SC} {key} --value {val} {CUT} $(LOGW {lab}-{key})"


def clear_rhs(key):
    """The same form with --clear in place of --value (RD34's remedy; set_config prints '<key> cleared')."""
    return f"docker exec -u $DB_OWNER -e DN_DATA_DIR=$PDD_IN $CONTAINER {SC} {key} --clear {CUT} $(LOGW clear-{key})"


# The repair (RD8, RD31, RVC-4), 5.18.108's REPAIR_RHS byte for byte, re-keyed: the release commit's lib/, profiles/ and
# tools/ from Git into a folder of the book's owner's own in the container's /tmp (mktemp), its tools/set_config.php run
# there against the LIVE data folder (DN_DATA_DIR) with a vault of its own in that folder (DN_VAULT_FILE), value 0, the
# folder removed after, its exit status kept; output cut where the settings listing begins; its own log in $OUT.
REPAIR_RHS = (r"""git -C $REPO archive $EXPECTED_PLUGIN_COMMIT $PLUGIN/lib $PLUGIN/profiles $PLUGIN/tools | docker exec -i -u $DB_OWNER $CONTAINER sh -c 'd=\$(mktemp -d) && tar -xf - -C \"\$d\" && DN_DATA_DIR=\"\$1\" DN_VAULT_FILE=\"\$d/vault.json\" php \"\$d/\$2/tools/set_config.php\" --key \"\$3\" --value 0; r=\$?; [ -z \"\$d\" ] || rm -rf -- \"\$d\"; exit \$r' _ $PDD_IN $PLUGIN __KEY__ """
              + CUT + " $(LOGW repair-__KEY__)")


def kb_rhs(keys, part, dry):
    """RD37: the pin's seed tool as installed, as the book's owner; it finds the data folder itself (getDataDir)."""
    return (f"docker exec -u $DB_OWNER $CONTAINER php $IN_CONTAINER/tools/seed_knowledge.php --refresh-seeded "
            f"--only={','.join(keys)}{' --dry-run' if dry else ''} $(LOGW knowledge-part{part + 1}{'-dry-run' if dry else ''})")


FW_RHS = "cd $REPO && git pull origin $BRANCH && bash scripts/fw-wording.sh"   # its header's form, its literals named
TOP_START = "# 5.18.108 (root docs/77 §QF.15.3 QD14, QD25; root docs/76 §T.8's rule, carried): the named display variables"
RESTORE_LINE = 'QF_RESTORE_CMD="cd $REPO && bash scripts/qf-wording-restore.sh $(LOGW qf-wording-restore)"\n'
OC_START = "# owner_cmds — 5.18.108 (root docs/77 §QF.15.3 QD14, QD24, QD32): "
RB_VAR_HEAD = "# rb_var KEY off|repair —"
WORD = re.compile(r"(?<![A-Za-z0-9_])[A-Z][a-z]{2,}(?![A-Za-z0-9_])")       # partZ's Z23 capitalised word
NUM = re.compile(r"(?<![0-9A-Za-z_])\d{1,3}(?:,\d{3})+(?![0-9])|(?<![0-9A-Za-z_.])\d{4,}(?![0-9A-Za-z_])")
ACT = [re.compile(r"\b(?:set|on|off|skip|erase)\s+[\"']?(" + "|".join(SW8 + [O15_KEY]) + r")\b"),
       re.compile(r"--key(?:\s+|=)[\"']?(" + "|".join(SW8 + [O15_KEY]) + r")\b")]


def _cw(text, lead="# "):
    """One comment paragraph from plain words, wrapped to lines of at most 120 characters, each with LEAD."""
    out = textwrap.wrap(" ".join(text.split()), width=120, initial_indent=lead, subsequent_indent=lead,
                        break_long_words=False, break_on_hyphens=False)
    if any(len(l) > 120 for l in out):
        raise SystemExit(f"PART DV: a comment line is longer than 120 characters: {out[0][:60]!r}")
    return "\n".join(out) + "\n"


TOP_COMMENT = _cw(
    "5.18.109 (root docs/81 §R.6 RD22; §R.6.5 RVS-11; root docs/76 §T.8's rule, carried): the named display variables — "
    "one per printed write command, each assigned exactly once and expanded only inside display text (K1 and K5 read the "
    "same list). At the top level, the owner's same-day wording step: scripts/fw-wording.sh as its own header gives it, "
    "from this checkout after a pull of the branch (it is a root script beside this one, not part of the release "
    "commit), with no LOGW — it asks you to type YES, refuses while a deploy script runs and keeps its own log in "
    "/root/dnb-sales; that log carries the fee's amount, so none of its output goes into this run's folder. owner_cmds "
    "(with the rollback's helpers) assigns every set_config, Knowledge Base and repair command once the book's owner and "
    "the data folder are known. Printed alone on their lines, never run by this script. 5.18.108's wording restore is "
    "retired (root docs/81 §R.6.5 RD39).")
OC_COMMENT = _cw(
    "owner_cmds — 5.18.109 (root docs/81 §R.6 RD19, RD22; §R.6.5 RD31, RD34, RD36–RD38, RVC-4), carried from 5.18.108's "
    "(root docs/77 §QF.15.3 QD14, QD24, QD32): the owner's own commands, as the book's owner, each with its own log in "
    "$OUT (LOGW; never /root/dnb-sales) and every set_config's output cut where the settings listing begins (RD36). Part "
    "QF's: QF_FULL_OFF_CMD and QF_FEES_OFF_CMD turn its two switches off (--value 0, connection_quote_full_enabled first: "
    "either release's set_config refuses the other order, and the first alone is the remedy for a Part QF fault); "
    "QF_FEES_ON_CMD and QF_FULL_ON_CMD turn them on (--value 1, quote_fees_enabled first) — through the installed "
    "tools/set_config.php on the live data folder, which manages both on either release. Parts E, V and U's: EC_OFF_CMD, "
    "WB_OFF_CMD and CS_OFF_CMD turn existing_customer_enabled, winback_ended_enabled and customer_standing_enabled off "
    "through the installed set_config, 5.18.109's (RD19); EC_ON_CMD, CS_ON_CMD and WB_ON_CMD turn them on (H0, H0b, H0c; "
    "RD22); EC_REPAIR_CMD, WB_REPAIR_CMD and CS_REPAIR_CMD are the repair where the installed set_config does not manage "
    "them, as 5.18.108's does not: 5.18.109's own set_config from the release commit (its lib/, profiles/ and tools/ from "
    "Git into a folder of the owner's own in the container's /tmp, removed after; no migrations/, so it applies none) "
    "against the live data folder, with a vault of its own in that folder, value 0 — never --clear (RD31) — so it writes "
    "the KYC file and the store row and nothing else, never a hand edit of one file (RVC-4). O15's: O15_SET_CMD gives "
    "ai_plan_exclude_ids the owner's two confirmed plan ids (a derivation parameter, never a placeholder; RD38), and "
    "O15_CLEAR_CMD clears it (RD34's remedy). The Knowledge Base's: KB1_DRY_CMD and KB1_CMD (part 1, the fee and tax "
    "notes), KB2_DRY_CMD and KB2_CMD (part 2, the total, at the switch-on) — tools/seed_knowledge.php --refresh-seeded "
    "--only=…, the dry run first; the tool is given no data folder (getDataDir finds the one $PDD_IN names), and the dry "
    "run opens the live store (RD37). Named display variables, each assigned here and nowhere else, every one of them on "
    "every call that returns 0 (rb_var and the owner's steps expand them under set -u); printed alone on their lines, "
    "never run by this script. Returns 1, assigning nothing, while the book's owner or the data folder is not known.")


def _block(text, start, end_line, what):
    """The text from the one line starting with START to the end of END_LINE (its first occurrence after it)."""
    hits = [m.start() for m in re.finditer("(?m)^" + re.escape(start), text)]
    if len(hits) != 1:
        raise SystemExit(f"PART DV: {what}'s first line occurs {len(hits)} times, not once")
    j = text.find(end_line, hits[0])
    if j < 0:
        raise SystemExit(f"PART DV: {what} has no end after its first line")
    return text[hits[0]: j + len(end_line)]


def _unq(s):
    """What bash's double quotes make of S: a backslash before $, `, " or \\ is dropped; expansions stay as written."""
    return re.sub(r'\\([$`"\\])', r"\1", s)


def apply(doc, ctx):
    repo, plugin, base, pin, dev = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"], ctx["dev"]
    show = lambda c, f: git(repo, "show", f"{c}:{plugin}/{f}").decode()
    devshow = lambda f: git(dev, "show", f"HEAD:{f}").decode()

    def once(text, s, what):
        if text.count(s) != 1:
            raise SystemExit(f"PART DV: {what} does not hold {s[:90]!r} once (found {text.count(s)})")

    # ── Git: set_config at both commits — the forms rest on these ──
    sp, sb = show(pin, "tools/set_config.php"), show(base, "tools/set_config.php")
    for txt, c in ((sb, "3767406's set_config"), (sp, "the pin's set_config")):
        for s in ('    echo "\\n  AI SETTINGS\\n\\n";',                                     # the filter's cut (RD36)
                  'else                 echo "\\n  " . $key . " = " . $new . "\\n";',    # "it prints the line"
                  "Not yet: quote_fees_enabled is off. Switch quote_fees_enabled on first, then this. Nothing was saved.",
                  "Not yet: connection_quote_full_enabled is on. Switch it off first, then this. Nothing was saved.",
                  f"    '{QF[0]}' => ['bool',", f"    '{QF[1]}' => ['bool',"):
            once(txt, s, c)                                                  # QF's pair runs on either (RD7, RD31)
    for k in EVU:
        once(sp, f"    '{k}' => ['bool',", "the pin's set_config")
        if k in sb:
            raise SystemExit(f"PART DV: 3767406's set_config names {k} — the repair rests on its refusing it (RD8)")
    once(sp, f"    '{O15_KEY}' => ['text',", "the pin's set_config")
    if O15_KEY in sb:
        raise SystemExit("PART DV: 3767406's set_config names ai_plan_exclude_ids")
    for s in ("$clear    = in_array('--clear', $args, true);",
              'if ($clear)          echo "\\n  " . $key . " cleared — back to the default.\\n";',
              "$o15 = FeeProducts::planExcludeIds(['ai_plan_exclude_ids' => $new]);", "$new = implode(',', $o15);",
              "chdir(dirname(__DIR__));", "$root = dirname(__DIR__);", "$dataDir = cliDataDir($root);",
              "scripts/fw-wording.sh"):
        once(sp, s, "the pin's set_config")
    for m in re.finditer(r"require_once\s+([^;]+);", sp):                          # the repair's archive holds them all
        if not re.fullmatch(r"(?:\$root|dirname\(__DIR__\)) \. '/lib/[A-Za-z_]+\.php'", m.group(1).strip()):
            raise SystemExit(f"PART DV: the pin's set_config requires {m.group(1)!r}, outside lib/")
    bd = show(pin, "lib/bootstrap_data.php")
    for s in ("    $explicit = (string)getenv('DN_DATA_DIR');", "    if ($explicit !== '') return rtrim($explicit, '/');"):
        once(bd, s, "the pin's cliDataDir (DN_DATA_DIR first: the repair's data folder)")
    cv = show(pin, "lib/ConfigVault.php")
    for s in ("$override = (string)getenv('DN_VAULT_FILE');", "if ($override !== '') return $override;"):
        once(cv, s, "the pin's ConfigVault::path (DN_VAULT_FILE first: the repair's own vault)")
    pc = show(pin, "lib/PluginConfig.php")
    for s in ("[$ok, $err] = self::writeKycFile($path, $existing);", "self::mirrorToStore($dataDir, $existing, $cleared);"):
        once(pc, s, "the pin's saveOverrides (the KYC file and the store row together)")
    ss = show(pin, "lib/SqliteStore.php")
    for s in ("$migrationsDir = dirname(__DIR__) . '/migrations';", "if (is_dir($migrationsDir)) {"):
        once(ss, s, "the pin's SqliteStore::create (no migrations/ in the archive: the repair applies none)")
    trees = git(repo, "ls-tree", "-d", "--name-only", pin, f"{plugin}/lib", f"{plugin}/profiles", f"{plugin}/tools").decode().split()
    if sorted(trees) != sorted(f"{plugin}/{d}" for d in ("lib", "profiles", "tools")):
        raise SystemExit("PART DV: the pin does not hold lib/, profiles/ and tools/ as trees — the repair's archive names them")

    # ── Git: O15's ids (RD38) — a parameter, never typed; the pin's own rule, and the authority's record ──
    ids = ctx["o15_ids"]
    if len(ids) != 2 or len(set(ids)) != 2 or any(type(i) is not int or i < 1 or i in (2, 3) for i in ids):
        raise SystemExit(f"PART DV: O15's ids must be two distinct positive whole numbers, neither 2 nor 3: {ids!r}")
    o15_value = ",".join(str(i) for i in ids)
    fp = show(pin, "lib/FeeProducts.php")
    rx = re.findall(r"!preg_match\('/(\^[^']*\$)/', \$v\)\) return \[\];", fp)
    if len(rx) != 1 or not re.fullmatch(rx[0], o15_value):
        raise SystemExit("PART DV: O15's value does not pass FeeProducts::planExcludeIds' own rule at the pin")
    once(fp, "return array_values(array_unique(array_map('intval', explode(',', $v))));", "the pin's planExcludeIds")
    d81 = devshow("docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md")
    rd38 = re.findall(r"\*\*RD38\.\*\* The two confirmed ids are a derivation parameter \(`([0-9,]+)`\)", d81)
    if rd38 != [o15_value]:
        raise SystemExit(f"PART DV: root docs/81 RD38's recorded ids {rd38} are not the parameter's {o15_value!r}")

    # ── Git: the Knowledge Base's two parts (RD37) — the keys from the release's own test, the tool, its data folder ──
    tk = show(pin, "tests/test_knowledge_seed.php")
    picks = re.findall(r"\$r = KnowledgeSeeder::apply\(\$fw, \$pick\(\[([^\]]*)\]\), true\);", tk)
    parts = [re.findall(r"'([A-Z_]+)'", p) for p in picks]
    if len(parts) < 2 or parts[2:] != [parts[0]] or not parts[0] or not parts[1] or set(parts[0]) & set(parts[1]):
        raise SystemExit(f"PART DV: the release's test does not give part 1, part 2 and part 1 again: {parts}")
    once(tk, "'step 5: two corrected, one added, none protected'", "the release's knowledge seed test")
    once(tk, "'the switch-on (step 8): TOTAL alone corrected, to the seed\\'s text');", "the release's knowledge seed test")
    i5, i8 = tk.index("'step 5: two"), tk.index("'the switch-on (step 8)")
    p1, p2 = [m.start() for m in re.finditer(r"\$r = KnowledgeSeeder::apply\(\$fw, \$pick\(", tk)][:2]
    if not p1 < i5 < p2 < i8:
        raise SystemExit("PART DV: the release's test does not run part 1 before step 5's check and part 2 before step 8's")
    d80 = devshow("docs/80-uganda-fee-wording-5-18-109-design.md")
    d80o = [x.split(",") for x in re.findall(r"seed_knowledge\.php --refresh-seeded\s+--only=([A-Z_,]+)`", d80)]
    if d80o != parts[:2]:
        raise SystemExit(f"PART DV: root docs/80 §FW.3.10's steps 5 and 8 name {d80o}, not the release test's {parts[:2]}")
    kb_parts = parts[:2]
    seedp = [str(i.get("item_key")) for i in json.loads(show(pin, "tools/knowledge_seed.json"))["items"]]
    seedb = [str(i.get("item_key")) for i in json.loads(show(base, "tools/knowledge_seed.json"))["items"]]
    for k in kb_parts[0] + kb_parts[1]:
        if seedp.count(k) != 1:
            raise SystemExit(f"PART DV: {k} is not one row of the pin's knowledge_seed.json — --only would refuse it")
    new_rows = sorted(set(kb_parts[0] + kb_parts[1]) - set(seedb))
    sk = show(pin, "tools/seed_knowledge.php")
    for s in ("$root = dirname(__DIR__);", "$store = SqliteStore::create(getDataDir($root));   // runs migrations, incl. 064",
              "$refresh = in_array('--refresh-seeded', $argv, true);", "$dry     = in_array('--dry-run', $argv, true);",
              "    if (strpos($a, '--only=') === 0) $only = ", "if ($dry) $pdo->beginTransaction();",
              "if ($dry) $pdo->rollBack();", "if ($unknown) { fwrite(STDERR, 'not in knowledge_seed.json: '"):
        once(sk, s, "the pin's seed_knowledge.php")
    if "DN_DATA_DIR" in sk or "cliDataDir(" in sk:
        raise SystemExit("PART DV: the pin's seed_knowledge.php reads DN_DATA_DIR or cliDataDir — the form gives it none")
    gd = bd[bd.index("function getDataDir("): bd.index("function cliDataDir(")]
    for s in ("    foreach ([$pluginRoot . '/ucrm.json', $pluginRoot . '/data/ucrm.json'] as $ucrmJsonPath) {",
              "                $dataDir = rtrim($ucrmCfg['pluginDataDir'], '/');",
              "            $dataDir = $parent . '/.' . $plugin . '-data';"):
        once(gd, s, "the pin's getDataDir")
    if "getenv(" in gd:
        raise SystemExit("PART DV: the pin's getDataDir reads the environment")
    # …and the script's own data folder (carried, as the result holds it): the same ucrm.json, then the same
    # sibling, never <plugin>/data — so getDataDir($IN_CONTAINER) names $PDD_IN (RD37)
    for s in ('IN_CONTAINER="${IN_CONTAINER:-/data/ucrm/data/plugins/$PLUGIN}"\n',
              "echo rtrim((string)($u[\"pluginDataDir\"]??\"\"),\"/\");' \"$IN_CONTAINER/ucrm.json\" 2>/dev/null || true)\"\n",
              'then PDD_IN="/data/ucrm/data/plugins/.$PLUGIN-data"; else PDD_IN="$IN_CONTAINER/data"; fi\n',
              '[ "${PDD_IN%/}" = "$IN_CONTAINER/data" ] && stop "NO-GO: the plugin\'s data directory would be $IN_CONTAINER/data'):
        doc.must(s, 1, why="PART DV: the script's data folder as getDataDir finds it (RD37)")

    # ── Git: scripts/fw-wording.sh (RVS-11) — the development branch's, not the release's ──
    rel_files = git(repo, "ls-tree", "-r", "--name-only", pin).decode().split("\n")
    if any("fw-wording" in f or "fw_wording" in f for f in rel_files):
        raise SystemExit("PART DV: the release commit ships a fw-wording file — re-read how it is named before printing it")
    fw = devshow("scripts/fw-wording.sh")
    for f in ("scripts/fw-wording.php", "scripts/fee-amount.php"):
        git(dev, "cat-file", "-e", f"HEAD:{f}")                                      # it refuses without them beside it
    hdr = re.findall(r"(?m)^#   cd (/\S+) && git pull origin (\S+) && bash scripts/fw-wording\.sh$", fw)
    if len(hdr) != 1:
        raise SystemExit(f"PART DV: scripts/fw-wording.sh's header gives its command {len(hdr)} times, not once")
    for s, what in (('LOG_DIR="${DNB_SALES_LOG_DIR:-/root/dnb-sales}"', "its own log folder"),
                    ("if pgrep -f 'deploy-5\\.18\\.[0-9]+\\.sh' >/dev/null 2>&1; then refuse \"a deploy script is running\"; fi",
                     "its refusal while a deploy script runs"),
                    ("[ \"$#\" -le 1 ] || { printf 'fw-wording: one argument at most\\n' >&2; exit 2; }", "one argument at most"),
                    ('if [ "$ANS" != "YES" ]; then', "its typed YES")):
        once(fw, s, f"scripts/fw-wording.sh ({what})")
    run_hdr = re.findall(r"(?m)^#   cd (/\S+) && git pull origin (\S+) && git fetch origin release/", ctx["src_text"])
    if run_hdr != [hdr[0]]:
        raise SystemExit(f"PART DV: the deploy's own header runs from {run_hdr}, fw-wording.sh's from {hdr}")
    doc.must(f'BRANCH="{hdr[0][1]}"\n', 1, why="PART DV: the branch fw-wording.sh's header pulls is the script's BRANCH")
    doc.must('REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"\n', 1, why="PART DV: REPO is this checkout")
    doc.must('RUNBOOK_CMD="cd $REPO && git pull origin $BRANCH && ', 1,
             why="PART DV: the printed form of a header's 'cd /opt/dishnet && git pull origin <branch>' (precedent)")
    printed_fw = _unq(FW_RHS).replace("$REPO", hdr[0][0]).replace("$BRANCH", hdr[0][1])
    if re.search(r"deploy-5\.18\.[0-9]+\.sh", printed_fw):
        raise SystemExit("PART DV: the wording command would match its own deploy-script refusal")

    # ── before the edits: what partR left (HANDOFF.md "For partDV") ──
    top_src, top_now = (_block(x, TOP_START, RESTORE_LINE, "the top-level block") for x in (ctx["src_text"], doc.t))
    if top_src != top_now or not all(l.startswith("# ") for l in top_now.rstrip("\n").split("\n")[:-1]):
        raise SystemExit("PART DV: the top-level QF_RESTORE_CMD block is not 5.18.108's, comments then its one assignment")
    doc.must(top_now + 'QF_JOBS="', 1, why="PART DV: the top-level block where 5.18.108 left it")
    oc_src, oc_now = (_block(x, OC_START, "\n}\n", "owner_cmds") for x in (ctx["src_text"], doc.t))
    if oc_src != oc_now:
        raise SystemExit("PART DV: owner_cmds is not 5.18.108's byte for byte")
    doc.must(oc_now + RB_VAR_HEAD, 1, why="PART DV: owner_cmds followed directly by rb_var's comment (partR)")
    qf_lines = [f'  {v}="{owner_rhs(k, val, lab)}"\n' for v, k, val, lab in QF_CARRIED]
    body108 = (GUARD + "".join(qf_lines)
               + "".join(f'  {v}="{REPAIR_RHS.replace("__KEY__", k)}"\n' for v, k in QF_REPAIR_108) + "}\n")
    if oc_now.split("owner_cmds() {\n", 1)[1] != body108:
        raise SystemExit("PART DV: owner_cmds' body is not 5.18.108's guard, four set_config forms and two repairs")
    for v in RETIRED:                                     # nothing outside the two blocks names a retired one (partR)
        if doc.t.count(v) != top_now.count(v) + oc_now.count(v) or doc.t.count(v) == 0:
            raise SystemExit(f"PART DV: {v} is named outside the top-level block and owner_cmds after partR")
    for v in RETIRED_107:
        if v in doc.t:
            raise SystemExit(f"PART DV: 5.18.107's {v} is still named")
    dv_off, dv_rep = ctx["rb109"]["dv_off"], ctx["rb109"]["dv_repair"]
    mine_off = {k: v for v, k, *_ in QF_CARRIED if v.endswith("_OFF_CMD")} | {k: v for v, k in EVU_OFF}
    if dv_off != mine_off or dv_rep != {k: v for v, k in EVU_REPAIR}:
        raise SystemExit("PART DV: partR's rb_var maps the switches to other names than HANDOFF.md's")
    if ctx["evu"]["display_vars"] != [v for v, _ in EVU_REPAIR]:
        raise SystemExit("PART DV: partEVU prints other repair names than HANDOFF.md's")
    rbv = doc.t[doc.t.index("\nrb_var() {\n"): doc.t.index("\n}\n", doc.t.index("\nrb_var() {\n"))]
    for v in list(dv_off.values()) + list(dv_rep.values()):
        doc.must(f"printf '%s' \"${v}\"", 1, why=f"PART DV: {v} read once, in rb_var")
        once(rbv, f"printf '%s' \"${v}\"", "rb_var")
    for v, k in EVU_REPAIR:
        doc.must(f'echo "      ${v}" ;;', 1, why=f"PART DV: {v} printed alone by partEVU's evu_repair")
    call_rx = re.compile(r"(?m)^(?!\s*#).*?(?<![\w-])owner_cmds(?![\w(])")
    calls_before = len(call_rx.findall(doc.t))

    # ── the new texts ──
    lines = list(qf_lines)
    lines += [f'  {v}="{owner_rhs(k, "0", "setoff")}"\n' for v, k in EVU_OFF]
    lines += [f'  {v}="{REPAIR_RHS.replace("__KEY__", k)}"\n' for v, k in EVU_REPAIR]
    lines += [f'  {v}="{owner_rhs(k, "1", "seton")}"\n' for v, k in EVU_ON]
    lines += [f'  O15_SET_CMD="{owner_rhs(O15_KEY, o15_value, "set")}"\n', f'  O15_CLEAR_CMD="{clear_rhs(O15_KEY)}"\n']
    lines += [f'  {v}="{kb_rhs(kb_parts[p], p, dry)}"\n' for v, p, dry in KB_VARS]
    oc_new = OC_COMMENT + "owner_cmds() {\n" + GUARD + "".join(lines) + "}\n"
    top_new = TOP_COMMENT + f'FW_WORDING_CMD="{FW_RHS}"\n'
    owner_vars = [l.split("=", 1)[0].strip() for l in lines]
    all_vars = owner_vars + ["FW_WORDING_CMD"]
    if sorted(all_vars) != sorted(PRINTED_BY) or len(set(all_vars)) != len(all_vars):
        raise SystemExit("PART DV: the variables assigned are not HANDOFF.md's table, each once")

    # what this part writes into the script: plain words, within the rules partR's and partZ's texts keep
    mine = top_new + oc_new
    comments = "".join(l + "\n" for l in mine.split("\n") if l.startswith("#"))
    long_c = [l[:60] for l in comments.split("\n") if len(l) > 120]
    if long_c:
        raise SystemExit(f"PART DV: comment lines over 120 characters: {long_c[:3]}")
    nw = sorted(set(WORD.findall(mine)) - set(WORD.findall(ctx["src_text"])))
    if nw:
        raise SystemExit(f"PART DV: capitalised words 5.18.108's script never carried (Z23): {nw}")
    nn = sorted(set(NUM.findall(mine)) - set(NUM.findall(ctx["src_text"])))
    if nn:
        raise SystemExit(f"PART DV: numbers of four or more digits 5.18.108's script never carried: {nn}")
    for rx_ in ACT:
        if rx_.search(comments):
            raise SystemExit(f"PART DV: a switch after a verb, or given to --key, in a comment (K1): {rx_.search(comments).group(0)!r}")
    catp = json.loads(show(pin, "assets/shop/catalogue.json"))
    names = {v.strip().lower() for it in catp["items"]
             for v in [it.get("name")] + list(it.get("match") or []) + ([it.get("plan")] if it.get("kind") == "kit" else [])
             if isinstance(v, str) and v.strip()}
    if any(nm in mine.lower() for nm in names):
        raise SystemExit("PART DV: a name of the pin's catalogue is in this part's texts (the header's log rule; Z23)")
    for s in ("QD25", "qf-wording-restore", "QF_RESTORE_CMD", "§QF.16", "QD30", "tax-wording-restore", "qf-wording-switch-on",
              "INTERIM SENTENCE AFTER THE ROLLBACK", "N-QF13 FIRST", "surcharge"):
        if s in mine:
            raise SystemExit(f"PART DV: this part's texts hold {s!r} (RD23, RD39, RVS-15)")

    # ── the edits: the top-level restore out and the wording command in; owner_cmds' new set ──
    n_qd25, n_qwr = doc.t.count("QD25"), doc.t.count("qf-wording-restore")
    doc.sub(top_now, top_new, why="DV: the top-level display variable — the wording command in, QD25's restore out (RD39, RVS-11)")
    doc.sub(oc_now, oc_new, why="DV: owner_cmds — Part QF's four carried; E, V and U off, repair and on; O15; the Knowledge Base")

    # ── the result: each rule on its own first, then the two texts whole ──
    t = doc.t
    for v in RETIRED + RETIRED_107:
        doc.mustnot(v, why="PART DV: a retired display variable (RD7, RD39; 5.18.107's)")
    if t.count("QD25") != n_qd25 - top_now.count("QD25") or t.count("qf-wording-restore") != n_qwr - top_now.count("qf-wording-restore"):
        raise SystemExit("PART DV: the restore's words left other than with its block (the header's and the summary's are partH's)")
    for s in ("--key quoted_no_prices_enabled --value", "--key connection_quote_enabled --value",
              "bash $QF_WRAPPER set ai_burst_merge_enabled", "bash $QF_WRAPPER --check burst-drain", "K_OFF_CMD and Q_OFF_CMD turn",
              "QF_FULL_REPAIR_CMD and QF_FEES_REPAIR_CMD are the repair"):
        doc.mustnot(s, why="PART DV: a 5.18.107 or 5.18.108 display wording this part replaced")
    L = t.split("\n")
    for v in all_vars:
        n = len(re.findall(rf"(?m)^\s*{v}=", t))
        if n != 1:
            raise SystemExit(f"PART DV: {v} is assigned {n} times, not once")
    fwl = re.findall(r'(?m)^FW_WORDING_CMD="([^"\n]*)"$', t)
    if len(fwl) != 1 or re.search(r"LOGW|\btee\b|\$OUT|2>&1|/root/dnb-", fwl[0]) \
            or not re.fullmatch(r"cd \$REPO && git pull origin \$BRANCH && bash scripts/fw-wording\.sh", fwl[0]):
        raise SystemExit("PART DV: FW_WORDING_CMD is not fw-wording.sh as its header gives it, with no LOGW (RVS-11)")
    if not (t.index('\nBRANCH="') < t.index('\nREPO="') < t.index("\nFW_WORDING_CMD=")):
        raise SystemExit("PART DV: FW_WORDING_CMD is assigned before REPO or BRANCH")
    # every assignment unconditional: the body is the guard, then assignment lines alone, then the closing brace
    body = t[t.index("\nowner_cmds() {\n") + len("\nowner_cmds() {\n"):]
    body = body[: body.index("\n}\n") + 1].split("\n")[:-1]
    if body[0] + "\n" != GUARD or [l.split("=", 1)[0] for l in body[1:]] != [f"  {v}" for v in owner_vars] \
            or not all(re.fullmatch(r'  [A-Z0-9_]+="[^\n]*\$\(LOGW [a-z0-9_-]+\)"', l) for l in body[1:]):
        raise SystemExit("PART DV: owner_cmds is not its guard and then one unconditional assignment per variable")
    labels = [re.search(r"\$\(LOGW ([a-z0-9_-]+)\)\"$", l).group(1) for l in body[1:]]
    if len(set(labels)) != len(labels):
        raise SystemExit("PART DV: two commands share a log name")
    rhs = {l.split("=", 1)[0].strip(): l.split("=", 1)[1][1:-1] for l in body[1:]}
    if "/root/dnb-sales" in "".join(rhs.values()):
        raise SystemExit("PART DV: a command of owner_cmds logs in /root/dnb-sales")
    rhs["FW_WORDING_CMD"] = fwl[0]
    for v, r in rhs.items():                     # RD36: each command naming set_config carries the filter, then LOGW
        x = _unq(r)
        if "tools/set_config.php" in r:
            if r.count(CUT) != 1 or not r.endswith(f"{CUT} $(LOGW {labels[owner_vars.index(v)]})") \
                    or x.count("sed '/^  AI SETTINGS$/,$d'") != 1 or "-u $DB_OWNER" not in r:
                raise SystemExit(f"PART DV: {v} names tools/set_config.php without the filter before its log (RD36)")
        elif "sed '/^  AI SETTINGS" in r:
            raise SystemExit(f"PART DV: {v} carries the filter without set_config")
    for v, k in EVU_REPAIR:                      # RD31: value 0, never --clear, the pin's tool from the archive
        x = _unq(rhs[v])
        if "--clear" in x or f"--key \"$3\" --value 0; r=$?;" not in x or not x.startswith("git -C $REPO archive $EXPECTED_PLUGIN_COMMIT ") \
                or f"_ $PDD_IN $PLUGIN {k} 2>&1" not in x or "rm -rf -- \"$d\"" not in x:
            raise SystemExit(f"PART DV: {v} is not the pin's set_config at value 0 in the owner's own folder (RD31)")
    for v, k in EVU_OFF + EVU_ON:
        val = "0" if v.endswith("_OFF_CMD") else "1"
        if f"set_config.php --key {k} --value {val} 2>&1" not in rhs[v] or "git -C" in rhs[v]:
            raise SystemExit(f"PART DV: {v} is not {k} at {val} through the installed set_config")
    if f"--key {O15_KEY} --value {o15_value} 2>&1" not in rhs["O15_SET_CMD"] \
            or f"--key {O15_KEY} --clear 2>&1" not in rhs["O15_CLEAR_CMD"] or "--value" in rhs["O15_CLEAR_CMD"]:
        raise SystemExit("PART DV: O15's two commands are not the parameter's ids and the clear (RD34, RD38)")
    for v, p, dry in KB_VARS:
        x = rhs[v]
        if not x.startswith("docker exec -u $DB_OWNER $CONTAINER php $IN_CONTAINER/tools/seed_knowledge.php --refresh-seeded ") \
                or f"--only={','.join(kb_parts[p])}{' --dry-run' if dry else ''} $(LOGW " not in x or "DN_DATA_DIR" in x:
            raise SystemExit(f"PART DV: {v} is not the seed tool, as the owner, on part {p + 1}{' (dry run)' if dry else ''} (RD37)")
    for v in all_vars:                           # never run: every expansion inside an echo's or printf's quoted text
        for i, l in enumerate(L):
            if l.lstrip().startswith("#") or not re.search(rf"\$\{{?{v}\b", l):
                continue
            if re.search(rf"(?m)^\s*{v}=", l):
                continue
            if not re.search(rf"\b(?:echo|printf)\b[^\n]*\"[^\"\n]*\$\{{?{v}\b", l) or re.search(
                    rf"\$\(\s*\$\{{?{v}\b|\beval\b|\b(?:ba)?sh -c \"?\$\{{?{v}\b|[A-Za-z_][A-Za-z0-9_]*=\"?[^\"\s]*\$\{{?{v}\b", l):
                raise SystemExit(f"PART DV: {v} is expanded outside display text at line {i + 1}: {l.strip()[:100]!r}")
    if len(call_rx.findall(t)) != calls_before:
        raise SystemExit("PART DV: the call sites of owner_cmds changed")
    for l in qf_lines:
        doc.must(l, 1, why="PART DV: Part QF's four set_config commands, byte for byte as 5.18.108 printed them")
    doc.must(oc_new + RB_VAR_HEAD, 1, why="PART DV: owner_cmds whole, then rb_var's comment")
    doc.must(top_new + 'QF_JOBS="', 1, why="PART DV: the wording command whole, where 5.18.108's restore was")

    ctx["dv109"] = {"vars": all_vars, "owner": owner_vars, "top": ["FW_WORDING_CMD"], "rhs": rhs,
                    "labels": dict(zip(owner_vars, labels)), "set_config": [v for v in all_vars if "set_config.php" in rhs[v]],
                    "repair": [v for v, _ in EVU_REPAIR], "off": mine_off, "on": {k: v for v, k in EVU_ON},
                    "qf_on": ["QF_FEES_ON_CMD", "QF_FULL_ON_CMD"], "o15_value": o15_value, "kb_only": kb_parts,
                    "kb_new_rows": new_rows, "fw_header": hdr[0], "retired": RETIRED + RETIRED_107,
                    "printed_by": PRINTED_BY, "owner_cmds_calls": calls_before, "cut": CUT}
