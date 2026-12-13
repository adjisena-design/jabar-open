-- =====================================================================
--  13 Des 2026: Operator Musik Ritmik
--   - peran baru 'operator' (hanya konsol juri, hanya Ritmik, hanya halaman Musik)
--   - salinan MP3 tiap atlet x alat di bucket privat 'musik' (jo.rg_music)
--   - antrean musik per hari (Panel A/B bergantian), log putar, tandai masalah, ganti MP3 di venue
--   - tautan musik di musik.html dikunci (setelan rg_music_locked) setelah disalin
-- =====================================================================

alter table jo.staff drop constraint if exists staff_role_check;
alter table jo.staff add constraint staff_role_check check (role = any (array['owner','superadmin','admin','td','juri','pemantau','bendahara','asjur','verifikator','operator']));

create table if not exists jo.rg_music (
  entry_id uuid not null references jo.entries(id) on delete cascade,
  apparatus text not null,
  src_url text,
  kind text,                       -- file | folder | other
  drive_id text,
  path text,                       -- objek di bucket musik
  file_name text,
  bytes integer,
  mime text,
  duration_s numeric,
  status text not null default 'pending',   -- pending | ok | fail | pick
  note text,
  candidates jsonb,
  source text not null default 'drive',     -- drive | upload
  flagged boolean not null default false,
  flag_note text,
  flagged_by uuid references jo.staff(id),
  flagged_at timestamptz,
  attempts integer not null default 0,
  copied_at timestamptz,
  updated_at timestamptz not null default now(),
  updated_by uuid references jo.staff(id),
  primary key (entry_id, apparatus)
);
create table if not exists jo.rg_music_log (
  id bigserial primary key,
  at timestamptz not null default now(),
  entry_id uuid, apparatus text, action text not null, staff_id uuid, note text
);
create index if not exists rg_music_log_at on jo.rg_music_log (at desc);
revoke all on jo.rg_music, jo.rg_music_log from public, anon, authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('musik', 'musik', false, 26214400, array['audio/mpeg','audio/mp3','audio/mp4','audio/x-m4a','audio/aac','audio/wav','audio/x-wav','audio/wave','audio/ogg','audio/webm','application/octet-stream'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "jo: musik baca" on storage.objects;
create policy "jo: musik baca" on storage.objects for select to authenticated
  using (bucket_id = 'musik' and public.jo_is_staff(array['owner','superadmin','admin','td','operator']));
drop policy if exists "jo: musik unggah" on storage.objects;
create policy "jo: musik unggah" on storage.objects for insert to authenticated
  with check (bucket_id = 'musik' and (storage.foldername(name))[1] = 'ganti' and public.jo_is_staff(array['owner','superadmin','admin','td','operator']));

-- isi daftar salinan dari tautan pendaftar (atlet Ritmik aktif yang sudah masuk start list)
insert into jo.rg_music (entry_id, apparatus, src_url, kind, drive_id)
select e.id, a, nullif(trim(e.music->>a), ''),
       case when e.music->>a ilike '%/folders/%' then 'folder'
            when e.music->>a ilike '%drive.google.com%' then 'file' else 'other' end,
       coalesce(substring(e.music->>a from '/folders/([A-Za-z0-9_-]+)'), substring(e.music->>a from '/d/([A-Za-z0-9_-]+)'), substring(e.music->>a from '[?&]id=([A-Za-z0-9_-]+)'))
  from jo.entries e join jo.categories c on c.id = e.category_id, unnest(c.apparatus) a
 where c.discipline = 'RG' and e.status in ('aktif','dns') and e.session_id is not null
on conflict (entry_id, apparatus) do nothing;
update jo.rg_music set status = 'fail', note = 'Tautan musik kosong.' where src_url is null and status = 'pending';

-- ---------- login & me: izinkan operator di konsol juri (Ritmik saja) ----------
create or replace function public.console_juri_login(p_code text, p_group text)
 returns jsonb language plpgsql security definer set search_path to '' as $function$
declare v_uid uuid := auth.uid(); st jo.staff; v_fail integer; v_group text := upper(coalesce(p_group,''));
begin
  if v_uid is null then raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION'; end if;
  if v_group not in ('ART','RG','AER') then raise exception 'Pilih disiplin: Artistik, Ritmik, atau Aerobik.'; end if;
  perform jo.sim_autowipe();
  select count(*) into v_fail from jo.login_attempts where uid = v_uid and not ok and at > now() - interval '15 minutes';
  if v_fail >= 8 then
    return jsonb_build_object('ok', false, 'message', 'Terlalu banyak percobaan gagal. Tunggu 15 menit lalu coba lagi.');
  end if;
  select * into st from jo.staff where code_hash = jo.sha256(jo.norm_code(p_code)) and active;
  if st.id is null then
    insert into jo.login_attempts (uid, ok) values (v_uid, false);
    return jsonb_build_object('ok', false, 'message', 'Kode akses tidak dikenal atau sudah dinonaktifkan.');
  end if;
  if st.role not in ('owner','superadmin','td','asjur','verifikator','pemantau','operator') then
    insert into jo.login_attempts (uid, ok) values (v_uid, false);
    return jsonb_build_object('ok', false, 'message', 'Kode ini untuk konsol panitia, bukan konsol juri. Konsol juri memakai kode Asisten Juri, Verifikator Nilai, Operator Musik, atau TD.');
  end if;
  if st.role = 'operator' and v_group <> 'RG' then
    insert into jo.login_attempts (uid, ok) values (v_uid, false);
    return jsonb_build_object('ok', false, 'message', 'Kode Operator Musik hanya untuk Ritmik. Pilih kotak Ritmik.');
  end if;
  if (st.disc_group is not null and st.disc_group <> v_group)
     or (st.discipline is not null and jo.disc_group_of(st.discipline) <> v_group) then
    insert into jo.login_attempts (uid, ok) values (v_uid, false);
    return jsonb_build_object('ok', false, 'message', 'Kode ini untuk disiplin ' ||
      case coalesce(st.disc_group, jo.disc_group_of(st.discipline)) when 'ART' then 'Artistik' when 'RG' then 'Ritmik' else 'Aerobik' end
      || '. Pilih kotak disiplin yang sesuai.');
  end if;
  if st.is_dummy and not coalesce(jo.setting_bool('sim_enabled'), false) then
    return jsonb_build_object('ok', false, 'message', 'Kode simulasi sudah tidak berlaku. Pakai kode asisten juri atau verifikator Anda.');
  end if;
  insert into jo.login_attempts (uid, ok) values (v_uid, true);
  insert into jo.staff_sessions (uid, staff_id, expires_at, disc_group, console)
  values (v_uid, st.id, now() + case when st.is_dummy then interval '2 hours' else interval '14 hours' end, v_group, 'juri')
  on conflict (uid) do update set staff_id = excluded.staff_id, created_at = now(), expires_at = excluded.expires_at,
    disc_group = excluded.disc_group, console = 'juri', sim = false;
  update jo.staff set last_login_at = now() where id = st.id;
  if st.is_dummy then perform jo.sim_touch(); end if;
  perform jo.log(st.id, 'masuk_konsol_juri', 'staff', st.id::text, jsonb_build_object('disiplin', v_group));
  return jsonb_build_object('ok', true, 'staff', jo.staff_json(st) || jsonb_build_object('group', v_group));
end $function$;

create or replace function public.console_juri_me()
 returns jsonb language plpgsql security definer set search_path to '' as $function$
declare st jo.staff; g text;
begin
  perform jo.sim_autowipe();
  perform jo.practice_wipe();
  select * into st from jo.current_staff();
  if st.id is null then return null; end if;
  select disc_group into g from jo.staff_sessions where uid = auth.uid() and console = 'juri';
  if g is null or st.role not in ('owner','superadmin','td','asjur','verifikator','pemantau','operator') then return null; end if;
  return jo.staff_json(st) || jsonb_build_object('group', g,
    'full', jo.j_full(st), 'today', jo.j_day(), 'jmode', jo.j_mode_json(),
    'groups_today', (select coalesce(jsonb_agg(distinct jo.disc_group_of(x.discipline)), '[]'::jsonb) from jo.sessions x where x.day = jo.j_day()),
    'sim_enabled', coalesce(jo.setting_bool('sim_enabled'), false),
    'live_dummy_on', coalesce(jo.setting_bool('live_dummy_on'), false),
    'live_public_on', coalesce(jo.setting_bool('live_public_on'), true),
    'sim_toggle', (select ss.sim from jo.staff_sessions ss where ss.uid = auth.uid()),
    'sim_fixed', (select x.is_dummy from jo.staff x where x.id = st.id),
    'sim_live_locked', now() >= '2026-12-12 00:00:00+07'::timestamptz,
    'music_flags', case when g = 'RG' and st.role in ('owner','superadmin','td','operator','verifikator')
                        then (select count(*) from jo.rg_music m where m.flagged or m.status in ('fail','pick')) end);
end $function$;

-- ---------- hak halaman musik ----------
create or replace function jo.require_music()
 returns jo.staff language plpgsql security definer set search_path to '' as $function$
declare st jo.staff; g text;
begin
  st := jo.require_staff(array['owner','superadmin','td','operator']);
  select disc_group into g from jo.staff_sessions where uid = auth.uid() and console = 'juri';
  if g is distinct from 'RG' then raise exception 'Halaman musik hanya di konsol juri Ritmik.' using hint = 'ERR_FORBIDDEN'; end if;
  perform jo.check_discipline(st, 'RG');
  return st;
end $function$;

-- antrean satu hari: sesi Ritmik, atlet (urutan per alat), musik, kontak klub, putaran terakhir
create or replace function public.console_music_queue(p_day date default null)
 returns jsonb language plpgsql security definer set search_path to '' as $function$
declare st jo.staff; v_full boolean; v_day date;
begin
  st := jo.require_music();
  v_full := jo.j_full(st);
  v_day := case when v_full and p_day is not null then p_day else jo.j_day() end;
  return jsonb_build_object(
    'day', v_day, 'full', v_full, 'role', st.role,
    'days', (select coalesce(jsonb_agg(distinct x.day order by x.day), '[]'::jsonb) from jo.sessions x where x.discipline = 'RG' and (v_full or x.day = v_day)),
    'sessions', (select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name, 'title', x.title, 'panel', x.panel,
                     'start_time', x.start_time, 'end_time', x.end_time) order by x.start_time, x.panel, x.sort), '[]'::jsonb)
                   from jo.sessions x where x.discipline = 'RG' and x.day = v_day),
    'categories', (select coalesce(jsonb_agg(jsonb_build_object('id', c.id, 'name', c.name_id, 'level', c.level, 'apparatus', c.apparatus)), '[]'::jsonb)
                     from jo.categories c where c.discipline = 'RG' and exists (select 1 from jo.entries e join jo.sessions x on x.id = e.session_id
                       where e.category_id = c.id and x.day = v_day)),
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
          'entry_id', e.id, 'session_id', e.session_id, 'category_id', e.category_id, 'status', e.status,
          'name', jo.entry_name_mode(e.id, 'real'), 'club', jo.entry_club_label(e.id),
          'start_order', e.start_order, 'app_order', e.app_order,
          'athletes', (select coalesce(jsonb_agg(jsonb_build_object('id', a.id, 'name', a.full_name, 'has_photo', a.photo_thumb is not null) order by a.sort), '[]'::jsonb)
                         from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id where ea.entry_id = e.id),
          'contact', jsonb_build_object('name', s.contact_name, 'phone', s.contact_phone),
          'music', (select coalesce(jsonb_object_agg(m.apparatus, jsonb_build_object('status', m.status, 'path', m.path, 'file_name', m.file_name,
                       'bytes', m.bytes, 'mime', m.mime, 'source', m.source, 'note', m.note, 'flagged', m.flagged, 'flag_note', m.flag_note,
                       'src_url', m.src_url, 'updated_at', m.updated_at,
                       'played', (select max(l.at) from jo.rg_music_log l where l.entry_id = m.entry_id and l.apparatus = m.apparatus and l.action = 'play'))), '{}'::jsonb)
                     from jo.rg_music m where m.entry_id = e.id)
        )), '[]'::jsonb)
        from jo.entries e join jo.sessions x on x.id = e.session_id join jo.submissions s on s.id = e.submission_id
       where x.discipline = 'RG' and x.day = v_day and e.status in ('aktif','dns')));
end $function$;

create or replace function public.console_music_photos(p_ids uuid[])
 returns jsonb language plpgsql security definer set search_path to '' as $function$
begin
  perform jo.require_music();
  if coalesce(array_length(p_ids, 1), 0) > 30 then raise exception 'Terlalu banyak foto sekaligus.'; end if;
  return (select coalesce(jsonb_object_agg(a.id, a.photo_thumb), '{}'::jsonb) from jo.athletes a
           where a.id = any(p_ids) and a.photo_thumb is not null
             and exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories c on c.id = e.category_id
                          where ea.athlete_id = a.id and c.discipline = 'RG'));
end $function$;

-- log putar / berhenti / tandai masalah / batal tandai
create or replace function public.console_music_act(p_entry uuid, p_app text, p_action text, p_note text default null)
 returns jsonb language plpgsql security definer set search_path to '' as $function$
declare st jo.staff; v_app text := upper(trim(p_app)); m jo.rg_music;
begin
  st := jo.require_music();
  if p_action not in ('play','stop','done','flag','unflag') then raise exception 'Aksi tidak dikenal.'; end if;
  select * into m from jo.rg_music where entry_id = p_entry and apparatus = v_app;
  if m.entry_id is null then raise exception 'Musik atlet ini tidak ditemukan.'; end if;
  if p_action = 'flag' then
    if length(trim(coalesce(p_note, ''))) < 3 then raise exception 'Tulis masalahnya singkat.'; end if;
    update jo.rg_music set flagged = true, flag_note = trim(p_note), flagged_by = st.id, flagged_at = now(), updated_at = now()
     where entry_id = p_entry and apparatus = v_app;
  elsif p_action = 'unflag' then
    update jo.rg_music set flagged = false, flag_note = null, flagged_by = null, flagged_at = null, updated_at = now()
     where entry_id = p_entry and apparatus = v_app;
  end if;
  insert into jo.rg_music_log (entry_id, apparatus, action, staff_id, note) values (p_entry, v_app, p_action, st.id, nullif(trim(coalesce(p_note, '')), ''));
  if p_action in ('flag','unflag') then
    perform jo.log(st.id, 'musik_' || p_action, 'entry', p_entry::text, jsonb_build_object('alat', v_app, 'catatan', p_note));
  end if;
  return jsonb_build_object('ok', true);
end $function$;

-- ganti MP3 di venue (berkas sudah diunggah ke musik/ganti/...)
create or replace function public.console_music_replace(p_entry uuid, p_app text, p_path text, p_name text, p_bytes integer, p_mime text)
 returns jsonb language plpgsql security definer set search_path to '' as $function$
declare st jo.staff; v_app text := upper(trim(p_app)); m jo.rg_music;
begin
  st := jo.require_music();
  if p_path is null or p_path not like 'ganti/%' then raise exception 'Berkas tidak valid.'; end if;
  select * into m from jo.rg_music where entry_id = p_entry and apparatus = v_app;
  if m.entry_id is null then raise exception 'Musik atlet ini tidak ditemukan.'; end if;
  update jo.rg_music set path = p_path, file_name = p_name, bytes = p_bytes, mime = p_mime, source = 'upload', status = 'ok',
         note = null, flagged = false, flag_note = null, flagged_by = null, flagged_at = null, updated_at = now(), updated_by = st.id
   where entry_id = p_entry and apparatus = v_app;
  insert into jo.rg_music_log (entry_id, apparatus, action, staff_id, note)
  values (p_entry, v_app, 'upload', st.id, coalesce(p_name, '') || ' (sebelumnya: ' || coalesce(m.file_name, m.path, 'kosong') || ')');
  perform jo.log(st.id, 'musik_ganti_venue', 'entry', p_entry::text, jsonb_build_object('alat', v_app, 'lama', m.path, 'baru', p_path));
  return jsonb_build_object('ok', true);
end $function$;

grant execute on function public.console_music_queue(date), public.console_music_photos(uuid[]),
  public.console_music_act(uuid, text, text, text), public.console_music_replace(uuid, text, text, text, integer, text) to authenticated;
revoke execute on function public.console_music_queue(date), public.console_music_photos(uuid[]),
  public.console_music_act(uuid, text, text, text), public.console_music_replace(uuid, text, text, text, integer, text) from anon, public;

-- ---------------------------------------------------------------------
-- Revisi berikutnya 13 Des 2026 (sudah diterapkan di database; versi database yang berlaku):
--  * jo.j_day(): kode di setelan rg_preview_staff (TD Ritmik) melihat hari lomba Ritmik berikutnya sebelum harinya.
--  * jo.entries.app_order (urutan tampil per alat Ritmik) + jo.sessions.panel (A/B);
--    jo.jsheet_entries & jo.jsheet_others mengirim app_order; konsol-juri.js memakai urutan itu.
--  * console_music_queue: 'last' = aksi play/done/reset terakhir pada hari yang sama (uji coba tidak terbawa ke hari lomba).
--  * console_music_act: aksi tambahan 'reset'.
--  * jo.staff_create: peran 'operator' (otomatis Ritmik).
--  * public_music_set: ditolak bila setelan rg_music_locked = true.
--  * trigger jo.rg_music_sync: tautan diubah panitia -> salinan Drive ditandai untuk disalin ulang.
--  * music_job_claim / music_job_save: hanya service_role, dipakai Edge Function rg-music-copy
--    (kunci di jo.settings.rg_copy_key, tidak pernah di repo).
-- ---------------------------------------------------------------------
