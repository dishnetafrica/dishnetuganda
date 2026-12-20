<?php
declare(strict_types=1);

require_once dirname(__DIR__) . '/lib/ContactOptOut.php';
// 5.18.107 (root docs/76 §W.1): loaded with the worker, not on first use — `\BurstMerge::marks($this->burst()->…)`
// looks the class up before its argument runs, so a lazy load inside burst() came too late in a fresh process.
require_once dirname(__DIR__) . '/lib/BurstMerge.php';

/**
 * AiReplyWorker — turns a queued inbound WhatsApp message into a reply.
 *
 * Consumes 'ai.reply' events emitted by evo_webhook_v2.php. This is where the
 * slow work lives, so the webhook can answer Evolution immediately.
 *
 * Per message:
 *   1. identify the customer from their number
 *   2. gather the context this channel's role needs
 *   3. ask ShopBot's AI for a reply
 *   4. send it through Evolution on the same number the customer used
 *
 * Retry safety: the Evolution send is the LAST thing that happens, and once it
 * has succeeded this method never throws. A retry after a successful send
 * would message the customer twice, which is worse than losing a log line.
 *
 * PHP 7.4 compatible.
 */
class AiReplyWorker extends WorkerBase
{
    /** wa_messages.media_url tag marking a flyer send, for the cooldown query. */
    const FLYER_MEDIA_TAG = 'flyer:plans';
    /** Same idea per named photo, so the same picture is never sent twice. */
    const PHOTO_MEDIA_TAG = 'dishnet:photo:';

    private EvolutionApiService $evo;
    private DishNetTools $tools;
    private DishNetAiBrain $brain;
    private $convSvc;
    /** @var array|null FlyerAsset::find() result, resolved once per run */
    private $flyer;
    /** Where the photo library lives; the worker resolves names against it. */
    private string $photoDir = '';
    /** The data directory this worker runs against (5.18.50: the J8 staff check needs it for the tenant). */
    private string $dataDir = '';
    /** @var array|false|null J8: ['tenant' => TenantProfile] on Uganda, false elsewhere, null until first asked */
    private $staffCheck = null;

    public function __construct($store, array $config, int $maxRun = 55, int $batch = 10)
    {
        parent::__construct($store, $config, $maxRun, $batch);

        $root = dirname(__DIR__);
        require_once $root . '/lib/EvolutionApiService.php';
        require_once $root . '/lib/DishNetTools.php';
        require_once $root . '/lib/ConversationService.php';
        require_once $root . '/lib/LineOwner.php';
        require_once $root . '/lib/AutomationPolicy.php';
        require_once $root . '/lib/DishNetAiBrain.php';
        require_once $root . '/lib/KnowledgeBase.php';
        require_once $root . '/lib/FlyerAsset.php';
        require_once $root . '/lib/UtcClock.php';

        // Same override the tools and crons honour, so tests and one-shots can
        // point the worker at their own data directory.
        $dataDir = getenv('DN_DATA_DIR') ?: getDataDir($root);

        // 5.18.86 (docs/65 §I): forStore() is the constructor's service unless the channel registry is on (Uganda, behind
        // multi_number_channels_enabled); then a channel id resolves through wa_channels.
        $this->evo   = EvolutionApiService::forStore($config, $this->pdo, $dataDir);
        $this->evo->useStaffStore($store);   // 5.18.90 (docs/65 §AD): the salesperson numbers' owners, for the policy
        $this->tools = new DishNetTools($store, $config, $root);
        // One brain, one knowledge base: the same approved answers the website
        // chat uses ride into the shared system prompt. Empty (legacy) when
        // migration 064 has not been seeded.
        $config['knowledge_block'] = KnowledgeBase::promptBlock($store->getPdo(), KnowledgeBase::answerLimit($config));
        // Only when an image actually exists is the model offered <<FLYER>> —
        // otherwise the prompt is unchanged and the AI cannot promise an
        // attachment nothing would send.
        $this->flyer = FlyerAsset::find($config, $dataDir);
        if ($this->flyer !== null) {
            $config['flyer_available'] = '1';
        }
        // Named photos the operator dropped in <dataDir>/photos. An empty
        // folder leaves photo_block as '' and the model is never told the
        // action exists — the same absence story the flyer uses.
        if (!class_exists('MediaLibrary')) {
            $pl = __DIR__ . '/../lib/MediaLibrary.php';
            if (is_file($pl)) require_once $pl;
        }
        $this->photoDir = $dataDir;
        $this->dataDir  = $dataDir;
        if (class_exists('MediaLibrary')) {
            $config['photo_block'] = \MediaLibrary::promptBlock($dataDir);
        }
        $this->brain = new DishNetAiBrain($config);
        // 5.18.107 (root docs/76 §W.2): absolute rule 8, STAY ON DISHNET TOPICS, on Uganda only (TopicRule::applies; no
        // setting turns it on, and South Sudan's prompts stay byte for byte)
        if (!class_exists('TopicRule')) require_once dirname(__DIR__) . '/lib/TopicRule.php';
        $this->brain->setTopicRule(\TopicRule::applies($config, $dataDir));
        $this->config = $config;

        $this->convSvc = new ConversationService($dataDir, $this->pdo);
    }

    protected function getEventTypes(): array
    {
        // 5.18.104 (root docs/73 §H.3.15): on Uganda the voice note's instant acknowledgement (P5) rides this worker too;
        // every other install consumes exactly what 5.18.103 did.
        try {
            require_once dirname(__DIR__) . '/lib/StaffJobsGate.php';
            // 5.18.107 (root docs/76 §X.4): on Uganda the assistant-off alert the webhook raises is this worker's too
            if (\StaffJobsGate::applies($this->config, $this->dataDir !== '' ? $this->dataDir : null)) return ['ai.reply', 'ai.voice_ack', 'wa.no_ai_alert'];
        } catch (\Throwable $e) { /* the 5.18.103 list */ }
        return ['ai.reply'];
    }

    /**
     * J8: is this the whole international number of an ACTIVE DishNet staff account? Only on Uganda; false on every
     * other install and whenever the check cannot be made, which is the 5.18.49 behaviour.
     */
    private function isStaffNumber(string $phone): bool
    {
        if ($this->staffCheck === null) {
            $this->staffCheck = false;
            try {
                $root = dirname(__DIR__);
                require_once $root . '/lib/StaffJobsGate.php';
                if (\StaffJobsGate::applies($this->config, $this->dataDir)) {
                    require_once $root . '/lib/StaffDirectory.php';
                    require_once $root . '/lib/TenantProfile.php';
                    $this->staffCheck = ['tenant' => \TenantProfile::current($this->config, $this->dataDir)];
                }
            } catch (\Throwable $e) {
                $this->staffCheck = false;
            }
        }
        if ($this->staffCheck === false) return false;
        try {
            return \StaffDirectory::activeStaffByPhone($this->store->load('retailers.json') ?? [], $phone, $this->staffCheck['tenant']) !== null;
        } catch (\Throwable $e) {
            return false;
        }
    }

    /**
     * Batch 0 (docs/55 defect c): the ids the guard's log lines and audit rows carry for the turn in hand.
     *
     * The sales channel's context is built by BrainContext, which deliberately strips conversation_id and
     * the customer id — they are our database keys, not something the model needs (BrainContext::NEVER_PRESENT).
     * Reading them off that context recorded conversation 0 and customer 0 for every sales turn. They are kept
     * here instead: set by buildContext() once identity is resolved, cleared at the start of every event, and
     * never part of the brain's input. The legacy channels still carry them in the context; the helpers below
     * fall back to that, so support and account record exactly what they recorded before.
     *
     * 5.18.86 (docs/65 §I): with the channel registry on, channel_id too — the guard's audit row names the number's
     * channel, which for a second sales number is not the role the brain was told.
     *
     * @var array{conversation_id?:int,customer_id?:int,channel_id?:string}
     */
    private array $turnIds = [];

    /**
     * 5.18.89 (docs/65 §AA): the salesperson whose own number this turn arrived on, or null — always null with the
     * registry off and on every department number. Resolved once per turn; the persona (D3), the hand-over (D4) and
     * the lead (D5) all read it, so all three agree on who it is.
     */
    private ?\LineOwner $lineOwner = null;

    /**
     * 5.18.107 (root docs/76 §E.1): Part K's answer for this turn — QuoteInPlay::forPhone()'s array for a live quotation,
     * 'unknown' on a doubt (the turn is then today's), null otherwise; always null off Uganda or with
     * quoted_no_prices_enabled off. Read once in buildContext(), reset at the start of every event. Part Q reads it too.
     * @var array|string|null
     */
    private $quotedAnswer = null;
    /** @var array|null 5.18.108 (root docs/77 §QF.6.1): the full layout's options placed this turn — n, option, kit, plan names */
    private $qfOpts = null;
    /** @var array|null 5.18.109 (root docs/81 §Y.3 C5): the client's services as buildContext read them this turn, kept for Part E */
    private $ecRows = null;
    /** 5.18.109 (root docs/81 §Y.7): this turn's role, for Part E's alert text */
    private string $ecRole = '';
    /** @var array|null 5.18.109 (root docs/81 §Z.2.2, VU-30): the sales BrainContext::build input [state, in], kept for Part U's recompute */
    private $usInput = null;
    /** @var bool 5.18.109 (root docs/81 §Z.2.2): Part U read the services strictly this turn, so its list decides for Part E, empty or not */
    private bool $usStrict = false;
    /** @var array|null 5.18.109 (root docs/81 §Z.2.2): the rows Part E's own read returned this turn, for Part U's recompute */
    private $ecRead = null;
    /** 5.18.107 (root docs/76 §E.2.3-§E.2.5): what this turn's Part K step decided, for the alert after the send; null: no step ran. */
    private ?array $quotedTurnState = null;
    /** 5.18.107 (root docs/76 §E.4): the alert's recipient, resolved once a turn; {salesperson} reads the same answer. */
    private ?array $quotedRecipientMemo = null;
    /** 5.18.107 (root docs/76 §E.2.3): the customer's own number, a known number for the floor. Never logged. */
    private string $quotedPhone = '';
    /**
     * 5.18.107 (root docs/76 §D.2): Part Q — the raw getProducts rows this turn loaded, as salesCatalogue() returns them (ids
     * kept), on every number that loaded a catalogue. Kept BESIDE the context, never written back into it: the legacy
     * $ctx['products'] of the support and accounts numbers stays as it was. The offer flag, the builder in guardReply() and
     * the guard's figures all read these same rows. Null: no catalogue this turn.
     */
    private ?array $quoteRows = null;
    /** 5.18.107 (root docs/76 §D.4): this turn's offer flag (turn.quotation_offer), computed once in buildContext(). */
    private bool $quoteOffer = false;
    /** 5.18.107 (root docs/76 §D.6): the block's one-time sums and totals with the first month, the guard's own list. */
    private array $quoteFigures = [];

    private function turnConversationId(array $ctx): int
    {
        return (int)($this->turnIds['conversation_id'] ?? ($ctx['conversation_id'] ?? 0));
    }

    private function turnCustomerId(array $ctx): int
    {
        return (int)($this->turnIds['customer_id'] ?? ($ctx['customer']['id'] ?? 0));
    }

    protected function handle(array $event): void
    {
        // 5.18.104 (root docs/73 §H.3.15): an acknowledgement event is P5's decision, before anything below reads the payload.
        if (($event['event_type'] ?? '') === 'ai.voice_ack') { $this->handleVoiceAck($event); return; }
        // 5.18.107 (root docs/76 §X.4): the assistant-off alert is its own handler, before the required-fields check below,
        // which would drop it for having no message
        if (($event['event_type'] ?? '') === 'wa.no_ai_alert') { $this->handleNoAiAlert($event); return; }
        $this->turnIds = [];
        $this->lineOwner = null;
        // 5.18.107 (root docs/76 §E): Part K's per-turn state starts empty on every event
        $this->quotedAnswer = null; $this->quotedTurnState = null; $this->quotedRecipientMemo = null; $this->quotedPhone = '';
        // 5.18.107 (root docs/76 §D.4): and so does Part Q's
        $this->quoteRows = null; $this->quoteOffer = false; $this->quoteFigures = [];
        $this->qfOpts = null;   // 5.18.108 (root docs/77 §QF.6.1): and Part QF's options of the block placed this turn
        $this->ecRows = null; $this->ecRole = '';   // 5.18.109 (root docs/81 §Y.3): and Part E's kept services list and role
        $this->usInput = null; $this->usStrict = false; $this->ecRead = null;   // 5.18.109 (root docs/81 §Z.2.2): and Part U's
        $p       = $event['_payload'] ?? [];
        $channel = (string)($p['channel'] ?? '');
        $phone   = (string)($p['customer_phone'] ?? '');
        $message = (string)($p['message'] ?? '');
        $convId  = (int)($event['entity_id'] ?? 0);

        if ($channel === '' || $phone === '' || $message === '') {
            $this->log('warn', 'ai.reply event missing required fields — dropping');
            return;   // not retryable; a retry cannot make the payload valid
        }

        // 5.18.107 (root docs/76 §W.1 step 1): on Uganda a typed message re-reads its own row first. A mark naming another
        // event — whatever this row's status — means a newer message has taken its text into one reply: nothing to send.
        // A read that fails propagates (a counted failure, never WorkerDefer).
        $burstOn = $this->burstApplies($event, $p, $convId);
        if ($burstOn && $this->burstCarried($event, $convId)) return;

        // 5.18.50 (docs/44 J8): on Uganda a colleague's number is never answered by the AI. The webhook stops these
        // before they are queued; this catches one queued before the deploy, or by any other route. No number logged.
        if ($this->isStaffNumber($phone)) {
            $this->log('info', "conv {$convId}: a colleague's number — kept for the team, not answered by the AI");
            return;
        }

        // 5.18.107 (root docs/76 §X.3, §X.5): on Uganda a number on the assistant-off list is never answered — no model
        // call, no typing, no reply, no hand-over — and the event is settled done. Its salesperson is told under the
        // webhook's key and cooldown, so an event queued before the deploy is still reported, and never twice. A list that
        // cannot be read throws here, before the brain: the attempt is counted and onDead decides (never WorkerDefer).
        if ($this->noAiHolds($channel, $phone, $convId)) return;

        // 5.18.90 (docs/65 §AD): one of DishNet's own numbers — a department's or a salesperson's line, or on a
        // salesperson's number a line owner or an internal alert number — is never answered by the assistant: no reply,
        // no typing, no lead, no hand-over, and no retry. The webhook stops these before they are queued; this catches one
        // queued before the deploy, by the media worker, or by any other route. Registry off: never true. No number logged.
        if ($this->evo->registryOn()) {
            $own = $this->evo->automationPolicy()->senderClass($channel, $phone);
            if ($own !== '') {
                $this->log('info', "conv {$convId}: a DishNet number ({$own}) on channel {$channel} — kept for the team, not answered by the AI");
                return;
            }
        }

        // 5.18.109 (root docs/81 §Y.3): Part E's own-claim look-up — a re-run of an event that already claimed goes to A1,
        // before the reply route, the human pause and answeredMeanwhile. Uganda only; a local read; no switch read.
        if ($this->ecOwnClaim($event, $channel, $phone, $convId)) return;

        // 5.18.86 (docs/65 §I, §J): which number this is, and whether a reply may leave on it. With the channel registry
        // off — the default, and every install but Uganda — the channel IS the role, exactly as before, and nothing here
        // runs. With it on, the channel id resolves through wa_channels to the role the brain plays and to the instance a
        // reply leaves on, and that instance must be the one this message arrived on. On any doubt nothing is sent: a
        // person is told, and the customer gets no holding line from a number that may not be the one they wrote to.
        $role = $this->replyRoleOrRefuse($channel, (string)($p['whatsapp_instance'] ?? ''), $convId, $phone);
        if ($role === null) return;
        // 5.18.89 (docs/65 §AA): a salesperson's own number? Only the registry can say, so off it is never asked.
        if ($this->evo->registryOn()) {
            $this->lineOwner = \LineOwner::of($this->evo->channelContext($channel), $this->store, $this->config,
                                              $this->dataDir !== '' ? $this->dataDir : null);
            // 5.18.90 (docs/65 §AD): the automated-send policy, read fresh, before the model is asked or anything shown.
            if ($this->refusedByPolicy($this->evo->automationPolicy()->refusal($channel, $phone), $convId, $channel, $phone)) return;
        }

        // A colleague has this conversation. The question is not dropped —
        // "human active, skipping AI" acked the event, and that is how a
        // customer's follow-up went unanswered by anyone. It is parked and
        // comes back when the pause ends, unless somebody answered it by then.
        if ($convId > 0) {
            $wait = $this->humanPauseRemaining($convId);
            if ($wait > 0) {
                $this->parkBehindHuman($event, $convId, $wait);   // throws WorkerDefer, or drops
                return;
            }
            if ($this->answeredMeanwhile($event, $convId)) {
                $this->log('info', "conv {$convId}: a colleague replied after this message arrived — nothing to add");
                return;
            }
        }

        // 5.18.107 (root docs/76 §W.1 step 2): with ai_burst_merge_enabled, a typed message steps aside for a newer typed
        // one of this conversation that has not run yet — it will gather this text — unless this one asks for a person.
        if ($burstOn && $this->burstStepAside($event, $convId, $message)) return;

        // 5.18.104 (root docs/73 §H.3.12, F20 and R-13): on Uganda, where R4 answers this number's voice notes, a typed
        // message waits for an earlier voice note still being heard, and a voice turn that comes up after a later message
        // was answered, or after R4 was switched off, goes to a person. Off Uganda nothing here runs.
        $voiceTurn = $this->voiceUg() && (string)($p['origin'] ?? '') === 'voice';
        if ($this->voiceUg() && !$voiceTurn && $convId > 0) $this->waitForEarlierVoice($event, $convId, $channel);
        if ($voiceTurn && $convId > 0 && $this->voiceAnsweredOutOfOrder($p, $convId)) {
            $this->escalate($convId, $channel, $phone,
                'a voice note arrived before a message that has already been answered — read its transcript in the Inbox', true);
            return;
        }

        // One line per message: enough to trace the pipeline, no content.
        // 5.18.104 (root docs/73 §H.3.12 (d)): a transcript says so.
        $this->log('info', sprintf('conv %d: in channel=%s len=%d%s', $convId, $channel, mb_strlen($message),
            (string)($p['origin'] ?? '') === 'voice' ? ' origin=voice' : ''));

        // Let the customer see something is happening while the model thinks.
        // 5.18.109 (root docs/81 §Y.3): not inside Part E's own window, where nothing follows the typing indicator
        if (!$this->ecTypingHeld($role, $convId)) $this->evo->sendTyping($channel, $phone);

        // 5.18.107 (root docs/76 §W.1 step 3): the newest message gathers the burst, immediately before the context is built
        // — the claim behind ai_burst_merge_enabled, the collection whenever the Uganda gate holds. The turn's message
        // becomes the older texts, oldest first, then this one; an older pin is carried when this message has none.
        if ($burstOn) [$message, $p] = $this->burstGather($event, $p, $convId, $message);

        // The brain is told the ROLE (5.18.86): for the three department numbers it is the channel itself, as always.
        $context = $this->buildContext($role, $phone, $message, $p, $convId);
        if ($this->evo->registryOn()) $this->turnIds['channel_id'] = $channel;   // for the guard's audit row, never the brain

        // 5.18.104 (root docs/73 §H.3.12, R-13): a voice turn re-checks R4 on the configuration read again now, never the
        // worker's start-time one (B13-03), immediately before the brain is asked. Off now: a person, no AI answer.
        if ($voiceTurn && !$this->voiceReplyStillOn($channel)) {
            $this->escalate($convId, $channel, $phone,
                'a voice note arrived while the assistant answered voice notes; that is off now — read its transcript in the Inbox', false);
            return;
        }
        // 5.18.109 (root docs/81 §Y.3, §R.3 E-01): Part E's check, before Part QF's YES check (QF58) and the model — an
        // existing customer gets one fixed reply and staff are told, or, inside the window, nothing. False: the turn is the
        // assistant's, exactly as before. Throws ExistingCustomerSendFailed when its send certainly did not go.
        if ($this->existingCustomerTurn($event, $role, $channel, $phone, $convId, $context)) return;
        // 5.18.109 (root docs/81 §Z.2.2, VU-10): Part U's recompute — when Part E's own read succeeded after Part U's failed,
        // or on the accounts number, the standing comes from its rows. No request; nothing of Part QF's is touched.
        $context = $this->usRecompute($role, $context);

        // 5.18.108 (root docs/77 §QF.6.2, §QF.12): Part QF's payment and YES check — after buildContext (Part K's answer is
        // read there) and the voice turn's re-check, before the model is asked. A hit is fixed text whose hand-over follows
        // the send on its own key; the model is never called. Any doubt or read error: no hit, and the turn is today's.
        $ai = $this->quotationYesTurn($convId, $channel, $phone, $message, $voiceTurn);
        if ($ai === null) $ai = $this->askBrain($context);
        if ($ai === null) {
            // Throw: EventBus retries with backoff. The customer has not been
            // messaged yet, so a retry is safe.
            throw new \RuntimeException('AI brain did not return a reply');
        }

        $reply = trim((string)($ai['reply'] ?? ''));
        if ($reply === '') {
            $this->log('warn', 'AI returned an empty reply — escalating instead');
            $this->escalate($convId, $channel, $phone, 'AI produced no reply');
            return;
        }

        // ── Point of no return ───────────────────────────────────────────
        $send = $this->evo->sendText($channel, $phone, $reply, ContactOptOut::CLASS_REPLY);
        if (\EvolutionApiService::policyRefused($send)) {
            // 5.18.90 (docs/65 §AD): refused at the send itself — nothing left, from any number. Never a retry.
            // 5.18.108 (root docs/77 §QF.6.7): a YES or payment turn's record, so its hand-over keeps its own key
            $this->refusedByPolicy(\EvolutionApiService::policyReason($send), $convId, $channel, $phone, is_array($ai['cq_yes'] ?? null) ? $ai['cq_yes'] : null);
            return;
        }
        // 5.18.108 (root docs/77 §QF.6.7): a YES or payment turn whose fixed reply an opt-out suppressed goes to a person on the
        // turn's own key, with the combined reason; its own log line, no text and no number
        if (!empty($send['suppressed']) && $this->voiceUg() && is_array($ai['cq_yes'] ?? null)) {
            $this->log('info', "conv {$convId}: YES or payment reply not sent — opted out; handed to a person");
            $this->escalateYes($convId, $channel, $phone, $this->yesReason($ai['cq_yes'], 'optout'), $this->yesKey($convId, $ai['cq_yes']), true);
            return;
        }
        // 5.18.107 (root docs/76 §J F-7): on Uganda a reply an opt-out suppressed is final — no retry, so the model is not
        // asked again. The team is told once (needs_human, the staff alert) and no holding line is tried. No number logged.
        if (!empty($send['suppressed']) && $this->voiceUg()) {
            $this->log('info', "conv {$convId}: the reply was not sent — this number has opted out of automatic messages; handed to a person");
            $this->escalate($convId, $channel, $phone, 'no reply sent: this number has opted out of automatic messages', true);
            return;
        }
        if (!$send['ok']) {
            // 5.18.54 (docs/46 row 31, N-1), Uganda: throwing hands the event back to EventBus, which asks the AI again
            // and sends again. When the reply may already have reached the customer, that is a second answer: a person
            // takes over instead, and no holding line is sent on top of it.
            if (\EvolutionApiService::mayHaveBeenSent($send) && $this->noResendAfterDoubt()) {
                $this->log('warn', "conv {$convId}: the reply may have been sent (no answer from WhatsApp); not sent again");
                // 5.18.108 (root docs/77 §QF.6.7): a YES or payment turn on its own key, with the combined reason
                if (is_array($ai['cq_yes'] ?? null)) {
                    $this->escalateYes($convId, $channel, $phone, $this->yesReason($ai['cq_yes'], 'uncertain'), $this->yesKey($convId, $ai['cq_yes']), true);
                    return;
                }
                $this->escalate($convId, $channel, $phone,
                    'the reply may not have reached the customer; check the chat before answering', true);
                return;
            }
            throw new \RuntimeException('Evolution send failed: ' . $send['error']);
        }

        // Everything past here is bookkeeping. Never throw — the customer has
        // already received the message and must not receive it again.
        try {
            // Claim our own echo in the webhook's dedupe table, first thing.
            //
            // Evolution posts every outbound message back as fromMe, and the
            // webhook now reads an unrecognised fromMe message as a colleague
            // typing on the handset — which stands the AI down. Our own reply
            // must never look like that. Storing it below already dedupes it,
            // but the echo is a separate HTTP request that could in principle
            // arrive first; claiming the id here means it is dropped at the
            // webhook's idempotency check before it can be misread.
            $this->claimOwnEcho($send, $channel, 'ai.reply');

            if ($convId > 0) {
                $this->convSvc->storeMessage($convId, [
                    'direction'  => 'out',
                    'role'       => 'assistant',
                    'body'       => $reply,
                    'agent_name' => 'DishNet AI',
                    // Evolution echoes every outbound message back through the
                    // webhook, including this one. storeMessage dedupes on
                    // wa_message_id, so recording the id Evolution just gave us
                    // is what stops the echo landing as a second copy.
                    'wa_message_id' => (string)($send['data']['key']['id'] ?? '') ?: null,
                    // 5.18.108 (root docs/77 §QF.6.1, §QF.7.3): today's string, byte for byte — or, under the full layout on
                    // Uganda, an array (encoded once) with own_len and, where they apply, cq and cq_yes
                    'metadata'   => $this->replyMeta($channel, $ai, $reply),
                ]);
            }
            // A named photo the model asked for. Before the flyer, because a
            // customer who asked to see the kit wants the kit, not the price
            // list.
            if (!empty($ai['photo'])) {
                $this->maybeSendPhoto($convId, $channel, $phone, (string)$ai['photo']);
            }
            if (!empty($ai['doc'])) {
                $this->maybeSendDocument($convId, $channel, $phone, (string)$ai['doc']);
            }

            // After the text, so a retry of a failed text send can never have
            // already delivered the image once.
            if (!empty($ai['send_flyer'])) {
                $this->maybeSendFlyer($convId, $channel, $phone);
            }
            // The sales record. After the send, inside the never-throw zone:
            // a CRM failure must never cost the customer their reply, and the
            // service refuses anything that has not established a requirement.
            if (!empty($ai['lead']) && is_array($ai['lead'])) {
                try {
                    if (!class_exists('AiLeadService')) {
                        $f = __DIR__ . '/../lib/AiLeadService.php';
                        if (is_file($f)) require_once $f;
                    }
                    if (class_exists('AiLeadService')) {
                        $svc = new \AiLeadService($this->store, $this->config, $this->pdo);
                        // The pin this conversation actually sent, looked up
                        // rather than believed. A model asked for a latitude
                        // will produce one; it will be the middle of the
                        // country it has heard of, and an installer would
                        // drive to it.
                        // Batch 0 (docs/55 defect a): this read `$ctx`, a variable that does not exist in
                        // handle() — the context is `$context` — so PHP passed null to an array parameter,
                        // the TypeError landed in the catch below as "lead capture failed", and no WhatsApp
                        // lead was ever written or synced.
                        // 5.18.86 (docs/65 §K): with the channel registry on, the lead also records the number it came
                        // in on — channel, owner, territory. Off, null: the 5.18.87 lead, field for field.
                        $svc->withOrigin($this->leadOrigin($channel, $convId));
                        // 5.18.89 (docs/65 §AA, D5): a new lead from a salesperson's own number is theirs.
                        $svc->withOwner($this->lineOwner);
                        $r   = $svc->capture($ai['lead'], $phone, $convId, 'whatsapp_ai',
                                             $this->latestPin($convId, $context));
                        $this->log($r['ok'] ? 'info' : 'info', sprintf(
                            'conv %d: lead %s%s', $convId, $r['action'],
                            $r['reason'] !== '' ? ' — ' . $r['reason'] : ' #' . (int)$r['lead_id']
                        ));
                        // Phase 2: hand it to the queue, never do it here. A
                        // customer must not wait on uCRM for their reply, and
                        // a uCRM that is restarting must not cost us the lead.
                        // Emitted for an update as well as a create: a lead
                        // that gained a location or a quote request is a lead
                        // uCRM should hear about again.
                        if (!empty($r['ok']) && (int)$r['lead_id'] > 0) {
                            $syncPayload = ['lead_id' => (int)$r['lead_id'], 'conversation_id' => $convId];
                            if ($this->evo->registryOn()) $syncPayload['channel_id'] = $channel;   // 5.18.86, docs/65 §K
                            $this->bus->emit('crm.lead.sync', 'lead', (int)$r['lead_id'],
                                $syncPayload,
                                5, 'ai_reply_worker');
                        }
                    }
                } catch (\Throwable $e) {
                    $this->log('warn', 'lead capture failed: ' . $e->getMessage());
                }
            }

            // 5.18.107 (root docs/76 §E.2.5): the Part K alert, after the reply went and before the hand-over it is judged
            // against; never through Handover::escalate (needs_human, the quotation taken, its follow-ups stopped for good).
            // Nothing when this turn had no Part K step.
            $this->quotedAlertAfterSend($convId, $channel, $phone, $reply, !empty($ai['escalate']));

            // 5.18.108 (root docs/77 §QF.6.7): a YES or payment turn hands over here, on its own key (its escalate is false)
            if (is_array($ai['cq_yes'] ?? null)) {
                $this->log('info', ($ai['cq_yes']['kind'] ?? '') === 'paid'
                    ? "conv {$convId}: a payment claim after the connection quotation — fixed reply sent, handed to a person"
                    : "conv {$convId}: YES to the connection quotation (" . (($ai['cq_yes']['n'] ?? null) !== null ? 'option ' . (int)$ai['cq_yes']['n'] : 'not stated')
                      . ') — fixed reply sent, handed to a person');
                $this->escalateYes($convId, $channel, $phone, $this->yesReason($ai['cq_yes'], 'sent'), $this->yesKey($convId, $ai['cq_yes']), true);
            }

            if (!empty($ai['escalate'])) {
                // The customer already has a reply. Passing true stops the holding
                // line being sent on top of it: c109 received "I can't provide
                // final pricing without checking with our team" and "Let me get a
                // colleague to confirm that for you" in the same second — two
                // apologies for one question.
                $this->escalate($convId, $channel, $phone,
                    (string)($ai['escalate_reason'] ?? 'AI requested handover'), true);
            }
        } catch (\Throwable $e) {
            $this->log('error', 'post-send bookkeeping failed: ' . $e->getMessage());
        }
    }

    /**
     * Build the envelope ShopBot receives.
     *
     * Context is scoped by role: the sales number never needs a balance, and
     * the account number never needs the product catalogue. Fetching less is
     * both faster and a smaller disclosure surface.
     */
    private function buildContext(string $channel, string $phone, string $message, array $p, int $convId): array
    {
        $ctx = [
            'channel'           => $channel,
            'whatsapp_instance' => (string)($p['whatsapp_instance'] ?? ''),
            'customer_phone'    => $phone,
            'message'           => $message,
            'push_name'         => (string)($p['push_name'] ?? ''),
            'conversation_id'   => $convId,
            'customer'          => null,
            'history'           => [],
            // Set by evo_webhook when this very message was a pin. Data, not
            // prose: the description the model reads is in 'message', but what
            // gets written down comes from here.
            'location'          => is_array($p['location'] ?? null) ? $p['location'] : null,
            // 5.18.104 (root docs/73 §H.3.12 (e); dev :404-407): this turn's message is the transcript of a voice note,
            // queued by VoiceTranscription with origin=voice. Presence is the fact; the one leaf is the announced duration.
            'voice'             => (($p['origin'] ?? '') === 'voice' && is_array($p['voice'] ?? null))
                                   ? ['seconds' => max(0, (int)($p['voice']['seconds'] ?? 0))] : null,
            // 5.18.89 (docs/65 §AA, D3): the first name of the salesperson whose own line this is; absent otherwise.
            'line_owner'        => $this->lineOwner !== null ? $this->lineOwner->firstName() : null,
        ];

        // Identity is shared across all three numbers.
        $id = $this->tools->identifyCustomerByPhone($phone);
        if (!$id['ok']) {
            $this->log('warn', 'conv ' . $convId . ': identity lookup failed — '
                . (string)($id['error'] ?? 'unknown'));
        }
        $identified = false;
        $clientId   = 0;
        if ($id['ok'] && !empty($id['data']['found'])) {
            $ctx['customer'] = $id['data']['customer'];
            $clientId   = (int)($id['data']['customer']['id'] ?? 0);
            $identified = $clientId > 0;
        } elseif ($id['ok'] && ($id['data']['reason'] ?? '') === 'ambiguous') {
            $ctx['identity_ambiguous'] = true;
        }

        // Open the turn under the identity just resolved, BEFORE anything is
        // linked or stored. beginTurn advances the epoch and clears a stale
        // CRM link when the identity has changed, so it has to run first —
        // after linkToCrm it would wipe the link that had just been made.
        $identityKey = ConversationService::identityKey(
            $identified ? $clientId : null, !empty($ctx['identity_ambiguous']));
        if ($convId > 0) {
            try { $this->convSvc->beginTurn($convId, $identityKey); }
            catch (\Throwable $e) { $this->log('warn', 'conv ' . $convId . ': beginTurn failed — '
                . $e->getMessage()); }
        }

        if ($identified) {
            if ($convId > 0) {
                try {
                    $this->convSvc->linkToCrm($convId, $clientId, (string)($id['data']['customer']['name'] ?? ''),
                                              ConversationService::LINK_AI);
                } catch (\Throwable $e) { /* non-fatal */ }
            }
        } elseif (!empty($ctx['identity_ambiguous'])) {
            // Several customers share this number's last digits, so the AI
            // must ask a verifying question rather than pick one.
            //
            // And remember it. Answering an ambiguous number is fine, because
            // whoever wrote in is the person reading the reply. STARTING a
            // conversation with one is not: we would be guessing which of
            // several customers we are addressing. FollowUpPolicy refuses a
            // proactive send on this marker.
            if ($convId > 0) {
                try { $this->convSvc->markIdentityAmbiguous($convId); }
                catch (\Throwable $e) { /* non-fatal */ }
            }
        }

        // The website-lead lookup that used to live here is gone. It matched
        // on trailing nine digits with no country check — the same defect
        // fixed in DishNetTools — and put a South Sudan visitor's typed name
        // into a Ugandan caller's prompt. It bought a greeting.

        // Batch 0 (docs/55 defect c): remembered for the guard's audit, outside the brain's context.
        $this->turnIds = ['conversation_id' => $convId, 'customer_id' => $clientId];
        // 5.18.109 (root docs/81 §Z.2.2, VU-39): Part U's switch, read once per turn, for an identified customer only
        $usOn = $identified && $this->usOn();

        switch ($channel) {
            case EvolutionApiService::CHANNEL_SALES:
                // A customer we can name is not necessarily a subscriber. The
                // one a colleague created five minutes ago, mid-chat, has an
                // account and a quotation and no service yet — a sign-up in
                // progress, not an existing customer to put in service mode.
                // One read of their own services says which; a failed read
                // leaves the key out and the prompt keeps its old posture.
                if ($identified && empty($ctx['identity_ambiguous']) && is_array($ctx['customer'])) {
                    // 5.18.109 (root docs/81 §Z.2.2): with Part U on, the strict read — an error, never [], when it fails
                    $svc = $usOn ? $this->tools->liveServices($clientId, false) : $this->tools->getCustomerServices($clientId);
                    if ($usOn) $this->usStand($ctx, $svc, $convId);
                    if ($svc['ok']) {
                        $this->ecRows = $svc['data'];   // 5.18.109 (root docs/81 §Y.3 C5): kept for Part E
                        $live = 0;
                        foreach ((array)$svc['data'] as $s) {
                            // 1 active, 3 suspended: a service that exists and bills.
                            if (in_array((int)($s['status'] ?? -1), [1, 3], true)) $live++;
                        }
                        $ctx['customer']['has_service'] = $live > 0;
                        $this->log('info', sprintf('conv %d: identified customer, %d live service(s)', $convId, $live));
                    }
                }
                $this->loadCatalogue($ctx, $convId);
                break;

            case EvolutionApiService::CHANNEL_SUPPORT:
                if ($identified) {
                    // 5.18.109 (root docs/81 §Z.2.2): with Part U on, the strict read, and the customer's standing
                    $svc = $usOn ? $this->tools->liveServices($clientId, false) : $this->tools->getCustomerServices($clientId);
                    if ($usOn) $this->usStand($ctx, $svc, $convId);
                    if ($svc['ok']) $ctx['services'] = $svc['data'];
                    if ($svc['ok']) $this->ecRows = $svc['data'];   // 5.18.109 (root docs/81 §Y.3 C5): kept for Part E
                }
                // A number that sells needs the price list. With
                // ai_sales_on_all_numbers the prompt tells this number to
                // answer what-it-costs questions "from PLANS" — and until
                // 5.18.10 PLANS was fetched for the sales number alone, so
                // the model here was instructed to quote from a list it did
                // not have. Every support-channel turn in the 16 Sep log has
                // no catalogue line after it; every sales turn does.
                if ($this->sellsOnAllNumbers()) $this->loadCatalogue($ctx, $convId);
                // Splynx line status removed for Uganda: Splynx is the South
                // Sudan fibre stack and this deployment is Starlink-only.
                // The triage it gave for callers we could NOT identify is a
                // deliberate loss, not an oversight. Starlink operational
                // status, if it is wanted, gets its own capability with its
                // own authoritative source.
                break;

            case EvolutionApiService::CHANNEL_ACCOUNT:
                // Money is only ever disclosed for an unambiguous identification.
                if ($identified && empty($ctx['identity_ambiguous'])) {
                    $acct = $this->tools->getAccount($clientId);
                    if ($acct['ok']) $ctx['account'] = $acct['data'];
                }
                // 5.18.109 (root docs/81 §Z.2.2): Part U — the accounts number reads no services, so its standing is unknown
                // until Part E's own read says otherwise (the recompute)
                if ($usOn && is_array($ctx['customer'])) $ctx['customer']['standing'] = 'unknown';
                if ($this->sellsOnAllNumbers()) $this->loadCatalogue($ctx, $convId);
                break;
        }

        if ($convId > 0) {
            try {
                // Twenty, to match the website: a WhatsApp customer answers in single
                // words even more than a web one, so the model needs to still see the
                // question those words are answering.
                //
                // Identity-bound since B3.1, using the key resolved above —
                // never the conversation row. A phone number is reassigned and
                // shared, and following it was how the next holder of a number
                // inherited the last one's balance. Nothing replays across an
                // identity change, and nothing at all for an ambiguous number.
                // Since 5.18.3 an UNKNOWN caller — a prospect, or a customer
                // while the CRM is down — does get their own recent turns back:
                // those were written with no account data in the prompt, and
                // without them the sales number answered every prospect one
                // message at a time. See ConversationService::replayableIdentity().
                $msgs = $this->convSvc->getMessagesForAi($convId, $identityKey, 20);
                foreach ($msgs as $m) {
                    $inbound = ($m['direction'] ?? 'in') === 'in';
                    $text    = mb_substr((string)($m['body'] ?? ''), 0, 400);

                    // An outbound message is not necessarily ours. A colleague
                    // replying by hand was being handed to the model as its own
                    // previous turn, so the AI would carry on as though it had
                    // promised whatever the person promised. Name them instead:
                    // the AI reads it, honours it, and does not claim it.
                    if (!$inbound) {
                        $who = trim((string)($m['agent_name'] ?? ''));
                        if ($who === ConversationService::AGENT_AUTO_REPLY) {
                            // The WhatsApp Business app's own greeting or away
                            // message: not a colleague, not the assistant.
                            $text = '[automatic message from our WhatsApp app] ' . $text;
                        } elseif (($m['role'] ?? '') === 'agent' && $who !== '' && $who !== 'DishNet AI') {
                            $text = '[' . $who . ', from our team] ' . $text;
                        }
                    }

                    $ctx['history'][] = [
                        'role' => $inbound ? 'customer' : 'dishnet',
                        'text' => $text,
                    ];
                }
            } catch (\Throwable $e) { /* history is optional */ }
        }
        // One line, no content: whether the model had the conversation in
        // front of it, or answered this message on its own.
        $this->log('info', sprintf('conv %d: identity=%s history=%d turn(s)', $convId,
            ConversationService::identityState($identityKey), count($ctx['history'])));

        // ── B3.4: does the tool layer agree with the prompt? ────────────
        //
        // Runs both readers and compares them; the customer still gets the
        // legacy answer. Nothing below this line may reach $ctx, and nothing
        // it produces may reach the reply — see shadowCompare().
        $this->shadowCompare($channel, $convId, $clientId,
                             $identified && empty($ctx['identity_ambiguous']), $ctx);

        // ── The B3.2 contract, for the callers that lose nothing by it ──
        //
        // Sales never rendered account data, so it adopts the twelve-key
        // contract today. Support and accounts do not: their prompts carry
        // the customer's plan, status, expiry, balance, invoice and last
        // payment, and the tool layer that will answer those on demand is
        // B3.3. Enforcing the contract on them now would make them tell a
        // customer asking what they owe that we will check — a functionality
        // regression bought with no security gain. They migrate in B3.5,
        // accounts last, after B3.4 has shown the tool answers match.
        // 5.18.107 (root docs/76 §E.1, §E.2.1): Part K — the turn's one QuoteInPlay lookup (Uganda, quoted_no_prices_enabled
        // on), before the channel branch, so the legacy context support and accounts return below carries `quotation` too.
        // Only the number and valid_until reach the prompt (BrainContext::quotationOf()); the owner stays in code. 'unknown'
        // and null add nothing, and the turn is today's. Part Q's offer flag (§D.4) is computed after this line.
        $this->quotedPhone  = $phone;
        $this->quotedAnswer = $this->quotedLookup($phone);
        $live = $this->quotedLive();
        if ($live !== null) $ctx['quotation'] = \BrainContext::quotationOf($live);
        // 5.18.107 (root docs/76 §D.4): Part Q's offer flag — once, here, before the channel branch, so the legacy context
        // support and accounts return carries turn.quotation_offer as the sales contract does. Absent unless it is set.
        $this->quoteOffer = $this->connectionQuoteOffer($channel, $convId);
        if ($this->quoteOffer) $ctx['turn'] = ['quotation_offer' => true];

        if ($channel === EvolutionApiService::CHANNEL_SALES) {
            require_once dirname(__DIR__) . '/lib/BrainContext.php';
            $products = self::salesCatalogue((array)($ctx['products'] ?? []), (array)$this->config);
            return $this->usBuild($usOn,   // 5.18.109 (root docs/81 §Z.2.2, VU-30): BrainContext::build, its input kept for U
                \ConversationService::identityState($identityKey),
                [
                    'customer'  => $ctx['customer'] ?? null,
                    'channel'   => $channel,
                    'transport' => 'whatsapp',
                    'medium'    => '',
                    'products'  => $products,
                    'message'   => $message,
                    'history'   => $ctx['history'] ?? [],
                    // Batch 0 (docs/55 defect c): the pin this turn carried. Until now the sales number — where
                    // customers send their location — never showed the assistant the pin block, because the
                    // contract had no key for it; support and account did.
                    'location'  => $ctx['location'] ?? null,
                    // 5.18.104 (root docs/73 §H.3.12 (e); dev :622): the voice note this message was transcribed from, if it was.
                    'voice'     => $ctx['voice'] ?? null,
                    // 5.18.89 (docs/65 §AA, D3): whose own line this is, if a salesperson's.
                    'line_owner' => $ctx['line_owner'] ?? null,
                    // 5.18.107 (root docs/76 §E.2.1): the live quotation's number and valid_until, when Part K found one.
                    'quotation'  => $ctx['quotation'] ?? null,
                    // 5.18.107 (root docs/76 §D.4): Part Q's per-turn leaf, when the flag is set.
                    'turn'       => $ctx['turn'] ?? null,
                ]);
        }

        return $ctx;
    }

    /**
     * B3.4 — run the controlled tools beside the legacy prompt and compare.
     *
     * B3.5 takes the customer's balance, invoice, payment, plan and service
     * status out of the prompt and lets the model ask for them instead. This
     * is how we find out, on real customers and real uCRM data, whether the
     * answers are the same BEFORE the customer depends on the new one.
     *
     * ── IT CANNOT CHANGE THE REPLY ──────────────────────────────────────
     *
     * It takes $ctx by value and returns void, so there is no expression by
     * which a shadow result reaches the prompt. It runs after the context is
     * finished. Every failure is swallowed. If this method were deleted the
     * customer would not be able to tell.
     *
     * ── IT CANNOT WIDEN A LIVE ALLOWLIST ────────────────────────────────
     *
     * The CustomerDataTools instance is built here and dropped here. A tool
     * call records what it disclosed, and ReplyPrivacyGuard checks a reply
     * against that record; a shadow that shared an instance with a live
     * caller would quietly permit values the live prompt never carried. The
     * worker has no live instance today, and this is why it must not acquire
     * one by borrowing this.
     *
     * ── IT LOGS VERDICTS, NEVER VALUES ──────────────────────────────────
     *
     * ShadowCompare returns reason codes built from its own constants. What
     * lands in the log is "conv 412: shadow account balance=same
     * invoice=differ:number payment=same" — not a second at-rest copy of
     * everybody's financial position. Even the exception path logs the class
     * and not the message, because a database error carries its query.
     *
     * The conversation id is the diagnostic handle, and it is usually enough
     * to find the case. A turn that arrived without a conversation row logs
     * "conv 0" and names a divergence nobody can trace to a customer — still
     * worth having, because knowing a class of divergence exists is what
     * tells you to go looking, but it is not a case you can open.
     *
     * ── COST ────────────────────────────────────────────────────────────
     *
     * Roughly doubles the uCRM reads on these two channels: accounts adds a
     * client, an invoice and a payment read, support adds two service reads
     * (get_my_plan and get_my_service_status each fetch). Off by default, and
     * one flag turns it off again.
     */
    private function shadowCompare(string $channel, int $convId, int $clientId,
                                   bool $identified, array $ctx): void
    {
        if (empty($this->config['ai_shadow_compare'])) return;
        if (!$identified || $clientId <= 0) return;

        // Inside the try, all of it. A missing file is a broken deploy, but a
        // broken deploy must not be a broken reply: the whole promise of this
        // method is that deleting it would make no difference to the customer,
        // and a require that can fatal outside a catch does not keep it.
        try {
            $root = dirname(__DIR__);
            require_once $root . '/lib/ShadowCompare.php';
            if (!isset(\ShadowCompare::CHANNEL_FACTS[$channel])) return;

            require_once $root . '/lib/CrmApiClient.php';
            require_once $root . '/lib/UcrmCustomerDataGateway.php';
            require_once $root . '/lib/CustomerIdentity.php';

            $crm = \CrmApiClient::fromUcrm($root, $this->config);
            if (!$crm->isConfigured()) {
                $this->log('warn', 'conv ' . $convId . ': shadow skipped — CRM not configured');
                return;
            }

            // The id is the one the backend resolved for this turn, in the
            // shape CustomerIdentity::resolve() returns. It is not read from
            // the context, the message or the model, and this method has no
            // parameter by which a different customer could be named.
            $tools = \CustomerDataTools::forIdentityState(
                \ConversationService::STATE_IDENTIFIED,
                ['status' => \CustomerIdentity::IDENTIFIED, 'client_id' => $clientId],
                new \UcrmCustomerDataGateway(new \UcrmGatewayHost($crm, $this->pdo)));

            $r = \ShadowCompare::compare($channel, $ctx, $tools);
            $this->log($r['divergent'] === [] ? 'info' : 'warn',
                       sprintf('conv %d: shadow %s', $convId, $r['line']));
        } catch (\Throwable $e) {
            $this->log('warn', sprintf('conv %d: shadow failed — %s', $convId, get_class($e)));
        }
    }

    /**
     * Ask the AI for a reply.
     *
     * Two implementations behind ONE contract. In-process is the default
     * (Option A); setting shopbot_ai_url switches to an external brain
     * (Option B) with no other change anywhere in the system. This is the
     * seam that keeps the architecture decision reversible.
     */
    private function askBrain(array $context): ?array
    {
        if (trim((string)($this->config['shopbot_ai_url'] ?? '')) !== '') {
            $external = $this->askShopBot($context);
            // Same guard, same permitted set. The prompt reference is the one
            // this brain would have built — the data section is identical.
            return $external === null ? null
                 : $this->guardReply($external, $context, $this->brain->promptPreview($context));
        }
        if (!$this->brain->isConfigured()) {
            $this->log('error', 'No AI provider key configured');
            return null;
        }
        $result = $this->guardReply($this->brain->reply($context), $context, $this->brain->lastSystemPrompt());

        $usage = $this->brain->getLastUsage();
        if ($usage) {
            $this->log('info', sprintf(
                'ai tokens in=%d out=%d model=%s',
                $usage['input_tokens'] ?? 0, $usage['output_tokens'] ?? 0, $usage['model'] ?? '?'
            ));
        }
        return $result;
    }

    /** Is every number in the selling business, not only the sales one? */
    private function sellsOnAllNumbers(): bool
    {
        return filter_var($this->config['ai_sales_on_all_numbers'] ?? false, FILTER_VALIDATE_BOOLEAN);
    }

    /**
     * The live price list into the context, or a loud log line.
     *
     * The brain falls back to "PLANS unavailable" and hands over when this
     * fails — safe, but it must never be invisible in the log.
     */
    private function loadCatalogue(array &$ctx, int $convId): void
    {
        $products = $this->tools->getProducts();
        if ($products['ok']) {
            // 5.18.108 (root docs/77 §QF.4.5, §QF.12): Uganda's archived plans out and, under quote_fees_enabled, the fees split
            // out of hardware — after getProducts()' 60-second cache, before the context and Part Q's rows both read the data.
            // A throwable leaves the data as it came: with the switch on, the builder then refuses for want of the fee entries.
            try {
                if (!class_exists('FeeProducts')) require_once dirname(__DIR__) . '/lib/FeeProducts.php';
                $products['data'] = \FeeProducts::split((array)$products['data'], (array)($this->config ?? []),
                    $this->dataDir !== '' ? $this->dataDir : null, dirname(__DIR__));
            } catch (\Throwable $e) {
                $this->log('warn', 'conv ' . $convId . ': the fee split failed — ' . get_class($e));
            }
            $ctx['products'] = $products['data'];
            // 5.18.107 (root docs/76 §D.2): Part Q's rows, kept beside the context and never written back into it
            $this->quoteRows = self::salesCatalogue((array)$products['data'], (array)($this->config ?? []));
            $mirrors = (int)($products['data']['hardware_plan_mirrors'] ?? 0);
            $acc = (int)($products['data']['accessory_count'] ?? 0);
            $this->log('info', sprintf('conv %d: catalogue loaded, %d plan(s), %d hardware item(s)%s%s',
                $convId, (int)($products['data']['count'] ?? 0),
                (int)($products['data']['hardware_count'] ?? 0),
                $acc > 0 ? sprintf(', %d accessor%s', $acc, $acc === 1 ? 'y' : 'ies') : '',
                $mirrors > 0 ? sprintf(', %d plan mirror(s) dropped from hardware', $mirrors) : ''));
            if (!empty($products['data']['hardware_error'])) {
                $this->log('warn', 'conv ' . $convId . ': hardware lookup failed — '
                    . (string)$products['data']['hardware_error']);
            }
        } else {
            $this->log('error', 'conv ' . $convId . ': product lookup FAILED — '
                . (string)($products['error'] ?? 'unknown') . ' (AI will not quote prices)');
        }
    }

    /**
     * 5.18.107 (root docs/76 §W.3): the office line — the approved OFFICE_LOCATION knowledge row's wa_answer, trimmed and cut
     * at 400 characters; '' when the row is absent, disabled or its wa_answer empty, or the table is absent
     * (KnowledgeBase::load() reads approved rows only and answers empty without the table). Never the row's answer field.
     */
    private function officeLine(): string
    {
        if (!class_exists('KnowledgeBase')) require_once dirname(__DIR__) . '/lib/KnowledgeBase.php';
        foreach (\KnowledgeBase::load($this->pdo) as $rows) {
            foreach ((array)$rows as $r) {
                if ((string)($r['item_key'] ?? '') !== 'OFFICE_LOCATION') continue;
                $w = trim((string)($r['wa_answer'] ?? ''));
                return $w === '' ? '' : mb_substr($w, 0, 400);
            }
        }
        return '';
    }

    /**
     * The last check before a reply reaches a person — on this path for the
     * first time.
     *
     * ReplyPrivacyGuard has carried the rule this needs since B3: money the
     * tools did not return and the prompt does not contain is refused, and
     * the whole reply goes. It was wired into the WASender webhook and never
     * into this worker, which is the path Uganda runs. On 16 Sep a prospect
     * on the support number was quoted a kit, an installation and two
     * monthly plans — four figures, none in uCRM, all invented — because
     * that number was never handed the catalogue and nothing between the
     * model and the customer looked at the numbers. "Never invent a price"
     * is a prompt instruction; this is the boundary.
     *
     * On a block the customer gets the safe fallback, the thread is handed to
     * a person with the category as the reason, and an event is stored with
     * metadata only. The blocked text is written nowhere.
     */
    private function guardReply(array $ai, array $ctx, string $prompt): array
    {
        // 5.18.107 (root docs/76 §D.4): Part Q's marker, read before the early return below — a live quotation drops it (and
        // an empty marker turn becomes Part K's pointer), an unset flag drops it (today's path), a set flag builds the block.
        [$ai, $quoteBlock, $ownEmpty] = $this->connectionQuoteMarker($ai, $ctx);
        $reply = (string)($ai['reply'] ?? '');
        if ($quoteBlock === null && trim($reply) === '') return $ai;   // nothing to send; the escalate flag stands

        if (!class_exists('ReplyPrivacyGuard')) {
            require_once dirname(__DIR__) . '/lib/ReplyPrivacyGuard.php';
        }
        // 5.18.107 (root docs/76 §D.4 step 4): a marker turn with no text of the model's — nothing of the model's to check
        if ($ownEmpty) $res = ['safe' => true];
        else try {
            $res = \ReplyPrivacyGuard::check($reply, [
                'values' => $this->permittedValues($ctx, $prompt),
                'prompt' => $prompt,
                // The business facts an operator typed for customers to read.
                // The prompt orders the payment fact repeated character for
                // character; without this the guard refused the replies that
                // obeyed it.
                'public' => \DishNetAiBrain::operatorText((array)($this->config ?? [])),
                // 5.18.46: where the hardware module is on, amounts written without separators and unfilled
                // template slots too (docs/41) — on 27 Sep two wrong totals and a "[Sum of setup costs]" passed.
            ] + \ReplyPrivacyGuard::optionsFor((array)($this->config ?? [])));
        } catch (\Throwable $e) {
            // Fail closed: a reply nobody checked is the failure this exists
            // to end, and the fallback is a smaller one than a wrong price.
            $this->log('error', 'guard failed, reply withheld: ' . $e->getMessage());
            $res = ['safe' => false, 'reply' => \ReplyPrivacyGuard::SAFE_FALLBACK, 'categories' => ['guard_error']];
        }
        if (!empty($res['safe'])) {
            // 5.18.108 (root docs/77 §QF.6.1, §QF.7.3): under the full layout, the model's own words before any operator text is
            // appended (the block, the fence, the kit note, the office line) — the follow-up's scan reads only these — and the
            // quotation's record where this safe path places the full layout's block (never the colleague line)
            if ($this->qfFullOn()) {
                $ai['own_text'] = $ownEmpty ? '' : rtrim((string)($ai['reply'] ?? ''));
                if ($quoteBlock !== null && $quoteBlock !== \ConnectionQuote::COLLEAGUE_LINE && is_array($this->qfOpts)) {
                    $ai['cq'] = ['v' => 1, 'yes' => true, 'opts' => $this->qfOpts];
                }
            }
            // 5.18.107 (root docs/76 §D.4 steps 4-5): Part Q's block — or the colleague line, when the builder refused at
            // reply time — after the model's checked text (or as the whole reply), before the fence and the kit note.
            if ($quoteBlock !== null) {
                $ai['reply'] = $ownEmpty ? $quoteBlock : rtrim((string)$ai['reply']) . "\n\n" . $quoteBlock;
            }
            // The fact the prompt could not make stick. Applied AFTER the
            // privacy guard has passed the model's own words: this text is
            // the operator's, listed in DishNetAiBrain::operatorText, so it
            // needs no checking — and checking it would only risk the guard
            // refusing our own sentence.
            if (!class_exists('PlanFenceGuard')) {
                require_once dirname(__DIR__) . '/lib/PlanFenceGuard.php';
            }
            $fence = \PlanFenceGuard::apply((string)$ai['reply'], (array)($this->config ?? []));
            if ($fence['appended']) {
                $ai['reply'] = $fence['reply'];
                $this->log('info', sprintf('conv %d: plan fence appended — %s',
                    $this->turnConversationId($ctx), $fence['reason']));
            }
            // 5.18.48 (docs/42): the operator's taxes line under a Starlink kit price, where the hardware module
            // is on. Also the operator's text, appended after the check for the same reason as the fence.
            if (!class_exists('KitTaxNote')) {
                require_once dirname(__DIR__) . '/lib/KitTaxNote.php';
            }
            // 5.18.109 (root docs/80 §FW.3.2): Part QF's full block placed this turn (never the colleague line) holds the note back
            $qfBlock = $quoteBlock !== null && $quoteBlock !== \ConnectionQuote::COLLEAGUE_LINE && is_array($this->qfOpts);
            $kit = \KitTaxNote::apply((string)$ai['reply'], (array)($this->config ?? []),
                                      \KitTaxNote::kitPrices((array)($ctx['products'] ?? [])), $qfBlock);
            if ($kit['appended']) {
                $ai['reply'] = $kit['reply'];
                $this->log('info', sprintf('conv %d: kit tax note appended — %s',
                    $this->turnConversationId($ctx), $kit['reason']));
            }
            // 5.18.107 (root docs/76 §W.3): "customer care", "call me" — the fixed hand-over, then a blank line and the office
            // line: the approved OFFICE_LOCATION row's wa_answer, trimmed and cut at 400 characters, and nothing else (never the
            // row's answer field, never ai_fact_office: both are prompt text written for the model). Uganda only. Operator text,
            // appended after the check as the fence is; Part K's floor below still judges it, with exactly this text among the
            // facts it excuses ($ai['office_line']). No row, an empty wa_answer or no table: today's reply.
            if (!empty($ai['human_ask']) && $this->voiceUg()) {
                $office = $this->officeLine();
                if ($office !== '') {
                    $ai['reply'] = rtrim((string)$ai['reply']) . "\n\n" . $office;
                    $ai['office_line'] = $office;
                }
            }
            // 5.18.107 (root docs/76 §E.2.2-§E.2.4): Part K, last — after every block code appends (the fence and the kit note
            // above; W.3's office line and Part Q's block are placed above this line), so the floor judges the final text. A
            // guard block never reaches here: its fallback and its hand-over stand. No live quotation: $ai as it was.
            return $this->quotedTurn($ai, $ctx, $prompt);
        }

        $convId = $this->turnConversationId($ctx);
        $cats   = implode(',', (array)($res['categories'] ?? []));
        $this->log('warn', sprintf('conv %d: reply BLOCKED by guard — %s (len=%d)', $convId, $cats, mb_strlen($reply)));
        try {
            $this->store->append('ai_security_events.json', \ReplyPrivacyGuard::auditEvent($res, [
                'conversation_id' => $convId,
                'customer_id'     => $this->turnCustomerId($ctx),
                // 5.18.86 (docs/65 §I): the channel id when the registry is on (a second sales number is not 'sales');
                // otherwise the context's channel, as before. The same string for the three department numbers.
                'channel'         => (string)($this->turnIds['channel_id'] ?? ($ctx['channel'] ?? '')),
                'provider'        => 'ai_reply_worker',
                'blocked_length'  => strlen($reply),
                // 5.18.104 (root docs/73 §H.3.12 (f); dev :878-882): the audit event's own modality field — voice when the
                // turn that produced the blocked reply was a transcript, text otherwise (its default).
                'modality'        => is_array($ctx['voice'] ?? null) ? 'voice' : 'text',
            ]));
        } catch (\Throwable $e) {
            $this->log('warn', 'guard event not stored: ' . $e->getMessage());
        }

        return [
            'reply'           => \ReplyPrivacyGuard::SAFE_FALLBACK,
            'escalate'        => true,
            'escalate_reason' => 'reply blocked by guard: ' . $cats,
            'send_flyer'      => false,
            'lead'            => null,
            'photo'           => '',
            'doc'             => '',
        ];
    }

    /**
     * What this reply is allowed to contain, by number.
     *
     * Everything in the context the model was given: the catalogue, the
     * customer's own services and account, their name and number. Then the
     * arithmetic a correct sales answer needs and the prompt itself does not
     * spell out: every sum of the one-time items (TOTAL TO GET CONNECTED is
     * kit plus installation) and whole-month multiples of each plan (a year
     * of a plan is not an invention). Then the customer's own words, this
     * turn and earlier — a figure they typed may be echoed back. Then every
     * number already in the prompt, so our own phone number reformatted is
     * still ours. Prices are added with and without .00, since the guard
     * compares digit strings and the model writes either.
     *
     * Nothing here reaches beyond this conversation's context. No other
     * customer, no other record, is consulted.
     *
     * @return string[]
     */
    /**
     * The most recent location pin in this conversation.
     *
     * Looked up rather than taken from the turn, because the pin and the
     * sentence that qualifies the lead are usually different messages: a
     * customer sends the pin, and two replies later says "yes, quote me".
     * Reading only the current turn would attach coordinates to a lead only
     * when the qualifying message happened to be the pin itself.
     *
     * Falls back to the turn's own pin when there is no database handle, so a
     * pin is never lost merely because this ran without one.
     *
     * @return array{location_lat?:float,location_lng?:float}
     */
    private function latestPin(int $convId, array $ctx): array
    {
        $turn = $ctx['location'] ?? null;
        $fallback = (is_array($turn) && isset($turn['lat'], $turn['lng']))
            ? ['location_lat' => (float)$turn['lat'], 'location_lng' => (float)$turn['lng']]
            : [];

        if ($this->pdo === null || $convId <= 0) return $fallback;
        try {
            $q = $this->pdo->prepare(
                'SELECT location_lat, location_lng FROM wa_messages
                  WHERE conversation_id = ? AND location_lat IS NOT NULL
                  ORDER BY sent_at DESC, id DESC LIMIT 1');
            $q->execute([$convId]);
            $row = $q->fetch(\PDO::FETCH_ASSOC);
            if ($row && is_numeric($row['location_lat']) && is_numeric($row['location_lng'])) {
                return ['location_lat' => (float)$row['location_lat'],
                        'location_lng' => (float)$row['location_lng']];
            }
        } catch (\Throwable $e) {
            // Pre-migration database, or no column yet. The turn's own pin
            // still works, and a lead without coordinates is the old
            // behaviour rather than a new failure.
            $this->log('warn', 'pin lookup failed: ' . $e->getMessage());
        }
        return $fallback;
    }

    private function permittedValues(array $ctx, string $prompt): array
    {
        // `?? []`: a worker built without its constructor (the tests, the AI check) has no config yet.
        // 5.18.107 (root docs/76 §D.6): and Part Q's block figures, only while this turn's offer flag holds
        return self::permittedAmounts($ctx, $prompt, (array)($this->config ?? []), $this->quoteOffer ? $this->quoteFigures : []);
    }

    /**
     * The price list as the sales number hands it to BrainContext: BrainContext::catalogue(), the
     * one rule the website chat follows too — the stock statement, and the accessories only where
     * the hardware advice module is on (docs/40, B-4). Public so scripts/lib/ai_check.php asks the
     * way this does.
     */
    public static function salesCatalogue(array $products, array $config): array
    {
        require_once dirname(__DIR__) . '/lib/BrainContext.php';
        return \BrainContext::catalogue($products, $config);
    }

    /**
     * permittedValues() for a given configuration. Public so the AI check applies the same price
     * check a customer's reply goes through.
     *
     * With the hardware advice module on (5.18.44, docs/40) the totals cover what the assistant is
     * now asked to design: a setup from NETWORK EQUIPMENT. Measured on 27 Sep 2026: the MikroTik was
     * the SEVENTH one-time product, and only the first six could be part of a total — so every
     * quote with the MikroTik in it was refused, and "two access points = …" was refused too.
     * Now every combination of up to ten one-time items is a permitted total, and so is 2 to 5 of
     * one access point, alone or with any of the others — added to the totals allowed before, never
     * instead of them. Nothing wider: only an access point is multiplied, and each value is still an
     * exact sum of listed prices, so an invented figure is refused as before.
     *
     * 5.18.107 (root docs/76 §D.6): $quoteFigures, Part Q's own list — the root AI check passes it the same way.
     *
     * @return string[]
     */
    public static function permittedAmounts(array $ctx, string $prompt, array $config, array $quoteFigures = []): array
    {
        $values = [];
        $walk = function ($node) use (&$walk, &$values): void {
            if (is_array($node)) { foreach ($node as $v) $walk($v); return; }
            if ($node === null || is_bool($node)) return;
            $values[] = (string)$node;
        };
        foreach (['products', 'customer', 'services', 'account', 'customer_phone', 'push_name'] as $k) {
            if (isset($ctx[$k])) $walk($ctx[$k]);
        }

        $hwRows = [];
        foreach ((array)($ctx['products']['hardware'] ?? []) as $h) {
            if (is_array($h) && isset($h['price']) && is_numeric($h['price'])) $hwRows[] = $h;
        }
        $hw = [];
        foreach ($hwRows as $h) $hw[] = (float)$h['price'];
        $hw = array_slice($hw, 0, 6);                  // at most 63 non-empty subsets
        // Accessories (5.18.11): a customer may take the kit, the
        // installation and a wall mount. Every hardware subset, alone and
        // with one or two accessories — a total with three mounts in it is
        // one to confirm by hand, not to wave through.
        $acc = [];
        foreach ((array)($ctx['products']['accessories'] ?? []) as $a) {
            if (isset($a['price']) && is_numeric($a['price'])) $acc[] = (float)$a['price'];
        }
        $acc = array_slice($acc, 0, 24);
        $accSums = [];
        foreach ($acc as $i => $a) {
            $accSums[] = $a;
            for ($j = $i + 1; $j < count($acc); $j++) $accSums[] = $a + $acc[$j];
        }
        $n  = count($hw);
        for ($mask = 0; $mask < (1 << $n); $mask++) {
            $sum = 0.0;
            for ($i = 0; $i < $n; $i++) if ($mask & (1 << $i)) $sum += $hw[$i];
            if ($mask > 0) $values[] = self::money($sum);
            foreach ($accSums as $extra) $values[] = self::money($sum + $extra);
        }
        if (filter_var($config['ai_hardware_expert'] ?? false, FILTER_VALIDATE_BOOLEAN)) {
            // Added to the totals above, never instead of them: every total allowed before 5.18.44
            // is allowed still. The kit and the installation first, then the network equipment, as
            // the prompt lists them.
            if (!class_exists('NetworkEquipment')) require_once dirname(__DIR__) . '/lib/NetworkEquipment.php';
            [$kitRows, $netRows] = \NetworkEquipment::split(dirname(__DIR__), $hwRows);
            $pool = array_slice(array_merge($kitRows, $netRows), 0, 10);   // at most 1,023 non-empty subsets
            $np = count($pool);
            for ($mask = 1; $mask < (1 << $np); $mask++) {
                $sum = 0.0;
                for ($i = 0; $i < $np; $i++) if ($mask & (1 << $i)) $sum += (float)$pool[$i]['price'];
                $values[] = self::money($sum);
            }
            foreach ($pool as $a => $row) {
                // Only an access point is priced by the number the customer asks for (the design rule:
                // "quantity × price = amount"); every other item is one of each, the survey confirming it.
                if (($row['role_key'] ?? null) !== 'access_point') continue;
                // 2 to 5 of this access point, alone or with any combination of the others.
                $others = array_values(array_filter($pool, fn($k) => $k !== $a, ARRAY_FILTER_USE_KEY));
                $no = count($others);
                for ($mask = 0; $mask < (1 << $no); $mask++) {
                    $sum = 0.0;
                    for ($i = 0; $i < $no; $i++) if ($mask & (1 << $i)) $sum += (float)$others[$i]['price'];
                    for ($q = 2; $q <= 5; $q++) $values[] = self::money($sum + $q * (float)$row['price']);
                }
            }
            // More floors inside one building (5.18.45, docs/40 §14): one Starlink router per extra
            // floor, priced as quantity × price — 1 to 5 of one router, alone or with any combination
            // of the kit and the installation. The routers are accessories; the shop catalogue says
            // which, exactly as the prompt reads it.
            $kits = array_slice($kitRows, 0, 6);                            // at most 63 non-empty subsets
            $nk = count($kits);
            foreach (\NetworkEquipment::starlinkRouters(dirname(__DIR__), (array)($ctx['products']['accessories'] ?? [])) as $r) {
                if (!isset($r['price']) || !is_numeric($r['price'])) continue;
                for ($mask = 0; $mask < (1 << $nk); $mask++) {
                    $sum = 0.0;
                    for ($i = 0; $i < $nk; $i++) if ($mask & (1 << $i)) $sum += (float)$kits[$i]['price'];
                    for ($q = 1; $q <= 5; $q++) $values[] = self::money($sum + $q * (float)$r['price']);
                }
            }
        }
        foreach ((array)($ctx['products']['products'] ?? []) as $p) {
            if (!isset($p['price']) || !is_numeric($p['price'])) continue;
            for ($m = 1; $m <= 12; $m++) $values[] = self::money((float)$p['price'] * $m);
        }
        // 5.18.108 (root docs/77 §QF.7.1): the catalogue's fees, only while the context carries them and only from fees with a
        // confirmed price (an unconfirmed one carries none; the bare prices are already in the walk above). One-time: every
        // hardware subset sum, alone and with each accessory sum, plus F — the FULL sum of the one-time fees, since every kit
        // carries every one (never part of F); none at all when any one-time fee is unconfirmed. Monthly: (plan + Mf) × 1 to
        // 12, Mf the sum of the monthly fees, which both kits carry; none when any monthly fee is unconfirmed.
        $qfFees = $ctx['products']['fees'] ?? null;
        if (is_array($qfFees) && $qfFees !== []) {
            $qfF = 0.0; $qfMf = 0.0; $qfHasF = false; $qfHasM = false; $qfFOk = true; $qfMOk = true;
            foreach ($qfFees as $fe) {
                if (!is_array($fe)) continue;
                $fp = $fe['price'] ?? null;
                $fok = is_int($fp) || is_float($fp) || (is_string($fp) && is_numeric($fp));
                if (($fe['period'] ?? '') === 'once') { $qfHasF = true; if ($fok) $qfF += (float)$fp; else $qfFOk = false; }
                elseif (($fe['period'] ?? '') === 'month') { $qfHasM = true; if ($fok) $qfMf += (float)$fp; else $qfMOk = false; }
            }
            if ($qfHasF && $qfFOk) {
                for ($mask = 0; $mask < (1 << $n); $mask++) {
                    $sum = 0.0;
                    for ($i = 0; $i < $n; $i++) if ($mask & (1 << $i)) $sum += $hw[$i];
                    if ($mask > 0) $values[] = self::money($sum + $qfF);
                    foreach ($accSums as $extra) $values[] = self::money($sum + $extra + $qfF);
                }
            }
            if ($qfHasM && $qfMOk) {
                foreach ((array)($ctx['products']['products'] ?? []) as $p) {
                    if (!isset($p['price']) || !is_numeric($p['price'])) continue;
                    for ($m = 1; $m <= 12; $m++) $values[] = self::money(((float)$p['price'] + $qfMf) * $m);
                }
            }
        }

        $said = [(string)($ctx['message'] ?? '')];
        foreach ((array)($ctx['history'] ?? []) as $h) {
            if (($h['role'] ?? '') === 'customer') $said[] = (string)($h['text'] ?? '');
        }
        foreach ($said as $s) {
            foreach (preg_split('/\s+/', $s) ?: [] as $w) {
                $w = trim($w, ".,;:!?()[]\"'");
                if ($w !== '') $values[] = $w;
            }
        }

        if ($prompt !== '' && preg_match_all('/\+?\d[\d\s,.-]{4,}\d/', $prompt, $m) > 0) {
            foreach ($m[0] as $found) $values[] = $found;
        }
        // 5.18.107 (root docs/76 §D.6): Part Q's own list — the one-time sums and the totals with the first month the
        // connection quotation prints (ConnectionQuote::figures()), passed only while the turn's offer flag holds. The block
        // comes back as history; a later turn repeating one of its figures is not an invention. Empty: nothing added.
        foreach ($quoteFigures as $f) if (is_string($f) && preg_match('/^\d+$/', $f) === 1) $values[] = $f;

        $out = [];
        foreach ($values as $v) {
            $out[] = $v;
            if (preg_match('/^\d+(\.\d+)?$/', $v) === 1) $out[] = number_format((float)$v, 2, '.', '');
        }
        return $out;
    }

    /** A price as the prompt prints it: no trailing zeros, no dangling point. */
    private static function money(float $v): string
    {
        return rtrim(rtrim(number_format($v, 2, '.', ''), '0'), '.');
    }

    /**
     * Call an external ShopBot service (Option B only).
     *
     * Contract — deliberately identical to DishNetAiBrain::reply(), so the two
     * are interchangeable:
     *
     *   POST {shopbot_ai_url}
     *   Authorization: Bearer {shopbot_ai_token}
     *   body:     ShopBotPayload::project($context) — NOT the raw context
     *   response: {"reply": "...", "escalate": false, "escalate_reason": ""}
     *
     * The body used to be the raw envelope, which carried the complete uCRM
     * client record, internal ids, the Splynx id and service address, and the
     * customer's balance on channels that never render one — none of it read
     * by the brain, all of it leaving the process. It is now projected against
     * an explicit contract: see ShopBotPayload, which also records what it
     * refuses to send and why. The response contract is unchanged.
     */
    private function askShopBot(array $context): ?array
    {
        $url   = trim((string)($this->config['shopbot_ai_url'] ?? ''));
        $token = trim((string)($this->config['shopbot_ai_token'] ?? ''));
        if ($url === '') {
            $this->log('error', 'shopbot_ai_url is not configured');
            return null;
        }

        // Default deny, before anything is encoded. Nothing between here and
        // curl sees the unprojected context.
        require_once dirname(__DIR__) . '/lib/ShopBotPayload.php';
        $payload = \ShopBotPayload::project($context);
        $dropped = \ShopBotPayload::dropped($context);
        if ($dropped !== []) {
            // Key names only. The values are the thing being withheld.
            $this->log('info', 'shopbot: withheld ' . count($dropped) . ' context key(s): '
                . implode(', ', $dropped));
        }

        $headers = ['Content-Type: application/json'];
        if ($token !== '') $headers[] = 'Authorization: Bearer ' . $token;

        $ch = curl_init($url);
        curl_setopt_array($ch, [
            CURLOPT_RETURNTRANSFER => true,
            CURLOPT_POST           => true,
            CURLOPT_POSTFIELDS     => json_encode($payload),
            CURLOPT_HTTPHEADER     => $headers,
            CURLOPT_TIMEOUT        => 45,      // LLM round trips are slow
            CURLOPT_CONNECTTIMEOUT => 8,
        ]);
        $raw  = curl_exec($ch);
        $code = (int)curl_getinfo($ch, CURLINFO_HTTP_CODE);
        $err  = curl_error($ch);
        curl_close($ch);

        if ($raw === false) {
            $this->log('error', 'ShopBot unreachable: ' . $err);
            return null;
        }
        if ($code >= 400) {
            $this->log('error', "ShopBot returned HTTP {$code}");
            return null;
        }
        $data = json_decode((string)$raw, true);
        return is_array($data) ? $data : null;
    }

    /**
     * Send one named photo from the operator's library.
     *
     * A name the library does not have sends nothing and logs it. That is the
     * safety property: the model picks from a list it was given, and a name it
     * invented resolves to no file rather than to the wrong picture.
     */
    private function maybeSendPhoto(int $convId, string $channel, string $phone, string $name): void
    {
        try {
            if (!class_exists('MediaLibrary')) return;
            $photo = \MediaLibrary::find($this->photoDir, $name);
            if ($photo === null) {
                $this->log('warn', "conv {$convId}: no photo named '{$name}' — nothing sent");
                return;
            }
            // Twice is worse than not at all: they already have it, and a
            // repeat reads as a bot that forgot.
            if ($convId > 0 && $this->photoSentAlready($convId, $name)) {
                $this->log('info', "conv {$convId}: photo '{$name}' already sent — not repeating");
                return;
            }

            $media = \MediaLibrary::payload($photo);
            if ($media === '') {
                $this->log('warn', "conv {$convId}: photo '{$name}' vanished before sending");
                return;
            }

            // 5.18.107 (root docs/76 §J F-8): on Uganda the photo is part of the reply, so it goes as CLASS_REPLY, as the
            // document does — a STOP (scope proactive) no longer drops it; an `all` opt-out still does
            $send = $this->evo->sendImage($channel, $phone, $media, (string)$photo['caption'], $this->imageClass());
            if (empty($send['ok'])) {
                $this->log('warn', "conv {$convId}: photo '{$name}' failed — "
                    . (string)($send['error'] ?? '?'));
                return;
            }
            $this->log('info', "conv {$convId}: photo '{$name}' sent");

            $ourId = $this->claimOwnEcho($send, $channel, 'ai.photo');
            if ($convId > 0) {
                $this->convSvc->storeMessage($convId, [
                    'direction'  => 'out',
                    'role'       => 'assistant',
                    'body'       => $photo['caption'] !== '' ? $photo['caption'] : ('[photo: ' . $name . ']'),
                    'media_type' => 'image',
                    'media_url'  => self::PHOTO_MEDIA_TAG . $name,
                    'agent_name' => 'DishNet AI',
                    'wa_message_id' => $ourId,
                ]);
            }
        } catch (\Throwable $e) {
            $this->log('error', 'photo send failed: ' . $e->getMessage());
        }
    }

    /**
     * Send one named document — a spec sheet, a brochure.
     *
     * sendMedia with mediatype 'document' and a real file name, because a PDF
     * arriving as "file" with no extension is a PDF nobody opens.
     */
    private function maybeSendDocument(int $convId, string $channel, string $phone, string $name): void
    {
        try {
            if (!class_exists('MediaLibrary')) return;
            $doc = \MediaLibrary::findDocument($this->photoDir, $name);
            if ($doc === null) {
                $this->log('warn', "conv {$convId}: no document named '{$name}' — nothing sent");
                return;
            }
            if ($convId > 0 && $this->photoSentAlready($convId, 'doc:' . $name)) {
                $this->log('info', "conv {$convId}: document '{$name}' already sent — not repeating");
                return;
            }

            $media = \MediaLibrary::payload($doc);
            if ($media === '') {
                $this->log('warn', "conv {$convId}: document '{$name}' vanished before sending");
                return;
            }

            $send = $this->evo->sendMedia($channel, $phone, 'document', $media,
                                          (string)$doc['caption'], (string)$doc['file'],
                                          ContactOptOut::CLASS_REPLY);
            if (empty($send['ok'])) {
                $this->log('warn', "conv {$convId}: document '{$name}' failed — "
                    . (string)($send['error'] ?? '?'));
                return;
            }
            $this->log('info', "conv {$convId}: document '{$name}' sent");

            $ourId = $this->claimOwnEcho($send, $channel, 'ai.document');
            if ($convId > 0) {
                $this->convSvc->storeMessage($convId, [
                    'direction'  => 'out',
                    'role'       => 'assistant',
                    'body'       => $doc['caption'] !== '' ? $doc['caption'] : ('[document: ' . $doc['file'] . ']'),
                    'media_type' => 'document',
                    'media_url'  => self::PHOTO_MEDIA_TAG . 'doc:' . $name,
                    'agent_name' => 'DishNet AI',
                    'wa_message_id' => $ourId,
                ]);
            }
        } catch (\Throwable $e) {
            $this->log('error', 'document send failed: ' . $e->getMessage());
        }
    }

    /** Has this exact photo already gone to this conversation? */
    private function photoSentAlready(int $convId, string $name): bool
    {
        try {
            $st = $this->pdo->prepare(
                "SELECT 1 FROM wa_messages WHERE conversation_id = ? AND media_url = ? LIMIT 1"
            );
            $st->execute([$convId, self::PHOTO_MEDIA_TAG . $name]);
            return (bool)$st->fetchColumn();
        } catch (\Throwable $e) {
            return false;   // a failed check must never block a photo
        }
    }

    /**
     * Send the plans flyer image, when there is one and it was not sent to
     * this conversation recently.
     *
     * Lives entirely in the never-throw zone after the text reply: a missing
     * file, an Evolution refusal or a full disk downgrades to a log line and
     * the customer still has the text they were answered with. The cooldown
     * is the backstop for a model that emits <<FLYER>> too eagerly — the
     * prompt already says once per conversation, but prompts are requests.
     */
    private function maybeSendFlyer(int $convId, string $channel, string $phone): void
    {
        try {
            if ($this->flyer === null) return;   // model flagged it, nothing to send
            if ($convId > 0 && $this->flyerSentRecently($convId)) {
                $this->log('info', "conv {$convId}: flyer already sent recently — not repeating it");
                return;
            }

            $media = FlyerAsset::payload($this->flyer);
            if ($media === '') {
                $this->log('warn', "conv {$convId}: flyer vanished between resolve and send — skipped");
                return;
            }

            $caption = trim((string)($this->config['wa_flyer_caption'] ?? ''));
            $send = $this->evo->sendImage($channel, $phone, $media, $caption, $this->imageClass());   // 5.18.107 (root docs/76 §J F-8)
            if (empty($send['ok'])) {
                $this->log('warn', "conv {$convId}: flyer send failed — " . (string)($send['error'] ?? '?'));
                return;
            }
            $this->log('info', "conv {$convId}: plans flyer sent (" . (string)$this->flyer['kind'] . ")");

            $ourId = $this->claimOwnEcho($send, $channel, 'ai.flyer');
            if ($convId > 0) {
                // Stored as a media message: the Inbox shows it happened, and
                // the model sees it in history — which is how "already sent,
                // refer back to it" becomes possible.
                $this->convSvc->storeMessage($convId, [
                    'direction'  => 'out',
                    'role'       => 'assistant',
                    'body'       => $caption !== '' ? $caption : '[plans flyer image]',
                    'media_type' => 'image',
                    'media_url'  => self::FLYER_MEDIA_TAG,
                    'agent_name' => 'DishNet AI',
                    'wa_message_id' => $ourId,
                ]);
            }
        } catch (\Throwable $e) {
            $this->log('error', 'flyer send failed: ' . $e->getMessage());
        }
    }

    private function flyerSentRecently(int $convId): bool
    {
        $hours = $this->config['wa_flyer_cooldown_hours'] ?? null;
        $hours = ($hours === null || $hours === '' || !is_numeric($hours))
               ? 24                          // default: once a day per conversation
               : max(0, (int)$hours);
        if ($hours === 0) return false;      // 0 = the model's judgement alone

        $stmt = $this->pdo->prepare(
            "SELECT sent_at FROM wa_messages
              WHERE conversation_id = ? AND direction = 'out' AND media_url = ?
              ORDER BY id DESC LIMIT 1"
        );
        $stmt->execute([$convId, self::FLYER_MEDIA_TAG]);
        $at = (string)($stmt->fetchColumn() ?: '');
        if ($at === '') return false;

        $ts = strtotime($at . ' UTC');       // sent_at is stored as UTC
        return $ts !== false && (time() - $ts) < $hours * 3600;
    }

    private function humanIsHandling(int $convId): bool
    {
        return $this->humanPauseRemaining($convId) > 0;
    }

    /**
     * Seconds left on a colleague's pause for this conversation; 0 when none.
     */
    private function humanPauseRemaining(int $convId): int
    {
        try {
            $stmt = $this->pdo->prepare('SELECT state, last_human_reply_at FROM wa_conversations WHERE id = ?');
            $stmt->execute([$convId]);
            $row = $stmt->fetch(\PDO::FETCH_ASSOC);
            if (!$row || ($row['state'] ?? '') !== 'human_active') return 0;

            $mins = $this->cooldownMinutes();
            if ($mins === 0) return 0;

            // The stamp is UTC (markHumanHandling writes gmdate) and is read
            // as UTC. strtotime() applied the process zone, and this worker
            // runs under two of them: UTC when the webhook spawns it, Africa/
            // Kampala when cron/master.php runs it. On the scheduled path the
            // stamp read three hours old and the pause never held.
            $last = UtcClock::parse($row['last_human_reply_at'] ?? '');
            if ($last <= 0) return 0;
            $left = $last + $mins * 60 - time();
            return $left > 0 ? $left : 0;
        } catch (\Throwable $e) {
            return 0;
        }
    }

    /**
     * How long the AI stays quiet after a colleague replies, in minutes.
     *
     * The point of the pause is that two answers to one question, from a
     * person and a bot at the same time, is worse than a slow answer. But 24
     * hours meant one staff reply took a customer off the AI for the rest of
     * the day, which is far longer than anyone is actually still typing. It
     * is a setting: minutes, and 0 means the AI never stands down -- it
     * simply reads what the colleague said and carries on from there.
     */
    private function cooldownMinutes(): int
    {
        $mins = $this->config['wa_human_cooldown_minutes'] ?? null;
        return ($mins === null || $mins === '' || !is_numeric($mins))
             ? 1440                      // unchanged default: 24 hours
             : max(0, (int)$mins);
    }

    /**
     * Park this question behind a colleague's pause.
     *
     * Throws WorkerDefer, so WorkerBase puts the event back unchanged for
     * when the pause should be over — never less than half a minute, never
     * more than ten, since the pause can be extended and is re-read each
     * time. A question that has waited longer than wa_parked_max_minutes
     * (default 120) is dropped with a log line: by then the colleague has
     * dealt with it or the watchdog has paged the team about it, and an
     * answer two hours late from a bot reads worse than none.
     */
    private function parkBehindHuman(array $event, int $convId, int $wait): void
    {
        $received = $this->receivedAt($event);
        $maxMin   = $this->config['wa_parked_max_minutes'] ?? null;
        $maxMin   = ($maxMin === null || $maxMin === '' || !is_numeric($maxMin)) ? 120 : max(1, (int)$maxMin);
        if ($received > 0 && (time() - $received) > $maxMin * 60) {
            $this->log('info', "conv {$convId}: human active for over {$maxMin} min — parked question dropped");
            return;
        }
        $wait = max(30, min(600, $wait));
        $this->log('info', "conv {$convId}: human active — parked for {$wait}s");
        throw new WorkerDefer($wait, 'parked: a colleague is active on this conversation');
    }

    /**
     * Did a person on our side write in this conversation after this message
     * arrived? Then the question has been dealt with and the AI adds nothing.
     *
     * Only when a cooldown is set: 0 means the AI always answers, reading
     * what the colleague said, which is that setting's whole meaning.
     */
    private function answeredMeanwhile(array $event, int $convId): bool
    {
        if ($this->cooldownMinutes() === 0) return false;
        $received = $this->receivedAt($event);
        if ($received <= 0) return false;
        return $this->convSvc->humanRepliedSince($convId, UtcClock::stamp($received));
    }

    /** When the customer's message reached the webhook, as unix time (0 if unknown). */
    private function receivedAt(array $event): int
    {
        $p = $event['_payload'] ?? [];
        $t = UtcClock::parse($p['received_at'] ?? '');
        if ($t <= 0) $t = UtcClock::parse($event['created_at'] ?? '');
        return $t;
    }

    /**
     * Claim the echo of a message we just sent, and hand back its id.
     *
     * Every outbound message returns through the webhook as fromMe. The text
     * reply has always claimed its id; the photo, document and flyer sends
     * did not, and stored no wa_message_id either, so each caption came
     * back, inserted as a 'Team' message and stood the AI down for the whole
     * cooldown — the bot went quiet right after showing someone the kit.
     * Claim in the guard's table first (the echo can arrive before the store
     * that follows), then the id goes on the row so the store dedupes too.
     */
    private function claimOwnEcho(array $send, string $channel, string $source): ?string
    {
        $ourId = trim((string)($send['data']['key']['id'] ?? ''));
        if ($ourId === '') return null;
        try {
            if (!class_exists('EvoWebhookGuard')) {
                $g = __DIR__ . '/../lib/EvoWebhookGuard.php';
                if (is_file($g)) require_once $g;
            }
            if (class_exists('EvoWebhookGuard')) {
                (new \EvoWebhookGuard($this->pdo, $this->config))
                    ->claim($ourId, $this->evo->instanceFor($channel), $source);
            }
        } catch (\Throwable $e) { /* dedupe is a backstop, not a requirement */ }
        return $ourId;
    }

    /**
     * The retry budget for a customer's message is spent.
     *
     * Five attempts over about forty minutes have failed — the model
     * unreachable, Evolution refusing — and the event is a dead letter
     * nobody reads. The customer has heard nothing for all of that time.
     * Hand over the way an unanswerable question is handed over: the thread
     * goes red for the team, the alert number buzzes, and the customer gets
     * the holding line, once.
     */
    protected function onDead(array $event, \Throwable $e): void
    {
        // 5.18.104 (root docs/73 §H.3.15): an acknowledgement is never a hand-over — P5 escalates only after a send that
        // went or may have gone; a dead acknowledgement event tells nobody, and the watchdog still pages the note.
        if (($event['event_type'] ?? '') === 'ai.voice_ack') return;
        $p       = $event['_payload'] ?? [];
        // 5.18.107 (root docs/76 §X.5): a dead alert event never hands over, even if the number was lifted meanwhile — at
        // most the alert itself, under its key and cooldown, so it cannot double one that already went
        if (($event['event_type'] ?? '') === 'wa.no_ai_alert') { $this->handleNoAiAlert($event, true); return; }
        $channel = (string)($p['channel'] ?? '');
        $phone   = (string)($p['customer_phone'] ?? '');
        $convId  = (int)($event['entity_id'] ?? 0);
        if ($channel === '' || $phone === '') return;
        // 5.18.107 (root docs/76 §X.5): on Uganda the list is read again before any hand-over. Listed, or still unreadable:
        // no hand-over, one central alert and one line without the phone. Only a readable list without the number goes on.
        if ($this->noAiDead($channel, $phone, $convId)) return;
        // 5.18.109 (root docs/81 §Y.3 A5): a Part E turn never hands over — the Inbox mark and Part E's own alert instead
        if ($this->existingCustomerDead($event, $e, $channel, $phone, $convId)) return;
        $attempts = (int)($event['attempts'] ?? 0) + 1;
        // 5.18.86 (docs/65 §I): the holding line is a send like any other. With the registry on it goes only where the
        // reply could have gone — the number the message arrived on, still that channel's; otherwise the person is told
        // and the customer is sent nothing from a number that may be the wrong one.
        $mayHold = !$this->evo->registryOn()
                || $this->evo->replyRoute($channel, (string)($p['whatsapp_instance'] ?? ''))['ok'];
        $this->escalate($convId, $channel, $phone,
            "no reply after {$attempts} attempts (" . mb_substr($e->getMessage(), 0, 80) . ')', !$mayHold);
    }

    /**
     * 5.18.86 (docs/65 §I, §J): the role the brain plays on this channel, or null when no reply may leave on it.
     *
     * Registry off: the channel itself, exactly as before — this returns at its first line. Registry on: the channel's
     * registry role, if the channel is known and active, its assistant on, and its instance the one the message arrived
     * on. A channel whose assistant is off is left for the team without a word. Any other refusal hands the conversation
     * to a person and sends the customer nothing — no reply and no holding line — because the only number left to send
     * from is one the customer may never have written to. Logs name the channel id and the reason, never a number.
     */
    private function replyRoleOrRefuse(string $channel, string $inboundInstance, int $convId, string $phone): ?string
    {
        if (!$this->evo->registryOn()) return $channel;
        $route = $this->evo->replyRoute($channel, $inboundInstance);
        if ($route['ok']) return $route['context']->role();
        if ($route['reason'] === 'ai_disabled' || $route['reason'] === 'internal_numbers_incomplete') {
            $this->log('info', "conv {$convId}: " . ($route['reason'] === 'ai_disabled' ? 'the assistant is off'
                : 'the department numbers are not all verified') . " on channel {$channel} — kept for the team, not answered");
            return null;
        }
        $this->log('warn', "conv {$convId}: reply NOT sent on channel {$channel} — {$route['reason']}; handed to a person");
        $this->escalate($convId, $channel, $phone,
            'no reply sent: the number for this chat could not be confirmed (' . $route['reason'] . ')', true);
        return null;
    }

    /**
     * 5.18.90 (docs/65 §AD): what a refusal by the automated-send policy means for this turn. '' → false, go on.
     * Silent reasons (the recipient is DishNet's own, the assistant is off, the department numbers are not recorded) →
     * true, and the team has the message. A registry that could not be read → throw: EventBus retries, nothing having been
     * sent. Anything else — the number paused, switched off, moved or not verified since this process read the registry —
     * → true, and a person is told, exactly as a refused reply route is; the customer gets no holding line from a number
     * that may not be the one they wrote to. Never sent from another number.
     */
    private function refusedByPolicy(string $why, int $convId, string $channel, string $phone, ?array $yes = null): bool   // 5.18.108 (root docs/77 §QF.6.7): $yes
    {
        if ($why === '') return false;
        if (\AutomationPolicy::silent($why)) {
            $this->log('info', "conv {$convId}: nothing automated on channel {$channel} ({$why}) — kept for the team, not answered");
            // 5.18.108 (root docs/77 §QF.6.7): a YES or payment turn is not lost: one alert on its own key, no hand-over
            if ($yes !== null) $this->yesNotify($convId, $channel, $phone, $this->yesReason($yes, 'policy', $why), $this->yesKey($convId, $yes));
            return true;
        }
        if ($why === 'registry_unreadable') {
            throw new \RuntimeException('the channel registry could not be read; nothing was sent');
        }
        // 5.18.108 (root docs/77 §QF.6.7): a YES or payment turn's hand-over on its own key, with the combined reason
        if ($yes !== null) {
            $this->log('warn', "conv {$convId}: YES or payment reply NOT sent on channel {$channel} — refused by the automated-send policy ({$why}); handed to a person");
            $this->escalateYes($convId, $channel, $phone, $this->yesReason($yes, 'policy', $why), $this->yesKey($convId, $yes), true);
            return true;
        }
        $this->log('warn', "conv {$convId}: reply NOT sent on channel {$channel} — refused by the automated-send policy ({$why}); handed to a person");
        $this->escalate($convId, $channel, $phone,
            'no reply sent: this chat\'s number may not send the assistant\'s reply now (' . $why . ')', true);
        return true;
    }

    /**
     * 5.18.86 (docs/65 §K): where a lead came from, for AiLeadService — null with the registry off, so the 5.18.87 lead
     * is written field for field. The business number is the registry's own, null until a number is verified.
     */
    private function leadOrigin(string $channel, int $convId): ?array
    {
        if (!$this->evo->registryOn()) return null;
        $ctx = $this->evo->channelContext($channel);
        if ($ctx === null) return null;
        return [
            'channel_id'          => $ctx->id(),
            'channel_role'        => $ctx->role(),
            // 5.18.90: a department's number is recorded now (docs/65 §AD) but its leads stay as they were — no number.
            'source_number'       => $ctx->isDepartment() ? null : $ctx->businessNumber(),
            'channel_owner_type'  => $ctx->ownerType(),
            'channel_owner_id'    => $ctx->ownerId(),
            'territory_region_id' => $ctx->territoryRegionId(),
            'conversation_id'     => $convId,
        ];
    }

    /** 5.18.54 (docs/46 row 31): Uganda only. */
    private function noResendAfterDoubt(): bool
    {
        try {
            require_once dirname(__DIR__) . '/lib/NotifyGate.php';
            return \NotifyGate::applies(\NotifyGate::EVO_RETRY, $this->config, $this->dataDir !== '' ? $this->dataDir : null);
        } catch (\Throwable $e) {
            return false;
        }
    }

    /**
     * @param bool $alreadyAnswered The customer has had a reply this turn, so the
     *                              holding line would be a second message saying
     *                              the same thing.
     */
    private function escalate(int $convId, string $channel, string $phone, string $reason,
                              bool $alreadyAnswered = false): void
    {
        // 5.18.104 (root docs/73 §H.3.2 (a); dev :1614-1621): the hand-over itself lives in lib/Handover.php, so the media
        // worker and P5 hand a voice note to a person through EXACTLY this path — needs_human, the wa.escalation event,
        // the staff alert, the holding line once. The statements are the ones that stood here, in their order; the
        // private name and this signature are kept (tests/test_handover_message.php reflects on them).
        if (!class_exists('Handover')) require_once dirname(__DIR__) . '/lib/Handover.php';
        \Handover::escalate($this->pdo, $this->bus, $this->store, (array)$this->config, $this->evo, $this->convSvc,
            $convId, $channel, $phone, $reason, $alreadyAnswered,
            function (string $level, string $message): void { $this->log($level, $message); }, 'ai_reply_worker',
            $this->handoverOwner($channel));
    }

    // ── 5.18.107 (root docs/76 §W.1): one reply to a burst of typed messages, Uganda only ────────────────────────

    /** @var \BurstMerge|null */
    private $burstMemo = null;

    /** 5.18.107 (root docs/76 §W.1): the burst's queries — the one object a test replaces to make one of them fail. */
    protected function burst(): \BurstMerge
    {
        if ($this->burstMemo === null) {
            $this->burstMemo = new \BurstMerge($this->pdo);
        }
        return $this->burstMemo;
    }

    /**
     * 5.18.107 (root docs/76 §W.1): the steps apply to a typed message (queued by the webhook, not a voice transcript) of a
     * conversation above 0 — conversation 0 is shared by every message whose store failed — and only behind the Uganda
     * gate (voiceUg(), false on any doubt). On South Sudan nothing is read or written.
     */
    private function burstApplies(array $event, array $p, int $convId): bool
    {
        if ($convId <= 0) return false;
        if ((string)($event['created_by'] ?? '') !== 'evo_webhook' || (string)($p['origin'] ?? '') === 'voice') return false;
        return $this->voiceUg();
    }

    /** 5.18.107 (root docs/76 §W.1): a stored event's payload, decoded ([] when it cannot be). */
    private static function burstPayload(array $row): array
    {
        $pl = json_decode((string)($row['payload'] ?? ''), true);
        return is_array($pl) ? $pl : [];
    }

    /** 5.18.107 (root docs/76 §W.1 step 1): is this row's text already carried by a newer message? Logs ids only. */
    private function burstCarried(array $event, int $convId): bool
    {
        $eid = (int)$event['id'];
        $by = array_values(array_filter(\BurstMerge::marks($this->burst()->ownError($eid)),
                                        function (int $m) use ($eid): bool { return $m !== $eid; }));
        if ($by === []) return false;
        $this->log('info', "conv {$convId}: event #{$eid} is answered with #{$by[0]} — nothing to send for it");
        return true;
    }

    /**
     * 5.18.107 (root docs/76 §W.1 step 2): step aside for the newest typed event of this conversation that has not run yet
     * (pending or processing), carries no mark (read with its status) and was created within the window after this one.
     * One that is done, failed or dead does not count. The mark goes on this row, after any note; a write that fails
     * propagates. Logs the conversation and event ids only.
     */
    private function burstStepAside(array $event, int $convId, string $message): bool
    {
        if (!\BurstMerge::on($this->config) || $this->brain->asksForHuman(trim($message))) return false;
        $eid = (int)$event['id'];
        $until = \BurstMerge::shift((string)($event['created_at'] ?? ''), \BurstMerge::window($this->config) * 60);
        if ($until === '') return false;
        $newer = 0;
        foreach ($this->burst()->newer($convId, $eid, $until) as $r) {
            if ((string)(self::burstPayload($r)['origin'] ?? '') === 'voice') continue;
            if (\BurstMerge::marks(isset($r['error']) ? (string)$r['error'] : null) !== []) continue;
            $newer = max($newer, (int)$r['id']);
        }
        if ($newer === 0) return false;
        $this->burst()->markAside($eid, $newer);
        $this->log('info', "conv {$convId}: event #{$eid} steps aside for the newer message #{$newer}");
        return true;
    }

    /**
     * 5.18.107 (root docs/76 §W.1 step 3): the claim (switch on), then the collection from this event, the seed. An older
     * event that asks for a person, that a colleague answered meanwhile (answeredMeanwhile), or that is a voice transcript
     * is neither claimed nor collected; a marked one is never claimed again. The older texts share BurstMerge::BUDGET
     * characters, dropped whole, oldest first; this message is never cut and comes last. A failure propagates.
     *
     * @return array{0:string,1:array} the turn's message and payload
     */
    private function burstGather(array $event, array $p, int $convId, string $message): array
    {
        $eid = (int)$event['id'];
        $bm = $this->burst();
        if (\BurstMerge::on($this->config)) {
            $since = \BurstMerge::shift((string)($event['created_at'] ?? ''), -\BurstMerge::window($this->config) * 60);
            if ($since !== '') {
                $take = [];
                foreach ($bm->older($convId, $eid, $since) as $r) {
                    $pl = self::burstPayload($r);
                    if ((string)($pl['origin'] ?? '') === 'voice') continue;
                    if (\BurstMerge::marks(isset($r['error']) ? (string)$r['error'] : null) !== []) continue;
                    if ($this->brain->asksForHuman(trim((string)($pl['message'] ?? '')))) continue;
                    if ($this->answeredMeanwhile(['_payload' => $pl] + $r, $convId)) continue;
                    $take[] = (int)$r['id'];
                }
                if ($take !== []) $bm->claim($take, $eid);
            }
        }

        // the collection: from the seed, every typed event whose mark names one already in the set, until none is new
        $rows = $bm->marked($convId, $eid);
        $set = [$eid => true];
        $texts = [];
        $pins = [];
        do {
            $grew = false;
            foreach ($rows as $r) {
                $id = (int)$r['id'];
                if (isset($set[$id])) continue;
                $named = false;
                foreach (\BurstMerge::marks(isset($r['error']) ? (string)$r['error'] : null) as $m) {
                    if (isset($set[$m])) { $named = true; break; }
                }
                if (!$named) continue;
                $set[$id] = true;
                $grew = true;
                $pl = self::burstPayload($r);
                if ((string)($pl['origin'] ?? '') === 'voice') continue;
                if ($this->answeredMeanwhile(['_payload' => $pl] + $r, $convId)) continue;
                $text = (string)($pl['message'] ?? '');
                if (trim($text) !== '') $texts[$id] = $text;
                if (is_array($pl['location'] ?? null)) $pins[$id] = $pl['location'];
            }
        } while ($grew);
        if ($texts === [] && $pins === []) return [$message, $p];

        ksort($texts);
        $dropped = 0;
        while ($texts !== [] && array_sum(array_map('mb_strlen', $texts)) > \BurstMerge::BUDGET) {
            reset($texts);
            unset($texts[key($texts)]);   // never array_shift(): it renumbers the event-id keys
            $dropped++;
        }
        // the pin: the handler's own always wins; else the newest in the set, even when its text was dropped
        if (!is_array($p['location'] ?? null) && $pins !== []) {
            krsort($pins);
            $p['location'] = reset($pins);
        }
        $ids = array_keys($texts);
        $this->log('info', sprintf('conv %d: event #%d answers %d earlier message(s)%s%s', $convId, $eid, count($ids),
            $ids !== [] ? ' (#' . implode(', #', $ids) . ')' : '',
            $dropped > 0 ? "; {$dropped} left out by the " . number_format(\BurstMerge::BUDGET) . '-character budget' : ''));
        return [implode("\n", array_merge(array_values($texts), [$message])), $p];
    }

    // ── 5.18.104 (root docs/73 §H.3.12, §H.3.15): Part V's voice paths, Uganda only ──────────────────────────────

    /** @var bool|null Uganda, for Part V's voice paths (StaffJobsGate, with the data directory); asked once per run. */
    private $voiceUgMemo = null;

    /** 5.18.104 (root docs/73 §H.3.12): Uganda, for F20 and R-13; false on any doubt. */
    private function voiceUg(): bool
    {
        if ($this->voiceUgMemo === null) {
            try {
                require_once dirname(__DIR__) . '/lib/StaffJobsGate.php';
                $this->voiceUgMemo = \StaffJobsGate::applies($this->config, $this->dataDir !== '' ? $this->dataDir : null);
            } catch (\Throwable $e) {
                $this->voiceUgMemo = false;
            }
        }
        return $this->voiceUgMemo;
    }

    /**
     * 5.18.107 (root docs/76 §J F-8): the class of the assistant's photo and flyer — CLASS_REPLY on Uganda (voiceUg(), the
     * worker's Uganda gate), CLASS_PROACTIVE elsewhere, which is what sendImage() sent before it took a class.
     */
    private function imageClass(): string
    {
        return $this->voiceUg() ? ContactOptOut::CLASS_REPLY : ContactOptOut::CLASS_PROACTIVE;
    }

    /** 5.18.107 (root docs/76 §X): the assistant-off list, with this worker's store and tenant. */
    private function noAiList(): \NoAiList
    {
        if (!class_exists('NoAiList')) require_once dirname(__DIR__) . '/lib/NoAiList.php';
        return new \NoAiList($this->pdo, (array)$this->config, $this->dataDir !== '' ? $this->dataDir : null);
    }

    /** 5.18.107 (root docs/76 §X.4): the alert for a listed number, by NoAiAlert's rules; $central sends it to the central number. */
    private function noAiAlert(int $rowId, string $channel, string $phone, int $convId, bool $central = false): string
    {
        if (!class_exists('NoAiAlert')) require_once dirname(__DIR__) . '/lib/NoAiAlert.php';
        $r = \NoAiAlert::listed($this->store, (array)$this->config, $this->dataDir !== '' ? $this->dataDir : null, $this->evo,
                                $this->pdo, $rowId, $channel, $phone, $convId, $central);
        return $r['sent'] ? 'sent to the ' . str_replace('_', ' ', $r['to']) : 'not sent (' . $r['reason'] . ')';
    }

    /**
     * 5.18.107 (root docs/76 §X.3, §X.5): true when the list holds this number — the alert goes, nothing else happens.
     * Throws, before the brain, when the list cannot be read. South Sudan: false, and the list is never read.
     */
    private function noAiHolds(string $channel, string $phone, int $convId): bool
    {
        if (!$this->voiceUg()) return false;
        try {
            $id = $this->noAiList()->listedId($phone);
        } catch (\Throwable $e) {
            throw new \RuntimeException('the assistant-off list could not be read, so nothing was answered');
        }
        if ($id === null) return false;
        $this->log('info', "conv {$convId}: the assistant is off for this number (list row #{$id}) — not answered; staff alert "
                           . $this->noAiAlert($id, $channel, $phone, $convId));
        return true;
    }

    /** 5.18.107 (root docs/76 §X.4, §X.5): the alert event, or (from onDead) the dead one — never a hand-over. */
    private function handleNoAiAlert(array $event, bool $dead = false): void
    {
        $p = $event['_payload'] ?? [];
        $id = (int)($p['no_ai_id'] ?? 0);
        $channel = (string)($p['channel'] ?? '');
        $phone = (string)($p['customer_phone'] ?? '');
        $convId = (int)($p['conversation_id'] ?? ($event['entity_id'] ?? 0));
        if ($id <= 0 || $phone === '' || !$this->voiceUg()) {
            $this->log('warn', 'wa.no_ai_alert event without its list row, or not on this install — dropping');
            return;
        }
        $this->log($dead ? 'warn' : 'info', "conv {$convId}: " . ($dead ? 'the alert event gave up; ' : '')
                   . "a number the assistant does not answer wrote in (list row #{$id}) — staff alert "
                   . $this->noAiAlert($id, $channel, $phone, $convId));
    }

    /** 5.18.107 (root docs/76 §X.5): onDead's re-check. True when it decided (no hand-over); false to hand over as before. */
    private function noAiDead(string $channel, string $phone, int $convId): bool
    {
        if (!$this->voiceUg()) return false;
        try {
            $id = $this->noAiList()->listedId($phone);
        } catch (\Throwable $e) {
            if (!class_exists('NoAiAlert')) require_once dirname(__DIR__) . '/lib/NoAiAlert.php';
            $r = \NoAiAlert::unreadable($this->store, (array)$this->config, $this->evo, $this->pdo, 'conv:' . $convId,
                                        $channel, $phone, $convId);
            $this->log('warn', "conv {$convId}: no reply was sent and the assistant-off list could not be read — not handed over;"
                               . ' central staff alert ' . ($r['sent'] ? 'sent' : 'not sent (' . $r['reason'] . ')'));
            return true;
        }
        if ($id === null) return false;
        $this->log('warn', "conv {$convId}: no reply was sent and the assistant is off for this number (list row #{$id}) — not"
                           . ' handed over; central staff alert ' . $this->noAiAlert($id, $channel, $phone, $convId, true));
        return true;
    }

    /** 5.18.107 (root docs/76 §X.3, §X.5): true when a voice acknowledgement must not go (listed, or the list unreadable). */
    private function noAiAckSkip(array $event): bool
    {
        if (!$this->voiceUg()) return false;
        $p = $event['_payload'] ?? [];
        $convId = (int)($event['entity_id'] ?? 0);
        try {
            $id = $this->noAiList()->listedId(trim((string)($p['customer_phone'] ?? '')));
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: no voice acknowledgement — the assistant-off list could not be read");
            return true;
        }
        if ($id === null) return false;
        $this->log('info', "conv {$convId}: no voice acknowledgement — the assistant is off for this number (list row #{$id})");
        return true;
    }

    /** 5.18.104 (root docs/73 §H.3.15): P5's decision, lib/VoiceAck.php, with this worker's echo claim and logger. */
    private function handleVoiceAck(array $event): void
    {
        // 5.18.107 (root docs/76 §X.3, §X.5): no acknowledgement for a number on the assistant-off list, and none while the
        // list cannot be read — never a message to the customer then. The event is settled done; one line, no phone.
        if ($this->noAiAckSkip($event)) return;
        if (!class_exists('VoiceAck')) require_once dirname(__DIR__) . '/lib/VoiceAck.php';
        $log  = function (string $level, string $message): void { $this->log($level, $message); };
        $echo = function ($send, $ch, $src) { return $this->claimOwnEcho($send, $ch, $src); };
        (new \VoiceAck($this->pdo, $this->bus, $this->store, $this->config, $this->dataDir, $this->evo, $this->convSvc, $log, $echo))
            ->acknowledge($event);
    }

    /**
     * 5.18.104 (root docs/73 §H.3.12, ruling R19): the configuration read again from the files now
     * (lib/PluginConfig.php:75-79); null when it cannot be read.
     */
    private function freshConfig(): ?array
    {
        try {
            if (!class_exists('PluginConfig')) require_once dirname(__DIR__) . '/lib/PluginConfig.php';
            return \PluginConfig::read(dirname(__DIR__), $this->dataDir);
        } catch (\Throwable $e) {
            return null;
        }
    }

    /**
     * 5.18.104 (root docs/73 §H.3.12), F20 rule 1: where R4 answers this number, a typed message waits while an earlier voice note
     * of the conversation is still being heard — created at or before this message's received_at, under 90 s old, and
     * unsettled. Throws WorkerDefer(15), which keeps the attempt count; past 90 s the text is answered. The mode is read on
     * a fresh read (ruling R19), and only when such a note exists.
     */
    private function waitForEarlierVoice(array $event, int $convId, string $channel): void
    {
        $received = $this->receivedAt($event);
        if ($received <= 0) return;
        try {
            if (!$this->pdo->query("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = 'wa_media'")->fetchColumn()) return;
            $st = $this->pdo->prepare("SELECT 1 FROM wa_media WHERE conversation_id = ? AND kind = 'audio'
                                         AND created_at <= ? AND created_at > ?
                                         AND (status IN ('pending', 'fetching', 'transcribing')
                                              OR (status = 'fetched' AND understanding IS NULL)
                                              OR (status = 'failed' AND attempts < 3)) LIMIT 1");
            $st->execute([$convId, UtcClock::stamp($received), UtcClock::stamp(time() - 90)]);
            if ($st->fetchColumn() === false) return;
        } catch (\Throwable $e) {
            return;   // a text is never held on a read that failed
        }
        $fresh = $this->freshConfig();
        if ($fresh === null) return;
        if (!class_exists('MediaPolicy')) require_once dirname(__DIR__) . '/lib/MediaPolicy.php';
        if (\MediaPolicy::voiceMode($fresh, $this->dataDir !== '' ? $this->dataDir : null, $channel) !== 'reply') return;
        $this->log('info', "conv {$convId}: a typed message waits for an earlier voice note being transcribed");
        throw new WorkerDefer(15, 'voice: an earlier voice note is being transcribed');
    }

    /**
     * 5.18.104 (root docs/73 §H.3.12), F20 rule 2: a voice turn whose conversation has, after the note, an inbound row and after that
     * an outbound assistant row — a later message already answered — goes to a person. By row order, anchored on the
     * note's own row (its wa_message_id); without that row, on the note's received_at.
     */
    private function voiceAnsweredOutOfOrder(array $p, int $convId): bool
    {
        try {
            $wa = trim((string)($p['wa_message_id'] ?? ''));
            $anchor = 0;
            if ($wa !== '') {
                $st = $this->pdo->prepare('SELECT id FROM wa_messages WHERE conversation_id = ? AND wa_message_id = ?');
                $st->execute([$convId, $wa]);
                $anchor = (int)($st->fetchColumn() ?: 0);
            }
            if ($anchor > 0) {
                $st = $this->pdo->prepare("SELECT MIN(id) FROM wa_messages WHERE conversation_id = ? AND direction = 'in' AND id > ?");
                $st->execute([$convId, $anchor]);
            } else {
                $recv = UtcClock::parse((string)($p['received_at'] ?? ''));
                if ($recv <= 0) return false;
                $st = $this->pdo->prepare("SELECT MIN(id) FROM wa_messages WHERE conversation_id = ? AND direction = 'in' AND created_at > ?");
                $st->execute([$convId, UtcClock::stamp($recv)]);
            }
            $later = (int)($st->fetchColumn() ?: 0);
            if ($later <= 0) return false;
            $st = $this->pdo->prepare("SELECT 1 FROM wa_messages WHERE conversation_id = ? AND direction = 'out' AND role = 'assistant'
                                         AND id > ? LIMIT 1");
            $st->execute([$convId, $later]);
            return $st->fetchColumn() !== false;
        } catch (\Throwable $e) {
            return false;
        }
    }

    /** 5.18.104 (root docs/73 §H.3.12), R-13: R4 still on for this number, on a fresh read; a read that throws counts as off. */
    private function voiceReplyStillOn(string $channel): bool
    {
        $fresh = $this->freshConfig();
        if ($fresh === null) return false;
        try {
            if (!class_exists('MediaPolicy')) require_once dirname(__DIR__) . '/lib/MediaPolicy.php';
            return \MediaPolicy::voiceReplyEnabled($fresh, $this->dataDir !== '' ? $this->dataDir : null, $channel);
        } catch (\Throwable $e) {
            return false;
        }
    }

    /**
     * 5.18.89 (docs/65 §AA, decision D4): the salesperson a hand-over on this channel alerts, or null for the central
     * number alone. Only a channel that hands over to its owner, and only an owner this turn resolved.
     */
    private function handoverOwner(string $channel): ?\LineOwner
    {
        if ($this->lineOwner === null || !$this->evo->registryOn()) return null;
        $ctx = $this->evo->channelContext($channel);
        return ($ctx !== null && $ctx->handoverTo() === 'owner') ? $this->lineOwner : null;
    }

    // ── 5.18.107 (root docs/76 §E): Part K, a customer who already holds a live quotation — Uganda only ──────────────────

    /**
     * 5.18.107 (root docs/76 §E.4): Uganda (voiceUg(), the worker's StaffJobsGate) and quoted_no_prices_enabled
     * (QuoteInPlay::on()); false on any doubt. Off Uganda QuoteInPlay is never loaded.
     */
    private function quotedOn(): bool
    {
        if (!$this->voiceUg()) return false;
        try {
            if (!class_exists('QuoteInPlay')) require_once dirname(__DIR__) . '/lib/QuoteInPlay.php';
            return \QuoteInPlay::on((array)$this->config, $this->dataDir !== '' ? $this->dataDir : null);
        } catch (\Throwable $e) {
            return false;
        }
    }

    /**
     * 5.18.107 (root docs/76 §E.1): the turn's one QuoteInPlay lookup, by the customer's exact number, only with Part K on.
     * Its answer: the live quotation (ref, valid_until, owner_staff_id, owner_source, owner_first_name); 'unknown' on any
     * doubt — a read that failed, or a quotation whose number or date the prompt cannot show (BrainContext::quotationOf(),
     * the one check), so the prompt and the code never disagree about it — and the turn is then today's; or null. Never
     * throws, and the number is never logged.
     *
     * @return array|string|null
     */
    private function quotedLookup(string $phone)
    {
        if ($this->pdo === null || !$this->quotedOn()) return null;
        try {
            $r = \QuoteInPlay::forPhone($this->pdo, (array)$this->config, $this->dataDir !== '' ? $this->dataDir : null, $phone, time());
        } catch (\Throwable $e) {
            $this->log('warn', 'the live-quotation lookup failed, so this turn goes as before — ' . get_class($e));
            return \QuoteInPlay::UNKNOWN;
        }
        if (!is_array($r)) return $r === \QuoteInPlay::UNKNOWN ? \QuoteInPlay::UNKNOWN : null;
        if (!class_exists('BrainContext')) require_once dirname(__DIR__) . '/lib/BrainContext.php';
        if (\BrainContext::quotationOf($r) === null) {
            $this->log('warn', 'a live quotation whose number or date the prompt cannot show, so this turn goes as before');
            return \QuoteInPlay::UNKNOWN;
        }
        return $r;
    }

    /** 5.18.107 (root docs/76 §E.1): this turn's live quotation, or null — none, 'unknown', Part K off, or not Uganda. */
    private function quotedLive(): ?array
    {
        return is_array($this->quotedAnswer) ? $this->quotedAnswer : null;
    }

    /** 5.18.107 (root docs/76 §E.2.5, §E.4): the alert's recipient (QuoteInPlay::recipient()), resolved once a turn. */
    private function quotedRecipient(): array
    {
        if ($this->quotedRecipientMemo === null) {
            $this->quotedRecipientMemo = \QuoteInPlay::recipient($this->pdo, (array)$this->config,
                $this->dataDir !== '' ? $this->dataDir : null, (array)$this->quotedLive());
        }
        return $this->quotedRecipientMemo;
    }

    /** 5.18.107 (root docs/76 §E.4): quoted_reply_text, by the one helper, with the alert's own recipient (Part Q calls this too). */
    private function quotedReplyText(): string
    {
        return \QuoteInPlay::replyText((array)$this->config, (array)$this->quotedLive(), $this->quotedRecipient());
    }

    /**
     * 5.18.107 (root docs/76 §E.2.2-§E.2.4): Part K on a reply the guard passed, for a live quotation only; otherwise $ai
     * comes back as it was (South Sudan, the switch off, no live quotation, 'unknown').
     *
     *   - no flyer, photo or document, and Part Q's quotation marker ignored;
     *   - <<QUOTE>> no longer hands over: escalate is cleared only when quote_requested is set and escalate_requested is
     *     not (the reason text is never read), and the alert goes instead;
     *   - parseMarkers' holding line in place of an empty <<QUOTE>> turn (filled, not escalate_requested) becomes
     *     quoted_reply_text, so a quoted customer never gets the holding line without a hand-over behind it; the holding
     *     line before a real hand-over (filled and escalate_requested) stays, with no Part K alert;
     *   - the floor (QuotedFloor) on the final text: anything it does not excuse puts quoted_reply_text in place of the
     *     WHOLE reply, drops the lead, and stores a metadata-only event.
     *
     * What the alert needs is kept for handle(), which sends it only once the reply has gone. If any of this fails, the
     * reply is withheld as a guard failure is — the safe fallback and a hand-over — and no Part K alert follows.
     */
    private function quotedTurn(array $ai, array $ctx, string $prompt): array
    {
        $q = $this->quotedLive();
        if ($q === null) return $ai;
        try {
            $ai['send_flyer'] = false;
            $ai['photo'] = '';
            $ai['doc'] = '';
            if (array_key_exists('quotation', $ai)) $ai['quotation'] = false;
            $qr = !empty($ai['quote_requested']);
            $er = !empty($ai['escalate_requested']);
            if ($qr && !$er) {
                $ai['escalate'] = false;
                $ai['escalate_reason'] = '';
            }
            $holding = !empty($ai['filled']) && $er;
            // 5.18.107 (root docs/76 §D.4 step 2, §E.2.4; review R2): a filled holding line with no hand-over asked for is a
            // Part K refusal — quoted_reply_text takes its place, and the alert follows whatever that text says
            $refusal = !empty($ai['filled']) && !$er;
            if ($refusal) $ai['reply'] = $this->quotedReplyText();
            if (!class_exists('QuotedFloor')) require_once dirname(__DIR__) . '/lib/QuotedFloor.php';
            $fired = \QuotedFloor::fired((string)$ai['reply'], $this->quotedFloorInput($q, $ai, $ctx, $prompt));
            if ($fired !== []) {
                $was = strlen((string)$ai['reply']);
                $ai['reply'] = $this->quotedReplyText();
                $ai['lead'] = null;
                $this->quotedFloorEvent($ctx, $fired, $was);
            }
            $this->quotedTurnState = ['floor' => $fired !== [], 'quote_requested' => $qr,
                                      'refusal' => $refusal,   // 5.18.107 (root docs/76 §D.4 step 2; review R2)
                                      'silent' => $holding || !empty($ai['human_ask'])];
            return $ai;
        } catch (\Throwable $e) {
            $this->quotedTurnState = null;
            $this->log('error', 'the quoted-customer check failed, reply withheld: ' . get_class($e));
            return ['reply' => \ReplyPrivacyGuard::SAFE_FALLBACK, 'escalate' => true,
                    'escalate_reason' => 'reply withheld: the quoted-customer check failed',
                    'send_flyer' => false, 'lead' => null, 'photo' => '', 'doc' => ''];
        }
    }

    /**
     * 5.18.107 (root docs/76 §E.2.3): what the floor may excuse on this turn, read by key — never a figure of the model's.
     * The facts: the payment, office and location-pin facts and, from W.3, the OFFICE_LOCATION wa_answer it appended this
     * turn (W.3 sets $ai['office_line'] to exactly the text it appended; nothing else sets it). Never the delivery or
     * prices fact, the stock statement, the business cap, the kit note or the unlimited fact. The units: this turn's
     * hardware and accessory names, and the role each network item is printed with (NetworkEquipment::split()).
     */
    private function quotedFloorInput(array $q, array $ai, array $ctx, string $prompt): array
    {
        $cfg = (array)$this->config;
        $facts = [];
        foreach (['ai_fact_payment', 'ai_fact_office', 'ai_fact_location_pin'] as $k) {
            $v = is_scalar($cfg[$k] ?? null) ? trim((string)$cfg[$k]) : '';
            if ($v !== '' && strtolower($v) !== 'omit') $facts[] = $v;
        }
        $office = is_scalar($ai['office_line'] ?? null) ? trim((string)$ai['office_line']) : '';
        if ($office !== '') $facts[] = $office;
        $units = [];
        foreach (['hardware', 'accessories'] as $k) {
            foreach ((array)($ctx['products'][$k] ?? []) as $row) {
                if (is_array($row) && is_scalar($row['name'] ?? null)) $units[] = (string)$row['name'];
            }
        }
        $hw = $ctx['products']['hardware'] ?? null;
        if (is_array($hw) && $hw !== []) {
            try {
                if (!class_exists('NetworkEquipment')) require_once dirname(__DIR__) . '/lib/NetworkEquipment.php';
                foreach (\NetworkEquipment::split(dirname(__DIR__), $hw)[1] as $n) {
                    if (is_scalar($n['role'] ?? null)) $units[] = (string)$n['role'];
                }
            } catch (\Throwable $e) { /* the names alone */ }
        }
        $account = null;
        $acct = $ctx['account'] ?? null;
        if (($ctx['channel'] ?? '') === EvolutionApiService::CHANNEL_ACCOUNT && is_array($acct) && $acct !== []) {
            $inv = is_array($acct['invoice'] ?? null) ? $acct['invoice'] : [];
            $pay = is_array($acct['last_payment'] ?? null) ? $acct['last_payment'] : [];
            $amounts = [];
            if (isset($acct['balance']) && is_numeric($acct['balance'])) $amounts[] = abs((float)$acct['balance']);
            if (isset($inv['amount_due']) && is_numeric($inv['amount_due'])) $amounts[] = (float)$inv['amount_due'];
            if (isset($pay['amount']) && is_numeric($pay['amount'])) $amounts[] = (float)$pay['amount'];
            $account = ['amounts' => $amounts, 'number' => is_scalar($inv['number'] ?? null) ? (string)$inv['number'] : ''];
        }
        $dial = '';
        $nsn = 9;
        try {
            if (!class_exists('TenantProfile')) require_once dirname(__DIR__) . '/lib/TenantProfile.php';
            $t = \TenantProfile::current($cfg, $this->dataDir !== '' ? $this->dataDir : null);
            $dial = $t->dialCode();
            $nsn = $t->nsnLength();
        } catch (\Throwable $e) { /* the digits are then compared as written */ }
        return ['ref' => (string)$q['ref'], 'facts' => $facts,
                'phones' => [$this->quotedPhone, (string)($cfg['quote_company_phone'] ?? '')], 'prompt' => $prompt,
                'units' => implode("\n", $units), 'account' => $account, 'dial' => $dial, 'nsn' => $nsn];
    }

    /** 5.18.107 (root docs/76 §E.2.3): the floor's event — metadata only: the rules that fired, never a figure or the text. */
    private function quotedFloorEvent(array $ctx, array $fired, int $was): void
    {
        $convId = $this->turnConversationId($ctx);
        $this->log('info', sprintf('conv %d: quoted customer — a figure in the reply, replaced by the quotation pointer (%s)',
            $convId, implode(',', $fired)));
        try {
            $this->store->append('ai_security_events.json', [
                'event' => 'quoted_floor', 'at' => gmdate('c'),
                'conversation_id' => $convId, 'customer_id' => $this->turnCustomerId($ctx),
                'channel' => (string)($this->turnIds['channel_id'] ?? ($ctx['channel'] ?? '')),
                'provider' => 'ai_reply_worker', 'modality' => is_array($ctx['voice'] ?? null) ? 'voice' : 'text',
                'rules' => array_values($fired), 'replaced_length' => $was, 'status' => 'replaced',
            ]);
        } catch (\Throwable $e) {
            $this->log('warn', 'quoted floor event not stored: ' . get_class($e));
        }
    }

    /**
     * 5.18.107 (root docs/76 §E.2.5): tell the quotation's owner when this turn's Part K step ran and any of the four
     * triggers holds on the reply that was SENT (QuotedAlert::triggers()), or the turn was a Part K refusal — a filled holding
     * line with no <<ESCALATE>>, replaced by quoted_reply_text (§D.4 step 2, §E.2.4), whatever that text says (review R2).
     * Never on the human_ask turn or the holding line
     * before a hand-over; a guard block and an empty reply never reach the step. Skipped when the hand-over alert of this
     * turn is routed to the same phone — predicted by AlertService::handover()'s own routing before either is sent, phones
     * compared by digits on the international form. Never throws; no phone and no reason text from a send in the log.
     */
    private function quotedAlertAfterSend(int $convId, string $channel, string $phone, string $sent, bool $handover): void
    {
        $st = $this->quotedTurnState;
        $q = $this->quotedLive();
        if ($st === null || $q === null || !empty($st['silent'])) return;
        try {
            if (!class_exists('QuotedAlert')) require_once dirname(__DIR__) . '/lib/QuotedAlert.php';
            $why = \QuotedAlert::triggers($sent, $q, !empty($st['floor']), !empty($st['quote_requested']));
            // 5.18.107 (root docs/76 §D.4 step 2, §E.2.4; review R2): the refusal is a reason of its own, whatever the text says
            if (!empty($st['refusal'])) array_unshift($why, 'refusal');
            if ($why === []) return;
            $cfg = (array)$this->config;
            $route = $this->quotedRecipient();
            $mine = (string)($route['digits'] ?? '');
            if ($handover && $mine !== '') {
                $central = \QuoteInPlay::centralDigits($cfg, $this->dataDir !== '' ? $this->dataDir : null);
                if (in_array($mine, \QuotedAlert::handoverDigits($cfg, $this->handoverOwner($channel), $central), true)) {
                    $this->log('info', "conv {$convId}: quoted customer — the hand-over alert goes to the same phone, so no second alert");
                    return;
                }
            }
            if (!class_exists('AlertService')) require_once dirname(__DIR__) . '/lib/AlertService.php';
            $r = \QuotedAlert::send(new \AlertService($this->store, $cfg, $this->evo), $cfg, $q, $route, $phone, $channel);
            $this->log('info', sprintf('conv %d: quoted customer (%s) — alert to the %s: %s', $convId, implode(',', $why),
                !empty($route['own']) ? "quotation's owner" : 'central number',
                !empty($r['sent']) ? 'sent' : 'not sent, ' . explode(':', (string)($r['reason'] ?? ''), 2)[0]));
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: the quotation alert failed — " . get_class($e));
        }
    }

    // ── 5.18.107 (root docs/76 §D): Part Q, the connection quotation built in code — Uganda only ─────────────────────

    /**
     * 5.18.107 (root docs/76 §D.4): this turn's offer flag — ConnectionQuote::offerable() (the switch, Uganda, the hardware
     * module, a number that sells), Part K's answer null (no live quotation and not 'unknown'; it is null whenever Part K is
     * off), and the builder returning both options from this turn's kept rows. A refusal is logged with its reason, never a
     * price or a phone. Never throws: any doubt is no offer, and the turn is today's.
     */
    private function connectionQuoteOffer(string $channel, int $convId): bool
    {
        $this->quoteFigures = [];
        if (!$this->voiceUg()) return false;
        try {
            if (!class_exists('ConnectionQuote')) require_once dirname(__DIR__) . '/lib/ConnectionQuote.php';
            $cfg = (array)$this->config;
            $dir = $this->dataDir !== '' ? $this->dataDir : null;
            if (!\ConnectionQuote::offerable($cfg, $dir, $channel)) return false;
            if ($this->quotedAnswer !== null) return false;
            if ($this->quoteRows === null) {
                $this->log('info', "conv {$convId}: connection quotation not offered — no catalogue this turn");
                return false;
            }
            $b = \ConnectionQuote::build($this->quoteRows, $cfg, $this->store, $dir, dirname(__DIR__));
            // 5.18.108 (root docs/77 §QF.3.6, R5): a FEE refusal keeps the flag, with no figures. The prompt then carries the
            // <<QUOTATION>> wording and none of the non-offer rules; the marker's rebuild refuses the same way and ends as a
            // refused item ends at reply time — the colleague line, a hand-over and the staff alert — never the model's own
            // list. Staff are also told once a day, on the refusal's own key, even when no customer asks. Any other refusal is
            // today's, below.
            if (!$b['ok'] && isset($b['fee']) && (\FeeProducts::on($cfg, $dir) || \FeeProducts::fullOn($cfg, $dir))) {
                $this->log('warn', "conv {$convId}: connection quotation refused for its fees (" . (string)$b['fee'] . ') — a price question is handed to a person');
                $this->feeRefusalAlert((string)$b['fee']);
                return true;
            }
            if (!$b['ok']) {
                $this->log('info', "conv {$convId}: connection quotation not offered — " . $b['reason']);
                return false;
            }
            $this->quoteFigures = $b['figures'];
            return true;
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: connection quotation not offered — " . get_class($e));
            return false;
        }
    }

    /**
     * 5.18.107 (root docs/76 §D.4 steps 1-5): Part Q's marker in guardReply(), before its early return. Returns [the reply,
     * the block to place (or null), whether the model wrote no text of its own]. The marker is read here once and cleared.
     *   - a live quotation (Part K on): the marker is dropped and the builder never called; an empty, unescalated marker turn
     *     gets parseMarkers' holding line, which quotedTurn() then puts quoted_reply_text in place of (with the alert);
     *   - the flag unset: the marker is dropped, as the generic strip did — an empty reply takes today's empty-reply path;
     *   - the flag set: the builder runs again over the same kept rows; its block goes after the model's text, or is the
     *     whole reply when the model wrote only the marker (or parseMarkers filled the holding line for it); a refusal at
     *     reply time puts the colleague line there instead, and the turn escalates — never a half-built quotation.
     *
     * @return array{0:array,1:?string,2:bool}
     */
    private function connectionQuoteMarker(array $ai, array $ctx): array
    {
        $marker = !empty($ai['quotation']);
        if (array_key_exists('quotation', $ai)) $ai['quotation'] = false;
        if (!$marker) return [$ai, null, false];
        if ($this->quotedLive() !== null) {
            if (trim((string)($ai['reply'] ?? '')) === '' && empty($ai['escalate'])) {
                $ai['reply'] = \DishNetAiBrain::HOLDING_LINE;
                $ai['filled'] = true;
            }
            return [$ai, null, false];
        }
        if (!$this->quoteOffer) return [$ai, null, false];
        $convId = $this->turnConversationId($ctx);
        $ownEmpty = trim((string)($ai['reply'] ?? '')) === '' || !empty($ai['filled']);
        try {
            $b = \ConnectionQuote::build((array)$this->quoteRows, (array)$this->config, $this->store,
                $this->dataDir !== '' ? $this->dataDir : null, dirname(__DIR__));
        } catch (\Throwable $e) {
            $b = ['ok' => false, 'reason' => get_class($e), 'figures' => []];
        }
        if (!empty($b['ok'])) {
            $this->quoteFigures = $b['figures'];
            // 5.18.108 (root docs/77 §QF.6.1): the full layout's options — product names only, never an amount
            if ((string)($b['options'][0]['layout'] ?? '') === 'full') {
                $this->qfOpts = [];
                foreach ($b['options'] as $i => $o) {
                    $this->qfOpts[] = ['n' => $i + 1, 'option' => (string)$o['option'], 'kit' => (string)$o['kit']['name'], 'plan' => (string)$o['plan']['name']];
                }
            }
            $this->log('info', "conv {$convId}: connection quotation placed" . ($ownEmpty ? ' as the reply' : ' after the reply'));
            return [$ai, (string)$b['text'], $ownEmpty];
        }
        $this->quoteFigures = [];
        $this->log('warn', "conv {$convId}: connection quotation refused at reply time — " . (string)$b['reason']);
        $ai['escalate'] = true;
        if (trim((string)($ai['escalate_reason'] ?? '')) === '') {
            $ai['escalate_reason'] = 'the connection quotation could not be built; send it by hand';
        }
        return [$ai, \ConnectionQuote::COLLEAGUE_LINE, $ownEmpty];
    }

    // 5.18.104 (root docs/73 §H.3.2 (a)): alreadySaid() moved with the hand-over, to Handover::alreadySaid().

    /**
     * 5.18.108 (root docs/77 §QF.3.6): one alert a day per fee-refusal code — no price, no phone, no customer text. Never
     * throws: a failed alert leaves the turn as it is.
     */
    private function feeRefusalAlert(string $code): void
    {
        try {
            if (!class_exists('AlertService')) require_once dirname(__DIR__) . '/lib/AlertService.php';
            $code = preg_match('/^[a-z_]{1,20}$/', $code) === 1 ? $code : 'other';
            (new \AlertService($this->store, (array)$this->config, $this->evo))->notify('connection_quote:fee_refused:' . $code,
                "🔴 DishNet: the connection quotation cannot be built ({$code}); customers asking the price are handed to a person "
                . '— check the fee products in uCRM.', 1440);
        } catch (\Throwable $e) {
            $this->log('warn', 'the fee-refusal alert failed — ' . get_class($e));
        }
    }

    // ── 5.18.108 (root docs/77 §QF.6): a YES or a payment claim after the assistant's connection quotation, Uganda only ──

    /** 5.18.108 (root docs/77 §QF.6.6): the answer to a YES that names an option — connection_quote_yes_reply's default. */
    public const QF_YES_REPLY = 'Thank you! A colleague will prepare your quotation for Option {n} ({kit} with {plan}) and send it to you on WhatsApp shortly.';
    /** 5.18.108 (root docs/77 §QF.6.6): the answer to a YES that names none — connection_quote_yes_reply_unsure's default. */
    public const QF_YES_UNSURE = 'Thank you! A colleague will contact you shortly to confirm which option you prefer and send your quotation.';
    /** 5.18.108 (root docs/77 §QF.6.11): the answer to a payment claim — a code constant (QF-O8). */
    public const QF_PAID_REPLY = 'Thank you. A colleague will check your payment and contact you on WhatsApp shortly.';
    /** 5.18.108 (root docs/77 §QF.6.3 condition 4): connection_quote_yes_hours' default. */
    public const QF_YES_HOURS = 72;

    /** 5.18.108 (root docs/77 §QF.8.1): the full layout on this worker's configuration — Uganda and the switch. */
    private function qfFullOn(): bool
    {
        if (!$this->voiceUg()) return false;
        try {
            if (!class_exists('FeeProducts')) require_once dirname(__DIR__) . '/lib/FeeProducts.php';
            return \FeeProducts::fullOn((array)$this->config, $this->dataDir !== '' ? $this->dataDir : null);
        } catch (\Throwable $e) {
            return false;
        }
    }

    /**
     * 5.18.108 (root docs/77 §QF.6.3, §QF.6.11): the turn's fixed answer to a payment claim or a YES after the assistant's
     * quotation, or null — the model answers. Conditions, all of them, re-read now: 1 Uganda with connection_quote_enabled and
     * connection_quote_full_enabled on (a fresh read); 2 a typed turn on a conversation above 0; 3 no live uCRM quotation and
     * not unknown (Part K's answer); 4 the newest reply row of this conversation carrying cq, in any epoch, younger than
     * connection_quote_yes_hours; 3b no uCRM quotation sent on WhatsApp to this phone since it, in any status; 5 no person
     * from our side since it; 6 no hand-over since it (an event in its own second counts); the payment claim (PaymentClaim)
     * needs only these; a YES also needs 7 — the newest model reply since it asks no other question — and the grammar
     * (QuoteYes). Any read error or doubt: null, one log line with no text and no phone.
     */
    private function quotationYesTurn(int $convId, string $channel, string $phone, string $message, bool $voiceTurn): ?array
    {
        if ($convId <= 0 || $voiceTurn || $this->pdo === null || !$this->voiceUg()) return null;
        try {
            foreach (['ConnectionQuote', 'FeeProducts', 'QuoteYes', 'PaymentClaim', 'QuoteInPlay', 'HumanTakeover', 'VoiceAck', 'UtcClock', 'EmailReplyPolicy'] as $c) {
                if (!class_exists($c)) require_once dirname(__DIR__) . '/lib/' . $c . '.php';
            }
            $paid = \PaymentClaim::claim($message);
            $words = $paid === null ? \QuoteYes::words($message) : null;
            if ($paid === null && $words === null) return null;
            $fresh = $this->freshConfig();
            $dir = $this->dataDir !== '' ? $this->dataDir : null;
            if ($fresh === null) {   // a read error is a no with its one line (root docs/77 §QF.6.3, §QF.13.6 C3)
                $this->log('warn', "conv {$convId}: the YES check could not read the settings, so the model answers");
                return null;
            }
            if (!\ConnectionQuote::on($fresh, $dir) || !\FeeProducts::fullOn($fresh, $dir)) return null;                      // 1
            if ($this->quotedAnswer !== null) return null;                                                                     // 3
            $hrs = is_scalar($fresh['connection_quote_yes_hours'] ?? null) ? trim((string)$fresh['connection_quote_yes_hours']) : '';
            $hours = (preg_match('/^\d+$/', $hrs) && (int)$hrs >= 1 && (int)$hrs <= 168) ? (int)$hrs : self::QF_YES_HOURS;
            $cq = $this->yesNewestCq($convId, $hours);                                                                          // 4
            if ($cq === null) return null;
            // 3b. sentAfter() keeps its own read errors and answers null; that is a no with its one line (root docs/77
            // §QF.6.3, §QF.13.4 R-2), never a silent one
            $sent = \QuoteInPlay::sentAfter($this->pdo, $phone, $cq['sent_at'], time());
            if ($sent === null) {
                $this->log('warn', "conv {$convId}: the YES check could not read the quotation evidence, so the model answers");
                return null;
            }
            if ($sent !== false) return null;                                                                                  // 3b
            if (\HumanTakeover::since($this->pdo, $phone, [$convId], $cq['sent_at']) !== null) return null;                    // 5
            if ($this->yesEscalatedSince($convId, $cq['sent_at'])) return null;                                                // 6
            $base = ['escalate' => false, 'escalate_reason' => '', 'own_len' => 0];
            if ($paid !== null) {
                return ['reply' => self::QF_PAID_REPLY, 'cq_yes' => ['of' => $cq['id'], 'kind' => 'paid', 'option' => null, 'n' => null, 'kit' => '', 'plan' => '']] + $base;
            }
            if ($this->yesModelAsked($convId, $cq['id'])) return null;                                                          // 7
            $pick = \QuoteYes::pick((array)$words, $cq['opts']);
            $y = ['of' => $cq['id'], 'kind' => 'yes', 'option' => $pick !== null ? (string)$pick['option'] : null,
                  'n' => $pick !== null ? (int)$pick['n'] : null, 'kit' => $pick !== null ? (string)$pick['kit'] : '', 'plan' => $pick !== null ? (string)$pick['plan'] : ''];
            return ['reply' => $this->yesReplyText($fresh, $y), 'cq_yes' => $y] + $base;
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: the YES check could not be read, so the model answers — " . get_class($e));
            return null;
        }
    }

    /** 5.18.108 (root docs/77 §QF.6.1, §QF.6.3 condition 4): the newest cq row of the conversation, any epoch, in the window. */
    private function yesNewestCq(int $convId, int $hours): ?array
    {
        $st = $this->pdo->prepare("SELECT id, sent_at, metadata FROM wa_messages WHERE conversation_id = ? AND direction = 'out'
                                     AND role = 'assistant' AND " . \VoiceAck::metaHas('metadata', '"cq":') . ' ORDER BY id DESC LIMIT 1');
        $st->execute([$convId]);
        $r = $st->fetch(\PDO::FETCH_ASSOC);
        if (!is_array($r)) return null;
        $m = self::yesMeta($r['metadata'] ?? null);
        $cq = $m['cq'] ?? null;
        $t = \UtcClock::parse((string)$r['sent_at']);
        // only ever written as v1 with yes and its options: any other shape, or a time that does not parse, is a read error —
        // a no with its one line (root docs/77 §QF.6.3, §QF.13.6 C3)
        if (!is_array($cq) || (int)($cq['v'] ?? 0) !== 1 || ($cq['yes'] ?? null) !== true || !is_array($cq['opts'] ?? null) || $cq['opts'] === [] || $t === 0) {
            $this->log('warn', "conv {$convId}: the YES check could not read the quotation's record, so the model answers");
            return null;
        }
        if ($t < time() - $hours * 3600) return null;
        return ['id' => (int)$r['id'], 'sent_at' => \UtcClock::stamp($t), 'opts' => $cq['opts']];
    }

    /** 5.18.108 (root docs/77 §QF.6.3 condition 6): a wa.escalation event of the conversation at or after $sinceUtc. */
    private function yesEscalatedSince(int $convId, string $sinceUtc): bool
    {
        $st = $this->pdo->prepare("SELECT 1 FROM events WHERE event_type = 'wa.escalation' AND entity_type = 'conversation'
                                     AND entity_id = ? AND created_at >= ? LIMIT 1");
        $st->execute([$convId, $sinceUtc]);
        return $st->fetchColumn() !== false;
    }

    /**
     * 5.18.108 (root docs/77 §QF.6.3 condition 7): does the newest MODEL reply since the quotation (the quotation row
     * included) ask a question — a "?" in its own words (the own_len prefix), or lead_ask? A model reply is an assistant row
     * whose metadata carries own_len; nothing else is one (a "Hi", a holding line, a follow-up, an offer, a photo or flyer
     * row, a guard fallback).
     */
    private function yesModelAsked(int $convId, int $cqId): bool
    {
        $st = $this->pdo->prepare("SELECT body, metadata FROM wa_messages WHERE conversation_id = ? AND id >= ? AND direction = 'out'
                                     AND role = 'assistant' AND " . \VoiceAck::metaHas('metadata', '"own_len":') . ' ORDER BY id DESC');
        $st->execute([$convId, $cqId]);
        foreach ($st->fetchAll(\PDO::FETCH_ASSOC) as $r) {
            $m = self::yesMeta($r['metadata'] ?? null);
            // the newest model reply cannot be read: a doubt, so asked — the model answers (root docs/77 §QF.6.1, §QF.13.6 C4)
            if (!is_array($m) || !isset($m['own_len']) || !is_int($m['own_len'])) {
                $this->log('warn', "conv {$convId}: the YES check could not read the newest model reply, so the model answers");
                return true;
            }
            if (!empty($m['lead_ask'])) return true;
            return strpos(substr((string)$r['body'], 0, max(0, $m['own_len'])), '?') !== false;
        }
        return false;
    }

    /** A stored metadata column, decoded once and, when that gives a string, once more (both stored forms). */
    private static function yesMeta($raw): ?array
    {
        $m = is_string($raw) ? json_decode($raw, true) : null;
        if (is_string($m)) $m = json_decode($m, true);
        return is_array($m) ? $m : null;
    }

    /** 5.18.108 (root docs/77 §QF.6.6): the YES reply — the setting, unless it holds a digit or an escalation word. */
    private function yesReplyText(array $fresh, array $y): string
    {
        $stated = $y['n'] !== null;
        $key = $stated ? 'connection_quote_yes_reply' : 'connection_quote_yes_reply_unsure';
        $t = is_scalar($fresh[$key] ?? null) ? trim((string)$fresh[$key]) : '';
        if ($t !== '' && (preg_match('/\d/', $t) || !empty(\EmailReplyPolicy::scanForEscalation($t)['escalate']))) {
            $this->log('warn', "the setting {$key} holds a digit or an escalation word — the built-in text was sent");
            $t = '';
        }
        if ($t === '') $t = $stated ? self::QF_YES_REPLY : self::QF_YES_UNSURE;
        return strtr($t, ['{n}' => (string)(int)$y['n'], '{kit}' => (string)$y['kit'], '{plan}' => (string)$y['plan']]);
    }

    /** 5.18.108 (root docs/77 §QF.6.7): the turn's own alert key — escalate:conv:<id>:yes|paid:<quotation row id>. */
    private function yesKey(int $convId, array $y): string
    {
        return 'escalate:conv:' . $convId . ':' . (($y['kind'] ?? '') === 'paid' ? 'paid' : 'yes') . ':' . (int)($y['of'] ?? 0);
    }

    /** 5.18.108 (root docs/77 §QF.6.7, §QF.6.11): the hand-over's reason — fixed text, no amount, no escalation word. */
    private function yesReason(array $y, string $path, string $why = ''): string
    {
        $paid = ($y['kind'] ?? '') === 'paid';
        $fees = 'the uCRM quotation with the Regulatory Fee';   // 5.18.109 (root docs/80 §FW.3.3): no Support Charges (FW-D2)
        $what = $paid ? 'the customer says they have paid'
              : (($y['n'] ?? null) !== null ? 'the customer replied YES to Option ' . (int)$y['n'] . ', ' . $y['kit'] . ' with ' . $y['plan']
                                             : 'the customer replied YES, option not stated');
        if ($path === 'sent') {
            if ($paid) return 'the customer says they have paid after the assistant\'s connection quotation; no uCRM quotation sent on WhatsApp to this number is known since — check the payment, then make ' . $fees;
            if (($y['n'] ?? null) !== null) {
                return 'the customer replied YES to the assistant\'s connection quotation — Option ' . (int)$y['n'] . ', ' . $y['kit'] . ' with ' . $y['plan']
                     . '; no uCRM quotation sent on WhatsApp to this number is known since: make ' . $fees;
            }
            return 'the customer replied YES to the assistant\'s connection quotation — option not stated: ask which, then make ' . $fees;
        }
        $then = $paid ? ': check the payment, then make ' . $fees : ': make ' . $fees;
        if ($path === 'optout') return 'no reply sent: this number has opted out of automatic messages — ' . $what . $then;
        if ($path === 'uncertain') return 'the reply may not have reached the customer — ' . $what . ': check the chat, then make ' . $fees;
        return 'no reply sent: this chat\'s number may not send the assistant\'s reply now (' . $why . ') — ' . $what . $then;
    }

    /** 5.18.108 (root docs/77 §QF.6.7): the hand-over on the turn's own key; the private escalate() is left as it is. */
    private function escalateYes(int $convId, string $channel, string $phone, string $reason, string $key, bool $alreadyAnswered): void
    {
        if (!class_exists('Handover')) require_once dirname(__DIR__) . '/lib/Handover.php';
        \Handover::escalate($this->pdo, $this->bus, $this->store, (array)$this->config, $this->evo, $this->convSvc,
            $convId, $channel, $phone, $reason, $alreadyAnswered,
            function (string $level, string $message): void { $this->log($level, $message); }, 'ai_reply_worker',
            $this->handoverOwner($channel), $key);
    }

    /** 5.18.108 (root docs/77 §QF.6.7): a silent policy refusal's one alert on the turn's own key — no hand-over. */
    private function yesNotify(int $convId, string $channel, string $phone, string $reason, string $key): void
    {
        try {
            if (!class_exists('AlertService')) require_once dirname(__DIR__) . '/lib/AlertService.php';
            (new \AlertService($this->store, (array)$this->config, $this->evo))->notify($key,
                "🔴 DishNet: {$phone} ({$channel}) — {$reason}. Open Engage → WhatsApp → Inbox.", 30);
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: the YES alert failed — " . get_class($e));
        }
    }

    /**
     * 5.18.108 (root docs/77 §QF.6.1, §QF.7.3): the reply row's metadata. With the full layout off (or off Uganda) today's
     * encoded string, byte for byte. On: an array, encoded once by storeMessage, carrying own_len — the byte length of the
     * model's own words, only when the stored body starts with them (0 for a fixed YES or payment reply) — and cq, the
     * quotation's record, only where this turn placed the full layout's block, the body still carries its closing, and the
     * turn does not hand over; cq_yes on a YES or payment turn's row.
     *
     * @return string|array
     */
    private function replyMeta(string $channel, array $ai, string $reply)
    {
        if (!$this->qfFullOn()) return json_encode(['channel' => $channel]);
        $m = ['channel' => $channel];
        if (is_array($ai['cq_yes'] ?? null)) {
            $m['own_len'] = 0;
            $m['cq_yes'] = ['of' => (int)($ai['cq_yes']['of'] ?? 0), 'kind' => (string)($ai['cq_yes']['kind'] ?? ''), 'option' => $ai['cq_yes']['option'] ?? null];
            return $m;
        }
        if (array_key_exists('own_text', $ai)) {
            $own = trim((string)$ai['own_text']);
            if ($own === '' || strpos($reply, $own) === 0) $m['own_len'] = strlen($own);
        }
        if (is_array($ai['cq'] ?? null) && empty($ai['escalate']) && isset($m['own_len'])
            && strpos($reply, \ConnectionQuote::YES_CLOSING) !== false) {
            $m['cq'] = $ai['cq'];
        }
        return $m;
    }

    // ── 5.18.109 (root docs/81 §Y, Part E): an existing customer gets one fixed reply, then staff — Uganda only ────────

    /** Part E's helper over the plugin's store and database. */
    private function ec(): \ExistingCustomer
    {
        if (!class_exists('ExistingCustomer')) require_once dirname(__DIR__) . '/lib/ExistingCustomer.php';
        return new \ExistingCustomer($this->store, $this->pdo, (array)$this->config);
    }

    /** C1 on this install: Uganda and existing_customer_enabled. */
    private function ecOn(): bool
    {
        if (!class_exists('ExistingCustomer')) require_once dirname(__DIR__) . '/lib/ExistingCustomer.php';
        return \ExistingCustomer::on((array)$this->config, $this->dataDir !== '' ? $this->dataDir : null);
    }

    /**
     * The typing guard (§Y.3): no "typing…" when C1–C3 hold and Part E's own claim for this conversation is inside the
     * window, so a customer inside it never sees "typing…" and then nothing. Holding lines, voice acknowledgements and
     * colleagues' replies never affect it. Never throws: a doubt shows "typing…", as before.
     */
    private function ecTypingHeld(string $role, int $convId): bool
    {
        try {
            if ($convId <= 0 || !$this->ecOn() || !\ExistingCustomer::inScope($role, (array)$this->config)) return false;
            $row = $this->ec()->row($convId);
            return is_array($row) && (int)($row['at'] ?? 0) > time() - \ExistingCustomer::hours((array)$this->config) * 3600;
        } catch (\Throwable $e) {
            return false;
        }
    }

    /** The line's owner, resolved here when the reply route has not resolved it (the own-claim look-up and onDead). */
    private function ecResolveOwner(string $channel): void
    {
        if ($this->lineOwner !== null || !$this->evo->registryOn()) return;
        try {
            $this->lineOwner = \LineOwner::of($this->evo->channelContext($channel), $this->store, $this->config,
                                              $this->dataDir !== '' ? $this->dataDir : null);
        } catch (\Throwable $e) {
            $this->lineOwner = null;
        }
    }

    /**
     * The own-claim look-up (§Y.3), before the reply route: on Uganda, a conversation whose claim names THIS event goes
     * straight to A1, whatever this attempt's identity, services, route or pause would say. The switch is not read: the
     * claim is Part E's own record of a reply that may already have gone. A local read with no uCRM request; a store that
     * cannot be read leaves the turn as before. True when handled.
     */
    private function ecOwnClaim(array $event, string $channel, string $phone, int $convId): bool
    {
        if ($convId <= 0 || !$this->voiceUg()) return false;
        $eventId = (int)($event['id'] ?? 0);
        if ($eventId <= 0) return false;
        try {
            $row = $this->ec()->row($convId);
        } catch (\Throwable $e) {
            return false;
        }
        if (!is_array($row) || (int)($row['event_id'] ?? 0) !== $eventId) return false;
        // neither the line's owner nor Part K's quotation is resolved before the reply route; the alert needs both (E10, E8)
        $this->ecResolveOwner($channel);
        $this->quotedAnswer = $this->quotedLookup($phone);
        $this->ecArmed($row, $eventId, 1, $convId, $channel, $phone, '');
        return true;
    }

    /**
     * Part E's check (§Y.3, C1–C5 and A1–A4), after buildContext and the voice turn's re-check, before Part QF's YES check
     * (QF58) and the model. True: Part E has handled the turn (a fixed reply, or nothing inside the window); the event is
     * done. False: the turn is the assistant's, exactly as before — the switch off, out of scope, not exactly one client,
     * no live service, or a read or claim that failed (Part E fails open, E4). Throws ExistingCustomerSendFailed when its
     * send certainly did not go, so EventBus retries it and the retry reaches this check again.
     */
    private function existingCustomerTurn(array $event, string $role, string $channel, string $phone, int $convId, array $context): bool
    {
        if ($convId <= 0 || !$this->ecOn()) return false;                                         // C1, C2
        $cfg = (array)$this->config;
        if (!\ExistingCustomer::inScope($role, $cfg)) return false;                               // C3
        $clientId = (int)($this->turnIds['customer_id'] ?? 0);                                    // C4: exactly one client
        if ($clientId <= 0 || !empty($context['identity_ambiguous'])) return false;
        $this->ecRole = $role;
        // C5: a well-formed non-empty list from buildContext decides; otherwise Part E reads the services itself, briefly
        $rows = $this->ecRows;
        // 5.18.109 (root docs/81 §Z.2.2): Part U's strict list decides even when empty, so no second request is made
        if (!($this->usStrict && is_array($rows)) && !\ExistingCustomer::wellFormed($rows)) {
            $read = $this->tools->liveServices($clientId, true);
            if (empty($read['ok']) || !is_array($read['data'] ?? null)) {
                $this->log('info', "conv {$convId}: existing-customer check could not read services — the assistant answers");
                return false;
            }
            $rows = $read['data'];
            $this->ecRead = $rows;   // 5.18.109 (root docs/81 §Z.2.2): for Part U's recompute
        }
        $odd = \ExistingCustomer::unexpected($rows);
        if ($odd > 0) $this->log('warn', "conv {$convId}: existing-customer check saw {$odd} service(s) with an unexpected status code");
        $live = \ExistingCustomer::liveCount($rows);
        if ($live === 0) return false;

        $name = (string)($context['customer']['name'] ?? '');
        $now = time();
        $window = \ExistingCustomer::hours($cfg) * 3600;
        $eventId = (int)($event['id'] ?? 0);
        $ec = $this->ec();
        // A1: is the window armed? Form 1, Part E's own claim; form 2, a colleague replied; form 3, another automated promise
        try {
            $row = $ec->row($convId);
            $form = \ExistingCustomer::claimArms($row, $clientId, $window, $now) ? 1
                : ($ec->colleagueReplied($phone, $convId, $now - $window) ? 2 : ($ec->promised($convId, $now - $window) ? 3 : 0));
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: existing-customer window could not be read — the assistant answers");
            return false;
        }
        if ($form > 0) {
            $this->ecArmed($form === 1 ? $row : null, $eventId, $form, $convId, $channel, $phone, $name);
            return true;
        }
        // A2: claim the window, then send
        try {
            $got = $ec->claim($convId, $clientId, $eventId, $window, $now);
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: existing-customer claim could not be written — the assistant answers");
            return false;
        }
        if ($got !== 'claimed') {
            $armedRow = null;
            try { $armedRow = $ec->row($convId); } catch (\Throwable $e) { $armedRow = null; }
            $this->ecArmed($armedRow, $eventId, 1, $convId, $channel, $phone, $name);
            return true;
        }
        [$text, $refused] = \ExistingCustomer::replyText($cfg);
        if ($refused) $this->log('warn', "conv {$convId}: existing_customer_reply_text is not usable (too long, or an escalation word) — the built-in text goes");
        $send = $this->evo->sendText($channel, $phone, $text, ContactOptOut::CLASS_REPLY);
        // A4: not confirmed — Part E's own branch; never refusedByPolicy, never Handover
        if (\EvolutionApiService::policyRefused($send)) {
            $why = (string)\EvolutionApiService::policyReason($send);
            $this->ecRelease($ec, $convId, $eventId);
            $this->ecMark($ec, $convId);   // 5.18.109 (root docs/81 §Y.3 A4): every row of A4 marks, the retried one too
            if ($why === 'registry_unreadable') throw new \ExistingCustomerSendFailed('existing-customer reply refused: the registry could not be read');
            $this->log('info', "conv {$convId}: existing customer — the fixed reply was refused by the send policy ({$why})");
            $this->ecAlert('failed', $convId, $channel, $phone, $name);
            return true;
        }
        if (!empty($send['suppressed'])) {
            $this->ecRelease($ec, $convId, $eventId);
            $this->ecMark($ec, $convId);
            $this->log('info', "conv {$convId}: existing customer — the fixed reply was not sent: this number has opted out of automatic messages");
            $this->ecAlert('failed', $convId, $channel, $phone, $name);
            return true;
        }
        if (empty($send['ok'])) {
            if (\EvolutionApiService::mayHaveBeenSent($send)) {
                try { $ec->update($convId, $eventId, ['state' => 'doubtful']); }
                catch (\Throwable $e) { $this->log('warn', "conv {$convId}: existing-customer claim could not be updated — " . get_class($e)); }
                $this->ecMark($ec, $convId);
                $this->log('warn', "conv {$convId}: existing customer — the fixed reply may have been sent (no answer from WhatsApp); not sent again");
                $this->ecRecordAlert($ec, $convId, $eventId, $this->ecAlert('doubt', $convId, $channel, $phone, $name), 0);
                return true;
            }
            $this->ecRelease($ec, $convId, $eventId);
            $this->ecMark($ec, $convId);   // 5.18.109 (root docs/81 §Y.3 A4): marked before the retry, as every row of A4
            throw new \ExistingCustomerSendFailed('existing-customer reply not sent: ' . mb_substr((string)($send['error'] ?? '?'), 0, 80));
        }
        // A3: a confirmed send. Bookkeeping only from here: caught and logged, never thrown (the claim stops a second send)
        try {
            $this->claimOwnEcho($send, $channel, 'ai.existing_customer');
            try { $ec->update($convId, $eventId, ['state' => 'sent']); }
            catch (\Throwable $e) { $this->log('warn', "conv {$convId}: existing-customer claim could not be updated — " . get_class($e)); }
            $this->convSvc->storeMessage($convId, [
                'direction'     => 'out',
                'role'          => 'assistant',
                'body'          => $text,
                'agent_name'    => 'DishNet AI',
                'wa_message_id' => (string)($send['data']['key']['id'] ?? '') ?: null,
                'event_key'     => \ExistingCustomer::EVENT_KEY,
                // fixed operator text, like the holding line: never own_len, cq or cq_yes (root docs/81 §R.3 E-03)
                'metadata'      => ['channel' => $channel, 'source' => \ExistingCustomer::SOURCE],
            ]);
            $this->ecMark($ec, $convId);
            $this->ecRecordAlert($ec, $convId, $eventId, $this->ecAlert('after', $convId, $channel, $phone, $name), 0);
            $this->log('info', sprintf('conv %d: existing customer, %d live service(s) — fixed reply sent', $convId, $live));
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: existing-customer bookkeeping after the send failed — " . get_class($e));
        }
        return true;
    }

    /**
     * A1 (§Y.3): the window is armed. Nothing goes to the customer; the Inbox mark; the alert the claim's state decides — a
     * claim left `claimed` becomes `doubtful` (the doubtful alert), a `doubtful` one keeps it, this event's own `sent` one
     * gets the after-reply alert (a re-run), and any other `sent` claim or forms 2 and 3 the in-window alert. A claim whose
     * own alert did not certainly go is alerted again under its key with :try<n>, at most three times (§Y.7). Never throws.
     */
    private function ecArmed(?array $row, int $eventId, int $form, int $convId, string $channel, string $phone, string $name): void
    {
        try {
            $ec = $this->ec();
            $kind = 'window';
            $claimEvent = is_array($row) ? (int)($row['event_id'] ?? 0) : 0;
            $state = is_array($row) ? (string)($row['state'] ?? '') : '';
            if ($form === 1 && is_array($row)) {
                if ($state === 'claimed') {
                    try { $ec->update($convId, $claimEvent, ['state' => 'doubtful']); }
                    catch (\Throwable $e) { $this->log('warn', "conv {$convId}: existing-customer claim could not be updated — " . get_class($e)); }
                    $kind = 'doubt';
                } elseif ($state === 'doubtful') {
                    $kind = 'doubt';
                } elseif ($state === 'sent' && $claimEvent === $eventId) {
                    $kind = 'after';
                }
            }
            $this->ecMark($ec, $convId);
            $tries = is_array($row) ? (int)($row['tries'] ?? 0) : 0;
            if ($form === 1 && is_array($row) && empty($row['alert']) && $tries < \ExistingCustomer::ALERT_TRIES
                && in_array($state, ['claimed', 'doubtful', 'sent'], true)) {
                $again = $state === 'sent' ? 'after' : 'doubt';
                $this->ecRecordAlert($ec, $convId, $claimEvent, $this->ecAlert($again, $convId, $channel, $phone, $name, $tries + 1), $tries + 1);
            } else {
                $this->ecAlert($kind, $convId, $channel, $phone, $name);
            }
            $this->log('info', "conv {$convId}: existing customer, inside the window — no automatic reply");
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: existing-customer in-window step failed — " . get_class($e));
        }
    }

    /**
     * A5 (§Y.3), from onDead after Part X's re-check: a Part E turn — its exception, or a claim naming this event in any
     * state — never hands over. The mark and the alert A1 would send for that claim, or, with no claim (the send certainly
     * failed and the claim was released), the could-not-be-sent alert. True when it was a Part E turn.
     */
    private function existingCustomerDead(array $event, \Throwable $e, string $channel, string $phone, int $convId): bool
    {
        if ($convId <= 0 || !$this->voiceUg()) return false;
        $eventId = (int)($event['id'] ?? 0);
        $row = null;
        try { $row = $this->ec()->row($convId); } catch (\Throwable $t) { $row = null; }
        $ours = is_array($row) && $eventId > 0 && (int)($row['event_id'] ?? 0) === $eventId;
        if (!($e instanceof \ExistingCustomerSendFailed) && !$ours) return false;
        $this->ecResolveOwner($channel);
        if ($ours) {
            $this->ecArmed($row, $eventId, 1, $convId, $channel, $phone, '');
        } else {
            try { $this->ecMark($this->ec(), $convId); } catch (\Throwable $t) { /* the alert still goes */ }
            $this->ecAlert('failed', $convId, $channel, $phone, '');
            $this->log('warn', "conv {$convId}: existing customer — the fixed reply could not be sent on any attempt; staff told, no hand-over");
        }
        return true;
    }

    /** The Inbox mark, its failure logged and swallowed. */
    private function ecMark(\ExistingCustomer $ec, int $convId): void
    {
        try { $ec->mark($convId); }
        catch (\Throwable $e) { $this->log('warn', "conv {$convId}: existing-customer mark failed — " . get_class($e)); }
    }

    /** Release this event's claim, its failure logged and swallowed (a release that failed leaves the window armed, §Y.11). */
    private function ecRelease(\ExistingCustomer $ec, int $convId, int $eventId): void
    {
        try { $ec->release($convId, $eventId); }
        catch (\Throwable $e) { $this->log('warn', "conv {$convId}: existing-customer claim could not be released — " . get_class($e)); }
    }

    /** Record on the claim whether its alert certainly went (every copy reported sent), and the attempt number. */
    private function ecRecordAlert(\ExistingCustomer $ec, int $convId, int $eventId, array $res, int $tries): void
    {
        $ok = $res !== [] && count(array_filter($res, function ($r) { return !empty($r['sent']); })) === count($res);
        try { $ec->update($convId, $eventId, ['alert' => $ok, 'tries' => $tries]); }
        catch (\Throwable $e) { $this->log('warn', "conv {$convId}: existing-customer claim could not be updated — " . get_class($e)); }
    }

    /**
     * Part E's alert (§Y.7) through AlertService::existingCustomer: the line's hand-over routing (handoverOwner, E10), the
     * live quotation's owner too with Part K on (E8). Never throws; [] when it could not be attempted.
     */
    private function ecAlert(string $kind, int $convId, string $channel, string $phone, string $name, int $try = 0): array
    {
        try {
            if (!class_exists('AlertService')) require_once dirname(__DIR__) . '/lib/AlertService.php';
            $cfg = (array)$this->config;
            $line = $this->lineOwner !== null ? $this->lineOwner->firstName() . "'s line"
                : ($this->ecRole === 'support' ? 'the support number' : ($this->ecRole === 'account' ? 'the accounts number'
                    : ($this->ecRole === 'sales' ? 'the sales number' : 'the number they wrote to')));
            $quoteTo = ''; $quoteRef = '';
            $live = $this->quotedLive();
            if ($live !== null) {
                $rcp = $this->quotedRecipient();
                $quoteTo = (string)($rcp['to'] ?? '');
                $quoteRef = (string)($live['ref'] ?? '');
            }
            return (new \AlertService($this->store, $cfg, $this->evo))->existingCustomer($convId, $phone, $name, $line, $kind,
                $this->handoverOwner($channel), \ExistingCustomer::cooldownHours($cfg) * 60, $this->ec()->humanActive($convId),
                $quoteTo, $quoteRef, $try);
        } catch (\Throwable $e) {
            $this->log('warn', "conv {$convId}: existing-customer alert failed — " . get_class($e));
            return [];
        }
    }

    // ── 5.18.109 (root docs/81 §Z.2, Part U): a customer's standing in the prompt ─────────────────────────────────────────

    /** Part U's switch, customer_standing_enabled, on Uganda. */
    private function usOn(): bool
    {
        if (!class_exists('CustomerStanding')) require_once dirname(__DIR__) . '/lib/CustomerStanding.php';
        return \CustomerStanding::on((array)$this->config, $this->dataDir !== '' ? $this->dataDir : null);
    }

    /**
     * 5.18.109 (root docs/81 §Z.2.2): the standing from Part U's strict read, on the customer of $ctx. A failed or malformed
     * read is `unknown`, and has_service is left out, so the sales posture is service mode, as the comment above it meant.
     * `other` gets one warn line, with no client data.
     */
    private function usStand(array &$ctx, array $svc, int $convId): void
    {
        $rows = !empty($svc['ok']) && is_array($svc['data'] ?? null) ? $svc['data'] : null;
        $this->usStrict = $rows !== null;
        $ctx['customer']['standing'] = \CustomerStanding::of($rows, \CustomerStanding::leadFlag($ctx['customer']));
        if ($ctx['customer']['standing'] === 'other') {
            $this->log('warn', "conv {$convId}: customer standing — a service at a status code other than 1, 2, 3 or 5");
        }
    }

    /** 5.18.109 (root docs/81 §Z.2.2, VU-30): BrainContext::build, its input kept when Part U is on, for the recompute. */
    private function usBuild(bool $keep, string $state, array $in): array
    {
        if ($keep) $this->usInput = [$state, $in];
        return \BrainContext::build($state, $in);
    }

    /**
     * 5.18.109 (root docs/81 §Z.2.2, VU-10, VU-30): Part U's recompute, after Part E's check and before Part QF's YES check.
     * Only when the standing is `unknown` and Part E's own read returned rows this turn. On the sales lines the kept input
     * gets the standing and has_service and is built again through BrainContext::build, so the contract still governs and
     * every other leaf (the fees among them) is what it was; on support and accounts the legacy customer gets the standing.
     * It makes no request and never touches quotedAnswer, quoteRows, quoteFigures, qfOpts or the message.
     */
    private function usRecompute(string $role, array $context): array
    {
        $rows = $this->ecRead;
        if (!is_array($rows) || !is_array($context['customer'] ?? null) || ($context['customer']['standing'] ?? null) !== 'unknown') return $context;
        if (!class_exists('CustomerStanding')) require_once dirname(__DIR__) . '/lib/CustomerStanding.php';
        if ($role === EvolutionApiService::CHANNEL_SALES) {
            if (!is_array($this->usInput) || !is_array($this->usInput[1]['customer'] ?? null)) return $context;
            [$state, $in] = $this->usInput;
            $in['customer']['standing']    = \CustomerStanding::of($rows, \CustomerStanding::leadFlag($in['customer']));
            $in['customer']['has_service'] = \ExistingCustomer::liveCount($rows) > 0;
            $this->usInput = [$state, $in];
            return \BrainContext::build($state, $in);
        }
        $context['customer']['standing'] = \CustomerStanding::of($rows, \CustomerStanding::leadFlag($context['customer']));
        return $context;
    }
}
