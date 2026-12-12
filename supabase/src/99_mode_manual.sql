-- =====================================================================
--  12 Des 2026 malam: saklar mode manual owner di konsol juri
--  auto  = ikut jam sesi (latihan di luar jam sesi, resmi di jam sesi)
--  sim   = semua aktivitas konsol juri = latihan (tidak tampil di live, terhapus 10 menit tanpa aktivitas)
--          kembali otomatis ke auto 30 menit sebelum sesi berikutnya (pengaman agar nilai pertandingan tidak terhapus)
--  real  = semua aktivitas konsol juri = resmi; kembali otomatis ke auto pukul 00.00 WIB
-- =====================================================================
create or replace function jo.j_mode() returns text
language sql stable set search_path = '' as $$
  select case when x.value is null then 'auto'
              when (x.value->>'until') is not null and now() >= (x.value->>'until')::timestamptz then 'auto'
              else coalesce(x.value->>'mode', 'auto') end
    from (select (select value from jo.settings where key = 'j_mode') as value) x
$$;

create or replace function jo.j_in_session(p_entry uuid) returns boolean
language sql stable set search_path = '' as $$
  select case jo.j_mode()
    when 'sim' then false
    when 'real' then true
    else coalesce((select now() >= ((ss.day + ss.start_time) at time zone 'Asia/Jakarta') - interval '30 minutes'
                      and now() < ((ss.day + 1)::timestamp at time zone 'Asia/Jakarta')
                     from jo.entries e join jo.sessions ss on ss.id = e.session_id where e.id = p_entry), false) end
$$;

-- owner juga ikut latihan saat mode simulasi
create or replace function jo.jscores_day_guard() returns trigger
language plpgsql security definer set search_path = '' as $$
declare st jo.staff; v_day date; r record;
begin
  if auth.uid() is null then return coalesce(new, old); end if;
  select * into st from jo.current_staff();
  if st.id is null or not exists (select 1 from jo.staff_sessions x where x.uid = auth.uid() and x.console = 'juri') then
    if tg_op <> 'DELETE' then new.practice := false; end if;
    return coalesce(new, old);
  end if;
  if jo.j_full(st) then
    if tg_op <> 'DELETE' then new.practice := new.mode = 'real' and jo.j_mode() = 'sim'; end if;
    return coalesce(new, old);
  end if;
  if tg_op = 'DELETE' then r := old; else r := new; end if;
  if r.mode is distinct from 'real' then return coalesce(new, old); end if;
  select ss.day into v_day from jo.entries e left join jo.sessions ss on ss.id = e.session_id where e.id = r.entry_id;
  if v_day is distinct from jo.j_day() then
    raise exception 'Nilai di luar sesi hari ini hanya bisa diubah owner.' using hint = 'ERR_FORBIDDEN';
  end if;
  if tg_op <> 'DELETE' then new.practice := not jo.j_in_session(new.entry_id); end if;
  return coalesce(new, old);
end $$;

create or replace function jo.jscore_log_practice() returns trigger
language plpgsql security definer set search_path = '' as $$
declare st jo.staff;
begin
  if new.mode = 'real' and auth.uid() is not null then
    select * into st from jo.current_staff();
    if st.id is not null and exists (select 1 from jo.staff_sessions x where x.uid = auth.uid() and x.console = 'juri') then
      new.practice := case when jo.j_full(st) then jo.j_mode() = 'sim' else not jo.j_in_session(new.entry_id) end;
    end if;
  end if;
  return new;
end $$;

create or replace function jo.j_mode_json() returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object('mode', jo.j_mode(),
    'until', case when jo.j_mode() = 'auto' then null else (select value->>'until' from jo.settings where key = 'j_mode') end,
    'by', case when jo.j_mode() = 'auto' then null else (select value->>'by' from jo.settings where key = 'j_mode') end)
$$;

create or replace function public.console_j_mode_set(p_mode text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare st jo.staff; v_until timestamptz;
begin
  st := jo.require_judging(array['owner']);
  if p_mode not in ('auto','sim','real') then raise exception 'Mode tidak dikenal.'; end if;
  if p_mode = 'sim' then
    select min(((x.day + x.start_time) at time zone 'Asia/Jakarta') - interval '30 minutes') into v_until
      from jo.sessions x where ((x.day + x.start_time) at time zone 'Asia/Jakarta') - interval '30 minutes' > now();
  elsif p_mode = 'real' then
    v_until := (((now() at time zone 'Asia/Jakarta')::date + 1)::timestamp at time zone 'Asia/Jakarta');
  end if;
  insert into jo.settings (key, value, updated_at)
  values ('j_mode', jsonb_build_object('mode', p_mode, 'until', v_until, 'by', st.name, 'at', now()), now())
  on conflict (key) do update set value = excluded.value, updated_at = now();
  perform jo.log(st.id, 'mode_konsol_juri', 'setting', 'j_mode', jsonb_build_object('mode', p_mode, 'until', v_until));
  begin perform jo.live_ping('real'); exception when others then null; end;
  return jo.j_mode_json();
end $$;
grant execute on function public.console_j_mode_set(text) to anon, authenticated;

do $do$
declare d text; n text;
begin
  d := pg_get_functiondef('public.console_juri_me()'::regprocedure);
  n := replace(d, $$'full', jo.j_full(st), 'today', jo.j_day(),$$, $$'full', jo.j_full(st), 'today', jo.j_day(), 'jmode', jo.j_mode_json(),$$);
  if n = d then raise exception 'console_juri_me tidak berubah'; end if; execute n;
  d := pg_get_functiondef('public.console_j_categories(boolean)'::regprocedure);
  n := replace(d, $$'mode', v_mode, 'full', v_full, 'today', v_day,$$, $$'mode', v_mode, 'full', v_full, 'today', v_day, 'jmode', jo.j_mode_json(),$$);
  if n = d then raise exception 'console_j_categories tidak berubah'; end if; execute n;
end $do$;
