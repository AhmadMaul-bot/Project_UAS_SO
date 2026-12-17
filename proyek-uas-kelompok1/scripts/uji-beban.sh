#!/usr/bin/env bash
# Catatan: baris data vmstat pertama (rata-rata sejak boot) dilewati (NR>3).
# Uji beban flash sale: LABEL = baseline | optimasi ; 3 pengulangan x (200 dan 500 pembeli)
# Pakai: bash scripts/uji-beban.sh baseline
set -uo pipefail
source "$HOME/proyek-uas/env.sh"
LABEL="${1:?label: baseline|optimasi}"
OUT="$HOME/proyek-uas/hasil"; mkdir -p "$OUT"
CSV="$OUT/ringkasan-$LABEL.csv"
echo "label,run,pembeli,p95_ms,median_ms,gagal,non2xx,rps,stok_akhir,swap_kB_awal,swap_kB_akhir,so_maks_kBs,oomkilled" > "$CSV"
sudo -v
printf '%s' "$CHECKOUT_BODY" > /tmp/body.json
ulimit -n 4096
for RUN in 1 2 3; do
 for N in 200 500; do
  eval "$RESET_CMD" >/dev/null 2>&1
  TAG="$LABEL-run$RUN-c$N"
  SW0=$(awk '/SwapTotal/{t=$2}/SwapFree/{f=$2}END{print t-f}' /proc/meminfo)
  vmstat 1 25 > "$OUT/vmstat-$TAG.txt" &
  VP=$!
  ( for i in $(seq 1 12); do docker stats --no-stream; sleep 2; done ) > "$OUT/dstats-$TAG.txt" 2>&1 &
  DP=$!
  ab -l -n "$N" -c "$N" -p /tmp/body.json -T application/json -s 30 \
     "$BASE_URL$CHECKOUT_PATH" > "$OUT/ab-$TAG.txt" 2>&1
  wait $VP $DP 2>/dev/null
  SW1=$(awk '/SwapTotal/{t=$2}/SwapFree/{f=$2}END{print t-f}' /proc/meminfo)
  P95=$(awk '/ 95% /{print $2}' "$OUT/ab-$TAG.txt")
  MED=$(awk '/ 50% /{print $2}' "$OUT/ab-$TAG.txt")
  FAIL=$(awk '/^Failed requests/{print $3}' "$OUT/ab-$TAG.txt")
  N2=$(awk '/^Non-2xx responses/{print $3}' "$OUT/ab-$TAG.txt"); N2=${N2:-0}
  RPS=$(awk '/^Requests per second/{print $4}' "$OUT/ab-$TAG.txt")
  STOK=$(eval "$STOK_CMD" 2>/dev/null | tr -d '\n' | cut -c1-80)
  SOMAX=$(awk 'NR>3 && $8+0>m{m=$8+0}END{print m+0}' "$OUT/vmstat-$TAG.txt")
  OOM=$(sudo docker ps -aq | xargs -r sudo docker inspect -f '{{.Name}}={{.State.OOMKilled}}' | grep -c true || true)
  echo "$LABEL,$RUN,$N,$P95,$MED,$FAIL,$N2,$RPS,\"$STOK\",$SW0,$SW1,$SOMAX,$OOM" >> "$CSV"
  bukti "$TAG selesai"; tail -n 1 "$CSV"
  sleep 5
 done
done
echo "Ringkasan: $CSV"; column -s, -t "$CSV"
