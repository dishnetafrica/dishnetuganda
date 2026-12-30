#!/bin/sh
# voiceack_pair_e4.sh (a copy of cut109/voiceack_pair.sh, its own output folder) — root docs/81 §R.5: test_voice_ack alone on cut 3 (3dceff8) and on the live release (3767406), back to back
# in the same hour, as cut3check.sh runs it (its own vault, ulimit -v 6000000), to name its six FAILs as shared or not.
OUT=/tmp/claude-0/-home-user-dishnetuganda/24e2e11c-566f-5aa4-a11b-ebc146471ab5/scratchpad/cut109c3/vpair
for pair in "3dceff8:/home/user/r109c3-suite" "3767406:/home/user/r108-suite"; do
  c=${pair%%:*}; wt=${pair#*:}
  [ "$(git -C "$wt" rev-parse --short=7 HEAD)" = "$c" ] && [ -z "$(git -C "$wt" status --porcelain)" ] || { echo "REFUSED: $wt"; exit 3; }
  V="$(mktemp -d -t dn-va-vaults.XXXXXX)"; log="$OUT/voiceack_pair_$c.log"
  echo "== $c start $(date -u +%FT%TZ) kampala $(TZ=Africa/Kampala date '+%a %H:%M')" > "$log"
  ( ulimit -v 6000000; cd "$wt/dishnet-hybrid-sudan/tests" && DN_VAULT_FILE="$V/v.json" timeout 3600 php test_voice_ack.php ) >> "$log" 2>&1; rc=$?
  echo "== rc=$rc end $(date -u +%FT%TZ) ok $(grep -cE '^[[:space:]]*(ok|PASS)[[:space:]]' "$log") FAIL $(grep -cE '^[[:space:]]*FAIL[[:space:]]' "$log") dirty-after $(git -C "$wt" status --porcelain | wc -l)" >> "$log"
  rm -rf "${V:?}"; tail -1 "$log"
done
