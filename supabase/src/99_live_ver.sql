-- 14 Des 2026: penonton publik live.html cek "ada yang baru?" tiap 3 detik (tanpa Realtime).
-- jo.live_ver.v naik setiap jo.live_ping / jo.live_ping_cat (nilai baru, DNS, verifikasi, tampilan, teks berjalan).
-- Halaman publik hanya mengunduh feed penuh (±55 KB) bila v berubah. TV venue tetap memakai Realtime.

create table if not exists jo.live_ver (
  id smallint primary key default 1 check (id = 1),
  v  bigint not null default 0,
  at timestamptz not null default now()
);
alter table jo.live_ver enable row level security;
insert into jo.live_ver (id) values (1) on conflict (id) do nothing;

create or replace function jo.live_ping(p_mode text default 'real')
 returns void language plpgsql security definer set search_path to ''
as $function$
begin
  begin update jo.live_cache set at = '-infinity'; exception when others then null; end;
  begin update jo.live_ver set v = v + 1, at = now() where id = 1; exception when others then null; end;
  perform realtime.send(jsonb_build_object('mode', p_mode, 't', extract(epoch from now())), 'tick', 'jo-live:' || p_mode, true);
exception when others then null;
end $function$;

create or replace function jo.live_ping_cat(p_mode text, p_cat integer)
 returns void language plpgsql security definer set search_path to ''
as $function$
begin
  begin update jo.live_cache set at = '-infinity'; exception when others then null; end;
  begin update jo.live_ver set v = v + 1, at = now() where id = 1; exception when others then null; end;
  perform realtime.send(jsonb_build_object('mode', p_mode, 'cat', p_cat, 't', extract(epoch from now())), 'tick', 'jo-live:' || p_mode, true);
exception when others then null;
end $function$;

-- Cek ringan untuk penonton publik. Juga menjaga kursi penonton tetap hidup (diperbarui paling sering tiap 20 detik).
-- seat=false: kursi sudah lepas/penuh, halaman harus memanggil public_live_feed (ambil kursi atau halaman tunggu).
create or replace function public.public_live_ver(p_client text)
 returns jsonb language plpgsql security definer set search_path to ''
as $function$
declare has boolean;
begin
  if not coalesce(jo.setting_bool('live_public_on'), true) then
    return jsonb_build_object('paused', true);
  end if;
  if p_client is null or length(p_client) not between 8 and 64 then
    return jsonb_build_object('seat', false);
  end if;
  update jo.live_viewers set last_seen = now()
   where client = p_client and last_seen < now() - interval '20 seconds';
  select exists (select 1 from jo.live_viewers where client = p_client and last_seen > now() - interval '60 seconds') into has;
  return jsonb_build_object('seat', has, 'v', (select v from jo.live_ver where id = 1));
end $function$;

revoke all on function public.public_live_ver(text) from public;
grant execute on function public.public_live_ver(text) to anon, authenticated;
