<?php
declare(strict_types=1);
/**
 * Section US of tests/test_quote_followup.php — 5.18.109's Part U, a customer's standing in the prompt (root docs/81 §Z.2;
 * the cases of §Z.2.3, VU-10, VU-23, VU-30, VU-35). TEST ONLY.
 *
 * The classifier (lib/CustomerStanding.php), the contract (BrainContext), the brain's three sites (the posture, the one
 * CUSTOMER line, the support number's status words) and — through the real AI reply worker in this process, its model
 * replaced by one that records the context and the prompt it was given — the strict read on the sales and support lines,
 * the accounts number's `unknown`, the outage, and the recompute after Part E's own read. The golden prompts with the
 * switch off are section G of tests/test_sales_numbers.php, unchanged.
 *
 * Every person and number is fictitious: the customers are 2567000123xx.
 */

const US_SIGNUP   = 'THIS PERSON IS IN OUR BILLING SYSTEM BUT HAS NO ACTIVE SERVICE YET';
const US_FORMER   = 'THIS PERSON WAS A DISHNET CUSTOMER; THEIR SERVICE HAS ENDED.';
const US_EXISTING = 'THIS IS AN EXISTING DISHNET CUSTOMER (matched in our billing system).';

/**
 * A uCRM client that answers from memory and records each path in $log. $answers: the services answers, one per read,
 * the last repeated ('fail' answers null, 'malformed' a row with no status). $client: merged into the client record
 * (clientType 2, isLead false by default); null answers the client read with null (identity keeps the index row).
 */
function us_crm(array $answers, ?array $client, \ArrayObject $log)
{
    return new class('http://127.0.0.1:9', 'us-key', $answers, $client, $log) extends CrmApiClient {
        private $ans; private $cl; private $log; private $n = 0;
        public function __construct(string $u, string $k, array $ans, ?array $cl, \ArrayObject $log) { parent::__construct($u, $k); $this->ans = $ans; $this->cl = $cl; $this->log = $log; }
        public function withTimeouts(int $connectSeconds, int $totalSeconds): self { $this->log->append('timeouts:' . $connectSeconds . ',' . $totalSeconds); return $this; }
        public function get(string $path): ?array
        {
            $this->log->append($path);
            if (preg_match('#^clients/\d+/services#', $path)) {
                $a = $this->ans[min($this->n++, count($this->ans) - 1)];
                return $a === 'fail' ? null : ($a === 'malformed' ? [['id' => 1, 'servicePlanName' => 'Standard (test)']] : $a);
            }
            if (preg_match('#^clients/(\d+)$#', $path, $m)) {
                return $this->cl === null ? null : $this->cl + ['id' => (int)$m[1], 'firstName' => 'Test', 'lastName' => 'Customer', 'clientType' => 2, 'isLead' => false];
            }
            return [];
        }
    };
}

/**
 * One run of the real worker on book $b, uCRM from us_crm. [run summary, output, the contexts the model was given, the
 * prompts built from them, the uCRM paths asked, the price-list reads]. 5.18.109 (root docs/81 §R.4 VU-30): $products, when
 * given, is the price list the tools answer (getProducts counted), and $reply the model's answer.
 */
function us_work(QfCtx $ctx, array $b, array $cfg, array $answers, ?array $client = [], ?array $products = null, string $reply = 'The assistant answered (test).'): array
{
    qx_boot($ctx);
    require_once $ctx->tree() . '/lib/ExistingCustomer.php';
    require_once $ctx->tree() . '/lib/CustomerStanding.php';
    $log = new \ArrayObject();
    putenv('DN_DATA_DIR=' . $b['data']);
    $out = '';
    try {
        $w = new AiReplyWorker($b['store'], $cfg, 30, 10);
        $brain = new class($cfg) extends DishNetAiBrain {
            public $ctxs = []; public $prompts = []; public $answer = '';
            public function isConfigured(): bool { return true; }
            public function reply(array $context): array { $this->ctxs[] = $context; $this->prompts[] = $this->promptPreview($context); return ['reply' => $this->answer]; }
            public function getLastUsage(): array { return []; }
        };
        $brain->answer = $reply;
        $rb = new \ReflectionProperty(AiReplyWorker::class, 'brain'); $rb->setAccessible(true); $rb->setValue($w, $brain);
        if ($products === null) {
            $tools = new DishNetTools($b['store'], $cfg, $ctx->tree());
        } else {
            $tools = new class($b['store'], $cfg, $ctx->tree()) extends DishNetTools {
                public $rows = []; public $calls = 0;
                public function getProducts(int $limit = 200): array { $this->calls++; return ['ok' => true, 'data' => $this->rows, 'error' => '']; }
            };
            $tools->rows = $products;
        }
        $rc = new \ReflectionProperty(DishNetTools::class, 'crm'); $rc->setAccessible(true); $rc->setValue($tools, us_crm($answers, $client, $log));
        $rt = new \ReflectionProperty(AiReplyWorker::class, 'tools'); $rt->setAccessible(true); $rt->setValue($w, $tools);
        ob_start();
        try { $r = $w->run(); } finally { $out = (string)ob_get_clean(); }
    } finally {
        putenv('DN_DATA_DIR');
    }
    return [$r, $out, $brain->ctxs, $brain->prompts, $log->getArrayCopy(), $products === null ? null : $tools->calls];
}

/** A book with Part U on (Part E off unless $extra says so), a client 7 for $phone in the index, and one inbound turn. */
function us_turn(QfCtx $ctx, string $evo, string $tag, string $phone, string $chan = 'sales', array $extra = [], array $index = []): array
{
    $b = $ctx->book($extra + ['evo_api_url' => $evo, 'evo_api_key' => 'fake-key-us', 'customer_standing_enabled' => '1'] + QF_UG, $tag);
    qf_set_files($b, qx_wcfg($b));
    require_once $ctx->tree() . '/lib/ClientSearchIndex.php';
    ClientSearchIndex::upsertMany($b['pdo'], [ClientSearchIndex::rowFor($index + ['id' => 7, 'firstName' => 'Test', 'lastName' => 'Customer 7', 'contacts' => [['phone' => $phone]]])]);
    $conv = qf_conv($b['pdo'], $phone, $chan, null, 'new');
    qx_inbound($b, $conv, $phone, 'Hello, a question please (test)', gmdate('Y-m-d H:i:s', time() - 60), $chan);
    return [$b, $conv];
}

/** The services reads among the paths, and the short (3, 5) ones. */
function us_reads(array $paths): array
{
    return [count(array_filter($paths, function ($p) { return (bool)preg_match('#^clients/\d+/services#', $p); })),
            count(array_filter($paths, function ($p) { return $p === 'timeouts:3,5'; }))];
}

/** The CUSTOMER block's lines of a prompt. */
function us_customer_lines(string $prompt): array
{
    $i = strpos($prompt, "\nCUSTOMER:\n");
    if ($i === false) return [];
    $rest = substr($prompt, $i + strlen("\nCUSTOMER:\n"));
    $out = [];
    foreach (explode("\n", $rest) as $l) { if (strpos($l, '- ') !== 0) break; $out[] = $l; }
    return $out;
}

$QF_SECTIONS['US'] = ['title' => 'Part U: a customer\'s standing in the prompt (root docs/81 §Z.2)', 'run' => function (QfCtx $ctx) {
    qx_boot($ctx);
    $tree = $ctx->tree();
    foreach (['ExistingCustomer', 'CustomerStanding', 'BrainContext', 'ShopBotPayload'] as $l) require_once $tree . '/lib/' . $l . '.php';
    $evo = qf_fake_evo();
    $ctx->t($evo !== '', 'US00 control: the fake Evolution answers');
    if ($evo === '') return;
    $LIVE = [['id' => 101, 'status' => 1, 'servicePlanName' => 'Standard (test)']];
    $SUSP = [['id' => 102, 'status' => 3, 'servicePlanName' => 'Standard (test)']];
    $END  = [['id' => 103, 'status' => 2, 'servicePlanName' => 'Standard (test)']];
    $OBS  = [['id' => 104, 'status' => 5, 'servicePlanName' => 'Old (test)']];
    $ZERO = [['id' => 105, 'status' => 0, 'servicePlanName' => 'Being set up (test)']];
    $cfgOf = function (array $b, array $extra = []) { return qx_wcfg($b, $extra + ['customer_standing_enabled' => '1']); };

    $ctx->run('US01 the classifier: each kind of client gives its standing; uCRM\'s own lead flag, never clientType', function () use ($ctx, $LIVE, $SUSP, $END, $OBS, $ZERO) {
        $of = function ($rows, $lead) { return CustomerStanding::of($rows, $lead); };
        $ctx->eq([$of($LIVE, false), $of($SUSP, false), $of($LIVE, true), $of(array_merge($END, $LIVE), null)],
                 ['existing', 'existing', 'existing', 'existing'], 'US01 a live service (1 or 3), a lead\'s included: existing');
        $ctx->eq([$of($END, false), $of(array_merge($END, $OBS), true), $of($OBS, null)], ['former', 'former', 'former'],
                 'US01 every service at 2 or 5: former (5, obsolete, is not "still a customer")');
        $ctx->eq([$of([], true), $of([], false), $of([], null)], ['lead', 'registered', 'registered'], 'US01 no service: lead on uCRM\'s flag, otherwise registered');
        $ctx->eq([$of($ZERO, false), $of(array_merge($END, $ZERO), false)], ['other', 'other'], 'US01 a service at another code and none live: other');
        $ctx->eq($of(null, true), 'unknown', 'US01 not read: unknown');
        $lf = function (array $raw) { return CustomerStanding::leadFlag(['is_lead' => true, '_raw' => $raw]); };
        $ctx->eq([$lf(['isLead' => true]), $lf(['isLead' => false, 'clientType' => 1]), $lf(['is_lead' => 1]), $lf(['is_lead' => 0]), $lf(['is_lead' => null]), $lf(['clientType' => 1]), $lf([])],
                 [true, false, true, false, null, null, null], 'US01 the lead flag: isLead, or the index row\'s is_lead; clientType 1 and the folded is_lead are never read');
        $ctx->eq(CustomerStanding::VALUES, BrainContext::STANDINGS, 'US01 the classifier\'s six values are the contract\'s');
    });

    $ctx->run('US02 the contract: customer gains exactly the leaf standing; only the six values travel; absent unless computed; the external payload never carries it', function () use ($ctx) {
        $ctx->eq(BrainContext::CONTRACT['customer'], ['name', 'is_lead', 'has_service', 'standing'], 'US02 CONTRACT[customer]');
        $build = function (array $cust) { return BrainContext::build('identified', ['customer' => $cust + ['name' => 'Test Customer'], 'channel' => 'sales', 'message' => 'hi']); };
        $got = [];
        foreach (BrainContext::STANDINGS as $s) $got[$s] = $build(['standing' => $s])['customer']['standing'] ?? null;
        $ctx->eq($got, array_combine(BrainContext::STANDINGS, BrainContext::STANDINGS), 'US02 each of the six travels as itself');
        $ctx->eq([array_key_exists('standing', $build(['standing' => 'customer'])['customer']), array_key_exists('standing', $build(['standing' => 1])['customer']),
                  array_keys($build(['is_lead' => true])['customer'])], [false, false, ['name', 'is_lead']], 'US02 any other value is dropped; absent when the caller computed none');
        $ctx->eq(array_keys(DishNetAiBrain::STANDING_LINES), BrainContext::STANDINGS, 'US02 the brain has one line for each of the six');
        $pl = ShopBotPayload::project(['identity_state' => 'identified', 'channel' => 'sales', 'message' => 'hi',
                                       'customer' => ['name' => 'Test Customer', 'is_lead' => false, 'standing' => 'former', '_raw' => ['isLead' => false]]]);
        $ctx->eq(array_keys((array)($pl['customer'] ?? [])), ['name', 'is_lead'], 'US02 the external brain\'s payload carries no standing (and no has_service it was not given)');
    });

    $ctx->run('US03 the brain: one CUSTOMER line per standing in place of Status and Service; the posture follows it; with no standing, today\'s lines', function () use ($ctx) {
        $brain = new DishNetAiBrain(['openai_api_key' => 'x', 'ai_provider' => 'openai']);
        $p = function (array $cust, string $chan = 'sales') use ($brain) {
            return $brain->promptPreview(['channel' => $chan, 'message' => 'hi', 'identity_state' => 'identified', 'customer' => $cust + ['name' => 'Test Customer']]);
        };
        foreach (DishNetAiBrain::STANDING_LINES as $s => $line) {
            $pr = $p(['is_lead' => true, 'has_service' => false, 'standing' => $s]);
            $ctx->eq(us_customer_lines($pr), ['- Name: Test Customer', '- Status: ' . $line], "US03 {$s}: the one line, no Status-from-is_lead and no Service line");
        }
        $posture = function (string $pr) {
            return [strpos($pr, US_EXISTING) !== false, strpos($pr, US_SIGNUP) !== false, strpos($pr, US_FORMER) !== false];
        };
        $want = ['existing' => [true, false, false], 'unknown' => [true, false, false], 'lead' => [false, true, false], 'registered' => [false, true, false],
                 'other' => [false, true, false], 'former' => [false, false, true]];
        $got = [];
        foreach (array_keys($want) as $s) $got[$s] = $posture($p(['is_lead' => false, 'has_service' => true, 'standing' => $s]));
        $ctx->eq($got, $want, 'US03 the posture: existing and unknown service mode; lead, registered and other the sign-up posture; former its own');
        $fp = $p(['is_lead' => true, 'has_service' => false, 'standing' => 'former']);
        $ctx->t(strpos($fp, 'sign-up in progress') === false && strpos($fp, 'Do not assume a quotation was sent.') !== false
                && strpos($fp, 'emit <<ESCALATE reason>> when they want to reconnect') !== false,
                'US03 former: welcomed, escalated on reconnecting, no quotation assumed, and no sign-up text anywhere');
        $up = $p(['is_lead' => true, 'standing' => 'unknown']);
        $ctx->t(strpos($up, 'sign-up in progress') === false, 'US03 unknown: no sign-up text anywhere');
        $ctx->eq([us_customer_lines($p(['is_lead' => true, 'has_service' => false])), us_customer_lines($p(['is_lead' => false]))],
                 [['- Name: Test Customer', '- Status: Prospect, not yet a customer', '- Service: none active yet — sign-up in progress'], ['- Name: Test Customer', '- Status: Existing customer']],
                 'US03 control: with no standing, today\'s Status and Service lines');
        $ctx->eq($posture($p(['is_lead' => false, 'has_service' => false])), [false, true, false], 'US03 control: with no standing, has_service false is the sign-up posture, as today');
        $sup = function (bool $standing) use ($brain) {
            $c = ['name' => 'Test Customer', 'is_lead' => false] + ($standing ? ['standing' => 'existing'] : []);
            return $brain->promptPreview(['channel' => 'support', 'message' => 'hi', 'identity_state' => 'identified', 'customer' => $c,
                'services' => [['name' => 'A (test)', 'status' => 1], ['name' => 'B (test)', 'status' => 2], ['name' => 'C (test)', 'status' => 3], ['name' => 'D (test)', 'status' => 7]]]);
        };
        $ctx->t(strpos($sup(true), "- A (test) — active\n- B (test) — ended\n- C (test) — suspended\n- D (test) — status 7\n") !== false,
                'US03 support with a standing: active, ended, suspended; another code keeps "status N"', $sup(true));
        $ctx->t(strpos($sup(false), "- A (test) — status 1\n- B (test) — status 2\n- C (test) — status 3\n") !== false,
                'US03 support with no standing (Part U off): "status N", as today');
    });

    $ctx->run('US04 the switch off: no standing, today\'s read and today\'s lines — a failed read is still "no service" and the sign-up posture', function () use ($ctx, $evo) {
        qf_http('POST', $evo . '/__test/reset');
        [$b] = us_turn($ctx, $evo, 'us04', '256700012304', 'sales', ['customer_standing_enabled' => '0']);
        [, $out, $cx, $pr, $paths] = us_work($ctx, $b, qx_wcfg($b, ['customer_standing_enabled' => '0']), ['fail']);
        $ctx->eq([count($cx), array_keys((array)($cx[0]['customer'] ?? [])), $cx[0]['customer']['has_service'] ?? null, us_reads($paths)],
                 [1, ['name', 'is_lead', 'has_service'], false, [1, 0]], 'US04 one model call; customer has no standing; the failed read reads as no service (today)', $out);
        $ctx->t(strpos($pr[0] ?? '', US_SIGNUP) !== false && in_array('- Service: none active yet — sign-up in progress', us_customer_lines($pr[0] ?? ''), true),
                'US04 today\'s sign-up posture and Service line');
    });

    $ctx->run('US05 the sales line, Part U on: each kind (a)–(f), other and 2+5 gives its standing, its one line and its posture', function () use ($ctx, $evo, $cfgOf, $LIVE, $END, $OBS, $ZERO) {
        $kinds = [
            'a' => [$LIVE, ['clientType' => 2, 'isLead' => false], 'existing'],
            'b' => [$LIVE, ['clientType' => 1, 'isLead' => false], 'existing'],
            'c' => [$END,  ['clientType' => 1, 'isLead' => false], 'former'],
            'd' => [$END,  ['clientType' => 2, 'isLead' => false], 'former'],
            'e' => [[],    ['clientType' => 1, 'isLead' => true],  'lead'],
            'f' => [[],    ['clientType' => 1, 'isLead' => false], 'registered'],
            'o' => [$ZERO, ['clientType' => 2, 'isLead' => false], 'other'],
            'x' => [array_merge($END, $OBS), ['clientType' => 1, 'isLead' => false], 'former'],
            'l' => [$LIVE, ['clientType' => 1, 'isLead' => true],  'existing'],
        ];
        $posture = ['existing' => US_EXISTING, 'former' => US_FORMER, 'lead' => US_SIGNUP, 'registered' => US_SIGNUP, 'other' => US_SIGNUP];
        $i = 10;
        foreach ($kinds as $k => [$svc, $client, $want]) {
            qf_http('POST', $evo . '/__test/reset');
            [$b] = us_turn($ctx, $evo, 'us05' . $k, '2567000123' . ($i++));
            [, $out, $cx, $pr, $paths] = us_work($ctx, $b, $cfgOf($b), [$svc], $client);
            $p = (string)($pr[0] ?? '');
            $ctx->eq([$cx[0]['customer']['standing'] ?? null, us_customer_lines($p), us_reads($paths)],
                     [$want, ['- Name: Test Customer', '- Status: ' . DishNetAiBrain::STANDING_LINES[$want]], [1, 0]],
                     "US05 ({$k}) {$want}: the standing, the one line, one services read with the default timeouts", $out);
            $ctx->t(strpos($p, $posture[$want]) !== false && ($want === 'existing' || strpos($p, US_EXISTING) === false),
                    "US05 ({$k}) {$want}: its posture" . ($want === 'other' ? ', and no "EXISTING DISHNET CUSTOMER" text' : ''));
        }
    });

    $ctx->run('US06 the outage: the services read fails, or answers a row with no status → unknown and service mode, has_service left out, no sign-up text', function () use ($ctx, $evo, $cfgOf) {
        foreach (['fail', 'malformed'] as $j => $how) {
            qf_http('POST', $evo . '/__test/reset');
            [$b] = us_turn($ctx, $evo, 'us06' . $j, '25670001232' . $j);
            [, $out, $cx, $pr] = us_work($ctx, $b, $cfgOf($b), [$how], ['clientType' => 1, 'isLead' => true]);
            $p = (string)($pr[0] ?? '');
            $ctx->eq([$cx[0]['customer']['standing'] ?? null, array_key_exists('has_service', (array)($cx[0]['customer'] ?? [])), us_customer_lines($p)],
                     ['unknown', false, ['- Name: Test Customer', '- Status: In our billing system']], "US06 {$how}: unknown, has_service absent, the one line", $out);
            $ctx->t(strpos($p, US_EXISTING) !== false && strpos($p, 'sign-up in progress') === false, "US06 {$how}: service mode, no sign-up text anywhere");
            $pl = ShopBotPayload::project($cx[0]);
            $ctx->t(!array_key_exists('has_service', (array)($pl['customer'] ?? [])) && !array_key_exists('standing', (array)($pl['customer'] ?? [])),
                    "US06 {$how}: the external brain's payload carries neither has_service nor standing");
        }
    });

    $ctx->run('US07 the support number: the standing on the legacy context, the one line, and the status words', function () use ($ctx, $evo, $cfgOf, $LIVE, $END) {
        qf_http('POST', $evo . '/__test/reset');
        [$b] = us_turn($ctx, $evo, 'us07', '256700012330', 'support');
        [, $out, $cx, $pr] = us_work($ctx, $b, $cfgOf($b), [array_merge($LIVE, $END)], ['clientType' => 1, 'isLead' => false]);
        $p = (string)($pr[0] ?? '');
        $ctx->eq([$cx[0]['customer']['standing'] ?? null, us_customer_lines($p)], ['existing', ['- Name: Test Customer', '- Status: ' . DishNetAiBrain::STANDING_LINES['existing']]],
                 'US07 existing, its one line', $out);
        $ctx->t(strpos($p, "- Standard (test) — active\n- Standard (test) — ended\n") !== false, 'US07 the services read "active" and "ended"', $p);
    });

    $ctx->run('US08 the accounts number reads no services: unknown (Part E off), with no services request', function () use ($ctx, $evo, $cfgOf, $LIVE) {
        qf_http('POST', $evo . '/__test/reset');
        [$b] = us_turn($ctx, $evo, 'us08', '256700012340', 'account');
        [, $out, $cx, $pr, $paths] = us_work($ctx, $b, $cfgOf($b), [$LIVE], ['clientType' => 1, 'isLead' => true]);
        $ctx->eq([$cx[0]['customer']['standing'] ?? null, us_customer_lines((string)($pr[0] ?? '')), us_reads($paths)],
                 ['unknown', ['- Name: Test Customer', '- Status: In our billing system'], [0, 0]], 'US08 unknown, its one line, no services read', $out);
    });

    $ctx->run('US09 the recompute: Part U\'s read fails, Part E\'s own read then shows code 2 only → former and its posture; the context is the one a direct read builds', function () use ($ctx, $evo, $cfgOf, $END) {
        $E = ['existing_customer_enabled' => '1', 'existing_customer_scope' => 'all'];
        qf_http('POST', $evo . '/__test/reset');
        [$b] = us_turn($ctx, $evo, 'us09', '256700012350', 'sales', $E);
        [, $out, $cx, $pr, $paths] = us_work($ctx, $b, $cfgOf($b, $E), ['fail', $END], ['clientType' => 1, 'isLead' => false]);
        $p = (string)($pr[0] ?? '');
        $ctx->eq([$cx[0]['customer']['standing'] ?? null, $cx[0]['customer']['has_service'] ?? null, us_reads($paths)], ['former', false, [2, 1]],
                 'US09 former, has_service false; Part U\'s read and Part E\'s short one', $out);
        $ctx->t(strpos($p, US_FORMER) !== false && strpos($p, 'sign-up in progress') === false, 'US09 the former posture, not unknown\'s service mode');
        qf_http('POST', $evo . '/__test/reset');
        [$b2] = us_turn($ctx, $evo, 'us09b', '256700012351', 'sales', $E);
        [, $out2, $cx2, , $paths2] = us_work($ctx, $b2, $cfgOf($b2, $E), [$END], ['clientType' => 1, 'isLead' => false]);
        $ctx->eq([$cx[0], us_reads($paths2)], [$cx2[0] ?? null, [1, 0]],
                 'US09 the recomputed context equals the one a successful strict read builds (every other leaf kept); there, Part E reads nothing more', $out2);
    });

    // 5.18.109 (root docs/81 §R.4 VU-30): the recompute rebuilds from the kept input, so the guard's fee sums survive it. The fee's
    // amount is read from the fixture, never typed (CC-18).
    $ctx->run('US13 VU-30 Parts U and E on, quote_fees_enabled on: the recompute keeps the fee in the context, and the guard still permits a total with the Regulatory Fee in it; the control: one shilling more is blocked', function () use ($ctx, $evo, $cfgOf, $END) {
        require_once $ctx->tree() . '/lib/FeeProducts.php';
        $data = qb_data();
        $fee = 0.0;
        foreach ((array)($data['hardware'] ?? []) as $h) if (($h['name'] ?? '') === 'Regulatory Fee') $fee = (float)$h['price'];
        $sum = 1744000 + 200000 + (int)$fee;   // the Standard kit, its installation and the fee (qb_data's rows)
        $E = ['existing_customer_enabled' => '1', 'existing_customer_scope' => 'all', 'quote_fees_enabled' => '1'];
        $say = function (int $n): string { return 'For the Standard kit, its installation and the Regulatory Fee you pay UGX ' . number_format($n) . ' once (test).'; };
        $got = [];
        foreach (['recomputed' => ['256700012390', ['fail', $END], $sum], 'direct' => ['256700012391', [$END], $sum], 'control: one more' => ['256700012392', ['fail', $END], $sum + 1]] as $what => [$phone, $ans, $n]) {
            qf_http('POST', $evo . '/__test/reset');
            [$b] = us_turn($ctx, $evo, 'us13-' . substr($phone, -1), $phone, 'sales', $E);
            [, $out, $cx, , $paths, $reads] = us_work($ctx, $b, $cfgOf($b, $E), $ans, ['clientType' => 1, 'isLead' => false], $data, $say($n));
            $texts = qr_texts($evo, $phone);
            $got[$what] = ['ctx' => $cx[0] ?? null, 'reads' => [us_reads($paths), $reads], 'permitted' => in_array((string)$sum, AiReplyWorker::permittedAmounts($cx[0] ?? [], '', $cfgOf($b, $E)), true),
                           'sent' => count($texts) === 1 && strpos($texts[0], 'UGX ' . number_format($n)) !== false, 'blocked' => strpos($out, 'reply BLOCKED by guard') !== false];
        }
        $r = $got['recomputed'];
        $ctx->eq([$r['ctx']['customer']['standing'] ?? null, $r['ctx']['customer']['has_service'] ?? null, $r['ctx']['products']['fees'] ?? null, $r['reads']],
                 ['former', false, [['name' => 'Regulatory Fee', 'price' => $fee, 'period' => 'once']], [[2, 1], 1]],
                 'US13 recomputed to former; the fee leaf kept (the fixture\'s amount); one price-list read, Part U\'s and Part E\'s service reads');
        $ctx->eq([$r['permitted'], $r['sent'], $r['blocked']], [true, true, false], 'US13 the guard permits the total with the fee, and the reply goes as written');
        $ctx->eq([$got['direct']['ctx'] === $r['ctx'], $got['direct']['reads'][0]], [true, [1, 0]], 'US13 the recomputed context equals a direct read\'s, the fee leaf included');
        $ctx->eq([$got['control: one more']['sent'], $got['control: one more']['blocked']], [false, true], 'US13 the control on the control: one shilling more is blocked, so the guard runs on this path');
    });

    $ctx->run('US14 VU-30 the recompute keeps a monthly fee too (the test-only catalogue): the same fee leaf, and the guard\'s monthly sums unchanged', function () use ($ctx, $evo, $cfgOf, $END) {
        require_once $ctx->tree() . '/lib/FeeProducts.php';
        require_once $ctx->tree() . '/lib/BrainContext.php';
        require_once $ctx->tree() . '/lib/CustomerStanding.php';
        qf_http('POST', $evo . '/__test/reset');
        $E = ['existing_customer_enabled' => '1', 'existing_customer_scope' => 'all', 'quote_fees_enabled' => '1'];
        [$b] = us_turn($ctx, $evo, 'us14', '256700012393', 'sales', $E);
        $cfg = $cfgOf($b, $E);
        $data = FeeProducts::split(qb_data_tmf(), $cfg, $b['data'], qb_fixture_root($ctx));
        $in = ['customer' => ['name' => 'Test Customer', 'is_lead' => false, 'standing' => 'unknown'], 'channel' => 'sales', 'transport' => 'whatsapp', 'medium' => '',
               'products' => AiReplyWorker::salesCatalogue($data, $cfg), 'message' => 'Hello (test)', 'history' => [], 'location' => null, 'voice' => null,
               'line_owner' => null, 'quotation' => null, 'turn' => null];
        $context = BrainContext::build('identified', $in);
        $w = qx_worker_only($ctx, $b, $cfg);
        foreach (['usInput' => ['identified', $in], 'ecRead' => $END] as $prop => $v) { $rp = new \ReflectionProperty(AiReplyWorker::class, $prop); $rp->setAccessible(true); $rp->setValue($w, $v); }
        [$re] = qx_call($w, 'usRecompute', ['sales', $context]);
        $num = function (array $c) use ($cfg): array { $a = array_values(array_filter(AiReplyWorker::permittedAmounts($c, '', $cfg), 'ctype_digit')); sort($a); return $a; };
        $fees = (array)($re['products']['fees'] ?? []);
        $monthly = array_values(array_filter($fees, function ($f) { return ($f['period'] ?? '') === 'month'; }));
        $ctx->eq([$re['customer'] ?? null, ($re['products'] ?? null) === ($context['products'] ?? false), count($fees), count($monthly), $monthly[0]['name'] ?? null],
                 [['name' => 'Test Customer', 'is_lead' => false, 'has_service' => false, 'standing' => 'former'], true, 2, 1, 'Test Monthly Fee'],
                 'US14 the customer recomputed (former, no live service); the products leaf identical, both fees in it');
        $plan = 285185 + (int)($monthly[0]['price'] ?? 0);
        $ctx->eq([$num($re) === $num($context), in_array((string)$plan, $num($re), true), in_array((string)(12 * $plan), $num($re), true)], [true, true, true],
                 'US14 the guard\'s permitted amounts unchanged by the recompute, the plan with the monthly fee (and 12 months of it) among them');
    });

    $ctx->run('US10 Part E with Part U on: U\'s strict list decides even when empty (no second read); the accounts number takes Part E\'s rows', function () use ($ctx, $evo, $cfgOf, $LIVE) {
        $E = ['existing_customer_enabled' => '1', 'existing_customer_scope' => 'all'];
        qf_http('POST', $evo . '/__test/reset');
        [$b] = us_turn($ctx, $evo, 'us10', '256700012360', 'sales', $E);
        [, $out, $cx, , $paths] = us_work($ctx, $b, $cfgOf($b, $E), [[]], ['clientType' => 1, 'isLead' => true]);
        $ctx->eq([$cx[0]['customer']['standing'] ?? null, us_reads($paths)], ['lead', [1, 0]], 'US10 an empty strict list: lead, and Part E makes no second read', $out);
        foreach ([['lead', true], ['registered', false]] as $k => [$want, $flag]) {
            qf_http('POST', $evo . '/__test/reset');
            [$bA] = us_turn($ctx, $evo, 'us10a' . $k, '25670001236' . (1 + $k), 'account', $E);
            [, $outA, $cxA, , $pathsA] = us_work($ctx, $bA, $cfgOf($bA, $E), [[]], ['clientType' => 1, 'isLead' => $flag]);
            $ctx->eq([$cxA[0]['customer']['standing'] ?? null, us_reads($pathsA)], [$want, [1, 1]], "US10 accounts, Part E's read shows nothing: {$want}", $outA);
        }
        qf_http('POST', $evo . '/__test/reset');
        [$bL] = us_turn($ctx, $evo, 'us10l', '256700012363', 'sales', $E);
        [, $outL, $cxL] = us_work($ctx, $bL, $cfgOf($bL, $E), [$LIVE], ['clientType' => 1, 'isLead' => false]);
        $ctx->eq(count($cxL), 0, 'US10 a live service with Part E on: the model is never asked (Part E\'s fixed reply)', $outL);
    });

    $ctx->run('US11 the index-row fallback: uCRM\'s client read fails; the index row\'s is_lead decides lead or registered', function () use ($ctx, $evo, $cfgOf) {
        foreach ([['lead', true], ['registered', false], ['registered', null]] as $k => [$want, $flag]) {
            qf_http('POST', $evo . '/__test/reset');
            [$b] = us_turn($ctx, $evo, 'us11' . $k, '25670001237' . $k, 'sales', [], $flag === null ? [] : ['isLead' => $flag]);
            [, $out, $cx] = us_work($ctx, $b, $cfgOf($b), [[]], null);
            $ctx->eq($cx[0]['customer']['standing'] ?? null, $want, 'US11 index is_lead ' . var_export($flag, true) . ": {$want}", $out);
        }
    });

    $ctx->run('US12 Part QF\'s YES turn with Part U on (VU-10, VU-31): a former customer\'s "YES 1" after the assistant\'s quotation gets Part QF\'s YES reply, no model call, also when the recompute runs; control: Part U off, the same', function () use ($ctx, $evo, $END) {
        $E = ['existing_customer_enabled' => '1', 'existing_customer_scope' => 'all'];
        $old = function (int $mins): string { return gmdate('Y-m-d H:i:s', time() - 60 * $mins); };
        foreach ([['on', ['customer_standing_enabled' => '1'], ['fail', $END], [2, 1]], ['off', ['customer_standing_enabled' => '0'], [$END], [1, 0]]] as $k => [$tag, $sw, $answers, $reads]) {
            qf_http('POST', $evo . '/__test/reset');
            $qf = $sw + $E + ['connection_quote_enabled' => '1', 'quote_fees_enabled' => '1', 'connection_quote_full_enabled' => '1'];
            $b = $ctx->book($qf + ['evo_api_url' => $evo, 'evo_api_key' => 'fake-key-us'] + QF_UG, 'us12' . $tag);
            qf_set_files($b, qx_wcfg($b));
            $phone = '25670001238' . $k;
            require_once $ctx->tree() . '/lib/ClientSearchIndex.php';
            ClientSearchIndex::upsertMany($b['pdo'], [ClientSearchIndex::rowFor(['id' => 7, 'firstName' => 'Test', 'lastName' => 'Customer 7', 'contacts' => [['phone' => $phone]]])]);
            $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
            ex_msg($b['pdo'], $conv, ['direction' => 'out', 'role' => 'assistant', 'agent_name' => 'DishNet AI',
                'body' => "Option 1 — the Standard kit (test)\nReply YES 1 to go ahead.",
                'metadata' => json_encode(['channel' => 'sales', 'own_len' => 0, 'cq' => ['v' => 1, 'yes' => true,
                    'opts' => [['option' => 'standard', 'n' => 1, 'kit' => 'Standard (test)', 'plan' => 'Residential (test)']]]]),
                'created_at' => $old(20), 'sent_at' => $old(20)]);
            qx_inbound($b, $conv, $phone, 'YES 1', $old(1));
            [, $out, $cx, , $paths] = us_work($ctx, $b, qx_wcfg($b, $qf), $answers, ['clientType' => 1, 'isLead' => false]);
            $yes = (int)$b['pdo']->query("SELECT COUNT(*) FROM wa_messages WHERE conversation_id = {$conv} AND metadata LIKE '%cq_yes%'")->fetchColumn();
            $ctx->eq([count($cx), $yes, count(ex_rows($b, $conv)), us_reads($paths)], [0, 1, 0, $reads],
                     "US12 Part U {$tag}: Part QF's YES reply (a cq_yes row), no model call, nothing of Part E" . ($tag === 'on' ? '; Part E read the services after Part U\'s read failed' : ''), $out);
        }
    });
}];
