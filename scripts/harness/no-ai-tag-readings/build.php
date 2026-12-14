<?php
/**
 * build.php — the sandbox install for scripts/no-ai-tag-readings.{sh,php}: a plugin tree (given), its ucrm.json, its
 * data folder with a settings file, a book holding the three tables the reader reads (as SqliteStore lays them out:
 * ucrm_clients_cache and client_delta_sync_meta as row 0, kyc_applications one row per application) and a webhook
 * log. The book is made with plain PDO in rollback-journal mode, so a read-only read creates no file beside it.
 * Every name, number and text is fictitious; PLANT_* strings and the numbers must never reach the reader's output.
 *
 *   php build.php <plugin folder> <data folder> <fake uCRM base URL> [empty-cache]
 */
[$P, $D, $URL] = [rtrim($argv[1], '/'), rtrim($argv[2], '/'), rtrim($argv[3], '/')];
$emptyCache = ($argv[4] ?? '') === 'empty-cache';
@mkdir($D, 0755, true);
$w = function (string $f, $v): void { file_put_contents($f, json_encode($v, JSON_UNESCAPED_SLASHES | JSON_PRETTY_PRINT | JSON_UNESCAPED_UNICODE)); };
$w($P . '/ucrm.json', ['ucrmLocalUrl' => $URL . '/', 'ucrmPublicUrl' => $URL . '/', 'pluginAppKey' => 'PLANT_APPKEY_x9', 'pluginDataDir' => $D]);
file_put_contents($P . '/.deployed-commit', "771a3c1\n");
$w($D . '/config.json', ['tenant_profile' => 'uganda', 'currency_code' => 'UGX', 'timezone' => 'Africa/Kampala']);

@unlink($D . '/plugin.sqlite3');
$pdo = new PDO('sqlite:' . $D . '/plugin.sqlite3', null, null, [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]);
foreach (['ucrm_clients_cache', 'client_delta_sync_meta', 'kyc_applications'] as $t) $pdo->exec("CREATE TABLE [$t] (id INTEGER PRIMARY KEY, data TEXT NOT NULL)");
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
    $rec(107, ['tags' => [], 'contacts' => [['phone' => '12345'], ['name' => 'PLANT_NOPHONE']]]),
    // 108: an empty contacts list, no tags key
    $rec(108, ['contacts' => []]),
    'PLANT_STRAY',
];
if (!$emptyCache) $put('ucrm_clients_cache', 0, $cache); else $put('ucrm_clients_cache', 0, []);
$put('client_delta_sync_meta', 0, ['last_run_ts' => time() - 2 * 3600, 'last_run' => 'PLANT_META', 'count' => 3]);
$put('kyc_applications', 3, ['crm_client_id' => null, 'firstname' => 'PLANT_KYC3', 'is_lead' => true]);
$put('kyc_applications', 5, ['crm_client_id' => '999', 'firstname' => 'PLANT_KYC5', 'is_lead' => false]);
// 103 stored as a JSON number, as some writers leave it: the webhook still matches it (it compares as text)
$put('kyc_applications', 7, ['crm_client_id' => 103, 'firstname' => 'PLANT_KYC7', 'mobile' => '+256 700 000 203', 'is_lead' => true]);
$pdo = null;

// the webhook log: newest first, the install's local time (Kampala, no zone marker), as whLog writes it
$tz = new DateTimeZone('Africa/Kampala');
$at = fn(string $ago) => (new DateTime($ago, $tz))->format('Y-m-d H:i:s');
$e = function (int $id, string $ev, string $msg, array $data, string $ago) use ($at) {
    return ['id' => $id, 'event' => $ev, 'message' => $msg, 'data' => $data, 'received_at' => $at($ago), 'ip' => '10.0.0.9'];
};
$L = [
    $e(1, 'normalize', 'Normalized changeType: edit/client → client.edit', ['original_changeType' => 'edit', 'entity_type' => 'client', 'normalized' => 'client.edit'], '-3 hours'),
    $e(2, '_debug', 'Services initialized', [], '-3 hours'),
    $e(3, 'client.edit', 'Received UCRM webhook: client.edit', ['entity_id' => 101, 'uuid' => 'u-1'], '-3 hours'),
    $e(4, 'client.edit', 'ucrm_clients_cache refreshed for CRM #101', [], '-3 hours'),
    $e(5, 'client.edit', 'No local application for CRM #101 — sync skipped (cache was still refreshed)', [], '-3 hours'),
    $e(6, 'passthrough', "Event type 'client.edit' used as-is (no normalization)", [], '-20 minutes'),
    $e(7, '_debug', 'Services initialized', [], '-20 minutes'),
    $e(8, 'client.edit', 'Received UCRM webhook: client.edit', ['entity_id' => 103, 'uuid' => 'u-2'], '-20 minutes'),
    $e(9, 'client.edit', 'ucrm_clients_cache refreshed for CRM #103', [], '-20 minutes'),
    $e(10, 'client.edit', 'CRM #103 synced to plugin: Phone → +256 700 000 203 PLANT_SYNCED', ['changes' => ['PLANT_CHANGE']], '-20 minutes'),
    $e(11, 'normalize', 'Normalized changeType: edit/client → client.edit', ['original_changeType' => 'edit', 'entity_type' => 'client'], '-10 minutes'),
    $e(12, '_debug', 'Services initialized', [], '-10 minutes'),
    $e(13, 'client.edit', 'Received UCRM webhook: client.edit', ['entity_id' => 101, 'uuid' => 'u-3'], '-10 minutes'),
    $e(14, 'entity_unverified', 'client #101 could not be read from uCRM — event skipped, posted body not trusted', [], '-10 minutes'),
    $e(15, 'client.add', 'Received UCRM webhook: client.add', ['entity_id' => 102, 'uuid' => 'u-4'], '-5 minutes'),
    $e(16, 'client.add', 'Welcome sent to PLANT_WELCOMENAME', ['phone' => '256700000208'], '-5 minutes'),
];
$w($D . '/webhook_log.json', array_reverse($L));
