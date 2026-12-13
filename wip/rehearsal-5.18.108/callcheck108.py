#!/usr/bin/env python3
# callcheck108.py — static integration check of 5.18.108's rehearsal parts (development aid, read-only).
# Every word a part uses in command position whose name ends in a release suffix (…108, …107, …106, …105, …104, …102,
# …99, …94) or is a known chain helper must be DEFINED — as `name() {` — in some part or in a chain file the rehearsal
# sources (R7 and down to the quarantine's root). Also: every `qtv108 KEY` / `qtr108 KEY`/`echo:KEY` names a registered
# key, and every registered key is used somewhere (an unused one is reported, not refused). Prints one line per finding
# and a summary; exits 1 when a call names no definition or a text key is not registered.
#   python3 -I wip/rehearsal-5.18.108/callcheck108.py
import os
import re
import sys

ROOT = os.getcwd()
PARTS = os.path.join(ROOT, 'wip', 'rehearsal-5.18.108', 'parts')
CHAIN = [os.path.join(ROOT, 'scripts', 'harness', d, 'rehearse.sh') for d in (
    'deploy-5.18.107', 'deploy-5.18.106', 'deploy-5.18.105', 'deploy-5.18.104', 'deploy-5.18.103', 'deploy-5.18.102',
    'deploy-5.18.101', 'deploy-5.18.100', 'deploy-5.18.99', 'deploy-5.18.98', 'deploy-5.18.97', 'deploy-5.18.96',
    'deploy-5.18.95', 'deploy-5.18.94', 'deploy-5.18.93', 'quarantine-stray-store')]
SUFFIX = re.compile(r'^[a-z][A-Za-z0-9_]*?(?:108|107|106|105|104|103|102|101|100|99|98|97|96|95|94|93)[a-z_]*$')
DEF = re.compile(r'(?m)^\s*(?:function\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*\(\)\s*\{')
CMDPOS = re.compile(r'(?:^|[;&|({`]|\$\(|\bthen\b|\bdo\b|\belse\b|&&|\|\|)\s*([a-z][A-Za-z0-9_]*)(?![A-Za-z0-9_./=\[+-])')
QTUSE = re.compile(r'\bqt[vr]108\s+(?:echo:)?([A-Za-z0-9_.-]+)')


def strip_heredocs(t):
    out, skip = [], None
    for l in t.split('\n'):
        if skip is not None:
            if l.strip() == skip:
                skip = None
            out.append('')
            continue
        m = re.search(r"<<-?\s*'?\"?([A-Za-z_][A-Za-z0-9_]*)'?\"?", l)
        if m and not l.lstrip().startswith('#'):
            skip = m.group(1)
        out.append(l)
    return '\n'.join(out)


def blank_strings(l):
    # single-quoted text is data; double-quoted text is data too, except the $( … ) inside it, kept with its nesting
    out, i, n, st = [], 0, len(l), []
    while i < n:
        c = l[i]
        top = st[-1] if st else ''
        if top == "'":
            out.append(' ' if c != "'" else c)
            if c == "'":
                st.pop()
            i += 1
            continue
        if c == '\\' and i + 1 < n:
            out.append('  ' if top == '"' else l[i:i + 2]); i += 2; continue
        if c == '$' and l[i + 1:i + 2] == '(':
            st.append('('); out.append('$('); i += 2; continue
        if top == '"':
            if c == '"':
                st.pop(); out.append(c)
            else:
                out.append(' ')
            i += 1
            continue
        if c == "'":
            st.append("'"); out.append(c)
        elif c == '"':
            st.append('"'); out.append(c)
        elif c == '(' and top == '(':
            st.append('(('); out.append(c)
        elif c == ')' and top in ('(', '(('):
            st.pop(); out.append(c)
        elif c == '#' and (i == 0 or l[i - 1] in ' \t;') and top in ('', '(', '(('):
            break
        else:
            out.append(c)
        i += 1
    return ''.join(out)


def code_only(t):
    lines = []
    for l in strip_heredocs(t).split('\n'):
        s = l.lstrip()
        if s.startswith('#'):
            lines.append('')
            continue
        lines.append(blank_strings(l))
    return '\n'.join(lines)


def main():
    parts = sorted(f for f in os.listdir(PARTS) if f.startswith('rehearse.part') and f.endswith('.sh'))
    texts = sorted(f for f in os.listdir(PARTS) if f.endswith('.texts'))
    defined, where = set(), {}
    for f in CHAIN:
        if os.path.exists(f):
            for n in DEF.findall(open(f, encoding='utf-8', errors='replace').read()):
                defined.add(n); where.setdefault(n, os.path.basename(os.path.dirname(f)))
    for f in parts:
        for n in DEF.findall(open(os.path.join(PARTS, f), encoding='utf-8').read()):
            defined.add(n); where.setdefault(n, f)
    keys = set()
    for f in texts:
        for l in open(os.path.join(PARTS, f), encoding='utf-8'):
            m = re.match(r'^qt108 ([A-Za-z0-9_.-]+) ', l)
            if m:
                keys.add(m.group(1))
    bad, used_keys = 0, set()
    for f in parts:
        t = open(os.path.join(PARTS, f), encoding='utf-8').read()
        c = code_only(t)
        for n, line in ((m.group(1), c[:m.start()].count('\n') + 1) for m in CMDPOS.finditer(c)):
            if SUFFIX.match(n) and n not in defined:
                print('UNDEFINED %s:%d %s' % (f, line, n)); bad += 1
        tq = c   # the code alone: a usage note in a comment, whole-line or trailing, is not a use
        for m in QTUSE.finditer(tq):
            if m.group(1) in ('qtv108', 'qtr108'):   # a list of function names (declare -F), not a use
                continue
            used_keys.add(m.group(1))
            if m.group(1) not in keys:
                print('UNREGISTERED %s:%d %s' % (f, tq[:m.start()].count('\n') + 1, m.group(1))); bad += 1
    for k in sorted(keys - used_keys):
        print('unused-key %s' % k)
    print('callcheck108: %d part(s), %d definitions known, %d registered keys, %d finding(s) that refuse' % (
        len(parts), len(defined), len(keys), bad))
    return 1 if bad else 0


if __name__ == '__main__':
    sys.exit(main())
