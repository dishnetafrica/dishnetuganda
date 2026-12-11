<?php
declare(strict_types=1);

/**
 * QuoteYes — 5.18.108 (root docs/77 §QF.6.4), Uganda: what counts as a YES to the assistant's connection quotation, and
 * which option it names. Text only: nothing here reads the book, writes, sends or logs. PHP 7.4.
 *
 * Normalising, in order: a keycap digit becomes its digit; lowercase; every punctuation mark (the asterisks of "*YES 1*"
 * included) is REPLACED by a space, never removed; remaining emoji are removed and spaces collapsed within each line; a
 * burst's repeated line counts once; a run of yes words becomes one; a greeting at the start and courtesy words at the end
 * are removed. The raw text is kept for one test: any "?" makes it not a YES. At most 80 characters after the repeat
 * collapse, 40 after the courtesy words go. The whole text must then be a yes word, optionally with an option before it,
 * after it, or both (a yes word directly followed by 1 or 2 counts too). Two options that disagree are "not stated" — the
 * code never guesses. English only (QF-O6).
 */
final class QuoteYes
{
    public const YES_WORDS = '(?:yes please|yes ok|yes okay|ok yes|okay yes|go ahead|proceed|yeah|yep|yea|sure|yes)';
    public const OPTION_WORDS = '(?:option 1|option 2|opt 1|opt 2|no 1|no 2|standard kit|standard|mini kit|mini|one|two|1|2)';

    private function __construct() {}

    /** The normalised text, or null when the raw text is refused (a "?", or longer than the limits). */
    public static function normalise(string $raw): ?string
    {
        if (strpos($raw, '?') !== false) return null;
        $t = str_replace(["1\u{FE0F}\u{20E3}", "2\u{FE0F}\u{20E3}", "1\u{20E3}", "2\u{20E3}"], ['1', '2', '1', '2'], $raw);
        $t = mb_strtolower($t);
        $t = (string)preg_replace('/\p{P}/u', ' ', $t);                     // punctuation to a space, never removed
        $lines = []; $seen = [];
        foreach (preg_split('/\R/u', $t) ?: [] as $ln) {
            $ln = (string)preg_replace('/[^\p{L}\p{N} ]+/u', '', (string)$ln);   // remaining emoji and symbols removed
            $ln = trim((string)preg_replace('/\s+/u', ' ', $ln));
            if ($ln === '' || isset($seen[$ln])) continue;                   // a burst's repeated line counts once
            $seen[$ln] = true;
            $lines[] = $ln;
        }
        $t = implode(' ', $lines);
        if (mb_strlen($t) > 80) return null;
        $t = (string)preg_replace('/(?:' . self::YES_WORDS . ' )+(?=' . self::YES_WORDS . '\b)/u', '', $t);   // a run of yes words: one
        $t = (string)preg_replace('/^(?:hi|hello|dear|good morning|good afternoon|good evening) /u', '', $t);
        $t = trim((string)preg_replace('/(?: (?:please|thanks|thank you|sir|madam))+$/u', '', $t));
        if (mb_strlen($t) > 40) return null;
        return $t;
    }

    /**
     * Is this message a YES? null when not; else the option words it named, in order (none, one or two).
     *
     * @return string[]|null
     */
    public static function words(string $raw): ?array
    {
        $t = self::normalise($raw);   // words() is the design's match(), renamed for the PHP 7.4 rule
        if ($t === null || $t === '') return null;
        $y = self::YES_WORDS;
        $o = self::OPTION_WORDS;
        if (preg_match('/^' . $y . '$/u', $t)) return [];
        if (preg_match('/^' . $y . '(1|2)$/u', $t, $m)) return [$m[1]];   // "yes1": the closing's "YES 1" typed without its space
        if (preg_match('/^(?:(' . $o . ') )?' . $y . '(?: (' . $o . '))?(?: (' . $o . '))?$/u', $t, $m)) {
            return array_values(array_filter([$m[1] ?? '', $m[2] ?? '', $m[3] ?? ''], 'strlen'));
        }
        return null;
    }

    /**
     * The option the words name among the recorded options ($opts: n, option, kit, plan — Standard first), or null: none
     * named, a word naming no recorded option, or two that disagree.
     */
    public static function pick(array $words, array $opts): ?array
    {
        $hit = null;
        foreach ($words as $w) {
            $w = (string)$w;
            $found = null;
            foreach ($opts as $o) {
                if (!is_array($o)) continue;
                $n = (int)($o['n'] ?? 0);
                $byN = ($n === 1 && preg_match('/^(?:option 1|opt 1|no 1|one|1)$/', $w)) || ($n === 2 && preg_match('/^(?:option 2|opt 2|no 2|two|2)$/', $w));
                $byKind = in_array($w, ['standard', 'standard kit'], true) ? (($o['option'] ?? '') === 'standard')
                        : (in_array($w, ['mini', 'mini kit'], true) ? (($o['option'] ?? '') === 'mini') : false);
                if ($byN || $byKind) { $found = $o; break; }
            }
            if ($found === null) return null;
            if ($hit !== null && (int)$hit['n'] !== (int)$found['n']) return null;
            $hit = $found;
        }
        return $hit;
    }
}
