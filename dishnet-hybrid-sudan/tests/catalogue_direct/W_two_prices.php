<?php
declare(strict_types=1);
/**
 * Section W — 5.18.107 (root docs/76 §W.6; §L W.6): a warning when a plan has two prices in uCRM. A plan refused as
 * price_differs (its service plan and its product of the same name disagree) is listed in a warning box above the switch on
 * the uCRM catalogue screen, with both prices; the KYC form's admin hint gains one line. A plan refused for any other reason
 * is not in the box. No extra uCRM request (counted against the fake); a last-good read shows its age; with the gate closed
 * there is no box. Every name and figure is fictitious. TEST ONLY.
 */
require_once dirname(__DIR__) . '/quote_from_ucrm/l_lib.php';
require_once __DIR__ . '/g_lib.php';

const CDW_HINT = 'A plan has two different prices in uCRM, so it is not offered here — see the uCRM catalogue.';

/** The warning box's inner HTML ('' when there is none). */
function cdw_box(string $html): string
{
    return preg_match('#<div id="ucrm-two-prices"[^>]*>(.*?)</div>#s', $html, $m) ? $m[1] : '';
}

$CD_SECTIONS['W'] = ['title' => 'W.6: a plan with two prices in uCRM — the catalogue screen\'s warning box and the KYC form\'s hint (5.18.107, root docs/76 §W.6)', 'run' => function (QfuCtx $c) {
    if ($c->fake('kyc') === 0) { $c->t(false, 'W the fake uCRM started'); return; }
    // Business Plus's product priced 350 against its service plan's 300: price_differs. The Lonely Plan has no product.
    $TWO = cd_products([17 => ['price' => 350]]);
    $screen = function (bool $admin = true, array $o = []) use ($c): array {
        $dir = qfu_l_seed($c, $o);
        qfu_l_put($dir, 'ucrm_catalogue', cd_records(false));
        return [$dir, qfu_l_page($c, $dir, 'ucrm_catalogue.php', [], $admin)];
    };

    // ── W1 the box: the price_differs plan with both prices; the other refused plan not in it ───────────────────────
    cd_fake($c, ['products' => $TWO]);
    [, $r] = $screen();
    $box = cdw_box($r['html']);
    $c->t(strpos($r['html'], 'Lonely Plan (TEST)') !== false && strpos($r['html'], 'Service plans not offered (2)') !== false,
        'W1 control: both refused plans are in the screen\'s list below', substr($r['html'], 0, 300));
    $c->eq([substr_count($r['html'], 'id="ucrm-two-prices"'), strpos($box, 'A plan has two different prices in uCRM (1)') !== false,
            strpos($box, 'Business Plus (TEST)') !== false, strpos($box, '350') !== false, strpos($box, '300') !== false, strpos($box, 'Lonely Plan') === false],
        [1, true, true, true, true, true], 'W1 one box: Business Plus with both prices; the Lonely Plan not in it', $box);
    $c->t(strpos($r['html'], 'id="ucrm-two-prices"') < strpos($r['html'], 'The switch:'), 'W1 the box is above the switch card');
    $c->t(strpos($box, '<details') === false && strpos($box, 'ago.') === false, 'W1 not collapsed; a fresh read states no age');

    // ── W2 no extra uCRM request: the same reads with and without a plan to warn about ──────────────────────────────
    cd_fake($c);
    [, $r0] = $screen();
    $c->eq([$r['requests'], $r0['requests'], cdw_box($r0['html'])], [['GET /products', 'GET /service-plans'], ['GET /products', 'GET /service-plans'], ''],
        'W2 the screen\'s one catalogue read — products, then service plans — with the box and without it', json_encode([$r['requests'], $r0['requests']]));

    // ── W3 a last-good read shows its age ────────────────────────────────────────────────────────────────────────────
    cd_fake($c, ['products' => $TWO]);
    [$dir, $rf] = $screen();
    $lg = $dir . '/ucrm_quote_catalogue_last_good.json';
    $j = json_decode((string)@file_get_contents($lg), true);
    $c->t(is_array($j) && cdw_box($rf['html']) !== '', 'W3 control: the fresh draw left a last good copy, and the box');
    if (is_array($j)) { $j['at'] = time() - 7300; file_put_contents($lg, json_encode($j)); }
    cd_fake($c, ['products' => $TWO, 'products_down' => true]);
    $rs = qfu_l_page($c, $dir, 'ucrm_catalogue.php');
    $bs = cdw_box($rs['html']);
    $c->eq([strpos($rs['html'], 'this is the last list read') !== false, strpos($bs, 'Business Plus (TEST)') !== false, strpos($bs, 'From the last list read from uCRM, 2 hour(s) ago.') !== false],
        [true, true, true], 'W3 uCRM down: the stale box says how old the read is', $bs);

    // ── W4 the gate closed: no box, and nothing read ─────────────────────────────────────────────────────────────────
    cd_fake($c, ['products' => $TWO]);
    [, $rc] = $screen(true, ['cfg' => qfu_l_cfg('ug_off')]);
    $c->eq([strpos($rc['html'], 'and that is not in force here') !== false, cdw_box($rc['html']), $rc['requests']], [true, '', []], 'W4 the gate closed: the screen says it does not apply; no box; uCRM not asked');

    // ── W5 the KYC form's admin hint ─────────────────────────────────────────────────────────────────────────────────
    $tree = cd_g_tree($c);
    cd_fake($c, ['products' => $TWO]);
    $a = cd_g_draw($c, ['tree' => $tree, 'records' => cd_records(true), 'admin' => true]);
    $n = cd_g_draw($c, ['tree' => $tree, 'records' => cd_records(true)]);
    cd_fake($c);
    $a0 = cd_g_draw($c, ['tree' => $tree, 'records' => cd_records(true), 'admin' => true]);
    $c->t(strpos($a0['html'], 'not offered on this form') !== false && strpos($a0['html'], 'tab=ucrm_catalogue') !== false,
        'W5 control: with no plan at two prices the admin hint is drawn (the Lonely Plan), and links the screen');
    $c->eq([substr_count($a['html'], CDW_HINT), substr_count($n['html'], CDW_HINT), substr_count($a0['html'], CDW_HINT)], [1, 0, 0],
        'W5 the hint line: the admin with a plan at two prices; never the agent; never with no such plan');
}];
