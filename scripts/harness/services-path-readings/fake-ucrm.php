<?php
/**
 * fake-ucrm.php — the harness's uCRM, a router for `php -S`: it answers the paths scripts/services-path-readings.php
 * asks, from the fixtures build.php wrote (FAKE_FX), logs every request it is sent (FAKE_LOG: "METHOD URI"), and answers
 * anything but a GET with 405. The key (X-Auth-App-Key, or x-auth-token for the manual configuration) must be the
 * fixtures' key, or 401. The variants are build.php's; each is named where it acts.
 *   clients/{id}                              the record (404 when there is none)
 *   clients/{id}/services                     405 for every client, as a route that only takes POST (percli: the rows)
 *   clients/services?clientId=N&limit=100     the filtered path (a): that client's rows ([] for a client it has not)
 *   clients/services?clientId=N&statuses[]=k&limit=100   (c): that client's rows at code k
 *   clients/services?clientId=N&status[]=1    (d): status[] is not a filter here: that client's rows (d-honour: code 1)
 *   clients/services?clientId=N&statuses[]=1  (d): that client's rows at code 1
 *   clients/services?limit=500&offset=n       (b): every row, paged
 *   clients/services?statuses[]=k&limit=1     the first row at code k, hidden from (b) or not
 *   clients?phone= / clients?search=          the clients whose contact's last nine digits are the needle (search: none)
 *   clients?limit=500&offset=n                the client list, paged (bigcl: 600 more records, ids 770001-770600, no
 *                                             contact; cl2fail: page 2 answers 500; clodd: 6005's record with a string id)
 *   round 2: recnojson / recnoid (6011's record a 2xx that is not JSON / a JSON object with no id), c500k1 ((c) for
 *   6001 at code 1 answers 500), aomit6001 ((a) leaves out 6001's code-1 row), bstrlead ((b) gives 6005's rows a string
 *   clientId)
 *   round 3: cempty5 ((c) at code 5 answers []), probe-empty5 (asked by code, code 5 answers []), crefk1 ((c) for 6001
 *   at code 1 gives its row a string status), d500 ((d)'s status[]=1 for 6001 answers 500), dref ((d)'s status[]=1
 *   gives every row a string status), dsi ((d)'s statuses[]=1 ignores statuses[])
 *   round 4 (the mutation sweep): anc / p2nc (6002's (a) / its clients/6002/services cut short: a Content-Length never
 *   reached, which cURL reports as an error, the reader's "no connection"), p2ncall (every clients/{id}/services cut
 *   short), altpc (every clients/{id}/services cut short, every clientId= read HTTP 500), phone500 / search500 /
 *   phonenojson (the number search by phone answering 500, by name answering 500, by phone a 2xx page of HTML), bnojson /
 *   bobject (the full list answering HTML / a JSON object), probeobj (asked by code, a JSON object), probestr3 (asked by
 *   code 3, its row with a string clientId), cempty1 ((c) for 6001 at code 1 answers []), dupb / code10 / codes11 /
 *   bbigid (the full list alone with 6001's first row twice / a row at code 10 for 6001 / a row at each code 0-10 for
 *   clients 7700-7710 / a row at code 8 for an 11-digit client id); a client marked archived (build.php's arclead) is
 *   left out of the client list; arc404 (its record answers 404); bigb and b-endless put their clients 770001-770600
 *   in the client list, as bigcl does
 *   round 16 (Q11, root docs/83 §5): r400k9 / r400k3 / r400k7 (asked by code, and every (c), at code 9 / 3 / 7 answer
 *   HTTP 400: 2 Jan 2027's shape at 9), p400k9 (the probe alone at 9), c400k9 (every (c) alone at 9), probe500k8 (asked
 *   by code 8, HTTP 500), c500k6 (every (c) at code 6 answers 500), a9 ((a) gives 6001 a row at code 9 too), b9 (the
 *   full list and the probe hold a row at code 9 for 6001); the extras (dupb, code10, codes11, bbigid, b9) are in the
 *   probe's answer as in the full list's, so the probe form's control sees what the list shows; round 17: c500k0
 *   (every (c) at code 0 answers 500), probe-other3 (asked by code 3, a code the full list shows, one row at code 1),
 *   cign9 (6001's (c) at code 4 answers one row at code 9 that its (a) lacks: statuses[] ignored there); round 18:
 *   probe-empty1 (asked by code, code 1 answers []: with only10 keep1 bomit6001, code 1 is left out of the full list
 *   and the probe alike, so no code reads "LEAVES OUT" and the probe form's control is shown at no code); round 21:
 *   ctlout1 (asked by code 1, a code the full list shows, one row at code 1 of client 6099, id 69995, which the full
 *   list does not hold and no client's own answer holds: the probe form's control holds, and its row is one the list
 *   lacks), cign5 (6001's (c) at code 4 answers one row of its own at code 5, id 69996, that no other answer holds:
 *   statuses[] ignored there; with omit5both cempty5 probe-empty5, no other answer holds a row at code 5); round 22:
 *   ctlnoid1 / ctlstrid1 (asked by code 1, one row at code 1 of client 6099, which the full list holds no row for, with
 *   no id / with the string id "69997": a row the probe form's control cannot match), ctlfresh1 (asked by code 1, a row
 *   of 6001's at code 1 with id 69998, which no answer holds, while the full list keeps 6001's own code-1 row 60010),
 *   ctlcross1 (asked by code 1, the id of 6009's code-1 row, 60090, which the full list holds for 6009, under client
 *   6001, whose code-1 row the list holds too: the list holds that id, and a row at code 1 for 6001, but not both
 *   together), ctlout2 (asked by code 2, ctlout1's row at code 2: client 6099, id 69995), cignlead (6005's (c) at
 *   code 1 — uCRM's lead's — answers a row of its own at code 1, id 69999, and one at code 2, id 69992, that no other
 *   answer holds: statuses[] ignored there); round 23: cignlead4 (6005's (c) at code 4, a code not live, answers
 *   cignlead's two rows: statuses[] ignored there), cref4lead (6005's (c) at 4 answers its own code-1 row, id 69999,
 *   and one of id 69992 with the string status "4": refused by the rule), dreflead (6005's (d) status[]=1 answers
 *   the same code-1 row and one of id 69992 with the string status "1": refused by the rule), dsilead (6005's (d)
 *   statuses[]=1 answers the code-1 row and one at code 2, id 69992: statuses[]=1 itself ignored), pf0lead (asked by
 *   code 0, a code the full list does not show, the lead's code-1 row, id 69999: statuses[] ignored), probeobj0
 *   (asked by code 0, a JSON object), ctl2lead (asked by code 2, a code the full list shows, not live, the lead's
 *   code-1 row, id 69999: a row of another code), ctlobj2 (asked by code 2, a JSON object), ctl500k2 (asked by code
 *   2, HTTP 500); no other answer holds 69999 or 69992
 *   /__spr_nonce                              this harness's nonce (FAKE_NONCE), not logged: the guard's proof that the
 *                                             server on the port is this fake and nothing else
 */
$m = $_SERVER['REQUEST_METHOD'] ?? '?'; $uri = $_SERVER['REQUEST_URI'] ?? '?';
if ($uri === '/__spr_nonce') { header('Content-Type: text/plain'); echo (string)getenv('FAKE_NONCE'); exit; }
$fx = json_decode((string)file_get_contents(getenv('FAKE_FX')), true);
file_put_contents(getenv('FAKE_LOG'), $m . ' ' . $uri . "\n", FILE_APPEND);
header('Content-Type: application/json');
$say = function (int $code, $body): void { http_response_code($code); echo json_encode($body); exit; };
if ($m !== 'GET') $say(405, ['message' => 'not here']);
if (($_SERVER['HTTP_X_AUTH_APP_KEY'] ?? ($_SERVER['HTTP_X_AUTH_TOKEN'] ?? '')) !== $fx['key']) $say(401, ['message' => 'Unauthorized']);
if (!empty($fx['down'])) $say(500, ['message' => 'down']);
if (!empty($fx['slow'])) sleep(1);
$path = (string)parse_url($uri, PHP_URL_PATH); $query = (string)parse_url($uri, PHP_URL_QUERY);
if (!preg_match('#^/api/v2\.1/(.*)$#', $path, $pm)) $say(404, ['message' => 'no such path']);
$p = $pm[1];
parse_str($query, $q);
$cl = $fx['clients'];
$rowsOf = function (int $cid) use ($cl): array { return (array)($cl[(string)$cid]['services'] ?? []); };
// round 4: an answer cut short, and answers that are not what was asked for (each named in the header)
$cut = function (): void { header('Content-Length: 500'); echo '[{"id":1'; flush(); exit; };
$isA = $p === 'clients/services' && isset($q['clientId']) && !isset($q['statuses']) && !isset($q['status']);
$isB = $p === 'clients/services' && !isset($q['clientId']) && !isset($q['statuses']);
$isProbe = $p === 'clients/services' && !isset($q['clientId']) && isset($q['statuses']) && is_array($q['statuses']);
if (!empty($fx['anc']) && $isA && (int)$q['clientId'] === 6002) $cut();
if (!empty($fx['p2nc']) && $p === 'clients/6002/services') $cut();
if ((!empty($fx['p2ncall']) || !empty($fx['altpc'])) && preg_match('#^clients/[0-9]+/services$#', $p)) $cut();
if (!empty($fx['altpc']) && $p === 'clients/services' && isset($q['clientId'])) $say(500, ['message' => 'error']);
if (!empty($fx['phone500']) && $p === 'clients' && isset($q['phone'])) $say(500, ['message' => 'error']);
if (!empty($fx['search500']) && $p === 'clients' && isset($q['search'])) $say(500, ['message' => 'error']);
if (!empty($fx['phonenojson']) && $p === 'clients' && isset($q['phone'])) { http_response_code(200); header('Content-Type: text/html'); echo '<html>x</html>'; exit; }
if (!empty($fx['bnojson']) && $isB) { http_response_code(200); header('Content-Type: text/html'); echo '<html>maintenance</html>'; exit; }
if (!empty($fx['bobject']) && $isB) $say(200, ['message' => 'ok']);
if (!empty($fx['probeobj']) && $isProbe) $say(200, ['message' => 'ok']);
if (!empty($fx['probestr3']) && $isProbe && (int)$q['statuses'][0] === 3) {
    foreach ($cl as $c) foreach ((array)$c['services'] as $r) if ($r['status'] === 3) { $r['clientId'] = (string)$r['clientId']; $say(200, [$r]); }
    $say(200, []);
}
if (!empty($fx['cempty1']) && $p === 'clients/services' && (int)($q['clientId'] ?? 0) === 6001 && isset($q['statuses'], $q['limit']) && (int)$q['statuses'][0] === 1) $say(200, []);
if (!empty($fx['arc404']) && $p === 'clients/6014') $say(404, ['message' => 'Client not found']);
$all = function () use ($cl, $fx): array {
    $out = [];
    foreach ($cl as $c) foreach ((array)$c['services'] as $r) $out[] = $r;
    if (!empty($fx['bigb'])) for ($i = 1; $i <= 600; $i++) $out[] = ['id' => 990000 + $i, 'clientId' => 770000 + $i, 'name' => 'PLANT_SVC_BIG', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1];
    return $out;
};
// the rows the full list alone holds (no client's own answer has them): in the probe's answer too (round 16)
$extra = function () use ($cl, $fx): array {
    $x = fn(int $i, int $c, int $k): array => ['id' => $i, 'clientId' => $c, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => $k];
    $o = [];
    if (!empty($fx['dupb'])) $o[] = $cl['6001']['services'][0];
    if (!empty($fx['code10'])) $o[] = $x(69991, 6001, 10);
    if (!empty($fx['codes11'])) for ($k = 0; $k <= 10; $k++) $o[] = $x(69800 + $k, 7700 + $k, $k);
    if (!empty($fx['bbigid'])) $o[] = $x(69990, 12345678901, 8);
    if (!empty($fx['b9'])) $o[] = $x(69993, 6001, 9);
    return $o;
};
// round 16: HTTP 400 by code, as uCRM answered statuses[]=9 on 2 Jan 2027 (root docs/83 §7.5)
$r400 = fn(int $k): bool => (!empty($fx['r400k9']) && $k === 9) || (!empty($fx['r400k3']) && $k === 3) || (!empty($fx['r400k7']) && $k === 7);
if (preg_match('#^clients/([0-9]+)$#', $p, $mm)) {
    $c = $cl[$mm[1]] ?? null;
    if ($c === null) $say(404, ['message' => 'Client not found']);
    if (!empty($fx['rec500']) && $mm[1] === '6002') $say(500, ['message' => 'error']);
    if (!empty($fx['rec404']) && $mm[1] === '6002') $say(404, ['message' => 'Client not found']);
    if (!empty($fx['recnojson']) && $mm[1] === '6011') { http_response_code(200); header('Content-Type: text/html'); echo '<html>maintenance</html>'; exit; }
    if (!empty($fx['recnoid']) && $mm[1] === '6011') $say(200, ['message' => 'ok']);   // a 2xx JSON object with no id
    $say(200, $c['record']);
}
if (preg_match('#^clients/([0-9]+)/services$#', $p, $mm)) {
    if (empty($fx['percli'])) $say(405, ['code' => 405, 'message' => 'Method Not Allowed']);
    $rows = $rowsOf((int)$mm[1]);
    if (!empty($fx['percli-differ']) && (int)$mm[1] === 6002) $rows[1]['status'] = 3;   // the same ids, another code
    $say(200, $rows);
}
if ($p === 'clients/services') {
    if (isset($q['clientId'])) {
        $cid = (int)$q['clientId'];
        $rows = $rowsOf($cid);
        if (isset($q['statuses']) && is_array($q['statuses'])) {            // (c), and (d)'s statuses[]=1
            $k = (int)$q['statuses'][0];
            if (!empty($fx['c500']) && $cid === 6001 && $k === 9) $say(500, ['message' => 'error']);   // c500: one (c) answer fails
            if (!empty($fx['c500k1']) && $cid === 6001 && $k === 1) $say(500, ['message' => 'error']);   // c500k1: at a live code
            if (isset($q['limit']) && ($r400($k) || (!empty($fx['c400k9']) && $k === 9))) $say(400, ['code' => 400, 'message' => 'Validation failed.']);
            // c500k6: every (c) at 6
            if (!empty($fx['c500k6']) && $k === 6 && isset($q['limit'])) $say(500, ['message' => 'error']);
            // c500k0: every (c) at 0
            if (!empty($fx['c500k0']) && $k === 0 && isset($q['limit'])) $say(500, ['message' => 'error']);
            // cign9: 6001's (c) at 4, a row at code 9 (a valid row by the rule: its clientId, an integer id and status)
            if (!empty($fx['cign9']) && $cid === 6001 && $k === 4 && isset($q['limit']))
                $say(200, [['id' => 69994, 'clientId' => 6001, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 9]]);
            // round 21: cign5: 6001's (c) at 4, a row of its own at code 5 (a valid row by the rule), held nowhere else
            if (!empty($fx['cign5']) && $cid === 6001 && $k === 4 && isset($q['limit']))
                $say(200, [['id' => 69996, 'clientId' => 6001, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 5]]);
            // round 22: cignlead: 6005's (c) at 1 (the lead's), a row of its own at 1 and one at 2, held nowhere else
            if (!empty($fx['cignlead']) && $cid === 6005 && $k === 1 && isset($q['limit']))
                $say(200, [['id' => 69999, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1],
                           ['id' => 69992, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 2]]);
            // round 23: cignlead4: 6005's (c) at 4 (the lead's, a code not live), cignlead's two rows: ignored there
            if (!empty($fx['cignlead4']) && $cid === 6005 && $k === 4 && isset($q['limit']))
                $say(200, [['id' => 69999, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1],
                           ['id' => 69992, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 2]]);
            // round 23: cref4lead: 6005's (c) at 4, its code-1 row and a row with a string status: refused by the rule
            if (!empty($fx['cref4lead']) && $cid === 6005 && $k === 4 && isset($q['limit']))
                $say(200, [['id' => 69999, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1],
                           ['id' => 69992, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => '4']]);
            // round 23: dsilead: 6005's (d) statuses[]=1 (no limit), its code-1 row and one at code 2: itself ignored
            if (!empty($fx['dsilead']) && $cid === 6005 && !isset($q['limit']))
                $say(200, [['id' => 69999, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1],
                           ['id' => 69992, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 2]]);
            // round 3: (c) alone carries a limit; (d)'s statuses[]=1 carries none
            if (!empty($fx['cempty5']) && $k === 5 && isset($q['limit'])) $say(200, []);                  // cempty5: (c) at code 5 answers []
            if (!empty($fx['crefk1']) && $cid === 6001 && $k === 1 && isset($q['limit']))                 // crefk1: (c) for 6001 at code 1,
                $say(200, array_map(function ($r) { $r['status'] = (string)$r['status']; return $r; }, array_values(array_filter($rows, fn($r) => $r['status'] === 1))));   // its status a string
            if (!empty($fx['dsi']) && !isset($q['limit'])) $say(200, $rows);                              // dsi: (d)'s statuses[]=1 ignored
            if (empty($fx['c-ignored'])) $rows = array_values(array_filter($rows, fn($r) => $r['status'] === $k));
            $say(200, $rows);
        }
        if (isset($q['status']) && is_array($q['status'])) {                // (d)'s status[]=1
            if (!empty($fx['d-empty'])) $say(200, []);
            // round 23: dreflead: 6005's status[]=1, its code-1 row and a row with a string status: refused by the rule
            if (!empty($fx['dreflead']) && $cid === 6005)
                $say(200, [['id' => 69999, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1],
                           ['id' => 69992, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => '1']]);
            if (!empty($fx['d500']) && $cid === 6001) $say(500, ['message' => 'error']);                  // d500: (d) alone fails, for 6001
            if (!empty($fx['dref'])) $say(200, array_map(function ($r) { $r['status'] = (string)$r['status']; return $r; }, $rows));   // dref: a string status
            if (!empty($fx['d-honour'])) $rows = array_values(array_filter($rows, fn($r) => $r['status'] === 1));
            $say(200, $rows);
        }
        // (a): the filtered path
        if (!empty($fx['a500']) && $cid === 6001) $say(500, ['message' => 'error']);
        if (!empty($fx['unfiltered'])) $say(200, $all());
        if (!empty($fx['empty-all'])) $say(200, []);
        if (!empty($fx['strstatus']) && $cid === 6002) $rows = array_map(function ($r) { $r['status'] = (string)$r['status']; return $r; }, $rows);
        if (!empty($fx['omit']) && $cid === 6002) $rows = array_values(array_filter($rows, fn($r) => $r['status'] !== 2));
        if (!empty($fx['omit5both'])) $rows = array_values(array_filter($rows, fn($r) => $r['status'] !== 5));
        if (!empty($fx['aomit6001']) && $cid === 6001) $rows = array_values(array_filter($rows, fn($r) => $r['status'] !== 1));
        if (!empty($fx['bigpage']) && $cid === 6001) for ($i = 0; $i < 99; $i++) $rows[] = ['id' => 90000 + $i, 'clientId' => 6001, 'name' => 'PLANT_SVC_BIG', 'servicePlanName' => 'PLANT_PLAN', 'status' => 2];
        if (!empty($fx['a9']) && $cid === 6001) $rows[] = ['id' => 60019, 'clientId' => 6001, 'name' => 'PLANT_SVC_6001_9', 'servicePlanName' => 'PLANT_PLAN', 'status' => 9];
        $say(200, $rows);
    }
    if (isset($q['statuses']) && is_array($q['statuses'])) {                // the probe by code
        $k = (int)$q['statuses'][0];
        if ($r400($k) || (!empty($fx['p400k9']) && $k === 9)) $say(400, ['code' => 400, 'message' => 'Validation failed.']);
        if (!empty($fx['probe500k8']) && $k === 8) $say(500, ['message' => 'error']);
        if (!empty($fx['probe500k3']) && $k === 3) $say(500, ['message' => 'error']);
        if (!empty($fx['ctl500k2']) && $k === 2) $say(500, ['message' => 'error']);   // round 23: ctl500k2
        if (!empty($fx['probe-empty3']) && $k === 3) $say(200, []);
        if (!empty($fx['probe-empty5']) && $k === 5) $say(200, []);                                       // probe-empty5: code 5 answers []
        if (!empty($fx['probe-empty1']) && $k === 1) $say(200, []);                                       // round 18: probe-empty1 (R255)
        // round 21: ctlout1: asked at 1, a row at code 1 of a client the full list holds no row for (never sampled)
        if (!empty($fx['ctlout1']) && $k === 1) $say(200, [['id' => 69995, 'clientId' => 6099, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1]]);
        // round 22: ctlnoid1 / ctlstrid1: asked at 1, a row at code 1 of client 6099 with no id / a string id
        if (!empty($fx['ctlnoid1']) && $k === 1) $say(200, [['clientId' => 6099, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1]]);
        if (!empty($fx['ctlstrid1']) && $k === 1) $say(200, [['id' => '69997', 'clientId' => 6099, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1]]);
        // round 22: ctlfresh1: asked at 1, a fresh id under 6001; ctlcross1: 6009's code-1 row's id under 6001
        if (!empty($fx['ctlfresh1']) && $k === 1) $say(200, [['id' => 69998, 'clientId' => 6001, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1]]);
        if (!empty($fx['ctlcross1']) && $k === 1) $say(200, [['id' => 60090, 'clientId' => 6001, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1]]);
        // round 22: ctlout2: asked at 2 (a code the list shows, not live), a row of client 6099 the list does not hold
        if (!empty($fx['ctlout2']) && $k === 2) $say(200, [['id' => 69995, 'clientId' => 6099, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 2]]);
        // round 23: pf0lead / ctl2lead: asked at 0 (not shown) / at 2 (shown, not live), the lead's code-1 row
        if ((!empty($fx['pf0lead']) && $k === 0) || (!empty($fx['ctl2lead']) && $k === 2))
            $say(200, [['id' => 69999, 'clientId' => 6005, 'name' => 'PLANT_SVC_X', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1]]);
        // round 23: probeobj0 / ctlobj2: asked at 0 / at 2, a JSON object (not a list of records)
        if ((!empty($fx['probeobj0']) && $k === 0) || (!empty($fx['ctlobj2']) && $k === 2)) $say(200, ['message' => 'ok']);
        // probe-other3: asked at 3, one row of code 1 (the control: a row of another code)
        if (!empty($fx['probe-other3']) && $k === 3) foreach ($all() as $r) if ($r['status'] === 1) $say(200, [$r]);
        $rows = array_merge($all(), $extra());
        if (empty($fx['probe-ignored'])) $rows = array_values(array_filter($rows, fn($r) => $r['status'] === $k));
        if (!empty($fx['hidden0str']) && $k === 0) $rows = array_map(function ($r) { $r['clientId'] = (string)$r['clientId']; return $r; }, $rows);
        $say(200, array_slice($rows, 0, max(1, (int)($q['limit'] ?? 1))));
    }
    // (b): the full list, paged
    if (!empty($fx['b-fail'])) $say(500, ['message' => 'error']);
    $limit = (int)($q['limit'] ?? 100); $offset = (int)($q['offset'] ?? 0);
    if (!empty($fx['b-endless'])) {
        $out = [];
        for ($i = 0; $i < $limit; $i++) $out[] = ['id' => 5000000 + $offset + $i, 'clientId' => 770000 + (($offset + $i) % 600) + 1, 'name' => 'PLANT_SVC_END', 'servicePlanName' => 'PLANT_PLAN', 'status' => 1];
        $say(200, $out);
    }
    $rows = $all();
    if (!empty($fx['hidden5'])) $rows = array_values(array_filter($rows, fn($r) => $r['status'] !== 5));
    if (!empty($fx['hidden3'])) $rows = array_values(array_filter($rows, fn($r) => $r['status'] !== 3));
    if (!empty($fx['omit5both'])) $rows = array_values(array_filter($rows, fn($r) => $r['status'] !== 5));
    if (!empty($fx['hidden0str'])) $rows = array_values(array_filter($rows, fn($r) => $r['status'] !== 0));
    if (!empty($fx['bomit6001'])) $rows = array_values(array_filter($rows, fn($r) => !($r['clientId'] === 6001 && $r['status'] === 1)));
    if (!empty($fx['bstrlead'])) $rows = array_map(function ($r) { if ($r['clientId'] === 6005) $r['clientId'] = '6005'; return $r; }, $rows);   // (b) only
    $rows = array_merge($rows, $extra());
    if (!empty($fx['b-repeat'])) $offset = 0;
    $say(200, array_slice($rows, $offset, $limit));
}
if ($p === 'clients' && (isset($q['phone']) || isset($q['search']))) {
    if (isset($q['search'])) $say(200, []);
    $out = [];
    foreach ($cl as $c) foreach ($c['record']['contacts'] as $ct) {
        if (substr(preg_replace('/\D/', '', (string)$ct['phone']), -9) === (string)$q['phone']) { $out[] = $c['record']; break; }
    }
    $say(200, $out);
}
if ($p === 'clients') {
    if (!empty($fx['cl-fail'])) $say(500, ['message' => 'error']);
    $limit = (int)($q['limit'] ?? 100); $offset = (int)($q['offset'] ?? 0);
    if (!empty($fx['cl2fail']) && $offset >= 500) $say(500, ['message' => 'error']);   // page 2 of the client list fails
    $recs = array_values(array_map(fn($c) => $c['record'], array_filter($cl, fn($c) => empty($c['archived']))));   // arclead: 6014 archived
    if (!empty($fx['clodd'])) $recs = array_map(function ($r) { if ($r['id'] === 6005) $r['id'] = '6005'; return $r; }, $recs);
    if (!empty($fx['bigcl']) || !empty($fx['bigb']) || !empty($fx['b-endless'])) for ($i = 1; $i <= 600; $i++) $recs[] = ['id' => 770000 + $i, 'firstName' => 'PLANT_NAME_BIG', 'isLead' => false, 'contacts' => []];
    $say(200, array_slice($recs, $offset, $limit));
}
$say(404, ['message' => 'no such path']);
