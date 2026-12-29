<?php
/**
 * ucrm.php — a fake uCRM API for the account-answer-readings harness (php -S 127.0.0.1:<port> ucrm.php). It logs each
 * request's method, URI and key to $UCRM_LOG and answers GET alone, honouring limit, offset, clientId, statuses[], search
 * and direction; a phone= filter is ignored (every client comes back); billing, suspend and options answer 404.
 * Everything is fictitious: PLANT_* strings, the numbers 700 000 3xx, the ids (clients 489xx, services 482xx, invoices
 * 610xx, payments 630xx) and the 7-digit amounts must never be printed. A file in $UCRM_STATE (a name in
 * UCRM_STATE_LIST, for the in-memory check) changes an answer:
 *   signpos      accountBalance = outstanding − credit        map16       invoice statuses 2 unpaid, 3 partly, 4 paid
 *   newestfirst  a list asked with no direction: newest first susp3       48904's service at code 3, left out of the full list
 *   nofilter     invoices ignore statuses[]                   settings    options answers a list of settings
 *   feeline      a product and an invoice line named like a fee
 *   owesnone     48901 owes nothing                           clients500  the client list answers HTTP 500
 * and N-AC18's (the sign; every amount reused, none new):
 *   signzero     48904's credit equals what it owes: balance 0 signmixed   48904 signed outstanding − credit, 48901 not
 *   nobodyowes   no client owes anything                      clientsempty the client list answers []
 *   noout        the list rows carry no accountOutstanding    alonediff   a client read alone signs outstanding − credit
 * and round 1's (D4, D5):
 *   nobal        the list rows carry no accountBalance (a client read alone does)
 *   balnull      accountBalance is null everywhere            owecent     48903 owes 0.01, not above BalanceSign's 0.01
 * and round 2's (V4, V5):
 *   bal1null     48904's accountBalance null everywhere (48901's kept)
 *   alonenobal   a client read alone carries no accountBalance (the list rows do)
 *   alone404     clients/48904 answers HTTP 404 (the list still holds it)
 * and round 3's (R3-3):
 *   balkey       48904 carries no accountBalance, its balance under the key balance instead (the list and alone)
 * and round 4's (N4-3):
 *   nocredit     the list rows carry no accountCredit (a client read alone does)
 *   neither      48904's balance fits neither relation and is still negative (the list and alone)
 * Its dates stay relative to now: N-AC2, N-AC4, N-AC8 and N-AC15 compare them with the run's own clock (past due, an
 * end date past or not, 90 days, days late), so a fixed date would age them; N-AC18 reads no uCRM date.
 */
$log = (string)getenv('UCRM_LOG');
$st = rtrim((string)getenv('UCRM_STATE'), '/');
$sl = array_filter(explode(',', (string)getenv('UCRM_STATE_LIST')));
$m = $_SERVER['REQUEST_METHOD'] ?? '?';
$uri = $_SERVER['REQUEST_URI'] ?? '';
if ($log !== '') file_put_contents($log, $m . ' ' . $uri . ' key=' . ($_SERVER['HTTP_X_AUTH_APP_KEY'] ?? '-') . "\n", FILE_APPEND);
header('Content-Type: application/json');
$GLOBALS['UCRM_CODE'] = 200;
$fail = function (int $code): void { http_response_code($code); $GLOBALS['UCRM_CODE'] = $code; echo '{"code":' . $code . ',"message":"PLANT_ERRBODY"}'; };
$is = fn(string $f) => in_array($f, $sl, true) || ($st !== '' && is_file($st . '/' . $f));
if ($m !== 'GET') { $fail(405); return true; }
$path = preg_replace('#^/api/v2\.1/#', '', (string)parse_url($uri, PHP_URL_PATH));
parse_str((string)parse_url($uri, PHP_URL_QUERY), $q);
$now = time();
$date = fn(float $daysAgo) => date('Y-m-d\TH:i:sO', (int)($now - $daysAgo * 86400));
$limit = max(1, (int)($q['limit'] ?? 100));
$offset = max(0, (int)($q['offset'] ?? 0));
$page = fn(array $rows) => json_encode(array_values(array_slice($rows, $offset, $limit)));
$owes = !$is('owesnone') && !$is('nobodyowes');
// the clients: contacts, money (out = accountOutstanding, cr = accountCredit) and the rest
$C = [
    48901 => ['contacts' => [['phone' => '+256 700 000 311', 'isBilling' => true]], 'out' => $owes ? 2235542 : 0, 'cr' => 0],
    48902 => ['contacts' => [['phone' => '+256 700 000 312', 'isBilling' => false]], 'out' => 0, 'cr' => 5017771],
    48903 => ['contacts' => [['phone' => null, 'phones' => [['number' => '0700 000 313']]], ['phone' => '+256 700 000 323']], 'out' => $is('owecent') ? 0.01 : 0, 'cr' => 0],
    48904 => ['contacts' => [['phone' => '+256 700 000 314']], 'phone' => '+256 700 000 315', 'out' => $is('nobodyowes') ? 0 : 3117771, 'cr' => $is('signzero') ? 3117771 : 0],
    48905 => ['contacts' => [['phone' => '+256 700 000 314']], 'isLead' => true, 'out' => 0, 'cr' => 0],
    48906 => ['contacts' => [['phone' => '+256 700 000 316']], 'isArchived' => true, 'out' => 0, 'cr' => 0],
    48907 => ['contacts' => [['phone' => '+256 700 000 317']], 'org' => 2, 'cur' => 'USD', 'tags' => [['id' => 84, 'name' => 'NO_AUTO_BLOCK']], 'out' => 0, 'cr' => 0],
    48908 => ['contacts' => [['phone' => '+256 700 000 318', 'mobile' => '+256 700 000 311']], 'out' => 0, 'cr' => 0],
    48909 => ['contacts' => [['phone' => '+211 700 000 312']], 'isLead' => true, 'out' => 0, 'cr' => 0],   // 48902's nine digits, another country
];
$client = function (int $id, bool $alone = false) use ($C, $is): array {   // $alone: clients/<id>, not a list row
    $d = $C[$id];
    $pos = $is('signpos') || ($is('signmixed') && $id === 48904) || ($alone && $is('alonediff'));
    $r = ['id' => $id, 'firstName' => 'PLANT_FIRST', 'lastName' => 'PLANT_LAST' . $id, 'companyName' => null, 'clientType' => 1,
            'isLead' => $d['isLead'] ?? false, 'isArchived' => $d['isArchived'] ?? false, 'isActive' => true,
            'organizationId' => $d['org'] ?? 1, 'currencyCode' => $d['cur'] ?? 'UGX', 'phone' => $d['phone'] ?? null,
            'accountBalance' => $pos ? $d['out'] - $d['cr'] : $d['cr'] - $d['out'], 'accountOutstanding' => $d['out'], 'accountCredit' => $d['cr'],
            'tags' => $d['tags'] ?? [], 'street1' => 'PLANT_STREET',
            'contacts' => array_map(fn(array $c) => $c + ['email' => 'PLANT_MAIL@example.com', 'name' => 'PLANT_CONTACT'], $d['contacts'])];
    if (!$alone && $is('noout')) unset($r['accountOutstanding']);
    if ($is('balnull') || ($is('bal1null') && $id === 48904)) $r['accountBalance'] = null;
    if (!$alone && $is('nobal')) unset($r['accountBalance']);
    if ($alone && $is('alonenobal')) unset($r['accountBalance']);
    if ($is('balkey') && $id === 48904) { $r['balance'] = $r['accountBalance']; unset($r['accountBalance']); }
    // round 4, N4-3: nocredit, the list rows carry no accountCredit (a client read alone does); neither, 48904's balance
    // 1000000 below credit − outstanding, so it fits neither relation and still reads negative (the list and alone)
    if (!$alone && $is('nocredit')) unset($r['accountCredit']);
    if ($is('neither') && $id === 48904) $r['accountBalance'] -= 1000000;
    return $r;
};
// the services: [id, client, code]
$S = [[48201, 48901, 1], [48202, 48902, 1], [48203, 48903, 1], [48204, 48904, $is('susp3') ? 3 : 1], [48206, 48906, 2], [48207, 48907, 1],
      [48208, 48908, 1], [48209, 48908, 2]];
$svc = fn(array $r) => ['id' => $r[0], 'clientId' => $r[1], 'status' => $r[2], 'name' => 'PLANT_SVCNAME', 'servicePlanName' => 'PLANT_PLAN',
    'servicePlanId' => 3, 'price' => 3291177, 'totalPrice' => $r[0] === 48207 ? 3291178 : 3291177, 'hasIndividualPrice' => $r[0] === 48207,
    'currencyCode' => 'UGX', 'activeFrom' => $date(400), 'activeTo' => $r[2] === 2 ? $date(30) : null, 'invoicingStart' => $date(400),
    'invoicingPeriodType' => 1, 'lastInvoicedDate' => $date(10), 'prepaid' => false, 'suspensionReasonId' => null, 'fullAddress' => 'PLANT_ADDRESS'];
// the invoices: [id, client, created days ago, kind, due days ago]
$I = [[61001, 48901, 120, 'paid', 113], [61002, 48901, 40, $owes ? 'unpaid' : 'paid', 33], [61003, 48901, 10, $owes ? 'partly' : 'paid', 3],
      [61004, 48902, 70, 'paid', 63], [61005, 48902, 35, 'paid', 28], [61006, 48903, 65, 'paid', 58], [61007, 48903, 34, 'paid', 27],
      [61008, 48904, 80, 'paid', 73], [61009, 48904, 47, 'unpaid', 40], [61010, 48906, 200, 'paid', 193], [61011, 48907, 20, 'paid', 13],
      [61012, 48908, 60, 'paid', 53], [61013, 48908, 30, 'paid', 23]];
$code = $is('map16') ? ['unpaid' => 2, 'partly' => 3, 'paid' => 4] : ['unpaid' => 1, 'partly' => 2, 'paid' => 3];
$inv = function (array $r) use ($date, $code, $is): array {
    [$id, $cid, $ago, $kind, $due] = $r;
    $total = $kind === 'partly' ? 2117771 : ($kind === 'unpaid' ? ($id === 61009 ? 3117771 : 1117771) : 4117771);
    $paid = $kind === 'paid' ? $total : ($kind === 'partly' ? 1000000 : 0);
    $items = [['id' => 70000 + $id % 1000, 'type' => 'service', 'label' => 'PLANT_LINE' . $id, 'price' => $total, 'quantity' => 1]];
    if ($is('feeline') && $id === 61003) $items[] = ['id' => 79999, 'type' => 'custom', 'label' => 'PLANT_FEE Reconnection fee', 'price' => 1, 'quantity' => 1];
    return ['id' => $id, 'clientId' => $cid, 'number' => 'PLANT_INV' . $id, 'status' => $code[$kind], 'createdDate' => $date($ago), 'dueDate' => $date($due),
            'total' => $total, 'amountPaid' => $paid, 'amountToPay' => $total - $paid, 'currencyCode' => $cid === 48907 ? 'USD' : 'UGX',
            'organizationId' => 1, 'notes' => 'PLANT_NOTE', 'items' => $items];
};
// the payments: [id, client, created days ago]
$P = [[63001, 48901, 50], [63002, 48901, 20], [63003, 48902, 30], [63004, 48903, 90], [63005, 48903, 60], [63006, 48903, 31], [63007, 48904, 70], [63008, 48904, 45]];
$pay = fn(array $r) => ['id' => $r[0], 'clientId' => $r[1], 'createdDate' => $date($r[2]), 'amount' => 4117771, 'currencyCode' => 'UGX',
    'note' => 'PLANT_PAYNOTE', 'methodId' => 'PLANT_METHOD'];
// oldest first; newest first when asked (direction=DESC), or by default under newestfirst
$order = function (array $rows) use ($q, $is): array {
    usort($rows, fn($a, $b) => strcmp($a['createdDate'], $b['createdDate']) ?: $a['id'] <=> $b['id']);
    $dir = strtoupper((string)($q['direction'] ?? ''));
    return $dir === 'DESC' || ($dir === '' && $is('newestfirst')) ? array_reverse($rows) : $rows;
};
$byClient = fn(array $rows) => isset($q['clientId']) ? array_values(array_filter($rows, fn($r) => $r['clientId'] === (int)$q['clientId'])) : $rows;
$byStatus = fn(array $rows) => isset($q['statuses']) ? array_values(array_filter($rows, fn($r) => in_array($r['status'], array_map('intval', (array)$q['statuses']), true))) : $rows;
switch (true) {
    case $path === 'clients':
        if ($is('clients500')) { $fail(500); break; }
        if ($is('clientsempty') && !isset($q['search'])) { echo '[]'; break; }
        $rows = array_map($client, array_keys($C));
        if (isset($q['search'])) {
            $sg = (string)$q['search'];
            $rows = array_values(array_filter($rows, function (array $c) use ($sg): bool {
                foreach ($c['contacts'] as $ct) {
                    $ps = [$ct['phone'] ?? '', $ct['mobile'] ?? ''];
                    foreach ($ct['phones'] ?? [] as $p) $ps[] = $p['number'] ?? '';
                    foreach ($ps as $p) if (strpos((string)preg_replace('/\D/', '', (string)$p), $sg) !== false) return true;
                }
                return false;
            }));
        }
        echo $page($rows);
        break;
    case (bool)preg_match('#^clients/([0-9]+)$#', $path, $mm):
        if (!isset($C[(int)$mm[1]]) || ($is('alone404') && (int)$mm[1] === 48904)) { $fail(404); break; }
        echo json_encode($client((int)$mm[1], true));
        break;
    case $path === 'clients/services':
        $rows = $byStatus(array_map($svc, $S));
        if (!isset($q['statuses']) && $is('susp3')) $rows = array_values(array_filter($rows, fn($s) => $s['status'] !== 3));
        echo $page($byClient($rows));
        break;
    case $path === 'invoices':
        $rows = $byClient(array_map($inv, $I));
        if (!$is('nofilter')) $rows = $byStatus($rows);
        echo $page($order($rows));
        break;
    case $path === 'payments':
        echo $page($order($byClient(array_map($pay, $P))));
        break;
    case $path === 'products':
        $rows = [['id' => 1, 'name' => 'PLANT_PRODUCT Kit', 'price' => 2549117], ['id' => 30, 'name' => 'Regulatory Fee', 'price' => 4370361]];
        if ($is('feeline')) $rows[] = ['id' => 40, 'name' => 'PLANT_PRODUCT Late fee', 'price' => 1];
        echo $page($rows);
        break;
    case $path === 'options' && $is('settings'):
        echo json_encode([['code' => 'SUSPEND_ENABLED', 'value' => true], ['code' => 'SUSPENSION_DELAY_DAYS', 'value' => 7],
                          ['code' => 'LATE_FEE_ACTIVE', 'value' => false], ['code' => 'LATE_FEE_PRICE', 'value' => 'PLANT_LATEFEE 3117771'],
                          ['code' => 'PLANT key', 'value' => 1], ['code' => 'INVOICE_TIME_HOUR', 'value' => 9]]);
        break;
    default:
        $fail(404);
}
return true;
