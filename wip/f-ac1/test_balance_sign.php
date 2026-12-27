<?php
declare(strict_types=1);
/**
 * test_balance_sign.php — 5.18.110 (root docs/82 §AC.16, F-AC1): which way round uCRM's accountBalance is, read by
 * one rule, lib/BalanceSign.php, in every place that turns it into words or flags.
 *
 * On this business's uCRM a NEGATIVE accountBalance is what the customer owes and a positive one is a credit in their
 * favour: on 26 Sep 2026 a client with one unpaid invoice and no payment read a negative balance equal to that invoice,
 * and accountOutstanding the same amount, positive (root docs/37 §B and §I). Five readers had it the other way round.
 *
 *    1. the rule: owes, in credit and clear on both sides of zero, and the two amounts
 *    2. every reader, for a client who owes (balance negative), one in credit (positive) and one clear (zero):
 *       DishNetTools::getAccount()'s owes and in_credit, from a uCRM that answers from memory; the prompt's ACCOUNT
 *       block, fed getAccount()'s own answer as the worker feeds it; CustomerDataTools' get_my_balance state; the
 *       older WhatsApp path's fixed answer (WaAutoReplyService::balanceReply()); and the staff Inbox header — the API's
 *       wa_crm_client_info handler run from its own source, and what the page's script draws for the state it answers
 *    3. one rule: no reader carries the threshold or compares the balance itself; each asks BalanceSign
 *    4. weakened copies, each caught: the old sign put back in each reader, a second copy of the rule, the Inbox API's
 *       state turned round, the clear band dropped, and the shared rule turned round — which must be caught in EVERY
 *       reader, or that reader is not reading the shared rule
 *
 * Sections 1 and 2 are computed by a probe (--probe <tree>) in a process of its own over a plugin tree, so a weakened
 * copy is judged by the very same cases. The Inbox page's script is read, not run: this suite has no browser. Every
 * client, name and amount here is fictitious; nothing leaves the machine. `--no-mutants` skips 4.
 */

/** The fictitious clients, with uCRM's accountBalance as it stands. */
const BS_CLIENTS = [
    'owing'  => ['id' => 7,  'first' => 'Test', 'last' => 'Owing',  'balance' => -1234.5],
    'credit' => ['id' => 9,  'first' => 'Test', 'last' => 'Credit', 'balance' => 678.25],
    'clear'  => ['id' => 11, 'first' => 'Test', 'last' => 'Clear',  'balance' => 0.0],
];
const BS_WHO = [
    'owing'  => 'the client who owes (balance -1234.5)',
    'credit' => 'the client in credit (balance 678.25)',
    'clear'  => 'the clear client (balance 0)',
];
/** What each reader must give, per client. */
const BS_WANT = [
    'owing'  => ['owes' => true,  'in_credit' => false, 'block' => '- Balance: 1,234.50 OWED by the customer',
                 'state' => 'owed',   'api' => 'owes',      'draw' => ['word' => 'Owes',   'colour' => '#dc2626']],
    'credit' => ['owes' => false, 'in_credit' => true,  'block' => '- Balance: 678.25 in CREDIT',
                 'state' => 'credit', 'api' => 'in_credit', 'draw' => ['word' => 'Credit', 'colour' => '#16a34a']],
    'clear'  => ['owes' => false, 'in_credit' => false, 'block' => '- Balance: 0.00 — nothing owed',
                 'state' => 'clear',  'api' => 'clear',     'draw' => ['word' => '$0',     'colour' => '#16a34a']],
];
/** The WhatsApp answer, per client: what it must say, what it must not, and the case's words. */
const BS_WA = [
    'owing'  => [['your current balance is UGX 1,234.50.', 'Once paid, send 2 here to confirm.'], ['credit'],
                 'is asked to pay UGX 1,234.50 and told of no credit'],
    'credit' => [['you actually have a credit of UGX 678.25 on your account.'], ['send 2', 'pay via'],
                 'is told of a credit of UGX 678.25 and not asked to pay'],
    'clear'  => [['your account is all clear'], ['credit', 'send 2'],
                 'is told all is clear, with no credit and nothing to pay'],
];
/** The rule's own cases: the two balances above, and a cent either side of zero. */
const BS_RULE = [
    [-1234.5, 'owes'], [-0.02, 'owes'], [-0.011, 'owes'], [-0.01, 'clear'], [0.0, 'clear'],
    [0.01, 'clear'], [0.011, 'in_credit'], [0.02, 'in_credit'], [678.25, 'in_credit'],
];

/** A uCRM that answers from memory: the one client, and no invoice or payment. */
function bs_crm(array $c)
{
    return new class('http://127.0.0.1:9', 'bs-test-key', $c) extends CrmApiClient {
        private $c;
        public function __construct(string $u, string $k, array $c) { parent::__construct($u, $k); $this->c = $c; }
        public function get(string $path): ?array
        {
            if ($path !== 'clients/' . $this->c['id']) return [];
            return ['id' => $this->c['id'], 'firstName' => $this->c['first'], 'lastName' => $this->c['last'],
                    'isLead' => false, 'accountBalance' => $this->c['balance']];
        }
    };
}

/** A gateway shaped as the production one (UcrmCustomerDataGateway: 'balance' is uCRM's accountBalance), one client. */
function bs_gateway(array $c)
{
    return new class($c) implements CustomerDataGateway {
        private $c;
        public function __construct(array $c) { $this->c = $c; }
        public function client(int $clientId): ?array
        {
            return $clientId === (int)$this->c['id']
                ? ['status' => 'Active', 'balance' => (float)$this->c['balance'], 'currency' => 'UGX'] : null;
        }
        public function services(int $clientId): array { return []; }
        public function invoices(int $clientId): array { return []; }
        public function invoiceByNumber(string $number): ?array { return null; }
        public function payments(int $clientId): array { return []; }
        public function kits(int $clientId): array { return []; }
        public function kitBySerial(string $serial): ?array { return null; }
        public function tickets(int $clientId): array { return []; }
    };
}

/** The first line of $text that starts with $prefix, or ''. */
function bs_line(string $text, string $prefix): string
{
    foreach (explode("\n", $text) as $l) if (strpos($l, $prefix) === 0) return $l;
    return '';
}

/** The Inbox API's wa_crm_client_info handler, its own source run as the API runs it: what it answers. */
function bs_run_handler(string $handler, array $c): array
{
    $GLOBALS['BS_SVC'] = ['crm' => bs_crm($c)];
    $act = 'wa_crm_client_info';
    $_GET = ['client_id' => (string)$c['id']];
    $answer = null;
    $ok2 = function ($data) use (&$answer) { $answer = $data; };
    $er2 = function ($msg, $code = 400) { throw new \RuntimeException('the handler refused: ' . $code . ' ' . $msg); };
    eval($handler);
    return is_array($answer) ? $answer : ['error' => 'the handler did not answer'];
}

/**
 * What the Inbox page's script draws for each state the API answers — the span's first word and its colour — whether
 * it reads that state, and whether it compares any balance with a number itself. Read from the script's text.
 */
function bs_page_draws(string $page): array
{
    $a = strpos($page, "ap('wa_crm_client_info'");
    $b = $a === false ? false : strpos($page, "['catch']", $a);
    if ($a === false || $b === false || substr_count($page, "ap('wa_crm_client_info'") !== 1) return ['found' => false];
    $js = substr($page, $a, $b - $a);
    preg_match_all('/if\(st===\'([a-z_]+)\'\)\s*parts\.push\(\'<span style="color:(#[0-9a-f]{6})[^"]*">([^\s<\']+)/', $js, $m, PREG_SET_ORDER);
    $draws = [];
    foreach ($m as $x) if (!isset($draws[$x[1]])) $draws[$x[1]] = ['word' => $x[3], 'colour' => $x[2]];
    return ['found'       => true,
            'reads_state' => (bool)preg_match('/\bst\s*=\s*String\(\s*info\.balance_state\b/', $js),
            'compares'    => (bool)preg_match('/[<>]=?\s*-?\d/', $js) || strpos($js, '0.01') !== false,
            'draws'       => $draws];
}

/** Sections 1 and 2 over $tree: every reader for every client, then the rule. Run in a process of its own (--probe). */
function bs_probe_data(string $tree): array
{
    $out = ['error' => ''];
    try {
        // getAccount(), from a uCRM that answers from memory; DishNetTools loads the rule itself
        require_once $tree . '/lib/CrmApiClient.php';
        require_once $tree . '/lib/DishNetTools.php';
        $accounts = [];
        foreach (BS_CLIENTS as $k => $c) {
            $tools = new DishNetTools(null, [], $tree);
            $crm = new \ReflectionProperty(DishNetTools::class, 'crm');
            $crm->setAccessible(true);
            $crm->setValue($tools, bs_crm($c));
            $r = $tools->getAccount((int)$c['id']);
            $accounts[$k] = is_array($r['data'] ?? null) ? $r['data'] : [];
            $out['getAccount'][$k] = ['ok' => (bool)($r['ok'] ?? false), 'balance' => $accounts[$k]['balance'] ?? null,
                                      'owes' => $accounts[$k]['owes'] ?? null, 'in_credit' => $accounts[$k]['in_credit'] ?? null];
        }
        // the prompt's ACCOUNT block, fed getAccount()'s own answer as the worker feeds it
        require_once $tree . '/lib/DishNetAiBrain.php';
        $block = new \ReflectionMethod('DishNetAiBrain', 'dataBlock');
        $block->setAccessible(true);
        $brain = new DishNetAiBrain(['claude_api_key' => 'bs-test-key']);
        foreach ($accounts as $k => $a) {
            $out['accountBlock'][$k] = bs_line((string)$block->invoke($brain, ['channel' => 'account', 'message' => 'x', 'account' => $a]), '- Balance:');
        }
        // get_my_balance, through a gateway shaped as the production one
        require_once $tree . '/lib/CustomerDataTools.php';
        foreach (BS_CLIENTS as $k => $c) {
            $r = (new CustomerDataTools(['status' => CustomerIdentity::IDENTIFIED, 'client_id' => (int)$c['id']], bs_gateway($c)))->call('get_my_balance');
            $out['getMyBalance'][$k] = is_array($r['data'] ?? null) ? $r['data'] : ['error' => (string)($r['error'] ?? '?')];
        }
        // the older WhatsApp path's fixed answer
        require_once $tree . '/lib/WaAutoReplyService.php';
        $wa = new \ReflectionMethod('WaAutoReplyService', 'balanceReply');
        $wa->setAccessible(true);
        foreach (BS_CLIENTS as $k => $c) $out['waReply'][$k] = (string)$wa->invoke(null, 'Test', (float)$c['balance'], 'UGX ', '');
        // the staff Inbox header: the API's handler, then what the page's script draws
        $api = (string)file_get_contents($tree . '/includes/api/api_whatsapp.php');
        $from = strpos($api, '    // ── wa_crm_client_info:');
        $to = $from === false ? false : strpos($api, '    // ── wa_link_client:', $from);
        if ($from === false || $to === false || substr_count($api, '// ── wa_crm_client_info:') !== 1) {
            throw new \RuntimeException('the Inbox API\'s wa_crm_client_info handler was not found exactly once');
        }
        foreach (BS_CLIENTS as $k => $c) $out['inboxApi'][$k] = bs_run_handler(substr($api, $from, $to - $from), $c);
        $out['inboxPage'] = bs_page_draws((string)file_get_contents($tree . '/tabs/engage/wa_inbox.php'));
        // the rule itself
        foreach (BS_RULE as [$v]) {
            $out['rule'][] = ['state' => BalanceSign::state($v), 'owes' => BalanceSign::owes($v), 'in_credit' => BalanceSign::inCredit($v),
                              'owed' => BalanceSign::owedAmount($v), 'credit' => BalanceSign::creditAmount($v)];
        }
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

/** Each reader's code in the tree's own files, comments taken out; null where its place is not found exactly once. */
function bs_regions(string $tree): array
{
    $at = [
        'getAccount'          => ['lib/DishNetTools.php', 'public function getAccount(', 'public function getInvoices('],
        'the ACCOUNT block'   => ['lib/DishNetAiBrain.php', '$d .= "\nACCOUNT:\n";', '$inv = $acct[\'invoice\']'],
        'get_my_balance'      => ['lib/CustomerDataTools.php', 'private function get_my_balance()', 'private function get_my_last_payment()'],
        'the WhatsApp answer' => ['lib/WaAutoReplyService.php', 'private function accountsBalance(', 'private function accountsLastPayment('],
        'the Inbox API'       => ['includes/api/api_whatsapp.php', '// ── wa_crm_client_info:', '// ── wa_link_client:'],
    ];
    $out = [];
    foreach ($at as $name => [$rel, $from, $to]) {
        $src = (string)@file_get_contents($tree . '/' . $rel);
        $a = strpos($src, $from);
        $b = $a === false ? false : strpos($src, $to, $a);
        if ($a === false || $b === false || substr_count($src, $from) !== 1) { $out[$name] = null; continue; }
        $code = '';
        foreach (token_get_all('<?php ' . substr($src, $a, $b - $a)) as $tk) {
            if (is_array($tk) && in_array($tk[0], [T_COMMENT, T_DOC_COMMENT], true)) continue;
            $code .= is_array($tk) ? $tk[1] : $tk;
        }
        $out[$name] = $code;
    }
    return $out;
}

/** Why a reader's code is not reading the one rule, or ''. */
function bs_compares(string $code): string
{
    if (strpos($code, '0.01') !== false) return 'it carries the threshold 0.01 itself';
    if (preg_match('/\$(?:balance|bal|amount)\s*[<>]|(?<![=\-])[<>]=?\s*\$(?:balance|bal|amount)\b|\[\'balance\'\]\s*[<>]/', $code, $m)) {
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
        $s1[] = [($r['state'] ?? null) === $want && ($r['owes'] ?? null) === ($want === 'owes') && ($r['in_credit'] ?? null) === ($want === 'in_credit'),
                 "the rule: {$v} is {$want}", bs_show($r)];
    }
    $o = (array)($p['rule'][0] ?? []);
    $c = (array)($p['rule'][8] ?? []);
    $s1[] = [bs_eqf($o['owed'] ?? null, 1234.5) && bs_eqf($o['credit'] ?? null, 0.0), 'the rule: a balance of -1234.5 is 1234.5 owed and no credit', bs_show($o)];
    $s1[] = [bs_eqf($c['credit'] ?? null, 678.25) && bs_eqf($c['owed'] ?? null, 0.0), 'the rule: a balance of 678.25 is 678.25 in credit and nothing owed', bs_show($c)];

    $s2 = [];
    $draws = (array)($p['inboxPage']['draws'] ?? []);
    foreach (BS_CLIENTS as $k => $cl) {
        $w = BS_WANT[$k];
        $who = BS_WHO[$k];
        $g = (array)($p['getAccount'][$k] ?? []);
        $s2[] = [($g['ok'] ?? false) === true && ($g['owes'] ?? null) === $w['owes'] && ($g['in_credit'] ?? null) === $w['in_credit'],
                 "getAccount: {$who} is " . ($w['owes'] ? 'owes, not in credit' : ($w['in_credit'] ? 'in credit, not owes' : 'neither owes nor in credit')), bs_show($g)];
        $s2[] = [bs_eqf($g['balance'] ?? null, (float)$cl['balance']), "getAccount: {$who} keeps uCRM's balance, its sign unchanged", bs_show($g)];
        $line = (string)($p['accountBlock'][$k] ?? '');
        $s2[] = [$line === $w['block'], "ACCOUNT block: {$who} reads '{$w['block']}'", $line];
        $b = (array)($p['getMyBalance'][$k] ?? []);
        $s2[] = [($b['state'] ?? null) === $w['state'], "get_my_balance: {$who} is '{$w['state']}'", bs_show($b)];
        $s2[] = [bs_eqf($b['amount'] ?? null, (float)$cl['balance']) && ($b['currency'] ?? null) === 'UGX',
                 "get_my_balance: {$who} carries uCRM's amount, its sign unchanged, and the currency", bs_show($b)];
        $t = (string)($p['waReply'][$k] ?? '');
        [$must, $mustNot, $says] = BS_WA[$k];
        $ok = $t !== '';
        foreach ($must as $x) $ok = $ok && strpos($t, $x) !== false;
        foreach ($mustNot as $x) $ok = $ok && stripos($t, $x) === false;
        $s2[] = [$ok, "WhatsApp answer: {$who} {$says}", $t];
        $a = (array)($p['inboxApi'][$k] ?? []);
        $s2[] = [($a['balance_state'] ?? null) === $w['api'] && bs_eqf($a['balance'] ?? null, (float)$cl['balance']),
                 "Inbox API: {$who} is balance_state '{$w['api']}', with uCRM's balance unchanged", bs_show($a)];
        $d = $draws[(string)($a['balance_state'] ?? '')] ?? null;
        $s2[] = [$d === $w['draw'], "Inbox header, end to end: {$who} is shown '{$w['draw']['word']}' in "
                 . ($w['draw']['colour'] === '#dc2626' ? 'red' : 'green'), bs_show(['state' => $a['balance_state'] ?? null, 'drawn' => $d])];
    }
    $pg = (array)($p['inboxPage'] ?? []);
    $s2[] = [($pg['found'] ?? false) === true && ($pg['reads_state'] ?? false) === true && ($pg['compares'] ?? true) === false,
             'Inbox page: the script draws from balance_state and compares no balance with a number itself', bs_show($pg)];
    $s2[] = [($draws['owes'] ?? null) === BS_WANT['owing']['draw'] && ($draws['in_credit'] ?? null) === BS_WANT['credit']['draw']
             && ($draws['clear'] ?? null) === BS_WANT['clear']['draw'],
             'Inbox page: owes is drawn "Owes" in red, in_credit "Credit" in green, clear "$0" in green', bs_show($draws)];

    $s3 = [];
    foreach (bs_regions($tree) as $name => $code) {
        $why = $code === null ? 'its place was not found exactly once' : bs_compares($code);
        $s3[] = [$why === '', "one rule: {$name} asks BalanceSign and compares no balance itself", $why];
    }
    return ['1. The rule (lib/BalanceSign.php): below zero owes, above zero in credit, a cent either side clear' => $s1,
            '2. Every reader, for a client who owes, one in credit and one clear' => $s2,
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

/** A copy of what the probe reads — lib/, the tenant profiles, the Inbox API and the Inbox page — in a folder of its own. */
function bs_tree(string $root): string
{
    $t = rtrim(sys_get_temp_dir(), '/') . '/bs-tree-' . getmypid() . '-' . bin2hex(random_bytes(3));
    @mkdir($t . '/includes/api', 0700, true);
    @mkdir($t . '/tabs/engage', 0700, true);
    foreach (['lib', 'profiles'] as $d) {
        if (is_dir($root . '/' . $d)) exec('cp -R ' . escapeshellarg($root . '/' . $d) . ' ' . escapeshellarg($t . '/'));
    }
    copy($root . '/includes/api/api_whatsapp.php', $t . '/includes/api/api_whatsapp.php');
    copy($root . '/tabs/engage/wa_inbox.php', $t . '/tabs/engage/wa_inbox.php');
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
            var st=String(info.balance_state||'');
            var amt=Math.abs(parseFloat(info.balance||0)).toFixed(2);
            var parts=[];
            if(st==='owes') parts.push('<span style="color:#dc2626;font-weight:700;">Owes ' + <?= json_encode(dn_cur($config)) ?> +amt+'</span>');
            else if(st==='in_credit') parts.push('<span style="color:#16a34a;">Credit ' + <?= json_encode(dn_cur($config)) ?> +amt+'</span>');
            else if(st==='clear') parts.push('<span style="color:#16a34a;">$0 — clear</span>');
JS;
    $flags = "'owes'         => BalanceSign::owes(\$balance),\n                'in_credit'    => BalanceSign::inCredit(\$balance),";
    $owes  = "public static function owes(float \$accountBalance): bool\n    {\n        return \$accountBalance < -self::EPSILON;";
    $cred  = "public static function inCredit(float \$accountBalance): bool\n    {\n        return \$accountBalance > self::EPSILON;";
    $first = ['getAccount: the client who owes', 'ACCOUNT block: the client who owes', 'get_my_balance: the client who owes',
              'WhatsApp answer: the client who owes', 'Inbox API: the client who owes', 'Inbox header, end to end: the client who owes'];
    return [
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
            "BalanceSign::owes(\$amount) ? 'owed' : (BalanceSign::inCredit(\$amount) ? 'credit' : 'clear')",
            "\$amount > 0.01 ? 'owed' : (\$amount < -0.01 ? 'credit' : 'clear')"]],
            ['get_my_balance: the client who owes', 'get_my_balance: the client in credit', 'one rule: get_my_balance']],
        'the WhatsApp answer: the old sign put back' => [[
            ['lib/WaAutoReplyService.php', 'if (\BalanceSign::owes($balance)) {', 'if ($balance > 0.01) {'],
            ['lib/WaAutoReplyService.php', 'if (\BalanceSign::inCredit($balance)) {', 'if ($balance < -0.01) {']],
            ['WhatsApp answer: the client who owes', 'WhatsApp answer: the client in credit', 'one rule: the WhatsApp answer']],
        'the Inbox header: the old script put back' => [[['tabs/engage/wa_inbox.php', $newJs, $oldJs]],
            ['Inbox page: the script draws', 'Inbox header, end to end: the client who owes', 'Inbox header, end to end: the client in credit']],
        'the Inbox API: its state turned round' => [[['includes/api/api_whatsapp.php',
            "BalanceSign::state((float)\$info['balance'])", "BalanceSign::state(-(float)\$info['balance'])"]],
            ['Inbox API: the client who owes', 'Inbox API: the client in credit', 'Inbox header, end to end: the client who owes']],
        'the rule: the clear band dropped below zero' => [[['lib/BalanceSign.php', $owes,
            "public static function owes(float \$accountBalance): bool\n    {\n        return \$accountBalance < 0.0;"]],
            ['the rule: -0.01 is clear']],
        'the shared rule turned round' => [[
            ['lib/BalanceSign.php', $owes, "public static function owes(float \$accountBalance): bool\n    {\n        return \$accountBalance > self::EPSILON;"],
            ['lib/BalanceSign.php', $cred, "public static function inCredit(float \$accountBalance): bool\n    {\n        return \$accountBalance < -self::EPSILON;"]],
            array_merge(['the rule: -1234.5 is owes', 'the rule: 678.25 is in_credit'], $first)],
    ];
}

if (!function_exists('svc')) {
    /** The plugin's service locator, as the Inbox API's handler calls it; in a probe, the uCRM that answers from memory. */
    function svc(string $name) { return $GLOBALS['BS_SVC'][$name] ?? null; }
}

// ══ Run ══════════════════════════════════════════════════════════════════════════════════════════════════════════════
if (($argv[1] ?? '') === '--probe') {
    echo json_encode(bs_probe_data((string)($argv[2] ?? '')), JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE
        | JSON_PRESERVE_ZERO_FRACTION | JSON_INVALID_UTF8_SUBSTITUTE), "\n";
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
