-- =====================================================================
--  PUBLIC LIVE VIEW OTOMATIS (5 Des 2026, migrasi live_view_otomatis)
--
--  live.html langsung menayangkan apa pun yang sedang dinilai — tanpa membuat "layar":
--    * resmi   : kategori di sesi yang sedang berjalan (jadwal jo.sessions, WIB)
--                + kategori yang punya nilai terverifikasi dalam 90 menit terakhir
--    * simulasi: kategori yang punya nilai DUMMY terverifikasi (saat live_dummy_on)
--  Pertandingan paralel = beberapa "arus" (stream); halaman menampilkan tombol pilihan
--  + mode "Bergantian semua". URL: ?kat=ID&m=real|dummy (kunci satu kategori), ?d=ART|MAG|WAG|RG|AER (saring disiplin).
--
--  Batas penonton publik (default 50 perangkat bersamaan, diatur owner/superadmin).
--  TV venue memakai kunci venue (?k=...) dan tidak dihitung / tidak ikut jeda.
--  Sinyal Realtime: kanal PRIVAT "jo-live:real" / "jo-live:dummy", publik hanya bisa menerima.
--  Pas foto (semua usia, keputusan panitia 5 Des 2026) hanya bisa dibuka selama atletnya tayang.
--  Atlet "masuk start list walau belum lunas" (in_startlist) kini bisa dinilai, tayang, dan masuk hasil.
--  Saklar mode simulasi: mati otomatis saat masuk ulang; mulai 12 Des hanya owner/superadmin.
-- =====================================================================

-- ---------- penonton publik ----------
create table if not exists jo.live_viewers (
  client    text primary key,
  first_at  timestamptz not null default now(),
  last_seen timestamptz not null default now()
);
alter table jo.live_viewers enable row level security;
create index if not exists live_viewers_seen_idx on jo.live_viewers (last_seen);

insert into jo.settings (key, value, updated_at) values ('live_public_cap', '50'::jsonb, now()) on conflict (key) do nothing;
insert into jo.settings (key, value, updated_at) values ('live_venue_key', to_jsonb(jo.rand_code(16)), now()) on conflict (key) do nothing;
insert into jo.settings (key, value, updated_at) values ('live_display',
  '{"view":"rotate","layout":1,"cam1":"","cam2":"","first_n":6,"next_n":10,"page_secs":8}'::jsonb, now()) on conflict (key) do nothing;

-- ---------- kelayakan atlet (lunas, atau dimasukkan panitia ke start list) ----------
create or replace function jo.entry_live_ok(en jo.entries, s jo.submissions) returns boolean
language sql immutable set search_path = '' as $$
  select en.status = 'aktif' and (s.status = 'lunas' or coalesce(en.in_startlist, false))
$$;

-- ---------- sesi yang sedang berjalan (per disiplin, WIB) ----------
-- aktif: mulai-15 menit <= sekarang < selesai; bila satu disiplin tidak punya sesi aktif,
-- sesi terakhirnya hari ini tetap tayang sampai 2 jam setelah selesai.
create or replace function jo.live_now_sessions() returns integer[]
language sql stable set search_path = '' as $$
  with loc as (select (now() at time zone 'Asia/Jakarta') as t),
  s as (select x.id, x.discipline, x.day + x.start_time as st,
               x.day + coalesce(x.end_time, x.start_time + interval '2 hours') as en
          from jo.sessions x, loc where x.day = loc.t::date),
  act as (select s.id, s.discipline from s, loc where s.st - interval '15 minutes' <= loc.t and loc.t < s.en),
  lastd as (select distinct on (s.discipline) s.id from s, loc
             where s.st <= loc.t and s.en > loc.t - interval '2 hours' and s.discipline not in (select discipline from act)
             order by s.discipline, s.en desc)
  select coalesce(array(select id from act union select id from lastd), '{}')
$$;

create or replace function jo.live_disc_ok(p_disc text, d text) returns boolean
language sql immutable set search_path = '' as $$
  select case when p_disc is null or p_disc in ('', 'ALL') then true
              when p_disc = 'ART' then d in ('MAG','WAG') else d = p_disc end
$$;

-- arus yang sedang tayang: (mode, kategori)
create or replace function jo.live_stream_cats() returns table (mode text, category_id integer)
language sql stable set search_path = '' as $$
  select 'real'::text, c.id from jo.categories c
   where c.active and (
     exists (select 1 from jo.entries en join jo.submissions s on s.id = en.submission_id
              where en.category_id = c.id and en.session_id = any(jo.live_now_sessions()) and jo.entry_live_ok(en, s))
     or exists (select 1 from jo.jscores j join jo.entries en on en.id = j.entry_id
              where en.category_id = c.id and j.mode = 'real' and j.status = 'verified' and j.verified_at > now() - interval '90 minutes'))
  union
  select 'dummy'::text, c.id from jo.categories c
   where coalesce(jo.setting_bool('live_dummy_on'), false)
     and exists (select 1 from jo.jscores j join jo.entries en on en.id = j.entry_id
                  where en.category_id = c.id and j.mode = 'dummy' and j.status = 'verified')
$$;

-- satu papan: kategori + alat + atlet yang sudah punya nilai terverifikasi
create or replace function jo.live_board(p_cat integer, p_mode text) returns jsonb
language plpgsql stable set search_path = '' as $$
declare c jo.categories; apps jsonb; rows jsonb; n_comp integer;
begin
  select * into c from jo.categories where id = p_cat;
  if c.id is null then return null; end if;
  select coalesce(jsonb_agg(jsonb_build_object('code', a->>'code', 'name', a->>'id') order by array_position(c.apparatus, a->>'code')), '[]'::jsonb)
    into apps from jo.disciplines d cross join jsonb_array_elements(d.apparatus) a
   where d.code = c.discipline and (a->>'code') = any(c.apparatus);
  select count(*) into n_comp from jo.entries en join jo.submissions s on s.id = en.submission_id
   where en.category_id = c.id and jo.entry_live_ok(en, s) and not en.team_only;
  with e as (
    select en.id from jo.entries en join jo.submissions s on s.id = en.submission_id
     where en.category_id = c.id and jo.entry_live_ok(en, s) and not en.team_only
  ), j as (
    select j.* from jo.jscores j join e on e.id = j.entry_id where j.mode = p_mode and j.status = 'verified'
  ), per as (
    select e.id,
      jsonb_object_agg(j.apparatus, jsonb_build_object('d', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total,
        'at', extract(epoch from j.verified_at))) filter (where j.id is not null) as apps,
      round(sum(j.total), 3) as total, max(extract(epoch from j.verified_at)) as last_at, count(j.id) as n
    from e left join j on j.entry_id = e.id group by e.id
  )
  select coalesce(jsonb_agg(jsonb_build_object(
      'id', per.id, 'name', jo.entry_name_mode(per.id, p_mode), 'club', jo.entry_club_label(per.id),
      'photo', (select a.photo_path from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
                 where ea.entry_id = per.id order by a.sort limit 1),
      'apps', per.apps, 'total', per.total, 'n', per.n, 'last_at', per.last_at)), '[]'::jsonb)
    into rows from per where per.n > 0;
  return jsonb_build_object('key', p_mode || ':' || c.id, 'mode', p_mode,
    'category', jsonb_build_object('id', c.id, 'name', c.name_id, 'discipline', c.discipline, 'competitors', n_comp, 'exhibition', c.exhibition),
    'apparatus', apps, 'rows', rows,
    'last_at', (select max((r->>'last_at')::numeric) from jsonb_array_elements(rows) r));
end $$;

-- ---------- kursi penonton publik ----------
create or replace function jo.live_seat(p_client text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare cap integer := coalesce((jo.setting('live_public_cap') #>> '{}')::integer, 50); n integer;
begin
  if p_client is null or length(p_client) not between 8 and 64 then
    return jsonb_build_object('ok', false, 'cap', cap, 'reason', 'client');
  end if;
  delete from jo.live_viewers where last_seen < now() - interval '60 seconds';
  update jo.live_viewers set last_seen = now() where client = p_client;
  if found then
    select count(*) into n from jo.live_viewers;
    return jsonb_build_object('ok', true, 'cap', cap, 'count', n);
  end if;
  perform pg_advisory_xact_lock(hashtext('jo_live_viewers'));
  select count(*) into n from jo.live_viewers;
  if n >= cap then return jsonb_build_object('ok', false, 'cap', cap, 'count', n); end if;
  insert into jo.live_viewers (client) values (p_client) on conflict (client) do update set last_seen = now();
  return jsonb_build_object('ok', true, 'cap', cap, 'count', n + 1);
end $$;

create or replace function public.public_live_leave(p_client text) returns void
language sql volatile security definer set search_path = '' as $$
  delete from jo.live_viewers where client = p_client
$$;

-- ---------- umpan halaman live ----------
drop function if exists public.public_live_feed(integer, text);
drop function if exists public.public_live_index();

create or replace function public.public_live_feed(p_key text default null, p_client text default null,
  p_cat integer default null, p_mode text default null, p_disc text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare venue boolean; seat jsonb; streams jsonb; boards jsonb; v_mode text := coalesce(nullif(p_mode,''), 'real'); nxt jsonb;
begin
  perform jo.sim_autowipe();
  venue := p_key is not null and p_key = jo.setting_text('live_venue_key');
  if not venue and not coalesce(jo.setting_bool('live_public_on'), true) then
    return jsonb_build_object('paused', true);
  end if;
  if not venue then
    seat := jo.live_seat(p_client);
    if not (seat->>'ok')::boolean then return seat || jsonb_build_object('full', true); end if;
  end if;
  if v_mode = 'dummy' and not coalesce(jo.setting_bool('live_dummy_on'), false) then v_mode := 'real'; p_cat := null; end if;

  select coalesce(jsonb_agg(jsonb_build_object('key', x.mode || ':' || c.id, 'mode', x.mode, 'id', c.id, 'name', c.name_id,
           'discipline', c.discipline) order by (x.mode = 'real') desc, c.sort, c.id), '[]'::jsonb)
    into streams from jo.live_stream_cats() x join jo.categories c on c.id = x.category_id
   where jo.live_disc_ok(p_disc, c.discipline);

  if p_cat is not null then
    boards := jsonb_build_array(jo.live_board(p_cat, v_mode));
  else
    select coalesce(jsonb_agg(jo.live_board((s->>'id')::integer, s->>'mode') order by o), '[]'::jsonb)
      into boards from jsonb_array_elements(streams) with ordinality t(s, o);
  end if;

  select jsonb_build_object('name', x.name, 'title', x.title, 'discipline', x.discipline, 'day', x.day, 'start_time', x.start_time)
    into nxt from jo.sessions x
   where x.day + x.start_time > (now() at time zone 'Asia/Jakarta') and jo.live_disc_ok(p_disc, x.discipline)
   order by x.day, x.start_time limit 1;

  return jsonb_build_object(
    'venue', venue, 'streams', streams, 'boards', boards, 'next', nxt,
    'sessions_now', (select coalesce(jsonb_agg(jsonb_build_object('name', x.name, 'title', x.title, 'discipline', x.discipline)
                       order by x.start_time), '[]'::jsonb) from jo.sessions x where x.id = any(jo.live_now_sessions())
                       and jo.live_disc_ok(p_disc, x.discipline)),
    'display', coalesce(jo.setting('live_display'), '{}'::jsonb),
    'ticker', coalesce(jo.setting_text('live_ticker'), ''),
    'ticker_dummy', coalesce(nullif(jo.setting_text('live_ticker_dummy'), ''), jo.setting_text('live_ticker'), ''),
    'seat', seat, 'now', extract(epoch from now()));
end $$;
grant execute on function public.public_live_feed(text, text, integer, text, text) to anon, authenticated;
grant execute on function public.public_live_leave(text) to anon, authenticated;

-- ---------- pas foto: hanya atlet yang sedang tayang ----------
create or replace function public.jo_live_photo(p_name text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from jo.athletes a
      join jo.entry_athletes ea on ea.athlete_id = a.id
      join jo.entries en on en.id = ea.entry_id
      join jo.live_stream_cats() x on x.category_id = en.category_id
      join jo.jscores j on j.entry_id = en.id and j.mode = x.mode and j.status = 'verified'
     where a.photo_path = p_name)
$$;

-- ---------- sinyal Realtime: kanal privat, publik hanya menerima ----------
create or replace function jo.live_ping(p_mode text default 'real') returns void
language plpgsql volatile security definer set search_path = '' as $$
begin
  perform realtime.send(jsonb_build_object('mode', p_mode, 't', extract(epoch from now())), 'tick', 'jo-live:' || p_mode, true);
exception when others then null;
end $$;

create or replace function jo.live_ping_cat(p_mode text, p_cat integer) returns void
language plpgsql volatile security definer set search_path = '' as $$
begin
  perform realtime.send(jsonb_build_object('mode', p_mode, 'cat', p_cat, 't', extract(epoch from now())), 'tick', 'jo-live:' || p_mode, true);
exception when others then null;
end $$;

drop policy if exists "jo: live terima sinyal" on realtime.messages;
create policy "jo: live terima sinyal" on realtime.messages for select to anon, authenticated
  using (realtime.messages.extension = 'broadcast' and realtime.topic() in ('jo-live:real', 'jo-live:dummy'));
-- tidak ada kebijakan insert: klien tidak bisa mengirim ke kanal privat

-- ---------- konsol juri: pengaturan live ----------
create or replace function public.console_live_screens() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_mode text; real_role boolean;
begin
  st := jo.require_judging();
  v_mode := jo.mode_of(st);
  real_role := st.role in ('owner','superadmin','td','verifikator');
  delete from jo.live_viewers where last_seen < now() - interval '60 seconds';
  return jsonb_build_object(
    'mode', v_mode,
    'can_edit', real_role or st.is_dummy,
    'can_display', real_role and not (select x.is_dummy from jo.staff x where x.id = st.id),
    'can_public', st.role in ('owner','superadmin'),
    'dummy_on', coalesce(jo.setting_bool('live_dummy_on'), false),
    'public_on', coalesce(jo.setting_bool('live_public_on'), true),
    'ticker', coalesce(jo.setting_text('live_ticker'), ''),
    'ticker_dummy', coalesce(jo.setting_text('live_ticker_dummy'), ''),
    'display', coalesce(jo.setting('live_display'), '{}'::jsonb),
    'venue_key', case when real_role and not (select x.is_dummy from jo.staff x where x.id = st.id) then jo.setting_text('live_venue_key') end,
    'cap', coalesce((jo.setting('live_public_cap') #>> '{}')::integer, 50),
    'viewers', (select count(*) from jo.live_viewers),
    'streams', (select coalesce(jsonb_agg(jsonb_build_object('mode', x.mode, 'id', c.id, 'name', c.name_id, 'discipline', c.discipline)
                  order by (x.mode = 'real') desc, c.sort, c.id), '[]'::jsonb)
                  from jo.live_stream_cats() x join jo.categories c on c.id = x.category_id),
    'sessions_now', (select coalesce(jsonb_agg(jsonb_build_object('name', x.name, 'title', x.title, 'discipline', x.discipline) order by x.start_time), '[]'::jsonb)
                  from jo.sessions x where x.id = any(jo.live_now_sessions())));
end $$;

create or replace function public.console_live_settings(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; real_dummy boolean; d jsonb; cur jsonb; v integer;
begin
  st := jo.require_judging();
  select x.is_dummy into real_dummy from jo.staff x where x.id = st.id;
  if p ? 'ticker' then
    if st.is_dummy then
      insert into jo.settings (key, value, updated_at, updated_by) values ('live_ticker_dummy', to_jsonb(left(coalesce(p->>'ticker',''), 600)), now(), st.id)
      on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
    else
      if st.role not in ('owner','superadmin','td','verifikator') then raise exception 'Peran Anda tidak bisa mengubah teks berjalan.'; end if;
      insert into jo.settings (key, value, updated_at, updated_by) values ('live_ticker', to_jsonb(left(coalesce(p->>'ticker',''), 600)), now(), st.id)
      on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
    end if;
  end if;
  if p ? 'dummy_on' then
    if not (st.is_dummy or st.role in ('owner','superadmin')) then raise exception 'Tayangan simulasi diatur oleh kode dummy, owner, atau superadmin.'; end if;
    insert into jo.settings (key, value, updated_at, updated_by) values ('live_dummy_on', to_jsonb((p->>'dummy_on')::boolean), now(), st.id)
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
    perform jo.log(st.id, case when (p->>'dummy_on')::boolean then 'simulasi_tayang' else 'simulasi_disembunyikan' end, 'sim', null);
  end if;
  if p ? 'public_on' then
    if st.role not in ('owner','superadmin') then raise exception 'Tayangan publik hanya diatur owner atau superadmin.'; end if;
    insert into jo.settings (key, value, updated_at, updated_by) values ('live_public_on', to_jsonb((p->>'public_on')::boolean), now(), st.id)
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
    perform jo.log(st.id, case when (p->>'public_on')::boolean then 'live_publik_dibuka' else 'live_publik_dijeda' end, 'live', null);
  end if;
  if p ? 'public_cap' then
    if st.role not in ('owner','superadmin') then raise exception 'Batas penonton hanya diatur owner atau superadmin.'; end if;
    v := (p->>'public_cap')::integer;
    if v is null or v < 1 or v > 200 then raise exception 'Batas penonton 1–200 perangkat (batas aman paket Supabase Pro).'; end if;
    insert into jo.settings (key, value, updated_at, updated_by) values ('live_public_cap', to_jsonb(v), now(), st.id)
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
    perform jo.log(st.id, 'live_batas_penonton', 'live', null, jsonb_build_object('batas', v));
  end if;
  if p ? 'regen_key' then
    if st.role not in ('owner','superadmin') or real_dummy then raise exception 'Kunci venue hanya diganti owner atau superadmin.'; end if;
    update jo.settings set value = to_jsonb(jo.rand_code(16)), updated_at = now(), updated_by = st.id where key = 'live_venue_key';
    perform jo.log(st.id, 'live_kunci_venue_diganti', 'live', null);
  end if;
  if p ? 'display' then
    if st.role not in ('owner','superadmin','td','verifikator') or real_dummy then raise exception 'Tampilan layar diatur owner, superadmin, TD, atau verifikator.'; end if;
    d := p->'display'; cur := coalesce(jo.setting('live_display'), '{}'::jsonb);
    cur := jsonb_build_object(
      'view', case when d->>'view' in ('aa','rotate') then d->>'view' else coalesce(cur->>'view','rotate') end,
      'layout', least(greatest(coalesce(nullif(d->>'layout','')::integer, 1), 1), 3),
      'cam1', left(trim(coalesce(d->>'cam1','')), 400), 'cam2', left(trim(coalesce(d->>'cam2','')), 400),
      'first_n', least(greatest(coalesce(nullif(d->>'first_n','')::integer, 6), 3), 14),
      'next_n', least(greatest(coalesce(nullif(d->>'next_n','')::integer, 10), 3), 14),
      'page_secs', least(greatest(coalesce(nullif(d->>'page_secs','')::integer, 8), 4), 60));
    insert into jo.settings (key, value, updated_at, updated_by) values ('live_display', cur, now(), st.id)
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
    perform jo.log(st.id, 'live_tampilan_diubah', 'live', null, cur);
  end if;
  perform jo.live_ping('real'); perform jo.live_ping('dummy');
  return public.console_live_screens();
end $$;

-- ---------- saklar mode simulasi ----------
create or replace function public.console_juri_sim(p_on boolean) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare ss jo.staff_sessions; x jo.staff; v_live boolean := false; v_lock timestamptz := '2026-12-12 00:00:00+07';
begin
  select * into ss from jo.staff_sessions where uid = auth.uid() and expires_at > now();
  if ss.uid is null or coalesce(ss.console,'') <> 'juri' then
    raise exception 'Sesi konsol juri berakhir. Masuk lagi dengan kode akses.' using hint = 'ERR_SESSION', errcode = '28000';
  end if;
  select * into x from jo.staff where id = ss.staff_id and active;
  if x.id is null then raise exception 'Kode akses tidak aktif.' using hint = 'ERR_SESSION', errcode = '28000'; end if;
  if x.is_dummy then raise exception 'Kode ini kode simulasi, selalu dalam mode simulasi.'; end if;
  if now() >= v_lock and x.role not in ('owner','superadmin') then
    raise exception 'Mulai 12 Desember mode simulasi hanya bisa dinyalakan owner atau superadmin.' using hint = 'ERR_FORBIDDEN';
  end if;
  update jo.staff_sessions set sim = coalesce(p_on, false) where uid = auth.uid();
  if now() < v_lock then
    if coalesce(p_on, false) then
      insert into jo.settings (key, value, updated_at) values ('live_dummy_on', 'true'::jsonb, now())
      on conflict (key) do update set value = 'true'::jsonb, updated_at = now();
      v_live := true;
    elsif not exists (select 1 from jo.staff_sessions s2 join jo.staff y on y.id = s2.staff_id
                       where s2.expires_at > now() and (s2.sim or y.is_dummy)) then
      -- tayangan simulasi baru dimatikan bila tidak ada lagi yang sedang simulasi
      insert into jo.settings (key, value, updated_at) values ('live_dummy_on', 'false'::jsonb, now())
      on conflict (key) do update set value = 'false'::jsonb, updated_at = now();
      v_live := true;
    end if;
    perform jo.live_ping('dummy');
  end if;
  if coalesce(p_on, false) then perform jo.sim_touch(); end if;
  perform jo.log(ss.staff_id, case when p_on then 'mode_simulasi_on' else 'mode_simulasi_off' end, 'staff', ss.staff_id::text,
                 jsonb_build_object('live_demo_ikut', v_live));
  return public.console_juri_me();
end $$;

-- ---------- patch string (fungsi yang tidak ditulis ulang) ----------
do $$
declare def text;
begin
  -- masuk ulang konsol juri selalu mematikan mode simulasi
  def := pg_get_functiondef('public.console_juri_login(text,text)'::regprocedure);
  if position('console = ''juri'', sim = false;' in def) = 0 then
    def := replace(def, 'disc_group = excluded.disc_group, console = ''juri'';', 'disc_group = excluded.disc_group, console = ''juri'', sim = false;');
    execute def;
  end if;
  -- simpan nilai: atlet in_startlist boleh dinilai; sinyal live membawa kategori
  def := pg_get_functiondef('public.console_j_save(uuid,text,jsonb,text,text)'::regprocedure);
  def := replace(def, 'if s.status <> ''lunas'' or e.status <> ''aktif'' then',
                      'if (s.status <> ''lunas'' and not coalesce(e.in_startlist, false)) or e.status <> ''aktif'' then');
  def := replace(def, 'perform jo.live_ping(v_mode);', 'perform jo.live_ping_cat(v_mode, c.id);');
  execute def;
  -- hasil resmi: atlet in_startlist ikut dihitung (sama dengan start list & penilaian)
  def := pg_get_functiondef('jo.category_results(integer)'::regprocedure);
  def := replace(def, 'where en.category_id = p_cat and en.status = ''aktif'' and s.status = ''lunas''',
                      'where en.category_id = p_cat and en.status = ''aktif'' and (s.status = ''lunas'' or coalesce(en.in_startlist, false))');
  execute def;
end $$;
