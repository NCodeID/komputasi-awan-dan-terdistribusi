# Tugas 11 (Pekan 11) — Implementasi IaaS

**Materi terkait:** Infrastructure as a Service (IaaS).

## Studi Kasus

Sebuah perusahaan butuh **server Linux kustom** untuk menjalankan script otomasi internal (mis. backup rutin, pembersihan log, health check) dengan **biaya minimal**.

## Kenapa Docker, Bukan AWS/Azure Free Tier?

Materi IaaS biasanya diajarkan dengan provisioning VM sungguhan di AWS EC2/Azure Free Tier. Di kelas ini, kita **sengaja mengganti dengan Docker container** sebagai simulasi VM, supaya:
- Tidak ada risiko tidak sengaja kena biaya (VM cloud tetap bisa menagih walau "free tier" jika lupa dimatikan, kena data transfer, dsb).
- Tidak perlu kartu kredit/verifikasi identitas untuk daftar akun cloud.
- Semua bisa dikerjakan offline di laptop, kapan saja, tanpa kuota internet besar.

**Konsekuensi yang harus kalian sadari dan analisis** (bagian penting dari penilaian tugas ini): container Docker **bukan virtualisasi penuh** seperti VM sungguhan — container berbagi kernel dengan host, sedangkan VM (baik on-premise via VirtualBox maupun di cloud) punya kernel sendiri yang terisolasi penuh lewat hypervisor. Ini akan kalian bahas di bagian analisis.

## Tugas Kelompok

1. Buat `Dockerfile` yang mensimulasikan "VM Linux kustom" — mulai dari base image OS penuh (bukan `-slim`/`-alpine`), lalu install tools yang dibutuhkan skrip otomasi kalian (mis. `cron`, `rsync`, `curl`).
2. Tulis `provision.sh` — script Bash otomasi **perusahaan** yang benar-benar berguna, pilih salah satu skenario (atau buat versi kalian sendiri, jelaskan di README):
   - **Backup otomatis**: mem-backup sebuah folder ke folder lain terjadwal (pakai `cron`).
   - **Log rotation & cleanup**: menghapus/mengompres log lebih dari N hari.
   - **Health check**: mengecek periodik apakah sebuah service (mis. port tertentu) masih hidup, dan mencatat ke file log jika mati.
3. `Dockerfile` harus meng-copy `provision.sh` ke dalam image dan menjalankannya sebagai bagian dari startup container (simulasi: begitu "VM" menyala, otomasi langsung aktif — seperti *user data script* di EC2).
4. Buktikan otomasi benar-benar berjalan di dalam container (mis. tunjukkan file backup baru muncul, atau log rotation terjadi, atau health check mendeteksi service mati) — screenshot/log di `bukti/`.

## Cara Menjalankan

```bash
docker build -t foodgo-custom-vm .
docker run --rm -it foodgo-custom-vm
```

## Analisis yang Wajib Ditulis di `README.md`

1. Jelaskan mengapa skenario ini termasuk **IaaS** (bukan PaaS/SaaS) — kaitkan dengan siapa yang bertanggung jawab mengelola apa (OS, runtime, aplikasi) di model IaaS.

Skenario ini masuk kategori IaaS (Infrastructure as a Service) karena pengguna diberi kendali penuh untuk menyiapkan server mulai dari sistem operasi hingga aplikasi di dalamnya, bukan sekadar menumpang kode atau memakai aplikasi yang sudah jadi.Pembagian tanggung jawab dalam model ini:

Pihak penyedia layanan (atau komputer host): Hanya menyediakan "mesin" dasar, yaitu perangkat keras fisik (CPU, RAM, penyimpanan), jaringan, dan mesin virtualisasinya.

Pengguna (kamu): Bertanggung jawab penuh atas segala hal di dalam mesin tersebut. Mulai dari memilih dan memperbarui sistem operasi (Ubuntu 22.04), memasang program pendukung (runtime/alat bantu seperti cron, rsync, dan curl), mengatur izin akses, hingga memasukkan dan menjalankan skrip aplikasi (provision.sh) sendiri.  

 Bedanya dengan PaaS dan SaaS: Pada PaaS (seperti Heroku atau Vercel), kamu cukup mengunggah kode aplikasi tanpa perlu repot mengurus sistem operasi atau memasang paket Linux manual. Sementara pada SaaS (seperti Google Docs atau Gmail), kamu tinggal memakai aplikasi jadi tanpa menyentuh server maupun kode sama sekali.



2. Jelaskan **perbedaan Docker container vs VM sungguhan** (isolasi kernel, overhead, use case mana yang lebih cocok untuk container vs VM) — dan kapan simulasi Docker ini **tidak cukup** merepresentasikan IaaS asli (mis. jika perusahaan butuh kernel Linux custom atau OS berbeda dari host).

Perbedaan utamanya terletak pada pemisahan inti sistem dan beban kerjanya. VM sungguhan menjalankan sistem operasi beserta inti sistem (kernel) sendiri yang terpisah total dari komputer induk sehingga memakan RAM lebih besar dan lebih lama menyala, sedangkan Docker container berbagi kernel dengan komputer induknya sehingga jauh lebih ringan dan cepat. Karena itu, Docker lebih cocok untuk aplikasi modern yang ringan dan butuh cepat dipindahkan, sementara VM lebih cocok untuk kebutuhan keamanan ketat atau menyewakan server terpisah bagi banyak pengguna. Simulasi Docker ini tidak lagi cukup mewakili IaaS asli apabila perusahaan butuh memodifikasi inti Linux (custom kernel), membutuhkan isolasi keamanan tingkat tinggi, atau ingin menjalankan sistem operasi yang berbeda total dari komputer induknya (misalnya menjalankan Windows Server penuh di atas mesin Linux).

3. Estimasi kasar: jika ini benar-benar di-deploy ke VM cloud (mis. AWS EC2 t2.micro Free Tier), instance seperti apa yang dibutuhkan dan berapa biayanya jika keluar dari batas free tier?

Untuk menjalankan beban kerja ringan seperti Ubuntu 22.04 dengan skrip otomatisasi, cron, dan rsync, spesifikasi dasar seperti AWS EC2 t2.micro (1 vCPU, 1 GB RAM) atau versi lebih baru t3.micro (2 vCPU, 1 GB RAM) dengan penyimpanan 20–30 GB sudah sangat mencukupi. Jika sudah keluar dari batas gratis (Free Tier) dan dibiarkan menyala penuh 24 jam selama sebulan, biaya sewa mesinnya berkisar antara $7,6 hingga $10,7 per bulan (tergantung tipe dan lokasi server), ditambah biaya penyimpanan sekitar $1,6 per bulan serta alamat IP publik sekitar $3,6 per bulan. Secara keseluruhan, total estimasi biayanya berada di kisaran $13 hingga $16 per bulan atau sekitar Rp200.000 – Rp260.000 per bulan.

## Struktur Submission

```
tugas-11-implementasi-iaas/
├── README.md      # Analisis IaaS + perbedaan Docker vs VM
├── JURNAL.md
├── Dockerfile
├── provision.sh
└── bukti/          # Bukti otomasi berjalan (log, screenshot)
```

## Rubrik Penilaian (Tugas 11)

| Komponen | Bobot | Kriteria |
|---|---|---|
| `Dockerfile` valid & ter-build | 20% | Image berhasil dibangun dari base OS penuh |
| Script otomasi benar-benar berfungsi | 35% | Bukti nyata (log/screenshot) otomasi berjalan sesuai skenario dipilih |
| Analisis IaaS & keterbatasan simulasi Docker | 30% | Paham perbedaan container vs VM, bukan sekadar definisi |
| Proses & kontribusi kelompok | 15% | `JURNAL.md`, commit history |

## Batasan Penggunaan AI (Level 2)

Kebijakan **Level 2 (AI Assisted Idea Generation & Structuring)** berlaku — lihat [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Boleh bertanya opsi skenario otomasi apa saja yang umum dipakai; **tidak boleh** meminta AI menuliskan isi `provision.sh` atau `Dockerfile` secara lengkap. Catat pemakaian AI di "Log Penggunaan AI" pada `JURNAL.md`.

- `JURNAL.md` wajib menjelaskan fungsi tiap bagian `provision.sh` yang kalian tulis, termasuk apa yang terjadi jika salah satu baris dihapus (coba sendiri dan catat hasilnya).
