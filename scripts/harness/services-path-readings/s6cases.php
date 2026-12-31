<?php
/**
 * s6cases.php — N-SP5's copy of WaAutoReplyService::getCrm()'s lines (root docs/83 §7.1): the script's copy, loaded with
 * SPR_RULE_ONLY defined, against the INSTALLED file, byte for byte (3dceff8 lib/WaAutoReplyService.php:696-700), and
 * run over a table of settings, each with the answer the installed lines give: S6's client built, yes or no. The control
 * on the case "both keys set gives yes": the same lines run as a plain function (no $this) give no, and fail it.
 *
 *   php s6cases.php <scripts/services-path-readings.php> <the installed lib/WaAutoReplyService.php> <its lib/CrmApiClient.php>
 * Prints one line per assertion and "s6: N ok, M failed"; exits 0 only when none failed. Every value is fictitious.
 */
[$READER, $WA, $CRM] = [(string)($argv[1] ?? ''), (string)($argv[2] ?? ''), (string)($argv[3] ?? '')];
if (!is_file($READER) || !is_file($WA) || !is_file($CRM)) { fwrite(STDERR, "give the readings script, WaAutoReplyService.php and CrmApiClient.php\n"); exit(2); }
$pass = 0; $fail = 0;
function s6_is(bool $c, string $m, string $d = ''): void
{
    global $pass, $fail;
    if ($c) { $pass++; echo "  ok   {$m}\n"; } else { $fail++; echo "  FAIL {$m}" . ($d !== '' ? "\n       {$d}" : '') . "\n"; }
}
require $CRM;
define('SPR_RULE_ONLY', true);
ob_start(); require $READER; $printed = (string)ob_get_clean();
s6_is($printed === '' && defined('SPR_S6_LINES') && function_exists('spr_s6_built'), 'the script, loaded for its rule, gives SPR_S6_LINES and spr_s6_built and prints nothing');
$lines = file($WA, FILE_IGNORE_NEW_LINES);
$installed = implode("\n", array_slice($lines, 695, 5));
s6_is(SPR_S6_LINES === $installed, "the copy is the installed lines 696-700, byte for byte", json_encode([SPR_S6_LINES, $installed]));
s6_is(trim($lines[693] ?? '') === 'try {' && trim($lines[700] ?? '') === '} catch (\Throwable $e) {}', 'in the installed file they sit inside try { … } catch (\Throwable $e) {} (:694, :701), as the copy runs them');
s6_is(trim($lines[1] ?? '') === 'declare(strict_types=1);', 'the installed file is strict (:2), as the copy runs');
s6_is(strpos(file_get_contents($READER), "eval(\"declare(strict_types=1);") !== false, "the copy is evaluated with its own declare(strict_types=1)");

// [what, the settings, the installed lines' answer]
$CASES = [
    ['both keys set', ['crm_base_url' => 'http://u.invalid/api', 'crm_api_key' => 'k1'], true],
    ['ucrm_base_url + ucrm_api_key', ['ucrm_base_url' => 'http://u.invalid/api', 'ucrm_api_key' => 'k1'], true],
    ['crm_base_url + ucrm_api_key', ['crm_base_url' => 'http://u.invalid/api', 'ucrm_api_key' => 'k1'], true],
    ['crm_base_url null, ucrm_base_url set (?? falls through null)', ['crm_base_url' => null, 'ucrm_base_url' => 'http://u.invalid', 'crm_api_key' => 'k1'], true],
    ['a key padded with spaces', ['crm_base_url' => 'http://u.invalid', 'crm_api_key' => '  k1  '], true],
    ['nothing set', [], false],
    ['the URL alone', ['crm_base_url' => 'http://u.invalid'], false],
    ['the key alone', ['crm_api_key' => 'k1'], false],
    ['the URL spaces only (trim)', ['crm_base_url' => '   ', 'crm_api_key' => 'k1'], false],
    ['the URL "0"', ['crm_base_url' => '0', 'crm_api_key' => 'k1'], false],
    ['the key " 0 " (trim, then "0")', ['crm_base_url' => 'http://u.invalid', 'crm_api_key' => ' 0 '], false],
    ['the URL "" and ucrm_base_url set (?? stops at "")', ['crm_base_url' => '', 'ucrm_base_url' => 'http://u.invalid', 'crm_api_key' => 'k1'], false],
    ['the URL a number (strict: trim() throws, the catch swallows it)', ['crm_base_url' => 12345, 'crm_api_key' => 'k1'], false],
    ['the key a number (strict)', ['crm_base_url' => 'http://u.invalid', 'crm_api_key' => 4242], false],
    ['the URL an array', ['crm_base_url' => ['x'], 'crm_api_key' => 'k1'], false],
];
foreach ($CASES as [$what, $cfg, $want]) {
    $got = spr_s6_built($cfg);
    s6_is($got === $want, "S6 " . ($want ? 'yes' : 'no') . " — {$what}", 'got ' . var_export($got, true));
}
// the control: the same lines as a plain function, no class (so no $this): the catch swallows the Error, and no client
eval('function s6_plain(array $config) { $crm = null; try {' . "\n" . SPR_S6_LINES . "\n" . '} catch (\Throwable $e) {} return $crm; }');
s6_is(!(s6_plain($CASES[0][1]) instanceof CrmApiClient), 'the control: run as a plain function, the same lines give no client for "both keys set" — that case fails them');
printf("s6: %d ok, %d failed\n", $pass, $fail);
exit($fail === 0 ? 0 : 1);
