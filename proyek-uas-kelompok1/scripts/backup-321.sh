#!/usr/bin/env bash
# Backup 3-2-1: (1) data aktif + snapshot Btrfs, (2) dump terenkripsi di media kedua, (3) salinan offsite
set -euo pipefail
source "$HOME/proyek-uas/scripts/db-ops.sh"
TS=$(date +%Y%m%d-%H%M%S)
# Kunci enkripsi: file ~/.toko-backup.key (chmod 600), JANGAN ikut dikumpulkan
KEY="$HOME/.toko-backup.key"; [ -f "$KEY" ] || { openssl rand -base64 32 > "$KEY"; chmod 600 "$KEY"; }
mkdir -p "$TOKO_ROOT/snap/dump"
DUMP="$TOKO_ROOT/snap/dump/db-$TS.sql.gz.enc"
db_dump | gzip | openssl enc -aes-256-cbc -pbkdf2 -salt -pass file:"$KEY" -out "$DUMP"
sync
sudo btrfs subvolume snapshot -r "$TOKO_ROOT/images" "$TOKO_ROOT/snap/images-$TS" >/dev/null
sudo btrfs subvolume snapshot -r "$TOKO_ROOT/db"     "$TOKO_ROOT/snap/db-$TS"     >/dev/null
echo "$TS" > "$TOKO_ROOT/snap/LAST"
sudo mkdir -p "$MEDIA2/toko" && sudo chown "$USER" "$MEDIA2/toko"
cp "$DUMP" "$MEDIA2/toko/"
tar czf - -C "$TOKO_ROOT/snap" "images-$TS" | openssl enc -aes-256-cbc -pbkdf2 -salt -pass file:"$KEY" -out "$MEDIA2/toko/images-$TS.tar.gz.enc"
if [ -n "$OFFSITE" ]; then scp -q "$MEDIA2/toko/"*"$TS"* "$OFFSITE/" && echo "offsite: OK" || echo "offsite: GAGAL"; else echo "offsite: tarik dari Windows -> scp $USER@$(hostname -I | awk '{print $1}'):$MEDIA2/toko/*$TS* D:\\offsite\\"; fi
bukti "backup-321 $TS"; ls -lh "$TOKO_ROOT/snap" "$MEDIA2/toko" | tail -n 20
sudo btrfs subvolume list "$TOKO_ROOT" | grep snap
