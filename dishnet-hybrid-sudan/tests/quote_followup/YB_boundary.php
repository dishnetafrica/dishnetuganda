<?php
declare(strict_types=1);
/*
 * Section YB — 5.18.108's own boundary, against 771a3c1 from Git (root docs/77 §QF.12): tests/fixtures/r108_revert.php's
 * R108_DECLARED, R108_HELD and R108_SETTINGS judged as 5.18.107's XB01–XB05 judge R107's. TEST ONLY.
 */
$QF_SECTIONS['YB'] = ['title' => 'The 5.18.108 boundary, against 771a3c1 from Git (root docs/77 §QF.12)', 'run' => function (QfCtx $ctx) {
    require_once dirname(__DIR__) . '/fixtures/r106_revert.php';   // R108_MARK, and the 5.18.108 layer they load
    [$B, $why] = r108_base($ctx->dir('r108-base'));
    $ctx->t($B !== null, 'YB00 control: Git supplies ' . R108_BASE . ' (5.18.107) — without it nothing below is measured: a failure, never a skip', (string)$why);
    if ($B === null) return;
    $base = r108_walk($B);
    // 5.18.109 (root docs/81 §R): the judged root with 5.18.109 taken out against 3767406 (r109_less), so YB judges
    // 5.18.108's own hunks exactly as before; 5.18.109's are section ZB's
    $T = r109_less($ctx->root, $ctx->dir('r109'));
    $tree = r108_walk($T);
    $ctx->t(count($base) > 1000 && isset($tree['cron/followup_send.php'], $base['cron/followup_send.php'], $base['webhook.php']),
            'YB00 control: both walks see the plugin (' . count($base) . ' and ' . count($tree) . ' files)');
    $changed = []; $added = []; $removed = [];
    foreach ($tree as $rel => $p) {
        if (!isset($base[$rel])) { $added[] = $rel; continue; }
        if (hash_file('sha256', $p) !== hash_file('sha256', $base[$rel])) $changed[] = $rel;
    }
    foreach ($base as $rel => $p) if (!isset($tree[$rel])) $removed[] = $rel;

    $ctx->run('YB01 exactly the declared files change or are added, none is removed; each new one is new, each changed one existed and changed', function () use ($ctx, $changed, $added, $removed, $base) {
        $moved = array_merge($changed, $added);
        $undeclared = array_values(array_filter($moved, function ($r) { return r108_declared_entry($r) === null; }));
        $kind = [];
        foreach ($moved as $r) {
            $e = r108_declared_entry($r);
            if ($e === null) continue;
            if (R108_DECLARED[$e][0] === 'new' && isset($base[$r])) $kind[] = $r . ' (declared new, but ' . R108_BASE . ' has it)';
            if (R108_DECLARED[$e][0] === 'changed' && !isset($base[$r])) $kind[] = $r . ' (declared changed, but ' . R108_BASE . ' has none)';
        }
        $still = [];
        foreach (R108_DECLARED as $p => $row) {
            if (!in_array($row[0], ['new', 'changed'], true) || trim((string)($row[1] ?? '')) === '') $kind[] = $p . ' (no kind or no reason)';
            if (substr($p, -1) !== '/' && !in_array($p, $moved, true)) $still[] = $p;
        }
        $ctx->eq([$undeclared, $removed, $kind, $still], [[], [], [], []],
                 'YB01 against ' . R108_BASE . ' the tree changes or adds exactly the ' . count(R108_DECLARED) . ' declared entries (undeclared, removed, wrong kind, declared but unchanged)');
    });

    $ctx->run('YB02 every hunk of every declared changed file carries the 5.18.108 marker, none 5.18.107\'s; manifest.json, when declared, changes its version line only', function () use ($ctx, $B, $changed, $T) {
        $bad = []; $n = 0;
        foreach ($changed as $rel) {
            $e = r108_declared_entry($rel);
            if ($rel === 'manifest.json' || $e === null || R108_DECLARED[$e][0] !== 'changed') continue;
            foreach (r108_hunks($B . '/' . $rel, $T . '/' . $rel) as [$os, $ol, $ns, $nl, $plus, , $marked]) {
                $n++;
                if (!$marked) $bad[] = $rel . ' +' . $ns . ',' . $nl . ' (no 5.18.108 marker in it or the 30 lines above)';
                if (preg_match(R107_MARK, implode("\n", $plus)) === 1) $bad[] = $rel . ' +' . $ns . ',' . $nl . ' (carries 5.18.107\'s marker)';
            }
        }
        $ctx->eq($bad, [], 'YB02 every hunk is 5.18.108\'s by its marker');
        $ctx->t($n >= 20, 'YB02 control: the hunks were read (' . $n . ')');
        if (isset(R108_DECLARED['manifest.json'])) {
            $mh = array_map(function ($h) { return [$h[4], $h[5]]; }, r108_hunks($B . '/manifest.json', $T . '/manifest.json'));
            $ctx->eq($mh, [[['    "version": "5.18.108",'], ['    "version": "5.18.107",']]], 'YB02 manifest.json: one hunk, its version line, 5.18.107 → 5.18.108');
        }
    });

    $ctx->run('YB03 what 5.18.108 holds is ' . R108_BASE . '\'s byte for byte', function () use ($ctx, $base, $tree) {
        $bad = []; $n = 0;
        foreach (R108_HELD as $h) {
            $rels = substr($h, -1) === '/'
                // a held directory holds every file under it that 5.18.108 does not declare
                ? array_values(array_unique(array_filter(array_merge(array_keys($base), array_keys($tree)), function ($r) use ($h) { return strpos($r, $h) === 0 && r108_declared_entry($r) === null; })))
                : [$h];
            foreach ($rels as $r) {
                $n++;
                if (!isset($base[$r], $tree[$r]) || hash_file('sha256', $base[$r]) !== hash_file('sha256', $tree[$r])) $bad[] = $r;
            }
        }
        $ctx->eq($bad, [], 'YB03 every held file is ' . R108_BASE . '\'s');
        $ctx->t($n > 50, 'YB03 control: ' . $n . ' files compared (the migrations among them)');
    });

    $ctx->run('YB04 the layer takes exactly 5.18.108 out: r108_less() of this tree is ' . R108_BASE . '\'s, file for file, no unmarked hunk left', function () use ($ctx, $base, $T) {
        try { [$L, $left] = r108_less_build($ctx->root, $ctx->dir('r108')); } catch (\RuntimeException $e) { $ctx->t(false, 'YB04 the layer was built', $e->getMessage()); return; }
        $lw = r108_walk($L);
        $diff = [];
        foreach ($base as $r => $p) if (!isset($lw[$r]) || hash_file('sha256', $lw[$r]) !== hash_file('sha256', $p)) $diff[] = $r;
        foreach ($lw as $r => $p) if (!isset($base[$r])) $diff[] = $r . ' (not in ' . R108_BASE . ')';
        $ctx->eq([$diff, $left], [[], 0], 'YB04 the judged tree with 5.18.108 taken out is ' . R108_BASE . '\'s, and no unmarked 5.18.108 hunk was left');
        $ctx->t(count($lw) === count($base) && hash_file('sha256', $T . '/workers/AiReplyWorker.php') !== hash_file('sha256', $L . '/workers/AiReplyWorker.php'),
                'YB04 control: the layer changed something (the worker differs from the judged tree\'s) and kept every file (' . count($lw) . ')');
    });

    $ctx->run('YB05 5.18.108\'s added runtime lines: php -l, the PHP 7.4 rules (QFU_I_RULES), and no setting 771a3c1 does not already read beyond R108_SETTINGS', function () use ($ctx, $B, $changed, $added, $base, $T) {
        require_once dirname(__DIR__) . '/quote_from_ucrm/I_boundary.php';   // QFU_I_RULES
        $keyRe = '/\$(?:config|cfg|fc|lc|qc|fresh|this->config|this->cfgForContacts)\[\s*\'([a-z0-9_]+)\'\s*\]/';
        $runtime = array_values(array_filter(array_merge($changed, $added), function ($r) { return substr($r, -4) === '.php' && strpos($r, 'tests/') !== 0; }));
        $lint = []; $bad = []; $lines = 0; $keys = [];
        foreach ($runtime as $rel) {
            $lo = []; exec(escapeshellarg(PHP_BINARY) . ' -l ' . escapeshellarg($T . '/' . $rel) . ' 2>&1', $lo, $lrc);
            if ($lrc !== 0) $lint[] = $rel;
            $cb = $ctx->tmp . '/yb05_base.php'; $cn = $ctx->tmp . '/yb05_new.php';
            file_put_contents($cb, isset($base[$rel]) ? qf_n_code((string)file_get_contents($B . '/' . $rel)) : '');
            file_put_contents($cn, qf_n_code((string)file_get_contents($T . '/' . $rel)));
            $d = []; exec('diff ' . escapeshellarg($cb) . ' ' . escapeshellarg($cn), $d);
            foreach ($d as $l) {
                if (strpos($l, '> ') !== 0) continue;
                $l = substr($l, 2); $lines++;
                foreach (QFU_I_RULES as $what => $re) {
                    if (preg_match($re, $l) && !($what === 'a named argument' && preg_match('/\?\s*[^:]*:/', $l))) { $bad[] = "{$rel}: {$what}: " . mb_substr(trim($l), 0, 120); break; }
                }
            }
            $rb = $ctx->tmp . '/yb05_rbase.php';
            file_put_contents($rb, isset($base[$rel]) ? (string)file_get_contents($B . '/' . $rel) : '');
            $rd = []; exec('diff ' . escapeshellarg($rb) . ' ' . escapeshellarg($T . '/' . $rel), $rd);
            foreach ($rd as $l) if (strpos($l, '> ') === 0 && preg_match_all($keyRe, $l, $km)) foreach ($km[1] as $k) $keys[$k] = $rel;
        }
        $known = [];
        foreach (r108_walk($B) as $rel => $abs) {
            if (substr($rel, -4) !== '.php' || strpos($rel, 'tests/') === 0) continue;
            if (preg_match_all($keyRe, (string)file_get_contents($abs), $km)) foreach ($km[1] as $k) $known[$k] = true;
        }
        $newKeys = array_values(array_filter(array_keys($keys), function ($k) use ($known) { return !isset($known[$k]) && !in_array($k, R108_SETTINGS, true); }));
        $ctx->eq([$lint, $bad, $newKeys], [[], [], []], 'YB05 php -l on the ' . count($runtime) . ' runtime files; no added code line breaks a PHP 7.4 rule; every setting an added line reads, 771a3c1 already reads or R108_SETTINGS declares (' . implode(', ', array_keys($keys)) . ')');
        $ctx->t(count($runtime) >= 5 && $lines >= 40 && isset($known['followup_max_age_hours'], $known['followup_enabled']),
                'YB05 control: the ' . count($runtime) . ' runtime files and their added code lines were read (' . $lines . '), and 771a3c1\'s reads were found');
        $raw = "<?php\n\$a = str_contains(\$b, 'x'); \$c = \$config['followup_brand_new_key'];\n";
        $probe = qf_n_code($raw);
        $hit = array_keys(array_filter(QFU_I_RULES, function ($re) use ($probe) { return preg_match($re, $probe) === 1; }));
        $ctx->eq([$hit, preg_match_all($keyRe, $raw, $pm) ? $pm[1] : [], isset($known['followup_brand_new_key'])], [['str_contains('], ['followup_brand_new_key'], false],
                 'YB05 control on the control: a planted str_contains( and a new key are found, and the new key is not among 771a3c1\'s');
    });
}];
