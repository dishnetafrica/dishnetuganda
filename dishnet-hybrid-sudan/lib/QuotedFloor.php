<?php
declare(strict_types=1);

require_once __DIR__ . '/ReplyPrivacyGuard.php';
require_once __DIR__ . '/ReplyTotals.php';
require_once __DIR__ . '/PhoneNumber.php';

/**
 * QuotedFloor — Part K's price floor (5.18.107, root docs/76 §E.2.3). Pure: the final text of a reply and what this turn
 * may excuse go in; the rules that fired come out. AiReplyWorker::quotedTurn() runs it only on Uganda, with
 * quoted_no_prices_enabled on, for a customer holding a live quotation — on the FINAL text, after every block code
 * appends — and puts quoted_reply_text in place of the WHOLE reply when anything fires.
 *
 * Caught:
 *   amount       an amount as ReplyPrivacyGuard reads one (amountSpans(), plain amounts included: one definition);
 *   size_word    a number followed by "million" or "thousand";
 *   m_or_k       a number with a bare "m" or "k" next to a currency word, or directly after a decimal ("2.6m");
 *   currency     a figure next to a currency word (UGX, USh, Shs, shillings);
 *   total_label  a TOTAL label (ReplyTotals::labelSpans(); "Total users: 50" is not one), with or without its figure.
 *
 * Excused, and nothing else:
 *   - the quotation number, its runs of four or more digits, and dates, wherever they stand;
 *   - an amount that is a whole token of five digits or more standing verbatim in a fact passed in `facts`: the payment
 *     fact (with the PaymentOptions sentence it carries), the office and location-pin facts, and the OFFICE_LOCATION
 *     wa_answer W.3 appended this turn. Never a size-word or currency-word match, never a short run;
 *   - an amount inside a phone-shaped run (ReplyPrivacyGuard::phoneSpans()), within one line, whose digits equal a known
 *     number on the international form, or that stands verbatim in a fact. Known numbers: the customer's own and
 *     quote_company_phone (`phones`); one in those facts (any run of their digit groups, as written when the tenant's
 *     rule reads none, so a re-spaced bank account still matches); and one the prompt states — only a whole run on one
 *     line that the tenant's rule reads as a number of this country (dial code plus its national length) or that was
 *     written with '+' or '00', and never a run in which two groups of five digits or more stand side by side, which is
 *     how a price range or a list of prices is written, never a phone. So a figure from the delivery or prices fact, the
 *     settings text or the knowledge block is never a known number;
 *   - a number-plus-unit run ("15m" is "15 m") found in this turn's hardware, accessory or network text, unless a
 *     currency word stands beside it;
 *   - on the accounts number with an ACCOUNT section (`account` set): the balance, the latest invoice amount, the last
 *     payment and the latest invoice's number (compared by its digits), beside a currency word too; and a TOTAL label
 *     whose line carries a figure and every figure on it is one of those, the quotation number or a date.
 *
 * PHP 7.4.
 */
final class QuotedFloor
{
    /** The currency words (§E.2.3). */
    const CURRENCY = '(?:UGX|USh|Shs|shillings?)';
    /** A number followed by "million" or "thousand". */
    const SIZE_WORD = '/(?<![A-Za-z0-9.,])\d+(?:[.,]\d+)*\s*(?:million|thousand)s?(?![A-Za-z])/i';
    /** A number with a bare "m" or "k": judged beside a currency word, or with a decimal and no space ("2.6m"). */
    const MK = '/(?<![A-Za-z0-9.,])(\d+(?:\.\d+)?)( ?)([mk])(?![A-Za-z0-9])/i';
    /** A number and its unit, the space optional. */
    const UNIT = '/(?<![A-Za-z0-9.,])(\d+(?:\.\d+)?) ?([A-Za-z]{1,5})(?![A-Za-z0-9])/';
    /** One figure: grouped by commas or spaces, or a run of digits with its decimals. */
    const FIGURE = '(?:\d{1,3}(?:[, ]\d{3})+(?:\.\d+)?(?!\d)|\d+(?:[.,]\d+)*)';
    /** A month as a date writes it, capitalised: "may" is a verb. */
    const MONTHS = '(?:Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|June?|July?|Aug(?:ust)?|Sep(?:t(?:ember)?)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)';
    /** A known number has at least this many digits: a date or a short code never stands for one. */
    const PHONE_DIGITS = 9;

    /**
     * The rules that fire on $text; [] when it may be sent.
     *
     * @param array $in ref; facts (string[]); phones (string[], as written); prompt (this turn's system prompt); units
     *                  (this turn's hardware, accessory and network text); account (null, or ['amounts' => float[],
     *                  'number' => string]); dial, nsn (the tenant's, for the international form)
     * @return string[] amount | size_word | m_or_k | currency | total_label
     */
    public static function fired(string $text, array $in): array
    {
        $facts = [];
        foreach ((array)($in['facts'] ?? []) as $f) {
            if (is_scalar($f) && trim((string)$f) !== '') $facts[] = (string)$f;
        }
        $dial  = is_scalar($in['dial'] ?? null) ? (string)$in['dial'] : '';
        $nsn   = (int)($in['nsn'] ?? 9);
        $free  = self::freeSpans($text, is_scalar($in['ref'] ?? null) ? (string)$in['ref'] : '');
        $known = self::known((array)($in['phones'] ?? []), $facts, is_scalar($in['prompt'] ?? null) ? (string)$in['prompt'] : '', $dial, $nsn);
        $phone = self::excusedPhones($text, $known, $facts, $dial, $nsn);
        $units = self::unitSet(is_scalar($in['units'] ?? null) ? (string)$in['units'] : '');
        $acct  = is_array($in['account'] ?? null) ? $in['account'] : null;
        $rules = [];

        foreach (ReplyPrivacyGuard::amountSpans($text, true) as [$s, $o]) {
            $a = (int)$o;
            $b = $a + strlen((string)$s);
            if (self::inside([$a, $b], $free) || self::inside([$a, $b], $phone)) continue;
            if (strlen(self::digits((string)$s)) >= 5 && self::inFacts((string)$s, $facts)) continue;
            if (!self::currencyBeside($text, $a, $b) && self::unitAt($text, $a, $units)) continue;
            if (self::accountValue((string)$s, $acct)) continue;
            $rules[] = 'amount';
            break;
        }
        if (preg_match_all(self::SIZE_WORD, $text, $m, PREG_OFFSET_CAPTURE) > 0) {
            foreach ($m[0] as [$s, $o]) {
                if (self::inside([(int)$o, (int)$o + strlen((string)$s)], $free)) continue;
                $rules[] = 'size_word';
                break;
            }
        }
        if (preg_match_all(self::MK, $text, $m, PREG_SET_ORDER | PREG_OFFSET_CAPTURE) > 0) {
            foreach ($m as $x) {
                $a = (int)$x[0][1];
                $b = $a + strlen((string)$x[0][0]);
                $cur = self::currencyBeside($text, $a, $b);
                $dec = strpos((string)$x[1][0], '.') !== false && (string)$x[2][0] === '';
                if (!$cur && !$dec) continue;
                if (self::inside([$a, $b], $free)) continue;
                if (!$cur && self::unitAt($text, $a, $units)) continue;
                $rules[] = 'm_or_k';
                break;
            }
        }
        foreach (self::currencyFigures($text) as [$a, $b, $f]) {
            if (self::inside([$a, $b], $free) || self::accountValue($f, $acct)) continue;
            $rules[] = 'currency';
            break;
        }
        foreach (ReplyTotals::labelSpans($text) as $l) {
            if ($acct !== null && self::accountLine((string)$l['line'], (int)$l['offset'], $free, $acct)) continue;
            $rules[] = 'total_label';
            break;
        }
        return $rules;
    }

    /** The quotation number as a whole token, ignoring case: the floor and the alert's trigger read it one way. */
    public static function refPattern(string $ref): string
    {
        return '/(?<![A-Za-z0-9])' . preg_quote(trim($ref), '/') . '(?![A-Za-z0-9])/i';
    }

    /** The spans nothing is caught in: the quotation number, its long digit runs, and dates. */
    private static function freeSpans(string $text, string $ref): array
    {
        $res = [];
        $ref = trim($ref);
        if ($ref !== '') {
            $res[] = self::refPattern($ref);
            if (preg_match_all('/\d{4,}/', $ref, $d) > 0) {
                foreach ($d[0] as $run) $res[] = '/(?<!\d)' . $run . '(?!\d)/';
            }
        }
        $mo = self::MONTHS;
        $res[] = '/(?<!\d)\d{4}-\d{1,2}-\d{1,2}(?!\d)/';
        $res[] = '/(?<![\d.\/-])\d{1,2}[\/.-]\d{1,2}[\/.-](?:\d{4}|\d{2})(?![\d.\/-])/';
        $res[] = '/(?<![A-Za-z0-9])\d{1,2}(?:st|nd|rd|th)?\s+(?:of\s+)?' . $mo . '\.?(?:,?\s+\d{4})?(?![A-Za-z0-9])/';
        $res[] = '/(?<![A-Za-z])' . $mo . '\.?\s+\d{1,2}(?:st|nd|rd|th)?(?:,?\s+\d{4})?(?![A-Za-z0-9])/';
        $res[] = '/(?<![A-Za-z])' . $mo . '\.?\s+\d{4}(?![A-Za-z0-9])/';
        $out = [];
        foreach ($res as $re) {
            if (preg_match_all($re, $text, $m, PREG_OFFSET_CAPTURE) < 1) continue;
            foreach ($m[0] as [$s, $o]) $out[] = [(int)$o, (int)$o + strlen((string)$s)];
        }
        return $out;
    }

    /** Every known number on the international form, digits only, as a set. */
    private static function known(array $phones, array $facts, string $prompt, string $dial, int $nsn): array
    {
        $out = [];
        $add = function (string $c) use (&$out): void {
            if (strlen($c) >= self::PHONE_DIGITS) $out[$c] = true;
        };
        foreach ($phones as $p) {
            if (is_scalar($p) && trim((string)$p) !== '') $add(self::canon((string)$p, $dial, $nsn));
        }
        // The facts: any run of a phone shape's digit groups, read by the tenant's rule or as written.
        foreach ($facts as $src) {
            foreach (ReplyPrivacyGuard::phoneSpans($src) as [$s, $o]) {
                foreach (self::runs((string)$s) as [$sub, $a, $b]) $add(self::canon($sub, $dial, $nsn));
            }
        }
        // The prompt: only a whole run on one line that is a phone number by the tenant's rule (strictNumber()).
        foreach (preg_split('/\R/u', $prompt) ?: [] as $line) {
            foreach (ReplyPrivacyGuard::phoneSpans((string)$line) as [$s, $o]) {
                $c = self::strictNumber((string)$s, $dial, $nsn);
                if ($c !== '') $add($c);
            }
        }
        return $out;
    }

    /**
     * A run the prompt states, as a known number's digits, or '' when it is not one: the tenant's rule must read the
     * whole run, with no fallback to the digits as written, as a number of this country (its dial code and national
     * length) unless it was written with '+' or '00'; and no two groups of five digits or more may stand side by side in
     * it — "50000 - 100000", "300000-500000" and "256000 300000" are prices, never a phone.
     */
    private static function strictNumber(string $run, string $dial, int $nsn): string
    {
        if ($dial === '' || preg_match('/\d{5,}[\s-]+\d{5,}/', $run) === 1) return '';
        $n = PhoneNumber::withDialCode($run, $dial, $nsn);
        if ($n === null) return '';
        $d = self::digits($n);
        $t = ltrim($run);
        $marked = $t !== '' && ($t[0] === '+' || strpos(self::digits($t), '00') === 0);
        $dd = self::digits($dial);
        if (!$marked && (strpos($d, $dd) !== 0 || strlen($d) !== strlen($dd) + $nsn)) return '';
        return $d;
    }

    /** The parts of the reply's phone-shaped runs, each within one line, that are a known number or stand in a fact. */
    private static function excusedPhones(string $text, array $known, array $facts, string $dial, int $nsn): array
    {
        $out = [];
        foreach (ReplyPrivacyGuard::phoneSpans($text) as [$s, $o]) {
            foreach (self::runs((string)$s) as [$sub, $a, $b]) {
                if (strpbrk($sub, "\r\n") !== false) continue;   // within one line only
                $d = self::digits($sub);
                if (strlen($d) < 5) continue;
                $isKnown = strlen($d) >= self::PHONE_DIGITS && isset($known[self::canon($sub, $dial, $nsn)]);
                if ($isKnown || self::inFacts($sub, $facts)) $out[] = [(int)$o + $a, (int)$o + $b];
            }
        }
        return $out;
    }

    /**
     * Every run of whole digit groups in a phone-shaped match, with its offsets in it. The shape spans spaces, dashes and
     * line breaks, so "0772 123 456\n2." is one match: its first three groups are the number.
     *
     * @return array<int,array{0:string,1:int,2:int}>
     */
    private static function runs(string $s): array
    {
        if (preg_match_all('/\+?\d+/', $s, $g, PREG_OFFSET_CAPTURE) < 1) return [];
        $out = [];
        $n = count($g[0]);
        for ($i = 0; $i < $n; $i++) {
            for ($j = $i; $j < $n; $j++) {
                $a = (int)$g[0][$i][1];
                $b = (int)$g[0][$j][1] + strlen((string)$g[0][$j][0]);
                $out[] = [substr($s, $a, $b - $a), $a, $b];
            }
        }
        return $out;
    }

    /** A number's digits on the tenant's international form (as InternalNumbers::configured() does), or as written. */
    private static function canon(string $raw, string $dial, int $nsn): string
    {
        $n = $dial !== '' ? PhoneNumber::withDialCode($raw, $dial, $nsn) : null;
        return self::digits($n !== null ? $n : $raw);
    }

    /** "15m", "2.5m", "20000mah": the number-plus-unit runs of this turn's names, spaces dropped, lower-cased. */
    private static function unitSet(string $names): array
    {
        $out = [];
        if (preg_match_all(self::UNIT, $names, $m, PREG_SET_ORDER) > 0) {
            foreach ($m as $x) $out[strtolower($x[1] . $x[2])] = true;
        }
        return $out;
    }

    /** Is the number starting at $at, with its unit, one of $units? */
    private static function unitAt(string $text, int $at, array $units): bool
    {
        if ($units === [] || preg_match('/\G(\d+(?:\.\d+)?) ?([A-Za-z]{1,5})(?![A-Za-z0-9])/', $text, $x, 0, $at) !== 1) return false;
        return isset($units[strtolower($x[1] . $x[2])]);
    }

    /** Does a currency word stand directly before $a or directly after $b? */
    private static function currencyBeside(string $text, int $a, int $b): bool
    {
        $from = max(0, $a - 16);
        $before = (string)substr($text, $from, $a - $from);
        $after  = (string)substr($text, $b, 16);
        return preg_match('/(?<![A-Za-z])' . self::CURRENCY . '\.?[\s:]{0,3}$/i', $before) === 1
            || preg_match('/^\s{0,2}(?:\/=\s*)?' . self::CURRENCY . '(?![A-Za-z])/i', $after) === 1;
    }

    /** Every figure standing directly after or before a currency word: [start, end, figure]. */
    private static function currencyFigures(string $text): array
    {
        $out = [];
        if (preg_match_all('/(?<![A-Za-z])' . self::CURRENCY . '(?![A-Za-z])/i', $text, $m, PREG_OFFSET_CAPTURE) < 1) return $out;
        foreach ($m[0] as [$w, $o]) {
            $end = (int)$o + strlen((string)$w);
            if (preg_match('/\G\.?[\s:]{0,3}(' . self::FIGURE . ')/', $text, $x, PREG_OFFSET_CAPTURE, $end) === 1) {
                $out[] = [(int)$x[1][1], (int)$x[1][1] + strlen((string)$x[1][0]), (string)$x[1][0]];
            }
            $from = max(0, (int)$o - 40);
            $before = (string)substr($text, $from, (int)$o - $from);
            if (preg_match('/(' . self::FIGURE . ')\s{0,2}(?:\/=\s*)?$/', $before, $x, PREG_OFFSET_CAPTURE) === 1) {
                $out[] = [$from + (int)$x[1][1], $from + (int)$x[1][1] + strlen((string)$x[1][0]), (string)$x[1][0]];
            }
        }
        return $out;
    }

    /** Is this figure one of the ACCOUNT section's values: an amount, or the latest invoice's number by its digits? */
    private static function accountValue(string $fig, ?array $acct): bool
    {
        if ($acct === null) return false;
        $fig = trim($fig);
        $num = self::digits(is_scalar($acct['number'] ?? null) ? (string)$acct['number'] : '');
        if ($num !== '' && self::digits($fig) === $num) return true;
        if (preg_match('/^(?:\d{1,3}(?:[, ]\d{3})+|\d+)(?:\.\d+)?$/', $fig) !== 1) return false;
        $v = (float)str_replace([',', ' '], '', $fig);
        foreach ((array)($acct['amounts'] ?? []) as $x) {
            if (is_numeric($x) && abs($v - (float)$x) < 0.005) return true;
        }
        return false;
    }

    /** A TOTAL label excused on the accounts number: a figure on its own line, and every figure there is excused. */
    private static function accountLine(string $line, int $at, array $free, array $acct): bool
    {
        if (preg_match_all('/' . self::FIGURE . '/', $line, $m, PREG_OFFSET_CAPTURE) < 1) return false;
        foreach ($m[0] as [$f, $o]) {
            $span = [$at + (int)$o, $at + (int)$o + strlen((string)$f)];
            if (self::inside($span, $free) || self::accountValue((string)$f, $acct)) continue;
            return false;
        }
        return true;
    }

    /** Does $token stand in a fact, verbatim and as a whole token? */
    private static function inFacts(string $token, array $facts): bool
    {
        $token = trim($token);
        if ($token === '' || $facts === []) return false;
        $re = '/(?<![A-Za-z0-9.,])' . preg_quote($token, '/') . '(?![A-Za-z0-9]|[.,]\d)/';
        foreach ($facts as $f) {
            if (preg_match($re, $f) === 1) return true;
        }
        return false;
    }

    /** Is the span wholly inside one of the spans? */
    private static function inside(array $span, array $spans): bool
    {
        foreach ($spans as [$a, $b]) {
            if ($a <= $span[0] && $span[1] <= $b) return true;
        }
        return false;
    }

    private static function digits(string $s): string
    {
        return (string)preg_replace('/\D+/', '', $s);
    }
}
