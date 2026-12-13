-- 13 Des 2026 (hari pertama, perbaikan bug check pagi):
-- 1) console_j_save: sinyal live langsung juga saat Kirim, Tarik, Kembalikan dan Hapus nilai terkirim
--    (sebelumnya hanya saat verifikasi, jadi nilai kiriman asjur menunggu polling 10-20 detik).
-- 2) live_board: total serba bisa kategori FIG (WAG-PJ, WAG-JR, MAG-JR) memakai Lompatan 1, sama dengan hasil resmi
--    (nilai per alat Lompat tetap rata-rata 2 lompatan).
do $mig$
declare d text; n text;
begin
  d := pg_get_functiondef('public.console_j_save(uuid,text,jsonb,text,text)'::regprocedure);
  n := replace(d, $a$    if j.status = 'verified' then perform jo.live_ping_cat(v_mode, c.id); end if;
    return jsonb_build_object('ok', true, 'score', null);$a$,
  $a$    if j.status in ('submitted','verified') then perform jo.live_ping_cat(v_mode, c.id); end if;
    return jsonb_build_object('ok', true, 'score', null);$a$);
  if n = d then raise exception 'console_j_save: pola clear tidak ditemukan'; end if;
  d := n;
  n := replace(d, $a$  if j.status = 'verified' or (old is not null and old->>'status' = 'verified') then perform jo.live_ping_cat(v_mode, c.id); end if;$a$,
  $a$  if j.status in ('submitted','verified') or (old is not null and old->>'status' in ('submitted','verified')) then perform jo.live_ping_cat(v_mode, c.id); end if;$a$);
  if n = d then raise exception 'console_j_save: pola ping akhir tidak ditemukan'; end if;
  execute n;

  d := pg_get_functiondef('jo.live_board(integer,text)'::regprocedure);
  n := replace(d, $a$round(sum(j.total), 3) as total,$a$,
  $a$round(sum(case when c.code in ('WAG-PJ','WAG-JR','MAG-JR') and j.apparatus = 'VT' and j.slots is not null
                   then coalesce((jo.calc_slots(jo.panel_for(c.id, 'VT'), j.slots)->'runs'->0->>'akhir')::numeric, j.total)
                   else j.total end), 3) as total,$a$);
  if n = d then raise exception 'live_board: pola total tidak ditemukan'; end if;
  execute n;
end $mig$;
