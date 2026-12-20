<?php
/**
 * test_total_to_get_connected.php — the upfront figure, and the two tax guesses.
 *
 * "How much will I pay to get Starlink installed?" was being answered with the
 * kit price, or with kit plus installation, and nothing else — so a customer
 * agreed to a number that was not the number.
 *
 * The list itself is the easy half. The dangerous half is tax, because there
 * are TWO wrong answers and they are equal and opposite: adding VAT to a
 * price that already includes it overcharges the customer by the rate, and
 * assuming inclusive when it is exclusive undercharges DishNet by the same.
 * Nothing in the catalogue mapper carries the treatment — it keeps id, name,
 * price and unit, and drops every tax field uCRM returns — so the assistant
 * has no basis for either answer and must not produce one.
 *
 * The other quiet failure this covers: a total with a missing line reads as
 * complete. A regulatory charge nobody listed is not zero; it is unknown, and
 * saying so is the difference between a quote and a surprise.
 *
 * 5.18.109 (root docs/80 §FW.3.6): the prompt checked first is South Sudan's (no profile, no shillings), whose words stay
 * byte for byte. Uganda's sales prompt names the Regulatory Fee in place of "a regulatory or UCC charge", and its TAX rule
 * defers to a stated fact that the prices are inclusive of all taxes; both are checked after it, with the same pins.
 */
declare(strict_types=1);

$root = dirname(__DIR__);
require_once $root . '/lib/DishNetAiBrain.php';

$pass = 0; $fail = 0;
function ok(string $m): void  { global $pass; $pass++; echo "  ok   {$m}\n"; }
function bad(string $m, string $d=''): void { global $fail; $fail++; echo "  FAIL {$m}\n"; if($d)echo "       {$d}\n"; }
function is_(bool $c, string $m, string $d=''): void { $c ? ok($m) : bad($m, $d); }
function has(string $m, string $h, string $n): void { is_(stripos($h,$n)!==false,$m,'missing: '.$n); }

$ctx = ['channel' => 'sales', 'medium' => 'whatsapp', 'customer' => null, 'history' => [],
        'message' => 'how much will I pay to get Starlink installed?'];
$p = (new DishNetAiBrain(['claude_api_key' => 'k']))->promptPreview($ctx);   // 5.18.109 (root docs/80 §FW.3.6): South Sudan's

echo "\nThe kit price alone is not the answer\n";
has('the rule exists',            $p, 'WHAT IT COSTS TO GET CONNECTED');
has('and says so explicitly',     $p, 'never answer with the kit price alone');
has('named as the usual surprise',$p, 'surprised later');

echo "\nIt is a list, then a labelled total, then the monthly separately\n";
has('one line each',           $p, 'one line each');
has('the kit',                 $p, 'the kit, the installation');
has('the total is labelled',   $p, 'TOTAL TO GET CONNECTED');
has('monthly comes after it',  $p, 'on its own line, after the total');
has('and never inside it',     $p, 'never inside it');
has('so neither can be read as the other', $p, 'read one figure as the other');

echo "\nA charge we do not have is named, not dropped (South Sudan's words)\n";
// The quiet one: a total missing a line still looks like a total.
has('missing lines are named',   $p, 'NEVER DROPPED');
has('a UCC charge is the example',$p, 'regulatory or UCC');
has('not invented',              $p, 'do not invent it');
has('not treated as zero',       $p, 'do not treat it as zero');
has('and why that matters',      $p, 'reads as complete and is not');

echo "\nTax is never calculated in a chat\n";
has('the rule is absolute',        $p, 'TAX IS NEVER YOURS TO CALCULATE');
has('no rate is stated',           $p, 'never state a VAT amount or a rate you');
has('no percentage is worked out', $p, 'work one out as a percentage yourself');

echo "\nAnd neither tax assumption is allowed — they are equal and opposite (South Sudan's words)\n";
has('not assumed inclusive', $p, 'never assume the prices you hold are tax-inclusive');
has('nor exclusive',         $p, 'never assume they are');
has('the cost is symmetric', $p, 'opposite directions');
has('so the quotation confirms it', $p, 'quotation confirms the tax treatment');

echo "\nNo rate is written anywhere in the rule\n";
// Uganda VAT is 18%. The moment that number appears here it is a second tax
// table, and it will be wrong the year it changes.
foreach (['18%', '18 %', '0.18'] as $rate) {
    is_(strpos($p, $rate) === false, 'no "' . $rate . '" in the prompt',
        'a rate written here is a rate nobody updates');
}

// 5.18.109 (root docs/80 §FW.3.6): Uganda's sales prompt — the same list, total and monthly pins; the fee by its name; no tax
// office; the TAX rule defers to a stated fact, and the non-offer branch still sums the listed prices
echo "\nUganda: the Regulatory Fee by its name, no tax office, and the TAX rule defers to a stated fact\n";
$pu = (new DishNetAiBrain(['claude_api_key' => 'k', 'tenant_profile' => 'uganda', 'currency_code' => 'UGX']))->promptPreview($ctx);
foreach (['WHAT IT COSTS TO GET CONNECTED', 'never answer with the kit price alone', 'the kit, the installation', 'TOTAL TO GET CONNECTED',
          'on its own line, after the total', 'never inside it', 'NEVER DROPPED', 'do not invent it', 'TAX IS NEVER YOURS TO CALCULATE',
          'never state a VAT amount or a rate you', 'work one out as a percentage yourself', 'opposite directions',
          'give the total as the sum of the listed prices'] as $n) has('Uganda keeps: ' . $n, $pu, $n);
is_(substr_count($pu, 'the Regulatory Fee, a delivery fee') === 1, 'Uganda: "the Regulatory Fee, a delivery fee", once');
is_(preg_match('/\bUCC\b/', $pu) === 0 && preg_match('/\bURA\b/', $pu) === 0, 'Uganda: no "UCC" and no "URA" as a word anywhere in the prompt');
has('Uganda: the rule defers to a stated fact', $pu, 'says the listed prices are inclusive of all taxes, say so when asked, and never add a tax on top');
is_(stripos($pu, 'never assume the prices you hold are tax-inclusive') === false, 'Uganda: the old "never assume … tax-inclusive" sentence is gone');
is_(stripos($pu, 'support charges') === false, 'Uganda: no Support Charges');
foreach (['18%', '18 %', '0.18'] as $rate) is_(strpos($pu, $rate) === false, 'Uganda: no "' . $rate . '" in the prompt');
is_(strpos($p, 'the Regulatory Fee, a delivery fee') === false && strpos($p, 'inclusive of all taxes, say so') === false,
    'control: South Sudan\'s prompt carries neither Uganda wording');

echo "\nThe knowledge rows say the same, and carry no figures\n";
$seed = json_decode((string)file_get_contents($root . '/tools/knowledge_seed.json'), true);
$by = [];
foreach ($seed['items'] as $r) $by[$r['item_key']] = $r;
foreach (['TOTAL_TO_GET_CONNECTED', 'RULE_NEVER_CALCULATE_TAX', 'FEE_REGULATORY'] as $k) {   // 5.18.109 (root docs/80 §FW.3.6): and the new row
    is_(isset($by[$k]), $k . ' exists');
    $body = (string)($by[$k]['answer'] ?? '') . ' ' . (string)($by[$k]['wa_answer'] ?? '');
    is_(!preg_match('/\b\d{1,2}\s*%/', $body), $k . ' states no tax rate');
    is_(!preg_match('/UGX\s*[\d,]{4,}/i', $body), $k . ' states no price');
}
// 5.18.109 (root docs/80 §FW.3.6): the four rows Part FW rewrites name no tax office and no Support Charges
foreach (['TBC_REGULATORY', 'TOTAL_TO_GET_CONNECTED', 'RULE_NEVER_CALCULATE_TAX', 'FEE_REGULATORY'] as $k) {
    $body = (string)($by[$k]['title'] ?? '') . ' ' . (string)($by[$k]['answer'] ?? '') . ' ' . (string)($by[$k]['wa_answer'] ?? '');
    is_(preg_match('/\b(?:UCC|URA)\b/', $body) === 0 && stripos($body, 'support charges') === false, $k . ' names no UCC, no URA and no Support Charges');
}
has('the total row keeps monthly out of the total',
    (string)$by['TOTAL_TO_GET_CONNECTED']['answer'], 'never folded into the total');
has('and the rule covers levies too',
    (string)$by['RULE_NEVER_CALCULATE_TAX']['answer'], 'a levy or any statutory figure');

echo "\nA package already contains its parts\n";
// The catalogue carries Starlink Mini Kit, Professional Installation AND
// Starlink Mini Package — and the package is exactly the two added together.
// A flat list invites both mistakes: adding installation on top of a package,
// and adding the parts up when the package is the cheaper offer. The Luuka
// customer was quoted kit plus installation while the package sat in the same
// catalogue for fifty thousand less.
has('packages are recognised',      $p, 'PACKAGES ALREADY CONTAIN THEIR PARTS');
has('installation is not added on top', $p, 'never add a separately listed kit or installation');
has('and why that matters',         $p, 'charges the customer twice');
has('the package is quoted, not rebuilt', $p, 'quote the package rather than adding its parts');
has('the two figures may differ',   $p, 'not always the same figure');
has('and the gap is not explained away', $p, 'do not call it a discount');

echo "\nThe knowledge row says the same\n";
$pk = (string)($by['PACKAGES_INCLUDE_INSTALLATION']['answer'] ?? '');
is_($pk !== '', 'PACKAGES_INCLUDE_INSTALLATION exists');
has('never billed twice', $pk, 'bills the customer twice');
is_(!preg_match('/UGX\s*[\d,]{4,}/i', $pk), 'and carries no price');

echo "\nThe existing price discipline is untouched\n";
// Yesterday's fix: quote what you hold even when one line is missing. The new
// rule must not have reintroduced withholding.
has('still quotes what it has',   $p, 'quote everything else anyway');
has('still never estimates',      $p, 'Never estimate the missing');
has('and monthly vs one-time survives', $p, 'MONEY IS TWO SEPARATE THINGS');

printf("\n%d passed, %d failed\n", $pass, $fail);
exit($fail === 0 ? 0 : 1);
