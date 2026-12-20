<?php
declare(strict_types=1);

/**
 * ShopCatalogue — the accessories shop's content, and nothing that prices it.
 *
 * assets/shop/catalogue.json holds, per item: a slug, the exact product name
 * as it must appear in uCRM Products, the fit line, the spec text and the
 * photo file. It holds NO price. resolve() marries each item to the live
 * uCRM product with the same name and takes the price from there; an item
 * with no uCRM product is hidden rather than shown at a stale figure. The
 * same names split the assistant's HARDWARE list into kit-and-installation
 * versus ACCESSORIES, so the shop, the assistant and the quotation all hang
 * off one string: the uCRM product name.
 *
 * Kits carry a `match` list of acceptable uCRM spellings because the kit
 * products already existed before this file did.
 */
final class ShopCatalogue
{
    const FILE = 'assets/shop/catalogue.json';
    const DIR  = 'assets/shop';

    /** @return array{version:int, items:array<int,array>} */
    public static function load(string $pluginRoot): array
    {
        $file = rtrim($pluginRoot, '/') . '/' . self::FILE;
        $raw  = is_file($file) ? (string)@file_get_contents($file) : '';
        $d    = json_decode($raw, true);
        $items = [];
        foreach ((array)($d['items'] ?? []) as $it) {
            if (!is_array($it)) continue;
            $name = trim((string)($it['name'] ?? ''));
            $slug = trim((string)($it['slug'] ?? ''));
            if ($name === '' || !preg_match('/^[a-z0-9][a-z0-9-]{0,80}$/', $slug)) continue;
            $match = array_values(array_filter(array_map(
                fn($m) => trim((string)$m), (array)($it['match'] ?? [$name])), 'strlen'));
            if ($match === []) $match = [$name];
            // 5.18.107 (root docs/76 §D.2): built as $item, so a kit's pairing can be added below
            $item = [
                'slug'     => $slug,
                'kind'     => (string)($it['kind'] ?? 'accessory') === 'kit' ? 'kit' : 'accessory',
                'name'     => $name,
                'match'    => $match,
                'category' => trim((string)($it['category'] ?? '')),
                'fits'     => trim((string)($it['fits'] ?? '')),
                'specs'    => trim((string)($it['specs'] ?? '')),
                'image'    => basename(trim((string)($it['image'] ?? ''))),
            ];
            // 5.18.108 (root docs/77 §QF.4.2): a fee (the Regulatory Fee, Support Charges) keeps its own kind and its period,
            // "once" or "month". Any other period drops the item, so a kit that names it is refused (ConnectionQuote). A fee
            // is never an accessory: accessoryNameKeys() reads kind accessory only, and resolve() skips it.
            if ((string)($it['kind'] ?? '') === 'fee') {
                $period = is_string($it['period'] ?? null) ? trim($it['period']) : '';
                if (!in_array($period, ['once', 'month'], true)) continue;
                $item['kind']   = 'fee';
                $item['period'] = $period;
            }
            // 5.18.109 (root docs/80 §FW.3.3): a withheld product (Support Charges, FW-D2) keeps its own kind and no period, so
            // nothing that reads accessories, fees or the shop sees it; withheldNameKeys() lists its names for the withhold
            if ((string)($it['kind'] ?? '') === 'withheld') $item['kind'] = 'withheld';
            // 5.18.107 (root docs/76 §D.2): a kit's pairing for the connection quotation (ConnectionQuote) — its option
            // (standard | mini), the exact name of its mount and of its plan. Kept only on a kit marked with an option, so
            // every other item is the array it was.
            $opt = is_string($it['option'] ?? null) ? trim($it['option']) : '';
            if ($item['kind'] === 'kit' && in_array($opt, ['standard', 'mini'], true)) {
                $item['option'] = $opt;
                $item['mount']  = is_string($it['mount'] ?? null) ? trim($it['mount']) : '';
                $item['plan']   = is_string($it['plan'] ?? null) ? trim($it['plan']) : '';
                // 5.18.108 (root docs/77 §QF.4.2): the slugs of the fees this kit carries, in order (a list of strings)
                $item['fees']   = array_values(array_filter(array_map(function ($f): string {
                    return is_string($f) ? trim($f) : '';
                }, is_array($it['fees'] ?? null) ? $it['fees'] : []), 'strlen'));
            }
            $items[] = $item;
        }
        return ['version' => (int)($d['version'] ?? 0), 'items' => $items];
    }

    /** Exact-name key: trimmed, lower-cased, inner whitespace collapsed. */
    public static function nameKey(string $name): string
    {
        return mb_strtolower(trim((string)preg_replace('/\s+/u', ' ', $name)));
    }

    /**
     * The accessory names as keys, for the split of the assistant's list.
     * Kits are not accessories.
     *
     * @return array<string,true>
     */
    public static function accessoryNameKeys(string $pluginRoot): array
    {
        $out = [];
        foreach (self::load($pluginRoot)['items'] as $it) {
            if ($it['kind'] !== 'accessory') continue;
            foreach ($it['match'] as $m) $out[self::nameKey($m)] = true;
        }
        return $out;
    }

    /**
     * 5.18.108 (root docs/77 §QF.4.2): the fee items, slug => [slug, name, match, period]. Read-only.
     *
     * @return array<string,array{slug:string,name:string,match:string[],period:string}>
     */
    public static function feeItems(string $pluginRoot): array
    {
        $out = [];
        foreach (self::load($pluginRoot)['items'] as $it) {
            if ($it['kind'] !== 'fee') continue;
            $out[$it['slug']] = ['slug' => $it['slug'], 'name' => $it['name'], 'match' => $it['match'], 'period' => $it['period']];
        }
        return $out;
    }

    /**
     * 5.18.108 (root docs/77 §QF.4.2): every fee spelling as a key, nameKey => period ("once" | "month"). Read-only.
     *
     * @return array<string,string>
     */
    public static function feeNameKeys(string $pluginRoot): array
    {
        $out = [];
        foreach (self::feeItems($pluginRoot) as $f) {
            foreach ($f['match'] as $m) $out[self::nameKey($m)] = $f['period'];
        }
        return $out;
    }

    /**
     * 5.18.109 (root docs/80 §FW.3.3): every spelling of a withheld product as a key, nameKey => true — the one list
     * FeeProducts::withhold(), the public feed, the tools API, the hardware import and the staff reports read. Read-only.
     *
     * @return array<string,true>
     */
    public static function withheldNameKeys(string $pluginRoot): array
    {
        $out = [];
        foreach (self::load($pluginRoot)['items'] as $it) {
            if ($it['kind'] !== 'withheld') continue;
            foreach ($it['match'] as $m) $out[self::nameKey($m)] = true;
        }
        return $out;
    }

    /**
     * The catalogue slug for a uCRM product name, or ''. Used by the public
     * feed so the website can build the photo URL without holding a second
     * copy of the mapping.
     */
    public static function slugForName(string $pluginRoot, string $name): string
    {
        $k = self::nameKey($name);
        foreach (self::load($pluginRoot)['items'] as $it) {
            foreach ($it['match'] as $m) {
                if (self::nameKey($m) === $k) return $it['slug'];
            }
        }
        return '';
    }

    public static function bySlug(array $catalogue, string $slug): ?array
    {
        foreach ((array)($catalogue['items'] ?? []) as $it) {
            if (($it['slug'] ?? '') === $slug) return $it;
        }
        return null;
    }

    /**
     * Marry the content to the live uCRM products.
     *
     * @param array $catalogue    load() result
     * @param array $ucrmProducts rows with at least name and price (uCRM rows,
     *                            PublicPriceFeed hardware rows, or DishNetTools
     *                            hardware rows all fit)
     * @return array{items:array<int,array>, missing:array<int,string>}
     *         items: catalogue entries with 'price', 'ucrm_name' and 'ucrm_id'
     *         added, in catalogue order; missing: catalogue names with no
     *         uCRM product, which the shop therefore does not show.
     */
    public static function resolve(array $catalogue, array $ucrmProducts): array
    {
        $byKey = [];
        foreach ($ucrmProducts as $p) {
            if (!is_array($p)) continue;
            $name = trim((string)($p['name'] ?? ''));
            if ($name === '' || !isset($p['price']) || $p['price'] === null || !is_numeric($p['price'])) continue;
            $k = self::nameKey($name);
            if (!isset($byKey[$k])) $byKey[$k] = ['name' => $name, 'price' => (float)$p['price'], 'id' => (int)($p['id'] ?? 0)];
        }
        $items = []; $missing = [];
        foreach ((array)($catalogue['items'] ?? []) as $it) {
            // 5.18.108 (root docs/77 §QF.4.6): a fee is not a shop item — neither shown nor counted as missing
            if (($it['kind'] ?? '') === 'fee') continue;
            if (($it['kind'] ?? '') === 'withheld') continue;   // 5.18.109 (root docs/80 §FW.3.3): nor is a withheld product
            $hit = null;
            foreach ($it['match'] as $m) {
                $k = self::nameKey($m);
                if (isset($byKey[$k])) { $hit = $byKey[$k]; break; }
            }
            if ($hit === null) { $missing[] = $it['name']; continue; }
            $items[] = $it + ['price' => $hit['price'], 'ucrm_name' => $hit['name'], 'ucrm_id' => $hit['id']];
        }
        return ['items' => $items, 'missing' => $missing];
    }
}
