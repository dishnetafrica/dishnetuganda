<?php
declare(strict_types=1);
/**
 * Section HA — 5.18.107 (root docs/76 §W.3; §L W.3): "customer care" and "call me" get the office line.
 *
 * The brain's short-circuit keeps its fixed hand-over and adds 'human_ask'; on Uganda the worker appends, after the
 * check, a blank line and the approved OFFICE_LOCATION row's wa_answer (trimmed, cut at 400 characters), and nothing else
 * — never the row's answer field, never ai_fact_office. Part K's floor still judges the final text, the office line among
 * the facts it excuses, and Part K stays silent on that turn. South Sudan, the website chat and email drafts unchanged.
 * Through the real worker (section KR's harness). The design names test_human_ask_office.php; a section of
 * tests/test_quote_followup.php, as Parts K, Q and W.1 are (recorded). Every number and message is fictitious. TEST ONLY.
 */

const HA_FIXED  = "Of course — I'm connecting you with someone from our team now. They'll pick this up shortly.";
/** The office line the fixture's row carries: a fictitious number from the tests' own range. */
const HA_OFFICE = 'Our office: Plot 1 Test Road, Kampala (test). Call 0700 000 451.';
/** HA03's line names the sales team — one of Part K's alert triggers (QuotedAlert::namesSalesTeam), so the turn's silence is
 *  what keeps the alert from going: a line without a trigger would let a copy that drops the silence pass unseen. */
const HA_OFFICE_TEAM = 'Office TT06, Plot 1 Test Road (test). Our sales team answers on 0700 000 451.';

/** The OFFICE_LOCATION row, as the knowledge screen stores it; $answer is the prompt text a reply must never carry. */
function ha_row(array $b, string $wa, string $status = 'approved', string $answer = 'HA-ANSWER-FIELD: the model is told the office hours (test).'): void
{
    $b['pdo']->prepare("INSERT INTO knowledge_items (item_key, kind, title, answer, wa_answer, status, updated_by) VALUES ('OFFICE_LOCATION', 'fact', 'Office location', ?, ?, ?, 'test')
                        ON CONFLICT(item_key) DO UPDATE SET answer = excluded.answer, wa_answer = excluded.wa_answer, status = excluded.status")
             ->execute([$answer, $wa, $status]);
}

/** One worker turn for $text on a fresh book; [what the customer was sent, the book, the conversation, the run's output, the guard's prompt]. */
function ha_turn(QfCtx $ctx, string $evo, string $phone, string $text, array $extra, ?callable $prep = null, string $raw = 'Hello, how can we help? (test)', string $quoted = ''): array
{
    qf_fake_evo();
    $b = kr_book($ctx, $evo, 'ha', $extra);
    if ($prep !== null) $prep($b);
    $c = $quoted !== '' ? kr_quoted($b, $phone, $quoted) : qf_conv($b['pdo'], $phone, 'sales');
    kr_in($b, $c, $phone, $text);
    [, $out, , $last] = kr_work($ctx, $b, qx_wcfg($b), $raw);
    return [kr_sent($evo, $phone)['customer'], $b, $c, $out, $last];
}

/** The quoted_floor events stored so far. */
function ha_floor_events(array $b): int
{
    return count(array_filter((array)($b['store']->load('ai_security_events.json') ?? []), function ($e) { return ($e['event'] ?? '') === 'quoted_floor'; }));
}

$QF_SECTIONS['HA'] = ['title' => 'W.3: "customer care" and "call me" get the office line — the OFFICE_LOCATION row\'s wa_answer after the fixed hand-over, Uganda only (5.18.107, root docs/76 §W.3)', 'run' => function (QfCtx $ctx) {
    qx_boot($ctx);
    foreach (['QuoteInPlay', 'QuotedFloor', 'QuotedAlert', 'LineOwner', 'StaffDirectory', 'PhoneNumber', 'TenantProfile', 'AlertService', 'KnowledgeBase', 'InboundMailWorker'] as $l) {
        if (is_file($ctx->tree() . '/lib/' . $l . '.php')) require_once $ctx->tree() . '/lib/' . $l . '.php';
    }
    $evo = qf_fake_evo();
    $ctx->t($evo !== '', 'HA00 control: the fake Evolution answers');
    if ($evo === '') return;
    $ph = function (int $n): string { return '2567000' . sprintf('%05d', 45100 + $n); };
    $row = function (string $wa, string $status = 'approved') { return function (array $b) use ($wa, $status) { ha_row($b, $wa, $status); }; };

    $ctx->run('HA01 Uganda, "customer care" and "call me": the fixed hand-over, a blank line, the row\'s wa_answer; handed over; the run\'s first event, an empty prompt for the check, and the check does not refuse it', function () use ($ctx, $evo, $ph, $row) {
        foreach (['customer care' => 1, 'Please call me (test)' => 2] as $text => $n) {
            [$sent, $b, $c, $out, $last] = ha_turn($ctx, $evo, $ph($n), $text, [], $row(HA_OFFICE));
            $ctx->eq([$sent, kr_handed($b, $c), $last], [[HA_FIXED . "\n\n" . HA_OFFICE], true, ''], "HA01 \"{$text}\": the office line after the hand-over", $out);
        }
        // control: a turn that is not a request for a person gets no office line
        [$sent] = ha_turn($ctx, $evo, $ph(3), 'Do you install in Gulu? (test)', [], $row(HA_OFFICE), 'Yes, we install there (test).');
        $ctx->eq($sent, ['Yes, we install there (test).'], 'HA01 control: an ordinary turn is sent as written');
    });

    $ctx->run('HA02 nothing appended: wa_answer empty with ai_fact_office set; the row disabled; no knowledge_items table', function () use ($ctx, $evo, $ph, $row) {
        [$a, , , $oa] = ha_turn($ctx, $evo, $ph(11), 'customer care', ['ai_fact_office' => 'Office: Plot 1 Test Road; call +256 700 000 451 (test)'], $row(''));
        [$d, , , $od] = ha_turn($ctx, $evo, $ph(12), 'customer care', [], $row(HA_OFFICE, 'disabled'));
        [$n, $bn, $cn, $on] = ha_turn($ctx, $evo, $ph(13), 'customer care', [], function (array $b) { $b['pdo']->exec('DROP TABLE knowledge_items'); });
        $ctx->eq([$a, $d, $n], [[HA_FIXED], [HA_FIXED], [HA_FIXED]], 'HA02 the hand-over as today', $oa . $od . $on);
        $ctx->t(kr_handed($bn, $cn), 'HA02 the hand-over itself still happens with no table');
    });

    $ctx->run('HA03 Part K on, a live quotation: "customer care" gets the hand-over and the office line; escalate and needs_human kept; no quoted_reply_text, no floor event, no Part K alert — the office number written differently from ai_fact_office, and again with ai_fact_office "omit"', function () use ($ctx, $evo, $ph, $row) {
        // 5.18.107 (root docs/76 §L W.3; review R5): the other format is one the floor neither reads as a phone nor finds verbatim
        // (dots between the groups), so only the office line itself can excuse the number — HAM6 fails both runs, not one
        foreach (['other format' => ['ai_fact_office' => 'Visit us at Plot 1 Test Road or call +256.700.000.451 (test).'], 'omit' => ['ai_fact_office' => 'omit']] as $how => $extra) {
            $n = $how === 'omit' ? 22 : 21;
            [$sent, $b, $c, $out] = ha_turn($ctx, $evo, $ph($n), 'customer care', $extra, $row(HA_OFFICE_TEAM), 'unused (test)', 'HA-' . $n);
            $st = (string)$b['pdo']->query('SELECT state FROM wa_conversations WHERE id = ' . (int)$c)->fetchColumn();
            $ctx->eq([$sent, kr_handed($b, $c), $st === 'needs_human', ha_floor_events($b), nx_lock($b, 'quoted:HA-' . $n), kr_sent($evo, $ph($n))['owner']],
                     [[HA_FIXED . "\n\n" . HA_OFFICE_TEAM], true, true, 0, 0, 0], "HA03 ({$how}) the office line passes the floor; no Part K alert", $out);
            $ctx->t(QuotedAlert::namesSalesTeam(HA_OFFICE_TEAM, ''), "HA03 ({$how}) control: the line holds an alert trigger, so only the turn's silence keeps the alert back");
        }
    });

    $ctx->run('HA04 the line is cut at 400 characters; the row\'s answer field is never sent', function () use ($ctx, $evo, $ph) {
        $long = 'Our office (test): ' . str_repeat('Plot 1 Test Road, Kampala. ', 20);
        [$sent] = ha_turn($ctx, $evo, $ph(31), 'customer care', [], function (array $b) use ($long) { ha_row($b, '  ' . $long . '  '); });
        $ctx->eq($sent, [HA_FIXED . "\n\n" . mb_substr(trim($long), 0, 400)], 'HA04 the first 400 characters of the trimmed wa_answer');
        $ctx->t(mb_strlen(trim($long)) > 400 && strpos(implode("\n", $sent), 'HA-ANSWER-FIELD') === false, 'HA04 the line was longer than 400; the answer field absent');
    });

    $ctx->run('HA05 South Sudan: the hand-over as today, no office line', function () use ($ctx, $evo, $ph, $row) {
        [$sent, $b, $c, $out] = ha_turn($ctx, $evo, $ph(41), 'customer care', ['tenant_profile' => 'south-sudan', 'timezone' => implode('/', ['Africa', 'Juba'])], $row(HA_OFFICE));
        $ctx->eq([$sent, kr_handed($b, $c)], [[HA_FIXED], true], 'HA05 the fixed hand-over only', $out);
    });

    $ctx->run('HA06 the website chat on Uganda, the row approved: "customer care" gets the fixed hand-over alone', function () use ($ctx) {
        $fake = qw_fake($ctx);
        $ctx->t($fake !== '', 'HA06 control: the fake model answers');
        if ($fake === '') return;
        [$site, $data] = qw_site($ctx, $fake, 'ha06', []);
        $ctx->t($site !== '', 'HA06 control: the copy serves web_chat.php');
        if ($site === '') return;
        $pdo = new \PDO('sqlite:' . $data . '/plugin.sqlite3');
        ha_row(['pdo' => $pdo], HA_OFFICE);
        [$j] = qw_ask($site, $fake, 'unused (test)', 'customer care');
        $ctx->eq([$j['reply'] ?? null, (int)$pdo->query("SELECT COUNT(*) FROM knowledge_items WHERE item_key = 'OFFICE_LOCATION' AND status = 'approved'")->fetchColumn()],
                 [HA_FIXED, 1], 'HA06 the website\'s reply is unchanged (control: the row is there)');
    });

    $ctx->run('HA07 email drafts: the fixed sentence the holding messages copy is unchanged; the brain adds human_ask to the short-circuit only', function () use ($ctx) {
        $ctx->t(count(array_filter((array)InboundMailWorker::HOLDING_MESSAGES, function ($m) { return strpos(HA_FIXED, (string)$m) === 0; })) === 1,
                'HA07 InboundMailWorker::HOLDING_MESSAGES still holds the fixed hand-over\'s first sentence');
        $b = new DishNetAiBrain(['claude_api_key' => 'k-test']);
        $r = $b->reply(['channel' => 'support', 'message' => 'customer care', 'history' => []]);
        $ctx->eq($r, ['reply' => HA_FIXED, 'escalate' => true, 'escalate_reason' => 'Customer asked for a human agent', 'human_ask' => true], 'HA07 the short-circuit, exactly');
    });
}];
