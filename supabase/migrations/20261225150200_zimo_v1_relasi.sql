-- 4/4. Relasi (foreign key) Zimo v1.
-- Jalankan SETELAH data lama disalin dengan backend/db_sql/pindah.php. Database lama tidak punya
-- relasi, jadi mungkin ada baris yatim yang membuat penyalinan ditolak kalau relasi sudah terpasang.
-- Aman dijalankan ulang.
--
-- Relasi dipasang NOT VALID: baris baru langsung diperiksa, baris lama tidak. Setelah itu baris lama
-- dicek satu per satu, dan kalau ada yang yatim hanya muncul peringatan, tidak ada data yang dihapus.
--
-- pesan.instan_id sengaja tanpa relasi: instan/hapus.php membiarkan nilainya supaya obrolan tetap
-- menampilkan tanda "membalas Instan" walau Instan-nya sudah dihapus.

set role zimo_v1;
set search_path = zimo_v1;

do $$
declare
  r record;
  nama text;
begin
  for r in
    select * from (values
      -- Data milik user ikut terhapus kalau user-nya dihapus
      ('catatan_harian', 'user_id',     'users',    'cascade'),
      ('item_user',      'user_id',     'users',    'cascade'),
      ('makan',          'user_id',     'users',    'cascade'),
      ('olahraga_log',   'user_id',     'users',    'cascade'),
      ('quest_klaim',    'user_id',     'users',    'cascade'),
      ('survei',         'user_id',     'users',    'cascade'),
      ('pertemanan',     'pengirim_id', 'users',    'cascade'),
      ('pertemanan',     'penerima_id', 'users',    'cascade'),
      ('instan',         'user_id',     'users',    'cascade'),
      ('instan_suka',    'user_id',     'users',    'cascade'),
      ('instan_dilihat', 'user_id',     'users',    'cascade'),
      ('pesan',          'pengirim_id', 'users',    'cascade'),
      ('pesan',          'penerima_id', 'users',    'cascade'),
      -- Rincian ikut terhapus bersama induknya
      ('makan_item',     'makan_id',    'makan',    'cascade'),
      ('instan_item',    'instan_id',   'instan',   'cascade'),
      ('instan_suka',    'instan_id',   'instan',   'cascade'),
      ('instan_dilihat', 'instan_id',   'instan',   'cascade'),
      ('instan_foto',    'instan_id',   'instan',   'cascade'),
      -- Katalog yang masih dipakai user tidak bisa dihapus
      ('item_user',      'item_id',     'item',     'restrict'),
      ('olahraga_log',   'olahraga_id', 'olahraga', 'restrict'),
      ('quest_klaim',    'quest_id',    'quest',    'restrict')
    ) as v(tabel, kolom, induk, saat_hapus)
  loop
    nama := r.tabel || '_' || r.kolom || '_fkey';
    if not exists (
      select 1 from pg_constraint
      where conname = nama and conrelid = format('zimo_v1.%I', r.tabel)::regclass
    ) then
      execute format(
        'alter table zimo_v1.%I add constraint %I foreign key (%I) references zimo_v1.%I (id) on delete %s not valid',
        r.tabel, nama, r.kolom, r.induk, r.saat_hapus
      );
    end if;
    begin
      execute format('alter table zimo_v1.%I validate constraint %I', r.tabel, nama);
    exception when foreign_key_violation then
      raise warning 'Ada baris lama di %.% yang menunjuk ke % yang sudah tidak ada. Datanya dibiarkan.', r.tabel, r.kolom, r.induk;
    end;
  end loop;
end $$;

reset search_path;
reset role;
