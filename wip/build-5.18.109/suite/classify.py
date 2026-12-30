import re, sys
def parse(logf, donef):
    last = {}
    for l in open(donef):
        p = l.split()
        if len(p) >= 2: last[p[0]] = p[1]
    secs = {}; cur = None
    for l in open(logf, errors='replace'):
        m = re.match(r'^=== (test_\S+\.php) ===$', l.rstrip('\n'))
        if m:
            cur = m.group(1); secs[cur] = []; continue
        if cur: secs[cur].append(l.rstrip('\n'))
    return last, secs
for name in sys.argv[1:]:
    last, secs = parse(f'release_{name}.log', f'release_{name}.done')
    ok = fail = 0; fl = []
    for f, rc in last.items():
        s = secs.get(f, [])
        o = sum(1 for l in s if re.match(r'^\s*(ok|PASS)\b', l))
        fa = [l for l in s if re.match(r'^\s*FAIL\b', l)]
        ok += o; fail += len(fa)
        if rc != '0' or fa: fl.append((f, rc, o, fa))
    print(f'== {name}: files {len(last)}  ok {ok}  FAIL {fail}')
    for f, rc, o, fa in sorted(fl):
        print(f'  {f} rc={rc} ok={o} FAIL={len(fa)}')
        for l in fa: print('     ', l[:230])
