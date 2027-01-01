-- =====================================================================
-- Permintaan menurunkan foto (31 Des 2026)
-- Foto dokumentasi tampil tanpa diburamkan di beranda. Atlet, orang tua,
-- atau klub dapat meminta satu foto diturunkan lewat formulir di beranda.
-- Permintaan disimpan di sini, dicatat di Log, dan diberitahukan lewat
-- email ke alamat kontak panitia (antrean email yang sudah ada).
-- =====================================================================
create table if not exists jo.photo_takedowns (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  relation    text not null check (relation in ('atlet','orang_tua','klub','lainnya')),
  phone       text not null,
  photo_ref   text not null,
  reason      text,
  lang        text not null default 'id',
  status      text not null default 'baru' check (status in ('baru','diproses','diturunkan','ditolak')),
  note        text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  updated_by  uuid references jo.staff(id)
);
create index if not exists photo_takedowns_created on jo.photo_takedowns (created_at desc);
alter table jo.photo_takedowns enable row level security;

-- dipanggil dari beranda tanpa sesi (kunci anon); dibatasi per nomor dan total per jam
create or replace function public.public_photo_takedown(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare v_phone text; v_id uuid; v_rel text; v_to text; v_esc text;
begin
  if length(coalesce(p->>'website', '')) > 0 then return jsonb_build_object('ok', true); end if;
  if length(btrim(coalesce(p->>'name', ''))) < 2 then raise exception 'Isi nama Anda.' using hint = 'ERR_NAME'; end if;
  v_rel := coalesce(p->>'relation', '');
  if v_rel not in ('atlet','orang_tua','klub','lainnya') then raise exception 'Pilih hubungan Anda dengan atlet di foto.' using hint = 'ERR_REL'; end if;
  v_phone := regexp_replace(coalesce(p->>'phone', ''), '[^0-9]', '', 'g');
  if v_phone like '62%' then v_phone := '0' || substr(v_phone, 3); end if;
  if length(v_phone) < 9 or length(v_phone) > 15 then raise exception 'Nomor WhatsApp tidak valid.' using hint = 'ERR_PHONE'; end if;
  if length(btrim(coalesce(p->>'photo', ''))) < 3 then raise exception 'Sebutkan foto yang dimaksud.' using hint = 'ERR_PHOTO'; end if;
  if length(coalesce(p->>'reason', '')) > 1000 or length(p->>'photo') > 500 then raise exception 'Pesan terlalu panjang.' using hint = 'ERR_LONG'; end if;
  if (select count(*) from jo.photo_takedowns where phone = v_phone and created_at > now() - interval '1 day') >= 5 then
    raise exception 'Permintaan dari nomor ini sudah kami terima. Kami akan menghubungi Anda.' using hint = 'ERR_RATE';
  end if;
  if (select count(*) from jo.photo_takedowns where created_at > now() - interval '1 hour') >= 20 then
    raise exception 'Sedang banyak permintaan masuk. Coba lagi beberapa saat lagi.' using hint = 'ERR_RATE';
  end if;
  insert into jo.photo_takedowns (name, relation, phone, photo_ref, reason, lang)
  values (left(btrim(p->>'name'), 120), v_rel, v_phone, left(btrim(p->>'photo'), 500),
          nullif(left(btrim(coalesce(p->>'reason', '')), 1000), ''), case when p->>'lang' = 'en' then 'en' else 'id' end)
  returning id into v_id;
  perform jo.log(null, 'foto_minta_diturunkan', 'photo_takedown', v_id::text, jsonb_build_object('foto', left(btrim(p->>'photo'), 500)));
  -- beri tahu panitia lewat antrean email (maksimal 20 per jam, lihat batas di atas)
  select value #>> '{}' into v_to from jo.settings where key = 'contact_email';
  if coalesce(v_to, '') like '%@%' then
    v_esc := replace(replace(replace(left(btrim(p->>'name'), 120) || ' (' || v_rel || ', WhatsApp ' || v_phone || ') meminta foto ini diturunkan: '
             || left(btrim(p->>'photo'), 500) || coalesce('. Alasan: ' || nullif(left(btrim(coalesce(p->>'reason', '')), 1000), ''), ''), '&', '&amp;'), '<', '&lt;'), '>', '&gt;');
    insert into jo.outbox (kind, to_email, subject, html)
    values ('foto_diturunkan', v_to, 'Permintaan menurunkan foto', '<p>' || v_esc || '</p><p>Permintaan tersimpan di tabel jo.photo_takedowns.</p>');
  end if;
  return jsonb_build_object('ok', true);
end $$;
revoke all on function public.public_photo_takedown(jsonb) from public;
grant execute on function public.public_photo_takedown(jsonb) to anon, authenticated;
