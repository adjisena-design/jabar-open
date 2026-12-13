-- 13 Des 2026 08.40 WIB: live score kosong di TV. public_live_feed kena statement timeout (anon 3 dtk) karena
-- setiap penonton/TV menghitung ulang papan (live_stream_cats ± 5 dtk saat CPU database penuh).
-- Perbaikan: (1) hasil feed di-cache 4 detik dan dihitung satu kali (kunci advisory), cache dibuang setiap ada sinyal live
-- (nilai baru, DNS, dll.) sehingga nilai baru tetap langsung tampil; (2) live_stream_cats menghitung sesi aktif sekali saja.
create table if not exists jo.live_cache (k text primary key, feed jsonb not null, at timestamptz not null);
alter table jo.live_cache enable row level security;
revoke all on jo.live_cache from anon, authenticated;

create or replace function jo.live_stream_cats()
 returns table(mode text, category_id integer)
 language sql stable set search_path to ''
as $function$
  with ns as materialized (select jo.live_now_sessions() as ids)
  select 'real'::text, c.id from jo.categories c, ns
   where c.active and (
     exists (select 1 from jo.entries en join jo.submissions s on s.id = en.submission_id
              where en.category_id = c.id and en.session_id = any(ns.ids) and jo.entry_live_ok(en, s))
     or exists (select 1 from jo.jscores j join jo.entries en on en.id = j.entry_id
              where en.category_id = c.id and j.mode = 'real' and j.status in ('submitted','verified') and not j.practice and coalesce(j.verified_at, j.submitted_at, j.updated_at) > now() - interval '90 minutes'))
  union
  select 'dummy'::text, c.id from jo.categories c
   where coalesce(jo.setting_bool('live_dummy_on'), false)
     and exists (select 1 from jo.jscores j join jo.entries en on en.id = j.entry_id
                  where en.category_id = c.id and j.mode = 'dummy' and j.status in ('submitted','verified'))
$function$;

create or replace function jo.live_feed_build(p_cat integer, v_mode text, p_disc text)
 returns jsonb language plpgsql security definer set search_path to ''
as $function$
declare streams jsonb; boards jsonb; nxt jsonb;
begin
  perform jo.sim_autowipe();
  select coalesce(jsonb_agg(jsonb_build_object('key', x.mode || ':' || c.id, 'mode', x.mode, 'id', c.id, 'name', c.name_id,
           'discipline', c.discipline) order by (x.mode = 'real') desc, c.sort, c.id), '[]'::jsonb)
    into streams from jo.live_stream_cats() x join jo.categories c on c.id = x.category_id
   where jo.live_disc_ok(p_disc, c.discipline);
  if p_cat is not null and not exists (select 1 from jo.categories cc where cc.id = p_cat and jo.live_disc_ok(null, cc.discipline)) then p_cat := null; end if;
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
    'streams', streams, 'boards', boards, 'next', nxt,
    'sessions_now', (select coalesce(jsonb_agg(jsonb_build_object('name', x.name, 'title', x.title, 'discipline', x.discipline)
                       order by x.start_time), '[]'::jsonb) from jo.sessions x where x.id = any(jo.live_now_sessions())
                       and jo.live_disc_ok(p_disc, x.discipline)),
    'display', coalesce(jo.setting('live_display'), '{}'::jsonb),
    'ticker', coalesce(jo.setting_text('live_ticker'), ''),
    'ticker_dummy', coalesce(nullif(jo.setting_text('live_ticker_dummy'), ''), jo.setting_text('live_ticker'), ''));
end $function$;
revoke all on function jo.live_feed_build(integer, text, text) from public, anon, authenticated;

create or replace function public.public_live_feed(p_key text default null, p_client text default null, p_cat integer default null, p_mode text default null, p_disc text default null)
 returns jsonb language plpgsql security definer set search_path to ''
as $function$
declare venue boolean; seat jsonb; v_mode text := coalesce(nullif(p_mode,''), 'real'); v_k text; c_feed jsonb; c_at timestamptz; body jsonb;
begin
  venue := p_key is not null and p_key = jo.setting_text('live_venue_key');
  if not venue and not coalesce(jo.setting_bool('live_public_on'), true) then
    return jsonb_build_object('paused', true);
  end if;
  if not venue then
    seat := jo.live_seat(p_client);
    if not (seat->>'ok')::boolean then return seat || jsonb_build_object('full', true); end if;
  end if;
  if v_mode = 'dummy' and not coalesce(jo.setting_bool('live_dummy_on'), false) then v_mode := 'real'; p_cat := null; end if;

  v_k := v_mode || ':' || coalesce(p_cat::text, '') || ':' || coalesce(upper(nullif(p_disc, '')), '');
  select feed, at into c_feed, c_at from jo.live_cache where k = v_k;
  if c_feed is null or c_at <= clock_timestamp() - interval '4 seconds' then
    perform pg_advisory_xact_lock(hashtext('jo_live_cache:' || v_k));
    select feed, at into c_feed, c_at from jo.live_cache where k = v_k;
    if c_feed is null or c_at <= clock_timestamp() - interval '4 seconds' then
      c_feed := jo.live_feed_build(p_cat, v_mode, p_disc);
      insert into jo.live_cache (k, feed, at) values (v_k, c_feed, clock_timestamp())
      on conflict (k) do update set feed = excluded.feed, at = excluded.at;
    end if;
  end if;
  return c_feed || jsonb_build_object('venue', venue, 'seat', seat, 'now', extract(epoch from now()));
end $function$;

-- sinyal live membuang cache agar nilai baru langsung terhitung ulang
create or replace function jo.live_ping(p_mode text default 'real')
 returns void language plpgsql security definer set search_path to ''
as $function$
begin
  begin update jo.live_cache set at = '-infinity'; exception when others then null; end;
  perform realtime.send(jsonb_build_object('mode', p_mode, 't', extract(epoch from now())), 'tick', 'jo-live:' || p_mode, true);
exception when others then null;
end $function$;

create or replace function jo.live_ping_cat(p_mode text, p_cat integer)
 returns void language plpgsql security definer set search_path to ''
as $function$
begin
  begin update jo.live_cache set at = '-infinity'; exception when others then null; end;
  perform realtime.send(jsonb_build_object('mode', p_mode, 'cat', p_cat, 't', extract(epoch from now())), 'tick', 'jo-live:' || p_mode, true);
exception when others then null;
end $function$;
