<?php
/**
 * patterns.php — S13 of run.sh (root docs/80 §FW.3.7, PE-1, PE-3, CK-3): the readers' copies of the two patterns that
 * carry the Regulatory Fee's amount. They run where scripts/fee-amount.php and scripts/fw-wording.php cannot be included
 * (inside the plugin's container, from standard input), so each holds its own copy; this says whether every copy is
 * exactly fee-amount.php's FA_RE or fw-wording.php's FW_RE.
 *   php patterns.php <fee-amount.php> <fw-wording.php> <file>...
 * For each file it prints one line: "<file>: fa=<n> fw=<n> other=<n>", counting every string literal in it that starts
 * "/^Kit prices" and ends "$/", evaluated as PHP evaluates it. Exit 2 when a constant cannot be found.
 */
$const = function (string $f, string $name): string {
    if (!preg_match('/^const ' . $name . ' = (.*);$/m', (string)file_get_contents($f), $m)) { fwrite(STDERR, "no $name in $f\n"); exit(2); }
    return (string)eval('return ' . $m[1] . ';');
};
$fa = $const($argv[1], 'FA_RE');
$fw = $const($argv[2], 'FW_RE');
foreach (array_slice($argv, 3) as $f) {
    preg_match_all('/(["\'])(\/\^Kit prices[^\n]*?\$\/)\1/', (string)file_get_contents($f), $m, PREG_SET_ORDER);
    $n = ['fa' => 0, 'fw' => 0, 'other' => 0];
    foreach ($m as $lit) {
        $v = (string)eval('return ' . $lit[1] . $lit[2] . $lit[1] . ';');
        $n[$v === $fa ? 'fa' : ($v === $fw ? 'fw' : 'other')]++;
    }
    echo basename($f) . ': fa=' . $n['fa'] . ' fw=' . $n['fw'] . ' other=' . $n['other'] . "\n";
}
