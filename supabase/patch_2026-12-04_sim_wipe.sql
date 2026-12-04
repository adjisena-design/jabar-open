-- =====================================================================
--  04/12/2026 — perbaikan jo.sim_wipe
--  "delete from jo.sim_order;" tanpa WHERE ditolak Supabase
--  ("DELETE requires a WHERE clause"). Akibatnya tombol Hapus simulasi,
--  Keluar + hapus simulasi, dan hapus otomatis 2 jam (dipanggil dari
--  console_juri_login, console_juri_me, public_live_index) gagal.
--  Sudah diterapkan ke database 04/12/2026 11.5x WIB. Aman diulang.
-- =====================================================================
create or replace function jo.sim_wipe(p_by uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare n integer;
begin
  select count(*) into n from jo.jscores where mode = 'dummy';
  delete from jo.jscores where mode = 'dummy';
  delete from jo.jscore_log where mode = 'dummy';
  delete from jo.sim_order where true;
  update jo.live_screens set active = false where mode = 'dummy';
  insert into jo.settings (key, value, updated_at) values ('live_dummy_on', 'false'::jsonb, now())
  on conflict (key) do update set value = 'false'::jsonb, updated_at = now();
  delete from jo.staff_sessions ss using jo.staff s where s.id = ss.staff_id and s.is_dummy and ss.uid <> coalesce(auth.uid(), '00000000-0000-0000-0000-000000000000'::uuid);
  perform jo.log(p_by, 'simulasi_dihapus', 'sim', null, jsonb_build_object('nilai', n, 'alasan', p_reason));
  perform jo.live_ping('dummy');
  return jsonb_build_object('ok', true, 'deleted', n);
end $$;
