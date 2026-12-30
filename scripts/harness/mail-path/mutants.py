#!/usr/bin/env python3
"""Weakened copies of scripts/mail-path-readings.sh: each changes one guard, asserted to occur exactly once, and the
rehearsal (run.sh) must fail on it. Usage: python3 -I mutants.py [SCRIPTS_DIR]"""
import os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..")
F = "mail-path-readings.sh"
M = [
    ("e-mail addresses not masked", "         -e 's/[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}/<email>/g' \\\n", ""),
    ("Traefik's environment values printed", "\"$(sed 's/=.*//' \"$TMPD/env\" | tr '\\n' ' ' | cut -c1-300)\"", "\"$(tr '\\n' ' ' < \"$TMPD/env\" | cut -c1-300)\""),
    ("the gate ignores what it found", '    if [ -s "$TMPD/gatehits" ]; then', '    if false; then'),
    ("no static source counted as PASS", '''R3="UNKNOWN"; R3WHY="no static file found''', '''R3="PASS"; R3WHY="no static file found'''),
    ("relay-b's target not compared", '''ps -eo args= 2>/dev/null | grep -E '^socat .*TCP-LISTEN:8092' | grep -qF "TCP:$CIP:8095" && b_ok=yes''', '''b_ok=yes'''),
    ("the credential on an in-container command line", '| curl -sS --max-time 60 -K - -H', '>/dev/null; curl -sS --max-time 60 -u "$STALWART_RECOVERY_ADMIN" -H'),
    ("a write slipped into the reads", '["x:AllowedIp/get",{"ids":null},"a"]', '["x:AllowedIp/set",{"create":{"x":{"address":"172.20.0.1"}}},"a"]'),
    ("public addresses not masked", 'return s if any(a in n for n in LOCAL) else "<public-ip>"', 'return s'),
    ("the SSH address named instead of yes/no", '''("YES" if any(str(r.get("address")).split("/")[0] == sship for r in b) else "no")''', '''sship'''),
]
caught = 0
for label, old, new in M:
    d = tempfile.mkdtemp()
    try:
        s = open(os.path.join(SRC, F), encoding="utf-8").read()
        if s.count(old) != 1:
            print("ANCHOR %s: found %d times" % (label, s.count(old))); sys.exit(2)
        open(os.path.join(d, F), "w", encoding="utf-8").write(s.replace(old, new))
        r = subprocess.run(["bash", os.path.join(HERE, "run.sh"), d], capture_output=True, text=True, timeout=900)
        fails = [l for l in r.stdout.splitlines() if l.startswith("  FAIL")]
        if r.returncode != 0 and fails:
            caught += 1; print("  caught   %s (%d failed, first: %s)" % (label, len(fails), fails[0].strip()[5:][:80]))
        else:
            print("  MISSED   %s" % label)
    finally:
        shutil.rmtree(d, ignore_errors=True)
print("%d of %d weakened copies caught" % (caught, len(M)))
sys.exit(0 if caught == len(M) else 1)
