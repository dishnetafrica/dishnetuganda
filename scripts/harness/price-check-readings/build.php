<?php
/**
 * build.php — the sandbox install for scripts/price-check-readings.{sh,php}: a plugin tree (given: git archive of
 * 3dceff8), its ucrm.json (no pluginDataDir, as on the server; its URL the harness's listener, which must never be
 * asked), a data folder with kyc_config.json, and a book in WAL mode built with the plugin's own migrations (001 events,
 * 017 wa_conversations and wa_messages) plus the store's ai_security_events table (id, data), as SqliteStore makes it.
 * Every connection is closed at the end, so no -wal or -shm is beside it. Every name, number and text is fictitious:
 * PLANT_* strings, the numbers 07000003xx and the fee's amount (222,333) must never reach the output.
 *
 *   php build.php <plugin folder> <data folder> <listener URL> [variant ...]
 * Variants: no-guard (no ai_security_events table), empty-guard (the table, no row), no-events (no events table),
 * no-handovers (an events table with no hand-over), no-replies (no row of the assistant), no-c-replies (no reply the
 * guard judged in window C), no-amount (the tax texts carry no amount), two-amounts (they carry two), odd (rows that do
 * not decode or date, a list-shaped row), esc-gap (one price-check refusal has no hand-over), esc-extra (two price-check
 * hand-overs with no verdict), old=YYYY-MM-DD (a refusal and its hand-over at noon Kampala that day), bad-columns
 * (wa_messages without its metadata column), edge (a verdict in B whose hand-over is written in C).
 * Each planted row says, beside it, what the reader must make of it; the harness's expected lines are counted from
 * these comments by hand, never from the reader's output.
 */
[$P, $D, $URL] = [rtrim($argv[1], '/'), rtrim($argv[2], '/'), rtrim($argv[3], '/')];
$var = array_slice($argv, 4);
$is = fn(string $v) => in_array($v, $var, true);
@mkdir($D, 0755, true);
$w = function (string $f, $v): void { file_put_contents($f, json_encode($v, JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE)); };
$w($P . '/ucrm.json', ['ucrmLocalUrl' => $URL . '/', 'ucrmPublicUrl' => $URL . '/', 'pluginAppKey' => 'PLANT_APPKEY_p7']);
file_put_contents($P . '/.deployed-commit', "3dceff8\n");
@unlink($D . '/config.json');
const FW_AMT = 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX 222,333, paid on top of the kit price.';
const O9_AMT = "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee of UGX 222,333, the kit's registration fee, charged on top of the kit price.";
$tax = $is('no-amount') ? ['Kit prices are inclusive of all taxes.', 'Kit prices are inclusive of all taxes.', 'Kit prices are inclusive of all taxes.']
     : ($is('two-amounts') ? [FW_AMT, str_replace('222,333', '333,444', FW_AMT), FW_AMT] : [FW_AMT, FW_AMT, FW_AMT]);
$w($D . '/kyc_config.json', ['tenant_profile' => 'uganda', 'currency_code' => 'UGX', 'timezone' => 'Africa/Kampala',
    'alert_whatsapp' => 'PLANT_ALERT 0700000301', 'ai_fact_kit_taxes' => $tax[0], 'ai_fact_prices' => $tax[1], 'connection_quote_tax_line' => $tax[2]]);

foreach (['', '-wal', '-shm', '-journal'] as $x) @unlink($D . '/plugin.sqlite3' . $x);
$pdo = new PDO('sqlite:' . $D . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
$pdo->exec('PRAGMA journal_mode = WAL');
if (!$is('no-events')) $pdo->exec((string)file_get_contents($P . '/migrations/001_event_queue.sql'));
$m017 = (string)file_get_contents($P . '/migrations/017_wa_conversation_store.sql');
if ($is('bad-columns')) { $m017 = str_replace("    metadata        TEXT,                   -- JSON\n", '', $m017, $nm); if ($nm !== 1) { fwrite(STDERR, "bad-columns: the metadata column was found $nm times\n"); exit(1); } }
$pdo->exec($m017);
if (!$is('no-guard')) $pdo->exec('CREATE TABLE IF NOT EXISTS [ai_security_events] (id INTEGER PRIMARY KEY AUTOINCREMENT, data TEXT NOT NULL)');

const HOLD = "I'm not able to complete that one automatically. I've passed it to our team and someone will get back to you shortly.";
const COLLEAGUE = 'A colleague will send you the full quotation shortly.';
const OWN42 = 'Here you go PLANT_OWNQF.';
const OWN43 = 'Kit price PLANT_OWN43 and the fee UGX 222,333.';
const OWN45 = COLLEAGUE . ' PLANT_M45 Is there anything else?';
// the conversations: id => channel (their phones fictitious and never printed)
$chan = [101 => 'sales-003', 102 => 'support', 103 => 'sales-001', 104 => 'sales', 105 => 'sales-003', 106 => 'sales-003',
         107 => 'support', 108 => 'sales', 109 => 'sales-003', 110 => 'sales', 111 => 'web'];
$cq = $pdo->prepare('INSERT INTO wa_conversations (id, phone, channel, display_name) VALUES (?, ?, ?, ?)');
foreach ($chan as $id => $c) $cq->execute([$id, '07000003' . sprintf('%02d', $id - 100), $c, 'PLANT_NAME_' . $id]);

// The guard's events: [key, at, event, categories, channel, provider, modality, conversation, hand-over by (null: none)].
// The period of S1 is from 2026-12-05 00:00 Kampala = 2026-12-04 21:00:00 UTC. AIW = the AI worker; PC = the price check.
$ev = [
    ['E0',  '2026-12-01T10:00:00+00:00', 'reply_blocked', ['foreign:amount'], 'sales', 'ai_reply_worker', 'text', 108, 'ai_reply_worker'],     // before S1's period
    ['E1',  '2026-12-04T20:59:59+00:00', 'reply_blocked', ['foreign:amount'], 'sales-003', 'ai_reply_worker', 'text', 109, 'ai_reply_worker'], // 1 s before it
    ['E2',  '2026-12-04T21:00:00+00:00', 'reply_blocked', ['foreign:amount'], 'sales', 'ai_reply_worker', 'text', 108, 'ai_reply_worker'],     // A: its first second
    ['a1',  '2026-12-10T10:00:00+00:00', 'reply_blocked', ['foreign:amount'], 'sales-003', 'ai_reply_worker', 'text', 101, null],              // A: the send failed
    ['a1r', '2026-12-10T10:05:00+00:00', 'reply_blocked', ['foreign:amount'], 'sales-003', 'ai_reply_worker', 'text', 101, 'ai_reply_worker'], // A: its retry, the same turn
    ['a1s', '2026-12-10T10:30:00+00:00', 'reply_blocked', ['total:mismatch'], 'sales-003', 'ai_reply_worker', 'text', 101, 'ai_reply_worker'], // A: 25 min on, a new turn
    ['a2',  '2026-12-19T15:38:59+00:00', 'reply_blocked', ['foreign:phone'], 'support', 'ai_reply_worker', 'text', 102, 'ai_reply_worker'],    // A: not PC, 1 s before O-9
    ['b1',  '2026-12-19T15:39:00+00:00', 'reply_blocked', ['total:mismatch'], 'sales-001', 'ai_reply_worker', 'text', 103, 'PLANT_BY'],        // B: O-9 itself
    ['b2',  '2026-12-24T22:30:00+00:00', 'reply_blocked', ['foreign:amount', 'foreign:phone'], 'support', 'ai_reply_worker', 'text', 103, 'ai_reply_worker'], // B, 25 Dec Kampala
    ['b0',  '2026-12-26T09:00:00+00:00', 'quoted_floor', [], 'sales', 'ai_reply_worker', 'text', 104, null],                                    // B: Part K
    ['bz',  '2026-12-27T12:00:00+00:00', 'reply_blocked', ['foreign:amount'], 'sales', 'ai_reply_worker', 'PLANT_MOD', 0, 'ai_reply_worker'],  // B: no conversation
    ['bo',  '2026-12-28T12:00:00+00:00', 'reply_blocked', ['foreign:amount'], 'sales', 'openai', 'text', 108, null],                           // B: the older auto-reply
    ['b3',  '2026-12-30T14:56:12+00:00', 'reply_blocked', ['placeholder'], 'sales', 'ai_reply_worker', 'text', 104, 'ai_reply_worker'],        // B: 1 s before the copy
    ['c1',  '2026-12-30T14:56:13+00:00', 'reply_blocked', ['foreign:amount'], 'sales-003', 'ai_reply_worker', 'text', 105, 'ai_reply_worker'], // C: the copy itself
    ['c2',  '2026-12-30T16:00:00Z', 'reply_blocked', ['total:missing'], 'sales-003', 'ai_reply_worker', 'voice', 106, 'media_worker'],          // C
    ['c3',  '2026-12-30T16:30:00+00:00', 'reply_blocked', ['empty'], '', 'openai', 'text', 107, null],                                         // C: not PC
    ['c4',  '2026-12-30T16:40:00+00:00', 'reply_blocked', ['secret:api_key', 'PLANT_CAT'], '0700000398', 'PLANT_PROV', 'text', 110, 'ai_reply_worker'], // C: not PC
    ['c0',  '2026-12-30T16:50:00+00:00', 'quoted_floor', [], 'sales-003', 'ai_reply_worker', 'text', 105, null],                               // C: Part K
    ['cx',  '2026-12-30T16:55:00+00:00', 'PLANT_EVENT', [], 'sales', 'ai_reply_worker', 'text', 105, null],                                    // an unknown event
];
foreach ($var as $v) if (preg_match('/^old=(20[0-9]{2}-[0-9]{2}-[0-9]{2})$/', $v, $om)) {
    $ev[] = ['Eold', gmdate('c', (new DateTime($om[1] . ' 12:00:00', new DateTimeZone('Africa/Kampala')))->getTimestamp()), 'reply_blocked', ['foreign:amount'], 'sales-003', 'ai_reply_worker', 'text', 109, 'ai_reply_worker'];
}
if ($is('odd')) $ev[] = ['Eund', 'yesterday PLANT_AT', 'reply_blocked', ['foreign:amount'], 'sales', 'ai_reply_worker', 'text', 108, null];
if ($is('edge')) $ev[] = ['eB', '2026-12-30T14:56:10+00:00', 'reply_blocked', ['foreign:amount'], 'sales', 'ai_reply_worker', 'text', 104, null];   // its hand-over 5 s later, below
if (!$is('no-guard') && !$is('empty-guard')) {
    $gq = $pdo->prepare('INSERT INTO ai_security_events (data) VALUES (?)');
    foreach ($ev as [$k, $at, $e, $cats, $ch, $prov, $mod, $conv, $by]) {
        $r = ['event' => $e, 'at' => $at, 'customer_id' => 4900 + $conv, 'conversation_id' => $conv, 'message_id' => 'PLANT_MSGID',
              'channel' => $ch, 'modality' => $mod, 'provider' => $prov, 'categories' => $cats, 'tools_called' => [], 'blocked_length' => 321, 'status' => 'blocked'];
        if ($e === 'quoted_floor') { unset($r['categories']); $r['rules'] = ['figure']; $r['status'] = 'replaced'; }
        $gq->execute([json_encode($r, JSON_UNESCAPED_UNICODE)]);
    }
    if ($is('odd')) {
        // a list-shaped row, as a save() of the whole collection would leave it: two AIW PC events, one in A, one in C
        $gq->execute([json_encode([
            ['event' => 'reply_blocked', 'at' => '2026-12-12T00:00:00+00:00', 'conversation_id' => 108, 'channel' => 'sales', 'provider' => 'ai_reply_worker', 'modality' => 'text', 'categories' => ['foreign:amount']],
            ['event' => 'reply_blocked', 'at' => '2026-12-30T17:00:00+00:00', 'conversation_id' => 110, 'channel' => 'sales', 'provider' => 'ai_reply_worker', 'modality' => 'text', 'categories' => ['total:mismatch']],
        ])]);
        $gq->execute(['PLANT_NOTJSON{']);   // does not decode
        $gq->execute(['5']);                // a JSON scalar
        $gq->execute(['[7]']);              // a list holding a scalar
    }
}

// The hand-overs: one per refusal that names a hand-over above (its reason the guard's categories), and others.
if (!$is('no-events')) {
    $eq = $pdo->prepare('INSERT INTO events (event_type, entity_type, entity_id, payload, status, created_at, created_by) VALUES (?, ?, ?, ?, ?, ?, ?)');
    $hand = function (string $at, int $conv, string $reason, string $by = 'ai_reply_worker', ?string $payload = null) use ($eq, $chan): void {
        $eq->execute(['wa.escalation', 'conversation', $conv, $payload ?? json_encode(['channel' => $chan[$conv] ?? 'sales', 'phone' => '07000003' . sprintf('%02d', max(0, $conv - 100)), 'reason' => $reason]), 'done', $at, $by]);
    };
    if (!$is('no-handovers')) {
        foreach ($ev as [$k, $at, $e, $cats, $ch, $prov, $mod, $conv, $by]) {
            if ($e !== 'reply_blocked' || $by === null) continue;
            $ts = strtotime($at); if ($ts === false) continue;
            if ($is('esc-gap') && $k === 'c1') continue;   // c1 loses its hand-over
            $hand(gmdate('Y-m-d H:i:s', $ts), $conv, 'reply blocked by guard: ' . implode(',', $cats), $by);
        }
        $hand('2026-12-22 11:00:00', 109, 'Customer asked for a human agent');                                    // another reason
        $hand('2026-12-30 17:20:00', 110, 'no reply after 5 attempts (Evolution send failed: PLANT_ERR 0700000397)'); // another reason
        $hand('2026-12-30 17:25:00', 110, 'PLANT_NOTE: reply blocked by guard: foreign:amount');                   // the prefix mid-string: another reason
        $hand('2026-12-30 17:26:00', 110, 'the reply may not have reached the customer; check the chat before answering'); // a send in doubt (C)
        $hand('2026-12-23 12:00:00', 109, 'no reply sent: this number has opted out of automated messages PLANT_OPT');      // an opt-out (B)
        if ($is('edge')) $hand('2026-12-30 14:56:15', 104, 'reply blocked by guard: foreign:amount');               // eB's hand-over, in C
        if ($is('esc-extra')) {   // two PC hand-overs with no verdict: one verdict (a1) already has none, so the hand-overs exceed by one
            $hand('2026-12-30 17:30:00', 110, 'reply blocked by guard: foreign:amount');
            $hand('2026-12-30 17:31:00', 110, 'reply blocked by guard: total:mismatch');
        }
        if ($is('odd')) {
            $hand('2026-12-29 10:00:00', 110, '', 'ai_reply_worker', 'PLANT_NOTJSON{');   // a payload that does not decode
            $hand('yesterday PLANT_CREATED', 110, 'reply blocked by guard: foreign:amount');   // no readable time
        }
    }
    $eq->execute(['ai.reply', 'conversation', 105, json_encode(['reason' => 'reply blocked by guard: foreign:amount']), 'done', '2026-12-30 15:00:00', 'webhook']);   // not a hand-over
}

// The assistant's rows, and others that must not count: [key, sent_at, conversation, direction, agent, body, media, metadata]
// $main is the main path's metadata as it is stored: a JSON text encoded again (AiReplyWorker::replyMeta, storeMessage).
$main = fn(int $c) => json_encode(json_encode(['channel' => $chan[$c]]));
$msgs = [
    ['M0',  '2026-12-01 10:00:01', 108, 'out', 'DishNet AI', HOLD, null, $main(108)],                       // before S1's period
    ['M1',  '2026-12-04 20:59:59', 109, 'out', 'DishNet AI', HOLD, null, $main(109)],                       // 1 s before it
    ['M2',  '2026-12-04 21:00:00', 108, 'out', 'DishNet AI', HOLD, null, $main(108)],                       // A: reply, holding (5 Dec Kampala)
    ['M3',  '2026-12-10 10:05:01', 101, 'out', 'DishNet AI', HOLD, null, $main(101)],                       // A: reply, holding
    ['M4',  '2026-12-10 10:30:01', 101, 'out', 'DishNet AI', HOLD, null, $main(101)],                       // A: reply, holding
    ['M5',  '2026-12-19 15:38:59', 102, 'out', 'DishNet AI', HOLD, null, $main(102)],                       // A: reply, holding
    ['M6',  '2026-12-11 09:00:00', 108, 'out', 'DishNet AI', 'Starlink kit PLANT_KIT, plus a one-time fee of UGX 222,333 on top.', null, $main(108)], // A: reply, own
    ['M7',  '2026-12-12 09:00:00', 108, 'out', 'DishNet AI', 'PLANT_REPLY a plain answer', null, $main(108)], // A: reply
    ['M8',  '2026-12-19 15:39:00', 103, 'out', 'DishNet AI', HOLD, null, $main(103)],                       // B: reply, holding
    ['M9',  '2026-12-24 22:30:01', 103, 'out', 'DishNet AI', HOLD, null, $main(103)],                       // B: reply, holding (25 Dec Kampala)
    ['M11', '2026-12-30 14:56:12', 104, 'out', 'DishNet AI', HOLD, null, $main(104)],                       // B: reply, holding
    ['M12', '2026-12-21 10:00:00', 109, 'out', 'DishNet AI', 'The fee is 222333 on top PLANT_NOCOMMA', null, $main(109)],   // B: reply, own (no comma)
    ['M13', '2026-12-22 10:00:00', 109, 'out', 'DishNet AI', 'A total of 1,222,333 PLANT_BIGGER', null, $main(109)],        // B: reply, not own
    ['M14', '2026-12-23 10:00:00', 109, 'out', 'DishNet AI', 'PLANT_REPLY plain', null, $main(109)],                       // B: reply
    ['M15', '2026-12-24 10:00:00', 109, 'out', 'DishNet AI', HOLD . ' PLANT_EXTRA more', null, $main(109)],                 // B: reply, not holding
    ['M16', '2026-12-27 10:00:00', 109, 'out', 'DishNet AI', HOLD, null, $main(109)],                       // B: reply, holding, no refusal (withheld)
    ['M17', '2026-12-28 09:00:00', 109, 'out', 'DishNet AI', "Kit PLANT_O9 2,150,000\n\n" . O9_AMT, null, $main(109)],      // B: reply, the note (O-9's) only
    ['M18', '2026-12-29 09:00:00', 109, 'out', 'DishNet AI', 'Mount 222,333,500 and code 2223330 PLANT_RIGHT', null, $main(109)], // B: reply, not own
    ['M19', '2026-12-30 14:56:13', 105, 'out', 'DishNet AI', HOLD, null, $main(105)],                       // C: reply, holding
    ['M20', '2026-12-30 16:00:00', 106, 'out', 'DishNet AI', HOLD, null, $main(106)],                       // C: reply, holding
    ['M21', '2026-12-30 16:30:00', 107, 'out', 'DishNet AI', HOLD . "\n", null, $main(107)],                // C: reply, holding (a trailing newline)
    ['M22', '2026-12-30 16:40:00', 110, 'out', 'DishNet AI', HOLD, null, $main(110)],                       // C: reply, holding
    ['M23', '2026-12-30 17:00:00', 110, 'out', 'DishNet AI', 'Total to get connected: UGX 222,333.', null, $main(110)],    // C: reply, own
    ['M24', '2026-12-30 17:05:00', 105, 'out', 'DishNet AI', 'Regulatory Fee 222,333 and the kit PLANT_FEE2 222333', null, $main(105)], // C: reply, own once
    ['M25', '2026-12-30 17:06:00', 105, 'out', 'DishNet AI', "Kit PLANT_FWK 2,150,000\n\n" . FW_AMT, null, $main(105)],     // C: reply, the note only
    ['M26', '2026-12-30 17:07:00', 105, 'out', 'DishNet AI', "Fee 222,333 PLANT_BOTH\n\n" . FW_AMT, null, $main(105)],      // C: reply, the note and own
    ['M27', '2026-12-30 17:10:00', 105, 'out', 'DishNet AI', 'PLANT_REPLY plain', null, $main(105)],                       // C: reply
    ['M28', '2026-12-30 17:11:00', 105, 'out', 'PLANT_STAFF', HOLD . ' 222,333', null, null],                // a colleague: never counted
    ['M29', '2026-12-30 17:12:00', 105, 'in', null, 'PLANT_CUSTOMER 0700000396 how much? 222,333', null, null], // a customer: never counted
    ['M30', '2026-12-30 17:12:30', 105, 'in', 'DishNet AI', HOLD, null, $main(105)],                       // inbound with the agent's name and the main path's metadata: never counted
    ['M31', '2026-12-30 17:13:00', 111, 'out', 'DishNet AI', HOLD, null, json_encode(json_encode(['channel' => 'web']))],          // C: website chat, holding
    ['M32', '2026-12-30 17:13:10', 111, 'out', 'DishNet AI', 'web 222,333 PLANT_WEB', null, json_encode(json_encode(['channel' => 'web']))], // C: website chat
    ['M33', '2026-12-30 17:13:20', 105, 'out', 'DishNet AI', '[photo: PLANT_PHOTO]', 'image', null],          // C: caption
    ['M34', '2026-12-30 17:13:30', 105, 'out', 'DishNet AI', 'PLANT_HANDOVER line', null, json_encode(json_encode(['channel' => 'sales-003', 'handover' => true]))], // C: hand-over line
    ['M35', '2026-12-30 17:13:40', 105, 'out', 'DishNet AI', 'PLANT_ACK', null, json_encode(json_encode(['channel' => 'sales-003', 'voice_ack' => 'short', 'source' => 'voice_ack']))], // C: voice ack
    ['M36', '2026-12-30 17:13:50', 105, 'out', 'DishNet AI', 'PLANT_FIXED 222,333', null, json_encode(['channel' => 'sales-003', 'source' => 'existing_customer'])], // C: fixed reply
    ['M37', '2026-12-30 17:14:00', 105, 'out', 'DishNet AI', 'PLANT_YES', null, json_encode(['channel' => 'sales-003', 'own_len' => 0, 'cq_yes' => ['of' => 1]])], // C: YES reply
    ['M38', '2026-12-30 17:14:10', 105, 'out', 'DishNet AI', 'PLANT_UNCL', null, null],                      // C: unclassified
    ['M39', '2026-12-30 17:14:20', 105, 'out', 'DishNet AI', "*Option 1: Starlink Standard Kit PLANT_BLK*\n- kit — UGX 2,150,000\n\n" . FW_AMT, null, $main(105)], // C: the block alone
    ['M40', '2026-12-30 17:14:30', 105, 'out', 'DishNet AI', COLLEAGUE . "\n\nPLANT_OFFICE our office line", null, $main(105)], // C: the colleague line alone, the office line after it
    ['M41', '2026-12-30 17:14:40', 105, 'out', 'DishNet AI', "*Option 1: PLANT_QF*\n- Regulatory Fee — UGX 222,333", null, json_encode(['channel' => 'sales-003', 'own_len' => 0])], // C: the full layout's block alone
    ['M42', '2026-12-30 17:14:45', 105, 'out', 'DishNet AI', OWN42 . "\n\n*Option 1: PLANT_QF2*\n- Regulatory Fee — UGX 222,333", null, json_encode(['channel' => 'sales-003', 'own_len' => strlen(OWN42)])], // C: reply, the amount only in code's part
    ['M43', '2026-12-30 17:14:50', 105, 'out', 'DishNet AI', OWN43 . "\n\n*Option 1: PLANT_QF3*\n- Regulatory Fee — UGX 222,333", null, json_encode(['channel' => 'sales-003', 'own_len' => strlen(OWN43)])], // C: reply, own
    ['M44', '2026-12-30 17:14:55', 105, 'out', 'DishNet AI', 'PLANT_REPEAT Sure. ' . FW_AMT . ' Shall I send a quote?', null, $main(105)], // C: reply, the sentence repeated (not attributable)
    ['M45', '2026-12-30 17:14:58', 105, 'out', 'DishNet AI', OWN45, null, json_encode(['channel' => 'sales-003', 'own_len' => strlen(OWN45)])], // C: reply (own_len decides, though it begins with the colleague line)
];
if ($is('odd')) $msgs[] = ['Mund', 'yesterday PLANT_SENT', 105, 'out', 'DishNet AI', HOLD, null, $main(105)];   // no readable time
if ($is('no-replies')) $msgs = array_values(array_filter($msgs, fn($m) => $m[4] !== 'DishNet AI'));
if ($is('no-c-replies')) $msgs = array_values(array_filter($msgs, fn($m) => !($m[1] >= '2026-12-30 14:56:13' && $m[6] === null && $m[3] === 'out' && $m[4] === 'DishNet AI'
    && ($m[7] === $main($m[2]) || strpos((string)$m[7], 'own_len') !== false))));
$cols = $is('bad-columns') ? 'conversation_id, direction, role, body, agent_name, media_type, sent_at' : 'conversation_id, direction, role, body, agent_name, media_type, metadata, sent_at';
$mq = $pdo->prepare('INSERT INTO wa_messages (' . $cols . ') VALUES (' . ($is('bad-columns') ? '?, ?, ?, ?, ?, ?, ?' : '?, ?, ?, ?, ?, ?, ?, ?') . ')');
foreach ($msgs as [$k, $at, $conv, $dir, $agent, $body, $media, $meta]) {
    $row = [$conv, $dir, $dir === 'in' ? 'customer' : ($agent === 'DishNet AI' ? 'assistant' : 'agent'), $body, $agent, $media];
    if (!$is('bad-columns')) $row[] = $meta;
    $row[] = $at;
    $mq->execute($row);
}
$pdo = null;
