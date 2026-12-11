<?php
declare(strict_types=1);

require_once __DIR__ . '/StaffJobsGate.php';
require_once __DIR__ . '/ShopCatalogue.php';

/**
 * FeeProducts — 5.18.108 (root docs/77 §QF.4.5, §QF.12), Uganda: the catalogue's fees taken out of the assistant's HARDWARE
 * list, and the plans uCRM has archived taken out of its plan list.
 *
 *   split()   runs on getProducts()'s data AFTER its 60-second cache (the cache stays the unsplit rows, and South Sudan
 *             reads the same function), in its four callers: the worker's loadCatalogue(), web_chat.php, the root check
 *             (scripts/lib/ai_check.php) and tools/ai_eval.php. Off Uganda it returns the data unchanged.
 *     - On Uganda, from the copy: a plan uCRM marks archived ("archived": true in the row it returned) leaves the plan
 *       list, as the staff forms leave it out (UcrmQuoteLines::exclusion). An archived plan is one uCRM no longer sells.
 *     - On Uganda with quote_fees_enabled: every hardware row named like a catalogue fee leaves `hardware`, and `fees`
 *       gains ONE entry per catalogue fee — never the rows themselves:
 *         ok         exactly one row, a whole positive price, and the staff forms' every-line rule holds: the entry carries
 *                    that price and that id;
 *         missing    no row;
 *         duplicate  two or more rows (count carried; no id, no price);
 *         unpriced   one row with no usable price (id carried, no price);
 *         unfit      one row with a usable price that fails the every-line rule: taxable, a taxId, or an invoice label not
 *                    keyed like its name (id and why carried, no price).
 *       Only an ok entry carries a price, so no unconfirmed figure reaches the prompt or the guard's walk.
 *
 * Reads only: nothing here writes, sends or logs. PHP 7.4.
 */
final class FeeProducts
{
    public const STATUSES = ['ok', 'missing', 'duplicate', 'unpriced', 'unfit'];

    private function __construct() {}

    /** Uganda (StaffJobsGate, with the data directory) and quote_fees_enabled (1, true, on, yes). */
    public static function on(array $config, ?string $dataDir): bool
    {
        if (!self::truthy($config['quote_fees_enabled'] ?? null)) return false;
        return self::uganda($config, $dataDir);
    }

    /**
     * Uganda and connection_quote_full_enabled (1, true, on, yes): the full layout's switch (root docs/77 §QF.8.1). It needs
     * quote_fees_enabled too; ConnectionQuote::build() refuses the pair when only one is on.
     */
    public static function fullOn(array $config, ?string $dataDir): bool
    {
        if (!self::truthy($config['connection_quote_full_enabled'] ?? null)) return false;
        return self::uganda($config, $dataDir);
    }

    /**
     * The data with Uganda's archived plans left out and, under quote_fees_enabled, the fees split out of hardware.
     *
     * @param array $data getProducts()['data']: products (plans), hardware, accessories, each row with its _raw
     */
    public static function split(array $data, array $config, ?string $dataDir, string $pluginRoot = ''): array
    {
        if (!self::uganda($config, $dataDir)) return $data;
        $root = $pluginRoot !== '' ? $pluginRoot : dirname(__DIR__);

        // the plan list: an archived plan leaves it (from the copy; root docs/77 §QF.12)
        if (is_array($data['products'] ?? null)) {
            $kept = [];
            foreach ($data['products'] as $p) {
                if (is_array($p) && is_array($p['_raw'] ?? null) && array_key_exists('archived', $p['_raw'])
                    && $p['_raw']['archived'] === true) {
                    continue;
                }
                $kept[] = $p;
            }
            if (count($kept) !== count($data['products'])) {
                $data['products'] = $kept;
                $data['count'] = count($kept);
            }
        }

        if (!self::truthy($config['quote_fees_enabled'] ?? null)) return $data;

        $hardware = is_array($data['hardware'] ?? null) ? array_values($data['hardware']) : [];
        $fees = [];
        foreach (ShopCatalogue::feeItems($root) as $slug => $f) {
            $keys = [];
            foreach ($f['match'] as $m) $keys[ShopCatalogue::nameKey($m)] = true;
            $hits = [];
            $rest = [];
            foreach ($hardware as $h) {
                $k = is_array($h) && is_scalar($h['name'] ?? null) ? ShopCatalogue::nameKey((string)$h['name']) : '';
                if ($k !== '' && isset($keys[$k])) { $hits[] = $h; continue; }
                $rest[] = $h;
            }
            $hardware = $rest;
            $fees[] = self::entry($slug, $f, $hits);
        }
        $data['hardware'] = $hardware;
        if (array_key_exists('hardware_count', $data)) $data['hardware_count'] = count($hardware);
        $data['fees'] = $fees;
        return $data;
    }

    /**
     * One catalogue fee's entry from the hardware rows named like it.
     *
     * @return array{slug:string,name:string,period:string,status:string,count:int,id?:int,why?:string,price?:float}
     */
    public static function entry(string $slug, array $f, array $hits): array
    {
        $e = ['slug' => $slug, 'name' => (string)$f['name'], 'period' => (string)$f['period'], 'status' => 'missing', 'count' => count($hits)];
        if (count($hits) === 0) return $e;
        if (count($hits) > 1) { $e['status'] = 'duplicate'; return $e; }
        $row = $hits[0];
        $id = $row['id'] ?? null;
        if (is_int($id) || (is_string($id) && ctype_digit($id))) $e['id'] = (int)$id;
        $price = self::wholePrice($row['price'] ?? null);
        if ($price === null || !isset($e['id']) || $e['id'] <= 0) { $e['status'] = 'unpriced'; return $e; }
        $why = self::unfit(is_array($row['_raw'] ?? null) ? $row['_raw'] : [], (string)$f['name']);
        if ($why !== '') { $e['status'] = 'unfit'; $e['why'] = $why; return $e; }
        $e['status'] = 'ok';
        $e['price'] = $price;
        return $e;
    }

    /**
     * The staff forms' every-line rule (UcrmQuoteLines::badProduct; docs/71:147-154), by nameKey for the label: '' when it
     * holds, else 'taxable', 'tax_id' or 'label'.
     */
    public static function unfit(array $raw, string $name): string
    {
        if (!empty($raw['taxable'])) return 'taxable';
        if (array_key_exists('taxId', $raw) && $raw['taxId'] !== null) return 'tax_id';
        $label = is_scalar($raw['invoiceLabel'] ?? null) ? trim((string)$raw['invoiceLabel']) : '';
        if ($label !== '' && ShopCatalogue::nameKey($label) !== ShopCatalogue::nameKey($name)) return 'label';
        return '';
    }

    /** A price that is a number, above zero and whole, or null (ConnectionQuote's usable-price rule). */
    public static function wholePrice($p): ?float
    {
        if (!(is_int($p) || is_float($p) || (is_string($p) && is_numeric($p)))) return null;
        $v = (float)$p;
        if ($v <= 0 || abs($v - round($v)) > 0.000001) return null;
        return $v;
    }

    /** Uganda, by StaffJobsGate with the data directory; anything unclear is false (South Sudan's behaviour). */
    public static function uganda(array $config, ?string $dataDir): bool
    {
        try {
            return StaffJobsGate::applies($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null);
        } catch (\Throwable $e) {
            return false;
        }
    }

    private static function truthy($v): bool
    {
        return filter_var(is_scalar($v) ? (string)$v : '', FILTER_VALIDATE_BOOLEAN);
    }
}
