#!/usr/bin/env bash
# Menyiapkan Btrfs loopback untuk data toko (K-4): subvolume db, images, snap
set -euo pipefail
source "$HOME/proyek-uas/env.sh"
IMG=/var/lib/toko-btrfs.img
sudo apt-get install -y btrfs-progs >/dev/null
[ -f "$IMG" ] || sudo truncate -s 3G "$IMG"
sudo blkid "$IMG" >/dev/null 2>&1 || sudo mkfs.btrfs -f -L toko "$IMG"
sudo mkdir -p "$TOKO_ROOT"
mountpoint -q "$TOKO_ROOT" || sudo mount -o loop,compress=zstd:1 "$IMG" "$TOKO_ROOT"
grep -q toko-btrfs /etc/fstab || echo "$IMG $TOKO_ROOT btrfs loop,compress=zstd:1 0 0" | sudo tee -a /etc/fstab >/dev/null
for s in db images snap; do
  sudo btrfs subvolume show "$TOKO_ROOT/$s" >/dev/null 2>&1 || sudo btrfs subvolume create "$TOKO_ROOT/$s"
done
sudo chown -R "$(id -u):$(id -g)" "$TOKO_ROOT/images" "$TOKO_ROOT/snap"
bukti setup-btrfs; df -hT "$TOKO_ROOT"; sudo btrfs subvolume list "$TOKO_ROOT"
