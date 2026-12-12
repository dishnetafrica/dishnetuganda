#!/usr/bin/env python3
"""Weakened copies of scripts/mail-socat-check.sh: each changes one guard, asserted to occur exactly once, and the
rehearsal (run.sh) must fail on it. Usage: python3 -I mutants.py [SCRIPTS_DIR]"""
import os, shutil, subprocess, sys, tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, "..", "..")
F = "mail-socat-check.sh"
M = [
    ("no masking of password-like arguments", "sed -E 's/((pass(word)?|secret|token|key|auth)[A-Za-z_-]*[=:])[^ ,\"]+/\\1<masked>/Ig'", "cat"),
    ("public addresses named", 'return s if any(a in n for n in LOCAL) else "<public-ip>"', "return s"),
    ("blocked public addresses listed with the private ones", "    if any(net.version == n.version and net.subnet_of(n) for n in LOCAL):", "    if True:"),
    ("a login session counted as coming back", 'REBOOT="NO"; WHY="it was started by hand from a login session', 'REBOOT="YES"; WHY="it was started by hand from a login session'),
    ("a transient unit counted as enabled", "          transient|generated) REBOOT=\"NO\";", "          transient|generated) REBOOT=\"YES\";"),
    ("the container-address target not flagged", 'RECREATE="AT RISK";', 'RECREATE="YES";'),
    ("the blocked list read from the host", 'http://127.0.0.1:8080/jmap\'', 'http://172.17.0.1:8090/jmap\''),
    ("other boot-time places ignored", '  if [ "$REBOOT" != YES ] && [ "$found" = 1 ]; then', '  if false; then'),
    ("the password on curl's command line", '| curl -sS --max-time 60 -K - -H', '>/dev/null; curl -sS --max-time 60 -u "$STALWART_RECOVERY_ADMIN" -H'),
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
