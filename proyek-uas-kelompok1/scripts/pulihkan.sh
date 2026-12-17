#!/usr/bin/env bash
# Pemulihan basis data dari dump terenkripsi terakhir. Pakai: bash pulihkan.sh [file.sql.gz.enc]
# Mencetak RTO (detik) dan selisih data (RPO terukur).
set -euo pipefail
source "$HOME/proyek-uas/scripts/db-ops.sh"
KEY="$HOME/.toko-backup.key"
F="${1:-$(ls -t "$TOKO_ROOT"/snap/dump/db-*.enc | head -1)}"
T0=$(date +%s.%N); bukti "MULAI pulih dari $F"
docker compose up -d db; sleep 5
case $DB_KIND in postgres) docker compose exec -T db psql -U "$DB_USER" postgres -c "DROP DATABASE IF EXISTS $DB_NAME;" -c "CREATE DATABASE $DB_NAME OWNER $DB_USER;";; esac
openssl enc -d -aes-256-cbc -pbkdf2 -pass file:"$KEY" -in "$F" | gunzip | db_restore >/dev/null
docker compose up -d
until curl -sf "$BASE_URL/" >/dev/null 2>&1; do sleep 1; done
T1=$(date +%s.%N)
echo "RTO = $(echo "$T1 - $T0" | bc) detik"; echo "Pesanan setelah pulih = $(db_count)"
bukti "SELESAI pulih"
