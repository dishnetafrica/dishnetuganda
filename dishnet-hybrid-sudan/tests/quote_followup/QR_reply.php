<?php
declare(strict_types=1);
/**
 * Section QR of tests/test_quote_followup.php — 5.18.107's Part Q in the WhatsApp reply path (root docs/76 §D.2, §D.4,
 * §D.6; the worker cases of §L "Q"): the rows kept beside the context, the offer flag set once before the channel branch,
 * the block placed by the real buildContext() → guardReply(), the refusal at reply time, Part K beside it, the guard's own
 * list of the block's figures, and South Sudan untouched. TEST ONLY.
 *
 * The real worker runs in this process on the copy (section FX's harness). Its model is the real brain with only the
 * provider call replaced (section KR's), and its tools are the real DishNetTools with only getProducts() answering a
 * fictitious price list (section Q's rows) — so the context, the prompt, the markers and the guard are all the real ones.
 * Every person, number and price is fictitious: the customers are 2567000140xx.
 */

/**
 * One run of the real worker on book $b: every queued event answered by the next of $raws (the text the model wrote,
 * markers and all), its price list $rows (null: the lookup fails). $before runs inside the model call, before the answer
 * is parsed. [summary, output, the contexts it was given, the prompts it built, getProducts() calls].
 */
function qr_work(QfCtx $ctx, array $b, array $cfg, array $raws, ?array $rows, ?callable $before = null): array
{
    qx_boot($ctx);
    putenv('DN_DATA_DIR=' . $b['data']);
    $out = '';
    try {
        $w = new AiReplyWorker($b['store'], $cfg, 30, 10);
        $brain = new class($cfg) extends DishNetAiBrain {
            public $raws = [];
            public $seen = [];
            public $prompts = [];
            public $before = null;
            public function isConfigured(): bool { return true; }
            public function reply(array $context): array
            {
                $this->seen[] = $context;
                $raw = (string)(array_shift($this->raws) ?? '');
                if ($this->before !== null) ($this->before)();
                $go = \Closure::bind(function () use ($context, $raw) {
                    $this->lastSystemPrompt = $this->buildSystemPrompt($context);
                    if (trim($raw) === '') return $this->handover('AI returned nothing');
                    return $this->parseMarkers($raw);
                }, $this, DishNetAiBrain::class);
                $r = $go();
                $this->prompts[] = $this->lastSystemPrompt();
                return $r;
            }
            public function getLastUsage(): array { return []; }
        };
        $brain->raws = $raws;
        $brain->before = $before;
        $tools = new class($b['store'], $cfg, $ctx->tree()) extends DishNetTools {
            public $rows = null;
            public $calls = 0;
            public function getProducts(int $limit = 200): array
            {
                $this->calls++;
                return $this->rows === null ? ['ok' => false, 'data' => null, 'error' => 'test: no price list']
                                            : ['ok' => true, 'data' => $this->rows, 'error' => ''];
            }
        };
        $tools->rows = $rows;
        foreach (['brain' => $brain, 'tools' => $tools] as $prop => $obj) {
            $rp = new \ReflectionProperty(AiReplyWorker::class, $prop);
            $rp->setAccessible(true);
            $rp->setValue($w, $obj);
        }
        ob_start();
        try { $r = $w->run(); } finally { $out = (string)ob_get_clean(); }
    } finally {
        putenv('DN_DATA_DIR');
    }
    return [$r, $out, $brain->seen, $brain->prompts, $tools->calls];
}

/** A Uganda book with Part Q on (and the hardware module, the installation in direct mode), the worker's settings. */
function qr_book(QfCtx $ctx, string $evo, string $tag, array $extra = []): array
{
    $b = qc_book($ctx, $tag, 'direct', $extra + ['evo_api_url' => $evo, 'evo_api_key' => 'fake-key-qr', 'quote_tracking_enabled' => '1']);
    qf_staff($b['pdo'], 81, 'Grace Achieng', true, ['phone' => '0700000318']);
    qf_set_files($b, qx_wcfg($b));
    return $b;
}

/** A customer conversation on $chan with the message $text queued; its id. */
function qr_turn(array $b, string $phone, string $text, string $chan = 'sales'): int
{
    $c = qf_conv($b['pdo'], $phone, $chan);
    kr_in($b, $c, $phone, $text, $chan);
    return $c;
}

/** The texts the fake Evolution sent to $phone. */
function qr_texts(string $evo, string $phone): array
{
    return array_map(function ($c) { return (string)($c['text'] ?? ''); }, qx_calls($evo, 'text', $phone));
}

$QF_SECTIONS['QR'] = ['title' => 'Part Q: the reply path — the kept rows, the flag before the channel branch, the block placed, the refusal, Part K beside it, the guard\'s figures (5.18.107, root docs/76 §D.4, §D.6)', 'run' => function (QfCtx $ctx) {
    qx_boot($ctx);
    $tree = $ctx->tree();
    foreach (['QuoteInPlay', 'QuotedFloor', 'QuotedAlert', 'ConnectionQuote', 'LineOwner', 'StaffDirectory', 'PhoneNumber', 'TenantProfile', 'AlertService', 'DishNetTools'] as $l) require_once $tree . '/lib/' . $l . '.php';
    $evo = qf_fake_evo();
    $ctx->t($evo !== '', 'QR00 control: the fake Evolution answers');
    if ($evo === '') return;
    $ph = function (int $n): string { return '2567000140' . sprintf('%02d', $n); };

    $ctx->run('QR01 the sales number: the prompt offers <<QUOTATION>>; the model\'s sentence goes, then the block, every figure from the rows', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qr_book($ctx, $evo, 'qr01');
        qr_turn($b, $ph(1), 'How much to get connected at home? (test)');
        [, $out, $seen, $prompts] = qr_work($ctx, $b, qx_wcfg($b), ["Here are our two options.\n<<QUOTATION>>"], qc_rows());
        $ctx->eq(qr_texts($evo, $ph(1)), ["Here are our two options.\n\n" . qc_block()], 'QR01 the reply: the sentence, then the block');
        $ctx->eq([strpos($prompts[0] ?? '', '  <<QUOTATION>>  ') !== false, $seen[0]['turn'] ?? null], [true, ['quotation_offer' => true]], 'QR01 the flag reached the contract and the prompt');
        $ctx->t(strpos($out, 'connection quotation placed after the reply') !== false && !preg_match('/\b2567000140/', $out), 'QR01 the log says so, and names no number');
    });

    $ctx->run('QR02 a marker alone, with and without <<ESCALATE>>: the block is the reply and is never bailed; with escalate the hand-over follows', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qr_book($ctx, $evo, 'qr02');
        $c1 = qr_turn($b, $ph(2), 'A quotation please (test)');
        qr_work($ctx, $b, qx_wcfg($b), ['<<QUOTATION>>'], qc_rows());
        $c2 = qr_turn($b, $ph(3), 'A quotation please, and a call (test)');
        qr_work($ctx, $b, qx_wcfg($b), ["<<QUOTATION>>\n<<ESCALATE wants a call>>"], qc_rows());
        $ctx->eq([qr_texts($evo, $ph(2)), kr_handed($b, $c1)], [[qc_block()], false], 'QR02 alone: the block, no hand-over');
        $ctx->eq([qr_texts($evo, $ph(3)), kr_handed($b, $c2)], [[qc_block()], true], 'QR02 with escalate: the block in place of the holding line, then the hand-over');
    });

    $ctx->run('QR03 support with sales on all numbers, through the real buildContext(): the flag reaches the legacy context and its prompt, the block is placed, and $ctx[\'products\'] is the raw list, unchanged', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qr_book($ctx, $evo, 'qr03', ['ai_sales_on_all_numbers' => '1', 'stock_statement' => 'TEST stock line (test)']);
        qr_turn($b, $ph(4), 'What does it cost to get Starlink installed? (test)', 'support');
        $raw = qc_rows(); unset($raw['stock']);   // getProducts() itself carries no stock line; salesCatalogue() adds one
        [, , $seen, $prompts] = qr_work($ctx, $b, qx_wcfg($b), ["Here you are.\n<<QUOTATION>>"], $raw);
        $ctx->eq([$seen[0]['turn'] ?? null, strpos($prompts[0] ?? '', '  <<QUOTATION>>  ') !== false], [['quotation_offer' => true], true], 'QR03 the leaf and the offer on support');
        $ctx->eq($seen[0]['products'] ?? null, $raw, 'QR03 the legacy context\'s products are the raw rows, exactly — salesCatalogue()\'s copy (with its stock line) was never written back');
        $ctx->eq(qr_texts($evo, $ph(4)), ["Here you are.\n\n" . qc_block()], 'QR03 the block on the support number');
        $b2 = qr_book($ctx, $evo, 'qr03b');
        qr_turn($b2, $ph(5), 'What does it cost to get Starlink installed? (test)', 'support');
        [, , $seen2, $prompts2] = qr_work($ctx, $b2, qx_wcfg($b2), ["Let me check.\n<<QUOTATION>>"], qc_rows());
        $ctx->eq([array_key_exists('turn', $seen2[0] ?? []), strpos($prompts2[0] ?? '', '<<QUOTATION>>') === false, qr_texts($evo, $ph(5))],
                 [false, true, ['Let me check.']], 'QR03 control: support without sales on all numbers — no leaf, no offer, the marker dropped');
    });

    $ctx->run('QR04 the builder refuses at reply time (the installation record ended between the context and the reply): the colleague line ends the reply and the turn escalates; no half quotation', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qr_book($ctx, $evo, 'qr04');
        $c = qr_turn($b, $ph(6), 'Price to get connected? (test)');
        $end = function () use ($b) { qc_install($b, 'direct-none'); };
        [, $out] = qr_work($ctx, $b, qx_wcfg($b), ["Here are the options.\n<<QUOTATION>>"], qc_rows(), $end);
        $ctx->eq([qr_texts($evo, $ph(6)), kr_handed($b, $c)], [["Here are the options.\n\n" . ConnectionQuote::COLLEAGUE_LINE], true], 'QR04 the sentence, the colleague line, the hand-over');
        $ctx->t(strpos($out, 'refused at reply time') !== false, 'QR04 the refusal is logged with its reason');
        $b2 = qr_book($ctx, $evo, 'qr04b');
        $c2 = qr_turn($b2, $ph(7), 'Price to get connected? (test)');
        qr_work($ctx, $b2, qx_wcfg($b2), ['<<QUOTATION>>'], qc_rows(), function () use ($b2) { qc_install($b2, 'direct-none'); });
        $ctx->eq([qr_texts($evo, $ph(7)), kr_handed($b2, $c2)], [[ConnectionQuote::COLLEAGUE_LINE], true], 'QR04 a marker alone: the colleague line alone, and the hand-over');
    });

    $ctx->run('QR05 the flag unset: the switch off, an unbuildable catalogue (the builder refuses at the context), no price list — the marker is dropped, nothing is built, and a marker-only reply takes today\'s empty-reply hand-over', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qr_book($ctx, $evo, 'qr05', ['connection_quote_enabled' => '0']);
        $c = qr_turn($b, $ph(8), 'Price? (test)');
        [, $out, , $prompts] = qr_work($ctx, $b, qx_wcfg($b), ['<<QUOTATION>>'], qc_rows());
        $ctx->eq([qr_texts($evo, $ph(8)), kr_handed($b, $c), strpos($prompts[0] ?? '', '<<QUOTATION>>') === false, strpos($out, 'connection quotation') === false],
                 [['Thank you, a colleague will reply shortly (test).'], true, true, true], 'QR05 the switch off: today\'s empty-reply hand-over (its message), no offer, nothing of Part Q logged');
        $b2 = qr_book($ctx, $evo, 'qr05b');
        $c2 = qr_turn($b2, $ph(9), 'Price? (test)');
        $bad = qc_rows(['accessories' => function () { return []; }]);
        [, $out2, $seen2] = qr_work($ctx, $b2, qx_wcfg($b2), ["Our prices.\n<<QUOTATION>>"], $bad);
        $ctx->eq([qr_texts($evo, $ph(9)), array_key_exists('turn', $seen2[0] ?? []), strpos($out2, 'connection quotation not offered — the mount') !== false],
                 [['Our prices.'], false, true], 'QR05 the mounts missing: not offered (the reason logged), the marker dropped, the text alone');
        $b3 = qr_book($ctx, $evo, 'qr05c');
        $c3 = qr_turn($b3, $ph(10), 'Price? (test)');
        [, $out3] = qr_work($ctx, $b3, qx_wcfg($b3), ['<<QUOTATION>>'], null);
        $ctx->eq([qr_texts($evo, $ph(10)), kr_handed($b3, $c3), strpos($out3, 'not offered — no catalogue this turn') !== false], [['Thank you, a colleague will reply shortly (test).'], true, true],
                 'QR05 no price list: not offered, the empty reply handed over');
    });

    $ctx->run('QR06 Part K beside it: a quoted customer\'s turn offers no <<QUOTATION>>; a marker anyway is dropped, the builder never called, and a marker-only turn becomes the quotation pointer with the owner\'s alert; Part K "unknown" offers nothing either', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qr_book($ctx, $evo, 'qr06', ['quoted_no_prices_enabled' => '1']);
        $c = kr_quoted($b, $ph(11), 'QR-601');
        kr_in($b, $c, $ph(11), 'How much again? (test)');
        [, $out, $seen, $prompts] = qr_work($ctx, $b, qx_wcfg($b), ['<<QUOTATION>>'], qc_rows());
        $sent = qr_texts($evo, $ph(11));
        $ctx->eq([array_key_exists('turn', $seen[0] ?? []), strpos($prompts[0] ?? '', '<<QUOTATION>>') === false, count($sent), strpos($sent[0] ?? '', 'QR-601') !== false,
                  strpos($sent[0] ?? '', 'UGX') === false, strpos($out, 'connection quotation') === false],
                 [false, true, 1, true, true, true], 'QR06 no leaf, no offer; the pointer in place of the marker; no figure; the builder never ran');
        $ctx->eq([kr_handed($b, $c), count(kr_texts_to($evo, KR_OWNER)) >= 1], [false, true], 'QR06 not handed over; the owner is told');
        $b2 = qr_book($ctx, $evo, 'qr06b', ['quoted_no_prices_enabled' => '1']);
        $b2['pdo']->exec('DROP TABLE quote_tracker');   // Part K's lookup cannot be read: "unknown" (as KQ11 makes it)
        $b2['pdo']->exec('CREATE TABLE quote_tracker (quote_key TEXT PRIMARY KEY)');
        qr_turn($b2, $ph(12), 'How much? (test)');
        [, $out2, $seen2] = qr_work($ctx, $b2, qx_wcfg($b2), ["Let me see.\n<<QUOTATION>>"], qc_rows());
        $ctx->eq([array_key_exists('turn', $seen2[0] ?? []), qr_texts($evo, $ph(12)), strpos($out2, 'connection quotation') === false],
                 [false, ['Let me see.'], true], 'QR06 "unknown": no leaf, the marker dropped, the builder never ran');
    });

    // 5.18.107 (root docs/76 §D.4 step 2, §E.2.4; review R2): the owner is told on a marker-only turn whatever quoted_reply_text says
    $ctx->run('QR06c a marker-only turn whose quoted_reply_text names no quotation number, no salesperson and no sales team still tells the owner — the refusal is a reason of its own', function () use ($ctx, $evo, $ph) {
        if (!class_exists('QuotedAlert')) require_once $ctx->tree() . '/lib/QuotedAlert.php';
        qf_fake_evo();
        $text = 'Please check the quotation we sent you; we will be in touch (test).';
        $b = qr_book($ctx, $evo, 'qr06c', ['quoted_no_prices_enabled' => '1', 'quoted_reply_text' => $text]);
        $c = kr_quoted($b, $ph(18), 'QR-606');
        kr_in($b, $c, $ph(18), 'How much again? (test)');
        [, $out] = qr_work($ctx, $b, qx_wcfg($b), ['<<QUOTATION>>'], qc_rows());
        $ctx->t(!QuotedAlert::namesSalesTeam($text, 'Grace') && strpos($text, 'QR-606') === false, 'QR06c control: the text holds none of the alert\'s other triggers');
        $ctx->eq([qr_texts($evo, $ph(18)), kr_handed($b, $c), count(kr_texts_to($evo, KR_OWNER))], [[$text], false, 1],
                 'QR06c the owner\'s text in place of the marker; not handed over; one alert to the owner', $out);
    });

    $ctx->run('QR07 one run: a quoted customer\'s turn, then an unquoted one\'s — the marker is offered only on the second', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = qr_book($ctx, $evo, 'qr07', ['quoted_no_prices_enabled' => '1']);
        $c = kr_quoted($b, $ph(13), 'QR-701');
        kr_in($b, $c, $ph(13), 'How much? (test)');
        qr_turn($b, $ph(14), 'How much? (test)');
        [, , $seen, $prompts] = qr_work($ctx, $b, qx_wcfg($b), ['It is in your quotation.', "Here you go.\n<<QUOTATION>>"], qc_rows());
        $ctx->eq([count($prompts), strpos($prompts[0] ?? '', '<<QUOTATION>>') === false, strpos($prompts[1] ?? '', '  <<QUOTATION>>  ') !== false,
                  array_key_exists('turn', $seen[0] ?? []), $seen[1]['turn'] ?? null],
                 [2, true, true, false, ['quotation_offer' => true]], 'QR07 the first turn has no offer, the second has it');
        $ctx->eq(qr_texts($evo, $ph(14)), ["Here you go.\n\n" . qc_block()], 'QR07 and the second customer gets the block');
    });

    $ctx->run('QR08 history: a later turn repeating a block figure passes the guard while the flag holds; an invented total next to it is refused; control: the flag off refuses the same repeat', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $rep = "Yes — the Standard option is UGX 2,400,000 to get connected, UGX 2,689,000 with the first month.";
        $b = qr_book($ctx, $evo, 'qr08');
        qr_turn($b, $ph(15), 'So what was the Standard total again? (test)');
        qr_work($ctx, $b, qx_wcfg($b), [$rep], qc_rows());
        $ctx->eq(qr_texts($evo, $ph(15)), [$rep], 'QR08 the repeat passes');
        qr_turn($b, $ph(16), 'And with two months? (test)');
        qr_work($ctx, $b, qx_wcfg($b), ['With two months it is UGX 2,713,000.'], qc_rows());
        $ctx->eq(qr_texts($evo, $ph(16)), [ReplyPrivacyGuard::SAFE_FALLBACK], 'QR08 an invented total is still refused');
        $b2 = qr_book($ctx, $evo, 'qr08b', ['connection_quote_enabled' => '0']);
        qr_turn($b2, $ph(17), 'So what was the Standard total again? (test)');
        qr_work($ctx, $b2, qx_wcfg($b2), [$rep], qc_rows());
        $ctx->eq(qr_texts($evo, $ph(17)), [ReplyPrivacyGuard::SAFE_FALLBACK], 'QR08 control: with the flag off, the total with the first month is refused as before');
    });

    $ctx->run('QR09 the guard\'s list: permittedAmounts() adds exactly the figures it is given; the default parameter adds nothing', function () use ($ctx) {
        $base = AiReplyWorker::permittedAmounts(['products' => qc_rows()], '', ['ai_hardware_expert' => '1']);
        $with = AiReplyWorker::permittedAmounts(['products' => qc_rows()], '', ['ai_hardware_expert' => '1'], ['2689000', 'x9', '1729000']);
        $ctx->eq([in_array('2689000', $base, true), in_array('2689000', $with, true), in_array('2689000.00', $with, true), in_array('x9', $with, true),
                  count($with) - count($base)],
                 [false, true, true, false, 4], 'QR09 two figures (each with its .00 form) are added; a non-figure never is');
    });

    $ctx->run('QR10 South Sudan: the switch and everything else on, the worker never sets the leaf and the prompt never offers the marker', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = $ctx->book(['connection_quote_enabled' => '1', 'ai_hardware_expert' => '1', 'ai_sales_on_all_numbers' => '1', 'evo_api_url' => $evo,
                         'evo_api_key' => 'fake-key-qr', 'tenant_profile' => 'south-sudan', 'timezone' => implode('/', ['Africa', 'Juba'])], 'qr10');
        qc_install($b, 'direct');
        qf_set_files($b, qx_wcfg($b));
        qr_turn($b, '211912000001', 'How much? (test)');
        [, $out, $seen, $prompts] = qr_work($ctx, $b, qx_wcfg($b), ["Prices.\n<<QUOTATION>>"], qc_rows());
        $ctx->eq([count($seen), array_key_exists('turn', $seen[0] ?? []), strpos($prompts[0] ?? '', '<<QUOTATION>>') === false, strpos($out, 'connection quotation') === false],
                 [1, false, true, true], 'QR10 asked once; no leaf, no offer, nothing of Part Q logged');
    });
}];
