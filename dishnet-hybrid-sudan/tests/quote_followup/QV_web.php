<?php
declare(strict_types=1);
/**
 * Section QV of tests/test_quote_followup.php — 5.18.108's Part QF on the website chat (root docs/77 §QF.3.6, §QF.3.7; the
 * cases QF60–QF62 of §QF.10.1): the full block with no payment lines and the website's closing, the website's line on a
 * refusal at reply time, and a fee refusal at offer time keeping the flag. Served over HTTP by section QW's harness. TEST
 * ONLY. Every product, plan, price and visitor is fictitious (section QB's rows).
 */

/** section QB's rows as uCRM answers them, a product's extra fields kept (taxable, taxId, invoiceLabel). */
function qv_ucrm(array $d): array
{
    $u = qw_ucrm($d);
    foreach ($u['products'] as $i => $p) {
        foreach (array_merge($d['hardware'], $d['accessories']) as $r) {
            if (($r['id'] ?? null) === $p['id'] && is_array($r['_raw'] ?? null)) $u['products'][$i] = $p + array_intersect_key($r['_raw'], ['taxable' => 1, 'taxId' => 1, 'invoiceLabel' => 1]);
        }
    }
    return $u;
}

$QF_SECTIONS['QV'] = ['title' => 'Part QF on the website chat: the full block without payment lines, the website line, a fee refusal at offer time (5.18.108, root docs/77 §QF.3.6-§QF.3.7)', 'run' => function (QfCtx $ctx) {
    foreach (['ConnectionQuote', 'QuoteInPlay', 'QuoteTaxLine'] as $l) require_once $ctx->tree() . '/lib/' . $l . '.php';
    $fake = qw_fake($ctx);
    $ctx->t($fake !== '', 'QV00 control: the fake model and uCRM answer');
    if ($fake === '') return;
    $on = ['quote_fees_enabled' => '1', 'connection_quote_full_enabled' => '1'];

    $ctx->run('QF60 the full block on the website: every line, the totals, transport and tax, then the website\'s closing — no lead-in, no payment lines, no YES', function () use ($ctx, $fake, $on) {
        qf_http('POST', $fake . '/__test/set', qv_ucrm(qb_data()));
        [$site] = qw_site($ctx, $fake, 'qf60', $on);
        $ctx->t($site !== '', 'QF60 control: the copy serves web_chat.php');
        [$j, $p] = qw_ask($site, $fake, "Here are our two options.\n<<QUOTATION>>");
        $want = "Here are our two options.\n\n" . qb_standard() . "\n\n" . qb_mini() . "\n\nTransport is charged extra.\n✅ " . QuoteTaxLine::TEXT . "\n\n" . ConnectionQuote::WEB_CLOSING;
        $ctx->eq([$j['reply'] ?? null, $j['escalate'] ?? null], [$want, false], 'QF60 the website block, exactly');
        $ctx->t(strpos($p, DishNetAiBrain::QF_QUOTATION_WEB) !== false && strpos($p, DishNetAiBrain::QF_QUOTATION_WA) === false, 'QF60 the website\'s QUOTATION wording reached the model');
        $ctx->t(strpos((string)($j['reply'] ?? ''), ConnectionQuote::PAY_LEAD) === false && strpos((string)($j['reply'] ?? ''), 'YES 1') === false, 'QF60 no lead-in and no YES');
    });

    $ctx->run('QF61 a refusal at reply time: the website\'s line, escalated', function () use ($ctx, $fake, $on) {
        qf_http('POST', $fake . '/__test/set', qv_ucrm(qb_data()));
        [$site, $data] = qw_site($ctx, $fake, 'qf61', $on);
        [$j] = qw_ask($site, $fake, "Here are the options.\n<<QUOTATION>>", 'How much? (test)', ['end_install' => $data . '/plugin.sqlite3']);
        $ctx->eq([$j['reply'] ?? null, $j['escalate'] ?? null], ["Here are the options.\n\n" . ConnectionQuote::WEB_LINE, true], 'QF61 the website line, escalated');
    });

    $ctx->run('QF62 a fee refusal at offer time keeps the flag: the prompt offers <<QUOTATION>>, the reply is the website line, escalated', function () use ($ctx, $fake, $on) {
        // 5.18.109 (root docs/80 §FW.3.3): the Regulatory Fee's row, $h[4]: the withheld $h[5] refuses nothing
        qf_http('POST', $fake . '/__test/set', qv_ucrm(qb_data(['hardware' => function ($h) { $h[4]['_raw']['taxable'] = true; return $h; }])));
        [$site] = qw_site($ctx, $fake, 'qf62', $on);
        [$j, $p] = qw_ask($site, $fake, "Here are the prices.\n<<QUOTATION>>");
        $ctx->eq([$j['reply'] ?? null, $j['escalate'] ?? null, strpos($p, '  <<QUOTATION>>  ') !== false], ["Here are the prices.\n\n" . ConnectionQuote::WEB_LINE, true, true],
                 'QF62 offered, then the website line and the hand-over');
        $src = (string)file_get_contents($ctx->tree() . '/web_chat.php');
        $ctx->eq(substr_count($src, "        \$_quoteOffer = !empty(\$_qb['ok']);\n"), 1, 'QF62 CQM31\'s anchored line occurs exactly once');
    });
}];
