<?php
declare(strict_types=1);
// 5.18.109 (root docs/81 §R): the 5.18.109 layer, which r108_less_build() applies first
require_once __DIR__ . '/r109_revert.php';
/**
 * TEST ONLY — 5.18.108 (root docs/77 §QF.12): the 5.18.108 layer, tests/fixtures/r107_revert.php's mechanism one release on.
 *
 * Every older boundary judges the tree against an older commit; to them a 5.18.108 hunk is an unmarked change and a
 * 5.18.108 file is undeclared. So 5.18.108 is taken out first, against 771a3c1 (5.18.107's release commit, from this
 * checkout's Git, never from a working tree), and the 5.18.107 layer then takes 5.18.107 out of what is left:
 * r107_less_build() reads r108_less() of the judged root (tests/fixtures/r107_revert.php), so every older boundary meets
 * 771a3c1's tree exactly as it did. 5.18.108's own hunks are judged once, by its own boundary (section YB).
 *
 *   R108_DECLARED        every file 5.18.108 changes or adds, each with its kind and its reason. R108_HELD: what 5.18.108
 *                        leaves byte for byte.
 *   R108_MARK            the marker, "5.18.108 … root docs/77 §" within one line.
 *   r108_hunks()         a hunk is 5.18.108's when the marker stands in its own added lines or in the 30 lines above it,
 *                        or when it only closes a block. r108_revert_file(): the same way.
 *   r108_revert_tree()   the judged tree with 5.18.108's new files removed, its marked hunks put back to 771a3c1's lines and
 *                        manifest.json's version put back from 5.18.108 to 5.18.107 (only where that line occurs exactly
 *                        once); the count of unmarked hunks it left.
 *   r108_less()          that tree for a judged root, cached per process by the sha256 of every R108_DECLARED file in it
 *                        (and of the older layers' declared files), re-checked at every call. A checkout whose Git cannot
 *                        supply 771a3c1 (at 5.18.107) is a failure of the test that asks — r108_less() throws — never a skip.
 *
 * Every person, number and message in these tests is fictitious.
 */

const R108_BASE      = '771a3c1';
const R108_BASE_FULL = '771a3c12fd92cf195ed51b480becd8e21b9939ed';
/** The marker, as a pattern over one line. */
const R108_MARK = '#5\.18\.108[^\n]{0,40}root docs/77 §#u';
/** What a release does not ship and a weakened copy does not carry (QF_N_SKIP, tests/quote_followup/declared.php). */
const R108_SKIP = ['docs', 'prototype', 'dishnet-mikrotik-control-plane', 'data', '.git', 'scripts'];

/** Every file 5.18.108 changes or adds: path => [kind, reason]. Filled as the build proceeds (root docs/77 §QF.10.2). */
const R108_DECLARED = [
    // ── M-QF1: the fees in the catalogue, the split, the contract (§QF.4) ────────────────────────────────────────────
    'assets/shop/catalogue.json'            => ['changed', '§QF.4.1 two fee items (kind fee, a period) and each kit\'s fees'],
    'lib/ShopCatalogue.php'                 => ['changed', '§QF.4.2 load() keeps a fee\'s kind and period and a kit\'s fees; feeItems(), feeNameKeys(); §QF.4.6 resolve() skips a fee'],
    'lib/FeeProducts.php'                   => ['new', '§QF.4.5 split(): the fees out of hardware with their statuses; §QF.12 Uganda\'s archived plans out of the plan list'],
    'lib/BrainContext.php'                  => ['changed', '§QF.4.5 the contract\'s three fee leaves, and build() carries them'],
    'workers/AiReplyWorker.php'             => ['changed', '§QF.4.5 the split in loadCatalogue(); §QF.7.1 the guard\'s fee sums; §QF.3.6 a fee refusal keeps the offer, with its daily alert; §QF.6 the YES and payment turn, its four hand-over paths on its own key, the cq and own_len records'],
    'web_chat.php'                          => ['changed', '§QF.4.5 the split before BrainContext::catalogue(); §QF.3.7 the website variant; §QF.3.6 a fee refusal keeps the flag'],
    'tools/ai_eval.php'                     => ['changed', '§QF.4.5 the split before the questions are asked'],
    // ── M-QF2: the staff summary and the website feed (§QF.5) ─────────────────────────────────────────────────────────
    'webhook.php'                           => ['changed', '§QF.5.2 the monthly fees in the first period, "then" only when every part is known; §QF.5.3 whQuoteFees(): the active plan wins'],
    'lib/PublicPriceFeed.php'               => ['changed', '§QF.5.6 build() takes the data directory: an inactive plan under quote_fees_enabled, and §QF.12 an archived plan on Uganda, are not published'],
    'prices.php'                            => ['changed', '§QF.5.6 the data directory to the feed'],
    'shop.php'                              => ['changed', '§QF.5.6 the data directory to the feed'],
    // ── M-QF5/M-QF6: the YES and payment turn, the hand-over keys, the follow-up scan (§QF.6, §QF.7.3) ────────────────
    'lib/QuoteYes.php'                      => ['new', '§QF.6.4 what counts as a YES, and which option'],
    'lib/PaymentClaim.php'                  => ['new', '§QF.6.11 a clear statement that money was sent'],
    'lib/QuoteInPlay.php'                   => ['changed', '§QF.6.3 condition 3b: sentAfter()'],
    'lib/AlertService.php'                  => ['changed', '§QF.6.7 handover() takes the caller\'s own key'],
    'lib/Handover.php'                      => ['changed', '§QF.6.7 escalate() passes the alert key'],
    'lib/FollowUpPolicy.php'                => ['changed', '§QF.7.3 threadText(): the model\'s own words only, operator texts removed'],
    'cron/followup_run.php'                 => ['changed', '§QF.7.3 the thread text through threadText()'],
    'tools/followup_doctor.php'             => ['changed', '§QF.7.3 the run\'s own thread text'],
    // ── M-QF3: the builder (§QF.3) ────────────────────────────────────────────────────────────────────────────────────
    'lib/ConnectionQuote.php'               => ['changed', '§QF.3 the full layout, PAY_LEAD, YES_CLOSING, WEB_CLOSING, the surface, figures() by layout, the fee refusals'],
    // ── M-QF4: the prompt, the guard, the kit note, the settings (§QF.7.1, §QF.7.2, §QF.8) ───────────────────────────
    'lib/DishNetAiBrain.php'                => ['changed', '§QF.4.5 the FEES list and the money rule\'s sentence; §QF.7.2 the full layout\'s QUOTATION wordings (WhatsApp, website)'],
    'lib/KitTaxNote.php'                    => ['changed', '§QF.8.2 FEE_NOTE: an unset key under quote_fees_enabled'],
    'tools/set_config.php'                  => ['changed', '§QF.8.1 the five keys, the switches\' order, the YES replies\' refusal; §QF.8.2 the reworded help'],
    // ── the tests ─────────────────────────────────────────────────────────────────────────────────────────────────────
    'tests/fixtures/r108_revert.php'        => ['new', '§QF.12 this layer'],
    'tests/fixtures/r107_revert.php'        => ['changed', '§QF.12 r107_less_build() reads r108_less() first'],
    'tests/quote_followup/QB_build.php'     => ['new', '§QF.10.1 QF01–QF17, QF78: the catalogue, the split and the builder'],
    'tests/quote_followup/QG_prompt.php'    => ['new', '§QF.10.1 QF30–QF32, QF75: the prompt, the guard, the kit note and the settings'],
    'tests/quote_followup/YB_boundary.php'  => ['new', '§QF.12 section YB, 5.18.108\'s own boundary against 771a3c1'],
    'tests/quote_followup/QY_yes.php'       => ['new', '§QF.10.1 QF40–QF77: the record, the YES and payment turns, the window, the keys, a fee refusal at offer time'],
    'tests/quote_followup/QV_web.php'       => ['new', '§QF.10.1 QF60–QF62: the website chat'],
    'tests/quote_followup/QT_followup.php'  => ['new', '§QF.10.1 QF59: the follow-up scan'],
    'tests/quote_followup/mutants_QF.php'   => ['new', '§QF.10.1 the weakened copies of Part QF (MQF1–MQF73, those carried), each caught by its section'],
    'manifest.json'                         => ['changed', '§QF.14 the version line, 5.18.107 → 5.18.108'],
    'SAFETY.md'                             => ['changed', '§QF.14 the 5.18.108 section of the VERSION LOG'],
    'tests/test_distributor_apply.php'      => ['changed', '§QF.14 the version pin, 5.18.107 → 5.18.108'],
    'tests/test_distributor_link_ucrm.php'  => ['changed', '§QF.14 the version pin, 5.18.107 → 5.18.108'],
    'tests/test_distributor_notify.php'     => ['changed', '§QF.14 the version pin, 5.18.107 → 5.18.108'],
    'tests/test_distributor_registry.php'   => ['changed', '§QF.14 the version pin, 5.18.107 → 5.18.108'],
    'tests/test_distributor_territory.php'  => ['changed', '§QF.14 the version pin, 5.18.107 → 5.18.108'],
    'tests/test_bank_boundaries.php'        => ['changed', '§QF.14 the version pin and its weakened copy, 5.18.107 → 5.18.108'],
    'tests/test_cashbook_physical_list.php' => ['changed', '§QF.14 the version pin, 5.18.107 → 5.18.108'],
    'tests/test_quote_company.php'          => ['changed', '§QF.14 I5\'s version pin, 5.18.107 → 5.18.108'],
    'tests/quote_followup/_lib.php'         => ['changed', '§QF.13.4 a copy planted for the 5.18.108 layer is asserted outside its markers\' windows (r108_outside)'],
    'tests/quote_followup/mutants_FX.php'   => ['changed', '§QF.13.4 XBM7 moved to lib/QuotedAlert.php, out of the YES turn\'s window, with r108_outside'],
    'tests/quote_followup/M_logging.php'    => ['changed', '§QF.12 M02\'s inbound and quotation dated three days before the real clock (quote_chase\'s first run reads back 30 days)'],
    'tests/quote_followup/Q_connection.php' => ['changed', '§QF.4.6 Q08 re-pointed: accessories counted by kind, the fees pinned'],
    'tests/quote_followup/FX_defects.php'   => ['changed', '§QF.12 XB01–XB05 judge r108_less() of the root'],
    'tests/test_shop_part1.php'             => ['changed', '§QF.4.6 a fee has no photo'],
    'tests/test_quote_summary.php'          => ['changed', '§QF.10.1 QF20–QF28 and the summary\'s weakened copies; §QF.12 the planted-character control read through the 5.18.108 layer'],
    // ── §QF.14 cut 2 and cut 3: three tests 5.18.108's own changes had left stale, corrected in cut 2 and declared here in
    //    cut 3 (cut 2 left them out, so every older boundary read them as undeclared) ──
    'tests/test_quote_tax_line.php'         => ['changed', '§QF.10.2 M-QF4: set_config\'s help shows the switch-on sentence of §QF.8.2, no longer the UCC wording'],
    'tests/voice_ack/mutants_F.php'         => ['changed', '§QF.6.7 V34w-b\'s anchor runs to escalate()\'s own last line, handoverOwner($channel))'],
    'tests/voice_media/mutants_K.php'       => ['changed', '§QF.6.7 V34a\'s block and V34b\'s line carry handover()\'s $alertKey'],
];

/** Every setting an added 5.18.108 line reads that 771a3c1 never read (judged by section YB). */
const R108_SETTINGS = [
    'quote_fees_enabled', 'connection_quote_full_enabled', 'connection_quote_yes_hours', 'connection_quote_yes_reply',
    'connection_quote_yes_reply_unsure',
    // an existing setting, read now by AlertService::handover's keyed branch exactly as its own branch reads it (§QF.6.7)
    'wa_handover_copy_central',
];

/** What 5.18.108 leaves byte for byte. */
const R108_HELD = [
    'lib/DishNetTools.php', 'lib/WaSendBudget.php', 'lib/StaffJobsGate.php', 'lib/TenantProfile.php', 'lib/QuoteTaxLine.php',
    'lib/PaymentOptions.php', 'cron/master.php', 'migrations/',
];

/** Is $rel declared — by its own entry, or under a declared new directory? The entry's path, or null. */
function r108_declared_entry(string $rel): ?string
{
    if (isset(R108_DECLARED[$rel])) return $rel;
    foreach (R108_DECLARED as $path => $row) {
        if (substr($path, -1) === '/' && strpos($rel, $path) === 0) return $path;
    }
    return null;
}

/** A plugin tree's files, rel => absolute, the skipped top-level directories left out. */
function r108_walk(string $tree): array
{
    $out = [];
    if (!is_dir($tree)) return $out;
    $it = new \RecursiveIteratorIterator(new \RecursiveCallbackFilterIterator(
        new \RecursiveDirectoryIterator($tree, \FilesystemIterator::SKIP_DOTS),
        function ($f) use ($tree) { return !in_array(explode('/', substr($f->getPathname(), strlen($tree) + 1))[0], R108_SKIP, true); }));
    foreach ($it as $f) if ($f->isFile()) $out[substr($f->getPathname(), strlen($tree) + 1)] = $f->getPathname();
    ksort($out);
    return $out;
}

/**
 * 771a3c1's plugin tree, from this checkout's Git, into $dir (made once per process; '' picks a folder under the
 * process's temporary folder): [dir|null, reason]. Its manifest must read 5.18.107. Never from a working tree. A checkout
 * that cannot supply it is a failure of the test that asks, never a skip.
 */
function r108_base(string $dir = ''): array
{
    static $got = null;
    if ($got !== null && is_dir((string)$got[0])) return $got;
    if ($dir === '') {   // a folder of its own, removed when the process ends (a caller's folder is the caller's to remove)
        $dir = rtrim(sys_get_temp_dir(), '/') . '/r108-base-' . getmypid() . '-' . bin2hex(random_bytes(3));
        register_shutdown_function(function () use ($dir) { exec('rm -rf ' . escapeshellarg($dir) . ' ' . escapeshellarg($dir . '.tar')); });
    }
    @mkdir($dir, 0700, true);
    $checkout = dirname(__DIR__, 2);
    $top = trim((string)shell_exec('git -C ' . escapeshellarg($checkout) . ' rev-parse --show-toplevel 2>/dev/null'));
    $o = [];
    exec('git -C ' . escapeshellarg($top !== '' ? $top : $checkout) . ' archive -o ' . escapeshellarg($dir . '.tar') . ' '
        . escapeshellarg(R108_BASE_FULL . ':dishnet-hybrid-sudan') . ' 2>&1 && tar -xf ' . escapeshellarg($dir . '.tar') . ' -C ' . escapeshellarg($dir) . ' 2>&1', $o, $rc);
    @unlink($dir . '.tar');
    $ver = (string)(json_decode((string)@file_get_contents($dir . '/manifest.json'), true)['information']['version'] ?? '');
    $got = ($rc === 0 && $ver === '5.18.107') ? [$dir, ''] : [null, 'git could not supply ' . R108_BASE . ' (5.18.107): rc ' . $rc . ' ' . trim(implode(' ', $o)) . ' version ' . $ver];
    return $got;
}

/**
 * The hunks of $new against $old (diff -U0), each [oldStart, oldLen, newStart, newLen, added lines, removed lines,
 * marked]. marked: R108_MARK in its own added lines, in the 30 lines above it, or a hunk that only closes a block —
 * qf_n_hunks' rule (tests/quote_followup/declared.php), with 5.18.108's marker.
 */
function r108_hunks(string $oldFile, string $newFile): array
{
    $nl = explode("\n", (string)@file_get_contents($newFile));
    $d = [];
    exec('diff -U0 ' . escapeshellarg(is_file($oldFile) ? $oldFile : '/dev/null') . ' ' . escapeshellarg($newFile), $d);
    $out = []; $i = -1;
    foreach ($d as $l) {
        if (preg_match('/^@@ -(\d+)(?:,(\d+))? \+(\d+)(?:,(\d+))? @@/', $l, $h)) {
            $out[++$i] = [(int)$h[1], ($h[2] ?? '') === '' ? 1 : (int)$h[2], (int)$h[3], ($h[4] ?? '') === '' ? 1 : (int)$h[4], [], [], false];
            continue;
        }
        if ($i < 0 || strpos($l, '+++ ') === 0 || strpos($l, '--- ') === 0) continue;
        if ($l !== '' && $l[0] === '+') $out[$i][4][] = substr($l, 1);
        if ($l !== '' && $l[0] === '-') $out[$i][5][] = substr($l, 1);
    }
    foreach ($out as $k => [$os, $ol, $ns, $len, $plus]) {
        $at = $len === 0 ? $ns : $ns - 1;
        $span = implode("\n", array_slice($nl, max(0, $at - 30), $at - max(0, $at - 30)));
        $closer = $plus !== [] && array_filter($plus, function ($x) { return !preg_match('/^\s*(?:<\?php\s+(?:endif|else|endforeach);\s*\?>|[})\];,]+)\s*$/', $x); }) === [];
        $out[$k][6] = preg_match(R108_MARK, implode("\n", $plus)) === 1 || preg_match(R108_MARK, $span) === 1 || $closer;
    }
    return $out;
}

/** $newFile's text with its marked hunks put back to $oldFile's lines; [text, unmarked hunk count]. */
function r108_revert_file(string $oldFile, string $newFile): array
{
    $old = explode("\n", (string)@file_get_contents($oldFile));
    $new = explode("\n", (string)@file_get_contents($newFile));
    $unmarked = 0;
    foreach (array_reverse(r108_hunks($oldFile, $newFile)) as [$os, $ol, $ns, $nl, , , $marked]) {
        if (!$marked) { $unmarked++; continue; }
        array_splice($new, $nl === 0 ? $ns : $ns - 1, $nl, array_slice($old, $ol === 0 ? $os : $os - 1, $ol));
    }
    return [implode("\n", $new), $unmarked];
}

/**
 * The judged tree with exactly 5.18.108's declared files and hunks taken out, built in $dest (the skipped directories left
 * out): every declared new file removed; every declared changed file's marked hunks put back to $base's lines (an unmarked
 * hunk stays, so the tree then differs from 771a3c1 there); manifest.json's version line put back. For the real tree the
 * result is 771a3c1's, file for file. Returns the count of unmarked hunks left in declared files.
 */
function r108_revert_tree(string $tree, string $base, string $dest): int
{
    @mkdir($dest, 0700, true);
    foreach (scandir($tree) ?: [] as $e) {
        if ($e === '.' || $e === '..' || in_array($e, R108_SKIP, true)) continue;
        exec('cp -R ' . escapeshellarg($tree . '/' . $e) . ' ' . escapeshellarg($dest . '/') . ' 2>/dev/null');
    }
    foreach (R108_DECLARED as $path => [$kind]) {
        if ($kind === 'new' && substr($path, -1) === '/' && !is_dir($base . '/' . $path)) exec('rm -rf ' . escapeshellarg($dest . '/' . rtrim($path, '/')));
    }
    $left = 0;
    foreach (r108_walk($dest) as $rel => $abs) {
        $entry = r108_declared_entry($rel);
        if ($entry === null) continue;
        if (R108_DECLARED[$entry][0] === 'new') { if (!is_file($base . '/' . $rel)) @unlink($abs); continue; }
        if (!is_file($base . '/' . $rel)) continue;
        if ($rel === 'manifest.json') {
            $s = (string)file_get_contents($abs);
            if (substr_count($s, '    "version": "5.18.108",') === 1) file_put_contents($abs, str_replace('    "version": "5.18.108",', '    "version": "5.18.107",', $s));
            continue;
        }
        [$text, $n] = r108_revert_file($base . '/' . $rel, $abs);
        $left += $n;
        file_put_contents($abs, $text);
    }
    return $left;
}

/** The cache key of r108_less(): the root's real path plus the sha256 of every R108_DECLARED file in it. */
function r108_less_key(string $real): string
{
    $h = hash_init('sha256');
    hash_update($h, $real . "\0");
    // also every file the older layers read after this one (R106_DECLARED, R105_DECLARED, when loaded), so a change to one
    // of them rebuilds this copy and, through its new folder, every older tree built from it — r106_less_key()'s rule
    $lists = R108_DECLARED + (defined('R107_DECLARED') ? constant('R107_DECLARED') : []) + (defined('R106_DECLARED') ? constant('R106_DECLARED') : [])
        + (defined('R105_DECLARED') ? constant('R105_DECLARED') : []);
    foreach ($lists as $path => $row) {
        $files = [];
        if (substr($path, -1) === '/') {
            $dir = $real . '/' . rtrim($path, '/');
            if (is_dir($dir)) {
                foreach (new \RecursiveIteratorIterator(new \RecursiveDirectoryIterator($dir, \FilesystemIterator::SKIP_DOTS)) as $f) {
                    if ($f->isFile()) $files[substr($f->getPathname(), strlen($real) + 1)] = $f->getPathname();
                }
                ksort($files);
            }
        } elseif (is_file($real . '/' . $path)) {
            $files[$path] = $real . '/' . $path;
        }
        foreach ($files as $rel => $abs) hash_update($h, $rel . "\0" . hash_file('sha256', $abs) . "\0");
    }
    return hash_final($h);
}

/**
 * The judged tree with 5.18.108 taken out, and the count of unmarked 5.18.108 hunks left: [dir, left]. Built under $tmp,
 * only from $root, and cached per process by r108_less_key() — re-checked at every call, rebuilt on any difference.
 * Throws when 771a3c1 cannot be had from Git, or when $root holds no plugin: a failure, never a skip.
 */
function r108_less_build(string $root, string $tmp): array
{
    static $cache = [];
    // 5.18.109 (root docs/81 §R): 5.18.109 taken out first, against 3767406, so this layer meets 5.18.108's tree exactly
    // as before (r109_less throws, as this does, when Git cannot supply its base or the root holds no plugin)
    $real = realpath(r109_less($root, $tmp));
    if ($real === false || !is_file($real . '/manifest.json')) throw new \RuntimeException('r108_less: ' . $root . ' holds no plugin');
    $key = r108_less_key($real);
    if (isset($cache[$key]) && is_dir($cache[$key][0])) return $cache[$key];
    [$base, $why] = r108_base(rtrim($tmp, '/') . '/r108-base');
    if ($base === null) throw new \RuntimeException('r108_less: ' . $why);
    $dest = rtrim($tmp, '/') . '/r108-less-' . substr($key, 0, 12) . '-' . bin2hex(random_bytes(3));
    $left = r108_revert_tree($real, $base, $dest);
    if (r108_less_key($real) !== $key) throw new \RuntimeException('r108_less: ' . $root . ' changed while 5.18.108 was taken out of it');
    $cache[$key] = [$dest, $left];
    return $cache[$key];
}

/** The judged tree $root with 5.18.108 taken out against 771a3c1: its folder (root docs/77 §QF.12; root docs/76 §I rule 6). */
function r108_less(string $root, string $tmp): string
{
    return r108_less_build($root, $tmp)[0];
}

/** The count of unmarked 5.18.108 hunks r108_less() left in $root's declared files (0 for the real tree). */
function r108_less_left(string $root, string $tmp): int
{
    return r108_less_build($root, $tmp)[1];
}

/**
 * A weakened copy's own check, r105_planted_outside()'s rule one release on (root docs/77 §QF.12; root docs/76 §I rule 6): the edit it plants stands in a hunk
 * the 5.18.108 layer leaves in place — unmarked, and at least $min lines below every 5.18.108 marker above it (the layer's
 * own rule: a marker in the hunk's added lines or in the 30 lines above it; one below cannot mark it). '' when it does,
 * else why not. QN8 needed it: step 2's I3 re-point put a marker 24 lines above its old anchor in
 * tests/test_quote_company.php, and the layer then put the planted edit back without a word (review, 26 Nov).
 */
function r108_planted_outside(string $tree, string $rel, int $min = 31): string
{
    [$base, $why] = r108_base();
    if ($base === null) return $why;
    $new = $tree . '/' . $rel;
    $old = $base . '/' . $rel;
    if (!is_file($new) || !is_file($old)) return $rel . ' is not in both the copy and ' . R108_BASE;
    $marks = [];
    foreach (explode("\n", (string)file_get_contents($new)) as $i => $l) if (preg_match(R108_MARK, $l) === 1) $marks[] = $i + 1;
    $unmarked = [];
    foreach (r108_hunks($old, $new) as [$os, $ol, $ns, $nl, , , $marked]) {
        if (!$marked) $unmarked[] = [$ns, $nl === 0 ? $ns : $ns + $nl - 1];
    }
    if ($unmarked === []) return 'no unmarked hunk in ' . $rel . ': the 5.18.108 layer would put the planted edit back without a word';
    foreach ($unmarked as [$a, $b]) foreach ($marks as $m) {
        if ($m > $b) continue;
        $d = $m < $a ? $a - $m : 0;
        if ($d < $min) return $rel . ' +' . $a . '…' . $b . ' stands ' . $d . ' line(s) below the 5.18.108 marker at line ' . $m . ' (at least ' . $min . ' asked)';
    }
    return '';
}

/** $rel in r108_less()'s tree for $root: its path, or null where 5.18.108 taken out leaves no such file. */
function r108_file(string $root, string $tmp, string $rel): ?string
{
    $p = r108_less($root, $tmp) . '/' . $rel;
    return is_file($p) ? $p : null;
}
