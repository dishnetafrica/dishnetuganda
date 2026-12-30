import re, sys
def per(logf, donef):
    last = {}
    for l in open(donef):
        p = l.split()
        if len(p) >= 2: last[p[0]] = p[1]
    secs = {}; cur = None
    for l in open(logf, errors='replace'):
        m = re.match(r'^=== (test_\S+\.php) ===$', l.rstrip('\n'))
        if m: cur = m.group(1); secs[cur] = []; continue
        if cur: secs[cur].append(l.rstrip('\n'))
    out = {}
    for f, rc in last.items():
        s = secs.get(f, [])
        out[f] = (rc, sum(1 for l in s if re.match(r'^\s*(ok|PASS)\b', l)), [l.strip() for l in s if re.match(r'^\s*FAIL\b', l)])
    return out
a = per(*sys.argv[1:3]); b = per(*sys.argv[3:5])
for f in sorted(set(a) | set(b)):
    if f not in a: print(f'ONLY-B {f} {b[f][:2]}'); continue
    if f not in b: print(f'ONLY-A {f} {a[f][:2]}'); continue
    if a[f] != b[f]: print(f'DIFF {f} A rc={a[f][0]} ok={a[f][1]} fail={len(a[f][2])} | B rc={b[f][0]} ok={b[f][1]} fail={len(b[f][2])}' + ('' if a[f][2]==b[f][2] else '  FAIL-LINES-DIFFER'))
