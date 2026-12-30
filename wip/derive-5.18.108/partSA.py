# Part SA — the readings before the deploy and the archived plans, for 5.18.108 (root docs/77 §QF.15.3 QD15, QD17, QD18,
# QD19, QD34). Carried from wip/derive-5.18.107/partSA.py (root docs/76 §T.5), whose edits are spent — they retired
# 5.18.106's UJ machinery and put SA, stage A's notes, in its place; what is reused is its structure and its Git
# assertions, re-pointed (wip/derive-5.18.108/MAP.md, partSA):
#   QD15 the burst marks' note, sa_bd and BD_A (the stage-A drain counts and their state-file line) retire: 5.18.108 rolls
#        back to 771a3c1, whose burst code is the same — lib/BurstMerge.php and tools/sales_followup.php are asserted
#        byte for byte at 771a3c1 and the pin, and the worker's diff touches no burst line. partR retires rb_drain and the
#        readings that called sa_bd, and V1's BD_A clause; the header's two BD_A mentions are partH's (asserted to be the
#        only ones left, with V1's two and rb_drain's three sa_bd lines).
#   QD17 the settings-text note stays, re-pointed to v10 (SA_TXT_V10: its sha256 prefix read off
#        scripts/assistant-text-v10.sh and asserted equal to the design's), a plain note. partR's rb_pre reads the same
#        mode: its two lines are re-pointed here from SA_TXT_V9 so that no undefined name survives under set -u; their
#        words (v9 → v10, "nothing to restore") are partR's.
#   QD18 the archived plans at stage A, from the uCRM catalogue reading's own rows: QL-G1's raw read of
#        service-plans?limit=500 through the plugin's own client (QO_PHP remote, kind a) keeps those rows — id, name and
#        the archived and isActive flags as returned, nothing else — in a 0600 file in the run's folder (sarows=), with no
#        request of its own, so Q-G4's, QL-G1's and Q-CA3's request accounting is unchanged. SA notes how many read
#        archived exactly true, their ids and how many of them the assistant lists today; any other form of the flag in
#        capitals; and SA-G1 refuses, in capitals, by id and never the name, an archived plan whose name is one Part Q's
#        catalogue gives a kit — the pin's assets/shop/catalogue.json from Git (P3B_PIN carries no assets/), its kits
#        with an option, matched by ShopCatalogue::nameKey as ConnectionQuote matches a kit's plan, the kits' plans read
#        as its positive control (SA_KITS, from Git). After the copy SA-CA1 reads the same rows through the INSTALLED
#        FeeProducts::split and PublicPriceFeed::build (with the data folder) on a fresh copy: each must leave out exactly
#        those ids, a planted archived true row left out (the positive control) and a planted archived 1 kept (the
#        negative one); --after-only says the deploy run judged it (QD8's form). QD34: the texts name the feed's
#        10-minute cache (public_prices_cache.json; browsers max-age=300) and the assistant's 60-second catalogue cache.
#   QD19 QF-N5 reports slow_jobs and the largest cycle only with their positive control, a [master] line read
#        (master_lines=); otherwise NOT-ESTABLISHED. Its durations= half stays.
#   Retired with their reasons (MAP partSA "Retires"; the design is silent): the wa_no_ai note (092 applied since 30 Nov —
#   "absent" would be an anomaly, never a first deploy) and the OFFICE_LOCATION note (W.3 live since 30 Nov), with the
#   KnowledgeBase require and their Git assertions; the `first` flag keyed on MG_G1. The copies' keep list (the conf
#   mode's $n1, its comment included) is partNS's (QD13); this part asserts what it keeps for SA.
import re, json
from d108lib import git

KIT_OPTIONS = ["standard", "mini"]   # ConnectionQuote::OPTIONS at the pin (asserted)
ROWS_F = "$CIH_BASE/sa-plans.json"   # the rows' file in the run's folder (container /tmp), written by QO_PHP remote at stage A

SA_MODES = r"""    case 'sa':     // sa ROOT DIR V10 [ROWS CATROOT] — 5.18.107 (root docs/76 §T.5); 5.18.108 (root docs/77 §QF.15.3 QD17, QD18):
                   // stage A's notes on DIR's copy, opened read-only, through ROOT's code (the pin's, P3B_PIN's copy): the
                   // settings text bot_custom_instructions, trimmed, its sha256 prefix compared with V10 (the recorded v10)
                   // — v10, other, empty or unset, never the text and never a hash — in the workers' view (PluginConfig::
                   // read, txt=) and the copy's store row (txtrow=); StaffJobsGate::applies on the workers' view (ug=). Given
                   // ROWS — the uCRM service plans QL-G1's raw read of service-plans?limit=500 kept through the plugin's own
                   // client (qo_run a): each row's id, name and archived and isActive flags as uCRM returned them — the
                   // archived plans: arch=read, rows=, true= and trueids= (archived exactly true), listed= (of them, those
                   // getProducts keeps: isActive not false), other= and otherids= (archived present, neither true nor
                   // false), noflag= (no archived flag), kitn= (the distinct plans of CATROOT's catalogue kits with an
                   // option, through ROOT's ShopCatalogue::load: the positive control) and kit= (the archived-true ids whose
                   // name is one of them by ShopCatalogue::nameKey, as ConnectionQuote matches a kit's plan; "-" for none).
                   // arch=notasked without ROWS, norows where its file is not there. Ids, counts and fixed words only.
        [$root, $dir, $v10, $rows, $cat] = [(string)($a[0] ?? ''), rtrim((string)($a[1] ?? ''), '/'), (string)($a[2] ?? ''), (string)($a[3] ?? ''), rtrim((string)($a[4] ?? ''), '/')];
        @ini_set('error_log', '/dev/null');   // a plugin class's own error_log() line never reaches the live PHP log
        foreach (['bootstrap_data', 'timezone', 'UtcClock', 'PluginConfig', 'TenantProfile', 'StaffJobsGate', 'ShopCatalogue'] as $l) require_once $root . '/lib/' . $l . '.php';
        if (!preg_match('/^[0-9a-f]{12}$/', $v10)) { echo '?v10'; exit(2); }
        $p = $ro($dir . '/plugin.sqlite3');
        $o = ['sa=read'];
        $txt = function ($v) use ($v10): string {
            if ($v === null) return 'unset';
            if (!is_scalar($v)) return 'other';
            $t = trim((string)$v);
            if ($t === '') return 'empty';
            return substr(hash('sha256', $t), 0, 12) === $v10 ? 'v10' : 'other';
        };
        try { $c = PluginConfig::read($root, $dir); $o[] = 'txt=' . $txt($c['bot_custom_instructions'] ?? null); $o[] = 'ug=' . (StaffJobsGate::applies($c, $dir) ? 1 : 0); }
        catch (Throwable $x) { $o[] = 'txt=?' . get_class($x); $o[] = 'ug=?'; }
        try { $r = $has($p, 'kyc_config') ? $storeRow($p) : null; $o[] = 'txtrow=' . ($r === null ? 'norow' : $txt($r['bot_custom_instructions'] ?? null)); }
        catch (Throwable $x) { $o[] = 'txtrow=?' . get_class($x); }
        if ($rows === '') $o[] = 'arch=notasked';
        elseif (!is_file($rows)) $o[] = 'arch=norows';
        else {
            try {
                $j = json_decode((string)@file_get_contents($rows), true);
                if (!is_array($j)) $o[] = 'arch=unreadable';
                else {
                    $kits = [];
                    foreach (ShopCatalogue::load($cat)['items'] as $it) {
                        $pn = trim((string)($it['plan'] ?? ''));
                        if (($it['kind'] ?? '') === 'kit' && in_array((string)($it['option'] ?? ''), ['__OPTS__'], true) && $pn !== '') $kits[ShopCatalogue::nameKey($pn)] = true;
                    }
                    $t = []; $li = 0; $ot = []; $nf = 0; $kh = [];
                    foreach ($j as $r) {
                        if (!is_array($r)) continue;
                        if (!array_key_exists('archived', $r)) { $nf++; continue; }
                        $id = (int)($r['id'] ?? 0);
                        if ($r['archived'] === true) {
                            $t[] = $id;
                            if (!(isset($r['isActive']) && !$r['isActive'])) $li++;
                            if (isset($kits[ShopCatalogue::nameKey(is_scalar($r['name'] ?? null) ? (string)$r['name'] : '')])) $kh[] = $id;
                        } elseif ($r['archived'] !== false) $ot[] = $id;
                    }
                    sort($t); sort($ot); sort($kh);
                    $o[] = 'arch=read'; $o[] = 'rows=' . count($j); $o[] = 'true=' . count($t); $o[] = 'trueids=' . ($t === [] ? '-' : implode(',', $t));
                    $o[] = 'listed=' . $li; $o[] = 'other=' . count($ot); $o[] = 'otherids=' . ($ot === [] ? '-' : implode(',', $ot));
                    $o[] = 'noflag=' . $nf; $o[] = 'kitn=' . count($kits); $o[] = 'kit=' . ($kh === [] ? '-' : implode(',', $kh));
                }
            } catch (Throwable $x) { $o[] = 'arch=?' . get_class($x); }
        }
        echo implode(' ', $o);
        break;

    case 'sx':     // sx ROOT DIR ROWS — 5.18.108 (root docs/77 §QF.15.3 QD18): SA-CA1 on DIR's fresh copy after the copy, through
                   // ROOT's code (the INSTALLED code, ICODE_R's copy), on stage A's own rows (ROWS — no uCRM request): each
                   // row kept with its id and its archived and isActive flags as uCRM returned them, its name replaced in
                   // memory by "p<id>" and its price by 1, so that the flags alone decide; two rows planted — id -1 archived
                   // true (the positive control: left out) and id -2 archived 1 (the negative one: kept). FeeProducts::split
                   // reads them as getProducts hands them over (DishNetTools::mapServicePlan, its _raw the row), and
                   // PublicPriceFeed::build with DIR as the data folder, over the workers' view of the copy's settings
                   // (PluginConfig::read) with quote_fees_enabled and connection_quote_full_enabled set aside in memory: the
                   // rule with no switch, alone. Prints sx=read ug= rows= split= feed= — the ids each left out, sorted,
                   // "-" for none — never a name or a price.
        [$root, $dir, $rows] = [(string)($a[0] ?? ''), rtrim((string)($a[1] ?? ''), '/'), (string)($a[2] ?? '')];
        @ini_set('error_log', '/dev/null');   // a plugin class's own error_log() line never reaches the live PHP log
        foreach (['bootstrap_data', 'timezone', 'UtcClock', 'PluginConfig', 'TenantProfile', 'StaffJobsGate', 'FeeProducts', 'PublicPriceFeed', 'DishNetTools'] as $l) require_once $root . '/lib/' . $l . '.php';
        $j = is_file($rows) ? json_decode((string)@file_get_contents($rows), true) : null;
        if (!is_array($j)) { echo 'sx=norows'; break; }
        $c = PluginConfig::read($root, $dir);
        unset($c['quote_fees_enabled'], $c['connection_quote_full_enabled']);
        $in = [];
        foreach ($j as $r) {
            if (!is_array($r)) continue;
            $id = (int)($r['id'] ?? 0); $x = ['id' => $id, 'name' => 'p' . $id, 'price' => 1];
            foreach (['archived', 'isActive'] as $f) if (array_key_exists($f, $r)) $x[$f] = $r[$f];
            $in[$id] = $x;
        }
        $in[-1] = ['id' => -1, 'name' => 'p-1', 'price' => 1, 'archived' => true];
        $in[-2] = ['id' => -2, 'name' => 'p-2', 'price' => 1, 'archived' => 1];
        $gone = function (array $kept) use ($in): string { $g = array_values(array_diff(array_keys($in), $kept)); sort($g); return $g === [] ? '-' : implode(',', $g); };
        $o = ['sx=read', 'ug=' . (FeeProducts::uganda($c, $dir) ? 1 : 0), 'rows=' . count($j)];
        try {
            $pl = []; foreach ($in as $x) $pl[] = DishNetTools::mapServicePlan($x);
            $d = FeeProducts::split(['products' => $pl], $c, $dir, $root);
            $k = []; foreach ((array)($d['products'] ?? []) as $x) if (is_array($x)) $k[] = (int)($x['id'] ?? 0);
            $o[] = 'split=' . $gone($k);
        } catch (Throwable $e) { $o[] = 'split=?' . get_class($e); }
        try {
            $fd = PublicPriceFeed::build(array_values($in), [], $c, $dir);
            $k = []; foreach ((array)($fd['plans'] ?? []) as $x) if (is_array($x) && preg_match('/^p(-?[0-9]+)$/', (string)($x['name'] ?? ''), $m)) $k[] = (int)$m[1];
            $o[] = 'feed=' . $gone($k);
        } catch (Throwable $e) { $o[] = 'feed=?' . get_class($e); }
        echo implode(' ', $o);
        break;

"""

SA_BLOCK = r"""# ── 5.18.108: stage A's notes and the archived plans (SA, SA-G1; root docs/77 §QF.15.3 QD15, QD17, QD18, QD34) ──────────
# Read-only, at stage A (a deploy and --check), on QF-G1's copy through the PIN's code (P3B_PIN); notes — counts, ids and
# fixed words, never a name, a price or a text — and one refusal, SA-G1. 5.18.107's notes on wa_no_ai, the burst marks
# still waiting (no drain before a rollback, QD15 — 771a3c1 runs the same burst code) and OFFICE_LOCATION retired:
# 092 and W.3 are live since 30 Nov. What SA notes:
#   - the settings text: bot_custom_instructions, trimmed, its sha256 prefix against v10's recorded one (SA_TXT_V10,
#     QD17) — v10 or not v10, in the workers' view and the store row, never the text and never a hash; a plain note;
#   - StaffJobsGate::applies as the workers read it (PluginConfig::read), the gate every 5.18.108 part needs, the
#     archived plans' skip among them — false is a note in capitals;
#   - the uCRM service plans read archived (QD18), from QL-G1's own raw read of service-plans?limit=500 through the
#     plugin's own client — qo_run a keeps those rows (id, name and the two flags) in the run's folder, with no request
#     of their own: how many read archived exactly true, their ids and how many of them the assistant lists today
#     (5.18.107 leaves out only isActive false). From the copy, on Uganda, with no switch, 5.18.108 leaves them out of
#     the assistant's plan list (after its 60-second catalogue cache) and of the public price feed, which the website
#     reads up to 10 minutes later (public_prices_cache.json; browsers max-age=300; QD34). Any other form of the flag
#     (present, neither true nor false) is a note in capitals: only true counts, as in the staff forms;
#   - SA-G1: a plan read archived exactly true whose name is one Part Q's catalogue gives a kit is NO-GO, by id, never
#     by name, until the owner decides — from the copy Part Q would refuse on every turn. The catalogue is the pin's
#     assets/shop/catalogue.json, from Git (P3B_PIN carries no assets/), its kits with an option, their plans matched by
#     ShopCatalogue::nameKey as ConnectionQuote matches them; its control, the kits' plans read (SA_KITS, from Git).
#     Where the control does not hold while a plan reads archived true, SA-G1 refuses too (NOT ESTABLISHED). Where the
#     rows were not read at all, a note in capitals: N-QF13 (scripts/part-e-readings.sh) reads them before the deploy.
# After the copy SA-CA1 (sa_after, stage R) reads the same rows through the INSTALLED code. The rows' file goes with the
# run's folder (cih_done, and the trap).
SA_TXT_V10="__V10__"; SA_KITS=__KITS__; SA_ROWS_F=""; SA_ARCH=""; SA_ARCH_N=""
# sa_stage SUB — stage A (a deploy and --check), on QF-G1's copy (SUB) through the pin's code: SA's notes, and SA-G1 (a
# refusal: nothing changed). Sets SA_ROWS_F (the rows' file, for SA-CA1), SA_ARCH (the ids read archived exactly true,
# "-" for none) and SA_ARCH_N, or leaves them empty where the rows were not read.
sa_stage() {
  local o s r
  SA_ROWS_F=""; SA_ARCH=""; SA_ARCH_N=""
  git -C "$REPO" show "$EXPECTED_PLUGIN_COMMIT:$PLUGIN/assets/shop/catalogue.json" 2>/dev/null \
    | docker exec -i -u "$DB_OWNER" "$CONTAINER" sh -c 'mkdir -p "$1/assets/shop" && cat > "$1/assets/shop/catalogue.json"' _ "$1/sacat" >/dev/null 2>&1
  o="$(qf_php sa "$1/code" "$1" "$SA_TXT_V10" "__ROWS__" "$1/sacat")"
  case "$o" in
    "sa=read "*)
      s="$(kv "$o" txt)"; r="$(kv "$o" txtrow)"
      note "SA the settings text (bot_custom_instructions, trimmed; never the text, never a hash): $( case "$s" in v10) echo "v10 as the workers read it — its sha256 prefix is the recorded $SA_TXT_V10" ;; other) echo "not v10 as the workers read it — its sha256 prefix is not the recorded $SA_TXT_V10" ;; empty) echo "empty as the workers read it — not v10" ;; unset) echo "not set as the workers read it — not v10" ;; *) echo "not read ($s) — NOT ESTABLISHED" ;; esac ); the store row: $( case "$r" in v10) echo "v10" ;; other) echo "not v10" ;; empty) echo "empty" ;; unset) echo "not set" ;; norow) echo "no row" ;; *) echo "not read ($r)" ;; esac ). v10 is $BASELINE_VERSION's own, and $EXPECTED_VERSION's full layout relies on its deferral to the code-built QUOTATION block — a note (root docs/77 §QF.15.3 QD17)"
      case "$(kv "$o" ug)" in
        1) note "SA StaffJobsGate::applies reads Uganda as the workers read it (PluginConfig::read) — the gate every $EXPECTED_VERSION part needs, the archived plans' skip among them" ;;
        0) note "SA STAFFJOBSGATE::APPLIES IS FALSE ON THIS BOOK'S SETTINGS, AS THE WORKERS READ THEM — EVERY $EXPECTED_VERSION PART IS GATED ON IT, THE ARCHIVED PLANS' SKIP AMONG THEM: NONE OF THEM ACTS ON THIS SERVER WHILE IT READS FALSE" ;;
        *) note "SA StaffJobsGate::applies could not be read on the copy — NOT ESTABLISHED" ;;
      esac
      sa_arch "$o" ;;
    *) note "SA THE SETTINGS TEXT, STAFFJOBSGATE AND THE ARCHIVED PLANS COULD NOT BE READ ON THE COPY ($(printf '%s' "${o:-no answer}" | tr -c 'A-Za-z0-9_=:.,?-' '_' | cut -c1-80)) — NOT ESTABLISHED, SA-G1 TOO: N-QF13 (scripts/part-e-readings.sh, read-only) SAYS WHICH PLANS READ archived EXACTLY true; SA-CA1 judges nothing after the copy" ;;
  esac
  return 0
}
# sa_arch LINE — the archived plans' notes and SA-G1, on the sa mode's line (root docs/77 §QF.15.3 QD18, QD34)
sa_arch() {
  local o="$1" a t ids li ot nf kn k rows
  a="$(kv "$o" arch)"
  if [ "$a" != "read" ]; then
    note "SA THE uCRM SERVICE PLANS' archived FLAGS WERE NOT READ AT STAGE A ($( case "$a" in norows) echo "QL-G1's raw read of service-plans?limit=500 through the plugin's own client kept no rows: no quoting organization in force, or that client read nothing" ;; notasked) echo "not asked" ;; unreadable) echo "the rows kept are not a list" ;; *) echo "${a:-not read}" ;; esac )) — NOT ESTABLISHED, SA-G1 TOO: N-QF13 (scripts/part-e-readings.sh, read-only) SAYS WHICH PLANS READ archived EXACTLY true, BEFORE THE DEPLOY (root docs/77 §QF.16, before the deploy, step 1); SA-CA1 judges nothing after the copy"
    return 0
  fi
  rows="$(kv "$o" rows)"; t="$(kv "$o" true)"; ids="$(kv "$o" trueids)"; li="$(kv "$o" listed)"; ot="$(kv "$o" other)"; nf="$(kv "$o" noflag)"; kn="$(kv "$o" kitn)"; k="$(kv "$o" kit)"
  case "$t" in ''|*[!0-9]*) note "SA the archived plans' counts could not be read ($(printf '%s' "${o#* arch=}" | cut -c1-80)) — NOT ESTABLISHED"; return 0 ;; esac
  SA_ROWS_F="__ROWS__"; SA_ARCH="$ids"; SA_ARCH_N="$t"
  if [ "$t" = "0" ]; then note "SA the uCRM service plans, as QL-G1 read them once through the plugin's own client (service-plans?limit=500; no request of SA's own): $rows, none archived exactly true$( [ "${nf:-0}" = "0" ] || echo "; $nf with no archived flag at all") — $EXPECTED_VERSION's skip of archived plans (on Uganda, from the copy, with no switch) leaves none out (root docs/77 §QF.15.3 QD18)"
  else note "SA the uCRM service plans, as QL-G1 read them once through the plugin's own client (service-plans?limit=500; no request of SA's own): $rows, $t archived exactly true (ids $ids), $li of them in the assistant's plan list today ($BASELINE_VERSION leaves out only isActive false)$( [ "${nf:-0}" = "0" ] || echo "; $nf with no archived flag at all") — from the copy, on Uganda, with no switch, $EXPECTED_VERSION leaves every one out of the assistant's plan list (after its 60-second catalogue cache) and of the public price feed, which the website reads up to 10 minutes later (public_prices_cache.json; browsers max-age=300) (root docs/77 §QF.12, §QF.15.3 QD18, QD34); SA-CA1 reads the installed code on these rows after the copy"; fi
  [ "${ot:-0}" = "0" ] || note "SA $ot uCRM SERVICE PLAN(S) CARRY archived IN A FORM OTHER THAN true OR false (IDS $(kv "$o" otherids)): $EXPECTED_VERSION LEAVES OUT ONLY archived EXACTLY true, AS THE STAFF FORMS DO, SO THESE STAY IN THE ASSISTANT'S PLAN LIST AND THE PUBLIC FEED — THE OWNER DECIDES BEFORE THE SWITCH-ON'S PLAN STEP (root docs/77 §QF.16, before the deploy, step 1)"
  if [ "$t" = "0" ]; then ok "SA-G1 no uCRM service plan reads archived exactly true — the plans Part Q's catalogue gives its kits stay in the assistant's list after the copy"; return 0; fi
  [ "$kn" = "$SA_KITS" ] || stop "NO-GO (SA-G1): NOT ESTABLISHED — $t uCRM SERVICE PLAN(S) READ archived EXACTLY true (IDS $ids), AND PART Q'S CATALOGUE COULD NOT BE READ TO SAY WHETHER ONE OF THEM IS A KIT'S PLAN (its kits' plans read: ${kn:-none}, $SA_KITS expected — the pin's assets/shop/catalogue.json, from Git). FROM THE COPY AN ARCHIVED KIT PLAN WOULD MAKE PART Q REFUSE ON EVERY TURN. Nothing was changed. Send the log file"
  [ "$k" = "-" ] || stop "NO-GO (SA-G1): THE uCRM SERVICE PLAN(S) #$(printf '%s' "$k" | sed 's/,/, #/g') READ archived EXACTLY true AND CARRY THE NAME OF A PLAN PART Q'S CATALOGUE GIVES A KIT — FROM THE COPY, ON UGANDA, $EXPECTED_VERSION LEAVES THEM OUT OF THE ASSISTANT'S PLAN LIST, SO PART Q'S QUOTATION WOULD REFUSE ON EVERY TURN. THE DEPLOY WAITS FOR THE OWNER'S DECISION (root docs/77 §QF.15.3 QD18; §QF.16, before the deploy, step 1). By id, never the name. Nothing was changed. Send the log file"
  ok "SA-G1 none of the $t plan(s) read archived exactly true is a plan Part Q's catalogue gives a kit (its $SA_KITS kits' plans, from the pin's catalogue, matched as ConnectionQuote matches them) — Part Q's quotation keeps its plans after the copy"
  return 0
}
# sa_after INST_ROOT — SA-CA1, after the copy (stage R; root docs/77 §QF.15.3 QD18, QD34): on a fresh copy, through the
# INSTALLED code (ICODE_R), stage A's own rows (SA_ROWS_F — no uCRM request after the copy): FeeProducts::split (the
# assistant's plan list) and PublicPriceFeed::build with the data folder (the public price feed) must each leave out
# exactly the ids stage A read archived exactly true (SA_ARCH), a planted archived true row (-1) left out — the positive
# control — and a planted archived 1 (-2) kept, the negative one. The deploy run only: --after-only keeps no rows and
# reads none (VN-CA4's and OF-CA3's form, root docs/77 §QF.15.3 QD8). Reports; never stops.
sa_after() {
  local inst="$1" sub o w s f g x
  if [ "$MODE" = "after" ]; then note "SA-CA1 judges the archived plans' skip in the deploy run, on stage A's own rows of the uCRM service plans — no uCRM request of its own; --after-only reads none. The website reads the change up to 10 minutes after the copy (public_prices_cache.json; browsers max-age=300; root docs/77 §QF.15.3 QD34)"; return 0; fi
  case "${SA_ARCH:-}" in ''|*[!0-9,-]*) note "SA-CA1 not judged: stage A read no uCRM service plans' archived flags (SA above) — N-QF13 (scripts/part-e-readings.sh, read-only) reads them"; return 0 ;; esac
  cih_main || true   # the run's folder, made in this shell before the reading on a copy below, which runs in $( … ) (DS3-fix1)
  [ -n "$inst" ] || { bad "SA-CA1 no copy of the installed code to read with — the archived plans' skip is not judged"; return 0; }
  sub="$(qf_copy sx "$inst")" || { bad "SA-CA1 a copy of the book could not be made — ${sub:-?}; the archived plans' skip is not judged"; return 0; }
  o="$(qf_php sx "$sub/code" "$sub" "$SA_ROWS_F")"; cih_drop "$sub"
  case "$o" in "sx=read "*) ;; *) bad "SA-CA1 the installed FeeProducts::split and PublicPriceFeed::build could not be read on a fresh copy over stage A's rows ($(printf '%s' "${o:-no answer}" | tr -c 'A-Za-z0-9_=:.,?-' '_' | cut -c1-80))"; return 0 ;; esac
  w="-1"; [ "$SA_ARCH" = "-" ] || w="-1,$SA_ARCH"
  s="$(kv "$o" split)"; f="$(kv "$o" feed)"; g="$(kv "$o" ug)"
  for x in "$s" "$f"; do
    case ",$x," in *,-1,*) ;; *) bad "SA-CA1 the control did not hold: the planted row read archived true was not left out (the assistant's list left out ${s:-?}, the feed ${f:-?}; StaffJobsGate $( [ "$g" = "1" ] && echo "reads Uganda" || echo "does not read Uganda" ) on the copy) — the skip is not established"; return 0 ;; esac
    case ",$x," in *,-2,*) bad "SA-CA1 the control did not hold: the planted row read archived 1 was left out (the assistant's list left out $s, the feed $f) — only true may count"; return 0 ;; esac
  done
  if [ "$s" = "$w" ] && [ "$f" = "$w" ]; then ok "SA-CA1 on stage A's own rows of the uCRM service plans ($(kv "$o" rows) — no uCRM request after the copy), on a fresh copy through the INSTALLED code: FeeProducts::split (the assistant's plan list) and PublicPriceFeed::build with the data folder (the public price feed) each leave out exactly the ${SA_ARCH_N:-?} plan(s) stage A read archived exactly true$( [ "$SA_ARCH" = "-" ] || echo " (ids $SA_ARCH)") and keep every other; the planted archived true row left out by both and the planted archived 1 kept by both (the controls). The assistant's list follows after its 60-second catalogue cache; the website up to 10 minutes after the copy (public_prices_cache.json; browsers max-age=300; root docs/77 §QF.15.3 QD18, QD34)"
  else bad "SA-CA1 the installed code does not leave out exactly the plans stage A read archived exactly true ($SA_ARCH, beside the planted control -1): the assistant's list left out $s, the public feed $f"; fi
  return 0
}
"""

ME_HEAD = "# ── 5.18.107: master's own record after the copy (ME-CA1, ME-CA2; root docs/76 §T.6, §W.7) ──"
SA_HEAD_107 = "# ── 5.18.107: stage A's notes (SA; root docs/76 §T.5) ──"

N5_OLD = """    case 'n5':     // n5 DIR MASTERLOG — QF-N5: master_schedule.json's last duration_ms per job; the master log's largest cycle and SLOW JOB lines
        [$dir, $log] = $a;
        $p = $ro($dir . '/plugin.sqlite3');
        $ms = $flat($p, 'master_schedule.json'); $d = [];
        if (is_array($ms)) foreach ($ms as $j => $e) if (is_array($e) && isset($e['duration_ms'])) $d[] = preg_replace('/[^a-z0-9_]/', '', (string)$j) . ':' . (int)$e['duration_ms'];
        $rem = is_array($ms) && isset($ms['customer_reminders']['last_run']) ? gmdate('Y-m-d\\TH:i\\Z', (int)$ms['customer_reminders']['last_run']) : '-';
        $max = -1; $slow = 0; $lr = 'unreadable';
        if (is_file($log) && is_readable($log)) {
            $lr = 'read';
            foreach (@file($log) ?: [] as $l) {
                if (preg_match('/Cycle complete in ([0-9.]+)\\s*s/', $l, $m)) $max = max($max, (float)$m[1]);
                if (strpos($l, 'SLOW JOB') !== false) $slow++;
            }
        }
        echo 'durations=', $d === [] ? '-' : implode(',', $d), ' reminders_last_run=', $rem, ' log=', $lr, ' max_cycle_s=', $max < 0 ? 'NOT-ESTABLISHED' : $max, ' slow_jobs=', $lr === 'read' ? $slow : 'NOT-ESTABLISHED';
"""
N5_NEW = """    case 'n5':     // n5 DIR MASTERLOG — QF-N5: master_schedule.json's last duration_ms per job; the master log's largest cycle and SLOW JOB lines,
                   // since 5.18.108 (root docs/77 §QF.15.3 QD19) only with their positive control, a [master] line read
                   // (master_lines=): master_log() only echoes, so plugin.log may hold none of master's lines, and a count
                   // over a log that holds none judges nothing — then both read NOT-ESTABLISHED; and only master's own
                   // lines are counted (the 30 Nov reading counted a line in another's form)
        [$dir, $log] = $a;
        $p = $ro($dir . '/plugin.sqlite3');
        $ms = $flat($p, 'master_schedule.json'); $d = [];
        if (is_array($ms)) foreach ($ms as $j => $e) if (is_array($e) && isset($e['duration_ms'])) $d[] = preg_replace('/[^a-z0-9_]/', '', (string)$j) . ':' . (int)$e['duration_ms'];
        $rem = is_array($ms) && isset($ms['customer_reminders']['last_run']) ? gmdate('Y-m-d\\TH:i\\Z', (int)$ms['customer_reminders']['last_run']) : '-';
        $max = -1; $slow = 0; $ml = 0; $lr = 'unreadable';
        if (is_file($log) && is_readable($log)) {
            $lr = 'read';
            foreach (@file($log) ?: [] as $l) {
                if (strpos($l, '] [master] ') === false) continue;   // only master_log()'s own form, [date] [master] message,
                $ml++;                                                  // counts: a cycle or SLOW JOB line in another's form is not master's
                if (preg_match('/Cycle complete in ([0-9.]+)\\s*s/', $l, $m)) $max = max($max, (float)$m[1]);
                if (strpos($l, 'SLOW JOB') !== false) $slow++;
            }
        }
        $est = $lr === 'read' && $ml > 0;
        echo 'durations=', $d === [] ? '-' : implode(',', $d), ' reminders_last_run=', $rem, ' log=', $lr, ' master_lines=', $lr === 'read' ? $ml : 'NOT-ESTABLISHED',
             ' max_cycle_s=', (!$est || $max < 0) ? 'NOT-ESTABLISHED' : $max, ' slow_jobs=', $est ? $slow : 'NOT-ESTABLISHED';
"""

QO_ROWS = r"""                                // 5.18.108 (root docs/77 §QF.15.3 QD18): the plugin's own client's service plans, kept for SA and SA-CA1 —
                                // these very rows, no request of their own (QL-G1's and Q-CA3's counts unchanged): each row's id, name
                                // and archived and isActive flags as uCRM returned them, nothing else, in a 0600 file in the run's
                                // folder (sarows=, stage A only), never printed
                                if ($ok2 === "s" && $nm === "plug" && (string)($A["sarows"] ?? "") !== "") {
                                    $sr = [];
                                    foreach ($rows as $row) {
                                        if (!is_array($row)) continue;
                                        $e = ["id" => $row["id"] ?? null, "name" => is_scalar($row["name"] ?? null) ? (string)$row["name"] : ""];
                                        foreach (["archived", "isActive"] as $fk) if (array_key_exists($fk, $row)) $e[$fk] = $row[$fk];
                                        $sr[] = $e;
                                    }
                                    $put((string)$A["sarows"], (string)json_encode($sr, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE));
                                    $sr = [];
                                }
"""


def _namekey(s):
    return re.sub(r"\s+", " ", s).strip().lower()   # ShopCatalogue::nameKey (asserted below), for the catalogue's ASCII names


def apply(doc, ctx):
    repo, pin, base, plugin, dev = ctx["repo"], ctx["pin_full"], ctx["base_full"], ctx["plugin"], ctx["dev"]

    def show(c, f):
        return git(repo, "show", f"{c}:{plugin}/{f}").decode()

    def same(f):
        return git(repo, "rev-parse", f"{base}:{plugin}/{f}") == git(repo, "rev-parse", f"{pin}:{plugin}/{f}")

    def once(text, s, what):
        if text.count(s) != 1:
            raise SystemExit(f"partSA: {what} is not as SA reads it, once: {s[:110]!r}")

    # ── QD17: v10's recorded prefix, read off the save script, the design's; v9 the source's ──
    m9 = re.findall(r'(?m)^SA_TXT_V9="([0-9a-f]{12})"; BD_A=""$', doc.t)
    if len(m9) != 1:
        raise SystemExit("partSA: the source's SA_TXT_V9 line is not there once")
    v10s = git(dev, "show", "HEAD:scripts/assistant-text-v10.sh").decode()
    m10 = re.findall(r'(?m)^V10="([0-9a-f]{64})"$', v10s)
    mv9 = re.findall(r'(?m)^V9="([0-9a-f]{64})"$', v10s)
    if len(m10) != 1 or len(mv9) != 1 or not mv9[0].startswith(m9[0]):
        raise SystemExit("partSA: scripts/assistant-text-v10.sh does not carry v10 over the source's v9")
    v10 = m10[0][:12]
    if git(dev, "show", "HEAD:docs/77-uganda-quotation-fields-5-18-108-design.md").decode().count(
            "**The settings-text reading stays, re-pointed to v10** (`" + v10 + "`") != 1:
        raise SystemExit(f"partSA: root docs/77 §QF.15.3 QD17 does not name v10 as {v10}")

    # ── QD15: the burst code is 771a3c1's — no drain, no BD_A ──
    for f in ("lib/BurstMerge.php", "tools/sales_followup.php"):
        if not same(f):
            raise SystemExit(f"partSA: {f} differs between 771a3c1 and the pin — QD15's no-drain would not hold")
    wd = git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/workers/AiReplyWorker.php").decode()
    hits = [l for l in wd.split("\n") if l[:1] in "+-" and not l.startswith(("+++", "---")) and re.search(r"burst", l, re.I)]
    if hits or show(base, "workers/AiReplyWorker.php").count("BurstMerge::") != show(pin, "workers/AiReplyWorker.php").count("BurstMerge::"):
        raise SystemExit(f"partSA: 5.18.108 changes the worker's burst code ({hits[:2]}) — QD15's no-drain would not hold")

    # ── what the sa and sx modes load and call, at the pin (the installed code after the copy is the pin's) ──
    for f in ["lib/StaffJobsGate.php", "lib/PluginConfig.php", "lib/TenantProfile.php", "lib/bootstrap_data.php",
              "lib/timezone.php", "lib/UtcClock.php", "lib/ShopCatalogue.php", "lib/FeeProducts.php",
              "lib/PublicPriceFeed.php", "lib/DishNetTools.php"]:
        git(repo, "cat-file", "-e", f"{pin}:{plugin}/{f}")
    once(show(pin, "lib/PluginConfig.php"), "public static function read(string $pluginRoot, string $dataDir): array", "PluginConfig::read")
    fp = show(pin, "lib/FeeProducts.php")
    for s in ("public static function split(array $data, array $config, ?string $dataDir, string $pluginRoot = ''): array",
              "public static function uganda(array $config, ?string $dataDir): bool",
              "        if (!self::uganda($config, $dataDir)) return $data;",
              "                    && $p['_raw']['archived'] === true) {",
              "        if (!self::truthy($config['quote_fees_enabled'] ?? null)) return $data;"):
        once(fp, s, "FeeProducts::split")
    if not fp.index("&& $p['_raw']['archived'] === true) {") < fp.index("if (!self::truthy($config['quote_fees_enabled'] ?? null)) return $data;"):
        raise SystemExit("partSA: FeeProducts::split's archived skip is not before its quote_fees_enabled return — not switchless")
    pf = show(pin, "lib/PublicPriceFeed.php")
    for s in ("public static function build(array $servicePlans, array $products, array $config, ?string $dataDir = null): array",
              "            $ugFeed = FeeProducts::uganda($config, $dataDir);",
              "            $feesFeed = $ugFeed && FeeProducts::on($config, $dataDir);",
              "            if ($ugFeed && is_array($p) && array_key_exists('archived', $p) && $p['archived'] === true) continue;",
              "            if ($name === '' || $price === null || !$keep($name)) continue;"):
        once(pf, s, "PublicPriceFeed::build")
    if f"{plugin}/lib/DishNetTools.php" in git(repo, "diff", "--name-only", base, pin).decode().split("\n"):
        raise SystemExit("partSA: lib/DishNetTools.php is in 5.18.108's delta — mapServicePlan and getProducts' rules are read as 771a3c1's")
    dt = show(pin, "lib/DishNetTools.php")
    for s in ("public static function mapServicePlan(array $p): array", "            '_raw'           => $p,",
              "                if (isset($p['isActive']) && !$p['isActive']) continue;",
              "        $ttl = ($ttl === null || $ttl === '' || !is_numeric($ttl)) ? 60 : max(0, (int)$ttl);"):
        once(dt, s, "DishNetTools (mapServicePlan, getProducts' isActive rule, the 60-second cache)")
    for f in ("prices.php", "shop.php"):
        t = show(pin, f)
        for s in ("$cacheFile = $dataDir . '/public_prices_cache.json';", "(time() - (int)@filemtime($cacheFile)) < 600) {",
                  "PublicPriceFeed::build($plans, $products, $config, $dataDir)"):
            once(t, s, f"{f}'s feed and its 10-minute cache")
        if "header('Cache-Control: public, max-age=300');" not in t:
            raise SystemExit(f"partSA: {f} does not say max-age=300 as QD34's texts do")
    sc = show(pin, "lib/ShopCatalogue.php")
    for s in ("const FILE = 'assets/shop/catalogue.json';", "public static function load(string $pluginRoot): array",
              "        return mb_strtolower(trim((string)preg_replace('/\\s+/u', ' ', $name)));",
              "            if ($item['kind'] === 'kit' && in_array($opt, ['standard', 'mini'], true)) {"):
        once(sc, s, "ShopCatalogue (load, nameKey, a kit's plan)")
    cq = show(pin, "lib/ConnectionQuote.php")
    for s in ("    public const OPTIONS = ['" + "', '".join(KIT_OPTIONS) + "'];",
              "                $planName  = trim((string)($e['plan'] ?? ''));",
              "                $plan = self::exactlyOne(self::byKeys($plans, [ShopCatalogue::nameKey($planName) => true]), 'the plan ' . $planName);"):
        once(cq, s, "ConnectionQuote's kit plans")

    # ── SA_KITS: the distinct plans the catalogue's kits name, the same at 771a3c1 (live at stage A) and the pin ──
    def kit_plans(c):
        d = json.loads(show(c, "assets/shop/catalogue.json"))
        return {_namekey(it["plan"]) for it in d.get("items", []) if isinstance(it, dict) and it.get("kind") == "kit"
                and str(it.get("option", "")).strip() in KIT_OPTIONS and str(it.get("plan", "")).strip()}
    kp = kit_plans(pin)
    if not kp or kp != kit_plans(base):
        raise SystemExit("partSA: the catalogue's kit plans are empty, or differ between 771a3c1 and the pin")
    kits = len(kp)

    # ── QD18's rows: the QL reading's raw read of the service plans, stage A only, the plugin's own client among the two ──
    for s in ('a) what="orgs,token,clients,quotes,catalogue,attr,q314,qc"', 'm) what="orgs,clients"',
              '*) what="orgs,token,check,quotes,attr,qc"',
              'foreach (["plug" => $qlPlug, "tok" => $qlTok, "dbg" => $qlDbg] as $nm => $c) {',
              'if ($nm !== "dbg" && !empty($cat["ok"])) {',
              'foreach (["p" => "products?limit=500", "s" => "service-plans?limit=500"] as $ok2 => $path) {',
              'if (array_slice($GLOBALS["dnbP"], $n1) !== $want) $qlOrgBad[] = $nm;'):
        doc.must(s, 1, why="QD18: the rows SA keeps are QL-G1's own raw read, at stage A only")

    # ── QD19: master's lines are '[master] …', echoed only ──
    once(show(pin, "cron/master.php"), "    echo '[' . date('Y-m-d H:i:s') . '] [master] ' . $msg . \"\\n\";", "master_log()")

    # ══ edits ══
    # QO_PHP: the rows' file is a /tmp path like every other the probe writes; the remote reading keeps the rows
    doc.sub('"appmaxout", "qla", "cat", "qch"] as $k) {', '"appmaxout", "qla", "cat", "qch", "sarows"] as $k) {',
            why="QO_PHP: sarows= must be a /tmp path")
    doc.insert_after('                                if (!is_array($rows) || array_key_exists("raw", $rows)) { $og[] = $ok2 . ":?"; continue; }\n',
                     QO_ROWS, why="QD18: QL-G1's raw read of the service plans kept for SA and SA-CA1 (no request of its own)")
    doc.insert_before('  QO_R="$(docker exec -u "$DB_OWNER" -e DN_VAULT_FILE="$sub/u-vault-none.json" -e DN_DATA_DIR="$sub/u-none" "$CONTAINER" php -d display_errors=stderr -r "$QO_PHP" remote',
                      "  # 5.18.108 (root docs/77 §QF.15.3 QD18): at stage A (a) the remote reading also keeps the plugin's own client's\n"
                      "  # service plans — the rows its raw read of service-plans?limit=500 already fetched, no request of their own — in the\n"
                      "  # run's folder (sarows=), for SA and SA-CA1\n", why="qo_run: the rows' file, said")
    doc.sub('"qch=$sub/qch.txt" "salt=$QL_KEY" "out=$sub/remote.txt"',
            '"qch=$sub/qch.txt" "sarows=$( [ "$kind" = "a" ] && printf \'%s\' "' + ROWS_F + '" )" "salt=$QL_KEY" "out=$sub/remote.txt"',
            why="qo_run: sarows= at stage A only")
    # QF_PHP: sx reads the copy's vault; the sa mode re-pointed, the sx mode added
    doc.sub("'on3', 'lon', 'cfgkey', 'sa', 'na'], true)) putenv('DN_VAULT_FILE=",
            "'on3', 'lon', 'cfgkey', 'sa', 'sx', 'na'], true)) putenv('DN_VAULT_FILE=", why="sx reads the copy's vault")
    a, b = "    case 'sa':     // sa ROOT DIR V9 — 5.18.107", "    case 'rbn':    // rbn PDD"
    i, j = doc.t.find(a), doc.t.find(b)
    if doc.t.count(a) != 1 or doc.t.count(b) != 1 or not 0 <= i < j:
        raise SystemExit("partSA: the sa mode's bounds are not each once, in order")
    if re.findall(r"^    case '([a-z0-9]+)':", doc.t[i:j], re.M) != ["sa"] or "KnowledgeBase::load($p)" not in doc.t[i:j]:
        raise SystemExit("partSA: the sa mode's slice is not 5.18.107's sa mode alone")
    doc.between(a, b, SA_MODES.replace("__OPTS__", "', '".join(KIT_OPTIONS)) + b, keep_ends=False,
                why="the sa mode: v10, the archived plans (QD17, QD18); the sx mode (SA-CA1)")
    # QF-N5 (QD19)
    doc.sub(N5_OLD, N5_NEW, why="QD19: QF-N5's log half only with its positive control")
    doc.sub("  note \"QF-N5 $(qf_php n5 \"$sub\" \"$IN_CONTAINER/data/plugin.log\" 2>/dev/null || echo 'not read') — against reminder_hour (QF-N1)\"\n",
            "  note \"QF-N5 $(qf_php n5 \"$sub\" \"$IN_CONTAINER/data/plugin.log\" 2>/dev/null || echo 'not read') — against reminder_hour (QF-N1); slow_jobs and max_cycle_s only where a [master] line is read, their positive control, else NOT-ESTABLISHED (root docs/77 §QF.15.3 QD19)\"\n",
            why="QD19: QF-N5's note says its control")
    # the SA block
    i, j = doc.t.find(SA_HEAD_107), doc.t.find(ME_HEAD)
    if doc.t.count(SA_HEAD_107) != 1 or doc.t.count(ME_HEAD) != 1 or not 0 <= i < j:
        raise SystemExit("partSA: the SA block's two headers are not each once, in order")
    funcs = set(re.findall(r"^([a-z_0-9]+)\(\) \{", doc.t[i:j], re.M))
    if funcs != {"sa_bd", "sa_stage"}:
        raise SystemExit(f"partSA: the SA block defines {sorted(funcs)}, not sa_bd and sa_stage")
    blk = SA_BLOCK.replace("__V10__", v10).replace("__KITS__", str(kits)).replace("__ROWS__", ROWS_F)
    doc.between(SA_HEAD_107, ME_HEAD, blk + ME_HEAD, keep_ends=False, why="SA for 5.18.108: v10, the archived plans, SA-G1, SA-CA1")
    # qf_stage: its comment and the call
    doc.sub("# qf_stage — QF-G1–QF-G3, MG-G1, LK-G1, NS-G1, QF-N1–QF-N7 and SA (MG-G1, NS-G1 and SA since 5.18.107, root docs/76\n"
            "# §T.3–§T.5), stage A, before anything changes (a deploy and --check): on copies,\n",
            "# qf_stage — QF-G1–QF-G3, MG-G1, LK-G1, NS-G1, QF-N1–QF-N7, SA and SA-G1 (MG-G1, NS-G1 and SA since 5.18.107, root\n"
            "# docs/76 §T.3–§T.5; NS-G1's two switches, SA's v10 and SA-G1 since 5.18.108, root docs/77 §QF.15.3 QD10, QD17, QD18),\n"
            "# stage A, before anything changes (a deploy and --check): on copies,\n", why="qf_stage's comment")
    doc.sub('  sa_stage "$sub"   # SA — 5.18.107 (root docs/76 §T.5): stage A\'s notes on this copy, through the pin\'s code; the deploy run keeps the drain\'s counts (BD_A)\n',
            '  sa_stage "$sub"   # SA, SA-G1 — 5.18.108 (root docs/77 §QF.15.3 QD17, QD18): stage A\'s notes on this copy, through the pin\'s code, and the archived plans; SA-G1 refuses where one is a kit\'s plan (nothing changed)\n',
            why="qf_stage: SA's call")
    # stage A's comment and heading
    doc.sub("  # every part's keys, retired since 5.18.105: LK-G1 reads them as found); then the notes. 5.18.107 (root docs/76\n"
            "  # §T.3–§T.5): MG-G1 and NS-G1, refusals; SA, stage A's notes — wa_no_ai, the burst marks still waiting, the\n"
            "  # settings text, OFFICE_LOCATION and StaffJobsGate — never a refusal (5.18.106's claim-switch checks and readings retired). On copies,\n",
            "  # every part's keys, retired since 5.18.105: LK-G1 reads them as found); then the notes. 5.18.107 (root docs/76\n"
            "  # §T.3–§T.5): MG-G1 and NS-G1, refusals; SA, stage A's notes. 5.18.108 (root docs/77 §QF.15.3 QD10, QD17, QD18):\n"
            "  # NS-G1 judges Part QF's two switches; SA notes the settings text against v10, StaffJobsGate and the uCRM plans read\n"
            "  # archived, and SA-G1 refuses where one of them is a kit's plan in Part Q's catalogue (5.18.107's notes on wa_no_ai,\n"
            "  # the burst marks and OFFICE_LOCATION retired). On copies,\n", why="stage A's comment")
    doc.sub("  hdr \"A. The sales follow-up (5.18.104, Part F's QF, kept live by 5.18.105's LK; 5.18.107's MG-G1, NS-G1 and SA; read-only, on copies through the pin's code)\"\n",
            "  hdr \"A. The sales follow-up (5.18.104, Part F's QF, kept live by 5.18.105's LK; 5.18.107's MG-G1, NS-G1 and SA; 5.18.108's NS-G1 and SA-G1; read-only, on copies through the pin's code)\"\n",
            why="stage A's heading")
    # the state file: BD_A retires (QD15)
    doc.sub("  # 5.18.107 (root docs/76 §T.5, §T.7): stage A's drain counts (BD_A — the pin's --check burst-drain on QF-G1's copy,\n"
            "  # counts only, never a conversation or an event id, or its unread reason), which V1 reads from here. --check never\n"
            "  # reaches this block: it writes nothing.\n"
            "  [ \"$MODE\" = \"deploy\" ] && printf 'BD_A=%s\\n' \"$(printf '%s' \"${BD_A:-}\" | tr -d '\\n')\" >> \"$STATE_W\"\n", "",
            why="QD15: BD_A leaves the state file")
    # stage R: SA-CA1 after QC-CA1
    doc.insert_after('qc_after "${ICODE_R:-}"\n',
                     "# SA-CA1 — 5.18.108 (root docs/77 §QF.15.3 QD18, QD34), after the copy: stage A's own rows of the uCRM service plans\n"
                     "# (QL-G1's raw read, kept in the run's folder — no uCRM request after the copy) through the INSTALLED\n"
                     "# FeeProducts::split and PublicPriceFeed::build on a fresh copy, a planted archived true row left out and a planted\n"
                     "# archived 1 kept; in --after-only one note, the deploy run judging it. Reports; never stops.\n"
                     "hdr \"R. The archived uCRM plans, installed (5.18.108, SA-CA1; read-only — stage A's rows through the installed code on a fresh copy, no uCRM request)\"\n"
                     "sa_after \"${ICODE_R:-}\"\n", why="stage R: SA-CA1")
    # partR's two readers of the sa mode keep a defined name (set -u): SA_TXT_V9 → SA_TXT_V10; their words are partR's
    doc.sub('qf_php sa "$sub/code" "$sub" "$SA_TXT_V9")', 'qf_php sa "$sub/code" "$sub" "$SA_TXT_V10")',
            why="rb_pre's sa reading keeps a defined constant (partR rewords it, QD17)")
    doc.sub("(its sha256 prefix the recorded $SA_TXT_V9)", "(its sha256 prefix the recorded $SA_TXT_V10)",
            why="RB's settings-text note keeps a defined constant (partR rewords it, QD17)")

    # ── results ──
    for s, n in (("sa_stage() {", 1), ("sa_arch() {", 1), ("sa_after() {", 1), ('  sa_stage "$sub"   #', 1), ('sa_arch "$o"', 1),
                 ('sa_after "${ICODE_R:-}"', 1), ("    case 'sa':     // sa ROOT DIR V10 [ROWS CATROOT]", 1),
                 ("    case 'sx':     // sx ROOT DIR ROWS", 1), ('o="$(qf_php sx "$sub/code" "$sub" "$SA_ROWS_F")"', 1),
                 (f'SA_TXT_V10="{v10}"; SA_KITS={kits}; SA_ROWS_F=""; SA_ARCH=""; SA_ARCH_N=""', 1),
                 ('"$(qf_php sa "$1/code" "$1" "$SA_TXT_V10" "' + ROWS_F + '" "$1/sacat")"', 1),
                 ('"sarows=$( [ "$kind" = "a" ] && printf \'%s\' "' + ROWS_F + '" )"', 1), ('$put((string)$A["sarows"]', 1),
                 ("NO-GO (SA-G1): THE uCRM SERVICE PLAN(S)", 1), ("NO-GO (SA-G1): NOT ESTABLISHED", 1),
                 ("public_prices_cache.json; browsers max-age=300", 4), ("' master_lines=', ", 1), ("$SA_TXT_V10", 5),
                 # partNS wrote the copies' keep list and its comment (QD13, QD17): SA's settings text is still kept on every copy
                 ("               // 5.18.107 (root docs/76 §T.5): SA's settings text, compared on the copy with a recorded prefix — v10's\n", 1),
                 ("               'bot_custom_instructions',\n", 1)):
        doc.must(s, n, why="partSA's result")
    for s in ("SA_TXT_V9", "sa_bd() {", "case 'sa':     // sa ROOT DIR V9", "BD_A=\"\"", "printf 'BD_A=%s\\n'",
              "'nai=' . ($has($p, 'wa_no_ai')", "ol=approved", "KnowledgeBase::load($p)", "W.3 appends it to the fixed hand-over",
              "a first deploy: 092 makes it, empty, at the first boot after the copy", "first=1",
              "SA burst marks still waiting", "§K step 2 saves v10 only after the deploy", "the deploy run keeps the drain's counts (BD_A)",
              "stage A's drain counts (BD_A", "wa_no_ai, the burst marks still waiting, the", "' slow_jobs=', $lr === 'read' ? $slow"):
        doc.mustnot(s, why="5.18.107's SA, retired or re-pointed for 5.18.108")
    # what partR and partH take: BD_A and sa_bd stand only in their lines — the header's two (partH), V1's two (partR) and
    # rb_drain's three (partR)
    L = doc.t.split("\n")
    bd = [l for l in L if "BD_A" in l]
    if len(bd) != 4 or not (bd[0].startswith("#            copy, kept for V1: BD_A)") and bd[1].startswith("#            in the state file, BD_A)")
                            and "stage A's leftover count (BD_A)" in bd[2] and "ROLLING BACK — the public address must never redirect" in bd[3]):
        raise SystemExit(f"partSA: BD_A is left outside the header's and V1's lines: {[l[:80] for l in bd]}")
    sb = [l for l in L if "sa_bd" in l]
    if len(sb) != 3 or not all(l.startswith(("# rb_drain [ids]", "# sa_bd's line,", '  sa_bd "$sub" "${1:-}"; rc=$?')) for l in sb):
        raise SystemExit(f"partSA: sa_bd is left outside rb_drain's lines (partR's): {[l[:80] for l in sb]}")
