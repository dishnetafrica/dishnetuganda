#!/usr/bin/env python3
"""Weakened copies of the relay watcher, its installer and its removal: each changes one guard, asserted to occur
exactly once, and the rehearsal (run.sh) must fail on it. Usage: python3 -I mutants.py [REPO_DIR]"""
import os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..", "..")
FILES = ["dishnet-mail/stalwart-relay-watch.sh", "dishnet-mail/stalwart-relay-watch.service",
         "scripts/mail-relay-watch-install.sh", "scripts/mail-relay-watch-remove.sh"]
WS, UN, IN, RM = FILES
M = [
    ("the watcher restarts while the container is down", WS, '    down) [ "$said" = down ] || echo "stalwart-relay-watch: the container is not running; waiting"; said=down; continue ;;', '    down) said=down ;;'),
    ("the watcher ignores relay-a", WS, '"a=yes b=yes "*)', '"a="*" b=yes "*)'),
    ("the watcher has no gap between restarts", WS, '  if [ $((now - last)) -lt "$MIN_GAP" ]; then said=waiting; continue; fi\n', ''),
    ("the installer goes ahead without YES", IN, 'if [ "$answer" != YES ]; then', 'if false; then'),
    ("the installer restarts the relays", IN, 'systemctl daemon-reload || undo "systemctl daemon-reload failed"', 'systemctl daemon-reload || undo "systemctl daemon-reload failed"; systemctl restart stalwart-relay-a stalwart-relay-b'),
    ("the installer leaves files behind on failure", IN, '  rm -f "${DST_SH:?}" "${DST_UNIT:?}"; systemctl daemon-reload >/dev/null 2>&1\n  say "RESULT: UNDONE', '  say "RESULT: UNDONE'),
    ("the installer overwrites a different watcher", IN, '  refuse "a different stalwart-relay-watch is already installed', '  : "a different stalwart-relay-watch is already installed'),
    ("the removal goes ahead without ROLLBACK", RM, '[ "$answer" = ROLLBACK ] || {', 'true || {'),
    ("the removal keeps no copy", RM, '[ -f "$DST_SH" ] && cp -p "$DST_SH" "$KEPT/stalwart-relay-watch.$ts" && chmod 600 "$KEPT/stalwart-relay-watch.$ts"\n', ''),
]
caught = 0
for label, f, old, new in M:
    d = tempfile.mkdtemp()
    try:
        for x in FILES:
            os.makedirs(os.path.dirname(os.path.join(d, x)), exist_ok=True)
            shutil.copy(os.path.join(REPO, x), os.path.join(d, x))
        p = os.path.join(d, f); s = open(p, encoding="utf-8").read()
        if s.count(old) != 1:
            print("ANCHOR %s: found %d times" % (label, s.count(old))); sys.exit(2)
        open(p, "w", encoding="utf-8").write(s.replace(old, new))
        r = subprocess.run(["bash", os.path.join(HERE, "run.sh"), d], capture_output=True, text=True, timeout=600)
        fails = [l for l in r.stdout.splitlines() if l.startswith("  FAIL")]
        if r.returncode != 0 and fails:
            caught += 1; print("  caught   %s (%d failed, first: %s)" % (label, len(fails), fails[0].strip()[5:][:80]))
        else:
            print("  MISSED   %s" % label)
    finally:
        shutil.rmtree(d, ignore_errors=True)
print("%d of %d weakened copies caught" % (caught, len(M)))
sys.exit(0 if caught == len(M) else 1)
