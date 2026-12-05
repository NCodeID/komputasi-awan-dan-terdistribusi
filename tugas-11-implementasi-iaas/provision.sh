#!/bin/bash
# Tugas 11 - Script Otomasi Perusahaan
#
# Skenario: scheduled backup menggunakan cron + rsync
#
# Script ini berperan sebagai user data script pada EC2. Ketika container ("VM")
# dijalankan, script ini akan:
#   1. Membuat folder data perusahaan beserta data contoh
#   2. Membuat script backup dan script simulasi aplikasi
#   3. Mendaftarkan kedua script tersebut ke cron
#   4. Menjalankan daemon cron
#   5. Menjalankan backup pertama, lalu menampilkan log secara live
#
# Seluruh config dapat di-override melalui environment variable, misalnya:
#   docker run --rm -it -e BACKUP_SCHEDULE="*/2 * * * *" -e KEEP_BACKUPS=3 foodgo-custom-vm

set -euo pipefail

# ---------------------------------------------------------------------------
# Config
# ---------------------------------------------------------------------------
LOG_FILE="${LOG_FILE:-/opt/provision/provision.log}"
SOURCE_DIR="${SOURCE_DIR:-/data/penting}"
BACKUP_DIR="${BACKUP_DIR:-/data/backup}"
KEEP_BACKUPS="${KEEP_BACKUPS:-5}"                  # jumlah backup terbaru yang disimpan
BACKUP_SCHEDULE="${BACKUP_SCHEDULE:-* * * * *}"    # setiap menit untuk keperluan demo (di production misalnya "0 2 * * *")
SIMULASI_SCHEDULE="${SIMULASI_SCHEDULE:-* * * * *}"

BACKUP_SCRIPT="/usr/local/bin/backup-data.sh"
SIMULASI_SCRIPT="/usr/local/bin/simulasi-aplikasi.sh"
CRON_FILE="/etc/cron.d/otomasi-perusahaan"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - [provision] $1" | tee -a "$LOG_FILE"
}

mkdir -p "$(dirname "$LOG_FILE")"
touch "$LOG_FILE"

log "Provisioning dimulai, VM baru dijalankan (hostname: $(hostname))"

# ---------------------------------------------------------------------------
# 1. Menyiapkan folder dan data contoh
# ---------------------------------------------------------------------------
mkdir -p "$SOURCE_DIR" "$BACKUP_DIR"

if [ -z "$(ls -A "$SOURCE_DIR")" ]; then
    echo "id,menu,harga" > "$SOURCE_DIR/menu.csv"
    echo "1,Nasi Goreng,25000" >> "$SOURCE_DIR/menu.csv"
    echo "2,Mie Ayam,20000" >> "$SOURCE_DIR/menu.csv"
    mkdir -p "$SOURCE_DIR/pesanan"
    log "Data contoh dibuat di $SOURCE_DIR"
else
    log "$SOURCE_DIR sudah berisi data, pembuatan data contoh dilewati"
fi

# ---------------------------------------------------------------------------
# 2a. Script backup (dijalankan oleh cron)
#     Cron tidak membawa environment variable dari container, sehingga nilai
#     config ditulis langsung ke dalam file. Variabel yang diawali \$ baru
#     dievaluasi ketika backup dijalankan.
# ---------------------------------------------------------------------------
cat > "$BACKUP_SCRIPT" <<EOF
#!/bin/bash
set -euo pipefail

SOURCE_DIR="$SOURCE_DIR"
BACKUP_DIR="$BACKUP_DIR"
KEEP_BACKUPS="$KEEP_BACKUPS"
LOG_FILE="$LOG_FILE"

log() {
    echo "\$(date '+%Y-%m-%d %H:%M:%S') - [backup] \$1" >> "\$LOG_FILE"
}

TUJUAN="\$BACKUP_DIR/backup-\$(date '+%Y%m%d-%H%M%S')"

if rsync -a "\$SOURCE_DIR/" "\$TUJUAN/"; then
    JUMLAH=\$(find "\$TUJUAN" -type f | wc -l)
    UKURAN=\$(du -sh "\$TUJUAN" | cut -f1)
    log "Backup berhasil -> \$TUJUAN (\$JUMLAH file, \$UKURAN)"
else
    log "ERROR: backup ke \$TUJUAN gagal"
    exit 1
fi

# Retention: hanya KEEP_BACKUPS backup terbaru yang disimpan, sisanya dihapus
ls -1dt "\$BACKUP_DIR"/backup-* 2>/dev/null | tail -n +\$((KEEP_BACKUPS + 1)) | while read -r lama; do
    rm -rf "\$lama"
    log "Retention: backup lama dihapus -> \$lama"
done
EOF
chmod +x "$BACKUP_SCRIPT"
log "Script backup dibuat: $BACKUP_SCRIPT"

# ---------------------------------------------------------------------------
# 2b. Script simulasi aplikasi: setiap kali dijalankan, menambahkan satu file
#     pesanan baru. Tujuannya agar isi backup terus berubah, sehingga terlihat
#     bahwa backup terbaru selalu mengikuti data terbaru.
# ---------------------------------------------------------------------------
cat > "$SIMULASI_SCRIPT" <<EOF
#!/bin/bash
set -euo pipefail
FILE="$SOURCE_DIR/pesanan/pesanan-\$(date '+%Y%m%d-%H%M%S').txt"
echo "Pesanan masuk pada \$(date)" > "\$FILE"
echo "\$(date '+%Y-%m-%d %H:%M:%S') - [aplikasi] Pesanan baru disimpan: \$FILE" >> "$LOG_FILE"
EOF
chmod +x "$SIMULASI_SCRIPT"
log "Script simulasi aplikasi dibuat: $SIMULASI_SCRIPT"

# ---------------------------------------------------------------------------
# 3. Mendaftarkan job ke cron
#    Format pada /etc/cron.d adalah <jadwal> <user> <command>. Permission file
#    harus 644 dan baris terakhir harus diakhiri newline; jika tidak, cron
#    akan mengabaikan file ini.
# ---------------------------------------------------------------------------
cat > "$CRON_FILE" <<EOF
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin

$SIMULASI_SCHEDULE root $SIMULASI_SCRIPT >> $LOG_FILE 2>&1
$BACKUP_SCHEDULE root $BACKUP_SCRIPT >> $LOG_FILE 2>&1
EOF
chmod 0644 "$CRON_FILE"
log "Cron job terdaftar di $CRON_FILE (jadwal backup: '$BACKUP_SCHEDULE', menyimpan $KEEP_BACKUPS backup terbaru)"

# ---------------------------------------------------------------------------
# 4. Menjalankan daemon cron
#    Container tidak memiliki systemd, sehingga cron tidak berjalan otomatis
#    seperti pada VM.
# ---------------------------------------------------------------------------
cron
if pgrep -x cron > /dev/null; then
    log "Daemon cron berjalan (PID $(pgrep -x cron))"
else
    log "ERROR: daemon cron gagal dijalankan"
    exit 1
fi

# ---------------------------------------------------------------------------
# 5. Backup pertama, dijalankan langsung tanpa menunggu jadwal cron
#    Jika gagal, provisioning tetap dilanjutkan dan cron akan mencoba kembali
#    sesuai jadwal.
# ---------------------------------------------------------------------------
if "$BACKUP_SCRIPT"; then
    log "Backup pertama selesai"
else
    log "WARNING: backup pertama gagal, cron akan mencoba kembali sesuai jadwal"
fi

log "Provisioning selesai, otomasi sudah aktif. Log ditampilkan di bawah (Ctrl+C untuk berhenti)"

# Menjaga container tetap berjalan sekaligus menampilkan aktivitas cron secara live
exec tail -F "$LOG_FILE"
