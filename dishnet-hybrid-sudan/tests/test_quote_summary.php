<?php
/**
 * test_quote_summary.php — 5.18.46, the WhatsApp quotation summary a customer can read (docs/41).
 *
 * The operator, 27 Sep 2026, about order 000114 — Starlink Mini Kit 2,249,000, Residential Lite (up to 100 Mbps)
 * 249,000, Professional Installation 150,000: "here Monthly give wrong in message … it happen when we carete new
 * quoation", and then: "i will go with your recommandation think as customer if you get that message what you
 * understood".
 *
 * What the summary said: "💰 Hardware: UGX 2,399,000 / 💰 Monthly: UGX 249,000 / 🏷️ Total: UGX 2,648,000". The sums
 * were right, but a customer cannot tell from it whether the 249,000 is inside the 2,648,000 or on top of it, nor what
 * they pay after this — and the split came from words in each line's name: whatever lacked "kit", "router", "cable",
 * "installation"… was "Monthly". The outdoor access point, connectors and consultancy the assistant now quotes (5.18.44)
 * all lack them; a plan whose name holds "month" has "ont" in it and was "Hardware".
 *
 * In Uganda the split now comes from uCRM itself: a quotation carries a plan as its Products mirror, spelled like the
 * plan (PublicPriceFeed::planKey — the rule the price feed and the assistant already use), so a line is the monthly plan
 * exactly when it is spelled like one of uCRM's service plans, and every other line is one-time. The summary says
 * "One-time", "First month" and what the plan costs after that, from uCRM's plan. When uCRM cannot list its plans the
 * summary lists the items and the total, and makes no split it cannot stand behind.
 *
 * South Sudan: byte for byte the summary it sent before (goldens taken from the code before this change), and not one
 * request more to its uCRM.
 *
 * 5.18.49 (docs/42 §9): under the Total, every Uganda quotation says what its prices include, in the operator's words
 * of 27 Sep 2026 (section K). South Sudan: still byte for byte the summary it sent before.
 *
 * Everything runs through the REAL webhook.php under php -S, with a fake uCRM and a fake Evolution API that keeps
 * every message whole. QUOTE_GOLDEN_WRITE=1 (re)writes the South Sudan goldens — only ever from the code before.
 */
declare(strict_types=1);

$root = dirname(__DIR__);
$pass = 0; $fail = 0;

require_once $root . '/lib/StoreInterface.php';
require_once $root . '/lib/JsonStore.php';
require_once $root . '/lib/SqliteStore.php';

function ok(string $m): void  { global $pass; $pass++; echo "  ok   {$m}\n"; }
function bad(string $m, string $d=''): void { global $fail; $fail++; echo "  FAIL {$m}\n"; if($d)echo "       {$d}\n"; }
function is_(bool $c, string $m, string $d=''): void { $c ? ok($m) : bad($m, $d); }

$tmp = sys_get_temp_dir() . '/dn_quotesum_' . getmypid();
exec('rm -rf ' . escapeshellarg($tmp));
@mkdir($tmp, 0777, true);
ini_set('error_log', $tmp . '/php_errors.log');
// Run alone, the webhook would write its vault beside the plugin (ConfigVault::path); tests/run.sh gives every test its
// own, and so does this, so a standalone run leaves nothing behind and reads nothing a previous run left.
if ((string)getenv('DN_VAULT_FILE') === '') putenv('DN_VAULT_FILE=' . $tmp . '/vault.json');
$procs = [];
register_shutdown_function(function () use (&$procs, $tmp) {
    foreach ($procs as $p) { if (is_resource($p)) { proc_terminate($p); proc_close($p); } }
    exec('rm -rf ' . escapeshellarg($tmp));
});

$http = function (string $url, ?string $body = null, array $headers = [], int $timeout = 10): array {
    $ch = curl_init($url);
    curl_setopt_array($ch, [CURLOPT_RETURNTRANSFER => true, CURLOPT_TIMEOUT => $timeout, CURLOPT_CONNECTTIMEOUT => 3,
                            CURLOPT_HTTPHEADER => $headers, CURLOPT_PROXY => '']);
    if ($body !== null) { curl_setopt($ch, CURLOPT_POST, true); curl_setopt($ch, CURLOPT_POSTFIELDS, $body); }
    $out = curl_exec($ch); $code = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE); curl_close($ch);
    return [$code, $out === false ? null : (string)$out];
};
$start = function (string $cmd, callable $isUp, int $base, int $step, int $span, ?array $env = null) use (&$procs): int {
    foreach (range(0, 9) as $slot) {
        $port = $base + ((getmypid() + $slot * $step) % $span);
        if ($isUp($port, true)) continue;                              // somebody else's server
        $p = proc_open(str_replace('{PORT}', (string)$port, $cmd),
                       [1 => ['file', '/dev/null', 'w'], 2 => ['file', '/dev/null', 'w']], $pipes, null, $env);
        $ok = false;
        for ($i = 0; $i < 50 && !$ok; $i++) { usleep(100000); $ok = $isUp($port, false); }
        if ($ok) { $procs[] = $p; return $port; }
        if (is_resource($p)) { proc_terminate($p); proc_close($p); }
    }
    return 0;
};
$token = bin2hex(random_bytes(8));
$crmPort = $start(sprintf('exec php -S 127.0.0.1:{PORT} %s', escapeshellarg($root . '/tests/fixtures/fake_ucrm_kyc.php')),
    function (int $port, bool $probe) use ($http, $token): bool {
        [, $b] = $http("http://127.0.0.1:{$port}/__test/ping", null, [], 2);
        if ($b === null) return false;
        $j = json_decode($b, true);
        return $probe ? true : (($j['marker'] ?? '') === 'FAKE-UCRM-KYC' && ($j['token'] ?? '') === $token);
    }, 12100, 17, 90, ['FAKE_UCRM_KYC_TOKEN' => $token] + getenv());
$evoFixture = $root . '/tests/fixtures/fake_evo_server.php';
$evoPort = $start(sprintf('exec php -S 127.0.0.1:{PORT} %s', escapeshellarg($evoFixture)),
    function (int $port, bool $probe) use ($http, $evoFixture): bool {
        if (!$probe) @unlink(sys_get_temp_dir() . '/fake_evo_state_' . md5($evoFixture . $port) . '.json');
        [, $b] = $http("http://127.0.0.1:{$port}/__test/state", null, [], 2);
        return $b !== null && ($probe || strpos($b, 'FAKE-EVO-TEST') !== false);
    }, 12300, 19, 90, getenv());
if ($crmPort === 0 || $evoPort === 0) { bad('the fake uCRM and the fake Evolution API started'); printf("\n%d passed, %d failed\n", $pass, $fail); exit(1); }
$evoState = sys_get_temp_dir() . '/fake_evo_state_' . md5($evoFixture . $evoPort) . '.json';
@unlink($evoState);
register_shutdown_function(function () use ($crmPort, $evoState) {
    @unlink(sys_get_temp_dir() . '/fake_ucrm_kyc_' . $crmPort . '.json');
    @unlink($evoState);
});
$BASE = "http://127.0.0.1:{$crmPort}/api/v2.1";
$ctl = function (string $path, ?array $body = null) use ($http, $crmPort): array {
    [, $b] = $http("http://127.0.0.1:{$crmPort}{$path}", $body === null ? null : json_encode($body),
                   $body === null ? [] : ['Content-Type: application/json']);
    return json_decode((string)$b, true) ?? [];
};

// Each run gets its own data directory (SqliteStore keeps per-path state), and the router reads which one — and which
// webhook.php: the real one, or a weakened copy beside it (section J) — from these pointers on every request.
file_put_contents($tmp . '/webhookfile', $root . '/webhook.php');
file_put_contents($tmp . '/router.php', '<?php
declare(strict_types=1);
$root = ' . var_export($root, true) . ';
require_once $root . "/lib/timezone.php"; dn_tz_apply();
require_once $root . "/lib/StoreInterface.php";
require_once $root . "/lib/SqliteStore.php";
$dataDir = trim((string)file_get_contents(' . var_export($tmp . '/datadir', true) . '));
$store   = SqliteStore::create($dataDir);
$config  = $store->load("kyc_config.json") ?? [];
require trim((string)file_get_contents(' . var_export($tmp . '/webhookfile', true) . '));
');
$first = $tmp . '/data0';
@mkdir($first, 0777, true);
file_put_contents($tmp . '/datadir', $first);
SqliteStore::create($first);
$webPort = $start(sprintf('exec php -S 127.0.0.1:{PORT} %s', escapeshellarg($tmp . '/router.php')),
    function (int $port, bool $probe) use ($http): bool {
        [, $b] = $http("http://127.0.0.1:{$port}/webhook.php", null, [], 2);
        return $b !== null && ($probe || strpos($b, 'POST required') !== false);
    }, 12500, 23, 90, getenv());
if ($webPort === 0) { bad('the plugin started under php -S'); printf("\n%d passed, %d failed\n", $pass, $fail); exit(1); }

/**
 * One quotation, sent the way uCRM sends quote.add.
 * @return array{0:string,1:int,2:int} the WhatsApp text the customer got (whole), how many texts, and how many
 *                                      times the webhook asked uCRM for its service plans
 */
function summary(array $cfg, array $items, int $n, array $crmSet = []): array {
    global $ctl, $http, $tmp, $BASE, $evoPort, $webPort, $evoState, $crmPort;
    $dir = $tmp . '/data' . $n;
    @mkdir($dir, 0777, true);
    file_put_contents($tmp . '/datadir', $dir);
    $phone = '+256 700 000 ' . (700 + $n);
    $s = SqliteStore::create($dir);
    $s->save('kyc_config.json', [
        'crm_base_url' => $BASE, 'crm_auth_token' => 'FAKE-TEST-KEY', 'data_dir' => $dir,
        'webhook_secret' => 'testsecret',
        'evo_api_url' => "http://127.0.0.1:{$evoPort}", 'evo_api_key' => 'k', 'evo_instance_support' => 'ug-support',
        'contact_sales_phone' => '+256 705 993 348', 'contact_shop_phone' => '+256 705 993 348',
    ] + $cfg);
    $ctl('/__test/reset?scenario=uganda');
    $ctl('/__test/set', ['clients' => [['id' => 555, 'firstName' => 'TEST', 'lastName' => 'CUSTOMER', 'street1' => 'Plot 9',
        'contacts' => [['phone' => $phone, 'email' => '']]]]] + $crmSet);
    $http("http://127.0.0.1:{$crmPort}/api/v2.1/clients/555/quotes", json_encode(['items' => $items]),
        ['Content-Type: application/json', 'X-Auth-App-Key: FAKE-TEST-KEY']);
    $before = count(array_filter($ctl('/__test/log'), fn($e) => ($e['path'] ?? '') === '/api/v2.1/service-plans'));
    $http("http://127.0.0.1:{$webPort}/webhook.php", json_encode(['changeType' => 'quote.add', 'entity' => 'quote',
        'entityId' => 77, 'uuid' => 'quotesum-' . $n . '-' . getmypid(), 'extraData' => ['entity' => ['id' => 77]]]),
        ['Content-Type: application/json', 'X-Ucrm-Key: testsecret'], 90);
    $http("http://127.0.0.1:{$webPort}/webhook.php", null, [], 90);    // php -S: waits for the handler to finish
    $after = count(array_filter($ctl('/__test/log'), fn($e) => ($e['path'] ?? '') === '/api/v2.1/service-plans'));
    $st = json_decode((string)@file_get_contents($evoState), true) ?: [];
    $digits = preg_replace('/\D/', '', $phone);
    $texts = array_values(array_filter((array)($st['text_calls'] ?? []), fn($c) => preg_replace('/\D/', '', (string)$c['number']) === $digits));
    return [(string)($texts[0]['text'] ?? ''), count($texts), $after - $before];
}
/** The lines of a summary that carry money: the items, any split, the total. */
function money_lines(string $t): string {
    return implode("\n", array_values(array_filter(explode("\n", $t), fn($l) => preg_match('/^(📦|💰|🏷️)/u', $l) === 1)));
}

// ── the quotations ────────────────────────────────────────────────────────
$Q_ORDER = [   // order 000114, as the operator pasted it on 27 Sep 2026
    ['label' => 'Starlink Mini Kit', 'quantity' => 1, 'price' => 2249000],
    ['label' => 'Residential Lite (up to 100 Mbps)', 'quantity' => 1, 'price' => 249000],
    ['label' => 'Professional Installation', 'quantity' => 1, 'price' => 150000],
];
$Q_AREA = [    // a bigger-area setup, from the products the assistant designs with since 5.18.44 (docs/40)
    ['label' => 'Starlink Standard Kit', 'quantity' => 1, 'price' => 2649000],
    ['label' => 'Professional Installation', 'quantity' => 1, 'price' => 150000],
    ['label' => 'MikroTik L009 Series', 'quantity' => 1, 'price' => 700000],
    ['label' => 'Ruijie Reyee RG-RAP6262(G)', 'quantity' => 2, 'price' => 700000],
    ['label' => 'D-Link D.LINK CAT 6, OUTDOOR WATERPROOF CABLE', 'quantity' => 1, 'price' => 378000],
    ['label' => 'RJ45 Cat6 Pass-Through Connector (PACK OF 10)', 'quantity' => 1, 'price' => 19500],
    ['label' => 'ICT Consultancy Charges', 'quantity' => 1, 'price' => 100000],
    ['label' => 'Residential (up to 400 Mbps)', 'quantity' => 1, 'price' => 329000],
];
$SS_USD = ['currency_code' => 'USD'];
$SS_NONE = [];                      // a South Sudan install that names no currency: the default profile
$UG = ['currency_code' => 'UGX'];
$GOLDEN = $root . '/tests/fixtures/quote_summary_golden_ss.json';

// ── A. South Sudan: the summary it always sent ────────────────────────────
echo "\nA. South Sudan — byte for byte the summary it sent before, and no request more\n";
$ss = [];
foreach ([['usd-order', $SS_USD, $Q_ORDER], ['usd-area', $SS_USD, $Q_AREA], ['none-order', $SS_NONE, $Q_ORDER],
          ['none-area', $SS_NONE, $Q_AREA]] as $i => [$key, $cfg, $items]) {
    [$text, $count, $plans] = summary($cfg, $items, 10 + $i);
    $ss[$key] = $text;
    is_($count === 1 && strpos($text, "📄 *Quotation & Order Summary*") === 0, "{$key}: one summary, sent whole");
    is_($plans === 0, "{$key}: the webhook asked uCRM for no service plans", "asked {$plans} time(s)");
}
if (getenv('QUOTE_GOLDEN_WRITE') === '1') {
    file_put_contents($GOLDEN, json_encode(['note' => 'The South Sudan quotation summaries, taken from webhook.php as it '
        . 'was before 5.18.46 (tests/test_quote_summary.php). Never rewrite this from a later build.',
        'taken_from' => trim((string)shell_exec('git -C ' . escapeshellarg($root) . ' log -1 --format=%h -- webhook.php')),
        'summaries' => $ss], JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES) . "\n");
    echo "  wrote {$GOLDEN}\n";
    printf("\n%d passed, %d failed\n", $pass, $fail);
    exit($fail === 0 ? 0 : 1);
}
$gold = json_decode((string)@file_get_contents($GOLDEN), true);
is_(is_array($gold) && count((array)($gold['summaries'] ?? [])) === 4, 'the South Sudan goldens are there', $GOLDEN);
foreach ($ss as $key => $text) {
    $want = (string)($gold['summaries'][$key] ?? '');
    is_($want !== '' && $text === $want, "{$key}: byte-identical to the summary before 5.18.46",
        $text === $want ? '' : "got:\n" . money_lines($text) . "\nwant:\n" . money_lines($want));
}
// What the old split did with a bigger-area setup, kept for South Sudan — the reason Uganda's changed.
is_(strpos($ss['usd-area'], "💰 Monthly: USD 1,848,500\n") !== false,
    'control: South Sudan still counts the access points, connectors and consultancy as "Monthly" (1,848,500)',
    money_lines($ss['usd-area']));

// ── B. Uganda: order 000114 ───────────────────────────────────────────────
echo "\nB. Uganda — order 000114, as a customer reads it\n";
[$t, $count, $plans] = summary($UG, $Q_ORDER, 20);
$want = "📦 Starlink Mini Kit — UGX 2,249,000\n"
      . "📦 Residential Lite (up to 100 Mbps) — UGX 249,000\n"
      . "📦 Professional Installation — UGX 150,000\n"
      . "💰 One-time: UGX 2,399,000\n"
      . "💰 First month: UGX 249,000 (then UGX 249,000 per month)\n"
      . "🏷️ *Total: UGX 2,648,000*";
is_($count === 1 && money_lines($t) === $want, 'the items, then One-time 2,399,000, First month 249,000 — then 249,000 per month — and the Total',
    "got:\n" . money_lines($t));
is_(strpos($t, 'Hardware:') === false && strpos($t, 'Monthly:') === false, 'no "Hardware" and no "Monthly" line');
// 5.18.109 (root docs/80 §FW.3.1), re-pointed on purpose: the sentence the owner approved on 19 Dec
is_(strpos($t, "*Total: UGX 2,648,000*\n✅ All prices are inclusive of all taxes.\n\n💳 Cash / Transfer / Card\n✅ Reply *YES* to proceed.") !== false,
    'the Total, the line saying what the prices include (5.18.49), then the payment lines exactly as before', $t);
is_($plans === 1, 'the webhook asked uCRM for its service plans once', "asked {$plans} time(s)");

// Order 000117, the one the operator confirmed on 27 Sep ("its provided correct working"): the same numbers, said plainly.
[$t, , ] = summary($UG, [['label' => 'Starlink Mini Kit + Mini Router', 'quantity' => 1, 'price' => 2249000],
                         ['label' => 'Residential Lite (up to 100 Mbps)', 'quantity' => 1, 'price' => 249000],
                         ['label' => 'Professional Installation', 'quantity' => 1, 'price' => 150000]], 28);
is_(strpos($t, "📦 Starlink Mini Kit + Mini Router — UGX 2,249,000\n📦 Residential Lite (up to 100 Mbps) — UGX 249,000\n"
             . "📦 Professional Installation — UGX 150,000\n💰 One-time: UGX 2,399,000\n"
             . "💰 First month: UGX 249,000 (then UGX 249,000 per month)\n🏷️ *Total: UGX 2,648,000*") !== false,
    'order 000117 as the operator approved it: One-time 2,399,000, First month 249,000 — then 249,000 per month — Total 2,648,000',
    money_lines($t));

// ── C. Uganda: a bigger-area setup ────────────────────────────────────────
echo "\nC. Uganda — a bigger-area setup: everything but the plan is one-time\n";
[$t, , ] = summary($UG, $Q_AREA, 21);
is_(strpos($t, "💰 One-time: UGX 5,396,500\n") !== false,
    'One-time holds the kit, installation, MikroTik, both access points, cable, connectors and consultancy (5,396,500)', money_lines($t));
is_(strpos($t, "💰 First month: UGX 329,000 (then UGX 329,000 per month)\n") !== false, 'First month is the plan alone', money_lines($t));
is_(strpos($t, "🏷️ *Total: UGX 5,725,500*") !== false, 'and the Total is uCRM\'s', money_lines($t));

// ── D. Uganda: a plan whose name holds "month" ────────────────────────────
echo "\nD. Uganda — a plan whose name holds \"month\" (the old rule read \"ont\" in it as hardware)\n";
$MONTHLY_PLANS = ['service_plans' => [['id' => 9, 'name' => 'Starlink Home Monthly (up to 100 Mbps)',
    'periods' => [['period' => 1, 'price' => 249000, 'enabled' => true]]]]];
[$t, , ] = summary($UG, [['label' => 'Starlink Mini Kit', 'quantity' => 1, 'price' => 2249000],
                         ['label' => 'Home Monthly (up to 100 Mbps)', 'quantity' => 1, 'price' => 249000]], 22, $MONTHLY_PLANS);
is_(strpos($t, "💰 One-time: UGX 2,249,000\n💰 First month: UGX 249,000 (then UGX 249,000 per month)\n") !== false,
    'it is the monthly plan, found by uCRM\'s own plan list', money_lines($t));
is_(preg_match('/ont/i', 'Home Monthly (up to 100 Mbps)') === 1, 'control: the old word list matches "ont" inside "Monthly"');

// ── E. Uganda: months paid up front ───────────────────────────────────────
echo "\nE. Uganda — three months paid up front\n";
[$t, , ] = summary($UG, [['label' => 'Starlink Mini Kit', 'quantity' => 1, 'price' => 2249000],
                         ['label' => 'Residential Lite (up to 100 Mbps)', 'quantity' => 3, 'price' => 249000]], 23);
is_(strpos($t, "💰 One-time: UGX 2,249,000\n💰 First 3 months: UGX 747,000 (then UGX 249,000 per month)\n") !== false,
    'First 3 months: 747,000 — then 249,000 per month', money_lines($t));

// ── F. Uganda: a first month at another price ─────────────────────────────
echo "\nF. Uganda — a first month quoted at another price: what follows is uCRM's plan price\n";
[$t, , ] = summary($UG, [['label' => 'Starlink Mini Kit', 'quantity' => 1, 'price' => 2249000],
                         ['label' => 'Residential Lite (up to 100 Mbps)', 'quantity' => 1, 'price' => 200000]], 24);
is_(strpos($t, "💰 First month: UGX 200,000 (then UGX 249,000 per month)\n") !== false,
    'First month 200,000 as quoted — then 249,000 per month, from the plan', money_lines($t));

// ── G. Uganda: uCRM cannot list its plans ─────────────────────────────────
echo "\nG. Uganda — uCRM cannot list its plans: no split it cannot stand behind\n";
[$t, $count, $plans] = summary($UG, $Q_ORDER, 25, ['plans_down' => true]);
$wantG = $want = "📦 Starlink Mini Kit — UGX 2,249,000\n"
      . "📦 Residential Lite (up to 100 Mbps) — UGX 249,000\n"
      . "📦 Professional Installation — UGX 150,000\n"
      . "🏷️ *Total: UGX 2,648,000*";
is_($count === 1 && money_lines($t) === $want, 'the summary still goes: the items and the Total, no split', "got:\n" . money_lines($t));
is_($plans === 1, 'it asked once and did not retry', "asked {$plans} time(s)");

// ── H. Uganda: nothing to split ───────────────────────────────────────────
echo "\nH. Uganda — only one-time lines, or only the plan: no split, as before\n";
[$t, , ] = summary($UG, [['label' => 'Starlink Mini Kit', 'quantity' => 1, 'price' => 2249000],
                         ['label' => 'Professional Installation', 'quantity' => 1, 'price' => 150000]], 26);
is_(strpos($t, '💰') === false && strpos($t, "🏷️ *Total: UGX 2,399,000*") !== false, 'one-time lines only: the items and the Total', money_lines($t));
[$t, , ] = summary($UG, [['label' => 'Residential Lite (up to 100 Mbps)', 'quantity' => 1, 'price' => 249000]], 27);
is_(strpos($t, '💰') === false && strpos($t, "🏷️ *Total: UGX 249,000*") !== false, 'the plan only: the item and the Total', money_lines($t));

// ── K. 5.18.49: every Uganda quotation says what its prices include ──────────
echo "\nK. 5.18.49 — under the Total, every Uganda quotation says its prices include all taxes\n";
// The operator's words, 27 Sep 2026 (docs/42 §9), pinned here as written — not read from the code under test.
// 5.18.109 (root docs/80 §FW.3.1), re-pointed on purpose: the sentence the owner approved on 19 Dec
$TAXLINE = '✅ All prices are inclusive of all taxes.';
[$t, $count, ] = summary($UG, $Q_ORDER, 40);
is_($count === 1 && substr_count($t, $TAXLINE) === 1 && strpos($t, "🏷️ *Total: UGX 2,648,000*\n" . $TAXLINE . "\n\n") !== false,
    'order 000114: the approved sentence, once, right under the Total', $t);
[$t, , ] = summary($UG, $Q_AREA, 41);
is_(strpos($t, "🏷️ *Total: UGX 5,725,500*\n" . $TAXLINE . "\n") !== false, 'a bigger-area setup: the same line under its Total', $t);
[$t, , ] = summary($UG, $Q_ORDER, 42, ['plans_down' => true]);
is_(strpos($t, "🏷️ *Total: UGX 2,648,000*\n" . $TAXLINE . "\n") !== false,
    'uCRM cannot list its plans: no split, and still the line — the quotation is Uganda\'s either way', $t);
$ssHas = array_keys(array_filter($ss, fn($x) => strpos($x, 'All prices include all taxes') !== false || strpos($x, 'inclusive of all taxes') !== false));   // 5.18.109 (root docs/80 §FW.3.1): either form
is_($ssHas === [], 'South Sudan: none of its four summaries carries it (section A proves them byte for byte)', implode(', ', $ssHas));

// ── L. 5.18.101: the sign-off ──────────────────────────────────────────────
echo "\nL. 5.18.101 — a Uganda summary ends with the owner's sign-off; South Sudan's ends as before\n";
// The owner's choice, 26 Oct 2026 ("instead of dishnet internet services use relevant wording"), pinned here as
// written — not read from the code under test.
$SIGNOFF = '🛰️ *DishNet Uganda — Starlink, installation & support*';
$OLDSIGN = '🚀 *DishNet Internet Services*';
$endsWith = fn(string $t, string $s): bool => $s !== '' && substr($t, -strlen("\n\n" . $s)) === "\n\n" . $s;
[$t, $count, ] = summary($UG, $Q_ORDER, 50);
is_($count === 1 && $endsWith($t, $SIGNOFF) && substr_count($t, $SIGNOFF) === 1,
    'order 000114: the summary ends with the owner\'s sign-off, once', $t);
is_(strpos($t, 'DishNet Internet Services') === false, 'and no longer says "DishNet Internet Services"', $t);
[$t, , ] = summary($UG, $Q_ORDER, 51, ['plans_down' => true]);
is_($endsWith($t, $SIGNOFF), 'uCRM cannot list its plans: the same sign-off — the quotation is Uganda\'s either way', $t);
$ssOld = array_keys(array_filter($ss, fn($x) => !$endsWith($x, $OLDSIGN) || strpos($x, $SIGNOFF) !== false));
is_($ssOld === [], 'South Sudan: all four summaries still end "DishNet Internet Services" (section A proves them byte for byte)',
    implode(', ', $ssOld));

// ── J. weakened copies of webhook.php must each fail ──────────────────────
echo "\nJ. Weakened copies of webhook.php — each must be caught\n";
$MUTS = [];
register_shutdown_function(function () use (&$MUTS) { foreach ($MUTS as $m) @unlink($m); });
// 5.18.109 (root docs/80 §FW.3.3): $base, when given, is the plugin copy the weakened webhook.php goes beside (section QF's)
$weakened = function (string $label, string $old, string $new, callable $caught, string $base = '') use ($root, $tmp, &$MUTS): void {
    $base = $base !== '' ? $base : $root;
    $src = (string)file_get_contents($base . '/webhook.php');
    if (substr_count($src, $old) !== 1) { bad("the weakened copy \"{$label}\" could not be made — its anchor is not unique"); return; }
    $m = $base . '/webhook.qsmut-' . getmypid() . '-' . count($MUTS) . '.php';   // beside the real one: __DIR__ includes work
    $MUTS[] = $m;
    file_put_contents($m, str_replace($old, $new, $src));
    file_put_contents($tmp . '/webhookfile', $m);
    $hit = false;
    try { $hit = (bool)$caught(); } finally { file_put_contents($tmp . '/webhookfile', $base . '/webhook.php'); @unlink($m); }
    is_($hit, "caught: {$label}");
};
$n = 60;
$weakened('the Uganda summary for South Sudan too',
    'return TenantProfile::current($config, $dataDir !== \'\' ? $dataDir : null)->id() === \'uganda\';', 'return true;',
    function () use (&$n, $SS_USD, $Q_ORDER, $gold): bool {
        [$t, , $plans] = summary($SS_USD, $Q_ORDER, $n++);
        return $t !== (string)$gold['summaries']['usd-order'] || $plans !== 0;
    });
$weakened('Uganda back on the word list',
    '                if ($ugPlans !== false) {', '                if (false) {',
    function () use (&$n, $UG, $Q_AREA): bool {
        [$t, , ] = summary($UG, $Q_AREA, $n++);
        return strpos($t, "💰 One-time: UGX 5,396,500\n") === false;
    });
$weakened('what follows the first month taken from the quote line',
    '$perMonth     += (float)($ugPlans[$pk] ?? 0);', '$perMonth     += (float)($_qi[\'price\'] ?? 0);',
    function () use (&$n, $UG): bool {
        [$t, , ] = summary($UG, [['label' => 'Starlink Mini Kit', 'quantity' => 1, 'price' => 2249000],
                                 ['label' => 'Residential Lite (up to 100 Mbps)', 'quantity' => 1, 'price' => 200000]], $n++);
        return strpos($t, '(then UGX 249,000 per month)') === false;
    });
$weakened('months paid up front called one month',
    '    if (count($q) === 1 && floor($q[0]) === $q[0]) return \'First \' . (int)$q[0] . \' months\';',
    '    if (count($q) === 1 && floor($q[0]) === $q[0]) return \'First month\';',
    function () use (&$n, $UG): bool {
        [$t, , ] = summary($UG, [['label' => 'Starlink Mini Kit', 'quantity' => 1, 'price' => 2249000],
                                 ['label' => 'Residential Lite (up to 100 Mbps)', 'quantity' => 3, 'price' => 249000]], $n++);
        return strpos($t, '💰 First 3 months: UGX 747,000') === false;
    });
$weakened('the word list again when uCRM cannot list its plans',
    '$ugPlans  = whQuoteIsUganda($config, (string)$dataDir) ? whQuotePlans($crm, $changeType) : false;',
    '$ugPlans  = whQuoteIsUganda($config, (string)$dataDir) ? (whQuotePlans($crm, $changeType) ?? false) : false;',
    function () use (&$n, $UG, $Q_ORDER, $wantG): bool {
        [$t, $count, ] = summary($UG, $Q_ORDER, $n++, ['plans_down' => true]);
        return !($count === 1 && money_lines($t) === $wantG);
    });
$weakened("South Sudan's uCRM asked for its plans",
    '$ugPlans  = whQuoteIsUganda($config, (string)$dataDir) ? whQuotePlans($crm, $changeType) : false;',
    '$_pl = whQuotePlans($crm, $changeType); $ugPlans  = whQuoteIsUganda($config, (string)$dataDir) ? $_pl : false;',
    function () use (&$n, $SS_USD, $Q_ORDER): bool {
        [, , $plans] = summary($SS_USD, $Q_ORDER, $n++);
        return $plans !== 0;
    });
$weakened('the tax line sent to South Sudan too',
    '. ($ugPlans !== false ? \'✅ \' . QuoteTaxLine::TEXT . "\n" : \'\')', '. (\'✅ \' . QuoteTaxLine::TEXT . "\n")',
    function () use (&$n, $SS_USD, $Q_ORDER, $gold): bool {
        [$t, , ] = summary($SS_USD, $Q_ORDER, $n++);
        return $t !== (string)$gold['summaries']['usd-order'];
    });
$weakened('the tax line never sent',
    '. ($ugPlans !== false ? \'✅ \' . QuoteTaxLine::TEXT . "\n" : \'\')', '. \'\'',
    function () use (&$n, $UG, $Q_ORDER, $TAXLINE): bool {
        [$t, , ] = summary($UG, $Q_ORDER, $n++);
        return strpos($t, $TAXLINE) === false;
    });
$weakened('the Uganda sign-off sent to South Sudan too',
    '. ($ugPlans !== false ? \'🛰️ *DishNet Uganda — Starlink, installation & support*\' : \'🚀 *DishNet Internet Services*\');',
    '. \'🛰️ *DishNet Uganda — Starlink, installation & support*\';',
    function () use (&$n, $SS_USD, $Q_ORDER, $gold): bool {
        [$t, , ] = summary($SS_USD, $Q_ORDER, $n++);
        return $t !== (string)$gold['summaries']['usd-order'];
    });
$weakened('the old sign-off kept for Uganda',
    '. ($ugPlans !== false ? \'🛰️ *DishNet Uganda — Starlink, installation & support*\' : \'🚀 *DishNet Internet Services*\');',
    '. \'🚀 *DishNet Internet Services*\';',
    function () use (&$n, $UG, $Q_ORDER, $SIGNOFF, $endsWith): bool {
        [$t, , ] = summary($UG, $Q_ORDER, $n++);
        return !$endsWith($t, $SIGNOFF);
    });
is_(glob($root . '/webhook.qsmut-*.php') === [], 'no weakened copy is left beside webhook.php');

// ── QF. 5.18.108 (root docs/77 §QF.5): the monthly fees, "then" only when every part is known, the active plan ──────────
// Driven through the real webhook.php, as every section here. Prices: the 10 Dec staff quotation's line prices (prices only);
// every other figure, name and id is fictitious.
// 5.18.109 (root docs/80 §FW.3.3, FW-D2): Support Charges is withheld, so no shipped kit carries a monthly fee and whQuoteFees
// (webhook.php, feeItems(__DIR__)) would read none. The monthly cases run on a test-only copy of the plugin: webhook.php copied,
// every other entry a symlink to this tree, and a catalogue whose kits also carry a fictitious monthly fee, Test Monthly Fee.
// Every name, price and id in the cases moves with it; the real tree's own truth follows them (QF29).
echo "\nQF. Part QF's staff summary (root docs/77 §QF.5) — under quote_fees_enabled, a monthly fee joins the first period (on a test-only catalogue)\n";
$qfRoot = $tmp . '/qf-root';
@mkdir($qfRoot . '/assets/shop', 0777, true);
foreach (array_diff((array)scandir($root), ['.', '..', 'webhook.php', 'assets']) as $qe) symlink($root . '/' . $qe, $qfRoot . '/' . $qe);
foreach (array_diff((array)scandir($root . '/assets'), ['.', '..', 'shop']) as $qe) symlink($root . '/assets/' . $qe, $qfRoot . '/assets/' . $qe);
foreach (array_diff((array)scandir($root . '/assets/shop'), ['.', '..', 'catalogue.json']) as $qe) symlink($root . '/assets/shop/' . $qe, $qfRoot . '/assets/shop/' . $qe);
copy($root . '/webhook.php', $qfRoot . '/webhook.php');
$qfCat = json_decode((string)file_get_contents($root . '/assets/shop/catalogue.json'), true);
foreach ($qfCat['items'] as &$qfIt) if (isset($qfIt['option'])) $qfIt['fees'][] = 'test-monthly-fee';
unset($qfIt);
$qfCat['items'][] = ['slug' => 'test-monthly-fee', 'kind' => 'fee', 'name' => 'Test Monthly Fee', 'match' => ['Test Monthly Fee'], 'period' => 'month'];
file_put_contents($qfRoot . '/assets/shop/catalogue.json', json_encode($qfCat));
file_put_contents($tmp . '/webhookfile', $qfRoot . '/webhook.php');
$qfPlan = fn(int $id, string $name, int $price, array $x = []): array =>
    $x + ['id' => $id, 'name' => $name, 'periods' => [['period' => 1, 'price' => $price, 'enabled' => true]]];
$qfProd = fn(int $id, string $name, int $price, array $x = []): array =>
    $x + ['id' => $id, 'name' => $name, 'price' => $price, 'unit' => 'Pc', 'taxable' => false, 'taxId' => null, 'invoiceLabel' => null];
$QF_PLANS = [$qfPlan(3, 'Residential (up to 350 Mbps)', 285185, ['isActive' => true]), $qfPlan(2, 'Starlink Residential Lite ( up to 100 Mbps)', 203704)];
$QF_PRODS = [$qfProd(43, 'Test Monthly Fee', 50000, ['unit' => 'Monthly']), $qfProd(59, 'Regulatory Fee', 437036, ['unit' => 'Time'])];
$QF_SET = ['service_plans' => $QF_PLANS, 'products' => $QF_PRODS];
$QF_UG = $UG + ['quote_fees_enabled' => '1'];
$Q_DEC10 = [
    ['label' => 'Starlink Standard Kit', 'quantity' => 1, 'price' => 1744000],
    ['label' => 'Residential (up to 350 Mbps)', 'quantity' => 1, 'price' => 285185],
    ['label' => 'Professional Installation', 'quantity' => 1, 'price' => 200000],
    ['label' => 'Regulatory Fee', 'quantity' => 1, 'price' => 437036],
    ['label' => 'Pivot Mount | Standard 4 and 4 X, Enterprise', 'quantity' => 1, 'price' => 377000],
    // 5.18.109 (root docs/80 §FW.3.3): Test Monthly Fee, the test-only catalogue's monthly fee (Support Charges withheld)
    ['label' => 'Test Monthly Fee', 'quantity' => 1, 'price' => 50000],
];
$qfSplit = function (string $t): string {   // the split lines and the total only
    return implode("\n", array_values(array_filter(explode("\n", $t), fn($l) => preg_match('/^(💰|🏷️)/u', $l) === 1)));
};
$qfLog = function (int $n, string $needle) use ($tmp): int {
    $rows = json_decode((string)@file_get_contents($tmp . '/data' . $n . '/webhook_log.json'), true);
    return count(array_filter(is_array($rows) ? $rows : [], fn($r) => strpos((string)($r['message'] ?? ''), $needle) !== false));
};
$QF_WANT20 = "💰 One-time: UGX 2,758,036\n💰 First month: UGX 335,185 (then UGX 335,185 per month)\n🏷️ *Total: UGX 3,093,221*";
[$t, $count, ] = summary($QF_UG, $Q_DEC10, 200, $QF_SET);
is_($count === 1 && $qfSplit($t) === $QF_WANT20, 'QF20 the 10 Dec six lines: One-time 2,758,036, First month 335,185 (then 335,185), Total 3,093,221', $qfSplit($t));
is_(strpos($t, "📦 Test Monthly Fee — UGX 50,000\n") !== false && strpos($t, '✅ Reply *YES* to proceed.') !== false, 'QF20 the item lines and the rest of the summary as before');
[$t, , ] = summary($UG, $Q_DEC10, 201, $QF_SET);
is_($qfSplit($t) === "💰 One-time: UGX 2,808,036\n💰 First month: UGX 285,185 (then UGX 285,185 per month)\n🏷️ *Total: UGX 3,093,221*",
    'QF21 the switch off: today\'s figures, Test Monthly Fee in One-time', $qfSplit($t));
[$t, , ] = summary($QF_UG, $Q_DEC10, 202, ['products' => [$qfProd(43, 'Test Monthly Fee', 50000, ['unit' => 'Monhtly'])] + $QF_PRODS] + $QF_SET);
is_($qfSplit($t) === $QF_WANT20, 'QF20 the unit "Monhtly": the catalogue decides, the same figures', $qfSplit($t));
$twin = [$QF_PLANS[0], $qfPlan(9, 'Residential (up to 350 Mbps)', 329000, ['isActive' => false]), $QF_PLANS[1]];
[$t, , ] = summary($QF_UG, $Q_DEC10, 203, ['service_plans' => $twin] + $QF_SET);
is_($qfSplit($t) === $QF_WANT20, 'QF22 an inactive twin at 329,000 after the active plan: "then" reads the active plan', $qfSplit($t));
[$t, , ] = summary($UG, $Q_DEC10, 204, ['service_plans' => $twin] + $QF_SET);
is_(strpos($t, '(then UGX 329,000 per month)') !== false, 'QF22 control: the switch off, the last match wins as today (329,000)', $qfSplit($t));
$twins = [$QF_PLANS[0], $qfPlan(9, 'Residential (up to 350 Mbps)', 329000, ['isActive' => true]), $QF_PLANS[1]];
[$t, , ] = summary($QF_UG, $Q_DEC10, 205, ['service_plans' => $twins] + $QF_SET);
is_($qfSplit($t) === "💰 One-time: UGX 2,758,036\n💰 First month: UGX 335,185\n🏷️ *Total: UGX 3,093,221*"
    && $qfLog(205, 'quotation summary:') === 1 && $qfLog(205, 'no single active price for the plan "residentialupto350mbps"') === 1 && $qfLog(205, '285') === 0,
    'QF23 two active twins: One-time and First month right, no "then" at all, one log line naming the key and no price', $qfSplit($t));
// 5.18.108 (root docs/77 §QF.13.6 C1): a twinned plan this quotation does not carry writes nothing and changes nothing
$otherTwins = array_merge($QF_PLANS, [$qfPlan(11, 'Business 50 GB', 400000, ['isActive' => true]), $qfPlan(12, 'Business 50 GB', 450000, ['isActive' => true])]);
[$t, , ] = summary($QF_UG, $Q_DEC10, 230, ['service_plans' => $otherTwins] + $QF_SET);
is_($qfSplit($t) === $QF_WANT20 && $qfLog(230, 'quotation summary:') === 0, 'QF23h two active twins of a plan this quotation does not carry: "then" as normal, no log line', $qfSplit($t));
$unknownPlan = $Q_DEC10; $unknownPlan[1]['label'] = 'Residential (up to 999 Mbps)';
[$t, , ] = summary($QF_UG, $unknownPlan, 206, $QF_SET);
[$t0, , ] = summary($UG, $unknownPlan, 207, $QF_SET);
is_($qfSplit($t) === '🏷️ *Total: UGX 3,093,221*' && $qfSplit($t) === $qfSplit($t0), 'QF23b no plan line recognised: no split, the Total byte-equal to today', $qfSplit($t));
[$t, , ] = summary($QF_UG, $Q_DEC10, 208, ['service_plans' => [$qfPlan(3, 'Residential (up to 350 Mbps)', 0, ['periods' => []]), $QF_PLANS[1]]] + $QF_SET);
is_(strpos($t, "💰 First month: UGX 335,185\n") !== false && strpos($t, '(then') === false, 'QF23c a recognised plan with no usable price: no "then"', $qfSplit($t));
$qfN = 209;   // each case its own number, so its own data directory and its own phone
// 5.18.109 (root docs/80 §FW.3.3): Test Monthly Fee, the test-only catalogue's monthly fee (Support Charges withheld)
foreach (['missing' => ['products' => [$QF_PRODS[1]]], 'duplicated' => ['products' => array_merge($QF_PRODS, [$qfProd(44, 'Test Monthly Fee', 60000)])],
          'unreadable' => ['products_down' => true]] as $what => $set) {
    [$t, , ] = summary($QF_UG, $Q_DEC10, $qfN++, $set + $QF_SET);
    is_(strpos($t, "💰 One-time: UGX 2,758,036\n💰 First month: UGX 335,185\n") !== false && strpos($t, '(then') === false,
        'QF23d the Test Monthly Fee product ' . $what . ': the split prints, no "then"', $qfSplit($t));
}
$disc = $Q_DEC10; $disc[5]['price'] = 40000;
[$t, , ] = summary($QF_UG, $disc, 220, $QF_SET);
is_($qfSplit($t) === "💰 One-time: UGX 2,758,036\n💰 First month: UGX 325,185 (then UGX 335,185 per month)\n🏷️ *Total: UGX 3,083,221*",
    'QF23e the Test Monthly Fee line discounted: First month uses the line, "then" the product\'s 50,000', $qfSplit($t));
foreach (['taxable' => ['taxable' => true], 'labelled otherwise' => ['invoiceLabel' => 'Monthly support']] as $what => $x) {
    [$t, , ] = summary($QF_UG, $Q_DEC10, $qfN++, ['products' => [$qfProd(43, 'Test Monthly Fee', 50000, $x), $QF_PRODS[1]]] + $QF_SET);
    is_(strpos($t, "💰 First month: UGX 335,185\n") !== false && strpos($t, '(then') === false, 'QF23f the Test Monthly Fee product ' . $what . ': no "then"', $qfSplit($t));
}
$own = [['label' => 'Residential (up to 350 Mbps)', 'quantity' => 1, 'price' => 285185], ['label' => 'Test Monthly Fee', 'quantity' => 1, 'price' => 50000]];
[$t, , ] = summary($QF_UG, $own, 240, $QF_SET);
is_($qfSplit($t) === "💰 First month: UGX 335,185 (then UGX 335,185 per month)\n🏷️ *Total: UGX 335,185*", 'QF23g a plan and Test Monthly Fee only: First month with "then", no One-time line', $qfSplit($t));
[$t, , ] = summary($UG, $own, 241, $QF_SET);
is_($qfSplit($t) === "💰 One-time: UGX 50,000\n💰 First month: UGX 285,185 (then UGX 285,185 per month)\n🏷️ *Total: UGX 335,185*", 'QF23g control: the switch off, today\'s bytes', $qfSplit($t));
$q3 = $Q_DEC10; $q3[1]['quantity'] = 3; $q3[1]['price'] = 285185; $q3[5]['quantity'] = 3;
$q3[1]['total'] = 855555; $q3[5]['total'] = 150000;
[$t, , ] = summary($QF_UG, $q3, 242, $QF_SET);
is_(strpos($t, "💰 First 3 months: UGX 1,005,555 (then UGX 335,185 per month)\n") !== false, 'QF24 three months of plan and of Test Monthly Fee: First 3 months, then one month of each', $qfSplit($t));
foreach ([[3, 1], [1, 3]] as [$pq, $sq]) {
    $q = $Q_DEC10; $q[1]['quantity'] = $pq; $q[5]['quantity'] = $sq;
    [$t, , ] = summary($QF_UG, $q, 243 + $pq, $QF_SET);
    is_(strpos($t, '💰') === false, "QF24b plan for {$pq}, Test Monthly Fee for {$sq}: no split, only the Total", $qfSplit($t));
}
[$t, , ] = summary($QF_UG, $Q_DEC10, 250, ['plans_down' => true] + $QF_SET);
is_(strpos($t, '💰') === false, 'QF25 uCRM cannot list its plans: no split, as today', $qfSplit($t));
[$t, , ] = summary($SS_USD + ['quote_fees_enabled' => '1'], $Q_ORDER, 251);
is_($t === (string)$gold['summaries']['usd-order'], 'QF26 South Sudan with the switch set: byte for byte its summary');
$srcQF = (string)file_get_contents($root . '/webhook.php');
$anchQF = ['                if ($ugPlans !== false) {', '$perMonth     += (float)($ugPlans[$pk] ?? 0);',
           '$ugPlans  = whQuoteIsUganda($config, (string)$dataDir) ? whQuotePlans($crm, $changeType) : false;',
           '. ($ugPlans !== false ? \'✅ \' . QuoteTaxLine::TEXT . "\n" : \'\')'];
is_(array_map(fn($a) => substr_count($srcQF, $a), $anchQF) === [1, 1, 1, 1], 'QF27 every anchor of section J occurs exactly once');

// QF28: the website feed under the switch, on Uganda, leaves an inactive plan out; an archived one on Uganda from the copy
require_once $root . '/lib/PublicPriceFeed.php';
$qfDir = $tmp . '/qf28'; @mkdir($qfDir, 0700, true);
$fp = [$qfPlan(3, 'Residential (up to 350 Mbps)', 285185), $qfPlan(9, 'Old Plan', 329000, ['isActive' => false]), $qfPlan(10, 'Archived Plan', 1, ['archived' => true])];
$names = fn(array $f): array => array_column($f['plans'], 'name');
is_($names(PublicPriceFeed::build($fp, [], $QF_UG, $qfDir)) === ['Residential (up to 350 Mbps)'], 'QF28 Uganda, the switch on: neither the inactive nor the archived plan is published');
is_($names(PublicPriceFeed::build($fp, [], $UG, $qfDir)) === ['Residential (up to 350 Mbps)', 'Old Plan'],
    'QF28 Uganda, the switch off: the inactive plan stays (today), the archived one is out from the copy');
is_($names(PublicPriceFeed::build($fp, [], $SS_USD + ['quote_fees_enabled' => '1'], $qfDir)) === ['Archived Plan', 'Residential (up to 350 Mbps)', 'Old Plan'],
    'QF28 South Sudan: every plan, as today');
is_($names(PublicPriceFeed::build($fp, [], $QF_UG)) === ['Archived Plan', 'Residential (up to 350 Mbps)', 'Old Plan'], 'QF28 no data directory: today\'s list');
foreach (['prices.php', 'shop.php'] as $cf) {
    is_(substr_count((string)file_get_contents($root . '/' . $cf), 'PublicPriceFeed::build($plans, $products, $config, $dataDir)') === 1, "QF28 {$cf} passes the data directory");
}

// The weakened copies of Part QF's summary (root docs/77 §QF.10.1 MQF8–MQF10, MQF20–MQF22, MQF52; §QF.13.6 MQF21b, MQF43b): each must be caught
$weakened('MQF8 monthly recognised by the uCRM unit, never the catalogue (the fee kept one-time)',
    "                    if (\$qfFees !== null && (\$qfFees[ShopCatalogue::nameKey((string)\$lbl)] ?? '') === 'month') {",
    "                    if (\$qfFees !== null && false) {",
    // 5.18.109 (root docs/80 §FW.3.3): Test Monthly Fee, the test-only catalogue's monthly fee (Support Charges withheld)
    function () use (&$n, $QF_UG, $Q_DEC10, $QF_SET, $qfSplit, $QF_WANT20): bool { [$t, , ] = summary($QF_UG, $Q_DEC10, $n++, $QF_SET); return $qfSplit($t) !== $QF_WANT20; }, $qfRoot);
// MQF9 as designed (the fee's quantity added to the plan quantities) is unobservable here: a split prints only when the fee's
// quantity equals the plan lines', so the first-period label cannot change. The rule that makes it so is weakened instead.
$weakened('MQF9 the monthly fee\'s quantity not compared with the plan lines\' (a one-month fee folded into First 3 months)',
    "                } elseif (\$feeQtys === [] || (count(\$qfQ) === 1 && \$qfFeeQ === \$qfQ)) {",
    "                } elseif (true) {",
    function () use (&$n, $QF_UG, $Q_DEC10, $QF_SET): bool { $q = $Q_DEC10; $q[1]['quantity'] = 3; [$t, , ] = summary($QF_UG, $q, $n++, $QF_SET); return strpos($t, '💰') !== false; }, $qfRoot);
$weakened('MQF10 the inactive twin still wins',
    "        } elseif (!isset(\$actives[\$k])) {",
    "        } elseif (true) {",
    function () use (&$n, $QF_UG, $Q_DEC10, $QF_SET, $twin, $qfSplit, $QF_WANT20): bool { [$t, , ] = summary($QF_UG, $Q_DEC10, $n++, ['service_plans' => $twin] + $QF_SET); return $qfSplit($t) !== $QF_WANT20; }, $qfRoot);
$weakened('MQF20 the fees folded into Monthly with no recognised plan line',
    "                if (\$planQtys === []) {\n                    \$hwTotal += \$feeMonthly;",
    "                if (\$planQtys === []) {\n                    \$monthlyTotal += \$feeMonthly; \$msg .= \"💰 First month: x\\n\";",
    function () use (&$n, $QF_UG, $unknownPlan, $QF_SET, $qfSplit): bool { [$t, , ] = summary($QF_UG, $unknownPlan, $n++, $QF_SET); return $qfSplit($t) !== '🏷️ *Total: UGX 3,093,221*'; }, $qfRoot);
$weakened('MQF21 a "then" made of the known parts',
    "                        if (\$fp === null) { if (is_array(\$qfThen)) whLog(\$changeType, 'quotation summary: the fee \"' . \$k . '\" has no usable uCRM product — sent without \"then\"'); \$thenUnknown = true; }",
    "                        if (\$fp === null) { }",
    function () use (&$n, $QF_UG, $Q_DEC10, $QF_SET, $QF_PRODS): bool { [$t, , ] = summary($QF_UG, $Q_DEC10, $n++, ['products' => [$QF_PRODS[1]]] + $QF_SET); return strpos($t, '(then') !== false; }, $qfRoot);
// 5.18.108 (root docs/77 §QF.13.6): MQF21's other half — the plan side, a "then" of the fee alone — caught by QF23 and QF23c both
$weakened('MQF21b a "then" made of the fee alone (the plan side never marks it unknown)',
    "                        if (\$pp === null || \$pp <= 0) { if (is_array(\$qfThen)) whLog(\$changeType, 'quotation summary: no single active price for the plan \"' . \$k . '\" — sent without \"then\"'); \$thenUnknown = true; }",
    "                        if (\$pp === null || \$pp <= 0) { }",
    function () use (&$n, $QF_UG, $Q_DEC10, $QF_SET, $twins, $qfPlan, $QF_PLANS): bool {
        [$t1, , ] = summary($QF_UG, $Q_DEC10, $n++, ['service_plans' => $twins] + $QF_SET);
        [$t2, , ] = summary($QF_UG, $Q_DEC10, $n++, ['service_plans' => [$qfPlan(3, 'Residential (up to 350 Mbps)', 0, ['periods' => []]), $QF_PLANS[1]]] + $QF_SET);
        return strpos($t1, '(then') !== false && strpos($t2, '(then') !== false;
    }, $qfRoot);
// 5.18.108 (root docs/77 §QF.13.6): MQF43's summary half — whQuoteFees takes a taxable or mislabelled fee's price — caught by QF23f
$weakened('MQF43b whQuoteFees uses an unfit Test Monthly Fee product\'s price',
    "        \$fees[ShopCatalogue::nameKey(\$f['name'])] = \$e['status'] === 'ok' ? (float)\$e['price'] : null;",
    "        \$fees[ShopCatalogue::nameKey(\$f['name'])] = count(\$hits) === 1 ? (float)\$hits[0]['price'] : null;",
    function () use (&$n, $QF_UG, $Q_DEC10, $QF_SET, $qfProd, $QF_PRODS): bool {
        // 5.18.109 (root docs/80 §FW.3.3): Test Monthly Fee, the test-only catalogue's monthly fee (Support Charges withheld)
        [$t, , ] = summary($QF_UG, $Q_DEC10, $n++, ['products' => [$qfProd(43, 'Test Monthly Fee', 50000, ['taxable' => true]), $QF_PRODS[1]]] + $QF_SET);
        return strpos($t, '(then') !== false;
    }, $qfRoot);
$weakened('MQF22 the fee\'s "then" taken from the quote line',
    "                        else \$then += (float)\$fp;",
    "                        else \$then += 40000.0;",
    function () use (&$n, $QF_UG, $disc, $QF_SET): bool { [$t, , ] = summary($QF_UG, $disc, $n++, $QF_SET); return strpos($t, '(then UGX 335,185 per month)') === false; }, $qfRoot);
$weakened('MQF52 the switch\'s split keeps the One-time gate: no First month without a one-time item',
    "                    if (\$monthlyTotal > 0) {\n                        \$msg .= \"💰 \" . whQuoteFirstLabel(\$planQtys)",
    "                    if (\$monthlyTotal > 0 && \$hwTotal > 0) {\n                        \$msg .= \"💰 \" . whQuoteFirstLabel(\$planQtys)",
    function () use (&$n, $QF_UG, $own, $QF_SET): bool { [$t, , ] = summary($QF_UG, $own, $n++, $QF_SET); return strpos($t, '💰 First month: UGX 335,185') === false; }, $qfRoot);
is_(glob($root . '/webhook.qsmut-*.php') === [], 'QF no weakened copy is left beside webhook.php');
// 5.18.109 (root docs/80 §FW.3.3, §FW.3.4): back to this tree — and its own truth: Support Charges is withheld, so under the
// switch a Support Charges line added by hand is an ordinary item, counted in One-time with the Regulatory Fee; the figures are
// the switch-off ones (QF21's on the test-only catalogue)
is_(glob($qfRoot . '/webhook.qsmut-*.php') === [], 'QF no weakened copy is left beside the test-only copy\'s webhook.php');
file_put_contents($tmp . '/webhookfile', $root . '/webhook.php');
$Q_DEC10_SC = $Q_DEC10; $Q_DEC10_SC[5]['label'] = 'Support Charges';
$QF_SET_SC = ['products' => [$qfProd(43, 'Support Charges', 50000, ['unit' => 'Monthly']), $qfProd(59, 'Regulatory Fee', 437036, ['unit' => 'Time'])]] + $QF_SET;
[$t, $count, ] = summary($QF_UG, $Q_DEC10_SC, 270, $QF_SET_SC);
is_($count === 1 && $qfSplit($t) === "💰 One-time: UGX 2,808,036\n💰 First month: UGX 285,185 (then UGX 285,185 per month)\n🏷️ *Total: UGX 3,093,221*",
    'QF29 this tree, the switch on: a hand-added Support Charges line counts in One-time with the Regulatory Fee (Support Charges withheld)', $qfSplit($t));
[$t0, , ] = summary($UG, $Q_DEC10_SC, 271, $QF_SET_SC);
is_($qfSplit($t) === $qfSplit($t0), 'QF29 …the same figures as with the switch off', $qfSplit($t0));

// ── I. the source ─────────────────────────────────────────────────────────
echo "\nI. The rule in the source\n";
$src = (string)file_get_contents($root . '/webhook.php');
is_(strpos($src, 'PublicPriceFeed::planKey(') !== false, 'Uganda finds the plan with the same rule as the price feed and the assistant');
is_(substr_count($src, "\"💰 Hardware: \"") === 1 && substr_count($src, "\"💰 Monthly: \"") === 1,
    'the old two lines remain, once — South Sudan\'s');

// ── M. 5.18.101's release boundary, on its own commit ──────────────────────
// 5.18.102 (re-pointed on purpose, never weakened, as tests/test_sales_numbers.php R was by 5.18.101): 5.18.101's delta is
// measured between its release commit, f2055baf (QS_M_REL), and 5.18.100's, 8ff469f5 (QS_M_BASE), both from Git — never
// the working tree, which a later release moves on. This tree is then held to f2055baf where 5.18.101's code lives:
// webhook.php byte for byte (5.18.102 must not change it: docs/71 §L.4; section G reads it).
echo "\nM. 5.18.101's release boundary: f2055baf (the 5.18.101 release commit) against 8ff469f5 (5.18.100's), from Git\n";
const QS_M_BASE = '8ff469f5';
const QS_M_REL  = 'f2055baf';
const QS_M_CODE = ['manifest.json', 'webhook.php'];
const QS_M_DOCS = ['SAFETY.md', 'tests/test_bank_boundaries.php', 'tests/test_cashbook_physical_list.php',
    'tests/test_distributor_apply.php', 'tests/test_distributor_link_ucrm.php', 'tests/test_distributor_notify.php',
    'tests/test_distributor_registry.php', 'tests/test_distributor_territory.php', 'tests/test_quote_company.php',
    'tests/test_quote_summary.php', 'tests/test_sales_numbers.php'];
$gitM = function (string $args) use ($root): ?array {
    $o = []; exec('git -C ' . escapeshellarg($root) . ' ' . $args . ' 2>/dev/null', $o, $rc);
    return $rc === 0 ? $o : null;
};
$showM = function (string $commit, string $rel) use ($root): ?string {
    $o = (string)shell_exec('git -C ' . escapeshellarg($root) . ' show ' . escapeshellarg($commit . ':dishnet-hybrid-sudan/' . $rel)
                           . ' 2>/dev/null; printf "\\n__RC=%s" "$?"');
    if (!preg_match('/\n__RC=(\d+)$/', $o, $m) || $m[1] !== '0') return null;
    return substr($o, 0, -strlen($m[0]));
};
$gdM = $gitM('diff --name-only --relative ' . escapeshellarg(QS_M_BASE) . ' ' . escapeshellarg(QS_M_REL) . ' -- .');
$wbM = $showM(QS_M_BASE, 'webhook.php');
$mbM = $showM(QS_M_BASE, 'manifest.json');
$wrM = $showM(QS_M_REL, 'webhook.php');
$mrM = $showM(QS_M_REL, 'manifest.json');
if ($gdM === null || $wbM === null || $mbM === null || $wrM === null || $mrM === null) {
    is_(false, 'M Git supplies ' . QS_M_BASE . ' and ' . QS_M_REL . ' — without them the boundary cannot be measured: a failure, never a skip');
} else {
    $allM = array_values(array_unique(array_filter($gdM, 'strlen')));
    sort($allM);
    $isDocM = function (string $rel): bool { return substr($rel, -3) === '.md' || in_array(explode('/', $rel)[0], ['tests', 'docs'], true); };
    $codeM = array_values(array_filter($allM, function ($r) use ($isDocM) { return !$isDocM($r); }));
    $docsM = array_values(array_filter($allM, $isDocM));
    $wantM = QS_M_DOCS; sort($wantM);
    is_($codeM === QS_M_CODE, 'M outside tests and documents ' . QS_M_REL . ' changes exactly manifest.json and webhook.php: no migration, no other runtime file',
        json_encode($codeM));
    is_($docsM === $wantM, 'M … and exactly the ' . count(QS_M_DOCS) . ' declared tests and documents',
        json_encode(['not declared' => array_values(array_diff($docsM, $wantM)), 'not changed' => array_values(array_diff($wantM, $docsM))]));
    $mwM = str_replace('    "version": "5.18.100",', '    "version": "5.18.101",', $mbM, $mnM);
    is_($mnM === 1 && $mwM === $mrM,
        'M ' . QS_M_REL . '\'s manifest.json is ' . QS_M_BASE . '\'s with one line changed, its version, 5.18.100 → 5.18.101');
    // webhook.php: put 5.18.100's line back in place of 5.18.101's block, and the file must be 8ff469f5's, byte for byte.
    $oldLineM = '            $msg .= "\n\n🚀 *DishNet Internet Services*";' . "\n";
    $endMarkM = ": '🚀 *DishNet Internet Services*');\n";
    $startM = strpos($wrM, '            // 5.18.101: Uganda signs off');
    $endM = $startM === false ? false : strpos($wrM, $endMarkM, $startM);
    $spanM = ($startM === false || $endM === false) ? '' : substr($wrM, $startM, $endM + strlen($endMarkM) - $startM);
    $backM = $spanM === '' ? null : substr($wrM, 0, $startM) . $oldLineM . substr($wrM, $startM + strlen($spanM));
    is_($backM !== null && substr_count($spanM, "\n") === 3 && substr_count($wbM, $oldLineM) === 1 && $backM === $wbM,
        'M ' . QS_M_REL . '\'s webhook.php is ' . QS_M_BASE . '\'s with one change: the sign-off line and its two lines of comment (3 lines for 1)');
    // 5.18.104 (root docs/73 §H.5.13): re-pointed on purpose, never weakened. Part P (P7) adds exactly two marked hunks to
    // whQuotationEmail (§H.5.8.2). Each is taken out, found by its own marker exactly once — from the start of its marker's
    // line through the first line after it that closes its block at the function body's indent — and what is left must be
    // f2055baf's webhook.php byte for byte. Every other byte is still held: a one-character change outside the hunks fails it.
    $p7OutM = function (string $src): ?string {
        foreach (['        // 5.18.104 (root docs/73 §H.5.8.2) P7: the agent who made this quote',
                  '        if ($p7 !== null) {   // 5.18.104 (root docs/73 §H.5.8.2) P7: the decision'] as $markM) {
            if (substr_count($src, $markM) !== 1) return null;
            $aM = strpos($src, $markM);
            if ($aM === false || ($aM > 0 && $src[$aM - 1] !== "\n")) return null;
            $zM = strpos($src, "\n        }\n", $aM);
            if ($zM === false) return null;
            $src = substr($src, 0, $aM) . substr($src, $zM + strlen("\n        }\n"));
        }
        return $src;
    };
    // 5.18.105 (root docs/74 §H.1.24, §H.3.2), re-pointed on purpose, never weakened: 5.18.105 changes webhook.php in nine
    // marked hunks (§H.1.11: the PluginLog loader after :129, and LN-16 … LN-23), so this tree's webhook.php is read in the
    // judged tree with 5.18.105 taken out against 994d660 (tests/fixtures/r105_revert.php, r105_file, built only from
    // $root); the two P7 hunks are then taken out as before, and every other byte is still held to f2055baf. The control
    // plants its one character in the raw file, outside every 5.18.105 marker's window (r105_planted_outside), and reads it
    // through the same layer (r105_revert_file, what r105_less applies to each declared file), which must leave it in place.
    // 5.18.105's own hunks are judged by tests/test_log_mask.php D.
    require_once __DIR__ . '/fixtures/r105_revert.php';
    $L105M = null; $why105M = '';
    try { $L105M = r105_file($root, $tmp . '/r105', 'webhook.php'); } catch (\RuntimeException $e105M) { $why105M = $e105M->getMessage(); }
    $rawM  = (string)@file_get_contents($root . '/webhook.php');
    $thisM = $L105M === null ? '' : (string)@file_get_contents($L105M);
    is_($L105M !== null && strpos($thisM, 'PluginLog') === false && substr_count($rawM, "require_once __DIR__ . '/lib/PluginLog.php';") === 1
        && $p7OutM($rawM) !== null && $p7OutM($rawM) !== $wrM,
        'M control: this tree\'s webhook.php with 5.18.105 taken out against ' . R105_BASE . ' (from Git) holds no PluginLog line; the raw file holds the loader once and, read without the layer, fails the check below', $why105M);
    is_($p7OutM($thisM) === $wrM,
        'M this tree\'s webhook.php, its two 5.18.104 P7 hunks (root docs/73 §H.5.8.2) taken out by their markers, is ' . QS_M_REL . '\'s, byte for byte (a later release must not change it unless it re-points this)');
    $offM = strpos($rawM, '"Quotation email sent to {$r[\'to\']}');
    $weakM = $offM === false ? null : substr_replace($rawM, 'q', $offM + 1, 1);
    $outM = 'not planted: the anchor is not in the raw file'; $layM = null; $leftM = -1;
    if ($weakM !== null) {
        $ctlM = $tmp . '/r105-ctl-M';
        @mkdir($ctlM, 0700, true);
        file_put_contents($ctlM . '/webhook.php', $weakM);
        $outM = r105_planted_outside($ctlM, 'webhook.php');
        // 5.18.108 (root docs/77 §QF.12), re-pointed on purpose, never weakened: 5.18.108 changes webhook.php in marked hunks
        // (§QF.5.2, §QF.5.3), so the planted copy is first read through the 5.18.108 layer — r108_revert_file against 771a3c1,
        // what r108_less applies to each declared file — which must leave the planted character in place (exactly one
        // unmarked hunk), then through 5.18.105's as before
        [$base108M, $why108M] = r108_base();
        if ($outM === '' && $base108M === null) $outM = $why108M;
        if ($outM === '') $outM = r108_planted_outside($ctlM, 'webhook.php');
        if ($outM === '') {
            [$t108M, $left108M] = r108_revert_file($base108M . '/webhook.php', $ctlM . '/webhook.php');
            file_put_contents($ctlM . '/webhook.php', $t108M);
            if ($left108M !== 1) $outM = 'the 5.18.108 layer left ' . $left108M . ' unmarked hunk(s), not exactly the planted one';
        }
        [$baseM, $whyBaseM] = r105_base();
        if ($outM === '' && $baseM !== null) [$layM, $leftM] = r105_revert_file($baseM . '/webhook.php', $ctlM . '/webhook.php');
        elseif ($outM === '') $outM = $whyBaseM;
    }
    is_($outM === '' && $leftM === 1 && $layM !== null && $p7OutM($layM) !== null && $p7OutM($layM) !== $wrM,
        'M control: the same comparison on a copy with one character changed outside the hunks fails — planted in the raw file, outside every 5.18.105 marker\'s window, and read through the layer, which leaves it (one unmarked hunk)', $outM);
    $lintM = [];
    $binsM = ['php ' . PHP_VERSION => PHP_BINARY];
    $w74M = trim((string)shell_exec('command -v php7.4 2>/dev/null'));
    if ($w74M !== '') $binsM['php7.4'] = $w74M;
    else echo "  note M limitation: php7.4 is not installed here; webhook.php's 5.18.101 line is plain string concatenation and a ternary, "
            . "valid PHP 5 — linted under PHP " . PHP_VERSION . " only, a stated limitation, not a pass\n";
    foreach ($binsM as $bn => $bin) {
        $o = []; exec(escapeshellarg($bin) . ' -l ' . escapeshellarg($root . '/webhook.php') . ' 2>&1', $o, $rc);
        if ($rc !== 0) $lintM[] = $bn;
    }
    is_($lintM === [], 'M php -l passes on webhook.php under ' . implode(', ', array_keys($binsM)), json_encode($lintM));
}

printf("\n%d passed, %d failed\n", $pass, $fail);
exit($fail === 0 ? 0 : 1);
