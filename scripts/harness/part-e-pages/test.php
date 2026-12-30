<?php
/**
 * test.php — scripts/part-e-readings.php's pages() on synthetic uCRM answers, and the run's end (root docs/80 §FW.5).
 * It takes the function's text and the end's text from the script (the script itself runs on load, so it is not
 * included), runs pages() against a fake client that answers each page from a list, and evaluates the end with its
 * counters set. Exit 0 when every case holds; 1 otherwise. Run: php test.php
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
    $said = $printed === ['  INCONCLUSIVE — uCRM answered an empty list for x?y=1 ([] and {} decode alike): read as no rows'] && ($GLOBALS['emptyLists'] ?? 0) === $before + 1;
    $okI = $inc ? $said : ($printed === [] && ($GLOBALS['emptyLists'] ?? 0) === $before);
    echo ($okR && $okN && $okI ? '  ok   ' : '  FAIL ') . $label . ($okR ? '' : ' — rows ' . json_encode($rows)) . ($okN ? '' : ' — note "' . $got . '"')
        . ($okI ? '' : ' — printed ' . json_encode($printed) . ', counted ' . (($GLOBALS['emptyLists'] ?? 0) - $before)) . "\n";
    if (!$okR || !$okN || !$okI) $bad++;
}
// The run's end (its last lines, from the exit-code rule to exit()), evaluated with exit() returned: an empty list alone
// must leave the run INCONCLUSIVE and not clean (review 2, C3/D3). Its controls: nothing set ends clean; PARTIAL alone is 3.
if (!preg_match('/^if \(\$rc === 0 && \(\$partial.*?^exit\(\$rc\);\n/ms', $src, $m2)) { echo "the run's end not found\n"; exit(1); }
$endCode = str_replace('exit($rc);', 'return $rc;', $m2[0]);
$runEnd = function (array $v) use ($endCode) { extract($v); return eval($endCode); };
$base = ['rc' => 0, 'partial' => false, 'emptyLists' => 0, 'bookMissed' => 0, 'extraMissed' => 0, 'qfMissed' => 0, 'services' => [['id' => 1]]];
$ends = [   // label => [overrides, exit wanted, a line wanted, a line that must be absent]
    'an empty list alone'   => [['emptyLists' => 1], 3, '== done: 1 uCRM list(s) answered empty — INCONCLUSIVE', '== done: every section read =='],
    'nothing (the control)' => [[], 0, '== done: every section read ==', 'INCONCLUSIVE'],
    'PARTIAL alone'         => [['partial' => true], 3, '== done: the uCRM counts are PARTIAL', '== done: every section read =='],
];
foreach ($ends as $label => [$over, $wantRc, $wantLine, $notLine]) {
    $printed = [];
    $rc = $runEnd(array_merge($base, $over));
    $all = implode("\n", $printed);
    $ok = $rc === $wantRc && strpos($all, $wantLine) !== false && strpos($all, $notLine) === false;
    echo ($ok ? '  ok   ' : '  FAIL ') . 'the run\'s end: ' . $label . ($ok ? '' : ' — exit ' . var_export($rc, true) . ', printed ' . json_encode($printed)) . "\n";
    if (!$ok) $bad++;
}
$n = count($cases) + count($ends);
echo $bad === 0 ? "== pages() and the run's end: all $n cases hold ==\n" : "== pages() and the run's end: $bad case(s) FAIL ==\n";
exit($bad === 0 ? 0 : 1);
