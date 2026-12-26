# Jurnal Proses — Tugas 12

## Platform PaaS dipilih
- **Nama platform:** Render (free Web Service).
- **Alasan:**
  - Free tier-nya tidak meminta kartu kredit dan cukup daftar pakai akun GitHub.
  - Bisa deploy langsung dari repo GitHub kelompok, jadi build dan run diurus platform tanpa kita mengatur OS atau web server.
  - Mendukung Root Directory, cocok untuk repo ini yang berisi banyak folder tugas.

## Konfigurasi yang dipakai

| Pengaturan | Nilai | Alasan |
|---|---|---|
| Root Directory | `tugas-12-implementasi-paas/app` | Kode aplikasi ada di subfolder, bukan di root repo. |
| Build Command | `pip install -r requirements.txt` | Meng-install Flask dan gunicorn. |
| Start Command | `gunicorn app:app` | Menjalankan object `app` di `app.py` dengan WSGI server, bukan server development Flask. |
| Health Check Path | `/health` | Dipakai Render untuk mengecek apakah aplikasi masih merespons. |
| `PYTHON_VERSION` | `3.12.10` | Disamakan dengan versi yang dites di lokal. |

## Hasil tes lokal
- Dijalankan di Windows dengan Python 3.12.10, Flask 3.0.3.
- `/` mengembalikan `200` berisi nama kelompok dan waktu WIB.
- `/health` mengembalikan `200` dengan `{"status":"ok","timestamp":"2026-12-25T12:54:06.610803+07:00"}`.

## Kendala saat persiapan
- Tidak ada error saat install dependency maupun saat tes lokal.
- Di laptop terpasang dua versi Python (3.14 dan 3.12), dan launcher `py` default-nya 3.14. Supaya venv pasti memakai 3.12.10, venv dibuat dengan `py -3.12 -m venv venv`.
- `gunicorn` tidak bisa jalan di Windows, jadi Start Command baru bisa dibuktikan setelah deploy di Render.

## Kendala saat deploy
- Error build/start yang ditemui dan cara mengatasinya: Tidak ada

## Link aplikasi aktif
- [https://komputasi-awan-dan-terdistribusi-smah.onrender.com/health](https://komputasi-awan-dan-terdistribusi-smah.onrender.com)

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| Tidak Ada | Tidak Ada | Tidak Ada | Tidak Ada | Tidak Ada |
