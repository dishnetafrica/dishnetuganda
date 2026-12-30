#!/usr/bin/env python3
# 5.18.109's rehearsal: its own readers — of the script's own text (the static guard, verbs109), of the runs' kept outputs
# (the one-block rule, blocks109), and of the book, the migration ledger, migration.log, the stand-in uCRM's state and its
# request record where a case judges what the script read. 5.18.108's rh108q.py one release on (wip/derive-5.18.109/
# rehearsal/MAP-seed.md §4): its book readers carried with their rules unchanged, its readers of the script and its output
# re-written for 5.18.109 from the script's own lines (the interim build …/scratchpad/d109/full1.sh, sha256 ca28f68f…6221,
# each rule citing the text it reads, never a line number), and new readers for what 5.18.109's stage A and stage R read —
# 093's shape (mg093r), win-back (wb109), the catalogue screen's records (ucat109), the stand-in's products (prods109), the
# hardware list (kyc109), the Knowledge Base (kb109) and the three tax texts (qw109) — each a SECOND reading, in Python,
# never by running the script or its PHP, so one wrong reading cannot confirm itself. Where this reading and the script's
# differ the case FAILs as "readers disagree"; neither is taken on trust.
# READERS ONLY: the store is opened read-only (mode=ro, query_only) and every file is read as bytes or text; nothing is
# written anywhere (run with python3 -I). Every mode prints ONE line of key=value words — counts, ids, fixed codes, UTC
# times and sha256 hashes; never a value, a name, a phone, a price, a body or an event's detail. Exit 2: an unknown mode
# or a missing argument; exit 3: unread:<Error>. Modes:
#   verbs109 SCRIPT       the static guard (MAP-seed §4; MAP-rehearse 0s): 5.18.107's four counts by rh107q.py's rules,
#                         unchanged — lk= qftool= wrapper= verbs= — then setrun= (a set_config.php --key run), probe= and
#                         probes= (of those, Q-CA6's and SC-CA1's throwaway-folder runs, counted apart: qca6, scca1), wording=
#                         (a run of fw-wording.sh, repair-093.sh, fee-amount-*.sh, seed_knowledge.php or a retired
#                         qf-/tax-wording script), retired= (any code line naming scripts/qf-wording-*.sh or
#                         scripts/tax-wording-*.sh: RD39, must read 0), cmds= (the display variables in the order the script
#                         assigns them: NAME_CMD="…" naming set_config.php, seed_knowledge.php, a wording or owner tool, the
#                         switch tool or its wrapper), printed-only= (how many of them are used only inside the double
#                         quotes of an echo or printf, at depth 0, in a pipeline that runs nothing), textvars= and
#                         textvars-printed-only= (any other NAME="…" whose value names one of those, assigned and only
#                         printed), at= (the line numbers of every run counted, at most twelve). A hit is text where it
#                         stands inside the quotes of the simple command it belongs to and that command's word is echo,
#                         printf, note, ok, bad, bad093, notyet, stop or hdr (a case arm's pattern, a then/do/else, a
#                         [ … ] || or && before it allowed), or inside a variable's own quoted assignment
#   ledger DB             mig092= wa_no_ai= (rh108q.py's, unchanged), then mig093= wa_price_hi=<table|none>
#   ledgerx DB            the same, then cks092= at092= sc092= cks071= sentinel= rows= obj092= last= (unchanged), then 093's:
#                         cks093= sc093= obj093=<by name> typed093=<of 093's own type> col093= coltype093= after093=
#   logmig LOG            migration.log per LINE: ok/partial/warning for 092 and 093, w071=, pcause093= (the cause in the
#                         first PARTIAL entry for 093 — its line and the lines after it up to the next "[YYYY-MM-DD
#                         HH:MM:SS] " head, R7-7: stray — there is already a table named; trigger — rh109 planted partial; planted —
#                         mlog_add's fixture; check — CHECK constraint failed; other), mk= mkt= size= okoff092= okoff093=
#                         paroff093= owner= lines=
#   sched DB, evstat DB ID…, bookdig DB      (rh108q.py's, unchanged)
#   plans109 JSON         rh108q.py's plans108, renamed (SA's rule is unchanged, D81 RD11); plans108 answers too
#   req109 LOG PATH       the stand-in's requests.log: n=<requests whose path is PATH, with or without its leading slash>
#                         seq=<METHOD:keys:kind of each>
#   blocks109 FILE…       the one-block rule over the runs' kept outputs: kinds deploy, check, redeploy, after, rollback,
#                         putback, setcfg, o15 (set_config --key ai_plan_exclude_ids), repair (git -C … archive … set_config),
#                         kb (seed_knowledge.php), fwword (bash … scripts/fw-wording.sh), restore (qf-wording-restore: RD39,
#                         must read 0); mixed= adjacent= named= (six-space lines naming part-e-readings.sh, dnb-ai-check.sh,
#                         fee-wording-readings.sh or repair-093.sh) restore= kinds= at=
#   prods109 STATE CAT    the stand-in's products by FW-G1's name rule (the fw mode's), CAT the pin's plugin root, its
#                         catalogue.json, or FWN109's four lines (cat=names):
#                         prods=read prows= kitfound= wh=<withheld ids>:<archived exactly true> whp= kitp= feep= fee= cat=
#   ucat109 DB IDS        ucrm_catalogue by UcrmCatalogue's rules: uc= records= force= direct= kept= std=<n:k:f:w> hidden=;
#                         IDS w=…;k=…;f=… (the fw mode's own form, from the deploy's state file or prods109), or - (kept=?
#                         std=<n>:?:?:?, the fw mode's form where no ids are known)
#   kyc109 DB CAT         kyc=<named like the withheld product>:<active, api_retailer's rule>:<active, api/index.php's
#                         rule>:<rows read>, or kyc=absent — the fw mode's counters
#   wb109 DB [NOW] [SCRIPT]  wb=read table= claims= (45 days) claimsall= ledgertable= ledgern= (60 days) ledgerby= sql=
#                         now=; the wb mode's SQL is held as its text and, given SCRIPT, asserted to stand in it (sql=same);
#                         NOW (the rehearsal clock's epoch, fnow104) replaces SQLite's 'now' by one asserted substitution per
#                         statement — without it (or '-') the wall clock's 'now' is read, and now=wall says so
#   kb109 DB [BASE PIN]   knowledge_items: rows= seed= edited= and, for TBC_REGULATORY, RULE_NEVER_CALCULATE_TAX,
#                         FEE_REGULATORY, TOTAL_TO_GET_CONNECTED: absent, or seed|edited:same-base|same-pin|same-both|other
#                         against tools/knowledge_seed.json at the baseline and at the pin (KnowledgeSeeder's four fields;
#                         each a plugin root or the file); without them seed|edited:- (not compared)
#   qw109 KF DB REF [PIN] the three tax texts in k (kyc_config.json) and s (the store row) by rb_qw's classes; the pin's
#                         sentences read from the text of its class files (PIN, the pin's plugin root; by default the pin
#                         tree beside this file, pin/dishnet-hybrid-sudan) or a JSON file of them: kt= fp= tl= st= (k's)
#                         kts= fps= tls= sts= (s's) ks= one= (all six one text) amt= ref= (REF digits, or - for none:
#                         compared, never printed)
#   sentences109 PIN      the pin's sentences by sha256 prefix only (fw= text= legacy0= old=<n>:<sha>): the same line as
#                         rh109-read.php sentences prints from the classes themselves — the two readings' control
#   mg093r DB REF017 REF093  093's shape, in mg093's own words and field order: the reference built on an empty in-memory
#                         database from Git's 017 and 093 through a port of MigrationRunner::stripComments and
#                         ::splitStatements (never executescript: the runner strips comments before SQLite stores the
#                         text, and 093's CREATE TABLE carries comments inside it)
#   places109 KF DB PF DF KEY…   each KEY in k, s, p and d: absent, empty, v0 (an off value), v1 (an on value) or set; never
#                         a value; norow/unread where a place could not be read
#   fuwin DB NOW MAXAGE ROOT   F16 (decided): what the four follow-up jobs could act on once followup_enabled is on, each by
#                         its own predicate, read under the rehearsal's clock (NOW, fnow104's epoch; '-' the wall clock,
#                         now=wall said): convs= (a customer's last message recorded), win= (not yet beyond MAXAGE hours:
#                         the scan's lower bound, inside the window now or carried into it as the clock moves), cand= (the
#                         scan's own candidate SQL, its text read from ROOT's cron/followup_scan.php and asserted to stand
#                         there once — sql=same — counted without the scan's further exclusions, so it is an upper bound),
#                         later= (inside the bound but not yet quiet for FollowUpPolicy::SCHEDULE[1] hours, read from ROOT),
#                         open= openwin= opendue= (open enquiry follow-ups; their own copy not stale; and due by now: due()
#                         on Uganda), approved= approvedlive= (approved enquiry drafts on open rows; their conversation not
#                         stale: the sender closes the rest 'expired'), expire= (round 4: the open enquiry follow-ups
#                         followup_close's last act, FollowUpService::expireStale, would close at NOW — its own query, read
#                         from ROOT's lib/FollowUpService.php and asserted to stand there, each fragment once, its 200 and
#                         its staleBefore call asserted in ROOT's cron/followup_close.php: by the row's copy AND the
#                         conversation's, both before staleBefore = this reading's not_before, oldest first, at most 200;
#                         differs where a fragment does not stand, absent without the tables), expireappr= (approved enquiry
#                         drafts on exactly those rows: they leave every list when the row closes, so the approved count
#                         falls by them), closable= (followup_close's loop before expireStale, allOpen(200, 'enquiry') in its
#                         own order, closing a row whose conversation is gone, whose customer wrote since, whose
#                         conversation a colleague holds, or whose attempts are spent with nothing armed — every case but
#                         the opt-out, which reads ContactOptOut and is not ported: a LOWER BOUND of its closed=; its
#                         fragments asserted in ROOT's followup_close.php and FollowUpService.php; differs, absent likewise),
#                         max_h= quiet_h= sql= now=. MAXAGE '-' reads the scan's own default from its text. A second reading,
#                         in Python, of what rh109-seed.php fu_age and settle109 assert in PHP
#   fusent DB SINCE PHONES   F16 option (c), round 4: the follow-up SENDS a pass made to the case's own conversations — SINCE
#                         an epoch on the rehearsal's clock (the pass's start: rehearse.sh's MPAT109), PHONES their numbers'
#                         digits comma-joined (2567001090NN, as ContactOptOut::normalise stores a follow-up's phone):
#                         fusent=read sends=<followup_sends rows on those numbers' follow-ups whose sent_at is at or after
#                         SINCE> fus=<those numbers' follow-ups whose last_sent_at is at or after SINCE>; absent for a table
#                         the book lacks. Both stamps are SQLite's datetime('now') under the clock's preload, compared as text
#                         with SINCE's gmdate form
#   fumax KF PF DF ROOT   followup_max_age_hours as the four follow-up jobs read it (round 3; FIXTURES F16): PluginConfig's
#                         own order — PF (<installed plugin>/data/config.json, place p), DF (<data>/config.json, d), KF
#                         (<data>/kyc_config.json, k), a later file holding the key winning it (the vault holds no such key)
#                         — then the scan's (float)(… ?? <default>), the default read from ROOT's cron/followup_scan.php. A
#                         file is read as the data folder's owner would read it (the book's owner, as rh109-seed.php and the
#                         jobs run; by mode bits): one it could not read is absent, as PluginConfig::readJsonFile makes it,
#                         and named in unread=. fumax=<hours> | - (no file decides: the scan's default — fuwin's MAXAGE '-') |
#                         unusable (not a positive number, or not a scalar) from=<p|d|k|default> (the last file holding the
#                         key) unread=<places|-> scan=<the default>. Its value is what rehearse.sh passes fuwin as MAXAGE
#                         (FUMAX109), and its from= must equal rh109-seed.php fu_age's max_from. HOURS (round 4, one form in
#                         every reader of this layer): a whole number as %d; any other as the shortest decimal that reads
#                         back as the same double (repr — what sd109 prints of the seed's own JSON number, and what
#                         rh109-read.php fu prints with serialize_precision -1), never rounded, so that the hours handed on
#                         as MAXAGE are the jobs' own to the bit; a value needing an exponent, not finite, or of 1e9 hours or
#                         more is refused (unread:ValueError), never printed another way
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
    """rh108q.py's, unchanged: (code, ctx) — ctx holds, for each character of code, (quote, depth)."""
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


def skeleton(code, ctx):   # rh108q.py's: the line's unquoted words
    return ''.join(ch for ch, (q, d) in zip(code, ctx) if q == '' and ch not in '"\'`')


RUNS = re.compile(r'\beval\b|\b(?:sh|bash|dash|zsh|ksh)\b|\bsource\b|\bexec\b|\bxargs\b|(?:^|[\s;&|(])\.\s|(?<!\|)\|(?!\|)|[<>]')
DISP = re.compile(r'^\s*([A-Z][A-Z0-9_]*_CMD)="')
ASSIGN = re.compile(r'^\s*(?:(?:local|export|readonly|declare|typeset)\s+(?:-[a-zA-Z]+\s+)*)?([A-Za-z_][A-Za-z0-9_]*)="')
WRITER = re.compile(r'tools/set_config\.php|tools/seed_knowledge\.php|scripts/(?:fw-wording|repair-093|fee-amount-[a-z]+)\.sh'
                    r'|scripts/(?:qf|tax)-wording-[a-z-]+\.sh|\$\{?QF_WRAPPER\b|\$\{?QF_TOOL\b|sales[-_]followup(?:\.php|\.sh)\b')
SETRUN = re.compile(r'set_config\.php\\?"?\s+--key\b')
WORDING = re.compile(r'scripts/(?:fw-wording|repair-093|fee-amount-[a-z]+)\.sh|tools/seed_knowledge\.php|scripts/(?:qf|tax)-wording-[a-z-]+\.sh')
RETIRED = re.compile(r'scripts/(?:qf|tax)-wording-[a-z-]+\.sh')
PROBES = (('qca6', ('-e DN_DATA_DIR="$d"', 'set_config.php" --key ucrm_quote_organization_id --value disabled')),
          ('scca1', ('-e DN_DATA_DIR="$d"', '-e DN_VAULT_FILE="$d/vault.json"', 'set_config.php" --key "$2" --value "$3"')))
PRINTERS = ('echo', 'printf', 'note', 'ok', 'bad', 'bad093', 'notyet', 'stop', 'hdr')
ECHOS = ('echo', 'printf')
LEADS = ('then', 'do', 'else', 'elif', 'if', 'while', 'until', '{', '!', 'time')
FDDUP = re.compile(r'[0-9]?>&[0-9]')


def segment(code, ctx, at):
    """The simple command the character at AT belongs to: (start, end, word) — its bounds at depth 0, outside quotes
    (; & | ( ) a case arm's pattern ends with ')'), and its command word after then/do/else/if/{/! — or '' for an
    assignment alone (NAME="…", local NAME="…")."""
    d0 = ctx[at][1]
    s = at
    while s > 0:
        q, d = ctx[s - 1]
        if q == '' and d == d0 and code[s - 1] in ';&|()':
            break
        s -= 1
    e = at
    while e < len(code):
        q, d = ctx[e]
        if q == '' and d == d0 and code[e] in ';&|()':
            break
        e += 1
    rest = code[s:e]
    words = rest.split()
    while words and words[0] in LEADS:
        words = words[1:]
    if not words:
        return s, e, ''
    if re.match(r'^(?:(?:local|export|readonly|declare|typeset)\s+(?:-[a-zA-Z]+\s+)*)?[A-Za-z_][A-Za-z0-9_]*=', ' '.join(words)):
        return s, e, '='
    return s, e, words[0]


def pipeline_runs(code, ctx, s):
    """True where the pipeline from S to the next ; && || or the line's end, at depth 0 and unquoted, runs something
    (rh108q.py's RUNS: a pipe, a redirect, eval, a shell, source, exec, xargs, a dot) — a descriptor's copy (>&2, 2>&1)
    aside, since it writes the same text to the log."""
    e = s
    while e < len(code):
        q, d = ctx[e]
        if q == '' and d == 0 and (code[e] == ';' or code.startswith('&&', e) or code.startswith('||', e)):
            break
        e += 1
    sk = ''.join(ch for ch, (q, d) in zip(code[s:e], ctx[s:e]) if q == '' and d == 0 and ch not in '"\'`')
    return bool(RUNS.search(FDDUP.sub(' ', sk)))


def verbs109(path):
    t = open(path, encoding='utf-8', errors='replace').read()
    # 5.18.107's four counts, by rh107q.py's rules unchanged (rh107q.py's and rh108q.py's own readings are the cross-check)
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
    # 5.18.109's: every set_config --key and every wording or owner tool outside text, the display and text variables
    setrun = wording = retired = 0
    probes = {k: 0 for k, _ in PROBES}
    cmds, tvars, at = [], [], []
    for n, l in code_lines(t):
        code, ctx = scan(l)
        if RETIRED.search(code):
            retired += 1
        dm = DISP.match(code)
        disp = bool(dm) and bool(WRITER.search(code))
        if disp:
            cmds.append(dm.group(1))
        hits = [(m.start(), 'set') for m in SETRUN.finditer(code)] + [(m.start(), 'word') for m in WORDING.finditer(code)]
        if not hits:
            continue
        for pos, kind in hits:
            q, d = ctx[pos]
            if disp and d == 0 and q == '"':   # inside the display variable's own assignment: text, assigned, never run
                continue
            text = False
            if d == 0 and q in ('"', "'"):
                s, e, word = segment(code, ctx, pos)
                if word == '=' and q == '"':          # NAME="…": assigned text; its uses are judged below
                    am = ASSIGN.match(code[s:])
                    if am and am.group(1) not in tvars and not am.group(1).endswith('_CMD'):
                        tvars.append(am.group(1))
                    text = bool(am)
                elif word in PRINTERS and not pipeline_runs(code, ctx, s):
                    text = True
            if text:
                continue
            pr = [k for k, need in PROBES if all(p in code for p in need)] if kind == 'set' else []
            if pr:
                probes[pr[0]] += 1
            elif kind == 'set':
                setrun += 1
                at.append(str(n))
            else:
                wording += 1
                at.append(str(n))

    def printed_only(names, words):
        k = 0
        for v in names:
            rx = re.compile(r'\$\{?%s\b' % re.escape(v))
            uses = []
            for n, l in code_lines(t):
                if not rx.search(l):
                    continue
                code, ctx = scan(l)
                occ = [m.start() for m in rx.finditer(code)]
                if not occ:   # named in the line's comment only: not a use
                    continue
                ok = True
                for i in occ:
                    q, d = ctx[i]
                    if d != 0 or q != '"':
                        ok = False
                        break
                    s, e, word = segment(code, ctx, i)
                    if word not in words or pipeline_runs(code, ctx, s):
                        ok = False
                        break
                uses.append(ok)
            k += 1 if uses and all(uses) else 0
        return k
    po = printed_only(cmds, ECHOS)
    tpo = printed_only(tvars, PRINTERS)
    print('lk=%d qftool=%d wrapper=%d verbs=%d setrun=%d probe=%d probes=%s wording=%d retired=%d cmds=%s printed-only=%d '
          'textvars=%d textvars-printed-only=%d at=%s'
          % (lk_, qft, wrp, vb, setrun, sum(probes.values()), ','.join('%s:%d' % (k, probes[k]) for k, _ in PROBES), wording,
             retired, ','.join(cmds) or '-', po, len(tvars), tpo, ','.join(at[:12]) or '-'))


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
F093 = '093_price_hi_lead_ask.sql'
OBJ093 = (('wa_price_hi', 'table'), ('idx_wph_anchor', 'index'), ('idx_wph_due', 'index'), ('idx_wph_conv', 'index'),
          ('wph_phone_erase_only', 'trigger'))   # 093's own self-check's names, and the type 093 gives each


def ledger(db, full):
    c = ro(db)
    rows = c.execute("SELECT checksum, applied_at FROM _migrations WHERE filename = '092_wa_no_ai.sql' ORDER BY id DESC").fetchall() if has(c, '_migrations') else []
    tbl = 'table' if has(c, 'wa_no_ai') else ('renamed' if has(c, 'rh107_wa_no_ai') else 'none')
    r93 = c.execute('SELECT checksum FROM _migrations WHERE filename = ? ORDER BY id DESC', (F093,)).fetchall() if has(c, '_migrations') else []
    out = ['mig092=%d' % len(rows), 'wa_no_ai=%s' % tbl, 'mig093=%d' % len(r93), 'wa_price_hi=%s' % ('table' if has(c, 'wa_price_hi') else 'none')]
    if full:
        out.append('cks092=%s' % (rows[0][0][:16] if rows else '-'))
        out.append('at092=%s' % (utc_epoch(rows[0][1]) if rows else '-'))
        sc = c.execute("SELECT found, expected FROM _schema_checks WHERE migration = '092_wa_no_ai.sql'").fetchone() if has(c, '_schema_checks') else None
        out.append('sc092=%s' % ('%d/%d' % (sc[0], sc[1]) if sc else 'missing'))
        r71 = c.execute("SELECT checksum FROM _migrations WHERE filename = '071_dpo_payments.sql' ORDER BY id DESC").fetchone() if has(c, '_migrations') else None
        out.append('cks071=%s' % (r71[0][:16] if r71 else '-'))
        out.append('sentinel=%d' % (c.execute("SELECT COUNT(*) FROM wa_no_ai WHERE active = 1 AND phone GLOB '2560*'").fetchone()[0] if tbl == 'table' else 0))
        out.append('rows=%d' % (c.execute('SELECT COUNT(*) FROM _migrations').fetchone()[0] if has(c, '_migrations') else 0))
        out.append('obj092=%d' % c.execute('SELECT COUNT(*) FROM sqlite_master WHERE name IN (%s)' % ','.join('?' * len(OBJ092)), OBJ092).fetchone()[0])
        lr = c.execute('SELECT filename FROM _migrations ORDER BY id DESC LIMIT 1').fetchone() if has(c, '_migrations') else None
        m = re.match(r'([0-9]{3})_', lr[0]) if lr and isinstance(lr[0], str) else None
        out.append('last=%s' % (m.group(1) if m else '-'))
        # 5.18.109: 093 as mg093 counts it (MAP-seed §4), and the objects of 093's own type (a stray table of an index's
        # name counts by name, as 093's self-check counts it, but not as typed)
        out.append('cks093=%s' % (r93[0][0][:16] if r93 else '-'))
        s93 = c.execute('SELECT found, expected FROM _schema_checks WHERE migration = ?', (F093,)).fetchone() if has(c, '_schema_checks') else None
        out.append('sc093=%s' % ('%d/%d' % (s93[0], s93[1]) if s93 else 'missing'))
        got = c.execute('SELECT name, type FROM sqlite_master WHERE name IN (%s)' % ','.join('?' * len(OBJ093)), [n for n, _ in OBJ093]).fetchall()
        out.append('obj093=%d' % len(got))
        out.append('typed093=%d' % sum(1 for n, ty in got if (n, ty) in OBJ093))
        col = c.execute("SELECT type FROM pragma_table_info('wa_conversations') WHERE name = 'lead_ask_at'").fetchone() if has(c, 'wa_conversations') else None
        out.append('col093=%d' % (1 if col else 0))
        out.append('coltype093=%s' % (col[0] if col else '-'))
        out.append('after093=%d' % (c.execute('SELECT COUNT(*) FROM _migrations WHERE filename > ?', (F093,)).fetchone()[0] if has(c, '_migrations') else 0))
    print(' '.join(out))


TRIM = re.compile(r'^\[(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})\] --- earlier entries trimmed ---$')
ENTRY = re.compile(r'^\[\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\] ')   # MigrationRunner::log's line head: one entry begins
CAUSES = (('stray', 'there is already a table named'), ('trigger', 'rh109 planted partial'),
          ('planted', 'a line planted by the rehearsal'), ('check', 'CHECK constraint failed'))


def logmig(path):
    b = open(path, 'rb').read()
    lines = b.decode('utf-8', 'replace').split('\n')
    out = []
    for f, short in (('092_wa_no_ai.sql', '092'), (F093, '093')):
        out.append('ok%s=%d' % (short, sum(1 for l in lines if 'OK: %s (' % f in l)))
        out.append('partial%s=%d' % (short, sum(1 for l in lines if 'PARTIAL: %s' % f in l)))
        out.append('warning%s=%d' % (short, sum(1 for l in lines if 'WARNING: %s has been modified after being applied (checksum mismatch)' % f in l)))
    out.append('w071=%d' % sum(1 for l in lines if 'WARNING: 071_dpo_payments.sql has been modified after being applied (checksum mismatch)' in l))
    # the cause is read from the PARTIAL entry, not its first physical line (B4's first trial, 28 Dec): the runner's summary
    # carries each failing statement's first 80 characters (R/lib/MigrationRunner.php:235, :254), and 093's self-check INSERT
    # spans lines, so its entry runs on to the next lines with the error last; an entry ends where the next one begins
    i1 = next((i for i, l in enumerate(lines) if 'PARTIAL: %s' % F093 in l), None)
    p1 = None
    if i1 is not None:
        j = i1 + 1
        while j < len(lines) and not ENTRY.match(lines[j]):
            j += 1
        p1 = '\n'.join(lines[i1:j])
    out.append('pcause093=%s' % ('-' if p1 is None else next((k for k, needle in CAUSES if needle in p1), 'other')))
    m = TRIM.match(lines[0]) if lines else None
    out.append('mk=%d mkt=%s size=%d' % (1 if m else 0, utc_epoch(m.group(1)) if m else '-', len(b)))
    for name, needle in (('okoff092', b'OK: 092_wa_no_ai.sql ('), ('okoff093', b'OK: ' + F093.encode() + b' ('), ('paroff093', b'PARTIAL: ' + F093.encode())):
        off = b.find(needle)
        out.append('%s=%s' % (name, off if off >= 0 else '-'))
    out.append('owner=%d lines=%d' % (os.stat(path).st_uid, len([l for l in lines if l != ''])))
    print(' '.join(out))


def sched(db):   # rh108q.py's, unchanged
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


def evstat(db, ids):   # rh108q.py's, unchanged
    c = ro(db)
    out = []
    for i in ids:
        r = c.execute('SELECT status, attempts FROM events WHERE id = ?', (int(i),)).fetchone()
        out.append('%d:%s' % (int(i), '%s:%d' % (r[0], r[1]) if r else 'none'))
    print(' '.join(out))


def bookdig(db):   # rh108q.py's, unchanged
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


def php_int(v):   # (int)$v, for an id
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


def php_falsy(v):   # !$v (empty())
    return v is None or v is False or (type(v) in (int, float) and v == 0) or v in ('', '0') or v == [] or v == {}


def php_str(v):   # (string)$v for a scalar; '' for anything else (is_scalar() false)
    if isinstance(v, bool):
        return '1' if v else ''
    if isinstance(v, (int, str)):
        return str(v)
    if isinstance(v, float):
        return repr(v) if v != int(v) else str(int(v))
    return ''


def php_trim(s):   # trim() with its default characters
    return s.strip(' \t\n\r\0\x0b')


def plans_read(d):   # rh108q.py's, unchanged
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


def plans109(path):
    print(plans_read(json.loads(open(path, 'rb').read().decode('utf-8'))))


def req_read(text, want):   # rh108q.py's planreq_read, for any path
    seq = []
    for l in text.split('\n'):
        p = l.split(' ')
        if len(p) == 3 and p[1].split('?', 1)[0] == want:
            keys = p[1].split('?', 1)[1] if '?' in p[1] else '-'
            seq.append('%s:%s:%s' % (p[0], keys.replace(',', '+'), p[2]))
    return 'n=%d seq=%s' % (len(seq), ','.join(seq) or '-')


def req109(path, want):
    want = want if want.startswith('/') else '/' + want   # service-plans and /service-plans alike
    if not re.match(r'^/[a-z][a-z/-]*\Z', want):
        raise ValueError('path')
    print(req_read(open(path, 'rb').read().decode('utf-8', 'replace'), want))


INV = re.compile(r'bash scripts/deploy-[0-9.]+\.sh((?:\s+--[a-z-]+)*)')
SETCFG = re.compile(r'php\s+"?[^\s"]*tools/set_config\.php"?\s+--key\b')
O15 = re.compile(r'php\s+"?[^\s"]*tools/set_config\.php"?\s+--key\s+ai_plan_exclude_ids\b')
REPAIR = re.compile(r'git -C \S+ archive\b')
KB = re.compile(r'php\s+"?[^\s"]*tools/seed_knowledge\.php"?')
FWWORD = re.compile(r'\bbash\s+(?:\S*/)?scripts/fw-wording\.sh\b')
RESTORE = re.compile(r'\bbash\s+(?:\S*/)?scripts/qf-wording-restore\.sh\b')
NAMED = re.compile(r'scripts/(?:part-e-readings|dnb-ai-check|fee-wording-readings|repair-093)\.sh\b')


def kinds109(line):
    """The commands a line holds, each by its kind: a deploy script invocation by its own flags (--check apart, 5.18.109),
    a put-back (git checkout <commit> beside deploy-hybrid.sh), a repair (git -C … archive on a line naming set_config.php;
    its own set_config is the repair's), O15's set_config, any other set_config --key, the Knowledge Base tool, the wording
    script run by bash, and the retired wording restore (RD39: must not occur)."""
    k = []
    for m in INV.finditer(line):
        fl = m.group(1).split()
        k.append('rollback' if '--rollback' in fl else 'check' if '--check' in fl else 'redeploy' if '--redeploy' in fl
                 else 'after' if '--after-only' in fl else 'deploy')
    if re.search(r'git checkout [0-9a-f]{7}', line) and 'deploy-hybrid.sh' in line:
        k.append('putback')
    rep = len(REPAIR.findall(line)) if 'set_config.php' in line else 0
    k += ['repair'] * rep
    o15 = len(O15.findall(line))
    k += ['o15'] * o15
    k += ['setcfg'] * max(0, len(SETCFG.findall(line)) - rep - o15)
    k += ['kb'] * len(KB.findall(line))
    k += ['fwword'] * len(FWWORD.findall(line))
    k += ['restore'] * len(RESTORE.findall(line))
    return k


def blocks_read(items):
    """rh108q.py's one-block rule, its kinds widened: (a) no line holds two commands; (b) no two command lines (six spaces of
    indent) follow each other with only blank lines, or other six-space lines, between them; (c) no six-space line names a
    script kept to plain text (QD24; repair-093.sh); and the wording restore nowhere (RD39)."""
    n_files = n_cmd = n_mix = n_adj = n_named = n_rest = 0
    per, at = {}, []
    for name, text in items:
        n_files += 1
        prev = False
        for i, line in enumerate(text.replace('\r', '').split('\n'), 1):
            k = kinds109(line)
            if 'restore' in k or 'qf-wording-restore' in line:
                n_rest += 1
                at.append('%s:%d' % (name, i))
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
    return ('files=%d cmds=%d mixed=%d adjacent=%d named=%d restore=%d kinds=%s at=%s'
            % (n_files, n_cmd, n_mix, n_adj, n_named, n_rest, ','.join('%s:%d' % (x, per[x]) for x in sorted(per)) or '-',
               ','.join(at[:12]) or '-'))


def blocks109(files):
    items = []
    for path in files:
        with open(path, 'rb') as fh:
            items.append((os.path.basename(path), fh.read().decode('utf-8', 'replace')))
    print(blocks_read(items))


# ── the pin's catalogue, as ShopCatalogue::load() and ::nameKey() read it (the fw mode's own rules) ──
def name_key(s):
    return php_trim(re.sub(r'\s+', ' ', s)).lower()


def cat_load(src):
    """The pin's catalogue as the fw mode reads it: (withheld keys, fee keys, kit match keys => slug, cat=ok|bad). SRC is the
    pin's plugin root (its assets/shop/catalogue.json), that file itself, or FWN109 — four lines, the fee's, the withheld
    product's, the standard kit's and the mini kit's first match names — read by position (cat=names: no plan names, so
    the fw mode's catalogue control is not read)."""
    path = os.path.join(src, 'assets', 'shop', 'catalogue.json') if os.path.isdir(src) else src
    raw_text = open(path, 'rb').read().decode('utf-8')
    if not raw_text.lstrip().startswith('{'):
        names = [l for l in raw_text.split('\n') if php_trim(l) != '']
        if len(names) != 4:
            raise ValueError('names')
        return ({name_key(names[1]): True}, {name_key(names[0]): 'once'},
                {name_key(names[2]): 'standard-kit', name_key(names[3]): 'mini-kit'}, 'names')
    d = json.loads(raw_text)
    items = []
    for it in (d.get('items') or []) if isinstance(d, dict) else []:
        if not isinstance(it, dict):
            continue
        name = php_trim(php_str(it.get('name', '')))
        slug = php_trim(php_str(it.get('slug', '')))
        if name == '' or not re.match(r'^[a-z0-9][a-z0-9-]{0,80}\Z', slug):
            continue
        raw = it.get('match', [name])
        raw = list(raw.values()) if isinstance(raw, dict) else (raw if isinstance(raw, list) else [raw])
        match = [x for x in (php_trim(php_str(m)) for m in raw) if x != '']
        if not match:
            match = [name]
        kind = 'kit' if it.get('kind', 'accessory') == 'kit' else 'accessory'
        item = {'slug': slug, 'kind': kind, 'name': name, 'match': match}
        if it.get('kind', '') == 'fee':
            period = php_trim(it['period']) if isinstance(it.get('period'), str) else ''
            if period not in ('once', 'month'):
                continue
            item['kind'], item['period'] = 'fee', period
        if it.get('kind', '') == 'withheld':
            item['kind'] = 'withheld'
        opt = php_trim(it['option']) if isinstance(it.get('option'), str) else ''
        if item['kind'] == 'kit' and opt in ('standard', 'mini'):
            item['option'] = opt
            item['plan'] = php_trim(it['plan']) if isinstance(it.get('plan'), str) else ''
        items.append(item)
    wk = {name_key(m): True for it in items if it['kind'] == 'withheld' for m in it['match']}
    fk = {name_key(m): it['period'] for it in items if it['kind'] == 'fee' for m in it['match']}
    kk, kpk, nw, nf = {}, {}, 0, 0
    for it in items:
        nw += it['kind'] == 'withheld'
        nf += it['kind'] == 'fee'
        if it['kind'] == 'kit' and it.get('option') in ('standard', 'mini') and it.get('plan', '') != '':
            kpk[name_key(it['plan'])] = True
            for m in it['match']:
                kk[name_key(m)] = it['slug']
    ok = nw == 1 and nf == 1 and len(kpk) == 2 and wk and fk
    return wk, fk, kk, 'ok' if ok else 'bad'


def ls_ids(x):
    x = sorted(set(int(i) for i in x))
    return ','.join(str(i) for i in x) or '-'


def prods109(state, catp):
    wk, fk, kk, cat = cat_load(catp)
    d = json.loads(open(state, 'rb').read().decode('utf-8'))
    rows = d.get('products', []) if isinstance(d, dict) else []
    rows = list(rows.values()) if isinstance(rows, dict) else rows
    if not isinstance(rows, list):
        raise ValueError('products')
    w, k, f, ar, kf = [], [], [], 0, set()
    for r in rows:
        if not isinstance(r, dict) or php_int(r.get('id', 0)) <= 0:
            continue
        n, i = name_key(php_str(r.get('name'))), php_int(r['id'])
        if n in wk:
            w.append(i)
            if 'archived' in r and r['archived'] is True:
                ar += 1
        if n in fk:
            f.append(i)
        if n in kk:
            k.append(i)
            kf.add(kk[n])
    print('prods=read prows=%d kitfound=%d wh=%d:%d whp=%s kitp=%s feep=%s fee=%d kits=%d/2 cat=%s'
          % (len(rows), len(kf), len(set(w)), ar, ls_ids(w), ls_ids(k), ls_ids(f), len(set(f)), len(kf), cat))


def pos_int(v):   # UcrmCatalogue::posInt — an int (never a bool), 1 to 999999999
    return type(v) is int and 0 < v <= 999999999


def plain_title(t):   # UcrmCatalogue::plainTitle
    t = re.sub(r'[\x00-\x1F\x7F<>&"]', '', t)
    return php_trim(re.sub(r'\s+', ' ', t))[:60]


def standard_shape_ok(s):   # UcrmCatalogue::standardShape() === ''
    title = s.get('title')
    if not isinstance(title, str) or php_trim(title) == '' or title != plain_title(title):
        return False
    plan = s.get('plan')
    if not isinstance(plan, dict) or not pos_int(plan.get('sp')) or not pos_int(plan.get('p')):
        return False
    hw = s.get('hw')
    if isinstance(hw, dict) and hw == {}:
        hw = []
    if not isinstance(hw, list) or len(hw) > 10:
        return False
    seen = set()
    for h in hw:
        if not isinstance(h, dict) or not pos_int(h.get('p')) or type(h.get('q')) is not int or h['q'] < 1 or h['q'] > 99:
            return False
        if h['p'] in seen:
            return False
        seen.add(h['p'])
    return isinstance(s.get('install'), bool)


def parse_ids(spec):
    m = re.match(r'^w=([0-9]+(?:,[0-9]+)*|-);k=([0-9]+(?:,[0-9]+)*|-);f=([0-9]+(?:,[0-9]+)*|-)\Z', spec)
    if not m:
        raise ValueError('ids')
    return [[] if g == '-' else [int(x) for x in g.split(',')] for g in m.groups()]


def ucat109(db, spec):
    known = spec not in ('', '-')   # '-': no product ids known — kept= and std's three counts are not read (the fw mode's '?')
    w, k, f = parse_ids(spec) if known else ([], [], [])
    w = sorted(set(w))
    c = ro(db)
    recs = []
    present = has(c, 'ucrm_catalogue')
    if present:
        for (data,) in c.execute('SELECT data FROM [ucrm_catalogue] ORDER BY id ASC'):
            try:
                x = json.loads(data)
            except (TypeError, ValueError):
                continue
            if isinstance(x, (dict, list)):
                recs.append(x)
    def in_force(kind):
        return [r for r in recs if isinstance(r, dict) and r.get('kind') == kind and r.get('ended_at_ts') is None]
    force = {kd: len(in_force(kd)) for kd in ('mode', 'install', 'hidden', 'standard')}
    mode = in_force('mode')
    direct = 'none' if not present else ('on' if len(mode) == 1 and mode[0].get('on') is True else 'off')
    hidden = sorted(set(r['product_id'] for r in in_force('hidden') if pos_int(r.get('product_id'))))
    std = {}
    for r in in_force('standard'):
        if standard_shape_ok(r):
            std[php_int(r.get('id', 0))] = r
    sk = sf = sw = 0
    for i in sorted(std):
        hw = std[i].get('hw') or []
        ps = [php_int(h.get('p', 0)) for h in (hw if isinstance(hw, list) else []) if isinstance(h, dict)]
        sk += 1 if set(ps) & set(k) else 0
        sf += 1 if set(ps) & set(f) else 0
        sw += 1 if set(ps) & set(w) else 0
    print('uc=%s records=%d force=%s direct=%s kept=%s std=%s hidden=%s'
          % ('present' if present else 'absent', len(recs), ','.join('%s:%d' % (kd, force[kd]) for kd in ('mode', 'install', 'hidden', 'standard')),
             direct, '%d/%d' % (len(set(w) & set(hidden)), len(w)) if known else '?',
             '%d:%d:%d:%d' % (len(std), sk, sf, sw) if known else '%d:?:?:?' % len(std), ls_ids(hidden)))


def kyc109(db, catp):
    wk, _, _, _ = cat_load(catp)
    c = ro(db)
    if not has(c, 'kyc_devices'):
        print('kyc=absent')
        return
    n = nr = a1 = a2 = 0
    for (data,) in c.execute('SELECT data FROM [kyc_devices]'):
        nr += 1
        try:
            x = json.loads(data)
        except (TypeError, ValueError):
            continue
        if not isinstance(x, dict):
            continue
        t = x['title'] if x.get('title') is not None else (x['name'] if x.get('name') is not None else '')
        if name_key(php_str(t)) not in wk:
            continue
        n += 1
        a1 += 0 if php_falsy(x.get('is_active')) else 1
        a2 += 1 if (x.get('is_active') is None or not php_falsy(x.get('is_active'))) else 0
    print('kyc=%d:%d:%d:%d' % (n, a1, a2, nr))


# the wb mode's statements, as its text stands in the script (MAP-seed §4: copied as text, asserted equal)
WB_SQL = (
    "SELECT COUNT(*) FROM notification_dedup WHERE dedup_key GLOB 'WB[0-9]*' AND sent_at >= datetime('now', '-45 days')",
    "SELECT COUNT(*) FROM notification_dedup WHERE dedup_key GLOB 'WB[0-9]*'",
    "SELECT COALESCE(outcome, 'open') o, COUNT(*) n FROM wa_auto_sends WHERE kind = 'winback' AND claimed_at >= datetime('now', '-60 days') GROUP BY o ORDER BY o",
)


def at_now(sql):   # SQLite's 'now' made the rehearsal clock's, by one asserted substitution (none where none is used)
    n = sql.count("datetime('now', ")
    if n not in (0, 1):
        raise ValueError('now')
    return sql.replace("datetime('now', ", "datetime(?, 'unixepoch', "), n


def wb109(db, now, script):
    """NOW: the rehearsal clock's epoch (fnow104), so that the 45- and 60-day windows are the script's under the clock; '-'
    reads SQLite's own 'now' (the wall clock: now=wall, said)."""
    clock = now not in ('', '-')
    if clock and not re.match(r'^[0-9]{9,11}\Z', now):
        raise ValueError('now')
    sql = '-'
    if script:
        t = open(script, encoding='utf-8', errors='replace').read()
        sql = 'same' if all(s in t for s in WB_SQL) else 'differs'
    c = ro(db)
    out = ['wb=read']
    if has(c, 'notification_dedup'):
        q0, n0 = at_now(WB_SQL[0]) if clock else (WB_SQL[0], 0)
        out += ['table=present', 'claims=%d' % c.execute(q0, (int(now),) * n0 if clock else ()).fetchone()[0], 'claimsall=%d' % c.execute(WB_SQL[1]).fetchone()[0]]
    else:
        out += ['table=absent', 'claims=absent', 'claimsall=absent']
    if has(c, 'wa_auto_sends'):
        q2, n2 = at_now(WB_SQL[2]) if clock else (WB_SQL[2], 0)
        by = c.execute(q2, (int(now),) * n2 if clock else ()).fetchall()
        out += ['ledgertable=present', 'ledgern=%d' % sum(r[1] for r in by), 'ledgerby=%s' % (','.join('%s:%d' % (r[0], r[1]) for r in by) or '-')]
    else:
        out += ['ledgertable=absent', 'ledgern=-', 'ledgerby=-']
    out.append('sql=%s' % sql)
    out.append('now=%s' % ('clock' if clock else 'wall'))
    print(' '.join(out))


KB_KEYS = ('TBC_REGULATORY', 'RULE_NEVER_CALCULATE_TAX', 'FEE_REGULATORY', 'TOTAL_TO_GET_CONNECTED')


def kb_seed(src):   # tools/knowledge_seed.json (or a plugin root holding it): item_key => KnowledgeSeeder's four fields
    path = os.path.join(src, 'tools', 'knowledge_seed.json') if os.path.isdir(src) else src
    d = json.loads(open(path, 'rb').read().decode('utf-8'))
    out = {}
    for it in (d.get('items') or []) if isinstance(d, dict) else []:
        if isinstance(it, dict) and 'item_key' in it:
            k = php_str(it['item_key'])
            out[k] = (php_str(it.get('kind', 'fact')), php_str(it.get('title', k)), php_str(it.get('answer', '')), php_str(it.get('wa_answer', '')))
    return out


def kb109(db, base, pin):
    b = kb_seed(base) if base else None
    p = kb_seed(pin) if pin else None
    c = ro(db)
    if not has(c, 'knowledge_items'):
        print('kb=absent')
        return
    rows = c.execute('SELECT item_key, kind, title, answer, wa_answer, updated_by FROM knowledge_items').fetchall()
    by = {r[0]: r for r in rows}
    out = ['kb=read', 'rows=%d' % len(rows), 'seed=%d' % sum(1 for r in rows if r[5] == 'seed'), 'edited=%d' % sum(1 for r in rows if r[5] != 'seed')]
    for k in KB_KEYS:
        if k not in by:
            out.append('%s=absent' % k)
            continue
        r = by[k]
        live = tuple('' if x is None else str(x) for x in r[1:5])
        who = 'seed' if r[5] == 'seed' else 'edited'
        if b is None or p is None:   # no seed file given: where the row stands is not compared (cmp=-)
            out.append('%s=%s:-' % (k, who))
            continue
        sb, sp = b.get(k) == live, p.get(k) == live
        out.append('%s=%s:%s' % (k, who, 'same-both' if sb and sp else 'same-base' if sb else 'same-pin' if sp else 'other'))
    print(' '.join(out))


INTERIM_SHA = 'bd5a8cbf75be'   # the interim sentence's sha256 prefix (the script's QF_INTERIM_SHA), never the text
TAX = (('kt', 'ai_fact_kit_taxes'), ('fp', 'ai_fact_prices'), ('tl', 'connection_quote_tax_line'))
AMT = re.compile(r'^([^,]*) of UGX ([1-9][0-9]{0,2}(?:,[0-9]{3}){0,3})(,.*)\Z', re.S)


def qw_class(v, fw, old):
    """rb_qw's class (RBQW_PHP's $cls, ported): absent, fw, interim, legacy, fwamt, o9, other — and the amount, kept in
    memory only."""
    if v is None or (isinstance(v, str) and php_trim(v) == ''):
        return 'absent', None
    if not isinstance(v, str):
        return 'other', None
    if v == fw:
        return 'fw', None
    if hashlib.sha256(v.encode('utf-8')).hexdigest()[:12] == INTERIM_SHA:
        return 'interim', None
    if v in old:
        return 'legacy', None
    m = AMT.match(v)
    if m:
        a = int(m.group(2).replace(',', ''))
        if '{:,}'.format(a) == m.group(2):
            if m.group(1) + m.group(3) == fw:
                return 'fwamt', a
            if hashlib.sha256((m.group(1) + m.group(3)).encode('utf-8')).hexdigest()[:12] == INTERIM_SHA:
                return 'o9', a
    return 'other', None


PHP_CONST = re.compile(r"\bconst\s+([A-Z_][A-Z0-9_]*)\s*=\s*")
PHP_STR = re.compile(r"'((?:[^'\\]|\\.)*)'")


def php_unquote(body):   # a single-quoted PHP literal's value: \\ and \' are escapes, every other backslash itself
    return re.sub(r"\\([\\'])", r'\1', body)


def php_consts(path):
    """A class file's constants whose value is a single-quoted literal (joined by . where it is concatenated) or a list
    of them, read from its text — never by running PHP; anything else is left out."""
    t = open(path, 'rb').read().decode('utf-8')
    out = {}
    for m in PHP_CONST.finditer(t):
        i, vals, lst = m.end(), [], False
        if t.startswith('[', i):
            lst, i = True, i + 1
        cur = None
        while True:
            while i < len(t) and t[i] in ' \t\r\n':
                i += 1
            sm = PHP_STR.match(t, i)
            if sm:
                cur = (cur or '') + php_unquote(sm.group(1))
                i = sm.end()
                continue
            if t.startswith('.', i) and cur is not None:
                i += 1
                continue
            if lst and t.startswith(',', i) and cur is not None:
                vals.append(cur)
                cur, i = None, i + 1
                continue
            if lst and t.startswith(']', i):
                if cur is not None:
                    vals.append(cur)
                i += 1
                while i < len(t) and t[i] in ' \t\r\n':
                    i += 1
                if t.startswith(';', i) and vals:
                    out[m.group(1)] = vals
                break
            if not lst and t.startswith(';', i) and cur is not None:
                out[m.group(1)] = cur
            break
    return out


def pin_sentences(src):
    """The pin's own sentences (rb_qw's, RBQW_PHP): Part FW's (KitTaxNote::DEFAULT_NOTE, asserted equal to
    ConnectionQuote::DEFAULT_TAX_LINE) and the recorded earlier forms (KitTaxNote::LEGACY, QuoteTaxLine::LEGACY,
    ConnectionQuote::LEGACY_TAX_LINE), read from the class files of SRC — the pin's plugin root — or from a JSON file
    rh109-read.php's sentences wrote ({"fw": …, "old": […]})."""
    if os.path.isfile(src):
        d = json.loads(open(src, 'rb').read().decode('utf-8'))
        return d['fw'], list(d['old'])
    k = php_consts(os.path.join(src, 'lib', 'KitTaxNote.php'))
    q = php_consts(os.path.join(src, 'lib', 'QuoteTaxLine.php'))
    c = php_consts(os.path.join(src, 'lib', 'ConnectionQuote.php'))
    fw = k.get('DEFAULT_NOTE')
    if not isinstance(fw, str) or fw != c.get('DEFAULT_TAX_LINE'):
        raise ValueError('defaults-differ')
    old = list(k.get('LEGACY') or []) + list(q.get('LEGACY') or []) + [c.get('LEGACY_TAX_LINE')]
    if not all(isinstance(x, str) and x for x in old) or len(old) < 3:
        raise ValueError('legacy')
    return fw, old


def sha16(t):
    return hashlib.sha256(t.encode('utf-8')).hexdigest()[:16]


def sentences109(src):
    """The pin's sentences as this reader reads them, by sha256 prefix only — the same line rh109-read.php's sentences
    prints from the classes themselves: the two readings' control on each other."""
    fw, old = pin_sentences(src)
    q = php_consts(os.path.join(src, 'lib', 'QuoteTaxLine.php')) if os.path.isdir(src) else {}
    print('sentences=read fw=%s text=%s legacy0=%s old=%d:%s'
          % (sha16(fw), sha16(q['TEXT']) if isinstance(q.get('TEXT'), str) else '-',
             sha16(q['LEGACY'][0]) if isinstance(q.get('LEGACY'), list) and q['LEGACY'] else '-', len(old), sha16('\n'.join(old))))


def qw109(kf, db, ref, src):
    fw, old = pin_sentences(src)
    if ref != '-' and not re.match(r'^[1-9][0-9]*\Z', ref):
        raise ValueError('ref')
    k = json.loads(open(kf, 'rb').read().decode('utf-8')) if os.path.isfile(kf) else {}
    c = ro(db)
    r = c.execute('SELECT data FROM kyc_config WHERE id = 0').fetchone() if has(c, 'kyc_config') else None
    srow = json.loads(r[0]) if r else {}
    if not isinstance(k, dict) or not isinstance(srow, dict):
        raise ValueError('settings')
    out, amts, raws, ks = ['qw=read'], [], [], 'same'

    def st_of(cl):
        u = sorted(set(cl))
        return 'other' if 'other' in cl else (u[0] if len(u) == 1 else 'mixed')
    for place, d, sfx in (('k', k, ''), ('s', srow, 's')):
        cl = []
        for short, key in TAX:
            v = d.get(key)
            c1, a = qw_class(v, fw, old)
            cl.append(c1)
            if a is not None:
                amts.append(a)
            raws.append('' if c1 == 'absent' else (v if isinstance(v, str) else '\0' + short))
            out.append('%s%s=%s' % (short, sfx, c1))
        out.append('st%s=%s' % (sfx, st_of(cl)))
    for _, key in TAX:
        if k.get(key) != srow.get(key):
            ks = 'differ'
    out.append('ks=%s' % ks)
    out.append('one=%s' % ('yes' if len(set(raws)) == 1 else 'no'))
    out.append('amt=%s' % ('-' if not amts else ('same' if len(set(amts)) == 1 else 'differ')))
    out.append('ref=%s' % ('-' if ref == '-' or not amts else ('eq' if set(amts) == {int(ref)} else 'ne')))
    print(' '.join(out))


# ── MigrationRunner::stripComments and ::splitStatements, ported (the pin's lib/MigrationRunner.php, unchanged since 3767406) ──
def strip_comments(sql):
    out, i, n, ins = [], 0, len(sql), False
    while i < n:
        c = sql[i]
        if ins:
            out.append(c)
            if c == "'":
                if i + 1 < n and sql[i + 1] == "'":
                    out.append(sql[i + 1])
                    i += 2
                    continue
                ins = False
            i += 1
            continue
        if c == "'":
            ins = True
            out.append(c)
            i += 1
            continue
        if c == '-' and i + 1 < n and sql[i + 1] == '-':
            while i < n and sql[i] != '\n':
                i += 1
            out.append('\n')
            i += 1
            continue
        out.append(c)
        i += 1
    return ''.join(out)


def split_statements(sql):
    sql = strip_comments(sql)
    n, out, buf, ins, depth, i = len(sql), [], '', False, 0, 0
    while i < n:
        c = sql[i]
        if ins:
            buf += c
            if c == "'":
                if i + 1 < n and sql[i + 1] == "'":
                    buf += sql[i + 1]
                    i += 2
                    continue
                ins = False
            i += 1
            continue
        if c == "'":
            ins = True
            buf += c
            i += 1
            continue
        if c in 'bB' and re.match(r'begin\b', sql[i:i + 6], re.I | re.A) and re.search(r'\bcreate\s+trigger\b', buf, re.I | re.A):
            depth += 1
        elif c in 'eE' and depth > 0 and re.match(r'end\b', sql[i:i + 4], re.I | re.A):
            depth -= 1
        if c == ';' and depth == 0:
            t = php_trim(buf)
            if t != '':
                out.append(t)
            buf = ''
            i += 1
            continue
        buf += c
        i += 1
    t = php_trim(buf)
    if t != '':
        out.append(t)
    return out


def mg_objects(c, names):
    q = 'SELECT type, name, tbl_name, sql FROM sqlite_master WHERE name IN (%s)' % ','.join('?' * len(names))
    return {'%s:%s' % (r[0], r[1]): tuple(r) for r in c.execute(q, names).fetchall()}


def mg_col(c):
    return c.execute("SELECT name, type, \"notnull\", dflt_value, pk FROM pragma_table_info('wa_conversations') WHERE name = 'lead_ask_at'").fetchone()


def mg093r(db, r017, r093):
    names = [n for n, _ in OBJ093]
    p = ro(db)
    n = p.execute('SELECT COUNT(*) FROM _migrations WHERE filename = ?', (F093,)).fetchone()[0]
    ck = p.execute('SELECT checksum FROM _migrations WHERE filename = ? ORDER BY id DESC LIMIT 1', (F093,)).fetchone() if n > 0 else None
    at = p.execute('SELECT applied_at FROM _migrations WHERE filename = ? ORDER BY id DESC LIMIT 1', (F093,)).fetchone() if n > 0 else None
    last = p.execute('SELECT filename FROM _migrations ORDER BY id DESC LIMIT 1').fetchone()
    after = p.execute('SELECT COUNT(*) FROM _migrations WHERE filename > ?', (F093,)).fetchone()[0]
    sc = p.execute('SELECT expected, found FROM _schema_checks WHERE migration = ?', (F093,)).fetchone() if has(p, '_schema_checks') else None
    got, gc = mg_objects(p, names), mg_col(p)
    m = sqlite3.connect(':memory:', isolation_level=None)
    for f in (r017, r093):
        for st in split_statements(open(f, 'rb').read().decode('utf-8')):
            m.execute(st)
    want, wc = mg_objects(m, names), mg_col(m)
    objs = 'none' if not got else ('differs' if len(want) != 5 else ('same' if got == want else
                                   ('part' if all(want.get(kx) == v for kx, v in got.items()) else 'differs')))
    cols = 'none' if gc is None else ('same' if wc is not None and tuple(gc) == tuple(wc) else 'differs')
    print('mig093=%d cks=%s sc=%s objects=%d/5 objsql=%s col=%d colsql=%s table=%d last=%s after=%d at=%s'
          % (n, ck[0][:16] if ck else '-', '%d/%d' % (sc[1], sc[0]) if sc else 'missing', len(got), objs, 0 if gc is None else 1, cols,
             1 if has(p, 'wa_price_hi') else 0, last[0] if last and last[0] else '-', after,
             str(at[0]).replace(' ', 'T') if at and at[0] else '-'))


def kv_class(v):   # a setting's value by kind, never the value
    if v is None:
        return 'null'
    if isinstance(v, str) and php_trim(v) == '':
        return 'empty'
    if v is False or v == 0 and type(v) in (int, float) or (isinstance(v, str) and php_trim(v).lower() in ('0', 'false', 'off', 'no')):
        return 'v0'
    if v is True or v == 1 and type(v) in (int, float) or (isinstance(v, str) and php_trim(v).lower() in ('1', 'true', 'on', 'yes')):
        return 'v1'
    return 'set'


def places109(kf, db, pf, df, keys):   # renamed from keys109: rehearse.sh's own shell keys109 prints another form
    places = []
    for name, f in (('k', kf), ('p', pf), ('d', df)):
        if not os.path.exists(f):
            places.append((name, {}))
            continue
        try:
            d = json.loads(open(f, 'rb').read().decode('utf-8'))
            places.append((name, d if isinstance(d, dict) else None))
        except (OSError, ValueError):
            places.append((name, None))
    try:
        c = ro(db)
        r = c.execute('SELECT data FROM kyc_config WHERE id = 0').fetchone() if has(c, 'kyc_config') else None
        sd = 'norow' if r is None else json.loads(r[0])
    except (OSError, ValueError, sqlite3.Error):
        sd = None
    places.insert(1, ('s', sd))
    out = []
    for key in keys:
        cl = []
        for name, d in places:
            if d is None:
                cl.append('%s:unread' % name)
            elif d == 'norow':
                cl.append('%s:norow' % name)
            elif not isinstance(d, dict):
                cl.append('%s:unread' % name)
            else:
                cl.append('%s:%s' % (name, kv_class(d[key]) if key in d else 'absent'))
        out.append('%s=%s' % (key, ','.join(cl)))
    print(' '.join(out))


# cron/followup_scan.php's candidate statement, as its text stands in both 3767406 and the pin (measured: once in each),
# before the exclusions it appends ($holdSql) and its ORDER BY/LIMIT — counted here as COUNT(*), an upper bound
FUSCAN_CORE = ("SELECT c.* FROM wa_conversations c\n"
               "          LEFT JOIN followups f\n"
               "                 ON f.conversation_id = c.id AND f.closed_at IS NULL\n"
               "         WHERE f.id IS NULL\n"
               "           AND c.status = 'active'\n"
               "           AND c.state != 'human_active'\n"
               "           AND c.last_customer_at IS NOT NULL\n"
               "           AND c.last_customer_at <= ?\n"
               "           AND c.last_customer_at >= ?")


def php_float(v):   # PHP 7.4's (float)$v for a JSON-decoded scalar (a string already trimmed by PluginConfig::normalise)
    if isinstance(v, bool):
        return 1.0 if v else 0.0
    if isinstance(v, (int, float)):
        return float(v)
    m = re.match(r'[ \t\n\r\v\f]*([+-]?(?:[0-9]+(?:\.[0-9]*)?|\.[0-9]+)(?:[eE][+-]?[0-9]+)?)', v)   # its leading number, else 0
    return float(m.group(1)) if m else 0.0


def readable_as(path, uid, gid):   # access(R_OK) as UID/GID would find it, by the mode bits (this reader runs as root)
    st = os.stat(path)
    if uid == 0:
        return True
    if st.st_uid == uid:
        return bool(st.st_mode & 0o400)
    if st.st_gid == gid:
        return bool(st.st_mode & 0o040)
    return bool(st.st_mode & 0o004)


def hours_word(h):   # the jobs' hours as every reader of this layer prints them (round 4, one form): a whole number as %d;
    # any other as the shortest decimal that reads back as the same double (repr: what sd109 prints of the seed's JSON number,
    # and rh109-read.php fu's json_encode with serialize_precision -1) — never rounded, so FUMAX109 handed on as MAXAGE is the
    # jobs' own value to the bit. Not finite, 1e9 hours or more, or a form needing an exponent: refused (unread), never printed
    if not (0 < h < 1e9):
        raise ValueError('hours')
    if h == int(h):
        return '%d' % h
    r = repr(h)
    if not re.match(r'^[0-9]+\.[0-9]+\Z', r):
        raise ValueError('hours')
    return r


def fumax(kf, pf, df, root):
    scan = open(os.path.join(root, 'cron', 'followup_scan.php'), encoding='utf-8', errors='replace').read()
    dflt = re.findall(r"\$config\['followup_max_age_hours'\] \?\? ([0-9]+(?:\.[0-9]+)?)\)", scan)
    if len(set(dflt)) != 1:
        raise ValueError('scan')
    own = os.stat(os.path.dirname(os.path.abspath(kf)))   # the data folder's owner: the book's, as the seed and the jobs run
    frm, val, unread = 'default', None, []
    for w, f in (('p', pf), ('d', df), ('k', kf)):
        if not os.path.isfile(f):
            continue
        if not readable_as(f, own.st_uid, own.st_gid):
            unread.append(w)
            continue
        try:
            d = json.loads(open(f, 'rb').read().decode('utf-8'))
        except (OSError, ValueError):
            continue   # PluginConfig::readJsonFile: a file that does not decode is no file
        if isinstance(d, dict) and 'followup_max_age_hours' in d:
            frm, val = w, d['followup_max_age_hours']
    if val is None:
        word = '-'   # the merged value is absent or null: the scan's own default (fuwin reads it from the same text)
    elif isinstance(val, (list, dict)):
        word = 'unusable'
    else:
        h = php_float(php_trim(val) if isinstance(val, str) else val)
        word = hours_word(h) if h > 0 else 'unusable'
    print('fumax=%s from=%s unread=%s scan=%s' % (word, frm, ','.join(unread) or '-', dflt[0]))


def gmstamp(t):   # gmdate('Y-m-d H:i:s', t)
    return time.strftime('%Y-%m-%d %H:%M:%S', time.gmtime(t))


def fuwin(db, now, maxage, root):
    scan = open(os.path.join(root, 'cron', 'followup_scan.php'), encoding='utf-8', errors='replace').read()
    pol = open(os.path.join(root, 'lib', 'FollowUpPolicy.php'), encoding='utf-8', errors='replace').read()
    sql = 'same' if scan.count(FUSCAN_CORE) == 1 else 'differs'
    m = re.findall(r"\$config\['followup_max_age_hours'\] \?\? ([0-9]+(?:\.[0-9]+)?)\)", scan)
    q = re.findall(r'const SCHEDULE = \[1 => ([0-9]+)', pol)
    if len(q) != 1:
        raise ValueError('schedule')
    quiet = int(q[0])
    if maxage in ('', '-'):
        if len(set(m)) != 1:
            raise ValueError('maxage')
        maxh = float(m[0])
    else:
        if not re.match(r'^[0-9]+(?:\.[0-9]+)?\Z', maxage):
            raise ValueError('maxage')
        maxh = float(maxage)
    if not maxh > 0:
        raise ValueError('maxage')
    clock = now not in ('', '-')
    if clock and not re.match(r'^[0-9]{9,11}\Z', now):
        raise ValueError('now')
    t = int(now) if clock else int(time.time())
    not_before = gmstamp(t - int(maxh * 3600))   # (int)($maxAge * 3600), as the scan and staleBefore() compute it
    quiet_since = gmstamp(t - quiet * 3600)
    nowst = gmstamp(t)
    c = ro(db)
    out = ['fuwin=read']
    if has(c, 'wa_conversations'):
        one = lambda q_, a=(): c.execute(q_, a).fetchone()[0]
        out.append('convs=%d' % one('SELECT COUNT(*) FROM wa_conversations WHERE last_customer_at IS NOT NULL'))
        out.append('win=%d' % one('SELECT COUNT(*) FROM wa_conversations WHERE last_customer_at IS NOT NULL AND last_customer_at >= ?', (not_before,)))
        if has(c, 'followups'):
            core = FUSCAN_CORE.replace('SELECT c.* FROM', 'SELECT COUNT(*) FROM', 1)
            assert core != FUSCAN_CORE
            out.append('cand=%d' % one(core, (quiet_since, not_before)))
        else:
            out.append('cand=-')
        out.append('later=%d' % one('SELECT COUNT(*) FROM wa_conversations WHERE last_customer_at IS NOT NULL AND last_customer_at > ? AND last_customer_at >= ?', (quiet_since, not_before)))
    else:
        out += ['convs=absent', 'win=absent', 'cand=absent', 'later=absent']
    if has(c, 'followups'):
        cols = [r[1] for r in c.execute("SELECT * FROM pragma_table_info('followups')")]
        k = " AND COALESCE(f.kind,'enquiry')='enquiry'" if 'kind' in cols else ''
        one = lambda q_, a=(): c.execute(q_, a).fetchone()[0]
        out.append('open=%d' % one('SELECT COUNT(*) FROM followups f WHERE f.closed_at IS NULL' + k))
        out.append('openwin=%d' % one('SELECT COUNT(*) FROM followups f WHERE f.closed_at IS NULL AND f.last_customer_at >= ?' + k, (not_before,)))
        out.append('opendue=%d' % one('SELECT COUNT(*) FROM followups f WHERE f.closed_at IS NULL AND f.due_at IS NOT NULL AND f.due_at <= ? AND f.last_customer_at >= ?' + k, (nowst, not_before)))
        if has(c, 'followup_drafts'):
            out.append('approved=%d' % one("SELECT COUNT(*) FROM followup_drafts d JOIN followups f ON f.id = d.followup_id WHERE d.status = 'approved' AND f.closed_at IS NULL" + k))
            out.append('approvedlive=%d' % one("SELECT COUNT(*) FROM followup_drafts d JOIN followups f ON f.id = d.followup_id JOIN wa_conversations c ON c.id = f.conversation_id"
                                                " WHERE d.status = 'approved' AND f.closed_at IS NULL AND c.last_customer_at IS NOT NULL AND c.last_customer_at >= ?" + k, (not_before,)))
        else:
            out += ['approved=absent', 'approvedlive=absent']
    else:
        out += ['open=absent', 'openwin=absent', 'opendue=absent', 'approved=absent', 'approvedlive=absent']
    out += fuclose(c, root, not_before)
    out.append('max_h=%s quiet_h=%d sql=%s now=%s' % (hours_word(maxh), quiet, sql, 'clock' if clock else 'wall'))
    print(' '.join(out))


def textof(path):   # a code root's file as text, or '' where it cannot be read (its fragments then stand nowhere: differs)
    try:
        return open(path, encoding='utf-8', errors='replace').read()
    except OSError:
        return ''


# round 4 (pre6d, decided): what followup_close would close at NOW, read before master's pass. The jobs' own texts, each
# fragment asserted to stand exactly once in ROOT (3767406 and the pin alike, read from Git): FollowUpService::expireStale's
# query (lib/FollowUpService.php) and its call (cron/followup_close.php: at most 200, on Uganda, staleBefore on time()); the
# loop before it — allOpen(200, 'enquiry') in due_at order, and its cases: the conversation gone (cancelled), the customer
# wrote since (replied), a colleague holds it (human_closed), the attempts spent with nothing armed (exhausted). Its opt-out
# case reads ContactOptOut and is NOT ported here, so closable= is a lower bound of the line's closed=
EXP_FUS = ('SELECT f.id, f.last_customer_at, c.id AS cid FROM followups f LEFT JOIN wa_conversations c ON c.id = f.conversation_id',
           'WHERE f.closed_at IS NULL" . $kind . " AND f.last_customer_at < ?',
           'AND (c.id IS NULL OR c.last_customer_at IS NULL OR c.last_customer_at < ?)',
           'ORDER BY f.last_customer_at, f.id LIMIT ?')
EXP_FCL = ('$svc->expireStale($fcStale, 200, ', 'FollowUpService::staleBefore($config, time())')
CLO_FUS = ('"SELECT * FROM followups WHERE closed_at IS NULL" . $and . " ORDER BY due_at LIMIT ?");',
           "$and = ($kind !== '' && $this->hasKind()) ? \" AND COALESCE(kind,'enquiry') = \" . $this->db->quote($kind) : '';")
CLO_FCL = ("foreach ($svc->allOpen(200, 'enquiry') as $fu) {", 'if ($conv === null) {',
           "$lastCust !== '' && $lastCust > (string)$fu['last_customer_at']", "(string)($conv['state'] ?? '') === 'human_active'",
           "(int)$fu['attempts'] >= (int)$fu['max_attempts'] && empty($fu['due_at'])")


def fuclose(c, root, stale):
    fus = textof(os.path.join(root, 'lib', 'FollowUpService.php'))
    fcl = textof(os.path.join(root, 'cron', 'followup_close.php'))
    exp_ok = all(fus.count(x) == 1 for x in EXP_FUS) and all(fcl.count(x) == 1 for x in EXP_FCL)
    clo_ok = all(fus.count(x) == 1 for x in CLO_FUS) and all(fcl.count(x) == 1 for x in CLO_FCL)
    if not (has(c, 'followups') and has(c, 'wa_conversations')):
        return ['expire=absent', 'expireappr=absent', 'closable=absent']
    one = lambda q_, a=(): c.execute(q_, a).fetchone()[0]
    fcols = [r[1] for r in c.execute("SELECT * FROM pragma_table_info('followups')")]
    ccols = [r[1] for r in c.execute("SELECT * FROM pragma_table_info('wa_conversations')")]
    k = " AND COALESCE(f.kind,'enquiry')='enquiry'" if 'kind' in fcols else ''
    exq = ('SELECT f.id FROM followups f LEFT JOIN wa_conversations c ON c.id = f.conversation_id'
           ' WHERE f.closed_at IS NULL' + k + ' AND f.last_customer_at < ?'
           ' AND (c.id IS NULL OR c.last_customer_at IS NULL OR c.last_customer_at < ?)'
           ' ORDER BY f.last_customer_at, f.id LIMIT 200')
    out = []
    if exp_ok:
        out.append('expire=%d' % one('SELECT COUNT(*) FROM (' + exq + ')', (stale, stale)))
        out.append(('expireappr=%d' % one("SELECT COUNT(*) FROM followup_drafts d WHERE d.status = 'approved' AND d.followup_id IN (" + exq + ')', (stale, stale)))
                   if has(c, 'followup_drafts') else 'expireappr=absent')
    else:
        out += ['expire=differs', 'expireappr=differs']
    if not clo_ok:
        out.append('closable=differs')
    elif not (all(x in fcols for x in ('conversation_id', 'last_customer_at', 'due_at', 'attempts', 'max_attempts'))
              and all(x in ccols for x in ('last_customer_at', 'state'))):
        out.append('closable=absent')
    else:
        kq = " AND COALESCE(kind,'enquiry') = 'enquiry'" if 'kind' in fcols else ''
        out.append('closable=%d' % one('SELECT COUNT(*) FROM (SELECT * FROM followups WHERE closed_at IS NULL' + kq + ' ORDER BY due_at LIMIT 200) f'
                                        ' LEFT JOIN wa_conversations c ON c.id = f.conversation_id'
                                        " WHERE c.id IS NULL"
                                        " OR (COALESCE(c.last_customer_at, '') <> '' AND c.last_customer_at > f.last_customer_at)"
                                        " OR COALESCE(c.state, '') = 'human_active'"
                                        " OR (CAST(f.attempts AS INTEGER) >= CAST(f.max_attempts AS INTEGER)"
                                        " AND (f.due_at IS NULL OR f.due_at = '' OR f.due_at = '0'))"))
    return out


def fusent(db, since, phones):   # F16 option (c)'s reading (round 4): the sends a pass made to the case's own conversations
    if not re.match(r'^[0-9]{9,11}\Z', since):
        raise ValueError('since')
    ph = phones.split(',')
    if not all(re.match(r'^[0-9]{6,15}\Z', p) for p in ph) or len(set(ph)) != len(ph):
        raise ValueError('phones')
    want, at = set(ph), gmstamp(int(since))
    dig = lambda v: re.sub(r'[^0-9]', '', '' if v is None else str(v))
    c = ro(db)
    if not has(c, 'followups'):
        print('fusent=read sends=absent fus=absent'); return
    if has(c, 'followup_sends'):
        n = '%d' % sum(1 for (p,) in c.execute('SELECT f.phone FROM followup_sends s JOIN followups f ON f.id = s.followup_id WHERE s.sent_at >= ?', (at,))
                       if dig(p) in want)
    else:
        n = 'absent'
    m = sum(1 for (p,) in c.execute('SELECT f.phone FROM followups f WHERE f.last_sent_at IS NOT NULL AND f.last_sent_at >= ?', (at,)) if dig(p) in want)
    print('fusent=read sends=%s fus=%d' % (n, m))


def main(argv):
    if len(argv) < 2:
        print('unknown'); return 2
    cmd = argv[1]
    try:
        if cmd == 'verbs109' and len(argv) == 3:
            verbs109(argv[2]); return 0
        if cmd in ('ledger', 'ledgerx') and len(argv) == 3:
            ledger(argv[2], cmd == 'ledgerx'); return 0
        if cmd == 'logmig' and len(argv) == 3:
            logmig(argv[2]); return 0
        if cmd == 'sched' and len(argv) == 3:
            sched(argv[2]); return 0
        if cmd == 'evstat' and len(argv) >= 4:
            evstat(argv[2], argv[3:]); return 0
        if cmd == 'bookdig' and len(argv) == 3:
            bookdig(argv[2]); return 0
        if cmd in ('plans109', 'plans108') and len(argv) == 3:
            plans109(argv[2]); return 0
        if cmd == 'req109' and len(argv) == 4:
            req109(argv[2], argv[3]); return 0
        if cmd == 'blocks109' and len(argv) >= 3:
            blocks109(argv[2:]); return 0
        if cmd == 'prods109' and len(argv) == 4:
            prods109(argv[2], argv[3]); return 0
        if cmd == 'ucat109' and len(argv) == 4:
            ucat109(argv[2], argv[3]); return 0
        if cmd == 'kyc109' and len(argv) == 4:
            kyc109(argv[2], argv[3]); return 0
        if cmd == 'wb109' and len(argv) in (3, 4, 5):   # wb109 DB [NOW|-] [SCRIPT]
            wb109(argv[2], argv[3] if len(argv) >= 4 else '-', argv[4] if len(argv) == 5 else ''); return 0
        if cmd == 'kb109' and len(argv) in (3, 5):     # kb109 DB [BASE PIN]: each a plugin root or its tools/knowledge_seed.json
            kb109(argv[2], argv[3] if len(argv) == 5 else '', argv[4] if len(argv) == 5 else ''); return 0
        if cmd == 'qw109' and len(argv) in (5, 6):   # qw109 KF DB REF [PINROOT|SENTENCES-JSON]: the pin tree beside this file by default
            qw109(argv[2], argv[3], argv[4], argv[5] if len(argv) == 6 else os.path.join(os.path.dirname(os.path.abspath(__file__)), 'pin', 'dishnet-hybrid-sudan')); return 0
        if cmd == 'sentences109' and len(argv) == 3:
            sentences109(argv[2]); return 0
        if cmd == 'mg093r' and len(argv) == 5:
            mg093r(argv[2], argv[3], argv[4]); return 0
        if cmd == 'fuwin' and len(argv) == 6:   # fuwin DB NOW|- MAXAGE|- ROOT
            fuwin(argv[2], argv[3], argv[4], argv[5]); return 0
        if cmd == 'fumax' and len(argv) == 6:   # fumax KF PF DF ROOT
            fumax(argv[2], argv[3], argv[4], argv[5]); return 0
        if cmd == 'fusent' and len(argv) == 5:   # fusent DB SINCE PHONES (round 4)
            fusent(argv[2], argv[3], argv[4]); return 0
        if cmd == 'places109' and len(argv) >= 7:
            places109(argv[2], argv[3], argv[4], argv[5], argv[6:]); return 0
    except Exception as e:   # a reader that could not read says so, and never guesses
        print('unread:%s' % type(e).__name__); return 3
    print('unknown'); return 2


if __name__ == '__main__':
    sys.exit(main(sys.argv))
