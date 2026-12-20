<?php
declare(strict_types=1);
/**
 * Section QB of tests/test_quote_followup.php — 5.18.108's Part QF builder and catalogue (root docs/77 §QF.3, §QF.4, §QF.12;
 * the cases QF01–QF17 and QF78 of §QF.10.1): the fee kind in catalogue.json and ShopCatalogue, FeeProducts::split's
 * statuses and its place after the cache, Uganda's archived plans, BrainContext's three fee leaves, and the full layout —
 * its lines, sums, tail, fee refusals, switches and website variant. TEST ONLY.
 *
 * The prices of QF01 are the line prices of the 10 Dec staff quotation (no customer data: prices only); every other
 * product, plan, price, id and merchant id here is fictitious.
 *
 * 5.18.109 (root docs/80 §FW.3.3, FW-D2): Support Charges is withheld. qb_data() keeps its row, so every case also proves the
 * withhold through split(); the blocks carry the Regulatory Fee alone. A monthly fee is still built and summed: QF01m and QF02m
 * run the full layout on a test-only catalogue (qb_fixture_root) whose kits carry a fictitious Test Monthly Fee.
 */

const QB_REG = 401;
const QB_SUP = 402;

/** A fee product row as getProducts maps it (DishNetTools::mapHardwareItem keeps _raw). */
function qb_fee(int $id, string $name, $price, array $raw = []): array
{
    return ['id' => $id, 'name' => $name, 'price' => $price, 'unit' => $raw['unit'] ?? null,
            '_raw' => $raw + ['id' => $id, 'name' => $name, 'price' => $price, 'taxable' => false, 'taxId' => null, 'invoiceLabel' => null]];
}

/** getProducts' data at the 10 Dec staff quotation's prices (Mini at fictitious ones), the two fee rows among the hardware
 *  (5.18.109 (root docs/80 §FW.3.3): Support Charges, $h[5], is withheld by the split; the Regulatory Fee, $h[4], is the fee). */
function qb_data(array $mut = []): array
{
    $d = [
        'products' => [
            ['id' => 101, 'name' => 'Residential (up to 350 Mbps)', 'price' => 285185.0, 'period_months' => 1, '_raw' => ['id' => 101, 'isActive' => true]],
            ['id' => 102, 'name' => 'Starlink Residential Lite ( up to 100 Mbps)', 'price' => 203704.0, 'period_months' => 1, '_raw' => ['id' => 102]],
            ['id' => 103, 'name' => 'Business 50 GB', 'price' => 400000.0, 'period_months' => 1, '_raw' => ['id' => 103]],
        ],
        'count' => 3,
        'hardware' => [
            ['id' => 201, 'name' => 'Starlink Standard Kit', 'price' => 1744000.0],
            ['id' => 202, 'name' => 'Starlink Mini Kit', 'price' => 1300000.0],
            ['id' => QC_INSTALL, 'name' => 'Professional Installation', 'price' => 200000.0],
            ['id' => 210, 'name' => 'Test Ethernet Adapter', 'price' => 90000.0],
            qb_fee(QB_REG, 'Regulatory Fee', 437036.0, ['unit' => 'Time']),
            qb_fee(QB_SUP, 'Support Charges', 50000.0, ['unit' => 'Monthly']),
        ],
        'hardware_count' => 6,
        'accessories' => [
            ['id' => 301, 'name' => 'Pivot Mount | Standard 4 and 4 X, Enterprise', 'price' => 377000.0],
            ['id' => 302, 'name' => 'Pivot Mount | Mini', 'price' => 90000.0],
        ],
        'stock' => '',
    ];
    foreach ($mut as $list => $f) $d[$list] = $f($d[$list]);
    return $d;
}

/** A Uganda book with Part Q on and both of Part QF's switches as given (default: both on). */
function qb_book(QfCtx $ctx, string $tag, array $extra = []): array
{
    return qc_book($ctx, $tag, 'direct', $extra + ['quote_fees_enabled' => '1', 'connection_quote_full_enabled' => '1']);
}

/** The split on book $b's settings, then the builder on those rows (as the worker: salesCatalogue of the split data).
 *  5.18.109 (root docs/80 §FW.3.3): $root, when given, is the plugin root both read (qb_fixture_root's test catalogue). */
function qb_build(QfCtx $ctx, array $b, ?array $data = null, array $cfg = [], string $surface = 'whatsapp', string $root = ''): array
{
    $c = $cfg + $b['cfg'];
    $root = $root !== '' ? $root : $ctx->tree();
    $rows = FeeProducts::split($data ?? qb_data(), $c, $b['data'], $root);
    return ConnectionQuote::build($rows, $c, $b['store'], $b['data'], $root, $surface);
}

/** 5.18.109 (root docs/80 §FW.3.3): TEST ONLY — a plugin root holding only assets/shop/catalogue.json: the shipped catalogue plus a
 *  fictitious monthly fee, Test Monthly Fee, on both kits after the Regulatory Fee. Nothing ships it; it keeps the monthly sums
 *  covered (MQF1, MQF3) now that no shipped kit carries a monthly fee. */
const QB_TMF = 404;
function qb_fixture_root(QfCtx $ctx): string
{
    $d = $ctx->dir('qb-fixture-root');
    @mkdir($d . '/assets/shop', 0777, true);
    $cat = json_decode((string)file_get_contents($ctx->tree() . '/assets/shop/catalogue.json'), true);
    foreach ($cat['items'] as &$it) if (isset($it['option'])) $it['fees'][] = 'test-monthly-fee';
    unset($it);
    $cat['items'][] = ['slug' => 'test-monthly-fee', 'kind' => 'fee', 'name' => 'Test Monthly Fee', 'match' => ['Test Monthly Fee'], 'period' => 'month'];
    file_put_contents($d . '/assets/shop/catalogue.json', json_encode($cat));
    return $d;
}

/** qb_data() with the fictitious monthly fee's row, at UGX 12,345 (the test-only catalogue's fee). */
function qb_data_tmf(array $mut = []): array
{
    $d = qb_data($mut);
    $d['hardware'][] = qb_fee(QB_TMF, 'Test Monthly Fee', 12345.0, ['unit' => 'Monthly']);
    $d['hardware_count'] = count($d['hardware']);
    return $d;
}

/** §QF.3.4's Standard option, exactly. */
function qb_standard(): string
{
    return "*Option 1: Starlink Standard Kit with Residential (up to 350 Mbps)*\n"
         . "📦 Starlink Standard Kit — UGX 1,744,000\n"
         . "📦 Residential (up to 350 Mbps) — UGX 285,185 per month\n"
         . "📦 Professional Installation — UGX 200,000\n"
         . "📦 Regulatory Fee — UGX 437,036\n"
         . "📦 Pivot Mount | Standard 4 and 4 X, Enterprise — UGX 377,000\n"
         // 5.18.109 (root docs/80 §FW.3.3): Support Charges withheld (FW-D2)
         . "💰 One-time: UGX 2,758,036\n"
         . "💰 First month: UGX 285,185 (then UGX 285,185 per month)\n"
         . "🏷️ *Total: UGX 3,043,221*";   // 5.18.109 (root docs/80 §FW.3.3): no Support Charges line (FW-D2)
}

/** The Mini option at qb_data()'s prices: 1,300,000 + 200,000 + 437,036 + 90,000; 203,704 (5.18.109 (root docs/80 §FW.3.3): no monthly fee). */
function qb_mini(): string
{
    return "*Option 2: Starlink Mini Kit with Starlink Residential Lite ( up to 100 Mbps)*\n"
         . "📦 Starlink Mini Kit — UGX 1,300,000\n"
         . "📦 Starlink Residential Lite ( up to 100 Mbps) — UGX 203,704 per month\n"
         . "📦 Professional Installation — UGX 200,000\n"
         . "📦 Regulatory Fee — UGX 437,036\n"
         . "📦 Pivot Mount | Mini — UGX 90,000\n"
         . "💰 One-time: UGX 2,027,036\n"
         . "💰 First month: UGX 203,704 (then UGX 203,704 per month)\n"
         . "🏷️ *Total: UGX 2,230,740*";
}

/** The whole WhatsApp block, the merchant id unset. */
function qb_block(): string
{
    return qb_standard() . "\n\n" . qb_mini() . "\n\n"
         . "Transport is charged extra.\n"
         . "✅ All prices are inclusive of all taxes.\n\n"   // 5.18.109 (root docs/80 §FW.3.1): QuoteTaxLine::TEXT
         . "How to pay, once your quotation is confirmed:\n"
         . "💳 Cash / Transfer / Card\n"
         . "✅ Reply *YES 1* for Option 1 or *YES 2* for Option 2 to proceed.";
}

$QF_SECTIONS['QB'] = ['title' => 'Part QF: the fees in the catalogue, the split, and the full layout (5.18.108, root docs/77 §QF.3, §QF.4, §QF.12)', 'run' => function (QfCtx $ctx) {
    $tree = $ctx->tree();
    foreach (['StoreInterface', 'SqliteStore', 'ShopCatalogue', 'FeeProducts', 'ConnectionQuote', 'KitTaxNote', 'PlanFenceGuard', 'StaffJobsGate',
              'QuoteTaxLine', 'PaymentOptions', 'BrainContext', 'ShopBotPayload', 'EmailReplyPolicy', 'NetworkEquipment'] as $l) require_once $tree . '/lib/' . $l . '.php';

    $ctx->run('QF00 control: the book is Uganda, both switches read on, and Part Q builds', function () use ($ctx) {
        $b = qb_book($ctx, 'qf00');
        $ctx->eq([FeeProducts::on($b['cfg'], $b['data']), FeeProducts::fullOn($b['cfg'], $b['data']), ConnectionQuote::on($b['cfg'], $b['data'])],
                 [true, true, true], 'QF00 fees on, full on, Part Q on');
        $ctx->eq(qb_build($ctx, $b)['ok'] ?? null, true, 'QF00 the full layout builds');
    });

    $ctx->run('QF01 the 10 Dec staff quotation\'s prices give exactly §QF.3.4\'s Standard option, and the guard\'s three figures', function () use ($ctx) {
        $r = qb_build($ctx, qb_book($ctx, 'qf01'));
        $ctx->eq([$r['ok'], $r['reason']], [true, ''], 'QF01 built');
        $ctx->eq(explode("\n\n", $r['text'])[0], qb_standard(), 'QF01 the Standard option, exactly');
        $ctx->eq($r['text'], qb_block(), 'QF01 the whole block, exactly');
        // 5.18.109 (root docs/80 §FW.3.3): Support Charges withheld: the First month is the plan alone
        $ctx->eq(array_slice($r['figures'], 0, 3), ['2758036', '285185', '3043221'], 'QF01 One-time 2758036, Monthly 285185, Total 3043221');
        $ctx->eq($r['figures'], ['2758036', '285185', '3043221', '2027036', '203704', '2230740'], 'QF01 the figures, nothing else');
        $ctx->eq(array_map(function ($o) { return [$o['layout'], array_column($o['fees_once'], 'id'), array_column($o['fees_month'], 'id')]; }, $r['options']),
                 [['full', [QB_REG], []], ['full', [QB_REG], []]], 'QF01 both options carry the Regulatory Fee row, by id, and no monthly fee');
        $ctx->eq(strpos($r['text'], 'Support Charges'), false, 'QF01 no Support Charges anywhere in the block');
    });

    // 5.18.109 (root docs/80 §FW.3.3): the monthly-fee sums, on the test-only catalogue (a fictitious Test Monthly Fee, UGX 12,345)
    $ctx->run('QF01m a monthly fee on the test-only catalogue: its line says per month, it counts in the First month, never in One-time', function () use ($ctx) {
        $root = qb_fixture_root($ctx);
        $r = qb_build($ctx, qb_book($ctx, 'qf01m'), qb_data_tmf(), [], 'whatsapp', $root);
        $ctx->eq([$r['ok'], $r['reason']], [true, ''], 'QF01m built');
        $std = explode("\n", explode("\n\n", $r['text'])[0]);
        $ctx->eq(array_slice($std, 5, 5), ['📦 Pivot Mount | Standard 4 and 4 X, Enterprise — UGX 377,000', '📦 Test Monthly Fee — UGX 12,345 per month',
                 '💰 One-time: UGX 2,758,036', '💰 First month: UGX 297,530 (then UGX 297,530 per month)', '🏷️ *Total: UGX 3,055,566*'], 'QF01m the Standard option\'s tail');
        $ctx->eq($r['figures'], ['2758036', '297530', '3055566', '2027036', '216049', '2243085'], 'QF01m the figures');
        $ctx->eq(array_map(function ($o) { return [array_column($o['fees_once'], 'id'), array_column($o['fees_month'], 'id')]; }, $r['options']),
                 [[[QB_REG], [QB_TMF]], [[QB_REG], [QB_TMF]]], 'QF01m both options carry both fee rows, by id');
        $ctx->eq(strpos($r['text'], 'Support Charges'), false, 'QF01m control: Support Charges still withheld');
    });

    $ctx->run('QF02m the Mini option on the test-only catalogue: One-time = K + M + 637036, Monthly = Lite + 12345, Total = K + M + 649381 + Lite', function () use ($ctx) {
        $b = qb_book($ctx, 'qf02m');
        $root = qb_fixture_root($ctx);
        foreach ([[1307000.0, 377000.0, 203704.0], [2549000.0, 301000.0, 199000.0]] as [$k, $mt, $lite]) {
            $d = qb_data_tmf(['hardware' => function ($h) use ($k) { $h[1]['price'] = $k; return $h; },
                              'accessories' => function ($a) use ($mt) { $a[1]['price'] = $mt; return $a; },
                              'products' => function ($p) use ($lite) { $p[1]['price'] = $lite; return $p; }]);
            $o = qb_build($ctx, $b, $d, [], 'whatsapp', $root)['options'][1] ?? [];
            $ctx->eq([$o['one_time'] ?? null, $o['monthly'] ?? null, $o['total'] ?? null], [$k + $mt + 637036, $lite + 12345, $k + $mt + 649381 + $lite],
                     'QF02m K ' . $k . ', M ' . $mt . ', Lite ' . $lite);
        }
    });

    // 5.18.109 (root docs/80 §FW.3.3): no monthly fee on the shipped kits: Monthly = Lite
    $ctx->run('QF02 the Mini option with symbolic prices: One-time = K + M + 637036, Monthly = Lite, Total = K + M + 637036 + Lite', function () use ($ctx) {
        $b = qb_book($ctx, 'qf02');
        foreach ([[1307000.0, 377000.0, 203704.0], [2549000.0, 301000.0, 199000.0]] as [$k, $mt, $lite]) {
            $d = qb_data(['hardware' => function ($h) use ($k) { $h[1]['price'] = $k; return $h; },
                          'accessories' => function ($a) use ($mt) { $a[1]['price'] = $mt; return $a; },
                          'products' => function ($p) use ($lite) { $p[1]['price'] = $lite; return $p; }]);
            $o = qb_build($ctx, $b, $d)['options'][1] ?? [];
            $ctx->eq([$o['one_time'] ?? null, $o['monthly'] ?? null, $o['total'] ?? null], [$k + $mt + 637036, $lite, $k + $mt + 637036 + $lite],
                     'QF02 K ' . $k . ', M ' . $mt . ', Lite ' . $lite);
        }
    });

    // 5.18.109 (root docs/80 §FW.3.3): five item lines: Support Charges, the monthly fee line, is withheld
    $ctx->run('QF03 the line order is the staff summary\'s, and "per month" stands on exactly the plan line', function () use ($ctx) {
        $r = qb_build($ctx, qb_book($ctx, 'qf03'));
        $lines = explode("\n", explode("\n\n", $r['text'])[0]);
        $ctx->eq(array_map(function ($l) { return preg_replace('/ — .*$/u', '', $l); }, array_slice($lines, 1, 5)),
                 ['📦 Starlink Standard Kit', '📦 Residential (up to 350 Mbps)', '📦 Professional Installation', '📦 Regulatory Fee',
                  '📦 Pivot Mount | Standard 4 and 4 X, Enterprise'], 'QF03 kit, plan, installation, one-time fee, mount');
        $ctx->eq(strpos($lines[6] ?? '', '💰 One-time: '), 0, 'QF03 then the sums: no sixth item line');
        $pm = array_values(array_filter(array_slice($lines, 1, 5), function ($l) { return substr($l, -strlen(' per month')) === ' per month'; }));
        $ctx->eq(count($pm), 1, 'QF03 one item line says per month');
    });

    $ctx->run('QF04 the payment lead-in, then the payment lines byte for byte as the staff summary prints them, merchant unset and set', function () use ($ctx) {
        $b = qb_book($ctx, 'qf04');
        foreach (['', '00001111'] as $mid) {
            $cfg = $mid === '' ? [] : ['pay_airtel_merchant' => $mid];
            $t = qb_build($ctx, $b, null, $cfg)['text'];
            $want = ConnectionQuote::PAY_LEAD . "\n" . PaymentOptions::quoteLines($cfg + $b['cfg']) . ConnectionQuote::YES_CLOSING;
            $ctx->t(substr($t, -strlen($want)) === $want, 'QF04 merchant ' . ($mid === '' ? 'unset' : 'set') . ': lead-in, payment lines, closing at the end');
        }
        $esc = function (string $t): bool { return !empty(EmailReplyPolicy::scanForEscalation($t)['escalate']); };
        $ctx->eq([preg_match('/\d/', ConnectionQuote::PAY_LEAD), $esc(ConnectionQuote::PAY_LEAD), $esc(ConnectionQuote::YES_CLOSING), $esc(ConnectionQuote::WEB_CLOSING)],
                 [0, false, false, false], 'QF04 the lead-in holds no digit; no fixed text holds an escalation word');
        $ctx->eq($esc('I will report this to UCC'), true, 'QF04 control: the scan does find an escalation word');
    });

    $ctx->run('QF05 the tax line is QuoteTaxLine::TEXT; connection_quote_tax_line and connection_quote_closing are not read', function () use ($ctx) {
        $t = qb_build($ctx, qb_book($ctx, 'qf05'), null, ['connection_quote_tax_line' => 'SENTINEL-TAX', 'connection_quote_closing' => 'SENTINEL-CLOSE'])['text'];
        $ctx->eq([substr_count($t, "\n✅ " . QuoteTaxLine::TEXT . "\n"), strpos($t, 'SENTINEL'), strpos($t, ConnectionQuote::DEFAULT_TAX_LINE)], [1, false, false],
                 'QF05 the staff tax line once, neither sentinel, never 5.18.107\'s default');
    });

    // 5.18.109 (root docs/80 §FW.3.3): every fee case on the Regulatory Fee's row, $h[4]: the withheld $h[5] refuses nothing
    $ctx->run('QF06 each fee case refuses both options, with its code and a reason naming no price', function () use ($ctx) {
        $b = qb_book($ctx, 'qf06');
        $sup = function (callable $f) { return ['hardware' => function ($h) use ($f) { $h[4] = $f($h[4]); return $h; }]; };
        $cases = [
            'missing'   => [qb_data(['hardware' => function ($h) { unset($h[4]); return array_values($h); }]), 'missing', 'the fee Regulatory Fee is not in the catalogue'],
            'duplicate' => [qb_data(['hardware' => function ($h) { $h[] = qb_fee(403, 'Regulatory  fee', 400000.0); return $h; }]), 'duplicate', 'the fee Regulatory Fee matches 2 rows'],
            'unpriced'  => [qb_data($sup(function ($r) { $r['price'] = null; return $r; })), 'unpriced', 'no usable price for Regulatory Fee'],
            'zero'      => [qb_data($sup(function ($r) { $r['price'] = 0.0; return $r; })), 'unpriced', 'no usable price for Regulatory Fee'],
            'not whole' => [qb_data($sup(function ($r) { $r['price'] = 437036.5; return $r; })), 'unpriced', 'no usable price for Regulatory Fee'],
            'taxable'   => [qb_data($sup(function ($r) { $r['_raw']['taxable'] = true; return $r; })), 'unfit', 'the fee Regulatory Fee is not set up as the staff forms require (taxable)'],
            'tax_id'    => [qb_data($sup(function ($r) { $r['_raw']['taxId'] = 3; return $r; })), 'unfit', 'the fee Regulatory Fee is not set up as the staff forms require (tax_id)'],
            'label'     => [qb_data($sup(function ($r) { $r['_raw']['invoiceLabel'] = 'Regulatory charges'; return $r; })), 'unfit', 'the fee Regulatory Fee is not set up as the staff forms require (label)'],
            'same row'  => [qb_data(['hardware' => function ($h) { $h[4]['id'] = 201; $h[4]['_raw']['id'] = 201; return $h; }]), 'same_row', 'the fee Regulatory Fee and Starlink Standard Kit are one row'],
        ];
        foreach ($cases as $what => [$d, $code, $why]) {
            $r = qb_build($ctx, $b, $d);
            $ctx->eq([$r['ok'], $r['fee'] ?? null, $r['reason'], $r['options'], $r['text'], $r['figures']], [false, $code, $why, [], '', []], 'QF06 ' . $what . ': refused');
            $ctx->t(!preg_match('/\d{3}/', $r['reason']), 'QF06 ' . $what . ': no price in the reason');
        }
        $rows = FeeProducts::split(qb_data(), $b['cfg'], $b['data'], $ctx->tree());
        unset($rows['fees']);
        $r = ConnectionQuote::build($rows, $b['cfg'], $b['store'], $b['data'], $ctx->tree());
        $ctx->eq([$r['ok'], $r['fee'] ?? null], [false, 'unread'], 'QF06 no fee entries this turn: refused');
        $rows = FeeProducts::split(qb_data(), $b['cfg'], $b['data'], $ctx->tree());
        $rows['fees'] = array_values(array_filter($rows['fees'], function ($e) { return $e['slug'] !== 'regulatory-fee'; }));
        $r = ConnectionQuote::build($rows, $b['cfg'], $b['store'], $b['data'], $ctx->tree());
        $ctx->eq([$r['ok'], $r['fee'] ?? null, $r['reason']], [false, 'unknown', 'the standard entry names an unknown fee'], 'QF06 a kit names a fee the entries lack: refused');
        $ok = qb_build($ctx, $b, qb_data($sup(function ($r) { $r['_raw']['invoiceLabel'] = ' regulatory  FEE '; return $r; })));
        $ctx->eq($ok['ok'], true, 'QF06 control: an invoice label keyed like the name builds');
    });

    // 5.18.108 (root docs/77 §QF.13.4 R-1): the split takes every fee row out of hardware, so an installation record that
    // names a fee's row reads as missing there — a fee refusal, never the plain one that falls back to the model's list
    $ctx->run('QF06b an installation record naming a fee\'s row is a fee refusal; one in no row at all stays the plain refusal', function () use ($ctx) {
        $b = qb_book($ctx, 'qf06b');
        qc_install($b, 'direct', QB_REG);
        $r = qb_build($ctx, $b);
        $ctx->eq([$r['ok'], $r['fee'] ?? null, $r['reason'], $r['text'], $r['figures']], [false, 'same_row', 'the fee Regulatory Fee and the installation are one row', '', []],
                 'QF06b the Regulatory Fee\'s row named as the installation: same_row');
        qc_install($b, 'direct', 403);   // 5.18.109 (root docs/80 §FW.3.3): the duplicate on the Regulatory Fee
        $r = qb_build($ctx, $b, qb_data(['hardware' => function ($h) { $h[] = qb_fee(403, 'Regulatory  fee', 400000.0); return $h; }]));
        $ctx->eq([$r['ok'], $r['fee'] ?? null, $r['reason']], [false, 'duplicate', 'the fee Regulatory Fee matches 2 rows'],
                 'QF06b one row of a fee the split found twice named as the installation: duplicate');
        qc_install($b, 'direct', 999);
        $r = qb_build($ctx, $b);
        $ctx->eq([$r['ok'], array_key_exists('fee', $r), $r['reason']], [false, false, 'the installation is not in the catalogue'],
                 'QF06b control: an installation in no row at all stays the plain refusal, no fee code');
        qc_install($b, 'direct');
        $ctx->eq(qb_build($ctx, $b)['ok'], true, 'QF06b control: the installation record put back builds');
        $off = qc_book($ctx, 'qf06b-off');
        qc_install($off, 'direct', QB_REG);
        $r = ConnectionQuote::build(FeeProducts::split(qb_data(), $off['cfg'], $off['data'], $ctx->tree()), $off['cfg'], $off['store'], $off['data'], $ctx->tree());
        $ctx->eq([$r['ok'], array_key_exists('fee', $r)], [true, false], 'QF06b control: both switches off, the fee row is still hardware and 5.18.107 builds on it as it did');
    });

    $ctx->run('QF07 a fee whose uCRM unit disagrees with its period changes nothing', function () use ($ctx) {
        $b = qb_book($ctx, 'qf07');
        $d = qb_data(['hardware' => function ($h) { $h[4]['unit'] = 'Monhtly'; $h[4]['_raw']['unit'] = 'Monhtly'; return $h; }]);   // 5.18.109 (root docs/80 §FW.3.3): $h[4] only
        $ctx->eq(qb_build($ctx, $b, $d)['text'], qb_block(), 'QF07 the same block');
    });

    $ctx->run('QF08 both switches off: 5.18.107\'s bytes and figures', function () use ($ctx) {
        $b = qc_book($ctx, 'qf08');
        $r = ConnectionQuote::build(FeeProducts::split(qc_rows(), $b['cfg'], $b['data'], $ctx->tree()), $b['cfg'], $b['store'], $b['data'], $ctx->tree());
        $ctx->eq([$r['ok'], $r['text'], $r['figures'], isset($r['fee'])], [true, qc_block(), ['2400000', '2689000', '1530000', '1729000'], false], 'QF08 5.18.107\'s block');
        $ctx->eq(array_map(function ($o) { return isset($o['layout']); }, $r['options']), [false, false], 'QF08 no layout mark on 5.18.107\'s options');
    });

    $ctx->run('QF09 the pair of switches: full on with fees off, and fees on with full off, are fee refusals', function () use ($ctx) {
        $r = qb_build($ctx, qb_book($ctx, 'qf09a', ['quote_fees_enabled' => '0']));
        $ctx->eq([$r['ok'], $r['fee'] ?? null, $r['reason']], [false, 'fees_off', 'fee products are not enabled'], 'QF09 full on, fees off');
        $r = qb_build($ctx, qb_book($ctx, 'qf09b', ['connection_quote_full_enabled' => '0']));
        $ctx->eq([$r['ok'], $r['fee'] ?? null, $r['reason']], [false, 'full_off', 'fee products are enabled; the full layout is off'], 'QF09 fees on, full off: the 5.18.107 layout refuses');
        $b = qb_book($ctx, 'qf09c', ['tenant_profile' => 'south-sudan']);
        $ctx->eq([FeeProducts::on($b['cfg'], $b['data']), FeeProducts::fullOn($b['cfg'], $b['data'])], [false, false], 'QF09 off Uganda neither switch reads on');
    });

    // 5.18.109 (root docs/80 §FW.3.3): one fee; Support Charges is kind withheld, with no period
    $ctx->run('QF10 the shipped catalogue.json loads with the shipped loader: one fee with its period, Support Charges withheld', function () use ($ctx) {
        $cat = ShopCatalogue::load($ctx->tree());
        $fees = array_values(array_filter($cat['items'], function ($i) { return $i['kind'] === 'fee'; }));
        $ctx->eq(array_map(function ($f) { return [$f['slug'], $f['name'], $f['period']]; }, $fees),
                 [['regulatory-fee', 'Regulatory Fee', 'once']], 'QF10 the one fee');
        $ctx->eq(array_keys(ShopCatalogue::feeItems($ctx->tree())), ['regulatory-fee'], 'QF10 feeItems()');
        $ctx->eq(ShopCatalogue::feeNameKeys($ctx->tree()), ['regulatory fee' => 'once'], 'QF10 feeNameKeys()');
        $wh = array_values(array_filter($cat['items'], function ($i) { return $i['kind'] === 'withheld'; }));
        $ctx->eq([array_column($wh, 'slug'), array_key_exists('period', $wh[0] ?? []), ShopCatalogue::withheldNameKeys($ctx->tree())],
                 [['support-charges'], false, ['support charges' => true]], 'QF10 Support Charges: kind withheld, no period, withheldNameKeys()');
        $ctx->eq(count(array_filter($cat['items'], function ($i) { return $i['kind'] === 'accessory'; })), 20, 'QF10 control: still twenty accessories');
    });

    $ctx->run('QF11 no fee is an accessory, and a fee with no period or another period is dropped by the loader', function () use ($ctx) {
        $acc = ShopCatalogue::accessoryNameKeys($ctx->tree());
        $ctx->eq([isset($acc['regulatory fee']), isset($acc['support charges']), isset($acc['pivot mount | mini'])], [false, false, true], 'QF11 the fees are not accessories; the mount still is');
        $d = $ctx->dir('qf11');
        @mkdir($d . '/assets/shop', 0777, true);
        file_put_contents($d . '/assets/shop/catalogue.json', json_encode(['version' => 1, 'items' => [
            ['slug' => 'f-a', 'kind' => 'fee', 'name' => 'Fee A', 'match' => ['Fee A'], 'period' => 'week'],
            ['slug' => 'f-b', 'kind' => 'fee', 'name' => 'Fee B', 'match' => ['Fee B']],
            ['slug' => 'f-c', 'kind' => 'fee', 'name' => 'Fee C', 'match' => ['Fee C'], 'period' => 'month']]]));
        $ctx->eq(array_keys(ShopCatalogue::feeItems($d)), ['f-c'], 'QF11 only the fee with a period of once or month is kept');
    });

    $ctx->run('QF12 the shop, the shop sync and network equipment ignore a fee', function () use ($ctx) {
        $cat = ShopCatalogue::load($ctx->tree());
        $r = ShopCatalogue::resolve($cat, [['id' => QB_REG, 'name' => 'Regulatory Fee', 'price' => 437036], ['id' => QB_SUP, 'name' => 'Support Charges', 'price' => 50000],
                                           ['id' => 53, 'name' => 'Pivot Mount | Mini', 'price' => 90000]]);
        $ctx->eq([array_column($r['items'], 'name'), in_array('Regulatory Fee', $r['missing'], true), in_array('Support Charges', $r['missing'], true), count($r['missing'])],
                 // 5.18.109 (root docs/80 §FW.3.3): Support Charges withheld (FW-D2)
                 [['Pivot Mount | Mini'], false, false, 21], 'QF12 resolve(): a fee or a withheld item is neither shown nor counted missing (21 = 24 items − 1 fee − 1 withheld − 1 shown)');
        $sync = (string)file_get_contents($ctx->tree() . '/tools/shop_products_sync.php');
        preg_match_all('/\$it\[\'kind\'\] !== \'(\w+)\'/', $sync, $m);
        // 5.18.109 (root docs/80 §FW.3.3): the sync names no withheld item either
        $ctx->eq([array_values(array_unique($m[1])), strpos($sync, "'fee'"), strpos($sync, "'withheld'")], [['kit', 'accessory'], false, false], 'QF12 the sync acts only on kind kit and kind accessory, and names neither fee nor withheld');
        $rt = NetworkEquipment::starlinkRouters($ctx->tree(), [['name' => 'Support Charges', 'price' => 50000], ['name' => 'Router Mini', 'price' => 1]]);
        $ctx->eq(array_column($rt, 'name'), ['Router Mini'], 'QF12 network equipment: accessories only');
    });

    // 5.18.109 (root docs/80 §FW.3.3): the withhold runs first, in both switch states; then one fee row moves
    $ctx->run('QF13 split() off Uganda leaves the data; with the switch off it only withholds Support Charges; on, it also moves the fee row', function () use ($ctx) {
        $bOn = qb_book($ctx, 'qf13a');
        $bOff = qb_book($ctx, 'qf13b', ['quote_fees_enabled' => '0']);
        $bSs = qb_book($ctx, 'qf13c', ['tenant_profile' => 'south-sudan']);
        $d = qb_data();
        $ctx->eq(FeeProducts::split($d, $bSs['cfg'], $bSs['data'], $ctx->tree()), $d, 'QF13 South Sudan: the data unchanged');
        $off = FeeProducts::split($d, $bOff['cfg'], $bOff['data'], $ctx->tree());
        $ctx->eq([array_column($off['hardware'], 'id'), $off['hardware_count'], isset($off['fees']), $off['products'], $off['accessories']],
                 [[201, 202, QC_INSTALL, 210, QB_REG], 5, false, $d['products'], $d['accessories']], 'QF13 the switch off: only the Support Charges row leaves, no fee entries');
        $s = FeeProducts::split($d, $bOn['cfg'], $bOn['data'], $ctx->tree());
        $ctx->eq([array_column($s['hardware'], 'id'), $s['hardware_count'], array_column($s['fees'], 'status'), array_column($s['fees'], 'price')],
                 [[201, 202, QC_INSTALL, 210], 4, ['ok'], [437036.0]], 'QF13 the withheld row out, the fee row moved; one ok entry with its price');
        $ctx->eq([$s['products'], $s['accessories']], [$d['products'], $d['accessories']], 'QF13 plans and accessories untouched');
    });

    $ctx->run('QF13b each status, and no raw fee row anywhere under the data', function () use ($ctx) {
        $b = qb_book($ctx, 'qf13b2');
        $e = function (array $hits) { return FeeProducts::entry('support-charges', ['name' => 'Support Charges', 'period' => 'month'], $hits); };
        $ctx->eq($e([]), ['slug' => 'support-charges', 'name' => 'Support Charges', 'period' => 'month', 'status' => 'missing', 'count' => 0], 'QF13b no row: missing');
        $ctx->eq($e([qb_fee(QB_SUP, 'Support Charges', 50000.0), qb_fee(403, 'Support Charges', 60000.0)]),
                 ['slug' => 'support-charges', 'name' => 'Support Charges', 'period' => 'month', 'status' => 'duplicate', 'count' => 2], 'QF13b two rows: duplicate, count 2, no id, no price');
        $ctx->eq($e([qb_fee(QB_SUP, 'Support Charges', null)]),
                 ['slug' => 'support-charges', 'name' => 'Support Charges', 'period' => 'month', 'status' => 'unpriced', 'count' => 1, 'id' => QB_SUP], 'QF13b no usable price: unpriced with its id');
        $ctx->eq($e([qb_fee(QB_SUP, 'Support Charges', 50000.0)]),
                 ['slug' => 'support-charges', 'name' => 'Support Charges', 'period' => 'month', 'status' => 'ok', 'count' => 1, 'id' => QB_SUP, 'price' => 50000.0], 'QF13b usable: ok with price and id');
        foreach ([['taxable' => true], ['taxId' => 7], ['invoiceLabel' => 'Support']] as $raw) {
            $why = key($raw) === 'taxable' ? 'taxable' : (key($raw) === 'taxId' ? 'tax_id' : 'label');
            $ctx->eq($e([qb_fee(QB_SUP, 'Support Charges', 50000.0, $raw)]),
                     ['slug' => 'support-charges', 'name' => 'Support Charges', 'period' => 'month', 'status' => 'unfit', 'count' => 1, 'id' => QB_SUP, 'why' => $why], 'QF13b unfit: ' . $why . ', no price');
        }
        $ctx->eq($e([qb_fee(QB_SUP, 'Support Charges', 50000.0, ['invoiceLabel' => 'SUPPORT  charges'])])['status'], 'ok', 'QF13b a label keyed like the name: ok');
        $s = FeeProducts::split(qb_data(), $b['cfg'], $b['data'], $ctx->tree());
        $flat = json_encode($s['fees']);
        $names = [];
        foreach (['hardware', 'accessories', 'products'] as $k) foreach ($s[$k] as $row) $names[] = $row['name'];
        $ctx->eq([strpos($flat, '_raw'), strpos($flat, 'unit'), in_array('Regulatory Fee', $names, true), in_array('Support Charges', $names, true)], [false, false, false, false],
                 'QF13b the entries carry no _raw and no unit; no fee row left in any list');
    });

    // 5.18.108 (root docs/77 §QF.13.6): §QF.10.1 names a fourth caller, scripts/lib/ai_check.php at the repository root. It is not
    // in the release: the server runs it from the development branch's checkout, so it is checked there (its fee report, QF-CK1–3).
    $ctx->run('QF13c the split runs in the worker, the website chat and the eval, after getProducts() and before the context reads the rows', function () use ($ctx) {
        $src = function (string $rel) use ($ctx) { return (string)file_get_contents($ctx->tree() . '/' . $rel); };
        $w = $src('workers/AiReplyWorker.php');
        $at = strpos($w, '$products = $this->tools->getProducts();');
        $sp = strpos($w, '\FeeProducts::split(', (int)$at);
        $cx = strpos($w, "\$ctx['products'] = \$products['data'];", (int)$at);
        $ctx->t($at !== false && $sp !== false && $cx !== false && $at < $sp && $sp < $cx, 'QF13c the worker: getProducts, then the split, then the context and Part Q\'s rows');
        $wc = $src('web_chat.php');
        $sp = strpos($wc, 'FeeProducts::split(');
        $cat = strpos($wc, '$_catalogue = BrainContext::catalogue(');
        $ctx->t($sp !== false && $cat !== false && $sp < $cat, 'QF13c the website chat: the split before BrainContext::catalogue');
        $ev = $src('tools/ai_eval.php');
        $sp = strpos($ev, 'FeeProducts::split(');
        $use = strpos($ev, "if (\$products) \$ctx['products'] = \$products;");
        $ctx->t($sp !== false && $use !== false && $sp < $use, 'QF13c the eval: the split before the questions are asked');
    });

    $ctx->run('QF13d on Uganda an archived plan leaves the plan list from the copy, switch or not; South Sudan keeps it', function () use ($ctx) {
        $d = qb_data(['products' => function ($p) { $p[2]['_raw']['archived'] = true; $p[1]['_raw']['archived'] = false; return $p; }]);
        foreach (['0', '1'] as $sw) {
            $b = qb_book($ctx, 'qf13d' . $sw, ['quote_fees_enabled' => $sw]);
            $s = FeeProducts::split($d, $b['cfg'], $b['data'], $ctx->tree());
            $ctx->eq([array_column($s['products'], 'id'), $s['count']], [[101, 102], 2], 'QF13d quote_fees_enabled ' . $sw . ': the archived plan out, the count with it');
        }
        $bSs = qb_book($ctx, 'qf13dss', ['tenant_profile' => 'south-sudan']);
        $ctx->eq(FeeProducts::split($d, $bSs['cfg'], $bSs['data'], $ctx->tree()), $d, 'QF13d South Sudan: unchanged');
        $ctx->eq(FeeProducts::split(qb_data(), qb_book($ctx, 'qf13dn', ['quote_fees_enabled' => '0'])['cfg'], null, $ctx->tree())['products'] ?? null, qb_data()['products'],
                 'QF13d control: no archived plan, nothing leaves');
    });

    $ctx->run('QF14 the 60-second cache holds the unsplit rows: getProducts() never calls the split', function () use ($ctx) {
        $t = (string)file_get_contents($ctx->tree() . '/lib/DishNetTools.php');
        $ctx->eq([strpos($t, 'FeeProducts'), strpos($t, 'feeItems'), strpos($t, "'fees'")], [false, false, false], 'QF14 DishNetTools names neither the split nor the fees');
        // 5.18.108 (root docs/77 §QF.13.6): and it is the cache's only writer — no other runtime file names the cache file, so
        // nothing can put split rows into it (the property itself, not only the absence of a name)
        $names = [];
        $it = new \RecursiveIteratorIterator(new \RecursiveDirectoryIterator($ctx->tree(), \FilesystemIterator::SKIP_DOTS));
        foreach ($it as $f) {
            $rel = substr((string)$f, strlen($ctx->tree()) + 1);
            if (substr($rel, -4) !== '.php' || strpos($rel, 'tests/') === 0 || strpos($rel, 'data/') === 0) continue;
            if (strpos((string)file_get_contents((string)$f), 'dishnet_catalogue_') !== false) $names[] = $rel;
        }
        $ctx->eq($names, ['lib/DishNetTools.php'], 'QF14 only DishNetTools names the 60-second cache file');
    });

    // 5.18.109 (root docs/80 §FW.3.3): one fee and one withheld item, neither counted
    $ctx->run('QF16 the shop test\'s resolve() still counts 19 missing on the shipped catalogue with its fee and its withheld item', function () use ($ctx) {
        $cat = ShopCatalogue::load($ctx->tree());
        $r = ShopCatalogue::resolve($cat, [
            ['id' => 10, 'name' => 'Mini Kit', 'price' => 2249000], ['id' => 50, 'name' => 'Wall Mount | Mini', 'price' => 301000],
            ['id' => 51, 'name' => ' router 3 | Starlink V4 or V5,  Mini ', 'price' => 827000], ['id' => 52, 'name' => 'Something Else', 'price' => 5],
            ['id' => 53, 'name' => 'Pivot Mount | Mini', 'price' => null]]);
        $ctx->eq([count($r['items']), count($r['missing'])], [3, 19], 'QF16 3 shown, 19 missing, as test_shop_part1.php:71-77 asserts');
    });

    $ctx->run('QF17 BrainContext lists the three fee leaves and carries them; ShopBotPayload carries none', function () use ($ctx) {
        $leaves = BrainContext::CONTRACT['products'];
        $ctx->eq(array_slice($leaves, -3), ['fees.name', 'fees.price', 'fees.period'], 'QF17 the contract');
        $b = qb_book($ctx, 'qf17');
        $s = FeeProducts::split(qb_data(), $b['cfg'], $b['data'], $ctx->tree());
        // 5.18.109 (root docs/80 §FW.3.3): one fee entry: priced as split gives it, then unconfirmed
        $c = BrainContext::build('anonymous', ['channel' => 'sales', 'transport' => 'whatsapp', 'message' => 'x', 'products' => $s]);
        $ctx->eq($c['products']['fees'] ?? null, [['name' => 'Regulatory Fee', 'price' => 437036.0, 'period' => 'once']], 'QF17 the one fee, priced; Support Charges is not a fee');
        $s['fees'][0]['status'] = 'unfit'; unset($s['fees'][0]['price']); $s['fees'][0]['why'] = 'label';
        $c = BrainContext::build('anonymous', ['channel' => 'sales', 'transport' => 'whatsapp', 'message' => 'x', 'products' => $s]);
        $ctx->eq($c['products']['fees'] ?? null, [['name' => 'Regulatory Fee', 'price' => null, 'period' => 'once']],
                 'QF17 name, price (null when unconfirmed) and period only — no status, count, id or why');
        $ctx->eq(array_values(array_filter(ShopBotPayload::CONTRACT['products'], function ($l) { return strpos($l, 'fee') !== false; })), [], 'QF17 the external brain\'s contract names no fee');
        $c0 = BrainContext::build('anonymous', ['channel' => 'sales', 'transport' => 'whatsapp', 'message' => 'x', 'products' => qb_data()]);
        $ctx->t(!isset($c0['products']['fees']), 'QF17 control: no fees key where the data carries none');
    });

    $ctx->run('QF15 build(…, \'web\') gives the website variant; the default is WhatsApp\'s; figures() reads each option\'s layout alone', function () use ($ctx) {
        $b = qb_book($ctx, 'qf15');
        $web = qb_build($ctx, $b, null, [], 'web')['text'];
        $want = qb_standard() . "\n\n" . qb_mini() . "\n\nTransport is charged extra.\n✅ " . QuoteTaxLine::TEXT . "\n\n" . ConnectionQuote::WEB_CLOSING;
        $ctx->eq($web, $want, 'QF15 the website block, exactly: no lead-in, no payment lines, no YES');
        $ctx->eq(qb_build($ctx, $b, null, [], 'whatsapp')['text'], qb_build($ctx, $b)['text'], 'QF15 the default is WhatsApp');
        $ctx->eq(qb_build($ctx, $b, null, [], 'sms')['text'], qb_block(), 'QF15 an unknown surface reads as WhatsApp');
        $opts = qb_build($ctx, $b)['options'];
        $ctx->eq([ConnectionQuote::figures($opts), ConnectionQuote::figures([['one_time' => 5, 'with_first_month' => 9, 'monthly' => 1, 'total' => 2]])],
                 [['2758036', '285185', '3043221', '2027036', '203704', '2230740'], ['5', '9']], 'QF15 figures() by layout, with no config');   // 5.18.109 (root docs/80 §FW.3.3): no monthly fee
    });

    $ctx->run('QF28b the website feed, unit: under quote_fees_enabled on Uganda neither an inactive nor an archived plan is published', function () use ($ctx) {
        require_once $ctx->tree() . '/lib/PublicPriceFeed.php';
        $plan = function (int $id, string $n, int $p, array $x = []) { return $x + ['id' => $id, 'name' => $n, 'periods' => [['period' => 1, 'price' => $p, 'enabled' => true]]]; };
        $fp = [$plan(3, 'Residential (up to 350 Mbps)', 285185), $plan(9, 'Old Plan', 329000, ['isActive' => false]), $plan(10, 'Archived Plan', 1, ['archived' => true])];
        $b = qb_book($ctx, 'qf28b');
        $names = function (array $f) { return array_column($f['plans'], 'name'); };
        $ctx->eq([$names(PublicPriceFeed::build($fp, [], $b['cfg'], $b['data'])), $names(PublicPriceFeed::build($fp, [], ['quote_fees_enabled' => '0'] + $b['cfg'], $b['data']))],
                 [['Residential (up to 350 Mbps)'], ['Residential (up to 350 Mbps)', 'Old Plan']], 'QF28b the switch on: both out; off: the inactive one stays, the archived one is out');
    });

    // 5.18.109 (root docs/80 §FW.3.3): FW-D2 replaces QF-O2's answer: the Regulatory Fee alone on both kits
    $ctx->run('QF78 (FW-D2) the shipped catalogue names the Regulatory Fee alone on both kits; the Mini block carries no monthly fee, Monthly = Lite', function () use ($ctx) {
        $kits = array_values(array_filter(ShopCatalogue::load($ctx->tree())['items'], function ($i) { return isset($i['option']); }));
        $ctx->eq(array_map(function ($k) { return [$k['option'], $k['fees']]; }, $kits),
                 [['mini', ['regulatory-fee']], ['standard', ['regulatory-fee']]], 'QF78 both kits, the Regulatory Fee alone');
        $o = qb_build($ctx, qb_book($ctx, 'qf78'))['options'][1] ?? [];
        $ctx->eq([$o['option'] ?? null, array_column($o['fees_month'] ?? [], 'name'), $o['monthly'] ?? null], ['mini', [], 203704.0], 'QF78 the Mini option');
    });
}];
