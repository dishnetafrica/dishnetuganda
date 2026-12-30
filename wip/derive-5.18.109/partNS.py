# Part NS — the switches before the copy, for 5.18.109 (root docs/81 §R.6.3 RD7, RD8, RD10; §R.6.5 RVC-4, RVC-14).
# Carried from wip/derive-5.18.108/partNS.py (root docs/77 §QF.15.3 QD10–QD13, TD8), whose edits are spent: they turned
# 5.18.107's NS text into 5.18.108's. What is reused is its structure and its Git assertions, re-pointed to 3767406 (the
# live 5.18.108) and the pin (wip/derive-5.18.109/MAP.md, partNS; CRITIC.md §1 RVC-14, §2 C1–C3, §4 items 1 and 2):
#   RD7    NS-G1 and NS-B1 stay on Part QF's two switches alone, quote_fees_enabled and connection_quote_full_enabled, in
#          the same four places with the same controls: their code is 5.18.108's byte for byte. Their words change. QD11's
#          claim "no installed file names either key" is false at 3767406, whose set_config manages both as booleans and
#          refuses quote_fees_enabled off while connection_quote_full_enabled reads on (asserted from Git, at 3767406 and
#          at the pin), so the repair is the installed tool's off pair, connection_quote_full_enabled first, named in
#          words: the refusal still prints no command (the off pair's display variables are owner_cmds', partDV's). The
#          git-archive repair for QF goes (partDV, partR). The switch-on the refusal names is RD22's — once the owner's
#          uCRM steps 1–3 are done (root docs/80 §FW.3.10) — never §QF.16's "uCRM surcharge and plans", which RVS-15
#          refuses in printed text. The p/d caveat stays (RVC-4): set_config writes k and s only.
#          QF's reader inventory, re-measured: lib/KitTaxNote.php no longer reads quote_fees_enabled (5.18.109 retires
#          FEE_NOTE), so the pin has 3767406's readers less that one file — both lists read from Git.
#   RD8    (C1: the lk mode is this part's) the lk mode writes the fields partEVU's EVU-G1 and EVU-B1 read: evu= (the
#          three switches existing_customer_enabled, winback_ended_enabled and customer_standing_enabled read on, by key
#          and place letter), evuctl= (their controls, through the same reading, by literal key and place), evuread= (the
#          pin's own readers, notes), evux= (the five reported keys, set per place, by name) and exn= (how many O15 plan
#          ids FeeProducts reads; a count). Every E, V and U text outside the lk mode — evu_check, its calls, the LK-G1
#          and LK-B1 comments — is partEVU's (C2), and RD9's assertions on 3767406's writers are partEVU's alone (C3):
#          this part asserts only what the lk mode's own code calls and what its notes name.
#   RD10   the lk list ($X) gains the eight keys 5.18.109's set_config adds (read from Git: the pin's FLAGS less
#          3767406's), so LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 compare them with no new reader; the copies' keep list
#          ($n1) gains the three switches and ai_plan_exclude_ids, so a copy reads them as the live install does.
#   TD8    carried, its reason re-pointed: the lk mode now loads the pin's ExistingCustomer and CustomerStanding, which
#          the installed 5.18.108 tree lacks (asserted: both added by 5.18.109); the one-tree rule re-pointed to 3767406.
#   RVC-14 "the tool is 994d660's bytes" (lk_stage_a's and lk_on's comments) becomes "the pin's bytes". Measured from
#          Git: tools/sales_followup.php has not been 994d660's since 5.18.107 (771a3c1's and 3767406's are one blob,
#          not 994d660's) and 5.18.109 changes it again; what the two checks rest on — the same bytes at stage A, through
#          the pin's code, and after the copy — still holds.
#   Kept intact for the parts after this one (asserted at the end): the two ns_check call lines and the lines around
#   `# lk_stage_a SUB — …` (partEVU inserts evu_check before that line and its calls after the two), and the keep
#   list's SA lines (partSA). The header, the summary and RB are partH's and partR's.
import re, subprocess
from d109lib import git

V_OLD, V_NEW = "5.18.108", "5.18.109"     # the live release and the pin's, as partA hands them on (asserted below)
NS = ["quote_fees_enabled", "connection_quote_full_enabled"]                                     # judged (RD7)
NS_FOUND = ["quoted_no_prices_enabled", "connection_quote_enabled", "ai_burst_merge_enabled"]    # K, Q, W.1: as found
NS_TEXTS = ["connection_quote_yes_hours", "connection_quote_yes_reply", "connection_quote_yes_reply_unsure"]
# the lk list as 5.18.108 left it (asserted on the source's text: the edit below anchors on it)
X_108 = ["quoted_no_prices_enabled", "connection_quote_enabled", "quoted_reply_text", "quoted_alert_cooldown_hours",
         "connection_quote_transport", "connection_quote_tax_line", "connection_quote_closing", "no_ai_alert_cooldown_hours",
         "quote_fees_enabled", "connection_quote_full_enabled", "connection_quote_yes_hours", "connection_quote_yes_reply",
         "connection_quote_yes_reply_unsure", "ai_fact_kit_taxes", "ai_fact_prices"]
# the eight keys 5.18.109's set_config adds, in its order (RD10) — the reviewed list, asserted equal to Git's (the pin's
# FLAGS less 3767406's), never taken on trust; its booleans are E, V and U's switches (asserted), the rest reported (RD8)
E8 = ["existing_customer_enabled", "existing_customer_scope", "existing_customer_reply_text", "existing_customer_reply_hours",
      "existing_customer_alert_cooldown_hours", "winback_ended_enabled", "customer_standing_enabled", "ai_plan_exclude_ids"]
EVU = ["existing_customer_enabled", "winback_ended_enabled", "customer_standing_enabled"]
EVX = [k for k in E8 if k not in EVU]
KEEP_108 = ["quote_fees_enabled", "connection_quote_full_enabled", "quoted_no_prices_enabled", "connection_quote_enabled"]
KEEP_ADD = EVU + ["ai_plan_exclude_ids"]                                                          # RD10
# the pin's runtime files that name either QF switch or call FeeProducts::on, ::fullOn or ::split (tests and SAFETY.md
# apart): the inventory NS's four places must cover, re-measured on every pin, never assumed. 3767406's is these and
# lib/KitTaxNote.php, which 5.18.109 stops reading the switch in (FEE_NOTE retired; MAP partNS "Must change")
READ_RX = ("'quote_fees_enabled'|'connection_quote_full_enabled'|\"quote_fees_enabled\"|\"connection_quote_full_enabled\""
           "|FeeProducts::(on|fullOn|split)\\(")
READERS = ["cron/followup_run.php", "lib/ConnectionQuote.php", "lib/DishNetAiBrain.php", "lib/FeeProducts.php",
           "lib/PublicPriceFeed.php", "tools/ai_eval.php", "tools/followup_doctor.php", "tools/set_config.php", "web_chat.php",
           "webhook.php", "workers/AiReplyWorker.php"]
READERS_GONE = ["lib/KitTaxNote.php"]
# each entry point's configuration, as it builds it (the lib files take theirs from these): PluginConfig::load or ::read
# (p, d, k), webhook.php's store row first ('+'), web_chat.php's gap-fill from the store row — re-read at the pin
ENTRY_CONFIG = {
    "cron/followup_run.php": ["$config  = PluginConfig::load($pluginRoot, $dataDir);"],
    "tools/followup_doctor.php": ["$config  = PluginConfig::load($root, $dataDir);"],
    "tools/ai_eval.php": ["$config  = PluginConfig::load($root, $dataDir);"],
    "prices.php": ["$config  = PluginConfig::load(__DIR__, $dataDir);"],
    "shop.php": ["$config  = PluginConfig::load(__DIR__, $dataDir);"],
    "run_worker.php": ["$config = PluginConfig::load(__DIR__, $dataDir);"],
    "workers/AiReplyWorker.php": ["return \\PluginConfig::read(dirname(__DIR__), $this->dataDir);"],
    "webhook.php": ["    $config = $store->load('kyc_config.json') ?? [];",
                    "$config = (array)$config + PluginConfig::load(__DIR__, $dataDir);",
                    "if (FeeProducts::on((array)$config, (string)$dataDir)) {"],
    "web_chat.php": ["$config = PluginConfig::load(__DIR__, $dataDir);", "    $stored = $store->load('kyc_config.json');",
                     "            if (!array_key_exists($k, $config) || $config[$k] === '' || $config[$k] === null) {"],
}
# what the lk mode's E, V and U code calls at the pin, and the composition its wbrow note names (RD8): each once. Each
# reader reads its switch by FILTER_VALIDATE_BOOLEAN, so every value the off rule reads off reads off there too
TRUTHY = ("    private static function truthy($v): bool\n    {\n"
          "        return filter_var(is_scalar($v) ? (string)$v : '', FILTER_VALIDATE_BOOLEAN);\n    }\n")
EVU_CALLS = {
    "lib/ExistingCustomer.php": [
        "final class ExistingCustomer\n",
        "    public static function on(array $config, ?string $dataDir): bool\n    {\n"
        "        if (!self::truthy($config['existing_customer_enabled'] ?? null)) return false;\n", TRUTHY],
    "lib/CustomerStanding.php": [
        "final class CustomerStanding\n",
        "    public static function on(array $config, ?string $dataDir): bool\n    {\n"
        "        if (!filter_var(is_scalar($config['customer_standing_enabled'] ?? null) ? (string)$config['customer_standing_enabled']"
        " : '', FILTER_VALIDATE_BOOLEAN)) {\n"],
    "lib/WinBack.php": ["        if (!self::truthy($this->config['winback_ended_enabled'] ?? null)) {\n", TRUTHY],
    "cron/customer_reminders.php": [
        "$config  = (array)($store->load('kyc_config.json') ?? []) + PluginConfig::load(dirname(__DIR__), $dataDir);\n",
        "(new WinBack($crm, $notify, $store, 'log_msg_customer_reminders', $config, $dataDir))->run($today);"],
    "lib/FeeProducts.php": ["    public static function planExcludeIds(array $config): array\n"],
}
# the installed set_config's QF rules (RD7), at 3767406 and at the pin: its one write, and its two order refusals
SAVE = "list($ok, $err) = PluginConfig::saveOverrides($dataDir, [$key => $new]);"
ORDER_OFF = ("    if ($key === 'quote_fees_enabled' && ($clear || !$qfOn($new)) && $qfOn($qfCur['connection_quote_full_enabled'] ?? null)) {\n"
             "        echo \"\\n  Not yet: connection_quote_full_enabled is on. Switch it off first, then this. Nothing was saved.\\n\\n\";\n")
ORDER_ON = ("    if ($key === 'connection_quote_full_enabled' && !$clear && $qfOn($new) && !$qfOn($qfCur['quote_fees_enabled'] ?? null)) {\n"
            "        echo \"\\n  Not yet: quote_fees_enabled is off. Switch quote_fees_enabled on first, then this. Nothing was saved.\\n\\n\";\n")

LK_PHP_EVU = r"""        // 5.18.109 (root docs/81 §R.6 RD8): Parts E, V and U's three switches — existing_customer_enabled,
        // winback_ended_enabled and customer_standing_enabled — by the same rule in the same four places: p, d and k,
        // as PluginConfig::load and ::read build E's and U's configuration (the worker, the switch tool's show), and
        // the store row s, which cron/customer_reminders.php reads first for V (its '+' lets the row win); the vault
        // holds none of the three. Each reader reads on only by FILTER_VALIDATE_BOOLEAN, so whatever this reads off,
        // every reader reads off. evu= the places reading on, by key and place letter, never a value (EVU-G1 and EVU-B1
        // judge it); evuctl= the rule's controls, through the same reading as evu=: an in-memory '1' for each switch in
        // each place must read on there — keys and places named here, not taken from the lists the reading uses, so a
        // switch or a place left out of the reading fails them — and off values in every place must read off; evuread=
        // the pin's own readers, notes: ExistingCustomer::on (ec) and CustomerStanding::on (cs) over
        // PluginConfig::read, and winback_ended_enabled by FILTER_VALIDATE_BOOLEAN over the store row first, as
        // cron/customer_reminders.php builds its configuration with ::read in place of ::load, which writes the vault
        // (wbrow); evux= the five reported keys — Part E's four settings and ai_plan_exclude_ids — set per place, by
        // key name, never judged; exn= how many plan ids FeeProducts::planExcludeIds reads over PluginConfig::read
        // (O15; a count, never an id)
        $EVU = ['existing_customer_enabled', 'winback_ended_enabled', 'customer_standing_enabled'];
        $evuOn = function (array $docs) use ($nsOn, $EVU, $NSP): array { return $nsOn($EVU, $docs, $NSP); };
        $evu = $evuOn($doc);
        $evuctl = 'ok';
        foreach (['existing_customer_enabled', 'winback_ended_enabled', 'customer_standing_enabled'] as $k)
            foreach (['p', 'd', 'k', 's'] as $c) if ($evuOn([$c => [$k => '1']]) !== [$k . ':' . $c]) $evuctl = 'bad';
        $evOff = ['p' => ['existing_customer_enabled' => '0', 'winback_ended_enabled' => false, 'customer_standing_enabled' => 'off'],
                  'd' => ['existing_customer_enabled' => 'no', 'winback_ended_enabled' => null, 'customer_standing_enabled' => ''],
                  'k' => ['existing_customer_enabled' => 'false', 'winback_ended_enabled' => 0, 'customer_standing_enabled' => '0'],
                  's' => ['existing_customer_enabled' => '', 'winback_ended_enabled' => 'off', 'customer_standing_enabled' => false]];
        if ($evuOn($evOff) !== []) $evuctl = 'bad';
        $evr = [];
        foreach ([['ec', 'ExistingCustomer'], ['cs', 'CustomerStanding']] as [$t, $c]) {
            try {
                require_once $root . '/lib/' . $c . '.php';
                $evr[] = $t . ':' . ($c::on($cfg, $pdd) ? 1 : 0);
            } catch (Throwable $x) { $evr[] = $t . ':?' . get_class($x); }
        }
        $wbc = (array)$doc['s'] + $cfg; $wbv = $wbc['winback_ended_enabled'] ?? null;
        $evr[] = 'wbrow:' . (filter_var(is_scalar($wbv) ? (string)$wbv : '', FILTER_VALIDATE_BOOLEAN) ? 1 : 0);
        $evx = [];
        foreach (['existing_customer_scope', 'existing_customer_reply_text', 'existing_customer_reply_hours',
                  'existing_customer_alert_cooldown_hours', 'ai_plan_exclude_ids'] as $k) {
            $pl = []; foreach (['k', 's', 'p', 'd'] as $c) if (array_key_exists($k, $doc[$c])) $pl[] = $c;
            if ($pl !== []) $evx[] = $k . ':' . implode('+', $pl);
        }
        try { $exn = (string)count(FeeProducts::planExcludeIds($cfg)); } catch (Throwable $x) { $exn = '?' . get_class($x); }
"""
ECHO_EVU = ("             ' evu=', $evu === [] ? '-' : implode(',', $evu), ' evuctl=', $evuctl, ' evuread=', implode(',', $evr),\n"
            "             ' evux=', $evx === [] ? '-' : implode(',', $evx), ' exn=', $exn,\n")
ECHO_MAP = "             ' map=', $map === [] ? '-' : implode(',', $map);\n"
ECHO_HEAD = "        echo 'keys=', count($L['all']), ' settings=', count($L['settings']), ' file=', $n['k'], ' store=', $n['s'],\n"
NS_LK_HEAD = "        // 5.18.108 (root docs/77 §QF.15.3 QD10): NS-G1 and NS-B1 — Part QF's two switches, quote_fees_enabled and\n"


def _grep(repo, *args):
    return subprocess.run(["git", "-C", repo, "grep", *args], capture_output=True)


def _flags(text, what):
    """set_config's $FLAGS, in order, as (key, kind): every entry is one line `    '<key>' => ['<kind>',`."""
    if text.count("$FLAGS = [") != 1:
        raise SystemExit(f"PART NS: {what}'s set_config does not hold one $FLAGS list")
    i = text.index("$FLAGS = [")
    j = text.index("\n];", i)
    fl = re.findall(r"\n    '([a-z0-9_]+)' => \['([a-z]+)',", text[i:j])
    if len({k for k, _ in fl}) != len(fl):
        raise SystemExit(f"PART NS: {what}'s set_config declares a key twice")
    return fl


def apply(doc, ctx):
    repo, plugin, pin, base, base_src = ctx["repo"], ctx["plugin"], ctx["pin_full"], ctx["base_full"], ctx["base_src"]
    if (ctx["v_old"], ctx["v_new"]) != (V_OLD, V_NEW):
        raise SystemExit(f"PART NS: partA hands on {ctx['v_old']} → {ctx['v_new']}, not {V_OLD} → {V_NEW}")
    b7 = base[:7]

    def show(c, f):
        return git(repo, "show", f"{c}:{plugin}/{f}").decode()

    def blob(c, f):
        return git(repo, "rev-parse", f"{c}:{plugin}/{f}").decode().strip()

    def same(f):
        return blob(base, f) == blob(pin, f)

    def exists(c, f):
        return subprocess.run(["git", "-C", repo, "cat-file", "-e", f"{c}:{plugin}/{f}"], capture_output=True).returncode == 0

    # ── RD7: QF's two switches — the installed set_config manages both, at 3767406 and at the pin, and refuses the
    #    wrong order each way; it writes through PluginConfig::saveOverrides, which writes k and mirrors s, never p or d ──
    sc, bsc = show(pin, "tools/set_config.php"), show(base, "tools/set_config.php")
    fl_p, fl_b = _flags(sc, "the pin"), _flags(bsc, b7)
    for what, fl, t in (("the pin", fl_p, sc), (b7, fl_b, bsc)):
        keys = [k for k, _ in fl]
        for k in NS:
            if (k, "bool") not in fl:
                raise SystemExit(f"PART NS: {what}'s set_config does not manage {k} as a bool (RD7)")
        if keys.index(NS[0]) > keys.index(NS[1]):
            raise SystemExit(f"PART NS: {what}'s set_config declares connection_quote_full_enabled before quote_fees_enabled")
        for s, why in ((SAVE, "does not write through PluginConfig::saveOverrides once"),
                       (ORDER_OFF, "does not refuse quote_fees_enabled off while connection_quote_full_enabled is on, once"),
                       (ORDER_ON, "does not refuse connection_quote_full_enabled on while quote_fees_enabled is off, once")):
            if t.count(s) != 1:
                raise SystemExit(f"PART NS: {what}'s set_config {why} — NS's remedy text would not hold (RD7)")
    for k in NS_TEXTS + ["ai_fact_kit_taxes", "ai_fact_prices"]:
        if sc.count(f"\n    '{k}' => [") != 1:
            raise SystemExit(f"PART NS: the pin's set_config does not manage {k}, once")
    pcb = show(base, "lib/PluginConfig.php")
    i, j = pcb.find("    public static function saveOverrides("), pcb.find("    private static function mirrorToStore(")
    body = pcb[i:j] if 0 <= i < j else ""
    if body.count("$path     = $dataDir . '/kyc_config.json';") != 1 \
            or body.count("self::mirrorToStore($dataDir, $existing, $cleared);") != 1:
        raise SystemExit(f"PART NS: {b7}'s PluginConfig::saveOverrides does not write kyc_config.json and mirror the store row "
                         "— the p/d caveat (the repair writes k and s only) would not hold")
    # the readers the lk mode calls for QF, K, Q and W.1 (carried, re-read at the pin)
    fp = show(pin, "lib/FeeProducts.php")
    for fn, k in (("on", "quote_fees_enabled"), ("fullOn", "connection_quote_full_enabled")):
        if fp.count(f"public static function {fn}(array $config, ?string $dataDir): bool") != 1 \
                or fp.count(f"if (!self::truthy($config['{k}'] ?? null)) return false;") != 1:
            raise SystemExit(f"PART NS: the pin's FeeProducts::{fn} is not the reader the lk mode calls")
    if fp.count("return filter_var(is_scalar($v) ? (string)$v : '', FILTER_VALIDATE_BOOLEAN);") != 1:
        raise SystemExit("PART NS: FeeProducts::truthy is not FILTER_VALIDATE_BOOLEAN — NS's off values might read on there")
    for c, rx in (("QuoteInPlay", r"public static function on\(array \$config, \?string \$dataDir\): bool"),
                  ("ConnectionQuote", r"public static function on\(array \$config, \?string \$dataDir\): bool"),
                  ("BurstMerge", r"public static function on\(array \$config\): bool")):
        if not re.search(rx, show(pin, f"lib/{c}.php")):
            raise SystemExit(f"PART NS: the pin's {c}::on is not the signature the lk mode calls")
    # the four places: PluginConfig::files reads p, d, k in that order; the vault holds no switch and none of the eight
    pc = show(pin, "lib/PluginConfig.php")
    if pc.count("        foreach ([$pluginRoot . '/data/config.json', $dataDir . '/config.json',\n"
                "                  $dataDir . '/kyc_config.json'] as $path) {\n") != 1:
        raise SystemExit("PART NS: PluginConfig::files does not read p, d, k in that order")
    cv = show(pin, "lib/ConfigVault.php")
    vk = cv[cv.index("const VAULT_KEYS = ["):]
    vk = vk[:vk.index("];")]
    for k in NS + NS_FOUND + E8:
        if f"'{k}'" in vk:
            raise SystemExit(f"PART NS: {k} is a vault key — the vault would be a fifth place")

    # QF's reader inventory, re-measured at both commits: the pin's is 3767406's less lib/KitTaxNote.php
    def readers(c):
        r = _grep(repo, "-l", "-E", READ_RX, c, "--", plugin, f":!{plugin}/tests", f":!{plugin}/SAFETY.md")
        if r.returncode != 0:
            raise SystemExit(f"PART NS: the reader grep found nothing at {c[:7]}")
        return sorted(ln.split(":", 1)[1][len(plugin) + 1:] for ln in r.stdout.decode().split("\n") if ln)
    got, got_b = readers(pin), readers(base)
    if got != sorted(READERS):
        raise SystemExit(f"PART NS: the pin's readers of the two switches are {got}, not the reviewed {sorted(READERS)} — "
                         "a new reader must be shown to read p, d, k or s before NS-G1 can stand for it")
    if got_b != sorted(READERS + READERS_GONE) or any(f not in ctx["changed"] for f in READERS_GONE):
        raise SystemExit(f"PART NS: {b7}'s readers are {got_b}: the pin's are not {b7}'s less {READERS_GONE}, a file 5.18.109 changes")
    for f, needles in ENTRY_CONFIG.items():
        t = show(pin, f)
        for s in needles:
            if t.count(s) != 1:
                raise SystemExit(f"PART NS: {f} does not build its configuration as NS's four places assume: {s!r}")

    # ── RD8: what the lk mode's E, V and U code calls, and the composition its wbrow note names, each once at the pin;
    #    each reader names its switch in that one line alone ──
    for f, needles in EVU_CALLS.items():
        t = show(pin, f)
        for s in needles:
            if t.count(s) != 1:
                raise SystemExit(f"PART NS: the pin's {f} is not as the lk mode's E, V and U reading calls it: {s[:100]!r}")
    for f, k, n in (("lib/ExistingCustomer.php", EVU[0], 1), ("lib/WinBack.php", EVU[1], 1), ("lib/CustomerStanding.php", EVU[2], 2)):
        if show(pin, f).count(f"'{k}'") != n:
            raise SystemExit(f"PART NS: the pin's {f} reads {k} elsewhere than in the one line asserted")
    for f in ("lib/ExistingCustomer.php", "lib/CustomerStanding.php"):
        if f not in ctx["added"] or exists(base, f):
            raise SystemExit(f"PART NS: {f} is not a file 5.18.109 adds — TD8's reason (the installed tree lacks it) would not hold")
    for f in ("lib/FeeProducts.php", "lib/ShopCatalogue.php"):
        if f not in ctx["changed"]:
            raise SystemExit(f"PART NS: {f} is not a file 5.18.109 changes — the LK block's comment would not hold")

    # ── RD10: the eight keys, read from Git — the pin's set_config's FLAGS less 3767406's, in order; the three booleans
    #    are E, V and U's switches; none is a ladder key, a vault key or a secret; each is named by a runtime file ──
    added_keys = [k for k, _ in fl_p if k not in dict(fl_b)]
    dropped = [k for k, _ in fl_b if k not in dict(fl_p)]
    if added_keys != E8 or dropped:
        raise SystemExit(f"PART NS: the pin's set_config adds {added_keys} over {b7}'s and drops {dropped}, not the reviewed {E8}")
    if [k for k, t in fl_p if k in E8 and t == "bool"] != EVU:
        raise SystemExit(f"PART NS: the booleans among the eight are not {EVU}")
    if not same("lib/SalesFollowupLadder.php") or not same("lib/BurstMerge.php"):
        raise SystemExit(f"PART NS: lib/SalesFollowupLadder.php or lib/BurstMerge.php differs between {b7} and the pin")
    lad = show(pin, "lib/SalesFollowupLadder.php")
    for k in ("ai_burst_merge_enabled", "ai_burst_merge_window_minutes"):
        if f"'{k}'" not in lad:
            raise SystemExit(f"PART NS: {k} is not a ladder setting — W.1's switch and window would leave the lk list")
    for k in X_108 + E8:
        if f"'{k}'" in lad:
            raise SystemExit(f"PART NS: {k} is a ladder key — the lk list would count it twice")
    for k in X_108 + E8 + NS_FOUND:
        r = _grep(repo, "-l", "-F", f"'{k}'", pin, "--", f"{plugin}/lib", f"{plugin}/workers", f"{plugin}/cron", f"{plugin}/tools")
        if r.returncode != 0 or not r.stdout.strip():
            raise SystemExit(f"PART NS: no runtime file of the pin names {k}")
    sk = pc[pc.index("const SECRET_KEYS = ["):]
    sk = sk[:sk.index("];")]
    extra = "    foreach (['admin_token', 'crm_auth_token', 'webhook_secret_file', 'smtp_pass', 'smtp_password'] as $k) $s[] = $k;\n"
    if doc.count(extra) != 1:
        raise SystemExit("PART NS: the source's $secret list (the copies' keep list drops what it names) is not 5.18.108's")
    for k in KEEP_ADD:
        if f"'{k}'" in sk or f"'{k}'" in extra:
            raise SystemExit(f"PART NS: {k} is a secret key — the copies' keep list would drop it silently")

    # ── TD8 and the one-tree rule (root docs/76 §T.14), re-pointed to 3767406: the pin's PluginConfig reads as the
    #    installed one, and the readers the lk mode loads reach only the pin's tree ──
    for f in ("lib/PluginConfig.php", "lib/ConfigVault.php", "lib/SecureFile.php", "lib/StoreInterface.php",
              "lib/JsonStore.php", "lib/SqliteStore.php", "lib/StaffJobsGate.php", "lib/TenantProfile.php"):
        if not same(f):
            raise SystemExit(f"PART NS: {f} differs between {b7} and the pin — the pin's PluginConfig would not read as the installed one")
    req = sorted(set(re.findall(r"require_once __DIR__ \. '/([A-Za-z]+\.php)'", pc)))
    if req != ["ConfigVault.php", "JsonStore.php", "SqliteStore.php", "StoreInterface.php"]:
        raise SystemExit(f"PART NS: the pin's PluginConfig requires {req}, not the four this check holds equal")
    if "require_once __DIR__ . '/SecureFile.php';" not in cv:
        raise SystemExit("PART NS: the pin's ConfigVault no longer requires SecureFile as this check holds")
    if sorted(set(re.findall(r"require_once __DIR__ \. '/([A-Za-z]+\.php)'", fp))) != ["ShopCatalogue.php", "StaffJobsGate.php"]:
        raise SystemExit("PART NS: the pin's FeeProducts requires other files than StaffJobsGate and ShopCatalogue")
    for f, cls, want in (("lib/ExistingCustomer.php", "ExistingCustomer", ["StaffJobsGate.php", "UtcClock.php"]),
                         ("lib/CustomerStanding.php", "CustomerStanding", ["ExistingCustomer.php", "StaffJobsGate.php"])):
        t = show(pin, f)
        head = t[:t.index(f"final class {cls}\n")]
        if sorted(re.findall(r"^require_once __DIR__ \. '/([A-Za-z]+\.php)';$", head, re.M)) != want:
            raise SystemExit(f"PART NS: the pin's {f} loads other files than {want} before its class")

    # ── RVC-14: the tool LK-ON and QF-CA5 run, tools/sales_followup.php, is not 994d660's: 771a3c1's and 3767406's are
    #    one blob, not 994d660's, and the pin changes it — so "994d660's bytes" goes and "the pin's bytes" holds ──
    if doc.count('QF_TOOL="tools/sales_followup.php";') != 1:
        raise SystemExit("PART NS: QF_TOOL is not tools/sales_followup.php")
    m = re.findall(r'^LM_CONTROL_COMMIT="([0-9a-f]{40})"', doc.t, re.M)
    if len(m) != 1 or not m[0].startswith("994d660"):
        raise SystemExit("PART NS: LM_CONTROL_COMMIT (994d660, 5.18.104's release commit) is not in the source once")
    tool = "tools/sales_followup.php"
    if not (blob(base_src, tool) == blob(base, tool) != blob(m[0], tool) and blob(pin, tool) != blob(base, tool)
            and tool in ctx["changed"]):
        raise SystemExit("PART NS: tools/sales_followup.php is not one blob at 771a3c1 and 3767406, unlike 994d660's, "
                         "and changed by the pin — RVC-14's wording would not hold")

    # ── the lk mode: its header, the list, the one-tree comment, E, V and U's reading, its output ──
    x_old = "        $X = ['" + "', '".join(X_108) + "'];\n"
    doc.sub("                   // of ROOT's SalesFollowupLadder::allKeys() and settingKeys(), since 5.18.107 K's and Q's switches and\n"
            "                   // texts (root docs/76 §T.4), and since 5.18.108 Part QF's two switches, three YES settings and the two\n"
            "                   // fact texts it rewords (root docs/77 §QF.15.3 QD12), in the four places — <data>/kyc_config.json\n",
            "                   // of ROOT's SalesFollowupLadder::allKeys() and settingKeys(), since 5.18.107 K's and Q's switches and\n"
            "                   // texts (root docs/76 §T.4), since 5.18.108 Part QF's two switches, three YES settings and the two\n"
            "                   // fact texts it rewords (root docs/77 §QF.15.3 QD12), and since 5.18.109 the eight keys of Parts E,\n"
            "                   // V and U and O15 (root docs/81 §R.6 RD10), in the four places — <data>/kyc_config.json\n",
            why="the lk mode's header names RD10's eight keys")
    doc.sub("        // 5.18.107 (root docs/76 §T.4): K's and Q's switches and texts beside the ladder's own, as settings (never allKeys'\n"
            "        // held rule): LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 compare them with no new reader. 5.18.108 (root docs/77\n"
            "        // §QF.15.3 QD12): and Part QF's two switches, its three YES settings, ai_fact_kit_taxes and ai_fact_prices — so\n"
            "        // LK-AO names root docs/77 §QF.16's switch-on and wording as changes since the deploy; this script writes none\n"
            + x_old,
            "        // 5.18.107 (root docs/76 §T.4): K's and Q's switches and texts beside the ladder's own, as settings (never allKeys'\n"
            "        // held rule): LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 compare them with no new reader. 5.18.108 (root docs/77\n"
            "        // §QF.15.3 QD12): and Part QF's two switches, its three YES settings, ai_fact_kit_taxes and ai_fact_prices.\n"
            "        // 5.18.109 (root docs/81 §R.6 RD10): and the eight keys its set_config adds, Parts E, V and U's and O15's — so\n"
            "        // LK-AO names the owner's later settings (the switches, the wording, O15's ids; RD22) as changes since the\n"
            "        // deploy; this script writes none\n"
            "        $X = ['" + "', '".join(X_108 + E8) + "'];\n",
            why="RD10: the lk list gains the eight keys")
    doc.sub("        // 5.18.107 (root docs/76 §T.14): the pin's PluginConfig over the live files — one tree, so that the pin's readers\n"
            "        // below (FeeProducts::on and ::fullOn, QuoteInPlay::on and ConnectionQuote::on reach TenantProfile, which\n"
            "        // requires ConfigVault beside itself) never meet a ConfigVault declared from the installed tree; 771a3c1's byte\n"
            "        // for byte (asserted by the derivation; root docs/77 §QF.15.3 QD10)\n",
            "        // 5.18.107 (root docs/76 §T.14): the pin's PluginConfig over the live files — one tree, so that the pin's readers\n"
            "        // below (FeeProducts::on and ::fullOn, QuoteInPlay::on and ConnectionQuote::on, and since 5.18.109\n"
            "        // ExistingCustomer::on and CustomerStanding::on, reach TenantProfile, which requires ConfigVault beside itself)\n"
            f"        // never meet a ConfigVault declared from the installed tree; {b7}'s byte for byte (asserted by the\n"
            "        // derivation; root docs/81 §R.6 RD10)\n",
            why="lk: the one-tree comment re-pointed to 3767406, naming E's and U's readers")
    i, j = doc.t.find(NS_LK_HEAD), doc.t.find(ECHO_HEAD)
    old = doc.t[i:j] if 0 <= i < j else ""
    if doc.count(NS_LK_HEAD) != 1 or doc.count(ECHO_HEAD) != 1 or \
            old.count("        $NS = ['quote_fees_enabled', 'connection_quote_full_enabled'];\n") != 1 \
            or old.count("        $nsctl = 'ok';\n") != 1 or old.count("        $nst = [];\n") != 1 or "        echo " in old:
        raise SystemExit("PART NS: the lk mode's NS block is not the one 5.18.108 left")
    doc.insert_before(ECHO_HEAD, LK_PHP_EVU, why="RD8: the lk mode reads E, V and U's switches in p, d, k and s, with controls")
    doc.insert_before(ECHO_MAP, ECHO_EVU, why="RD8: the lk mode prints evu=, evuctl=, evuread=, evux= and exn= before map=")

    # ── RD10: the copies' keep list (the conf mode's $n1); the SA lines above it stay (partSA asserts them) ──
    doc.sub("               '" + "', '".join(KEEP_108) + "'];\n",
            "               '" + "', '".join(KEEP_108) + "',\n"
            "               // 5.18.109 (root docs/81 §R.6 RD10): and Parts E, V and U's three switches and O15's\n"
            "               // ai_plan_exclude_ids: a copy read through the installed code sees them as the live install does\n"
            "               '" + "', '".join(KEEP_ADD) + "'];\n",
            why="RD10: copies read E, V and U's switches and O15's ids as live")

    # ── the LK block's comments; lk_read on the pin alone (TD8, its reason re-pointed) ──
    doc.sub("# (P3B_PIN; lk=nopin without it): the lk mode loads the pin's own readers — FeeProducts among them, which the installed\n"
            "# 5.18.107 tree lacks before the copy and after a rollback — so every LK reading in every mode reads one tree (root\n"
            "# docs/76 §T.4, TD8; root docs/77 §QF.15.3 QD10) — and since 5.18.107 K's and Q's switches and texts beside them, since\n"
            "# 5.18.108 Part QF's two switches, its three YES settings, ai_fact_kit_taxes and ai_fact_prices (QD12), as settings —\n",
            "# (P3B_PIN; lk=nopin without it): the lk mode loads the pin's own readers — ExistingCustomer and CustomerStanding among\n"
            "# them, which the installed 5.18.108 tree lacks before the copy and after a rollback, and FeeProducts, which 5.18.109\n"
            "# changes — so every LK reading in every mode reads one tree (root docs/76 §T.4, TD8; root docs/81 §R.6 RD10) — and\n"
            "# since 5.18.107 K's and Q's switches and texts beside them, since 5.18.108 Part QF's two switches, its three YES\n"
            "# settings, ai_fact_kit_taxes and ai_fact_prices (root docs/77 §QF.15.3 QD12), since 5.18.109 the eight keys of\n"
            "# Parts E, V and U and O15 (RD10), as settings —\n",
            why="LK's comment: TD8's reason and RD10's keys for 5.18.109")
    doc.sub("# is not copied: the lk mode loads the pin's FeeProducts, which the installed 5.18.107 tree lacks; root docs/76 §T.4,\n"
            "# TD8; root docs/77 §QF.15.3 QD10 — never the installed one), its key put\n",
            "# is not copied: the lk mode loads the pin's ExistingCustomer and CustomerStanding, which the installed 5.18.108 tree\n"
            "# lacks; root docs/76 §T.4, TD8; root docs/81 §R.6 RD10 — never the installed one), its key put\n",
            why="lk_read's comment: TD8's reason for 5.18.109")
    doc.sub("   # 5.18.107 (TD8): one tree, the pin's, in every mode — since 5.18.108 its FeeProducts too\n",
            "   # 5.18.107 (TD8): one tree, the pin's, in every mode — since 5.18.109 its ExistingCustomer and CustomerStanding too\n",
            why="lk_read's nopin line")

    # ── RD7: the NS block's words (its code — ns_say, ns_check's controls, ok line and notes — 5.18.108's byte for byte) ──
    doc.sub("# ── 5.18.108: Part QF's two switches must be off at the deploy (NS-G1, NS-B1; root docs/77 §QF.15.3 QD10, QD11) ──────\n",
            "# ── 5.18.108: Part QF's two switches must be off at the deploy (NS-G1, NS-B1; root docs/77 §QF.15.3 QD10; RD7) ───────\n",
            why="the NS block's title: QD11 inverted by RD7")
    doc.sub("# quote_fees_enabled and connection_quote_full_enabled stay off at the deploy and are turned on after it, in that order,\n"
            "# after the uCRM surcharge and plans and a PASSED --after-only (root docs/77 §QF.16). NS-G1 (stage A — a deploy,\n",
            "# quote_fees_enabled and connection_quote_full_enabled stay off at the deploy (Part QF's switch-on is suspended) and\n"
            "# are turned on after it, in that order, only once the owner's uCRM steps 1–3 are done (root docs/80 §FW.3.10) and an\n"
            "# --after-only has PASSED (root docs/81 §R.6 RD7, RD22). NS-G1 (stage A — a deploy,\n",
            why="RD7, RD22: the switch-on the NS block names")
    doc.sub("# keys and places, never a value, and prints no command. No 5.18.107 file names either key (QD11, asserted from Git):\n"
            "# its set_config refuses both as unmanaged and the switch tool's set as undeclared; only a generic writer can carry\n"
            "# one. The repair is QD14's: 5.18.108's own set_config, from the release checkout against the data folder, which writes\n"
            "# the KYC file and the store row together.\n",
            "# keys and places, never a value, and prints no command. Since 5.18.109 (root docs/81 §R.6 RD7) the repair it names is\n"
            "# the installed set_config's off pair: 5.18.108's manages both switches, as 5.18.109's does (asserted from Git) —\n"
            "# connection_quote_full_enabled 0 first, then quote_fees_enabled 0 (it refuses the other order), each its own command,\n"
            "# as the book's owner against the data folder; it writes the KYC file and the store row together, never p or d (the\n"
            "# caveat stays: RVC-4). QD11's claim that no installed file names either key, and its repair from the release\n"
            "# checkout, are retired.\n",
            why="RD7: the NS block's comment names the installed tool's off pair")
    doc.sub("$EXPECTED_VERSION's two switches stay off at the deploy and are turned on after it — quote_fees_enabled, then "
            "connection_quote_full_enabled, after the uCRM surcharge and plans and a PASSED --after-only (root docs/77 §QF.16). "
            "No $BASELINE_VERSION file names either key: its set_config refuses both as unmanaged and the switch tool's set as "
            "undeclared; only a generic writer can carry one. ",
            "Part QF's two switches stay off at the deploy and are turned on after it — quote_fees_enabled, then "
            "connection_quote_full_enabled — only once the owner's uCRM steps 1–3 are done and an --after-only has PASSED, as "
            "its owner's steps print them (root docs/80 §FW.3.10; root docs/81 §R.6 RD22). ",
            why="RD7, RD22: NS's refusal names the switch-on's true order and drops QD11's claim")
    doc.sub("The repair is $EXPECTED_VERSION's own set_config, run from the release checkout against the data folder — it writes "
            "the KYC file and the store row together — connection_quote_full_enabled off first, then quote_fees_enabled, each "
            "its own command (root docs/77 §QF.15.3 QD14); never a hand edit of one file",
            "The repair is the installed set_config — $BASELINE_VERSION's manages both switches, as $EXPECTED_VERSION's does — as "
            "the book's owner against the data folder; it writes the KYC file and the store row together: "
            "connection_quote_full_enabled 0 first, then quote_fees_enabled 0 (it refuses the other order), each its own "
            "command (root docs/81 §R.6 RD7); never a hand edit of one file",
            why="RD7: NS's refusal names the installed tool's off pair")

    # ── RVC-14: LK-ON's and QF-CA5's tool is the pin's bytes at stage A and after the copy, not 994d660's ──
    doc.sub("# lk_stage_a SUB — stage A's readings for QF-CA5 and LK-ON, through the PIN's tool on SUB, QF-G1's copy (the tool is\n"
            "# 994d660's bytes there as after the copy): its show (the step lines and the ledger's, kept in memory, never logged\n"
            "# whole) and, for each step on at LK-G1, its --check's status word.\n",
            "# lk_stage_a SUB — stage A's readings for QF-CA5 and LK-ON, through the PIN's tool on SUB, QF-G1's copy (the tool is\n"
            "# the pin's bytes there as after the copy; not 994d660's since 5.18.107, and 5.18.109 changes it again — root\n"
            "# docs/81 §R.6.5 RVC-14): its show (the step lines and the ledger's, kept in memory, never logged whole) and, for\n"
            "# each step on at LK-G1, its --check's status word.\n",
            why="RVC-14: lk_stage_a's tool is the pin's bytes")
    doc.sub("# (LK_ON_A) — the tool is 994d660's bytes in both. PASS before and FAIL after is a FAIL; everything else is a note.\n",
            "# (LK_ON_A) — the tool is the pin's bytes in both (not 994d660's since 5.18.107, and 5.18.109 changes it again; root\n"
            "# docs/81 §R.6.5 RVC-14). PASS before and FAIL after is a FAIL; everything else is a note.\n",
            why="RVC-14: lk_on's tool is the pin's bytes")

    # ── QF_PHP still requires nothing from the installed tree ($live) ──
    php = doc.t[doc.t.index('QF_PHP="$(cat <<\'PHP\'\n'):]
    php = php[:php.index("\nPHP\n")]
    if re.search(r"require(_once)?\s*\(?\s*\$live\b", php):
        raise SystemExit("PART NS: QF_PHP still requires code from the installed tree ($live)")

    # ── results ──
    doc.must("        $NS = ['quote_fees_enabled', 'connection_quote_full_enabled'];\n", 1, why="QF's two switches, judged (RD7)")
    doc.must("        $X = ['" + "', '".join(X_108 + E8) + "'];\n", 1)
    doc.must(LK_PHP_EVU + ECHO_HEAD, 1, why="E, V and U's reading right before the echo")
    doc.must(ECHO_EVU + ECHO_MAP, 1, why="the evu fields right before map=")
    doc.must("               '" + "', '".join(KEEP_ADD) + "'];\n", 1)
    for s, n in (('ns_check NS-G1 "$LK_G1"', 1), ('ns_check NS-B1 "$o"', 1), ("ns_check() {", 1), ("ns_say() {", 1),
                 # partEVU's anchors, kept as 5.18.108 wrote them
                 ('  ns_check NS-G1 "$LK_G1"   # NS-G1 — quote_fees_enabled and connection_quote_full_enabled off in the four '
                  'places their readers read, on LK-G1\'s reading (root docs/77 §QF.15.3 QD10): a refusal stops here, nothing changed\n', 1),
                 ('  ns_check NS-B1 "$o"   # NS-B1 — the same on this reading, before it is compared with LK-G1\'s (root docs/77 '
                  '§QF.15.3 QD10): a refusal stops here, nothing copied\n', 1),
                 ("  return 0\n}\n# lk_stage_a SUB — stage A's readings for QF-CA5 and LK-ON, through the PIN's tool on SUB, "
                  "QF-G1's copy (the tool is\n", 1),
                 # partSA's lines in the keep list
                 ("               // 5.18.107 (root docs/76 §T.5): SA's settings text, compared on the copy with a recorded prefix — v10's\n", 1),
                 ("               'bot_custom_instructions',\n", 1),
                 # RVC-4's caveat, carried in NS's refusal
                 ("WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only", 1),
                 ("$evuctl = 'ok';", 1), ("' evuctl=', $evuctl,", 1), ("' exn=', $exn,", 1)):
        doc.must(s, n, why="partNS's result")
    for s in ("No $BASELINE_VERSION file names either key", "its set_config refuses both as unmanaged",
              "$EXPECTED_VERSION's own set_config, run from the release checkout", "surcharge and plans",
              "only a generic writer can carry", "The repair is QD14's", "No 5.18.107 file names either key",
              "$EXPECTED_VERSION's two switches stay off at the deploy", "(root docs/77 §QF.16). NS-G1",
              "994d660's bytes", "the installed 5.18.107 tree lacks", "installed\n# 5.18.107 tree lacks",
              "since 5.18.108 its FeeProducts too", "771a3c1's byte\n        // for byte",
              "LK-AO names root docs/77 §QF.16's switch-on and wording", x_old, "$EVU[", "$NS[2]", "nss=", "$nss",
              "$NS = ['quoted_no_prices_enabled', 'connection_quote_enabled', 'ai_burst_merge_enabled'];"):
        doc.mustnot(s, why="5.18.108's NS wording, replaced for 5.18.109")
