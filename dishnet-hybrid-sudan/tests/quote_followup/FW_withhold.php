<?php
declare(strict_types=1);
/**
 * Section FW of tests/test_quote_followup.php — 5.18.109's Part FW and O15 (root docs/80 §FW.3.3, §FW.3.4, §FW.3.8;
 * root docs/81 §R.2): Support Charges withheld from everything the assistant, the website, the public feed, the shop, the tools
 * API and the import read, on Uganda only, whatever the switches read; the plans listed in ai_plan_exclude_ids left out the same
 * way, by id; the guard reading the withheld data; the YES alert's fee words; the settings' helps, warnings and refusals; the
 * quotation template doctor's clause check. The wording itself is proved in tests/test_quote_tax_line.php and
 * tests/test_kit_tax_note.php, the follow-up strip in section QT. TEST ONLY. Every product, plan, price, id and number here is
 * fictitious (section QB's rows).
 */

/** qb_data() with Support Charges planted among the accessories too (id 405), and the accessory count getProducts keeps. */
function fw_data(array $mut = []): array
{
    $d = qb_data($mut);
    $d['accessories'][] = ['id' => 405, 'name' => 'Support Charges', 'price' => 50000.0];
    $d['accessory_count'] = count($d['accessories']);
    return $d;
}

/** Every row name in the lists the assistant reads. */
function fw_names(array $d): array
{
    $n = [];
    foreach (['products', 'hardware', 'accessories'] as $k) foreach ((array)($d[$k] ?? []) as $r) $n[] = (string)($r['name'] ?? '');
    return $n;
}

$QF_SECTIONS['FW'] = ['title' => 'Part FW and O15: Support Charges withheld, plans excluded by id, the guard, the alert words, the settings, the doctor (5.18.109, root docs/80 §FW.3, docs/81 §R.2)', 'run' => function (QfCtx $ctx) {
    $tree = $ctx->tree();
    foreach (['StoreInterface', 'SqliteStore', 'ShopCatalogue', 'FeeProducts', 'ConnectionQuote', 'PublicPriceFeed', 'QuoteTaxLine', 'KitTaxNote',
              'BrainContext', 'DishNetAiBrain'] as $l) require_once $tree . '/lib/' . $l . '.php';
    $OFF = ['quote_fees_enabled' => '0', 'connection_quote_full_enabled' => '0'];

    $ctx->run('FW01 split() on Uganda: Support Charges leaves hardware and accessories with both switches off and on; the Regulatory Fee stays (hardware off, fees on); the counts follow', function () use ($ctx, $OFF) {
        foreach (['off' => $OFF, 'on' => []] as $sw => $x) {
            $b = qb_book($ctx, 'fw01' . $sw, $x);
            $s = FeeProducts::split(fw_data(), $b['cfg'], $b['data'], $ctx->tree());
            $ctx->eq([in_array('Support Charges', fw_names($s), true), $s['hardware_count'] === count($s['hardware']), $s['accessory_count'] === count($s['accessories'])],
                     [false, true, true], "FW01 switches {$sw}: no Support Charges in any list; both counts rewritten");
            $ctx->eq($sw === 'off' ? [in_array(QB_REG, array_column($s['hardware'], 'id'), true), isset($s['fees'])]
                                   : [in_array(QB_REG, array_column($s['hardware'], 'id'), true), array_column($s['fees'], 'slug')],
                     $sw === 'off' ? [true, false] : [false, ['regulatory-fee']], "FW01 switches {$sw}: the Regulatory Fee " . ($sw === 'off' ? 'in hardware, no fee entries' : 'moved to the one fee entry'));
        }
        $bSs = qb_book($ctx, 'fw01ss', ['tenant_profile' => 'south-sudan']);
        $ctx->eq(FeeProducts::split(fw_data(), $bSs['cfg'], $bSs['data'], $ctx->tree()), fw_data(), 'FW01 South Sudan: the data unchanged, Support Charges and all');
        $ctx->eq(in_array('Support Charges', fw_names(fw_data()), true), true, 'FW01 control: the data does carry Support Charges');
    });

    $ctx->run('FW02 a product re-created under the name (another id, other spacing and case) is still withheld; a longer name is not', function () use ($ctx) {
        $b = qb_book($ctx, 'fw02');
        $d = qb_data(['hardware' => function ($h) { $h[5]['id'] = 406; $h[5]['name'] = ' support  CHARGES '; $h[] = ['id' => 407, 'name' => 'Support Charges Plus (test)', 'price' => 1.0]; return $h; }]);
        $s = FeeProducts::split($d, $b['cfg'], $b['data'], $ctx->tree());
        $ctx->eq([array_values(array_intersect([406, 407], array_column($s['hardware'], 'id')))], [[407]], 'FW02 id 406 "support  CHARGES" withheld; "Support Charges Plus (test)" kept');
    });

    $ctx->run('FW03 the public feed on Uganda (with the data folder): no Support Charges in any list; the Regulatory Fee still published; South Sudan and no data folder keep it', function () use ($ctx) {
        $u = qw_ucrm(qb_data());
        $b = qb_book($ctx, 'fw03');
        $all = function (array $f): array { return array_merge(array_column($f['plans'], 'name'), array_column($f['hardware'], 'name'), array_column($f['accessories'], 'name')); };
        $ug = $all(PublicPriceFeed::build($u['plans'], $u['products'], $b['cfg'], $b['data']));
        $ctx->eq([in_array('Support Charges', $ug, true), in_array('Regulatory Fee', $ug, true)], [false, true], 'FW03 Uganda: Support Charges out, the Regulatory Fee in');
        $ss = $all(PublicPriceFeed::build($u['plans'], $u['products'], ['tenant_profile' => 'south-sudan'] + $b['cfg'], $b['data']));
        $nd = $all(PublicPriceFeed::build($u['plans'], $u['products'], $b['cfg']));
        $ctx->eq([in_array('Support Charges', $ss, true), in_array('Support Charges', $nd, true)], [true, true], 'FW03 South Sudan, and no data folder: Support Charges published as before');
    });

    $ctx->run('FW04 the shop: resolve() neither shows nor counts missing a withheld item, nor a fee; an accessory still shows', function () use ($ctx) {
        $cat = ShopCatalogue::load($ctx->tree());
        $r = ShopCatalogue::resolve($cat, [['id' => 1, 'name' => 'Support Charges', 'price' => 50000], ['id' => 2, 'name' => 'Pivot Mount | Mini', 'price' => 90000]]);
        $ctx->eq([array_column($r['items'], 'name'), in_array('Support Charges', $r['missing'], true)], [['Pivot Mount | Mini'], false], 'FW04 Support Charges: not shown, not missing');
        $ctx->eq([isset(ShopCatalogue::accessoryNameKeys($ctx->tree())['support charges']), ShopCatalogue::withheldNameKeys($ctx->tree())], [false, ['support charges' => true]],
                 'FW04 not an accessory; the one withheld name');
    });

    $ctx->run('FW05 the tools API\'s products: withhold and exclusion only, never the split — the Regulatory Fee stays in hardware with the switch on, no fees key, the shape kept; South Sudan unchanged', function () use ($ctx) {
        $src = (string)file_get_contents($ctx->tree() . '/ai_tools.php');
        $line = "\$result['data'] = FeeProducts::excludePlans(FeeProducts::withhold(\$result['data'], \$config, \$dataDir, __DIR__), \$config, \$dataDir);";
        $ctx->eq([substr_count($src, $line), substr_count($src, 'FeeProducts::split(')], [1, 0], 'FW05 ai_tools.php: the one line, and no split');
        $b = qb_book($ctx, 'fw05', ['ai_plan_exclude_ids' => '103']);
        $d = fw_data();
        $out = FeeProducts::excludePlans(FeeProducts::withhold($d, $b['cfg'], $b['data'], $ctx->tree()), $b['cfg'], $b['data']);
        $ctx->eq([array_keys($out), in_array(QB_REG, array_column($out['hardware'], 'id'), true), in_array('Support Charges', fw_names($out), true), array_column($out['products'], 'id'), $out['count']],
                 [array_keys($d), true, false, [101, 102], 2], 'FW05 Uganda, switch on: the keys as given, the Regulatory Fee in hardware, Support Charges out, plan 103 out');
        $bSs = qb_book($ctx, 'fw05ss', ['tenant_profile' => 'south-sudan', 'ai_plan_exclude_ids' => '103']);
        $ctx->eq(FeeProducts::excludePlans(FeeProducts::withhold($d, $bSs['cfg'], $bSs['data'], $ctx->tree()), $bSs['cfg'], $bSs['data']), $d, 'FW05 South Sudan: unchanged');
    });

    $ctx->run('FW06 the hardware import: on Uganda Support Charges is skipped and never written; South Sudan imports it as before', function () use ($ctx) {
        $fake = qw_fake($ctx);
        $ctx->t($fake !== '', 'FW06 control: the fake uCRM answers');
        if ($fake === '') return;
        qf_http('POST', $fake . '/__test/set', qw_ucrm(qb_data()));
        foreach (['uganda' => 'UGX', 'south-sudan' => 'SSP'] as $ten => $cur) {
            [, $data] = qw_site($ctx, $fake, 'fw06' . $ten, ['tenant_profile' => $ten, 'currency_code' => $cur]);
            $o = [];
            exec('DN_DATA_DIR=' . escapeshellarg($data) . ' ' . escapeshellarg(PHP_BINARY) . ' ' . escapeshellarg(dirname($data) . '/tools/import-from-ucrm.php') . ' --import 2>&1', $o, $rc);
            $out = implode("\n", $o);
            $rows = (array)(SqliteStore::create($data)->load('kyc_devices.json') ?? []);
            $titles = array_map(function ($r) { return (string)($r['title'] ?? ''); }, $rows);
            $ctx->eq([$rc, in_array('Support Charges', $titles, true), in_array('Regulatory Fee', $titles, true), strpos($out, 'withheld from the assistant') !== false],
                     $ten === 'uganda' ? [0, false, true, true] : [0, true, true, false],
                     'FW06 ' . $ten . ': ' . ($ten === 'uganda' ? 'Support Charges skipped, said so; the Regulatory Fee imported' : 'Support Charges imported, as before'), $out);
        }
    });

    $ctx->run('FW07 the staff reports say a withheld row is withheld from the assistant (price check, preflight, hardware diff)', function () use ($ctx) {
        foreach (['tools/price_check.php' => "' (withheld from the assistant)'", 'production-preflight.php' => "' (withheld from the assistant)'",
                  'tools/hardware_diff.php' => '(withheld from the assistant: keep it off the Hardware screen)'] as $f => $needle) {
            $src = (string)file_get_contents($ctx->tree() . '/' . $f);
            $ctx->t(substr_count($src, $needle) === 1 && strpos($src, 'ShopCatalogue::withheldNameKeys(') !== false && strpos($src, 'FeeProducts::uganda($config, $dataDir)') !== false,
                    'FW07 ' . $f . ': the label, read from the withheld names on Uganda');
        }
    });

    $ctx->run('FW08 the guard on the withheld data: no 50,000 and no kit + 50,000 with the switch off; the same data unsplit does carry them', function () use ($ctx, $OFF) {
        qx_boot($ctx);
        $b = qb_book($ctx, 'fw08', $OFF);
        $s = FeeProducts::split(qb_data(), $b['cfg'], $b['data'], $ctx->tree());
        $v = AiReplyWorker::permittedAmounts(['products' => $s], '', [], []);
        $u = AiReplyWorker::permittedAmounts(['products' => qb_data()], '', [], []);
        $ctx->eq([in_array('50000', $v, true), in_array('1794000', $v, true), in_array('437036', $v, true)], [false, false, true], 'FW08 withheld: neither 50000 nor kit + 50000; the Regulatory Fee\'s price still listed');
        $ctx->eq([in_array('50000', $u, true), in_array('1794000', $u, true)], [true, true], 'FW08 control: unsplit, both are listed');
    });

    $ctx->run('FW09 the YES alert\'s reason names the Regulatory Fee and never Support Charges, on every path', function () use ($ctx) {
        qx_boot($ctx);
        $w = (new \ReflectionClass(AiReplyWorker::class))->newInstanceWithoutConstructor();
        $m = new \ReflectionMethod(AiReplyWorker::class, 'yesReason'); $m->setAccessible(true);
        $got = [];
        foreach (['sent', 'optout', 'uncertain', 'policy'] as $path) {
            foreach ([['n' => 1, 'kit' => 'Kit A', 'plan' => 'Plan A', 'kind' => 'yes'], ['n' => null, 'kind' => 'yes'], ['kind' => 'paid']] as $y) {
                $got[] = (string)$m->invoke($w, $y, $path, 'test_reason');
            }
        }
        $ctx->eq([count(array_filter($got, function ($r) { return stripos($r, 'support charges') !== false; })), count(array_filter($got, function ($r) { return strpos($r, 'the uCRM quotation with the Regulatory Fee') !== false; })) > 0],
                 [0, true], 'FW09 twelve reasons: none names Support Charges; the fee words appear');
    });

    $ctx->run('FW10 the prompt on Uganda names the Regulatory Fee and no tax office; South Sudan keeps "a regulatory or UCC charge"', function () use ($ctx) {
        $c = ['channel' => 'sales', 'message' => 'How much? (test)', 'identity_state' => 'unknown'];
        $ug = (new DishNetAiBrain(qp_cfg()))->promptPreview($c);
        $ss = (new DishNetAiBrain(qp_cfg(['tenant_profile' => 'south-sudan'])))->promptPreview($c);
        $ctx->eq([substr_count($ug, 'the Regulatory Fee, a delivery fee'), preg_match('/\bUCC\b/', $ug), substr_count($ss, 'a regulatory or UCC charge, a delivery fee'),
                  substr_count($ss, 'Never assume the prices you hold are tax-inclusive')],
                 [1, 0, 1, 1], 'FW10 Uganda\'s wording once, no "UCC"; South Sudan\'s old wording once each');
    });

    $ctx->run('FW11 the quotations\' sentence and the kit note are the approved ones (test_quote_tax_line and test_kit_tax_note hold the rest)', function () use ($ctx) {
        $ctx->eq([QuoteTaxLine::TEXT, KitTaxNote::DEFAULT_NOTE === ConnectionQuote::DEFAULT_TAX_LINE],
                 ['All prices are inclusive of all taxes.', true], 'FW11 TEXT, and one built-in sentence for the note and the block\'s tax line');
    });

    $ctx->run('FW12 set_config: the tax line\'s help, the helps name no tax office or Support Charges; a figure warns on all three tax keys; ai_plan_exclude_ids saved normalised, a malformed list refused', function () use ($ctx) {
        $src = (string)file_get_contents($ctx->tree() . '/tools/set_config.php');
        $help = function (string $key) use ($src): string { return preg_match("/'" . preg_quote($key, '/') . "' => \['[a-z]+',\s*(.*?)\],\n/s", $src, $m) ? $m[1] : ''; };
        $h = array_map($help, ['connection_quote_tax_line', 'ai_fact_prices', 'ai_fact_kit_taxes', 'quote_fees_enabled', 'connection_quote_full_enabled', 'ai_plan_exclude_ids']);
        $ctx->eq([count(array_filter($h, 'strlen')), strpos($h[0], 'use exactly the text of ai_fact_kit_taxes') !== false,
                  array_filter($h, function ($t) { return preg_match('/\b(?:UCC|URA)\b/', $t) || stripos($t, 'support charges') !== false; })],
                 [6, true, []], 'FW12 six helps found; the tax line\'s says to use the kit note\'s text; none names UCC, URA or Support Charges');
        $d = $ctx->dir('fw12');
        foreach (['connection_quote_tax_line', 'ai_fact_prices', 'ai_fact_kit_taxes'] as $k) {
            [$rc, $out] = qg_setcfg($ctx, $d, ['--key', $k, '--value', 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee of UGX 123,456, paid on top of the kit price.']);
            [$rc2, $out2] = qg_setcfg($ctx, $d, ['--key', $k, '--value', 'Kit prices are inclusive of all taxes (test).']);
            $ctx->eq([$rc, stripos($out, 'figure') !== false, $rc2, stripos($out2, 'figure') !== false], [0, true, 0, false], "FW12 {$k}: saved with a figure and warned; without one, no warning", $out . "\n" . $out2);
        }
        [$rc, $out] = qg_setcfg($ctx, $d, ['--key', 'ai_plan_exclude_ids', '--value', ' 12 , 34 ']);
        $saved = (string)((SqliteStore::create($d)->load('kyc_config.json') ?? [])['ai_plan_exclude_ids'] ?? '');
        $ctx->eq([$rc, $saved], [0, '12,34'], 'FW12 ai_plan_exclude_ids " 12 , 34 ": saved as "12,34"', $out);
        foreach (['12,x', '0', '-3', '1.5', '12,,34'] as $bad) {
            [$rc, $out] = qg_setcfg($ctx, $d, ['--key', 'ai_plan_exclude_ids', '--value', $bad]);
            $still = (string)((SqliteStore::create($d)->load('kyc_config.json') ?? [])['ai_plan_exclude_ids'] ?? '');
            $ctx->eq([$rc !== 0, $still], [true, '12,34'], "FW12 ai_plan_exclude_ids \"{$bad}\": refused, nothing saved", $out);
        }
    });

    $ctx->run('FW13 the template doctor reads clause 2: the approved sentence passes, the URA/UCC one does not, the complaints clause never trips it', function () use ($ctx) {
        $src = (string)file_get_contents($ctx->tree() . '/tools/pdf_template_doctor.php');
        if (!preg_match('/\nfunction pdf_tax_clause\(string \$text\): string\n\{.*?\n\}\n/s', $src, $m)) { $ctx->t(false, 'FW13 the doctor defines pdf_tax_clause()'); return; }
        if (!function_exists('fw_pdf_tax_clause')) eval(str_replace('function pdf_tax_clause(', 'function fw_pdf_tax_clause(', $m[0]));
        $ctx->eq([fw_pdf_tax_clause("2. Currency & Pricing: All prices in Ugandan Shillings (UGX). All prices are inclusive of all taxes. Prices may change\nwith notice. 21. … the Uganda Communications Commission."),
                  fw_pdf_tax_clause('2. All prices include all taxes — URA taxes and UCC charges are already in them.'),
                  fw_pdf_tax_clause('All prices are inclusive of all taxes. URA (test)'),
                  fw_pdf_tax_clause('2. VAT is itemised in the totals on page 1.'), fw_pdf_tax_clause('Prices may change.')],
                 ['new', 'old', 'old', 'itemised', 'old'], 'FW13 new, old, a stray URA, VAT itemised, nothing said');
    });

    // ── O15 (root docs/81 §R.2): the plans listed by id ──────────────────────────────────────────────────────────────────
    $ctx->run('PX01 split(): a listed plan leaves products and count, by id (renamed or not), with either switch; an unlisted one stays; an archived one is still out', function () use ($ctx, $OFF) {
        foreach (['off' => $OFF, 'on' => []] as $sw => $x) {
            $b = qb_book($ctx, 'px01' . $sw, $x + ['ai_plan_exclude_ids' => '103']);
            $d = qb_data(['products' => function ($p) {
                $p[2]['name'] = 'Renamed in uCRM (test)';
                $p[] = ['id' => 104, 'name' => 'Business 50 GB', 'price' => 400000.0, 'period_months' => 1, '_raw' => ['id' => 104]];
                $p[1]['_raw']['archived'] = true;
                return $p;
            }]);
            $s = FeeProducts::split($d, $b['cfg'], $b['data'], $ctx->tree());
            $ctx->eq([array_column($s['products'], 'id'), $s['count']], [[101, 104], 2], "PX01 switches {$sw}: 103 (renamed) out by its id, 102 archived out, 104 (103's old name) kept");
        }
        $b = qb_book($ctx, 'px01raw', ['ai_plan_exclude_ids' => '101']);
        $d = qb_data(['products' => function ($p) { unset($p[0]['id']); return $p; }]);
        $ctx->eq(array_column(FeeProducts::split($d, $b['cfg'], $b['data'], $ctx->tree())['products'], 'name'), ['Starlink Residential Lite ( up to 100 Mbps)', 'Business 50 GB'],
                 'PX01 an id read from _raw when the row carries none at the top');
    });

    $ctx->run('PX02 the quotation builder: a listed pairing plan is not in the catalogue, so Part Q refuses, as for an archived one', function () use ($ctx) {
        $b = qb_book($ctx, 'px02', ['ai_plan_exclude_ids' => '101']);
        $r = qb_build($ctx, $b);
        $ctx->eq([$r['ok'], $r['reason']], [false, 'the plan Residential (up to 350 Mbps) is not in the catalogue'], 'PX02 refused, naming the plan');
        $ctx->eq(qb_build($ctx, qb_book($ctx, 'px02c'))['ok'], true, 'PX02 control: unlisted, it builds');
    });

    $ctx->run('PX03 the public feed: a listed plan is not published on Uganda; South Sudan and no data folder publish it', function () use ($ctx) {
        $u = qw_ucrm(qb_data());
        $b = qb_book($ctx, 'px03', ['ai_plan_exclude_ids' => '103']);
        $names = function (array $f): array { return array_column($f['plans'], 'name'); };
        $ctx->eq([in_array('Business 50 GB', $names(PublicPriceFeed::build($u['plans'], $u['products'], $b['cfg'], $b['data'])), true),
                  in_array('Business 50 GB', $names(PublicPriceFeed::build($u['plans'], $u['products'], ['tenant_profile' => 'south-sudan'] + $b['cfg'], $b['data'])), true),
                  in_array('Business 50 GB', $names(PublicPriceFeed::build($u['plans'], $u['products'], $b['cfg'])), true)],
                 [false, true, true], 'PX03 Uganda: out; South Sudan: in; no data folder: in');
    });

    $ctx->run('PX04 the key absent, blank, or listing no plan: the same output as without it — no key added, the guard\'s list equal; a malformed stored value excludes nothing', function () use ($ctx) {
        $base = qb_book($ctx, 'px04');
        $d = fw_data();
        $ref = FeeProducts::split($d, $base['cfg'], $base['data'], $ctx->tree());
        foreach (['' => 'blank', '999' => 'no such plan', '12,x' => 'malformed', '0' => 'zero', '-3' => 'negative'] as $val => $what) {
            $b = qb_book($ctx, 'px04' . md5((string)$val), ['ai_plan_exclude_ids' => (string)$val]);
            $s = FeeProducts::split($d, $b['cfg'], $b['data'], $ctx->tree());
            $ctx->eq($s, $ref, "PX04 {$what}: the split as with the key absent");
            $ctx->eq(AiReplyWorker::permittedAmounts(['products' => $s], '', [], []), AiReplyWorker::permittedAmounts(['products' => $ref], '', [], []), "PX04 {$what}: the guard's list equal");
        }
        $ctx->eq([FeeProducts::planExcludeIds(['ai_plan_exclude_ids' => ' 12 , 34 ']), FeeProducts::planExcludeIds(['ai_plan_exclude_ids' => '12,x']), FeeProducts::planExcludeIds([])],
                 [[12, 34], [], []], 'PX04 planExcludeIds: whole positive numbers only, anything else none');
    });

    $ctx->run('PX05 South Sudan with the key set: split, the feed and the tools API unchanged', function () use ($ctx) {
        $b = qb_book($ctx, 'px05', ['tenant_profile' => 'south-sudan', 'ai_plan_exclude_ids' => '101,103']);
        $d = qb_data();
        $u = qw_ucrm($d);
        $ctx->eq([FeeProducts::split($d, $b['cfg'], $b['data'], $ctx->tree()), FeeProducts::excludePlans($d, $b['cfg'], $b['data'])], [$d, $d], 'PX05 split and the exclusion: unchanged');
        $ctx->eq(count(PublicPriceFeed::build($u['plans'], $u['products'], $b['cfg'], $b['data'])['plans']), count($u['plans']), 'PX05 the feed: every plan');
    });
}];
