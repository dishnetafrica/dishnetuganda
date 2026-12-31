<?php
/**
 * fake-ucrm.php — the harness's uCRM, a router for `php -S`: it answers the four paths the plugin's reads use, and the
 * services list filtered by client (N-SU6's), from the fixtures build.php wrote (FAKE_FX), logs every request it is
 * sent (FAKE_LOG: "METHOD URI"), and answers anything but a GET with 405. The key must be the fixtures' key, or 401.
 * svc405: every clients/{id}/services GET answers 405, as a route that only takes POST would (but svc405_except's);
 * svc500_for's answers 500 (svc500_all: every one; svc500_ids: each listed); svc_html: every one answers 200 with an HTML page. The services list
 * (coll_*): see build.php; coll_keyed: each answer an object of its rows keyed by id (an empty list stays []);
 * coll_status: that client's rows given code 3. coll_big's 99 extra rows are on clients/{id}/services too, so the two
 * reads agree and only the page of 100 is in question.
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
    $sid = (int)$mm[1];
    if (!empty($fx['svc500_all']) || (!empty($fx['svc500_for']) && $sid === (int)$fx['svc500_for'])
        || in_array($sid, (array)($fx['svc500_ids'] ?? []), true)) $say(500, ['message' => 'error']);
    if (!empty($fx['svc405']) && $sid !== (int)($fx['svc405_except'] ?? 0)) $say(405, ['code' => 405, 'message' => 'Method Not Allowed']);
    if (!empty($fx['svc_html'])) { header('Content-Type: text/html'); http_response_code(200); echo '<html>maintenance</html>'; exit; }
    $c = $cl[$mm[1]] ?? null;
    if ($c === null) $say(404, ['message' => 'Client not found']);
    if (!empty($c['services_fail'])) $say(500, ['message' => 'error']);
    $rows = $c['services'];
    if (!empty($fx['coll_big']) && $sid === (int)$fx['coll_big'] && is_array($rows))   // the same 99 rows on both paths
        for ($i = 0; $i < 99; $i++) $rows[] = ['id' => 90000 + $i, 'clientId' => $sid, 'name' => 'PLANT_SVC_BIG', 'servicePlanName' => 'PLANT_PLAN', 'status' => 2];
    $say(200, $rows);
}
if ($p === 'clients/services' && isset($q['clientId'])) {
    $qid = (int)$q['clientId'];
    if (!empty($fx['coll_fail'])) $say(500, ['message' => 'error']);
    if (!empty($fx['coll_fail_for']) && $qid === (int)$fx['coll_fail_for']) $say(500, ['message' => 'error']);
    if (!empty($fx['coll_empty'])) $say(200, []);
    if (!empty($fx['coll_obj'])) $say(200, ['code' => 0, 'message' => 'ok']);
    if (!empty($fx['unfiltered'])) { $all = []; foreach ($cl as $c) foreach ((array)$c['services'] as $r) $all[] = $r; $say(200, $all); }
    $c = $cl[(string)$qid] ?? null;
    if ($c === null) $say(200, []);
    if (!empty($c['services_fail'])) $say(500, ['message' => 'error']);
    $rows = (array)($c['services'] ?? []);
    if (!empty($fx['coll_noclient'])) $rows = array_map(function ($r) { unset($r['clientId']); return $r; }, $rows);
    if (!empty($fx['coll_strid'])) $rows = array_map(function ($r) { $r['clientId'] = (string)$r['clientId']; return $r; }, $rows);
    if (!empty($fx['coll_omit']) && $qid === (int)$fx['coll_omit']) $rows = array_values(array_filter($rows, fn($r) => $r['status'] !== 5));
    if (!empty($fx['coll_big']) && $qid === (int)$fx['coll_big'])
        for ($i = 0; $i < 99; $i++) $rows[] = ['id' => 90000 + $i, 'clientId' => $qid, 'name' => 'PLANT_SVC_BIG', 'servicePlanName' => 'PLANT_PLAN', 'status' => 2];
    if (!empty($fx['coll_status']) && $qid === (int)$fx['coll_status']) $rows = array_map(function ($r) { $r['status'] = 3; return $r; }, $rows);
    if (!empty($fx['coll_keyed']) && $rows !== []) $rows = array_combine(array_map(fn($r) => (string)$r['id'], $rows), $rows);
    $say(200, $rows);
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
