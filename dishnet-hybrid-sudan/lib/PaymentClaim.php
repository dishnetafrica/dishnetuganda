<?php
declare(strict_types=1);

/**
 * PaymentClaim — 5.18.108 (root docs/77 §QF.6.11, S2; claim() is the design's match(), renamed for the PHP 7.4 rule), Uganda: a customer's clear statement that money was sent, after the
 * assistant's connection quotation. Acts only on a clear statement; anything doubtful is null and the turn goes to the
 * model. Never the e-mail classifier's phrase list (EmailIntentClassifier::HARD_SIGNALS['payment_claim']): its substring
 * test takes questions about paying. Text only; nothing here records, matches or confirms a payment — a person does, from
 * the transaction ID. PHP 7.4.
 */
final class PaymentClaim
{
    /** The question, conditional, timing and negation words that refuse a message wherever they stand (item 3). */
    public const STOP_WORDS = ['what', 'when', 'where', 'how', 'why', 'which', 'who', 'whose', 'can', 'could', 'should', 'shall',
        'will', 'would', 'may', 'might', 'do', 'does', 'did', 'is', 'are', 'am', 'if', 'once', 'before', 'after', 'until',
        'tomorrow', 'later', 'soon', 'going', 'not', 'no', 'never', 'yet', "haven't", 'havent', "hasn't", 'hasnt', "didn't",
        'didnt', "can't", 'cant', "won't", 'wont'];

    private function __construct() {}

    /** 'phrase', 'txn_id' or null. */
    public static function claim(string $raw): ?string
    {
        $k = self::classify($raw);
        return ($k === 'phrase' || $k === 'txn_id') ? $k : null;
    }

    /** claim(), with one more answer for the readings: 'amount', an amount-shaped single token, refused. */
    public static function classify(string $raw): ?string
    {
        if (strpos($raw, '?') !== false) return null;
        $t = mb_strtolower(str_replace(["\u{2019}", "\u{2018}"], "'", $raw));
        $t = (string)preg_replace('/[^\p{L}\p{N}\s.\'-]+/u', ' ', $t);                        // other punctuation and emoji
        $t = (string)preg_replace('/(?<![\p{L}\p{N}])[.-]|[.-](?![\p{L}\p{N}])/u', ' ', $t);   // "." "-" only between letters or digits
        $t = (string)preg_replace("/(?<!\\p{L})'|'(?!\\p{L})/u", ' ', $t);                     // "'" only between letters
        $t = trim((string)preg_replace('/\s+/u', ' ', $t));
        if ($t === '' || mb_strlen($t) > 80) return null;
        $tok = '[a-z0-9.-]{8,30}';
        if (preg_match('/^' . $tok . '$/', $t)) return self::idShape($t);
        $stop = '(?:' . implode('|', array_map(function ($w) { return preg_quote($w, '/'); }, self::STOP_WORDS)) . ')';
        if (preg_match('/(?:^| )' . $stop . '(?: |$)/u', $t)) return null;
        $t = (string)preg_replace('/^(?:hi|hello|dear|good morning|good afternoon|good evening) /u', '', $t);
        $t = (string)preg_replace('/(?: (?:thanks|thank you|sir|madam))+$/u', '', $t);
        $verb = '(?:paid|sent the money|sent the payment|transferred the money|deposited the money|made the payment)';
        $form = '(?:paid|paid already|already paid|(?:i|we|i have|we have|i\'ve|we\'ve)(?: already)? ' . $verb
              . '|payment done|payment made|payment sent|payment completed|money sent)';
        $chan = '(?: (?:via airtel money|via airtel|on airtel|by airtel|through airtel|via mobile money|by bank|to your account))?';
        $ref  = '(?: (?:transaction id|id|ref|reference|txn) (' . $tok . '))?';
        if (!preg_match('/^' . $form . $chan . $ref . '$/u', $t, $m)) return null;
        // item 4 (root docs/77 §QF.6.11, §QF.13.6 C2): a reference is a token of item 5's shape, never a bare number or an amount
        if (isset($m[1]) && $m[1] !== '' && self::idShape($m[1]) !== 'txn_id') return null;
        return 'phrase';
    }

    /**
     * Item 5's shape for one token of 8–30 letters, digits, "." and "-": 'txn_id' with at least 4 digits and at least 2
     * letters, the currency word at either end and an "x" between digits not counted as letters; 'amount' for a token with
     * 4 digits or more whose letters are only those; otherwise null.
     */
    private static function idShape(string $t): ?string
    {
        if (!preg_match('/^[a-z0-9.-]{8,30}$/', $t)) return null;
        $core = (string)preg_replace('/^(?:ugx|ush|shs|sh|ug)|(?:ugx|ush|shs|sh|ug)$/', '', $t);
        $core = (string)preg_replace('/(?<=\d)x(?=\d)/', '', $core);
        $digits = preg_match_all('/\d/', $t);
        $letters = preg_match_all('/[a-z]/', $core);
        if ($digits >= 4 && $letters >= 2) return 'txn_id';
        if ($digits >= 4 && $core !== $t && $letters < 2) return 'amount';
        return null;
    }
}
