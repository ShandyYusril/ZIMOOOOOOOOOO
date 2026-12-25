# Zimo

Aplikasi edukasi gizi dengan karakter Zimo.

| Folder | Isi |
| --- | --- |
| `zimo_flutter/` | Aplikasi yang dipakai sekarang (Expo / React Native, bukan Flutter lagi). Cara menjalankan ada di `zimo_flutter/README.md` |
| `backend/` | API PHP. Push ke `main` otomatis men-deploy folder ini ke Vercel |
| `backend/db_sql/` | Skema database: `postgres.sql` (produksi), `zimo_flutter.sql` + `migrasi_instan.sql` (MySQL lokal). `pindah.php` = alat pemindah data Neon ke Supabase, cara pakainya ada di dalam file. Jangan simpan data pengguna di sini |
| `supabase/` | Migrasi database Supabase untuk v1 (schema `zimo_v1`) dan urutan memasangnya, lihat `supabase/README.md` |
| `datasets/` | Bahan desain: gambar layar, video, suara |
| `_flutter_backup/` | Arsip aplikasi Flutter lama, hanya ada di laptop (tidak ikut git) |

Rahasia lokal disimpan di `backend/rahasia.php` (contoh: `backend/rahasia.contoh.php`), sedangkan rahasia produksi di Environment Variables Vercel. Keduanya tidak ikut git.
