# Database Supabase untuk Zimo v1

Zimo v1 punya ruang sendiri (schema `zimo_v1`) supaya bisa satu database dengan v2 tanpa tercampur.
Aplikasi tidak tersambung langsung ke Supabase. Jalurnya: aplikasi → backend PHP → Supabase.
Jadi **anon key dan service role key tidak dipakai**, cukup alamat database untuk user `zimo_v1`.

## Urutan memasang

1. Buka proyek di dashboard Supabase > **SQL Editor**. Tempel isi `migrations/20261225150000_zimo_v1_ruang.sql`, lalu **Run**.
2. Di SQL Editor juga, buat password untuk user `zimo_v1` (panjang, huruf dan angka; simbol yang aman hanya `. _ ~ ! * -`):
   ```sql
   alter role zimo_v1 with login password 'GANTI_PASSWORD_INI';
   ```
3. Tempel isi `migrations/20261225150100_zimo_v1_tabel.sql`, lalu **Run**.
   Setelah itu lakukan hal yang sama untuk `migrations/20261225150150_zimo_v1_waktu.sql`.
4. Salin `backend/.env.example` menjadi `backend/.env.supabase`, lalu isi `SUPABASE_DB_URL`.
5. Salin data lama dari Neon. Jalankan dari folder `backend`:
   ```powershell
   C:\xampp\php\php.exe -d extension=pdo_pgsql db_sql/pindah.php cek
   ```
   ```powershell
   C:\xampp\php\php.exe -d extension=pdo_pgsql db_sql/pindah.php salin
   ```
6. Kembali ke SQL Editor. Tempel isi `migrations/20261225150200_zimo_v1_relasi.sql`, lalu **Run**.
   Harus setelah langkah 5, penjelasannya ada di dalam file.
7. Upload kode backend, tambahkan `SUPABASE_DB_URL` (port 6543) di Vercel proyek `zimo-api`, lalu deploy ulang.
   Sebelum ini, produksi masih memakai Neon. Untuk kembali ke Neon: hapus variabel itu, lalu deploy ulang.

Semua file migrasi aman dijalankan ulang.

## Status

- 25 Des 2026: langkah 1-7 dijalankan di proyek Supabase `zimov1`. Data disalin ulang pukul 22:45 WIB, lalu produksi dideploy ulang dengan `SUPABASE_DB_URL`.
- Jangan jalankan `pindah.php ulang` lagi setelah ini: isi Supabase akan ditimpa data lama dari Neon.
- Neon dibiarkan sebagai cadangan. Data yang masuk setelah pindah tidak ada di Neon.
- Dua relasi menemukan baris lama yang yatim (4 baris `makan_item`, 2 baris `survei`). Datanya dibiarkan, aplikasi tidak terganggu.

## Isi tabel

| Kelompok | Tabel |
| --- | --- |
| Akun | `users`, `login_gagal` |
| Gizi dan aktivitas | `survei`, `makan`, `makan_item`, `olahraga_log`, `catatan_harian` |
| Quest dan toko | `quest_klaim`, `item_user` |
| Sosial | `pertemanan`, `pesan`, `instan`, `instan_item`, `instan_foto`, `instan_suka`, `instan_dilihat` |
| Katalog (sudah terisi) | `makanan`, `olahraga`, `quest`, `item`, `informasi` |

## Keamanan

- Row Level Security aktif di semua tabel. Satu-satunya policy adalah `hanya_backend`, khusus user `zimo_v1`.
- Pemeriksaan "ini data milik siapa" dilakukan di PHP, karena v1 memakai login sendiri, bukan Supabase Auth.
- Jangan tambahkan `zimo_v1` ke **Exposed schemas** di pengaturan API Supabase.
