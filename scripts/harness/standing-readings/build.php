<?php
/**
 * build.php — the sandbox install for scripts/standing-readings.{sh,php}: a plugin tree (given: git archive of 3dceff8),
 * its ucrm.json (no pluginDataDir, as on the server; its URL the harness's fake uCRM, fake-ucrm.php), a data folder with
 * kyc_config.json, a book in WAL mode built with the plugin's own migrations (017 the chats, 054 + 074 the client index,
 * 087 the channel registry with its three department rows), and the fake uCRM's clients (written to <fixtures>).
 * Every connection is closed at the end, so no -wal or -shm is beside it. Every name, number and text is fictitious:
 * PLANT_* strings and the numbers 0700000400-0700000499 (and their 256… forms) must never reach the output.
 *
 *   php build.php <plugin folder> <data folder> <fake uCRM URL> <fixtures file> [variant ...]
 * Variants: u-on (customer_standing_enabled 1), e-on (existing_customer_enabled 1), override (override mode with custom
 * text), shopbot (shopbot_ai_url set), registry-off (multi_number_channels_enabled off), no-index (no client_search_index
 * table), no-channels (the registry on, no wa_channels table), short (a number too short to look up), quiet (no message
 * from a customer in the period), south (the South Sudan profile), down (uCRM answers 500 to everything), bad-key (the
 * fake uCRM expects another key: every request answered 401), fails (uCRM fails the number search, one client's record
 * and another's services), closed (ucrm.json names a port nothing listens on), slow (uCRM takes a second a request),
 * bigid (an index row whose id is too long for the reader's allowed paths), ai-off (ai_enabled off), support-empty (no
 * service line on any support chat), svc-bad (every services answer malformed), phone-fail (uCRM fails only the phone
 * filter, and its search finds the client), html (one client's record answered 200 with an HTML page), gone (an index
 * row for a client uCRM no longer has: 404), support-bad (every support client's services answer malformed), noid (one
 * record answered 200 with a JSON object that has no id), twin (an index client whose number shares its last nine
 * digits with n410's under another country code, writing just after it), support-mixed (two support clients read with
 * no service, and n408's malformed answer kept), svc405 (every clients/{id}/services GET answers 405), unfiltered
 * (the services list ignores clientId), coll-fail (the services list answers 500), svc405some (svc405, but 6001's
 * answers), svc405mix (svc405, but 6007's answers 500), svc-html (every clients/{id}/services answers 200 with an HTML
 * page), coll-one500 (the services list answers 500 for 6001 only), coll-empty (the services list answers [] for every
 * client), coll-obj (the services list answers a JSON object), coll-noclient (its rows carry no clientId), coll-strid
 * (its rows carry clientId as a string), coll-differ (it leaves out 6003's code-5 row), bigpage (it gives 6001 99 more
 * rows, ended: a full page of 100), sales-paused (every sales line paused: no sales chat read), coll-keyed (the services
 * list answers an object of well-formed rows keyed by their id), svc500 (every clients/{id}/services GET answers 500),
 * sales-bad (every client on sales answered malformed by both paths: no sales chat's services taken by the strict read;
 * support's 6006 and 6014 still read), support-paused (every support line paused: no support chat read), coll-status
 * (the services list gives 6001's one service code 3 where clients/{id}/services gives 1: the same ids, another code),
 * sales500 (every sales client's clients/{id}/services answers 500; the services list still answers), sales500but8 (the
 * same but 6008's, whose answer the strict read refuses).
 * Each planted row says, beside it, what the reader must make of it; the harness's expected lines are counted from these
 * comments by hand, never from the reader's output.
 */
[$P, $D, $URL, $FX] = [rtrim($argv[1], '/'), rtrim($argv[2], '/'), rtrim($argv[3], '/'), $argv[4]];
$var = array_slice($argv, 5);
$is = fn(string $v) => in_array($v, $var, true);
@mkdir($D, 0755, true);
$w = function (string $f, $v): void { file_put_contents($f, json_encode($v, JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE)); };
if ($is('closed')) $URL = 'http://127.0.0.1:1';   // nothing listens there: every request finds no connection
$w($P . '/ucrm.json', ['ucrmLocalUrl' => $URL . '/', 'ucrmPublicUrl' => $URL . '/', 'pluginAppKey' => 'PLANT_APPKEY_s7']);
file_put_contents($P . '/.deployed-commit', "3dceff8\n");
@unlink($D . '/config.json');
$cfg = ['tenant_profile' => $is('south') ? 'south-sudan' : 'uganda', 'currency_code' => $is('south') ? 'SSP' : 'UGX',
        'timezone' => 'Africa/Kampala', 'alert_whatsapp' => 'PLANT_ALERT 0700000499',
        'multi_number_channels_enabled' => $is('registry-off') ? false : true,
        'claude_api_key' => 'PLANT_CLAUDE_KEY', 'ai_provider' => 'claude', 'ai_enabled' => !$is('ai-off')];
if ($is('u-on')) $cfg['customer_standing_enabled'] = '1';
if ($is('e-on')) $cfg['existing_customer_enabled'] = '1';
if ($is('override')) { $cfg['bot_instructions_mode'] = 'override'; $cfg['bot_custom_instructions'] = 'PLANT_CUSTOM be brief.'; }
if ($is('shopbot')) $cfg['shopbot_ai_url'] = 'http://PLANT_SHOP.invalid/ask';
$w($D . '/kyc_config.json', $cfg);

foreach (['', '-wal', '-shm', '-journal'] as $x) @unlink($D . '/plugin.sqlite3' . $x);
$pdo = new PDO('sqlite:' . $D . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
$pdo->exec('PRAGMA journal_mode = WAL');
$pdo->exec((string)file_get_contents($P . '/migrations/017_wa_conversation_store.sql'));
if (!$is('no-index')) {
    $pdo->exec((string)file_get_contents($P . '/migrations/054_sqlite_state_tables.sql'));
    $pdo->exec((string)file_get_contents($P . '/migrations/074_client_search_index_flags.sql'));
}
if (!$is('no-channels')) {
    $pdo->exec((string)file_get_contents($P . '/migrations/087_wa_channels.sql'));   // seeds sales, support and account
    $ch = $pdo->prepare("INSERT INTO wa_channels (channel_id, evo_instance, display_name, role, owner_type, owner_staff_id, ai_enabled, status) VALUES (?, ?, ?, ?, ?, ?, ?, ?)");
    $ch->execute(['sales-001', 'PLANT_INST_1', 'PLANT_LINE_1', 'sales', 'staff', 11, 1, 'active']);     // a salesperson's line: sales
    $ch->execute(['sales-003', 'PLANT_INST_3', 'PLANT_LINE_3', 'sales', 'staff', 13, 1, 'active']);     // a salesperson's line: sales
    $ch->execute(['sales-009', 'PLANT_INST_9', 'PLANT_LINE_9', 'sales', 'staff', 19, 1, 'paused']);     // paused: set apart
    $ch->execute(['support-002', 'PLANT_INST_S2', 'PLANT_LINE_S2', 'support', 'department', null, 0, 'active']);   // the assistant off: set apart
    if ($is('sales-paused')) $pdo->exec("UPDATE wa_channels SET status = 'paused' WHERE role = 'sales'");   // no sales chat is read
    if ($is('support-paused')) $pdo->exec("UPDATE wa_channels SET status = 'paused' WHERE role = 'support'");   // no support chat is read
}
// the assistant-off list (migration 092): n422 on it, active
$pdo->exec((string)file_get_contents($P . '/migrations/092_wa_no_ai.sql'));
$pdo->exec("INSERT INTO wa_no_ai (phone, reason, added_by, active) VALUES ('256700000422', 'PLANT_REASON', 'PLANT_BY', 1)");
// the staff (the store's retailers table, id + JSON): n423 an active support colleague
$pdo->exec('CREATE TABLE retailers (id INTEGER PRIMARY KEY, data TEXT NOT NULL)');
$pdo->prepare('INSERT INTO retailers (id, data) VALUES (31, ?)')->execute([json_encode(['id' => 31, 'name' => 'PLANT_STAFF', 'phone' => '0700000423', 'role' => 'support', 'is_active' => 1])]);

// ── uCRM's clients (the fake uCRM serves them) ────────────────────────────────────────────────────────────────────────
// id => [isLead, clientType, the contact's phone, services (status codes, or 'fail' = HTTP 500, 'bad' = a malformed
// answer), the full record fails?]. Names PLANT_NAME_<id>; services PLANT_SVC_<id>_<n>.
$clients = [
    6001 => [false, 2, '0700000401', [1], false],          // existing: sales and support (n401)
    6002 => [false, 1, '0700000402', [1], false],          // existing, clientType 1: "Prospect" before (F-D) — sales-001 (n402)
    6003 => [false, 2, '0700000403', [2, 5], false],       // former — sales (n403)
    6004 => [true, 1, '+256700000404', [], false],         // lead, NOT in the index: found through uCRM — sales-003 (n404)
    6005 => [false, 2, '0700000405', [], false],           // registered — sales (n405)
    6006 => [false, 2, '0700000406', [6], false],          // other (code 6, with an end date) — support (n406)
    6007 => [false, 2, '0700000407', $is('fails') ? 'fail' : [1, 2], false],   // existing (fails: services HTTP 500, not judged) — sales (n407)
    6008 => [false, 2, '0700000408', 'bad', false],        // services malformed (status "1"): unknown — sales (n408)
    6009 => [false, 2, '0700000412', [3], false],          // existing, suspended — sales (n412)
    6010 => [false, 2, '0700000409', [1], false],          // n409 shares its last 9 digits with 6011: several clients
    6011 => [false, 2, '0700000409', [1], false],
    6012 => [true, 2, '0700000419', [], $is('fails')],     // lead (fails: its record HTTP 500, not judged) — sales (n419)
    6013 => [false, 2, '0700000420', [1], false],          // existing, on the accounts number: unknown there — account (n420)
    6014 => [false, 1, '0700000421', $is('support-empty') ? [] : [1], false],   // existing, clientType 1: "Prospect" before (F-D) — support (n421)
];
if ($is('twin')) $clients[6015] = [false, 2, '+211700000410', [1], false];   // in the index; n410's last nine digits, another country
if ($is('support-empty') || $is('support-mixed')) $clients[6006][3] = [];
if ($is('support-mixed')) $clients[6014][3] = [];
if ($is('svc-bad')) foreach ($clients as $k => $v) $clients[$k][3] = 'bad';   // every services answer malformed
if ($is('support-bad')) { $clients[6006][3] = 'bad'; $clients[6014][3] = 'bad'; }   // with n408's: every support answer malformed
if ($is('sales-bad')) foreach ([6001, 6002, 6003, 6004, 6005, 6007, 6009, 6012] as $k) $clients[$k][3] = 'bad';   // with 6008's: every sales client
$fx = ['key' => $is('bad-key') ? 'PLANT_OTHER_KEY' : 'PLANT_APPKEY_s7', 'down' => $is('down'), 'list_fail' => $is('fails'),
       'phone_fail' => $is('phone-fail'), 'search_matches' => $is('phone-fail'), 'slow' => $is('slow') ? 1 : 0, 'clients' => [],
       'svc405' => $is('svc405') || $is('svc405some') || $is('svc405mix'), 'svc405_except' => $is('svc405some') ? 6001 : 0,
       'svc500_for' => $is('svc405mix') ? 6007 : 0, 'svc_html' => $is('svc-html'), 'unfiltered' => $is('unfiltered'),
       'coll_fail' => $is('coll-fail'), 'coll_fail_for' => $is('coll-one500') ? 6001 : 0, 'coll_empty' => $is('coll-empty'),
       'coll_obj' => $is('coll-obj'), 'coll_noclient' => $is('coll-noclient'), 'coll_strid' => $is('coll-strid'),
       'coll_omit' => $is('coll-differ') ? 6003 : 0, 'coll_big' => $is('bigpage') ? 6001 : 0, 'coll_keyed' => $is('coll-keyed'),
       'svc500_all' => $is('svc500'), 'coll_status' => $is('coll-status') ? 6001 : 0,
       'svc500_ids' => $is('sales500') ? [6001, 6002, 6003, 6004, 6005, 6007, 6008, 6009, 6012]
                     : ($is('sales500but8') ? [6001, 6002, 6003, 6004, 6005, 6007, 6009, 6012] : [])];
foreach ($clients as $id => [$lead, $type, $phone, $svc, $recFails]) {
    $rows = null;
    if (is_array($svc)) {
        $rows = [];
        foreach ($svc as $n => $s) $rows[] = ['id' => $id * 10 + $n, 'clientId' => $id, 'name' => 'PLANT_SVC_' . $id . '_' . $n, 'servicePlanName' => 'PLANT_PLAN',
                                             'status' => $s] + ($s === 6 ? ['activeTo' => '2027-02-01T00:00:00+0300'] : []);
    } elseif ($svc === 'bad') $rows = [['id' => $id * 10, 'clientId' => $id, 'name' => 'PLANT_SVC_' . $id, 'status' => '1']];
    $fx['clients'][$id] = ['record' => ['id' => $id, 'firstName' => 'PLANT_NAME_' . $id, 'lastName' => 'PLANT_LAST', 'isLead' => $lead,
                                        'clientType' => $type, 'accountBalance' => 0, 'contacts' => [['phone' => $phone, 'email' => 'plant' . $id . '@example.invalid']]],
                           'record_fails' => $recFails, 'record_html' => $is('html') && $id === 6002, 'services' => $rows, 'services_fail' => $svc === 'fail'];
    if ($is('noid') && $id === 6005) unset($fx['clients'][$id]['record']['id']);   // a record with no id: the worker could not identify it
}
$w($FX, $fx);

// ── the client index (as cron_sync writes it): every client but 6004; 6012's row carries is_lead = 1 ─────────────────
if (!$is('no-index')) {
    $ix = $pdo->prepare('INSERT INTO client_search_index (id, name, phone, phone_norm, service, email, is_lead, is_archived, is_active, client_type) VALUES (?, ?, ?, ?, ?, ?, ?, 0, 1, ?)');
    foreach ($clients as $id => [$lead, $type, $phone]) {
        if ($id === 6004) continue;
        $ix->execute([$id, 'PLANT_NAME_' . $id, $phone, preg_replace('/\D/', '', $phone), '', '', $lead ? 1 : 0, $type]);
    }
    // bigid: a row whose id has 11 digits — its record's path is not one the reader allows
    if ($is('bigid')) $ix->execute([12345678901, 'PLANT_NAME_BIG', '0700000427', '0700000427', '', '', 0, 2]);
    // gone: a client the index still holds and uCRM no longer has (its record and services answer 404)
    if ($is('gone')) $ix->execute([6099, 'PLANT_NAME_GONE', '0700000430', '0700000430', '', '', 0, 2]);
}

// ── the chats: [conversation id, phone, line, [minutes ago of each message IN], [minutes ago of each message OUT],
// the body of each message IN (default PLANT_MSG_IN_<id>)] ──
// "Now" is the build's; S1 reads 14 days (20160 minutes). The most recent first: the order --numbers takes them in.
$chats = [
    [201, '256700000401', 'sales',       [30],       [29]],   // n401 sales — one client (6001)
    [202, '256700000401', 'support',     [3000],     []],     // n401 support — the same number, its second line
    [203, '256700000402', 'sales-001',   [60],       []],     // n402 — sales (a salesperson's line)
    [204, '256700000403', 'sales',       [90],       []],     // n403 — former
    [205, '256700000404', 'sales-003',   [120],      []],     // n404 — through uCRM (not in the index)
    [206, '256700000405', 'sales',       [150],      []],     // n405 — registered
    [207, '256700000406', 'support',     [180],      []],     // n406 — other
    [208, '256700000407', 'sales',       [210],      []],     // n407 — services fail
    [209, '256700000408', 'sales',       [240],      []],     // n408 — services malformed
    [210, '256700000409', 'sales',       [270],      []],     // n409 — several clients
    [211, '256700000410', 'sales',       [300],      []],     // n410 — no client (uCRM asked twice: phone, then search)
    [212, '256700000412', 'sales',       [330],      []],     // n412 — suspended: existing
    [213, '256700000413', 'web',         [360],      []],     // the website chat: not a WhatsApp role
    [214, '256700000414', 'sales-009',   [390],      []],     // a paused line: set apart
    [215, '256700000416', 'support-002', [420],      []],     // the assistant off on that line: set apart
    [216, '256700000417', 'sales',       [20300],    []],     // only before the period (14 days and 140 minutes): not read
    [217, '256700000418', 'sales',       [],         [500]],  // only messages OUT: not read
    [218, '256700000419', 'sales',       [450],      []],     // n419 — the full record fails; the index's lead flag
    [219, '256700000420', 'account',     [480, 9000], []],    // n420 — on the accounts number
    [221, '256700000421', 'support',     [540],      []],     // n421 — support, F-D there
    [222, '256700000408', 'support',     [600],      []],     // n408 — support, a malformed services answer
    [223, '256700000422', 'sales',       [550],      []],     // on the assistant-off list: set apart
    [224, '256700000423', 'sales',       [560],      []],     // a staff member's number: set apart
    [225, '256700000424', 'sales',       [570],      [], '[IMAGE]'],   // a photo only: set apart
    [226, '256700000425', 'sales',       [580],      [], '[voice message, transcribed] PLANT_VOICE'],   // a voice note answered: kept — no client
    [229, '256700000429', 'sales',       [575],      [], '[AUDIO]'],   // a voice note never answered: set apart
    [227, '256700000426', 'PLANT_CHAN x', [590],     []],     // a line id out of shape: "other", never printed
];
if ($is('short')) $chats[] = [220, '070012', 'sales', [10], []];   // too short to look up: the most recent of all
if ($is('bigid')) $chats[] = [228, '256700000427', 'sales', [20], []];   // the 11-digit id's number
if ($is('gone')) $chats[] = [230, '256700000430', 'sales', [25], []];    // the client uCRM no longer has
if ($is('twin')) $chats[] = [231, '211700000410', 'sales', [305], []];   // the twin, just after n410: from the index, never a failed look-up
if ($is('support-bad') || $is('support-mixed')) $chats = array_values(array_filter($chats, fn($c) => $c[0] !== 202));
if ($is('support-empty')) $chats = array_values(array_filter($chats, fn($c) => !in_array($c[0], [202, 222], true)));
$cq = $pdo->prepare('INSERT INTO wa_conversations (id, phone, channel, display_name) VALUES (?, ?, ?, ?)');
$mq = $pdo->prepare('INSERT INTO wa_messages (conversation_id, direction, role, body, agent_name, sent_at, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)');
$now = time();
foreach ($chats as $chat) {
    [$id, $ph, $line, $in, $out] = $chat; $body = $chat[5] ?? ('PLANT_MSG_IN_' . $id);
    $cq->execute([$id, $ph, $line, 'PLANT_NAME_C' . $id]);
    if ($is('quiet')) $in = array_map(fn($m) => $m + 30000, $in);   // every message from a customer before the period
    foreach ($in as $m)  { $t = gmdate('Y-m-d H:i:s', $now - $m * 60); $mq->execute([$id, 'in', 'customer', $body, null, $t, $t]); }
    foreach ($out as $m) { $t = gmdate('Y-m-d H:i:s', $now - $m * 60); $mq->execute([$id, 'out', 'bot', 'PLANT_MSG_OUT_' . $id, 'DishNet AI', $t, $t]); }
}
$pdo->exec('PRAGMA wal_checkpoint(TRUNCATE)');
$pdo = null;
