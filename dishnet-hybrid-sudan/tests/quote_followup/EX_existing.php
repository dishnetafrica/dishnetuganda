<?php
declare(strict_types=1);
/**
 * Section EX of tests/test_quote_followup.php — 5.18.109's Part E, an existing customer gets one fixed reply, then staff
 * (root docs/81 §Y; §R.3 E-01…E-24; §Y.12). TEST ONLY.
 *
 * Driven through the real AI reply worker in this process (its model replaced by a brain that never leaves it), the real
 * store, the fake Evolution (qf_fake_evo) and a uCRM client that answers from memory and records every path it is asked.
 * Identity comes from the local search index (ClientSearchIndex), so the only uCRM reads are the full client record and the
 * services, and each case counts them.
 *
 * Every person and number is fictitious: the customers are 2567000120xx, the central alert number 256700000999.
 */

const EX_CENTRAL = '256700000999';

/** A Uganda book on the fake Evolution with Part E on, its settings also in the files. */
function ex_book(QfCtx $ctx, string $evo, string $tag, array $extra = []): array
{
    $b = $ctx->book($extra + ['evo_api_url' => $evo, 'evo_api_key' => 'fake-key-ex', 'existing_customer_enabled' => '1'] + QF_UG, $tag);
    qf_set_files($b, qx_wcfg($b));
    return $b;
}

/** The same on South Sudan. */
function ex_book_ss(QfCtx $ctx, string $evo, string $tag): array
{
    $b = $ctx->book(['tenant_profile' => 'south-sudan', 'timezone' => QF_TZ, 'evo_instance_support' => 'DishNet-UG', 'evo_instance_account' => 'DishNet-UG',
                     'evo_instance_sales' => 'Sales-UG', 'evo_api_url' => $evo, 'evo_api_key' => 'fake-key-ex', 'existing_customer_enabled' => '1'], $tag);
    qf_set_files($b, qx_wcfg($b));
    return $b;
}

/**
 * A uCRM client that answers from memory and records each path in $log. $services 'fail' answers null. 5.18.109 (root
 * docs/81 §Y.12, the owed cases): $onGet, when given, is called with each path first (a hook a case uses to act between
 * the route check and the send).
 */
function ex_crm($services, array $client, \ArrayObject $log, ?callable $onGet = null)
{
    return new class('http://127.0.0.1:9', 'ex-key', $services, $client, $log, $onGet) extends CrmApiClient {
        private $svc; private $cl; private $log; private $onGet;
        public function __construct(string $u, string $k, $svc, array $cl, \ArrayObject $log, ?callable $onGet) { parent::__construct($u, $k); $this->svc = $svc; $this->cl = $cl; $this->log = $log; $this->onGet = $onGet; }
        public function withTimeouts(int $connectSeconds, int $totalSeconds): self { $this->log->append('timeouts:' . $connectSeconds . ',' . $totalSeconds); return $this; }
        public function get(string $path): ?array
        {
            if ($this->onGet !== null) ($this->onGet)($path);
            $this->log->append($path);
            if (preg_match('#^clients/\d+/services#', $path)) return $this->svc === 'fail' ? null : $this->svc;
            if (preg_match('#^clients/(\d+)$#', $path, $m)) return $this->cl + ['id' => (int)$m[1], 'firstName' => 'Test', 'lastName' => 'Customer', 'clientType' => 1, 'isLead' => false];
            return [];
        }
    };
}

/**
 * One run of the real worker on book $b: identity from the index, uCRM from ex_crm. [run summary, its output, model calls,
 * the uCRM paths asked]. 5.18.109 (root docs/81 §Y.12, the owed cases): $opt 'class' (a worker subclass, e.g. WbWorker),
 * 'fail_on' (its failOn) and 'on_get' (called with each uCRM path and the worker).
 */
function ex_work(QfCtx $ctx, array $b, array $cfg, $services, array $client = [], $answer = 'The assistant answered (test).', array $opt = []): array
{
    qx_boot($ctx);
    require_once $ctx->tree() . '/lib/ExistingCustomer.php';
    $log = new \ArrayObject();
    putenv('DN_DATA_DIR=' . $b['data']);
    $out = '';
    try {
        $class = $opt['class'] ?? AiReplyWorker::class;
        $w = new $class($b['store'], $cfg, 30, 10);
        if (isset($opt['fail_on'])) $w->failOn = $opt['fail_on'];
        $brain = new class($cfg) extends DishNetAiBrain {
            public $answer = '';
            public $calls = 0;
            public function isConfigured(): bool { return true; }
            public function reply(array $context): array { $this->calls++; return is_array($this->answer) ? $this->answer : ['reply' => (string)$this->answer]; }
            public function getLastUsage(): array { return []; }
        };
        $brain->answer = $answer;
        $rb = new \ReflectionProperty(AiReplyWorker::class, 'brain'); $rb->setAccessible(true); $rb->setValue($w, $brain);
        $tools = new DishNetTools($b['store'], $cfg, $ctx->tree());
        $rc = new \ReflectionProperty(DishNetTools::class, 'crm'); $rc->setAccessible(true); $rc->setValue($tools, ex_crm($services, $client, $log, isset($opt['on_get']) ? function (string $p) use ($opt, $w): void { ($opt['on_get'])($p, $w); } : null));
        $rt = new \ReflectionProperty(AiReplyWorker::class, 'tools'); $rt->setAccessible(true); $rt->setValue($w, $tools);
        ob_start();
        try { $r = $w->run(); } finally { $out = (string)ob_get_clean(); }
    } finally {
        putenv('DN_DATA_DIR');
    }
    return [$r, $out, $brain->calls, $log->getArrayCopy()];
}

/**
 * 5.18.109 (root docs/81 §Y.12, the alert's routing): a salesperson's own line on the real channel registry, as section G's
 * G16 builds one — sales-950 on instance Own-EX, owned by staff 91 (Moses Test, 0700000312), handing over to $handover. The
 * book needs multi_number_channels_enabled. The worker then reads the registry and resolves the line's owner itself.
 */
const EX_LINE = 'sales-950';
const EX_LINE_OWNER = '256700000312';
function ex_line(QfCtx $ctx, array $b, string $handover): void
{
    require_once dirname(__DIR__) . '/fixtures/staff_jobs_sandbox.php';
    foreach (['ChannelRegistry', 'EvolutionApiService'] as $l) require_once $ctx->tree() . '/lib/' . $l . '.php';
    qf_staff($b['pdo'], 91, 'Moses Test', true, ['phone' => '0700000312']);
    $reg = new ChannelRegistry($b['pdo'], $b['store']);
    $map = EvolutionApiService::configInstanceMap($b['cfg']);
    sj_verify_department_numbers($reg, $map);
    $reg->create(['channel_id' => EX_LINE, 'evo_instance' => 'Own-EX', 'display_name' => 'Own (test)', 'role' => 'sales', 'owner_type' => 'staff',
                  'owner_staff_id' => 91, 'handover_to' => $handover, 'status' => 'active'], 'test', 'fixture', $map);
    $reg->verifyNumber(EX_LINE, '+256700588095', 'test', 'fixture');
}

/** The customer's message on the own line: qx_inbound names DishNet-UG for any channel but sales, so it is re-pointed. */
function ex_inbound_line(array $b, int $conv, string $phone, string $text, string $receivedAt): int
{
    $eid = qx_inbound($b, $conv, $phone, $text, $receivedAt, EX_LINE);
    $b['pdo']->prepare("UPDATE events SET payload = json_set(payload, '$.whatsapp_instance', 'Own-EX') WHERE id = ?")->execute([$eid]);
    return $eid;
}

/** The index rows for $phone: one client (7) by default, or several for an ambiguous number. */
function ex_client(QfCtx $ctx, array $b, string $phone, array $ids = [7]): void
{
    require_once $ctx->tree() . '/lib/ClientSearchIndex.php';
    $rows = [];
    foreach ($ids as $id) $rows[] = ClientSearchIndex::rowFor(['id' => $id, 'firstName' => 'Test', 'lastName' => 'Customer ' . $id, 'contacts' => [['phone' => $phone]]]);
    ClientSearchIndex::upsertMany($b['pdo'], $rows);
}

/** How many services reads, and short (3, 5) reads, the paths hold. */
function ex_reads(array $paths): array
{
    $svc = count(array_filter($paths, function ($p) { return (bool)preg_match('#^clients/\d+/services#', $p); }));
    $short = count(array_filter($paths, function ($p) { return $p === 'timeouts:3,5'; }));
    return [$svc, $short];
}

/** The conversation's state. */
function ex_state(array $b, int $conv): string
{
    return (string)$b['pdo']->query('SELECT state FROM wa_conversations WHERE id = ' . $conv)->fetchColumn();
}

/** Part E's stored rows on the conversation. */
function ex_rows(array $b, int $conv): array
{
    return qf_rows($b['pdo'], "SELECT role, agent_name, body, event_key, metadata, wa_message_id FROM wa_messages WHERE conversation_id = ? AND event_key = 'wa_existing_customer'", [$conv]);
}

/** The claim row of a conversation. */
function ex_claim(array $b, int $conv): ?array
{
    foreach ((array)$b['store']->load('existing_customer_locks.json') as $r) {
        if (is_array($r) && ($r['key'] ?? '') === 'conv:' . $conv) return $r;
    }
    return null;
}

/** Seed a claim row. */
function ex_seed_claim(array $b, int $conv, array $row): void
{
    $b['store']->withLock('existing_customer_locks.json', function (array $rows) use ($conv, $row) {
        $rows = array_values(array_filter($rows, function ($r) use ($conv) { return is_array($r) && ($r['key'] ?? '') !== 'conv:' . $conv; }));
        $rows[] = $row + ['key' => 'conv:' . $conv, 'alert' => true, 'tries' => 0];
        return ['records' => $rows, 'result' => true];
    });
}

/** The alert texts the fake Evolution sent to $number. */
function ex_alerts(string $evo, string $number): array
{
    return array_values(array_map(function ($c) { return (string)($c['text'] ?? ''); }, qx_calls($evo, 'text', $number)));
}

/** A message row with its metadata (qf_msg stores none). */
function ex_msg(\PDO $pdo, int $conv, array $m): void
{
    $m += ['direction' => 'out', 'role' => 'agent', 'body' => 'a message (test)', 'agent_name' => null, 'metadata' => null,
           'sent_at' => gmdate('Y-m-d H:i:s'), 'created_at' => gmdate('Y-m-d H:i:s')];
    $pdo->prepare('INSERT INTO wa_messages (conversation_id, direction, role, body, agent_name, metadata, sent_at, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?)')
        ->execute([$conv, $m['direction'], $m['role'], $m['body'], $m['agent_name'], $m['metadata'], $m['sent_at'], $m['created_at']]);
}

/** The event's status. */
function ex_event(array $b, int $eid): array
{
    return qf_rows($b['pdo'], 'SELECT status, attempts FROM events WHERE id = ?', [$eid])[0] ?? [];
}

/** wa.escalation events of the book. */
function ex_escalations(array $b): int
{
    return (int)$b['pdo']->query("SELECT COUNT(*) FROM events WHERE event_type = 'wa.escalation'")->fetchColumn();
}

$QF_SECTIONS['EX'] = ['title' => 'Part E: an existing customer gets one fixed reply, then staff (root docs/81 §Y)', 'run' => function (QfCtx $ctx) {
    qx_boot($ctx);
    require_once $ctx->tree() . '/lib/ExistingCustomer.php';
    $evo = qf_fake_evo();
    $LIVE  = [['id' => 101, 'status' => 1, 'servicePlanName' => 'Standard (test)']];
    $SUSP  = [['id' => 102, 'status' => 3, 'servicePlanName' => 'Standard (test)']];
    $ENDED = [['id' => 103, 'status' => 2, 'servicePlanName' => 'Standard (test)']];
    $text  = 'Hello, my dish is not connecting (test)';
    $old   = function (int $mins): string { return gmdate('Y-m-d H:i:s', time() - 60 * $mins); };

    $ctx->run('EX00 control: the switch off — the model is asked, no extra uCRM read, no Part E row, no claim', function () use ($ctx, $evo, $LIVE, $text, $old) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex00', ['existing_customer_enabled' => '0']); $phone = '256700012000';
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        $eid = qx_inbound($b, $conv, $phone, $text, $old(1));
        [, $out, $calls, $paths] = ex_work($ctx, $b, qx_wcfg($b, ['existing_customer_enabled' => '0']), $LIVE);
        $ctx->eq([$calls, ex_reads($paths), count(ex_rows($b, $conv)), ex_claim($b, $conv), (string)(ex_event($b, $eid)['status'] ?? '')],
                 [1, [1, 0], 0, null, 'done'], 'EX00 one model call, the sales services read only, nothing of Part E', $out);
        $ctx->t(count(qx_calls($evo, 'text', $phone)) === 1, 'EX00 control: the assistant\'s reply was sent');
    });

    $ctx->run('EX01 one live service (status 1) on the sales number: the fixed reply, stored once, the claim sent, the mark, the alert; no model call, no extra read, no hand-over', function () use ($ctx, $evo, $LIVE, $text, $old) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex01'); $phone = '256700012001';
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        $eid = qx_inbound($b, $conv, $phone, $text, $old(1));
        [, $out, $calls, $paths] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $sent = qx_calls($evo, 'text', $phone);
        $rows = ex_rows($b, $conv);
        $ctx->eq([$calls, ex_reads($paths), count($sent), (string)($sent[0]['text'] ?? ''), (string)(ex_event($b, $eid)['status'] ?? '')],
                 [0, [1, 0], 1, ExistingCustomer::DEFAULT_TEXT, 'done'], 'EX01 no model call, one services read, one message: the built-in text; the event done', $out);
        $ctx->eq([count($rows), $rows[0]['role'] ?? null, $rows[0]['agent_name'] ?? null, json_decode((string)($rows[0]['metadata'] ?? ''), true), ($rows[0]['wa_message_id'] ?? '') !== ''],
                 [1, 'assistant', 'DishNet AI', ['channel' => 'sales', 'source' => 'existing_customer'], true],
                 'EX01 one stored row: role assistant, DishNet AI, metadata exactly {channel, source} (no own_len, cq or cq_yes), the send\'s id');
        $cl = ex_claim($b, $conv);
        $ctx->eq([$cl['state'] ?? null, (int)($cl['client_id'] ?? 0), (int)($cl['event_id'] ?? 0), ex_state($b, $conv), ex_escalations($b)],
                 ['sent', 7, $eid, 'needs_human', 0], 'EX01 the claim sent, for client 7 and this event; needs_human from new; no wa.escalation');
        $al = ex_alerts($evo, EX_CENTRAL);
        $ctx->t(count($al) === 1 && strpos($al[0], 'an existing customer') !== false && strpos($al[0], 'They were sent the fixed reply') !== false,
                'EX01 one alert to the central number, the after-reply text', json_encode($al));
        $ctx->t(strpos($out, 'existing customer, 1 live service(s) — fixed reply sent') !== false && strpos($out, $phone) === false && strpos($out, 'Customer 7') === false,
                'EX01 one log line, with no number and no name', $out);
    });

    $ctx->run('EX02 status 3 (suspended) is live; status 2 (ended) alone is not — the assistant, with no extra read', function () use ($ctx, $evo, $SUSP, $ENDED, $text, $old) {
        foreach ([[$SUSP, 0, 1], [$ENDED, 1, 0]] as $i => [$svc, $wantCalls, $wantRows]) {
            qf_http('POST', $evo . '/__test/reset');
            $b = ex_book($ctx, $evo, 'ex02-' . $i); $phone = '25670001200' . (2 + $i);
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
            qx_inbound($b, $conv, $phone, $text, $old(1));
            [, $out, $calls, $paths] = ex_work($ctx, $b, qx_wcfg($b), $svc);
            $ctx->eq([$calls, count(ex_rows($b, $conv)), ex_reads($paths)], [$wantCalls, $wantRows, [1, 0]],
                     'EX02 status ' . (int)$svc[0]['status'] . ': ' . ($wantRows ? 'the fixed reply' : 'the assistant') . ', one services read', $out);
        }
    });

    $ctx->run('EX03 an empty context list: one short read (3 s, 5 s); a failed read: the assistant and one log line (E4)', function () use ($ctx, $evo, $text, $old) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex03'); $phone = '256700012004';
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        qx_inbound($b, $conv, $phone, $text, $old(1));
        [, $out, $calls, $paths] = ex_work($ctx, $b, qx_wcfg($b), []);
        $ctx->eq([$calls, count(ex_rows($b, $conv)), ex_reads($paths)], [1, 0, [2, 1]], 'EX03 an empty list: one more read, short; no live service; the assistant', $out);
        qf_http('POST', $evo . '/__test/reset');
        $b2 = ex_book($ctx, $evo, 'ex03b'); $phone2 = '256700012005';
        ex_client($ctx, $b2, $phone2);
        $conv2 = qf_conv($b2['pdo'], $phone2, 'sales', null, 'new');
        qx_inbound($b2, $conv2, $phone2, $text, $old(1));
        [, $out2, $calls2, $paths2] = ex_work($ctx, $b2, qx_wcfg($b2), 'fail');
        $ctx->eq([$calls2, count(ex_rows($b2, $conv2)), ex_reads($paths2), substr_count($out2, 'existing-customer check could not read services — the assistant answers')],
                 [1, 0, [2, 1], 1], 'EX03 a failed read: the assistant, one log line', $out2);
    });

    $ctx->run('EX04 South Sudan with the switch on: unchanged (the assistant, no Part E row)', function () use ($ctx, $evo, $LIVE, $text, $old) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book_ss($ctx, $evo, 'ex04'); $phone = '256700012006';
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        qx_inbound($b, $conv, $phone, $text, $old(1));
        [, $out, $calls, $paths] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $ctx->eq([$calls, count(ex_rows($b, $conv)), ex_claim($b, $conv), ex_reads($paths)[1]], [1, 0, null, 0], 'EX04 the model is asked; nothing of Part E', $out);
    });

    $ctx->run('EX05 scope: "sales" leaves the support number to the assistant; "all" gives it the fixed reply', function () use ($ctx, $evo, $LIVE, $text, $old) {
        foreach (['sales' => [1, 0], 'all' => [0, 1]] as $scope => [$wantCalls, $wantRows]) {
            qf_http('POST', $evo . '/__test/reset');
            $b = ex_book($ctx, $evo, 'ex05-' . $scope, ['existing_customer_scope' => $scope]); $phone = $scope === 'sales' ? '256700012007' : '256700012008';
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($b['pdo'], $phone, 'support', null, 'new');
            qx_inbound($b, $conv, $phone, $text, $old(1), 'support');
            [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b, ['existing_customer_scope' => $scope]), $LIVE);
            $ctx->eq([$calls, count(ex_rows($b, $conv))], [$wantCalls, $wantRows], 'EX05 scope ' . $scope . ' on the support number', $out);
        }
    });

    $ctx->run('EX06 an ambiguous number (two clients) and an unknown one: the assistant', function () use ($ctx, $evo, $LIVE, $text, $old) {
        foreach ([[7, 8], []] as $i => $ids) {
            qf_http('POST', $evo . '/__test/reset');
            $b = ex_book($ctx, $evo, 'ex06-' . $i); $phone = '25670001201' . $i;
            if ($ids !== []) ex_client($ctx, $b, $phone, $ids);
            $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
            qx_inbound($b, $conv, $phone, $text, $old(1));
            [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
            $ctx->eq([$calls, count(ex_rows($b, $conv)), ex_claim($b, $conv)], [1, 0, null], 'EX06 ' . ($ids ? 'ambiguous' : 'unknown') . ': the assistant', $out);
        }
    });

    $ctx->run('EX07 a second message inside the window: nothing sent, no model call, no typing, the mark; after the window: the fixed reply again', function () use ($ctx, $evo, $LIVE, $text, $old) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex07'); $phone = '256700012020';
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        qx_inbound($b, $conv, $phone, $text, $old(2));
        ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $b['pdo']->exec("UPDATE wa_conversations SET state = 'new' WHERE id = {$conv}");
        $pres0 = count((array)(qf_http('GET', $evo . '/__test/state')[1]['presence_calls'] ?? []));
        $eid2 = qx_inbound($b, $conv, $phone, 'Are you there? (test)', $old(1));
        [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $pres1 = count((array)(qf_http('GET', $evo . '/__test/state')[1]['presence_calls'] ?? []));
        $ctx->eq([$calls, count(qx_calls($evo, 'text', $phone)), count(ex_rows($b, $conv)), $pres1 - $pres0, ex_state($b, $conv), (string)(ex_event($b, $eid2)['status'] ?? '')],
                 [0, 1, 1, 0, 'needs_human', 'done'], 'EX07 inside: no model call, still one message, no typing, the mark again', $out);
        $ctx->t(strpos($out, 'existing customer, inside the window — no automatic reply') !== false, 'EX07 the in-window log line', $out);
        // the claim aged past existing_customer_reply_hours (12): the next message gets the fixed reply again
        $b['store']->withLock('existing_customer_locks.json', function (array $rows) {
            foreach ($rows as &$r) if (is_array($r)) $r['at'] = time() - 13 * 3600;
            unset($r);
            return ['records' => $rows, 'result' => true];
        });
        qx_inbound($b, $conv, $phone, 'Hello again (test)', $old(0));
        [, $out3, $calls3] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $ctx->eq([$calls3, count(qx_calls($evo, 'text', $phone)), count(ex_rows($b, $conv))], [0, 2, 2], 'EX07 after the window: the fixed reply again', $out3);
    });

    $ctx->run('EX08 form 3: a holding line, and the YES or payment reply (cq_yes), inside the window arm it — no fixed reply, the in-window alert, the mark (E-02)', function () use ($ctx, $evo, $LIVE, $text, $old) {
        foreach (['{"channel":"sales","handover":true}', '{"channel":"sales","own_len":0,"cq_yes":{"of":1,"kind":"yes","option":1}}'] as $i => $meta) {
            qf_http('POST', $evo . '/__test/reset');
            $b = ex_book($ctx, $evo, 'ex08-' . $i); $phone = '25670001203' . $i;
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
            ex_msg($b['pdo'], $conv, ['direction' => 'out', 'role' => 'assistant', 'body' => 'A colleague will reply shortly (test).', 'agent_name' => 'DishNet AI',
                                      'metadata' => $meta, 'created_at' => $old(30), 'sent_at' => $old(30)]);
            qx_inbound($b, $conv, $phone, $text, $old(1));
            [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
            $al = ex_alerts($evo, EX_CENTRAL);
            $ctx->eq([$calls, count(qx_calls($evo, 'text', $phone)), count(ex_rows($b, $conv)), ex_state($b, $conv), count($al), strpos($al[0] ?? '', 'No automatic reply was sent') !== false],
                     [0, 0, 0, 'needs_human', 1, true], 'EX08 ' . ($i ? 'a cq_yes row' : 'a holding line') . ': nothing to the customer, the in-window alert, the mark', $out);
        }
    });

    $ctx->run('EX09 a claim for another client (a reassigned number) is not armed: the fixed reply, and the new claim replaces it', function () use ($ctx, $evo, $LIVE, $text, $old) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex09'); $phone = '256700012040';
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        ex_seed_claim($b, $conv, ['client_id' => 99, 'event_id' => 999999, 'state' => 'sent', 'at' => time() - 600]);
        $eid = qx_inbound($b, $conv, $phone, $text, $old(1));
        [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $cl = ex_claim($b, $conv);
        $ctx->eq([$calls, count(ex_rows($b, $conv)), (int)($cl['client_id'] ?? 0), (int)($cl['event_id'] ?? 0)], [0, 1, 7, $eid], 'EX09 the fixed reply; the claim now client 7\'s', $out);
    });

    $ctx->run('EX10 the typing guard: an armed claim shows no "typing…"; with the switch off it does', function () use ($ctx, $evo, $LIVE, $text, $old) {
        foreach (['1' => 0, '0' => 1] as $sw => $want) {
            qf_http('POST', $evo . '/__test/reset');
            $b = ex_book($ctx, $evo, 'ex10-' . $sw, ['existing_customer_enabled' => $sw]); $phone = '25670001205' . $sw;
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
            ex_seed_claim($b, $conv, ['client_id' => 7, 'event_id' => 999998, 'state' => 'sent', 'at' => time() - 600]);
            qx_inbound($b, $conv, $phone, $text, $old(1));
            [, $out] = ex_work($ctx, $b, qx_wcfg($b, ['existing_customer_enabled' => $sw]), $LIVE);
            $ctx->eq(count((array)(qf_http('GET', $evo . '/__test/state')[1]['presence_calls'] ?? [])), $want, 'EX10 switch ' . $sw . ': ' . ($want ? '"typing…" shown' : 'no "typing…"'), $out);
        }
    });

    $ctx->run('EX11 may have been sent (HTTP 502): the claim doubtful, kept; nothing stored; the doubtful alert; the mark; then a second message: nothing sent, the doubtful alert again under its own key only after its cooldown', function () use ($ctx, $evo, $LIVE, $text, $old) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex11'); $phone = '256700012060';
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        $eid = qx_inbound($b, $conv, $phone, $text, $old(2));
        qf_http('GET', $evo . '/__test/fail_instance?name=Sales-UG&code=502');
        try { [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b), $LIVE); } finally { qf_http('GET', $evo . '/__test/fail_instance?clear=1'); }
        $cl = ex_claim($b, $conv);
        $ctx->eq([$calls, $cl['state'] ?? null, count(ex_rows($b, $conv)), ex_state($b, $conv), (string)(ex_event($b, $eid)['status'] ?? ''), ex_escalations($b)],
                 [0, 'doubtful', 0, 'needs_human', 'done', 0], 'EX11 doubtful, kept; nothing stored; the mark; the event done; no hand-over', $out);
        // the alert goes from the sales line too, so the outage took it as well: the claim records it as not certainly sent
        $failedAlerts = array_values(array_filter((array)(qf_http('GET', $evo . '/__test/state')[1]['failed_calls'] ?? []), function ($c) { return (string)($c['number'] ?? '') === EX_CENTRAL; }));
        $ctx->eq([count(ex_alerts($evo, EX_CENTRAL)), count($failedAlerts) >= 1, (bool)($cl['alert'] ?? true), (int)($cl['tries'] ?? -1)], [0, true, false, 0],
                 'EX11 the doubtful alert was attempted and failed with the line; the claim records it as not sent');
        // the line recovers; the customer writes again: nothing to them, the doubtful alert again under :try1, recorded sent
        $b['pdo']->exec("UPDATE wa_conversations SET state = 'new' WHERE id = {$conv}");
        qx_inbound($b, $conv, $phone, 'Hello? (test)', $old(1));
        [, $out2, $calls2] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $al = ex_alerts($evo, EX_CENTRAL);
        $cl2 = ex_claim($b, $conv);
        $ctx->eq([$calls2, count(qx_calls($evo, 'text', $phone)), count($al), strpos($al[0] ?? '', 'may not have reached them') !== false, (bool)($cl2['alert'] ?? false), (int)($cl2['tries'] ?? 0), ex_state($b, $conv)],
                 [0, 0, 1, true, true, 1, 'needs_human'], 'EX11 after the outage: nothing to the customer; the doubtful alert again (try 1), now sent; the mark', $out2);

    });

    $ctx->run('EX12 refused by policy, and an opt-out: the claim released, no hand-over, the could-not-be-sent alert, the mark', function () use ($ctx, $evo, $LIVE, $text, $old) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex12'); $phone = '256700012070';
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        require_once $ctx->tree() . '/lib/ContactOptOut.php';
        (new ContactOptOut($b['pdo']))->add($phone, ['scope' => ContactOptOut::SCOPE_ALL, 'source' => 'test']);
        qx_inbound($b, $conv, $phone, $text, $old(1));
        [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $al = ex_alerts($evo, EX_CENTRAL);
        $ctx->eq([$calls, ex_claim($b, $conv), count(ex_rows($b, $conv)), ex_state($b, $conv), ex_escalations($b), count($al), strpos($al[0] ?? '', 'could not be sent') !== false],
                 [0, null, 0, 'needs_human', 0, 1, true], 'EX12 opted out: released, no hand-over, the alert, the mark', $out);
    });

    $ctx->run('EX13 a certain failure (HTTP 500): the claim released and the event retried; the retry sends once; one reply in all', function () use ($ctx, $evo, $LIVE, $text, $old) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex13'); $phone = '256700012080';
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        $eid = qx_inbound($b, $conv, $phone, $text, $old(2));
        qf_http('GET', $evo . '/__test/fail_next?n=1');
        [, $out] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $ev = ex_event($b, $eid);
        $ctx->eq([ex_claim($b, $conv), count(ex_rows($b, $conv)), $ev['status'] ?? null], [null, 0, 'failed'], 'EX13 released; the event failed, to be retried', $out);
        $b['pdo']->exec("UPDATE events SET next_retry_at = datetime('now', '-1 minute') WHERE id = {$eid}");
        [, $out2, $calls2] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $ctx->eq([$calls2, count(qx_calls($evo, 'text', $phone)), count(ex_rows($b, $conv)), (string)(ex_event($b, $eid)['status'] ?? '')],
                 [0, 1, 1, 'done'], 'EX13 the retry: one fixed reply in all, the event done', $out2);
    });

    $ctx->run('EX14 a re-run of an event whose claim is sent goes to A1 before the human pause: no send, the mark; one still claimed becomes doubtful (the doubtful alert)', function () use ($ctx, $evo, $LIVE, $text, $old) {
        foreach (['sent' => 'They were sent the fixed reply', 'claimed' => 'may not have reached them'] as $state => $words) {
            qf_http('POST', $evo . '/__test/reset');
            $b = ex_book($ctx, $evo, 'ex14-' . $state); $phone = $state === 'sent' ? '256700012090' : '256700012091';
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'human_active');
            $eid = qx_inbound($b, $conv, $phone, $text, $old(1));
            ex_seed_claim($b, $conv, ['client_id' => 7, 'event_id' => $eid, 'state' => $state, 'at' => time() - 60, 'alert' => true]);
            // the unclaimed echo of the reply, stored as Team a moment ago: the pause would park the turn without the look-up
            qf_msg($b['pdo'], $conv, ['direction' => 'out', 'role' => 'agent', 'body' => ExistingCustomer::DEFAULT_TEXT, 'agent_name' => 'Team',
                                      'created_at' => $old(0), 'sent_at' => $old(0)]);
            [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
            $al = ex_alerts($evo, EX_CENTRAL);
            $ctx->eq([$calls, count(qx_calls($evo, 'text', $phone)), (string)(ex_event($b, $eid)['status'] ?? ''), ex_state($b, $conv), ex_escalations($b),
                      (ex_claim($b, $conv)['state'] ?? null)],
                     [0, 0, 'done', 'human_active', 0, $state === 'claimed' ? 'doubtful' : 'sent'],
                     'EX14 ' . $state . ': no send, done, human_active left as it is, no hand-over', $out);
            $ctx->t(count($al) === 1 && strpos($al[0], $words) !== false && strpos($al[0], 'The Inbox may show this chat as Active.') !== false,
                    'EX14 ' . $state . ': the alert, saying the Inbox may show the chat as Active', json_encode($al));
        }
    });

    $ctx->run('EX15 QF58: with both QF switches on and a live quotation, an existing customer\'s "YES 1" gets Part E\'s reply, never the YES reply, no yes/paid alert key, no cq_yes row; control: Part E off → the YES reply', function () use ($ctx, $evo, $LIVE, $old) {
        foreach (['1', '0'] as $sw) {
            qf_http('POST', $evo . '/__test/reset');
            $qf = ['connection_quote_enabled' => '1', 'quote_fees_enabled' => '1', 'connection_quote_full_enabled' => '1', 'existing_customer_enabled' => $sw];
            $b = ex_book($ctx, $evo, 'ex15-' . $sw, $qf); $phone = $sw === '1' ? '256700012100' : '256700012101';
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
            ex_msg($b['pdo'], $conv, ['direction' => 'out', 'role' => 'assistant', 'agent_name' => 'DishNet AI',
                'body' => "Option 1 — the Standard kit (test)\nReply YES 1 to go ahead.",
                'metadata' => json_encode(['channel' => 'sales', 'own_len' => 0, 'cq' => ['v' => 1, 'yes' => true,
                    'opts' => [['option' => 'standard', 'n' => 1, 'kit' => 'Standard (test)', 'plan' => 'Residential (test)']]]]),
                'created_at' => $old(20), 'sent_at' => $old(20)]);
            qx_inbound($b, $conv, $phone, 'YES 1', $old(1));
            [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b, $qf), $LIVE);
            $yes = (int)$b['pdo']->query("SELECT COUNT(*) FROM wa_messages WHERE conversation_id = {$conv} AND metadata LIKE '%cq_yes%'")->fetchColumn();
            if ($sw === '1') {
                $ctx->eq([$calls, count(ex_rows($b, $conv)), $yes, ex_escalations($b)], [0, 1, 0, 0], 'EX15 Part E on: Part E\'s reply; no cq_yes row; no wa.escalation', $out);
            } else {
                $ctx->eq([count(ex_rows($b, $conv)), $yes, $calls], [0, 1, 0], 'EX15 control, Part E off: Part QF\'s YES reply (a cq_yes row), no model call, nothing of Part E', $out);
            }
        }
    });

    $ctx->run('EX16 settings: the built-in text matches no escalation word; a stored text with one, or over 300 characters, falls back to it; the hours outside 1–168 read 12 and 3; an unreadable scope reads all', function () use ($ctx) {
        qx_boot($ctx); require_once $ctx->tree() . '/lib/ExistingCustomer.php';
        $ctx->eq([ExistingCustomer::escalates(ExistingCustomer::DEFAULT_TEXT), ExistingCustomer::replyText([]), ExistingCustomer::replyText(['existing_customer_reply_text' => 'We will refund you (test)']),
                  ExistingCustomer::replyText(['existing_customer_reply_text' => str_repeat('a', 301)]), ExistingCustomer::replyText(['existing_customer_reply_text' => 'Thanks, our team will reply (test)'])],
                 [false, [ExistingCustomer::DEFAULT_TEXT, false], [ExistingCustomer::DEFAULT_TEXT, true], [ExistingCustomer::DEFAULT_TEXT, true], ['Thanks, our team will reply (test)', false]],
                 'EX16 the built-in text, a refused stored text, a long one, and an accepted one');
        $ctx->eq([ExistingCustomer::hours(['existing_customer_reply_hours' => '0']), ExistingCustomer::hours(['existing_customer_reply_hours' => '169']), ExistingCustomer::hours(['existing_customer_reply_hours' => '24']),
                  ExistingCustomer::cooldownHours(['existing_customer_alert_cooldown_hours' => 'x']), ExistingCustomer::scope(['existing_customer_scope' => 'support']), ExistingCustomer::scope(['existing_customer_scope' => 'sales'])],
                 [12, 12, 24, 3, 'all', 'sales'], 'EX16 the hours and the scope readers');
        $ctx->eq([ExistingCustomer::LIVE_STATUSES, ExistingCustomer::inScope('sales', ['existing_customer_scope' => 'sales']), ExistingCustomer::inScope('account', ['existing_customer_scope' => 'sales']),
                  ExistingCustomer::inScope('account', []), ExistingCustomer::inScope('', [])],
                 [[1, 3], true, false, true, false], 'EX16 LIVE_STATUSES pinned at [1, 3]; the scope rule');
    });

    $ctx->run('EX17 set_config refuses a reply text with an escalation word, one over 300 characters, a scope other than the two, and hours outside 1–168; it saves an accepted text', function () use ($ctx) {
        $d = $ctx->dir('ex17');
        file_put_contents($d . '/kyc_config.json', json_encode(['tenant_profile' => 'uganda', 'currency_code' => 'UGX']));
        $run = function (string $k, string $v) use ($ctx, $d): array {
            $o = [];
            exec('DN_DATA_DIR=' . escapeshellarg($d) . ' ' . escapeshellarg(PHP_BINARY) . ' ' . escapeshellarg($ctx->tree() . '/tools/set_config.php')
                . ' --key ' . escapeshellarg($k) . ' --value ' . escapeshellarg($v) . ' 2>&1', $o, $rc);
            return [$rc, implode("\n", $o)];
        };
        $refused = [];
        foreach ([['existing_customer_reply_text', 'Thanks, I will report it to the regulator (test).'], ['existing_customer_reply_text', str_repeat('a', 301)],
                  ['existing_customer_scope', 'support'], ['existing_customer_reply_hours', '0'], ['existing_customer_alert_cooldown_hours', '200']] as [$k, $v]) {
            [$rc, $o] = $run($k, $v);
            $refused[] = $rc === 1 && stripos($o, 'nothing was saved') !== false;
        }
        [$rcOk] = $run('existing_customer_reply_text', 'Thanks, our team will reply (test)');
        [$rcH] = $run('existing_customer_reply_hours', '24');
        $saved = json_decode((string)@file_get_contents($d . '/kyc_config.json'), true);
        $ctx->eq([$refused, $rcOk, $rcH, $saved['existing_customer_reply_text'] ?? null, $saved['existing_customer_reply_hours'] ?? null],
                 [[true, true, true, true, true], 0, 0, 'Thanks, our team will reply (test)', '24'], 'EX17 five refusals, each saving nothing; an accepted text and hours saved');
    });
    // ── 5.18.109 (root docs/81 §Y.12): the cases owed at M2 — the alert's routing, burst, form 2, the sends, A5 ────────────
    /** This conversation's Part E alert keys, the conversation's own prefix written K. */
    $keysOf = function (array $b, int $conv): array {
        $out = [];
        foreach (qy_keys($b) as $k) if (preg_match('/^existing:conv:' . $conv . '(:.*)?$/', $k, $m)) $out[] = 'K' . ($m[1] ?? '');
        sort($out);
        return $out;
    };
    $presence = function () use ($evo): int { return count((array)(qf_http('GET', $evo . '/__test/state')[1]['presence_calls'] ?? [])); };
    $LINE = ['multi_number_channels_enabled' => '1'];

    $ctx->run('EX18 a salesperson\'s own line on the real registry: handover_to owner → the salesperson and the central copy; the copy off → the salesperson alone; department → central alone (root docs/81 §Y.7)', function () use ($ctx, $evo, $LIVE, $text, $old, $keysOf, $LINE) {
        $got = [];
        foreach (['owner, copy on' => ['owner', [], '256700012110'], 'owner, copy off' => ['owner', ['wa_handover_copy_central' => '0'], '256700012111'],
                  'department' => ['department', [], '256700012112']] as $what => [$ho, $extra, $phone]) {
            qf_http('POST', $evo . '/__test/reset');
            $b = ex_book($ctx, $evo, 'ex18-' . substr($phone, -2), $LINE + $extra);
            ex_line($ctx, $b, $ho);
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($b['pdo'], $phone, EX_LINE, null, 'new');
            ex_inbound_line($b, $conv, $phone, $text, $old(1));
            [, $out, $calls, $paths] = ex_work($ctx, $b, qx_wcfg($b, $LINE + $extra), $LIVE);
            $sent = qx_calls($evo, 'text', $phone);
            $own = kr_texts_to($evo, EX_LINE_OWNER);
            $got[$what] = [$calls, ex_reads($paths), count($sent), (string)($sent[0]['instance'] ?? ''), count($own), count(ex_alerts($evo, EX_CENTRAL)),
                           $keysOf($b, $conv), ex_escalations($b), $own !== [] && strpos($own[0], "wrote on Moses's line. They were sent the fixed reply.") !== false];
        }
        $ctx->eq($got, ['owner, copy on' => [0, [1, 0], 1, 'Own-EX', 1, 1, ['K', 'K:owner'], 0, true],
                        'owner, copy off' => [0, [1, 0], 1, 'Own-EX', 1, 0, ['K:owner'], 0, true],
                        'department' => [0, [1, 0], 1, 'Own-EX', 0, 1, ['K'], 0, false]],
                 'EX18 the fixed reply on the line written to; the salesperson on <key>:owner, the central copy on <key> unless switched off; a department line, central alone');
    });

    $ctx->run('EX19 Part K on with a live quotation: the fixed reply, no QuotedAlert, the quotation\'s owner alerted too, every copy naming its reference and no amount; Part K off: the ordinary rule', function () use ($ctx, $evo, $LIVE, $text, $old, $keysOf) {
        $got = [];
        foreach (['on' => '256700012113', 'off' => '256700012115'] as $k => $phone) {
            qf_http('POST', $evo . '/__test/reset');
            $set = ['quoted_no_prices_enabled' => $k === 'on' ? '1' : '0'];
            $b = ex_book($ctx, $evo, 'ex19-' . $k, $set);
            qf_staff($b['pdo'], 81, 'Grace Achieng', true, ['phone' => '0700000318']);
            $conv = kr_quoted($b, $phone, 'EX-Q19', 81);
            ex_client($ctx, $b, $phone);
            qx_inbound($b, $conv, $phone, $text, $old(1));
            [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
            $sent = qx_calls($evo, 'text', $phone);
            $grace = kr_texts_to($evo, KR_OWNER); $central = ex_alerts($evo, EX_CENTRAL);
            $ref = function (array $t): int { return count(array_filter($t, function ($x) { return strpos($x, ' Their live quotation: EX-Q19.') !== false; })); };
            $amount = count(array_filter(array_merge($grace, $central), function ($x) { return preg_match('/\d{1,3}(,\d{3})+/', $x) === 1; }));
            $got[$k] = [$calls, count($sent), (string)($sent[0]['text'] ?? '') === ExistingCustomer::DEFAULT_TEXT, count($grace), count($central), $ref($grace), $ref($central),
                        $amount, $keysOf($b, $conv), nx_lock($b, 'quoted:EX-Q19'), ex_escalations($b)];
        }
        $ctx->eq($got, ['on' => [0, 1, true, 1, 1, 1, 1, 0, ['K', 'K:quote'], 0, 0], 'off' => [0, 1, true, 0, 1, 0, 0, 0, ['K'], 0, 0]],
                 'EX19 Part K on: the owner on <key>:quote and central, both naming EX-Q19, no amount, no QuotedAlert; off: central alone, no reference');
    });

    $ctx->run('EX20 the quotation\'s owner is the line\'s own salesperson: one alert to them, naming the reference (root docs/81 §Y.7 E8, D2)', function () use ($ctx, $evo, $LIVE, $text, $old, $keysOf, $LINE) {
        qf_http('POST', $evo . '/__test/reset');
        $set = $LINE + ['quoted_no_prices_enabled' => '1']; $phone = '256700012114';
        $b = ex_book($ctx, $evo, 'ex20', $set);
        ex_line($ctx, $b, 'owner');
        $conv = kr_quoted($b, $phone, 'EX-Q20', 91, 'lead_owner', EX_LINE);
        ex_client($ctx, $b, $phone);
        ex_inbound_line($b, $conv, $phone, $text, $old(1));
        [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
        $own = kr_texts_to($evo, EX_LINE_OWNER);
        $ctx->eq([$calls, count(qx_calls($evo, 'text', $phone)), count($own), count(ex_alerts($evo, EX_CENTRAL)), $keysOf($b, $conv),
                  $own !== [] && strpos($own[0], ' Their live quotation: EX-Q20.') !== false],
                 [0, 1, 1, 1, ['K', 'K:owner'], true], 'EX20 the salesperson once (no second :quote copy), and their copy names the quotation', $out);
    });

    $ctx->run('EX20b the central number saved as 0700 000 999 and the quotation\'s owner\'s phone as +256 700 000 999, one handset: one alert, not two (compared as international digits, root docs/81 §Y.7, D3)', function () use ($ctx, $evo, $LIVE, $text, $old, $keysOf) {
        qf_http('POST', $evo . '/__test/reset');
        $set = ['quoted_no_prices_enabled' => '1', 'alert_whatsapp' => '0700 000 999']; $phone = '256700012117';
        $b = ex_book($ctx, $evo, 'ex20b', $set);
        qf_staff($b['pdo'], 81, 'Grace Achieng', true, ['phone' => '+256 700 000 999']);
        $conv = kr_quoted($b, $phone, 'EX-Q20B', 81);
        ex_client($ctx, $b, $phone);
        qx_inbound($b, $conv, $phone, $text, $old(1));
        [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
        $hand = kr_texts_to($evo, EX_CENTRAL);
        $ctx->eq([$calls, count(qx_calls($evo, 'text', $phone)), count($hand), $keysOf($b, $conv), $hand !== [] && strpos($hand[0], ' Their live quotation: EX-Q20B.') !== false],
                 [0, 1, 1, ['K'], true], 'EX20b the one handset alerted once, naming the quotation', $out);
    });

    $ctx->run('EX21 AlertService::existingCustomer: each text with its own key, the cooldown shared by after and window, the Active sentence, and the routing for an owner with and without a phone', function () use ($ctx, $evo) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex21');
        $sent = [];
        $fake = new class($sent) {
            private $s;
            public function __construct(array &$s) { $this->s = &$s; }
            public function sendText($ch, $to, $text, $class = null) { $this->s[] = [(string)preg_replace('/\D+/', '', (string)$to), (string)$text]; return ['ok' => true]; }
        };
        $base = ['alert_whatsapp' => EX_CENTRAL, 'tenant_profile' => 'uganda'];
        $moses = kr_line_owner(91, 'Moses', '+256700000312');
        $calls = [[77, 'after', null, false, '', '', 0, []], [77, 'window', null, false, '', '', 0, []], [77, 'doubt', null, false, '', '', 0, []],
                  [77, 'failed', null, false, '', '', 0, []], [77, 'doubt', null, false, '', '', 2, []], [78, 'window', null, false, '', '', 0, []],
                  [79, 'after', null, true, '', '', 0, []], [80, 'after', $moses, false, '', '', 0, []],
                  [81, 'after', $moses, false, '', '', 0, ['wa_handover_copy_central' => '0']], [82, 'after', kr_line_owner(92, 'Ruth', null), false, '', '', 0, []],
                  [83, 'after', null, false, '+256700000318', 'EX-Q21', 0, []]];
        $res = []; $texts = [];
        foreach ($calls as $i => [$conv, $kind, $owner, $active, $qt, $qr, $try, $extra]) {
            $before = count($sent);
            $r = (new AlertService($b['store'], $extra + $base, $fake))->existingCustomer($conv, '256700012116', 'Test Customer', 'the sales number', $kind, $owner, 180, $active, $qt, $qr, $try);
            $res[$i] = array_map(function ($x) { return $x['sent'] ? 'sent' : $x['reason']; }, $r);
            $texts[$i] = array_slice($sent, $before);
        }
        $ctx->eq($res, [['central' => 'sent'], ['central' => 'cooldown'], ['central' => 'sent'], ['central' => 'sent'], ['central' => 'sent'], ['central' => 'sent'],
                        ['central' => 'sent'], ['owner' => 'sent', 'central' => 'sent'], ['owner' => 'sent'], ['central' => 'sent'], ['central' => 'sent', 'quote' => 'sent']],
                 'EX21 the statuses: the in-window alert shares the after-reply alert\'s key and cooldown; every other kind its own');
        $ctx->eq((string)($texts[0][0][1] ?? ''), '👤 DishNet: Test Customer (+256700012116), an existing customer, wrote on the sales number. They were sent the fixed reply. Please answer them.',
                 'EX21 the after-reply text, exactly');
        $ctx->eq([strpos((string)($texts[2][0][1] ?? ''), 'The fixed reply may not have reached them.') !== false, strpos((string)($texts[3][0][1] ?? ''), 'The fixed reply could not be sent.') !== false,
                  strpos((string)($texts[5][0][1] ?? ''), 'wrote again on the sales number. No automatic reply was sent to this message.') !== false,
                  substr((string)($texts[6][0][1] ?? ''), -strlen(' The Inbox may show this chat as Active.')) === ' The Inbox may show this chat as Active.'],
                 [true, true, true, true], 'EX21 the doubtful, could-not-be-sent and in-window texts; the Active sentence');
        $keys = array_values(array_filter(qy_keys($b), function ($k) { return strpos($k, 'existing:conv:') === 0; }));
        $ctx->eq($keys, ['existing:conv:77', 'existing:conv:77:doubt', 'existing:conv:77:failed', 'existing:conv:77:doubt:try2', 'existing:conv:78', 'existing:conv:79',
                         'existing:conv:80:owner', 'existing:conv:80', 'existing:conv:81:owner', 'existing:conv:82', 'existing:conv:83', 'existing:conv:83:quote'],
                 'EX21 the keys, in order');
        $who = function (array $t): array { return array_map(function ($x) { return $x[0]; }, $t); };
        $ctx->eq([$who($texts[7]), $who($texts[8]), $who($texts[9]), $who($texts[10]), substr((string)($texts[10][1][1] ?? ''), -strlen(' Their live quotation: EX-Q21.')),
                  strpos((string)($texts[10][0][1] ?? ''), ' Their live quotation: EX-Q21.') !== false],
                 [['256700000312', EX_CENTRAL], ['256700000312'], [EX_CENTRAL], [EX_CENTRAL, '256700000318'], ' Their live quotation: EX-Q21.', true],
                 'EX21 routing: owner and central; the owner alone (copy off); central alone (an owner with no phone); central and the quotation\'s owner, both naming it');
    });

    $ctx->run('EX22 burst on, three messages: one fixed reply, claimed by the newest event, the two before it stepping aside; one services read, one typing call, one alert (root docs/81 §Y.5)', function () use ($ctx, $evo, $LIVE, $old, $presence) {
        qf_http('POST', $evo . '/__test/reset');
        $set = ['ai_burst_merge_enabled' => '1']; $phone = '256700012120';
        $b = ex_book($ctx, $evo, 'ex22', $set);
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        $e = [];
        foreach (['Hello (test)', 'My dish shows no signal (test)', 'Since this morning (test)'] as $i => $t) {
            $e[$i] = qx_inbound($b, $conv, $phone, $t, $old(3 - $i));
            $b['pdo']->prepare("UPDATE events SET created_at = datetime('now', ?) WHERE id = ?")->execute(['-' . (3 - $i) . ' seconds', $e[$i]]);
        }
        [, $out, $calls, $paths] = ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
        require_once $ctx->tree() . '/lib/BurstMerge.php';
        $err = function (int $id) use ($b): string { return (string)$b['pdo']->query('SELECT error FROM events WHERE id = ' . $id)->fetchColumn(); };
        $sent = qx_calls($evo, 'text', $phone); $cl = ex_claim($b, $conv);
        $ctx->eq([$calls, ex_reads($paths), count($sent), (string)($sent[0]['text'] ?? ''), count(ex_rows($b, $conv)), (int)($cl['event_id'] ?? 0), $cl['state'] ?? null,
                  array_map(function ($id) use ($b) { return (string)(ex_event($b, $id)['status'] ?? ''); }, $e)],
                 [0, [1, 0], 1, ExistingCustomer::DEFAULT_TEXT, 1, $e[2], 'sent', ['done', 'done', 'done']], 'EX22 one fixed reply, claimed by the newest event; all three done', $out);
        $ctx->eq([BurstMerge::marks($err($e[0])), BurstMerge::marks($err($e[1])), substr_count($out, 'inside the window — no automatic reply'),
                  strpos($out, "event #{$e[2]} answers 2 earlier message(s)") !== false, $presence(), count(ex_alerts($evo, EX_CENTRAL))],
                 [[$e[2]], [$e[2]], 0, true, 1, 1], 'EX22 the two earlier events marked as answered by the newest; no in-window turn; one typing call; one alert');
    });

    $ctx->run('EX23 burst off, three messages: one fixed reply (the first event), the next two inside the window: nothing sent, no typing, one alert (the in-window alert shares the key and its cooldown)', function () use ($ctx, $evo, $LIVE, $old, $presence) {
        qf_http('POST', $evo . '/__test/reset');
        $set = ['ai_burst_merge_enabled' => '0']; $phone = '256700012121';
        $b = ex_book($ctx, $evo, 'ex23', $set);
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        $e = [];
        foreach (['Hello (test)', 'My dish shows no signal (test)', 'Since this morning (test)'] as $i => $t) {
            $e[$i] = qx_inbound($b, $conv, $phone, $t, $old(3 - $i));
            $b['pdo']->prepare("UPDATE events SET created_at = datetime('now', ?) WHERE id = ?")->execute(['-' . (3 - $i) . ' seconds', $e[$i]]);
        }
        [, $out, $calls, $paths] = ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
        $sent = qx_calls($evo, 'text', $phone); $cl = ex_claim($b, $conv);
        $ctx->eq([$calls, count($sent), count(ex_rows($b, $conv)), (int)($cl['event_id'] ?? 0), array_map(function ($id) use ($b) { return (string)(ex_event($b, $id)['status'] ?? ''); }, $e),
                  substr_count($out, 'inside the window — no automatic reply'), $presence(), count(ex_alerts($evo, EX_CENTRAL))],
                 [0, 1, 1, $e[0], ['done', 'done', 'done'], 2, 1, 1], 'EX23 one reply in all, from the first event; two in-window turns; one typing call; one alert', $out);
    });

    $ctx->run('EX24 form 2 arms the window: a colleague\'s Inbox reply under their own name, and a handset reply stored as "Team" — no fixed reply, the in-window alert with the Active sentence', function () use ($ctx, $evo, $LIVE, $text, $old, $presence) {
        $got = [];
        foreach (['a staff-named Inbox reply' => ['Moses Test', 'wa_staff_reply', null, '256700012130'], 'a "Team" row' => ['Team', null, 'EX-HS-131', '256700012131']] as $what => [$agent, $key, $wid, $phone]) {
            qf_http('POST', $evo . '/__test/reset');
            $b = ex_book($ctx, $evo, 'ex24-' . substr($phone, -2));
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'human_active');
            $b['pdo']->prepare('UPDATE wa_conversations SET last_human_reply_at = ? WHERE id = ?')->execute([$old(30), $conv]);
            qf_msg($b['pdo'], $conv, ['agent_name' => $agent, 'event_key' => $key, 'wa_message_id' => $wid, 'body' => 'Checking your dish now (test).', 'sent_at' => $old(30), 'created_at' => $old(30)]);
            $eid = qx_inbound($b, $conv, $phone, $text, $old(1));
            [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
            $al = ex_alerts($evo, EX_CENTRAL);
            $got[$what] = [$calls, count(qx_calls($evo, 'text', $phone)), count(ex_rows($b, $conv)), ex_claim($b, $conv), ex_state($b, $conv), count($al), $presence(),
                           (string)(ex_event($b, $eid)['status'] ?? ''), $al !== [] && strpos($al[0], 'No automatic reply was sent to this message.') !== false
                           && strpos($al[0], ' The Inbox may show this chat as Active.') !== false, strpos($out, 'inside the window — no automatic reply') !== false];
        }
        $ctx->eq($got, ['a staff-named Inbox reply' => [0, 0, 0, null, 'human_active', 1, 1, 'done', true, true], 'a "Team" row' => [0, 0, 0, null, 'human_active', 1, 1, 'done', true, true]],
                 'EX24 armed by form 2 each time: nothing sent, no claim, human_active kept, the in-window alert, typing shown (the guard reads form 1 only)');
    });

    $ctx->run('EX25 form 2 does not arm: a "DishNet Plugin" row (an invoice), and a colleague\'s Inbox image sent 90 minutes before the window began (its time written in Kampala, root docs/81 §Y.5); the control: the same image inside the window arms it', function () use ($ctx, $evo, $LIVE, $text, $old) {
        $kla = function (int $t): string { return (new \DateTime('@' . $t))->setTimezone(new \DateTimeZone(QF_TZ))->format('Y-m-d H:i:s'); };
        $got = [];
        foreach (['an invoice row' => ['inv', '256700012132', 0], 'an image before the window' => ['img', '256700012133', time() - 13 * 3600 - 1800],
                  'control: an image inside the window' => ['img', '256700012134', time() - 10 * 3600 - 1800]] as $what => [$kind, $phone, $t]) {
            qf_http('POST', $evo . '/__test/reset');
            $b = ex_book($ctx, $evo, 'ex25-' . substr($phone, -2));
            ex_client($ctx, $b, $phone);
            if ($kind === 'inv') {
                $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
                qf_msg($b['pdo'], $conv, ['agent_name' => 'DishNet Plugin', 'event_key' => 'ops_invoice_created', 'wa_message_id' => 'EX-INV-132', 'body' => 'Your invoice (test).',
                                          'sent_at' => $old(30), 'created_at' => $old(30)]);
            } else {
                $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'human_active');
                $b['pdo']->prepare('UPDATE wa_conversations SET last_human_reply_at = ? WHERE id = ?')->execute([gmdate('Y-m-d H:i:s', $t), $conv]);
                qf_msg($b['pdo'], $conv, ['agent_name' => 'Moses Test', 'event_key' => 'wa_image_send', 'body' => '[Image]', 'sent_at' => $kla($t), 'created_at' => gmdate('Y-m-d H:i:s', $t)]);
            }
            qx_inbound($b, $conv, $phone, $text, $old(1));
            [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
            $al = ex_alerts($evo, EX_CENTRAL); $cl = ex_claim($b, $conv);
            $got[$what] = [$calls, count(qx_calls($evo, 'text', $phone)), count(ex_rows($b, $conv)), $cl['state'] ?? null, ex_state($b, $conv), count($al),
                           $al !== [] && strpos($al[0], 'They were sent the fixed reply.') !== false];
        }
        $ctx->eq($got, ['an invoice row' => [0, 1, 1, 'sent', 'needs_human', 1, true], 'an image before the window' => [0, 1, 1, 'sent', 'human_active', 1, true],
                        'control: an image inside the window' => [0, 0, 0, null, 'human_active', 1, false]],
                 'EX25 an automated row and an image older than the window do not arm it (the fixed reply goes; human_active kept); the control arms it');
    });

    $ctx->run('EX26 registry_unreadable at the send (the registry re-read fails after the route check): the claim released, the mark, a retry; the retry sends once; one reply in all (root docs/81 §Y.3 A4)', function () use ($ctx, $evo, $LIVE, $text, $old, $presence, $keysOf, $LINE) {
        qf_http('POST', $evo . '/__test/reset');
        $phone = '256700012140';
        $b = ex_book($ctx, $evo, 'ex26', $LINE);
        ex_line($ctx, $b, 'department');
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, EX_LINE, null, 'new');
        $eid = ex_inbound_line($b, $conv, $phone, $text, $old(1));
        $swapped = false;
        $on = function (string $path, AiReplyWorker $w) use (&$swapped): void {
            if ($swapped || !preg_match('#^clients/\d+/services#', $path)) return;
            $swapped = true;
            $re = new \ReflectionProperty(AiReplyWorker::class, 'evo'); $re->setAccessible(true);
            $rp = new \ReflectionProperty(AutomationPolicy::class, 'pdo'); $rp->setAccessible(true);
            $mem = new \PDO('sqlite::memory:'); $mem->setAttribute(\PDO::ATTR_ERRMODE, \PDO::ERRMODE_EXCEPTION);
            $rp->setValue($re->getValue($w)->automationPolicy(), $mem);
        };
        [, $out, $calls] = ex_work($ctx, $b, qx_wcfg($b, $LINE), $LIVE, [], 'The assistant answered (test).', ['on_get' => $on]);
        $ev = ex_event($b, $eid);
        $ctx->eq([$swapped, $calls, $presence(), count(qx_calls($evo, 'text', $phone)), ex_claim($b, $conv), count(ex_rows($b, $conv)), count(ex_alerts($evo, EX_CENTRAL)),
                  ex_escalations($b), (string)($ev['status'] ?? ''), (int)($ev['attempts'] ?? 0), ex_state($b, $conv), substr_count($out, 'the registry could not be read')],
                 [true, 0, 1, 0, null, 0, 0, 0, 'failed', 1, 'needs_human', 1], 'EX26 attempt 1: refused at the send, nothing sent, the claim released, marked, retried', $out);
        $b['pdo']->prepare("UPDATE events SET next_retry_at = datetime('now', '-1 minute') WHERE id = ?")->execute([$eid]);
        [, $out2] = ex_work($ctx, $b, qx_wcfg($b, $LINE), $LIVE);
        $sent = qx_calls($evo, 'text', $phone); $cl = ex_claim($b, $conv);
        $ctx->eq([count($sent), (string)($sent[0]['instance'] ?? ''), count(ex_rows($b, $conv)), $cl['state'] ?? null, (int)($cl['event_id'] ?? 0),
                  (string)(ex_event($b, $eid)['status'] ?? ''), count(ex_alerts($evo, EX_CENTRAL)), ex_escalations($b), $keysOf($b, $conv)],
                 [1, 'Own-EX', 1, 'sent', $eid, 'done', 1, 0, ['K']], 'EX26 the retry: the fixed reply once, on the line written to; one alert; no hand-over', $out2);
    });

    $ctx->run('EX27 every attempt failing (a certain failure each time): marked at once; at the last, no hand-over, no holding line, the could-not-be-sent alert, the mark (root docs/81 §Y.3 A5)', function () use ($ctx, $evo, $LIVE, $text, $old, $keysOf) {
        qf_http('POST', $evo . '/__test/reset');
        $phone = '256700012150';
        $b = ex_book($ctx, $evo, 'ex27');
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        $eid = qx_inbound($b, $conv, $phone, $text, $old(1));
        qf_http('GET', $evo . '/__test/fail_next?n=1');
        [, $out] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $ev = ex_event($b, $eid);
        $ctx->eq([(string)($ev['status'] ?? ''), (int)($ev['attempts'] ?? 0), ex_claim($b, $conv), count(qx_calls($evo, 'text', $phone)), count(ex_alerts($evo, EX_CENTRAL)), ex_state($b, $conv)],
                 ['failed', 1, null, 0, 0, 'needs_human'], 'EX27 attempt 1: released, retried, no alert yet, marked (every row of A4 marks)', $out);
        $b['pdo']->exec("UPDATE wa_conversations SET state = 'new' WHERE id = {$conv}");   // so that the mark below is A5's own
        $b['pdo']->prepare("UPDATE events SET attempts = max_attempts - 1, status = 'failed', next_retry_at = datetime('now', '-1 minute') WHERE id = ?")->execute([$eid]);
        qf_http('GET', $evo . '/__test/fail_next?n=1');
        [, $out2] = ex_work($ctx, $b, qx_wcfg($b), $LIVE);
        $ev = ex_event($b, $eid); $al = ex_alerts($evo, EX_CENTRAL);
        $ctx->eq([(string)($ev['status'] ?? ''), (int)($ev['attempts'] ?? 0), count(qx_calls($evo, 'text', $phone)), ex_escalations($b), ex_state($b, $conv), ex_claim($b, $conv),
                  count($al), $al !== [] && strpos($al[0], 'The fixed reply could not be sent. Please answer them.') !== false, $keysOf($b, $conv),
                  in_array('escalate:conv:' . $conv, qy_keys($b), true), substr_count($out2, 'could not be sent on any attempt; staff told, no hand-over'), strpos($out2, $phone) === false],
                 ['dead', 5, 0, 0, 'needs_human', null, 1, true, ['K:failed'], false, 1, true],
                 'EX27 the last attempt: dead; nothing to the customer (no holding line); no hand-over; the could-not-be-sent alert; the mark; no number in the log', $out2);
    });

    $ctx->run('EX27b A5 itself, on a chat nothing has marked: a dead Part E turn with no claim (ExistingCustomerSendFailed) — no hand-over, the mark, the could-not-be-sent alert; the control: a plain error on another chat is handed over as today', function () use ($ctx, $evo) {
        qf_http('POST', $evo . '/__test/reset');
        $b = ex_book($ctx, $evo, 'ex27b'); $p = $b['pdo'];
        $ph = '256700012152'; $ctl = '256700012153';
        $c = qf_conv($p, $ph, 'sales', null, 'new'); $k = qf_conv($p, $ctl, 'sales', null, 'new');
        $w = qx_worker_only($ctx, $b, qx_wcfg($b));
        $ev = function (int $conv, string $phone): array {
            return ['id' => 1, 'event_type' => 'ai.reply', 'entity_id' => $conv, 'attempts' => 4,
                    '_payload' => ['channel' => 'sales', 'customer_phone' => $phone, 'whatsapp_instance' => 'Sales-UG', 'message' => 'x (test)']];
        };
        [, $o1] = qx_call($w, 'onDead', [$ev($c, $ph), new ExistingCustomerSendFailed('existing-customer reply not sent: HTTP 500 (test)')]);
        $al = ex_alerts($evo, EX_CENTRAL);
        $ctx->eq([ex_state($b, $c), ex_escalations($b), count(qx_calls($evo, 'text', $ph)), count($al), $al !== [] && strpos($al[0], 'The fixed reply could not be sent.') !== false, strpos($o1, $ph) === false],
                 ['needs_human', 0, 0, 1, true, true], 'EX27b A5: marked by A5 itself, no hand-over, nothing to the customer, the could-not-be-sent alert, no number logged', $o1);
        [, $o2] = qx_call($w, 'onDead', [$ev($k, $ctl), new \RuntimeException('a model timeout (test)')]);
        $ctx->eq([ex_state($b, $k), ex_escalations($b)], ['needs_human', 1], 'EX27b control: a plain error on a chat with no claim is today\'s hand-over (wa.escalation)', $o2);
    });

    $ctx->run('EX28 the last attempt fails on something else (the burst re-read) with this event\'s claim present: no hand-over — the claim made doubtful and its unsent alert sent under :try1 (root docs/81 §Y.3 A5)', function () use ($ctx, $evo, $LIVE, $text, $old, $keysOf) {
        qf_http('POST', $evo . '/__test/reset');
        qx_boot($ctx);
        require_once $ctx->tree() . '/lib/BurstMerge.php';
        require_once __DIR__ . '/wb_worker.php';
        $phone = '256700012151';
        $b = ex_book($ctx, $evo, 'ex28');
        ex_client($ctx, $b, $phone);
        $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
        $eid = qx_inbound($b, $conv, $phone, $text, $old(1));
        ex_seed_claim($b, $conv, ['client_id' => 7, 'event_id' => $eid, 'state' => 'claimed', 'at' => time() - 60, 'alert' => false, 'tries' => 0]);
        $b['pdo']->prepare("UPDATE events SET attempts = max_attempts - 1, status = 'failed', next_retry_at = datetime('now', '-1 minute') WHERE id = ?")->execute([$eid]);
        [, $out, , $paths] = ex_work($ctx, $b, qx_wcfg($b), $LIVE, [], 'The assistant answered (test).', ['class' => 'WbWorker', 'fail_on' => 'reread']);
        $cl = ex_claim($b, $conv); $al = ex_alerts($evo, EX_CENTRAL);
        $ctx->eq([(string)(ex_event($b, $eid)['status'] ?? ''), ex_reads($paths), count(qx_calls($evo, 'text', $phone)), ex_escalations($b), ex_state($b, $conv),
                  $cl['state'] ?? null, $cl['alert'] ?? null, (int)($cl['tries'] ?? 0), count($al), $al !== [] && strpos($al[0], 'may not have reached them') !== false, $keysOf($b, $conv)],
                 ['dead', [0, 0], 0, 0, 'needs_human', 'doubtful', true, 1, 1, true, ['K:doubt:try1']],
                 'EX28 dead with no uCRM read; nothing to the customer; no hand-over; the claim doubtful; the doubtful alert under :try1; marked', $out);
    });

    // ── 5.18.109 (root docs/81 §Y.12): the watchdog, and E3 (§Y.8) — what every other sender reads after Part E ────────────
    $ctx->run('EX40 the watchdog: a message inside the window, which nothing answers, is listed by findUnanswered after the patience time and paged by the cron; the control: Part E off, the assistant answers it', function () use ($ctx, $evo, $LIVE, $text, $old) {
        $got = [];
        foreach (['Part E' => ['1', '256700012160'], 'control: Part E off' => ['0', '256700012161']] as $what => [$on, $phone]) {
            qf_http('POST', $evo . '/__test/reset');
            $set = ['existing_customer_enabled' => $on];
            $b = ex_book($ctx, $evo, 'ex40-' . $on, $set); $p = $b['pdo'];
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($p, $phone, 'sales', null, 'new');
            $stamp = function (string $t) use ($p, $conv): void { $p->prepare("UPDATE wa_conversations SET last_customer_at = MAX(COALESCE(last_customer_at, ''), ?) WHERE id = ?")->execute([$t, $conv]); };
            $t1 = $old(40); qx_inbound($b, $conv, $phone, $text, $t1); $stamp($t1);
            ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
            $t2 = $old(30);   // the first answer, aged, so that a same-second tie never reads as answered
            $p->prepare("UPDATE wa_messages SET sent_at = ?, created_at = ? WHERE conversation_id = ? AND direction = 'out'")->execute([$t2, $t2, $conv]);
            $p->prepare('UPDATE wa_conversations SET last_agent_at = ? WHERE id = ?')->execute([$t2, $conv]);
            $b['store']->withLock('existing_customer_locks.json', function (array $rows) { foreach ($rows as &$r) if (is_array($r)) $r['at'] = time() - 1800; unset($r); return ['records' => $rows, 'result' => true]; });
            $t3 = $old(12); qx_inbound($b, $conv, $phone, 'Are you there? (test)', $t3); $stamp($t3);
            [, , $calls] = ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
            $rows = qf_rows($p, "SELECT id, channel, phone, display_name, last_customer_at, last_agent_at FROM wa_conversations WHERE status = 'active' AND id = ?", [$conv]);
            $ids = function (array $l) use ($conv): array { return array_map(function ($r) use ($conv) { return (int)$r['id'] === $conv ? 'C' : (int)$r['id']; }, array_values($l)); };
            $now = time();
            [$rc, $cron] = qf_cron($ctx, $b, 'cron/wa_watchdog.php', [], qx_wcfg($b, $set + ['alert_hours_from' => 0, 'alert_hours_to' => 24, 'alert_patience_minutes' => 10]));
            $pages = array_values(array_filter(ex_alerts($evo, EX_CENTRAL), function ($x) { return strpos($x, 'has been waiting') !== false && strpos($x, 'with no reply') !== false; }));
            $seen = array_values(array_filter((array)$b['store']->load('wa_watchdog_state.json'), function ($r) use ($conv) { return is_array($r) && (int)($r['conversation_id'] ?? 0) === $conv; }));
            $got[$what] = [$calls, count(qx_calls($evo, 'text', $phone)), $ids(AlertService::findUnanswered($rows, [], $now, 10)), $ids(AlertService::findUnanswered($rows, [], $now, 15)),
                           $ids(AlertService::findUnanswered($rows, [$conv => $t3], $now, 10)), $rc, preg_match('/wa_watchdog: alerted for conv ' . $conv . ' \(1[23] min\)/', $cron), count($pages),
                           ($seen[0]['alerted_for'] ?? null) === $t3, strpos($cron, $phone) === false];
        }
        $ctx->eq($got, ['Part E' => [0, 1, ['C'], [], [], 0, 1, 1, true, true], 'control: Part E off' => [1, 2, [], [], [], 0, 0, 0, false, true]],
                 'EX40 Part E: listed after 10 minutes, not inside 15, not once alerted; the cron pages it once, no number in its log. The control: answered, nobody waiting');
    });

    $ctx->run('EX41 E3: after Part E\'s fixed reply every other sender reads what it reads after an assistant reply (follow-up scan, auto-send, gate; offers; the quotation chase; opt-out; the assistant-off list; the voice pause); a real hand-over is seen by them (root docs/81 §Y.8)', function () use ($ctx, $evo, $LIVE, $text, $old) {
        foreach (['FollowUpPolicy', 'OfferAudience', 'HumanTakeover', 'QuoteTracker', 'ContactOptOut', 'NoAiList', 'UtcClock', 'FeeProducts', 'EmailReplyPolicy'] as $l) require_once $ctx->tree() . '/lib/' . $l . '.php';
        $mk = function (string $tag, string $phone, string $partE, bool $handed) use ($ctx, $evo, $LIVE, $text, $old): array {
            qf_http('POST', $evo . '/__test/reset');
            $set = ['existing_customer_enabled' => $partE, 'followup_enabled' => '1'];
            $b = ex_book($ctx, $evo, $tag, $set); $p = $b['pdo'];
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($p, $phone, 'sales', null, 'new');
            $tIn = $old(30 * 60);
            qx_inbound($b, $conv, $phone, $text, $tIn);
            $p->prepare('UPDATE wa_conversations SET last_customer_at = ? WHERE id = ?')->execute([$tIn, $conv]);
            [, , $calls] = ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
            if ($handed) qf_escalation($p, $conv, gmdate('Y-m-d H:i:s'));
            return [$b, $conv, $phone, $tIn, $calls, $set];
        };
        $verdicts = function (array $b, int $conv, string $phone, string $tIn, array $set): array {
            $p = $b['pdo']; $cfg = qx_wcfg($b, $set + ['followup_auto_send' => '1']);
            $row = qf_rows($p, 'SELECT * FROM wa_conversations WHERE id = ?', [$conv])[0] ?? [];
            $msgs = (new ConversationService($b['data'], $p))->getMessages($conv, 60);
            $thread = FollowUpPolicy::threadText($msgs, false, $cfg, true);
            $sentAfter = gmdate('Y-m-d H:i:s', (int)strtotime($tIn . ' UTC') + 60);
            return [
                'followable' => FollowUpPolicy::isFollowable($row, gmdate('Y-m-d H:i:s'), 336.0, true)['ok'] ?? null,
                'auto_send'  => FollowUpPolicy::mayAutoSend(['verdict' => 'SEND', 'message' => 'Hello again (test)'], FollowUpPolicy::contentLevel($row), $cfg, $row)['auto'] ?? null,
                'scan_escalates' => (bool)(EmailReplyPolicy::scanForEscalation($thread)['escalate'] ?? true),
                'offers'     => OfferAudience::excludedBy(OfferAudience::lists($p, $cfg, $b['data'], [], [], $phone, null, time()), $phone),
                'person'     => HumanTakeover::phoneSince($p, $phone, UtcClock::stamp(time() - 259200), UtcClock::stamp(time())),
                'chase'      => QuoteTracker::customerStop($p, $cfg, $b['data'], ['phone' => $phone, 'sent_at' => $sentAfter, 'sent_conv_id' => $conv], time()),
                'opt_out'    => (bool)((new ContactOptOut($p))->blocks($phone, 'sales', ContactOptOut::CLASS_TRANSACTIONAL)['blocked'] ?? true),
                'no_ai'      => (new NoAiList($p, $cfg, $b['data']))->listedId($phone),
            ];
        };
        [$A, $ca, $pa, $ta, $callsA, $sa] = $mk('ex41a', '256700012170', '1', false);
        [$B, $cb, $pb, $tb, $callsB, $sb] = $mk('ex41b', '256700012171', '0', false);
        [$D, $cd, $pd, $td, , $sd] = $mk('ex41d', '256700012172', '0', true);
        $va = $verdicts($A, $ca, $pa, $ta, $sa); $vb = $verdicts($B, $cb, $pb, $tb, $sb); $vd = $verdicts($D, $cd, $pd, $td, $sd);
        $ctx->eq([$callsA, count(ex_rows($A, $ca)), $callsB, count(ex_rows($B, $cb))], [0, 1, 1, 0], 'EX41 set-up: A got the fixed reply, B the assistant\'s');
        $ctx->eq($va, $vb, 'EX41 every sender\'s verdict after Part E equals its verdict after an assistant reply');
        $ctx->eq([$va['followable'], $va['scan_escalates'], $va['offers'], $va['person'], $va['opt_out'], $va['no_ai']], [true, false, '', null, false, null],
                 'EX41 … which are: followable, no escalation word, no offer exclusion, nobody handling, no opt-out, not on the assistant-off list');
        $ctx->eq([$vd['offers'] !== '', $vd['person'] !== null, $vd['chase'] !== $vb['chase']], [true, true, true], 'EX41 the control on the control: a real hand-over is seen by offers, the person check and the chase');
        $ctx->eq([ex_state($A, $ca), ex_state($B, $cb), ex_escalations($A), ex_escalations($B)], ['needs_human', 'new', 0, 0], 'EX41 the stated differences only: the mark (state), no hand-over in either');
    });

    $ctx->run('EX42 E3, the spacing delay: Part E\'s alert is a ledger row (kind other, not proactive, gap 60 s, sent); a row of that shape spaces the next send on that handset — a delay, not a stop; the control: no row, no delay', function () use ($ctx, $evo, $LIVE, $text, $old) {
        require_once $ctx->tree() . '/lib/WaSendBudget.php';
        // the ledger is append-only (migration 089: a claim's time is fixed, and no row under 400 days old is deleted), so the
        // row Part E's alert really writes is read here, and a row of exactly that shape is planted at a fixed Monday 10:00
        // Kampala in a fresh book, where the spacing is probed with the ledger's own clock
        $shape = [];
        foreach (['1' => '256700012180', '0' => '256700012181'] as $on => $phone) {
            qf_http('POST', $evo . '/__test/reset');
            $set = ['existing_customer_enabled' => $on];
            $b = ex_book($ctx, $evo, 'ex42-' . $on, $set);
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($b['pdo'], $phone, 'sales', null, 'new');
            qx_inbound($b, $conv, $phone, $text, $old(1));
            ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
            $shape[$on] = array_map(function ($r) { return [$r['handset'], $r['kind'], (int)$r['proactive'], (int)$r['gap_s'], $r['outcome']]; },
                                    qf_rows($b['pdo'], "SELECT handset, kind, proactive, gap_s, outcome FROM wa_auto_sends WHERE kind = 'other'"));
        }
        $ctx->eq($shape, ['1' => [['i:sales-ug', 'other', 0, 60, 'sent']], '0' => []], 'EX42 Part E\'s alert writes one ledger row: the sales handset, kind other, not proactive, gap 60 s, sent; without Part E, none');
        $T = qf_t('2026-11-02 10:00:00');
        $probe = function (string $tag, bool $plant, array $tries) use ($ctx, $evo, $T): array {
            $b = ex_book($ctx, $evo, $tag);
            if ($plant) $b['pdo']->prepare("INSERT INTO wa_auto_sends (handset, kind, ref, mode, proactive, local_day, gap_s, claimed_at, outcome) VALUES ('i:sales-ug', 'other', 'existing:conv:1', 'record', 0, '2026-11-02', 60, ?, 'sent')")
                                 ->execute([UtcClock::stamp($T)]);
            $out = [];
            foreach ($tries as [$at, $kind, $ref]) {
                $r = WaSendBudget::forInstall(qx_wcfg($b), $b['data'], $b['store'], null, function () use ($T, $at) { return $T + $at; })->claim('Sales-UG', $kind, $ref);
                $out[] = [!empty($r['ok']), (string)($r['defer'] ?? ''), isset($r['retry_at']) ? (int)$r['retry_at'] - $T : null];
            }
            return $out;
        };
        $ctx->eq([$probe('ex42p', true, [[10, 'voice_ack', 'ack:EX42-1'], [30, 'staff_list', 'ex42-1'], [60, 'staff_list', 'ex42-2']]),
                  $probe('ex42c', false, [[30, 'staff_list', 'ex42-3']])],
                 [[[false, 'spacing', 20], [false, 'spacing', 60], [true, '', null]], [[true, '', null]]],
                 'EX42 the row spaces a voice acknowledgement (until +20 s) and a staff list (until +60 s), then the list goes; with no such row it goes at once');
    });

    $ctx->run('EX43 E3, a doubtful reply whose echo arrives unclaimed (stored as "Team"): every sender then reads a colleague handling it, exactly as after a colleague\'s own handset reply — and no hand-over (root docs/81 §Y.8)', function () use ($ctx, $evo, $LIVE, $text, $old) {
        foreach (['FollowUpPolicy', 'OfferAudience', 'HumanTakeover', 'QuoteTracker'] as $l) require_once $ctx->tree() . '/lib/' . $l . '.php';
        $got = []; $claims = [];
        foreach (['a doubtful fixed reply, its echo' => ['1', '256700012190', ExistingCustomer::DEFAULT_TEXT, 'EX43-ECHO'],
                  'a colleague\'s handset reply' => ['0', '256700012191', 'I will check your dish today (test)', 'EX43-COLLEAGUE'],
                  'control: the assistant\'s reply alone' => ['0', '256700012192', '', '']] as $what => [$on, $phone, $echo, $wid]) {
            qf_http('POST', $evo . '/__test/reset');
            $set = ['existing_customer_enabled' => $on];
            $b = ex_book($ctx, $evo, 'ex43-' . substr($phone, -2), $set); $p = $b['pdo'];
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($p, $phone, 'sales', null, 'new');
            $tIn = $old(30 * 60);
            qx_inbound($b, $conv, $phone, $text, $tIn);
            $p->prepare('UPDATE wa_conversations SET last_customer_at = ? WHERE id = ?')->execute([$tIn, $conv]);
            if ($on === '1') qf_http('GET', $evo . '/__test/fail_instance?name=Sales-UG&code=502');
            try { ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE); }
            finally { if ($on === '1') qf_http('GET', $evo . '/__test/fail_instance?clear=1'); }
            if ($echo !== '') {   // as the webhook stores a reply it did not send
                $cs = new ConversationService($b['data'], $p);
                $id = $cs->storeMessage($conv, ['direction' => 'out', 'role' => 'agent', 'body' => $echo, 'agent_name' => 'Team', 'wa_message_id' => $wid,
                                                'metadata' => json_encode(['channel' => 'sales', 'source' => 'handset', 'canned' => false])]);
                if ($id !== null) $cs->markHumanHandling($conv);
            }
            $cfg = qx_wcfg($b, $set);
            $row = qf_rows($p, 'SELECT * FROM wa_conversations WHERE id = ?', [$conv])[0] ?? [];
            $stop = QuoteTracker::customerStop($p, $cfg, $b['data'], ['phone' => $phone, 'sent_at' => gmdate('Y-m-d H:i:s', (int)strtotime($tIn . ' UTC') + 60), 'sent_conv_id' => $conv], time());
            $got[$what] = [(string)(FollowUpPolicy::isFollowable($row, gmdate('Y-m-d H:i:s'), 336.0, true)['reason'] ?? '?'),
                           OfferAudience::excludedBy(OfferAudience::lists($p, $cfg, $b['data'], [], [], $phone, null, time()), $phone),
                           is_array($stop) ? (string)($stop[0] ?? '') : null, qx_call(qx_worker_only($ctx, $b, $cfg), 'humanPauseRemaining', [$conv])[0] > 0,
                           HumanTakeover::since($p, $phone, [$conv], $tIn), ex_escalations($b), ex_state($b, $conv)];
            if ($on === '1') $claims = [ex_claim($b, $conv)['state'] ?? null, count(ex_rows($b, $conv))];
        }
        $ctx->eq($got['a doubtful fixed reply, its echo'], $got['a colleague\'s handset reply'], 'EX43 the doubtful reply\'s unclaimed echo reads as a colleague\'s reply, sender by sender');
        $ctx->eq([$got['a doubtful fixed reply, its echo'][5], $got['a doubtful fixed reply, its echo'][6], $got['a doubtful fixed reply, its echo'][4], $claims],
                 [0, 'human_active', 'team_message', ['doubtful', 0]], 'EX43 … with no hand-over: the state human_active (the echo), team_message, the claim doubtful, nothing stored by Part E');
        $ctx->t($got['control: the assistant\'s reply alone'] !== $got['a colleague\'s handset reply'], 'EX43 the control differs (the vector can see a colleague)', json_encode($got));
    });

    $ctx->run('EX44 E3, a reassigned number after Part E\'s mark: the new holder is answered by the assistant; the mark outlives the identity and holds an enquiry follow-up\'s auto-send, as today\'s hand-over mark does (root docs/81 §Y.8)', function () use ($ctx, $evo, $LIVE, $text, $old) {
        require_once $ctx->tree() . '/lib/FollowUpPolicy.php';
        $got = [];
        foreach (['Part E' => ['1', '256700012200', false], 'control: Part E off' => ['0', '256700012201', false], 'control: a hand-over' => ['0', '256700012202', true]] as $what => [$on, $phone, $handed]) {
            qf_http('POST', $evo . '/__test/reset');
            $set = ['existing_customer_enabled' => $on];
            $b = ex_book($ctx, $evo, 'ex44-' . substr($phone, -2), $set); $p = $b['pdo'];
            ex_client($ctx, $b, $phone);
            $conv = qf_conv($p, $phone, 'sales', null, 'new');
            qx_inbound($b, $conv, $phone, $text, $old(5));
            ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
            if ($handed) qf_escalation($p, $conv, gmdate('Y-m-d H:i:s'));
            $p->exec('DELETE FROM client_search_index');   // the number's new holder is no client of ours
            qx_inbound($b, $conv, $phone, 'Hello again (test)', $old(1));
            [, , $calls, $paths] = ex_work($ctx, $b, qx_wcfg($b, $set), $LIVE);
            $row = qf_rows($p, 'SELECT * FROM wa_conversations WHERE id = ?', [$conv])[0] ?? [];
            $level = FollowUpPolicy::contentLevel($row);
            $got[$what] = [$calls, ex_reads($paths)[0], $row['crm_client_id'] ?? null, $row['state'] ?? null, $level,
                           FollowUpPolicy::mayAutoSend(['verdict' => 'SEND', 'message' => 'Hello again (test)'], $level, ['followup_auto_send' => '1'], $row)['auto'] ?? null];
        }
        $ctx->eq($got, ['Part E' => [1, 0, null, 'needs_human', 'enquiry', false], 'control: Part E off' => [1, 0, null, 'new', 'enquiry', true],
                        'control: a hand-over' => [1, 0, null, 'needs_human', 'enquiry', false]],
                 'EX44 the new holder: the assistant answers, no services read, the client link cleared; Part E\'s mark holds the auto-send as a hand-over\'s does');
    });

}];
