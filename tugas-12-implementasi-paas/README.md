# Tugas 12 (Pekan 12) — Implementasi PaaS

**Materi terkait:** Platform as a Service (PaaS).

## Studi Kasus

Pengembang FoodGo ingin fokus menulis **kode aplikasi Python** tanpa mau mengurus sistem operasi server, *patching* keamanan, atau konfigurasi web server — inilah nilai jual utama PaaS dibanding IaaS (Tugas 11).

## Catatan Biaya (Baca Sebelum Mulai)

Berbeda dari tugas lain di repo ini, tugas ini **memang perlu mendaftar akun** di penyedia PaaS — tapi tetap **gratis, tanpa tagihan**, selama kalian pakai tingkatan *free tier* dan tidak memasukkan data kartu pembayaran ke fitur berbayar. Rekomendasi platform yang **tidak meminta kartu kredit sama sekali** untuk tier gratis:

- **[Render](https://render.com/)** — free tier "Web Service", cukup daftar pakai akun GitHub, tidak perlu kartu kredit.
- **[PythonAnywhere](https://www.pythonanywhere.com/)** — free tier "Beginner", tidak perlu kartu kredit.

Jika kelompok kalian ingin coba platform lain (Railway, Fly.io, dll.) yang mungkin meminta verifikasi kartu, itu **pilihan opsional dan risiko kalian sendiri** — pastikan paham batas *free tier*-nya dan set budget alert, jangan sampai tertagih. Dosen **tidak mewajibkan** platform yang meminta kartu kredit.

## Tugas Kelompok

1. Gunakan skeleton aplikasi web sederhana di `app/app.py` (Flask) — lengkapi TODO agar aplikasi menampilkan info dasar (mis. nama kelompok, waktu server, dan endpoint `/health`).
2. **Uji lokal dulu** sebelum deploy:
   ```bash
   cd app
   python3 -m venv venv && source venv/bin/activate
   pip install -r requirements.txt
   python3 app.py
   # buka http://localhost:5000
   ```
3. Deploy ke platform PaaS pilihan kalian (ikuti tutorial resmi platform tsb — umumnya: hubungkan repo GitHub kalian, platform otomatis build & jalankan tanpa kalian mengatur OS/web server).
4. Catat **link aplikasi yang aktif** (URL publik) di `README.md`.
5. Tulis analisis: apa saja yang **tidak perlu kalian urus sendiri** dibanding jika ini dideploy manual sebagai IaaS di Tugas 11 (mis. OS patching, instalasi web server, konfigurasi port, TLS/HTTPS otomatis).

## Analisis yang Wajib Ditulis di `README.md`

1. Link aplikasi yang aktif + screenshot aplikasi diakses dari browser.
2. Tabel perbandingan **tanggung jawab kalian vs tanggung jawab platform** (kaitkan ke *Shared Responsibility* yang akan dibahas lebih dalam di Tugas 14).
3. Apa yang terjadi jika aplikasi kalian butuh **library sistem operasi khusus** yang tidak didukung platform PaaS (mis. driver khusus) — jelaskan kapan justru IaaS/kontainer custom (Tugas 11) lebih tepat dibanding PaaS.

## Struktur Submission

```
tugas-12-implementasi-paas/
├── README.md      # Link aplikasi aktif + analisis
├── JURNAL.md       # Kendala saat deploy (error build, dsb)
├── app/
│   ├── app.py
│   └── requirements.txt
└── bukti/          # Screenshot aplikasi live + dashboard platform PaaS
```

## Rubrik Penilaian (Tugas 12)

| Komponen                             | Bobot | Kriteria                                                            |
| ------------------------------------ | ----- | ------------------------------------------------------------------- |
| Aplikasi berhasil di-deploy & aktif  | 40%   | Link diakses dosen/asisten dan benar-benar berfungsi saat penilaian |
| Analisis tanggung jawab PaaS vs IaaS | 30%   | Perbandingan konkret, bukan definisi umum                           |
| Bukti proses deploy                  | 15%   | Screenshot dashboard platform, log build                            |
| Proses & kontribusi kelompok         | 15%   | `JURNAL.md`, commit history                                       |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya ke AI langkah umum deploy ke platform PaaS untuk orientasi awal; **tidak boleh** meminta AI menuliskan isi `# TODO` di `app/app.py` atau menuliskan analisis akhir tanggung jawab PaaS vs IaaS. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- Karena hasil akhirnya adalah link publik yang bisa dicek langsung, dosen/asisten akan mengakses aplikasi kalian **secara langsung saat penilaian** — pastikan tetap aktif (tidak di-sleep karena tidak dipakai lama, atau kalian tahu cara membangunkannya) sampai jadwal penilaian selesai.
- `JURNAL.md` wajib mencatat langkah konfigurasi apa saja yang dilakukan di dashboard platform (bukan cuma "klik deploy") beserta screenshot tiap langkah penting di `bukti/`.

---

## Cara Menjalankan di Lokal (Windows)

Sudah dites dengan Python 3.12.10.

```powershell
cd tugas-12-implementasi-paas\app
py -3.12 -m venv venv
venv\Scripts\activate
pip install -r requirements.txt
python app.py
```

Setelah itu buka [http://localhost:5000](http://localhost:5000). Server dihentikan dengan `Ctrl+C`.

`gunicorn` ikut ter-install dari `requirements.txt`, tetapi tidak bisa dijalankan di Windows. Di lokal kita pakai server bawaan Flask (`python app.py`), sedangkan `gunicorn` dipakai di Render.

## Daftar Endpoint

| Method  | Path        | Response | Keterangan                                                             |
| ------- | ----------- | -------- | ---------------------------------------------------------------------- |
| `GET` | `/`       | HTML     | Menampilkan nama kelompok (Fnatic) dan waktu server dalam WIB (UTC+7). |
| `GET` | `/health` | JSON     | Status aplikasi dan timestamp ISO 8601, dipakai sebagai health check.  |

Contoh response `/health` saat tes lokal:

```json
{"status":"ok","timestamp":"2026-12-25T12:54:06.610803+07:00"}
```

## Konfigurasi Deploy (Render)

| Pengaturan           | Nilai                               |
| -------------------- | ----------------------------------- |
| Jenis service        | Web Service                         |
| Instance Type        | Free                                |
| Branch               | `main`                            |
| Language             | Python 3                            |
| Root Directory       | `tugas-12-implementasi-paas/app`  |
| Build Command        | `pip install -r requirements.txt` |
| Start Command        | `gunicorn app:app`                |
| Health Check Path    | `/health`                         |
| Environment Variable | `PYTHON_VERSION` = `3.12.10`    |

Catatan:

- `PYTHON_VERSION` harus diisi lengkap (`3.12.10`, bukan `3.12`). Kalau tidak diisi, Render memakai versi default-nya yang berbeda dengan versi yang kita tes ([docs](https://render.com/docs/python-version)).
- `PORT` tidak perlu diisi manual. Render menyediakannya ([docs](https://render.com/docs/web-services)), dan `gunicorn` otomatis bind ke `0.0.0.0:$PORT`.
- Karena Root Directory diisi, auto-deploy hanya terpicu kalau ada perubahan file di folder `app/` ([docs](https://render.com/docs/monorepo-support)).
- Free Web Service akan *spin down* setelah 15 menit tanpa traffic. Request berikutnya butuh sekitar 1 menit untuk membangunkannya lagi ([docs](https://render.com/docs/free)). Jadi kalau link terasa lama saat pertama dibuka, tunggu sebentar.

## Link Aplikasi Aktif

- URL: [https://komputasi-awan-dan-terdistribusi-smah.onrender.com/](https://komputasi-awan-dan-terdistribusi-smah.onrender.com)

## Hasil Analisis



### 1. Tabel Perbandingan Tanggung Jawab (Shared Responsibility)

| Aspek                                         | Tanggung Jawab kami                 | Tanggung Jawab Platform (Render)               | Keterangan di Proyek Ini                                                                                                                                                                             |
| --------------------------------------------- | ----------------------------------- | ---------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Hardware, server fisik, & jaringan datacenter | Tidak                               | Ya                                             | Seluruh infrastruktur fisik dikelola sepenuhnya oleh Render.                                                                                                                                         |
| Virtualisasi & isolasi compute                | Tidak                               | Ya                                             | Render menyediakan dan mengisolasi instance Free Web Service secara otomatis.                                                                                                                        |
| Sistem operasi & security patching            | Tidak                               | Ya                                             | Update OS, kernel Linux, dan penambalan celah keamanan server host ditangani Render.                                                                                                                 |
| Runtime bahasa                                | Sebagian (menentukan versi)         | Ya (menyediakan & mengelola runtime)           | Kelompok menetapkan `PYTHON_VERSION=3.12.10` agar sesuai pengujian lokal; Render yang meng-install dan memelihara interpreter Python-nya.                                                          |
| Web server / WSGI & reverse proxy             | Sebagian (menentukan Start Command) | Ya (menjalankan proses & reverse proxy)        | Kelompok menentukan `gunicorn app:app` dan mencantumkan `gunicorn==22.0.0` di `requirements.txt`; Render menjalankan prosesnya, me-restart jika crash, dan mengelola proxy publik di depannya. |
| Port, routing publik, & TLS/HTTPS             | Sebagian (membaca env `PORT`)     | Ya (alokasi port, domain, & sertifikat TLS)    | Render menyuntikkan variabel `PORT` secara otomatis dan menyediakan akses `https://...onrender.com` tanpa perlu setup SSL manual.                                                                |
| Health check & ketersediaan                   | Sebagian (menyediakan endpoint)     | Ya (polling & lifecycle instance)              | Kelompok membuat endpoint `/health` di `app.py`; Render yang mengeceknya secara berkala dan mengatur spin down (idle 15 menit) serta wake up (~1 menit).                                         |
| Dependency aplikasi                           | Ya                                  | Tidak                                          | Daftar dan versi library di `app/requirements.txt` (`flask==3.0.3`, `gunicorn==22.0.0`) ditentukan kelompok; pembaruan jika ada celah keamanan (CVE) juga menjadi tanggung jawab kelompok.     |
| Kode aplikasi & konfigurasi                   | Ya                                  | Tidak                                          | Logika endpoint `/` dan `/health`, format waktu WIB (UTC+7), penanganan bug, dan keamanan environment variable/secret sepenuhnya tanggung jawab kelompok.                                        |
| Data & log aplikasi                           | Ya (arsitektur penyimpanan data)    | Sebagian (menampung log `stdout`/`stderr`) | Filesystem Free Web Service bersifat ephemeral (hilang saat spin down/redeploy), sehingga bila aplikasi butuh data persisten, kelompok wajib memakai database/storage terpisah.                      |



### 2. Jika Aplikasi Butuh Library OS Khusus & Kapan IaaS/Kontainer Custom Lebih Tepat

Environment PaaS native seperti runtime Python 3 di Render bersifat managed dan terbatas, sehingga pengguna umumnya tidak memiliki akses root penuh, tidak bebas menjalankan apt-get install, tidak dapat memuat modul kernel, dan tidak bisa memasang driver perangkat keras khusus. Akibatnya, jika aplikasi membutuhkan library sistem operasi atau driver khusus yang tidak tersedia di base image platform, proses build pip install -r requirements.txt dapat langsung gagal ketika mencoba mengompilasi paket yang membutuhkan header C atau shared library OS yang absen. Kalaupun build berhasil atau paket tersebut dipanggil secara langsung saat aplikasi berjalan, eksekusi tetap berisiko mengalami runtime error seperti command not found, cannot open shared object file, atau permission denied. Selain itu, Web Service PaaS memang dirancang untuk proses HTTP stateless dengan filesystem free tier yang bersifat ephemeral, sehingga kurang cocok untuk layanan latar sistem kustom maupun penyimpanan lokal permanen.

Dalam kondisi seperti itu, pendekatan kontainer custom (Docker) atau IaaS justru lebih tepat dibandingkan PaaS native. Kontainer custom menjadi pilihan tengah yang ideal ketika aplikasi membutuhkan library OS tertentu, utilitas CLI khusus, atau versi binary spesifik—seperti ffmpeg atau library pengolahan PDF/gambar level OS—yang harus dipasang lewat package manager OS, namun tidak memerlukan akses ke kernel maupun driver fisik host; beberapa platform PaaS modern pun sudah mendukung mode deploy berbasis Dockerfile. Sementara itu, IaaS berupa VM penuh lebih tepat ketika aplikasi menuntut kendali menyeluruh atas OS, kernel, driver perangkat keras (misalnya GPU/CUDA atau perangkat USB/IoT), daemon sistem kustom melalui systemd, konfigurasi jaringan dan firewall tingkat rendah, atau syarat compliance yang tidak mengizinkan environment terkelola multi-tenant.

Meski begitu, setiap pergeseran dari PaaS ke kontainer custom atau IaaS selalu membawa trade-off: fleksibilitas dan kendali teknis memang meningkat, tetapi beban operasional seperti OS patching, konfigurasi web server, pengelolaan firewall, sertifikat SSL, serta pemantauan daemon juga kembali menjadi tanggung jawab pengembang. Oleh karena itu, untuk aplikasi web standar seperti FoodGo saat ini yang cukup berjalan dengan Flask dan Gunicorn tanpa kebutuhan OS khusus, PaaS tetap menjadi pilihan yang paling efisien.

## Screenshot

### Aplikasi diakses dari browser

<div align="center">

![Halaman utama](bukti/bukti_tampilan_web.png) <br/>
*gambar: bukti/bukti_tampilan_web.png*

</div>

<div align="center">

![Endpoint health](bukti/bukti_endpoint_health.png) <br/>
*gambar: bukti/bukti_endpoint_health.png*

</div>

### Proses deploy di Render

<div align="center">

![Konfigurasi service](bukti/bukti_deploy.png) <br/>
*gambar: bukti/bukti_deploy.png*

</div>

<div align="center">

![Environment variable](bukti/bukti_env.png) <br/>
*gambar: bukti/bukti_env.png*

</div>

<div align="center">

![Health check path](bukti/bukti_health.png) <br/>
*gambar: bukti/x*

</div>

<div align="center">

![Log build dan deploy](bukti/bukti_log.png) <br/>
*gambar: bukti/bukti_log.png*

</div>

<div align="center">

![Dashboard status live](bukti/bukti_dashboard_live.png) <br/>
*gambar: bukti/bukti_dashboard_live.png*

</div>