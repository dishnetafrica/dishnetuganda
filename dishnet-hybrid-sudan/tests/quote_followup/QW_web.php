<?php
declare(strict_types=1);
/**
 * Section QW of tests/test_quote_followup.php — 5.18.107's Part Q on the website chat (root docs/76 §D.4 "The website
 * chat"; the website cases of §L "Q"): the flag set by the worker's conditions except Part K's, the block after the
 * model's text or as the whole reply BEFORE the empty-reply check, the website's own line on a refusal, and today's path
 * when the flag is unset. TEST ONLY.
 *
 * The real web_chat.php is served over HTTP from a copy of the judged tree. The copy differs in one line only — the
 * provider's URL, read from QW_OPENAI_URL — so the brain's call reaches a fake chat-completions endpoint that answers
 * the text scripted for it. The same fake serves uCRM's service-plans and products to the real DishNetTools (ucrm.json
 * points there). Every product, plan, price and visitor is fictitious (section Q's rows).
 */

/** The fake's script: chat completions (scripted, the system prompt recorded), uCRM plans and products, test controls. */
function qw_fake_source(): string
{
    return <<<'PHPSRC'
<?php
$sf = sys_get_temp_dir() . '/qw_fake_' . ($_SERVER['SERVER_PORT'] ?? '0') . '.json';
$st = is_file($sf) ? (json_decode((string)file_get_contents($sf), true) ?: []) : [];
$st += ['next' => [], 'prompts' => [], 'plans' => [], 'products' => [], 'end_install' => ''];
$path = (string)parse_url((string)($_SERVER['REQUEST_URI'] ?? '/'), PHP_URL_PATH);
$save = function () use ($sf, &$st) { file_put_contents($sf, json_encode($st)); };
header('Content-Type: application/json');
if ($path === '/__test/ping') { echo json_encode(['marker' => 'FAKE-QW-TEST']); return; }
if ($path === '/__test/reset') { $st = ['next' => [], 'prompts' => [], 'plans' => [], 'products' => [], 'end_install' => '']; $save(); echo '{}'; return; }
if ($path === '/__test/set') { $st = array_merge($st, json_decode((string)file_get_contents('php://input'), true) ?: []); $save(); echo '{}'; return; }
if ($path === '/__test/state') { echo json_encode($st); return; }
if ($path === '/v1/chat/completions') {
    $in = json_decode((string)file_get_contents('php://input'), true) ?: [];
    $st['prompts'][] = (string)($in['messages'][0]['content'] ?? '');
    $text = (string)(array_shift($st['next']) ?? '');
    if ($st['end_install'] !== '') {   // the installation record ends while the model writes (a refusal at reply time)
        $s = new PDO('sqlite:' . $st['end_install']);
        $s->exec("DELETE FROM [ucrm_catalogue] WHERE data LIKE '%\"kind\":\"install\"%'");
        $st['end_install'] = '';
    }
    $save();
    echo json_encode(['choices' => [['message' => ['content' => $text]]], 'usage' => ['prompt_tokens' => 1, 'completion_tokens' => 1]]);
    return;
}
if (preg_match('#/api/v2\.1/service-plans$#', $path)) { echo json_encode($st['plans']); return; }
if (preg_match('#/api/v2\.1/products$#', $path)) { echo json_encode($st['products']); return; }
http_response_code(404); echo '{}';
PHPSRC;
}

/** The fake, started once per run; its base URL ('' when it would not start). */
function qw_fake(QfCtx $ctx): string
{
    static $base = null;
    if ($base !== null) { qf_http('GET', $base . '/__test/reset'); return $base; }
    $f = $ctx->dir('qw-fake') . '/fake_qw.php';
    file_put_contents($f, qw_fake_source());
    [$port] = qf_serve(escapeshellarg($f), function (int $p): bool {
        return strpos(qf_http('GET', "http://127.0.0.1:{$p}/__test/ping", null, [], 2)[2], 'FAKE-QW-TEST') !== false;
    }, 14600);
    $base = $port === 0 ? '' : "http://127.0.0.1:{$port}";
    return $base;
}

/** section Q's rows as uCRM itself answers them: service plans and products, the accessories among the products. */
function qw_ucrm(array $rows): array
{
    // 5.18.107 (root docs/76 §D.2; review R3): service plans as uCRM v2.1 sends them — no top-level price, one enabled 1-month
    // period — so DishNetTools::mapServicePlan reads period_months 1, as on the live install
    $plans = array_map(function ($p) { return ['id' => $p['id'], 'name' => $p['name'], 'periods' => [['period' => 1, 'enabled' => true, 'price' => $p['price']]], 'isActive' => true]; }, $rows['products']);
    $prods = array_map(function ($p) { return ['id' => $p['id'], 'name' => $p['name'], 'price' => $p['price'], 'unit' => 'Pc']; },
                       array_merge($rows['hardware'], $rows['accessories']));
    return ['plans' => $plans, 'products' => $prods];
}

/**
 * A copy of the judged tree serving web_chat.php, its settings $cfg, the installation as $how; [base url, data dir].
 * The copy's one change is the provider URL; it is asserted to occur exactly once.
 */
function qw_site(QfCtx $ctx, string $fake, string $tag, array $cfg, string $how = 'direct'): array
{
    $root = $ctx->dir('qw-' . $tag) . '/plugin';
    @mkdir($root, 0777, true);
    exec('cp -R ' . escapeshellarg($ctx->tree()) . '/. ' . escapeshellarg($root) . '/ 2>/dev/null');
    foreach (glob($root . '/data/*') ?: [] as $f) if (is_file($f)) unlink($f);
    @mkdir($root . '/data', 0777, true);
    $brain = $root . '/lib/DishNetAiBrain.php';
    $src = (string)file_get_contents($brain);
    $old = "\$this->http('https://api.openai.com/v1/chat/completions', [";
    if (substr_count($src, $old) !== 1) return ['', ''];
    file_put_contents($brain, str_replace($old, "\$this->http((string)(getenv('QW_OPENAI_URL') ?: 'https://api.openai.com/v1/chat/completions'), [", $src));
    file_put_contents($root . '/ucrm.json', json_encode(['pluginDataDir' => $root . '/data', 'ucrmLocalUrl' => $fake, 'pluginAppKey' => 'test-app-key-qw']));
    require_once $ctx->tree() . '/lib/StoreInterface.php';
    require_once $ctx->tree() . '/lib/SqliteStore.php';
    $s = SqliteStore::create($root . '/data');
    $s->save('kyc_config.json', $cfg + ['web_chat_enabled' => true, 'web_chat_whatsapp' => '+256700000999', 'tenant_profile' => 'uganda',
        'currency_code' => 'UGX', 'ai_provider' => 'openai', 'openai_api_key' => 'test-key-never-called', 'timezone' => QF_TZ,
        'connection_quote_enabled' => '1', 'ai_hardware_expert' => '1', 'catalogue_cache_seconds' => 0]);
    qc_install(['store' => $s], $how);
    [$port] = qf_serve('-t ' . escapeshellarg($root), function (int $p): bool {
        return qf_http('GET', "http://127.0.0.1:{$p}/web_chat.php?probe=1", null, [], 3)[0] === 200;
    }, 15400, ['QW_OPENAI_URL' => $fake . '/v1/chat/completions']);
    return [$port === 0 ? '' : "http://127.0.0.1:{$port}", $root . '/data'];
}

/** One visitor message to the website chat, the model answering $raw; [the answer's JSON, the system prompt the model got]. */
function qw_ask(string $site, string $fake, string $raw, string $message = 'How much to get Starlink installed? (test)', array $set = []): array
{
    qf_http('POST', $fake . '/__test/set', ['next' => [$raw], 'prompts' => []] + $set);
    [, $json] = qf_http('POST', $site . '/web_chat.php', ['message' => $message, 'session' => bin2hex(random_bytes(16))], [], 30);
    $st = qf_http('GET', $fake . '/__test/state')[1];
    return [is_array($json) ? $json : [], (string)($st['prompts'][0] ?? '')];
}

$QF_SECTIONS['QW'] = ['title' => 'Part Q: the website chat — the flag, the block before the empty-reply check, the website\'s own line, today\'s path when unset (5.18.107, root docs/76 §D.4)', 'run' => function (QfCtx $ctx) {
    // the classes these cases name, from the judged tree: a weakened copy runs this section alone
    foreach (['ConnectionQuote', 'QuoteInPlay'] as $l) require_once $ctx->tree() . '/lib/' . $l . '.php';
    $fake = qw_fake($ctx);
    $ctx->t($fake !== '', 'QW00 control: the fake model and uCRM answer');
    if ($fake === '') return;
    $u = qw_ucrm(qc_rows());
    $prime = function () use ($fake, $u) { qf_http('POST', $fake . '/__test/set', $u); };

    $ctx->run('QW01 the flag set: the prompt offers <<QUOTATION>>; the model\'s sentence, then the block, from the same rows the flag was set with', function () use ($ctx, $fake, $prime) {
        $prime();
        [$site] = qw_site($ctx, $fake, 'qw01', []);
        $ctx->t($site !== '', 'QW01 control: the copy serves web_chat.php');
        [$j, $p] = qw_ask($site, $fake, "Here are our two options.\n<<QUOTATION>>");
        $ctx->eq([$j['reply'] ?? null, $j['escalate'] ?? null], ["Here are our two options.\n\n" . qc_block(), false], 'QW01 the reply');
        $ctx->t(strpos($p, '  <<QUOTATION>>  ') !== false && strpos($p, QP_PREC) !== false, 'QW01 the offer and its precedence reached the model');
    });

    $ctx->run('QW02 a marker alone, with and without <<ESCALATE>>, is never bailed: the block is the reply; with escalate, the hand-over is flagged', function () use ($ctx, $fake, $prime) {
        $prime();
        [$site] = qw_site($ctx, $fake, 'qw02', []);
        [$a] = qw_ask($site, $fake, '<<QUOTATION>>');
        [$b] = qw_ask($site, $fake, "<<QUOTATION>>\n<<ESCALATE wants a visit>>");
        $ctx->eq([[$a['ok'] ?? null, $a['reply'] ?? null, $a['escalate'] ?? null], [$b['ok'] ?? null, $b['reply'] ?? null, $b['escalate'] ?? null]],
                 [[true, qc_block(), false], [true, qc_block(), true]], 'QW02 the block both times, the hand-over only with escalate');
    });

    $ctx->run('QW03 a refusal at reply time (the installation record ends while the model writes): the website\'s own line, escalated — never the colleague line the widget cannot receive', function () use ($ctx, $fake, $prime) {
        $prime();
        [$site, $data] = qw_site($ctx, $fake, 'qw03', []);
        [$j] = qw_ask($site, $fake, "Here are the options.\n<<QUOTATION>>", 'How much? (test)', ['end_install' => $data . '/plugin.sqlite3']);
        $ctx->eq([$j['reply'] ?? null, $j['escalate'] ?? null], ["Here are the options.\n\n" . ConnectionQuote::WEB_LINE, true], 'QW03 the sentence, the website line, escalated');
        $ctx->t(strpos((string)($j['reply'] ?? ''), ConnectionQuote::COLLEAGUE_LINE) === false, 'QW03 not the WhatsApp colleague line');
    });

    $ctx->run('QW04 the flag unset (the switch off, or the installation unset): no offer, the marker stripped as today, a marker-only reply takes today\'s bail', function () use ($ctx, $fake, $prime) {
        $prime();
        [$off] = qw_site($ctx, $fake, 'qw04', ['connection_quote_enabled' => '0']);
        [$j, $p] = qw_ask($off, $fake, '<<QUOTATION>>');
        $ctx->eq([$j['ok'] ?? null, $j['reason'] ?? null, strpos($p, '<<QUOTATION>>') === false],
                 [false, 'escalated', true], 'QW04 the switch off: today\'s bail, and no offer in the prompt');
        [$j2] = qw_ask($off, $fake, "Our prices are in the plans.\n<<QUOTATION>>");
        $ctx->eq($j2['reply'] ?? null, 'Our prices are in the plans.', 'QW04 the switch off: the text alone, the marker stripped');
        [$none] = qw_site($ctx, $fake, 'qw04b', [], 'none');
        [$j3, $p3] = qw_ask($none, $fake, "Prices.\n<<QUOTATION>>");
        $ctx->eq([$j3['reply'] ?? null, strpos($p3, '<<QUOTATION>>') === false], ['Prices.', true], 'QW04 the installation unset: not offered, the marker stripped');
    });

    $ctx->run('QW05 the visitor\'s typed phone is never used to look a quotation up: with Part K on and a live quotation under that number, the flag and the block are as without it', function () use ($ctx, $fake, $prime) {
        $prime();
        $k = ['quoted_no_prices_enabled' => '1', 'quote_tracking_enabled' => '1'];
        [$site, $data] = qw_site($ctx, $fake, 'qw05', $k);
        // a live quotation under the number the visitor types (fictitious); the control: Part K's own lookup finds it
        $pdo = new \PDO('sqlite:' . $data . '/plugin.sqlite3');
        $pdo->setAttribute(\PDO::ATTR_ERRMODE, \PDO::ERRMODE_EXCEPTION);
        kr_quoted(['pdo' => $pdo], '256700000777', 'QW-505');
        $live = QuoteInPlay::forPhone($pdo, $k + ['tenant_profile' => 'uganda', 'currency_code' => 'UGX', 'timezone' => QF_TZ], $data, '256700000777', time());
        $ctx->t(is_array($live) && ($live['ref'] ?? '') === 'QW-505', 'QW05 control: Part K\'s lookup finds the live quotation under that number', json_encode($live));
        [$j, $p] = qw_ask($site, $fake, "Here you are.\n<<QUOTATION>>", 'My number is 0700000777, how much? (test)');
        $ctx->eq([$j['reply'] ?? null, strpos($p, '  <<QUOTATION>>  ') !== false, strpos($p, 'QUOTATION ALREADY SENT') === false],
                 ["Here you are.\n\n" . qc_block(), true, true], 'QW05 offered, the block placed, no quotation block');
    });

    $ctx->run('QW06 South Sudan: the switch and everything else on, the website never offers the marker and strips it as today (on()\'s Uganda gate, and beneath it the installation lookup, off outside Uganda)', function () use ($ctx, $fake, $prime) {
        $prime();
        [$site] = qw_site($ctx, $fake, 'qw06', ['tenant_profile' => 'south-sudan', 'currency_code' => 'SSP', 'timezone' => implode('/', ['Africa', 'Juba']),
                                                 'ai_sales_on_all_numbers' => '1']);
        $ctx->t($site !== '', 'QW06 control: the copy serves web_chat.php');
        [$j, $p] = qw_ask($site, $fake, "Prices.\n<<QUOTATION>>");
        $ctx->eq([$j['reply'] ?? null, $p !== '', strpos($p, '<<QUOTATION>>') === false],
                 ['Prices.', true, true], 'QW06 South Sudan: the model was asked, no offer in its prompt, the marker stripped');
    });
}];
