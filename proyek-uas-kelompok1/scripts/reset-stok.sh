#!/usr/bin/env bash
source "$HOME/proyek-uas/env.sh"; cd "$HOME/proyek-uas"
docker compose exec -T db psql -U "$DB_USER" "$DB_NAME" -qc "UPDATE produk SET stok=20 WHERE id='P999'; TRUNCATE pesanan RESTART IDENTITY;"
