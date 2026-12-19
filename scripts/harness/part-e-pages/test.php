<?php
/**
 * test.php — scripts/part-e-readings.php's pages() on synthetic uCRM answers (root docs/80 §FW.5). It takes the
 * function's text from the script (the script itself runs on load, so it is not included) and runs it against a fake
 * client that answers each page from a list. Exit 0 when every case holds; 1 otherwise. Run: php test.php
 *   php scripts/harness/part-e-pages/test.php [path to a part-e-readings.php]
 */
$src = (string)file_get_contents($argv[1] ?? __DIR__ . '/../../part-e-readings.php');
if (!preg_match('/^function pages\(GetOnlyCrm .*?^}\n/ms', $src, $m)) { echo "pages() not found\n"; exit(1); }
final class GetOnlyCrm
{
    public array $answers = []; public int $n = 0; public array $err = [];
    public function get(string $path) { $a = $this->answers[$this->n++] ?? null; $this->err = $a === null ? ['http_code' => 500] : []; return $a; }
    public function getLastError(): array { return $this->err; }
}
$printed = [];
function line(string $s = ''): void { $GLOBALS['printed'][] = $s; }
eval($m[0]);
$row = fn(int $id) => ['id' => $id];
$full = array_map($row, range(1, 3));
$cases = [   // label => [answers page by page (size 3), rows wanted (null: not read), the note's start ('' none), INCONCLUSIVE printed]
    'an empty list ([], and {} decodes alike)' => [[[]], [], '', true],
    'a body that is not JSON'                  => [[['raw' => '<html>']], null, 'uCRM answered something that is not JSON on page 1'],
    'an empty body'                            => [[['raw' => '']], null, 'uCRM answered something that is not JSON on page 1'],
    'a JSON object'                            => [[['a' => 1]], null, 'uCRM answered a JSON object, not a list, on page 1'],
    'one short page'                           => [[[$row(1), $row(2)]], [$row(1), $row(2)], ''],
    'a full page, then an empty one'           => [[$full, []], $full, ''],
    'a full page, then a failure'              => [[$full, null], $full, 'uCRM stopped answering on page 2'],
    'a full page, then an object'              => [[$full, ['a' => 1]], $full, 'uCRM answered a JSON object, not a list, on page 2'],
    'no answer at all'                         => [[null], null, 'uCRM stopped answering on page 1'],
];
$bad = 0;
foreach ($cases as $label => $case) {
    [$answers, $want, $note] = $case; $inc = $case[3] ?? false;
    $c = new GetOnlyCrm(); $c->answers = $answers; $printed = []; $before = $GLOBALS['emptyLists'] ?? 0;
    [$rows, $got] = pages($c, 'x?y=1', 3, 10);
    $okR = $rows === $want; $okN = $note === '' ? $got === '' : strpos($got, $note) === 0;
    $said = $printed === ['  INCONCLUSIVE — uCRM answered an empty list for x ([] and {} decode alike): read as no rows'] && ($GLOBALS['emptyLists'] ?? 0) === $before + 1;
    $okI = $inc ? $said : ($printed === [] && ($GLOBALS['emptyLists'] ?? 0) === $before);
    echo ($okR && $okN && $okI ? '  ok   ' : '  FAIL ') . $label . ($okR ? '' : ' — rows ' . json_encode($rows)) . ($okN ? '' : ' — note "' . $got . '"')
        . ($okI ? '' : ' — printed ' . json_encode($printed) . ', counted ' . (($GLOBALS['emptyLists'] ?? 0) - $before)) . "\n";
    if (!$okR || !$okN || !$okI) $bad++;
}
echo $bad === 0 ? "== pages(): all " . count($cases) . " cases hold ==\n" : "== pages(): $bad case(s) FAIL ==\n";
exit($bad === 0 ? 0 : 1);
