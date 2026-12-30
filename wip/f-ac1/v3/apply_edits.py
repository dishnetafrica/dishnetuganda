#!/usr/bin/env python3
"""Parse an edits file in the wip/f-ac1 format, apply it to a base tree copy, fill or verify BASE/RESULT.

usage: apply_edits.py EDITS BASEROOT OUTROOT [--fill OUTEDITS]
BASEROOT/OUTROOT are repository-root-like directories (paths in the file start with dishnet-hybrid-sudan/).
OUTROOT must already be a full copy of BASEROOT; changed files are rewritten there.
Exits non-zero on any anchor miss, count mismatch or hash mismatch.
"""
import hashlib, sys, os

def parse(text):
    lines = text.split('\n')
    header, files = [], []
    cur = None
    part = None
    buf = []
    def flush():
        nonlocal buf, part
        if part is not None:
            kind, n = part
            cur['edits'].setdefault(n, {})[kind] = '\n'.join(buf)
        buf = []
        part = None
    started = False
    for ln in lines:
        if ln.startswith('##### '):
            started = True
            flush()
            tag = ln[6:]
            if tag.startswith('FILE '):
                cur = {'file': tag[5:], 'base': None, 'result': None, 'edits': {}, 'order': []}
                files.append(cur)
            elif tag.startswith('BASE '):
                cur['base'] = tag[5:]
            elif tag.startswith('RESULT '):
                cur['result'] = tag[7:]
            elif tag.startswith('OLD ') or tag.startswith('NEW '):
                kind, n = tag.split(' ', 1)
                n = int(n)
                if kind == 'OLD':
                    cur['order'].append(n)
                part = (kind, n)
            elif tag == 'END':
                cur = None
            else:
                raise SystemExit('unknown part: ' + ln)
        else:
            if not started:
                header.append(ln)
            elif part is not None:
                buf.append(ln)
            elif ln.strip() != '':
                raise SystemExit('stray text outside a part: ' + repr(ln))
    flush()
    return header, files

def main():
    edits_path, base_root, out_root = sys.argv[1:4]
    fill = None
    if '--fill' in sys.argv:
        fill = sys.argv[sys.argv.index('--fill') + 1]
    text = open(edits_path, encoding='utf-8').read()
    header, files = parse(text)
    bad = []
    filled = text
    for f in files:
        p = os.path.join(base_root, f['file'])
        raw = open(p, 'rb').read()
        h = hashlib.sha256(raw).hexdigest()
        if f['base'] == 'TBD':
            filled = filled.replace('##### FILE ' + f['file'] + '\n##### BASE TBD', '##### FILE ' + f['file'] + '\n##### BASE ' + h, 1)
        elif f['base'] != h:
            bad.append(f"{f['file']}: BASE {f['base']} but the file is {h}")
            continue
        s = raw.decode('utf-8')
        for n in f['order']:
            e = f['edits'][n]
            old, new = e['OLD'], e['NEW']
            c = s.count(old)
            if c != 1:
                bad.append(f"{f['file']}: OLD {n} found {c} times")
                break
            s = s.replace(old, new, 1)
        out = s.encode('utf-8')
        rh = hashlib.sha256(out).hexdigest()
        if f['result'] == 'TBD':
            filled = filled.replace('##### FILE ' + f['file'] + '\n', '##### FILE ' + f['file'] + '\n', 1)
            # replace this file's RESULT TBD (the first TBD RESULT after its FILE line)
            i = filled.index('##### FILE ' + f['file'] + '\n')
            j = filled.index('##### RESULT ', i)
            k = filled.index('\n', j)
            filled = filled[:j] + '##### RESULT ' + rh + filled[k:]
        elif f['result'] != rh:
            bad.append(f"{f['file']}: RESULT {f['result']} but the edits give {rh}")
        with open(os.path.join(out_root, f['file']), 'wb') as fh:
            fh.write(out)
        print(f"{f['file']}: {len(f['order'])} edit(s), base {h[:12]}, result {rh}")
    if bad:
        print('FAILED:\n  ' + '\n  '.join(bad))
        sys.exit(1)
    if fill:
        open(fill, 'w', encoding='utf-8').write(filled)
        print('filled ->', fill)

main()
