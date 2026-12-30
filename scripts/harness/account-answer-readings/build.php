<?php
/**
 * build.php — the sandbox install for scripts/account-answer-readings.{sh,php}: the plugin's ucrm.json (no
 * pluginDataDir, as on the server), a data folder with kyc_config.json and webhook_log.json, and a WAL-mode book built
 * with the plugin's own migrations (001 the events, 017 the chats, 054 and 074 the search index, 057 and 058 the kit
 * blocks, 087 the lines) plus crm_link_method, the column ConversationService adds at run time, and the store row
 * (kyc_config id 0, SqliteStore's flat table) the older WhatsApp path reads. Every connection is closed, so no -wal or
 * -shm is left. Everything is fictitious; PLANT_* strings and the numbers 700 000 3xx must never reach the output.
 *   php build.php <plugin folder> <data folder> <fake uCRM base URL> [variant …]
 * The variants (N-AC18's cases; any number of them, each a word): no-tables; settings reg-on south aioff noinst legacyinst
 * shared shopbot nokey; the book acct-aioff acct-paused fac1 quiet acctnone nostore storebad store-on, and round 1's
 * store-key store-openai (the store row's provider), sales-paused nolog (the registry), syncidle (wa_sync_state.json);
 * and round 2's imported (two rows on chat 3 the window leaves out, one by each of its two conditions); and round 3's
 * tools-off ai-openai (the settings: the assistant's other two switches and its provider), store-autoreply (the store
 * row: the older path answering by wa_auto_reply_enabled alone) and noevents (the book: no events table); and round 4's
 * sync-off (the store row, with store-on: the accounts switch on and its feed off) and storenorow (the book: the store
 * row under id 1, and no row id 0); and round 6's syncreset (wa_sync_state.json as the Inbox's reset leaves it: no date,
 * no batch).
 * The default book and settings leave every reading of N-AC1 to N-AC15 as it was: N-AC18's rows sit on chats those
 * readings already count.
 * Time (round 1): every timestamp N-AC18 counts is an ABSOLUTE date from 6 to 27 Dec 2026 (UTC), so the harness gives
 * the same result on any later date, except chats 1 to 6's one customer message each: N-AC5 counts them against
 * datetime('now', '-90 days') and so they stay relative (1 to 20 days old); N-AC18 counts the same six, which every run
 * from 25 Dec 2026 on places after 5 Dec. Chat 7's old message is absolute (1 Jun 2026): outside N-AC5's 90 days and
 * before 5 Dec on every later date. The webhook log's entries are absolute too (N-AC7 reads only their span). Round 2's
 * rows are absolute as well: imported's 4 Dec message and its 25 Nov sent_at stay before the window forever, and its
 * stored date (10 Dec) and quiet's two new chats (21 and 22 Dec) stay inside it.
 * The in-memory check (it writes no file) loads this file with eval and calls the fixture_* functions on a :memory:
 * book (fixture_book now calls fixture_store itself); the part at the end runs only when this file is the script php
 * was given.
 */
function fixture_config(array $var = []): array
{
    $c = ['tenant_profile' => 'uganda', 'currency_code' => 'UGX', 'timezone' => 'Africa/Kampala', 'billing_model' => 'prepaid',
            'ucrm_quote_organization_id' => '1', 'contact_pay_url' => 'https://PLANT_PAY.example/pay', 'ai_handover_message' => 'PLANT_HANDOVER text',
            'ai_tools_token' => 'PLANT_TOKEN_x7', 'tools_legacy_phone_match' => false, 'wa_bot_enabled' => true, 'wa_auto_reply_enabled' => false,
            'alert_whatsapp' => 'PLANT_ALERT 0700000301',
            // N-AC18: the assistant's switches and the three department instances, as a checkbox and the uCRM form store them
            'ai_enabled' => '1', 'ai_shadow_compare' => false, 'ai_provider' => 'claude', 'claude_api_key' => 'PLANT_CLAUDEKEY_k1',
            'evo_instance_sales' => 'PLANT_INST_sal', 'evo_instance_support' => 'PLANT_INST_sup', 'evo_instance_account' => 'PLANT_INST_acc'];
    $on = fn(string $v) => in_array($v, $var, true);
    if ($on('reg-on')) $c['multi_number_channels_enabled'] = true;
    if ($on('south')) { $c['tenant_profile'] = 'south-sudan'; $c['currency_code'] = 'USD'; }
    if ($on('aioff')) $c['ai_enabled'] = '0';
    if ($on('noinst') || $on('legacyinst')) unset($c['evo_instance_account']);
    if ($on('legacyinst')) $c['evo_accounts_instance_name'] = 'PLANT_INST_legacy';
    if ($on('shared')) $c['evo_instance_account'] = 'PLANT_INST_SAL';   // the sales number's, in another case
    if ($on('shopbot')) $c['shopbot_ai_url'] = 'https://PLANT_SHOPBOT.example/brain';
    if ($on('nokey')) unset($c['claude_api_key']);
    // round 3, R3-1: ai_tools_token not set and ai_shadow_compare on, their other state; the in-process brain's provider openai
    if ($on('tools-off')) { unset($c['ai_tools_token']); $c['ai_shadow_compare'] = true; }
    if ($on('ai-openai')) $c['ai_provider'] = 'openai';
    return $c;
}
/** N-AC18: the store row (kyc_config id 0), which wa_webhook.php and cron_wa_sync.php load instead of the settings files. */
function fixture_store(array $var = []): array
{
    $s = ['wa_bot_enabled' => true, 'wa_auto_reply_enabled' => false, 'wa_accounts_autoreply_enabled' => '0', 'wa_sync_enabled' => false,
          'wa_session_accounts' => 'PLANT_SESSION_acc', 'ai_tools_token' => 'PLANT_STORETOKEN_q3', 'evo_api_key' => 'PLANT_EVOKEY_s1'];
    // a string "false" is ON to empty(), the older path's test; the feed reads an absent wa_sync_enabled as on
    if (in_array('store-on', $var, true)) { $s['wa_accounts_autoreply_enabled'] = 'false'; unset($s['wa_sync_enabled']); }
    // round 4, N4-1: with store-on, the accounts switch on and its one feed off (R/cron_wa_sync.php:47; :56-60 returns at once)
    if (in_array('sync-off', $var, true)) $s['wa_sync_enabled'] = false;
    // round 1, D1: getAiReply's key and provider, which the plugin mirrors into this row with the saved settings
    if (in_array('store-key', $var, true)) $s['claude_api_key'] = 'PLANT_STOREKEY_c2';
    if (in_array('store-openai', $var, true)) $s['ai_provider'] = 'openai';
    // round 3, R3-1: the older path answering by its second switch alone (R/lib/WaMessageProcessor.php:123: either one)
    if (in_array('store-autoreply', $var, true)) { $s['wa_bot_enabled'] = false; $s['wa_auto_reply_enabled'] = true; }
    return $s;
}
function fixture_webhook_log(): array
{
    $base = (int)strtotime('2026-12-26 12:00:00 UTC');   // round 1: absolute, 17 to 26 Dec 2026 (N-AC7 reads only the span)
    $at = fn(float $daysAgo) => gmdate('Y-m-d H:i:s', (int)($base - $daysAgo * 86400));
    $e = fn(int $id, string $ev, string $msg, float $ago) => ['id' => $id, 'event' => $ev, 'message' => $msg, 'data' => ['entity_id' => 48204, 'uuid' => 'PLANT_UUID' . $id], 'received_at' => $at($ago), 'ip' => '10.0.0.' . $id];
    return [$e(9, 'payment.add', 'Received UCRM webhook: payment.add', 0.5), $e(8, 'SERVICE_ACTIVATE', 'Received UCRM webhook: SERVICE_ACTIVATE', 1),
            $e(7, 'service.suspend', 'Suspension WhatsApp sent to PLANT_NAME (PLANT_PLAN)', 2), $e(6, 'service.suspend', 'Received UCRM webhook: service.suspend', 2),
            $e(5, 'payment.add', 'Received UCRM webhook: payment.add', 3), $e(4, 'client.add', 'Received UCRM webhook: client.add', 4),
            $e(3, 'auth_failed', 'PLANT_AUTH 0700000302', 5), $e(2, 'service.suspend_cancel', 'Received UCRM webhook: service.suspend_cancel', 9)];
}
function fixture_book(PDO $pdo, string $P, array $var): void
{
    if (in_array('no-tables', $var, true)) { $pdo->exec('CREATE TABLE unrelated (id INTEGER PRIMARY KEY)'); return; }
    foreach (['001_event_queue', '017_wa_conversation_store', '054_sqlite_state_tables', '074_client_search_index_flags', '057_sl_suspension', '058_sl_suspension_block_mode', '087_wa_channels'] as $m)
        $pdo->exec((string)file_get_contents($P . '/migrations/' . $m . '.sql'));
    $pdo->exec('ALTER TABLE wa_conversations ADD COLUMN crm_link_method TEXT DEFAULT NULL');
    // N-AC5's window is datetime('now', '-90 days'): chats 1 to 6's messages stay relative to now (see the docblock)
    $at = fn($daysAgo) => is_string($daysAgo) ? $daysAgo : gmdate('Y-m-d H:i:s', (int)(time() - $daysAgo * 86400));
    // N-AC18's own rows: absolute, 6 to 27 Dec 2026 (UTC); $day(1) is 27 Dec
    $day = fn(int $d): string => sprintf('2026-12-%02d 09:00:00', 28 - $d);
    // the chats: [id, phone, line, linked client, how]; 7 has only an old message, 8 only our own
    $conv = $pdo->prepare('INSERT INTO wa_conversations (id, phone, channel, display_name, crm_client_id, crm_client_name, crm_link_method) VALUES (?,?,?,?,?,?,?)');
    foreach ([[1, '256700000311', 'support', 48901, 'ai_identified'], [2, '256700000312', 'support', 48902, 'ai_identified'], [3, '256700000323', 'account', 48903, 'staff'],
              [4, '256700000399', 'sales', 48904, 'staff'], [5, '256700000314', 'sales', null, null], [6, '256700000316', 'support', 48906, 'ai_identified'],
              [7, '256700000397', 'support', null, null], [8, '256700000396', 'sales', null, null]] as [$id, $ph, $ch, $cid, $how])
        $conv->execute([$id, $ph, $ch, 'PLANT_DISPLAY' . $id, $cid, $cid === null ? null : 'PLANT_CRMNAME', $how]);
    $msg = $pdo->prepare('INSERT INTO wa_messages (conversation_id, direction, role, body, sent_at, created_at) VALUES (?,?,?,?,?,?)');
    foreach ([[1, 'in', 2, 'PLANT_MSG how much do I owe'], [2, 'in', 3, 'PLANT_MSG I paid yesterday'], [3, 'in', 5, 'PLANT_MSG my invoice please'],
              [4, 'in', 1, 'PLANT_MSG please reconnect me'], [5, 'in', 20, 'PLANT_MSG hello 0700000395'], [6, 'in', 6, 'PLANT_MSG hello there'],
              [7, 'in', '2026-06-01 09:00:00', 'PLANT_MSG I owe you'], [8, 'out', 2, 'PLANT_REPLY your balance']] as [$c, $dir, $ago, $body])
        $msg->execute([$c, $dir, $dir === 'in' ? 'customer' : 'bot', $body, $at($ago), $at($ago)]);
    // the search index: 48903's phone empty, 48904's out of date, 48906 archived, 48999 no longer in uCRM
    $idx = $pdo->prepare('INSERT INTO client_search_index (id, name, phone, phone_norm, service, email, is_lead, is_archived) VALUES (?,?,?,?,?,?,?,?)');
    foreach ([[48901, '+256 700 000 311', 0], [48902, '+256 700 000 312', 0], [48903, '', 0], [48904, '+256 700 000 399', 0], [48906, '+256 700 000 316', 1],
              [48999, '+256 700 000 398', 0]] as [$id, $ph, $arch])
        $idx->execute([$id, 'PLANT_IDXNAME', $ph, substr((string)preg_replace('/\D/', '', $ph), -9), 'PLANT_PLAN', 'PLANT_IDX@example.com', 0, $arch]);
    // the kit blocks, each with a saved Wi-Fi name and password the reader must never read
    $sl = $pdo->prepare('INSERT INTO sl_suspension_state (client_id, router_id, original_ssid_24, original_pass_24, state) VALUES (?,?,?,?,?)');
    $sl->execute([48904, 'Router-PLANT1', 'PLANT_SSID', 'PLANT_WIFIPASS', 'suspended']);
    $sl->execute([48906, 'Router-PLANT2', 'PLANT_SSID2', 'PLANT_WIFIPASS2', 'error_manual_required']);
    // ── N-AC18 ── on chat 3 (the account line, which N-AC5 already counts): the assistant's reply, and a message from
    // before 5 Dec that the window must leave out; ai.reply events; the store row
    $on = fn(string $v) => in_array($v, $var, true);
    $old = '2026-11-20 10:00:00';   // fixed, and before 5 Dec forever
    $raw = $pdo->prepare('INSERT INTO wa_messages (conversation_id, direction, role, body, agent_name, sent_at, created_at) VALUES (?,?,?,?,?,?,?)');
    $raw->execute([3, 'out', 'assistant', 'PLANT_REPLY your account', 'PLANT_AGENT', $day(5), $day(5)]);
    $raw->execute([3, 'in', 'customer', 'PLANT_MSG an old question 0700000394', null, $old, $old]);
    $ev = $pdo->prepare("INSERT INTO events (event_type, entity_type, entity_id, payload, status, created_at) VALUES ('ai.reply', 'conversation', ?, ?, ?, ?)");
    $pl = fn(string $ch) => json_encode(['channel' => $ch, 'whatsapp_instance' => 'PLANT_INST_ev', 'customer_phone' => '256700000323', 'message' => 'PLANT_MSG queued']);
    $ev->execute([3, $pl('account'), 'done', $day(5)]);
    $ev->execute([4, $pl('sales'), 'done', $day(1)]);
    $ev->execute([3, $pl('account'), 'pending', $old]);
    if ($on('acct-aioff')) $pdo->exec("UPDATE wa_channels SET ai_enabled = 0 WHERE channel_id = 'account'");
    if ($on('acct-paused')) $pdo->exec("UPDATE wa_channels SET status = 'paused' WHERE channel_id = 'account'");
    // round 1: D7, the sales row paused (with shared, the accounts number's instance is the sales one); D6, the registry's
    // trail gone, so ChannelRegistry::verifiedInstances() throws as forStore would meet it
    if ($on('sales-paused')) $pdo->exec("UPDATE wa_channels SET status = 'paused' WHERE channel_id = 'sales'");
    if ($on('nolog')) $pdo->exec('DROP TABLE wa_channel_log');
    if ($on('noevents')) $pdo->exec('DROP TABLE events');   // round 3, R3-2: a book with no events table (migration 001's)
    if ($on('fac1')) {
        // a salesperson's line and an account-role line that is not a department (printed "other"), each with a name, an
        // instance and a number that must never be printed; chat 9 on the older path's accounts, chat 10 a colleague's
        $pdo->exec("INSERT INTO wa_channels (channel_id, evo_instance, business_number, display_name, role, owner_type, owner_staff_id, ai_enabled, status)
                    VALUES ('sales-002', 'PLANT_INST_s2', '256700000392', 'PLANT_STAFFNAME_n2', 'sales', 'staff', 7, 1, 'active')");
        $pdo->exec("INSERT INTO wa_channels (channel_id, evo_instance, display_name, role, owner_type, ai_enabled, status)
                    VALUES ('accts-kla', 'PLANT_INST_a2', 'PLANT_ACCTNAME_k1', 'account', 'department', 0, 'paused')");
        // round 1, D3: a line whose instance is the support number's (another case): routing() refuses it and error_logs
        // its id, which the reader must never let through (it prints the line as "other")
        $pdo->exec("INSERT INTO wa_channels (channel_id, evo_instance, display_name, role, owner_type, ai_enabled, status)
                    VALUES ('kampala-desk', 'PLANT_INST_SUP', 'PLANT_DESKNAME_d1', 'support', 'department', 1, 'active')");
        $c2 = $pdo->prepare('INSERT INTO wa_conversations (id, phone, channel, display_name, crm_client_id, crm_client_name, category) VALUES (?,?,?,?,?,?,?)');
        $c2->execute([9, '256700000391', 'accounts', 'PLANT_DISPLAY9', 48901, 'PLANT_CRMNAME', null]);
        $c2->execute([10, '256700000393', 'accts-kla', 'PLANT_DISPLAY10', null, null, 'staff']);
        foreach ([[9, 'in', 'customer', 1], [9, 'in', 'customer', 2], [9, 'out', 'bot', 1], [9, 'out', 'agent', 3], [10, 'in', 'customer', 4]] as [$c, $dir, $role, $ago])
            $raw->execute([$c, $dir, $role, 'PLANT_MSG line ' . $c, $role === 'customer' ? null : 'PLANT_AGENT', $day($ago), $day($ago)]);
        $ev->execute([10, $pl('accts-kla'), 'failed', $day(4)]);
        $ev->execute([10, 'PLANT_BADPAYLOAD 0700000390', 'done', $day(4)]);
    }
    if ($on('quiet')) {
        $pdo->exec("UPDATE wa_messages SET created_at = '2026-11-15 09:00:00'"); $pdo->exec("UPDATE events SET created_at = '2026-11-15 09:00:00'");
        // round 1, D2: the website chat, in the same tables as channel web (R/web_chat.php:300, :323-327), still busy
        $pdo->exec("INSERT INTO wa_conversations (id, phone, channel, display_name) VALUES (11, 'web:PLANT_WEBSESSION_w1', 'web', 'PLANT_DISPLAY11')");
        $raw->execute([11, 'in', 'customer', 'PLANT_MSG a website question', null, '2026-12-20 11:00:00', '2026-12-20 11:00:00']);
        // round 2, V9: the old chat import (marketing) and e-mail, each busy too: each is left out of the control by name
        $pdo->exec("INSERT INTO wa_conversations (id, phone, channel, display_name) VALUES (12, '256700000389', 'marketing', 'PLANT_DISPLAY12')");
        $pdo->exec("INSERT INTO wa_conversations (id, phone, channel, display_name) VALUES (13, 'email:PLANT_EMAILADDR_e1', 'email', 'PLANT_DISPLAY13')");
        $raw->execute([12, 'in', 'customer', 'PLANT_MSG an imported chat', null, '2026-12-21 11:00:00', '2026-12-21 11:00:00']);
        $raw->execute([13, 'in', 'customer', 'PLANT_MSG an e-mail', null, '2026-12-22 11:00:00', '2026-12-22 11:00:00']);
    }
    if ($on('acctnone')) $pdo->exec("UPDATE wa_messages SET created_at = '2026-11-15 09:00:00' WHERE conversation_id = 3");
    if ($on('imported')) {
        // round 2, V6: two customer messages on chat 3 that the window leaves out, one by each of its conditions. One of
        // 4 Dec, stored then: inside sent_at's day of grace, outside created_at's window. One sent on 25 Nov and stored on
        // 10 Dec (older history imported, or the older feed catching up): inside created_at's window, outside sent_at's
        $raw->execute([3, 'in', 'customer', 'PLANT_MSG a message of 4 Dec', null, '2026-12-04 12:00:00', '2026-12-04 12:00:00']);
        $raw->execute([3, 'in', 'customer', 'PLANT_MSG an imported old message', null, '2026-11-25 08:00:00', $day(18)]);
    }
    if (!$on('nostore')) {
        $pdo->exec('CREATE TABLE kyc_config (id INTEGER PRIMARY KEY, data TEXT NOT NULL)');
        // round 4, N4-6: storenorow, the store row under id 1 alone: SqliteStore loads id 0 only (R/lib/SqliteStore.php:378-384)
        $pdo->prepare('INSERT INTO kyc_config (id, data) VALUES (?, ?)')->execute([$on('storenorow') ? 1 : 0, $on('storebad') ? 'PLANT_NOTJSON {' : json_encode(fixture_store($var))]);
    }
}

if (PHP_SAPI === 'cli' && isset($argv[0]) && realpath((string)$argv[0]) === __FILE__) {
    [$P, $D, $URL] = [rtrim((string)($argv[1] ?? ''), '/'), rtrim((string)($argv[2] ?? ''), '/'), rtrim((string)($argv[3] ?? ''), '/')];
    if ($P === '' || $D === '' || $URL === '') { fwrite(STDERR, "build.php <plugin folder> <data folder> <fake uCRM base URL> [no-tables]\n"); exit(2); }
    $var = array_slice($argv, 4);
    @mkdir($D, 0755, true);
    $w = function (string $f, $v): void { file_put_contents($f, json_encode($v, JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE)); };
    $w($P . '/ucrm.json', ['ucrmLocalUrl' => $URL . '/', 'ucrmPublicUrl' => $URL . '/', 'pluginAppKey' => 'PLANT_APPKEY_x9']);
    file_put_contents($P . '/.deployed-commit', "3767406\n");
    @unlink($D . '/config.json');
    $w($D . '/kyc_config.json', fixture_config($var));
    $w($D . '/webhook_log.json', fixture_webhook_log());
    // N-AC18: cron_wa_sync.php's own record (fixed values; the date is the install's local one)
    // round 1, D8: syncidle, a run that fetched nothing (last_batch_size 0; last_stored is the run before's)
    $w($D . '/wa_sync_state.json', ['last_synced_pkId' => 41, 'total_synced' => 41, 'last_sync_at' => '2026-12-20 08:15:00',
                                    'last_batch_size' => in_array('syncidle', $var, true) ? 0 : 3, 'last_stored' => 2, 'last_skipped' => 1, 'last_errors' => 0]);
    // round 6, V6-3: syncreset, the record as the Inbox's reset writes it (R/includes/api/api_whatsapp.php:840-843): no date,
    // no batch (a fixed reset_at: nothing reads it)
    if (in_array('syncreset', $var, true)) $w($D . '/wa_sync_state.json', ['last_synced_pkId' => 0, 'total_synced' => 0, 'reset_at' => '2026-12-21 09:00:00']);
    foreach (['', '-wal', '-shm', '-journal'] as $x) @unlink($D . '/plugin.sqlite3' . $x);
    $pdo = new PDO('sqlite:' . $D . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
    $pdo->exec('PRAGMA journal_mode = WAL');
    fixture_book($pdo, $P, $var);
    $pdo = null;
    clearstatcache();
    foreach (['-wal', '-shm'] as $x) if (is_file($D . '/plugin.sqlite3' . $x)) { fwrite(STDERR, "build.php: plugin.sqlite3$x left behind\n"); exit(1); }
}
