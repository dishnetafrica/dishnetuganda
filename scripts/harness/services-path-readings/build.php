<?php
/**
 * build.php — the sandbox install for scripts/services-path-readings.{sh,php}: a plugin tree (given: git archive of
 * 3dceff8), its ucrm.json (no pluginDataDir, as on the server; its URL the harness's fake uCRM, fake-ucrm.php), a data
 * folder with kyc_config.json (the settings PluginConfig reads), a book in WAL mode built with the plugin's own
 * migrations (017 the chats, 054 + 074 the client index) plus the store's kyc_config table (the book's own settings, row
 * 0) and kyc_applications (id + JSON), and the fake uCRM's clients and services (written to <fixtures>). Every
 * connection is closed at the end, so no -wal or -shm is beside it. Every name, number and text is fictitious: PLANT_*
 * strings, the numbers 07000004xx (and their 2567000004xx forms), the client ids 6001-6013 and 6099, the service ids
 * 60010-60130 and the application ids 4101-4111 must never reach the log.
 *
 *   php build.php <plugin folder> <data folder> <fake uCRM URL> <fixtures file> [variant ...]
 * Variants — the settings: u-on, e-on (Parts U and E on), shadow-on (ai_shadow_compare), tok (ai_tools_token set),
 * tok-empty (set to spaces), south (the South Sudan profile), v-on (winback_ended_enabled "yes" in the book), ia-on
 * (install_auth_enabled "on" in the book), s6-on (the book's crm_base_url + crm_api_key: S6's client built), s6-ucrm (the
 * book's ucrm_base_url + ucrm_api_key: built), s6-words (each of the four keys in another shape: not built), manual
 * (crm_base_url + crm_auth_token in the settings file: the manual configuration, its token the fake's key), no-ucrm
 * (ucrm.json names no URL and no key), closed (ucrm.json names a port nothing listens on), no-kyc-table (no kyc_config
 * table in the book).
 * The applications: apps-none (none cancelled with End service or Suspend only), no-apps-table, apps-empty (the table,
 * no row), apps-many (600 more cancellations, all for 6001, a month earlier: past the 500).
 * The index: bigid (a client whose id has 11 digits, and a chat from its number).
 * The chats: many (95 more numbers, each writing in two days ago, none a client: 104 numbers in all), quiet (every
 * message from a customer before the period).
 * uCRM (fake-ucrm.php): percli (clients/{id}/services answers each client's rows, as on South Sudan), percli-differ
 * (and gives 6002's second row code 3), a500 (the filtered path answers 500 for 6001), unfiltered (the filtered path
 * ignores clientId), c500 ((c) for 6001 at code 9 answers 500), strstatus (the filtered path gives 6002's rows status "1"), empty-all (the filtered path answers []
 * for every client), bigpage (the filtered path gives 6001 99 more rows: a full page of 100), omit (the filtered path
 * leaves out 6002's code-2 row), c-ignored (clientId + statuses[] ignores statuses[]), d-honour (status[]=1 honoured;
 * by default ignored), d-empty (status[]=1 answers []), hidden5 / hidden3 (the full list leaves out every code-5 / code-3
 * row; asked by code, uCRM gives them), probe-ignored (statuses[]=k&limit=1 ignores statuses[]), bigb (600 more services
 * on the full list, for clients 770001-770600: two pages), b-repeat (the offset ignored), b-endless (every page full),
 * b-fail (the full list answers 500), cl-fail (the client list answers 500), leadlive (6005, uCRM's lead, holds a live
 * service), noleads (no client has isLead true), down (every request 500), slow (a second a request), bad-key; nolive
 * (every service at code 1 or 3 put at code 2: no live service anywhere), x0 (6012 holds a code-0 service), lead3 (6005,
 * the lead, holds a code-3 service), omit5both (the filtered path AND the full list leave out every code-5 row; asked by
 * client and code, uCRM gives it), hidden0str (the full list leaves out code 0; asked by code, the row's clientId is a
 * string), probe500k3 (asked by code, code 3 answers 500), probe-empty3 (asked by code, code 3 answers []), bomit6001
 * (the full list leaves out 6001's code-1 row, the code still shown by others), rec500 / rec404 (6002's record answers
 * 500 / 404).
 * The lines (apart): the channel registry on (multi_number_channels_enabled, migration 087 with its three department
 * rows, plus sales-7 paused), the assistant-off list (092) holding n422, an active support colleague's number n423 in
 * the staff table, and six more chats: n415 on the accounts line, n422, n423, n424 (a photo only), n425 on sales-7, n426
 * on a line that is not a WhatsApp role — none of them a client, and none looked up. nochat404: no chat from n404.
 * Round 2: aioff (sales-7 active with the assistant off: still set apart), regoff (with apart: the registry's flag off,
 * its table there: no line set apart by it), salespaused (with apart: the 'sales' department row paused), nochat405 (no
 * chat from n405), lead2 (6012's record isLead true: a second lead, with no service); and fake-ucrm.php's recnojson,
 * recnoid, c500k1, aomit6001, bstrlead, bigcl, cl2fail, clodd (named there).
 * Round 3: nine (client 6013, in the index, code 1, and a chat whose number has 9 digits: looked up, one client),
 * shortnum (a chat whose number has 7 digits: too short to look up), nochattables (no wa_messages table: the sample
 * NOT READ), nosvc (no client holds a service), appsbad (every kyc_applications row's data not JSON), appsbad1 (4110's
 * alone, not a cancellation); and fake-ucrm.php's cempty5, probe-empty5, crefk1, d500, dref, dsi (named there).
 * Round 4: c4 (6001 holds a code-4 service too), arclead (client 6014, uCRM's lead, archived: out of the client list and
 * the index, no chat; it holds a live service, code 1); and fake-ucrm.php's anc, p2nc, p2ncall, altpc, phone500,
 * search500, phonenojson, bnojson, bobject, probeobj, probestr3, cempty1, dupb, code10, codes11, bbigid, arc404 (named
 * there).
 * Round 10: six5 (6006's service at code 5, not 6: with nolive, no client holds a service at a code other than 2 or 5,
 * so every cancellation reads none live), endx6 (4108's action End service: its client's only service, at code 6, is
 * neither live nor ended: not ended).
 * Round 11: ne572 (6012, with no chat, holds three services at codes 5, 7 and 2, in that order, and application 4111
 * cancels it with End service in 2026-11, beside 4103 (still live) and 4107 (none live): only the middle row, at code
 * 7, is neither live nor ended, so 6012 reads not ended; a test of the first row alone, of the last alone, or one that
 * needs every row at such a code, reads none live).
 * Round 16: no3 (6004's code-3 service at code 4: no service at code 3 anywhere), no7 (6008's at code 1 alone: none
 * at code 7 anywhere); and fake-ucrm.php's r400k9, p400k9, c400k9, r400k3, r400k7, probe500k8, c500k6, a9, b9 (named
 * there).
 * Round 17: only10 (every service at code 10: the full list shows no code 0-9, so the probe form's control has none to
 * be asked at), keep1 (with only10, 6001's service stays at code 1); and fake-ucrm.php's c500k0, probe-other3, cign9
 * (named there). Round 18: fake-ucrm.php's probe-empty1 (named there). Round 21: fake-ucrm.php's ctlout1 and cign5
 * (named there). Round 22: fake-ucrm.php's ctlnoid1, ctlstrid1, ctlfresh1, ctlcross1, ctlout2 and cignlead (named
 * there). Round 23: fake-ucrm.php's cignlead4, cref4lead, dreflead, dsilead, pf0lead, probeobj0, ctl2lead, ctlobj2
 * and ctl500k2 (named there).
 * The harness's expected lines are counted from the comments here by hand, never from the reader's output.
 */
[$P, $D, $URL, $FX] = [rtrim($argv[1], '/'), rtrim($argv[2], '/'), rtrim($argv[3], '/'), $argv[4]];
$var = array_slice($argv, 5);
$is = fn(string $v) => in_array($v, $var, true);
@mkdir($D, 0755, true);
$w = function (string $f, $v): void { file_put_contents($f, json_encode($v, JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE)); };
if ($is('closed')) $URL = 'http://127.0.0.1:1';   // nothing listens there: every request finds no connection
$w($P . '/ucrm.json', $is('no-ucrm') ? ['pluginAppKey' => ''] : ['ucrmLocalUrl' => $URL . '/', 'ucrmPublicUrl' => $URL . '/', 'pluginAppKey' => 'PLANT_APPKEY_p3']);
file_put_contents($P . '/.deployed-commit', "3dceff8\n");
@unlink($D . '/config.json');
// the settings file (PluginConfig): the worker's and the cron's
$cfg = ['tenant_profile' => $is('south') ? 'south-sudan' : 'uganda', 'currency_code' => $is('south') ? 'SSP' : 'UGX',
        'timezone' => 'Africa/Kampala', 'alert_whatsapp' => 'PLANT_ALERT 0700000499', 'ai_enabled' => true];
if ($is('u-on')) $cfg['customer_standing_enabled'] = '1';
if ($is('e-on')) $cfg['existing_customer_enabled'] = '1';
if ($is('shadow-on')) $cfg['ai_shadow_compare'] = '1';
if ($is('tok')) $cfg['ai_tools_token'] = 'PLANT_TOOLS_TOKEN';
if ($is('tok-empty')) $cfg['ai_tools_token'] = '   ';
if ($is('manual')) { $cfg['crm_base_url'] = $URL . '/api/v2.1'; $cfg['crm_auth_token'] = 'PLANT_APPKEY_p3'; }
if ($is('apart') && !$is('regoff')) $cfg['multi_number_channels_enabled'] = true;   // regoff: the registry off, its table there
$w($D . '/kyc_config.json', $cfg);

foreach (['', '-wal', '-shm', '-journal'] as $x) @unlink($D . '/plugin.sqlite3' . $x);
$pdo = new PDO('sqlite:' . $D . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
$pdo->exec('PRAGMA journal_mode = WAL');
$pdo->exec((string)file_get_contents($P . '/migrations/017_wa_conversation_store.sql'));
$pdo->exec((string)file_get_contents($P . '/migrations/054_sqlite_state_tables.sql'));
$pdo->exec((string)file_get_contents($P . '/migrations/074_client_search_index_flags.sql'));
if ($is('apart')) {
    $pdo->exec((string)file_get_contents($P . '/migrations/087_wa_channels.sql'));   // seeds sales, support and account
    $pdo->prepare("INSERT INTO wa_channels (channel_id, evo_instance, display_name, role, owner_type, ai_enabled, status) VALUES (?, ?, ?, ?, ?, ?, ?)")
        ->execute(['sales-7', 'PLANT_INST_7', 'PLANT_LINE_7', 'sales', 'department', $is('aioff') ? 0 : 1, $is('aioff') ? 'active' : 'paused']);   // paused (aioff: active, the assistant off): set apart
    if ($is('salespaused')) $pdo->exec("UPDATE wa_channels SET status = 'paused' WHERE channel_id = 'sales'");
    $pdo->exec((string)file_get_contents($P . '/migrations/092_wa_no_ai.sql'));
    $pdo->exec("INSERT INTO wa_no_ai (phone, reason, added_by, active) VALUES ('256700000422', 'PLANT_REASON', 'PLANT_BY', 1)");
    $pdo->exec('CREATE TABLE retailers (id INTEGER PRIMARY KEY, data TEXT NOT NULL)');
    $pdo->prepare('INSERT INTO retailers (id, data) VALUES (31, ?)')->execute([json_encode(['id' => 31, 'name' => 'PLANT_STAFF', 'phone' => '0700000423', 'role' => 'support', 'is_active' => 1])]);
}

// ── the book's own settings (SqliteStore's flat kyc_config: row 0's JSON): the screens', the webhooks', S6's ─────────
$book = ['tenant_profile' => $is('south') ? 'south-sudan' : 'uganda', 'currency_code' => $is('south') ? 'SSP' : 'UGX', 'bank_name' => 'PLANT_BANK'];
if ($is('v-on')) $book['winback_ended_enabled'] = 'yes';
if ($is('ia-on')) $book['install_auth_enabled'] = 'on';
if ($is('s6-on')) { $book['crm_base_url'] = 'http://PLANT_CRM.invalid/api/v1.0'; $book['crm_api_key'] = 'PLANT_CRM_KEY'; }
if ($is('s6-ucrm')) { $book['ucrm_base_url'] = 'http://PLANT_UCRM.invalid/api/v1.0'; $book['ucrm_api_key'] = 'PLANT_UCRM_KEY'; }
// s6-words: crm_base_url empty after trim, ucrm_base_url null, crm_api_key not a string, ucrm_api_key "0" after trim
if ($is('s6-words')) { $book['crm_base_url'] = '   '; $book['ucrm_base_url'] = null; $book['crm_api_key'] = 4242; $book['ucrm_api_key'] = ' 0 '; }
if (!$is('no-kyc-table')) {
    $pdo->exec('CREATE TABLE kyc_config (id INTEGER PRIMARY KEY, data TEXT NOT NULL)');
    $pdo->prepare('INSERT INTO kyc_config (id, data) VALUES (0, ?)')->execute([json_encode($book)]);
}

// ── uCRM's clients: id => [isLead (null: absent), the contact's phone, services' status codes, in the index] ───────
// Names PLANT_NAME_<id>; services <id>*10+n, named PLANT_SVC_<id>_<n>.
$clients = [
    6001 => [false, '0700000401', [1], true],          // chat n401
    6002 => [false, '0700000402', [1, 2], true],       // chat n402
    6003 => [false, '0700000403', [2, 5], true],       // chat n403: former
    6004 => [false, '+256700000404', [3], false],      // chat n404, NOT in the index: found through uCRM's phone filter
    6005 => [true, '0700000405', $is('leadlive') ? [1] : [], true],   // chat n405: uCRM's lead, no service (leadlive: a live one)
    6006 => [false, '0700000406', [6], true],          // chat n406
    6007 => [false, '0700000407', [4], true],          // no chat: sampled from the full list (code 4)
    6008 => [false, '0700000408', [7, 1], true],       // no chat: sampled from the full list (code 1)
    6009 => [false, '0700000409', [1], true],          // n409 shares its last nine digits with 6010: several clients;
    6010 => [false, '0700000409', [1], true],          //   both sampled from the full list (code 1)
    6011 => [false, '0700000411', [1], true],          // chat n411
    6012 => [null, '0700000412', [], true],            // no chat; its record has no isLead at all
];
if ($is('nine')) $clients[6013] = [false, '0700000416', [1], true];   // a chat from its number, with 9 digits (n416 below)
if ($is('nosvc')) foreach ($clients as $i => $c) $clients[$i][2] = [];
if ($is('noleads')) $clients[6005][0] = false;
if ($is('nolive')) foreach ($clients as $i => $c) $clients[$i][2] = array_map(fn($k) => in_array($k, [1, 3], true) ? 2 : $k, $c[2]);
if ($is('six5')) $clients[6006][2] = [5];
if ($is('x0')) $clients[6012][2] = [0];
if ($is('ne572')) $clients[6012][2] = [5, 7, 2];   // services 60120 (5), 60121 (7), 60122 (2): not ended, by the middle one
if ($is('lead3')) $clients[6005][2] = [3];
if ($is('lead2')) $clients[6012][0] = true;
if ($is('c4')) $clients[6001][2] = [1, 4];
if ($is('no3')) $clients[6004][2] = [4];      // round 16: no service at code 3 anywhere (6004's is at 4)
if ($is('no7')) $clients[6008][2] = [1];      // round 16: no service at code 7 anywhere (6008's is at 1 alone)
if ($is('only10')) foreach ($clients as $i => $c) $clients[$i][2] = array_map(fn($k) => 10, $c[2]);   // round 17: at 10
if ($is('keep1')) $clients[6001][2] = [1];    // round 17: with only10, 6001's service at code 1 still
if ($is('arclead')) $clients[6014] = [true, '0700000417', [1], false];   // archived: left out of the client list
$fx = ['key' => $is('bad-key') ? 'PLANT_OTHER_KEY' : 'PLANT_APPKEY_p3', 'clients' => []];
foreach (['percli', 'percli-differ', 'a500', 'c500', 'unfiltered', 'strstatus', 'empty-all', 'bigpage', 'omit', 'c-ignored', 'd-honour', 'd-empty',
          'hidden5', 'hidden3', 'probe-ignored', 'bigb', 'b-repeat', 'b-endless', 'b-fail', 'cl-fail', 'down', 'slow',
          'omit5both', 'hidden0str', 'probe500k3', 'probe-empty3', 'bomit6001', 'rec500', 'rec404',
          'recnojson', 'recnoid', 'c500k1', 'aomit6001', 'bstrlead', 'bigcl', 'cl2fail', 'clodd',
          'cempty5', 'probe-empty5', 'crefk1', 'd500', 'dref', 'dsi',
          'anc', 'p2nc', 'p2ncall', 'altpc', 'phone500', 'search500', 'phonenojson', 'bnojson', 'bobject', 'probeobj', 'probestr3',
          'cempty1', 'dupb', 'code10', 'codes11', 'bbigid', 'arc404',
          'r400k9', 'p400k9', 'c400k9', 'r400k3', 'r400k7', 'probe500k8', 'c500k6', 'a9', 'b9',
          'c500k0', 'probe-other3', 'cign9', 'probe-empty1', 'ctlout1', 'cign5',
          'ctlnoid1', 'ctlstrid1', 'ctlfresh1', 'ctlcross1', 'ctlout2', 'cignlead',
          'cignlead4', 'cref4lead', 'dreflead', 'dsilead', 'pf0lead', 'probeobj0', 'ctl2lead', 'ctlobj2', 'ctl500k2'] as $v) $fx[$v] = $is($v);
if ($is('south')) $fx['percli'] = true;
foreach ($clients as $id => [$lead, $phone, $codes, $inIndex]) {
    $rows = [];
    foreach ($codes as $n => $s) $rows[] = ['id' => $id * 10 + $n, 'clientId' => $id, 'name' => 'PLANT_SVC_' . $id . '_' . $n, 'servicePlanName' => 'PLANT_PLAN', 'status' => $s];
    $rec = ['id' => $id, 'firstName' => 'PLANT_NAME_' . $id, 'lastName' => 'PLANT_LAST', 'clientType' => 1, 'accountBalance' => 0,
            'contacts' => [['phone' => $phone, 'email' => 'plant' . $id . '@example.invalid']]];
    if ($lead !== null) $rec['isLead'] = $lead;
    $fx['clients'][$id] = ['record' => $rec, 'services' => $rows] + ($is('arclead') && $id === 6014 ? ['archived' => true] : []);
}
$w($FX, $fx);

// ── the client index (as cron_sync writes it): every client but 6004 ─────────────────────────────────────────────────
$ix = $pdo->prepare('INSERT INTO client_search_index (id, name, phone, phone_norm, service, email, is_lead, is_archived, is_active, client_type) VALUES (?, ?, ?, ?, ?, ?, ?, 0, 1, 1)');
foreach ($clients as $id => [$lead, $phone, $codes, $inIndex]) if ($inIndex) $ix->execute([$id, 'PLANT_NAME_' . $id, $phone, substr(preg_replace('/\D/', '', $phone), -9), '', '', $lead ? 1 : 0]);
// bigid: a row whose id has 11 digits — no path with it is one the reader allows: each is refused, never asked
if ($is('bigid')) $ix->execute([12345678901, 'PLANT_NAME_BIG', '0700000427', '700000427', '', '', 0]);

// ── the chats: [conversation id, phone, line, [minutes ago of each message IN], [minutes ago of each message OUT]] ──
// "Now" is the build's; --days 14 is 20160 minutes. The most recent first: the order the sample takes them in.
$chats = [
    [301, '256700000401', 'sales',   [30],    [29]],   // n401 — 6001 (the index)
    [302, '256700000401', 'support', [3000],  []],     // n401's second line: the same number, counted once
    [303, '256700000402', 'sales',   [60],    []],     // n402 — 6002
    [304, '256700000403', 'sales',   [90],    []],     // n403 — 6003
    [305, '256700000404', 'sales',   [120],   []],     // n404 — 6004, through uCRM's phone filter
    [306, '256700000405', 'sales',   [150],   []],     // n405 — 6005
    [307, '256700000406', 'support', [180],   []],     // n406 — 6006
    [308, '256700000409', 'sales',   [210],   []],     // n409 — several clients
    [309, '256700000410', 'sales',   [240],   []],     // n410 — no client (uCRM asked twice: phone, then search)
    [310, '256700000411', 'sales',   [2000],  []],     // n411 — 6011; 1 day 9 h ago: outside --days 1
    [311, '256700000413', 'sales',   [20300], []],     // only before the period (14 days and 140 minutes): not read
    [312, '256700000414', 'sales',   [],      [500]],  // only messages OUT: not read
];
if ($is('bigid')) $chats[] = [313, '256700000427', 'sales', [20], []];   // the 11-digit id's number, the most recent of all
if ($is('nine')) $chats[] = [330, '700000416', 'sales', [25], []];    // n416 with 9 digits: 6013
if ($is('shortnum')) $chats[] = [331, '7000001', 'sales', [26], []];   // 7 digits: too short to look up
if ($is('nochat404')) $chats = array_values(array_filter($chats, fn($c) => $c[0] !== 305));
if ($is('nochat405')) $chats = array_values(array_filter($chats, fn($c) => $c[0] !== 306));
if ($is('apart')) {
    $chats[] = [320, '256700000415', 'account', [40], []];             // the accounts line: N-SU6 reads sales and support only
    $chats[] = [321, '256700000422', 'sales',   [45], []];             // on the assistant-off list
    $chats[] = [322, '256700000423', 'sales',   [50], []];             // an active staff member's number
    $chats[] = [323, '256700000424', 'sales',   [55], [], '[IMAGE]'];  // a photo only
    $chats[] = [324, '256700000425', 'sales-7', [65], []];             // a paused line
    $chats[] = [325, '256700000426', 'other',   [70], []];             // not a WhatsApp role's line: not read
}
if ($is('many')) for ($i = 0; $i < 95; $i++) $chats[] = [400 + $i, '2567000005' . sprintf('%02d', $i), 'sales', [2880 + $i], []];   // 95 numbers, none a client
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

// ── kyc_applications (the store's id + JSON): what N-SP6 counts ──────────────────────────────────────────────────────
if (!$is('no-apps-table')) {
    $pdo->exec('CREATE TABLE kyc_applications (id INTEGER PRIMARY KEY, data TEXT NOT NULL)');
    $apps = [
        4101 => ['status' => 'cancelled', 'crm_action' => 'end_service', 'crm_client_id' => 6001, 'deleted_at' => '2026-12-10 10:00:00'],   // 2026-12: still live (6001: 1)
        4102 => ['status' => 'cancelled', 'crm_action' => 'suspend_only', 'crm_client_id' => 6003, 'deleted_at' => '2026-12-05 09:00:00'],  // 2026-12: none live (2, 5)
        4103 => ['status' => 'cancelled', 'crm_action' => 'end_service', 'crm_client_id' => 6004, 'deleted_at' => '2026-11-20 08:00:00'],   // 2026-11: still live (3)
        4104 => ['status' => 'cancelled', 'crm_action' => 'end_service', 'crm_client_id' => 0, 'deleted_at' => '2026-11-19 08:00:00'],      // no client: not counted
        4105 => ['status' => 'cancelled', 'crm_action' => 'none', 'crm_client_id' => 6002, 'deleted_at' => '2026-11-18 08:00:00'],          // the KYC only: not counted
        4106 => ['status' => 'approved', 'crm_action' => 'end_service', 'crm_client_id' => 6002],                                          // not cancelled: not counted
        4107 => ['status' => 'cancelled', 'crm_action' => 'end_service', 'crm_client_id' => 6099, 'deleted_at' => '2026-11-02 12:00:00'],   // 2026-11: none live (uCRM gives [])
        4108 => ['status' => 'cancelled', 'crm_action' => 'suspend_only', 'crm_client_id' => '6006', 'deleted_at' => '2026-10-15 07:00:00'], // 2026-10: not ended (6); the id a string
        4109 => ['status' => 'cancelled', 'crm_action' => 'end_service', 'crm_client_id' => 6005],                                         // no date: none live (6005 none)
        4110 => ['status' => 'pending', 'first_name' => 'PLANT_APPLICANT', 'phone' => '0700000420'],                                       // not counted
    ];
    if ($is('leadlive')) {}   // 4109's client 6005 then holds a live service: still live
    if ($is('endx6')) $apps[4108]['crm_action'] = 'end_service';   // 4108's client, at code 6: not ended
    // ne572: 2026-11, between 4103 and 4107: not ended (6012: 5, 7, 2)
    if ($is('ne572')) $apps[4111] = ['status' => 'cancelled', 'crm_action' => 'end_service', 'crm_client_id' => 6012, 'deleted_at' => '2026-11-10 08:00:00'];
    if ($is('apps-none')) foreach ([4101, 4102, 4103, 4107, 4108, 4109] as $k) $apps[$k]['crm_action'] = 'none';
    if ($is('apps-empty')) $apps = [];
    $aq = $pdo->prepare('INSERT INTO kyc_applications (id, data) VALUES (?, ?)');
    foreach ($apps as $id => $d) $aq->execute([$id, json_encode($d + ['first_name' => 'PLANT_APP_' . $id])]);
    // apps-many: 600 more, all for 6001 (one GET, then memory), a month before the oldest: the most recent 500 are read
    if ($is('apps-many')) for ($i = 1; $i <= 600; $i++) $aq->execute([880000 + $i, json_encode(['status' => 'cancelled', 'crm_action' => 'end_service', 'crm_client_id' => 6001, 'deleted_at' => '2026-09-01 10:00:00'])]);
}
if ($is('appsbad') && !$is('no-apps-table')) $pdo->exec("UPDATE kyc_applications SET data = 'not json'");
if ($is('appsbad1') && !$is('no-apps-table')) $pdo->exec("UPDATE kyc_applications SET data = 'not json' WHERE id = 4110");
if ($is('nochattables')) $pdo->exec('DROP TABLE wa_messages');
$pdo->exec('PRAGMA wal_checkpoint(TRUNCATE)');
$pdo = null;
