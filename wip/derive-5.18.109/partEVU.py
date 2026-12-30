# Part EVU — Parts E, V and U before and after the copy, for 5.18.109 (root docs/81 §R.6.3 RD8, RD9, RD13, RD15; §R.6.5
# RD30, RD31, RD33, RD36, RVC-4). New: 5.18.108's derivation has no counterpart. The work list is
# wip/derive-5.18.109/MAP.md's partEVU section as CRITIC.md corrects it (§1 RD30, RD31, RD33, RD36; §2 C1–C3, C5, C7,
# C8, C10); where they differ, root docs/81 §R.6.5 is right. Every anchor is S108's own text, or text partMG, partNS or
# partSA writes before this part runs (HANDOFF.md, "For partEVU"), each counted before use:
#   RD8   EVU-G1 (stage A — a deploy, --redeploy and --check — on LK-G1's reading, right after NS-G1) and EVU-B1 (after
#         DEPLOY is typed, on LK-B1's reading, right after NS-B1 and before LK-B1's equality): any of
#         existing_customer_enabled, winback_ended_enabled and customer_standing_enabled reading on in p, d, k or s is
#         NO-GO, naming keys and places, never a value; the rule's controls (evuctl=) not holding is NOT ESTABLISHED.
#         Both read the lk mode's fields partNS writes (C1): evu=, evuctl=, evuread=, evux=, exn=. The repair printed is
#         5.18.109's own set_config from the pin's git archive, value 0 (RD31), through owner_cmds' display variables
#         EC_REPAIR_CMD, WB_REPAIR_CMD and CS_REPAIR_CMD (partDV assigns them; RVC-4), each alone with a line of text
#         between, NS-G1's p/d caveat carried. EVU-N1, after EVU-G1, reports the other five new keys by name and place
#         and O15's id count — never judged.
#   RD9   (C3: this part's alone) the writers re-measured on 3767406: no file names any of the eight keys; its
#         set_config refuses an unmanaged key and its switch tool an undeclared one; its generic writers are
#         set_email_brand.php's --set and PluginConfig::saveOverrides, which mirrors the store row. At the pin: the
#         runtime readers of the three switches are exactly the six reviewed files; ExistingCustomer::on is called by
#         the worker and the switch tool, CustomerStanding::on by the worker; the set_config manages each switch as a
#         bool and names it nowhere else, so value 0 meets no refusal of its own. (The vault and the ladder holding none
#         of the eight are partNS's assertions, for its lk list.)
#   RD13, RD33  WB-N1 at stage A on QF-G1's copy, read-only: the WB claims in the last 45 days — read off Git: the
#         maintenance job's purgeDedupLog(45), the same file at 3767406 and the pin — and in all; the ledger's winback
#         rows in the last 60 days (RD13), by outcome; "absent" and "off" in their own words, never 0. Its positive
#         control plants one WB row and one winback row today, and older ones the windows leave out, in a throwaway
#         in-memory copy of each table made from the copy's own definition (sqlite_master) — not a third copy of the
#         book, which would need its size again in the container's /tmp, nor QF-G1's copy itself, which partFW's
#         readings use after this one. WB_A (sending, none or unread) and the counts go to the state file after
#         partMG's printf (C10) and come back in --after-only (wb_rec), for partH's H0c (RD22, RVC-16). The note's true
#         words (RD33).
#   RD15, RD30  EVU-CA1 after the copy. The deploy run: the three switches off — absent or an off value, never "absent"
#         — in all four places on a fresh reading; through the installed code on a fresh copy, ExistingCustomer::on,
#         CustomerStanding::on and V's store-first reading 0, and the installed tool's show reading each off, Part E's
#         line equal to stage A's through the pin's tool (no copy holds the live install's scope: review X3); the five
#         other keys, the scope among them, are LK-CA1's equality (a
#         note). --after-only: each switch as its readers read it must agree — the pin's on the live places (evuread=),
#         the installed one on a copy, the tool's show — and where one reads on, EVU-ON (E: LIVE_STATUSES and show; U
#         and V: show). EVU-ON is a code of this part's own: RD30 names "an -ON check" and no code.
#         ExistingCustomer::LIVE_STATUSES [1, 3], whole and in order, in both modes, KNOWN_STATUSES its load control.
#         Controls: '1' in memory reads on, forced South Sudan reads off, a sub-copy with the three at '1' reads each on
#         in the show.
#   RD15, RD36  SC-CA1 after the copy: the installed set_config's refusals, each on an empty throwaway data folder of
#         its own (Q-CA6's form) — exit 1, its own message, never "not one of the settings", the folder still empty —
#         its inputs read off Git (the hours' bounds, the reply's limit, the first escalation word) or RD15's text
#         ("12,x"); its controls: two ids accepted, judged by their "key = value" line alone, never printed (RD36), and
#         Part QF's order refusal.
#   C4    the QF_PHP vault list is partFW's to write: this part asserts it as partSA left it and hands its two modes on
#         (ctx["evu"]["vault_modes"]: ex and wb each read the copy's configuration through PluginConfig::read).
#   C5, C7, C8, C10  the modes go before `case 'rbn':`, evu_stage's call after the sa_stage line, stage R's two after
#         sa_after's call, the state file's line after partMG's printf; partFW inserts after each of these.
#   C2    the LK-G1 and LK-B1 comments name EVU-G1 and EVU-B1.
#   C11   (the rehearsal, 28 Dec) QF-G3's send-site table: Part E sends its fixed reply from a new site,
#         AiReplyWorker::existingCustomerTurn, and the pin's tests/test_wa_send_budget.php classes it in HK07's table —
#         S108 still carried 3767406's table, so QF-G3's hk7 read it unclassified and stopped stage A (NO-GO, nothing
#         changed). HK07's table is read off Git at the pin, as 5.18.104's partF read it, and replaces 3767406's in
#         QF_PHP's hk7 byte for byte; the table's change is asserted to be that one entry; wsb_send_sites(), HK07's count
#         control (QF_HK7_MIN) and its handle control are asserted the pin's (MAP.md partA: "QF-G3's send-site table …
#         is no longer held" — no part had re-read it).
import re, subprocess, textwrap
from d109lib import git

V_OLD, V_NEW = "5.18.108", "5.18.109"
DESIGN = "docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md"
EVU = ["existing_customer_enabled", "winback_ended_enabled", "customer_standing_enabled"]
E8 = ["existing_customer_enabled", "existing_customer_scope", "existing_customer_reply_text", "existing_customer_reply_hours",
      "existing_customer_alert_cooldown_hours", "winback_ended_enabled", "customer_standing_enabled", "ai_plan_exclude_ids"]
# the pin's runtime files naming one of the three switches (tests and SAFETY.md apart), reviewed: RD9's inventory
READERS = ["lib/CustomerStanding.php", "lib/ExistingCustomer.php", "lib/WinBack.php", "tools/sales_followup.php",
           "tools/set_config.php", "workers/AiReplyWorker.php"]
REPAIR = {"existing_customer_enabled": "EC_REPAIR_CMD", "winback_ended_enabled": "WB_REPAIR_CMD",
          "customer_standing_enabled": "CS_REPAIR_CMD"}
CODES = ["EVU-G1", "EVU-B1", "EVU-N1", "WB-N1", "EVU-CA1", "EVU-ON", "SC-CA1"]
SC_SCOPE_BAD = "everyone"        # RD15: "an existing_customer_scope other than sales or all"
SC_IDS_IN = "7, 41"              # RD15's "two ids accepted": fictitious, neither 2 nor 3, never O15's
SC_ESC_TEXT = "We will {w} you today"

# ── anchors: S108's text, or partNS's, partSA's and partMG's (HANDOFF.md) ──
LK_STAGE_A = "# lk_stage_a SUB — stage A's readings for QF-CA5 and LK-ON, through the PIN's tool on SUB, QF-G1's copy (the tool is\n"
NS_HEAD = "# ── 5.18.108: Part QF's two switches must be off at the deploy (NS-G1, NS-B1; root docs/77 §QF.15.3 QD10; RD7) "
NS_G1_CALL = ('  ns_check NS-G1 "$LK_G1"   # NS-G1 — quote_fees_enabled and connection_quote_full_enabled off in the four '
              'places their readers read, on LK-G1\'s reading (root docs/77 §QF.15.3 QD10): a refusal stops here, nothing changed\n')
NS_B1_CALL = ('  ns_check NS-B1 "$o"   # NS-B1 — the same on this reading, before it is compared with LK-G1\'s (root docs/77 '
              '§QF.15.3 QD10): a refusal stops here, nothing copied\n')
LK_STAGE_CALL = '  lk_stage_a "$sub"    # QF-CA5\'s and LK-ON\'s stage-A readings'
LKB1_EQ = '  if [ "$(lk_map "$o")" != "$(lk_map "$LK_G1")" ]; then\n'
SA_CALL = '  sa_stage "$sub"   # SA, SA-G1 — 5.18.108 (root docs/77 §QF.15.3 QD17, QD18); 5.18.109 (root docs/81 §R.6 RD11): '
RBN = "    case 'rbn':    // rbn PDD HOURS"
SX_END = "        echo implode(' ', $o);\n        break;\n\n" + RBN
VAULT = ("if (in_array($mode, ['notes', 'ca4', 'ca6', 'ca8', 'on3', 'lon', 'cfgkey', 'sa', 'sx', 'na'], true)) "
         "putenv('DN_VAULT_FILE=' . rtrim((string)($a[1] ?? ''), '/') . '/vault.json');\n")
MG_STATE = '  printf \'MG_G1=%s\\nQF_COPY_UNIX=%s\\n\' "${MG_G1:-}" "${QF_COPY_UNIX:-}" >> "$STATE"\n'
R_CALL = 'sa_after "${ICODE_R:-}"\n'
LKG1_OLD = "# reported as found, as the claim switches have been since 5.18.107 (TD1).\nlk_g1() {\n"
LKG1_NEW = ("# reported as found, as the claim switches have been since 5.18.107 (TD1). Since 5.18.109 Parts E, V and U's\n"
            "# three switches reading on there is EVU-G1's refusal, right after NS-G1 (evu_check; root docs/81 §R.6 RD8).\n"
            "lk_g1() {\n")
LKB1_OLD = "# their readers read), then required equal to LK-G1's key\n"
LKB1_NEW = ("# their readers read) and EVU-B1 (5.18.109, root docs/81 §R.6 RD8: Parts E, V and U's three switches the same),\n"
            "# then required equal to LK-G1's key\n")
# what this part's shell calls, each defined once before it runs; what its PHP calls, each once in QF_PHP; and the lk
# mode's fields partNS writes (C1)
FUNCS = ["ns_say", "owner_cmds", "qf_tool", "qf_copy", "qf_php", "lk_read", "lk_ok", "lk_key_init", "qf_kv", "kv", "dxo",
         "cih_drop", "cih_main", "stop", "note"]
PHP_NEEDS = ["$ro = function (string $db) {", "$has = function (PDO $p, string $t): bool {",
             "$one = function (PDO $p, string $sql, array $x = []) {", "$readJson = function (string $f) {",
             "$storeRow = function (PDO $p) use ($has): array {",
             "             ' evu=', $evu === [] ? '-' : implode(',', $evu), ' evuctl=', $evuctl, ' evuread=', implode(',', $evr),\n",
             "             ' evux=', $evx === [] ? '-' : implode(',', $evx), ' exn=', $exn,\n",
             "        foreach ([['ec', 'ExistingCustomer'], ['cs', 'CustomerStanding']] as [$t, $c]) {\n",
             "        $evr[] = 'wbrow:' . (filter_var(is_scalar($wbv) ? (string)$wbv : '', FILTER_VALIDATE_BOOLEAN) ? 1 : 0);\n"]
QF_PHP_OPEN = "QF_PHP=\"$(cat <<'PHP'\n"


def _cmt(text, lead="# "):
    """A comment paragraph, wrapped at 120 characters, words never broken (a flag like --after-only stays whole)."""
    return textwrap.fill(text, 120, initial_indent=lead, subsequent_indent=lead, break_on_hyphens=False,
                         break_long_words=False) + "\n"


def _php_mode(name, text):
    head = f"    case '{name}':" + " " * (19 - len(f"    case '{name}':")) + "// "
    return textwrap.fill(text, 120, initial_indent=head, subsequent_indent=" " * 19 + "// ", break_on_hyphens=False,
                         break_long_words=False) + "\n"


def _fill(text, vals):
    for k, v in vals.items():
        if f"@{k}@" not in text:
            raise SystemExit(f"PART EVU: the placeholder @{k}@ is not in the text it fills")
        text = text.replace(f"@{k}@", str(v))
    left = re.findall(r"@[A-Z0-9_]+@", text)
    if left:
        raise SystemExit(f"PART EVU: placeholders left unfilled: {sorted(set(left))}")
    return text


def _qf_php(t):
    i = t.index(QF_PHP_OPEN)
    return t[i:t.index("\nPHP\n", i)]


# ── the PHP modes (QF_PHP, before `case 'rbn':`; C5) ──
WB_DOC = ("wb ROOT DIR — 5.18.109 (root docs/81 §R.6 RD13; §R.6.5 RD33): WB-N1, win-back today, at stage A on DIR's copy "
          "(QF-G1's, opened read-only) through ROOT's code (the pin's, P3B_PIN's copy): the claims WB<service id> in "
          "notification_dedup — the guard 3767406's WinBack writes through NotificationService::dedupMark just before each "
          "send — in the last @CD@ days, the most the maintenance job keeps (purgeDedupLog(@CD@)), and in all (claims=, "
          "claimsall=); the ledger's winback rows in wa_auto_sends in the last @LD@ days, by outcome (ledgern=, "
          "ledgerby=), and whether the ledger records at all — WaSendBudget::on over the workers' view of the copy's "
          "settings (PluginConfig::read; ledger=). A table that is not there is \"absent\" and the ledger off is \"off\", "
          "in their own words, never 0. The positive control (ctlc=, ctll=: ok, bad, or na where the table is absent): a "
          "throwaway in-memory copy of each table, made from the copy's own definition (sqlite_master), holding one WB "
          "row and one winback row planted today — each must count once, through the same counter — beside a WB row "
          "@CDOLD@ days old, a winback row @LDOLD@ days old and rows of another key and kind, which must not. Counts and "
          "fixed words only.")
WB_BODY = r"""        [$root, $dir] = [(string)($a[0] ?? ''), rtrim((string)($a[1] ?? ''), '/')];
        @ini_set('error_log', '/dev/null');   // a plugin class's own error_log() line never reaches the live PHP log
        foreach (['bootstrap_data', 'timezone', 'UtcClock', 'PluginConfig', 'TenantProfile', 'StaffJobsGate', 'WaSendBudget'] as $l) require_once $root . '/lib/' . $l . '.php';
        $wbn = function (PDO $q) use ($has): array {
            $r = ['c' => 'absent', 'ca' => 'absent', 'l' => '-', 'lb' => '-'];
            if ($has($q, 'notification_dedup')) {
                $r['c'] = (int)$q->query("SELECT COUNT(*) FROM notification_dedup WHERE dedup_key GLOB 'WB[0-9]*' AND sent_at >= datetime('now', '-@CD@ days')")->fetchColumn();
                $r['ca'] = (int)$q->query("SELECT COUNT(*) FROM notification_dedup WHERE dedup_key GLOB 'WB[0-9]*'")->fetchColumn();
            }
            if ($has($q, 'wa_auto_sends')) {
                $by = []; $n = 0;
                foreach ($q->query("SELECT COALESCE(outcome, 'open') o, COUNT(*) n FROM wa_auto_sends WHERE kind = 'winback' AND claimed_at >= datetime('now', '-@LD@ days') GROUP BY o ORDER BY o")->fetchAll(PDO::FETCH_ASSOC) as $x) { $by[] = $x['o'] . ':' . (int)$x['n']; $n += (int)$x['n']; }
                $r['l'] = $n; $r['lb'] = $by === [] ? '-' : implode(',', $by);
            }
            return $r;
        };
        $mem = function (PDO $q, string $t) use ($one) {
            $sql = $one($q, "SELECT sql FROM sqlite_master WHERE type = 'table' AND name = ?", [$t]);
            if (!is_string($sql) || $sql === '') return null;
            $m = new PDO('sqlite::memory:', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
            $m->exec($sql);
            return $m;
        };
        $p = $ro($dir . '/plugin.sqlite3');
        $n = $wbn($p);
        $o = ['wb=read', 'claims=' . $n['c'], 'claimsall=' . $n['ca']];
        if (!$has($p, 'wa_auto_sends')) $o[] = 'ledger=absent';
        else { try { $o[] = 'ledger=' . (WaSendBudget::on(PluginConfig::read($root, $dir), $dir) ? 'on' : 'off'); } catch (Throwable $x) { $o[] = 'ledger=?'; } }
        $o[] = 'ledgern=' . $n['l']; $o[] = 'ledgerby=' . $n['lb'];
        $cc = 'na'; $cl = 'na';
        try {
            if (($m = $mem($p, 'notification_dedup')) !== null) {
                $m->exec("INSERT INTO notification_dedup (dedup_key, sent_at) VALUES ('WB0', datetime('now')), ('WB1', datetime('now', '-@CDOLD@ days')), ('RC0', datetime('now'))");
                $k = $wbn($m); $cc = ($k['c'] === 1 && $k['ca'] === 2) ? 'ok' : 'bad';
            }
        } catch (Throwable $x) { $cc = 'bad'; }
        try {
            if (($m = $mem($p, 'wa_auto_sends')) !== null) {
                $s = $m->prepare("INSERT INTO wa_auto_sends (handset, kind, ref, mode, proactive, local_day, gap_s, claimed_at, outcome) VALUES ('i:ctl', ?, ?, 'record', 1, date('now'), 0, datetime('now', ?), 'sent')");
                foreach ([['winback', 'ctl-1', '-0 days'], ['winback', 'ctl-2', '-@LDOLD@ days'], ['reminder', 'ctl-3', '-0 days']] as $r) $s->execute($r);
                $k = $wbn($m); $cl = ($k['l'] === 1 && $k['lb'] === 'sent:1') ? 'ok' : 'bad';
            }
        } catch (Throwable $x) { $cl = 'bad'; }
        $o[] = 'ctlc=' . $cc; $o[] = 'ctll=' . $cl;
        echo implode(' ', $o);
        break;

"""
EX_DOC = ("ex ROOT DIR — 5.18.109 (root docs/81 §R.6 RD15; §R.6.5 RD30): EVU-CA1 and EVU-ON after the copy, on DIR's "
          "fresh copy through ROOT's code (the INSTALLED code, ICODE_R's copy): ExistingCustomer::LIVE_STATUSES against "
          "@LIVE@ (live=, livel=) and its load control KNOWN_STATUSES against @KNOWN@ (known=), each compared whole and "
          "in order; ExistingCustomer::on (ec=) and CustomerStanding::on (cs=) over the workers' view of the copy's "
          "settings (PluginConfig::read), and winback_ended_enabled by FILTER_VALIDATE_BOOLEAN over the copy's store row "
          "first (wb=), as cron/customer_reminders.php builds its configuration — the copies carry the three switches as "
          "the live install has them (RD10). The controls (ctl=: ok, or those that failed): each switch '1' in memory "
          "reads on (ec1, cs1, wb1; Uganda through the copy's own vault) and E's and U's '1' forced to South Sudan read "
          "off (ecss, csss: the gate). Where DIR/on is there, it writes there the copy's kyc_config.json with the three "
          "switches at '1' (onfile=), for the installed tool's show on that sub-copy. 1 on, 0 off; never a value.")
EX_BODY = r"""        [$root, $dir] = [(string)($a[0] ?? ''), rtrim((string)($a[1] ?? ''), '/')];
        @ini_set('error_log', '/dev/null');   // a plugin class's own error_log() line never reaches the live PHP log
        foreach (['bootstrap_data', 'timezone', 'UtcClock', 'PluginConfig', 'TenantProfile', 'StaffJobsGate', 'ExistingCustomer', 'CustomerStanding'] as $l) require_once $root . '/lib/' . $l . '.php';
        $o = ['ex=read'];
        $o[] = 'live=' . (ExistingCustomer::LIVE_STATUSES === @LIVE@ ? 'same' : 'differ');
        $o[] = 'livel=' . implode(',', array_map('strval', (array)ExistingCustomer::LIVE_STATUSES));
        $o[] = 'known=' . (ExistingCustomer::KNOWN_STATUSES === @KNOWN@ ? 'same' : 'differ');
        $c = PluginConfig::read($root, $dir);
        $p = $ro($dir . '/plugin.sqlite3');
        $row = $storeRow($p);
        $wbv = function (array $x): int { $v = $x['winback_ended_enabled'] ?? null; return filter_var(is_scalar($v) ? (string)$v : '', FILTER_VALIDATE_BOOLEAN) ? 1 : 0; };
        $o[] = 'ec=' . (ExistingCustomer::on($c, $dir) ? 1 : 0);
        $o[] = 'cs=' . (CustomerStanding::on($c, $dir) ? 1 : 0);
        $o[] = 'wb=' . $wbv($row + $c);
        $ssd = $dir . '/ss'; @mkdir($ssd, 0700); @file_put_contents($ssd . '/kyc_config.json', json_encode(['tenant_profile' => 'south-sudan']));
        $ss = ['tenant_profile' => 'south-sudan'];
        $bad = [];
        if (!ExistingCustomer::on(['existing_customer_enabled' => '1'] + $c, $dir)) $bad[] = 'ec1';
        if (!CustomerStanding::on(['customer_standing_enabled' => '1'] + $c, $dir)) $bad[] = 'cs1';
        if ($wbv(['winback_ended_enabled' => '1'] + $row + $c) !== 1) $bad[] = 'wb1';
        if (ExistingCustomer::on(['existing_customer_enabled' => '1'] + $ss + $c, $ssd)) $bad[] = 'ecss';
        if (CustomerStanding::on(['customer_standing_enabled' => '1'] + $ss + $c, $ssd)) $bad[] = 'csss';
        $o[] = 'ctl=' . ($bad === [] ? 'ok' : implode(',', $bad));
        if (is_dir($dir . '/on')) {
            $k = $readJson($dir . '/kyc_config.json') ?? [];
            foreach (['existing_customer_enabled', 'winback_ended_enabled', 'customer_standing_enabled'] as $s) $k[$s] = '1';
            $o[] = 'onfile=' . (@file_put_contents($dir . '/on/kyc_config.json', (string)json_encode($k, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE)) !== false ? 1 : 0);
        } else $o[] = 'onfile=0';
        echo implode(' ', $o);
        break;

"""

# ── the shell block, before `# lk_stage_a SUB — …` (C2; HANDOFF.md); its comments are paragraphs, wrapped at 120 ──
BLOCK_HEAD = "# ── 5.18.109: Parts E, V and U at the deploy and after it (EVU-G1, EVU-B1, EVU-N1, WB-N1, EVU-CA1, EVU-ON, SC-CA1) "
BLOCK_PARAS = [
    "Parts E, V and U ship off: existing_customer_enabled, winback_ended_enabled and customer_standing_enabled are absent "
    "on the live install, and each part acts only once its switch is on, by the owner's own step after the deploy (H0, "
    "H0b, H0c; root docs/81 §R.6 RD22). A switch on at the copy would put its part in force without that step, so EVU-G1 "
    "(stage A — a deploy, --redeploy and --check — on LK-G1's reading, right after NS-G1) and EVU-B1 (after DEPLOY is "
    "typed, before the copy, on LK-B1's reading right after NS-B1, before it is compared with LK-G1's) read the lk mode's "
    "own verdicts (evu=): NO-GO when any of the three holds a value other than an off value in any of the four places its "
    "readers read — p, d and k (PluginConfig::load and ::read, which ExistingCustomer::on and CustomerStanding::on read) "
    "and the store row s, which cron/customer_reminders.php reads first for V's win-back. Not presence: an off value "
    "left present is off. The rule's controls are in the same reading (evuctl=): without them a reading of off proves "
    "nothing, and the check refuses, NOT ESTABLISHED. The other five new keys — Part E's four settings and O15's "
    "ai_plan_exclude_ids — are reported (EVU-N1), never judged (RD8); O15 acts from the copy wherever its key holds an id.",
    "No 3767406 file names any of the eight keys; its set_config refuses each as not one of the settings it manages, "
    "and its switch tool's set as undeclared (asserted from Git; RD9): while 5.18.108 is installed a switch reads on "
    "only where a generic writer set it, or where 5.18.109's own set_config set it before a rollback, and 5.18.108's "
    "tools cannot turn it off. So the repair printed is 5.18.109's own set_config from the release commit's git archive, "
    "in a folder of the owner's own in the container's /tmp, removed after, against the data folder — value 0 (RD31) — "
    "each switch that reads on its own command, alone, a line of text between (owner_cmds' EC_REPAIR_CMD, WB_REPAIR_CMD "
    "and CS_REPAIR_CMD; RVC-4): printed, never run. It writes the KYC file and the store row only, so where a switch "
    "reads on in p or d the owner sends the log first. The refusal names keys and places, never a value.",
    "WB-N1 (stage A, on QF-G1's copy, read-only; RD13, RD33): win-back today, counts only — the claims in at most 45 "
    "days and the ledger's winback rows in 60, \"absent\" and \"off\" in their own words, with a planted control. "
    "EVU-CA1 and EVU-ON (stage R; RD15, RD30) and SC-CA1 (stage R; RD15, RD36) are below, after the copy, through the "
    "installed code.",
]
COMMENTS = {
    "C_X5": "evu_x5 READING — the other five new keys of an lk reading (evux=), set per place, by key name, never a value",
    "C_EXN": "evu_exn READING — O15's list as FeeProducts::planExcludeIds reads it over PluginConfig::read (exn=): a count, "
             "never an id",
    "C_REPAIR": "evu_repair CODE EVU — the repair for each switch of Parts E, V and U that reads on in EVU (evu=: "
                "key:places,…), each command alone with a line of text between: 5.18.109's own set_config from the "
                "release commit, value 0 (owner_cmds; root docs/81 §R.6.5 RVC-4, RD31) — printed, never run",
    "C_CHECK": "evu_check CODE READING — EVU-G1 or EVU-B1 on an lk reading (root docs/81 §R.6 RD8): NOT ESTABLISHED (a "
               "refusal) when the rule's controls did not hold or the switches were not read; NO-GO when "
               "existing_customer_enabled, winback_ended_enabled or customer_standing_enabled reads on in p, d, k or s — "
               "keys and places named, never a value, the repair printed first, each command alone (evu_repair); else "
               "ok, with the pin's readers as a note and, after EVU-G1, EVU-N1",
    "C_LINES": "evu_show_lines OUTPUT — the switch tool's show: its Part E, V and U lines only",
    "C_WORD": "evu_show_word LINES KEY — that key's state word in those lines, on or off (Part E's scope set aside); empty "
              "when not there",
    "C_SAY": "evu_show_say LINES — those lines as the log may carry them: each key and its state (Part E's scope with it)",
    "C_STAGE": "evu_stage SUB — stage A (a deploy and --check), on QF-G1's copy (SUB) through the pin's code: EVU-CA1's "
               "stage-A reading — the pin's tool's show of Parts E, V and U (EVU_SHOW_A: after the copy the installed "
               "tool's must read the same, line for line; the tool is the pin's bytes in both) — and WB-N1 (root docs/81 "
               "§R.6 RD13; §R.6.5 RD33): win-back today, counts and fixed words only. Notes; never a refusal. Sets WB_A "
               "(sending, none or unread), WB_CLAIMS and WB_LEDGER (state:rows) for the state file — H0c's place among "
               "the owner's steps (RD22, RVC-16).",
    "C_REC": "wb_rec — --after-only: WB-N1's reading as the deploy's stage A took it, from the deploy's state file (root "
             "docs/81 §R.6.5 RD33): WB_A, WB_CLAIMS and WB_LEDGER, for the summary's H0c (RD22, RVC-16); unread where the "
             "file holds none",
    "C_RD": "evu_rd EVUREAD TAG — one of the pin's readers in an lk reading's evuread= (ec, cs, wbrow): 1, 0, or ?<class>",
    "C_AO": "evu_ao PART KEY LIVE COPY SHOW — --after-only (root docs/81 §R.6.5 RD30): one switch as its reader "
            "reads it on the live places through the pin's code (LIVE: 1 or 0; empty or ?<class> where the reading "
            "failed), on a fresh copy through the installed code (COPY) and in the installed tool's show (SHOW: on or "
            "off) — they must agree, and a live reading not taken never does (review X1); on, it is EVU-ON",
    "C_AFTER": "evu_after INST_ROOT — EVU-CA1 and EVU-ON after the copy (stage R; root docs/81 §R.6 RD15; §R.6.5 RD30): a "
               "fresh reading of the four places (lk_read, never LK-B1's) and, on a fresh copy, the INSTALLED code "
               "(ICODE_R) and the installed tool's show. The controls, in both modes: each switch '1' in memory reads on, "
               "E's and U's forced to South Sudan read off, KNOWN_STATUSES @KNOWN@ (the class read is the one shipped), "
               "and a sub-copy with the three at '1' in its kyc_config.json, whose show reads each on. "
               "ExistingCustomer::LIVE_STATUSES must be @LIVE@ in both modes. The deploy run: the three switches off in "
               "all four places (absent or an off value), 0 through the installed code, off in the show, Part E's line "
               "the same as stage A's — no copy holds the live install's scope, one of the five other keys, which are LK-CA1's "
               "(a note; review X3). --after-only: "
               "WB-N1's reading from the state file (wb_rec) where this run took none at stage A; each switch's three "
               "readings agree, EVU-ON where one reads on; LK-AO names every key changed since the deploy. Reports; "
               "never stops.",
    "C_RUN": "sc_run INST_ROOT KEY VALUE — the installed set_config once, as the book's owner, on an empty throwaway data "
             "folder of its own in the container's /tmp (Q-CA6's form: never the live folder; its vault that folder's "
             "own): prints what the tool printed, then rc=<its exit> and files=<what the folder held after>, and drops "
             "the folder. For SC-CA1's judgement only: never printed (root docs/81 §R.6.5 RD36). Runs in $( … ).",
    "C_NO": "sc_no INST_ROOT KEY VALUE MESSAGE — one refusal: nothing when the installed set_config refuses as it must "
            "(exit 1, its own MESSAGE, never \"is not one of the settings this tool manages\", the throwaway folder still "
            "empty); else why, \"; \" last",
    "C_SCA": "sc_after INST_ROOT — SC-CA1 after the copy (stage R; root docs/81 §R.6 RD15; §R.6.5 RD36): the installed "
             "set_config's refusals of Part E's four settings and O15's list, each on an empty throwaway data folder of "
             "its own, fixed test inputs only; the controls — two ids accepted, judged by their \"key = value\" line "
             "alone, never printed, and Part QF's order refusal. Reports; never stops.",
}
BLOCK_CODE = r"""EVU_SHOW_A=""; WB_A=""; WB_CLAIMS=""; WB_LEDGER=""   # 5.18.109: set at stage A (evu_stage); WB_* written to the state file, read back in --after-only (wb_rec)
@C_X5@
evu_x5() { local x; x="$(qf_kv "$1" evux)"; case "$x" in -) echo "none is set in any place" ;; '') echo "not read" ;; *) echo "set — $(ns_say "$x")" ;; esac; }
@C_EXN@
evu_exn() {
  local x; x="$(qf_kv "$1" exn)"
  case "$x" in
    0) case ",$(qf_kv "$1" evux)," in *,ai_plan_exclude_ids:*) echo "ai_plan_exclude_ids is set, but FeeProducts reads no plan id in it: O15 leaves nothing out from the copy" ;; *) echo "no plan id is set: O15 leaves nothing out from the copy" ;; esac ;;
    [1-9]*) echo "$x plan id(s) set: O15 acts from the copy, leaving them out of the assistant's prices (a count, never an id)" ;;
    *) echo "not read (${x:-?})" ;;
  esac
}
@C_REPAIR@
evu_repair() {
  local k
  owner_cmds || { note "$1 NO COMMAND CAN BE PRINTED: THE OWNER OF plugin.sqlite3 OR THE DATA FOLDER IS NOT KNOWN — send the log file"; return 0; }
  for k in existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
    case ",$2," in *",$k:"*) ;; *) continue ;; esac
    echo
    case "$k" in
      existing_customer_enabled) echo "      $EC_REPAIR_CMD" ;;   # printed, never run (EVU-G1, EVU-B1)
      winback_ended_enabled) echo "      $WB_REPAIR_CMD" ;;       # printed, never run (EVU-G1, EVU-B1)
      customer_standing_enabled) echo "      $CS_REPAIR_CMD" ;;   # printed, never run (EVU-G1, EVU-B1)
    esac
    echo
    note "$1 it prints the line \"  $k = 0\" once it has saved; without that line take nothing as saved"
  done
}
@C_CHECK@
evu_check() {
  local c="$1" o="$2" n nd
  nd="$( [ "$c" = "EVU-B1" ] && echo "Nothing was copied" || echo "Nothing was changed")"
  [ "$(qf_kv "$o" evuctl)" = "ok" ] || stop "NO-GO ($c): NOT ESTABLISHED — THE SWITCH RULE'S CONTROLS DID NOT HOLD (evuctl=$(qf_kv "$o" evuctl)): an in-memory '1' for existing_customer_enabled, winback_ended_enabled and customer_standing_enabled must read on in each of the four places, and off values must read off in every one, so a reading of off proves nothing. $nd. Send the log file"
  n="$(qf_kv "$o" evu)"
  [ -n "$n" ] || stop "NO-GO ($c): NOT ESTABLISHED — Parts E, V and U's switches were not read ($(printf '%s' "${o%% map=*}" | cut -c1-160)). $nd. Send the log file"
  if [ "$n" != "-" ]; then
    note "$c $(ns_say "$n") READS ON (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s THE STORE ROW; NO VALUE IS READ OUT): A SWITCH OF PARTS E, V OR U ON AT THE COPY WOULD PUT ITS PART IN FORCE WITHOUT THE OWNER'S STEP — EACH IS TURNED ON AFTER THE DEPLOY, ONLY AS ITS OWN STEP PRINTS IT (H0, H0b, H0c; root docs/81 §R.6 RD8, RD22). NO $BASELINE_VERSION FILE NAMES ANY OF THE THREE: ITS set_config REFUSES EACH AS NOT ONE OF THE SETTINGS IT MANAGES, AND ITS SWITCH TOOL'S set AS UNDECLARED, SO WHILE $BASELINE_VERSION IS INSTALLED A SWITCH READS ON ONLY WHERE A GENERIC WRITER SET IT, OR $EXPECTED_VERSION'S OWN set_config BEFORE A ROLLBACK, AND $BASELINE_VERSION'S TOOLS CANNOT TURN IT OFF. THE REPAIR IS $EXPECTED_VERSION'S OWN set_config FROM THE RELEASE COMMIT, RUN AS THE BOOK'S OWNER IN A FOLDER OF ITS OWN IN THE CONTAINER'S /tmp, REMOVED AFTER, AGAINST THE DATA FOLDER — VALUE 0, EACH SWITCH THAT READS ON ITS OWN COMMAND, ALONE; IT WRITES THE KYC FILE AND THE STORE ROW TOGETHER. NEVER A HAND EDIT OF ONE FILE, WHICH WOULD LEAVE THE STORE ROW ON; NEVER THIS SCRIPT (root docs/81 §R.6.5 RVC-4, RD31):"
    case ",$n," in *:p*|*:d*|*+p*|*+d*) note "$c WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/81 §R.6.5 RVC-4)" ;; esac
    evu_repair "$c" "$n"
    stop "NO-GO ($c): $(ns_say "$n") reads on (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s the store row; no value is read out). Parts E, V and U stay off at the deploy and are turned on after it, each by its own step as the summary prints it (root docs/81 §R.6 RD8, RD22); the repair is printed above, each command alone$( [ "$c" = "EVU-B1" ] && echo "; it was turned on during this run, after stage A"). $nd. Send the log file"
  fi
  ok "$c existing_customer_enabled, winback_ended_enabled and customer_standing_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place's own value against the off values, the rule's controls holding (an in-memory '1' reads on in each place, off values read off)$( [ "$c" = "EVU-B1" ] && echo ", read again after DEPLOY, before the copy")"
  note "$c the pin's own readers, as the jobs read them: ExistingCustomer::on (ec) and CustomerStanding::on (cs) over PluginConfig::read, and winback_ended_enabled over the store row first as cron/customer_reminders.php reads it (wbrow) — $(qf_kv "$o" evuread) (1 on, 0 off; a note)"
  [ "$c" = "EVU-G1" ] || return 0
  note "EVU-N1 the other five new keys — Part E's four settings and O15's ai_plan_exclude_ids — reported, never judged (root docs/81 §R.6 RD8; LK-B1 and LK-CA1 keep them as found): $(evu_x5 "$o"); O15: $(evu_exn "$o")"
  return 0
}
@C_LINES@
evu_show_lines() { grep -E '^  [^:]* \((existing_customer_enabled|winback_ended_enabled|customer_standing_enabled)\): ' <<<"$1"; }
@C_WORD@
evu_show_word() { sed -n "s/^  [^:]* ($2): //p" <<<"$1" | head -1 | sed 's/;.*//'; }
@C_SAY@
evu_show_say() { local s; s="$(sed -nE 's/^  [^:]* \(([a-z_]+)\): (.*)$/\1 \2/p' <<<"$1" | paste -sd'|' - | sed 's/|/, /g')"; printf '%s' "${s:-not read}"; }
@C_STAGE@
evu_stage() {
  local o c ca l lb ld cc cl n cw lw t
  EVU_SHOW_A="$(evu_show_lines "$(qf_tool "$1" show)")"
  if [ "$(evu_show_word "$EVU_SHOW_A" existing_customer_enabled)|$(evu_show_word "$EVU_SHOW_A" winback_ended_enabled)|$(evu_show_word "$EVU_SHOW_A" customer_standing_enabled)" = "off|off|off" ]; then
    note "EVU-CA1 stage A: the pin's tool's show on QF-G1's copy — $(evu_show_say "$EVU_SHOW_A") (after the copy the installed tool's must read the same, line for line; the tool is the pin's bytes in both)"
  else
    note "EVU-CA1 STAGE A: THE PIN'S TOOL'S SHOW ON QF-G1'S COPY DID NOT READ PARTS E, V AND U OFF ($(evu_show_say "$EVU_SHOW_A")) — AFTER THE COPY EVU-CA1 JUDGES THE THREE SWITCHES WITHOUT COMPARING PART E'S LINE WITH STAGE A'S"
    EVU_SHOW_A=""
  fi
  t="$BASELINE_VERSION's win-back (status 3, else 5) stops for good at the copy, and Part V sends to services ended @VTO@–@VFROM@ days earlier, only once winback_ended_enabled is on (off: no uCRM request at all)"
  WB_A="unread"; WB_CLAIMS="?"; WB_LEDGER="?"
  o="$(qf_php wb "$1/code" "$1")"
  case "$o" in "wb=read "*) ;; *) note "WB-N1 WIN-BACK TODAY COULD NOT BE READ ON QF-G1'S COPY ($(printf '%s' "${o:-no answer}" | tr -c 'A-Za-z0-9_=:.,?-' '_' | cut -c1-80)) — NOT ESTABLISHED: N-V3 (scripts/part-e-readings.sh, read-only) READS IT. $t (root docs/81 §R.6 RD13; §R.6.5 RD33)"; return 0 ;; esac
  c="$(kv "$o" claims)"; ca="$(kv "$o" claimsall)"; ld="$(kv "$o" ledger)"; l="$(kv "$o" ledgern)"; lb="$(kv "$o" ledgerby)"; cc="$(kv "$o" ctlc)"; cl="$(kv "$o" ctll)"
  WB_CLAIMS="${c:-?}"; WB_LEDGER="${ld:-?}:${l:-?}"
  if [ "$cc" = "bad" ] || [ "$cl" = "bad" ] || { [ "$cc" != "ok" ] && [ "$c" != "absent" ]; } || { [ "$cl" != "ok" ] && [ "$ld" != "absent" ]; }; then
    note "WB-N1 NOT ESTABLISHED — THE CONTROLS DID NOT HOLD (claims $cc, ledger $cl): ONE WB ROW AND ONE winback ROW PLANTED TODAY IN A THROWAWAY IN-MEMORY COPY OF EACH TABLE MUST EACH COUNT ONCE, AND OLDER ROWS MUST NOT — N-V3 (scripts/part-e-readings.sh, read-only) READS WIN-BACK. $t (root docs/81 §R.6.5 RD33)"
    return 0
  fi
  case "$c" in absent) cw="the claims' table (notification_dedup) is absent" ;; *) cw="$c claim(s) (WB<service id>) in the last @CD@ days, the most the maintenance job keeps ($ca in all)" ;; esac
  case "$ld" in
    absent) lw="the ledger's table (wa_auto_sends) is absent" ;;
    off) lw="the ledger is off (wa_send_ledger, as the workers read it), so it records no win-back$( [ "$l" = "0" ] || echo "; $l winback row(s) from when it was on lie in the last @LD@ days ($lb)")" ;;
    on) lw="the ledger: $l winback row(s) in the last @LD@ days$( [ "$l" = "0" ] || echo " ($lb)")" ;;
    *) lw="the ledger's state could not be read; $l winback row(s) in the last @LD@ days$( [ "$l" = "0" ] || echo " ($lb)")" ;;
  esac
  n=0
  case "$c" in ''|*[!0-9]*) ;; *) n=$((n + c)) ;; esac
  case "$l" in ''|*[!0-9]*) ;; *) n=$((n + l)) ;; esac
  if [ "$n" -gt 0 ]; then
    WB_A="sending"
    note "WB-N1 TODAY'S WIN-BACK IS SENDING — $cw; $lw (counts only, never a name or a number) — $t: H0c IS PRINTED IN THE DEPLOY RUN'S SUMMARY RIGHT AFTER A PASSED DEPLOY, NOT LAST (root docs/81 §R.6 RD13, RD22; §R.6.5 RD33, RVC-16)"
  elif [ "$c" = "absent" ]; then
    note "WB-N1 WIN-BACK TODAY IS NOT ESTABLISHED: $cw, so no claim can be counted; $lw — N-V3 (scripts/part-e-readings.sh, read-only) READS IT. $t (root docs/81 §R.6.5 RD33)"
  else
    WB_A="none"
    note "WB-N1 win-back today, on QF-G1's copy (read-only; counts only): $cw; $lw; the controls held (one WB row and one winback row planted today in a throwaway in-memory copy of each table counted once each, the older ones left out) — $t: H0c stays last among the owner's steps (root docs/81 §R.6 RD13, RD22; §R.6.5 RD33)"
  fi
  return 0
}
@C_REC@
wb_rec() {
  WB_A="$(sed -n 's/^WB_A=//p' "$STATE" 2>/dev/null | tail -n1)"; WB_CLAIMS="$(sed -n 's/^WB_CLAIMS=//p' "$STATE" 2>/dev/null | tail -n1)"; WB_LEDGER="$(sed -n 's/^WB_LEDGER=//p' "$STATE" 2>/dev/null | tail -n1)"
  case "$WB_A" in
    sending|none|unread) note "WB-N1 as the deploy's stage A read it (its state file): win-back $WB_A — claims in the last @CD@ days ${WB_CLAIMS:-?}, the ledger ${WB_LEDGER:-?} (its state, then its winback rows in the last @LD@ days) (root docs/81 §R.6.5 RD33)" ;;
    *) WB_A="unread"; note "WB-N1 THE DEPLOY'S STATE FILE HOLDS NO WIN-BACK READING — NOT ESTABLISHED: N-V3 (scripts/part-e-readings.sh, read-only) READS IT (root docs/81 §R.6.5 RD33)" ;;
  esac
}
@C_RD@
evu_rd() { tr ',' '\n' <<<"$1" | sed -n "s/^$2://p" | head -1; }
@C_AO@
evu_ao() {
  local w=""
  case "$4|$5" in "1|on") w=on ;; "0|off") w=off ;; esac
  case "$3" in 1) [ "$w" = "on" ] || w="" ;; 0) [ "$w" = "off" ] || w="" ;; *) w="" ;; esac   # a live reading not taken never agrees (review X1)
  case "$w" in
    on) ok "EVU-ON $1 on ($2): its reader reads it on — through the pin's code on the live places, and through the installed code on a fresh copy — and the installed tool's show reads it on$( [ "$2" = "existing_customer_enabled" ] && echo "; who it counts, ExistingCustomer::LIVE_STATUSES, is judged above")" ;;
    off) ok "EVU-CA1 $1 off ($2): its reader reads it off, on the live places and on a fresh copy, and the installed tool's show reads it off" ;;
    *) bad "EVU-CA1 $1 ($2) reads ${3:-not read} through the pin's code on the live places, ${4:-not read} through the installed code on a fresh copy, and ${5:-not read} in the installed tool's show — they must agree (1 on, 0 off; no value)" ;;
  esac
}
@C_AFTER@
evu_after() {
  local inst="$1" o r s v sub k w e a x
  cih_main || true   # the run's folder, made in this shell before the reading and the copy below, which run in $( … ) (DS3-fix1)
  [ "$MODE" = "after" ] && [ -z "$WB_A" ] && wb_rec
  [ -n "$inst" ] || { bad "EVU-CA1 no copy of the installed code to read with — Parts E, V and U are not judged after the copy"; return 0; }
  lk_key_init || true
  o="$(lk_read)"   # a fresh reading of the four places, never LK-B1's
  if ! lk_ok "$o" || [ "$(qf_kv "$o" evuctl)" != "ok" ] || [ -z "$(qf_kv "$o" evu)" ]; then
    bad "EVU-CA1 the four places could not be read again after the copy, or the switch rule's controls did not hold there ($(printf '%s' "${o%% map=*}" | cut -c1-160)) — Parts E, V and U's switches are not judged in them"; o=""
  fi
  sub="$(qf_copy ex "$inst")" || { bad "EVU-CA1 a fresh copy of the book could not be made — ${sub:-?}; Parts E, V and U are not judged through the installed code"; return 0; }
  dxo sh -c 'mkdir -m 700 "$1/on" && cp "$1/plugin.sqlite3" "$1/on/plugin.sqlite3" && { [ ! -f "$1/config.json" ] || cp "$1/config.json" "$1/on/config.json"; } && { [ ! -f "$1/vault.json" ] || cp "$1/vault.json" "$1/on/vault.json"; } && mkdir -p "$1/on/code" && cp -R "$1/code/." "$1/on/code/"' _ "$sub"
  r="$(qf_php ex "$sub/code" "$sub")"
  s="$(evu_show_lines "$(qf_tool "$sub" show)")"
  v="$(evu_show_lines "$(qf_tool "$sub/on" show)")"
  cih_drop "$sub"
  case "$r" in "ex=read "*) ;; *) bad "EVU-CA1 the installed ExistingCustomer and CustomerStanding could not be read on a fresh copy ($(printf '%s' "${r:-no answer}" | tr -c 'A-Za-z0-9_=:.,?-' '_' | cut -c1-80))"; return 0 ;; esac
  [ "$(kv "$r" known)" = "same" ] || { bad "EVU-CA1 NOT ESTABLISHED — the installed ExistingCustomer::KNOWN_STATUSES is not @KNOWN@: the class read is not the one shipped, so nothing it says is judged"; return 0; }
  [ "$(kv "$r" ctl)" = "ok" ] || { bad "EVU-CA1 the controls did not hold through the installed code on the copy ($(kv "$r" ctl)): each switch '1' in memory must read on (Uganda, through the copy's own vault) and E's and U's forced to South Sudan must read off — its readings of off say nothing"; return 0; }
  for k in existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
    [ "$(evu_show_word "$v" "$k")" = "on" ] || { bad "EVU-CA1 the control did not hold: on a sub-copy with the three switches at '1' in its kyc_config.json (onfile=$(kv "$r" onfile)), the installed tool's show does not read $k on ($(evu_show_say "$v")) — its readings of off say nothing"; return 0; }
  done
  if [ "$(kv "$r" live)" = "same" ]; then ok "EVU-CA1 the installed ExistingCustomer::LIVE_STATUSES is @LIVE@ — 1 active and 3 suspended, compared whole and in order (root docs/81 §R.6 RD15); KNOWN_STATUSES @KNOWN@, the control that the class read is the one shipped"
  else bad "EVU-CA1 the installed ExistingCustomer::LIVE_STATUSES is not @LIVE@ ($(kv "$r" livel)) — Part E would count other uCRM statuses than 1 active and 3 suspended (root docs/81 §R.6 RD15)"; fi
  if [ "$MODE" != "after" ]; then
    w=""
    [ -z "$o" ] || { x="$(qf_kv "$o" evu)"; [ "$x" = "-" ] || w="$w; $(ns_say "$x") in the four places"; }
    for k in ec cs wb; do [ "$(kv "$r" "$k")" = "0" ] || w="$w; $k=$(kv "$r" "$k") through the installed code on the copy"; done
    for k in existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
      x="$(evu_show_word "$s" "$k")"; [ "$x" = "off" ] || w="$w; $k ${x:-not read} in the installed tool's show"
    done
    e="$(grep -F '(existing_customer_enabled): ' <<<"$s")"; a="$(grep -F '(existing_customer_enabled): ' <<<"$EVU_SHOW_A")"
    [ -z "$a" ] || [ "$e" = "$a" ] || w="$w; Part E's line in the installed tool's show is not stage A's ($(evu_show_say "$e") now, $(evu_show_say "$a") then)"
    if [ -z "$w" ]; then ok "EVU-CA1 after the copy, Parts E, V and U's switches read off: in all four places on a fresh reading$( [ -n "$o" ] || echo " (not read — above)") — absent or an off value, the rule's controls holding — and through the INSTALLED code on a fresh copy, ExistingCustomer::on, CustomerStanding::on and winback_ended_enabled over the store row first all 0, the installed tool's show reading each off$( [ -z "$a" ] || echo ", Part E's line the same as stage A's through the pin's tool")"
    else bad "EVU-CA1 after the copy Parts E, V and U do not read as the deploy found them: ${w#; } — the deploy found all three switches off (EVU-G1, EVU-B1), and nothing in it was to turn one on (root docs/81 §R.6.5 RD30)"; fi
    [ -n "$a" ] || note "EVU-CA1 Part E's line was not compared with stage A's: stage A's show was not read (now: $(evu_show_say "$e"))"
    note "EVU-CA1 the other five new keys are judged by LK-CA1 with every kept key — equal to LK-B1's, key by key and place by place (root docs/81 §R.6.5 RD30); now: $( [ -n "$o" ] && evu_x5 "$o" || echo "not read"); O15: $(evu_exn "$o")"
  else
    x="$( [ -z "$o" ] || qf_kv "$o" evuread )"
    evu_ao "Part E" existing_customer_enabled "$(evu_rd "$x" ec)" "$(kv "$r" ec)" "$(evu_show_word "$s" existing_customer_enabled)"
    evu_ao "Part V" winback_ended_enabled "$(evu_rd "$x" wbrow)" "$(kv "$r" wb)" "$(evu_show_word "$s" winback_ended_enabled)"
    evu_ao "Part U" customer_standing_enabled "$(evu_rd "$x" cs)" "$(kv "$r" cs)" "$(evu_show_word "$s" customer_standing_enabled)"
    [ -z "$o" ] || [ "$(qf_kv "$o" evu)" = "-" ] || note "EVU-CA1 by the off rule, in the four places: $(ns_say "$(qf_kv "$o" evu)") read on (a place a switch's reader does not read is named here, never judged; no value)"
    note "EVU-CA1 the other five new keys as they stand now — LK-AO names every key changed since the deploy, the owner's steps (root docs/81 §R.6.5 RD30): $( [ -n "$o" ] && evu_x5 "$o" || echo "not read"); O15: $(evu_exn "$o")"
  fi
  return 0
}
@C_RUN@
sc_run() {
  local d o t
  d="/tmp/dnb-$EXPECTED_VERSION-scca1-$TS-$$-$RANDOM"
  dxo mkdir -m 700 "$d" || { printf 'rc=nofolder\nfiles=?\n'; return 0; }
  o="$(docker exec -u "$DB_OWNER" -e DN_DATA_DIR="$d" -e DN_VAULT_FILE="$d/vault.json" "$CONTAINER" sh -c 'php "$1/tools/set_config.php" --key "$2" --value "$3" 2>&1; echo "rc=$?"' _ "$1" "$2" "$3" 2>/dev/null </dev/null)"
  t="$(dxo sh -c 'find "$1" -mindepth 1 | wc -l' _ "$d" | tr -d ' ')"
  cih_drop "$d"
  printf '%s\nfiles=%s\n' "$o" "${t:-?}"
}
@C_NO@
sc_no() {
  local o rc t
  o="$(sc_run "$1" "$2" "$3")"
  rc="$(sed -n 's/^rc=//p' <<<"$o" | tail -n1)"; t="$(sed -n 's/^files=//p' <<<"$o" | tail -n1)"
  if grep -qF 'is not one of the settings this tool manages' <<<"$o"; then printf '%s: refused as not one of the settings the tool manages; ' "$2"
  elif [ "$rc" != "1" ]; then printf '%s: exit %s, not 1; ' "$2" "${rc:-none}"
  elif ! grep -qF -- "$4" <<<"$o"; then printf '%s: exit 1 without its own refusal; ' "$2"
  elif [ "$t" != "0" ]; then printf '%s: %s file(s) left in its throwaway folder; ' "$2" "${t:-?}"
  fi
}
@C_SCA@
sc_after() {
  local inst="$1" w o rc
  [ -n "$inst" ] || { bad "SC-CA1 no copy of the installed code to read with — set_config's refusals are not judged"; return 0; }
  w="$(sc_no "$inst" existing_customer_scope @SCOPE_BAD@ "@MSG_SCOPE@")"
  if [ -z "$w" ]; then ok "SC-CA1 the installed tools/set_config.php, from the copy of the installed code on an empty throwaway data folder of its own (never the live one), refuses existing_customer_scope @SCOPE_BAD@ — \"is not a scope: use sales or all\", exit 1: the folder still empty"
  else bad "SC-CA1 the installed set_config does not refuse existing_customer_scope @SCOPE_BAD@ as it must (exit 1, its own refusal, the throwaway folder still empty): ${w%; }"; fi
  w="$(sc_no "$inst" existing_customer_reply_hours @HLO@ "@MSG_HOURS@")$(sc_no "$inst" existing_customer_reply_hours @HHI@ "@MSG_HOURS@")$(sc_no "$inst" existing_customer_alert_cooldown_hours @HLO@ "@MSG_HOURS@")$(sc_no "$inst" existing_customer_alert_cooldown_hours @HHI@ "@MSG_HOURS@")"
  if [ -z "$w" ]; then ok "SC-CA1 the installed set_config refuses existing_customer_reply_hours and existing_customer_alert_cooldown_hours at @HLO@ and at @HHI@ — \"is not a whole number of hours between @HMIN@ and @HMAX@\", each exit 1, each throwaway folder still empty"
  else bad "SC-CA1 the installed set_config does not refuse the hours outside @HMIN@ to @HMAX@ as it must: ${w%; }"; fi
  w="$(sc_no "$inst" existing_customer_reply_text "$(printf '%*s' @TLEN@ '' | tr ' ' a)" "@MSG_LONG@")$(sc_no "$inst" existing_customer_reply_text "@ESC_TEXT@" "@MSG_ESC@")"
  if [ -z "$w" ]; then ok "SC-CA1 the installed set_config refuses existing_customer_reply_text of @TLEN@ characters (\"longer than @TMAX@ characters\") and one holding \"@ESC_WORD@\" (\"a word that closes a customer's follow-up as escalated\"), each exit 1, each throwaway folder still empty"
  else bad "SC-CA1 the installed set_config does not refuse Part E's fixed reply as it must: ${w%; }"; fi
  w="$(sc_no "$inst" ai_plan_exclude_ids "@IDS_BAD@" "@MSG_IDS@")"
  if [ -z "$w" ]; then ok "SC-CA1 the installed set_config refuses ai_plan_exclude_ids \"@IDS_BAD@\" — \"is not a list of uCRM plan ids\", exit 1: the throwaway folder still empty"
  else bad "SC-CA1 the installed set_config does not refuse ai_plan_exclude_ids \"@IDS_BAD@\" as it must: ${w%; }"; fi
  o="$(sc_run "$inst" ai_plan_exclude_ids "@IDS_IN@")"; rc="$(sed -n 's/^rc=//p' <<<"$o" | tail -n1)"
  if [ "$rc" = "0" ] && grep -qxF "  ai_plan_exclude_ids = @IDS_OUT@" <<<"$o"; then ok "SC-CA1 the control: on an empty throwaway data folder of its own the installed set_config accepts ai_plan_exclude_ids \"@IDS_IN@\" — exit 0 and its own line \"  ai_plan_exclude_ids = @IDS_OUT@\", both ids kept, normalised (judged by that line alone, never printed; the folder dropped at once; root docs/81 §R.6.5 RD36)"
  else bad "SC-CA1 the control did not hold: on an empty throwaway data folder the installed set_config did not accept ai_plan_exclude_ids \"@IDS_IN@\" (exit ${rc:-none}; its line \"  ai_plan_exclude_ids = @IDS_OUT@\" $(grep -qxF "  ai_plan_exclude_ids = @IDS_OUT@" <<<"$o" && echo printed || echo NOT printed)) — the refusals above say nothing without it"; fi
  w="$(sc_no "$inst" connection_quote_full_enabled 1 "@MSG_QF@")"
  if [ -z "$w" ]; then ok "SC-CA1 Part QF's order still holds: on an empty throwaway data folder the installed set_config refuses connection_quote_full_enabled 1 — \"Not yet: quote_fees_enabled is off\", exit 1: the folder still empty"
  else bad "SC-CA1 Part QF's order refusal does not hold as it must: ${w%; }"; fi
  return 0
}
"""

EVU_G1_CALL = ('  evu_check EVU-G1 "$LK_G1"   # EVU-G1 — existing_customer_enabled, winback_ended_enabled and '
               'customer_standing_enabled off in the four places their readers read, on LK-G1\'s reading (root docs/81 '
               '§R.6 RD8): a refusal stops here, nothing changed; EVU-N1 reports the other five new keys\n')
EVU_B1_CALL = ('  evu_check EVU-B1 "$o"   # EVU-B1 — the same on this reading, right after NS-B1 and before it is compared '
               'with LK-G1\'s (root docs/81 §R.6 RD8): a refusal stops here, nothing copied\n')
EVU_STAGE_CALL = ('  evu_stage "$sub"   # EVU-CA1\'s stage-A show and WB-N1 — 5.18.109 (root docs/81 §R.6 RD13, RD15; §R.6.5 '
                  'RD33): the pin\'s tool\'s show of Parts E, V and U on this copy, kept for after the copy, and win-back '
                  'today, counts only\n')
WB_STATE = ("  # 5.18.109 (root docs/81 §R.6.5 RD33): WB-N1's reading at stage A — win-back today, counts and fixed words only —\n"
            "  # read back by --after-only (wb_rec) for H0c's place among the owner's steps (RD22, RVC-16)\n"
            '  printf \'WB_A=%s\\nWB_CLAIMS=%s\\nWB_LEDGER=%s\\n\' "${WB_A:-}" "${WB_CLAIMS:-}" "${WB_LEDGER:-}" >> "$STATE"\n')
R_EVU = (_cmt("EVU-CA1 — 5.18.109 (root docs/81 §R.6 RD15; §R.6.5 RD30), after the copy: Parts E, V and U on a fresh "
              "reading of the four places and through the INSTALLED code on a fresh copy — in the deploy run the three "
              "switches off (absent or an off value, never \"absent\" alone), Part E's show line as stage A's; in "
              "--after-only each switch's readings agreeing, EVU-ON where one reads on, and WB-N1's reading from the "
              "deploy's state file (RD33); ExistingCustomer::LIVE_STATUSES in both. Reports; never stops.")
         + 'hdr "R. Parts E, V and U, installed (5.18.109, EVU-CA1; read-only — a fresh reading of the four places, a fresh '
         'copy through the installed code and the installed tool\'s show)"\n'
         + 'evu_after "${ICODE_R:-}"\n'
         + _cmt("SC-CA1 — 5.18.109 (root docs/81 §R.6 RD15; §R.6.5 RD36), after the copy: the installed set_config's "
                "refusals of Part E's four settings and O15's list, each on an empty throwaway data folder of its own in "
                "the container's /tmp, never the live one — exit 1, its own message, the folder still empty; the "
                "controls, two ids accepted (judged by their \"key = value\" line, never printed) and Part QF's order "
                "refusal. Reports; never stops.")
         + 'hdr "R. set_config\'s 5.18.109 refusals, installed (SC-CA1; read-only — on throwaway data folders of their own, '
         'never the live one)"\n'
         + 'sc_after "${ICODE_R:-}"\n')


def apply(doc, ctx):
    repo, plugin, pin, base, dev = ctx["repo"], ctx["plugin"], ctx["pin_full"], ctx["base_full"], ctx["dev"]
    if (ctx["v_old"], ctx["v_new"]) != (V_OLD, V_NEW):
        raise SystemExit(f"PART EVU: partA hands on {ctx['v_old']} → {ctx['v_new']}, not {V_OLD} → {V_NEW}")
    b7 = base[:7]

    def show(c, f):
        return git(repo, "show", f"{c}:{plugin}/{f}").decode()

    def blob(c, f):
        return git(repo, "rev-parse", f"{c}:{plugin}/{f}").decode().strip()

    def same(f):
        return blob(base, f) == blob(pin, f)

    def once(text, s, what, n=1):
        if text.count(s) != n:
            raise SystemExit(f"PART EVU: {what} is not as this part reads it ({text.count(s)} found, {n} expected): {s[:110]!r}")

    def grep_l(c, rx, *excl):
        r = subprocess.run(["git", "-C", repo, "grep", "-l", "-E", rx, c, "--", plugin, *[f":!{plugin}/{e}" for e in excl]],
                           capture_output=True)
        return r.returncode, sorted(ln.split(":", 1)[1][len(plugin) + 1:] for ln in r.stdout.decode().split("\n") if ln)

    def one_int(text, rx, what):
        m = re.findall(rx, text, re.M)
        if len(m) != 1:
            raise SystemExit(f"PART EVU: {what}: {len(m)} found, 1 expected")
        return m[0]

    # ══ Git assertions first ══
    # C11: HK07's scan, class table and controls at the base and at the pin (5.18.104's partF regexes, carried)
    HK7_SCAN = re.compile(r"^function wsb_send_sites\(string \$tree\): array\n\{\n.*?^\}$", re.S | re.M)
    HK7_TABLE = re.compile(r"\$ctx->run\('HK07 [^']*', function \(\) use \(\$ctx\) \{\n        \$classes = (\[\n.*?\n        \]);\n"
                           r"        \$sites = wsb_send_sites\(\$ctx->tree\(\)\);\n        \$ctx->t\(count\(\$sites\) >= (\d+), ", re.S)
    HK7_HANDLE = ("in_array(['workers/AiReplyWorker.php', 'handle'], array_map(function ($s) { return [$s[0], $s[1]]; }, $sites), "
                  "true)")
    hk7 = {}
    for c in (base, pin):
        tw = show(c, "tests/test_wa_send_budget.php")
        sc, tb = HK7_SCAN.findall(tw), HK7_TABLE.findall(tw)
        if len(sc) != 1 or len(tb) != 1 or tw.count(HK7_HANDLE) != 1:
            raise SystemExit(f"PART EVU: HK07's scan, class table or handle control is not found once at {c[:7]} (C11)")
        hk7[c] = (sc[0], tb[0][0], tb[0][1])
    HK7_ADD = ("'maybeSendFlyer' => 'a reply'],\n",
               "'maybeSendFlyer' => 'a reply',\n"
               "                // 5.18.109 (root docs/81 §Y.3 A2): Part E's fixed reply, sent on the turn's own line as CLASS_REPLY\n"
               "                'existingCustomerTurn' => 'a reply'],\n")
    if hk7[base][0] != hk7[pin][0] or hk7[base][2] != hk7[pin][2] or \
            hk7[base][1].count(HK7_ADD[0]) != 1 or hk7[base][1].replace(HK7_ADD[0], HK7_ADD[1], 1) != hk7[pin][1]:
        raise SystemExit("PART EVU: HK07 changes at the pin by more than Part E's one entry (C11)")
    # ── the design's words this part prints or acts on, read off root docs/81 at HEAD ──
    rd = git(dev, "show", f"HEAD:{DESIGN}").decode()
    for s in ("**any on is NO-GO**, at the first deploy and on `--redeploy`, naming the places",
              "After the copy the three switches are judged **off** (absent or 0), never \"absent\"",
              "an **-ON check** runs through the installed code (E on: `LIVE_STATUSES` and `show` read on; U on: `show`; "
              "V on: `show`)",
              "RD8's repair (5.18.109's `set_config` from the pin, value 0)",
              "a positive control plants a WB row and a winback row on a throwaway copy and counts each",
              "RD15's accepted controls run on an empty throwaway data folder, judged by their `key = value` line, never printed"):
        once(rd, s, "root docs/81 §R.6")
    true_words = "5.18.108's win-back (status 3, else 5) stops for good at the copy, and Part V sends to services ended 7–10 days earlier"
    once(rd, true_words, "RD33's note")
    LD = int(one_int(rd, r"in the last (\d+) days, as counts", "RD13's ledger window"))
    CD_RD = int(one_int(rd, r"RD13's claims half covers at most (\d+) days \(`cron_maintenance` purges older rows\)",
                        "RD33's claims window"))
    live_rd = one_int(rd, r"`ExistingCustomer::LIVE_STATUSES === (\[[0-9, ]+\])`", "RD15's LIVE_STATUSES")
    m = re.findall(r"an `existing_customer_scope` other than `sales` or `all`, the two hour keys at (\d+) and (\d+), a reply "
                   r"text over (\d+) characters or holding an escalation word, `ai_plan_exclude_ids` \"([^\"]+)\"; controls: "
                   r"two ids accepted, QF's order refusal still holds", rd)
    if len(m) != 1:
        raise SystemExit("PART EVU: RD15's set_config cases are not in root docs/81 once")
    h_lo_rd, h_hi_rd, tmax_rd, IDS_BAD = int(m[0][0]), int(m[0][1]), int(m[0][2]), m[0][3]

    # ── RD9: 3767406's writers — no file names any of the eight keys; its set_config and its switch tool refuse an
    #    unmanaged or undeclared key; its generic writers: set_email_brand.php's --set and saveOverrides' mirror ──
    rc, files = grep_l(base, "|".join(E8))
    if rc != 1 or files:
        raise SystemExit(f"PART EVU: a {b7} file names one of the eight keys ({files}) — RD8's and RD9's claim would not hold")
    bsc = show(base, "tools/set_config.php")
    once(bsc, "if (!array_key_exists($key, $FLAGS)) {", f"{b7}'s set_config refusing an unmanaged key")
    once(bsc, '" is not one of the settings this tool manages.', f"{b7}'s set_config's unmanaged-key message")
    once(show(base, "lib/SalesFollowupLadder.php"), "if ($keys === null) return $no('undeclared', $name . ' is not a declared setting');",
         f"{b7}'s switch tool refusing an undeclared setting")
    beb = show(base, "tools/set_email_brand.php")
    once(beb, "$changes[trim($k)] = trim($v);", f"{b7}'s generic --set writer")
    once(beb, "PluginConfig::saveOverrides($dataDir, $changes);", f"{b7}'s generic --set writer's save")
    once(show(base, "lib/PluginConfig.php"), "self::mirrorToStore($dataDir, $existing, $cleared);",
         f"{b7}'s saveOverrides mirroring the store row")

    # ── RD9 at the pin: the readers of the three switches, exactly the six; their callers; set_config's three bools,
    #    named nowhere else in it (value 0 meets no refusal of its own), its save and its saved line ──
    rc, files = grep_l(pin, "|".join(EVU), "tests", "SAFETY.md")
    if rc != 0 or files != READERS:
        raise SystemExit(f"PART EVU: the pin's readers of the three switches are {files}, not the reviewed {READERS} — a new "
                         "reader must be shown to read p, d, k or s before EVU-G1 can stand for it")
    for rx, want in (("ExistingCustomer::on\\(", ["tools/sales_followup.php", "workers/AiReplyWorker.php"]),
                     ("CustomerStanding::on\\(", ["workers/AiReplyWorker.php"])):
        rc, files = grep_l(pin, rx, "tests", "SAFETY.md")
        if files != want:
            raise SystemExit(f"PART EVU: {rx[:-2]} is called at the pin by {files}, not {want}")
    aw = show(pin, "workers/AiReplyWorker.php")
    once(aw, "        return \\ExistingCustomer::on((array)$this->config, $this->dataDir !== '' ? $this->dataDir : null);",
         "the worker's call of ExistingCustomer::on")
    once(aw, "        return \\CustomerStanding::on((array)$this->config, $this->dataDir !== '' ? $this->dataDir : null);",
         "the worker's call of CustomerStanding::on")
    tool = show(pin, "tools/sales_followup.php")
    once(tool, "    $config = PluginConfig::read($root, $dataDir);\n    if (!StaffJobsGate::applies($config, $dataDir)) {\n"
               "        if ($cmd === 'show') { sf_out('not this install'); return 0; }\n", "the switch tool's configuration")
    for s in ("    sf_out('  5.18.109 E, one fixed reply to an existing customer (existing_customer_enabled): '\n"
              "         . (ExistingCustomer::on($config, $dataDir) ? 'on' : 'off') . '; scope ' . ExistingCustomer::scope($config));\n",
              "    $sfSw = function (string $k) use ($config): string { return filter_var(is_scalar($config[$k] ?? null) ? "
              "(string)$config[$k] : '', FILTER_VALIDATE_BOOLEAN) ? 'on' : 'off'; };\n",
              "    sf_out('  5.18.109 V, win-back after an ended service (winback_ended_enabled): ' . $sfSw('winback_ended_enabled'));\n",
              "    sf_out('  5.18.109 U, a customer\\'s standing in the prompt (customer_standing_enabled): ' . $sfSw('customer_standing_enabled'));\n",
              "function sf_out(string $line): void { echo $line . \"\\n\"; }"):
        once(tool, s, "the switch tool's show of Parts E, V and U")
    sc = show(pin, "tools/set_config.php")
    for k in EVU:
        once(sc, f"\n    '{k}' => ['bool',", f"the pin's set_config managing {k} as a bool")
        once(sc, f"'{k}'", f"the pin's set_config naming {k} only in its list")
    once(sc, "list($ok, $err) = PluginConfig::saveOverrides($dataDir, [$key => $new]);", "the pin's set_config's one save")
    once(sc, 'else                 echo "\\n  " . $key . " = " . $new . "\\n";', "the pin's set_config's saved line")
    once(sc, '" is not one of the settings this tool manages.', "the pin's set_config's unmanaged-key message")
    for f in ("lib/StaffJobsGate.php", "lib/UtcClock.php"):
        if not same(f):
            raise SystemExit(f"PART EVU: {f} differs between {b7} and the pin — ExistingCustomer requires it (the one-tree rule)")

    # ── the pin's readers as EVU-CA1 and EVU-ON read them through the installed code ──
    ec = show(pin, "lib/ExistingCustomer.php")
    LIVE = one_int(ec, r"^    const LIVE_STATUSES  = (\[[0-9, ]+\]);$", "ExistingCustomer::LIVE_STATUSES")
    KNOWN = one_int(ec, r"^    const KNOWN_STATUSES = (\[[0-9, ]+\]);$", "ExistingCustomer::KNOWN_STATUSES")
    if LIVE != live_rd:
        raise SystemExit(f"PART EVU: the pin's LIVE_STATUSES {LIVE} is not RD15's {live_rd}")
    if LIVE == KNOWN or not set(LIVE[1:-1].split(", ")) < set(KNOWN[1:-1].split(", ")):
        raise SystemExit("PART EVU: KNOWN_STATUSES does not strictly hold LIVE_STATUSES — it is no control on the class read")
    tmax = int(one_int(ec, r"^    const MAX_TEXT = (\d+);$", "ExistingCustomer::MAX_TEXT"))
    for s in ("    public static function on(array $config, ?string $dataDir): bool\n",
              "        return $v === 'sales' ? 'sales' : 'all';\n"):
        once(ec, s, "ExistingCustomer's on() and scope()")
    once(show(pin, "lib/CustomerStanding.php"), "    public static function on(array $config, ?string $dataDir): bool\n",
         "CustomerStanding::on")
    for l in ("bootstrap_data", "timezone", "UtcClock", "PluginConfig", "TenantProfile", "StaffJobsGate", "ExistingCustomer",
              "CustomerStanding", "WaSendBudget"):
        git(repo, "cat-file", "-e", f"{pin}:{plugin}/lib/{l}.php")

    # ── RD13, RD33: today's win-back (3767406's) and what 5.18.109's does instead; the claims' and ledger's writers ──
    wbb = show(base, "lib/WinBack.php")
    for s in ("        $ended = $this->crm->get('clients/services?statuses[]=3&limit=500') ?? [];\n",
              "        if (empty($ended)) $ended = $this->crm->get('clients/services?statuses[]=5&limit=500') ?? [];\n",
              '            $key = "WB{$svcId}";\n', "            if (!$this->notify->dedupMark($key)) continue;"):
        once(wbb, s, f"{b7}'s win-back (status 3, else 5; its WB claim)")
    wbp = show(pin, "lib/WinBack.php")
    sw = "        if (!self::truthy($this->config['winback_ended_enabled'] ?? null)) {\n"
    once(wbp, sw, "the pin's win-back switch")
    i = wbp.index(sw)
    if not (wbp.index("            return $out;\n        }\n", i) < wbp.index("$this->crm->get(")):
        raise SystemExit("PART EVU: the pin's WinBack makes a uCRM request before its switch's off return — \"off: no uCRM "
                         "request at all\" would not hold")
    vfrom = int(one_int(wbp, r"^        \$from  = \$today->modify\('-(\d+) days'\)->format\('Y-m-d'\);$", "Part V's window start"))
    vto = int(one_int(wbp, r"^        \$to    = \$today->modify\('-(\d+) days'\)->format\('Y-m-d'\);$", "Part V's window end"))
    if f"ended {vto}–{vfrom} days earlier" not in true_words:
        raise SystemExit(f"PART EVU: Part V's window at the pin is {vto}–{vfrom} days, not RD33's")
    for f in ("cron_maintenance.php", "lib/NotificationService.php", "lib/WaSendBudget.php", "migrations/089_quote_followups.sql"):
        if not same(f):
            raise SystemExit(f"PART EVU: {f} differs between {b7} and the pin — WB-N1 reads it as both")
    CD = int(one_int(show(pin, "cron_maintenance.php"), r"^    \$dedupPurged = \$notify->purgeDedupLog\((\d+)\);$",
                     "the maintenance job's purge of the claims"))
    if CD != CD_RD:
        raise SystemExit(f"PART EVU: the claims are purged after {CD} days, not RD33's {CD_RD}")
    nsv = show(pin, "lib/NotificationService.php")
    for s in ('"INSERT OR IGNORE INTO notification_dedup (dedup_key, sent_at) VALUES (?, ?)"',
              "exec(\"CREATE TABLE IF NOT EXISTS notification_dedup (\n                id INTEGER PRIMARY KEY AUTOINCREMENT,\n"
              "                dedup_key TEXT NOT NULL UNIQUE,\n                sent_at TEXT NOT NULL DEFAULT (datetime('now'))\n"
              "            )\");\n"):
        once(nsv, s, "the claims' writer and table")
    wsb = show(pin, "lib/WaSendBudget.php")
    for s in ("        'ops_win_back'           => 'winback',\n",
              "        return (string)($config['wa_send_ledger'] ?? '') === 'on' && StaffJobsGate::applies($config, $dataDir);\n"):
        once(wsb, s, "the ledger's winback kind and its on()")
    mig = show(pin, "migrations/089_quote_followups.sql")
    blk = mig[mig.index("CREATE TABLE IF NOT EXISTS wa_auto_sends ("):]
    blk = blk[:blk.index(");\n")]
    cols = dict(re.findall(r"^  ([a-z_]+) +([A-Z]+[^,\n]*),", blk, re.M))
    needed = [c for c, d in cols.items() if "NOT NULL" in d and "DEFAULT" not in d and c != "id"]
    planted = ["handset", "kind", "ref", "mode", "proactive", "local_day", "gap_s", "claimed_at", "outcome"]
    if not needed or not set(needed) <= set(planted) or not set(planted) <= set(cols):
        raise SystemExit(f"PART EVU: the planted winback row's columns {planted} do not meet wa_auto_sends' {needed}")
    rx = subprocess.run(["git", "-C", repo, "grep", "-n", "-i", "-E", "ALTER TABLE (wa_auto_sends|notification_dedup)", pin, "--",
                         plugin, f":!{plugin}/tests"], capture_output=True)
    if rx.returncode != 1:
        raise SystemExit("PART EVU: a pin file alters wa_auto_sends or notification_dedup — the planted rows were read off 089")

    # ── RD15, RD36: set_config's refusals at the pin, the inputs read off them ──
    i = sc.index("if (!$clear && in_array($key, ['existing_customer_reply_hours', 'existing_customer_alert_cooldown_hours'], true)) {\n")
    hb = sc[i:i + 400]
    lo, hi = map(int, one_int(hb, r"\(int\)\$new < (\d+) \|\| \(int\)\$new > (\d+)\) \{", "the hours' bounds"))
    m = re.findall(r'"\\" (is not a whole number of hours between (\d+) and (\d+), so nothing was saved\.)', hb)
    if len(m) != 1 or (int(m[0][1]), int(m[0][2])) != (lo, hi) or (lo - 1, hi + 1) != (h_lo_rd, h_hi_rd):
        raise SystemExit("PART EVU: the hours' refusal at the pin is not RD15's 0 and 169 just outside its bounds")
    MSG_HOURS = m[0][0]
    i = sc.index("if (!$clear && $key === 'existing_customer_reply_text' && trim($new) !== '') {\n")
    tb = sc[i:sc.index("\n}\n", i)]
    t_code = int(one_int(tb, r"if \(mb_strlen\(trim\(\$new\)\) > (\d+)\) \{", "the reply's limit"))
    MSG_LONG = one_int(tb, r"(That reply is longer than \d+ characters, so nothing was saved\.)", "the reply's limit refusal")
    if not (t_code == tmax == tmax_rd) or f"longer than {tmax} characters" not in MSG_LONG:
        raise SystemExit("PART EVU: the reply's limit differs between set_config, ExistingCustomer::MAX_TEXT and RD15")
    MSG_ESC = "a word that closes a customer's follow-up as escalated, so"
    once(tb, MSG_ESC, "Part E's escalation refusal")
    once(tb, "    $ecEsc = EmailReplyPolicy::scanForEscalation($new);\n", "Part E's escalation scan")
    erp = show(pin, "lib/EmailReplyPolicy.php")
    words = erp[erp.index("    const ESCALATION_WORDS = [\n"):]
    words = re.findall(r"'([^']+)'", words[:words.index("];")])
    esc = words[0]
    if not re.fullmatch(r"[a-z]+", esc) or "ucc" in esc:
        raise SystemExit(f"PART EVU: the first escalation word {esc!r} is not a plain word")
    ESC_TEXT = SC_ESC_TEXT.format(w=esc)
    if any(re.search(r"\b" + re.escape(w) + r"\b", ESC_TEXT.lower()) for w in words[1:]) or re.search(r"\d", ESC_TEXT):
        raise SystemExit("PART EVU: the escalation test text holds another escalation word or a digit")
    MSG_SCOPE = "is not a scope: use sales or all. Nothing was saved."
    once(sc, "if (!$clear && $key === 'existing_customer_scope' && !in_array(strtolower(trim($new)), ['sales', 'all', ''], true)) {\n"
             "    echo \"\\n  \\\"\" . $new . \"\\\" " + MSG_SCOPE + "\\n\\n\";\n", "Part E's scope refusal")
    MSG_IDS = "is not a list of uCRM plan ids (positive whole numbers, separated by commas), so nothing was saved."
    once(sc, MSG_IDS, "O15's list refusal")
    once(sc, "    $new = implode(',', $o15);\n", "O15's list saved normalised")
    MSG_QF = "Not yet: quote_fees_enabled is off. Switch quote_fees_enabled on first, then this. Nothing was saved."
    once(sc, MSG_QF, "Part QF's order refusal")
    fpx = show(pin, "lib/FeeProducts.php")
    PX = "/^\\s*[1-9][0-9]{0,9}\\s*(,\\s*[1-9][0-9]{0,9}\\s*)*$/"
    once(fpx, "        if ($v === '' || !preg_match('" + PX + "', $v)) return [];\n", "FeeProducts::planExcludeIds' rule")
    once(fpx, "        return array_values(array_unique(array_map('intval', explode(',', $v))));\n", "planExcludeIds' list")

    def plan_ids(v):   # FeeProducts::planExcludeIds, as asserted above
        v = v.strip()
        if v == "" or not re.fullmatch(PX[1:-1].replace("$", ""), v):
            return []
        return list(dict.fromkeys(int(x) for x in v.split(",")))
    ids = plan_ids(SC_IDS_IN)
    if len(ids) != 2 or set(ids) & ({2, 3} | set(ctx["o15_ids"])) or plan_ids(IDS_BAD):
        raise SystemExit("PART EVU: SC-CA1's accepted ids are not two fictitious ids, or RD15's refused list reads as ids")
    IDS_OUT = ",".join(str(x) for x in ids)
    if SC_SCOPE_BAD in ("sales", "all", ""):
        raise SystemExit("PART EVU: SC-CA1's scope input is a scope")

    # ── the source text this part needs, as the parts before it left it (partNS's lk fields; C1) ──
    for f in FUNCS:
        if len(re.findall(rf"(?m)^{f}\(\) \{{", doc.t)) != 1:
            raise SystemExit(f"PART EVU: {f}() is not defined once before this part runs")
    q = _qf_php(doc.t)
    for s in PHP_NEEDS + [VAULT, SX_END]:
        once(q, s, "QF_PHP as the parts before this one left it")
    for s in [LK_STAGE_A, NS_G1_CALL + LK_STAGE_CALL, NS_B1_CALL + LKB1_EQ, MG_STATE, R_CALL, LKG1_OLD, LKB1_OLD]:
        doc.must(s, 1, why="partEVU's anchor, as the parts before it left it")
    for s in ("evu_check", "evu_stage", "evu_after", "sc_after", "wb_rec", "WB_A=", "EVU_SHOW_A", "case 'ex':", "case 'wb':"):
        doc.mustnot(s, why="nothing of partEVU's is there before it runs")
    sa = [l for l in doc.t.split("\n") if l.startswith(SA_CALL)]
    if len(sa) != 1:
        raise SystemExit("PART EVU: the sa_stage call line (partSA's, C7) is not there once")
    sa_line = sa[0] + "\n"
    doc.must(sa_line + '  cih_drop "$sub"\n', 1, why="the sa_stage call, then QF-G1's copy dropped")
    ns_w = [len(l) for l in doc.t.split("\n") if l.startswith(NS_HEAD)]
    if len(ns_w) != 1:
        raise SystemExit("PART EVU: the NS block's head line (partNS's) is not there once")

    # ══ edits ══
    head = BLOCK_HEAD + "─" * (ns_w[0] - len(BLOCK_HEAD))
    code = BLOCK_CODE
    for k, v in COMMENTS.items():
        if code.count(f"@{k}@\n") != 1:
            raise SystemExit(f"PART EVU: the comment slot @{k}@ is not in the block once")
        code = code.replace(f"@{k}@\n", _cmt(v))
    block = head + "\n" + "".join(_cmt(p) for p in BLOCK_PARAS) + _fill(code, dict(
        CD=CD, LD=LD, LIVE=LIVE, KNOWN=KNOWN, VFROM=vfrom, VTO=vto, SCOPE_BAD=SC_SCOPE_BAD, MSG_SCOPE=MSG_SCOPE, HLO=lo - 1,
        HHI=hi + 1, HMIN=lo, HMAX=hi, MSG_HOURS=MSG_HOURS, TLEN=tmax + 1, TMAX=tmax, MSG_LONG=MSG_LONG, ESC_TEXT=ESC_TEXT,
        ESC_WORD=esc, MSG_ESC=MSG_ESC, IDS_BAD=IDS_BAD, MSG_IDS=MSG_IDS, IDS_IN=SC_IDS_IN, IDS_OUT=IDS_OUT, MSG_QF=MSG_QF))
    vx = dict(LIVE=LIVE, KNOWN=KNOWN)
    vw = dict(CD=CD, LD=LD, CDOLD=CD + 5, LDOLD=LD + 10)
    modes = _fill(_php_mode("ex", EX_DOC), vx) + _fill(EX_BODY, vx) + _fill(_php_mode("wb", WB_DOC), vw) + _fill(WB_BODY, vw)
    doc.sub("        $classes = " + hk7[base][1] + ";\n", "        $classes = " + hk7[pin][1] + ";\n",
            why="C11: QF-G3's send-site table, the pin's HK07 table")
    doc.sub(LKG1_OLD, LKG1_NEW, why="C2: LK-G1's comment names EVU-G1")
    doc.sub(LKB1_OLD, LKB1_NEW, why="C2: LK-B1's comment names EVU-B1")
    doc.insert_before(LK_STAGE_A, block, why="RD8, RD13, RD15, RD30, RD33, RD36: the E, V and U block")
    doc.insert_after(NS_G1_CALL, EVU_G1_CALL, why="RD8: EVU-G1, right after NS-G1")
    doc.insert_after(NS_B1_CALL, EVU_B1_CALL, why="RD8: EVU-B1, right after NS-B1, before LK-B1's equality")
    doc.insert_before(RBN, modes, why="C5: the ex and wb modes, before rbn")
    doc.insert_after(sa_line, EVU_STAGE_CALL, why="C7: evu_stage, after the sa_stage call")
    doc.insert_after(MG_STATE, WB_STATE, why="C10, RD33: WB-N1's reading in the state file")
    doc.insert_after(R_CALL, R_EVU, why="C8: EVU-CA1 and SC-CA1 in stage R, after SA-CA1")

    # ── handed on (HANDOFF.md): the codes printed, the modes for partFW's vault list (C4), the state file's keys, the
    #    display variables partDV assigns, SC-CA1's one run site (keepcheck's K1, K5; partZ's Z2), partFW's anchors ──
    run_site = ("docker exec -u \"$DB_OWNER\" -e DN_DATA_DIR=\"$d\" -e DN_VAULT_FILE=\"$d/vault.json\" \"$CONTAINER\" sh -c "
                "'php \"$1/tools/set_config.php\" --key \"$2\" --value \"$3\" 2>&1; echo \"rc=$?\"' _ \"$1\" \"$2\" \"$3\"")
    ctx["evu"] = dict(codes=CODES, vault_modes=["ex", "wb"], modes=["ex", "wb"], state_keys=["WB_A", "WB_CLAIMS", "WB_LEDGER"],
                      display_vars=[REPAIR[k] for k in EVU], sc_run_site=run_site, sc_folder="/tmp/dnb-$EXPECTED_VERSION-scca1-",
                      stage_call=EVU_STAGE_CALL, r_last='sc_after "${ICODE_R:-}"\n', state_line=WB_STATE.split("\n")[-2] + "\n",
                      claims_days=CD, ledger_days=LD, sc_inputs=dict(scope=SC_SCOPE_BAD, hours=(lo - 1, hi + 1), text_len=tmax + 1,
                                                                    esc=esc, ids_bad=IDS_BAD, ids_in=SC_IDS_IN, ids_out=IDS_OUT))

    # ══ results ══
    t = doc.t
    q = _qf_php(t)
    # C11: QF_PHP's hk7 holds the pin's scan and table, once each, and QF_HK7_MIN is the pin's count control
    for s, what in ((hk7[pin][0], "wsb_send_sites()"), ("        $classes = " + hk7[pin][1] + ";\n", "HK07's table"),
                    ("'existingCustomerTurn' => 'a reply'", "Part E's site")):
        once(q, s, f"C11: QF_PHP's hk7 holds the pin's {what}")
    once(t, f'QF_HK7_MIN="{hk7[pin][2]}"', "C11: QF_HK7_MIN, HK07's count control at the pin")
    for s in (modes + RBN, SX_END.replace(RBN, modes + RBN), VAULT):
        once(q, s, "QF_PHP after this part: the two modes before rbn, the vault list partFW writes")
    for s, n in ((block + LK_STAGE_A, 1), (NS_G1_CALL + EVU_G1_CALL + LK_STAGE_CALL, 1),
                 (NS_B1_CALL + EVU_B1_CALL + LKB1_EQ, 1), (modes, 1),
                 (sa_line + EVU_STAGE_CALL + '  cih_drop "$sub"\n', 1), (MG_STATE + WB_STATE, 1), (R_CALL + R_EVU, 1),
                 (LKG1_NEW, 1), (LKB1_NEW, 1),
                 ('evu_check EVU-G1 "$LK_G1"', 1), ('evu_check EVU-B1 "$o"', 1), ('evu_stage "$sub"', 1),
                 ('evu_after "${ICODE_R:-}"', 1), ('sc_after "${ICODE_R:-}"', 1),
                 ("  printf 'WB_A=%s\\nWB_CLAIMS=%s\\nWB_LEDGER=%s\\n' \"${WB_A:-}\" \"${WB_CLAIMS:-}\" \"${WB_LEDGER:-}\" >> \"$STATE\"\n", 1),
                 # the refusal's three tests: the controls, the reading, the switches — each a stop
                 ('  [ "$(qf_kv "$o" evuctl)" = "ok" ] || stop "NO-GO ($c): NOT ESTABLISHED — THE SWITCH RULE\'S CONTROLS DID NOT HOLD', 1),
                 ('  [ -n "$n" ] || stop "NO-GO ($c): NOT ESTABLISHED — Parts E, V and U\'s switches were not read', 1),
                 ('    evu_repair "$c" "$n"\n    stop "NO-GO ($c): $(ns_say "$n") reads on (p <plugin>/data/config.json', 1),
                 # the repair: each display variable printed alone, once; never the installed tool
                 ('      existing_customer_enabled) echo "      $EC_REPAIR_CMD" ;;', 1),
                 ('      winback_ended_enabled) echo "      $WB_REPAIR_CMD" ;;', 1),
                 ('      customer_standing_enabled) echo "      $CS_REPAIR_CMD" ;;', 1),
                 ("  owner_cmds || { note \"$1 NO COMMAND CAN BE PRINTED", 1),
                 ("    case \",$n,\" in *:p*|*:d*|*+p*|*+d*) note \"$c WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE", 1),
                 # WB-N1: its windows, its words, its control, its state
                 (f"dedup_key GLOB 'WB[0-9]*' AND sent_at >= datetime('now', '-{CD} days')", 1),
                 (f"WHERE kind = 'winback' AND claimed_at >= datetime('now', '-{LD} days')", 1),
                 ('  t="$BASELINE_VERSION\'s win-back (status 3, else 5) stops for good at the copy, and Part V sends to services '
                  f'ended {vto}–{vfrom} days earlier, only once winback_ended_enabled is on (off: no uCRM request at all)"', 1),
                 ("$cc = ($k['c'] === 1 && $k['ca'] === 2) ? 'ok' : 'bad';", 1), ("$cl = ($k['l'] === 1 && $k['lb'] === 'sent:1') ? 'ok' : 'bad';", 1),
                 ('  if [ "$cc" = "bad" ] || [ "$cl" = "bad" ] || { [ "$cc" != "ok" ] && [ "$c" != "absent" ]; } || { [ "$cl" != "ok" ] && [ "$ld" != "absent" ]; }; then', 1),
                 ('cw="the claims\' table (notification_dedup) is absent"', 1), ('lw="the ledger is off (wa_send_ledger', 1),
                 ('    WB_A="sending"\n', 1), ('    WB_A="none"\n', 1), ("H0c IS PRINTED IN THE DEPLOY RUN'S SUMMARY RIGHT AFTER A PASSED DEPLOY", 1),
                 ('  [ "$MODE" = "after" ] && [ -z "$WB_A" ] && wb_rec\n', 1),
                 ("  WB_A=\"$(sed -n 's/^WB_A=//p' \"$STATE\" 2>/dev/null | tail -n1)\"", 1),
                 # EVU-CA1: a fresh reading, the installed code, whole-list LIVE_STATUSES, the show and its control
                 ('  o="$(lk_read)"   # a fresh reading of the four places, never LK-B1\'s\n', 1),
                 (f"(ExistingCustomer::LIVE_STATUSES === {LIVE} ? 'same' : 'differ')", 1),
                 (f"(ExistingCustomer::KNOWN_STATUSES === {KNOWN} ? 'same' : 'differ')", 1),
                 ('  r="$(qf_php ex "$sub/code" "$sub")"\n  s="$(evu_show_lines "$(qf_tool "$sub" show)")"\n  v="$(evu_show_lines "$(qf_tool "$sub/on" show)")"\n', 1),
                 ('    [ "$(evu_show_word "$v" "$k")" = "on" ] || { bad "EVU-CA1 the control did not hold', 1),
                 ('    [ -z "$a" ] || [ "$e" = "$a" ] || w="$w; Part E\'s line', 1),
                 ('    evu_ao "Part E" existing_customer_enabled "$(evu_rd "$x" ec)" "$(kv "$r" ec)"', 1),
                 ('    evu_ao "Part V" winback_ended_enabled "$(evu_rd "$x" wbrow)" "$(kv "$r" wb)"', 1),
                 ('    evu_ao "Part U" customer_standing_enabled "$(evu_rd "$x" cs)" "$(kv "$r" cs)"', 1),
                 # SC-CA1: one run site on a throwaway folder, every case judged by exit, message, folder; the controls
                 (run_site, 1), ('  d="/tmp/dnb-$EXPECTED_VERSION-scca1-$TS-$$-$RANDOM"\n', 1),
                 ('  elif [ "$t" != "0" ]; then printf \'%s: %s file(s) left in its throwaway folder; \'', 1),
                 ('  elif [ "$rc" != "1" ]; then printf', 1), ("--key \"$2\" --value", 1),
                 (f'grep -qxF "  ai_plan_exclude_ids = {IDS_OUT}" <<<"$o"; then ok "SC-CA1 the control', 1),
                 (f'  w="$(sc_no "$inst" connection_quote_full_enabled 1 "{MSG_QF}")"', 1)):
        doc.must(s, n, why="partEVU's result")
    for f in ("evu_x5", "evu_exn", "evu_repair", "evu_check", "evu_show_lines", "evu_show_word", "evu_show_say", "evu_stage",
              "wb_rec", "evu_rd", "evu_ao", "evu_after", "sc_run", "sc_no", "sc_after"):
        if len(re.findall(rf"(?m)^{f}\(\) \{{", t)) != 1:
            raise SystemExit(f"PART EVU: {f}() is not defined once")
    for c in CODES:
        if not re.search(rf'(ok|bad|note|stop) "[^"]*{re.escape(c)} ', t) and f"evu_check {c} " not in t:
            raise SystemExit(f"PART EVU: {c} is printed nowhere")
    # every comment line this part writes fits in 120 characters
    long = [l for piece in (block, modes, R_EVU, WB_STATE, LKG1_NEW, LKB1_NEW) for l in piece.split("\n")
            if l.lstrip().startswith(("#", "//")) and len(l) > 120]
    if long:
        raise SystemExit(f"PART EVU: {len(long)} comment line(s) over 120 characters: {[l[:60] for l in long]}")
    # the stale and the contrary, in this part's own places (the header and summary are partH's)
    mine = block + modes + R_EVU + WB_STATE + EVU_G1_CALL + EVU_B1_CALL + EVU_STAGE_CALL
    for s in ("--clear", "$IN_CONTAINER/tools/set_config.php", "QF_FULL_REPAIR_CMD", "QF_FEES_REPAIR_CMD", "UNTIL PART V IS ON",
              "until Part V is on", "AFTER A PASSED --after-only", "must be absent", "MigrationRunner", "CrmApiClient", "§QF.16",
              "surcharge", "UCC", "WB%", "statuses[]=3", "--value 1"):
        if s in mine:
            raise SystemExit(f"PART EVU: this part's text holds {s!r}")
    if re.search(r"notification_dedup WHERE[^\"]*-" + str(LD) + " days", mine):
        raise SystemExit("PART EVU: the claims are read over the ledger's window")
