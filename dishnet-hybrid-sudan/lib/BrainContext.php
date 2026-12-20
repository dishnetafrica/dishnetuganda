<?php
declare(strict_types=1);

require_once __DIR__ . '/ConversationService.php';

/**
 * BrainContext — the only things DishNetAiBrain is allowed to be told.
 *
 * The brain used to receive whatever its caller happened to assemble, and
 * dataBlock() rendered a good deal of it into every prompt: the customer's
 * balance, their latest invoice, their last payment, their plan and expiry,
 * a Splynx line record — proactively, on every turn, whether or not the
 * question needed any of it. Alongside that, never rendered but present in
 * the object and therefore one json_encode from leaving the process: the
 * complete uCRM client record, internal ids, the Splynx id and service
 * address, the customer's phone number, our own WhatsApp instance.
 *
 * This is the allowlist that replaces it. Thirteen keys, and every one earns
 * its place by deciding what the model DOES rather than by being available.
 * (Twelve until Batch 0 of docs/55 added 'location', below.)
 *
 * ── CONSTRUCTED, NEVER FILTERED ─────────────────────────────────────────
 *
 * build() assembles a NEW array from a fixed shape. It does not copy the
 * input and remove what it dislikes, because that is the version that leaks
 * the day somebody adds a field upstream: a filter has to remember every bad
 * field forever, while a constructor only has to know the good ones. A key
 * not written below does not travel, and a key added to a caller next year
 * does not travel either until a person adds it here and a reviewer sees it.
 *
 * There is deliberately no 'extra', no 'metadata', no 'raw', no 'account'
 * and no 'internal' bucket. A generic passthrough is the same hole with a
 * friendlier name.
 *
 * ── UGANDA IS STARLINK-ONLY ─────────────────────────────────────────────
 *
 * There is no line_status, no Splynx identifier, no Splynx service record
 * and no service address, because this deployment sells Starlink and Splynx
 * is the South Sudan fibre stack. Carrying a fibre concept into a Starlink
 * brain so that one triage case keeps working is how an architecture becomes
 * everybody's infrastructure at once.
 *
 * This decision is UGANDA-SPECIFIC and must not be generalised. If a South
 * Sudan deployment needs fibre status, it gets a country- and service-scoped
 * capability with its own authoritative backend — not a shared field here.
 *
 * ── WHAT IS NOT HERE, AND WHERE IT WENT ─────────────────────────────────
 *
 * balance, invoice, last payment, plan, service status and expiry are the
 * customer's own and are answered on demand by the controlled tool layer,
 * never injected because they exist. That layer is B3.3; until it lands, the
 * two callers that need them stay on the legacy shape. See LEGACY below.
 */
final class BrainContext
{
    /** 5.18.109 (root docs/81 §Z.2.2, Part U): the six values customer.standing may carry; anything else is dropped. */
    public const STANDINGS = ['existing', 'former', 'lead', 'registered', 'other', 'unknown'];

    /**
     * The contract. Seventeen top-level keys, and the only seventeen. (Fourteen until 5.18.104 (root docs/73 §H.3.12) added
     * 'voice'; fifteen until 5.18.107 (root docs/76 §E.2.1) added 'quotation', and sixteen until it (§D.4) added 'turn'.)
     *
     * Each entry names the leaves that survive under it; '*' is a scalar
     * that travels as itself.
     */
    public const CONTRACT = [
        'identity_state' => ['*'],
        // 5.18.109 (root docs/81 §Z.2.2, Part U): 'standing', one of STANDINGS, only when the caller computed it
        'customer'       => ['name', 'is_lead', 'has_service', 'standing'],
        'channel'        => ['*'],
        'transport'      => ['*'],
        'medium'         => ['*'],
        'products'       => ['products.name', 'products.price', 'products.period_months',
                             'products.download_speed', 'products.upload_speed',
                             'products.data_limit', 'hardware.name', 'hardware.price',
                             'accessories.name', 'accessories.price', 'stock',
                             // 5.18.108 (root docs/77 §QF.4.5): the catalogue's fees (FeeProducts::split, Uganda and
                             // quote_fees_enabled): name, price (null while unconfirmed) and period (once | month). The
                             // split's status, count, id and why never travel.
                             'fees.name', 'fees.price', 'fees.period'],
        'message'        => ['*'],
        'history'        => ['role', 'text'],
        'thread'         => ['*'],
        'attachments'    => ['*'],
        'signature'      => ['*'],
        'constraints'    => ['*'],
        // Batch 0 (docs/55 defect c): the pin THIS turn carried, as evo_webhook recorded it. The customer's own
        // message content, not account data; it decides what the model does — acknowledge the pin, never guess
        // the place (DishNetAiBrain's LOCATION PIN block). Before this the sales number, where customers send
        // their location, never showed the assistant the pin at all.
        'location'       => ['lat', 'lng', 'name', 'in_bounds'],
        // 5.18.89 (docs/65 §AA, decision D3): the first name of the salesperson whose own WhatsApp number this turn
        // arrived on. Presence is the fact the prompt acts on (DishNetAiBrain's identity line: "<first name>'s
        // assistant at DishNet", never the person). Only the first name — letters, apostrophe, hyphen, at most 30
        // characters — never their number, id or full name; absent on every department number.
        'line_owner'     => ['*'],
        // 5.18.104 (root docs/73 §H.3.12; dev :85-88): this turn's message is the transcript of a voice note the
        // customer sent, at R4. Presence is the fact the prompt acts on (DishNetAiBrain's VOICE MESSAGE block: an
        // automatic transcript, every name and figure unconfirmed, ask rather than guess); the one leaf is the
        // announced duration.
        'voice'          => ['seconds'],
        // 5.18.107 (root docs/76 §E.2.1): Part K — the live quotation a customer already holds: its number and the day it is
        // valid until (Y-m-d). Presence is the fact the prompt acts on (DishNetAiBrain's QUOTATION ALREADY SENT block). Never
        // its owner: the owner's first name stays in code (§E.1). Set only by the WhatsApp worker, on Uganda, with
        // quoted_no_prices_enabled on.
        'quotation'      => ['ref', 'valid_until'],
        // 5.18.107 (root docs/76 §D.4): Part Q — per-turn facts the prompt acts on. One boolean, quotation_offer: the
        // worker (or the website chat) found that this turn may offer <<QUOTATION>> (ConnectionQuote). Travels only when
        // true, so every other turn's contract is what it was. 5.18.108's Part N adds lead_ask (docs/77 §G.2).
        'turn'           => ['quotation_offer'],
    ];

    /**
     * Named so a reviewer sees a decision rather than an omission.
     */
    public const NEVER_PRESENT = [
        'account'        => 'balance, invoice and payment are answered by a tool, not injected',
        'invoice'        => 'likewise',
        'last_payment'   => 'likewise',
        'services'       => 'plan, status and expiry are answered by a tool',
        'line_status'    => 'Splynx is the South Sudan fibre stack; Uganda is Starlink-only',
        'splynx_id'      => 'internal Splynx identifier',
        'service_address'=> 'where the customer lives — operational data with no use in a reply',
        'customer_phone' => 'they identified themselves to US; the model does not need the number',
        'whatsapp_instance' => 'our own infrastructure identifier',
        'conversation_id'=> 'our own database key',
        'push_name'      => 'never read by the prompt',
        'webchat_lead'   => 'a name and topic typed by a website visitor: untrusted content that '
                          . 'read like identity, matched on trailing digits with no country check, '
                          . 'and bought a greeting. Removed rather than renamed.',
        '_raw'           => 'the complete upstream record behind a normalised field',
        'client_id'      => 'the model never selects a customer, so it never needs an id',
        'metadata'       => 'a generic passthrough is the same hole with a friendlier name',
        'extra'          => 'likewise',
        'internal'       => 'likewise',
    ];

    /** The four states, mirroring ConversationService so there is one vocabulary. */
    public const STATES = [
        ConversationService::STATE_IDENTIFIED,
        ConversationService::STATE_ANONYMOUS,
        ConversationService::STATE_UNKNOWN,
        ConversationService::STATE_AMBIGUOUS,
    ];

    /**
     * Build the context from named parts.
     *
     * @param string $identityState one of STATES — the backend's answer, never the model's
     * @param array  $in            candidate values; anything not named below is ignored
     */
    public static function build(string $identityState, array $in): array
    {
        $state = in_array($identityState, self::STATES, true)
            ? $identityState
            : ConversationService::STATE_UNKNOWN;

        $out = [
            'identity_state' => $state,
            'channel'        => self::str($in['channel'] ?? '') ?: 'support',
            'transport'      => self::str($in['transport'] ?? '') ?: 'whatsapp',
            'message'        => self::str($in['message'] ?? ''),
        ];
        // Conditional, like thread and signature below: '' and absent mean the
        // same thing to every reader, and an always-present empty string
        // disagreed with the egress projection, which drops empty scalars.
        $medium = self::str($in['medium'] ?? '');
        if ($medium !== '') $out['medium'] = $medium;

        // Who they are — the greeting and the posture, and ONLY when the
        // backend actually identified them. An anonymous visitor has no name
        // here even if they typed one somewhere: a name a stranger supplies
        // is content, not identity.
        if ($state === ConversationService::STATE_IDENTIFIED
            && is_array($in['customer'] ?? null) && $in['customer']) {
            $out['customer'] = [
                'name'    => self::str($in['customer']['name'] ?? ''),
                'is_lead' => !empty($in['customer']['is_lead']),
            ];
            // Whether they have a live service — only when the caller looked.
            // Absent means "not looked up", which the prompt must never read
            // as "no service": a customer created in billing five minutes ago,
            // mid-conversation, is a sign-up in progress, not a subscriber.
            if (array_key_exists('has_service', $in['customer'])) {
                $out['customer']['has_service'] = (bool)$in['customer']['has_service'];
            }
            // 5.18.109 (root docs/81 §Z.2.2, Part U): the customer's standing, only when the caller computed one of the six
            $standing = $in['customer']['standing'] ?? null;
            if (is_string($standing) && in_array($standing, self::STANDINGS, true)) $out['customer']['standing'] = $standing;
        }

        // Batch 0 (docs/55 defect c): the pin this turn carried. Only numeric coordinates travel, with the
        // webhook's own in-area verdict and the label the customer attached, if any.
        $loc = $in['location'] ?? null;
        if (is_array($loc) && isset($loc['lat'], $loc['lng']) && is_numeric($loc['lat']) && is_numeric($loc['lng'])) {
            $out['location'] = ['lat' => (float)$loc['lat'], 'lng' => (float)$loc['lng'], 'in_bounds' => !empty($loc['in_bounds'])];
            $name = self::str($loc['name'] ?? '');
            if ($name !== '') $out['location']['name'] = $name;
        }

        // 5.18.104 (root docs/73 §H.3.12; dev :192-197): the voice note this turn's message was transcribed from. Only
        // when the caller says so (an array), and only its duration travels — 0 when unknown.
        $voice = $in['voice'] ?? null;
        if (is_array($voice)) {
            $out['voice'] = ['seconds' => max(0, (int)(self::int($voice['seconds'] ?? 0) ?? 0))];
        }

        // The public catalogue. Not customer data — identical for every
        // visitor, and the one thing a sales question cannot be answered
        // without. Present in EVERY identity state, deliberately.
        $p = $in['products'] ?? null;
        if (is_array($p)) {
            $plans = [];
            foreach (self::rows($p['products'] ?? null) as $row) {
                $plans[] = [
                    'name'           => self::str($row['name'] ?? ''),
                    'price'          => self::num($row['price'] ?? null),
                    'period_months'  => self::int($row['period_months'] ?? null),
                    'download_speed' => self::str($row['download_speed'] ?? ''),
                    'upload_speed'   => self::str($row['upload_speed'] ?? ''),
                    'data_limit'     => self::str($row['data_limit'] ?? ''),
                ];
            }
            $hw = [];
            foreach (self::rows($p['hardware'] ?? null) as $row) {
                $hw[] = ['name' => self::str($row['name'] ?? ''),
                         'price' => self::num($row['price'] ?? null)];
            }
            // The optional extras (5.18.11), name and price only, like hardware. Absent until
            // 5.18.44: the sales number — where most customers write — never showed the assistant
            // the accessories the support number did (docs/40, B-4). Only when the caller passes
            // them, and the callers pass them only through catalogue(), where the module is on.
            $acc = [];
            foreach (self::rows($p['accessories'] ?? null) as $row) {
                $acc[] = ['name' => self::str($row['name'] ?? ''),
                          'price' => self::num($row['price'] ?? null)];
            }
            $stock = self::str($p['stock'] ?? '');
            // 5.18.108 (root docs/77 §QF.4.5): the fees, where the caller's data carries them (FeeProducts::split) — name,
            // price (null when unconfirmed: only an ok entry carries one) and period, nothing else
            $fees = [];
            foreach (self::rows($p['fees'] ?? null) as $row) {
                $per = self::str($row['period'] ?? '');
                $fees[] = ['name' => self::str($row['name'] ?? ''),
                           'price' => self::num($row['price'] ?? null),
                           'period' => in_array($per, ['once', 'month'], true) ? $per : ''];
            }
            if ($plans || $hw || $acc || $stock !== '' || $fees) {
                $out['products'] = ['products' => $plans, 'hardware' => $hw, 'stock' => $stock];
                if ($acc) $out['products']['accessories'] = $acc;
                if ($fees) $out['products']['fees'] = $fees;
            }
        }

        // The conversation so far. Supplied by the caller from the B3.1
        // identity-bound read and nothing else — this does not fetch, because
        // a context builder that could reach the message table would be a
        // second way to get history without an identity.
        $hist = [];
        foreach (self::rows($in['history'] ?? null) as $h) {
            $text = self::str($h['text'] ?? '');
            if ($text === '') continue;
            $hist[] = ['role' => self::str($h['role'] ?? '') === 'dishnet' ? 'dishnet' : 'customer',
                       'text' => $text];
        }
        if ($hist) $out['history'] = $hist;

        // Email only: what they quoted, what they attached, how we sign off,
        // and what a person has already decided this reply may not do.
        $thread = self::str($in['thread'] ?? '');
        if ($thread !== '') $out['thread'] = $thread;
        foreach (['attachments', 'constraints'] as $k) {
            $list = [];
            foreach (self::rows($in[$k] ?? null) as $v) {
                $s = self::str($v);
                if ($s !== '') $list[] = $s;
            }
            if ($list) $out[$k] = $list;
        }
        $sig = self::str($in['signature'] ?? '');
        if ($sig !== '') $out['signature'] = $sig;
        // 5.18.89 (D3): checked again here, whatever the caller did — a first name is one word of letters, or nothing.
        $owner = self::str($in['line_owner'] ?? '');
        if ($owner !== '' && preg_match("/^[\\p{L}][\\p{L}'\\-]{0,29}$/u", $owner)) $out['line_owner'] = $owner;
        // 5.18.107 (root docs/76 §E.2.1): Part K's live quotation — its number and the day it is valid until, nothing else,
        // checked again here whatever the caller did (quotationOf()). Absent on every other turn.
        $q = self::quotationOf($in['quotation'] ?? null);
        if ($q !== null) $out['quotation'] = $q;
        // 5.18.107 (root docs/76 §D.4): Part Q's offer flag, only as a true boolean — anything else is no offer.
        if (is_array($in['turn'] ?? null) && ($in['turn']['quotation_offer'] ?? null) === true) {
            $out['turn'] = ['quotation_offer' => true];
        }

        return $out;
    }

    /**
     * 5.18.107 (root docs/76 §E.2.1): the live quotation as a prompt may carry it — ['ref' => its number, 'valid_until' =>
     * Y-m-d] — or null. The ONE check: build() applies it whatever the caller did, DishNetAiBrain::quotation() applies it to
     * the legacy context of the support and accounts numbers, and AiReplyWorker applies it to QuoteInPlay's answer, so a
     * quotation the prompt cannot show is not live to any other part of the turn either. A number of at most 40 letters,
     * digits, spaces and . / # _ -, starting with a letter or a digit; a real Y-m-d date. Never an owner.
     *
     * @param mixed $q
     * @return array{ref:string,valid_until:string}|null
     */
    public static function quotationOf($q): ?array
    {
        if (!is_array($q)) return null;
        $ref   = is_scalar($q['ref'] ?? null) ? trim((string)$q['ref']) : '';
        $until = is_scalar($q['valid_until'] ?? null) ? trim((string)$q['valid_until']) : '';
        if (preg_match('/^[A-Za-z0-9][A-Za-z0-9 .\/#_-]{0,39}$/', $ref) !== 1) return null;
        $d = \DateTime::createFromFormat('!Y-m-d', $until);
        if ($d === false || $d->format('Y-m-d') !== $until) return null;
        return ['ref' => $ref, 'valid_until' => $until];
    }

    /**
     * The price list a selling channel hands to build() (5.18.44, docs/40 B-4).
     *
     * The stock statement is added, and the accessories travel only where the hardware advice
     * module is on (Uganda). build() keeps accessories whenever a caller passes them; until
     * 5.18.44 the contract dropped them everywhere, so neither the sales number nor the website
     * chat ever showed the assistant the extras the support number did. Both callers that hand
     * build() a catalogue — the WhatsApp worker (AiReplyWorker::salesCatalogue) and the website
     * chat — come through here, so an install that has not switched the module on keeps exactly
     * the prompt it had.
     */
    public static function catalogue(array $products, array $config): array
    {
        $products['stock'] = (string)($config['stock_statement'] ?? '');
        if (!filter_var($config['ai_hardware_expert'] ?? false, FILTER_VALIDATE_BOOLEAN)) {
            unset($products['accessories']);
        }
        return $products;
    }

    /**
     * Is this array the contract, rather than a legacy context?
     *
     * identity_state is the discriminator because no legacy caller has ever
     * set it and none ever will: they are frozen. This is a MIGRATION marker
     * with a known end date, not a general "if the field is missing, fall
     * back" mechanism — that pattern is how an old shape quietly becomes a
     * supported API. When B3.5 migrates the last caller, the check and the
     * legacy branch go together.
     */
    public static function isContract(array $ctx): bool
    {
        return isset($ctx['identity_state'])
            && in_array((string)$ctx['identity_state'], self::STATES, true);
    }

    /**
     * ── LEGACY, AND WHY IT IS STILL HERE ────────────────────────────────
     *
     * Two callers still pass the old shape: WhatsApp support and WhatsApp
     * accounts. Their prompts carry the customer's plan, status, expiry,
     * balance, invoice and last payment, and the tool layer that will answer
     * those on demand does not exist yet (B3.3). Enforcing the contract on
     * them today would not make them safer — it would make them answer "I
     * will check that for you" to a customer asking what they owe, which is
     * a functionality regression bought with no security gain, in the middle
     * of a security migration.
     *
     * So this is migration debt, carried deliberately and on a schedule:
     *
     *     B3.3  controlled customer tools
     *     B3.4  shadow comparison, accounts especially — it is the money path
     *     B3.5  support migrates, then accounts, last
     *
     * It is NOT a second supported architecture. No new caller may adopt it.
     * The four already on the contract — WhatsApp sales, web chat, email,
     * and the synthetic callers — must not regress to it.
     */
    public const LEGACY_CALLERS = ['wa_support', 'wa_accounts'];

    private static function rows($v): array
    {
        if (!is_array($v)) return [];
        $out = [];
        foreach ($v as $row) if (is_array($row) || is_scalar($row)) $out[] = $row;
        return $out;
    }

    private static function str($v): string
    {
        if (is_string($v)) return $v;
        if (is_int($v) || is_float($v)) return (string)$v;
        return '';
    }

    private static function num($v): ?float
    {
        return (is_int($v) || is_float($v) || (is_string($v) && is_numeric($v))) ? (float)$v : null;
    }

    private static function int($v): ?int
    {
        return (is_int($v) || (is_string($v) && ctype_digit($v))) ? (int)$v : null;
    }
}
