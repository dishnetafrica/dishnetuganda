# Part NS — the switches before the copy, for 5.18.108 (root docs/77 §QF.15.3 QD10–QD13). Carried from
# wip/derive-5.18.107/partNS.py (root docs/76 §T.4), whose edits are spent — they retired CS-G1, CS-B1 and FE-G1 and put
# NS-G1 and NS-B1 in their place; what is reused is its structure and its Git assertions, re-pointed
# (wip/derive-5.18.108/MAP.md, partNS):
#   QD10 NS-G1 (stage A — a deploy, --redeploy and --check — on LK-G1's reading, right after it) and NS-B1 (after DEPLOY
#        is typed, before the copy, on LK-B1's reading before it is compared with LK-G1's) judge 5.18.108's two new
#        switches ONLY — quote_fees_enabled and connection_quote_full_enabled — in the FOUR places their readers read:
#        <plugin>/data/config.json (p), <data>/config.json (d) and <data>/kyc_config.json (k) — PluginConfig::load and
#        ::read, the vault never holding either — and the store row (s), which webhook.php's staff summary reads first
#        (its '+' lets the row win) and web_chat.php fills gaps from; each place's raw value against 5.18.107's off values
#        (absent, null, '', '0', 0, false, 'false', 'off', 'no'). Either reading on refuses, naming the places. The rule's
#        controls are in the same reading: an in-memory '1' for each switch in each place reads on there, off values in
#        every place read off; else NOT ESTABLISHED, a refusal. K, Q and W.1 (quoted_no_prices_enabled,
#        connection_quote_enabled, ai_burst_merge_enabled) are reported as found (nsf=), never judged: they are the
#        owner's, and turning one off is legitimate. Notes: the pin's own readers (nsread=: FeeProducts::on and ::fullOn,
#        FeeProducts::on over the store row first as the staff summary reads it, and K's, Q's and W.1's on()), and the
#        three YES settings set per place (nstexts=). The reader inventory is asserted from the pin: every runtime file
#        naming either key or calling FeeProducts::on, ::fullOn or ::split, and the configuration each entry point
#        builds — PluginConfig::load or ::read, webhook.php's store-first '+', web_chat.php's gap-fill — so the four
#        places cover every reader.
#   QD11 no 771a3c1 file names either key (asserted from Git): its set_config refuses both as unmanaged and the switch
#        tool's set as undeclared; only a generic writer can carry one — PluginConfig::saveOverrides behind a
#        --set key=value tool, which mirrors into the store row, or a settings screen's whole store-row save. So the
#        refusal's claim holds, and its repair is QD14's: 5.18.108's own set_config (it writes through saveOverrides).
#   QD12 the lk list ($X) gains the two switches, the three YES settings, ai_fact_kit_taxes and ai_fact_prices, so
#        LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 compare them with no new reader, and LK-AO names root docs/77 §QF.16's
#        switch-on and wording as changes since the deploy. The ladder is 771a3c1's byte for byte (replacing 5.18.107's
#        "the two W settings are the pin's alone", false on any 5.18.108 pin).
#   QD13 the copies' keep list (the conf mode's $n1) gains quote_fees_enabled, connection_quote_full_enabled,
#        quoted_no_prices_enabled and connection_quote_enabled: copies read as live. Its comment, which partSA's settings
#        text shares, is rewritten here once: v10 (QD17), and the drain's wa_human_cooldown_minutes gone with the drain
#        (QD15) — partSA asserts the result and edits none of it.
#   TD8 carried: lk_read reads through the pin alone (lk=nopin without it); its reason is now that the lk mode loads the
#        pin's own readers, FeeProducts among them, which the installed 5.18.107 tree lacks before the copy and after a
#        rollback. The one-tree PluginConfig (root docs/76 §T.14) re-pointed to 771a3c1.
#   The texts that sit beside NS's code are this part's: LK-G1's and LK-B1's comments, the two ns_check call lines, the
#   lk mode's header and the LK block's comment. The header, the summary and RB (texts consuming "K, Q and W.1 off") are
#   partH's and partR's.
import re, subprocess
from d108lib import git

NS = ["quote_fees_enabled", "connection_quote_full_enabled"]                         # judged (QD10)
NS_FOUND = ["quoted_no_prices_enabled", "connection_quote_enabled", "ai_burst_merge_enabled"]   # K, Q, W.1: as found
NS_TEXTS = ["connection_quote_yes_hours", "connection_quote_yes_reply", "connection_quote_yes_reply_unsure"]
X_107 = ["quoted_no_prices_enabled", "connection_quote_enabled", "quoted_reply_text", "quoted_alert_cooldown_hours",
         "connection_quote_transport", "connection_quote_tax_line", "connection_quote_closing", "no_ai_alert_cooldown_hours"]
LK_ADD = NS + NS_TEXTS + ["ai_fact_kit_taxes", "ai_fact_prices"]                    # QD12
KEEP_ADD = ["quote_fees_enabled", "connection_quote_full_enabled", "quoted_no_prices_enabled", "connection_quote_enabled"]   # QD13
# the pin's runtime files that name either switch or call FeeProducts::on, ::fullOn or ::split (tests and SAFETY.md
# apart): the inventory NS's four places must cover, re-measured on every pin, never assumed (MAP partNS "Added")
READ_RX = ("'quote_fees_enabled'|'connection_quote_full_enabled'|\"quote_fees_enabled\"|\"connection_quote_full_enabled\""
           "|FeeProducts::(on|fullOn|split)\\(")
READERS = ["cron/followup_run.php", "lib/ConnectionQuote.php", "lib/DishNetAiBrain.php", "lib/FeeProducts.php",
           "lib/KitTaxNote.php", "lib/PublicPriceFeed.php", "tools/ai_eval.php", "tools/followup_doctor.php",
           "tools/set_config.php", "web_chat.php", "webhook.php", "workers/AiReplyWorker.php"]
# each entry point's configuration, as it builds it (the lib files take theirs from these): PluginConfig::load or ::read
# (p, d, k), webhook.php's store row first ('+'), web_chat.php's gap-fill from the store row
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

LK_PHP_NS = r"""        // 5.18.108 (root docs/77 §QF.15.3 QD10): NS-G1 and NS-B1 — Part QF's two switches, quote_fees_enabled and
        // connection_quote_full_enabled, judged in the FOUR places their readers read: p, d and k (PluginConfig::load and
        // ::read; the vault never holds either) and the store row s (webhook.php's staff summary reads it first, its '+'
        // letting the row win; web_chat.php fills gaps from it) — each place's raw value against the off values: absent,
        // null, '', '0', 0, false, 'false', 'off', 'no' (5.18.107's rule, carried: FeeProducts reads on only 1, true, on,
        // yes, so whatever this reads off, every reader reads off). ns= the places reading on, by key and place letter,
        // never a value; nsctl= the rule's controls: an in-memory '1' for each switch in each place must read on there,
        // and off values in every place must read off; nsf= K's, Q's and W.1's switches (quoted_no_prices_enabled,
        // connection_quote_enabled, ai_burst_merge_enabled) by the same rule in the same four places — as found, reported,
        // never judged; nsread= the pin's own readers over PluginConfig::read, notes: FeeProducts::on (fees) and ::fullOn
        // (full), FeeProducts::on over the store row first as the staff summary reads it (feesrow), and K's, Q's and W.1's
        // QuoteInPlay::on, ConnectionQuote::on, BurstMerge::on; nstexts= the three YES settings set, per place, by key name
        $NS = ['quote_fees_enabled', 'connection_quote_full_enabled'];
        $NSF = ['quoted_no_prices_enabled', 'connection_quote_enabled', 'ai_burst_merge_enabled'];
        $NSP = ['p', 'd', 'k', 's'];
        $nsOff = function ($v): bool { return $v === null || $v === '' || $v === '0' || $v === 0 || $v === false || $v === 'false' || $v === 'off' || $v === 'no'; };
        $nsOn = function (array $keys, array $docs, array $places) use ($nsOff): array {
            $o = [];
            foreach ($keys as $k) {
                $pl = [];
                foreach ($places as $c) if (is_array($docs[$c] ?? null) && array_key_exists($k, $docs[$c]) && !$nsOff($docs[$c][$k])) $pl[] = $c;
                if ($pl !== []) $o[] = $k . ':' . implode('+', $pl);
            }
            return $o;
        };
        $ns = $nsOn($NS, $doc, $NSP); $nsf = $nsOn($NSF, $doc, $NSP);
        $nsctl = 'ok';
        foreach ($NS as $k) foreach ($NSP as $c) if ($nsOn($NS, [$c => [$k => '1']], $NSP) !== [$k . ':' . $c]) $nsctl = 'bad';
        if ($nsOn($NS, ['p' => [$NS[0] => '0', $NS[1] => false], 'd' => [$NS[0] => 'off', $NS[1] => 'no'],
                        'k' => [$NS[0] => 'false', $NS[1] => null], 's' => [$NS[0] => '', $NS[1] => 0]], $NSP) !== []) $nsctl = 'bad';
        $nsr = [];
        try {
            require_once $root . '/lib/FeeProducts.php';
            $nsr[] = 'fees:' . (FeeProducts::on($cfg, $pdd) ? 1 : 0);
            $nsr[] = 'full:' . (FeeProducts::fullOn($cfg, $pdd) ? 1 : 0);
            $nsr[] = 'feesrow:' . (FeeProducts::on((array)$doc['s'] + $cfg, $pdd) ? 1 : 0);
        } catch (Throwable $x) { $nsr[] = 'fees:?' . get_class($x); }
        foreach ([['qip', 'QuoteInPlay', true], ['cq', 'ConnectionQuote', true], ['bm', 'BurstMerge', false]] as [$t, $c, $dd]) {
            try {
                require_once $root . '/lib/' . $c . '.php';
                $nsr[] = $t . ':' . (($dd ? $c::on($cfg, $pdd) : $c::on($cfg)) ? 1 : 0);
            } catch (Throwable $x) { $nsr[] = $t . ':?' . get_class($x); }
        }
        $nst = [];
        foreach (['connection_quote_yes_hours', 'connection_quote_yes_reply', 'connection_quote_yes_reply_unsure'] as $k) {
            $pl = []; foreach (['k', 's', 'p', 'd'] as $c) if (array_key_exists($k, $doc[$c])) $pl[] = $c;
            if ($pl !== []) $nst[] = $k . ':' . implode('+', $pl);
        }
"""

NS_BLOCK = (
    "# ── 5.18.108: Part QF's two switches must be off at the deploy (NS-G1, NS-B1; root docs/77 §QF.15.3 QD10, QD11) ──────\n"
    "# quote_fees_enabled and connection_quote_full_enabled stay off at the deploy and are turned on after it, in that order,\n"
    "# after the uCRM surcharge and plans and a PASSED --after-only (root docs/77 §QF.16). NS-G1 (stage A — a deploy,\n"
    "# --redeploy and --check — on LK-G1's reading, right after it) and NS-B1 (after DEPLOY is typed, before the copy, on\n"
    "# LK-B1's reading before it is compared with LK-G1's) read the lk mode's own verdicts (ns=): NO-GO when either switch\n"
    "# holds a value other than an off value in any of the four places its readers read — p, d and k (PluginConfig::load and\n"
    "# ::read, k last and winning) and the store row s, which the staff summary reads first and the website chat fills gaps\n"
    "# from. Either alone on would make the live quotation refuse from the copy, and both on would switch it to the full\n"
    "# layout. Not presence (DL1, TD2): an off value left present is off. Not the gated readers alone: FeeProducts::on and\n"
    "# ::fullOn also need StaffJobsGate, which may doubt. The rule's controls are in the same reading (nsctl=: a '1' in each\n"
    "# place reads on, off values in every place read off): without them a reading of off proves nothing, and NS-G1\n"
    "# refuses. K's, Q's and W.1's switches (quoted_no_prices_enabled, connection_quote_enabled, ai_burst_merge_enabled) are\n"
    "# reported as found (nsf=), never judged: they are the owner's, and turning one off is legitimate. The refusal names\n"
    "# keys and places, never a value, and prints no command. No 5.18.107 file names either key (QD11, asserted from Git):\n"
    "# its set_config refuses both as unmanaged and the switch tool's set as undeclared; only a generic writer can carry\n"
    "# one. The repair is QD14's: 5.18.108's own set_config, from the release checkout against the data folder, which writes\n"
    "# the KYC file and the store row together.\n"
    "ns_say() { printf '%s' \"$1\" | tr ',' '\\n' | sed -E 's/^([a-z_]+):(.*)$/\\1 in \\2/; s/\\+/, /g' | paste -sd';' - | sed 's/;/; /g'; }   # key:k+d,… → \"key in k, d; …\"\n"
    "# ns_check CODE READING — NS-G1 or NS-B1 on an lk reading: NOT ESTABLISHED (a refusal) when the controls did not hold;\n"
    "# NO-GO when either switch reads on in p, d, k or s; else ok, with K's, Q's and W.1's switches as found, the pin's\n"
    "# readers and the three YES settings as notes\n"
    "ns_check() {\n"
    "  local c=\"$1\" o=\"$2\" n f t done\n"
    "  done=\"$( [ \"$c\" = \"NS-B1\" ] && echo \"Nothing was copied\" || echo \"Nothing was changed\")\"\n"
    "  [ \"$(qf_kv \"$o\" nsctl)\" = \"ok\" ] || stop \"NO-GO ($c): NOT ESTABLISHED — THE SWITCH RULE'S CONTROLS DID NOT HOLD (nsctl=$(qf_kv \"$o\" nsctl)): an in-memory '1' for quote_fees_enabled and for connection_quote_full_enabled must read on in each of the four places, and off values must read off in every one, so a reading of off proves nothing. $done. Send the log file\"\n"
    "  n=\"$(qf_kv \"$o\" ns)\"\n"
    "  [ -n \"$n\" ] || stop \"NO-GO ($c): NOT ESTABLISHED — the switches' verdicts were not read ($(printf '%s' \"${o%% map=*}\" | cut -c1-160)). $done. Send the log file\"\n"
    "  if [ \"$n\" != \"-\" ]; then\n"
    "    stop \"NO-GO ($c): $(ns_say \"$n\") reads on (p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s the store row; no value is read out). $EXPECTED_VERSION's two switches stay off at the deploy and are turned on after it — quote_fees_enabled, then connection_quote_full_enabled, after the uCRM surcharge and plans and a PASSED --after-only (root docs/77 §QF.16). No $BASELINE_VERSION file names either key: its set_config refuses both as unmanaged and the switch tool's set as undeclared; only a generic writer can carry one. $(case \",$n,\" in *:p*|*:d*|*+p*|*+d*) printf '%s' \"WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE: the repair below writes k and s only, and this script writes neither (root docs/77 §QF.15.3 QD14). \" ;; esac)The repair is $EXPECTED_VERSION's own set_config, run from the release checkout against the data folder — it writes the KYC file and the store row together — connection_quote_full_enabled off first, then quote_fees_enabled, each its own command (root docs/77 §QF.15.3 QD14); never a hand edit of one file, which would leave the store row on; never this script$( [ \"$c\" = \"NS-B1\" ] && echo \"; it was turned on during this run, after stage A\"). $done. Send the log file\"\n"
    "  fi\n"
    "  ok \"$c quote_fees_enabled and connection_quote_full_enabled read off in all four places their readers read — <plugin>/data/config.json, <data>/config.json, <data>/kyc_config.json and the store row — each place's own value against the off values, the rule's controls holding (an in-memory '1' reads on in each place, off values read off)$( [ \"$c\" = \"NS-B1\" ] && echo \", read again after DEPLOY, before the copy\")\"\n"
    "  f=\"$(qf_kv \"$o\" nsf)\"\n"
    "  note \"$c K's, Q's and W.1's switches as found — reported, never judged (root docs/77 §QF.15.3 QD10; LK-B1 and LK-CA1 keep them as found): $( case \"$f\" in -) echo \"none of quoted_no_prices_enabled, connection_quote_enabled and ai_burst_merge_enabled reads on\" ;; '') echo \"not read\" ;; *) echo \"$(ns_say \"$f\") read on\" ;; esac )\"\n"
    "  note \"$c the pin's own readers over PluginConfig::read, as the jobs read them: FeeProducts::on (fees), FeeProducts::fullOn (full), FeeProducts::on over the store row first as the staff summary reads it (feesrow); K's, Q's and W.1's QuoteInPlay::on, ConnectionQuote::on, BurstMerge::on — $(qf_kv \"$o\" nsread) (1 on, 0 off; a note)\"\n"
    "  t=\"$(qf_kv \"$o\" nstexts)\"\n"
    "  [ \"$c\" = \"NS-G1\" ] && note \"NS-G1 the three YES settings, set per place, by key name (none acts while connection_quote_full_enabled is off): $( [ \"$t\" = \"-\" ] && echo \"none set\" || ns_say \"$t\")\"\n"
    "  return 0\n"
    "}\n")

CONF_OLD = ("               'alert_hours_from', 'alert_hours_to',\n"
            "               // 5.18.107 (root docs/76 §T.5): SA's settings text, compared on the copy with v9's recorded prefix and\n"
            "               // never printed (5.18.106's three UJ keys went with U1–U5). The drain's wa_human_cooldown_minutes\n"
            "               // (§T.7) is a ladder key already (SalesFollowupLadder::PREEXISTING), so every copy carries it\n"
            "               'bot_custom_instructions'];\n")
CONF_NEW = ("               'alert_hours_from', 'alert_hours_to',\n"
            "               // 5.18.107 (root docs/76 §T.5): SA's settings text, compared on the copy with a recorded prefix — v10's\n"
            "               // since 5.18.108 (root docs/77 §QF.15.3 QD17) — and never printed (5.18.106's three UJ keys went with U1–U5)\n"
            "               'bot_custom_instructions',\n"
            "               // 5.18.108 (root docs/77 §QF.15.3 QD13): copies read as live — Part QF's two switches, and K's and Q's,\n"
            "               // the owner's: a reading through the pin's prompt builder or ConnectionQuote sees them as the live install does\n"
            "               '" + "', '".join(KEEP_ADD) + "'];\n")


def _grep(repo, *args):
    return subprocess.run(["git", "-C", repo, "grep", *args], capture_output=True)


def apply(doc, ctx):
    repo, plugin, pin, base = ctx["repo"], ctx["plugin"], ctx["pin_full"], ctx["base_full"]

    def show(c, f):
        return git(repo, "show", f"{c}:{plugin}/{f}").decode()

    def same(f):
        return git(repo, "rev-parse", f"{base}:{plugin}/{f}") == git(repo, "rev-parse", f"{pin}:{plugin}/{f}")

    # ── QD10: the two switches are the pin's, booleans set_config manages; the readers the lk mode calls ──
    sc = show(pin, "tools/set_config.php")
    for k in NS:
        if sc.count(f"\n    '{k}' => ['bool',") != 1:
            raise SystemExit(f"PART NS: the pin's set_config does not manage {k} as a bool, once")
    for k in NS_TEXTS + ["ai_fact_kit_taxes", "ai_fact_prices"]:
        if sc.count(f"\n    '{k}' => [") != 1:
            raise SystemExit(f"PART NS: the pin's set_config does not manage {k}, once")
    if sc.count("list($ok, $err) = PluginConfig::saveOverrides($dataDir, [$key => $new]);") != 1:
        raise SystemExit("PART NS: the pin's set_config does not write through PluginConfig::saveOverrides once (QD14's repair)")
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
    # the four places: PluginConfig::files reads p, d, k in that order; the vault never holds a switch
    pc = show(pin, "lib/PluginConfig.php")
    if pc.count("        foreach ([$pluginRoot . '/data/config.json', $dataDir . '/config.json',\n"
                "                  $dataDir . '/kyc_config.json'] as $path) {\n") != 1:
        raise SystemExit("PART NS: PluginConfig::files does not read p, d, k in that order")
    cv = show(pin, "lib/ConfigVault.php")
    vk = cv[cv.index("const VAULT_KEYS = ["):]
    vk = vk[:vk.index("];")]
    for k in NS + NS_FOUND:
        if f"'{k}'" in vk:
            raise SystemExit(f"PART NS: {k} is a vault key — the vault would be a fifth place")
    # the reader inventory, re-measured: every runtime file naming either switch or calling FeeProducts::on/fullOn/split
    r = _grep(repo, "-l", "-E", READ_RX, pin, "--", plugin, f":!{plugin}/tests", f":!{plugin}/SAFETY.md")
    got = sorted(ln.split(":", 1)[1][len(plugin) + 1:] for ln in r.stdout.decode().split("\n") if ln)
    if r.returncode != 0 or got != sorted(READERS):
        raise SystemExit(f"PART NS: the pin's readers of the two switches are {got}, not the reviewed {sorted(READERS)} — "
                         "a new reader must be shown to read p, d, k or s before NS-G1 can stand for it")
    for f, needles in ENTRY_CONFIG.items():
        t = show(pin, f)
        for s in needles:
            if t.count(s) != 1:
                raise SystemExit(f"PART NS: {f} does not build its configuration as NS's four places assume: {s!r}")

    # ── QD11: no 771a3c1 file names either key; its tools refuse both; only generic writers could carry one ──
    r = _grep(repo, "-l", "-E", "quote_fees_enabled|connection_quote_full_enabled", base, "--", plugin)
    if r.returncode != 1 or r.stdout.strip():
        raise SystemExit(f"PART NS: a 771a3c1 file names a QF switch: {r.stdout.decode()[:200]!r} — the refusal's claim would not hold")
    bsc = show(base, "tools/set_config.php")
    for s in ("if (!array_key_exists($key, $FLAGS)) {", "is not one of the settings this tool manages."):
        if bsc.count(s) != 1:
            raise SystemExit(f"PART NS: 771a3c1's set_config does not refuse an unmanaged key as NS-G1 says: {s!r}")
    if show(base, "lib/SalesFollowupLadder.php").count(
            "if ($keys === null) return $no('undeclared', $name . ' is not a declared setting');") != 1:
        raise SystemExit("PART NS: 771a3c1's switch tool does not refuse an undeclared setting as NS-G1 says")
    beb = show(base, "tools/set_email_brand.php")
    if beb.count("$changes[trim($k)] = trim($v);") != 1 or beb.count("PluginConfig::saveOverrides($dataDir, $changes);") != 1:
        raise SystemExit("PART NS: 771a3c1's generic --set writer is not as NS-G1's comment says")
    if show(base, "lib/PluginConfig.php").count("self::mirrorToStore($dataDir, $existing, $cleared);") != 1:
        raise SystemExit("PART NS: 771a3c1's PluginConfig::saveOverrides does not mirror into the store row")

    # ── QD12: the ladder is 771a3c1's; the lk list's keys are none of its own; each is the pin's ──
    if not same("lib/SalesFollowupLadder.php") or not same("lib/BurstMerge.php"):
        raise SystemExit("PART NS: lib/SalesFollowupLadder.php or lib/BurstMerge.php differs between 771a3c1 and the pin")
    lad = show(pin, "lib/SalesFollowupLadder.php")
    for k in ("ai_burst_merge_enabled", "ai_burst_merge_window_minutes"):
        if f"'{k}'" not in lad:
            raise SystemExit(f"PART NS: {k} is not a ladder setting — W.1's switch and window would leave the lk list")
    for k in X_107 + LK_ADD:
        if f"'{k}'" in lad:
            raise SystemExit(f"PART NS: {k} is a ladder key — the lk list would count it twice")
    for k in NS + NS_FOUND + NS_TEXTS + LK_ADD:
        r = _grep(repo, "-l", "-F", f"'{k}'", pin, "--", f"{plugin}/lib", f"{plugin}/workers", f"{plugin}/cron", f"{plugin}/tools")
        if r.returncode != 0 or not r.stdout.strip():
            raise SystemExit(f"PART NS: no runtime file of the pin names {k}")

    # ── the lk mode: the list, its header, the one-tree comment, NS's PHP, its output ──
    x_old = "        $X = ['" + "', '".join(X_107) + "'];\n"
    doc.sub("        // 5.18.107 (root docs/76 §T.4): K's and Q's switches and texts beside the ladder's own, as settings (never allKeys'\n"
            "        // held rule): LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 compare them with no new reader\n" + x_old,
            "        // 5.18.107 (root docs/76 §T.4): K's and Q's switches and texts beside the ladder's own, as settings (never allKeys'\n"
            "        // held rule): LK-B1, LK-CA1, LK-AO, LK-RB0 and LK-RB1 compare them with no new reader. 5.18.108 (root docs/77\n"
            "        // §QF.15.3 QD12): and Part QF's two switches, its three YES settings, ai_fact_kit_taxes and ai_fact_prices — so\n"
            "        // LK-AO names root docs/77 §QF.16's switch-on and wording as changes since the deploy; this script writes none\n"
            "        $X = ['" + "', '".join(X_107 + LK_ADD) + "'];\n",
            why="QD12: the lk list gains the two switches, the three YES settings and the two fact texts")
    doc.sub("    case 'lk':     // lk ROOT LIVEROOT PDD KEYFILE — 5.18.105's ladder rule (LK; root docs/74 §H.4.3), read-only: every key\n"
            "                   // of ROOT's SalesFollowupLadder::allKeys() and settingKeys(), and since 5.18.107 K's and Q's switches and\n"
            "                   // texts (root docs/76 §T.4), in the four places — <data>/kyc_config.json\n",
            "    case 'lk':     // lk ROOT LIVEROOT PDD KEYFILE — 5.18.105's ladder rule (LK; root docs/74 §H.4.3), read-only: every key\n"
            "                   // of ROOT's SalesFollowupLadder::allKeys() and settingKeys(), since 5.18.107 K's and Q's switches and\n"
            "                   // texts (root docs/76 §T.4), and since 5.18.108 Part QF's two switches, three YES settings and the two\n"
            "                   // fact texts it rewords (root docs/77 §QF.15.3 QD12), in the four places — <data>/kyc_config.json\n",
            why="the lk mode's header (QD12)")
    doc.sub("        // 5.18.107 (root docs/76 §T.14): the pin's PluginConfig over the live files, as RBSW_PHP reads them — one tree, so\n"
            "        // that the pin's readers below (QuoteInPlay::on and ConnectionQuote::on reach TenantProfile, which requires\n"
            "        // ConfigVault beside itself) never meet a ConfigVault declared from the installed tree; bf29cbd's byte for byte\n",
            "        // 5.18.107 (root docs/76 §T.14): the pin's PluginConfig over the live files — one tree, so that the pin's readers\n"
            "        // below (FeeProducts::on and ::fullOn, QuoteInPlay::on and ConnectionQuote::on reach TenantProfile, which\n"
            "        // requires ConfigVault beside itself) never meet a ConfigVault declared from the installed tree; 771a3c1's byte\n"
            "        // for byte (asserted by the derivation; root docs/77 §QF.15.3 QD10)\n",
            why="lk: the one-tree comment re-pointed to 771a3c1 (RBSW_PHP retires with the drain, QD15)")
    s0 = "        // 5.18.107 (root docs/76 §T.4): NS-G1 and NS-B1 — K's, Q's and W.1's switches judged where their readers read them\n"
    e0 = "        echo 'keys=', count($L['all']), ' settings=', count($L['settings']), ' file=', $n['k'], ' store=', $n['s'],\n"
    i, j = doc.t.find(s0), doc.t.find(e0)
    old = doc.t[i:j] if 0 <= i < j else ""
    if doc.t.count(s0) != 1 or doc.t.count(e0) != 1 or \
            old.count("$NS = ['quoted_no_prices_enabled', 'connection_quote_enabled', 'ai_burst_merge_enabled'];") != 1 \
            or old.count("$nss = $nsOn($doc, ['s']);") != 1 or "        echo " in old:
        raise SystemExit("PART NS: the lk mode's NS block is not the one 5.18.107 left")
    doc.between(s0, e0, LK_PHP_NS + e0, keep_ends=False, why="QD10: the lk mode judges the two QF switches in p, d, k and s")
    doc.sub("             ' extra=', count($X), ' ns=', $ns === [] ? '-' : implode(',', $ns), ' nss=', $nss === [] ? '-' : implode(',', $nss),\n",
            "             ' extra=', count($X), ' ns=', $ns === [] ? '-' : implode(',', $ns), ' nsf=', $nsf === [] ? '-' : implode(',', $nsf),\n",
            why="the lk mode prints nsf= (K, Q, W.1 as found) where nss= was")

    # ── the copies' keep list (QD13) ──
    doc.sub(CONF_OLD, CONF_NEW, why="QD13: copies read as live — the two QF switches, K's and Q's")

    # ── the LK block's comments; lk_read on the pin alone (TD8, its reason re-pointed) ──
    doc.lines_between("# The ladder's keys — the pin's SalesFollowupLadder::allKeys() and settingKeys(), read through the pin's code alone",
                      "# as settings — read read-only in the four places: <data>/kyc_config.json (k), its",
        "# The ladder's keys — the pin's SalesFollowupLadder::allKeys() and settingKeys(), read through the pin's code alone\n"
        "# (P3B_PIN; lk=nopin without it): the lk mode loads the pin's own readers — FeeProducts among them, which the installed\n"
        "# 5.18.107 tree lacks before the copy and after a rollback — so every LK reading in every mode reads one tree (root\n"
        "# docs/76 §T.4, TD8; root docs/77 §QF.15.3 QD10) — and since 5.18.107 K's and Q's switches and texts beside them, since\n"
        "# 5.18.108 Part QF's two switches, its three YES settings, ai_fact_kit_taxes and ai_fact_prices (QD12), as settings —\n"
        "# read read-only in the four places: <data>/kyc_config.json (k), its", why="LK's comment: TD8's reason for 5.18.108")
    doc.sub("# lk_read — one LK reading of the live places (QF_PHP lk, through the pin's ladder alone — lk=nopin where the pin's code\n"
            "# is not copied: 5.18.107's ladder differs from bf29cbd's, root docs/76 §T.4, TD8 — never the installed one), its key put\n",
            "# lk_read — one LK reading of the live places (QF_PHP lk, through the pin's code alone — lk=nopin where the pin's code\n"
            "# is not copied: the lk mode loads the pin's FeeProducts, which the installed 5.18.107 tree lacks; root docs/76 §T.4,\n"
            "# TD8; root docs/77 §QF.15.3 QD10 — never the installed one), its key put\n",
            why="lk_read's comment: TD8's reason for 5.18.108")
    doc.sub("  [ -n \"${P3B_PIN:-}\" ] || { printf 'lk=nopin'; return 1; }   # 5.18.107 (TD8): one ladder, the pin's, in every mode\n",
            "  [ -n \"${P3B_PIN:-}\" ] || { printf 'lk=nopin'; return 1; }   # 5.18.107 (TD8): one tree, the pin's, in every mode — since 5.18.108 its FeeProducts too\n",
            why="lk_read's nopin line")
    doc.sub("# gives the steps on, those skipped, the ledger, the count per place and every key where file and store disagree. Since\n"
            "# 5.18.107 K's, Q's or W.1's switch reading on is NS-G1's refusal, on this reading, right after it (ns_check; root docs/76\n"
            "# §T.4); 5.18.106's claim-switch refusal retired (TD1): the claim switches stay as the owner has them.\n",
            "# gives the steps on, those skipped, the ledger, the count per place and every key where file and store disagree. Since\n"
            "# 5.18.108 quote_fees_enabled or connection_quote_full_enabled reading on, in any of the four places, is NS-G1's\n"
            "# refusal, on this reading, right after it (ns_check; root docs/77 §QF.15.3 QD10); K's, Q's and W.1's switches are\n"
            "# reported as found, as the claim switches have been since 5.18.107 (TD1).\n",
            why="LK-G1's comment names NS-G1's two switches")
    doc.sub("# replaces 5.18.104's qf_clear_and_baseline and runs no tool): LK-B1 — the same reading as LK-G1, judged first by NS-B1\n"
            "# (5.18.107, root docs/76 §T.4: K's, Q's and W.1's switches off where their readers read them), then required equal to LK-G1's key\n",
            "# replaces 5.18.104's qf_clear_and_baseline and runs no tool): LK-B1 — the same reading as LK-G1, judged first by NS-B1\n"
            "# (5.18.108, root docs/77 §QF.15.3 QD10: quote_fees_enabled and connection_quote_full_enabled off in the four places\n"
            "# their readers read), then required equal to LK-G1's key\n",
            why="LK-B1's comment names NS-B1's two switches")

    # ── 5.18.107's NS block → 5.18.108's ──
    s = doc.t.find("# ── 5.18.107: K's, Q's and W.1's switches must be off at the deploy (NS-G1, NS-B1; root docs/76 §T.4, §K) ──")
    e = doc.t.find("# lk_stage_a SUB — stage A's readings for QF-CA5 and LK-ON, through the PIN's tool on SUB, QF-G1's copy (the tool is\n")
    old = doc.t[s:e] if 0 <= s < e else ""
    if old.count("ns_check() {") != 1 or old.count("ns_say() {") != 1 or "lk_stage_a()" in old or \
            old.count("K, then Q with v10, then W.1 (root docs/76 §K)") != 1:
        raise SystemExit("PART NS: the NS block is not the one 5.18.107 left")
    doc.t = doc.t[:s] + NS_BLOCK + doc.t[e:]
    doc.log.append(("NS-G1/NS-B1: K, Q, W.1 → the two QF switches in four places", 1))
    doc.must(NS_BLOCK, 1, why="the NS block as written")
    doc.sub("  ns_check NS-G1 \"$LK_G1\"   # NS-G1 — K's, Q's and W.1's switches off where their readers read them, on LK-G1's reading (root docs/76 §T.4): a refusal stops here, nothing changed\n",
            "  ns_check NS-G1 \"$LK_G1\"   # NS-G1 — quote_fees_enabled and connection_quote_full_enabled off in the four places their readers read, on LK-G1's reading (root docs/77 §QF.15.3 QD10): a refusal stops here, nothing changed\n",
            why="NS-G1's call line")
    doc.sub("  ns_check NS-B1 \"$o\"   # NS-B1 — the same on this reading, before it is compared with LK-G1's (root docs/76 §T.4): a refusal stops here, nothing copied\n",
            "  ns_check NS-B1 \"$o\"   # NS-B1 — the same on this reading, before it is compared with LK-G1's (root docs/77 §QF.15.3 QD10): a refusal stops here, nothing copied\n",
            why="NS-B1's call line")

    # ── the one-tree rule (root docs/76 §T.14), re-pointed to 771a3c1 ──
    for f in ("lib/PluginConfig.php", "lib/ConfigVault.php", "lib/SecureFile.php", "lib/StoreInterface.php",
              "lib/JsonStore.php", "lib/SqliteStore.php", "lib/StaffJobsGate.php", "lib/TenantProfile.php"):
        if not same(f):
            raise SystemExit(f"PART NS: {f} differs between 771a3c1 and the pin — the pin's PluginConfig would not read as the installed one")
    req = sorted(set(re.findall(r"require_once __DIR__ \. '/([A-Za-z]+\.php)'", pc)))
    if req != ["ConfigVault.php", "JsonStore.php", "SqliteStore.php", "StoreInterface.php"]:
        raise SystemExit(f"PART NS: the pin's PluginConfig requires {req}, not the four this check holds equal")
    if "require_once __DIR__ . '/SecureFile.php';" not in show(pin, "lib/ConfigVault.php"):
        raise SystemExit("PART NS: the pin's ConfigVault no longer requires SecureFile as this check holds")
    if sorted(set(re.findall(r"require_once __DIR__ \. '/([A-Za-z]+\.php)'", fp))) != ["ShopCatalogue.php", "StaffJobsGate.php"]:
        raise SystemExit("PART NS: the pin's FeeProducts requires other files than StaffJobsGate and ShopCatalogue")
    php = doc.t[doc.t.index('QF_PHP="$(cat <<\'PHP\'\n'):]
    php = php[:php.index("\nPHP\n")]
    if re.search(r"require(_once)?\s*\(?\s*\$live\b", php):
        raise SystemExit("PART NS: QF_PHP still requires code from the installed tree ($live)")

    # ── results ──
    doc.must('ns_check NS-G1 "$LK_G1"', 1)
    doc.must('ns_check NS-B1 "$o"', 1)
    doc.must("        $NS = ['quote_fees_enabled', 'connection_quote_full_enabled'];\n", 1)
    doc.must("' nsf=', $nsf === [] ? '-' : implode(',', $nsf),", 1)
    doc.must("'" + "', '".join(KEEP_ADD) + "'];\n", 1)
    for s in ("$NS = ['quoted_no_prices_enabled', 'connection_quote_enabled', 'ai_burst_merge_enabled'];", "nss=", "$nss",
              "K, then Q with v10, then W.1 (root docs/76 §K)", "no reader reads the store row for these keys",
              "092 creates the list empty", "none acts while its switch is off",
              "5.18.107 changes lib/SalesFollowupLadder.php (two W settings)", "5.18.107's ladder differs from bf29cbd's",
              "K's, Q's and W.1's switches must be off at the deploy", "THE SWITCH RULE'S POSITIVE CONTROL DID NOT HOLD",
              "an in-memory '1' for each of quoted_no_prices_enabled, connection_quote_enabled and ai_burst_merge_enabled",
              "The drain's wa_human_cooldown_minutes", "compared on the copy with v9's recorded prefix",
              "K's, Q's or W.1's switch reading on is NS-G1's refusal", "K's, Q's and W.1's switches off where their readers read them",
              "one ladder, the pin's, in every mode", "as RBSW_PHP reads them", "$NS[2]"):
        doc.mustnot(s, why="5.18.107's NS wording, replaced for 5.18.108")
