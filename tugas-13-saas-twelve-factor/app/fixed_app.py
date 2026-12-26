"""
Tugas 13 - Contoh Aplikasi "Sesudah" Audit Twelve-Factor App

Versi perbaikan dari bad_app.py:
- Semua konfigurasi diambil dari environment variable (bukan ditulis langsung di kode).
- Lokasi log tidak lagi dipatok ke folder laptop developer tertentu.
- Dependency dicatat dengan versi terkunci di app/requirements.txt.
"""

import os
import requests
from dotenv import load_dotenv

# Membaca file .env (jika ada) saat dijalankan di lokal.
# Di server produksi, environment variable diatur langsung dari server/platfom.
load_dotenv()


def ambil_env_wajib(nama):
    """Ambil nilai environment variable; munculkan error jelas jika belum diisi."""
    nilai = os.getenv(nama)
    if not nilai or not nilai.strip():
        raise ValueError(
            f"Environment variable '{nama}' belum diatur. "
            "Silakan isi di file .env atau environment terminal."
        )
    return nilai


def kirim_notifikasi_pembayaran(user_id, jumlah):
    """Kirim notifikasi ke payment gateway memakai URL dan API key dari env var."""
    payment_gateway_url = ambil_env_wajib("PAYMENT_GATEWAY_URL")
    payment_api_key = ambil_env_wajib("PAYMENT_API_KEY")

    response = requests.post(
        payment_gateway_url,
        headers={"Authorization": f"Bearer {payment_api_key}"},
        json={"user_id": user_id, "jumlah": jumlah},
        timeout=10,
    )
    return response.status_code


def catat_log(pesan):
    """Tulis log ke terminal (stdout) secara default, atau ke file jika LOG_PATH diisi."""
    log_path = os.getenv("LOG_PATH")
    if log_path and log_path.strip():
        folder = os.path.dirname(log_path)
        if folder:
            os.makedirs(folder, exist_ok=True)
        with open(log_path, "a", encoding="utf-8") as f:
            f.write(pesan + "\n")
    else:
        print(f"[LOG] {pesan}")


if __name__ == "__main__":

    ambil_env_wajib("DATABASE_URL")
    ambil_env_wajib("PAYMENT_GATEWAY_URL")
    ambil_env_wajib("PAYMENT_API_KEY")

    print("Konfigurasi berhasil dibaca dari environment variable yang ada.")
    print("Menghubungkan ke database (kredensial disembunyikan demi doksli asli).")
    catat_log("Aplikasi jalan wok")
