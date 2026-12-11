# Essay — DevOps

Enam soal wajib (total 30 poin, 5 poin per soal) + satu soal bonus (maks +5). Panjang jawaban **5–10 baris** per soal.
Yang dinilai: pengertian, ketepatan istilah, dan contoh konkret — bukan hafalan panjang.

---

## 1. Image dan container

Jelaskan beda **image** dan **container** dengan bahasamu sendiri, lalu beri satu perintah untuk:
(a) melihat daftar image di host, (b) melihat container yang sedang berjalan.

## 2. CI dan CD

Apa itu CI dan CD? Jelaskan beda **continuous delivery** dan **continuous deployment**, masing-masing
dengan satu contoh situasi di mana pilihan itu masuk akal.

## 3. Environment variable dan rahasia

Apa fungsi environment variable pada aplikasi? Lalu jelaskan kenapa password **tidak boleh** ditulis
langsung di Dockerfile atau di-commit ke repo git — apa yang bisa terjadi kalau itu dilakukan.

## 4. "Aplikasi tidak bisa diakses"

Kamu diminta memeriksa keluhan: aplikasi tidak bisa dibuka dari browser. Tulis **lima langkah
pemeriksaan pertama** secara berurutan, dan satu alasan singkat untuk tiap langkah. Sebutkan perintah
yang kamu pakai bila ada.

## 5. Health check

Apa itu health check / probe pada container atau service? Apa akibatnya kalau probe tidak ada padahal
aplikasi butuh waktu lama untuk siap (misalnya 40 detik saat start)?

## 6. Alur kerja git

Jelaskan alur kerjamu saat mengerjakan satu fitur sampai perubahannya masuk ke branch utama.
Sebutkan perintah git yang kamu pakai di tiap langkah, dan apa yang kamu lakukan kalau ada konflik.

---

## Bonus (maks +5) — Password ter-commit

Kamu menemukan file `credential.txt` berisi password production sudah ter-commit dan ter-push ke repo
git. Apa yang kamu lakukan? Urutkan tindakanmu dari yang paling mendesak, dan sebutkan kenapa sekadar
menghapus file itu tidak menyelesaikan masalah.
