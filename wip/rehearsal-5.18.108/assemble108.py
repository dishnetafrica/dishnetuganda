#!/usr/bin/env python3
# Assemble 5.18.108's rehearsal from its parts (wip/rehearsal-5.18.108/parts/) into scripts/harness/deploy-5.18.108/:
# rehearse.sh (the parts in their order, each whole, each once, with every part's qt108 lines inserted between part 1's two
# registry marker lines — design §B.9) and its two helpers beside it (rh108q.py, rh108-seed.php), byte for byte.
# Asserted: every named part present and ending in a newline; the first part begins with the shebang and no other carries
# one; the two marker lines once each, in part 1 only, adjacent; every texts line a well-formed qt108 line (KEY plain,
# the text one single-quoted bash word, COUNT a number); a key registered twice only with the identical line (then once),
# never with another text or count; no qt108 line anywhere in a part's code; each part's first line once in the result;
# the result's length the parts' sum plus the registry's; each helper's bytes the part's. Exits non-zero on any failure,
# writing nothing. Run from the checkout's root:
#   python3 -I wip/rehearsal-5.18.108/assemble108.py [LAST-PART]
# LAST-PART (a development build, never the record) stops the order after that part, e.g. rehearse.part3.sh, and is
# written to the folder DNB_DEV_DST names (required, and never scripts/harness/), so no partial harness sits in the tree.
import hashlib
import os
import re
import shlex
import sys

ROOT = os.getcwd()
SRC = os.path.join(ROOT, 'wip', 'rehearsal-5.18.108', 'parts')
DST = os.path.join(ROOT, 'scripts', 'harness', 'deploy-5.18.108')
ORDER = ['rehearse.part1.sh', 'rehearse.part2.sh', 'rehearse.part3.sh', 'rehearse.part4.sh', 'rehearse.part5.sh',
         'rehearse.part6.sh', 'rehearse.part7.sh', 'rehearse.part8.sh']
HELPERS = ['rh108q.py', 'rh108-seed.php']
M1 = '# ┄┄ 108-0q the registry: every part\'s qt108 lines, and nothing else, from this line to the line "the registry ends" ┄┄\n'
M2 = '# ┄┄ 108-0q the registry ends ┄┄\n'


def texts_of(name):
    f = os.path.join(SRC, name.replace('rehearse.', '').replace('.sh', '.texts'))
    if not os.path.exists(f):
        return []
    out = []
    for n, line in enumerate(open(f, encoding='utf-8').read().split('\n'), 1):
        if not line.strip():
            continue
        words = shlex.split(line, posix=True)
        assert len(words) == 4 and words[0] == 'qt108' and re.fullmatch(r'[A-Za-z0-9_.-]+', words[1]) \
            and words[2] and not words[2].endswith('\n') and re.fullmatch(r'[0-9]+', words[3]), ('texts line', f, n, line[:80])
        out.append((words[1], words[2], words[3], line))
    return out


def main():
    global DST
    order = ORDER
    if len(sys.argv) > 1:
        assert sys.argv[1] in ORDER, ('last part', sys.argv[1])
        order = ORDER[:ORDER.index(sys.argv[1]) + 1]
        dev = os.environ.get('DNB_DEV_DST', '')
        assert dev and os.path.isabs(dev) and os.path.isdir(dev) and '/scripts/harness' not in os.path.realpath(dev), \
            ('a development build needs DNB_DEV_DST, an existing folder outside scripts/harness/', dev)
        DST = os.path.join(dev, 'scripts', 'harness', 'deploy-5.18.108')
    parts = []
    for i, name in enumerate(order):
        b = open(os.path.join(SRC, name), encoding='utf-8').read()
        assert b.endswith('\n') and b.strip(), name
        assert b.startswith('#!/usr/bin/env bash\n') == (i == 0), ('shebang', name)
        assert not re.search(r'(?m)^\s*qt108 ', b), ('a qt108 line in the code of', name)
        assert (b.count(M1), b.count(M2)) == ((1, 1) if i == 0 else (0, 0)), ('markers', name)
        parts.append(b)
    reg = {}
    lines = []
    for name in order:
        for key, text, count, line in texts_of(name):
            if key in reg:
                assert reg[key] == (text, count), ('a key registered twice, differently', key, name)
                continue
            reg[key] = (text, count)
            lines.append(line + '\n')
    assert lines, 'no registered text'
    p1 = parts[0]
    at = p1.index(M1) + len(M1)
    assert p1[at:at + len(M2)] == M2, 'the markers are not adjacent in part 1'
    registry = ''.join(lines)
    parts[0] = p1[:at] + registry + p1[at:]
    out = ''.join(parts)
    assert len(out) == sum(len(p) for p in parts) and len(out) == sum(len(open(os.path.join(SRC, n), encoding='utf-8').read()) for n in order) + len(registry)
    for name, p in zip(order, parts):
        first = p.split('\n', 1)[0]
        if first.strip() and not first.startswith('# \u2550'):   # the section rules repeat by design
            assert out.count(first + '\n') == 1, ('first line', name, out.count(first + '\n'))
    assert out.count(M1) == 1 and out.count(M2) == 1 and out.index(M1) < out.index(M2)
    os.makedirs(DST, exist_ok=True)
    tmp = os.path.join(DST, '.rehearse.sh.tmp')
    open(tmp, 'w', encoding='utf-8').write(out)
    os.chmod(tmp, 0o755)
    os.replace(tmp, os.path.join(DST, 'rehearse.sh'))
    for h in HELPERS:
        b = open(os.path.join(SRC, h), 'rb').read()
        open(os.path.join(DST, h), 'wb').write(b)
        assert open(os.path.join(DST, h), 'rb').read() == b, h
    ob = out.encode('utf-8')
    assert open(os.path.join(DST, 'rehearse.sh'), 'rb').read() == ob
    print('assembled rehearse.sh %d lines sha256 %s from %d parts, %d registered texts; helpers %s%s' % (
        ob.count(b'\n'), hashlib.sha256(ob).hexdigest()[:16], len(order), len(lines),
        ' '.join('%s:%s' % (h, hashlib.sha256(open(os.path.join(DST, h), 'rb').read()).hexdigest()[:16]) for h in HELPERS),
        '' if order == ORDER else ' — DEVELOPMENT BUILD, parts up to %s only' % order[-1]))
    return 0


if __name__ == '__main__':
    try:
        sys.exit(main())
    except (AssertionError, ValueError, FileNotFoundError) as e:
        print('assemble108: refused: %r' % (e.args,), file=sys.stderr)
        sys.exit(1)
