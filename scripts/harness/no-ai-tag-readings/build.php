<?php
/**
 * build.php — the sandbox install for scripts/no-ai-tag-readings.{sh,php}: a plugin tree (given), its ucrm.json, its
 * data folder with kyc_config.json (where tools/set_config.php writes the settings, and the only file the webhook's
 * zone reads), a book holding the three tables the reader reads (as SqliteStore lays them out: ucrm_clients_cache and
 * client_delta_sync_meta as row 0, kyc_applications one row per application) and a webhook log. The book is in WAL
 * mode, as SqliteStore leaves the live one, and every connection to it is closed, so no -wal or -shm is beside it: a
 * read that is not immutable would create them, and the harness would see it.
 * Every name, number and text is fictitious; PLANT_* strings and the numbers must never reach the reader's output.
 *
 *   php build.php <plugin folder> <data folder> <fake uCRM base URL> [empty-cache|kyc-no-data|datadir-key]
 */
[$P, $D, $URL] = [rtrim($argv[1], '/'), rtrim($argv[2], '/'), rtrim($argv[3], '/')];
$emptyCache = ($argv[4] ?? '') === 'empty-cache';
@mkdir($D, 0755, true);
$w = function (string $f, $v): void { file_put_contents($f, json_encode($v, JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE)); };
// as on the server: no pluginDataDir, so the wrapper finds the data folder beside the plugin (docs/07 :8389)
$w($P . '/ucrm.json', ['ucrmLocalUrl' => $URL . '/', 'ucrmPublicUrl' => $URL . '/', 'pluginAppKey' => 'PLANT_APPKEY_x9'] + (($argv[4] ?? '') === 'datadir-key' ? ['pluginDataDir' => $D] : []));
file_put_contents($P . '/.deployed-commit', "771a3c1\n");
@unlink($D . '/config.json');
$w($D . '/kyc_config.json', ['tenant_profile' => 'uganda', 'currency_code' => 'UGX', 'timezone' => 'Africa/Kampala', 'alert_whatsapp' => 'PLANT_ALERT']);

foreach (['', '-wal', '-shm', '-journal'] as $x) @unlink($D . '/plugin.sqlite3' . $x);
$pdo = new PDO('sqlite:' . $D . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
$pdo->exec('PRAGMA journal_mode = WAL');
foreach (['ucrm_clients_cache', 'client_delta_sync_meta', 'kyc_applications'] as $t) $pdo->exec("CREATE TABLE [$t] (id INTEGER PRIMARY KEY, data TEXT NOT NULL)");
if (($argv[4] ?? '') === 'kyc-no-data') { $pdo->exec('DROP TABLE [kyc_applications]'); $pdo->exec('CREATE TABLE [kyc_applications] (id INTEGER PRIMARY KEY, body TEXT)'); }
$put = function (string $t, int $id, $v) use ($pdo): void {
    $pdo->prepare("INSERT INTO [$t] (id, data) VALUES (?, ?)")->execute([$id, json_encode($v, JSON_UNESCAPED_UNICODE)]);
};
$tag = fn(int $id, string $name) => ['id' => $id, 'name' => $name];
$rec = fn(int $id, array $x) => ['id' => $id, 'firstName' => 'PLANT_CACHENAME' . $id, 'email' => 'PLANT@example.invalid'] + $x;
$cache = [
    // 101: the tagged client — two contact values under the five keys, one top-level null
    $rec(101, ['phone' => null, 'tags' => [$tag(19, 'No Auto Reply')],
        'contacts' => [['phone' => '+256 700 000 201'], ['phone' => '', 'mobile' => '0700000202']]]),
    // 104: tagged — 00 with this install's code at the top level; a contact with another code and its trunk 0; a phones[] number the keys miss
    $rec(104, ['phone' => '00256700000204', 'tags' => [$tag(19, 'No Auto Reply'), $tag(5, 'PLANT_TAG_A')],
        'contacts' => [['phone' => '+254 0700 000 205', 'phones' => [['number' => '+256700000206']]]]]),
    // 105: untagged, shares 104's number written another way
    $rec(105, ['tags' => [], 'contacts' => [['phone' => '+256 700 000 204']]]),
    // 106: the old cache's text tag, no contacts key, 14 digits with no + (refused) and 254 then 0 as digit 4 under 11+ digits
    $rec(106, ['tags' => ['PLANT_LEGACYTAG'], 'phone' => '25670000020777', 'mobile' => '25407000002090']),
    // 107: a national number the converter refuses, and a contact with no phone
    $rec(107, ['tags' => [], 'contacts' => [['phone' => '98761'], ['name' => 'PLANT_NOPHONE']]]),
    // 108: an empty contacts list, no tags key
    $rec(108, ['contacts' => []]),
    // 109: a code with a 0 of its own (250), with its trunk 0 and without
    $rec(109, ['tags' => [], 'contacts' => [['phone' => '+250 0700 000 210'], ['phone' => '+250 700 000 211']]]),
    'PLANT_STRAY',
];
$put('ucrm_clients_cache', 0, $emptyCache ? [] : $cache);
$put('client_delta_sync_meta', 0, ['last_run_ts' => time() - 2 * 3600, 'last_run' => 'PLANT_META', 'count' => 3]);
if (($argv[4] ?? '') !== 'kyc-no-data') {
    $put('kyc_applications', 3, ['crm_client_id' => null, 'firstname' => 'PLANT_KYC3', 'is_lead' => true]);
    $put('kyc_applications', 5, ['crm_client_id' => '999', 'firstname' => 'PLANT_KYC5', 'is_lead' => false]);
    // 103 stored as a JSON number, as some writers leave it: the webhook still matches it (it compares as text)
    $put('kyc_applications', 7, ['crm_client_id' => 103, 'firstname' => 'PLANT_KYC7', 'mobile' => '+256 700 000 203', 'is_lead' => true]);
}
unset($put);   // the closure holds the connection too (review 2, B1): both must go for it to close
$pdo = null;   // the last connection: SQLite checkpoints and removes the -wal and -shm
clearstatcache();
foreach (['-wal', '-shm'] as $x) if (is_file($D . '/plugin.sqlite3' . $x)) { fwrite(STDERR, "build.php: plugin.sqlite3$x left behind\n"); exit(1); }

// the webhook log: newest first, ids in order of writing, the webhook's zone (Kampala here, no zone marker), as whLog writes it
$tz = new DateTimeZone('Africa/Kampala');
$L = []; $id = 0;
$e = function (string $ev, string $msg, array $data, string $ago) use (&$L, &$id, $tz): void {
    $L[] = ['id' => ++$id, 'event' => $ev, 'message' => $msg, 'data' => $data, 'received_at' => (new DateTime($ago, $tz))->format('Y-m-d H:i:s'), 'ip' => '10.0.0.9'];
};
$edit = function (int $cid, string $ago, string $form) use ($e): void {
    if ($form === 'normalize') $e('normalize', 'Normalized changeType: edit/client → client.edit', ['original_changeType' => 'edit', 'entity_type' => 'client', 'normalized' => 'client.edit'], $ago);
    else $e('passthrough', "Event type 'client.edit' used as-is (no normalization)", [], $ago);
    $e('_debug', 'Services initialized', [], $ago);
    $e('client.edit', 'Received UCRM webhook: client.edit', ['entity_id' => $cid, 'uuid' => 'u-' . $cid . '-' . strlen($ago)], $ago);
};
$edit(101, '-3 hours', 'normalize');
$e('client.edit', 'ucrm_clients_cache refreshed for CRM #101', [], '-3 hours');
$e('client.edit', 'No local application for CRM #101 — sync skipped (cache was still refreshed)', [], '-3 hours');
$edit(101, '-2 hours', 'normalize');   // a lead converted: the synced line is the 5th after the notice
$e('client.edit', 'ucrm_clients_cache refreshed for CRM #101', [], '-2 hours');
$e('client.edit', '🔄 LEAD CONVERTED: CRM #101 (PLANT_FIRSTNAME PLANT_LASTNAME) is now a regular customer', [], '-2 hours');
$e('client.edit', 'Agent PLANT_AGENT notified of lead conversion for CRM #101', [], '-2 hours');
$e('client.edit', 'Customer PLANT_CUSTOMER notified of activation', [], '-2 hours');
$e('client.edit', 'CRM #101 synced to plugin: Lead → Regular Customer PLANT_SUMMARY', ['changes' => ['PLANT_CHANGE']], '-2 hours');
// 108: a cache refresh that failed, then a saved cache whose customer index failed — webhook.php:2414-2429 at 771a3c1
// logs "cache refresh failed: <the exception's text>" for either (review 3, XT3-3)
$edit(108, '-90 minutes', 'normalize');
$e('client.edit', 'cache refresh failed: PLANT_REFRESHERR 0700000212', [], '-90 minutes');
$edit(108, '-80 minutes', 'normalize');
$e('client.edit', 'ucrm_clients_cache refreshed for CRM #108', [], '-80 minutes');
$e('client.edit', 'cache refresh failed: PLANT_INDEXERR', [], '-80 minutes');
$edit(103, '-20 minutes', 'passthrough');
$e('client.edit', 'ucrm_clients_cache refreshed for CRM #103', [], '-20 minutes');
$e('client.edit', 'CRM #103 synced to plugin: Phone → +256 700 000 203 PLANT_SYNCED', ['changes' => ['PLANT_CHANGE']], '-20 minutes');
$edit(101, '-10 minutes', 'normalize');
$e('entity_unverified', 'client #101 could not be read from uCRM — event skipped, posted body not trusted', [], '-10 minutes');
$e('client.add', 'Received UCRM webhook: client.add', ['entity_id' => 102, 'uuid' => 'u-4'], '-5 minutes');
$e('client.add', 'Welcome sent to PLANT_WELCOMENAME', ['phone' => '256700000208'], '-5 minutes');
$w($D . '/webhook_log.json', array_reverse($L));
