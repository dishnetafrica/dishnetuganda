#!/usr/bin/env python3
"""Weakened copies of the QD25 wording scripts: each copy changes one guard, asserted to occur exactly once, and the
rehearsal (run.sh) must fail on it. Usage: python3 -I mutants.py REPO PIN"""
import os, shutil, subprocess, sys, tempfile

REPO, PIN = sys.argv[1], sys.argv[2]
HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(REPO, "scripts")
FILES = ["qf-wording-switch-on.sh", "qf-wording-restore.sh", "qf-wording.php"]
ON, RS, PHP = FILES
M = [
    ("the switch-on accepts the switches not both on", [(ON, '  *)  refuse "the two switches do not both read on', '  *)  say "the two switches do not both read on')]),
    ("the in-PHP switch check reads the file only", [(PHP, "    foreach (QW_SWITCHES as $k) { $vals[] = qw_on($file[$k] ?? null); $vals[] = qw_on($store[$k] ?? null); }",
                                                      "    foreach (QW_SWITCHES as $k) { $vals[] = qw_on($file[$k] ?? null); }"),
                                                     (ON, '  *)  refuse "the two switches do not both read on', '  *)  say "the two switches do not both read on')]),
    ("every never-overwrite guard removed", [(ON, '[ -e "$KEPT" ] && refuse "a kept copy already exists', '[ -e "$KEPT" ] && say "a kept copy already exists'),
                                             (ON, '[ -e "$KEPT" ] && refuse "a kept copy appeared', '[ -e "$KEPT" ] && say "a kept copy appeared'),
                                             (ON, "( umask 077; set -o noclobber; printf", "( umask 077; printf")]),
    ("the switch-on also writes connection_quote_tax_line", [(PHP, "const QW_SAVE = [\n", "const QW_SAVE = [\n    'connection_quote_tax_line' => 'x',\n")]),
    ("the restore keeps the copy's name", [(RS, 'if mv -n "$KEPT" "$DONE"', 'if cp "$KEPT" "$DONE"')]),
    ("the copy's Knowledge Base text reaches the log", [(PHP, "printf(\"  Knowledge Base row %-24s kept: %s\\n\", $rk, !is_array($r) ? 'absent' : sprintf('title %s · answer %s · WhatsApp answer %s', qw_desc($r['title'] ?? null), qw_desc($r['answer'] ?? null), qw_desc($r['wa_answer'] ?? null)));",
                                                         "printf(\"  Knowledge Base row %-24s kept: %s\\n\", $rk, !is_array($r) ? 'absent' : (string)($r['answer'] ?? ''));")]),
    ("the switch-on saves without a typed YES", [(ON, 'if [ "$ANS" != "YES" ]; then', 'if false; then')]),
    ("the restore runs without a typed RESTORE", [(RS, 'if [ "$ANS" != "RESTORE" ]; then', 'if false; then')]),
    ("the restore refuses on 5.18.107", [(RS, 'case "$VER" in 5.18.108|5.18.107) ;;', 'case "$VER" in 5.18.108) ;;')]),
    ("the switch-on accepts any version", [(ON, '[ "$VER" = "$WANT_VERSION" ] || refuse', '[ -n "$VER" ] || refuse')]),
    ("the switch-on runs beside a deploy", [(ON, "if pgrep -f 'deploy-5\\.18\\.[0-9]+\\.sh' >/dev/null 2>&1; then refuse", "if false; then refuse")]),
    ("the restore runs beside a deploy", [(RS, "if pgrep -f 'deploy-5\\.18\\.[0-9]+\\.sh' >/dev/null 2>&1; then refuse", "if false; then refuse")]),
    ("the switch-on writes a root-owned book", [(ON, "0:*) refuse \"the book is root's", "0:*) : \"the book is root's")]),
    ("the switch-on ignores the release's FEE_NOTE", [(ON, '[ "$FEE" = "same" ] || refuse', '[ -n "$FEE" ] || refuse')]),
    ("the switch-on runs with no terminal", [(ON, '[ -r "$TTY_IN" ] && { : < "$TTY_IN" && : >> "$TTY_OUT"; } 2>/dev/null || refuse', ': || refuse')]),
]
caught = 0
for label, edits in M:
    d = tempfile.mkdtemp()
    try:
        for f in FILES:
            shutil.copy(os.path.join(SRC, f), os.path.join(d, f))
        for f, old, new in edits:
            p = os.path.join(d, f); s = open(p, encoding="utf-8").read()
            if s.count(old) != 1:
                sys.exit(f"ANCHOR: {label}: {f}: found {s.count(old)} times: {old[:80]!r}")
            open(p, "w", encoding="utf-8").write(s.replace(old, new))
        r = subprocess.run(["bash", os.path.join(HERE, "run.sh"), REPO, PIN, d], capture_output=True, text=True, timeout=900)
        fails = [l for l in r.stdout.splitlines() if l.startswith("  FAIL ")]
        if r.returncode != 0 and fails:
            caught += 1
            print(f"  caught  {label}: {len(fails)} failing — {fails[0].strip()[5:][:90]}")
        else:
            print(f"  NOT CAUGHT  {label}")
    finally:
        shutil.rmtree(d, ignore_errors=True)
print(f"{caught} of {len(M)} weakened copies caught")
sys.exit(0 if caught == len(M) else 1)
