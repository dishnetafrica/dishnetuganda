#!/usr/bin/env python3
# derive109.py — scripts/deploy-5.18.109.sh from scripts/deploy-5.18.108.sh by asserted edits (root docs/81 §R.6).
# scripts/sales-followup-report.sh and scripts/sales-followup.sh stay as they are (as for 5.18.108): asserted, never
# re-rendered.
# Usage: python3 -I derive109.py REPO RELEASE_REPO PIN_FULL O15_IDS [OUT]
#   REPO          the development work tree (the source is REPO/scripts/deploy-5.18.108.sh, as committed in 309111b)
#   RELEASE_REPO  a repository holding the release commit PIN_FULL, cut on 5.18.108's release commit (BASE below)
#   PIN_FULL      the release commit, in full: a parameter — if the release suite forces a new commit, re-run with it
#   O15_IDS       the two uCRM service-plan ids the owner confirmed for O15 (root docs/81 §R.6.5 RD38: "10,12"), refused
#                 unless two distinct positive whole numbers, neither 2 nor 3 (the Residential plans)
# Every pin, count, file list and sha256 is computed from Git (BASE → PIN_FULL), never typed. Every edit asserts its
# anchor, its count, its replacements and its result (d109lib, a copy of d108lib); any failure exits non-zero and
# writes nothing. 5.18.108's edits are not re-run (§R.6.1): they transformed 5.18.107's text, whose anchors are gone;
# its Git assertions are reused, re-pointed. The parts below keep 5.18.108's names; each one's own header says what it
# does for 5.18.109, and wip/derive-5.18.109/MAP.md is the work list, root docs/81 §R.6.3's and §R.6.5's decisions
# (RD1–RD40) where they differ.
#
# The parts, in the order they run (each a module of this folder with apply(doc, ctx)); root docs/81 §R.6.3's and §R.6.5's
# decisions in brackets; the order is CRITIC.md §3's (partEVU after partSA, partFW after partR); each part's own header
# says what it does:
#   partA   identity: the pin, the baseline (3767406, live), the PREV chain (PREV12 = 5.18.97, RD3), the sha256 lists and
#           their counts (cut 2: 23 from the kept list, 38 from the pinned, 25 in neither; kept 483 — partA's constants,
#           asserted from Git), COPY_MARK kept on workers/AiReplyWorker.php (RD2), QC-RB1's words (the added files'
#           basenames) and control (RD4), and glob_reach: tests/run.sh's glob the one wildcard reaching the added
#           top-level test
#   partB   the carried checks re-asserted from Git: 093 the one added migration (partMG's), master, the event processor's
#           lists, QF_HOOKS, the text pins and the grep sweep, T1, T4, Q-G1/Q-CA1; the values measured on the release
#           commit (MEASURED, measure109.sh)
#   partMG  migration 093 (RD5, RD6, RD27, RD35): 5.18.107's first-apply machinery revived — MIG109_*, mgledger, mg093,
#           neg093, MG-G1, QF-G2, lk_mg_g1, mg_after (MG-CA1's wait, MG-CA2), db_mig109, R7, RB; bad093
#   partNS  Part QF's two switches (RD7) and the lk keep list (RD10)
#   partSA  stage A's readings (RD11): v10, StaffJobsGate, the archived plans and the rows kept for later checks
#   partEVU Parts E, V and U before and after the copy (RD8, RD9, RD13, RD15, RD30, RD33) — new
#   partME  after the copy: ME-CA1 carried, ME-CA2's three (RD18, RVC-11)
#   partL   the masking carried (RD18): LM's same-file rule re-pointed; the new log lines read off Git
#   partR   the rollback (RD19–RD21, RD31, RD39): rb_pre109 and rb109, the tax-text classes, the rollback statement
#   partFW  Part FW and O15 (RD12, RD14, RD15, RD28, RD32, RD34, RD38, RD40) — new
#   partDV  the named display variables (RD22, RD29, RD36, RD37)
#   partT   the carried texts, the texts stale at 5.18.108, the files 5.18.109 changes; PERSONA (RD16), AC-L1 (RD17)
#   partH   what the operator reads (RD22, RD23, RD35's verdict): the header, the options, the summary and the owner's steps
#   partZ   the rules over the whole result, with their weakened copies
# Then keepcheck109's K1–K7 (with K4b and K5b) over the result, each with weakened copies refused for their own reason
# alone; folder_check and its weakened copies; `bash -n` on the result and both wrappers. Nothing is run: no PHP, no shell beyond `bash -n`.
# DERIVE_PARTS (development only): a comma-separated prefix of PARTS; the result is then written only to OUT, which must
# be given and must not be the committed script's path, and the whole-text checks are not run.
import sys, os, hashlib, subprocess, tempfile, re
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from d109lib import Doc, git, sha_at, folder_check

BASE_FULL = "37674067984649cbadd906f8f27d03886e3ce207"   # release/5.18.108, the live release when 5.18.109 is deployed
SRC_COMMIT = "309111b"                                   # scripts/deploy-5.18.108.sh as committed
SRC_SHA256 = "e0851a10aeb3714d332f39ecf548f37b7bd1b3c9ba5d1b06cf57de98f0704da2"   # its sha256, in full
REPORT_PIN = "7835906a0e4af49557f7c0eb994cb9129637ca00"  # scripts/sales-followup-report.sh stays pinned to 5.18.105's commit
PLUGIN = "dishnet-hybrid-sudan"
PARTS = ["partA", "partB", "partMG", "partNS", "partSA", "partEVU", "partME", "partL", "partR", "partFW", "partDV", "partT", "partH", "partZ"]
HERE = os.path.dirname(os.path.abspath(__file__))

if len(sys.argv) < 5:
    raise SystemExit("usage: derive109.py REPO RELEASE_REPO PIN_FULL O15_IDS [OUT]")
repo, rel, pin, o15_arg = sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4]
committed_out = os.path.join(repo, "scripts/deploy-5.18.109.sh")
out = sys.argv[5] if len(sys.argv) > 5 else committed_out
# ── O15's two ids (root docs/81 §R.6.5 RD38): the owner's confirmed plans, printed whole in the owner's step, never a
#    placeholder — two distinct positive whole numbers, neither 2 nor 3 (the two Residential internet plans) ──
_o15 = o15_arg.split(",")
if len(_o15) != 2 or any(not x.isdigit() or x.startswith("0") for x in _o15):
    raise SystemExit(f"O15_IDS must be two positive whole numbers separated by one comma, got {o15_arg!r}")
O15_IDS = [int(x) for x in _o15]
if O15_IDS[0] == O15_IDS[1] or {2, 3} & set(O15_IDS):
    raise SystemExit(f"O15_IDS must be two distinct ids, neither 2 nor 3 (the Residential plans), got {o15_arg!r}")
dev_parts = os.environ.get("DERIVE_PARTS", "")
if dev_parts:
    want = dev_parts.split(",")
    if want != PARTS[:len(want)]:
        raise SystemExit(f"DERIVE_PARTS must be a prefix of {PARTS}")
    if len(sys.argv) <= 5 or os.path.abspath(out) == os.path.abspath(committed_out):
        raise SystemExit("DERIVE_PARTS writes only to an OUT given on the command line, never the committed script's path")
    PARTS = want

# ── the pin, refused unless it is what §QF.15.1 says ──
if len(pin) != 40 or any(ch not in "0123456789abcdef" for ch in pin):
    raise SystemExit(f"PIN_FULL must be a full 40-hex commit, got {pin!r}")
if git(rel, "rev-parse", pin).decode().strip() != pin:
    raise SystemExit("the pin does not name itself in RELEASE_REPO")
if git(rel, "rev-parse", BASE_FULL).decode().strip() != BASE_FULL:
    raise SystemExit("RELEASE_REPO does not hold 5.18.108's release commit")
parent = git(rel, "rev-parse", pin + "^").decode().strip()
if parent != BASE_FULL:
    raise SystemExit(f"the pin's parent is {parent}, not 5.18.108's {BASE_FULL}: §R.6.1 derives only on one commit on 3767406")
if len(git(rel, "log", "--format=%P", "-1", pin).decode().split()) != 1:
    raise SystemExit("the pin is a merge commit")
if '"version": "5.18.109"' not in git(rel, "show", f"{pin}:{PLUGIN}/manifest.json").decode():
    raise SystemExit("the pin's manifest.json does not say 5.18.109")
if '"version": "5.18.108"' not in git(rel, "show", f"{BASE_FULL}:{PLUGIN}/manifest.json").decode():
    raise SystemExit("3767406's manifest.json does not say 5.18.108")
abbrev = git(rel, "log", "-1", "--format=%h", pin, "--", PLUGIN).decode().strip()
if len(abbrev) != 7 or not pin.startswith(abbrev):
    raise SystemExit(f"the pin's short form, as A0 reads it (git log -1 --format=%h <pin> -- {PLUGIN}), is {abbrev!r}, "
                     "not 7 characters of the pin")
outside = [p for p in git(rel, "diff", "--name-only", BASE_FULL, pin).decode().split("\n") if p and not p.startswith(PLUGIN + "/")]
if outside:
    raise SystemExit(f"the pin touches a path outside {PLUGIN}/ (A7 would refuse it; §QF.15.1: the release carries the "
                     f"plugin tree only; QF-CK1..3 and N-QF13 are root files of the development branch): {outside[:3]}")

src = os.path.join(repo, "scripts/deploy-5.18.108.sh")
src_text = open(src, encoding="utf-8").read()
src_sha = hashlib.sha256(src_text.encode()).hexdigest()
if not src_sha.startswith(SRC_SHA256):
    raise SystemExit(f"the source is not scripts/deploy-5.18.108.sh as committed in {SRC_COMMIT} (sha256 {src_sha[:16]}…)")
if src_text != git(repo, "show", f"{SRC_COMMIT}:scripts/deploy-5.18.108.sh").decode():
    raise SystemExit(f"scripts/deploy-5.18.108.sh differs from the one committed in {SRC_COMMIT}")
doc = Doc(src_text)
ctx = {"repo": rel, "plugin": PLUGIN, "base_full": BASE_FULL, "pin_full": pin, "dev": repo, "src_sha": src_sha,
       "src_text": src_text, "report_pin": REPORT_PIN, "o15_ids": O15_IDS}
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

import keepcheck109
keepcheck109.run(doc, ctx)

# ── the two wrappers stay as committed (as for 5.18.108): scripts/sales-followup-report.sh is pinned to 7835906 and its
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
# 5.18.109 (MAP, the driver): 5.18.109, as 5.18.108 did, changes follow-up code
# (cron/followup_run.php, lib/FollowUpPolicy.php). The pinned wrapper stays valid only while none of its inputs moves:
# none of its seven inputs, nor the three files the report requires besides them, is in Git's 3767406 → pin delta.
_dl = {p[len(PLUGIN) + 1:] for p in git(rel, "diff", "--name-only", BASE_FULL, pin).decode().split("\n") if p}
_inputs = ["tools/sales_followup_report.php", "lib/QuoteSendEvidence.php", "lib/PhoneNumber.php", "lib/TenantProfile.php",
           "lib/PluginConfig.php", "lib/ConfigVault.php", "lib/ContactOptOut.php", "lib/UtcClock.php", "lib/HumanTakeover.php",
           "lib/WaSendBudget.php"]
for f in _inputs:
    if subprocess.run(["git", "-C", rel, "cat-file", "-e", f"{BASE_FULL}:{PLUGIN}/{f}"], capture_output=True).returncode != 0:
        raise SystemExit(f"REPORT WRAPPER: {f} does not exist at 3767406 — the list of the report's inputs is wrong")
_moved = sorted(set(_inputs) & _dl)
if _moved:
    raise SystemExit(f"REPORT WRAPPER: 5.18.109 changes the report's input(s) {_moved} — the pinned wrapper would no longer hold")
if not ({"cron/followup_run.php", "lib/FollowUpPolicy.php"} <= _dl):
    raise SystemExit("REPORT WRAPPER: the control — 5.18.109's two changed follow-up files are not in the delta read here")
print("  report wrapper: as committed, pinned to 7835906; its seven inputs unchanged at the pin, and none of its ten "
      "inputs in 5.18.109's delta (control: the two changed follow-up files are)")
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
