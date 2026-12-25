-- 1/4. Ruang khusus Zimo v1 di Supabase: user database + schema `zimo_v1`.
-- Tabel v2 di schema public tidak disentuh. Aman dijalankan ulang.
-- Jalankan sebagai user postgres (SQL Editor di dashboard Supabase sudah memakai user ini).
--
-- Password SENGAJA tidak ditulis di sini karena file ini ikut ke git. Setelah file ini jalan,
-- pasang password sendiri di SQL Editor (cara lengkapnya ada di supabase/README.md).

do $$
begin
  if not exists (select 1 from pg_roles where rolname = 'zimo_v1') then
    create role zimo_v1 nologin;
  end if;
end $$;

grant zimo_v1 to current_user;
create schema if not exists zimo_v1 authorization zimo_v1;

alter role zimo_v1 set search_path = zimo_v1;
alter role zimo_v1 set timezone = 'Asia/Jakarta';

-- API publik Supabase (anon key) tidak boleh masuk ke ruang ini
revoke all on schema zimo_v1 from public, anon, authenticated;

comment on schema zimo_v1 is 'Zimo v1. Hanya diakses backend PHP. Jangan ditambahkan ke Exposed schemas.';
