-- 16 Des 2026: Ritmik live score SIAP tetapi TIDAK TAYANG. Pratinjau hanya di konsol juri (owner + TD Ritmik, setelan rg_preview_staff).
-- Musik diputar di luar konsol, jadi layar mengikuti nilai yang terakhir dikirim asisten juri (bukan Operator Musik).
-- Menayangkan ke TV A/B: setelan rg_tv_on = true, HANYA atas perintah PM.
create or replace function jo.rg_live_now(p_practice boolean)
 returns jsonb language sql stable set search_path to ''
as $function$
  select jsonb_build_object(
    'play_id', j.id, 'at', coalesce(j.submitted_at, j.entered_at, j.verified_at), 'entry_id', e.id, 'apparatus', j.apparatus, 'app_name', jo.apparatus_label('RG', j.apparatus),
    'name', jo.entry_name_mode(e.id, 'real'), 'club', jo.entry_club_label(e.id),
    'city', (select coalesce(k.kab_kota, a.kab_kota) from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
               left join jo.submissions s on s.id = a.submission_id left join jo.clubs k on k.id = s.club_id where ea.entry_id = e.id order by a.sort limit 1),
    'category', c.name_id, 'panel', (select x.panel from jo.sessions x where x.id = e.session_id), 'dns', false,
    'score', jsonb_build_object('db', nullif(replace(j.slots->>'DB', ',', '.'), '')::numeric, 'da', nullif(replace(j.slots->>'DA', ',', '.'), '')::numeric,
       'd', j.d, 'a', j.a, 'e', j.e, 'pen', j.pen, 'total', j.total, 'status', j.status, 'practice', j.practice, 'at', j.updated_at))
    from jo.jscores j join jo.entries e on e.id = j.entry_id join jo.categories c on c.id = e.category_id
   where c.discipline = 'RG' and e.status = 'aktif' and j.mode = 'real' and j.status in ('submitted','verified') and (p_practice or not j.practice)
     and coalesce(j.submitted_at, j.entered_at, j.verified_at) >= ((now() at time zone 'Asia/Jakarta')::date::timestamp at time zone 'Asia/Jakarta')
   order by coalesce(j.submitted_at, j.entered_at, j.verified_at) desc, j.id desc limit 1
$function$;
revoke all on function jo.rg_live_now(boolean) from public;

create or replace function public.public_rg_tv(p_key text)
 returns jsonb language plpgsql stable security definer set search_path to ''
as $function$
declare v_rgday boolean;
begin
  if p_key is null or p_key <> jo.setting_text('live_venue_key') then raise exception 'forbidden'; end if;
  v_rgday := exists (select 1 from jo.sessions x where x.discipline = 'RG' and x.day = (now() at time zone 'Asia/Jakarta')::date);
  if not coalesce(jo.setting_bool('rg_tv_on'), false) then return jsonb_build_object('rg_day', v_rgday, 'off', true, 'now', null); end if;
  return jsonb_build_object('rg_day', v_rgday, 'now', jo.rg_live_now(false));
end $function$;

create or replace function jo.rg_live_ok(st jo.staff)
 returns boolean language sql stable set search_path to ''
as $function$ select coalesce(st.role = 'owner' or (st.role = 'td' and exists (select 1 from jo.settings s where s.key = 'rg_preview_staff' and s.value ? st.id::text)), false) $function$;

create or replace function public.console_rg_live(p_known uuid default null)
 returns jsonb language plpgsql security definer set search_path to ''
as $function$
declare st jo.staff; n jsonb; v_e uuid;
begin
  st := jo.require_judging(array['owner','td']);
  if not jo.rg_live_ok(st) then raise exception 'Halaman ini hanya untuk owner dan TD Ritmik.' using hint = 'ERR_FORBIDDEN'; end if;
  n := jo.rg_live_now(true); v_e := (n->>'entry_id')::uuid;
  return jsonb_build_object('on', coalesce(jo.setting_bool('rg_tv_on'), false), 'now', n,
    'photo', case when v_e is not null and v_e is distinct from p_known then
      (select a.photo_thumb from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id where ea.entry_id = v_e order by a.sort limit 1) end);
end $function$;
revoke all on function public.console_rg_live(uuid) from public, anon;
grant execute on function public.console_rg_live(uuid) to authenticated, service_role;

do $mig$
declare s text;
begin
  s := pg_get_functiondef('public.console_juri_me()'::regprocedure);
  if position('rg_live' in s) = 0 then
    if position('''music_flags'', case' in s) = 0 then raise exception 'anchor not found'; end if;
    s := replace(s, '''music_flags'', case', '''rg_live'', g = ''RG'' and jo.rg_live_ok(st),' || E'\n    ''music_flags'', case');
    execute s;
  end if;
end $mig$;
