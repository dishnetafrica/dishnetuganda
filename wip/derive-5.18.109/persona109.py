#!/usr/bin/env python3
# persona109.py — record the rehearsal's PERSONA measurement in partT (root docs/81 §R.6.3 RD16, RD25; QD23's rule,
# carried from root docs/77 §QF.15.3). Carried from wip/derive-5.18.108/persona108.py, re-pointed: it edits
# wip/derive-5.18.109/partT.py, which starts INTERIM (PERSONA_MEASURED_ON and PERSONA_MEASURED_PHP both "", RD16's
# expected value standing in). It reads the ONE "RH-NOTE PERSONA (for the derivation's record)" line of a measuring
# run's log and writes its four values into partT.py by asserted edits: PERSONA's two signatures, PERSONA_MEASURED_ON
# and PERSONA_MEASURED_PHP. It refuses, writing nothing, unless: the log holds exactly one such line and one line
# beginning "MEASURE ONLY"; each value is present once; both signatures are RD16's expected value (EXPECTED below —
# anything else, a case that differs, a ?repl: answer or another count, is a finding for the design and never a value
# to record: recorded, it would make A10 and R16 pass that prompt); the commit is the one given (the release commit, in
# full); the PHP text has the form partT accepts ("8.1.x", or "8.3.x — <the reason 8.1 could not run>"); partT's
# fields are the interim ones (both empty); and each edit's anchor occurs exactly once. It prints what it wrote, never
# more. Its refusals are raised, not asserted, so python3 -O cannot remove them; its file I/O goes through _read and
# _write alone, so a test can run it in memory.
#   python3 -I wip/derive-5.18.109/persona109.py MEASURE-LOG RELEASE-COMMIT-FULL [--dry-run]
import os
import re
import sys

PART = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'partT.py')
NOTE = re.compile(r'RH-NOTE PERSONA \(for the derivation\'s record\): (.*)$')
SIG = re.compile(r'cases=[0-9]+ same=[0-9]+ differs=[^ ]+ control=same base-ignores=no')
EXPECTED = 'cases=12 same=12 differs=- control=same base-ignores=no'   # RD16's, for A10 and R16 and for RB alike
PHP = re.compile(r'8\.1\.[0-9]+|8\.3\.[0-9]+ — \S.{20,}')


class Refused(Exception):
    pass


def need(ok, *why):
    if not ok:
        raise Refused(*why)


def _read(path):
    with open(path, encoding='utf-8', errors='replace') as f:
        return f.read()


def _write(path, text):
    with open(path, 'w', encoding='utf-8') as f:
        f.write(text)


def main(argv):
    if len(argv) < 3:
        sys.exit('usage: persona109.py MEASURE-LOG RELEASE-COMMIT-FULL [--dry-run]')
    log, commit, dry = argv[1], argv[2], '--dry-run' in argv[3:]
    need(re.fullmatch(r'[0-9a-f]{40}', commit), 'the release commit in full, 40 hex characters')
    lines = _read(log).split('\n')
    notes = [m.group(1) for m in (NOTE.search(l) for l in lines) if m]
    need(len(notes) == 1, 'RH-NOTE PERSONA lines', len(notes))
    need(sum(1 for l in lines if l.startswith('MEASURE ONLY')) == 1, 'the MEASURE ONLY line')
    vals = {}
    for k in ('PERSONA_SIGNATURE', 'PERSONA_RB_SIGNATURE', 'PERSONA_MEASURED_ON', 'PERSONA_MEASURED_PHP'):
        got = re.findall(r'\b%s="([^"]*)"' % k, notes[0])
        need(len(got) == 1, k, len(got))
        vals[k] = got[0]
    for k in ('PERSONA_SIGNATURE', 'PERSONA_RB_SIGNATURE'):
        need(SIG.fullmatch(vals[k]), k, 'not a signature form', vals[k][:80])
        need(vals[k] == EXPECTED, k, "not RD16's expected value: a finding for the design, never recorded", vals[k])
    need(vals['PERSONA_MEASURED_ON'] == commit, 'measured on', vals['PERSONA_MEASURED_ON'][:7], 'not', commit[:7])
    need(PHP.fullmatch(vals['PERSONA_MEASURED_PHP']), 'the PHP text form (8.1.x, or 8.3.x — the reason)')
    s = _read(PART)
    m = re.search(r'PERSONA = \{"PERSONA_SIGNATURE": "([^"]*)",(\n\s+)"PERSONA_RB_SIGNATURE": "([^"]*)"\}', s)
    need(m and s.count(m.group(0)) == 1, "partT's PERSONA dict")
    dict_new = 'PERSONA = {"PERSONA_SIGNATURE": "%s",%s"PERSONA_RB_SIGNATURE": "%s"}' % (
        vals['PERSONA_SIGNATURE'], m.group(2), vals['PERSONA_RB_SIGNATURE'])
    edits = [(m.group(0), dict_new),
             ('PERSONA_MEASURED_ON = ""\n', 'PERSONA_MEASURED_ON = "%s"\n' % commit),
             ('PERSONA_MEASURED_PHP = ""\n', 'PERSONA_MEASURED_PHP = "%s"\n' % vals['PERSONA_MEASURED_PHP'])]
    for old, new in edits:
        need(s.count(old) == 1, 'anchor', old[:50], s.count(old))
        s = s.replace(old, new, 1)
        need(s.count(new) == 1, 'result', new[:50])
    need(s.count('PERSONA_MEASURED_ON = "%s"\n' % commit) == 1 and s.count('PERSONA_MEASURED_ON = ""\n') == 0
         and s.count('PERSONA_MEASURED_PHP = ""\n') == 0, 'the two fields written')
    if not dry:
        _write(PART, s)
    what = 'would write' if dry else 'wrote'
    print('%s partT: PERSONA_SIGNATURE="%s" PERSONA_RB_SIGNATURE="%s" PERSONA_MEASURED_ON=%s PERSONA_MEASURED_PHP="%s"'
          % (what, vals['PERSONA_SIGNATURE'], vals['PERSONA_RB_SIGNATURE'], commit[:7], vals['PERSONA_MEASURED_PHP']))
    return 0


if __name__ == '__main__':
    try:
        sys.exit(main(sys.argv))
    except Refused as e:
        print('persona109: refused, nothing written: %r' % (e.args,), file=sys.stderr)
        sys.exit(1)
