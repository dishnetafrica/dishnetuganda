<?php
/**
 * build.php — the sandbox install for scripts/fee-wording-readings.{sh,php}: a plugin tree (given: git archive of
 * 3767406), its ucrm.json (no pluginDataDir, as on the server), a data folder with kyc_config.json, and a book in WAL
 * mode built with the plugin's own migrations (017 wa_messages, 064 knowledge_items, 070/089 followups) plus the
 * SqliteStore tables the reader reads (kyc_config, kyc_devices, ucrm_catalogue). Every connection is closed at the end,
 * so no -wal or -shm is beside it.
 * Every name, number and text is fictitious; PLANT_* strings and the numbers 07000003xx must never reach the output.
 *
 *   php build.php <plugin folder> <data folder> <fake uCRM base URL> [variant ...]
 * Variants: late (a closing whose thread was stored after it), no-kb (no knowledge_items, no followups tables),
 * gate-off (the quoting organization switched off), no-store (no kyc_config table), devices-broken (no row of the
 * hardware list decodes).
 */
[$P, $D, $URL] = [rtrim($argv[1], '/'), rtrim($argv[2], '/'), rtrim($argv[3], '/')];
$var = array_slice($argv, 4);
$is = fn(string $v) => in_array($v, $var, true);
@mkdir($D, 0755, true);
$w = function (string $f, $v): void { file_put_contents($f, json_encode($v, JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE)); };
$w($P . '/ucrm.json', ['ucrmLocalUrl' => $URL . '/', 'ucrmPublicUrl' => $URL . '/', 'pluginAppKey' => 'PLANT_APPKEY_x9']);
file_put_contents($P . '/.deployed-commit', "3767406\n");
@unlink($D . '/config.json');
const INTERIM = "Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price.";
const OLD_TEXT = 'All prices include all taxes — URA taxes and UCC charges are already in them.';
const OLD_TEXT_SEP = 'All prices include all taxes — URA taxes and UCC charges are already in them. Nothing is added on top.';
const OLD_NOTE_48 = 'The kit price includes all taxes — URA taxes and the UCC registration fee are already in it. Nothing is added on top.';
const OLD_TAX_LINE = 'Kit prices include all taxes — URA taxes and the UCC registration fee are already in them.';
$cfg = ['tenant_profile' => 'uganda', 'currency_code' => 'UGX', 'timezone' => 'Africa/Kampala', 'alert_whatsapp' => 'PLANT_ALERT 0700000301',
        'ai_fact_kit_taxes' => INTERIM, 'ai_fact_prices' => INTERIM, 'connection_quote_tax_line' => INTERIM];
$cfg['ucrm_quote_organization_id'] = $is('gate-off') ? 'off' : '1';   // the Uganda profile names organization 1: "off" is the only way to close the gate
$w($D . '/kyc_config.json', $cfg);

foreach (['', '-wal', '-shm', '-journal'] as $x) @unlink($D . '/plugin.sqlite3' . $x);
$pdo = new PDO('sqlite:' . $D . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
$pdo->exec('PRAGMA journal_mode = WAL');
$mig = ['017_wa_conversation_store'];
if (!$is('no-kb')) $mig = array_merge($mig, ['064_knowledge_base', '070_followups', '089_quote_followups']);
foreach ($mig as $m) $pdo->exec((string)file_get_contents($P . '/migrations/' . $m . '.sql'));
foreach (['kyc_config', 'kyc_devices', 'ucrm_catalogue'] as $t) if ($t !== 'kyc_config' || !$is('no-store')) $pdo->exec("CREATE TABLE [$t] (id INTEGER PRIMARY KEY, data TEXT NOT NULL)");
$put = function (string $t, int $id, $v) use ($pdo): void {
    $pdo->prepare("INSERT INTO [$t] (id, data) VALUES (?, ?)")->execute([$id, is_string($v) ? $v : json_encode($v, JSON_UNESCAPED_UNICODE)]);
};
// the store row: two of the three as the files, the third the old tax line (the screens and the files then differ)
if (!$is('no-store')) $put('kyc_config', 0, ['tenant_profile' => 'uganda', 'ai_fact_kit_taxes' => INTERIM, 'ai_fact_prices' => INTERIM, 'connection_quote_tax_line' => OLD_TAX_LINE, 'alert_whatsapp' => 'PLANT_STOREALERT']);
// the hardware list
if ($is('devices-broken')) { $put('kyc_devices', 1, 'PLANT_BROKEN{'); $put('kyc_devices', 2, 'PLANT_BROKEN2{'); }
else {
    $put('kyc_devices', 1, ['title' => 'Starlink Mini Kit', 'is_active' => true, 'type' => 'starlink', 'sell_price' => 2549117]);
    $put('kyc_devices', 2, ['title' => 'Support Charges', 'is_active' => false, 'sell_price' => 5017771]);
    $put('kyc_devices', 3, ['name' => 'Support Charges', 'sell_price' => 5017771]);   // no is_active: the retailer app counts it
    $put('kyc_devices', 4, ['title' => 'Regulatory Fee', 'is_active' => true, 'imported_from' => 'ucrm-products']);
    $put('kyc_devices', 5, ['title' => 'PLANT_DEVICE', 'is_active' => true, 'description' => 'PLANT_DESC 0700000302']);
    $put('kyc_devices', 6, 'PLANT_BROKEN{');
    $put('kyc_devices', 7, ['title' => 'Support Charges', 'is_active' => null]);   // null: the retailer app counts it too (isset)
}
// the uCRM catalogue: direct mode on, Support Charges kept off the forms, one standard quotation carrying the fee
$put('ucrm_catalogue', 1, ['id' => 1, 'kind' => 'mode', 'on' => true, 'by_id' => 3, 'by_name' => 'PLANT_BYNAME', 'at' => '2026-12-01', 'at_ts' => 1, 'ended_at' => null, 'ended_at_ts' => null]);
$put('ucrm_catalogue', 2, ['id' => 2, 'kind' => 'hidden', 'product_id' => 31, 'product_name' => 'PLANT_HIDDENNAME', 'by_name' => 'PLANT_BYNAME', 'ended_at_ts' => null]);
$put('ucrm_catalogue', 3, ['id' => 3, 'kind' => 'standard', 'title' => 'Residential Standard', 'plan' => ['sp' => 3, 'p' => 6], 'hw' => [['p' => 2, 'q' => 1], ['p' => 30, 'q' => 1]], 'install' => true, 'by_name' => 'PLANT_BYNAME', 'ended_at_ts' => null]);
$put('ucrm_catalogue', 4, ['id' => 4, 'kind' => 'hidden', 'product_id' => 6, 'ended_at_ts' => 5]);   // ended: not in force

if (!$is('no-kb')) {
    // the Knowledge Base: the installed seed as the seeder writes it; one row edited by a person; FEE_REGULATORY absent
    $seed = json_decode((string)file_get_contents($P . '/tools/knowledge_seed.json'), true);
    $ins = $pdo->prepare("INSERT INTO knowledge_items (item_key, kind, title, answer, wa_answer, updated_by) VALUES (?,?,?,?,?, 'seed')");
    foreach ($seed['items'] as $it) $ins->execute([$it['item_key'], $it['kind'] ?? 'fact', $it['title'] ?? $it['item_key'], $it['answer'] ?? '', $it['wa_answer'] ?? '']);
    $pdo->exec("UPDATE knowledge_items SET answer = 'PLANT_KBEDIT the kit, the URA taxes and the plan', updated_by = 'PLANT_STAFFNAME' WHERE item_key = 'TOTAL_TO_GET_CONNECTED'");
    $pdo->exec("UPDATE knowledge_items SET status = 'disabled' WHERE item_key = 'TBC_REGULATORY'");

    // the follow-ups and their threads (conversation c, closed d days ago by actor a with detail t)
    $now = time();
    $at = fn(float $daysAgo) => gmdate('Y-m-d H:i:s', (int)($now - $daysAgo * 86400));
    $fu = $pdo->prepare("INSERT INTO followups (id, conversation_id, channel, phone, opened_at, last_customer_at, due_at, closed_at, close_reason, kind) VALUES (?,?,?,?,?,?,?,?,?, 'enquiry')");
    $ev = $pdo->prepare('INSERT INTO followup_events (followup_id, conversation_id, event, detail, actor, created_at) VALUES (?,?,?,?,?,?)');
    $msg = $pdo->prepare('INSERT INTO wa_messages (conversation_id, direction, role, body, sent_at, created_at) VALUES (?,?,?,?,?,?)');
    $gateText = fn(string $w) => 'escalated — the thread mentions "' . $w . '" — a person must handle this';
    $close = function (int $id, int $c, ?float $daysAgo, string $reason, string $actor, string $detail) use ($fu, $ev, $at): void {
        $closed = $daysAgo === null ? null : $at($daysAgo);
        $fu->execute([$id, $c, 'whatsapp', 'PLANT_PHONE 0700000303', $at(($daysAgo ?? 1) + 3), $at(($daysAgo ?? 1) + 2), $at(($daysAgo ?? 1) + 1), $closed, $daysAgo === null ? null : $reason]);
        if ($daysAgo !== null) {
            $ev->execute([$id, $c, 'evaluated', 'close at escalation — PLANT_EVAL', $actor, $closed]);
            $ev->execute([$id, $c, 'closed', $detail, $actor, $closed]);
        }
    };
    // messages of conversation c, the last one 1 hour before the closing (d days ago); each [direction, body]
    $thread = function (int $c, float $daysAgo, array $msgs) use ($msg, $at): void {
        $n = count($msgs);
        foreach ($msgs as $i => [$dir, $body]) {
            $t = $at($daysAgo + (($n - $i) / 24.0));
            $msg->execute([$c, $dir, $dir === 'in' ? 'customer' : 'assistant', $body, $t, $t]);
        }
    };
    // F1: our old quotation line alone → no longer escalates
    $close(1, 1, 2, 'escalated', 'system', $gateText('ucc'));
    $thread(1, 2, [['in', 'PLANT_HELLO how much is the kit'], ['out', "The Standard kit is UGX 1,744,000.\n" . OLD_TEXT]]);
    // F2: a customer's own "UCC" → still ucc, in a customer's message
    $close(2, 2, 3, 'escalated', 'system', $gateText('ucc'));
    $thread(2, 3, [['out', OLD_TAX_LINE], ['in', 'PLANT_ANGRY I will take this to the UCC']]);
    // F3: the 5.18.48 note and "cancel my" → the word becomes "cancel my"
    $close(3, 3, 4, 'escalated', 'system', $gateText('ucc'));
    $thread(3, 4, [['out', 'PLANT_REPLY ' . OLD_NOTE_48], ['in', 'please cancel my order PLANT_ORDER']]);
    // F4: a form of our sentence the list does not hold → still ucc, only in our own messages
    $close(4, 4, 5, 'escalated', 'system', $gateText('ucc'));
    $thread(4, 5, [['in', 'PLANT_Q price?'], ['out', 'Our prices include the URA and UCC fees PLANT_VARIANT']]);
    // F5: "refund" first, before and after
    $close(5, 5, 6, 'escalated', 'system', $gateText('refund'));
    $thread(5, 6, [['out', OLD_TEXT], ['in', 'I want a refund PLANT_REFUND']]);
    // F6, F7: the assistant's verdict and a staff close — counted, their text never printed
    $close(6, 6, 7, 'escalated', 'ai', 'escalated — PLANT_AIREASON 0700000304');
    $close(7, 7, 8, 'escalated', 'PLANT_STAFF', 'escalated — PLANT_NOTE');
    // F9: outside the 30 days
    $close(9, 9, 40, 'escalated', 'system', $gateText('ucc'));
    $thread(9, 40, [['out', OLD_TEXT]]);
    // F10: actor system, a detail not recognised
    $close(10, 10, 9, 'escalated', 'system', 'escalated — PLANT_ODD');
    // F11: the 27 Sep line in other case and spacing → stripped all the same
    $close(11, 11, 10, 'escalated', 'system', $gateText('ucc'));
    $thread(11, 10, [['out', "ALL PRICES include all taxes —\n  URA taxes and UCC charges are already in them.   Nothing is added on top."]]);
    // F12: the customer forwards our old line → it stays: the strip acts on our own messages only
    $close(12, 12, 11, 'escalated', 'system', $gateText('ucc'));
    $thread(12, 11, [['in', 'PLANT_FWD ' . OLD_TEXT_SEP]]);
    // F13: 65 messages; a customer's "UCC" only in the oldest 5, outside the 60 the gate read → no longer escalates
    $close(13, 13, 12, 'escalated', 'system', $gateText('ucc'));
    $m13 = [];
    for ($i = 0; $i < 5; $i++) $m13[] = ['in', 'PLANT_OLD the UCC'];
    for ($i = 0; $i < 59; $i++) $m13[] = ['in', 'PLANT_CHAT ' . $i];
    $m13[] = ['out', OLD_TEXT];
    $thread(13, 12, $m13);
    // F14: open; F15: closed for another reason — neither counted
    // F16: a staff send stamped by a local clock, after the closing, though stored before it: the gate read it
    $close(16, 16, 13, 'escalated', 'system', $gateText('refund'));
    $c16 = $at(13); $t0 = $at(13 + 2 / 24); $msg->execute([16, 'out', 'assistant', OLD_TEXT, $t0, $t0]);
    $pdo->prepare('INSERT INTO wa_messages (conversation_id, direction, role, body, sent_at, created_at) VALUES (?,?,?,?,?,?)')
        ->execute([16, 'out', 'agent', 'PLANT_MEDIA please ask for a refund', $at(13 - 2 / 24), $at(13 + 1 / 24)]);
    // F17: a message synced a day after the closing, carrying its own earlier time: the gate never read it
    $close(17, 17, 14, 'escalated', 'system', $gateText('ucc'));
    $t0 = $at(14 + 3 / 24); $msg->execute([17, 'out', 'assistant', OLD_TEXT, $t0, $t0]);
    $pdo->prepare('INSERT INTO wa_messages (conversation_id, direction, role, body, sent_at, created_at) VALUES (?,?,?,?,?,?)')
        ->execute([17, 'in', 'customer', 'PLANT_SYNC please cancel my plan', $at(14 + 2 / 24), $at(13)]);
    $close(14, 14, null, '', 'system', '');
    $close(15, 15, 2, 'replied', 'system', 'replied — PLANT_REPLIED');
    if ($is('late')) {   // F8: the thread was stored after the closing (its sent_at later): the gate's reading cannot be rebuilt
        $close(8, 8, 5, 'escalated', 'system', $gateText('ucc'));
        $t = $at(4); $msg->execute([8, 'in', 'customer', 'PLANT_LATE the UCC', $t, $t]);
    }
}
unset($put, $ins, $fu, $ev, $msg, $close, $thread);   // the closures hold the connection too: all must go for it to close
$pdo = null;
clearstatcache();
foreach (['-wal', '-shm'] as $x) if (is_file($D . '/plugin.sqlite3' . $x)) { fwrite(STDERR, "build.php: plugin.sqlite3$x left behind\n"); exit(1); }
