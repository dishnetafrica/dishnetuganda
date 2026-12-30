#!/usr/bin/env python3
# persona108.py — record the rehearsal's PERSONA measurement in partT (root docs/77 §QF.15.3 QD23; design §B.1, §D.2).
# Reads the ONE "RH-NOTE PERSONA (for the derivation's record)" line of a measuring run's log and writes its four values
# into partT.py by asserted edits: PERSONA's two signatures, PERSONA_MEASURED_ON and PERSONA_MEASURED_PHP. Refuses — writing
# nothing — unless: the log holds exactly one such line and the "MEASURE ONLY" line; each value is present once, in the
# form partT accepts (a signature "cases=N same=N differs=… control=same base-ignores=no", a 40-hex commit, a PHP text
# "8.1.x" or "8.3.x — <reason>"); the commit is the one given (the release commit, in full); partT's current fields are
# the interim ones (both empty); and each edit's anchor occurs exactly once. Prints what it wrote, never more.
#   python3 -I wip/derive-5.18.108/persona108.py MEASURE-LOG RELEASE-COMMIT-FULL [--dry-run]
import os
import re
import sys

PART = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'partT.py')
NOTE = re.compile(r'RH-NOTE PERSONA \(for the derivation\'s record\): (.*)$')
SIG = re.compile(r'cases=[0-9]+ same=[0-9]+ differs=[^ ]+ control=same base-ignores=no')
PHP = re.compile(r'8\.1\.[0-9]+|8\.3\.[0-9]+ — \S.{20,}')


def main(argv):
    if len(argv) < 3:
        sys.exit('usage: persona108.py MEASURE-LOG RELEASE-COMMIT-FULL [--dry-run]')
    log, commit, dry = argv[1], argv[2], '--dry-run' in argv[3:]
    assert re.fullmatch(r'[0-9a-f]{40}', commit), 'the release commit in full, 40 hex characters'
    lines = open(log, encoding='utf-8', errors='replace').read().split('\n')
    notes = [m.group(1) for m in (NOTE.search(l) for l in lines) if m]
    assert len(notes) == 1, ('RH-NOTE PERSONA lines', len(notes))
    assert sum(1 for l in lines if l.startswith('MEASURE ONLY')) == 1, 'the MEASURE ONLY line'
    vals = {}
    for k in ('PERSONA_SIGNATURE', 'PERSONA_RB_SIGNATURE', 'PERSONA_MEASURED_ON', 'PERSONA_MEASURED_PHP'):
        got = re.findall(r'\b%s="([^"]*)"' % k, notes[0])
        assert len(got) == 1, (k, len(got))
        vals[k] = got[0]
    assert SIG.fullmatch(vals['PERSONA_SIGNATURE']) and SIG.fullmatch(vals['PERSONA_RB_SIGNATURE']), 'a signature form'
    assert vals['PERSONA_MEASURED_ON'] == commit, ('measured on', vals['PERSONA_MEASURED_ON'][:7], 'not', commit[:7])
    assert PHP.fullmatch(vals['PERSONA_MEASURED_PHP']), 'the PHP text form (design §B.2)'
    s = open(PART, encoding='utf-8').read()
    m = re.search(r'PERSONA = \{"PERSONA_SIGNATURE": "([^"]*)",(\n\s+)"PERSONA_RB_SIGNATURE": "([^"]*)"\}', s)
    assert m and s.count(m.group(0)) == 1, 'partT\'s PERSONA dict'
    dict_new = 'PERSONA = {"PERSONA_SIGNATURE": "%s",%s"PERSONA_RB_SIGNATURE": "%s"}' % (
        vals['PERSONA_SIGNATURE'], m.group(2), vals['PERSONA_RB_SIGNATURE'])
    edits = [(m.group(0), dict_new),
             ('PERSONA_MEASURED_ON = ""\n', 'PERSONA_MEASURED_ON = "%s"\n' % commit),
             ('PERSONA_MEASURED_PHP = ""\n', 'PERSONA_MEASURED_PHP = "%s"\n' % vals['PERSONA_MEASURED_PHP'])]
    for old, new in edits:
        assert s.count(old) == 1, ('anchor', old[:50], s.count(old))
        s = s.replace(old, new, 1)
        assert new in s, ('result', new[:50])
    assert re.search(r'"PERSONA_SIGNATURE": "%s"' % re.escape(vals['PERSONA_SIGNATURE']), s) \
        and re.search(r'"PERSONA_RB_SIGNATURE": "%s"' % re.escape(vals['PERSONA_RB_SIGNATURE']), s), 'the dict written'
    if not dry:
        open(PART, 'w', encoding='utf-8').write(s)
    print('%s partT: PERSONA_SIGNATURE="%s" PERSONA_RB_SIGNATURE="%s" PERSONA_MEASURED_ON=%s PERSONA_MEASURED_PHP="%s"' % (
        'would write' if dry else 'wrote', vals['PERSONA_SIGNATURE'], vals['PERSONA_RB_SIGNATURE'], commit[:7],
        vals['PERSONA_MEASURED_PHP']))
    return 0


if __name__ == '__main__':
    try:
        sys.exit(main(sys.argv))
    except AssertionError as e:
        print('persona108: refused, nothing written: %r' % (e.args,), file=sys.stderr)
        sys.exit(1)
