<?php
declare(strict_types=1);

/**
 * NoAiGuard — the request checks for changing the assistant-off list (5.18.107, root docs/76 §X.2).
 *
 * ── THE SESSION TOKEN ─────────────────────────────────────────────────────
 *
 * Inbox actions are JSON API calls answered before the global CSRF gate; the session cookie is SameSite=None, the API
 * answers Access-Control-Allow-Origin: *, reads any POST body as JSON and falls back to the browser session. csrfToken()
 * is no protection here: it is one daily value for everyone, printed on the public login form, so another site can fetch
 * it and send it. So a change to the list needs a token bound to the session: 32 random bytes in $_SESSION, made by
 * token() if absent. The Inbox page and the AI setup screen both call it when they render and print it into the page or
 * form; another site cannot read either page, so it cannot learn it.
 *
 * check() refuses outright, before hash_equals, when the session holds no token or the request's token is missing or
 * empty — a ?? '' default on both sides would let an empty field match an empty session. jsonRequest() refuses a request
 * whose Content-Type is not application/json, so a form or text/plain post from another site is refused before the token
 * is looked at.
 *
 * ── THE EVIDENCE RULE (the Inbox toggle) ─────────────────────────────────
 *
 * The toggle stores the conversation's phone only when there is evidence it is the person's real number. Refused: a
 * website chat (channel web, or a phone starting web:); a chat whose evo_jid holds @lid and whose phone is that jid's
 * digits; any other chat whose phone has not been seen as a webhook sender — customer_phone on an ai.reply or
 * ai.voice_ack event. evo_jid alone is not evidence. Done events are pruned after 30 days, so an older chat is refused
 * too; staff type the real number on the AI setup screen instead.
 *
 * PHP 7.4 compatible. No phone is ever logged here.
 */
final class NoAiGuard
{
    public const SESSION_KEY = 'dn_no_ai_token';

    /** The session's token, made if absent (32 random bytes, hex). The session must already be started. */
    public static function token(): string
    {
        if (session_status() !== PHP_SESSION_ACTIVE) return '';
        $t = $_SESSION[self::SESSION_KEY] ?? null;
        if (!is_string($t) || strlen($t) !== 64) {
            $t = bin2hex(random_bytes(32));
            $_SESSION[self::SESSION_KEY] = $t;
        }
        return $t;
    }

    /** True only when the session holds a token and the request carries the same one, neither empty. */
    public static function check($given): bool
    {
        if (session_status() !== PHP_SESSION_ACTIVE) return false;
        $have = $_SESSION[self::SESSION_KEY] ?? null;
        if (!is_string($have) || $have === '') return false;
        if (!is_string($given) || $given === '') return false;
        return hash_equals($have, $given);
    }

    /** True when the request says its body is JSON (application/json, with or without parameters). */
    public static function jsonRequest(): bool
    {
        $ct = strtolower(trim((string)($_SERVER['CONTENT_TYPE'] ?? $_SERVER['HTTP_CONTENT_TYPE'] ?? '')));
        return $ct === 'application/json' || strpos($ct, 'application/json;') === 0;
    }

    /**
     * Why the Inbox toggle may not take this conversation's phone, or null when it may. A refusal is plain words for
     * staff, never the number.
     */
    public static function evidence(\PDO $pdo, array $conv): ?string
    {
        $phone = trim((string)($conv['phone'] ?? ''));
        $channel = (string)($conv['channel'] ?? '');
        if ($channel === 'web' || strpos($phone, 'web:') === 0) {
            return 'This is a website chat, so it has no WhatsApp number. Type the number on the AI setup screen instead.';
        }
        $digits = (string)preg_replace('/\D+/', '', $phone);
        if ($digits === '') return 'This chat has no phone number.';
        $jid = (string)($conv['evo_jid'] ?? '');
        if (strpos($jid, '@lid') !== false && (string)preg_replace('/\D+/', '', $jid) === $digits) {
            return 'WhatsApp hides this customer\'s real number in this chat. Type the number on the AI setup screen instead.';
        }
        try {
            $st = $pdo->prepare("SELECT 1 FROM events WHERE event_type IN ('ai.reply', 'ai.voice_ack')
                                  AND json_extract(payload, '$.customer_phone') = ? LIMIT 1");
            $st->execute([$digits]);
            if ($st->fetchColumn() !== false) return null;
        } catch (\Throwable $e) {
            return 'The chat\'s number could not be checked just now. Try again, or type the number on the AI setup screen.';
        }
        return 'This number has not been seen writing in recently, so it cannot be confirmed as the customer\'s real number. '
             . 'Type the number on the AI setup screen instead.';
    }
}
