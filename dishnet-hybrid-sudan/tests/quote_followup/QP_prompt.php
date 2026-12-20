<?php
declare(strict_types=1);
/**
 * Section QP of tests/test_quote_followup.php — 5.18.107's Part Q in the prompt (root docs/76 §D.4, §D.5; the prompt cases
 * of §L "Q"): the <<QUOTATION>> offer only while turn.quotation_offer is set, on every number that sells and on the website,
 * in append and override mode, with its precedence sentence; the six replaced sentences gone while it is offered; the
 * prompt byte for byte today's when it is not (and on South Sudan), against bf29cbd's tree; parseMarkers' new flag. TEST
 * ONLY. Every name and figure is fictitious.
 */

/** The marker line's precedence sentence (§D.5), word for word. */
const QP_PREC = 'In that reply this holds whatever else these instructions say, including anything DishNet adds: no price figure of any kind, and no question of your own, including a request for a name or an email.';

/** The sentences §D.5 replaces while the marker is offered — each present in today's selling prompt. */
const QP_REPLACED = [
    'build'     => 'Build it as a list, one line each, from the prices you actually have',
    'sum'       => 'give the total as the sum of the listed prices',
    'anyway'    => 'quote everything else anyway',
    'first'     => 'ANSWER FIRST. Give the plans from PLANS with their',
    'mini'      => 'LEAD WITH THE MINI KIT',
    'accessory' => 'Never add an accessory into TOTAL TO GET CONNECTED unless the customer chose it',
];

/** The settings every prompt here is built with (Uganda unless $cfg says otherwise; every block the prompt can carry on). */
function qp_cfg(array $cfg = []): array
{
    return $cfg + ['tenant_profile' => 'uganda', 'ai_provider' => 'openai', 'openai_api_key' => 'test-key-never-called', 'ai_hardware_expert' => '1',
                   'ai_sales_on_all_numbers' => '1', 'ai_qualification' => '1', 'ai_lead_capture' => '1', 'flyer_available' => '1'];
}

/** A price list as getProducts() returns it (fictitious). */
function qp_products(): array
{
    return ['products' => [['id' => 101, 'name' => 'Residential (up to 350 Mbps)', 'price' => 300000.0, 'period_months' => 1]],
            'hardware' => [['id' => 201, 'name' => 'Starlink Standard Kit', 'price' => 2000000.0], ['id' => 70, 'name' => 'Professional Installation', 'price' => 250000.0]],
            'accessories' => [['id' => 302, 'name' => 'Pivot Mount | Mini', 'price' => 80000.0]], 'stock' => ''];
}

/** The five contexts a turn can give the brain: sales and the website (the contract), support and accounts (legacy), e-mail. */
function qp_contexts(bool $offer, ?array $q = null): array
{
    $t = $offer ? ['turn' => ['quotation_offer' => true]] : [];
    $p = qp_products();
    return [
        'sales'   => BrainContext::build('unknown', $t + ['channel' => 'sales', 'transport' => 'whatsapp', 'medium' => '', 'message' => 'How much to get connected? (test)', 'products' => $p, 'quotation' => $q]),
        'web'     => BrainContext::build('anonymous', $t + ['channel' => 'sales', 'transport' => 'web', 'medium' => '', 'message' => 'How much to get connected? (test)', 'products' => $p]),
        'support' => $t + ['channel' => 'support', 'message' => 'How much to get connected? (test)', 'products' => $p, 'customer' => null, 'history' => [], 'quotation' => $q],
        'account' => $t + ['channel' => 'account', 'message' => 'How much to get connected? (test)', 'products' => $p, 'customer' => null, 'history' => [], 'quotation' => $q],
        'email'   => BrainContext::build('unknown', $t + ['channel' => 'sales', 'transport' => 'whatsapp', 'medium' => 'email', 'message' => 'How much to get connected? (test)', 'products' => $p]),
    ];
}

/** The three ways the operator's text can stand: none, append, override. */
function qp_modes(): array
{
    return ['none' => [], 'append' => ['bot_custom_instructions' => 'CUSTOM-TEXT-QP prices are in PLANS.', 'bot_instructions_mode' => 'append'],
            'override' => ['bot_custom_instructions' => 'CUSTOM-TEXT-QP prices are in PLANS.', 'bot_instructions_mode' => 'override']];
}

$QF_SECTIONS['QP'] = ['title' => 'Part Q: the prompt — the <<QUOTATION>> offer, its precedence, the replaced sentences, byte for byte when unset, the marker flag (5.18.107, root docs/76 §D.4-§D.5)', 'run' => function (QfCtx $ctx) {
    $tree = $ctx->tree();
    foreach (['bootstrap_data', 'StoreInterface', 'SqliteStore', 'ConversationService', 'BrainContext', 'DishNetAiBrain', 'QuoteChaseText'] as $l) {
        require_once $tree . '/lib/' . $l . '.php';
    }
    $prompt = function (array $cfg, array $c): string { return (new DishNetAiBrain(qp_cfg($cfg)))->promptPreview($c); };

    $ctx->run('QP01 the flag set: sales, support and accounts (sales on all numbers) and the website offer <<QUOTATION>> with its precedence sentence in all three modes; an e-mail draft never', function () use ($ctx, $prompt) {
        $got = [];
        foreach (qp_modes() as $m => $cfg) {
            foreach (qp_contexts(true) as $k => $c) {
                $p = $prompt($cfg, $c);
                $got["$m/$k"] = [strpos($p, '  <<QUOTATION>>  ') !== false, strpos($p, QP_PREC) !== false];
            }
        }
        $want = [];
        foreach (array_keys(qp_modes()) as $m) foreach (['sales', 'web', 'support', 'account', 'email'] as $k) $want["$m/$k"] = $k === 'email' ? [false, false] : [true, true];
        $ctx->eq($got, $want, 'QP01 the offer and its precedence, wherever the number sells; none in an e-mail');
        $p = $prompt(qp_modes()['append'], qp_contexts(true)['sales']);
        $iM = strpos($p, '  <<QUOTATION>>  '); $iC = strpos($p, 'CUSTOM-TEXT-QP');
        $ctx->t($iM !== false && $iC !== false && $iM < $iC, 'QP01 append mode: the marker line comes before the operator\'s text');
        $o = $prompt(qp_modes()['override'], qp_contexts(true)['support']);
        $iM = strpos($o, '  <<QUOTATION>>  '); $iC = strpos($o, 'CUSTOM-TEXT-QP');
        $ctx->t($iM !== false && $iC !== false && $iM < $iC, 'QP01 override mode: the marker line is in the part override cannot remove, before the operator\'s text');
    });

    $ctx->run('QP02 the flag set: none of the six replaced sentences is in any prompt, in all three modes; control: today\'s sales prompt has all six', function () use ($ctx, $prompt) {
        $left = [];
        foreach (qp_modes() as $m => $cfg) {
            foreach (qp_contexts(true) as $k => $c) {
                if ($k === 'email') continue;
                $p = $prompt($cfg, $c);
                foreach (QP_REPLACED as $n => $s) if (strpos($p, $s) !== false) $left[] = "$m/$k/$n";
            }
        }
        $ctx->eq($left, [], 'QP02 none left');
        $today = $prompt([], qp_contexts(false)['sales']);
        $ctx->eq(array_values(array_filter(array_keys(QP_REPLACED), function ($n) use ($today) { return strpos($today, QP_REPLACED[$n]) === false; })), [],
                 'QP02 control: the unset sales prompt carries all six');
        $p = $prompt([], qp_contexts(true)['sales']);
        $ctx->eq([strpos($p, 'follow QUOTATION under ACTIONS') !== false, strpos($p, 'Never blend the two into a single figure') !== false,
                  strpos($p, 'the Standard kit first and then the Mini') !== false],
                 [true, true, true], 'QP02 in their place: the pointer to the marker, the Standard first; "never blend" is kept');
    });

    $ctx->run('QP03 the flag beside a live quotation (Part K): no <<QUOTATION>>, and the replaced sentences are today\'s; the flag false, a string or a number is no offer', function () use ($ctx, $prompt) {
        $q = ['ref' => 'QP-7701', 'valid_until' => '2026-11-20'];
        $both = qp_contexts(true, $q);
        $ctx->eq([strpos($prompt([], $both['sales']), '<<QUOTATION>>') === false, strpos($prompt([], $both['support']), '<<QUOTATION>>') === false,
                  strpos($prompt([], $both['sales']), QP_REPLACED['mini']) !== false],
                 [true, true, true], 'QP03 the live quotation wins: no offer, today\'s sentences');
        $odd = [];
        foreach ([false, 'true', 1, '1'] as $v) {
            $odd[] = strpos($prompt([], ['channel' => 'support', 'message' => 'x', 'products' => qp_products(), 'turn' => ['quotation_offer' => $v]]), '<<QUOTATION>>') === false;
        }
        $ctx->eq($odd, [true, true, true, true], 'QP03 only a true boolean offers it');
    });

    $ctx->run('QP04 the flag unset, on Uganda and South Sudan: every prompt byte for byte what bf29cbd\'s brain builds (the 5.18.107 layer, in a child process)', function () use ($ctx) {
        require_once dirname(__DIR__) . '/fixtures/r107_revert.php';
        try { $old = r107_less($ctx->root, $ctx->tmp . '/r107'); } catch (\Throwable $e) { $ctx->t(false, 'QP04 the layer builds', get_class($e)); return; }
        $script = $ctx->dir('qp04') . '/dump.php';
        file_put_contents($script, '<?php declare(strict_types=1);' . "\n"
            . '$tree = $argv[1];' . "\n"
            . 'foreach (["bootstrap_data", "StoreInterface", "SqliteStore", "ConversationService", "BrainContext", "DishNetAiBrain"] as $l) require_once $tree . "/lib/" . $l . ".php";' . "\n"
            . 'require_once ' . var_export(__FILE__, true) . ';' . "\n"
            . '$out = [];' . "\n"
            . 'foreach (["uganda", "south-sudan"] as $ten) foreach (qp_modes() as $m => $cfg) foreach (qp_contexts(false) as $k => $c) {' . "\n"
            . '    $out["$ten/$m/$k"] = (new DishNetAiBrain(qp_cfg(["tenant_profile" => $ten] + $cfg)))->promptPreview($c);' . "\n"
            . '}' . "\n"
            . 'echo json_encode($out);' . "\n");
        $run = function (string $tree) use ($script): array {
            $o = (string)shell_exec('php ' . escapeshellarg($script) . ' ' . escapeshellarg($tree) . ' 2>/dev/null');
            $d = json_decode($o, true);
            return is_array($d) ? $d : [];
        };
        $now = $run($ctx->tree()); $then = $run($old);
        $ctx->t(count($now) === 30 && count($then) === 30, 'QP04 control: thirty prompts from each tree', count($now) . '/' . count($then));
        // 5.18.109 (root docs/80 §FW.3.6): Part FW's two declared replacements. bf29cbd's old texts stand once each in every
        // sales-channel prompt (sales, web, e-mail) whose operator text does not override the rules — measured: an override
        // carries no channel rules — and nowhere else; they are applied to Uganda's six only, South Sudan's keep them
        require_once dirname(__DIR__) . '/fixtures/fw_prompt.php';
        $carries = function (string $k): bool { return strpos($k, '/override/') === false && preg_match('#/(sales|web|email)$#', $k) === 1; };
        $bad = []; $applied = 0;
        foreach ($then as $k => $v) {
            $new = fw_prompt_apply($v, $cnt);
            if ($cnt !== ($carries($k) ? [1, 1] : [0, 0])) $bad[] = $k;
            if ($carries($k) && strpos($k, 'uganda/') === 0) { $then[$k] = $new; $applied++; }
        }
        $ctx->eq([$bad, $applied], [[], 6], 'QP04 FW\'s two replacements: once each where the sales rules stand, never elsewhere; applied to Uganda\'s six');
        $diff = [];
        foreach ($then as $k => $v) if (($now[$k] ?? null) !== $v) $diff[] = $k;
        $ctx->eq($diff, [], 'QP04 Uganda and South Sudan, the flag unset (the worker never sets it on South Sudan: QR09): byte for byte');
        $ctx->t(($now['uganda/none/sales'] ?? '') !== (new DishNetAiBrain(qp_cfg()))->promptPreview(qp_contexts(true)['sales']),
                'QP04 control: the same context with the flag set is not');
    });

    $ctx->run('QP05 parseMarkers: <<QUOTATION>> sets quotation and nothing else — no escalate, no quote request; <<QUOTE plan>> is still a quote request; an unclosed <<QUOTATION is stripped by the net and sets nothing, as with every marker', function () use ($ctx) {
        $m = new \ReflectionMethod(DishNetAiBrain::class, 'parseMarkers'); $m->setAccessible(true);
        $b = new DishNetAiBrain(qp_cfg());
        $f = function (string $raw) use ($m, $b) { $r = $m->invoke($b, $raw); return [$r['reply'], $r['quotation'], $r['escalate'], $r['quote_requested'], $r['filled']]; };
        $ctx->eq([$f("Here are the options.\n<<QUOTATION>>"), $f('<<QUOTATION>>'), $f("<<QUOTATION>>\n<<ESCALATE x>>"), $f("Sure.\n<<QUOTE Residential>>"),
                  $f("Here you go.\n<<QUOTATION"), $f('Plain text.')],
                 [['Here are the options.', true, false, false, false], ['', true, false, false, false], [DishNetAiBrain::HOLDING_LINE, true, true, false, true],
                  ['Sure.', false, true, true, false], ['Here you go.', false, false, false, false], ['Plain text.', false, false, false, false]], 'QP05 the six');
    });
}];
