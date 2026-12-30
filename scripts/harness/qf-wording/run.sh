#!/usr/bin/env bash
# The rehearsal of scripts/qf-wording-switch-on.sh and scripts/qf-wording-restore.sh (root docs/77 §QF.15.3 QD25), on a
# fake root: a fake `docker` runs the in-container part locally against a plugin tree exported from Git and a book the
# plugin's own SqliteStore::create made, with fictitious settings only. Nothing of a server is touched.
#   bash scripts/harness/qf-wording/run.sh REPO PIN [SCRIPTS_DIR]
# PIN: a 5.18.108 release commit (its tree is the installed plugin); 771a3c1 (5.18.107) is exported too, for the restore
# after a rollback. SCRIPTS_DIR (default REPO/scripts) holds the two wrappers and qf-wording.php under test — a weakened
# copy's folder is passed here. Prints one line per assertion and "N passed, M failed"; exit 0 only when none failed.
set -uo pipefail
REPO="$1"; PIN="$2"; SD="${3:-}"   # 5.18.109 (FW-21): the wrappers from their record commit when no copy is given
P=dishnet-hybrid-sudan; B107=771a3c12fd92cf195ed51b480becd8e21b9939ed
W="$(mktemp -d)"; trap 'rm -rf "$W"' EXIT
mkdir -p "$W/bin" "$W/t108" "$W/t107" "$W/sd"
git -C "$REPO" archive "$PIN" "$P" | tar -x -C "$W/t108" || { echo "git archive $PIN failed"; exit 2; }
git -C "$REPO" archive "$B107" "$P" | tar -x -C "$W/t107" || { echo "git archive $B107 failed"; exit 2; }
if [ -z "$SD" ]; then   # retired at HEAD by 5.18.109 (root docs/80 §FW.3.2): the last working ones, 3302c88's
  SD="$W/rec"; mkdir -p "$SD"
  for f in qf-wording-switch-on.sh qf-wording-restore.sh qf-wording.php; do git -C "$REPO" show "3302c88:scripts/$f" > "$SD/$f" || { echo "git show 3302c88:$f failed"; exit 2; }; done
fi
cp "$SD/qf-wording-switch-on.sh" "$SD/qf-wording-restore.sh" "$SD/qf-wording.php" "$W/sd/"
# the fake docker: "exec [-i] [-u U] [-e K=V]... CONTAINER CMD..." runs CMD here with the -e variables; stat of the book
# answers a non-root owner (the scripts refuse a root-owned book)
cat > "$W/bin/docker" <<'SH'
#!/usr/bin/env bash
[ "$1" = "exec" ] || exit 1; shift
envs=()
while [ $# -gt 0 ]; do case "$1" in -i) shift ;; -u) shift 2 ;; -e) envs+=("$2"); shift 2 ;; *) break ;; esac; done
shift   # the container
if [ "$1" = "stat" ] && [ "$2" = "-c" ] && [ "$3" = "%u:%g" ]; then [ -e "$4" ] && { echo "33:33"; exit 0; } || exit 1; fi
exec env "${envs[@]}" "$@"
SH
chmod +x "$W/bin/docker"
export PATH="$W/bin:$PATH"
PASS=0; FAIL=0
ok() { if [ "$1" = "1" ]; then PASS=$((PASS + 1)); echo "  ok   $2"; else FAIL=$((FAIL + 1)); echo "  FAIL $2"; fi; }
INTERIM="Kit prices include URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price."
KIT_ON="The kit price includes URA taxes. Every kit also carries the one-time Regulatory Fee, the kit's registration fee, charged on top of the kit price; its amount is in our price list."
PRICES_ON="All our prices include all taxes. Every kit we sell carries a one-time Regulatory Fee, the kit's registration fee, and its plan carries monthly Support Charges; their amounts are in the price list."
KB_SECRET="FICTITIOUS-KB-ANSWER-4c1e"   # a marker in the Knowledge Base rows: it must never reach a log

# install TREE (t108|t107): a fresh fake plugin folder over a fresh book; switches and texts as given (PHP array literal)
install() {
  local tree="$1" cfg="$2"
  rm -rf "$W/plugins" "$W/logs"; mkdir -p "$W/plugins" "$W/logs"
  cp -a "$W/$tree/$P" "$W/plugins/$P"
  local dd="$W/plugins/.$P-data"; mkdir -p "$dd"
  printf '{"pluginDataDir":"%s"}' "$dd" > "$W/plugins/$P/ucrm.json"
  QWI="$INTERIM" DN_VAULT_FILE="$W/vault-none.json" php -d display_errors=stderr -r '
    [$root, $dd, $cfg, $marker] = array_slice($argv, 1);
    foreach (["bootstrap_data", "StoreInterface", "JsonStore", "SqliteStore", "PluginConfig"] as $l) if (is_file("$root/lib/$l.php")) require_once "$root/lib/$l.php";
    $s = SqliteStore::create($dd); $p = $s->getPdo();
    $ins = $p->prepare("INSERT INTO knowledge_items (item_key, kind, title, answer, wa_answer) VALUES (?, ?, ?, ?, ?)");
    $ins->execute(["TBC_REGULATORY", "tbc", "regulatory questions", "ask a colleague " . $marker, ""]);
    $ins->execute(["TOTAL_TO_GET_CONNECTED", "rule", "total to get connected", "the total " . $marker, "wa " . $marker]);
    $I = (string)getenv("QWI");
    $c = eval("return " . $cfg . ";");
    if ($c) { [$ok, $err] = PluginConfig::saveOverrides($dd, $c); if (!$ok) { fwrite(STDERR, "seed: $err\n"); exit(1); } }
  ' "$W/plugins/$P" "$dd" "$cfg" "$KB_SECRET" || { echo "install failed"; exit 2; }
  export IN_CONTAINER="$W/plugins/$P" DNB_SALES_LOG_DIR="$W/logs" DNB_TTY_OUT=/dev/null
}
# read KEY — "file|store" as the assistant and the settings screens read it now
read_key() {
  DN_VAULT_FILE="$W/vault-none.json" php -r '
    [$root, $dd, $k] = array_slice($argv, 1);
    require_once "$root/lib/PluginConfig.php";
    $f = PluginConfig::read($root, $dd); $p = new PDO("sqlite:$dd/plugin.sqlite3");
    $j = $p->query("SELECT data FROM kyc_config WHERE id = 0")->fetchColumn(); $s = $j === false ? [] : (array)json_decode((string)$j, true);
    $show = function ($v) { return $v === null ? "<absent>" : ($v === "" ? "<empty>" : (string)$v); };
    echo $show($f[$k] ?? null), "|", $show($s[$k] ?? null);
  ' "$IN_CONTAINER" "$W/plugins/.$P-data" "$1"
}
answer() { printf '%s\n' "$1" > "$W/tty"; export DNB_TTY_IN="$W/tty"; }
on_cfg="['quote_fees_enabled' => '1', 'connection_quote_full_enabled' => '1', 'ai_fact_kit_taxes' => \$I, 'ai_fact_prices' => \$I, 'connection_quote_tax_line' => \$I]"
KEPT_GLOB() { ls "$W/logs"/qf-wording-kept*.json 2>/dev/null | wc -l; }

echo "S1 the switch-on, both switches on, the interim sentence in force, YES"
install t108 "$on_cfg"; answer YES
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 0 ] && echo 1)" "S1 exit 0 (rc=$rc)"
ok "$([ "$(read_key ai_fact_kit_taxes)" = "$KIT_ON|$KIT_ON" ] && echo 1)" "S1 ai_fact_kit_taxes is the switch-on text in the file and the store row"
ok "$([ "$(read_key ai_fact_prices)" = "$PRICES_ON|$PRICES_ON" ] && echo 1)" "S1 ai_fact_prices is the switch-on text in both"
ok "$([ "$(read_key connection_quote_tax_line)" = "$INTERIM|$INTERIM" ] && echo 1)" "S1 connection_quote_tax_line unchanged in both"
ok "$([ -f "$W/logs/qf-wording-kept.json" ] && [ "$(stat -c %a "$W/logs/qf-wording-kept.json")" = 600 ] && echo 1)" "S1 the kept copy exists, mode 600"
ok "$(php -r '$k=json_decode(file_get_contents($argv[1]),true); $i=$argv[2]; echo ($k["values"]["ai_fact_kit_taxes"]===$i && $k["values"]["ai_fact_prices"]===$i && $k["values"]["connection_quote_tax_line"]===$i && strpos((string)($k["rows"]["TOTAL_TO_GET_CONNECTED"]["wa_answer"]??""), "wa ")===0) ? 1 : 0;' "$W/logs/qf-wording-kept.json" "$INTERIM")" "S1 the copy holds the three interim texts and the two Knowledge Base rows"
LOGF="$(ls "$W/logs"/qf-wording-switch-on-*.log | head -1)"
ok "$( ! grep -qF "$KB_SECRET" "$LOGF" && ! grep -qF "$INTERIM" "$LOGF" && echo 1)" "S1 the log holds neither a Knowledge Base text nor the texts kept"
ok "$(grep -q "TBC_REGULATORY and TOTAL_TO_GET_CONNECTED" "$LOGF" && grep -q "== saved" "$LOGF" && echo 1)" "S1 the log says saved and names the two rows to reword"
ok "$(printf '%s' "$out" | grep -q 'is the interim sentence' && echo 1)" "S1 the status names the interim sentence (lengths and sha256 only)"

echo "S2 run again: already saved, nothing written, the copy untouched"
k1="$(sha256sum < "$W/logs/qf-wording-kept.json")"; answer YES
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 0 ] && printf '%s' "$out" | grep -q 'already are the switch-on texts' && [ "$(sha256sum < "$W/logs/qf-wording-kept.json")" = "$k1" ] && echo 1)" "S2 exit 0, nothing to do, the copy the same"

echo "S3 the restore on 5.18.108, RESTORE"
answer RESTORE
out="$(bash "$W/sd/qf-wording-restore.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 0 ] && echo 1)" "S3 exit 0 (rc=$rc)"
for k in ai_fact_kit_taxes ai_fact_prices connection_quote_tax_line; do
  ok "$([ "$(read_key $k)" = "$INTERIM|$INTERIM" ] && echo 1)" "S3 $k is the interim sentence again in both"
done
ok "$([ ! -e "$W/logs/qf-wording-kept.json" ] && [ "$(ls "$W/logs"/qf-wording-kept-restored-*.json 2>/dev/null | wc -l)" = 1 ] && echo 1)" "S3 the copy is renamed kept-restored-*"
ok "$(printf '%s' "$out" | grep -q 'THE TWO PART QF SWITCHES DO NOT BOTH READ OFF' && echo 1)" "S3 the switches still on are said in capitals (not refused)"
RLOG="$(ls "$W/logs"/qf-wording-restore-*.log | head -1)"
ok "$( ! grep -qF "$KB_SECRET" "$RLOG" && ! grep -qF "$INTERIM" "$RLOG" && echo 1)" "S3 the restore's log holds no kept text"
answer YES
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 0 ] && [ -f "$W/logs/qf-wording-kept.json" ] && echo 1)" "S3 after the restore, a switch-on runs again and keeps a fresh copy"

echo "S4 refused: both switches off"
install t108 "['ai_fact_kit_taxes' => \$I, 'ai_fact_prices' => \$I]"; answer YES
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && printf '%s' "$out" | grep -q 'do not both read on' && [ "$(KEPT_GLOB)" = 0 ] && [ "$(read_key ai_fact_kit_taxes)" = "$INTERIM|$INTERIM" ] && echo 1)" "S4 exit 1, nothing kept, nothing changed"

echo "S5 refused: the full switch on, the fees switch off"
install t108 "['connection_quote_full_enabled' => '1', 'ai_fact_kit_taxes' => \$I, 'ai_fact_prices' => \$I]"; answer YES
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && [ "$(KEPT_GLOB)" = 0 ] && [ "$(read_key ai_fact_prices)" = "$INTERIM|$INTERIM" ] && echo 1)" "S5 exit 1, nothing kept, nothing changed"

echo "S6 the store row says off while the file says on"
install t108 "$on_cfg"
DN_VAULT_FILE="$W/vault-none.json" php -r '$p=new PDO("sqlite:".$argv[1]); $d=(array)json_decode((string)$p->query("SELECT data FROM kyc_config WHERE id=0")->fetchColumn(),true); $d["quote_fees_enabled"]="0"; $s=$p->prepare("UPDATE kyc_config SET data=? WHERE id=0"); $s->execute([json_encode($d)]);' "$W/plugins/.$P-data/plugin.sqlite3"
answer YES; out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && [ "$(KEPT_GLOB)" = 0 ] && echo 1)" "S6 exit 1: both places must read on"

echo "S7 answered NO: nothing changed, nothing kept"
install t108 "$on_cfg"; answer NO
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 2 ] && [ "$(KEPT_GLOB)" = 0 ] && [ "$(read_key ai_fact_kit_taxes)" = "$INTERIM|$INTERIM" ] && echo 1)" "S7 exit 2, nothing kept, nothing changed"
answer YES; out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 0 ] && echo 1)" "S7 a NO leaves no trap: the next run saves"

echo "S8 refused: a kept copy already exists"
install t108 "$on_cfg"; echo '{"values":{}}' > "$W/logs/qf-wording-kept.json"; chmod 600 "$W/logs/qf-wording-kept.json"; answer YES
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && [ "$(cat "$W/logs/qf-wording-kept.json")" = '{"values":{}}' ] && [ "$(read_key ai_fact_kit_taxes)" = "$INTERIM|$INTERIM" ] && echo 1)" "S8 exit 1, the copy and the settings untouched"

echo "S9 refused on 5.18.107; the restore works on 5.18.107 (after a rollback)"
install t108 "$on_cfg"; answer YES; bash "$W/sd/qf-wording-switch-on.sh" >/dev/null 2>&1
rm -rf "$W/plugins/$P"; cp -a "$W/t107/$P" "$W/plugins/$P"; printf '{"pluginDataDir":"%s"}' "$W/plugins/.$P-data" > "$W/plugins/$P/ucrm.json"
mv "$W/logs/qf-wording-kept.json" "$W/kept.save"; answer YES
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && printf '%s' "$out" | grep -q 'is not 5.18.108' && echo 1)" "S9 the switch-on refuses on 5.18.107"
mv "$W/kept.save" "$W/logs/qf-wording-kept.json"; answer RESTORE
out="$(bash "$W/sd/qf-wording-restore.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 0 ] && [ "$(read_key ai_fact_prices)" = "$INTERIM|$INTERIM" ] && [ "$(read_key ai_fact_kit_taxes)" = "$INTERIM|$INTERIM" ] && echo 1)" "S9 the restore on 771a3c1's tree puts the interim texts back in both"

echo "S10 a key absent before is cleared again by the restore"
install t108 "['quote_fees_enabled' => '1', 'connection_quote_full_enabled' => '1', 'ai_fact_kit_taxes' => \$I, 'ai_fact_prices' => \$I]"; answer YES
bash "$W/sd/qf-wording-switch-on.sh" >/dev/null 2>&1; answer RESTORE
out="$(bash "$W/sd/qf-wording-restore.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 0 ] && case "$(read_key connection_quote_tax_line)" in '<absent>|<absent>'|'<empty>|<empty>'|'<absent>|<empty>'|'<empty>|<absent>') echo 1 ;; esac)" "S10 connection_quote_tax_line absent before, absent (or empty) after"

echo "S11 the restore answered NO, and with no copy"
install t108 "$on_cfg"; answer YES; bash "$W/sd/qf-wording-switch-on.sh" >/dev/null 2>&1; answer NO
out="$(bash "$W/sd/qf-wording-restore.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 2 ] && [ -f "$W/logs/qf-wording-kept.json" ] && [ "$(read_key ai_fact_kit_taxes)" = "$KIT_ON|$KIT_ON" ] && echo 1)" "S11 NO: exit 2, the switch-on texts stay, the copy stays"
rm -f "$W/logs/qf-wording-kept.json"; answer RESTORE
out="$(bash "$W/sd/qf-wording-restore.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && printf '%s' "$out" | grep -q 'no kept copy' && echo 1)" "S11 no copy: refused"

echo "S12 a deploy script running: both refuse"
install t108 "$on_cfg"; answer YES
cp /bin/sleep "$W/deploy-5.18.108.sh"; "$W/deploy-5.18.108.sh" 30 & dp=$!
sleep 0.3
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && printf '%s' "$out" | grep -q 'deploy script is running' && [ "$(KEPT_GLOB)" = 0 ] && echo 1)" "S12 the switch-on refuses"
echo '{"values":{}}' > "$W/logs/qf-wording-kept.json"; answer RESTORE
out="$(bash "$W/sd/qf-wording-restore.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && printf '%s' "$out" | grep -q 'answer anything but ROLLBACK' && echo 1)" "S12 the restore refuses and says how to leave a waiting rollback"
kill "$dp" 2>/dev/null; wait "$dp" 2>/dev/null; rm -f "$W/logs/qf-wording-kept.json"

echo "S13 no terminal: refused"
install t108 "$on_cfg"; export DNB_TTY_IN="$W/no-such-tty"
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && [ "$(KEPT_GLOB)" = 0 ] && echo 1)" "S13 exit 1, nothing kept"

echo "S14 the installed release's FEE_NOTE differs: refused"
install t108 "$on_cfg"; answer YES
sed -i "s/its amount is in our price list\./its amount is in our list./" "$W/plugins/$P/lib/KitTaxNote.php"
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && printf '%s' "$out" | grep -q "FEE_NOTE is not this script" && [ "$(KEPT_GLOB)" = 0 ] && echo 1)" "S14 exit 1, nothing kept"

echo "S15 a book owned by root: refused"
install t108 "$on_cfg"; answer YES
sed -i 's/echo "33:33"/echo "0:0"/' "$W/bin/docker"
out="$(bash "$W/sd/qf-wording-switch-on.sh" 2>&1)"; rc=$?
ok "$([ "$rc" = 1 ] && printf '%s' "$out" | grep -q "book is root's" && echo 1)" "S15 exit 1"
sed -i 's/echo "0:0"/echo "33:33"/' "$W/bin/docker"

echo "$PASS passed, $FAIL failed"
[ "$FAIL" = 0 ]
