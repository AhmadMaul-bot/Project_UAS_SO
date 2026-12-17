# Bukti

Semua tangkapan layar menampilkan hostname VM `srv-250660121031` dan waktu (baris `==`). Nomor gambar sama dengan nomor pada laporan (`docs/D_Laporan_Proyek_UAS_Kelompok1.docx`).

## Gambar

| Nomor | Berkas | Keterangan |
| --- | --- | --- |
| Gambar 3.1 | `gambar/Gambar_3.1_Arsitektur.png` | Arsitektur: perangkat klien → host → VM → container → volume Btrfs → media kedua dan offsite. |
| Gambar 3.2 | `gambar/Gambar_3.2.png` | Integrasi awal (baseline): tiga container Up, API mode naive menjawab, P999 stok 20 dan pesanan 0. Kolom MEM LIMIT 1,89 GiB berarti belum ada batas memori. Hostname VM dan waktu terlihat pada baris ==. |
| Gambar 3.3 | `gambar/Gambar_3.3.png` | Volume Btrfs 3 GiB (loopback, kompresi zstd) terpasang pada /srv/toko dengan subvolume db, images, dan snap. |
| Gambar 3.4 | `gambar/Gambar_3.4_K6.png` | Antarmuka web POS pada http://127.0.0.1:8765/ setelah dua transaksi (K-6, Potato): omzet Rp 160.000, sisa stok 469 unit, dan pratinjau struk QRIS. |
| Gambar 3.5 | `gambar/Gambar_3.5_K6.png` | Tahap 3 K-6: jejak memori proses POS, uji 50 transaksi (154,62 transaksi/detik), kontroler cgroup v2, dan batas systemd. |
| Gambar 3.6 | `gambar/Gambar_3.6_K6.png` | Tahap 4 K-6: audit izin, AppArmor, hardening systemd, rencana firewall LAN (mode simulasi), dan backup SQLite terverifikasi SHA-256. |
| Gambar 3.7 | `gambar/Gambar_3.7.png` | Klien (PowerShell di host Windows) mengirim POST /checkout ke http://192.168.180.132/; Nginx 1.27.5 menjawab HTTP 200 {"status":"ok"}. Hostname dan waktu VM terlihat pada baris ssh. |
| Gambar 4.1 | `gambar/Gambar_4.1.png` | Baseline: ringkasan rata-rata.sh dan CSV tiga putaran × 200 dan 500 pembeli (stok akhir negatif pada semua putaran). |
| Gambar 4.2 | `gambar/Gambar_4.2.png` | Baseline, putaran 1 (500 pembeli): Failed requests 0, Non-2xx 479 (stok habis), 136,23 req/detik, p95 3.413 ms. |
| Gambar 4.3 | `gambar/Gambar_4.3.png` | Baseline: vmstat 1 selama uji 500 pembeli (so 0 sesudah baris pertama) dan free -h (tersedia 854 Mi, swap terpakai 104 Mi). |
| Gambar 4.4 | `gambar/Gambar_4.4.png` | Baseline, flash_sale.py 500 pembeli: 22 pesanan untuk stok 20, stok akhir −2, OVERSELLING TERDETEKSI. |
| Gambar 4.5 | `gambar/Gambar_4.5.png` | Sebelum penyetelan host: THP [always]. sysctl tidak ada pada PATH pengguna biasa sehingga nilai vm.swappiness awal tidak terekam; nilai bawaan kernel adalah 60. |
| Gambar 4.6 | `gambar/Gambar_4.6.png` | Sesudah penyetelan host: vm.swappiness 10 dan THP [madvise]. |
| Gambar 4.7 | `gambar/Gambar_4.7.png` | Stack optimasi: tiga container Up, batas 64 MiB (nginx), 256 MiB (api), 384 MiB (db), API mode atomic, stok 20 dan pesanan 0. |
| Gambar 4.8 | `gambar/Gambar_4.8.png` | Optimasi: ringkasan rata-rata.sh dan CSV, serta ab putaran 1 (500 pembeli): Failed 0, Non-2xx 480, 231,07 req/detik, p95 2.021 ms. |
| Gambar 4.9 | `gambar/Gambar_4.9.png` | Optimasi: vmstat 1 putaran 1 (500 pembeli; so 0 sesudah baris pertama) dan free -h (tersedia 857 Mi, swap terpakai 107 Mi). |
| Gambar 4.10 | `gambar/Gambar_4.10.png` | Optimasi, flash_sale.py 500 pembeli: 20 pesanan, stok akhir 0, AMAN (tanpa overselling). |
| Gambar 4.11 | `gambar/Gambar_4.11.png` | backup-321.sh: dump dan arsip gambar terenkripsi pada /mnt/media2/toko (media kedua) serta snapshot Btrfs read-only db- dan images- pada /srv/toko/snap. |
| Gambar 4.12 | `gambar/Gambar_4.12.png` | Salinan offsite: scp dari VM ke D:\\offsite di host Windows; dua berkas terenkripsi (944 B dan 160 B). |
| Gambar 4.13 | `gambar/Gambar_4.13.png` | Skenario A, ulangan 1 (9 Des 20:01): pesanan 0 saat backup, 5 setelah transaksi, DROP TABLE pesanan, relasi hilang, pulih dengan RTO 8,62 detik; pesanan setelah pulih 0 (RPO 5 pesanan). |
| Gambar 4.14 | `gambar/Gambar_4.14.png` | Skenario A, ulangan 2 (11 Des 09:34): pesanan 3 saat backup, 8 sebelum rusak, RTO 8,48 detik, pesanan setelah pulih 3 (RPO 5 pesanan). |
| Gambar 4.15 | `gambar/Gambar_4.15.png` | Skenario B (11 Des 09:35): subvolume db dihapus lalu dibuat ulang dari snapshot db-20261211-093450; RTO 5 detik, pesanan setelah pulih 3. |
| Gambar 4.16 | `gambar/Gambar_4.16.png` | cek-hardening.sh sebelum: port 8080 mendengar di 0.0.0.0 dan [::]; nginx dan db berjalan sebagai root (uid=0); CapDrop=[], ReadOnly=false, SecOpt=[]; image nginx:latest dan postgres:16; 25 paket tertunda. |
| Gambar 4.17 | `gambar/Gambar_4.17.png` | cek-hardening.sh sesudah: port 8080 hanya di 127.0.0.1; nginx uid 101, db uid 999, api uid 10001; CapDrop=[ALL], ReadOnly=true, no-new-privileges; image dipatok; secrets/db_password 644. passwordauthentication masih yes dan 25 paket masih tertunda. |
| Gambar 4.18 | `gambar/Gambar_4.18.png` | Baseline, dari host Windows: curl.exe ke port 8080 menjawab HTTP 200 (gunicorn, mode naive), artinya port container melewati UFW. |
| Gambar 4.19 | `gambar/Gambar_4.19.png` | Optimasi, dari host Windows: port 8080 Connection timed out, sedangkan port 80 menjawab HTTP 200 dari Nginx 1.27.5. |
| Gambar 4.20 | `gambar/Gambar_4.20.png` | Baseline: POSTGRES_PASSWORD: toko123 tertulis di compose.baseline.yml (izin 644). |
| Gambar 4.21 | `gambar/Gambar_4.21.png` | Optimasi: secrets 700 dan db_password 644; tidak ada toko123 pada docker-compose.yml (0 kemunculan). |
| Gambar 4.22 | `gambar/Gambar_4.22.png` | Trivy nginx:latest: Total 131 (HIGH 130, CRITICAL 1). |
| Gambar 4.23 | `gambar/Gambar_4.23.png` | Trivy nginxinc/nginx-unprivileged:1.27-alpine: Total 78 (HIGH 75, CRITICAL 3); Trivy memperingatkan Alpine 3.21.3 sudah tidak didukung (EOL) sehingga deteksi bisa kurang lengkap. |

## Tabel (versi gambar dari laporan)

| Berkas | Isi |
| --- | --- |
| `tabel/Tabel_1.4_Metrik_keberhasilan.png` | Tabel 1.4 Metrik keberhasilan |
| `tabel/Tabel_3.1_Perbandingan_SO_kasir.png` | Tabel 3.1 Perbandingan SO kasir |
| `tabel/Tabel_3.2_Hasil_demo_POS_K6.png` | Tabel 3.2 Hasil demo POS K6 |
| `tabel/Tabel_3.2b_Alokasi_sumber_daya.png` | Tabel 3.2b Alokasi sumber daya |
| `tabel/Tabel_4.2_Baseline_vs_optimasi.png` | Tabel 4.2 Baseline vs optimasi |
| `tabel/Tabel_4.2b_Hasil_tiap_putaran.png` | Tabel 4.2b Hasil tiap putaran |
| `tabel/Tabel_4.3_Uji_pemulihan.png` | Tabel 4.3 Uji pemulihan |
| `tabel/Tabel_4.3b_Rincian_skenario_A.png` | Tabel 4.3b Rincian skenario A |
| `tabel/Tabel_4.4_Hardening.png` | Tabel 4.4 Hardening |
| `tabel/Tabel_6.1_Pencapaian_metrik.png` | Tabel 6.1 Pencapaian metrik |
