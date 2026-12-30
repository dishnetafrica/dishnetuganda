#!/usr/bin/env python3
# 5.18.108's rehearsal: its own readers — of the script's own text (the static guard, verbs108), of the runs' kept outputs
# (the one-block rule, blocks108), and of the book, the migration ledger, migration.log, the stand-in uCRM's state and its
# request record where a case judges what the script read. 5.18.107's rh107q.py one release on (wip/rehearsal-5.18.108/
# design.md §B.8; map-mechanics.md §2.6; map-cases.md 9h, 10k): its book readers carried with their rules unchanged — written
# from the release's own code (lib/MigrationRunner.php, lib/NoAiList.php and the readers they call, which 5.18.108 does not
# change: its EXPECTED_CHANGED names none of them, and Git's diff 771a3c1..ba8f787 over them is empty) — and the readers of
# the script and its output re-written for 5.18.108 from the script's own lines (scripts/deploy-5.18.108.sh, each rule
# citing the text it reads, never a line number) — in Python, never by running either, so one wrong reading cannot
# confirm itself. READERS ONLY: the store is opened read-only (mode=ro, query_only) and every file is read as bytes or
# text; nothing is written anywhere (run with python3 -I). Every mode prints ONE line of key=value words — counts, ids,
# fixed codes, UTC times and sha256 hashes; never a value, a name, a phone, a price, a body or an event's detail. Exit 2:
# an unknown mode or a missing argument; exit 3: unread:<Error>. Modes:
#   verbs108 SCRIPT       the static guard (design §B.8, map-cases 10k): 5.18.107's four counts by rh107q.py's rules,
#                         unchanged — lk= qftool= wrapper= verbs= — then, because 5.18.108 RUNS no writer and PRINTS its
#                         owner's commands (owner_cmds and QF_RESTORE_CMD, "printed, never run (RB108)"):
#                         setrun=<set_config.php --key on a line that runs it: neither inside a display variable's own
#                         assignment nor printed text> probe=<of those, Q-CA6's refusal on a throwaway data folder of its
#                         own (DN_DATA_DIR="$d", --key ucrm_quote_organization_id --value disabled — 5.18.102's, carried),
#                         counted apart> wording=<a scripts/qf-wording-*.sh or scripts/tax-wording-*.sh run, read the same
#                         way> cmds=<the display variables, in the order the script assigns them: every NAME_CMD="…"
#                         assignment whose text names tools/set_config.php, a wording script, $QF_WRAPPER, $QF_TOOL or the
#                         switch tool> printed-only=<how many of them are used only to be printed: every use on an echo
#                         or printf line (behind a [ … ] guard, else, then or do allowed) or in a case whose two arms are
#                         each one printf; the variable inside double quotes and in no command substitution; and the
#                         line's unquoted words running nothing — no eval, no shell, no source, no exec, no xargs, no
#                         pipe, no redirect>. A use or a run that breaks a rule shows in the counts and the guard refuses.
#   ledger DB             mig092=<092's rows in _migrations> wa_no_ai=<table|renamed|none> (rh107q.py's, unchanged)
#   ledgerx DB            the same, then cks092= at092= sc092= cks071= sentinel= rows= (rh107q.py's, unchanged), then
#                         obj092=<how many of 092's five objects sqlite_master holds: the names 092's own self-check
#                         counts — wa_no_ai, idx_wna_active, wna_never_deleted, wna_identity_fixed, wna_lift_once>
#                         last=<the three digits of the ledger row with the highest id, or -> — design §B.3 (the ledger's
#                         rows and its last, 092) and MG-G1's plants (absent, no ledger row, some objects)
#   log092 LOG            migration.log, per LINE, as rh107q.py read it (unchanged): ok= partial= warning= w071= mk= mkt=
#                         size= okoff= owner= lines=
#   sched DB              budget= entries= — master's own record, as MS_PHP reads it (rh107q.py's, unchanged; ME-CA1)
#   evstat DB ID…         <id>:<status>:<attempts> for each event id, or <id>:none (unchanged)
#   bookdig DB            the book's logical digest, 16 hex (unchanged): the same across a run proves it wrote nothing
#   plans108 JSON         the stand-in uCRM's state.json or base.json (rh99-ucrm.php with 102's service-plans route, which
#                         answers the rows as stored), its plan rows read by the rule SA's own PHP reads them with —
#                         "if (!array_key_exists('archived', $r)) { $nf++; continue; }", "if ($r['archived'] === true) {",
#                         "} elseif ($r['archived'] !== false) $ot[] = $id;" — a second reading of the rows the script
#                         reads, never the script's: rows= true= trueids= listed=<true rows not isActive-false> other=
#                         otherids= false= noflag= plans_500=<0|1> nth=<plans_500_nth, or -> — ids and counts, never a name
#   planreq108 LOG        the stand-in's requests.log ("<METHOD> <path>[?<keys>] <app-key|token|none>"): n=<its
#                         service-plans requests> seq=<METHOD:keys:kind of each, in order, its keys joined by +> — design
#                         §B.12's N is read from a control run's record, never typed
#   blocks108 FILE…       the one-block rule over the runs' kept outputs (map-cases 9h; 107's blocks107 widened): files=
#                         cmds=<six-space lines holding a command of the eight kinds — the five deploy and put-back kinds
#                         (deploy, redeploy, after, rollback, putback) as blocks107 classified them, set_config --key
#                         (setcfg), the repair (git -C … archive … set_config.php: one repair, its own set_config not
#                         counted apart) and the restore (bash scripts/qf-wording-restore.sh)> mixed=<lines holding two or
#                         more commands of the eight kinds: every printed command stands alone> adjacent=<two command lines
#                         with no prose line between them: only blank lines or other six-space lines> named=<six-space
#                         lines naming scripts/part-e-readings.sh or scripts/dnb-ai-check.sh — QD24: plain text only>
#                         kinds=<kind:count over the command lines, or -> at=<file:line of each offence, or ->
import calendar
import hashlib
import json
import os
import re
import sqlite3
import sys
import time


def code_lines(t):   # rh107q.py's, unchanged: comment lines (# or //) are not code
    for n, l in enumerate(t.split('\n'), 1):
        s = l.lstrip()
        if s.startswith('#') or s.startswith('//'):
            continue
        yield n, l


def scan(line):
    """A rough reading of one line of bash, enough for the lines verbs108 judges and never a shell: (code, ctx). code is
    the line up to an unquoted comment; ctx holds, for each character of code, (quote, depth) — quote the innermost
    quoting it stands in ('' none, "'", '"' or '`'; inside $( … ) a fresh unquoted context), depth how many command
    substitutions $( … ) enclose it. A backslash escapes the next character outside single quotes; a ')' closes a $( or
    a ( only, so a case pattern's ')' changes nothing."""
    stack, ctx = [], []
    i, n = 0, len(line)
    while i < n:
        c = line[i]
        top = stack[-1] if stack else ''
        here = (top if top in ("'", '"', '`') else '', stack.count('$('))
        if top == "'":
            ctx.append(here)
            if c == "'":
                stack.pop()
            i += 1
            continue
        if c == '\\':
            ctx.extend([here, here][:n - i])
            i += 2
            continue
        if top in ('', '$(', '('):
            if c == '#' and (i == 0 or line[i - 1] in ' \t;&|('):
                break
            if line.startswith('$(', i):
                ctx.extend([here, here])
                stack.append('$(')
                i += 2
                continue
            ctx.append(here)
            if c in ("'", '"', '`'):
                stack.append(c)
            elif c == '(':
                stack.append('(')
            elif c == ')' and top in ('$(', '('):
                stack.pop()
            i += 1
            continue
        if top == '"':
            if line.startswith('$(', i):
                ctx.extend([here, here])
                stack.append('$(')
                i += 2
                continue
            ctx.append(here)
            if c == '"':
                stack.pop()
            elif c == '`':
                stack.append('`')
            i += 1
            continue
        ctx.append(here)   # inside backquotes
        if c == '`':
            stack.pop()
        i += 1
    return line[:len(ctx)], ctx


def skeleton(code, ctx):   # the line's unquoted words: what bash would run, the quoted text and the quote marks taken out
    return ''.join(ch for ch, (q, d) in zip(code, ctx) if q == '' and ch not in '"\'`')


CMD_PRINT = re.compile(r'^\s*(?:\[[^]]*\]\s*(?:\|\||&&)\s*)?(?:(?:else|then|do)\s+)?(?:echo|printf)\b')
CASE_PRINT = re.compile(r'^\s*case\s+"\$[A-Za-z_][A-Za-z0-9_]*"\s+in\s+[A-Za-z0-9_|*.-]+\)\s+printf\s[^;`]*;;\s+\*\)\s+printf\s[^;`]*;;'
                        r'\s+esac\s*$')
TEXT_PRINT = re.compile(r'^\s*(?:\[[^]]*\]\s*(?:\|\||&&)\s*)?(?:(?:else|then|do)\s+)?(?:echo|printf|note|ok|bad|stop)\b')
RUNS = re.compile(r'\beval\b|\b(?:sh|bash|dash|zsh|ksh)\b|\bsource\b|\bexec\b|\bxargs\b|(?:^|[\s;&|(])\.\s|(?<!\|)\|(?!\|)|[<>]')
DISP = re.compile(r'^\s*([A-Z][A-Z0-9_]*_CMD)="')
WRITER = re.compile(r'tools/set_config\.php|scripts/(?:qf|tax)-wording-[a-z-]+\.sh|\$\{?QF_WRAPPER\b|\$\{?QF_TOOL\b'
                    r'|sales[-_]followup(?:\.php|\.sh)\b')
SETRUN = re.compile(r'set_config\.php\\?"?\s+--key\b')
WORDING = re.compile(r'scripts/(?:qf|tax)-wording-[a-z-]+\.sh')
PROBE = ('-e DN_DATA_DIR="$d"', 'set_config.php" --key ucrm_quote_organization_id --value disabled')


def verbs108(path):
    t = open(path, encoding='utf-8', errors='replace').read()
    # 5.18.107's four counts, by rh107q.py's rules unchanged (rh107q.py's own reading of the same file is the cross-check)
    lk_ = sum(1 for l in t.split('\n') if l.startswith("    case 'lk':"))
    qft = wrp = vb = 0
    for n, l in code_lines(t):
        if 'qf_tool ' in l and 'qf_tool()' not in l:
            for m in re.finditer(r'qf_tool "\$[A-Za-z0-9_]+(?:/ss)?" ([A-Za-z-]+)', l):
                if m.group(1) not in ('show', '--check', 'doctor'):
                    qft += 1
        if '$QF_WRAPPER' in l and not l.lstrip().startswith('echo '):
            wrp += 1
        if re.search(r'sales[-_]followup(\.php|\.sh)?"? (on|off|skip|set|erase)\b', l) and not l.lstrip().startswith('echo ') \
                and '--clear-switches)' not in l:
            vb += 1
        if re.search(r'"\$(?:IN_CONTAINER|d/code|sub/code|inst|P3B_PIN|P3B_BASE)/\$QF_TOOL" (on|off|skip|set|erase)\b', l):
            vb += 1
    # 5.18.108's: the display variables, and every set_config --key and wording script outside display text
    setrun = probe = wording = 0
    cmds = []
    for n, l in code_lines(t):
        code, ctx = scan(l)
        dm = DISP.match(code)
        disp = bool(dm) and bool(WRITER.search(code))
        if disp:
            cmds.append(dm.group(1))
        hits = [(m.start(), 'set') for m in SETRUN.finditer(code)] + [(m.start(), 'word') for m in WORDING.finditer(code)]
        if not hits:
            continue
        text = bool(TEXT_PRINT.match(code) or CASE_PRINT.match(code)) and not RUNS.search(skeleton(code, ctx))
        mt = TEXT_PRINT.match(code)   # review 1, P123-1: a print is text only as the line's last command — an unquoted ;, & or |
        if text and mt and any(ch in ';&|' and ctx[i][0] == '' for i, ch in enumerate(code[mt.end():], mt.end())):
            text = False              # after it chains a second command, which RUNS does not name (echo "x"; php … set_config)
        for at, kind in hits:
            q, d = ctx[at]
            if disp and d == 0 and q == '"':   # inside the display variable's own assignment: text, assigned, never run
                continue
            if text and d == 0 and q != '`':   # printed by echo, printf, note, ok, bad or stop, never inside $( … )
                continue
            if kind == 'set' and all(p in code for p in PROBE):
                probe += 1
            elif kind == 'set':
                setrun += 1
            else:
                wording += 1
    printed_only = 0
    for v in cmds:
        rx = re.compile(r'\$\{?%s\b' % re.escape(v))
        uses = []
        for n, l in code_lines(t):
            if not rx.search(l):
                continue
            code, ctx = scan(l)
            occ = [m.start() for m in rx.finditer(code)]
            if not occ:   # named in the line's comment only: not a use
                continue
            uses.append(bool(CMD_PRINT.match(code) or CASE_PRINT.match(code)) and not RUNS.search(skeleton(code, ctx))
                        and all(ctx[i][1] == 0 and ctx[i][0] == '"' for i in occ))
        printed_only += 1 if uses and all(uses) else 0
    print('lk=%d qftool=%d wrapper=%d verbs=%d setrun=%d probe=%d wording=%d cmds=%s printed-only=%d'
          % (lk_, qft, wrp, vb, setrun, probe, wording, ','.join(cmds) or '-', printed_only))


def ro(db):   # read-only, query_only: a reader never writes the book
    if not os.path.isfile(db):
        raise FileNotFoundError(db)
    c = sqlite3.connect('file:%s?mode=ro' % db, uri=True, timeout=15)
    c.execute('PRAGMA query_only = ON')
    return c


def has(c, t):
    return c.execute("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?", (t,)).fetchone() is not None


def utc_epoch(stamp):   # 'Y-m-d H:i:s', read as UTC (SQLite's datetime('now'))
    return calendar.timegm(time.strptime(stamp.strip()[:19], '%Y-%m-%d %H:%M:%S'))


OBJ092 = ('wa_no_ai', 'idx_wna_active', 'wna_never_deleted', 'wna_identity_fixed', 'wna_lift_once')   # 092's own self-check's names


def ledger(db, full):
    c = ro(db)
    rows = c.execute("SELECT checksum, applied_at FROM _migrations WHERE filename = '092_wa_no_ai.sql' ORDER BY id DESC").fetchall() if has(c, '_migrations') else []
    tbl = 'table' if has(c, 'wa_no_ai') else ('renamed' if has(c, 'rh107_wa_no_ai') else 'none')
    out = ['mig092=%d' % len(rows), 'wa_no_ai=%s' % tbl]
    if full:
        out.append('cks092=%s' % (rows[0][0][:16] if rows else '-'))
        out.append('at092=%s' % (utc_epoch(rows[0][1]) if rows else '-'))
        sc = c.execute("SELECT found, expected FROM _schema_checks WHERE migration = '092_wa_no_ai.sql'").fetchone() if has(c, '_schema_checks') else None
        out.append('sc092=%s' % ('%d/%d' % (sc[0], sc[1]) if sc else 'missing'))
        r71 = c.execute("SELECT checksum FROM _migrations WHERE filename = '071_dpo_payments.sql' ORDER BY id DESC").fetchone() if has(c, '_migrations') else None
        out.append('cks071=%s' % (r71[0][:16] if r71 else '-'))
        out.append('sentinel=%d' % (c.execute("SELECT COUNT(*) FROM wa_no_ai WHERE active = 1 AND phone GLOB '2560*'").fetchone()[0] if tbl == 'table' else 0))
        out.append('rows=%d' % (c.execute('SELECT COUNT(*) FROM _migrations').fetchone()[0] if has(c, '_migrations') else 0))
        # 5.18.108: 092's five objects, by the names its own self-check counts, and the ledger's last row (design §B.3)
        out.append('obj092=%d' % c.execute('SELECT COUNT(*) FROM sqlite_master WHERE name IN (%s)' % ','.join('?' * len(OBJ092)), OBJ092).fetchone()[0])
        lr = c.execute('SELECT filename FROM _migrations ORDER BY id DESC LIMIT 1').fetchone() if has(c, '_migrations') else None
        m = re.match(r'([0-9]{3})_', lr[0]) if lr and isinstance(lr[0], str) else None
        out.append('last=%s' % (m.group(1) if m else '-'))
    print(' '.join(out))


TRIM = re.compile(r'^\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})\] --- earlier entries trimmed ---$')


def log092(path):
    b = open(path, 'rb').read()
    lines = b.decode('utf-8', 'replace').split('\n')
    ok = sum(1 for l in lines if 'OK: 092_wa_no_ai.sql (' in l)
    pa = sum(1 for l in lines if 'PARTIAL: 092_wa_no_ai.sql' in l)
    wa = sum(1 for l in lines if 'WARNING: 092_wa_no_ai.sql has been modified after being applied (checksum mismatch)' in l)
    w71 = sum(1 for l in lines if 'WARNING: 071_dpo_payments.sql has been modified after being applied (checksum mismatch)' in l)
    m = TRIM.match(lines[0]) if lines else None
    off = b.find(b'OK: 092_wa_no_ai.sql (')
    print('ok=%d partial=%d warning=%d w071=%d mk=%d mkt=%s size=%d okoff=%s owner=%d lines=%d'
          % (ok, pa, wa, w71, 1 if m else 0, utc_epoch(m.group(1)) if m else '-', len(b), off if off >= 0 else '-',
             os.stat(path).st_uid, len([l for l in lines if l != ''])))


def sched(db):
    c = ro(db)
    b = 'absent'
    if has(c, 'kyc_config'):
        r = c.execute('SELECT data FROM kyc_config WHERE id = 0').fetchone()
        try:
            d = json.loads(r[0]) if r else None
        except ValueError:
            d = None
        if isinstance(d, dict) and 'master_budget_seconds' in d:
            b = str(d['master_budget_seconds'])
    e = 'absent'
    if has(c, 'master_schedule'):
        r = c.execute('SELECT data FROM master_schedule WHERE id = 0').fetchone()
        if r:
            try:
                d = json.loads(r[0])
                e = str(len(d)) if isinstance(d, dict) else 'unreadable'
            except ValueError:
                e = 'unreadable'
    print('budget=%s entries=%s' % (b, e))


def evstat(db, ids):
    c = ro(db)
    out = []
    for i in ids:
        r = c.execute('SELECT status, attempts FROM events WHERE id = ?', (int(i),)).fetchone()
        out.append('%d:%s' % (int(i), '%s:%d' % (r[0], r[1]) if r else 'none'))
    print(' '.join(out))


def bookdig(db):
    c = ro(db)
    h = hashlib.sha256()
    objs = c.execute("SELECT type, name, tbl_name, sql FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' ORDER BY type, name").fetchall()
    for o in objs:
        h.update((json.dumps(o) + '\n').encode())
    for o in objs:
        if o[0] != 'table':
            continue
        for r in c.execute('SELECT * FROM "%s"' % o[1].replace('"', '""')):
            h.update((json.dumps([x if not isinstance(x, bytes) else x.hex() for x in r]) + '\n').encode())
    print(h.hexdigest()[:16])


def php_int(v):   # (int)$v, for an id: an integer, a bool, a float or a string's leading digits; anything else 0
    if isinstance(v, bool):
        return int(v)
    if isinstance(v, int):
        return v
    if isinstance(v, float):
        return int(v)
    if isinstance(v, str):
        m = re.match(r'\s*([+-]?[0-9]+)', v)
        return int(m.group(1)) if m else 0
    return 0


def php_falsy(v):   # !$v
    return v is None or v is False or (type(v) in (int, float) and v == 0) or v in ('', '0') or v == [] or v == {}


def plans_read(d):
    if not isinstance(d, dict):
        raise ValueError('state')
    rows = d.get('plans', [])
    rows = list(rows.values()) if isinstance(rows, dict) else rows
    if not isinstance(rows, list):
        raise ValueError('plans')
    t, ot, li, nf, fa = [], [], 0, 0, 0
    for r in rows:
        if not isinstance(r, dict):
            continue
        if 'archived' not in r:
            nf += 1
            continue
        i = php_int(r.get('id', 0))
        if r['archived'] is True:
            t.append(i)
            if not ('isActive' in r and r['isActive'] is not None and php_falsy(r['isActive'])):
                li += 1
        elif r['archived'] is not False:
            ot.append(i)
        else:
            fa += 1
    nth = d.get('plans_500_nth')
    return ('rows=%d true=%d trueids=%s listed=%d other=%d otherids=%s false=%d noflag=%d plans_500=%d nth=%s'
            % (len(rows), len(t), ','.join(str(x) for x in sorted(t)) or '-', li, len(ot),
               ','.join(str(x) for x in sorted(ot)) or '-', fa, nf, 0 if php_falsy(d.get('plans_500')) else 1,
               nth if type(nth) is int else '-'))


def plans108(path):
    print(plans_read(json.loads(open(path, 'rb').read().decode('utf-8'))))


def planreq_read(text):
    seq = []
    for l in text.split('\n'):
        p = l.split(' ')
        if len(p) == 3 and p[1].split('?', 1)[0] == '/service-plans':
            keys = p[1].split('?', 1)[1] if '?' in p[1] else '-'
            seq.append('%s:%s:%s' % (p[0], keys.replace(',', '+'), p[2]))
    return 'n=%d seq=%s' % (len(seq), ','.join(seq) or '-')


def planreq108(path):
    print(planreq_read(open(path, 'rb').read().decode('utf-8', 'replace')))


INV = re.compile(r'bash scripts/deploy-[0-9.]+\.sh((?:\s+--[a-z-]+)*)')
SETCFG = re.compile(r'php\s+"?[^\s"]*tools/set_config\.php"?\s+--key\b')
REPAIR = re.compile(r'git -C \S+ archive\b')
RESTORE = re.compile(r'\bbash\s+(?:\S*/)?scripts/qf-wording-restore\.sh\b')
NAMED = re.compile(r'scripts/(?:part-e-readings|dnb-ai-check)\.sh\b')


def kinds108(line):
    """The commands a line holds, each by its kind: a deploy script invocation by its own flags, or a put-back (git
    checkout <commit> beside deploy-hybrid.sh) — blocks107's five, unchanged — and 5.18.108's three: a repair (git -C …
    archive on a line naming set_config.php; its own set_config is the repair's), a set_config --key run as php runs it
    (each beyond the repairs' own), and the wording restore run by bash."""
    k = []
    for m in INV.finditer(line):
        fl = m.group(1).split()
        k.append('rollback' if '--rollback' in fl else 'redeploy' if '--redeploy' in fl else 'after' if '--after-only' in fl else 'deploy')
    if re.search(r'git checkout [0-9a-f]{7}', line) and 'deploy-hybrid.sh' in line:
        k.append('putback')
    rep = len(REPAIR.findall(line)) if 'set_config.php' in line else 0
    k += ['repair'] * rep
    k += ['setcfg'] * max(0, len(SETCFG.findall(line)) - rep)
    k += ['restore'] * len(RESTORE.findall(line))
    return k


def blocks_read(items):
    """The one-block rule: (a) no line holds two commands of the eight kinds; (b) no two command lines (six spaces of
    indent) follow each other with only blank lines, or other six-space lines, between them — a prose line must separate
    them; (c) no six-space line names a script QD24 keeps to plain text."""
    n_files = n_cmd = n_mix = n_adj = n_named = 0
    per, at = {}, []
    for name, text in items:
        n_files += 1
        prev = False
        for i, line in enumerate(text.replace('\r', '').split('\n'), 1):
            k = kinds108(line)
            if len(k) >= 2:
                n_mix += 1
                at.append('%s:%d' % (name, i))
            six = line.startswith('      ') and not line.startswith('       ') and line.strip() != ''
            if six and NAMED.search(line):
                n_named += 1
                at.append('%s:%d' % (name, i))
            if six and k:
                n_cmd += 1
                for x in k:
                    per[x] = per.get(x, 0) + 1
                if prev:
                    n_adj += 1
                    at.append('%s:%d' % (name, i))
                prev = True
            elif line.strip() == '' or six:
                pass
            else:
                prev = False
    return ('files=%d cmds=%d mixed=%d adjacent=%d named=%d kinds=%s at=%s'
            % (n_files, n_cmd, n_mix, n_adj, n_named, ','.join('%s:%d' % (x, per[x]) for x in sorted(per)) or '-',
               ','.join(at[:12]) or '-'))


def blocks108(files):
    items = []
    for path in files:
        with open(path, 'rb') as fh:
            items.append((os.path.basename(path), fh.read().decode('utf-8', 'replace')))
    print(blocks_read(items))


def main(argv):
    if len(argv) < 2:
        print('unknown'); return 2
    cmd = argv[1]
    try:
        if cmd == 'verbs108' and len(argv) == 3:
            verbs108(argv[2]); return 0
        if cmd in ('ledger', 'ledgerx') and len(argv) == 3:
            ledger(argv[2], cmd == 'ledgerx'); return 0
        if cmd == 'log092' and len(argv) == 3:
            log092(argv[2]); return 0
        if cmd == 'sched' and len(argv) == 3:
            sched(argv[2]); return 0
        if cmd == 'evstat' and len(argv) >= 4:
            evstat(argv[2], argv[3:]); return 0
        if cmd == 'bookdig' and len(argv) == 3:
            bookdig(argv[2]); return 0
        if cmd == 'plans108' and len(argv) == 3:
            plans108(argv[2]); return 0
        if cmd == 'planreq108' and len(argv) == 3:
            planreq108(argv[2]); return 0
        if cmd == 'blocks108' and len(argv) >= 3:
            blocks108(argv[2:]); return 0
    except Exception as e:   # a reader that could not read says so, and never guesses
        print('unread:%s' % type(e).__name__); return 3
    print('unknown'); return 2


if __name__ == '__main__':
    sys.exit(main(sys.argv))
