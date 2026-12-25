-- Bukan migrasi. Jalankan hanya sebelum `pindah.php ulang`, karena database lama punya baris yatim
-- yang ditolak kalau relasi masih terpasang. Hanya relasi yang dilepas, data tidak berubah.
-- Setelah penyalinan selesai, jalankan lagi migrations/20261225150200_zimo_v1_relasi.sql.
do $$
declare
  r record;
begin
  for r in
    select conrelid::regclass as tabel, conname from pg_constraint
    where contype = 'f' and connamespace = 'zimo_v1'::regnamespace
  loop
    execute format('alter table %s drop constraint %I', r.tabel, r.conname);
  end loop;
end $$;
