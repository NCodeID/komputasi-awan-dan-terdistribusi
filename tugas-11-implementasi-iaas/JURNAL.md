# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
- **Skenario:** scheduled backup menggunakan `cron` + `rsync`.
- **Alasan:**
  - Pada studi kasus FoodGo, data seperti menu dan pesanan merupakan aset yang paling merugikan apabila hilang. Oleh karena itu, dari tiga skenario yang tersedia, backup adalah yang manfaatnya paling jelas bagi perusahaan.
  - `cron` dan `rsync` dapat langsung di-install pada base image `ubuntu:22.04`. Hal ini juga sejalan dengan konsep IaaS, di mana pemilihan dan instalasi tool di level OS menjadi tanggung jawab pengguna.
  - Hasilnya mudah dibuktikan, karena setiap menit muncul folder backup baru dengan isi yang terus bertambah.

## Kendala saat build/run
- Docker tidak dapat di build solusi yang dilakukan adalah melakukan docker builder prune
<br/>
bukti : <br/>

<div align="center">

![Gambar prune](bukti/prune.png) <br/>
*gambar: bukti/prune.png* 

</div>

## Bukti otomasi berjalan
- Ringkasan hasil (detail lengkap di folder bukti/): 

Pembersihan data lama: Seluruh file sisa dari percobaan sebelumnya berhasil dibersihkan dan mengosongkan ruang penyimpanan sebesar 295,4 MB.

Pembuatan ulang secara bersih: Sistem dibuat ulang dari nol tanpa mengambil sisa data lama agar hasilnya benar benar baru dan segar.

Pengunduhan sistem dasar & fitur tambahan: Sistem operasi dasar Ubuntu 22.04 (30,07 MB) berhasil diunduh, kemudian dilanjutkan dengan pemasangan beberapa program pendukung (cron, rsync, curl, dan procps). Tahap ini memakan waktu paling lama, yaitu sekitar 20,8 detik.

Penyiapan file perintah: Folder kerjaa /opt/provision sudah disiapkan, lalu file provision.sh berhasil disalin ke dalamnya dan diatur agar bisa langsung dijalankan.

Hasil akhir: Seluruh rangkaian selesai semua dan hasilnya tersimpan

- Bukti provision berjalan:
<br/>Bukti:</br>

<div align="center">

![Gambar prune](bukti/bukti_copy_provision_docker.png) <br/>
*gambar: bukti/bukti_copy_provision_docker.png* 

</div>

Bukti Log Lengkap ada disini: [Provision Log](bukti/provision_lengkap.log)


## Penjelasan tiap bagian `provision.sh`

| Bagian | Fungsi |
|---|---|
| `set -euo pipefail` | Script langsung berhenti apabila ada command yang gagal (`-e`), ada variabel yang belum didefinisikan (`-u`), atau ada command yang gagal di dalam pipe (`pipefail`). Tujuannya agar provisioning tidak tampak berhasil padahal sebenarnya gagal di tengah proses. |
| Bagian config `${VAR:-default}` | Berisi nilai default yang dapat di-override melalui `docker run -e ...`, serupa dengan parameter pada user data EC2. |
| Function `log()` | Menuliskan pesan beserta timestamp ke terminal (melalui `tee`) sekaligus ke file log. File log ini menjadi bukti utama bahwa otomasi berjalan. |
| 1. Menyiapkan folder & data contoh | Membuat folder `/data/penting` dan `/data/backup`. Data contoh hanya dibuat apabila folder sumber masih kosong, misalnya ketika tidak ada volume berisi data asli yang di-mount. |
| 2a. Script backup (`backup-data.sh`) | Dibuat menggunakan heredoc. Nilai config ditulis langsung ke dalam file karena **cron tidak membawa environment variable dari container**. Script ini menjalankan `rsync -a` ke folder `backup-<timestamp>`, mencatat jumlah file dan ukurannya, lalu menghapus backup lama yang melebihi batas retention (`ls -1dt` mengurutkan dari yang terbaru, `tail -n +N` mengambil sisanya, kemudian dihapus). |
| 2b. Script simulasi aplikasi | Setiap kali dijalankan, menambahkan satu file `pesanan-<timestamp>.txt` untuk mensimulasikan aplikasi yang terus menulis data. |
| 3. File `/etc/cron.d/otomasi-perusahaan` | Mendaftarkan kedua script ke cron dengan format `<jadwal> <user> <command>`. `SHELL` dan `PATH` ditulis secara eksplisit karena environment cron sangat terbatas. Output dan error di-redirect ke file log (`>> $LOG_FILE 2>&1`). Permission file harus `0644`. |
| 4. `cron` + `pgrep` | Menjalankan daemon cron secara manual, karena container **tidak memiliki systemd** yang menjalankan service secara otomatis saat boot (berbeda dengan VM). `pgrep` digunakan untuk memastikan daemon benar-benar berjalan. |
| 5. Backup pertama | Menjalankan satu kali backup secara langsung. Karena dibungkus `if`, kegagalan pada tahap ini tidak menghentikan provisioning (tidak terkena `set -e`), dan cron akan mencoba kembali sesuai jadwal. |
| `exec tail -F "$LOG_FILE"` | Menjaga container tetap berjalan (container otomatis berhenti ketika proses utamanya selesai), sekaligus menampilkan aktivitas cron secara live di terminal maupun `docker logs`. |

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| Tidak memakai AI | Tidak memakai AI | Tidak memakai AI | Tidak memakai AI | Tidak memakai AI |
