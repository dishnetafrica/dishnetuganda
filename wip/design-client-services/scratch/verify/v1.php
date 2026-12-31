<?php
// Scratch: adversarial probes of the design's check() order and null-rows guard. Fictitious data only.
function no($w) { return ['ok' => false, 'rows' => null, 'why' => $w]; }
function check($a, int $clientId): array {
    if (!is_array($a)) return no('not a list');
    if (count($a) === 1 && array_key_exists('raw', $a) && !is_array($a['raw'])) return no('not JSON');
    if ($a !== [] && array_keys($a) !== range(0, count($a) - 1)) return no('not a list');
    if (count($a) >= 100) return no('full page');
    foreach ($a as $r) {
        if (!is_array($r)) return no('a row that is not a record');
        if (!is_int($r['clientId'] ?? null)) return no('a row with no integer clientId');
        if ($r['clientId'] !== $clientId) return no('a row for another client');
        if (!is_int($r['id'] ?? null)) return no('a row with no integer id');
        if (!is_int($r['status'] ?? null)) return no('a row with no integer status');
    }
    return ['ok' => true, 'rows' => $a, 'why' => ''];
}
// 1. uCRM ignores clientId, honours limit=100, holds >= 100 services in all: first page of everyone's services
$all = []; for ($i = 1; $i <= 100; $i++) $all[] = ['id' => $i, 'clientId' => 1000 + ($i % 40), 'status' => 1];
echo "ignored filter, 100-row page: ", check($all, 7)['why'], "\n";
// 2. JSON object with numeric-string keys decodes as a list
$obj = json_decode('{"0":{"id":1,"clientId":7,"status":1}}', true);
echo "object with key \"0\": ", check($obj, 7)['ok'] ? 'ACCEPTED as a list' : 'refused', "\n";
// 3. a refusal's rows=null in a lenient caller
$r = check(null, 7);
set_error_handler(function ($no, $s) { echo "  (warning raised: ", $no === E_WARNING ? 'E_WARNING' : $no, ")\n"; return true; });
$n = 0; foreach ($r['rows'] as $x) $n++;
echo "foreach over rows=null ran $n times, no exception\n";
restore_error_handler();
echo "empty(rows=null): ", var_export(empty($r['rows']), true), "\n";
try { count($r['rows']); echo "count ok\n"; } catch (\TypeError $e) { echo "count(null): TypeError\n"; }
// 4. deep inspect conclusion on a failed read
$c = 'not array';
echo "deep inspect: ", (!empty($c) && $c > 0 ? 'YES' : 'NO'), "\n";
