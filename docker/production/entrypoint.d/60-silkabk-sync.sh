#!/bin/sh
# Sinkron pasien & akun wali dari SILKABK saat container start.
# Berjalan setelah 50-laravel-automations (migration + config/route/view cache).
# Gagal sinkron tidak menghentikan container (SPK tetap jalan; sinkron juga
# terjadi otomatis saat login dari SILKABK).

if [ "${SILKABK_SYNC_ON_START:-true}" = "true" ]; then
    echo "[silkabk] Sinkron data dari SILKABK..."
    php /var/www/html/artisan silkabk:sync \
        || echo "[silkabk] PERINGATAN: sinkron SILKABK gagal, lanjut start." >&2
fi
