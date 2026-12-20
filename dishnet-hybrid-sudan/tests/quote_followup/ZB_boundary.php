<?php
declare(strict_types=1);
/*
 * Section ZB — 5.18.109's own boundary, against 3767406 from Git (root docs/81 §R): tests/fixtures/r109_revert.php's
 * R109_DECLARED, R109_HELD and R109_SETTINGS judged as section YB judges R108's, with two additions: a 5.18.109 hunk may
 * not carry 5.18.108's or 5.18.107's marker in its added lines (a line moved or rewritten under 5.18.109 drops or rewords
 * an older marker), and the layer's own check, r109_planted_outside(), is shown to refuse a copy planted inside a 5.18.109
 * marker's window (ZB06). The controls scale with what is declared, so the layer passes before any part is built. TEST ONLY.
 */
$QF_SECTIONS['ZB'] = ['title' => 'The 5.18.109 boundary, against 3767406 from Git (root docs/81 §R)', 'run' => function (QfCtx $ctx) {
    require_once dirname(__DIR__) . '/fixtures/r106_revert.php';   // the chain of layers, r109 at its head
    [$B, $why] = r109_base($ctx->dir('r109-base'));
    $ctx->t($B !== null, 'ZB00 control: Git supplies ' . R109_BASE . ' (5.18.108) — without it nothing below is measured: a failure, never a skip', (string)$why);
    if ($B === null) return;
    $base = r109_walk($B);
    $T = $ctx->root;
    $tree = r109_walk($T);
    $ctx->t(count($base) > 1000 && isset($tree['cron/followup_send.php'], $base['cron/followup_send.php'], $base['webhook.php'], $base['tests/fixtures/r108_revert.php']),
            'ZB00 control: both walks see the plugin (' . count($base) . ' and ' . count($tree) . ' files), and ' . R109_BASE . ' is the release that has the 5.18.108 layer');
    $changed = []; $added = []; $removed = [];
    foreach ($tree as $rel => $p) {
        if (!isset($base[$rel])) { $added[] = $rel; continue; }
        if (hash_file('sha256', $p) !== hash_file('sha256', $base[$rel])) $changed[] = $rel;
    }
    foreach ($base as $rel => $p) if (!isset($tree[$rel])) $removed[] = $rel;

    $ctx->run('ZB01 exactly the declared files change or are added, none is removed; each new one is new, each changed one existed and changed', function () use ($ctx, $changed, $added, $removed, $base) {
        $moved = array_merge($changed, $added);
        $undeclared = array_values(array_filter($moved, function ($r) { return r109_declared_entry($r) === null; }));
        $kind = [];
        foreach ($moved as $r) {
            $e = r109_declared_entry($r);
            if ($e === null) continue;
            if (R109_DECLARED[$e][0] === 'new' && isset($base[$r])) $kind[] = $r . ' (declared new, but ' . R109_BASE . ' has it)';
            if (R109_DECLARED[$e][0] === 'changed' && !isset($base[$r])) $kind[] = $r . ' (declared changed, but ' . R109_BASE . ' has none)';
        }
        $still = [];
        foreach (R109_DECLARED as $p => $row) {
            if (!in_array($row[0], ['new', 'changed'], true) || trim((string)($row[1] ?? '')) === '') $kind[] = $p . ' (no kind or no reason)';
            if (substr($p, -1) !== '/' && !in_array($p, $moved, true)) $still[] = $p;
        }
        $ctx->eq([$undeclared, $removed, $kind, $still], [[], [], [], []],
                 'ZB01 against ' . R109_BASE . ' the tree changes or adds exactly the ' . count(R109_DECLARED) . ' declared entries (undeclared, removed, wrong kind, declared but unchanged)');
        $ctx->t(count($moved) >= 1 && isset(R109_DECLARED['tests/fixtures/r109_revert.php']), 'ZB01 control: the tree differs from ' . R109_BASE . ' (' . count($moved) . ' files), the layer itself among them');
        // root docs/81 §R.4 R1-15: ZBM4 plants an undeclared change in lib/JobWindow.php; a milestone that declares or holds
        // that file fails here, at this control, rather than at a weakened copy that is no longer caught
        $ctx->t(r109_declared_entry('lib/JobWindow.php') === null && !in_array('lib/JobWindow.php', R109_HELD, true) && isset($base['lib/JobWindow.php']),
                'ZB01 control: lib/JobWindow.php, where ZBM4 plants, exists and is neither declared nor held');
    });

    $ctx->run('ZB02 every hunk of every declared changed file carries the 5.18.109 marker, none 5.18.108\'s or 5.18.107\'s in its added lines; manifest.json, when declared, changes its version line only', function () use ($ctx, $B, $changed, $T) {
        $bad = []; $old = []; $n = 0; $files = 0;
        foreach ($changed as $rel) {
            $e = r109_declared_entry($rel);
            if ($rel === 'manifest.json' || $e === null || R109_DECLARED[$e][0] !== 'changed') continue;
            $files++;
            foreach (r109_hunks($B . '/' . $rel, $T . '/' . $rel) as [$os, $ol, $ns, $nl, $plus, , $marked]) {
                $n++;
                if (!$marked) $bad[] = $rel . ' +' . $ns . ',' . $nl . ' (no 5.18.109 marker in it or the 30 lines above; a pure deletion carries one where the lines were)';
                if (preg_match(R108_MARK, implode("\n", $plus)) === 1) $old[] = $rel . ' +' . $ns . ',' . $nl . ' (carries 5.18.108\'s marker in its added lines)';
                if (preg_match(R107_MARK, implode("\n", $plus)) === 1) $old[] = $rel . ' +' . $ns . ',' . $nl . ' (carries 5.18.107\'s marker in its added lines)';
            }
        }
        $ctx->eq($bad, [], 'ZB02 every hunk is 5.18.109\'s by its marker');
        $ctx->eq($old, [], 'ZB02 no hunk carries 5.18.108\'s or 5.18.107\'s marker in its added lines (a moved or rewritten line drops or rewords it)');
        $ctx->t($files >= 1 && $n >= $files, 'ZB02 control: the hunks of the ' . $files . ' declared changed file(s) were read (' . $n . ')');
        if (isset(R109_DECLARED['manifest.json'])) {
            $mh = array_map(function ($h) { return [$h[4], $h[5]]; }, r109_hunks($B . '/manifest.json', $T . '/manifest.json'));
            $ctx->eq($mh, [[['    "version": "5.18.109",'], ['    "version": "5.18.108",']]], 'ZB02 manifest.json: one hunk, its version line, 5.18.108 → 5.18.109');
        }
        // the control on the control: a pure deletion with no marker, and a hunk marked only with 5.18.108's marker, are both
        // found by the rule above, on files written here
        $o = $ctx->tmp . '/zb02_old.php'; $w = $ctx->tmp . '/zb02_new.php';
        $lines = []; for ($i = 1; $i <= 80; $i++) $lines[] = '$x' . $i . ' = ' . $i . ';';
        file_put_contents($o, implode("\n", $lines) . "\n");
        $del = $lines; array_splice($del, 60, 1);
        file_put_contents($w, implode("\n", $del) . "\n");
        $h1 = r109_hunks($o, $w);
        $mov = $lines; $mov[60] = '$x61 = 61;   // 5.18.108 (root docs/77 §QF.7.1): moved';
        file_put_contents($w, implode("\n", $mov) . "\n");
        $h2 = r109_hunks($o, $w);
        $ok = $lines; array_splice($ok, 60, 1, ['// 5.18.109 (root docs/81 §R): $x61 removed']);
        file_put_contents($w, implode("\n", $ok) . "\n");
        $h3 = r109_hunks($o, $w);
        $ctx->eq([count($h1), $h1[0][6] ?? null, $h1[0][4] ?? null, count($h2), $h2[0][6] ?? null, preg_match(R108_MARK, implode("\n", $h2[0][4] ?? [])), count($h3), $h3[0][6] ?? null],
                 [1, false, [], 1, false, 1, 1, true],
                 'ZB02 control on the control: an unmarked pure deletion and a hunk carrying only 5.18.108\'s marker are each unmarked; a deletion with a 5.18.109 marker comment where the line was is marked');
    });

    $ctx->run('ZB03 what 5.18.109 holds is ' . R109_BASE . '\'s byte for byte', function () use ($ctx, $base, $tree) {
        $bad = []; $n = 0;
        foreach (R109_HELD as $h) {
            $rels = substr($h, -1) === '/'
                // a held directory holds every file under it that 5.18.109 does not declare
                ? array_values(array_unique(array_filter(array_merge(array_keys($base), array_keys($tree)), function ($r) use ($h) { return strpos($r, $h) === 0 && r109_declared_entry($r) === null; })))
                : [$h];
            foreach ($rels as $r) {
                $n++;
                if (!isset($base[$r], $tree[$r]) || hash_file('sha256', $base[$r]) !== hash_file('sha256', $tree[$r])) $bad[] = $r;
            }
        }
        $ctx->eq($bad, [], 'ZB03 every held file is ' . R109_BASE . '\'s');
        $ctx->t($n > 50 && isset($base['migrations/092_wa_no_ai.sql']), 'ZB03 control: ' . $n . ' files compared (the migrations among them, 092 the last of ' . R109_BASE . ')');
    });

    $ctx->run('ZB04 the layer takes exactly 5.18.109 out: r109_less() of this tree is ' . R109_BASE . '\'s, file for file, no unmarked hunk left', function () use ($ctx, $base, $T, $changed, $added) {
        try { [$L, $left] = r109_less_build($ctx->root, $ctx->dir('r109')); } catch (\RuntimeException $e) { $ctx->t(false, 'ZB04 the layer was built', $e->getMessage()); return; }
        $lw = r109_walk($L);
        $diff = [];
        foreach ($base as $r => $p) if (!isset($lw[$r]) || hash_file('sha256', $lw[$r]) !== hash_file('sha256', $p)) $diff[] = $r;
        foreach ($lw as $r => $p) if (!isset($base[$r])) $diff[] = $r . ' (not in ' . R109_BASE . ')';
        $ctx->eq([$diff, $left], [[], 0], 'ZB04 the judged tree with 5.18.109 taken out is ' . R109_BASE . '\'s, and no unmarked 5.18.109 hunk was left');
        $moved = array_merge($changed, $added);
        $differs = array_values(array_filter($moved, function ($r) use ($T, $L) { return !is_file($L . '/' . $r) || hash_file('sha256', $T . '/' . $r) !== hash_file('sha256', $L . '/' . $r); }));
        $ctx->t(count($lw) === count($base) && count($differs) === count($moved) && $moved !== [],
                'ZB04 control: the layer changed or removed every one of the ' . count($moved) . ' files 5.18.109 moves, and kept every file of ' . R109_BASE . ' (' . count($lw) . ')');
    });

    $ctx->run('ZB05 5.18.109\'s added runtime lines: php -l, the PHP 7.4 rules (QFU_I_RULES), and no setting 3767406 does not already read beyond R109_SETTINGS', function () use ($ctx, $B, $changed, $added, $base, $T) {
        require_once dirname(__DIR__) . '/quote_from_ucrm/I_boundary.php';   // QFU_I_RULES
        $keyRe = '/\$(?:config|cfg|fc|lc|qc|fresh|this->config|this->cfgForContacts)\[\s*\'([a-z0-9_]+)\'\s*\]/';
        $runtime = array_values(array_filter(array_merge($changed, $added), function ($r) { return substr($r, -4) === '.php' && strpos($r, 'tests/') !== 0; }));
        $declRuntime = count(array_filter(array_keys(R109_DECLARED), function ($p) { return substr($p, -4) === '.php' && strpos($p, 'tests/') !== 0; }));
        $lint = []; $bad = []; $lines = 0; $keys = [];
        foreach ($runtime as $rel) {
            $lo = []; exec(escapeshellarg(PHP_BINARY) . ' -l ' . escapeshellarg($T . '/' . $rel) . ' 2>&1', $lo, $lrc);
            if ($lrc !== 0) $lint[] = $rel;
            $cb = $ctx->tmp . '/zb05_base.php'; $cn = $ctx->tmp . '/zb05_new.php';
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
            $rb = $ctx->tmp . '/zb05_rbase.php';
            file_put_contents($rb, isset($base[$rel]) ? (string)file_get_contents($B . '/' . $rel) : '');
            $rd = []; exec('diff ' . escapeshellarg($rb) . ' ' . escapeshellarg($T . '/' . $rel), $rd);
            foreach ($rd as $l) if (strpos($l, '> ') === 0 && preg_match_all($keyRe, $l, $km)) foreach ($km[1] as $k) $keys[$k] = $rel;
        }
        $known = [];
        foreach (r109_walk($B) as $rel => $abs) {
            if (substr($rel, -4) !== '.php' || strpos($rel, 'tests/') === 0) continue;
            if (preg_match_all($keyRe, (string)file_get_contents($abs), $km)) foreach ($km[1] as $k) $known[$k] = true;
        }
        $newKeys = array_values(array_filter(array_keys($keys), function ($k) use ($known) { return !isset($known[$k]) && !in_array($k, R109_SETTINGS, true); }));
        $ctx->eq($lint, [], 'ZB05 php -l on the ' . count($runtime) . ' runtime file(s)');
        $ctx->eq($bad, [], 'ZB05 no added code line breaks a PHP 7.4 rule (QFU_I_RULES)');
        $ctx->eq($newKeys, [], 'ZB05 every setting an added line reads, 3767406 already reads or R109_SETTINGS declares (' . implode(', ', array_keys($keys)) . ')');
        $ctx->t(count($runtime) === $declRuntime && ($runtime === [] || $lines >= 1) && isset($known['followup_max_age_hours'], $known['followup_enabled'], $known['quote_fees_enabled']),
                'ZB05 control: the ' . count($runtime) . ' declared runtime file(s) were read (' . $lines . ' added code lines), and 3767406\'s reads were found');
        $raw = "<?php\n\$a = str_contains(\$b, 'x'); \$c = \$config['followup_brand_new_key'];\n";
        $probe = qf_n_code($raw);
        $hit = array_keys(array_filter(QFU_I_RULES, function ($re) use ($probe) { return preg_match($re, $probe) === 1; }));
        $ctx->eq([$hit, preg_match_all($keyRe, $raw, $pm) ? $pm[1] : [], isset($known['followup_brand_new_key'])], [['str_contains('], ['followup_brand_new_key'], false],
                 'ZB05 control on the control: a planted str_contains( and a new key are found, and the new key is not among 3767406\'s');
    });

    $ctx->run('ZB06 the layer\'s own check: r109_planted_outside() refuses a copy planted inside a 5.18.109 marker\'s window and accepts one 31 lines or more below it', function () use ($ctx, $T) {
        // a copy of tests/fixtures/r108_revert.php, which 5.18.109 marks near its top (the require) and in r108_less_build()
        $rel = 'tests/fixtures/r108_revert.php';
        $src = explode("\n", (string)file_get_contents($T . '/' . $rel));
        $marks = [];
        foreach ($src as $i => $l) if (preg_match(R109_MARK, $l) === 1) $marks[] = $i + 1;
        $ctx->t(count($marks) >= 2, 'ZB06 control: the judged file carries 5.18.109 markers (' . implode(', ', $marks) . ')');
        if ($marks === []) return;
        $plant = function (int $line) use ($ctx, $src, $rel): string {
            $copy = $ctx->dir('zb06-' . $line);
            @mkdir(dirname($copy . '/' . $rel), 0700, true);
            $s = $src;
            array_splice($s, $line - 1, 0, ['$zb06Planted = ' . $line . ';']);
            file_put_contents($copy . '/' . $rel, implode("\n", $s));
            return r109_planted_outside($copy, $rel);
        };
        $m = $marks[count($marks) - 1];
        $inside = $plant($m + 5);
        $far = 0;
        foreach (range($m + 40, count($src) - 5) as $cand) {   // the first line 31+ below every marker above it and not next to one below
            $near = array_filter($marks, function ($k) use ($cand) { return abs($k - $cand) < 35; });
            if ($near === []) { $far = $cand; break; }
        }
        $outside = $far > 0 ? $plant($far) : 'no line far enough from every marker';
        // inside the window the planted hunk is itself marked, so the copy holds no unmarked hunk: the layer would put the
        // planted edit back without a word, and the check says so
        $ctx->eq([$inside !== '' && strpos($inside, 'would put the planted edit back') !== false, $outside], [true, ''],
                 'ZB06 a line planted 5 below the marker at ' . $m . ' is refused (' . $inside . '); one at ' . $far . ' is accepted');
    });

    $ctx->run('ZB07 the chain is load-bearing: the 5.18.108 layer applied to this root itself, without 5.18.109 taken out first, does not reach 771a3c1, and YB judging the root itself would read 5.18.109\'s files as undeclared', function () use ($ctx) {
        [$B8, $why] = r108_base($ctx->dir('r108-base'));
        if ($B8 === null) { $ctx->t(false, 'ZB07 Git supplies ' . R108_BASE, (string)$why); return; }
        $direct = $ctx->dir('zb07-direct');
        r108_revert_tree((string)realpath($ctx->root), $B8, $direct);
        $bw = r108_walk($B8); $dw = r108_walk($direct);
        $diff = [];
        foreach ($bw as $r => $p) if (!isset($dw[$r]) || hash_file('sha256', $dw[$r]) !== hash_file('sha256', $p)) $diff[] = $r;
        foreach ($dw as $r => $p) if (!isset($bw[$r])) $diff[] = $r;
        $undeclared = [];
        foreach (r108_walk($ctx->root) as $r => $p) {
            if (r108_declared_entry($r) !== null) continue;
            if (!isset($bw[$r]) || hash_file('sha256', $p) !== hash_file('sha256', $bw[$r])) $undeclared[] = $r;
        }
        $chained = r108_less_build($ctx->root, $ctx->dir('r108'));
        $cw = r108_walk($chained[0]);
        $cdiff = [];
        foreach ($bw as $r => $p) if (!isset($cw[$r]) || hash_file('sha256', $cw[$r]) !== hash_file('sha256', $p)) $cdiff[] = $r;
        foreach ($cw as $r => $p) if (!isset($bw[$r])) $cdiff[] = $r;
        $ctx->t($diff !== [] && $undeclared !== [] && $cdiff === [] && $chained[1] === 0,
                'ZB07 without the 5.18.109 layer, ' . count($diff) . ' file(s) differ from ' . R108_BASE . ' and ' . count($undeclared)
                . ' are undeclared to R108 (' . implode(', ', array_slice($undeclared, 0, 4)) . '); with it (r108_less_build), none',
                json_encode([array_slice($diff, 0, 6), $cdiff, $chained[1]]));
    });
}];
