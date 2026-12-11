# DevOps — Test Kandidat

Repo berisi soal tes untuk kandidat DevOps, dua bentuk:

- **Tertulis** (study kasus + essay) — semua artefak sudah ditempel di soal, kandidat **tidak butuh
  akses** ke environment mana pun.
- **Praktik** (Docker & Docker Compose) — dijalankan **di laptop kandidat sendiri**, tanpa akses ke
  server kantor, dengan penilai otomatis.

## Isi repo

```
README.md                            file ini: aturan + bobot
study-kasus/SOAL-STUDI-KASUS.md      3 kasus wajib + 1 bonus (tertulis)
essay/SOAL-ESSAY.md                  6 essay wajib + 1 bonus (tertulis)
praktik/SOAL-PRAKTIK.md              3 tugas Docker/Compose + bonus
praktik/starter/                     proyek yang SENGAJA RUSAK untuk diperbaiki
praktik/verify/check.sh              penilai otomatis (semua PASS = tugas praktik selesai)
jawaban/TEMPLATE-JAWABAN.md          tempat kandidat menulis jawaban tertulis
```

## Aturan pengerjaan

| Item | Ketentuan |
|---|---|
| Durasi tertulis | 75 menit (kasus 45 menit, essay 30 menit) |
| Durasi praktik | 75 menit, boleh take-home |
| Sifat | Buka dokumentasi resmi **boleh** (Docker, Git, Linux man page) |
| AI assistant | **Tidak boleh** — diverifikasi di sesi tanya jawab 20 menit |
| Bentuk jawaban | Tertulis: isi `jawaban/TEMPLATE-JAWABAN.md`. Praktik: perbaiki `praktik/starter/`, tulis `NOTES.md`, jalankan `bash praktik/verify/check.sh` |
| Standar jawaban kasus | Wajib menyebut **perintah + bukti/output**, bukan kesimpulan saja |
| Bukti screenshot | Wajib: tertulis → `jawaban/bukti/`, praktik → `praktik/bukti/`. Satu gambar memuat perintah **dan** output-nya |

Kalau kandidat tidak bisa menjelaskan jawabannya sendiri saat sesi tanya jawab, nilai bagian itu
dibatalkan — ini penjaga utama supaya jawaban tidak hasil AI.

## Bobot

| Bagian | Wajib | Bonus | Total |
|---|---|---|---|
| Study kasus (3 × 15) | 45 | +5 | 50 |
| Essay (6 × 5) | 30 | +5 | 35 |
| Praktik (10 + 8 + 7) | 25 | +5 | 30 |
| **Total** | **100** | **+15** | **115** |

Bonus **hanya menambah**, tidak pernah mengurangi. Kandidat yang tidak mengerjakan soal bonus tidak
kehilangan apa pun.

## Yang dinilai (ringkas)

- Kemampuan **membaca bukti**: log, output perintah, exit code, status container — bukan menebak.
- Urutan langkah saat troubleshooting: cek dulu, ubah kemudian.
- Kehati-hatian: tahu tindakan mana yang berbahaya (`rm -rf`, `chmod 777`, reboot tanpa cek,
  `docker compose down -v`).
- Kebiasaan benar: image non-root, data di volume, secret dari `.env`, healthcheck, migrasi idempoten.
- Kejelasan menulis: bisa menjelaskan ke orang lain.
- Kedisiplinan bukti: screenshot yang memperlihatkan perintah + output, bukan potongan hasil akhir.

## Untuk penilai

- Rubrik + kunci jawaban **tidak disimpan di repo ini** (agar tidak bisa dibaca kandidat).
- `praktik/verify/check.sh` butuh Docker + Compose v2 di mesin pemeriksa; skrip ini menguji hasil kerja
  kandidat, bukan menghitung nilai akhir (nilai tetap dari rubrik).
- Skrip meninggalkan jejak minimal: container/volume project dihapus di akhir, image `devops-test-app`
  tetap ada (boleh dihapus manual dengan `docker image rm devops-test-app`).

## Catatan

- Semua nama host, IP, registry, dan path di soal adalah contoh netral. Tidak ada data internal.
- Soal boleh dipakai ulang untuk batch berikutnya. Jangan disebar sebagai repo publik.
