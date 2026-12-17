# db-ops.sh - fungsi dump/restore/hitung baris sesuai DB_KIND (di-source oleh skrip lain)
source "$HOME/proyek-uas/env.sh"
cd "$HOME/proyek-uas"
db_dump()  { case $DB_KIND in
  postgres) docker compose exec -T db pg_dump -U "$DB_USER" "$DB_NAME";;
  mariadb)  docker compose exec -T db mariadb-dump -u"$DB_USER" -p"$(cat secrets/db_password)" "$DB_NAME";;
  sqlite)   sqlite3 "$TOKO_ROOT/db/toko.db" .dump;; esac; }
db_restore(){ case $DB_KIND in
  postgres) docker compose exec -T db psql -U "$DB_USER" "$DB_NAME";;
  mariadb)  docker compose exec -T db mariadb -u"$DB_USER" -p"$(cat secrets/db_password)" "$DB_NAME";;
  sqlite)   sqlite3 "$TOKO_ROOT/db/toko.db";; esac; }
db_count() { case $DB_KIND in   # jumlah pesanan; SESUAIKAN nama tabel 'pesanan'
  postgres) docker compose exec -T db psql -U "$DB_USER" "$DB_NAME" -tAc "SELECT count(*) FROM pesanan";;
  mariadb)  docker compose exec -T db mariadb -u"$DB_USER" -p"$(cat secrets/db_password)" "$DB_NAME" -N -e "SELECT count(*) FROM pesanan";;
  sqlite)   sqlite3 "$TOKO_ROOT/db/toko.db" "SELECT count(*) FROM pesanan";; esac; }
