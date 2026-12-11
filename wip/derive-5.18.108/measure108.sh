#!/usr/bin/env bash
# measure108.sh — partB's MEASURED values for scripts/deploy-5.18.108.sh, measured on a release commit (root docs/77
# §QF.15.3 QD23; as 5.18.107's §T.15 M0). Read only: it exports trees from Git into a folder of its own and runs, with
# this machine's PHP CLI, the deploy script's own event-processor probe (EP_PHP, taken from the source script) and the
# two server-run tests (T1 and T4) exactly as the script's t1_run and t4_run run them — every data folder, vault and
# TMPDIR a throwaway one. 771a3c1 (5.18.107) is the positive control: it must give the values measured on it on 27 Nov,
# or nothing is reported for the pin.
# Usage: bash wip/derive-5.18.108/measure108.sh REPO PIN_FULL OUT_DIR
set -u
REPO="$1"; PIN="$2"; OUT="$3"
P=dishnet-hybrid-sudan; BASE=771a3c12fd92cf195ed51b480becd8e21b9939ed; T94=f4b4c96
SRC="$REPO/scripts/deploy-5.18.107.sh"
[ -d "$OUT" ] && { echo "REFUSED: $OUT exists"; exit 2; }
mkdir -p "$OUT" && chmod 700 "$OUT" || exit 2
for c in "$BASE" "$PIN" "$T94"; do
  mkdir -p "$OUT/$c" && git -C "$REPO" archive "$c" "$P" | tar -x -C "$OUT/$c" || { echo "REFUSED: git archive $c"; exit 2; }
done
awk '/^EP_PHP="\$\(cat <<'"'"'PHP'"'"'$/{f=1;next} f&&/^PHP$/{exit} f' "$SRC" > "$OUT/ep.php"
[ "$(wc -l < "$OUT/ep.php")" -gt 20 ] || { echo "REFUSED: EP_PHP not found in $SRC"; exit 2; }
EP="$(cat "$OUT/ep.php")"
ep() { local d o; d="$(mktemp -d -p "$OUT")"; chmod 700 "$d"; o="$(php -d display_errors=stderr -r "$EP" "$1" "$d" "$2" ${3:+"$3"} 2>/dev/null </dev/null)"; rm -rf "$d"; printf '%s' "${o:-?}"; }
t1() { local d o rc; d="$(mktemp -d -p "$OUT")"; chmod 1777 "$d"; o="$(TMPDIR="$d" DN_VAULT_FILE="$d/vault-of-its-own.json" DN_DATA_DIR="$d/data-of-its-own" php "$1/tests/test_cash_in_hand_p3b.php" 2>&1 </dev/null)"; rc=$?; rm -rf "$d"; printf '%s rc=%s' "$(printf '%s\n' "$o" | grep -E '^[0-9]+ passed, [0-9]+ failed$' | tail -1)" "$rc"; }
t4() { local d o rc; d="$(mktemp -d -p "$OUT")"; chmod 700 "$d"; o="$(TMPDIR="$d" DN_VAULT_FILE="$d/vault-of-its-own.json" php "$1/tests/test_d1_bank_balance_readers.php" --root="$1" --baseline="$OUT/$T94/$P" --no-mutants 2>&1 </dev/null)"; rc=$?; rm -rf "$d"; printf '%s rc=%s' "$(printf '%s\n' "$o" | grep -E '^[0-9]+ passed, [0-9]+ failed, [0-9]+ skipped$' | tail -1)" "$rc"; }
UG="crm.lead.sync=pending/0 ai.reply=pending/0 ai.media=pending/0 wa.escalation=done/0 install.ready=done/0+unknown"
SS="crm.lead.sync=done/0+unknown ai.reply=pending/0 ai.media=done/0+unknown wa.escalation=done/0+unknown install.ready=done/0+unknown"
want_ctl="UG=$UG|SS=$SS|NAUG=wa.no_ai_alert=pending/0|NASS=wa.no_ai_alert=done/0+unknown|T1=548 passed, 0 failed rc=0|T4=20 passed, 0 failed, 0 skipped rc=0"
read_all() { local r="$OUT/$1/$P"; printf 'UG=%s|SS=%s|NAUG=%s|NASS=%s|T1=%s|T4=%s' "$(ep "$r" uganda)" "$(ep "$r" south-sudan)" "$(ep "$r" uganda wa.no_ai_alert:3)" "$(ep "$r" south-sudan wa.no_ai_alert:3)" "$(t1 "$r")" "$(t4 "$r")"; }
ctl="$(read_all "$BASE")"
echo "php: $(php -r 'echo PHP_VERSION;')"
if [ "$ctl" != "$want_ctl" ]; then echo "CONTROL FAILED on 771a3c1: $ctl"; rm -rf "$OUT"; exit 1; fi
echo "control 771a3c1: as measured on 27 Nov"
echo "pin $PIN: $(read_all "$PIN")"
rm -rf "$OUT"
