<?php
declare(strict_types=1);
chdir(__DIR__);
require_once __DIR__ . '/lib/error_handler.php';
$GLOBALS['_DISHNET_ERROR_FORMAT'] = 'json';

/**
 * evo_webhook.php — authenticated Evolution API webhook receiver.
 *
 * Validates every request before it can cause anything to happen. Evolution v2
 * does not sign webhooks, so the token in the URL is the authentication and the
 * endpoint must be HTTPS.
 *
 * Contract with Evolution API (v2.3.7):
 *
 *   POST https://crm.dishnetafrica.com/_plugins/dishnet-hybrid-telecom/evo_webhook.php?token=<secret>
 *   Events: MESSAGES_UPSERT, MESSAGES_UPDATE, CONNECTION_UPDATE
 *
 * The token is the authentication — Evolution v2 does not sign payloads.
 * Because it travels in the URL, the endpoint MUST be HTTPS, and the token
 * must never be logged. See EvoWebhookGuard.
 *
 * This handler does no AI work and no CRM work. It validates, records, queues
 * and returns — normally in a few milliseconds. Everything expensive happens
 * in AiReplyWorker, driven by the existing EventBus.
 *
 * PHP 7.4 compatible.
 */

if (!function_exists('str_contains')) {
    function str_contains(string $h, string $n): bool { return $n === '' || strpos($h, $n) !== false; }
}

require_once __DIR__ . '/lib/bootstrap_data.php';
$dataDir = getDataDir(__DIR__);
if (!is_dir($dataDir)) @mkdir($dataDir, 0755, true);

require_once __DIR__ . '/lib/StoreInterface.php';
require_once __DIR__ . '/lib/SqliteStore.php';
require_once __DIR__ . '/lib/PluginConfig.php';
require_once __DIR__ . '/lib/EventBus.php';
require_once __DIR__ . '/lib/EvolutionApiService.php';
require_once __DIR__ . '/lib/EvoWebhookGuard.php';
require_once __DIR__ . '/lib/ConversationService.php';
require_once __DIR__ . '/lib/ContactOptOut.php';
require_once __DIR__ . '/lib/WaLocation.php';

/** Always answer Evolution quickly and in a shape it will not retry on. */
function evoRespond(int $code, string $outcome, array $extra = []): void
{
    http_response_code($code);
    header('Content-Type: application/json');
    echo json_encode(['status' => $code < 300 ? 'ok' : 'error', 'outcome' => $outcome] + $extra);
    exit;
}

if (($_SERVER['REQUEST_METHOD'] ?? '') !== 'POST') {
    evoRespond(405, 'post_required');
}

$store  = SqliteStore::create($dataDir);
$config = PluginConfig::load(__DIR__, $dataDir);
$pdo    = $store->getPdo();

$guard = new EvoWebhookGuard($pdo, $config, $dataDir);

// ── 1. Authenticate ──────────────────────────────────────────────────────────
list($authOk, $authErr) = $guard->authenticate();
if (!$authOk) {
    error_log(EvoWebhookGuard::safeLogLine('-', '-', 'auth_failed'));
    // 401, not 403 — and deliberately terse. Do not describe what was wrong.
    evoRespond(401, 'unauthorised');
}

// ── 2. Parse ─────────────────────────────────────────────────────────────────
$raw = file_get_contents('php://input');
if ($raw === false || $raw === '') evoRespond(400, 'empty_body');
if (strlen($raw) > 512 * 1024)     evoRespond(413, 'body_too_large');

$payload = json_decode($raw, true);
if (!is_array($payload)) evoRespond(400, 'invalid_json');

$event    = EvoWebhookGuard::normaliseEvent($payload);
$instance = trim((string)($payload['instance'] ?? ($payload['instanceName'] ?? '')));

// ── 3. Validate event ────────────────────────────────────────────────────────
if (!$guard->isAllowedEvent($event)) {
    // 200 on purpose: the event is legitimate, we simply do not act on it.
    // A non-2xx would make Evolution retry something we will never want.
    evoRespond(200, 'event_ignored', ['event' => $event]);
}

// ── 4. Validate instance ─────────────────────────────────────────────────────
// An unmapped instance is rejected rather than defaulted. Guessing here would
// route one number's customers into another number's business context.
//
// 5.18.86 (docs/65 §F, §H): forStore() is the constructor's service unless the channel registry is on (Uganda, behind
// multi_number_channels_enabled). With it on, the instance resolves to a channel id through wa_channels, and a number
// the registry knows but has switched off is refused exactly as an unknown one is — never routed to another channel.
$evo     = EvolutionApiService::forStore($config, $pdo, $dataDir);
// 5.18.90 (docs/65 §AD): DishNet's own numbers that live in the store — the salesperson numbers' owners, numbers saved
// through Settings, the numbers Evolution reports — before anything below asks the policy. Registry off: nothing.
$evo->useStaffStore($store);
$channel = $evo->channelFor($instance);
if ($channel === '') {
    if ($evo->instanceState($instance) === 'refused') {
        error_log(EvoWebhookGuard::safeLogLine($event, $instance, 'channel_disabled'));
        evoRespond(200, 'channel_disabled');
    }
    error_log(EvoWebhookGuard::safeLogLine($event, $instance, 'unknown_instance'));
    evoRespond(200, 'unknown_instance');
}
// 5.18.86 (docs/65 §D): a channel whose assistant is switched off keeps every message for the team and queues nothing.
// Always true with the registry off.
$aiOnChannel = $evo->channelAllowsAi($channel);

// Connection updates are worth recording but carry no message.
if ($event === 'connection.update') {
    $state = $payload['data']['state'] ?? ($payload['state'] ?? 'unknown');
    error_log(EvoWebhookGuard::safeLogLine($event, $instance, 'connection_' . $state));
    evoRespond(200, 'connection_recorded', ['channel' => $channel, 'state' => $state]);
}

// ── 5. Extract the message ───────────────────────────────────────────────────
$data = $payload['data'] ?? [];
if (!is_array($data)) evoRespond(200, 'no_data');

// MESSAGES_UPSERT can arrive as a single object or a list depending on build.
$messages = isset($data['key']) ? [$data] : (is_array($data) ? array_values($data) : []);

$queued  = 0;
$skipped = 0;
$_evoJ8  = null;   // 5.18.50 (docs/44 J8): Uganda's active staff numbers, read once per request when first needed
$mediaQueued = 0; $ackQueued = 0;   // 5.18.104 (root docs/73 §H.3.4): voice notes recorded for the media worker; acknowledgements queued
$_evoVoiceUg = null;                // 5.18.104 (root docs/73 §H.3.4): Uganda, for step 8c, computed once per request
$_evoNoAi = null; $noAiQueued = 0;  // 5.18.107 (root docs/76 §X.4): the assistant-off list on Uganda, read when first needed; alerts queued
$bus     = new EventBus($pdo);
$convSvc = new ConversationService($dataDir, $pdo);

foreach ($messages as $msg) {
    if (!is_array($msg) || empty($msg['key'])) { $skipped++; continue; }

    $key       = $msg['key'];
    $messageId = (string)($key['id'] ?? '');
    $fromMe    = !empty($key['fromMe']);
    $remoteJid = (string)($key['remoteJid'] ?? '');

    // Groups and broadcasts are not customer conversations.
    if (str_contains($remoteJid, '@g.us') || str_contains($remoteJid, 'broadcast')) {
        $skipped++;
        continue;
    }

    // ── 6. Replay window ─────────────────────────────────────────────────
    $ts = isset($msg['messageTimestamp']) ? (int)$msg['messageTimestamp'] : null;
    if (!$guard->isFresh($ts)) {
        error_log(EvoWebhookGuard::safeLogLine($event, $instance, 'stale_message'));
        $skipped++;
        continue;
    }

    // ── 7. Idempotency ───────────────────────────────────────────────────
    // Claim before doing anything with side effects. A duplicate delivery
    // loses the race here and is dropped, so the customer is never answered
    // twice for one message.
    if (!$guard->claim($messageId, $instance, $event)) {
        $skipped++;
        continue;
    }

    // ── A message WE sent ────────────────────────────────────────────────
    // Either this plugin's own reply echoing back, or — the case that matters —
    // a colleague answering from the handset. The comment here used to say
    // "record them, never reply to them" while the code skipped before
    // reaching any storing call, so a person's reply was invisible: it never
    // entered the conversation, the AI never saw it in history, and the
    // assistant would answer the next message as though nobody had spoken.
    //
    // Recorded now, never queued. The AI reads it as [name, from our team],
    // honours what was promised, and does not claim those words as its own.
    // Our own replies dedupe on wa_message_id, so the echo is not a copy.
    if ($fromMe) {
        // For a message we sent, the customer is the remote party. senderPn is
        // OUR number here, which is why it is not consulted.
        $custPhone = EvolutionApiService::phoneFromJid($remoteJid);
        $ownText   = evoExtractText($msg);
        // 5.18.104 (root docs/73 §H.2.7.3, R-07): a colleague who answers from the handset with a voice note, a photo or a
        // document without a caption leaves no stored message (the store below needs text). On Uganda, with the ledger on, a
        // content-free mark says a person wrote to this customer — no text, no file, no state — so a quote chase and the
        // voice-note acknowledgement stop. Our own sends are told apart when the mark is read (HumanTakeover), not here.
        if ($custPhone !== '' && $ownText === '' && (string)($config['wa_send_ledger'] ?? '') === 'on') {
            require_once __DIR__ . '/lib/WaSeenMarks.php';
            WaSeenMarks::note($pdo, $config, $dataDir, 'out', $custPhone, $channel, $instance, $messageId, $msg);
        }
        if ($custPhone !== '' && $ownText !== '') {
            try {
                $conv = $convSvc->ensureConversation($custPhone, $channel, null, 'import');

                // A person, or the WhatsApp Business app talking by itself?
                //
                // The app's greeting and away messages leave our number as
                // fromMe with an id nothing here claimed — per message, they
                // look exactly like a colleague typing. Across conversations
                // they do not: a person writes something different to each
                // customer, the app sends every new contact the same sentence.
                // A text our side has already sent word for word to several
                // other conversations this week is canned. It is stored so
                // the Inbox shows what the customer saw, labelled so the model
                // does not read it as a colleague's promise, and it never
                // stands the AI down. That greeting had reached 49 customers
                // in a week here, each one silencing the AI for the whole
                // cooldown at the moment the customer was asking.
                $canned = $convSvc->isCannedHandsetText((int)$conv['id'], $ownText);
                $stored = $convSvc->storeMessage((int)$conv['id'], [
                    'direction'     => 'out',
                    'role'          => 'agent',
                    'body'          => $ownText,
                    'agent_name'    => $canned ? ConversationService::AGENT_AUTO_REPLY : 'Team',
                    'wa_message_id' => $messageId,
                    'metadata'      => json_encode(['channel' => $channel, 'source' => 'handset', 'canned' => $canned]),
                ]);

                // Was this a person, or our own reply echoing back?
                //
                // The AI records what it sends under the id Evolution returns,
                // so its own echo dedupes to null here. A non-null insert is a
                // message that arrived without us having sent it — somebody
                // typed it on the handset — and that is what has to stand the
                // AI down. Before this, nothing on the Evolution path ever set
                // human_active, so the stand-down rule had never once fired.
                if ($stored !== null && !$canned) {
                    $convSvc->markHumanHandling((int)$conv['id']);
                } elseif ($canned) {
                    error_log(EvoWebhookGuard::safeLogLine($event, $instance, 'canned_auto_reply'));
                }
            } catch (\Throwable $e) {
                error_log('[evo_webhook] outbound store failed: ' . $e->getMessage());
            }
        }
        $skipped++;
        continue;
    }

    // Prefer senderPn when present — @lid JIDs carry no phone number.
    $phone = EvolutionApiService::phoneFromJid((string)($key['senderPn'] ?? ''));
    if ($phone === '') $phone = EvolutionApiService::phoneFromJid($remoteJid);
    if ($phone === '') {
        if ((string)($config['wa_send_ledger'] ?? '') === 'on') {   // 5.18.104 (root docs/73 §H.2.7.3, §H.2.17): the key first
            require_once __DIR__ . '/lib/WaSeenMarks.php';
            WaSeenMarks::noNumber($pdo, $config, $dataDir, $channel, $instance, $messageId);   // 5.18.104 (root docs/73 §H.2.7.3): counted only
        }
        $skipped++; continue;
    }

    $text = evoExtractText($msg);
    $pushName = trim((string)($msg['pushName'] ?? ''));

    // ── 7b. A location pin ────────────────────────────────────────────────
    //
    // evoExtractText knows eight message shapes and locationMessage was never
    // one of them, so a pin produced an empty string and was dropped by the
    // queue step below as "media-only". A customer answering "where should we
    // install?" with the single most useful thing they could send got silence,
    // and nothing anywhere recorded that it had happened.
    //
    // The description replaces the empty text, so the AI is queued and the
    // customer is answered. The coordinates travel separately, because the
    // model must never be the thing that decides what they are.
    $loc      = WaLocation::fromMessage((array)($msg['message'] ?? []));
    $locEvent = null;
    if ($loc !== null) {
        $country  = WaLocation::country($config);
        $inArea   = WaLocation::inBounds($loc['lat'], $loc['lng'], $country);
        $locEvent = $loc + ['in_bounds' => $inArea, 'country' => $country];
        $text = WaLocation::mergeText($text, $loc, $inArea, $country);
        error_log(sprintf('[evo_webhook] location pin received (%s, %s) %s',
            $channel, $country, $inArea ? 'in area' : 'OUT OF AREA — will ask to confirm'));
    } elseif (isset($msg['message']['locationMessage'])
           || isset($msg['message']['liveLocationMessage'])) {
        // A pin whose numbers are missing, unreadable or 0,0. Not silently
        // dropped: this is the case that used to be invisible.
        error_log('[evo_webhook] location pin UNUSABLE — coordinates missing or out of range ('
                  . $channel . ')');
    }

    // ── 8. Persist the inbound message ───────────────────────────────────
    // Storing before queueing means the conversation is complete in the admin
    // inbox even if AI processing later fails.
    $convId = null;
    try {
        $convId = $convSvc->importEvoMessage($msg, $channel);
    } catch (\Throwable $e) {
        error_log('[evo_webhook] conversation store failed: ' . $e->getMessage());
    }

    // 5.18.104 (root docs/73 §H.2.7.3, R-01): a disappearing or view-once message is not stored (importEvoMessage reads top-level
    // keys only, lib/ConversationService.php:1163-1199), so a reply or a STOP inside one is invisible. A content-free mark
    // records that this customer wrote; the chase treats it as a reply. Not unwrapped here (§H.2.7.4).
    if ($convId === null && $text === '' && (string)($config['wa_send_ledger'] ?? '') === 'on') {
        require_once __DIR__ . '/lib/WaSeenMarks.php';
        WaSeenMarks::note($pdo, $config, $dataDir, 'in', $phone, $channel, $instance, $messageId, $msg);
    }

    // ── 8a. A colleague's number (5.18.50, docs/44 J8, Uganda only) ───────
    // A message from an active DishNet staff account's number — the whole international number, never the last nine
    // digits, so a +211 number is never taken for a +256 one — is kept for the team: stored above as always, the
    // conversation filed as 'staff', and neither read as an opt-out nor queued for the AI. A colleague writing "stop
    // the install" is not unsubscribing. Every other install goes straight on to 8b.
    if ($_evoJ8 === null) {
        $_evoJ8 = false;
        try {
            require_once __DIR__ . '/lib/StaffJobsGate.php';
            if (StaffJobsGate::applies(is_array($config) ? $config : [], $dataDir)) {
                require_once __DIR__ . '/lib/StaffDirectory.php';
                require_once __DIR__ . '/lib/TenantProfile.php';
                $_evoJ8 = [
                    'rows'   => $store->load('retailers.json') ?? [],
                    'tenant' => TenantProfile::current(is_array($config) ? $config : [], $dataDir),
                ];
            }
        } catch (\Throwable $e) {
            $_evoJ8 = false;
            error_log('[evo_webhook] staff check unavailable: ' . $e->getMessage());
        }
    }
    if ($_evoJ8 !== false && StaffDirectory::activeStaffByPhone($_evoJ8['rows'], $phone, $_evoJ8['tenant']) !== null) {
        if ($convId) {
            try {
                $convSvc->categorise((int)$convId, 'staff');
            } catch (\Throwable $e) {
                error_log('[evo_webhook] staff category failed: ' . $e->getMessage());
            }
        }
        error_log('[evo_webhook] staff message kept for the team (' . $channel . ')');
        $skipped++;
        continue;
    }

    // ── 8a2. 5.18.90 (docs/65 §AD): one of DishNet's own numbers ─────────
    // A message from a DishNet line — a department's or a salesperson's number — or, on a salesperson's number, from a
    // salesperson line's owner or an internal alert number, is kept for the team like a colleague's: stored above, filed
    // 'staff', never read as an opt-out, never queued for the assistant, so no lead, no reply and no hand-over comes of
    // it. Two DishNet assistants can therefore never answer each other, whatever the human pause says. Only with the
    // channel registry on; registry off, nothing here runs. The log names the channel and the kind, never a number.
    if ($evo->registryOn()) {
        $_evoWhy = $evo->automationPolicy()->senderClass($channel, $phone);
        if ($_evoWhy !== '') {
            if ($convId) {
                try {
                    $convSvc->categorise((int)$convId, 'staff');
                } catch (\Throwable $e) {
                    error_log('[evo_webhook] staff category failed: ' . $e->getMessage());
                }
            }
            error_log('[evo_webhook] a DishNet number (' . $_evoWhy . ') — kept for the team, nothing queued (' . $channel . ')');
            $skipped++;
            continue;
        }
    }

    // ── 8b. "STOP" ───────────────────────────────────────────────────────
    //
    // Recorded here, before the AI is queued, because the point of an opt-out
    // is that it takes effect at once — not after the next reply has already
    // gone out. The message is still stored and still answered: someone who
    // writes STOP deserves an acknowledgement, and a 'proactive' opt-out does
    // not stop replies. It stops us starting anything.
    if ($text !== '') {
        $stop = ContactOptOut::detect($text);
        if ($stop['stop']) {
            try {
                $oo  = ContactOptOut::fromStore($store);
                $res = $oo->add($phone, [
                    'channel'       => '*',
                    'scope'         => ContactOptOut::SCOPE_PROACTIVE,
                    'reason'        => 'customer_request',
                    'source'        => 'keyword',
                    'evidence'      => $text,
                    'crm_client_id' => (int)(($convId ? ($convSvc->getConversation((int)$convId) ?? []) : [])['crm_client_id'] ?? 0),
                ]);
                if (!empty($res['created'])) {
                    // 5.18.105 (root docs/74 §H.1.1, LN-01): the opt-out is logged by its conversation, never by the customer's number.
                    error_log('[evo_webhook] opt-out recorded for conversation ' . ($convId ? '#' . (int)$convId : '(not stored)')
                              . ' (matched "' . $stop['matched'] . '")');
                }
            } catch (\Throwable $e) {
                error_log('[evo_webhook] opt-out store failed: ' . $e->getMessage());
            }
        }
    }

    // ── 8b1. 5.18.107 (root docs/76 §X.4): a number the assistant does not answer. On Uganda, when the list holds this
    // number, one wa.no_ai_alert event tells its salesperson (AiReplyWorker; key no_ai:<row id>, with a cooldown). Every
    // Uganda inbound from a non-staff number passes here — photos, documents, voice notes, a message to a number whose
    // assistant is off — and nothing below changes: the workers hold the number themselves. A read error raises nothing
    // and writes one line without the number; the workers' own checks cover the replies (§X.5).
    if ($_evoNoAi === null) {
        $_evoNoAi = false;
        try {
            require_once __DIR__ . '/lib/StaffJobsGate.php';
            if (StaffJobsGate::applies(is_array($config) ? $config : [], $dataDir)) {
                require_once __DIR__ . '/lib/NoAiList.php';
                $_evoNoAi = new NoAiList($pdo, is_array($config) ? $config : [], $dataDir);
            }
        } catch (\Throwable $e) {
            $_evoNoAi = false;
        }
    }
    if ($_evoNoAi !== false) {
        try {
            $_evoNoAiId = $_evoNoAi->listedId($phone);
            if ($_evoNoAiId !== null) {
                $bus->emit('wa.no_ai_alert', 'conversation', (int)($convId ?? 0), [
                    'channel' => $channel, 'customer_phone' => $phone, 'conversation_id' => (int)($convId ?? 0),
                    'no_ai_id' => $_evoNoAiId,
                ], 3, 'evo_webhook');
                $noAiQueued++;
            }
        } catch (\Throwable $e) {
            error_log('[evo_webhook] the assistant-off list could not be read — no alert raised (' . $channel . ')');
        }
    }

    // ── 8b2. 5.18.86 (docs/65 §D): the assistant is switched off on this number. The message is stored above and its
    // STOP read; nothing is queued for the assistant. Never true with the registry off.
    if (!$aiOnChannel) {
        error_log('[evo_webhook] ' . ($evo->aiRefusal($channel) === 'internal_numbers_incomplete'
                ? 'the department numbers are not all verified, so this number does not answer yet'
                : 'the assistant is off on this number') . ' — kept for the team, nothing queued (' . $channel . ')');
        $skipped++;
        continue;
    }

    // ── 8c. 5.18.104 (root docs/73 §H.3.4): a voice note on Uganda — P4 records it for the media worker, P5 queues the
    // instant acknowledgement. Inserts and emits only: no Evolution or OpenAI call from the webhook. A failure here is
    // logged by class and the message goes on to step 9 exactly as in 5.18.103.
    if ($_evoVoiceUg === null) {
        try {
            require_once __DIR__ . '/lib/StaffJobsGate.php';
            $_evoVoiceUg = StaffJobsGate::applies(is_array($config) ? $config : [], $dataDir);
            if ($_evoVoiceUg) {
                require_once __DIR__ . '/lib/MediaPolicy.php';
                require_once __DIR__ . '/lib/InboundMedia.php';
                if (is_file(__DIR__ . '/lib/VoiceAck.php')) require_once __DIR__ . '/lib/VoiceAck.php';   // P5's own file (root docs/73 §H.3.15)
            }
        } catch (\Throwable $e) { $_evoVoiceUg = false; }
    }
    if ($_evoVoiceUg) {
        try {
            $vMedia = InboundMedia::fromEvoMessage($msg);
            if ($vMedia !== null && $vMedia['kind'] === 'audio') {
                $vCfg = is_array($config) ? $config : [];
                $vP4  = MediaPolicy::enabled($vCfg, $dataDir);
                $vP5  = class_exists('VoiceAck', false) && VoiceAck::enabled($vCfg, $dataDir) && MediaPolicy::voiceMode($vCfg, $dataDir, $channel) !== 'reply';
                if ($vP4 || $vP5) {
                    $vConv = $convId ?: InboundMedia::conversationFor($pdo, $messageId, $phone, $channel);
                    if (!$vConv) {
                        error_log('[evo_webhook] voice note not stored on this channel (wrapped: '
                            . (InboundMedia::wasWrapped($msg) ? 'yes' : 'no') . ') — not recorded, not acknowledged (' . $channel . ')');
                    } else {
                        if ($vP4) {
                            $vId = InboundMedia::record($pdo, (int)$vConv, $vMedia, $instance, $channel, $messageId);
                            if ($vId) { $bus->emit('ai.media', 'media', $vId, ['media_id' => $vId], 3, 'evo_webhook'); $mediaQueued++; }
                        }
                        if ($vP5) {
                            $bus->emit('ai.voice_ack', 'conversation', (int)$vConv, [
                                'channel' => $channel, 'whatsapp_instance' => $instance, 'customer_phone' => $phone,
                                'wa_message_id' => $messageId, 'received_at' => gmdate('c'), 'ptt' => !empty($vMedia['ptt']),
                            ], 3, 'evo_webhook');
                            $ackQueued++;
                        }
                    }
                }
            }
        } catch (\Throwable $e) {
            error_log('[evo_webhook] voice note step failed: ' . get_class($e) . ' (' . $channel . ')');
        }
    }

    // ── 9. Queue for the AI ──────────────────────────────────────────────
    // Media-only messages are stored and surfaced to staff but not sent to the
    // AI, which cannot act on them yet. A location pin is no longer one of
    // these — it carries its description above — but a photo still is, and a
    // customer who sends one and hears nothing is the same failure in a
    // smaller coat. So it is logged rather than counted silently.
    if ($text === '') {
        error_log(sprintf('[evo_webhook] no text to answer — %s message stored, AI not queued (%s)',
            (string)(array_keys((array)($msg['message'] ?? []))[0] ?? 'unknown'), $channel));
        $skipped++;
        continue;
    }

    try {
        $bus->emit(
            'ai.reply',
            'conversation',
            (int)($convId ?? 0),
            [
                'channel'           => $channel,
                'whatsapp_instance' => $instance,
                'customer_phone'    => $phone,
                'message'           => $text,
                'push_name'         => $pushName,
                'wa_message_id'     => $messageId,
                'remote_jid'        => $remoteJid,
                'received_at'       => gmdate('c'),
                // Carried as data, never as prose the model could rewrite.
                'location'          => $locEvent,
            ],
            3,                 // above normal: a waiting customer
            'evo_webhook'
        );
        $queued++;
    } catch (\Throwable $e) {
        error_log('[evo_webhook] queue failed: ' . $e->getMessage());
    }
}

// Kick a worker now so the customer is not waiting for the next scheduled
// run. Best-effort: if exec() is unavailable in this container, main.php
// picks the work up within a minute instead. Nothing is lost either way.
// 5.18.104 (root docs/73 §H.3.4 (e)): an acknowledgement rides the reply worker; with both new counters 0 this is 5.18.103's path.
// 5.18.107 (root docs/76 §X.4): an assistant-off alert rides the reply worker too; with none queued this is 5.18.106's path.
if ($queued + $ackQueued + $noAiQueued > 0) {
    $worker = __DIR__ . '/run_worker.php';
    $execOk = function_exists('exec')
        && !in_array('exec', array_map('trim', explode(',', (string)ini_get('disable_functions'))), true);

    if (is_file($worker) && $execOk) {
        // PHP_BINARY is NOT the CLI binary here. Under php-fpm it is the FPM
        // master -- running "php-fpm run_worker.php" does nothing, and
        // run_worker.php refuses to start unless the SAPI is cli, so it would
        // exit even if it did. The spawn silently never happened and every
        // reply waited for the five-minute scheduler instead of the seven
        // seconds the work actually takes.
        $php = '';
        $candidates = [];
        if (defined('PHP_BINDIR') && PHP_BINDIR !== '') $candidates[] = PHP_BINDIR . '/php';
        $candidates[] = '/usr/local/bin/php';
        $candidates[] = '/usr/bin/php';
        // Only if it really is a CLI binary rather than the FPM one.
        if (defined('PHP_BINARY') && PHP_BINARY !== '' && basename(PHP_BINARY) === 'php') {
            $candidates[] = PHP_BINARY;
        }
        foreach ($candidates as $c) {
            if (@is_executable($c)) { $php = $c; break; }
        }

        if ($php !== '') {
            @exec(escapeshellarg($php) . ' ' . escapeshellarg($worker) . ' > /dev/null 2>&1 &');
        } else {
            // Worth saying out loud: without this the customer waits for cron.
            error_log('[evo_webhook] no PHP CLI binary found — replies will wait for the '
                    . 'scheduled run instead of being immediate. Looked in: '
                    . implode(', ', $candidates));
        }
    }
}

// 5.18.104 (root docs/73 §H.3.4 (e)): the media worker, in its own process, when a voice note was recorded — the same
// PHP CLI discovery as above. Never with $mediaQueued 0 (South Sudan, or dark).
if ($mediaQueued > 0) {
    $_evoMw = __DIR__ . '/run_media_worker.php';
    $_evoMwExec = function_exists('exec')
        && !in_array('exec', array_map('trim', explode(',', (string)ini_get('disable_functions'))), true);
    if (is_file($_evoMw) && $_evoMwExec) {
        $_evoMwPhp = '';
        $_evoMwCand = [];
        if (defined('PHP_BINDIR') && PHP_BINDIR !== '') $_evoMwCand[] = PHP_BINDIR . '/php';
        $_evoMwCand[] = '/usr/local/bin/php';
        $_evoMwCand[] = '/usr/bin/php';
        if (defined('PHP_BINARY') && PHP_BINARY !== '' && basename(PHP_BINARY) === 'php') $_evoMwCand[] = PHP_BINARY;
        foreach ($_evoMwCand as $c) {
            if (@is_executable($c)) { $_evoMwPhp = $c; break; }
        }
        if ($_evoMwPhp !== '') {
            @exec(escapeshellarg($_evoMwPhp) . ' ' . escapeshellarg($_evoMw) . ' --spawned > /dev/null 2>&1 &');
        } else {
            error_log('[evo_webhook] no PHP CLI binary found — voice notes will wait for the scheduled run');
        }
    }
}

// Opportunistic housekeeping, roughly 1 request in 200.
if (random_int(1, 200) === 1) $guard->prune();

// 5.18.104 (root docs/73 §H.3.4 (d)): on Uganda, the keys of the parts that are on; otherwise 5.18.103's line and answer exactly.
$_evoOut = ['channel' => $channel, 'queued' => $queued, 'skipped' => $skipped];
$_evoLine = "queued={$queued} skipped={$skipped}";
if ($_evoVoiceUg === null) {   // no message reached step 8c in this request: the same gate, so the keys do not depend on it
    try {
        require_once __DIR__ . '/lib/StaffJobsGate.php';
        $_evoVoiceUg = StaffJobsGate::applies(is_array($config) ? $config : [], $dataDir);
        if ($_evoVoiceUg) {
            require_once __DIR__ . '/lib/MediaPolicy.php';
            if (is_file(__DIR__ . '/lib/VoiceAck.php')) require_once __DIR__ . '/lib/VoiceAck.php';
        }
    } catch (\Throwable $e) { $_evoVoiceUg = false; }
}
if ($_evoVoiceUg) {
    try {
        $_evoCfg = is_array($config) ? $config : [];
        if (MediaPolicy::enabled($_evoCfg, $dataDir)) { $_evoOut['media_queued'] = $mediaQueued; $_evoLine .= " media={$mediaQueued}"; }
        if (class_exists('VoiceAck', false) && VoiceAck::enabled($_evoCfg, $dataDir)) { $_evoOut['ack_queued'] = $ackQueued; $_evoLine .= " ack={$ackQueued}"; }
    } catch (\Throwable $e) { /* the 5.18.103 answer */ }
}
error_log(EvoWebhookGuard::safeLogLine($event, $instance, $_evoLine));
evoRespond(200, 'accepted', $_evoOut);


/**
 * Pull readable text out of Evolution's message envelope.
 * Covers the shapes v2.3.7 emits for plain text, extended text and captions.
 */
function evoExtractText(array $msg): string
{
    $m = $msg['message'] ?? [];
    if (!is_array($m)) return '';

    $candidates = [
        $m['conversation'] ?? null,
        $m['extendedTextMessage']['text'] ?? null,
        $m['imageMessage']['caption'] ?? null,
        $m['videoMessage']['caption'] ?? null,
        $m['documentMessage']['caption'] ?? null,
        $m['buttonsResponseMessage']['selectedDisplayText'] ?? null,
        $m['listResponseMessage']['title'] ?? null,
        $m['templateButtonReplyMessage']['selectedDisplayText'] ?? null,
    ];
    foreach ($candidates as $c) {
        if (is_string($c) && trim($c) !== '') return trim($c);
    }
    return '';
}
