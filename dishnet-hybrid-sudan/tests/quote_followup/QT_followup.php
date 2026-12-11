<?php
declare(strict_types=1);
/**
 * Section QT of tests/test_quote_followup.php — 5.18.108's follow-up scan (root docs/77 §QF.7.3, R2; the case QF59 of
 * §QF.10.1): FollowUpPolicy::threadText() reads only the model's own words of an assistant row, with every verbatim operator
 * text removed, so our own quotation's tax line never closes a follow-up as "escalated"; a customer's word still does, and
 * so does a paraphrase; the run and the doctor build the same text; and every fixed and recommended text scans clean. TEST
 * ONLY. Every text here is fictitious.
 */

/** A getMessages() row. */
function qt_row(string $dir, string $role, string $body, $meta = null): array
{
    return ['direction' => $dir, 'role' => $role, 'body' => $body, 'metadata' => $meta === null ? null : (is_array($meta) ? json_encode($meta) : $meta)];
}

$QF_SECTIONS['QT'] = ['title' => 'Part QF: the follow-up scan reads only the model\'s own words (5.18.108, root docs/77 §QF.7.3)', 'run' => function (QfCtx $ctx) {
    $tree = $ctx->tree();
    foreach (['bootstrap_data', 'StoreInterface', 'SqliteStore', 'ConversationService', 'BrainContext', 'DishNetAiBrain', 'KitTaxNote', 'EmailReplyPolicy',
              'ConnectionQuote', 'FeeProducts', 'QuoteTaxLine', 'FollowUpPolicy'] as $l) require_once $tree . '/lib/' . $l . '.php';
    qx_boot($ctx);
    $esc = function (string $t): string { $r = EmailReplyPolicy::scanForEscalation($t); return !empty($r['escalate']) ? (string)$r['matched'] : ''; };
    $own = 'Here are our two options.';
    $block = $own . "\n\n" . qb_block();

    $ctx->run('QF59 the full block (with "UCC charges") and a YES reply in the thread: open under the full layout; today\'s text and verdict with it off', function () use ($ctx, $esc, $own, $block) {
        $rows = [qt_row('in', 'customer', 'How much to get connected? (test)'), qt_row('out', 'assistant', $block, ['channel' => 'sales', 'own_len' => strlen($own), 'cq' => ['v' => 1]]),
                 qt_row('in', 'customer', 'YES 1'), qt_row('out', 'assistant', AiReplyWorker::QF_YES_UNSURE, ['channel' => 'sales', 'own_len' => 0, 'cq_yes' => ['of' => 1]])];
        $ctx->eq($esc(FollowUpPolicy::threadText($rows, true, [])), '', 'QF59 the full layout: nothing closes it');
        $old = implode("\n", array_column($rows, 'body'));
        $ctx->eq([FollowUpPolicy::threadText($rows, false, []), $esc(FollowUpPolicy::threadText($rows, false, []))], [$old, 'ucc'], 'QF59 off: today\'s bytes, and today\'s verdict');
        // code-built text that is no operator fact: an operator's transport line placed in the block, holding an escalation word —
        // read only if the scan read past the model's own words (the strip list cannot know every placed text)
        $placed = $own . "\n\n" . str_replace('Transport is charged extra.', 'Transport is charged extra; a complaint about delivery goes to the office (test).', qb_block());
        $rows2 = [qt_row('out', 'assistant', $placed, ['channel' => 'sales', 'own_len' => strlen($own)])];
        $ctx->eq([$esc(FollowUpPolicy::threadText($rows2, true, [])), $esc(FollowUpPolicy::threadText($rows2, false, [])) !== ''], ['', true],
                 'QF59 a placed text beyond the model\'s own words is never read under the full layout (read with it off)');
        $rows[] = qt_row('in', 'customer', 'I will report you to UCC (test)');
        $ctx->eq($esc(FollowUpPolicy::threadText($rows, true, [])), 'ucc', 'QF59 control: the customer\'s own word still closes it');
    });

    $ctx->run('QF59 a model reply repeating an operator text word for word stays open; a paraphrase still closes; an old-string-form row is read', function () use ($ctx, $esc) {
        $prices = 'All prices include all taxes — URA taxes and UCC charges are already in them.';
        $cfg = ['ai_fact_prices' => $prices];
        $rep = 'Sure. ' . $prices . ' Anything else (test)';
        $rows = [qt_row('out', 'assistant', $rep, ['channel' => 'sales', 'own_len' => strlen($rep)])];
        $ctx->eq($esc(FollowUpPolicy::threadText($rows, true, $cfg)), '', 'QF59 the configured PRICES fact repeated word for word: open');
        $note = 'Yes. ' . strtoupper(KitTaxNote::DEFAULT_NOTE);
        $ctx->eq($esc(FollowUpPolicy::threadText([qt_row('out', 'assistant', $note, json_encode(json_encode(['own_len' => strlen($note)])))], true, ['ai_fact_kit_taxes' => 'Something else now (test).'])), '',
                 'QF59 KitTaxNote::DEFAULT_NOTE repeated (in capitals, in the old string form) after the key changed: open');
        $para = 'UCC fees are included in our prices (test).';
        $ctx->eq($esc(FollowUpPolicy::threadText([qt_row('out', 'assistant', $para, ['own_len' => strlen($para)])], true, [])), 'ucc', 'QF59 a paraphrase in the model\'s own words still closes it');
        $ctx->eq($esc(FollowUpPolicy::threadText([qt_row('out', 'assistant', 'The UCC registration (test).', ['handover' => true])], true, [])), 'ucc', 'QF59 a row with no own_len is read whole, as today');
    });

    $ctx->run('QF59 the run and the doctor build the text through threadText() with the configuration, on the full layout\'s gate', function () use ($ctx) {
        foreach (['cron/followup_run.php' => '$text   = FollowUpPolicy::threadText($thread, $qfOwnOnly, $config);',
                  'tools/followup_doctor.php' => "'thread_text' => FollowUpPolicy::threadText(\$msgs, \$qfOwnOnly, \$config),"] as $f => $needle) {
            $src = (string)file_get_contents($ctx->tree() . '/' . $f);
            $ctx->t(substr_count($src, $needle) === 1 && substr_count($src, '$qfOwnOnly = FeeProducts::fullOn($config, $dataDir);') === 1, 'QF59 ' . $f);
        }
    });

    $ctx->run('QF59 every fixed and recommended text scans clean (S5, QF-O1): the YES and payment replies, FEE_NOTE, the recommended facts and Knowledge Base texts', function () use ($ctx, $esc) {
        $texts = [
            'the YES reply' => AiReplyWorker::QF_YES_REPLY, 'the unsure reply' => AiReplyWorker::QF_YES_UNSURE, 'the payment reply' => AiReplyWorker::QF_PAID_REPLY,
            'FEE_NOTE' => KitTaxNote::FEE_NOTE, 'the lead-in' => ConnectionQuote::PAY_LEAD, 'the closing' => ConnectionQuote::YES_CLOSING, 'the website closing' => ConnectionQuote::WEB_CLOSING,
            'ai_fact_prices (recommended)' => 'All our prices include all taxes. Every kit we sell carries a one-time Regulatory Fee, the kit\'s registration fee, and its plan carries monthly Support Charges; their amounts are in the price list.',
            'TBC_REGULATORY (recommended title)' => 'licensing or legality questions — not the Regulatory Fee, the kit\'s one-time registration fee, which is in the price list',
            'TOTAL_TO_GET_CONNECTED (recommended)' => 'Never answer this with the kit price alone. Give it as a list — the kit, the installation, the one-time Regulatory Fee and any other one-time charge in the live catalogue — then a clearly labelled TOTAL TO GET CONNECTED, then the monthly amount separately: the plan plus the monthly Support Charges when the customer buys a kit (with their own kit, a colleague confirms the monthly charges), never folded into the total. A charge that belongs on the list but has no price in the catalogue is named as still to be confirmed, never left out. Our prices include all taxes; never calculate a tax or state a rate.',
        ];
        $hit = [];
        foreach ($texts as $k => $t) if ($esc($t) !== '') $hit[] = $k . ': ' . $esc($t);
        $ctx->eq($hit, [], 'QF59 none of the ' . count($texts) . ' holds an escalation word');
        $ctx->eq($esc('Your UCC charges'), 'ucc', 'QF59 control: the scan finds "ucc"');
    });
}];
