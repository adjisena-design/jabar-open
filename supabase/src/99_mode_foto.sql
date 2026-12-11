-- =====================================================================
-- Jabar Open 2026 — Mode foto (foto.html), 11 Des 2026. Keputusan PM:
--  * Tanpa login. Pas foto boleh tampil:
--      - atlet di bawah 10 tahun (jo.photo_ok = false): hanya pada HARI tampilnya (nilai terverifikasi
--        pada tanggal WIB hari ini), sampai 23.59 WIB; setelah itu inisial;
--      - atlet 10 tahun ke atas: sejak nilai pertamanya terverifikasi sampai akhir 20 Des 2026.
--  * Setelah 20 Des 2026 23.59 WIB tidak ada pas foto dan public_foto_feed tutup.
--  * Kebijakan pas foto live score ("jo: live baca pas foto") tidak berubah.
-- =====================================================================

create or replace function jo.foto_photo_ok(p_athlete uuid)
returns boolean language sql stable set search_path to '' as $$
  select now() < timestamptz '2026-12-21 00:00:00+07' and exists (
    select 1 from jo.athletes a
      join jo.entry_athletes ea on ea.athlete_id = a.id
      join jo.jscores j on j.entry_id = ea.entry_id and j.mode = 'real' and j.status = 'verified'
     where a.id = p_athlete and a.photo_path is not null
       and (jo.photo_ok(a.birth_date)
            or (j.verified_at at time zone 'Asia/Jakarta')::date = (now() at time zone 'Asia/Jakarta')::date))
$$;

create or replace function public.jo_foto_photo(p_name text)
returns boolean language sql stable security definer set search_path to '' as $$
  select exists (select 1 from jo.athletes a where a.photo_path = p_name and jo.foto_photo_ok(a.id))
$$;

drop policy if exists "jo: mode foto baca pas foto" on storage.objects;
create policy "jo: mode foto baca pas foto" on storage.objects for select to anon, authenticated
  using (bucket_id = 'dokumen' and public.jo_foto_photo(name));

-- Data layar foto: nilai sementara (kategori yang sudah ada nilai terverifikasi tetapi belum dipublikasikan)
-- dalam format papan live score tanpa path foto, plus path pas foto yang boleh tampil per entri.
create or replace function public.public_foto_feed()
returns jsonb language plpgsql stable security definer set search_path to '' as $$
declare v_boards jsonb; v_photos jsonb;
begin
  if now() >= timestamptz '2026-12-21 00:00:00+07' then return jsonb_build_object('closed', true); end if;
  select coalesce(jsonb_agg(jsonb_set(x.b, '{rows}', coalesce((select jsonb_agg(r - 'photo') from jsonb_array_elements(x.b->'rows') r), '[]'::jsonb))), '[]'::jsonb)
    into v_boards
    from (select jo.live_board(c.id, 'real') b from jo.categories c
           where c.active and not c.results_published
             and exists (select 1 from jo.jscores j join jo.entries en on en.id = j.entry_id
                          where en.category_id = c.id and j.mode = 'real' and j.status = 'verified')) x
   where x.b is not null;
  select coalesce(jsonb_object_agg(y.entry_id, y.photo_path), '{}'::jsonb) into v_photos
    from (select distinct on (ea.entry_id) ea.entry_id, a.photo_path
            from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
           where jo.foto_photo_ok(a.id)
           order by ea.entry_id, a.sort) y;
  return jsonb_build_object('boards', v_boards, 'photos', v_photos);
end $$;
grant execute on function public.public_foto_feed() to anon, authenticated;
