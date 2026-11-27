<?php
declare(strict_types=1);
/**
 * Section KR of tests/test_quote_followup.php — 5.18.107's Part K in the reply path: the AI reply worker's one lookup, the
 * step after the guard (no flyer, photo or document; <<QUOTE>> no longer hands over; the holding line; the floor), the
 * alert to the quotation's owner, its four triggers, and its routing beside the hand-over alert (root docs/76 §E.1,
 * §E.2.2-§E.2.5, §E.4; the cases of §L "K"). TEST ONLY.
 *
 * The real worker runs in this process on the copy (section FX's harness), its model replaced by a brain that builds the
 * real prompt and parses a scripted answer with the real parseMarkers() — so the markers, the flags and the holding line
 * are the brain's own. Alerts and replies reach the fake Evolution, whose calls are counted per number.
 *
 * Every person and number is fictitious: the customers are 2567000130xx, the central alert number 256700000999, the
 * quotation owner Grace on 0700000318.
 */

const KR_CENTRAL = '256700000999';
const KR_OWNER   = '256700000318';

/**
 * One run of the real worker on book $b, its model answering $raw (the text the model wrote, markers and all; '' is no
 * answer). The brain is the real one, with only the provider call replaced. [summary, output, the context it was given].
 */
function kr_work(QfCtx $ctx, array $b, array $cfg, string $raw): array
{
    qx_boot($ctx);
    putenv('DN_DATA_DIR=' . $b['data']);
    $out = '';
    try {
        $w = new AiReplyWorker($b['store'], $cfg, 30, 10);
        $brain = new class($cfg) extends DishNetAiBrain {
            public $raw = '';
            public $seen = null;
            public function isConfigured(): bool { return true; }
            public function reply(array $context): array
            {
                $this->seen = $context;
                $raw = $this->raw;
                $go = \Closure::bind(function () use ($context, $raw) {
                    if ($this->asksForHuman(trim((string)($context['message'] ?? '')))) return null;
                    $this->lastSystemPrompt = $this->buildSystemPrompt($context);
                    if (trim($raw) === '') return $this->handover('AI returned nothing');
                    return $this->parseMarkers($raw);
                }, $this, DishNetAiBrain::class);
                $r = $go();
                return $r ?? parent::reply($context);
            }
            public function getLastUsage(): array { return []; }
        };
        $brain->raw = $raw;
        $rp = new \ReflectionProperty(AiReplyWorker::class, 'brain');
        $rp->setAccessible(true);
        $rp->setValue($w, $brain);
        ob_start();
        try { $r = $w->run(); } finally { $out = (string)ob_get_clean(); }
    } finally {
        putenv('DN_DATA_DIR');
    }
    return [$r, $out, $brain->seen, $brain->lastSystemPrompt()];
}

/** A Uganda book with Part K on, the worker's settings, Grace (owner of the quotations) with her phone. */
function kr_book(QfCtx $ctx, string $evo, string $tag, array $extra = []): array
{
    $b = $ctx->book($extra + ['evo_api_url' => $evo, 'evo_api_key' => 'fake-key-kr', 'quoted_no_prices_enabled' => '1', 'ai_lead_capture' => '1',
                              'quote_tracking_enabled' => '1'] + QF_UG, $tag);
    qf_staff($b['pdo'], 81, 'Grace Achieng', true, ['phone' => '0700000318']);
    qf_set_files($b, qx_wcfg($b));
    return $b;
}

/** A customer conversation on $chan with a live quotation (owned by $owner, source $source; valid five days on). Its id. */
function kr_quoted(array $b, string $phone, string $ref, ?int $owner = 81, string $source = 'lead_owner', string $chan = 'sales', string $until = ''): int
{
    $p = $b['pdo'];
    $c = qf_conv($p, $phone, $chan);
    qf_track_row($p, $ref, $phone, $c, ['sent_at' => gmdate('Y-m-d H:i:s', time() - 3 * 86400), 'valid_until' => $until !== '' ? $until : kq_day(5)]);
    $p->prepare('UPDATE quote_tracker SET owner_staff_id = ?, owner_source = ? WHERE quote_key = ?')->execute([$owner, $source, 'ref:' . $ref]);
    return $c;
}

/** The customer's message, queued as the webhook queues one. */
function kr_in(array $b, int $conv, string $phone, string $text, string $chan = 'sales'): void
{
    qx_inbound($b, $conv, $phone, $text, gmdate('Y-m-d H:i:s', time() - 5), $chan);
}

/** What the fake Evolution sent: texts to the customer, the owner and the central number; images and documents to the customer. */
function kr_sent(string $evo, string $phone): array
{
    $texts = array_map(function ($c) { return (string)($c['text'] ?? ''); }, qx_calls($evo, 'text', $phone));
    return ['customer' => $texts, 'owner' => count(kr_texts_to($evo, KR_OWNER)), 'central' => count(kr_texts_to($evo, KR_CENTRAL)),
            'media' => count(qx_calls($evo, 'media', $phone))];
}

/** Was the conversation handed to a person (a wa.escalation event)? */
function kr_handed(array $b, int $conv): bool
{
    return count(nx_events($b, 'wa.escalation', $conv)) > 0;
}

/** The fake Evolution's texts to the handset $number, however the number was written (its last nine digits). */
function kr_texts_to(string $evo, string $number): array
{
    $nine = substr((string)preg_replace('/\D+/', '', $number), -9);
    $all = (array)(qf_http('GET', $evo . '/__test/state')[1]['text_calls'] ?? []);
    $out = [];
    foreach ($all as $c) {
        if (substr((string)preg_replace('/\D+/', '', (string)($c['number'] ?? '')), -9) === $nine) $out[] = (string)($c['text'] ?? '');
    }
    return $out;
}

/** A LineOwner as LineOwner::of() builds one, for the routing cases. */
function kr_line_owner(int $id, string $first, ?string $phone): LineOwner
{
    $rc = new \ReflectionClass(LineOwner::class);
    $o = $rc->newInstanceWithoutConstructor();
    $c = $rc->getConstructor(); $c->setAccessible(true);
    $c->invoke($o, $id, $first . ' Test', $first, $phone);
    return $o;
}

$QF_SECTIONS['KR'] = ['title' => 'Part K: the reply path — the step after the guard, the floor through the worker, the alert and its routing (5.18.107, root docs/76 §E.2)', 'run' => function (QfCtx $ctx) {
    qx_boot($ctx);
    $tree = $ctx->tree();
    foreach (['QuoteInPlay', 'QuotedFloor', 'QuotedAlert', 'LineOwner', 'StaffDirectory', 'PhoneNumber', 'TenantProfile', 'AlertService'] as $l) require_once $tree . '/lib/' . $l . '.php';
    $evo = qf_fake_evo();
    $ctx->t($evo !== '', 'KR00 control: the fake Evolution answers');
    if ($evo === '') return;
    $ph = function (int $n): string { return '2567000130' . sprintf('%02d', $n); };

    $ctx->run('KR01 a stray <<FLYER>>, <<PHOTO>> or <<DOC>> on a quoted customer\'s turn sends no image or document; the text goes', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $images = function (array $b): void {   // a photo and the flyer the worker can really send (section FX's fixture)
            @mkdir($b['data'] . '/photos', 0777, true);
            file_put_contents($b['data'] . '/photos/standard-kit.jpg', str_repeat("\xff", 2048));
            file_put_contents($b['data'] . '/wa_flyer.jpg', str_repeat("\xfe", 4096));
        };
        $raw = "Your quotation KR-101 has the details.\n<<FLYER>>\n<<PHOTO standard-kit>>\n<<DOC spec>>";
        $b = kr_book($ctx, $evo, 'kr01', ['flyer_available' => '1']);
        $images($b);
        $c = kr_quoted($b, $ph(1), 'KR-101');
        kr_in($b, $c, $ph(1), 'Do you have a brochure? (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), $raw);
        $s = kr_sent($evo, $ph(1));
        $ctx->eq([count($s['customer']), $s['media']], [1, 0], 'KR01 one text, no image, no document', $out);
        // the control: with Part K off the same turn sends the photo and the flyer
        qf_fake_evo();
        $b2 = kr_book($ctx, $evo, 'kr01b', ['flyer_available' => '1', 'quoted_no_prices_enabled' => '0']);
        $images($b2);
        $c2 = kr_quoted($b2, $ph(51), 'KR-151');
        kr_in($b2, $c2, $ph(51), 'Do you have a brochure? (test)');
        kr_work($ctx, $b2, qx_wcfg($b2), $raw);
        $ctx->eq(kr_sent($evo, $ph(51))['media'], 2, 'KR01 control, K off: the photo and the flyer go');
    });

    $ctx->run('KR02 <<QUOTE>> with text no longer hands a quoted customer over: no wa.escalation, the text unchanged, one alert to the quotation\'s owner (key quoted:<ref>)', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr02');
        $c = kr_quoted($b, $ph(2), 'KR-201');
        kr_in($b, $c, $ph(2), 'Can I get a quote for Home 20? (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), "Your quotation KR-201 already lists Home 20.\n<<QUOTE Home 20>>");
        $s = kr_sent($evo, $ph(2));
        $ctx->eq([kr_handed($b, $c), $s['customer'], $s['owner'], $s['central'], nx_lock($b, 'quoted:KR-201') > 0],
                 [false, ['Your quotation KR-201 already lists Home 20.'], 1, 0, true], 'KR02 no hand-over; the text as written; one owner alert', $out);
        $al = kr_texts_to($evo, KR_OWNER);
        $ctx->t(strpos($al[0] ?? '', 'KR-201') !== false && preg_match('/\d{1,3}(,\d{3})+/', $al[0] ?? '') === 0, 'KR02 the alert names the quotation and carries no amount', $al[0] ?? '');
    });

    $ctx->run('KR03 <<QUOTE>> with <<ESCALATE>> still hands over, and the owner is alerted once', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr03');
        $c = kr_quoted($b, $ph(3), 'KR-301');
        kr_in($b, $c, $ph(3), 'I want to change my quotation (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), "Quotation KR-301 has the prices; our sales team will help.\n<<QUOTE Home 20>>\n<<ESCALATE change>>");
        $s = kr_sent($evo, $ph(3));
        $ctx->eq([kr_handed($b, $c), $s['owner'], $s['central']], [true, 1, 1], 'KR03 handed over (the hand-over alert to the central number), one owner alert', $out);
    });

    $ctx->run('KR04 <<ESCALATE Quote requested: Home 20>> alone hands over (the reason text is never read to clear it)', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr04');
        $c = kr_quoted($b, $ph(4), 'KR-401');
        kr_in($b, $c, $ph(4), 'please (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), "A colleague will help.\n<<ESCALATE Quote requested: Home 20>>");
        $ctx->t(kr_handed($b, $c), 'KR04 handed over', $out);
    });

    $ctx->run('KR05 a marker-only <<QUOTE>> (and <<QUOTE>><<QUOTATION>>) sends quoted_reply_text, never the holding line; one alert; no hand-over', function () use ($ctx, $evo, $ph) {
        foreach (['<<QUOTE Home 20>>', "<<QUOTE Home 20>>\n<<QUOTATION>>"] as $i => $raw) {
            qf_fake_evo();
            $b = kr_book($ctx, $evo, 'kr05' . $i);
            $c = kr_quoted($b, $ph(5 + 50 * $i), 'KR-50' . $i);
            kr_in($b, $c, $ph(5 + 50 * $i), 'Quote me Home 20 (test)');
            [, $out] = kr_work($ctx, $b, qx_wcfg($b), $raw);
            $s = kr_sent($evo, $ph(5 + 50 * $i));
            $ctx->eq([$s['customer'], kr_handed($b, $c), $s['owner']],
                     [['Your quotation KR-50' . $i . ' has all the prices, valid until ' . QuoteInPlay::dateText(kq_day(5)) . '. Grace will help you with any change — I have let them know.'], false, 1],
                     'KR05 ' . json_encode($raw) . ': quoted_reply_text, named, no hand-over, one alert', $out);
        }
    });

    $ctx->run('KR05b a marker-only <<QUOTE>><<ESCALATE>> keeps the holding line before a real hand-over, with no Part K alert', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr05b');
        $c = kr_quoted($b, $ph(6), 'KR-601');
        kr_in($b, $c, $ph(6), 'I want a person (test please)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), "<<QUOTE Home 20>>\n<<ESCALATE change>>");
        $s = kr_sent($evo, $ph(6));
        $ctx->eq([$s['customer'][0] ?? null, kr_handed($b, $c), $s['owner']], ['Let me get someone from the team to help you with this.', true, 0],
                 'KR05b the holding line, the hand-over, no owner alert', $out);
    });

    $ctx->run('KR06 the brain\'s own hand-over (no answer from the model) gives the holding line and needs a person, as before; no quoted_reply_text, no Part K alert', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr06');
        $c = kr_quoted($b, $ph(7), 'KR-701');
        kr_in($b, $c, $ph(7), 'hello (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), '');
        $s = kr_sent($evo, $ph(7));
        $ctx->eq([kr_handed($b, $c), $s['owner'], strpos(implode('|', $s['customer']), 'KR-701') === false], [true, 0, true], 'KR06 handed over, no K alert, no pointer', $out);
    });

    $ctx->run('KR07 a compliant reply naming the quotation is sent unchanged and alerts once; a second such turn inside the 6 h cooldown does not alert again', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr07');
        $c = kr_quoted($b, $ph(8), 'KR-801');
        $t = 'Quotation KR-801 has all the prices; our sales team will help with any change.';
        kr_in($b, $c, $ph(8), 'How much again? (test)');
        kr_work($ctx, $b, qx_wcfg($b), $t);
        kr_in($b, $c, $ph(8), 'And the monthly? (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), $t);
        $s = kr_sent($evo, $ph(8));
        $ctx->eq([$s['customer'], $s['owner']], [[$t, $t], 1], 'KR07 both sent as written; one alert', $out);
    });

    $ctx->run('KR08 the floor through the worker: a reply with a price is replaced whole by quoted_reply_text; flyer and lead dropped; one quoted_floor event with rule names and a length only; one alert', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr08', ['ai_fact_prices' => 'Kit 2,649,000 (test price list)', 'flyer_available' => '1']);
        $c = kr_quoted($b, $ph(9), 'KR-901');
        kr_in($b, $c, $ph(9), 'How much is the kit? I am in Kampala and need home internet (test)');
        $raw = "The kit is 2,649,000.\n<<FLYER>>\n<<LEAD {\"requirement\":\"home internet\",\"location\":\"Kampala\"}>>";
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), $raw);
        $s = kr_sent($evo, $ph(9));
        $ev = array_values(array_filter((array)($b['store']->load('ai_security_events.json') ?? []), function ($e) { return ($e['event'] ?? '') === 'quoted_floor'; }));
        $ctx->eq([count($s['customer']), strpos($s['customer'][0] ?? '', 'Your quotation KR-901 has all the prices') === 0, $s['media'], count((array)($b['store']->load('leads.json') ?? [])), $s['owner']],
                 [1, true, 0, 0, 1], 'KR08 replaced, no flyer, no lead, one alert', $out);
        $ctx->eq([count($ev), array_keys($ev[0] ?? []) === ['event', 'at', 'conversation_id', 'customer_id', 'channel', 'provider', 'modality', 'rules', 'replaced_length', 'status'],
                  $ev[0]['rules'] ?? null, strpos(json_encode($ev), '2,649,000') === false && strpos(json_encode($ev), '2649000') === false],
                 [1, true, ['amount'], true], 'KR08 one event, metadata only');
        // the control: the same turn with Part K off sends the figure and keeps the lead
        qf_fake_evo();
        $b2 = kr_book($ctx, $evo, 'kr08b', ['ai_fact_prices' => 'Kit 2,649,000 (test price list)', 'quoted_no_prices_enabled' => '0']);
        $c2 = kr_quoted($b2, $ph(10), 'KR-1001');
        kr_in($b2, $c2, $ph(10), 'How much is the kit? I am in Kampala and need home internet (test)');
        kr_work($ctx, $b2, qx_wcfg($b2), $raw);
        $ctx->eq([kr_sent($evo, $ph(10))['customer'], count((array)($b2['store']->load('leads.json') ?? []))], [['The kit is 2,649,000.'], 1], 'KR08 control, K off: the figure goes and the lead is written');
    });

    $ctx->run('KR09 {salesperson}: a pending owner (alert to the central number) reads "Our sales team will help", no brace, no doubled space; a custom text gets "our sales team" mid-sentence', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr09');
        $c = kr_quoted($b, $ph(11), 'KR-1101', null, 'pending');
        kr_in($b, $c, $ph(11), 'quote please (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), '<<QUOTE Home 20>>');
        $t = kr_sent($evo, $ph(11))['customer'][0] ?? '';
        $ctx->eq([strpos($t, 'Our sales team will help') !== false, strpbrk($t, '{}') === false, strpos($t, '  ') === false, count(kr_texts_to($evo, KR_CENTRAL)), count(kr_texts_to($evo, KR_OWNER))],
                 [true, true, true, 1, 0], 'KR09 the team, and the one alert to the central number', $t . "\n" . $out);
        qf_fake_evo();
        $b2 = kr_book($ctx, $evo, 'kr09b', ['quoted_reply_text' => 'Please ask {salesperson} about quotation {ref}.']);
        $c2 = kr_quoted($b2, $ph(12), 'KR-1201', null, 'none');
        kr_in($b2, $c2, $ph(12), 'quote please (test)');
        kr_work($ctx, $b2, qx_wcfg($b2), '<<QUOTE Home 20>>');
        $ctx->eq(kr_sent($evo, $ph(12))['customer'], ['Please ask our sales team about quotation KR-1201.'], 'KR09 the custom text');
        // through the floor too: an owner with no account on record (alert to the central number)
        qf_fake_evo();
        $b3 = kr_book($ctx, $evo, 'kr09c', ['ai_fact_prices' => 'Kit 2,649,000 (test price list)']);
        $c3 = kr_quoted($b3, $ph(19), 'KR-1901', 99, 'lead_owner');
        kr_in($b3, $c3, $ph(19), 'How much is the kit? (test)');
        kr_work($ctx, $b3, qx_wcfg($b3), 'The kit is 2,649,000.');
        $t3 = kr_sent($evo, $ph(19))['customer'][0] ?? '';
        $ctx->eq([strpos($t3, 'Our sales team will help') !== false, strpbrk($t3, '{}') === false, strpos($t3, '  ') === false, count(kr_texts_to($evo, KR_CENTRAL))],
                 [true, true, true, 1], 'KR09 through the floor: the team, and the one alert to the central number', $t3);
    });

    $ctx->run('KR10 the floor runs last, after the blocks code appends: a figure-free reply naming a Business plan gets the business cap appended, and the floor replaces it', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr10', ['ai_fact_business_cap' => 'Business plans start from 950,000 a month (test).']);
        $c = kr_quoted($b, $ph(13), 'KR-1301');
        kr_in($b, $c, $ph(13), 'Do you have business plans? (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), 'Yes, we have Business plans for offices.');
        $t = kr_sent($evo, $ph(13))['customer'][0] ?? '';
        $ctx->eq([strpos($t, '950,000') === false, strpos($t, 'Your quotation KR-1301') === 0], [true, true], 'KR10 the appended figure never reaches the customer', $t . "\n" . $out);
    });

    $ctx->run('KR11 a guard block for a quoted customer keeps the safe fallback and the hand-over, with or without <<QUOTE>>; no Part K alert', function () use ($ctx, $evo, $ph) {
        foreach (["The kit is 9,999,999.", "The kit is 9,999,999.\n<<QUOTE Home 20>>"] as $i => $raw) {
            qf_fake_evo();
            $b = kr_book($ctx, $evo, 'kr11' . $i);
            $c = kr_quoted($b, $ph(14 + 50 * $i), 'KR-14' . $i);
            kr_in($b, $c, $ph(14 + 50 * $i), 'price? (test)');
            [, $out] = kr_work($ctx, $b, qx_wcfg($b), $raw);
            $s = kr_sent($evo, $ph(14 + 50 * $i));
            $ctx->eq([$s['customer'], kr_handed($b, $c), $s['owner']], [[ReplyPrivacyGuard::SAFE_FALLBACK], true, 0], 'KR11 ' . json_encode($raw), $out);
        }
    });

    $ctx->run('KR12 on a department number with a pending owner, an <<ESCALATE>> turn saying the sales team will help gives the central number exactly one message: the hand-over', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr12');
        $c = kr_quoted($b, $ph(15), 'KR-1501', null, 'pending');
        kr_in($b, $c, $ph(15), 'I need to change it (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), "Our sales team will help with quotation KR-1501.\n<<ESCALATE change>>");
        $ctx->eq([kr_handed($b, $c), count(kr_texts_to($evo, KR_CENTRAL)), nx_lock($b, 'quoted:KR-1501')], [true, 1, 0], 'KR12 one message, the hand-over; no Part K alert', $out);
    });

    $ctx->run('KR13 the routing mirror: QuotedAlert::handoverDigits() names exactly the phones AlertService::handover() alerts, for no owner, an owner with a phone (copy on and saved off) and an owner with no phone', function () use ($ctx) {
        $cases = [[null, []], [kr_line_owner(91, 'Moses', '+256700000312'), []], [kr_line_owner(91, 'Moses', '+256700000312'), ['wa_handover_copy_central' => '0']],
                  [kr_line_owner(92, 'Ruth', null), []]];
        $got = []; $want = [];
        foreach ($cases as [$owner, $extra]) {
            $cfg = $extra + ['alert_whatsapp' => '0700 000 999', 'tenant_profile' => 'uganda'];
            $sent = [];
            $fake = new class($sent) {
                private $s;
                public function __construct(array &$s) { $this->s = &$s; }
                public function sendText($ch, $to, $text, $class = null) { $this->s[] = preg_replace('/\D+/', '', (string)$to); return ['ok' => true]; }
            };
            $st = new class { private $rows = []; public function load($f) { return $this->rows[$f] ?? []; } public function save($f, $d) { $this->rows[$f] = $d; }
                              public function withLock($f, $fn) { $this->rows[$f] = $fn($this->rows[$f] ?? []); return true; } };
            (new AlertService($st, $cfg, $fake))->handover(7, '256700013099', 'sales', 'test', $owner);
            $central = QuoteInPlay::centralDigits($cfg, null);
            $got[] = QuotedAlert::handoverDigits($cfg, $owner, $central);
            $want[] = array_map(function ($d) { return strlen($d) === 10 && $d[0] === '0' ? '256' . substr($d, 1) : $d; }, $sent);
        }
        $ctx->eq($got, $want, 'KR13 the same phones, in international digits');
        $ctx->eq($got, [[KR_CENTRAL], ['256700000312', KR_CENTRAL], ['256700000312'], [KR_CENTRAL]], 'KR13 … which are these');
    });

    $ctx->run('KR17 the central number saved as 0700 000 999 and the owner\'s phone saved as +256 700 000 999, one handset: an <<ESCALATE>> turn sends it one message; and the reverse', function () use ($ctx, $evo, $ph) {
        foreach ([['0700 000 999', '+256 700 000 999'], ['+256700000999', '0700000999']] as $i => [$central, $own]) {
            qf_fake_evo();
            $b = kr_book($ctx, $evo, 'kr17' . $i, ['alert_whatsapp' => $central]);
            $b['pdo']->exec('DELETE FROM retailers');
            qf_staff($b['pdo'], 81, 'Grace Achieng', true, ['phone' => $own]);
            $c = kr_quoted($b, $ph(17 + 50 * $i), 'KR-17' . $i);
            kr_in($b, $c, $ph(17 + 50 * $i), 'change it (test)');
            [, $out] = kr_work($ctx, $b, qx_wcfg($b, ['alert_whatsapp' => $central]), "Quotation KR-17{$i}: our sales team will help.\n<<ESCALATE change>>");
            $ctx->eq([kr_handed($b, $c), count(kr_texts_to($evo, KR_CENTRAL))], [true, 1], "KR17 case {$i}: one message to the one handset", $out);
        }
    });

    $ctx->run('KR18 the fourth trigger through the worker: "our sales team will help" with no number and no amount alerts once', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr18');
        $c = kr_quoted($b, $ph(18), 'KR-1801');
        kr_in($b, $c, $ph(18), 'can I add a router? (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), 'Yes, our sales team will help you add it.');
        $ctx->eq(kr_sent($evo, $ph(18))['owner'], 1, 'KR18 one alert', $out);
        // past the cooldown, a reply naming the owner, with no number and no amount, alerts again
        nx_age_locks($b, 7 * 3600);
        kr_in($b, $c, $ph(18), 'and a second router? (test)');
        [, $out2] = kr_work($ctx, $b, qx_wcfg($b), 'Grace will help you with any change.');
        $ctx->eq(kr_sent($evo, $ph(18))['owner'], 2, 'KR18 the owner named: one more alert', $out2);
    });

    $ctx->run('KR16 an <<ESCALATE>> turn inside the hand-over alert\'s 30-minute cooldown: no Part K alert to the central number either (§P)', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr16');
        $c = kr_quoted($b, $ph(16), 'KR-1601', null, 'pending');
        foreach (['first (test)', 'second (test)'] as $m) {
            kr_in($b, $c, $ph(16), $m);
            kr_work($ctx, $b, qx_wcfg($b), "Our sales team will help with quotation KR-1601.\n<<ESCALATE change>>");
            $b['pdo']->prepare("UPDATE wa_conversations SET state = 'bot_active' WHERE id = ?")->execute([$c]);
        }
        $ctx->eq(count(kr_sent($evo, $ph(16))['customer']), 2, 'KR16 control: both turns were answered');
        $ctx->eq([count(kr_texts_to($evo, KR_CENTRAL)), nx_lock($b, 'quoted:KR-1601')], [1, 0], 'KR16 the central number: one message in all, the first hand-over');
    });

    $ctx->run('KR19 the name trigger: a capital first letter, the rest any case; persona phrases ("\'s assistant", "\'s AI assistant", "\'s own line", "\'s behalf", typographic apostrophes) never count; "patience" and "hope" never match', function () use ($ctx) {
        $n = function (string $t, string $first) { return QuotedAlert::namesSalesTeam($t, $first); };
        $ctx->eq([$n("I'm Grace's assistant.", 'Grace'), $n("I'm Grace's AI assistant.", 'Grace'), $n("You are on Grace's own line.", 'Grace'), $n("On Grace's behalf, thanks.", 'Grace'),
                  $n("I'm Grace\u{2019}s assistant.", 'Grace'), $n("I'm Moses' assistant.", 'Moses'), $n("On Moses\u{2019} behalf.", 'Moses')],
                 array_fill(0, 7, false), 'KR19 the persona phrases');
        $ctx->eq([$n('Thank you for your patience.', 'Patience'), $n('I hope this helps.', 'Hope'), $n('Grace will help you with any change.', 'GRACE'),
                  $n('Please contact Grace about any change.', 'Grace'), $n("please ask 'Grace' about any change", 'Grace'), $n('Thank you, Grace, installation takes two days.', 'Grace'),
                  $n("Please ask 'Grace' on line two about any change.", 'Grace')],
                 [false, false, true, true, true, true, true], 'KR19 the ordinary words never; the name, in any case after a capital, always (a customer called Grace too, §P)');
        $ctx->eq([$n('Someone from our team will call you.', 'Grace'), $n('A salesperson will call.', ''), $n('Our Sales  Team will call.', ''),
                  $n(ReplyPrivacyGuard::SAFE_FALLBACK, 'Grace'), $n('Let me get someone from the team to help you with this.', 'Grace')],
                 [false, true, true, false, false], 'KR19 "team" alone never; salesperson and sales team always; the fallback and the holding line never');
    });

    $ctx->run('KR24 a turn with no trigger raises no Part K alert: "someone from our team will call you"', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr24');
        $c = kr_quoted($b, $ph(24), 'KR-2401');
        kr_in($b, $c, $ph(24), 'is installation included? (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), 'Someone from our team will call you about installation.');
        $ctx->eq([kr_sent($evo, $ph(24))['owner'], kr_sent($evo, $ph(24))['central']], [0, 0], 'KR24 no alert', $out);
    });

    $ctx->run('KR25 the human_ask short-circuit with a live quotation: the fixed hand-over text, a person, no Part K alert', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr25');
        $c = kr_quoted($b, $ph(25), 'KR-2501');
        kr_in($b, $c, $ph(25), 'I want to talk to a human');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), 'never used');
        $s = kr_sent($evo, $ph(25));
        $ctx->eq([strpos($s['customer'][0] ?? '', 'connecting you with someone from our team') !== false, kr_handed($b, $c), $s['owner']], [true, true, 0], 'KR25 as today, no K alert', $out);
    });

    $ctx->run('KR26 as today: the switch off, a quotation that cannot be read, a number the prompt cannot show, and South Sudan with the switch on — <<QUOTE>> hands over, no Part K alert', function () use ($ctx, $evo, $ph) {
        $go = function (string $tag, array $extra, string $until = '', string $ref = 'KR-2601', bool $ss = false) use ($ctx, $evo, $ph): array {
            qf_fake_evo();
            $b = kr_book($ctx, $evo, $tag, $extra + ['flyer_available' => '1']);
            if ($ss) { $b['cfg']['tenant_profile'] = 'south-sudan'; qf_set_files($b, qx_wcfg($b)); }
            $n = 26 + count(glob($ctx->tmp . '/kr26*') ?: []);
            $c = kr_quoted($b, $ph($n), $ref, 81, 'lead_owner', 'sales', $until);
            kr_in($b, $c, $ph($n), 'A quote for Home 20 please (test)');
            [, $out, $seen, $prompt] = kr_work($ctx, $b, qx_wcfg($b), "Sure.\n<<QUOTE Home 20>>");
            return [kr_handed($b, $c), kr_sent($evo, $ph($n))['owner'], array_key_exists('quotation', (array)$seen), strpos($prompt, 'QUOTATION ALREADY SENT') !== false, $out];
        };
        foreach ([['kr26a', ['quoted_no_prices_enabled' => '0'], '', 'KR-2601', false, 'the switch off'],
                  ['kr26b', [], 'soon', 'KR-2602', false, 'a quotation that cannot be read'],
                  ['kr26c', [], '', 'KR(26):3', false, 'a number the prompt cannot show'],
                  ['kr26d', [], '', 'KR-2604', true, 'South Sudan, the switch on']] as [$tag, $ex, $u, $r, $ss, $what]) {
            [$h, $own, $q, $blk, $out] = $go($tag, $ex, $u, $r, $ss);
            $ctx->eq([$h, $own, $q, $blk], [true, 0, false, false], "KR26 {$what}: handed over, no alert, no quotation in the context or the prompt", $out);
        }
        // the control: the same turn with a live quotation does not hand over
        [$h, $own, $q, $blk] = $go('kr26e', []);
        $ctx->eq([$h, $own, $q, $blk], [false, 1, true, true], 'KR26 control: a live quotation — no hand-over, one alert, the quotation in the context and the prompt');
    });

    $ctx->run('KR27 no phone number in any Part K log line, and no amount in the floor\'s event or its line', function () use ($ctx, $evo, $ph) {
        qf_fake_evo();
        $b = kr_book($ctx, $evo, 'kr27', ['ai_fact_prices' => 'Kit 2,649,000 (test price list)']);
        $c = kr_quoted($b, $ph(27), 'KR-2701');
        kr_in($b, $c, $ph(27), 'How much is the kit? (test)');
        [, $out] = kr_work($ctx, $b, qx_wcfg($b), "The kit is 2,649,000.\n<<QUOTE Home 20>>");
        $lines = array_values(array_filter(explode("\n", $out), function ($l) { return stripos($l, 'quot') !== false; }));
        $bad = array_values(array_filter($lines, function ($l) use ($ph) {
            foreach (array_merge(kq_forms($ph(27)), kq_forms(KR_OWNER), kq_forms(KR_CENTRAL)) as $f) if (strpos($l, $f) !== false) return true;
            return strpos($l, '2,649,000') !== false || strpos($l, '2649000') !== false;
        }));
        $ctx->t(count($lines) >= 2, 'KR27 control: the turn wrote its Part K lines (' . count($lines) . ')', $out);
        $ctx->eq($bad, [], 'KR27 none names a number or the amount');
    });

    $ctx->run('KR28 the brain is given the quotation as {ref, valid_until} only, on sales through the contract and on support in the legacy context', function () use ($ctx, $evo, $ph) {
        foreach (['sales' => 28, 'support' => 29] as $chan => $n) {
            qf_fake_evo();
            $b = kr_book($ctx, $evo, 'kr28' . $chan);
            $c = kr_quoted($b, $ph($n), 'KR-' . $n, 81, 'lead_owner', $chan);
            kr_in($b, $c, $ph($n), 'hello (test)', $chan);
            [, $out, $seen] = kr_work($ctx, $b, qx_wcfg($b), 'Hello, how can I help?');
            $ctx->eq($seen['quotation'] ?? null, ['ref' => 'KR-' . $n, 'valid_until' => kq_day(5)], "KR28 {$chan}: the number and the date, nothing of the owner", $out);
        }
    });
}];
