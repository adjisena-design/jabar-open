-- 16 Des 2026: Ritmik tanpa live score (keputusan panitia Ritmik).
-- 1) Publik: RG tetap di live_hidden_disc. 2) TV venue: rg_tv_on=false -> layar identitas acara, tanpa atlet/nilai.
-- 3) Ritmik bergantian Panel A/B di satu karpet: nilai resmi sejak 30 menit sebelum sesi Ritmik PERTAMA hari itu,
--    supaya nilai tidak dianggap latihan (dan terhapus) bila acara berjalan lebih cepat dari jadwal.
insert into jo.settings (key, value, updated_at) values ('rg_tv_on', 'false'::jsonb, now())
on conflict (key) do update set value = excluded.value, updated_at = now();

create or replace function jo.j_in_session(p_entry uuid)
 returns boolean language sql stable set search_path to ''
as $function$
  select case jo.j_mode()
    when 'sim' then false
    when 'real' then true
    else coalesce((select now() >= ((ss.day + case when ss.discipline = 'RG'
                                          then (select min(y.start_time) from jo.sessions y where y.discipline = 'RG' and y.day = ss.day)
                                          else ss.start_time end) at time zone 'Asia/Jakarta') - interval '30 minutes'
                      and now() < ((ss.day + 1)::timestamp at time zone 'Asia/Jakarta')
                     from jo.entries e join jo.sessions ss on ss.id = e.session_id where e.id = p_entry), false) end
$function$;

-- public_rg_tv: bila rg_tv_on = false, langsung kembalikan off (fungsi lain tidak berubah)
do $mig$
declare s text;
begin
  s := pg_get_functiondef('public.public_rg_tv(text)'::regprocedure);
  if position('rg_tv_on' in s) = 0 then
    if position('  select * into l from jo.rg_music_log' in s) = 0 then raise exception 'anchor not found'; end if;
    s := replace(s, '  select * into l from jo.rg_music_log', E'  if not coalesce(jo.setting_bool(''rg_tv_on''), true) then return jsonb_build_object(''rg_day'', v_rgday, ''off'', true, ''now'', null); end if;\n  select * into l from jo.rg_music_log');
    execute s;
  end if;
end $mig$;
