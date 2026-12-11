# Study Kasus — DevOps

Tiga kasus wajib (masing-masing 15 poin) + satu kasus bonus (maks +5).
Untuk setiap kasus: tulis **perintah yang kamu jalankan** dan **bukti/output** yang mendukung
kesimpulanmu. Jawaban berupa kesimpulan saja tanpa bukti dinilai setengah.

---

## Kasus 1 — Container langsung berhenti (15 poin)

Kamu diminta menjalankan aplikasi web yang sudah ada image-nya. Perintah yang dipakai dan hasilnya:

```text
$ docker run -d --name web -p 8080:8080 registry.local/web:1.4
8f3c1a9e2b71...   (container id tercetak, artinya perintah tidak error)

$ docker ps -a
CONTAINER ID   IMAGE                  STATUS                       PORTS   NAMES
8f3c1a9e2b71   registry.local/web:1.4 Exited (1) 3 seconds ago               web

$ docker logs web
Starting web server on port 8080
Error: listen EADDRINUSE: address already in use 0.0.0.0:8080
```

Pertanyaan:

1. Apa arti `Exited (1)` dan kenapa container tidak tetap jalan di belakang?
2. Baris mana di log yang memberi petunjuk utama, dan apa maksudnya dalam bahasa sendiri?
3. Tulis dua perintah untuk membuktikan bahwa port 8080 memang sudah dipakai proses lain **di host**,
   dan sebutkan cara membaca hasilnya.
4. Sebutkan dua cara memperbaiki yang sah. Jelaskan juga kenapa mematikan proses orang lain tanpa tahu
   proses itu apa bukan tindakan pertama yang benar.

---

## Kasus 2 — Pipeline gagal di tahap test (15 poin)

```yaml
stages: [build, test, deploy]

build:
  stage: build
  image: node:20-alpine
  script:
    - npm ci
    - npm run build

test:
  stage: test
  image: alpine:3.19
  script:
    - node --version
    - npm ci
    - npm test
```

```text
Running with gitlab-runner 16.11.0
$ node --version
/bin/sh: eval: line 1: node: not found
ERROR: Job failed: exit code 127
```

Pertanyaan:

1. Apa arti exit code `127`?
2. Kenapa `node` tidak ditemukan di job `test`, padahal job `build` berhasil?
3. Apa perbaikan yang paling tepat, dan mengapa menambahkan `apk add nodejs` di dalam `script`
   bukan pilihan terbaik? (petunjuk: pikirkan soal versi dan konsistensi antar-job)
4. Kalau kamu ingin job ini **berhenti lebih awal dengan pesan yang jelas** saat versi tool tidak
   sesuai, langkah apa yang kamu tambahkan?

---

## Kasus 3 — Aplikasi error "No space left on device" (15 poin)

```text
$ df -h
Filesystem      Size  Used Avail Use% Mounted on
/dev/sda1        40G   40G     0 100% /

$ sudo du -sh /var/* 2>/dev/null | sort -h | tail -3
1.1G   /var/lib
6.8G   /var/log
31G    /var/log/app

$ ls -lh /var/log/app/
total 28G
-rw-r--r-- 1 app app 28G Jan 12 03:14 app.log
```

Gejala yang dilaporkan pengguna: aplikasi tidak bisa menyimpan file dan menulis pesan
`No space left on device`. Aplikasi tetap berjalan.

Pertanyaan:

1. Tulis tiga perintah yang kamu jalankan, **berurutan**, sampai bisa menyimpulkan file mana yang
   menghabiskan disk. Jelaskan apa yang dicari di tiap langkah.
2. Kenapa `rm /var/log/app/app.log` berbahaya dalam kondisi aplikasi masih berjalan? Apa yang
   seharusnya dilakukan supaya ruang disk langsung kembali?
3. Apa yang kamu set agar kejadian ini tidak terulang? Sebutkan mekanismenya (bukan sekadar
   "hapus berkala"), termasuk siapa/apa yang menjalankannya.
4. Setelah disk lega, apa dua hal yang kamu periksa untuk memastikan aplikasi benar-benar sehat?

---

## Kasus 4 (bonus, maks +5) — SSH menolak key

```text
$ ssh -i ~/.ssh/id_ed25519 deploy@10.0.0.10
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
@         WARNING: UNPROTECTED PRIVATE KEY FILE!          @
@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@
Permissions 0644 for '/home/budi/.ssh/id_ed25519' are too open.
Permission denied (publickey).
```

Pertanyaan:

1. Kenapa SSH menolak memakai private key dengan izin `0644`?
2. Tulis perintah untuk memperbaiki izin **file key** dan **folder** `~/.ssh` (sebutkan angka izinnya).
3. Kenapa `chmod 777` bukan solusi? Apa risikonya?
