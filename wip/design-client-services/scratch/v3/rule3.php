<?php
// Scratch copy of design-v3 §2.3 check() with reason assertions, not plugin code. Fictitious data only.
function no($w) { return ['ok' => false, 'rows' => null, 'why' => $w]; }
function check($a, int $c, string $mode = 'ok'): array {
    $LIMIT = 100;
    if (!is_array($a)) return no('not a list');
    if ($mode !== 'W9' && count($a) === 1 && array_key_exists('raw', $a) && !is_array($a['raw'])) return no('not JSON');
    if ($a !== [] && array_keys($a) !== range(0, count($a) - 1)) return no('not a list');
    if ($mode === 'W5' ? count($a) > $LIMIT : ($mode !== 'W4' && count($a) >= $LIMIT)) return no('full page');
    foreach ($a as $r) {
        if (!is_array($r)) return no('a row that is not a record');
        if ($mode === 'W3') { if ((int)($r['clientId'] ?? $c) !== $c) return no('a row for another client'); }
        elseif ($mode === 'W2') { if (!isset($r['clientId']) || $r['clientId'] != $c) return no('a row for another client'); }
        elseif ($mode !== 'W1') {
            if (!is_int($r['clientId'] ?? null)) return no('a row with no integer clientId');
            if ($r['clientId'] !== $c) return no('a row for another client');
        }
        if ($mode !== 'W6') {
            if (!is_int($r['id'] ?? null)) return no('a row with no integer id');
            if (!is_int($r['status'] ?? null)) return no('a row with no integer status');
        }
    }
    return ['ok' => true, 'rows' => $a, 'why' => ''];
}
$own = function ($n) { $o = []; for ($i = 1; $i <= $n; $i++) $o[] = ['id' => $i, 'status' => 1, 'clientId' => 7]; return $o; };
$cases = [ // name => [answer, ok, why]
  'own'       => [$own(2), true, ''],
  'empty'     => [[], true, ''],
  'own99'     => [$own(99), true, ''],
  'other'     => [array_merge($own(1), [['id' => 9, 'status' => 1, 'clientId' => 8]]), false, 'a row for another client'],
  'strclient' => [[['id' => 1, 'status' => 1, 'clientId' => '7']], false, 'a row with no integer clientId'],
  'noclient'  => [[['id' => 1, 'status' => 1]], false, 'a row with no integer clientId'],
  'strid'     => [[['id' => '5', 'status' => 1, 'clientId' => 7]], false, 'a row with no integer id'],
  'nostatus'  => [[['id' => 5, 'clientId' => 7]], false, 'a row with no integer status'],
  'strrow'    => [['x'], false, 'a row that is not a record'],
  'raw'       => [['raw' => ''], false, 'not JSON'],
  'wrapped'   => [['items' => [], 'totalCount' => 0], false, 'not a list'],
  'full100'   => [$own(100), false, 'full page'],
  'numkeys'   => [json_decode('{"0":{"id":1,"clientId":7,"status":1}}', true), true, ''],
];
$run = function (string $mode) use ($cases) {
    $f = [];
    foreach ($cases as $k => [$a, $ok, $why]) { $r = check($a, 7, $mode); if ($r['ok'] !== $ok || $r['why'] !== $why) $f[] = $k; }
    return $f;
};
$bad = 0;
$base = $run('ok');
echo 'correct copy: ', $base === [] ? 'all ' . count($cases) . ' cases hold (ok and reason)' : 'FAIL ' . implode(',', $base), "\n";
if ($base) $bad++;
foreach (['W1', 'W2', 'W3', 'W4', 'W5', 'W6', 'W9'] as $w) {
    $c = $run($w); echo "$w caught by: ", $c ? implode(',', $c) : 'NOTHING', "\n"; if (!$c) $bad++;
}
// the same weakened W9 with the reason assertion removed (ok only): the earlier scratch's blind spot
$okOnly = []; foreach ($cases as $k => [$a, $ok, $why]) if (check($a, 7, 'W9')['ok'] !== $ok) $okOnly[] = $k;
echo 'W9 with ok-only assertions caught by: ', $okOnly ? implode(',', $okOnly) : 'NOTHING', "\n";
exit($bad);
