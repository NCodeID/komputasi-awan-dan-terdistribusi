"""
Tugas 12 - Aplikasi Flask sederhana untuk dideploy ke platform PaaS.
"""

import os
import datetime
from flask import Flask, jsonify

app = Flask(__name__)

NAMA_KELOMPOK = "Fnatic"

# Server PaaS umumnya pakai UTC, jadi WIB (UTC+7) ditentukan sendiri.
WIB = datetime.timezone(datetime.timedelta(hours=7), "WIB")


@app.route("/")
def index():
    waktu = datetime.datetime.now(WIB).strftime("%d-%m-%Y %H:%M:%S %Z")
    return f"""<!doctype html>
<html lang="id">
<head>
  <meta charset="utf-8">
  <title>Kelompok {NAMA_KELOMPOK}</title>
</head>
<body>
  <h1>Kelompok {NAMA_KELOMPOK}</h1>
  <p>Waktu server: {waktu}</p>
</body>
</html>"""


@app.route("/health")
def health():
    # isoformat() menghasilkan format ISO 8601 lengkap dengan offset +07:00.
    timestamp = datetime.datetime.now(WIB).isoformat()
    return jsonify({"status": "ok", "timestamp": timestamp})


if __name__ == "__main__":
    # Platform PaaS umumnya menyediakan PORT lewat environment variable.
    port = int(os.environ.get("PORT", 5000))
    app.run(host="0.0.0.0", port=port)
