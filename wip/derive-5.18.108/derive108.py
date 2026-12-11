#!/usr/bin/env python3
# derive108.py — scripts/deploy-5.18.108.sh from scripts/deploy-5.18.107.sh by asserted edits (root docs/77 §QF.15).
# scripts/sales-followup-report.sh and scripts/sales-followup.sh stay as they are (as for 5.18.107): asserted, never
# re-rendered.
# Usage: python3 -I derive108.py REPO RELEASE_REPO PIN_FULL [OUT]
#   REPO          the development work tree (the source is REPO/scripts/deploy-5.18.107.sh, as committed in abf0a25)
#   RELEASE_REPO  a repository holding the release commit PIN_FULL, cut on 5.18.107's release commit (BASE below)
#   PIN_FULL      the release commit, in full: a parameter — if the release suite forces a new commit, re-run with it
# Every pin, count, file list and sha256 is computed from Git (BASE → PIN_FULL), never typed. Every edit asserts its
# anchor, its count, its replacements and its result (d108lib, a copy of d107lib); any failure exits non-zero and
# writes nothing. 5.18.107's edits are not re-run (§QF.15.1): they transformed 5.18.106's text, whose anchors are gone;
# its Git assertions are reused, re-pointed. The parts below keep 5.18.107's names; each one's own header says what it
# does for 5.18.108, and wip/derive-5.18.108/MAP.md is the work list, §QF.15.3's decisions (QD1–QD34) where they differ.
#
# The parts, in the order they run (each a module of this folder with apply(doc, ctx)), §T's sections in brackets:
#   partA   identity [T.2]: the pin, the baseline (bf29cbd, live), PREV2–PREV10 (5.18.97 kept in reach), the three sha256
#           lists — PREV_KEPT = (5.18.106's kept ∪ its pinned) − 5.18.107's delta, PREV_CHANGED and PIN_SHA from Git — the
#           counts, COPY_MARK (cron/followup_send.php, kept), QC-RB1's words and control
#   partB   the carried checks re-asserted from Git [T.2]: master, the signatures, the event processor's two lists and
#           its probe for wa.no_ai_alert, QF_HOOKS, T1, T4, the text pins in files 5.18.107 changes, the reports
#   partMG  migration 092 [T.3]: A0's rule, MG-G1, QF-G2 extended to 092, neg092, NA-G1 and NA-CA1, MG-CA1 and MG-CA2,
#           R7 (db_mig107), LK-CA2's and LK-RB1's _schema_checks rows, the state lines MG_G1, QF_COPY_UNIX, MG_CA2_SEEN
#   partNS  the switches [T.4]: CS-G1, CS-B1 and FE-G1 retired; NS-G1 and NS-B1 (the lk mode's per-place verdicts and
#           their positive control); the lk key list; lk_read on the pin alone
#   partSA  the readings before the deploy [T.5, T.6]: 5.18.106's UJ machinery retired as the one block it is — U1–U4,
#           FE-G1, UJ-CA, UJ-ON, the uj mode, UJ_A and the three keep-list keys only UJ read (U5 is partR's); stage A's
#           notes (SA) and the drain's counts in the state file (BD_A)
#   partME  after the copy [T.6]: ME-CA1 on master's own record and its poll; ME-CA2; NOT YET re-pointed to ME-CA1
#   partL   the masking carried [T.2]: LM's same-file rule for the two changed files
#   partR   the rollback [T.7]: AS-RB1 and its family retired; rb_pre107 and rb107; V1; RB_NOTHING; the put-back's tools
#           reading and its commands
#   partT   the carried texts [T.2]: the texts already stale at 5.18.106, and the files 5.18.107 now changes
#   partH   what the operator reads [T.9]: the header, the options, the summary and its owner steps
#   partZ   the rules asserted over the whole result [T.8]
# Then keep_check K1–K6 over the result, each with weakened copies refused for their own reason alone; folder_check and
# its weakened copies; `bash -n` on the result and both wrappers. Nothing is run: no PHP, no shell beyond `bash -n`.
# DERIVE_PARTS (development only): a comma-separated prefix of PARTS; the result is then written only to OUT, which must
# be given and must not be the committed script's path, and the whole-text checks are not run.
import sys, os, hashlib, subprocess, tempfile, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from d108lib import Doc, git, sha_at, folder_check

BASE_FULL = "771a3c12fd92cf195ed51b480becd8e21b9939ed"   # release/5.18.107, the live release when 5.18.108 is deployed
SRC_COMMIT = "abf0a25"                                   # scripts/deploy-5.18.107.sh as committed
SRC_SHA256 = "8b67f9030f679b06"                          # its sha256 (prefix)
REPORT_PIN = "7835906a0e4af49557f7c0eb994cb9129637ca00"  # scripts/sales-followup-report.sh stays pinned to 5.18.105's commit
PLUGIN = "dishnet-hybrid-sudan"
PARTS = ["partA", "partB", "partMG", "partNS", "partSA", "partME", "partL", "partR", "partDV", "partT", "partH", "partZ"]
HERE = os.path.dirname(os.path.abspath(__file__))

if len(sys.argv) < 4:
    raise SystemExit("usage: derive108.py REPO RELEASE_REPO PIN_FULL [OUT]")
repo, rel, pin = sys.argv[1], sys.argv[2], sys.argv[3]
committed_out = os.path.join(repo, "scripts/deploy-5.18.108.sh")
out = sys.argv[4] if len(sys.argv) > 4 else committed_out
dev_parts = os.environ.get("DERIVE_PARTS", "")
if dev_parts:
    want = dev_parts.split(",")
    if want != PARTS[:len(want)]:
        raise SystemExit(f"DERIVE_PARTS must be a prefix of {PARTS}")
    if len(sys.argv) <= 4 or os.path.abspath(out) == os.path.abspath(committed_out):
        raise SystemExit("DERIVE_PARTS writes only to an OUT given on the command line, never the committed script's path")
    PARTS = want

# ── the pin, refused unless it is what §QF.15.1 says ──
if len(pin) != 40 or any(ch not in "0123456789abcdef" for ch in pin):
    raise SystemExit(f"PIN_FULL must be a full 40-hex commit, got {pin!r}")
if git(rel, "rev-parse", pin).decode().strip() != pin:
    raise SystemExit("the pin does not name itself in RELEASE_REPO")
if git(rel, "rev-parse", BASE_FULL).decode().strip() != BASE_FULL:
    raise SystemExit("RELEASE_REPO does not hold 5.18.107's release commit")
parent = git(rel, "rev-parse", pin + "^").decode().strip()
if parent != BASE_FULL:
    raise SystemExit(f"the pin's parent is {parent}, not 5.18.107's {BASE_FULL}: §QF.15.1 derives only on one commit on 771a3c1")
if len(git(rel, "log", "--format=%P", "-1", pin).decode().split()) != 1:
    raise SystemExit("the pin is a merge commit")
if '"version": "5.18.108"' not in git(rel, "show", f"{pin}:{PLUGIN}/manifest.json").decode():
    raise SystemExit("the pin's manifest.json does not say 5.18.108")
if '"version": "5.18.107"' not in git(rel, "show", f"{BASE_FULL}:{PLUGIN}/manifest.json").decode():
    raise SystemExit("771a3c1's manifest.json does not say 5.18.107")
abbrev = git(rel, "log", "-1", "--format=%h", pin, "--", PLUGIN).decode().strip()
if len(abbrev) != 7 or not pin.startswith(abbrev):
    raise SystemExit(f"the pin's short form, as A0 reads it (git log -1 --format=%h <pin> -- {PLUGIN}), is {abbrev!r}, "
                     "not 7 characters of the pin")
outside = [p for p in git(rel, "diff", "--name-only", BASE_FULL, pin).decode().split("\n") if p and not p.startswith(PLUGIN + "/")]
if outside:
    raise SystemExit(f"the pin touches a path outside {PLUGIN}/ (A7 would refuse it; §QF.15.1: the release carries the "
                     f"plugin tree only; QF-CK1..3 and N-QF13 are root files of the development branch): {outside[:3]}")

src = os.path.join(repo, "scripts/deploy-5.18.107.sh")
src_text = open(src, encoding="utf-8").read()
src_sha = hashlib.sha256(src_text.encode()).hexdigest()
if not src_sha.startswith(SRC_SHA256):
    raise SystemExit(f"the source is not scripts/deploy-5.18.107.sh as committed in {SRC_COMMIT} (sha256 {src_sha[:16]}…)")
if src_text != git(repo, "show", f"{SRC_COMMIT}:scripts/deploy-5.18.107.sh").decode():
    raise SystemExit(f"scripts/deploy-5.18.107.sh differs from the one committed in {SRC_COMMIT}")
doc = Doc(src_text)
ctx = {"repo": rel, "plugin": PLUGIN, "base_full": BASE_FULL, "pin_full": pin, "dev": repo, "src_sha": src_sha,
       "src_text": src_text, "report_pin": REPORT_PIN}
parts_log = []
for name in PARTS:
    mod = __import__(name)
    before = len(doc.log)
    mod.apply(doc, ctx)
    parts_log.append((name, len(doc.log) - before))
    print(f"  {name}: {len(doc.log) - before} edits ({len(doc.log)} so far)")


def bash_n(text, what):
    with tempfile.NamedTemporaryFile("w", suffix=".sh", delete=False, encoding="utf-8") as f:
        f.write(text)
    try:
        r = subprocess.run(["bash", "-n", f.name], capture_output=True)
    finally:
        os.unlink(f.name)
    if r.returncode != 0:
        raise SystemExit(f"BASH -N: {what}: {r.stderr.decode()[:400]}")


def write_out(text):
    tmp = out + ".tmp"
    open(tmp, "w", encoding="utf-8").write(text)
    os.chmod(tmp, 0o755)
    os.replace(tmp, out)


if dev_parts:
    bash_n(doc.t, "the partial result")
    write_out(doc.t)
    print(f"DEVELOPMENT ONLY ({','.join(PARTS)}): wrote {out}: {doc.t.count(chr(10))} lines; the whole-text checks were not run")
    raise SystemExit(0)

import keepcheck108
keepcheck108.run(doc, ctx)

# ── the two wrappers stay as committed (as for 5.18.107): scripts/sales-followup-report.sh is pinned to 7835906 and its
#    seven inputs are unchanged at the pin; scripts/sales-followup.sh is 5.18.104's ──
rw = open(os.path.join(repo, "scripts/sales-followup-report.sh"), encoding="utf-8").read()
if rw != git(repo, "show", "HEAD:scripts/sales-followup-report.sh").decode():
    raise SystemExit("scripts/sales-followup-report.sh is not the committed one — it stays pinned to 7835906")
if f'RELEASE_COMMIT_FULL="{REPORT_PIN}"' not in rw:
    raise SystemExit("scripts/sales-followup-report.sh is not pinned to 7835906")
for f in ["tools/sales_followup_report.php", "lib/QuoteSendEvidence.php", "lib/PhoneNumber.php", "lib/TenantProfile.php",
          "lib/PluginConfig.php", "lib/ConfigVault.php", "lib/ContactOptOut.php"]:
    if sha_at(rel, pin, f"{PLUGIN}/{f}") != sha_at(rel, REPORT_PIN, f"{PLUGIN}/{f}"):
        raise SystemExit(f"REPORT WRAPPER: {f} differs between 7835906 and the pin — the pinned wrapper would no longer hold")
# 5.18.108 (MAP, the driver's "Added"): 5.18.108 is the first release since 5.18.106 to change follow-up code
# (cron/followup_run.php, lib/FollowUpPolicy.php). The pinned wrapper stays valid only while none of its inputs moves:
# none of its seven inputs, nor the three files the report requires besides them, is in Git's 771a3c1 → pin delta.
_dl = {p[len(PLUGIN) + 1:] for p in git(rel, "diff", "--name-only", BASE_FULL, pin).decode().split("\n") if p}
_inputs = ["tools/sales_followup_report.php", "lib/QuoteSendEvidence.php", "lib/PhoneNumber.php", "lib/TenantProfile.php",
           "lib/PluginConfig.php", "lib/ConfigVault.php", "lib/ContactOptOut.php", "lib/UtcClock.php", "lib/HumanTakeover.php",
           "lib/WaSendBudget.php"]
for f in _inputs:
    if subprocess.run(["git", "-C", rel, "cat-file", "-e", f"{BASE_FULL}:{PLUGIN}/{f}"], capture_output=True).returncode != 0:
        raise SystemExit(f"REPORT WRAPPER: {f} does not exist at 771a3c1 — the list of the report's inputs is wrong")
_moved = sorted(set(_inputs) & _dl)
if _moved:
    raise SystemExit(f"REPORT WRAPPER: 5.18.108 changes the report's input(s) {_moved} — the pinned wrapper would no longer hold")
if not ({"cron/followup_run.php", "lib/FollowUpPolicy.php"} <= _dl):
    raise SystemExit("REPORT WRAPPER: the control — 5.18.108's two changed follow-up files are not in the delta read here")
print("  report wrapper: as committed, pinned to 7835906; its seven inputs unchanged at the pin, and none of its ten "
      "inputs in 5.18.108's delta (control: the two changed follow-up files are)")
bash_n(doc.t, "the deploy script")
bash_n(rw, "scripts/sales-followup-report.sh")
fw = open(os.path.join(repo, "scripts/sales-followup.sh"), encoding="utf-8").read()
if fw != git(repo, "show", "HEAD:scripts/sales-followup.sh").decode():
    raise SystemExit("scripts/sales-followup.sh is not the committed one — it stays as it is")
bash_n(fw, "scripts/sales-followup.sh")

# ── the values measured on the release commit (partB's MEASURED; root docs/77 §QF.15.3 QD23): the committed
#    script is written only once each is "measured". An interim build — for the rehearsal, which measures some of them —
#    asks for itself with DERIVE_ALLOW_EXPECTED=1, and says on its last line that it is interim ──
pending = sorted(k for k, (_v, st, _why) in ctx.get("measured", {}).items() if st != "measured")
if pending and os.environ.get("DERIVE_ALLOW_EXPECTED") != "1":
    raise SystemExit("MEASURED: still expected, not measured on the release commit: " + ", ".join(pending)
                     + " — nothing written (DERIVE_ALLOW_EXPECTED=1 writes an interim build, never the one handed over)")
write_out(doc.t)
if pending:
    print("INTERIM BUILD (DERIVE_ALLOW_EXPECTED=1): still expected, not measured: " + ", ".join(pending)
          + " — not the script handed over")
print(f"wrote {out}: {doc.t.count(chr(10))} lines; added {ctx['n_added']}, changed {ctx['n_changed']}, kept {ctx['n_kept']}; "
      f"source sha256 {src_sha[:16]}…, result sha256 {hashlib.sha256(doc.t.encode()).hexdigest()}")
print("parts: " + ", ".join(f"{n} {e}" for n, e in parts_log) + f"; total {len(doc.log)}")
