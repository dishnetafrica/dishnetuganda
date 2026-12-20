<?php
declare(strict_types=1);
/*
 * The weakened copies of the 5.18.109 layer (root docs/81 §R), each caught by section ZB. A copy is judged by this
 * checkout's runner and sections with --root=<the copy>, so the layer's own code is never the copy's: a copy weakens what
 * the layer judges (a hunk, a held file, an added line), and the layer's code is shown load-bearing in-process instead
 * (ZB02's, ZB05's and ZB06's controls on the controls, ZB07 for the chain). ZBM4 plants in lib/JobWindow.php, which no
 * part changes, and ZB01's control keeps it neither declared nor held (root docs/81 §R.4 R1-15). ZBM6 and ZBM7 plant in
 * lib/KitTaxNote.php; ZB05 reads added lines of declared files too, so they stay caught once Part FW declares it, and
 * their pattern names the ZB05 rule each one breaks. TEST ONLY.
 */
$ZB_KIT_AT = "        \$v = trim((string)(\$config['ai_fact_kit_taxes'] ?? ''));\n";
$M = array_merge($M, [
    ['label' => 'ZBM1 an unmarked hunk in a declared changed file (a line added to r108_walk, far from every 5.18.109 marker)',
     'edits' => [['tests/fixtures/r108_revert.php', "function r108_walk(string \$tree): array\n{\n    \$out = [];\n", "function r108_walk(string \$tree): array\n{\n    \$out = [];\n    \$zbm1 = 1;\n"]],
     'sections' => 'ZB', 'cases' => 'ZB0[24]', 'pattern' => '/ZB02 every hunk is 5\.18\.109/'],
    ['label' => 'ZBM2 a 5.18.109 hunk that carries 5.18.108\'s marker in its added lines (beside the r109_less() line, so 5.18.109\'s marker covers it)',
     'edits' => [['tests/fixtures/r108_revert.php', "    \$real = realpath(r109_less(\$root, \$tmp));\n", "    \$real = realpath(r109_less(\$root, \$tmp));\n    // 5.18.108 (root docs/77 §QF.12): zbm2, an older marker carried into a 5.18.109 hunk\n"]],
     'sections' => 'ZB', 'cases' => 'ZB02', 'pattern' => '/ZB02 no hunk carries/'],
    ['label' => 'ZBM3 a pure deletion with no 5.18.109 marker where the line was (r108_walk\'s ksort)',
     'edits' => [['tests/fixtures/r108_revert.php', "\$out[substr(\$f->getPathname(), strlen(\$tree) + 1)] = \$f->getPathname();\n    ksort(\$out);\n    return \$out;\n", "\$out[substr(\$f->getPathname(), strlen(\$tree) + 1)] = \$f->getPathname();\n    return \$out;\n"]],
     'sections' => 'ZB', 'cases' => 'ZB0[24]', 'pattern' => '/ZB02 every hunk is 5\.18\.109/'],
    ['label' => 'ZBM4 an undeclared change to a runtime file (lib/JobWindow.php, which no part changes; ZB01\'s control keeps it undeclared)',
     'edits' => [['lib/JobWindow.php', "final class JobWindow\n{\n", "final class JobWindow\n{\n    // 5.18.109 (root docs/81 §R): zbm4, marked but undeclared\n"]],
     'sections' => 'ZB', 'cases' => 'ZB0[14]', 'pattern' => '/ZB01 against/'],
    ['label' => 'ZBM5 a held file changed (lib/StaffJobsGate.php), marked',
     'edits' => [['lib/StaffJobsGate.php', "<?php\n", "<?php\n// 5.18.109 (root docs/81 §R): zbm5, a held file changed\n"]],
     'sections' => 'ZB', 'cases' => 'ZB03', 'pattern' => '/ZB03 every held file/'],
    ['label' => 'ZBM6 an added runtime line reads a setting 3767406 never read and R109_SETTINGS does not declare',
     'edits' => [['lib/KitTaxNote.php', $ZB_KIT_AT, "        \$zbm6 = \$config['zb_brand_new_key'] ?? null;   // 5.18.109 (root docs/81 §R): zbm6\n" . $ZB_KIT_AT]],
     'sections' => 'ZB', 'cases' => 'ZB05', 'pattern' => '/ZB05 every setting/'],
    ['label' => 'ZBM7 an added runtime line calls a PHP 8 function (str_contains)',
     'edits' => [['lib/KitTaxNote.php', $ZB_KIT_AT, "        \$zbm7 = str_contains('a', 'b');   // 5.18.109 (root docs/81 §R): zbm7\n" . $ZB_KIT_AT]],
     'sections' => 'ZB', 'cases' => 'ZB05', 'pattern' => '/ZB05 no added code line/'],
]);
