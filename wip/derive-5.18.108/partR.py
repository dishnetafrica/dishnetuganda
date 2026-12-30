# Part R — the rollback (root docs/77 §QF.15.3 QD14, QD15, QD16, QD17, QD27, QD29, QD30; §QF.15.4): it writes nothing;
# Part QF's two switches go off before it, by the owner's own commands; no drain. Carried from wip/derive-5.18.107/partR.py,
# whose edits are spent (they turned 5.18.106's rollback into 5.18.107's); what is reused is its shape and its Git
# assertions, re-pointed (wip/derive-5.18.108/MAP.md, partR). The RB block 5.18.107's derivation wrote — from its header
# to Part V's — is replaced whole:
#   retired (QD15: 771a3c1's burst code is the pin's byte for byte, asserted below, so no mark waits that 5.18.107's worker
#   cannot gather): RBSW_PHP, rb_switch, rb_drain, rb_bd_say, rb_bd_ids, rb_bd_zero, rb_bd_staff, pb_ready and its four
#   calls, PB_SW/PB_BD/PB_AT, RB_DRAIN, the dated drain reading, §K's rule and way out, BD_A in V1's headline; RB-X (rb_x_say
#   and the rbn mode's wa_no_ai/wa.no_ai_alert counts: 771a3c1 reads the list and processes the alert itself); K's and Q's
#   off commands (771a3c1's own switches, kept by the rollback).
#   rb_pre108 (QD14, QD16, QD17, QD29, QD30), before ROLLBACK is typed, read-only, never a refusal: LK-RB0 carried byte
#   for byte (keepcheck's RB0 anchor); Part QF's two switches as NS-G1 judges them on LK-RB0 (rb_kq) and, where either reads
#   on or cannot be read, in capitals, the owner's own commands — connection_quote_full_enabled 0, then quote_fees_enabled
#   0, 5.18.108's set_config, each alone, a line of text between, each logging in $OUT; the three tax texts as the workers
#   read them (RBQW_PHP through the pin's PluginConfig::read: one word per key, never a value) and, where they are not all
#   QF-O12's interim sentence or cannot be read, QD25's restore, its own command; the settings text against v10, a plain
#   note; the open YES windows (the rbn mode, repurposed: counts only, with a positive control); the plans after §QF.16
#   step 2, a note. RB_PRE_SAY carries the two switches into the ROLLBACK prompt; RB_PRE_QW the texts into pb_para.
#   rb108 (QD14, QD16): rb107 without RB-X and the drain, with Part QF's two switches read after the put-back — in
#   capitals, by place, with the repair (5.18.108's own set_config from the release commit against the data folder, each
#   command alone) where either reads on or cannot be read; a note, never a FAIL.
#   pb_para: the tools reading narrowed to tools/set_config.php, the one file that decides the commands; the off pair
#   worded from it, with the repair beside a command not worded as running; QD25's restore; the site's own sentence.
#   The four "what stays / what comes back" texts — the rollback-mode note, RB's last note, the summary's "what it means"
#   and its rollback paragraph — rewritten for a rollback to 771a3c1; the rollback paragraph carries QD32 (a Part QF fault
#   is remedied by the full switch alone), QD27 (a rollback further back is that release's own script and its own steps,
#   unnamed) and QD30 (the plans after §QF.16 step 2, and step 2's undo in its order).
# The display variables the new text expands — QF_FULL_OFF_CMD, QF_FEES_OFF_CMD, QF_RESTORE_CMD, QF_FULL_REPAIR_CMD,
# QF_FEES_REPAIR_CMD — are partDV's, which runs next and assigns them: partR carries 5.18.107's owner_cmds byte for byte
# for partDV to rewrite. No product name, plan name, amount, phone number or person's name is written by this part.
import hashlib, re
from d108lib import git, sha_at

OLD_HEAD = "# ── 5.18.107: the rollback writes nothing; §K's drain before it (RB107; root docs/76 §T.7) "
VN_HEAD = "# ── 5.18.104: Part V's checks — the voice notes (VN) and the acknowledgement (VA)"
RB_FUNCS_107 = {"rb_switch", "rb_drain", "rb_bd_say", "rb_bd_ids", "rb_bd_zero", "rb_bd_staff", "rb_kq", "owner_cmds",
                "rb_x_say", "rb_pre107", "rb107", "pb_tool", "pb_word", "pb_ready", "pb_para"}
RB_FUNCS_108 = {"rb_qw", "rb_qw_say", "rb_qw_interim", "rb_kq", "rb_qf_at", "rb_qf_caps", "owner_cmds", "rb_pre108",
                "rb108", "pb_tool", "pb_word", "pb_para"}
QF_KEYS = ["connection_quote_full_enabled", "quote_fees_enabled"]          # QD14's order: the full switch off first
TEXT_KEYS = ["ai_fact_kit_taxes", "ai_fact_prices", "connection_quote_tax_line"]   # QD25 / §QF.16 step 6's three texts
# QD15: the files whose sameness at 771a3c1 and the pin retires the drain (and the switch's reader)
SAME_BURST = ["lib/BurstMerge.php", "lib/SalesFollowupLadder.php", "tools/sales_followup.php", "lib/PluginConfig.php"]
WORKER = "workers/AiReplyWorker.php"
BURST_HEAD = "    // ── 5.18.107 (root docs/76 §W.1): one reply to a burst of typed messages, Uganda only"
INTERIM_SHA, INTERIM_BYTES = "bd5a8cbf75be", 142                            # QF-O12's interim sentence (docs/07, 11 Dec)
V10_SHA = "fb5bf654fb7f"                                                    # QD17: v10, 5,945 bytes (docs/07, 30 Nov)
UNMANAGED = "is not one of the settings this tool manages."
CLEAR_PARSE = "$clear    = in_array('--clear', $args, true);"
ORDER_REFUSAL = "Not yet: connection_quote_full_enabled is on. Switch it off first, then this. Nothing was saved."
IMPLODE = "implode(\"\\n\", array_map(static fn($m) => (string)($m['body'] ?? ''), "
# the YES window as the pin's worker reads it (QD29): its default, its hours rule, its row and its age
YES_FACTS = ["public const QF_YES_HOURS = 72;",
             "$hours = (preg_match('/^\\d+$/', $hrs) && (int)$hrs >= 1 && (int)$hrs <= 168) ? (int)$hrs : self::QF_YES_HOURS;",
             "AND role = 'assistant' AND \" . \\VoiceAck::metaHas('metadata', '\"cq\":')",
             "if ($t < time() - $hours * 3600) return null;"]
UTC_RULE = "preg_match('/(Z|[+-]\\d{2}:?\\d{2}|UTC|GMT)$/i', $s)"

# ── the new RB block (bash). __B7__ is 771a3c1, read from ctx ──
NEW_HEAD = r"""# ── 5.18.108: the rollback writes nothing; Part QF's switches off before it, no drain (RB108; root docs/77 §QF.15.3 QD14) ──
# The rollback — --rollback, and V1's automatic one — puts __B7__ (5.18.107) back through do_rollback (git checkout, the
# documented deploy, stamp_copy on COPY_MARK, RB_COPY_AT) and writes nothing: no switch tool, no set_config, no off-hook,
# no key, at either call site, and nothing blocks it — a reading is said, never a refusal. No drain before it (root
# docs/77 §QF.15.3 QD15): lib/BurstMerge.php and the worker's burst code are __B7__'s byte for byte at the pin (the
# derivation asserts it), so a mark written under 5.18.108 is gathered by 5.18.107's worker, and K, Q and W.1 — all
# 5.18.107's own — stay as found. What 5.18.108 leaves that 5.18.107 cannot undo: Part QF's two switches, which __B7__'s
# set_config does not manage (it refuses either key as not one of its settings, --clear included) — so, before the
# rollback, the owner turns them off with 5.18.108's own set_config, connection_quote_full_enabled first (5.18.108's
# refuses the other order), each command alone, each with its own log in $OUT (QD14); and the switch-on wording, which
# QD25's restore puts back. A switch left on through a rollback blocks every redeploy (NS-G1) until 5.18.108's own
# set_config, run from the release commit against the data folder, turns it off: rb108 prints that repair. Never a hand
# edit of one file — the store row would stay on.
#   rb_pre108 — before ROLLBACK is typed, read-only, never a refusal (below).
#   rb108 — after the put-back, read-only (below); the RB checks it sits among are 5.18.107's, reworded to __B7__.
#   pb_para — before PUTBACK_CMD, wherever a message prints the put-back by hand (below).
RB_PRE_SAY=""; RB_PRE_QW=""
QF_INTERIM_SHA="bd5a8cbf75be"   # QF-O12's interim sentence of 11 Dec in the three tax texts: its sha256 prefix (scripts/qf-wording.php's QW_INTERIM, from Git; root docs/77 §QF.16 step 6), never the text
# RBQW_PHP — Part QF's three tax texts and connection_quote_yes_hours as the workers read them: PINROOT LIVEROOT DATADIR
# PREFIX — the pin's lib/PluginConfig.php (P3B_PIN's copy, from Git), PluginConfig::read over the LIVE plugin root and data
# folder (read() writes nothing; the vault where the plugin itself finds it), then one word per key — "interim" (its
# sha256 prefix is PREFIX: QF-O12's interim sentence), "other", "empty" or "unset", never a value — and the YES window's
# hours by the worker's own rule (a whole number 1–168, else 72): "qw=read kt=… fp=… tl=… yh=… yhs=set|default|
# default(unusable)", or "qw=unread(<why>)" — a read that returned no key at all is not a reading. PHP 7.4 syntax.
RBQW_PHP="$(cat <<'PHP'
try {
    [$pin, $live, $data, $sha] = [(string)($argv[1] ?? ''), (string)($argv[2] ?? ''), (string)($argv[3] ?? ''), (string)($argv[4] ?? '')];
    @ini_set('error_log', '/dev/null');
    if (!preg_match('/^[0-9a-f]{12}$/', $sha)) { echo 'qw=unread(no-prefix)'; exit(0); }
    require_once $pin . '/lib/PluginConfig.php';
    $c = PluginConfig::read($live, $data);
    if (!is_array($c) || $c === []) { echo 'qw=unread(no-keys)'; exit(0); }
    $w = function ($v) use ($sha): string {
        if ($v === null) return 'unset';
        if (!is_scalar($v)) return 'other';
        $s = (string)$v;
        if (trim($s) === '') return 'empty';
        return substr(hash('sha256', $s), 0, 12) === $sha ? 'interim' : 'other';
    };
    $h = is_scalar($c['connection_quote_yes_hours'] ?? null) ? trim((string)$c['connection_quote_yes_hours']) : '';
    $ok = preg_match('/^\d+$/', $h) && (int)$h >= 1 && (int)$h <= 168;
    echo 'qw=read kt=', $w($c['ai_fact_kit_taxes'] ?? null), ' fp=', $w($c['ai_fact_prices'] ?? null),
         ' tl=', $w($c['connection_quote_tax_line'] ?? null), ' yh=', $ok ? (int)$h : 72,
         ' yhs=', $ok ? 'set' : ($h === '' ? 'default' : 'default(unusable)');
} catch (Throwable $e) { echo 'qw=unread(', get_class($e), ')'; }
PHP
)"
# rb_qw — RBQW_PHP's line, as the book's owner (read-only): "qw=read …" only through a working reading — the pin's code
# present (P3B_PIN), the read returned keys — else "qw=unread(<why>)"
rb_qw() {
  local o
  [ -n "${P3B_PIN:-}" ] || { printf 'qw=unread(the pin is not staged: %s)' "${P3B_WHY:-?}"; return 0; }
  [ -n "${DB_OWNER:-}" ] || { printf 'qw=unread(the owner of plugin.sqlite3 is not known)'; return 0; }
  o="$(docker exec -u "$DB_OWNER" "$CONTAINER" php -d display_errors=stderr -d log_errors=0 -d opcache.enable_cli=0 -r "$RBQW_PHP" "$P3B_PIN" "$IN_CONTAINER" "$PDD_IN" "$QF_INTERIM_SHA" 2>/dev/null </dev/null)"
  case "$o" in
    "qw=read kt="*" fp="*" tl="*" yh="*" yhs="*) printf '%s' "$o" ;;
    *) printf 'qw=unread(%s)' "$(printf '%s' "${o:-no answer}" | sed 's/^qw=unread(\(.*\))$/\1/' | tr -c 'A-Za-z0-9_=:.,()?-' '_' | cut -c1-60)" ;;
  esac
}
rb_qw_say() { printf 'ai_fact_kit_taxes %s, ai_fact_prices %s, connection_quote_tax_line %s' "$(kv "$1" kt)" "$(kv "$1" fp)" "$(kv "$1" tl)"; }   # rb_qw_say LINE — the three words, never a value
rb_qw_interim() { case "$1" in "qw=read "*) [ "$(kv "$1" kt)" = "interim" ] && [ "$(kv "$1" fp)" = "interim" ] && [ "$(kv "$1" tl)" = "interim" ] ;; *) return 1 ;; esac; }   # rb_qw_interim LINE — all three QF-O12's interim sentence
__KQ__# rb_qf_at LKLINE KEY — the places where KEY reads on, by letter (p, d, k, s joined by +), from the reading's ns=; nothing
# when it reads off there
rb_qf_at() { local x; x=",$(kv "$1" ns),"; x="${x#*,"$2":}"; printf '%s' "${x%%,*}"; }
# rb_qf_caps LKLINE Q1 Q2 — Part QF's switches that do not read off (Q1 connection_quote_full_enabled's, Q2
# quote_fees_enabled's rb_kq word), in capitals: each with the places it reads on in, or that it could not be read
rb_qf_caps() {
  local k q out="" sep=""
  for k in connection_quote_full_enabled quote_fees_enabled; do
    case "$k" in connection_quote_full_enabled) q="$2" ;; *) q="$3" ;; esac
    case "$q" in
      off) continue ;;
      on) out="$out$sep$k READS ON IN $(rb_qf_at "$1" "$k")" ;;
      *) out="$out$sep$k COULD NOT BE READ" ;;
    esac
    sep="; "
  done
  printf '%s' "$out"
}
__OC__"""

PRE108 = r"""# rb_pre108 — before ROLLBACK is typed (root docs/77 §QF.15.3 QD14; read-only, never a refusal), in order: LK-RB0 as before
# — the ladder's keys in the four places under the kept LK key (one of this run's own when the deploy's key file is not
# there), the rows rb108 judges "never fell" against, and the tool's show and the settings text on a copy (the pin's
# code); then 1. Part QF's two switches as NS-G1 judges them on LK-RB0 (rb_kq): where either reads on or cannot be read,
# in capitals, the owner's own commands with 5.18.108's set_config — connection_quote_full_enabled 0, then
# quote_fees_enabled 0, each alone, a line of text between, each with its own log in $OUT (QD14); 2. the three tax texts
# as the workers read them (rb_qw), one word per key: where they are not all QF-O12's interim sentence, or cannot be
# read, QD25's restore, its own command (QD14, QD25); 3. the settings text against v10, a plain note — v10 is
# 5.18.107's own (QD17); 4. the open YES windows, counts only, with their control (QD29); 5. the plans after §QF.16
# step 2, and step 2's undo, a note (QD30). The operator is never told to change anything while this script waits at
# the ROLLBACK prompt: every alternative is to answer anything but ROLLBACK, run the command alone, then run the rollback
# again — each command printed alone on its own line, never run by this script, never in one block with the rollback
# command (root docs/44 §16.9). RB_PRE_SAY carries the two switches into the ROLLBACK prompt; RB_PRE_QW the texts'
# reading into the put-back paragraph.
rb_pre108() {
  local o sub="" q1 q2 w yh yhs
  hdr "B. Before ROLLBACK: the ladder, Part QF's switches and texts as they stand (LK-RB0, RB108; read-only — the rollback writes nothing and keeps every switch; root docs/77 §QF.15.3 QD14)"
__LK__  # 1 — Part QF's two switches, as NS-G1 judges them on LK-RB0: connection_quote_full_enabled first (5.18.108's set_config
  #     refuses quote_fees_enabled off while it reads on)
  q1="$(rb_kq "${LK_RB0:-}" connection_quote_full_enabled)"; q2="$(rb_kq "${LK_RB0:-}" quote_fees_enabled)"
  RB_PRE_SAY="Part QF as LK-RB0 read it: connection_quote_full_enabled $q1, quote_fees_enabled $q2; K, Q and W.1 kept as they are"
  if [ "$q1" = "off" ] && [ "$q2" = "off" ]; then
    note "RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place (NS-G1's rule, on LK-RB0; its control held): nothing of Part QF's to turn off before the rollback"
  else
    if owner_cmds; then
      note "$(rb_qf_caps "${LK_RB0:-}" "$q1" "$q2") (NS-G1'S RULE, ON LK-RB0): ONCE $BASELINE_VERSION'S TOOLS ARE INSTALLED NONE CAN TURN IT OFF, AND A REDEPLOY REFUSES WHILE IT READS ON. ANSWER ANYTHING BUT ROLLBACK BELOW — NOTHING HAS BEEN CHANGED — TURN PART QF OFF NOW WITH $EXPECTED_VERSION'S OWN set_config, connection_quote_full_enabled FIRST, EACH ITS OWN COMMAND, ALONE, EACH WITH ITS OWN LOG IN $OUT, THEN RUN THE ROLLBACK AGAIN (root docs/77 §QF.15.3 QD14):"
      case "+$(rb_qf_at "${LK_RB0:-}" connection_quote_full_enabled)+$(rb_qf_at "${LK_RB0:-}" quote_fees_enabled)+" in *[+]p[+]*|*[+]d[+]*) note "RB108 THE COMMANDS BELOW WRITE k AND s ONLY: WHERE A SWITCH READS ON IN p OR d, SEND THE LOG FILE BEFORE ANYTHING ELSE — RUNNING THE ROLLBACK AGAIN WILL READ IT ON AGAIN (root docs/77 §QF.15.3 QD14)" ;; esac
      if [ "$q1" != "off" ]; then
        echo
        echo "      $QF_FULL_OFF_CMD"   # printed, never run (RB108)
        echo
        note "RB108 it prints the line \"  connection_quote_full_enabled = 0\" once it has saved; without that line take nothing as saved"
      fi
      if [ "$q2" != "off" ]; then
        [ "$q1" = "off" ] || echo "  then quote_fees_enabled, its own command, alone — refused, with nothing saved, until the line above has been printed:"
        echo
        echo "      $QF_FEES_OFF_CMD"   # printed, never run (RB108)
        echo
        note "RB108 it prints the line \"  quote_fees_enabled = 0\" once it has saved; without that line take nothing as saved"
      fi
    else note "$(rb_qf_caps "${LK_RB0:-}" "$q1" "$q2") (NS-G1'S RULE, ON LK-RB0): $BASELINE_VERSION'S TOOLS CANNOT TURN IT OFF AFTERWARDS — NO COMMAND CAN BE PRINTED: THE OWNER OF plugin.sqlite3 OR THE DATA FOLDER IS NOT KNOWN"; fi
  fi
  # 2 — the three tax texts, as the workers read them (QD14, QD25): one word per key, never a value
  w="$(rb_qw)"; RB_PRE_QW="$w"
  if rb_qw_interim "$w"; then
    note "RB108 the three tax texts read QF-O12's interim sentence as the workers read them ($(rb_qw_say "$w"); its sha256 prefix $QF_INTERIM_SHA): nothing to restore"
  else
    case "$w" in
      "qw=read "*) note "THE THREE TAX TEXTS ARE NOT ALL QF-O12'S INTERIM SENTENCE AS THE WORKERS READ THEM ($(rb_qw_say "$w")): UNDER $BASELINE_VERSION THE SWITCH-ON WORDING NAMES FEES ITS QUOTATION LEAVES OUT (root docs/77 §QF.8.2). ANSWER ANYTHING BUT ROLLBACK BELOW — NOTHING HAS BEEN CHANGED — THEN, ONCE PART QF'S TWO SWITCHES READ OFF, PUT THE KEPT TEXTS BACK WITH root docs/77 §QF.15.3 QD25'S RESTORE, ITS OWN COMMAND, ALONE, THEN RUN THE ROLLBACK AGAIN:" ;;
      *) note "RB108 the three tax texts could not be read (${w#qw=}): if root docs/77 §QF.16 step 6's wording was saved, put the kept texts back before the rollback with QD25's restore, its own command, alone, once Part QF's two switches read off — answer anything but ROLLBACK below first (nothing has been changed), then run the rollback again:" ;;
    esac
    echo
    echo "      $QF_RESTORE_CMD"   # printed, never run (RB108)
    echo
    note "RB108 it shows the texts now and the kept copy, lengths and sha256 only, and asks you to type RESTORE; it refuses, changing nothing, while a deploy script runs — so answer this question first — and where there is no kept copy (the switch-on wording was never saved). It logs in $OUT and in its own /root/dnb-sales/qf-wording-restore-<UTC>.log. Then put the two Knowledge Base rows back on the AI Knowledge Base screen, from the kept file it names (root docs/77 §QF.16)"
  fi
  # 3 — the settings text, as LK-RB0's copy read it (QD17): v10 is 5.18.107's own
  case "${RB_PRE_TXT:-}" in
    v10) note "RB108 the settings text reads v10 as the workers read it (its sha256 prefix the recorded $SA_TXT_V10): v10 is $BASELINE_VERSION's own — nothing to restore" ;;
    *) note "RB108 the settings text does not read v10 as the workers read it (${RB_PRE_TXT:-not read}): a note — v10 is $BASELINE_VERSION's own, and the rollback changes nothing of it; this script prints no command that writes bot_custom_instructions" ;;
  esac
  # 4 — the open YES windows (QD29), read-only on the live book: counts only, with their control
  yh="$(kv "$w" yh)"; yhs="$(kv "$w" yhs)"
  case "$yh" in ''|*[!0-9]*) yh=72; yhs="not read, so 72, the default" ;; esac
  o="$(qf_php rbn "$PDD_IN" "$yh")"
  case "$o" in
    "nyes=absent"*) note "RB108 the open YES windows: the book has no wa_messages table — not counted" ;;
    nyes=*" ctl=0 "*) note "RB108 the open YES windows are INDETERMINATE: no reply of the assistant's at all in the last $yh hours (connection_quote_yes_hours: $yhs), so a count of $(kv "$o" nyes) says nothing" ;;
    nyes=*) note "RB108 the open YES windows: $(kv "$o" nyes) of the assistant's $(kv "$o" ctl) replies in the last $yh hours (connection_quote_yes_hours: $yhs) carry a quotation record (cq), in $(kv "$o" convs) conversation(s)$( [ "$(kv "$o" unparsed)" = "0" ] || echo "; $(kv "$o" unparsed) whose time does not parse, not counted") — under $BASELINE_VERSION, as under $EXPECTED_VERSION with connection_quote_full_enabled off, a YES or a payment claim to these is answered by the model and handed to no one. A note: counts only" ;;
    *) note "RB108 the open YES windows could not be counted (${o:-not read})" ;;
  esac
  # 5 — the plans after root docs/77 §QF.16 step 2 (QD30), a note: this script reads and writes nothing in uCRM
  note "RB108 if root docs/77 §QF.16 step 2 was done: $BASELINE_VERSION reads a plan's isActive only, never archived, so after the rollback the renamed, archived old plans are listed again beside the new ones — in the assistant's plan list and, up to 10 minutes later (public_prices_cache.json), the public price feed. The remedy is step 2's undo, in uCRM, by the owner, in its order: first take the exact names off the new plans — deleted where no service uses them, otherwise renamed and archived — and only then rename the old ones back and un-archive them; never archiving alone, which $BASELINE_VERSION and the staff summary ignore (QD30). This script reads and changes nothing in uCRM; a note, never a refusal"
  return 0
}
"""

RBC = r"""# rb108 — RB108 (root docs/77 §QF.15.3 QD14, QD16), after the put-back, read-only: master as __B7__ has it; LK-RB1 — the
# ladder's keys through the pin-only reader, the installed tool's show and the rows as before the rollback (against
# LK-RB0, or in V1's automatic rollback, which takes no LK-RB0, the deploy's LK-B1); Part QF's two switches read again —
# where either reads on or cannot be read, in capitals, the places, and the repair: 5.18.108's own set_config from the
# release commit against the data folder (it writes the KYC file and the store row together), each command alone, never
# a hand edit of one file; the three tax texts read again — where they are not all QF-O12's interim sentence, in capitals,
# QD25's restore, its own command; LM-RB1, 5.18.105's masked lines still in place; then Part V's, Part O's and Part P's
# notes. No drain (QD15). Reports; never stops.
# RB_NOTHING — set only by --rollback when the container already served __B7__ as the run began (nothing to roll back:
# a completed rollback checked again, or a by-hand put-back checked). That run types no ROLLBACK and puts nothing back,
# so it takes no LK-RB0 and LK-RB1 — judged across the put-back, against LK-RB0 — has no before to compare with. A
# reading taken by this run itself, moments before the "after" one, would bracket no rollback, and an ok over it would
# claim a kept switch nobody observed. So rb108 says plainly that the three comparisons (the keys, the tool's show, the
# rows) are not judged, with the ladder as it reads now for the record; master, Part QF's switches and LM-RB1 are
# absolute and run as on every path. No rollback writes anything (root docs/77 §QF.15.3 QD14).
"""

RB108_QF = r"""  # Part QF's two switches after the put-back (root docs/77 §QF.15.3 QD14): NS-G1's rule on a fresh reading; where either
  # reads on or cannot be read, in capitals, the places and the repair, each command alone — a note, never a FAIL
  o="$(lk_read)"
  q1="$(rb_kq "$o" connection_quote_full_enabled)"; q2="$(rb_kq "$o" quote_fees_enabled)"
  if [ "$q1" = "off" ] && [ "$q2" = "off" ]; then
    note "RB108 connection_quote_full_enabled and quote_fees_enabled read off in every place after the rollback (NS-G1's rule, its control held): Part QF leaves nothing on, and a later --redeploy is not refused for them"
  else
    note "$(rb_qf_caps "$o" "$q1" "$q2") AFTER THE ROLLBACK (NS-G1'S RULE; p <plugin>/data/config.json, d <data>/config.json, k <data>/kyc_config.json, s THE STORE ROW): $BASELINE_VERSION'S set_config CANNOT TURN IT OFF — IT IS NOT ONE OF THE SETTINGS THAT TOOL MANAGES — AND A REDEPLOY OF $EXPECTED_VERSION REFUSES WHILE IT READS ON. THE REPAIR IS $EXPECTED_VERSION'S OWN set_config, FROM THE RELEASE COMMIT, AGAINST THE DATA FOLDER: IT WRITES THE KYC FILE AND THE STORE ROW TOGETHER. NEVER A HAND EDIT OF ONE FILE — THE STORE ROW WOULD STAY ON. connection_quote_full_enabled FIRST, EACH ITS OWN COMMAND, ALONE, EACH WITH ITS OWN LOG IN $OUT (root docs/77 §QF.15.3 QD14):"
    case "+$(rb_qf_at "$o" connection_quote_full_enabled)+$(rb_qf_at "$o" quote_fees_enabled)+" in *[+]p[+]*|*[+]d[+]*) note "RB108 THE REPAIR WRITES k AND s ONLY: WHERE A SWITCH READS ON IN p OR d AS WELL, SEND THE LOG FILE BEFORE ANYTHING ELSE — THIS SCRIPT NEVER WRITES EITHER" ;; esac
    if owner_cmds; then
      if [ "$q1" != "off" ]; then
        echo
        echo "      $QF_FULL_REPAIR_CMD"   # printed, never run (RB108)
        echo
        note "RB108 it prints the line \"  connection_quote_full_enabled = 0\" once it has saved; without that line take nothing as saved"
      fi
      if [ "$q2" != "off" ]; then
        [ "$q1" = "off" ] || echo "  then quote_fees_enabled, its own command, alone — refused, with nothing saved, until the line above has been printed:"
        echo
        echo "      $QF_FEES_REPAIR_CMD"   # printed, never run (RB108)
        echo
        note "RB108 it prints the line \"  quote_fees_enabled = 0\" once it has saved; without that line take nothing as saved"
      fi
      note "RB108 then $( [ "$MODE" = "rollback" ] && echo "after the quarantine's own --check (next, at the end of this log), the --redeploy printed there reads NS-G1 at its stage A before it asks you to type DEPLOY — answer anything but DEPLOY there if you only want that reading (by then it has taken its backup and begun its state file) —" || echo "send this log file first: this automatic rollback prints no further command, and a later --redeploy reads NS-G1 at its stage A before it asks you to type DEPLOY —") and send every log"
    else note "RB108 NO COMMAND CAN BE PRINTED: THE OWNER OF plugin.sqlite3 OR THE DATA FOLDER IS NOT KNOWN — send the log file"; fi
  fi
  # the three tax texts after the put-back (root docs/77 §QF.15.3 QD14, QD25; the derivation's review, S4): where they are not
  # all QF-O12's interim sentence the switch-on wording is live under $BASELINE_VERSION — in capitals, with QD25's restore,
  # its own command, alone; read-only, one word per key, never a value
  w="$(rb_qw)"
  if rb_qw_interim "$w"; then
    note "RB108 the three tax texts read QF-O12's interim sentence after the rollback ($(rb_qw_say "$w")): nothing to restore"
  else
    case "$w" in
      "qw=read "*) note "THE THREE TAX TEXTS ARE NOT ALL QF-O12'S INTERIM SENTENCE AFTER THE ROLLBACK ($(rb_qw_say "$w")): UNDER $BASELINE_VERSION THE SWITCH-ON WORDING NAMES FEES ITS QUOTATION LEAVES OUT (root docs/77 §QF.8.2) — ONCE THIS RUN HAS ENDED AND BEFORE ANY --redeploy, PUT THE KEPT TEXTS BACK WITH QD25'S RESTORE, ITS OWN COMMAND, ALONE:" ;;
      *) note "RB108 the three tax texts could not be read after the rollback (${w#qw=}): if root docs/77 §QF.16 step 6's wording was saved, put the kept texts back once this run has ended and before any --redeploy, with QD25's restore, its own command, alone:" ;;
    esac
    echo
    echo "      $QF_RESTORE_CMD"   # printed, never run (RB108, after the put-back)
    echo
    note "RB108 it shows the texts now and the kept copy, lengths and sha256 only, and asks you to type RESTORE; it refuses, changing nothing, while a deploy script runs and where there is no kept copy (the switch-on wording was never saved). It logs in $OUT; then put the two Knowledge Base rows back on the AI Knowledge Base screen, from the kept file it names"
  fi
"""

PB = r"""# pb_tool REL — the installed REL, by sha256 on the host, against the pin's (PIN_SHA256S) and __B7__'s
# (PREV_CHANGED_SHA256S, Q-G1's constants): "pin", "base", "neither" (an edit by hand) or "unread" ($DEST or the file
# missing, or not hashable). Since 5.18.108 it reads tools/set_config.php alone, the one file that decides the commands
# the put-back paragraph prints (root docs/77 §QF.15.3 QD14): 5.18.107's other three tools files are kept by 5.18.108 and
# in neither list. No pin and no docker exec.
pb_tool() {
  local h p b
  [ -d "$DEST" ] && [ -e "$DEST/$1" ] || { printf 'unread'; return 0; }
  h="$(sha256sum "$DEST/$1" 2>/dev/null | cut -c1-64)"
  [ "${#h}" = "64" ] || { printf 'unread'; return 0; }
  p="$(printf '%s\n' "$PIN_SHA256S" | awk -v f="$1" '$2 == f { print $1 }')"
  b="$(printf '%s\n' "$PREV_CHANGED_SHA256S" | awk -v f="$1" '$2 == f { print $1 }')"
  if [ -n "$p" ] && [ "$h" = "$p" ]; then printf 'pin'; elif [ -n "$b" ] && [ "$h" = "$b" ]; then printf 'base'; else printf 'neither'; fi
}
pb_word() { case "$1" in pin) printf "the pin's" ;; base) printf "%s's" "${BASELINE_COMMIT:0:7}" ;; neither) printf 'neither (an edit by hand)' ;; *) printf 'not read' ;; esac; }   # pb_word READING — a tools reading as said
# pb_para pre|deploy|rb|v1|sum — the put-back paragraph (root docs/77 §QF.15.3 QD14), before PUTBACK_CMD wherever a
# message prints it: the tools reading made now (tools/set_config.php); Part QF's two switches where the run's latest LK
# reading reads either on or cannot read it — connection_quote_full_enabled 0, then quote_fees_enabled 0, each alone,
# each worded from tools/set_config.php, and beside a command not worded as running, that a refusal changes nothing and
# saves nothing, and the repair: 5.18.108's own set_config from the release commit against the data folder, its own
# command; QD25's restore, unless rb_pre108 read the three tax texts as QF-O12's interim sentence; then the site's own
# sentence. Text only, starting with a blank line: a stop message carries it, the summary prints it. It reads nothing
# under the run's folder and runs no docker exec: it runs in $( … ).
pb_para() {
  local s ws ref k q kq
  s="$(pb_tool tools/set_config.php)"
  case "$s" in pin) ws="runs" ;; base) ws="is refused (unmanaged)" ;; *) ws="may be refused" ;; esac
  printf '\n\n  BEFORE ANY PUT-BACK BY HAND (IT WRITES NOTHING): Part QF'"'"'s two switches off, connection_quote_full_enabled first, each its own command, alone, each with its own log in %s (root docs/77 §QF.15.3 QD14). tools/set_config.php installed now, by sha256 on the host against the pin'"'"'s and %s'"'"'s: %s.' "$OUT" "${BASELINE_COMMIT:0:7}" "$(pb_word "$s")"
  ref="${LK_AO_LINE:-${LK_RB0:-${LK_B1:-${LK_G1:-}}}}"
  for k in connection_quote_full_enabled quote_fees_enabled; do
    q="$(rb_kq "$ref" "$k")"
    [ "$q" = "off" ] && continue
    kq="$( [ "$q" = "on" ] && echo "reads on" || echo "cannot be read")"
    if owner_cmds; then
      printf '\n  %s %s (the run'"'"'s latest reading of the keys): once %s'"'"'s tools are installed none can turn it off. Its own command, alone, with its own log — it %s:' "$k" "$kq" "$BASELINE_VERSION" "$ws"
      case "$k" in connection_quote_full_enabled) printf '\n      %s' "$QF_FULL_OFF_CMD" ;; *) printf '\n      %s' "$QF_FEES_OFF_CMD" ;; esac
      printf '\n  It prints the line "  %s = 0" once it has saved; without that line take nothing as saved.' "$k"
      [ "$k" = "connection_quote_full_enabled" ] || printf ' It is refused, with nothing saved, until connection_quote_full_enabled = 0 has saved.'
      case "$ws" in
        runs) ;;
        *) printf ' A refusal changes nothing and saves nothing; the repair is %s'"'"'s own set_config from the release commit, against the data folder — it writes the KYC file and the store row together; never a hand edit of one file — its own command, alone:' "$EXPECTED_VERSION"
           case "$k" in connection_quote_full_enabled) printf '\n      %s' "$QF_FULL_REPAIR_CMD" ;; *) printf '\n      %s' "$QF_FEES_REPAIR_CMD" ;; esac
           printf '\n  It prints the line "  %s = 0" once it has saved.' "$k" ;;
      esac
    else printf '\n  %s %s: once %s'"'"'s tools are installed none can turn it off — no command can be printed: the owner of plugin.sqlite3 or the data folder is not known.' "$k" "$kq" "$BASELINE_VERSION"; fi
  done
  if rb_qw_interim "${RB_PRE_QW:-}"; then printf '\n  The three tax texts read QF-O12'"'"'s interim sentence (rb_pre108): nothing to restore.'
  else printf '\n  Then, only if root docs/77 §QF.16 step 6'"'"'s wording was saved, QD25'"'"'s restore of the kept tax texts, its own command, alone — it asks you to type RESTORE, refuses (changing nothing) while a deploy script runs or where there is no kept copy, and runs on %s'"'"'s tree and on %s'"'"'s alike:\n      %s\n  Then the two Knowledge Base rows back on the AI Knowledge Base screen, from the kept file it names.' "$EXPECTED_VERSION" "$BASELINE_VERSION" "$QF_RESTORE_CMD"; fi
  case "$1" in
    pre) printf ' (Stage A refused before the pin was staged: the keys were not read, so both switches'"'"' lines print.)' ;;
    deploy|v1) printf ' NS-G1 and NS-B1 read quote_fees_enabled and connection_quote_full_enabled off before the copy (K, Q and W.1 are kept as found), so nothing here needs repair unless a switch was changed during the run, which the header forbids.' ;;
    rb) printf ' rb_pre108 printed the off commands and the wording before ROLLBACK; if a switch was left on and %s'"'"'s tools are now installed, the repair — %s'"'"'s own set_config from the release commit, printed above beside a command that does not run — is the route that remains.' "$BASELINE_VERSION" "$EXPECTED_VERSION" ;;
  esac
}
"""

RBN_OLD = ("    case 'rbn':    // rbn PDD — RB-X's counts (root docs/76 §T.7 item 7), read-only on the live book, before and after a rollback:\n"
           "                   // wa_no_ai's active rows (nai=absent without the table) and the pending wa.no_ai_alert events\n"
           "        $p = $ro($a[0] . '/plugin.sqlite3');\n"
           "        echo 'nai=', $has($p, 'wa_no_ai') ? (int)$one($p, 'SELECT COUNT(*) FROM wa_no_ai WHERE active = 1') : 'absent',\n"
           "             ' nalert=', $has($p, 'events') ? (int)$one($p, \"SELECT COUNT(*) FROM events WHERE event_type = 'wa.no_ai_alert' AND status = 'pending'\") : 0;\n"
           "        break;\n")
RBN_NEW = r"""    case 'rbn':    // rbn PDD HOURS — 5.18.108 (root docs/77 §QF.15.3 QD29): the open YES windows before a rollback, read-only on
                   // the live book: the assistant's replies (wa_messages, out, role assistant) whose metadata carries a
                   // quotation record (cq, both forms the worker's metaHas reads), sent within HOURS — connection_quote_yes_hours
                   // as the workers read it, 72 by default, the worker's own rule — each sent_at read as UtcClock::parse
                   // reads it: nyes= those rows, convs= their conversations, ctl= every reply of the assistant's in the same
                   // window (the count's positive control), unparsed= rows whose time does not parse. Counts only: never an
                   // id, a phone or a text
        [$pdd, $h] = [(string)($a[0] ?? ''), (string)($a[1] ?? '')];
        if (!preg_match('/^\d+$/', $h) || (int)$h < 1 || (int)$h > 168) { echo '?hours'; exit(2); }
        $p = $ro($pdd . '/plugin.sqlite3');
        if (!$has($p, 'wa_messages')) { echo 'nyes=absent'; break; }
        $cut = time() - (int)$h * 3600;
        $st = $p->prepare('SELECT conversation_id, sent_at, CASE WHEN (metadata LIKE \'%"cq":%\' OR metadata LIKE \'%\\"cq\\":%\') THEN 1 ELSE 0 END AS cq'
                        . " FROM wa_messages WHERE direction = 'out' AND role = 'assistant' AND sent_at >= ?");
        $st->execute([gmdate('Y-m-d', $cut - 86400)]);
        $n = 0; $ctl = 0; $bad = 0; $cv = [];
        foreach ($st->fetchAll(PDO::FETCH_ASSOC) as $r) {
            $s = trim((string)($r['sent_at'] ?? ''));
            $t = $s === '' ? false : (preg_match('/(Z|[+-]\d{2}:?\d{2}|UTC|GMT)$/i', $s) ? strtotime($s) : strtotime($s . ' UTC'));
            if ($t === false || $t === 0) { $bad++; continue; }
            if ($t < $cut) continue;
            $ctl++;
            if ((int)$r['cq'] === 1) { $n++; $cv[(int)$r['conversation_id']] = 1; }
        }
        echo 'nyes=', $n, ' convs=', count($cv), ' ctl=', $ctl, ' hours=', (int)$h, ' unparsed=', $bad;
        break;
"""

# the "what stays / what comes back" texts (no product name, plan name or amount — QF.15.4 and the header's rule)
MODE_NOTE = ("  note \"after the rollback the code is $BASELINE_VERSION's again where $EXPECTED_VERSION changed it, and 5.18.105's masked "
    "lines stay masked under it (LM-RB1). The rollback writes nothing and keeps every switch as it is — no switch tool, no "
    "set_config, no off-hook; the steps of the sales follow-up that are on keep running (LK-RB0 below, LK-RB1 after), and K, "
    "Q and W.1 stay as found, $BASELINE_VERSION's own, whose burst code is $EXPECTED_VERSION's: nothing to drain (root docs/77 "
    "§QF.15.3 QD15). What stays: Part QF's two switches and its three settings — inert under $BASELINE_VERSION, whose "
    "set_config manages none of them, so a switch left on blocks every redeploy (NS-G1) until $EXPECTED_VERSION's own "
    "set_config turns it off (rb_pre108 prints the off pair before the rollback, RB108 the repair after it); the three "
    "classes $EXPECTED_VERSION adds, on disk, required by nothing $BASELINE_COMMIT has; the replies' quotation records and "
    "every hand-over already sent; the uCRM surcharge, plans and archives as the owner left them (no script writes uCRM); "
    "the three tax texts as they read (QD25's restore puts the kept ones back); the assistant-off list, 092 and v10 of the "
    "settings text, $BASELINE_VERSION's own; Part X's and Part K's closes (nothing reopens one). What comes back is "
    "$BASELINE_VERSION's — most of it already with Part QF's two switches off: its quotation without the fee lines or Reply "
    "YES; both fee products under HARDWARE as one-time, outside the quotation's totals; the staff summary counting the "
    "monthly fee as one-time; no YES or payment hand-over; the follow-up scan reading the assistant's whole replies, so a "
    "thread holding a full-layout quotation closes its enquiry follow-up as escalated (root docs/77 §QF.7.3) — and the one "
    "change of the copy with no switch: on Uganda the plans uCRM marks archived are back in the assistant's plan list and, "
    "up to 10 minutes later (public_prices_cache.json), the public price feed; after root docs/77 §QF.16 step 2 that is the "
    "renamed old plans beside the new ones, whose remedy is step 2's undo (QD30). The uCRM catalogue's settings and switch "
    "stay as an admin left them. A web-direct application is handled by $BASELINE_VERSION exactly as $EXPECTED_VERSION "
    "handles it, so the rollback adds none to quote in uCRM by hand (QC-RB2 counts them, for the record). Quotes already "
    "made in uCRM are not changed. The quotation summary's sign-off, the card's owner lists and every number, the quoting "
    "organization, the Cashbook, cash in hand and ECO Bank stay exactly as they are. A later deploy of $EXPECTED_VERSION goes "
    "with --redeploy. 5.18.95's security fixes stay; 5.18.94's documents too; master keeps 5.18.92's lock, main.php "
    "5.18.93's change and the retry job 5.18.91's gate\"")
RB_LAST = ("note \"RB the code is $BASELINE_VERSION's again where $EXPECTED_VERSION changed it, and nothing else moved: the rollback "
    "ran no switch tool, no set_config and no off-hook, applied and removed no migration — $EXPECTED_VERSION adds none — and "
    "wrote no key (root docs/77 §QF.15.3 QD14) — every step of the sales follow-up keeps running as its switch says, K, Q and "
    "W.1 stay as found, $BASELINE_VERSION's own, and 5.18.105's masked log lines stay masked (LM-RB1). Every close "
    "$EXPECTED_VERSION made stays (nothing reopens one), and so does every hand-over it sent. $ADDED_LEFT of the $N_ADDED "
    "files $EXPECTED_VERSION adds are on disk (deploy-hybrid.sh never deletes; counted above) — its three classes among "
    "them — named by nothing $BASELINE_COMMIT tracks (QC-RB1); Part QF's two switches and three settings stay, inert under "
    "$BASELINE_VERSION (RB108 above says where a switch reads on, with the repair). On Uganda the plans uCRM marks archived "
    "are back in the assistant's plan list and, up to 10 minutes later (public_prices_cache.json), the public price feed — "
    "after root docs/77 §QF.16 step 2, the renamed old plans beside the new ones, whose remedy is step 2's undo (QD30). ECO "
    "Bank, the uCRM catalogue's settings, the channel registry and every number's owner stay as they were (RB above). A14 of "
    "any later deploy needs the quarantine's --check begun after this rollback's copy (RB_COPY_AT), and a later deploy of "
    "$EXPECTED_VERSION goes with --redeploy, which NS-G1 refuses while either Part QF switch reads on\"")
MEANS_NEW = ("the steps that were on keep running, and K, Q and W.1 stay as the owner left them, $BASELINE_VERSION's own; "
    "5.18.105's masked lines stay masked (LM-RB1); every close $EXPECTED_VERSION made stays (nothing reopens one), and so "
    "does every hand-over it sent; Part QF's two switches and three settings stay, inert under $BASELINE_VERSION, whose "
    "set_config manages none of them (RB108 above says in capitals where a switch reads on, with the repair); the three "
    "classes $EXPECTED_VERSION adds stay on disk, required by no $BASELINE_VERSION file. What comes back is "
    "$BASELINE_VERSION's — most of it already with Part QF's switches off: its quotation without the fee lines or Reply YES, "
    "the fee products under HARDWARE as one-time, no YES or payment hand-over, the follow-up scan reading the assistant's "
    "whole replies — and, the one change of the copy with no switch, on Uganda the plans uCRM marks archived back in the "
    "assistant's plan list and, up to 10 minutes later (public_prices_cache.json), the public price feed: after root "
    "docs/77 §QF.16 step 2, the renamed old plans beside the new ones, whose remedy is step 2's undo (QD30).")
MEANS_OLD = ("the steps that were on keep running; 5.18.105's masked lines stay masked (LM-RB1); every close $EXPECTED_VERSION made "
    "stays (nothing reopens one); the assistant-off list and the nine classes stay, used by no $BASELINE_VERSION file, 092 "
    "stays, passed over by the migration runner once applied, and listed numbers get AI replies again (RB-X above); "
    "$(rb_bd_staff \"${RB_DRAIN:-bd=unread(rb107 made no reading)}\").")

SUM_START = ("  echo\n  pb_ready   # 5.18.107 (root docs/76 §T.7): the put-back paragraph's readings, in this shell\n"
             "  echo \"  Only if it is ever needed — the rollback, never pasted together with any other command (root docs/44 §16.9).\"\n")
SUM_END = "  echo \"      $PUTBACK_CMD\"\n"
SUM_NEW = r"""  echo
  echo "  Only if it is ever needed. A fault in Part QF after the switch-on — the quotation block, the fees or the YES"
  echo "  check — is remedied by switching off connection_quote_full_enabled alone, never by a rollback first (root docs/77"
  echo "  §QF.15.3 QD32): the assistant's quotation then goes to a colleague with a hand-over on each offer, and the FEES list"
  echo "  and the staff summary's monthly split stay right. Switching quote_fees_enabled off too brings back the defect this"
  echo "  release ends; both switches go off only before a rollback."
  echo
  echo "  The rollback, never pasted together with any other command (root docs/44 §16.9). First Part QF's two switches off"
  echo "  (root docs/77 §QF.15.3 QD14), connection_quote_full_enabled first — the command that is also the remedy above —"
  echo "  each its own command, alone, each with its own log in $OUT:"
  rbq1="$(rb_kq "${LK_AO_LINE:-${LK_B1:-${LK_G1:-}}}" connection_quote_full_enabled)"; rbq2="$(rb_kq "${LK_AO_LINE:-${LK_B1:-${LK_G1:-}}}" quote_fees_enabled)"
  if [ "$rbq1" = "off" ] && [ "$rbq2" = "off" ]; then
    echo "  both read off in every place by the run's latest reading of the keys — nothing to switch off now."
  elif owner_cmds; then
    echo "  connection_quote_full_enabled $rbq1, quote_fees_enabled $rbq2 by the run's latest reading of the keys (a switch"
    echo "  already off, set to 0 again, stays off). It prints the line \"  connection_quote_full_enabled = 0\" once it has saved:"
    echo "      $QF_FULL_OFF_CMD"
    echo "  then quote_fees_enabled, refused, with nothing saved, until that line has been printed:"
    echo "      $QF_FEES_OFF_CMD"
  else
    echo "  connection_quote_full_enabled $rbq1, quote_fees_enabled $rbq2: no command is printed — the owner of plugin.sqlite3"
    echo "  (DB_OWNER) or the data folder is not known; a settings write runs as that user, never as root."
  fi
  echo "  Then, only if root docs/77 §QF.16 step 6's wording was saved, its restore (QD25): the rollback below reads the three"
  echo "  tax texts first and prints it, in capitals, where they are not QF-O12's interim sentence."
  echo "  If root docs/77 §QF.16 step 2 was done: $BASELINE_VERSION reads a plan's isActive only, never archived, so it lists the"
  echo "  renamed, archived old plans again beside the new ones — in the assistant's plan list and, up to 10 minutes later"
  echo "  (public_prices_cache.json), the public price feed. The remedy is step 2's undo, in uCRM, in its order: first take"
  echo "  the exact names off the new plans — deleted where no service uses them, otherwise renamed and archived — and only"
  echo "  then rename the old ones back and un-archive them; never archiving alone, which $BASELINE_VERSION and the staff"
  echo "  summary ignore (QD30)."
  echo "  Then $BASELINE_VERSION ($BASELINE_COMMIT) back — it asks you to type ROLLBACK before it changes anything. Before you"
  echo "  type it, it reads Part QF's two switches and the three tax texts, the settings text and the open YES windows"
  echo "  (rb_pre108), and says in capitals what to run first; it is never refused for it. It writes nothing and keeps every"
  echo "  switch as it is — K, Q and W.1 among them, $BASELINE_VERSION's own, whose burst code is $EXPECTED_VERSION's, so"
  echo "  nothing is drained. Then $BASELINE_VERSION is put back and checked (RB108: LK-RB1, Part QF's two switches — in"
  echo "  capitals, with the repair, where either reads on — the three tax texts again, in capitals, with QD25's restore,"
  echo "  where they are not all QF-O12's interim sentence — and LM-RB1, 5.18.105's masked lines still in place). Every close"
  echo "  $EXPECTED_VERSION made stays (nothing reopens one), and so does every hand-over it sent. The uCRM catalogue's"
  echo "  settings stay as they are, and no script writes uCRM. Quotes already made in uCRM are not changed, and the $N_ADDED"
  echo "  files $EXPECTED_VERSION adds stay on disk, named by nothing $BASELINE_COMMIT tracks. The summary's sign-off, the"
  echo "  card's owner lists, every number and its owner, the quoting organization, the Cashbook, cash in hand, ECO Bank,"
  echo "  its switch, 088's tables and every statement kept stay exactly as they are; 5.18.95's security fixes and 5.18.94's"
  echo "  documents too. A rollback further back than $BASELINE_VERSION is that release's own script and its own steps."
  echo "  Then run the quarantine's own --check (A14 of any later deploy needs it)."
  echo "      $ROLLBACK_CMD"
  echo
  echo "  Only if that script cannot run — the same put-back of the code by hand, its own command, alone (never with the"
  echo "  one above; it counts nothing, runs no switch tool and writes no setting):"
  printf '%s\n' "$(pb_para sum)"
  echo "      $PUTBACK_CMD"
"""


def _below_header(t):
    lines = t.split("\n")
    k = next(i for i, l in enumerate(lines) if i > 0 and l and not l.startswith("#"))
    return lines, k


def burst_region(text):
    """The worker's W.1 region: from its section header to the first method close after its last \\BurstMerge line."""
    L = text.split("\n")
    a = [i for i, l in enumerate(L) if l.startswith(BURST_HEAD)]
    if len(a) != 1:
        raise SystemExit(f"partR: the worker's W.1 section header is found {len(a)} times, not once (QD15)")
    last = max(i for i, l in enumerate(L) if "\\BurstMerge" in l)
    e = next((i for i in range(last, len(L)) if L[i] == "    }"), None)
    if e is None or not a[0] < last:
        raise SystemExit("partR: the worker's W.1 region does not close after its last BurstMerge line (QD15)")
    return L[a[0]:e + 1]


def apply(doc, ctx):
    repo, plugin, base, pin, dev = ctx["repo"], ctx["plugin"], ctx["base_full"], ctx["pin_full"], ctx["dev"]
    added, changed, base106 = ctx["added"], ctx["changed"], ctx["base106"]
    k107, _p107, c107, a107 = ctx["n107"]
    b7, o7 = base[:7], base106[:7]
    if (ctx["v_old"], ctx["v_new"]) != ("5.18.107", "5.18.108"):
        raise SystemExit(f"partR: the versions are {ctx['v_old']}/{ctx['v_new']}, not 5.18.107/5.18.108 — the texts below name them")
    import partA
    show = lambda c, f: git(repo, "show", f"{c}:{plugin}/{f}").decode()

    # ── QD15: no drain — the burst code is the same at 771a3c1 and the pin ──
    for f in SAME_BURST:
        if f in changed or f in added or sha_at(repo, base, f"{plugin}/{f}") != sha_at(repo, pin, f"{plugin}/{f}"):
            raise SystemExit(f"partR: {f} is not 771a3c1's byte for byte at the pin — QD15's no-drain rests on it")
    wb, wp = show(base, WORKER), show(pin, WORKER)
    if WORKER not in changed:
        raise SystemExit(f"partR: {WORKER} is not in the delta — the region comparison below would be idle")
    if burst_region(wb) != burst_region(wp) or len(burst_region(wb)) < 100:
        raise SystemExit("partR: the worker's W.1 region differs between 771a3c1 and the pin (QD15)")
    bl = lambda t: [l for l in t.split("\n") if re.search(r"(?i)burst", l)]
    if bl(wb) != bl(wp) or len(bl(wb)) < 30:
        raise SystemExit("partR: the worker's lines naming the burst differ between 771a3c1 and the pin (QD15)")

    # ── QD14: the tools — 771a3c1's set_config manages neither key and refuses an unmanaged one, --clear included; the
    #    pin's manages both and refuses quote_fees_enabled off while connection_quote_full_enabled reads on ──
    if "tools/set_config.php" not in changed:
        raise SystemExit("partR: tools/set_config.php is not in the delta — pb_tool's 'pin'/'base' rests on it")
    sb, sp = show(base, "tools/set_config.php"), show(pin, "tools/set_config.php")
    for k in QF_KEYS:
        if k in sb:
            raise SystemExit(f"partR: 771a3c1's set_config names {k} — 'is refused (unmanaged)' would be wrong")
        if sp.count(f"'{k}' => ['bool',") != 1:
            raise SystemExit(f"partR: the pin's set_config does not manage {k} once")
    i, j = sb.find(UNMANAGED), sb.find(CLEAR_PARSE)
    if sb.count(UNMANAGED) != 1 or sb.count(CLEAR_PARSE) != 1 or not 0 <= i < j:
        raise SystemExit("partR: 771a3c1's set_config does not refuse an unmanaged key before --clear is read")
    if sp.count(ORDER_REFUSAL) != 1:
        raise SystemExit("partR: the pin's set_config does not refuse quote_fees_enabled off while the full switch reads on")

    # ── what comes back: the follow-up scan (the pin's off branch is 771a3c1's implode), the archived skip and the feed's
    #    cache (QD30, QD34) ──
    fp, fr = show(pin, "lib/FollowUpPolicy.php"), show(base, "cron/followup_run.php")
    if "        if (!$ownOnly) return " + IMPLODE + "$msgs));" not in fp or IMPLODE + "$thread));" not in fr:
        raise SystemExit("partR: the pin's threadText off branch is not 771a3c1's implode — 'the scan reads whole replies again' rests on it")
    dt, ppb, ppp = show(base, "lib/DishNetTools.php"), show(base, "lib/PublicPriceFeed.php"), show(pin, "lib/PublicPriceFeed.php")
    if "archived" in dt or "archived" in ppb or "if (isset($p['isActive']) && !$p['isActive']) continue;" not in dt:
        raise SystemExit("partR: 771a3c1 does not read isActive only — QD30's text rests on it")
    if "$p['archived'] === true" not in ppp:
        raise SystemExit("partR: the pin's feed does not skip archived plans — QD30's text rests on it")
    for c in (base, pin):
        pr = show(c, "prices.php")
        if "$cacheFile = $dataDir . '/public_prices_cache.json';" not in pr or "(time() - (int)@filemtime($cacheFile)) < 600)" not in pr:
            raise SystemExit(f"partR: {c[:7]}'s prices.php does not cache the feed 10 minutes in public_prices_cache.json (QD34)")

    # ── QD29: the YES window, as the pin's worker reads it ──
    for s in YES_FACTS:
        if wp.count(s) != 1:
            raise SystemExit(f"partR: the pin's worker does not hold, once: {s[:80]!r} — the rbn mode's rule rests on it")
    va, uc = show(pin, "lib/VoiceAck.php"), show(pin, "lib/UtcClock.php")
    if "\" OR {$col} LIKE \" . $q(str_replace('\"', " not in va or UTC_RULE not in uc or UTC_RULE not in RBN_NEW:
        raise SystemExit("partR: metaHas's two forms or UtcClock::parse's rule are not as the rbn mode reads them")

    # ── QD14/QD25: the interim sentence, and QD17: v10 — read off the development branch's own scripts ──
    qw = git(dev, "show", "HEAD:scripts/qf-wording.php").decode()
    m = re.findall(r'(?m)^const QW_INTERIM = "([^"\\]*)";$', qw)
    if len(m) != 1 or hashlib.sha256(m[0].encode()).hexdigest()[:12] != INTERIM_SHA or len(m[0].encode()) != INTERIM_BYTES:
        raise SystemExit("partR: scripts/qf-wording.php's interim sentence is not the 142 bytes whose sha256 begins bd5a8cbf75be")
    if qw.count("const QW_KEYS = ['" + "', '".join(TEXT_KEYS) + "'];") != 1:
        raise SystemExit("partR: scripts/qf-wording.php's three keys are not ai_fact_kit_taxes, ai_fact_prices, connection_quote_tax_line")
    if git(dev, "show", "HEAD:scripts/assistant-text-v10.sh").decode().count(f'V10="{V10_SHA}') != 1:
        raise SystemExit("partR: scripts/assistant-text-v10.sh's V10 does not begin fb5bf654fb7f (QD17)")
    if "public static function read(string $pluginRoot, string $dataDir): array" not in show(pin, "lib/PluginConfig.php"):
        raise SystemExit("partR: the pin's PluginConfig::read is not RBQW_PHP's reader")
    # partSA's settings-text constant and its word (QD17): one v10 constant, and the sa mode says v10 on a match
    if len(re.findall(r'(?m)^SA_TXT_V10="' + V10_SHA + '"', doc.t)) != 1 or "SA_TXT_V9" in doc.t.replace('"$SA_TXT_V9")" txt)', ""):
        raise SystemExit("partR: partSA has not left SA_TXT_V10=\"fb5bf654fb7f\" assigned once with SA_TXT_V9 gone (QD17)")
    if re.findall(r"substr\(hash\('sha256', \$t\), 0, 12\) === \$[A-Za-z0-9_]+ \? '([a-z0-9]+)' : 'other'", doc.t) != ["v10"]:
        raise SystemExit("partR: the sa mode does not answer 'v10' on a match (partSA, QD17) — rb_pre108's case reads that word")

    # ── the RB block: 5.18.107's fifteen out; rb_pre108, rb108, pb_* in ──
    head = [l for l in doc.t.split("\n") if l.startswith(OLD_HEAD)]
    if len(head) != 1 or doc.t.count(VN_HEAD) != 1:
        raise SystemExit("partR: the RB block's header or Part V's is not there once")
    i, j = doc.t.index(head[0]), doc.t.index(VN_HEAD)
    if not i < j:
        raise SystemExit("partR: the RB block's headers are not in order")
    blk = doc.t[i:j]
    funcs = set(re.findall(r"^([a-z_0-9]+)\(\) \{", blk, re.M))
    if funcs != RB_FUNCS_107:
        raise SystemExit(f"partR: the RB block defines {sorted(funcs)}, not 5.18.107's fifteen")
    if blk.count('RBSW_PHP="$(cat <<\'PHP\'') != 1:
        raise SystemExit("partR: the RB block does not hold RBSW_PHP once")

    def cut(a, b, what, keep_b=False):
        if blk.count(a) != 1 or blk.count(b) < 1:
            raise SystemExit(f"partR: the RB block does not hold {what}'s start once ({a[:60]!r})")
        x = blk.index(a)
        y = blk.index(b, x) + (len(b) if keep_b else 0)
        return blk[x:y]
    kq = cut("# rb_kq LKLINE KEY — ", "# owner_cmds — ", "rb_kq")
    # the derivation's review (F3): a reading in which a place could not be read (unread= not "-") is never "off" — LK-AO,
    # LK-RB0 and rb108's reading key the owner's steps (QD24) and the rollback's notes (QD14) on this word
    _kq_old = ("""  case ",$(kv "$1" ns)," in *",$2:"*) printf 'on' ;; *) printf 'off' ;; esac\n""")
    _kq_new = ("""  case ",$(kv "$1" ns)," in *",$2:"*) printf 'on'; return 0 ;; esac\n"""
               """  [ "$(kv "$1" unread)" = "-" ] && printf 'off' || printf 'unread'   # 5.18.108: a place not read is never "off"\n""")
    _kq_c_old = '# on; its positive control nsctl=ok). A reading that is not whole, or a control that did not hold, is "unread".\n'
    _kq_c_new = ('# on; its positive control nsctl=ok). A reading that is not whole, or a control that did not hold, is "unread"; so\n'
                 '# is one in which any place could not be read (unread= not "-"), since 5.18.108 (root docs/77 §QF.15.3 QD14, QD24).\n')
    if kq.count(_kq_old) != 1 or kq.count(_kq_c_old) != 1:
        raise SystemExit("partR: rb_kq's verdict line or its comment is not where expected (F3)")
    kq = kq.replace(_kq_old, _kq_new, 1).replace(_kq_c_old, _kq_c_new, 1)
    oc = cut("# owner_cmds — 5.18.107 (root docs/76 §T.7 step 5, §T.8, §T.9 steps 1 and 2): ", "# rb_x_say LINE — ", "owner_cmds")
    if not kq.rstrip("\n").endswith("\n}") or not oc.rstrip("\n").endswith("\n}") or oc.count("owner_cmds() {\n") != 1:
        raise SystemExit("partR: rb_kq or owner_cmds is not one whole function")
    # LK-RB0's lines, carried byte for byte but for RB108 and the v10 constant (QD17)
    lk = cut("  cih_main || note \"LK-RB0 the run's folder", "  # 1, 2 — the switch, as the worker reads it, and the pin's drain on a copy\n", "LK-RB0")
    if lk.count("(RB107 judges \\\"never fell\\\" against them)") != 1:
        raise SystemExit("partR: LK-RB0's rows note is not there once")
    lk = lk.replace("(RB107 judges \\\"never fell\\\" against them)", "(RB108 judges \\\"never fell\\\" against them)")
    v9, v10 = '"$SA_TXT_V9")" txt)', '"$SA_TXT_V10")" txt)'
    if (lk.count(v9), lk.count(v10)) == (1, 0):
        lk = lk.replace(v9, v10)
    elif (lk.count(v9), lk.count(v10)) != (0, 1):
        raise SystemExit("partR: LK-RB0's settings-text reading names neither SA_TXT_V9 nor SA_TXT_V10 once")
    for s in ("RB107", "SA_TXT_V9", "rb_switch", "rb_drain"):
        if s in lk:
            raise SystemExit(f"partR: LK-RB0's carried lines still hold {s!r}")
    # rb108, from rb107: the same readings, without RB-X and the drain; Part QF's switches in their place
    rb = cut("RB_NOTHING=\"\"\nrb107() {\n", "\n}\n", "rb107", keep_b=True)
    reps = [
        ("RB_NOTHING=\"\"\nrb107() {\n  local o v sub=\"\" ref\n", "RB_NOTHING=\"\"\nrb108() {\n  local o v sub=\"\" ref q1 q2 w\n"),
        ("ok \"RB107 the installed $MASTER", "ok \"RB108 the installed $MASTER"),
        ("bad \"RB107 the installed $MASTER", "bad \"RB108 the installed $MASTER"),
        ("  o=\"$(qf_php rbn \"$PDD_IN\")\"\n  case \"$o\" in nai=*) note \"RB-X after the rollback: $(rb_x_say \"$o\")\" ;; *) note \"RB-X the list's rows and the pending alerts could not be counted after the rollback (${o:-not read})\" ;; esac\n",
         RB108_QF),
        (f"  lm_rb1        # LM-RB1 — 5.18.105's masked lines still in place under {o7}, counted as blocks (root docs/76 §T.2)\n"
         "  RB_DRAIN=\"$(rb_drain ids)\"   # the pin's drain once more, on a copy (root docs/76 §T.7): the ids for staff, a note\n"
         "  note \"RB107 $(rb_bd_staff \"$RB_DRAIN\")\"\n",
         f"  lm_rb1        # LM-RB1 — 5.18.105's masked lines still in place under {b7}, counted as blocks (root docs/76 §T.2)\n"),
        (f"  vn_rb_after   # VN-RB5 — a note: 090's tables stay and continue under {o7}\n",
         f"  vn_rb_after   # VN-RB5 — a note: 090's tables stay and continue under {b7}\n"),
        (f"  of_rb_after   # OF-RB2 — a note: the four offer tables stay and continue under {o7} as its switches say\n",
         f"  of_rb_after   # OF-RB2 — a note: the four offer tables stay and continue under {b7} as its switches say\n"),
        (f"  ac_rb_after   # AC-RB2 — a note: P7's two collections stay and continue under {o7} as its switch says\n",
         f"  ac_rb_after   # AC-RB2 — a note: P7's two collections stay and continue under {b7} as its switch says\n"),
    ]
    for old, new in reps:
        if rb.count(old) != 1:
            raise SystemExit(f"partR: rb107's body does not hold once: {old[:100]!r}")
        rb = rb.replace(old, new)
    for s in ("RB107", "RB-X", "rb_x_say", "RB_DRAIN", "rb_drain", "rb_bd_", o7):
        if s in rb:
            raise SystemExit(f"partR: rb108 still holds {s!r}")
    new_blk = (NEW_HEAD.replace("__KQ__", kq).replace("__OC__", oc) + PRE108.replace("__LK__", lk) + RBC + rb + PB + "\n")
    new_blk = new_blk.replace("__B7__", b7)
    if "__" + "KQ__" in new_blk or "__" + "LK__" in new_blk or "__" + "OC__" in new_blk or "__" + "B7__" in new_blk:
        raise SystemExit("partR: a placeholder is left in the new RB block")
    if set(re.findall(r"^([a-z_0-9]+)\(\) \{", new_blk, re.M)) != RB_FUNCS_108:
        raise SystemExit("partR: the new RB block does not define exactly its twelve functions")
    for s in ("burst-drain", "ai_burst_merge_enabled", "quoted_no_prices_enabled --value", "connection_quote_enabled --value",
              "/root/dnb-sales" + " ", "rb_drain", "RB_DRAIN", "pb_ready", "rb_x_say", "RBSW_PHP", "PB_SW"):
        if s in new_blk.replace(oc, ""):
            raise SystemExit(f"partR: the new RB block holds {s!r}")
    doc.between(head[0], VN_HEAD, new_blk + VN_HEAD, keep_ends=False, why="the RB block (QD14–QD17, QD29, QD30)")

    # ── the rbn mode: the open YES windows (QD29) ──
    doc.sub(RBN_OLD, RBN_NEW, why="rbn: the open YES windows (QD29)")

    # ── the comments and texts that named rb_pre107, rb107, RB107, RBSW_PHP, pb_ready or root docs/76 §T.7 ──
    doc.subs([
        ("    --clear-switches)   # refused since 5.18.105; 5.18.107: this script writes no setting, nor does its rollback (root docs/76 §T.7)\n",
         "    --clear-switches)   # refused since 5.18.105; since 5.18.107 this script writes no setting, nor does its rollback (root docs/77 §QF.15.4)\n"),
        ("it writes no setting, nor does its rollback (root docs/76 §T.7). Turn a step off yourself",
         "it writes no setting, nor does its rollback (root docs/77 §QF.15.4). Turn a step off yourself"),
    ], why="--clear-switches re-pointed (§QF.15.4)")
    doc.sub("rb_pre107, rb107, pb_ready and LK's)", "rb_pre108, rb108 and LK's)", why="cih_main's comment")
    doc.sub("# and writes nothing (root docs/76 §T.7),\n", "# and writes nothing (root docs/77 §QF.15.4),\n", why="QF's comment")
    # the lk mode's comment naming RBSW_PHP is partNS's (it runs first and rewrites that comment whole)
    doc.sub("LK-RB1's rows across a rollback (RB107).\n", "LK-RB1's rows across a rollback (RB108).\n", why="lk_rows_judge's comment (QD16)")
    doc.sub("  LK_AO_LINE=\"$o\"   # 5.18.107 (root docs/76 §T.7): the reading itself, for the put-back paragraph's K and Q (pb_para)\n",
            "  LK_AO_LINE=\"$o\"   # 5.18.107 (root docs/76 §T.7); 5.18.108 (root docs/77 §QF.15.3 QD14): the reading itself, for Part QF's two switches in the put-back paragraph (pb_para) and the summary's rollback paragraph\n",
            why="lk_ao keeps its line for Part QF's switches")
    doc.sub("# lm_rb1 — LM-RB1, after the put-back (RB107):", "# lm_rb1 — LM-RB1, after the put-back (RB108):", why="lm_rb1's comment (QD16)")

    # ── R7: 5.18.108 adds no migration; the rollback's ok line (QD5, QD14) ──
    # partMG (first) re-worded the migration clause; partR re-points the rollback clause's reference
    doc.sub("# ── 5.18.95: the database, before and after (R7, RB) — 5.18.108 adds no migration; a rollback writes nothing (root docs/76 §T.7) ─\n",
            "# ── 5.18.95: the database, before and after (R7, RB) — 5.18.108 adds no migration; a rollback writes nothing (root docs/77 §QF.15.3 QD14) ─\n",
            why="R7's header")
    doc.sub("echo \": the rollback runs no switch tool, no set_config and no off-hook, writes no key, and removes no migration (root docs/76 §T.7)\")\"",
            "echo \": the rollback runs no switch tool, no set_config and no off-hook, writes no key, and applies and removes no migration (root docs/77 §QF.15.3 QD5, QD14)\")\"",
            why="R7's ok line: the rollback's clause")

    # ── the put-back: PUTBACK_HAZARD's comment, P3B_PIN's, and the six sites ──
    doc.sub("5.18.107 (root docs/76 §T.7): every site that\n# prints the put-back prints, just before it, the put-back paragraph (pb_para): the tools reading made at print time,\n"
            "# §K's switch-off and drain worded from the files that decide them, K's and Q's off commands where either reads on or\n"
            "# cannot be read, and a dated switch and drain reading; the sites after the pin is staged make that reading first, in\n"
            "# the main shell (pb_ready).\n",
            "5.18.107 (root docs/76 §T.7) and\n# 5.18.108 (root docs/77 §QF.15.3 QD14): every site that prints the put-back prints, just before it, the put-back\n"
            "# paragraph (pb_para): the tools reading made at print time (tools/set_config.php), Part QF's two switches' off\n"
            "# commands where either reads on or cannot be read, each worded from that file, with the repair beside one not worded\n"
            "# as running, and QD25's restore; no drain (QD15), so no reading is made first.\n",
            why="PUTBACK_HAZARD's comment, its pb_para part")
    doc.line("P3B_PIN=\"\"; P3B_WHY=\"the pin is not yet staged\"   #",
             "P3B_PIN=\"\"; P3B_WHY=\"the pin is not yet staged\"   # 5.18.107 (root docs/76 §T.7), carried: defined before stage A's refusals below, so that set -u never meets them unset (set again where the pin is staged); since 5.18.108 (root docs/77 §QF.15.3 QD15) pb_para reads no pin",
             why="P3B_PIN's comment")
    doc.sub("    pb_ready   # 5.18.107 (root docs/76 §T.7): the put-back paragraph's readings, in this shell\n    stop \"deploy did not verify",
            "    stop \"deploy did not verify", why="deploy that did not verify: pb_ready retired (QD15)")
    doc.sub("else pb_ready; stop \"the rollback did not verify", "else stop \"the rollback did not verify",
            why="a rollback that did not verify: pb_ready retired (QD15)")
    doc.sub("        pb_ready; stop \"the automatic rollback did not complete", "        stop \"the automatic rollback did not complete",
            why="V1 incomplete: pb_ready retired (QD15)")

    # ── the typed rollback ──
    doc.sub("    rb_pre107   # 5.18.107 (root docs/76 §T.7): LK-RB0, the switch and §K's drain, K and Q, the settings text, RB-X — before ROLLBACK is typed, never a refusal\n",
            "    rb_pre108   # 5.18.108 (root docs/77 §QF.15.3 QD14): LK-RB0, Part QF's two switches and tax texts, the settings text, the open YES windows, the plans — before ROLLBACK is typed, never a refusal\n",
            why="rb_pre108's call (QD16)")
    doc.sub("\"${RB_PRE_SAY:-ai_burst_merge_enabled not read; no drain reading}\"", "\"${RB_PRE_SAY:-the Part QF switches not read}\"",
            why="the ROLLBACK prompt's default (no apostrophe in a default word, Z19)")
    doc.sub("    # 5.18.107 (root docs/76 §T.7): no write before the put-back (5.18.106's one write retired) — do_rollback: no\n"
            "    # switch tool, no set_config, no key, no by-hand put-back of rows or keys.\n",
            "    # 5.18.108 (root docs/77 §QF.15.3 QD14, QD15): no write and no drain before the put-back — do_rollback: no switch\n"
            "    # tool, no set_config, no key, no by-hand put-back of rows or keys.\n", why="the typed rollback's comment")
    doc.sub("fi   # nothing to roll back: rb107 judges no LK-RB1, and nothing is written (root docs/76 §T.7)",
            "fi   # nothing to roll back: rb108 judges no LK-RB1, and nothing is written (root docs/77 §QF.15.3 QD14)", why="RB_NOTHING's line")

    # ── V1 ──
    doc.lines_between("      # 5.18.103 (docs/72 §G.10), carried; 5.18.107 (root docs/76 §T.7): the deploy's own automatic rollback — the",
                      "      # the code, alone on its own line.",
        "      # 5.18.103 (docs/72 §G.10), carried; 5.18.108 (root docs/77 §QF.15.3 QD14, QD15): the deploy's own automatic\n"
        "      # rollback — the public address must never redirect, and putting $BASELINE_VERSION back is what ends it — writes\n"
        "      # nothing: its headline says that quote_fees_enabled and connection_quote_full_enabled read off from stage A to\n"
        "      # the copy (NS-G1, NS-B1), so this run placed no Part QF quotation, and that every switch is kept — K, Q and W.1 as\n"
        "      # found, $BASELINE_VERSION's own, whose burst code is the pin's, so no drain runs and none is needed (K3). Then\n"
        "      # do_rollback, no switch tool, every switch kept; then QC-RB2 counted after it on a consistent copy of the book,\n"
        "      # read-only (qcrb_count; counts in the log, ids on the sheet), a record only. It always proceeds, whatever step is\n"
        "      # on. do_rollback's own answer decides the words: verified, RB108 reads the put-back (against the deploy's LK-B1)\n"
        "      # and Part QF's switches after it; not verified — the checkout, deploy-hybrid.sh, or a record that did not turn —\n"
        "      # $EXPECTED_VERSION may still serve, and the stop says the rollback did not complete and prints the put-back\n"
        "      # paragraph and the by-hand put-back of the code, alone on its own line.",
        why="V1's comment")
    doc.sub("echo \"  ROLLING BACK — the public address must never redirect. Every switch kept; ai_burst_merge_enabled read off since stage A (NS-G1, LK-B1): this run wrote no mark$( case \"${BD_A:-}\" in \"bd=read a=0 apart=\"*\" b=0 \"*) ;; *) echo \"; stage A counted leftover marks — $(rb_bd_say \"${BD_A:-bd=unread(no stage-A reading)}\") — the drain after the rollback lists what still waits\" ;; esac )\"; if do_rollback;",
            "echo \"  ROLLING BACK — the public address must never redirect. Every switch kept — K, Q and W.1 as found, $BASELINE_VERSION's own; quote_fees_enabled and connection_quote_full_enabled read off from stage A to the copy (NS-G1, NS-B1): this run placed no Part QF quotation\"; if do_rollback;",
            why="V1's headline: no BD_A, no drain (QD15)")
    doc.sub("        if [ \"$QCV1_RB\" = \"ok\" ]; then rb107   # RB107 — the put-back read, as RB reads it after a --rollback (root docs/76 §T.7)\n",
            "        if [ \"$QCV1_RB\" = \"ok\" ]; then rb108   # RB108 — the put-back read, as RB reads it after a --rollback (root docs/77 §QF.15.3 QD14)\n",
            why="V1: rb108 (QD16)")
    doc.sub("          stop \"rolled back (serves $(live_commit)); RB107 above reads the put-back — every switch of the sales follow-up kept as it was, nothing written, 5.18.105's masked lines still masked under $BASELINE_VERSION (LM-RB1); $QCV1_SAY; $(rb_bd_staff \"${RB_DRAIN:-bd=unread(rb107 made no reading)}\"); send the log file\"; fi\n",
            "          stop \"rolled back (serves $(live_commit)); RB108 above reads the put-back — every switch of the sales follow-up kept as it was, nothing written, 5.18.105's masked lines still masked under $BASELINE_VERSION (LM-RB1); $QCV1_SAY; send the log file\"; fi\n",
            why="V1's verified stop: no drain reading (QD15)")

    # ── the rollback mode's stage-A note: what stays, what comes back ──
    doc.line("  note \"after the rollback the code is $BASELINE_VERSION's again where $EXPECTED_VERSION changed it, and 5.18.105's masked lines stay masked under it (LM-RB1). The rollback writes nothing and keeps every switch of the sales follow-up",
             MODE_NOTE, why="rollback mode: what stays, what comes back (QD14, QD15, QD30)")

    # ── the RB section: what is gone, the files, RB108's call, its last note ──
    libs107 = ", ".join(f[4:-4] for f in partA.LIB_107)
    libs108 = ", ".join(f[4:-4] for f in partA.LIB_ADDED)
    n_c, n_a, n_k = len(changed), len(added), ctx["n_kept"]
    n_t = n_a - len(partA.LIB_ADDED)
    doc.sub(f"# 5.18.107's change is gone (below: {o7}'s files by sha256 where 5.18.107 changed them ({c107}) and the {k107} it keeps\n"
            f"# by theirs; the {a107} files it adds left on disk — nine classes nothing in {o7} requires, 092 and its tests — named by\n"
            f"# nothing {o7} tracks, QC-RB1; every ladder key as before, RB107, and nothing written; RB-X's counts and the pin's\n"
            "# drain once more, notes;\n",
            f"# 5.18.108's change is gone (below: {b7}'s files by sha256 where 5.18.108 changed them ({n_c}) and the {n_k} it keeps\n"
            f"# by theirs; the {n_a} files it adds left on disk — three classes nothing in {b7} requires and {n_t} tests — named by\n"
            f"# nothing {b7} tracks, QC-RB1; every ladder key as before, RB108, Part QF's two switches read, and nothing written;\n"
            "# no drain (root docs/77 §QF.15.3 QD15);\n", why="the RB section's comment")
    doc.sub(f"# 5.18.107's files are {o7}'s again, each byte for byte — by Git's sha256 and by the one THIS SCRIPT pins for each\n"
            f"# (PREV_CHANGED_SHA256S, Q-G1's set read again: {c107}) — and the {a107} files it added stay on disk (deploy-hybrid.sh\n"
            f"# never deletes, nor can the by-hand put-back): nine classes nothing in {o7} requires, 092 and its tests. Git's loop\n"
            f"# below passes over them, since {o7} has none of them; QC-RB1 (below) shows that no file {o7} tracks names them.\n"
            "# The files 5.18.107 adds, as they are on disk now —\n",
            f"# 5.18.108's files are {b7}'s again, each byte for byte — by Git's sha256 and by the one THIS SCRIPT pins for each\n"
            f"# (PREV_CHANGED_SHA256S, Q-G1's set read again: {n_c}) — and the {n_a} files it added stay on disk (deploy-hybrid.sh never\n"
            f"# deletes, nor can the by-hand put-back): three classes nothing in {b7} requires and {n_t} tests. Git's loop below\n"
            f"# passes over them, since {b7} has none of them; QC-RB1 (below) shows that no file {b7} tracks names them.\n"
            "# The files 5.18.108 adds, as they are on disk now —\n", why="the RB files' comment")
    doc.sub(f"— nine classes nothing in $BASELINE_COMMIT requires ({libs107}), $MIG107_LAST and its tests —",
            f"— three classes nothing in $BASELINE_COMMIT requires ({libs108}) and the release's tests —",
            why="the RB files' line names what stays")
    doc.sub(f"# RB107 — 5.18.107 (root docs/76 §T.7): master as {o7} has it, the ladder's keys and the tool's show as before the\n"
            "# rollback (LK-RB1), no table's rows fell, RB-X's counts, 5.18.105's masked lines still in place (LM-RB1), the pin's\n"
            "# drain once more (the conversation ids for staff). Read-only. When this run rolled nothing back (RB_NOTHING), LK-RB1\n"
            "# is a note — not judged, nothing to compare. Nothing was written.\nrb107\n",
            f"# RB108 — 5.18.108 (root docs/77 §QF.15.3 QD14, QD16): master as {b7} has it, the ladder's keys and the tool's show as\n"
            "# before the rollback (LK-RB1), no table's rows fell, Part QF's two switches (in capitals, with the repair, where\n"
            "# either reads on), 5.18.105's masked lines still in place (LM-RB1). Read-only; no drain (QD15). When this run rolled\n"
            "# nothing back (RB_NOTHING), LK-RB1 is a note — not judged, nothing to compare. Nothing was written.\nrb108\n",
            why="RB108's call (QD16)")
    doc.line("note \"RB the code is $BASELINE_VERSION's again where $EXPECTED_VERSION changed it, and nothing else moved:",
             RB_LAST, why="RB's last note")

    # ── the summary: what it means, the rollback comment, the rollback and put-back paragraphs ──
    doc.sub(MEANS_OLD, MEANS_NEW, why="the summary's 'what it means' (QD14, QD15, QD30)")
    doc.sub("# of ME-CA1's, loses nothing by waiting for that run's PASSED. Then the rollback, last, in its own block (root docs/76\n"
            "# §T.7, §T.9): §K's two commands first, each alone — the switch-off and the drain reading — then the rollback command:\n"
            f"# {o7} put back by the documented deploy, nothing written, every switch kept — no switch tool, no off-hook — then\n"
            f"# RB107; ECO Bank and its switch stay as they are. It needs no explicit choice: going back to {o7} has no refusal of\n"
            "# its own, and neither the ladder nor a drain reading ever blocks it. The by-hand path is the code's put-back alone\n"
            "# (PUTBACK_CMD), after the put-back paragraph (pb_para, its readings made just before by pb_ready).\n",
            "# of ME-CA1's, loses nothing by waiting for that run's PASSED. Then the rollback, last, in its own block (root docs/77\n"
            "# §QF.15.3 QD14, QD27, QD30, QD32): first, that a fault in Part QF after the switch-on is remedied by\n"
            "# connection_quote_full_enabled 0 alone; then Part QF's two switches off, each alone — connection_quote_full_enabled,\n"
            "# then quote_fees_enabled — where the run's latest reading of the keys reads either on or cannot read it; the\n"
            "# wording's restore and the plans after §QF.16 step 2 in words (rb_pre108 prints the restore where it is needed);\n"
            f"# then the rollback command: {b7} put back by the documented deploy, nothing written, every switch kept — no switch\n"
            f"# tool, no off-hook, no drain — then RB108; ECO Bank and its switch stay as they are. It needs no explicit choice:\n"
            f"# going back to {b7} has no refusal of its own, and neither the ladder nor a switch reading ever blocks it. A rollback\n"
            "# further back is that release's own script and its own steps. The by-hand path is the code's put-back alone\n"
            "# (PUTBACK_CMD), after the put-back paragraph (pb_para).\n", why="the summary's rollback comment")
    doc.between(SUM_START, SUM_END, SUM_NEW, keep_ends=False, why="the summary's rollback and put-back paragraphs (QD14, QD27, QD30, QD32)")

    # ── results ──
    lines, head_end = _below_header(doc.t)
    body = "\n".join(lines[head_end:])
    for f in sorted(RB_FUNCS_108):
        doc.must(f + "() {", 1, why=f"{f} defined once")
    for f in sorted(RB_FUNCS_107 - RB_FUNCS_108):
        if re.search(rf"\b{f}\b", body):
            raise SystemExit(f"partR: {f} is left below the header")
    for s in ("RBSW_PHP", "RB_DRAIN", "PB_SW", "PB_BD", "PB_AT", "owner_set_cmd", "${BD_A", "rb_bd_", "$SA_TXT_V9"):
        if s in body:
            raise SystemExit(f"partR: {s!r} is left below the header")
    stray = [f"{k + 1}: {l[:80]}" for k, l in enumerate(lines) if k >= head_end and re.search(r"\brb_pre107\b|\brb107\b|RB107|RB-X\b", l)
             and not l.startswith("echo \"  names             ")]
    if stray:
        raise SystemExit(f"partR: rb_pre107, rb107, RB107 or RB-X left outside the header and the summary's names line (partH's): {stray[:6]}")
    doc.must("rename the old ones back and un-archive them", 2, why="review S1: rb_pre108's note and the summary give §QF.16 step 2's undo whole (its two archive acts)")
    doc.must("$(pb_para pre)", 4); doc.must("$(pb_para deploy)", 1); doc.must("$(pb_para rb)", 1); doc.must("$(pb_para v1)", 1)
    doc.must("$(pb_para sum)", 1)
    doc.must("    rb_pre108   #", 1); doc.must("\nrb108\n", 1); doc.must("then rb108   #", 1)
    doc.must("RB_NOTHING=\"\"\n", 1); doc.must("RB_NOTHING=1;", 1)
    doc.must("QF_INTERIM_SHA=\"" + INTERIM_SHA + "\"", 1, why="the interim sentence's prefix, from Git")
    doc.must("qf_php rbn \"$PDD_IN\" \"$yh\"", 1, why="the rbn mode's one reader, rb_pre108")
    doc.must("o=\"$(lk_read)\"\n  q1=\"$(rb_kq \"$o\" connection_quote_full_enabled)\"", 1, why="rb108 reads Part QF's switches after the put-back")
    doc.must("  cih_main || note \"LK-RB0 the run's folder", 1, why="keepcheck's RB0 anchor, carried byte for byte")
    # the off pair, the repair pair and the restore: each site full first, then fees, a line of text between
    for full, fees in (("$QF_FULL_OFF_CMD", "$QF_FEES_OFF_CMD"), ("$QF_FULL_REPAIR_CMD", "$QF_FEES_REPAIR_CMD")):
        a, b = [m.start() for m in re.finditer(re.escape(full) + '"', doc.t)], [m.start() for m in re.finditer(re.escape(fees) + '"', doc.t)]
        if len(a) != len(b) or not a or any(not x < y for x, y in zip(a, b)) or any(y > x2 for y, x2 in zip(b, a[1:] + [len(doc.t)]) if False):
            raise SystemExit(f"partR: {full} and {fees} are not printed in pairs, the full switch first")
        for x, y in zip(a, b):
            between = doc.t[x:y].lower()
            # the loop form (rb_qf_lines): one case statement over a key loop that runs the full switch first, each
            # iteration followed by its own "It prints the line" — accepted only with that loop order in the text
            loop_form = (";; *) printf '\\n      %s'" in between and len(between) < 120
                         and doc.t.count("for k in connection_quote_full_enabled quote_fees_enabled; do") >= 1)
            if not y < (a[a.index(x) + 1] if a.index(x) + 1 < len(a) else len(doc.t)) or not (loop_form or "it prints the line" in between or "then quote_fees_enabled" in between):
                raise SystemExit(f"partR: no line of text stands between {full} and {fees}, or the pairs interleave")
    # "root docs/76 §K's two commands" (the summary), "the nine classes" (BR1's comment), "listed numbers get AI replies
    # again" and "ai_burst_merge_enabled read off since stage A" (the header) are also in regions later parts rewrite —
    # partT (BR1) and partH (the header, the summary) — so they are asserted gone by partZ over the whole result, not here
    for s in ("applied or removed no migration", "a dated switch and drain reading", "each logging itself in /root/dnb-sales",
              "$K_OFF_CMD", "$Q_OFF_CMD", "$BD_OFF_CMD", "$BD_DRAIN_CMD",
              "RB-X above", "5.18.106 cannot drain", "this run wrote no mark"):
        doc.mustnot(s, why="a 5.18.107-only wording partR replaced")
    if "Support Charges" in doc.t.replace("#", "") and "Support Charges" in new_blk + SUM_NEW + MODE_NOTE + RB_LAST + MEANS_NEW:
        raise SystemExit("partR: a product name in partR's texts")
    ctx.update(qf_interim_sha=INTERIM_SHA)
