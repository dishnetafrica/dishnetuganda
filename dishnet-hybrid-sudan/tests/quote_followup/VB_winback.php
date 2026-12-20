<?php
declare(strict_types=1);
/**
 * Section VB of tests/test_quote_followup.php — 5.18.109's Part V, win-back finds ended services (root docs/81 §Z.1; the
 * cases of §Z.1.4). TEST ONLY.
 *
 * Driven through the real lib/WinBack.php from the copy, in this process, with a uCRM client and a sender of its own that
 * record every request and every send (as NA17 does). The switch, winback_ended_enabled, is read from the configuration
 * the run is given; ended means status 2, checked on each row; the client's other services are read strictly; an archived
 * client is skipped; one message goes per client, the latest service named, and the client's other recently ended
 * services are claimed with it. South Sudan's copy (cron_maintenance.php) is not changed: its cases are section 8 of
 * tests/test_reminders_one_path.php, unchanged.
 *
 * Every person and number is fictitious: the customers are 2567000122xx.
 */

/** The run's day, fixed: the window is 2026-12-09 to 2026-12-12 (7 to 10 days before). */
const VB_DAY = '2026-12-19 10:00:00';

/** A day $n days before VB_DAY (after it, when $n is negative), as uCRM writes activeTo. */
function vb_ago(int $n): string
{
    return (new \DateTimeImmutable(VB_DAY))->modify(($n >= 0 ? '-' : '+') . abs($n) . ' days')->format('Y-m-d') . 'T00:00:00+0300';
}

/** A service row. */
function vb_svc(int $id, int $client, int $status, string $activeTo, string $name = 'Home 50'): array
{
    return ['id' => $id, 'clientId' => $client, 'name' => $name, 'status' => $status, 'activeTo' => $activeTo];
}

/**
 * The uCRM client: $services every service, $o options — 'filter' (uCRM applies statuses[]; default true), 'archived'
 * (client ids), 'fail' (client ids whose services read answers null), 'malformed' (client ids whose services read
 * answers a row with no status), 'pages' (a callable(offset, limit): rows, in place of the list). Records every path.
 */
function vb_crm(array $services, array $o = []): object
{
    return new class($services, $o) {
        public $paths = []; public $services; public $o;
        public function __construct(array $s, array $o) { $this->services = $s; $this->o = $o; }
        public function get(string $path)
        {
            $this->paths[] = $path;
            if (strpos($path, 'clients/services?') === 0) {
                parse_str(substr($path, strlen('clients/services?')), $q);
                $off = (int)($q['offset'] ?? 0); $lim = (int)($q['limit'] ?? 100);
                if (isset($this->o['pages'])) return ($this->o['pages'])($off, $lim);
                $want = array_map('intval', (array)($q['statuses'] ?? []));
                $rows = array_values(array_filter($this->services, function ($s) use ($want) {
                    return ($this->o['filter'] ?? true) === false || $want === [] || in_array($s['status'], $want, true);
                }));
                return array_slice($rows, $off, $lim);
            }
            if (preg_match('#^clients/(\d+)/services$#', $path, $m)) {
                $id = (int)$m[1];
                if (in_array($id, (array)($this->o['fail'] ?? []), true)) return null;
                if (in_array($id, (array)($this->o['malformed'] ?? []), true)) return [['id' => 1, 'clientId' => $id]];
                return array_values(array_filter($this->services, function ($s) use ($id) { return $s['clientId'] === $id; }));
            }
            if (preg_match('#^clients/(\d+)$#', $path, $m)) {
                $id = (int)$m[1];
                return ['id' => $id, 'firstName' => 'Test', 'lastName' => 'Client' . $id,
                        'isArchived' => in_array($id, (array)($this->o['archived'] ?? []), true),
                        'contacts' => [['phone' => '+256 700 012 2' . str_pad((string)($id % 100), 2, '0', STR_PAD_LEFT)]]];
            }
            return null;
        }
    };
}

/** The sender: claims in memory, every send recorded. */
function vb_notify(): object
{
    return new class {
        public $marks = []; public $sent = [];
        public function dedupCheck(string $k): bool { return isset($this->marks[$k]); }
        public function dedupMark(string $k): bool { if (isset($this->marks[$k])) return false; $this->marks[$k] = true; return true; }
        public function winBackFollowup($phone, $name, $svc, $to, $class) { $this->sent[] = ['phone' => (string)$phone, 'svc' => (string)$svc, 'to' => (string)$to]; }
    };
}

/** One run on book $b: [result, log lines]. $day defaults to VB_DAY. */
function vb_run(array $b, object $crm, object $notify, string $day = VB_DAY, ?array $cfg = null): array
{
    $lines = [];
    $r = (new WinBack($crm, $notify, $b['store'], function (string $m) use (&$lines) { $lines[] = $m; }, $cfg ?? $b['cfg'], $b['data']))
        ->run(new \DateTimeImmutable($day));
    return [$r, $lines];
}

/** The paths that asked for the ended list. */
function vb_list_paths(object $crm): array
{
    return array_values(array_filter($crm->paths, function ($p) { return strpos($p, 'clients/services?') === 0; }));
}

$QF_SECTIONS['VB'] = ['title' => 'Part V: win-back finds ended services (root docs/81 §Z.1)', 'run' => function (QfCtx $ctx) {
    qx_boot($ctx);
    $tree = $ctx->tree();
    foreach (['NoAiList', 'WinBack'] as $l) require_once $tree . '/lib/' . $l . '.php';
    $book = function (string $tag, array $extra = ['winback_ended_enabled' => '1']) use ($ctx): array {
        return $ctx->book($extra + QF_UG, $tag);
    };

    $ctx->run('VB01 the switch: off (absent, "0", or no configuration at all) → no uCRM request, nothing sent, "Win-back off"; on → the message (the control)', function () use ($ctx, $book) {
        $svc = [vb_svc(2201, 1, 2, vb_ago(8))];
        foreach (['absent' => [], 'zero' => ['winback_ended_enabled' => '0']] as $how => $extra) {
            $b = $book('vb01-' . $how, $extra);
            $crm = vb_crm($svc); $n = vb_notify();
            [$r, $lines] = vb_run($b, $crm, $n);
            $ctx->eq([$crm->paths, $n->sent, $n->marks, $r], [[], [], [], ['sent' => 0, 'skipped' => 0]], "VB01 switch {$how}: no uCRM request, nothing sent or claimed");
            $ctx->t(in_array('  Win-back off (winback_ended_enabled is not on)', $lines, true), "VB01 switch {$how}: one line says win-back is off", implode("\n", $lines));
        }
        $b = $book('vb01-none');
        $crm = vb_crm($svc); $n = vb_notify();
        [$r] = vb_run($b, $crm, $n, VB_DAY, []);
        $ctx->eq([$crm->paths, $n->sent, $r], [[], [], ['sent' => 0, 'skipped' => 0]], 'VB01 a caller that passes no configuration: off');
        $b = $book('vb01-on');
        $crm = vb_crm($svc); $n = vb_notify();
        [$r] = vb_run($b, $crm, $n);
        $ctx->eq([array_column($n->sent, 'svc'), array_keys($n->marks), $r], [['Home 50'], ['WB2201'], ['sent' => 1, 'skipped' => 0]], 'VB01 control: switched on, the same estate gets its message');
    });

    $ctx->run('VB02 ended means status 2: a code-2 service in the window gets one message; a code-3 (suspended) one gets none; only statuses[]=2 is ever asked for', function () use ($ctx, $book) {
        $b = $book('vb02');
        $crm = vb_crm([vb_svc(2211, 11, 2, vb_ago(8)), vb_svc(2212, 12, 3, vb_ago(8))]); $n = vb_notify();
        [$r] = vb_run($b, $crm, $n);
        $ctx->eq([array_column($n->sent, 'phone'), array_keys($n->marks), $r], [['+256 700 012 211'], ['WB2211'], ['sent' => 1, 'skipped' => 0]],
                 'VB02 the code-2 customer gets the message; the suspended customer does not');
        $lists = vb_list_paths($crm);
        $ctx->eq([count($lists), (bool)preg_match('#^clients/services\?statuses\[\]=2&limit=500&offset=0$#', (string)($lists[0] ?? ''))], [1, true],
                 'VB02 one request, for status 2 only, paged from offset 0', implode(' | ', $lists));
        $ctx->t(!preg_grep('#statuses\[\]=[^2]#', $crm->paths), 'VB02 codes 3 and 5 are never asked for', implode(' | ', $crm->paths));
    });

    $ctx->run('VB03 a uCRM that ignores the filter and returns codes 1, 2 and 3 → only the code-2 row is used, and one warn line says so', function () use ($ctx, $book) {
        $b = $book('vb03');
        $crm = vb_crm([vb_svc(2221, 21, 1, vb_ago(8)), vb_svc(2222, 22, 2, vb_ago(8)), vb_svc(2223, 23, 3, vb_ago(8))], ['filter' => false]); $n = vb_notify();
        [$r, $lines] = vb_run($b, $crm, $n);
        $ctx->eq([array_column($n->sent, 'phone'), array_keys($n->marks), $r], [['+256 700 012 222'], ['WB2222'], ['sent' => 1, 'skipped' => 0]],
                 'VB03 only the code-2 customer is sent the message; the live and the suspended ones are not');
        $ctx->t(in_array('  Win-back: 2 row(s) asked for at status 2 carried another status — uCRM ignores the filter', $lines, true),
                'VB03 the warn line names the count', implode("\n", $lines));
    });

    $ctx->run('VB04 paging: 501 ended services → two pages, the 501st (on page two) reached; a full last page stops at 40 pages, with a line', function () use ($ctx, $book) {
        $b = $book('vb04');
        $svc = [];
        for ($i = 0; $i < 500; $i++) $svc[] = vb_svc(30000 + $i, 1000 + $i, 2, vb_ago(40));   // ended long ago: outside the window
        $svc[] = vb_svc(2241, 41, 2, vb_ago(9));                                                  // the 501st, in the window
        $crm = vb_crm($svc); $n = vb_notify();
        [$r, $lines] = vb_run($b, $crm, $n);
        $lists = vb_list_paths($crm);
        $ctx->eq([count($lists), (bool)preg_match('#offset=500$#', (string)($lists[1] ?? ''))], [2, true], 'VB04 two pages are read, the second from offset 500', implode(' | ', $lists));
        $ctx->eq([array_keys($n->marks), $r], [['WB2241'], ['sent' => 1, 'skipped' => 0]], 'VB04 the service on the second page gets its message');
        $ctx->t(in_array('  Win-back counts: 501 read, 501 at status 2, 1 client(s) in the window, 0 still customers, 0 could not be read, 0 archived, 1 sent', $lines, true),
                'VB04 the counts line', implode("\n", $lines));
        $b2 = $book('vb04b');
        $crm2 = vb_crm([], ['pages' => function (int $off, int $lim) {
            $rows = [];
            for ($i = 0; $i < $lim; $i++) $rows[] = vb_svc(100000 + $off + $i, 50000 + $off + $i, 2, vb_ago(40));
            return $rows;
        }]);
        [$r2, $l2] = vb_run($b2, $crm2, vb_notify());
        $ctx->eq([count(vb_list_paths($crm2)), $r2], [40, ['sent' => 0, 'skipped' => 0]], 'VB04 a list that never ends is read for 40 pages and no more');
        $ctx->t(in_array('  Win-back: 40 pages read; paging stopped', $l2, true), 'VB04 and a line says paging stopped', implode("\n", array_slice($l2, 0, 5)));
    });

    $ctx->run('VB05 a uCRM that gives the first page again at every offset → paging stops at the second request, with a line; the message still goes once', function () use ($ctx, $book) {
        $b = $book('vb05');
        $page = [];
        for ($i = 0; $i < 499; $i++) $page[] = vb_svc(40000 + $i, 2000 + $i, 2, vb_ago(40));
        $page[] = vb_svc(2251, 51, 2, vb_ago(8));
        $crm = vb_crm([], ['pages' => function (int $off, int $lim) use ($page) { return $page; }]); $n = vb_notify();
        [$r, $lines] = vb_run($b, $crm, $n);
        $ctx->eq([count(vb_list_paths($crm)), array_keys($n->marks), $r], [2, ['WB2251'], ['sent' => 1, 'skipped' => 0]],
                 'VB05 two requests, then it stops; the one customer in the window gets one message');
        $ctx->t(in_array('  Win-back: uCRM gave the first page again; paging stopped', $lines, true), 'VB05 a line says the page repeated', implode("\n", $lines));
    });

    $ctx->run('VB06 still a customer: another service at 1, at 3 or at 0 → skipped, not claimed, counted; at 2 alone → the message (the control)', function () use ($ctx, $book) {
        $b = $book('vb06');
        $crm = vb_crm([vb_svc(2261, 61, 2, vb_ago(8)), vb_svc(2262, 61, 1, vb_ago(-300)),
                       vb_svc(2263, 62, 2, vb_ago(8)), vb_svc(2264, 62, 3, vb_ago(-300)),
                       vb_svc(2265, 63, 2, vb_ago(8)), vb_svc(2266, 63, 0, ''),
                       vb_svc(2267, 64, 2, vb_ago(8)), vb_svc(2268, 64, 2, vb_ago(200))]); $n = vb_notify();
        [$r, $lines] = vb_run($b, $crm, $n);
        $ctx->eq([array_column($n->sent, 'phone'), array_keys($n->marks), $r], [['+256 700 012 264'], ['WB2267'], ['sent' => 1, 'skipped' => 3]],
                 'VB06 the clients with a live, a suspended or a prepared service are skipped and unclaimed; the one with only ended services is sent');
        $ctx->t(in_array('  Win-back counts: 5 read, 5 at status 2, 4 client(s) in the window, 3 still customers, 0 could not be read, 0 archived, 1 sent', $lines, true),
                'VB06 counted as still customers', implode("\n", $lines));
    });

    $ctx->run('VB07 the client\'s services cannot be read (no answer, or a row with no status) → skipped, not claimed, counted; the next run, with the read working, sends', function () use ($ctx, $book) {
        $b = $book('vb07');
        $svc = [vb_svc(2271, 71, 2, vb_ago(8)), vb_svc(2272, 72, 2, vb_ago(8))];
        $crm = vb_crm($svc, ['fail' => [71], 'malformed' => [72]]); $n = vb_notify();
        [$r, $lines] = vb_run($b, $crm, $n);
        $ctx->eq([$n->sent, $n->marks, $r], [[], [], ['sent' => 0, 'skipped' => 2]], 'VB07 neither is sent nor claimed; both counted as skipped');
        $ctx->t(in_array('  Win-back counts: 2 read, 2 at status 2, 2 client(s) in the window, 0 still customers, 2 could not be read, 0 archived, 0 sent', $lines, true),
                'VB07 counted as could not be read', implode("\n", $lines));
        $ctx->t(count(preg_grep('/^  Win-back skipped: client #7[12] — its services could not be read; a later run tries again$/', $lines)) === 2,
                'VB07 one line each, naming the client by id only', implode("\n", $lines));
        [$r2] = vb_run($b, vb_crm($svc), $n, (new \DateTimeImmutable(VB_DAY))->modify('+1 day')->format('Y-m-d H:i:s'));
        $ctx->eq([count($n->sent), array_keys($n->marks), $r2], [2, ['WB2271', 'WB2272'], ['sent' => 2, 'skipped' => 0]], 'VB07 the next day, inside the window, both are sent');
    });

    $ctx->run('VB08 two ended services in the window for one client → one message, the latest named, both claimed', function () use ($ctx, $book) {
        $b = $book('vb08');
        $crm = vb_crm([vb_svc(2281, 81, 2, vb_ago(10), 'Home 20'), vb_svc(2282, 81, 2, vb_ago(7), 'Home 50')]); $n = vb_notify();
        [$r] = vb_run($b, $crm, $n);
        $marks = array_keys($n->marks); sort($marks);
        $ctx->eq([count($n->sent), $n->sent[0]['svc'] ?? '', substr($n->sent[0]['to'] ?? '', 0, 10), $marks, $r],
                 [1, 'Home 50', substr(vb_ago(7), 0, 10), ['WB2281', 'WB2282'], ['sent' => 1, 'skipped' => 0]], 'VB08 one message naming the later service; both claimed');
        [$r2] = vb_run($b, $crm, $n);
        $ctx->eq([count($n->sent), $r2], [1, ['sent' => 0, 'skipped' => 0]], 'VB08 the same day again: nothing');
    });

    $ctx->run('VB09 two services that ended one day apart → one message on the first day, nothing the next (the later one is claimed with the first)', function () use ($ctx, $book) {
        $b = $book('vb09');
        $crm = vb_crm([vb_svc(2291, 91, 2, vb_ago(7)), vb_svc(2292, 91, 2, vb_ago(6))]); $n = vb_notify();
        [$r] = vb_run($b, $crm, $n);
        $marks = array_keys($n->marks); sort($marks);
        $ctx->eq([count($n->sent), $marks, $r], [1, ['WB2291', 'WB2292'], ['sent' => 1, 'skipped' => 0]], 'VB09 the first day: one message; the service that ended a day later is claimed too');
        [$r2] = vb_run($b, $crm, $n, (new \DateTimeImmutable(VB_DAY))->modify('+1 day')->format('Y-m-d H:i:s'));
        $ctx->eq([count($n->sent), $r2], [1, ['sent' => 0, 'skipped' => 0]], 'VB09 the next day, with the later service in the window: nothing');
        $b2 = $book('vb09b');
        $n2 = vb_notify();
        vb_run($b2, vb_crm([vb_svc(2293, 93, 2, vb_ago(7)), vb_svc(2294, 93, 2, vb_ago(12))]), $n2);
        $ctx->eq(array_keys($n2->marks), ['WB2293'], 'VB09 control: a service that ended more than 10 days ago is not claimed with it');
    });

    $ctx->run('VB10 code 5 (obsolete) is not "still a customer": a client with one service at 2 and one at 5 gets the message, naming the code-2 service', function () use ($ctx, $book) {
        $b = $book('vb10');
        $crm = vb_crm([vb_svc(2201, 1, 5, vb_ago(400), 'Old plan'), vb_svc(2202, 1, 2, vb_ago(8), 'Home 50')]); $n = vb_notify();
        [$r] = vb_run($b, $crm, $n);
        $ctx->eq([array_column($n->sent, 'svc'), array_keys($n->marks), $r], [['Home 50'], ['WB2202'], ['sent' => 1, 'skipped' => 0]], 'VB10 the message names the ended service');
    });

    $ctx->run('VB11 an archived client → skipped, not claimed, counted as archived; unarchived before a later run inside the window → the message (V3)', function () use ($ctx, $book) {
        $b = $book('vb11');
        $svc = [vb_svc(2211, 11, 2, vb_ago(8))];
        $n = vb_notify();
        [$r, $lines] = vb_run($b, vb_crm($svc, ['archived' => [11]]), $n);
        $ctx->eq([$n->sent, $n->marks, $r], [[], [], ['sent' => 0, 'skipped' => 1]], 'VB11 archived: nothing sent, nothing claimed, counted as skipped');
        $ctx->t(in_array('  Win-back counts: 1 read, 1 at status 2, 1 client(s) in the window, 0 still customers, 0 could not be read, 1 archived, 0 sent', $lines, true),
                'VB11 counted as archived', implode("\n", $lines));
        [$r2] = vb_run($b, vb_crm($svc), $n, (new \DateTimeImmutable(VB_DAY))->modify('+1 day')->format('Y-m-d H:i:s'));
        $ctx->eq([count($n->sent), array_keys($n->marks), $r2], [1, ['WB2211'], ['sent' => 1, 'skipped' => 0]], 'VB11 unarchived, the next day inside the window: the message');
    });

    $ctx->run('VB12 the log carries no phone and no name; the assistant-off hold still holds (5.18.107, unchanged)', function () use ($ctx, $book) {
        $b = $book('vb12');
        $crm = vb_crm([vb_svc(2221, 21, 2, vb_ago(8)), vb_svc(2222, 22, 2, vb_ago(8))]); $n = vb_notify();
        $r = (new NoAiList($b['pdo'], $b['cfg'], $b['data']))->add('+256 700 012 221', '', 'Test Admin');
        $ctx->t(!empty($r['ok']), 'VB12 control: the number is on the assistant-off list', json_encode($r));
        [$res, $lines] = vb_run($b, $crm, $n);
        $ctx->eq([array_column($n->sent, 'phone'), array_keys($n->marks), $res], [['+256 700 012 222'], ['WB2222'], ['sent' => 1, 'skipped' => 1]],
                 'VB12 the listed customer is held and unclaimed; the other is sent');
        $all = implode("\n", $lines);
        $ctx->t(strpos($all, '700') === false && strpos($all, 'Client2') === false && strpos($all, 'Test') === false, 'VB12 no number and no name in the log', $all);
    });
}];
