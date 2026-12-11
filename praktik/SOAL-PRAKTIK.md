# Praktik — Docker & Docker Compose

Bagian ini dikerjakan **di laptop kandidat sendiri**. Tidak ada akses ke server kantor.

## Prasyarat

- Docker Engine / Docker Desktop yang jalan (`docker version` menampilkan versi Server)
- Docker Compose v2 (`docker compose version`)
- Koneksi internet untuk menarik image `python:3.12-slim` dan `postgres:16-alpine` (sekali saja)
- Port **8080** dan **8081** bebas

## Aturan

1. Kerjakan di dalam folder `praktik/starter/`. Folder ini **sengaja rusak** — memperbaikinya adalah
   tugasnya.
2. **Jangan menambah service baru** dan jangan mengganti aplikasi (`app/app.py`) — kalau menurutmu ada
   bug di kode aplikasi, tulis di `NOTES.md`, jangan diubah.
3. Untuk setiap perbaikan: catat **pesan error aslinya**, **penyebabnya**, dan **perubahan yang kamu
   buat** di `praktik/starter/NOTES.md`.
4. Setelah selesai, jalankan `bash praktik/verify/check.sh` dan tempelkan output terakhirnya di
   `NOTES.md`. Skrip ini yang dipakai penilai, jadi pastikan **semua PASS**.
5. Simpan **screenshot bukti** di `praktik/bukti/` — minimal satu per tugas, mis.
   `praktik/bukti/tugas1-health.png`, `praktik/bukti/tugas2-counter.png`. Setiap gambar harus memuat
   **perintah dan output-nya dalam satu layar** (jangan hanya hasil akhirnya). Kalau ada data sensitif,
   blur bagian itu saja.
6. Commit hasil kerjamu (`git add -A && git commit`) lalu kirim link repo/zip.

Total waktu yang disarankan: **75 menit**. Skor praktik 25 poin + bonus 5.

---

## Tugas 1 — Dockerfile bisa dipakai (10 poin)

Sekarang `docker build` berhasil tapi container-nya mati.

```bash
cd praktik/starter
docker build -t devops-test-app ./app
docker run --rm -p 8081:8000 devops-test-app
```

Syarat lulus:

1. `docker run -d -p 8081:8000 devops-test-app` membuat container yang **tetap jalan**, dan
   `curl -s localhost:8081/health` menjawab `ok`.
2. Image **tidak berjalan sebagai root** (`docker inspect -f '{{.Config.User}}' devops-test-app` tidak
   kosong dan bukan `root`/`0`).
3. Image punya **HEALTHCHECK** sendiri (`docker inspect -f '{{.Config.Healthcheck.Test}}'`).
4. Alasan kenapa container sebelumnya mati kamu tulis di `NOTES.md` (sebutkan baris error-nya).

Petunjuk: `docker logs <container>` memberi pesan yang cukup jelas; jangan menebak.

## Tugas 2 — Compose: aplikasi hidup dan datanya tidak hilang (8 poin)

```bash
docker compose up -d --build
curl -s localhost:8080/        # harus mengembalikan angka
```

Syarat lulus:

1. Aplikasi bisa diakses dari **host** di port 8080 (`/` mengembalikan angka, `/health` → `ok`).
2. Angka dari `/` **naik** setiap kali dipanggil.
3. Angka **tidak kembali ke 1** setelah `docker compose down` lalu `docker compose up -d`
   (perhatikan: tanpa `-v`, jadi volume tidak dihapus).
4. Data disimpan di volume, bukan di dalam container. Sebut jenis mount yang kamu pakai dan kenapa.

Petunjuk: nama volume boleh apa saja; direktori tujuan di dalam container sudah ditentukan oleh
`DATA_FILE`.

## Tugas 3 — Database: siap sebelum dipakai, dan tidak menyimpan password di file (7 poin)

```bash
docker compose up -d db
docker compose run --rm migrate
docker compose run --rm migrate      # kedua kali harus sukses juga
```

Syarat lulus:

1. `docker compose run --rm migrate` **sukses pada percobaan pertama** saat volume database baru
   dibuat. Perlu diketahui: `db` butuh **±8 detik** untuk siap pada inisialisasi pertama, dan
   `docker compose run` **tidak** menunggu database siap. Jadi `migrate` harus **menunggu dengan batas
   waktu** — bukan `sleep` dengan angka tetap, dan bukan diulang manual — lalu berhenti dengan pesan
   jelas kalau batas waktu terlampaui.
2. Perintah yang sama dijalankan **dua kali**: keduanya exit 0, **dan** isi tabel tidak bertambah.
   Periksa dengan `SELECT count(*) FROM hits;` → harus tetap **1**.
3. Service `db` punya **HEALTHCHECK**; saat siap, `docker inspect` menunjukkan status `healthy`.
4. Password database **tidak lagi ditulis** di `docker-compose.yml`, `db/`, atau `app/`. Nilainya
   dibaca dari file `.env` (contoh bentuk ada di `.env.example`).
5. `.env` **tidak ikut ter-commit** — masuk `.gitignore`.

Petunjuk:

- `depends_on` biasa hanya menunggu container **start**, bukan menunggu database **siap**.
  Postgres punya perintah bawaan untuk mengecek kesiapannya.
- Jangan tertipu exit code: `psql` tanpa `ON_ERROR_STOP` tetap keluar dengan kode **0** walaupun ada
  error SQL di dalam file. Karena itu syarat nomor 2 memeriksa **isi tabel**, bukan hanya exit code.

## Bonus (maks +5) — `NOTES.md` yang jujur dan bisa diuji

- Tiap masalah: **gejala → bukti (perintah + output) → sebab → perbaikan**.
- Sebutkan satu hal yang kamu pertimbangkan tapi **tidak** kamu lakukan, beserta alasannya.
- Tempel output terakhir `bash praktik/verify/check.sh` (semua PASS).

Nilai bonus diberikan kalau penjelasannya cocok dengan kondisi repo (bukan cerita umum), dan kalau
kamu bisa mempertahankannya di sesi tanya jawab.
