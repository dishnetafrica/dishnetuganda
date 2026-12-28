# Part R — the rollback to 3767406 (5.18.108), for 5.18.109 (root docs/81 §R.6.3 RD19–RD21; §R.6.5 RD27, RD31,
# RD39 and RVS-15; root docs/80 §FW.3.9). Carried from wip/derive-5.18.108/partR.py, whose edits are spent: they
# turned 5.18.107's RB block into 5.18.108's. What is reused is its shape and its Git assertions, re-pointed
# (wip/derive-5.18.109/MAP.md, partR; CRITIC.md §1 RD31, RD39, RVS-15; §2 C11–C13, C16–C18; §4 item 5). Every anchor
# is 5.18.108's own text, or text an earlier part wrote (partMG, partL); 5.18.108's edits are not re-run (§R.6.1).
# The RB block 5.18.108's derivation wrote — from its header to Part V's — is replaced whole:
#   the switches (RD19, RD31): five, in RD19's order — Part QF's two (connection_quote_full_enabled first), then
#   Parts E, V and U's three. rb_kq reads each from its own field of the lk reading (ns= and nsctl= for QF's,
#   partNS's evu= and evuctl= for E, V and U's), rb_at and rb_caps likewise; rb_var is the one place the eight
#   display variables are expanded (partDV assigns them in owner_cmds, carried here byte for byte for partDV to
#   rewrite), rb_show prints one alone. Before the rollback (rb_pre109) each switch read on or unread on LK-RB0 gets
#   its off command through the installed 5.18.109 set_config. After the put-back (rb109) Part QF's get 5.18.108's
#   own off pair — its set_config manages both, so never "cannot turn it off" — and E, V and U's a capitals line and
#   RD8's repair (value 0). pb_para's rule is per key: QF's run on either release's set_config, E, V and U's on the
#   pin's, else the repair.
#   the tax texts (C11, RD19, RD24, RD32, RD39): this part owns the one class reader partFW (FW-G1 a) and partH
#   (RD32) call — RBQW_PHP, rb_qw [REF], rb_qw_word, rb_qw_say, rb_qw_live, rb_qw_note. Classes: absent, fw, fwamt,
#   o9, interim, legacy, other; st= one|mixed|other, one=, amt=, ref= (an amount compared, never printed). A sentence
#   with an amount is found by pattern and round trip, never by a sha256 prefix; the interim sentence (no amount)
#   keeps QF_INTERIM_SHA. Part FW's sentence and the five recorded UCC forms are the pin's own constants, never
#   typed. The derivation proves the reader agrees with scripts/fw-wording.php's fw_kind on every case it plants
#   (Git, development HEAD). No wording restore anywhere (RD39): QF_RESTORE_CMD's three uses go; its assignment is
#   partDV's to retire.
#   the statement (RD20, CC-17, RVS-15): RB_BACK and RB_STAYS, assigned once, printed alone — no command in them —
#   at stage A of --rollback, after RB, in the summary's "what it means" and in its rollback paragraph; each claim
#   asserted from Git at 3767406 and the pin. RD27's 093 clause in RB's last note (S107's 092 clause, revived).
#   retired: rb_pre108, rb108, rb_qw_interim, rb_qf_at, rb_qf_caps; the QF repair pair's uses (RD7); rb_pre108's
#   plans note and every QD30 and §QF.16 text (RD23); QD15's sha-equality of tools/sales_followup.php (now in the
#   delta: its one hunk adds show lines lk_show_lines cannot match, asserted instead).
# Also re-pointed: V1, the typed rollback, RB_NOTHING, the RB section's comments (counts from Git), cih_main's,
# LK_AO_LINE's, lm_rb1's "(RB108)" (C13), --clear-switches and QF's comment, PUTBACK_HAZARD's comment (C17:
# 5.18.108's line split kept), P3B_PIN's, and the summary's comment (C16: from "Then the rollback, last" on; its
# first line stays byte for byte) and rollback paragraph. Not touched: db_judge, R7 and RB's call (C12, partMG's);
# the header, the summary's names lines and QCV1_SAY (partH's, partT's); partDV's QF_RESTORE_CMD block. Product
# names stay out of every text written here (the header's log rule and Z23): the withheld product is "the support
# product Part FW withholds", the fee "the kit's one-time fee".
import hashlib, json, re, subprocess, textwrap
from d109lib import git, sha_at

VERSIONS = ("5.18.108", "5.18.109")                  # the rollback target and the pin's (partA hands them on, asserted)
OLD_HEAD = "# ── 5.18.108: the rollback writes nothing; Part QF's switches off before it, no drain (RB108; "
VN_HEAD = "# ── 5.18.104: Part V's checks — the voice notes (VN) and the acknowledgement (VA)"
RB_FUNCS_108 = {"rb_qw", "rb_qw_say", "rb_qw_interim", "rb_kq", "rb_qf_at", "rb_qf_caps", "owner_cmds", "rb_pre108",
                "rb108", "pb_tool", "pb_word", "pb_para"}
RB_FUNCS_109 = {"rb_qw", "rb_qw_word", "rb_qw_say", "rb_qw_live", "rb_qw_note", "rb_fld", "rb_kq", "rb_at", "rb_caps",
                "rb_pd", "owner_cmds", "rb_var", "rb_show", "rb_pre109", "rb109", "pb_tool", "pb_word", "pb_para"}
QF = ["connection_quote_full_enabled", "quote_fees_enabled"]   # RD19's order: the full switch first
EVU = ["existing_customer_enabled", "winback_ended_enabled", "customer_standing_enabled"]   # Parts E, V and U (RD8)
ORDER = QF + EVU
LOOP5 = "for k in " + " ".join(ORDER) + "; do"
DV_OFF = {"connection_quote_full_enabled": "QF_FULL_OFF_CMD", "quote_fees_enabled": "QF_FEES_OFF_CMD",
          "existing_customer_enabled": "EC_OFF_CMD", "winback_ended_enabled": "WB_OFF_CMD",
          "customer_standing_enabled": "CS_OFF_CMD"}                                  # HANDOFF.md's fixed names
DV_REPAIR = {"existing_customer_enabled": "EC_REPAIR_CMD", "winback_ended_enabled": "WB_REPAIR_CMD",
             "customer_standing_enabled": "CS_REPAIR_CMD"}
NUMRX = "[1-9][0-9]{0,2}(?:,[0-9]{3}){0,3}"   # FW_RE's and FA_RE's amount group (asserted equal, from Git)
INTERIM_SHA = "bd5a8cbf75be"                                 # asserted equal to fw-wording.php's FW_INTERIM_SHA (Git)
V10_SHA = "fb5bf654fb7f"                                     # v10 (RD11), asserted equal to assistant-text-v10.sh's
SAME_BURST = ["lib/BurstMerge.php", "lib/SalesFollowupLadder.php", "lib/PluginConfig.php"]
SAME_YES = ["lib/QuoteYes.php", "lib/PaymentClaim.php", "lib/VoiceAck.php", "lib/UtcClock.php"]
WORKER = "workers/AiReplyWorker.php"
BURST_HEAD = "    // ── 5.18.107 (root docs/76 §W.1): one reply to a burst of typed messages, Uganda only"
YES_FACTS = ["public const QF_YES_HOURS = 72;",
             "$hours = (preg_match('/^\\d+$/', $hrs) && (int)$hrs >= 1 && (int)$hrs <= 168) ? (int)$hrs : self::QF_YES_HOURS;",
             "AND role = 'assistant' AND \" . \\VoiceAck::metaHas('metadata', '\"cq\":')",
             "if ($t < time() - $hours * 3600) return null;"]
UTC_RULE = "preg_match('/(Z|[+-]\\d{2}:?\\d{2}|UTC|GMT)$/i', $s)"
UNMANAGED = "is not one of the settings this tool manages."
CLEAR_PARSE = "$clear    = in_array('--clear', $args, true);"
ORDER_REFUSAL = "Not yet: connection_quote_full_enabled is on. Switch it off first, then this. Nothing was saved."
SAVED_LINE = 'else                 echo "\\n  " . $key . " = " . $new . "\\n";'
LKSHOW = "lk_show_lines() { grep -E '^  (1b agent-cc|[0-9]+ [a-z-]+)[^:]*: (on|off|skipped)|^  the ledger: ' <<<\"$1\"; }"
META = r"([.\\+*?\[^\]$(){}|/])"                             # what a PHP regex literal escapes, its delimiter included
DV_TOP = "# 5.18.108 (root docs/77 §QF.15.3 QD14, QD25; root docs/76 §T.8's rule, carried): the named display variables"
# the reader's own lines, asserted once each in the result: the Python model below (qw_class) is these, line for line
QW_LINES = ["    $fw = KitTaxNote::DEFAULT_NOTE;",
            "    $old = array_merge(KitTaxNote::LEGACY, QuoteTaxLine::LEGACY, [ConnectionQuote::LEGACY_TAX_LINE]);",
            "        if ($v === null || (is_string($v) && trim($v) === '')) return 'absent';",
            "        if ($v === $fw) return 'fw';",
            "        if (substr(hash('sha256', $v), 0, 12) === $sha) return 'interim';",
            "        if (in_array($v, $old, true)) return 'legacy';",
            "        if (preg_match('/^([^,]*) of UGX (" + NUMRX + ")(,.*)\\z/s', $v, $m)) {",
            "            if (number_format($a) === $m[2]) {",
            "                if ($m[1] . $m[3] === $fw) { $n[] = $a; return 'fwamt'; }",
            "                if (substr(hash('sha256', $m[1] . $m[3]), 0, 12) === $sha) { $n[] = $a; return 'o9'; }",
            '  case "$(kv "$1" st)" in fwamt|fw|o9|interim) return 0 ;; esac',
            "rb_fld() { case \"$1\" in existing_customer_enabled|winback_ended_enabled|customer_standing_enabled) printf 'evu' ;; *) printf 'ns' ;; esac; }"]
# the switches keepcheck's K1 guards against a write in code (5.18.108's five and RD29's three): never after a verb
SW8 = QF + ["quoted_no_prices_enabled", "connection_quote_enabled", "ai_burst_merge_enabled"] + EVU
ACT = [re.compile(r"\b(?:set|on|off|skip|erase)\s+[\"']?(" + "|".join(SW8) + r")\b"),
       re.compile(r"--key(?:\s+|=)[\"']?(" + "|".join(SW8) + r")\b")]
WORD = re.compile(r"(?<![A-Za-z0-9_])[A-Z][a-z]{2,}(?![A-Za-z0-9_])")       # partZ's Z23 capitalised word
NUM = re.compile(r"(?<![0-9A-Za-z_])\d{1,3}(?:,\d{3})+(?![0-9])|(?<![0-9A-Za-z_.])\d{4,}(?![0-9A-Za-z_])")


def _cw(text, lead="# "):
    """One comment paragraph from plain words, wrapped to lines of at most 120 characters, each with LEAD."""
    out = textwrap.wrap(" ".join(text.split()), width=120, initial_indent=lead, subsequent_indent=lead,
                        break_long_words=False, break_on_hyphens=False)
    if any(len(l) > 120 for l in out):
        raise SystemExit(f"PART R: a comment line is longer than 120 characters: {out[0][:60]!r}")
    return "\n".join(out) + "\n"


# ── the RB block (bash): __B07__ is 3767406, read from ctx, seven characters as it is ──
HEAD = ("# ── 5.18.109: the rollback writes nothing; the five switches off before it, no drain (RB109; root docs/81 §R.6 RD19) ──\n"
        + _cw("The rollback — --rollback, and V1's automatic one — puts __B07__ (5.18.108) back through do_rollback (git "
              "checkout, the documented deploy, stamp_copy on COPY_MARK, RB_COPY_AT) and writes nothing: no switch tool, no "
              "set_config, no off-hook, no key, at either call site, and nothing blocks it — a reading is said, never a "
              "refusal (root docs/81 §R.6.4). No drain before it: lib/BurstMerge.php and the worker's burst code are "
              "__B07__'s byte for byte at the pin (the derivation asserts it), so K, Q and W.1 — 5.18.108's own switches — "
              "stay as found. What 5.18.109 may leave on, the owner turns off first, each its own command, alone, each with "
              "its own log in $OUT, in RD19's order: Part QF's two switches, connection_quote_full_enabled first — "
              "5.18.108's own set_config manages both, but with them on 5.18.108's quotation would carry the support "
              "product Part FW withholds as a monthly fee again, and a redeploy refuses while one reads on (NS-G1); then "
              "Parts E, V and U's three, which 5.18.108's set_config does not manage, so that once it is installed only "
              "the repair (5.18.109's own set_config from the release commit, value 0; RD31) can turn one off, and a "
              "redeploy refuses while one reads on (EVU-G1). ai_plan_exclude_ids and Part E's four settings stay: 5.18.108 "
              "reads none of them. No wording restore is printed (RD19, RD39): the three tax texts are read by kind, and "
              "Part FW's sentence, with an amount or without, O-9's and the interim sentence are true under 5.18.108's "
              "live block (root docs/80 §FW.3.9; O-PAUSE).")
        + "#   rb_pre109 — before ROLLBACK is typed, read-only, never a refusal (below).\n"
          "#   rb109 — after the put-back, read-only (below); the RB checks it sits among are carried, reworded to __B07__.\n"
          "#   pb_para — before PUTBACK_CMD, wherever a message prints the put-back by hand (below).\n"
        + _cw("RB_BACK and RB_STAYS — the rollback statement (root docs/81 §R.6 RD20, CC-17): what comes back and what "
              "stays, each claim asserted from Git by the derivation; assigned once here and printed alone, with no "
              "command in it, at stage A of --rollback, after RB, in the summary's \"what it means\" and in its rollback "
              "paragraph. No product name, plan name, amount or phone number in it (the header's log rule).", "#   "))

STATEMENT = r'''RB_PRE_SAY=""; RB_PRE_QW=""
RB_BACK="What comes back is $BASELINE_VERSION's, whatever a switch reads: on every Uganda quotation the tax line that names URA and UCC — in the WhatsApp staff summary and the app's quotations — while the uCRM PDF's clause 2 keeps the owner's own sentence, so the two differ; the support product Part FW withholds, a one-time HARDWARE item again in the assistant's lists, in the public price feed (within its 10-minute cache, public_prices_cache.json), in the tools API and in the hardware import, unless the product has been deleted in uCRM; the prompt's TAX rule as it was, which names a regulatory or UCC charge; the follow-up scan reading the assistant's whole replies again, so a thread whose reply names UCC closes its enquiry follow-up as escalated; the plans ai_plan_exclude_ids hides (O15), back in the assistant's plan list, the tools API and the feed; F-AC1's eight balance readers backwards again (root docs/82 §AC.16), both ways round: a customer who owes shown as in credit or clear, and a customer in credit shown as owing, on the staff screens (the collect-payment screen among them), in the assistant's account answers where shopbot_ai_url is unset, and in the tools API's account answer (its owes and in_credit flags swapped back, its balance_state gone); where the older WhatsApp auto-reply answers, a customer who owes told they have a credit and a customer in credit asked to pay and to send 2 to confirm; and a balance uCRM could not give shown as clear, and told to the customer as clear by the older auto-reply, with no hand-over to the accounts team; Parts E and U with no effect, since nothing of $BASELINE_VERSION's reads their switches, settings, lock file or classes; and, after a rollback, the old win-back sends again to customers whose service uCRM shows suspended, whatever the switch says; Part X's list still holds"
RB_STAYS="What stays: 093's table, column, ledger row and file — where 093 is not yet applied, $BASELINE_VERSION's own runner applies it at its next boot (it reads migrations/ by its glob), and nothing reads it; the Knowledge Base rows, as the owner refreshed them; the owner's acts in uCRM, as the owner left them — the template's clause 2, the standard quotation records, the support product kept off the forms — each true under $BASELINE_VERSION; the three tax texts as found, with no restore (O-PAUSE), and the kept copy scripts/fw-wording.sh made; v10 of the settings text, $BASELINE_VERSION's own; K, Q and W.1 as found; the open YES windows, counted before ROLLBACK (rb_pre109); Part QF's two switches, $BASELINE_VERSION's own, which its set_config manages; and Parts E, V and U's three switches, Part E's four settings and ai_plan_exclude_ids, which $BASELINE_VERSION neither reads nor manages — a switch of Parts E, V or U left on blocks every redeploy (EVU-G1) until its repair, which RB109 prints"
'''

QW = (_cw("QF-O12's interim sentence of 11 Dec, which carries no amount: its sha256 prefix (scripts/fw-wording.php's "
          "FW_INTERIM_SHA, from Git; root docs/80 §FW.3.2), never the text — the one 12-hex prefix the tax-text reader "
          "holds: a sentence with an amount is recognised by pattern and round trip, never by a prefix (root docs/81 §R.6 "
          "RD24)")
      + 'QF_INTERIM_SHA="' + INTERIM_SHA + '"   # the interim sentence\'s prefix (above)\n'
      + _cw("RBQW_PHP — the three tax texts and connection_quote_yes_hours as the workers read them, one class per key, "
            "never a value (root docs/81 §R.6 RD12 (a), RD19, RD24, RD32; C11: partFW and partH call it): PINROOT LIVEROOT "
            "DATADIR PREFIX [REF] — the pin's lib/PluginConfig.php (P3B_PIN's copy, from Git), PluginConfig::read over the "
            "LIVE plugin root and data folder (read() writes nothing; the vault where the plugin itself finds it), and the "
            "pin's own sentences, never typed: KitTaxNote::DEFAULT_NOTE (Part FW's sentence, equal to "
            "ConnectionQuote::DEFAULT_TAX_LINE) and KitTaxNote::LEGACY, QuoteTaxLine::LEGACY and "
            "ConnectionQuote::LEGACY_TAX_LINE (the five recorded forms that name UCC). The classes are scripts/fw-wording.php's "
            "kinds, without the amount (the derivation proves the two agree, from Git): absent (unset or blank), fw (Part "
            "FW's sentence), interim (its sha256 prefix is PREFIX), legacy, fwamt and o9 — a sentence with an amount is "
            "found by pattern and round trip: exactly one \" of UGX <n>\" before its first comma, <n> written as its own "
            "number_format, and what is left Part FW's sentence (fwamt) or the interim sentence (o9, O-9's of 19 Dec) — "
            "else other. st= the three's one class, mixed or other; one= whether the three are one text; amt= whether the "
            "amounts they carry are one (same, differ, - for none); ref= whether every amount equals REF where a caller "
            "gives one (eq, ne, -): compared, never printed. The YES window's hours by the worker's own rule (a whole "
            "number 1–168, else 72): yh=, yhs=set|default|default(unusable). \"qw=read …\", or \"qw=unread(<why>)\": a read "
            "that returned no key at all is not a reading. PHP 7.4 syntax.")
      + r'''RBQW_PHP="$(cat <<'PHP'
try {
    [$pin, $live, $data, $sha, $ref] = [(string)($argv[1] ?? ''), (string)($argv[2] ?? ''), (string)($argv[3] ?? ''), (string)($argv[4] ?? ''), (string)($argv[5] ?? '')];
    @ini_set('error_log', '/dev/null');
    if (!preg_match('/^[0-9a-f]{12}$/', $sha)) { echo 'qw=unread(no-prefix)'; exit(0); }
    if (!preg_match('/^([1-9][0-9]*)?$/', $ref)) { echo 'qw=unread(ref)'; exit(0); }
    require_once $pin . '/lib/PluginConfig.php';
    require_once $pin . '/lib/KitTaxNote.php';
    require_once $pin . '/lib/ConnectionQuote.php';
    $fw = KitTaxNote::DEFAULT_NOTE;
    if ($fw !== ConnectionQuote::DEFAULT_TAX_LINE) { echo 'qw=unread(defaults-differ)'; exit(0); }
    $old = array_merge(KitTaxNote::LEGACY, QuoteTaxLine::LEGACY, [ConnectionQuote::LEGACY_TAX_LINE]);
    $c = PluginConfig::read($live, $data);
    if (!is_array($c) || $c === []) { echo 'qw=unread(no-keys)'; exit(0); }
    $n = [];
    $cls = function ($v) use ($fw, $old, $sha, &$n): string {
        if ($v === null || (is_string($v) && trim($v) === '')) return 'absent';
        if (!is_string($v)) return 'other';
        if ($v === $fw) return 'fw';
        if (substr(hash('sha256', $v), 0, 12) === $sha) return 'interim';
        if (in_array($v, $old, true)) return 'legacy';
        if (preg_match('/^([^,]*) of UGX (__NUMRX__)(,.*)\z/s', $v, $m)) {
            $a = (int)str_replace(',', '', $m[2]);
            if (number_format($a) === $m[2]) {
                if ($m[1] . $m[3] === $fw) { $n[] = $a; return 'fwamt'; }
                if (substr(hash('sha256', $m[1] . $m[3]), 0, 12) === $sha) { $n[] = $a; return 'o9'; }
            }
        }
        return 'other';
    };
    $w = []; $raw = [];
    foreach (['kt' => 'ai_fact_kit_taxes', 'fp' => 'ai_fact_prices', 'tl' => 'connection_quote_tax_line'] as $t => $k) {
        $v = $c[$k] ?? null;
        $w[$t] = $cls($v);
        $raw[] = $w[$t] === 'absent' ? '' : (is_string($v) ? $v : "\0" . $t);
    }
    $u = array_values(array_unique($w));
    $st = in_array('other', $w, true) ? 'other' : (count($u) === 1 ? $u[0] : 'mixed');
    $h = is_scalar($c['connection_quote_yes_hours'] ?? null) ? trim((string)$c['connection_quote_yes_hours']) : '';
    $ok = preg_match('/^\d+$/', $h) && (int)$h >= 1 && (int)$h <= 168;
    echo 'qw=read kt=', $w['kt'], ' fp=', $w['fp'], ' tl=', $w['tl'], ' st=', $st,
         ' one=', count(array_unique($raw)) === 1 ? 'yes' : 'no',
         ' amt=', $n === [] ? '-' : (count(array_unique($n)) === 1 ? 'same' : 'differ'),
         ' ref=', ($ref === '' || $n === []) ? '-' : (count(array_unique(array_merge($n, [(int)$ref]))) === 1 ? 'eq' : 'ne'),
         ' yh=', $ok ? (int)$h : 72, ' yhs=', $ok ? 'set' : ($h === '' ? 'default' : 'default(unusable)');
} catch (Throwable $e) { echo 'qw=unread(', get_class($e), ')'; }
PHP
)"
''' + _cw("rb_qw [REF] — RBQW_PHP's line, as the book's owner (read-only): \"qw=read …\" only through a working "
          "reading — the pin's code present (P3B_PIN), the read returned keys — else \"qw=unread(<why>)\". REF, digits "
          "alone, is an amount to compare the texts' amounts with (ref=); never printed")
      + r'''rb_qw() {
  local o
  [ -n "${P3B_PIN:-}" ] || { printf 'qw=unread(the pin is not staged: %s)' "${P3B_WHY:-?}"; return 0; }
  [ -n "${DB_OWNER:-}" ] || { printf 'qw=unread(the owner of plugin.sqlite3 is not known)'; return 0; }
  o="$(docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -d log_errors=0 -d opcache.enable_cli=0 -r "$RBQW_PHP" "$P3B_PIN" "$IN_CONTAINER" "$PDD_IN" "$QF_INTERIM_SHA" "${1:-}" 2>/dev/null </dev/null)"
  case "$o" in
    "qw=read kt="*" fp="*" tl="*" st="*" one="*" amt="*" ref="*" yh="*" yhs="*) printf '%s' "$o" ;;
    *) printf 'qw=unread(%s)' "$(printf '%s' "${o:-no answer}" | sed 's/^qw=unread(\(.*\))$/\1/' | tr -c 'A-Za-z0-9_=:.,()?-' '_' | cut -c1-60)" ;;
  esac
}
''' + _cw("rb_qw_word CLASS — a class as said, never a value; rb_qw_say LINE — the three classes of an rb_qw line, as said")
      + r'''rb_qw_word() { case "$1" in fwamt) printf "Part FW's sentence with an amount" ;; fw) printf "Part FW's sentence" ;; o9) printf "O-9's sentence with an amount" ;; interim) printf 'the interim sentence of 11 Dec' ;; legacy) printf 'an earlier wording that names UCC' ;; absent) printf 'absent' ;; mixed) printf 'not one text' ;; *) printf 'another text' ;; esac; }
rb_qw_say() { printf 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' "$(rb_qw_word "$(kv "$1" kt)")" "$(rb_qw_word "$(kv "$1" fp)")" "$(rb_qw_word "$(kv "$1" tl)")"; }
''' + _cw("rb_qw_live LINE — true where the three tax texts are one text of Part FW's sentence (with an amount or "
          "without), O-9's or the interim sentence: true under 5.18.108's live block too (root docs/81 §R.6 RD19; root "
          "docs/80 §FW.3.2, §FW.3.9)")
      + r'''rb_qw_live() {
  case "$1" in "qw=read "*) ;; *) return 1 ;; esac
  [ "$(kv "$1" one)" = "yes" ] || return 1
  case "$(kv "$1" st)" in fwamt|fw|o9|interim) return 0 ;; esac
  return 1
}
''' + _cw("rb_qw_note WHEN LINE — the tax texts' note, a note in every case and never a command (root docs/81 §R.6 RD19, "
          "RD39): one text that rb_qw_live accepts is true under 5.18.108's live block, nothing to restore (O-PAUSE); "
          "absent falls to 5.18.108's own defaults, which name UCC; a mixed set and any other text are named as found")
      + r'''rb_qw_note() {
  local w="$2" st
  case "$w" in "qw=read "*) ;; *) note "RB109 the three tax texts could not be read $1 (${w#qw=}): reported, never a reason to stop — this script prints no wording command (root docs/81 §R.6 RD19)"; return 0 ;; esac
  st="$(kv "$w" st)"
  if rb_qw_live "$w"; then
    note "RB109 the three tax texts read $(rb_qw_word "$st") as one text $1, as the workers read them: true under $BASELINE_VERSION's live block too — nothing to restore (root docs/81 §R.6 RD19; root docs/80 §FW.3.9)"
  else
    case "$st" in
      absent) note "RB109 the three tax texts are absent $1, as the workers read them: under $BASELINE_VERSION the kit note and the quotation's tax line then read that release's own defaults, which name UCC and put the kit's one-time fee in the kit price — reported as found; this script prints no wording command (root docs/81 §R.6 RD19)" ;;
      mixed) note "RB109 the three tax texts are not one text $1 ($(rb_qw_say "$w")): under either release the assistant may then say two different things about the kit's one-time fee — reported as found; this script prints no wording command (root docs/81 §R.6 RD19)" ;;
      *) note "RB109 the three tax texts read $1: $(rb_qw_say "$w")$( [ "$(kv "$w" one)" = "yes" ] || echo ", not one text") — reported as found; this script prints no wording command (root docs/81 §R.6 RD19)" ;;
    esac
  fi
}
''')

KQ = (_cw("rb_fld KEY — the field of an LK reading that holds KEY's places: evu= for Parts E, V and U's three switches "
          "(the lk mode's, partNS; root docs/81 §R.6 RD8), ns= for Part QF's two; each with its own positive control "
          "(evuctl=, nsctl=)")
      + r'''rb_fld() { case "$1" in existing_customer_enabled|winback_ended_enabled|customer_standing_enabled) printf 'evu' ;; *) printf 'ns' ;; esac; }
''' + _cw("rb_kq LKLINE KEY — \"on\", \"off\" or \"unread\": the switch KEY as NS-G1 (Part QF's two) or EVU-G1 (Parts E, "
          "V and U's three) judges it, on an LK reading (its field's places reading on; that field's positive control "
          "\"ok\"). A reading that is not whole, or a control that did not hold, is \"unread\"; so is one in which any "
          "place could not be read (unread= not \"-\"), since 5.18.108 (root docs/77 §QF.15.3 QD14, QD24); since "
          "5.18.109 each key is read from its own field (root docs/81 §R.6 RD19)")
      + r'''rb_kq() {
  lk_ok "$1" && [ "$(kv "$1" "$(rb_fld "$2")ctl")" = "ok" ] || { printf 'unread'; return 0; }
  case ",$(kv "$1" "$(rb_fld "$2")")," in *",$2:"*) printf 'on'; return 0 ;; esac
  [ "$(kv "$1" unread)" = "-" ] && printf 'off' || printf 'unread'   # 5.18.108: a place not read is never "off"
}
''' + _cw("rb_at LKLINE KEY — the places where KEY reads on, by letter (p, d, k, s joined by +), from its own field; "
          "nothing when it reads off there")
      + r'''rb_at() { local x; x=",$(kv "$1" "$(rb_fld "$2")"),"; x="${x#*,"$2":}"; printf '%s' "${x%%,*}"; }
''' + _cw("rb_caps LKLINE KEY… — the switches among KEY… that do not read off on LKLINE (rb_kq), in capitals: each with "
          "the places it reads on in, or that it could not be read; \"; \" between")
      + r'''rb_caps() {
  local l="$1" k out="" sep=""
  shift
  for k in "$@"; do
    case "$(rb_kq "$l" "$k")" in
      off) continue ;;
      on) out="$out$sep$k READS ON IN $(rb_at "$l" "$k")" ;;
      *) out="$out$sep$k COULD NOT BE READ" ;;
    esac
    sep="; "
  done
  printf '%s' "$out"
}
''' + _cw("rb_pd LKLINE KEY… — true where any of KEY… reads on in p or d on LKLINE: set_config writes k and s only, so "
          "neither its off command nor the repair clears those two (root docs/81 §R.6.5 RVC-4)")
      + r'''rb_pd() { local l="$1" k a=""; shift; for k in "$@"; do a="$a+$(rb_at "$l" "$k")"; done; case "$a+" in *[+]p[+]*|*[+]d[+]*) return 0 ;; esac; return 1; }
''')

VAR = (_cw("rb_var KEY off|repair — the named display variable that turns KEY off, its text alone (the caller prints it "
           "alone on a line of its own; never run by this script, root docs/44 §16.9), the one place the eight are "
           "expanded: off — through the installed set_config (owner_cmds' QF_FULL_OFF_CMD, QF_FEES_OFF_CMD, EC_OFF_CMD, "
           "WB_OFF_CMD and CS_OFF_CMD); repair — Parts E, V and U's alone, 5.18.109's own set_config from the release "
           "commit, value 0 (EC_REPAIR_CMD, WB_REPAIR_CMD, CS_REPAIR_CMD; root docs/81 §R.6.5 RD31). Nothing for any other "
           "pair. It is called only where owner_cmds has assigned them.")
       + r'''rb_var() {
  case "$2:$1" in
    off:connection_quote_full_enabled) printf '%s' "$QF_FULL_OFF_CMD" ;;
    off:quote_fees_enabled) printf '%s' "$QF_FEES_OFF_CMD" ;;
    off:existing_customer_enabled) printf '%s' "$EC_OFF_CMD" ;;
    off:winback_ended_enabled) printf '%s' "$WB_OFF_CMD" ;;
    off:customer_standing_enabled) printf '%s' "$CS_OFF_CMD" ;;
    repair:existing_customer_enabled) printf '%s' "$EC_REPAIR_CMD" ;;
    repair:winback_ended_enabled) printf '%s' "$WB_REPAIR_CMD" ;;
    repair:customer_standing_enabled) printf '%s' "$CS_REPAIR_CMD" ;;
  esac
}
''' + _cw("rb_show KEY off|repair — KEY's command (rb_var), printed alone on its own line with a blank line either side, "
          "never run by this script, then the line set_config prints once it has saved; quote_fees_enabled's adds that "
          "either release's set_config refuses it, with nothing saved, while connection_quote_full_enabled reads on")
       + r'''rb_show() {
  echo
  echo "      $(rb_var "$1" "$2")"   # printed, never run (RB109)
  echo
  note "RB109 it prints the line \"  $1 = 0\" once it has saved; without that line take nothing as saved$( [ "$1" = "quote_fees_enabled" ] && echo " — it is refused, with nothing saved, while connection_quote_full_enabled reads on: run it after that one's command has printed its line")"
}
''')

PRE = (_cw("rb_pre109 — before ROLLBACK is typed (root docs/81 §R.6 RD19; read-only, never a refusal), in order: LK-RB0 "
           "as before — the ladder's keys in the four places under the kept LK key (one of this run's own when the "
           "deploy's key file is not there), the rows rb109 judges \"never fell\" against, and the tool's show and the "
           "settings text on a copy (the pin's code); then 1. the five switches as NS-G1 and EVU-G1 judge them on LK-RB0 "
           "(rb_kq): where one reads on or cannot be read, in capitals, the owner's own commands with 5.18.109's "
           "set_config, in RD19's order — connection_quote_full_enabled, quote_fees_enabled, then existing_customer_enabled, "
           "winback_ended_enabled and customer_standing_enabled, each 0, each alone, a line of text between, each with its "
           "own log in $OUT; the five settings 5.18.109 adds beside them, as found (they stay); 2. the three tax texts by "
           "kind (rb_qw), a note, never a restore (RD19, RD39); 3. the settings text against v10, a plain note — v10 is "
           "5.18.108's own (RD11, RD20); 4. the open YES windows, counts only, with their control (QD29's count, RD20). "
           "The operator is never told to change anything while this script waits at the ROLLBACK prompt: every "
           "alternative is to answer anything but ROLLBACK, run the command alone, then run the rollback again; where none "
           "reads on and one cannot be read, a reading its command does not change, the text adds that ROLLBACK is typed "
           "once each command has been run and has printed its line (review S6), and to send the log file first where p or "
           "d could not be read, or LK-RB0 read none of the places — a reading not whole, or a switch rule whose controls "
           "did not hold (review N5) — each "
           "command printed alone on its own line, never run by this script, never in one block with the rollback "
           "command (root docs/44 §16.9). RB_PRE_SAY carries the five switches into the ROLLBACK prompt; RB_PRE_QW the "
           "texts' reading into the put-back paragraph.")
       + r'''rb_pre109() {
  local o sub="" k q qf="" evu="" on1="" un="" ex w yh yhs
  hdr "B. Before ROLLBACK: the ladder, the switches of Parts QF, E, V and U and the tax texts as they stand (LK-RB0, RB109; read-only — the rollback writes nothing and keeps every switch; root docs/81 §R.6 RD19)"
__LK__''' + _cw("1 — the five switches, as NS-G1 and EVU-G1 judge them on LK-RB0 (rb_kq), in RD19's order: "
                "connection_quote_full_enabled first (either release's set_config refuses quote_fees_enabled off while it "
                "reads on), then quote_fees_enabled, then Parts E, V and U's three", "  # ")
       + r'''  RB_PRE_SAY="the switches as LK-RB0 read them:"
  for k in connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
    q="$(rb_kq "${LK_RB0:-}" "$k")"
    RB_PRE_SAY="$RB_PRE_SAY $k $q,"
    [ "$q" = "off" ] && continue
    [ "$q" = "on" ] && on1=1 || un=1
    case "$k" in connection_quote_full_enabled|quote_fees_enabled) qf=1 ;; *) evu=1 ;; esac
  done
  RB_PRE_SAY="${RB_PRE_SAY%,}; K, Q and W.1 kept as they are"
  if [ -z "$qf$evu" ]; then
    note "RB109 the five switches read off in every place (NS-G1's and EVU-G1's rule, on LK-RB0; their controls held): nothing to turn off before the rollback"
  elif owner_cmds; then
    note "$(rb_caps "${LK_RB0:-}" connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled) (NS-G1'S AND EVU-G1'S RULE, ON LK-RB0). ANSWER ANYTHING BUT ROLLBACK BELOW — NOTHING HAS BEEN CHANGED — TURN EACH OFF NOW WITH $EXPECTED_VERSION'S OWN set_config, IN THE ORDER BELOW, EACH ITS OWN COMMAND, ALONE, EACH WITH ITS OWN LOG IN $OUT, THEN RUN THE ROLLBACK AGAIN (root docs/81 §R.6 RD19):"
    [ -z "$qf" ] || note "RB109 PART QF'S: $BASELINE_VERSION'S OWN set_config MANAGES BOTH, BUT TURN THEM OFF NOW, connection_quote_full_enabled FIRST: WITH THEM ON, $BASELINE_VERSION'S QUOTATION WOULD CARRY THE SUPPORT PRODUCT PART FW WITHHOLDS AS A MONTHLY FEE AGAIN, AND A REDEPLOY REFUSES WHILE ONE READS ON (NS-G1)"
    [ -z "$evu" ] || note "RB109 PARTS E, V AND U'S: ONCE $BASELINE_VERSION'S TOOLS ARE INSTALLED NONE CAN TURN THEM OFF — ITS set_config DOES NOT MANAGE THEM — AND A REDEPLOY REFUSES WHILE ONE READS ON (EVU-G1)"
    if rb_pd "${LK_RB0:-}" connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled; then note "RB109 THE COMMANDS BELOW WRITE k AND s ONLY: WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE — RUNNING THE ROLLBACK AGAIN WILL READ IT ON AGAIN (root docs/81 §R.6.5 RVC-4)"; fi
    for k in connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
      [ "$(rb_kq "${LK_RB0:-}" "$k")" = "off" ] || rb_show "$k" off
    done
    [ -z "$un" ] || [ -n "$on1" ] || note "RB109 NONE OF THE FIVE READS ON, BUT ONE OR MORE COULD NOT BE READ: THIS READING WILL NOT CHANGE ON ITS OWN, WHATEVER THE COMMANDS ABOVE DO. WHERE EACH OF THEM HAS ALREADY BEEN RUN, ON AN EARLIER ATTEMPT, AND HAS PRINTED THE LINE ITS NOTE NAMES, TYPE ROLLBACK BELOW AND SEND THE LOG FILE$( case ",$(lk_ok "${LK_RB0:-}" && [ "$(kv "${LK_RB0:-}" nsctl)|$(kv "${LK_RB0:-}" evuctl)" = "ok|ok" ] && kv "${LK_RB0:-}" unread || echo p,d)," in *,p,*|*,d,*) echo " — BUT HERE p OR d (<plugin>/data/config.json, <data>/config.json) COULD NOT BE READ, AND THE COMMANDS WRITE k AND s ONLY: SEND THE LOG FILE BEFORE TYPING ROLLBACK" ;; esac) (root docs/81 §R.6 RD19)"
  else note "$(rb_caps "${LK_RB0:-}" connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled) (NS-G1'S AND EVU-G1'S RULE, ON LK-RB0): NO COMMAND CAN BE PRINTED — THE OWNER OF plugin.sqlite3 OR THE DATA FOLDER IS NOT KNOWN$( [ -z "$evu" ] || echo "; ONCE $BASELINE_VERSION'S TOOLS ARE INSTALLED NONE CAN TURN PARTS E, V AND U'S OFF") — SEND THE LOG FILE BEFORE THE ROLLBACK"; fi
  ex="$(kv "${LK_RB0:-}" evux)"
  note "RB109 the five settings $EXPECTED_VERSION adds beside the switches — Part E's four and ai_plan_exclude_ids — as LK-RB0 read them, by key and place, never a value: $(case "$ex" in '') echo "not read" ;; -) echo "none set" ;; *) echo "$ex" ;; esac). They stay through the rollback: $BASELINE_VERSION reads none of them, and none blocks a redeploy (root docs/81 §R.6 RD19)"
''' + _cw("2 — the three tax texts, as the workers read them, by kind (RD19, RD24, RD39): a note, never a wording "
          "restore; RB_PRE_QW carries the reading into the put-back paragraph", "  # ")
       + r'''  w="$(rb_qw)"; RB_PRE_QW="$w"
  rb_qw_note "before the rollback" "$w"
__S34__  return 0
}
''')

RBC = _cw("rb109 — RB109 (root docs/81 §R.6 RD21, RD31, RD39), after the put-back, read-only: master as __B07__ has it; "
          "LK-RB1 — the ladder's keys through the pin-only reader, the installed tool's show and the rows as before the "
          "rollback (against LK-RB0, or in V1's automatic rollback, which takes no LK-RB0, the deploy's LK-B1); the five "
          "switches read again — where one reads on or cannot be read, in capitals, the places and its command, each "
          "alone: Part QF's two through the installed set_config, 5.18.108's, which manages both "
          "(connection_quote_full_enabled first), Parts E, V and U's three through the repair (5.18.109's own set_config "
          "from the release commit, value 0, writing the KYC file and the store row together; never a hand edit of one "
          "file); the three tax texts read again by kind, a note (no restore); LM-RB1, 5.18.105's masked lines still in "
          "place; then Part V's, Part O's and Part P's notes. No drain. Reports; never stops.") + \
      _cw("RB_NOTHING — set only by --rollback when the container already served __B07__ as the run began (nothing to roll "
          "back: a completed rollback checked again, or a by-hand put-back checked). That run types no ROLLBACK and puts "
          "nothing back, so it takes no LK-RB0 and LK-RB1 — judged across the put-back, against LK-RB0 — has no before "
          "to compare with. A reading taken by this run itself, moments before the \"after\" one, would bracket no "
          "rollback, and an ok over it would claim a kept switch nobody observed. So rb109 says plainly that the three "
          "comparisons (the keys, the tool's show, the rows) are not judged, with the ladder as it reads now for the "
          "record; master, the five switches, the tax texts and LM-RB1 are absolute and run as on every path. No "
          "rollback writes anything (root docs/81 §R.6.4).")

RB109_SW = (_cw("the five switches after the put-back (root docs/81 §R.6.5 RD31): NS-G1's and EVU-G1's rule on a fresh "
                "reading — a note, never a FAIL; where one reads on or cannot be read, in capitals, the places and its "
                "command, each alone: Part QF's two through 5.18.108's own set_config, which manages both, "
                "connection_quote_full_enabled first — never \"cannot turn it off\"; Parts E, V and U's three through RD8's "
                "repair, value 0, since 5.18.108's set_config manages none of them", "  # ")
            + r'''  o="$(lk_read)"
  for k in connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
    [ "$(rb_kq "$o" "$k")" = "off" ] && continue
    case "$k" in connection_quote_full_enabled|quote_fees_enabled) qf=1 ;; *) evu=1 ;; esac
  done
  if [ -z "$qf$evu" ]; then
    note "RB109 the five switches read off in every place after the rollback (NS-G1's and EVU-G1's rule, their controls held): nothing is left on, and a later --redeploy is not refused for them"
  else
    note "$(rb_caps "$o" connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled) AFTER THE ROLLBACK (NS-G1'S AND EVU-G1'S RULE; p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s THE STORE ROW): A REDEPLOY OF $EXPECTED_VERSION REFUSES WHILE ONE READS ON. EACH COMMAND BELOW ITS OWN, ALONE, EACH WITH ITS OWN LOG IN $OUT, IN THIS ORDER (root docs/81 §R.6.5 RD31):"
    [ -z "$qf" ] || note "RB109 PART QF'S: $BASELINE_VERSION'S OWN set_config, NOW INSTALLED, MANAGES BOTH — TURN THEM OFF WITH IT, connection_quote_full_enabled FIRST"
    [ -z "$evu" ] || note "RB109 PARTS E, V AND U'S: $BASELINE_VERSION'S set_config CANNOT TURN THEM OFF — IT IS NOT ONE OF THE SETTINGS THAT TOOL MANAGES. THE REPAIR IS $EXPECTED_VERSION'S OWN set_config, FROM THE RELEASE COMMIT, AGAINST THE DATA FOLDER, VALUE 0: IT WRITES THE KYC FILE AND THE STORE ROW TOGETHER. NEVER A HAND EDIT OF ONE FILE — THE STORE ROW WOULD STAY ON"
    if rb_pd "$o" connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled; then note "RB109 THE COMMANDS BELOW WRITE k AND s ONLY: WHERE A SWITCH READS ON IN p OR d AS WELL, SEND THE LOG FILE BEFORE ANYTHING ELSE — THIS SCRIPT NEVER WRITES EITHER"; fi
    if owner_cmds; then
      for k in connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
        [ "$(rb_kq "$o" "$k")" = "off" ] && continue
        case "$k" in connection_quote_full_enabled|quote_fees_enabled) rb_show "$k" off ;; *) rb_show "$k" repair ;; esac
      done
      note "RB109 then $( [ "$MODE" = "rollback" ] && echo "after the quarantine's own --check (next, at the end of this log), the deploy's --check, with --redeploy, reads NS-G1 and EVU-G1 at its stage A and changes nothing — it stops before the backup and asks no question; the --redeploy printed there deploys, and only once the cause of the rollback is understood —" || echo "send this log file first: this automatic rollback prints no further command, and a later --redeploy reads NS-G1 and EVU-G1 at its stage A before it asks you to type NOTAGGED or LISTED (FW-G1 e) and then DEPLOY —") and send every log"
    else note "RB109 NO COMMAND CAN BE PRINTED: THE OWNER OF plugin.sqlite3 OR THE DATA FOLDER IS NOT KNOWN — send the log file"; fi
  fi
''' + _cw("the three tax texts after the put-back (root docs/81 §R.6.5 RD39): read again by kind, a note — no wording "
          "restore, read-only, never a value", "  # ")
            + '  rb_qw_note "after the rollback" "$(rb_qw)"\n')

PB = (_cw("pb_tool REL — the installed REL, by sha256 on the host, against the pin's (PIN_SHA256S) and __B07__'s "
          "(PREV_CHANGED_SHA256S, Q-G1's constants): \"pin\", \"base\", \"neither\" (an edit by hand) or \"unread\" ($DEST "
          "or the file missing, or not hashable). Since 5.18.108 it reads tools/set_config.php alone, the one file that "
          "decides the commands the put-back paragraph prints; since 5.18.109 they are decided per key (root docs/81 "
          "§R.6.5 RD31): Part QF's two run on either release's, Parts E, V and U's on the pin's alone. The other tools "
          "files 5.18.109 changes decide no printed command. No pin and no docker exec.")
      + "__PBT__"
      + _cw("pb_para pre|deploy|rb|v1|sum — the put-back paragraph (root docs/81 §R.6 RD19, RD31, RD39), before "
            "PUTBACK_CMD wherever a message prints it: the tools reading made now (tools/set_config.php); the five "
            "switches, in RD19's order, where the run's latest LK reading reads one on or cannot read it, each its own "
            "command, alone, by RD31's rule per key — Part QF's two through the installed set_config, which manages both "
            "on either release (connection_quote_full_enabled first; \"may be refused\" on neither); Parts E, V and U's "
            "three through it where it is the pin's, else their repair (5.18.109's own set_config from the release "
            "commit, value 0); the three tax texts by kind where rb_pre109 read them, and no wording restore; then the "
            "site's own sentence. Text only, starting with a blank line: a stop message carries it, the summary prints "
            "it. It reads nothing under the run's folder and runs no docker exec: it runs in $( … ).")
      + r'''pb_para() {
  local s ref k q kq how
  s="$(pb_tool tools/set_config.php)"
  printf '\n\n  BEFORE ANY PUT-BACK BY HAND (IT WRITES NOTHING): the switches off where one reads on, in this order — Part QF'"'"'s two, connection_quote_full_enabled first, then Parts E, V and U'"'"'s three — each its own command, alone, each with its own log in %s (root docs/81 §R.6 RD19, RD31). tools/set_config.php installed now, by sha256 on the host against the pin'"'"'s and %s'"'"'s: %s.' "$OUT" "${BASELINE_COMMIT:0:7}" "$(pb_word "$s")"
  ref="${LK_AO_LINE:-${LK_RB0:-${LK_B1:-${LK_G1:-}}}}"
  for k in connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
    q="$(rb_kq "$ref" "$k")"
    [ "$q" = "off" ] && continue
    kq="$( [ "$q" = "on" ] && echo "reads on" || echo "cannot be read")"
    if ! owner_cmds; then printf '\n  %s %s: no command can be printed — the owner of plugin.sqlite3 or the data folder is not known.' "$k" "$kq"; continue; fi
    how="off"
    case "$k:$s" in
      connection_quote_full_enabled:pin|connection_quote_full_enabled:base|quote_fees_enabled:pin|quote_fees_enabled:base)
        printf '\n  %s %s (the run'"'"'s latest reading of the keys): its own command, alone, with its own log — it runs on either release'"'"'s set_config:' "$k" "$kq" ;;
      connection_quote_full_enabled:*|quote_fees_enabled:*)
        printf '\n  %s %s (the run'"'"'s latest reading of the keys): its own command, alone, with its own log — it may be refused, the installed set_config being neither release'"'"'s; a refusal changes nothing and saves nothing, so then send the log file:' "$k" "$kq" ;;
      *:pin)
        printf '\n  %s %s (the run'"'"'s latest reading of the keys): its own command, alone, with its own log — it runs on the installed set_config, %s'"'"'s, and is to run before the put-back, since %s'"'"'s refuses it (unmanaged):' "$k" "$kq" "$EXPECTED_VERSION" "$BASELINE_VERSION" ;;
      *)
        how="repair"
        printf '\n  %s %s (the run'"'"'s latest reading of the keys): the installed set_config %s, so the repair, %s'"'"'s own set_config from the release commit, against the data folder, value 0 — it writes the KYC file and the store row together; never a hand edit of one file — its own command, alone, with its own log:' "$k" "$kq" "$( [ "$s" = "base" ] && echo "refuses it (unmanaged)" || echo "may refuse it")" "$EXPECTED_VERSION" ;;
    esac
    printf '\n      %s' "$(rb_var "$k" "$how")"
    printf '\n  It prints the line "  %s = 0" once it has saved; without that line take nothing as saved.' "$k"
    [ "$k" = "quote_fees_enabled" ] && printf ' It is refused, with nothing saved, while connection_quote_full_enabled reads on.'
  done
  if rb_qw_live "${RB_PRE_QW:-}"; then printf '\n  The three tax texts read %s as one text (rb_pre109): true under %s'"'"'s live block — nothing to restore.' "$(rb_qw_word "$(kv "$RB_PRE_QW" st)")" "$BASELINE_VERSION"
  else printf '\n  No wording restore is printed (root docs/81 §R.6 RD19, RD39): Part FW'"'"'s sentence, with an amount or without, O-9'"'"'s and the interim sentence are true under %s'"'"'s live block too%s.' "$BASELINE_VERSION" "$(case "${RB_PRE_QW:-}" in "qw=read "*) printf '; rb_pre109 read the three tax texts as %s, reported as found' "$(rb_qw_say "$RB_PRE_QW")" ;; esac)"; fi
  case "$1" in
    pre) printf ' (Stage A refused before the pin was staged: the keys were not read, so the five switches'"'"' lines print.)' ;;
    deploy|v1) printf ' NS-G1 and NS-B1 read quote_fees_enabled and connection_quote_full_enabled off before the copy, and EVU-G1 and EVU-B1 Parts E, V and U'"'"'s three switches (K, Q and W.1 are kept as found), so nothing here needs repair unless a switch was changed during the run, which the header forbids.' ;;
    rb) printf ' rb_pre109 printed the off commands before ROLLBACK; where a switch of Parts E, V or U was left on and %s'"'"'s tools are now installed, the repair — %s'"'"'s own set_config from the release commit, printed above — is the route that remains; Part QF'"'"'s two are %s'"'"'s own, turned off with its set_config.' "$BASELINE_VERSION" "$EXPECTED_VERSION" "$BASELINE_VERSION" ;;
  esac
}
''')

# ── the four texts that carry the statement, and the summary's rollback paragraph ──
MODE_NOTE = ("  note \"after the rollback the code is $BASELINE_VERSION's again where $EXPECTED_VERSION changed it, and "
    "5.18.105's masked lines stay masked under it (LM-RB1). The rollback writes nothing and keeps every switch as it is — "
    "no switch tool, no set_config, no off-hook; the steps of the sales follow-up that are on keep running (LK-RB0 below, "
    "LK-RB1 after), and K, Q and W.1 stay as found, $BASELINE_VERSION's own: nothing to drain (W.1's burst code is the "
    "same in both releases). $RB_BACK. $RB_STAYS — rb_pre109 below prints in capitals the command for each switch that "
    "reads on, before ROLLBACK is typed, and RB109 reads them again after it (root docs/81 §R.6 RD19–RD21). The uCRM "
    "catalogue's settings and switch stay as an admin left them. A web-direct application is handled by "
    "$BASELINE_VERSION exactly as $EXPECTED_VERSION handles it, so the rollback adds none to quote in uCRM by hand (QC-RB2 "
    "counts them, for the record). Quotes already made in uCRM are not changed. The quotation summary's sign-off, the "
    "card's owner lists and every number, the quoting organization, the Cashbook, cash in hand and ECO Bank stay exactly "
    "as they are. A later deploy of $EXPECTED_VERSION goes with --redeploy. 5.18.95's security fixes stay; 5.18.94's "
    "documents too; master keeps 5.18.92's lock, main.php 5.18.93's change and the retry job 5.18.91's gate\"")
RB_LAST = ("note \"RB the code is $BASELINE_VERSION's again where $EXPECTED_VERSION changed it, and nothing else moved: the "
    "rollback ran no switch tool, no set_config and no off-hook, removed no migration and wrote no key (root docs/81 "
    "§R.6.4; where $MIG109_LAST was absent at this rollback's stage A, the first boot after the put-back applies it — "
    "$BASELINE_COMMIT's runner reads migrations/ by its glob — and RB's database line above judges exactly that) — every "
    "step of the sales follow-up keeps running as its switch says, K, Q and W.1 stay as found, $BASELINE_VERSION's own, "
    "and 5.18.105's masked log lines stay masked (LM-RB1). Every close $EXPECTED_VERSION made stays (nothing reopens "
    "one), and so does every hand-over it sent. $ADDED_LEFT of the $N_ADDED files $EXPECTED_VERSION adds — its three "
    "classes, $MIG109_LAST and its tests — are on disk (deploy-hybrid.sh never deletes; counted above), named by nothing "
    "$BASELINE_COMMIT tracks (QC-RB1). $RB_BACK. $RB_STAYS (RB109 above says in capitals where a switch reads on, with "
    "its command). ECO Bank, the uCRM catalogue's settings, the channel registry and every number's owner stay as they "
    "were (RB above). A14 of any later deploy needs the quarantine's --check begun after this rollback's copy "
    "(RB_COPY_AT), and a later deploy of $EXPECTED_VERSION goes with --redeploy, which NS-G1 refuses while a Part QF "
    "switch reads on, and EVU-G1 while one of Parts E, V and U's does\"")
MEANS_OLD = ("the steps that were on keep running, and K, Q and W.1 stay as the owner left them, $BASELINE_VERSION's own; "
    "5.18.105's masked lines stay masked (LM-RB1); every close $EXPECTED_VERSION made stays (nothing reopens one), and so "
    "does every hand-over it sent; Part QF's two switches and three settings stay, inert under $BASELINE_VERSION, whose "
    "set_config manages none of them (RB108 above says in capitals where a switch reads on, with the repair); the three "
    "classes $EXPECTED_VERSION adds stay on disk, required by no $BASELINE_VERSION file. What comes back is "
    "$BASELINE_VERSION's — most of it already with Part QF's switches off: its quotation without the fee lines or Reply YES, "
    "the fee products under HARDWARE as one-time, no YES or payment hand-over, the follow-up scan reading the assistant's "
    "whole replies — and, the one change of the copy with no switch, on Uganda the plans uCRM marks archived back in the "
    "assistant's plan list and, up to 10 minutes later (public_prices_cache.json), the public price feed: after root "
    "docs/77 §QF.16 step 2, the renamed old plans beside the new ones, whose remedy is step 2's undo (QD30).")
MEANS_NEW = ("the steps that were on keep running, and K, Q and W.1 stay as the owner left them, $BASELINE_VERSION's own; "
    "5.18.105's masked lines stay masked (LM-RB1); every close $EXPECTED_VERSION made stays (nothing reopens one), and so "
    "does every hand-over it sent; the three classes $EXPECTED_VERSION adds stay on disk, required by no $BASELINE_VERSION "
    "file. $RB_BACK. $RB_STAYS (RB109 above says in capitals where a switch reads on, with its command).")
SUM_START = '  echo "  Only if it is ever needed. A fault in Part QF after the switch-on — the quotation block, the fees or the YES"\n'
SUM_END = '  echo "      $PUTBACK_CMD"\n'
SUM_NEW = r'''  echo "  Only if it is ever needed. A fault in Part QF after its switch-on — the quotation block, the fees or the YES check"
  echo "  — is remedied by connection_quote_full_enabled 0 alone, never by a rollback first (root docs/80 §FW.3.10): every"
  echo "  connection quotation then goes to a colleague, and the FEES list and the staff summary's monthly split stay right;"
  echo "  the daily fee-refusal alert then blames the fee products, which for a switch-off by hand is the wrong reason. For"
  echo "  a longer pause both go off, connection_quote_full_enabled first: the live block comes back, its totals without the"
  echo "  kit's one-time fee, under Part FW's sentence, which says that fee is paid on top. Neither needs the wording put back."
  echo
  echo "  What a rollback to $BASELINE_VERSION ($BASELINE_COMMIT) changes, before you choose one (root docs/81 §R.6 RD20):"
  echo "  $RB_BACK."
  echo "  $RB_STAYS."
  echo
  echo "  The rollback, never pasted together with any other command (root docs/44 §16.9). First the switches off, in this"
  echo "  order — Part QF's two, connection_quote_full_enabled first (the command that is also the remedy above), then Parts"
  echo "  E, V and U's three — each its own command, alone, each with its own log in $OUT (root docs/81 §R.6 RD19):"
  rbref="${LK_AO_LINE:-${LK_B1:-${LK_G1:-}}}"; rbn=""
  for rbk in connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
    [ "$(rb_kq "$rbref" "$rbk")" = "off" ] || rbn="$rbn, $rbk"
  done
  if [ -z "$rbn" ]; then
    echo "  all five read off in every place by the run's latest reading of the keys — nothing to switch off now."
  elif owner_cmds; then
    for rbk in connection_quote_full_enabled quote_fees_enabled existing_customer_enabled winback_ended_enabled customer_standing_enabled; do
      rbq="$(rb_kq "$rbref" "$rbk")"
      [ "$rbq" = "off" ] && continue
      echo "  $rbk $( [ "$rbq" = "on" ] && echo "reads on" || echo "could not be read") by the run's latest reading of the keys (a switch already off, set to 0 again, stays"
      echo "  off). It prints the line \"  $rbk = 0\" once it has saved$( [ "$rbk" = "quote_fees_enabled" ] && echo ", and is refused, with nothing saved, while connection_quote_full_enabled reads on"):"
      echo "      $(rb_var "$rbk" off)"
    done
  else
    echo "  ${rbn#, } not read off: no command is printed — the owner of plugin.sqlite3 (DB_OWNER) or the data folder is not"
    echo "  known; a settings write runs as that user, never as root."
  fi
  echo "  Then $BASELINE_VERSION ($BASELINE_COMMIT) back — it asks you to type ROLLBACK before it changes anything. Before you"
  echo "  type it, it reads the five switches, the three tax texts by kind (never a value), the settings text and the open"
  echo "  YES windows (rb_pre109), and says in capitals what to run first; it is never refused for it. It writes nothing and"
  echo "  keeps every switch as it is — K, Q and W.1 among them, $BASELINE_VERSION's own; W.1's burst code is the same in"
  echo "  both releases, so nothing is drained. Then $BASELINE_VERSION is put back and checked (RB109: LK-RB1, the five"
  echo "  switches again — in capitals where one reads on, Part QF's with $BASELINE_VERSION's own set_config, Parts E, V and"
  echo "  U's with the repair — the three tax texts again by kind, with no restore, and LM-RB1, 5.18.105's masked lines still"
  echo "  in place). Every close $EXPECTED_VERSION made stays (nothing reopens one), and so does every hand-over it sent."
  echo "  The uCRM catalogue's settings stay as they are, and no script writes uCRM. Quotes already made in uCRM are not"
  echo "  changed, and the $N_ADDED files $EXPECTED_VERSION adds stay on disk, named by nothing $BASELINE_COMMIT tracks. The"
  echo "  summary's sign-off, the card's owner lists, every number and its owner, the quoting organization, the Cashbook,"
  echo "  cash in hand, ECO Bank, its switch, 088's tables and every statement kept stay exactly as they are; 5.18.95's"
  echo "  security fixes and 5.18.94's documents too. A rollback further back than $BASELINE_VERSION is that release's own"
  echo "  script and its own steps."
  echo "  Then run the quarantine's own --check (A14 of any later deploy needs it)."
  echo "      $ROLLBACK_CMD"
  echo
  echo "  Only if that script cannot run — the same put-back of the code by hand, its own command, alone (never with the"
  echo "  one above; it counts nothing, runs no switch tool and writes no setting):"
  printf '%s\n' "$(pb_para sum)"
  echo "      $PUTBACK_CMD"
'''


def _php_sq(s):
    return re.sub(r"\\([\\'])", r"\1", s)


def _php_dq(s):
    return re.sub(r'\\([\\"$])', r"\1", s)


def _const(text, name, what):
    """A PHP constant's string value (single- or double-quoted, one line), unescaped."""
    m = re.findall(r"^const " + name + r" = '((?:[^'\\]|\\.)*)';$", text, re.M)
    d = re.findall(r'^const ' + name + r' = "((?:[^"\\]|\\.)*)";$', text, re.M)
    if len(m) + len(d) != 1:
        raise SystemExit(f"PART R: {what} does not define {name} once")
    return _php_sq(m[0]) if m else _php_dq(d[0])


def _class_const(text, cls, name):
    """A class constant: one single-quoted string, or a list of them, in TEXT (the pin's lib file of CLS)."""
    m = re.findall(r"public const " + name + r"\s*=\s*'((?:[^'\\]|\\.)*)';", text)
    if len(m) == 1:
        return _php_sq(m[0])
    a = re.findall(r"public const " + name + r" = \[\n((?:        '(?:[^'\\]|\\.)*',\n)+)    \];", text)
    if len(a) != 1:
        raise SystemExit(f"PART R: the pin's {cls}::{name} is not one string or one list of strings")
    return [_php_sq(x) for x in re.findall(r"        '((?:[^'\\]|\\.)*)',\n", a[0])]


def _sha12(s):
    return hashlib.sha256(s.encode()).hexdigest()[:12]


def qw_class(v, fw, sha, old):
    """RBQW_PHP's $cls, in Python: the derivation's own model of the reader (QW_LINES, asserted in the result), compared
    with fw-wording.php's fw_kind."""
    if v is None or (isinstance(v, str) and v.strip() == ""):
        return "absent", None
    if not isinstance(v, str):
        return "other", None
    if v == fw:
        return "fw", None
    if _sha12(v) == sha:
        return "interim", None
    if v in old:
        return "legacy", None
    m = re.match(r"^([^,]*) of UGX (" + NUMRX + r")(,.*)\Z", v, re.S)
    if m:
        a = int(m.group(2).replace(",", ""))
        if f"{a:,}" == m.group(2):
            if m.group(1) + m.group(3) == fw:
                return "fwamt", a
            if _sha12(m.group(1) + m.group(3)) == sha:
                return "o9", a
    return "other", None


def qw_line(vals, fw, sha, old, ref=""):
    """RBQW_PHP's st=, one=, amt=, ref= for three values, in Python."""
    cl = [qw_class(v, fw, sha, old) for v in vals]
    w = [c for c, _ in cl]
    n = [a for _, a in cl if a is not None]
    raw = ["" if c == "absent" else (v if isinstance(v, str) else "\0" + str(i)) for i, (v, c) in enumerate(zip(vals, w))]
    st = "other" if "other" in w else (w[0] if len(set(w)) == 1 else "mixed")
    one = "yes" if len(set(raw)) == 1 else "no"
    amt = "-" if not n else ("same" if len(set(n)) == 1 else "differ")
    rf = "-" if (ref == "" or not n) else ("eq" if set(n) == {int(ref)} else "ne")
    return w, st, one, amt, rf


def burst_region(text):
    """The worker's W.1 region: from its section header to the first method close after its last \\BurstMerge line."""
    L = text.split("\n")
    a = [i for i, l in enumerate(L) if l.startswith(BURST_HEAD)]
    if len(a) != 1:
        raise SystemExit(f"PART R: the worker's W.1 section header is found {len(a)} times, not once")
    last = max(i for i, l in enumerate(L) if "\\BurstMerge" in l)
    e = next((i for i in range(last, len(L)) if L[i] == "    }"), None)
    if e is None or not a[0] < last:
        raise SystemExit("PART R: the worker's W.1 region does not close after its last BurstMerge line")
    return L[a[0]:e + 1]


def _grep_l(repo, commit, plugin, rx):
    """The runtime files at COMMIT that match RX (tests, SAFETY.md, migrations and the control-plane sub-project apart)."""
    r = subprocess.run(["git", "-C", repo, "grep", "-l", "-E", rx, commit, "--", plugin, f":!{plugin}/tests",
                        f":!{plugin}/SAFETY.md", f":!{plugin}/migrations", f":!{plugin}/dishnet-mikrotik-control-plane"],
                       capture_output=True)
    if r.returncode not in (0, 1):
        raise SystemExit(f"PART R: git grep failed at {commit[:7]}: {r.stderr.decode()[:120]}")
    return sorted(ln.split(":", 1)[1][len(plugin) + 1:] for ln in r.stdout.decode().split("\n") if ln)


# F-AC1's readers (root docs/82 §AC.16): its table's eight rows, in its order — what RB_BACK's "eight" counts. Each row:
# its name, then (file, text) pairs: the backwards form 3767406 reads, each once in the file's code and nowhere in the
# pin's file, and what the pin reads instead, each once in the pin's code and nowhere in 3767406's. Code is the file
# with its comments taken out (_code), so a comment that names BalanceSign or balance_state proves nothing here.
# FAC1_KEPT: what both commits read, once each in code (the tools API's account route; the Inbox API's 0 for a failed
# read). FAC1_CODE: per file, how often the pin's code names BalanceSign::, balance_state and bal_state (3767406's:
# never)
FAC1 = [
    ("getAccount's owes and in_credit, the tools API's account answer",
     [("lib/DishNetTools.php", "                'owes'         => $balance > 0.01,"),
      ("lib/DishNetTools.php", "                'in_credit'    => $balance < -0.01,"),
      ("lib/DishNetTools.php", "                : (float)($client['balance'] ?? 0);")],
     [("lib/DishNetTools.php", "            $state   = BalanceSign::stateOf($live);"),
      ("lib/DishNetTools.php", "                'owes'         => $state === BalanceSign::OWES,"),
      ("lib/DishNetTools.php", "                'in_credit'    => $state === BalanceSign::IN_CREDIT,"),
      ("lib/DishNetTools.php", "                'balance_state' => $state,")]),
    ("the ACCOUNT block",
     [("lib/DishNetAiBrain.php", "                    . ($bal > 0.01 ? ' OWED by the customer' : ($bal < -0.01 ? ' in CREDIT' : ' — nothing owed'))")],
     [("lib/DishNetAiBrain.php", "                if (($acct['balance_state'] ?? '') === BalanceSign::UNKNOWN) {"),
      ("lib/DishNetAiBrain.php", "                        . (BalanceSign::owes($bal) ? ' OWED by the customer' : (BalanceSign::inCredit($bal) ? ' in CREDIT' : ' — nothing owed'))")]),
    ("get_my_balance",
     [("lib/CustomerDataTools.php", "                'state'    => $amount > 0.01 ? 'owed' : ($amount < -0.01 ? 'credit' : 'clear')];")],
     [("lib/CustomerDataTools.php", "                'state'    => $words[BalanceSign::stateOf($amount)]];")]),
    ("the older auto-reply's fixed balance answer",
     [("lib/WaAutoReplyService.php", "        $balance  = (float)($client['accountBalance'] ?? $client['balance'] ?? 0);"),
      ("lib/WaAutoReplyService.php", '        if ($balance > 0.01) {\n            $reply = "Hi {$name}, your current balance is {$balStr}.'),
      ("lib/WaAutoReplyService.php", 'Once paid, send 2 here to confirm.";\n        } elseif ($balance < -0.01) {\n'
                                     '            $reply = "Hi {$name}, you actually have a credit of {$balStr} on your account.'),
      ("lib/WaAutoReplyService.php", '        } else {\n            $reply = "Hi {$name}, your account is all clear')],
     [("lib/WaAutoReplyService.php", "        $state   = \\BalanceSign::stateOf($balance);"),
      ("lib/WaAutoReplyService.php", "        if ($state === \\BalanceSign::OWES) {"),
      ("lib/WaAutoReplyService.php", "        if ($answer['action'] === 'balance_unavailable') {"),
      ("lib/WaAutoReplyService.php", "            $this->handToAccounts($conv, $phone, $displayName, $reply,\n")]),
    ("the Inbox chat header",
     [("tabs/engage/wa_inbox.php", "            var bal=parseFloat(info.balance||0);"),
      ("tabs/engage/wa_inbox.php", "            if(bal>0.01) parts.push('<span style=\"color:#dc2626;font-weight:700;\">Owes '"),
      ("tabs/engage/wa_inbox.php", "            else if(bal<-0.01) parts.push('<span style=\"color:#16a34a;\">Credit '"),
      ("tabs/engage/wa_inbox.php", "            else parts.push('<span style=\"color:#16a34a;\">$0 — clear</span>');")],
     [("tabs/engage/wa_inbox.php", "            var st=String(info.balance_state||'unknown');"),
      ("tabs/engage/wa_inbox.php", "            if(st==='owes') parts.push("),
      ("includes/api/api_whatsapp.php", "        $info['balance_state'] = BalanceSign::stateOf($_balLive);")]),
    ("the collect-payment screen",
     [("tabs/sales/collect_payment.php", "        var balLabel = c.bal > 0 ? '-' + "),
      ("tabs/sales/collect_payment.php", "+ (balance > 0 ? ' <span style=\"color:#dc3545;font-size:11px;\">(owes)</span>' : '');")],
     [("tabs/sales/collect_payment.php", "        : BalanceSign::stateOf(is_numeric($_r['bal'] ?? null) ? (float)$_r['bal'] : null);"),
      ("tabs/sales/collect_payment.php", "        var balSt = String(c.bal_state||'unknown');"),
      ("tabs/sales/collect_payment.php", "    var balSt = String(bst||'unknown');")]),
    ("the support app's bar",
     [("pwa/support.html", "    chips.push(`<span class=\"crm-chip ${bal>0?'red':'green'}\">${bal>0?'")],
     [("pwa/support.html", "    if (bst==='owes')           balChip = "),
      ("includes/api/api_whatsapp.php", "        $info['balance_state'] = BalanceSign::stateOf($_balLive);")]),
    ("the support app's sheet",
     [("pwa/support.html", "    if (balEl) { balEl.textContent = bal>0?'-'+CUR+Math.abs(bal).toFixed(2):CUR+'0.00'; balEl.className='c360-bal '+(bal>0?'red':'green'); }")],
     [("pwa/support.html", "      if (bst==='owes')           { txt = CUR+amt+' owing';  cls = 'red'; }"),
      ("includes/api/api_whatsapp.php", "        $result['balance_state'] = BalanceSign::stateOf($_balLive);")]),
]
FAC1_KEPT = [("ai_tools.php", "    case 'account':\n"), ("ai_tools.php", "        $result = $tools->getAccount($clientId);\n"),
             ("includes/api/api_whatsapp.php", "        $info = ['balance' => 0, 'services' => '', 'status' => ''];")]
FAC1_CODE = {"lib/DishNetTools.php": (3, 1, 0), "lib/DishNetAiBrain.php": (3, 1, 0), "lib/CustomerDataTools.php": (5, 0, 0),
             "lib/WaAutoReplyService.php": (6, 0, 0), "tabs/engage/wa_inbox.php": (0, 1, 0),
             "tabs/sales/collect_payment.php": (2, 0, 3), "pwa/support.html": (0, 2, 0),
             "includes/api/api_whatsapp.php": (2, 2, 0)}
# FAC1_RULE: the pin's lib/BalanceSign.php, once each in its code — a negative balance owed, a positive one a credit, an
# unread one unknown (on this uCRM a negative balance is owed, root docs/82 §AC.16). "The right way round" at the pin,
# and so "backwards again" after a rollback, rests on it. FAC1_ANSWER: 3767406's balance answer, read whole for its
# calls — none of them hands the chat to the accounts team ("with no hand-over")
FAC1_RULE = ["    public const EPSILON = 0.01;\n", "    public const OWES      = 'owes';\n",
             "    public const IN_CREDIT = 'in_credit';\n", "    public const CLEAR     = 'clear';\n",
             "    public const UNKNOWN   = 'unknown';\n",
             "    public static function owes(float $accountBalance): bool\n    {\n        return $accountBalance < -self::EPSILON;\n",
             "    public static function inCredit(float $accountBalance): bool\n    {\n        return $accountBalance > self::EPSILON;\n",
             "        if (self::owes($accountBalance)) return self::OWES;\n"
             "        if (self::inCredit($accountBalance)) return self::IN_CREDIT;\n        return self::CLEAR;\n",
             "        return $accountBalance === null ? self::UNKNOWN : self::state($accountBalance);\n"]
FAC1_ANSWER = ("    private function accountsBalance(array $conv, string $phone, ?string $displayName): array\n",
               ["getClientServices", "linkConvToCrm", "lookupCrmClient", "sendReply", "sendReply"])
NUMWORD = ["no", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"]


def _code(text):
    """TEXT with its comments taken out: /* … */ and <!-- … --> blocks, and // to the end of its line — each only where it
    starts a line or follows a space or ; { } ( ) , — so a URL's :// and a quoted '/*' stay. Measured on F-AC1's files only."""
    t = re.sub(r"(?:^|(?<=[\s;{}(),]))/\*.*?\*/", "", text, flags=re.S)
    t = re.sub(r"<!--.*?-->", "", t, flags=re.S)
    return re.sub(r"(?m)(?:^|(?<=[\s;{}(),]))//.*$", "", t)


def apply(doc, ctx):
    repo, plugin, base, pin, dev = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"], ctx["dev"]
    added, changed = ctx["added"], ctx["changed"]
    if (ctx["v_old"], ctx["v_new"]) != VERSIONS:
        raise SystemExit(f"PART R: the versions are {ctx['v_old']}/{ctx['v_new']}, not {VERSIONS[0]}/{VERSIONS[1]}")
    b7, o7 = base[:7], ctx["base_src"][:7]
    if len(b7) != len("__B07__"):
        raise SystemExit("PART R: the base's short hash is not seven characters — the comments were wrapped for seven")
    k_src, _p_src, c_src, a_src = ctx["n_src"]
    import partA
    libs_src = len(partA.LIB_108)
    show = lambda c, f: git(repo, "show", f"{c}:{plugin}/{f}").decode()

    # ── no drain (carried from QD15): the burst code is 3767406's at the pin; tools/sales_followup.php changes only by
    #    show lines lk_show_lines cannot match, so LK-RB1's show comparison still holds ──
    for f in SAME_BURST:
        if f in changed or f in added or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART R: {f} is not 3767406's byte for byte at the pin — the no-drain claim rests on it")
    wb, wp = show(base, WORKER), show(pin, WORKER)
    if WORKER not in changed or burst_region(wb) != burst_region(wp) or len(burst_region(wb)) < 100:
        raise SystemExit("PART R: the worker's W.1 region differs between 3767406 and the pin, or the worker is not in the delta")
    bl = lambda t: [l for l in t.split("\n") if re.search(r"(?i)burst", l)]
    if bl(wb) != bl(wp) or len(bl(wb)) < 30:
        raise SystemExit("PART R: the worker's lines naming the burst differ between 3767406 and the pin")
    sfd = git(repo, "diff", "-U0", base, pin, "--", f"{plugin}/tools/sales_followup.php").decode()
    hk = [l for l in sfd.split("\n") if l.startswith("@@")]
    rem = [l for l in sfd.split("\n") if l.startswith("-") and not l.startswith("---")]
    addl = [l[1:] for l in sfd.split("\n") if l.startswith("+") and not l.startswith("+++")]
    outs = re.findall(r"sf_out\('(  [^']*)'", "\n".join(addl))
    if "tools/sales_followup.php" not in changed or len(hk) != 1 or rem or re.search(r"(?i)burst", sfd) \
            or len(outs) != 3 or any(not o.startswith("  5.18.109 ") for o in outs):
        raise SystemExit("PART R: tools/sales_followup.php does not change by one hunk adding three '  5.18.109 ' show lines")
    lk_rx = re.compile(r"^  (1b agent-cc|[0-9]+ [a-z-]+)[^:]*: (on|off|skipped)|^  the ledger: ")
    if doc.t.count(LKSHOW) != 1 or any(lk_rx.search(o + "x: on") for o in outs):
        raise SystemExit("PART R: lk_show_lines is not 5.18.108's, or it would read one of the new show lines")

    # ── RD19, RD31: the tools. 3767406's set_config manages Part QF's two (order refusal, the saved line) and none of
    #    the eight 5.18.109 adds — it refuses an unmanaged key before it reads --clear; the pin's manages all five, and
    #    the only order rule is QF's ──
    if "tools/set_config.php" not in changed:
        raise SystemExit("PART R: tools/set_config.php is not in the delta — pb_tool's 'pin'/'base' rests on it")
    sb, sp = show(base, "tools/set_config.php"), show(pin, "tools/set_config.php")
    for k in QF:
        if sb.count(f"    '{k}' => ['bool',") != 1 or sp.count(f"    '{k}' => ['bool',") != 1:
            raise SystemExit(f"PART R: {k} is not a bool set_config manages once, at 3767406 and at the pin")
    for k in EVU:
        if sp.count(f"    '{k}' => ['bool',") != 1 or k in sb:
            raise SystemExit(f"PART R: {k} is not managed by the pin's set_config alone (RD8, RD31)")
    if "ai_plan_exclude_ids" in sb or sp.count("    'ai_plan_exclude_ids' => [") != 1:
        raise SystemExit("PART R: ai_plan_exclude_ids is not the pin's set_config's alone (RD19)")
    i, j = sb.find(UNMANAGED), sb.find(CLEAR_PARSE)
    if sb.count(UNMANAGED) != 1 or sb.count(CLEAR_PARSE) != 1 or not 0 <= i < j:
        raise SystemExit("PART R: 3767406's set_config does not refuse an unmanaged key before --clear is read")
    for what, t in ((b7, sb), ("the pin", sp)):
        if t.count(ORDER_REFUSAL) != 1 or t.count(SAVED_LINE) != 1 or not re.search(r"AI SETTINGS", t):
            raise SystemExit(f"PART R: {what}'s set_config lacks the order refusal, the saved line or the AI SETTINGS heading")
    nys = re.findall(r"Not yet: [^\"]*", sp)
    if any(any(k in s for k in EVU) for s in nys) or not nys:
        raise SystemExit("PART R: the pin's set_config holds an order rule naming Parts E, V or U — rb_show's words assume none")

    # ── RD20: each claim of the statement, at 3767406 (what comes back) and at the pin (what goes) ──
    qb, qp = show(base, "lib/QuoteTaxLine.php"), show(pin, "lib/QuoteTaxLine.php")
    tb, tp = _class_const(qb, "QuoteTaxLine", "TEXT"), _class_const(qp, "QuoteTaxLine", "TEXT")
    if not ("URA" in tb and "UCC" in tb) or "URA" in tp or "UCC" in tp:
        raise SystemExit("PART R: 3767406's quotation tax line does not name URA and UCC, or the pin's still does")
    for f in ("webhook.php", "lib/QuotationService.php"):
        if "QuoteTaxLine::TEXT" not in show(base, f):
            raise SystemExit(f"PART R: 3767406's {f} does not print QuoteTaxLine::TEXT — 'the staff summary and the app's' rests on it")
    wh_rx = r"FeeProducts::withhold|withheldNameKeys"
    if _grep_l(repo, base, plugin, wh_rx) or not {"ai_tools.php", "lib/PublicPriceFeed.php", "tools/import-from-ucrm.php",
                                                  "lib/FeeProducts.php"} <= set(_grep_l(repo, pin, plugin, wh_rx)):
        raise SystemExit("PART R: the withhold is not the pin's alone, in the tools API, the feed, the import and FeeProducts")
    catb = json.loads(show(base, "assets/shop/catalogue.json"))
    catp = json.loads(show(pin, "assets/shop/catalogue.json"))
    whp = [it for it in catp["items"] if it.get("kind") == "withheld"]
    if len(whp) != 1:
        raise SystemExit("PART R: the pin's catalogue does not withhold exactly one item")
    whb = [it for it in catb["items"] if it.get("slug") == whp[0].get("slug")]
    if len(whb) != 1 or whb[0].get("kind") != "fee" or whb[0].get("period") != "month" \
            or any(it.get("kind") == "withheld" for it in catb["items"]):
        raise SystemExit("PART R: at 3767406 the withheld item is not a monthly fee — 'a monthly fee again' rests on it")
    for c in (base, pin):
        pr = show(c, "prices.php")
        if "$cacheFile = $dataDir . '/public_prices_cache.json';" not in pr or "(time() - (int)@filemtime($cacheFile)) < 600)" not in pr:
            raise SystemExit(f"PART R: {c[:7]}'s prices.php does not cache the feed 10 minutes in public_prices_cache.json")
    ab, ap = show(base, "lib/DishNetAiBrain.php"), show(pin, "lib/DishNetAiBrain.php")
    if ab.count('"belongs on that list is missing from your data — a regulatory or UCC "') != 1 \
            or ap.count("$ugFw = TenantProfile::resolveId((array)$this->config) === 'uganda';") != 1:
        raise SystemExit("PART R: the prompt's TAX rule is not 3767406's 'regulatory or UCC' one, gated at the pin")
    if show(base, "lib/FollowUpPolicy.php").count("public static function threadText(array $msgs, bool $ownOnly, array $config = []): string") != 1 \
            or show(pin, "lib/FollowUpPolicy.php").count("public static function threadText(array $msgs, bool $ownOnly, array $config = [], bool $uganda = false): string") != 1 \
            or "'ucc'" not in show(base, "lib/EmailReplyPolicy.php"):
        raise SystemExit("PART R: the follow-up scan's strip is not the pin's alone, or 'ucc' is not 3767406's escalation word")
    o15_rx = r"ai_plan_exclude_ids|planExcludeIds"
    if _grep_l(repo, base, plugin, o15_rx) or "lib/FeeProducts.php" not in _grep_l(repo, pin, plugin, o15_rx):
        raise SystemExit("PART R: O15's key is read at 3767406, or not by the pin's FeeProducts")
    if _grep_l(repo, base, plugin, r"ExistingCustomer|CustomerStanding") \
            or show(pin, "lib/ExistingCustomer.php").count("const LOCK_FILE  = 'existing_customer_locks.json';") != 1:
        raise SystemExit("PART R: Parts E and U are named by a 3767406 file, or the pin's lock file is not as said")
    # F-AC1 (root docs/82 §AC.16): nothing at 3767406 names BalanceSign; each of the eight readers of FAC1 reads the
    # balance backwards there, in its code, and through BalanceSign at the pin — in the PHP readers' own code, and for
    # the four screens by the balance_state or bal_state the server decided by it. A comment counts for nothing (_code):
    # the control is that each file names BalanceSign more often than its code does. The pin's BalanceSign owes a
    # negative balance (FAC1_RULE); 3767406's balance answer calls nothing that hands the chat over (FAC1_ANSWER)
    if _grep_l(repo, base, plugin, r"BalanceSign") or len(FAC1) >= len(NUMWORD) or len({r[0] for r in FAC1}) != len(FAC1) \
            or STATEMENT.count(f"F-AC1's {NUMWORD[len(FAC1)]} balance readers backwards again (root docs/82 §AC.16)") != 1:
        raise SystemExit("PART R: a 3767406 file names BalanceSign, or RB_BACK's count of F-AC1's readers is not FAC1's")
    fac1_f = sorted({f for _n, bk, pn in FAC1 for f, _s in bk + pn} | {f for f, _s in FAC1_KEPT})
    raw_b, raw_p = {f: show(base, f) for f in fac1_f}, {f: show(pin, f) for f in fac1_f}
    code_b, code_p = {f: _code(raw_b[f]) for f in fac1_f}, {f: _code(raw_p[f]) for f in fac1_f}
    for name, bk, pn in FAC1:
        bad = [s for f, s in bk if code_b[f].count(s) != 1 or s in raw_p[f]] \
            + [s for f, s in pn if code_p[f].count(s) != 1 or s in raw_b[f]]
        if bad or any(f not in changed for f, _s in bk + pn):
            what = bad[0].strip()[:60] if bad else "a file outside the delta"
            raise SystemExit(f"PART R: F-AC1's reader ({name}) does not read the balance backwards in 3767406's code and "
                             f"through BalanceSign in the pin's ({what!r}) — 'backwards again' rests on it")
    for f, s in FAC1_KEPT:
        if code_b[f].count(s) != 1 or code_p[f].count(s) != 1:
            raise SystemExit(f"PART R: {f} does not read, once in its code at both commits: {s.strip()[:60]!r}")
    for f, (n_bs, n_st, n_bst) in FAC1_CODE.items():
        k, kb = code_p[f], code_b[f]
        if (k.count("BalanceSign::"), k.count("balance_state"), k.count("bal_state")) != (n_bs, n_st, n_bst) \
                or any(w in kb for w in ("BalanceSign", "balance_state", "bal_state")) \
                or not raw_p[f].count("BalanceSign") > k.count("BalanceSign"):
            raise SystemExit(f"PART R: {f}'s code at the pin does not name BalanceSign::, balance_state and bal_state "
                             f"{n_bs}, {n_st} and {n_bst} times, 3767406's names one, or no comment of it names BalanceSign")
    if {f for _n, bk, pn in FAC1 for f, _s in bk + pn} != set(FAC1_CODE):
        raise SystemExit("PART R: FAC1_CODE does not count exactly the readers' files")
    rule = _code(show(pin, "lib/BalanceSign.php")) if "lib/BalanceSign.php" in added else ""
    if any(rule.count(s) != 1 for s in FAC1_RULE):
        raise SystemExit("PART R: the pin's BalanceSign does not owe a negative balance, credit a positive one and leave an "
                         "unread one unknown — 'backwards again' rests on it")
    wa_b = code_b["lib/WaAutoReplyService.php"]
    i = wa_b.find(FAC1_ANSWER[0])
    j = wa_b.find("\n    private function ", i + 1) if i >= 0 else -1
    if wa_b.count(FAC1_ANSWER[0]) != 1 or j < 0 \
            or sorted(re.findall(r"\$this->([A-Za-z_]+)\(", wa_b[i:j])) != FAC1_ANSWER[1]:
        raise SystemExit("PART R: 3767406's balance answer calls more than it did, so it may hand the chat to the accounts "
                         "team — 'with no hand-over' rests on it")
    wbb, wbp = show(base, "lib/WinBack.php"), show(pin, "lib/WinBack.php")
    if wbb.count("$this->crm->get('clients/services?statuses[]=3&limit=500')") != 1 \
            or wbb.count("$this->crm->get('clients/services?statuses[]=5&limit=500')") != 1 \
            or "noAiHold(" not in wbb or "winback_ended_enabled" in wbb \
            or wbp.count("if (!self::truthy($this->config['winback_ended_enabled'] ?? null)) {") != 1:
        raise SystemExit("PART R: 3767406's win-back is not statuses 3 then 5 behind Part X's list, ungated, or the pin's not gated")
    for c in (base, pin):
        if _grep_l(repo, c, plugin, r"wa_price_hi|lead_ask_at"):
            raise SystemExit(f"PART R: a runtime file reads 093's objects at {c[:7]} — 'nothing reads it' would be false")
    mrb = show(base, "lib/MigrationRunner.php")
    if mrb.count("$files = glob($this->migrationsDir . '/*.sql');") != 1 or mrb.count("if (isset($applied[$filename])) {") != 1:
        raise SystemExit("PART R: 3767406's runner does not glob migrations/ and pass over the applied ones")
    if _class_const(show(base, "lib/KitTaxNote.php"), "KitTaxNote", "DEFAULT_NOTE").count("UCC") != 1 \
            or _class_const(show(base, "lib/ConnectionQuote.php"), "ConnectionQuote", "DEFAULT_TAX_LINE").count("UCC") != 1:
        raise SystemExit("PART R: 3767406's defaults do not name UCC — the absent note rests on it")
    # QD29's count, kept: the YES window as both workers read it, and the code that answers a YES the same at both
    for c, t in ((b7, wb), ("the pin", wp)):
        for s in YES_FACTS:
            if t.count(s) != 1:
                raise SystemExit(f"PART R: {c}'s worker does not hold, once: {s[:70]!r} — the rbn mode's rule rests on it")
    for f in SAME_YES:
        if sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"PART R: {f} differs between 3767406 and the pin — 'under either release' rests on it")
    if UTC_RULE not in show(pin, "lib/UtcClock.php") or doc.t.count(UTC_RULE) != 1 or doc.t.count("    case 'rbn':") != 1:
        raise SystemExit("PART R: UtcClock::parse's rule is not the rbn mode's, or the rbn mode is not there once")
    # RD11, RD20: v10 is 5.18.108's own — the recorded prefix and partSA's reading of it
    if git(dev, "show", "HEAD:scripts/assistant-text-v10.sh").decode().count(f'V10="{V10_SHA}') != 1 \
            or len(re.findall(r'(?m)^SA_TXT_V10="' + V10_SHA + '"', doc.t)) != 1:
        raise SystemExit("PART R: v10's prefix is not scripts/assistant-text-v10.sh's, or SA_TXT_V10 is not assigned once")

    # ── C11, RD24: the class reader agrees with scripts/fw-wording.php (development HEAD) on every planted case ──
    fwp = git(dev, "show", "HEAD:scripts/fw-wording.php").decode()
    fap = git(dev, "show", "HEAD:scripts/fee-amount.php").decode()
    FW_PLAIN, FW_RE = _const(fwp, "FW_PLAIN", "fw-wording.php"), _const(fwp, "FW_RE", "fw-wording.php")
    FW_O9_RE, FW_INTERIM = _const(fwp, "FW_O9_RE", "fw-wording.php"), _const(fwp, "FW_INTERIM", "fw-wording.php")
    if _const(fwp, "FW_INTERIM_SHA", "fw-wording.php") != INTERIM_SHA or _sha12(FW_INTERIM) != INTERIM_SHA \
            or _const(fwp, "FW_PLAIN_SHA", "fw-wording.php") != _sha12(FW_PLAIN):
        raise SystemExit("PART R: fw-wording.php's sentences are not at their recorded prefixes")
    if _const(fap, "FA_RE", "fee-amount.php") != FW_O9_RE or _const(fap, "FA_INTERIM_SHA", "fee-amount.php") != INTERIM_SHA:
        raise SystemExit("PART R: fee-amount.php's FA_RE is not fw-wording.php's FW_O9_RE, or its interim prefix differs")
    leg = re.findall(r"^const FW_LEGACY_SHA = \[([^\]]*)\];$", fwp, re.M)
    leg = sorted(re.findall(r"'([0-9a-f]{12})'", leg[0])) if len(leg) == 1 else []
    kind_lines = ["    if ($v === null || (is_string($v) && trim($v) === '')) return 'absent';",
                  "    if (!is_string($v)) return 'other';", "    if ($v === FW_PLAIN) return 'fw';",
                  "    if ($v === FW_INTERIM) return 'interim';",
                  "    if (preg_match(FW_RE, $v, $m)) { $n = (int)str_replace(',', '', $m[1]); return fw_sentence($n) === $v ? 'fw:' . $n : 'other'; }",
                  "    if (preg_match(FW_O9_RE, $v, $m)) { $n = (int)str_replace(',', '', $m[1]); return fw_o9($n) === $v ? 'amount:' . $n : 'other'; }",
                  "    if (in_array(substr(hash('sha256', $v), 0, 12), FW_LEGACY_SHA, true)) return 'legacy';"]
    if len(leg) != 5 or any(fwp.count(s) != 1 for s in kind_lines):
        raise SystemExit("PART R: fw-wording.php's fw_kind is not the seven rules the reader is compared with")
    fs = re.findall(r"function fw_sentence\(int \$price\): string\n\{\n    return '((?:[^'\\]|\\.)*)' \. number_format\(\$price\)\n"
                    r"        \. '((?:[^'\\]|\\.)*)';\n\}", fwp)
    fo = re.findall(r"function fw_o9\(int \$price\): string\n\{\n    return '((?:[^'\\]|\\.)*)' \. number_format\(\$price\)\n"
                    r"        \. \"((?:[^\"\\]|\\.)*)\";\n\}", fwp)
    if len(fs) != 1 or len(fo) != 1:
        raise SystemExit("PART R: fw_sentence or fw_o9 is not one prefix, the amount and one tail")
    (fsa, fsb), (foa, fob) = [(_php_sq(a), _php_sq(b)) for a, b in fs][0], [(_php_sq(a), _php_dq(b)) for a, b in fo][0]
    for pre, tail, plain, what in ((fsa, fsb, FW_PLAIN, "fw_sentence"), (foa, fob, FW_INTERIM, "fw_o9")):
        if not pre.endswith(" of UGX ") or "," in pre or not tail.startswith(",") \
                or pre[:-len(" of UGX ")] + tail != plain or plain.index(",") != len(pre) - len(" of UGX "):
            raise SystemExit(f"PART R: {what} is not its plain sentence with ' of UGX <n>' before its first comma — the "
                             "reader's strip would not be fw-wording.php's pattern")
    for rx, pre, tail, what in ((FW_RE, fsa, fsb, "FW_RE"), (FW_O9_RE, foa, fob, "FW_O9_RE")):
        if rx != "/^" + re.sub(META, r"\\\1", pre) + "(" + NUMRX + ")" + re.sub(META, r"\\\1", tail) + "$/":
            raise SystemExit(f"PART R: {what} is not fw-wording.php's sentence around the amount group {NUMRX}")
    kp, cp = show(pin, "lib/KitTaxNote.php"), show(pin, "lib/ConnectionQuote.php")
    FW = _class_const(kp, "KitTaxNote", "DEFAULT_NOTE")
    OLD = _class_const(kp, "KitTaxNote", "LEGACY") + _class_const(qp, "QuoteTaxLine", "LEGACY") \
        + [_class_const(cp, "ConnectionQuote", "LEGACY_TAX_LINE")]
    if FW != FW_PLAIN or _class_const(cp, "ConnectionQuote", "DEFAULT_TAX_LINE") != FW_PLAIN \
            or sorted(_sha12(s) for s in OLD) != leg or any(re.search(r"\d", s) for s in OLD + [FW, FW_INTERIM]):
        raise SystemExit("PART R: the pin's own sentences are not fw-wording.php's FW_PLAIN and its five legacy forms, "
                         "or one of them carries a digit")
    for f in ("lib/KitTaxNote.php", "lib/ConnectionQuote.php", "lib/QuoteTaxLine.php", "lib/PluginConfig.php"):
        if subprocess.run(["git", "-C", repo, "cat-file", "-e", f"{pin}:{plugin}/{f}"]).returncode != 0:
            raise SystemExit(f"PART R: the pin has no {f} for RBQW_PHP to load")
    if "public static function read(string $pluginRoot, string $dataDir): array" not in show(pin, "lib/PluginConfig.php"):
        raise SystemExit("PART R: the pin's PluginConfig::read is not RBQW_PHP's reader")

    def fw_kind(v):   # fw-wording.php's fw_kind, ported (its seven rules asserted above)
        if v is None or (isinstance(v, str) and v.strip() == ""):
            return "absent"
        if not isinstance(v, str):
            return "other"
        if v == FW_PLAIN:
            return "fw"
        if v == FW_INTERIM:
            return "interim"
        m = re.search(FW_RE[1:-1], v)
        if m:
            n = int(m.group(1).replace(",", ""))
            return "fw:" + str(n) if fsa + f"{n:,}" + fsb == v else "other"
        m = re.search(FW_O9_RE[1:-1], v)
        if m:
            n = int(m.group(1).replace(",", ""))
            return "amount:" + str(n) if foa + f"{n:,}" + fob == v else "other"
        return "legacy" if _sha12(v) in leg else "other"
    amounts = [1, 7, 42, 999, 1000, 12345, 300000, 4500000, 999999999999]   # fictitious, one to twelve digits
    i_c = FW_INTERIM.index(",", FW_INTERIM.index(",") + 1)
    cases = [None, "", "   ", 5, True, "omit", FW_PLAIN, FW_INTERIM, FW_PLAIN + " ", " " + FW_PLAIN, FW_PLAIN.upper(),
             FW_INTERIM + "\n"] + OLD + [s + "\n" for s in OLD]
    for a in amounts:
        cases += [fsa + f"{a:,}" + fsb, foa + f"{a:,}" + fob, fsa + f"{a:,}" + fsb + "\n", fsa + str(a) + fsb,
                  foa + "0" + f"{a:,}" + fob, FW_INTERIM[:i_c] + " of UGX " + f"{a:,}" + FW_INTERIM[i_c:],
                  "x" + fsa + f"{a:,}" + fsb, fsa + f"{a:,}" + " of UGX " + f"{a:,}" + fsb]
    cases += [fsa + "1,23" + fsb, fsa + "1,2345" + fsb, fsa + "1,234,567,890,123" + fsb, fsa + "" + fsb]
    seen = set()
    for v in cases:
        mine, amt = qw_class(v, FW, INTERIM_SHA, OLD)
        k = fw_kind(v)
        want = "fwamt" if k.startswith("fw:") else "o9" if k.startswith("amount:") else k
        if mine != want or (amt is not None and k.split(":")[1] != str(amt)):
            raise SystemExit(f"PART R: the reader's class {mine!r} differs from fw-wording.php's {k!r} on a planted case")
        seen.add(mine)
    if seen != {"absent", "other", "fw", "interim", "legacy", "fwamt", "o9"}:
        raise SystemExit(f"PART R: the planted cases reach {sorted(seen)}, not all seven classes")
    s1, s2 = fsa + "12,345" + fsb, foa + "12,345" + fob
    for vals, ref, want in (((s1, s1, s1), "", ("fwamt", "yes", "same", "-")), ((s1, s1, s1), "12345", ("fwamt", "yes", "same", "eq")),
                            ((s1, s1, fsa + "999" + fsb), "999", ("fwamt", "no", "differ", "ne")),
                            ((None, "", " "), "", ("absent", "yes", "-", "-")), ((s1, s2, s1), "", ("mixed", "no", "same", "-")),
                            ((OLD[0], OLD[2], OLD[4]), "", ("legacy", "no", "-", "-")), ((FW, "zz", FW), "", ("other", "no", "-", "-"))):
        _w, st, one, amt, rf = qw_line(list(vals), FW, INTERIM_SHA, OLD, ref)
        if (st, one, amt, rf) != want:
            raise SystemExit(f"PART R: the reader's model gives {(st, one, amt, rf)} where {want} is meant")

    # ── the RB block: 5.18.108's twelve out; 5.18.109's eighteen in ──
    head = [l for l in doc.t.split("\n") if l.startswith(OLD_HEAD)]
    if len(head) != 1 or doc.t.count(VN_HEAD) != 1:
        raise SystemExit("PART R: the RB block's header or Part V's is not there once")
    i, j = doc.t.index(head[0]), doc.t.index(VN_HEAD)
    if not i < j:
        raise SystemExit("PART R: the RB block's headers are not in order")
    blk = doc.t[i:j]
    if set(re.findall(r"^([a-z_0-9]+)\(\) \{", blk, re.M)) != RB_FUNCS_108 or blk.count('RBQW_PHP="$(cat <<\'PHP\'') != 1:
        raise SystemExit("PART R: the RB block does not define 5.18.108's twelve functions and RBQW_PHP once")

    def cut(a, b, what, keep_b=False):
        if blk.count(a) != 1:
            raise SystemExit(f"PART R: the RB block does not hold {what}'s start once ({a[:60]!r})")
        x = blk.index(a)
        y = blk.find(b, x)
        if y < 0:
            raise SystemExit(f"PART R: {what}'s end is not after its start ({b[:60]!r})")
        return blk[x:y + (len(b) if keep_b else 0)]
    oc = cut("# owner_cmds — 5.18.108 (root docs/77 §QF.15.3 QD14, QD24, QD32): ", "# rb_pre108 — ", "owner_cmds")
    if oc.count("owner_cmds() {\n") != 1 or not oc.rstrip("\n").endswith("\n}"):
        raise SystemExit("PART R: owner_cmds is not one whole function")
    lk = cut("  cih_main || note \"LK-RB0 the run's folder", "  # 1 — Part QF's two switches, as NS-G1 judges them on LK-RB0", "LK-RB0")
    if lk.count("(RB108 judges \\\"never fell\\\" against them)") != 1 or lk.count('"$SA_TXT_V10")" txt)') != 1 or "SA_TXT_V9" in lk:
        raise SystemExit("PART R: LK-RB0's lines are not 5.18.108's (the rows note once, the v10 reading once)")
    lk = lk.replace("(RB108 judges \\\"never fell\\\" against them)", "(RB109 judges \\\"never fell\\\" against them)")
    s34 = cut("  # 3 — the settings text, as LK-RB0's copy read it (QD17): v10 is 5.18.107's own\n",
              "  # 5 — the plans after root docs/77 §QF.16 step 2 (QD30)", "items 3 and 4")
    for old, new, n in (("  # 3 — the settings text, as LK-RB0's copy read it (QD17): v10 is 5.18.107's own\n",
                         "  # 3 — the settings text, as LK-RB0's copy read it (root docs/81 §R.6 RD11, RD20): v10 is 5.18.108's own\n", 1),
                        ("note \"RB108 ", "note \"RB109 ", 6),
                        ("  # 4 — the open YES windows (QD29), read-only on the live book: counts only, with their control\n",
                         "  # 4 — the open YES windows (QD29's count, kept by root docs/81 §R.6 RD20), read-only on the live book: counts only\n", 1),
                        (" — under $BASELINE_VERSION, as under $EXPECTED_VERSION with connection_quote_full_enabled off, a YES or a "
                         "payment claim to these is answered by the model and handed to no one. A note: counts only",
                         " — under either release, while connection_quote_full_enabled reads off, as it must before the rollback, "
                         "a YES or a payment claim to these is answered by the model and handed to no one (root docs/81 §R.6 RD19, "
                         "RD20). A note: counts only", 1)):
        if s34.count(old) != n:
            raise SystemExit(f"PART R: items 3 and 4 do not hold {n} times: {old[:70]!r}")
        s34 = s34.replace(old, new)
    pbt = cut("pb_tool() {\n", "# pb_para pre|deploy|rb|v1|sum", "pb_tool and pb_word")
    if not pbt.startswith("pb_tool() {\n") or pbt.count("\npb_word() {") != 1 or "771a3c1" in pbt:
        raise SystemExit("PART R: pb_tool and pb_word are not 5.18.108's two functions")
    rb = cut("RB_NOTHING=\"\"\nrb108() {\n", "\n}\n", "rb108", keep_b=True)
    a0 = rb.find("  # Part QF's two switches after the put-back (root docs/77 §QF.15.3 QD14): NS-G1's rule on a fresh reading; where either\n")
    a1 = rb.find("  lm_rb1        # LM-RB1")
    if a0 < 0 or a1 < a0 or rb.count("$QF_RESTORE_CMD") != 1 or rb[a0:a1].count("$QF_FULL_REPAIR_CMD") != 1:
        raise SystemExit("PART R: rb108's Part QF and tax-text blocks are not where 5.18.108 put them")
    rb = rb[:a0] + RB109_SW + rb[a1:]
    for old, new, n in (("RB_NOTHING=\"\"\nrb108() {\n  local o v sub=\"\" ref q1 q2 w\n", "RB_NOTHING=\"\"\nrb109() {\n  local o v sub=\"\" ref k qf=\"\" evu=\"\"\n", 1),
                        ("ok \"RB108 the installed $MASTER", "ok \"RB109 the installed $MASTER", 1),
                        ("bad \"RB108 the installed $MASTER", "bad \"RB109 the installed $MASTER", 1),
                        (f" under {o7}", f" under {b7}", 4)):
        if rb.count(old) != n:
            raise SystemExit(f"PART R: rb108's body does not hold {n} times: {old[:80]!r}")
        rb = rb.replace(old, new)
    for s in ("RB108", "rb108", o7, "QF_RESTORE", "REPAIR_CMD", "q1", "q2", "QD25", "rb_qw_interim"):
        if s in rb:
            raise SystemExit(f"PART R: rb109 still holds {s!r}")
    new_blk = (HEAD + STATEMENT + QW.replace("__NUMRX__", NUMRX) + KQ + oc + VAR + PRE.replace("__LK__", lk).replace("__S34__", s34)
               + RBC + rb + PB.replace("__PBT__", pbt) + "\n").replace("__B07__", b7)
    if re.search(r"__[A-Z0-9]+__", new_blk):
        raise SystemExit("PART R: a placeholder is left in the new RB block")
    if set(re.findall(r"^([a-z_0-9]+)\(\) \{", new_blk, re.M)) != RB_FUNCS_109:
        raise SystemExit("PART R: the new RB block does not define exactly its eighteen functions")
    if re.findall(r"(?<![0-9a-f])[0-9a-f]{12}(?![0-9a-f])", new_blk.replace(oc, "")) != [INTERIM_SHA]:
        raise SystemExit("PART R: a 12-hex prefix other than QF_INTERIM_SHA's value is in the new RB block (RD24)")
    doc.between(head[0], VN_HEAD, new_blk + VN_HEAD, keep_ends=False, why="the RB block (RD19–RD21, RD24, RD31, RD39)")

    # ── the comments and texts outside the block that named rb_pre108, rb108, RB108 or root docs/77 §QF.15.4 ──
    doc.subs([
        ("    --clear-switches)   # refused since 5.18.105; since 5.18.107 this script writes no setting, nor does its rollback (root docs/77 §QF.15.4)\n",
         "    --clear-switches)   # refused since 5.18.105; since 5.18.107 this script writes no setting, nor does its rollback (root docs/81 §R.6.4)\n"),
        ("it writes no setting, nor does its rollback (root docs/77 §QF.15.4). Turn a step off yourself",
         "it writes no setting, nor does its rollback (root docs/81 §R.6.4). Turn a step off yourself"),
    ], why="--clear-switches re-pointed (§R.6.4)")
    doc.sub("# and writes nothing (root docs/77 §QF.15.4),\n", "# and writes nothing (root docs/81 §R.6.4),\n", why="QF's comment")
    doc.sub("rb_pre108, rb108 and LK's)", "rb_pre109, rb109 and LK's)", why="cih_main's comment")
    doc.sub("  LK_AO_LINE=\"$o\"   # 5.18.107 (root docs/76 §T.7); 5.18.108 (root docs/77 §QF.15.3 QD14): the reading itself, for Part QF's two switches in the put-back paragraph (pb_para) and the summary's rollback paragraph\n",
            "  LK_AO_LINE=\"$o\"   # 5.18.107 (root docs/76 §T.7); 5.18.109 (root docs/81 §R.6 RD19): the reading itself, for the five switches — Part QF's two and Parts E, V and U's three — in the put-back paragraph (pb_para) and the summary's rollback paragraph\n",
            why="LK_AO_LINE keeps its line for the five switches")
    doc.sub("# lm_rb1 — LM-RB1, after the put-back (RB108):", "# lm_rb1 — LM-RB1, after the put-back (RB109):", why="lm_rb1's comment (C13)")

    # ── the put-back: PUTBACK_HAZARD's comment (5.18.108's line split kept, C17) and P3B_PIN's ──
    doc.sub("5.18.107 (root docs/76 §T.7) and\n# 5.18.108 (root docs/77 §QF.15.3 QD14): every site that prints the put-back prints, just before it, the put-back\n"
            "# paragraph (pb_para): the tools reading made at print time (tools/set_config.php), Part QF's two switches' off\n"
            "# commands where either reads on or cannot be read, each worded from that file, with the repair beside one not worded\n"
            "# as running, and QD25's restore; no drain (QD15), so no reading is made first.\n",
            "5.18.107 (root docs/76 §T.7) to\n# 5.18.109 (root docs/81 §R.6 RD19, RD31): every site that prints the put-back prints, just before it, the put-back\n"
            "# paragraph (pb_para): the tools reading made at print time (tools/set_config.php) and the five switches' off commands\n"
            "# where one reads on or cannot be read — Part QF's through either release's set_config, Parts E, V and U's through\n"
            "# the pin's, else their repair; no wording restore (RD39) and no drain, so no reading is made first.\n",
            why="PUTBACK_HAZARD's comment, its pb_para part")
    doc.line("P3B_PIN=\"\"; P3B_WHY=\"the pin is not yet staged\"   #",
             "P3B_PIN=\"\"; P3B_WHY=\"the pin is not yet staged\"   # 5.18.107 (root docs/76 §T.7), carried: defined before stage A's refusals below, so that set -u never meets them unset (set again where the pin is staged); pb_para reads no pin, while rb_qw (rb_pre109, rb109, and partFW's FW-G1 a) loads the pin's code (root docs/81 §R.6 RD19)",
             why="P3B_PIN's comment")

    # ── the rollback mode's stage-A note, the typed rollback, V1 ──
    doc.line("  note \"after the rollback the code is $BASELINE_VERSION's again where $EXPECTED_VERSION changed it, and 5.18.105's masked lines stay masked under it (LM-RB1). The rollback writes nothing and keeps every switch as",
             MODE_NOTE, why="rollback mode: the statement (RD20)")
    doc.sub("    rb_pre108   # 5.18.108 (root docs/77 §QF.15.3 QD14): LK-RB0, Part QF's two switches and tax texts, the settings text, the open YES windows, the plans — before ROLLBACK is typed, never a refusal\n",
            "    rb_pre109   # 5.18.109 (root docs/81 §R.6 RD19): LK-RB0, the five switches of Parts QF, E, V and U, the tax texts by kind, the settings text, the open YES windows — before ROLLBACK is typed, never a refusal\n",
            why="rb_pre109's call")
    doc.sub("\"${RB_PRE_SAY:-the Part QF switches not read}\"", "\"${RB_PRE_SAY:-the switches not read}\"",
            why="the ROLLBACK prompt's default (no apostrophe in a default word, Z19)")
    doc.sub("    # 5.18.108 (root docs/77 §QF.15.3 QD14, QD15): no write and no drain before the put-back — do_rollback: no switch\n",
            "    # 5.18.108 and 5.18.109 (root docs/81 §R.6.4): no write and no drain before the put-back — do_rollback: no switch\n",
            why="the typed rollback's comment")
    doc.sub("fi   # nothing to roll back: rb108 judges no LK-RB1, and nothing is written (root docs/77 §QF.15.3 QD14)",
            "fi   # nothing to roll back: rb109 judges no LK-RB1, and nothing is written (root docs/81 §R.6.4)", why="RB_NOTHING's line")
    v1c = _cw("5.18.103 (docs/72 §G.10), carried; 5.18.109 (root docs/81 §R.6 RD21; §R.6.5 RD27): the deploy's own automatic "
              "rollback — the public address must never redirect, and putting $BASELINE_VERSION back is what ends it — "
              "writes nothing: its headline says that quote_fees_enabled and connection_quote_full_enabled read off from "
              "stage A to the copy (NS-G1, NS-B1), and Parts E, V and U's three switches (EVU-G1, EVU-B1), so this run "
              "placed no Part QF quotation and put none of Parts E, V and U in force, and that every switch is kept — K, Q "
              "and W.1 as found, $BASELINE_VERSION's own; W.1's burst code is the pin's, so no drain runs and none is "
              "needed (K3). 093 stays on disk: applied at the copy's first boot, $BASELINE_VERSION's runner passes over it; "
              "not yet applied, that runner applies it at its next boot. Then do_rollback, no switch tool, every switch "
              "kept; then QC-RB2 counted after it on a consistent copy of the book, read-only (qcrb_count; counts in the "
              "log, ids on the sheet), a record only. It always proceeds, whatever step is on. do_rollback's own answer "
              "decides the words: verified, RB109 reads the put-back (against the deploy's LK-B1) and the five switches "
              "after it; not verified — the checkout, deploy-hybrid.sh, or a record that did not turn — $EXPECTED_VERSION "
              "may still serve, and the stop says the rollback did not complete and prints the put-back paragraph and the "
              "by-hand put-back of the code, alone on its own line.", "      # ")
    doc.lines_between("      # 5.18.103 (docs/72 §G.10), carried; 5.18.108 (root docs/77 §QF.15.3 QD14, QD15): the deploy's own automatic",
                      "      # paragraph and the by-hand put-back of the code, alone on its own line.", v1c.rstrip("\n"), why="V1's comment")
    doc.sub("quote_fees_enabled and connection_quote_full_enabled read off from stage A to the copy (NS-G1, NS-B1): this run placed no Part QF quotation\"; if do_rollback;",
            "quote_fees_enabled and connection_quote_full_enabled read off from stage A to the copy (NS-G1, NS-B1), and Parts E, V and U's three switches (EVU-G1, EVU-B1): this run placed no Part QF quotation and put none of Parts E, V and U in force\"; if do_rollback;",
            why="V1's headline: E, V and U (RD8)")
    doc.sub("        if [ \"$QCV1_RB\" = \"ok\" ]; then rb108   # RB108 — the put-back read, as RB reads it after a --rollback (root docs/77 §QF.15.3 QD14)\n",
            "        if [ \"$QCV1_RB\" = \"ok\" ]; then rb109   # RB109 — the put-back read, as RB reads it after a --rollback (root docs/81 §R.6 RD21)\n",
            why="V1: rb109")
    doc.sub("stop \"rolled back (serves $(live_commit)); RB108 above reads the put-back", "stop \"rolled back (serves $(live_commit)); RB109 above reads the put-back",
            why="V1's verified stop")

    # ── the RB section: what is gone, the files, RB109's call, its last note (counts from Git and from the source) ──
    libs = ", ".join(f[4:-4] for f in ctx["lib_added"])
    n_c, n_a, n_k = len(changed), len(added), ctx["n_kept"]
    n_t = n_a - len(ctx["lib_added"]) - 1
    if n_t != len([f for f in added if f.startswith("tests/")]) or ctx["mig_added"] not in added or doc.count('MIG109_LAST="093_price_hi_lead_ask.sql"') != 1 \
            or len(ctx["lib_added"]) != 3:
        raise SystemExit("PART R: the added files are not three classes, 093 and tests, or MIG109_LAST is not 093's (partMG)")
    doc.sub(f"# 5.18.108's change is gone (below: {o7}'s files by sha256 where 5.18.108 changed them ({c_src}) and the {k_src} it keeps\n"
            f"# by theirs; the {a_src} files it adds left on disk — three classes nothing in {o7} requires and {a_src - libs_src} tests — named by\n"
            f"# nothing {o7} tracks, QC-RB1; every ladder key as before, RB108, Part QF's two switches read, and nothing written;\n"
            "# no drain (root docs/77 §QF.15.3 QD15);\n",
            _cw(f"5.18.109's change is gone (below: {b7}'s files by sha256 where 5.18.109 changed them ({n_c}) and the {n_k} it "
                f"keeps by theirs; the {n_a} files it adds left on disk — three classes nothing in {b7} requires, 093 (reached "
                f"by its runner's glob, applied by it where absent) and {n_t} tests — named by nothing {b7} tracks, QC-RB1; "
                "every ladder key as before, RB109, the five switches read, and nothing written; no drain (root docs/81 §R.6 "
                "RD21);"), why="the RB section's comment")
    doc.sub(f"# 5.18.108's files are {o7}'s again, each byte for byte — by Git's sha256 and by the one THIS SCRIPT pins for each\n"
            f"# (PREV_CHANGED_SHA256S, Q-G1's set read again: {c_src}) — and the {a_src} files it added stay on disk (deploy-hybrid.sh never\n"
            f"# deletes, nor can the by-hand put-back): three classes nothing in {o7} requires and {a_src - libs_src} tests. Git's loop below\n"
            f"# passes over them, since {o7} has none of them; QC-RB1 (below) shows that no file {o7} tracks names them.\n"
            "# The files 5.18.108 adds, as they are on disk now —\n",
            _cw(f"5.18.109's files are {b7}'s again, each byte for byte — by Git's sha256 and by the one THIS SCRIPT pins for "
                f"each (PREV_CHANGED_SHA256S, Q-G1's set read again: {n_c}) — and the {n_a} files it added stay on disk "
                f"(deploy-hybrid.sh never deletes, nor can the by-hand put-back): three classes nothing in {b7} requires, 093 "
                f"and {n_t} tests. Git's loop below passes over them, since {b7} has none of them; QC-RB1 (below) shows that "
                f"no file {b7} tracks names them (093 is reached by its runner's glob).")
            + "# The files 5.18.109 adds, as they are on disk now —\n", why="the RB files' comment")
    doc.sub("— three classes nothing in $BASELINE_COMMIT requires (FeeProducts, PaymentClaim, QuoteYes) and the release's tests —",
            f"— three classes nothing in $BASELINE_COMMIT requires ({libs}), $MIG109_LAST and the release's tests —",
            why="the RB files' line names what stays")
    doc.sub(f"# RB108 — 5.18.108 (root docs/77 §QF.15.3 QD14, QD16): master as {o7} has it, the ladder's keys and the tool's show as\n"
            "# before the rollback (LK-RB1), no table's rows fell, Part QF's two switches (in capitals, with the repair, where\n"
            "# either reads on), 5.18.105's masked lines still in place (LM-RB1). Read-only; no drain (QD15). When this run rolled\n"
            "# nothing back (RB_NOTHING), LK-RB1 is a note — not judged, nothing to compare. Nothing was written.\nrb108\n",
            _cw(f"RB109 — 5.18.109 (root docs/81 §R.6 RD21, RD31): master as {b7} has it, the ladder's keys and the tool's show as "
                "before the rollback (LK-RB1), no table's rows fell, the five switches (in capitals, with each one's command, "
                "where one reads on), the three tax texts by kind, 5.18.105's masked lines still in place (LM-RB1). "
                "Read-only; no drain. When this run rolled nothing back (RB_NOTHING), LK-RB1 is a note — not judged, nothing "
                "to compare. Nothing was written.") + "rb109\n", why="RB109's call")
    doc.line("note \"RB the code is $BASELINE_VERSION's again where $EXPECTED_VERSION changed it, and nothing else moved:",
             RB_LAST, why="RB's last note: RD27's 093 clause and the statement")

    # ── the summary: what it means, the rollback comment (C16: its first line stays), the rollback paragraph ──
    doc.sub(MEANS_OLD, MEANS_NEW, why="the summary's 'what it means' (RD20)")
    old_c = ("Then the rollback, last, in its own block (root docs/77\n"
             "# §QF.15.3 QD14, QD27, QD30, QD32): first, that a fault in Part QF after the switch-on is remedied by\n"
             "# connection_quote_full_enabled 0 alone; then Part QF's two switches off, each alone — connection_quote_full_enabled,\n"
             "# then quote_fees_enabled — where the run's latest reading of the keys reads either on or cannot read it; the\n"
             "# wording's restore and the plans after §QF.16 step 2 in words (rb_pre108 prints the restore where it is needed);\n"
             f"# then the rollback command: {o7} put back by the documented deploy, nothing written, every switch kept — no switch\n"
             f"# tool, no off-hook, no drain — then RB108; ECO Bank and its switch stay as they are. It needs no explicit choice:\n"
             f"# going back to {o7} has no refusal of its own, and neither the ladder nor a switch reading ever blocks it. A rollback\n"
             "# further back is that release's own script and its own steps. The by-hand path is the code's put-back alone\n"
             "# (PUTBACK_CMD), after the put-back paragraph (pb_para).\n")
    new_c = ("Then the rollback, last, in its own block (root docs/81\n"
             + _cw("§R.6 RD19, RD20, RD31): first, that a fault in Part QF after its switch-on is remedied by "
                   "connection_quote_full_enabled 0 alone, and a longer pause by both off (root docs/80 §FW.3.10); then what "
                   "a rollback changes, the statement printed alone (RB_BACK, RB_STAYS); then the five switches off, each "
                   "alone — Part QF's two, connection_quote_full_enabled first, then Parts E, V and U's three — where the "
                   f"run's latest reading of the keys reads one on or cannot read it; then the rollback command: {b7} put "
                   "back by the documented deploy, nothing written, every switch kept — no switch tool, no off-hook, no "
                   f"drain — then RB109; ECO Bank and its switch stay as they are. It needs no explicit choice: going back to "
                   f"{b7} has no refusal of its own, and neither the ladder nor a switch reading ever blocks it. A rollback "
                   "further back is that release's own script and its own steps. The by-hand path is the code's put-back "
                   "alone (PUTBACK_CMD), after the put-back paragraph (pb_para)."))
    c385 = [l for l in doc.t.split("\n") if l.startswith("# 5.18.98 — after a PASSED deploy or --after-only whose G3")]
    doc.sub(old_c, new_c, why="the summary's rollback comment (C16)")
    doc.between(SUM_START, SUM_END, SUM_NEW, keep_ends=False, why="the summary's rollback and put-back paragraphs (RD19, RD20)")
    if len(c385) != 1 or doc.t.count(c385[0] + "\n") != 1:
        raise SystemExit("PART R: the summary comment's first line (partH's end anchor, C16) did not stay byte for byte")

    # ── results ──
    t = doc.t
    L = t.split("\n")
    head_end = next(k for k, l in enumerate(L) if k > 0 and l and not l.startswith("#"))
    # partDV's top-level display-variable block (QF_RESTORE_CMD's, S108:7484-7490) is partDV's to retire
    dva = [k for k, l in enumerate(L) if l.startswith(DV_TOP)]
    dvb = [k for k, l in enumerate(L) if l.startswith('QF_RESTORE_CMD="')]
    if len(dva) != 1 or len(dvb) != 1 or not 0 < dvb[0] - dva[0] < 10:
        raise SystemExit("PART R: partDV's QF_RESTORE_CMD block is not where 5.18.108 left it")
    others = set(range(dva[0], dvb[0] + 1))

    def theirs(k, l):   # the header, the summary's names lines (partH's) and partDV's block
        return k < head_end or k in others or l.startswith('  echo "                    ') or l.startswith('echo "                    ')
    for f in sorted(RB_FUNCS_109):
        doc.must(f + "() {", 1, why=f"{f} defined once")
    for f in sorted(RB_FUNCS_108 - RB_FUNCS_109) + ["RB108"]:
        hits = [k + 1 for k, l in enumerate(L) if not theirs(k, l) and re.search(rf"\b{f}\b", l)]
        if hits:
            raise SystemExit(f"PART R: {f} is left outside the header, the summary's names lines and partDV's block: {hits[:4]}")
    for s, n in (("$(pb_para pre)", 4), ("$(pb_para deploy)", 1), ("$(pb_para rb)", 1), ("$(pb_para v1)", 1), ("$(pb_para sum)", 1),
                 ("    rb_pre109   #", 1), ("\nrb109\n", 1), ("then rb109   #", 1), ("RB_NOTHING=\"\"\n", 1), ("RB_NOTHING=1;", 1),
                 ('QF_INTERIM_SHA="' + INTERIM_SHA + '"   #', 1), (INTERIM_SHA, 1), ("qf_php rbn \"$PDD_IN\" \"$yh\"", 1),
                 ("  cih_main || note \"LK-RB0 the run's folder", 1), ("RB_BACK=\"", 1), ("RB_STAYS=\"", 1), ("$RB_BACK.", 4),
                 ("$RB_STAYS", 4), ("\"${RB_PRE_SAY:-the switches not read}\"", 1), ("rb_qw_note \"", 2), ('"$(rb_qw)"', 2),
                 ("  w=\"$(rb_qw)\"; RB_PRE_QW=\"$w\"\n", 1), (LOOP5, 5), ("for rbk in " + " ".join(ORDER) + "; do", 2),
                 ("rb_show \"$k\" off", 2), ("rb_show \"$k\" repair", 1), ('"$(rb_var "$k" "$how")"', 1), ('$(rb_var "$rbk" off)"', 1),
                 ('  echo "      $(rb_var "$1" "$2")"   # printed, never run (RB109)\n', 1),
                 ("rb_show() {\n  echo\n  echo \"      $(rb_var", 1)):
        doc.must(s, n, why="the rollback's structure")
    for s in QW_LINES:
        doc.must(s, 1, why="the tax-text reader as the derivation's model of it (RD24)")
    doc.must("  lk_ok \"$1\" && [ \"$(kv \"$1\" \"$(rb_fld \"$2\")ctl\")\" = \"ok\" ] || { printf 'unread'; return 0; }", 1,
             why="rb_kq: a key is read only where its own field's control held")
    for k, v in list(DV_OFF.items()) + list(DV_REPAIR.items()):
        doc.must('printf \'%s\' "$' + v + '"', 1, why=f"{v} expanded once, in rb_var (HANDOFF's name)")
    for k in ORDER:
        doc.must(f"    off:{k}) printf '%s' \"${DV_OFF[k]}\" ;;", 1, why="rb_var maps each key to its own off command")
    for k in EVU:
        doc.must(f"    repair:{k}) printf '%s' \"${DV_REPAIR[k]}\" ;;", 1, why="rb_var maps E, V and U to their own repair")
    for v in ("$QF_RESTORE_CMD", "$QF_FULL_REPAIR_CMD", "$QF_FEES_REPAIR_CMD", "rb_qw_interim", "rb_qf_caps", "rb_qf_at",
              "INTERIM SENTENCE AFTER THE ROLLBACK", "rename the old ones back", "§QF.16 step 2", "NONE CAN TURN IT OFF",
              "CANNOT TURN IT OFF AFTERWARDS", "set_config CANNOT TURN IT OFF", "none can turn it off", "applied and removed no migration", "whose burst code is",
              "the Part QF switches not read", "Switching quote_fees_enabled off too"):
        doc.mustnot(v, why="a 5.18.108 rollback wording or a retired restore, found only in partR's places in S108 (RD7, RD23, RD31, RD39)")
    # every printed site takes the five in RD19's order: the one loop; text stands between two commands (rb_show's note)
    for name in ("rb_pre109", "rb109", "pb_para"):
        body = t[t.index(f"\n{name}() {{\n"):]
        body = body[:body.index("\n}\n")]
        if body.count(LOOP5) < 1 or any(f"for k in {k}" in body for k in ORDER[1:]):
            raise SystemExit(f"PART R: {name} does not take the five switches in RD19's order")
    # what this part wrote: no product or plan name, no new number or capitalised word, no write of a switch, comments
    # within 120 characters, nothing of a retired restore
    mine = "\n".join([new_blk.replace(oc, ""), MODE_NOTE, RB_LAST, MEANS_NEW, SUM_NEW, v1c, new_c])
    cat_names = set()
    for it in catp["items"]:
        for v in [it.get("name")] + list(it.get("match") or []) + ([it.get("plan")] if it.get("kind") == "kit" else []):
            if isinstance(v, str) and v.strip():
                cat_names.add(v.strip().lower())
    ml = mine.lower()
    if any(nm in ml for nm in cat_names):
        raise SystemExit("PART R: a name of the pin's catalogue is in partR's texts (the header's log rule; Z23)")
    nw = sorted(set(WORD.findall(mine)) - set(WORD.findall(ctx["src_text"])))
    if nw:
        raise SystemExit(f"PART R: capitalised words partR writes that 5.18.108's script never carried (Z23): {nw}")
    nn = sorted(set(NUM.findall(mine)) - set(NUM.findall(ctx["src_text"])))
    if nn:
        raise SystemExit(f"PART R: numbers of four or more digits partR writes that 5.18.108's script never carried: {nn}")
    for rx in ACT:
        if rx.search(mine):
            raise SystemExit(f"PART R: a switch after a verb, or given to --key, in partR's texts (K1): {rx.search(mine).group(0)!r}")
    long_c = [l[:60] for l in mine.split("\n") if l.lstrip().startswith("#") and len(l) > 120]
    if long_c:
        raise SystemExit(f"PART R: comment lines over 120 characters in partR's texts: {long_c[:3]}")
    for s in ("QD25", "qf-wording-restore", "QF_RESTORE_CMD", "§QF.16", "QD30", "N-QF13 FIRST", "surcharge and plans",
              "un-archive", o7, "RB108", "rb108", "rb_pre108"):
        if s in mine:
            raise SystemExit(f"PART R: partR's texts hold {s!r}")
    ctx["qf_interim_sha"] = INTERIM_SHA
    ctx["rb109"] = {"order": ORDER, "qf": QF, "evu": EVU, "loop": LOOP5, "funcs": sorted(RB_FUNCS_109),
                    "retired": sorted(RB_FUNCS_108 - RB_FUNCS_109), "dv_off": DV_OFF, "dv_repair": DV_REPAIR,
                    "qw_fields": ["kt", "fp", "tl", "st", "one", "amt", "ref", "yh", "yhs"],
                    "qw_classes": ["absent", "fw", "fwamt", "o9", "interim", "legacy", "other"],
                    "statement": ("RB_BACK", "RB_STAYS")}
    na = ctx.setdefault("named_ahead", [])
    if ("EVU-B1", "partEVU") not in na:
        na.append(("EVU-B1", "partEVU"))
