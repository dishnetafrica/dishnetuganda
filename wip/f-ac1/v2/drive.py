#!/usr/bin/env python3
"""Run test_balance_sign.php's probe and cases in memory (php reading stdin), never the test file itself.

usage: drive.py TESTFILE FIXEDTREE BASETREE WORKDIR [--no-mutants]
"""
import json, os, shutil, subprocess, sys, tempfile

test, fixed, base, work = sys.argv[1:5]
with_mutants = '--no-mutants' not in sys.argv
src = open(test, encoding='utf-8').read()
cut = src.index('// ══ Run ══')
defs = src[:cut]   # starts with <?php

def php(code, cwd=None):
    r = subprocess.run(['php'], input=defs + '\n' + code, capture_output=True, text=True, cwd=cwd, timeout=300)
    return r.stdout, r.stderr, r.returncode

def probe(tree):
    out, err, rc = php("ob_start(); $d = bs_probe_data(%s); ob_end_clean(); echo \"\\n\", json_encode($d, JSON_UNESCAPED_SLASHES|JSON_UNESCAPED_UNICODE|JSON_PRESERVE_ZERO_FRACTION|JSON_INVALID_UTF8_SUBSTITUTE), \"\\n\";" % json.dumps(tree))
    lines = [l for l in out.split('\n') if l.strip()]
    noise = [l for l in lines[:-1]]
    try:
        return json.loads(lines[-1]), noise + ([err] if err.strip() else [])
    except Exception:
        return {'error': 'no JSON: ' + out[:800] + err[:800]}, []

def cases(p, tree):
    code = "$p = json_decode(file_get_contents('php://fd/3'), true);"
    # pass the probe answer through a temp file instead of fd 3
    fd, path = tempfile.mkstemp(dir=work, suffix='.json')
    with os.fdopen(fd, 'w') as fh:
        json.dump(p, fh)
    code = ("$p = json_decode(file_get_contents(%s), true);\n"
            "$r = [];\n"
            "foreach (bs_cases($p, %s) as $t => $tr) foreach ($tr as $x) $r[] = [$t, $x[0], $x[1], $x[2]];\n"
            "echo json_encode($r, JSON_UNESCAPED_UNICODE|JSON_INVALID_UTF8_SUBSTITUTE);") % (json.dumps(path), json.dumps(tree))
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
            print('   FAIL', r[2], '|', (r[3] or '')[:400])
    return fails

p, noise = probe(fixed)
if noise:
    print('PROBE NOISE (fixed):', noise[:5])
rows = cases(p, fixed)
report('fixed tree', rows)
sections = {}
for r in rows:
    sections.setdefault(r[0], 0)
    sections[r[0]] += 1
for k, v in sections.items():
    print('  ', v, k[:90])

pb, noise = probe(base)
rows_b = cases(pb, base)
fb = report('base tree (5.18.109 readers + BalanceSign only)', rows_b, show_fail=False)
print('   first failures on the base:', [r[2][:70] for r in fb[:8]])

if with_mutants:
    t = subset(fixed)
    ctl = [r for r in cases(probe(t)[0], t) if not r[1]]
    print('control copy:', 'passes every case' if not ctl else 'FAILS ' + str([r[2] for r in ctl][:5]))
    shutil.rmtree(t)
    out, err, rc = php("echo json_encode(bs_mutants(), JSON_UNESCAPED_UNICODE);")
    muts = json.loads(out)
    caught = 0
    for name, (edits, wheres) in muts.items():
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
        if not bad:
            for rel in sorted(set(e[0] for e in edits)):
                if rel.endswith('.php'):
                    r = subprocess.run(['php', '-l', os.path.join(t, rel)], capture_output=True, text=True)
                    if r.returncode != 0:
                        bad = f"the copy's {rel} does not lint: " + r.stdout[:200]
                        break
        if bad:
            print(f'  NOT MADE {name}: {bad}')
        else:
            res = cases(probe(t)[0], t)
            failed = [r[2] for r in res if not r[1]]
            missed = [w for w in wheres if not any(f.startswith(w) for f in failed)]
            if missed:
                print(f'  MISSED   {name}: not caught by {missed}; failed: {failed[:6]}')
            else:
                caught += 1
                print(f'  caught   {name} ({len(failed)} cases fail)')
        shutil.rmtree(t)
    print(f'{caught} of {len(muts)} weakened copies caught')
