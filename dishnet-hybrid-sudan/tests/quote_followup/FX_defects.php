<?php
declare(strict_types=1);
/**
 * Section FX of tests/test_quote_followup.php — 5.18.107's step 1, the pre-existing defects (root docs/76 §J F-1, F-7, F-8,
 * F-11; §L). TEST ONLY.
 *
 * Uganda only; South Sudan is shown unchanged beside each fix. Driven through the real code from the copy: the sender
 * (cron/followup_send.php, in a child process, qf_cron), the AI reply worker (workers/AiReplyWorker.php, in this process,
 * its model replaced by a brain that never leaves it), EvolutionApiService and NotificationService against the fake
 * Evolution, and DishNetTools with a uCRM client that answers from memory.
 *
 *   F-1   an enquiry follow-up is stored as 'DishNet Plugin' on Uganda, so a customer message that arrived while it was
 *         being sent is still answered by the AI.
 *   F-7   a reply an `all` opt-out suppressed is final: no retry, no second model call, one hand-over with no holding line,
 *         one log line without the phone.
 *   F-8   the assistant's photo and flyer go as CLASS_REPLY (a STOP no longer drops them; `all` still does); sendImage()
 *         with no class is CLASS_PROACTIVE; an Inbox image passes the transactional opt-out check, then goes as
 *         CLASS_STAFF.
 *   F-11  normaliseInvoice() reads `number` when `invoiceNumber` is absent, on Uganda: the account summary, the invoice list
 *         and the prompt's "Latest invoice:" line carry it.
 *
 * Every person and number is fictitious.
 */

/** The copy's classes this section drives, loaded once. */
function qx_boot(QfCtx $ctx): void
{
    static $done = false;
    if ($done) return;
    $done = true;
    $tree = $ctx->tree();
    foreach (['bootstrap_data', 'StoreInterface', 'SqliteStore', 'UtcClock', 'ContactOptOut', 'EventBus', 'ConversationService',
              'AlertService', 'EvoWebhookGuard', 'EvolutionApiService', 'DishNetAiBrain', 'CrmApiClient', 'DishNetTools',
              'NotificationService', 'HumanTakeover', 'QuoteChase', 'FollowUpService', 'TenantProfile', 'StaffJobsGate'] as $l) {
        require_once $tree . '/lib/' . $l . '.php';
    }
    require_once $tree . '/workers/WorkerBase.php';
    require_once $tree . '/workers/AiReplyWorker.php';
}

/** The worker's own settings on top of a book's: the live cooldown (5), an alert number and a holding line. */
function qx_wcfg(array $b, array $extra = []): array
{
    return $extra + $b['cfg'] + ['wa_human_cooldown_minutes' => 5, 'alert_whatsapp' => '256700000999',
                                 'ai_handover_message' => 'Thank you, a colleague will reply shortly (test).',
                                 'ai_provider' => 'openai', 'openai_api_key' => 'test-key-never-called'];
}

/**
 * One run of the real AI reply worker on book $b, its model answering $answer (a string, or the brain's whole array).
 * [run summary, its output, model calls].
 */
function qx_work(QfCtx $ctx, array $b, array $cfg, $answer): array
{
    qx_boot($ctx);
    putenv('DN_DATA_DIR=' . $b['data']);
    $out = '';
    try {
        $w = new AiReplyWorker($b['store'], $cfg, 30, 10);
        $brain = new class($cfg) extends DishNetAiBrain {
            public $answer = '';
            public $calls = 0;
            public function isConfigured(): bool { return true; }
            public function reply(array $context): array
            {
                $this->calls++;
                return is_array($this->answer) ? $this->answer : ['reply' => (string)$this->answer];
            }
            public function getLastUsage(): array { return []; }
        };
        $brain->answer = $answer;
        $rp = new \ReflectionProperty(AiReplyWorker::class, 'brain');
        $rp->setAccessible(true);
        $rp->setValue($w, $brain);
        ob_start();
        try { $r = $w->run(); } finally { $out = (string)ob_get_clean(); }
    } finally {
        putenv('DN_DATA_DIR');
    }
    return [$r, $out, $brain->calls];
}

/** The real worker on book $b, built and not run: its private image sends are called directly (X08b). */
function qx_worker_only(QfCtx $ctx, array $b, array $cfg): AiReplyWorker
{
    qx_boot($ctx);
    putenv('DN_DATA_DIR=' . $b['data']);
    try { return new AiReplyWorker($b['store'], $cfg, 30, 10); } finally { putenv('DN_DATA_DIR'); }
}

/** Call one of the worker's private methods; [its return, what it printed]. */
function qx_call(AiReplyWorker $w, string $method, array $args): array
{
    $m = new \ReflectionMethod(AiReplyWorker::class, $method);
    $m->setAccessible(true);
    ob_start();
    try { $r = $m->invokeArgs($w, $args); } finally { $out = (string)ob_get_clean(); }
    return [$r, $out];
}

/** An ai.reply event as the webhook queues one (received $receivedAt, UTC), and the customer's row it follows. Its id. */
function qx_inbound(array $b, int $conv, string $phone, string $text, string $receivedAt, string $chan = 'sales'): int
{
    qf_msg($b['pdo'], $conv, ['direction' => 'in', 'role' => 'customer', 'body' => $text, 'wa_message_id' => 'QX-IN-' . bin2hex(random_bytes(4)),
                              'sent_at' => $receivedAt, 'created_at' => $receivedAt]);
    return (new EventBus($b['pdo']))->emit('ai.reply', 'conversation', $conv, [
        'channel' => $chan, 'whatsapp_instance' => $chan === 'sales' ? 'Sales-UG' : 'DishNet-UG', 'customer_phone' => $phone,
        'message' => $text, 'push_name' => 'Test', 'wa_message_id' => 'QX-EV-' . bin2hex(random_bytes(4)),
        'remote_jid' => $phone . '@s.whatsapp.net', 'received_at' => gmdate('c', (int)strtotime($receivedAt . ' UTC')),
    ], 5, 'evo_webhook');
}

/** The fake Evolution's text and media calls to $number. */
function qx_calls(string $evo, string $kind, string $number): array
{
    $all = (array)(qf_http('GET', $evo . '/__test/state')[1][$kind . '_calls'] ?? []);
    return array_values(array_filter($all, function ($c) use ($number) { return (string)($c['number'] ?? '') === $number; }));
}

/** A uCRM client that answers from memory: one client, and the invoice rows given. */
function qx_crm(array $invoices)
{
    return new class('http://127.0.0.1:9', 'qx-key', $invoices) extends CrmApiClient {
        private $rows;
        public function __construct(string $u, string $k, array $rows) { parent::__construct($u, $k); $this->rows = $rows; }
        public function get(string $path): ?array
        {
            if (strpos($path, 'clients/') === 0) return ['id' => 7, 'firstName' => 'Test', 'lastName' => 'Client', 'accountBalance' => 0];
            if (strpos($path, 'invoices') === 0) return $this->rows;
            return [];
        }
    };
}

/** The tools on configuration $cfg with qx_crm($invoices) in place of uCRM. */
function qx_tools(QfCtx $ctx, array $b, array $cfg, array $invoices): DishNetTools
{
    qx_boot($ctx);
    $t = new DishNetTools($b['store'], $cfg, $ctx->tree());
    $rp = new \ReflectionProperty(DishNetTools::class, 'crm');
    $rp->setAccessible(true);
    $rp->setValue($t, qx_crm($invoices));
    return $t;
}

/** The prompt's DATA block for an account, as the brain writes it. */
function qx_prompt_account(array $cfg, array $account): string
{
    $m = new \ReflectionMethod(DishNetAiBrain::class, 'dataBlock');
    $m->setAccessible(true);
    return (string)$m->invoke(new DishNetAiBrain($cfg), ['account' => $account]);
}

$QF_SECTIONS['FX'] = ['title' => 'The pre-existing defects F-1, F-7, F-8, F-11 (5.18.107, root docs/76 §J)', 'run' => function (QfCtx $ctx) {
    qx_boot($ctx);
    $evo = qf_fake_evo();
    $ctx->t($evo !== '', 'X00 control: the fake Evolution answers');
    if ($evo === '') return;
    $ug = function (string $tag, array $extra = []) use ($ctx, $evo): array {
        return $ctx->book($extra + ['evo_api_url' => $evo, 'evo_api_key' => 'fake-key-qx', 'followup_enabled' => '1'] + QF_UG, $tag);
    };
    $ss = function (string $tag, array $extra = []) use ($ctx, $evo): array {
        return $ctx->book($extra + ['tenant_profile' => 'south-sudan', 'timezone' => QF_TZ, 'evo_instance_support' => 'DishNet-UG',
                                    'evo_instance_account' => 'DishNet-UG', 'evo_instance_sales' => 'Sales-UG', 'evo_api_url' => $evo,
                                    'evo_api_key' => 'fake-key-qx', 'followup_enabled' => '1'], $tag);
    };
    $optOut = function (array $b, string $phone, string $scope): void {
        $r = ContactOptOut::fromStore($b['store'])->add($phone, ['scope' => $scope, 'reason' => 'test', 'source' => 'test']);
        if (empty($r['ok'])) throw new \RuntimeException('the opt-out fixture was not written');
    };
    $event = function (array $b, int $id): array {
        return qf_rows($b['pdo'], 'SELECT status, attempts, error FROM events WHERE id = ?', [$id])[0] ?? [];
    };
    $mark = function (string $out, string $phone): bool { return strpos($out, $phone) !== false || strpos($out, substr($phone, 3)) !== false; };

    // ---------------------------------------------------------------- F-1: the follow-up is not a colleague
    // The race: the customer's message arrives while the sender is sending, so its received_at stands before the stored
    // follow-up's sent_at. The real sender sends and stores; the real worker then handles the customer's event.
    $f1 = function (array $b, string $phone) use ($ctx): array {
        $e = qf_enquiry($b, $phone, 'sales');
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()]);
        $row = qf_rows($b['pdo'], "SELECT role, agent_name, sent_at, metadata FROM wa_messages WHERE conversation_id = ? AND direction = 'out' ORDER BY id DESC LIMIT 1", [$e['conv']])[0] ?? [];
        return [$e, $rc, $out, $row];
    };
    $ctx->run('X01 F-1: on Uganda the real sender stores an enquiry follow-up as role agent, \'DishNet Plugin\', never a colleague', function () use ($ctx, $evo, $ug, $f1) {
        qf_fake_evo();
        $b = $ug('x01'); $phone = '256700010101';
        [$e, $rc, $out, $row] = $f1($b, $phone);
        $meta = json_decode((string)($row['metadata'] ?? ''), true) ?: [];
        $ctx->eq([$rc, count(qx_calls($evo, 'text', $phone)), $row['role'] ?? null, $row['agent_name'] ?? null, $meta['source'] ?? null, (int)($meta['followup_id'] ?? 0) === $e['fid']],
                 [0, 1, 'agent', 'DishNet Plugin', 'followup', true], 'X01 sent once; stored as agent / DishNet Plugin with its follow-up metadata', $out);
        $before = gmdate('Y-m-d H:i:s', (int)strtotime($row['sent_at'] . ' UTC') - 2);
        $cs = new ConversationService($b['data'], $b['pdo']);
        $ctx->eq([$cs->humanRepliedSince($e['conv'], $before), HumanTakeover::since($b['pdo'], $phone, [$e['conv']], $before)], [false, null],
                 'X01 humanRepliedSince and HumanTakeover read no colleague after a moment before the send');
    });

    $ctx->run('X02 F-1: a customer message that arrived while the follow-up was sent is answered by the AI (Uganda)', function () use ($ctx, $evo, $ug, $f1, $event) {
        qf_fake_evo();
        $b = $ug('x02'); $phone = '256700010201';
        [$e, , , $row] = $f1($b, $phone);
        $eid = qx_inbound($b, $e['conv'], $phone, 'Yes, do you have the kit? (test)', gmdate('Y-m-d H:i:s', (int)strtotime($row['sent_at'] . ' UTC') - 2));
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'We have the Standard Kit in stock (test reply).');
        $ai = qf_rows($b['pdo'], "SELECT body FROM wa_messages WHERE conversation_id = ? AND agent_name = 'DishNet AI'", [$e['conv']]);
        $texts = array_column(qx_calls($evo, 'text', $phone), 'text');
        $ctx->eq([$calls, $event($b, $eid)['status'] ?? null, in_array('We have the Standard Kit in stock (test reply).', $texts, true), count($ai),
                  strpos($out, 'a colleague replied after this message arrived') === false],
                 [1, 'done', true, 1, true], 'X02 the model asked once, the reply sent and stored as DishNet AI; no "a colleague replied" step-aside', $out);
    });

    $ctx->run('X03 F-1 South Sudan unchanged: the follow-up is stored as \'DishNet\', and the worker stands aside as before', function () use ($ctx, $evo, $ss, $f1, $event) {
        qf_fake_evo();
        $b = $ss('x03'); $phone = '256700010301';
        [$e, $rc, $out, $row] = $f1($b, $phone);
        $ctx->eq([$rc, count(qx_calls($evo, 'text', $phone)), $row['role'] ?? null, $row['agent_name'] ?? null], [0, 1, 'agent', 'DishNet'],
                 'X03 South Sudan: sent once, stored as agent / DishNet (5.18.106\'s row)', $out);
        $eid = qx_inbound($b, $e['conv'], $phone, 'Yes please (test)', gmdate('Y-m-d H:i:s', (int)strtotime($row['sent_at'] . ' UTC') - 2));
        [, $wout, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'never sent (test)');
        $ctx->eq([$calls, $event($b, $eid)['status'] ?? null, count(qx_calls($evo, 'text', $phone)), strpos($wout, 'a colleague replied after this message arrived') !== false],
                 [0, 'done', 1, true], 'X03 South Sudan: the worker reads the follow-up as a colleague\'s reply and adds nothing (unchanged)', $wout);
    });

    // ---------------------------------------------------------------- F-7: a suppressed reply is final
    $ctx->run('X04 F-7: an `all` opt-out — the reply suppressed is final: no retry, the model asked once, one hand-over with no holding line, one log line without the phone', function () use ($ctx, $evo, $ug, $optOut, $event, $mark) {
        qf_fake_evo();
        $b = $ug('x04'); $phone = '256700010401';
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        $optOut($b, $phone, ContactOptOut::SCOPE_ALL);
        $eid = qx_inbound($b, $conv, $phone, 'How much is the kit? (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'The kit is in stock (test reply).');
        // a retry, had one been scheduled, is due now: the second run would claim it and ask the model again
        $b['pdo']->prepare("UPDATE events SET next_retry_at = datetime('now', '-1 minute') WHERE id = ? AND status IN ('pending', 'failed')")->execute([$eid]);
        [, $out2, $calls2] = qx_work($ctx, $b, qx_wcfg($b), 'The kit is in stock (test reply).');
        $ev = $event($b, $eid);
        $esc = qf_rows($b['pdo'], "SELECT payload FROM events WHERE event_type = 'wa.escalation' AND entity_id = ?", [$conv]);
        $state = qf_rows($b['pdo'], 'SELECT state FROM wa_conversations WHERE id = ?', [$conv])[0]['state'] ?? null;
        $ctx->eq([$calls, $calls2, $ev['status'] ?? null, (int)($ev['attempts'] ?? -1) <= 1, count(qx_calls($evo, 'text', $phone))],
                 [1, 0, 'done', true, 0], 'X04 the model asked once, never again; the event done on its first attempt; nothing reached the customer', $out . $out2);
        $ctx->eq([$state, count($esc), count(qx_calls($evo, 'text', '256700000999'))], ['needs_human', 1, 1],
                 'X04 one hand-over: needs_human, one wa.escalation event, one staff alert', $out);
        $ctx->eq([substr_count($out, 'has opted out of automatic messages; handed to a person'), strpos($out, 'handover line not sent') === false,
                  strpos($out, 'Evolution send failed') === false, $mark($out . $out2, $phone)],
                 [1, true, true, false], 'X04 one log line; no holding line tried; no "send failed"; no phone number in the worker\'s output', $out);
    });

    $ctx->run('X05 F-7 control: a STOP (scope proactive) does not stop a reply — it is sent, no hand-over (Uganda)', function () use ($ctx, $evo, $ug, $optOut, $event) {
        qf_fake_evo();
        $b = $ug('x05'); $phone = '256700010501';
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        $optOut($b, $phone, ContactOptOut::SCOPE_PROACTIVE);
        $eid = qx_inbound($b, $conv, $phone, 'Is it in stock? (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'Yes, it is in stock (test reply).');
        $ctx->eq([$calls, $event($b, $eid)['status'] ?? null, array_column(qx_calls($evo, 'text', $phone), 'text'), count(qf_rows($b['pdo'], "SELECT id FROM events WHERE event_type = 'wa.escalation'"))],
                 [1, 'done', ['Yes, it is in stock (test reply).'], 0], 'X05 the reply sent; no hand-over', $out);
    });

    $ctx->run('X06 F-7 South Sudan unchanged: the suppressed reply is retried as a failed send, the model asked on each attempt', function () use ($ctx, $evo, $ss, $optOut, $event) {
        qf_fake_evo();
        $b = $ss('x06'); $phone = '256700010601';
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        $optOut($b, $phone, ContactOptOut::SCOPE_ALL);
        $eid = qx_inbound($b, $conv, $phone, 'Price? (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'The price is on the flyer (test reply).');
        $ev = $event($b, $eid);
        $ctx->eq([$calls, ($ev['status'] ?? '') !== 'done', strpos((string)($ev['error'] ?? ''), 'Evolution send failed') !== false, count(qx_calls($evo, 'text', $phone)),
                  count(qf_rows($b['pdo'], "SELECT id FROM events WHERE event_type = 'wa.escalation'"))],
                 [1, true, true, 0, 0], 'X06 South Sudan: a failed send, the event left to retry, no hand-over yet (5.18.106\'s behaviour)', $out . ' ' . json_encode($ev));
    });

    // ---------------------------------------------------------------- F-8: the assistant's images, and Inbox images
    $media = function (array $b): void {
        @mkdir($b['data'] . '/photos', 0777, true);
        file_put_contents($b['data'] . '/photos/standard-kit.jpg', str_repeat("\xff", 2048));
        file_put_contents($b['data'] . '/wa_flyer.jpg', str_repeat("\xfe", 4096));
    };
    $withImages = ['reply' => 'Here is the kit and our plans (test reply).', 'photo' => 'standard-kit', 'send_flyer' => true];

    $ctx->run('X07 F-8: a customer who once wrote STOP gets the assistant\'s photo and flyer with the reply, as CLASS_REPLY (Uganda)', function () use ($ctx, $evo, $ug, $optOut, $media, $withImages) {
        qf_fake_evo();
        $b = $ug('x07'); $phone = '256700010701';
        $media($b);
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        $optOut($b, $phone, ContactOptOut::SCOPE_PROACTIVE);
        qx_inbound($b, $conv, $phone, 'Show me the kit (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out] = qx_work($ctx, $b, qx_wcfg($b), $withImages);
        $m = qx_calls($evo, 'media', $phone);
        $stored = qf_rows($b['pdo'], "SELECT media_url FROM wa_messages WHERE conversation_id = ? AND media_type = 'image' ORDER BY id", [$conv]);
        $ctx->eq([count(qx_calls($evo, 'text', $phone)), array_column($m, 'mediatype'), count($stored)], [1, ['image', 'image'], 2],
                 'X07 the reply, then the photo and the flyer reached the customer, both stored', $out);
    });

    $ctx->run('X08 F-8: an `all` opt-out still drops them, and sendImage(CLASS_REPLY) itself is suppressed for an `all` number (Uganda)', function () use ($ctx, $evo, $ug, $optOut, $media, $withImages) {
        qf_fake_evo();
        $b = $ug('x08'); $phone = '256700010801';
        $media($b);
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        $optOut($b, $phone, ContactOptOut::SCOPE_ALL);
        qx_inbound($b, $conv, $phone, 'Show me the kit (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out] = qx_work($ctx, $b, qx_wcfg($b), $withImages);
        $r = (new EvolutionApiService($b['cfg']))->sendImage('sales', $phone, 'http://127.0.0.1:9/qx.jpg', 'x (test)', ContactOptOut::CLASS_REPLY);
        $ctx->eq([count(qx_calls($evo, 'media', $phone)), count(qx_calls($evo, 'text', $phone)), !empty($r['suppressed'])], [0, 0, true],
                 'X08 no image and no text reached the customer; the direct CLASS_REPLY send is suppressed', $out);
    });

    $ctx->run('X08b F-8: the worker\'s own photo and flyer sends — an `all` opt-out drops them, a STOP does not; the class is CLASS_REPLY on Uganda, CLASS_PROACTIVE on South Sudan', function () use ($ctx, $evo, $ug, $ss, $optOut, $media) {
        // the text reply is suppressed first under `all` (F-7 returns before the images), so the worker's image sends are
        // called directly here: what they do with an `all` number cannot be seen through a whole turn
        qf_fake_evo();
        $b = $ug('x08b'); $media($b);
        $optOut($b, '256700010811', ContactOptOut::SCOPE_ALL);
        $optOut($b, '256700010812', ContactOptOut::SCOPE_PROACTIVE);
        $w = qx_worker_only($ctx, $b, qx_wcfg($b));
        foreach (['256700010811', '256700010812'] as $ph) {
            $cv = qf_conv($b['pdo'], $ph, 'sales');
            qx_call($w, 'maybeSendPhoto', [$cv, 'sales', $ph, 'standard-kit']);
            qx_call($w, 'maybeSendFlyer', [$cv, 'sales', $ph]);
        }
        $s = $ss('x08b-ss');
        $ctx->eq([count(qx_calls($evo, 'media', '256700010811')), array_column(qx_calls($evo, 'media', '256700010812'), 'mediatype'),
                  qx_call($w, 'imageClass', [])[0], qx_call(qx_worker_only($ctx, $s, qx_wcfg($s)), 'imageClass', [])[0]],
                 [0, ['image', 'image'], ContactOptOut::CLASS_REPLY, ContactOptOut::CLASS_PROACTIVE],
                 'X08b the `all` number got no image, the STOP number got the photo and the flyer; imageClass() is reply on Uganda, proactive on South Sudan');
    });

    $ctx->run('X09 F-8: sendImage() with no class still sends as CLASS_PROACTIVE — a STOP stops it; CLASS_REPLY passes', function () use ($ctx, $evo, $ug, $optOut) {
        qf_fake_evo();
        $b = $ug('x09'); $phone = '256700010901';
        $optOut($b, $phone, ContactOptOut::SCOPE_PROACTIVE);
        $svc = new EvolutionApiService($b['cfg']);
        $none = $svc->sendImage('sales', $phone, 'http://127.0.0.1:9/qx.jpg', 'none (test)');
        $named = $svc->sendImage('sales', $phone, 'http://127.0.0.1:9/qx.jpg', 'named (test)', ContactOptOut::CLASS_PROACTIVE);
        $reply = $svc->sendImage('sales', $phone, 'http://127.0.0.1:9/qx.jpg', 'reply (test)', ContactOptOut::CLASS_REPLY);
        $ctx->eq([!empty($none['suppressed']), !empty($named['suppressed']), !empty($reply['ok']), array_column(qx_calls($evo, 'media', $phone), 'caption')],
                 [true, true, true, ['reply (test)']], 'X09 no class and CLASS_PROACTIVE are suppressed by a STOP; CLASS_REPLY reaches Evolution');
    });

    $ctx->run('X10 F-8 South Sudan unchanged: after a STOP the assistant\'s photo and flyer are still dropped, the text sent', function () use ($ctx, $evo, $ss, $optOut, $media, $withImages) {
        qf_fake_evo();
        $b = $ss('x10'); $phone = '256700011001';
        $media($b);
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        $optOut($b, $phone, ContactOptOut::SCOPE_PROACTIVE);
        qx_inbound($b, $conv, $phone, 'Show me the kit (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out] = qx_work($ctx, $b, qx_wcfg($b), $withImages);
        $ctx->eq([count(qx_calls($evo, 'text', $phone)), count(qx_calls($evo, 'media', $phone))], [1, 0],
                 'X10 South Sudan: the text sent, no image (5.18.106\'s behaviour)', $out);
    });

    $inbox = function (array $b, string $phone, string $caption): void {
        (new NotificationService($b['store'], $b['cfg']))->sendImage('support', $phone, 'http://127.0.0.1:9/inbox-qx.jpg', $caption, 'inbox_image');
    };
    $ctx->run('X11 F-8: an Inbox image reaches a STOP number, and is refused for an `all` number by the transactional check (Uganda)', function () use ($ctx, $evo, $ug, $optOut, $inbox) {
        qf_fake_evo();
        $b = $ug('x11');
        $optOut($b, '256700011101', ContactOptOut::SCOPE_PROACTIVE);
        $optOut($b, '256700011102', ContactOptOut::SCOPE_ALL);
        $inbox($b, '256700011101', 'stop number (test)');
        $inbox($b, '256700011102', 'all number (test)');
        $inbox($b, '256700011103', 'clean number (test)');
        $ctx->eq([array_column(qx_calls($evo, 'media', '256700011101'), 'caption'), count(qx_calls($evo, 'media', '256700011102')), array_column(qx_calls($evo, 'media', '256700011103'), 'caption')],
                 [['stop number (test)'], 0, ['clean number (test)']], 'X11 the STOP number and the clean number got the image; the `all` number got nothing');
    });

    $ctx->run('X12 F-8 South Sudan unchanged: an Inbox image to a STOP number is still dropped at Evolution', function () use ($ctx, $evo, $ss, $optOut, $inbox) {
        qf_fake_evo();
        $b = $ss('x12');
        $optOut($b, '256700011201', ContactOptOut::SCOPE_PROACTIVE);
        $inbox($b, '256700011201', 'stop number (test)');
        $inbox($b, '256700011203', 'clean number (test)');
        $ctx->eq([count(qx_calls($evo, 'media', '256700011201')), array_column(qx_calls($evo, 'media', '256700011203'), 'caption')], [0, ['clean number (test)']],
                 'X12 South Sudan: the STOP number got nothing, the clean number got the image (5.18.106\'s behaviour)');
    });

    // ---------------------------------------------------------------- F-11: the invoice number
    $only = [['id' => 900, 'number' => '000182', 'createdDate' => '2026-11-24T10:00:00+0300', 'total' => 2900000, 'amountToPay' => 2900000, 'dueDate' => '2026-12-01T00:00:00+0300', 'status' => 1]];
    $both = [['id' => 901, 'invoiceNumber' => 'INV-901', 'number' => '000183', 'total' => 10, 'status' => 1]];
    $none = [['id' => 902, 'total' => 10, 'status' => 1]];
    $ctx->run('X13 F-11: on Uganda a row with `number` and no `invoiceNumber` gives the summary, the list and the prompt that number', function () use ($ctx, $ug, $only, $both, $none) {
        $b = $ug('x13');
        $cfg = $b['cfg'];
        $acct = qx_tools($ctx, $b, $cfg, $only)->getAccount(7);
        $list = qx_tools($ctx, $b, $cfg, $only)->getInvoices(7);
        $p = qx_prompt_account($cfg, (array)($acct['data'] ?? []));
        $ctx->eq([$acct['ok'], $acct['data']['invoice']['number'] ?? null, $list['data'][0]['number'] ?? null, strpos($p, '- Latest invoice: 000182, ') !== false],
                 [true, '000182', '000182', true], 'X13 the account summary, the invoice list and the prompt\'s line carry 000182', $p);
        $ctx->eq([qx_tools($ctx, $b, $cfg, $both)->getInvoices(7)['data'][0]['number'] ?? null, qx_tools($ctx, $b, $cfg, $none)->getInvoices(7)['data'][0]['number'] ?? 'null'],
                 ['INV-901', 'null'], 'X13 a row with both keys keeps invoiceNumber; a row with neither has no number');
        $pn = qx_prompt_account($cfg, (array)(qx_tools($ctx, $b, $cfg, $none)->getAccount(7)['data'] ?? []));
        $ctx->t(strpos($pn, '- Latest invoice: no number') !== false, 'X13 a row with neither key still reads "no number" in the prompt', $pn);
    });

    $ctx->run('X14 F-11 South Sudan unchanged: the same row still reads "no number"', function () use ($ctx, $ss, $only) {
        $b = $ss('x14');
        $cfg = $b['cfg'];
        $acct = qx_tools($ctx, $b, $cfg, $only)->getAccount(7);
        $p = qx_prompt_account($cfg, (array)($acct['data'] ?? []));
        $ctx->eq([$acct['data']['invoice']['number'] ?? 'null', qx_tools($ctx, $b, $cfg, $only)->getInvoices(7)['data'][0]['number'] ?? 'null', strpos($p, '- Latest invoice: no number') !== false],
                 ['null', 'null', true], 'X14 South Sudan: no number in the summary, the list or the prompt (5.18.106\'s behaviour)', $p);
    });

    $ctx->run('X15 F-11 control: Uganda resolved as the live install resolves it — currency_code null in the plugin\'s file, cashbook_base_currency UGX', function () use ($ctx, $only) {
        $b = $ctx->book(['currency_code' => null, 'cashbook_base_currency' => 'UGX', 'timezone' => QF_TZ], 'x15');
        $cfg = $b['cfg'];
        $ctx->eq([TenantProfile::resolveId($cfg), qx_tools($ctx, $b, $cfg, $only)->getInvoices(7)['data'][0]['number'] ?? null], ['uganda', '000182'],
                 'X15 the tools\' configuration resolves to Uganda and reads the number');
    });
}];

/*
 * Section XB — 5.18.107's own boundary, against bf29cbd from Git (root docs/76 §I rule 6): tests/fixtures/r107_revert.php's
 * R107_DECLARED, R107_HELD and R107_SETTINGS judged as 5.18.106's U20–U24 judge R106's. TEST ONLY.
 */
$QF_SECTIONS['XB'] = ['title' => 'The 5.18.107 boundary, against bf29cbd from Git (root docs/76 §I rule 6)', 'run' => function (QfCtx $ctx) {
    require_once dirname(__DIR__) . '/fixtures/r106_revert.php';   // R106_MARK, and the 5.18.107 layer it loads
    [$B, $why] = r107_base($ctx->dir('r107-base'));
    $ctx->t($B !== null, 'XB00 control: Git supplies ' . R107_BASE . ' (5.18.106) — without it nothing below is measured: a failure, never a skip', (string)$why);
    if ($B === null) return;
    $base = r107_walk($B);
    // 5.18.108 (root docs/77 §QF.12): the judged root with 5.18.108 taken out against 771a3c1 (r108_less), so XB01–XB05 judge
    // 5.18.107 against bf29cbd exactly as before
    $T = r108_less($ctx->root, $ctx->dir('r108'));
    $tree = r107_walk($T);
    $ctx->t(count($base) > 1000 && isset($tree['cron/followup_send.php'], $base['cron/followup_send.php'], $base['webhook.php']),
            'XB00 control: both walks see the plugin (' . count($base) . ' and ' . count($tree) . ' files)');
    $changed = []; $added = []; $removed = [];
    foreach ($tree as $rel => $p) {
        if (!isset($base[$rel])) { $added[] = $rel; continue; }
        if (hash_file('sha256', $p) !== hash_file('sha256', $base[$rel])) $changed[] = $rel;
    }
    foreach ($base as $rel => $p) if (!isset($tree[$rel])) $removed[] = $rel;

    $ctx->run('XB01 exactly the declared files change or are added, none is removed; each new one is new, each changed one existed and changed', function () use ($ctx, $changed, $added, $removed, $base) {
        $moved = array_merge($changed, $added);
        $undeclared = array_values(array_filter($moved, function ($r) { return r107_declared_entry($r) === null; }));
        $kind = [];
        foreach ($moved as $r) {
            $e = r107_declared_entry($r);
            if ($e === null) continue;
            if (R107_DECLARED[$e][0] === 'new' && isset($base[$r])) $kind[] = $r . ' (declared new, but ' . R107_BASE . ' has it)';
            if (R107_DECLARED[$e][0] === 'changed' && !isset($base[$r])) $kind[] = $r . ' (declared changed, but ' . R107_BASE . ' has none)';
        }
        $still = [];
        foreach (R107_DECLARED as $p => $row) {
            if (!in_array($row[0], ['new', 'changed'], true) || trim((string)($row[1] ?? '')) === '') $kind[] = $p . ' (no kind or no reason)';
            if (substr($p, -1) !== '/' && !in_array($p, $moved, true)) $still[] = $p;
        }
        $ctx->eq([$undeclared, $removed, $kind, $still], [[], [], [], []],
                 'XB01 against ' . R107_BASE . ' the tree changes or adds exactly the ' . count(R107_DECLARED) . ' declared entries (undeclared, removed, wrong kind, declared but unchanged)');
    });

    $ctx->run('XB02 every hunk of every declared changed file carries the 5.18.107 marker, none 5.18.106\'s; manifest.json, when declared, changes its version line only', function () use ($ctx, $B, $changed, $T) {   // 5.18.108 (root docs/77 §QF.12): $T
        $bad = []; $n = 0;
        foreach ($changed as $rel) {
            $e = r107_declared_entry($rel);
            if ($rel === 'manifest.json' || $e === null || R107_DECLARED[$e][0] !== 'changed') continue;
            foreach (r107_hunks($B . '/' . $rel, $T . '/' . $rel) as [$os, $ol, $ns, $nl, $plus, , $marked]) {
                $n++;
                if (!$marked) $bad[] = $rel . ' +' . $ns . ',' . $nl . ' (no 5.18.107 marker in it or the 30 lines above)';
                if (preg_match(R106_MARK, implode("\n", $plus)) === 1) $bad[] = $rel . ' +' . $ns . ',' . $nl . ' (carries 5.18.106\'s marker)';
            }
        }
        $ctx->eq($bad, [], 'XB02 every hunk is 5.18.107\'s by its marker');
        $ctx->t($n >= 20, 'XB02 control: the hunks were read (' . $n . ')');
        if (isset(R107_DECLARED['manifest.json'])) {
            $mh = array_map(function ($h) { return [$h[4], $h[5]]; }, r107_hunks($B . '/manifest.json', $T . '/manifest.json'));
            $ctx->eq($mh, [[['    "version": "5.18.107",'], ['    "version": "5.18.106",']]], 'XB02 manifest.json: one hunk, its version line, 5.18.106 → 5.18.107');
        }
    });

    $ctx->run('XB03 what 5.18.107 holds is ' . R107_BASE . '\'s byte for byte', function () use ($ctx, $base, $tree) {
        $bad = []; $n = 0;
        foreach (R107_HELD as $h) {
            $rels = substr($h, -1) === '/'
                // a held directory holds every file under it that 5.18.107 does not declare (092 is declared new under migrations/)
                ? array_values(array_unique(array_filter(array_merge(array_keys($base), array_keys($tree)), function ($r) use ($h) { return strpos($r, $h) === 0 && r107_declared_entry($r) === null; })))
                : [$h];
            foreach ($rels as $r) {
                $n++;
                if (!isset($base[$r], $tree[$r]) || hash_file('sha256', $base[$r]) !== hash_file('sha256', $tree[$r])) $bad[] = $r;
            }
        }
        $ctx->eq($bad, [], 'XB03 every held file is ' . R107_BASE . '\'s');
        $ctx->t($n > 50, 'XB03 control: ' . $n . ' files compared (the migrations among them)');
    });

    $ctx->run('XB04 the layer takes exactly 5.18.107 out: r107_less() of this tree is ' . R107_BASE . '\'s, file for file, no unmarked hunk left', function () use ($ctx, $base, $T) {   // 5.18.108 (root docs/77 §QF.12): $T
        try { [$L, $left] = r107_less_build($ctx->root, $ctx->dir('r107')); } catch (\RuntimeException $e) { $ctx->t(false, 'XB04 the layer was built', $e->getMessage()); return; }
        $lw = r107_walk($L);
        $diff = [];
        foreach ($base as $r => $p) if (!isset($lw[$r]) || hash_file('sha256', $lw[$r]) !== hash_file('sha256', $p)) $diff[] = $r;
        foreach ($lw as $r => $p) if (!isset($base[$r])) $diff[] = $r . ' (not in ' . R107_BASE . ')';
        $ctx->eq([$diff, $left], [[], 0], 'XB04 the judged tree with 5.18.107 taken out is ' . R107_BASE . '\'s, and no unmarked 5.18.107 hunk was left');
        $ctx->t(count($lw) === count($base) && hash_file('sha256', $T . '/workers/AiReplyWorker.php') !== hash_file('sha256', $L . '/workers/AiReplyWorker.php'),
                'XB04 control: the layer changed something (the worker differs from the judged tree\'s) and kept every file (' . count($lw) . ')');
    });

    $ctx->run('XB05 5.18.107\'s added runtime lines: php -l, the PHP 7.4 rules (QFU_I_RULES), and no setting bf29cbd does not already read beyond R107_SETTINGS', function () use ($ctx, $B, $changed, $added, $base, $T) {   // 5.18.108 (root docs/77 §QF.12): $T
        require_once dirname(__DIR__) . '/quote_from_ucrm/I_boundary.php';   // QFU_I_RULES
        $keyRe = '/\$(?:config|cfg|fc|lc|qc|fresh|this->config|this->cfgForContacts)\[\s*\'([a-z0-9_]+)\'\s*\]/';
        $runtime = array_values(array_filter(array_merge($changed, $added), function ($r) { return substr($r, -4) === '.php' && strpos($r, 'tests/') !== 0; }));
        $lint = []; $bad = []; $lines = 0; $keys = [];
        foreach ($runtime as $rel) {
            $lo = []; exec(escapeshellarg(PHP_BINARY) . ' -l ' . escapeshellarg($T . '/' . $rel) . ' 2>&1', $lo, $lrc);
            if ($lrc !== 0) $lint[] = $rel;
            $cb = $ctx->tmp . '/xb05_base.php'; $cn = $ctx->tmp . '/xb05_new.php';
            file_put_contents($cb, isset($base[$rel]) ? qf_n_code((string)file_get_contents($B . '/' . $rel)) : '');
            file_put_contents($cn, qf_n_code((string)file_get_contents($T . '/' . $rel)));
            $d = []; exec('diff ' . escapeshellarg($cb) . ' ' . escapeshellarg($cn), $d);
            foreach ($d as $l) {
                if (strpos($l, '> ') !== 0) continue;
                $l = substr($l, 2); $lines++;
                foreach (QFU_I_RULES as $what => $re) {
                    if (preg_match($re, $l) && !($what === 'a named argument' && preg_match('/\?\s*[^:]*:/', $l))) { $bad[] = "{$rel}: {$what}: " . mb_substr(trim($l), 0, 120); break; }
                }
            }
            $rb = $ctx->tmp . '/xb05_rbase.php';
            file_put_contents($rb, isset($base[$rel]) ? (string)file_get_contents($B . '/' . $rel) : '');
            $rd = []; exec('diff ' . escapeshellarg($rb) . ' ' . escapeshellarg($T . '/' . $rel), $rd);
            foreach ($rd as $l) if (strpos($l, '> ') === 0 && preg_match_all($keyRe, $l, $km)) foreach ($km[1] as $k) $keys[$k] = $rel;
        }
        $known = [];
        foreach (r107_walk($B) as $rel => $abs) {
            if (substr($rel, -4) !== '.php' || strpos($rel, 'tests/') === 0) continue;
            if (preg_match_all($keyRe, (string)file_get_contents($abs), $km)) foreach ($km[1] as $k) $known[$k] = true;
        }
        $newKeys = array_values(array_filter(array_keys($keys), function ($k) use ($known) { return !isset($known[$k]) && !in_array($k, R107_SETTINGS, true); }));
        $ctx->eq([$lint, $bad, $newKeys], [[], [], []], 'XB05 php -l on the ' . count($runtime) . ' runtime files; no added code line breaks a PHP 7.4 rule; every setting an added line reads, bf29cbd already reads or R107_SETTINGS declares (' . implode(', ', array_keys($keys)) . ')');
        $ctx->t(count($runtime) >= 5 && $lines >= 40 && isset($known['followup_max_age_hours'], $known['followup_enabled']),
                'XB05 control: the ' . count($runtime) . ' runtime files and their added code lines were read (' . $lines . '), and bf29cbd\'s reads were found');
        $raw = "<?php\n\$a = str_contains(\$b, 'x'); \$c = \$config['followup_brand_new_key'];\n";
        $probe = qf_n_code($raw);
        $hit = array_keys(array_filter(QFU_I_RULES, function ($re) use ($probe) { return preg_match($re, $probe) === 1; }));
        $ctx->eq([$hit, preg_match_all($keyRe, $raw, $pm) ? $pm[1] : [], isset($known['followup_brand_new_key'])], [['str_contains('], ['followup_brand_new_key'], false],
                 'XB05 control on the control: a planted str_contains( and a new key are found, and the new key is not among bf29cbd\'s');
    });
}];
