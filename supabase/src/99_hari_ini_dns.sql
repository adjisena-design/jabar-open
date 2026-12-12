-- =====================================================================
--  12 Des 2026 (revisi PM, malam sebelum hari pertama):
--  1) Konsol juri hanya memuat sesi HARI INI untuk semua peran kecuali owner.
--     Hari lain tetap terlihat di pilihan sesi, tetapi terkunci dan tidak dimuat.
--     Nilai di hari lain hanya bisa diubah owner (dijaga trigger di jo.jscores).
--  2) Tombol DNS (tidak tampil) di konsol juri, diisi asisten juri; batal kapan saja.
--     DNS tidak menghalangi konfirmasi hasil; tampil "DNS" di hasil & PDF.
--  3) Mode simulasi dimatikan (bisa dinyalakan lagi lewat setelan sim_enabled = true).
-- =====================================================================

-- Hari pertandingan (WIB): hari ini bila ada sesi hari ini, selain itu hari sesi berikutnya
-- (agar asisten juri bisa berlatih dengan start list besok). Setelan j_day_test hanya untuk uji.
create or replace function jo.j_day() returns date
language sql stable set search_path = '' as $$
  select coalesce(
    (select (value #>> '{}')::date from jo.settings where key = 'j_day_test' and value is not null and value <> 'null'::jsonb),
    (select min(x.day) from jo.sessions x where x.day >= (now() at time zone 'Asia/Jakarta')::date),
    (now() at time zone 'Asia/Jakarta')::date)
$$;

-- Jam sesi: mulai 30 menit sebelum jam mulai sesi atlet itu, sampai akhir hari sesi (WIB).
-- Di luar jam sesi, nilai dari selain owner = LATIHAN: tidak tampil di live, tidak masuk hasil,
-- terhapus otomatis setelah 10 menit tanpa aktivitas.
create or replace function jo.j_in_session(p_entry uuid) returns boolean
language sql stable set search_path = '' as $$
  select coalesce((select now() >= ((ss.day + ss.start_time) at time zone 'Asia/Jakarta') - interval '30 minutes'
                      and now() < ((ss.day + 1)::timestamp at time zone 'Asia/Jakarta')
                     from jo.entries e join jo.sessions ss on ss.id = e.session_id where e.id = p_entry), false)
$$;

create or replace function jo.j_full(st jo.staff) returns boolean
language sql immutable set search_path = '' as $$ select st.role = 'owner' $$;

-- ---------------------------------------------------------------------
drop function if exists public.console_j_categories();
create or replace function public.console_j_categories(p_all boolean default false)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare st jo.staff; g text; v_mode text; v_full boolean; v_day date := jo.j_day();
begin
  st := jo.require_judging();
  perform jo.practice_wipe();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  v_mode := jo.mode_of(st);
  v_full := jo.j_full(st);
  return jsonb_build_object(
    'mode', v_mode, 'full', v_full, 'today', v_day,
    'disciplines', (select coalesce(jsonb_agg(jsonb_build_object('code', d.code, 'name', d.name_id, 'apparatus', d.apparatus) order by d.sort), '[]'::jsonb)
                      from jo.disciplines d where d.code = any(jo.group_discs(g))),
    'sessions', (select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'discipline', x.discipline, 'name', x.name,
                    'day', x.day, 'start_time', x.start_time, 'locked', not v_full and x.day is distinct from v_day)
                    order by x.day, x.start_time, x.discipline, x.sort), '[]'::jsonb)
                    from jo.sessions x where x.discipline = any(jo.group_discs(g))),
    'categories', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', c.id, 'code', c.code, 'discipline', c.discipline, 'name', c.name_id, 'level', c.level,
        'apparatus', c.apparatus,
        'session_ids', (select coalesce(jsonb_agg(distinct e.session_id), '[]'::jsonb) from jo.entries e
                          join jo.sessions ss on ss.id = e.session_id
                          where e.category_id = c.id and e.status in ('aktif','dns') and (v_full or ss.day = v_day)),
        'startlist_published', c.startlist_published,
        'results_published', c.results_published, 'td_confirmed_at', c.td_confirmed_at, 'exhibition', c.exhibition,
        'paid', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id
                  where e.category_id = c.id and e.status = 'aktif' and (s.status = 'lunas' or coalesce(e.in_startlist, false))),
        'pending', (select count(*) from jo.jscores j join jo.entries e on e.id = j.entry_id
                     where e.category_id = c.id and e.status = 'aktif' and j.mode = v_mode and j.status = 'submitted'),
        'verified', (select count(*) from jo.jscores j join jo.entries e on e.id = j.entry_id
                     where e.category_id = c.id and j.mode = v_mode and j.status = 'verified')
      ) order by c.sort, c.id), '[]'::jsonb)
      from jo.categories c where c.active and c.discipline = any(jo.group_discs(g))
        and (v_full or exists (select 1 from jo.entries e join jo.sessions ss on ss.id = e.session_id
                                where e.category_id = c.id and e.status in ('aktif','dns') and ss.day = v_day))));
end $$;
grant execute on function public.console_j_categories(boolean) to anon, authenticated;

-- ---------------------------------------------------------------------
create or replace function public.console_j_sheet(p_category integer)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare st jo.staff; c jo.categories; v_mode text; v_full boolean; v_day date := jo.j_day();
begin
  st := jo.require_judging();
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  v_mode := jo.mode_of(st);
  v_full := jo.j_full(st);
  if not v_full and not exists (select 1 from jo.entries e join jo.sessions ss on ss.id = e.session_id
                                 where e.category_id = c.id and e.status in ('aktif','dns') and ss.day = v_day) then
    raise exception 'Kategori ini tidak bertanding hari ini.';
  end if;
  return jsonb_build_object(
    'mode', v_mode, 'role', st.role, 'full', v_full,
    'category', jsonb_build_object('id', c.id, 'name', c.name_id, 'discipline', c.discipline, 'apparatus', c.apparatus,
       'startlist_published', c.startlist_published, 'results_published', c.results_published,
       'td_confirmed_at', c.td_confirmed_at, 'exhibition', c.exhibition, 'scores_locked', c.scores_locked),
    'apparatus', (select coalesce(jsonb_agg(x order by array_position(c.apparatus, x->>'code')), '[]'::jsonb)
                    from jo.disciplines d cross join jsonb_array_elements(d.apparatus) x
                   where d.code = c.discipline and (x->>'code') = any(c.apparatus)),
    'panels', (select coalesce(jsonb_object_agg(a, to_jsonb(jo.panel_for(c.id, a))), '{}'::jsonb) from unnest(c.apparatus) a),
    'roster', jo.roster_map(array(select distinct x.session_id from jo.entries x where x.category_id = c.id and x.session_id is not null)),
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
        'entry_id', e.id, 'name', jo.entry_name_mode(e.id, v_mode), 'club', jo.entry_club_label(e.id), 'session_id', e.session_id,
        'group_no', case when v_mode = 'dummy' then so.group_no else e.group_no end,
        'start_order', case when v_mode = 'dummy' then so.start_order else e.start_order end,
        'status', e.status,
        'session', (select name from jo.sessions where id = e.session_id), 'group_label', e.group_label, 'lane', e.lane, 'paid', s.status = 'lunas',
        'athletes', case when v_mode = 'real' then jo.j_entry_athletes(e.id) end,
        'scores', (select coalesce(jsonb_object_agg(j.apparatus, jsonb_build_object(
              'id', j.id, 'slots', j.slots, 'flags', j.flags, 'd', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total,
              'status', j.status, 'note', j.note, 'updated_at', j.updated_at,
              'entered_by', (select name from jo.staff where id = j.entered_by),
              'verified_by', (select name from jo.staff where id = j.verified_by), 'verified_at', j.verified_at, 'practice', j.practice)), '{}'::jsonb)
            from jo.jscores j where j.entry_id = e.id and j.mode = v_mode),
        'in_session', jo.j_in_session(e.id)
      ) order by case when v_mode = 'dummy' then so.group_no else e.group_no end nulls last,
                 case when v_mode = 'dummy' then so.start_order else e.start_order end nulls last, e.created_at), '[]'::jsonb)
      from jo.entries e join jo.submissions s on s.id = e.submission_id
      left join jo.sim_order so on so.entry_id = e.id and so.category_id = c.id
      left join jo.sessions ss on ss.id = e.session_id
      where e.category_id = c.id and e.status in ('aktif','dns') and (s.status = 'lunas' or e.in_startlist)
        and (v_full or ss.day = v_day)));
end $$;

-- ---------------------------------------------------------------------
--  Penjaga + penanda latihan pada jo.jscores
alter table jo.jscores add column if not exists practice boolean not null default false;
alter table jo.jscore_log add column if not exists practice boolean not null default false;

create or replace function jo.jscores_day_guard() returns trigger
language plpgsql security definer set search_path = '' as $$
declare st jo.staff; v_day date; r record;
begin
  if auth.uid() is null then return coalesce(new, old); end if;
  select * into st from jo.current_staff();
  if st.id is null or jo.j_full(st)
     or not exists (select 1 from jo.staff_sessions x where x.uid = auth.uid() and x.console = 'juri') then
    if tg_op <> 'DELETE' then new.practice := false; end if;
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
drop trigger if exists jscores_day_guard on jo.jscores;
create trigger jscores_day_guard before insert or update or delete on jo.jscores
  for each row execute function jo.jscores_day_guard();

create or replace function jo.jscore_log_practice() returns trigger
language plpgsql security definer set search_path = '' as $$
declare st jo.staff;
begin
  if new.mode = 'real' and auth.uid() is not null then
    select * into st from jo.current_staff();
    if st.id is not null and not jo.j_full(st)
       and exists (select 1 from jo.staff_sessions x where x.uid = auth.uid() and x.console = 'juri') then new.practice := not jo.j_in_session(new.entry_id); end if;
  end if;
  return new;
end $$;
drop trigger if exists jscore_log_practice on jo.jscore_log;
create trigger jscore_log_practice before insert on jo.jscore_log for each row execute function jo.jscore_log_practice();

-- Hapus nilai latihan milik pemegang kode yang 10 menit tidak beraktivitas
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
  delete from jo.jscores where practice and coalesce(entered_by, verified_by) = any(idle);
  get diagnostics n = row_count;
  delete from jo.jscore_log where practice and by_staff = any(idle);
  if n > 0 then begin perform jo.live_ping('real'); exception when others then null; end; end if;
  return n;
end $$;

-- ---------------------------------------------------------------------
--  DNS (tidak tampil) dari konsol juri
create or replace function public.console_j_dns(p_entry uuid, p_dns boolean)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; c jo.categories; v_day date;
begin
  st := jo.require_judging(array['owner','superadmin','asjur','verifikator']);
  if st.is_dummy then raise exception 'Kode dummy tidak bisa menandai DNS.'; end if;
  select * into e from jo.entries where id = p_entry for update;
  if e.id is null then raise exception 'Atlet tidak ditemukan.'; end if;
  select * into c from jo.categories where id = e.category_id;
  perform jo.check_discipline(st, c.discipline);
  if e.status not in ('aktif','dns') then raise exception 'Entri ini sudah dibatalkan.'; end if;
  if coalesce(c.scores_locked, false) or c.td_confirmed_at is not null then
    raise exception 'Hasil kategori ini sudah resmi. Tarik hasil resmi dulu untuk mengubah DNS.';
  end if;
  if not jo.j_full(st) then
    select ss.day into v_day from jo.sessions ss where ss.id = e.session_id;
    if v_day is distinct from jo.j_day() then raise exception 'Atlet ini tidak bertanding hari ini.' using hint = 'ERR_FORBIDDEN'; end if;
    if not jo.j_in_session(e.id) then raise exception 'DNS hanya bisa ditandai saat sesi berjalan (mulai 30 menit sebelum sesi).'; end if;
  end if;
  update jo.entries set status = case when p_dns then 'dns' else 'aktif' end where id = e.id;
  perform jo.log(st.id, case when p_dns then 'dns_tandai' else 'dns_batal' end, 'entry', e.id::text,
                 jsonb_build_object('category', c.id, 'from', e.status));
  begin perform jo.live_ping('real'); exception when others then null; end;
  return jsonb_build_object('ok', true, 'status', case when p_dns then 'dns' else 'aktif' end);
end $$;
grant execute on function public.console_j_dns(uuid, boolean) to anon, authenticated;

-- daftar DNS per kategori (untuk hasil & PDF)
create or replace function jo.category_dns(p_cat integer) returns jsonb
language sql stable set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('entry_id', en.id, 'athletes', jo.entry_athletes_json(en.id),
           'club', jo.entry_club_label(en.id), 'region', jo.entry_region(en.id), 'start_order', en.start_order)
           order by en.group_no nulls last, en.start_order nulls last), '[]'::jsonb)
    from jo.entries en join jo.submissions s on s.id = en.submission_id
   where en.category_id = p_cat and en.status = 'dns' and not en.team_only and (s.status = 'lunas' or coalesce(en.in_startlist, false))
$$;

-- ---------------------------------------------------------------------
create or replace function public.console_td_results(p_category integer)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_judging();
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  return jsonb_build_object(
    'category', to_jsonb(c) || jsonb_build_object('td_confirmed_by_name', (select name from jo.staff where id = c.td_confirmed_by)),
    'apparatus', (select coalesce(jsonb_agg(x order by array_position(c.apparatus, x->>'code')), '[]'::jsonb)
                    from jo.disciplines d cross join jsonb_array_elements(d.apparatus) x
                   where d.code = c.discipline and (x->>'code') = any(c.apparatus)),
    'results', jo.category_results(c.id),
    'dns', jo.category_dns(c.id),
    'detail', (select coalesce(jsonb_object_agg(j.entry_id::text || ':' || j.apparatus,
                 jsonb_build_object('d', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total, 'status', j.status, 'flags', j.flags, 'db', j.slots->'DB', 'da', j.slots->'DA')), '{}'::jsonb)
               from jo.jscores j join jo.entries e on e.id = j.entry_id where e.category_id = c.id and e.status = 'aktif' and j.mode = 'real' and not j.practice),
    'pending', (select count(*) from jo.jscores j join jo.entries e on e.id = j.entry_id
                 where e.category_id = c.id and e.status = 'aktif' and j.mode = 'real' and j.status <> 'verified'),
    'signatories', jo.setting('signatories'),
    'roster', jo.roster_map(array(select distinct x.session_id from jo.entries x where x.category_id = c.id and x.session_id is not null)),
    'sessions', (select coalesce(jsonb_agg(jsonb_build_object('id', ss.id, 'name', ss.name, 'day', ss.day, 'start_time', ss.start_time) order by ss.day, ss.start_time), '[]'::jsonb)
                 from jo.sessions ss where ss.id in (select distinct x.session_id from jo.entries x where x.category_id = c.id)));
end $$;

create or replace function public.console_td_confirm(p_category integer, p_step text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare st jo.staff; c jo.categories; v_pending integer;
begin
  st := jo.require_judging(array['owner','superadmin','td','verifikator']);
  if st.is_dummy then raise exception 'Kode dummy tidak bisa mengonfirmasi hasil resmi.' using hint = 'ERR_FORBIDDEN'; end if;
  select * into c from jo.categories where id = p_category for update;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  if p_step = 'pdf' then
    update jo.categories set td_pdf_at = now() where id = c.id;
    perform jo.log(st.id, 'td_pdf_hasil', 'category', c.id::text);
  elsif p_step = 'publish' then
    select count(*) into v_pending from jo.jscores j join jo.entries e on e.id = j.entry_id
     where e.category_id = c.id and e.status = 'aktif' and j.mode = 'real' and j.status in ('draft','submitted','returned');
    if v_pending > 0 then raise exception 'Masih ada % nilai yang belum diverifikasi di kategori ini.', v_pending; end if;
    if c.td_pdf_at is null then raise exception 'Buat dan periksa PDF hasil dulu sebelum konfirmasi.'; end if;
    update jo.categories set td_confirmed_at = now(), td_confirmed_by = st.id, results_published = true,
      results_published_at = now(), scores_locked = true where id = c.id;
    perform jo.log(st.id, 'td_konfirmasi_hasil', 'category', c.id::text);
  elsif p_step = 'revoke' then
    if st.role not in ('owner','superadmin','verifikator') then raise exception 'Menarik hasil resmi hanya bisa dilakukan verifikator atau superadmin.'; end if;
    update jo.categories set td_confirmed_at = null, td_confirmed_by = null, td_pdf_at = null, results_published = false,
      results_published_at = null, scores_locked = false where id = c.id;
    perform jo.log(st.id, 'td_hasil_ditarik', 'category', c.id::text);
  else
    raise exception 'Langkah tidak dikenal.';
  end if;
  return public.console_td_results(c.id);
end $$;

create or replace function public.public_results(p_discipline text)
returns jsonb language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'category_id', c.id, 'discipline', c.discipline, 'name_id', c.name_id, 'name_en', c.name_en,
    'level', c.level, 'age_label', c.age_label, 'apparatus', c.apparatus,
    'exhibition', c.exhibition, 'published_at', c.results_published_at,
    'results', (select coalesce(jsonb_agg(x), '[]'::jsonb) from jsonb_array_elements(jo.category_results(c.id)) x
                 where not coalesce((x->>'team_only')::boolean, false)),
    'dns', jo.category_dns(c.id)
  ) order by c.sort, c.id), '[]'::jsonb)
  from jo.categories c
  where c.results_published and c.active and (p_discipline is null or c.discipline = p_discipline)
$$;

-- ---------------------------------------------------------------------
--  Info hari ini untuk konsol juri (grup disiplin yang bertanding hari ini)
create or replace function public.console_juri_me()
returns jsonb language plpgsql security definer set search_path = '' as $$
declare st jo.staff; g text;
begin
  perform jo.sim_autowipe();
  perform jo.practice_wipe();
  select * into st from jo.current_staff();
  if st.id is null then return null; end if;
  select disc_group into g from jo.staff_sessions where uid = auth.uid() and console = 'juri';
  if g is null or st.role not in ('owner','superadmin','td','asjur','verifikator','pemantau') then return null; end if;
  return jo.staff_json(st) || jsonb_build_object('group', g,
    'full', jo.j_full(st), 'today', jo.j_day(),
    'groups_today', (select coalesce(jsonb_agg(distinct jo.disc_group_of(x.discipline)), '[]'::jsonb) from jo.sessions x where x.day = jo.j_day()),
    'sim_enabled', coalesce(jo.setting_bool('sim_enabled'), false),
    'live_dummy_on', coalesce(jo.setting_bool('live_dummy_on'), false),
    'live_public_on', coalesce(jo.setting_bool('live_public_on'), true),
    'sim_toggle', (select ss.sim from jo.staff_sessions ss where ss.uid = auth.uid()),
    'sim_fixed', (select x.is_dummy from jo.staff x where x.id = st.id),
    'sim_live_locked', now() >= '2026-12-12 00:00:00+07'::timestamptz);
end $$;

-- ---------------------------------------------------------------------
--  Mode simulasi mati (nyalakan lagi: setelan sim_enabled = true)
create or replace function jo.sim_guard() returns void
language plpgsql stable set search_path = '' as $$
begin
  if not coalesce(jo.setting_bool('sim_enabled'), false) then
    raise exception 'Mode simulasi sudah dimatikan untuk pertandingan.' using hint = 'ERR_FORBIDDEN';
  end if;
end $$;

insert into jo.settings (key, value, updated_at) values ('sim_enabled', 'false'::jsonb, now())
on conflict (key) do update set value = 'false'::jsonb, updated_at = now();
insert into jo.settings (key, value, updated_at) values ('live_dummy_on', 'false'::jsonb, now())
on conflict (key) do update set value = 'false'::jsonb, updated_at = now();
update jo.staff_sessions set sim = false where sim;

-- ---------------------------------------------------------------------
--  Nilai latihan tidak pernah tampil di live dan tidak masuk hasil
do $do$
declare d text; n text;
begin
  d := pg_get_functiondef('jo.live_board(integer,text)'::regprocedure);
  n := replace(d, $$where j.mode = p_mode and j.status in ('submitted','verified')$$, $$where j.mode = p_mode and j.status in ('submitted','verified') and not j.practice$$);
  if n = d then raise exception 'live_board tidak berubah'; end if; execute n;

  d := pg_get_functiondef('jo.live_stream_cats()'::regprocedure);
  n := replace(d, $$where en.category_id = c.id and j.mode = 'real' and j.status in ('submitted','verified') and$$, $$where en.category_id = c.id and j.mode = 'real' and j.status in ('submitted','verified') and not j.practice and$$);
  if n = d then raise exception 'live_stream_cats tidak berubah'; end if; execute n;

  d := pg_get_functiondef('public.jo_live_photo(text)'::regprocedure);
  n := replace(d, $$j.mode = x.mode and j.status in ('submitted','verified')$$, $$j.mode = x.mode and j.status in ('submitted','verified') and not j.practice$$);
  if n = d then raise exception 'jo_live_photo tidak berubah'; end if; execute n;

  d := pg_get_functiondef('jo.category_results(integer)'::regprocedure);
  n := replace(d, $$j.mode = 'real' and j.status = 'verified'$$, $$j.mode = 'real' and j.status = 'verified' and not j.practice$$);
  if n = d then raise exception 'category_results tidak berubah'; end if; execute n;
end $do$;

do $do$
declare d text; n text;
begin
  d := pg_get_functiondef('public.console_juri_sim(boolean)'::regprocedure);
  n := replace(d, $$  if x.is_dummy then raise exception$$, $$  if coalesce(p_on, false) then perform jo.sim_guard(); end if;
  if x.is_dummy then raise exception$$);
  if n = d then raise exception 'console_juri_sim tidak berubah'; end if; execute n;

  d := pg_get_functiondef('public.console_juri_login(text,text)'::regprocedure);
  n := replace(d, $$  insert into jo.login_attempts (uid, ok) values (v_uid, true);$$, $$  if st.is_dummy and not coalesce(jo.setting_bool('sim_enabled'), false) then
    return jsonb_build_object('ok', false, 'message', 'Kode simulasi sudah tidak berlaku. Pakai kode asisten juri atau verifikator Anda.');
  end if;
  insert into jo.login_attempts (uid, ok) values (v_uid, true);$$);
  if n = d then raise exception 'console_juri_login tidak berubah'; end if; execute n;
end $do$;
