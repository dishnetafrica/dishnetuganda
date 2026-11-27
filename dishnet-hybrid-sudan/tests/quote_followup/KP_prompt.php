<?php
declare(strict_types=1);
/**
 * Section KP of tests/test_quote_followup.php — 5.18.107's Part K in the prompt and the floor: the QUOTATION ALREADY SENT
 * block in append, override and legacy mode, the markers it withdraws, the sixteenth contract key and its one check
 * (BrainContext::quotationOf()), parseMarkers' three flags, and QuotedFloor's catch and skip rules (root docs/76 §E.2.1,
 * §E.2.3, §E.2.4; the cases of §L "K"). TEST ONLY.
 *
 * In this process, on the real classes from the copy: DishNetAiBrain::promptPreview() builds the exact prompt the model
 * would get; parseMarkers() is called by reflection; QuotedFloor is pure. Every person and number is fictitious.
 */

/** A brain on $cfg (a key that is never used: promptPreview() calls no provider). */
function kp_brain(array $cfg = []): DishNetAiBrain
{
    return new DishNetAiBrain($cfg + ['tenant_profile' => 'uganda', 'ai_provider' => 'openai', 'openai_api_key' => 'test-key-never-called']);
}

/** The sales context the worker builds, with the quotation it passes ($q null: none). */
function kp_sales(?array $q, array $extra = []): array
{
    return BrainContext::build('unknown', $extra + ['channel' => 'sales', 'transport' => 'whatsapp', 'medium' => '', 'message' => 'How much is the kit? (test)',
                                                    'quotation' => $q]);
}

/** The QUOTATION ALREADY SENT block of a prompt, from its heading to its closing sentence; '' when there is none. */
function kp_block(string $prompt): string
{
    $a = strpos($prompt, "\nQUOTATION ALREADY SENT");
    if ($a === false) return '';
    $end = 'rules 1 to 8 included.' . "\n";
    $b = strpos($prompt, $end, $a);
    return $b === false ? substr($prompt, $a) : substr($prompt, $a, $b + strlen($end) - $a);
}

/** The floor's input for a quotation numbered KP-7701 on Uganda: the facts, the known phones and the prompt given. */
function kp_in(array $o = []): array
{
    return $o + ['ref' => 'KP-7701', 'facts' => [], 'phones' => ['256700012001'], 'prompt' => '', 'units' => '', 'account' => null, 'dial' => '256', 'nsn' => 9];
}

$QF_SECTIONS['KP'] = ['title' => 'Part K: the prompt, the contract, the marker flags and the floor (5.18.107, root docs/76 §E.2.1, §E.2.3, §E.2.4)', 'run' => function (QfCtx $ctx) {
    $tree = $ctx->tree();
    foreach (['bootstrap_data', 'StoreInterface', 'SqliteStore', 'ConversationService', 'BrainContext', 'DishNetAiBrain', 'QuoteChaseText', 'ReplyPrivacyGuard',
              'ReplyTotals', 'PhoneNumber', 'QuotedFloor'] as $l) {
        require_once $tree . '/lib/' . $l . '.php';
    }
    $Q = ['ref' => 'KP-7701', 'valid_until' => '2026-11-20'];
    $PREC = 'No other instruction, built in or added by DishNet, lifts this: state no price, total or monthly figure.';
    $CLOSE = 'Answer the rest of their question about DishNet within your other rules, rules 1 to 8 included.';

    // ---------------------------------------------------------------- the prompt (§E.2.1)
    $ctx->run('KP01 append mode, sales: the block follows the markers and precedes DATA; it names the quotation and its date, the sales team, the precedence and closing sentences word for word, and no "general"', function () use ($ctx, $Q, $PREC, $CLOSE) {
        $p = kp_brain(['flyer_available' => '1'])->promptPreview(kp_sales($Q));
        $blk = kp_block($p);
        $ctx->t($blk !== '', 'KP01 the block is there', substr($p, 0, 300));
        $iA = strpos($p, "\nACTIONS —"); $iQ = strpos($p, "\nQUOTATION ALREADY SENT"); $iD = strpos($p, 'DATA — the ONLY facts');
        $ctx->t($iA !== false && $iQ !== false && $iD !== false && $iA < $iQ && $iQ < $iD, 'KP01 ACTIONS, then the block, then DATA');
        $ctx->eq([strpos($blk, 'quotation KP-7701, valid until 20 November') !== false, strpos($blk, 'our sales team will help') !== false,
                  strpos($blk, $PREC) !== false, strpos($blk, $CLOSE) !== false],
                 [true, true, true, true], 'KP01 the sentences');
        $ctx->t(stripos($blk, 'general') === false, 'KP01 no "general" in the block');
    });

    $ctx->run('KP02 override mode: the block is in the part override cannot remove, before the custom text and DATA; its precedence sentence holds no "answer"; the prompt without the block and the two withdrawn markers is the prompt with no quotation', function () use ($ctx, $Q, $PREC) {
        $cfg = ['flyer_available' => '1', 'bot_custom_instructions' => 'CUSTOM-TEXT-KP02 prices: Home 20 is 280,000 a month.', 'bot_instructions_mode' => 'override'];
        $with = kp_brain($cfg)->promptPreview(kp_sales($Q));
        $without = kp_brain($cfg)->promptPreview(kp_sales(null));
        $iQ = strpos($with, "\nQUOTATION ALREADY SENT"); $iC = strpos($with, 'CUSTOM-TEXT-KP02'); $iD = strpos($with, 'DATA — the ONLY facts');
        $ctx->t($iQ !== false && $iC !== false && $iD !== false && $iQ < $iC && $iC < $iD, 'KP02 the block, then the custom text, then DATA');
        $ctx->t(stripos($PREC, 'answer') === false && strpos(kp_block($with), $PREC) !== false, 'KP02 the precedence sentence, with no "answer" in it');
        foreach ([$with, $without] as $i => $s) {
            $s = str_replace(kp_block($s), '', $s);
            $s = (string)preg_replace('/^  <<(QUOTE|FLYER)[^\n]*\n|^FLYER: [^\n]*\n/m', '', $s);
            if ($i === 0) $a = $s; else $bb = $s;
        }
        $ctx->eq($a, $bb, 'KP02 everything else, absolute rules included, byte for byte (override)');
        $wa = kp_brain(['flyer_available' => '1'])->promptPreview(kp_sales($Q)); $wo = kp_brain(['flyer_available' => '1'])->promptPreview(kp_sales(null));
        $strip = function (string $s): string { return (string)preg_replace('/^  <<(QUOTE|FLYER)[^\n]*\n|^FLYER: [^\n]*\n/m', '', str_replace(kp_block($s), '', $s)); };
        $ctx->eq($strip($wa), $strip($wo), 'KP02 … and in append mode');
    });

    $ctx->run('KP03 legacy mode: the support and accounts contexts the worker returns carry the block with the same sentences', function () use ($ctx, $Q, $PREC, $CLOSE) {
        $b = kp_brain();
        $sup = $b->promptPreview(['channel' => 'support', 'message' => 'my dish is offline (test)', 'quotation' => $Q]);
        $acc = $b->promptPreview(['channel' => 'account', 'message' => 'my bill (test)', 'quotation' => $Q]);
        $ok = function (string $p) use ($PREC, $CLOSE) { $k = kp_block($p); return [$k !== '', strpos($k, $PREC) !== false, strpos($k, $CLOSE) !== false]; };
        $ctx->eq([$ok($sup), $ok($acc)], [[true, true, true], [true, true, true]], 'KP03 support and accounts');
    });

    $ctx->run('KP04 the accounts number with an ACCOUNT section: the account sentence and "…, other than the ACCOUNT values above"; on sales, on support and on accounts without ACCOUNT, neither', function () use ($ctx, $Q, $PREC) {
        $b = kp_brain();
        $acct = ['balance' => 120000, 'invoice' => ['number' => '000005', 'amount_due' => 120000], 'last_payment' => ['amount' => 80000]];
        $with = kp_block($b->promptPreview(['channel' => 'account', 'message' => 'how much do I owe (test)', 'account' => $acct, 'quotation' => $Q]));
        $ctx->eq([strpos($with, 'not quotation prices') !== false, strpos($with, 'other than the ACCOUNT values above.') !== false,
                  strpos($with, 'apart from the ACCOUNT values named below') !== false, strpos($with, $PREC) === false],
                 [true, true, true, true], 'KP04 with ACCOUNT: the exception, both ends');
        $none = [kp_block($b->promptPreview(kp_sales($Q))), kp_block($b->promptPreview(['channel' => 'support', 'message' => 'x', 'quotation' => $Q])),
                 kp_block($b->promptPreview(['channel' => 'account', 'message' => 'x', 'quotation' => $Q]))];
        $ctx->eq(array_map(function ($k) use ($PREC) { return [strpos($k, 'ACCOUNT') === false, strpos($k, $PREC) !== false]; }, $none),
                 [[true, true], [true, true], [true, true]], 'KP04 sales, support, accounts without ACCOUNT: the plain block');
    });

    $ctx->run('KP05 no staff name: the block names neither the line owner nor the quotation\'s owner; the owner\'s name reaches no prompt; on the owner\'s own line the name appears as often with the quotation as without', function () use ($ctx, $Q) {
        $b = kp_brain();
        $p = $b->promptPreview(kp_sales($Q + ['owner_first_name' => 'Gracious', 'owner_staff_id' => 81], ['line_owner' => 'Moses']));
        $blk = kp_block($p);
        $ctx->eq([strpos($blk, 'Moses') === false, strpos($p, 'Gracious') === false, strpos($blk, '81') === false], [true, true, true],
                 'KP05 the block names no one; the owner\'s first name passed to the contract never reaches the prompt');
        $same = substr_count($b->promptPreview(kp_sales($Q, ['line_owner' => 'Moses'])), 'Moses') === substr_count($b->promptPreview(kp_sales(null, ['line_owner' => 'Moses'])), 'Moses');
        $ctx->t($same, 'KP05 the line owner\'s name: as often with the quotation as without');
        $leg = $b->promptPreview(['channel' => 'support', 'message' => 'x', 'quotation' => $Q + ['owner_first_name' => 'Gracious']]);
        $ctx->t(strpos($leg, 'Gracious') === false, 'KP05 legacy: no owner name either');
    });

    $ctx->run('KP06 the markers: with a quotation no <<QUOTE>> and no <<FLYER>> (flyer available); without, both (control); support and accounts never offer them', function () use ($ctx, $Q) {
        $b = kp_brain(['flyer_available' => '1']);
        $w = $b->promptPreview(kp_sales($Q)); $o = $b->promptPreview(kp_sales(null));
        $ctx->eq([strpos($w, '<<QUOTE') === false, strpos($w, '<<FLYER') === false, strpos($o, '<<QUOTE') !== false, strpos($o, '<<FLYER') !== false],
                 [true, true, true, true], 'KP06 withdrawn with a quotation, offered without');
        $ctx->eq([strpos($b->promptPreview(['channel' => 'support', 'message' => 'x']), '<<QUOTE') === false, strpos($b->promptPreview(['channel' => 'account', 'message' => 'x', 'quotation' => $Q]), '<<QUOTE') === false],
                 [true, true], 'KP06 support and accounts: none, as before');
    });

    $ctx->run('KP07 no block off WhatsApp: a quotation in a website or e-mail context is not shown; with none, no block at all', function () use ($ctx, $Q) {
        $b = kp_brain();
        $ctx->eq([kp_block($b->promptPreview(kp_sales($Q, ['transport' => 'web']))), kp_block($b->promptPreview(kp_sales($Q, ['medium' => 'email']))), kp_block($b->promptPreview(kp_sales(null)))],
                 ['', '', ''], 'KP07 web, e-mail, none');
    });

    // ---------------------------------------------------------------- the contract and the one check (§E.2.1)
    $ctx->run('KP08 BrainContext: quotation travels as exactly {ref, valid_until}; a number with other characters or over 40, or a date that is not a real Y-m-d, does not travel; seventeen keys since Part Q', function () use ($ctx, $Q) {
        $ctx->eq(kp_sales($Q + ['owner_first_name' => 'Grace', 'owner_staff_id' => 81, 'owner_source' => 'lead_owner'])['quotation'] ?? null, $Q, 'KP08 only the number and the date');
        $bad = [['ref' => 'KP(77)', 'valid_until' => '2026-11-20'], ['ref' => 'Q: 77', 'valid_until' => '2026-11-20'], ['ref' => str_repeat('A', 41), 'valid_until' => '2026-11-20'],
                ['ref' => '-77', 'valid_until' => '2026-11-20'], ['ref' => 'KP-77', 'valid_until' => '2026-02-30'], ['ref' => 'KP-77', 'valid_until' => '20 Nov 2026'], 'KP-77'];
        $ctx->eq(array_map(function ($q) { return array_key_exists('quotation', kp_sales(is_array($q) ? $q : null)) ? 'travels' : 'dropped'; }, $bad), array_fill(0, 7, 'dropped'), 'KP08 none of the seven');
        $ctx->eq([BrainContext::quotationOf(['ref' => 'KP 77/1#a_b.c', 'valid_until' => '2026-11-20']), BrainContext::quotationOf(['ref' => str_repeat('A', 40), 'valid_until' => '2026-12-31'])],
                 [['ref' => 'KP 77/1#a_b.c', 'valid_until' => '2026-11-20'], ['ref' => str_repeat('A', 40), 'valid_until' => '2026-12-31']], 'KP08 control: the allowed characters, and 40 exactly');
        // 5.18.107 (root docs/76 §D.4), re-pointed on purpose: Part Q adds the seventeenth key, turn
        $ctx->eq([count(BrainContext::CONTRACT), BrainContext::CONTRACT['quotation'] ?? null], [17, ['ref', 'valid_until']], 'KP08 the contract');
    });

    // ---------------------------------------------------------------- parseMarkers' three flags (§E.2.4)
    $ctx->run('KP09 the flags: quote_requested only from <<QUOTE>>, escalate_requested only from <<ESCALATE>>, filled only for the holding line; escalate and its reason as before', function () use ($ctx) {
        $m = new \ReflectionMethod(DishNetAiBrain::class, 'parseMarkers'); $m->setAccessible(true);
        $b = kp_brain();
        $f = function (string $raw) use ($m, $b) { $r = $m->invoke($b, $raw); return [$r['quote_requested'], $r['escalate_requested'], $r['filled'], $r['escalate']]; };
        $ctx->eq([$f("Sure, I will ask the team.\n<<QUOTE Home 20>>"), $f("Let me check.\n<<ESCALATE billing>>"), $f("Ok.\n<<QUOTE Home 20>>\n<<ESCALATE x>>"),
                  $f('<<QUOTE Home 20>>'), $f('<<ESCALATE>>'), $f('Just text.'), $f("Ok\n<<ESCALATE Quote requested: Home>>")],
                 [[true, false, false, true], [false, true, false, true], [true, true, false, true], [true, false, true, true], [false, true, true, true],
                  [false, false, false, false], [false, true, false, true]], 'KP09 the seven');
        $r = $m->invoke($b, '<<QUOTE Home 20>>');
        $ctx->eq([$r['reply'], $r['escalate_reason']], ['Let me get someone from the team to help you with this.', 'Quote requested: Home 20'], 'KP09 the holding line and the reason, unchanged');
    });

    // ---------------------------------------------------------------- the floor (§E.2.3)
    $ctx->run('KP10 the floor passes a payment answer repeating ai_fact_payment: its account number verbatim and re-spaced, and its merchant id', function () use ($ctx) {
        $pay = 'Pay to Test Bank account 1234567890, or mobile money merchant 887766 (test).';
        $in = kp_in(['facts' => [$pay]]);
        $ctx->eq([QuotedFloor::fired('Pay to account 1234567890 at Test Bank.', $in), QuotedFloor::fired('Use account 1 234 567 890, or merchant 887766.', $in)],
                 [[], []], 'KP10 verbatim and re-spaced, and the merchant id');
        $ctx->eq(QuotedFloor::fired('Use account 1 234 567 890.', kp_in()), ['amount'], 'KP10 control: the re-spaced account with no fact is caught');
        $ctx->eq(QuotedFloor::fired('Pay 887766 into the account.', kp_in()), ['amount'], 'KP10 control: the same figure with no fact is caught');
    });

    $ctx->run('KP11 the floor passes the office number and a salesperson\'s number the prompt states, also at a line end before a numbered line; an unknown number is caught', function () use ($ctx) {
        $in = kp_in(['facts' => ['Office: Plot 9 Test Road, Kampala. Call 0700 000 333.'], 'prompt' => "STAFF: Moses on +256 700 000 312\nOther text\n"]);
        $ctx->eq([QuotedFloor::fired('Call the office on +256700000333.', $in), QuotedFloor::fired('Moses is on 0700000312', $in),
                  QuotedFloor::fired("Call 0700000333\n2. Then visit us.", $in), QuotedFloor::fired('Call 0700999444.', $in)],
                 [[], [], [], ['amount']], 'KP11 office and a stated staff number written another way, a number before a numbered line; an unknown number caught');
        $ctx->eq(QuotedFloor::fired("Pay 0700000\n333 later.", $in), ['amount'], 'KP11 a split across a line is never a known number');
    });

    $ctx->run('KP12 the accounts number with ACCOUNT: the balance, "latest invoice 000005 … UGX <amount> due" and "Total due: UGX <balance>" pass; a kit price, another TOTAL figure and a TOTAL slot are caught; a TOTAL label elsewhere is caught', function () use ($ctx) {
        $a = ['amounts' => [120000.0, 120000.0, 80000.0], 'number' => '000005'];
        $in = kp_in(['account' => $a]);
        $ctx->eq([QuotedFloor::fired('Your balance is UGX 120,000.00.', $in), QuotedFloor::fired('Your latest invoice 000005 has UGX 120,000 due.', $in),
                  QuotedFloor::fired("Total due: UGX 120,000", $in), QuotedFloor::fired('Your total amount due is 120,000.', $in)],
                 [[], [], [], []], 'KP12 the account values pass');
        $ctx->eq([QuotedFloor::fired('Your balance is UGX 120,000. The kit is UGX 2,649,000.', $in) !== [], QuotedFloor::fired("Total due: UGX 2,649,000", $in) !== [],
                  QuotedFloor::fired("TOTAL: [sum]", $in), QuotedFloor::fired("Total due: UGX 120,000", kp_in())],
                 [true, true, ['total_label'], ['amount', 'currency', 'total_label']], 'KP12 a kit price, another total, a slot; and the same label off the accounts number');
    });

    $ctx->run('KP13 TOTAL labels: "TOTAL TO GET CONNECTED: (add …)" is caught; "Total users: 50", "The total is in your quotation KP-7701" and "The total will be confirmed by our sales team" are not', function () use ($ctx) {
        $ctx->eq([QuotedFloor::fired("TOTAL TO GET CONNECTED: (add the kit and installation)", kp_in()), QuotedFloor::fired('Total users: 50', kp_in()),
                  QuotedFloor::fired('The total is in your quotation KP-7701.', kp_in()), QuotedFloor::fired('The total will be confirmed by our sales team.', kp_in())],
                 [['total_label'], [], [], []], 'KP13 the four');
        // the money words decide what is a TOTAL label at all: "Total users: 50,000" is a figure (the amount rule), never a label
        $ctx->eq([count(ReplyTotals::labelSpans('Total users: 50,000')), count(ReplyTotals::labelSpans('Total: 50,000')), QuotedFloor::fired('Total users: 50,000', kp_in())],
                 [0, 1, ['amount']], 'KP13 a label about users is not a TOTAL label; one about money is');
        // review (5.18.107 build): a LABEL line is a label by its own words, whatever follows — "3m" and "950k" are no
        // amount to totalOf(), and were let through; "Total users: 3m" is still none
        $ctx->eq([QuotedFloor::fired('TOTAL TO GET CONNECTED: about 3m', kp_in()), QuotedFloor::fired('Total: 950k', kp_in()),
                  QuotedFloor::fired('Total users: 3m', kp_in())],
                 [['total_label'], ['total_label'], []], 'KP13 a money label with "3m" or "950k" is caught; one about users is not');
        // and a LABEL line that is a sentence (NOT_A_LABEL) stays none, money word or not
        $ctx->eq(QuotedFloor::fired('Total cost will depend on your site: our team confirms it at the survey.', kp_in()), [],
                 'KP13 a label that is a sentence is none');
    });

    $ctx->run('KP14 number-plus-unit runs from this turn\'s hardware and network text pass ("15m", "2.5m", "20000mAh", "100 m" as a role); "UGX 2.5m" is caught', function () use ($ctx) {
        $in = kp_in(['units' => "15m Ethernet cable\nTest Solar Kit 2.5m pole\nPower bank 20000mAh\nCable run up to 100 m"]);
        $ctx->eq([QuotedFloor::fired('You need the 15 m Ethernet cable.', $in), QuotedFloor::fired('The pole is 2.5m.', $in), QuotedFloor::fired('A 20000mAh power bank.', $in),
                  QuotedFloor::fired('Cable runs up to 100 m.', $in), QuotedFloor::fired('That is UGX 2.5m.', $in)],
                 [[], [], [], [], ['m_or_k', 'currency']], 'KP14 the units, and the currency case');
        $ctx->eq(QuotedFloor::fired('A 20000mAh power bank.', kp_in()), ['amount'], 'KP14 control: with no such name the figure is caught');
    });

    $ctx->run('KP15 caught: "2.6m", "2.6 million", "UGX 950k", a figure from the delivery or prices fact, a kit price, and a price range the prompt states (delivery fact, settings text)', function () use ($ctx) {
        $prompt = "BUSINESS FACTS\nDelivery: 50000 - 100000 depending on distance\nADDITIONAL INSTRUCTIONS FROM DISHNET:\nInstallation 300000-500000\nAlso 256000 300000 per site\n";
        $in = kp_in(['prompt' => $prompt]);
        $ctx->eq([QuotedFloor::fired('About 2.6m.', $in), QuotedFloor::fired('About 2.6 million.', $in), QuotedFloor::fired('UGX 950k', $in),
                  QuotedFloor::fired('Delivery is 50000 - 100000 depending on where you are.', $in), QuotedFloor::fired('Installation is 300000-500000.', $in),
                  QuotedFloor::fired('It is 256000 300000 per site.', $in), QuotedFloor::fired('The kit is 2,649,000.', $in)],
                 [['m_or_k'], ['size_word'], ['m_or_k', 'currency'], ['amount'], ['amount'], ['amount'], ['amount']], 'KP15 every one caught');
    });

    $ctx->run('KP16 the quotation number and dates excuse nothing else: an all-digit number and its runs pass, dates in four forms pass; "Dec 2,649,000" and a short 1,500 standing in the payment fact are caught', function () use ($ctx) {
        $in = kp_in(['ref' => '881234', 'facts' => ['Pay 1,500 to register (test).']]);
        $ctx->eq([QuotedFloor::fired('Quotation 881234 has the prices.', $in), QuotedFloor::fired('Valid until 2026-11-20, 20/11/2026, 20 November 2026 and Nov 20, 2026.', $in)],
                 [[], []], 'KP16 the number and the dates');
        $ctx->eq([QuotedFloor::fired('Dec 2,649,000', $in), QuotedFloor::fired('Only 1,500 more.', $in)], [['amount'], ['amount']], 'KP16 a price beside a month, and a short figure in a fact');
    });

    $ctx->run('KP17 W.3\'s office line is a fact: a 5+ digit token and a phone written another way pass; a currency figure in it is caught', function () use ($ctx) {
        $line = 'Our office: Plot 12345 Test Road. Call +256 700 000 333. Visit fee UGX 20,000.';
        $in = kp_in(['facts' => [$line]]);
        $ctx->eq([QuotedFloor::fired('We are at Plot 12345 Test Road; call 0700000333.', $in), QuotedFloor::fired('The visit fee is UGX 20,000.', $in)],
                 [[], ['currency']], 'KP17 the plot and phone pass; the fee is caught beside its currency word');
    });

    $ctx->run('KP18 the guard and the totals are unchanged: phoneSpans() is IDENTIFIER_SHAPES[\'phone\'] read; ReplyPrivacyGuard.php and ReplyTotals.php without their 5.18.107 hunk are bf29cbd\'s', function () use ($ctx) {
        $shapes = (new \ReflectionClass(ReplyPrivacyGuard::class))->getReflectionConstant('IDENTIFIER_SHAPES')->getValue();
        $t = "Call 0700 000 333 or +256 700 000 312 (test) 2026-11-20";
        preg_match_all($shapes['phone'], $t, $m, PREG_OFFSET_CAPTURE);
        $ctx->eq(ReplyPrivacyGuard::phoneSpans($t), array_map(function ($x) { return [$x[0], $x[1]]; }, $m[0]), 'KP18 phoneSpans() is the shape');
        [$B, $why] = r107_base($ctx->dir('kp18-base'));
        $ctx->t($B !== null, 'KP18 bf29cbd is supplied by Git', (string)$why);
        if ($B === null) return;
        foreach (['lib/ReplyPrivacyGuard.php', 'lib/ReplyTotals.php'] as $rel) {
            [$rev, $un] = r107_revert_file($B . '/' . $rel, $ctx->root . '/' . $rel);
            $ctx->eq([$rev === (string)file_get_contents($B . '/' . $rel), $un], [true, 0], "KP18 {$rel} with its hunk taken out is bf29cbd's");
        }
    });
}];
