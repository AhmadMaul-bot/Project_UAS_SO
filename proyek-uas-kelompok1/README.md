# Proyek dan UAS Sistem Operasi: Deploy dan Optimasi Layanan Toko Online UMKM berbasis Container

Sistem Operasi, Kelas D, Informatika UNSAP, Kelompok 1.

| Anggota | NIM | Peran |
| --- | --- | --- |
| Ahmad Maulana | 250660121031 | R1 Arsitek dan Integrator |
| Anggara Muzaky Bahtiar | 250660121022 | R2 Penyimpanan dan Pemulihan (dengan R4 Kinerja dan Memori) |
| Padli Badzara Hanurbara | 250660121036 | R3 Keamanan |

Hostname VM: `srv-250660121031` (Debian 13, Docker 26.1.5, Docker Compose).
Repositori terkait: laporan K-6 (SO perangkat kasir) di https://github.com/AhmadMaul-bot/TK6.

## Isi

| Lokasi | Isi |
| --- | --- |
| `compose.baseline.yml` | Konfigurasi sebelum optimasi (nginx:latest, postgres:16, tanpa batas sumber daya, mode checkout `naive`, kata sandi plaintext) |
| `docker-compose.yml` | Konfigurasi sesudah optimasi dan hardening (batas CPU dan memori, non-root, `cap_drop: ALL`, rootfs read-only, secret, mode `atomic`) |
| `toko-umkm/` | Kit toko pengganti (Flask + gunicorn + PostgreSQL): `api/` (Dockerfile, `app.py`), `nginx/nginx.conf`, `flash_sale.py` |
| `env.sh` | Variabel lingkungan dan fungsi pembantu (`bukti`, pembungkus `docker` dengan `sudo`) |
| `scripts/` | `setup-btrfs.sh`, `build-api.sh`, `uji-beban.sh`, `rata-rata.sh`, `reset-stok.sh`, `stok.sh`, `backup-321.sh`, `pulihkan.sh`, `cek-hardening.sh`, `db-ops.sh`, `kumpulkan-hasil.sh` |
| `hasil/` | Data mentah hasil uji (lihat `hasil/README.md`) |
| `bukti/` | Tangkapan layar (`gambar/`), tabel dalam bentuk gambar (`tabel/`), dan indeks keterangan (`bukti/README.md`) |
| `docs/` | Laporan UAS final (docx dan pdf) dan naskah video |

Catatan penting: starter kit Modul 0 tidak tersedia di VM kami, sehingga `toko-umkm/` adalah kit pengganti buatan kelompok. Hasil kinerja tidak dapat dibandingkan langsung dengan kit dosen. Perubahan ini sudah dicatat di laporan (Bab 3 dan 5) dan perlu dikonfirmasi ke dosen.

## Prasyarat

VM Linux dengan akses `sudo`, Docker dan Docker Compose, `apache2-utils` (perintah `ab`), `btrfs-progs`, `bc`, `openssl`, dan Python 3. Akun tidak berada di grup `docker`, sehingga `env.sh` membungkus `docker` dengan `sudo`.

## Cara menjalankan

Salin folder ini ke `~/proyek-uas` di VM, lalu:

```bash
cd ~/proyek-uas && source env.sh

# 1. Volume Btrfs 3 GiB (loopback) dengan subvolume db, images, snap di /srv/toko
bash scripts/setup-btrfs.sh
sudo chown -R 999:999 /srv/toko/db      # uid postgres pada konfigurasi optimasi

# 2. Rahasia basis data (JANGAN dimasukkan ke repositori)
mkdir -p secrets && chmod 700 secrets
openssl rand -base64 18 > secrets/db_password && chmod 644 secrets/db_password

# 3. Bangun image API (builder klasik; compose build butuh buildx >= 0.17 yang belum ada di VM)
bash scripts/build-api.sh

# 4. Fase baseline
export COMPOSE_FILE=compose.baseline.yml
docker compose up -d
bash scripts/uji-beban.sh baseline        # 3 putaran x (200 dan 500 pembeli) -> hasil/ringkasan-baseline.csv
bash scripts/rata-rata.sh baseline
python3 toko-umkm/flash_sale.py --buyers 500

# 5. Fase optimasi
docker compose down
unset COMPOSE_FILE
sudo sysctl -w vm.swappiness=10
echo madvise | sudo tee /sys/kernel/mm/transparent_hugepage/enabled
docker compose up -d
bash scripts/uji-beban.sh optimasi
bash scripts/rata-rata.sh optimasi

# 6. Backup 3-2-1 dan pemulihan
bash scripts/backup-321.sh
bash scripts/pulihkan.sh                  # mencetak RTO

# 7. Hardening: bandingkan sebelum dan sesudah
bash scripts/cek-hardening.sh sebelum     # jalankan pada konfigurasi baseline
bash scripts/cek-hardening.sh sesudah     # jalankan pada konfigurasi optimasi
```

Catatan kata sandi: PostgreSQL menyimpan kata sandi pengguna saat data pertama kali dibuat. Bila data awal dibuat pada baseline (`toko123`), isi `secrets/db_password` dengan kata sandi yang sama, atau ubah di database dengan `ALTER USER toko PASSWORD '...'` sebelum beralih ke konfigurasi optimasi. Perintah pada langkah 2 hanya berlaku untuk instalasi baru.

Pada baseline, `compose.baseline.yml` memakai kata sandi `toko123` yang sengaja plaintext sebagai kondisi awal (temuan I-7 F-09). Jangan memakainya di lingkungan nyata.

Catatan pengaturan: konfigurasi optimasi mengganti image database ke `postgres:16-bookworm`. Setelah pergantian image, versi collation glibc berbeda dan pemulihan dapat gagal. Perbaikannya (sudah dilakukan sekali) adalah `REINDEX` dan `ALTER DATABASE ... REFRESH COLLATION VERSION` pada database `toko`, `template1`, dan `postgres`. Rinciannya ada di laporan Bab 4.3.

## Ringkasan hasil

Angka diambil dari laporan (`docs/`), rata-rata tiga putaran, uji `ab` terhadap `POST /checkout` (stok awal produk P999 = 20).

| Metrik | Baseline | Optimasi | Perubahan |
| --- | --- | --- | --- |
| p95, 200 pembeli | 1.101 ms | 898,3 ms | turun 18,4% |
| p95, 500 pembeli | 3.289 ms | 2.272,7 ms | turun 30,9% |
| Throughput, 200 / 500 pembeli | 173,0 / 144,2 req/detik | 209,2 / 206,4 req/detik | naik 20,9% / 43,2% |
| Stok akhir (overselling) | −3 dan −1 (23 dan 21 pesanan) | 0 (20 pesanan) | tidak ada overselling |
| Flash sale `flash_sale.py`, 500 pembeli | 22 pesanan, stok −2 | 20 pesanan, stok 0 | aman |
| Request gagal, OOM-kill | 0, 0 | 0, 0 | |
| RTO skenario A (DROP TABLE) | | 8,62 detik dan 8,48 detik | RPO 5 pesanan |
| RTO skenario B (snapshot Btrfs) | | 5 detik | 3 pesanan kembali |
| Kerentanan Trivy (image web) | 131 (CRITICAL 1) | 78 (CRITICAL 3) | |

Metrik yang belum memenuhi target atau hanya sebagian: p95 pada 500 pembeli 2.273 ms (target 2.000 ms, tercapai sebagian), temuan I-7 F-01 (login sandi SSH), F-05 (25 paket tertunda), dan F-07 (CRITICAL naik karena image Alpine sudah tidak didukung) tertangani sebagian.

## Keterbatasan

- Pengujian pada satu VM di laptop Windows; offsite dan media kedua disimulasikan pada laptop yang sama sehingga tidak mewakili kegagalan fisik.
- Skenario pemulihan A diulang dua kali, B satu kali, C (kehilangan VM) tidak diuji; jadwal backup tiap 15 menit baru rancangan.
- Sebagian percepatan berasal dari hilangnya jeda simulasi 5 ms pada kit pengganti.
- Aplikasi POS K-6 berdiri sendiri (SQLite lokal) dan belum memanggil API toko. Hanya Linux yang dijalankan pada K-6.
- Tidak dikerjakan: Kubernetes dan multi-node, load balancer ganda, replikasi basis data, LUKS, HTTPS dengan domain nyata, uji antar-internet, dan lalu lintas pengguna sungguhan (alasan di laporan Bab 1.4).

## Video

Tautan video presentasi final: **[isi tautan YouTube di sini]**

## Keamanan repositori

`secrets/`, `~/.toko-backup.key`, dan dump terenkripsi (`*.enc`) tidak boleh dimasukkan. Lihat `.gitignore`.
