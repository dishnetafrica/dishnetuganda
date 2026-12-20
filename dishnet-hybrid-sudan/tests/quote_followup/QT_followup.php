<?php
declare(strict_types=1);
/**
 * Section QT of tests/test_quote_followup.php — 5.18.108's follow-up scan (root docs/77 §QF.7.3, R2; the case QF59 of
 * §QF.10.1): FollowUpPolicy::threadText() reads only the model's own words of an assistant row, with every verbatim operator
 * text removed, so our own quotation's tax line never closes a follow-up as "escalated"; a customer's word still does, and
 * so does a paraphrase; the run and the doctor build the same text; and every fixed and recommended text scans clean. TEST
 * ONLY. Every text here is fictitious.
 * 5.18.109 (root docs/80 §FW.3.5): on Uganda, in both modes, every outbound row is also stripped of the plugin's fixed
 * sentences, today's and every earlier form (threadText's $uganda); the run passes its Uganda test, and so does the doctor.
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

    // 5.18.109 (root docs/80 §FW.3.5): the block's tax line no longer says "UCC", so the off-mode control carries a staff summary row in
    // its 5.18.108 form (QuoteTaxLine::LEGACY), which today's text reads whole
    $ctx->run('QF59 the full block and a YES reply in the thread: open under the full layout; today\'s text and verdict with it off', function () use ($ctx, $esc, $own, $block) {
        $rows = [qt_row('in', 'customer', 'How much to get connected? (test)'), qt_row('out', 'assistant', $block, ['channel' => 'sales', 'own_len' => strlen($own), 'cq' => ['v' => 1]]),
                 qt_row('in', 'customer', 'YES 1'), qt_row('out', 'assistant', AiReplyWorker::QF_YES_UNSURE, ['channel' => 'sales', 'own_len' => 0, 'cq_yes' => ['of' => 1]])];
        $ctx->eq($esc(FollowUpPolicy::threadText($rows, true, [])), '', 'QF59 the full layout: nothing closes it');
        $rowsOff = array_merge($rows, [qt_row('out', 'agent', "*Total: UGX 123,456*\n✅ " . QuoteTaxLine::LEGACY[0])]);
        $old = implode("\n", array_column($rowsOff, 'body'));
        $ctx->eq([FollowUpPolicy::threadText($rowsOff, false, []), $esc(FollowUpPolicy::threadText($rowsOff, false, []))], [$old, 'ucc'], 'QF59 off: today\'s bytes, and today\'s verdict');
        $ctx->eq([$esc(FollowUpPolicy::threadText($rowsOff, false, [], true)), $esc(FollowUpPolicy::threadText($rowsOff, true, [], true))], ['', ''],
                 'QF59 on Uganda, off and on: the legacy summary row no longer closes it (§FW.3.5)');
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
        // 5.18.109 (root docs/80 §FW.3.5): an operator text outside the fixed list, so only the operatorText strip can open it (MQF38)
        $prices = 'Our prices include every charge, the UCC fee too (test).';
        $cfg = ['ai_fact_prices' => $prices];
        $rep = 'Sure. ' . $prices . ' Anything else (test)';
        $rows = [qt_row('out', 'assistant', $rep, ['channel' => 'sales', 'own_len' => strlen($rep)])];
        $ctx->eq($esc(FollowUpPolicy::threadText($rows, true, $cfg)), '', 'QF59 the configured PRICES fact repeated word for word: open');
        // 5.18.109 (root docs/80 §FW.3.5): DEFAULT_NOTE says no "UCC" any more; the point kept is that the built-in note is stripped whatever
        // the key says — asserted on the text itself
        $note = 'Yes. ' . strtoupper(KitTaxNote::DEFAULT_NOTE);
        $tn = FollowUpPolicy::threadText([qt_row('out', 'assistant', $note, json_encode(json_encode(['own_len' => strlen($note)])))], true, ['ai_fact_kit_taxes' => 'Something else now (test).']);
        $ctx->eq([trim($tn), strpos($tn, 'regulatory')], ['yes.', false],
                 'QF59 KitTaxNote::DEFAULT_NOTE repeated (in capitals, in the old string form) after the key changed: stripped');
        $para = 'UCC fees are included in our prices (test).';
        $ctx->eq($esc(FollowUpPolicy::threadText([qt_row('out', 'assistant', $para, ['own_len' => strlen($para)])], true, [])), 'ucc', 'QF59 a paraphrase in the model\'s own words still closes it');
        $ctx->eq($esc(FollowUpPolicy::threadText([qt_row('out', 'assistant', 'The UCC registration (test).', ['handover' => true])], true, [])), 'ucc', 'QF59 a row with no own_len is read whole, as today');
    });

    $ctx->run('QF59 the run and the doctor build the text through threadText() with the configuration, on the full layout\'s gate', function () use ($ctx) {
        // 5.18.109 (root docs/80 §FW.3.5): and each passes its Uganda test
        foreach (['cron/followup_run.php' => '$text   = FollowUpPolicy::threadText($thread, $qfOwnOnly, $config, $ugRun);',
                  'tools/followup_doctor.php' => "'thread_text' => FollowUpPolicy::threadText(\$msgs, \$qfOwnOnly, \$config, \$fdUganda),"] as $f => $needle) {
            $src = (string)file_get_contents($ctx->tree() . '/' . $f);
            $ctx->t(substr_count($src, $needle) === 1 && substr_count($src, '$qfOwnOnly = FeeProducts::fullOn($config, $dataDir);') === 1, 'QF59 ' . $f);
        }
        $ctx->t(substr_count((string)file_get_contents($ctx->tree() . '/tools/followup_doctor.php'), '$fdUganda = FeeProducts::uganda($config, $dataDir);') === 1
                && substr_count((string)file_get_contents($ctx->tree() . '/cron/followup_run.php'), '$ugRun = StaffJobsGate::applies($config, $dataDir);') === 1,
                'QF59 the doctor\'s Uganda test is the run\'s (StaffJobsGate with the data folder)');
    });

    // 5.18.109 (root docs/80 §FW.3.5): the Uganda strip itself, row by row
    $ctx->run('QF59u on Uganda every fixed sentence, today\'s and each earlier form, leaves an outbound row in both modes; inbound and paraphrase still close; South Sudan as before', function () use ($ctx, $esc) {
        $fixed = ['QuoteTaxLine::TEXT' => QuoteTaxLine::TEXT, 'KitTaxNote::DEFAULT_NOTE' => KitTaxNote::DEFAULT_NOTE, 'ConnectionQuote::LEGACY_TAX_LINE' => ConnectionQuote::LEGACY_TAX_LINE,
                  'QuoteTaxLine::LEGACY[0]' => QuoteTaxLine::LEGACY[0], 'QuoteTaxLine::LEGACY[1]' => QuoteTaxLine::LEGACY[1],
                  'KitTaxNote::LEGACY[0]' => KitTaxNote::LEGACY[0], 'KitTaxNote::LEGACY[1]' => KitTaxNote::LEGACY[1]];
        foreach ($fixed as $what => $s) {
            foreach (['assistant', 'agent'] as $role) {
                $row = qt_row('out', $role, 'Thanks (test). ' . $s . ' Bye (test).');
                $ctx->eq([FollowUpPolicy::threadText([$row], false, [], true), FollowUpPolicy::threadText([$row], true, [], true)], ['thanks (test).   bye (test).', 'thanks (test).   bye (test).'],
                         "QF59u {$what}, outbound ({$role}): stripped off and on, exactly");
            }
        }
        $ctx->eq(count(array_unique(array_values($fixed) + [ConnectionQuote::DEFAULT_TAX_LINE])), 7, 'QF59u seven distinct fixed sentences (DEFAULT_TAX_LINE is DEFAULT_NOTE)');
        $odd = qt_row('out', 'agent', "✅ ALL  prices include all taxes —\nURA taxes and UCC   charges are already in them.");
        $ctx->eq($esc(FollowUpPolicy::threadText([$odd], false, [], true)), '', 'QF59u capitals, doubled spaces and a newline inside the sentence: still stripped');
        $in = qt_row('in', 'customer', QuoteTaxLine::LEGACY[0]);
        $ctx->eq([$esc(FollowUpPolicy::threadText([$in], false, [], true)), $esc(FollowUpPolicy::threadText([$in], true, [], true))], ['ucc', 'ucc'], 'QF59u the same sentence inbound still closes it');
        $para = qt_row('out', 'agent', 'UCC fees are included (test).');
        $ctx->eq($esc(FollowUpPolicy::threadText([$para], false, [], true)), 'ucc', 'QF59u a person\'s paraphrase outbound still closes it');
        $mix = [qt_row('out', 'agent', '✅ ' . QuoteTaxLine::LEGACY[0]), qt_row('in', 'customer', 'I will complain to the office (test)')];
        $r = EmailReplyPolicy::scanForEscalation(FollowUpPolicy::threadText($mix, false, [], true));
        $ctx->eq([!empty($r['escalate']), (string)($r['matched'] ?? '')], [true, 'complain'], 'QF59u after a stripped row, the customer\'s own word is the match');
        $ss = [qt_row('out', 'agent', '✅ ' . QuoteTaxLine::LEGACY[0]), qt_row('out', 'assistant', 'Hi ' . KitTaxNote::LEGACY[0], ['own_len' => 2])];
        $ctx->eq([FollowUpPolicy::threadText($ss, false, []), FollowUpPolicy::threadText($ss, false, [], false)], [implode("\n", array_column($ss, 'body')), implode("\n", array_column($ss, 'body'))],
                 'QF59u South Sudan ($uganda false), off: today\'s bytes');
        $ctx->eq([$esc(FollowUpPolicy::threadText($ss, false, [])), $esc(FollowUpPolicy::threadText($ss, true, []))], ['ucc', 'ucc'], 'QF59u South Sudan, off and on: today\'s verdict');
        $ownRow = qt_row('out', 'assistant', 'Sure. ' . QuoteTaxLine::LEGACY[1], ['own_len' => 6]);
        $noOwn = qt_row('out', 'assistant', 'Note: ' . QuoteTaxLine::LEGACY[1], ['handover' => true]);
        $ctx->eq([FollowUpPolicy::threadText([$ownRow], true, [], true), $esc(FollowUpPolicy::threadText([$noOwn], true, [], true))], ['sure.', ''],
                 'QF59u Uganda with own_len: the own prefix as today; a row with no own_len carrying a legacy sentence: stripped');
    });

    // 5.18.109 (root docs/80 §FW.3.5): §QF.8.2's recommended texts are not to be used (§FW.3.6) and FEE_NOTE is retired; in their place every
    // text Part FW puts before a customer — the two sentences, the settings' amount sentences (O-9, O-10, a fictitious amount)
    // and the 11 Dec interim, the four Knowledge Base rows as the seed ships them, and the prompt's new fragment
    $ctx->run('QF59 every fixed and recommended text scans clean (S5, QF-O1, §FW.3.5): the YES and payment replies, Part FW\'s texts and Knowledge Base rows', function () use ($ctx, $esc) {
        $seed = [];
        foreach ((array)(json_decode((string)file_get_contents($ctx->tree() . '/tools/knowledge_seed.json'), true)['items'] ?? []) as $it) $seed[(string)($it['item_key'] ?? '')] = $it;
        $texts = [
            'the YES reply' => AiReplyWorker::QF_YES_REPLY, 'the unsure reply' => AiReplyWorker::QF_YES_UNSURE, 'the payment reply' => AiReplyWorker::QF_PAID_REPLY,
            'the lead-in' => ConnectionQuote::PAY_LEAD, 'the closing' => ConnectionQuote::YES_CLOSING, 'the website closing' => ConnectionQuote::WEB_CLOSING,
            'QuoteTaxLine::TEXT' => QuoteTaxLine::TEXT, 'KitTaxNote::DEFAULT_NOTE' => KitTaxNote::DEFAULT_NOTE, 'ConnectionQuote::DEFAULT_TAX_LINE' => ConnectionQuote::DEFAULT_TAX_LINE,
            'the O-9 amount sentence' => 'Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX 123,456, the kit\'s registration fee, charged on top of the kit price.',
            'the FW amount sentence (O-10)' => 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX 123,456, paid on top of the kit price.',
            'the 11 Dec interim' => 'Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit\'s registration fee, charged on top of the kit price.',
            'TBC_REGULATORY title' => (string)($seed['TBC_REGULATORY']['title'] ?? 'MISSING ucc'),
            'TOTAL_TO_GET_CONNECTED answer' => (string)($seed['TOTAL_TO_GET_CONNECTED']['answer'] ?? 'MISSING ucc'),
            'TOTAL_TO_GET_CONNECTED wa_answer' => (string)($seed['TOTAL_TO_GET_CONNECTED']['wa_answer'] ?? 'MISSING ucc'),
            'RULE_NEVER_CALCULATE_TAX answer' => (string)($seed['RULE_NEVER_CALCULATE_TAX']['answer'] ?? 'MISSING ucc'),
            'FEE_REGULATORY answer' => (string)($seed['FEE_REGULATORY']['answer'] ?? 'MISSING ucc'),
            'the prompt\'s fragment' => 'the Regulatory Fee, a delivery fee',
        ];
        $hit = [];
        foreach ($texts as $k => $t) if ($esc($t) !== '') $hit[] = $k . ': ' . $esc($t);
        $ctx->eq($hit, [], 'QF59 none of the ' . count($texts) . ' holds an escalation word');
        $ctx->eq($esc('Your UCC charges'), 'ucc', 'QF59 control: the scan finds "ucc"');
    });
}];
