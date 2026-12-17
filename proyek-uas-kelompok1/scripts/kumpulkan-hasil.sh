#!/usr/bin/env bash
# Mengemas data mentah hasil uji (folder hasil/) untuk dimasukkan ke repositori.
# Jalankan DI VM: bash scripts/kumpulkan-hasil.sh
# Tidak menyertakan kunci (~/.toko-backup.key), folder secrets/, maupun dump database terenkripsi (*.enc).
set -euo pipefail
cd "$HOME/proyek-uas"
OUT="$HOME/hasil-uas-$(date +%Y%m%d-%H%M%S).tgz"
( cd hasil && sha256sum $(ls | grep -v -E '\.(enc|key)$' | grep -v SHA256SUMS) > SHA256SUMS ) 2>/dev/null || true
tar czf "$OUT" --exclude='*.enc' --exclude='*.key' --exclude='secrets' hasil
echo "Dibuat: $OUT"; tar tzf "$OUT" | head -n 40
echo "Salin ke Windows (jalankan di PowerShell Windows): scp $USER@$(hostname -I | awk '{print $1}'):$OUT ."
