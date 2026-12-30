#!/usr/bin/env python3
"""Run test_balance_sign.php's probe and cases without running its runner.

The probe is the test's own bs_probe_run(): it runs the test file's own --probe mode (one process, sleep() disabled) and
its --probe-load mode (nine processes, one per reader), so those modes are exercised as the suite would run them. The
cases and each weakened copy's verdict are the test's own bs_cases() and bs_judge(), run in php reading stdin.

usage: drive.py TESTFILE FIXEDTREE BASETREE WORKDIR [--no-mutants] [--only SUBSTRING] [--json OUT]
"""
import json, os, shutil, subprocess, sys, tempfile

test, fixed, base, work = sys.argv[1:5]
with_mutants = '--no-mutants' not in sys.argv
only = sys.argv[sys.argv.index('--only') + 1] if '--only' in sys.argv else None
out_json = sys.argv[sys.argv.index('--json') + 1] if '--json' in sys.argv else None
src = open(test, encoding='utf-8').read()
cut = src.index('// ══ Run ══')
defs = src[:cut]   # starts with <?php


def php(code):
    r = subprocess.run(['php'], input=defs + '\n' + code, capture_output=True, text=True, timeout=600)
    return r.stdout, r.stderr, r.returncode


def jdump(p):
    fd, path = tempfile.mkstemp(dir=work, suffix='.json')
    with os.fdopen(fd, 'w') as fh:
        json.dump(p, fh)
    return path


def probe(tree):
    out, err, rc = php('echo json_encode(bs_probe_run(%s, %s), JSON_UNESCAPED_SLASHES|JSON_UNESCAPED_UNICODE|'
                       'JSON_PRESERVE_ZERO_FRACTION|JSON_INVALID_UTF8_SUBSTITUTE);' % (json.dumps(tree), json.dumps(test)))
    try:
        return json.loads(out)
    except Exception:
        raise SystemExit('probe failed: ' + out[:1500] + err[:1500])


def cases(p, tree, mutant=None):
    path = jdump(p)
    code = ("$p = json_decode(file_get_contents(%s), true);\n"
            "$s = bs_cases($p, %s);\n"
            "$r = [];\n"
            "foreach ($s as $t => $tr) foreach ($tr as $x) $r[] = [$t, $x[0], $x[1], $x[2]];\n"
            "$j = null;\n") % (json.dumps(path), json.dumps(tree))
    if mutant is not None:
        code += ("$m = bs_mutants()[%s];\n"
                 "$j = bs_judge($s, $m[1], (bool)($m[2] ?? false));\n") % json.dumps(mutant)
    code += "echo json_encode(['rows' => $r, 'judge' => $j], JSON_UNESCAPED_UNICODE|JSON_INVALID_UTF8_SUBSTITUTE);"
    out, err, rc = php(code)
    os.unlink(path)
    try:
        return json.loads(out)
    except Exception:
        raise SystemExit('cases failed: ' + out[:1500] + err[:1500])


def subset(root):
    t = tempfile.mkdtemp(prefix='bs-tree-', dir=work)
    for d in ['lib', 'profiles']:
        if os.path.isdir(os.path.join(root, d)):
            shutil.copytree(os.path.join(root, d), os.path.join(t, d))
    for rel in ['includes/api/api_whatsapp.php', 'includes/api/api_crm_sync.php', 'tabs/engage/wa_inbox.php',
                'tabs/sales/collect_payment.php', 'pwa/support.html']:
        os.makedirs(os.path.dirname(os.path.join(t, rel)), exist_ok=True)
        shutil.copy(os.path.join(root, rel), os.path.join(t, rel))
    return t


def report(name, rows, show_fail=True):
    fails = [r for r in rows if not r[1]]
    print(f'{name}: {len(rows) - len(fails)} of {len(rows)} pass')
    if show_fail:
        for r in fails:
            print('   FAIL', r[2], '|', (r[3] or '')[:600])
    return fails


result = {}
p = probe(fixed)
rows = cases(p, fixed)['rows']
report('fixed tree', rows)
sections = {}
for r in rows:
    sections.setdefault(r[0], 0)
    sections[r[0]] += 1
for k, v in sections.items():
    print('  ', v, k[:110])
result['fixed'] = {'pass': sum(1 for r in rows if r[1]), 'total': len(rows), 'sections': sections}

pb = probe(base)
rows_b = cases(pb, base)['rows']
fb = report('unfixed tree (d8aa5ce readers + lib/BalanceSign.php only)', rows_b, show_fail=False)
by_sec = {}
for r in rows:
    by_sec.setdefault(r[0], [0, 0])
for r in rows_b:
    by_sec.setdefault(r[0], [0, 0])
    by_sec[r[0]][0 if r[1] else 1] += 1
for k, (ok, bad) in by_sec.items():
    print(f'   {k[:60]}: {ok} pass, {bad} fail')
print('   the unfixed tree passes:', [r[2][:90] for r in rows_b if r[1]])
result['unfixed'] = {'pass': sum(1 for r in rows_b if r[1]), 'total': len(rows_b),
                     'passing': [r[2] for r in rows_b if r[1]], 'by_section': by_sec}

out, err, rc = php("echo json_encode(bs_judge_self(), JSON_UNESCAPED_UNICODE);")
js = json.loads(out)
print('the judge\'s own cases:', sum(1 for x in js if x[0]), 'of', len(js), 'pass')
for x in js:
    if not x[0]:
        print('   FAIL', x[1], '|', x[2][:300])
result['judge_self'] = {'pass': sum(1 for x in js if x[0]), 'total': len(js)}

if with_mutants:
    t = subset(fixed)
    ctl = [r for r in cases(probe(t), t)['rows'] if not r[1]]
    print('control copy:', 'passes every case' if not ctl else 'FAILS ' + str([r[2] for r in ctl][:5]))
    result['control'] = not ctl
    shutil.rmtree(t)
    out, err, rc = php("echo json_encode(bs_mutants(), JSON_UNESCAPED_UNICODE);")
    muts = json.loads(out)
    caught = 0
    result['mutants'] = {}
    for name, spec in muts.items():
        if only and only not in name:
            continue
        edits, wheres = spec[0], spec[1]
        t = subset(fixed)
        bad = ''
        for i, (rel, old, new) in enumerate(edits):
            path = os.path.join(t, rel)
            s = open(path, encoding='utf-8').read()
            n = s.count(old)
            if n != 1:
                bad = f'edit {i+1} found {n} times in {rel}'
                break
            open(path, 'w', encoding='utf-8').write(s.replace(old, new))
            if new and new not in open(path, encoding='utf-8').read():
                bad = f'edit {i+1}: the replacement is not in {rel}'
                break
        if not bad:
            for rel in sorted(set(e[0] for e in edits)):
                if rel.endswith('.php'):
                    r = subprocess.run(['php', '-l', os.path.join(t, rel)], capture_output=True, text=True)
                    if r.returncode != 0:
                        bad = f"the copy's {rel} does not lint: " + r.stdout[:200]
                        break
        if bad:
            print(f'  NOT MADE {name}: {bad}')
            result['mutants'][name] = {'caught': False, 'why': 'not made: ' + bad}
        else:
            res = cases(probe(t), t, name)
            j = res['judge']
            nfail = sum(1 for r in res['rows'] if not r[1])
            crash = any((not r[1]) and r[2] == 'the probe ran every reader to its end' for r in res['rows'])
            if j['caught']:
                caught += 1
                print(f'  caught   {name} ({nfail} cases fail{", the probe crashed as it says" if crash else ""})')
                for b in j['by']:
                    print('            by:', b[:150])
            else:
                print(f'  MISSED   {name}: {j["why"][:400]}')
            result['mutants'][name] = {'caught': j['caught'], 'why': j['why'], 'by': j['by'], 'failing': nfail, 'crashed': crash}
        shutil.rmtree(t)
    print(f'{caught} of {len(result["mutants"])} weakened copies caught')

if out_json:
    json.dump(result, open(out_json, 'w'), indent=1, ensure_ascii=False)
