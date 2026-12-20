<?php
declare(strict_types=1);
/**
 * Section QY of tests/test_quote_followup.php — 5.18.108's Part QF end to end through the real worker (root docs/77 §QF.6,
 * §QF.3.6, §QF.12; the cases QF40–QF77 of §QF.10.1 that 5.18.108 carries): the quotation's record (cq), the YES and payment
 * turns — fixed text, no model call, the hand-over on the turn's own key — the window and its seven conditions, the other
 * send paths, and a fee refusal at offer time. The model is the real brain with only the provider call replaced (section
 * QR's harness). TEST ONLY. Every person, number, price and reference is fictitious: the customers are 2567000150xx.
 */

/** A Uganda book with Part Q and both of Part QF's switches on, the worker's settings written for its fresh reads. */
function qy_book(QfCtx $ctx, string $evo, string $tag, array $extra = []): array
{
    return qr_book($ctx, $evo, $tag, $extra + ['quote_fees_enabled' => '1', 'connection_quote_full_enabled' => '1']);
}

/** The model's quotation turn on a new conversation of $phone: [conversation, the reply row's id, the worker's output]. */
function qy_quote(QfCtx $ctx, array $b, string $phone, string $model = "Here are our two options.\n<<QUOTATION>>", ?array $data = null): array
{
    $c = qr_turn($b, $phone, 'How much to get connected at home? (test)');
    [, $out] = qr_work($ctx, $b, qx_wcfg($b), [$model], $data ?? qb_data());
    $row = (int)$b['pdo']->query("SELECT MAX(id) FROM wa_messages WHERE conversation_id = {$c} AND direction = 'out' AND role = 'assistant'")->fetchColumn();
    return [$c, $row, $out];
}

/** Move the quotation row back $s seconds, so rows and events planted "after it" are after it at one-second resolution. */
function qy_back(array $b, int $row, int $s = 600): string
{
    $t = gmdate('Y-m-d H:i:s', time() - $s);
    $b['pdo']->prepare('UPDATE wa_messages SET sent_at = ?, created_at = ? WHERE id = ?')->execute([$t, $t, $row]);
    return $t;
}

/** A stored row's metadata, decoded as a reader decodes it (both stored forms). */
function qy_meta(array $b, int $row): ?array
{
    $m = json_decode((string)$b['pdo']->query("SELECT metadata FROM wa_messages WHERE id = {$row}")->fetchColumn(), true);
    if (is_string($m)) $m = json_decode($m, true);
    return is_array($m) ? $m : null;
}

/** An assistant row planted with its metadata (array: encoded once; string: stored as given), $ago seconds back. */
function qy_plant(array $b, int $c, string $body, $meta, int $ago = 300, string $agent = 'DishNet AI', string $role = 'assistant'): int
{
    $t = gmdate('Y-m-d H:i:s', time() - $ago);
    $b['pdo']->prepare("INSERT INTO wa_messages (conversation_id, direction, role, body, agent_name, metadata, sent_at, created_at) VALUES (?, 'out', ?, ?, ?, ?, ?, ?)")
        ->execute([$c, $role, $body, $agent, is_array($meta) ? json_encode($meta) : $meta, $t, $t]);
    return (int)$b['pdo']->lastInsertId();
}

/** The customer's next message, one worker run: [output, the contexts the model was given, the texts sent to the customer since]. */
function qy_say(QfCtx $ctx, array $b, string $evo, int $c, string $phone, string $text, array $raws = ['A model answer (test).'], ?array $data = null): array
{
    $before = count(qr_texts($evo, $phone));
    kr_in($b, $c, $phone, $text);
    [, $out, $seen] = qr_work($ctx, $b, qx_wcfg($b), $raws, $data ?? qb_data());
    return [$out, $seen, array_slice(qr_texts($evo, $phone), $before)];
}

/** The central number's alerts that name $needle. */
function qy_alerts(string $evo, string $needle): int
{
    return count(array_filter(kr_texts_to($evo, KR_CENTRAL), function ($t) use ($needle) { return strpos($t, $needle) !== false; }));
}

/** 5.18.109 (root docs/80 §FW.3.3): the YES alert's fee words — the Regulatory Fee alone; Support Charges is withheld (FW-D2). */
const QY_FEE_WORDS = 'the uCRM quotation with the Regulatory Fee';

/** 5.18.108 (root docs/77 §QF.13.6): the keys AlertService recorded a send on (its own lock record), in order. */
function qy_keys(array $b): array
{
    try { $rows = (array)$b['store']->load(AlertService::LOCK_FILE); } catch (\Throwable $e) { $rows = []; }
    return array_values(array_filter(array_map(function ($r) { return is_array($r) ? (string)($r['key'] ?? '') : ''; }, $rows), 'strlen'));
}

/** 5.18.108 (root docs/77 §QF.13.6): the YES check itself on book $b, as the worker calls it: [its answer, its output]. */
function qy_check(QfCtx $ctx, array $b, int $c, string $phone, string $text, bool $voice): array
{
    qx_boot($ctx);
    putenv('DN_DATA_DIR=' . $b['data']);
    $out = '';
    try {
        $w = new AiReplyWorker($b['store'], qx_wcfg($b), 30, 10);
        $m = new \ReflectionMethod(AiReplyWorker::class, 'quotationYesTurn'); $m->setAccessible(true);
        ob_start();
        try { $r = $m->invoke($w, $c, 'sales', $phone, $text, $voice); } finally { $out = (string)ob_get_clean(); }
    } finally {
        putenv('DN_DATA_DIR');
    }
    return [$r, $out];
}

/** 5.18.108 (root docs/77 §QF.13.6): the conversation's hand-overs whose reason holds $needle. */
function qy_reason(array $b, int $c, string $needle): int
{
    return count(array_filter(nx_events($b, 'wa.escalation', $c), function ($e) use ($needle) { return strpos((string)($e['payload'] ?? ''), $needle) !== false; }));
}

$QF_SECTIONS['QY'] = ['title' => 'Part QF end to end: the quotation\'s record, the YES and payment turns, the window, the hand-over keys, a fee refusal at offer time (5.18.108, root docs/77 §QF.6, §QF.3.6)', 'run' => function (QfCtx $ctx) {
    qx_boot($ctx);
    $tree = $ctx->tree();
    foreach (['QuoteInPlay', 'QuotedFloor', 'QuotedAlert', 'ConnectionQuote', 'FeeProducts', 'QuoteYes', 'PaymentClaim', 'LineOwner', 'StaffDirectory', 'PhoneNumber',
              'TenantProfile', 'AlertService', 'DishNetTools', 'QuoteTaxLine', 'PaymentOptions', 'EmailReplyPolicy', 'EmailIntentClassifier'] as $l) require_once $tree . '/lib/' . $l . '.php';
    $evo = qf_fake_evo();
    $ctx->t($evo !== '', 'QY00 control: the fake Evolution answers');
    if ($evo === '') return;
    $ph = function (int $n): string { return '2567000150' . sprintf('%02d', $n); };
    $yes1 = 'Thank you! A colleague will prepare your quotation for Option 1 (Starlink Standard Kit with Residential (up to 350 Mbps)) and send it to you on WhatsApp shortly.';

    $ctx->run('QF40 a price question: the block is placed and the reply row records cq — names only, an object in the column; the old string form still read', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf40');
        [$c, $row, $out] = qy_quote($ctx, $b, $ph(1));
        $ctx->eq(qr_texts($evo, $ph(1)), ["Here are our two options.\n\n" . qb_block()], 'QF40 the sentence, then the full block');
        $m = qy_meta($b, $row);
        $raw = json_decode((string)$b['pdo']->query("SELECT metadata FROM wa_messages WHERE id = {$row}")->fetchColumn(), true);
        $ctx->eq([is_array($raw), $m['cq']['v'] ?? null, $m['cq']['yes'] ?? null, $m['own_len'] ?? null], [true, 1, true, strlen('Here are our two options.')],
                 'QF40 an object (encoded once), cq v1 with yes, own_len the model\'s sentence');
        $ctx->eq($m['cq']['opts'] ?? null, [['n' => 1, 'option' => 'standard', 'kit' => 'Starlink Standard Kit', 'plan' => 'Residential (up to 350 Mbps)'],
                                            ['n' => 2, 'option' => 'mini', 'kit' => 'Starlink Mini Kit', 'plan' => 'Starlink Residential Lite ( up to 100 Mbps)']], 'QF40 names only');
        $ctx->t(!preg_match('/\d{4,}/', json_encode($m['cq'])), 'QF40 no amount in the record');
        // control: a cq row in the old string form (encoded twice) is still a quotation to the check
        $b2 = qy_book($ctx, $evo, 'qf40b');
        $c2 = qf_conv($b2['pdo'], $ph(2), 'sales');
        $r2 = qy_plant($b2, $c2, 'Old form (test).', json_encode(json_encode(['channel' => 'sales', 'own_len' => 0, 'cq' => ['v' => 1, 'yes' => true, 'opts' => $m['cq']['opts']]])));
        [, $seen2, $sent2] = qy_say($ctx, $b2, $evo, $c2, $ph(2), 'YES 1');
        $ctx->eq([count($seen2), $sent2], [0, [$GLOBALS['QY_YES1'] ?? 'Thank you! A colleague will prepare your quotation for Option 1 (Starlink Standard Kit with Residential (up to 350 Mbps)) and send it to you on WhatsApp shortly.']], 'QF40 control: the string form is read too', (string)$r2);
    });

    $ctx->run('QF40b the guard blocks the model\'s text: the safe fallback, and no cq', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf40b2');
        [$c, $row] = qy_quote($ctx, $b, $ph(3), "Only UGX 99,999,999 today.\n<<QUOTATION>>");
        $ctx->eq(isset(qy_meta($b, $row)['cq']), false, 'QF40b blocked: no cq on the row');
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(3), 'YES 1');
        $ctx->eq(count($seen), 1, 'QF40b a YES next goes to the model');
    });

    $ctx->run('QF41 "YES 1": the fixed reply with Option 1\'s names, needs_human, wa.escalation, the alert on escalate:conv:<id>:yes:<row> naming both fees, no holding line, no model call', function () use ($ctx, $evo, $ph, $yes1) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf41');
        [$c, $row] = qy_quote($ctx, $b, $ph(4));
        [$out, $seen, $sent] = qy_say($ctx, $b, $evo, $c, $ph(4), 'YES 1');
        $ctx->eq([count($seen), $sent], [0, [$yes1]], 'QF41 no model call; the fixed reply alone (no holding line)');
        $ctx->eq([kr_handed($b, $c), (string)$b['pdo']->query("SELECT state FROM wa_conversations WHERE id = {$c}")->fetchColumn()], [true, 'needs_human'], 'QF41 handed to a person');
        $ctx->eq([qy_alerts($evo, QY_FEE_WORDS), qy_alerts($evo, 'Support Charges')], [1, 0], 'QF41 one alert naming the fee, none naming Support Charges');   // 5.18.109 (root docs/80 §FW.3.3): FW-D2
        $ctx->eq([in_array("escalate:conv:{$c}:yes:{$row}", qy_keys($b), true), in_array("escalate:conv:{$c}", qy_keys($b), true)], [true, false], 'QF41 on escalate:conv:<id>:yes:<row>, never the default key');   // 5.18.108 (root docs/77 §QF.13.6)
        $ctx->eq(qy_alerts($evo, 'Option 1, Starlink Standard Kit with Residential (up to 350 Mbps)'), 1, 'QF41 the alert names the option, kit and plan');
        $last = (int)$b['pdo']->query("SELECT MAX(id) FROM wa_messages WHERE conversation_id = {$c} AND direction = 'out'")->fetchColumn();
        $ctx->eq(qy_meta($b, $last)['cq_yes'] ?? null, ['of' => $row, 'kind' => 'yes', 'option' => 'standard'], 'QF41 the YES row records cq_yes');
        $ctx->eq(qy_meta($b, $last)['own_len'] ?? null, 0, 'QF41 own_len 0: none of it is the model\'s');
        $ctx->t(strpos($out, "conv {$c}: YES to the connection quotation (option 1) — fixed reply sent, handed to a person") !== false, 'QF41 the log line');
        $ctx->t(!preg_match('/\b2567000150/', $out) && stripos($out, 'YES 1') === false, 'QF55 the log names no number and no message text');
    });

    $ctx->run('QF41c punctuation, keycaps and asterisks: "YES-1", "*YES 2*", "yes-mini" take their options; "yes?" goes to the model', function () use ($ctx, $evo, $ph) {
        foreach (['YES-1' => 'Option 1 (', "*YES 2*" => 'Option 2 (', 'yes-mini' => 'Option 2 (', "Yes 1\u{FE0F}\u{20E3}" => 'Option 1 ('] as $i => $want) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf41c' . md5($i));
            [$c] = qy_quote($ctx, $b, $ph(5));
            [, $seen, $sent] = qy_say($ctx, $b, $evo, $c, $ph(5), $i);
            $ctx->t(count($seen) === 0 && strpos($sent[0] ?? '', $want) !== false, 'QF41c ' . json_encode($i) . ' → ' . $want);
        }
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf41cq');
        [$c] = qy_quote($ctx, $b, $ph(6));
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(6), 'yes?');
        $ctx->eq(count($seen), 1, 'QF41c "yes?" → the model');
    });

    $ctx->run('QF42 "yes" → option not stated; QF43 "yes 1 mini" → option not stated', function () use ($ctx, $evo, $ph) {
        foreach (['yes', 'yes 1 mini'] as $k => $t) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf42' . $k);
            [$c] = qy_quote($ctx, $b, $ph(7 + $k));
            [, $seen, $sent] = qy_say($ctx, $b, $evo, $c, $ph(7 + $k), $t);
            $ctx->eq([count($seen), $sent], [0, ['Thank you! A colleague will contact you shortly to confirm which option you prefer and send your quotation.']], 'QF4' . (2 + $k) . ' ' . json_encode($t));
            $ctx->eq(qy_alerts($evo, 'option not stated: ask which'), 1, 'QF4' . (2 + $k) . ' the alert asks which');
        }
    });

    $ctx->run('QF44 a hand-over alert 10 minutes before the YES does not swallow the YES alert; QF45 a second "yes" goes to the model', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf44');
        [$c] = qy_quote($ctx, $b, $ph(9));
        (new AlertService($b['store'], qx_wcfg($b), new EvolutionApiService(qx_wcfg($b))))->notify('escalate:conv:' . $c, 'an earlier hand-over (test)', 30);
        qy_say($ctx, $b, $evo, $c, $ph(9), 'YES 1');
        $ctx->eq([qy_alerts($evo, QY_FEE_WORDS), qy_alerts($evo, 'Support Charges')], [1, 0], 'QF44 the YES alert went, on its own key');   // 5.18.109 (root docs/80 §FW.3.3): FW-D2
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(9), 'yes');
        $ctx->eq(count($seen), 1, 'QF45 the second "yes" → the model (the YES hand-over ended the window)');
    });

    $ctx->run('QF46 a colleague\'s message after the quotation → the model; QF68 a hand-over between → the model', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf46');
        [$c, $row] = qy_quote($ctx, $b, $ph(10));
        qy_back($b, $row);
        qf_msg($b['pdo'], $c, ['direction' => 'out', 'role' => 'agent', 'agent_name' => 'Team', 'body' => 'A colleague here (test).', 'sent_at' => gmdate('Y-m-d H:i:s', time() - 60)]);
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(10), 'YES 1');
        $ctx->eq(count($seen), 1, 'QF46 → the model');
        qf_fake_evo();
        $b2 = qy_book($ctx, $evo, 'qf68');
        [$c2, $row2] = qy_quote($ctx, $b2, $ph(11));
        $t = qy_back($b2, $row2);
        (new EventBus($b2['pdo']))->emit('wa.escalation', 'conversation', $c2, ['reason' => 'test'], 2, 'test');
        [, $seen2] = qy_say($ctx, $b2, $evo, $c2, $ph(11), 'YES 1');
        $ctx->eq(count($seen2), 1, 'QF68 → the model (condition 6, needs_human not required)');
    });

    $ctx->run('QF48 past connection_quote_yes_hours → the model; QF54 the full switch turned off after the quotation → the model', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf48', ['connection_quote_yes_hours' => '1']);
        [$c, $row] = qy_quote($ctx, $b, $ph(12));
        qy_back($b, $row, 7200);
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(12), 'YES 1');
        $ctx->eq(count($seen), 1, 'QF48 two hours after, with one hour set → the model');
        qf_fake_evo();
        $b2 = qy_book($ctx, $evo, 'qf54');
        [$c2] = qy_quote($ctx, $b2, $ph(13));
        qf_set_files($b2, qx_wcfg($b2, ['connection_quote_full_enabled' => '0']));
        [, $seen2] = qy_say($ctx, $b2, $evo, $c2, $ph(13), 'YES 1');
        $ctx->eq(count($seen2), 1, 'QF54 the switch re-read at YES time: off → the model');
    });

    $ctx->run('QF49 a live uCRM quotation (Part K) → the model; QF76 a uCRM quotation sent after the AI\'s ends the window, one sent before does not', function () use ($ctx, $evo, $ph, $yes1) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf49', ['quoted_no_prices_enabled' => '1']);
        [$c, $row] = qy_quote($ctx, $b, $ph(14));
        qf_track_row($b['pdo'], 'QY-49', $ph(14), $c, ['sent_at' => gmdate('Y-m-d H:i:s', time() - 3 * 86400), 'valid_until' => kq_day(5)]);
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(14), 'YES 1');
        $ctx->eq(count($seen), 1, 'QF49 → the model');
        foreach (['after' => 120, 'before' => 3600] as $when => $ago) {
            qf_fake_evo();
            $b2 = qy_book($ctx, $evo, 'qf76' . $when);
            [$c2, $row2] = qy_quote($ctx, $b2, $ph(15));
            qy_back($b2, $row2, 600);
            qf_track_row($b2['pdo'], 'QY-76' . $when, $ph(15), $c2, ['sent_at' => gmdate('Y-m-d H:i:s', time() - $ago), 'valid_until' => '2026-01-01']);
            [, $seen2, $sent2] = qy_say($ctx, $b2, $evo, $c2, $ph(15), 'YES 1');
            $ctx->eq(count($seen2), $when === 'after' ? 1 : 0, 'QF76 a uCRM quotation sent ' . $when . ' the AI\'s (expired, any status) → ' . ($when === 'after' ? 'the model' : 'handled'));
        }
    });

    // 5.18.108 (root docs/77 §QF.6.3, §QF.13.4 R-2): sentAfter() keeps its own read errors and answers null — the YES check
    // says no, with its one line, naming neither the customer's text nor the number
    $ctx->run('QF76b a quotation-evidence read error → the model, with one line naming neither the text nor the number', function () use ($ctx, $evo, $ph) {
        $needle = 'the YES check could not read the quotation evidence';
        $run = function (string $tag, int $n, bool $break) use ($ctx, $evo, $ph, $needle): array {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, $tag);
            [$c, $row] = qy_quote($ctx, $b, $ph($n));
            qy_back($b, $row, 600);
            if ($break) {   // a quote_tracker the read cannot use: the table is there, its columns are not
                $b['pdo']->exec('DROP TABLE IF EXISTS quote_tracker');
                $b['pdo']->exec('CREATE TABLE quote_tracker (id INTEGER PRIMARY KEY)');
            }
            [$out, $seen] = qy_say($ctx, $b, $evo, $c, $ph($n), 'YES 1');
            $lines = array_values(array_filter(explode("\n", $out), function ($l) use ($needle) { return strpos($l, $needle) !== false; }));
            return [count($seen), $lines];
        };
        [$seen, $lines] = $run('qf76b', 41, true);
        $ctx->eq([$seen, count($lines)], [1, 1], 'QF76b the evidence unreadable → the model, and one line');
        $leak = array_filter($lines, function ($l) use ($ph) { return strpos($l, 'YES 1') !== false || strpos($l, substr($ph(41), -9)) !== false || preg_match('/\d{9,}/', $l); });
        $ctx->eq(array_values($leak), [], 'QF76b the line names neither the text nor the number');
        [$seen, $lines] = $run('qf76b-ctl', 42, false);
        $ctx->eq([$seen, count($lines)], [0, 0], 'QF76b control: the evidence readable → handled, no such line');
    });

    $ctx->run('QF64 the plugin\'s own rows do not close the window; QF66 a model question does, until the model answers without one; QF67 a quotation that asked → the model', function () use ($ctx, $evo, $ph, $yes1) {
        $cases = [
            'a "Hi" row (source price_hi)' => [['channel' => 'sales', 'source' => 'price_hi'], 'Hi, any questions? (test)', 0],
            'a holding line ({handover: true})' => [json_encode(['channel' => 'sales', 'handover' => true]), 'Any question? A colleague will reply (test).', 0],
            'a flyer row, no metadata' => [null, 'Our flyer? (test)', 0],
            'an enquiry follow-up row (DishNet Plugin)' => [['channel' => 'sales', 'source' => 'followup'], 'Still interested? (test)', 0],
            'control: a model reply asking a question' => [['channel' => 'sales', 'own_len' => 24], 'Which would you prefer? (test) and more', 1],
        ];
        $n = 16;
        foreach ($cases as $what => [$meta, $body, $model]) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf64' . $n);
            [$c, $row] = qy_quote($ctx, $b, $ph($n));
            qy_back($b, $row);
            qy_plant($b, $c, $body, $meta, 300, strpos($what, 'follow-up') !== false ? 'DishNet Plugin' : 'DishNet AI');
            [, $seen, $sent] = qy_say($ctx, $b, $evo, $c, $ph($n), 'YES 1');
            $ctx->eq(count($seen), $model, 'QF64 ' . $what . ' → ' . ($model ? 'the model' : 'handled'));
            if (!$model) $ctx->eq(in_array("escalate:conv:{$c}:yes:{$row}", qy_keys($b), true), true, 'QF64 ' . $what . ': on the cq row\'s key');   // 5.18.108 (root docs/77 §QF.13.6)
            $n++;
        }
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf66');
        [$c, $row] = qy_quote($ctx, $b, $ph(25));
        [, $s1] = qy_say($ctx, $b, $evo, $c, $ph(25), 'How long does installation take? (test)', ['About a week. Would that work for you?']);
        [, $s2] = qy_say($ctx, $b, $evo, $c, $ph(25), 'yes', ['Great, noted.']);
        [, $s3, $sent3] = qy_say($ctx, $b, $evo, $c, $ph(25), 'YES 1');
        $ctx->eq([count($s1), count($s2), count($s3), $sent3], [1, 1, 0, [$yes1]], 'QF66 a model question → "yes" to the model; then "YES 1" → handled');
        qf_fake_evo();
        $b2 = qy_book($ctx, $evo, 'qf67');
        [$c2] = qy_quote($ctx, $b2, $ph(26), "Here are the options — which suits you?\n<<QUOTATION>>");
        [, $s4] = qy_say($ctx, $b2, $evo, $c2, $ph(26), 'yes');
        $ctx->eq(count($s4), 1, 'QF67 the quotation\'s own words asked → the model');
    });

    $ctx->run('QF66b a model row carrying lead_ask → "Sure" goes to the model; control: without it, handled; QF65 a "yes" after a follow-up row: option not stated', function () use ($ctx, $evo, $ph) {
        foreach ([true, false] as $k => $ask) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf66b' . $k);
            [$c, $row] = qy_quote($ctx, $b, $ph(27 + $k));
            qy_back($b, $row);
            qy_plant($b, $c, 'Thanks. (test)', ['channel' => 'sales', 'own_len' => 7] + ($ask ? ['lead_ask' => true] : []));
            [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(27 + $k), 'Sure');
            $ctx->eq(count($seen), $ask ? 1 : 0, 'QF66b lead_ask ' . ($ask ? 'set → the model' : 'absent → handled'));
        }
    });

    $ctx->run('QF69 the cq row is read by conversation in any identity epoch', function () use ($ctx) {
        $src = (string)file_get_contents($ctx->tree() . '/workers/AiReplyWorker.php');
        $a = strpos($src, 'private function yesNewestCq(');
        $body = $a === false ? '' : substr($src, $a, 1200);
        $ctx->t($body !== '' && stripos($body, 'epoch') === false && strpos($body, 'conversation_id = ?') !== false, 'QF69 no epoch bound on the read');
    });

    $ctx->run('QF70 the other send paths: an `all` opt-out → its own log line and the YES key; the policy refusal, silent and not → the YES key', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf70');
        [$c] = qy_quote($ctx, $b, $ph(29));
        ContactOptOut::fromStore($b['store'])->add($ph(29), ['scope' => ContactOptOut::SCOPE_ALL, 'reason' => 'test', 'source' => 'test']);
        [$out, $seen, $sent] = qy_say($ctx, $b, $evo, $c, $ph(29), 'YES 1');
        $ctx->eq([count($seen), $sent, kr_handed($b, $c)], [0, [], true], 'QF70 opted out: nothing sent, no model, handed over');
        $ctx->t(strpos($out, 'YES or payment reply not sent — opted out; handed to a person') !== false
                && strpos($out, 'the reply was not sent — this number has opted out') === false, 'QF70 its own log line, never today\'s');
        $ctx->eq(qy_alerts($evo, 'opted out of automatic messages — the customer replied YES to Option 1'), 1, 'QF70 the combined reason, on the YES key');
        qf_fake_evo();
        $b2 = qy_book($ctx, $evo, 'qf70p');
        $w = new AiReplyWorker($b2['store'], qx_wcfg($b2), 30, 10);
        $m = new \ReflectionMethod(AiReplyWorker::class, 'refusedByPolicy'); $m->setAccessible(true);
        $c2 = qf_conv($b2['pdo'], $ph(30), 'sales');
        $y = ['of' => 7, 'kind' => 'yes', 'option' => 'standard', 'n' => 1, 'kit' => 'Starlink Standard Kit', 'plan' => 'Residential (up to 350 Mbps)'];
        ob_start();
        try { $m->invoke($w, 'test_reason', $c2, 'sales', $ph(30), $y); } finally { ob_end_clean(); }
        $ctx->eq([kr_handed($b2, $c2), qy_alerts($evo, 'may not send the assistant\'s reply now (test_reason) — the customer replied YES to Option 1')], [true, 1], 'QF70 a refusal that is not silent: the hand-over on the YES key');
        $c3 = qf_conv($b2['pdo'], $ph(31), 'sales');
        ob_start();
        try { $m->invoke($w, 'internal_recipient', $c3, 'sales', $ph(31), ['kind' => 'paid', 'of' => 8] + $y); } finally { ob_end_clean(); }
        $ctx->eq([kr_handed($b2, $c3), qy_alerts($evo, 'internal_recipient) — the customer says they have paid')], [false, 1], 'QF70 a silent refusal: no hand-over, one alert on the paid key');
    });

    $ctx->run('QF72 "I have paid" and an ID-shaped token after the quotation: the fixed payment reply on the paid key; after a YES hand-over, a second claim, a colleague or a later uCRM quotation → the model', function () use ($ctx, $evo, $ph) {
        foreach (['I have paid', 'AB12345678'] as $k => $t) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf72' . $k);
            [$c, $row] = qy_quote($ctx, $b, $ph(32 + $k));
            [, $seen, $sent] = qy_say($ctx, $b, $evo, $c, $ph(32 + $k), $t);
            $ctx->eq([count($seen), $sent, kr_handed($b, $c)], [0, [AiReplyWorker::QF_PAID_REPLY], true], 'QF72 ' . json_encode($t) . ': the payment reply, handed over');
            $ctx->eq(in_array("escalate:conv:{$c}:paid:{$row}", qy_keys($b), true), true, 'QF72 ' . json_encode($t) . ': on escalate:conv:<id>:paid:<row>');   // 5.18.108 (root docs/77 §QF.13.6)
            $ctx->eq(qy_alerts($evo, 'says they have paid after the assistant\'s connection quotation'), 1, 'QF72 the paid alert');
            [, $seen2] = qy_say($ctx, $b, $evo, $c, $ph(32 + $k), 'I have paid');
            $ctx->eq(count($seen2), 1, 'QF72 a second claim → the model');
        }
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf72y');
        [$c] = qy_quote($ctx, $b, $ph(34));
        qy_say($ctx, $b, $evo, $c, $ph(34), 'YES 1');
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(34), 'I have paid');
        $ctx->eq([count($seen), qy_alerts($evo, 'says they have paid')], [1, 0], 'QF72 after a YES hand-over (still needs_human) → the model, no paid alert (S1)');
        qf_fake_evo();
        $b2 = qy_book($ctx, $evo, 'qf72q');
        [$c2] = qy_quote($ctx, $b2, $ph(35));
        [, $seen2] = qy_say($ctx, $b2, $evo, $c2, $ph(35), 'Where do I send the payment?');
        $ctx->eq(count($seen2), 1, 'QF72 a question about paying → the model');
    });

    $ctx->run('QF41b a salesperson\'s own line: the owner alert on <key>:owner and the central copy on <key>, both sent', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf41b');
        $a = new AlertService($b['store'], qx_wcfg($b), new EvolutionApiService(qx_wcfg($b)));
        $r = $a->handover(91, '256700015099', 'sales', 'a reason (test)', kr_line_owner(81, 'Grace', KR_OWNER), 'escalate:conv:91:yes:7');
        $ctx->eq([$r['owner']['sent'] ?? null, $r['central']['sent'] ?? null], [true, true], 'QF41b both copies sent');
        $r2 = $a->handover(91, '256700015099', 'sales', 'a reason (test)', kr_line_owner(81, 'Grace', KR_OWNER), 'escalate:conv:91:yes:7');
        $ctx->eq([$r2['owner']['reason'] ?? null, $r2['central']['reason'] ?? null], ['cooldown', 'cooldown'], 'QF41b control: the same key again is held by its cooldown');
        $r3 = $a->handover(91, '256700015099', 'sales', 'a reason (test)', null);
        $ctx->eq($r3['central']['sent'] ?? null, true, 'QF41b the default key is its own: an earlier keyed alert does not hold it');
    });

    $ctx->run('QF72c a wa.escalation event in the quotation row\'s own second ends the window (>=)', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf72c');
        [$c, $row] = qy_quote($ctx, $b, $ph(39));
        $t = qy_back($b, $row, 600);
        $id = (new EventBus($b['pdo']))->emit('wa.escalation', 'conversation', $c, ['reason' => 'test'], 2, 'test');
        $b['pdo']->prepare('UPDATE events SET created_at = ? WHERE id = ?')->execute([$t, $id]);
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(39), 'YES 1');
        $ctx->eq(count($seen), 1, 'QF72c → the model');
    });

    $ctx->run('QF72b a quotation turn that hands over records no cq: "YES 1" next → the model', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf72b');
        [$c, $row] = qy_quote($ctx, $b, $ph(36), "Here are the options.\n<<QUOTATION>>\n<<ESCALATE wants a call>>");
        $cqRows = (int)$b['pdo']->query("SELECT COUNT(*) FROM wa_messages WHERE conversation_id = {$c} AND metadata LIKE '%\"cq\":%'")->fetchColumn();
        $ctx->eq($cqRows, 0, 'QF72b no cq recorded');
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(36), 'YES 1');
        $ctx->eq(count($seen), 1, 'QF72b → the model');
    });

    $ctx->run('QF73 a fee refusal at offer time with the full switch on: the colleague line and a hand-over, never the model\'s list; one fee alert a day', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf73');
        $bad = qb_data(['hardware' => function ($h) { $h[4]['_raw']['taxable'] = true; return $h; }]);   // 5.18.109 (root docs/80 §FW.3.3): $h[4], the Regulatory Fee
        [$c, , $out] = qy_quote($ctx, $b, $ph(37), "Here are the prices.\n<<QUOTATION>>", $bad);
        $ctx->eq([qr_texts($evo, $ph(37)), kr_handed($b, $c)], [["Here are the prices.\n\n" . ConnectionQuote::COLLEAGUE_LINE], true], 'QF73 the colleague line, handed over');
        $ctx->eq(qy_alerts($evo, 'the connection quotation cannot be built (unfit)'), 1, 'QF73 one fee alert');
        qy_quote($ctx, $b, $ph(38), "Prices.\n<<QUOTATION>>", $bad);
        $ctx->eq(qy_alerts($evo, 'the connection quotation cannot be built (unfit)'), 1, 'QF73 none again within the day');
        $ctx->t(strpos($out, 'refused for its fees (unfit)') !== false, 'QF73 logged, with its code and no price');
    });

    // ── 5.18.108 (root docs/77 §QF.13.6): the second review's coverage — each case §QF.10.1 lists that had none or less ──────

    $ctx->run('QF47 a voice "yes" → no YES; QF52 conversation 0 → no YES (the check itself, as the worker calls it, with its control)', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf47');
        [$c] = qy_quote($ctx, $b, $ph(43));
        [$typed] = qy_check($ctx, $b, $c, $ph(43), 'YES 1', false);
        [$voice] = qy_check($ctx, $b, $c, $ph(43), 'YES 1', true);
        [$zero] = qy_check($ctx, $b, 0, $ph(43), 'YES 1', false);
        $ctx->eq([is_array($typed) ? ($typed['cq_yes']['n'] ?? null) : 'null', $voice, $zero], [1, null, null],
                 'QF47 a voice turn → null (the model answers); QF52 conversation 0 → null; control: the same text typed → Option 1');
    });

    $ctx->run('QF53 the quotation turn\'s send uncertain (HTTP 504): no record, so "YES 1" next → the model', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf53');
        qf_http('GET', $evo . '/__test/fail_instance?name=Sales-UG&code=504');
        [$c, , $out] = qy_quote($ctx, $b, $ph(44));
        qf_http('GET', $evo . '/__test/fail_instance?clear=1');
        $cqRows = (int)$b['pdo']->query("SELECT COUNT(*) FROM wa_messages WHERE conversation_id = {$c} AND metadata LIKE '%\"cq\":%'")->fetchColumn();
        $ctx->eq([$cqRows, strpos($out, 'the reply may have been sent') !== false], [0, true], 'QF53 the send uncertain: no cq recorded');
        [, $seen] = qy_say($ctx, $b, $evo, $c, $ph(44), 'YES 1');
        $ctx->eq(count($seen), 1, 'QF53 → the model');
    });

    $ctx->run('QF70b each send path of a YES and of a payment turn hands over on its own key: uncertain (both), opt-out (payment), a refusal not silent (payment), a silent refusal (YES)', function () use ($ctx, $evo, $ph) {
        $n = 45;
        foreach (['YES 1' => 'yes', 'I have paid' => 'paid'] as $t => $kind) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf70u' . $kind);
            [$c, $row] = qy_quote($ctx, $b, $ph($n));
            qf_http('GET', $evo . '/__test/fail_instance?name=Sales-UG&code=504');
            [$out, $seen] = qy_say($ctx, $b, $evo, $c, $ph($n), $t);
            qf_http('GET', $evo . '/__test/fail_instance?clear=1');
            $ctx->eq([count($seen), kr_handed($b, $c), in_array("escalate:conv:{$c}:{$kind}:{$row}", qy_keys($b), true), in_array("escalate:conv:{$c}", qy_keys($b), true)],
                     [0, true, true, false], "QF70b uncertain {$kind}: no model call, handed over on escalate:conv:<id>:{$kind}:<row>, never the default key");
            $ctx->t(strpos($out, 'the reply may have been sent') !== false && qy_reason($b, $c, 'reached the customer') === 1, "QF70b uncertain {$kind}: the uncertain reason");
            $n++;
        }
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf70op');
        [$c, $row] = qy_quote($ctx, $b, $ph($n));
        ContactOptOut::fromStore($b['store'])->add($ph($n), ['scope' => ContactOptOut::SCOPE_ALL, 'reason' => 'test', 'source' => 'test']);
        [$out, $seen, $sent] = qy_say($ctx, $b, $evo, $c, $ph($n), 'I have paid');
        $ctx->eq([count($seen), $sent, kr_handed($b, $c), in_array("escalate:conv:{$c}:paid:{$row}", qy_keys($b), true)], [0, [], true, true],
                 'QF70b opted out, payment: nothing sent, no model, handed over on the paid key');
        $n++;
        qf_fake_evo();
        $b2 = qy_book($ctx, $evo, 'qf70pp');
        $w = new AiReplyWorker($b2['store'], qx_wcfg($b2), 30, 10);
        $m = new \ReflectionMethod(AiReplyWorker::class, 'refusedByPolicy'); $m->setAccessible(true);
        $y = ['of' => 9, 'kind' => 'paid', 'option' => null, 'n' => null, 'kit' => '', 'plan' => ''];
        $c2 = qf_conv($b2['pdo'], $ph($n), 'sales');
        ob_start();
        try { $m->invoke($w, 'test_reason', $c2, 'sales', $ph($n), $y); } finally { ob_end_clean(); }
        $ctx->eq([kr_handed($b2, $c2), in_array("escalate:conv:{$c2}:paid:9", qy_keys($b2), true)], [true, true], 'QF70b a refusal that is not silent, payment: handed over on the paid key');
        $n++;
        $c3 = qf_conv($b2['pdo'], $ph($n), 'sales');
        ob_start();
        try { $m->invoke($w, 'internal_recipient', $c3, 'sales', $ph($n), ['kind' => 'yes', 'of' => 10, 'option' => 'standard', 'n' => 1, 'kit' => 'Starlink Standard Kit', 'plan' => 'Residential (up to 350 Mbps)']); } finally { ob_end_clean(); }
        $ctx->eq([kr_handed($b2, $c3), in_array("escalate:conv:{$c3}:yes:10", qy_keys($b2), true)], [false, true], 'QF70b a silent refusal, YES: no hand-over, one alert on the YES key');
    });

    $ctx->run('QF76c after a later uCRM quotation — set paid, declined, past valid_until, or only in the 48-hour lag rows — "yes" and "I have paid" each → the model, Part K on and off; control: none → handled', function () use ($ctx, $evo, $ph) {
        $n = 50; $got = []; $want = [];
        foreach (['off' => [], 'on' => ['quoted_no_prices_enabled' => '1']] as $k => $kx) {
            foreach (['paid', 'declined', 'expired', 'lag only', 'control: none'] as $state) {
                foreach (['yes', 'I have paid'] as $t) {
                    qf_fake_evo();
                    $b = qy_book($ctx, $evo, 'qf76c' . $n, $kx);
                    [$c, $row] = qy_quote($ctx, $b, $ph($n));
                    qy_back($b, $row, 600);
                    $at = gmdate('Y-m-d H:i:s', time() - 120);
                    if ($state === 'lag only') {
                        qf_qmsg($b['pdo'], $c, 'quote_manual', qf_ref_text('QY-76c' . $n), $at);
                    } elseif ($state !== 'control: none') {
                        $key = qf_track_row($b['pdo'], 'QY-76c' . $n, $ph($n), $c, ['sent_at' => $at, 'valid_until' => $state === 'expired' ? '2026-01-01' : kq_day(5)]);
                        if ($state !== 'expired') $b['pdo']->prepare('UPDATE quote_tracker SET status = ? WHERE quote_key = ?')->execute([$state, $key]);
                    }
                    [, $seen] = qy_say($ctx, $b, $evo, $c, $ph($n), $t);
                    $got[] = "K {$k}, {$state}, \"{$t}\" → " . (count($seen) === 1 ? 'the model' : 'handled');
                    $want[] = "K {$k}, {$state}, \"{$t}\" → " . ($state === 'control: none' ? 'handled' : 'the model');
                    $n++;
                }
            }
        }
        $ctx->eq($got, $want, 'QF76c each case');
    });

    $ctx->run('QF72d "I have paid" after a colleague\'s message, after a later uCRM quotation, or past the window → the model', function () use ($ctx, $evo, $ph) {
        $n = 70; $got = [];
        foreach (['a colleague', 'a later uCRM quotation', 'past the window'] as $what) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf72d' . $n, $what === 'past the window' ? ['connection_quote_yes_hours' => '1'] : []);
            [$c, $row] = qy_quote($ctx, $b, $ph($n));
            qy_back($b, $row, $what === 'past the window' ? 7200 : 600);
            if ($what === 'a colleague') qf_msg($b['pdo'], $c, ['direction' => 'out', 'role' => 'agent', 'agent_name' => 'Team', 'body' => 'A colleague here (test).', 'sent_at' => gmdate('Y-m-d H:i:s', time() - 60)]);
            if ($what === 'a later uCRM quotation') qf_track_row($b['pdo'], 'QY-72d' . $n, $ph($n), $c, ['sent_at' => gmdate('Y-m-d H:i:s', time() - 120), 'valid_until' => kq_day(5)]);
            [, $seen] = qy_say($ctx, $b, $evo, $c, $ph($n), 'I have paid');
            $got[$what] = [count($seen), qy_alerts($evo, 'says they have paid')];
            $n++;
        }
        $ctx->eq($got, ['a colleague' => [1, 0], 'a later uCRM quotation' => [1, 0], 'past the window' => [1, 0]], 'QF72d each → the model, no paid alert');
    });

    $ctx->run('QF75b a stored YES reply: a clean one is sent with its options filled in; one with a digit or an escalation word falls back to the built-in text, with one warn line', function () use ($ctx, $evo, $ph) {
        $n = 75; $got = [];
        $cases = [
            'clean'      => [['connection_quote_yes_reply' => 'Thanks! A colleague will send Option {n}, {kit}, shortly (test).'], 'YES 1', 'Thanks! A colleague will send Option 1, Starlink Standard Kit, shortly (test).', 0],
            'a digit'    => [['connection_quote_yes_reply' => 'Thanks! Pay 5 now (test).'], 'YES 1', AiReplyWorker::QF_YES_REPLY, 1],
            'escalation' => [['connection_quote_yes_reply' => 'Thanks! The UCC fee comes next (test).'], 'YES 1', AiReplyWorker::QF_YES_REPLY, 1],
            'unsure, escalation' => [['connection_quote_yes_reply_unsure' => 'Thanks! Which one? Our regulator asks (test).'], 'yes', AiReplyWorker::QF_YES_UNSURE, 1],
        ];
        foreach ($cases as $what => [$set, $t, $text, $warn]) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf75b' . $n, $set);
            [$c] = qy_quote($ctx, $b, $ph($n));
            [$out, $seen, $sent] = qy_say($ctx, $b, $evo, $c, $ph($n), $t);
            $want = $text === AiReplyWorker::QF_YES_REPLY ? strtr($text, ['{n}' => '1', '{kit}' => 'Starlink Standard Kit', '{plan}' => 'Residential (up to 350 Mbps)']) : $text;
            $got[$what] = [count($seen), $sent === [$want], substr_count($out, 'holds a digit or an escalation word — the built-in text was sent')];
            $n++;
        }
        $ctx->eq($got, ['clean' => [0, true, 0], 'a digit' => [0, true, 1], 'escalation' => [0, true, 1], 'unsure, escalation' => [0, true, 1]], 'QF75b each case');
    });

    $ctx->run('QF41b end to end: escalateYes hands a salesperson\'s own line to its owner on <key>:owner and the central copy on <key>', function () use ($ctx, $evo, $ph) {
        foreach ([true, false] as $owned) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf41be' . (int)$owned);
            $c = qf_conv($b['pdo'], $ph(80), 'sales');
            qx_boot($ctx);
            putenv('DN_DATA_DIR=' . $b['data']);
            try {
                $w = new AiReplyWorker($b['store'], qx_wcfg($b), 30, 10);
                if ($owned) {
                    $evoProp = new \ReflectionProperty(AiReplyWorker::class, 'evo'); $evoProp->setAccessible(true);
                    $reg = new \ReflectionProperty(EvolutionApiService::class, 'registry'); $reg->setAccessible(true);
                    $reg->setValue($evoProp->getValue($w), ['contexts' => ['sales' => new ChannelContext(['channel_id' => 'sales', 'role' => 'sales',
                        'owner_type' => 'staff', 'owner_staff_id' => 81, 'handover_to' => 'owner', 'status' => 'active'], 'Sales-UG')]]);
                    $lo = new \ReflectionProperty(AiReplyWorker::class, 'lineOwner'); $lo->setAccessible(true);
                    $lo->setValue($w, kr_line_owner(81, 'Grace', KR_OWNER));
                }
                $m = new \ReflectionMethod(AiReplyWorker::class, 'escalateYes'); $m->setAccessible(true);
                ob_start();
                try { $m->invoke($w, $c, 'sales', $ph(80), 'a reason (test)', "escalate:conv:{$c}:yes:7", true); } finally { ob_end_clean(); }
            } finally { putenv('DN_DATA_DIR'); }
            $k = qy_keys($b);
            $ctx->eq([in_array("escalate:conv:{$c}:yes:7", $k, true), in_array("escalate:conv:{$c}:yes:7:owner", $k, true), count(kr_texts_to($evo, KR_OWNER)) > 0],
                     [true, $owned, $owned], 'QF41b ' . ($owned ? 'the owner\'s line: both keys, the owner alerted' : 'control: a department line, the central key alone'));
        }
    });

    $ctx->run('QF69 the number becomes a uCRM client between the quotation and the YES (the identity epoch moves): still handled', function () use ($ctx, $evo, $ph, $yes1) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf69b');
        [$c] = qy_quote($ctx, $b, $ph(81));
        $before = (int)$b['pdo']->query("SELECT identity_epoch FROM wa_conversations WHERE id = {$c}")->fetchColumn();
        (new ConversationService($b['data'], $b['pdo']))->beginTurn($c, ConversationService::identityKey(4242));
        [, $seen, $sent] = qy_say($ctx, $b, $evo, $c, $ph(81), 'YES 1');
        $after = (int)$b['pdo']->query("SELECT identity_epoch FROM wa_conversations WHERE id = {$c}")->fetchColumn();
        $ctx->eq([$after > $before, count($seen), $sent], [true, 0, [$yes1]], 'QF69 the epoch moved, and "YES 1" is handled');
    });

    $ctx->run('QF76d read errors are a no with one line: the newest cq row unreadable; the newest model reply unreadable (it may have asked); controls', function () use ($ctx, $evo, $ph) {
        $n = 82; $got = [];
        foreach (['cq unreadable' => 'cq', 'model reply unreadable' => 'model', 'control: neither' => ''] as $what => $kind) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf76d' . $n);
            [$c, $row] = qy_quote($ctx, $b, $ph($n));
            qy_back($b, $row, 600);
            if ($kind === 'cq') qy_plant($b, $c, 'Options again (test).', ['channel' => 'sales', 'own_len' => 0, 'cq' => ['v' => 2, 'yes' => true]], 300);
            if ($kind === 'model') qy_plant($b, $c, 'Would Tuesday suit you? (test)', '{"channel":"sales","own_len":23,', 300);
            [$out, $seen] = qy_say($ctx, $b, $evo, $c, $ph($n), 'yes');
            $got[$what] = [count($seen), substr_count($out, "the YES check could not read the quotation's record"), substr_count($out, 'the YES check could not read the newest model reply')];
            $n++;
        }
        $ctx->eq($got, ['cq unreadable' => [1, 1, 0], 'model reply unreadable' => [1, 0, 1], 'control: neither' => [0, 0, 0]], 'QF76d each case');
    });

    $ctx->run('QF50 a burst "Yes" + "option 2" → Option 2; QF51 "Yes" + a question → the model; QF41d "YES 1" twice → one reply, one alert (the worker\'s own gather)', function () use ($ctx, $evo, $ph) {
        $n = 86; $got = [];
        $cases = ['QF50' => ['Yes', 'option 2'], 'QF51' => ['Yes', 'is transport included'], 'QF41d' => ['YES 1', 'YES 1']];
        foreach ($cases as $id => [$t1, $t2]) {
            qf_fake_evo();
            $b = qy_book($ctx, $evo, 'qf50' . $n, ['ai_burst_merge_enabled' => '1']);
            [$c] = qy_quote($ctx, $b, $ph($n));
            $before = count(qr_texts($evo, $ph($n)));
            kr_in($b, $c, $ph($n), $t1);
            kr_in($b, $c, $ph($n), $t2);
            [, $out, $seen] = qr_work($ctx, $b, qx_wcfg($b), ['A model answer (test).'], qb_data());
            $sent = array_slice(qr_texts($evo, $ph($n)), $before);
            $got[$id] = [count($seen), count($sent), strpos($sent[0] ?? '', $id === 'QF50' ? 'Option 2 (' : 'Option 1 (') !== false,
                         qy_alerts($evo, QY_FEE_WORDS)];   // 5.18.109 (root docs/80 §FW.3.3): FW-D2
            $n++;
        }
        $ctx->eq($got, ['QF50' => [0, 1, true, 1], 'QF51' => [1, 1, false, 0], 'QF41d' => [0, 1, true, 1]],
                 'QF50, QF51, QF41d through the worker: [model calls, texts sent, the option named, YES alerts]');
    });

    $ctx->run('QF56 the YES hand-over does not mark the uCRM quotation sent after it as taken; control: a colleague\'s message after that quotation does', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qy_book($ctx, $evo, 'qf56');
        [$c, $row] = qy_quote($ctx, $b, $ph(89));
        qy_back($b, $row, 900);
        $pdo = $b['pdo'];
        $pdo->prepare('UPDATE wa_messages SET sent_at = ?, created_at = ? WHERE conversation_id = ? AND direction = \'out\'')->execute([gmdate('Y-m-d H:i:s', time() - 900), gmdate('Y-m-d H:i:s', time() - 900), $c]);
        qy_say($ctx, $b, $evo, $c, $ph(89), 'YES 1');
        $pdo->prepare('UPDATE wa_messages SET sent_at = ?, created_at = ? WHERE conversation_id = ? AND direction = \'out\' AND id > ?')->execute([gmdate('Y-m-d H:i:s', time() - 600), gmdate('Y-m-d H:i:s', time() - 600), $c, $row]);
        $pdo->prepare('UPDATE events SET created_at = ? WHERE event_type = \'wa.escalation\' AND entity_id = ?')->execute([gmdate('Y-m-d H:i:s', time() - 600), $c]);
        $sent = gmdate('Y-m-d H:i:s', time() - 300);
        qf_track_row($pdo, 'QY-56', $ph(89), $c, ['sent_at' => $sent, 'valid_until' => kq_day(5)]);
        $ctx->eq([kr_handed($b, $c), HumanTakeover::since($pdo, $ph(89), [$c], $sent)], [true, null], 'QF56 handed over at the YES, and the quotation made after it is not taken');
        qf_msg($pdo, $c, ['direction' => 'out', 'role' => 'agent', 'agent_name' => 'Team', 'body' => 'A colleague here (test).', 'sent_at' => gmdate('Y-m-d H:i:s', time() - 60)]);
        $ctx->t(HumanTakeover::since($pdo, $ph(89), [$c], $sent) !== null, 'QF56 control: a colleague\'s message after it does take it');
    });

    $ctx->run('QF77 PaymentClaim and QuoteYes, unit: the questions, the amounts and the negations are null; the clear claims match; the released classifier\'s statement holds', function () use ($ctx) {
        $nul = ['Is payment made before installation?', 'Where do I send the proof of payment?', 'Is the payment done through Airtel?', 'Once I have deposited the money, when do you install?',
                'have you received my payment', 'paid to which number', 'I have paid?', 'Can I pay later? I have paid for the kit elsewhere', 'I have not paid yet', 'I will pay tomorrow',
                'did you receive the money I sent', 'payment is done', "I haven't paid", str_repeat('x', 70) . ' i have paid', '0700000123', 'UGX2758036', 'Shs335185', '2x377000',
                '335185shs', '2758036UGX', '50000ugx', 'A12345678',
                // 5.18.108 (root docs/77 §QF.13.6 C2): a reference not of item 5's shape — a bare number, an amount, letters only
                'I have paid ref 12345678', 'paid ref ugx2758036', 'paid ref 0700000123', 'paid txn abcdefghij'];
        $bad = array_values(array_filter($nul, function ($t) { return PaymentClaim::claim($t) !== null; }));
        $ctx->eq($bad, [], 'QF77 each of the ' . count($nul) . ' is null');
        $hit = ['I have paid' => 'phrase', 'paid' => 'phrase', 'Already paid' => 'phrase', "I've paid" => 'phrase', "I\u{2019}ve paid" => 'phrase', "We've paid" => 'phrase',
                'we have paid' => 'phrase', 'I sent the money via Airtel' => 'phrase', 'Payment done' => 'phrase', 'Hello, I have paid, thank you' => 'phrase',
                'I have paid, ref AB12345678' => 'phrase', 'I have paid, ref MP210.1234X' => 'phrase', 'AB12345678' => 'txn_id'];
        $got = []; foreach ($hit as $t => $w) $got[$t] = PaymentClaim::claim($t);
        $ctx->eq($got, $hit, 'QF77 each of the ' . count($hit) . ' matches');
        // §QF.6.11's statement about the e-mail classifier, pinned: it takes three of the four questions as payment claims
        $cls = array_map(function ($t) { return EmailIntentClassifier::classify(['subject' => '', 'body' => $t])['category'] ?? null; }, array_slice($nul, 0, 4));
        $ctx->eq($cls, ['payment_claim', 'payment_claim', 'payment_claim', 'schedule_request'], 'QF77 the released e-mail classifier calls the first three questions payment claims, the fourth a schedule request — so it is never reused here');
        $words = ['YES-1' => ['1'], 'yes,2' => ['2'], 'Yes1' => ['1'], "Yes 1\u{FE0F}\u{20E3}" => ['1'], '*YES 2*' => ['2'], 'yes-mini' => ['mini'], 'yes' => [], 'yes 1 mini' => ['1', 'mini'],
                  "Yes\nYes 1" => ['1'], "YES 1\nYES 1" => ['1'], 'Yes 1 thank you' => ['1'], 'Hello, yes 2' => ['2'], "Yes\noption 2" => ['option 2']];
        $gw = []; foreach ($words as $t => $w) $gw[$t] = QuoteYes::words($t);
        $ctx->eq($gw, $words, 'QF41c/QF41d the grammar: punctuation replaced, keycaps read, repeats collapsed, courtesy removed');
        $no = ['yes?', 'ok', 'okay', "\u{1F44D}", 'thanks', 'option 2', "I'll take the mini", 'yes but is transport included', "Yes 1\nYes 2", 'yes 1 yes 2'];
        $ctx->eq(array_values(array_filter($no, function ($t) { return QuoteYes::words($t) !== null; })), [], 'QF41d none of the ' . count($no) . ' is a YES');
        $opts = [['n' => 1, 'option' => 'standard'], ['n' => 2, 'option' => 'mini']];
        $ctx->eq([QuoteYes::pick(['1', 'mini'], $opts), QuoteYes::pick(['1', 'standard'], $opts)['n'] ?? null, QuoteYes::pick([], $opts)], [null, 1, null], 'QF43 two that disagree: not stated; two that agree: that one');
    });
}];
