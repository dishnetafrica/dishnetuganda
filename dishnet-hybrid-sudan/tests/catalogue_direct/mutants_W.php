<?php
declare(strict_types=1);
/** Weakened copies for section W of tests/test_catalogue_direct.php (5.18.107, root docs/76 §W.6; §L W.6 "Weakened copies"):
 * the box listing every not-offered plan; the box from an extra uCRM read; and two more — a last-good read with no age, the
 * KYC hint for any plan not offered. Each anchor is found exactly once. Appended to $QFU_MUTANTS by the runner. TEST ONLY. */
$QFU_MUTANTS = array_merge($QFU_MUTANTS, [
    ['label' => 'CWM1 the box listing every not-offered plan', 'file' => 'tabs/sales/ucrm_catalogue.php',
     'old' => '$_c3Two = array_values(array_filter($_c3NotPlan, function ($n) { return ($n[\'why\'] ?? \'\') === \'price_differs\'; }));',
     'new' => '$_c3Two = $_c3NotPlan;', 'sections' => 'W', 'pattern' => '/W1 one box/'],
    ['label' => 'CWM2 the box from an extra uCRM read', 'file' => 'tabs/sales/ucrm_catalogue.php',
     'old' => '$_c3Two = array_values(array_filter($_c3NotPlan, function ($n) { return ($n[\'why\'] ?? \'\') === \'price_differs\'; }));',
     'new' => '$_c3Two = array_values(array_filter((array)(UcrmQuoteLines::forDirectUse(isset($crm) ? $crm : null, $_c3Cfg, $_c3Set)->offered($_c3Cat->installProductId(), $_c3Cat->hiddenIds())[\'not_offered\'] ?? []), function ($n) { return ($n[\'kind\'] ?? \'\') === \'plan\' && ($n[\'why\'] ?? \'\') === \'price_differs\'; }));', 'sections' => 'W', 'pattern' => '/W2 /'],
    ['label' => 'CWM3 a last-good read with no age', 'file' => 'tabs/sales/ucrm_catalogue.php',
     'old' => '$_c3At = (!empty($_c3Pg[\'stale\']) && $_c3Pg[\'uql\'] !== null) ? (int)($_c3Pg[\'uql\']->catalogue()[\'at\'] ?? 0) : 0;',
     'new' => '$_c3At = 0;', 'sections' => 'W', 'pattern' => '/W3 uCRM down/'],
    ['label' => 'CWM4 the KYC hint for any plan not offered', 'file' => 'tabs/sales/kyc_form.php',
     'old' => 'if (($_q103R[\'kind\'] ?? \'\') === \'plan\' && ($_q103R[\'why\'] ?? \'\') === \'price_differs\') $_q103[\'two_prices\']',
     'new' => 'if (($_q103R[\'kind\'] ?? \'\') === \'plan\') $_q103[\'two_prices\']', 'sections' => 'W', 'pattern' => '/W5 the hint line/'],
]);
