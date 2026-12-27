<?php
/**
 * build.php — the sandbox install for scripts/account-answer-readings.{sh,php}: the plugin's ucrm.json (no
 * pluginDataDir, as on the server), a data folder with kyc_config.json and webhook_log.json, and a WAL-mode book built
 * with the plugin's own migrations (017 the chats, 054 and 074 the search index, 057 and 058 the kit blocks, 087 the
 * lines) plus crm_link_method, the column ConversationService adds at run time. Every connection is closed, so no -wal
 * or -shm is left. Everything is fictitious; PLANT_* strings and the numbers 700 000 3xx must never reach the output.
 *   php build.php <plugin folder> <data folder> <fake uCRM base URL> [no-tables]
 * The in-memory check (it writes no file) loads this file with eval and calls the three fixture_* functions on a
 * :memory: book; the part at the end runs only when this file is the script php was given.
 */
function fixture_config(): array
{
    return ['tenant_profile' => 'uganda', 'currency_code' => 'UGX', 'timezone' => 'Africa/Kampala', 'billing_model' => 'prepaid',
            'ucrm_quote_organization_id' => '1', 'contact_pay_url' => 'https://PLANT_PAY.example/pay', 'ai_handover_message' => 'PLANT_HANDOVER text',
            'ai_tools_token' => 'PLANT_TOKEN_x7', 'tools_legacy_phone_match' => false, 'wa_bot_enabled' => true, 'wa_auto_reply_enabled' => false,
            'alert_whatsapp' => 'PLANT_ALERT 0700000301'];
}
function fixture_webhook_log(): array
{
    $at = fn(float $daysAgo) => date('Y-m-d H:i:s', (int)(time() - $daysAgo * 86400));
    $e = fn(int $id, string $ev, string $msg, float $ago) => ['id' => $id, 'event' => $ev, 'message' => $msg, 'data' => ['entity_id' => 48204, 'uuid' => 'PLANT_UUID' . $id], 'received_at' => $at($ago), 'ip' => '10.0.0.' . $id];
    return [$e(9, 'payment.add', 'Received UCRM webhook: payment.add', 0.5), $e(8, 'SERVICE_ACTIVATE', 'Received UCRM webhook: SERVICE_ACTIVATE', 1),
            $e(7, 'service.suspend', 'Suspension WhatsApp sent to PLANT_NAME (PLANT_PLAN)', 2), $e(6, 'service.suspend', 'Received UCRM webhook: service.suspend', 2),
            $e(5, 'payment.add', 'Received UCRM webhook: payment.add', 3), $e(4, 'client.add', 'Received UCRM webhook: client.add', 4),
            $e(3, 'auth_failed', 'PLANT_AUTH 0700000302', 5), $e(2, 'service.suspend_cancel', 'Received UCRM webhook: service.suspend_cancel', 9)];
}
function fixture_book(PDO $pdo, string $P, array $var): void
{
    if (in_array('no-tables', $var, true)) { $pdo->exec('CREATE TABLE unrelated (id INTEGER PRIMARY KEY)'); return; }
    foreach (['017_wa_conversation_store', '054_sqlite_state_tables', '074_client_search_index_flags', '057_sl_suspension', '058_sl_suspension_block_mode', '087_wa_channels'] as $m)
        $pdo->exec((string)file_get_contents($P . '/migrations/' . $m . '.sql'));
    $pdo->exec('ALTER TABLE wa_conversations ADD COLUMN crm_link_method TEXT DEFAULT NULL');
    $at = fn(float $daysAgo) => gmdate('Y-m-d H:i:s', (int)(time() - $daysAgo * 86400));
    // the chats: [id, phone, line, linked client, how]; 7 has only an old message, 8 only our own
    $conv = $pdo->prepare('INSERT INTO wa_conversations (id, phone, channel, display_name, crm_client_id, crm_client_name, crm_link_method) VALUES (?,?,?,?,?,?,?)');
    foreach ([[1, '256700000311', 'support', 48901, 'ai_identified'], [2, '256700000312', 'support', 48902, 'ai_identified'], [3, '256700000323', 'account', 48903, 'staff'],
              [4, '256700000399', 'sales', 48904, 'staff'], [5, '256700000314', 'sales', null, null], [6, '256700000316', 'support', 48906, 'ai_identified'],
              [7, '256700000397', 'support', null, null], [8, '256700000396', 'sales', null, null]] as [$id, $ph, $ch, $cid, $how])
        $conv->execute([$id, $ph, $ch, 'PLANT_DISPLAY' . $id, $cid, $cid === null ? null : 'PLANT_CRMNAME', $how]);
    $msg = $pdo->prepare('INSERT INTO wa_messages (conversation_id, direction, role, body, sent_at, created_at) VALUES (?,?,?,?,?,?)');
    foreach ([[1, 'in', 2, 'PLANT_MSG how much do I owe'], [2, 'in', 3, 'PLANT_MSG I paid yesterday'], [3, 'in', 5, 'PLANT_MSG my invoice please'],
              [4, 'in', 1, 'PLANT_MSG please reconnect me'], [5, 'in', 20, 'PLANT_MSG hello 0700000395'], [6, 'in', 6, 'PLANT_MSG hello there'],
              [7, 'in', 120, 'PLANT_MSG I owe you'], [8, 'out', 2, 'PLANT_REPLY your balance']] as [$c, $dir, $ago, $body])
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
    $w($D . '/kyc_config.json', fixture_config());
    $w($D . '/webhook_log.json', fixture_webhook_log());
    foreach (['', '-wal', '-shm', '-journal'] as $x) @unlink($D . '/plugin.sqlite3' . $x);
    $pdo = new PDO('sqlite:' . $D . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
    $pdo->exec('PRAGMA journal_mode = WAL');
    fixture_book($pdo, $P, $var);
    $pdo = null;
    clearstatcache();
    foreach (['-wal', '-shm'] as $x) if (is_file($D . '/plugin.sqlite3' . $x)) { fwrite(STDERR, "build.php: plugin.sqlite3$x left behind\n"); exit(1); }
}
