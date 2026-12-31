<?php
/**
 * fake-ucrm.php — the harness's uCRM, a router for `php -S`: it answers the four paths the plugin's reads use, and the
 * services list filtered by client (N-SU6's), from the fixtures build.php wrote (FAKE_FX), logs every request it is
 * sent (FAKE_LOG: "METHOD URI"), and answers anything but a GET with 405. The key must be the fixtures' key, or 401.
 * svc405: every clients/{id}/services GET answers 405, as a route that only takes POST would.
 */
$fx = json_decode((string)file_get_contents(getenv('FAKE_FX')), true);
$m = $_SERVER['REQUEST_METHOD'] ?? '?'; $uri = $_SERVER['REQUEST_URI'] ?? '?';
file_put_contents(getenv('FAKE_LOG'), $m . ' ' . $uri . "\n", FILE_APPEND);
header('Content-Type: application/json');
$say = function (int $code, $body): void { http_response_code($code); echo json_encode($body); exit; };
if ($m !== 'GET') $say(405, ['message' => 'not here']);
if (($_SERVER['HTTP_X_AUTH_APP_KEY'] ?? '') !== $fx['key']) $say(401, ['message' => 'Unauthorized']);
if (!empty($fx['down'])) $say(500, ['message' => 'down']);
if (!empty($fx['slow'])) sleep((int)$fx['slow']);
$path = (string)parse_url($uri, PHP_URL_PATH); parse_str((string)parse_url($uri, PHP_URL_QUERY), $q);
if (!preg_match('#^/api/v2\.1/(.*)$#', $path, $pm)) $say(404, ['message' => 'no such path']);
$p = $pm[1];
$cl = $fx['clients'];
if (preg_match('#^clients/([0-9]+)$#', $p, $mm)) {
    $c = $cl[$mm[1]] ?? null;
    if ($c === null) $say(404, ['message' => 'Client not found']);
    if (!empty($c['record_fails'])) $say(500, ['message' => 'error']);
    if (!empty($c['record_html'])) { header('Content-Type: text/html'); http_response_code(200); echo '<html>maintenance</html>'; exit; }
    $say(200, $c['record']);
}
if (preg_match('#^clients/([0-9]+)/services$#', $p, $mm)) {
    if (!empty($fx['svc405'])) $say(405, ['code' => 405, 'message' => 'Method Not Allowed']);
    $c = $cl[$mm[1]] ?? null;
    if ($c === null) $say(404, ['message' => 'Client not found']);
    if (!empty($c['services_fail'])) $say(500, ['message' => 'error']);
    $say(200, $c['services']);
}
if ($p === 'clients/services' && isset($q['clientId'])) {
    if (!empty($fx['coll_fail'])) $say(500, ['message' => 'error']);
    if (!empty($fx['unfiltered'])) { $all = []; foreach ($cl as $c) foreach ((array)$c['services'] as $r) $all[] = $r; $say(200, $all); }
    $c = $cl[(string)(int)$q['clientId']] ?? null;
    if ($c === null) $say(200, []);
    if (!empty($c['services_fail'])) $say(500, ['message' => 'error']);
    $say(200, $c['services'] ?? []);
}
if ($p === 'clients' && !empty($fx['list_fail'])) $say(500, ['message' => 'search failed']);
if ($p === 'clients' && isset($q['phone']) && !empty($fx['phone_fail'])) $say(500, ['message' => 'phone filter failed']);
if ($p === 'clients' && (isset($q['phone']) || (isset($q['search']) && !empty($fx['search_matches'])))) {
    $q['phone'] = $q['phone'] ?? $q['search'];
    $out = [];
    foreach ($cl as $c) foreach ($c['record']['contacts'] as $ct) {
        if (substr(preg_replace('/\D/', '', (string)$ct['phone']), -9) === (string)$q['phone']) { $out[] = $c['record']; break; }
    }
    $say(200, $out);
}
if ($p === 'clients' && isset($q['search'])) $say(200, []);
$say(404, ['message' => 'no such path']);
