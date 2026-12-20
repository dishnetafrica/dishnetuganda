<?php
declare(strict_types=1);
/**
 * Section QG of tests/test_quote_followup.php — 5.18.108's Part QF in the prompt, the guard, the kit note and the settings
 * (root docs/77 §QF.4.5, §QF.7.1, §QF.7.2, §QF.8; the cases QF30–QF32, QF73 and QF75 of §QF.10.1): the FEES list and the
 * money rule's sentence only where the data carries the fees; the full layout's QUOTATION wordings on WhatsApp and the
 * website; the guard's F and (plan + Mf) sums; KitTaxNote's one sentence (5.18.109, root docs/80 §FW.3.2: FEE_NOTE retired);
 * a fee refusal at offer time; set_config's refusals.
 * TEST ONLY. Every name, number and price is fictitious.
 */

/** The fee entries as BrainContext carries them: name, price (null when unconfirmed), period.
 *  5.18.109 (root docs/80 §FW.3.3): the monthly entry is a fictitious, test-only name — Support Charges is withheld (FW-D2) and
 *  no shipped kit carries a monthly fee, but the FEES list's monthly wording is generic and stays covered. */
function qg_fees(?float $reg = 437036.0, ?float $sup = 50000.0): array
{
    return [['name' => 'Regulatory Fee', 'price' => $reg, 'period' => 'once'], ['name' => 'Test Monthly Fee', 'price' => $sup, 'period' => 'month']];
}

/** qp_contexts() with the fees in the data of the two contract contexts and the two legacy ones. */
function qg_contexts(bool $offer, ?array $fees): array
{
    $out = [];
    foreach (qp_contexts($offer) as $k => $c) {
        if ($fees !== null) $c['products']['fees'] = $fees;
        $out[$k] = $c;
    }
    return $out;
}

/** The set_config tool on a data folder of its own: [exit code, output]. */
function qg_setcfg(QfCtx $ctx, string $dir, array $args): array
{
    $o = [];
    exec('DN_DATA_DIR=' . escapeshellarg($dir) . ' ' . escapeshellarg(PHP_BINARY) . ' ' . escapeshellarg($ctx->tree() . '/tools/set_config.php') . ' '
        . implode(' ', array_map('escapeshellarg', $args)) . ' 2>&1', $o, $rc);
    return [$rc, implode("\n", $o)];
}

$QF_SECTIONS['QG'] = ['title' => 'Part QF: the prompt, the guard, the kit note and the settings (5.18.108, root docs/77 §QF.4.5, §QF.7, §QF.8)', 'run' => function (QfCtx $ctx) {
    $tree = $ctx->tree();
    foreach (['bootstrap_data', 'StoreInterface', 'SqliteStore', 'ConversationService', 'BrainContext', 'DishNetAiBrain', 'KitTaxNote', 'EmailReplyPolicy',
              'ConnectionQuote', 'FeeProducts'] as $l) require_once $tree . '/lib/' . $l . '.php';
    $esc = function (string $t): bool { return !empty(EmailReplyPolicy::scanForEscalation($t)['escalate']); };

    $ctx->run('QF30 the FEES list, its heading and the money rule\'s sentence only where the data carries the fees; an unconfirmed fee is named with no figure', function () use ($ctx, $esc) {
        $with = (new DishNetAiBrain(qp_cfg()))->promptPreview(qg_contexts(false, qg_fees())['sales']);
        $ctx->t(strpos($with, "\nFEES (live from our system — quote these exactly; charged with every kit):\n"
            . "- Regulatory Fee — price 437036 one-time, with each kit\n"
            // 5.18.109 (root docs/80 §FW.3.3): a test-only monthly fee name (Support Charges withheld)
            . "- Test Monthly Fee — price 50000 every month, with the plan, when the customer buys a kit; with their own kit: to be confirmed by a colleague\n") !== false,
            'QF30 the list, exactly, after HARDWARE');
        $ctx->eq([substr_count($with, DishNetAiBrain::FEES_MONEY_RULE)], [1], 'QF30 the money rule\'s sentence once on sales');
        $sup = (new DishNetAiBrain(qp_cfg()))->promptPreview(qg_contexts(false, qg_fees())['support']);
        $ctx->eq([substr_count($sup, DishNetAiBrain::FEES_MONEY_RULE), strpos($sup, "\nFEES (") !== false], [1, true], 'QF30 and on support with sales on every number (the legacy context)');
        $un = (new DishNetAiBrain(qp_cfg()))->promptPreview(qg_contexts(false, qg_fees(437036.0, null))['sales']);
        $ctx->t(strpos($un, "- Test Monthly Fee — price to be confirmed by a colleague, every month, with the plan, when the customer buys a kit\n") !== false
            && strpos($un, 'Test Monthly Fee — price 5') === false, 'QF30 an unconfirmed fee: named, "to be confirmed by a colleague", no figure');
        foreach (qg_contexts(false, null) as $k => $c) {
            $p0 = (new DishNetAiBrain(qp_cfg()))->promptPreview($c);
            $ctx->t(strpos($p0, 'FEES (') === false && strpos($p0, DishNetAiBrain::FEES_MONEY_RULE) === false, 'QF30 no fees in the data: no list and no sentence (' . $k . ')');
        }
        $ctx->eq([$esc(DishNetAiBrain::FEES_MONEY_RULE), preg_match('/\d/', DishNetAiBrain::FEES_MONEY_RULE)], [false, 0], 'QF30 the sentence holds no escalation word and no digit');
    });

    // 5.18.109 (root docs/80 §FW.3.2), re-made: FEE_NOTE is retired into DEFAULT_NOTE, one sentence under either switch; a full
    // block turn is held back by the worker's flag alone, since the quotations' sentence no longer says "UCC"
    $ctx->run('QF30b KitTaxNote: an unset key reads DEFAULT_NOTE under either switch — the fee paid on top, no "UCC"; a block turn held back only with the flag', function () use ($ctx, $esc) {
        $on = ['ai_hardware_expert' => '1', 'quote_fees_enabled' => '1'];
        $ctx->eq([KitTaxNote::note($on), KitTaxNote::note(['ai_hardware_expert' => '1']), KitTaxNote::note($on + ['ai_fact_kit_taxes' => 'Own words (test).'])],
                 [KitTaxNote::DEFAULT_NOTE, KitTaxNote::DEFAULT_NOTE, 'Own words (test).'], 'QF30b the note: the same with the switch on and off; the key as typed');
        $a = KitTaxNote::apply('The Standard Kit is UGX 2,000,000.', $on, [2000000.0]);
        $ctx->eq([$a['appended'], strpos($a['reply'], 'paid on top of the kit price') !== false, stripos($a['reply'], 'UCC') === false, stripos($a['reply'], 'already in it') === false],
                 [true, true, true, true], 'QF30b under a bare kit price: the fee paid on top, no UCC, never "already in it"');
        $ctx->eq([$esc(KitTaxNote::DEFAULT_NOTE), preg_match('/\d/', KitTaxNote::DEFAULT_NOTE)], [false, 0], 'QF30b DEFAULT_NOTE: no escalation word, no digit');
        $turn = "Here you are.\n\n📦 Starlink Standard Kit — UGX 2,000,000\n✅ " . QuoteTaxLine::TEXT;
        $ctx->eq([KitTaxNote::apply($turn, $on, [2000000.0], true)['appended'], KitTaxNote::apply($turn, $on, [2000000.0])['appended']], [false, true],
                 'QF30b a block turn: held back with the worker\'s flag; the same text typed by the model, no flag, gets the note');
    });

    $ctx->run('QF31 WhatsApp under the full switch: the QUOTATION sentence with YES, payment and how-to-pay; off, today\'s; CQM10\'s two lines once', function () use ($ctx) {
        $full = (new DishNetAiBrain(qp_cfg(['connection_quote_full_enabled' => '1'])))->promptPreview(qg_contexts(true, qg_fees())['sales']);
        $off = (new DishNetAiBrain(qp_cfg()))->promptPreview(qg_contexts(true, qg_fees())['sales']);
        $ctx->eq([strpos($full, DishNetAiBrain::QF_QUOTATION_WA) !== false, strpos($off, DishNetAiBrain::QF_QUOTATION_WA) !== false,
                  strpos($off, 'In that reply never type a kit, installation, mount, plan or total figure yourself and ask no question of your own: the system adds the options, the totals and the closing question. When the customer later') !== false],
                 [true, false, true], 'QF31 the full sentence only with the switch; today\'s sentence without it');
        $ctx->eq([substr_count($full, QP_PREC), substr_count($off, QP_PREC)], [1, 1], 'QF31 the precedence sentence (CQM10\'s lines) once in each');
        // 5.18.109 (root docs/80 §FW.3.3): Support Charges is withheld, so the full layout's items are five
        $ctx->t(strpos($full, 'each with its kit, plan, installation, regulatory fee and mount, its totals and the monthly amount') !== false
                && stripos($full, 'support charges') === false, 'QF31 the role\'s line names every item of the full layout, and never Support Charges');
        $how = 'say that a new customer pays once their quotation is confirmed and uses its number as the payment reference, and type no figure';
        $ctx->eq([strpos(DishNetAiBrain::QF_QUOTATION_WA, $how) !== false, preg_match('/\d/', DishNetAiBrain::QF_QUOTATION_WA)], [true, 0], 'QF31 the how-to-pay sentence ties paying to the confirmed quotation; no digit');
        $ss = (new DishNetAiBrain(qp_cfg(['connection_quote_full_enabled' => '1'])))->promptPreview(qg_contexts(false, null)['sales']);
        $ctx->t(strpos($ss, 'QUOTATION:') === false, 'QF31 control: no offer, no QUOTATION paragraph at all');
    });

    $ctx->run('QF31b the website under the full switch: its own sentence, with no YES, payment-check or how-to-pay sentence; off, today\'s bytes', function () use ($ctx) {
        $web = (new DishNetAiBrain(qp_cfg(['connection_quote_full_enabled' => '1'])))->promptPreview(qg_contexts(true, qg_fees())['web']);
        $ctx->eq([strpos($web, DishNetAiBrain::QF_QUOTATION_WEB) !== false, strpos($web, DishNetAiBrain::QF_QUOTATION_WA) !== false,
                  strpos($web, 'colleague will check the payment') !== false, strpos($web, 'a new customer pays once') !== false, strpos($web, 'how to say yes') !== false],
                 [true, false, false, false, false], 'QF31b the website\'s sentence only');
        $off = (new DishNetAiBrain(qp_cfg()))->promptPreview(qg_contexts(true, null)['web']);
        $old = (new DishNetAiBrain(qp_cfg(['connection_quote_full_enabled' => '0'])))->promptPreview(qg_contexts(true, null)['web']);
        $ctx->eq($off, $old, 'QF31b the switch off and "0": the same bytes');
        // 5.18.108 (root docs/77 §QF.13.6): and those bytes are 5.18.107's — the same context and settings given, in a process of
        // its own, to the DishNetAiBrain of this tree with 5.18.108 taken out (r108_less, 771a3c1's files)
        $T = r108_less($ctx->root, $ctx->dir('qf31b-less'));
        $in = $ctx->dir('qf31b-in') . '/in.json';
        $then = function (array $cfg, array $c) use ($T, $in): string {
            file_put_contents($in, json_encode(['cfg' => $cfg, 'ctx' => $c]));
            $code = '$a = json_decode((string)file_get_contents($argv[2]), true); require $argv[1] . "/lib/DishNetAiBrain.php";'
                  . ' echo (new DishNetAiBrain($a["cfg"]))->promptPreview($a["ctx"]);';
            return (string)shell_exec('php -d display_errors=stderr -r ' . escapeshellarg($code) . ' ' . escapeshellarg($T) . ' ' . escapeshellarg($in) . ' 2>/dev/null');
        };
        $w0 = qg_contexts(true, null)['web'];
        $was = $then(qp_cfg(), $w0);
        // 5.18.109 (root docs/80 §FW.3.6): and Part FW's two declared replacements, each once, on this Uganda website prompt
        require_once dirname(__DIR__) . '/fixtures/fw_prompt.php';
        $was = fw_prompt_apply($was, $fwCnt);
        $ctx->eq($fwCnt, [1, 1], 'QF31b FW\'s two replacements occur once each in 5.18.107\'s website prompt');
        $ctx->eq([strlen($was) > 1000, $off === $was], [true, true], 'QF31b both switches off: the website prompt is 5.18.107\'s, byte for byte');
        $ctx->t($web !== $then(qp_cfg(['connection_quote_full_enabled' => '1']), qg_contexts(true, qg_fees())['web']),
                'QF31b control: the full switch on, the website prompt is not 5.18.107\'s (the comparison can fail)');
    });

    $ctx->run('QF32 the guard with two one-time fees: every block figure, the fee prices, each hardware sum + F, (plan + Mf) × m — never a hardware sum + one fee; an unconfirmed fee adds no sum', function () use ($ctx) {
        qx_boot($ctx);
        $c = ['products' => ['products' => [['name' => 'Plan A', 'price' => 200000.0]], 'hardware' => [['name' => 'Kit A', 'price' => 1000000.0], ['name' => 'Install A', 'price' => 100000.0]],
              'accessories' => [['name' => 'Mount A', 'price' => 50000.0]],
              'fees' => [['name' => 'Fee One', 'price' => 30000.0, 'period' => 'once'], ['name' => 'Fee Two', 'price' => 7000.0, 'period' => 'once'],
                         ['name' => 'Monthly Fee', 'price' => 11000.0, 'period' => 'month']]]];
        $v = AiReplyWorker::permittedAmounts($c, '', [], ['1187000', '211000', '1398000']);
        $has = function (string $x) use ($v) { return in_array($x, $v, true); };
        $ctx->eq([$has('30000'), $has('7000'), $has('11000'), $has('1037000'), $has('1137000'), $has('1187000'), $has('211000'), $has('2532000'), $has('1398000')],
                 array_fill(0, 9, true), 'QF32 fee prices, kit + F, kit + install + F, kit + install + mount + F, plan + Mf, 12 × (plan + Mf), the block\'s figures');
        $ctx->eq([$has('1030000'), $has('1007000'), $has('1130000'), $has('1107000')], [false, false, false, false], 'QF32 never a hardware sum with only one of the two one-time fees');
        // 5.18.108 (root docs/77 §QF.13.6): the sums on their own, no block figure passed — kit + mount + F, kit + install + mount + F,
        // plan + Mf and 12 × (plan + Mf) come from the guard's own walk
        $vn = AiReplyWorker::permittedAmounts($c, '', [], []);
        $ctx->eq([in_array('1087000', $vn, true), in_array('1187000', $vn, true), in_array('211000', $vn, true), in_array('2532000', $vn, true)],
                 [true, true, true, true], 'QF32 no block figures: kit + mount + F, kit + install + mount + F, plan + Mf, 12 × (plan + Mf)');
        $c2 = $c; $c2['products']['fees'][1]['price'] = null; $c2['products']['fees'][2]['price'] = null;
        $v2 = AiReplyWorker::permittedAmounts($c2, '', [], []);
        $ctx->eq([in_array('1037000', $v2, true), in_array('1030000', $v2, true), in_array('211000', $v2, true)], [false, false, false], 'QF32 an unconfirmed fee: no F sum, no Mf sum');
        $c0 = $c; unset($c0['products']['fees']);
        $ctx->eq(in_array('1037000', AiReplyWorker::permittedAmounts($c0, '', [], []), true), false, 'QF32 control: no fees in the context, no fee sum');
    });

    $ctx->run('QF75 set_config: the full switch refused while fees are off; fees refused off while the full switch is on; an escalation word in a YES reply refused; the hours bounded', function () use ($ctx) {
        $d = $ctx->dir('qf75');
        file_put_contents($d . '/kyc_config.json', json_encode(['tenant_profile' => 'uganda', 'currency_code' => 'UGX']));
        [$rc1, $o1] = qg_setcfg($ctx, $d, ['--key', 'connection_quote_full_enabled', '--value', '1']);
        $ctx->eq([$rc1, strpos($o1, 'quote_fees_enabled is off') !== false], [1, true], 'QF75 full on with fees off: refused');
        [$rc2] = qg_setcfg($ctx, $d, ['--key', 'quote_fees_enabled', '--value', '1']);
        [$rc3] = qg_setcfg($ctx, $d, ['--key', 'connection_quote_full_enabled', '--value', '1']);
        $ctx->eq([$rc2, $rc3], [0, 0], 'QF75 fees on, then full on: both saved');
        [$rc4, $o4] = qg_setcfg($ctx, $d, ['--key', 'quote_fees_enabled', '--clear']);
        [$rc4b] = qg_setcfg($ctx, $d, ['--key', 'quote_fees_enabled', '--value', '0']);
        $ctx->eq([$rc4, $rc4b, strpos($o4, 'connection_quote_full_enabled is on') !== false], [1, 1, true], 'QF75 fees off (clear or 0) with full on: refused');
        [$rc5, $o5] = qg_setcfg($ctx, $d, ['--key', 'connection_quote_yes_reply', '--value', 'Thanks, I will report it to the regulator (test).']);
        $ctx->eq([$rc5, strpos($o5, 'nothing was saved') !== false], [1, true], 'QF75 an escalation word in a YES reply: refused');
        [$rc5b, $o5b] = qg_setcfg($ctx, $d, ['--key', 'connection_quote_yes_reply_unsure', '--value', 'Which one? Our regulator asks (test).']);   // 5.18.108 (root docs/77 §QF.13.6)
        $ctx->eq([$rc5b, strpos($o5b, 'nothing was saved') !== false], [1, true], 'QF75 an escalation word in the other YES reply: refused');
        [$rc6] = qg_setcfg($ctx, $d, ['--key', 'connection_quote_yes_reply', '--value', 'Thank you, a colleague will prepare it (test).']);
        [$rc7, $o7] = qg_setcfg($ctx, $d, ['--key', 'connection_quote_yes_hours', '--value', '500']);
        [$rc8] = qg_setcfg($ctx, $d, ['--key', 'connection_quote_yes_hours', '--value', '48']);
        $ctx->eq([$rc6, $rc7, $rc8], [0, 1, 0], 'QF75 a clean reply saved; 500 hours refused; 48 saved');
        $cfg = json_decode((string)file_get_contents($d . '/kyc_config.json'), true);
        $ctx->eq([$cfg['quote_fees_enabled'] ?? null, $cfg['connection_quote_full_enabled'] ?? null, $cfg['connection_quote_yes_hours'] ?? null],
                 ['1', '1', '48'], 'QF75 the saved values');
        foreach (['ai_fact_prices', 'ai_fact_kit_taxes'] as $k) {
            [, $help] = qg_setcfg($ctx, $d, []);
            $line = '';
            foreach (explode("\n", $help) as $l) if (strpos($l, $k) !== false) $line .= $l;
            $ctx->t($line !== '' && stripos($line, 'UCC') === false, 'QF75 the help for ' . $k . ' names no UCC charge');
        }
    });
}];
