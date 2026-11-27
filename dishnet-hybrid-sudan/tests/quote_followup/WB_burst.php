<?php
declare(strict_types=1);
/**
 * Section WB of tests/test_quote_followup.php — 5.18.107's W.1, one reply to a burst of typed messages (root docs/76
 * §W.1; §L "W.1"). TEST ONLY.
 *
 * Every message reaches the book through the REAL webhook (evo_webhook.php, served by SjSandbox under php -S, exec
 * disabled so nothing is spawned), and the REAL AI reply worker then runs in this process on that book, its model
 * scripted: the brain is the real DishNetAiBrain with its provider call replaced — it builds the real system prompt and
 * the real turns, records the final user turn, and parses the scripted text with the real parseMarkers(). A message that
 * asks for a person goes through the real reply() and never reaches the model. Each case asserts what became of every
 * older text: it reached the final user turn of a reply that was sent, or got a reply of its own, or a hand-over.
 *
 * Where a case needs a state the webhook cannot make (an event created 20 minutes earlier, one a run left processing, one
 * in failure backoff), the events row is adjusted directly — the timing and the queue state are the subject, never the
 * text. Every customer number is fictitious, in the 2567000xxxxx range.
 */

const WB_ALERT = '256700000999';

/** A section's sandbox (one per judged root and tag): the real plugin under php -S, Uganda. */
function wb_sb(QfCtx $ctx, string $tag = 'wb'): SjSandbox
{
    static $s = [];
    if (!isset($s[$ctx->root . '|' . $tag])) {
        require_once dirname(__DIR__) . '/fixtures/staff_jobs_sandbox.php';
        qx_boot($ctx);
        foreach (['BurstMerge', 'NoAiList', 'WaLocation', 'VoiceSteps', 'PluginConfig'] as $l) require_once $ctx->tree() . '/lib/' . $l . '.php';
        require_once __DIR__ . '/wb_worker.php';   // the named test subclasses, once the tree's classes are loaded
        $s[$ctx->root . '|' . $tag] = SjSandbox::start($ctx->root, ['tenant_profile' => 'uganda', 'timezone' => QF_TZ, 'currency_code' => 'UGX'], $tag);
    }
    return $s[$ctx->root . '|' . $tag];
}

/** A fresh fictitious customer number, one per case. */
function wb_phone(): string
{
    static $n = 0;
    return '2567000' . sprintf('%05d', 40000 + (++$n) * 7);
}

/** The customer's typed message through the real webhook, on the sales number; the ai.reply event it queued. */
function wb_in(SjSandbox $s, string $phone, string $text): int
{
    $r = $s->evoInbound($phone, $text, 'sj-sales');
    if ($r[0] !== 200) throw new \RuntimeException('the webhook answered ' . $r[0]);
    return wb_last($s, $phone);
}

/** A location pin through the real webhook; the ai.reply event it queued. */
function wb_pin(SjSandbox $s, string $phone, float $lat, float $lng, string $name = ''): int
{
    $payload = ['event' => 'messages.upsert', 'instance' => 'sj-sales', 'data' => [
        'key' => ['id' => 'WB-PIN-' . bin2hex(random_bytes(5)), 'fromMe' => false, 'remoteJid' => $phone . '@s.whatsapp.net'],
        'message' => ['locationMessage' => ['degreesLatitude' => $lat, 'degreesLongitude' => $lng, 'name' => $name]],
        'messageTimestamp' => time(), 'pushName' => 'Sandbox Person']];
    $r = $s->http('POST', "{$s->base}?page=evo_webhook", $payload, ['Content-Type: application/json', 'X-DishNet-Token: ' . $s->evoKey]);
    if ($r[0] !== 200) throw new \RuntimeException('the webhook answered ' . $r[0]);
    return wb_last($s, $phone);
}

/** The newest ai.reply event queued for $phone. */
function wb_last(SjSandbox $s, string $phone): int
{
    $st = $s->store()->getPdo()->prepare("SELECT MAX(id) FROM events WHERE event_type = 'ai.reply' AND json_extract(payload, '$.customer_phone') = ?");
    $st->execute([$phone]);
    return (int)$st->fetchColumn();
}

/** One events row. */
function wb_ev(SjSandbox $s, int $id): array
{
    $st = $s->store()->getPdo()->prepare('SELECT * FROM events WHERE id = ?');
    $st->execute([$id]);
    return $st->fetch(\PDO::FETCH_ASSOC) ?: [];
}

/** Adjust an events row (the queue's state or timing, never its text). */
function wb_set(SjSandbox $s, int $id, array $cols): void
{
    $set = implode(', ', array_map(function ($c) { return "{$c} = ?"; }, array_keys($cols)));
    $s->store()->getPdo()->prepare("UPDATE events SET {$set} WHERE id = ?")->execute(array_merge(array_values($cols), [$id]));
}

/** Move an event, and its received time, $seconds into the past. */
function wb_age(SjSandbox $s, int $id, int $seconds): void
{
    $e = wb_ev($s, $id);
    $p = json_decode((string)$e['payload'], true);
    $t = UtcClock::parse((string)$e['created_at']) - $seconds;
    $p['received_at'] = gmdate('c', $t);
    wb_set($s, $id, ['created_at' => gmdate('Y-m-d H:i:s', $t), 'payload' => json_encode($p)]);
}

/** The conversation of $phone. */
function wb_conv(SjSandbox $s, string $phone): int
{
    $st = $s->store()->getPdo()->prepare('SELECT id FROM wa_conversations WHERE phone = ?');
    $st->execute([$phone]);
    return (int)$st->fetchColumn();
}

/** Settle every earlier case's ai.reply event that is still waiting, so this case's run sees its own only. */
function wb_quiet(SjSandbox $s): void
{
    $s->store()->getPdo()->exec("UPDATE events SET status = 'dead', error = 'test: settled before the next case', locked_by = NULL, locked_at = NULL
                                  WHERE event_type IN ('ai.reply', 'ai.voice_ack', 'wa.no_ai_alert') AND status IN ('pending', 'processing', 'failed')");
}

/** The worker's settings: the sandbox's, the AI configured, W.1 on unless $extra says otherwise. */
function wb_cfg(SjSandbox $s, array $extra = []): array
{
    return $extra + ['ai_burst_merge_enabled' => '1', 'wa_human_cooldown_minutes' => 5, 'alert_whatsapp' => WB_ALERT,
                     'ai_handover_message' => 'Thank you, a colleague will reply shortly (test).', 'ai_provider' => 'openai',
                     'openai_api_key' => 'test-key-never-called', 'timezone' => QF_TZ] + $s->cfg;
}

/** The real brain with its provider call replaced: the real prompt and turns, the scripted text, the real parser. */
function wb_brain(array $cfg): DishNetAiBrain
{
    return new class($cfg) extends DishNetAiBrain {
        public $raws = [];
        public $finals = [];
        public $prompts = [];
        public $contexts = [];
        public $calls = 0;
        public $fail = 0;
        public function isConfigured(): bool { return true; }
        public function reply(array $context): array
        {
            $this->contexts[] = $context;
            if ($this->asksForHuman(trim((string)($context['message'] ?? '')))) return parent::reply($context);
            $this->calls++;
            if ($this->fail > 0) { $this->fail--; return ['reply' => '', 'escalate' => false]; }
            $raw = (string)(array_shift($this->raws) ?? 'Here is the answer (test).');
            $go = \Closure::bind(function () use ($context, $raw) {
                $this->lastSystemPrompt = $this->buildSystemPrompt($context);
                return [$this->buildTurns($context), $this->parseMarkers($raw)];
            }, $this, DishNetAiBrain::class);
            [$turns, $r] = $go();
            $this->finals[] = (string)(end($turns)['content'] ?? '');
            $this->prompts[] = $this->lastSystemPrompt();
            return $r;
        }
        public function getLastUsage(): array { return []; }
    };
}

/**
 * One run of the real AI reply worker on the sandbox's book. $failOn names a BurstMerge query ('reread', 'search',
 * 'mark', 'candidates', 'claim', 'collect') that throws on its first call; every query run is listed in $q.
 * [run summary, its output, the brain].
 */
function wb_work(QfCtx $ctx, SjSandbox $s, array $cfg, array $raws = [], string $failOn = '', array &$q = null): array
{
    putenv('DN_DATA_DIR=' . $s->data);
    $q = [];
    $w = new WbWorker($s->store(), $cfg, 30, 10);
    $w->failOn = $failOn;
    $brain = wb_brain($cfg);
    $brain->raws = $raws;
    $rp = new \ReflectionProperty(AiReplyWorker::class, 'brain');
    $rp->setAccessible(true);
    $rp->setValue($w, $brain);
    ob_start();
    try { $r = $w->run(); } finally { $out = (string)ob_get_clean(); }
    $q = $w->q;
    return [$r, $out, $brain];
}

/** The texts the fake Evolution was asked to send to $number. */
function wb_texts(SjSandbox $s, string $number): array
{
    return array_map(function ($c) { return (string)$c['text']; }, qx_calls($s->evo, 'text', $number));
}

/** The conversation's state (needs_human after a hand-over). */
function wb_state(SjSandbox $s, int $conv): string
{
    $st = $s->store()->getPdo()->prepare('SELECT state FROM wa_conversations WHERE id = ?');
    $st->execute([$conv]);
    return (string)$st->fetchColumn();
}

/** Make an event due now (its retry or park time passed). */
function wb_due(SjSandbox $s, int $id): void
{
    wb_set($s, $id, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() - 1)]);
}

/** The worker's run-to-end of one conversation: run until none of its events is due, at most $n runs. Outputs joined. */
function wb_drain(QfCtx $ctx, SjSandbox $s, array $cfg, int $n = 3): string
{
    $out = '';
    for ($i = 0; $i < $n; $i++) { [, $o] = wb_work($ctx, $s, $cfg); $out .= $o; }
    return $out;
}

const WB_HAND = "Of course — I'm connecting you with someone from our team now. They'll pick this up shortly.";
/** 5.18.107 (root docs/76 §W.3): the office line WB15 and WB16 plant (a fictitious number from the tests' own range). */
const WB_OFFICE = 'Our office: Plot 1 Test Road, Kampala (test). Call 0700 000 452.';

/** The approved OFFICE_LOCATION row in the sandbox's book, put in ($on) or taken out again. */
function wb_office(SjSandbox $s, bool $on): void
{
    $pdo = $s->store()->getPdo();
    $pdo->exec("DELETE FROM knowledge_items WHERE item_key = 'OFFICE_LOCATION'");
    if ($on) $pdo->prepare("INSERT INTO knowledge_items (item_key, kind, title, answer, wa_answer, status, updated_by) VALUES ('OFFICE_LOCATION', 'fact', 'Office location', 'The office hours (test).', ?, 'approved', 'test')")->execute([WB_OFFICE]);
}

$QF_SECTIONS['WB'] = ['title' => 'W.1: one reply to a burst — the re-read, stepping aside, the claim and the collection, through the real webhook and worker (5.18.107, root docs/76 §W.1)', 'run' => function (QfCtx $ctx) {
    $s = wb_sb($ctx);
    $pdo = $s->store()->getPdo();
    $cfg = wb_cfg($s);

    $ctx->run('WB00 control: the real webhook stores each message and queues one typed ai.reply per message (created_by evo_webhook, no origin, a conversation above 0)', function () use ($ctx, $s) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hello there (test)');
        $e = wb_ev($s, $a);
        $pl = json_decode((string)$e['payload'], true);
        $ctx->eq([$e['created_by'], (int)$e['entity_id'] === wb_conv($s, $p) && (int)$e['entity_id'] > 0, $pl['origin'] ?? null, $e['status']],
                 ['evo_webhook', true, null, 'pending'], 'WB00 the queued event');
    });

    // ── stepping aside, and the tie ───────────────────────────────────────────────────────────────────────────────
    $burst = function (bool $warm, bool $newerFirst, string $tag, ?callable $prep = null) use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        if ($prep !== null) $prep($p);   // before any message: WB03's ambiguous number
        if ($warm) { wb_in($s, $p, 'Hello (test)'); wb_work($ctx, $s, $cfg); }
        $a = wb_in($s, $p, 'How much is the kit? (test)');
        $b = wb_in($s, $p, 'And the installation? (test)');
        if ($newerFirst) wb_set($s, $b, ['priority' => 2]);
        else wb_set($s, $b, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $a)['created_at']) + 2)]);
        $before = count(wb_texts($s, $p));
        [$r, $out, $br] = wb_work($ctx, $s, $cfg);
        return [$p, $a, $b, $br, array_slice(wb_texts($s, $p), $before), $out];
    };

    $ctx->run('WB01 steps aside (a conversation already at epoch 1): one reply; the older is done, marked for the newer, no model call for it; the final user turn holds both, oldest first', function () use ($ctx, $s, $burst) {
        [$p, $a, $b, $br, $sent] = $burst(true, false, 'wb01');
        $ea = wb_ev($s, $a);
        $ctx->eq([$br->calls, $br->finals, count($sent), $ea['status'], BurstMerge::marks($ea['error']), wb_ev($s, $b)['status']],
                 [1, ["How much is the kit? (test)\nAnd the installation? (test)"], 1, 'done', [$b], 'done'], 'WB01 one turn holding both');
        $ctx->t(count($br->contexts[0]['history'] ?? []) > 0, 'WB01 control: the history replays (epoch 1), the warm-up turn in it');
    });

    $ctx->run('WB02 steps aside at epoch 0 (the burst opens the conversation, no history replays): one reply holding both', function () use ($ctx, $s, $burst) {
        [$p, $a, $b, $br, $sent] = $burst(false, false, 'wb02');
        $ctx->eq([$br->calls, $br->finals, count($sent), BurstMerge::marks(wb_ev($s, $a)['error']), count((array)($br->contexts[0]['history'] ?? []))],
                 [1, ["How much is the kit? (test)\nAnd the installation? (test)"], 1, [$b], 0], 'WB02 one turn holding both, no history');
    });

    $ctx->run('WB03 the tie, the newer handled first: it claims the older (still processing in the batch), and step 1 stops the older when its turn comes — at epoch 1, at epoch 0, and on an ambiguous number', function () use ($ctx, $s, $burst) {
        foreach ([true, false] as $warm) {
            [$p, $a, $b, $br, $sent, $out] = $burst($warm, true, 'wb03');
            $ea = wb_ev($s, $a);
            $ctx->eq([$br->calls, $br->finals, count($sent), $ea['status'], BurstMerge::marks($ea['error'])],
                     [1, ["How much is the kit? (test)\nAnd the installation? (test)"], 1, 'done', [$b]], 'WB03 ' . ($warm ? 'epoch 1' : 'epoch 0') . ': one turn holding both', $out);
            $ctx->t(strpos($out, "event #{$a} is answered with #{$b}") !== false, 'WB03 ' . ($warm ? 'epoch 1' : 'epoch 0') . ': step 1 stopped the older one');
        }
        // 5.18.107 (root docs/76 §L W.1, review finding 4): the tie on an ambiguous number, whose history is always empty —
        // two clients in the local search index share the number, so the older text reaches the model only through the merge.
        // Written through the index's own writer: client_search_index is a structured table, which the store's save() skips.
        require_once $ctx->tree() . '/lib/ClientSearchIndex.php';
        try {
            [$p, $a, $b, $br, $sent, $out] = $burst(true, true, 'wb03-amb', function (string $p) use ($s) {
                $rows = [];
                foreach ([7701 => 'One', 7702 => 'Two'] as $id => $n) {
                    $rows[] = ClientSearchIndex::rowFor(['id' => $id, 'firstName' => 'Test', 'lastName' => 'Client ' . $n, 'contacts' => [['phone' => $p]]]);
                }
                ClientSearchIndex::upsertMany($s->store()->getPdo(), $rows);
            });
            $ea = wb_ev($s, $a);
            $ctx->t(strpos($out, 'identity=' . ConversationService::STATE_AMBIGUOUS . ' history=0') !== false, 'WB03 ambiguous control: the identity was ambiguous, no history replayed', $out);
            $ctx->eq([$br->calls, $br->finals, count($sent), $ea['status'], BurstMerge::marks($ea['error']), count((array)($br->contexts[0]['history'] ?? []))],
                     [1, ["How much is the kit? (test)\nAnd the installation? (test)"], 1, 'done', [$b], 0], 'WB03 ambiguous: one turn holding both, no history', $out);
            $ctx->t(strpos($out, "event #{$a} is answered with #{$b}") !== false, 'WB03 ambiguous: step 1 stopped the older one');
        } finally {
            $s->store()->getPdo()->exec('DELETE FROM client_search_index WHERE id IN (7701, 7702)');
        }
    });

    $ctx->run('WB04 the older in failure backoff (failed, attempts left): the newer claims it; its retry never comes; one reply holds both', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Do you sell the mini kit? (test)');
        (new EventBus($s->store()->getPdo()))->fail($a, 'test: the model timed out');
        wb_set($s, $a, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 1800)]);
        $b = wb_in($s, $p, 'Please tell me the price (test)');
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ea = wb_ev($s, $a);
        $ctx->eq([$br->calls, $br->finals, $ea['status'], BurstMerge::marks($ea['error']), (int)$ea['attempts']],
                 [1, ["Do you sell the mini kit? (test)\nPlease tell me the price (test)"], 'done', [$b], 1], 'WB04 claimed from its backoff');
        wb_due($s, $a);
        [, , $br2] = wb_work($ctx, $s, $cfg);
        $ctx->eq($br2->calls, 0, 'WB04 its retry never comes: the row is done');
    });

    $ctx->run('WB05 the older left processing by a run that timed out: the newer claims it, and the later stale-lock release leaves it untouched', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Is delivery free? (test)');
        // review finding 3: a lock younger than EventBus::LOCK_TIMEOUT, so consume()'s releaseStale() leaves the row with the dead
        // worker and outside this batch — only the newer's claim can take it (a 400-second lock was released and batched first)
        wb_set($s, $a, ['status' => 'processing', 'locked_by' => 'test-dead-worker', 'locked_at' => gmdate('Y-m-d H:i:s', time() - 60)]);
        $b = wb_in($s, $p, 'To Gulu (test)');
        [, $out, $br] = wb_work($ctx, $s, $cfg);
        $before = wb_ev($s, $a);
        $ctx->t(strpos($out, "event #{$b} answers 1 earlier message(s) (#{$a})") !== false && strpos($out, 'steps aside') === false
                && strpos((string)$before['error'], 'stale lock released') === false, 'WB05 the newer claimed the dead worker\'s row; nothing stepped aside, no lock released', $out);
        $m = new \ReflectionMethod(EventBus::class, 'releaseStale');
        $m->setAccessible(true);
        $m->invoke(new EventBus($s->store()->getPdo()));
        $after = wb_ev($s, $a);
        $ctx->eq([$br->calls, $br->finals, $before['status'], BurstMerge::marks($before['error']), $after['status'], $after['error']],
                 [1, ["Is delivery free? (test)\nTo Gulu (test)"], 'done', [$b], 'done', $before['error']], 'WB05 claimed; the release passes it by');
    });

    $ctx->run('WB06 the newer fails after the claim: its retry still holds the claimed text, found from the seed; likewise after the older stepped aside', function () use ($ctx, $s, $cfg) {
        foreach (['claimed' => true, 'stepped aside' => false] as $how => $newerFirst) {
            wb_quiet($s);
            $p = wb_phone();
            $a = wb_in($s, $p, 'What speeds do you offer? (test)');
            $b = wb_in($s, $p, 'For a home (test)');
            if ($newerFirst) wb_set($s, $b, ['priority' => 2]);
            else wb_set($s, $b, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $a)['created_at']) + 2)]);
            // B's first attempt fails after the claim (its collection throws): a counted failure, as a model timeout would be
            [, $out1, $br1] = wb_work($ctx, $s, $cfg, [], 'collect');
            $eb = wb_ev($s, $b);
            $ctx->eq([$br1->calls, $eb['status'], (int)$eb['attempts'], count(wb_texts($s, $p))], [0, 'failed', 1, 0],
                     "WB06 {$how}: the seed's collection failed — a counted failure, nothing sent", $out1);
            wb_due($s, $b);
            [, , $br2] = wb_work($ctx, $s, $cfg);
            $ctx->eq([$br2->calls, $br2->finals, count(wb_texts($s, $p))], [1, ["What speeds do you offer? (test)\nFor a home (test)"], 1],
                     "WB06 {$how}: the retry's final user turn holds both");
        }
    });

    $ctx->run('WB07 the newer dies: the hand-over, as today (needs_human, the hand-over alert); the older text was carried into it', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Can I pay later? (test)');
        $b = wb_in($s, $p, 'By mobile money (test)');
        wb_set($s, $b, ['priority' => 2, 'attempts' => 4]);
        $alerts = count(wb_texts($s, WB_ALERT));
        [, $out] = wb_work($ctx, $s, $cfg, [], 'collect');
        $eb = wb_ev($s, $b);
        $ctx->eq([$eb['status'], wb_state($s, wb_conv($s, $p)), count(wb_texts($s, WB_ALERT)) > $alerts, BurstMerge::marks(wb_ev($s, $a)['error'])],
                 ['dead', 'needs_human', true, [$b]], 'WB07 the newer died on its last attempt: handed over; the older is marked for it', $out);
    });

    $ctx->run('WB08 the switch turned off mid-burst: an older stepped aside (or was claimed by a newer that then failed) with it on; with it off the newer still gathers both — also at epoch 0', function () use ($ctx, $s, $cfg) {
        $off = ['ai_burst_merge_enabled' => '0'] + $cfg;
        // stepped aside with the switch on, then the newer runs with it off
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hello, the kit? (test)');
        $b = wb_in($s, $p, 'Standard please (test)');
        wb_set($s, $b, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        [, , $br1] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br1->calls, BurstMerge::marks(wb_ev($s, $a)['error'])], [0, [$b]], 'WB08 the older stepped aside with the switch on');
        wb_due($s, $b);
        [, , $br2] = wb_work($ctx, $s, $off);
        $ctx->eq([$br2->calls, $br2->finals], [1, ["Hello, the kit? (test)\nStandard please (test)"]], 'WB08 the switch off: the newer still gathers the older (epoch 0)');
        // claimed with the switch on by a newer that then failed; it retries with the switch off
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Price of the mini? (test)');
        $b = wb_in($s, $p, 'With installation (test)');
        wb_set($s, $b, ['priority' => 2]);
        wb_work($ctx, $s, $cfg, [], 'collect');
        $ctx->eq([wb_ev($s, $a)['status'], BurstMerge::marks(wb_ev($s, $a)['error']), wb_ev($s, $b)['status']], ['done', [$b], 'failed'],
                 'WB08 claimed, then the newer failed');
        wb_due($s, $b);
        [, , $br3] = wb_work($ctx, $s, $off);
        $ctx->eq([$br3->calls, $br3->finals], [1, ["Price of the mini? (test)\nWith installation (test)"]], 'WB08 its retry with the switch off holds both');
    });

    $ctx->run('WB09 cron/event_processor.php holding the older: claimed by it, claimed by the newer before the release, put back to pending with its mark — step 1 stops it; one reply', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Is there a discount? (test)');
        $b = wb_in($s, $p, 'For two kits (test)');
        $bus = new EventBus($s->store()->getPdo());
        // event_processor's claim (its gate check reading false): consume() under its own id, ai.reply not excluded
        $claimed = array_map('intval', array_column($bus->consume(20, 'event_processor-test'), 'id'));
        $ctx->t(in_array($a, $claimed, true) && in_array($b, $claimed, true), 'WB09 control: event_processor\'s consume() claimed both');
        // the worker's batch cannot take them while they are locked: B is released first, and A stays held
        $release = $s->store()->getPdo()->prepare("UPDATE events SET status='pending', locked_by=NULL, locked_at=NULL WHERE id=?");   // event_processor.php's release, verbatim
        $release->execute([$b]);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, $br->finals, wb_ev($s, $a)['status']], [1, ["Is there a discount? (test)\nFor two kits (test)"], 'done'],
                 'WB09 the newer claimed the older while event_processor held it');
        $release->execute([$a]);
        $ctx->eq([wb_ev($s, $a)['status'], BurstMerge::marks(wb_ev($s, $a)['error'])], ['pending', [$b]], 'WB09 the release put it back to pending, its mark kept');
        // a newer message that runs before it, within its window: never claims the carried row again
        $n = wb_in($s, $p, 'Also, delivery? (test)');
        wb_set($s, $n, ['priority' => 2]);
        $sent = count(wb_texts($s, $p));
        [, $out, $br2] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br2->calls, $br2->finals, count(wb_texts($s, $p)) - $sent, wb_ev($s, $a)['status'], BurstMerge::marks(wb_ev($s, $a)['error'])],
                 [1, ['Also, delivery? (test)'], 1, 'done', [$b]], 'WB09 step 1 stops it: no second reply; the newer N never claims it again', $out);
    });

    $ctx->run('WB10 an older O, within 15 minutes before a carried event and more than 15 before its carrier, runs before the carried event again: O does not step aside for it, and is answered on its own', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $o = wb_in($s, $p, 'Good morning (test)');
        $a = wb_in($s, $p, 'I want internet (test)');
        $b = wb_in($s, $p, 'At home (test)');
        wb_age($s, $o, 20 * 60);
        wb_age($s, $a, 10 * 60);
        wb_set($s, $o, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        wb_set($s, $a, ['status' => 'processing', 'locked_by' => 'event_processor-test', 'locked_at' => gmdate('Y-m-d H:i:s')]);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->finals, BurstMerge::marks(wb_ev($s, $a)['error']), wb_ev($s, $o)['status']], [["I want internet (test)\nAt home (test)"], [$b], 'pending'],
                 'WB10 the carrier gathered A only (O outside its window)');
        $s->store()->getPdo()->prepare("UPDATE events SET status='pending', locked_by=NULL, locked_at=NULL WHERE id=?")->execute([$a]);
        wb_due($s, $o);
        wb_due($s, $a);
        [, $out, $br2] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br2->calls, $br2->finals, BurstMerge::marks(wb_ev($s, $o)['error'])], [1, ['Good morning (test)'], []],
                 'WB10 O answered on its own, never stepping aside for the carried A; A stopped by step 1', $out);
    });

    $ctx->run('WB11 step 2\'s states: a newer event done, failed or dead at the older one\'s check does not make it step aside; the older is answered', function () use ($ctx, $s, $cfg) {
        foreach (['done', 'failed', 'dead'] as $st) {
            wb_quiet($s);
            $p = wb_phone();
            $a = wb_in($s, $p, 'Do you install in Mbarara? (test)');
            $b = wb_in($s, $p, 'Thanks (test)');
            wb_set($s, $b, ['status' => $st, 'next_retry_at' => gmdate('Y-m-d H:i:s', time() + 1800)]);
            [, , $br] = wb_work($ctx, $s, $cfg);
            $ctx->eq([$br->calls, $br->finals, BurstMerge::marks(wb_ev($s, $a)['error'])], [1, ['Do you install in Mbarara? (test)'], []],
                     "WB11 a newer event {$st}: the older answers on its own");
        }
    });

    $ctx->run('WB12 the window: a newer event created more than 15 minutes after the older — the older does not step aside, the newer does not claim it; each its own reply', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hello (test)');
        $b = wb_in($s, $p, 'Are you there? (test)');
        wb_age($s, $a, 16 * 60);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, $br->finals, BurstMerge::marks(wb_ev($s, $a)['error'])], [2, ['Hello (test)', 'Are you there? (test)'], []], 'WB12 two turns');
        // the newer handled first: its claim's window leaves the older alone
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Good day (test)');
        $b = wb_in($s, $p, 'Hello? (test)');
        wb_age($s, $a, 16 * 60);
        wb_set($s, $b, ['priority' => 2]);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, $br->finals, BurstMerge::marks(wb_ev($s, $a)['error'])], [2, ['Hello? (test)', 'Good day (test)'], []], 'WB12 two turns, the newer first: not claimed');
        // the window is the setting's
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hello again (test)');
        $b = wb_in($s, $p, 'Still there? (test)');
        wb_age($s, $a, 16 * 60);
        [, , $br] = wb_work($ctx, $s, ['ai_burst_merge_window_minutes' => '20'] + $cfg);
        $ctx->eq([$br->calls, $br->finals], [1, ["Hello again (test)\nStill there? (test)"]], 'WB12 a 20-minute window takes it');
    });

    $ctx->run('WB13 a chain: three messages, each within 15 minutes of the next and more than 15 from first to last, all queued — one reply holding all three', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'One (test)');
        $b = wb_in($s, $p, 'Two (test)');
        $c = wb_in($s, $p, 'Three (test)');
        wb_age($s, $a, 24 * 60);
        wb_age($s, $b, 12 * 60);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, $br->finals, BurstMerge::marks(wb_ev($s, $a)['error']), BurstMerge::marks(wb_ev($s, $b)['error'])],
                 [1, ["One (test)\nTwo (test)\nThree (test)"], [$b], [$c]], 'WB13 the chain followed');
    });

    $ctx->run('WB14 exact marks: typed n steps aside for H; H waits in its backoff; E steps aside for m = 10H+k; m answers E only, and H\'s retry collects n only', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $n = wb_in($s, $p, 'First question (test)');
        $h = wb_in($s, $p, 'Second question (test)');
        wb_set($s, $h, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        wb_work($ctx, $s, $cfg);
        $ctx->eq(BurstMerge::marks(wb_ev($s, $n)['error']), [$h], 'WB14 n stepped aside for H');
        (new EventBus($s->store()->getPdo()))->fail($h, 'test: failed');
        wb_set($s, $h, ['attempts' => 3, 'next_retry_at' => gmdate('Y-m-d H:i:s', time() + 1800)]);
        wb_age($s, $n, 20 * 60);
        wb_age($s, $h, 20 * 60);
        // the next ids: E = 10H+2, m = 10H+3, so m's digits begin with H's
        $s->store()->getPdo()->prepare("UPDATE sqlite_sequence SET seq = ? WHERE name = 'events'")->execute([10 * $h + 1]);
        $e = wb_in($s, $p, 'Third question (test)');
        $m = wb_in($s, $p, 'Fourth question (test)');
        $ctx->eq([$e, $m, strpos((string)$m, (string)$h) === 0], [10 * $h + 2, 10 * $h + 3, true], 'WB14 control: m\'s id begins with H\'s');
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, $br->finals, BurstMerge::marks(wb_ev($s, $e)['error'])], [1, ["Third question (test)\nFourth question (test)"], [$m]], 'WB14 m answered E and itself');
        wb_due($s, $h);
        [, , $br2] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br2->calls, $br2->finals], [1, ["First question (test)\nSecond question (test)"]], 'WB14 H\'s retry: n only — E is not in its turn, and E\'s text is not answered twice');
    });

    // ── a message that asks for a person ─────────────────────────────────────────────────────────────────────────────
    $ctx->run('WB15 "Agent", then a typed message, both queued: "Agent" gets the fixed hand-over and the office line (W.3) with no model call; the second is answered on its own — "operator?" too, and in the tie', function () use ($ctx, $s, $cfg) {
        wb_office($s, true);
        foreach (['Agent' => false, 'operator?' => false, 'Agent (tie)' => true] as $first => $newerFirst) {
            wb_quiet($s);
            $p = wb_phone();
            $a = wb_in($s, $p, $first === 'Agent (tie)' ? 'Agent' : $first);
            $b = wb_in($s, $p, 'My kit is broken (test)');
            if ($newerFirst) wb_set($s, $b, ['priority' => 2]);
            else wb_set($s, $b, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $a)['created_at']) + 2)]);
            $alerts = count(wb_texts($s, WB_ALERT));
            [, $out, $br] = wb_work($ctx, $s, $cfg);
            $sent = wb_texts($s, $p);
            $ctx->eq([$br->calls, $br->finals, BurstMerge::marks(wb_ev($s, $a)['error']), BurstMerge::marks(wb_ev($s, $b)['error'])], [1, ['My kit is broken (test)'], [], []],
                     "WB15 {$first}: never merged; the second answered on its own", $out);
            $ctx->t(count(array_filter($sent, function ($t) { return $t === WB_HAND . "\n\n" . WB_OFFICE; })) === 1 && wb_state($s, wb_conv($s, $p)) === 'needs_human'
                    && count(wb_texts($s, WB_ALERT)) === $alerts + 1, "WB15 {$first}: the fixed hand-over and the office line, needs_human, one hand-over alert");
        }
        wb_office($s, false);
        // the control: one message that holds "Agent" and more keeps today's result
        wb_quiet($s);
        $p = wb_phone();
        wb_in($s, $p, "Agent\nmy kit is broken");
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, $br->finals], [1, ["Agent\nmy kit is broken"]], 'WB15 control: "Agent\\nmy kit is broken" goes to the model as today');
    });

    $ctx->run('WB16 a request for a person last: "How much is the kit?", then "Agent" — one reply, the fixed hand-over and the office line (W.3), no model call; the older marked for the newer — "operator?" too, and in the tie', function () use ($ctx, $s, $cfg) {
        wb_office($s, true);
        foreach (['Agent' => false, 'operator?' => false, 'Agent (tie)' => true] as $last => $newerFirst) {
            wb_quiet($s);
            $p = wb_phone();
            $a = wb_in($s, $p, 'How much is the kit?');
            $b = wb_in($s, $p, $last === 'Agent (tie)' ? 'Agent' : $last);
            if ($newerFirst) wb_set($s, $b, ['priority' => 2]);
            else wb_set($s, $b, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $a)['created_at']) + 2)]);
            $alerts = count(wb_texts($s, WB_ALERT));
            [, $out, $br] = wb_work($ctx, $s, $cfg);
            $sent = wb_texts($s, $p);
            $ctx->eq([$br->calls, count($sent), (string)($sent[0] ?? '') === WB_HAND . "\n\n" . WB_OFFICE, BurstMerge::marks(wb_ev($s, $a)['error']), wb_state($s, wb_conv($s, $p)),
                      count(wb_texts($s, WB_ALERT)) - $alerts, (string)($br->contexts[0]['message'] ?? '')],
                     [0, 1, true, [$b], 'needs_human', 1, 'How much is the kit?' . "\n" . ($last === 'Agent (tie)' ? 'Agent' : $last)],
                     "WB16 {$last}: one hand-over for the burst", $out);
        }
        wb_office($s, false);
    });

    // ── voice ────────────────────────────────────────────────────────────────────────────────────────────────────
    $ctx->run('WB17 voice is left out on both sides: typed A, a voice event V, typed B — B gathers A, V is never stepped aside for, never steps aside, never claimed', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Price please (test)');
        $conv = wb_conv($s, $p);
        $v = (int)(new EventBus($s->store()->getPdo()))->emit('ai.reply', 'conversation', $conv, [
            'channel' => 'sales', 'whatsapp_instance' => 'sj-sales', 'customer_phone' => $p, 'message' => '[voice note] what about the mini (test)',
            'push_name' => 'Sandbox Person', 'wa_message_id' => 'WB-V-' . bin2hex(random_bytes(4)), 'remote_jid' => $p . '@s.whatsapp.net',
            'received_at' => gmdate('c'), 'location' => null, 'origin' => 'voice', 'voice' => ['media_id' => 1, 'seconds' => 4, 'chars' => 30]], 3, 'media_worker');
        $b = wb_in($s, $p, 'Thank you (test)');
        // V and B first, so A's step 2 sees both waiting; then A; then V; then B
        wb_set($s, $v, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        wb_set($s, $b, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        [, , $br1] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br1->calls, BurstMerge::marks(wb_ev($s, $a)['error'])], [0, [$b]], 'WB17 A stepped aside for B, never for the newer voice event V');
        // B before V (priority): B's claim never takes V
        wb_due($s, $v); wb_due($s, $b);
        wb_set($s, $b, ['priority' => 2]);
        [, $out, $br2] = wb_work($ctx, $s, $cfg);
        $ev = wb_ev($s, $v);
        $ctx->eq([$br2->finals[0] ?? null, BurstMerge::marks($ev['error']), $ev['status'], strpos((string)($br2->finals[0] ?? ''), 'what about the mini') === false],
                 ["Price please (test)\nThank you (test)", [], 'done', true], 'WB17 B holds A then B; V carries no mark and had its own turn (answered or handed over, as today)', $out);
    });

    // 5.18.107 (root docs/76 §W.1 step 4, §L W.1 "Voice"; review R4): the two halves WB17 cannot see by itself — a newer
    // voice event alone, and a voice event that runs while a newer typed message waits
    $wbVoice = function (SjSandbox $s, string $p, int $conv, string $text): int {
        return (int)(new EventBus($s->store()->getPdo()))->emit('ai.reply', 'conversation', $conv, [
            'channel' => 'sales', 'whatsapp_instance' => 'sj-sales', 'customer_phone' => $p, 'message' => $text,
            'push_name' => 'Sandbox Person', 'wa_message_id' => 'WB-V-' . bin2hex(random_bytes(4)), 'remote_jid' => $p . '@s.whatsapp.net',
            'received_at' => gmdate('c'), 'location' => null, 'origin' => 'voice', 'voice' => ['media_id' => 1, 'seconds' => 4, 'chars' => 30]], 3, 'media_worker');
    };
    $ctx->run('WB17b a newer voice event alone never makes a typed message step aside: typed A, then a voice event V held back — A is answered with its own text and carries no mark', function () use ($ctx, $s, $cfg, $wbVoice) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Price please (test)');
        $v = $wbVoice($s, $p, wb_conv($s, $p), '[voice note] what about the mini (test)');
        wb_set($s, $v, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        [, $out, $br] = wb_work($ctx, $s, $cfg);
        $ev = wb_ev($s, $a);
        $ctx->eq([$br->calls, $br->finals[0] ?? null, BurstMerge::marks($ev['error']), $ev['status']], [1, 'Price please (test)', [], 'done'],
                 'WB17b A answered alone, carrying no mark: the newer voice event was never stepped aside for', $out);
    });

    $ctx->run('WB17c a voice event never steps aside: V due while a newer typed B waits — V has its own turn and carries no mark; B, made due, is answered alone', function () use ($ctx, $s, $cfg, $wbVoice) {
        wb_quiet($s);
        $p = wb_phone();
        wb_in($s, $p, 'Hello (test)');
        [, $out0, $br0] = wb_work($ctx, $s, $cfg);
        $ctx->eq($br0->calls, 1, 'WB17c control: the opening message was answered first, so nothing older waits', $out0);
        $v = $wbVoice($s, $p, wb_conv($s, $p), '[voice note] what about the mini (test)');
        $b = wb_in($s, $p, 'Thank you (test)');
        wb_set($s, $b, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        [, $out] = wb_work($ctx, $s, $cfg);
        $ev = wb_ev($s, $v); $evb = wb_ev($s, $b);
        // R4 (the voice reply) is off in this sandbox, so V's own turn hands it to a person before the model is asked; what
        // shows it reached that turn past step 2 is its own "in … origin=voice" line, which a stepped-aside event never prints
        $ctx->eq([BurstMerge::marks($ev['error']), $ev['status'], preg_match('/conv \d+: in channel=\w+ len=\d+ origin=voice/', (string)$out),
                  $evb['status'], BurstMerge::marks($evb['error'])],
                 [[], 'done', 1, 'pending', []],
                 'WB17c V carries no mark and reached its own turn (its "in … origin=voice" line), the newer typed B still waiting, unmarked', $out);
    });

    $ctx->run('WB18 F20\'s note: typed A parked by F20 steps aside for B — its error still starts with the note, and VoiceSteps\' f20_text_deferrals still counts it', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hello? (test)');
        $note = 'voice: an earlier voice note is being transcribed';
        (new EventBus($s->store()->getPdo()))->defer($a, 15, $note);   // the writer F20 throws through (WorkerBase → EventBus::defer)
        $b = wb_in($s, $p, 'I sent a voice note (test)');
        wb_set($s, $b, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        wb_due($s, $a);
        wb_work($ctx, $s, $cfg);
        $err = (string)wb_ev($s, $a)['error'];
        $n = (int)$s->store()->getPdo()->query("SELECT COUNT(*) FROM events WHERE event_type = 'ai.reply' AND error LIKE 'voice: an earlier voice note%' AND id = {$a}")->fetchColumn();
        $ctx->eq([strpos($err, $note) === 0, BurstMerge::marks($err), $err, $n], [true, [$b], $note . ' · superseded by #' . $b, 1], 'WB18 the mark added after the note');
    });

    $ctx->run('WB19 a colleague replied in between (a cooldown set): A, the colleague, then B — B claims and collects nothing, and A is dropped by answeredMeanwhile, as today (both orders)', function () use ($ctx, $s, $cfg) {
        foreach ([false, true] as $newerFirst) {
            wb_quiet($s);
            $p = wb_phone();
            $a = wb_in($s, $p, 'Is it available? (test)');
            wb_age($s, $a, 120);
            qf_msg($s->store()->getPdo(), wb_conv($s, $p), ['direction' => 'out', 'role' => 'agent', 'body' => 'Yes it is (test)', 'agent_name' => 'Grace',
                                                            'sent_at' => gmdate('Y-m-d H:i:s', time() - 60), 'created_at' => gmdate('Y-m-d H:i:s', time() - 60)]);
            $b = wb_in($s, $p, 'Great, how much? (test)');
            if ($newerFirst) wb_set($s, $b, ['priority' => 2]);
            [, , $br] = wb_work($ctx, $s, $cfg);
            $ctx->eq([$br->calls, $br->finals, BurstMerge::marks(wb_ev($s, $a)['error']), wb_ev($s, $a)['status']], [1, ['Great, how much? (test)'], [], 'done'],
                     'WB19 ' . ($newerFirst ? 'the newer first' : 'the older first') . ': B alone, A dropped as today');
        }
        // the older stepped aside first, and a colleague replied after it arrived: the newer does not collect it
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Is it available? (test)');
        wb_age($s, $a, 120);
        $b = wb_in($s, $p, 'And the price? (test)');
        wb_set($s, $b, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        wb_work($ctx, $s, $cfg);
        $ctx->eq(BurstMerge::marks(wb_ev($s, $a)['error']), [$b], 'WB19 control: the older stepped aside');
        qf_msg($s->store()->getPdo(), wb_conv($s, $p), ['direction' => 'out', 'role' => 'agent', 'body' => 'Yes it is (test)', 'agent_name' => 'Grace',
                                                        'sent_at' => gmdate('Y-m-d H:i:s', time() - 60), 'created_at' => gmdate('Y-m-d H:i:s', time() - 60)]);
        wb_age($s, $b, 0);
        wb_due($s, $b);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, $br->finals], [1, ['And the price? (test)']], 'WB19 stepped aside, then a colleague: the newer answers alone');
    });

    // ── the pin ───────────────────────────────────────────────────────────────────────────────────────────────────
    $ctx->run('WB20 the pin: an in-area pin then a text — one reply, its prompt holds the pin block with the installation-team line and the no-map rule; out of area the OUTSIDE line; two pins the newer; a pin of its own wins; switch off the pin\'s own turn', function () use ($ctx, $s, $cfg) {
        $hasPin = function (string $prompt, string $coord): bool {
            return strpos($prompt, "LOCATION PIN JUST RECEIVED:") !== false && strpos($prompt, $coord) !== false && strpos($prompt, 'You have NO map') !== false;
        };
        // in area, then a text
        wb_quiet($s);
        $p = wb_phone();
        wb_pin($s, $p, 0.3476, 32.5825, 'Home (test)');
        wb_in($s, $p, 'That is my home (test)');
        [, , $br] = wb_work($ctx, $s, $cfg);
        $pr = (string)($br->prompts[0] ?? '');
        $ctx->eq([$br->calls, $hasPin($pr, '0.3476'), strpos($pr, 'saved for the installation team') !== false], [1, true, true], 'WB20 in area: the block, the team line, no map');
        // out of area
        wb_quiet($s);
        $p = wb_phone();
        wb_pin($s, $p, -1.2921, 36.8219);
        wb_in($s, $p, 'Here (test)');
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->t(strpos((string)($br->prompts[0] ?? ''), 'This point is OUTSIDE our service area') !== false, 'WB20 out of area: the OUTSIDE line');
        // two pins, then a text: the newer
        wb_quiet($s);
        $p = wb_phone();
        wb_pin($s, $p, 0.3101, 32.5501);
        wb_pin($s, $p, 0.4202, 32.6602);
        wb_in($s, $p, 'The second one (test)');
        [, , $br] = wb_work($ctx, $s, $cfg);
        $pr = (string)($br->prompts[0] ?? '');
        $ctx->eq([$br->calls, $hasPin($pr, '0.4202'), strpos($pr, '0.3101') === false], [1, true, true], 'WB20 two pins: the newer');
        // a pin of its own after an older pin: its own wins
        wb_quiet($s);
        $p = wb_phone();
        wb_pin($s, $p, 0.3101, 32.5501);
        wb_pin($s, $p, 0.5303, 32.7703);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $pr = (string)($br->prompts[0] ?? '');
        $ctx->eq([$br->calls, $hasPin($pr, '0.5303'), strpos($pr, '0.3101') === false], [1, true, true], 'WB20 its own pin wins');
        // the switch off: the pin's own turn shows the block
        wb_quiet($s);
        $p = wb_phone();
        $pa = wb_pin($s, $p, 0.3476, 32.5825);
        $pb = wb_in($s, $p, 'There (test)');
        wb_set($s, $pb, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $pa)['created_at']) + 2)]);
        [, , $br] = wb_work($ctx, $s, ['ai_burst_merge_enabled' => '0'] + $cfg);
        $ctx->eq([$br->calls, $hasPin((string)($br->prompts[0] ?? ''), '0.3476'), $hasPin((string)($br->prompts[1] ?? ''), '0.3476')], [2, true, false],
                 'WB20 control, switch off: the pin\'s own turn holds the block, the text\'s does not');
    });

    // ── the budget ─────────────────────────────────────────────────────────────────────────────────────────────
    $ctx->run('WB21 the budget: a single message over 1,500 characters uncut; a newest message over 1,500 with the older merged; an opening burst whose older texts exceed 1,500 drops the oldest whole, and the log counts it', function () use ($ctx, $s, $cfg) {
        $long = function (string $w, int $n) { return trim(str_repeat($w . ' ', $n)); };
        wb_quiet($s);
        $p = wb_phone();
        $one = $long('kit(test)', 180);
        wb_in($s, $p, $one);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([mb_strlen($one) > 1500, $br->finals], [true, [$one]], 'WB21 a single long message reaches the model uncut');
        wb_quiet($s);
        $p = wb_phone();
        $newest = $long('install(test)', 130);
        wb_in($s, $p, 'Short first (test)');
        wb_in($s, $p, $newest);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([mb_strlen($newest) > 1500, $br->finals], [true, ["Short first (test)\n" . $newest]], 'WB21 the newest over 1,500: the older still merged, the newest uncut');
        wb_quiet($s);
        $p = wb_phone();
        $o1 = $long('alpha(test)', 80); $o2 = $long('beta(test)', 80);
        $x = wb_in($s, $p, $o1);
        $y = wb_in($s, $p, $o2);
        $z = wb_in($s, $p, 'Last (test)');
        [, $out, $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([mb_strlen($o1) + mb_strlen($o2) > 1500, mb_strlen($o2) <= 1500, $br->finals], [true, true, [$o2 . "\nLast (test)"]], 'WB21 the oldest dropped whole');
        $ctx->t(strpos($out, "event #{$z} answers 1 earlier message(s) (#{$y}); 1 left out by the 1,500-character budget") !== false, 'WB21 the log line counts it', $out);
    });

    // ── failures, through the one method that runs each query ───────────────────────────────────────────────────────
    $ctx->run('WB22 a step-2 mark write that throws: the older is failed (counted, nothing sent); the newer\'s claim takes it; one reply holds both', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Can I get a quote? (test)');
        $b = wb_in($s, $p, 'For an office (test)');
        wb_set($s, $b, ['next_retry_at' => gmdate('Y-m-d H:i:s', time() + 600)]);
        [, , $br1, ] = wb_work($ctx, $s, $cfg, [], 'mark');
        $ea = wb_ev($s, $a);
        $ctx->eq([$br1->calls, $ea['status'], (int)$ea['attempts'], BurstMerge::marks($ea['error']), count(wb_texts($s, $p))], [0, 'failed', 1, [], 0],
                 'WB22 the mark write failed: a counted failure');
        wb_due($s, $b);
        [, , $br2] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br2->calls, $br2->finals, BurstMerge::marks(wb_ev($s, $a)['error']), wb_ev($s, $a)['status']],
                 [1, ["Can I get a quote? (test)\nFor an office (test)"], [$b], 'done'], 'WB22 the newer claimed it from its backoff');
    });

    // ── the exits, conversation 0, the switch off, South Sudan ─────────────────────────────────────────────────────────
    $ctx->run('WB23 conversation 0 is never checked: two typed events of conversation 0 give two turns, nothing marked, no burst query', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $bus = new EventBus($s->store()->getPdo());
        $ids = [];
        foreach (['Hello (test)', 'Anyone? (test)'] as $t) {
            $ids[] = (int)$bus->emit('ai.reply', 'conversation', 0, ['channel' => 'sales', 'whatsapp_instance' => 'sj-sales', 'customer_phone' => $p, 'message' => $t,
                'push_name' => 'Sandbox Person', 'wa_message_id' => 'WB-0-' . bin2hex(random_bytes(4)), 'remote_jid' => $p . '@s.whatsapp.net',
                'received_at' => gmdate('c'), 'location' => null], 3, 'evo_webhook');
        }
        [, , $br, ] = wb_work($ctx, $s, $cfg, [], '', $q);
        $ctx->eq([$br->calls, BurstMerge::marks(wb_ev($s, $ids[0])['error']), $q], [2, [], []], 'WB23 two turns, nothing read or written');
    });

    $ctx->run('WB24 the switch off: two messages give two replies, as today, and nothing is marked or claimed (the collection still reads)', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'One question (test)');
        $b = wb_in($s, $p, 'Another (test)');
        wb_set($s, $b, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $a)['created_at']) + 2)]);
        [, , $br, ] = wb_work($ctx, $s, ['ai_burst_merge_enabled' => '0'] + $cfg, [], '', $q);
        $ctx->eq([$br->calls, $br->finals, BurstMerge::marks(wb_ev($s, $a)['error']), array_values(array_unique($q))],
                 [2, ['One question (test)', 'Another (test)'], [], ['reread', 'collect']], 'WB24 two turns; only the re-read and the collection ran');
    });

    $ctx->run('WB25 South Sudan: with ai_burst_merge_enabled stored as \'1\', two typed messages give two replies, nothing is marked, and no burst query is issued', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hello (test)');
        $b = wb_in($s, $p, 'Price? (test)');
        wb_set($s, $b, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $a)['created_at']) + 2)]);
        StaffJobsGate::reset();
        [, , $br, ] = wb_work($ctx, $s, ['tenant_profile' => 'south-sudan', 'currency_code' => 'SSP', 'timezone' => implode('/', ['Africa', 'Juba']), 'ai_burst_merge_enabled' => '1'] + $cfg, [], '', $q);
        StaffJobsGate::reset();
        $ctx->eq([$br->calls, BurstMerge::marks(wb_ev($s, $a)['error']), $q], [2, [], []], 'WB25 two turns, no query');
    });

    $ctx->run('WB26 the exits, as today: a listed number (Part X), a human pause, a colleague\'s reply after both — no reply to either message, nothing marked', function () use ($ctx, $s, $cfg) {
        // a listed number
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hi (test)');
        $ctx->t((new NoAiList($s->store()->getPdo(), $s->cfg, $s->data))->add($p, 'test: listed', 'Sandbox Admin')['ok'] ?? false, 'WB26 control: the number is listed');
        $b = wb_in($s, $p, 'Hello? (test)');
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, count(wb_texts($s, $p)), BurstMerge::marks(wb_ev($s, $a)['error'])], [0, 0, []], 'WB26 a listed number: nothing sent, nothing marked');
        // a human pause
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hi (test)');
        $b = wb_in($s, $p, 'Hello? (test)');
        (new ConversationService($s->data, $s->store()->getPdo()))->markHumanHandling(wb_conv($s, $p));
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, count(wb_texts($s, $p)), BurstMerge::marks(wb_ev($s, $a)['error']), wb_ev($s, $a)['status']], [0, 0, [], 'pending'], 'WB26 a human pause: both parked, nothing marked');
        // a colleague's reply after both
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Hi (test)');
        $b = wb_in($s, $p, 'Hello? (test)');
        wb_age($s, $a, 120); wb_age($s, $b, 90);
        qf_msg($s->store()->getPdo(), wb_conv($s, $p), ['direction' => 'out', 'role' => 'agent', 'body' => 'Hello (test)', 'agent_name' => 'Grace',
                                                        'sent_at' => gmdate('Y-m-d H:i:s', time() - 30), 'created_at' => gmdate('Y-m-d H:i:s', time() - 30)]);
        [, , $br] = wb_work($ctx, $s, $cfg);
        $ctx->eq([$br->calls, count(wb_texts($s, $p)), BurstMerge::marks(wb_ev($s, $a)['error'])], [0, 0, []], 'WB26 a colleague replied after both: both dropped');
    });

    $ctx->run('WB27 the log names the conversation and the event ids, never the phone or the text', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Secret words alpha (test)');
        $b = wb_in($s, $p, 'Secret words beta (test)');
        wb_set($s, $b, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $a)['created_at']) + 2)]);
        [, $out] = wb_work($ctx, $s, $cfg);
        $lines = array_values(array_filter(explode("\n", $out), function ($l) { return strpos($l, 'steps aside') !== false || strpos($l, 'earlier message') !== false; }));
        $conv = wb_conv($s, $p);
        $ctx->t(count($lines) === 2 && strpos($lines[0], "conv {$conv}: event #{$a} steps aside for the newer message #{$b}") !== false
                && strpos($lines[1], "conv {$conv}: event #{$b} answers 1 earlier message(s) (#{$a})") !== false, 'WB27 the two lines', $out);
        $ctx->t(strpos($out, substr($p, -9)) === false && strpos($out, 'Secret words') === false, 'WB27 no phone, no text');
    });

    $ctx->run('WB28 the newer claims the older, fails, and dies while the assistant-off list cannot be read: §X.5 — no hand-over, one central alert; the older stays marked for it', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'Do you have stock? (test)');
        $b = wb_in($s, $p, 'Of the standard kit (test)');
        wb_set($s, $b, ['priority' => 2, 'attempts' => 3]);
        wb_work($ctx, $s, $cfg, [], 'collect');
        $ctx->eq([wb_ev($s, $a)['status'], BurstMerge::marks(wb_ev($s, $a)['error']), wb_ev($s, $b)['status'], (int)wb_ev($s, $b)['attempts']], ['done', [$b], 'failed', 4],
                 'WB28 claimed, then the newer failed with one attempt left');
        $pdo = $s->store()->getPdo();
        // the list unreadable, as a 092 that failed to apply leaves it; the legacy rename re-checks no view (the book has a stale one)
        $pdo->exec('PRAGMA legacy_alter_table = ON');
        $pdo->exec('ALTER TABLE wa_no_ai RENAME TO wa_no_ai_wb_hidden');
        try {
            wb_due($s, $b);
            $central = count(wb_texts($s, WB_ALERT));
            [, $out] = wb_work($ctx, $s, $cfg);
            $ctx->eq([wb_ev($s, $b)['status'], wb_state($s, wb_conv($s, $p)) === 'needs_human', count(wb_texts($s, WB_ALERT)) - $central, count(wb_texts($s, $p))],
                     ['dead', false, 1, 0], 'WB28 dead on its last attempt: no hand-over, one central alert, nothing to the customer', $out);
        } finally {
            $pdo->exec('ALTER TABLE wa_no_ai_wb_hidden RENAME TO wa_no_ai');
            $pdo->exec('PRAGMA legacy_alter_table = OFF');
        }
    });

    // Found by test_voice_ack F02/F03: `\BurstMerge::marks($this->burst()->…)` looks the class up before its argument
    // runs, so a class loaded lazily inside burst() was not there yet in a fresh process — every Uganda typed reply
    // failed, the switch on or off. The cases above share this process, where wb_sb() has loaded BurstMerge already.
    $ctx->run('WB29 a fresh process, its classes loaded as run_worker.php loads them (nothing has loaded BurstMerge first): two typed messages still give one reply holding both', function () use ($ctx, $s, $cfg) {
        wb_quiet($s);
        $p = wb_phone();
        $a = wb_in($s, $p, 'How much is the kit? (test)');
        $b = wb_in($s, $p, 'And the installation? (test)');
        wb_set($s, $b, ['created_at' => gmdate('Y-m-d H:i:s', UtcClock::parse((string)wb_ev($s, $a)['created_at']) + 2)]);
        $before = count(wb_texts($s, $p));
        $cf = $ctx->dir('wb29') . '/cfg.json';
        file_put_contents($cf, json_encode($cfg));
        $out = [];
        exec(sprintf('%s %s --tree=%s --data=%s --cfg=%s --canned=%s 2>&1', escapeshellarg(PHP_BINARY), escapeshellarg(__DIR__ . '/wb_drive.php'),
                     escapeshellarg($ctx->tree()), escapeshellarg($s->data), escapeshellarg($cf), escapeshellarg('WB29 the answer (test).')), $out, $rc);
        $all = implode("\n", $out);
        $j = json_decode((string)end($out), true);
        $ctx->t($rc === 0 && is_array($j), 'WB29 the fresh process ran to its end', substr($all, 0, 600));
        if (!is_array($j)) return;
        $ctx->eq([in_array('workers/AiReplyWorker.php', (array)$j['files'], true), $j['pre'], $j['after']], [true, false, true],
                 'WB29 control: run_worker.php\'s files loaded, BurstMerge absent before the worker file and present after it');
        $sent = array_slice(wb_texts($s, $p), $before);
        $ea = wb_ev($s, $a);
        $ctx->eq([(int)($j['run']['failed'] ?? -1), $j['finals'], count($sent), $ea['status'], BurstMerge::marks($ea['error']), wb_ev($s, $b)['status']],
                 [0, ["How much is the kit? (test)\nAnd the installation? (test)"], 1, 'done', [$b], 'done'],
                 'WB29 one turn holding both, one reply, nothing failed', substr((string)$j['log'], 0, 600));
        $ctx->t(strpos((string)$j['log'], "event #{$a} steps aside for the newer message #{$b}") !== false
                && strpos((string)$j['log'], 'not found') === false, 'WB29 the step-2 log line, and no class missing');
    });
}];
