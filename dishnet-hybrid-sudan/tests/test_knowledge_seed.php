<?php
/**
 * test_knowledge_seed.php — the knowledge base must not argue with itself.
 *
 * BUSINESS_PLANS said, as an approved fact, that DishNet Business includes a
 * public IP. TBC_SLA_STATIC_IP said "business SLA terms and public/static IP
 * availability" had no approved answer, and tbc rows carry the strongest
 * instruction in the whole prompt: never improvise, reply only with the holding
 * line, escalate.
 *
 * Both were in front of the model on every sales message. Told to answer and to
 * refuse the same question, it took the safer branch and hedged — on business
 * enquiries, which are the most valuable ones we get.
 *
 * The first half of this file is the guard against that returning. The second
 * half covers --refresh-seeded, which exists because insert-or-ignore could
 * never have corrected a wrong seeded row, and which must never overwrite an
 * operator's own wording.
 */
declare(strict_types=1);

$root = dirname(__DIR__);
$pass = 0; $fail = 0;
function ok(string $m): void  { global $pass; $pass++; echo "  ok   {$m}\n"; }
function bad(string $m, string $d=''): void { global $fail; $fail++; echo "  FAIL {$m}\n"; if($d)echo "       {$d}\n"; }
function is_(bool $c, string $m, string $d=''): void { $c ? ok($m) : bad($m, $d); }

$seed = json_decode((string)file_get_contents($root . '/tools/knowledge_seed.json'), true);
$items = $seed['items'] ?? [];
$by = [];
foreach ($items as $r) $by[$r['item_key']] = $r;

echo "\nThe seed is loadable and populated\n";
is_(count($items) > 20, count($items) . ' rows');
is_(count($by) === count($items), 'every item_key is unique',
    'a duplicate key would silently lose one row to INSERT OR IGNORE');

echo "\nNothing on the never-answer list contradicts an approved fact\n";
// The regression guard. A tbc row silences a topic completely, so a topic
// answered by a fact must never also appear as tbc.
$tbcText = '';
foreach ($items as $r) {
    if (($r['kind'] ?? '') === 'tbc') $tbcText .= ' ' . strtolower((string)($r['title'] ?? ''));
}
foreach (['public ip', 'static ip', 'public/static ip', 'regulatory fee'] as $topic) {   // 5.18.109 (root docs/80 §FW.3.6): and the fee
    is_(strpos($tbcText, $topic) === false,
        'no tbc row silences "' . $topic . '"',
        'BUSINESS_PLANS and PUBLIC_IP answer this — a tbc row would override both');
}
// 5.18.109 (root docs/80 §FW.3.6): "regulatory fee" alone passes on 3767406's title too; the word itself must leave every tbc
// title, or "what is the Regulatory Fee" is silenced beside FEE_REGULATORY
is_(preg_match('/\bregulatory\b/i', $tbcText) === 0, 'no tbc title carries the word "regulatory"', trim($tbcText));

echo "\nSLA terms are still unapproved, and still refused\n";
// Loosening the public-IP topic must not have loosened the one next to it:
// uptime guarantees and signed contracts genuinely have no approved answer.
is_(($by['TBC_SLA_STATIC_IP']['kind'] ?? '') === 'tbc', 'the SLA row is still tbc');
$slaTitle = strtolower((string)($by['TBC_SLA_STATIC_IP']['title'] ?? ''));
is_(strpos($slaTitle, 'uptime') !== false, 'and it still covers guaranteed uptime');
is_(strpos($slaTitle, 'contract') !== false, 'and signed contracts');

echo "\nPublic IP is answerable, and answered correctly\n";
$pip = strtolower((string)($by['PUBLIC_IP']['answer'] ?? ''));
is_(($by['PUBLIC_IP']['kind'] ?? '') === 'fact', 'PUBLIC_IP is an approved fact');
is_(strpos($pip, 'business') !== false, 'it names Business as where the public IP is');
is_(strpos($pip, 'not with residential') !== false || strpos($pip, 'cgnat') !== false,
    'and is explicit that Residential will not do it');
is_(strpos($pip, 'live catalogue') !== false, 'while still taking the price from the catalogue',
    'a knowledge row must never become a second price list');

echo "\nThe objections a Ugandan customer actually raises are covered\n";
foreach (['OBJECTION_TOO_EXPENSIVE'  => 'price is too high',
          'OBJECTION_IMPORT_MYSELF'  => 'I will import it myself',
          'OBJECTION_DISCOUNT'       => 'can I have a discount',
          'OBJECTION_CHEAPER_KIT'    => 'someone is cheaper',
          'INSTALLATION_SCOPE'       => 'what installation includes'] as $key => $what) {
    is_(isset($by[$key]), 'there is an approved answer for: ' . $what);
}

echo "\nAnd none of them invents authority we do not have\n";
$disc = strtolower((string)($by['OBJECTION_DISCOUNT']['answer'] ?? ''));
is_(strpos($disc, 'no authority to discount') !== false, 'discounts are never offered by the AI');
$imp = strtolower((string)($by['OBJECTION_IMPORT_MYSELF']['answer'] ?? ''));
is_(strpos($imp, 'never claim an import is illegal') !== false,
    'and importing is never called illegal — we make no regulatory claims');
$inst = strtolower((string)($by['INSTALLATION_SCOPE']['answer'] ?? ''));
is_(strpos($inst, 'not every site') !== false,
    'the standard installation price is not promised for every site');

// 5.18.109 (root docs/80 §FW.3.6, FW-O8): the fee's own row, and the four rows Part FW rewrites
echo "\nThe Regulatory Fee is answered, and the four rows name no tax office\n";
require_once $root . '/lib/EmailReplyPolicy.php';
$FEE = 'The Regulatory Fee is a one-time registration fee for each Starlink kit, paid on top of the kit price.';
is_(isset($by['FEE_REGULATORY']) && ($by['FEE_REGULATORY']['kind'] ?? '') === 'fact' && ($by['FEE_REGULATORY']['title'] ?? '') === 'What is the Regulatory Fee',
    'FEE_REGULATORY: an approved fact, "What is the Regulatory Fee"');
is_(($by['FEE_REGULATORY']['answer'] ?? '') === $FEE && substr(hash('sha256', $FEE), 0, 12) === '94834703c405' && !isset($by['FEE_REGULATORY']['wa_answer']),
    'its answer, byte for byte (sha256 prefix 94834703c405), and no WhatsApp form');
is_(($by['TBC_REGULATORY']['title'] ?? '') === 'licensing or legality questions, and which authority regulates Starlink' && ($by['TBC_REGULATORY']['kind'] ?? '') === 'tbc',
    'TBC_REGULATORY: still tbc, its new title');
foreach (['TBC_REGULATORY', 'TOTAL_TO_GET_CONNECTED', 'RULE_NEVER_CALCULATE_TAX', 'FEE_REGULATORY'] as $k) {
    $body = (string)($by[$k]['title'] ?? '') . ' ' . (string)($by[$k]['answer'] ?? '') . ' ' . (string)($by[$k]['wa_answer'] ?? '');
    is_(preg_match('/\d/', $body) === 0 && preg_match('/\b(?:UCC|URA)\b/', $body) === 0 && stripos($body, 'support charges') === false
        && empty(EmailReplyPolicy::scanForEscalation($body)['escalate']),
        $k . ': no digit, no UCC, no URA, no Support Charges, and the escalation scan finds nothing', $body);
}
is_(strpos((string)($by['GENUINE_STARLINK']['answer'] ?? '') . (string)($by['GENUINE_STARLINK']['wa_answer'] ?? ''), 'URA') !== false,
    'control: the genuine-kit row still names the URA EFRIS fiscal code (FW-O5), so the URA check is limited to the four');

echo "\nNo knowledge row carries a price\n";
// uCRM is the source of truth. A number typed into a knowledge row is a second
// price list that nobody remembers to update.
foreach ($items as $r) {
    $body = (string)($r['answer'] ?? '') . ' ' . (string)($r['wa_answer'] ?? '');
    // "UGX 0 upfront" is the Flex proposition, not a catalogue price.
    $body = str_replace('UGX 0', '', $body);
    if (preg_match('/UGX\s*[\d,]{4,}/i', $body, $m)) {
        bad('no price in ' . $r['item_key'], 'found: ' . $m[0]);
    }
}
ok('no catalogue price is hardcoded in any knowledge row');

// ══════════════════════════════════════════════════════════════════════════
//  --refresh-seeded, against a real database
// ══════════════════════════════════════════════════════════════════════════
require_once $root . '/lib/KnowledgeSeeder.php';

$pdo = new PDO('sqlite::memory:');
$pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$pdo->exec("CREATE TABLE knowledge_items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    item_key TEXT UNIQUE, kind TEXT, title TEXT, answer TEXT, wa_answer TEXT,
    status TEXT DEFAULT 'approved', updated_by TEXT)");

$rows = [
    ['item_key' => 'A_SEEDED',  'kind' => 'fact', 'title' => 'right', 'answer' => 'right'],
    ['item_key' => 'B_EDITED',  'kind' => 'fact', 'title' => 'ours',  'answer' => 'ours'],
];

echo "\nA first run adds everything\n";
$r = KnowledgeSeeder::apply($pdo, $rows);
is_($r['added'] === 2, 'both rows added');
is_($r['kept'] === 0 && !$r['corrected'], 'nothing kept or corrected on an empty table');

echo "\nRunning it again changes nothing\n";
$r = KnowledgeSeeder::apply($pdo, $rows);
is_($r['added'] === 0 && $r['kept'] === 2, 'idempotent — the original guarantee still holds');

echo "\nWithout the flag, a wrong seeded row stays wrong\n";
// The behaviour that made the public-IP contradiction unfixable in the field.
$pdo->exec("UPDATE knowledge_items SET answer='wrong' WHERE item_key='A_SEEDED'");
$r = KnowledgeSeeder::apply($pdo, $rows);
$get = fn(string $k, string $col) => $pdo->query(
    "SELECT {$col} FROM knowledge_items WHERE item_key='{$k}'")->fetchColumn();
is_($get('A_SEEDED', 'answer') === 'wrong', 'insert-or-ignore cannot correct it',
    'this is why --refresh-seeded had to exist');

echo "\nWith the flag, it is corrected\n";
$r = KnowledgeSeeder::apply($pdo, $rows, true);
is_($get('A_SEEDED', 'answer') === 'right', 'the seeded row is put back to the approved text');
is_($r['corrected'] === ['A_SEEDED'], 'and it is reported, not corrected silently');

echo "\nBut an operator's own wording is never overwritten\n";
// The line this must not cross. Their text is the approved text.
$pdo->exec("UPDATE knowledge_items SET answer='the operator wrote this', updated_by='admin'
             WHERE item_key='B_EDITED'");
$r = KnowledgeSeeder::apply($pdo, $rows, true);
is_($get('B_EDITED', 'answer') === 'the operator wrote this',
    'the edited row is left exactly as the operator left it');
is_($r['protected'] === ['B_EDITED'], 'and it is named, so the change can be applied deliberately');
is_(!in_array('B_EDITED', $r['corrected'], true), 'it is never counted as corrected');

echo "\nA row that already matches is not touched or reported\n";
$r = KnowledgeSeeder::apply($pdo, $rows, true);
is_(!$r['corrected'], 'no churn on an already-correct row',
    'a report that cries wolf every run stops being read');

// 5.18.109 (root docs/80 §FW.3.6): the switch-on's refresh, on 3767406's four rows as seeded — the first session's step 5
// corrects two and adds one, TOTAL untouched; a row a person edited is reported and kept; then TOTAL alone at the switch-on
echo "\nPart FW's refresh: two corrected, one added, TOTAL left for the switch-on\n";
$OLD_ROWS = [
    ['item_key' => 'TBC_REGULATORY', 'kind' => 'tbc', 'title' => 'regulatory, licensing or legality questions'],
    ['item_key' => 'TOTAL_TO_GET_CONNECTED', 'kind' => 'fact', 'title' => 'What will I pay to get Starlink installed', 'answer' => 'Never answer this with the kit price alone. Give it as a list — the kit, the installation, and any other one-time charge that is in the live catalogue — then a clearly labelled TOTAL TO GET CONNECTED, then the monthly plan separately after it, never folded into the total. Anything that belongs on the list but is not in the catalogue, such as a regulatory or UCC charge, is named as a line still to be confirmed rather than left out: a total with a charge missing reads as complete and is not. Tax is never calculated in chat — do not state a rate, do not work out a percentage, and do not assume the listed prices are tax-inclusive or tax-exclusive. Where the tax treatment is not in the data, give the sum of the listed prices and say the quotation confirms the tax.', 'wa_answer' => 'Here\'s what it takes to get connected:
• Starlink kit — [from catalogue]
• Professional installation — [from catalogue]
TOTAL TO GET CONNECTED: [sum]
Then [plan] at [price] per month.
Your quotation confirms any regulatory charge and the tax treatment.'],
    ['item_key' => 'RULE_NEVER_CALCULATE_TAX', 'kind' => 'rule', 'title' => 'Tax and regulatory charges are quoted, never computed', 'answer' => 'Never state a VAT rate or amount, a UCC charge, a levy or any statutory figure unless it appears in the live catalogue or approved knowledge. Never derive one by applying a percentage. Never assume a listed price includes tax, and never assume it excludes tax — guessing either way is wrong by the same amount in opposite directions, and one of them overcharges a customer. Where the treatment is unclear, say the quotation confirms it and hand over.'],
];
$fw = new PDO('sqlite::memory:');
$fw->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
$fw->exec("CREATE TABLE knowledge_items (id INTEGER PRIMARY KEY AUTOINCREMENT, item_key TEXT UNIQUE, kind TEXT, title TEXT, answer TEXT, wa_answer TEXT,
    status TEXT DEFAULT 'approved', updated_by TEXT)");
KnowledgeSeeder::apply($fw, $OLD_ROWS);
$pick = fn(array $keys) => array_values(array_filter($items, fn($i) => in_array((string)$i['item_key'], $keys, true)));
$r = KnowledgeSeeder::apply($fw, $pick(['TBC_REGULATORY', 'RULE_NEVER_CALCULATE_TAX', 'FEE_REGULATORY']), true);
$val = fn(string $k, string $c) => $fw->query("SELECT {$c} FROM knowledge_items WHERE item_key='{$k}'")->fetchColumn();
is_([$r['corrected'], $r['added'], $r['protected']] === [['TBC_REGULATORY', 'RULE_NEVER_CALCULATE_TAX'], 1, []], 'step 5: two corrected, one added, none protected', json_encode($r));
is_($val('TOTAL_TO_GET_CONNECTED', 'answer') === $OLD_ROWS[1]['answer'] && $val('FEE_REGULATORY', 'answer') === $FEE, 'TOTAL untouched; FEE_REGULATORY added as seeded');
$r = KnowledgeSeeder::apply($fw, $pick(['TOTAL_TO_GET_CONNECTED']), true);
is_($r['corrected'] === ['TOTAL_TO_GET_CONNECTED'] && $val('TOTAL_TO_GET_CONNECTED', 'answer') === (string)$by['TOTAL_TO_GET_CONNECTED']['answer'],
    'the switch-on (step 8): TOTAL alone corrected, to the seed\'s text');
$fw->exec("DELETE FROM knowledge_items");
KnowledgeSeeder::apply($fw, $OLD_ROWS);
$fw->exec("UPDATE knowledge_items SET title='our own words (test)', updated_by='admin' WHERE item_key='TBC_REGULATORY'");
$r = KnowledgeSeeder::apply($fw, $pick(['TBC_REGULATORY', 'RULE_NEVER_CALCULATE_TAX', 'FEE_REGULATORY']), true);
is_($r['protected'] === ['TBC_REGULATORY'] && $val('TBC_REGULATORY', 'title') === 'our own words (test)', 'a TBC_REGULATORY edited by hand: reported, kept as it is');

printf("\n%d passed, %d failed\n", $pass, $fail);
exit($fail === 0 ? 0 : 1);
