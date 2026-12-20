<?php
declare(strict_types=1);

require_once __DIR__ . '/StaffJobsGate.php';
require_once __DIR__ . '/ShopCatalogue.php';
require_once __DIR__ . '/currency.php';
// 5.18.108 (root docs/77 §QF.3): the full layout reads the fee entries (FeeProducts), the shared tax line and the payment lines
require_once __DIR__ . '/FeeProducts.php';
require_once __DIR__ . '/QuoteTaxLine.php';
require_once __DIR__ . '/PaymentOptions.php';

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
    // 5.18.109 (root docs/80 §FW.3.2, FW-O7): Part FW's sentence, the same bytes as KitTaxNote::DEFAULT_NOTE
    public const DEFAULT_TAX_LINE  = 'Kit prices are inclusive of all taxes. Each kit also has a one-time Regulatory Fee, paid on top of the kit price.';
    /** 5.18.109 (root docs/80 §FW.3.2): the one earlier DEFAULT_TAX_LINE (92 bytes, afa4b4c70f61); read only by FollowUpPolicy. */
    public const LEGACY_TAX_LINE   = 'Kit prices include all taxes — URA taxes and the UCC registration fee are already in them.';
    public const DEFAULT_CLOSING   = 'Which option suits you better?';

    /** §D.4 step 5: a refusal at reply time on WhatsApp ends the reply with this, and the turn escalates. */
    public const COLLEAGUE_LINE = 'A colleague will send you the full quotation shortly.';
    /** §D.4: the website's own line — the widget cannot receive a colleague's message, so it points to WhatsApp. */
    public const WEB_LINE = 'Message us on WhatsApp and a colleague will send you the full quotation.';

    // 5.18.108 (root docs/77 §QF.3.3, §QF.3.7): the full layout's fixed texts — code constants, never settings. None holds a
    // figure or an escalation word; the YES check (§QF.6.4) depends on the closing's exact form.
    /** The payment lead-in: payment follows the official quotation, whose number is the payment reference. */
    public const PAY_LEAD = 'How to pay, once your quotation is confirmed:';
    /** The WhatsApp closing. */
    public const YES_CLOSING = '✅ Reply *YES 1* for Option 1 or *YES 2* for Option 2 to proceed.';
    /** The website's closing: the widget cannot receive a colleague's message, and nothing there handles a YES. */
    public const WEB_CLOSING = 'To go ahead, message us on WhatsApp and a colleague will prepare your quotation.';
    /** The two surfaces build() is told of: the default, and the website chat. */
    public const SURFACES = ['whatsapp', 'web'];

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
    public static function build(array $rows, array $config, $store, ?string $dataDir, string $pluginRoot, string $surface = 'whatsapp'): array   // 5.18.108 (root docs/77 §QF.3.1)
    {
        $no = static function (string $why): array {
            return ['ok' => false, 'reason' => $why, 'options' => [], 'text' => '', 'figures' => []];
        };
        // 5.18.108 (root docs/77 §QF.3.6, §QF.3.8): a fee refusal is a refusal of the same shape with its fixed code beside the
        // reason ('fee'); the reason names a product or a switch, never a price. The two switches decide the layout:
        //   full on, fees off  → refused ("fee products are not enabled"), never the 5.18.107 layout;
        //   fees on, full off  → refused: the 5.18.107 totals leave the Regulatory Fee out while the prompt's FEES list says
        //                        it belongs in the total, so the two are never live together;
        //   both on            → the full layout; both off → 5.18.107's, byte for byte.
        $feeNo = static function (string $code, string $why) use ($no): array {
            $r = $no($why);
            $r['fee'] = $code;
            return $r;
        };
        try {
            $full = FeeProducts::fullOn($config, $dataDir);
            $feesOn = FeeProducts::on($config, $dataDir);
            if ($full && !$feesOn) return $feeNo('fees_off', 'fee products are not enabled');
            if ($feesOn && !$full) return $feeNo('full_off', 'fee products are enabled; the full layout is off');
            if (!in_array($surface, self::SURFACES, true)) $surface = 'whatsapp';
            $feeItems = $full ? ShopCatalogue::feeItems($pluginRoot) : [];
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
            if (is_string($install)) {
                // 5.18.108 (root docs/77 §QF.3.6, §QF.13.4 R-1): under the full layout the split has taken every fee row out of
                // hardware, so an installation record naming a fee's row, or one of a fee the split found twice, reads as
                // missing here. That is a fee refusal (same_row, duplicate), never the plain one that falls back to the
                // model's own price list.
                if ($full) foreach ((array)($rows['fees'] ?? []) as $fe) {   // 5.18.108 (root docs/77 §QF.13.4 R-1)
                    if (!is_array($fe)) continue;
                    $fn = (string)($fe['name'] ?? '');
                    if (isset($fe['id']) && (int)$fe['id'] === (int)$inst['id']) return $feeNo('same_row', "the fee {$fn} and the installation are one row");
                    if (($fe['status'] ?? '') === 'duplicate') return $feeNo('duplicate', "the fee {$fn} matches " . (int)($fe['count'] ?? 0) . ' rows');
                }
                return $no($install);
            }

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
                // 5.18.108 (root docs/77 §QF.3.2, §QF.3.6): the full layout — this kit's fees, from the split's entries (never
                // raw rows), each refused by its status; One-time = kit + installation + every one-time fee + mount; Monthly
                // = plan + every monthly fee; First month = Monthly; Total = One-time + Monthly. All in code.
                if ($full) {
                    $f = self::kitFees($e, $rows['fees'] ?? null, $feeItems, [$kit, $install, $mount]);
                    if (isset($f['fee'])) return $feeNo($f['fee'], $f['reason']);
                    $oneTimeAll = $kit['price'] + $install['price'] + $f['once_sum'] + $mount['price'];
                    $monthly = $plan['price'] + $f['month_sum'];
                    $options[] = ['option' => $opt, 'layout' => 'full', 'kit' => $kit, 'install' => $install, 'mount' => $mount,
                                  'plan' => $plan, 'fees_once' => $f['once'], 'fees_month' => $f['month'],
                                  'one_time' => $oneTimeAll, 'monthly' => $monthly, 'total' => $oneTimeAll + $monthly];
                    continue;
                }
                $oneTime = $kit['price'] + $install['price'] + $mount['price'];
                $options[] = ['option' => $opt, 'kit' => $kit, 'install' => $install, 'mount' => $mount, 'plan' => $plan,
                              'one_time' => $oneTime, 'with_first_month' => $oneTime + $plan['price']];
            }
            // 5.18.108 (root docs/77 §QF.3.1): the surface reaches render(); the website variant has no payment lines and no YES
            return ['ok' => true, 'reason' => '', 'options' => $options, 'text' => self::render($options, $config, $surface),
                    'figures' => self::figures($options)];
        } catch (\Throwable $e) {
            return $no('the quotation could not be built (' . get_class($e) . ')');
        }
    }

    /** The block (§D.3): Uganda wording; currency and digits as webhook.php's quotation message prints them. */
    public static function render(array $options, array $config, string $surface = 'whatsapp'): string
    {
        // 5.18.108 (root docs/77 §QF.3): options build() marked full get the full layout; every other set is 5.18.107's below
        if ($options !== [] && (string)($options[0]['layout'] ?? '') === 'full') return self::renderFull($options, $config, $surface);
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
        $tail[] = self::taxLine($config);   // 5.18.109 (root docs/80 §FW.3.2): one rule, which KitTaxNote reads too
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
            // 5.18.108 (root docs/77 §QF.3.5): the full layout's three figures — One-time, Monthly (= First month) and Total —
            // read from the option's own layout mark, never from a config; 5.18.107's options carry no mark
            $fk = (string)($o['layout'] ?? '') === 'full' ? ['one_time', 'monthly', 'total'] : ['one_time', 'with_first_month'];
            foreach ($fk as $k) {
                $s = number_format((float)$o[$k], 0, '.', '');
                if (!in_array($s, $out, true)) $out[] = $s;
            }
        }
        return $out;
    }

    /**
     * 5.18.108 (root docs/77 §QF.3.2, §QF.3.3, §QF.3.7): the full layout — per option the staff summary's lines and labels in
     * its order (kit, plan, installation, the one-time fees, mount, the monthly fees), "per month" on the monthly lines, then
     * One-time, First month (then … per month) and Total; after both options, once: transport (as 5.18.107), the staff
     * summary's tax line (QuoteTaxLine::TEXT), and on WhatsApp the payment lead-in, the payment lines byte for byte as the
     * staff summary prints them, and the YES closing; on the website its own closing instead of all three.
     * connection_quote_tax_line and connection_quote_closing are not read here.
     */
    public static function renderFull(array $options, array $config, string $surface = 'whatsapp'): string
    {
        $cur = dn_code($config);
        $m = static function (float $v) use ($cur): string { return $cur . ' ' . number_format($v, 0); };
        $parts = [];
        foreach ($options as $i => $o) {
            $l = ['*Option ' . ($i + 1) . ': ' . $o['kit']['name'] . ' with ' . $o['plan']['name'] . '*'];
            $l[] = '📦 ' . $o['kit']['name'] . ' — ' . $m($o['kit']['price']);
            $l[] = '📦 ' . $o['plan']['name'] . ' — ' . $m($o['plan']['price']) . ' per month';
            $l[] = '📦 ' . $o['install']['name'] . ' — ' . $m($o['install']['price']);
            foreach ((array)($o['fees_once'] ?? []) as $f) $l[] = '📦 ' . $f['name'] . ' — ' . $m($f['price']);
            $l[] = '📦 ' . $o['mount']['name'] . ' — ' . $m($o['mount']['price']);
            foreach ((array)($o['fees_month'] ?? []) as $f) $l[] = '📦 ' . $f['name'] . ' — ' . $m($f['price']) . ' per month';
            $l[] = '💰 One-time: ' . $m($o['one_time']);
            $l[] = '💰 First month: ' . $m($o['monthly']) . ' (then ' . $m($o['monthly']) . ' per month)';
            $l[] = '🏷️ *Total: ' . $m($o['total']) . '*';
            $parts[] = implode("\n", $l);
        }
        $tail = [];
        $transport = self::transport($config);
        if ($transport !== '') $tail[] = $transport;
        $tail[] = '✅ ' . QuoteTaxLine::TEXT;
        $text = implode("\n\n", $parts) . "\n\n" . implode("\n", $tail);
        if ($surface === 'web') return $text . "\n\n" . self::WEB_CLOSING;
        return $text . "\n\n" . self::PAY_LEAD . "\n" . rtrim(PaymentOptions::quoteLines($config), "\n") . "\n" . self::YES_CLOSING;
    }

    /**
     * 5.18.108 (root docs/77 §QF.3.6): the kit's fees from the split's entries, in the order of its `fees` list — or a fee
     * refusal [fee => code, reason]. Codes: unread (no entries this turn), unknown (a slug the catalogue does not define, or
     * no period), missing, duplicate, unpriced, unfit, same_row (the fee row is the kit, the installation or the mount).
     *
     * @param array $kitEntry the catalogue's kit item (its `fees` slugs)
     * @param mixed $entries  the split's `fees` list (FeeProducts::split)
     * @param array $feeItems ShopCatalogue::feeItems()
     * @param array $others   the kit, installation and mount rows, for the same-row refusal
     * @return array{once:array,month:array,once_sum:float,month_sum:float}|array{fee:string,reason:string}
     */
    private static function kitFees(array $kitEntry, $entries, array $feeItems, array $others): array
    {
        if (!is_array($entries)) return ['fee' => 'unread', 'reason' => 'the fee products were not read this turn'];
        $bySlug = [];
        foreach ($entries as $en) if (is_array($en) && is_string($en['slug'] ?? null)) $bySlug[$en['slug']] = $en;
        $out = ['once' => [], 'month' => [], 'once_sum' => 0.0, 'month_sum' => 0.0];
        foreach ((array)($kitEntry['fees'] ?? []) as $slug) {
            $item = $feeItems[$slug] ?? null;
            $en = $bySlug[$slug] ?? null;
            if ($item === null || $en === null || !in_array((string)($item['period'] ?? ''), ['once', 'month'], true)) {
                return ['fee' => 'unknown', 'reason' => 'the ' . (string)($kitEntry['option'] ?? '') . ' entry names an unknown fee'];
            }
            $name = (string)$item['name'];
            $st = (string)($en['status'] ?? '');
            if ($st === 'missing') return ['fee' => 'missing', 'reason' => "the fee {$name} is not in the catalogue"];
            if ($st === 'duplicate') return ['fee' => 'duplicate', 'reason' => "the fee {$name} matches " . (int)($en['count'] ?? 0) . ' rows'];
            if ($st === 'unpriced') return ['fee' => 'unpriced', 'reason' => "no usable price for {$name}"];
            if ($st === 'unfit') {
                return ['fee' => 'unfit', 'reason' => "the fee {$name} is not set up as the staff forms require (" . (string)($en['why'] ?? '') . ')'];
            }
            $price = FeeProducts::wholePrice($en['price'] ?? null);
            $id = is_int($en['id'] ?? null) ? $en['id'] : null;
            if ($st !== 'ok' || $price === null || $id === null) return ['fee' => 'unpriced', 'reason' => "no usable price for {$name}"];
            foreach ($others as $r) {
                if (($r['id'] ?? null) === $id) return ['fee' => 'same_row', 'reason' => "the fee {$name} and {$r['name']} are one row"];
            }
            $row = ['slug' => $slug, 'id' => $id, 'name' => $name, 'price' => $price];
            if ($item['period'] === 'once') { $out['once'][] = $row; $out['once_sum'] += $price; }
            else { $out['month'][] = $row; $out['month_sum'] += $price; }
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

    /**
     * 5.18.109 (root docs/80 §FW.3.2): the tax line 5.18.107's block prints — connection_quote_tax_line trimmed, or
     * DEFAULT_TAX_LINE when unset or blank; never ''. KitTaxNote::apply reads the same line to hold its note back.
     */
    public static function taxLine(array $config): string
    {
        return self::text($config, 'connection_quote_tax_line', self::DEFAULT_TAX_LINE);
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
