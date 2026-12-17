#!/usr/bin/env bash
# Cetak stok dan jumlah pesanan P999 langsung dari basis data
source "$HOME/proyek-uas/env.sh"; cd "$HOME/proyek-uas"
docker compose exec -T db psql -U "$DB_USER" "$DB_NAME" -tA -F' ' -c "SELECT 'stok='||stok||' pesanan='||(SELECT count(*) FROM pesanan) FROM produk WHERE id='P999'" | tr -d '\r'
