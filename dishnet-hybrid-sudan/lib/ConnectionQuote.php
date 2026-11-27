<?php
declare(strict_types=1);

require_once __DIR__ . '/StaffJobsGate.php';
require_once __DIR__ . '/ShopCatalogue.php';
require_once __DIR__ . '/currency.php';

/**
 * ConnectionQuote — 5.18.107 (root docs/76 §D), Part Q, Uganda: the two-option connection quotation, built in code from
 * the uCRM catalogue. The model never types a figure of it: it writes <<QUOTATION>>, and the worker (and the website
 * chat) put this block after the model's own text, as PlanFenceGuard and KitTaxNote put operator text after it.
 *
 *   on()          Uganda (StaffJobsGate, with the data directory) and connection_quote_enabled (1, true, on, yes).
 *   sells()       the selling predicate, ONE helper (5.18.108's Part N shares it, docs/77 §G.2): the sales channel, or
 *                 ai_sales_on_all_numbers.
 *   offerable()   on(), ai_hardware_expert on (accessories reach the context only then) and sells(). The caller adds
 *                 Part K's condition (WhatsApp only) and build()'s answer: the offer flag is all of them (§D.4).
 *   build()       both options, from the raw getProducts rows this turn kept (they still carry ids), or a refusal with
 *                 its reason. All figures are taken from the rows; none is typed here.
 *   installId()   the installation's product id (O16): in direct mode the uCRM catalogue's install record in force
 *                 (UcrmCatalogue::installProductId(), the record Send Quotation and the KYC form use); otherwise 5.18.102's
 *                 UcrmQuoteLinks install link judged ok for the same organization, as UcrmQuoteLines::installLine() reads
 *                 it. Both under QuoteOrganization::setting()'s gate. There is no name fallback.
 *
 * Pairing (§D.2): assets/shop/catalogue.json's two kit entries carry "option" (standard | mini), "mount" (the exact
 * accessory name of its pivot mount) and "plan" (the exact service-plan name). Exactly one row must match each item it
 * prices — the kit across every spelling of its match list in the hardware rows, the mount in the accessory rows, the
 * plan among the active service plans, the installation by id in the hardware rows; zero, or two or more, is a refusal.
 * Never ShopCatalogue::resolve()'s first-wins lookup. Any missing or unpriced item, the mount included, is a refusal: a
 * total that left the mount out would read as the whole cost of getting connected.
 *
 * Reads only: nothing here writes, sends or logs; a reason names products, never a price or a phone. PHP 7.4.
 */
final class ConnectionQuote
{
    /** The recorded order (O11 (a)): both options in full, Standard first. */
    public const OPTIONS = ['standard', 'mini'];

    public const DEFAULT_TRANSPORT = 'Transport is charged extra.';
    public const DEFAULT_TAX_LINE  = 'Kit prices include all taxes — URA taxes and the UCC registration fee are already in them.';
    public const DEFAULT_CLOSING   = 'Which option suits you better?';

    /** §D.4 step 5: a refusal at reply time on WhatsApp ends the reply with this, and the turn escalates. */
    public const COLLEAGUE_LINE = 'A colleague will send you the full quotation shortly.';
    /** §D.4: the website's own line — the widget cannot receive a colleague's message, so it points to WhatsApp. */
    public const WEB_LINE = 'Message us on WhatsApp and a colleague will send you the full quotation.';

    private function __construct() {}

    // ── the switch ─────────────────────────────────────────────────────────────────────────────────────────────────

    /** Uganda and connection_quote_enabled (1, true, on, yes). */
    public static function on(array $config, ?string $dataDir): bool
    {
        if (!self::truthy($config['connection_quote_enabled'] ?? null)) return false;
        try {
            return StaffJobsGate::applies($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null);
        } catch (\Throwable $e) {
            return false;
        }
    }

    /** The selling predicate (§D.4): the sales channel, or every number with ai_sales_on_all_numbers. */
    public static function sells(array $config, string $channel): bool
    {
        return $channel === 'sales' || self::truthy($config['ai_sales_on_all_numbers'] ?? null);
    }

    /** on(), ai_hardware_expert on, and the number sells. Part K's condition and build() are the caller's to add. */
    public static function offerable(array $config, ?string $dataDir, string $channel): bool
    {
        return self::on($config, $dataDir)
            && self::truthy($config['ai_hardware_expert'] ?? null)
            && self::sells($config, $channel);
    }

    // ── the installation (O16) ─────────────────────────────────────────────────────────────────────────────────────

    /**
     * The installation's product id, by record — never by name.
     *
     * @return array{id:?int, source:string, reason:string}  source: direct | link
     */
    public static function installId($store, array $config, ?string $dataDir): array
    {
        try {
            if (!class_exists('QuoteOrganization')) require_once __DIR__ . '/QuoteOrganization.php';
            if (!class_exists('UcrmCatalogue')) require_once __DIR__ . '/UcrmCatalogue.php';
            // the link judge loads through its resolver, as every caller does (5.18.102 D14, F-6): UcrmQuoteLines.php
            // loads QuoteOrganization.php before UcrmQuoteLinks.php
            if (!class_exists('UcrmQuoteLines')) require_once __DIR__ . '/UcrmQuoteLines.php';
            $setting = QuoteOrganization::setting($config, ($dataDir !== null && $dataDir !== '') ? $dataDir : null);
            $cat = UcrmCatalogue::fromStore($store, $setting);
            if ($cat->direct()) {
                $id = $cat->installProductId();
                return ($id !== null && $id > 0)
                    ? ['id' => $id, 'source' => 'direct', 'reason' => '']
                    : ['id' => null, 'source' => 'direct', 'reason' => 'no installation record in force in the uCRM catalogue'];
            }
            $org = $setting['id'] ?? null;
            $j = UcrmQuoteLinks::fromStore($store, $setting)->judge('install', null, is_int($org) ? $org : null);
            $pid = (int)($j['record']['product_id'] ?? 0);
            if ($j['state'] === 'ok' && $pid > 0) return ['id' => $pid, 'source' => 'link', 'reason' => ''];
            return ['id' => null, 'source' => 'link', 'reason' => 'the installation link is not usable (' . (string)$j['state'] . ')'];
        } catch (\Throwable $e) {
            return ['id' => null, 'source' => '', 'reason' => 'the installation record could not be read (' . get_class($e) . ')'];
        }
    }

    // ── the builder (§D.2, §D.3) ───────────────────────────────────────────────────────────────────────────────────

    /**
     * Both options from this turn's kept rows, or a refusal.
     *
     * @param array $rows  the raw getProducts data the turn kept, as salesCatalogue() returns it: products (the active
     *                     service plans), hardware and accessories, each row with its id, name and price
     * @return array{ok:bool, reason:string, options:array, text:string, figures:string[]}
     *         figures: every one-time sum and every total with the first month the block prints (the guard's list, §D.6)
     */
    public static function build(array $rows, array $config, $store, ?string $dataDir, string $pluginRoot): array
    {
        $no = static function (string $why): array {
            return ['ok' => false, 'reason' => $why, 'options' => [], 'text' => '', 'figures' => []];
        };
        try {
            $entries = [];
            foreach (ShopCatalogue::load($pluginRoot)['items'] as $it) {
                $opt = (string)($it['option'] ?? '');
                if ($it['kind'] !== 'kit' || !in_array($opt, self::OPTIONS, true)) continue;
                if (isset($entries[$opt])) return $no("two catalogue entries are marked option {$opt}");
                $entries[$opt] = $it;
            }
            $hardware = self::priceRows($rows['hardware'] ?? null);
            $accessories = self::priceRows($rows['accessories'] ?? null);
            $plans = self::priceRows($rows['products'] ?? null, true);   // 5.18.107 (root docs/76 §D.2; review R3): with each plan's period

            $inst = self::installId($store, $config, $dataDir);
            if ($inst['id'] === null) return $no($inst['reason']);
            $install = self::exactlyOne(array_values(array_filter($hardware,
                static function (array $r) use ($inst): bool { return $r['id'] === $inst['id']; })), 'the installation');
            if (is_string($install)) return $no($install);

            $options = [];
            foreach (self::OPTIONS as $opt) {
                $e = $entries[$opt] ?? null;
                if ($e === null) return $no("no catalogue entry is marked option {$opt}");
                $mountName = trim((string)($e['mount'] ?? ''));
                $planName  = trim((string)($e['plan'] ?? ''));
                if ($mountName === '' || $planName === '') return $no("the {$opt} entry names no mount or no plan");
                $keys = [];
                foreach ($e['match'] as $m) $keys[ShopCatalogue::nameKey($m)] = true;
                $kit = self::exactlyOne(self::byKeys($hardware, $keys), 'the ' . $e['name']);
                $mount = self::exactlyOne(self::byKeys($accessories, [ShopCatalogue::nameKey($mountName) => true]), 'the mount ' . $mountName);
                $plan = self::exactlyOne(self::byKeys($plans, [ShopCatalogue::nameKey($planName) => true]), 'the plan ' . $planName);
                foreach ([$kit, $mount, $plan] as $hit) if (is_string($hit)) return $no($hit);
                if ($kit['id'] === $install['id']) return $no('the ' . $e['name'] . ' and the installation are one row');
                foreach ([$kit, $install, $mount, $plan] as $r) {
                    if ($r['price'] === null) return $no('no usable price for ' . $r['name']);
                }
                // 5.18.107 (root docs/76 §D.2; review R3): the block prints the plan's price as a monthly one, so a plan whose
                // price is not for one month (uCRM's shortest enabled period is longer, or none is named) is a refusal, as
                // UcrmQuoteLines::monthPrice refuses it for the staff forms. The reason names the plan, never a price.
                if (($plan['period'] ?? null) !== 1) return $no('no monthly price for ' . $plan['name']);
                $oneTime = $kit['price'] + $install['price'] + $mount['price'];
                $options[] = ['option' => $opt, 'kit' => $kit, 'install' => $install, 'mount' => $mount, 'plan' => $plan,
                              'one_time' => $oneTime, 'with_first_month' => $oneTime + $plan['price']];
            }
            return ['ok' => true, 'reason' => '', 'options' => $options, 'text' => self::render($options, $config),
                    'figures' => self::figures($options)];
        } catch (\Throwable $e) {
            return $no('the quotation could not be built (' . get_class($e) . ')');
        }
    }

    /** The block (§D.3): Uganda wording; currency and digits as webhook.php's quotation message prints them. */
    public static function render(array $options, array $config): string
    {
        $cur = dn_code($config);
        $m = static function (float $v) use ($cur): string { return $cur . ' ' . number_format($v, 0); };
        $parts = [];
        foreach ($options as $i => $o) {
            $parts[] = '*Option ' . ($i + 1) . ': ' . $o['kit']['name'] . ' with ' . $o['plan']['name'] . "*\n"
                . '- ' . $o['kit']['name'] . ' — ' . $m($o['kit']['price']) . "\n"
                . '- ' . $o['install']['name'] . ' — ' . $m($o['install']['price']) . "\n"
                . '- ' . $o['mount']['name'] . ' — ' . $m($o['mount']['price']) . "\n"
                . '*TOTAL TO GET CONNECTED WITH INSTALLATION: ' . $m($o['one_time']) . "*\n"
                . 'First month: ' . $m($o['plan']['price']) . ", then the same price per month\n"
                . '*TOTAL WITH THE FIRST MONTH: ' . $m($o['with_first_month']) . '*';
        }
        $tail = [];
        $transport = self::transport($config);
        if ($transport !== '') $tail[] = $transport;
        $tail[] = self::text($config, 'connection_quote_tax_line', self::DEFAULT_TAX_LINE);
        $tail[] = self::text($config, 'connection_quote_closing', self::DEFAULT_CLOSING);
        return implode("\n\n", $parts) . "\n\n" . implode("\n", $tail);
    }

    /**
     * The guard's list (§D.6): the one-time sums and the totals with the first month, as plain whole numbers — the form
     * AiReplyWorker::permittedAmounts() lists prices in. Nothing else of the block is added.
     *
     * @return string[]
     */
    public static function figures(array $options): array
    {
        $out = [];
        foreach ($options as $o) {
            foreach (['one_time', 'with_first_month'] as $k) {
                $s = number_format((float)$o[$k], 0, '.', '');
                if (!in_array($s, $out, true)) $out[] = $s;
            }
        }
        return $out;
    }

    /**
     * connection_quote_transport (§D.7): unset or blank is the default — tools/set_config.php's --clear stores '' and
     * promises "back to the default" — and "omit" leaves the line out, the convention of the ai_fact_* texts.
     */
    public static function transport(array $config): string
    {
        $v = is_scalar($config['connection_quote_transport'] ?? null) ? trim((string)$config['connection_quote_transport']) : '';
        if ($v === '') return self::DEFAULT_TRANSPORT;
        return strtolower($v) === 'omit' ? '' : $v;
    }

    // ── helpers ────────────────────────────────────────────────────────────────────────────────────────────────────

    private static function text(array $config, string $key, string $default): string
    {
        $v = is_scalar($config[$key] ?? null) ? trim((string)$config[$key]) : '';
        return $v === '' ? $default : $v;
    }

    /**
     * Rows reduced to id, name and price. A price that is missing, not a number, not above zero or not a whole number
     * reads as none: an item without a usable price is a refusal, and a whole number keeps every printed sum exact.
     * 5.18.107 (root docs/76 §D.2; review R3): with $period, each row also keeps its period in months
     * (DishNetTools::mapServicePlan's period_months: an int, a digit string or a whole-number float; null otherwise) — the
     * plans only.
     *
     * @return array<int,array{id:?int,name:string,price:?float}>
     */
    private static function priceRows($list, bool $period = false): array
    {
        $out = [];
        if (!is_array($list)) return $out;
        foreach ($list as $r) {
            if (!is_array($r)) continue;
            $name = is_scalar($r['name'] ?? null) ? trim((string)$r['name']) : '';
            if ($name === '') continue;
            $id = (is_int($r['id'] ?? null) || (is_string($r['id'] ?? null) && ctype_digit($r['id']))) ? (int)$r['id'] : null;
            $p = $r['price'] ?? null;
            $price = (is_int($p) || is_float($p) || (is_string($p) && is_numeric($p))) ? (float)$p : null;
            if ($price !== null && ($price <= 0 || abs($price - round($price)) > 0.000001)) $price = null;
            $row = ['id' => $id, 'name' => $name, 'price' => $price];
            if ($period) {   // 5.18.107 (root docs/76 §D.2; review R3)
                $pm = $r['period_months'] ?? null;
                $row['period'] = (is_int($pm) || (is_string($pm) && ctype_digit($pm)) || (is_float($pm) && floor($pm) === $pm)) ? (int)$pm : null;
            }
            $out[] = $row;
        }
        return $out;
    }

    /** @param array<string,true> $keys */
    private static function byKeys(array $rows, array $keys): array
    {
        return array_values(array_filter($rows, static function (array $r) use ($keys): bool {
            return isset($keys[ShopCatalogue::nameKey($r['name'])]);
        }));
    }

    /** @return array|string the one row, or the refusal's reason */
    private static function exactlyOne(array $hits, string $what)
    {
        if (count($hits) === 1) return $hits[0];
        return count($hits) === 0 ? "{$what} is not in the catalogue" : "{$what} matches " . count($hits) . ' rows';
    }

    private static function truthy($v): bool
    {
        return filter_var(is_scalar($v) ? (string)$v : '', FILTER_VALIDATE_BOOLEAN);
    }
}
