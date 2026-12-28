<?php
declare(strict_types=1);
/**
 * test_balance_sign.php — 5.18.110 (root docs/82 §AC.16, F-AC1): which way round uCRM's accountBalance is, read by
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
 *       answer, lookupCrmClient() then balanceAnswer(), each the plugin's own; the Inbox API's wa_crm_client_info and the
 *       support app's wa_customer_360, each handler run from its own source; what the Inbox header, the support app's
 *       CRM bar and its 360 sheet draw for each state; the collect-payment screen's rows (the page's own PHP block and
 *       the client_search_index API, each run from its own source) and what its search list and chosen card draw; and
 *       ShadowCompare's verdicts, which must be 5.18.109's for every pair of values
 *    3. one rule: no reader carries the threshold or compares the balance itself; each asks BalanceSign, and every page
 *       draws the server's state
 *    4. weakened copies, each caught: the old sign put back in each reader, a second copy of the rule, a failed read
 *       taken for 0 in each reader, an unknown state drawn as clear on each page, the clear band dropped, ShadowCompare's
 *       buckets changed or copied, and the shared rule turned round — which must be caught in EVERY reader, or that
 *       reader is not reading the shared rule
 *
 * Sections 1 and 2 are computed by a probe (--probe <tree>) in a process of its own over a plugin tree, so a weakened
 * copy is judged by the very same cases. The pages' scripts are read, not run: this suite has no browser. The older
 * WhatsApp path's accountsBalance() itself is not called — its send waits 5 to 15 seconds — so the two methods it
 * answers through, lookupCrmClient() and balanceAnswer(), are run, and section 2 reads that it hands on its record
 * whole. Every client, name, phone number and amount here is fictitious; nothing leaves the machine. `--no-mutants`
 * skips 4. PHP 7.4 compatible.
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
    'failed'  => [['Hi Test Failed,', "can't read your balance right now", 'send 4 and our accounts team'],
                  ['clear', 'credit', 'send 2', 'UGX', '0.00', '$0'], 'balance_unavailable',
                  'is told the balance cannot be read and to send 4 for the accounts team — never clear, never a figure'],
    'missing' => [['Hi Test Missing,', "can't read your balance right now", 'send 4 and our accounts team'],
                  ['clear', 'credit', 'send 2', 'UGX', '0.00', '$0'], 'balance_unavailable',
                  'is told the balance cannot be read and to send 4 for the accounts team — never clear, never a figure'],
];
/** What each page draws for each state the server answers. */
const BS_INBOX_DRAW = [
    'owes'      => ['text' => 'Owes',   'colour' => '#dc2626'],
    'in_credit' => ['text' => 'Credit', 'colour' => '#16a34a'],
    'clear'     => ['text' => '$0',     'colour' => '#16a34a'],
    'unknown'   => ['text' => 'balance not available', 'colour' => '#94a3b8'],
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
/** The collect-payment screen's rows: an index row with each balance, and a row of the structured index, which has none. */
const BS_CP_ROWS = [
    'owing'  => ['who' => 'the row that owes (bal -1234.5)',     'bal' => -1234.5, 'state' => 'owes'],
    'credit' => ['who' => 'the row in credit (bal 678.25)',       'bal' => 678.25,  'state' => 'in_credit'],
    'clear'  => ['who' => 'the clear row (bal 0)',                'bal' => 0.0,     'state' => 'clear'],
    'nobal'  => ['who' => 'the row with no balance (the structured index)', 'bal' => null, 'state' => 'unknown'],
];
/** The rule's own cases: the two balances above, and a cent either side of zero. */
const BS_RULE = [
    [-1234.5, 'owes'], [-0.02, 'owes'], [-0.011, 'owes'], [-0.01, 'clear'], [0.0, 'clear'],
    [0.01, 'clear'], [0.011, 'in_credit'], [0.02, 'in_credit'], [678.25, 'in_credit'],
];
/** ShadowCompare's grid: every legacy balance against every tool balance (null: the tool read none). */
const BS_SHADOW_LEGACY = [-1234.5, -0.02, -0.011, -0.01, 0.0, 0.004, 0.01, 0.011, 0.02, 678.25];
const BS_SHADOW_TOOL   = [-1234.5, -0.02, -0.011, -0.01, 0.0, 0.004, 0.01, 0.011, 0.02, 678.25, null];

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

/** An API handler, its own source run as the API runs it: what it answers. */
function bs_run_handler(string $handler, string $act, array $get, $store = null, string $met = 'GET'): array
{
    $_GET = $get;
    $answer = null;
    $ok2 = function ($data) use (&$answer) { $answer = $data; };
    $er2 = function ($msg, $code = 400) { throw new \RuntimeException('the handler refused: ' . $code . ' ' . $msg); };
    $auth = new class { public function requireLogin(): void {} };
    eval($handler);
    return is_array($answer) ? $answer : ['error' => 'the handler did not answer'];
}

/** The collect-payment page's own PHP block, run as the page runs it: the rows it gives the script. */
function bs_run_rows(string $block, $store, string $dataDir): array
{
    eval($block);
    return isset($_compactIdx) && is_array($_compactIdx) ? $_compactIdx : ['error' => 'the block gave no rows'];
}

/** Each row's [bal, bal_state] by id, as the screen receives them. */
function bs_rows_by_id(array $rows): array
{
    $out = [];
    foreach ($rows as $r) if (is_array($r) && isset($r['id'])) $out[(string)$r['id']] = ['bal' => $r['bal'] ?? 'absent', 'bal_state' => $r['bal_state'] ?? null];
    return $out;
}

/** The last single-quoted literal in a JavaScript expression, or ''. */
function bs_last_literal(string $expr): string
{
    return preg_match_all("/'([^']*)'/", $expr, $m) ? (string)end($m[1]) : '';
}

/** Why a script compares a balance itself, or ''. $threshold: also refuse the threshold 0.01 (a reader's region, not a whole page). */
function bs_js_compares(string $js, bool $threshold = true): string
{
    if ($threshold && strpos($js, '0.01') !== false) return 'it carries the threshold 0.01 itself';
    if (preg_match('/\b(?:bal|balance)\b\s*[<>]=?\s*-?\s*[\d(]|(?<=[\s\w)])[<>]=?\s*-?\s*(?:\w+\.)?\b(?:bal|balance)\b(?!_)/', $js, $m)) {
        return 'it compares the balance itself: ' . $m[0];
    }
    return '';
}

/**
 * What the Inbox page's header script draws for each state — the span's first word and colour, and for any other
 * state the last branch's text and colour — whether it reads balance_state, shows the amount as a positive figure,
 * and compares no balance. Read from the script's text.
 */
function bs_inbox_draws(string $page): array
{
    $js = bs_cut($page, "ap('wa_crm_client_info'", "['catch']");
    if ($js === null) return ['found' => false];
    preg_match_all('/if\(st===\'([a-z_]+)\'\)\s*parts\.push\(\'<span style="color:(#[0-9a-f]{6})[^"]*">([^\s<\']+)/', $js, $m, PREG_SET_ORDER);
    $draws = [];
    foreach ($m as $x) if (!isset($draws[$x[1]])) $draws[$x[1]] = ['text' => $x[3], 'colour' => $x[2]];
    $other = preg_match('/\belse parts\.push\(\'<span style="color:(#[0-9a-f]{6})[^"]*">([^<\']+)<\/span>\'\);/', $js, $d)
        ? ['text' => $d[2], 'colour' => $d[1]] : null;
    return ['found'       => true,
            'reads_state' => (bool)preg_match('/\bvar st=String\(info\.balance_state\|\|\'unknown\'\);/', $js),
            'positive'    => strpos($js, 'var amt=Math.abs(parseFloat(info.balance||0)).toFixed(2);') !== false,
            'compares'    => bs_js_compares($js) !== '' || (bool)preg_match('/[<>]=?\s*-?\d/', $js),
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

/** What a page draws for $state: its own branch, else the last one, as the script runs. */
function bs_drawn(array $page, string $state)
{
    return $page['draws'][$state] ?? ($page['other'] ?? null);
}

/** Sections 1 and 2 over $tree: every reader for every client, then the rule. Run in a process of its own (--probe). */
function bs_probe_data(string $tree): array
{
    $out = ['error' => ''];
    try {
        require_once $tree . '/lib/BalanceSign.php';
        require_once $tree . '/lib/CrmApiClient.php';
        $crm = bs_crm(BS_CLIENTS);
        $GLOBALS['BS_SVC'] = ['crm' => $crm];
        // the rule itself
        foreach (BS_RULE as [$v]) {
            $out['rule'][] = ['state' => BalanceSign::state($v), 'stateOf' => BalanceSign::stateOf($v), 'owes' => BalanceSign::owes($v),
                              'in_credit' => BalanceSign::inCredit($v), 'owed' => BalanceSign::owedAmount($v), 'credit' => BalanceSign::creditAmount($v)];
        }
        $out['ruleNull'] = BalanceSign::stateOf(null);
        $out['ruleUnknown'] = BalanceSign::UNKNOWN;
        // getAccount(), from a uCRM that answers from memory; DishNetTools loads the rule itself
        require_once $tree . '/lib/DishNetTools.php';
        $accounts = [];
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
        // the prompt's ACCOUNT block, fed getAccount()'s own answer as the worker feeds it (none when it failed)
        require_once $tree . '/lib/DishNetAiBrain.php';
        $block = new \ReflectionMethod('DishNetAiBrain', 'dataBlock');
        $block->setAccessible(true);
        $brain = new DishNetAiBrain(['claude_api_key' => 'bs-test-key']);
        foreach ($accounts as $k => $a) {
            $ctx = ['channel' => 'account', 'message' => 'x'];
            if ($a !== null) $ctx['account'] = $a;
            $out['accountBlock'][$k] = bs_line((string)$block->invoke($brain, $ctx), '- Balance:');
        }
        // get_my_balance, through the production gateway over the uCRM above
        require_once $tree . '/lib/CustomerDataTools.php';
        require_once $tree . '/lib/UcrmCustomerDataGateway.php';
        $gw = new UcrmCustomerDataGateway(new UcrmGatewayHost($crm, null));
        foreach (BS_CLIENTS as $k => $c) {
            $r = (new CustomerDataTools(['status' => CustomerIdentity::IDENTIFIED, 'client_id' => (int)$c['id']], $gw))->call('get_my_balance');
            $out['getMyBalance'][$k] = ($r['ok'] ?? false) && is_array($r['data'] ?? null) ? ['ok' => true] + $r['data']
                : ['ok' => false, 'error' => (string)($r['error'] ?? '?')];
        }
        // the older WhatsApp path: lookupCrmClient() over the index and the uCRM above, then balanceAnswer()
        require_once $tree . '/lib/WaAutoReplyService.php';
        $index = [];
        foreach (BS_CLIENTS as $c) $index[] = ['id' => $c['id'], 'name' => $c['first'] . ' ' . $c['last'], 'phone' => $c['phone']];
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
        // the Inbox API's and the support app's handlers, each run from its own source
        $api = (string)file_get_contents($tree . '/includes/api/api_whatsapp.php');
        $info = bs_cut($api, '    // ── wa_crm_client_info:', '    // ── wa_link_client:');
        $c360 = bs_cut($api, '    // ── wa_customer_360:', '    // ── wa_upload_media:');
        if ($info === null || $c360 === null) throw new \RuntimeException('the wa_crm_client_info or wa_customer_360 handler was not found exactly once');
        foreach (BS_CLIENTS as $k => $c) {
            $out['inboxApi'][$k] = bs_run_handler($info, 'wa_crm_client_info', ['client_id' => (string)$c['id']]);
            $r = bs_run_handler($c360, 'wa_customer_360', ['client_id' => (string)$c['id']], bs_store([]));
            $out['api360'][$k] = ['balance' => $r['balance'] ?? 'absent', 'balance_state' => $r['balance_state'] ?? 'absent',
                                  'name' => $r['name'] ?? 'absent', 'error' => $r['error'] ?? ''];
        }
        // the pages: what each script draws for each state
        $support = (string)file_get_contents($tree . '/pwa/support.html');
        $cp = (string)file_get_contents($tree . '/tabs/sales/collect_payment.php');
        $out['inboxPage'] = bs_inbox_draws((string)file_get_contents($tree . '/tabs/engage/wa_inbox.php'));
        $out['barPage'] = bs_bar_draws($support);
        $out['c360Page'] = bs_360_draws($support);
        $out['cpSearch'] = bs_cp_search_draws($cp);
        $out['cpCard'] = bs_cp_card_draws($cp);
        // the collect-payment rows: the page's own PHP block (the index, then its fallback), and the index API
        $rowsBlock = bs_cut($cp, '$_compactIdx  = [];', "?>\n<script>\nwindow.CRM_IDX");
        $sync = (string)file_get_contents($tree . '/includes/api/api_crm_sync.php');
        $idxApi = bs_cut($sync, "    if (\$act === 'client_search_index' && \$met === 'GET') {", '    // ─── sync_now_ajax:');
        if ($rowsBlock === null || $idxApi === null) throw new \RuntimeException('the collect-payment rows block or the client_search_index handler was not found exactly once');
        $rows = $cache = [];
        foreach (BS_CP_ROWS as $k => $r) {
            $id = 100 + count($rows);
            $row = ['id' => $id, 'name' => 'Test Row ' . $k, 'phone' => '', 'search' => 'test row ' . $k];
            if ($r['bal'] !== null) {
                $row['bal'] = $r['bal'];
                $cache[] = ['id' => $id, 'firstName' => 'Test', 'lastName' => 'Row ' . $k, 'accountBalance' => $r['bal']];
            }
            $rows[] = $row;
        }
        $none = rtrim(sys_get_temp_dir(), '/') . '/bs-no-such-folder-' . getmypid();
        $out['cpRows'] = bs_rows_by_id(bs_run_rows($rowsBlock, bs_store(['client_search_index.json' => $rows]), $none));
        $out['cpFallback'] = bs_rows_by_id(bs_run_rows($rowsBlock, bs_store(['ucrm_clients_cache.json' => $cache]), $none));
        $out['idxApi'] = bs_rows_by_id(bs_run_handler($idxApi, 'client_search_index', [], bs_store(['client_search_index.json' => $rows])));
        // ShadowCompare: the balance verdict for every pair, and for the client neither side could read
        require_once $tree . '/lib/ShadowCompare.php';
        foreach (BS_SHADOW_LEGACY as $lg) {
            foreach (BS_SHADOW_TOOL as $tl) {
                $t = new CustomerDataTools(['status' => CustomerIdentity::IDENTIFIED, 'client_id' => 7],
                                           bs_gateway_row(7, ['status' => 'Active', 'balance' => $tl, 'currency' => 'UGX']));
                $f = ShadowCompare::compare('account', ['account' => ['balance' => $lg]], $t)['facts']['balance'];
                $out['shadow'][] = [$lg, $tl, $f['verdict'] . ':' . $f['why']];
            }
        }
        $t = new CustomerDataTools(['status' => CustomerIdentity::IDENTIFIED, 'client_id' => 15], $gw);
        $f = ShadowCompare::compare('account', ['account' => (array)$accounts['missing']], $t)['facts']['balance'];
        $out['shadowUnread'] = $f['verdict'] . ':' . $f['why'];
    } catch (\Throwable $e) {
        $out['error'] = get_class($e) . ': ' . $e->getMessage() . ' @ ' . basename($e->getFile()) . ':' . $e->getLine();
    }
    return $out;
}

/** The probe over $tree, in a process of its own: its answer, or an error naming what it printed. */
function bs_probe_run(string $tree): array
{
    $out = [];
    exec(escapeshellarg(PHP_BINARY) . ' ' . escapeshellarg(__FILE__) . ' --probe ' . escapeshellarg($tree) . ' 2>&1', $out);
    $j = json_decode((string)end($out), true);
    return is_array($j) ? $j : ['error' => 'the probe answered no JSON: ' . substr(implode("\n", $out), 0, 600)];
}

function bs_eqf($x, float $want): bool { return (is_int($x) || is_float($x)) && abs((float)$x - $want) < 1e-9; }

function bs_show($v): string
{
    return substr((string)json_encode($v, JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE | JSON_PRESERVE_ZERO_FRACTION
        | JSON_INVALID_UTF8_SUBSTITUTE), 0, 600);
}

/** The balance verdict 5.18.109's ShadowCompare gave for these two values: its why() and its own copy of the old thresholds, frozen here. */
function bs_shadow_109(float $legacy, ?float $tool): string
{
    $b = (float)($tool ?? 0);   // its why() read a missing amount as 0, and 5.18.109's get_my_balance gave 0.0 for none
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
    if (preg_match('/\$\w*(?:bal|Bal|amount)\w*\s*[<>]|(?<![=\-])[<>]=?\s*\$\w*(?:bal|Bal|amount)\w*|\[\'(?:balance|bal|accountBalance)\'\]\s*[<>]/', $code, $m)) {
        return 'it compares the balance itself: ' . $m[0];
    }
    if (strpos($code, 'BalanceSign::') === false) return 'it does not ask BalanceSign';
    return '';
}

/** Sections 1–3, as a function of the probe's answer and the tree, so a weakened copy runs the very same cases. */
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
                 . BS_INBOX_DRAW[$w['api']]['colour'], bs_show(['state' => $st, 'drawn' => bs_drawn($inbox, $st)])];
        $s2[] = [bs_drawn($bar, $st) === BS_BAR_DRAW[$w['api']], "support CRM bar, end to end: {$who} is the chip '" . BS_BAR_DRAW[$w['api']]['text'] . "', "
                 . BS_BAR_DRAW[$w['api']]['class'], bs_show(['state' => $st, 'drawn' => bs_drawn($bar, $st)])];
        $st360 = (string)($p['api360'][$k]['balance_state'] ?? '');
        $s2[] = [bs_drawn($sheet, $st360) === BS_360_DRAW[$w['api']], "support 360 sheet, end to end: {$who} shows " . BS_360_DRAW[$w['api']]['text'] . ', '
                 . BS_360_DRAW[$w['api']]['class'], bs_show(['state' => $st360, 'drawn' => bs_drawn($sheet, $st360)])];
    }
    // the older WhatsApp path hands its record whole to the two methods run above
    $wa = bs_cut((string)@file_get_contents($tree . '/lib/WaAutoReplyService.php'), 'private function accountsBalance(', 'private static function balanceAnswer(');
    $s2[] = [$wa !== null && strpos($wa, '$client = $this->lookupCrmClient($phone);') !== false
             && substr_count($wa, 'self::balanceAnswer($name, $client, $cur, $svcLine)') === 1
             && strpos($wa, "'action' => \$answer['action']") !== false && preg_match('/\[\'(?:accountBalance|balance)\'\]/', $wa) !== 1,
             'WhatsApp answer: accountsBalance() hands lookupCrmClient()\'s record whole to balanceAnswer(), reads no balance itself, and answers its action', ''];
    // the pages' own rules
    foreach (['Inbox header' => $inbox, 'support CRM bar' => $bar, 'support 360 sheet' => $sheet] as $label => $pg) {
        $s2[] = [($pg['found'] ?? false) === true && ($pg['reads_state'] ?? false) === true && ($pg['positive'] ?? false) === true && ($pg['compares'] ?? true) === false,
                 "{$label}: the script draws from balance_state ('unknown' when absent), shows the amount as a positive figure and compares no balance", bs_show($pg)];
    }
    $s2[] = [($bar['pushed'] ?? false) === true && ($sheet['shown'] ?? false) === true, 'support app: the chip is pushed and the 360 figure is set from the drawn state', ''];
    // the collect-payment rows: the page's PHP block (the index, its fallback) and the index API
    foreach (BS_CP_ROWS as $k => $r) {
        $id = (string)(100 + array_search($k, array_keys(BS_CP_ROWS), true));
        foreach (['cpRows' => 'collect-payment page', 'idxApi' => 'index API'] as $key => $label) {
            $row = $p[$key][$id] ?? null;
            $balKept = $r['bal'] === null ? ($row['bal'] ?? null) === 'absent' : bs_eqf($row['bal'] ?? null, (float)$r['bal']);
            $s2[] = [is_array($row) && ($row['bal_state'] ?? null) === $r['state'] && $balKept, "{$label}: {$r['who']} is bal_state '{$r['state']}', with 'bal' as it was", bs_show($row)];
        }
        if ($r['bal'] !== null) {
            $row = $p['cpFallback'][$id] ?? null;
            $s2[] = [is_array($row) && ($row['bal_state'] ?? null) === $r['state'], "collect-payment page, the empty-index fallback: {$r['who']} is bal_state '{$r['state']}'", bs_show($row)];
        }
        $st = (string)($p['cpRows'][$id]['bal_state'] ?? '');
        $search = (array)($p['cpSearch'] ?? []);
        $card = (array)($p['cpCard'] ?? []);
        $s2[] = [bs_drawn($search, $st) === BS_CP_SEARCH_DRAW[$r['state']], "collect-payment search, end to end: {$r['who']} is labelled '"
                 . BS_CP_SEARCH_DRAW[$r['state']]['word'] . "' in " . BS_CP_SEARCH_DRAW[$r['state']]['colour'], bs_show(['state' => $st, 'drawn' => bs_drawn($search, $st)])];
        $s2[] = [bs_drawn($card, $st) === BS_CP_CARD_DRAW[$r['state']], "collect-payment card, end to end: {$r['who']} is shown '"
                 . BS_CP_CARD_DRAW[$r['state']]['word'] . "' in " . BS_CP_CARD_DRAW[$r['state']]['colour'], bs_show(['state' => $st, 'drawn' => bs_drawn($card, $st)])];
    }
    $search = (array)($p['cpSearch'] ?? []);
    $card = (array)($p['cpCard'] ?? []);
    $s2[] = [($search['found'] ?? false) === true && ($search['reads_state'] ?? false) === true && ($search['positive'] ?? false) === true && ($search['compares'] ?? true) === false,
             'collect-payment search: the script draws from bal_state (\'unknown\' when absent), shows the amount as a positive figure and compares no balance', bs_show($search)];
    $s2[] = [($card['found'] ?? false) === true && ($card['reads_state'] ?? false) === true && ($card['positive'] ?? false) === true && ($card['compares'] ?? true) === false,
             'collect-payment card: the script draws from the state it is handed (\'unknown\' when none), shows the amount as a positive figure and compares no balance', bs_show($card)];
    $s2[] = [($search['passes'] ?? false) === true && ($card['picked'] ?? false) === true && ($card['takes'] ?? false) === true,
             'collect-payment: the picked row\'s bal_state travels to the card (crmPickResult, cpSelectCustomer)', bs_show([$search['passes'] ?? null, $card['picked'] ?? null, $card['takes'] ?? null])];
    // ShadowCompare: every verdict is 5.18.109's
    $grid = (array)($p['shadow'] ?? []);
    $moved = [];
    foreach ($grid as [$lg, $tl, $v]) {
        $want = bs_shadow_109((float)$lg, $tl === null ? null : (float)$tl);
        if ($v !== $want) $moved[] = "{$lg} vs " . ($tl === null ? 'none' : $tl) . ": {$v}, 5.18.109 {$want}";
    }
    $n = count(BS_SHADOW_LEGACY) * count(BS_SHADOW_TOOL);
    $s2[] = [count($grid) === $n && $moved === [], "ShadowCompare: every balance verdict over {$n} pairs is 5.18.109's", implode('; ', array_slice($moved, 0, 6)) ?: (string)count($grid)];
    $kinds = array_unique(array_column($grid, 2));
    sort($kinds);
    $s2[] = [$kinds === ['differ:amount', 'differ:sign', 'same:'], 'ShadowCompare: control — the grid holds a same, a sign and an amount verdict', bs_show($kinds)];
    $s2[] = [($p['shadowUnread'] ?? null) === 'same:', 'ShadowCompare: a balance neither side could read is \'same\', as in 5.18.109', (string)($p['shadowUnread'] ?? '')];

    $s3 = [];
    foreach (bs_regions($tree) as $name => $code) {
        $why = $code === null ? 'its place was not found exactly once' : bs_compares($code);
        $s3[] = [$why === '', "one rule: {$name} asks BalanceSign and compares no balance itself", $why];
    }
    foreach (['tabs/engage/wa_inbox.php', 'pwa/support.html', 'tabs/sales/collect_payment.php'] as $rel) {
        $src = (string)@file_get_contents($tree . '/' . $rel);
        $why = $src === '' ? 'not found' : bs_js_compares($src, false);
        $s3[] = [$why === '', "one rule: {$rel} compares no balance with a number anywhere", $why];
    }
    return ['1. The rule (lib/BalanceSign.php): below zero owes, above zero in credit, a cent either side clear, a balance not read unknown' => $s1,
            '2. Every reader, for a client who owes, one in credit, one clear, one whose read failed and one whose answer carried no balance' => $s2,
            '3. One rule: no reader carries the threshold or compares the balance itself' => $s3];
}

/** The failed cases' words. */
function bs_failed(array $sections): array
{
    $failed = [];
    foreach ($sections as $triples) foreach ($triples as [$ok, $m]) if (!$ok) $failed[] = $m;
    return $failed;
}

/** Of $wheres (the start of a case's words), those no failed case begins with. */
function bs_missed(array $sections, array $wheres): array
{
    $failed = bs_failed($sections);
    $missed = [];
    foreach ($wheres as $w) {
        $hit = false;
        foreach ($failed as $m) if (strpos($m, $w) === 0) { $hit = true; break; }
        if (!$hit) $missed[] = $w;
    }
    return $missed;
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

/** The weakened copies: name => [[file, anchor, replacement], …], [the start of each case that must fail]. */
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
    $flags = "'owes'         => \$state === BalanceSign::OWES,\n                'in_credit'    => \$state === BalanceSign::IN_CREDIT,";
    $owes  = "public static function owes(float \$accountBalance): bool\n    {\n        return \$accountBalance < -self::EPSILON;";
    $cred  = "public static function inCredit(float \$accountBalance): bool\n    {\n        return \$accountBalance > self::EPSILON;";
    $live  = 'is_numeric($raw) ? (float)$raw : null;';
    $rowState = "BalanceSign::stateOf(is_numeric(\$_r['bal'] ?? null) ? (float)\$_r['bal'] : null)";
    $first = ['getAccount: the client who owes', 'ACCOUNT block: the client who owes', 'get_my_balance: the client who owes',
              'WhatsApp answer: the client who owes', 'Inbox API: the client who owes', '360 API: the client who owes',
              'Inbox header, end to end: the client who owes', 'support CRM bar, end to end: the client who owes',
              'support 360 sheet, end to end: the client who owes', 'collect-payment page: the row that owes', 'index API: the row that owes',
              'collect-payment search, end to end: the row that owes', 'collect-payment card, end to end: the row that owes'];
    $unread = ['the rule: a balance not read', 'getAccount: the client whose uCRM answer', 'ACCOUNT block: the client whose uCRM answer',
               'get_my_balance: the client whose uCRM answer', 'WhatsApp answer: the client whose uCRM read failed', 'Inbox API: the client whose uCRM read failed',
               '360 API: the client whose uCRM read failed', 'collect-payment page: the row with no balance', 'index API: the row with no balance'];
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
            ['WhatsApp answer: the client who owes', 'WhatsApp answer: the client in credit', 'one rule: the WhatsApp answer']],
        'the Inbox header: the old script put back' => [[['tabs/engage/wa_inbox.php', $newJs, $oldJs]],
            ['Inbox header: the script draws', 'Inbox header, end to end: the client who owes', 'Inbox header, end to end: the client in credit',
             'Inbox header, end to end: the client whose uCRM read failed', 'one rule: tabs/engage/wa_inbox.php']],
        'the Inbox API: its state turned round' => [[['includes/api/api_whatsapp.php',
            "\$info['balance_state'] = BalanceSign::stateOf(\$_balLive);", "\$info['balance_state'] = BalanceSign::stateOf(\$_balLive === null ? null : -\$_balLive);"]],
            ['Inbox API: the client who owes', 'Inbox API: the client in credit', 'Inbox header, end to end: the client who owes',
             'support CRM bar, end to end: the client who owes']],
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
            ['WhatsApp answer: the client whose uCRM read failed', 'WhatsApp answer: the client whose uCRM answer carried no balance']],
        'the Inbox API: its state read off the 0 default' => [[['includes/api/api_whatsapp.php',
            "\$info['balance_state'] = BalanceSign::stateOf(\$_balLive);", "\$info['balance_state'] = BalanceSign::stateOf((float)\$info['balance']);"]],
            ['Inbox API: the client whose uCRM read failed', 'Inbox API: the client whose uCRM answer carried no balance',
             'Inbox header, end to end: the client whose uCRM read failed', 'support CRM bar, end to end: the client whose uCRM read failed']],
        'the 360 API: its state read off the 0 default' => [[['includes/api/api_whatsapp.php',
            "\$result['balance_state'] = BalanceSign::stateOf(\$_balLive);", "\$result['balance_state'] = BalanceSign::stateOf((float)\$result['balance']);"]],
            ['360 API: the client whose uCRM read failed', '360 API: the client whose uCRM answer carried no balance', 'support 360 sheet, end to end: the client whose uCRM read failed']],
        'the 360 API: its state turned round' => [[['includes/api/api_whatsapp.php',
            "\$result['balance_state'] = BalanceSign::stateOf(\$_balLive);", "\$result['balance_state'] = BalanceSign::stateOf(\$_balLive === null ? null : -\$_balLive);"]],
            ['360 API: the client who owes', '360 API: the client in credit', 'support 360 sheet, end to end: the client who owes']],
        // ── each page: an unknown state drawn as clear, or the old sign put back ──
        'the Inbox header: an unknown state drawn as clear' => [[['tabs/engage/wa_inbox.php',
            "            else if(st==='clear') parts.push('<span style=\"color:#16a34a;\">\$0 — clear</span>');\n            else parts.push('<span style=\"color:#94a3b8;\">balance not available</span>');",
            "            else parts.push('<span style=\"color:#16a34a;\">\$0 — clear</span>');"]],
            ['Inbox header, end to end: the client whose uCRM read failed', 'Inbox header, end to end: the client whose uCRM answer carried no balance']],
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
            ['collect-payment page: the row with no balance', 'collect-payment search, end to end: the row with no balance']],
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
        // ── ShadowCompare ──
        'ShadowCompare: its buckets changed (clear and in credit merged)' => [[['lib/ShadowCompare.php',
            'return \BalanceSign::state($a);', "return \\BalanceSign::owes(\$a) ? 'owes' : 'other';"]],
            ['ShadowCompare: every balance verdict']],
        'ShadowCompare: its own copy of the thresholds put back' => [[['lib/ShadowCompare.php',
            'return \BalanceSign::state($a);', "return \$a > 0.01 ? 'owed' : (\$a < -0.01 ? 'credit' : 'clear');"]],
            ['one rule: ShadowCompare']],
    ];
}

if (!function_exists('svc')) {
    /** The plugin's service locator, as the API's handlers call it; in a probe, the uCRM that answers from memory. */
    function svc(string $name) { return $GLOBALS['BS_SVC'][$name] ?? null; }
}

// ══ Run ══════════════════════════════════════════════════════════════════════════════════════════════════════════════
if (($argv[1] ?? '') === '--probe') {
    // Buffered, so that a handler's header() and any stray output of the plugin's code cannot come before the answer
    ob_start();
    $data = bs_probe_data((string)($argv[2] ?? ''));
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

echo "\n4. Weakened copies, each caught\n";
if ($withMutants) {
    // The control: a copy with no edit passes every case, so a copy that fails was failed by its edit.
    $t = bs_tree($root);
    $failed = bs_failed(bs_cases(bs_probe_run($t), $t));
    is_($failed === [], 'control: a copy with no edit passes every case', implode('; ', $failed));
    exec('rm -rf ' . escapeshellarg($t));
    foreach (bs_mutants() as $name => [$edits, $wheres]) {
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
            $missed = bs_missed(bs_cases(bs_probe_run($t), $t), $wheres);
            is_($missed === [], "caught: {$name}", 'not caught by: ' . implode('; ', $missed));
        }
        exec('rm -rf ' . escapeshellarg($t));
    }
}

echo "\n{$pass} passed, {$fail} failed\n";
exit($fail ? 1 : 0);
