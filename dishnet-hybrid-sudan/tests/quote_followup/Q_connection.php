<?php
declare(strict_types=1);
/**
 * Section Q of tests/test_quote_followup.php — 5.18.107's Part Q builder: the two-option connection quotation built in
 * code from the uCRM catalogue (root docs/76 §D.2, §D.3, §D.7, O16; the builder cases of §L "Q"): its raw-row input,
 * the installation by product id (direct mode, else the 5.18.102 link; never by name), exactly one row per item, the
 * refusals, the block's wording and figures, the settings, the switch and catalogue.json's pairing. TEST ONLY.
 *
 * Every product, plan and price here is fictitious (UGX); none is a DishNet price. The plan prices are chosen so that no total
 * with the first month is also a sum or a month multiple the guard already permits (QR08's control depends on it).
 */

const QC_INSTALL = 70;

/** The raw getProducts data a turn keeps (ids included), as salesCatalogue() returns it; $mut changes it per case. */
function qc_rows(array $mut = []): array
{
    $rows = [
        'products' => [
            ['id' => 101, 'name' => 'Residential (up to 350 Mbps)', 'price' => 289000.0, 'period_months' => 1],
            ['id' => 102, 'name' => 'Starlink Residential Lite ( up to 100 Mbps)', 'price' => 199000.0, 'period_months' => 1],
            ['id' => 103, 'name' => 'Business 50 GB', 'price' => 400000.0, 'period_months' => 1],
        ],
        'hardware' => [
            ['id' => 201, 'name' => 'Starlink Standard Kit', 'price' => 2000000.0],
            ['id' => 202, 'name' => 'Starlink Mini Kit', 'price' => 1200000.0],
            ['id' => QC_INSTALL, 'name' => 'Professional Installation', 'price' => 250000.0],
            ['id' => 210, 'name' => 'Test Ethernet Adapter', 'price' => 90000.0],
        ],
        'accessories' => [
            ['id' => 301, 'name' => 'Pivot Mount | Standard 4 and 4 X, Enterprise', 'price' => 150000.0],
            ['id' => 302, 'name' => 'Pivot Mount | Mini', 'price' => 80000.0],
            ['id' => 303, 'name' => 'Wall Mount | Mini', 'price' => 60000.0],
        ],
        'stock' => '',
    ];
    foreach ($mut as $list => $f) $rows[$list] = $f($rows[$list]);
    return $rows;
}

/** One uCRM-catalogue record in force (UcrmCatalogue's stored shape), by a fictitious admin. */
function qc_rec(int $id, string $kind, array $fields): array
{
    return ['id' => $id, 'kind' => $kind] + $fields + ['by_id' => 1, 'by_name' => 'Test Admin', 'at' => '2026-11-01 10:00:00',
        'at_ts' => 1793527200 + $id, 'ended_at' => null, 'ended_at_ts' => null, 'ended_by_id' => null];
}

/** The store's installation source: 'direct' (the switch on and the install record), 'direct-none' (on, no record),
 *  'link' (the switch off, a 5.18.102 install link for organization $org), 'none' (nothing at all). */
function qc_install(array $b, string $how, int $pid = QC_INSTALL, int $org = 1): void
{
    $s = $b['store'];
    $s->save('ucrm_catalogue.json', []);
    $s->save('ucrm_quote_links.json', []);
    if ($how === 'direct') $s->save('ucrm_catalogue.json', [qc_rec(1, 'mode', ['on' => true]), qc_rec(2, 'install', ['product_id' => $pid, 'product_name' => 'Professional Installation'])]);
    if ($how === 'direct-none') $s->save('ucrm_catalogue.json', [qc_rec(1, 'mode', ['on' => true])]);
    if ($how === 'link') {
        $s->save('ucrm_catalogue.json', [qc_rec(1, 'mode', ['on' => false])]);
        $s->save('ucrm_quote_links.json', [['id' => 1, 'item' => 'install', 'row_id' => 0, 'product_id' => $pid, 'organization_id' => $org,
                                            'row_stamp' => '', 'at' => '2026-11-01 10:00:00', 'at_ts' => 1793527200, 'ended_at' => null, 'ended_at_ts' => null]]);
    }
}

/** A Uganda book with Part Q's settings (on, the hardware module on), the installation set as $how. */
function qc_book(QfCtx $ctx, string $tag, string $how = 'direct', array $extra = []): array
{
    $b = $ctx->book($extra + ['connection_quote_enabled' => '1', 'ai_hardware_expert' => '1', 'currency_code' => 'UGX'] + QF_UG, $tag);
    qc_install($b, $how);
    return $b;
}

/** ConnectionQuote::build() on book $b's store and settings. */
function qc_build(QfCtx $ctx, array $b, ?array $rows = null, array $cfg = []): array
{
    return ConnectionQuote::build($rows ?? qc_rows(), $cfg + $b['cfg'], $b['store'], $b['data'], $ctx->tree());
}

/** The block for the default rows, as §D.3 lays it out (the Uganda wording, digits grouped as webhook.php prints them). */
function qc_block(string $transport = "Transport is charged extra.\n"): string
{
    return "*Option 1: Starlink Standard Kit with Residential (up to 350 Mbps)*\n"
         . "- Starlink Standard Kit — UGX 2,000,000\n"
         . "- Professional Installation — UGX 250,000\n"
         . "- Pivot Mount | Standard 4 and 4 X, Enterprise — UGX 150,000\n"
         . "*TOTAL TO GET CONNECTED WITH INSTALLATION: UGX 2,400,000*\n"
         . "First month: UGX 289,000, then the same price per month\n"
         . "*TOTAL WITH THE FIRST MONTH: UGX 2,689,000*\n\n"
         . "*Option 2: Starlink Mini Kit with Starlink Residential Lite ( up to 100 Mbps)*\n"
         . "- Starlink Mini Kit — UGX 1,200,000\n"
         . "- Professional Installation — UGX 250,000\n"
         . "- Pivot Mount | Mini — UGX 80,000\n"
         . "*TOTAL TO GET CONNECTED WITH INSTALLATION: UGX 1,530,000*\n"
         . "First month: UGX 199,000, then the same price per month\n"
         . "*TOTAL WITH THE FIRST MONTH: UGX 1,729,000*\n\n"
         . $transport
         . "Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price.\n"   // 5.18.109 (root docs/80 §FW.3.2): FW's built-in tax line
         . "Which option suits you better?";
}

$QF_SECTIONS['Q'] = ['title' => 'Part Q: the connection quotation builder — rows, installation by id, exactly one row, refusals, the block, the settings (5.18.107, root docs/76 §D.2-§D.3, §D.7, O16)', 'run' => function (QfCtx $ctx) {
    $tree = $ctx->tree();
    foreach (['StoreInterface', 'SqliteStore', 'ShopCatalogue', 'ConnectionQuote', 'KitTaxNote', 'PlanFenceGuard', 'StaffJobsGate'] as $l) require_once $tree . '/lib/' . $l . '.php';

    $ctx->run('Q01 both options from the raw rows, Standard first, every figure from the rows: the block exactly as §D.3, and the guard\'s figures', function () use ($ctx) {
        $b = qc_book($ctx, 'q01');
        $r = qc_build($ctx, $b);
        $ctx->eq([$r['ok'], $r['reason']], [true, ''], 'Q01 built');
        $ctx->eq($r['text'], qc_block(), 'Q01 the block, exactly');
        $ctx->eq($r['figures'], ['2400000', '2689000', '1530000', '1729000'], 'Q01 the one-time sums and the totals with the first month, nothing else');
        $ctx->eq(array_map(function ($o) { return [$o['option'], $o['kit']['id'], $o['install']['id'], $o['mount']['id'], $o['plan']['id']]; }, $r['options']),
                 [['standard', 201, QC_INSTALL, 301, 101], ['mini', 202, QC_INSTALL, 302, 102]], 'Q01 each item is its own row, by id');
    });

    $ctx->run('Q02 direct mode: the installation is the uCRM catalogue\'s install record, by id — a row named "Professional Installation" with another id is not it', function () use ($ctx) {
        $b = qc_book($ctx, 'q02');
        qc_install($b, 'direct', 211);
        $rows = qc_rows(['hardware' => function (array $h) { $h[] = ['id' => 211, 'name' => 'Test Site Installation', 'price' => 330000.0]; return $h; }]);
        $r = qc_build($ctx, $b, $rows);
        $ctx->eq([$r['ok'], $r['options'][0]['install']['id'] ?? null, $r['options'][0]['install']['name'] ?? null], [true, 211, 'Test Site Installation'], 'Q02 the record\'s product');
        $ctx->eq($r['figures'], ['2480000', '2769000', '1610000', '1809000'], 'Q02 and its price in every total');
    });

    $ctx->run('Q03 direct mode with no install record in force: a refusal — there is no name fallback', function () use ($ctx) {
        $b = qc_book($ctx, 'q03', 'direct-none');
        $r = qc_build($ctx, $b);
        $ctx->eq([$r['ok'], $r['text'], $r['figures']], [false, '', []], 'Q03 refused, nothing built');
        $ctx->t(strpos($r['reason'], 'installation') !== false, 'Q03 the reason names the installation');
    });

    $ctx->run('Q04 outside direct mode: the 5.18.102 install link, judged ok for the quoting organization; a link for another organization, or none, is a refusal', function () use ($ctx) {
        $b = qc_book($ctx, 'q04', 'link');
        $r = qc_build($ctx, $b);
        $ctx->eq([$r['ok'], $r['options'][1]['install']['id'] ?? null], [true, QC_INSTALL], 'Q04 the link\'s product');
        qc_install($b, 'link', QC_INSTALL, 2);
        $ctx->eq(qc_build($ctx, $b)['ok'], false, 'Q04 a link made for organization 2 is refused (the quoting organization is 1)');
        qc_install($b, 'none');
        $ctx->eq(qc_build($ctx, $b)['ok'], false, 'Q04 no link, no switch record: refused');
    });

    $ctx->run('Q05 a second one-time row in the hardware list is not picked; another plan and another mount are not either', function () use ($ctx) {
        $b = qc_book($ctx, 'q05');
        $r = qc_build($ctx, $b);
        $ids = [];
        foreach ($r['options'] as $o) foreach (['kit', 'install', 'mount', 'plan'] as $k) $ids[] = $o[$k]['id'];
        $ctx->eq(array_values(array_intersect($ids, [210, 103, 303])), [], 'Q05 the adapter, the Business plan and the wall mount are never in it');
        $ctx->t(strpos($r['text'], 'Ethernet') === false && strpos($r['text'], '90,000') === false, 'Q05 and nothing of the adapter is printed');
    });

    $ctx->run('Q06 exactly one row per item: two rows for one kit, a duplicated mount, a duplicated plan or two rows with the installation\'s id each refuse', function () use ($ctx) {
        $b = qc_book($ctx, 'q06');
        $add = function (string $list, array $row) { return [$list => function (array $l) use ($row) { $l[] = $row; return $l; }]; };
        $cases = [
            'kit'     => $add('hardware', ['id' => 205, 'name' => 'Starlink Standard 4 Kit', 'price' => 2100000.0]),
            'mount'   => $add('accessories', ['id' => 305, 'name' => 'Pivot  Mount | mini', 'price' => 85000.0]),
            'plan'    => $add('products', ['id' => 105, 'name' => 'Residential (up to 350 Mbps)', 'price' => 310000.0]),
            'install' => $add('hardware', ['id' => QC_INSTALL, 'name' => 'Professional Installation (copy)', 'price' => 260000.0]),
        ];
        $got = [];
        foreach ($cases as $k => $m) { $r = qc_build($ctx, $b, qc_rows($m)); $got[$k] = [$r['ok'], (bool)preg_match('/matches 2 rows/', $r['reason'])]; }
        $ctx->eq($got, ['kit' => [false, true], 'mount' => [false, true], 'plan' => [false, true], 'install' => [false, true]], 'Q06 each refused, the reason says two rows');
        $ctx->eq(qc_build($ctx, $b)['ok'], true, 'Q06 control: the rows without the duplicate build');
    });

    $ctx->run('Q07 any missing or unpriced item, the mount included, is a refusal — a total without the mount is never printed', function () use ($ctx) {
        $b = qc_book($ctx, 'q07');
        $set = function (string $list, int $id, $price) { return [$list => function (array $l) use ($id, $price) {
            foreach ($l as &$r) if ($r['id'] === $id) $r['price'] = $price; return $l; }]; };
        $drop = function (string $list, int $id) { return [$list => function (array $l) use ($id) {
            return array_values(array_filter($l, function ($r) use ($id) { return $r['id'] !== $id; })); }]; };
        // 5.18.107 (root docs/76 §D.2; review R3): a plan row's period_months set (null leaves the key out)
        $setp = function (string $list, int $id, $months) { return [$list => function (array $l) use ($id, $months) {
            foreach ($l as &$r) if ($r['id'] === $id) { unset($r['period_months']); if ($months !== null) $r['period_months'] = $months; } return $l; }]; };
        $cases = ['mount unpriced' => $set('accessories', 302, null), 'mount missing' => $drop('accessories', 302),
                  'plan unpriced' => $set('products', 101, null), 'kit at 0' => $set('hardware', 202, 0.0),
                  'installation not whole' => $set('hardware', QC_INSTALL, 250000.5), 'kit missing' => $drop('hardware', 201),
                  'installation missing' => $drop('hardware', QC_INSTALL), 'mounts not passed' => ['accessories' => function () { return []; }],
                  // 5.18.107 (root docs/76 §D.2; review R3): a plan whose price is not for one month is a refusal too
                  'plan per 3 months' => $setp('products', 101, 3), 'plan with no period' => $setp('products', 102, null),
                  'plan period as text' => $setp('products', 101, 'monthly')];
        $got = [];
        foreach ($cases as $k => $m) { $r = qc_build($ctx, $b, qc_rows($m)); $got[$k] = [$r['ok'], $r['text'], $r['figures']]; }
        $ctx->eq($got, array_fill_keys(array_keys($cases), [false, '', []]), 'Q07 every one refused, nothing printed and no figure');
        // 5.18.107 (root docs/76 §D.2; review R3): the period refusal names the plan and no price; control: a 1-month plan builds
        $r3 = qc_build($ctx, $b, qc_rows($setp('products', 101, 3)));
        $ctx->eq([$r3['reason'], strpos($r3['reason'], '289') === false, qc_build($ctx, $b)['ok'],
                  qc_build($ctx, $b, qc_rows($setp('products', 101, '1')))['ok'], qc_build($ctx, $b, qc_rows($setp('products', 101, 1.0)))['ok']],
                 ['no monthly price for Residential (up to 350 Mbps)', true, true, true, true],
                 'Q07 the period refusal names the plan only; the 1-month rows build, the period also given as "1" or 1.0');
    });

    $ctx->run('Q08 catalogue.json pairs each kit with its mount and plan; load() keeps the three fields on the two kits only, every other item as it was', function () use ($ctx) {
        $cat = ShopCatalogue::load($ctx->tree());
        $kits = array_values(array_filter($cat['items'], function ($i) { return isset($i['option']); }));
        $ctx->eq(array_map(function ($k) { return [$k['slug'], $k['option'], $k['mount'], $k['plan']]; }, $kits),
                 [['mini-kit', 'mini', 'Pivot Mount | Mini', 'Starlink Residential Lite ( up to 100 Mbps)'],
                  ['standard-kit', 'standard', 'Pivot Mount | Standard 4 and 4 X, Enterprise', 'Residential (up to 350 Mbps)']], 'Q08 the two pairings');
        $keys = ['slug', 'kind', 'name', 'match', 'category', 'fits', 'specs', 'image'];
        // 5.18.108 (root docs/77 §QF.4.6): re-pointed — the accessories are counted by their kind, because the catalogue now
        // also holds two fees (kind fee), which carry no option either; the fees' own keys are pinned below
        $other = array_values(array_filter($cat['items'], function ($i) { return !isset($i['option']) && $i['kind'] === 'accessory'; }));
        $ctx->eq([count($other), array_values(array_unique(array_map(function ($i) use ($keys) { return array_keys($i) === $keys ? 'same' : 'changed'; }, $other)))],
                 [20, ['same']], 'Q08 the twenty accessories keep exactly their eight keys');
        $raw = json_decode((string)file_get_contents($ctx->tree() . '/assets/shop/catalogue.json'), true);
        // 5.18.109 (root docs/80 §FW.3.3): one fee; Support Charges is kind withheld (FW-D2), with no period
        $fees = array_values(array_filter((array)$raw['items'], function ($i) { return ($i['kind'] ?? '') === 'fee'; }));
        $ctx->eq(array_map(function ($f) { return [array_values(array_diff(array_keys($f), ['_note'])), $f['slug'], $f['match'], $f['period']]; }, $fees),
                 [[['slug', 'kind', 'name', 'match', 'period'], 'regulatory-fee', ['Regulatory Fee'], 'once']],
                 'Q08 the one fee carries exactly its own keys (slug, kind, name, match, period), one exact name');
        $wh = array_values(array_filter((array)$raw['items'], function ($i) { return ($i['kind'] ?? '') === 'withheld'; }));
        $ctx->eq(array_map(function ($w) { return [array_values(array_diff(array_keys($w), ['_note'])), $w['slug'], $w['match']]; }, $wh),
                 [[['slug', 'kind', 'name', 'match'], 'support-charges', ['Support Charges']]],
                 'Q08 the one withheld item carries exactly its own keys (slug, kind, name, match), one exact name, no period');
        $ctx->eq(array_map(function ($k) { return $k['fees']; }, $kits), [['regulatory-fee'], ['regulatory-fee']],
                 'Q08 both kits name the Regulatory Fee alone (FW-D2)');
        $acc = ShopCatalogue::accessoryNameKeys($ctx->tree());
        $ctx->t(isset($acc[ShopCatalogue::nameKey('Pivot Mount | Mini')]) && isset($acc[ShopCatalogue::nameKey('Pivot Mount | Standard 4 and 4 X, Enterprise')]),
                'Q08 both mounts are accessories, so getProducts() puts them in the accessory rows the builder reads');
    });

    $ctx->run('Q09 the settings: transport (blank is the default, "omit" leaves it out, any other text replaces it), the tax line and the closing; the kit note adds no second tax line', function () use ($ctx) {
        $b = qc_book($ctx, 'q09');
        $ctx->eq(qc_build($ctx, $b, null, ['connection_quote_transport' => ''])['text'], qc_block(), 'Q09 blank transport: the default');
        $ctx->eq(qc_build($ctx, $b, null, ['connection_quote_transport' => 'omit'])['text'], qc_block(''), 'Q09 omit: no transport line');
        $own = qc_build($ctx, $b, null, ['connection_quote_transport' => 'Delivery is extra (test).', 'connection_quote_tax_line' => 'Taxes included (test, UCC).',
                                         'connection_quote_closing' => 'Standard or Mini (test)?'])['text'];
        $ctx->t(substr($own, -strlen("Delivery is extra (test).\nTaxes included (test, UCC).\nStandard or Mini (test)?")) === "Delivery is extra (test).\nTaxes included (test, UCC).\nStandard or Mini (test)?",
                'Q09 the three texts, in order, at the end');
        // 5.18.109 (root docs/80 §FW.3.2): the default tax line is FW's sentence: no tax office, the fee on top; the kit note is held back by
        // the note itself (one sentence), and by the block's own tax line when the two settings differ
        $ctx->t(preg_match('/\b(?:URA|UCC)\b/', ConnectionQuote::DEFAULT_TAX_LINE) === 0 && strpos(ConnectionQuote::DEFAULT_TAX_LINE, 'paid on top of the kit price') !== false
                && strpos(qc_block(), 'Nothing is added on top') === false, 'Q09 the default tax line names no tax office, says the fee is paid on top, and never "Nothing is added on top"');
        $kit = KitTaxNote::apply(qc_block(), ['ai_hardware_expert' => '1'], [2000000.0, 1200000.0]);
        $ctx->eq([$kit['appended'], $kit['reason']], [false, 'the note is already present'], 'Q09 KitTaxNote leaves the block alone: its tax line is the note');
        $own = qc_build($ctx, $b, null, ['connection_quote_tax_line' => 'Taxes included (test).'])['text'];
        $kit = KitTaxNote::apply($own, ['ai_hardware_expert' => '1', 'connection_quote_tax_line' => 'Taxes included (test).'], [2000000.0, 1200000.0]);
        $ctx->eq([$kit['appended'], $kit['reason']], [false, 'the quotation block\'s tax line is already present'], 'Q09 …and with a tax line of its own: the block\'s tax line holds the note back');
        $ctx->eq(PlanFenceGuard::apply(qc_block(), [])['appended'], false, 'Q09 and so does the plan fence');
    });

    $ctx->run('Q10 the switch: Uganda and connection_quote_enabled; offerable() also needs the hardware module and a number that sells', function () use ($ctx) {
        $ug = ['tenant_profile' => 'uganda', 'connection_quote_enabled' => '1', 'ai_hardware_expert' => '1'];
        $ctx->eq([ConnectionQuote::on($ug, null), ConnectionQuote::on(['connection_quote_enabled' => '0'] + $ug, null),
                  ConnectionQuote::on(['tenant_profile' => 'south-sudan'] + $ug, null), ConnectionQuote::on(['connection_quote_enabled' => 'yes'] + $ug, null)],
                 [true, false, false, true], 'Q10 on(): Uganda and the switch');
        $ctx->eq([ConnectionQuote::offerable($ug, null, 'sales'), ConnectionQuote::offerable(['ai_hardware_expert' => '0'] + $ug, null, 'sales'),
                  ConnectionQuote::offerable($ug, null, 'support'), ConnectionQuote::offerable(['ai_sales_on_all_numbers' => '1'] + $ug, null, 'support'),
                  ConnectionQuote::offerable(['ai_sales_on_all_numbers' => '1'] + $ug, null, 'account')],
                 [true, false, false, true, true], 'Q10 offerable(): the hardware module, and the selling predicate');
    });
}];
