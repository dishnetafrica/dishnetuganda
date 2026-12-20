<?php
declare(strict_types=1);
/**
 * test_balance_sign.php — 5.18.109 (root docs/82 §AC.16, F-AC1): which way round uCRM's accountBalance is, read by
 * one rule, lib/BalanceSign.php, in every place that turns it into words, flags or colours; and (F-AC11) a balance that
 * was not read is UNKNOWN, never "clear".
 *
 * On this business's uCRM a NEGATIVE accountBalance is what the customer owes and a positive one is a credit in their
 * favour: on 26 Sep 2026 a client with one unpaid invoice and no payment read a negative balance equal to that invoice,
 * and accountOutstanding the same amount, positive (root docs/37 §B and §I). Eight readers had it the other way round,
 * and a failed uCRM read was shown as "clear" to staff and, on the older auto-reply, to customers.
 *
 *    1. the rule: owes, in credit and clear on both sides of zero, the two amounts, and UNKNOWN for a balance not read
 *    2. every reader, for a client who owes (balance negative), one in credit (positive), one clear (zero), one whose
 *       uCRM read failed and one whose answer carried no balance: DishNetTools::getAccount(), from a uCRM that answers
 *       from memory; the prompt's ACCOUNT block, fed getAccount()'s own answer as the worker feeds it; get_my_balance,
 *       through the production gateway (UcrmCustomerDataGateway over UcrmGatewayHost); the older WhatsApp path's fixed
 *       answer, lookupCrmClient() then balanceAnswer(), each the plugin's own, over a local index whose rows carry a
 *       stale 'bal' that must never be read; that path's whole turn, through handleAccountsChannel(), from the states
 *       new, bot_replied and accounts_menu_sent — a balance that could not be read hands the conversation to the
 *       accounts team as "4" does from the menu, except that it files no field-engineer job and sends him no WhatsApp
 *       (both counted, on a fake uCRM of the turns' own and a fictitious engineer); the Inbox API's wa_crm_client_info and the support app's
 *       wa_customer_360, each handler run from its own source; what the Inbox header (its figure included), the support
 *       app's CRM bar and its 360 sheet draw for each state; the collect-payment screen's rows (the page's own PHP block,
 *       an LTE subscriber among them, and the client_search_index API, each run from its own source) and what its
 *       search list, its chosen card and its credit-note search draw; and ShadowCompare's verdicts, which must be
 *       5.18.108's for every pair of values
 *    3. each reader loads BalanceSign itself: run in a process of its own that loaded nothing first, it still reads the
 *       client who owes as owing, with the class taken from lib/BalanceSign.php
 *    4. one rule: no reader carries the threshold or compares the balance itself — not directly, not through
 *       parseFloat(), Number() or any other call, and not through a variable given the balance — and every page draws
 *       the server's state; the detector's own cases come first, so that what it does and does not flag is shown
 *    5. weakened copies, each caught by a case of its own that is not "the probe ran every reader to its end" — the
 *       old sign put back in each reader, a second copy of the rule, a failed read taken for 0 in each reader, an
 *       unknown state drawn as clear on each page, each reader's own load of BalanceSign deleted or misdirected, the
 *       hand-over to the accounts team undone, the unread hand-over filing the field-engineer job (its false dropped, or
 *       alertStaff()'s guard), the escalation line dropped, a balance compared through a call or a variable of its own, and the
 *       shared rule turned round, which must be caught in EVERY reader, or that reader is not reading the shared rule.
 *       A copy may stop the probe (a failed require: an Error on PHP 8, a fatal error on 7.4) only where it says it
 *       does, and is then caught only by a case that does not hang on the probe. The judge's own cases come first
 *
 * Sections 1 and 2 are computed by a probe (--probe <tree>) in a process of its own over a plugin tree, so a weakened
 * copy is judged by the very same cases; section 3 by nine more (--probe-load <tree> <reader>), one per reader. The
 * pages' scripts are read, not run: this suite has no browser. The older WhatsApp path's reply waits 5 to 15 seconds
 * before it is sent (sleep()), so the probe's process runs with sleep() disabled (-d disable_functions=sleep) and, on
 * PHP 8, a sleep() of its own that returns at once; nothing else in the turn is changed. Every client, name, phone
 * number and amount here is fictitious; nothing leaves the machine. `--no-mutants` skips 5. PHP 7.4 compatible.
 */

/** The fictitious clients, with uCRM's accountBalance as it stands (null: the read gives none). */
const BS_CLIENTS = [
    'owing'   => ['id' => 7,  'first' => 'Test', 'last' => 'Owing',   'balance' => -1234.5, 'read' => 'ok',         'phone' => '+256700000107'],
    'credit'  => ['id' => 9,  'first' => 'Test', 'last' => 'Credit',  'balance' => 678.25,  'read' => 'ok',         'phone' => '+256700000109'],
    'clear'   => ['id' => 11, 'first' => 'Test', 'last' => 'Clear',   'balance' => 0.0,     'read' => 'ok',         'phone' => '+256700000111'],
    'failed'  => ['id' => 13, 'first' => 'Test', 'last' => 'Failed',  'balance' => null,    'read' => 'fails',      'phone' => '+256700000113'],
    'missing' => ['id' => 15, 'first' => 'Test', 'last' => 'Missing', 'balance' => null,    'read' => 'no_balance', 'phone' => '+256700000115'],
];
const BS_WHO = [
    'owing'   => 'the client who owes (balance -1234.5)',
    'credit'  => 'the client in credit (balance 678.25)',
    'clear'   => 'the clear client (balance 0)',
    'failed'  => 'the client whose uCRM read failed',
    'missing' => 'the client whose uCRM answer carried no balance',
];
/**
 * The 'bal' each client's row in the local client index carries, as the real index does: stale, and contradicted by the
 * live record — the opposite sign, and 0 (which would read clear) for the two whose balance uCRM does not give. A reader
 * that fell back to it would be caught.
 */
const BS_INDEX_BAL = ['owing' => 1234.5, 'credit' => -678.25, 'clear' => -99.0, 'failed' => 0.0, 'missing' => 0.0];
/** What the server-side readers must give, per client. getAccount null: no answer at all (the read failed). */
const BS_WANT = [
    'owing'   => ['getAccount' => ['owes' => true,  'in_credit' => false, 'balance_state' => 'owes',      'balance' => -1234.5],
                  'block' => '- Balance: 1,234.50 OWED by the customer', 'gmb' => ['state' => 'owed', 'amount' => -1234.5],
                  'api' => 'owes', 'api_balance' => -1234.5],
    'credit'  => ['getAccount' => ['owes' => false, 'in_credit' => true,  'balance_state' => 'in_credit', 'balance' => 678.25],
                  'block' => '- Balance: 678.25 in CREDIT', 'gmb' => ['state' => 'credit', 'amount' => 678.25],
                  'api' => 'in_credit', 'api_balance' => 678.25],
    'clear'   => ['getAccount' => ['owes' => false, 'in_credit' => false, 'balance_state' => 'clear',     'balance' => 0.0],
                  'block' => '- Balance: 0.00 — nothing owed', 'gmb' => ['state' => 'clear', 'amount' => 0.0],
                  'api' => 'clear', 'api_balance' => 0.0],
    'failed'  => ['getAccount' => null,
                  'block' => '', 'gmb' => null,
                  'api' => 'unknown', 'api_balance' => 0.0],
    'missing' => ['getAccount' => ['owes' => false, 'in_credit' => false, 'balance_state' => 'unknown',   'balance' => 0.0],
                  'block' => '- Balance: not available — it could not be read, so state no balance', 'gmb' => ['state' => 'unknown', 'amount' => null],
                  'api' => 'unknown', 'api_balance' => 0.0],
];
/** The WhatsApp answer, per client: what it must say, what it must not, its action, and the case's words. */
const BS_WA = [
    'owing'   => [['Hi Test Owing,', 'your current balance is UGX 1,234.50.', 'Once paid, send 2 here to confirm.'], ['credit'], 'balance_lookup',
                  'is asked to pay UGX 1,234.50 and told of no credit'],
    'credit'  => [['Hi Test Credit,', 'you actually have a credit of UGX 678.25 on your account.'], ['send 2', 'pay via'], 'balance_lookup',
                  'is told of a credit of UGX 678.25 and not asked to pay'],
    'clear'   => [['Hi Test Clear,', 'your account is all clear'], ['credit', 'send 2'], 'balance_lookup',
                  'is told all is clear, with no credit and nothing to pay'],
    'failed'  => [['Hi Test Failed,', "can't read your balance right now", 'passed your message to our accounts team',
                   'A member of the accounts team will reply to you here.'],
                  ['clear', 'credit', 'send 2', 'send 4', 'UGX', '0.00', '$0'], 'balance_unavailable',
                  'is told the balance cannot be read and that a member of the accounts team will reply here — never clear, never a figure, never "send 4"'],
    'missing' => [['Hi Test Missing,', "can't read your balance right now", 'passed your message to our accounts team',
                   'A member of the accounts team will reply to you here.'],
                  ['clear', 'credit', 'send 2', 'send 4', 'UGX', '0.00', '$0'], 'balance_unavailable',
                  'is told the balance cannot be read and that a member of the accounts team will reply here — never clear, never a figure, never "send 4"'],
];
/** getEscalationMessage()'s six lines, as 5.18.108 has them: the unread reply ends with one of them. */
const BS_ESCALATION = [
    'Someone from our team will follow up within the hour.',
    'Our team will get back to you within the hour.',
    "You'll hear from us within the hour.",
    "Our office is closed right now (8 AM–8 PM EAT), but the team will get back to you first thing tomorrow morning.",
    "It's outside office hours, but someone will follow up with you first thing tomorrow morning (from 8 AM EAT).",
    "We're closed for the night — our team will reach out first thing tomorrow morning.",
];
/** A fictitious field engineer of the turns' own, in their store's retailers.json: createCrmJobForBidal() finds him by
 * name and sends him a WhatsApp after the job — counted, so that the unread hand-over is shown to send him none. */
const BS_ENGINEER = ['name' => 'Bidal Test Engineer', 'phone' => '+256700000199', 'ucrm_user_id' => 7];
/**
 * The older WhatsApp path's turns, each a message reaching handleAccountsChannel() in a state: [the state before, what
 * the customer sends, which client, what must happen]. 'hand': the balance could not be read, so the conversation is
 * handed to the accounts team; 'four': "4" from the menu itself, the hand-over the others must be but for the
 * field-engineer job and his WhatsApp, which only "4" makes; 'answer': a balance that was read is answered, and nothing
 * is handed over.
 */
const BS_TURNS = [
    'new, "what is my balance", failed'           => ['new',                'what is my balance', 'failed',  'hand'],
    'bot_replied, "how much do I owe", missing'   => ['bot_replied',        'how much do I owe',  'missing', 'hand'],
    'accounts_menu_sent, "1", failed'             => ['accounts_menu_sent', '1',                  'failed',  'hand'],
    'accounts_menu_sent, "balance please", missing' => ['accounts_menu_sent', 'balance please',   'missing', 'hand'],
    'accounts_menu_sent, "4", failed'             => ['accounts_menu_sent', '4',                  'failed',  'four'],
    'new, "what is my balance", owing'            => ['new',                'what is my balance', 'owing',   'answer'],
];
/** What each page draws for each state the server answers. The Inbox header's 'expr' is the whole push, its figure included. */
const BS_INBOX_DRAW = [
    'owes'      => ['text' => 'Owes',   'colour' => '#dc2626',
                    'expr' => '\'<span style="color:#dc2626;font-weight:700;">Owes \' + <?= json_encode(dn_cur($config)) ?> +amt+\'</span>\''],
    'in_credit' => ['text' => 'Credit', 'colour' => '#16a34a',
                    'expr' => '\'<span style="color:#16a34a;">Credit \' + <?= json_encode(dn_cur($config)) ?> +amt+\'</span>\''],
    'clear'     => ['text' => '$0 — clear', 'colour' => '#16a34a', 'expr' => '\'<span style="color:#16a34a;">$0 — clear</span>\''],
    'unknown'   => ['text' => 'balance not available', 'colour' => '#94a3b8', 'expr' => '\'<span style="color:#94a3b8;">balance not available</span>\''],
];
const BS_BAR_DRAW = [
    'owes'      => ['class' => 'red',   'text' => '⚠️ ${CUR}${amt} owing'],
    'in_credit' => ['class' => 'green', 'text' => '${CUR}${amt} credit'],
    'clear'     => ['class' => 'green', 'text' => '✅ Clear'],
    'unknown'   => ['class' => 'grey',  'text' => 'Balance not available'],
];
const BS_360_DRAW = [
    'owes'      => ['class' => 'red',   'text' => "CUR+amt+' owing'"],
    'in_credit' => ['class' => 'green', 'text' => "CUR+amt+' credit'"],
    'clear'     => ['class' => 'green', 'text' => "CUR+'0.00'"],
    'unknown'   => ['class' => 'grey',  'text' => "'Balance not available'"],
];
const BS_CP_SEARCH_DRAW = [
    'owes'      => ['colour' => '#DC2626', 'word' => ' owes',   'amount' => true],
    'in_credit' => ['colour' => '#16A34A', 'word' => ' credit', 'amount' => true],
    'clear'     => ['colour' => '#16A34A', 'word' => '0.00',    'amount' => false],
    'unknown'   => ['colour' => '#94A3B8', 'word' => 'balance not available', 'amount' => false],
];
const BS_CP_CARD_DRAW = [
    'owes'      => ['colour' => '#dc3545', 'word' => '(owes)',   'amount' => true],
    'in_credit' => ['colour' => '#28a745', 'word' => '(credit)', 'amount' => true],
    'clear'     => ['colour' => '#28a745', 'word' => '0.00',     'amount' => false],
    'unknown'   => ['colour' => '#6c757d', 'word' => 'balance not available', 'amount' => false],
];
/** The credit-note search's words after "CRM #id", whole: a positive figure and a word, nothing for clear, and never the raw signed number. */
const BS_CP_CN_DRAW = [
    'owes'      => '\' · \' + <?= json_encode(dn_cur($config)) ?> + cnAmt + \' owes\'',
    'in_credit' => '\' · \' + <?= json_encode(dn_cur($config)) ?> + cnAmt + \' credit\'',
    'clear'     => "''",
    'unknown'   => '\' · balance not available\'',
];
/**
 * The collect-payment screen's rows: index rows with each balance, a row of the structured index (it has none), and an
 * LTE subscriber, whom the page merges in with 'bal' 0 as a placeholder — LTE has no uCRM balance.
 */
const BS_CP_ROWS = [
    'owing'  => ['id' => '100', 'who' => 'the row that owes (bal -1234.5)', 'bal' => -1234.5, 'state' => 'owes',      'src' => 'index'],
    'credit' => ['id' => '101', 'who' => 'the row in credit (bal 678.25)',  'bal' => 678.25,  'state' => 'in_credit', 'src' => 'index'],
    'clear'  => ['id' => '102', 'who' => 'the clear row (bal 0)',           'bal' => 0.0,     'state' => 'clear',     'src' => 'index'],
    'nobal'  => ['id' => '103', 'who' => 'the row with no balance (the structured index)', 'bal' => null, 'state' => 'unknown', 'src' => 'index'],
    'lte'    => ['id' => 'LTE-31', 'who' => 'the LTE row (no uCRM balance; its bal 0 a placeholder)', 'bal' => 0, 'state' => 'unknown', 'src' => 'lte'],
];
/** The rule's own cases: the two balances above, and a cent either side of zero. */
const BS_RULE = [
    [-1234.5, 'owes'], [-0.02, 'owes'], [-0.011, 'owes'], [-0.01, 'clear'], [0.0, 'clear'],
    [0.01, 'clear'], [0.011, 'in_credit'], [0.02, 'in_credit'], [678.25, 'in_credit'],
];
/** ShadowCompare's grid: every legacy balance against every tool balance (null: the tool read none). */
const BS_SHADOW_LEGACY = [-1234.5, -0.02, -0.011, -0.01, 0.0, 0.004, 0.01, 0.011, 0.02, 678.25];
const BS_SHADOW_TOOL   = [-1234.5, -0.02, -0.011, -0.01, 0.0, 0.004, 0.01, 0.011, 0.02, 678.25, null];
/**
 * Each reader's own load of lib/BalanceSign.php: [the file whose line loads it, what the reader must answer for the client
 * who owes]. Each is run in a process of its own that loaded nothing first (section 3).
 */
const BS_LOAD = [
    'getAccount'               => ['lib/DishNetTools.php', 'owes'],
    'the ACCOUNT block'        => ['lib/DishNetAiBrain.php', '- Balance: 1,234.50 OWED by the customer'],
    'get_my_balance'           => ['lib/CustomerDataTools.php', 'owed'],
    'the WhatsApp answer'      => ['lib/WaAutoReplyService.php', 'balance_lookup'],
    'ShadowCompare'            => ['lib/ShadowCompare.php', 'differ:sign'],
    'the Inbox API'            => ['includes/api/api_whatsapp.php', 'owes'],
    'the 360 API'              => ['includes/api/api_whatsapp.php', 'owes'],
    'the collect-payment rows' => ['tabs/sales/collect_payment.php', 'owes'],
    'the index API'            => ['includes/api/api_crm_sync.php', 'owes'],
];
/** The comparison detector's own cases (section 4): [language, code, whether it must be flagged, what it shows]. */
const BS_DETECTOR = [
    ['js',  'if (parseFloat(d.balance||0) > 0) x();', true, 'a balance compared through parseFloat()'],
    ['js',  'if (Number(c.bal) < 0) x();', true, 'a balance compared through Number()'],
    ['js',  'if (0 > parseFloat(c.bal)) x();', true, 'a balance on the right of the comparison, through a call'],
    ['js',  'var x = c.bal; if (x < 0) y();', true, 'a variable given the balance, compared'],
    ['js',  'var a = Number(info.balance); var b = -a; if (b >= lim) z();', true, 'a variable given another such variable, compared'],
    ['js',  'if(bal>0.01) x();', true, 'the old bare comparison'],
    ['js',  'if (!q || q.length < 1) return;', false, 'q.length < 1'],
    ['js',  'el.style.background = j===i ? \'#EFF6FF\' : \'#fff\'; if (area.scrollHeight - area.scrollTop > 80) f();', false, 'comparisons of other numbers'],
    ['js',  'var amt=Math.abs(parseFloat(info.balance||0)).toFixed(2); parts.push(\'<span style="color:#dc2626;">Owes \' + <?= json_encode(dn_cur($config)) ?> +amt+\'</span>\');', false, 'a figure drawn between tags, never compared'],
    ['js',  'balChip = `<span class="crm-chip red">⚠️ ${CUR}${amt} owing</span>`; if (bst===\'owes\') f();', false, 'a template between tags, and a state compared for equality'],
    ['js',  'var balLabel = \'balance not available\'; if (balLabel.length > 3) f();', false, 'a string that only says "balance"'],
    ['php', '$raw = $client[\'accountBalance\'] ?? null; if ($raw < 0) { $x = 1; }', true, 'a variable given the balance, compared'],
    ['php', 'if (floatval($c[\'bal\']) > 0) { $x = 1; }', true, 'a balance compared through a call'],
    ['php', 'if (0 < abs($balance)) { $x = 1; }', true, 'a balance on the right, through a call'],
    ['php', '$raw = $c[\'balance\'] ?? null; $live = (float)$raw; return $live <= -1;', true, 'a variable given another such variable, compared'],
    ['php', '$plans = array_map(fn($s) => $s[\'name\'] ?? \'Service\', $services); if (count($plans) > 3) { $x = 1; }', false, 'count($plans) > 3, and an arrow function'],
    ['php', 'for ($i = 0; $i < $n; $i++) { $this->log($i); } return [\'action\' => \'balance_lookup\'];', false, 'a loop bound, a method call and an array key'],
];

/** A uCRM that answers from memory: the clients above by id ('fails': no answer; 'no_balance': a record without one). */
function bs_crm(array $clients)
{
    return new class('http://127.0.0.1:9', 'bs-test-key', $clients) extends CrmApiClient {
        private $cs;
        public function __construct(string $u, string $k, array $cs) { parent::__construct($u, $k); $this->cs = $cs; }
        public function get(string $path): ?array
        {
            foreach ($this->cs as $c) {
                if ($path !== 'clients/' . $c['id']) continue;
                if ($c['read'] === 'fails') return null;
                $r = ['id' => $c['id'], 'firstName' => $c['first'], 'lastName' => $c['last'], 'isLead' => false,
                      'currencyCode' => 'UGX'];
                if ($c['balance'] !== null) $r['accountBalance'] = $c['balance'];
                return $r;
            }
            return [];
        }
    };
}

/** A gateway answering one client row as given — for ShadowCompare's grid, where only the balance varies. */
function bs_gateway_row(int $id, array $row)
{
    return new class($id, $row) implements CustomerDataGateway {
        private $id; private $row;
        public function __construct(int $id, array $row) { $this->id = $id; $this->row = $row; }
        public function client(int $clientId): ?array { return $clientId === $this->id ? $this->row : null; }
        public function services(int $clientId): array { return []; }
        public function invoices(int $clientId): array { return []; }
        public function invoiceByNumber(string $number): ?array { return null; }
        public function payments(int $clientId): array { return []; }
        public function kits(int $clientId): array { return []; }
        public function kitBySerial(string $serial): ?array { return null; }
        public function tickets(int $clientId): array { return []; }
    };
}

/** A store that answers load() from memory and has no database. */
function bs_store(array $files)
{
    return new class($files) {
        private $f;
        public function __construct(array $f) { $this->f = $f; }
        public function load(string $key) { return $this->f[$key] ?? null; }
        public function getPdo() { throw new \RuntimeException('no database in this test'); }
    };
}

/** The WhatsApp path's local client index, shaped as the real one (_buildClientSearchIndex): a stale 'bal' and a 'search' on every row. */
function bs_wa_index(): array
{
    $index = [];
    foreach (BS_CLIENTS as $k => $c) {
        $name = $c['first'] . ' ' . $c['last'];
        $index[] = ['id' => $c['id'], 'name' => $name, 'phone' => $c['phone'], 'email' => '', 'bal' => BS_INDEX_BAL[$k],
                    'plans' => '', 'username' => '', 'status' => '', 'search' => strtolower("{$name} {$c['phone']}  {$c['id']}")];
    }
    return $index;
}

/** A notifier that sends nothing and keeps what it was asked to send: each message's line and number, each staff alert's tag. */
function bs_notify()
{
    return new class {
        public $sent = [];
        public $admin = [];
        public function sendVia($sender, $phone, $message, $tag = '', $opts = []) { $this->sent[] = [(string)$sender, (string)$phone]; return true; }
        public function sendAdmin($message, $tag = '', $opts = []) { $this->admin[] = (string)$tag; return true; }
    };
}

/** A conversation store that keeps nothing. */
function bs_conv_svc()
{
    return new class {
        public function storeMessage($convId, array $m) { return 1; }
        public function ensureConversation($phone, $channel, $name = null) { return []; }
    };
}

/** The first line of $text that starts with $prefix, or ''. */
function bs_line(string $text, string $prefix): string
{
    foreach (explode("\n", $text) as $l) if (strpos($l, $prefix) === 0) return $l;
    return '';
}

/** $src from $from to $to, both found and $from exactly once; null otherwise. */
function bs_cut(string $src, string $from, string $to): ?string
{
    $a = strpos($src, $from);
    $b = $a === false ? false : strpos($src, $to, $a + strlen($from));
    if ($a === false || $b === false || substr_count($src, $from) !== 1) return null;
    return substr($src, $a, $b - $a);
}

/** $code (PHP, no open tag) as the file $file runs it: its __DIR__ and __FILE__ are that file's, never this test's. */
function bs_at(string $code, string $file): string
{
    $out = '';
    foreach (token_get_all('<?php ' . $code) as $i => $tk) {
        if ($i === 0) continue;   // the open tag put in front above
        if (is_array($tk) && $tk[0] === T_DIR) $out .= var_export(dirname($file), true);
        elseif (is_array($tk) && $tk[0] === T_FILE) $out .= var_export($file, true);
        else $out .= is_array($tk) ? $tk[1] : $tk;
    }
    return $out;
}

/** A file's top-level require and include statements — the loads that run whenever the file is included — as it runs them. */
function bs_prelude(string $src, string $file): string
{
    $out = '';
    $depth = 0;
    $take = false;
    foreach (token_get_all($src) as $tk) {
        $id = is_array($tk) ? $tk[0] : null;
        $tx = is_array($tk) ? $tk[1] : $tk;
        if ($tx === '{' || $id === T_CURLY_OPEN || $id === T_DOLLAR_OPEN_CURLY_BRACES) $depth++;
        elseif ($tx === '}') $depth--;
        if (!$take && $depth === 0 && in_array($id, [T_REQUIRE, T_REQUIRE_ONCE, T_INCLUDE, T_INCLUDE_ONCE], true)) $take = true;
        if (!$take) continue;
        if ($id === T_DIR) $tx = var_export(dirname($file), true);
        elseif ($id === T_FILE) $tx = var_export($file, true);
        elseif ($id === T_COMMENT || $id === T_DOC_COMMENT) $tx = '';
        $out .= $tx;
        if ($tx === ';') { $out .= "\n"; $take = false; }
    }
    return $out;
}

/** An API handler, its own source run as the API runs it from $file: what it answers. */
function bs_run_handler(string $handler, string $file, string $act, array $get, $store = null, string $met = 'GET'): array
{
    $_GET = $get;
    $answer = null;
    $ok2 = function ($data) use (&$answer) { $answer = $data; };
    $er2 = function ($msg, $code = 400) { throw new \RuntimeException('the handler refused: ' . $code . ' ' . $msg); };
    $auth = new class { public function requireLogin(): void {} };
    eval(bs_at($handler, $file));
    return is_array($answer) ? $answer : ['error' => 'the handler did not answer'];
}

/** The collect-payment page's own PHP block, run as the page ($file) runs it: the rows it gives the script. */
function bs_run_rows(string $block, string $file, $store, string $dataDir): array
{
    eval(bs_at($block, $file));
    return isset($_compactIdx) && is_array($_compactIdx) ? $_compactIdx : ['error' => 'the block gave no rows'];
}

/** Each row's [bal, bal_state] by id, as the screen receives them. */
function bs_rows_by_id(array $rows): array
{
    $out = [];
    foreach ($rows as $r) if (is_array($r) && isset($r['id'])) $out[(string)$r['id']] = ['bal' => $r['bal'] ?? 'absent', 'bal_state' => $r['bal_state'] ?? null];
    return $out;
}

/** The index rows the collect-payment screen and the index API are given: each balance, and one with none. */
function bs_cp_index(): array
{
    $rows = [];
    foreach (BS_CP_ROWS as $k => $r) {
        if ($r['src'] !== 'index') continue;
        $row = ['id' => (int)$r['id'], 'name' => 'Test Row ' . $k, 'phone' => '', 'search' => 'test row ' . $k];
        if ($r['bal'] !== null) $row['bal'] = $r['bal'];
        $rows[] = $row;
    }
    return $rows;
}

/** The last single-quoted literal in a JavaScript expression, or ''. */
function bs_last_literal(string $expr): string
{
    return preg_match_all("/'([^']*)'/", $expr, $m) ? (string)end($m[1]) : '';
}

/** JavaScript with its comments taken out: /* … *\/, and a // that starts a line or follows a space, ; { } or ). */
function bs_js_code(string $js): string
{
    $js = (string)preg_replace('#/\*.*?\*/#s', '', $js);
    return (string)preg_replace('#(^|[\s;{})])//[^\n]*#', '$1', $js);
}

/** A pattern for any of $names as a whole JavaScript name. */
function bs_js_tok(array $names): string
{
    return '(?<![\w$])(?:' . implode('|', array_map(function ($n) { return preg_quote((string)$n, '/'); }, $names)) . ')(?![\w$])';
}

/**
 * The names a script gives a balance: assigned from a bal or balance field (c.bal, d.balance, info.balance…), or from a
 * name already so given. Only what is assigned counts, never what a string literal says.
 */
function bs_js_balance_names(string $code): array
{
    preg_match_all('/(?<![\w$.])([A-Za-z_$][\w$]*)\s*(?:[-+*\/%]|\|\||&&|\?\?)?=(?![=>])(?=([^;\n]*))/', $code, $m, PREG_SET_ORDER);
    $names = [];
    do {
        $more = false;
        $tok = bs_js_tok(array_merge(['bal', 'balance'], array_keys($names)));
        foreach ($m as $x) {
            if (isset($names[$x[1]])) continue;
            $rhs = (string)preg_replace('/\'(?:[^\'\\\\\n]|\\\\.)*\'|"(?:[^"\\\\\n]|\\\\.)*"|`[^`]*`/', "''", $x[2]);
            if (preg_match('/' . $tok . '/', $rhs)) { $names[$x[1]] = true; $more = true; }
        }
    } while ($more);
    return array_keys($names);
}

/**
 * Why a script compares a balance itself, or ''. A balance is a bal or balance field or, with $derived, a name the
 * script gave one (bs_js_balance_names) — a reader's region; a whole page is scanned for the fields alone, its names
 * having scopes this reading does not see. Caught: the balance on either side of <, >, <= or >=, directly or inside a
 * call (parseFloat, Number, Math.abs…). $threshold: also refuse the threshold 0.01 (a reader's region, not a whole page).
 */
function bs_js_compares(string $js, bool $threshold = true, bool $derived = true): string
{
    $code = bs_js_code($js);
    if ($threshold && strpos($code, '0.01') !== false) return 'it carries the threshold 0.01 itself';
    $tok = bs_js_tok(array_merge(['bal', 'balance'], $derived ? bs_js_balance_names($code) : []));
    $op = '(?<![<>=\-?!])(?:<=?|>=?)(?![<>=])';
    $pats = [
        '/' . $tok . '\s*\)*\s*' . $op . '/',
        '/[\w$)\]]\s*' . $op . '\s*-?\s*(?:[\w$.]+\s*\(\s*)*(?:[\w$]+\.)*' . $tok . '/',
        '/' . $tok . '[^;,{}\n]{0,40}?\)\s*' . $op . '\s*[-\w$(.]/',
    ];
    foreach ($pats as $pat) if (preg_match($pat, $code, $mm)) return 'it compares the balance itself: ' . trim($mm[0]);
    return '';
}

/** PHP code (comments already out) for the comparison reading: the balance fields marked, every other string literal emptied. */
function bs_php_code(string $code): string
{
    $code = (string)preg_replace('/\[\s*\'(?:accountBalance|balance|bal)\'\s*\]/', '[BSFIELD]', $code);
    return (string)preg_replace('/\'(?:[^\'\\\\]|\\\\.)*\'|"(?:[^"\\\\]|\\\\.)*"/s', "''", $code);
}

/** A pattern for a PHP balance: a balance field, a variable named for one (bal, Bal, amount), or one of $names. */
function bs_php_tok(array $names): string
{
    $alt = ['\[BSFIELD\]', '\$\w*(?:bal|Bal|amount)\w*(?!\w)'];
    foreach ($names as $n) $alt[] = preg_quote((string)$n, '/') . '(?!\w)';
    return '(?:' . implode('|', $alt) . ')';
}

/** The variables a reader gives a balance: assigned from a balance field or such a variable. $code from bs_php_code(). */
function bs_php_balance_names(string $code): array
{
    preg_match_all('/(\$\w+)\s*(?:[-+*\/.%]|\?\?)?=(?![=>])(?=([^;]*))/', $code, $m, PREG_SET_ORDER);
    $names = [];
    do {
        $more = false;
        $tok = bs_php_tok(array_keys($names));
        foreach ($m as $x) {
            if (isset($names[$x[1]])) continue;
            if (preg_match('/' . $tok . '/', $x[2])) { $names[$x[1]] = true; $more = true; }
        }
    } while ($more);
    return array_keys($names);
}

/** Why a reader's PHP code compares a balance itself, or ''. The same three shapes as bs_js_compares(), on PHP. */
function bs_php_compares(string $code): string
{
    $c = bs_php_code($code);
    $tok = bs_php_tok(bs_php_balance_names($c));
    $op = '(?<![<>=\-!?])(?:<=>|<=?|>=?)(?![<>=])';
    $pats = [
        '/' . $tok . '\s*\)*\s*' . $op . '/',
        '/[\w)\]]\s*' . $op . '\s*-?\s*(?:\(\w+\)\s*)?(?:[\w\\\\]+\s*\(\s*)*' . $tok . '/',
        '/' . $tok . '[^;,{}]{0,60}?\)\s*' . $op . '\s*[-\w$(.]/',
    ];
    foreach ($pats as $pat) if (preg_match($pat, $c, $mm)) return 'it compares the balance itself: ' . trim($mm[0]);
    return '';
}

/**
 * What the Inbox page's header script draws for each state — the whole push (its figure included), and the span's text
 * and colour; for any other state the last branch — whether it reads balance_state, how it makes the figure, and
 * whether it compares a balance. Read from the script's text.
 */
function bs_inbox_draws(string $page): array
{
    $js = bs_cut($page, "ap('wa_crm_client_info'", "['catch']");
    if ($js === null) return ['found' => false];
    $read = function (string $expr): array {
        $s = preg_match('/^\'<span style="color:(#[0-9a-f]{6})[^"]*">([^<\']*)/', $expr, $x) ? [trim($x[2]), $x[1]] : ['', ''];
        return ['text' => $s[0], 'colour' => $s[1], 'expr' => $expr];
    };
    preg_match_all('/^\s*(?:else\s+)?if\(st===\'([a-z_]+)\'\)\s*parts\.push\((.+)\);\s*$/m', $js, $m, PREG_SET_ORDER);
    $draws = [];
    foreach ($m as $x) if (!isset($draws[$x[1]])) $draws[$x[1]] = $read($x[2]);
    $other = preg_match('/^\s*else parts\.push\((.+)\);\s*$/m', $js, $d) ? $read($d[1]) : null;
    return ['found'       => true,
            'reads_state' => (bool)preg_match('/\bvar st=String\(info\.balance_state\|\|\'unknown\'\);/', $js),
            'positive'    => strpos($js, 'var amt=Math.abs(parseFloat(info.balance||0)).toFixed(2);') !== false,
            'compares'    => bs_js_compares($js) !== '' || (bool)preg_match('/[<>]=?\s*-?\d/', bs_js_code($js)),
            'draws'       => $draws, 'other' => $other];
}

/** The support app's CRM bar: what its chip is for each state, and for any other. */
function bs_bar_draws(string $html): array
{
    $js = bs_cut($html, 'async function loadCrmBar(cid) {', 'function setupJump() {');
    if ($js === null) return ['found' => false];
    preg_match_all('/\(bst===\'([a-z_]+)\'\)\s*balChip = [`\']<span class="crm-chip (\w+)">([^<]*)<\/span>[`\']/', $js, $m, PREG_SET_ORDER);
    $draws = [];
    foreach ($m as $x) if (!isset($draws[$x[1]])) $draws[$x[1]] = ['class' => $x[2], 'text' => $x[3]];
    $other = preg_match('/let balChip = \'<span class="crm-chip (\w+)">([^<]*)<\/span>\';/', $js, $d) ? ['class' => $d[1], 'text' => $d[2]] : null;
    return ['found'       => true,
            'reads_state' => (bool)preg_match('/const bst = String\(d\.balance_state\|\|\'unknown\'\);/', $js),
            'positive'    => strpos($js, 'const amt = Math.abs(parseFloat(d.balance||0)).toFixed(2);') !== false,
            'pushed'      => strpos($js, 'chips.push(balChip);') !== false,
            'compares'    => bs_js_compares($js) !== '',
            'draws'       => $draws, 'other' => $other];
}

/** The support app's 360 sheet: what its balance figure says, and its class, for each state and for any other. */
function bs_360_draws(string $html): array
{
    $js = bs_cut($html, "const res = await api('wa_customer_360'", 'let info = `');
    if ($js === null) return ['found' => false];
    preg_match_all('/\(bst===\'([a-z_]+)\'\)\s*\{\s*txt = ([^;]+?);\s*cls = \'(\w+)\';\s*\}/', $js, $m, PREG_SET_ORDER);
    $draws = [];
    foreach ($m as $x) if (!isset($draws[$x[1]])) $draws[$x[1]] = ['class' => $x[3], 'text' => $x[2]];
    $other = preg_match('/let txt = (\'[^\']*\'), cls = \'(\w+)\';/', $js, $d) ? ['class' => $d[2], 'text' => $d[1]] : null;
    return ['found'       => true,
            'reads_state' => (bool)preg_match('/const bst = String\(d\.balance_state\|\|\'unknown\'\);/', $js),
            'positive'    => strpos($js, 'const amt = Math.abs(parseFloat(d.balance||0)).toFixed(2);') !== false,
            'shown'       => strpos($js, "balEl.textContent = txt; balEl.className = 'c360-bal '+cls;") !== false,
            'compares'    => bs_js_compares($js) !== '',
            'draws'       => $draws, 'other' => $other];
}

/** The collect-payment search list: each state's colour, last word and whether it shows the amount; and the pick. */
function bs_cp_search_draws(string $page): array
{
    $js = bs_cut($page, 'function crmInstantSearch(raw) {', 'function crmHighlight(i) {');
    if ($js === null) return ['found' => false];
    preg_match_all('/\(balSt === \'([a-z_]+)\'\)\s*\{\s*balColor = \'(#[0-9A-Fa-f]{6})\'; balLabel = ([^\n]*?);\s*\}/', $js, $m, PREG_SET_ORDER);
    $draws = [];
    foreach ($m as $x) if (!isset($draws[$x[1]])) $draws[$x[1]] = ['colour' => $x[2], 'word' => bs_last_literal($x[3]), 'amount' => strpos($x[3], 'balAmt') !== false];
    $other = preg_match('/var balColor = \'(#[0-9A-Fa-f]{6})\', balLabel = \'([^\']*)\';/', $js, $d)
        ? ['colour' => $d[1], 'word' => $d[2], 'amount' => false] : null;
    return ['found'       => true,
            'reads_state' => (bool)preg_match('/var balSt = String\(c\.bal_state\|\|\'unknown\'\);/', $js),
            'positive'    => strpos($js, 'var balAmt = Math.abs(parseFloat(c.bal||0)).toFixed(2);') !== false,
            'passes'      => strpos($js, "+c.bal+',\\''+balSt.replace(/[^a-z_]/g,'')+'\\')\"'") !== false,
            'compares'    => bs_js_compares($js) !== '',
            'draws'       => $draws, 'other' => $other];
}

/** The collect-payment chosen card: each state's colour, word and amount; and whether the pick hands it the state. */
function bs_cp_card_draws(string $page): array
{
    $pick = bs_cut($page, 'function crmPickResult(', '// Legacy stub');
    $js = bs_cut($page, 'function cpSelectCustomer(', '// ── AUTO-DETECT SERVICE TYPE');
    if ($js === null || $pick === null) return ['found' => false];
    preg_match_all('/\(balSt === \'([a-z_]+)\'\)\s*balHtml = \'<span style="color:(#[0-9a-f]{6});font-weight:800;">\'([^\n]*)/', $js, $m, PREG_SET_ORDER);
    $draws = [];
    foreach ($m as $x) {
        if (isset($draws[$x[1]])) continue;
        $word = preg_match('/\((owes|credit)\)/', $x[3], $w) ? $w[0] : (strpos($x[3], "'0.00</span>'") !== false ? '0.00' : '');
        $draws[$x[1]] = ['colour' => $x[2], 'word' => $word, 'amount' => strpos($x[3], 'balAmt') !== false];
    }
    $other = preg_match('/var balHtml = \'<span style="color:(#[0-9a-f]{6});font-weight:800;">([^<]*)<\/span>\';/', $js, $d)
        ? ['colour' => $d[1], 'word' => $d[2], 'amount' => false] : null;
    return ['found'       => true,
            'takes'       => strpos($js, 'function cpSelectCustomer(id, name, balance, bst) {') === 0,
            'picked'      => strpos($pick, 'function crmPickResult(id, name, bal, bst) {') === 0 && strpos($pick, 'cpSelectCustomer(id, name, bal, bst);') !== false,
            'reads_state' => (bool)preg_match('/var balSt = String\(bst\|\|\'unknown\'\);/', $js),
            'positive'    => strpos($js, 'var balAmt = Math.abs(parseFloat(balance||0)).toFixed(2);') !== false,
            'compares'    => bs_js_compares($js) !== '',
            'draws'       => $draws, 'other' => $other];
}

/** The collect-payment credit-note search: the words after "CRM #id" for each state and for any other, whole. */
function bs_cp_cn_draws(string $page): array
{
    $js = bs_cut($page, 'function cnSearchCustomer(q) {', 'function cnSelectCustomer(id, name) {');
    if ($js === null) return ['found' => false];
    preg_match_all('/\(cnSt === \'([a-z_]+)\'\)\s*cnBal = ([^;\n]+);/', $js, $m, PREG_SET_ORDER);
    $draws = [];
    foreach ($m as $x) if (!isset($draws[$x[1]])) $draws[$x[1]] = $x[2];
    $other = preg_match('/var cnBal = (\'[^\']*\');/', $js, $d) ? $d[1] : null;
    return ['found'       => true,
            'reads_state' => (bool)preg_match('/var cnSt = String\(c\.bal_state\|\|\'unknown\'\);/', $js),
            'positive'    => strpos($js, 'var cnAmt = Math.abs(parseFloat(c.bal||0)).toFixed(2);') !== false,
            'shown'       => strpos($js, "CRM #' + c.id + cnBal + '</span>';") !== false,
            'raw'         => (bool)preg_match('/\+\s*c\.bal\b(?![\w$])/', bs_js_code($js)),
            'compares'    => bs_js_compares($js) !== '',
            'draws'       => $draws, 'other' => $other];
}

/** What a page draws for $state: its own branch, else the last one, as the script runs. */
function bs_drawn(array $page, string $state)
{
    return $page['draws'][$state] ?? ($page['other'] ?? null);
}

/**
 * A fake uCRM of the turns' own on 127.0.0.1 (php -S over a router of its own): it logs "METHOD /path" for each request
 * and answers {"id":4242}. createCrmJobForBidal() builds its own uCRM client from crm_base_url, so this is how a turn's
 * field-engineer job is seen: its POSTs to /scheduling/jobs. ['url' => ''] when it could not start — then bs_turns()
 * runs no turn at all (crm_base_url empty would fall back to the tree's own ucrm.json, a real uCRM on an installed
 * plugin) and every turn's case fails.
 */
function bs_fake_ucrm_start(): array
{
    $none = ['url' => '', 'dir' => '', 'log' => '', 'proc' => null];
    $dir = sys_get_temp_dir() . '/bs-ucrm-' . getmypid() . '-' . bin2hex(random_bytes(4));
    if (!@mkdir($dir, 0700)) return $none;
    $log = $dir . '/requests.log';
    touch($log);
    file_put_contents($dir . '/router.php', '<?php file_put_contents(' . var_export($log, true) . ', $_SERVER["REQUEST_METHOD"] . " "'
        . ' . (string)parse_url((string)$_SERVER["REQUEST_URI"], PHP_URL_PATH) . "\n", FILE_APPEND | LOCK_EX);'
        . ' header("Content-Type: application/json"); echo "{\"id\":4242}";');
    $s = @stream_socket_server('tcp://127.0.0.1:0', $en, $es);
    if (!$s) return ['dir' => $dir] + $none;
    $port = (int)substr((string)strrchr((string)stream_socket_get_name($s, false), ':'), 1);
    fclose($s);
    $null = ['file', '/dev/null', 'r'];
    $proc = @proc_open([PHP_BINARY, '-S', '127.0.0.1:' . $port, $dir . '/router.php'],
                       [0 => $null, 1 => ['file', '/dev/null', 'w'], 2 => ['file', '/dev/null', 'w']], $pipes);
    if (!is_resource($proc)) return ['dir' => $dir] + $none;
    $f = ['url' => '', 'dir' => $dir, 'log' => $log, 'proc' => $proc];
    register_shutdown_function(function () use ($f) { bs_fake_ucrm_stop($f); });   // a fatal error or an exit included
    for ($i = 0; $i < 100; $i++) {
        $c = @fsockopen('127.0.0.1', $port, $en, $es, 0.2);
        if ($c) { fclose($c); return ['url' => 'http://127.0.0.1:' . $port, 'dir' => $dir, 'log' => $log, 'proc' => $proc]; }
        usleep(50000);
    }
    return ['dir' => $dir, 'proc' => $proc] + $none;
}

/** How many field-engineer jobs the fake uCRM has been asked for so far: its POST /scheduling/jobs lines. */
function bs_fake_jobs(array $f): int
{
    if ($f['log'] === '' || !is_file($f['log'])) return -1;
    $n = 0;
    foreach (file($f['log'], FILE_IGNORE_NEW_LINES) ?: [] as $l) if ($l === 'POST /scheduling/jobs') $n++;
    return $n;
}

function bs_fake_ucrm_stop(array $f): void
{
    if (is_resource($f['proc'] ?? null)) { @proc_terminate($f['proc']); @proc_close($f['proc']); }   // once: then closed
    if (($f['dir'] ?? '') !== '' && is_dir($f['dir'])) {
        foreach (['requests.log', 'router.php'] as $x) @unlink($f['dir'] . '/' . $x);
        @rmdir($f['dir']);
    }
}

/**
 * The older WhatsApp path's turns (BS_TURNS), each a message reaching handleAccountsChannel() in its state, over a uCRM
 * client that answers from memory (the service's own), with the fake uCRM above for the job an alert may file and
 * BS_ENGINEER for his WhatsApp: what it answered, the state after, the staff alerts raised, the messages sent and the
 * jobs filed. Without the fake no turn runs. Its reply
 * waits 5 to 15 seconds in sleep(): this runs only where sleep() is disabled (bs_probe_run), and on PHP 8 gives the
 * process a sleep() that returns at once; on PHP 7.4 the disabled sleep() warns and returns at once by itself.
 */
function bs_turns(string $tree, array $index, $crm): array
{
    if (PHP_VERSION_ID >= 80000 && !function_exists('sleep')) {
        function sleep(int $seconds): int { return 0; }
    }
    if (function_exists('sleep') && (new \ReflectionFunction('sleep'))->isInternal()) {
        throw new \RuntimeException('sleep() is the real one here: the turns run only with -d disable_functions=sleep (bs_probe_run)');
    }
    require_once $tree . '/lib/NotificationService.php';
    $out = [];
    $n = 0;
    $fake = bs_fake_ucrm_start();
    if ($fake['url'] === '') {
        bs_fake_ucrm_stop($fake);
        foreach (array_keys(BS_TURNS) as $label) $out[$label] = ['error' => 'the fake uCRM did not start: no turn was run'];
        return $out;
    }
    foreach (BS_TURNS as $label => [$state, $text, $who, $kind]) {
        $c = BS_CLIENTS[$who];
        $n++;
        try {
            $pdo = new \PDO('sqlite::memory:');
            $pdo->setAttribute(\PDO::ATTR_ERRMODE, \PDO::ERRMODE_EXCEPTION);
            $pdo->exec('CREATE TABLE wa_conversations (id INTEGER PRIMARY KEY, phone TEXT, channel TEXT, state TEXT, status TEXT,'
                     . ' display_name TEXT, crm_client_id INTEGER, crm_client_name TEXT, bot_replied_at TEXT, last_in_body TEXT,'
                     . ' last_human_reply_at TEXT, category TEXT, updated_at TEXT)');
            $pdo->prepare("INSERT INTO wa_conversations (id, phone, channel, state, status, display_name) VALUES (?, ?, 'accounts', ?, 'active', 'Test Sender')")
                ->execute([$n, $c['phone'], $state]);
            $conv = (array)$pdo->query('SELECT * FROM wa_conversations WHERE id = ' . $n)->fetch(\PDO::FETCH_ASSOC);
            $conv['id'] = (int)$conv['id'];
            $notify = bs_notify();
            $wa = new WaAutoReplyService(bs_store(['client_search_index.json' => $index, 'retailers.json' => [BS_ENGINEER]]), $pdo, $notify,
                                         ['wa_accounts_autoreply_enabled' => true, 'crm_base_url' => $fake['url'],
                                          'crm_auth_token' => 'not-a-real-token', 'bidal_ucrm_user_id' => 7], bs_conv_svc());
            $jobs0 = bs_fake_jobs($fake);
            $p = new \ReflectionProperty(WaAutoReplyService::class, 'crm');
            $p->setAccessible(true);
            $p->setValue($wa, $crm);
            $turn = new \ReflectionMethod(WaAutoReplyService::class, 'handleAccountsChannel');
            $turn->setAccessible(true);
            $r = (array)$turn->invoke($wa, $conv, $c['phone'], $text, mb_strtolower($text), 'Test Sender');
            $out[$label] = ['action' => $r['action'] ?? null, 'reply' => (string)($r['reply'] ?? ''),
                            'state_after' => (string)$pdo->query('SELECT state FROM wa_conversations WHERE id = ' . $n)->fetchColumn(),
                            'alerts' => $notify->admin, 'sent' => $notify->sent, 'error' => '',
                            'jobs' => $jobs0 < 0 ? -1 : bs_fake_jobs($fake) - $jobs0];
        } catch (\Throwable $e) {
            $out[$label] = ['error' => get_class($e) . ': ' . $e->getMessage() . ' @ ' . basename($e->getFile()) . ':' . $e->getLine()];
        }
    }
    bs_fake_ucrm_stop($fake);
    return $out;
}

/**
 * Sections 1 and 2 over $tree: every reader for every client, then the rule. Run in a process of its own (--probe). Each
 * reader is read in a block of its own, so that one that fails — on the unfixed tree, say — leaves the others judged;
 * every failure is named in 'error', and any one fails "the probe ran every reader to its end".
 */
function bs_probe_data(string $tree): array
{
    $out = ['error' => ''];
    $errors = [];
    $why = function (string $what, \Throwable $e): string {
        return $what . ': ' . get_class($e) . ': ' . $e->getMessage() . ' @ ' . basename($e->getFile()) . ':' . $e->getLine();
    };
    $lteDir = rtrim(sys_get_temp_dir(), '/') . '/bs-lte-' . getmypid() . '-' . bin2hex(random_bytes(3));
    try {
        require_once $tree . '/lib/BalanceSign.php';
        require_once $tree . '/lib/CrmApiClient.php';
        $crm = bs_crm(BS_CLIENTS);
        $GLOBALS['BS_SVC'] = ['crm' => $crm];
    } catch (\Throwable $e) {
        $out['error'] = $why('the rule and the uCRM from memory', $e);
        return $out;
    }
    // the rule itself
    try {
        foreach (BS_RULE as [$v]) {
            $out['rule'][] = ['state' => BalanceSign::state($v), 'stateOf' => BalanceSign::stateOf($v), 'owes' => BalanceSign::owes($v),
                              'in_credit' => BalanceSign::inCredit($v), 'owed' => BalanceSign::owedAmount($v), 'credit' => BalanceSign::creditAmount($v)];
        }
        $out['ruleNull'] = BalanceSign::stateOf(null);
        $out['ruleUnknown'] = BalanceSign::UNKNOWN;
    } catch (\Throwable $e) { $errors[] = $why('the rule', $e); }
    // getAccount(), from a uCRM that answers from memory
    $accounts = [];
    try {
        require_once $tree . '/lib/DishNetTools.php';
        foreach (BS_CLIENTS as $k => $c) {
            $tools = new DishNetTools(null, [], $tree);
            $p = new \ReflectionProperty(DishNetTools::class, 'crm');
            $p->setAccessible(true);
            $p->setValue($tools, $crm);
            $r = $tools->getAccount((int)$c['id']);
            $accounts[$k] = ($r['ok'] ?? false) && is_array($r['data'] ?? null) ? $r['data'] : null;
            $out['getAccount'][$k] = $accounts[$k] === null ? ['ok' => false]
                : ['ok' => true, 'balance' => $accounts[$k]['balance'] ?? 'absent', 'owes' => $accounts[$k]['owes'] ?? 'absent',
                   'in_credit' => $accounts[$k]['in_credit'] ?? 'absent', 'balance_state' => $accounts[$k]['balance_state'] ?? 'absent'];
        }
    } catch (\Throwable $e) { $errors[] = $why('getAccount', $e); }
    // the prompt's ACCOUNT block, fed getAccount()'s own answer as the worker feeds it (none when it failed)
    try {
        require_once $tree . '/lib/DishNetAiBrain.php';
        $block = new \ReflectionMethod('DishNetAiBrain', 'dataBlock');
        $block->setAccessible(true);
        $brain = new DishNetAiBrain(['claude_api_key' => 'bs-test-key']);
        foreach ($accounts as $k => $a) {
            $ctx = ['channel' => 'account', 'message' => 'x'];
            if ($a !== null) $ctx['account'] = $a;
            $out['accountBlock'][$k] = bs_line((string)$block->invoke($brain, $ctx), '- Balance:');
        }
    } catch (\Throwable $e) { $errors[] = $why('the ACCOUNT block', $e); }
    // get_my_balance, through the production gateway over the uCRM above
    $gw = null;
    try {
        require_once $tree . '/lib/CustomerDataTools.php';
        require_once $tree . '/lib/UcrmCustomerDataGateway.php';
        $gw = new UcrmCustomerDataGateway(new UcrmGatewayHost($crm, null));
        foreach (BS_CLIENTS as $k => $c) {
            $r = (new CustomerDataTools(['status' => CustomerIdentity::IDENTIFIED, 'client_id' => (int)$c['id']], $gw))->call('get_my_balance');
            $out['getMyBalance'][$k] = ($r['ok'] ?? false) && is_array($r['data'] ?? null) ? ['ok' => true] + $r['data']
                : ['ok' => false, 'error' => (string)($r['error'] ?? '?')];
        }
    } catch (\Throwable $e) { $errors[] = $why('get_my_balance', $e); }
    // the older WhatsApp path: lookupCrmClient() over the index (stale 'bal' on every row) and the uCRM above, then
    // balanceAnswer(); then whole turns through handleAccountsChannel()
    $index = bs_wa_index();
    try {
        require_once $tree . '/lib/WaAutoReplyService.php';
        $wa = new WaAutoReplyService(bs_store(['client_search_index.json' => $index]), new \PDO('sqlite::memory:'), null, [], null);
        $p = new \ReflectionProperty(WaAutoReplyService::class, 'crm');
        $p->setAccessible(true);
        $p->setValue($wa, $crm);
        $lookup = new \ReflectionMethod(WaAutoReplyService::class, 'lookupCrmClient');
        $lookup->setAccessible(true);
        $answer = new \ReflectionMethod(WaAutoReplyService::class, 'balanceAnswer');
        $answer->setAccessible(true);
        foreach (BS_CLIENTS as $k => $c) {
            $client = $lookup->invoke($wa, $c['phone']);
            $out['waAnswer'][$k] = is_array($client)
                ? (array)$answer->invoke(null, (string)($client['name'] ?? 'Customer'), $client, 'UGX ', '')
                : ['error' => 'lookupCrmClient() identified nobody'];
        }
    } catch (\Throwable $e) { $errors[] = $why('the WhatsApp answer', $e); }
    try {
        require_once $tree . '/lib/WaAutoReplyService.php';
        $out['turns'] = bs_turns($tree, $index, $crm);
    } catch (\Throwable $e) { $errors[] = $why('the WhatsApp turns', $e); }
    // the Inbox API's and the support app's handlers, each run from its own source
    try {
        $apiFile = $tree . '/includes/api/api_whatsapp.php';
        $api = (string)file_get_contents($apiFile);
        $info = bs_cut($api, '    // ── wa_crm_client_info:', '    // ── wa_link_client:');
        $c360 = bs_cut($api, '    // ── wa_customer_360:', '    // ── wa_upload_media:');
        if ($info === null || $c360 === null) throw new \RuntimeException('the wa_crm_client_info or wa_customer_360 handler was not found exactly once');
        foreach (BS_CLIENTS as $k => $c) {
            $out['inboxApi'][$k] = bs_run_handler($info, $apiFile, 'wa_crm_client_info', ['client_id' => (string)$c['id']]);
            $r = bs_run_handler($c360, $apiFile, 'wa_customer_360', ['client_id' => (string)$c['id']], bs_store([]));
            $out['api360'][$k] = ['balance' => $r['balance'] ?? 'absent', 'balance_state' => $r['balance_state'] ?? 'absent',
                                  'name' => $r['name'] ?? 'absent', 'error' => $r['error'] ?? ''];
        }
    } catch (\Throwable $e) { $errors[] = $why('the Inbox and 360 APIs', $e); }
    // the pages: what each script draws for each state
    $cpFile = $tree . '/tabs/sales/collect_payment.php';
    $cp = (string)@file_get_contents($cpFile);
    try {
        $support = (string)file_get_contents($tree . '/pwa/support.html');
        $out['inboxPage'] = bs_inbox_draws((string)file_get_contents($tree . '/tabs/engage/wa_inbox.php'));
        $out['barPage'] = bs_bar_draws($support);
        $out['c360Page'] = bs_360_draws($support);
        $out['cpSearch'] = bs_cp_search_draws($cp);
        $out['cpCard'] = bs_cp_card_draws($cp);
        $out['cpCn'] = bs_cp_cn_draws($cp);
    } catch (\Throwable $e) { $errors[] = $why('the pages', $e); }
    // the collect-payment rows: the page's own PHP block (the index with an LTE subscriber merged in, then its
    // fallback), and the index API
    try {
        $rowsBlock = bs_cut($cp, '$_compactIdx  = [];', "?>\n<script>\nwindow.CRM_IDX");
        $syncFile = $tree . '/includes/api/api_crm_sync.php';
        $sync = (string)file_get_contents($syncFile);
        $idxApi = bs_cut($sync, "    if (\$act === 'client_search_index' && \$met === 'GET') {", '    // ─── sync_now_ajax:');
        if ($rowsBlock === null || $idxApi === null) throw new \RuntimeException('the collect-payment rows block or the client_search_index handler was not found exactly once');
        $rows = bs_cp_index();
        $cache = [];
        foreach ($rows as $row) if (array_key_exists('bal', $row)) $cache[] = ['id' => $row['id'], 'firstName' => 'Test', 'lastName' => substr($row['name'], 5), 'accountBalance' => $row['bal']];
        if (!@mkdir($lteDir, 0700) || file_put_contents($lteDir . '/lte_subscribers.json', json_encode([
                ['id' => 31, 'name' => 'Test Lte', 'phone' => '+256700000131', 'package_name' => 'Basic']])) === false) {
            throw new \RuntimeException('the LTE subscribers file could not be written');
        }
        $none = $lteDir . '/no-such-folder';
        $out['cpRows'] = bs_rows_by_id(bs_run_rows($rowsBlock, $cpFile, bs_store(['client_search_index.json' => $rows]), $lteDir));
        $out['cpFallback'] = bs_rows_by_id(bs_run_rows($rowsBlock, $cpFile, bs_store(['ucrm_clients_cache.json' => $cache]), $none));
        $out['idxApi'] = bs_rows_by_id(bs_run_handler($idxApi, $syncFile, 'client_search_index', [], bs_store(['client_search_index.json' => $rows])));
    } catch (\Throwable $e) {
        $errors[] = $why('the collect-payment rows', $e);
    } finally {
        @unlink($lteDir . '/lte_subscribers.json');
        @rmdir($lteDir);
    }
    // ShadowCompare: the balance verdict for every pair, and for the client neither side could read
    try {
        require_once $tree . '/lib/ShadowCompare.php';
        foreach (BS_SHADOW_LEGACY as $lg) {
            foreach (BS_SHADOW_TOOL as $tl) {
                $t = new CustomerDataTools(['status' => CustomerIdentity::IDENTIFIED, 'client_id' => 7],
                                           bs_gateway_row(7, ['status' => 'Active', 'balance' => $tl, 'currency' => 'UGX']));
                $f = ShadowCompare::compare('account', ['account' => ['balance' => $lg]], $t)['facts']['balance'];
                $out['shadow'][] = [$lg, $tl, $f['verdict'] . ':' . $f['why']];
            }
        }
        if ($gw === null) throw new \RuntimeException('no gateway: get_my_balance did not run');
        $t = new CustomerDataTools(['status' => CustomerIdentity::IDENTIFIED, 'client_id' => 15], $gw);
        $f = ShadowCompare::compare('account', ['account' => (array)($accounts['missing'] ?? [])], $t)['facts']['balance'];
        $out['shadowUnread'] = $f['verdict'] . ':' . $f['why'];
    } catch (\Throwable $e) { $errors[] = $why('ShadowCompare', $e); }
    $out['error'] = implode('; ', $errors);
    return $out;
}

/**
 * Section 3 for one reader, in a process of its own that has loaded nothing (--probe-load): its answer for the client
 * who owes, whether BalanceSign was there before the reader's file was, and where the class came from.
 */
function bs_load_data(string $tree, string $reader): array
{
    $out = ['preloaded' => class_exists('BalanceSign', false), 'answer' => null, 'from' => '', 'error' => ''];
    try {
        $owing = BS_CLIENTS['owing'];
        switch ($reader) {
            case 'getAccount':
                require_once $tree . '/lib/CrmApiClient.php';
                require_once $tree . '/lib/DishNetTools.php';
                $tools = new DishNetTools(null, [], $tree);
                $p = new \ReflectionProperty(DishNetTools::class, 'crm');
                $p->setAccessible(true);
                $p->setValue($tools, bs_crm(BS_CLIENTS));
                $r = $tools->getAccount((int)$owing['id']);
                $out['answer'] = $r['data']['balance_state'] ?? ('no state: ' . (string)($r['error'] ?? '?'));
                break;
            case 'the ACCOUNT block':
                require_once $tree . '/lib/DishNetAiBrain.php';
                $m = new \ReflectionMethod('DishNetAiBrain', 'dataBlock');
                $m->setAccessible(true);
                $acct = ['client_id' => 7, 'name' => 'Test Owing', 'balance' => -1234.5, 'owes' => true, 'in_credit' => false, 'balance_state' => 'owes'];
                $out['answer'] = bs_line((string)$m->invoke(new DishNetAiBrain(['claude_api_key' => 'bs-test-key']),
                                                           ['channel' => 'account', 'message' => 'x', 'account' => $acct]), '- Balance:');
                break;
            case 'get_my_balance':
                require_once $tree . '/lib/CrmApiClient.php';
                require_once $tree . '/lib/CustomerDataTools.php';
                require_once $tree . '/lib/UcrmCustomerDataGateway.php';
                $gw = new UcrmCustomerDataGateway(new UcrmGatewayHost(bs_crm(BS_CLIENTS), null));
                $r = (new CustomerDataTools(['status' => CustomerIdentity::IDENTIFIED, 'client_id' => (int)$owing['id']], $gw))->call('get_my_balance');
                $out['answer'] = $r['data']['state'] ?? ('no state: ' . (string)($r['error'] ?? '?'));
                break;
            case 'the WhatsApp answer':
                require_once $tree . '/lib/CrmApiClient.php';
                require_once $tree . '/lib/WaAutoReplyService.php';
                $wa = new WaAutoReplyService(bs_store(['client_search_index.json' => bs_wa_index()]), new \PDO('sqlite::memory:'), null, [], null);
                $p = new \ReflectionProperty(WaAutoReplyService::class, 'crm');
                $p->setAccessible(true);
                $p->setValue($wa, bs_crm(BS_CLIENTS));
                $lookup = new \ReflectionMethod(WaAutoReplyService::class, 'lookupCrmClient');
                $lookup->setAccessible(true);
                $answer = new \ReflectionMethod(WaAutoReplyService::class, 'balanceAnswer');
                $answer->setAccessible(true);
                $client = (array)$lookup->invoke($wa, $owing['phone']);
                $a = (array)$answer->invoke(null, (string)($client['name'] ?? 'Customer'), $client, 'UGX ', '');
                $out['answer'] = strpos((string)($a['reply'] ?? ''), 'your current balance is UGX 1,234.50.') !== false ? ($a['action'] ?? null) : bs_show($a);
                break;
            case 'ShadowCompare':
                require_once $tree . '/lib/ShadowCompare.php';
                $t = new CustomerDataTools(['status' => CustomerIdentity::IDENTIFIED, 'client_id' => 7],
                                           bs_gateway_row(7, ['status' => 'Active', 'balance' => 678.25, 'currency' => 'UGX']));
                $f = ShadowCompare::compare('account', ['account' => ['balance' => -1234.5]], $t)['facts']['balance'];
                $out['answer'] = $f['verdict'] . ':' . $f['why'];
                break;
            case 'the Inbox API':
            case 'the 360 API':
                require_once $tree . '/lib/CrmApiClient.php';
                $GLOBALS['BS_SVC'] = ['crm' => bs_crm(BS_CLIENTS)];
                $file = $tree . '/includes/api/api_whatsapp.php';
                $api = (string)file_get_contents($file);
                eval(bs_prelude($api, $file));   // the file's own top-level loads, as including it runs them
                $h = $reader === 'the Inbox API' ? bs_cut($api, '    // ── wa_crm_client_info:', '    // ── wa_link_client:')
                                                 : bs_cut($api, '    // ── wa_customer_360:', '    // ── wa_upload_media:');
                if ($h === null) throw new \RuntimeException('the handler was not found exactly once');
                $r = bs_run_handler($h, $file, $reader === 'the Inbox API' ? 'wa_crm_client_info' : 'wa_customer_360',
                                    ['client_id' => (string)$owing['id']], bs_store([]));
                $out['answer'] = $r['balance_state'] ?? bs_show($r);
                break;
            case 'the collect-payment rows':
                $file = $tree . '/tabs/sales/collect_payment.php';
                $block = bs_cut((string)file_get_contents($file), '$_compactIdx  = [];', "?>\n<script>\nwindow.CRM_IDX");
                if ($block === null) throw new \RuntimeException('the rows block was not found exactly once');
                $rows = bs_rows_by_id(bs_run_rows($block, $file, bs_store(['client_search_index.json' => bs_cp_index()]),
                                                  rtrim(sys_get_temp_dir(), '/') . '/bs-no-such-folder-' . getmypid()));
                $out['answer'] = $rows[BS_CP_ROWS['owing']['id']]['bal_state'] ?? bs_show($rows);
                break;
            case 'the index API':
                $file = $tree . '/includes/api/api_crm_sync.php';
                $h = bs_cut((string)file_get_contents($file), "    if (\$act === 'client_search_index' && \$met === 'GET') {", '    // ─── sync_now_ajax:');
                if ($h === null) throw new \RuntimeException('the client_search_index handler was not found exactly once');
                $rows = bs_rows_by_id(bs_run_handler($h, $file, 'client_search_index', [], bs_store(['client_search_index.json' => bs_cp_index()])));
                $out['answer'] = $rows[BS_CP_ROWS['owing']['id']]['bal_state'] ?? bs_show($rows);
                break;
            default:
                throw new \RuntimeException('no such reader: ' . $reader);
        }
    } catch (\Throwable $e) {
        $out['error'] = get_class($e) . ': ' . $e->getMessage() . ' @ ' . basename($e->getFile()) . ':' . $e->getLine();
    }
    if (class_exists('BalanceSign', false)) $out['from'] = (string)(new \ReflectionClass('BalanceSign'))->getFileName();
    return $out;
}

/**
 * The probe over $tree: sections 1 and 2 in one process of its own (sleep() disabled there, for the WhatsApp turns), and
 * section 3 in nine more, one per reader. $self is this test file, whose --probe and --probe-load modes are run.
 */
function bs_probe_run(string $tree, string $self = __FILE__): array
{
    $run = function (string $args): array {
        $o = [];
        exec(escapeshellarg(PHP_BINARY) . ' ' . $args . ' 2>&1', $o);
        $j = json_decode((string)end($o), true);
        return is_array($j) ? $j : ['error' => 'the process answered no JSON: ' . substr(implode("\n", $o), -600)];
    };
    $p = $run('-d disable_functions=sleep ' . escapeshellarg($self) . ' --probe ' . escapeshellarg($tree));
    foreach (array_keys(BS_LOAD) as $reader) {
        $p['load'][$reader] = $run(escapeshellarg($self) . ' --probe-load ' . escapeshellarg($tree) . ' ' . escapeshellarg($reader));
    }
    return $p;
}

function bs_eqf($x, float $want): bool { return (is_int($x) || is_float($x)) && abs((float)$x - $want) < 1e-9; }

function bs_show($v): string
{
    return substr((string)json_encode($v, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE | JSON_PRESERVE_ZERO_FRACTION
        | JSON_INVALID_UTF8_SUBSTITUTE), 0, 600);
}

/** The balance verdict 5.18.108's ShadowCompare gave for these two values: its why() and its own copy of the old thresholds, frozen here. */
function bs_shadow_109(float $legacy, ?float $tool): string
{
    $b = (float)($tool ?? 0);   // its why() read a missing amount as 0, and 5.18.108's get_my_balance gave 0.0 for none
    $bucket = function (float $a): string { return $a > 0.01 ? 'owed' : ($a < -0.01 ? 'credit' : 'clear'); };
    if ($bucket($legacy) !== $bucket($b)) return 'differ:sign';
    return round($legacy, 2) === round($b, 2) ? 'same:' : 'differ:amount';
}

/** Each reader's PHP code in the tree's own files, comments taken out; null where its place is not found exactly once. */
function bs_regions(string $tree): array
{
    $at = [
        'getAccount'            => ['lib/DishNetTools.php', 'public function getAccount(', 'public function getInvoices('],
        'the ACCOUNT block'     => ['lib/DishNetAiBrain.php', '$d .= "\nACCOUNT:\n";', '$inv = $acct[\'invoice\']'],
        'get_my_balance'        => ['lib/CustomerDataTools.php', 'private function get_my_balance()', 'private function get_my_last_payment()'],
        'the WhatsApp answer'   => ['lib/WaAutoReplyService.php', 'private function accountsBalance(', 'private function accountsLastPayment('],
        'the Inbox API'         => ['includes/api/api_whatsapp.php', '// ── wa_crm_client_info:', '// ── wa_link_client:'],
        'the 360 API'           => ['includes/api/api_whatsapp.php', '// ── wa_customer_360:', '// ── wa_upload_media:'],
        'the collect-payment rows' => ['tabs/sales/collect_payment.php', '$_compactIdx  = [];', "?>\n<script>\nwindow.CRM_IDX"],
        'the index API'         => ['includes/api/api_crm_sync.php', "if (\$act === 'client_search_index' && \$met === 'GET') {", '// ─── sync_now_ajax:'],
        'ShadowCompare'         => ['lib/ShadowCompare.php', 'private static function state(', 'private static function floatOrNull('],
    ];
    $out = [];
    foreach ($at as $name => [$rel, $from, $to]) {
        $part = bs_cut((string)@file_get_contents($tree . '/' . $rel), $from, $to);
        if ($part === null) { $out[$name] = null; continue; }
        $code = '';
        foreach (token_get_all('<?php ' . $part) as $tk) {
            if (is_array($tk) && in_array($tk[0], [T_COMMENT, T_DOC_COMMENT], true)) continue;
            $code .= is_array($tk) ? $tk[1] : $tk;
        }
        $out[$name] = $code;
    }
    return $out;
}

/** Why a reader's PHP code is not reading the one rule, or ''. */
function bs_compares(string $code): string
{
    if (strpos($code, '0.01') !== false) return 'it carries the threshold 0.01 itself';
    $why = bs_php_compares($code);
    if ($why !== '') return $why;
    if (strpos($code, 'BalanceSign::') === false) return 'it does not ask BalanceSign';
    return '';
}

/** The section titles whose cases do not hang on the probe of sections 1 and 2: each loads its own process, or reads the tree. */
function bs_independent(string $title): bool
{
    return strpos($title, '3.') === 0 || strpos($title, '4.') === 0;
}

/** Sections 1–4, as a function of the probe's answer and the tree, so a weakened copy runs the very same cases. */
function bs_cases(array $p, string $tree): array
{
    $err = (string)($p['error'] ?? 'no answer from the probe');
    $s1 = [[$err === '', 'the probe ran every reader to its end', $err]];
    foreach (BS_RULE as $i => [$v, $want]) {
        $r = (array)($p['rule'][$i] ?? []);
        $s1[] = [($r['state'] ?? null) === $want && ($r['stateOf'] ?? null) === $want && ($r['owes'] ?? null) === ($want === 'owes')
                 && ($r['in_credit'] ?? null) === ($want === 'in_credit'), "the rule: {$v} is {$want}, by state() and stateOf() alike", bs_show($r)];
    }
    $s1[] = [($p['ruleNull'] ?? null) === 'unknown' && ($p['ruleUnknown'] ?? null) === 'unknown',
             'the rule: a balance not read (null) is unknown, never clear', bs_show([$p['ruleNull'] ?? null, $p['ruleUnknown'] ?? null])];
    $o = (array)($p['rule'][0] ?? []);
    $c = (array)($p['rule'][8] ?? []);
    $s1[] = [bs_eqf($o['owed'] ?? null, 1234.5) && bs_eqf($o['credit'] ?? null, 0.0), 'the rule: a balance of -1234.5 is 1234.5 owed and no credit', bs_show($o)];
    $s1[] = [bs_eqf($c['credit'] ?? null, 678.25) && bs_eqf($c['owed'] ?? null, 0.0), 'the rule: a balance of 678.25 is 678.25 in credit and nothing owed', bs_show($c)];

    $s2 = [];
    $inbox = (array)($p['inboxPage'] ?? []);
    $bar = (array)($p['barPage'] ?? []);
    $sheet = (array)($p['c360Page'] ?? []);
    foreach (BS_CLIENTS as $k => $cl) {
        $w = BS_WANT[$k];
        $who = BS_WHO[$k];
        // getAccount
        $g = (array)($p['getAccount'][$k] ?? []);
        if ($w['getAccount'] === null) {
            $s2[] = [($g['ok'] ?? null) === false, "getAccount: {$who} gives no answer, so no flags at all", bs_show($g)];
        } else {
            $wa = $w['getAccount'];
            $s2[] = [($g['ok'] ?? false) === true && ($g['owes'] ?? null) === $wa['owes'] && ($g['in_credit'] ?? null) === $wa['in_credit']
                     && ($g['balance_state'] ?? null) === $wa['balance_state'],
                     "getAccount: {$who} is " . ($wa['owes'] ? 'owes' : ($wa['in_credit'] ? 'in credit' : 'neither owes nor in credit'))
                     . ", balance_state '{$wa['balance_state']}'", bs_show($g)];
            $s2[] = [bs_eqf($g['balance'] ?? null, $wa['balance']), "getAccount: {$who} keeps 'balance' as it was ({$wa['balance']}), its sign unchanged", bs_show($g)];
        }
        // the ACCOUNT block
        $line = (string)($p['accountBlock'][$k] ?? 'absent');
        $s2[] = [$line === $w['block'], "ACCOUNT block: {$who} " . ($w['block'] === '' ? 'gives no balance line' : "reads '{$w['block']}'"), $line];
        // get_my_balance
        $b = (array)($p['getMyBalance'][$k] ?? []);
        if ($w['gmb'] === null) {
            $s2[] = [($b['ok'] ?? null) === false && ($b['error'] ?? '') === 'not found', "get_my_balance: {$who} is 'not found', never a state", bs_show($b)];
        } else {
            $amountOk = $w['gmb']['amount'] === null ? array_key_exists('amount', $b) && $b['amount'] === null : bs_eqf($b['amount'] ?? null, (float)$w['gmb']['amount']);
            $s2[] = [($b['ok'] ?? false) === true && ($b['state'] ?? null) === $w['gmb']['state'], "get_my_balance: {$who} is '{$w['gmb']['state']}'", bs_show($b)];
            $s2[] = [$amountOk && ($b['currency'] ?? null) === 'UGX' && count($b) === 4,
                     "get_my_balance: {$who} carries " . ($w['gmb']['amount'] === null ? 'no amount (null)' : "uCRM's amount, its sign unchanged") . ', the currency, and three fields', bs_show($b)];
        }
        // the older WhatsApp answer
        $t = (array)($p['waAnswer'][$k] ?? []);
        [$must, $mustNot, $action, $says] = BS_WA[$k];
        $reply = (string)($t['reply'] ?? '');
        $ok = $reply !== '' && ($t['action'] ?? null) === $action;
        foreach ($must as $x) $ok = $ok && strpos($reply, $x) !== false;
        foreach ($mustNot as $x) $ok = $ok && stripos($reply, $x) === false;
        $s2[] = [$ok, "WhatsApp answer: {$who} {$says} (action {$action})", bs_show($t)];
        // the two APIs
        foreach (['inboxApi' => 'Inbox API', 'api360' => '360 API'] as $key => $label) {
            $a = (array)($p[$key][$k] ?? []);
            $s2[] = [($a['balance_state'] ?? null) === $w['api'] && bs_eqf($a['balance'] ?? null, $w['api_balance']),
                     "{$label}: {$who} is balance_state '{$w['api']}', with 'balance' kept as it was", bs_show($a)];
        }
        // the three staff views, end to end: the API's state, then what the page draws for it
        $st = (string)($p['inboxApi'][$k]['balance_state'] ?? '');
        $s2[] = [bs_drawn($inbox, $st) === BS_INBOX_DRAW[$w['api']], "Inbox header, end to end: {$who} is shown '" . BS_INBOX_DRAW[$w['api']]['text'] . "' in "
                 . BS_INBOX_DRAW[$w['api']]['colour'] . ', drawn whole: ' . BS_INBOX_DRAW[$w['api']]['expr'], bs_show(['state' => $st, 'drawn' => bs_drawn($inbox, $st)])];
        $s2[] = [bs_drawn($bar, $st) === BS_BAR_DRAW[$w['api']], "support CRM bar, end to end: {$who} is the chip '" . BS_BAR_DRAW[$w['api']]['text'] . "', "
                 . BS_BAR_DRAW[$w['api']]['class'], bs_show(['state' => $st, 'drawn' => bs_drawn($bar, $st)])];
        $st360 = (string)($p['api360'][$k]['balance_state'] ?? '');
        $s2[] = [bs_drawn($sheet, $st360) === BS_360_DRAW[$w['api']], "support 360 sheet, end to end: {$who} shows " . BS_360_DRAW[$w['api']]['text'] . ', '
                 . BS_360_DRAW[$w['api']]['class'], bs_show(['state' => $st360, 'drawn' => bs_drawn($sheet, $st360)])];
    }
    // the older WhatsApp path hands its record whole to the two methods run above
    $waSrc = (string)@file_get_contents($tree . '/lib/WaAutoReplyService.php');
    $wa = bs_cut($waSrc, 'private function accountsBalance(', 'private static function balanceAnswer(');
    $s2[] = [$wa !== null && strpos($wa, '$client = $this->lookupCrmClient($phone);') !== false
             && substr_count($wa, 'self::balanceAnswer($name, $client, $cur, $svcLine)') === 1
             && strpos($wa, "'action' => \$answer['action']") !== false && preg_match('/\[\'(?:accountBalance|balance|bal)\'\]/', $wa) !== 1,
             'WhatsApp answer: accountsBalance() hands lookupCrmClient()\'s record whole to balanceAnswer(), reads no balance itself, and answers its action', ''];
    // the older WhatsApp path's turns: an unread balance is handed to the accounts team, as "4" hands it from the menu but
    // with no field-engineer job and no WhatsApp to him
    $turns = (array)($p['turns'] ?? []);
    $four = (array)($turns['accounts_menu_sent, "4", failed'] ?? []);
    foreach (BS_TURNS as $label => [$state, $text, $who, $kind]) {
        $t = (array)($turns[$label] ?? []);
        $phone = BS_CLIENTS[$who]['phone'];
        $reply = (string)($t['reply'] ?? '');
        $eng = count(array_filter((array)($t['sent'] ?? []), function ($s) { return $s === ['support', BS_ENGINEER['phone']]; }));
        $own = array_values(array_filter((array)($t['sent'] ?? []), function ($s) { return $s !== ['support', BS_ENGINEER['phone']]; }));
        $four4 = array_values(array_filter((array)($four['sent'] ?? []), function ($s) { return $s !== ['support', BS_ENGINEER['phone']]; }));
        $base = ($t['error'] ?? 'no answer') === '' && $own === [['accounts', $phone]];
        if ($kind === 'hand') {
            $ok = $base && ($t['action'] ?? null) === 'balance_unavailable' && ($t['state_after'] ?? null) === 'needs_human'
                  && ($t['alerts'] ?? null) === ['wa_escalation_accounts'];
            foreach (BS_WA[$who][0] as $x) $ok = $ok && strpos($reply, $x) !== false;
            foreach (BS_WA[$who][1] as $x) $ok = $ok && stripos($reply, $x) === false;
            $s2[] = [$ok, "WhatsApp turn, {$state} (\"{$text}\"): " . BS_WHO[$who] . ' is handed to the accounts team — needs_human, one staff alert,'
                     . ' one reply on the accounts line saying a member of the team will reply here; no figure, never clear, never "send 4"', bs_show($t)];
            $s2[] = [$base && ($four['error'] ?? 'x') === '' && ($t['state_after'] ?? 1) === ($four['state_after'] ?? 2)
                     && ($t['alerts'] ?? 1) === ($four['alerts'] ?? 2) && array_column($own, 0) === array_column($four4, 0),
                     "WhatsApp turn, {$state} (\"{$text}\"): the hand-over is the one \"4\" makes from the menu — the same state after, the same staff alert, the same line",
                     bs_show(['this' => $t, '4' => $four])];
            $eng4 = count(array_filter((array)($four['sent'] ?? []), function ($s) { return $s === ['support', BS_ENGINEER['phone']]; }));
            $s2[] = [$base && ($t['jobs'] ?? null) === 0 && $eng === 0 && ($four['jobs'] ?? null) === 1 && $eng4 === 1,
                     "WhatsApp turn, {$state} (\"{$text}\"): the accounts alert only — no uCRM job for the field engineer and no WhatsApp to him, where \"4\" files one and sends one (the owner, 28 Dec)",
                     bs_show(['jobs' => $t['jobs'] ?? null, 'engineer' => $eng, '4 jobs' => $four['jobs'] ?? null, '4 engineer' => $eng4])];
            $esc = false;
            foreach (BS_ESCALATION as $x) $esc = $esc || substr($reply, -strlen($x)) === $x;
            $s2[] = [$base && $esc && substr_count($reply, 'A member of the accounts team will reply to you here. ') === 1,
                     "WhatsApp turn, {$state} (\"{$text}\"): the reply ends with the time-of-day escalation line, after the approved text",
                     bs_show(['reply' => $reply])];
        } elseif ($kind === 'four') {
            $s2[] = [$base && ($t['action'] ?? null) === 'escalated' && ($t['state_after'] ?? null) === 'needs_human' && ($t['alerts'] ?? null) === ['wa_escalation_accounts']
                     && strpos($reply, 'Sure, let me connect you with our accounts team.') === 0,
                     'WhatsApp turn, control: "4" from the accounts menu hands over as it always did — needs_human, one staff alert, one reply', bs_show($t)];
            $s2[] = [$base && ($t['jobs'] ?? null) === 1 && $eng === 1,
                     'WhatsApp turn, control: "4" files its uCRM job for the field engineer and sends him his WhatsApp as it always did — one POST to the fake uCRM, one message to the engineer', bs_show($t)];
        } else {
            $s2[] = [$base && ($t['action'] ?? null) === 'balance_lookup' && ($t['state_after'] ?? null) === $state && ($t['alerts'] ?? null) === []
                     && strpos($reply, 'your current balance is UGX 1,234.50.') !== false && ($t['jobs'] ?? null) === 0 && $eng === 0,
                     "WhatsApp turn, control: in state {$state} " . BS_WHO[$who] . " is answered with the balance and not handed over — the state stays {$state}, no staff alert",
                     bs_show($t)];
        }
    }
    $hand = bs_cut($waSrc, 'private function handToAccounts(', "\n    }\n");
    $s2[] = [substr_count($waSrc, '$this->handToAccounts(') === 2 && $hand !== null
             && strpos($hand, "\$this->updateConvState(\$conv['id'], 'needs_human');") !== false
             && strpos($hand, "\$this->alertStaff('accounts', ") !== false && strpos($hand, "\$this->sendReply(\$phone, \$reply, 'accounts', ") !== false,
             'WhatsApp answer: "4" and a balance that could not be read share one hand-over, handToAccounts()', ''];
    // the pages' own rules
    foreach (['Inbox header' => $inbox, 'support CRM bar' => $bar, 'support 360 sheet' => $sheet] as $label => $pg) {
        $s2[] = [($pg['found'] ?? false) === true && ($pg['reads_state'] ?? false) === true && ($pg['positive'] ?? false) === true && ($pg['compares'] ?? true) === false,
                 "{$label}: the script draws from balance_state ('unknown' when absent), shows the amount as a positive figure and compares no balance", bs_show($pg)];
    }
    $s2[] = [($bar['pushed'] ?? false) === true && ($sheet['shown'] ?? false) === true, 'support app: the chip is pushed and the 360 figure is set from the drawn state', ''];
    // the collect-payment rows: the page's PHP block (the index with an LTE row, its fallback) and the index API
    $search = (array)($p['cpSearch'] ?? []);
    $card = (array)($p['cpCard'] ?? []);
    $cn = (array)($p['cpCn'] ?? []);
    foreach (BS_CP_ROWS as $k => $r) {
        $id = $r['id'];
        $from = $r['src'] === 'lte' ? ['cpRows' => 'collect-payment page'] : ['cpRows' => 'collect-payment page', 'idxApi' => 'index API'];
        foreach ($from as $key => $label) {
            $row = $p[$key][$id] ?? null;
            $balKept = $r['bal'] === null ? ($row['bal'] ?? null) === 'absent' : bs_eqf($row['bal'] ?? null, (float)$r['bal']);
            $s2[] = [is_array($row) && ($row['bal_state'] ?? null) === $r['state'] && $balKept, "{$label}: {$r['who']} is bal_state '{$r['state']}', with 'bal' as it was", bs_show($row)];
        }
        if ($r['src'] === 'index' && $r['bal'] !== null) {
            $row = $p['cpFallback'][$id] ?? null;
            $s2[] = [is_array($row) && ($row['bal_state'] ?? null) === $r['state'], "collect-payment page, the empty-index fallback: {$r['who']} is bal_state '{$r['state']}'", bs_show($row)];
        }
        $st = (string)($p['cpRows'][$id]['bal_state'] ?? '');
        $s2[] = [bs_drawn($search, $st) === BS_CP_SEARCH_DRAW[$r['state']], "collect-payment search, end to end: {$r['who']} is labelled '"
                 . BS_CP_SEARCH_DRAW[$r['state']]['word'] . "' in " . BS_CP_SEARCH_DRAW[$r['state']]['colour'], bs_show(['state' => $st, 'drawn' => bs_drawn($search, $st)])];
        $s2[] = [bs_drawn($card, $st) === BS_CP_CARD_DRAW[$r['state']], "collect-payment card, end to end: {$r['who']} is shown '"
                 . BS_CP_CARD_DRAW[$r['state']]['word'] . "' in " . BS_CP_CARD_DRAW[$r['state']]['colour'], bs_show(['state' => $st, 'drawn' => bs_drawn($card, $st)])];
        $s2[] = [bs_drawn($cn, $st) === BS_CP_CN_DRAW[$r['state']], "credit-note search, end to end: {$r['who']} is followed by " . BS_CP_CN_DRAW[$r['state']],
                 bs_show(['state' => $st, 'drawn' => bs_drawn($cn, $st)])];
    }
    $s2[] = [($search['found'] ?? false) === true && ($search['reads_state'] ?? false) === true && ($search['positive'] ?? false) === true && ($search['compares'] ?? true) === false,
             'collect-payment search: the script draws from bal_state (\'unknown\' when absent), shows the amount as a positive figure and compares no balance', bs_show($search)];
    $s2[] = [($card['found'] ?? false) === true && ($card['reads_state'] ?? false) === true && ($card['positive'] ?? false) === true && ($card['compares'] ?? true) === false,
             'collect-payment card: the script draws from the state it is handed (\'unknown\' when none), shows the amount as a positive figure and compares no balance', bs_show($card)];
    $s2[] = [($cn['found'] ?? false) === true && ($cn['reads_state'] ?? false) === true && ($cn['positive'] ?? false) === true && ($cn['shown'] ?? false) === true
             && ($cn['raw'] ?? true) === false && ($cn['compares'] ?? true) === false,
             'credit-note search: the script draws from bal_state (\'unknown\' when absent), shows a positive figure, never the raw signed one, and compares no balance', bs_show($cn)];
    $s2[] = [($search['passes'] ?? false) === true && ($card['picked'] ?? false) === true && ($card['takes'] ?? false) === true,
             'collect-payment: the picked row\'s bal_state travels to the card (crmPickResult, cpSelectCustomer)', bs_show([$search['passes'] ?? null, $card['picked'] ?? null, $card['takes'] ?? null])];
    // ShadowCompare: every verdict is 5.18.108's
    $grid = (array)($p['shadow'] ?? []);
    $moved = [];
    foreach ($grid as [$lg, $tl, $v]) {
        $want = bs_shadow_109((float)$lg, $tl === null ? null : (float)$tl);
        if ($v !== $want) $moved[] = "{$lg} vs " . ($tl === null ? 'none' : $tl) . ": {$v}, 5.18.108 {$want}";
    }
    $n = count(BS_SHADOW_LEGACY) * count(BS_SHADOW_TOOL);
    $s2[] = [count($grid) === $n && $moved === [], "ShadowCompare: every balance verdict over {$n} pairs is 5.18.108's", implode('; ', array_slice($moved, 0, 6)) ?: (string)count($grid)];
    $kinds = array_unique(array_column($grid, 2));
    sort($kinds);
    $s2[] = [$kinds === ['differ:amount', 'differ:sign', 'same:'], 'ShadowCompare: control — the grid holds a same, a sign and an amount verdict', bs_show($kinds)];
    $s2[] = [($p['shadowUnread'] ?? null) === 'same:', 'ShadowCompare: a balance neither side could read is \'same\', as in 5.18.108', (string)($p['shadowUnread'] ?? '')];

    // each reader loads BalanceSign itself, in a process that loaded nothing first
    $s3 = [];
    $want = realpath($tree . '/lib/BalanceSign.php');
    foreach (BS_LOAD as $reader => [$rel, $answer]) {
        $l = (array)($p['load'][$reader] ?? []);
        $from = (string)($l['from'] ?? '');
        $s3[] = [($l['error'] ?? 'no answer') === '' && ($l['preloaded'] ?? true) === false && ($l['answer'] ?? null) === $answer
                 && $from !== '' && $want !== false && realpath($from) === $want,
                 "loads BalanceSign itself: {$reader} ({$rel}), in a process that loaded nothing first, reads the client who owes as '{$answer}', with lib/BalanceSign.php",
                 bs_show($l)];
    }

    // one rule: the detector's own cases, then every reader's region and every page
    $s4 = [];
    foreach (BS_DETECTOR as [$lang, $code, $flag, $what]) {
        $why = $lang === 'js' ? bs_js_compares($code, false) : bs_php_compares($code);
        $s4[] = [($why !== '') === $flag, 'the detector (' . $lang . '): ' . ($flag ? 'flags ' : 'does not flag ') . $what, $why === '' ? 'not flagged' : $why];
    }
    foreach (bs_regions($tree) as $name => $code) {
        $why = $code === null ? 'its place was not found exactly once' : bs_compares($code);
        $s4[] = [$why === '', "one rule: {$name} asks BalanceSign and compares no balance itself", $why];
    }
    foreach (['tabs/engage/wa_inbox.php', 'pwa/support.html', 'tabs/sales/collect_payment.php'] as $rel) {
        $src = (string)@file_get_contents($tree . '/' . $rel);
        $why = $src === '' ? 'not found' : bs_js_compares($src, false, false);
        $s4[] = [$why === '', "one rule: {$rel} compares no balance field with anything, anywhere", $why];
    }
    return ['1. The rule (lib/BalanceSign.php): below zero owes, above zero in credit, a cent either side clear, a balance not read unknown' => $s1,
            '2. Every reader, for a client who owes, one in credit, one clear, one whose read failed and one whose answer carried no balance' => $s2,
            '3. Each reader loads BalanceSign itself, in a process of its own that loaded nothing first' => $s3,
            '4. One rule: no reader carries the threshold or compares the balance itself, directly, through a call or through a variable' => $s4];
}

/** The failed cases: words => [section title, detail]. */
function bs_failed(array $sections): array
{
    $failed = [];
    foreach ($sections as $title => $triples) foreach ($triples as [$ok, $m, $d]) if (!$ok) $failed[$m] = [$title, (string)$d];
    return $failed;
}

/**
 * Whether a weakened copy was caught: every one of $wheres (the start of a case's words) failed; the probe of sections 1
 * and 2 crashed only if the copy says it does ($crashes) — a crash fails every case there, so it judges no reader — and
 * then only by cases that do not hang on that probe. The cases that caught it, by name.
 */
function bs_judge(array $sections, array $wheres, bool $crashes): array
{
    $failed = bs_failed($sections);
    $probe = 'the probe ran every reader to its end';
    $crashed = isset($failed[$probe]);
    if ($crashed && !$crashes) return ['caught' => false, 'why' => 'the probe crashed, so no reader was judged: ' . $failed[$probe][1], 'by' => []];
    if (!$crashed && $crashes) return ['caught' => false, 'why' => 'the copy says it crashes the probe, and it did not', 'by' => []];
    $by = [];
    $missed = [];
    foreach ($wheres as $w) {
        $hit = null;
        foreach ($failed as $m => [$title]) if (strpos($m, $w) === 0 && $m !== $probe && (!$crashed || bs_independent($title))) { $hit = $m; break; }
        if ($hit === null) $missed[] = $w; else $by[] = $hit;
    }
    if ($wheres === [] || $missed !== []) return ['caught' => false, 'why' => 'not caught by: ' . implode('; ', $missed ?: ['(no case named)']), 'by' => $by];
    return ['caught' => true, 'why' => '', 'by' => $by];
}

/**
 * The judge's own cases, on made-up verdicts: a copy whose case failed only because the probe stopped is not caught; a
 * copy that says it stops the probe is caught only by a case of a process of its own (section 3) or of the tree (4); one
 * that says so and does not stop it is not caught; and the control — a copy whose own case failed, the probe whole.
 */
function bs_judge_self(): array
{
    $probe = 'the probe ran every reader to its end';
    $stopped = ['1. x' => [[false, $probe, 'stopped'], [true, 'the rule: y', '']],
                '2. x' => [[false, 'getAccount: the client who owes', 'nothing was read']],
                '3. x' => [[false, 'loads BalanceSign itself: getAccount', 'Error']],
                '4. x' => [[true, 'one rule: getAccount', '']]];
    $whole = ['1. x' => [[true, $probe, '']], '2. x' => [[false, 'getAccount: the client who owes', 'owes']], '3. x' => [], '4. x' => [[true, 'one rule: getAccount', '']]];
    $out = [];
    $j = bs_judge($stopped, ['getAccount: the client who owes'], false);
    $out[] = [$j['caught'] === false && strpos($j['why'], 'the probe crashed') === 0,
              'the judge: a copy that stops the probe without saying so is not caught, though its named case failed', bs_show($j)];
    $j = bs_judge($stopped, ['getAccount: the client who owes'], true);
    $out[] = [$j['caught'] === false, 'the judge: a copy that stops the probe is not caught by a case that hangs on that probe', bs_show($j)];
    $j = bs_judge($stopped, ['loads BalanceSign itself: getAccount'], true);
    $out[] = [$j['caught'] === true && $j['by'] === ['loads BalanceSign itself: getAccount'],
              'the judge: a copy that stops the probe, as it says, is caught by a case run in a process of its own', bs_show($j)];
    $j = bs_judge($whole, ['getAccount: the client who owes'], true);
    $out[] = [$j['caught'] === false, 'the judge: a copy that says it stops the probe, and does not, is not caught', bs_show($j)];
    $j = bs_judge($whole, ['one rule: getAccount'], false);
    $out[] = [$j['caught'] === false, 'the judge: a copy whose named case passed is not caught', bs_show($j)];
    $j = bs_judge($whole, ['getAccount: the client who owes'], false);
    $out[] = [$j['caught'] === true && $j['by'] === ['getAccount: the client who owes'],
              'the judge: control — a copy whose own case failed, the probe whole, is caught by that case', bs_show($j)];
    return $out;
}

/** What the probe reads, copied into a folder of its own: lib/, the tenant profiles, and the five files it reads. */
function bs_tree(string $root): string
{
    $t = rtrim(sys_get_temp_dir(), '/') . '/bs-tree-' . getmypid() . '-' . bin2hex(random_bytes(3));
    foreach (['includes/api', 'tabs/engage', 'tabs/sales', 'pwa'] as $d) @mkdir($t . '/' . $d, 0700, true);
    foreach (['lib', 'profiles'] as $d) {
        if (is_dir($root . '/' . $d)) exec('cp -R ' . escapeshellarg($root . '/' . $d) . ' ' . escapeshellarg($t . '/'));
    }
    foreach (['includes/api/api_whatsapp.php', 'includes/api/api_crm_sync.php', 'tabs/engage/wa_inbox.php',
              'tabs/sales/collect_payment.php', 'pwa/support.html'] as $rel) {
        copy($root . '/' . $rel, $t . '/' . $rel);
    }
    return $t;
}

/**
 * The weakened copies: name => [[[file, anchor, replacement], …], [the start of each case that must fail], stops]. A copy
 * that stops the probe of sections 1 and 2 says so (true), and must then be caught by sections 3 or 4. The deletion of
 * the WhatsApp path's and ShadowCompare's own load is not among them: each requires CustomerDataTools.php first, which
 * loads BalanceSign, so that line deleted leaves them reading the rule; misdirected, it stops them, and is caught.
 */
function bs_mutants(): array
{
    $oldJs = <<<'JS'
            var bal=parseFloat(info.balance||0);
            var parts=[];
            if(bal>0.01) parts.push('<span style="color:#dc2626;font-weight:700;">Owes ' + <?= json_encode(dn_cur($config)) ?> +bal.toFixed(2)+'</span>');
            else if(bal<-0.01) parts.push('<span style="color:#16a34a;">Credit ' + <?= json_encode(dn_cur($config)) ?> +Math.abs(bal).toFixed(2)+'</span>');
            else parts.push('<span style="color:#16a34a;">$0 — clear</span>');
JS;
    $newJs = <<<'JS'
            var st=String(info.balance_state||'unknown');
            var amt=Math.abs(parseFloat(info.balance||0)).toFixed(2);
            var parts=[];
            if(st==='owes') parts.push('<span style="color:#dc2626;font-weight:700;">Owes ' + <?= json_encode(dn_cur($config)) ?> +amt+'</span>');
            else if(st==='in_credit') parts.push('<span style="color:#16a34a;">Credit ' + <?= json_encode(dn_cur($config)) ?> +amt+'</span>');
            else if(st==='clear') parts.push('<span style="color:#16a34a;">$0 — clear</span>');
            else parts.push('<span style="color:#94a3b8;">balance not available</span>');
JS;
    $cnNew = <<<'JS'
        var cnBal = ' · balance not available';
        if (cnSt === 'owes')           cnBal = ' · ' + <?= json_encode(dn_cur($config)) ?> + cnAmt + ' owes';
        else if (cnSt === 'in_credit') cnBal = ' · ' + <?= json_encode(dn_cur($config)) ?> + cnAmt + ' credit';
        else if (cnSt === 'clear')     cnBal = '';
        div.innerHTML = '<strong>' + c.name + '</strong> <span style="color:#94a3b8;font-size:11px;">CRM #' + c.id + cnBal + '</span>';
JS;
    $cnOld = <<<'JS'
        div.innerHTML = '<strong>' + c.name + '</strong> <span style="color:#94a3b8;font-size:11px;">CRM #' + c.id + (c.bal ? ' · ' + <?= json_encode(dn_cur($config)) ?> + c.bal : '') + '</span>';
JS;
    $flags = "'owes'         => \$state === BalanceSign::OWES,\n                'in_credit'    => \$state === BalanceSign::IN_CREDIT,";
    $owes  = "public static function owes(float \$accountBalance): bool\n    {\n        return \$accountBalance < -self::EPSILON;";
    $cred  = "public static function inCredit(float \$accountBalance): bool\n    {\n        return \$accountBalance > self::EPSILON;";
    $live  = 'is_numeric($raw) ? (float)$raw : null;';
    $rowState = "BalanceSign::stateOf(is_numeric(\$_r['bal'] ?? null) ? (float)\$_r['bal'] : null)";
    $lazyLib = "if (!class_exists('BalanceSign')) require_once __DIR__ . '/BalanceSign.php';\n";
    $lazyApi = "if (!class_exists('BalanceSign')) require_once dirname(__DIR__, 2) . '/lib/BalanceSign.php';\n";
    $topLib = "require_once __DIR__ . '/BalanceSign.php';";
    $topApi = "require_once dirname(__DIR__, 2) . '/lib/BalanceSign.php';      // 5.18.109";
    $handed = ['WhatsApp turn, new ("what is my balance"): the client whose uCRM read failed is handed',
               'WhatsApp turn, bot_replied ("how much do I owe"): the client whose uCRM answer carried no balance is handed',
               'WhatsApp turn, accounts_menu_sent ("1"): the client whose uCRM read failed is handed',
               'WhatsApp turn, accounts_menu_sent ("balance please"): the client whose uCRM answer carried no balance is handed'];
    $first = ['getAccount: the client who owes', 'ACCOUNT block: the client who owes', 'get_my_balance: the client who owes',
              'WhatsApp answer: the client who owes', 'WhatsApp turn, control: in state new the client who owes', 'Inbox API: the client who owes',
              '360 API: the client who owes', 'Inbox header, end to end: the client who owes', 'support CRM bar, end to end: the client who owes',
              'support 360 sheet, end to end: the client who owes', 'collect-payment page: the row that owes', 'index API: the row that owes',
              'collect-payment search, end to end: the row that owes', 'collect-payment card, end to end: the row that owes',
              'credit-note search, end to end: the row that owes'];
    $unread = array_merge(['the rule: a balance not read', 'getAccount: the client whose uCRM answer', 'ACCOUNT block: the client whose uCRM answer',
               'get_my_balance: the client whose uCRM answer', 'WhatsApp answer: the client whose uCRM read failed', 'Inbox API: the client whose uCRM read failed',
               '360 API: the client whose uCRM read failed', 'collect-payment page: the row with no balance', 'index API: the row with no balance'], $handed);
    return [
        // ── v1's nine, on the v2 lines ──
        'getAccount: the old sign put back' => [[['lib/DishNetTools.php', $flags,
            "'owes'         => \$balance > 0.01,\n                'in_credit'    => \$balance < -0.01,"]],
            ['getAccount: the client who owes', 'getAccount: the client in credit', 'one rule: getAccount']],
        'getAccount: a second copy of the rule, the right way round' => [[['lib/DishNetTools.php', $flags,
            "'owes'         => \$balance < -0.01,\n                'in_credit'    => \$balance > 0.01,"]],
            ['one rule: getAccount']],
        'the ACCOUNT block: the old sign put back' => [[['lib/DishNetAiBrain.php',
            "(BalanceSign::owes(\$bal) ? ' OWED by the customer' : (BalanceSign::inCredit(\$bal) ? ' in CREDIT' : ' — nothing owed'))",
            "(\$bal > 0.01 ? ' OWED by the customer' : (\$bal < -0.01 ? ' in CREDIT' : ' — nothing owed'))"]],
            ['ACCOUNT block: the client who owes', 'ACCOUNT block: the client in credit', 'one rule: the ACCOUNT block']],
        'get_my_balance: the old sign put back' => [[['lib/CustomerDataTools.php',
            "'state'    => \$words[BalanceSign::stateOf(\$amount)]];",
            "'state'    => \$amount > 0.01 ? 'owed' : (\$amount < -0.01 ? 'credit' : 'clear')];"]],
            ['get_my_balance: the client who owes', 'get_my_balance: the client in credit', 'one rule: get_my_balance']],
        'the WhatsApp answer: the old sign put back' => [[
            ['lib/WaAutoReplyService.php', 'if ($state === \BalanceSign::OWES) {', 'if ($balance > 0.01) {'],
            ['lib/WaAutoReplyService.php', 'if ($state === \BalanceSign::IN_CREDIT) {', 'if ($balance < -0.01) {']],
            ['WhatsApp answer: the client who owes', 'WhatsApp answer: the client in credit', 'WhatsApp turn, control: in state new the client who owes',
             'one rule: the WhatsApp answer']],
        'the Inbox header: the old script put back' => [[['tabs/engage/wa_inbox.php', $newJs, $oldJs]],
            ['Inbox header: the script draws', 'Inbox header, end to end: the client who owes', 'Inbox header, end to end: the client in credit',
             'Inbox header, end to end: the client whose uCRM read failed', 'one rule: tabs/engage/wa_inbox.php']],
        'the Inbox API: its state turned round' => [[['includes/api/api_whatsapp.php',
            "\$info['balance_state'] = BalanceSign::stateOf(\$_balLive);", "\$info['balance_state'] = BalanceSign::stateOf(\$_balLive === null ? null : -\$_balLive);"]],
            ['Inbox API: the client who owes', 'Inbox API: the client in credit', 'Inbox header, end to end: the client who owes',
             'support CRM bar, end to end: the client who owes', 'loads BalanceSign itself: the Inbox API']],
        'the rule: the clear band dropped below zero' => [[['lib/BalanceSign.php', $owes,
            "public static function owes(float \$accountBalance): bool\n    {\n        return \$accountBalance < 0.0;"]],
            ['the rule: -0.01 is clear']],
        'the shared rule turned round' => [[
            ['lib/BalanceSign.php', $owes, "public static function owes(float \$accountBalance): bool\n    {\n        return \$accountBalance > self::EPSILON;"],
            ['lib/BalanceSign.php', $cred, "public static function inCredit(float \$accountBalance): bool\n    {\n        return \$accountBalance < -self::EPSILON;"]],
            array_merge(['the rule: -1234.5 is owes', 'the rule: 678.25 is in_credit'], $first)],
        // ── F-AC11: a balance not read, taken for 0, in each reader ──
        'the rule: a balance not read inferred clear' => [[['lib/BalanceSign.php',
            'return $accountBalance === null ? self::UNKNOWN : self::state($accountBalance);',
            'return $accountBalance === null ? self::CLEAR : self::state($accountBalance);']],
            $unread],
        'getAccount: an answer with no balance taken for 0' => [[['lib/DishNetTools.php', '$live    = ' . $live, '$live    = is_numeric($raw) ? (float)$raw : 0.0;']],
            ['getAccount: the client whose uCRM answer carried no balance', 'ACCOUNT block: the client whose uCRM answer carried no balance']],
        'the ACCOUNT block: an unread balance worded as nothing owed' => [[['lib/DishNetAiBrain.php',
            "if ((\$acct['balance_state'] ?? '') === BalanceSign::UNKNOWN) {", 'if (false) {']],
            ['ACCOUNT block: the client whose uCRM answer carried no balance']],
        'get_my_balance: a row with no balance taken for 0' => [[['lib/CustomerDataTools.php', '$amount = ' . $live, '$amount = is_numeric($raw) ? (float)$raw : 0.0;']],
            ['get_my_balance: the client whose uCRM answer carried no balance']],
        'the gateway: an answer with no balance collapsed to 0 again' => [[['lib/UcrmCustomerDataGateway.php',
            "'balance'  => is_numeric(\$bal) ? (float)\$bal : null,", "'balance'  => is_numeric(\$bal) ? (float)\$bal : 0.0,"]],
            ['get_my_balance: the client whose uCRM answer carried no balance']],
        'the WhatsApp answer: the kept index row taken for 0' => [[['lib/WaAutoReplyService.php', '$balance = ' . $live, '$balance = is_numeric($raw) ? (float)$raw : 0.0;']],
            array_merge(['WhatsApp answer: the client whose uCRM read failed', 'WhatsApp answer: the client whose uCRM answer carried no balance'], $handed)],
        'the WhatsApp answer: the kept index row\'s stale bal read on a failed read' => [[['lib/WaAutoReplyService.php',
            "\$raw     = \$client['accountBalance'] ?? \$client['balance'] ?? null;",
            "\$raw     = \$client['accountBalance'] ?? \$client['balance'] ?? \$client['bal'] ?? null;"]],
            ['WhatsApp answer: the client whose uCRM read failed', $handed[0], $handed[2]]],
        'the Inbox API: its state read off the 0 default' => [[['includes/api/api_whatsapp.php',
            "\$info['balance_state'] = BalanceSign::stateOf(\$_balLive);", "\$info['balance_state'] = BalanceSign::stateOf((float)\$info['balance']);"]],
            ['Inbox API: the client whose uCRM read failed', 'Inbox API: the client whose uCRM answer carried no balance',
             'Inbox header, end to end: the client whose uCRM read failed', 'support CRM bar, end to end: the client whose uCRM read failed']],
        'the 360 API: its state read off the 0 default' => [[['includes/api/api_whatsapp.php',
            "\$result['balance_state'] = BalanceSign::stateOf(\$_balLive);", "\$result['balance_state'] = BalanceSign::stateOf((float)\$result['balance']);"]],
            ['360 API: the client whose uCRM read failed', '360 API: the client whose uCRM answer carried no balance', 'support 360 sheet, end to end: the client whose uCRM read failed']],
        'the 360 API: its state turned round' => [[['includes/api/api_whatsapp.php',
            "\$result['balance_state'] = BalanceSign::stateOf(\$_balLive);", "\$result['balance_state'] = BalanceSign::stateOf(\$_balLive === null ? null : -\$_balLive);"]],
            ['360 API: the client who owes', '360 API: the client in credit', 'support 360 sheet, end to end: the client who owes', 'loads BalanceSign itself: the 360 API']],
        // ── the older WhatsApp path's hand-over to the accounts team ──
        'the WhatsApp answer: an unread balance not handed over' => [[['lib/WaAutoReplyService.php',
            "        if (\$answer['action'] === 'balance_unavailable') {", '        if (false) {']],
            $handed],
        'the WhatsApp answer: the unread reply asks for "4" again' => [[['lib/WaAutoReplyService.php',
            'A member of the accounts team will reply to you here."];', 'Please try again in a little while, or send 4 and our accounts team will check it for you."];']],
            ['WhatsApp answer: the client whose uCRM read failed', 'WhatsApp answer: the client whose uCRM answer carried no balance', $handed[0], $handed[2]]],
        'the hand-over: the conversation left with the bot' => [[['lib/WaAutoReplyService.php',
            "    {\n        \$this->updateConvState(\$conv['id'], 'needs_human');\n        \$this->sendReply(\$phone, \$reply, 'accounts', \$conv['id']);",
            "    {\n        \$this->updateConvState(\$conv['id'], 'accounts_menu_sent');\n        \$this->sendReply(\$phone, \$reply, 'accounts', \$conv['id']);"]],
            [$handed[0], $handed[1], 'WhatsApp turn, control: "4" from the accounts menu', 'WhatsApp answer: "4" and a balance that could not be read share one hand-over']],
        'the hand-over: no staff alert' => [[['lib/WaAutoReplyService.php',
            "        \$this->alertStaff('accounts', \$phone, \$displayName ?? 'Customer', \$alert, \$fieldJob);\n", '']],
            [$handed[0], $handed[3], 'WhatsApp turn, control: "4" from the accounts menu', 'WhatsApp answer: "4" and a balance that could not be read share one hand-over']],
        // ── the owner's 28 Dec answer: an unread balance alerts accounts only — no field-engineer job ──
        'the hand-over: an unread balance files the field-engineer job' => [[['lib/WaAutoReplyService.php',
            "Please check it and reply.', false);", "Please check it and reply.');"]],
            ['WhatsApp turn, new ("what is my balance"): the accounts alert only', 'WhatsApp turn, bot_replied ("how much do I owe"): the accounts alert only',
             'WhatsApp turn, accounts_menu_sent ("1"): the accounts alert only', 'WhatsApp turn, accounts_menu_sent ("balance please"): the accounts alert only']],
        'alertStaff: the job filed whatever the switch' => [[['lib/WaAutoReplyService.php',
            "        if (!\$fieldJob) return;   // 5.18.109 (root docs/82 §AC.16, F-AC1): the accounts alert only — no field-engineer job or WhatsApp\n", '']],
            ['WhatsApp turn, new ("what is my balance"): the accounts alert only', 'WhatsApp turn, accounts_menu_sent ("balance please"): the accounts alert only']],
        'the unread reply: no escalation line' => [[['lib/WaAutoReplyService.php',
            "            \$reply .= ' ' . \$this->getEscalationMessage();\n", '']],
            ['WhatsApp turn, new ("what is my balance"): the reply ends with the time-of-day escalation line',
             'WhatsApp turn, accounts_menu_sent ("1"): the reply ends with the time-of-day escalation line']],
        // ── each page: an unknown state drawn as clear, or the old sign put back ──
        'the Inbox header: an unknown state drawn as clear' => [[['tabs/engage/wa_inbox.php',
            "            else if(st==='clear') parts.push('<span style=\"color:#16a34a;\">\$0 — clear</span>');\n            else parts.push('<span style=\"color:#94a3b8;\">balance not available</span>');",
            "            else parts.push('<span style=\"color:#16a34a;\">\$0 — clear</span>');"]],
            ['Inbox header, end to end: the client whose uCRM read failed', 'Inbox header, end to end: the client whose uCRM answer carried no balance']],
        'the Inbox header: the signed figure put back for one who owes' => [[['tabs/engage/wa_inbox.php',
            "Owes ' + <?= json_encode(dn_cur(\$config)) ?> +amt+'", "Owes ' + <?= json_encode(dn_cur(\$config)) ?> +info.balance+'"]],
            ['Inbox header, end to end: the client who owes']],
        'the Inbox header: the raw number put back for one in credit' => [[['tabs/engage/wa_inbox.php',
            "Credit ' + <?= json_encode(dn_cur(\$config)) ?> +amt+'", "Credit ' + <?= json_encode(dn_cur(\$config)) ?> +parseFloat(info.balance||0).toFixed(2)+'"]],
            ['Inbox header, end to end: the client in credit']],
        'the support CRM bar: the old chip put back' => [[['pwa/support.html',
            "    let balChip = '<span class=\"crm-chip grey\">Balance not available</span>';",
            "    const bal = parseFloat(d.balance||0);\n    let balChip = `<span class=\"crm-chip \${bal>0?'red':'green'}\">\${bal>0?'⚠️ '+CUR+Math.abs(bal).toFixed(2)+' owing':'✅ Clear'}</span>`;"],
            ['pwa/support.html', "    if (bst==='owes')           balChip = `<span class=\"crm-chip red\">⚠️ \${CUR}\${amt} owing</span>`;\n    else if (bst==='in_credit') balChip = `<span class=\"crm-chip green\">\${CUR}\${amt} credit</span>`;\n    else if (bst==='clear')     balChip = '<span class=\"crm-chip green\">✅ Clear</span>';\n", '']],
            ['support CRM bar, end to end: the client who owes', 'support CRM bar: the script draws', 'one rule: pwa/support.html']],
        'the support CRM bar: an unknown state drawn as clear' => [[['pwa/support.html',
            "    let balChip = '<span class=\"crm-chip grey\">Balance not available</span>';", "    let balChip = '<span class=\"crm-chip green\">✅ Clear</span>';"]],
            ['support CRM bar, end to end: the client whose uCRM read failed', 'support CRM bar, end to end: the client whose uCRM answer carried no balance']],
        'the support 360 sheet: the old line put back' => [[['pwa/support.html',
            "      let txt = 'Balance not available', cls = 'grey';",
            "      const bal = parseFloat(d.balance||0);\n      let txt = bal>0?'-'+CUR+Math.abs(bal).toFixed(2):CUR+'0.00', cls = bal>0?'red':'green';"]],
            ['support 360 sheet, end to end: the client whose uCRM read failed', 'support 360 sheet: the script draws', 'one rule: pwa/support.html']],
        'the support 360 sheet: an unknown state shown as 0.00' => [[['pwa/support.html',
            "      let txt = 'Balance not available', cls = 'grey';", "      let txt = '0.00', cls = 'green';"]],
            ['support 360 sheet, end to end: the client whose uCRM read failed']],
        // ── the collect-payment screen ──
        'the collect-payment page: a row with no balance taken for 0' => [[['tabs/sales/collect_payment.php', $rowState,
            "BalanceSign::stateOf((float)(\$_r['bal'] ?? 0))"]],
            ['collect-payment page: the row with no balance', 'collect-payment search, end to end: the row with no balance', 'credit-note search, end to end: the row with no balance']],
        'the collect-payment page: an LTE row read off its 0 placeholder' => [[['tabs/sales/collect_payment.php',
            "(\$_r['_src'] ?? '') === 'lte' ? BalanceSign::UNKNOWN\n        : ", '']],
            ['collect-payment page: the LTE row', 'collect-payment search, end to end: the LTE row', 'collect-payment card, end to end: the LTE row',
             'credit-note search, end to end: the LTE row']],
        'the index API: a row with no balance taken for 0' => [[['includes/api/api_crm_sync.php', $rowState,
            "BalanceSign::stateOf((float)(\$_r['bal'] ?? 0))"]],
            ['index API: the row with no balance']],
        'the collect-payment search: the old labels put back' => [[['tabs/sales/collect_payment.php',
            "        var balColor = '#94A3B8', balLabel = 'balance not available';\n        if (balSt === 'owes')           { balColor = '#DC2626'; balLabel = <?= json_encode(dn_cur(\$config)) ?> + balAmt + ' owes'; }\n        else if (balSt === 'in_credit') { balColor = '#16A34A'; balLabel = <?= json_encode(dn_cur(\$config)) ?> + balAmt + ' credit'; }\n        else if (balSt === 'clear')     { balColor = '#16A34A'; balLabel = <?= json_encode(dn_cur(\$config)) ?> + '0.00'; }",
            "        var balColor = c.bal > 0 ? '#DC2626' : '#16A34A';\n        var balLabel = c.bal > 0 ? '-' + <?= json_encode(dn_cur(\$config)) ?> +Math.abs(c.bal).toFixed(2)+' owes' : c.bal < 0 ? '+' + <?= json_encode(dn_cur(\$config)) ?> +Math.abs(c.bal).toFixed(2)+' credit' : <?= json_encode(dn_cur(\$config)) ?> + '0.00';"]],
            ['collect-payment search, end to end: the row that owes', 'collect-payment search: the script draws', 'one rule: tabs/sales/collect_payment.php']],
        'the collect-payment card: the old lines put back' => [[['tabs/sales/collect_payment.php',
            "    var balHtml = '<span style=\"color:#6c757d;font-weight:800;\">balance not available</span>';",
            "    const balColor = balance > 0 ? '#dc3545' : '#28a745';\n    var balHtml = '<span style=\"color:'+balColor+';font-weight:800;\">' + balance.toFixed(2) + '</span>' + (balance > 0 ? ' (owes)' : '');"]],
            ['collect-payment card, end to end: the row with no balance', 'collect-payment card: the script draws', 'one rule: tabs/sales/collect_payment.php']],
        'the collect-payment card: the state not handed on' => [[['tabs/sales/collect_payment.php', 'cpSelectCustomer(id, name, bal, bst);', 'cpSelectCustomer(id, name, bal);']],
            ['collect-payment: the picked row\'s bal_state travels']],
        'the credit-note search: the raw signed figure put back' => [[['tabs/sales/collect_payment.php', $cnNew, $cnOld]],
            ['credit-note search, end to end: the row that owes', 'credit-note search: the script draws']],
        'the credit-note search: an unknown state shown as nothing, as if clear' => [[['tabs/sales/collect_payment.php',
            "        var cnBal = ' · balance not available';", "        var cnBal = '';"]],
            ['credit-note search, end to end: the row with no balance', 'credit-note search, end to end: the LTE row']],
        // ── ShadowCompare ──
        'ShadowCompare: its buckets changed (clear and in credit merged)' => [[['lib/ShadowCompare.php',
            'return \BalanceSign::state($a);', "return \\BalanceSign::owes(\$a) ? 'owes' : 'other';"]],
            ['ShadowCompare: every balance verdict']],
        'ShadowCompare: its own copy of the thresholds put back' => [[['lib/ShadowCompare.php',
            'return \BalanceSign::state($a);', "return \$a > 0.01 ? 'owed' : (\$a < -0.01 ? 'credit' : 'clear');"]],
            ['one rule: ShadowCompare']],
        // ── each reader's own load of BalanceSign, deleted or misdirected ──
        'getAccount: its own load of BalanceSign deleted' => [[['lib/DishNetTools.php', '            ' . $lazyLib, '']],
            ['loads BalanceSign itself: getAccount']],
        'getAccount: its own load of BalanceSign misdirected' => [[['lib/DishNetTools.php', $lazyLib, str_replace("'/BalanceSign.php'", "'/../BalanceSign.php'", $lazyLib)]],
            ['loads BalanceSign itself: getAccount']],
        'the ACCOUNT block: its own load of BalanceSign deleted' => [[['lib/DishNetAiBrain.php', '                ' . $lazyLib, '']],
            ['loads BalanceSign itself: the ACCOUNT block']],
        'the ACCOUNT block: its own load of BalanceSign misdirected' => [[['lib/DishNetAiBrain.php', $lazyLib, str_replace("'/BalanceSign.php'", "'/../BalanceSign.php'", $lazyLib)]],
            ['loads BalanceSign itself: the ACCOUNT block']],
        'get_my_balance: its load of BalanceSign deleted' => [[['lib/CustomerDataTools.php',
            $topLib . "   // 5.18.109 (root docs/82 §AC.16, F-AC1): which way round a balance is\n", '']],
            ['loads BalanceSign itself: get_my_balance']],
        'get_my_balance: its load of BalanceSign misdirected' => [[['lib/CustomerDataTools.php', $topLib, "require_once __DIR__ . '/../BalanceSign.php';"]],
            ['loads BalanceSign itself: get_my_balance'], true],
        'the WhatsApp answer: its load of BalanceSign misdirected' => [[['lib/WaAutoReplyService.php', $topLib, "require_once __DIR__ . '/../BalanceSign.php';"]],
            ['loads BalanceSign itself: the WhatsApp answer'], true],
        'ShadowCompare: its load of BalanceSign misdirected' => [[['lib/ShadowCompare.php', $topLib, "require_once __DIR__ . '/../BalanceSign.php';"]],
            ['loads BalanceSign itself: ShadowCompare'], true],
        'the Inbox and 360 APIs: their load of BalanceSign, at the top of the file, deleted' => [[['includes/api/api_whatsapp.php',
            $topApi . " (root docs/82 §AC.16, F-AC1): which way round a balance is (wa_crm_client_info, wa_customer_360)\n", '']],
            ['loads BalanceSign itself: the Inbox API', 'loads BalanceSign itself: the 360 API']],
        'the Inbox and 360 APIs: their load of BalanceSign misdirected' => [[['includes/api/api_whatsapp.php', $topApi,
            "require_once dirname(__DIR__, 1) . '/lib/BalanceSign.php';      // 5.18.109"]],
            ['loads BalanceSign itself: the Inbox API', 'loads BalanceSign itself: the 360 API']],
        'the collect-payment rows: their own load of BalanceSign deleted' => [[['tabs/sales/collect_payment.php', $lazyApi, '']],
            ['loads BalanceSign itself: the collect-payment rows']],
        'the collect-payment rows: their own load of BalanceSign misdirected' => [[['tabs/sales/collect_payment.php', $lazyApi,
            str_replace('dirname(__DIR__, 2)', 'dirname(__DIR__, 1)', $lazyApi)]],
            ['loads BalanceSign itself: the collect-payment rows']],
        'the index API: its own load of BalanceSign deleted' => [[['includes/api/api_crm_sync.php', '        ' . $lazyApi, '']],
            ['loads BalanceSign itself: the index API']],
        'the index API: its own load of BalanceSign misdirected' => [[['includes/api/api_crm_sync.php', $lazyApi,
            str_replace('dirname(__DIR__, 2)', 'dirname(__DIR__, 1)', $lazyApi)]],
            ['loads BalanceSign itself: the index API']],
        // ── a balance compared through a call or a variable of its own, in each reader ──
        'the support CRM bar: a balance compared through parseFloat()' => [[['pwa/support.html', '    chips.push(balChip);',
            "    if (parseFloat(d.balance||0) > 0) balChip = '<span class=\"crm-chip red\">x</span>';\n    chips.push(balChip);"]],
            ['support CRM bar: the script draws', 'one rule: pwa/support.html']],
        'the support 360 sheet: a balance compared through Number()' => [[['pwa/support.html',
            "      balEl.textContent = txt; balEl.className = 'c360-bal '+cls;",
            "      if (Number(d.balance) < 0) cls = 'red';\n      balEl.textContent = txt; balEl.className = 'c360-bal '+cls;"]],
            ['support 360 sheet: the script draws', 'one rule: pwa/support.html']],
        'the Inbox header: a balance compared through a variable of its own' => [[['tabs/engage/wa_inbox.php',
            '            var amt=Math.abs(parseFloat(info.balance||0)).toFixed(2);',
            "            var amt=Math.abs(parseFloat(info.balance||0)).toFixed(2);\n            var owed=-parseFloat(info.balance||0); if(owed>info.limit) st='owes';"]],
            ['Inbox header: the script draws']],
        'the collect-payment search: a balance compared through Number()' => [[['tabs/sales/collect_payment.php',
            "        else if (balSt === 'clear')     { balColor = '#16A34A'; balLabel = <?= json_encode(dn_cur(\$config)) ?> + '0.00'; }",
            "        else if (balSt === 'clear')     { balColor = '#16A34A'; balLabel = <?= json_encode(dn_cur(\$config)) ?> + '0.00'; }\n        if (Number(c.bal) < 0) balColor = '#DC2626';"]],
            ['collect-payment search: the script draws', 'one rule: tabs/sales/collect_payment.php']],
        'the collect-payment card: a balance compared through a variable of its own' => [[['tabs/sales/collect_payment.php',
            '    var balAmt = Math.abs(parseFloat(balance||0)).toFixed(2);',
            "    var balAmt = Math.abs(parseFloat(balance||0)).toFixed(2);\n    var bNum = parseFloat(balance); if (bNum > 0) balSt = 'in_credit';"]],
            ['collect-payment card: the script draws']],
        'the credit-note search: a balance compared through parseFloat(), on the right' => [[['tabs/sales/collect_payment.php',
            '        var cnAmt = Math.abs(parseFloat(c.bal||0)).toFixed(2);',
            "        var cnAmt = Math.abs(parseFloat(c.bal||0)).toFixed(2);\n        if (0 > parseFloat(c.bal)) cnSt = 'owes';"]],
            ['credit-note search: the script draws', 'one rule: tabs/sales/collect_payment.php']],
        'getAccount: a balance compared through a variable of its own' => [[['lib/DishNetTools.php',
            '            $state   = BalanceSign::stateOf($live);',
            '            $state   = $live !== null && $live < 0 ? BalanceSign::OWES : BalanceSign::stateOf($live);']],
            ['one rule: getAccount']],
        'the collect-payment rows: a balance compared through floatval()' => [[['tabs/sales/collect_payment.php',
            "        : BalanceSign::stateOf(is_numeric(\$_r['bal'] ?? null) ? (float)\$_r['bal'] : null);\n}",
            "        : BalanceSign::stateOf(is_numeric(\$_r['bal'] ?? null) ? (float)\$_r['bal'] : null);\n    if (is_array(\$_r) && floatval(\$_r['bal'] ?? 0) < 0) \$_compactIdx[\$_k]['bal_state'] = BalanceSign::OWES;\n}"]],
            ['one rule: the collect-payment rows']],
        'the Inbox API: a balance compared through a variable of its own' => [[['includes/api/api_whatsapp.php',
            "                \$info['balance'] = (float)(\$cl['accountBalance'] ?? 0);",
            "                \$info['balance'] = (float)(\$cl['accountBalance'] ?? 0);\n                \$_raw = \$cl['accountBalance'] ?? 0; if (\$_raw < 0) \$info['owing'] = true;"]],
            ['one rule: the Inbox API']],
    ];
}

if (!function_exists('svc')) {
    /** The plugin's service locator, as the API's handlers call it; in a probe, the uCRM that answers from memory. */
    function svc(string $name) { return $GLOBALS['BS_SVC'][$name] ?? null; }
}

// ══ Run ══════════════════════════════════════════════════════════════════════════════════════════════════════════════
if (($argv[1] ?? '') === '--probe' || ($argv[1] ?? '') === '--probe-load') {
    // Buffered, so that a handler's header() and any stray output of the plugin's code cannot come before the answer
    ob_start();
    $data = $argv[1] === '--probe' ? bs_probe_data((string)($argv[2] ?? '')) : bs_load_data((string)($argv[2] ?? ''), (string)($argv[3] ?? ''));
    ob_end_clean();
    echo json_encode($data, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE | JSON_PRESERVE_ZERO_FRACTION | JSON_INVALID_UTF8_SUBSTITUTE), "\n";
    exit(0);
}
$root = dirname(__DIR__);
$withMutants = !in_array('--no-mutants', $argv, true);
$pass = 0; $fail = 0;
function is_(bool $c, string $m, string $d = ''): void
{
    global $pass, $fail;
    if ($c) { $pass++; echo "  ok   {$m}\n"; return; }
    $fail++;
    echo "  FAIL {$m}" . ($d !== '' ? "\n       " . substr($d, 0, 900) : '') . "\n";
}

foreach (bs_cases(bs_probe_run($root), $root) as $title => $triples) {
    echo "\n{$title}\n";
    foreach ($triples as [$ok, $m, $d]) is_($ok, $m, $d);
}

echo "\n5. Weakened copies, each caught by a case of its own, never only by the probe's crash\n";
foreach (bs_judge_self() as [$ok, $m, $d]) is_($ok, $m, $d);
if ($withMutants) {
    // The control: a copy with no edit passes every case, so a copy that fails was failed by its edit.
    $t = bs_tree($root);
    $failed = bs_failed(bs_cases(bs_probe_run($t), $t));
    is_($failed === [], 'control: a copy with no edit passes every case', implode('; ', array_keys($failed)));
    exec('rm -rf ' . escapeshellarg($t));
    foreach (bs_mutants() as $name => $spec) {
        [$edits, $wheres] = $spec;
        $crashes = (bool)($spec[2] ?? false);
        $t = bs_tree($root);
        $bad = '';
        foreach ($edits as $i => [$rel, $old, $new]) {
            $src = (string)@file_get_contents($t . '/' . $rel);
            $n = substr_count($src, $old);
            if ($n !== 1) { $bad = 'edit ' . ($i + 1) . " found {$n} times in {$rel}"; break; }
            file_put_contents($t . '/' . $rel, str_replace($old, $new, $src));
        }
        foreach ($bad === '' ? array_unique(array_column($edits, 0)) : [] as $rel) {
            if (substr($rel, -4) !== '.php') continue;
            $lint = [];
            $rc = 0;
            exec(escapeshellarg(PHP_BINARY) . ' -l ' . escapeshellarg($t . '/' . $rel) . ' 2>&1', $lint, $rc);
            if ($rc !== 0) { $bad = "the copy's {$rel} does not lint"; break; }
        }
        if ($bad !== '') {
            is_(false, "caught: {$name}", 'the copy was not made — a failure of this test, never a skip: ' . $bad);
        } else {
            $j = bs_judge(bs_cases(bs_probe_run($t), $t), $wheres, $crashes);
            is_($j['caught'], "caught: {$name}" . ($crashes ? ' (it stops the probe, as it says)' : ''), $j['why']);
            if ($j['caught']) echo '       by: ' . implode(' | ', $j['by']) . "\n";
        }
        exec('rm -rf ' . escapeshellarg($t));
    }
}

echo "\n{$pass} passed, {$fail} failed\n";
exit($fail ? 1 : 0);
