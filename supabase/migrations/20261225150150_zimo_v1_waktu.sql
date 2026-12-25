-- 3/4. Samakan tipe kolom dengan database produksi lama (Neon). Jalankan SEBELUM menyalin data.
-- Di Neon created_at bertipe timestamp tanpa zona waktu dan isinya jam WIB, sedangkan postgres.sql
-- memakai timestamptz. Kalau tipenya beda, jam data lama bergeser saat disalin.
-- Data baru tetap tercatat dalam WIB karena user zimo_v1 memakai zona waktu Asia/Jakarta (migrasi 1).
-- Aman dijalankan ulang.

set role zimo_v1;
set search_path = zimo_v1;

do $$
declare
  k record;
begin
  for k in
    select table_name from information_schema.columns
    where table_schema = 'zimo_v1' and column_name = 'created_at' and data_type = 'timestamp with time zone'
  loop
    execute format(
      'alter table zimo_v1.%I alter column created_at type timestamp using created_at at time zone ''Asia/Jakarta''',
      k.table_name
    );
  end loop;
end $$;

alter table zimo_v1.instan_foto alter column mime type varchar(50);

reset search_path;
reset role;
