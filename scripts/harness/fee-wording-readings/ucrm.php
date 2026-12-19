<?php
/**
 * ucrm.php — a fake uCRM API for the fee-wording-readings harness (php -S … ucrm.php). It logs every request's method,
 * URI and key to $UCRM_LOG and answers GET products, surcharges, clients/services, clients/services/<id>/service-
 * surcharges, invoices and quotes, honouring limit and offset (createdDateFrom is ignored: the reader filters itself).
 * Files in $UCRM_STATE change an answer:
 *   surobject / surraw   surcharges answers a JSON object / a body that is not JSON (default: an empty list)
 *   surlist              surcharges lists Support Charges (id 4) and another
 *   svcsc                service 206 carries Support Charges (by surcharge id 4), 203 a typed "Monthly support"
 *   svc404 / svc500x3    service-surcharges of 202 answers 404 / of 201, 202 and 203 answer 500
 *   invsc                two more invoices: a Support Charges line (product 31), and a typed "Monthly support" line
 *   inv100               exactly 100 invoices (a full page, then an empty one)
 *   invrepeat            invoices ignores the offset (every page is page 1)
 *   invnodate            one more invoice with no createdDate
 *   nokit                no kit invoice and no kit quotation
 *   listlabel            a quotation line's label is a list (the reader's cast raises a PHP warning)
 *   noservices           clients/services answers an empty list
 * Every name, number and text is fictitious; PLANT_* strings and 07000003xx must never reach the reader's output.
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
$limit = max(1, (int)($q['limit'] ?? 100)); $offset = $is('invrepeat') && $path === 'invoices' ? 0 : max(0, (int)($q['offset'] ?? 0));
$page = fn(array $rows) => json_encode(array_slice($rows, $offset, $limit));
$now = time();
$date = fn(float $daysAgo) => date('Y-m-d\TH:i:sO', (int)($now - $daysAgo * 86400 + 3600));
$item = fn(array $x) => $x + ['id' => random_int(1000, 9999), 'price' => 1000, 'quantity' => 1, 'unit' => 'Pc', 'tax1Id' => null, 'discountTotal' => 0];
$inv = function (int $id, float $daysAgo, int $status, array $items) use ($date, $item): array {
    return ['id' => $id, 'clientId' => 900 + $id % 7, 'number' => 'PLANT_INVNO' . $id, 'status' => $status, 'createdDate' => $date($daysAgo),
            'proforma' => false, 'total' => 1000, 'items' => array_map($item, $items)];
};
switch (true) {
    case $path === 'products':
        echo $page([['id' => 1, 'name' => 'Starlink Mini Kit', 'price' => 2549000], ['id' => 2, 'name' => 'Starlink Standard Kit', 'price' => 1744000],
            ['id' => 30, 'name' => 'Regulatory Fee', 'price' => 437036], ['id' => 31, 'name' => 'Support Charges', 'price' => 50000],
            ['id' => 5, 'name' => 'Travel Kit | Mini', 'price' => 1], ['id' => 6, 'name' => 'PLANT_PRODUCT', 'price' => 1],
            ['id' => 7, 'name' => 'Technical Support Visit', 'price' => 1]]);
        break;
    case $path === 'surcharges':
        if ($is('surraw')) { header('Content-Type: text/html'); echo '<html>PLANT_SURRAW</html>'; break; }
        if ($is('surobject')) { echo '{"PLANT_KEY":"PLANT_SUROBJ"}'; break; }
        echo $page($is('surlist') ? [['id' => 4, 'name' => 'Support Charges', 'price' => 50000, 'invoiceLabel' => 'Support Charges'], ['id' => 9, 'name' => 'PLANT_SURNAME', 'price' => 1]] : []);
        break;
    case $path === 'clients/services':
        $svc = fn(int $id, int $status) => ['id' => $id, 'clientId' => 900 + $id % 7, 'status' => $status, 'servicePlanId' => 3, 'name' => 'PLANT_SVCNAME', 'price' => 329000];
        echo $page($is('noservices') ? [] : [$svc(201, 1), $svc(202, 1), $svc(203, 3), $svc(204, 2), $svc(205, 0), $svc(206, 1)]);
        break;
    case (bool)preg_match('#^clients/services/([0-9]+)/service-surcharges$#', $path, $mm):
        $sid = (int)$mm[1];
        if ($is('svc404') && $sid === 202) { http_response_code(404); echo '{"code":404,"message":"PLANT_404BODY"}'; break; }
        if ($is('svc500x3') && in_array($sid, [201, 202, 203], true)) { http_response_code(500); echo '{"code":500,"message":"PLANT_500BODY"}'; break; }
        $r = [];
        if ($sid === 202) $r = [['id' => 1, 'surchargeId' => 9, 'invoiceLabel' => 'PLANT_LABEL antivirus', 'price' => 1000]];
        if ($is('svcsc') && $sid === 206) $r = [['id' => 2, 'surchargeId' => 4, 'invoiceLabel' => 'PLANT_TYPED', 'price' => 50000]];
        if ($is('svcsc') && $sid === 203) $r = [['id' => 3, 'surchargeId' => 9, 'invoiceLabel' => 'Monthly support PLANT_MS', 'price' => 50000]];
        echo json_encode($r);
        break;
    case $path === 'invoices':
        $L = [];
        $n = $is('inv100') ? 100 : 120;
        if ($is('inv100')) { for ($i = 0; $i < 100; $i++) $L[] = $inv(1 + $i, 1 + ($i % 80), 3, [['type' => 'service', 'label' => 'PLANT_PLANLABEL', 'serviceId' => 201]]); }
        else {
            for ($i = 0; $i < $n; $i++) $L[] = $inv(1 + $i, 1 + ($i % 80), 3, [['type' => 'service', 'label' => 'PLANT_PLANLABEL', 'serviceId' => 201 + $i % 3]]);
            if (!$is('nokit')) {
                $L[] = $inv(501, 10, 3, [['type' => 'product', 'productId' => 1, 'label' => 'Starlink Mini Kit'], ['type' => 'product', 'productId' => 30, 'label' => 'Regulatory Fee']]);
                $L[] = $inv(502, 11, 3, [['type' => 'product', 'productId' => 2, 'label' => 'Starlink Standard Kit', 'quantity' => 2], ['type' => 'product', 'productId' => 30, 'label' => 'PLANT_FEELABEL']]);   // the fee by its id, under a typed label
                $L[] = $inv(503, 12, 1, [['type' => 'custom', 'label' => 'Starlink Standard Kit']]);
                $L[] = $inv(504, 13, 1, [['type' => 'product', 'productId' => 2, 'label' => 'PLANT_TYPEDKIT'], ['type' => 'custom', 'label' => 'UCC fee PLANT_UCC']]);
                $L[] = $inv(505, 70, 3, [['type' => 'product', 'productId' => 1, 'label' => 'Starlink Mini Kit'], ['type' => 'product', 'productId' => 30, 'label' => 'Regulatory Fee']]);
            }
            $L[] = $inv(506, 14, 3, [['type' => 'product', 'productId' => 5, 'label' => 'Travel Kit | Mini']]);
            $L[] = $inv(507, 95, 3, [['type' => 'product', 'productId' => 31, 'label' => 'Support Charges']]);   // outside 90 days: skipped
            if ($is('invsc')) {
                $L[] = $inv(508, 20, 3, [['type' => 'service', 'serviceId' => 201, 'label' => 'PLANT_PLANLABEL'], ['type' => 'product', 'productId' => 31, 'label' => 'PLANT_SCLABEL']]);
                $L[] = $inv(509, 21, 4, [['type' => 'custom', 'label' => 'Monthly support PLANT_MS2']]);
            }
            if ($is('invnodate')) { $x = $inv(510, 1, 3, [['type' => 'custom', 'label' => 'PLANT_X']]); unset($x['createdDate']); $L[] = $x; }
        }
        echo $page($L);
        break;
    case $path === 'quotes':
        $qt = fn(int $id, float $daysAgo, int $status, array $items) => ['id' => $id, 'clientId' => 900 + $id % 7, 'status' => $status, 'createdDate' => $date($daysAgo),
            'items' => array_map($item, $items), 'notes' => 'PLANT_QNOTE'];
        $L = [$qt(601, 7, 1, [['label' => 'PLANT_PLANLABEL', 'quantity' => 1]])];
        if (!$is('nokit')) {
            $L[] = $qt(602, 5, 1, [['productId' => 2, 'label' => 'Starlink Standard Kit'], ['productId' => 30, 'label' => 'Regulatory Fee']]);
            $L[] = $qt(603, 6, 2, [['label' => 'Starlink Mini Kit'], ['label' => $is('listlabel') ? ['PLANT_LIST'] : 'PLANT_MOUNT']]);
            $L[] = $qt(604, 40, 1, [['productId' => 1, 'label' => 'Starlink Mini Kit']]);   // outside 30 days
            $L[] = $qt(605, 25, 1, [['productId' => 1, 'label' => 'Starlink Mini Kit']]);   // inside 30 days, outside 20
        }
        echo $page($L);
        break;
    default:
        http_response_code(404); echo '{"code":404,"message":"PLANT_404BODY"}';
}
return true;
