# env.sh - ubah nilai sesuai starter kit toko-umkm (Modul 0), lalu: source env.sh
export KIT_DIR="$HOME/proyek-uas/toko-umkm"   # kit pengganti buatan kelompok
export BASE_URL="http://127.0.0.1"          # alamat Nginx dari dalam VM
export CHECKOUT_PATH="/checkout"
export CHECKOUT_BODY='{"produk":"P999","qty":1}'   
export DB_KIND="postgres"                   # postgres | mariadb | sqlite
export DB_USER="toko"; export DB_NAME="toko"
export TOKO_ROOT="/srv/toko"                # mount Btrfs (setup-btrfs.sh)
export MEDIA2="/mnt/media2"                 # media penyimpanan kedua
export OFFSITE=""   # opsional "user@host:/path"; bila kosong, salinan offsite ditarik dari Windows (lihat panduan)
# Perintah baca & reset stok P999. SESUAIKAN dengan API/DB kit:
export STOK_CMD='bash $HOME/proyek-uas/scripts/stok.sh'
export RESET_CMD='bash $HOME/proyek-uas/scripts/reset-stok.sh'
# Cetak penanda bukti: hostname + date harus muncul di tiap tangkapan layar
bukti() { echo "== $(hostname) | $(date '+%F %T %Z') | $* =="; }
export -f bukti 2>/dev/null || true
# Akun ini bukan anggota grup docker (temuan I-7): semua perintah docker lewat sudo
docker() { if [ -n "${COMPOSE_FILE:-}" ]; then sudo env COMPOSE_FILE="$COMPOSE_FILE" docker "$@"; else sudo docker "$@"; fi; }
export -f docker 2>/dev/null || true
