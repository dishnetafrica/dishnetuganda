# Part FW — Part FW and O15 before and after the copy, for 5.18.109 (root docs/81 §R.6.3 RD12, RD14, RD15; §R.6.5 RD28,
# RD30, RD32, RD34, RD38, RD40, RVC-15, RVS-12). New: 5.18.108's derivation has no counterpart. The work list is
# wip/derive-5.18.109/MAP.md's partFW section as CRITIC.md corrects it (§1 RD28, RD30, RD32, RD34, RD38, RD40, RVC-15,
# RVS-12; §2 C4, C6, C7, C8, C11, C18); where they differ, root docs/81 §R.6.5 is right. Every anchor is S108's own
# text, or text partSA, partEVU or partME writes before this part runs (HANDOFF.md, "For partFW"), each counted before
# use:
#   RD28  QL-G1's raw read of products?limit=500 through the plugin's own client keeps its rows too (fwrows): id, name,
#         archived and isActive as uCRM returned them, never a price, in fw-products.json beside SA's sa-plans.json — no
#         request added. C6: partSA's QO lines (the /tmp list, the QO_ROWS block, qo_run's sarows= argument) keep their
#         code byte for byte; the file takes no argument of its own (QO_PHP puts it in sarows='s folder, which the /tmp
#         check already covers), and a comment line of this part's own sits beside the block and in qo_run.
#   RD12  FW-G1 at stage A (a deploy and --check), on QF-G1's copy through the pin's code, read-only, notes: (a) the
#         three tax texts by class through the RB block's one reader (rb_qw; C11: no second classifier) and whether they
#         are one text, never the amount; (b) the support product Part FW withholds — present, archived, kept off the
#         forms; (c) the standard quotation records carrying a kit, the kit's one-time fee and that product; (d) the
#         hardware list's rows named like it, active as each of its two readers reads them. (e) the "No Auto Reply"
#         attestation (RD40): after GO and before DEPLOY is typed, in a deploy and --redeploy run only, one question in
#         RD40's own words; NOTAGGED or LISTED goes on, anything else is NO-GO with nothing changed; type-ahead drained
#         first; the log reads "attested NOTAGGED at <UTC>" (or LISTED) or "declined"; --check says it will be asked.
#   RD32  no amount is compared here: RD28's rows carry no price, so rb_qw is called without REF. Where partH compares
#         one for the wording step, the price must be read in memory only, never printed, and its source named there.
#   RD14  FW-N1: followup_enabled and followup_auto_send as the workers read them, beside the revived follow-ups.
#   RD15, RD28, RVC-15 FW-CA1 after the copy, through the INSTALLED code on a fresh copy with the installed catalogue
#         copied in (icode_build copies no assets/): the withhold through DishNetTools' mapping, split, the feed, the
#         shop and the tools API on stage A's rows and on planted hardware rows — −1 named as the withheld product,
#         dropped; −2 named as a kit, kept; the fee in hardware with Part QF off and its own fees entry with
#         quote_fees_enabled on in memory; QuoteTaxLine::TEXT and every printer of it rendered in memory
#         (ConnectionQuote's tail, QuotationService, webhook.php's summary, PluginQuotePdf), the new sentence present
#         and neither URA nor UCC; the code defaults Part FW's plain sentence; the strip in both modes; the feed's cache
#         named. --after-only: one note, and RVS-12's re-reading of FW-G1 (b)–(d) for the switch-on (FW_OFFFORMS,
#         FW_BCD_SAY, for partH to print beside it).
#   RD15, RD30, RD34, RD38 O15-CA1 after the copy, in both modes: planted plan ids through split, the feed and the tools
#         API; the key-absent item only where the key reads absent (the withhold-only baseline, R1-10); where set, its
#         ids dropped and a planted one kept, each id named against the two the owner confirmed (ctx["o15_ids"], never
#         typed), the AI check's plan list named, and the ids matched against Part Q's kit plans (SA's match,
#         re-derived: stage A's, or the deploy's state file) through the installed split() — a match is a FAIL naming
#         the id, with O15_CLEAR_CMD printed alone (partDV assigns it in owner_cmds).
#   C4    this part is the one writer of QF_PHP's vault list: the full list, partEVU's ex and wb and this part's fw, fx
#         and ox (each reads the copy's configuration through PluginConfig::read).
#   C19   (the rehearsal, 28 Dec) qf_php feeds QF_PHP on standard input: with this part's fw, fx and ox it is over the
#         kernel's limit on one argument (MAX_ARG_STRLEN), so 5.18.108's php -r could not run it ("Argument list too
#         long", no output) and every reading of a copy stopped stage A (QF-G1's NO-GO). PHP reads the program from
#         standard input and gives it the same $argv as -r; partZ's Z35 refuses any program that size as an argument.
#   C7, C8, C10 fw_stage after partEVU's evu_stage line; fw_after and o15_after after sc_after; the state file's line
#         after partEVU's WB printf. C18: partR's rb109 QF block is not touched (it already says NOTAGGED or LISTED
#         comes before DEPLOY).
# Product names stay out of every text written here (the header's log rule, Z23): the withheld product is "the support
# product Part FW withholds", the fee "the kit's one-time fee", each read in memory from the catalogue, never typed.
import hashlib, json, re, textwrap
from d109lib import git

V_OLD, V_NEW = "5.18.108", "5.18.109"
DESIGN = "docs/81-uganda-price-hi-same-day-leads-5-18-109-design.md"
FW_PHP = "scripts/fw-wording.php"
CODES = ["FW-G1", "FW-N1", "FW-CA1", "O15-CA1"]
MODES = ["fw", "fx", "ox"]
VAULT_LIST = ["notes", "ca4", "ca6", "ca8", "on3", "lon", "cfgkey", "sa", "sx", "na"]   # as S108 and partSA leave it

# ── anchors: S108's text, or partSA's, partEVU's and partME's (HANDOFF.md, "For partFW") ──
QO_SA_END = ('                                    $put((string)$A["sarows"], (string)json_encode($sr, JSON_UNESCAPED_SLASHES | '
             'JSON_UNESCAPED_UNICODE));\n                                    $sr = [];\n                                }\n')
QO_NEXT = "                                $nr = 0; $nw = 0; $nd = 0;\n"
QR_CMT = ("  # run's folder (sarows=), for SA and SA-CA1, and since 5.18.109 for FW-CA1 and O15-CA1 too (root docs/81 §R.6 "
          "RD11)\n")
QR_LINE = '  QO_R="$(docker exec -u "$DB_OWNER" -e DN_VAULT_FILE="$sub/u-vault-none.json"'
SAROWS_ARG = '"sarows=$( [ "$kind" = "a" ] && printf \'%s\' "$CIH_BASE/sa-plans.json" )"'
TMP_LIST = '"appmaxout", "qla", "cat", "qch", "sarows"] as $k) {'
# C19: 5.18.108's qf_php (S108, byte for byte) and 5.18.109's, the program on standard input
QF_CALL_OLD = ('qf_php() { dxo php -d display_errors=stderr -d log_errors=0 -d opcache.enable_cli=0 -r "$QF_PHP" "$@"; }'
               '   # qf_php MODE ARG… — one line\n')
QF_CALL_NEW = ("qf_php() { { printf '<?php\\n%s\\n' \"$QF_PHP\" | docker exec -i -u \"$DB_OWNER\" \"$CONTAINER\" php -d display_errors=stderr "
               "-d log_errors=0 -d opcache.enable_cli=0 -- \"$@\"; } 2>/dev/null; }   # qf_php MODE ARG… — one line, the program on "
               "standard input\n"
               "# 5.18.109 (C19): QF_PHP is over the kernel's limit on one argument, so php -r cannot carry it: execve refuses it\n"
               "# and nothing runs. PHP reads it from standard input instead, with the same $argv as -r gives (MODE ARG…), as the\n"
               "# database's owner, nothing read from the terminal.\n")
VAULT_OLD = ("if (in_array($mode, [" + ", ".join(f"'{m}'" for m in VAULT_LIST) + "], true)) "
             "putenv('DN_VAULT_FILE=' . rtrim((string)($a[1] ?? ''), '/') . '/vault.json');\n")
RBN = "    case 'rbn':    // rbn PDD HOURS"
WB_END = "        $o[] = 'ctlc=' . $cc; $o[] = 'ctll=' . $cl;\n        echo implode(' ', $o);\n        break;\n\n"
ME_HEAD = "# ── 5.18.109: master's own record after the copy"
SA_AFTER_END = "  return 0\n}\n"
EVU_HEAD = "# ── 5.18.109: Parts E, V and U at the deploy and after it "
DEPLOY_IF = 'if [ "$MODE" = "deploy" ]; then\n'
B_HDR = '  hdr "B. The documented deploy (scripts/deploy-hybrid.sh)"\n'
DEPLOY_Q = "  printf '  Type DEPLOY to deploy %s (%s) over live %s, anything else to stop: '"
TOUCHED = "  TOUCHED=1   # from here on a stop says"
GO_OLD = ('    echo "  The deploy itself, when you choose to run it — its own command, alone; it runs stage A again before it '
          'asks you to type DEPLOY:"\n')
GO_NEW = ('    echo "  The deploy itself, when you choose to run it — its own command, alone; it runs stage A again, then asks '
          'the \\"No Auto Reply\\" question (FW-G1 e: type NOTAGGED, or LISTED), then asks you to type DEPLOY:"\n')
QF_PHP_OPEN = "QF_PHP=\"$(cat <<'PHP'\n"
QO_PHP_OPEN = "QO_PHP=\"$(cat <<'PHP'\n"
VAULT_RX = (r"^if \(in_array\(\$mode, \[([^\]]*)\], true\)\) putenv\('DN_VAULT_FILE=' \. rtrim\(\(string\)\(\$a\[1\] \?\? ''\), "
            r"'/'\) \. '/vault\.json'\);$")
# what this part's shell calls, each defined once before it runs (the RB block's tax-text reader among them, C11)
FUNCS = ["kv", "dxo", "qf_php", "qf_copy", "cih_main", "cih_drop", "owner_cmds", "rb_qw", "rb_qw_say", "note", "ok", "bad",
         "stop", "hdr"]
PHP_NEEDS = ["$ro = function (string $db) {", "$has = function (PDO $p, string $t): bool {",
             "$readJson = function (string $f) {"]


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
            raise SystemExit(f"PART FW: the placeholder @{k}@ is not in the text it fills")
        text = text.replace(f"@{k}@", str(v))
    left = re.findall(r"@[A-Z0-9_]+@", text)
    if left:
        raise SystemExit(f"PART FW: placeholders left unfilled: {sorted(set(left))}")
    return text


def _php_lit(s):
    """S as a PHP single-quoted literal (the escapes PHP reads back: a backslash and a quote)."""
    return "'" + s.replace("\\", "\\\\").replace("'", "\\'") + "'"


def _heredoc(t, opener):
    i = t.index(opener)
    return t[i:t.index("\nPHP\n", i)]


def _fn(t, name):
    """NAME's definition in T, from its line to its closing brace, found once."""
    if t.count(f"\n{name}() {{\n") != 1:
        raise SystemExit(f"PART FW: {name}() is not defined once as this part reads it")
    i = t.index(f"\n{name}() {{\n")
    return t[i:t.index("\n}\n", i) + 3]


def _sha12(s):
    return hashlib.sha256(s.encode()).hexdigest()[:12]


# ── QO_PHP: the product rows beside the plan rows (RD28; C6 — partSA's block above it stays byte for byte) ──
QO_BLOCK = (_cmt("5.18.109 (root docs/81 §R.6.5 RD28): and the same client's products — these very rows, no request of "
                 "their own: each row's id, name and archived and isActive flags as uCRM returned them, never a price, in "
                 "a 0600 file beside sarows= (fw-products.json in that folder: no argument of its own, so the /tmp check "
                 "above covers it), stage A only, never printed — for FW-G1 (b), (c) and FW-CA1",
                 " " * 32 + "// ")
            + r'''                                if ($ok2 === "p" && $nm === "plug" && (string)($A["sarows"] ?? "") !== "") {
                                    $fr = [];
                                    foreach ($rows as $row) {
                                        if (!is_array($row)) continue;
                                        $e = ["id" => $row["id"] ?? null, "name" => is_scalar($row["name"] ?? null) ? (string)$row["name"] : ""];
                                        foreach (["archived", "isActive"] as $fk) if (array_key_exists($fk, $row)) $e[$fk] = $row[$fk];
                                        $fr[] = $e;
                                    }
                                    $put(dirname((string)$A["sarows"]) . "/fw-products.json", (string)json_encode($fr, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE));
                                    $fr = [];
                                }
''')
QR_FW = ("  # 5.18.109 (root docs/81 §R.6.5 RD28): and its products?limit=500 rows beside them, fw-products.json (no request,\n"
         "  # no price), for FW-G1 (b), (c) and FW-CA1\n")
VAULT_NEW = ("// 5.18.109 (root docs/81 §R.6): ex and wb (Parts E, V and U), fw, fx and ox (Part FW and O15) read the copy's\n"
             "// configuration too.\n"
             + VAULT_OLD.replace("'na'], true)", "'na', 'ex', 'wb', 'fw', 'fx', 'ox'], true)"))

# ── the PHP modes (QF_PHP, after partEVU's ex and wb, before `case 'rbn':`; C5) ──
FW_DOC = ("fw ROOT DIR CATROOT PRODUCTS PLANS IDS — 5.18.109 (root docs/81 §R.6 RD12 (b)–(d), RD14; §R.6.5 RD28, RD34, "
          "RVS-12): FW-G1 (b)–(d) and FW-N1 on DIR's copy, opened read-only, through ROOT's code — at stage A the pin's "
          "(P3B_PIN's copy) with CATROOT the pin's catalogue from Git, as SA put it beside the copy; in --after-only the "
          "INSTALLED code, CATROOT its own root, the installed catalogue copied in. The catalogue's control (cat=): exactly "
          "@NWH@ withheld product, @NFEE@ fee and @NKIT@ kits with an option and a plan. Given PRODUCTS (QL-G1's raw read "
          "of products?limit=500 through the plugin's own client, kept by qo_run a: id, name and the two flags, never a "
          "price), the rows named like the withheld product (ShopCatalogue::withheldNameKeys) — how many, and archived "
          "exactly true (wh=) — and the kits' and the fee's (each kit's match list, feeNameKeys; kitfound= the kits found, "
          "the control); else IDS, w=…;k=…;f=… as the deploy's stage A recorded them (src=state). Given PLANS (SA's "
          "rows), the plans Part Q's catalogue gives a kit, matched as SA matches them (kitpl=, root docs/81 §R.6.5 RD34). "
          "On the copy: the withheld product's ids among UcrmCatalogue::hiddenIds() of its ucrm_catalogue records "
          "(kept=), direct mode recorded (direct=), the standard quotation records in force and those carrying a kit, the "
          "fee and the withheld product (std=); the hardware list's rows named like the withheld product, active as "
          "includes/api/api_retailer.php reads them (is_active true) and as api/index.php reads them (a missing is_active "
          "counts), and the rows read (kyc=). FW-N1: followup_enabled by cron/followup_run.php's rule (empty()) and "
          "followup_auto_send by FollowUpPolicy::mayAutoSend's (FILTER_VALIDATE_BOOLEAN), over PluginConfig::read — "
          "load()'s values without its side effects (fe=, fa=). Ids for the state file (whp=, kitp=, feep=, kitpl=), "
          "counts and fixed words; never a name or a price.")
FW_BODY = r'''        [$root, $dir, $cat, $prods, $plans, $spec] = [(string)($a[0] ?? ''), rtrim((string)($a[1] ?? ''), '/'), rtrim((string)($a[2] ?? ''), '/'), (string)($a[3] ?? ''), (string)($a[4] ?? ''), (string)($a[5] ?? '')];
        @ini_set('error_log', '/dev/null');   // a plugin class's own error_log() line never reaches the live PHP log
        foreach (['bootstrap_data', 'timezone', 'UtcClock', 'PluginConfig', 'TenantProfile', 'StaffJobsGate', 'ShopCatalogue', 'UcrmCatalogue'] as $l) require_once $root . '/lib/' . $l . '.php';
        $o = ['fw=read'];
        $nk = function ($v): string { return ShopCatalogue::nameKey(is_scalar($v) ? (string)$v : ''); };
        $ls = function (array $x): string { $x = array_values(array_unique(array_map('intval', $x))); sort($x); return $x === [] ? '-' : implode(',', $x); };
        $wk = ShopCatalogue::withheldNameKeys($cat); $fk = ShopCatalogue::feeNameKeys($cat);
        $kk = []; $kpk = []; $nw = 0; $nf = 0;
        foreach (ShopCatalogue::load($cat)['items'] as $it) {
            if ($it['kind'] === 'withheld') $nw++;
            if ($it['kind'] === 'fee') $nf++;
            $pn = trim((string)($it['plan'] ?? ''));
            if ($it['kind'] === 'kit' && in_array((string)($it['option'] ?? ''), ['standard', 'mini'], true) && $pn !== '') {
                $kpk[ShopCatalogue::nameKey($pn)] = true;
                foreach ($it['match'] as $m) $kk[ShopCatalogue::nameKey($m)] = $it['slug'];
            }
        }
        $o[] = 'cat=' . (($nw === @NWH@ && $nf === @NFEE@ && count($kpk) === @NKIT@ && $wk !== [] && $fk !== []) ? 'ok' : 'bad');
        $ids = null;
        $P = $prods === '' ? null : $readJson($prods);
        if (is_array($P)) {
            $ids = ['w' => [], 'k' => [], 'f' => []]; $ar = 0; $kf = [];
            foreach ($P as $r) {
                if (!is_array($r) || (int)($r['id'] ?? 0) <= 0) continue;
                $n = $nk($r['name'] ?? null); $id = (int)$r['id'];
                if (isset($wk[$n])) { $ids['w'][] = $id; if (array_key_exists('archived', $r) && $r['archived'] === true) $ar++; }
                if (isset($fk[$n])) $ids['f'][] = $id;
                if (isset($kk[$n])) { $ids['k'][] = $id; $kf[$kk[$n]] = true; }
            }
            array_push($o, 'src=rows', 'prows=' . count($P), 'kitfound=' . count($kf), 'wh=' . count(array_unique($ids['w'])) . ':' . $ar);
        } elseif (preg_match('/^w=([0-9]+(?:,[0-9]+)*|-);k=([0-9]+(?:,[0-9]+)*|-);f=([0-9]+(?:,[0-9]+)*|-)$/', $spec, $m)) {
            $ids = [];
            foreach (['w' => 1, 'k' => 2, 'f' => 3] as $t => $i) $ids[$t] = $m[$i] === '-' ? [] : array_map('intval', explode(',', $m[$i]));
            $o[] = 'src=state';
        } else $o[] = 'src=none';
        if ($ids !== null) array_push($o, 'whp=' . $ls($ids['w']), 'kitp=' . $ls($ids['k']), 'feep=' . $ls($ids['f']));
        $S = $plans === '' ? null : $readJson($plans);
        if (is_array($S)) {
            $kp = [];
            foreach ($S as $r) if (is_array($r) && (int)($r['id'] ?? 0) > 0 && isset($kpk[$nk($r['name'] ?? null)])) $kp[] = (int)$r['id'];
            $o[] = 'kitpl=' . $ls($kp);
        }
        $p = $ro($dir . '/plugin.sqlite3');
        $recs = []; $uct = $has($p, 'ucrm_catalogue');
        if ($uct) foreach ($p->query('SELECT data FROM [ucrm_catalogue] ORDER BY id ASC')->fetchAll(PDO::FETCH_COLUMN) as $d) { $x = json_decode((string)$d, true); if (is_array($x)) $recs[] = $x; }
        $uc = UcrmCatalogue::fromRecords($recs, true);
        $o[] = 'direct=' . (!$uct ? 'none' : ($uc->direct() ? 'on' : 'off'));
        $st = $uc->standards();
        if ($ids !== null) {
            $w = array_values(array_unique($ids['w']));
            $o[] = 'kept=' . count(array_intersect($w, $uc->hiddenIds())) . '/' . count($w);
            $sk = 0; $sf = 0; $sw = 0;
            foreach ($st as $s) {
                $ps = []; foreach ((array)($s['hw'] ?? []) as $h) if (is_array($h)) $ps[] = (int)($h['p'] ?? 0);
                if (array_intersect($ps, $ids['k']) !== []) $sk++;
                if (array_intersect($ps, $ids['f']) !== []) $sf++;
                if (array_intersect($ps, $w) !== []) $sw++;
            }
            $o[] = 'std=' . count($st) . ':' . $sk . ':' . $sf . ':' . $sw;
        } else $o[] = 'std=' . count($st) . ':?:?:?';
        if (!$has($p, 'kyc_devices')) $o[] = 'kyc=absent';
        else {
            $n = 0; $nr = 0; $a1 = 0; $a2 = 0;
            foreach ($p->query('SELECT data FROM [kyc_devices]')->fetchAll(PDO::FETCH_COLUMN) as $d) {
                $nr++; $x = json_decode((string)$d, true);
                if (!is_array($x) || !isset($wk[$nk($x['title'] ?? ($x['name'] ?? ''))])) continue;
                $n++; if (!empty($x['is_active'])) $a1++; if (!isset($x['is_active']) || !empty($x['is_active'])) $a2++;
            }
            $o[] = 'kyc=' . $n . ':' . $a1 . ':' . $a2 . ':' . $nr;
        }
        try { $c = PluginConfig::read($root, $dir); $o[] = 'fe=' . (empty($c['followup_enabled']) ? 0 : 1); $o[] = 'fa=' . (filter_var($c['followup_auto_send'] ?? false, FILTER_VALIDATE_BOOLEAN) ? 1 : 0); }
        catch (Throwable $x) { $o[] = 'fe=?'; $o[] = 'fa=?'; }
        echo implode(' ', $o);
        break;

'''
FX_DOC = ("fx ROOT DIR PRODUCTS PLANS — 5.18.109 (root docs/81 §R.6 RD15; §R.6.5 RD28, RVC-15): FW-CA1 on DIR's fresh copy "
          "through ROOT's code (the INSTALLED code, ICODE_R's copy, the installed catalogue copied in), over the workers' "
          "view of the copy's settings (PluginConfig::read) with quote_fees_enabled, connection_quote_full_enabled and "
          "ai_plan_exclude_ids set aside in memory: the withhold alone. Names in memory only, every price set in memory "
          "(1; the planted kit row 2, so that the feed can tell it apart). The readers: getProducts' moves reproduced "
          "(DishNetTools::mapServicePlan and ::mapHardwareItem, the plan-mirror drop, the accessory split — getProducts "
          "builds its own client, so it cannot be fed rows), FeeProducts::split, PublicPriceFeed::build with DIR, the "
          "shop's ShopCatalogue::resolve over the feed's two lists, and the tools API (excludePlans after withhold). "
          "plant=: on planted rows alone — -1 named as the withheld product, -2 named as a kit, and the fee at an id above "
          "every id read: -1 out of every reader, -2 kept by every one, the counts following; the fee in hardware with Part "
          "QF's switches off, and with quote_fees_enabled '1' in memory its own fees entry (ok, once, its id), none for "
          "the withheld product, while the tools API keeps it in hardware and keeps its keys. rows= and real=: the same "
          "on stage A's own rows (PRODUCTS and PLANS, no uCRM request after the copy) with -1 and -2 beside them. text=, "
          "def=: QuoteTaxLine::TEXT the sentence of 19 Dec (its sha256 prefix @TEXT_SHA@), KitTaxNote::DEFAULT_NOTE equal "
          "to ConnectionQuote::DEFAULT_TAX_LINE, Part FW's plain sentence (@FWP_SHA@), the code defaults with the three "
          "settings unset, FEE_NOTE not defined. The printers, rendered here (RVC-15): ConnectionQuote::render's tail "
          "(cqt=) and renderFull's on the web (cqf=), PluginQuotePdf's Uganda terms through its own private method "
          "(pdf=), and QuotationService's proforma line and webhook.php's summary line, each the file's one line that "
          "prints it, evaluated through the installed QuoteTaxLine (qs=, whk=): the new sentence present, neither URA nor "
          "UCC. strip=: FollowUpPolicy::threadText on Uganda, both modes, over an outbound row holding QuoteTaxLine::"
          "LEGACY[0], does not escalate; the same row inbound, and the Uganda test off, does (the controls). Fixed words "
          "only.")
FX_BODY = r'''        [$root, $dir, $prods, $plans] = [(string)($a[0] ?? ''), rtrim((string)($a[1] ?? ''), '/'), (string)($a[2] ?? ''), (string)($a[3] ?? '')];
        @ini_set('error_log', '/dev/null');   // a plugin class's own error_log() line never reaches the live PHP log
        foreach (['bootstrap_data', 'timezone', 'UtcClock', 'PluginConfig', 'TenantProfile', 'StaffJobsGate', 'ShopCatalogue', 'FeeProducts', 'PublicPriceFeed', 'DishNetTools', 'currency', 'QuoteTaxLine', 'KitTaxNote', 'ConnectionQuote', 'EmailReplyPolicy', 'FollowUpPolicy', 'PluginQuotePdf'] as $l) require_once $root . '/lib/' . $l . '.php';
        $c = PluginConfig::read($root, $dir);
        unset($c['quote_fees_enabled'], $c['connection_quote_full_enabled'], $c['ai_plan_exclude_ids']);
        $o = ['fx=read', 'ug=' . (FeeProducts::uganda($c, $dir) ? 1 : 0)];
        $nk = function ($v): string { return ShopCatalogue::nameKey(is_scalar($v) ? (string)$v : ''); };
        $wn = ''; $ws = ''; $kn = ''; $ksl = ''; $fn = ''; $fs = ''; $nw = 0; $nf = 0; $nkit = 0;
        foreach (ShopCatalogue::load($root)['items'] as $it) {
            if ($it['kind'] === 'withheld') { $nw++; if ($wn === '') { $wn = $it['name']; $ws = $it['slug']; } }
            if ($it['kind'] === 'fee') { $nf++; if ($fn === '') { $fn = $it['name']; $fs = $it['slug']; } }
            if ($it['kind'] === 'kit' && in_array((string)($it['option'] ?? ''), ['standard', 'mini'], true) && trim((string)($it['plan'] ?? '')) !== '') { $nkit++; if ($kn === '') { $kn = $it['name']; $ksl = $it['slug']; } }
        }
        $wkeys = ShopCatalogue::withheldNameKeys($root);
        $o[] = 'cat=' . (($nw === @NWH@ && $nf === @NFEE@ && $nkit === @NKIT@ && $wkeys !== []) ? 'ok' : 'bad');
        $row = function (int $id, string $name, int $price): array { return ['id' => $id, 'name' => $name, 'price' => $price]; };
        $isWh = function ($x) use ($wkeys, $nk): bool { return is_array($x) && isset($wkeys[$nk($x['name'] ?? null)]); };
        $idsOf = function ($l): array { $k = []; foreach ((array)$l as $x) if (is_array($x)) $k[] = (int)($x['id'] ?? 0); return $k; };
        $gp = function (array $plans, array $items) use ($root): array {
            $out = []; foreach ($plans as $p) { if (isset($p['isActive']) && !$p['isActive']) continue; $out[] = DishNetTools::mapServicePlan($p); }
            $hw = []; foreach ($items as $it) $hw[] = DishNetTools::mapHardwareItem($it);
            $pk = []; foreach ($out as $p) { $k = DishNetTools::catalogueKey((string)($p['name'] ?? '')); if ($k !== '') $pk[$k] = true; }
            $mir = 0; $kept = [];
            foreach ($hw as $h) { $k = DishNetTools::catalogueKey((string)($h['name'] ?? '')); if ($k !== '' && isset($pk[$k])) { $mir++; continue; } $kept[] = $h; }
            $ak = ShopCatalogue::accessoryNameKeys($root); $acc = []; $hw = [];
            foreach ($kept as $h) { $k = ShopCatalogue::nameKey((string)($h['name'] ?? '')); if ($k !== '' && isset($ak[$k])) { $acc[] = $h; continue; } $hw[] = $h; }
            return ['products' => $out, 'count' => count($out), 'hardware' => $hw, 'hardware_count' => count($hw), 'hardware_plan_mirrors' => $mir,
                    'hardware_error' => null, 'accessories' => $acc, 'accessory_count' => count($acc), '_schema_verified' => false, '_note' => ''];
        };
        $run = function (array $plans, array $items, string $tag) use ($gp, $c, $dir, $root, $isWh, $idsOf, $nk, $kn, $ksl, $ws): array {
            $w = [];
            $d = $gp($plans, $items);
            $dx = array_merge($d['hardware'], $d['accessories']); $nwh = count(array_filter($dx, $isWh));
            $s = FeeProducts::split($d, $c, $dir, $root);
            $sx = array_merge((array)($s['hardware'] ?? []), (array)($s['accessories'] ?? []));
            if (array_filter($sx, $isWh) !== []) $w[] = $tag . 'split-wh';
            if (!in_array(-2, $idsOf($s['hardware'] ?? []), true)) $w[] = $tag . 'split-kept';
            if (count($sx) !== count($dx) - $nwh) $w[] = $tag . 'split-count';
            $f = PublicPriceFeed::build($plans, $items, $c, $dir);
            if (array_filter(array_merge((array)($f['hardware'] ?? []), (array)($f['accessories'] ?? []), (array)($f['plans'] ?? [])), $isWh) !== []) $w[] = $tag . 'feed-wh';
            $k2 = false; foreach ((array)($f['hardware'] ?? []) as $x) if (is_array($x) && $nk($x['name'] ?? null) === $nk($kn) && (float)($x['price'] ?? 0) === 2.0) $k2 = true;
            if (!$k2) $w[] = $tag . 'feed-kept';
            $r = ShopCatalogue::resolve(ShopCatalogue::load($root), array_merge((array)($f['hardware'] ?? []), (array)($f['accessories'] ?? [])));
            $sl = []; foreach ((array)($r['items'] ?? []) as $x) $sl[] = (string)($x['slug'] ?? '');
            if (in_array($ws, $sl, true)) $w[] = $tag . 'shop-wh';
            if (!in_array($ksl, $sl, true)) $w[] = $tag . 'shop-kept';
            $t = FeeProducts::excludePlans(FeeProducts::withhold($d, $c, $dir, $root), $c, $dir);
            $tx = array_merge((array)($t['hardware'] ?? []), (array)($t['accessories'] ?? []));
            if (array_keys($t) !== array_keys($d)) $w[] = $tag . 'tools-keys';
            if (array_filter($tx, $isWh) !== [] || !in_array(-2, $idsOf($t['hardware'] ?? []), true) || count($tx) !== count($dx) - $nwh) $w[] = $tag . 'tools-wh';
            if ((int)$t['hardware_count'] !== count((array)$t['hardware']) || (int)$t['accessory_count'] !== count((array)$t['accessories'])) $w[] = $tag . 'tools-count';
            return $w;
        };
        $P = $readJson($prods); $S = $readJson($plans);
        $mx = 0;
        foreach ([$P, $S] as $l) foreach (is_array($l) ? $l : [] as $x) if (is_array($x)) $mx = max($mx, (int)($x['id'] ?? 0));
        $q = $mx + 1;   // the fee's planted row: an id above every id read, never typed
        $w = [];
        try {
            $pi = [$row(-1, $wn, 1), $row(-2, $kn, 2), $row($q, $fn, 3)];
            $w = $run([], $pi, '');
            $dp = $gp([], $pi);
            $s0 = FeeProducts::split($dp, $c, $dir, $root);
            if (!in_array($q, $idsOf($s0['hardware'] ?? []), true) || array_key_exists('fees', $s0)) $w[] = 'fee-off';
            $c1 = ['quote_fees_enabled' => '1'] + $c;
            $s1 = FeeProducts::split($dp, $c1, $dir, $root);
            $fe = []; foreach ((array)($s1['fees'] ?? []) as $e) if (is_array($e)) $fe[(string)($e['slug'] ?? '')] = $e;
            if (count($fe) !== @NFEE@ || ($fe[$fs]['status'] ?? '') !== 'ok' || (int)($fe[$fs]['count'] ?? 0) !== 1 || (int)($fe[$fs]['id'] ?? 0) !== $q
                || isset($fe[$ws]) || in_array($q, $idsOf($s1['hardware'] ?? []), true) || !in_array(-2, $idsOf($s1['hardware'] ?? []), true)) $w[] = 'fee-on';
            $t1 = FeeProducts::excludePlans(FeeProducts::withhold($dp, $c1, $dir, $root), $c1, $dir);
            if (!in_array($q, $idsOf($t1['hardware'] ?? []), true) || in_array(-1, $idsOf($t1['hardware'] ?? []), true) || array_keys($t1) !== array_keys($dp)) $w[] = 'fee-tools';
        } catch (Throwable $x) { $w[] = '?' . get_class($x); }
        $o[] = 'plant=' . ($w === [] ? 'ok' : implode(',', $w));
        if (!is_array($P)) $o[] = 'rows=none';
        else {
            $w = [];
            try {
                $items = []; foreach ($P as $r) if (is_array($r)) $items[] = $row((int)($r['id'] ?? 0), is_scalar($r['name'] ?? null) ? (string)$r['name'] : '', 1);
                $pls = []; foreach (is_array($S) ? $S : [] as $r) if (is_array($r)) { $x = $row((int)($r['id'] ?? 0), is_scalar($r['name'] ?? null) ? (string)$r['name'] : '', 1); if (array_key_exists('isActive', $r)) $x['isActive'] = $r['isActive']; $pls[] = $x; }
                $items[] = $row(-1, $wn, 1); $items[] = $row(-2, $kn, 2);
                $w = $run($pls, $items, 'r:');
            } catch (Throwable $x) { $w[] = '?' . get_class($x); }
            $o[] = 'rows=' . count($P) . ':' . (is_array($S) ? count($S) : '-');
            $o[] = 'real=' . ($w === [] ? 'ok' : implode(',', $w));
        }
        $nb = function (string $s): bool { return preg_match('/\b(?:URA|UCC)\b/i', $s) !== 1; };   // neither office named
        $c0 = $c; unset($c0['connection_quote_tax_line'], $c0['connection_quote_transport'], $c0['connection_quote_closing'], $c0['ai_fact_kit_taxes']);
        $T = QuoteTaxLine::TEXT; $F = ConnectionQuote::DEFAULT_TAX_LINE;
        $o[] = 'text=' . ((substr(hash('sha256', $T), 0, 12) === '@TEXT_SHA@' && $nb($T)) ? 'ok' : 'bad');
        $o[] = 'def=' . ((KitTaxNote::DEFAULT_NOTE === $F && substr(hash('sha256', $F), 0, 12) === '@FWP_SHA@' && $nb($F) && !defined('KitTaxNote::FEE_NOTE')
                          && KitTaxNote::note(['ai_hardware_expert' => '1'] + $c0) === $F && ConnectionQuote::taxLine($c0) === $F) ? 'ok' : 'bad');
        try { $x = ConnectionQuote::render([], $c0); $o[] = 'cqt=' . ((strpos($x, $F) !== false && $nb($x)) ? 'ok' : 'bad'); }
        catch (Throwable $e) { $o[] = 'cqt=?' . get_class($e); }
        $opt = ['layout' => 'full', 'kit' => ['name' => 'k', 'price' => 1.0], 'plan' => ['name' => 'p', 'price' => 1.0], 'install' => ['name' => 'i', 'price' => 1.0],
                'mount' => ['name' => 'm', 'price' => 1.0], 'fees_once' => [], 'fees_month' => [], 'one_time' => 3.0, 'monthly' => 1.0, 'total' => 4.0];
        try { $x = ConnectionQuote::renderFull([$opt], $c0, 'web'); $o[] = 'cqf=' . ((strpos($x, '✅ ' . $T) !== false && $nb($x)) ? 'ok' : 'bad'); }
        catch (Throwable $e) { $o[] = 'cqf=?' . get_class($e); }
        try {
            $m = new ReflectionMethod('PluginQuotePdf', 'buildUgandaTerms'); $m->setAccessible(true);
            $x = (string)$m->invoke(new PluginQuotePdf($dir, $c0), true, false, false);
            $o[] = 'pdf=' . ((strpos($x, htmlspecialchars($T)) !== false && $nb($x)) ? 'ok' : 'bad');
        } catch (Throwable $e) { $o[] = 'pdf=?' . get_class($e); }
        $once = function (string $f, string $s): bool { $t = @file_get_contents($f); return is_string($t) && substr_count($t, $s) === 1 && substr_count($t, 'QuoteTaxLine::TEXT') === 1; };
        $o[] = 'qs=' . (($once($root . '/lib/QuotationService.php', @QS_LINE@) && QuoteTaxLine::applies($c, $dir) && $nb('✅ ' . $T)) ? 'ok' : 'bad');
        $o[] = 'whk=' . (($once($root . '/webhook.php', @WH_LINE@) && $nb('✅ ' . $T)) ? 'ok' : 'bad');
        try {
            $leg = QuoteTaxLine::LEGACY[0]; $w = [];
            $esc = function (string $t): bool { return !empty(EmailReplyPolicy::scanForEscalation($t)['escalate']); };
            $out = [['direction' => 'out', 'role' => 'assistant', 'body' => $leg, 'metadata' => null]];
            $in = [['direction' => 'in', 'role' => 'user', 'body' => $leg, 'metadata' => null]];
            if (!$esc($leg)) $w[] = 'word';
            if ($esc(FollowUpPolicy::threadText($out, false, $c, true))) $w[] = 'out';
            if ($esc(FollowUpPolicy::threadText($out, true, $c, true))) $w[] = 'own';
            if (!$esc(FollowUpPolicy::threadText($in, false, $c, true))) $w[] = 'in';
            if (!$esc(FollowUpPolicy::threadText($out, false, $c, false))) $w[] = 'old';
            $o[] = 'strip=' . ($w === [] ? 'ok' : implode(',', $w));
        } catch (Throwable $e) { $o[] = 'strip=?' . get_class($e); }
        echo implode(' ', $o);
        break;

'''
OX_DOC = ("ox ROOT DIR ROWS KITPL — 5.18.109 (root docs/81 §R.4 R1-9–R1-11; §R.6 RD15; §R.6.5 RD30, RD34): O15-CA1 on "
          "DIR's fresh copy through ROOT's code (the INSTALLED code, the installed catalogue copied in), over the workers' "
          "view of the copy's settings (PluginConfig::read), Part QF's switches set aside in memory. key= absent, set or "
          "unusable, and ids= the plan ids FeeProducts::planExcludeIds reads (ids, never a name). The plan rows, in "
          "memory, are named p<id> and priced 1: ROWS' ids (the deploy run's SA rows) and planted ones above every id "
          "read, never typed — P1 listed, P2 not, P3 archived — beside a hardware row named as the withheld product. "
          "plant=: with the key set to P1 in memory, FeeProducts::split, PublicPriceFeed::build and the tools API "
          "(excludePlans after withhold) leave P1 out and keep P2, P3 stays out of split, the withheld row out of "
          "hardware, the tools API keeps its keys and its count follows; with the key unset in memory the build is the "
          "listed one plus P1 (R1-10's withhold-only baseline). Where the key reads absent: excludePlans changes nothing "
          "(absent=). Where set: each listed id, planted where ROWS lacks it, leaves split, the feed and the tools API and "
          "P2 stays (live=); KITPL — the kit plans' ids, SA's match ('-' none; empty: not known, kit=na) — through split "
          "with the key as read: the ids it leaves out (kit=, '-' none; P2 kept is its control).")
OX_BODY = r'''        [$root, $dir, $rows, $kpl] = [(string)($a[0] ?? ''), rtrim((string)($a[1] ?? ''), '/'), (string)($a[2] ?? ''), (string)($a[3] ?? '')];
        @ini_set('error_log', '/dev/null');   // a plugin class's own error_log() line never reaches the live PHP log
        foreach (['bootstrap_data', 'timezone', 'UtcClock', 'PluginConfig', 'TenantProfile', 'StaffJobsGate', 'ShopCatalogue', 'FeeProducts', 'PublicPriceFeed', 'DishNetTools'] as $l) require_once $root . '/lib/' . $l . '.php';
        $c = PluginConfig::read($root, $dir);
        unset($c['quote_fees_enabled'], $c['connection_quote_full_enabled']);
        $raw = is_scalar($c['ai_plan_exclude_ids'] ?? null) ? trim((string)$c['ai_plan_exclude_ids']) : '';
        $ex = FeeProducts::planExcludeIds($c);
        $o = ['ox=read', 'ug=' . (FeeProducts::uganda($c, $dir) ? 1 : 0), 'key=' . ($raw === '' ? 'absent' : ($ex === [] ? 'unusable' : 'set')), 'ids=' . ($ex === [] ? '-' : implode(',', $ex))];
        $kok = $kpl === '-' || preg_match('/^[1-9][0-9]*(,[1-9][0-9]*)*$/', $kpl) === 1;
        $kp = ($kok && $kpl !== '-') ? array_map('intval', explode(',', $kpl)) : [];
        $J = $readJson($rows);
        $plan = function (int $id, bool $arch = false): array { $x = ['id' => $id, 'name' => 'p' . $id, 'price' => 1]; if ($arch) $x['archived'] = true; return $x; };
        $in = []; foreach (is_array($J) ? $J : [] as $r) if (is_array($r) && (int)($r['id'] ?? 0) > 0) $in[(int)$r['id']] = $plan((int)$r['id']);
        $mx = max(array_merge([0], array_keys($in), $ex, $kp));
        $p1 = $mx + 1; $p2 = $mx + 2; $p3 = $mx + 3;   // planted: listed, unlisted, archived — above every id read, never typed
        $wn = ''; foreach (ShopCatalogue::load($root)['items'] as $it) if ($it['kind'] === 'withheld') { $wn = $it['name']; break; }
        $data = function (array $plans) use ($wn): array {
            $pl = []; foreach ($plans as $p) $pl[] = DishNetTools::mapServicePlan($p);
            $hw = [DishNetTools::mapHardwareItem(['id' => -1, 'name' => $wn, 'price' => 1])];
            return ['products' => $pl, 'count' => count($pl), 'hardware' => $hw, 'hardware_count' => count($hw), 'accessories' => [], 'accessory_count' => 0];
        };
        $kept = function ($d): array { $k = []; foreach ((array)($d['products'] ?? []) as $x) if (is_array($x)) $k[] = (int)($x['id'] ?? 0); sort($k); return $k; };
        $hwk = function ($d): array { $k = []; foreach ((array)($d['hardware'] ?? []) as $x) if (is_array($x)) $k[] = (int)($x['id'] ?? 0); return $k; };
        $feed = function (array $plans, array $cfg) use ($dir): array {
            $k = []; foreach ((array)(PublicPriceFeed::build(array_values($plans), [], $cfg, $dir)['plans'] ?? []) as $x) if (is_array($x) && preg_match('/^p([0-9]+)$/', (string)($x['name'] ?? ''), $m)) $k[] = (int)$m[1];
            sort($k); return $k;
        };
        $tools = function (array $d, array $cfg) use ($dir, $root): array { return FeeProducts::excludePlans(FeeProducts::withhold($d, $cfg, $dir, $root), $cfg, $dir); };
        $w = [];
        try {
            $set = $in + [$p1 => $plan($p1), $p2 => $plan($p2), $p3 => $plan($p3, true)];
            $d = $data(array_values($set));
            $cL = ['ai_plan_exclude_ids' => (string)$p1] + $c; $c0 = $c; unset($c0['ai_plan_exclude_ids']);
            $sL = FeeProducts::split($d, $cL, $dir, $root); $s0 = FeeProducts::split($d, $c0, $dir, $root);
            $kL = $kept($sL); $k0 = $kept($s0);
            if (in_array($p1, $kL, true) || !in_array($p2, $kL, true)) $w[] = 'split';
            if (in_array($p3, $kL, true) || in_array($p3, $k0, true)) $w[] = 'archived';
            if (in_array(-1, $hwk($sL), true) || in_array(-1, $hwk($s0), true)) $w[] = 'withhold';
            $e = $kL; $e[] = $p1; sort($e);
            if ($k0 !== $e) $w[] = 'baseline';
            $fL = $feed($set, $cL);
            if (in_array($p1, $fL, true) || !in_array($p2, $fL, true)) $w[] = 'feed';
            $tL = $tools($d, $cL);
            if (array_keys($tL) !== array_keys($d) || in_array($p1, $kept($tL), true) || !in_array($p2, $kept($tL), true) || (int)$tL['count'] !== count($tL['products'])
                || count($tL['products']) !== count($d['products']) - 1 || in_array(-1, $hwk($tL), true)) $w[] = 'tools';
        } catch (Throwable $x) { $w[] = '?' . get_class($x); }
        $o[] = 'plant=' . ($w === [] ? 'ok' : implode(',', $w));
        if ($raw === '') {
            try { $d = $data(array_values($in + [$p2 => $plan($p2)])); $o[] = 'absent=' . (FeeProducts::excludePlans($d, $c, $dir) === $d ? 'ok' : 'bad'); }
            catch (Throwable $x) { $o[] = 'absent=?' . get_class($x); }
        } elseif ($ex !== []) {
            $w = [];
            try {
                $set = $in; foreach ($ex as $i) $set[$i] = $plan($i); $set[$p2] = $plan($p2);
                $d = $data(array_values($set));
                foreach (['split' => $kept(FeeProducts::split($d, $c, $dir, $root)), 'feed' => $feed($set, $c), 'tools' => $kept($tools($d, $c))] as $n => $k)
                    if (array_intersect($ex, $k) !== [] || !in_array($p2, $k, true)) $w[] = $n;
            } catch (Throwable $x) { $w[] = '?' . get_class($x); }
            $o[] = 'live=' . ($w === [] ? 'ok' : implode(',', $w));
            if (!$kok || $kpl === '') $o[] = 'kit=na';
            else {
                try {
                    $set = []; foreach ($kp as $i) $set[$i] = $plan($i); $set[$p2] = $plan($p2);
                    $k = $kept(FeeProducts::split($data(array_values($set)), $c, $dir, $root));
                    $g = array_values(array_diff($kp, $k)); sort($g);
                    $o[] = 'kit=' . (!in_array($p2, $k, true) ? '?ctl' : ($g === [] ? '-' : implode(',', $g)));
                } catch (Throwable $x) { $o[] = 'kit=?' . get_class($x); }
            }
        }
        echo implode(' ', $o);
        break;

'''

# ── the shell block, after SA-CA1's sa_after and before ME's head (C7, C8); its comments are paragraphs, wrapped ──
BLOCK_HEAD = "# ── 5.18.109: Part FW and O15 before and after the copy (FW-G1, FW-N1, FW-CA1, O15-CA1) "
BLOCK_PARAS = [
    "Part FW and O15 are in force from the copy with no switch, on Uganda: the quotation's tax line and the code defaults "
    "name no tax office, the support product Part FW withholds leaves the assistant, the public price feed, the shop, the "
    "tools API and the hardware import, the follow-up scan strips the plugin's own sentences — about 300 enquiry "
    "follow-ups a month that the old wording closed as escalated become due again (root docs/80 §FW.5.2 N-FW5) — and O15 "
    "leaves out the plans ai_plan_exclude_ids lists, nothing while it is absent (root docs/81 §R.6.2). So at stage A "
    "FW-G1 (a)–(d) and FW-N1 are notes, read-only on QF-G1's copy through the pin's code, counts and fixed words: the "
    "three tax texts by class through the RB block's one reader (rb_qw; no second classifier, and no amount compared — "
    "the product rows carry no price), the support product, the standard quotation records and the hardware list (QL-G1's "
    "own product rows, kept by qo_run a beside SA's plan rows: id, name and the two flags, no request added), and the "
    "revived follow-ups' two switches (root docs/81 §R.6 RD12 (a)–(d), RD14; §R.6.5 RD28).",
    "FW-G1 (e) is the one question: after GO and before DEPLOY is typed, in a deploy and --redeploy run only, the owner "
    "types NOTAGGED (no client in uCRM carries the \"No Auto Reply\" tag) or LISTED (every such client's WhatsApp numbers "
    "are on Part X's list); anything else is NO-GO, nothing changed. Type-ahead is drained first; the answer and its time "
    "go to the log and the state file; --check says it will be asked (root docs/81 §R.6 RD12 (e); §R.6.5 RD40).",
    "After the copy, through the INSTALLED code on fresh copies, the installed catalogue copied in (stage R): FW-CA1 — the "
    "withhold through every reader on stage A's rows and on planted hardware rows, the fee in hardware or its own entry, "
    "every printer of the quotation's tax line rendered in memory, the code defaults, the strip in both modes, the feed's "
    "cache named; --after-only reads FW-G1 (b)–(d) again for the switch-on (RVS-12). O15-CA1 — planted plan ids through "
    "split, the feed and the tools API in both modes; where the key reads absent the withhold-only baseline; where set, "
    "its ids dropped and named against the two the owner confirmed, and matched against Part Q's kit plans: a match is a "
    "FAIL, the key's clearing command printed alone (root docs/81 §R.6 RD15; §R.6.5 RD30, RD34, RD38). Reports; never "
    "stops.",
]
COMMENTS = {
    "C_ST": "fw_st KEY — KEY's last value in the deploy's state file (--after-only), empty where it holds none",
    "C_CAT": "fw_cat SUB — the INSTALLED assets/shop/catalogue.json (the plugin folder's, as the documented deploy left "
             "it) into SUB's code root, which icode_build gives no assets/: FeeProducts::withhold, PublicPriceFeed::build "
             "and the shop read the withheld names from their own root, so without it nothing is withheld on the copy",
    "C_BCD": "fw_bcd LINE [WH] — FW-G1 (b)–(d) from the fw mode's line, as said (WH: stage A's present:archived, where "
             "this run read no product rows): sets FW_BCD_SAY and FW_OFFFORMS — yes where every product uCRM names as the "
             "withheld support product (none counts) is hidden on the uCRM catalogue screen, no standard record carries "
             "it and no hardware-list row named like it reads active by either reader; no where one of those fails; "
             "unread where any was not read. Returns 1 where the line or its catalogue control did not read",
    "C_STAGE": "fw_stage SUB — stage A (a deploy and --check), after SA and WB-N1, on QF-G1's copy (SUB) through the pin's "
               "code: FW-G1 (a) through rb_qw on the live install (read-only), FW-G1 (b)–(d) and FW-N1 on the copy (root "
               "docs/81 §R.6 RD12, RD14; §R.6.5 RD28). Notes; never a refusal. Sets FW_ROWS_F (the product rows' file, "
               "for FW-CA1), FW_B, FW_WHP, FW_KITP, FW_FEEP and FW_KITPL (stage A's ids, for the state file and O15-CA1), "
               "or leaves them empty where not read",
    "C_TAG": "fw_tag — FW-G1 (e), the \"No Auto Reply\" attestation (root docs/81 §R.6 RD12 (e); §R.6.5 RD40): after GO "
             "and before DEPLOY is typed, in a deploy and --redeploy run; type-ahead drained first, one question in "
             "RD40's own words, NOTAGGED or LISTED exactly, read from the terminal (no terminal is no answer); anything "
             "else is NO-GO, nothing changed. The log reads \"attested NOTAGGED at <UTC>\" (or LISTED) or \"declined\"; "
             "FW_TAG goes to the state file. Never computed: the readings of uCRM's tag are not this script's (R1-16)",
    "C_AGAIN": "fw_again INST_ROOT — --after-only: FW-G1 (b)–(d) again, on a fresh copy through the installed code, by the "
               "product ids the deploy's stage A recorded (root docs/81 §R.6.5 RVS-12): sets FW_OFFFORMS and FW_BCD_SAY "
               "for the owner's steps — Part QF's switch-on printed only where FW_OFFFORMS reads yes, the AI check's "
               "QF-CK3 named as the standard records' gate",
    "C_AFTER": "fw_after INST_ROOT — FW-CA1 after the copy (stage R; root docs/81 §R.6 RD15; §R.6.5 RD28, RVC-15), the "
               "deploy run: on a fresh copy through the INSTALLED code (ICODE_R), the installed catalogue copied in, "
               "stage A's own product and plan rows (no uCRM request after the copy) and planted ones. --after-only: one "
               "note, then fw_again. Reports; never stops.",
    "C_O15": "o15_after INST_ROOT — O15-CA1 after the copy (stage R; root docs/81 §R.6 RD15; §R.6.5 RD30, RD34, RD38), "
             "both modes: planted plan ids through the INSTALLED split, feed and tools API; the key as a fresh copy holds "
             "it — absent: the withhold-only baseline; set: its ids dropped and named, each against the two the owner "
             "confirmed (FW_O15_IDS), and matched against Part Q's kit plans (FW_KITPL: this run's stage A, or the "
             "deploy's state file) through the installed split() — a match is a FAIL naming the id, O15_CLEAR_CMD printed "
             "alone (owner_cmds; printed, never run). Reports; never stops.",
}
BLOCK_CODE = r'''FW_ROWS_F=""; FW_WHP=""; FW_KITP=""; FW_FEEP=""; FW_KITPL=""; FW_B=""; FW_OFFFORMS=""; FW_BCD_SAY=""; FW_TAG=""   # 5.18.109: set at stage A (fw_stage), by FW-G1 (e) (fw_tag) and in --after-only (fw_again); FW_TAG, FW_B and the ids to the state file, read back there (fw_st)
FW_O15_IDS="@O15@"   # O15's two plan ids the owner confirmed (O-IDS; root docs/81 §R.6.5 RD38): the derivation's parameter, never typed here
FWG1E_Q='@Q@'   # FW-G1 (e)'s one question, in root docs/81 §R.6.5 RD40's own words
@C_ST@
fw_st() { sed -n "s/^$1=//p" "$STATE" 2>/dev/null | tail -n1; }
@C_CAT@
fw_cat() {
  [ -f "$DEST/assets/shop/catalogue.json" ] || return 1
  docker exec -i -u "$DB_OWNER" "$CONTAINER" sh -c 'mkdir -p "$1/assets/shop" && cat > "$1/assets/shop/catalogue.json"' _ "$1/code" <"$DEST/assets/shop/catalogue.json" >/dev/null 2>&1
}
@C_BCD@
fw_bcd() {
  local o="$1" wh="${2:-}" n="" a="" k="" kh="" kt="" d="" s="" s0="" s1="" s2="" s3="" y="" y0="" y1="" y2="" y3="" bw="" kw="" dw="" cw="" yw=""
  FW_OFFFORMS="unread"; FW_BCD_SAY=""
  case "$o" in "fw=read "*) ;; *) return 1 ;; esac
  [ "$(kv "$o" cat)" = "ok" ] || return 1
  [ -n "$wh" ] || wh="$(kv "$o" wh)"
  n="${wh%%:*}"; a="${wh#*:}"
  case "$n:$a" in
    0:0) bw="no product in uCRM bears the name of the support product Part FW withholds" ;;
    [1-9]*:[0-9]*) bw="$n product(s) in uCRM bear the name of the support product Part FW withholds, $a of them archived exactly true" ;;
    *) bw="whether uCRM holds the support product Part FW withholds was not read" ;;
  esac
  k="$(kv "$o" kept)"; kh="${k%%/*}"; kt="${k#*/}"
  case "$kh/$kt" in
    [0-9]*/[0-9]*) kw="kept off the forms: $kh of $kt hidden on the uCRM catalogue screen" ;;
    *) kw="kept off the forms: not read"; kh=""; kt="" ;;
  esac
  d="$(kv "$o" direct)"
  case "$d" in on) dw="direct mode recorded on" ;; off) dw="direct mode recorded off" ;; none) dw="the uCRM catalogue screen never set" ;; *) dw="direct mode not read" ;; esac
  s="$(kv "$o" std)"; IFS=: read -r s0 s1 s2 s3 <<<"$s"
  case "$s0:$s1:$s2:$s3" in
    [0-9]*:[0-9]*:[0-9]*:[0-9]*) cw="the standard quotation records in force: $s0 — $s1 carrying a kit, $s2 the kit's one-time fee, $s3 the withheld support product" ;;
    *) cw="the standard quotation records in force: ${s0:-not read} (what they carry not read)"; s3="" ;;
  esac
  y="$(kv "$o" kyc)"
  case "$y" in
    absent) yw="the hardware list: no kyc_devices table on the copy"; y2="0" ;;
    [0-9]*:[0-9]*:[0-9]*:[0-9]*) IFS=: read -r y0 y1 y2 y3 <<<"$y"; yw="the hardware list (kyc_devices, $y3 row(s)): $y0 named like the withheld support product — $y1 active as includes/api/api_retailer.php reads them, $y2 as api/index.php reads them (a missing is_active counts)" ;;
    *) yw="the hardware list: not read"; y2="" ;;
  esac
  if [ -n "$kt" ] && [ -n "$s3" ] && [ -n "$y2" ]; then
    if [ "$kh" = "$kt" ] && [ "$s3" = "0" ] && [ "$y2" = "0" ]; then FW_OFFFORMS="yes"; else FW_OFFFORMS="no"; fi
  fi
  FW_BCD_SAY="(b) $bw; $kw ($dw); (c) $cw; (d) $yw"
  return 0
}
@C_STAGE@
fw_stage() {
  local w="" st="" one="" o="" r="" kf="" t=""
  t="about 300 enquiry follow-ups a month that the old wording closed as escalated become due again from the copy, by Part FW's strip (root docs/80 §FW.5.2 N-FW5; root docs/81 §R.6 RD14)"
  w="$(rb_qw)"
  case "$w" in
    "qw=read "*)
      st="$(kv "$w" st)"; one="$( [ "$(kv "$w" one)" = "yes" ] && echo "one text" || echo "not one text" )"
      [ "$(kv "$w" amt)" != "differ" ] || st="mixed"   # two amounts are two texts to scripts/fw-wording.sh
      case "$st" in
        fwamt) note "FW-G1 (a) the three tax texts as the workers read them: $(rb_qw_say "$w"), $one — Part FW's sentence with an amount already; reported, never the amount (root docs/81 §R.6 RD12 (a))" ;;
        o9|interim|fw|legacy|absent) note "FW-G1 (a) the three tax texts as the workers read them: $(rb_qw_say "$w"), $one — the copy changes none of them; after the deploy the owner's scripts/fw-wording.sh writes Part FW's sentence with the kit's one-time fee's amount, read from uCRM when it runs (O-10); reported, never the amount (root docs/81 §R.6 RD12 (a), RD22)" ;;
        *) note "FW-G1 (a) THE THREE TAX TEXTS ARE NOT ONE TEXT scripts/fw-wording.sh KNOWS, AS THE WORKERS READ THEM ($(rb_qw_say "$w"), $one): IT REFUSES SUCH A SET, SO THE OWNER'S WORDING STEP AFTER THE DEPLOY STOPS UNTIL THEY ARE — SEND THE LOG FILE. A note, never a refusal (root docs/81 §R.6 RD12 (a); §R.6.5 RD32)" ;;
      esac ;;
    *) note "FW-G1 (a) THE THREE TAX TEXTS COULD NOT BE READ (${w#qw=}) — NOT ESTABLISHED: scripts/fw-wording.sh --status (read-only) reads them" ;;
  esac
  FW_ROWS_F=""; FW_WHP=""; FW_KITP=""; FW_FEEP=""; FW_KITPL=""; FW_B=""; FW_OFFFORMS="unread"; FW_BCD_SAY=""
  o="$(qf_php fw "$1/code" "$1" "$1/sacat" "$CIH_BASE/fw-products.json" "$( [ -z "${SA_ROWS_F:-}" ] || printf '%s' "$SA_ROWS_F" )" "")"
  case "$o" in "fw=read "*) ;; *) note "FW-G1 (b)–(d) AND FW-N1 COULD NOT BE READ ON QF-G1'S COPY ($(printf '%s' "${o:-no answer}" | tr -c 'A-Za-z0-9_=:.,?-' '_' | cut -c1-80)) — NOT ESTABLISHED: N-FW7 (scripts/fee-wording-readings.sh, read-only) reads the support product, the standard records and the hardware list; $t"; return 0 ;; esac
  if [ "$(kv "$o" cat)" != "ok" ]; then
    note "FW-G1 (b)–(d) NOT ESTABLISHED — THE PIN'S CATALOGUE (assets/shop/catalogue.json, from Git, as SA put it beside the copy) DOES NOT READ AS ONE WITHHELD PRODUCT, ONE FEE AND $SA_KITS KITS: N-FW7 (scripts/fee-wording-readings.sh, read-only) reads them"
  else
    r="$(kv "$o" src)"; kf="$(kv "$o" kitfound)"
    if [ "$r" = "rows" ] && [ "$(kv "$o" prows)" != "0" ] && [ "$kf" = "$SA_KITS" ]; then
      FW_ROWS_F="$CIH_BASE/fw-products.json"; FW_WHP="$(kv "$o" whp)"; FW_KITP="$(kv "$o" kitp)"; FW_FEEP="$(kv "$o" feep)"; FW_B="$(kv "$o" wh)"
      fw_bcd "$o"
      note "FW-G1 $FW_BCD_SAY — on QF-G1's copy and QL-G1's own raw read of products?limit=500 through the plugin's own client (no request of Part FW's own; counts and fixed words, never a name, a price or an id). From the copy, with no switch, the assistant, the public price feed, the shop, the tools API and the hardware import leave that product out; the forms and the standard records are the owner's, in uCRM and on the uCRM catalogue screen (root docs/81 §R.6 RD12 (b)–(d); §R.6.5 RD28)"
      [ "$FW_OFFFORMS" != "no" ] || note "FW-G1 THE SUPPORT PRODUCT PART FW WITHHOLDS IS NOT KEPT OFF THE FORMS (above): PART QF'S SWITCH-ON WAITS FOR IT, AND THE AI CHECK'S QF-CK3 FOR THE STANDARD RECORDS — the owner's steps in uCRM, never this script (root docs/81 §R.6.5 RVS-12)"
    else
      fw_bcd "$o"
      note "FW-G1 (b), (c) NOT ESTABLISHED — QL-G1'S PRODUCT ROWS WERE NOT READ AS REQUIRED ($( [ "$r" = "rows" ] && echo "$(kv "$o" prows) row(s), the kits' products found: ${kf:-?} of $SA_KITS" || echo "no rows kept: no quoting organization in force, or the plugin's own client read nothing" )): N-FW7 (scripts/fee-wording-readings.sh, read-only) reads them; FW-CA1 then judges the withhold on planted rows alone. $FW_BCD_SAY"
    fi
    case "$(kv "$o" kitpl)" in -|[1-9]*) [ -z "${SA_ROWS_F:-}" ] || FW_KITPL="$(kv "$o" kitpl)" ;; esac
  fi
  case "$(kv "$o" fe):$(kv "$o" fa)" in
    0:*) note "FW-N1 followup_enabled reads off as the workers read it (PluginConfig::read, cron/followup_run.php's rule): no enquiry follow-up is drafted or sent while it stays off — $t" ;;
    1:0) note "FW-N1 followup_enabled on and followup_auto_send off as the workers read them: $t, each drafted for approval" ;;
    1:1) note "FW-N1 FOLLOWUP_ENABLED AND FOLLOWUP_AUTO_SEND READ ON AS THE WORKERS READ THEM: $t, AND THEY ARE SENT WITHOUT APPROVAL, paced by followup_daily_cap (QF-N1 above)" ;;
    *) note "FW-N1 followup_enabled and followup_auto_send could not be read on the copy — NOT ESTABLISHED; $t" ;;
  esac
  return 0
}
@C_TAG@
fw_tag() {
  local a="" at="" n=0 x=""
  hdr "B. Before the deploy: the \"No Auto Reply\" tag (FW-G1 (e), $EXPECTED_VERSION — the owner's answer, typed; never a computed PASS)"
  echo "  From the copy Part FW's strip lets about 300 enquiry follow-ups a month become due again (FW-N1 above), and Part"
  echo "  X's list, \"@LIST@\", is the only hold on a client uCRM tags \"No Auto Reply\"."
  while [ "$n" -lt 999 ] && IFS= read -r -s -n 1 -t 0.2 x 2>/dev/null </dev/tty; do n=$((n + 1)); done   # type-ahead drained first: never taken as the answer
  echo "  $FWG1E_Q"
  echo "  If some do, type LISTED — and only once every such client's WhatsApp numbers are on \"@LIST@\"."
  printf '  Type NOTAGGED or LISTED (anything else stops here, with nothing changed): '
  read -r a </dev/tty || a=""; echo
  at="$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  case "$a" in
    NOTAGGED|LISTED) FW_TAG="$a@$at"; ok "FW-G1 (e) attested $a at $at — typed by the owner, never computed: $( [ "$a" = "NOTAGGED" ] && echo "no client in uCRM carries the \"No Auto Reply\" tag" || echo "every client uCRM tags \"No Auto Reply\" has its WhatsApp numbers on \"@LIST@\"" ) (root docs/81 §R.6.5 RD40)" ;;
    *) FW_TAG="declined@$at"; note "FW-G1 (e) declined at $at"; stop "NO-GO (FW-G1 e): the \"No Auto Reply\" question was not answered NOTAGGED or LISTED — in uCRM, find the clients carrying the tag and put every such client's WhatsApp numbers on \"@LIST@\", then run the deploy again (root docs/81 §R.6.5 RD40)" ;;
  esac
}
@C_AGAIN@
fw_again() {
  local inst="$1" sub="" o="" ids=""
  FW_OFFFORMS="unread"; FW_BCD_SAY=""
  ids="w=$(fw_st FW_WHP);k=$(fw_st FW_KITP);f=$(fw_st FW_FEEP)"
  [ -n "$inst" ] || { note "FW-G1 (b)–(d) NOT READ AGAIN: NO COPY OF THE INSTALLED CODE — KEPT OFF THE FORMS IS NOT ESTABLISHED, SO PART QF'S SWITCH-ON IS NOT PRINTED (root docs/81 §R.6.5 RVS-12)"; return 0; }
  sub="$(qf_copy fw "$inst")" || { note "FW-G1 (b)–(d) NOT READ AGAIN: A FRESH COPY OF THE BOOK COULD NOT BE MADE (${sub:-?}) — KEPT OFF THE FORMS IS NOT ESTABLISHED, SO PART QF'S SWITCH-ON IS NOT PRINTED (root docs/81 §R.6.5 RVS-12)"; return 0; }
  if ! fw_cat "$sub"; then cih_drop "$sub"; note "FW-G1 (b)–(d) NOT READ AGAIN: THE INSTALLED CATALOGUE COULD NOT BE PUT BESIDE THE COPY — KEPT OFF THE FORMS IS NOT ESTABLISHED, SO PART QF'S SWITCH-ON IS NOT PRINTED (root docs/81 §R.6.5 RVS-12)"; return 0; fi
  o="$(qf_php fw "$sub/code" "$sub" "$sub/code" "" "" "$ids")"; cih_drop "$sub"
  if fw_bcd "$o" "$(fw_st FW_B)" && [ "$(kv "$o" src)" = "state" ]; then
    note "FW-G1 (b)–(d) again, on a fresh copy through the installed code, by the product ids the deploy's stage A recorded (the support product's count as stage A read it): $FW_BCD_SAY — kept off the forms: $FW_OFFFORMS. Part QF's switch-on is printed only where that reads yes; the AI check's QF-CK3 (scripts/dnb-ai-check.sh, read-only) is the gate for the standard records (root docs/81 §R.6.5 RVS-12)"
  else
    FW_OFFFORMS="unread"
    note "FW-G1 (b)–(d) AGAIN COULD NOT BE READ AS REQUIRED ($( [ "$(kv "$o" src)" = "none" ] && echo "the deploy's state file holds no product ids" || printf '%s' "${o:-no answer}" | tr -c 'A-Za-z0-9_=:.,?-' '_' | cut -c1-80 )) — KEPT OFF THE FORMS IS NOT ESTABLISHED, SO PART QF'S SWITCH-ON IS NOT PRINTED: N-FW7 (scripts/fee-wording-readings.sh, read-only) reads it; the AI check's QF-CK3 (scripts/dnb-ai-check.sh) is the gate for the standard records (root docs/81 §R.6.5 RVS-12)"
  fi
  return 0
}
@C_AFTER@
fw_after() {
  local inst="$1" sub="" o="" w="" x="" t=""
  cih_main || true   # the run's folder, made in this shell before the copies below, which run in $( … ) (DS3-fix1)
  if [ "$MODE" = "after" ]; then
    note "FW-CA1 judges Part FW in the deploy run, on stage A's own product and plan rows and on planted ones — no uCRM request of its own; --after-only keeps no rows and reads none (as SA-CA1). For the switch-on, FW-G1 (b)–(d) are read again:"
    fw_again "$inst"
    return 0
  fi
  [ -n "$inst" ] || { bad "FW-CA1 no copy of the installed code to read with — Part FW is not judged after the copy"; return 0; }
  sub="$(qf_copy fx "$inst")" || { bad "FW-CA1 a fresh copy of the book could not be made — ${sub:-?}; Part FW is not judged after the copy"; return 0; }
  if ! fw_cat "$sub"; then cih_drop "$sub"; bad "FW-CA1 the installed assets/shop/catalogue.json could not be put beside the copy's code — without it nothing is withheld on the copy, so Part FW is not judged"; return 0; fi
  o="$(qf_php fx "$sub/code" "$sub" "${FW_ROWS_F:-}" "${SA_ROWS_F:-}")"; cih_drop "$sub"
  case "$o" in "fx=read "*) ;; *) bad "FW-CA1 the installed Part FW could not be read on a fresh copy ($(printf '%s' "${o:-no answer}" | tr -c 'A-Za-z0-9_=:.,?-' '_' | cut -c1-80))"; return 0 ;; esac
  [ "$(kv "$o" ug)" = "1" ] || { bad "FW-CA1 StaffJobsGate does not read Uganda on the copy through the installed code — Part FW acts only on Uganda, so its readings say nothing"; return 0; }
  [ "$(kv "$o" cat)" = "ok" ] || { bad "FW-CA1 the installed catalogue does not read as one withheld product, one fee and $SA_KITS kits — Part FW is not judged"; return 0; }
  w="$(kv "$o" plant)"
  if [ "$w" = "ok" ]; then ok "FW-CA1 on planted hardware rows, through the INSTALLED code on a fresh copy, Part QF's switches and ai_plan_exclude_ids set aside in memory: DishNetTools' mapping, FeeProducts::split, PublicPriceFeed::build, the shop's ShopCatalogue::resolve and the tools API (excludePlans after withhold) leave out the row named as the withheld support product (-1) and keep the row named as a kit (-2); the kit's one-time fee stays in hardware with Part QF's switches off and becomes its own fees entry (ok, once) with quote_fees_enabled on in memory, never one for the withheld product, while the tools API keeps it in hardware and keeps its keys (root docs/81 §R.6 RD15; §R.6.5 RD28)"
  else bad "FW-CA1 the installed code does not withhold as Part FW must on planted rows ($w) — the withheld support product's row must leave every reader, a kit's row stay, and the fee stay in hardware unless quote_fees_enabled is on (root docs/81 §R.6.5 RD28)"; fi
  x="$(kv "$o" rows)"; t="$(kv "$o" real)"
  if [ "$x" = "none" ]; then note "FW-CA1 STAGE A'S PRODUCT ROWS WERE NOT READ (FW-G1 ABOVE): THE WITHHOLD IS JUDGED ON THE PLANTED ROWS ALONE — N-FW7 (scripts/fee-wording-readings.sh, read-only) reads uCRM's"
  elif [ "$t" = "ok" ]; then ok "FW-CA1 on stage A's own rows ($x product and plan rows — no uCRM request after the copy), names in memory, prices set in memory, the planted rows beside them: every reader above leaves out each row named like the withheld support product and keeps every other, the counts falling by exactly those rows"
  else bad "FW-CA1 on stage A's own rows ($x) the installed code does not withhold as Part FW must: $t"; fi
  w=""; for x in text def cqt cqf pdf qs whk; do [ "$(kv "$o" "$x")" = "ok" ] || w="$w $x=$(kv "$o" "$x")"; done
  if [ -z "$w" ]; then ok "FW-CA1 QuoteTaxLine::TEXT is the sentence of 19 Dec; KitTaxNote::DEFAULT_NOTE and ConnectionQuote::DEFAULT_TAX_LINE are Part FW's plain sentence, and the code defaults with the three settings unset; KitTaxNote::FEE_NOTE retired. Every printer, rendered through the installed code in memory — ConnectionQuote's tail (5.18.107's layout and the full one), PluginQuotePdf's Uganda terms, QuotationService's WhatsApp proforma line and webhook.php's quotation summary line (each its file's one) — carries its new sentence and names neither URA nor UCC (root docs/81 §R.6 RD15; §R.6.5 RVC-15)"
  else bad "FW-CA1 the quotation's tax line, through the installed code, is not Part FW's:$w — each printer must carry the new sentence and name neither URA nor UCC (root docs/81 §R.6.5 RVC-15)"; fi
  w="$(kv "$o" strip)"
  if [ "$w" = "ok" ]; then ok "FW-CA1 the follow-up scan's strip, through the installed FollowUpPolicy::threadText on Uganda: an earlier quotation sentence naming UCC, as our own outbound row, no longer closes a follow-up as escalated, in both modes; the same text from a customer still does, and so does our own row with the Uganda test off (the controls; root docs/80 §FW.3.5)"
  else bad "FW-CA1 the follow-up scan's strip does not hold through the installed code ($w) — our own old sentence must not escalate on Uganda, a customer's must (root docs/80 §FW.3.5)"; fi
  note "FW-CA1 the public price feed: prices.php serves public_prices_cache.json for up to @CACHE@ seconds, and stale while uCRM returns nothing — the website may show the support product up to @CACHEM@ minutes after the copy (root docs/81 §R.6 RD15)"
  return 0
}
@C_O15@
o15_after() {
  local inst="$1" sub="" o="" kp="" key="" ids="" w="" i="" x="" n=""
  cih_main || true   # the run's folder, made in this shell before the copy below, which runs in $( … ) (DS3-fix1)
  [ -n "$inst" ] || { bad "O15-CA1 no copy of the installed code to read with — O15 is not judged after the copy"; return 0; }
  kp="${FW_KITPL:-}"; if [ "$MODE" = "after" ]; then kp="$(fw_st FW_KITPL)"; fi
  case "$kp" in -|[1-9]*) ;; *) kp="" ;; esac
  sub="$(qf_copy ox "$inst")" || { bad "O15-CA1 a fresh copy of the book could not be made — ${sub:-?}; O15 is not judged after the copy"; return 0; }
  if ! fw_cat "$sub"; then cih_drop "$sub"; bad "O15-CA1 the installed assets/shop/catalogue.json could not be put beside the copy's code — the withhold-only baseline cannot be built, so O15 is not judged"; return 0; fi
  o="$(qf_php ox "$sub/code" "$sub" "$( [ "$MODE" = "after" ] || printf '%s' "${SA_ROWS_F:-}" )" "$kp")"; cih_drop "$sub"
  case "$o" in "ox=read "*) ;; *) bad "O15-CA1 the installed FeeProducts could not be read on a fresh copy ($(printf '%s' "${o:-no answer}" | tr -c 'A-Za-z0-9_=:.,?-' '_' | cut -c1-80))"; return 0 ;; esac
  [ "$(kv "$o" ug)" = "1" ] || { bad "O15-CA1 StaffJobsGate does not read Uganda on the copy through the installed code — O15 acts only on Uganda, so its readings say nothing"; return 0; }
  w="$(kv "$o" plant)"
  if [ "$w" = "ok" ]; then ok "O15-CA1 planted plan rows (their ids above every id read, never typed), through the INSTALLED code on a fresh copy: with ai_plan_exclude_ids set in memory to one of them, FeeProducts::split, PublicPriceFeed::build and the tools API leave it out and keep an unlisted one, an archived one stays out of split, the withheld support product out of hardware, and the tools API keeps its keys, its count following; with the key unset in memory the build is the listed one plus that id — the withhold-only baseline (root docs/81 §R.4 R1-9–R1-11; §R.6 RD15)"
  else bad "O15-CA1 the installed code does not treat planted plan rows as O15 must ($w) — a listed id must leave split, the feed and the tools API, and an unlisted one stay (root docs/81 §R.6 RD15)"; fi
  key="$(kv "$o" key)"; ids="$(kv "$o" ids)"
  case "$key" in
    absent)
      if [ "$(kv "$o" absent)" = "ok" ]; then ok "O15-CA1 ai_plan_exclude_ids is absent on a fresh copy: FeeProducts::excludePlans changes nothing, so the assistant's plan list, the public feed and the tools API are Part FW's withhold alone — O15 leaves nothing out until the owner's step sets it (root docs/81 §R.6 RD15; §R.6.5 RD30)"
      else bad "O15-CA1 ai_plan_exclude_ids is absent on a fresh copy, yet the installed excludePlans changes the plan list ($(kv "$o" absent)) (root docs/81 §R.6 RD15)"; fi ;;
    unusable) note "O15-CA1 AI_PLAN_EXCLUDE_IDS IS SET BUT HOLDS NO PLAN ID AS THE INSTALLED FeeProducts READS IT: O15 LEAVES NOTHING OUT. The installed set_config refuses such a value (SC-CA1), so another writer set it — send the log file (root docs/81 §R.2)" ;;
    set)
      x="$(kv "$o" live)"
      if [ "$x" = "ok" ]; then ok "O15-CA1 ai_plan_exclude_ids as a fresh copy holds it: each of its plan ids leaves FeeProducts::split, PublicPriceFeed::build and the tools API, and a planted unlisted id stays (root docs/81 §R.6.5 RD30)"
      else bad "O15-CA1 ai_plan_exclude_ids as a fresh copy holds it is not applied by the installed code ($x) — each listed id must leave split, the feed and the tools API, and an unlisted one stay (root docs/81 §R.6.5 RD30)"; fi
      n=""; for i in $(printf '%s' "$ids" | tr ',' ' '); do case ",$FW_O15_IDS," in *",$i,"*) n="$n, #$i (one of the two the owner confirmed)" ;; *) n="$n, #$i (NOT ONE OF THE TWO THE OWNER CONFIRMED)" ;; esac; done
      note "O15-CA1 the plans ai_plan_exclude_ids leaves out of the assistant's prices: ${n#, } — scripts/dnb-ai-check.sh (read-only, its log in /root/dnb-ai) lists the plans the assistant offers, where none of these may appear (root docs/81 §R.6.5 RD38)"
      x="$(kv "$o" kit)"
      case "$x" in
        -) ok "O15-CA1 none of the listed ids is a plan Part Q's catalogue gives a kit: stage A's kit plans ($( [ "$MODE" = "after" ] && echo "the deploy's state file" || echo "this run's" ) — SA's match on QL-G1's own plan rows), through the installed split() with the key as the copy holds it, are all kept (root docs/81 §R.6.5 RD34)" ;;
        [1-9]*)
          bad "O15-CA1 ai_plan_exclude_ids leaves out the plan(s) #$(printf '%s' "$x" | sed 's/,/, #/g'), which Part Q's catalogue gives a kit: through the installed split() that kit's plan is gone, so Part Q refuses the kit's quotation on every turn (root docs/81 §R.6.5 RD34). The remedy clears the key, its own command, alone; set the ids again afterwards without that plan:"
          if owner_cmds; then
            echo
            echo "      $O15_CLEAR_CMD"
            echo
            note "O15-CA1 it prints the line \"  ai_plan_exclude_ids @CLEARED@\" once it has saved; without that line take nothing as saved"
          else note "O15-CA1 NO COMMAND CAN BE PRINTED: THE OWNER OF plugin.sqlite3 OR THE DATA FOLDER IS NOT KNOWN — send the log file"; fi ;;
        na) note "O15-CA1 PART Q'S KIT PLANS ARE NOT KNOWN TO THIS RUN ($( [ "$MODE" = "after" ] && echo "the deploy's state file holds none" || echo "stage A read no plan rows" )): THE LISTED IDS ARE NOT MATCHED AGAINST THEM — NOT ESTABLISHED; N-QF13 (scripts/part-e-readings.sh, read-only) reads the plans by id (root docs/81 §R.6.5 RD34)" ;;
        *) bad "O15-CA1 the listed ids could not be matched against Part Q's kit plans through the installed split() ($x) (root docs/81 §R.6.5 RD34)" ;;
      esac ;;
    *) bad "O15-CA1 ai_plan_exclude_ids could not be read on a fresh copy (${key:-no answer})" ;;
  esac
  return 0
}
'''

FW_STAGE_CALL = ('  fw_stage "$sub"   # FW-G1 (a)–(d), FW-N1 — 5.18.109 (root docs/81 §R.6 RD12, RD14; §R.6.5 RD28): the three tax '
                 'texts by class, the support product Part FW withholds, the standard records, the hardware list and the '
                 'revived follow-ups\' switches; notes, never a refusal\n')
FW_TAG_CALL = ('  fw_tag   # FW-G1 (e) — 5.18.109 (root docs/81 §R.6 RD12 (e); §R.6.5 RD40): the "No Auto Reply" question, after GO '
               'and before DEPLOY is typed; anything but NOTAGGED or LISTED stops here, nothing changed\n')
FW_STATE = ("  # 5.18.109 (root docs/81 §R.6 RD12; §R.6.5 RD34, RD40, RVS-12): FW-G1 (e)'s answer and time, and FW-G1's ids at\n"
            "  # stage A — the support product's, the kits' and the fee's product ids and the kit plans' ids, never a name or a\n"
            "  # price — read back by --after-only (fw_st) for FW-G1 (b)–(d) again and O15-CA1's kit match\n"
            "  printf 'FW_TAG=%s\\nFW_B=%s\\nFW_WHP=%s\\nFW_KITP=%s\\nFW_FEEP=%s\\nFW_KITPL=%s\\n' \"${FW_TAG:-}\" \"${FW_B:-}\" "
            "\"${FW_WHP:-}\" \"${FW_KITP:-}\" \"${FW_FEEP:-}\" \"${FW_KITPL:-}\" >> \"$STATE\"\n")
R_FW = (_cmt("FW-CA1 — 5.18.109 (root docs/81 §R.6 RD15; §R.6.5 RD28, RVC-15, RVS-12), after the copy: Part FW through the "
             "INSTALLED code on a fresh copy, the installed catalogue copied in — the withhold through every reader on "
             "stage A's rows and on planted ones, the fee in hardware or its own entry, every printer of the quotation's "
             "tax line rendered in memory, the code defaults, the strip in both modes, the feed's cache named; "
             "--after-only: one note, and FW-G1 (b)–(d) read again for the switch-on, the heading saying which (review C2). "
             "Reports; never stops.")
        + 'hdr "R. Part FW, installed (5.18.109, $( [ "$MODE" = "after" ] && echo "FW-CA1 judged in the deploy run; '
          '--after-only: FW-G1 (b)–(d) again on a fresh copy through the installed code" || echo "FW-CA1; read-only — '
          'stage A\'s rows and planted rows through the installed code on a fresh copy, no uCRM request"))"\n'
        + 'fw_after "${ICODE_R:-}"\n'
        + _cmt("O15-CA1 — 5.18.109 (root docs/81 §R.6 RD15; §R.6.5 RD30, RD34, RD38), after the copy, both modes: planted "
               "plan ids through the INSTALLED split, feed and tools API; the key as a fresh copy holds it — absent, the "
               "withhold-only baseline; set, its ids dropped, named and matched against Part Q's kit plans. Reports; never "
               "stops.")
        + 'hdr "R. O15\'s plan list, installed (5.18.109, O15-CA1; read-only — planted plan rows through the installed code '
          'on a fresh copy, no uCRM request)"\n'
        + 'o15_after "${ICODE_R:-}"\n')


def apply(doc, ctx):
    repo, plugin, pin, dev = ctx["repo"], ctx["plugin"], ctx["pin_full"], ctx["dev"]
    if (ctx["v_old"], ctx["v_new"]) != (V_OLD, V_NEW):
        raise SystemExit(f"PART FW: partA hands on {ctx['v_old']} → {ctx['v_new']}, not {V_OLD} → {V_NEW}")

    def show(f):
        return git(repo, "show", f"{pin}:{plugin}/{f}").decode()

    def once(text, s, what, n=1):
        if text.count(s) != n:
            raise SystemExit(f"PART FW: {what} is not as this part reads it ({text.count(s)} found, {n} expected): {s[:110]!r}")

    def one(text, rx, what):
        m = re.findall(rx, text, re.M)
        if len(m) != 1:
            raise SystemExit(f"PART FW: {what}: {len(m)} found, 1 expected")
        return m[0]

    # ══ the hand-overs this part relies on ══
    named = sorted(c for c, p in ctx.get("named_ahead", []) if p == "partFW")
    if named != sorted(CODES):
        raise SystemExit(f"PART FW: partSA named {named} ahead for this part, not {sorted(CODES)}")
    ev = ctx.get("evu") or {}
    if not {"stage_call", "r_last", "state_line", "vault_modes"} <= set(ev) or ev["vault_modes"] != ["ex", "wb"]:
        raise SystemExit("PART FW: partEVU's hand-over (stage_call, r_last, state_line, vault_modes ex and wb) is not there")
    o15 = ctx.get("o15_ids")
    if (not isinstance(o15, list) or len(o15) != 2 or len(set(o15)) != 2
            or any(not isinstance(x, int) or x <= 0 or x in (2, 3) for x in o15)):
        raise SystemExit("PART FW: ctx['o15_ids'] is not two distinct positive integers, neither 2 nor 3 (RD38)")
    O15 = ",".join(str(x) for x in o15)
    nkit = ctx.get("sa_kits")

    # ══ Git assertions first ══
    # ── the design's words this part acts on, read off root docs/81 at the development HEAD ──
    rd = git(dev, "show", f"HEAD:{DESIGN}").decode()
    for s in ("`qo_run a` also keeps QL-G1's product rows (id, name, archived, isActive) from the `products?limit=500` answer "
              "it already reads — no request added",
              "FW-CA1's −1 and −2 controls are hardware rows, run through `DishNetTools`' mapping, `split`, the feed, the shop "
              "and the tools API",
              "where `ai_plan_exclude_ids` is set, O15-CA1 checks its ids dropped and a planted id kept (its key-absent item runs "
              "only where the key is absent)",
              "a match is a FAIL naming the id, with the remedy (`set_config` clearing the key)",
              "`--after-only` names each excluded id and whether it is one of the two confirmed, and points to the AI check's "
              "plan list",
              'Type-ahead is drained before the question; the answer is logged ("attested NOTAGGED at <UTC>" or "declined")',
              'requires the new sentence and neither "URA" nor "UCC" in each',
              "`--after-only` re-reads FW-G1 (b)–(d) and prints their state beside the switch-on; the on pair is printed only "
              "where Support Charges reads kept off the forms, and the AI check's QF-CK3 is named as the gate for the standard "
              "records",
              "about 300 follow-ups a month become due again from the copy (FW's strip)",
              "refused unless two distinct positive integers that are neither 2 nor 3",
              "after GO and before DEPLOY is typed", "`--check` says it will be asked"):
        once(rd, s, "root docs/81 §R.6")
    Q = one(rd, r'The question asks one fact: \*(Type NOTAGGED if no client in uCRM carries the "No Auto Reply" tag\.)\*',
            "RD40's question")
    LIST = one(rd, r"only after every such client's WhatsApp numbers are on \"([^\"]+)\"", "RD40's list")
    if "'" in Q or "%" in Q or not re.fullmatch(r"[A-Za-z ]+", LIST):
        raise SystemExit("PART FW: RD40's question or the list's name cannot be quoted as this part quotes them")

    # ── the pin's catalogue: one withheld product, one fee, the kits SA counts (RD28, RD34; never typed) ──
    cat = json.loads(show("assets/shop/catalogue.json"))
    items = [it for it in cat.get("items", []) if isinstance(it, dict)]
    NWH = sum(1 for it in items if it.get("kind") == "withheld")
    NFEE = sum(1 for it in items if it.get("kind") == "fee")
    kits = [it for it in items if it.get("kind") == "kit" and it.get("option") in ("standard", "mini")
            and isinstance(it.get("plan"), str) and it["plan"].strip()]
    NKIT = len({re.sub(r"\s+", " ", it["plan"].strip()).lower() for it in kits})
    if (NWH, NFEE) != (1, 1) or NKIT != len(kits) or NKIT != nkit:
        raise SystemExit(f"PART FW: the pin's catalogue holds {NWH} withheld, {NFEE} fee and {NKIT} kit item(s) — not one, one "
                         f"and SA's {nkit}")
    names = sorted({v.strip().lower() for it in items for v in [it.get("name")] + list(it.get("match") or [])
                    + ([it.get("plan")] if it.get("kind") == "kit" else []) if isinstance(v, str) and v.strip()})

    # ── the readers FW-CA1 and O15-CA1 run, as text at the pin ──
    for f, ss in (
            ("lib/ShopCatalogue.php", ["    public static function withheldNameKeys(string $pluginRoot): array",
                                       "            if (($it['kind'] ?? '') === 'withheld') continue;",
                                       "    public static function resolve(array $catalogue, array $ucrmProducts): array"]),
            ("lib/FeeProducts.php", ["        $data = self::withhold($data, $config, $dataDir, $root);",
                                     "    public static function withhold(array $data, array $config, ?string $dataDir, string "
                                     "$pluginRoot = ''): array",
                                     "    public static function excludePlans(array $data, array $config, ?string $dataDir): array",
                                     "        if ($price === null || !isset($e['id']) || $e['id'] <= 0) { $e['status'] = "
                                     "'unpriced'; return $e; }"]),
            ("lib/PublicPriceFeed.php", ["            $whFeed = ShopCatalogue::withheldNameKeys(dirname(__DIR__));",
                                         "            $exFeed = array_flip(FeeProducts::planExcludeIds($config));"]),
            ("ai_tools.php", ["            $result['data'] = FeeProducts::excludePlans(FeeProducts::withhold($result['data'], "
                              "$config, $dataDir, __DIR__), $config, $dataDir);"]),
            ("lib/DishNetTools.php", ["                if (isset($p['isActive']) && !$p['isActive']) continue;",
                                      "                    $hardware[] = self::mapHardwareItem($it);",
                                      "                $k = self::catalogueKey((string)($h['name'] ?? ''));",
                                      "            $accessoryKeys = ShopCatalogue::accessoryNameKeys($this->pluginRoot);",
                                      "                $k = ShopCatalogue::nameKey((string)($h['name'] ?? ''));",
                                      "    public static function mapHardwareItem(array $it): array",
                                      "    public static function catalogueKey(string $name): string"]),
            ("lib/ConnectionQuote.php", ["        $tail[] = self::taxLine($config);", "        $tail[] = '✅ ' . QuoteTaxLine::TEXT;",
                                         "        if ($surface === 'web') return $text . \"\\n\\n\" . self::WEB_CLOSING;",
                                         "    public static function renderFull(array $options, array $config, string $surface "
                                         "= 'whatsapp'): string"]),
            ("lib/PluginQuotePdf.php", ["    private function buildUgandaTerms(bool $isStarlink, bool $isFiber, bool $hasTax): "
                                        "string", "    public function __construct(string $dataDir, array $config = [])",
                                        ". ($hasTax ? 'VAT is itemised in the totals.' : htmlspecialchars(QuoteTaxLine::TEXT))"]),
            ("lib/FollowUpPolicy.php", ["    public static function threadText(array $msgs, bool $ownOnly, array $config = [], "
                                        "bool $uganda = false): string",
                                        "        if (!filter_var($config['followup_auto_send'] ?? false, "
                                        "FILTER_VALIDATE_BOOLEAN)) {"]),
            ("cron/followup_run.php", ["if (empty($config['followup_enabled'])) return;"]),
            ("lib/PluginConfig.php", ["     * The same configuration load() returns, without load()'s side effects."]),
            ("lib/UcrmCatalogue.php", ["    public static function fromRecords(array $records, bool $open = true): self",
                                       "    public function hiddenIds(): array", "    public function standards(): array",
                                       "    public function direct(): bool", "    public const FILE  = 'ucrm_catalogue.json';"]),
            ("includes/api/api_retailer.php", ["function($d){return !empty($d['is_active']);}"]),
            ("api/index.php", ["        $active = isset($d['is_active']) ? $d['is_active'] : true;"])):
        t = show(f)
        for s in ss:
            once(t, s, f"the pin's {f}")
    # the two printers this part reads as their file's one line, and that file's one use of the sentence
    qs = "if (QuoteTaxLine::applies($this->config, $this->dataDir)) $lines[] = '✅ ' . QuoteTaxLine::TEXT;"
    wh = ". ($ugPlans !== false ? '✅ ' . QuoteTaxLine::TEXT . \"\\n\" : '')"
    for f, s in (("lib/QuotationService.php", qs), ("webhook.php", wh)):
        t = show(f)
        once(t, s, f"the pin's {f} printer line")
        once(t, "QuoteTaxLine::TEXT", f"the pin's {f}: one use of the sentence")
    # the sentences: QuoteTaxLine::TEXT's prefix (its own comment), Part FW's plain sentence in both classes, and
    # scripts/fw-wording.php's FW_PLAIN; neither names a tax office; FEE_NOTE retired; the strip's control escalates
    qt = show("lib/QuoteTaxLine.php")
    TEXT = one(qt, r"^    public const TEXT = '([^'\\]*)';$", "QuoteTaxLine::TEXT")
    TEXT_SHA = _sha12(TEXT)
    once(qt, f"(38 bytes, sha256 prefix {TEXT_SHA})", "QuoteTaxLine::TEXT's own comment")
    leg0 = one(qt, r"^    public const LEGACY = \[\n        '([^'\\]*)',$", "QuoteTaxLine::LEGACY[0]")
    cq = show("lib/ConnectionQuote.php")
    FWP = one(cq, r"^    public const DEFAULT_TAX_LINE  = '([^'\\]*)';$", "ConnectionQuote::DEFAULT_TAX_LINE")
    kt = show("lib/KitTaxNote.php")
    if one(kt, r"^        '([^'\\]*)';$", "KitTaxNote::DEFAULT_NOTE") != FWP or "const FEE_NOTE" in kt:
        raise SystemExit("PART FW: KitTaxNote::DEFAULT_NOTE is not ConnectionQuote::DEFAULT_TAX_LINE, or FEE_NOTE is defined")
    FWP_SHA = _sha12(FWP)
    fwp = git(dev, "show", f"HEAD:{FW_PHP}").decode()
    once(fwp, f"const FW_PLAIN = '{FWP}';", "scripts/fw-wording.php's FW_PLAIN")
    once(fwp, f"const FW_PLAIN_SHA = '{FWP_SHA}';", "scripts/fw-wording.php's FW_PLAIN_SHA")
    once(fwp, "    $known = function (string $k): bool { return in_array($k, ['fw', 'interim', 'legacy', 'absent'], true) || "
              "preg_match('/^(fw|amount):[1-9][0-9]*$/', $k) === 1; };", "fw-wording.php's known states")
    for k in ("DEFAULT_TRANSPORT", "DEFAULT_CLOSING", "WEB_CLOSING"):
        v = one(cq, r"^    public const " + k + r" +=? *'([^'\\]*)';$", f"ConnectionQuote::{k}")
        if re.search(r"\b(?:URA|UCC)\b", v, re.I):
            raise SystemExit(f"PART FW: ConnectionQuote::{k} names a tax office — the tail could never read clean")
    if re.search(r"\b(?:URA|UCC)\b", TEXT + FWP, re.I) or not re.search(r"\bUCC\b", leg0):
        raise SystemExit("PART FW: a new sentence names a tax office, or LEGACY[0] does not (the strip's control)")
    er = show("lib/EmailReplyPolicy.php")
    i = er.index("const ESCALATION_WORDS")
    if "'ucc'" not in er[i:er.index("];", i)]:
        raise SystemExit("PART FW: 'ucc' is not an escalation word — the strip's control would not escalate")
    pr = show("prices.php")
    once(pr, "$cacheFile = $dataDir . '/public_prices_cache.json';", "prices.php's cache file")
    CACHE = int(one(pr, r"\(time\(\) - \(int\)@filemtime\(\$cacheFile\)\) < (\d+)\) \{$", "prices.php's cache seconds"))
    if CACHE % 60:
        raise SystemExit("PART FW: the feed's cache is not a whole number of minutes")
    sc = show("tools/set_config.php")
    CLEARED = one(sc, r'^if \(\$clear\)          echo "\\n  " \. \$key \. " (cleared — back to the default\.)\\n";$',
                  "set_config's cleared line")
    for l in ("bootstrap_data", "timezone", "UtcClock", "PluginConfig", "TenantProfile", "StaffJobsGate", "ShopCatalogue",
              "UcrmCatalogue", "FeeProducts", "PublicPriceFeed", "DishNetTools", "currency", "QuoteTaxLine", "KitTaxNote",
              "ConnectionQuote", "EmailReplyPolicy", "FollowUpPolicy", "PluginQuotePdf", "QuotationService", "PaymentOptions"):
        git(repo, "cat-file", "-e", f"{pin}:{plugin}/lib/{l}.php")

    # ── the source text this part needs, as the parts before it left it ──
    for f in FUNCS:
        if len(re.findall(rf"(?m)^{f}\(\) *\{{", doc.t)) != 1:
            raise SystemExit(f"PART FW: {f}() is not defined once before this part runs")
    q = _heredoc(doc.t, QF_PHP_OPEN)
    for s in PHP_NEEDS + [VAULT_OLD, WB_END + RBN]:
        once(q, s, "QF_PHP as the parts before this one left it")
    qo = _heredoc(doc.t, QO_PHP_OPEN)
    for s in (QO_SA_END + QO_NEXT, TMP_LIST):
        once(qo, s, "QO_PHP as partSA left it (C6)")
    qo0, qr0 = qo, _fn(doc.t, "qo_run")   # partSA's QO_PHP and qo_run, compared after the edits (C6)
    for s in (QR_CMT + QR_LINE, SAROWS_ARG, DEPLOY_IF + B_HDR + DEPLOY_Q, GO_OLD, TOUCHED,
              ev["stage_call"] + '  cih_drop "$sub"\n', ev["state_line"], ev["r_last"], 'SA_KITS=' + str(nkit) + ';'):
        doc.must(s, 1, why="partFW's anchor, as the parts before it left it")
    for s in ("fw_stage", "fw_tag", "fw_after", "o15_after", "fw-products.json", "FW_OFFFORMS", "O15_CLEAR_CMD", "case 'fw':",
              "case 'fx':", "case 'ox':", "FWG1E_Q"):
        doc.mustnot(s, why="nothing of partFW's is there before it runs")
    me = [l for l in doc.t.split("\n") if l.startswith(ME_HEAD)]
    ew = [len(l) for l in doc.t.split("\n") if l.startswith(EVU_HEAD)]
    if len(me) != 1 or len(ew) != 1:
        raise SystemExit("PART FW: ME's head line (partME's) or partEVU's block head is not there once")
    doc.must(SA_AFTER_END + me[0] + "\n", 1, why="SA-CA1's sa_after ends right before ME's head")

    # ══ edits ══
    head = BLOCK_HEAD + "─" * (ew[0] - len(BLOCK_HEAD))
    code = BLOCK_CODE
    for k, v in COMMENTS.items():
        if code.count(f"@{k}@\n") != 1:
            raise SystemExit(f"PART FW: the comment slot @{k}@ is not in the block once")
        code = code.replace(f"@{k}@\n", _cmt(v))
    block = head + "\n" + "".join(_cmt(p) for p in BLOCK_PARAS) + _fill(code, dict(
        O15=O15, Q=Q, LIST=LIST, CACHE=CACHE, CACHEM=CACHE // 60, CLEARED=CLEARED))
    vk = dict(NWH=NWH, NFEE=NFEE, NKIT=NKIT)
    vs = dict(TEXT_SHA=TEXT_SHA, FWP_SHA=FWP_SHA)
    modes = (_php_mode("fw", _fill(FW_DOC, vk)) + _fill(FW_BODY, vk) + _php_mode("fx", _fill(FX_DOC, vs))
             + _fill(FX_BODY, dict(vk, **vs, QS_LINE=_php_lit(qs), WH_LINE=_php_lit(wh))) + _php_mode("ox", OX_DOC) + OX_BODY)
    doc.sub(QO_SA_END + QO_NEXT, QO_SA_END + QO_BLOCK + QO_NEXT, why="RD28: the product rows beside the plan rows (C6)")
    doc.insert_after(QR_CMT, QR_FW, why="RD28: qo_run's comment line of this part's own (C6)")
    doc.sub(VAULT_OLD, VAULT_NEW, why="C4: the vault list, written whole")
    doc.sub(QF_CALL_OLD, QF_CALL_NEW, why="C19: QF_PHP on standard input, over the one-argument limit")
    doc.insert_before(RBN, modes, why="C5: the fw, fx and ox modes, after partEVU's, before rbn")
    doc.sub(SA_AFTER_END + me[0] + "\n", SA_AFTER_END + block + me[0] + "\n", why="the FW block, after SA-CA1, before ME")
    doc.insert_after(ev["stage_call"], FW_STAGE_CALL, why="C7: fw_stage, after evu_stage")
    doc.sub(DEPLOY_IF + B_HDR, DEPLOY_IF + FW_TAG_CALL + B_HDR, why="RD12 (e), RD40: the attestation, before DEPLOY")
    doc.sub(GO_OLD, GO_NEW, why="RD12 (e), RD40: --check says the question will be asked")
    doc.insert_after(ev["state_line"], FW_STATE, why="C10: FW-G1's answer and ids in the state file")
    doc.insert_after(ev["r_last"], R_FW, why="C8: FW-CA1 and O15-CA1 in stage R, after SC-CA1")

    # ── handed on: the codes, the modes, the state file's keys, the variables partH reads, the display variable partDV
    #    assigns, the anchors after this part ──
    ctx["fw"] = dict(codes=CODES, modes=MODES, vault=VAULT_LIST + ["ex", "wb"] + MODES,
                     state_keys=["FW_TAG", "FW_B", "FW_WHP", "FW_KITP", "FW_FEEP", "FW_KITPL"],
                     for_parth=["FW_OFFFORMS", "FW_BCD_SAY", "FW_TAG"], display_vars=["O15_CLEAR_CMD"],
                     o15_ids_line=f'FW_O15_IDS="{O15}"', tag_call=FW_TAG_CALL, stage_call=FW_STAGE_CALL,
                     r_last='o15_after "${ICODE_R:-}"\n', state_line=FW_STATE.split("\n")[-2] + "\n", go_line=GO_NEW,
                     text_sha=TEXT_SHA, fwp_sha=FWP_SHA)
    ctx.setdefault("defined_by_later_parts", []).append(
        ("O15_CLEAR_CMD", "partFW's o15_after prints $O15_CLEAR_CMD after owner_cmds returns 0; partDV assigns it there"))

    # ══ results ══
    t = doc.t
    q = _heredoc(t, QF_PHP_OPEN)
    qo = _heredoc(t, QO_PHP_OPEN)
    once(q, VAULT_NEW, "the vault list")
    once(t, QF_CALL_NEW, "C19: qf_php, the program on standard input")
    if '-r "$QF_PHP"' in t or t.count('"$QF_PHP"') != 1:
        raise SystemExit("PART FW: QF_PHP is passed as an argument, or reaches docker other than through qf_php (C19)")
    vl = re.findall(VAULT_RX, q, re.M)
    if len(vl) != 1 or [x.strip(" '") for x in vl[0].split(",")] != VAULT_LIST + ["ex", "wb"] + MODES:
        raise SystemExit("PART FW: the vault list is not 5.18.108's with ex, wb, fw, fx and ox (C4)")
    once(q, WB_END + modes + RBN, "QF_PHP: wb, then fw, fx and ox, then rbn")
    for m in ["ex", "wb"] + MODES:
        once(q, f"    case '{m}':", f"the mode {m}")
    once(qo, QO_SA_END + QO_BLOCK + QO_NEXT, "QO_PHP: the product rows after the plan rows")
    once(qo, TMP_LIST, "partSA's /tmp list, byte for byte (C6)")
    if qo.replace(QO_BLOCK, "", 1) != qo0 or _fn(t, "qo_run").replace(QR_FW, "", 1) != qr0:
        raise SystemExit("PART FW: QO_PHP or qo_run holds more than partSA's lines and this part's own (C6)")
    if "price" in QO_BLOCK.replace("never a price", ""):
        raise SystemExit("PART FW: the product rows' block keeps a price (RD28)")
    doc.mustnot(GO_OLD, why="--check says the question will be asked (RD12 (e), RD40)")
    if "NOTAGGED" not in GO_NEW or "LISTED" not in GO_NEW:
        raise SystemExit("PART FW: --check's GO text does not name the answers")
    for s, n in ((QR_CMT + QR_FW + QR_LINE, 1), (SAROWS_ARG, 1), (block + me[0] + "\n", 1),
                 (ev["stage_call"] + FW_STAGE_CALL + '  cih_drop "$sub"\n', 1), (DEPLOY_IF + FW_TAG_CALL + B_HDR + DEPLOY_Q, 1),
                 (GO_NEW, 1), (ev["state_line"] + FW_STATE, 1), (ev["r_last"] + R_FW, 1),
                 ('fw_stage "$sub"', 1), ('  fw_tag   #', 1), ('fw_after "${ICODE_R:-}"', 1), ('o15_after "${ICODE_R:-}"', 1),
                 ('"$CIH_BASE/fw-products.json"', 2), ('"/fw-products.json"', 1), (f'FW_O15_IDS="{O15}"', 1),
                 ('  if ! fw_cat "$sub"; then cih_drop "$sub";', 3),
                 # the attestation: drained, then one question, read from the terminal, exact words, else NO-GO
                 ("  while [ \"$n\" -lt 999 ] && IFS= read -r -s -n 1 -t 0.2 x 2>/dev/null </dev/tty; do n=$((n + 1)); done", 1),
                 ('  read -r a </dev/tty || a=""; echo\n', 1),
                 ("    NOTAGGED|LISTED) FW_TAG=\"$a@$at\"; ok \"FW-G1 (e) attested $a at $at", 1),
                 ('    *) FW_TAG="declined@$at"; note "FW-G1 (e) declined at $at"; stop "NO-GO (FW-G1 e):', 1),
                 (f"FWG1E_Q='{Q}'", 1), ('  echo "  $FWG1E_Q"\n', 1),
                 # the one printed command: after owner_cmds, alone between blank lines, text after
                 ('          if owner_cmds; then\n            echo\n            echo "      $O15_CLEAR_CMD"\n            echo\n', 1),
                 ('$O15_CLEAR_CMD', 1), (f'ai_plan_exclude_ids {CLEARED}', 1),
                 ('          bad "O15-CA1 ai_plan_exclude_ids leaves out the plan(s) #', 1),
                 # the tax texts through the RB block's one reader, no REF; FW-N1 by the workers' rules
                 ('  w="$(rb_qw)"\n', 1),
                 ("    1:1) note \"FW-N1 FOLLOWUP_ENABLED AND FOLLOWUP_AUTO_SEND READ ON", 1),
                 ("$o[] = 'fe=' . (empty($c['followup_enabled']) ? 0 : 1); $o[] = 'fa=' . (filter_var($c['followup_auto_send'] ?? "
                  "false, FILTER_VALIDATE_BOOLEAN) ? 1 : 0);", 1),
                 # FW-CA1's controls and readers; O15-CA1's planted ids, its key-absent item, its kit match
                 ("$pi = [$row(-1, $wn, 1), $row(-2, $kn, 2), $row($q, $fn, 3)];", 1),
                 ("$items[] = $row(-1, $wn, 1); $items[] = $row(-2, $kn, 2);", 1),
                 ("is_scalar($r['name'] ?? null) ? (string)$r['name'] : '', 1);", 2),
                 ("$c1 = ['quote_fees_enabled' => '1'] + $c;", 1),
                 ("$t = FeeProducts::excludePlans(FeeProducts::withhold($d, $c, $dir, $root), $c, $dir);", 1),
                 ("$m = new ReflectionMethod('PluginQuotePdf', 'buildUgandaTerms');", 1),
                 ("if (!$esc(FollowUpPolicy::threadText($in, false, $c, true))) $w[] = 'in';", 1),
                 (f"substr(hash('sha256', $T), 0, 12) === '{TEXT_SHA}'", 1), (f"substr(hash('sha256', $F), 0, 12) === '{FWP_SHA}'", 1),
                 ("$p1 = $mx + 1; $p2 = $mx + 2; $p3 = $mx + 3;", 1), ("        if ($raw === '') {", 1),
                 ("if ($k0 !== $e) $w[] = 'baseline';", 1), ("if (array_keys($tL) !== array_keys($d) || ", 1),
                 ("$o[] = 'kit=' . (!in_array($p2, $k, true) ? '?ctl'", 1),
                 ("<\"$DEST/assets/shop/catalogue.json\"", 1)):
        doc.must(s, n, why="partFW's result")
    # the state file's line: FW-G1's answer and ids, each under its own key, and every key fw_st reads among them (C10)
    sk, sl = ctx["fw"]["state_keys"], ctx["fw"]["state_line"]
    if (re.findall(r"([A-Z_]+)=%s", sl) != sk or re.findall(r'"\$\{([A-Z_]+):-\}"', sl) != sk
            or not set(re.findall(r"fw_st (FW_[A-Z_]+)", t)) <= set(sk)):
        raise SystemExit("PART FW: the state file's line does not write FW-G1's answer and ids, each under its own key (C10)")
    for f in ("fw_st", "fw_cat", "fw_bcd", "fw_stage", "fw_tag", "fw_again", "fw_after", "o15_after"):
        if len(re.findall(rf"(?m)^{f}\(\) \{{", t)) != 1:
            raise SystemExit(f"PART FW: {f}() is not defined once")
    st = t[t.index("\nfw_stage() {\n"):]
    st = st[:st.index("\n}\n")]
    if 'stop "' in st or 'bad "' in st:
        raise SystemExit("PART FW: FW-G1 (a)–(d) or FW-N1 refuses or fails: they are notes (RD12)")
    if t.index(FW_TAG_CALL) > t.index(TOUCHED):
        raise SystemExit("PART FW: the attestation is asked after TOUCHED=1")
    for c in CODES:
        if not re.search(rf'(ok|bad|note|stop) "[^"]*{re.escape(c)}[ ")]', t):
            raise SystemExit(f"PART FW: {c} is printed nowhere")
    # every comment line this part writes fits in 120 characters
    mine = block + modes + QO_BLOCK + QR_FW + VAULT_NEW + R_FW + FW_STATE + FW_STAGE_CALL + FW_TAG_CALL + GO_NEW
    long = [l for l in mine.split("\n") if l.lstrip().startswith(("#", "//")) and len(l) > 120]
    if long:
        raise SystemExit(f"PART FW: {len(long)} comment line(s) over 120 characters: {[l[:60] for l in long]}")
    # nothing private written in (the header's log rule, Z23): no name of the pin's catalogue, no new number of four
    # digits or more, and no amount
    low = mine.lower()
    if any(n in low for n in names):
        raise SystemExit(f"PART FW: {sum(1 for n in names if n in low)} name(s) of the pin's catalogue in this part's text "
                         "(none shown)")
    num = re.compile(r"(?<![0-9A-Za-z_])\d{1,3}(?:,\d{3})+(?![0-9])|(?<![0-9A-Za-z_.])\d{4,}(?![0-9A-Za-z_])")
    if set(num.findall(mine)) - set(num.findall(ctx["src_text"])):
        raise SystemExit("PART FW: a number of four digits or more that 5.18.108's script did not carry (none shown)")
    # the stale and the contrary, in this part's own places (the header and the summary are partH's)
    for s in ("NOTAGGED to confirm that", "--clear", "--key", "set_config.php", "MigrationRunner", "CrmApiClient",
              "saveOverrides", "->save(", "§QF.16", "surcharge", "fwamt:", "PluginConfig::load(", "QF_RESTORE", "REPAIR_CMD",
              "notyet", "p-1", "p-2", "UNTIL PART V IS ON", "of UGX", "QF_INTERIM_SHA", "FW_RE", "FA_RE"):
        if s in mine:
            raise SystemExit(f"PART FW: this part's text holds {s!r}")
    if re.search(r"rb_qw [\"$0-9]", mine):
        raise SystemExit("PART FW: rb_qw is called with a REF: no amount is compared here (RD28's rows carry no price)")
