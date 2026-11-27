<?php
declare(strict_types=1);

require_once __DIR__ . '/QuoteInPlay.php';
require_once __DIR__ . '/QuotedFloor.php';

/**
 * QuotedAlert — Part K's alert to a quotation's owner (5.18.107, root docs/76 §E.2.5). AiReplyWorker calls it only on
 * Uganda, with quoted_no_prices_enabled on, for a customer holding a live quotation; nothing here reads the install or
 * the switch. Who is told, and what {salesperson} reads, is ONE resolver: QuoteInPlay::recipient(), so whatever sends the
 * alert to the central number also takes the name out of quoted_reply_text (QuoteInPlay::replyText(), §E.4).
 *
 *   triggers()        why the owner is told, read on the reply that was SENT.
 *   handoverDigits()  where AlertService::handover() routes this turn's hand-over alert, by its own routing
 *                     (lib/AlertService.php:96-118), worked out before either alert is sent so one person never gets both.
 *   text()            what a person reads: the customer's number, as the hand-over alert names it, and no amount.
 *   send()            AlertService::notifyTo(owner, 'quoted:<ref>', …) or notify() to the central number, with
 *                     quoted_alert_cooldown_hours (QuoteInPlay::cooldownMinutes()). Never Handover::escalate: that would
 *                     set needs_human, mark the quotation taken and stop its follow-ups for good.
 *
 * No phone number reaches a log line from here. PHP 7.4.
 */
final class QuotedAlert
{
    private function __construct() {}

    /**
     * Why the owner is told, on the reply that was SENT (§E.2.5): floor (the floor fired), quote (<<QUOTE>>), number (the
     * reply names the quotation number), sales_team (the reply says the sales team will help). [] for none.
     *
     * @return string[]
     */
    public static function triggers(string $sent, array $q, bool $floor, bool $quoteRequested): array
    {
        $why = [];
        if ($floor) $why[] = 'floor';
        if ($quoteRequested) $why[] = 'quote';
        $ref = is_scalar($q['ref'] ?? null) ? trim((string)$q['ref']) : '';
        if ($ref !== '' && preg_match(QuotedFloor::refPattern($ref), $sent) === 1) $why[] = 'number';
        if (self::namesSalesTeam($sent, is_scalar($q['owner_first_name'] ?? null) ? (string)$q['owner_first_name'] : '')) $why[] = 'sales_team';
        return $why;
    }

    /**
     * The fourth trigger: "sales team" or "salesperson", ignoring case, or the owner's first name as a whole word whose
     * first letter is a capital, the rest compared ignoring case — not where the identity line's persona phrase follows it.
     * No other wording counts: the fixed human_ask hand-over, the holding line and SAFE_FALLBACK never match.
     */
    public static function namesSalesTeam(string $text, string $first): bool
    {
        // The matcher's own copy: U+2019 and U+02BC read as an ASCII apostrophe. The text sent is never changed.
        $t = str_replace(["\u{2019}", "\u{02BC}"], "'", $text);
        if (preg_match('/\bsales\s+team\b/i', $t) === 1 || preg_match('/\bsalesperson\b/i', $t) === 1) return true;
        $first = trim($first);
        if ($first === '') return false;
        // "GRACE" matches "Grace"; "patience" and "hope" never match "Patience" and "Hope".
        $re = '/(?<![\p{L}\p{N}])' . preg_quote(mb_strtoupper(mb_substr($first, 0, 1)), '/')
            . '(?i:' . preg_quote(mb_substr($first, 1), '/') . ')(?![\p{L}\p{N}])/u';
        if (preg_match_all($re, $t, $m, PREG_OFFSET_CAPTURE) < 1) return false;
        // The persona phrases (lib/DishNetAiBrain.php:259-266) do not count: a possessive — "'s", or a bare "'" after a
        // name ending in s — then, within two words, "assistant", "line" or "behalf".
        $poss = preg_match('/s$/iu', $first) === 1 ? "(?:'s|')" : "'s";
        $persona = '/\G' . $poss . '\s+(?:\S+\s+)?(?:assistant|line|behalf)\b/iu';
        foreach ($m[0] as [$w, $at]) {
            if (preg_match($persona, $t, $x, 0, (int)$at + strlen((string)$w)) === 1) continue;
            return true;
        }
        return false;
    }

    /**
     * The phones (international digits) AlertService::handover() will alert for this turn's hand-over, by its own routing:
     * no line owner → the central number; a line owner with a phone → that phone, and the central number unless
     * wa_handover_copy_central is saved off (absent or empty means on); a line owner with no phone → the central number.
     * $central: QuoteInPlay::centralDigits().
     *
     * @return string[]
     */
    public static function handoverDigits(array $config, ?\LineOwner $owner, string $central): array
    {
        if ($owner === null) return $central !== '' ? [$central] : [];
        $out = [];
        $op = $owner->phone();
        if ($op !== null && self::digits($op) !== '') $out[] = self::digits($op);
        $raw = $config['wa_handover_copy_central'] ?? null;
        $copy = ($raw === null || $raw === '') ? true : filter_var($raw, FILTER_VALIDATE_BOOLEAN);
        if (($copy || $op === null) && $central !== '') $out[] = $central;
        return $out;
    }

    /** The alert a person reads. No amount; the customer's number, as the hand-over alert names it. */
    public static function text(array $q, string $customerPhone, string $channel): string
    {
        $ref = is_scalar($q['ref'] ?? null) ? trim((string)$q['ref']) : '';
        $day = QuoteInPlay::dateText(is_scalar($q['valid_until'] ?? null) ? (string)$q['valid_until'] : '');
        return "🟠 DishNet: {$customerPhone} holds quotation {$ref}" . ($day !== '' ? " (valid until {$day})" : '')
             . " and wrote on WhatsApp ({$channel}). The assistant gave no price and pointed them to the quotation. "
             . 'Please follow up: Engage → WhatsApp → Inbox.';
    }

    /**
     * Send it: to the owner's own phone with notifyTo(), else to the central number with notify(); key quoted:<ref>, the
     * cooldown quoted_alert_cooldown_hours. $route: QuoteInPlay::recipient()'s answer.
     *
     * @return array{sent:bool,reason:string}
     */
    public static function send(\AlertService $alerts, array $config, array $q, array $route, string $customerPhone, string $channel): array
    {
        $key = QuoteInPlay::alertKey($q);
        $text = self::text($q, $customerPhone, $channel);
        $min = QuoteInPlay::cooldownMinutes($config);
        return (string)($route['to'] ?? '') !== '' ? $alerts->notifyTo((string)$route['to'], $key, $text, $min)
                                                    : $alerts->notify($key, $text, $min);
    }

    public static function digits(string $s): string
    {
        return (string)preg_replace('/\D+/', '', $s);
    }
}
