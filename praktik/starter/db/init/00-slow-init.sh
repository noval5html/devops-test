#!/bin/bash
# Dijalankan otomatis oleh image postgres hanya saat volume data masih KOSONG.
# Tujuannya meniru database produksi yang butuh waktu beberapa detik untuk siap,
# sehingga service lain tidak boleh langsung menembak koneksi.
set -e
echo "initdb: menyiapkan database (simulasi inisialisasi lambat) ..."
sleep 8
echo "initdb: selesai"
