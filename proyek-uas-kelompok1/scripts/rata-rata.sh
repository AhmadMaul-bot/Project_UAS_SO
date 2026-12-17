#!/usr/bin/env bash
# Rata-rata 3x per label dan jumlah pembeli. Pakai: bash scripts/rata-rata.sh baseline|optimasi
F="$HOME/proyek-uas/hasil/ringkasan-${1:?label}.csv"
awk -F, 'NR>1{k=$3; n[k]++; p[k]+=$4; g[k]+=$6; r[k]+=$8; s[k]+=($11-$10)/1024; o[k]+=$12; m[k]+=$13}
END{printf "%-8s %-4s %-10s %-10s %-10s %-14s %-10s %-4s\n","pembeli","n","p95_ms","gagal_%","rps","swap_naik_MiB","so_maks","OOM";
for(k in n) printf "%-8s %-4d %-10.1f %-10.2f %-10.1f %-14.1f %-10.0f %-4d\n",k,n[k],p[k]/n[k],100*g[k]/n[k]/k,r[k]/n[k],s[k]/n[k],o[k]/n[k],m[k]}' "$F"
