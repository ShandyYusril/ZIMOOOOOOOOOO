# Zimo

Aplikasi edukasi gizi dengan karakter Zimo.

| Folder | Isi |
| --- | --- |
| `zimo_flutter/` | Aplikasi yang dipakai sekarang (Expo / React Native, bukan Flutter lagi). Cara menjalankan ada di `zimo_flutter/README.md` |
| `backend/` | API PHP. Push ke `main` otomatis men-deploy folder ini ke Vercel |
| `backend/db_sql/` | Skema database: `postgres.sql` (produksi), `zimo_flutter.sql` + `migrasi_instan.sql` (MySQL lokal). Jangan simpan data pengguna di sini |
| `datasets/` | Bahan desain: gambar layar, video, suara |
| `_flutter_backup/` | Arsip aplikasi Flutter lama, hanya ada di laptop (tidak ikut git) |

Rahasia lokal disimpan di `backend/rahasia.php` (contoh: `backend/rahasia.contoh.php`), sedangkan rahasia produksi di Environment Variables Vercel. Keduanya tidak ikut git.
