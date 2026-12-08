# Jurnal Proses — Tugas 11

## Pemilihan skenario otomasi
- **Skenario:** scheduled backup menggunakan `cron` + `rsync`.
- **Alasan:**
  - Pada studi kasus FoodGo, data seperti menu dan pesanan merupakan aset yang paling merugikan apabila hilang. Oleh karena itu, dari tiga skenario yang tersedia, backup adalah yang manfaatnya paling jelas bagi perusahaan.
  - `cron` dan `rsync` dapat langsung di-install pada base image `ubuntu:22.04`. Hal ini juga sejalan dengan konsep IaaS, di mana pemilihan dan instalasi tool di level OS menjadi tanggung jawab pengguna.
  - Hasilnya mudah dibuktikan, karena setiap menit muncul folder backup baru dengan isi yang terus bertambah.

## Kendala saat build/run
- ...

## Bukti otomasi berjalan
- Ringkasan hasil (detail lengkap di folder bukti/): 

Pembersihan data lama: Seluruh file sisa dari percobaan sebelumnya berhasil dibersihkan dan mengosongkan ruang penyimpanan sebesar 295,4 MB.

Pembuatan ulang secara bersih: Sistem dibuat ulang dari nol tanpa mengambil sisa data lama agar hasilnya benar benar baru dan segar.

Pengunduhan sistem dasar & fitur tambahan: Sistem operasi dasar Ubuntu 22.04 (30,07 MB) berhasil diunduh, kemudian dilanjutkan dengan pemasangan beberapa program pendukung (cron, rsync, curl, dan procps). Tahap ini memakan waktu paling lama, yaitu sekitar 20,8 detik.

Penyiapan file perintah: Folder kerjaa /opt/provision sudah disiapkan, lalu file provision.sh berhasil disalin ke dalamnya dan diatur agar bisa langsung dijalankan.

Hasil akhir: Seluruh rangkaian selesai semua dan hasilnya tersimpan

## Log Penggunaan AI (Level 2)

> Wajib diisi sesuai kebijakan Level 2 di [`../RUBRIK-UMUM.md`](../RUBRIK-UMUM.md). Tulis "Tidak memakai AI" pada baris pertama jika memang tidak dipakai. Hanya untuk brainstorming ide/outline — bukan untuk kode/analisis/teks akhir.

| Tanggal | Tool AI | Prompt yang diberikan | Ringkasan saran/ide AI | Bagaimana diolah jadi tulisan/kode sendiri |
|---|---|---|---|---|
| ... | ... | ... | ... | ... |
