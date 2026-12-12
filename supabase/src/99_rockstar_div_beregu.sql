-- =====================================================================
--  12 Des 2026 malam
--  1) Klub per entri (cabang Rockstar): entries.club_label menggantikan nama klub di semua tampilan
--     (start list, live, hasil, sertifikat, tabel medali) dan memisahkan batas maks. 2 per klub.
--     entries.club_note = catatan yang perlu dikonfirmasi panitia.
--  2) Pengaman: nilai LATIHAN yang diverifikasi tidak pernah masuk jo.scores (hasil resmi);
--     practice_wipe ikut membersihkan jo.scores bila ada.
--  3) Konsol juri: tabel beregu (lihat saja) untuk semua kode.
-- =====================================================================
alter table jo.entries add column if not exists club_label text;
alter table jo.entries add column if not exists club_note text;

create or replace function jo.entry_club_label(p_entry uuid) returns text
language sql stable set search_path = '' as $$
  select coalesce(e.club_label, c.name, 'Perorangan')
  from jo.entries e join jo.submissions s on s.id = e.submission_id
  left join jo.clubs c on c.id = s.club_id
  where e.id = p_entry
$$;

create or replace function jo.practice_wipe() returns integer
language plpgsql security definer set search_path = '' as $$
declare n integer := 0; idle uuid[];
begin
  if not exists (select 1 from jo.jscores where practice) and not exists (select 1 from jo.jscore_log where practice) then return 0; end if;
  select array_agg(by_staff) into idle from (
    select coalesce(entered_by, verified_by) as by_staff, max(updated_at) as last from jo.jscores where practice group by 1
    union all
    select by_staff, max(at) from jo.jscore_log where practice group by 1) x
   group by by_staff having max(last) < now() - interval '10 minutes';
  if idle is null then return 0; end if;
  delete from jo.scores sc using jo.jscores j
   where j.practice and coalesce(j.entered_by, j.verified_by) = any(idle) and j.mode = 'real'
     and sc.entry_id = j.entry_id and sc.apparatus = j.apparatus and sc.component = 'FINAL';
  delete from jo.jscores where practice and coalesce(entered_by, verified_by) = any(idle);
  get diagnostics n = row_count;
  delete from jo.jscore_log where practice and by_staff = any(idle);
  if n > 0 then begin perform jo.live_ping('real'); exception when others then null; end; end if;
  return n;
end $$;

do $do$
declare d text; n text;
begin
  -- batas klub memakai label cabang bila ada
  d := pg_get_functiondef('jo.category_results(integer)'::regprocedure);
  n := replace(d, $$coalesce(s.club_id::text, en.id::text) as clubkey$$, $$coalesce(en.club_label, s.club_id::text, en.id::text) as clubkey$$);
  if n = d then raise exception 'category_results tidak berubah'; end if; execute n;
  -- nilai latihan tidak menulis hasil resmi
  d := pg_get_functiondef('public.console_j_save(uuid,text,jsonb,text,text)'::regprocedure);
  n := replace(d, $$  if v_mode = 'real' then
    if j.status = 'verified' then$$, $$  if v_mode = 'real' and j.practice then
    delete from jo.scores where entry_id = e.id and apparatus = v_app and component = 'FINAL';
  elsif v_mode = 'real' then
    if j.status = 'verified' then$$);
  if n = d then raise exception 'console_j_save tidak berubah'; end if; execute n;
end $do$;

-- tabel beregu untuk konsol juri (lihat saja, semua kode)
create or replace function public.console_j_teams()
returns jsonb language plpgsql security definer set search_path = '' as $$
declare st jo.staff; g text;
begin
  st := jo.require_judging();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  return jsonb_build_object('counting', coalesce(jo.setting_int('team_counting'), 4),
    'levels', (select coalesce(jsonb_agg(jsonb_build_object('discipline', x.discipline, 'level', x.level,
                 'results', jo.team_results(x.discipline, x.level, false)) order by x.discipline, x.srt), '[]'::jsonb)
               from (select tm.discipline, tm.level, (select min(c.sort) from jo.categories c where c.discipline = tm.discipline and c.level = tm.level) srt
                       from jo.teams tm where tm.discipline = any(jo.group_discs(g)) group by tm.discipline, tm.level) x));
end $$;
grant execute on function public.console_j_teams() to anon, authenticated;

-- catatan klub yang perlu dikonfirmasi
create or replace function public.console_j_club_notes()
returns jsonb language plpgsql security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_judging();
  return (select coalesce(jsonb_agg(jsonb_build_object('entry_id', e.id, 'name', jo.entry_name_mode(e.id, 'real'), 'club', jo.entry_club_label(e.id),
            'category', c.name_id, 'session', ss.name, 'day', ss.day, 'group', e.group_label, 'note', e.club_note) order by ss.day, ss.start_time, e.group_label), '[]'::jsonb)
    from jo.entries e join jo.categories c on c.id = e.category_id left join jo.sessions ss on ss.id = e.session_id
   where e.club_note is not null and e.status in ('aktif','dns'));
end $$;
grant execute on function public.console_j_club_notes() to anon, authenticated;
