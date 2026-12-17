-- 17 Des 2026: teks berjalan di TV Ritmik (rg-tv.html). Setelan rg_ticker = {"YYYY-MM-DD": "teks"}; hari tanpa teks = tanpa bilah.
insert into jo.settings (key, value, updated_at) values ('rg_ticker', jsonb_build_object(
 '2026-12-17', 'Jabar Open 2026 · Ritmik 17–18 Desember 2026 · Gymnasium Arcamanik, Bandung   ★   Nilai di layar ini adalah nilai sementara. Hasil resmi: gimnastikjabaropen2026.com/hasil.html   ★   Jadwal hari ini, Panel A: 08.00 KU 9–10 Amatir · 14.45 KU 11–12 Profesional   ★   Panel B: 08.00 KU 9–10 Priangan dan Profesional · 11.00 KU 5–6 Priangan, Amatir, dan Profesional · 13.00 KU 11–12 Priangan dan Amatir   ★   Sertifikat dapat diunduh di halaman Hasil dalam beberapa hari setelah acara usai pada 20 Desember 2026',
 '2026-12-18', 'Jabar Open 2026 · Ritmik 17–18 Desember 2026 · Gymnasium Arcamanik, Bandung   ★   Nilai di layar ini adalah nilai sementara. Hasil resmi: gimnastikjabaropen2026.com/hasil.html   ★   Jadwal hari ini, Panel A: 08.00 KU 7–8 Priangan dan Profesional · 09.15 Junior Priangan dan Amatir   ★   Panel B: 08.00 KU 7–8 Amatir · 09.15 Junior Profesional   ★   Sertifikat dapat diunduh di halaman Hasil dalam beberapa hari setelah acara usai pada 20 Desember 2026'), now())
on conflict (key) do update set value = excluded.value, updated_at = now();

create or replace function public.public_rg_tv(p_key text)
 returns jsonb language plpgsql stable security definer set search_path to ''
as $function$
declare v_rgday boolean; v_tk text;
begin
  if p_key is null or p_key <> jo.setting_text('live_venue_key') then raise exception 'forbidden'; end if;
  v_rgday := exists (select 1 from jo.sessions x where x.discipline = 'RG' and x.day = (now() at time zone 'Asia/Jakarta')::date);
  select s.value->>to_char(now() at time zone 'Asia/Jakarta', 'YYYY-MM-DD') into v_tk from jo.settings s where s.key = 'rg_ticker';
  if not coalesce(jo.setting_bool('rg_tv_on'), false) then return jsonb_build_object('rg_day', v_rgday, 'off', true, 'now', null, 'ticker', v_tk); end if;
  return jsonb_build_object('rg_day', v_rgday, 'now', jo.rg_live_now(not v_rgday), 'ticker', v_tk);
end $function$;
