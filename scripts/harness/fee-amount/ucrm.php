<?php
/**
 * ucrm.php — a fake uCRM API for the fee-amount harness (php -S … ucrm.php). It logs every request's method, URI and key
 * to $UCRM_LOG and answers GET products, honouring limit and offset. Files in $UCRM_STATE change the answer:
 *   rf-none    no product is named "Regulatory Fee"      rf-two    two are (one with extra spaces and capitals)
 *   rf-frac    its price is 437036.5                     rf-zero   its price is 0
 *   rf-string  its price is the string "437036"          rf-price2 its price is 450000
 *   rf-price3  its price is 460000 (the fw-wording harness's refreshed price)
 *   prod500    products answers HTTP 500                 repeat    every page is page 1 (the offset is ignored)
 *   many       250 products (two pages), the fee on the second
 * Every name and number is fictitious; PLANT_* strings must never be printed.
 */
$log = getenv('UCRM_LOG') ?: '/dev/null';
$st = rtrim((string)getenv('UCRM_STATE'), '/');
$m = $_SERVER['REQUEST_METHOD'] ?? '?';
$uri = $_SERVER['REQUEST_URI'] ?? '';
file_put_contents($log, $m . ' ' . $uri . ' key=' . ($_SERVER['HTTP_X_AUTH_APP_KEY'] ?? '-') . "\n", FILE_APPEND);
header('Content-Type: application/json');
$is = fn(string $f) => $st !== '' && is_file($st . '/' . $f);
if ($m !== 'GET') { http_response_code(405); echo '{"code":405}'; return true; }
$path = preg_replace('#^/api/v2\.1/#', '', (string)parse_url($uri, PHP_URL_PATH));
parse_str((string)parse_url($uri, PHP_URL_QUERY), $q);
if ($path !== 'products') { http_response_code(404); echo '{"code":404}'; return true; }
if ($is('prod500')) { http_response_code(500); echo '{"code":500,"message":"PLANT_ERRBODY"}'; return true; }
$rows = [
    ['id' => 2, 'name' => 'Starlink Standard Kit', 'price' => 2150000, 'unit' => 'Pc', 'notes' => 'PLANT_NOTE1'],
    ['id' => 5, 'name' => 'Professional Installation', 'price' => 200000, 'unit' => 'Pc'],
    ['id' => 42, 'name' => 'Regulatory Fee', 'price' => 437036, 'unit' => 'Time', 'notes' => 'PLANT_NOTE2'],
    ['id' => 43, 'name' => 'Support Charges', 'price' => 50000, 'unit' => 'Monthly'],
];
if ($is('rf-none')) $rows[2]['name'] = 'Regulatory Fee (old)';
if ($is('rf-frac')) $rows[2]['price'] = 437036.5;
if ($is('rf-zero')) $rows[2]['price'] = 0;
if ($is('rf-string')) $rows[2]['price'] = '437036';
if ($is('rf-price2')) $rows[2]['price'] = 450000;
if ($is('rf-price3')) $rows[2]['price'] = 460000;
if ($is('rf-two')) $rows[] = ['id' => 44, 'name' => '  regulatory   FEE ', 'price' => 400000, 'unit' => 'Time'];
if ($is('many')) {
    $fee = $rows[2]; unset($rows[2]); $rows = array_values($rows);
    for ($i = 0; $i < 246; $i++) $rows[] = ['id' => 1000 + $i, 'name' => 'PLANT_ITEM ' . $i, 'price' => 1000 + $i, 'unit' => 'Pc'];
    $rows[] = $fee;
}
$limit = max(1, (int)($q['limit'] ?? 100)); $offset = $is('repeat') ? 0 : max(0, (int)($q['offset'] ?? 0));
echo json_encode(array_slice($rows, $offset, $limit));
return true;
