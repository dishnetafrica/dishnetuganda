<?php
/**
 * ucrm.php — a fake uCRM API for the no-ai-tag-readings harness (php -S … ucrm.php). It logs every request's method,
 * path and key to $UCRM_LOG and answers GET client-tags and GET clients/<id> for clients 101 to 104. Files in
 * $UCRM_STATE change an answer: tags404 (client-tags answers 404), empty101 (clients/101 answers 200 with no body),
 * rename19 (tag 19 carries another name, everywhere), nulls (clients/102's tags and contacts and clients/103's isLead
 * are null), listname (in client-tags, tag 5's name is a list: the reader's (string) cast raises a PHP warning). Any
 * other client id answers 404 with a planted body.
 * Every name, number and text is fictitious; PLANT_* strings and the numbers must never reach the reader's output.
 */
$log = getenv('UCRM_LOG') ?: '/dev/null';
$st = rtrim((string)getenv('UCRM_STATE'), '/');
$m = $_SERVER['REQUEST_METHOD'] ?? '?';
$uri = $_SERVER['REQUEST_URI'] ?? '';
file_put_contents($log, $m . ' ' . $uri . ' key=' . ($_SERVER['HTTP_X_AUTH_APP_KEY'] ?? '-') . "\n", FILE_APPEND);
header('Content-Type: application/json');
$path = preg_replace('#^/api/v2\.1/#', '', (string)parse_url($uri, PHP_URL_PATH));
$is = fn(string $f) => $st !== '' && is_file($st . '/' . $f);
$n19 = $is('rename19') ? 'PLANT_TAGNAME19' : 'No Auto Reply';
if ($m !== 'GET') { http_response_code(405); echo '{"code":405}'; return true; }
$tag = fn(int $id, string $name) => ['id' => $id, 'name' => $name, 'colorBackground' => '#cccccc', 'colorText' => '#000000'];
$base = fn(int $id) => ['id' => $id, 'firstName' => 'PLANT_FIRST' . $id, 'lastName' => 'PLANT_LAST', 'username' => 'PLANT_USER',
    'clientType' => 1, 'isLead' => false, 'street1' => 'PLANT_STREET', 'registrationDate' => '2026-11-01T10:00:00+0300'];
switch ($path) {
    case 'client-tags':
        if ($st !== '' && is_file($st . '/tags404')) { http_response_code(404); echo '{"code":404,"message":"PLANT_404BODY"}'; break; }
        $t5 = $is('listname') ? ['id' => 5, 'name' => ['PLANT_LISTNAME'], 'colorBackground' => '#cccccc', 'colorText' => '#000000'] : $tag(5, 'PLANT_TAG_A');
        echo json_encode([$t5, $tag(19, $n19), $tag(20, 'no auto reply'), $tag(84, 'PLANT_TAG_B')]);
        break;
    case 'clients/101':
        if ($st !== '' && is_file($st . '/empty101')) break;
        echo json_encode($base(101) + [
            'phone' => null, 'telephone' => '', 'email' => 'PLANT@example.invalid',
            'tags' => [$tag(19, $n19), $tag(7, 'PLANT_TAG_C')],
            'attributes' => [['id' => 3, 'customAttributeId' => 3, 'key' => 'kit', 'name' => 'Kit', 'value' => 'PLANT_ATTR']],
            'contacts' => [
                ['id' => 1, 'name' => 'PLANT_CONTACT', 'email' => 'PLANT@example.invalid', 'phone' => '+256 700 000 201', 'isBilling' => true],
                ['id' => 2, 'name' => 'PLANT_CONTACT2', 'phone' => null, 'mobile' => '0700000202', 'phones' => [['number' => '+256700000209', 'type' => 'PLANT_TYPE']]],
            ],
        ]);
        break;
    case 'clients/102':   // untagged: the tag field sent empty, contacts left out
        echo json_encode($base(102) + ($is('nulls') ? ['tags' => null, 'contacts' => null] : ['tags' => []]));
        break;
    case 'clients/103':   // the test client: its application says lead, uCRM says not
        echo json_encode(($is('nulls') ? ['isLead' => null] : []) + $base(103) + ['tags' => [], 'contacts' => [['id' => 7, 'name' => 'PLANT_STAFF', 'phone' => '0700000203']]]);
        break;
    case 'clients/104':   // a client that does not carry the tag
        echo json_encode($base(104) + ['tags' => [$tag(5, 'PLANT_TAG_A')], 'contacts' => []]);
        break;
    default:
        http_response_code(404); echo '{"code":404,"message":"PLANT_404BODY"}';
}
return true;
