<?php
declare(strict_types=1);
/**
 * Section X of tests/test_quote_followup.php — 5.18.107's Part X, the numbers the assistant never answers (root docs/76
 * §X; the cases of §L "X"). TEST ONLY.
 *
 * Uganda only; South Sudan is shown unchanged. Driven through the real code from the copy: the converter and the store
 * (lib/NoAiList.php, migration 092), the AI reply worker in this process (its model replaced by a brain that never leaves
 * it, as section FX does), MediaWorker::handover(), the senders in child processes (qf_cron: the enquiry scan and sender,
 * the quote chase's pass, the watchdog), OfferAudience and WinBack in this process, and — through the real plugin under
 * php -S (SjSandbox) — the webhook, the Inbox toggle and the AI setup screen.
 *
 * Every person and number is fictitious: the customers are 2567000109xx, the central alert number 256700000999, the
 * salesperson 0700000301.
 */

const NX_CENTRAL = '256700000999';
const NX_SELLER  = '256700000301';

/** A Uganda book on the fake Evolution, its settings also in the files (the media worker and the crons read those). */
function nx_book(QfCtx $ctx, string $evo, string $tag, array $extra = []): array
{
    $b = $ctx->book($extra + ['evo_api_url' => $evo, 'evo_api_key' => 'fake-key-nx', 'followup_enabled' => '1'] + QF_UG, $tag);
    qf_set_files($b, qx_wcfg($b));
    return $b;
}

/** The same on South Sudan. */
function nx_book_ss(QfCtx $ctx, string $evo, string $tag): array
{
    $b = $ctx->book(['tenant_profile' => 'south-sudan', 'timezone' => QF_TZ, 'evo_instance_support' => 'DishNet-UG', 'evo_instance_account' => 'DishNet-UG',
                     'evo_instance_sales' => 'Sales-UG', 'evo_api_url' => $evo, 'evo_api_key' => 'fake-key-nx', 'followup_enabled' => '1'], $tag);
    qf_set_files($b, qx_wcfg($b));
    return $b;
}

/** The book's list. */
function nx_list(array $b): NoAiList
{
    return new NoAiList($b['pdo'], $b['cfg'], $b['data']);
}

/** Put $raw on the list; its row id. A failure to add is a failure of the fixture, never a skip. */
function nx_add(array $b, string $raw, string $reason = ''): int
{
    $r = nx_list($b)->add($raw, $reason, 'Test Admin');
    if (empty($r['ok'])) throw new \RuntimeException('the list fixture was not written: ' . (string)($r['error'] ?? ''));
    return (int)$r['id'];
}

/** Make the list unreadable, as a 092 that failed to apply would leave it: no table (dropping it runs no trigger). */
function nx_break(array $b): void
{
    $b['pdo']->exec('DROP TABLE wa_no_ai');
}

/** Events of a type for a conversation. */
function nx_events(array $b, string $type, ?int $conv = null): array
{
    return $conv === null ? qf_rows($b['pdo'], 'SELECT id, status, attempts, payload FROM events WHERE event_type = ?', [$type])
                          : qf_rows($b['pdo'], 'SELECT id, status, attempts, payload FROM events WHERE event_type = ? AND entity_id = ?', [$type, $conv]);
}

/** A follow-up's closed_at, null when open; 'missing' when there is no such follow-up (never ?? on a null column). */
function nx_closed(\PDO $p, int $fid)
{
    $r = (new FollowUpService($p))->get($fid);
    return is_array($r) && array_key_exists('closed_at', $r) ? $r['closed_at'] : 'missing';
}

/** The conversation's state. */
function nx_state(array $b, int $conv): ?string
{
    return qf_rows($b['pdo'], 'SELECT state FROM wa_conversations WHERE id = ?', [$conv])[0]['state'] ?? null;
}

/** The alert lock's time for a key (AlertService's alert_locks.json), 0 when none. */
function nx_lock(array $b, string $key): int
{
    foreach ((array)($b['store']->load('alert_locks.json') ?? []) as $r) if (($r['key'] ?? '') === $key) return (int)($r['ts'] ?? 0);
    return 0;
}

/** Age every alert lock by $seconds, as the passing of time would. */
function nx_age_locks(array $b, int $seconds): void
{
    $b['store']->withLock('alert_locks.json', function (array $rows) use ($seconds) {
        foreach ($rows as &$r) if ((int)($r['ts'] ?? 0) > 0) $r['ts'] = (int)$r['ts'] - $seconds;
        unset($r);
        return $rows;
    });
}

/** Does $out name $phone, whole or by its last nine digits? */
function nx_names(string $out, string $phone): bool
{
    return strpos($out, $phone) !== false || strpos($out, substr($phone, -9)) !== false;
}

$QF_SECTIONS['X'] = ['title' => 'Part X: the numbers the assistant never answers (5.18.107, root docs/76 §X)', 'run' => function (QfCtx $ctx) {
    qx_boot($ctx);
    $tree = $ctx->tree();
    foreach (['NoAiList', 'NoAiAlert', 'NoAiGuard', 'PhoneNumber', 'LineOwner', 'LeadMatcher', 'StaffDirectory', 'OfferSwitch', 'OfferAudience', 'WinBack',
              'MediaPolicy', 'InboundMedia'] as $l) {
        require_once $tree . '/lib/' . $l . '.php';
    }
    require_once $tree . '/workers/MediaWorker.php';
    $evo = qf_fake_evo();
    $ctx->t($evo !== '', 'NA00 control: the fake Evolution answers');
    if ($evo === '') return;
    $UG = TenantProfile::load('uganda');

    // ---------------------------------------------------------------- the converter and the store (X-6)
    $ctx->run('NA01 the converter: every way a Uganda number is typed gives the webhook\'s form; the trunk 0 after the country code is dropped; a wrong length is refused; another country is kept', function () use ($ctx, $UG) {
        $c = function (string $raw) use ($UG) { return NoAiList::convert($raw, $UG)['phone']; };
        $ctx->eq([$c('0700 010 901'), $c('+256 700 010 901'), $c('00256700010901'), $c('256700010901'), $c('700010901')],
                 array_fill(0, 5, '256700010901'), 'NA01 a leading 0, +, 00, the plain international form and the bare national number: one form');
        $ctx->eq([$c('+256 0700 010 901'), $c('002560700010901'), $c('2560700010901')], array_fill(0, 3, '256700010901'),
                 'NA01 the trunk 0 after the country code, in the +, 00 and plain forms, is stored without it');
        $ctx->eq([$c('+256 70001090'), $c('+256 7000109011'), $c('+256 00700010901')], [null, null, null],
                 'NA01 a Uganda number of the wrong length, or with a 0 left after the trunk, is refused');
        $ctx->eq([$c('+44 20 7946 0958'), $c('+211 912 345 678')], ['442079460958', '211912345678'], 'NA01 another country\'s number is kept as typed');
        $ctx->eq([$c(''), $c('abc'), $c('12345')], [null, null, null], 'NA01 nothing, letters and a short number are refused');
        $r = NoAiList::convert('+256 7000109011', $UG);
        $ctx->t(is_string($r['error']) && strpos($r['error'], '256') !== false && strpos($r['error'], '7000109011') === false,
                'NA01 the refusal says why, and does not echo the number back', (string)$r['error']);
    });

    $ctx->run('NA02 the store: added once in the converted form, shown back; a refused entry is not stored; lifted, never deleted; the history stays', function () use ($ctx, $evo) {
        $b = nx_book($ctx, $evo, 'na02'); $p = $b['pdo']; $L = nx_list($b);
        $a = $L->add('0700 010 902', 'asked for no automatic replies (test)', 'Test Admin');
        $ctx->eq([$a['ok'], $a['phone'], $a['already']], [true, '256700010902', false], 'NA02 added, in the webhook\'s form');
        $again = $L->add('+256 0700 010 902', '', 'Test Admin');
        $ctx->eq([$again['ok'], $again['id'], $again['already']], [true, $a['id'], true], 'NA02 the same number typed another way is the same row, not a second one');
        $bad = [$L->add('abc', '', 'Test Admin')['ok'], $L->add('+256 7000109', '', 'Test Admin')['ok'], $L->add('0700010903', str_repeat('x', 201), 'Test Admin')['ok']];
        $ctx->eq([$bad, (int)$p->query('SELECT COUNT(*) FROM wa_no_ai')->fetchColumn()], [[false, false, false], 1],
                 'NA02 letters, a wrong length and a 201-character reason are refused, and nothing is stored for them');
        $ctx->eq([$L->listedId('256700010902'), $L->listedId('+256 700-010-902'), $L->listedId('256700010999')], [$a['id'], $a['id'], null],
                 'NA02 the lookup by the webhook\'s digits finds it; another number is not on the list');
        $ctx->eq([$L->lift($a['id'], 'Test Admin'), $L->lift($a['id'], 'Test Admin'), $L->listedId('256700010902')], [true, false, null],
                 'NA02 lifted once; a second lift does nothing; the number is no longer listed');
        $re = $L->add('256700010902', '', 'Test Admin');
        $rows = qf_rows($p, 'SELECT id, active, lifted_by FROM wa_no_ai ORDER BY id');
        $ctx->eq([count($rows), (int)$rows[0]['active'], $rows[0]['lifted_by'], (int)$rows[1]['active'], $re['id'] !== $a['id']], [2, 0, 'Test Admin', 1, true],
                 'NA02 added again: a new row; the lifted one stays in the history');
        $refused = [];
        foreach (["DELETE FROM wa_no_ai WHERE id = {$a['id']}", "UPDATE wa_no_ai SET phone = '256700010988' WHERE id = {$re['id']}",
                  "UPDATE wa_no_ai SET active = 1, lifted_by = NULL, lifted_at = NULL WHERE id = {$a['id']}",
                  "INSERT INTO wa_no_ai (phone, added_by) VALUES ('256700010902', 'Test Admin')"] as $sql) {
            try { $p->exec($sql); $refused[] = false; } catch (\PDOException $e) { $refused[] = true; }
        }
        $ctx->eq($refused, [true, true, true, true], 'NA02 the table refuses a delete, a changed number, an un-lift and a second active row for one number');
    });

    $ctx->run('NA03 migration 092 verifies itself: its _schema_checks row reads 5 of 5, and the runner recorded it', function () use ($ctx, $evo) {
        $b = nx_book($ctx, $evo, 'na03'); $p = $b['pdo'];
        $ctx->eq([qf_rows($p, "SELECT migration, expected, found FROM _schema_checks WHERE migration = '092_wa_no_ai.sql'"),
                  (int)$p->query("SELECT COUNT(*) FROM _migrations WHERE filename = '092_wa_no_ai.sql'")->fetchColumn()],
                 [[['migration' => '092_wa_no_ai.sql', 'expected' => 5, 'found' => 5]], 1], 'NA03 the self-check and the runner\'s record');
    });

    // ---------------------------------------------------------------- the worker (§X.3, §X.4, §X.5)
    $ctx->run('NA04 a listed number writes in: no model call, no reply, no hand-over; the event is settled done; one alert to the central number; no number in the log', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na04'); $phone = '256700010904';
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        $id = nx_add($b, '0700 010 904');
        $eid = qx_inbound($b, $conv, $phone, 'How much is the kit? (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'never sent (test)');
        $ev = qf_rows($b['pdo'], 'SELECT status, attempts FROM events WHERE id = ?', [$eid])[0] ?? [];
        $ctx->eq([$calls, $ev['status'] ?? null, count(qx_calls($evo, 'text', $phone)), nx_state($b, $conv), count(nx_events($b, 'wa.escalation'))],
                 [0, 'done', 0, 'bot_active', 0], 'NA04 no model call, the event done, nothing to the customer, no needs_human, no wa.escalation', $out);
        $alerts = qx_calls($evo, 'text', NX_CENTRAL);
        $ctx->eq([count($alerts), strpos((string)($alerts[0]['text'] ?? ''), 'assistant is off for this number') !== false, nx_lock($b, 'no_ai:' . $id) > 0],
                 [1, true, true], 'NA04 one alert to the central number (no line owner, no lead), under no_ai:<row id>', $out);
        $ctx->eq([substr_count($out, "(list row #{$id})"), nx_names($out, $phone)], [1, false], 'NA04 one log line naming the row, never the number', $out);
    });

    $ctx->run('NA05 control: an unlisted number is answered as before', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na05'); $phone = '256700010905';
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        nx_add($b, '0700 010 999');
        qx_inbound($b, $conv, $phone, 'Is the kit in stock? (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'Yes, it is in stock (test reply).');
        $ctx->eq([$calls, array_column(qx_calls($evo, 'text', $phone), 'text'), count(qx_calls($evo, 'text', NX_CENTRAL))],
                 [1, ['Yes, it is in stock (test reply).'], 0], 'NA05 the model asked, the reply sent, no alert', $out);
    });

    $ctx->run('NA06 the recipient and the cooldown: the lead\'s salesperson is told, not the central number; two messages in one burst give one alert; one after the cooldown gives one more', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na06'); $phone = '256700010906';
        $seller = $b['store']->appendWithId('retailers.json', ['name' => 'Test Seller', 'phone' => '0700000301', 'role' => 'sales', 'is_active' => true]);
        $b['store']->save('leads.json', [['id' => 61, 'phone' => '0700010906', 'name' => 'Test Lead', 'status' => 'new', 'assigned_to' => (int)$seller['id']]]);
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        $id = nx_add($b, '256700010906');
        qx_inbound($b, $conv, $phone, 'Hello (test)', gmdate('Y-m-d H:i:s', time() - 9));
        qx_inbound($b, $conv, $phone, 'Are you there? (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'never sent (test)');
        $ctx->eq([$calls, count(qx_calls($evo, 'text', NX_SELLER)), count(qx_calls($evo, 'text', NX_CENTRAL)), count(qx_calls($evo, 'text', $phone))],
                 [0, 1, 0, 0], 'NA06 the lead\'s salesperson got one alert for the burst; the central number none; the customer nothing', $out);
        qx_inbound($b, $conv, $phone, 'Hello again (test)', gmdate('Y-m-d H:i:s', time() - 2));
        [, $out2] = qx_work($ctx, $b, qx_wcfg($b), 'never sent (test)');
        $ctx->eq(count(qx_calls($evo, 'text', NX_SELLER)), 1, 'NA06 a message inside the cooldown gives none', $out2);
        nx_age_locks($b, 3 * 3600 + 60);
        qx_inbound($b, $conv, $phone, 'Still waiting (test)', gmdate('Y-m-d H:i:s', time() - 1));
        [, $out3] = qx_work($ctx, $b, qx_wcfg($b), 'never sent (test)');
        $ctx->eq(count(qx_calls($evo, 'text', NX_SELLER)), 2, 'NA06 one after the cooldown (3 hours by default) gives one more', $out3);
        nx_age_locks($b, 3600 + 60);
        qx_inbound($b, $conv, $phone, 'One hour on (test)', gmdate('Y-m-d H:i:s', time()));
        [, $out4] = qx_work($ctx, $b, qx_wcfg($b, ['no_ai_alert_cooldown_hours' => '1']), 'never sent (test)');
        $ctx->eq([count(qx_calls($evo, 'text', NX_SELLER)), NoAiAlert::cooldownMinutes(['no_ai_alert_cooldown_hours' => '1']),
                  NoAiAlert::cooldownMinutes([]), NoAiAlert::cooldownMinutes(['no_ai_alert_cooldown_hours' => '0'])],
                 [3, 60, 180, 180], 'NA06 no_ai_alert_cooldown_hours is read (1 hour); unset or out of range is 3', $out4);
    });

    $ctx->run('NA07 the webhook\'s alert event reaches its own handler; the worker\'s backstop for an event queued before the deploy uses the same key, so never twice', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na07'); $phone = '256700010907';
        $conv = qf_conv($b['pdo'], $phone, 'sales');
        $id = nx_add($b, '256700010907');
        $bus = new EventBus($b['pdo']);
        $aid = $bus->emit('wa.no_ai_alert', 'conversation', $conv, ['channel' => 'sales', 'customer_phone' => $phone, 'conversation_id' => $conv, 'no_ai_id' => $id], 3, 'evo_webhook');
        qx_inbound($b, $conv, $phone, 'Hello (test)', gmdate('Y-m-d H:i:s', time() - 5));
        $bad = $bus->emit('wa.no_ai_alert', 'conversation', $conv, ['channel' => 'sales', 'customer_phone' => $phone], 3, 'evo_webhook');
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'never sent (test)');
        $st = function (int $e) use ($b) { return qf_rows($b['pdo'], 'SELECT status FROM events WHERE id = ?', [$e])[0]['status'] ?? null; };
        $ctx->eq([$st($aid), $st($bad), $calls, count(qx_calls($evo, 'text', NX_CENTRAL)), count(qx_calls($evo, 'text', $phone))],
                 ['done', 'done', 0, 1, 0], 'NA07 the alert event handled (done), one alert in all, the backstop sent none; an event without its row is dropped', $out);
        $ctx->t(strpos($out, 'missing required fields') === false, 'NA07 the alert event never reached the required-fields check', $out);
    });

    $ctx->run('NA08 an unreadable list: no model call, no reply, no hand-over; the error is retried and counted; past max_attempts one central alert per conversation and no hand-over', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na08'); $p = $b['pdo'];
        $ph1 = '256700010981'; $ph2 = '256700010982';
        $c1 = qf_conv($p, $ph1, 'sales'); $c2 = qf_conv($p, $ph2, 'sales');
        nx_break($b);
        $e1 = qx_inbound($b, $c1, $ph1, 'Hello (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'never sent (test)');
        $ev = qf_rows($p, 'SELECT status, attempts FROM events WHERE id = ?', [$e1])[0] ?? [];
        $ctx->eq([$calls, $ev['status'] ?? null, (int)($ev['attempts'] ?? 0), count(qx_calls($evo, 'text', $ph1)), nx_state($b, $c1), count(nx_events($b, 'wa.escalation'))],
                 [0, 'failed', 1, 0, 'bot_active', 0], 'NA08 no model call; the attempt counted (failed, 1), never parked; nothing sent; no hand-over', $out);
        $e2 = qx_inbound($b, $c2, $ph2, 'Hello (test)', gmdate('Y-m-d H:i:s', time() - 5));
        $p->exec("UPDATE events SET attempts = max_attempts - 1, status = 'failed', next_retry_at = datetime('now', '-1 minute') WHERE id IN ({$e1}, {$e2})");
        [, $out2, $calls2] = qx_work($ctx, $b, qx_wcfg($b), 'never sent (test)');
        $dead = qf_rows($p, "SELECT COUNT(*) AS n FROM events WHERE id IN ({$e1}, {$e2}) AND status = 'dead'")[0]['n'] ?? 0;
        $ctx->eq([$calls2, (int)$dead, count(qx_calls($evo, 'text', NX_CENTRAL)), nx_lock($b, 'no_ai_unreadable:conv:' . $c1) > 0,
                  nx_lock($b, 'no_ai_unreadable:conv:' . $c2) > 0],
                 [0, 2, 2, true, true], 'NA08 both events dead; two central alerts, one per conversation (no_ai_unreadable:conv:<id>)', $out2);
        $ctx->eq([nx_state($b, $c1), nx_state($b, $c2), count(nx_events($b, 'wa.escalation')), count(qx_calls($evo, 'text', $ph1)) + count(qx_calls($evo, 'text', $ph2))],
                 ['bot_active', 'bot_active', 0, 0], 'NA08 no needs_human, no wa.escalation, no holding line', $out2);
        $ctx->eq([substr_count($out2, 'assistant-off list could not be read — not handed over'), nx_names($out . $out2, $ph1) || nx_names($out . $out2, $ph2)],
                 [2, false], 'NA08 one log line per dead event, no number in any line', $out . $out2);
    });

    $ctx->run('NA09 onDead reads the list again: listed — no hand-over, one central alert; a readable list without the number hands over as before (the control)', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na09'); $p = $b['pdo'];
        $ph = '256700010909'; $ctl = '256700010919';
        $c = qf_conv($p, $ph, 'sales'); $k = qf_conv($p, $ctl, 'sales');
        $id = nx_add($b, $ph);
        $w = qx_worker_only($ctx, $b, qx_wcfg($b));
        $ev = function (int $conv, string $phone): array {
            return ['id' => 1, 'event_type' => 'ai.reply', 'entity_id' => $conv, 'attempts' => 4,
                    '_payload' => ['channel' => 'sales', 'customer_phone' => $phone, 'whatsapp_instance' => 'Sales-UG', 'message' => 'x (test)']];
        };
        [, $o1] = qx_call($w, 'onDead', [$ev($c, $ph), new \RuntimeException('a model timeout (test)')]);
        $ctx->eq([nx_state($b, $c), count(nx_events($b, 'wa.escalation', $c)), count(qx_calls($evo, 'text', NX_CENTRAL)), count(qx_calls($evo, 'text', $ph)),
                  nx_lock($b, 'no_ai:' . $id) > 0, nx_names($o1, $ph)],
                 ['bot_active', 0, 1, 0, true, false], 'NA09 listed: no needs_human, no wa.escalation, one central alert under no_ai:<row id>, no holding line, no number logged', $o1);
        [, $o2] = qx_call($w, 'onDead', [$ev($k, $ctl), new \RuntimeException('a model timeout (test)')]);
        $ctx->eq([nx_state($b, $k), count(nx_events($b, 'wa.escalation', $k))], ['needs_human', 1], 'NA09 control: an unlisted number is handed over', $o2);
    });

    $ctx->run('NA10 a dead alert event never hands over, even with the number lifted meanwhile, and sends at most the alert under its key', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na10'); $p = $b['pdo'];
        $ph = '256700010910'; $c = qf_conv($p, $ph, 'sales');
        $id = nx_add($b, $ph);
        nx_list($b)->lift($id, 'Test Admin');
        $w = qx_worker_only($ctx, $b, qx_wcfg($b));
        $ev = ['id' => 2, 'event_type' => 'wa.no_ai_alert', 'entity_id' => $c, 'attempts' => 4,
               '_payload' => ['channel' => 'sales', 'customer_phone' => $ph, 'conversation_id' => $c, 'no_ai_id' => $id]];
        [, $o1] = qx_call($w, 'onDead', [$ev, new \RuntimeException('x (test)')]);
        [, $o2] = qx_call($w, 'onDead', [$ev, new \RuntimeException('x (test)')]);
        $ctx->eq([nx_state($b, $c), count(nx_events($b, 'wa.escalation')), count(qx_calls($evo, 'text', NX_CENTRAL)), count(qx_calls($evo, 'text', $ph)), nx_names($o1 . $o2, $ph)],
                 ['bot_active', 0, 1, 0, false], 'NA10 no hand-over, no holding line; the alert at most once (its key and cooldown); no number logged', $o1 . $o2);
    });

    $ctx->run('NA11 the voice acknowledgement is skipped for a listed number and while the list cannot be read; an unlisted number is not skipped (the control)', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na11'); $p = $b['pdo'];
        $ph = '256700010911'; $ctl = '256700010921';
        $c = qf_conv($p, $ph, 'sales');
        nx_add($b, $ph);
        $w = qx_worker_only($ctx, $b, qx_wcfg($b));
        $ack = function (string $phone, int $conv): array { return ['event_type' => 'ai.voice_ack', 'entity_id' => $conv, '_payload' => ['channel' => 'sales', 'customer_phone' => $phone]]; };
        $listed = qx_call($w, 'noAiAckSkip', [$ack($ph, $c)])[0];
        $unlisted = qx_call($w, 'noAiAckSkip', [$ack($ctl, $c)])[0];
        $k = qf_conv($p, $ctl, 'sales');
        foreach ([[$c, $ph, 'NX-VA-1'], [$k, $ctl, 'NX-VA-2']] as [$cv, $who, $wa]) {
            (new EventBus($p))->emit('ai.voice_ack', 'conversation', $cv, ['channel' => 'sales', 'whatsapp_instance' => 'Sales-UG', 'customer_phone' => $who,
                                     'wa_message_id' => $wa, 'received_at' => gmdate('c'), 'ptt' => true], 3, 'evo_webhook');
        }
        [, $out] = qx_work($ctx, $b, qx_wcfg($b), 'never sent (test)');
        // the acknowledgement code records a decision for every event it judges (here 'switched_off': P5 is off in this book),
        // so a listed number's event that never reached it leaves no row, and the unlisted one leaves one
        $dec = function (string $wa) use ($p): array { return qf_rows($p, 'SELECT outcome, reason FROM wa_voice_acks WHERE wa_message_id = ?', [$wa]); };
        $ctx->eq([$dec('NX-VA-1'), $dec('NX-VA-2'), array_column(nx_events($b, 'ai.voice_ack'), 'status'), count(qx_calls($evo, 'text', $ph))],
                 [[], [['outcome' => 'skipped', 'reason' => 'switched_off']], ['done', 'done'], 0],
                 'NA11 through a whole turn: the listed number\'s event never reaches the acknowledgement code; the unlisted one does (the control)', $out);
        nx_break($b);
        $broken = qx_call(qx_worker_only($ctx, $b, qx_wcfg($b)), 'noAiAckSkip', [$ack($ctl, $c)])[0];
        $ctx->eq([$listed, $unlisted, $broken], [true, false, true], 'NA11 the skip itself: listed, yes; unlisted, no; unreadable, yes', $out);
    });

    // ---------------------------------------------------------------- MediaWorker::handover(), the one funnel (X-1, X-7)
    $ctx->run('NA12 MediaWorker::handover(): a listed number is never handed over; while the list cannot be read, one central alert per note and no hand-over; an unlisted number is handed over (the control)', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na12'); $p = $b['pdo'];
        $ph = '256700010912'; $ctl = '256700010922'; $brk = '256700010932';
        $c = qf_conv($p, $ph, 'sales'); $k = qf_conv($p, $ctl, 'sales'); $x = qf_conv($p, $brk, 'sales');
        nx_add($b, $ph);
        putenv('DN_DATA_DIR=' . $b['data']);
        try {
            $mw = new MediaWorker($b['store'], qx_wcfg($b), 30, 1);
            $h = new \ReflectionMethod(MediaWorker::class, 'handover'); $h->setAccessible(true);
            $call = function (array $row, string $why) use ($mw, $h): string { ob_start(); try { $h->invoke($mw, $row, $why); } finally { $o = (string)ob_get_clean(); } return $o; };
            $o1 = $call(['id' => 801, 'conversation_id' => $c, 'channel' => 'sales'], 'a voice note: read its machine transcript (test)');
            $o2 = $call(['id' => 802, 'conversation_id' => $k, 'channel' => 'sales'], 'a voice note: read its machine transcript (test)');
            $ctx->eq([nx_state($b, $c), count(nx_events($b, 'wa.escalation', $c)), count(qx_calls($evo, 'text', $ph)), nx_state($b, $k), count(nx_events($b, 'wa.escalation', $k))],
                     ['bot_active', 0, 0, 'needs_human', 1], 'NA12 listed: no needs_human, no wa.escalation, no holding line; unlisted: handed over', $o1 . $o2);
            $ctx->eq([strpos($o1, 'media #801: not handed over — the assistant is off for this number') !== false, nx_names($o1, $ph)], [true, false],
                     'NA12 one line with the media row id, no number', $o1);
            $central0 = count(qx_calls($evo, 'text', NX_CENTRAL));   // the control's hand-over alerted the central number itself
            nx_break($b);
            $o3 = $call(['id' => 803, 'conversation_id' => $x, 'channel' => 'sales'], 'a voice message could not be transcribed (test)');
            $o4 = $call(['id' => 803, 'conversation_id' => $x, 'channel' => 'sales'], 'a voice message could not be transcribed (test)');
            $ctx->eq([nx_state($b, $x), count(nx_events($b, 'wa.escalation', $x)), count(qx_calls($evo, 'text', NX_CENTRAL)) - $central0, nx_lock($b, 'no_ai_unreadable:media:803') > 0,
                      count(qx_calls($evo, 'text', $brk)), nx_names($o3 . $o4, $brk)],
                     ['bot_active', 0, 1, true, 0, false], 'NA12 unreadable: no hand-over; one central alert for the note (no second on a duplicate); no number logged', $o3 . $o4);
        } finally {
            putenv('DN_DATA_DIR');
        }
    });

    // ---------------------------------------------------------------- the senders (§X.3, §X.5)
    $ctx->run('NA13 the enquiry sender: a listed number\'s approved draft is closed, cancelled, and nothing is sent; while the list cannot be read it is held, approved; an unlisted draft is sent (the control)', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na13'); $p = $b['pdo']; $svc = new FollowUpService($p);
        $l = qf_enquiry($b, '256700010913', 'sales');
        $u = qf_enquiry($b, '256700010923', 'support');
        nx_add($b, '256700010913');
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()], qx_wcfg($b));
        $fl = $svc->get($l['fid']);
        $ev = qf_rows($p, "SELECT detail FROM followup_events WHERE followup_id = ? AND event = 'closed'", [$l['fid']]);
        $ctx->eq([$rc, count(qx_calls($evo, 'text', '256700010913')), $fl['close_reason'] ?? null, strpos((string)($ev[0]['detail'] ?? ''), 'assistant off for this number') !== false,
                  count(qx_calls($evo, 'text', '256700010923')), strpos($out, 'enquiry_no_ai=1') !== false],
                 [0, 0, 'cancelled', true, 1, true], 'NA13 listed: closed cancelled ("assistant off for this number"), nothing sent; the control sent; counted enquiry_no_ai', $out);
        qf_fake_evo();
        $b2 = nx_book($ctx, $evo, 'na13b'); $p2 = $b2['pdo'];
        $e2 = qf_enquiry($b2, '256700010933', 'sales');
        nx_break($b2);
        [$rc2, $out2] = qf_cron($ctx, $b2, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()], qx_wcfg($b2));
        $ctx->eq([$rc2, count(qx_calls($evo, 'text', '256700010933')), nx_closed($p2, $e2['fid']),
                  (new FollowUpService($p2))->getDraft($e2['draft'])['status'] ?? null, strpos($out2, 'enquiry_no_ai_unreadable=1') !== false],
                 [0, 0, null, 'approved', true], 'NA13 unreadable: nothing sent, the follow-up open, the draft still approved; counted', $out2);
    });

    $ctx->run('NA14 the enquiry scan leaves a listed number out in its SQL; an unlisted one is opened (the control); a list that cannot be read fails the whole scan', function () use ($ctx, $evo) {
        $b = nx_book($ctx, $evo, 'na14'); $p = $b['pdo'];
        $quiet = gmdate('Y-m-d H:i:s', time() - 30 * 3600);
        $mk = function (\PDO $p, string $ph) use ($quiet): int {
            $cv = qf_conv($p, $ph, 'sales');
            $p->prepare("UPDATE wa_conversations SET last_customer_at = ?, status = 'active' WHERE id = ?")->execute([$quiet, $cv]);
            return $cv;
        };
        $l = $mk($p, '256700010914'); $u = $mk($p, '256700010924');
        nx_add($b, '0700010914');
        [$rc, $out] = qf_cron($ctx, $b, 'cron/followup_scan.php', [], qx_wcfg($b));
        $opened = array_map('intval', $p->query("SELECT conversation_id FROM followups WHERE opened_by = 'scan' ORDER BY conversation_id")->fetchAll(\PDO::FETCH_COLUMN));
        $ctx->eq([$rc, $opened], [0, [$u]], 'NA14 the listed conversation is not opened; the unlisted one is', $out);
        $b2 = nx_book($ctx, $evo, 'na14b'); $p2 = $b2['pdo'];
        $mk($p2, '256700010934');
        nx_break($b2);
        [$rc2, $out2] = qf_cron($ctx, $b2, 'cron/followup_scan.php', [], qx_wcfg($b2));
        $ctx->eq([$rc2, (int)$p2->query('SELECT COUNT(*) FROM followups')->fetchColumn(), strpos($out2, 'no such table: wa_no_ai') !== false, nx_names($out2, '256700010934')],
                 [0, 0, true, false], 'NA14 unreadable: the scan stops with nothing opened, one error line without the number', $out2);
    });

    $ctx->run('NA15 the quote chase holds a listed number: open() holds it no_ai; the pre-send check closes the step no_ai and sends nothing; unreadable: the step waits, approved', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na15', qf_ccfg(['evo_api_url' => $evo]) + ['followup_enabled' => '1']); $p = $b['pdo'];
        // open(): two tracked quotations, one listed
        $c1 = qf_conv($p, '256700010915', 'support'); qf_in($p, $c1, 'hello (test)', '2026-10-30 09:00:00');
        $p->prepare("UPDATE wa_conversations SET last_customer_at = '2026-11-01 09:00:00' WHERE id = ?")->execute([$c1]);
        $k1 = qf_track_row($p, 'Q-9915', '256700010915', $c1, ['sent_at' => '2026-11-02 07:00:00']);
        $c2 = qf_conv($p, '256700010925', 'support'); qf_in($p, $c2, 'hello (test)', '2026-10-30 09:00:00');
        $p->prepare("UPDATE wa_conversations SET last_customer_at = '2026-11-01 09:00:00' WHERE id = ?")->execute([$c2]);
        $k2 = qf_track_row($p, 'Q-9925', '256700010925', $c2, ['sent_at' => '2026-11-02 07:00:00']);
        nx_add($b, '256700010915');
        QuoteChase::open($p, $b['cfg'], $b['data'], $b['store'], qf_t('2026-11-02 11:00:00'), time() + 60);
        $r1 = qf_trow($p, $k1); $r2 = qf_trow($p, $k2);
        $ctx->eq([$r1['chase_hold'], $r1['followup_id'], $r2['chase_hold'], $r2['followup_id'] !== null], ['no_ai', null, null, true],
                 'NA15 open(): the listed quotation held no_ai and never chased; the other opened');
        // the pre-send check, through the real sender
        qf_fake_evo();
        $g = qf_gbook($ctx, $evo, [], 'na15g'); $gp = $g['pdo'];
        $ch = qf_chase($g, '256700010935', 'support', 'Q-9935');
        $ok = qf_chase($g, '256700010945', 'sales', 'Q-9945');
        nx_add($g, '256700010935');
        [$rc, $out] = qf_cron($ctx, $g, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()]);
        $fu = (new FollowUpService($gp))->get($ch['fid']);
        $ctx->eq([$rc, count(qx_calls($evo, 'text', '256700010935')), $fu['close_reason'] ?? null, strpos($out, 'quote_no_ai=1') !== false,
                  count(qx_calls($evo, 'text', '256700010945'))],
                 [0, 0, 'no_ai', true, 1], 'NA15 the pre-send check: nothing sent, the step closed no_ai, counted quote_no_ai; the unlisted chase sent', $out);
        qf_fake_evo();
        $g2 = qf_gbook($ctx, $evo, [], 'na15h'); $gp2 = $g2['pdo'];
        $ch2 = qf_chase($g2, '256700010955', 'support', 'Q-9955');
        nx_break($g2);
        [$rc2, $out2] = qf_cron($ctx, $g2, 'cron/followup_send.php', ['_qf_test_now' => qf_gnow()]);
        $ctx->eq([$rc2, count(qx_calls($evo, 'text', '256700010955')), nx_closed($gp2, $ch2['fid']),
                  (new FollowUpService($gp2))->getDraft($ch2['draft'])['status'] ?? null, strpos($out2, 'quote_no_ai_unreadable=1') !== false],
                 [0, 0, null, 'approved', true], 'NA15 unreadable: nothing sent, the step open and approved, counted', $out2);
    });

    $ctx->run('NA16 offers (O13): a listed number is left out of the audience as no_ai; an unlisted one is not; a list that cannot be read is audience_unreadable:no_ai', function () use ($ctx, $evo) {
        $b = nx_book($ctx, $evo, 'na16');
        new ConversationService($b['data'], $b['pdo']);   // the conversation columns it adds itself (crm_link_method), as every install has them
        nx_add($b, '0700 010 916');
        $L = OfferAudience::lists($b['pdo'], $b['cfg'], $b['data'], [], [], null, null, time());
        $ctx->eq([OfferAudience::excludedBy($L, '256700010916'), OfferAudience::excludedBy($L, '256700010926')], ['no_ai', ''],
                 'NA16 the listed number: no_ai; the unlisted one: not left out');
        nx_break($b);
        try { OfferAudience::lists($b['pdo'], $b['cfg'], $b['data'], [], [], null, null, time()); $why = 'read'; }
        catch (\RuntimeException $e) { $why = $e->getMessage(); }
        $ctx->eq($why, 'audience_unreadable:no_ai', 'NA16 unreadable: the audience cannot be built, so neither the start nor a send goes');
    });

    $ctx->run('NA17 the win-back (O13): a listed customer is skipped and WB<id> left unmarked, also when uCRM holds the number in local form; an unlisted local-form contact still gets it (the control); unreadable or unconvertible numbers are held', function () use ($ctx, $evo) {
        // 5.18.109 (root docs/81 §Z.1.2), re-pointed on purpose: Part V's switch on, and the ended rows at status 2
        $b = nx_book($ctx, $evo, 'na17', ['winback_ended_enabled' => '1']);
        $ended = gmdate('Y-m-d', time() - 8 * 86400);
        $crm = new class($ended) {
            private $d;
            public function __construct(string $d) { $this->d = $d; }
            public function get(string $path)
            {
                if (strpos($path, 'clients/services?') === 0) {
                    return [['id' => 71, 'clientId' => 1, 'name' => 'Kit plan', 'status' => 2, 'activeTo' => $this->d], ['id' => 72, 'clientId' => 2, 'name' => 'Kit plan', 'status' => 2, 'activeTo' => $this->d],
                            ['id' => 73, 'clientId' => 3, 'name' => 'Kit plan', 'status' => 2, 'activeTo' => $this->d]];
                }
                if (preg_match('#^clients/(\d+)/services$#', $path)) return [];
                $phones = [1 => '0700 010 917', 2 => '0700 010 927', 3 => 'not a number'];
                if (preg_match('#^clients/(\d+)$#', $path, $m)) return ['id' => (int)$m[1], 'firstName' => 'Test', 'lastName' => 'Client', 'contacts' => [['phone' => $phones[(int)$m[1]]]]];
                return null;
            }
        };
        $notify = new class {
            public $marks = []; public $sent = [];
            public function dedupCheck(string $k): bool { return isset($this->marks[$k]); }
            public function dedupMark(string $k): bool { if (isset($this->marks[$k])) return false; $this->marks[$k] = true; return true; }
            public function winBackFollowup($phone, $name, $svc, $to, $class) { $this->sent[] = (string)$phone; }
        };
        nx_add($b, '+256 700 010 917');
        $lines = [];
        $wb = new WinBack($crm, $notify, $b['store'], function (string $m) use (&$lines) { $lines[] = $m; }, $b['cfg'], $b['data']);
        $r = $wb->run(new \DateTimeImmutable('now'));
        $ctx->eq([$notify->sent, array_keys($notify->marks), $r], [['0700 010 927'], ['WB72'], ['sent' => 1, 'skipped' => 2]],
                 'NA17 the listed local-form contact skipped, WB71 unmarked; the unconvertible one held (the list holds a row), WB73 unmarked; the unlisted one sent', implode("\n", $lines));
        $ctx->t(!nx_names(implode("\n", $lines), '256700010917'), 'NA17 no number in the log', implode("\n", $lines));
        nx_break($b);
        $n2 = new class {
            public $marks = []; public $sent = [];
            public function dedupCheck(string $k): bool { return false; }
            public function dedupMark(string $k): bool { $this->marks[$k] = true; return true; }
            public function winBackFollowup($phone, $name, $svc, $to, $class) { $this->sent[] = (string)$phone; }
        };
        $r2 = (new WinBack($crm, $n2, $b['store'], function (string $m) {}, $b['cfg'], $b['data']))->run(new \DateTimeImmutable('now'));
        $ctx->eq([$n2->sent, $r2['skipped']], [[], 3], 'NA17 unreadable: nobody is sent the win-back, every one counted as skipped');
        $b3 = nx_book($ctx, $evo, 'na17c');
        $n3 = new class {
            public $sent = [];
            public function dedupCheck(string $k): bool { return false; }
            public function dedupMark(string $k): bool { return true; }
            public function winBackFollowup($phone, $name, $svc, $to, $class) { $this->sent[] = (string)$phone; }
        };
        // 5.18.109 (root docs/81 §Z.1.2), re-pointed on purpose: a caller that passes no configuration has Part V's switch off,
        // so win-back reads nothing and sends nothing
        $r3 = (new WinBack($crm, $n3, $b3['store'], function (string $m) {}))->run(new \DateTimeImmutable('now'));
        $ctx->eq([$n3->sent, $r3], [[], ['sent' => 0, 'skipped' => 0]], 'NA17 a caller that passes no configuration: win-back is off, nothing read or sent');
    });

    $ctx->run('NA18 South Sudan unchanged: a number on the list is answered by the worker, handed over by the media worker and followed up by the scan, as before', function () use ($ctx, $evo) {
        qf_fake_evo();
        $b = nx_book_ss($ctx, $evo, 'na18'); $p = $b['pdo']; $ph = '256700010918';
        $c = qf_conv($p, $ph, 'sales');
        $p->exec("INSERT INTO wa_no_ai (phone, added_by) VALUES ('{$ph}', 'Test Admin')");
        qx_inbound($b, $c, $ph, 'Is the kit in stock? (test)', gmdate('Y-m-d H:i:s', time() - 5));
        [, $out, $calls] = qx_work($ctx, $b, qx_wcfg($b), 'Yes, it is in stock (test reply).');
        $ctx->eq([$calls, count(qx_calls($evo, 'text', $ph)), count(qx_calls($evo, 'text', NX_CENTRAL))], [1, 1, 0], 'NA18 the worker answers it, no alert', $out);
        putenv('DN_DATA_DIR=' . $b['data']);
        try {
            $mw = new MediaWorker($b['store'], qx_wcfg($b), 30, 1);
            $h = new \ReflectionMethod(MediaWorker::class, 'handover'); $h->setAccessible(true);
            ob_start(); try { $h->invoke($mw, ['id' => 818, 'conversation_id' => $c, 'channel' => 'sales'], 'a voice note (test)'); } finally { ob_end_clean(); }
        } finally { putenv('DN_DATA_DIR'); }
        $ctx->eq(count(nx_events($b, 'wa.escalation', $c)), 1, 'NA18 the media worker hands it over');
        $q = qf_conv($p, '256700010928', 'support');
        $p->exec("INSERT INTO wa_no_ai (phone, added_by) VALUES ('256700010928', 'Test Admin')");
        $p->prepare("UPDATE wa_conversations SET last_customer_at = ?, status = 'active' WHERE id = ?")->execute([gmdate('Y-m-d H:i:s', time() - 30 * 3600), $q]);
        [$rc, $o2] = qf_cron($ctx, $b, 'cron/followup_scan.php', [], qx_wcfg($b));
        $ctx->eq([$rc, (int)$p->query("SELECT COUNT(*) FROM followups WHERE conversation_id = {$q}")->fetchColumn()], [0, 1], 'NA18 the scan opens it', $o2);
    });

    // ---------------------------------------------------------------- the watchdog (X-4)
    $ctx->run('NA19 the watchdog pages nobody about a listed number; an unlisted number is paged as before; an unreadable list filters nothing', function () use ($ctx, $evo) {
        $wd = function (array $b) use ($ctx): array {
            return qf_cron($ctx, $b, 'cron/wa_watchdog.php', [], qx_wcfg($b, ['alert_hours_from' => 0, 'alert_hours_to' => 24, 'alert_patience_minutes' => 5]));
        };
        $mk = function (\PDO $p, string $ph): int {
            $c = qf_conv($p, $ph, 'sales');
            $t = gmdate('Y-m-d H:i:s', time() - 20 * 60);
            qf_msg($p, $c, ['direction' => 'in', 'role' => 'customer', 'body' => 'hello? (test)', 'sent_at' => $t, 'created_at' => $t]);
            $p->prepare("UPDATE wa_conversations SET last_customer_at = ?, last_agent_at = NULL, status = 'active' WHERE id = ?")->execute([$t, $c]);
            return $c;
        };
        qf_fake_evo();
        $b = nx_book($ctx, $evo, 'na19'); $p = $b['pdo'];
        $l = $mk($p, '256700010919'); $u = $mk($p, '256700010929');
        nx_add($b, '256700010919');
        [$rc, $out] = $wd($b);
        $tx = implode("\n", array_column(qx_calls($evo, 'text', NX_CENTRAL), 'text'));
        $ctx->eq([$rc, count(qx_calls($evo, 'text', NX_CENTRAL)), strpos($out, "alerted for conv {$u}") !== false, strpos($out, "conv {$l}") === false],
                 [0, 1, true, true], 'NA19 one page, for the unlisted number only', $out . "\n" . $tx);
        qf_fake_evo();
        $b2 = nx_book($ctx, $evo, 'na19b'); $p2 = $b2['pdo'];
        $l2 = $mk($p2, '256700010939'); $mk($p2, '256700010949');
        nx_break($b2);
        [$rc2, $out2] = $wd($b2);
        $ctx->eq([$rc2, count(qx_calls($evo, 'text', NX_CENTRAL)), strpos($out2, 'the assistant-off list could not be read — every unanswered chat is watched') !== false],
                 [0, 2, true], 'NA19 unreadable: both paged, as before, and the run says why; it does not crash', $out2);
    });

    // ---------------------------------------------------------------- the event loop leaves the alert to the reply worker
    $ctx->run('NA20 the event processor leaves wa.no_ai_alert for the reply worker on Uganda (never acknowledged as unknown); an unknown type is still acknowledged (the control)', function () use ($ctx, $evo, $tree) {
        $b = nx_book($ctx, $evo, 'na20'); $p = $b['pdo'];
        $bus = new EventBus($p);
        $a = $bus->emit('wa.no_ai_alert', 'conversation', 1, ['channel' => 'sales', 'customer_phone' => '256700010920', 'conversation_id' => 1, 'no_ai_id' => 1], 3, 'evo_webhook');
        $u = $bus->emit('nx.unknown_type', 'conversation', 1, [], 5, 'test');
        $run = function (array $b, string $tree): string {
            $store = $b['store']; $config = $b['cfg']; $dataDir = $b['data'];
            ob_start();
            try { include $tree . '/cron/event_processor.php'; } catch (\Throwable $e) { echo 'threw: ' . $e->getMessage(); }
            return (string)ob_get_clean();
        };
        $out = $run($b, $tree);
        $st = function (int $id) use ($p) { return qf_rows($p, 'SELECT status FROM events WHERE id = ?', [$id])[0]['status'] ?? null; };
        $ctx->eq([$st($a), $st($u)], ['pending', 'done'], 'NA20 the alert event left pending for the worker; the unknown one acknowledged', $out);
    });

    // the webhook, the Inbox and the AI setup screen are section XW (XW_noai_web.php), through the real plugin under php -S
}];
