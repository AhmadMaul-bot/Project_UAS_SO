# Data mentah hasil uji

Folder ini diisi dari VM `srv-250660121031` (folder `~/proyek-uas/hasil`). Berkas data mentah dibuat oleh skrip, bukan ditulis tangan, sehingga belum ikut di paket ini. Cara mengisinya:

1. Di VM: `cd ~/proyek-uas && bash scripts/kumpulkan-hasil.sh` (mencetak nama arsip `~/hasil-uas-<waktu>.tgz`).
2. Di PowerShell Windows, salin arsipnya (perintah `scp` dicetak oleh skrip), lalu ekstrak ke folder ini.
3. Pastikan ada berkas berikut, lalu periksa tidak ada kunci atau kata sandi di dalamnya.

Berkas yang diharapkan:

| Berkas | Isi |
| --- | --- |
| `ringkasan-baseline.csv`, `ringkasan-optimasi.csv` | Satu baris per putaran: p95, median, gagal, non-2xx, req/detik, stok akhir, swap, so maks, OOM |
| `ab-<label>-run<n>-c<N>.txt` | Keluaran mentah Apache Bench |
| `vmstat-<label>-run<n>-c<N>.txt` | Keluaran `vmstat 1` selama uji |
| `dstats-<label>-run<n>-c<N>.txt` | Keluaran `docker stats` selama uji |
| `hardening-sebelum.txt`, `hardening-sesudah.txt` | Keluaran `cek-hardening.sh` |
| `cadangan-baseline-awal/`, `arsip-opt-1/` | Data percobaan pertama yang diulang (dipertahankan sebagai arsip) |
| `SHA256SUMS` | Hash berkas |

Dibuat dengan: `bash scripts/uji-beban.sh baseline|optimasi` dan `bash scripts/cek-hardening.sh sebelum|sesudah`.
