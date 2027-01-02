-- =====================================================================
--  JABAR OPEN 2026 — sistem pendaftaran & operasional panitia
--  File setup Supabase. Jalankan SELURUH isi file ini di SQL Editor.
--  Aman dijalankan ulang (tabel "if not exists", fungsi "or replace").
-- =====================================================================

create extension if not exists pgcrypto with schema extensions;

create schema if not exists jo;
revoke all on schema jo from public;
do $$ begin
  execute 'revoke all on schema jo from anon, authenticated';
exception when others then null; end $$;

-- ---------------------------------------------------------------------
-- Pengaturan umum (key/value)
-- ---------------------------------------------------------------------
create table if not exists jo.settings (
  key        text primary key,
  value      jsonb not null,
  updated_at timestamptz not null default now(),
  updated_by uuid
);

-- ---------------------------------------------------------------------
-- Disiplin & kategori
-- ---------------------------------------------------------------------
create table if not exists jo.disciplines (
  code              text primary key,          -- MAG, WAG, RG, AER
  name_id           text not null,
  name_en           text not null,
  date_start        date,
  date_end          date,
  apparatus         jsonb not null default '[]'::jsonb,   -- [{code,id,en}]
  components        jsonb not null default '[]'::jsonb,   -- [{code,id,en}]
  contact_name      text,
  contact_phone     text,
  registration_open boolean not null default true,
  sort              integer not null default 0
);

create table if not exists jo.categories (
  id                   serial primary key,
  discipline           text not null references jo.disciplines(code),
  code                 text not null unique,
  level                text not null,
  age_label            text,
  division             text,
  name_id              text not null,
  name_en              text not null,
  gender               text not null check (gender in ('M','F','X')),
  birth_year_min       integer,
  birth_year_max       integer,
  entry_type           text not null default 'individual' check (entry_type in ('individual','pair')),
  fee                  integer not null,
  apparatus            text[] not null default '{}',
  max_per_club         integer,
  allow_priangan       boolean not null default true,
  medal_rule           jsonb not null default '{"type":"rank","places":3}'::jsonb,
  exhibition           boolean not null default false,
  active               boolean not null default true,
  sort                 integer not null default 0,
  scores_locked        boolean not null default false,
  results_published    boolean not null default false,
  results_published_at timestamptz,
  startlist_published  boolean not null default false,
  note                 text
);

-- ---------------------------------------------------------------------
-- Klub / sekolah / pengkab
-- ---------------------------------------------------------------------
create table if not exists jo.clubs (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  kind        text not null default 'klub' check (kind in ('klub','sekolah','pengkab','lainnya')),
  kab_kota    text,
  province    text,
  country     text not null default 'Indonesia',
  verified    boolean not null default false,
  merged_into uuid references jo.clubs(id),
  created_at  timestamptz not null default now(),
  created_via text
);
create unique index if not exists clubs_name_place_uq
  on jo.clubs (lower(name), lower(coalesce(kab_kota,'')), lower(country)) where merged_into is null;

-- ---------------------------------------------------------------------
-- Panitia (kode akses), sesi login, percobaan login
-- ---------------------------------------------------------------------
create table if not exists jo.staff (
  id            uuid primary key default gen_random_uuid(),
  name          text not null,
  role          text not null check (role in ('owner','superadmin','admin','juri')),
  discipline    text references jo.disciplines(code),     -- null = semua disiplin
  apparatus     text[],                                   -- juri: null = semua alat
  components    text[],                                   -- juri: null = semua komponen (D/E/A/PEN)
  code_hash     text not null unique,
  code_hint     text,
  active        boolean not null default true,
  note          text,
  created_at    timestamptz not null default now(),
  created_by    uuid,
  last_login_at timestamptz
);

create table if not exists jo.staff_sessions (
  uid        uuid primary key,
  staff_id   uuid not null references jo.staff(id) on delete cascade,
  created_at timestamptz not null default now(),
  expires_at timestamptz not null
);

create table if not exists jo.login_attempts (
  id  bigserial primary key,
  uid uuid,
  at  timestamptz not null default now(),
  ok  boolean not null
);

-- ---------------------------------------------------------------------
-- Pendaftaran (satu pengiriman = satu disiplin, maks 5 atlet)
-- ---------------------------------------------------------------------
create sequence if not exists jo.submission_seq;

create table if not exists jo.submissions (
  id                uuid primary key default gen_random_uuid(),
  code              text not null unique,
  token             text not null,
  discipline        text not null references jo.disciplines(code),
  registrant_type   text not null check (registrant_type in ('individu','klub')),
  contact_name      text not null,
  contact_email     text not null,
  contact_phone     text not null,
  contact_role      text,
  club_id           uuid references jo.clubs(id),
  payment_method    text not null default 'qris' check (payment_method in ('qris','manual')),
  base_amount       integer not null default 0,
  priangan_amount   integer not null default 0,
  unique_code       integer not null default 0,
  total_amount      integer not null default 0,
  status            text not null default 'menunggu_pembayaran'
                    check (status in ('menunggu_pembayaran','menunggu_verifikasi','lunas','perlu_perbaikan','dibatalkan')),
  proof_path        text,
  proof_uploaded_at timestamptz,
  paid_amount       integer,
  paid_at           timestamptz,
  verified_by       uuid references jo.staff(id),
  verified_at       timestamptz,
  verify_note       text,
  cancel_reason     text,
  consents          jsonb not null default '{}'::jsonb,
  lang              text not null default 'id',
  auth_uid          uuid,
  created_at        timestamptz not null default now(),
  updated_at        timestamptz not null default now()
);
create index if not exists submissions_status_idx on jo.submissions(status);
create index if not exists submissions_total_idx on jo.submissions(total_amount);

create table if not exists jo.athletes (
  id                uuid primary key default gen_random_uuid(),
  submission_id     uuid not null references jo.submissions(id) on delete cascade,
  athlete_no        text unique,
  full_name         text not null,
  gender            text not null check (gender in ('M','F')),
  birth_date        date not null,
  nationality       text not null default 'WNI' check (nationality in ('WNI','WNA')),
  country           text not null default 'Indonesia',
  province          text,
  kab_kota          text,
  id_doc_path       text,
  photo_path        text,
  guardian_name     text,
  guardian_phone    text,
  guardian_email    text,
  guardian_relation text,
  doc_status        text not null default 'menunggu' check (doc_status in ('menunggu','valid','tidak_valid')),
  doc_note          text,
  doc_verified_by   uuid references jo.staff(id),
  doc_verified_at   timestamptz,
  ticket_code       text not null unique,
  sort              integer not null default 0,
  created_at        timestamptz not null default now()
);
create index if not exists athletes_sub_idx on jo.athletes(submission_id);

create table if not exists jo.sessions (
  id         serial primary key,
  discipline text not null references jo.disciplines(code),
  name       text not null,
  day        date,
  start_time time,
  sort       integer not null default 0
);

create table if not exists jo.entries (
  id                 uuid primary key default gen_random_uuid(),
  submission_id      uuid not null references jo.submissions(id) on delete cascade,
  category_id        integer not null references jo.categories(id),
  fee                integer not null,
  priangan_requested boolean not null default false,
  priangan_fee       integer not null default 0,
  priangan_status    text not null default 'tidak' check (priangan_status in ('tidak','menunggu','disetujui','ditolak')),
  priangan_note      text,
  session_id         integer references jo.sessions(id) on delete set null,
  group_no           integer,
  start_order        integer,
  status             text not null default 'aktif' check (status in ('aktif','dns','dibatalkan')),
  created_at         timestamptz not null default now()
);
create index if not exists entries_cat_idx on jo.entries(category_id);
create index if not exists entries_sub_idx on jo.entries(submission_id);

create table if not exists jo.entry_athletes (
  entry_id   uuid not null references jo.entries(id) on delete cascade,
  athlete_id uuid not null references jo.athletes(id) on delete cascade,
  cert_code  text not null unique,
  primary key (entry_id, athlete_id)
);
create index if not exists entry_athletes_ath_idx on jo.entry_athletes(athlete_id);

-- ---------------------------------------------------------------------
-- Penilaian
-- ---------------------------------------------------------------------
create table if not exists jo.scores (
  id         bigserial primary key,
  entry_id   uuid not null references jo.entries(id) on delete cascade,
  apparatus  text not null,
  component  text not null check (component in ('D','E','A','PEN','FINAL')),
  staff_id   uuid not null references jo.staff(id),
  value      numeric(7,3) not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (entry_id, apparatus, component, staff_id)
);

create table if not exists jo.score_log (
  id         bigserial primary key,
  at         timestamptz not null default now(),
  entry_id   uuid,
  apparatus  text,
  component  text,
  judge_id   uuid,
  old_value  numeric(7,3),
  new_value  numeric(7,3),
  changed_by uuid,
  action     text not null,
  reason     text
);

-- ---------------------------------------------------------------------
-- Keuangan: mutasi masuk (impor dari laporan GoBiz / bank)
-- ---------------------------------------------------------------------
create table if not exists jo.mutations (
  id            bigserial primary key,
  imported_at   timestamptz not null default now(),
  imported_by   uuid references jo.staff(id),
  batch         text,
  trx_time      timestamptz,
  amount        integer not null,
  reference     text,
  description   text,
  raw           jsonb,
  submission_id uuid references jo.submissions(id),
  match_status  text not null default 'belum' check (match_status in ('belum','otomatis','manual','abaikan'))
);
create unique index if not exists mutations_dedupe_uq
  on jo.mutations (coalesce(reference,''), amount, coalesce(trx_time, 'epoch'::timestamptz));

-- ---------------------------------------------------------------------
-- Log & email
-- ---------------------------------------------------------------------
create table if not exists jo.audit (
  id          bigserial primary key,
  at          timestamptz not null default now(),
  staff_id    uuid references jo.staff(id),
  action      text not null,
  target_type text,
  target_id   text,
  detail      jsonb not null default '{}'::jsonb
);
create index if not exists audit_target_idx on jo.audit(target_type, target_id);

create table if not exists jo.outbox (
  id            bigserial primary key,
  created_at    timestamptz not null default now(),
  kind          text not null,
  submission_id uuid references jo.submissions(id) on delete set null,
  to_email      text not null,
  cc            text,
  subject       text not null,
  html          text not null,
  status        text not null default 'pending' check (status in ('pending','sending','sent','error')),
  attempts      integer not null default 0,
  claimed_at    timestamptz,
  sent_at       timestamptz,
  last_error    text
);
create index if not exists outbox_status_idx on jo.outbox(status);

create table if not exists jo.rate_events (
  id     bigserial primary key,
  uid    uuid,
  action text not null,
  at     timestamptz not null default now()
);

-- ---------------------------------------------------------------------
-- v3 (12 Okt 2026): beregu Artistik & musik Ritmik
--   * Beregu: pendaftaran terpisah (registrant_type 'beregu'), satu tim per
--     pendaftaran, 1–6 pesenam. Anggota bisa atlet perorangan (ditautkan ke
--     entrinya) atau "khusus beregu" (entri team_only: dinilai, tidak diperingkat).
--   * Musik Ritmik: tautan Google Drive per entri, boleh diganti satu kali
--     sampai start list kategorinya terbit; panitia memeriksa tautan.
-- ---------------------------------------------------------------------
alter table jo.submissions drop constraint if exists submissions_registrant_type_check;
alter table jo.submissions add constraint submissions_registrant_type_check
  check (registrant_type in ('individu','klub','beregu'));

alter table jo.entries add column if not exists team_only        boolean not null default false;
alter table jo.entries add column if not exists music_url        text;
alter table jo.entries add column if not exists music_status     text not null default 'tidak_perlu';
alter table jo.entries add column if not exists music_note       text;
alter table jo.entries add column if not exists music_changes    integer not null default 0;
alter table jo.entries add column if not exists music_updated_at timestamptz;
alter table jo.entries add column if not exists music_checked_by uuid references jo.staff(id);
alter table jo.entries add column if not exists music_checked_at timestamptz;
alter table jo.entries drop constraint if exists entries_music_status_check;
alter table jo.entries add constraint entries_music_status_check
  check (music_status in ('tidak_perlu','belum','menunggu','ok','tidak_bisa'));
-- entri Ritmik lama tanpa tautan musik: tandai "belum"
update jo.entries e set music_status = 'belum'
  from jo.categories c
 where c.id = e.category_id and c.discipline = 'RG' and e.music_url is null and e.music_status = 'tidak_perlu';

create table if not exists jo.music_log (
  id        bigserial primary key,
  at        timestamptz not null default now(),
  entry_id  uuid not null references jo.entries(id) on delete cascade,
  action    text not null,          -- daftar, isi, ganti, perbaiki, ok, tidak_bisa
  old_url   text,
  new_url   text,
  staff_id  uuid references jo.staff(id),
  note      text
);
create index if not exists music_log_entry_idx on jo.music_log(entry_id);

create table if not exists jo.teams (
  id            uuid primary key default gen_random_uuid(),
  submission_id uuid not null unique references jo.submissions(id) on delete cascade,
  discipline    text not null references jo.disciplines(code),
  level         text not null,
  name          text not null,
  created_at    timestamptz not null default now()
);
create index if not exists teams_level_idx on jo.teams(discipline, level);

create table if not exists jo.team_members (
  team_id    uuid not null references jo.teams(id) on delete cascade,
  entry_id   uuid not null references jo.entries(id) on delete cascade,
  athlete_id uuid not null references jo.athletes(id) on delete cascade,
  team_only  boolean not null default false,
  cert_code  text not null unique,
  sort       integer not null default 0,
  primary key (team_id, entry_id)
);
create index if not exists team_members_entry_idx on jo.team_members(entry_id);

create table if not exists jo.team_levels (
  discipline   text not null references jo.disciplines(code),
  level        text not null,
  published    boolean not null default false,
  published_at timestamptz,
  primary key (discipline, level)
);

-- ---------------------------------------------------------------------
-- v5 (14 Okt 2026): peran TD, nomor WA panitia, chat, laporan masalah, pendaftaran juri
-- ---------------------------------------------------------------------
alter table jo.staff drop constraint if exists staff_role_check;
alter table jo.staff add constraint staff_role_check check (role in ('owner','superadmin','admin','td','juri','pemantau','bendahara'));
alter table jo.staff add column if not exists phone text;
alter table jo.clubs add column if not exists note text;

create table if not exists jo.chat_messages (
  id         bigserial primary key,
  room       text not null,              -- 'all' | 'disc:MAG' | 'dm:<uuid>:<uuid>' (urut)
  sender     uuid references jo.staff(id) on delete set null,
  sender_name text not null,
  body       text not null check (length(body) between 1 and 4000),
  created_at timestamptz not null default now()
);
create index if not exists chat_messages_room_idx on jo.chat_messages(room, id);

create table if not exists jo.chat_reads (
  staff_id uuid not null references jo.staff(id) on delete cascade,
  room     text not null,
  last_id  bigint not null default 0,
  primary key (staff_id, room)
);

create table if not exists jo.issues (
  id           bigserial primary key,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  reporter     uuid references jo.staff(id) on delete set null,
  reporter_name text not null,
  discipline   text references jo.disciplines(code),
  title        text not null,
  body         text,
  shot_path    text,
  status       text not null default 'baru' check (status in ('baru','diproses','selesai')),
  handled_by   uuid references jo.staff(id) on delete set null,
  resolved_at  timestamptz
);
create table if not exists jo.issue_comments (
  id         bigserial primary key,
  issue_id   bigint not null references jo.issues(id) on delete cascade,
  staff_id   uuid references jo.staff(id) on delete set null,
  staff_name text not null,
  body       text not null,
  created_at timestamptz not null default now()
);
create table if not exists jo.issue_reads (
  staff_id uuid not null references jo.staff(id) on delete cascade,
  issue_id bigint not null references jo.issues(id) on delete cascade,
  seen_at  timestamptz not null default now(),
  primary key (staff_id, issue_id)
);

create table if not exists jo.jury_applications (
  id          uuid primary key default gen_random_uuid(),
  created_at  timestamptz not null default now(),
  source      text not null default 'publik' check (source in ('publik','konsol')),
  auth_uid    uuid,
  full_name   text not null,
  phone       text not null,
  email       text,
  city        text,
  province    text,
  disciplines text[] not null,
  brevet      jsonb not null default '{}'::jsonb,   -- {"WAG":{"level":"Nasional","other":null}}
  cert_path   text,
  availability date[] not null default '{}',
  ktp_path    text,
  photo_path  text,
  note        text,
  status      text not null default 'baru' check (status in ('baru','disetujui','ditolak')),
  staff_id    uuid references jo.staff(id) on delete set null,
  reviewed_by uuid references jo.staff(id) on delete set null,
  reviewed_at timestamptz,
  review_note text
);

-- ---------------------------------------------------------------------
-- v6 (14 Okt 2026, revisi PDF): Priangan khusus Ritmik, musik per nomor,
--     dokumen atlet terpisah + BPJS TK, juri satu disiplin + BPJS TK
-- ---------------------------------------------------------------------
alter table jo.categories add column if not exists jabar_only boolean not null default false;
alter table jo.categories alter column allow_priangan set default false;
alter table jo.entries add column if not exists music jsonb not null default '{}'::jsonb;   -- {"FH":"https://drive…","BALL":"…"}
alter table jo.music_log add column if not exists apparatus text;
alter table jo.athletes add column if not exists akte_path text;
alter table jo.athletes add column if not exists ktp_path text;
alter table jo.athletes add column if not exists ijazah_path text;
alter table jo.athletes add column if not exists passport_path text;
alter table jo.athletes add column if not exists bpjs_path text;
alter table jo.athletes add column if not exists photo_thumb text;   -- pas foto kecil (data URL JPEG) untuk kartu atlet
alter table jo.jury_applications add column if not exists bpjs_path text;

-- 15 Okt 2026: jam tugas juri (di luar jam = hanya lihat). [{"date":"2026-12-13","from":"07:00","to":"12:00"}]; null = tanpa batas
alter table jo.staff add column if not exists access_windows jsonb;

-- ---------------------------------------------------------------------
-- FAQ (15 Okt 2026): dikelola panitia di konsol; publik hanya melihat status 'terbit'.
--   Tidak ada hapus permanen: butir lama diarsipkan, kategori dinonaktifkan.
-- ---------------------------------------------------------------------
create table if not exists jo.faq_categories (
  key      text primary key check (key ~ '^[a-z0-9-]{2,40}$'),
  name_id  text not null,
  name_en  text,
  sort     integer not null default 0,
  active   boolean not null default true
);
create table if not exists jo.faq_items (
  id         uuid primary key default gen_random_uuid(),
  category   text not null references jo.faq_categories(key),
  slug       text not null unique check (slug ~ '^[a-z0-9-]{2,60}$'),
  q_id       text not null,
  a_id       text not null,
  q_en       text,
  a_en       text,
  sort       integer not null default 0,
  status     text not null default 'draf' check (status in ('draf','terbit','arsip')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  updated_by text
);
create index if not exists faq_items_cat on jo.faq_items (category, sort);

-- v8 (15/10/2026): semua pendaftaran lewat klub (maks. 10 atlet), beregu menjadi bagian
-- pendaftaran klub. Bagian biaya beregu disimpan terpisah untuk buku besar.
alter table jo.submissions add column if not exists team_amount integer not null default 0;
-- satu pendaftaran klub boleh berisi lebih dari satu tim (level berbeda atau nama berbeda)
alter table jo.teams drop constraint if exists teams_submission_id_key;
create index if not exists teams_submission_idx on jo.teams(submission_id);

-- v9 (19/10/2026): notifikasi WhatsApp ke admin pendaftaran (lewat gateway, dikirim Apps Script)
create table if not exists jo.wa_recipients (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  phone       text not null,
  discipline  text references jo.disciplines(code),
  active      boolean not null default true,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create table if not exists jo.wa_outbox (
  id           bigserial primary key,
  created_at   timestamptz not null default now(),
  kind         text not null default 'digest',
  recipient_id uuid references jo.wa_recipients(id) on delete set null,
  to_phone     text not null,
  message      text not null,
  status       text not null default 'pending' check (status in ('pending','sending','sent','error')),
  attempts     integer not null default 0,
  claimed_at   timestamptz,
  sent_at      timestamptz,
  last_error   text
);
create index if not exists wa_outbox_status on jo.wa_outbox (status, id);

-- Semua tabel di skema jo: RLS aktif tanpa policy.
-- Akses hanya lewat fungsi (RPC) yang memeriksa hak.
do $$ declare t record; begin
  for t in select tablename from pg_tables where schemaname = 'jo' loop
    execute format('alter table jo.%I enable row level security', t.tablename);
  end loop;
end $$;
-- =====================================================================
--  Fungsi bantu internal (skema jo, tidak bisa dipanggil dari luar)
-- =====================================================================

create or replace function jo.rand_code(n integer, alphabet text default '23456789ABCDEFGHJKMNPQRSTUVWXYZ')
returns text language plpgsql volatile set search_path = '' as $$
declare r text := ''; b bytea := extensions.gen_random_bytes(n); i integer;
begin
  for i in 0..n-1 loop
    r := r || substr(alphabet, (get_byte(b, i) % length(alphabet)) + 1, 1);
  end loop;
  return r;
end $$;

create or replace function jo.sha256(t text) returns text
language sql immutable set search_path = '' as $$
  select encode(extensions.digest(t, 'sha256'), 'hex')
$$;

create or replace function jo.norm_code(t text) returns text
language sql immutable set search_path = '' as $$
  select regexp_replace(upper(coalesce(t,'')), '[^A-Z0-9]', '', 'g')
$$;

-- v9: nama orang, klub, dan tim: huruf pertama setiap kata dijadikan kapital.
-- Huruf lain dibiarkan seperti diketik, jadi kata yang ditulis kapital penuh
-- (mis. PPOP, DKI) dan bentuk seperti McDonald tetap. Apostrof tidak memulai
-- kata baru (Ma'ruf tetap Ma'ruf).
-- huruf kapital di awal setiap kata (setelah spasi, -, (, /, ., ')
create or replace function jo.cap_words(p text) returns text
language plpgsql immutable set search_path = '' as $$
declare s text := regexp_replace(btrim(coalesce(p, '')), '\s+', ' ', 'g'); r text := ''; c text; prev text := ' '; i integer;
begin
  if p is null then return null; end if;
  for i in 1 .. length(s) loop
    c := substr(s, i, 1);
    if prev in (' ', '-', '(', '/', '.', '''') and c <> upper(c) then c := upper(c); end if;
    r := r || c; prev := c;
  end loop;
  return r;
end $$;

-- nama orang: kata tanpa huruf kecil (mis. PUTU, DANILOVA) diturunkan dulu, lalu huruf awal kapital
create or replace function jo.name_case(p text) returns text
language sql immutable set search_path = '' as $$
  select case when p is null then null else jo.cap_words((
    select coalesce(string_agg(case when w ~ '[[:lower:]]' then w else lower(w) end, ' ' order by o), '')
    from regexp_split_to_table(regexp_replace(btrim(p), '\s+', ' ', 'g'), ' ') with ordinality as t(w, o))) end
$$;

-- nama klub/tim: singkatan dipertahankan; hanya nama yang seluruhnya huruf besar yang diturunkan
create or replace function jo.org_case(p text) returns text
language sql immutable set search_path = '' as $$
  select case when p is null then null
              when p ~ '[[:lower:]]' then jo.cap_words(p)
              else jo.cap_words(lower(p)) end
$$;

create or replace function jo.setting(k text) returns jsonb
language sql stable set search_path = '' as $$
  select value from jo.settings where key = k
$$;

create or replace function jo.setting_text(k text) returns text
language sql stable set search_path = '' as $$
  select value #>> '{}' from jo.settings where key = k
$$;

create or replace function jo.setting_int(k text) returns integer
language sql stable set search_path = '' as $$
  select (value #>> '{}')::integer from jo.settings where key = k
$$;

create or replace function jo.setting_bool(k text) returns boolean
language sql stable set search_path = '' as $$
  select (value #>> '{}')::boolean from jo.settings where key = k
$$;

-- Usia kompetisi = tahun kompetisi - tahun lahir (sesuai Undangan: "umur pada tahun kompetisi")
create or replace function jo.comp_age(p_birth date) returns integer
language sql stable set search_path = '' as $$
  select coalesce(jo.setting_int('event_year'), 2026) - extract(year from p_birth)::integer
$$;

create or replace function jo.is_minor(p_birth date) returns boolean
language sql stable set search_path = '' as $$
  select p_birth > (current_date - interval '18 years')::date
$$;

-- Alasan kategori tidak cocok (null = cocok)
create or replace function jo.category_mismatch(c jo.categories, p_gender text, p_birth date) returns text
language plpgsql stable set search_path = '' as $$
declare y integer := extract(year from p_birth)::integer;
begin
  if c.gender in ('M','F') and c.gender <> p_gender then
    return case when c.gender = 'M' then 'Kategori ini khusus putra' else 'Kategori ini khusus putri' end;
  end if;
  if c.birth_year_min is not null and y < c.birth_year_min then
    return format('Kategori ini untuk kelahiran %s ke atas', c.birth_year_min);
  end if;
  if c.birth_year_max is not null and y > c.birth_year_max then
    return format('Kategori ini untuk kelahiran %s ke bawah', c.birth_year_max);
  end if;
  return null;
end $$;

-- ---------------------------------------------------------------------
-- Panitia: sesi & hak akses
-- ---------------------------------------------------------------------
create or replace function jo.current_staff() returns jo.staff
language sql stable security definer set search_path = '' as $$
  select s.* from jo.staff s
  join jo.staff_sessions ss on ss.staff_id = s.id
  where ss.uid = auth.uid() and ss.expires_at > now() and s.active
  limit 1
$$;

create or replace function jo.require_staff(p_roles text[]) returns jo.staff
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  select * into st from jo.current_staff();
  if st.id is null then
    raise exception 'Sesi panitia berakhir. Masuk lagi dengan kode akses.' using hint = 'ERR_SESSION', errcode = '28000';
  end if;
  if p_roles is not null and not (st.role = any(p_roles)) then
    raise exception 'Kode akses Anda tidak memiliki izin untuk tindakan ini.' using hint = 'ERR_FORBIDDEN', errcode = '42501';
  end if;
  return st;
end $$;

create or replace function jo.check_discipline(st jo.staff, p_disc text) returns void
language plpgsql stable set search_path = '' as $$
begin
  if st.role in ('admin','td','juri','pemantau') and st.discipline is not null and st.discipline <> p_disc then
    raise exception 'Kode akses Anda hanya untuk disiplin %.', st.discipline using hint = 'ERR_FORBIDDEN', errcode = '42501';
  end if;
end $$;

-- Jam tugas juri (WIB). Di luar jam: konsol tetap bisa dibuka, tetapi hanya baca.
create or replace function jo.staff_window(st jo.staff) returns jsonb
language sql stable set search_path = '' as $$
  with w as (
    select (e->>'date')::date d, (e->>'from')::time f, (e->>'to')::time t
      from jsonb_array_elements(case when jsonb_typeof(st.access_windows) = 'array' then st.access_windows else '[]'::jsonb end) e
  ), n as (select (now() at time zone 'Asia/Jakarta') v)
  select case when st.role <> 'juri' or not exists (select 1 from w)
    then jsonb_build_object('limited', false, 'open', true)
    else jsonb_build_object('limited', true,
      'open', exists (select 1 from w, n where n.v >= w.d + w.f and n.v < w.d + w.t),
      'current', (select jsonb_build_object('date', w.d, 'from', to_char(w.f, 'HH24:MI'), 'to', to_char(w.t, 'HH24:MI'))
                    from w, n where n.v >= w.d + w.f and n.v < w.d + w.t order by w.d + w.f limit 1),
      'next', (select jsonb_build_object('date', w.d, 'from', to_char(w.f, 'HH24:MI'), 'to', to_char(w.t, 'HH24:MI'))
                 from w, n where w.d + w.f > n.v order by w.d + w.f limit 1))
  end
$$;

create or replace function jo.require_window(st jo.staff) returns void
language plpgsql stable set search_path = '' as $$
declare w jsonb := jo.staff_window(st);
begin
  if not (w->>'open')::boolean then
    raise exception '%', 'Di luar jam tugas Anda: konsol hanya bisa dilihat, nilai tidak bisa diisi.'
      || coalesce(' Jam tugas berikutnya: ' || to_char((w->'next'->>'date')::date, 'DD-MM-YYYY') || ' pukul '
         || (w->'next'->>'from') || '–' || (w->'next'->>'to') || ' WIB.', ' Tidak ada jam tugas lagi; hubungi admin.')
      using hint = 'ERR_WINDOW';
  end if;
end $$;

-- Validasi daftar jam tugas dari konsol: [{date, from, to}], urut, tanpa duplikat
create or replace function jo.norm_windows(p jsonb) returns jsonb
language plpgsql immutable set search_path = '' as $$
declare r jsonb := '[]'::jsonb; e jsonb; d date; f time; t time;
begin
  if p is null or jsonb_typeof(p) <> 'array' or jsonb_array_length(p) = 0 then return null; end if;
  if jsonb_array_length(p) > 40 then raise exception 'Jam tugas maksimal 40 baris.'; end if;
  for e in select * from jsonb_array_elements(p) loop
    begin
      d := (e->>'date')::date; f := (e->>'from')::time; t := (e->>'to')::time;
    exception when others then raise exception 'Isi tanggal dan jam tugas dengan lengkap.'; end;
    if d is null or f is null or t is null then raise exception 'Isi tanggal dan jam tugas dengan lengkap.'; end if;
    if t <= f then raise exception 'Jam selesai harus setelah jam mulai (%).', to_char(d, 'DD-MM-YYYY'); end if;
    r := r || jsonb_build_object('date', to_char(d, 'YYYY-MM-DD'), 'from', to_char(f, 'HH24:MI'), 'to', to_char(t, 'HH24:MI'));
  end loop;
  return (select jsonb_agg(x order by x->>'date', x->>'from') from jsonb_array_elements(r) x);
end $$;

create or replace function jo.staff_json(st jo.staff) returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'id', st.id, 'name', st.name, 'role', st.role, 'discipline', st.discipline,
    'apparatus', st.apparatus, 'components', st.components, 'code_hint', st.code_hint,
    'active', st.active, 'note', st.note, 'created_at', st.created_at, 'last_login_at', st.last_login_at, 'phone', st.phone,
    'access_windows', st.access_windows, 'window', jo.staff_window(st))
$$;

create or replace function jo.log(p_staff uuid, p_action text, p_type text, p_id text, p_detail jsonb default '{}'::jsonb)
returns void language sql volatile set search_path = '' as $$
  insert into jo.audit (staff_id, action, target_type, target_id, detail)
  values (p_staff, p_action, p_type, p_id, coalesce(p_detail, '{}'::jsonb));
$$;

-- ---------------------------------------------------------------------
-- Label klub & wilayah untuk sebuah entri
-- ---------------------------------------------------------------------
create or replace function jo.entry_club_label(p_entry uuid) returns text
language sql stable set search_path = '' as $$
  select coalesce(c.name, 'Perorangan')
  from jo.entries e join jo.submissions s on s.id = e.submission_id
  left join jo.clubs c on c.id = s.club_id
  where e.id = p_entry
$$;

create or replace function jo.entry_region(p_entry uuid) returns text
language sql stable set search_path = '' as $$
  select coalesce(c.kab_kota,
    (select a.kab_kota from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
      where ea.entry_id = e.id order by a.sort limit 1),
    c.country, 'Tidak diketahui')
  from jo.entries e join jo.submissions s on s.id = e.submission_id
  left join jo.clubs c on c.id = s.club_id
  where e.id = p_entry
$$;

create or replace function jo.entry_athletes_json(p_entry uuid) returns jsonb
language sql stable set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      'id', a.id, 'name', a.full_name, 'athlete_no', a.athlete_no, 'gender', a.gender)
      order by a.sort, a.full_name), '[]'::jsonb)
  from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
  where ea.entry_id = p_entry
$$;

-- ---------------------------------------------------------------------
-- Penilaian: rata-rata terpangkas & nilai per alat
-- ---------------------------------------------------------------------
create or replace function jo.trimmed_mean(v numeric[]) returns numeric
language plpgsql immutable set search_path = '' as $$
declare n integer := coalesce(array_length(v, 1), 0); s numeric := 0; mn numeric; mx numeric; x numeric;
begin
  if n = 0 then return null; end if;
  foreach x in array v loop s := s + x; end loop;
  if n >= 4 then
    select min(u), max(u) into mn, mx from unnest(v) u;
    return round((s - mn - mx) / (n - 2), 3);
  end if;
  return round(s / n, 3);
end $$;

create or replace function jo.apparatus_score(p_entry uuid, p_app text) returns numeric
language plpgsql stable set search_path = '' as $$
declare f numeric; d numeric; e numeric; a numeric; pen numeric; has boolean;
begin
  select value into f from jo.scores
   where entry_id = p_entry and apparatus = p_app and component = 'FINAL'
   order by updated_at desc limit 1;
  if f is not null then return f; end if;
  select jo.trimmed_mean(array_agg(value) filter (where component = 'D')),
         jo.trimmed_mean(array_agg(value) filter (where component = 'E')),
         jo.trimmed_mean(array_agg(value) filter (where component = 'A')),
         jo.trimmed_mean(array_agg(value) filter (where component = 'PEN')),
         bool_or(component in ('D','E','A'))
    into d, e, a, pen, has
    from jo.scores where entry_id = p_entry and apparatus = p_app;
  if not coalesce(has, false) then return null; end if;
  return round(coalesce(d,0) + coalesce(e,0) + coalesce(a,0) - coalesce(pen,0), 3);
end $$;

-- Hasil satu kategori. Aturan dari medal_rule:
--   places (medali 1-3), aa_places (peringkat serba bisa yang dihargai, 4-6 = medali mini),
--   apparatus_medals (medali 1-3 per alat), club_cap (maks. pesenam per klub untuk setiap penghargaan;
--   pesenam ke-3 dst. dari klub yang sama dilewati dan penghargaan turun ke pesenam berikutnya).
create or replace function jo.category_results(p_cat integer) returns jsonb
language plpgsql stable set search_path = '' as $$
declare c jo.categories; places integer; aa_places integer; cap integer; app_med boolean; res jsonb;
begin
  select * into c from jo.categories where id = p_cat;
  if c.id is null then return '[]'::jsonb; end if;
  places    := coalesce((c.medal_rule->>'places')::integer, 3);
  aa_places := greatest(places, coalesce((c.medal_rule->>'aa_places')::integer, places));
  cap       := nullif((c.medal_rule->>'club_cap')::integer, 0);
  app_med   := coalesce((c.medal_rule->>'apparatus_medals')::boolean, false);

  with e as (
    select en.id, (en.priangan_status = 'disetujui' and not en.team_only and not c.jabar_only) as pri, en.team_only as tonly,
           en.start_order, en.group_no, coalesce(s.club_id::text, en.id::text) as clubkey
    from jo.entries en join jo.submissions s on s.id = en.submission_id
    where en.category_id = p_cat and en.status = 'aktif' and s.status = 'lunas'
  ),
  ap as (select unnest(c.apparatus) as app),
  sc as (
    select e.id, e.tonly, e.clubkey, ap.app, jo.apparatus_score(e.id, ap.app) as score from e cross join ap
  ),
  apr as (
    select id, app, score, tonly, clubkey,
      case when score is not null then rank() over (partition by app, (score is null) order by score desc) end as arank,
      case when score is not null and not tonly
           then row_number() over (partition by app, clubkey, (score is null or tonly) order by score desc) end as club_n
    from sc
  ),
  apa as (
    -- peringkat penghargaan per alat (setelah batas per klub)
    select id, app, score, arank,
      case when score is not null and not tonly and (cap is null or club_n <= cap)
           then rank() over (partition by app, (score is null or tonly or (cap is not null and club_n > cap)) order by score desc) end as award
    from apr
  ),
  tot as (
    select id, round(sum(score), 3) as total, count(score) as n_scored,
      jsonb_object_agg(app, score) as scores,
      jsonb_object_agg(app, arank) as app_ranks,
      case when app_med then coalesce(jsonb_object_agg(app,
          case award when 1 then 'emas' when 2 then 'perak' when 3 then 'perunggu' end)
        filter (where award between 1 and 3), '{}'::jsonb) else '{}'::jsonb end as app_medals
    from apa group by id
  ),
  rk as (
    -- anggota "khusus beregu" dinilai tetapi tidak ikut peringkat perorangan
    select e.id, e.pri, e.tonly, e.clubkey, e.start_order, e.group_no, t.total, t.n_scored, t.scores, t.app_ranks, t.app_medals,
      case when t.total is not null and not e.tonly then rank() over (partition by (t.total is null or e.tonly) order by t.total desc) end as rnk,
      case when t.total is not null and not e.tonly
           then row_number() over (partition by e.clubkey, (t.total is null or e.tonly) order by t.total desc, e.start_order nulls last) end as club_n,
      case when e.pri and t.total is not null
           then rank() over (partition by (e.pri and t.total is not null) order by t.total desc) end as prnk
    from e join tot t on t.id = e.id
  ),
  rk2 as (
    select rk.*,
      case when rnk is not null and (cap is null or club_n <= cap)
           then rank() over (partition by (rnk is null or (cap is not null and club_n > cap)) order by total desc) end as award
    from rk
  )
  select coalesce(jsonb_agg(jsonb_build_object(
      'entry_id', rk.id,
      'athletes', jo.entry_athletes_json(rk.id),
      'club', jo.entry_club_label(rk.id),
      'region', jo.entry_region(rk.id),
      'start_order', rk.start_order,
      'group_no', rk.group_no,
      'total', rk.total,
      'n_scored', rk.n_scored,
      'scores', rk.scores,
      'app_ranks', rk.app_ranks,
      'rank', rk.rnk,
      'award_rank', case when rk.award <= aa_places then rk.award end,
      'capped', rk.rnk is not null and cap is not null and rk.club_n > cap and rk.rnk <= aa_places,
      'medal', case when c.exhibition or rk.award is null or rk.award > places then null
                    when rk.award = 1 then 'emas' when rk.award = 2 then 'perak' else 'perunggu' end,
      'mini', not c.exhibition and rk.award is not null and rk.award > places and rk.award <= aa_places,
      'app_medals', case when c.exhibition then '{}'::jsonb else rk.app_medals end,
      'team_only', rk.tonly,
      'priangan', rk.pri,
      'priangan_rank', rk.prnk,
      'priangan_medal', case when c.exhibition or rk.prnk is null or rk.prnk > places then null
                    when rk.prnk = 1 then 'emas' when rk.prnk = 2 then 'perak' else 'perunggu' end
    ) order by rk.rnk nulls last, rk.tonly, rk.start_order nulls last), '[]'::jsonb)
  into res
  from rk2 rk;
  return res;
end $$;

-- ---------------------------------------------------------------------
-- Beregu: nama dinormalkan (pencocokan anggota), total serba bisa satu entri,
-- dan peringkat tim per level (4 nilai serba bisa terbaik dari maks. 6 pesenam)
-- ---------------------------------------------------------------------
create or replace function jo.norm_name(t text) returns text
language sql immutable set search_path = '' as $$
  select regexp_replace(lower(coalesce(t,'')), '[^a-z0-9]+', '', 'g')
$$;

create or replace function jo.entry_total(p_entry uuid) returns numeric
language sql stable set search_path = '' as $$
  select round(sum(jo.apparatus_score(e.id, a)), 3)
    from jo.entries e join jo.categories c on c.id = e.category_id
    cross join lateral unnest(c.apparatus) a
   where e.id = p_entry
$$;

create or replace function jo.team_results(p_disc text, p_level text, p_with_codes boolean default false) returns jsonb
language plpgsql stable set search_path = '' as $$
declare res jsonb; v_count integer := coalesce(jo.setting_int('team_counting'), 4);
begin
  with t as (
    select tm.id, tm.name, tm.submission_id, s.code, coalesce(k.name, 'Perorangan') as club,
           coalesce(k.kab_kota, k.country) as region
      from jo.teams tm join jo.submissions s on s.id = tm.submission_id
      left join jo.clubs k on k.id = s.club_id
     where tm.discipline = p_disc and tm.level = p_level and s.status = 'lunas'
  ),
  m as (
    select x.team_id, x.entry_id, x.athlete_id, x.team_only, x.cert_code, x.sort,
           a.full_name, a.athlete_no, c.name_id as category,
           case when e.status = 'aktif' and es.status = 'lunas' then jo.entry_total(e.id) end as total
      from jo.team_members x
      join jo.entries e on e.id = x.entry_id
      join jo.submissions es on es.id = e.submission_id
      join jo.athletes a on a.id = x.athlete_id
      join jo.categories c on c.id = e.category_id
     where x.team_id in (select id from t)
  ),
  mr as (select m.*, row_number() over (partition by team_id order by total desc nulls last, sort) as rn from m),
  tt as (
    select team_id, round(sum(total) filter (where rn <= v_count and total is not null), 3) as team_total,
           count(total) as n_scored, count(*) as n_members
      from mr group by team_id
  ),
  rk as (
    select t.*, tt.team_total, tt.n_scored, tt.n_members,
      case when tt.team_total is not null then rank() over (partition by (tt.team_total is null) order by tt.team_total desc) end as rnk
      from t join tt on tt.team_id = t.id
  )
  select coalesce(jsonb_agg(jsonb_build_object(
      'team_id', rk.id, 'name', rk.name, 'club', rk.club, 'region', rk.region,
      'submission_id', case when p_with_codes then rk.submission_id end,
      'code', case when p_with_codes then rk.code end,
      'total', rk.team_total, 'rank', rk.rnk, 'trophy', rk.rnk is not null and rk.rnk <= 3,
      'n_scored', rk.n_scored, 'n_members', rk.n_members,
      'members', (select coalesce(jsonb_agg(jsonb_build_object(
          'athlete_id', mr.athlete_id, 'entry_id', mr.entry_id, 'name', mr.full_name, 'athlete_no', mr.athlete_no,
          'category', mr.category, 'team_only', mr.team_only, 'total', mr.total,
          'counted', mr.rn <= v_count and mr.total is not null,
          'cert_code', case when p_with_codes then mr.cert_code end) order by mr.rn), '[]'::jsonb)
        from mr where mr.team_id = rk.id)
    ) order by rk.rnk nulls last, rk.name), '[]'::jsonb)
  into res from rk;
  return res;
end $$;

-- Tabel perolehan medali dari kategori yang sudah dipublikasikan
create or replace function jo.medal_table(p_priangan boolean, p_published_only boolean default true) returns jsonb
language plpgsql stable set search_path = '' as $$
declare r jsonb;
begin
  with rows as (
    select c.discipline, x
    from jo.categories c
    cross join lateral jsonb_array_elements(jo.category_results(c.id)) x
    where c.active and not c.exhibition and (c.results_published or not p_published_only)
      and c.jabar_only = p_priangan   -- v6: tabel Priangan = kategori Ritmik Priangan saja
  ),
  m as (
    select discipline, x->>'club' as club, x->>'region' as region, x->>'medal' as medal
    from rows
    union all
    -- medali per alat
    select r.discipline, r.x->>'club', r.x->>'region', am.value
    from rows r cross join lateral jsonb_each_text(coalesce(r.x->'app_medals', '{}'::jsonb)) am
  ),
  m2 as (select * from m where medal is not null),
  by_club as (
    select club as label, min(region) as region,
      count(*) filter (where medal = 'emas') as emas,
      count(*) filter (where medal = 'perak') as perak,
      count(*) filter (where medal = 'perunggu') as perunggu,
      count(*) as total
    from m2 group by club
  ),
  by_region as (
    select region as label,
      count(*) filter (where medal = 'emas') as emas,
      count(*) filter (where medal = 'perak') as perak,
      count(*) filter (where medal = 'perunggu') as perunggu,
      count(*) as total
    from m2 group by region
  )
  select jsonb_build_object(
    'by_club', coalesce((select jsonb_agg(to_jsonb(b) order by b.emas desc, b.perak desc, b.perunggu desc, b.label) from by_club b), '[]'::jsonb),
    'by_region', coalesce((select jsonb_agg(to_jsonb(b) order by b.emas desc, b.perak desc, b.perunggu desc, b.label) from by_region b), '[]'::jsonb)
  ) into r;
  return r;
end $$;

-- ---------------------------------------------------------------------
-- Kode unik pembayaran: total harus unik di antara tagihan yang belum lunas
-- (dan sebisa mungkin juga unik terhadap yang sudah lunas)
-- ---------------------------------------------------------------------
create or replace function jo.pick_unique_code(p_base integer) returns integer
language plpgsql volatile set search_path = '' as $$
declare n integer;
begin
  perform pg_advisory_xact_lock(4242026);
  select g into n from generate_series(1, 999) g
   where not exists (select 1 from jo.submissions s
                      where s.status <> 'dibatalkan' and s.total_amount = p_base + g)
   order by random() limit 1;
  if n is null then
    select g into n from generate_series(1, 999) g
     where not exists (select 1 from jo.submissions s
                        where s.status in ('menunggu_pembayaran','menunggu_verifikasi','perlu_perbaikan')
                          and s.total_amount = p_base + g)
     order by random() limit 1;
  end if;
  if n is null then
    raise exception 'Kode unik pembayaran habis untuk nominal ini. Hubungi panitia.' using hint = 'ERR_UNIQUE_CODE';
  end if;
  return n;
end $$;

create or replace function jo.touch_updated_at() returns trigger
language plpgsql set search_path = '' as $$
begin new.updated_at := now(); return new; end $$;

drop trigger if exists submissions_touch on jo.submissions;
create trigger submissions_touch before update on jo.submissions
  for each row execute function jo.touch_updated_at();

-- Status buka/tutup pendaftaran yang berlaku sekarang.
-- Sakelar manual (setting registration_open) adalah dasar. Jadwal reg_close_at / reg_reopen_at
-- yang sudah lewat dan lebih baru dari perubahan sakelar terakhir menimpa sakelar (yang terakhir menang).
-- Batas pendaftaran (registration_deadline) dicek terpisah oleh pemanggil.
create or replace function jo.reg_is_open() returns boolean
language sql stable set search_path = '' as $$
  with s as (
    select coalesce((select (value #>> '{}')::boolean from jo.settings where key = 'registration_open'), false) as man,
           coalesce((select updated_at from jo.settings where key = 'registration_open'), '-infinity'::timestamptz) as at,
           (select nullif(value #>> '{}', '')::timestamptz from jo.settings where key = 'reg_close_at') as c,
           (select nullif(value #>> '{}', '')::timestamptz from jo.settings where key = 'reg_reopen_at') as o)
  select coalesce((select e.v from (values (s.c, false), (s.o, true)) e(t, v)
                    where e.t is not null and e.t <= now() and e.t > s.at order by e.t desc limit 1), s.man)
    from s
$$;

-- Waktu pendaftaran dibuka kembali (hanya bila sekarang tertutup dan jadwal buka masih di depan).
create or replace function jo.reg_reopen_at() returns timestamptz
language sql stable set search_path = '' as $$
  select case when not jo.reg_is_open() and o > now() then o end
    from (select (select nullif(value #>> '{}', '')::timestamptz from jo.settings where key = 'reg_reopen_at') as o) x
$$;
-- =====================================================================
--  Email: dibuat di database, dikirim oleh Google Apps Script (Gmail)
--  yang mengambil antrean (jo.outbox) secara berkala.
-- =====================================================================

create or replace function jo.h(t text) returns text
language sql immutable set search_path = '' as $$
  select replace(replace(replace(replace(replace(coalesce(t,''),
    '&','&amp;'), '<','&lt;'), '>','&gt;'), '"','&quot;'), '''','&#39;')
$$;

create or replace function jo.tr(l text, id text, en text) returns text
language sql immutable set search_path = '' as $$
  select case when l = 'en' then en else id end
$$;

create or replace function jo.fmt_rp(n integer) returns text
language sql immutable set search_path = '' as $$
  select 'Rp' || replace(to_char(coalesce(n,0), 'FM999,999,999,999'), ',', '.')
$$;

create or replace function jo.site_url() returns text
language sql stable set search_path = '' as $$
  select rtrim(coalesce(jo.setting_text('site_url'), 'https://gimnastikjabaropen2026.com/'), '/') || '/'
$$;

create or replace function jo.status_link(p_code text, p_token text) returns text
language sql stable set search_path = '' as $$
  select jo.site_url() || 'status.html?k=' || p_code || '&t=' || p_token
$$;

create or replace function jo.email_layout(p_title text, p_body text, p_lang text) returns text
language sql stable set search_path = '' as $$
  select
  '<!doctype html><html><body style="margin:0;padding:0;background:#f4f6fa;font-family:Arial,Helvetica,sans-serif;color:#34476a">'
  || '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f4f6fa;padding:24px 0"><tr><td align="center">'
  || '<table role="presentation" width="600" cellpadding="0" cellspacing="0" style="max-width:600px;width:100%;background:#ffffff;border-radius:10px;overflow:hidden">'
  || '<tr><td style="background:#13284a;padding:22px 28px 22px;color:#ffffff">'
  || '<table role="presentation" cellpadding="0" cellspacing="0" style="margin:0 0 16px"><tr>'
  || '<td style="vertical-align:middle;padding:0 14px 0 0"><img src="' || jo.h(jo.site_url() || 'assets/img/brand/jabar-open-white.png') || '" alt="Jabar Open" width="74" height="50" style="display:block;border:0;height:50px;width:auto"></td>'
  || '<td style="vertical-align:middle;padding:0 14px 0 0;border-left:1px solid #5a73a0;height:40px">&nbsp;</td>'
  || '<td style="vertical-align:middle"><img src="' || jo.h(jo.site_url() || 'assets/img/brand/gi-jabar-white.png') || '" alt="Gimnastik Indonesia Jawa Barat" width="80" height="38" style="display:block;border:0;height:38px;width:auto"></td>'
  || '</tr></table>'
  || '<div style="font-size:13px;color:#e4c87d">' || jo.h(coalesce(jo.setting_text('event_name'),'Jabar Open 2026')) || '</div>'
  || '<div style="font-size:21px;font-weight:bold;margin-top:4px">' || jo.h(p_title) || '</div></td></tr>'
  || '<tr><td style="height:4px;background:#e4c87d"></td></tr>'
  || '<tr><td style="padding:26px 28px;font-size:15px;line-height:1.6">' || p_body || '</td></tr>'
  || '<tr><td style="padding:18px 28px;background:#f4f6fa;font-size:12px;color:#5b6b88;line-height:1.5">'
  || jo.h(coalesce(jo.setting_text('event_name'),'Jabar Open 2026')) || ' &middot; Gimnastik Indonesia (GI) Jawa Barat<br>'
  || jo.tr(p_lang, 'Pertanyaan: ', 'Questions: ') || jo.h(coalesce(jo.setting_text('contact_email'),'')) || '<br>'
  || case when coalesce(jo.setting_text('pm_email'),'') <> '' then
       jo.tr(p_lang, 'Permintaan khusus atau belum ada balasan: Project Manager, ', 'Special requests or no reply yet: Project Manager, ')
       || jo.h(jo.setting_text('pm_email')) || '<br>' else '' end
  || jo.tr(p_lang, 'Email ini dikirim otomatis. Simpan email ini sebagai bukti pendaftaran.',
                   'This email was sent automatically. Keep it as your registration record.')
  || '</td></tr></table></td></tr></table></body></html>'
$$;

create or replace function jo.email_button(p_url text, p_label text) returns text
language sql immutable set search_path = '' as $$
  select '<p style="margin:22px 0"><a href="' || jo.h(p_url) || '" style="display:inline-block;background:#2c4c7b;color:#ffffff;text-decoration:none;font-weight:bold;padding:12px 22px;border-radius:999px">'
    || jo.h(p_label) || '</a></p>'
$$;

-- Tautan unduh AIC langsung (halaman status mengunduh otomatis; hanya berfungsi bila lunas)
create or replace function jo.aic_link(p_code text, p_token text, p_which text) returns text
language sql stable set search_path = '' as $$
  select jo.status_link(p_code, p_token) || '&aic=' || p_which
$$;

create or replace function jo.email_aic_links(p_sub uuid, p_lang text) returns text
language sql stable set search_path = '' as $$
  select '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="border-collapse:collapse;margin:8px 0 4px">'
    || coalesce(string_agg(
      '<tr><td style="padding:8px 0;border-bottom:1px solid #e2e8f1"><b>' || jo.h(a.full_name) || '</b>'
      || '<div style="font-size:13px;color:#5b6b88">' || jo.h(coalesce(a.athlete_no,'')) || '</div></td>'
      || '<td style="padding:8px 0;border-bottom:1px solid #e2e8f1;text-align:right">'
      || '<a href="' || jo.h(jo.aic_link(s.code, s.token, a.id::text)) || '" style="color:#2c4c7b;font-weight:bold">'
      || jo.tr(p_lang,'Unduh AIC','Download AIC') || '</a></td></tr>', '' order by a.sort), '')
    || '</table>'
  from jo.submissions s join jo.athletes a on a.submission_id = s.id
  where s.id = p_sub and a.ticket_code is not null
$$;

-- Ringkasan atlet & kategori untuk email
create or replace function jo.email_roster(p_sub uuid, p_lang text) returns text
language sql stable set search_path = '' as $$
  select '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="border-collapse:collapse;margin:8px 0 4px">'
    || coalesce(string_agg(
      '<tr><td style="padding:8px 0;border-bottom:1px solid #e2e8f1;vertical-align:top"><b>' || jo.h(a.full_name) || '</b>'
      || '<div style="font-size:13px;color:#5b6b88">' || jo.h(coalesce(a.athlete_no,'')) || '</div>'
      || case when a.nationality = 'WNI' and a.bpjs_path is null then '<div style="font-size:12px;color:#9a6200">'
           || jo.tr(p_lang, 'BPJS Ketenagakerjaan belum diunggah: bawa ke meja panitia di venue sebelum bertanding.',
                            'BPJS Ketenagakerjaan not uploaded: bring it to the committee desk at the venue before competing.') || '</div>' else '' end
      || '</td>'
      || '<td style="padding:8px 0;border-bottom:1px solid #e2e8f1;text-align:right;font-size:13px;vertical-align:top">'
      || coalesce((select string_agg(jo.h(case when p_lang = 'en' then c.name_en else c.name_id end), '<br>')
                   from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id
                   join jo.categories c on c.id = e.category_id
                   where ea.athlete_id = a.id and e.status <> 'dibatalkan'), '')
      || '</td></tr>', '' order by a.sort), '')
    || '</table>'
  from jo.athletes a where a.submission_id = p_sub
$$;

-- Ringkasan tim beregu untuk email
create or replace function jo.email_team(p_sub uuid, p_lang text) returns text
language sql stable set search_path = '' as $$
  select string_agg('<p style="margin:10px 0 2px"><b>' || jo.tr(p_lang, 'Beregu: ', 'Team: ') || jo.h(t.name) || '</b> &middot; '
    || jo.h(case when p_lang = 'en' then d.name_en else d.name_id end) || ' ' || jo.h(t.level) || '</p>'
    || '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="border-collapse:collapse;margin:4px 0">'
    || coalesce((select string_agg(
         '<tr><td style="padding:7px 0;border-bottom:1px solid #e2e8f1"><b>' || jo.h(a.full_name) || '</b>'
         || '<div style="font-size:13px;color:#5b6b88">' || jo.h(coalesce(a.athlete_no,'')) || '</div></td>'
         || '<td style="padding:7px 0;border-bottom:1px solid #e2e8f1;text-align:right;font-size:13px">'
         || case when m.team_only then jo.tr(p_lang,'Khusus beregu','Team only') else jo.tr(p_lang,'Juga perorangan','Also individual') end
         || '<br><span style="color:#5b6b88">' || jo.h(case when p_lang = 'en' then c.name_en else c.name_id end) || '</span></td></tr>', '' order by m.sort)
       from jo.team_members m join jo.athletes a on a.id = m.athlete_id
       join jo.entries e on e.id = m.entry_id join jo.categories c on c.id = e.category_id
       where m.team_id = t.id), '')
    || '</table>', '' order by t.level, t.name)
  from jo.teams t join jo.disciplines d on d.code = t.discipline
  where t.submission_id = p_sub
$$;

create or replace function jo.queue_email(p_sub uuid, p_kind text, p_to text, p_cc text, p_subject text, p_html text)
returns void language sql volatile set search_path = '' as $$
  insert into jo.outbox (kind, submission_id, to_email, cc, subject, html)
  values (p_kind, p_sub, p_to, nullif(p_cc,''), p_subject, p_html);
$$;

create or replace function jo.queue_registration_email(p_sub uuid) returns void
language plpgsql volatile set search_path = '' as $$
declare s jo.submissions; d jo.disciplines; l text; body text; link text;
begin
  select * into s from jo.submissions where id = p_sub;
  select * into d from jo.disciplines where code = s.discipline;
  l := s.lang;
  link := jo.status_link(s.code, s.token);
  body := '<p>' || jo.tr(l, 'Halo ', 'Hello ') || jo.h(s.contact_name) || ',</p>'
    || '<p>' || jo.tr(l, 'Pendaftaran ', 'Your ')
    || jo.h(case when l = 'en' then d.name_en else d.name_id end)
    || jo.tr(l, ' sudah kami terima. Kode pendaftaran Anda:', ' registration has been received. Your registration code:')
    || '</p><p style="font-size:22px;font-weight:bold;letter-spacing:1px;margin:6px 0 14px">' || jo.h(s.code) || '</p>'
    || jo.email_roster(s.id, l) || coalesce(jo.email_team(s.id, l), '')
    || '<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="margin:14px 0;font-size:14px">'
    || case when s.base_amount - s.team_amount > 0 then '<tr><td style="padding:3px 0">' || jo.tr(l,'Biaya pendaftaran','Entry fees') || '</td><td align="right">' || jo.fmt_rp(s.base_amount - s.team_amount) || '</td></tr>' else '' end
    || case when s.team_amount > 0 then '<tr><td style="padding:3px 0">' || jo.tr(l,'Biaya beregu','Team fees') || '</td><td align="right">' || jo.fmt_rp(s.team_amount) || '</td></tr>' else '' end
    || case when s.priangan_amount > 0 then '<tr><td style="padding:3px 0">' || jo.tr(l,'Kategori Priangan','Priangan category') || '</td><td align="right">' || jo.fmt_rp(s.priangan_amount) || '</td></tr>' else '' end
    || case when s.unique_code > 0 then '<tr><td style="padding:3px 0">' || jo.tr(l,'Kode unik','Unique code') || '</td><td align="right">' || jo.fmt_rp(s.unique_code) || '</td></tr>' else '' end
    || '<tr><td style="padding:10px 0 0;font-weight:bold;font-size:16px">' || jo.tr(l,'Total yang harus dibayar','Total to pay') || '</td>'
    || '<td align="right" style="padding:10px 0 0;font-weight:bold;font-size:20px;color:#13284a">' || jo.fmt_rp(s.total_amount) || '</td></tr></table>';
  if s.payment_method = 'qris' then
    body := body || '<p>' || jo.tr(l,
      'Bayar lewat QRIS Jabar Open 2026 yang tampil di halaman status, lalu ketik nominal <b>tepat ',
      'Pay with the Jabar Open 2026 QRIS shown on the status page and type the <b>exact amount ')
      || jo.fmt_rp(s.total_amount) || '</b>. '
      || jo.tr(l,'Tiga digit terakhir adalah kode unik yang mencocokkan pembayaran Anda dengan pendaftaran ini. Setelah membayar, unggah bukti pembayaran di halaman status.',
                 'The last three digits are a unique code that matches your payment to this registration. After paying, upload the payment proof on the status page.')
      || '</p><p style="background:#fdf3dc;border-left:4px solid #e4c87d;padding:10px 14px"><b>'
      || case when coalesce(jo.rule_int('proof_minutes'), 15) > 0 then
           jo.tr(l,'Penting: unggah bukti bayar paling lambat ' || jo.rule_int('proof_minutes') || ' menit setelah mendaftar',
                   'Important: upload the payment proof within ' || jo.rule_int('proof_minutes') || ' minutes of registering')
           || '</b> (' || to_char(s.created_at at time zone 'Asia/Jakarta' + make_interval(mins => jo.rule_int('proof_minutes')), 'HH24:MI') || ' WIB). '
           || jo.tr(l,'Bila tidak, pendaftaran ini dihapus otomatis dan Anda perlu mendaftar ulang.',
                      'Otherwise this registration is deleted automatically and you will need to register again.')
         else jo.tr(l,'Penting: segera unggah bukti bayar setelah membayar.','Important: upload the payment proof right after paying.') || '</b>'
         end || '</p>';
  else
    body := body || '<p>' || jo.tr(l,
      'Pendaftaran atlet internasional dibayar terpisah. Panitia akan menghubungi Anda melalui email ini untuk cara pembayaran.',
      'International registrations are paid separately. The committee will contact you at this email with payment instructions.')
      || '</p>';
  end if;
  body := body || jo.email_button(link, jo.tr(l,'Buka halaman status','Open status page'))
    || '<p style="font-size:13px;color:#5b6b88">' || jo.tr(l,'Batas pembayaran: ','Payment deadline: ')
    || jo.h(coalesce(jo.setting_text('payment_deadline_label'), '12 November 2026')) || '<br>'
    || jo.tr(l,'Simpan tautan di atas. Siapa pun yang memegang tautan ini dapat melihat data pendaftaran Anda.',
               'Keep the link above private. Anyone with it can see your registration details.')
    || '</p>';
  perform jo.queue_email(s.id, 'pendaftaran', s.contact_email, null,
    jo.tr(l,'Pendaftaran diterima — ','Registration received — ') || s.code,
    jo.email_layout(jo.tr(l,'Pendaftaran diterima','Registration received'), body, l));
end $$;

create or replace function jo.queue_paid_email(p_sub uuid) returns void
language plpgsql volatile set search_path = '' as $$
declare s jo.submissions; l text; body text; cc text; v_upd text;
begin
  select * into s from jo.submissions where id = p_sub;
  l := s.lang;
  -- 7 Nov 2026: atlet yang berkas AIC-nya diganti panitia sejak email AIC terakhir
  select string_agg(jo.h(a.full_name) || coalesce(' (' || jo.h(a.athlete_no) || ')', ''), ', ' order by a.sort) into v_upd
    from jo.athletes a where a.submission_id = s.id and a.aic_update_pending;
  if coalesce(jo.setting_bool('email_guardians'), true) then
    select string_agg(distinct lower(a.guardian_email), ',') into cc
      from jo.athletes a where a.submission_id = s.id and a.guardian_email is not null
       and lower(a.guardian_email) <> lower(s.contact_email);
  end if;
  body := '<p>' || jo.tr(l,'Halo ','Hello ') || jo.h(s.contact_name) || ',</p>'
    || case when v_upd is not null then
         '<p style="background:#fbf4e1;border-left:4px solid #e4c87d;padding:10px 14px"><b>' || jo.tr(l,'AIC diperbarui','AIC updated') || '</b> '
         || jo.tr(l,'untuk: ','for: ') || v_upd || '.<br>'
         || jo.tr(l,'Gunakan AIC terbaru dari tautan di bawah dan hapus versi lama. Kode QR tidak berubah.',
                    'Use the latest AIC from the links below and delete the old version. The QR code is unchanged.') || '</p>' else '' end
    || '<p>' || jo.tr(l,'Pembayaran untuk pendaftaran ','Payment for registration ') || '<b>' || jo.h(s.code) || '</b> '
    || jo.tr(l,'sudah kami verifikasi. Status: <b style="color:#1b8a4b">LUNAS</b>.','has been verified. Status: <b style="color:#1b8a4b">PAID</b>.') || '</p>'
    || jo.email_roster(s.id, l) || coalesce(jo.email_team(s.id, l), '')
    || '<p>' || jo.tr(l,'Athlete Identification Card (AIC) Jabar Open 2026 sudah bisa diunduh. Tekan tautan di bawah; AIC terunduh otomatis sebagai PDF. AIC wajib ditunjukkan secara digital (dari ponsel, tanpa dicetak) di venue. Tidak ada registrasi ulang: cukup datang sesuai jadwal yang diumumkan di Instagram dan situs Jabar Open 2026.',
                      'The Athlete Identification Cards (AIC) Jabar Open 2026 are ready. Tap a link below and the AIC downloads as a PDF. Show it digitally (on a phone, no printing) at the venue. There is no on-site check-in: just come at the schedule announced on Instagram and the Jabar Open 2026 website.') || '</p>'
    || jo.email_aic_links(s.id, l)
    || case when (select count(*) from jo.athletes a where a.submission_id = s.id and a.ticket_code is not null) > 1
         then jo.email_button(jo.aic_link(s.code, s.token, 'all'), jo.tr(l,'Unduh semua AIC (1 PDF)','Download all AICs (1 PDF)'))
         else '' end
    || '<p style="font-size:13px;color:#5b6b88">' || jo.tr(l,'Tautan ini juga bisa dibuka lagi kapan saja. Halaman status: ','You can open these links again at any time. Status page: ')
    || '<a href="' || jo.h(jo.status_link(s.code, s.token)) || '" style="color:#2c4c7b">' || jo.tr(l,'buka','open') || '</a>.</p>';
  perform jo.queue_email(s.id, 'lunas', s.contact_email, cc,
    case when v_upd is not null then jo.tr(l,'AIC diperbarui — ','AIC updated — ')
         else jo.tr(l,'Pembayaran lunas — Athlete Identification Card (AIC) ','Payment confirmed — Athlete Identification Cards (AIC) ') end || s.code,
    jo.email_layout(case when v_upd is not null then jo.tr(l,'AIC diperbarui','AIC updated') else jo.tr(l,'Pembayaran lunas','Payment confirmed') end, body, l));
  update jo.athletes set aic_update_pending = false where submission_id = s.id and aic_update_pending;
end $$;

create or replace function jo.queue_fix_email(p_sub uuid) returns void
language plpgsql volatile set search_path = '' as $$
declare s jo.submissions; l text; body text;
begin
  select * into s from jo.submissions where id = p_sub;
  l := s.lang;
  body := '<p>' || jo.tr(l,'Halo ','Hello ') || jo.h(s.contact_name) || ',</p>'
    || '<p>' || jo.tr(l,'Bukti pembayaran untuk ','The payment proof for ') || '<b>' || jo.h(s.code) || '</b> '
    || jo.tr(l,'belum bisa kami verifikasi. Catatan panitia:','could not be verified yet. Committee note:') || '</p>'
    || '<p style="background:#fbf4e1;border-left:4px solid #e4c87d;padding:10px 14px">' || jo.h(coalesce(s.verify_note,'-')) || '</p>'
    || '<p>' || jo.tr(l,'Nominal yang harus dibayar: ','Amount due: ') || '<b>' || jo.fmt_rp(s.total_amount) || '</b>. '
    || jo.tr(l,'Silakan unggah ulang bukti yang benar di halaman status.','Please upload the correct proof on the status page.') || '</p>'
    || jo.email_button(jo.status_link(s.code, s.token), jo.tr(l,'Unggah ulang bukti','Upload proof again'));
  perform jo.queue_email(s.id, 'perbaikan', s.contact_email, null,
    jo.tr(l,'Bukti pembayaran perlu diperbaiki — ','Payment proof needs attention — ') || s.code,
    jo.email_layout(jo.tr(l,'Bukti pembayaran perlu diperbaiki','Payment proof needs attention'), body, l));
end $$;

create or replace function jo.queue_link_email(p_sub uuid) returns void
language plpgsql volatile set search_path = '' as $$
declare s jo.submissions; l text; body text;
begin
  select * into s from jo.submissions where id = p_sub;
  l := s.lang;
  body := '<p>' || jo.tr(l,'Halo ','Hello ') || jo.h(s.contact_name) || ',</p>'
    || '<p>' || jo.tr(l,'Berikut tautan halaman status untuk pendaftaran ','Here is the status page link for registration ')
    || '<b>' || jo.h(s.code) || '</b>.</p>'
    || jo.email_button(jo.status_link(s.code, s.token), jo.tr(l,'Buka halaman status','Open status page'))
    || '<p style="font-size:13px;color:#5b6b88">' || jo.tr(l,'Jika Anda tidak meminta email ini, abaikan saja.','If you did not request this email, you can ignore it.') || '</p>';
  perform jo.queue_email(s.id, 'tautan', s.contact_email, null,
    jo.tr(l,'Tautan status pendaftaran — ','Registration status link — ') || s.code,
    jo.email_layout(jo.tr(l,'Tautan halaman status','Status page link'), body, l));
end $$;

-- ---------------------------------------------------------------------
-- Musik Ritmik: konfirmasi perubahan tautan & permintaan perbaikan berbagi
-- ---------------------------------------------------------------------
create or replace function jo.music_link() returns text
language sql stable set search_path = '' as $$
  select jo.site_url() || 'musik.html'
$$;

create or replace function jo.queue_music_email(p_entry uuid, p_kind text) returns void
language plpgsql volatile set search_path = '' as $$
declare e jo.entries; s jo.submissions; a jo.athletes; c jo.categories; l text; body text; subj text; title text;
begin
  select * into e from jo.entries where id = p_entry;
  select * into s from jo.submissions where id = e.submission_id;
  select a2.* into a from jo.entry_athletes ea join jo.athletes a2 on a2.id = ea.athlete_id where ea.entry_id = e.id limit 1;
  select * into c from jo.categories where id = e.category_id;
  l := s.lang;
  body := '<p>' || jo.tr(l,'Halo ','Hello ') || jo.h(s.contact_name) || ',</p>';
  if p_kind = 'musik_perbaiki' then
    title := jo.tr(l,'Tautan musik perlu diperbaiki','Music link needs fixing');
    subj := title || ' — ' || a.full_name;
    body := body || '<p>' || jo.tr(l,'Tautan musik untuk ','The music link for ') || '<b>' || jo.h(a.full_name) || '</b> ('
      || jo.h(case when l = 'en' then c.name_en else c.name_id end) || ') '
      || jo.tr(l,'tidak bisa dibuka panitia. Catatan:','could not be opened by the committee. Note:') || '</p>'
      || '<p style="background:#fbf4e1;border-left:4px solid #e4c87d;padding:10px 14px">' || jo.h(coalesce(e.music_note,'-')) || '</p>'
      || '<p>' || jo.tr(l,'Pastikan folder Google Drive dibagikan sebagai <b>"Siapa saja yang memiliki link"</b>, lalu kirim ulang tautannya. Perbaikan ini <b>tidak</b> memakai kesempatan ganti musik.',
                       'Make sure the Google Drive folder is shared as <b>"Anyone with the link"</b>, then submit the link again. Fixing this does <b>not</b> use up the music change.') || '</p>';
  else
    title := jo.tr(l,'Tautan musik diterima','Music link received');
    subj := title || ' — ' || a.full_name;
    body := body || '<p>' || jo.tr(l,'Tautan musik untuk ','The music link for ') || '<b>' || jo.h(a.full_name) || '</b> ('
      || jo.h(case when l = 'en' then c.name_en else c.name_id end) || ') '
      || jo.tr(l,'sudah tersimpan:','has been saved:') || '</p>'
      || '<table role="presentation" cellpadding="0" cellspacing="0" style="font-size:14px;margin:6px 0 12px">'
      || coalesce((select string_agg('<tr><td style="padding:3px 12px 3px 0;white-space:nowrap"><b>' || jo.h(jo.apparatus_label('RG', x)) || '</b></td>'
           || '<td style="padding:3px 0;word-break:break-all"><a href="' || jo.h(e.music->>x) || '">' || jo.h(e.music->>x) || '</a></td></tr>', '' order by ord)
           from unnest(c.apparatus) with ordinality as u(x, ord) where coalesce(e.music->>x,'') <> ''), '') || '</table>'
      || '<p>' || case when e.music_changes >= 1
           then jo.tr(l,'Kesempatan ganti musik untuk atlet ini sudah dipakai.','The music change for this athlete has now been used.')
           else jo.tr(l,'Musik dapat diganti satu kali sampai start list kategori ini terbit.','The music can be changed once until this category''s start list is published.') end
      || ' ' || jo.tr(l,'Panitia akan memeriksa bahwa tautan bisa dibuka.','The committee will check that the link opens.') || '</p>';
  end if;
  body := body || jo.email_button(jo.music_link(), jo.tr(l,'Buka halaman musik Ritmik','Open the Rhythmic music page'))
    || '<p style="font-size:13px;color:#5b6b88">' || jo.tr(l,'Kode pendaftaran: ','Registration code: ') || jo.h(s.code) || '</p>';
  perform jo.queue_email(s.id, p_kind, s.contact_email, null, subj, jo.email_layout(title, body, l));
end $$;
-- =====================================================================
--  Fungsi PUBLIK (dipanggil dari situs: pendaftaran, status, hasil)
--  Nama diawali public_ -> boleh dipanggil pengunjung (anon & authenticated)
-- =====================================================================

create or replace function public.public_config() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
begin
  perform jo.expire_unpaid();
  return jsonb_build_object(
    'event', jsonb_build_object(
      'name', jo.setting_text('event_name'),
      'year', jo.setting_int('event_year'),
      'venue', jo.setting('venue'),
      'contact_email', jo.setting_text('contact_email'),
      'pm_email', jo.setting_text('pm_email'),
      'instagram', jo.setting_text('instagram')),
    'registration', jsonb_build_object(
      'open', jo.reg_is_open()
              and now() <= coalesce((jo.setting_text('registration_deadline'))::timestamptz, now()),
      'deadline', jo.setting_text('registration_deadline'),
      'reopen_at', jo.reg_reopen_at(),
      'deadline_label', jo.setting_text('payment_deadline_label'),
      'max_athletes', coalesce(jo.setting_int('max_athletes'), 10),
      'form_version', 8,
      'priangan_fee', coalesce(jo.setting_int('priangan_fee'), 150000),
      'team_fee', coalesce(jo.setting_int('team_fee'), 650000),
      'team_max', coalesce(jo.setting_int('team_max'), 6),
      'team_counting', coalesce(jo.setting_int('team_counting'), 4),
      'team_levels', coalesce(jo.setting('team_levels'), '{}'::jsonb),
      'qris_cap', coalesce(jo.setting_int('qris_cap'), 10000000),
      'rules', jo.rules(),
      'priangan_desc', jo.priangan_desc()),
    'payment', jsonb_build_object(
      'qris_image_url', jo.setting_text('qris_image_url'),
      'qris_merchant', jo.setting_text('qris_merchant'),
      'note', jo.setting_text('payment_note')),
    'disciplines', (select coalesce(jsonb_agg(jsonb_build_object(
        'code', d.code, 'name_id', d.name_id, 'name_en', d.name_en,
        'date_start', d.date_start, 'date_end', d.date_end,
        'apparatus', d.apparatus, 'contact_name', d.contact_name, 'contact_phone', d.contact_phone,
        'registration_open', d.registration_open) order by d.sort), '[]'::jsonb) from jo.disciplines d),
    'categories', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', c.id, 'discipline', c.discipline, 'code', c.code, 'level', c.level,
        'age_label', c.age_label, 'division', c.division,
        'name_id', c.name_id, 'name_en', c.name_en, 'gender', c.gender,
        'birth_year_min', c.birth_year_min, 'birth_year_max', c.birth_year_max,
        'entry_type', c.entry_type, 'fee', c.fee, 'apparatus', c.apparatus,
        'max_per_club', c.max_per_club, 'allow_priangan', c.allow_priangan, 'jabar_only', c.jabar_only) order by c.sort, c.id), '[]'::jsonb)
        from jo.categories c where c.active),
    'clubs', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', k.id, 'name', k.name, 'kind', k.kind, 'kab_kota', k.kab_kota,
        'province', k.province, 'country', k.country) order by k.name), '[]'::jsonb)
        from jo.clubs k where k.merged_into is null)
  );
end $$;

-- ---------------------------------------------------------------------
-- Pendaftaran
-- ---------------------------------------------------------------------
create or replace function jo.valid_drive_url(u text) returns boolean
language sql immutable set search_path = '' as $$
  select coalesce(trim(u), '') ~* '^https://(drive|docs)\.google\.com/[^\s]+$'
$$;

-- ---------------------------------------------------------------------
-- v6: dokumen identitas atlet terpisah (Akte wajib; KTP & Ijazah bila ada;
--     WNA: paspor wajib; BPJS Ketenagakerjaan opsional saat daftar)
-- ---------------------------------------------------------------------
create or replace function jo.check_athlete_docs(a jsonb, p_label text, p_uid uuid) returns void
language plpgsql stable set search_path = '' as $$
-- Dokumen wajib/opsional per kewarganegaraan diatur di Konsol → Aturan pendaftaran (reg_rules.docs)
declare k text;
  v_nat text := case when coalesce(a->>'nationality','WNI') = 'WNA' then 'WNA' else 'WNI' end;
  v_req jsonb := jo.rules()->'docs'->v_nat;
  v_lbl jsonb := '{"akte":"Akte Kelahiran","passport":"paspor","ktp":"KTP","ijazah":"Ijazah","bpjs":"kartu BPJS Ketenagakerjaan"}';
begin
  -- pendaftaran massal (18 Nov 2026): boleh dikirim tanpa berkas; atlet ditandai berkas belum lengkap
  if not jo.in_bulk() then
  foreach k in array array['akte','passport','ktp','ijazah','bpjs'] loop
    if v_req->>k = 'wajib' and coalesce(a->>(k || '_path'),'') = '' then
      raise exception '%: unggah %.', p_label, v_lbl->>k using hint = 'ERR_ATHLETE_DOC';
    end if;
  end loop;
  end if;
  if not jo.in_bulk() and v_req->>'photo' = 'wajib' and coalesce(a->>'photo_path','') = '' then
    raise exception '%: unggah pas foto (wajib untuk Athlete Identification Card).', p_label using hint = 'ERR_ATHLETE_PHOTO';
  end if;
  if coalesce(a->>'photo_path','') <> ''
     and (coalesce(a->>'photo_thumb','') !~ '^data:image/jpeg;base64,[A-Za-z0-9+/=]+$' or length(a->>'photo_thumb') > 150000) then
    raise exception '%: pas foto tidak terbaca. Unggah ulang pas foto (JPG atau PNG).', p_label using hint = 'ERR_ATHLETE_PHOTO';
  end if;
  foreach k in array array['akte_path','ktp_path','ijazah_path','passport_path','bpjs_path','photo_path'] loop
    if p_uid is not null and coalesce(a->>k,'') <> '' and split_part(a->>k, '/', 1) <> p_uid::text then
      raise exception 'Berkas unggahan tidak valid. Unggah ulang dokumen.' using hint = 'ERR_UPLOAD';
    end if;
  end loop;
end $$;

create or replace function jo.apparatus_label(p_disc text, p_code text) returns text
language sql stable set search_path = '' as $$
  select coalesce((select x->>'id' from jo.disciplines d cross join jsonb_array_elements(d.apparatus) x
                    where d.code = p_disc and x->>'code' = p_code), p_code)
$$;

-- v6: pendaftaran QRIS tanpa bukti bayar dalam 15 menit dihapus otomatis
create or replace function jo.expire_unpaid() returns integer
language plpgsql volatile set search_path = '' as $$
declare r record; n integer := 0; v_min integer := coalesce(jo.rule_int('proof_minutes'), 15);
begin
  if v_min <= 0 then return 0; end if;   -- 0 = pendaftaran tanpa bukti bayar tidak dihapus otomatis
  for r in select id, code, contact_name, discipline, total_amount from jo.submissions
            where payment_method = 'qris' and status = 'menunggu_pembayaran' and proof_path is null
              and created_at < now() - make_interval(mins => v_min)
            for update skip locked loop
    perform jo.purge_submission(r.id);
    perform jo.log(null, 'pendaftaran_kedaluwarsa', 'submission', r.id::text,
      jsonb_build_object('code', r.code, 'contact', r.contact_name, 'discipline', r.discipline, 'total', r.total_amount,
                         'reason', 'Tidak ada bukti bayar dalam ' || v_min || ' menit'));
    n := n + 1;
  end loop;
  if n > 0 then
    -- klub baru yang dibuat pendaftaran itu dan kini tidak dipakai
    delete from jo.clubs k
     where k.created_via = 'pendaftaran' and k.created_at < now() - interval '15 minutes'
       and not exists (select 1 from jo.submissions s where s.club_id = k.id)
       and not exists (select 1 from jo.clubs m where m.merged_into = k.id);
  end if;
  return n;
end $$;

-- Hapus satu pendaftaran beserta atlet, entri, tim, nilai, dan riwayat musiknya.
-- Mengembalikan daftar berkas (bucket/path) agar konsol bisa menghapusnya dari penyimpanan.
create or replace function jo.purge_submission(p_id uuid) returns jsonb
language plpgsql volatile set search_path = '' as $$
declare v_files jsonb;
begin
  select coalesce(jsonb_agg(distinct f), '[]'::jsonb) into v_files from (
    select jsonb_build_object('bucket', 'bukti', 'path', s.proof_path) f from jo.submissions s where s.id = p_id and s.proof_path is not null
    union all
    select jsonb_build_object('bucket', 'dokumen', 'path', x) from jo.athletes a
      cross join lateral unnest(array[a.id_doc_path, a.akte_path, a.ktp_path, a.ijazah_path, a.passport_path, a.bpjs_path, a.photo_path]) x
     where a.submission_id = p_id and x is not null
    union all
    select jsonb_build_object('bucket', 'dokumen', 'path', x) from jo.athlete_file_log l join jo.athletes a on a.id = l.athlete_id
      cross join lateral unnest(array[l.old_path, l.new_path]) x
     where a.submission_id = p_id and x is not null
  ) z;
  delete from jo.score_log where entry_id in (select id from jo.entries where submission_id = p_id);
  delete from jo.scores where entry_id in (select id from jo.entries where submission_id = p_id);
  delete from jo.music_log where entry_id in (select id from jo.entries where submission_id = p_id);
  delete from jo.team_members where team_id in (select id from jo.teams where submission_id = p_id)
     or entry_id in (select id from jo.entries where submission_id = p_id);
  delete from jo.teams where submission_id = p_id;
  delete from jo.entry_athletes where entry_id in (select id from jo.entries where submission_id = p_id);
  delete from jo.entries where submission_id = p_id;
  delete from jo.athletes where submission_id = p_id;
  update jo.mutations set submission_id = null, match_status = 'belum' where submission_id = p_id;
  delete from jo.submissions where id = p_id;
  return v_files;
end $$;

create or replace function public.public_register(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare
  v_uid       uuid := auth.uid();
  v_disc      jo.disciplines;
  v_type      text := p->>'registrant_type';
  v_contact   jsonb := coalesce(p->'contact', '{}'::jsonb);
  v_max       integer := coalesce(jo.setting_int('max_athletes'), 10);
  v_pri_fee   integer := coalesce(jo.setting_int('priangan_fee'), 150000);
  v_team_fee  integer := coalesce(jo.setting_int('team_fee'), 650000);
  v_team_max  integer := coalesce(jo.setting_int('team_max'), 6);
  v_cap       integer := coalesce(jo.setting_int('qris_cap'), 10000000);
  v_lang      text := case when p->>'lang' = 'en' then 'en' else 'id' end;
  v_club      jo.clubs;
  v_club_id   uuid;
  v_pm        text := case when jo.in_bulk() then 'transfer' else 'qris' end;   -- pendaftaran massal: transfer bank
  v_sub_id    uuid := gen_random_uuid();
  v_code      text;
  v_token     text := lower(jo.rand_code(28, '23456789abcdefghjkmnpqrstuvwxyz'));
  v_n_ath     integer;
  a           jsonb;
  e           jsonb;
  k           text;
  v_keys      text[] := '{}';
  v_ath_id    uuid;
  v_ath       jo.athletes;
  v_cat       jo.categories;
  v_entry_id  uuid;
  v_eath      text[];
  v_genders   text[];
  v_reason    text;
  v_base      integer := 0;
  v_pri       integer := 0;
  v_uc        integer := 0;
  v_total     integer;
  v_any_minor boolean := false;
  v_cnt       integer;
  v_next      integer;
  v_pri_ok    boolean;
  v_consents  jsonb := coalesce(p->'consents', '{}'::jsonb);
  i           integer := 0;
  ti          integer := 0;
  -- beregu
  v_team      jsonb := coalesce(p->'team', '{}'::jsonb);
  v_level     text;
  v_tname     text;
  v_team_id   uuid;
  v_seen      uuid[] := '{}';
  v_mname     text;
  v_mbirth    date;
  v_mgender   text;
  v_music     text;
  v_mus       jsonb;
  v_teams     jsonb;
  v_tm        jsonb;
  v_n_teams   integer;
  v_people    integer;
  v_team_amt  integer := 0;
  v_sortn     integer := 0;
  v_role      text := lower(trim(coalesce(v_contact->>'role','')));
begin
  if v_uid is null then
    raise exception 'Sesi browser belum siap. Muat ulang halaman lalu coba lagi.' using hint = 'ERR_SESSION';
  end if;
  perform jo.expire_unpaid();

  if not jo.in_bulk() and (select count(*) from jo.rate_events where uid = v_uid and action = 'register' and at > now() - interval '1 hour') >= coalesce(jo.rule_int('rate_per_hour'), 12) then
    raise exception 'Terlalu banyak pendaftaran dari perangkat ini dalam satu jam. Coba lagi nanti.' using hint = 'ERR_RATE';
  end if;

  -- Status pendaftaran
  if not jo.reg_is_open()
     or now() > coalesce((jo.setting_text('registration_deadline'))::timestamptz, now()) then
    raise exception 'Pendaftaran sedang ditutup.' using hint = 'ERR_CLOSED';
  end if;

  select * into v_disc from jo.disciplines where code = p->>'discipline';
  if v_disc.code is null then
    raise exception 'Pilih disiplin terlebih dahulu.' using hint = 'ERR_DISCIPLINE';
  end if;
  if not v_disc.registration_open then
    raise exception 'Pendaftaran disiplin % sedang ditutup.', v_disc.name_id using hint = 'ERR_CLOSED';
  end if;

  -- v8: semua pendaftaran lewat klub; beregu adalah bagian opsional dari pendaftaran klub
  if coalesce(v_type, 'klub') <> 'klub' then
    raise exception 'Pendaftaran kini hanya lewat klub (perorangan dan beregu terpisah sudah tidak tersedia). Muat ulang halaman pendaftaran.' using hint = 'ERR_TYPE';
  end if;
  v_type := 'klub';
  v_teams := case when jsonb_typeof(p->'teams') = 'array' then p->'teams'
                  when jsonb_typeof(p->'team') = 'object' and p->'team' <> '{}'::jsonb then jsonb_build_array(p->'team')
                  else '[]'::jsonb end;
  v_n_teams := jsonb_array_length(v_teams);
  if v_n_teams > 0 and not (jo.setting('team_levels') ? v_disc.code) then
    raise exception 'Beregu tidak tersedia untuk disiplin %.', v_disc.name_id using hint = 'ERR_TEAM';
  end if;

  -- Kontak
  if length(trim(coalesce(v_contact->>'name',''))) < 3 then
    raise exception 'Isi nama penanggung jawab pendaftaran.' using hint = 'ERR_CONTACT_NAME';
  end if;
  if coalesce(v_contact->>'email','') !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
    raise exception 'Alamat email penanggung jawab tidak valid.' using hint = 'ERR_CONTACT_EMAIL';
  end if;
  if length(regexp_replace(coalesce(v_contact->>'phone',''), '[^0-9]', '', 'g')) < 9 then
    raise exception 'Nomor WhatsApp penanggung jawab tidak valid.' using hint = 'ERR_CONTACT_PHONE';
  end if;
  if v_role not in ('pemilik','admin','pelatih','manajer','lainnya') then
    raise exception 'Pilih peran Anda di klub (pemilik, admin, pelatih, manajer/official, atau lainnya).' using hint = 'ERR_CONTACT_ROLE';
  end if;

  -- Jumlah atlet: atlet perorangan + anggota "khusus beregu" (orang baru) maksimal v_max
  v_n_ath := coalesce(jsonb_array_length(p->'athletes'), 0);
  select v_n_ath + coalesce(sum((select count(*) from jsonb_array_elements(coalesce(t->'members','[]'::jsonb)) m
                                  where m->>'kind' = 'tim')), 0)::integer
    into v_people from jsonb_array_elements(v_teams) t;
  if v_n_ath < 1 and v_n_teams < 1 then
    raise exception 'Tambahkan minimal satu atlet atau satu tim beregu.' using hint = 'ERR_NO_ATHLETE';
  end if;
  if v_people > v_max and not jo.in_bulk() then
    raise exception 'Satu pendaftaran maksimal % atlet (termasuk anggota khusus beregu). Kirim sisanya sebagai pendaftaran terpisah.', v_max using hint = 'ERR_MAX_ATHLETES';
  end if;

  -- Klub
  if p->'club'->>'id' is not null then
    select * into v_club from jo.clubs where id = (p->'club'->>'id')::uuid;
    if v_club.id is null then
      raise exception 'Klub yang dipilih tidak ditemukan. Muat ulang halaman.' using hint = 'ERR_CLUB';
    end if;
    if v_club.merged_into is not null then
      select * into v_club from jo.clubs where id = v_club.merged_into;
    end if;
    v_club_id := v_club.id;
  elsif p->'club'->'new' is not null then
    if length(trim(coalesce(p->'club'->'new'->>'name',''))) < 3 then
      raise exception 'Isi nama klub/sekolah.' using hint = 'ERR_CLUB';
    end if;
    if coalesce(p->'club'->'new'->>'country','Indonesia') = 'Indonesia'
       and (coalesce(p->'club'->'new'->>'province','') = '' or coalesce(p->'club'->'new'->>'kab_kota','') = '') then
      raise exception 'Isi provinsi dan kabupaten/kota klub.' using hint = 'ERR_CLUB';
    end if;
    select * into v_club from jo.clubs
     where merged_into is null
       and lower(name) = lower(trim(p->'club'->'new'->>'name'))
       and lower(coalesce(kab_kota,'')) = lower(coalesce(trim(p->'club'->'new'->>'kab_kota'),''))
       and lower(country) = lower(coalesce(p->'club'->'new'->>'country','Indonesia'))
     limit 1;
    if v_club.id is null then
      insert into jo.clubs (name, kind, kab_kota, province, country, created_via)
      values (jo.org_case(p->'club'->'new'->>'name'),
              coalesce(nullif(p->'club'->'new'->>'kind',''), 'klub'),
              nullif(trim(coalesce(p->'club'->'new'->>'kab_kota','')),''),
              nullif(trim(coalesce(p->'club'->'new'->>'province','')),''),
              coalesce(nullif(trim(coalesce(p->'club'->'new'->>'country','')),''), 'Indonesia'),
              'pendaftaran')
      returning * into v_club;
    end if;
    v_club_id := v_club.id;
  else
    raise exception 'Pendaftaran hanya lewat klub. Pilih atau tambahkan klub/sekolah.' using hint = 'ERR_CLUB';
  end if;

  -- Persetujuan
  if not (coalesce((v_consents->>'waiver')::boolean, false)
      and coalesce((v_consents->>'insurance')::boolean, false)
      and coalesce((v_consents->>'data')::boolean, false)
      and coalesce((v_consents->>'rules')::boolean, false)) then
    raise exception 'Centang semua pernyataan persetujuan sebelum mengirim.' using hint = 'ERR_CONSENT';
  end if;

  v_code := 'TMP-' || v_sub_id::text;   -- kode final diberikan setelah semua validasi lolos

  insert into jo.submissions (id, code, token, discipline, registrant_type, contact_name, contact_email,
     contact_phone, contact_role, club_id, payment_method, consents, lang, auth_uid)
  values (v_sub_id, v_code, v_token, v_disc.code, v_type, jo.name_case(v_contact->>'name'), lower(trim(v_contact->>'email')),
     trim(v_contact->>'phone'), v_role, v_club_id, 'qris',
     v_consents || jsonb_build_object('at', now()), v_lang, v_uid);

  -- =================================================================
  --  ATLET & NOMOR PERORANGAN / PASANGAN
  -- =================================================================
  for a in select * from jsonb_array_elements(coalesce(p->'athletes','[]'::jsonb)) loop
    i := i + 1;
    k := coalesce(a->>'key', 'a' || i);
    if k = any(v_keys) then
      raise exception 'Data atlet ganda.' using hint = 'ERR_ATHLETE';
    end if;
    v_keys := v_keys || k;

    if length(trim(coalesce(a->>'full_name',''))) < 3 then
      raise exception 'Atlet %: isi nama lengkap sesuai identitas.', i using hint = 'ERR_ATHLETE_NAME';
    end if;
    if coalesce(a->>'gender','') not in ('M','F') then
      raise exception 'Atlet %: pilih jenis kelamin.', i using hint = 'ERR_ATHLETE_GENDER';
    end if;
    if coalesce(a->>'birth_date','') !~ '^\d{4}-\d{2}-\d{2}$'
       or (a->>'birth_date')::date < date '1950-01-01' or (a->>'birth_date')::date > current_date then
      raise exception 'Atlet %: tanggal lahir tidak valid.', i using hint = 'ERR_ATHLETE_BIRTH';
    end if;
    if coalesce(a->>'nationality','WNI') not in ('WNI','WNA') then
      raise exception 'Atlet %: pilih kewarganegaraan.', i using hint = 'ERR_ATHLETE';
    end if;
    if coalesce(a->>'nationality','WNI') = 'WNI' then
      if coalesce(a->>'province','') = '' or coalesce(a->>'kab_kota','') = '' then
        raise exception 'Atlet %: isi provinsi dan kabupaten/kota sesuai alamat di identitas.', i using hint = 'ERR_ATHLETE_ADDRESS';
      end if;
    else
      null; -- WNA juga membayar lewat QRIS (patch 1 Nov 2026)
      if length(trim(coalesce(a->>'country',''))) < 2 then
        raise exception 'Atlet %: isi negara asal.', i using hint = 'ERR_ATHLETE_ADDRESS';
      end if;
    end if;
    perform jo.check_athlete_docs(a, 'Atlet ' || i, case when jo.in_bulk() then null else v_uid end);
    if jo.is_minor((a->>'birth_date')::date) then
      v_any_minor := true;
      if length(trim(coalesce(a->'guardian'->>'name',''))) < 3
         or length(regexp_replace(coalesce(a->'guardian'->>'phone',''), '[^0-9]', '', 'g')) < 9
         or coalesce(a->'guardian'->>'email','') !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
        raise exception 'Atlet %: atlet di bawah % tahun wajib mencantumkan nama, nomor WhatsApp, dan email orang tua/wali.', i, coalesce(jo.rule_int('guardian_age'), 18) using hint = 'ERR_GUARDIAN';
      end if;
    end if;

    insert into jo.athletes (submission_id, full_name, gender, birth_date, nationality, country, province, kab_kota,
       id_doc_path, akte_path, ktp_path, ijazah_path, passport_path, bpjs_path, photo_thumb,
       photo_path, guardian_name, guardian_phone, guardian_email, guardian_relation, ticket_code, sort)
    values (v_sub_id, jo.name_case(a->>'full_name'), a->>'gender', (a->>'birth_date')::date,
       coalesce(a->>'nationality','WNI'),
       case when coalesce(a->>'nationality','WNI') = 'WNI' then 'Indonesia' else trim(a->>'country') end,
       nullif(trim(coalesce(a->>'province','')),''), nullif(trim(coalesce(a->>'kab_kota','')),''),
       coalesce(nullif(a->>'akte_path',''), nullif(a->>'passport_path','')),
       nullif(a->>'akte_path',''), nullif(a->>'ktp_path',''), nullif(a->>'ijazah_path',''), nullif(a->>'passport_path',''), nullif(a->>'bpjs_path',''), nullif(a->>'photo_thumb',''),
       nullif(a->>'photo_path',''),
       nullif(jo.name_case(coalesce(a->'guardian'->>'name','')),''), nullif(trim(coalesce(a->'guardian'->>'phone','')),''),
       nullif(lower(trim(coalesce(a->'guardian'->>'email',''))),''), nullif(trim(coalesce(a->'guardian'->>'relation','')),''),
       'T' || jo.rand_code(9), i)
    returning id into v_ath_id;
    -- simpan pemetaan kunci -> id di tabel sementara (jsonb)
    p := jsonb_set(p, '{_map}', coalesce(p->'_map','{}'::jsonb) || jsonb_build_object(k, v_ath_id));
  end loop;

  -- Entri (nomor lomba)
  if v_n_ath > 0 and coalesce(jsonb_array_length(p->'entries'), 0) < 1 then
    raise exception 'Pilih kategori lomba untuk setiap atlet.' using hint = 'ERR_NO_ENTRY';
  end if;

  for e in select * from jsonb_array_elements(coalesce(p->'entries','[]'::jsonb)) loop
    select * into v_cat from jo.categories
     where id = nullif(e->>'category_id','')::integer and discipline = v_disc.code and active;
    if v_cat.id is null then
      raise exception 'Kategori yang dipilih tidak tersedia untuk disiplin ini.' using hint = 'ERR_CATEGORY';
    end if;

    select array_agg(x) into v_eath from jsonb_array_elements_text(e->'athletes') x;
    v_eath := coalesce(v_eath, '{}');
    if v_cat.entry_type = 'individual' and array_length(v_eath, 1) is distinct from 1 then
      raise exception 'Kategori % hanya untuk satu atlet.', v_cat.name_id using hint = 'ERR_CATEGORY';
    end if;
    if v_cat.entry_type = 'pair' and (array_length(v_eath, 1) is distinct from 2 or v_eath[1] = v_eath[2]) then
      raise exception 'Kategori % membutuhkan dua atlet (pasangan).', v_cat.name_id using hint = 'ERR_PAIR';
    end if;

    v_genders := '{}';
    v_pri_ok := true;
    foreach k in array v_eath loop
      if (p->'_map'->>k) is null then
        raise exception 'Atlet pada kategori % tidak ditemukan dalam formulir.', v_cat.name_id using hint = 'ERR_ENTRY';
      end if;
      select * into v_ath from jo.athletes where id = (p->'_map'->>k)::uuid;
      v_genders := v_genders || v_ath.gender;
      v_reason := jo.category_mismatch(v_cat, v_ath.gender, v_ath.birth_date);
      if v_reason is not null then
        raise exception '% tidak bisa ikut % (%).', v_ath.full_name, v_cat.name_id, v_reason using hint = 'ERR_ELIGIBILITY';
      end if;
      -- satu atlet tidak boleh dua kali di kategori yang sama
      if exists (select 1 from jo.entry_athletes ea join jo.entries en on en.id = ea.entry_id
                  where ea.athlete_id = v_ath.id and en.category_id = v_cat.id) then
        raise exception '% terdaftar dua kali di kategori %.', v_ath.full_name, v_cat.name_id using hint = 'ERR_DUPLICATE';
      end if;
      -- aturan jumlah nomor per atlet (Konsol → Aturan pendaftaran: disiplin yang membolehkan nomor pasangan tambahan)
      if not coalesce(jo.rules()->'pair_with_individual' ? v_disc.code, false) then
        if exists (select 1 from jo.entry_athletes ea where ea.athlete_id = v_ath.id) then
          raise exception '% hanya boleh mengikuti satu kategori di disiplin ini.', v_ath.full_name using hint = 'ERR_ONE_CATEGORY';
        end if;
      else
        if exists (select 1 from jo.entry_athletes ea join jo.entries en on en.id = ea.entry_id
                    join jo.categories cc on cc.id = en.category_id
                    where ea.athlete_id = v_ath.id and cc.entry_type = v_cat.entry_type) then
          raise exception '% hanya boleh mengikuti satu nomor perorangan dan satu nomor pasangan.', v_ath.full_name using hint = 'ERR_ONE_CATEGORY';
        end if;
      end if;
      -- kelayakan kategori khusus daerah (Priangan), syarat diatur di Konsol → Aturan pendaftaran
      if jo.priangan_reason(v_ath.nationality, v_ath.province,
                            case when v_club_id is not null then coalesce(v_club.province,'') end) is not null then
        v_pri_ok := false;
      end if;
    end loop;

    if v_cat.entry_type = 'pair' and v_cat.gender = 'X'
       and not (('M' = any(v_genders)) and ('F' = any(v_genders))) then
      raise exception 'Kategori % adalah pasangan campuran: satu putra dan satu putri.', v_cat.name_id using hint = 'ERR_PAIR';
    end if;

    -- batas peserta per klub per kategori (arahan TD); pendaftaran massal boleh melebihi, ditandai di konsol
    if v_club_id is not null and v_cat.max_per_club is not null and not jo.in_bulk() then
      select count(*) into v_cnt
        from jo.entries en join jo.submissions s on s.id = en.submission_id
       where en.category_id = v_cat.id and en.status = 'aktif'
         and s.club_id = v_club_id and s.status <> 'dibatalkan';
      if v_cnt + 1 > v_cat.max_per_club then
        raise exception 'Klub ini sudah mencapai batas % peserta untuk kategori %.', v_cat.max_per_club, v_cat.name_id using hint = 'ERR_CLUB_LIMIT';
      end if;
    end if;

    -- v6: Priangan bukan tambahan; kategori Priangan (khusus Jawa Barat) berdiri sendiri, tanpa biaya tambahan
    if coalesce((e->>'priangan')::boolean, false) and not v_cat.allow_priangan then
      raise exception 'Priangan kini kategori tersendiri (khusus Ritmik). Pilih kategori Ritmik Priangan.' using hint = 'ERR_PRIANGAN';
    end if;
    if v_cat.jabar_only and not v_pri_ok then
      raise exception '%: %.', v_cat.name_id, jo.priangan_desc() using hint = 'ERR_PRIANGAN';
    end if;

    -- musik Ritmik (v6): satu tautan Google Drive untuk setiap nomor (alat) kategori, semua wajib
    v_mus := '{}'::jsonb;
    if v_disc.code = 'RG' then
      foreach k in array v_cat.apparatus loop
        v_music := trim(coalesce(e->'music'->>k, ''));
        if not jo.valid_drive_url(v_music) then
          raise exception 'Isi tautan Google Drive musik % untuk % (diawali https://drive.google.com/).',
            jo.apparatus_label(v_disc.code, k), v_ath.full_name using hint = 'ERR_MUSIC';
        end if;
        v_mus := v_mus || jsonb_build_object(k, v_music);
      end loop;
    end if;

    insert into jo.entries (submission_id, category_id, fee, priangan_requested, priangan_fee, priangan_status,
                            music, music_status, music_updated_at)
    values (v_sub_id, v_cat.id, v_cat.fee,
            v_cat.jabar_only, 0,
            case when v_cat.jabar_only then 'menunggu' else 'tidak' end,
            v_mus, case when v_mus <> '{}'::jsonb then 'menunggu' else 'tidak_perlu' end,
            case when v_mus <> '{}'::jsonb then now() end)
    returning id into v_entry_id;
    if v_mus <> '{}'::jsonb then
      insert into jo.music_log (entry_id, action, apparatus, new_url)
      select v_entry_id, 'daftar', x.key, x.value from jsonb_each_text(v_mus) x;
    end if;

    foreach k in array v_eath loop
      insert into jo.entry_athletes (entry_id, athlete_id, cert_code)
      values (v_entry_id, (p->'_map'->>k)::uuid, 'C' || jo.rand_code(9));
    end loop;

    v_base := v_base + v_cat.fee;
  end loop;

  -- setiap atlet harus punya minimal satu nomor
  if exists (select 1 from jo.athletes a where a.submission_id = v_sub_id
              and not exists (select 1 from jo.entry_athletes ea where ea.athlete_id = a.id)) then
    raise exception 'Setiap atlet harus memilih minimal satu kategori.' using hint = 'ERR_NO_ENTRY';
  end if;

  v_sortn := v_n_ath;

  -- =================================================================
  --  BEREGU (opsional, Artistik Putri): satu atau beberapa tim, 1–6 pesenam per tim
  -- =================================================================
  for v_tm in select * from jsonb_array_elements(v_teams) loop
    ti := ti + 1;
    v_team := v_tm;
    i := 0;
    v_level := trim(coalesce(v_team->>'level',''));
    if not exists (select 1 from jo.categories where discipline = v_disc.code and level = v_level and active)
       or not coalesce(jo.setting('team_levels')->v_disc.code ? v_level, false) then
      raise exception 'Beregu tidak tersedia untuk %.', coalesce(nullif(v_level,''), 'level ini') using hint = 'ERR_TEAM_LEVEL';
    end if;
    v_tname := jo.org_case(coalesce(v_team->>'name',''));
    if length(v_tname) < 2 then
      raise exception 'Tim %: isi nama tim.', ti using hint = 'ERR_TEAM_NAME';
    end if;
    if exists (select 1 from jo.teams t join jo.submissions s on s.id = t.submission_id
                where t.discipline = v_disc.code and t.level = v_level and s.club_id = v_club_id
                  and s.status <> 'dibatalkan' and lower(t.name) = lower(v_tname)) then
      raise exception 'Nama tim "%" sudah dipakai klub ini di % %. Beri nama berbeda, mis. "% B".', v_tname, v_disc.name_id, v_level, v_tname using hint = 'ERR_TEAM_NAME';
    end if;
    if coalesce(jsonb_array_length(v_team->'members'), 0) < 1 or jsonb_array_length(v_team->'members') > v_team_max then
      raise exception 'Tim %: satu tim berisi 1 sampai % pesenam.', v_tname, v_team_max using hint = 'ERR_TEAM_SIZE';
    end if;
    v_mgender := case when v_disc.code = 'MAG' then 'M' else 'F' end;

    v_team_id := gen_random_uuid();
    insert into jo.teams (id, submission_id, discipline, level, name) values (v_team_id, v_sub_id, v_disc.code, v_level, v_tname);

    for a in select * from jsonb_array_elements(v_team->'members') loop
      i := i + 1;
      if coalesce(a->>'kind','') = 'form' then
        select a || jsonb_build_object('full_name', x.full_name, 'birth_date', x.birth_date::text) into a
          from jo.athletes x where x.id = nullif(p->'_map'->>coalesce(a->>'key',''), '')::uuid and x.submission_id = v_sub_id;
      end if;
      v_mname := jo.name_case(coalesce(a->>'full_name',''));
      if length(v_mname) < 3 then
        raise exception 'Anggota %: isi nama lengkap sesuai identitas.', i using hint = 'ERR_ATHLETE_NAME';
      end if;
      if coalesce(a->>'birth_date','') !~ '^\d{4}-\d{2}-\d{2}$'
         or (a->>'birth_date')::date < date '1950-01-01' or (a->>'birth_date')::date > current_date then
        raise exception 'Anggota %: tanggal lahir tidak valid.', i using hint = 'ERR_ATHLETE_BIRTH';
      end if;
      v_mbirth := (a->>'birth_date')::date;

      -- cari atlet perorangan klub ini di level yang sama
      v_entry_id := null; v_ath_id := null;
      select en.id, at2.id into v_entry_id, v_ath_id
        from jo.athletes at2
        join jo.entry_athletes ea on ea.athlete_id = at2.id
        join jo.entries en on en.id = ea.entry_id
        join jo.categories c on c.id = en.category_id
        join jo.submissions s on s.id = en.submission_id
       where c.discipline = v_disc.code and c.level = v_level and not en.team_only
         and en.status <> 'dibatalkan' and s.status <> 'dibatalkan' and s.club_id = v_club_id
         and at2.birth_date = v_mbirth and jo.norm_name(at2.full_name) = jo.norm_name(v_mname)
       order by en.created_at limit 1;

      if coalesce(a->>'kind','') = 'form' then
        -- atlet dari pendaftaran ini yang punya nomor perorangan di level tim
        v_entry_id := null; v_ath_id := nullif(p->'_map'->>coalesce(a->>'key',''), '')::uuid;
        if v_ath_id is null then
          raise exception 'Anggota %: atlet tidak ditemukan di pendaftaran ini.', i using hint = 'ERR_TEAM_MEMBER';
        end if;
        select en.id into v_entry_id
          from jo.entries en join jo.entry_athletes ea on ea.entry_id = en.id join jo.categories c on c.id = en.category_id
         where en.submission_id = v_sub_id and ea.athlete_id = v_ath_id and c.level = v_level
           and c.entry_type = 'individual' and not en.team_only
         limit 1;
        if v_entry_id is null then
          raise exception 'Anggota %: % tidak memilih kategori % % di pendaftaran ini.', i,
            (select full_name from jo.athletes where id = v_ath_id), v_disc.name_id, v_level using hint = 'ERR_TEAM_MEMBER';
        end if;
        if v_entry_id = any(v_seen) or exists (select 1 from jo.team_members tm where tm.entry_id = v_entry_id) then
          raise exception 'Anggota %: % sudah masuk tim lain.', i, (select full_name from jo.athletes where id = v_ath_id) using hint = 'ERR_TEAM_MEMBER';
        end if;
        v_seen := v_seen || v_entry_id;
        insert into jo.team_members (team_id, entry_id, athlete_id, team_only, cert_code, sort)
        values (v_team_id, v_entry_id, v_ath_id, false, 'B' || jo.rand_code(9), i);

      elsif coalesce(a->>'kind','') = 'individu' then
        if v_entry_id is null then
          raise exception 'Anggota %: % (lahir %) belum terdaftar sebagai atlet perorangan % % di klub ini. Periksa ejaan nama dan tanggal lahir, tambahkan sebagai atlet di pendaftaran ini, atau pilih "Khusus beregu".',
            i, v_mname, to_char(v_mbirth, 'DD-MM-YYYY'), v_disc.name_id, v_level using hint = 'ERR_TEAM_MEMBER';
        end if;
        if v_entry_id = any(v_seen) then
          raise exception 'Anggota %: % tercantum dua kali.', i, v_mname using hint = 'ERR_TEAM_MEMBER';
        end if;
        if exists (select 1 from jo.team_members tm join jo.teams t2 on t2.id = tm.team_id
                    join jo.submissions s2 on s2.id = t2.submission_id
                    where tm.entry_id = v_entry_id and s2.status <> 'dibatalkan') then
          raise exception 'Anggota %: % sudah masuk tim lain di level ini.', i, v_mname using hint = 'ERR_TEAM_MEMBER';
        end if;
        v_seen := v_seen || v_entry_id;
        insert into jo.team_members (team_id, entry_id, athlete_id, team_only, cert_code, sort)
        values (v_team_id, v_entry_id, v_ath_id, false, 'B' || jo.rand_code(9), i);

      elsif coalesce(a->>'kind','') = 'tim' then
        if v_entry_id is not null then
          raise exception 'Anggota %: % sudah terdaftar dengan kategori perorangan di level ini (di pendaftaran ini atau sebelumnya). Pilih atlet itu dari daftar, bukan "Khusus beregu".', i, v_mname using hint = 'ERR_TEAM_MEMBER';
        end if;
        if coalesce(a->>'nationality','WNI') not in ('WNI','WNA') then
          raise exception 'Anggota %: pilih kewarganegaraan.', i using hint = 'ERR_ATHLETE';
        end if;
        if coalesce(a->>'nationality','WNI') = 'WNA' then
          null; -- WNA juga membayar lewat QRIS (patch 1 Nov 2026)
          if length(trim(coalesce(a->>'country',''))) < 2 then
            raise exception 'Anggota %: isi negara asal.', i using hint = 'ERR_ATHLETE_ADDRESS';
          end if;
        end if;
        perform jo.check_athlete_docs(a, 'Anggota ' || i, case when jo.in_bulk() then null else v_uid end);
        v_sortn := v_sortn + 1;
        if jo.is_minor(v_mbirth) then
          v_any_minor := true;
          if length(trim(coalesce(a->'guardian'->>'name',''))) < 3
             or length(regexp_replace(coalesce(a->'guardian'->>'phone',''), '[^0-9]', '', 'g')) < 9
             or coalesce(a->'guardian'->>'email','') !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then
            raise exception 'Anggota %: pesenam di bawah % tahun wajib mencantumkan nama, nomor WhatsApp, dan email orang tua/wali.', i, coalesce(jo.rule_int('guardian_age'), 18) using hint = 'ERR_GUARDIAN';
          end if;
        end if;
        -- kategori usia di level ini (ditentukan dari tanggal lahir)
        v_cat := null;
        select c.* into v_cat from jo.categories c
         where c.discipline = v_disc.code and c.level = v_level and c.active and c.entry_type = 'individual'
           and jo.category_mismatch(c, v_mgender, v_mbirth) is null
         order by (c.id = nullif(a->>'category_id','')::integer) desc, c.sort limit 1;
        if v_cat.id is null then
          raise exception 'Anggota %: tidak ada kelompok usia % % yang sesuai dengan tanggal lahir %.', i, v_disc.name_id, v_level, to_char(v_mbirth, 'DD-MM-YYYY') using hint = 'ERR_ELIGIBILITY';
        end if;
        if v_cat.max_per_club is not null and not jo.in_bulk() then
          select count(*) into v_cnt
            from jo.entries en join jo.submissions s on s.id = en.submission_id
           where en.category_id = v_cat.id and en.status = 'aktif'
             and s.club_id = v_club_id and s.status <> 'dibatalkan';
          if v_cnt + 1 > v_cat.max_per_club then
            raise exception 'Klub ini sudah mencapai batas % peserta untuk kategori %.', v_cat.max_per_club, v_cat.name_id using hint = 'ERR_CLUB_LIMIT';
          end if;
        end if;
        insert into jo.athletes (submission_id, full_name, gender, birth_date, nationality, country, province, kab_kota,
           id_doc_path, akte_path, ktp_path, ijazah_path, passport_path, bpjs_path, photo_thumb,
           photo_path, guardian_name, guardian_phone, guardian_email, guardian_relation, ticket_code, sort)
        values (v_sub_id, v_mname, v_mgender, v_mbirth, coalesce(a->>'nationality','WNI'),
           case when coalesce(a->>'nationality','WNI') = 'WNI' then 'Indonesia' else trim(a->>'country') end,
           null, null, coalesce(nullif(a->>'akte_path',''), nullif(a->>'passport_path','')),
           nullif(a->>'akte_path',''), nullif(a->>'ktp_path',''), nullif(a->>'ijazah_path',''), nullif(a->>'passport_path',''), nullif(a->>'bpjs_path',''), nullif(a->>'photo_thumb',''),
           nullif(a->>'photo_path',''),
           nullif(jo.name_case(coalesce(a->'guardian'->>'name','')),''), nullif(trim(coalesce(a->'guardian'->>'phone','')),''),
           nullif(lower(trim(coalesce(a->'guardian'->>'email',''))),''), nullif(trim(coalesce(a->'guardian'->>'relation','')),''),
           'T' || jo.rand_code(9), v_sortn)
        returning id into v_ath_id;
        insert into jo.entries (submission_id, category_id, fee, team_only)
        values (v_sub_id, v_cat.id, 0, true) returning id into v_entry_id;
        insert into jo.entry_athletes (entry_id, athlete_id, cert_code) values (v_entry_id, v_ath_id, 'C' || jo.rand_code(9));
        insert into jo.team_members (team_id, entry_id, athlete_id, team_only, cert_code, sort)
        values (v_team_id, v_entry_id, v_ath_id, true, 'B' || jo.rand_code(9), i);
      else
        raise exception 'Anggota %: pilih atlet dari pendaftaran ini, "Juga perorangan", atau "Khusus beregu".', i using hint = 'ERR_TEAM_MEMBER';
      end if;
    end loop;

    v_team_amt := v_team_amt + v_team_fee;
  end loop;
  v_base := v_base + v_team_amt;

  if v_any_minor and not coalesce((v_consents->>'guardian')::boolean, false) then
    raise exception 'Persetujuan orang tua/wali wajib dicentang untuk atlet di bawah % tahun.', coalesce(jo.rule_int('guardian_age'), 18) using hint = 'ERR_CONSENT';
  end if;

  -- nomor atlet per disiplin (MAG-001, ...)
  perform pg_advisory_xact_lock(4242027);
  select coalesce(max(nullif(regexp_replace(a.athlete_no, '^.*-', ''), '')::integer), 0)
    into v_next from jo.athletes a where a.athlete_no like v_disc.code || '-%';
  for v_ath in select * from jo.athletes where submission_id = v_sub_id order by sort loop
    v_next := v_next + 1;
    update jo.athletes set athlete_no = v_disc.code || '-' || lpad(v_next::text, 3, '0') where id = v_ath.id;
  end loop;

  -- nominal & kode unik
  if v_pm = 'qris' then
    v_uc := jo.pick_unique_code(v_base + v_pri);
  end if;
  v_total := v_base + v_pri + v_uc;
  if v_pm = 'qris' and v_total > v_cap then
    raise exception 'Total % melebihi batas satu transaksi QRIS (%). Bagi atlet ke dalam dua pendaftaran.',
      jo.fmt_rp(v_total), jo.fmt_rp(v_cap) using hint = 'ERR_QRIS_CAP';
  end if;

  v_code := 'JO26-' || v_disc.code || '-' || lpad(nextval('jo.submission_seq')::text, 4, '0');
  update jo.submissions
     set code = v_code, base_amount = v_base, team_amount = v_team_amt, priangan_amount = v_pri, unique_code = v_uc, total_amount = v_total,
         payment_method = v_pm
   where id = v_sub_id;

  insert into jo.rate_events (uid, action) values (v_uid, 'register');
  perform jo.log(null, 'pendaftaran_baru', 'submission', v_sub_id::text,
    jsonb_build_object('code', v_code, 'athletes', v_people, 'teams', v_n_teams, 'total', v_total, 'type', v_type));
  if not jo.in_bulk() then perform jo.queue_registration_email(v_sub_id); end if;   -- massal: email per batch

  return jsonb_build_object(
    'code', v_code, 'token', v_token, 'status', 'menunggu_pembayaran', 'payment_method', v_pm,
    'base_amount', v_base, 'team_amount', v_team_amt, 'priangan_amount', v_pri, 'unique_code', v_uc, 'total_amount', v_total,
    'expires_at', case when v_pm = 'qris' and coalesce(jo.rule_int('proof_minutes'), 15) > 0
                       then now() + make_interval(mins => coalesce(jo.rule_int('proof_minutes'), 15)) end);
end $$;

-- ---------------------------------------------------------------------
-- Beregu: periksa anggota "juga perorangan" sebelum mengirim
-- ---------------------------------------------------------------------
create or replace function public.public_team_check(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare v_uid uuid := auth.uid(); v_club uuid; m jsonb; i integer := 0; out jsonb := '[]'::jsonb; v_found boolean; v_in_team boolean; v_e uuid;
begin
  if v_uid is null then raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION'; end if;
  if (select count(*) from jo.rate_events where uid = v_uid and action = 'team_check' and at > now() - interval '1 hour') >= 60 then
    raise exception 'Terlalu banyak pemeriksaan. Coba lagi nanti.' using hint = 'ERR_RATE';
  end if;
  insert into jo.rate_events (uid, action) values (v_uid, 'team_check');
  v_club := nullif(p->>'club_id','')::uuid;
  if v_club is not null then
    select coalesce(merged_into, id) into v_club from jo.clubs where id = v_club;
  end if;
  for m in select * from jsonb_array_elements(coalesce(p->'members','[]'::jsonb)) loop
    i := i + 1;
    v_e := null;
    if v_club is not null and coalesce(m->>'birth_date','') ~ '^\d{4}-\d{2}-\d{2}$' then
      select en.id into v_e
        from jo.athletes at2
        join jo.entry_athletes ea on ea.athlete_id = at2.id
        join jo.entries en on en.id = ea.entry_id
        join jo.categories c on c.id = en.category_id
        join jo.submissions s on s.id = en.submission_id
       where c.discipline = p->>'discipline' and c.level = p->>'level' and not en.team_only
         and en.status <> 'dibatalkan' and s.status <> 'dibatalkan' and s.club_id = v_club
         and at2.birth_date = (m->>'birth_date')::date and jo.norm_name(at2.full_name) = jo.norm_name(m->>'full_name')
       order by en.created_at limit 1;
    end if;
    v_found := v_e is not null;
    v_in_team := v_found and exists (select 1 from jo.team_members tm join jo.teams t2 on t2.id = tm.team_id
                   join jo.submissions s2 on s2.id = t2.submission_id where tm.entry_id = v_e and s2.status <> 'dibatalkan');
    out := out || jsonb_build_object('i', i, 'found', v_found, 'in_team', v_in_team);
  end loop;
  return out;
end $$;

-- ---------------------------------------------------------------------
-- Halaman status (akses dengan kode + token dari email)
-- ---------------------------------------------------------------------
create or replace function jo.submission_public_json(s jo.submissions) returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'code', s.code, 'status', s.status, 'discipline', s.discipline,
    'discipline_name_id', d.name_id, 'discipline_name_en', d.name_en,
    'registrant_type', s.registrant_type,
    'contact', jsonb_build_object('name', s.contact_name, 'email', s.contact_email, 'phone', s.contact_phone, 'role', s.contact_role),
    'club', case when c.id is null then null else jsonb_build_object('name', c.name, 'kab_kota', c.kab_kota, 'province', c.province, 'country', c.country) end,
    'payment_method', s.payment_method,
    'base_amount', s.base_amount, 'priangan_amount', s.priangan_amount,
    'unique_code', s.unique_code, 'total_amount', s.total_amount,
    'proof_uploaded_at', s.proof_uploaded_at, 'paid_at', s.paid_at,
    'verify_note', case when s.status = 'perlu_perbaikan' then s.verify_note end,
    'created_at', s.created_at,
    'expires_at', case when s.payment_method = 'qris' and s.status = 'menunggu_pembayaran' and s.proof_path is null
                            and coalesce(jo.rule_int('proof_minutes'), 15) > 0
                       then s.created_at + make_interval(mins => coalesce(jo.rule_int('proof_minutes'), 15)) end,
    'payment', jsonb_build_object(
      'qris_image_url', jo.setting_text('qris_image_url'),
      'qris_merchant', jo.setting_text('qris_merchant'),
      'note', jo.setting_text('payment_note'),
      'deadline_label', jo.setting_text('payment_deadline_label')),
    'signatories', jo.setting('signatories'),
    'apparatus_names', (select jsonb_object_agg(x->>'code', jsonb_build_object('id', x->>'id', 'en', x->>'en')) from jsonb_array_elements(d.apparatus) x),
    'athletes', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', a.id, 'athlete_no', a.athlete_no, 'full_name', a.full_name, 'gender', a.gender,
        'birth_date', a.birth_date, 'nationality', a.nationality, 'province', a.province, 'kab_kota', a.kab_kota,
        'doc_status', a.doc_status, 'has_bpjs', a.bpjs_path is not null, 'photo_thumb', a.photo_thumb,
        'aic_reissued_at', a.aic_reissued_at, 'docs_missing', to_jsonb(jo.athlete_docs_missing(a)),
        'docs', jsonb_build_object('akte', a.akte_path is not null, 'ktp', a.ktp_path is not null, 'ijazah', a.ijazah_path is not null,
                                   'passport', a.passport_path is not null, 'bpjs', a.bpjs_path is not null),
        'ticket_code', case when s.status = 'lunas' then a.ticket_code end
      ) order by a.sort), '[]'::jsonb) from jo.athletes a where a.submission_id = s.id),
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', en.id, 'category_id', cat.id, 'category_name_id', cat.name_id, 'category_name_en', cat.name_en,
        'level', cat.level, 'age_label', cat.age_label, 'apparatus', cat.apparatus,
        'fee', en.fee, 'priangan_requested', en.priangan_requested, 'priangan_status', en.priangan_status,
        'status', en.status, 'team_only', en.team_only,
        'music', en.music, 'music_status', en.music_status, 'music_note', en.music_note,
        'music_changes', en.music_changes, 'startlist_published', cat.startlist_published, 'jabar_only', cat.jabar_only,
        'athlete_ids', (select jsonb_agg(ea.athlete_id) from jo.entry_athletes ea where ea.entry_id = en.id),
        'start', case when cat.startlist_published and s.status = 'lunas' then jsonb_build_object(
            'session', ses.name, 'day', ses.day, 'start_time', ses.start_time,
            'group_no', en.group_no, 'start_order', en.start_order) end,
        'result', case when cat.results_published and s.status = 'lunas' then (
            select r from jsonb_array_elements(jo.category_results(cat.id)) r
             where r->>'entry_id' = en.id::text limit 1) end,
        'certificates', case when cat.results_published and s.status = 'lunas' and en.status = 'aktif' then (
            select jsonb_agg(jsonb_build_object('athlete_id', ea.athlete_id, 'cert_code', ea.cert_code))
              from jo.entry_athletes ea where ea.entry_id = en.id) end
      ) order by cat.sort), '[]'::jsonb)
      from jo.entries en join jo.categories cat on cat.id = en.category_id
      left join jo.sessions ses on ses.id = en.session_id
      where en.submission_id = s.id and en.status <> 'dibatalkan'),
    'team_amount', s.team_amount,
    'teams', (select coalesce(jsonb_agg(jsonb_build_object(
        'name', t.name, 'level', t.level,
        'published', coalesce(tl.published, false) and s.status = 'lunas',
        'members', (select coalesce(jsonb_agg(jsonb_build_object(
            'athlete_id', m.athlete_id, 'name', a.full_name, 'athlete_no', a.athlete_no, 'team_only', m.team_only,
            'category_name_id', c2.name_id, 'category_name_en', c2.name_en,
            'cert_code', case when coalesce(tl.published, false) and s.status = 'lunas' then m.cert_code end) order by m.sort), '[]'::jsonb)
          from jo.team_members m join jo.athletes a on a.id = m.athlete_id
          join jo.entries e2 on e2.id = m.entry_id join jo.categories c2 on c2.id = e2.category_id
          where m.team_id = t.id),
        'result', case when coalesce(tl.published, false) and s.status = 'lunas' then (
            select r from jsonb_array_elements(jo.team_results(t.discipline, t.level, false)) r
             where r->>'team_id' = t.id::text limit 1) end) order by t.level, t.name), '[]'::jsonb)
      from jo.teams t left join jo.team_levels tl on tl.discipline = t.discipline and tl.level = t.level
      where t.submission_id = s.id)
  )
  from jo.disciplines d left join jo.clubs c on c.id = s.club_id
  where d.code = s.discipline
$$;

create or replace function public.public_get_submission(p_code text, p_token text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare s jo.submissions;
begin
  perform jo.expire_unpaid();
  select * into s from jo.submissions where code = upper(trim(p_code)) and token = trim(p_token);
  if s.id is null then
    raise exception 'Pendaftaran tidak ditemukan. Periksa tautan dari email Anda. Pendaftaran yang tidak mengunggah bukti bayar dalam 15 menit dihapus otomatis; silakan daftar ulang.' using hint = 'ERR_NOT_FOUND';
  end if;
  return jo.submission_public_json(s);
end $$;

create or replace function public.public_attach_proof(p_code text, p_token text, p_path text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare s jo.submissions; v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION';
  end if;
  -- sengaja tidak memanggil expire_unpaid di sini: bukti yang tiba tepat di menit ke-15 tetap diterima
  select * into s from jo.submissions where code = upper(trim(p_code)) and token = trim(p_token);
  if s.id is null then
    raise exception 'Pendaftaran tidak ditemukan atau sudah kedaluwarsa (bukti bayar tidak diunggah dalam 15 menit). Silakan daftar ulang.' using hint = 'ERR_NOT_FOUND';
  end if;
  if s.status not in ('menunggu_pembayaran','menunggu_verifikasi','perlu_perbaikan') then
    raise exception 'Pendaftaran ini sudah tidak menunggu pembayaran.' using hint = 'ERR_STATUS';
  end if;
  if split_part(coalesce(p_path,''), '/', 1) <> v_uid::text then
    raise exception 'Berkas unggahan tidak valid. Unggah ulang.' using hint = 'ERR_UPLOAD';
  end if;
  update jo.submissions
     set proof_path = p_path, proof_uploaded_at = now(), status = 'menunggu_verifikasi'
   where id = s.id;
  perform jo.log(null, 'bukti_bayar_diunggah', 'submission', s.id::text, jsonb_build_object('code', s.code));
  select * into s from jo.submissions where id = s.id;
  return jo.submission_public_json(s);
end $$;

create or replace function public.public_resend_link(p_code text, p_email text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare s jo.submissions; v_uid uuid := auth.uid();
begin
  if (select count(*) from jo.rate_events where action = 'resend' and (uid = v_uid or v_uid is null)
        and at > now() - interval '1 hour') >= 5 then
    return jsonb_build_object('ok', true);
  end if;
  insert into jo.rate_events (uid, action) values (v_uid, 'resend');
  select * into s from jo.submissions
   where code = upper(trim(p_code)) and lower(contact_email) = lower(trim(p_email));
  if s.id is not null
     and not exists (select 1 from jo.outbox o where o.submission_id = s.id and o.kind = 'tautan'
                      and o.created_at > now() - interval '10 minutes') then
    perform jo.queue_link_email(s.id);
  end if;
  -- jawaban selalu sama agar tidak bisa dipakai menebak data
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------------
-- Statistik, daftar start, hasil, medali, verifikasi QR
-- ---------------------------------------------------------------------
create or replace function public.public_stats() returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'athletes', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.status <> 'dibatalkan'),
    'athletes_paid', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.status = 'lunas'),
    'clubs', (select count(distinct s.club_id) from jo.submissions s where s.status <> 'dibatalkan' and s.club_id is not null),
    'regions', (select count(distinct coalesce(c.kab_kota, a.kab_kota, a.country))
                  from jo.athletes a join jo.submissions s on s.id = a.submission_id
                  left join jo.clubs c on c.id = s.club_id where s.status <> 'dibatalkan'),
    'by_discipline', (select coalesce(jsonb_object_agg(d.code, (
        select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id
         where s.status <> 'dibatalkan' and s.discipline = d.code)), '{}'::jsonb) from jo.disciplines d)
  )
$$;

create or replace function public.public_startlist(p_discipline text) returns jsonb
language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'category_id', c.id, 'discipline', c.discipline, 'name_id', c.name_id, 'name_en', c.name_en, 'level', c.level,
    'age_label', c.age_label, 'apparatus', c.apparatus, 'exhibition', c.exhibition,
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
        'start_order', en.start_order, 'group_no', en.group_no,
        'session', ses.name, 'day', ses.day, 'start_time', ses.start_time,
        'athletes', jo.entry_athletes_json(en.id), 'team_only', en.team_only,
        'club', jo.entry_club_label(en.id), 'region', jo.entry_region(en.id))
        order by ses.sort nulls last, ses.day nulls last, ses.start_time nulls last, en.group_no nulls last, en.start_order nulls last), '[]'::jsonb)
      from jo.entries en join jo.submissions s on s.id = en.submission_id
      left join jo.sessions ses on ses.id = en.session_id
      where en.category_id = c.id and en.status = 'aktif' and s.status = 'lunas')
  ) order by c.sort, c.id), '[]'::jsonb)
  from jo.categories c
  where c.startlist_published and c.active and (p_discipline is null or c.discipline = p_discipline)
$$;

create or replace function public.public_results(p_discipline text) returns jsonb
language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'category_id', c.id, 'discipline', c.discipline, 'name_id', c.name_id, 'name_en', c.name_en,
    'level', c.level, 'age_label', c.age_label, 'apparatus', c.apparatus,
    'exhibition', c.exhibition, 'published_at', c.results_published_at,
    'results', (select coalesce(jsonb_agg(x), '[]'::jsonb) from jsonb_array_elements(jo.category_results(c.id)) x
                 where not coalesce((x->>'team_only')::boolean, false))
  ) order by c.sort, c.id), '[]'::jsonb)
  from jo.categories c
  where c.results_published and c.active and (p_discipline is null or c.discipline = p_discipline)
$$;

create or replace function public.public_medal_table(p_priangan boolean) returns jsonb
language sql stable security definer set search_path = '' as $$
  select jo.medal_table(coalesce(p_priangan, false), true)
$$;

create or replace function public.public_verify(p_code text) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare v text := upper(trim(coalesce(p_code,''))); a jo.athletes; s jo.submissions; ea jo.entry_athletes;
        en jo.entries; c jo.categories; r jsonb; club text;
begin
  select * into a from jo.athletes where ticket_code = v;
  if a.id is not null then
    select * into s from jo.submissions where id = a.submission_id;
    select coalesce(k.name, 'Perorangan') into club from jo.submissions x left join jo.clubs k on k.id = x.club_id where x.id = s.id;
    return jsonb_build_object('type', 'ticket', 'valid', s.status = 'lunas', 'status', s.status,
      'athlete_no', a.athlete_no, 'name', a.full_name, 'club', club, 'discipline', s.discipline,
      'photo', case when s.status = 'lunas' then a.photo_thumb end,
      'docs_missing', case when s.status = 'lunas' then to_jsonb(jo.athlete_docs_missing(a)) end,
      'registered_by', case when s.status = 'lunas' then s.contact_name || coalesce(' (' || case s.contact_role
          when 'pemilik' then 'pemilik klub' when 'admin' then 'admin klub' when 'pelatih' then 'pelatih'
          when 'manajer' then 'manajer/official' end || ')', '') end,
      'categories', (select jsonb_agg(cc.name_id) from jo.entry_athletes x join jo.entries e on e.id = x.entry_id
                     join jo.categories cc on cc.id = e.category_id where x.athlete_id = a.id and e.status <> 'dibatalkan'));
  end if;
  -- sertifikat juara beregu
  declare tm jo.team_members; tt jo.teams; ts jo.submissions; tr jsonb; tpub boolean;
  begin
    select * into tm from jo.team_members where cert_code = v;
    if tm.team_id is not null then
      select * into tt from jo.teams where id = tm.team_id;
      select * into ts from jo.submissions where id = tt.submission_id;
      select coalesce(published, false) into tpub from jo.team_levels where discipline = tt.discipline and level = tt.level;
      if not coalesce(tpub, false) or ts.status <> 'lunas' then
        return jsonb_build_object('type', 'team_certificate', 'valid', false);
      end if;
      select x into tr from jsonb_array_elements(jo.team_results(tt.discipline, tt.level, false)) x where x->>'team_id' = tt.id::text;
      select * into a from jo.athletes where id = tm.athlete_id;
      return jsonb_build_object('type', 'team_certificate', 'valid', coalesce((tr->>'trophy')::boolean, false),
        'name', a.full_name, 'athlete_no', a.athlete_no, 'team', tt.name, 'club', tr->>'club',
        'discipline', tt.discipline, 'level', tt.level, 'rank', tr->'rank', 'total', tr->'total');
    end if;
  end;
  -- sertifikat medali per alat: <kode sertifikat>-<alat>, mis. CABC123XYZ-VT
  declare v_app text;
  begin
    if v ~ '^[A-Z0-9]+-[A-Z]+$' then
      v_app := split_part(v, '-', 2);
      select * into ea from jo.entry_athletes where cert_code = split_part(v, '-', 1);
      if ea.entry_id is not null then
        select * into en from jo.entries where id = ea.entry_id;
        select * into c from jo.categories where id = en.category_id;
        select * into a from jo.athletes where id = ea.athlete_id;
        select * into s from jo.submissions where id = en.submission_id;
        select x into r from jsonb_array_elements(jo.category_results(c.id)) x where x->>'entry_id' = en.id::text;
        if not c.results_published or s.status <> 'lunas' or (r->'app_medals'->>v_app) is null then
          return jsonb_build_object('type', 'apparatus_certificate', 'valid', false);
        end if;
        return jsonb_build_object('type', 'apparatus_certificate', 'valid', true,
          'name', a.full_name, 'athlete_no', a.athlete_no, 'club', r->>'club', 'region', r->>'region',
          'category_name_id', c.name_id, 'category_name_en', c.name_en, 'discipline', c.discipline,
          'apparatus', v_app,
          'apparatus_name_id', (select x->>'id' from jo.disciplines d cross join jsonb_array_elements(d.apparatus) x where d.code = c.discipline and x->>'code' = v_app),
          'apparatus_name_en', (select x->>'en' from jo.disciplines d cross join jsonb_array_elements(d.apparatus) x where d.code = c.discipline and x->>'code' = v_app),
          'medal', r->'app_medals'->>v_app, 'score', r->'scores'->v_app);
      end if;
    end if;
  end;
  select * into ea from jo.entry_athletes where cert_code = v;
  if ea.entry_id is not null then
    select * into en from jo.entries where id = ea.entry_id;
    select * into c from jo.categories where id = en.category_id;
    select * into a from jo.athletes where id = ea.athlete_id;
    select * into s from jo.submissions where id = en.submission_id;
    if not c.results_published or s.status <> 'lunas' or en.status <> 'aktif' then
      return jsonb_build_object('type', 'certificate', 'valid', false);
    end if;
    select x into r from jsonb_array_elements(jo.category_results(c.id)) x where x->>'entry_id' = en.id::text;
    return jsonb_build_object('type', 'certificate', 'valid', true,
      'name', a.full_name, 'athlete_no', a.athlete_no, 'club', r->>'club', 'region', r->>'region',
      'category_id', c.id, 'category_name_id', c.name_id, 'category_name_en', c.name_en, 'discipline', c.discipline,
      'rank', r->'rank', 'award_rank', r->'award_rank', 'medal', r->'medal', 'mini', r->'mini', 'total', r->'total',
      'priangan', r->'priangan', 'priangan_rank', r->'priangan_rank', 'priangan_medal', r->'priangan_medal');
  end if;
  return jsonb_build_object('type', null, 'valid', false);
end $$;


-- ---------------------------------------------------------------------
-- Musik Ritmik: lihat & ganti tautan (kode pendaftaran + email)
-- ---------------------------------------------------------------------
create or replace function jo.music_json(s jo.submissions) returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'code', s.code, 'contact_name', s.contact_name, 'status', s.status,
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
        'entry_id', e.id, 'athlete_name', a.full_name, 'athlete_no', a.athlete_no,
        'category_name_id', c.name_id, 'category_name_en', c.name_en, 'apparatus', c.apparatus,
        'music', e.music, 'music_status', e.music_status, 'music_note', e.music_note,
        'music_changes', e.music_changes, 'music_updated_at', e.music_updated_at,
        'startlist_published', c.startlist_published,
        'complete', (select bool_and(coalesce(e.music->>x, '') <> '') from unnest(c.apparatus) x),
        'can_fill', not c.scores_locked and exists (select 1 from unnest(c.apparatus) x where coalesce(e.music->>x, '') = ''),
        'can_fix', e.music_status = 'tidak_bisa' and not c.scores_locked,
        'can_change', e.music_status <> 'tidak_bisa' and e.music_changes < 1 and not c.startlist_published
      ) order by a.sort), '[]'::jsonb)
      from jo.entries e join jo.categories c on c.id = e.category_id
      join jo.entry_athletes ea on ea.entry_id = e.id join jo.athletes a on a.id = ea.athlete_id
      where e.submission_id = s.id and e.status <> 'dibatalkan' and c.discipline = 'RG')
  )
$$;

create or replace function jo.music_auth(p_code text, p_email text) returns jo.submissions
language plpgsql volatile set search_path = '' as $$
declare v_uid uuid := auth.uid(); s jo.submissions;
begin
  if v_uid is null then raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION'; end if;
  if (select count(*) from jo.rate_events where uid = v_uid and action = 'music' and at > now() - interval '1 hour') >= 30 then
    raise exception 'Terlalu banyak percobaan. Coba lagi dalam satu jam.' using hint = 'ERR_RATE';
  end if;
  insert into jo.rate_events (uid, action) values (v_uid, 'music');
  select * into s from jo.submissions
   where code = upper(trim(coalesce(p_code,''))) and lower(contact_email) = lower(trim(coalesce(p_email,'')))
     and discipline = 'RG' and status <> 'dibatalkan';
  if s.id is null then
    raise exception 'Kode pendaftaran Ritmik dan email penanggung jawab tidak cocok.' using hint = 'ERR_NOT_FOUND';
  end if;
  return s;
end $$;

create or replace function public.public_music_lookup(p_code text, p_email text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare s jo.submissions;
begin
  s := jo.music_auth(p_code, p_email);
  return jo.music_json(s);
end $$;

drop function if exists public.public_music_set(text, text, uuid, text);
-- v6: tautan per nomor (alat). Mengganti tautan yang sudah ada = satu kesempatan ganti per atlet
-- (boleh beberapa nomor sekaligus). Mengisi nomor yang kosong atau memperbaiki tautan "tidak bisa dibuka" tidak memakai jatah.
create or replace function public.public_music_set(p_code text, p_email text, p_entry uuid, p_music jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare s jo.submissions; e jo.entries; c jo.categories; k text; v_url text; v_old text;
        v_new jsonb; v_replaced integer := 0; v_changed integer := 0; v_action text;
begin
  s := jo.music_auth(p_code, p_email);
  select * into e from jo.entries where id = p_entry and submission_id = s.id and status <> 'dibatalkan' for update;
  if e.id is null then raise exception 'Atlet tidak ditemukan di pendaftaran ini.' using hint = 'ERR_NOT_FOUND'; end if;
  select * into c from jo.categories where id = e.category_id;
  if c.discipline <> 'RG' then raise exception 'Tautan musik hanya untuk Ritmik.'; end if;
  if c.scores_locked then
    raise exception 'Nilai kategori ini sudah dikunci; musik tidak bisa diubah lagi.' using hint = 'ERR_MUSIC_CLOSED';
  end if;
  v_new := e.music;
  foreach k in array c.apparatus loop
    v_url := trim(coalesce(p_music->>k, ''));
    v_old := nullif(e.music->>k, '');
    if v_url = '' then
      if v_old is null then
        raise exception 'Isi tautan musik %.', jo.apparatus_label('RG', k) using hint = 'ERR_MUSIC';
      end if;
      continue;
    end if;
    if not jo.valid_drive_url(v_url) then
      raise exception 'Tautan % harus dari Google Drive (diawali https://drive.google.com/).', jo.apparatus_label('RG', k) using hint = 'ERR_MUSIC';
    end if;
    if v_old is distinct from v_url then
      v_changed := v_changed + 1;
      if v_old is not null then v_replaced := v_replaced + 1; end if;
      v_new := v_new || jsonb_build_object(k, v_url);
    end if;
  end loop;
  if v_changed = 0 then raise exception 'Tidak ada tautan yang berubah.' using hint = 'ERR_MUSIC'; end if;
  if e.music_status = 'tidak_bisa' then
    v_action := 'perbaiki';
  elsif v_replaced > 0 then
    v_action := 'ganti';
    if c.startlist_published then
      raise exception 'Batas ganti musik sudah lewat: start list kategori ini sudah terbit. Hubungi narahubung Ritmik.' using hint = 'ERR_MUSIC_CLOSED';
    end if;
    if e.music_changes >= 1 then
      raise exception 'Musik atlet ini sudah pernah diganti. Kesempatan ganti hanya satu kali.' using hint = 'ERR_MUSIC_USED';
    end if;
  else
    v_action := 'isi';
  end if;
  update jo.entries set music = v_new, music_status = 'menunggu', music_note = null, music_updated_at = now(),
    music_changes = music_changes + case when v_action = 'ganti' then 1 else 0 end,
    music_checked_by = null, music_checked_at = null
   where id = e.id;
  insert into jo.music_log (entry_id, action, apparatus, old_url, new_url)
  select e.id, v_action, x.key, e.music->>x.key, x.value from jsonb_each_text(v_new) x
   where (e.music->>x.key) is distinct from x.value;
  perform jo.log(null, 'musik_' || v_action, 'entry', e.id::text, jsonb_build_object('code', s.code, 'old', e.music, 'new', v_new));
  perform jo.queue_music_email(e.id, 'musik_diterima');
  return jo.music_json(s);
end $$;

-- ---------------------------------------------------------------------
-- Hasil beregu yang sudah dipublikasikan
-- ---------------------------------------------------------------------
create or replace function public.public_team_results(p_discipline text) returns jsonb
language sql stable security definer set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'discipline', tl.discipline, 'level', tl.level, 'published_at', tl.published_at,
    'results', jo.team_results(tl.discipline, tl.level, false)
  ) order by tl.discipline, (select min(c.sort) from jo.categories c where c.discipline = tl.discipline and c.level = tl.level)), '[]'::jsonb)
  from jo.team_levels tl
  where tl.published and (p_discipline is null or tl.discipline = p_discipline)
$$;

-- ---------------------------------------------------------------------
-- Antrean email untuk Google Apps Script (diamankan dengan secret)
-- ---------------------------------------------------------------------
create or replace function public.outbox_claim(p_secret text, p_limit integer default 20) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare r jsonb;
begin
  if jo.setting_text('outbox_secret_hash') is null or jo.sha256(coalesce(p_secret,'')) <> jo.setting_text('outbox_secret_hash') then
    raise exception 'Secret salah.' using hint = 'ERR_SECRET';
  end if;
  insert into jo.settings (key, value) values ('outbox_last_poll', to_jsonb(now()))
    on conflict (key) do update set value = excluded.value, updated_at = now();
  perform jo.expire_unpaid();
  perform jo.bulk_tick();
  with picked as (
    select id from jo.outbox
     where (status = 'pending')
        or (status = 'sending' and claimed_at < now() - interval '10 minutes')
        or (status = 'error' and attempts < 5 and claimed_at < now() - interval '15 minutes')
     order by id limit greatest(1, least(coalesce(p_limit, 20), 50))
     for update skip locked
  ), upd as (
    update jo.outbox o set status = 'sending', claimed_at = now(), attempts = o.attempts + 1
      from picked where o.id = picked.id
    returning o.id, o.to_email, o.cc, o.subject, o.html
  )
  select coalesce(jsonb_agg(jsonb_build_object('id', id, 'to', to_email, 'cc', cc, 'subject', subject, 'html', html) order by id), '[]'::jsonb)
    into r from upd;
  return r;
end $$;

create or replace function public.outbox_report(p_secret text, p_results jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare x jsonb; n integer := 0;
begin
  if jo.setting_text('outbox_secret_hash') is null or jo.sha256(coalesce(p_secret,'')) <> jo.setting_text('outbox_secret_hash') then
    raise exception 'Secret salah.' using hint = 'ERR_SECRET';
  end if;
  for x in select * from jsonb_array_elements(coalesce(p_results, '[]'::jsonb)) loop
    if coalesce((x->>'ok')::boolean, false) then
      update jo.outbox set status = 'sent', sent_at = now(), last_error = null where id = (x->>'id')::bigint;
    elsif coalesce((x->>'release')::boolean, false) then
      -- belum dicoba (mis. kuota harian Gmail habis): kembalikan ke antrean tanpa menambah percobaan
      update jo.outbox set status = 'pending', attempts = greatest(attempts - 1, 0), last_error = left(coalesce(x->>'error',''), 500)
       where id = (x->>'id')::bigint;
    else
      update jo.outbox set status = 'error', last_error = left(coalesce(x->>'error','tidak diketahui'), 500)
       where id = (x->>'id')::bigint;
    end if;
    n := n + 1;
  end loop;
  return jsonb_build_object('updated', n);
end $$;
-- =====================================================================
--  Fungsi KONSOL PANITIA (nama diawali console_)
--  Semua fungsi memeriksa sesi kode akses & peran:
--   owner      : semua + pengaturan + kode akses superadmin
--   superadmin : semua data, ledger, log, kode akses admin/juri
--   admin      : verifikasi, atlet, start list, nilai, hasil (bisa dibatasi 1 disiplin)
--   juri       : input nilai sesuai disiplin/alat/komponen
-- =====================================================================

-- ---------------------------------------------------------------------
-- Masuk / keluar
-- ---------------------------------------------------------------------
create or replace function public.console_login(p_code text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare v_uid uuid := auth.uid(); st jo.staff; v_fail integer;
begin
  if v_uid is null then
    raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION';
  end if;
  select count(*) into v_fail from jo.login_attempts
   where uid = v_uid and not ok and at > now() - interval '15 minutes';
  if v_fail >= 8 then
    return jsonb_build_object('ok', false, 'message', 'Terlalu banyak percobaan gagal. Tunggu 15 menit lalu coba lagi.');
  end if;
  select * into st from jo.staff where code_hash = jo.sha256(jo.norm_code(p_code)) and active;
  if st.id is null then
    insert into jo.login_attempts (uid, ok) values (v_uid, false);
    return jsonb_build_object('ok', false, 'message', 'Kode akses tidak dikenal atau sudah dinonaktifkan.');
  end if;
  insert into jo.login_attempts (uid, ok) values (v_uid, true);
  insert into jo.staff_sessions (uid, staff_id, expires_at)
  values (v_uid, st.id, now() + interval '14 hours')
  on conflict (uid) do update set staff_id = excluded.staff_id, created_at = now(), expires_at = excluded.expires_at;
  update jo.staff set last_login_at = now() where id = st.id;
  perform jo.log(st.id, 'masuk', 'staff', st.id::text);
  return jsonb_build_object('ok', true, 'staff', jo.staff_json(st) || jsonb_build_object('pm_enabled', coalesce(jo.setting_bool('pm_enabled'), true)));
end $$;

create or replace function public.console_me() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  select * into st from jo.current_staff();
  if st.id is null then return null; end if;
  return jo.staff_json(st) || jsonb_build_object('pm_enabled', coalesce(jo.setting_bool('pm_enabled'), true));
end $$;

create or replace function public.console_logout() returns jsonb
language sql volatile security definer set search_path = '' as $$
  delete from jo.staff_sessions where uid = auth.uid();
  select jsonb_build_object('ok', true);
$$;

-- ---------------------------------------------------------------------
-- Dasbor
-- ---------------------------------------------------------------------
create or replace function public.console_dashboard() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; d text; is_super boolean;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  perform jo.expire_unpaid();
  d := st.discipline;
  is_super := st.role in ('owner','superadmin');
  return jsonb_build_object(
    'staff', jo.staff_json(st),
    'by_discipline', (select coalesce(jsonb_agg(jsonb_build_object(
        'code', x.code, 'name', x.name_id,
        'submissions', (select count(*) from jo.submissions s where s.discipline = x.code and s.status <> 'dibatalkan'),
        'athletes', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.discipline = x.code and s.status <> 'dibatalkan'),
        'athletes_paid', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.discipline = x.code and s.status = 'lunas'),
        'to_verify', (select count(*) from jo.submissions s where s.discipline = x.code and s.status = 'menunggu_verifikasi'),
        'unpaid', (select count(*) from jo.submissions s where s.discipline = x.code and s.status in ('menunggu_pembayaran','perlu_perbaikan')),
        'docs_pending', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.discipline = x.code and s.status <> 'dibatalkan' and a.doc_status = 'menunggu'),
        'priangan_pending', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id where s.discipline = x.code and s.status <> 'dibatalkan' and e.priangan_status = 'menunggu'),
        'teams', (select count(*) from jo.teams t join jo.submissions s on s.id = t.submission_id where t.discipline = x.code and s.status <> 'dibatalkan'),
        'teams_paid', (select count(*) from jo.teams t join jo.submissions s on s.id = t.submission_id where t.discipline = x.code and s.status = 'lunas'),
        'music_pending', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id where s.discipline = x.code and s.status <> 'dibatalkan' and e.status <> 'dibatalkan' and e.music_status in ('menunggu','belum','tidak_bisa'))
      ) order by x.sort), '[]'::jsonb) from jo.disciplines x where d is null or x.code = d),
    'low_categories', (select coalesce(jsonb_agg(jsonb_build_object('id', c.id, 'name', c.name_id, 'discipline', c.discipline, 'paid', n.paid, 'registered', n.reg) order by c.sort), '[]'::jsonb)
        from jo.categories c
        cross join lateral (select count(*) filter (where s.status = 'lunas') as paid,
                                   count(*) filter (where s.status <> 'dibatalkan') as reg
                              from jo.entries e join jo.submissions s on s.id = e.submission_id
                             where e.category_id = c.id and e.status = 'aktif') n
        where c.active and (d is null or c.discipline = d) and n.reg > 0 and n.reg < 3),
    'money', case when is_super then jsonb_build_object(
        'expected', (select coalesce(sum(total_amount),0) from jo.submissions where status <> 'dibatalkan'),
        'paid', (select coalesce(sum(coalesce(paid_amount, total_amount)),0) from jo.submissions where status = 'lunas'),
        'outstanding', (select coalesce(sum(total_amount),0) from jo.submissions where status in ('menunggu_pembayaran','menunggu_verifikasi','perlu_perbaikan')),
        'mutations_unmatched', (select count(*) from jo.mutations where match_status = 'belum')) end,
    'email', case when is_super then jsonb_build_object(
        'pending', (select count(*) from jo.outbox where status in ('pending','sending')),
        'error', (select count(*) from jo.outbox where status = 'error'),
        'sent', (select count(*) from jo.outbox where status = 'sent'),
        'last_poll', jo.setting('outbox_last_poll')) end,
    'recent', (select coalesce(jsonb_agg(r order by r->>'created_at' desc), '[]'::jsonb) from (
        select jsonb_build_object('id', s.id, 'code', s.code, 'status', s.status, 'created_at', s.created_at,
          'contact_name', s.contact_name, 'discipline', s.discipline, 'total_amount', s.total_amount,
          'club', (select name from jo.clubs where id = s.club_id),
          'n_athletes', (select count(*) from jo.athletes a where a.submission_id = s.id)) r
        from jo.submissions s where d is null or s.discipline = d
        order by s.created_at desc limit 8) q)
  );
end $$;

-- ---------------------------------------------------------------------
-- Pendaftaran: daftar & detail
-- ---------------------------------------------------------------------
create or replace function public.console_submissions(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; f jsonb := coalesce(p_filter, '{}'::jsonb); q text; d text;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  perform jo.expire_unpaid();
  d := coalesce(st.discipline, nullif(f->>'discipline',''));
  q := '%' || lower(coalesce(f->>'q','')) || '%';
  return (select coalesce(jsonb_agg(row_to_json(x)::jsonb order by x.created_at desc), '[]'::jsonb) from (
    select s.id, s.code, s.created_at, s.discipline, s.registrant_type, s.contact_name, s.contact_phone, s.contact_email,
      c.name as club, coalesce(c.kab_kota, (select a.kab_kota from jo.athletes a where a.submission_id = s.id order by a.sort limit 1)) as region,
      (select count(*) from jo.athletes a where a.submission_id = s.id) as n_athletes,
      (select string_agg(a.full_name, ', ' order by a.sort) from jo.athletes a where a.submission_id = s.id) as athlete_names,
      (select string_agg(t.name || ' (' || t.level || ', ' || (select count(*) from jo.team_members m where m.team_id = t.id) || ' pesenam)', '; ' order by t.level, t.name) from jo.teams t where t.submission_id = s.id) as team_name,
      (select count(*) from jo.entries e where e.submission_id = s.id and e.status <> 'dibatalkan' and e.music_status in ('menunggu','belum','tidak_bisa')) as music_pending,
      s.total_amount, s.unique_code, s.status, s.payment_method, s.proof_uploaded_at, s.paid_at,
      (select b.code from jo.bulk_batches b where b.id = s.bulk_batch_id) as bulk_code,
      case when s.payment_method = 'qris' and s.status = 'menunggu_pembayaran' and s.proof_path is null
                and coalesce(jo.rule_int('proof_minutes'), 15) > 0
           then s.created_at + make_interval(mins => jo.rule_int('proof_minutes')) end as expires_at,
      (select count(*) from jo.athletes a where a.submission_id = s.id and a.doc_status = 'menunggu') as docs_pending,
      (select count(*) from jo.entries e where e.submission_id = s.id and e.priangan_status = 'menunggu') as priangan_pending,
      exists (select 1 from jo.mutations m where m.submission_id = s.id and m.match_status in ('otomatis','manual')) as mutation_matched,
      (select count(distinct ea.athlete_id) from jo.entries e join jo.entry_athletes ea on ea.entry_id = e.id
         join jo.athletes a on a.id = ea.athlete_id join jo.categories cat on cat.id = e.category_id
        where e.submission_id = s.id and e.status <> 'dibatalkan'
          and (not cat.active or jo.category_mismatch(cat, a.gender, a.birth_date) is not null)) as rule_issues,
      (select count(*) from jo.athletes a where a.submission_id = s.id and cardinality(jo.athlete_docs_missing(a)) > 0) as docs_missing
    from jo.submissions s left join jo.clubs c on c.id = s.club_id
    where (d is null or s.discipline = d)
      and (nullif(f->>'status','') is null or s.status = f->>'status')
      and (coalesce(f->>'q','') = '' or lower(s.code) like q or lower(s.contact_name) like q
           or lower(coalesce(c.name,'')) like q or lower(s.contact_email) like q
           or s.total_amount::text like q
           or exists (select 1 from jo.athletes a where a.submission_id = s.id and lower(a.full_name) like q))
      and (coalesce(f->>'flag','') = ''
           or (f->>'flag' = 'docs' and exists (select 1 from jo.athletes a where a.submission_id = s.id and a.doc_status = 'menunggu') and s.status <> 'dibatalkan')
           or (f->>'flag' = 'priangan' and exists (select 1 from jo.entries e where e.submission_id = s.id and e.priangan_status = 'menunggu') and s.status <> 'dibatalkan')
           or (f->>'flag' = 'beregu' and exists (select 1 from jo.teams t where t.submission_id = s.id))
           or (f->>'flag' = 'musik' and exists (select 1 from jo.entries e where e.submission_id = s.id and e.status <> 'dibatalkan' and e.music_status in ('menunggu','belum','tidak_bisa')) and s.status <> 'dibatalkan')
           or (f->>'flag' = 'aturan' and s.status <> 'dibatalkan' and exists (select 1 from jo.entries e join jo.entry_athletes ea on ea.entry_id = e.id
                 join jo.athletes a on a.id = ea.athlete_id join jo.categories cat on cat.id = e.category_id
                where e.submission_id = s.id and e.status <> 'dibatalkan'
                  and (not cat.active or jo.category_mismatch(cat, a.gender, a.birth_date) is not null))))
      and (nullif(f->>'category','') is null or exists (select 1 from jo.entries e where e.submission_id = s.id
             and e.status <> 'dibatalkan' and e.category_id = (f->>'category')::integer))
      and (coalesce(f->>'flag','') <> 'berkas' or (s.status <> 'dibatalkan'
             and exists (select 1 from jo.athletes a where a.submission_id = s.id and cardinality(jo.athlete_docs_missing(a)) > 0)))
    order by s.created_at desc
    limit 1000) x);
end $$;

create or replace function public.console_submission(p_id uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into s from jo.submissions where id = p_id;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  perform jo.check_discipline(st, s.discipline);
  return jsonb_build_object(
    'submission', (to_jsonb(s) - 'token' - 'auth_uid')
       || jsonb_build_object('verified_by_name', (select name from jo.staff where id = s.verified_by),
                             'discipline_name', (select name_id from jo.disciplines where code = s.discipline)),
    'club', (select to_jsonb(c) from jo.clubs c where c.id = s.club_id),
    'athletes', (select coalesce(jsonb_agg(to_jsonb(a) - 'ticket_code'
        || jsonb_build_object('age', jo.comp_age(a.birth_date), 'minor', jo.is_minor(a.birth_date),
                              'doc_verified_by_name', (select name from jo.staff where id = a.doc_verified_by))
        order by a.sort), '[]'::jsonb) from jo.athletes a where a.submission_id = s.id),
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', e.id, 'category_id', c.id, 'category', c.name_id, 'level', c.level, 'entry_type', c.entry_type,
        'fee', e.fee, 'priangan_requested', e.priangan_requested, 'priangan_fee', e.priangan_fee,
        'priangan_status', e.priangan_status, 'priangan_note', e.priangan_note, 'status', e.status,
        'team_only', e.team_only, 'discipline', c.discipline,
        'music', e.music, 'apparatus', c.apparatus, 'music_status', e.music_status, 'music_note', e.music_note,
        'music_changes', e.music_changes, 'music_updated_at', e.music_updated_at, 'jabar_only', c.jabar_only,
        'music_checked_by', (select name from jo.staff where id = e.music_checked_by), 'music_checked_at', e.music_checked_at,
        'music_log', (select coalesce(jsonb_agg(jsonb_build_object('at', ml.at, 'action', ml.action, 'apparatus', ml.apparatus, 'old_url', ml.old_url, 'new_url', ml.new_url,
            'staff', (select name from jo.staff where id = ml.staff_id), 'note', ml.note) order by ml.at), '[]'::jsonb)
            from jo.music_log ml where ml.entry_id = e.id),
        'in_team', (select jsonb_build_object('team', t.name, 'submission_id', t.submission_id, 'code', ts.code)
                      from jo.team_members m join jo.teams t on t.id = m.team_id join jo.submissions ts on ts.id = t.submission_id
                     where m.entry_id = e.id and ts.status <> 'dibatalkan' limit 1),
        'athletes', jo.entry_athletes_json(e.id),
        'mismatch', (select string_agg(a.full_name || ': ' || jo.category_mismatch(c, a.gender, a.birth_date), '; ')
                       from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
                      where ea.entry_id = e.id and jo.category_mismatch(c, a.gender, a.birth_date) is not null)
      ) order by c.sort), '[]'::jsonb)
      from jo.entries e join jo.categories c on c.id = e.category_id where e.submission_id = s.id),
    'teams', (select coalesce(jsonb_agg(jsonb_build_object('id', t.id, 'name', t.name, 'level', t.level,
        'members', (select coalesce(jsonb_agg(jsonb_build_object(
            'athlete_id', a.id, 'name', a.full_name, 'athlete_no', a.athlete_no, 'team_only', m.team_only,
            'category', c2.name_id, 'entry_status', e2.status,
            'submission_id', e2.submission_id, 'submission_code', s2.code, 'submission_status', s2.status) order by m.sort), '[]'::jsonb)
          from jo.team_members m join jo.athletes a on a.id = m.athlete_id join jo.entries e2 on e2.id = m.entry_id
          join jo.categories c2 on c2.id = e2.category_id join jo.submissions s2 on s2.id = e2.submission_id
          where m.team_id = t.id)) order by t.level, t.name), '[]'::jsonb)
      from jo.teams t where t.submission_id = s.id),
    'mutations', (select coalesce(jsonb_agg(to_jsonb(m) - 'raw' order by m.trx_time), '[]'::jsonb)
        from jo.mutations m where m.submission_id = s.id),
    'candidate_mutations', (select coalesce(jsonb_agg(to_jsonb(m) - 'raw' order by m.trx_time), '[]'::jsonb)
        from jo.mutations m where m.match_status = 'belum' and m.amount = s.total_amount),
    'emails', (select coalesce(jsonb_agg(jsonb_build_object('kind', o.kind, 'status', o.status, 'created_at', o.created_at, 'sent_at', o.sent_at, 'to', o.to_email) order by o.id), '[]'::jsonb)
        from jo.outbox o where o.submission_id = s.id),
    'history', (select coalesce(jsonb_agg(jsonb_build_object('at', l.at, 'action', l.action,
        'staff', (select name from jo.staff where id = l.staff_id), 'detail', l.detail) order by l.at), '[]'::jsonb)
        from jo.audit l where (l.target_type = 'submission' and l.target_id = s.id::text)
           or (l.target_type = 'athlete' and l.target_id in (select a.id::text from jo.athletes a where a.submission_id = s.id))
           or (l.target_type = 'entry' and l.target_id in (select e.id::text from jo.entries e where e.submission_id = s.id)))
  );
end $$;

-- ---------------------------------------------------------------------
-- Verifikasi pembayaran, dokumen, Priangan
-- ---------------------------------------------------------------------
create or replace function public.console_verify_payment(p_id uuid, p_approve boolean, p_note text default null, p_amount integer default null)
returns jsonb language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions; v_matched boolean;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into s from jo.submissions where id = p_id for update;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  perform jo.check_discipline(st, s.discipline);
  if s.status = 'dibatalkan' then raise exception 'Pendaftaran ini sudah dibatalkan.'; end if;
  if s.bulk_batch_id is not null then raise exception 'Pendaftaran massal: verifikasi transfer di menu Pendaftaran massal.'; end if;

  if p_approve then
    if s.status = 'lunas' then raise exception 'Pendaftaran ini sudah lunas.'; end if;
    v_matched := exists (select 1 from jo.mutations m where m.submission_id = s.id and m.match_status in ('otomatis','manual'));
    if s.payment_method = 'manual' then
      if st.role not in ('owner','superadmin') then
        raise exception 'Pembayaran atlet internasional hanya bisa ditandai lunas oleh superadmin.';
      end if;
      if p_amount is null or p_amount <= 0 then
        raise exception 'Isi nominal yang diterima.';
      end if;
    elsif s.proof_path is null and not v_matched and st.role not in ('owner','superadmin') then
      raise exception 'Belum ada bukti bayar atau mutasi yang cocok. Minta pendaftar mengunggah bukti.';
    end if;
    update jo.submissions set status = 'lunas', paid_amount = coalesce(p_amount, s.total_amount), paid_at = now(),
      verified_by = st.id, verified_at = now(), verify_note = nullif(trim(coalesce(p_note,'')),'')
     where id = s.id;
    perform jo.log(st.id, 'pembayaran_lunas', 'submission', s.id::text,
      jsonb_build_object('code', s.code, 'amount', coalesce(p_amount, s.total_amount), 'note', p_note, 'mutation_match', v_matched));
    perform jo.queue_paid_email(s.id);
  else
    if length(trim(coalesce(p_note,''))) < 5 then
      raise exception 'Tulis alasan penolakan yang jelas (akan dikirim ke pendaftar).';
    end if;
    if s.status = 'lunas' and st.role not in ('owner','superadmin') then
      raise exception 'Membatalkan status lunas hanya bisa dilakukan superadmin.';
    end if;
    update jo.submissions set status = 'perlu_perbaikan', verify_note = trim(p_note),
      verified_by = st.id, verified_at = now(), paid_amount = null, paid_at = null
     where id = s.id;
    perform jo.log(st.id, 'pembayaran_ditolak', 'submission', s.id::text, jsonb_build_object('code', s.code, 'note', p_note, 'was', s.status));
    perform jo.queue_fix_email(s.id);
  end if;
  return public.console_submission(s.id);
end $$;

create or replace function public.console_cancel_submission(p_id uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into s from jo.submissions where id = p_id for update;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  perform jo.check_discipline(st, s.discipline);
  if length(trim(coalesce(p_reason,''))) < 5 then raise exception 'Tulis alasan pembatalan.'; end if;
  if s.status = 'lunas' and st.role not in ('owner','superadmin') then
    raise exception 'Pendaftaran lunas hanya bisa dibatalkan superadmin.';
  end if;
  update jo.submissions set status = 'dibatalkan', cancel_reason = trim(p_reason) where id = s.id;
  update jo.entries set status = 'dibatalkan' where submission_id = s.id;
  perform jo.log(st.id, 'pendaftaran_dibatalkan', 'submission', s.id::text, jsonb_build_object('code', s.code, 'reason', p_reason, 'was', s.status));
  return public.console_submission(s.id);
end $$;

create or replace function public.console_verify_doc(p_athlete uuid, p_valid boolean, p_note text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; a jo.athletes; s jo.submissions;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into a from jo.athletes where id = p_athlete;
  if a.id is null then raise exception 'Atlet tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = a.submission_id;
  perform jo.check_discipline(st, s.discipline);
  if not p_valid and length(trim(coalesce(p_note,''))) < 3 then
    raise exception 'Tulis catatan mengapa dokumen tidak valid.';
  end if;
  update jo.athletes set doc_status = case when p_valid then 'valid' else 'tidak_valid' end,
    doc_note = nullif(trim(coalesce(p_note,'')),''), doc_verified_by = st.id, doc_verified_at = now()
   where id = a.id;
  perform jo.log(st.id, case when p_valid then 'dokumen_valid' else 'dokumen_tidak_valid' end, 'athlete', a.id::text,
    jsonb_build_object('name', a.full_name, 'note', p_note));
  return public.console_submission(s.id);
end $$;

create or replace function public.console_set_priangan(p_entry uuid, p_approve boolean, p_note text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; s jo.submissions;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into e from jo.entries where id = p_entry;
  if e.id is null then raise exception 'Entri tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = e.submission_id;
  perform jo.check_discipline(st, s.discipline);
  if not e.priangan_requested then raise exception 'Entri ini tidak mendaftar kategori Priangan.'; end if;
  if not p_approve and length(trim(coalesce(p_note,''))) < 3 then
    raise exception 'Tulis alasan penolakan Priangan.';
  end if;
  update jo.entries set priangan_status = case when p_approve then 'disetujui' else 'ditolak' end,
    priangan_note = nullif(trim(coalesce(p_note,'')),'') where id = e.id;
  perform jo.log(st.id, case when p_approve then 'priangan_disetujui' else 'priangan_ditolak' end, 'entry', e.id::text,
    jsonb_build_object('note', p_note));
  return public.console_submission(s.id);
end $$;

create or replace function public.console_update_athlete(p_athlete uuid, p_patch jsonb, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; a jo.athletes; s jo.submissions; b jsonb; k text;
  allowed text[] := array['full_name','gender','birth_date','nationality','country','province','kab_kota',
                          'guardian_name','guardian_phone','guardian_email','guardian_relation'];
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into a from jo.athletes where id = p_athlete for update;
  if a.id is null then raise exception 'Atlet tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = a.submission_id;
  perform jo.check_discipline(st, s.discipline);
  if length(trim(coalesce(p_reason,''))) < 3 then raise exception 'Tulis alasan perubahan data.'; end if;
  for k in select jsonb_object_keys(coalesce(p_patch,'{}'::jsonb)) loop
    if not (k = any(allowed)) then raise exception 'Kolom % tidak bisa diubah.', k; end if;
  end loop;
  b := to_jsonb(a);
  update jo.athletes set
    full_name = coalesce(nullif(jo.name_case(p_patch->>'full_name'),''), full_name),
    gender = coalesce(nullif(p_patch->>'gender',''), gender),
    birth_date = coalesce(nullif(p_patch->>'birth_date','')::date, birth_date),
    nationality = coalesce(nullif(p_patch->>'nationality',''), nationality),
    country = coalesce(nullif(trim(p_patch->>'country'),''), country),
    province = case when p_patch ? 'province' then nullif(trim(p_patch->>'province'),'') else province end,
    kab_kota = case when p_patch ? 'kab_kota' then nullif(trim(p_patch->>'kab_kota'),'') else kab_kota end,
    guardian_name = case when p_patch ? 'guardian_name' then nullif(jo.name_case(p_patch->>'guardian_name'),'') else guardian_name end,
    guardian_phone = case when p_patch ? 'guardian_phone' then nullif(trim(p_patch->>'guardian_phone'),'') else guardian_phone end,
    guardian_email = case when p_patch ? 'guardian_email' then nullif(lower(trim(p_patch->>'guardian_email')),'') else guardian_email end,
    guardian_relation = case when p_patch ? 'guardian_relation' then nullif(trim(p_patch->>'guardian_relation'),'') else guardian_relation end
  where id = a.id;
  -- v12: nama, tanggal lahir, jenis kelamin, asal tampil di AIC -> tandai untuk dikirim ulang (bila sudah lunas)
  if exists (select 1 from jo.athletes n where n.id = a.id and (n.full_name, n.birth_date, n.gender, n.nationality, n.country, n.province, n.kab_kota)
                 is distinct from (a.full_name, a.birth_date, a.gender, a.nationality, a.country, a.province, a.kab_kota)) then
    perform jo.mark_aic(a.id);
  end if;
  perform jo.log(st.id, 'data_atlet_diubah', 'athlete', a.id::text,
    jsonb_build_object('reason', p_reason, 'before', (select jsonb_object_agg(x.key, b->x.key) from jsonb_object_keys(p_patch) x(key)), 'after', p_patch));
  return public.console_submission(s.id);
end $$;

create or replace function public.console_move_entry(p_entry uuid, p_category integer, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; s jo.submissions; c_old jo.categories; c_new jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into e from jo.entries where id = p_entry for update;
  if e.id is null then raise exception 'Entri tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = e.submission_id;
  perform jo.check_discipline(st, s.discipline);
  select * into c_old from jo.categories where id = e.category_id;
  select * into c_new from jo.categories where id = p_category;
  if c_new.id is null or c_new.discipline <> c_old.discipline then
    raise exception 'Kategori tujuan harus di disiplin yang sama.';
  end if;
  if c_new.entry_type <> c_old.entry_type then
    raise exception 'Tidak bisa memindahkan antara nomor perorangan dan pasangan.';
  end if;
  if length(trim(coalesce(p_reason,''))) < 3 then raise exception 'Tulis alasan pemindahan (mis. penggabungan kategori).'; end if;
  -- v12: kategori yang sudah punya nilai tidak dipindah; anggota tim tidak pindah level; biaya mengikuti kategori baru
  if exists (select 1 from jo.scores sc where sc.entry_id = e.id) then
    raise exception 'Entri ini sudah punya nilai, tidak bisa dipindah.';
  end if;
  if c_new.level <> c_old.level and exists (select 1 from jo.team_members m where m.entry_id = e.id) then
    raise exception 'Atlet ini anggota tim beregu %. Keluarkan dari tim dulu sebelum pindah level.', c_old.level;
  end if;
  if exists (select 1 from jo.entry_athletes ea join jo.entry_athletes eb on eb.athlete_id = ea.athlete_id and eb.entry_id <> ea.entry_id
              join jo.entries e2 on e2.id = eb.entry_id where ea.entry_id = e.id and e2.category_id = c_new.id) then
    raise exception 'Atlet ini sudah terdaftar di kategori tujuan.';
  end if;
  update jo.entries set fee = case when e.team_only then 0 else c_new.fee end where id = e.id;
  update jo.entries set category_id = c_new.id, session_id = null, group_no = null, start_order = null,
    priangan_requested = c_new.jabar_only,
    priangan_status = case when not c_new.jabar_only then 'tidak' when c_old.jabar_only then priangan_status else 'menunggu' end,
    music_status = case when c_new.discipline = 'RG' and exists (select 1 from unnest(c_new.apparatus) x where coalesce(e.music->>x,'') = '')
                        then 'belum' else music_status end
   where id = e.id;
  perform jo.mark_aic(ea.athlete_id) from jo.entry_athletes ea where ea.entry_id = e.id;
  if not e.team_only and c_new.fee <> e.fee then perform jo.recalc_bill(s.id); end if;
  perform jo.log(st.id, 'pindah_kategori', 'entry', e.id::text,
    jsonb_build_object('from', c_old.name_id, 'to', c_new.name_id, 'reason', p_reason,
                       'old_fee', e.fee, 'new_fee', case when e.team_only then 0 else c_new.fee end));
  return public.console_submission(s.id);
end $$;

create or replace function public.console_set_entry_status(p_entry uuid, p_status text, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; s jo.submissions;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into e from jo.entries where id = p_entry;
  if e.id is null then raise exception 'Entri tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = e.submission_id;
  perform jo.check_discipline(st, s.discipline);
  if p_status not in ('aktif','dns','dibatalkan') then raise exception 'Status tidak dikenal.'; end if;
  if length(trim(coalesce(p_reason,''))) < 3 then raise exception 'Tulis alasan.'; end if;
  update jo.entries set status = p_status where id = e.id;
  perform jo.log(st.id, 'status_entri', 'entry', e.id::text, jsonb_build_object('from', e.status, 'to', p_status, 'reason', p_reason));
  return public.console_submission(s.id);
end $$;

create or replace function public.console_resend_email(p_id uuid, p_kind text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into s from jo.submissions where id = p_id;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  perform jo.check_discipline(st, s.discipline);
  if p_kind = 'pendaftaran' then perform jo.queue_registration_email(s.id);
  elsif p_kind = 'lunas' and s.status = 'lunas' then perform jo.queue_paid_email(s.id);
  elsif p_kind = 'tautan' then perform jo.queue_link_email(s.id);
  else raise exception 'Jenis email tidak sesuai dengan status pendaftaran.'; end if;
  perform jo.log(st.id, 'kirim_ulang_email', 'submission', s.id::text, jsonb_build_object('kind', p_kind));
  return public.console_submission(s.id);
end $$;

-- ---------------------------------------------------------------------
-- Data atlet (tabel & ekspor)
-- ---------------------------------------------------------------------
create or replace function public.console_athletes(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; f jsonb := coalesce(p_filter,'{}'::jsonb); d text; q text;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  perform jo.expire_unpaid();
  d := coalesce(st.discipline, nullif(f->>'discipline',''));
  q := '%' || lower(coalesce(f->>'q','')) || '%';
  return (select coalesce(jsonb_agg(row_to_json(x)::jsonb order by x.athlete_no), '[]'::jsonb) from (
    select a.id, a.athlete_no, a.full_name, a.gender, a.birth_date, jo.comp_age(a.birth_date) as age,
      a.nationality, a.country, a.province, a.kab_kota, coalesce(c.name, 'Perorangan') as club,
      c.kab_kota as club_kab_kota, c.province as club_province,
      s.discipline, s.code as submission_code, s.id as submission_id, s.status as payment_status,
      a.doc_status, a.guardian_name, a.guardian_phone, a.guardian_email, a.guardian_relation,
      s.contact_name, s.contact_phone, s.contact_email,
      (select string_agg(cat.name_id || case when e.team_only then ' [khusus beregu]' else '' end
                         || case when e.priangan_requested then ' [cek Jawa Barat: ' || e.priangan_status || ']' else '' end, '; ' order by cat.sort)
         from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories cat on cat.id = e.category_id
        where ea.athlete_id = a.id and e.status <> 'dibatalkan') as categories,
      a.id_doc_path, a.photo_path, a.akte_path, a.ktp_path, a.ijazah_path, a.passport_path, a.bpjs_path,
      a.bpjs_path is not null as has_bpjs, a.aic_update_pending, a.aic_reissued_at,
      (select string_agg(cat.name_id || ': ' || coalesce(case when not cat.active then 'kategori dinonaktifkan' end,
                                                         jo.category_mismatch(cat, a.gender, a.birth_date)), '; ' order by cat.sort)
         from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories cat on cat.id = e.category_id
        where ea.athlete_id = a.id and e.status <> 'dibatalkan'
          and (not cat.active or jo.category_mismatch(cat, a.gender, a.birth_date) is not null)) as rule_issue,
      array_to_string(jo.athlete_docs_missing(a), ', ') as docs_missing, s.bulk_batch_id is not null as is_bulk
    from jo.athletes a join jo.submissions s on s.id = a.submission_id
    left join jo.clubs c on c.id = s.club_id
    where (d is null or s.discipline = d)
      and (coalesce(f->>'include_cancelled','false') = 'true' or s.status <> 'dibatalkan')
      and (nullif(f->>'status','') is null or s.status = f->>'status')
      and (coalesce(f->>'q','') = '' or lower(a.full_name) like q or lower(coalesce(a.athlete_no,'')) like q
           or lower(coalesce(c.name,'')) like q or lower(coalesce(a.kab_kota,'')) like q)
      and (nullif(f->>'category','') is null or exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id
             where ea.athlete_id = a.id and e.status <> 'dibatalkan' and e.category_id = (f->>'category')::integer))
  ) x where (coalesce(f->>'flag','') <> 'aturan' or x.rule_issue is not null)
          and (coalesce(f->>'flag','') <> 'berkas' or coalesce(x.docs_missing, '') <> ''));
end $$;

-- ---------------------------------------------------------------------
-- Kategori & disiplin
-- ---------------------------------------------------------------------
create or replace function public.console_categories(p_discipline text default null) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; d text;
begin
  st := jo.require_staff(array['owner','superadmin','admin','juri','td','pemantau']);
  d := coalesce(st.discipline, nullif(p_discipline,''));
  return jsonb_build_object(
    'disciplines', (select coalesce(jsonb_agg(to_jsonb(x) order by x.sort), '[]'::jsonb) from jo.disciplines x where d is null or x.code = d),
    'team_levels', coalesce(jo.setting('team_levels'), '{}'::jsonb),
    'categories', (select coalesce(jsonb_agg(to_jsonb(c) || jsonb_build_object(
        'registered', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id where e.category_id = c.id and e.status = 'aktif' and s.status <> 'dibatalkan'),
        'paid', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id where e.category_id = c.id and e.status = 'aktif' and s.status = 'lunas'),
        'priangan', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id where e.category_id = c.id and e.status = 'aktif' and s.status = 'lunas' and e.priangan_status = 'disetujui'),
        'delegations', (select count(distinct coalesce(s.club_id::text, s.id::text)) from jo.entries e join jo.submissions s on s.id = e.submission_id where e.category_id = c.id and e.status = 'aktif' and s.status = 'lunas')
      ) order by c.sort, c.id), '[]'::jsonb) from jo.categories c where d is null or c.discipline = d)
  );
end $$;

create or replace function public.console_update_category(p_id integer, p_patch jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories; k text;
  allowed text[] := array['name_id','name_en','age_label','birth_year_min','birth_year_max','fee','apparatus',
                          'max_per_club','allow_priangan','medal_rule','exhibition','active','note','sort'];
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c from jo.categories where id = p_id for update;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  for k in select jsonb_object_keys(coalesce(p_patch,'{}'::jsonb)) loop
    if not (k = any(allowed)) then raise exception 'Kolom % tidak bisa diubah.', k; end if;
    if st.role = 'admin' and k not in ('exhibition','note') then
      raise exception 'Admin disiplin hanya bisa mengubah status eksibisi dan catatan. Perubahan lain oleh superadmin.';
    end if;
  end loop;
  update jo.categories set
    name_id = coalesce(p_patch->>'name_id', name_id),
    name_en = coalesce(p_patch->>'name_en', name_en),
    age_label = case when p_patch ? 'age_label' then p_patch->>'age_label' else age_label end,
    birth_year_min = case when p_patch ? 'birth_year_min' then nullif(p_patch->>'birth_year_min','')::integer else birth_year_min end,
    birth_year_max = case when p_patch ? 'birth_year_max' then nullif(p_patch->>'birth_year_max','')::integer else birth_year_max end,
    fee = coalesce((p_patch->>'fee')::integer, fee),
    apparatus = case when p_patch ? 'apparatus' then (select coalesce(array_agg(upper(x)), '{}') from jsonb_array_elements_text(p_patch->'apparatus') x) else apparatus end,
    max_per_club = case when p_patch ? 'max_per_club' then nullif(p_patch->>'max_per_club','')::integer else max_per_club end,
    allow_priangan = coalesce((p_patch->>'allow_priangan')::boolean, allow_priangan),
    medal_rule = coalesce(p_patch->'medal_rule', medal_rule),
    exhibition = coalesce((p_patch->>'exhibition')::boolean, exhibition),
    active = coalesce((p_patch->>'active')::boolean, active),
    note = case when p_patch ? 'note' then p_patch->>'note' else note end,
    sort = coalesce((p_patch->>'sort')::integer, sort)
  where id = c.id;
  perform jo.log(st.id, 'kategori_diubah', 'category', c.id::text,
    jsonb_build_object('before', (select jsonb_object_agg(x.key, to_jsonb(c)->x.key) from jsonb_object_keys(p_patch) x(key)), 'after', p_patch));
  return public.console_categories(c.discipline);
end $$;

create or replace function public.console_update_discipline(p_code text, p_patch jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; d jo.disciplines;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into d from jo.disciplines where code = p_code;
  if d.code is null then raise exception 'Disiplin tidak ditemukan.'; end if;
  update jo.disciplines set
    registration_open = coalesce((p_patch->>'registration_open')::boolean, registration_open),
    contact_name = case when p_patch ? 'contact_name' then jo.name_case(p_patch->>'contact_name') else contact_name end,
    contact_phone = case when p_patch ? 'contact_phone' then p_patch->>'contact_phone' else contact_phone end,
    date_start = coalesce(nullif(p_patch->>'date_start','')::date, date_start),
    date_end = coalesce(nullif(p_patch->>'date_end','')::date, date_end)
  where code = d.code;
  perform jo.log(st.id, 'disiplin_diubah', 'discipline', d.code, p_patch);
  return public.console_categories(null);
end $$;

-- ---------------------------------------------------------------------
-- Sesi & daftar start
-- ---------------------------------------------------------------------
create or replace function public.console_sessions(p_discipline text) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin','juri','td','pemantau']);
  perform jo.check_discipline(st, p_discipline);
  return (select coalesce(jsonb_agg(to_jsonb(x) order by x.sort, x.day, x.start_time), '[]'::jsonb)
            from jo.sessions x where x.discipline = p_discipline);
end $$;

create or replace function public.console_save_session(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_id integer;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  perform jo.check_discipline(st, p->>'discipline');
  if length(trim(coalesce(p->>'name',''))) < 2 then raise exception 'Isi nama sesi.'; end if;
  if nullif(p->>'id','') is null then
    insert into jo.sessions (discipline, name, day, start_time, sort)
    values (p->>'discipline', trim(p->>'name'), nullif(p->>'day','')::date, nullif(p->>'start_time','')::time, coalesce((p->>'sort')::integer, 0))
    returning id into v_id;
  else
    update jo.sessions set name = trim(p->>'name'), day = nullif(p->>'day','')::date,
      start_time = nullif(p->>'start_time','')::time, sort = coalesce((p->>'sort')::integer, sort)
     where id = (p->>'id')::integer and discipline = p->>'discipline' returning id into v_id;
  end if;
  perform jo.log(st.id, 'sesi_disimpan', 'session', v_id::text, p);
  return public.console_sessions(p->>'discipline');
end $$;

create or replace function public.console_delete_session(p_id integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.sessions;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into x from jo.sessions where id = p_id;
  if x.id is null then raise exception 'Sesi tidak ditemukan.'; end if;
  perform jo.check_discipline(st, x.discipline);
  delete from jo.sessions where id = x.id;
  perform jo.log(st.id, 'sesi_dihapus', 'session', x.id::text, to_jsonb(x));
  return public.console_sessions(x.discipline);
end $$;

create or replace function public.console_startlist(p_category integer) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin','juri','td','pemantau']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  return jsonb_build_object(
    'category', to_jsonb(c),
    'sessions', (select coalesce(jsonb_agg(to_jsonb(x) order by x.sort, x.day, x.start_time), '[]'::jsonb) from jo.sessions x where x.discipline = c.discipline),
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
        'entry_id', e.id, 'athletes', jo.entry_athletes_json(e.id), 'club', jo.entry_club_label(e.id),
        'region', jo.entry_region(e.id), 'session_id', e.session_id, 'group_no', e.group_no,
        'start_order', e.start_order, 'priangan_status', e.priangan_status, 'status', e.status)
        order by e.group_no nulls last, e.start_order nulls last, e.created_at), '[]'::jsonb)
      from jo.entries e join jo.submissions s on s.id = e.submission_id
      where e.category_id = c.id and e.status in ('aktif','dns') and s.status = 'lunas'),
    'unpaid', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id
      where e.category_id = c.id and e.status = 'aktif' and s.status in ('menunggu_pembayaran','menunggu_verifikasi','perlu_perbaikan'))
  );
end $$;

create or replace function public.console_save_startlist(p_category integer, p_rows jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories; r jsonb;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  for r in select * from jsonb_array_elements(coalesce(p_rows,'[]'::jsonb)) loop
    update jo.entries set
      session_id = nullif(r->>'session_id','')::integer,
      group_no = nullif(r->>'group_no','')::integer,
      start_order = nullif(r->>'start_order','')::integer
     where id = (r->>'entry_id')::uuid and category_id = c.id;
  end loop;
  perform jo.log(st.id, 'start_list_disimpan', 'category', c.id::text, jsonb_build_object('rows', jsonb_array_length(coalesce(p_rows,'[]'::jsonb))));
  return public.console_startlist(c.id);
end $$;

create or replace function public.console_draw_order(p_category integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  if c.startlist_published then raise exception 'Start list sudah dipublikasikan. Batalkan publikasi dulu untuk mengundi ulang.'; end if;
  with x as (
    select e.id, row_number() over (partition by e.group_no order by random()) as rn
      from jo.entries e join jo.submissions s on s.id = e.submission_id
     where e.category_id = c.id and e.status = 'aktif' and s.status = 'lunas'
  )
  update jo.entries e set start_order = x.rn from x where e.id = x.id;
  perform jo.log(st.id, 'undian_urutan', 'category', c.id::text);
  return public.console_startlist(c.id);
end $$;

create or replace function public.console_publish_startlist(p_category integer, p_publish boolean) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  update jo.categories set startlist_published = p_publish where id = c.id;
  perform jo.log(st.id, case when p_publish then 'start_list_dipublikasikan' else 'start_list_ditarik' end, 'category', c.id::text);
  return public.console_startlist(c.id);
end $$;

-- ---------------------------------------------------------------------
-- Penilaian
-- ---------------------------------------------------------------------
create or replace function public.console_score_sheet(p_category integer) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; c jo.categories; d jo.disciplines; is_juri boolean; apps jsonb; comps jsonb; res jsonb;
begin
  st := jo.require_staff(array['owner','superadmin','admin','juri','td','pemantau']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  select * into d from jo.disciplines where code = c.discipline;
  is_juri := st.role = 'juri';

  select coalesce(jsonb_agg(x order by array_position(c.apparatus, x->>'code')), '[]'::jsonb) into apps
    from jsonb_array_elements(d.apparatus) x
   where (x->>'code') = any(c.apparatus)
     and (not is_juri or st.apparatus is null or (x->>'code') = any(st.apparatus));

  select coalesce(jsonb_agg(x), '[]'::jsonb) into comps
    from jsonb_array_elements(d.components) x
   where not is_juri or st.components is null or (x->>'code') = any(st.components);

  if not is_juri then
    res := jo.category_results(c.id);
  end if;

  return jsonb_build_object(
    'category', to_jsonb(c),
    'window', jo.staff_window(st),
    'apparatus', apps,
    'components', comps,
    'role', st.role,
    'locked', c.scores_locked or c.results_published,
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
        'entry_id', e.id, 'athletes', jo.entry_athletes_json(e.id), 'club', jo.entry_club_label(e.id),
        'group_no', e.group_no, 'start_order', e.start_order, 'status', e.status,
        'session', (select name from jo.sessions where id = e.session_id),
        'own', (select coalesce(jsonb_object_agg(sc.apparatus || ':' || sc.component, sc.value), '{}'::jsonb)
                  from jo.scores sc where sc.entry_id = e.id and sc.staff_id = st.id),
        'all', case when is_juri then null else (
            select coalesce(jsonb_agg(jsonb_build_object('apparatus', sc.apparatus, 'component', sc.component,
                     'staff_id', sc.staff_id, 'staff', x.name, 'value', sc.value, 'updated_at', sc.updated_at)
                     order by sc.apparatus, sc.component, x.name), '[]'::jsonb)
              from jo.scores sc join jo.staff x on x.id = sc.staff_id where sc.entry_id = e.id) end,
        'result', case when is_juri then null else (
            select r from jsonb_array_elements(res) r where r->>'entry_id' = e.id::text limit 1) end
      ) order by e.group_no nulls last, e.start_order nulls last, e.created_at), '[]'::jsonb)
      from jo.entries e join jo.submissions s on s.id = e.submission_id
      where e.category_id = c.id and e.status in ('aktif','dns') and s.status = 'lunas')
  );
end $$;

create or replace function public.console_save_score(p_entry uuid, p_apparatus text, p_component text, p_value numeric, p_reason text default null)
returns jsonb language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; c jo.categories; s jo.submissions; old jo.scores;
  v_app text := upper(trim(p_apparatus)); v_comp text := upper(trim(p_component)); v_locked boolean;
begin
  st := jo.require_staff(array['owner','superadmin','admin','juri']);
  select * into e from jo.entries where id = p_entry;
  if e.id is null then raise exception 'Entri tidak ditemukan.'; end if;
  select * into c from jo.categories where id = e.category_id;
  perform jo.check_discipline(st, c.discipline);
  select * into s from jo.submissions where id = e.submission_id;
  if s.status <> 'lunas' or e.status <> 'aktif' then raise exception 'Atlet ini belum lunas atau tidak aktif.'; end if;
  if not (v_app = any(c.apparatus)) then raise exception 'Alat % tidak ada di kategori ini.', v_app; end if;
  if v_comp not in ('D','E','A','PEN','FINAL') then raise exception 'Komponen nilai tidak dikenal.'; end if;
  v_locked := c.scores_locked or c.results_published;
  if st.role = 'juri' then
    perform jo.require_window(st);
    if v_comp = 'FINAL' then raise exception 'Nilai akhir hanya bisa diisi admin.'; end if;
    if st.apparatus is not null and not (v_app = any(st.apparatus)) then raise exception 'Kode akses Anda tidak untuk alat ini.'; end if;
    if st.components is not null and not (v_comp = any(st.components)) then raise exception 'Kode akses Anda tidak untuk komponen ini.'; end if;
    if v_locked then raise exception 'Nilai kategori ini sudah dikunci. Hubungi admin untuk koreksi.'; end if;
  elsif v_locked and length(trim(coalesce(p_reason,''))) < 3 then
    raise exception 'Nilai sudah dikunci. Tulis alasan koreksi.';
  end if;
  if p_value is null or p_value < 0 or p_value > 40 then raise exception 'Nilai harus antara 0 dan 40.'; end if;

  select * into old from jo.scores
   where entry_id = e.id and apparatus = v_app and component = v_comp and staff_id = st.id;
  if old.id is null then
    insert into jo.scores (entry_id, apparatus, component, staff_id, value) values (e.id, v_app, v_comp, st.id, p_value);
    if v_comp = 'FINAL' or v_locked then
      insert into jo.score_log (entry_id, apparatus, component, judge_id, old_value, new_value, changed_by, action, reason)
      values (e.id, v_app, v_comp, st.id, null, p_value, st.id, case when v_comp = 'FINAL' then 'nilai_akhir' else 'input_setelah_kunci' end, nullif(trim(coalesce(p_reason,'')),''));
    end if;
  elsif old.value <> p_value then
    update jo.scores set value = p_value, updated_at = now() where id = old.id;
    insert into jo.score_log (entry_id, apparatus, component, judge_id, old_value, new_value, changed_by, action, reason)
    values (e.id, v_app, v_comp, st.id, old.value, p_value, st.id, 'ubah', nullif(trim(coalesce(p_reason,'')),''));
  end if;
  return jsonb_build_object('ok', true, 'value', p_value,
    'apparatus_score', case when st.role = 'juri' then null else jo.apparatus_score(e.id, v_app) end);
end $$;

create or replace function public.console_delete_score(p_entry uuid, p_apparatus text, p_component text, p_staff uuid default null, p_reason text default null)
returns jsonb language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; c jo.categories; old jo.scores; v_staff uuid;
begin
  st := jo.require_staff(array['owner','superadmin','admin','juri']);
  select * into e from jo.entries where id = p_entry;
  if e.id is null then raise exception 'Entri tidak ditemukan.'; end if;
  select * into c from jo.categories where id = e.category_id;
  perform jo.check_discipline(st, c.discipline);
  v_staff := coalesce(p_staff, st.id);
  if st.role = 'juri' then perform jo.require_window(st); end if;
  if st.role = 'juri' and (v_staff <> st.id or c.scores_locked or c.results_published) then
    raise exception 'Juri hanya bisa menghapus nilainya sendiri sebelum dikunci.';
  end if;
  if st.role <> 'juri' and (v_staff <> st.id or c.scores_locked or c.results_published)
     and length(trim(coalesce(p_reason,''))) < 3 then
    raise exception 'Tulis alasan penghapusan nilai.';
  end if;
  select * into old from jo.scores where entry_id = e.id and apparatus = upper(p_apparatus)
     and component = upper(p_component) and staff_id = v_staff;
  if old.id is null then return jsonb_build_object('ok', true); end if;
  delete from jo.scores where id = old.id;
  insert into jo.score_log (entry_id, apparatus, component, judge_id, old_value, new_value, changed_by, action, reason)
  values (e.id, old.apparatus, old.component, v_staff, old.value, null, st.id, 'hapus', nullif(trim(coalesce(p_reason,'')),''));
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.console_lock_scores(p_category integer, p_lock boolean) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  update jo.categories set scores_locked = p_lock where id = c.id;
  perform jo.log(st.id, case when p_lock then 'nilai_dikunci' else 'nilai_dibuka' end, 'category', c.id::text);
  return public.console_score_sheet(c.id);
end $$;

create or replace function public.console_results(p_category integer) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','pemantau']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  return jsonb_build_object('category', to_jsonb(c),
    'apparatus', (select coalesce(jsonb_agg(x order by array_position(c.apparatus, x->>'code')), '[]'::jsonb)
                    from jo.disciplines d cross join jsonb_array_elements(d.apparatus) x
                   where d.code = c.discipline and (x->>'code') = any(c.apparatus)),
    'results', jo.category_results(c.id),
    'certificates', (select coalesce(jsonb_agg(jsonb_build_object('entry_id', ea.entry_id, 'athlete_id', ea.athlete_id, 'cert_code', ea.cert_code)), '[]'::jsonb)
                       from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id where e.category_id = c.id),
    'signatories', jo.setting('signatories'));
end $$;

create or replace function public.console_publish_results(p_category integer, p_publish boolean) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  if not p_publish and st.role not in ('owner','superadmin') then
    raise exception 'Menarik hasil yang sudah dipublikasikan hanya bisa dilakukan superadmin.';
  end if;
  update jo.categories set results_published = p_publish,
    results_published_at = case when p_publish then now() else null end,
    scores_locked = case when p_publish then true else scores_locked end
   where id = c.id;
  perform jo.log(st.id, case when p_publish then 'hasil_dipublikasikan' else 'hasil_ditarik' end, 'category', c.id::text);
  return public.console_results(c.id);
end $$;

create or replace function public.console_medal_table(p_priangan boolean, p_published_only boolean default true) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','pemantau']);
  return jo.medal_table(coalesce(p_priangan,false), coalesce(p_published_only,true));
end $$;

create or replace function public.console_score_log(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','td']);
  return (select coalesce(jsonb_agg(jsonb_build_object(
      'id', l.id, 'at', l.at, 'action', l.action, 'apparatus', l.apparatus, 'component', l.component,
      'old_value', l.old_value, 'new_value', l.new_value, 'reason', l.reason,
      'judge', (select name from jo.staff where id = l.judge_id),
      'changed_by', (select name from jo.staff where id = l.changed_by),
      'category', c.name_id, 'discipline', c.discipline,
      'athletes', jo.entry_athletes_json(l.entry_id)) order by l.at desc), '[]'::jsonb)
    from jo.score_log l left join jo.entries e on e.id = l.entry_id left join jo.categories c on c.id = e.category_id
    where (nullif(p_filter->>'category_id','') is null or c.id = (p_filter->>'category_id')::integer)
      and (st.discipline is null or c.discipline = st.discipline)
    limit 2000);
end $$;


-- ---------------------------------------------------------------------
-- Musik Ritmik (admin RG ke atas)
-- ---------------------------------------------------------------------
create or replace function public.console_music(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; f jsonb := coalesce(p_filter,'{}'::jsonb);
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  perform jo.check_discipline(st, 'RG');
  return (select coalesce(jsonb_agg(row_to_json(x)::jsonb order by x.category_sort, x.athlete_no), '[]'::jsonb) from (
    select e.id as entry_id, a.full_name, a.athlete_no, c.name_id as category, c.sort as category_sort, c.apparatus,
      coalesce(k.name, 'Perorangan') as club, s.code, s.id as submission_id, s.status as payment_status,
      s.contact_name, s.contact_phone, s.contact_email,
      e.music, e.music_status, e.music_note, e.music_changes, e.music_updated_at,
      (select name from jo.staff where id = e.music_checked_by) as checked_by, e.music_checked_at,
      c.startlist_published
    from jo.entries e join jo.categories c on c.id = e.category_id
    join jo.submissions s on s.id = e.submission_id
    join jo.entry_athletes ea on ea.entry_id = e.id join jo.athletes a on a.id = ea.athlete_id
    left join jo.clubs k on k.id = s.club_id
    where c.discipline = 'RG' and s.status <> 'dibatalkan' and e.status <> 'dibatalkan'
      and (nullif(f->>'status','') is null or e.music_status = f->>'status'
           or (f->>'status' = 'perlu' and e.music_status in ('menunggu','belum','tidak_bisa')))
      and (coalesce(f->>'q','') = '' or lower(a.full_name) like '%' || lower(f->>'q') || '%'
           or lower(coalesce(k.name,'')) like '%' || lower(f->>'q') || '%' or lower(s.code) like '%' || lower(f->>'q') || '%')
  ) x);
end $$;

create or replace function public.console_music_check(p_entry uuid, p_ok boolean, p_note text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into e from jo.entries where id = p_entry for update;
  if e.id is null then raise exception 'Entri tidak ditemukan.'; end if;
  select * into c from jo.categories where id = e.category_id;
  perform jo.check_discipline(st, c.discipline);
  if e.music = '{}'::jsonb then raise exception 'Belum ada tautan musik untuk diperiksa.'; end if;
  if not p_ok and length(trim(coalesce(p_note,''))) < 3 then
    raise exception 'Tulis apa masalahnya (mis. folder belum dibagikan, file kosong). Catatan dikirim ke pendaftar.';
  end if;
  update jo.entries set music_status = case when p_ok then 'ok' else 'tidak_bisa' end,
    music_note = case when p_ok then null else trim(p_note) end, music_checked_by = st.id, music_checked_at = now()
   where id = e.id;
  insert into jo.music_log (entry_id, action, new_url, staff_id, note)
  values (e.id, case when p_ok then 'ok' else 'tidak_bisa' end, e.music::text, st.id, nullif(trim(coalesce(p_note,'')),''));
  perform jo.log(st.id, case when p_ok then 'musik_ok' else 'musik_tidak_bisa' end, 'entry', e.id::text, jsonb_build_object('note', p_note));
  if not p_ok then perform jo.queue_music_email(e.id, 'musik_perbaiki'); end if;
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------------
-- Beregu: daftar & peringkat per level, publikasi
-- ---------------------------------------------------------------------
create or replace function public.console_teams(p_discipline text) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','pemantau']);
  perform jo.check_discipline(st, p_discipline);
  return (select coalesce(jsonb_agg(jsonb_build_object(
      'level', lv.level, 'signatories', jo.setting('signatories'),
      'published', coalesce(tl.published, false), 'published_at', tl.published_at,
      'results', jo.team_results(p_discipline, lv.level, true),
      'pending', (select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'code', s.code, 'name', t.name, 'status', s.status,
                   'club', (select name from jo.clubs where id = s.club_id)) order by t.name), '[]'::jsonb)
                  from jo.teams t join jo.submissions s on s.id = t.submission_id
                 where t.discipline = p_discipline and t.level = lv.level and s.status in ('menunggu_pembayaran','menunggu_verifikasi','perlu_perbaikan'))
    ) order by lv.sort), '[]'::jsonb)
    from (select c.level, min(c.sort) as sort from jo.categories c where c.discipline = p_discipline and c.active group by c.level) lv
    left join jo.team_levels tl on tl.discipline = p_discipline and tl.level = lv.level
    where exists (select 1 from jo.teams t where t.discipline = p_discipline and t.level = lv.level));
end $$;

create or replace function public.console_team_publish(p_discipline text, p_level text, p_publish boolean) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  perform jo.check_discipline(st, p_discipline);
  if not p_publish and st.role not in ('owner','superadmin') then
    raise exception 'Menarik hasil beregu yang sudah dipublikasikan hanya bisa dilakukan superadmin.';
  end if;
  insert into jo.team_levels (discipline, level, published, published_at)
  values (p_discipline, p_level, p_publish, case when p_publish then now() end)
  on conflict (discipline, level) do update set published = excluded.published, published_at = excluded.published_at;
  perform jo.log(st.id, case when p_publish then 'hasil_beregu_dipublikasikan' else 'hasil_beregu_ditarik' end, 'team_level', p_discipline || ' ' || p_level);
  return public.console_teams(p_discipline);
end $$;

-- ---------------------------------------------------------------------
-- Ledger & mutasi (superadmin)
-- ---------------------------------------------------------------------
create or replace function public.console_ledger(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; f jsonb := coalesce(p_filter,'{}'::jsonb);
begin
  st := jo.require_staff(array['owner','superadmin']);
  return jsonb_build_object(
    'rows', (select coalesce(jsonb_agg(row_to_json(x)::jsonb order by x.created_at), '[]'::jsonb) from (
      select s.id, s.code, s.created_at, s.discipline, coalesce(c.name, 'Perorangan') as club, s.registrant_type,
        (select string_agg(t.name || ' (' || t.level || ')', '; ' order by t.level, t.name) from jo.teams t where t.submission_id = s.id) as team_name,
        s.contact_name, s.contact_phone, s.contact_email,
        (select count(*) from jo.athletes a where a.submission_id = s.id) as n_athletes,
        (select count(*) from jo.entries e where e.submission_id = s.id and e.status <> 'dibatalkan') as n_entries,
        s.base_amount, s.team_amount, s.priangan_amount, s.unique_code, s.total_amount, s.status, s.payment_method,
        s.paid_amount, s.paid_at, s.proof_path, s.proof_uploaded_at, s.verify_note,
        (select name from jo.staff where id = s.verified_by) as verified_by, s.verified_at,
        (select jsonb_agg(jsonb_build_object('id', m.id, 'amount', m.amount, 'trx_time', m.trx_time, 'reference', m.reference, 'match_status', m.match_status))
           from jo.mutations m where m.submission_id = s.id) as mutations
      from jo.submissions s left join jo.clubs c on c.id = s.club_id
      where (nullif(f->>'discipline','') is null or s.discipline = f->>'discipline')
        and (nullif(f->>'status','') is null or s.status = f->>'status')) x),
    'summary', (select coalesce(jsonb_agg(jsonb_build_object('discipline', d.code, 'name', d.name_id,
        'expected', (select coalesce(sum(total_amount),0) from jo.submissions s where s.discipline = d.code and s.status <> 'dibatalkan'),
        'paid', (select coalesce(sum(coalesce(paid_amount,total_amount)),0) from jo.submissions s where s.discipline = d.code and s.status = 'lunas'),
        'fees_paid', (select coalesce(sum(base_amount - team_amount),0) from jo.submissions s where s.discipline = d.code and s.status = 'lunas'),
        'team_paid', (select coalesce(sum(team_amount),0) from jo.submissions s where s.discipline = d.code and s.status = 'lunas'),
        'teams_paid', (select count(*) from jo.teams t join jo.submissions s on s.id = t.submission_id where s.discipline = d.code and s.status = 'lunas'),
        'priangan_paid', (select coalesce(sum(priangan_amount),0) from jo.submissions s where s.discipline = d.code and s.status = 'lunas'),
        'unique_paid', (select coalesce(sum(unique_code),0) from jo.submissions s where s.discipline = d.code and s.status = 'lunas'),
        'count_paid', (select count(*) from jo.submissions s where s.discipline = d.code and s.status = 'lunas'),
        'count_open', (select count(*) from jo.submissions s where s.discipline = d.code and s.status in ('menunggu_pembayaran','menunggu_verifikasi','perlu_perbaikan'))
      ) order by d.sort), '[]'::jsonb) from jo.disciplines d),
    'mutations', (select coalesce(jsonb_agg(jsonb_build_object('id', m.id, 'imported_at', m.imported_at, 'batch', m.batch,
        'trx_time', m.trx_time, 'amount', m.amount, 'reference', m.reference, 'description', m.description,
        'match_status', m.match_status, 'submission_code', s.code, 'submission_id', s.id,
        'submission_status', s.status) order by m.trx_time desc nulls last, m.id desc), '[]'::jsonb)
      from jo.mutations m left join jo.submissions s on s.id = m.submission_id)
  );
end $$;

create or replace function public.console_import_mutations(p_rows jsonb, p_batch text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; r jsonb; v_ins integer := 0; v_dup integer := 0; v_match integer := 0; m jo.mutations;
  v_batch text := coalesce(nullif(trim(coalesce(p_batch,'')),''), to_char(now() at time zone 'Asia/Jakarta', 'YYYY-MM-DD HH24:MI'));
  v_cand uuid[]; v_id bigint;
begin
  st := jo.require_staff(array['owner','superadmin']);
  for r in select * from jsonb_array_elements(coalesce(p_rows,'[]'::jsonb)) loop
    if nullif(r->>'amount','') is null or (r->>'amount')::numeric <= 0 then continue; end if;
    v_id := null;
    insert into jo.mutations (imported_by, batch, trx_time, amount, reference, description, raw)
    values (st.id, v_batch, nullif(r->>'trx_time','')::timestamptz, round((r->>'amount')::numeric)::integer,
            nullif(trim(coalesce(r->>'reference','')),''), nullif(trim(coalesce(r->>'description','')),''), r->'raw')
    on conflict do nothing
    returning id into v_id;
    if v_id is null then v_dup := v_dup + 1; else v_ins := v_ins + 1; end if;
  end loop;
  -- pencocokan otomatis: nominal sama persis & hanya satu kandidat
  for m in select * from jo.mutations where match_status = 'belum' and batch = v_batch loop
    select array_agg(s.id) into v_cand from jo.submissions s
     where s.total_amount = m.amount and s.status <> 'dibatalkan'
       and (m.trx_time is null or s.created_at <= m.trx_time + interval '1 day')
       and not exists (select 1 from jo.mutations m2 where m2.submission_id = s.id and m2.match_status in ('otomatis','manual'));
    if array_length(v_cand, 1) = 1 then
      update jo.mutations set submission_id = v_cand[1], match_status = 'otomatis' where id = m.id;
      v_match := v_match + 1;
    end if;
  end loop;
  perform jo.log(st.id, 'impor_mutasi', 'mutation', v_batch,
    jsonb_build_object('inserted', v_ins, 'duplicates', v_dup, 'matched', v_match));
  return jsonb_build_object('batch', v_batch, 'inserted', v_ins, 'duplicates', v_dup, 'matched', v_match,
    'unmatched', (select count(*) from jo.mutations where batch = v_batch and match_status = 'belum'));
end $$;

create or replace function public.console_match_mutation(p_mutation bigint, p_submission uuid, p_status text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; m jo.mutations;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into m from jo.mutations where id = p_mutation;
  if m.id is null then raise exception 'Mutasi tidak ditemukan.'; end if;
  if p_status not in ('manual','abaikan','belum') then raise exception 'Status tidak dikenal.'; end if;
  if p_status = 'manual' and p_submission is null then raise exception 'Pilih pendaftaran yang cocok.'; end if;
  update jo.mutations set submission_id = case when p_status = 'manual' then p_submission else null end,
    match_status = p_status where id = m.id;
  perform jo.log(st.id, 'cocokkan_mutasi', 'mutation', m.id::text,
    jsonb_build_object('submission', p_submission, 'status', p_status, 'amount', m.amount));
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------------
-- Kode akses panitia
-- ---------------------------------------------------------------------
create or replace function jo.new_staff_code() returns text
language sql volatile set search_path = '' as $$
  select 'JO-' || jo.rand_code(4) || '-' || jo.rand_code(4)
$$;

create or replace function public.console_staff_list() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return (select coalesce(jsonb_agg(jo.staff_json(x) order by
      array_position(array['owner','superadmin','admin','td','juri','pemantau','bendahara'], x.role), x.discipline nulls first, x.name), '[]'::jsonb)
    from jo.staff x);
end $$;

-- Pembuatan kode inti (tanpa cek peran pemanggil). Dipakai console_staff_create & persetujuan juri.
create or replace function jo.staff_create(st jo.staff, p jsonb) returns jsonb
language plpgsql volatile set search_path = '' as $$
declare v_code text; v_role text := p->>'role'; x jo.staff;
begin
  if v_role not in ('superadmin','admin','td','juri','pemantau','bendahara') then raise exception 'Peran tidak dikenal.'; end if;
  if v_role = 'superadmin' and st.role <> 'owner' then raise exception 'Hanya owner yang bisa membuat kode superadmin.'; end if;
  if length(trim(coalesce(p->>'name',''))) < 2 then raise exception 'Isi nama pemegang kode.'; end if;
  if nullif(p->>'discipline','') is not null and not exists (select 1 from jo.disciplines where code = p->>'discipline') then
    raise exception 'Disiplin tidak dikenal.';
  end if;
  v_code := jo.new_staff_code();
  insert into jo.staff (name, role, discipline, apparatus, components, code_hash, code_hint, note, created_by, phone, access_windows)
  values (trim(p->>'name'), v_role, nullif(p->>'discipline',''),
    case when jsonb_typeof(p->'apparatus') = 'array' and jsonb_array_length(p->'apparatus') > 0
         then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'apparatus') a) end,
    case when jsonb_typeof(p->'components') = 'array' and jsonb_array_length(p->'components') > 0
         then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'components') a) end,
    jo.sha256(jo.norm_code(v_code)), right(v_code, 4), nullif(trim(coalesce(p->>'note','')),''), st.id,
    nullif(regexp_replace(coalesce(p->>'phone',''), '[^0-9+]', '', 'g'), ''),
    case when v_role = 'juri' then jo.norm_windows(p->'access_windows') end)
  returning * into x;
  perform jo.log(st.id, 'kode_dibuat', 'staff', x.id::text, jsonb_build_object('name', x.name, 'role', x.role, 'discipline', x.discipline));
  return jsonb_build_object('staff', jo.staff_json(x), 'code', v_code);
end $$;

create or replace function public.console_staff_create(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return jo.staff_create(st, p);
end $$;

create or replace function public.console_staff_update(p_id uuid, p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into x from jo.staff where id = p_id for update;
  if x.id is null then raise exception 'Kode tidak ditemukan.'; end if;
  if x.role = 'owner' and st.role <> 'owner' then raise exception 'Kode owner tidak bisa diubah.'; end if;
  if x.role = 'superadmin' and st.role <> 'owner' then raise exception 'Hanya owner yang bisa mengubah kode superadmin.'; end if;
  if x.role = 'owner' and coalesce((p->>'active')::boolean, true) = false then raise exception 'Kode owner tidak bisa dinonaktifkan.'; end if;
  update jo.staff set
    name = coalesce(nullif(trim(p->>'name'),''), name),
    active = coalesce((p->>'active')::boolean, active),
    discipline = case when p ? 'discipline' then nullif(p->>'discipline','') else discipline end,
    apparatus = case when p ? 'apparatus' then
        case when jsonb_typeof(p->'apparatus') = 'array' and jsonb_array_length(p->'apparatus') > 0
             then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'apparatus') a) end
      else apparatus end,
    components = case when p ? 'components' then
        case when jsonb_typeof(p->'components') = 'array' and jsonb_array_length(p->'components') > 0
             then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'components') a) end
      else components end,
    note = case when p ? 'note' then nullif(trim(p->>'note'),'') else note end,
    phone = case when p ? 'phone' then nullif(regexp_replace(coalesce(p->>'phone',''), '[^0-9+]', '', 'g'), '') else phone end,
    access_windows = case when x.role <> 'juri' then null when p ? 'access_windows' then jo.norm_windows(p->'access_windows') else access_windows end
  where id = x.id;
  if coalesce((p->>'active')::boolean, true) = false then
    delete from jo.staff_sessions where staff_id = x.id;
  end if;
  perform jo.log(st.id, 'kode_diubah', 'staff', x.id::text, p);
  return public.console_staff_list();
end $$;

create or replace function public.console_staff_new_code(p_id uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.staff; v_code text;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into x from jo.staff where id = p_id for update;
  if x.id is null then raise exception 'Kode tidak ditemukan.'; end if;
  if x.role in ('owner','superadmin') and st.role <> 'owner' then raise exception 'Hanya owner yang bisa mengganti kode ini.'; end if;
  v_code := jo.new_staff_code();
  update jo.staff set code_hash = jo.sha256(jo.norm_code(v_code)), code_hint = right(v_code, 4) where id = x.id;
  delete from jo.staff_sessions where staff_id = x.id and uid <> auth.uid();
  perform jo.log(st.id, 'kode_diganti', 'staff', x.id::text, jsonb_build_object('name', x.name));
  return jsonb_build_object('staff', jo.staff_json(x), 'code', v_code);
end $$;

-- Hapus kode akses: hanya kode nonaktif tanpa jejak kerja (nilai, verifikasi, dsb.).
-- Kode yang pernah bekerja cukup dinonaktifkan agar namanya tetap muncul di riwayat.
create or replace function public.console_staff_delete(p_id uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.staff; v_work text;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into x from jo.staff where id = p_id for update;
  if x.id is null then raise exception 'Kode tidak ditemukan.'; end if;
  if x.role = 'owner' then raise exception 'Kode owner tidak bisa dihapus.'; end if;
  if x.id = st.id then raise exception 'Anda tidak bisa menghapus kode Anda sendiri.'; end if;
  if x.role = 'superadmin' and st.role <> 'owner' then raise exception 'Hanya owner yang bisa menghapus kode superadmin.'; end if;
  if x.active then raise exception 'Nonaktifkan kode ini dulu, lalu hapus.'; end if;
  v_work := case
    when exists (select 1 from jo.scores where staff_id = x.id)
      or exists (select 1 from jo.score_log where judge_id = x.id or changed_by = x.id) then 'nilai'
    when exists (select 1 from jo.submissions where verified_by = x.id) then 'verifikasi pembayaran'
    when exists (select 1 from jo.athletes where doc_verified_by = x.id) then 'verifikasi dokumen'
    when exists (select 1 from jo.mutations where imported_by = x.id) then 'impor mutasi'
    when exists (select 1 from jo.music_log where staff_id = x.id)
      or exists (select 1 from jo.entries where music_checked_by = x.id) then 'pemeriksaan musik'
  end;
  if v_work is not null then
    raise exception '% sudah tercatat melakukan %. Kode ini cukup dibiarkan nonaktif agar namanya tetap muncul di riwayat.', x.name, v_work
      using hint = 'ERR_STAFF_HAS_WORK';
  end if;
  update jo.audit set detail = coalesce(detail, '{}'::jsonb) || jsonb_build_object('staff_name', x.name), staff_id = null
   where staff_id = x.id;
  update jo.staff set created_by = null where created_by = x.id;
  delete from jo.staff_sessions where staff_id = x.id;
  delete from jo.staff where id = x.id;
  perform jo.log(st.id, 'kode_dihapus', 'staff', x.id::text, jsonb_build_object('name', x.name, 'role', x.role, 'discipline', x.discipline));
  return public.console_staff_list();
end $$;

-- Nominative Form Artistik (format lampiran panitia): daftar pesenam & tim per klub
create or replace function public.console_nominative(p_discipline text, p_club uuid default null) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  if p_discipline not in ('MAG','WAG') then raise exception 'Nominative Form hanya untuk Artistik.'; end if;
  perform jo.check_discipline(st, p_discipline);
  return jsonb_build_object(
    'gymnasts', (select coalesce(jsonb_agg(jsonb_build_object(
        'club', coalesce(k.name, 'Perorangan'), 'name', a.full_name, 'birth_date', a.birth_date,
        'age', 2026 - extract(year from a.birth_date)::integer, 'discipline', c.discipline,
        'level', c.level, 'category', c.age_label, 'athlete_no', a.athlete_no,
        'code', s.code, 'status', s.status, 'priangan', e.priangan_status = 'disetujui')
      order by coalesce(k.name, 'zzz'), c.sort, a.full_name), '[]'::jsonb)
      from jo.entries e join jo.categories c on c.id = e.category_id
      join jo.submissions s on s.id = e.submission_id
      join jo.entry_athletes ea on ea.entry_id = e.id join jo.athletes a on a.id = ea.athlete_id
      left join jo.clubs k on k.id = s.club_id
      where c.discipline = p_discipline and not e.team_only and e.status <> 'dibatalkan' and s.status <> 'dibatalkan'
        and (p_club is null or s.club_id = p_club)),
    'teams', (select coalesce(jsonb_agg(jsonb_build_object(
        'club', coalesce(k.name, 'Perorangan'), 'discipline', t.discipline, 'level', t.level, 'name', t.name,
        'code', s.code, 'status', s.status,
        'members', (select coalesce(jsonb_agg(jsonb_build_object('name', a.full_name, 'team_only', m.team_only) order by m.sort), '[]'::jsonb)
                      from jo.team_members m join jo.athletes a on a.id = m.athlete_id where m.team_id = t.id))
      order by coalesce(k.name, 'zzz'), t.level, t.name), '[]'::jsonb)
      from jo.teams t join jo.submissions s on s.id = t.submission_id left join jo.clubs k on k.id = s.club_id
      where t.discipline = p_discipline and s.status <> 'dibatalkan' and (p_club is null or s.club_id = p_club)),
    'team_levels', coalesce(jo.setting('team_levels'), '{}'::jsonb));
end $$;

-- ---------------------------------------------------------------------
-- Pengaturan, klub, log, email
-- ---------------------------------------------------------------------
create or replace function public.console_settings() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return jsonb_build_object(
    'settings', (select coalesce(jsonb_object_agg(key, value), '{}'::jsonb) from jo.settings where key not in ('outbox_secret_hash')),
    'email_secret_set', jo.setting_text('outbox_secret_hash') is not null,
    'disciplines', (select coalesce(jsonb_agg(to_jsonb(d) order by d.sort), '[]'::jsonb) from jo.disciplines d));
end $$;

create or replace function public.console_save_setting(p_key text, p_value jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
  allowed text[] := array['event_name','registration_open','registration_deadline','payment_deadline_label',
    'priangan_fee','qris_cap','max_athletes','qris_image_url','qris_merchant','payment_note','contact_email',
    'instagram','signatories','email_guardians','venue','site_url'];
begin
  st := jo.require_staff(array['owner','superadmin']);
  if not (p_key = any(allowed)) then raise exception 'Pengaturan % tidak bisa diubah dari konsol.', p_key; end if;
  if p_key = 'site_url' and st.role <> 'owner' then raise exception 'Hanya owner yang bisa mengubah alamat situs.'; end if;
  insert into jo.settings (key, value, updated_at, updated_by) values (p_key, p_value, now(), st.id)
  on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
  perform jo.log(st.id, 'pengaturan_diubah', 'setting', p_key, jsonb_build_object('value', p_value));
  return public.console_settings();
end $$;

create or replace function public.console_new_email_secret() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v text := jo.rand_code(32, '23456789abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ');
begin
  st := jo.require_staff(array['owner']);
  insert into jo.settings (key, value) values ('outbox_secret_hash', to_jsonb(jo.sha256(v)))
  on conflict (key) do update set value = excluded.value, updated_at = now();
  perform jo.log(st.id, 'secret_email_diganti', 'setting', 'outbox_secret_hash');
  return jsonb_build_object('secret', v);
end $$;

create or replace function public.console_clubs() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return (select coalesce(jsonb_agg(to_jsonb(c) || jsonb_build_object(
      'submissions', (select count(*) from jo.submissions s where s.club_id = c.id and s.status <> 'dibatalkan'),
      'athletes', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.club_id = c.id and s.status <> 'dibatalkan'),
      'merged_into_name', (select name from jo.clubs m where m.id = c.merged_into)
    ) order by c.merged_into nulls first, c.name), '[]'::jsonb) from jo.clubs c);
end $$;

create or replace function public.console_save_club(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_id uuid;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  if length(trim(coalesce(p->>'name',''))) < 2 then raise exception 'Isi nama klub.'; end if;
  if nullif(p->>'id','') is null then
    insert into jo.clubs (name, kind, kab_kota, province, country, verified, created_via)
    values (jo.org_case(p->>'name'), coalesce(nullif(p->>'kind',''),'klub'), nullif(trim(coalesce(p->>'kab_kota','')),''),
      nullif(trim(coalesce(p->>'province','')),''), coalesce(nullif(trim(coalesce(p->>'country','')),''),'Indonesia'),
      coalesce((p->>'verified')::boolean, true), 'konsol')
    returning id into v_id;
  else
    update jo.clubs set name = jo.org_case(p->>'name'), kind = coalesce(nullif(p->>'kind',''), kind),
      kab_kota = nullif(trim(coalesce(p->>'kab_kota','')),''), province = nullif(trim(coalesce(p->>'province','')),''),
      country = coalesce(nullif(trim(coalesce(p->>'country','')),''), country),
      verified = coalesce((p->>'verified')::boolean, verified)
     where id = (p->>'id')::uuid returning id into v_id;
  end if;
  perform jo.log(st.id, 'klub_disimpan', 'club', v_id::text, p);
  return public.console_clubs();
end $$;

create or replace function public.console_merge_club(p_from uuid, p_into uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  if p_from = p_into then raise exception 'Pilih dua klub yang berbeda.'; end if;
  if not exists (select 1 from jo.clubs where id = p_into and merged_into is null) then raise exception 'Klub tujuan tidak valid.'; end if;
  update jo.submissions set club_id = p_into where club_id = p_from;
  update jo.clubs set merged_into = p_into where id = p_from;
  update jo.clubs set merged_into = p_into where merged_into = p_from;
  perform jo.log(st.id, 'klub_digabung', 'club', p_from::text, jsonb_build_object('into', p_into));
  return public.console_clubs();
end $$;

create or replace function public.console_audit(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  -- ctx: konteks yang mudah dibaca (kode pendaftaran, klub, nama atlet, kategori) untuk kolom Detail di konsol
  return (select coalesce(jsonb_agg(jsonb_build_object('id', l.id, 'at', l.at, 'action', l.action,
      'staff', coalesce((select name from jo.staff where id = l.staff_id), l.detail->>'staff_name'), 'target_type', l.target_type,
      'target_id', l.target_id, 'detail', l.detail,
      'ctx', case
        when l.target_type = 'athlete' then (select jsonb_build_object('athlete', a.full_name, 'athlete_no', a.athlete_no, 'code', s.code, 'club', c.name)
          from jo.athletes a join jo.submissions s on s.id = a.submission_id left join jo.clubs c on c.id = s.club_id where a.id::text = l.target_id)
        when l.target_type = 'entry' then (select jsonb_build_object('athletes', (select string_agg(a.full_name, ' & ' order by a.sort) from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id where ea.entry_id = e.id),
            'category', k.name_id, 'code', s.code, 'club', c.name)
          from jo.entries e join jo.submissions s on s.id = e.submission_id join jo.categories k on k.id = e.category_id left join jo.clubs c on c.id = s.club_id where e.id::text = l.target_id)
        when l.target_type = 'submission' then (select jsonb_build_object('code', s.code, 'club', c.name, 'contact', s.contact_name, 'athletes', (select count(*) from jo.athletes a where a.submission_id = s.id))
          from jo.submissions s left join jo.clubs c on c.id = s.club_id where s.id::text = l.target_id)
      end) order by l.id desc), '[]'::jsonb)
    from (select * from jo.audit
           where (nullif(p_filter->>'action','') is null or action = p_filter->>'action')
           order by id desc limit coalesce((p_filter->>'limit')::integer, 500)) l);
end $$;

create or replace function public.console_outbox() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return jsonb_build_object(
    'last_poll', jo.setting('outbox_last_poll'),
    'secret_set', jo.setting_text('outbox_secret_hash') is not null,
    'rows', (select coalesce(jsonb_agg(jsonb_build_object('id', o.id, 'created_at', o.created_at, 'kind', o.kind,
        'to', o.to_email, 'cc', o.cc, 'subject', o.subject, 'status', o.status, 'attempts', o.attempts,
        'sent_at', o.sent_at, 'last_error', o.last_error, 'code', s.code) order by o.id desc), '[]'::jsonb)
      from (select * from jo.outbox order by id desc limit 300) o left join jo.submissions s on s.id = o.submission_id));
end $$;

create or replace function public.console_outbox_retry(p_id bigint) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  update jo.outbox set status = 'pending', attempts = 0, last_error = null where id = p_id;
  return public.console_outbox();
end $$;
-- =====================================================================
--  v5: kontak & nomor WA panitia, chat panitia, laporan masalah,
--      pendaftaran juri, hapus klub
-- =====================================================================

-- ---------------------------------------------------------------------
-- Profil sendiri: nomor WhatsApp
-- ---------------------------------------------------------------------
create or replace function public.console_me_update(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_phone text;
begin
  st := jo.require_staff(null);
  if p ? 'phone' then
    v_phone := nullif(regexp_replace(coalesce(p->>'phone',''), '[^0-9+]', '', 'g'), '');
    if v_phone is not null and length(regexp_replace(v_phone, '[^0-9]', '', 'g')) < 9 then
      raise exception 'Nomor WhatsApp tidak valid.';
    end if;
    update jo.staff set phone = v_phone where id = st.id;
  end if;
  return jo.staff_json((select x from jo.staff x where x.id = st.id));
end $$;

-- ---------------------------------------------------------------------
-- Klub: hapus (hanya bila tidak dipakai pendaftaran)
-- ---------------------------------------------------------------------
create or replace function public.console_delete_club(p_id uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; k jo.clubs;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into k from jo.clubs where id = p_id;
  if k.id is null then raise exception 'Klub tidak ditemukan.'; end if;
  if exists (select 1 from jo.submissions where club_id = k.id) then
    raise exception 'Klub % dipakai % pendaftaran. Gabungkan ke klub yang benar, jangan dihapus.', k.name,
      (select count(*) from jo.submissions where club_id = k.id);
  end if;
  if exists (select 1 from jo.clubs where merged_into = k.id) then
    raise exception 'Ada klub lain yang sudah digabung ke klub ini. Klub ini tidak bisa dihapus.';
  end if;
  delete from jo.clubs where id = k.id;
  perform jo.log(st.id, 'klub_dihapus', 'club', k.id::text, jsonb_build_object('name', k.name, 'kab_kota', k.kab_kota, 'province', k.province));
  return public.console_clubs();
end $$;

-- ---------------------------------------------------------------------
-- Chat panitia
--   'all'           : semua pemegang kode
--   'disc:<KODE>'   : panitia/juri disiplin itu + pemegang kode semua disiplin
--   'dm:<id>:<id>'  : percakapan pribadi dua orang (id diurutkan)
-- ---------------------------------------------------------------------
create or replace function jo.chat_can(st jo.staff, p_room text) returns boolean
language sql stable set search_path = '' as $$
  select case
    when p_room = 'all' then true
    when p_room like 'disc:%' then exists (select 1 from jo.disciplines d where d.code = substr(p_room, 6))
                                   and (st.discipline is null or st.discipline = substr(p_room, 6))
    when p_room like 'dm:%' then st.id::text in (split_part(p_room, ':', 2), split_part(p_room, ':', 3))
    else false end
$$;

create or replace function jo.chat_room_label(st jo.staff, p_room text) returns text
language sql stable set search_path = '' as $$
  select case
    when p_room = 'all' then 'Semua panitia'
    when p_room like 'disc:%' then 'Tim ' || coalesce((select name_id from jo.disciplines where code = substr(p_room, 6)), substr(p_room, 6))
    else coalesce((select name from jo.staff x where x.id::text = case when split_part(p_room, ':', 2) = st.id::text
                                                                   then split_part(p_room, ':', 3) else split_part(p_room, ':', 2) end), 'Percakapan')
  end
$$;

create or replace function public.console_chat_rooms() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  return jsonb_build_object(
    'me', st.id,
    'rooms', (select coalesce(jsonb_agg(jsonb_build_object(
        'room', r.room, 'label', jo.chat_room_label(st, r.room), 'kind', case when r.room like 'dm:%' then 'dm' else 'group' end,
        'last', (select jsonb_build_object('id', m.id, 'body', left(m.body, 120), 'sender_name', m.sender_name, 'at', m.created_at)
                   from jo.chat_messages m where m.room = r.room order by m.id desc limit 1),
        'unread', (select count(*) from jo.chat_messages m where m.room = r.room and m.id > coalesce(
                     (select last_id from jo.chat_reads cr where cr.staff_id = st.id and cr.room = r.room), 0)
                     and m.sender is distinct from st.id)
      ) order by r.ord, (select max(id) from jo.chat_messages m where m.room = r.room) desc nulls last), '[]'::jsonb)
      from (
        select 'all' as room, 0 as ord
        union all
        select 'disc:' || d.code, 1 from jo.disciplines d where st.discipline is null or st.discipline = d.code
        union all
        select distinct m.room, 2 from jo.chat_messages m
         where m.room like 'dm:%' and st.id::text in (split_part(m.room, ':', 2), split_part(m.room, ':', 3))
      ) r),
    'people', (select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name, 'role', x.role, 'discipline', x.discipline,
                 'room', 'dm:' || least(x.id::text, st.id::text) || ':' || greatest(x.id::text, st.id::text))
                 order by array_position(array['owner','superadmin','admin','td','juri'], x.role), x.discipline nulls first, x.name), '[]'::jsonb)
               from jo.staff x where x.active and x.id <> st.id));
end $$;

create or replace function public.console_chat_messages(p_room text, p_after bigint default 0) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_max bigint; res jsonb;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  if not jo.chat_can(st, p_room) then raise exception 'Anda tidak termasuk dalam percakapan ini.' using hint = 'ERR_FORBIDDEN'; end if;
  select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'sender', x.sender, 'sender_name', x.sender_name,
           'role', (select role from jo.staff where id = x.sender), 'body', x.body, 'at', x.created_at) order by x.id), '[]'::jsonb),
         max(x.id)
    into res, v_max
    from (select * from jo.chat_messages m where m.room = p_room and m.id > coalesce(p_after, 0)
           order by m.id desc limit 200) x;
  if v_max is not null then
    insert into jo.chat_reads (staff_id, room, last_id) values (st.id, p_room, v_max)
    on conflict (staff_id, room) do update set last_id = greatest(jo.chat_reads.last_id, excluded.last_id);
  end if;
  return jsonb_build_object('room', p_room, 'label', jo.chat_room_label(st, p_room), 'messages', res);
end $$;

create or replace function public.console_chat_send(p_room text, p_body text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_body text := trim(coalesce(p_body, '')); m jo.chat_messages;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  if v_body = '' then raise exception 'Pesan kosong.'; end if;
  if length(v_body) > 4000 then raise exception 'Pesan terlalu panjang (maks. 4000 karakter).'; end if;
  if p_room like 'dm:%' then
    if split_part(p_room, ':', 2) >= split_part(p_room, ':', 3)
       or not exists (select 1 from jo.staff where id::text = split_part(p_room, ':', 2))
       or not exists (select 1 from jo.staff where id::text = split_part(p_room, ':', 3)) then
      raise exception 'Percakapan tidak valid.';
    end if;
  end if;
  if not jo.chat_can(st, p_room) then raise exception 'Anda tidak termasuk dalam percakapan ini.' using hint = 'ERR_FORBIDDEN'; end if;
  if (select count(*) from jo.chat_messages where sender = st.id and created_at > now() - interval '1 minute') >= 30 then
    raise exception 'Terlalu banyak pesan dalam satu menit.';
  end if;
  insert into jo.chat_messages (room, sender, sender_name, body) values (p_room, st.id, st.name, v_body) returning * into m;
  insert into jo.chat_reads (staff_id, room, last_id) values (st.id, p_room, m.id)
  on conflict (staff_id, room) do update set last_id = greatest(jo.chat_reads.last_id, excluded.last_id);
  return jsonb_build_object('id', m.id, 'sender', m.sender, 'sender_name', m.sender_name, 'role', st.role, 'body', m.body, 'at', m.created_at);
end $$;

-- ---------------------------------------------------------------------
-- Laporan masalah
-- ---------------------------------------------------------------------
create or replace function jo.issue_visible(st jo.staff, i jo.issues) returns boolean
language sql stable set search_path = '' as $$
  select st.role in ('owner','superadmin')
      or i.reporter = st.id
      or (st.role in ('admin','td') and (st.discipline is null or i.discipline is null or i.discipline = st.discipline))
$$;

create or replace function jo.issue_json(st jo.staff, i jo.issues) returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object('id', i.id, 'created_at', i.created_at, 'updated_at', i.updated_at,
    'reporter', i.reporter, 'reporter_name', i.reporter_name,
    'reporter_role', (select role from jo.staff where id = i.reporter),
    'discipline', i.discipline, 'title', i.title, 'body', i.body, 'shot_path', i.shot_path,
    'status', i.status, 'handled_by', (select name from jo.staff where id = i.handled_by), 'resolved_at', i.resolved_at,
    'comments', (select count(*) from jo.issue_comments c where c.issue_id = i.id),
    'unread', i.updated_at > coalesce((select seen_at from jo.issue_reads r where r.staff_id = st.id and r.issue_id = i.id), 'epoch'::timestamptz),
    'can_manage', st.role in ('owner','superadmin') or (st.role = 'admin' and (st.discipline is null or i.discipline is null or i.discipline = st.discipline)))
$$;

create or replace function public.console_issues(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; f jsonb := coalesce(p_filter, '{}'::jsonb);
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  return (select coalesce(jsonb_agg(jo.issue_json(st, i) order by (i.status = 'selesai'), i.updated_at desc), '[]'::jsonb)
    from jo.issues i
    where jo.issue_visible(st, i)
      and (nullif(f->>'status','') is null or i.status = f->>'status' or (f->>'status' = 'terbuka' and i.status <> 'selesai'))
      and (coalesce((f->>'mine')::boolean, false) = false or i.reporter = st.id));
end $$;

create or replace function public.console_issue(p_id bigint) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; i jo.issues;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  select * into i from jo.issues where id = p_id;
  if i.id is null or not jo.issue_visible(st, i) then raise exception 'Laporan tidak ditemukan.'; end if;
  insert into jo.issue_reads (staff_id, issue_id, seen_at) values (st.id, i.id, now())
  on conflict (staff_id, issue_id) do update set seen_at = now();
  return jo.issue_json(st, i) || jsonb_build_object('thread', (select coalesce(jsonb_agg(jsonb_build_object(
      'id', c.id, 'staff_name', c.staff_name, 'role', (select role from jo.staff where id = c.staff_id), 'body', c.body, 'at', c.created_at) order by c.id), '[]'::jsonb)
    from jo.issue_comments c where c.issue_id = i.id));
end $$;

create or replace function public.console_issue_create(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; i jo.issues; v_disc text := nullif(p->>'discipline','');
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  if length(trim(coalesce(p->>'title',''))) < 4 then raise exception 'Tulis judul masalah (min. 4 karakter).'; end if;
  if v_disc is not null and not exists (select 1 from jo.disciplines where code = v_disc) then raise exception 'Disiplin tidak dikenal.'; end if;
  if v_disc is null and st.discipline is not null then v_disc := st.discipline; end if;
  if nullif(p->>'shot_path','') is not null and split_part(p->>'shot_path', '/', 1) <> auth.uid()::text then
    raise exception 'Berkas tangkapan layar tidak valid. Unggah ulang.';
  end if;
  if (select count(*) from jo.issues where reporter = st.id and created_at > now() - interval '1 hour') >= 20 then
    raise exception 'Terlalu banyak laporan dalam satu jam.';
  end if;
  insert into jo.issues (reporter, reporter_name, discipline, title, body, shot_path)
  values (st.id, st.name, v_disc, trim(p->>'title'), nullif(trim(coalesce(p->>'body','')),''), nullif(p->>'shot_path',''))
  returning * into i;
  insert into jo.issue_reads (staff_id, issue_id, seen_at) values (st.id, i.id, now()) on conflict do nothing;
  perform jo.log(st.id, 'laporan_dibuat', 'issue', i.id::text, jsonb_build_object('title', i.title, 'discipline', i.discipline));
  return public.console_issue(i.id);
end $$;

create or replace function public.console_issue_comment(p_id bigint, p_body text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; i jo.issues;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  select * into i from jo.issues where id = p_id for update;
  if i.id is null or not jo.issue_visible(st, i) then raise exception 'Laporan tidak ditemukan.'; end if;
  if length(trim(coalesce(p_body,''))) < 1 then raise exception 'Tulis tanggapan.'; end if;
  insert into jo.issue_comments (issue_id, staff_id, staff_name, body) values (i.id, st.id, st.name, trim(p_body));
  update jo.issues set updated_at = now() where id = i.id;
  return public.console_issue(i.id);
end $$;

create or replace function public.console_issue_status(p_id bigint, p_status text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; i jo.issues;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into i from jo.issues where id = p_id for update;
  if i.id is null or not jo.issue_visible(st, i) then raise exception 'Laporan tidak ditemukan.'; end if;
  if not ((jo.issue_json(st, i)->>'can_manage')::boolean) then raise exception 'Laporan ini ditangani admin disiplin lain.'; end if;
  if p_status not in ('baru','diproses','selesai') then raise exception 'Status tidak dikenal.'; end if;
  update jo.issues set status = p_status, updated_at = now(), handled_by = st.id,
    resolved_at = case when p_status = 'selesai' then now() end where id = i.id;
  insert into jo.issue_comments (issue_id, staff_id, staff_name, body)
  values (i.id, st.id, st.name, 'Status diubah menjadi ' || case p_status when 'baru' then 'Baru' when 'diproses' then 'Diproses' else 'Selesai' end || '.');
  perform jo.log(st.id, 'laporan_status', 'issue', i.id::text, jsonb_build_object('status', p_status));
  return public.console_issue(i.id);
end $$;

-- Lencana menu: pesan & laporan yang belum dibaca
create or replace function public.console_unread() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  return jsonb_build_object(
    'chat', (select count(*) from jo.chat_messages m
              where m.sender is distinct from st.id and jo.chat_can(st, m.room)
                and m.id > coalesce((select last_id from jo.chat_reads r where r.staff_id = st.id and r.room = m.room), 0)
                and (m.room like 'dm:%' or m.created_at > now() - interval '14 days')),
    'issues', (select count(*) from jo.issues i where jo.issue_visible(st, i) and i.status <> 'selesai'
                and i.updated_at > coalesce((select seen_at from jo.issue_reads r where r.staff_id = st.id and r.issue_id = i.id), 'epoch'::timestamptz)),
    'jury', case when st.role in ('owner','superadmin','admin') then
              (select count(*) from jo.jury_applications j where j.status = 'baru' and (st.discipline is null or st.discipline = any(j.disciplines))) else 0 end,
    'phone_missing', st.phone is null);
end $$;

-- ---------------------------------------------------------------------
-- Kontak: panitia & juri (semua), pendaftar (admin ke atas & TD)
-- ---------------------------------------------------------------------
create or replace function public.console_contacts() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; v_reg boolean;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  v_reg := st.role in ('owner','superadmin','admin','td');
  return jsonb_build_object(
    'me', st.id,
    'staff', (select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'name', x.name, 'role', x.role, 'discipline', x.discipline,
               'phone', x.phone, 'note', x.note,
               'room', 'dm:' || least(x.id::text, st.id::text) || ':' || greatest(x.id::text, st.id::text))
               order by array_position(array['owner','superadmin','admin','td','juri'], x.role), x.discipline nulls first, x.name), '[]'::jsonb)
              from jo.staff x where x.active),
    'coordinators', (select coalesce(jsonb_agg(jsonb_build_object('discipline', d.code, 'name', d.contact_name, 'phone', d.contact_phone) order by d.sort), '[]'::jsonb)
              from jo.disciplines d where d.contact_name is not null),
    'can_registrants', v_reg,
    'registrants', case when v_reg then (select coalesce(jsonb_agg(jsonb_build_object(
               'submission_id', s.id, 'code', s.code, 'status', s.status, 'discipline', s.discipline,
               'name', s.contact_name, 'role', s.contact_role, 'phone', s.contact_phone, 'email', s.contact_email,
               'club', coalesce(k.name, 'Perorangan'), 'type', s.registrant_type,
               'athletes', (select count(*) from jo.athletes a where a.submission_id = s.id)) order by coalesce(k.name, s.contact_name)), '[]'::jsonb)
              from jo.submissions s left join jo.clubs k on k.id = s.club_id
              where s.status <> 'dibatalkan' and (st.discipline is null or s.discipline = st.discipline)) else '[]'::jsonb end);
end $$;

-- ---------------------------------------------------------------------
-- Pendaftaran juri
-- ---------------------------------------------------------------------
create or replace function jo.queue_jury_email(p_id uuid, p_kind text) returns void
language plpgsql volatile set search_path = '' as $$
declare j jo.jury_applications; title text; body text;
begin
  select * into j from jo.jury_applications where id = p_id;
  if j.id is null or coalesce(j.email, '') = '' then return; end if;
  body := '<p>Halo ' || jo.h(j.full_name) || ',</p>';
  if p_kind = 'juri_diterima' then
    title := 'Pendaftaran juri diterima';
    body := body || '<p>Terima kasih telah mendaftar sebagai juri Jabar Open 2026. Data Anda sudah kami terima dan akan diperiksa panitia. '
      || 'Kami akan menghubungi Anda lewat WhatsApp atau email.</p>'
      || '<p style="font-size:13px;color:#5b6b88">Disiplin: ' || jo.h(array_to_string(j.disciplines, ', ')) || '</p>';
  elsif p_kind = 'juri_disetujui' then
    title := 'Anda terpilih sebagai juri Jabar Open 2026';
    body := body || '<p>Selamat, pendaftaran juri Anda <b>disetujui</b>. Kode akses konsol penilaian akan dikirim panitia secara pribadi lewat WhatsApp. '
      || 'Jangan bagikan kode tersebut kepada siapa pun.</p>'
      || coalesce('<p style="background:#fbf4e1;border-left:4px solid #e4c87d;padding:10px 14px">' || jo.h(j.review_note) || '</p>', '');
  else
    title := 'Pendaftaran juri Jabar Open 2026';
    body := body || '<p>Terima kasih atas minat Anda. Untuk Jabar Open 2026, panitia belum dapat menempatkan Anda sebagai juri.</p>'
      || coalesce('<p style="background:#f4f6fa;border-left:4px solid #cdd6e4;padding:10px 14px">' || jo.h(j.review_note) || '</p>', '');
  end if;
  perform jo.queue_email(null, p_kind, j.email, null, title, jo.email_layout(title, body, 'id'));
end $$;

create or replace function jo.jury_validate(p jsonb, p_require_docs boolean) returns void
language plpgsql stable set search_path = '' as $$
declare d text; v_uid text := auth.uid()::text; dt text;
begin
  if length(trim(coalesce(p->>'full_name',''))) < 3 then raise exception 'Isi nama lengkap.' using hint = 'ERR_JURY'; end if;
  if length(regexp_replace(coalesce(p->>'phone',''), '[^0-9]', '', 'g')) < 9 then raise exception 'Isi nomor WhatsApp yang valid.' using hint = 'ERR_JURY'; end if;
  if p_require_docs and coalesce(p->>'email','') !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'Isi email yang valid.' using hint = 'ERR_JURY'; end if;
  -- v6: satu disiplin saja; Aerobik tidak membuka pendaftaran juri
  if jsonb_typeof(p->'disciplines') <> 'array' or jsonb_array_length(p->'disciplines') <> 1 then
    raise exception 'Pilih satu disiplin.' using hint = 'ERR_JURY';
  end if;
  for d in select jsonb_array_elements_text(p->'disciplines') loop
    if d not in ('MAG','WAG','RG') then raise exception 'Pendaftaran juri hanya untuk Artistik Putra, Artistik Putri, dan Ritmik.' using hint = 'ERR_JURY'; end if;
    if coalesce(p->'brevet'->d->>'level', '') = '' then raise exception 'Pilih tingkat brevet untuk %.', d using hint = 'ERR_JURY'; end if;
  end loop;
  if jsonb_typeof(p->'availability') = 'array' then
    for dt in select jsonb_array_elements_text(p->'availability') loop
      if dt !~ '^2026-12-(1[2-9]|20)$' then raise exception 'Tanggal ketersediaan harus 12–20 Desember 2026.' using hint = 'ERR_JURY'; end if;
    end loop;
  end if;
  if p_require_docs then
    if coalesce(p->>'bpjs_path','') = '' then raise exception 'Unggah kartu BPJS Ketenagakerjaan.' using hint = 'ERR_JURY'; end if;
    if coalesce(p->>'ktp_path','') = '' then raise exception 'Unggah KTP atau identitas.' using hint = 'ERR_JURY'; end if;
    if coalesce(p->>'photo_path','') = '' then raise exception 'Unggah pas foto.' using hint = 'ERR_JURY'; end if;
  end if;
  if (nullif(p->>'ktp_path','') is not null and split_part(p->>'ktp_path','/',1) <> v_uid)
     or (nullif(p->>'photo_path','') is not null and split_part(p->>'photo_path','/',1) <> v_uid)
     or (nullif(p->>'cert_path','') is not null and split_part(p->>'cert_path','/',1) <> v_uid)
     or (nullif(p->>'bpjs_path','') is not null and split_part(p->>'bpjs_path','/',1) <> v_uid) then
    raise exception 'Berkas unggahan tidak valid. Unggah ulang.' using hint = 'ERR_UPLOAD';
  end if;
end $$;

create or replace function jo.jury_insert(p jsonb, p_source text) returns uuid
language plpgsql volatile set search_path = '' as $$
declare v_id uuid;
begin
  insert into jo.jury_applications (source, auth_uid, full_name, phone, email, city, province, disciplines, brevet,
     cert_path, availability, ktp_path, photo_path, bpjs_path, note)
  values (p_source, auth.uid(), jo.name_case(p->>'full_name'), regexp_replace(p->>'phone', '[^0-9+]', '', 'g'),
     nullif(lower(trim(coalesce(p->>'email',''))),''), nullif(trim(coalesce(p->>'city','')),''), nullif(trim(coalesce(p->>'province','')),''),
     (select array_agg(x) from jsonb_array_elements_text(p->'disciplines') x),
     coalesce(p->'brevet', '{}'::jsonb), nullif(p->>'cert_path',''),
     coalesce((select array_agg(x::date order by x) from jsonb_array_elements_text(case when jsonb_typeof(p->'availability') = 'array' then p->'availability' else '[]'::jsonb end) x), '{}'),
     nullif(p->>'ktp_path',''), nullif(p->>'photo_path',''), nullif(p->>'bpjs_path',''), nullif(trim(coalesce(p->>'note','')),''))
  returning id into v_id;
  return v_id;
end $$;

create or replace function public.public_jury_apply(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare v_uid uuid := auth.uid(); v_id uuid;
begin
  if v_uid is null then raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION'; end if;
  if (select count(*) from jo.rate_events where uid = v_uid and action = 'jury' and at > now() - interval '1 hour') >= 5 then
    raise exception 'Terlalu banyak pendaftaran dari perangkat ini. Coba lagi nanti.' using hint = 'ERR_RATE';
  end if;
  insert into jo.rate_events (uid, action) values (v_uid, 'jury');
  perform jo.jury_validate(p, true);
  if exists (select 1 from jo.jury_applications where status <> 'ditolak'
              and regexp_replace(phone, '[^0-9]', '', 'g') = regexp_replace(p->>'phone', '[^0-9]', '', 'g')) then
    raise exception 'Nomor WhatsApp ini sudah terdaftar sebagai pendaftar juri. Hubungi panitia bila ada perubahan data.' using hint = 'ERR_JURY_DUP';
  end if;
  if not coalesce((p->>'consent')::boolean, false) then
    raise exception 'Centang persetujuan pengolahan data.' using hint = 'ERR_CONSENT';
  end if;
  v_id := jo.jury_insert(p, 'publik');
  perform jo.log(null, 'juri_mendaftar', 'jury', v_id::text, jsonb_build_object('name', p->>'full_name', 'disciplines', p->'disciplines'));
  perform jo.queue_jury_email(v_id, 'juri_diterima');
  return jsonb_build_object('ok', true);
end $$;

create or replace function jo.jury_json(j jo.jury_applications) returns jsonb
language sql stable set search_path = '' as $$
  select to_jsonb(j) - 'auth_uid' || jsonb_build_object(
    'staff_name', (select name from jo.staff where id = j.staff_id),
    'staff_active', (select active from jo.staff where id = j.staff_id),
    'reviewed_by_name', (select name from jo.staff where id = j.reviewed_by))
$$;

create or replace function public.console_jury_list(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; f jsonb := coalesce(p_filter, '{}'::jsonb);
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return (select coalesce(jsonb_agg(jo.jury_json(j) order by (j.status <> 'baru'), j.created_at desc), '[]'::jsonb)
    from jo.jury_applications j
    where (st.discipline is null or st.discipline = any(j.disciplines))
      and (nullif(f->>'status','') is null or j.status = f->>'status')
      and (nullif(f->>'discipline','') is null or (f->>'discipline') = any(j.disciplines)));
end $$;

create or replace function public.console_jury_add(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_id uuid; d text;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  perform jo.jury_validate(p, false);
  if st.discipline is not null then
    for d in select jsonb_array_elements_text(p->'disciplines') loop
      if d <> st.discipline then raise exception 'Kode akses Anda hanya untuk disiplin %.', st.discipline; end if;
    end loop;
  end if;
  v_id := jo.jury_insert(p, 'konsol');
  perform jo.log(st.id, 'juri_ditambah', 'jury', v_id::text, jsonb_build_object('name', p->>'full_name'));
  return jo.jury_json((select j from jo.jury_applications j where j.id = v_id));
end $$;

create or replace function public.console_jury_approve(p_id uuid, p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; j jo.jury_applications; v_disc text := nullif(p->>'discipline',''); r jsonb;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into j from jo.jury_applications where id = p_id for update;
  if j.id is null then raise exception 'Pendaftar tidak ditemukan.'; end if;
  if j.status = 'disetujui' and j.staff_id is not null then raise exception 'Pendaftar ini sudah disetujui. Buat kode baru dari Kode akses bila perlu.'; end if;
  if st.discipline is not null and coalesce(v_disc, '') <> st.discipline then
    raise exception 'Kode akses Anda hanya untuk disiplin %. Pilih disiplin itu.', st.discipline;
  end if;
  if v_disc is not null and not (v_disc = any(j.disciplines)) then raise exception 'Pendaftar tidak mendaftar untuk disiplin ini.'; end if;
  r := jo.staff_create(st, jsonb_build_object('name', j.full_name, 'role', 'juri', 'discipline', v_disc,
         'apparatus', coalesce(p->'apparatus', '[]'::jsonb), 'components', coalesce(p->'components', '[]'::jsonb),
         'phone', j.phone, 'note', coalesce(nullif(trim(coalesce(p->>'note','')),''), 'Juri dari pendaftaran'),
         'access_windows', p->'access_windows'));
  update jo.jury_applications set status = 'disetujui', staff_id = (r->'staff'->>'id')::uuid, reviewed_by = st.id, reviewed_at = now(),
    review_note = nullif(trim(coalesce(p->>'message','')),'') where id = j.id;
  perform jo.log(st.id, 'juri_disetujui', 'jury', j.id::text, jsonb_build_object('name', j.full_name, 'discipline', v_disc));
  perform jo.queue_jury_email(j.id, 'juri_disetujui');
  return jsonb_build_object('code', r->>'code', 'staff', r->'staff', 'phone', j.phone, 'name', j.full_name);
end $$;

create or replace function public.console_jury_reject(p_id uuid, p_note text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; j jo.jury_applications;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into j from jo.jury_applications where id = p_id for update;
  if j.id is null then raise exception 'Pendaftar tidak ditemukan.'; end if;
  if st.discipline is not null and not (st.discipline = any(j.disciplines)) then raise exception 'Pendaftar ini bukan untuk disiplin Anda.'; end if;
  if j.status = 'disetujui' then raise exception 'Pendaftar sudah disetujui. Nonaktifkan kodenya di Kode akses bila perlu.'; end if;
  update jo.jury_applications set status = 'ditolak', reviewed_by = st.id, reviewed_at = now(), review_note = nullif(trim(coalesce(p_note,'')),'') where id = j.id;
  perform jo.log(st.id, 'juri_ditolak', 'jury', j.id::text, jsonb_build_object('name', j.full_name));
  perform jo.queue_jury_email(j.id, 'juri_ditolak');
  return public.console_jury_list('{}'::jsonb);
end $$;
-- =====================================================================
--  v6: hapus data oleh owner & superadmin (tercatat di Log; Log hanya
--      bisa dilihat owner & superadmin). Konsol menghapus berkasnya dari
--      penyimpanan memakai daftar berkas yang dikembalikan fungsi.
-- =====================================================================

create or replace function public.console_delete_submission(p_id uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions; v_files jsonb; v_detail jsonb;
begin
  st := jo.require_staff(array['owner','superadmin']);
  if length(trim(coalesce(p_reason,''))) < 3 then raise exception 'Tulis alasan penghapusan (masuk Log).'; end if;
  select * into s from jo.submissions where id = p_id for update;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  if s.bulk_batch_id is not null and s.status <> 'dibatalkan' then
    raise exception 'Pendaftaran ini bagian dari batch pendaftaran massal. Batalkan batchnya lewat halaman Pendaftaran massal (bisa dipulihkan).';
  end if;
  v_detail := jsonb_build_object('code', s.code, 'status', s.status, 'discipline', s.discipline, 'type', s.registrant_type,
    'contact', s.contact_name, 'email', s.contact_email, 'phone', s.contact_phone, 'total', s.total_amount, 'paid', s.paid_amount,
    'club', (select name from jo.clubs where id = s.club_id),
    'athletes', (select jsonb_agg(a.full_name || coalesce(' (' || a.athlete_no || ')', '') order by a.sort) from jo.athletes a where a.submission_id = s.id),
    'team', (select string_agg(t.name || ' ' || t.level, '; ') from jo.teams t where t.submission_id = s.id),
    'reason', trim(p_reason));
  v_files := jo.purge_submission(s.id);
  perform jo.log(st.id, 'pendaftaran_dihapus', 'submission', s.id::text, v_detail);
  return jsonb_build_object('ok', true, 'files', v_files);
end $$;

create or replace function public.console_delete_athlete(p_athlete uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; a jo.athletes; s jo.submissions; v_files jsonb; v_base integer; v_e uuid[];
begin
  st := jo.require_staff(array['owner','superadmin']);
  if length(trim(coalesce(p_reason,''))) < 3 then raise exception 'Tulis alasan penghapusan (masuk Log).'; end if;
  select * into a from jo.athletes where id = p_athlete for update;
  if a.id is null then raise exception 'Atlet tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = a.submission_id for update;
  if s.bulk_batch_id is not null then
    raise exception 'Atlet ini dari pendaftaran massal. Tarik lewat halaman Pendaftaran massal (bisa dipulihkan).';
  end if;
  if (select count(*) from jo.athletes x where x.submission_id = s.id) <= 1 then
    raise exception 'Ini satu-satunya atlet di pendaftaran %. Hapus pendaftarannya.', s.code;
  end if;
  select coalesce(jsonb_agg(distinct jsonb_build_object('bucket', 'dokumen', 'path', x)), '[]'::jsonb) into v_files
    from (select unnest(array[a.id_doc_path, a.akte_path, a.ktp_path, a.ijazah_path, a.passport_path, a.bpjs_path, a.photo_path]) x
          union all select unnest(array[l.old_path, l.new_path]) from jo.athlete_file_log l where l.athlete_id = a.id) y where x is not null;
  -- nomor yang melibatkan atlet ini (termasuk pasangan) ikut dihapus
  v_e := array(select ea.entry_id from jo.entry_athletes ea where ea.athlete_id = a.id);
  delete from jo.score_log where entry_id in (select unnest(v_e));
  delete from jo.scores where entry_id in (select unnest(v_e));
  delete from jo.music_log where entry_id in (select unnest(v_e));
  delete from jo.team_members where athlete_id = a.id or entry_id in (select unnest(v_e));
  delete from jo.entry_athletes where entry_id in (select unnest(v_e));
  delete from jo.entries where id = any(v_e);
  delete from jo.athletes where id = a.id;
  -- tagihan dihitung ulang bila belum lunas (biaya nomor + biaya beregu)
  if s.status <> 'lunas' then
    select coalesce(sum(fee), 0) + s.team_amount into v_base from jo.entries where submission_id = s.id and status <> 'dibatalkan';
    update jo.submissions set base_amount = v_base, priangan_amount = 0,
      total_amount = v_base + unique_code, updated_at = now() where id = s.id;
  end if;
  perform jo.log(st.id, 'atlet_dihapus', 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'athlete', a.full_name, 'athlete_no', a.athlete_no, 'birth_date', a.birth_date,
                       'reason', trim(p_reason), 'old_total', s.total_amount));
  return jsonb_build_object('ok', true, 'files', v_files);
end $$;

create or replace function public.console_delete_jury(p_id uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; j jo.jury_applications; v_files jsonb;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into j from jo.jury_applications where id = p_id for update;
  if j.id is null then raise exception 'Pendaftar juri tidak ditemukan.'; end if;
  select coalesce(jsonb_agg(jsonb_build_object('bucket', 'dokumen', 'path', x)), '[]'::jsonb) into v_files
    from unnest(array[j.ktp_path, j.photo_path, j.cert_path, j.bpjs_path]) x where x is not null;
  delete from jo.jury_applications where id = j.id;
  perform jo.log(st.id, 'juri_dihapus', 'jury', j.id::text,
    jsonb_build_object('name', j.full_name, 'phone', j.phone, 'status', j.status, 'disciplines', j.disciplines,
                       'staff_code_kept', j.staff_id is not null, 'reason', nullif(trim(coalesce(p_reason,'')),'')));
  return jsonb_build_object('ok', true, 'files', v_files);
end $$;

create or replace function public.console_delete_issue(p_id bigint) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; i jo.issues;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into i from jo.issues where id = p_id for update;
  if i.id is null then raise exception 'Laporan tidak ditemukan.'; end if;
  delete from jo.issues where id = i.id;
  perform jo.log(st.id, 'laporan_dihapus', 'issue', i.id::text,
    jsonb_build_object('title', i.title, 'reporter', i.reporter_name, 'status', i.status));
  return jsonb_build_object('ok', true, 'files',
    case when i.shot_path is null then '[]'::jsonb else jsonb_build_array(jsonb_build_object('bucket', 'dokumen', 'path', i.shot_path)) end);
end $$;

create or replace function public.console_delete_chat_message(p_id bigint) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; m jo.chat_messages;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into m from jo.chat_messages where id = p_id for update;
  if m.id is null then raise exception 'Pesan tidak ditemukan.'; end if;
  delete from jo.chat_messages where id = m.id;
  perform jo.log(st.id, 'pesan_dihapus', 'chat', m.id::text,
    jsonb_build_object('room', m.room, 'sender', m.sender_name, 'at', m.created_at, 'body', left(m.body, 300)));
  return jsonb_build_object('ok', true);
end $$;

-- Berkas di penyimpanan yang tidak lagi dipakai data mana pun (mis. pendaftaran kedaluwarsa)
create or replace function public.console_orphan_files() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return (select coalesce(jsonb_agg(jsonb_build_object('bucket', o.bucket_id, 'path', o.name, 'size', (o.metadata->>'size')::bigint, 'at', o.created_at) order by o.created_at), '[]'::jsonb)
    from storage.objects o
    where o.bucket_id in ('dokumen','bukti') and o.created_at < now() - interval '1 hour'
      and not exists (select 1 from jo.submissions s where s.proof_path = o.name)
      and not exists (select 1 from jo.athletes a where o.name in (a.id_doc_path, a.akte_path, a.ktp_path, a.ijazah_path, a.passport_path, a.bpjs_path, a.photo_path))
      and not exists (select 1 from jo.jury_applications j where o.name in (j.ktp_path, j.photo_path, j.cert_path, j.bpjs_path))
      and not exists (select 1 from jo.athlete_file_log l where o.name in (l.old_path, l.new_path))
      and not exists (select 1 from jo.issues i where i.shot_path = o.name)
      and not exists (select 1 from jo.bulk_rows r cross join lateral jsonb_each(coalesce(r.data->'docs','{}'::jsonb)) dd where dd.value->>'path' = o.name)
      and not exists (select 1 from jo.bulk_payments bp where bp.proof_path = o.name));
end $$;

create or replace function public.console_log_files_removed(p_count integer, p_context text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  perform jo.log(st.id, 'berkas_dihapus', 'storage', coalesce(p_context, '-'), jsonb_build_object('count', p_count));
  return jsonb_build_object('ok', true);
end $$;
-- =====================================================================
--  FAQ (15 Okt 2026)
--  Publik: public_faq() hanya butir 'terbit' di kategori aktif.
--  Konsol: owner, superadmin, admin menulis, mengurutkan, menerbitkan,
--          menyembunyikan (draf) dan mengarsipkan. Tidak ada hapus permanen.
-- =====================================================================

create or replace function jo.faq_slug(p_text text, p_except uuid default null) returns text
language plpgsql stable set search_path = '' as $$
declare base text; s text; n integer := 1;
begin
  base := left(trim(both '-' from regexp_replace(lower(coalesce(p_text,'')), '[^a-z0-9]+', '-', 'g')), 52);
  base := trim(both '-' from base);
  if length(base) < 2 then base := 'faq'; end if;
  s := base;
  while exists (select 1 from jo.faq_items where slug = s and (p_except is null or id <> p_except)) loop
    n := n + 1; s := base || '-' || n;
  end loop;
  return s;
end $$;

create or replace function jo.faq_cat_json(p_all boolean) returns jsonb
language sql stable set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('key', c.key, 'name_id', c.name_id, 'name_en', c.name_en,
           'sort', c.sort, 'active', c.active) order by c.sort, c.name_id), '[]'::jsonb)
    from jo.faq_categories c where p_all or c.active
$$;

create or replace function public.public_faq() returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'categories', coalesce((select jsonb_agg(jsonb_build_object('key', c.key, 'name_id', c.name_id, 'name_en', c.name_en) order by c.sort, c.name_id)
        from jo.faq_categories c where c.active
         and exists (select 1 from jo.faq_items i where i.category = c.key and i.status = 'terbit')), '[]'::jsonb),
    'items', coalesce((select jsonb_agg(jsonb_build_object('slug', i.slug, 'category', i.category,
          'q_id', i.q_id, 'a_id', i.a_id, 'q_en', i.q_en, 'a_en', i.a_en) order by c.sort, i.sort, i.created_at)
        from jo.faq_items i join jo.faq_categories c on c.key = i.category
       where i.status = 'terbit' and c.active), '[]'::jsonb))
$$;

create or replace function public.public_faq_count() returns integer
language sql stable security definer set search_path = '' as $$
  select count(*)::integer from jo.faq_items i join jo.faq_categories c on c.key = i.category
   where i.status = 'terbit' and c.active
$$;

create or replace function public.console_faq() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
begin
  perform jo.require_staff(array['owner','superadmin','admin']);
  return jsonb_build_object(
    'categories', jo.faq_cat_json(true),
    'items', coalesce((select jsonb_agg(jsonb_build_object('id', i.id, 'slug', i.slug, 'category', i.category,
          'q_id', i.q_id, 'a_id', i.a_id, 'q_en', i.q_en, 'a_en', i.a_en, 'sort', i.sort, 'status', i.status,
          'updated_at', i.updated_at, 'updated_by', i.updated_by) order by c.sort, i.sort, i.created_at)
        from jo.faq_items i join jo.faq_categories c on c.key = i.category), '[]'::jsonb));
end $$;

create or replace function public.console_faq_save(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.faq_items; v_id uuid; v_cat text; v_slug text; v_status text; v_sort integer;
  v_q text; v_a text; v_qe text; v_ae text;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  v_id := nullif(p->>'id','')::uuid;
  if v_id is not null then
    select * into x from jo.faq_items where id = v_id;
    if x.id is null then raise exception 'Pertanyaan tidak ditemukan.' using hint = 'ERR_NOT_FOUND'; end if;
  end if;
  v_cat := coalesce(nullif(p->>'category',''), x.category);
  if not exists (select 1 from jo.faq_categories where key = v_cat) then raise exception 'Pilih kategori.'; end if;
  v_q := trim(coalesce(p->>'q_id','')); v_a := trim(coalesce(p->>'a_id',''));
  v_qe := nullif(trim(coalesce(p->>'q_en','')),''); v_ae := nullif(trim(coalesce(p->>'a_en','')),'');
  if length(v_q) < 5 then raise exception 'Isi pertanyaan (bahasa Indonesia).'; end if;
  if length(v_a) < 2 then raise exception 'Isi jawaban (bahasa Indonesia).'; end if;
  if length(v_q) > 300 or length(coalesce(v_qe,'')) > 300 then raise exception 'Pertanyaan maksimal 300 karakter.'; end if;
  if length(v_a) > 4000 or length(coalesce(v_ae,'')) > 4000 then raise exception 'Jawaban maksimal 4000 karakter.'; end if;
  if (v_qe is null) <> (v_ae is null) then raise exception 'Versi Inggris perlu pertanyaan dan jawaban sekaligus, atau kosongkan keduanya.'; end if;
  v_status := coalesce(nullif(p->>'status',''), x.status, 'draf');
  if v_status not in ('draf','terbit','arsip') then raise exception 'Status tidak dikenal.'; end if;
  v_slug := nullif(lower(trim(coalesce(p->>'slug',''))),'');
  if v_slug is null then v_slug := coalesce(x.slug, jo.faq_slug(v_q, v_id));
  elsif v_slug !~ '^[a-z0-9-]{2,60}$' then raise exception 'Tautan hanya huruf kecil, angka, dan tanda hubung (2–60 karakter).';
  elsif exists (select 1 from jo.faq_items where slug = v_slug and (v_id is null or id <> v_id)) then
    raise exception 'Tautan "%" sudah dipakai pertanyaan lain.', v_slug;
  end if;
  if v_id is null or x.category <> v_cat then
    select coalesce(max(sort), 0) + 10 into v_sort from jo.faq_items where category = v_cat;
  else v_sort := x.sort; end if;
  if v_id is null then
    insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by)
    values (v_cat, v_slug, v_q, v_a, v_qe, v_ae, v_sort, v_status, st.name) returning id into v_id;
    perform jo.log(st.id, 'faq_dibuat', 'faq', v_id::text, jsonb_build_object('slug', v_slug, 'status', v_status));
  else
    update jo.faq_items set category = v_cat, slug = v_slug, q_id = v_q, a_id = v_a, q_en = v_qe, a_en = v_ae,
      sort = v_sort, status = v_status, updated_at = now(), updated_by = st.name where id = v_id;
    perform jo.log(st.id, 'faq_diubah', 'faq', v_id::text, jsonb_build_object('slug', v_slug, 'status', v_status, 'was_status', x.status));
  end if;
  return public.console_faq();
end $$;

create or replace function public.console_faq_set_status(p_id uuid, p_status text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.faq_items;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  if p_status not in ('draf','terbit','arsip') then raise exception 'Status tidak dikenal.'; end if;
  select * into x from jo.faq_items where id = p_id;
  if x.id is null then raise exception 'Pertanyaan tidak ditemukan.' using hint = 'ERR_NOT_FOUND'; end if;
  update jo.faq_items set status = p_status, updated_at = now(), updated_by = st.name where id = p_id;
  perform jo.log(st.id, 'faq_status', 'faq', p_id::text, jsonb_build_object('slug', x.slug, 'from', x.status, 'to', p_status));
  return public.console_faq();
end $$;

-- geser satu langkah ke atas (-1) atau ke bawah (+1) di dalam kategorinya
create or replace function public.console_faq_move(p_id uuid, p_dir integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.faq_items; ids uuid[]; i integer; j integer; tmp uuid;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into x from jo.faq_items where id = p_id;
  if x.id is null then raise exception 'Pertanyaan tidak ditemukan.' using hint = 'ERR_NOT_FOUND'; end if;
  select array_agg(id order by sort, created_at) into ids from jo.faq_items where category = x.category;
  i := array_position(ids, p_id); j := i + sign(p_dir)::integer;
  if j >= 1 and j <= array_length(ids, 1) then
    tmp := ids[i]; ids[i] := ids[j]; ids[j] := tmp;
  end if;
  update jo.faq_items f set sort = o.n * 10 from unnest(ids) with ordinality as o(id, n) where f.id = o.id;
  return public.console_faq();
end $$;

create or replace function public.console_faq_category_save(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_key text; v_name text; v_sort integer;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  v_name := trim(coalesce(p->>'name_id',''));
  if length(v_name) < 2 then raise exception 'Isi nama kategori.'; end if;
  v_key := nullif(p->>'key','');
  if v_key is not null and exists (select 1 from jo.faq_categories where key = v_key) then
    update jo.faq_categories set name_id = v_name, name_en = nullif(trim(coalesce(p->>'name_en','')),''),
      active = coalesce((p->>'active')::boolean, active) where key = v_key;
    perform jo.log(st.id, 'faq_kategori_diubah', 'faq_category', v_key, p);
  else
    v_key := left(trim(both '-' from regexp_replace(lower(v_name), '[^a-z0-9]+', '-', 'g')), 36);
    if length(v_key) < 2 then v_key := 'kategori'; end if;
    while exists (select 1 from jo.faq_categories where key = v_key) loop v_key := v_key || '-2'; end loop;
    select coalesce(max(sort), 0) + 10 into v_sort from jo.faq_categories;
    insert into jo.faq_categories (key, name_id, name_en, sort, active)
    values (v_key, v_name, nullif(trim(coalesce(p->>'name_en','')),''), v_sort, coalesce((p->>'active')::boolean, true));
    perform jo.log(st.id, 'faq_kategori_dibuat', 'faq_category', v_key, p);
  end if;
  return public.console_faq();
end $$;

create or replace function public.console_faq_category_move(p_key text, p_dir integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; ks text[]; i integer; j integer; tmp text;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select array_agg(key order by sort, name_id) into ks from jo.faq_categories;
  i := array_position(ks, p_key);
  if i is null then raise exception 'Kategori tidak ditemukan.' using hint = 'ERR_NOT_FOUND'; end if;
  j := i + sign(p_dir)::integer;
  if j >= 1 and j <= array_length(ks, 1) then tmp := ks[i]; ks[i] := ks[j]; ks[j] := tmp; end if;
  update jo.faq_categories c set sort = o.n * 10 from unnest(ks) with ordinality as o(key, n) where c.key = o.key;
  return public.console_faq();
end $$;
-- =====================================================================
--  FAQ: kategori awal dan draf butir (dibuat oleh tools/faq_draft.py).
--  Semua butir masuk sebagai draf; tidak menimpa butir yang sudah ada.
-- =====================================================================
insert into jo.faq_categories (key, name_id, name_en, sort) values ($f$umum$f$, $f$Umum$f$, $f$General$f$, 10) on conflict (key) do nothing;
insert into jo.faq_categories (key, name_id, name_en, sort) values ($f$pendaftaran$f$, $f$Pendaftaran & Kategori$f$, $f$Registration & categories$f$, 20) on conflict (key) do nothing;
insert into jo.faq_categories (key, name_id, name_en, sort) values ($f$pembayaran$f$, $f$Pembayaran$f$, $f$Payment$f$, 30) on conflict (key) do nothing;
insert into jo.faq_categories (key, name_id, name_en, sort) values ($f$dokumen$f$, $f$Dokumen Atlet$f$, $f$Athlete documents$f$, 40) on conflict (key) do nothing;
insert into jo.faq_categories (key, name_id, name_en, sort) values ($f$musik$f$, $f$Musik Ritmik$f$, $f$Rhythmic music$f$, 50) on conflict (key) do nothing;
insert into jo.faq_categories (key, name_id, name_en, sort) values ($f$hari-h$f$, $f$Hari Pertandingan & AIC$f$, $f$Competition days & AIC$f$, 60) on conflict (key) do nothing;
insert into jo.faq_categories (key, name_id, name_en, sort) values ($f$juri$f$, $f$Juri$f$, $f$Judges$f$, 70) on conflict (key) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$umum$f$, $f$tentang$f$, $f$Apa itu Jabar Open 2026, kapan dan di mana diadakan?$f$, $f$Kejuaraan gimnastik terbuka yang diselenggarakan Gimnastik Indonesia (GI) Jawa Barat di bawah KONI Jawa Barat, **12–20 Desember 2026** di **Gymnasium Arcamanik**, Jl. Pacuan Kuda No. 15b, Kota Bandung.

- Artistik Putra dan Artistik Putri: 12–15 Desember
- Ritmik: 16–18 Desember
- Aerobik: 19–20 Desember$f$, $f$What is Jabar Open 2026, and when and where is it held?$f$, $f$An open gymnastics championship organised by Gimnastik Indonesia (GI) West Java under KONI West Java, **12–20 December 2026** at **Gymnasium Arcamanik**, Jl. Pacuan Kuda No. 15b, Bandung.

- Men's and Women's Artistic: 12–15 December
- Rhythmic: 16–18 December
- Aerobic: 19–20 December$f$, 10, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$umum$f$, $f$siapa-boleh-ikut$f$, $f$Siapa yang boleh ikut?$f$, $f$Atlet dari klub, sekolah, atau pengkab/pengkot, termasuk dari luar negeri. **Semua atlet didaftarkan lewat klubnya**, oleh pemilik, admin, pelatih, atau official klub; tidak ada pendaftaran perorangan. Atlet yang belum punya klub perlu didaftarkan oleh klub atau sekolah tempatnya berlatih.$f$, $f$Who can take part?$f$, $f$Athletes from clubs, schools or regency/city associations, including from abroad. **Every athlete is registered through their club**, by the club's owner, admin, coach or official; there is no individual registration. An athlete without a club needs to be entered by the club or school where they train.$f$, 20, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$umum$f$, $f$peraturan$f$, $f$Peraturan apa yang dipakai? Apakah ada protes nilai?$f$, $f$Penilaian memakai CoP FIG 2025–2028, TR 2025, dan ALP tanpa bonus. Tidak ada protes nilai: dengan mendaftar, peserta menerima keputusan juri dan panitia.$f$, $f$Which rules apply? Can scores be protested?$f$, $f$Judging follows the FIG CoP 2025–2028, TR 2025 and ALP without bonus. There are no score protests: by registering, participants accept the decisions of the judges and the committee.$f$, 30, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$umum$f$, $f$jadwal-tampil$f$, $f$Kapan jadwal tampil atlet saya diumumkan?$f$, $f$Jadwal per hari di beranda masih sementara. Sesi dan urutan tampil diumumkan di [Start list](startlist.html) setelah pendaftaran ditutup, dan dibagikan lebih dulu di Instagram [@gimnastikjabar](https://www.instagram.com/gimnastikjabar/). Setelah terbit, jadwal tampil juga muncul di halaman status dan di AIC atlet.$f$, $f$When is my athlete's competition slot announced?$f$, $f$The day-by-day schedule on the home page is provisional. Sessions and start order are announced on the [Start list](startlist.html) after registration closes, and shared first on Instagram [@gimnastikjabar](https://www.instagram.com/gimnastikjabar/). Once published, the slot also appears on the status page and on the athlete's AIC.$f$, 40, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$umum$f$, $f$hasil-sertifikat$f$, $f$Di mana melihat hasil dan mengunduh sertifikat?$f$, $f$Hasil tampil di halaman [Hasil](hasil.html) setelah panitia mempublikasikannya. Sertifikat atlet diunduh dari halaman status pendaftaran. Keaslian sertifikat bisa dicek lewat kode QR-nya di halaman [Verifikasi](verifikasi.html).$f$, $f$Where can I see results and download certificates?$f$, $f$Results appear on the [Results](hasil.html) page once the committee publishes them. Athlete certificates are downloaded from the registration status page. A certificate can be checked for authenticity through its QR code on the [Verify](verifikasi.html) page.$f$, 50, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$cara-daftar$f$, $f$Bagaimana cara mendaftar?$f$, $f$Semua pendaftaran dilakukan daring di halaman [Daftar](daftar.html):

- Isi formulir (penanggung jawab, klub, data dan dokumen atlet, kategori).
- Bayar lewat QRIS dengan nominal persis yang tertera.
- Unggah bukti bayar **paling lambat 15 menit** setelah mendaftar.
- Setelah panitia memverifikasi pembayaran (lunas), tautan unduh Athlete Identification Card (AIC) dikirim ke email penanggung jawab.$f$, $f$How do I register?$f$, $f$All registration is online on the [Register](daftar.html) page:

- Fill in the form (contact person, club, athlete details and documents, categories).
- Pay by QRIS for the exact amount shown.
- Upload the payment proof **within 15 minutes** of registering.
- Once the committee confirms the payment, the Athlete Identification Card (AIC) download link is emailed to the contact person.$f$, 10, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$batas-pendaftaran$f$, $f$Kapan batas akhir pendaftaran?$f$, $f$Pendaftaran dan pembayaran ditutup **30 November 2026 pukul 23.59 WIB**.$f$, $f$When does registration close?$f$, $f$Registration and payment close on **30 November 2026 at 23:59 WIB (UTC+7)**.$f$, 20, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$biaya$f$, $f$Berapa biaya pendaftaran?$f$, $f$- Artistik Putra / Putri: Rp750.000 per atlet
- Beregu Artistik Putri (Level 1–6): Rp650.000 per tim, di luar biaya perorangan
- Ritmik (Profesional, Amatir, Priangan): Rp750.000 per atlet
- Aerobik perorangan (IM / IW): Rp300.000
- Aerobik pasangan campuran (MP): Rp400.000 per pasangan

Total yang dibayar ditambah kode unik tiga digit untuk mencocokkan pembayaran.$f$, $f$How much is the entry fee?$f$, $f$- Men's / Women's Artistic: Rp750,000 per athlete
- Women's Artistic team (Levels 1–6): Rp650,000 per team, on top of individual fees
- Rhythmic (Professional, Amateur, Priangan): Rp750,000 per athlete
- Aerobic individual (IM / IW): Rp300,000
- Aerobic mixed pair (MP): Rp400,000 per pair

A three-digit unique code is added to the total to match your payment.$f$, 30, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$jumlah-atlet$f$, $f$Berapa atlet yang bisa didaftarkan sekaligus?$f$, $f$Satu pendaftaran untuk satu disiplin, maksimal **10 atlet**, termasuk anggota "khusus beregu". Klub dengan lebih dari 10 atlet cukup membuat pendaftaran berikutnya; data klub dan penanggung jawab tersimpan untuk pendaftaran berikutnya di perangkat yang sama.

Kuota per klub per kategori: maksimal 10 pesenam untuk Artistik dan 4 atlet untuk Aerobik. Satu transaksi QRIS maksimal Rp10.000.000; bila total melebihinya, bagi atlet ke dalam dua pendaftaran.$f$, $f$How many athletes can be registered at once?$f$, $f$One registration covers one discipline, with up to **10 athletes**, including "team only" members. A club with more than 10 athletes simply submits another registration; the club and contact details are kept for the next one on the same device.

Quota per club per category: up to 10 gymnasts for Artistic and 4 athletes for Aerobic. One QRIS transaction is capped at Rp10,000,000; if the total is higher, split the athletes into two registrations.$f$, 40, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$kategori-usia$f$, $f$Bagaimana menentukan kategori usia atlet?$f$, $f$Kategori ditentukan oleh **tahun lahir** (usia 2026 = 2026 dikurangi tahun lahir). Setelah jenis kelamin dan tanggal lahir diisi, formulir hanya menampilkan kategori yang sesuai.

- Ritmik: KU 5–6 (lahir 2020–2021), KU 7–8 (2018–2019), KU 9–10 (2016–2017), KU 11–12 (2014–2015), Junior (2011–2013)
- Aerobik: Junior (2009–2011), Youth (2012–2014), National Development (2015–2017), Pre National Development (2018–2020)
- Artistik Putra dan Putri: kelompok usia per level tampil di formulir.$f$, $f$How is an athlete's age category decided?$f$, $f$Categories follow the **year of birth** (age in 2026 = 2026 minus birth year). Once gender and date of birth are filled in, the form shows only the categories that fit.

- Rhythmic: AG 5–6 (born 2020–2021), AG 7–8 (2018–2019), AG 9–10 (2016–2017), AG 11–12 (2014–2015), Junior (2011–2013)
- Aerobic: Junior (2009–2011), Youth (2012–2014), National Development (2015–2017), Pre National Development (2018–2020)
- Men's and Women's Artistic: the age groups for each level are shown in the form.$f$, 50, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$ritmik-level$f$, $f$Apa beda Ritmik Profesional, Amatir, dan Priangan?$f$, $f$Ketiganya adalah level Ritmik yang terpisah dengan kelompok umur yang sama. Priangan berada di bawah Amatir dan hanya untuk atlet Jawa Barat. Satu atlet hanya boleh ikut **satu level**.$f$, $f$What is the difference between Rhythmic Professional, Amateur and Priangan?$f$, $f$They are separate Rhythmic levels with the same age groups. Priangan sits below Amateur and is only for West Java athletes. Each athlete may enter **one level only**.$f$, 60, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$priangan$f$, $f$Siapa yang boleh ikut kategori Ritmik Priangan?$f$, $f$Atlet **WNI** yang alamat pada identitasnya di **Jawa Barat** dan didaftarkan lewat **klub dari Jawa Barat**. Asal pelatih atau penanggung jawab yang mengisi formulir tidak berpengaruh. Biayanya sama, Rp750.000, tanpa biaya tambahan. Priangan punya tabel medali sendiri.$f$, $f$Who can enter the Rhythmic Priangan level?$f$, $f$**Indonesian** athletes whose ID address is in **West Java**, entered through a **West Java club**. Where the coach or contact person filling in the form comes from does not matter. The fee is the same Rp750,000, with no extra charge. Priangan has its own medal table.$f$, 70, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$beregu$f$, $f$Bagaimana aturan Beregu Artistik Putri?$f$, $f$Beregu hanya untuk Artistik Putri Level 1–6, biaya Rp650.000 per tim di luar biaya perorangan. Tim ditambahkan di langkah **Beregu** pada pendaftaran klub, bersama atletnya.

- Satu tim untuk satu level, 1–6 pesenam; kelompok usia boleh campur.
- Satu klub boleh mengirim beberapa tim di level yang sama dengan nama berbeda.
- Anggota bisa atlet di pendaftaran yang sama, atlet yang sudah didaftarkan klub di level itu lewat pendaftaran sebelumnya, atau "khusus beregu" (dinilai untuk tim, tidak diperingkat perorangan, dan dihitung dalam batas 10 atlet).
- Nilai tim = jumlah 4 nilai serba bisa terbaik. Setiap anggota tim juara 1–3 mendapat sertifikat Juara Beregu.$f$, $f$How does the Women's Artistic team event work?$f$, $f$The team event is for Women's Artistic Levels 1–6 only, Rp650,000 per team on top of individual fees. Teams are added in the **Team** step of the club registration, together with the athletes.

- One team per level, 1–6 gymnasts; age groups can be mixed.
- A club may send several teams at the same level under different names.
- Members can be athletes in the same registration, athletes the club entered at that level in an earlier registration, or "team only" (scored for the team, not ranked individually, and counted in the 10-athlete limit).
- Team score = sum of the best 4 all-around scores. Every member of a 1st–3rd place team receives a Team Champion certificate.$f$, 80, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$klub-belum-ada$f$, $f$Klub saya tidak ada di daftar. Bagaimana?$f$, $f$Ketik nama klub di kolom pencarian. Bila tidak ditemukan, pilih "Klub saya belum ada di daftar", lalu isi nama klub, provinsi, dan kabupaten/kota. Panitia akan merapikan datanya.$f$, $f$My club is not in the list. What should I do?$f$, $f$Type the club name in the search box. If it is not found, choose "My club is not listed" and fill in the club name, province and regency/city. The committee will tidy up the record.$f$, 90, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$salah-data$f$, $f$Saya salah mengisi data atlet atau kategori. Bagaimana memperbaikinya?$f$, $f$Jangan mendaftar ulang. Kirim email ke [jabaropen2026@gmail.com](mailto:jabaropen2026@gmail.com) dengan menyertakan kode pendaftaran (JO26-…) dan data yang perlu diperbaiki. Panitia memperbaikinya dari sistem.$f$, $f$I entered wrong athlete details or the wrong category. How do I fix it?$f$, $f$Do not register again. Email [jabaropen2026@gmail.com](mailto:jabaropen2026@gmail.com) with the registration code (JO26-…) and what needs correcting. The committee will fix it in the system.$f$, 100, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$tautan-status$f$, $f$Tautan halaman status hilang. Bagaimana membukanya lagi?$f$, $f$Buka [Cek status](status.html), masukkan kode pendaftaran dan email penanggung jawab. Tautan baru dikirim ke email tersebut; periksa juga folder spam.$f$, $f$I lost the status page link. How do I open it again?$f$, $f$Go to [Check status](status.html) and enter the registration code and the contact email. A new link is sent to that email; check the spam folder too.$f$, 110, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pendaftaran$f$, $f$atlet-asing$f$, $f$Bagaimana pendaftaran untuk atlet warga negara asing?$f$, $f$Atlet WNA mendaftar lewat formulir yang sama dengan mengunggah paspor dan pas foto. Pembayarannya lewat QRIS seperti atlet WNI. Kategori Ritmik Priangan hanya untuk WNI.$f$, $f$How do foreign athletes register?$f$, $f$Foreign athletes use the same form and upload a passport and a passport photo. Payment is by QRIS, like Indonesian athletes. The Rhythmic Priangan level is for Indonesian citizens only.$f$, 120, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pembayaran$f$, $f$cara-bayar$f$, $f$Bagaimana cara membayar?$f$, $f$Pindai kode QRIS Jabar Open 2026 di halaman pembayaran atau halaman status dengan aplikasi bank atau dompet digital apa pun, lalu ketik **nominal persis**, termasuk tiga digit terakhir. Tiga digit itu adalah kode unik yang mencocokkan pembayaran dengan pendaftaran Anda; nominal berbeda akan memperlambat verifikasi.$f$, $f$How do I pay?$f$, $f$Scan the Jabar Open 2026 QRIS code on the payment or status page with any bank or e-wallet app, then type the **exact amount**, including the last three digits. Those digits are a unique code that matches the payment to your registration; a different amount slows down verification.$f$, 10, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pembayaran$f$, $f$batas-15-menit$f$, $f$Mengapa bukti bayar harus diunggah dalam 15 menit?$f$, $f$Pendaftaran dengan QRIS yang belum mengunggah bukti bayar dalam 15 menit **dihapus otomatis**, dan Anda perlu mendaftar ulang. Hitung mundurnya tampil di halaman pembayaran dan halaman status. Siapkan pembayaran sebelum mengirim formulir.$f$, $f$Why must the payment proof be uploaded within 15 minutes?$f$, $f$QRIS registrations without a payment proof after 15 minutes are **deleted automatically**, and you will need to register again. The countdown is shown on the payment and status pages. Have your payment ready before submitting the form.$f$, 20, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$pembayaran$f$, $f$verifikasi-bayar$f$, $f$Saya sudah mengunggah bukti bayar. Apa selanjutnya?$f$, $f$Status berubah menjadi "Menunggu verifikasi". Setelah panitia mencocokkan pembayaran, status menjadi "Lunas" dan email berisi tautan unduh AIC dikirim ke penanggung jawab. Bila bukti perlu diperbaiki, Anda menerima email berisi catatan panitia dan bisa mengunggah bukti lain di halaman status.$f$, $f$I have uploaded the payment proof. What happens next?$f$, $f$The status changes to "Awaiting verification". Once the committee matches the payment, the status becomes "Paid" and an email with the AIC download links is sent to the contact person. If the proof needs attention, you receive an email with the committee's note and can upload another proof on the status page.$f$, 30, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$dokumen$f$, $f$dokumen-wajib$f$, $f$Dokumen apa saja yang perlu disiapkan?$f$, $f$Unggah satu per satu, foto atau PDF, maksimal 5 MB per berkas:

- Akte Kelahiran (wajib)
- KTP dan Ijazah, bila sudah punya
- Pas foto (wajib)
- Kartu BPJS Ketenagakerjaan (opsional saat daftar, wajib saat bertanding)
- Atlet WNA: paspor (wajib)

Untuk atlet di bawah 18 tahun, siapkan juga data orang tua/wali.$f$, $f$Which documents do I need?$f$, $f$Upload them one by one, as a photo or PDF, up to 5 MB each:

- Birth certificate (required)
- National ID card (KTP) and school certificate, if the athlete has them
- Passport photo (required)
- BPJS Ketenagakerjaan card (optional at registration, required to compete)
- Foreign athletes: passport (required)

For athletes under 18, also have the parent/guardian details ready.$f$, 10, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$dokumen$f$, $f$pas-foto$f$, $f$Seperti apa pas foto yang diterima?$f$, $f$Wajah menghadap ke depan dan terlihat jelas, latar polos, pakaian rapi, setengah badan (kepala sampai dada). **Bukan** swafoto (selfie), bukan pose santai atau bergaya, tanpa kacamata hitam, topi, atau filter. Foto ini dipasang di AIC dan tampil saat panitia memindai QR di venue.$f$, $f$What kind of passport photo is accepted?$f$, $f$Face forward and clearly visible, plain background, neat clothing, head to chest. **No** selfies, no casual or posed shots, no sunglasses, hats or filters. The photo is printed on the AIC and shown when the committee scans the QR code at the venue.$f$, 20, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$dokumen$f$, $f$bpjs$f$, $f$Atlet belum punya atau belum mengunggah BPJS Ketenagakerjaan. Bagaimana?$f$, $f$Pendaftaran tetap bisa dikirim. BPJS Ketenagakerjaan wajib saat bertanding: **bawa kartunya ke meja panitia di venue** sebelum atlet tampil. Tidak ada unggah susulan lewat situs. Atlet tanpa BPJS ditandai di email konfirmasi, halaman status, dan AIC.$f$, $f$The athlete has no BPJS Ketenagakerjaan card yet, or didn't upload it. What now?$f$, $f$The registration can still be submitted. BPJS Ketenagakerjaan is required to compete: **bring the card to the committee desk at the venue** before the athlete competes. There is no later upload on the website. Athletes without BPJS are flagged on the confirmation email, the status page and the AIC.$f$, 30, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$dokumen$f$, $f$data-pribadi$f$, $f$Bagaimana data dan dokumen atlet digunakan?$f$, $f$Data dan dokumen hanya dipakai untuk keperluan kejuaraan (verifikasi usia, start list, hasil, sertifikat), sesuai UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi. Nama, klub, dan hasil atlet dipublikasikan; tanggal lahir dan dokumen tidak. Dokumen identitas dihapus setelah kejuaraan selesai.$f$, $f$How are athlete data and documents used?$f$, $f$Data and documents are used only for the championship (age checks, start lists, results, certificates), in line with Indonesia's Personal Data Protection Law No. 27 of 2022. Athlete names, clubs and results are published; dates of birth and documents are not. Identity documents are deleted after the championship.$f$, 40, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$dokumen$f$, $f$medis-asuransi$f$, $f$Apakah panitia menanggung biaya cedera?$f$, $f$Panitia menyiapkan tenaga medis dan pertolongan pertama. Biaya perawatan lanjutan menjadi tanggung jawab peserta atau delegasi, karena itu peserta wajib memiliki BPJS atau asuransi.$f$, $f$Does the committee cover injury costs?$f$, $f$The committee provides medical staff and first aid. Further treatment is the responsibility of the participant or delegation, which is why participants must have BPJS or insurance.$f$, 50, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$musik$f$, $f$musik-format$f$, $f$Bagaimana mengirim musik Ritmik?$f$, $f$Saat mendaftar, isi **satu tautan Google Drive** (file MP3 atau folder) untuk setiap nomor sesuai kategori atlet, misalnya Tanpa Alat, Simpai, Bola. Semua nomor wajib diisi. Atur akses berbagi ke "Siapa saja yang memiliki link" agar panitia bisa membukanya.$f$, $f$How do I submit Rhythmic music?$f$, $f$At registration, enter **one Google Drive link** (an MP3 file or a folder) for each routine in the athlete's category, for example Freehand, Hoop, Ball. Every routine is required. Set sharing to "Anyone with the link" so the committee can open it.$f$, 10, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$musik$f$, $f$ganti-musik$f$, $f$Bisakah musik diganti?$f$, $f$Bisa, **satu kali per atlet** (satu atau beberapa nomor sekaligus), sampai start list kategorinya terbit. Buka halaman [Musik](musik.html) dan masuk dengan kode pendaftaran dan email penanggung jawab.

Bila panitia menandai tautan "tidak bisa dibuka", perbaiki aksesnya dan kirim lagi di halaman yang sama. Perbaikan ini tidak memakai kesempatan ganti.$f$, $f$Can the music be changed?$f$, $f$Yes, **once per athlete** (one or several routines at once), until the category's start list is published. Open the [Music](musik.html) page and sign in with the registration code and contact email.

If the committee marks a link as "cannot be opened", fix the sharing and resend it on the same page. A fix does not use up the change.$f$, 20, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$hari-h$f$, $f$apa-itu-aic$f$, $f$Apa itu Athlete Identification Card (AIC)?$f$, $f$Kartu identitas digital untuk setiap atlet, berisi nomor atlet, pas foto, kategori, jadwal tampil, dan kode QR. AIC **ditunjukkan dari ponsel di venue, tidak perlu dicetak**. Panitia memindai QR-nya untuk mencocokkan data dan pas foto atlet.$f$, $f$What is the Athlete Identification Card (AIC)?$f$, $f$A digital ID card for each athlete with the athlete number, passport photo, categories, competition slot and a QR code. The AIC is **shown on a phone at the venue; no printing needed**. The committee scans its QR code to match the athlete's details and photo.$f$, 10, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$hari-h$f$, $f$aic-kapan$f$, $f$Kapan AIC bisa diunduh?$f$, $f$Hanya setelah pendaftaran **lunas**. Saat itu email berisi tautan "Unduh AIC" per atlet dikirim ke penanggung jawab, dan tombol unduh di halaman status terbuka. Sebelum lunas, tombolnya terkunci dengan keterangan apa yang masih ditunggu (unggah bukti bayar, verifikasi panitia, atau perbaikan bukti).$f$, $f$When can the AIC be downloaded?$f$, $f$Only once the registration is **paid**. At that point an email with a "Download AIC" link for each athlete is sent to the contact person, and the download button on the status page unlocks. Until then the button is locked with a note on what is still pending (payment proof upload, committee verification, or a proof fix).$f$, 20, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$hari-h$f$, $f$registrasi-ulang$f$, $f$Apakah ada registrasi ulang di venue?$f$, $f$Tidak ada registrasi ulang. Datang sesuai jadwal yang diumumkan di Instagram dan situs Jabar Open 2026, lalu tunjukkan AIC dari ponsel. Atlet yang belum mengunggah BPJS Ketenagakerjaan membawa kartunya ke meja panitia sebelum bertanding.$f$, $f$Is there an on-site check-in?$f$, $f$There is no on-site check-in. Come at the time announced on Instagram and the Jabar Open 2026 website and show the AIC on a phone. Athletes who did not upload BPJS Ketenagakerjaan bring the card to the committee desk before competing.$f$, 30, 'draf', 'Draf awal') on conflict (slug) do nothing;
insert into jo.faq_items (category, slug, q_id, a_id, q_en, a_en, sort, status, updated_by) values ($f$juri$f$, $f$daftar-juri$f$, $f$Bagaimana mendaftar sebagai juri?$f$, $f$Juri berbrevet mendaftar di halaman [Pendaftaran juri](juri.html) untuk **satu disiplin**: Artistik Putra, Artistik Putri, atau Ritmik. Siapkan KTP atau identitas lain, pas foto, kartu BPJS Ketenagakerjaan (wajib), dan sertifikat brevet bila ada; berkas JPG, PNG, atau PDF, maksimal 5 MB. Panitia memeriksa setiap pendaftaran dan menghubungi juri terpilih lewat WhatsApp.$f$, $f$How do I apply as a judge?$f$, $f$Licensed judges apply on the [Judge application](juri.html) page for **one discipline**: Men's Artistic, Women's Artistic or Rhythmic. Have an ID card, a passport photo, a BPJS Ketenagakerjaan card (required) and the judging licence if available; files in JPG, PNG or PDF, up to 5 MB. The committee reviews every application and contacts selected judges by WhatsApp.$f$, 10, 'draf', 'Draf awal') on conflict (slug) do nothing;
-- v8: perbarui butir yang terdampak, hanya bila isi jawabannya masih teks lama (status terbit tetap)
update jo.faq_items set q_id = $f$Siapa yang boleh ikut?$f$, a_id = $f$Atlet dari klub, sekolah, atau pengkab/pengkot, termasuk dari luar negeri. **Semua atlet didaftarkan lewat klubnya**, oleh pemilik, admin, pelatih, atau official klub; tidak ada pendaftaran perorangan. Atlet yang belum punya klub perlu didaftarkan oleh klub atau sekolah tempatnya berlatih.$f$, q_en = $f$Who can take part?$f$, a_en = $f$Athletes from clubs, schools or regency/city associations, including from abroad. **Every athlete is registered through their club**, by the club's owner, admin, coach or official; there is no individual registration. An athlete without a club needs to be entered by the club or school where they train.$f$, updated_at = now() where slug = $f$siapa-boleh-ikut$f$ and a_id = $f$Sekolah, klub, pengkab/pengkot, dan perorangan, termasuk atlet dari luar negeri. Atlet tidak harus bergabung dengan klub; pilih "Perorangan" saat mendaftar.$f$;
update jo.faq_items set q_id = $f$Kapan batas akhir pendaftaran?$f$, a_id = $f$Pendaftaran dan pembayaran ditutup **30 November 2026 pukul 23.59 WIB**.$f$, q_en = $f$When does registration close?$f$, a_en = $f$Registration and payment close on **30 November 2026 at 23:59 WIB (UTC+7)**.$f$, updated_at = now() where slug = $f$batas-pendaftaran$f$ and a_id = $f$Pendaftaran dan pembayaran ditutup **12 November 2026 pukul 23.59 WIB**.$f$;
update jo.faq_items set q_id = $f$Berapa atlet yang bisa didaftarkan sekaligus?$f$, a_id = $f$Satu pendaftaran untuk satu disiplin, maksimal **10 atlet**, termasuk anggota "khusus beregu". Klub dengan lebih dari 10 atlet cukup membuat pendaftaran berikutnya; data klub dan penanggung jawab tersimpan untuk pendaftaran berikutnya di perangkat yang sama.

Kuota per klub per kategori: maksimal 10 pesenam untuk Artistik dan 4 atlet untuk Aerobik. Satu transaksi QRIS maksimal Rp10.000.000; bila total melebihinya, bagi atlet ke dalam dua pendaftaran.$f$, q_en = $f$How many athletes can be registered at once?$f$, a_en = $f$One registration covers one discipline, with up to **10 athletes**, including "team only" members. A club with more than 10 athletes simply submits another registration; the club and contact details are kept for the next one on the same device.

Quota per club per category: up to 10 gymnasts for Artistic and 4 athletes for Aerobic. One QRIS transaction is capped at Rp10,000,000; if the total is higher, split the athletes into two registrations.$f$, updated_at = now() where slug = $f$jumlah-atlet$f$ and a_id = $f$Satu pendaftaran untuk satu disiplin. Perorangan untuk satu atlet; klub, sekolah, atau pengkab hingga **lima atlet** per pendaftaran. Untuk lebih dari lima atlet, buat pendaftaran berikutnya.

Kuota per klub per kategori: maksimal 10 pesenam untuk Artistik dan 4 atlet untuk Aerobik. Satu transaksi QRIS maksimal Rp10.000.000; bila total melebihinya, bagi atlet ke dalam dua pendaftaran.$f$;
update jo.faq_items set q_id = $f$Bagaimana aturan Beregu Artistik Putri?$f$, a_id = $f$Beregu hanya untuk Artistik Putri Level 1–6, biaya Rp650.000 per tim di luar biaya perorangan. Tim ditambahkan di langkah **Beregu** pada pendaftaran klub, bersama atletnya.

- Satu tim untuk satu level, 1–6 pesenam; kelompok usia boleh campur.
- Satu klub boleh mengirim beberapa tim di level yang sama dengan nama berbeda.
- Anggota bisa atlet di pendaftaran yang sama, atlet yang sudah didaftarkan klub di level itu lewat pendaftaran sebelumnya, atau "khusus beregu" (dinilai untuk tim, tidak diperingkat perorangan, dan dihitung dalam batas 10 atlet).
- Nilai tim = jumlah 4 nilai serba bisa terbaik. Setiap anggota tim juara 1–3 mendapat sertifikat Juara Beregu.$f$, q_en = $f$How does the Women's Artistic team event work?$f$, a_en = $f$The team event is for Women's Artistic Levels 1–6 only, Rp650,000 per team on top of individual fees. Teams are added in the **Team** step of the club registration, together with the athletes.

- One team per level, 1–6 gymnasts; age groups can be mixed.
- A club may send several teams at the same level under different names.
- Members can be athletes in the same registration, athletes the club entered at that level in an earlier registration, or "team only" (scored for the team, not ranked individually, and counted in the 10-athlete limit).
- Team score = sum of the best 4 all-around scores. Every member of a 1st–3rd place team receives a Team Champion certificate.$f$, updated_at = now() where slug = $f$beregu$f$ and a_id = $f$Beregu hanya untuk Artistik Putri Level 1–6, biaya Rp650.000 per tim di luar biaya perorangan.

- Satu tim untuk satu level, 1–6 pesenam; kelompok usia boleh campur.
- Satu klub boleh mengirim beberapa tim di level yang sama dengan nama berbeda.
- Anggota bisa "juga perorangan" (sudah terdaftar perorangan lewat klub yang sama) atau "khusus beregu" (dinilai untuk tim, tidak diperingkat perorangan).
- Nilai tim = jumlah 4 nilai serba bisa terbaik. Setiap anggota tim juara 1–3 mendapat sertifikat Juara Beregu.$f$;
-- =====================================================================
--  Notifikasi WhatsApp untuk admin pendaftaran (v9)
--  Database menyusun ringkasan tiap N menit (default 15) bila ada bukti bayar
--  baru; Google Apps Script mengambil antrean (wa_claim), mengirim lewat
--  gateway WhatsApp (token gateway hanya disimpan di Apps Script), lalu
--  melaporkan hasilnya (wa_report). Diamankan dengan secret yang sama
--  dengan pengirim email.
-- =====================================================================

create or replace function jo.wa_phone(p text) returns text
language sql immutable set search_path = '' as $$
  select case
    when d ~ '^0' then '62' || substr(d, 2)
    when d ~ '^8' then '62' || d
    else d end
  from (select regexp_replace(coalesce(p, ''), '[^0-9]', '', 'g') as d) x
$$;

-- jumlah yang perlu ditindaklanjuti admin, per disiplin (null = semua)
create or replace function jo.action_counts(p_disc text) returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'to_verify', (select count(*) from jo.submissions s where s.status = 'menunggu_verifikasi' and (p_disc is null or s.discipline = p_disc)),
    'to_verify_athletes', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id
                            where s.status = 'menunggu_verifikasi' and (p_disc is null or s.discipline = p_disc)),
    'docs_pending', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id
                      where s.status <> 'dibatalkan' and a.doc_status = 'menunggu' and (p_disc is null or s.discipline = p_disc)),
    'priangan_pending', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id
                          where s.status <> 'dibatalkan' and e.priangan_status = 'menunggu' and (p_disc is null or s.discipline = p_disc)),
    'music_pending', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id
                       where s.status <> 'dibatalkan' and e.status <> 'dibatalkan' and e.music_status = 'menunggu'
                         and (p_disc is null or s.discipline = p_disc)))
$$;

-- susun ringkasan untuk setiap penerima aktif bila ada bukti bayar baru sejak ringkasan terakhir
create or replace function jo.wa_digest() returns integer
language plpgsql volatile set search_path = '' as $$
declare
  v_int   integer := greatest(coalesce(jo.setting_int('wa_interval_min'), 15), 5);
  v_last  timestamptz := coalesce((jo.setting_text('wa_last_digest'))::timestamptz, now() - interval '1 day');
  v_now   timestamptz := now();
  v_site  text := jo.site_url();
  r       jo.wa_recipients;
  v_list  text;
  v_n     integer;
  v_c     jsonb;
  v_msg   text;
  v_q     integer := 0;
begin
  if not coalesce(jo.setting_bool('wa_enabled'), true) then return 0; end if;
  if v_now - v_last < make_interval(mins => v_int) then return 0; end if;
  perform pg_advisory_xact_lock(4242099);
  -- ulangi pemeriksaan setelah kunci (dua pemanggil bersamaan)
  v_last := coalesce((jo.setting_text('wa_last_digest'))::timestamptz, now() - interval '1 day');
  if v_now - v_last < make_interval(mins => v_int) then return 0; end if;

  for r in select * from jo.wa_recipients where active order by name loop
    select count(*), string_agg('- ' || s.code || ' · ' || coalesce(k.name, s.contact_name) || ' · '
             || (select count(*) from jo.athletes a where a.submission_id = s.id) || ' atlet'
             || case when (select count(*) from jo.teams t where t.submission_id = s.id) > 0
                     then ' + ' || (select count(*) from jo.teams t where t.submission_id = s.id) || ' tim' else '' end
             || ' · ' || to_char(coalesce(s.proof_uploaded_at, s.created_at) at time zone 'Asia/Jakarta', 'DD/MM HH24.MI'),
             E'\n' order by coalesce(s.proof_uploaded_at, s.created_at))
      into v_n, v_list
      from jo.submissions s left join jo.clubs k on k.id = s.club_id
     where (r.discipline is null or s.discipline = r.discipline)
       and ((s.status = 'menunggu_verifikasi' and s.proof_uploaded_at > v_last and s.proof_uploaded_at <= v_now)
         or (s.payment_method = 'manual' and s.status = 'menunggu_pembayaran' and s.created_at > v_last and s.created_at <= v_now));
    continue when coalesce(v_n, 0) = 0;
    if v_n > 8 then
      v_list := (select string_agg(x, E'\n') from (select unnest(string_to_array(v_list, E'\n')) x limit 8) y)
                || E'\n- dan ' || (v_n - 8) || ' lainnya';
    end if;
    v_c := jo.action_counts(r.discipline);
    v_msg := 'Jabar Open 2026 · Konsol panitia' || E'\n'
      || v_n || ' pendaftaran baru perlu diperiksa'
      || coalesce(' (' || (select name_id from jo.disciplines where code = r.discipline) || ')', '') || ':' || E'\n'
      || v_list || E'\n\n'
      || 'Total menunggu: ' || (v_c->>'to_verify') || ' verifikasi bayar (' || (v_c->>'to_verify_athletes') || ' atlet), '
      || (v_c->>'docs_pending') || ' dokumen atlet belum diperiksa.' || E'\n'
      || 'Buka konsol: ' || v_site || 'panitia/#/pendaftaran?s=menunggu_verifikasi'
      || coalesce('&d=' || r.discipline, '');
    insert into jo.wa_outbox (kind, recipient_id, to_phone, message) values ('digest', r.id, jo.wa_phone(r.phone), v_msg);
    v_q := v_q + 1;
  end loop;

  insert into jo.settings (key, value) values ('wa_last_digest', to_jsonb(v_now))
    on conflict (key) do update set value = excluded.value, updated_at = now();
  return v_q;
end $$;

create or replace function public.wa_claim(p_secret text, p_limit integer default 10) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare r jsonb;
begin
  if jo.setting_text('outbox_secret_hash') is null or jo.sha256(coalesce(p_secret,'')) <> jo.setting_text('outbox_secret_hash') then
    raise exception 'Secret salah.' using hint = 'ERR_SECRET';
  end if;
  insert into jo.settings (key, value) values ('wa_last_poll', to_jsonb(now()))
    on conflict (key) do update set value = excluded.value, updated_at = now();
  perform jo.wa_digest();
  with picked as (
    select id from jo.wa_outbox
     where status = 'pending'
        or (status = 'sending' and claimed_at < now() - interval '10 minutes')
        or (status = 'error' and attempts < 3 and claimed_at < now() - interval '15 minutes')
     order by id limit greatest(1, least(coalesce(p_limit, 10), 30))
     for update skip locked
  ), upd as (
    update jo.wa_outbox o set status = 'sending', claimed_at = now(), attempts = o.attempts + 1
      from picked where o.id = picked.id
    returning o.id, o.to_phone, o.message
  )
  select coalesce(jsonb_agg(jsonb_build_object('id', id, 'to', to_phone, 'message', message) order by id), '[]'::jsonb)
    into r from upd;
  return r;
end $$;

create or replace function public.wa_report(p_secret text, p_results jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare x jsonb; n integer := 0;
begin
  if jo.setting_text('outbox_secret_hash') is null or jo.sha256(coalesce(p_secret,'')) <> jo.setting_text('outbox_secret_hash') then
    raise exception 'Secret salah.' using hint = 'ERR_SECRET';
  end if;
  for x in select * from jsonb_array_elements(coalesce(p_results, '[]'::jsonb)) loop
    if coalesce((x->>'ok')::boolean, false) then
      update jo.wa_outbox set status = 'sent', sent_at = now(), last_error = null where id = (x->>'id')::bigint;
    else
      update jo.wa_outbox set status = 'error', last_error = left(coalesce(x->>'error','tidak diketahui'), 500)
       where id = (x->>'id')::bigint;
    end if;
    n := n + 1;
  end loop;
  return jsonb_build_object('updated', n);
end $$;

-- ---------------------------------------------------------------------
-- Konsol: pengaturan penerima notifikasi (owner & superadmin)
-- ---------------------------------------------------------------------
create or replace function public.console_wa() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return jsonb_build_object(
    'enabled', coalesce(jo.setting_bool('wa_enabled'), true),
    'interval_min', greatest(coalesce(jo.setting_int('wa_interval_min'), 15), 5),
    'last_poll', jo.setting('wa_last_poll'),
    'last_digest', jo.setting('wa_last_digest'),
    'recipients', (select coalesce(jsonb_agg(jsonb_build_object('id', r.id, 'name', r.name, 'phone', r.phone,
        'discipline', r.discipline, 'active', r.active) order by r.active desc, r.name), '[]'::jsonb) from jo.wa_recipients r),
    'recent', (select coalesce(jsonb_agg(jsonb_build_object('id', o.id, 'created_at', o.created_at, 'kind', o.kind,
        'to', o.to_phone, 'name', (select name from jo.wa_recipients r where r.id = o.recipient_id),
        'status', o.status, 'sent_at', o.sent_at, 'error', o.last_error, 'message', o.message) order by o.id desc), '[]'::jsonb)
        from (select * from jo.wa_outbox order by id desc limit 20) o),
    'counts', jsonb_build_object(
        'pending', (select count(*) from jo.wa_outbox where status in ('pending','sending')),
        'error', (select count(*) from jo.wa_outbox where status = 'error'),
        'sent', (select count(*) from jo.wa_outbox where status = 'sent')));
end $$;

create or replace function public.console_wa_save(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_id uuid := nullif(p->>'id','')::uuid; v_phone text; v_disc text := nullif(p->>'discipline','');
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_phone := jo.wa_phone(p->>'phone');
  if length(trim(coalesce(p->>'name',''))) < 2 then raise exception 'Isi nama penerima.'; end if;
  if length(v_phone) < 10 or length(v_phone) > 15 then raise exception 'Nomor WhatsApp tidak valid.'; end if;
  if v_disc is not null and not exists (select 1 from jo.disciplines where code = v_disc) then raise exception 'Disiplin tidak dikenal.'; end if;
  if v_id is null then
    insert into jo.wa_recipients (name, phone, discipline, active)
    values (trim(p->>'name'), v_phone, v_disc, coalesce((p->>'active')::boolean, true)) returning id into v_id;
  else
    update jo.wa_recipients set name = trim(p->>'name'), phone = v_phone, discipline = v_disc,
      active = coalesce((p->>'active')::boolean, active), updated_at = now() where id = v_id;
    if not found then raise exception 'Penerima tidak ditemukan.'; end if;
  end if;
  perform jo.log(st.id, 'wa_penerima_disimpan', 'wa_recipient', v_id::text,
    jsonb_build_object('name', trim(p->>'name'), 'discipline', v_disc, 'active', coalesce((p->>'active')::boolean, true)));
  return jsonb_build_object('id', v_id);
end $$;

create or replace function public.console_wa_settings(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_int integer;
begin
  st := jo.require_staff(array['owner','superadmin']);
  if p ? 'enabled' then
    insert into jo.settings (key, value) values ('wa_enabled', to_jsonb(coalesce((p->>'enabled')::boolean, true)))
      on conflict (key) do update set value = excluded.value, updated_at = now();
  end if;
  if p ? 'interval_min' then
    v_int := (p->>'interval_min')::integer;
    if v_int is null or v_int < 5 or v_int > 240 then raise exception 'Interval 5 sampai 240 menit.'; end if;
    insert into jo.settings (key, value) values ('wa_interval_min', to_jsonb(v_int))
      on conflict (key) do update set value = excluded.value, updated_at = now();
  end if;
  perform jo.log(st.id, 'wa_pengaturan', 'settings', 'wa', p);
  return public.console_wa();
end $$;

create or replace function public.console_wa_test(p_id uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; r jo.wa_recipients;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into r from jo.wa_recipients where id = p_id;
  if r.id is null then raise exception 'Penerima tidak ditemukan.'; end if;
  insert into jo.wa_outbox (kind, recipient_id, to_phone, message)
  values ('tes', r.id, jo.wa_phone(r.phone),
    'Jabar Open 2026 · Konsol panitia' || E'\n' || 'Tes notifikasi WhatsApp untuk ' || r.name || '.'
    || E'\n' || 'Anda akan menerima ringkasan setiap ada bukti bayar baru yang perlu diverifikasi'
    || coalesce(' (' || (select name_id from jo.disciplines where code = r.discipline) || ')', '') || '.'
    || E'\n' || 'Dikirim atas permintaan ' || st.name || '.');
  perform jo.log(st.id, 'wa_tes', 'wa_recipient', r.id::text, jsonb_build_object('name', r.name));
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------------
-- Penanda "perlu tindakan" di konsol (titik merah, judul tab)
-- ---------------------------------------------------------------------
create or replace function public.console_actions() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return jo.action_counts(st.discipline);
end $$;
-- =====================================================================
--  Backup darurat (v10, 21/10/2026) — hanya OWNER
--  Konsol mengunduh seluruh isi tabel jo.* per bagian (console_backup_rows),
--  menyusun ZIP di browser, lalu mencatat unduhan (console_backup_done).
--  Tidak pernah diekspor: hash kode akses, secret email, sesi login,
--  catatan percobaan login, dan batas laju.
-- =====================================================================

-- tabel yang tidak ikut backup sama sekali (sementara / rahasia)
create or replace function jo.backup_skip() returns text[]
language sql immutable set search_path = '' as $$
  select array['staff_sessions','login_attempts','rate_events']
$$;

create or replace function public.console_backup_meta() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_tables jsonb := '[]'::jsonb; t record; v_n bigint;
begin
  st := jo.require_staff(array['owner']);
  for t in
    select c.relname from pg_class c join pg_namespace n on n.oid = c.relnamespace
     where n.nspname = 'jo' and c.relkind = 'r' and not (c.relname = any(jo.backup_skip()))
     order by c.relname
  loop
    execute format('select count(*) from jo.%I', t.relname) into v_n;
    v_tables := v_tables || jsonb_build_object('name', t.relname, 'rows', v_n);
  end loop;
  return jsonb_build_object(
    'generated_at', now(),
    'project_url', jo.site_url(),
    'tables', v_tables,
    'files', (select coalesce(jsonb_agg(jsonb_build_object('bucket', o.bucket_id, 'name', o.name,
                'size', coalesce((o.metadata->>'size')::bigint, 0)) order by o.bucket_id, o.name), '[]'::jsonb)
                from storage.objects o where o.bucket_id in ('dokumen','bukti','publik')),
    'last_backup', jo.setting('backup_last'));
end $$;

create or replace function public.console_backup_rows(p_table text, p_offset integer default 0, p_limit integer default 500)
returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_pk text; r jsonb;
begin
  st := jo.require_staff(array['owner']);
  if p_table = any(jo.backup_skip())
     or not exists (select 1 from pg_class c join pg_namespace n on n.oid = c.relnamespace
                     where n.nspname = 'jo' and c.relkind = 'r' and c.relname = p_table) then
    raise exception 'Tabel tidak dikenal: %', p_table;
  end if;
  -- urutan stabil: kunci primer bila ada
  select string_agg(quote_ident(a.attname), ', ' order by array_position(i.indkey, a.attnum))
    into v_pk
    from pg_index i join pg_attribute a on a.attrelid = i.indrelid and a.attnum = any(i.indkey)
   where i.indrelid = ('jo.' || quote_ident(p_table))::regclass and i.indisprimary;
  execute format('select coalesce(jsonb_agg(to_jsonb(t)), ''[]''::jsonb) from (select * from jo.%I order by %s offset %s limit %s) t',
                 p_table, coalesce(v_pk, '1'), greatest(coalesce(p_offset, 0), 0), least(greatest(coalesce(p_limit, 500), 1), 2000))
    into r;
  -- buang nilai rahasia
  if p_table = 'staff' then
    select coalesce(jsonb_agg(x - 'code_hash' - 'code_hint'), '[]'::jsonb) into r from jsonb_array_elements(r) x;
  elsif p_table = 'settings' then
    select coalesce(jsonb_agg(x), '[]'::jsonb) into r from jsonb_array_elements(r) x
     where not (x->>'key' ilike '%secret%' or x->>'key' ilike '%hash%' or x->>'key' ilike '%token%');
  end if;
  return r;
end $$;

-- ringkasan "di mana kita berhenti" untuk TITIK-LANJUT.txt
create or replace function public.console_backup_status() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner']);
  return jsonb_build_object(
    'at', now(),
    'submissions_by_status', (select coalesce(jsonb_object_agg(status, n), '{}'::jsonb) from (select status, count(*) n from jo.submissions group by status) x),
    'submissions_by_discipline', (select coalesce(jsonb_object_agg(discipline, n), '{}'::jsonb) from (select discipline, count(*) n from jo.submissions where status <> 'dibatalkan' group by discipline) x),
    'athletes', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.status <> 'dibatalkan'),
    'athletes_paid', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.status = 'lunas'),
    'actions', jo.action_counts(null),
    'to_verify', (select coalesce(jsonb_agg(s.code || ' (' || coalesce(k.name, s.contact_name) || ', bukti ' ||
                    to_char(s.proof_uploaded_at at time zone 'Asia/Jakarta', 'DD/MM HH24.MI') || ')' order by s.proof_uploaded_at), '[]'::jsonb)
                    from jo.submissions s left join jo.clubs k on k.id = s.club_id where s.status = 'menunggu_verifikasi'),
    'last_mutation_import', (select max(imported_at) from jo.mutations),
    'mutations', (select count(*) from jo.mutations),
    'startlists_published', (select coalesce(jsonb_agg(c.name_id order by c.sort), '[]'::jsonb) from jo.categories c where c.startlist_published),
    'results_published', (select coalesce(jsonb_agg(c.name_id order by c.sort), '[]'::jsonb) from jo.categories c where c.results_published),
    'scores', (select count(*) from jo.scores),
    'last_log', (select coalesce(jsonb_agg(x order by x->>'at' desc), '[]'::jsonb) from (
        select jsonb_build_object('at', a.at, 'action', a.action, 'by', (select name from jo.staff where id = a.staff_id), 'target', a.target_type || ' ' || coalesce(a.target_id, '')) x
          from jo.audit a order by a.at desc limit 15) y));
end $$;

create or replace function public.console_backup_done(p_kind text, p_bytes bigint, p_detail jsonb default '{}'::jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner']);
  if p_kind not in ('data','berkas') then raise exception 'Jenis backup tidak dikenal.'; end if;
  perform jo.log(st.id, 'backup_' || p_kind, 'backup', p_kind, coalesce(p_detail, '{}'::jsonb) || jsonb_build_object('bytes', p_bytes));
  if p_kind = 'data' then
    insert into jo.settings (key, value) values ('backup_last', jsonb_build_object('at', now(), 'bytes', p_bytes, 'by', st.name))
      on conflict (key) do update set value = excluded.value, updated_at = now();
  else
    insert into jo.settings (key, value) values ('backup_files_last', jsonb_build_object('at', now(), 'bytes', p_bytes, 'by', st.name))
      on conflict (key) do update set value = excluded.value, updated_at = now();
  end if;
  return jsonb_build_object('ok', true);
end $$;

-- untuk Ringkasan owner: kapan backup terakhir
create or replace function public.console_backup_last() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner']);
  return jsonb_build_object('data', jo.setting('backup_last'), 'files', jo.setting('backup_files_last'));
end $$;
-- =====================================================================
--  Modul Proyek (v10, 21/10/2026; v11 26/10/2026 RAB rekonsiliasi): Gantt, Struktur, RAB, Pendapatan
--  Pindahan dari workbook "RAB Jabar Open 2026 - Gabungan.xlsx".
--  * Tulis (tambah/ubah/arsip/unggah): hanya OWNER.
--  * Lihat & unduh Gantt/Struktur: owner, superadmin, TD, bendahara.
--  * Lihat & unduh RAB/Pendapatan: owner, superadmin, bendahara.
--  * Nilai turunan (Hari 2026, Harga 2026, Total, Hemat, Durasi, Peringatan,
--    ringkasan) dihitung di fungsi, tidak disimpan.
--  * Hapus = arsip (archived_at), jadi baris bisa dipulihkan.
-- =====================================================================

create table if not exists jo.pm_divisions (
  id          uuid primary key default gen_random_uuid(),
  name        text not null unique,
  tier        text not null default 'divisi' check (tier in ('pengarah','pm','divisi')),
  head_name   text,
  head_title  text,
  description text,
  sort        integer not null default 0,
  updated_at  timestamptz not null default now(),
  archived_at timestamptz
);
create table if not exists jo.pm_members (
  id          uuid primary key default gen_random_uuid(),
  division_id uuid references jo.pm_divisions(id),
  name        text not null,
  role_text   text,
  phone       text,
  staff_id    uuid references jo.staff(id),
  sort        integer not null default 0,
  updated_at  timestamptz not null default now(),
  archived_at timestamptz
);
create table if not exists jo.pm_phases (
  no    integer primary key,
  name  text not null
);
create table if not exists jo.pm_tasks (
  id           uuid primary key default gen_random_uuid(),
  no           integer,
  phase        integer,
  task         text not null,
  pic          text,
  role_text    text,
  division_id  uuid references jo.pm_divisions(id),
  start_date   date,
  end_date     date,
  predecessors integer[] not null default '{}',
  critical     boolean not null default false,
  status       text not null default 'Belum mulai' check (status in ('Belum mulai','Berjalan','Selesai','Tertunda')),
  percent      numeric not null default 0 check (percent >= 0 and percent <= 1),
  note         text,
  sort         integer not null default 0,
  flagged      text,
  updated_at   timestamptz not null default now(),
  archived_at  timestamptz
);
create index if not exists pm_tasks_sort on jo.pm_tasks (phase, sort);
create table if not exists jo.pm_rab_params (
  id         integer primary key default 1 check (id = 1),
  increase   numeric not null default 0.2,
  days_2025  numeric not null default 6,
  days_2026  numeric not null default 9,
  note       text,
  updated_at timestamptz not null default now()
);
create table if not exists jo.pm_rab_sections (
  code        text primary key,
  name        text not null,
  fixed_price boolean not null default false,
  sort        integer not null default 0
);
create table if not exists jo.pm_rab_items (
  id            uuid primary key default gen_random_uuid(),
  section       text not null references jo.pm_rab_sections(code),
  sort          integer not null default 0,
  uraian        text not null,
  keterangan    text,
  vol           numeric not null default 0,
  satuan        text,
  days_2025     numeric,
  price_2025    numeric,
  price_final   numeric,
  status_sistem text check (status_sistem in ('DIHAPUS','DIKURANGI','SISTEM')),
  pct_replaced  numeric not null default 0 check (pct_replaced >= 0 and pct_replaced <= 1),
  note          text,
  flagged       text,
  updated_at    timestamptz not null default now(),
  archived_at   timestamptz
);
create table if not exists jo.pm_income_items (
  id          uuid primary key default gen_random_uuid(),
  grp         text not null check (grp in ('2025','2026')),
  sort        integer not null default 0,
  source      text,
  keterangan  text,
  vol         numeric not null default 0,
  unit        text,
  rate        numeric not null default 0,
  note        text,
  ledger_key  text,
  flagged     text,
  updated_at  timestamptz not null default now(),
  archived_at timestamptz
);
-- v11 (26/10/2026): model RAB rekonsiliasi Inda Sofia: harga final, frekuensi, hari kegiatan, dihitung/tidak
alter table jo.pm_rab_params   add column if not exists event_days numeric not null default 10;
alter table jo.pm_rab_sections add column if not exists hidden boolean not null default false;
alter table jo.pm_rab_sections add column if not exists is_note boolean not null default false;
alter table jo.pm_rab_items    add column if not exists freq numeric;
alter table jo.pm_rab_items    add column if not exists freq_unit text;
alter table jo.pm_rab_items    add column if not exists vol_days boolean not null default false;
alter table jo.pm_rab_items    add column if not exists freq_days boolean not null default false;
alter table jo.pm_rab_items    add column if not exists counted boolean not null default true;
alter table jo.pm_rab_items    add column if not exists source text;

do $$ declare t text; begin
  foreach t in array array['pm_divisions','pm_members','pm_phases','pm_tasks','pm_rab_params','pm_rab_sections','pm_rab_items','pm_income_items'] loop
    execute format('alter table jo.%I enable row level security', t);
  end loop;
end $$;
insert into jo.pm_rab_params (id) values (1) on conflict (id) do nothing;

-- ---------------------------------------------------------------------
-- Akses
-- ---------------------------------------------------------------------
create or replace function jo.pm_require(p_area text) returns jo.staff
language plpgsql stable set search_path = '' as $$
declare st jo.staff;
begin
  if p_area = 'tulis' then
    st := jo.require_staff(array['owner']);
  elsif p_area = 'keuangan' then
    st := jo.require_staff(array['owner','superadmin','bendahara']);
  else
    st := jo.require_staff(array['owner','superadmin','td','bendahara']);
  end if;
  if not coalesce(jo.setting_bool('pm_enabled'), true) and st.role <> 'owner' then
    raise exception 'Modul proyek sedang dinonaktifkan owner.' using hint = 'ERR_FORBIDDEN';
  end if;
  return st;
end $$;

create or replace function jo.pm_today() returns date
language sql stable set search_path = '' as $$ select (now() at time zone 'Asia/Jakarta')::date $$;

create or replace function jo.pm_warning(t jo.pm_tasks) returns text
language sql stable set search_path = '' as $$
  select case
    when t.end_date is null or t.status = 'Selesai' then null
    when t.end_date < jo.pm_today() then 'TERLAMBAT'
    when t.start_date <= jo.pm_today() and t.status = 'Belum mulai' then 'HARUS MULAI'
  end
$$;

-- ---------------------------------------------------------------------
-- Baca: Gantt & Struktur
-- ---------------------------------------------------------------------
create or replace function public.console_pm_overview() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.pm_require('lihat');
  return jsonb_build_object(
    'can_edit', st.role = 'owner',
    'can_finance', st.role in ('owner','superadmin','bendahara'),
    'enabled', coalesce(jo.setting_bool('pm_enabled'), true),
    'today', jo.pm_today(),
    'phases', (select coalesce(jsonb_agg(jsonb_build_object('no', no, 'name', name) order by no), '[]'::jsonb) from jo.pm_phases),
    'divisions', (select coalesce(jsonb_agg(to_jsonb(d) - 'archived_at' order by d.sort, d.name), '[]'::jsonb)
                    from jo.pm_divisions d where d.archived_at is null),
    'members', (select coalesce(jsonb_agg(to_jsonb(m) - 'archived_at' order by m.sort, m.name), '[]'::jsonb)
                  from jo.pm_members m where m.archived_at is null),
    'tasks', (select coalesce(jsonb_agg(to_jsonb(t) - 'archived_at' || jsonb_build_object(
                  'duration', case when t.start_date is not null and t.end_date is not null then t.end_date - t.start_date + 1 end,
                  'warning', jo.pm_warning(t)) order by coalesce(t.phase, 99), t.sort, t.no), '[]'::jsonb)
                from jo.pm_tasks t where t.archived_at is null));
end $$;

-- ---------------------------------------------------------------------
-- Baca: RAB & Pendapatan (rumus sama dengan workbook)
-- ---------------------------------------------------------------------
drop function if exists jo.pm_rab_calc();
create or replace function jo.pm_rab_calc() returns table (
  id uuid, section text, days_2026 numeric, price_2026 numeric, total numeric, saved numeric, vol_eff numeric, freq_eff numeric)
language sql stable set search_path = '' as $$
  select i.id, i.section, x.d26, x.p26,
         x.v * coalesce(x.f, 1) * coalesce(x.p26, 0),
         x.v * coalesce(x.f, 1) * coalesce(x.p26, 0) * i.pct_replaced,
         x.v, x.f
    from jo.pm_rab_items i
    join jo.pm_rab_sections s on s.code = i.section
    cross join jo.pm_rab_params p
    cross join lateral (select
        case when s.fixed_price or i.days_2025 is null then null
             else ceil(i.days_2025 * p.days_2026 / nullif(p.days_2025, 0)) end as d26,
        case when s.fixed_price then i.price_final
             when i.price_2025 is null then null
             else ceil(i.price_2025 * (1 + p.increase) / 1000) * 1000 end as p26,
        case when i.vol_days then p.event_days else i.vol end as v,
        case when not s.fixed_price then ceil(i.days_2025 * p.days_2026 / nullif(p.days_2025, 0))
             when i.freq_days then p.event_days else i.freq end as f) x
   where i.archived_at is null
$$;

create or replace function public.console_pm_finance() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; v_total numeric; v_ref numeric; v_eff numeric; v_sys numeric; v_income numeric;
begin
  st := jo.pm_require('keuangan');
  select coalesce(sum(c.total) filter (where i.counted and not s.is_note), 0),
         coalesce(sum(c.total) filter (where not i.counted and not s.is_note), 0),
         coalesce(sum(c.total) filter (where s.is_note), 0) + coalesce(sum(c.saved) filter (where not s.is_note), 0),
         coalesce(sum(c.total) filter (where i.counted and not s.is_note and s.fixed_price and upper(s.name) like '%SISTEM%'), 0)
    into v_total, v_ref, v_eff, v_sys
    from jo.pm_rab_calc() c join jo.pm_rab_items i on i.id = c.id join jo.pm_rab_sections s on s.code = c.section;
  select coalesce(sum(vol * rate), 0) into v_income from jo.pm_income_items where archived_at is null;
  return jsonb_build_object(
    'can_edit', st.role = 'owner',
    'params', (select to_jsonb(p) from jo.pm_rab_params p where id = 1),
    'sections', (select coalesce(jsonb_agg(to_jsonb(s) order by s.sort, s.code), '[]'::jsonb) from jo.pm_rab_sections s where not s.hidden),
    'items', (select coalesce(jsonb_agg(to_jsonb(i) - 'archived_at' || jsonb_build_object(
                 'days_2026', c.days_2026, 'price_2026', c.price_2026, 'total', c.total, 'saved', c.saved,
                 'vol_eff', c.vol_eff, 'freq_eff', c.freq_eff)
                 order by s.sort, i.sort), '[]'::jsonb)
                from jo.pm_rab_items i join jo.pm_rab_calc() c on c.id = i.id join jo.pm_rab_sections s on s.code = i.section),
    'summary', jsonb_build_object(
        'total', v_total, 'reference', v_ref, 'efficiency', v_eff, 'system', v_sys,
        -- kunci lama tetap dikirim untuk halaman Pendapatan
        'ops', v_total - v_sys, 'saved', v_eff, 'after_saving', v_total,
        'income', v_income, 'balance', v_income - v_total),
    'income', (select coalesce(jsonb_agg(to_jsonb(i) - 'archived_at' || jsonb_build_object('total', i.vol * i.rate) order by i.grp, i.sort), '[]'::jsonb)
                 from jo.pm_income_items i where i.archived_at is null),
    -- pendaftaran 2026 yang sudah lunas, untuk dibandingkan dengan target (dasar 2025)
    'actual', jsonb_build_object(
        'by_discipline', (select coalesce(jsonb_object_agg(d.code, jsonb_build_object(
             'athletes_paid', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.discipline = d.code and s.status = 'lunas'),
             'athletes_registered', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.discipline = d.code and s.status <> 'dibatalkan'),
             'paid', (select coalesce(sum(coalesce(s.paid_amount, s.total_amount)), 0) from jo.submissions s where s.discipline = d.code and s.status = 'lunas'),
             'pairs_paid', (select count(*) from jo.entries e join jo.categories c on c.id = e.category_id join jo.submissions s on s.id = e.submission_id
                              where s.discipline = d.code and s.status = 'lunas' and c.entry_type = 'pair' and e.status <> 'dibatalkan'),
             'pair_fees', (select coalesce(sum(e.fee), 0) from jo.entries e join jo.categories c on c.id = e.category_id join jo.submissions s on s.id = e.submission_id
                              where s.discipline = d.code and s.status = 'lunas' and c.entry_type = 'pair' and e.status <> 'dibatalkan'))), '{}'::jsonb)
             from jo.disciplines d),
        'paid_total', (select coalesce(sum(coalesce(paid_amount, total_amount)), 0) from jo.submissions where status = 'lunas'),
        'outstanding', (select coalesce(sum(total_amount), 0) from jo.submissions where status in ('menunggu_pembayaran','menunggu_verifikasi','perlu_perbaikan'))));
end $$;

-- ---------------------------------------------------------------------
-- Tulis (owner): simpan satu baris
-- ---------------------------------------------------------------------
create or replace function jo.pm_num(v jsonb) returns numeric
language sql immutable set search_path = '' as $$
  select case when v is null or jsonb_typeof(v) = 'null' or btrim(v #>> '{}') = '' then null
              else replace(regexp_replace(v #>> '{}', '[^0-9,.\-]', '', 'g'), ',', '.')::numeric end
$$;

create or replace function jo.pm_save_row(p_kind text, p jsonb) returns uuid
language plpgsql volatile set search_path = '' as $$
declare v_id uuid := nullif(p->>'id','')::uuid; v_div uuid; v_pred integer[];
begin
  if p_kind = 'task' then
    if length(btrim(coalesce(p->>'task',''))) < 2 then raise exception 'Isi nama tugas.'; end if;
    v_div := coalesce(nullif(p->>'division_id','')::uuid,
                      (select id from jo.pm_divisions where name = btrim(coalesce(p->>'division','')) and archived_at is null));
    select coalesce(array_agg(x::integer order by x::integer), '{}') into v_pred
      from regexp_split_to_table(coalesce(p->>'predecessors',''), '[^0-9]+') x where x <> '';
    if v_id is null then
      insert into jo.pm_tasks (no, phase, task, pic, role_text, division_id, start_date, end_date, predecessors, critical, status, percent, note, sort)
      values (coalesce(nullif(p->>'no','')::integer, (select coalesce(max(no), 0) + 1 from jo.pm_tasks)),
              nullif(p->>'phase','')::integer, btrim(p->>'task'), nullif(btrim(coalesce(p->>'pic','')),''), nullif(btrim(coalesce(p->>'role_text','')),''),
              v_div, nullif(p->>'start_date','')::date, nullif(p->>'end_date','')::date, v_pred,
              coalesce((p->>'critical')::boolean, false), coalesce(nullif(p->>'status',''), 'Belum mulai'),
              least(greatest(coalesce(jo.pm_num(p->'percent'), 0), 0), 1), nullif(btrim(coalesce(p->>'note','')),''),
              coalesce(nullif(p->>'sort','')::integer, (select coalesce(max(sort), 0) + 10 from jo.pm_tasks)))
      returning id into v_id;
    else
      update jo.pm_tasks set
        no = coalesce(nullif(p->>'no','')::integer, no), phase = nullif(p->>'phase','')::integer, task = btrim(p->>'task'),
        pic = nullif(btrim(coalesce(p->>'pic','')),''), role_text = nullif(btrim(coalesce(p->>'role_text','')),''),
        division_id = v_div, start_date = nullif(p->>'start_date','')::date, end_date = nullif(p->>'end_date','')::date,
        predecessors = v_pred, critical = coalesce((p->>'critical')::boolean, false),
        status = coalesce(nullif(p->>'status',''), status),
        percent = least(greatest(coalesce(jo.pm_num(p->'percent'), 0), 0), 1),
        note = nullif(btrim(coalesce(p->>'note','')),''), sort = coalesce(nullif(p->>'sort','')::integer, sort),
        flagged = null, archived_at = null, updated_at = now()
       where id = v_id;
      if not found then raise exception 'Tugas tidak ditemukan.'; end if;
    end if;
  elsif p_kind = 'rab_item' then
    if length(btrim(coalesce(p->>'uraian',''))) < 2 then raise exception 'Isi uraian.'; end if;
    if not exists (select 1 from jo.pm_rab_sections where code = p->>'section') then raise exception 'Seksi RAB tidak dikenal.'; end if;
    if v_id is null then
      insert into jo.pm_rab_items (section, sort, uraian, keterangan, vol, satuan, days_2025, price_2025, price_final, status_sistem, pct_replaced, note,
                                   freq, freq_unit, vol_days, freq_days, counted, source)
      values (p->>'section', coalesce(nullif(p->>'sort','')::integer, (select coalesce(max(sort), 0) + 10 from jo.pm_rab_items where section = p->>'section')),
              btrim(p->>'uraian'), nullif(btrim(coalesce(p->>'keterangan','')),''), coalesce(jo.pm_num(p->'vol'), 0), nullif(btrim(coalesce(p->>'satuan','')),''),
              jo.pm_num(p->'days_2025'), jo.pm_num(p->'price_2025'), jo.pm_num(p->'price_final'),
              nullif(upper(btrim(coalesce(p->>'status_sistem',''))),''), least(greatest(coalesce(jo.pm_num(p->'pct_replaced'), 0), 0), 1),
              nullif(btrim(coalesce(p->>'note','')),''),
              jo.pm_num(p->'freq'), nullif(btrim(coalesce(p->>'freq_unit','')),''), coalesce((p->>'vol_days')::boolean, false),
              coalesce((p->>'freq_days')::boolean, false), coalesce((p->>'counted')::boolean, true), nullif(btrim(coalesce(p->>'source','')),''))
      returning id into v_id;
    else
      update jo.pm_rab_items set section = p->>'section', sort = coalesce(nullif(p->>'sort','')::integer, sort),
        uraian = btrim(p->>'uraian'), keterangan = nullif(btrim(coalesce(p->>'keterangan','')),''),
        vol = coalesce(jo.pm_num(p->'vol'), 0), satuan = nullif(btrim(coalesce(p->>'satuan','')),''),
        days_2025 = jo.pm_num(p->'days_2025'), price_2025 = jo.pm_num(p->'price_2025'), price_final = jo.pm_num(p->'price_final'),
        status_sistem = nullif(upper(btrim(coalesce(p->>'status_sistem',''))),''),
        pct_replaced = least(greatest(coalesce(jo.pm_num(p->'pct_replaced'), 0), 0), 1),
        note = nullif(btrim(coalesce(p->>'note','')),''),
        freq = jo.pm_num(p->'freq'), freq_unit = nullif(btrim(coalesce(p->>'freq_unit','')),''),
        vol_days = coalesce((p->>'vol_days')::boolean, false), freq_days = coalesce((p->>'freq_days')::boolean, false),
        counted = coalesce((p->>'counted')::boolean, counted), source = nullif(btrim(coalesce(p->>'source','')),''),
        flagged = null, archived_at = null, updated_at = now()
       where id = v_id;
      if not found then raise exception 'Baris RAB tidak ditemukan.'; end if;
    end if;
  elsif p_kind = 'income_item' then
    if coalesce(p->>'grp','') not in ('2025','2026') then raise exception 'Kelompok pendapatan harus 2025 atau 2026.'; end if;
    if v_id is null then
      insert into jo.pm_income_items (grp, sort, source, keterangan, vol, unit, rate, note, ledger_key)
      values (p->>'grp', coalesce(nullif(p->>'sort','')::integer, (select coalesce(max(sort), 0) + 10 from jo.pm_income_items where grp = p->>'grp')),
              nullif(btrim(coalesce(p->>'source','')),''), nullif(btrim(coalesce(p->>'keterangan','')),''),
              coalesce(jo.pm_num(p->'vol'), 0), nullif(btrim(coalesce(p->>'unit','')),''), coalesce(jo.pm_num(p->'rate'), 0),
              nullif(btrim(coalesce(p->>'note','')),''), nullif(p->>'ledger_key',''))
      returning id into v_id;
    else
      update jo.pm_income_items set grp = p->>'grp', sort = coalesce(nullif(p->>'sort','')::integer, sort),
        source = nullif(btrim(coalesce(p->>'source','')),''), keterangan = nullif(btrim(coalesce(p->>'keterangan','')),''),
        vol = coalesce(jo.pm_num(p->'vol'), 0), unit = nullif(btrim(coalesce(p->>'unit','')),''), rate = coalesce(jo.pm_num(p->'rate'), 0),
        note = nullif(btrim(coalesce(p->>'note','')),''), ledger_key = coalesce(nullif(p->>'ledger_key',''), ledger_key),
        flagged = null, archived_at = null, updated_at = now()
       where id = v_id;
      if not found then raise exception 'Baris pendapatan tidak ditemukan.'; end if;
    end if;
  elsif p_kind = 'division' then
    if length(btrim(coalesce(p->>'name',''))) < 2 then raise exception 'Isi nama divisi.'; end if;
    if v_id is null then
      insert into jo.pm_divisions (name, tier, head_name, head_title, description, sort)
      values (btrim(p->>'name'), coalesce(nullif(p->>'tier',''), 'divisi'), nullif(btrim(coalesce(p->>'head_name','')),''),
              nullif(btrim(coalesce(p->>'head_title','')),''), nullif(btrim(coalesce(p->>'description','')),''),
              coalesce(nullif(p->>'sort','')::integer, (select coalesce(max(sort), 0) + 10 from jo.pm_divisions)))
      returning id into v_id;
    else
      update jo.pm_divisions set name = btrim(p->>'name'), tier = coalesce(nullif(p->>'tier',''), tier),
        head_name = nullif(btrim(coalesce(p->>'head_name','')),''), head_title = nullif(btrim(coalesce(p->>'head_title','')),''),
        description = nullif(btrim(coalesce(p->>'description','')),''), sort = coalesce(nullif(p->>'sort','')::integer, sort),
        archived_at = null, updated_at = now()
       where id = v_id;
      if not found then raise exception 'Divisi tidak ditemukan.'; end if;
    end if;
  elsif p_kind = 'member' then
    if length(btrim(coalesce(p->>'name',''))) < 2 then raise exception 'Isi nama anggota.'; end if;
    if v_id is null then
      insert into jo.pm_members (division_id, name, role_text, phone, sort)
      values (nullif(p->>'division_id','')::uuid, jo.name_case(p->>'name'), nullif(btrim(coalesce(p->>'role_text','')),''),
              nullif(regexp_replace(coalesce(p->>'phone',''), '[^0-9+]', '', 'g'), ''),
              coalesce(nullif(p->>'sort','')::integer, (select coalesce(max(sort), 0) + 10 from jo.pm_members)))
      returning id into v_id;
    else
      update jo.pm_members set division_id = nullif(p->>'division_id','')::uuid, name = jo.name_case(p->>'name'),
        role_text = nullif(btrim(coalesce(p->>'role_text','')),''), phone = nullif(regexp_replace(coalesce(p->>'phone',''), '[^0-9+]', '', 'g'), ''),
        sort = coalesce(nullif(p->>'sort','')::integer, sort), archived_at = null, updated_at = now()
       where id = v_id;
      if not found then raise exception 'Anggota tidak ditemukan.'; end if;
    end if;
  elsif p_kind = 'params' then
    update jo.pm_rab_params set
      increase = coalesce(jo.pm_num(p->'increase'), increase), days_2025 = coalesce(jo.pm_num(p->'days_2025'), days_2025),
      days_2026 = coalesce(jo.pm_num(p->'days_2026'), days_2026), event_days = coalesce(jo.pm_num(p->'event_days'), event_days),
      note = coalesce(p->>'note', note), updated_at = now()
     where id = 1;
    if (select days_2025 from jo.pm_rab_params where id = 1) <= 0 then raise exception 'Hari 2025 harus lebih dari 0.'; end if;
    if (select event_days from jo.pm_rab_params where id = 1) <= 0 then raise exception 'Jumlah hari kegiatan harus lebih dari 0.'; end if;
    v_id := null;
  else
    raise exception 'Jenis data tidak dikenal: %', p_kind;
  end if;
  return v_id;
end $$;

create or replace function public.console_pm_save(p_kind text, p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_id uuid;
begin
  st := jo.pm_require('tulis');
  v_id := jo.pm_save_row(p_kind, p);
  perform jo.log(st.id, 'proyek_simpan', 'pm_' || p_kind, coalesce(v_id::text, p_kind),
    jsonb_build_object('nama', coalesce(p->>'task', p->>'uraian', p->>'source', p->>'name', p_kind)));
  return jsonb_build_object('id', v_id);
end $$;

-- arsip (= hapus dari tampilan, bisa dipulihkan dari Log/backup)
create or replace function public.console_pm_archive(p_kind text, p_id uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.pm_require('tulis');
  if p_kind = 'task' then update jo.pm_tasks set archived_at = now() where id = p_id;
  elsif p_kind = 'rab_item' then update jo.pm_rab_items set archived_at = now() where id = p_id;
  elsif p_kind = 'income_item' then update jo.pm_income_items set archived_at = now() where id = p_id;
  elsif p_kind = 'division' then
    if exists (select 1 from jo.pm_tasks where division_id = p_id and archived_at is null) then
      raise exception 'Divisi masih punya tugas. Pindahkan tugasnya dulu.';
    end if;
    update jo.pm_divisions set archived_at = now() where id = p_id;
  elsif p_kind = 'member' then update jo.pm_members set archived_at = now() where id = p_id;
  else raise exception 'Jenis data tidak dikenal.';
  end if;
  if not found then raise exception 'Data tidak ditemukan.'; end if;
  perform jo.log(st.id, 'proyek_arsip', 'pm_' || p_kind, p_id::text, '{}'::jsonb);
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------------
-- Unggah xlsx (owner): diterapkan sekaligus atau tidak sama sekali
--   p = {params:{...}, tasks:[...], rab_items:[...], income_items:[...],
--        missing:{tasks:[id], rab_items:[id], income_items:[id]}, file:'nama.xlsx'}
-- ---------------------------------------------------------------------
create or replace function public.console_pm_import(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jsonb; n_ins integer := 0; n_upd integer := 0; n_flag integer := 0; n_one integer; v_tag text;
begin
  st := jo.pm_require('tulis');
  v_tag := 'Tidak ada di unggahan ' || to_char(now() at time zone 'Asia/Jakarta', 'DD/MM/YYYY HH24.MI');
  if jsonb_typeof(p->'params') = 'object' then perform jo.pm_save_row('params', p->'params'); end if;
  for x in select * from jsonb_array_elements(coalesce(p->'tasks','[]'::jsonb)) loop
    if nullif(x->>'id','') is null then n_ins := n_ins + 1; else n_upd := n_upd + 1; end if;
    perform jo.pm_save_row('task', x);
  end loop;
  for x in select * from jsonb_array_elements(coalesce(p->'rab_items','[]'::jsonb)) loop
    if nullif(x->>'id','') is null then n_ins := n_ins + 1; else n_upd := n_upd + 1; end if;
    perform jo.pm_save_row('rab_item', x);
  end loop;
  for x in select * from jsonb_array_elements(coalesce(p->'income_items','[]'::jsonb)) loop
    if nullif(x->>'id','') is null then n_ins := n_ins + 1; else n_upd := n_upd + 1; end if;
    perform jo.pm_save_row('income_item', x);
  end loop;
  update jo.pm_tasks set flagged = v_tag where archived_at is null and id in (select (jsonb_array_elements_text(coalesce(p->'missing'->'tasks','[]'::jsonb)))::uuid);
  get diagnostics n_one = row_count; n_flag := n_flag + n_one;
  update jo.pm_rab_items set flagged = v_tag where archived_at is null and id in (select (jsonb_array_elements_text(coalesce(p->'missing'->'rab_items','[]'::jsonb)))::uuid);
  get diagnostics n_one = row_count; n_flag := n_flag + n_one;
  update jo.pm_income_items set flagged = v_tag where archived_at is null and id in (select (jsonb_array_elements_text(coalesce(p->'missing'->'income_items','[]'::jsonb)))::uuid);
  get diagnostics n_one = row_count; n_flag := n_flag + n_one;
  perform jo.log(st.id, 'proyek_unggah', 'pm_import', coalesce(p->>'file', 'xlsx'),
    jsonb_build_object('baru', n_ins, 'diubah', n_upd, 'ditandai', n_flag));
  return jsonb_build_object('inserted', n_ins, 'updated', n_upd, 'flagged', n_flag);
end $$;

-- saklar modul (owner)
create or replace function public.console_pm_toggle(p_on boolean) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner']);
  insert into jo.settings (key, value) values ('pm_enabled', to_jsonb(coalesce(p_on, true)))
    on conflict (key) do update set value = excluded.value, updated_at = now();
  perform jo.log(st.id, 'proyek_saklar', 'settings', 'pm_enabled', jsonb_build_object('aktif', coalesce(p_on, true)));
  return jsonb_build_object('enabled', coalesce(p_on, true));
end $$;
-- =====================================================================
--  Calon mitra / sponsor (v11, 21/10/2026)
--  Formulir singkat di beranda (#mitra): nama, perusahaan, WhatsApp,
--  kebutuhan. Panitia melihat dan menindaklanjuti di Konsol > Calon mitra
--  (owner, superadmin, bendahara).
-- =====================================================================
create table if not exists jo.partner_leads (
  id          uuid primary key default gen_random_uuid(),
  name        text not null,
  company     text not null,
  phone       text not null,
  inquiry     text,
  lang        text not null default 'id',
  status      text not null default 'baru' check (status in ('baru','dihubungi','deal','tidak_lanjut')),
  note        text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now(),
  updated_by  uuid references jo.staff(id)
);
create index if not exists partner_leads_created on jo.partner_leads (created_at desc);
alter table jo.partner_leads enable row level security;

-- dipanggil dari beranda tanpa sesi (kunci anon); dibatasi per nomor dan total per jam
create or replace function public.public_partner_lead(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare v_phone text; v_id uuid;
begin
  -- kolom jebakan bot: bila terisi, pura-pura berhasil
  if length(coalesce(p->>'website', '')) > 0 then return jsonb_build_object('ok', true); end if;
  if length(btrim(coalesce(p->>'name', ''))) < 2 then raise exception 'Isi nama Anda.' using hint = 'ERR_NAME'; end if;
  if length(btrim(coalesce(p->>'company', ''))) < 2 then raise exception 'Isi nama perusahaan atau lembaga.' using hint = 'ERR_COMPANY'; end if;
  v_phone := regexp_replace(coalesce(p->>'phone', ''), '[^0-9]', '', 'g');
  if v_phone like '62%' then v_phone := '0' || substr(v_phone, 3); end if;
  if length(v_phone) < 9 or length(v_phone) > 15 then raise exception 'Nomor WhatsApp tidak valid.' using hint = 'ERR_PHONE'; end if;
  if length(coalesce(p->>'inquiry', '')) > 2000 then raise exception 'Pesan terlalu panjang (maks. 2000 karakter).' using hint = 'ERR_LONG'; end if;
  if (select count(*) from jo.partner_leads where phone = v_phone and created_at > now() - interval '1 day') >= 3 then
    raise exception 'Pesan dari nomor ini sudah kami terima. Tim kami akan menghubungi Anda.' using hint = 'ERR_RATE';
  end if;
  if (select count(*) from jo.partner_leads where created_at > now() - interval '1 hour') >= 40 then
    raise exception 'Sedang banyak pesan masuk. Coba lagi beberapa saat lagi atau hubungi kami lewat WhatsApp.' using hint = 'ERR_RATE';
  end if;
  insert into jo.partner_leads (name, company, phone, inquiry, lang)
  values (left(btrim(p->>'name'), 120), left(btrim(p->>'company'), 160), v_phone,
          nullif(left(btrim(coalesce(p->>'inquiry', '')), 2000), ''), case when p->>'lang' = 'en' then 'en' else 'id' end)
  returning id into v_id;
  perform jo.log(null, 'calon_mitra_masuk', 'partner_lead', v_id::text, jsonb_build_object('perusahaan', left(btrim(p->>'company'), 160)));
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.console_partner_leads() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','bendahara']);
  return jsonb_build_object(
    'can_edit', true,
    'can_delete', st.role in ('owner','superadmin'),
    'counts', (select coalesce(jsonb_object_agg(status, n), '{}'::jsonb) from (select status, count(*) n from jo.partner_leads group by status) x),
    'items', (select coalesce(jsonb_agg(to_jsonb(l) || jsonb_build_object('updated_by_name', (select name from jo.staff where id = l.updated_by))
               order by l.created_at desc), '[]'::jsonb) from jo.partner_leads l));
end $$;

create or replace function public.console_partner_lead_update(p_id uuid, p_status text, p_note text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','bendahara']);
  if p_status not in ('baru','dihubungi','deal','tidak_lanjut') then raise exception 'Status tidak dikenal.'; end if;
  update jo.partner_leads set status = p_status, note = nullif(btrim(coalesce(p_note, '')), ''), updated_at = now(), updated_by = st.id
   where id = p_id;
  if not found then raise exception 'Data tidak ditemukan.'; end if;
  perform jo.log(st.id, 'calon_mitra_status', 'partner_lead', p_id::text, jsonb_build_object('status', p_status));
  return jsonb_build_object('ok', true);
end $$;

-- Hapus calon mitra (5 Nov 2026): owner & superadmin, alasan opsional, ringkasan tetap di Log.
-- Tidak ada berkas terkait, jadi cukup hapus barisnya.
create or replace function public.console_partner_lead_delete(p_id uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; l jo.partner_leads;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into l from jo.partner_leads where id = p_id for update;
  if l.id is null then raise exception 'Data tidak ditemukan.'; end if;
  delete from jo.partner_leads where id = l.id;
  perform jo.log(st.id, 'calon_mitra_dihapus', 'partner_lead', l.id::text,
    jsonb_build_object('perusahaan', l.company, 'nama', l.name, 'phone', l.phone, 'status', l.status,
                       'reason', nullif(trim(coalesce(p_reason, '')), '')));
  return jsonb_build_object('ok', true);
end $$;
-- =====================================================================
--  Direktori atlet publik (v12, 28/10/2026) — halaman atlet.html
--  * Tertutup selama masa pendaftaran. Mode 'auto' membuka otomatis pada
--    athletes_release_at (12 Des 2026 00:00 WIB); owner/superadmin bisa
--    memaksa 'on' atau 'off' dari Konsol > Pengaturan.
--  * Hanya atlet terdaftar penuh: pendaftaran lunas, dokumen valid, dan
--    minimal satu nomor yang tidak dibatalkan. Tanggal lahir tidak pernah
--    dikirim; pas foto atlet yang berusia di bawah 10 tahun pada hari
--    pertama kejuaraan tidak pernah dikirim.
--  * Tim beregu tampil sebagai kartu sendiri.
--  * Rincian (jadwal & medali) hanya muncul setelah jadwal pertandingan
--    atau hasil kategori terkait dipublikasikan.
-- =====================================================================
insert into jo.settings (key, value) values
  ('athletes_directory', '"auto"'::jsonb),
  ('athletes_release_at', '"2026-12-12T00:00:00+07:00"'::jsonb)
on conflict (key) do nothing;

create or replace function jo.athletes_open() returns boolean
language sql stable set search_path = '' as $$
  select case coalesce(jo.setting_text('athletes_directory'), 'auto')
    when 'on' then true
    when 'off' then false
    else now() >= coalesce(nullif(jo.setting_text('athletes_release_at'), '')::timestamptz,
                           timestamptz '2026-12-12 00:00:00+07')
  end
$$;

-- batas usia pas foto: lahir paling lambat 10 tahun sebelum hari pertama kejuaraan
create or replace function jo.photo_ok(p_birth date) returns boolean
language sql immutable set search_path = '' as $$
  select p_birth is not null and p_birth <= date '2016-12-12'
$$;

-- atlet yang boleh tampil
create or replace function jo.dir_athlete_visible(p_athlete uuid) returns boolean
language sql stable set search_path = '' as $$
  select exists (
    select 1 from jo.athletes a
      join jo.submissions s on s.id = a.submission_id
      join jo.entry_athletes ea on ea.athlete_id = a.id
      join jo.entries en on en.id = ea.entry_id
     where a.id = p_athlete and s.status = 'lunas' and a.doc_status = 'valid' and en.status <> 'dibatalkan')
$$;

-- semua kartu (atlet + tim beregu) dalam satu bentuk
drop function if exists jo.dir_cards();
create function jo.dir_cards() returns table (
  kind text, id uuid, name text, gender text, discipline text, club text, region text,
  cats_id text[], cats_en text[], photo text, members text[], has_detail boolean, haystack text, photo_hidden boolean)
language sql stable set search_path = '' as $$
  with ath as (
    select a.id, a.full_name, a.gender, a.birth_date, a.photo_thumb, s.discipline,
           coalesce(k.name, 'Perorangan') as club,
           coalesce(k.kab_kota, a.kab_kota, k.country, a.country, 'Tidak diketahui') as region
      from jo.athletes a
      join jo.submissions s on s.id = a.submission_id
      left join jo.clubs k on k.id = s.club_id
     where s.status = 'lunas' and a.doc_status = 'valid'
  ),
  ent as (
    select ea.athlete_id, c.name_id, c.name_en, c.sort, c.id as cat_id,
           (c.startlist_published or c.results_published) as pub
      from jo.entry_athletes ea
      join jo.entries en on en.id = ea.entry_id and en.status <> 'dibatalkan'
      join jo.categories c on c.id = en.category_id
  ),
  acard as (
    select 'athlete'::text as kind, ath.id, ath.full_name as name, ath.gender, ath.discipline, ath.club, ath.region,
           array_agg(distinct e.name_id) as cats_id, array_agg(distinct e.name_en) as cats_en,
           case when jo.photo_ok(ath.birth_date) then ath.photo_thumb end as photo,
           null::text[] as members,
           bool_or(e.pub) as has_detail,
           not jo.photo_ok(ath.birth_date) as photo_hidden
      from ath join ent e on e.athlete_id = ath.id
     group by ath.id, ath.full_name, ath.gender, ath.discipline, ath.club, ath.region, ath.birth_date, ath.photo_thumb
  ),
  tcard as (
    select 'team'::text as kind, t.id, t.name, case when t.discipline = 'WAG' then 'F' when t.discipline = 'MAG' then 'M' else 'X' end as gender,
           t.discipline, coalesce(k.name, 'Perorangan') as club, coalesce(k.kab_kota, k.country, 'Tidak diketahui') as region,
           array['Beregu ' || t.level] as cats_id, array['Team ' || t.level] as cats_en,
           null::text as photo,
           array(select a.full_name from jo.team_members tm join jo.athletes a on a.id = tm.athlete_id
                  where tm.team_id = t.id and jo.dir_athlete_visible(a.id) order by tm.sort, a.full_name) as members,
           (coalesce((select tl.published from jo.team_levels tl where tl.discipline = t.discipline and tl.level = t.level), false)
            or exists (select 1 from jo.team_members tm join jo.entries en on en.id = tm.entry_id
                        join jo.categories c on c.id = en.category_id
                        where tm.team_id = t.id and (c.startlist_published or c.results_published))) as has_detail,
           false as photo_hidden
      from jo.teams t
      join jo.submissions s on s.id = t.submission_id
      left join jo.clubs k on k.id = s.club_id
     where s.status = 'lunas'
       and exists (select 1 from jo.team_members tm where tm.team_id = t.id and jo.dir_athlete_visible(tm.athlete_id))
  )
  select x.kind, x.id, x.name, x.gender, x.discipline, x.club, x.region, x.cats_id, x.cats_en, x.photo, x.members, x.has_detail,
         lower(x.name || ' ' || x.club || ' ' || x.region || ' ' || coalesce(array_to_string(x.members, ' '), '')) as haystack,
         x.photo_hidden
    from (select * from acard union all select * from tcard) x
$$;

create or replace function public.public_athletes_open() returns boolean
language sql stable security definer set search_path = '' as $$
  select jo.athletes_open()
$$;

-- daftar kartu, disaring dan dipotong per halaman (pas foto dikirim hanya untuk halaman yang diminta)
create or replace function public.public_athletes(p jsonb) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare
  v_q text := lower(btrim(coalesce(p->>'q', '')));
  v_disc text := nullif(p->>'discipline', '');
  v_region text := nullif(p->>'region', '');
  v_club text := nullif(p->>'club', '');
  v_gender text := nullif(p->>'gender', '');
  v_off integer := greatest(coalesce((p->>'offset')::integer, 0), 0);
  v_lim integer := least(greatest(coalesce((p->>'limit')::integer, 24), 1), 48);
  res jsonb;
begin
  if not jo.athletes_open() then return jsonb_build_object('open', false); end if;
  if length(v_q) > 80 then v_q := left(v_q, 80); end if;
  with f as (
    select * from jo.dir_cards() c
     where (v_q = '' or c.haystack like '%' || v_q || '%')
       and (v_disc is null or c.discipline = v_disc)
       and (v_region is null or c.region = v_region)
       and (v_club is null or c.club = v_club)
       and (v_gender is null or c.gender = v_gender)
  ), pg as (
    select * from f order by lower(f.name), f.kind, f.id offset v_off limit v_lim
  )
  select jsonb_build_object(
    'open', true,
    'total', (select count(*) from f),
    'athletes', (select count(*) from f where kind = 'athlete'),
    'teams', (select count(*) from f where kind = 'team'),
    'items', (select coalesce(jsonb_agg(jsonb_build_object(
        'kind', pg.kind, 'id', pg.id, 'name', pg.name, 'gender', pg.gender, 'discipline', pg.discipline,
        'club', pg.club, 'region', pg.region, 'cats_id', pg.cats_id, 'cats_en', pg.cats_en,
        'photo', pg.photo, 'photo_hidden', pg.photo_hidden, 'members', pg.members, 'has_detail', pg.has_detail)
        order by lower(pg.name), pg.kind, pg.id), '[]'::jsonb) from pg))
  into res;
  return res;
end $$;

-- pilihan saringan: kab/kota dan klub yang punya atlet tampil
create or replace function public.public_athletes_filters() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
begin
  if not jo.athletes_open() then return jsonb_build_object('open', false); end if;
  return (with c as (select * from jo.dir_cards())
    select jsonb_build_object('open', true,
      'regions', (select coalesce(jsonb_agg(r order by r), '[]'::jsonb) from (select distinct region as r from c) x),
      'clubs', (select coalesce(jsonb_agg(jsonb_build_object('name', k, 'region', rg) order by lower(k)), '[]'::jsonb)
                  from (select club as k, min(region) as rg from c group by club) y)));
end $$;

-- rincian satu kartu: jadwal (bila jadwal kategori terbit) dan hasil/medali (bila hasil terbit)
create or replace function jo.dir_entry_json(p_entry uuid) returns jsonb
language plpgsql stable set search_path = '' as $$
declare en jo.entries; c jo.categories; ses jo.sessions; r jsonb; out jsonb;
begin
  select * into en from jo.entries where id = p_entry;
  select * into c from jo.categories where id = en.category_id;
  out := jsonb_build_object('category_id', c.id, 'discipline', c.discipline, 'name_id', c.name_id, 'name_en', c.name_en,
                            'team_only', en.team_only, 'dns', en.status = 'dns');
  if c.startlist_published then
    select * into ses from jo.sessions where id = en.session_id;
    out := out || jsonb_build_object('schedule', jsonb_build_object(
      'session', ses.name, 'day', ses.day, 'start_time', ses.start_time, 'group_no', en.group_no, 'start_order', en.start_order));
  end if;
  if c.results_published then
    select x into r from jsonb_array_elements(jo.category_results(c.id)) x where x->>'entry_id' = p_entry::text;
    if r is not null then
      out := out || jsonb_build_object('result', jsonb_build_object(
        'rank', r->'rank', 'total', r->'total', 'medal', r->'medal', 'mini', r->'mini', 'award_rank', r->'award_rank',
        'app_medals', r->'app_medals', 'priangan_rank', r->'priangan_rank', 'priangan_medal', r->'priangan_medal',
        'exhibition', c.exhibition));
    end if;
  end if;
  return out;
end $$;

create or replace function jo.dir_team_result(p_team uuid) returns jsonb
language plpgsql stable set search_path = '' as $$
declare t jo.teams; r jsonb;
begin
  select * into t from jo.teams where id = p_team;
  if not coalesce((select tl.published from jo.team_levels tl where tl.discipline = t.discipline and tl.level = t.level), false) then
    return null;
  end if;
  select x into r from jsonb_array_elements(jo.team_results(t.discipline, t.level, false)) x where x->>'team_id' = p_team::text;
  if r is null then return null; end if;
  return jsonb_build_object('rank', r->'rank', 'total', r->'total', 'trophy', r->'trophy');
end $$;

create or replace function public.public_athlete_detail(p_kind text, p_id uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare t jo.teams;
begin
  if not jo.athletes_open() then return jsonb_build_object('open', false); end if;
  if p_kind = 'athlete' then
    if not jo.dir_athlete_visible(p_id) then raise exception 'Data atlet tidak ditemukan.' using hint = 'ERR_NOT_FOUND'; end if;
    return jsonb_build_object('open', true,
      'entries', (select coalesce(jsonb_agg(jo.dir_entry_json(en.id) order by c.sort, c.id), '[]'::jsonb)
                    from jo.entry_athletes ea join jo.entries en on en.id = ea.entry_id and en.status <> 'dibatalkan'
                    join jo.categories c on c.id = en.category_id
                   where ea.athlete_id = p_id),
      'teams', (select coalesce(jsonb_agg(jsonb_build_object('name', tm.name, 'level', tm.level, 'discipline', tm.discipline,
                        'result', jo.dir_team_result(tm.id)) order by tm.name), '[]'::jsonb)
                  from jo.teams tm join jo.submissions s on s.id = tm.submission_id
                 where s.status = 'lunas' and exists (select 1 from jo.team_members x where x.team_id = tm.id and x.athlete_id = p_id)));
  elsif p_kind = 'team' then
    select tm.* into t from jo.teams tm join jo.submissions s on s.id = tm.submission_id where tm.id = p_id and s.status = 'lunas';
    if t.id is null then raise exception 'Data tim tidak ditemukan.' using hint = 'ERR_NOT_FOUND'; end if;
    return jsonb_build_object('open', true,
      'result', jo.dir_team_result(t.id),
      'members', (select coalesce(jsonb_agg(jo.dir_entry_json(tm.entry_id) || jsonb_build_object('name', a.full_name)
                        order by tm.sort, a.full_name), '[]'::jsonb)
                    from jo.team_members tm join jo.athletes a on a.id = tm.athlete_id
                   where tm.team_id = t.id and jo.dir_athlete_visible(a.id)));
  end if;
  raise exception 'Permintaan tidak dikenal.' using hint = 'ERR_KIND';
end $$;

-- Konsol: lihat dan ubah mode direktori (owner, superadmin)
create or replace function public.console_athletes_directory() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return jsonb_build_object(
    'mode', coalesce(jo.setting_text('athletes_directory'), 'auto'),
    'release_at', jo.setting_text('athletes_release_at'),
    'open', jo.athletes_open(),
    'visible', (select count(*) from jo.dir_cards() where kind = 'athlete'),
    'teams', (select count(*) from jo.dir_cards() where kind = 'team'),
    'hidden_photos', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id
                       where s.status = 'lunas' and a.doc_status = 'valid' and not jo.photo_ok(a.birth_date)));
end $$;

create or replace function public.console_set_athletes_directory(p_mode text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  if p_mode not in ('auto','on','off') then raise exception 'Mode tidak dikenal.' using hint = 'ERR_MODE'; end if;
  insert into jo.settings (key, value, updated_at, updated_by) values ('athletes_directory', to_jsonb(p_mode), now(), st.id)
  on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
  perform jo.log(st.id, 'pengaturan_diubah', 'setting', 'athletes_directory', jsonb_build_object('value', p_mode));
  return public.console_athletes_directory();
end $$;
-- =====================================================================
--  Jabar Open 2026 — Pendaftaran Massal (min. 30 atlet, maks. 250 per kode)
--  Spesifikasi: dokumen proyek "Spesifikasi Pendaftaran Massal" (disetujui 6 Nov 2026)
--
--  Alur: Inda/Owner membuat kode akses untuk satu klub -> klub (pemilik + maks. 2
--  kolaborator) mengisi lembar atlet yang tersimpan di server -> kirim per batch
--  (batch pertama min. 30) -> transfer Mandiri (boleh dipecah, maks. 5) + unggah bukti
--  -> Inda memverifikasi -> batch lunas -> pendaftaran biasa per disiplin ikut lunas
--  dan email AIC terkirim seperti biasa.
--
--  Saat batch dikirim, sistem memanggil public_register per disiplin dalam "mode
--  massal" (set_config('jo.bulk', ...)): tanpa batas 10 atlet, tanpa QRIS/kode
--  unik (payment_method 'transfer'), tanpa email pendaftaran per disiplin.
-- =====================================================================

alter table jo.submissions drop constraint if exists submissions_payment_method_check;
alter table jo.submissions add constraint submissions_payment_method_check
  check (payment_method in ('qris','manual','transfer'));

create sequence if not exists jo.bulk_seq;

create table if not exists jo.bulk_accounts (
  id             uuid primary key default gen_random_uuid(),
  seq            integer not null unique,
  code_hash      text not null unique,
  code_hint      text,
  status         text not null default 'aktif' check (status in ('aktif','dicabut')),
  label          text not null,                 -- nama klub sesuai catatan panitia
  req_name       text,                          -- peminta kode
  req_phone      text,
  note           text,
  created_by     uuid references jo.staff(id),
  created_at     timestamptz not null default now(),
  opened_at      timestamptz,                   -- pertama kali kode dibuka klub
  expires_at     timestamptz,                   -- 7 hari sejak dibuka (maks. batas pendaftaran)
  extended_days  integer,
  extended_by    uuid references jo.staff(id),
  extended_at    timestamptz,
  owner_name     text,
  owner_phone    text,
  owner_email    text,
  owner_role     text,
  club_id        uuid references jo.clubs(id),
  club_new       jsonb,                         -- klub baru (dibuat saat batch pertama)
  collaborators  jsonb not null default '[]'::jsonb,  -- [{id:'k1',name,phone}]
  reminded_at    timestamptz,
  completed_at   timestamptz,                   -- ditandai selesai oleh verifikator (label saja, kode tetap berfungsi)
  completed_by   uuid references jo.staff(id),
  completed_note text,
  updated_at     timestamptz not null default now()
);

create table if not exists jo.bulk_batches (
  id           uuid primary key default gen_random_uuid(),
  bulk_id      uuid not null references jo.bulk_accounts(id) on delete cascade,
  no           integer not null,
  code         text not null unique,
  person       text,
  athletes     integer not null default 0,
  total        integer not null default 0,
  split        jsonb not null default '{}'::jsonb,   -- {mode:'penuh'|'rata'|'bebas', amounts:[...]}
  due_at       timestamptz not null,
  status       text not null default 'menunggu' check (status in ('menunggu','lunas','dibatalkan')),
  paid_at      timestamptz,
  verified_by  uuid references jo.staff(id),
  refund_due   integer not null default 0,           -- dana yang perlu dikembalikan (penarikan/pembatalan setelah bayar)
  created_at   timestamptz not null default now(),
  unique (bulk_id, no)
);

create table if not exists jo.bulk_rows (
  id          uuid primary key default gen_random_uuid(),
  bulk_id     uuid not null references jo.bulk_accounts(id) on delete cascade,
  row_no      integer not null check (row_no between 1 and 250),
  data        jsonb not null default '{}'::jsonb,
  photo_thumb text,
  batch_id    uuid references jo.bulk_batches(id),
  updated_at  timestamptz not null default now(),
  updated_by  text,
  unique (bulk_id, row_no)
);
create index if not exists bulk_rows_bulk_idx on jo.bulk_rows(bulk_id, updated_at);

create table if not exists jo.bulk_payments (
  id            bigserial primary key,
  batch_id      uuid not null references jo.bulk_batches(id) on delete cascade,
  amount        integer not null check (amount > 0),
  transfer_date date,
  proof_path    text not null,
  person        text,
  uploaded_at   timestamptz not null default now(),
  status        text not null default 'menunggu' check (status in ('menunggu','cocok','tidak_cocok')),
  note          text,
  verified_by   uuid references jo.staff(id),
  verified_at   timestamptz
);

create table if not exists jo.bulk_log (
  id      bigserial primary key,
  bulk_id uuid not null references jo.bulk_accounts(id) on delete cascade,
  at      timestamptz not null default now(),
  person  text,
  action  text not null,
  detail  jsonb not null default '{}'::jsonb
);
create index if not exists bulk_log_bulk_idx on jo.bulk_log(bulk_id, at desc);

alter table jo.submissions add column if not exists bulk_batch_id uuid references jo.bulk_batches(id);

insert into jo.settings (key, value) values
  ('bulk_min', '30'::jsonb),
  ('bulk_max', '250'::jsonb),
  ('bulk_days', '7'::jsonb),
  ('bulk_wa', '"6282115596852"'::jsonb),
  ('bulk_bank', '{"bank":"Mandiri","number":"1300030431533","name":"Inda Sopia","title":"Finance Manager Jabar Open 2026"}'::jsonb)
on conflict (key) do nothing;

-- ---------------------------------------------------------------------
-- Helper
-- ---------------------------------------------------------------------
create or replace function jo.in_bulk() returns boolean
language sql stable set search_path = '' as $$
  select coalesce(current_setting('jo.bulk', true), '') <> ''
$$;

create or replace function jo.bulk_deadline() returns timestamptz
language sql stable set search_path = '' as $$
  select coalesce((jo.setting_text('registration_deadline'))::timestamptz, now() + interval '30 days')
$$;

create or replace function jo.bulk_code_label(b jo.bulk_accounts) returns text
language sql immutable set search_path = '' as $$
  select 'JO26-MS-' || lpad(b.seq::text, 3, '0')
$$;

-- pengelola: owner, atau superadmin yang namanya ada di pengaturan bulk_manager_ids
create or replace function jo.bulk_manager() returns jo.staff
language plpgsql stable set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  if st.role <> 'owner' and not coalesce(jo.setting('bulk_manager_ids') ? st.id::text, false) then
    raise exception 'Hanya Inda (Finance Manager) dan owner yang bisa mengubah pendaftaran massal.';
  end if;
  return st;
end $$;

create or replace function jo.bulk_is_manager(st jo.staff) returns boolean
language sql stable set search_path = '' as $$
  select st.role = 'owner' or coalesce(jo.setting('bulk_manager_ids') ? st.id::text, false)
$$;

create or replace function jo.bulk_add_log(p_bulk uuid, p_person text, p_action text, p_detail jsonb default '{}'::jsonb)
returns void language sql volatile set search_path = '' as $$
  insert into jo.bulk_log (bulk_id, person, action, detail) values (p_bulk, p_person, p_action, coalesce(p_detail, '{}'::jsonb));
$$;

-- nama orang yang sedang mengisi (pemilik / kolaborator)
create or replace function jo.bulk_person_name(b jo.bulk_accounts, p_person text) returns text
language plpgsql stable set search_path = '' as $$
declare v text;
begin
  if p_person = 'pemilik' then return b.owner_name; end if;
  select x->>'name' into v from jsonb_array_elements(b.collaborators) x where x->>'id' = p_person;
  return v;
end $$;

-- Autentikasi kode akses. p_write: perlu masa berlaku masih aktif.
create or replace function jo.bulk_auth(p_code text, p_person text, p_write boolean) returns jo.bulk_accounts
language plpgsql volatile set search_path = '' as $$
declare b jo.bulk_accounts; v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION';
  end if;
  select * into b from jo.bulk_accounts where code_hash = jo.sha256(jo.norm_code(p_code));
  if b.id is null or b.status <> 'aktif' then
    raise exception 'Kode akses tidak dikenal atau sudah tidak berlaku. Hubungi Inda untuk kode baru.' using hint = 'ERR_BULK_CODE';
  end if;
  if p_person is not null then
    if b.owner_name is null then
      raise exception 'Data pemilik belum diisi.' using hint = 'ERR_BULK_SETUP';
    end if;
    if jo.bulk_person_name(b, p_person) is null then
      raise exception 'Pilih nama Anda dari daftar.' using hint = 'ERR_BULK_PERSON';
    end if;
  end if;
  if p_write then
    if b.expires_at is not null and now() > b.expires_at then
      raise exception 'Masa pengisian sudah berakhir (%). Hubungi Inda bila perlu.', to_char(b.expires_at at time zone 'Asia/Jakarta', 'DD-MM-YYYY HH24.MI') || ' WIB' using hint = 'ERR_BULK_EXPIRED';
    end if;
    if now() > jo.bulk_deadline() then
      raise exception 'Pendaftaran sudah ditutup.' using hint = 'ERR_CLOSED';
    end if;
  end if;
  return b;
end $$;

-- ---------------------------------------------------------------------
-- Email
-- ---------------------------------------------------------------------
create or replace function jo.bulk_portal_link() returns text
language sql stable set search_path = '' as $$ select jo.site_url() || 'massal.html' $$;

create or replace function jo.bulk_bank_html() returns text
language sql stable set search_path = '' as $$
  select '<table role="presentation" cellpadding="0" cellspacing="0" style="margin:10px 0 14px;font-size:14px;background:#f4f6fa;border-radius:8px"><tr><td style="padding:12px 16px">'
    || 'Bank <b>' || jo.h(jo.setting('bulk_bank')->>'bank') || '</b><br>'
    || 'No. rekening <b style="font-size:17px;letter-spacing:.5px">' || jo.h(jo.setting('bulk_bank')->>'number') || '</b><br>'
    || 'a.n. <b>' || jo.h(jo.setting('bulk_bank')->>'name') || '</b> (' || jo.h(jo.setting('bulk_bank')->>'title') || ')'
    || '</td></tr></table>'
$$;

create or replace function jo.queue_bulk_email(p_bulk uuid, p_kind text, p_extra jsonb default '{}'::jsonb) returns void
language plpgsql volatile set search_path = '' as $$
declare b jo.bulk_accounts; bt jo.bulk_batches; body text; subj text; title text; v_exp text;
begin
  select * into b from jo.bulk_accounts where id = p_bulk;
  if b.owner_email is null then return; end if;
  v_exp := to_char(b.expires_at at time zone 'Asia/Jakarta', 'DD-MM-YYYY, HH24.MI') || ' WIB';
  body := '<p>Halo ' || jo.h(b.owner_name) || ',</p>';
  if p_kind = 'massal_aktif' then
    title := 'Pendaftaran massal aktif';
    subj := 'Pendaftaran massal aktif — ' || jo.bulk_code_label(b);
    body := body || '<p>Lembar pendaftaran massal untuk <b>' || jo.h(b.label) || '</b> (' || jo.h(jo.bulk_code_label(b)) || ') sudah aktif. '
      || 'Isi data atlet dan unggah dokumen di portal. Semua tersimpan otomatis dan bisa dilanjutkan dari perangkat mana pun dengan kode akses yang sama.</p>'
      || '<p><b>Batas pengisian: ' || jo.h(v_exp) || '</b>. Batch pertama minimal ' || coalesce(jo.setting_int('bulk_min'),30) || ' atlet.</p>'
      || jo.email_button(jo.bulk_portal_link(), 'Buka portal pendaftaran massal')
      || '<p style="font-size:13px;color:#5b6b88">Jangan bagikan kode akses selain kepada kolaborator yang Anda daftarkan.</p>';
  elsif p_kind = 'massal_pengingat' then
    title := 'Masa pengisian segera berakhir';
    subj := 'Pengingat: pendaftaran massal berakhir ' || to_char(b.expires_at at time zone 'Asia/Jakarta', 'DD-MM-YYYY');
    body := body || '<p>Masa pengisian pendaftaran massal <b>' || jo.h(b.label) || '</b> berakhir <b>' || jo.h(v_exp) || '</b>. '
      || 'Atlet yang belum dikirim dalam batch setelah waktu itu tidak bisa diubah atau dikirim lagi.</p>'
      || '<p>Saat ini ' || (select count(*) from jo.bulk_rows r where r.bulk_id = b.id) || ' atlet di lembar, '
      || (select count(*) from jo.bulk_rows r where r.bulk_id = b.id and r.batch_id is not null) || ' sudah dikirim.</p>'
      || jo.email_button(jo.bulk_portal_link(), 'Lanjutkan pengisian');
  elsif p_kind = 'massal_batch' then
    select * into bt from jo.bulk_batches where id = (p_extra->>'batch_id')::uuid;
    title := 'Batch diterima';
    subj := 'Batch diterima — ' || bt.code;
    body := body || '<p>Batch <b>' || jo.h(bt.code) || '</b> berisi <b>' || bt.athletes || ' atlet</b> sudah kami terima.</p>'
      || '<p style="font-size:14px;margin:0">Total yang harus ditransfer</p>'
      || '<p style="font-size:24px;font-weight:bold;color:#13284a;margin:2px 0 6px">' || jo.fmt_rp(bt.total) || '</p>'
      || jo.bulk_bank_html()
      || '<p>Tulis <b>' || jo.h(bt.code) || '</b> di berita transfer. Transfer boleh dipecah (maks. 5 kali). '
      || '<b>Selesaikan transfer dan unggah setiap bukti transfer di portal paling lambat '
      || jo.h(to_char(bt.due_at at time zone 'Asia/Jakarta', 'DD-MM-YYYY, HH24.MI')) || ' WIB</b>.</p>'
      || jo.email_button(jo.bulk_portal_link(), 'Unggah bukti transfer')
      || '<p style="font-size:13px;color:#5b6b88">Setelah semua transfer diverifikasi panitia, Athlete Identification Card (AIC) dikirim ke email ini.</p>';
  elsif p_kind = 'massal_perbaikan' then
    title := 'Bukti transfer perlu diperbaiki';
    subj := 'Bukti transfer perlu diperbaiki — ' || coalesce(p_extra->>'batch_code', '');
    body := body || '<p>Bukti transfer ' || jo.fmt_rp(coalesce((p_extra->>'amount')::integer, 0)) || ' untuk <b>' || jo.h(coalesce(p_extra->>'batch_code','')) || '</b> belum bisa kami verifikasi. Catatan panitia:</p>'
      || '<p style="background:#fbf4e1;border-left:4px solid #e4c87d;padding:10px 14px">' || jo.h(coalesce(p_extra->>'note','-')) || '</p>'
      || '<p>Unggah bukti yang benar di portal, atau hubungi Inda lewat WhatsApp.</p>'
      || jo.email_button(jo.bulk_portal_link(), 'Buka portal');
  else
    return;
  end if;
  perform jo.queue_email(null, p_kind, b.owner_email, null, subj, jo.email_layout(title, body, 'id'));
end $$;

-- pengingat hari ke-5 dan pembersihan; dipanggil oleh outbox_claim (setiap menit)
create or replace function jo.bulk_tick() returns void
language plpgsql volatile set search_path = '' as $$
declare r record;
begin
  for r in select id from jo.bulk_accounts
            where status = 'aktif' and owner_email is not null and reminded_at is null
              and expires_at is not null and now() < expires_at and expires_at - now() <= interval '2 days'
            for update skip locked loop
    perform jo.queue_bulk_email(r.id, 'massal_pengingat');
    update jo.bulk_accounts set reminded_at = now() where id = r.id;
  end loop;
  if now() > jo.bulk_deadline() + interval '1 day' then
    delete from jo.bulk_rows where batch_id is null;
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Portal publik
-- ---------------------------------------------------------------------
create or replace function public.public_bulk_info() returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'min', coalesce(jo.setting_int('bulk_min'), 30), 'max', coalesce(jo.setting_int('bulk_max'), 250),
    'days', coalesce(jo.setting_int('bulk_days'), 7), 'wa', jo.setting_text('bulk_wa'), 'bank', jo.setting('bulk_bank'),
    'deadline', jo.bulk_deadline(), 'open', jo.reg_is_open() and now() <= jo.bulk_deadline())
$$;

create or replace function jo.bulk_public_json(b jo.bulk_accounts) returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'code_label', jo.bulk_code_label(b), 'label', b.label, 'status', b.status,
    'opened_at', b.opened_at, 'expires_at', b.expires_at, 'extended_days', b.extended_days,
    'setup', b.owner_name is not null,
    'owner', case when b.owner_name is not null then jsonb_build_object('name', b.owner_name, 'phone', b.owner_phone, 'email', b.owner_email, 'role', b.owner_role) end,
    'collaborators', b.collaborators,
    'people', case when b.owner_name is not null then
        jsonb_build_array(jsonb_build_object('id', 'pemilik', 'name', b.owner_name, 'role', 'Pemilik')) ||
        coalesce((select jsonb_agg(jsonb_build_object('id', x->>'id', 'name', x->>'name', 'role', 'Kolaborator')) from jsonb_array_elements(b.collaborators) x), '[]'::jsonb)
      else '[]'::jsonb end,
    'club', case when b.club_id is not null then (select jsonb_build_object('id', c.id, 'name', c.name, 'kab_kota', c.kab_kota, 'province', c.province, 'country', c.country) from jo.clubs c where c.id = b.club_id)
                 else b.club_new end,
    'locked', (b.expires_at is not null and now() > b.expires_at) or now() > jo.bulk_deadline(),
    'files_open', jo.bulk_files_open(b), 'files_until', jo.bulk_files_until(b),
    'min', jo.bulk_cfg_int(b, 'min'), 'max', jo.bulk_cfg_int(b, 'max'), 'pay_hours', jo.bulk_cfg_int(b, 'pay_hours'))
$$;

-- membuka kode: hari pertama dibuka memulai masa berlaku 7 hari
create or replace function public.public_bulk_open(p_code text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare b jo.bulk_accounts; v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION';
  end if;
  -- kode salah dicatat tanpa exception agar catatannya tidak ikut dibatalkan
  if (select count(*) from jo.rate_events where uid = v_uid and action = 'bulk_fail' and at > now() - interval '15 minutes') >= 10 then
    return jsonb_build_object('ok', false, 'message', 'Terlalu banyak percobaan kode yang salah. Tunggu 15 menit lalu coba lagi.');
  end if;
  select * into b from jo.bulk_accounts where code_hash = jo.sha256(jo.norm_code(p_code));
  if b.id is null or b.status <> 'aktif' then
    insert into jo.rate_events (uid, action) values (v_uid, 'bulk_fail');
    return jsonb_build_object('ok', false, 'message', 'Kode akses tidak dikenal atau sudah tidak berlaku. Hubungi Inda untuk kode baru.');
  end if;
  if b.opened_at is null then
    update jo.bulk_accounts
       set opened_at = now(),
           expires_at = least(now() + make_interval(days => coalesce(jo.setting_int('bulk_days'), 7)), jo.bulk_deadline()),
           updated_at = now()
     where id = b.id returning * into b;
    perform jo.bulk_add_log(b.id, null, 'kode_dibuka', jsonb_build_object('expires_at', b.expires_at));
  end if;
  return jo.bulk_public_json(b) || jsonb_build_object('ok', true);
end $$;

-- data pemilik, klub, dan kolaborator (pertama kali, atau diubah oleh pemilik)
create or replace function public.public_bulk_setup(p_code text, p_person text, p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare b jo.bulk_accounts; v_first boolean; v_col jsonb := '[]'::jsonb; x jsonb; i integer := 0; v_club jo.clubs; v_role text;
begin
  b := jo.bulk_auth(p_code, null, true);
  v_first := b.owner_name is null;
  if not v_first and coalesce(p_person,'') <> 'pemilik' then
    raise exception 'Hanya pemilik yang bisa mengubah data klub dan kolaborator.' using hint = 'ERR_BULK_PERSON';
  end if;
  if length(trim(coalesce(p->>'name',''))) < 3 then raise exception 'Isi nama Anda.' using hint = 'ERR_BULK_SETUP'; end if;
  if length(regexp_replace(coalesce(p->>'phone',''), '[^0-9]', '', 'g')) < 9 then raise exception 'Isi nomor WhatsApp Anda.' using hint = 'ERR_BULK_SETUP'; end if;
  if lower(trim(coalesce(p->>'email',''))) !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'Alamat email belum valid.' using hint = 'ERR_BULK_SETUP'; end if;
  v_role := lower(trim(coalesce(p->>'role','')));
  if v_role not in ('pemilik','admin','pelatih','manajer','lainnya') then raise exception 'Pilih peran Anda di klub.' using hint = 'ERR_BULK_SETUP'; end if;
  for x in select * from jsonb_array_elements(coalesce(p->'collaborators','[]'::jsonb)) loop
    if length(trim(coalesce(x->>'name',''))) = 0 then continue; end if;
    i := i + 1;
    if i > 2 then raise exception 'Maksimal 2 kolaborator.' using hint = 'ERR_BULK_SETUP'; end if;
    if length(trim(x->>'name')) < 3 then raise exception 'Kolaborator %: isi nama lengkap.', i using hint = 'ERR_BULK_SETUP'; end if;
    if length(regexp_replace(coalesce(x->>'phone',''), '[^0-9]', '', 'g')) < 9 then raise exception 'Kolaborator %: isi nomor WhatsApp.', i using hint = 'ERR_BULK_SETUP'; end if;
    v_col := v_col || jsonb_build_object('id', coalesce(nullif(x->>'id',''), 'k' || i), 'name', jo.name_case(x->>'name'), 'phone', trim(x->>'phone'));
  end loop;
  if not exists (select 1 from jo.bulk_batches bt where bt.bulk_id = b.id) then
    if nullif(p->'club'->>'id','') is not null then
      select * into v_club from jo.clubs where id = (p->'club'->>'id')::uuid and merged_into is null;
      if v_club.id is null then raise exception 'Klub tidak ditemukan.' using hint = 'ERR_BULK_SETUP'; end if;
      update jo.bulk_accounts set club_id = v_club.id, club_new = null where id = b.id;
    elsif p->'club'->'new' is not null then
      if length(trim(coalesce(p->'club'->'new'->>'name',''))) < 3 then raise exception 'Isi nama klub.' using hint = 'ERR_BULK_SETUP'; end if;
      if coalesce(p->'club'->'new'->>'country','Indonesia') = 'Indonesia'
         and (coalesce(p->'club'->'new'->>'province','') = '' or coalesce(p->'club'->'new'->>'kab_kota','') = '') then
        raise exception 'Isi provinsi dan kabupaten/kota klub.' using hint = 'ERR_BULK_SETUP';
      end if;
      update jo.bulk_accounts set club_id = null,
        club_new = jsonb_build_object('name', jo.org_case(p->'club'->'new'->>'name'), 'kind', coalesce(nullif(p->'club'->'new'->>'kind',''),'klub'),
          'province', nullif(trim(coalesce(p->'club'->'new'->>'province','')),''), 'kab_kota', nullif(trim(coalesce(p->'club'->'new'->>'kab_kota','')),''),
          'country', coalesce(nullif(trim(coalesce(p->'club'->'new'->>'country','')),''), 'Indonesia'))
       where id = b.id;
    else
      raise exception 'Pilih klub atau tambahkan klub baru.' using hint = 'ERR_BULK_SETUP';
    end if;
  end if;
  update jo.bulk_accounts set owner_name = jo.name_case(p->>'name'), owner_phone = trim(p->>'phone'),
    owner_email = lower(trim(p->>'email')), owner_role = v_role, collaborators = v_col, updated_at = now()
   where id = b.id returning * into b;
  perform jo.bulk_add_log(b.id, b.owner_name, case when v_first then 'data_pemilik' else 'data_pemilik_diubah' end,
    jsonb_build_object('collaborators', (select coalesce(jsonb_agg(c->>'name'), '[]'::jsonb) from jsonb_array_elements(v_col) c)));
  if v_first then perform jo.queue_bulk_email(b.id, 'massal_aktif'); end if;
  return jo.bulk_public_json(b);
end $$;

create or replace function jo.bulk_batches_json(p_bulk uuid) returns jsonb
language sql stable set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object(
      'id', bt.id, 'no', bt.no, 'code', bt.code, 'person', bt.person, 'athletes', bt.athletes, 'total', bt.total,
      'split', bt.split, 'due_at', bt.due_at, 'status', bt.status, 'paid_at', bt.paid_at, 'created_at', bt.created_at,
      'overdue', bt.status = 'menunggu' and now() > bt.due_at,
      'refund_due', bt.refund_due, 'free', bt.status = 'menunggu' and not exists (select 1 from jo.bulk_payments p0 where p0.batch_id = bt.id and p0.status in ('menunggu','cocok')),
      'aic_pending', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.bulk_batch_id = bt.id and a.aic_update_pending),
      'paid_verified', (select coalesce(sum(amount),0) from jo.bulk_payments p where p.batch_id = bt.id and p.status = 'cocok'),
      'paid_pending', (select coalesce(sum(amount),0) from jo.bulk_payments p where p.batch_id = bt.id and p.status = 'menunggu'),
      'payments', (select coalesce(jsonb_agg(jsonb_build_object('id', p.id, 'amount', p.amount, 'transfer_date', p.transfer_date,
            'person', p.person, 'uploaded_at', p.uploaded_at, 'status', p.status, 'note', p.note, 'proof_path', p.proof_path) order by p.id), '[]'::jsonb)
          from jo.bulk_payments p where p.batch_id = bt.id),
      'submissions', (select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'code', s.code, 'token', s.token, 'discipline', s.discipline,
            'status', s.status, 'total', s.total_amount,
            'athletes', (select count(*) from jo.athletes a where a.submission_id = s.id)) order by s.code), '[]'::jsonb)
          from jo.submissions s where s.bulk_batch_id = bt.id)
    ) order by bt.no), '[]'::jsonb)
  from jo.bulk_batches bt where bt.bulk_id = p_bulk
$$;

-- lembar lengkap (p_since null) atau hanya baris yang berubah sejak p_since
create or replace function public.public_bulk_sheet(p_code text, p_person text, p_since timestamptz default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare b jo.bulk_accounts;
begin
  b := jo.bulk_auth(p_code, p_person, false);
  return jsonb_build_object(
    'account', jo.bulk_public_json(b),
    'now', now(),
    'rows', (select coalesce(jsonb_agg(jsonb_build_object('row_no', r.row_no, 'data', jo.bulk_row_data(r), 'has_photo', jo.bulk_row_has_photo(r),
              'batch_id', r.batch_id, 'updated_at', r.updated_at, 'updated_by', r.updated_by) order by r.row_no), '[]'::jsonb)
             from jo.bulk_rows r where r.bulk_id = b.id and (p_since is null or r.updated_at > p_since)),
    'deleted', case when p_since is not null then (select coalesce(jsonb_agg(q.n), '[]'::jsonb) from (
               select (l.detail->>'row_no')::integer n from jo.bulk_log l
                where l.bulk_id = b.id and l.action = 'baris_dihapus' and l.at > p_since and not (l.detail ? 'deleted_rows')
               union all
               select (z)::text::integer from jo.bulk_log l cross join lateral jsonb_array_elements(l.detail->'deleted_rows') z
                where l.bulk_id = b.id and l.at > p_since and l.detail ? 'deleted_rows') q) end,
    'batches', jo.bulk_batches_json(b.id),
    'log', (select coalesce(jsonb_agg(jsonb_build_object('at', l.at, 'person', l.person, 'action', l.action, 'detail', l.detail) order by l.at desc), '[]'::jsonb)
             from (select * from jo.bulk_log l where l.bulk_id = b.id order by l.at desc limit 30) l));
end $$;

create or replace function public.public_bulk_thumb(p_code text, p_person text, p_row integer) returns text
language plpgsql volatile security definer set search_path = '' as $$
declare b jo.bulk_accounts;
begin
  b := jo.bulk_auth(p_code, p_person, false);
  return (select coalesce((select a.photo_thumb from jo.athletes a where a.bulk_row_id = r.id and a.photo_thumb is not null limit 1), r.photo_thumb)
            from jo.bulk_rows r where r.bulk_id = b.id and r.row_no = p_row);
end $$;

-- simpan beberapa baris: [{row_no, data, photo_thumb?, delete?}]
create or replace function public.public_bulk_save(p_code text, p_person text, p_rows jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare b jo.bulk_accounts; v_uid uuid := auth.uid(); x jsonb; v_no integer; v_old jo.bulk_rows; v_name text; k text; v_path text;
        v_max integer; v_saved jsonb := '[]'::jsonb; v_thumb text; v_n integer := 0; v_del integer := 0;
begin
  b := jo.bulk_auth(p_code, p_person, true);
  v_max := jo.bulk_cfg_int(b, 'max');
  v_name := jo.bulk_person_name(b, p_person);
  if jsonb_typeof(p_rows) <> 'array' or jsonb_array_length(p_rows) > 260 then
    raise exception 'Data tidak valid.' using hint = 'ERR_BULK_DATA';
  end if;
  for x in select * from jsonb_array_elements(p_rows) loop
    v_no := (x->>'row_no')::integer;
    if v_no is null or v_no < 1 or v_no > v_max then
      raise exception 'Nomor baris harus 1 sampai %.', v_max using hint = 'ERR_BULK_ROWS';
    end if;
    select * into v_old from jo.bulk_rows where bulk_id = b.id and row_no = v_no for update;
    if v_old.batch_id is not null then
      raise exception 'Baris % sudah dikirim dalam batch dan terkunci. Berkas susulan diunggah lewat tombol dokumen; koreksi data lewat Inda.', v_no using hint = 'ERR_BULK_LOCKED';
    end if;
    if coalesce((x->>'delete')::boolean, false) then
      if v_old.id is not null then
        delete from jo.bulk_rows where id = v_old.id;
        perform jo.bulk_add_log(b.id, v_name, 'baris_dihapus', jsonb_build_object('row_no', v_no, 'name', v_old.data->>'full_name'));
        v_del := v_del + 1;
      end if;
      continue;
    end if;
    if jsonb_typeof(x->'data') <> 'object' or length((x->'data')::text) > 12000 then
      raise exception 'Baris %: data tidak valid.', v_no using hint = 'ERR_BULK_DATA';
    end if;
    for k in select * from jsonb_object_keys(coalesce(x->'data'->'docs','{}'::jsonb)) loop
      v_path := x->'data'->'docs'->k->>'path';
      if k not in ('akte','ktp','ijazah','passport','bpjs','photo') then
        raise exception 'Baris %: jenis dokumen tidak dikenal.', v_no using hint = 'ERR_BULK_DATA';
      end if;
      if coalesce(v_path,'') <> '' and v_path is distinct from (v_old.data->'docs'->k->>'path')
         and split_part(v_path, '/', 1) <> v_uid::text then
        raise exception 'Baris %: berkas unggahan tidak valid. Unggah ulang.', v_no using hint = 'ERR_UPLOAD';
      end if;
    end loop;
    v_thumb := case when x ? 'photo_thumb' then nullif(x->>'photo_thumb','') else v_old.photo_thumb end;
    if v_thumb is not null and (v_thumb !~ '^data:image/jpeg;base64,[A-Za-z0-9+/=]+$' or length(v_thumb) > 150000) then
      raise exception 'Baris %: pas foto tidak terbaca. Unggah ulang.', v_no using hint = 'ERR_ATHLETE_PHOTO';
    end if;
    if v_old.id is null then
      if (select count(*) from jo.bulk_rows where bulk_id = b.id) >= v_max then
        raise exception 'Maksimal % atlet per kode akses.', v_max using hint = 'ERR_BULK_ROWS';
      end if;
      insert into jo.bulk_rows (bulk_id, row_no, data, photo_thumb, updated_by) values (b.id, v_no, x->'data', v_thumb, v_name);
    else
      update jo.bulk_rows set data = x->'data', photo_thumb = v_thumb, updated_at = now(), updated_by = v_name where id = v_old.id;
    end if;
    v_n := v_n + 1;
    v_saved := v_saved || to_jsonb(v_no);
  end loop;
  if v_n > 0 then
    if not exists (select 1 from jo.bulk_log where bulk_id = b.id and person = v_name and action = 'lembar_diubah' and at > now() - interval '10 minutes') then
      perform jo.bulk_add_log(b.id, v_name, 'lembar_diubah', jsonb_build_object('rows', v_n));
    end if;
  end if;
  update jo.bulk_accounts set updated_at = now() where id = b.id;
  return jsonb_build_object('ok', true, 'saved', v_saved, 'deleted', v_del, 'at', now(), 'by', v_name);
end $$;

-- ---------------------------------------------------------------------
-- Kirim batch: rakit payload per disiplin lalu daftarkan lewat public_register
-- ---------------------------------------------------------------------
create or replace function jo.bulk_payload(b jo.bulk_accounts, p_batch uuid, p_disc text) returns jsonb
language plpgsql stable set search_path = '' as $$
declare r jo.bulk_rows; d jsonb; v_cat jo.categories; v_pcat jo.categories; v_ath jsonb := '[]'::jsonb; v_ent jsonb := '[]'::jsonb;
        v_teams jsonb := '{}'::jsonb; v_key text; v_mus jsonb; i integer; v_member jsonb; v_tkey text; v_level text; v_partner jo.bulk_rows;
        v_docs jsonb;
begin
  for r in select * from jo.bulk_rows where bulk_id = b.id and batch_id = p_batch and data->>'discipline' = p_disc order by row_no loop
    d := r.data;
    v_cat := null; v_pcat := null;
    v_key := 'r' || r.row_no;
    v_docs := jsonb_build_object(
      'akte_path', d->'docs'->'akte'->>'path', 'ktp_path', d->'docs'->'ktp'->>'path', 'ijazah_path', d->'docs'->'ijazah'->>'path',
      'passport_path', d->'docs'->'passport'->>'path', 'bpjs_path', d->'docs'->'bpjs'->>'path', 'photo_path', d->'docs'->'photo'->>'path',
      'photo_thumb', r.photo_thumb);
    if coalesce((d->>'team_only')::boolean, false) then
      v_level := d->>'team_level';
      v_tkey := coalesce(v_level,'') || '|' || lower(trim(coalesce(d->>'team_name','')));
      v_member := v_docs || jsonb_build_object('kind', 'tim', 'full_name', d->>'full_name', 'birth_date', d->>'birth_date',
        'nationality', coalesce(d->>'nationality','WNI'), 'country', d->>'country',
        'guardian', jsonb_build_object('name', d->>'g_name', 'relation', d->>'g_relation', 'phone', d->>'g_phone', 'email', d->>'g_email'));
      v_teams := jsonb_set(v_teams, array[v_tkey], coalesce(v_teams->v_tkey, jsonb_build_object('level', v_level, 'name', d->>'team_name', 'members', '[]'::jsonb)));
      v_teams := jsonb_set(v_teams, array[v_tkey, 'members'], (v_teams->v_tkey->'members') || v_member);
      continue;
    end if;
    v_ath := v_ath || (v_docs || jsonb_build_object('key', v_key, 'full_name', d->>'full_name', 'gender', d->>'gender', 'birth_date', d->>'birth_date',
      'nationality', coalesce(d->>'nationality','WNI'), 'country', d->>'country', 'province', d->>'province', 'kab_kota', d->>'kab_kota',
      'guardian', jsonb_build_object('name', d->>'g_name', 'relation', d->>'g_relation', 'phone', d->>'g_phone', 'email', d->>'g_email')));
    if nullif(d->>'category_id','') is not null then
      select * into v_cat from jo.categories where id = (d->>'category_id')::integer;
      v_mus := '{}'::jsonb;
      if p_disc = 'RG' and v_cat.id is not null then
        for i in 1 .. coalesce(array_length(v_cat.apparatus, 1), 0) loop
          v_mus := v_mus || jsonb_build_object(v_cat.apparatus[i], coalesce(d->'music'->>(i - 1), ''));
        end loop;
      end if;
      if v_cat.entry_type = 'pair' then
        if nullif(d->>'pair_row','') is null then
          raise exception 'Baris %: isi nomor baris pasangan untuk %.', r.row_no, v_cat.name_id using hint = 'ERR_PAIR';
        end if;
        if r.row_no < (d->>'pair_row')::integer then
          v_ent := v_ent || jsonb_build_object('category_id', v_cat.id, 'athletes', jsonb_build_array(v_key, 'r' || (d->>'pair_row')), 'music', v_mus);
        end if;
      else
        v_ent := v_ent || jsonb_build_object('category_id', v_cat.id, 'athletes', jsonb_build_array(v_key), 'music', v_mus);
      end if;
    end if;
    if nullif(d->>'pair_category_id','') is not null then
      select * into v_pcat from jo.categories where id = (d->>'pair_category_id')::integer;
      if nullif(d->>'pair_row','') is null then
        raise exception 'Baris %: isi nomor baris pasangan untuk %.', r.row_no, coalesce(v_pcat.name_id, 'kategori pasangan') using hint = 'ERR_PAIR';
      end if;
      select * into v_partner from jo.bulk_rows where bulk_id = b.id and row_no = (d->>'pair_row')::integer;
      if v_partner.id is null or v_partner.batch_id is distinct from p_batch
         or v_partner.data->>'pair_row' is distinct from r.row_no::text
         or v_partner.data->>'pair_category_id' is distinct from d->>'pair_category_id' then
        raise exception 'Baris %: pasangan di baris % harus memilih kategori pasangan yang sama, menunjuk balik ke baris %, dan dikirim di batch yang sama.',
          r.row_no, d->>'pair_row', r.row_no using hint = 'ERR_PAIR';
      end if;
      if r.row_no < (d->>'pair_row')::integer then
        v_ent := v_ent || jsonb_build_object('category_id', v_pcat.id, 'athletes', jsonb_build_array(v_key, 'r' || (d->>'pair_row')), 'music', '{}'::jsonb);
      end if;
    end if;
    if length(trim(coalesce(d->>'team_name',''))) > 0 and v_cat.id is not null then
      v_level := v_cat.level;
      v_tkey := coalesce(v_level,'') || '|' || lower(trim(d->>'team_name'));
      v_teams := jsonb_set(v_teams, array[v_tkey], coalesce(v_teams->v_tkey, jsonb_build_object('level', v_level, 'name', d->>'team_name', 'members', '[]'::jsonb)));
      v_teams := jsonb_set(v_teams, array[v_tkey, 'members'], (v_teams->v_tkey->'members') || jsonb_build_object('kind', 'form', 'key', v_key));
    end if;
  end loop;

  return jsonb_build_object(
    'discipline', p_disc, 'registrant_type', 'klub', 'lang', 'id',
    'contact', jsonb_build_object('name', b.owner_name, 'email', b.owner_email, 'phone', b.owner_phone, 'role', b.owner_role),
    'club', case when b.club_id is not null then jsonb_build_object('id', b.club_id) else jsonb_build_object('new', b.club_new) end,
    'consents', jsonb_build_object('waiver', true, 'insurance', true, 'data', true, 'rules', true, 'guardian', true, 'bulk', true),
    'athletes', v_ath, 'entries', v_ent,
    'teams', (select coalesce(jsonb_agg(value), '[]'::jsonb) from jsonb_each(v_teams)));
end $$;

create or replace function public.public_bulk_submit(p_code text, p_person text, p_rows integer[], p_split jsonb, p_confirm text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare b jo.bulk_accounts; v_name text; v_no integer; v_batch jo.bulk_batches; v_disc text; v_res jsonb; v_sub jo.submissions;
        v_total integer := 0; v_n integer; v_min integer; v_amounts jsonb; v_sum integer;
        v_msg text; v_hint text; v_codes jsonb := '[]'::jsonb; v_m text[]; v_row text;
begin
  b := jo.bulk_auth(p_code, p_person, true);
  v_min := jo.bulk_cfg_int(b, 'min');
  v_name := jo.bulk_person_name(b, p_person);
  if coalesce(p_confirm,'') <> 'SAYA SETUJU' then
    raise exception 'Centang pernyataan transfer sebelum mengirim.' using hint = 'ERR_CONSENT';
  end if;
  if not jo.reg_is_open() then
    raise exception 'Pendaftaran sedang ditutup.' using hint = 'ERR_CLOSED';
  end if;
  p_rows := (select array_agg(distinct x order by x) from unnest(coalesce(p_rows, '{}')) x);
  v_n := coalesce(array_length(p_rows, 1), 0);
  if v_n = 0 then raise exception 'Pilih atlet yang akan dikirim.' using hint = 'ERR_BULK_ROWS'; end if;
  if not exists (select 1 from jo.bulk_batches where bulk_id = b.id and status <> 'dibatalkan') and v_n < v_min then
    raise exception 'Batch pertama minimal % atlet (dipilih %).', v_min, v_n using hint = 'ERR_BULK_MIN';
  end if;
  if (select count(*) from jo.bulk_rows where bulk_id = b.id and row_no = any(p_rows) and batch_id is null) <> v_n then
    raise exception 'Sebagian baris yang dipilih tidak ada atau sudah dikirim. Muat ulang lembar.' using hint = 'ERR_BULK_ROWS';
  end if;
  if exists (select 1 from jo.bulk_rows where bulk_id = b.id and row_no = any(p_rows) and coalesce(data->>'discipline','') = '') then
    raise exception 'Setiap atlet harus memilih disiplin.' using hint = 'ERR_BULK_ROWS';
  end if;

  perform pg_advisory_xact_lock(4242031);
  insert into jo.bulk_batches (bulk_id, no, code, person, due_at)
  values (b.id, coalesce((select max(no) from jo.bulk_batches where bulk_id = b.id), 0) + 1,
          jo.bulk_code_label(b) || '-B' || (coalesce((select max(no) from jo.bulk_batches where bulk_id = b.id), 0) + 1),
          v_name, now() + make_interval(hours => jo.bulk_cfg_int(b, 'pay_hours')))
  returning * into v_batch;
  update jo.bulk_rows set batch_id = v_batch.id where bulk_id = b.id and row_no = any(p_rows);

  perform set_config('jo.bulk', v_batch.id::text, true);
  for v_disc in select distinct data->>'discipline' from jo.bulk_rows where batch_id = v_batch.id order by 1 loop
    begin
      v_res := public.public_register(jo.bulk_payload(b, v_batch.id, v_disc));
    exception when others then
      get stacked diagnostics v_msg = message_text, v_hint = pg_exception_hint;
      v_m := regexp_match(v_msg, 'Atlet (\d+)');
      if v_m is not null then
        select lpad(r.row_no::text, 3, '0') into v_row from jo.bulk_rows r
         where r.batch_id = v_batch.id and r.data->>'discipline' = v_disc and not coalesce((r.data->>'team_only')::boolean, false)
         order by r.row_no offset (v_m[1]::integer - 1) limit 1;
        if v_row is not null then v_msg := regexp_replace(v_msg, 'Atlet \d+', 'Baris ' || v_row); end if;
      end if;
      raise exception '% %', (select name_id from jo.disciplines where code = v_disc) || ':', v_msg using hint = coalesce(v_hint, 'ERR_BULK_SUBMIT');
    end;
    select * into v_sub from jo.submissions where code = v_res->>'code';
    update jo.submissions set bulk_batch_id = v_batch.id where id = v_sub.id;
    if b.club_id is null and v_sub.club_id is not null then
      update jo.bulk_accounts set club_id = v_sub.club_id, club_new = null where id = b.id returning * into b;
    end if;
    v_total := v_total + v_sub.total_amount;
    v_codes := v_codes || to_jsonb(v_sub.code);
  end loop;
  perform set_config('jo.bulk', '', true);
  perform jo.bulk_link_rows(v_batch.id);

  v_amounts := coalesce(p_split->'amounts', jsonb_build_array(v_total));
  if jsonb_typeof(v_amounts) <> 'array' or jsonb_array_length(v_amounts) < 1 or jsonb_array_length(v_amounts) > 5 then
    raise exception 'Transfer boleh dipecah menjadi 1 sampai 5 kali.' using hint = 'ERR_BULK_SPLIT';
  end if;
  select sum((x)::text::integer) into v_sum from jsonb_array_elements(v_amounts) x;
  if exists (select 1 from jsonb_array_elements(v_amounts) x where (x)::text::integer <= 0) or v_sum <> v_total then
    raise exception 'Jumlah rencana transfer (%) harus sama dengan total tagihan (%).', jo.fmt_rp(coalesce(v_sum,0)), jo.fmt_rp(v_total) using hint = 'ERR_BULK_SPLIT';
  end if;
  update jo.bulk_batches set athletes = v_n, total = v_total,
    split = jsonb_build_object('mode', coalesce(p_split->>'mode', 'penuh'), 'amounts', v_amounts)
   where id = v_batch.id returning * into v_batch;

  perform jo.bulk_add_log(b.id, v_name, 'batch_dikirim', jsonb_build_object('code', v_batch.code, 'athletes', v_n, 'total', v_total, 'submissions', v_codes));
  perform jo.log(null, 'massal_batch_dikirim', 'bulk', b.id::text, jsonb_build_object('code', v_batch.code, 'club', b.label, 'athletes', v_n, 'total', v_total, 'person', v_name));
  perform jo.queue_bulk_email(b.id, 'massal_batch', jsonb_build_object('batch_id', v_batch.id));
  return jsonb_build_object('batch', (select x from jsonb_array_elements(jo.bulk_batches_json(b.id)) x where x->>'id' = v_batch.id::text));
end $$;

create or replace function public.public_bulk_pay(p_code text, p_person text, p_batch uuid, p_amount integer, p_date date, p_path text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare b jo.bulk_accounts; v_name text; bt jo.bulk_batches; v_uid uuid := auth.uid();
begin
  b := jo.bulk_auth(p_code, p_person, false);
  v_name := jo.bulk_person_name(b, p_person);
  select * into bt from jo.bulk_batches where id = p_batch and bulk_id = b.id;
  if bt.id is null then raise exception 'Batch tidak ditemukan.' using hint = 'ERR_BULK_BATCH'; end if;
  if bt.status <> 'menunggu' then raise exception 'Batch ini sudah %.', case when bt.status = 'lunas' then 'lunas' else 'dibatalkan' end using hint = 'ERR_BULK_BATCH'; end if;
  if coalesce(p_amount, 0) <= 0 then raise exception 'Isi nominal transfer.' using hint = 'ERR_BULK_PAY'; end if;
  if p_date is null or p_date > (now() at time zone 'Asia/Jakarta')::date or p_date < (bt.created_at at time zone 'Asia/Jakarta')::date - 1 then
    raise exception 'Tanggal transfer tidak valid.' using hint = 'ERR_BULK_PAY';
  end if;
  if coalesce(p_path,'') = '' or split_part(p_path, '/', 1) <> v_uid::text then
    raise exception 'Unggah bukti transfer.' using hint = 'ERR_UPLOAD';
  end if;
  if (select count(*) from jo.bulk_payments where batch_id = bt.id and status <> 'tidak_cocok') >= 5 then
    raise exception 'Maksimal 5 transfer per batch. Hubungi Inda.' using hint = 'ERR_BULK_PAY';
  end if;
  insert into jo.bulk_payments (batch_id, amount, transfer_date, proof_path, person) values (bt.id, p_amount, p_date, p_path, v_name);
  perform jo.bulk_add_log(b.id, v_name, 'bukti_transfer', jsonb_build_object('code', bt.code, 'amount', p_amount, 'date', p_date));
  perform jo.log(null, 'massal_bukti_transfer', 'bulk', b.id::text, jsonb_build_object('code', bt.code, 'club', b.label, 'amount', p_amount, 'person', v_name));
  return jsonb_build_object('batches', jo.bulk_batches_json(b.id));
end $$;

-- ---------------------------------------------------------------------
-- Konsol
-- ---------------------------------------------------------------------
create or replace function jo.bulk_console_row(b jo.bulk_accounts) returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'id', b.id, 'code_label', jo.bulk_code_label(b), 'label', b.label, 'status', b.status, 'code_hint', b.code_hint,
    'req_name', b.req_name, 'req_phone', b.req_phone, 'note', b.note,
    'created_at', b.created_at, 'created_by', (select name from jo.staff where id = b.created_by),
    'opened_at', b.opened_at, 'expires_at', b.expires_at, 'extended_days', b.extended_days,
    'extended_by', (select name from jo.staff where id = b.extended_by),
    'locked', (b.expires_at is not null and now() > b.expires_at),
    'owner_name', b.owner_name, 'owner_phone', b.owner_phone, 'owner_email', b.owner_email, 'collaborators', b.collaborators,
    'club', coalesce((select c.name from jo.clubs c where c.id = b.club_id), b.club_new->>'name'),
    'rows', (select count(*) from jo.bulk_rows r where r.bulk_id = b.id),
    'rows_sent', (select count(*) from jo.bulk_rows r where r.bulk_id = b.id and r.batch_id is not null),
    'batches', (select count(*) from jo.bulk_batches bt where bt.bulk_id = b.id and bt.status <> 'dibatalkan'),
    'billed', (select coalesce(sum(total),0) from jo.bulk_batches bt where bt.bulk_id = b.id and bt.status <> 'dibatalkan'),
    'paid', (select coalesce(sum(p.amount),0) from jo.bulk_payments p join jo.bulk_batches bt on bt.id = p.batch_id where bt.bulk_id = b.id and p.status = 'cocok' and bt.status <> 'dibatalkan'),
    'to_verify', (select count(*) from jo.bulk_payments p join jo.bulk_batches bt on bt.id = p.batch_id where bt.bulk_id = b.id and p.status = 'menunggu'),
    'overdue', (select count(*) from jo.bulk_batches bt where bt.bulk_id = b.id and bt.status = 'menunggu' and now() > bt.due_at),
    'last_activity', (select max(at) from jo.bulk_log l where l.bulk_id = b.id),
    'completed_at', b.completed_at, 'completed_by', (select name from jo.staff where id = b.completed_by), 'completed_note', b.completed_note,
    'unpaid_batches', (select count(*) from jo.bulk_batches bt where bt.bulk_id = b.id and bt.status = 'menunggu'),
    'docs_pending', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id
                      join jo.bulk_batches bt on bt.id = s.bulk_batch_id
                     where bt.bulk_id = b.id and s.status <> 'dibatalkan' and a.doc_status = 'menunggu'),
    'docs_incomplete', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id
                      join jo.bulk_batches bt on bt.id = s.bulk_batch_id
                     where bt.bulk_id = b.id and s.status <> 'dibatalkan' and cardinality(jo.athlete_docs_missing(a)) > 0),
    'over_quota', jo.club_over_quota(b.club_id),
    'files_until', b.files_until, 'files_open', jo.bulk_files_open(b), 'files_open_until', jo.bulk_files_until(b),
    'event_start', jo.bulk_event_start(), 'deadline', jo.bulk_deadline(),
    'settings', b.settings, 'cfg', jsonb_build_object('min', jo.bulk_cfg_int(b, 'min'), 'max', jo.bulk_cfg_int(b, 'max'), 'pay_hours', jo.bulk_cfg_int(b, 'pay_hours')),
    'owner_role', b.owner_role)
$$;

create or replace function public.console_bulk_list() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return jsonb_build_object('manager', jo.bulk_is_manager(st), 'wa', jo.setting_text('bulk_wa'),
    'items', (select coalesce(jsonb_agg(jo.bulk_console_row(b) order by b.created_at desc), '[]'::jsonb) from jo.bulk_accounts b));
end $$;

create or replace function public.console_bulk_summary() returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return jsonb_build_object(
    'active', (select count(*) from jo.bulk_accounts where status = 'aktif' and (expires_at is null or now() <= expires_at)),
    'to_verify', (select count(*) from jo.bulk_payments where status = 'menunggu'),
    'overdue', (select count(*) from jo.bulk_batches where status = 'menunggu' and now() > due_at));
end $$;

create or replace function public.console_bulk(p_id uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; b jo.bulk_accounts;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into b from jo.bulk_accounts where id = p_id;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  return jo.bulk_console_row(b) || jsonb_build_object(
    'manager', jo.bulk_is_manager(st),
    'admin', st.role in ('owner','superadmin'),
    'sheet', (select coalesce(jsonb_agg(jsonb_build_object('row_no', r.row_no, 'data', jo.bulk_row_data(r), 'has_photo', jo.bulk_row_has_photo(r),
              'batch', (select code from jo.bulk_batches bt where bt.id = r.batch_id), 'updated_at', r.updated_at, 'updated_by', r.updated_by) order by r.row_no), '[]'::jsonb)
              from jo.bulk_rows r where r.bulk_id = b.id),
    'batch_list', jo.bulk_batches_json(b.id),
    'actions', jo.bulk_actions_json(b.id),
    'log', (select coalesce(jsonb_agg(jsonb_build_object('at', l.at, 'person', l.person, 'action', l.action, 'detail', l.detail) order by l.at desc), '[]'::jsonb)
             from (select * from jo.bulk_log l where l.bulk_id = b.id order by l.at desc limit 200) l));
end $$;

create or replace function jo.bulk_new_code() returns text
language sql volatile set search_path = '' as $$
  select 'MS-' || jo.rand_code(4) || '-' || jo.rand_code(4) || '-' || jo.rand_code(4)
$$;

create or replace function public.console_bulk_create(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_code text := jo.bulk_new_code(); b jo.bulk_accounts;
begin
  st := jo.bulk_manager();
  if length(trim(coalesce(p->>'label',''))) < 3 then raise exception 'Isi nama klub.'; end if;
  insert into jo.bulk_accounts (seq, code_hash, code_hint, label, req_name, req_phone, note, created_by)
  values (nextval('jo.bulk_seq'), jo.sha256(jo.norm_code(v_code)), right(v_code, 4), jo.org_case(p->>'label'),
          nullif(jo.name_case(coalesce(p->>'req_name','')),''), nullif(trim(coalesce(p->>'req_phone','')),''), nullif(trim(coalesce(p->>'note','')),''), st.id)
  returning * into b;
  perform jo.bulk_add_log(b.id, st.name, 'kode_dibuat', '{}'::jsonb);
  perform jo.log(st.id, 'massal_kode_dibuat', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label));
  return jsonb_build_object('item', jo.bulk_console_row(b), 'code', v_code);
end $$;

create or replace function public.console_bulk_new_code(p_id uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_code text := jo.bulk_new_code(); b jo.bulk_accounts;
begin
  st := jo.bulk_manager();
  update jo.bulk_accounts set code_hash = jo.sha256(jo.norm_code(v_code)), code_hint = right(v_code, 4), status = 'aktif', updated_at = now()
   where id = p_id returning * into b;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  perform jo.bulk_add_log(b.id, st.name, 'kode_diganti', '{}'::jsonb);
  perform jo.log(st.id, 'massal_kode_diganti', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label));
  return jsonb_build_object('item', jo.bulk_console_row(b), 'code', v_code);
end $$;

create or replace function public.console_bulk_revoke(p_id uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; b jo.bulk_accounts;
begin
  st := jo.bulk_manager();
  update jo.bulk_accounts set status = 'dicabut', updated_at = now() where id = p_id returning * into b;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  perform jo.bulk_add_log(b.id, st.name, 'kode_dicabut', '{}'::jsonb);
  perform jo.log(st.id, 'massal_kode_dicabut', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label));
  return jo.bulk_console_row(b);
end $$;

-- hapus kode massal beserta lembar, batch, transfer, dan riwayatnya (mis. data uji).
-- Ditolak bila sudah ada pendaftaran dari batch kode ini: hapus dulu pendaftarannya di menu Pendaftaran.
create or replace function public.console_bulk_delete(p_id uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; b jo.bulk_accounts; v_files jsonb; v_subs text;
begin
  st := jo.bulk_manager();
  if length(trim(coalesce(p_reason,''))) < 3 then raise exception 'Tulis alasan penghapusan (masuk Log).'; end if;
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  select string_agg(s.code, ', ' order by s.code) into v_subs
    from jo.submissions s join jo.bulk_batches bt on bt.id = s.bulk_batch_id where bt.bulk_id = b.id;
  if v_subs is not null then
    raise exception 'Kode ini sudah punya pendaftaran (%). Hapus dulu pendaftaran tersebut di menu Pendaftaran, lalu hapus kode ini.', v_subs;
  end if;
  select coalesce(jsonb_agg(f), '[]'::jsonb) into v_files from (
    select jsonb_build_object('bucket', 'dokumen', 'path', d.value->>'path') f
      from jo.bulk_rows r, jsonb_each(coalesce(r.data->'docs', '{}'::jsonb)) d
     where r.bulk_id = b.id and coalesce(d.value->>'path', '') <> ''
    union all
    select jsonb_build_object('bucket', 'bukti', 'path', p.proof_path)
      from jo.bulk_payments p join jo.bulk_batches bt on bt.id = p.batch_id where bt.bulk_id = b.id
  ) x;
  delete from jo.bulk_accounts where id = b.id;
  perform jo.log(st.id, 'massal_dihapus', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label,
    'owner', b.owner_name, 'files', jsonb_array_length(v_files), 'reason', trim(p_reason)));
  return jsonb_build_object('ok', true, 'files', v_files);
end $$;

-- perpanjangan masa pengisian: satu kali, 1–3 hari, tidak melewati batas pendaftaran
create or replace function public.console_bulk_extend(p_id uuid, p_days integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; b jo.bulk_accounts;
begin
  st := jo.bulk_admin();
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  if b.opened_at is null then raise exception 'Kode belum pernah dibuka klub; masa berlaku belum dimulai.'; end if;
  if p_days not between 1 and 30 then raise exception 'Perpanjangan 1 sampai 30 hari.'; end if;
  if b.expires_at >= jo.bulk_deadline() then raise exception 'Masa berlaku sudah sampai batas akhir pendaftaran.'; end if;
  update jo.bulk_accounts
     set expires_at = least(greatest(expires_at, now()) + make_interval(days => p_days), jo.bulk_deadline()),
         extended_days = coalesce(extended_days, 0) + p_days, extended_by = st.id, extended_at = now(), reminded_at = null, updated_at = now()
   where id = b.id returning * into b;
  perform jo.bulk_add_log(b.id, st.name, 'diperpanjang', jsonb_build_object('days', p_days, 'expires_at', b.expires_at));
  perform jo.log(st.id, 'massal_diperpanjang', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label, 'days', p_days));
  return jo.bulk_console_row(b);
end $$;

-- tambahan waktu bayar untuk satu batch (bila transfer terhambat limit rekening)
create or replace function public.console_bulk_due(p_batch uuid, p_hours integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; bt jo.bulk_batches;
begin
  st := jo.bulk_admin();
  if p_hours not between 1 and 336 then raise exception 'Tambahan waktu 1 sampai 336 jam.'; end if;
  update jo.bulk_batches set due_at = greatest(due_at, now()) + make_interval(hours => p_hours)
   where id = p_batch and status = 'menunggu' returning * into bt;
  if bt.id is null then raise exception 'Batch tidak ditemukan atau sudah selesai.'; end if;
  perform jo.bulk_add_log(bt.bulk_id, st.name, 'batas_bayar_diperpanjang', jsonb_build_object('code', bt.code, 'hours', p_hours, 'due_at', bt.due_at));
  perform jo.log(st.id, 'massal_batas_bayar', 'bulk', bt.bulk_id::text, jsonb_build_object('code', bt.code, 'hours', p_hours));
  return public.console_bulk(bt.bulk_id);
end $$;

-- verifikasi satu bukti transfer; batch lunas otomatis bila total terverifikasi >= tagihan
create or replace function public.console_bulk_verify(p_payment bigint, p_ok boolean, p_note text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; p jo.bulk_payments; bt jo.bulk_batches; v_paid integer; s jo.submissions;
begin
  st := jo.bulk_manager();
  select * into p from jo.bulk_payments where id = p_payment for update;
  if p.id is null then raise exception 'Bukti transfer tidak ditemukan.'; end if;
  select * into bt from jo.bulk_batches where id = p.batch_id for update;
  if bt.status = 'lunas' then raise exception 'Batch ini sudah lunas.'; end if;
  if not p_ok and length(trim(coalesce(p_note,''))) < 5 then
    raise exception 'Tulis alasan yang jelas (dikirim ke klub).';
  end if;
  update jo.bulk_payments set status = case when p_ok then 'cocok' else 'tidak_cocok' end, note = nullif(trim(coalesce(p_note,'')),''),
    verified_by = st.id, verified_at = now() where id = p.id;
  perform jo.bulk_add_log(bt.bulk_id, st.name, case when p_ok then 'transfer_cocok' else 'transfer_tidak_cocok' end,
    jsonb_build_object('code', bt.code, 'amount', p.amount, 'note', p_note));
  perform jo.log(st.id, case when p_ok then 'massal_transfer_cocok' else 'massal_transfer_tidak_cocok' end, 'bulk', bt.bulk_id::text,
    jsonb_build_object('code', bt.code, 'amount', p.amount, 'note', p_note));
  if not p_ok then
    perform jo.queue_bulk_email(bt.bulk_id, 'massal_perbaikan', jsonb_build_object('batch_code', bt.code, 'amount', p.amount, 'note', p_note));
  end if;
  select coalesce(sum(amount),0) into v_paid from jo.bulk_payments where batch_id = bt.id and status = 'cocok';
  if v_paid >= bt.total then
    update jo.bulk_batches set status = 'lunas', paid_at = now(), verified_by = st.id where id = bt.id;
    for s in select * from jo.submissions where bulk_batch_id = bt.id and status <> 'dibatalkan' loop
      update jo.submissions set status = 'lunas', paid_amount = s.total_amount, paid_at = now(), verified_by = st.id, verified_at = now(),
        verify_note = 'Pendaftaran massal ' || bt.code
       where id = s.id;
      perform jo.log(st.id, 'pembayaran_lunas', 'submission', s.id::text,
        jsonb_build_object('code', s.code, 'amount', s.total_amount, 'note', 'Pendaftaran massal ' || bt.code, 'mutation_match', false));
      perform jo.queue_paid_email(s.id);
    end loop;
    perform jo.bulk_add_log(bt.bulk_id, st.name, 'batch_lunas', jsonb_build_object('code', bt.code, 'paid', v_paid, 'total', bt.total));
  end if;
  return public.console_bulk(bt.bulk_id);
end $$;


-- Verifikator menandai pendaftaran massal selesai / belum selesai (label saja; kode, pembayaran, dan dokumen tetap berjalan).
create or replace function public.console_bulk_complete(p_id uuid, p_done boolean, p_note text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; b jo.bulk_accounts;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  update jo.bulk_accounts
     set completed_at = case when p_done then now() end,
         completed_by = case when p_done then st.id end,
         completed_note = case when p_done then nullif(btrim(coalesce(p_note, '')), '') end,
         updated_at = now()
   where id = p_id returning * into b;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  perform jo.bulk_add_log(b.id, st.name, case when p_done then 'ditandai_selesai' else 'tanda_selesai_dibatalkan' end,
                          case when nullif(btrim(coalesce(p_note, '')), '') is not null then jsonb_build_object('note', btrim(p_note)) else '{}'::jsonb end);
  perform jo.log(st.id, case when p_done then 'massal_ditandai_selesai' else 'massal_tanda_selesai_dibatalkan' end, 'bulk', b.id::text,
                 jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label, 'note', p_note));
  return jo.bulk_console_row(b);
end $$;
revoke all on function public.console_bulk_complete(uuid, boolean, text) from public, anon;
grant execute on function public.console_bulk_complete(uuid, boolean, text) to authenticated;
-- =====================================================================
--  Berkas atlet oleh panitia (7 Nov 2026)
--  Owner, superadmin, dan admin (disiplinnya) bisa mengganti, menambah,
--  atau menghapus dokumen dan pas foto atlet, dengan alasan wajib.
--  Berkas lama tidak dihapus: tersimpan di riwayat (jo.athlete_file_log).
--  Status dokumen tidak berubah.
--  Bila pas foto (atau ada/tidaknya BPJS) atlet yang sudah lunas berubah,
--  AIC ditandai "Diterbitkan ulang" dan menunggu dikirim ulang. Kode QR
--  (ticket_code) tidak pernah berubah, jadi AIC lama tetap terbaca.
--  Pengiriman ulang manual: per pendaftaran (console_resend_email 'lunas')
--  atau per batch massal (console_bulk_resend_aic, satu email gabungan).
-- =====================================================================

alter table jo.athletes add column if not exists aic_reissued_at timestamptz;
alter table jo.athletes add column if not exists aic_update_pending boolean not null default false;

create table if not exists jo.athlete_file_log (
  id          bigserial primary key,
  athlete_id  uuid not null references jo.athletes(id) on delete cascade,
  slot        text not null check (slot in ('akte','ktp','ijazah','passport','bpjs','photo')),
  action      text not null check (action in ('ganti','tambah','hapus')),
  old_path    text,
  new_path    text,
  reason      text not null,
  staff_id    uuid references jo.staff(id) on delete set null,
  at          timestamptz not null default now()
);
create index if not exists athlete_file_log_athlete on jo.athlete_file_log (athlete_id, at desc);
alter table jo.athlete_file_log enable row level security;

create or replace function jo.file_slot_label(p_slot text) returns text
language sql immutable set search_path = '' as $$
  select case p_slot when 'akte' then 'Akte Kelahiran' when 'ktp' then 'KTP' when 'ijazah' then 'Ijazah'
    when 'passport' then 'Paspor' when 'bpjs' then 'BPJS Ketenagakerjaan' when 'photo' then 'Pas foto' else p_slot end
$$;

-- berkas dan riwayat satu atlet (untuk panel Berkas di konsol)
create or replace function public.console_athlete_files(p_athlete uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; a jo.athletes; s jo.submissions;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into a from jo.athletes where id = p_athlete;
  if a.id is null then raise exception 'Atlet tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = a.submission_id;
  perform jo.check_discipline(st, s.discipline);
  return jsonb_build_object(
    'id', a.id, 'athlete_no', a.athlete_no, 'full_name', a.full_name, 'nationality', a.nationality,
    'submission_id', s.id, 'submission_code', s.code, 'submission_status', s.status, 'bulk_batch_id', s.bulk_batch_id,
    'has_aic', s.status = 'lunas' and a.ticket_code is not null,
    'aic_reissued_at', a.aic_reissued_at, 'aic_update_pending', a.aic_update_pending,
    'photo_thumb', a.photo_thumb, 'id_doc_path', a.id_doc_path,
    'files', jsonb_build_object('akte', a.akte_path, 'ktp', a.ktp_path, 'ijazah', a.ijazah_path,
                                'passport', a.passport_path, 'bpjs', a.bpjs_path, 'photo', a.photo_path),
    'history', (select coalesce(jsonb_agg(jsonb_build_object('id', l.id, 'slot', l.slot, 'label', jo.file_slot_label(l.slot),
          'action', l.action, 'old_path', l.old_path, 'new_path', l.new_path, 'reason', l.reason,
          'staff', (select x.name from jo.staff x where x.id = l.staff_id), 'at', l.at) order by l.at desc), '[]'::jsonb)
        from jo.athlete_file_log l where l.athlete_id = a.id));
end $$;

-- ganti / tambah (p_path diisi) atau hapus (p_path null) satu berkas atlet
create or replace function public.console_athlete_file(p_athlete uuid, p_slot text, p_path text, p_thumb text, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; a jo.athletes; s jo.submissions; v_col text; v_old text; v_new text := nullif(trim(coalesce(p_path,'')),'');
        v_action text; v_aic boolean;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into a from jo.athletes where id = p_athlete for update;
  if a.id is null then raise exception 'Atlet tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = a.submission_id;
  perform jo.check_discipline(st, s.discipline);
  if p_slot not in ('akte','ktp','ijazah','passport','bpjs','photo') then raise exception 'Jenis berkas tidak dikenal.'; end if;
  if length(trim(coalesce(p_reason,''))) < 3 then raise exception 'Tulis alasan perubahan berkas.'; end if;
  v_col := case p_slot when 'passport' then 'passport_path' else p_slot || '_path' end;
  execute format('select %I from jo.athletes where id = $1', v_col) into v_old using a.id;

  if v_new is null then
    if v_old is null then raise exception 'Berkas ini memang belum ada.'; end if;
    v_action := 'hapus';
  else
    if split_part(v_new, '/', 1) <> auth.uid()::text
       or not exists (select 1 from storage.objects o where o.bucket_id = 'dokumen' and o.name = v_new) then
      raise exception 'Berkas unggahan tidak ditemukan. Unggah ulang.';
    end if;
    if p_slot = 'photo' and (coalesce(p_thumb,'') !~ '^data:image/jpeg;base64,[A-Za-z0-9+/=]+$' or length(p_thumb) > 150000) then
      raise exception 'Pas foto tidak terbaca. Gunakan berkas JPG atau PNG.';
    end if;
    v_action := case when v_old is null then 'tambah' else 'ganti' end;
  end if;

  execute format('update jo.athletes set %I = $1 where id = $2', v_col) using v_new, a.id;
  if p_slot = 'photo' then
    update jo.athletes set photo_thumb = case when v_new is null then null else p_thumb end where id = a.id;
  end if;

  -- AIC berubah bila pas foto berubah, atau tanda "BPJS belum diunggah" berubah
  v_aic := s.status = 'lunas' and a.ticket_code is not null
           and (p_slot = 'photo' or (p_slot = 'bpjs' and v_action <> 'ganti'));
  if v_aic then
    update jo.athletes set aic_reissued_at = now(), aic_update_pending = true where id = a.id;
  end if;

  insert into jo.athlete_file_log (athlete_id, slot, action, old_path, new_path, reason, staff_id)
  values (a.id, p_slot, v_action, v_old, v_new, trim(p_reason), st.id);
  perform jo.log(st.id, 'berkas_atlet_diubah', 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'athlete', a.full_name, 'athlete_no', a.athlete_no,
                       'file', jo.file_slot_label(p_slot), 'action', v_action, 'reason', trim(p_reason), 'aic', v_aic));
  return public.console_athlete_files(a.id);
end $$;

-- email gabungan untuk satu batch pendaftaran massal: semua tautan AIC batch itu
create or replace function jo.queue_bulk_aic_email(p_batch uuid) returns void
language plpgsql volatile set search_path = '' as $$
declare bt jo.bulk_batches; b jo.bulk_accounts; s jo.submissions; body text; v_upd text; cc text; v_secs text := ''; v_to text;
begin
  select * into bt from jo.bulk_batches where id = p_batch;
  select * into b from jo.bulk_accounts where id = bt.bulk_id;
  v_to := coalesce(b.owner_email, (select contact_email from jo.submissions where bulk_batch_id = bt.id order by code limit 1));
  if v_to is null then raise exception 'Email pemilik pendaftaran massal belum ada.'; end if;
  select string_agg(jo.h(a.full_name) || coalesce(' (' || jo.h(a.athlete_no) || ')', ''), ', ' order by s2.code, a.sort)
    into v_upd from jo.athletes a join jo.submissions s2 on s2.id = a.submission_id
   where s2.bulk_batch_id = bt.id and s2.status = 'lunas' and a.aic_update_pending;
  -- tembusan hanya untuk orang tua/wali atlet yang AIC-nya diperbarui (AIC atlet lain tidak berubah)
  if coalesce(jo.setting_bool('email_guardians'), true) then
    select string_agg(distinct lower(a.guardian_email), ',') into cc
      from jo.athletes a join jo.submissions s2 on s2.id = a.submission_id
     where s2.bulk_batch_id = bt.id and s2.status = 'lunas' and a.aic_update_pending
       and a.guardian_email is not null and lower(a.guardian_email) <> lower(v_to);
  end if;
  for s in select * from jo.submissions where bulk_batch_id = bt.id and status = 'lunas' order by code loop
    v_secs := v_secs || '<h3 style="margin:18px 0 4px;font-size:15px;color:#13284a">' || jo.h(coalesce((select name_id from jo.disciplines where code = s.discipline), s.discipline))
      || ' · ' || jo.h(s.code) || '</h3>' || jo.email_aic_links(s.id, 'id')
      || case when (select count(*) from jo.athletes a where a.submission_id = s.id and a.ticket_code is not null) > 1
           then jo.email_button(jo.aic_link(s.code, s.token, 'all'), 'Unduh semua AIC ' || s.code || ' (1 PDF)') else '' end;
  end loop;
  body := '<p>Halo ' || jo.h(coalesce(b.owner_name, 'Bapak/Ibu')) || ',</p>'
    || case when v_upd is not null then
         '<p style="background:#fbf4e1;border-left:4px solid #e4c87d;padding:10px 14px"><b>AIC diperbarui</b> untuk: ' || v_upd
         || '.<br>Gunakan AIC terbaru dari tautan di bawah dan hapus versi lama. Kode QR tidak berubah.</p>' else '' end
    || '<p>Berikut Athlete Identification Card (AIC) Jabar Open 2026 untuk batch <b>' || jo.h(bt.code) || '</b> (' || bt.athletes || ' atlet). '
    || 'Tekan tautan di bawah; AIC terunduh otomatis sebagai PDF. AIC ditunjukkan secara digital (dari ponsel, tanpa dicetak) di venue.</p>'
    || v_secs
    || '<p style="font-size:13px;color:#5b6b88">Tautan ini bisa dibuka lagi kapan saja, juga dari portal pendaftaran massal.</p>';
  perform jo.queue_email(null, 'lunas', v_to, cc,
    case when v_upd is not null then 'AIC diperbarui — ' else 'Athlete Identification Card (AIC) — ' end || bt.code,
    jo.email_layout(case when v_upd is not null then 'AIC diperbarui' else 'Athlete Identification Card (AIC)' end, body, 'id'));
  update jo.athletes a set aic_update_pending = false from jo.submissions s2
   where s2.id = a.submission_id and s2.bulk_batch_id = bt.id and a.aic_update_pending;
end $$;

create or replace function public.console_bulk_resend_aic(p_batch uuid) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; bt jo.bulk_batches;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into bt from jo.bulk_batches where id = p_batch;
  if bt.id is null then raise exception 'Batch tidak ditemukan.'; end if;
  if bt.status <> 'lunas' then raise exception 'AIC hanya bisa dikirim untuk batch yang sudah lunas.'; end if;
  perform jo.queue_bulk_aic_email(bt.id);
  perform jo.log(st.id, 'kirim_ulang_email', 'bulk_batch', bt.id::text, jsonb_build_object('kind', 'aic_batch', 'code', bt.code));
  perform jo.bulk_add_log(bt.bulk_id, st.name, 'aic_dikirim_ulang', jsonb_build_object('code', bt.code));
  return public.console_bulk(bt.bulk_id);
end $$;
-- =====================================================================
--  v12 (10 Nov 2026): owner & superadmin mengubah isi pendaftaran
--  Penanggung jawab, klub, kategori (tambah/hapus), atlet (tambah),
--  tim beregu (buat/ubah/hapus/anggota), tautan musik Ritmik.
--  Aturan:
--   * alasan wajib, tercatat di Log dengan nilai sebelum & sesudah;
--   * tagihan dihitung ulang; bila sudah lunas, paid_amount tetap dan
--     konsol menampilkan selisih (tidak ada tagihan otomatis);
--   * perubahan yang tampil di AIC menandai "AIC baru" (kirim ulang manual);
--   * ganti disiplin tidak didukung (kode & nomor atlet memuat disiplin);
--   * atlet/kategori yang sudah punya nilai tidak bisa dipindah/dihapus.
-- =====================================================================

create or replace function jo.need_reason(p text) returns text
language plpgsql immutable set search_path = '' as $$
begin
  if length(trim(coalesce(p,''))) < 3 then raise exception 'Tulis alasan perubahan (masuk Log).'; end if;
  return trim(p);
end $$;

-- tagihan = jumlah biaya nomor yang tidak dibatalkan + biaya beregu (+ kode unik)
create or replace function jo.recalc_bill(p_sub uuid) returns void
language plpgsql volatile set search_path = '' as $$
declare v_base integer;
begin
  select coalesce(sum(e.fee), 0) into v_base from jo.entries e where e.submission_id = p_sub and e.status <> 'dibatalkan';
  update jo.submissions set base_amount = v_base + team_amount, priangan_amount = 0,
    total_amount = v_base + team_amount + unique_code, updated_at = now()
   where id = p_sub and status <> 'dibatalkan';   -- pendaftaran batal: tagihan terakhir dibiarkan sebagai catatan
end $$;

-- AIC atlet berubah: tandai untuk dikirim ulang (hanya bila pendaftarannya sudah lunas)
create or replace function jo.mark_aic(p_athlete uuid) returns void
language sql volatile set search_path = '' as $$
  update jo.athletes a set aic_reissued_at = now(), aic_update_pending = true
   where a.id = p_athlete
     and exists (select 1 from jo.submissions s where s.id = a.submission_id and s.status = 'lunas')
$$;

create or replace function jo.mark_aic_sub(p_sub uuid) returns void
language sql volatile set search_path = '' as $$
  update jo.athletes a set aic_reissued_at = now(), aic_update_pending = true
   where a.submission_id = p_sub
     and exists (select 1 from jo.submissions s where s.id = p_sub and s.status = 'lunas')
$$;

-- ---------------------------------------------------------------------
-- Penanggung jawab
-- ---------------------------------------------------------------------
create or replace function public.console_update_contact(p_id uuid, p_patch jsonb, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions; k text; v_reason text; v_name text; v_email text; v_phone text; v_role text;
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_reason := jo.need_reason(p_reason);
  select * into s from jo.submissions where id = p_id for update;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  for k in select jsonb_object_keys(coalesce(p_patch,'{}'::jsonb)) loop
    if k not in ('contact_name','contact_email','contact_phone','contact_role') then raise exception 'Kolom % tidak bisa diubah.', k; end if;
  end loop;
  v_name  := case when p_patch ? 'contact_name'  then jo.name_case(p_patch->>'contact_name') else s.contact_name end;
  v_email := case when p_patch ? 'contact_email' then lower(trim(p_patch->>'contact_email')) else s.contact_email end;
  v_phone := case when p_patch ? 'contact_phone' then trim(p_patch->>'contact_phone') else s.contact_phone end;
  v_role  := case when p_patch ? 'contact_role'  then lower(trim(p_patch->>'contact_role')) else s.contact_role end;
  if length(coalesce(v_name,'')) < 3 then raise exception 'Isi nama penanggung jawab.'; end if;
  if coalesce(v_email,'') !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'Alamat email penanggung jawab tidak valid.'; end if;
  if length(regexp_replace(coalesce(v_phone,''), '[^0-9]', '', 'g')) < 9 then raise exception 'Nomor WhatsApp penanggung jawab tidak valid.'; end if;
  if p_patch ? 'contact_role' and v_role not in ('pemilik','admin','pelatih','manajer','lainnya') then raise exception 'Peran tidak dikenal.'; end if;

  update jo.submissions set contact_name = v_name, contact_email = v_email, contact_phone = v_phone, contact_role = v_role, updated_at = now()
   where id = s.id;
  perform jo.log(st.id, 'penanggung_jawab_diubah', 'submission', s.id::text, jsonb_build_object('code', s.code, 'reason', v_reason,
    'before', jsonb_build_object('contact_name', s.contact_name, 'contact_email', s.contact_email, 'contact_phone', s.contact_phone, 'contact_role', s.contact_role),
    'after',  jsonb_build_object('contact_name', v_name, 'contact_email', v_email, 'contact_phone', v_phone, 'contact_role', v_role)));
  -- AIC memuat "Didaftarkan oleh"
  if v_name is distinct from s.contact_name then perform jo.mark_aic_sub(s.id); end if;
  -- email berubah: kirim tautan halaman status ke alamat baru agar klub tidak kehilangan akses
  if v_email is distinct from s.contact_email and s.status <> 'dibatalkan' then perform jo.queue_link_email(s.id); end if;
  return public.console_submission(s.id);
end $$;

-- ---------------------------------------------------------------------
-- Klub
-- ---------------------------------------------------------------------
create or replace function public.console_change_club(p_id uuid, p_club uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions; c_old jo.clubs; c_new jo.clubs; v_reason text; v_warn text[] := '{}'; r record;
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_reason := jo.need_reason(p_reason);
  select * into s from jo.submissions where id = p_id for update;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  select * into c_new from jo.clubs where id = p_club;
  if c_new.id is null then raise exception 'Klub tujuan tidak ditemukan.'; end if;
  if c_new.merged_into is not null then raise exception 'Klub ini sudah digabung ke klub lain. Pilih klub tujuannya.'; end if;
  if c_new.id = s.club_id then raise exception 'Pendaftaran ini sudah atas nama klub tersebut.'; end if;
  select * into c_old from jo.clubs where id = s.club_id;

  update jo.submissions set club_id = c_new.id, updated_at = now() where id = s.id;
  -- syarat Priangan bergantung pada klub: periksa ulang
  update jo.entries e set priangan_status = 'menunggu', priangan_note = null
    from jo.categories c where c.id = e.category_id and e.submission_id = s.id and c.jabar_only;
  if found then v_warn := v_warn || 'Syarat Priangan dikembalikan ke "menunggu": periksa ulang.'::text; end if;
  -- batas peserta per klub per kategori
  for r in
    select c.name_id, c.max_per_club, count(*) n
      from jo.entries e join jo.submissions s2 on s2.id = e.submission_id join jo.categories c on c.id = e.category_id
     where s2.club_id = c_new.id and s2.status <> 'dibatalkan' and e.status = 'aktif' and c.max_per_club is not null
       and c.id in (select category_id from jo.entries where submission_id = s.id)
     group by c.name_id, c.max_per_club having count(*) > c.max_per_club
  loop
    v_warn := v_warn || format('%s: klub ini sekarang punya %s peserta (batas %s).', r.name_id, r.n, r.max_per_club);
  end loop;
  if exists (select 1 from jo.team_members m join jo.teams t on t.id = m.team_id join jo.entries e on e.id = m.entry_id
              where (t.submission_id = s.id) <> (e.submission_id = s.id) and (t.submission_id = s.id or e.submission_id = s.id)) then
    v_warn := v_warn || 'Ada anggota tim beregu yang berasal dari pendaftaran lain: periksa susunan tim.'::text;
  end if;
  perform jo.mark_aic_sub(s.id);
  perform jo.log(st.id, 'klub_diubah', 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'from', c_old.name, 'to', c_new.name, 'reason', v_reason, 'warnings', to_jsonb(v_warn)));
  return public.console_submission(s.id) || jsonb_build_object('warnings', to_jsonb(v_warn));
end $$;

-- ---------------------------------------------------------------------
-- Kategori: tambah / hapus
-- ---------------------------------------------------------------------
create or replace function public.console_add_entry(p_id uuid, p_category integer, p_athletes uuid[], p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions; c jo.categories; a jo.athletes; v_reason text; v_ids uuid[]; v_id uuid; v_entry uuid;
        v_genders text[] := '{}'; v_names text[] := '{}';
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_reason := jo.need_reason(p_reason);
  select * into s from jo.submissions where id = p_id for update;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  if s.status = 'dibatalkan' then raise exception 'Pendaftaran ini sudah dibatalkan.'; end if;
  select * into c from jo.categories where id = p_category and discipline = s.discipline and active;
  if c.id is null then raise exception 'Kategori tidak tersedia untuk disiplin ini.'; end if;
  v_ids := array(select distinct x from unnest(coalesce(p_athletes, '{}'::uuid[])) x);
  if c.entry_type = 'individual' and coalesce(array_length(v_ids, 1), 0) <> 1 then raise exception 'Kategori % untuk satu atlet.', c.name_id; end if;
  if c.entry_type = 'pair' and coalesce(array_length(v_ids, 1), 0) <> 2 then raise exception 'Kategori % membutuhkan dua atlet berbeda (pasangan).', c.name_id; end if;

  foreach v_id in array v_ids loop
    select * into a from jo.athletes where id = v_id and submission_id = s.id;
    if a.id is null then raise exception 'Atlet tidak ada di pendaftaran ini.'; end if;
    v_genders := v_genders || a.gender; v_names := v_names || a.full_name;
    if exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id where ea.athlete_id = a.id and e.category_id = c.id) then
      raise exception '% sudah terdaftar di kategori %.', a.full_name, c.name_id;
    end if;
    if not coalesce(jo.rules()->'pair_with_individual' ? s.discipline, false) then
      if exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id where ea.athlete_id = a.id and e.status <> 'dibatalkan') then
        raise exception '% sudah punya kategori di disiplin ini (satu atlet satu kategori). Gunakan Pindah kategori.', a.full_name;
      end if;
    elsif exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories cc on cc.id = e.category_id
                   where ea.athlete_id = a.id and e.status <> 'dibatalkan' and cc.entry_type = c.entry_type) then
      raise exception '% sudah punya satu nomor % (maksimal satu perorangan dan satu pasangan).', a.full_name,
        case when c.entry_type = 'pair' then 'pasangan' else 'perorangan' end;
    end if;
  end loop;
  if c.entry_type = 'pair' and c.gender = 'X' and not (('M' = any(v_genders)) and ('F' = any(v_genders))) then
    raise exception 'Kategori % adalah pasangan campuran: satu putra dan satu putri.', c.name_id;
  end if;

  insert into jo.entries (submission_id, category_id, fee, priangan_requested, priangan_fee, priangan_status, music, music_status)
  values (s.id, c.id, c.fee, c.jabar_only, 0, case when c.jabar_only then 'menunggu' else 'tidak' end,
          '{}'::jsonb, case when s.discipline = 'RG' then 'belum' else 'tidak_perlu' end)
  returning id into v_entry;
  foreach v_id in array v_ids loop
    insert into jo.entry_athletes (entry_id, athlete_id, cert_code) values (v_entry, v_id, 'C' || jo.rand_code(9));
    perform jo.mark_aic(v_id);
  end loop;
  perform jo.recalc_bill(s.id);
  perform jo.log(st.id, 'kategori_ditambah', 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'category', c.name_id, 'athletes', to_jsonb(v_names), 'fee', c.fee, 'reason', v_reason, 'old_total', s.total_amount));
  return public.console_submission(s.id);
end $$;

create or replace function public.console_remove_entry(p_entry uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; s jo.submissions; c jo.categories; v_reason text; v_names text[]; v_lonely text; v_ath uuid[];
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_reason := jo.need_reason(p_reason);
  select * into e from jo.entries where id = p_entry for update;
  if e.id is null then raise exception 'Entri tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = e.submission_id for update;
  select * into c from jo.categories where id = e.category_id;
  if e.team_only then raise exception 'Ini entri anggota khusus beregu. Hapus atletnya lewat Hapus atlet.'; end if;
  if exists (select 1 from jo.scores sc where sc.entry_id = e.id) then
    raise exception 'Kategori ini sudah punya nilai, tidak bisa dihapus. Tandai "Tidak tampil (DNS)" bila atlet batal tampil.';
  end if;
  if exists (select 1 from jo.team_members m where m.entry_id = e.id) then
    raise exception 'Atlet ini anggota tim beregu lewat kategori ini. Keluarkan dari tim dulu.';
  end if;
  v_ath := array(select ea.athlete_id from jo.entry_athletes ea where ea.entry_id = e.id);
  select string_agg(a.full_name, ', ') into v_lonely from jo.athletes a
   where a.id = any(v_ath)
     and not exists (select 1 from jo.entry_athletes ea where ea.athlete_id = a.id and ea.entry_id <> e.id);
  if v_lonely is not null then
    raise exception 'Ini satu-satunya kategori %. Gunakan Pindah kategori, atau Hapus atlet bila atlet batal ikut.', v_lonely;
  end if;
  v_names := array(select a.full_name from jo.athletes a where a.id = any(v_ath) order by a.sort);

  delete from jo.music_log where entry_id = e.id;
  delete from jo.entry_athletes where entry_id = e.id;
  delete from jo.entries where id = e.id;
  perform jo.mark_aic(x) from unnest(v_ath) x;
  perform jo.recalc_bill(s.id);
  perform jo.log(st.id, 'kategori_dihapus', 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'category', c.name_id, 'athletes', to_jsonb(v_names), 'fee', e.fee, 'reason', v_reason, 'old_total', s.total_amount));
  return public.console_submission(s.id);
end $$;

-- ---------------------------------------------------------------------
-- Atlet: tambah ke pendaftaran yang sudah ada (berkas diunggah lewat Kelola berkas)
--   p: full_name, gender, birth_date, nationality, country, province, kab_kota,
--      guardian{name,phone,email,relation}, category_id | (team_id), partner (untuk nomor pasangan)
-- ---------------------------------------------------------------------
create or replace function public.console_add_athlete(p_id uuid, p jsonb, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions; c jo.categories; t jo.teams; pa jo.athletes; v_reason text;
        v_name text := jo.name_case(coalesce(p->>'full_name','')); v_gender text := coalesce(p->>'gender','');
        v_birth date; v_nat text := coalesce(nullif(p->>'nationality',''), 'WNI'); v_ath uuid; v_entry uuid; v_next integer; v_sort integer;
        v_team_max integer := coalesce(jo.setting_int('team_max'), 6);
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_reason := jo.need_reason(p_reason);
  select * into s from jo.submissions where id = p_id for update;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  if s.status = 'dibatalkan' then raise exception 'Pendaftaran ini sudah dibatalkan.'; end if;
  if length(v_name) < 3 then raise exception 'Isi nama lengkap sesuai identitas.'; end if;
  if coalesce(p->>'birth_date','') !~ '^\d{4}-\d{2}-\d{2}$' then raise exception 'Tanggal lahir tidak valid.'; end if;
  v_birth := (p->>'birth_date')::date;
  if v_birth < date '1950-01-01' or v_birth > current_date then raise exception 'Tanggal lahir tidak valid.'; end if;
  if v_nat not in ('WNI','WNA') then raise exception 'Pilih kewarganegaraan.'; end if;
  if v_nat = 'WNA' and length(trim(coalesce(p->>'country',''))) < 2 then raise exception 'Isi negara asal.'; end if;
  if exists (select 1 from jo.athletes a where a.submission_id = s.id and a.birth_date = v_birth and jo.norm_name(a.full_name) = jo.norm_name(v_name)) then
    raise exception '% (lahir %) sudah ada di pendaftaran ini.', v_name, to_char(v_birth, 'DD-MM-YYYY');
  end if;

  if nullif(p->>'team_id','') is not null then
    -- anggota khusus beregu: kelompok usia ditentukan dari tanggal lahir di level tim
    select * into t from jo.teams where id = (p->>'team_id')::uuid and submission_id = s.id;
    if t.id is null then raise exception 'Tim tidak ditemukan di pendaftaran ini.'; end if;
    if (select count(*) from jo.team_members m where m.team_id = t.id) >= v_team_max then
      raise exception 'Tim % sudah berisi % pesenam.', t.name, v_team_max;
    end if;
    v_gender := case when s.discipline = 'MAG' then 'M' else 'F' end;
    select cc.* into c from jo.categories cc
     where cc.discipline = s.discipline and cc.level = t.level and cc.active and cc.entry_type = 'individual'
       and jo.category_mismatch(cc, v_gender, v_birth) is null
     order by cc.sort limit 1;
    if c.id is null then
      raise exception 'Tidak ada kelompok usia % yang sesuai dengan tanggal lahir %.', t.level, to_char(v_birth, 'DD-MM-YYYY');
    end if;
  else
    if v_gender not in ('M','F') then raise exception 'Pilih jenis kelamin.'; end if;
    select * into c from jo.categories where id = nullif(p->>'category_id','')::integer and discipline = s.discipline and active;
    if c.id is null then raise exception 'Pilih kategori untuk atlet ini.'; end if;
    if c.entry_type = 'pair' then
      select * into pa from jo.athletes where id = nullif(p->>'partner','')::uuid and submission_id = s.id;
      if pa.id is null then raise exception 'Kategori % membutuhkan pasangan: pilih atlet pasangannya.', c.name_id; end if;
      if exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories cc on cc.id = e.category_id
                  where ea.athlete_id = pa.id and e.status <> 'dibatalkan' and cc.entry_type = 'pair') then
        raise exception '% sudah punya nomor pasangan.', pa.full_name;
      end if;
      if c.gender = 'X' and pa.gender = v_gender then raise exception 'Kategori % adalah pasangan campuran: satu putra dan satu putri.', c.name_id; end if;
    end if;
  end if;

  select coalesce(max(a.sort), 0) + 1 into v_sort from jo.athletes a where a.submission_id = s.id;
  insert into jo.athletes (submission_id, full_name, gender, birth_date, nationality, country, province, kab_kota,
     guardian_name, guardian_phone, guardian_email, guardian_relation, ticket_code, sort)
  values (s.id, v_name, v_gender, v_birth, v_nat,
     case when v_nat = 'WNI' then 'Indonesia' else trim(p->>'country') end,
     nullif(trim(coalesce(p->>'province','')),''), nullif(trim(coalesce(p->>'kab_kota','')),''),
     nullif(jo.name_case(coalesce(p->'guardian'->>'name','')),''), nullif(trim(coalesce(p->'guardian'->>'phone','')),''),
     nullif(lower(trim(coalesce(p->'guardian'->>'email',''))),''), nullif(trim(coalesce(p->'guardian'->>'relation','')),''),
     'T' || jo.rand_code(9), v_sort)
  returning id into v_ath;

  if t.id is not null then
    insert into jo.entries (submission_id, category_id, fee, team_only) values (s.id, c.id, 0, true) returning id into v_entry;
    insert into jo.entry_athletes (entry_id, athlete_id, cert_code) values (v_entry, v_ath, 'C' || jo.rand_code(9));
    insert into jo.team_members (team_id, entry_id, athlete_id, team_only, cert_code, sort)
    values (t.id, v_entry, v_ath, true, 'B' || jo.rand_code(9), (select coalesce(max(m.sort), 0) + 1 from jo.team_members m where m.team_id = t.id));
  else
    insert into jo.entries (submission_id, category_id, fee, priangan_requested, priangan_fee, priangan_status, music, music_status)
    values (s.id, c.id, c.fee, c.jabar_only, 0, case when c.jabar_only then 'menunggu' else 'tidak' end,
            '{}'::jsonb, case when s.discipline = 'RG' then 'belum' else 'tidak_perlu' end)
    returning id into v_entry;
    insert into jo.entry_athletes (entry_id, athlete_id, cert_code) values (v_entry, v_ath, 'C' || jo.rand_code(9));
    if pa.id is not null then
      insert into jo.entry_athletes (entry_id, athlete_id, cert_code) values (v_entry, pa.id, 'C' || jo.rand_code(9));
      perform jo.mark_aic(pa.id);
    end if;
  end if;

  -- nomor atlet berikutnya di disiplin ini
  perform pg_advisory_xact_lock(4242027);
  select coalesce(max(nullif(regexp_replace(a.athlete_no, '^.*-', ''), '')::integer), 0) + 1
    into v_next from jo.athletes a where a.athlete_no like s.discipline || '-%';
  update jo.athletes set athlete_no = s.discipline || '-' || lpad(v_next::text, 3, '0') where id = v_ath;

  perform jo.mark_aic(v_ath);
  perform jo.recalc_bill(s.id);
  perform jo.log(st.id, 'atlet_ditambah', 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'athlete', v_name, 'athlete_no', s.discipline || '-' || lpad(v_next::text, 3, '0'), 'birth_date', v_birth,
                       'category', c.name_id, 'team', t.name, 'fee', case when t.id is null then c.fee else 0 end,
                       'reason', v_reason, 'old_total', s.total_amount));
  return public.console_submission(s.id) || jsonb_build_object('new_athlete', v_ath);
end $$;

-- ---------------------------------------------------------------------
-- Tim beregu
-- ---------------------------------------------------------------------
create or replace function public.console_team_save(p_id uuid, p_team uuid, p_name text, p_level text, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.submissions; t jo.teams; v_reason text; v_name text := jo.org_case(coalesce(p_name,'')); v_level text := trim(coalesce(p_level,''));
        v_fee integer := coalesce(jo.setting_int('team_fee'), 650000);
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_reason := jo.need_reason(p_reason);
  select * into s from jo.submissions where id = p_id for update;
  if s.id is null then raise exception 'Pendaftaran tidak ditemukan.'; end if;
  if s.status = 'dibatalkan' then raise exception 'Pendaftaran ini sudah dibatalkan.'; end if;
  if not coalesce(jo.setting('team_levels')->s.discipline ? v_level, false)
     or not exists (select 1 from jo.categories where discipline = s.discipline and level = v_level and active) then
    raise exception 'Beregu tidak tersedia untuk %.', coalesce(nullif(v_level,''), 'level ini');
  end if;
  if length(v_name) < 2 then raise exception 'Isi nama tim.'; end if;
  if exists (select 1 from jo.teams x join jo.submissions sx on sx.id = x.submission_id
              where x.discipline = s.discipline and x.level = v_level and sx.club_id is not distinct from s.club_id
                and sx.status <> 'dibatalkan' and lower(x.name) = lower(v_name) and x.id is distinct from p_team) then
    raise exception 'Nama tim "%" sudah dipakai klub ini di %. Beri nama berbeda.', v_name, v_level;
  end if;

  if p_team is null then
    insert into jo.teams (id, submission_id, discipline, level, name) values (gen_random_uuid(), s.id, s.discipline, v_level, v_name) returning * into t;
    update jo.submissions set team_amount = team_amount + v_fee where id = s.id;
    perform jo.recalc_bill(s.id);
    perform jo.log(st.id, 'tim_dibuat', 'submission', s.id::text,
      jsonb_build_object('code', s.code, 'team', v_name, 'level', v_level, 'fee', v_fee, 'reason', v_reason, 'old_total', s.total_amount));
  else
    select * into t from jo.teams where id = p_team and submission_id = s.id for update;
    if t.id is null then raise exception 'Tim tidak ditemukan di pendaftaran ini.'; end if;
    if t.level <> v_level and exists (select 1 from jo.team_members m where m.team_id = t.id) then
      raise exception 'Level tim hanya bisa diubah saat tim belum punya anggota. Keluarkan anggotanya dulu.';
    end if;
    update jo.teams set name = v_name, level = v_level where id = t.id;
    perform jo.log(st.id, 'tim_diubah', 'submission', s.id::text,
      jsonb_build_object('code', s.code, 'reason', v_reason, 'before', jsonb_build_object('name', t.name, 'level', t.level),
                         'after', jsonb_build_object('name', v_name, 'level', v_level)));
  end if;
  return public.console_submission(s.id);
end $$;

-- calon anggota: atlet klub yang sama dengan nomor perorangan aktif di level tim dan belum masuk tim mana pun
create or replace function public.console_team_candidates(p_team uuid) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; t jo.teams; s jo.submissions;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into t from jo.teams where id = p_team;
  if t.id is null then raise exception 'Tim tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = t.submission_id;
  return (select coalesce(jsonb_agg(jsonb_build_object('athlete_id', a.id, 'name', a.full_name, 'athlete_no', a.athlete_no,
              'category', c.name_id, 'code', s2.code, 'same_submission', s2.id = s.id) order by (s2.id = s.id) desc, a.full_name), '[]'::jsonb)
    from jo.athletes a
    join jo.entry_athletes ea on ea.athlete_id = a.id
    join jo.entries e on e.id = ea.entry_id
    join jo.categories c on c.id = e.category_id
    join jo.submissions s2 on s2.id = e.submission_id
   where c.discipline = t.discipline and c.level = t.level and c.entry_type = 'individual' and not e.team_only
     and e.status <> 'dibatalkan' and s2.status <> 'dibatalkan' and s2.club_id is not distinct from s.club_id
     and not exists (select 1 from jo.team_members m join jo.teams t2 on t2.id = m.team_id join jo.submissions s3 on s3.id = t2.submission_id
                      where m.entry_id = e.id and s3.status <> 'dibatalkan'));
end $$;

create or replace function public.console_team_member(p_team uuid, p_athlete uuid, p_add boolean, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; t jo.teams; s jo.submissions; a jo.athletes; m jo.team_members; v_reason text; v_entry uuid;
        v_team_max integer := coalesce(jo.setting_int('team_max'), 6);
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_reason := jo.need_reason(p_reason);
  select * into t from jo.teams where id = p_team for update;
  if t.id is null then raise exception 'Tim tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = t.submission_id;
  select * into a from jo.athletes where id = p_athlete;
  if a.id is null then raise exception 'Atlet tidak ditemukan.'; end if;

  if p_add then
    if (select count(*) from jo.team_members x where x.team_id = t.id) >= v_team_max then
      raise exception 'Tim % sudah berisi % pesenam.', t.name, v_team_max;
    end if;
    select e.id into v_entry
      from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories c on c.id = e.category_id
      join jo.submissions s2 on s2.id = e.submission_id
     where ea.athlete_id = a.id and c.discipline = t.discipline and c.level = t.level and c.entry_type = 'individual'
       and not e.team_only and e.status <> 'dibatalkan' and s2.status <> 'dibatalkan' and s2.club_id is not distinct from s.club_id
     order by e.created_at limit 1;
    if v_entry is null then
      raise exception '% tidak punya nomor perorangan aktif di % klub ini. Pindahkan kategorinya dulu, atau tambahkan sebagai anggota khusus beregu.', a.full_name, t.level;
    end if;
    if exists (select 1 from jo.team_members x join jo.teams t2 on t2.id = x.team_id join jo.submissions s3 on s3.id = t2.submission_id
                where x.entry_id = v_entry and s3.status <> 'dibatalkan') then
      raise exception '% sudah masuk tim lain di level ini.', a.full_name;
    end if;
    insert into jo.team_members (team_id, entry_id, athlete_id, team_only, cert_code, sort)
    values (t.id, v_entry, a.id, false, 'B' || jo.rand_code(9), (select coalesce(max(x.sort), 0) + 1 from jo.team_members x where x.team_id = t.id));
  else
    select * into m from jo.team_members where team_id = t.id and athlete_id = a.id;
    if m.team_id is null then raise exception '% bukan anggota tim ini.', a.full_name; end if;
    if m.team_only then
      raise exception '% adalah anggota khusus beregu. Hapus atletnya lewat Hapus atlet di pendaftarannya.', a.full_name;
    end if;
    delete from jo.team_members where team_id = t.id and athlete_id = a.id;
  end if;
  perform jo.log(st.id, case when p_add then 'anggota_tim_ditambah' else 'anggota_tim_dikeluarkan' end, 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'team', t.name, 'level', t.level, 'athlete', a.full_name, 'athlete_no', a.athlete_no, 'reason', v_reason));
  return public.console_submission(s.id);
end $$;

create or replace function public.console_team_delete(p_team uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; t jo.teams; s jo.submissions; v_reason text; v_fee integer := coalesce(jo.setting_int('team_fee'), 650000); v_members jsonb;
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_reason := jo.need_reason(p_reason);
  select * into t from jo.teams where id = p_team for update;
  if t.id is null then raise exception 'Tim tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = t.submission_id for update;
  if exists (select 1 from jo.team_members m where m.team_id = t.id and m.team_only) then
    raise exception 'Tim ini punya anggota khusus beregu. Hapus atlet tersebut dulu lewat Hapus atlet.';
  end if;
  if (select count(*) from jo.teams x where x.submission_id = s.id) <= 1
     and not exists (select 1 from jo.athletes a where a.submission_id = s.id) then
    raise exception 'Pendaftaran % hanya berisi tim ini. Hapus pendaftarannya.', s.code;
  end if;
  select coalesce(jsonb_agg(a.full_name order by m.sort), '[]'::jsonb) into v_members
    from jo.team_members m join jo.athletes a on a.id = m.athlete_id where m.team_id = t.id;
  delete from jo.team_members where team_id = t.id;
  delete from jo.teams where id = t.id;
  update jo.submissions set team_amount = greatest(team_amount - v_fee, 0) where id = s.id;
  perform jo.recalc_bill(s.id);
  perform jo.log(st.id, 'tim_dihapus', 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'team', t.name, 'level', t.level, 'members', v_members, 'fee', v_fee, 'reason', v_reason, 'old_total', s.total_amount));
  return public.console_submission(s.id);
end $$;

-- ---------------------------------------------------------------------
-- Musik Ritmik: panitia mengisi/memperbaiki tautan (tidak memakai jatah ganti klub)
--   p_music: { "<alat>": "<tautan Google Drive>" | "" (kosongkan) }
-- ---------------------------------------------------------------------
create or replace function public.console_set_music(p_entry uuid, p_music jsonb, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; s jo.submissions; c jo.categories; v_reason text; k text; v_url text; v_new jsonb; v_changed integer := 0;
begin
  st := jo.require_staff(array['owner','superadmin']);
  v_reason := jo.need_reason(p_reason);
  select * into e from jo.entries where id = p_entry for update;
  if e.id is null then raise exception 'Entri tidak ditemukan.'; end if;
  select * into s from jo.submissions where id = e.submission_id;
  select * into c from jo.categories where id = e.category_id;
  if c.discipline <> 'RG' then raise exception 'Tautan musik hanya untuk Ritmik.'; end if;
  v_new := coalesce(e.music, '{}'::jsonb);
  for k in select jsonb_object_keys(coalesce(p_music, '{}'::jsonb)) loop
    if not (k = any(c.apparatus)) then raise exception 'Alat % tidak ada di kategori ini.', k; end if;
    v_url := trim(coalesce(p_music->>k, ''));
    if v_url = coalesce(e.music->>k, '') then continue; end if;
    if v_url <> '' and not jo.valid_drive_url(v_url) then
      raise exception 'Tautan % harus tautan Google Drive (diawali https://drive.google.com/).', jo.apparatus_label('RG', k);
    end if;
    insert into jo.music_log (entry_id, action, apparatus, old_url, new_url, staff_id, note)
    values (e.id, 'panitia', k, nullif(e.music->>k, ''), nullif(v_url, ''), st.id, v_reason);
    v_new := case when v_url = '' then v_new - k else v_new || jsonb_build_object(k, v_url) end;
    v_changed := v_changed + 1;
  end loop;
  if v_changed = 0 then raise exception 'Tidak ada tautan yang berubah.'; end if;
  update jo.entries set music = v_new, music_updated_at = now(), music_note = null, music_checked_by = null, music_checked_at = null,
    music_status = case when exists (select 1 from unnest(c.apparatus) x where coalesce(v_new->>x, '') = '') then 'belum' else 'menunggu' end
   where id = e.id;
  perform jo.log(st.id, 'musik_diubah_panitia', 'entry', e.id::text,
    jsonb_build_object('code', s.code, 'category', c.name_id, 'old', e.music, 'new', v_new, 'reason', v_reason));
  return public.console_submission(s.id);
end $$;
-- ---------------------------------------------------------------------
-- Dasbor: atlet per klub (grafik "Asal klub")
-- Hitungan atlet dari pendaftaran yang tidak dibatalkan, dipecah per disiplin.
-- Admin cabang hanya melihat disiplinnya sendiri.
-- ---------------------------------------------------------------------
create or replace function public.console_club_stats() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; d text;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  d := st.discipline;
  return (select coalesce(jsonb_agg(jsonb_build_object(
      'club_id', q.club_id, 'club', q.club, 'region', q.region,
      'athletes', q.athletes, 'paid', q.paid, 'submissions', q.subs, 'by_discipline', q.by_disc)
      order by q.athletes desc, q.club), '[]'::jsonb)
    from (
      select s.club_id,
             coalesce(c.name, 'Tanpa klub (perorangan)') as club,
             max(c.kab_kota) as region,
             count(a.id) as athletes,
             count(a.id) filter (where s.status = 'lunas') as paid,
             count(distinct s.id) as subs,
             (select jsonb_object_agg(z.discipline, z.n) from (
                 select s2.discipline, count(a2.id) as n
                   from jo.submissions s2 join jo.athletes a2 on a2.submission_id = s2.id
                  where s2.status <> 'dibatalkan' and s2.club_id is not distinct from s.club_id
                    and (d is null or s2.discipline = d)
                  group by s2.discipline) z) as by_disc
        from jo.submissions s
        left join jo.clubs c on c.id = s.club_id
        left join jo.athletes a on a.submission_id = s.id
       where s.status <> 'dibatalkan' and (d is null or s.discipline = d)
       group by s.club_id, c.name
      having count(a.id) > 0
    ) q);
end $$;
revoke all on function public.console_club_stats() from public, anon;
grant execute on function public.console_club_stats() to authenticated;
-- ---------------------------------------------------------------------
-- Teks berjalan di beranda + buka/tutup pendaftaran (manual & terjadwal)
-- Hanya owner & superadmin. Pembayaran, unggah bukti, status, musik tetap berjalan saat tutup.
-- ---------------------------------------------------------------------

-- Publik & ringan: dipanggil beranda (teks berjalan) tanpa memuat konfigurasi lengkap.
create or replace function public.public_site_notice() returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'ticker', (select case when coalesce((t->>'enabled')::boolean, false) and coalesce(btrim(t->>'text'), '') <> ''
                           then jsonb_build_object('text', btrim(t->>'text'), 'link', nullif(btrim(coalesce(t->>'link', '')), '')) end
                 from (select value as t from jo.settings where key = 'ticker') x),
    'registration', jsonb_build_object(
      'open', jo.reg_is_open() and now() <= coalesce((jo.setting_text('registration_deadline'))::timestamptz, now()),
      'reopen_at', jo.reg_reopen_at(),
      'deadline', jo.setting_text('registration_deadline')))
$$;

create or replace function public.console_reg_control() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; dl timestamptz;
begin
  st := jo.require_staff(array['owner','superadmin']);
  dl := (jo.setting_text('registration_deadline'))::timestamptz;
  return jsonb_build_object(
    'manual_open', coalesce(jo.setting_bool('registration_open'), false),
    'manual_at', (select updated_at from jo.settings where key = 'registration_open'),
    'manual_by', (select s.name from jo.settings x join jo.staff s on s.id = x.updated_by where x.key = 'registration_open'),
    'close_at', nullif(jo.setting_text('reg_close_at'), ''),
    'reopen_at', nullif(jo.setting_text('reg_reopen_at'), ''),
    'schedule_open', jo.reg_is_open(),
    'deadline', dl,
    'past_deadline', dl is not null and now() > dl,
    'open', jo.reg_is_open() and (dl is null or now() <= dl),
    'now', now(),
    'ticker', coalesce((select value from jo.settings where key = 'ticker'), '{}'::jsonb),
    'ticker_at', (select updated_at from jo.settings where key = 'ticker'),
    'ticker_by', (select s.name from jo.settings x join jo.staff s on s.id = x.updated_by where x.key = 'ticker'));
end $$;

-- p: { open?: bool, close_at?: text|null, reopen_at?: text|null, ticker?: {enabled, text, link} }
create or replace function public.console_reg_control_save(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_txt text; v_link text; v_t timestamptz; k text;
begin
  st := jo.require_staff(array['owner','superadmin']);
  p := coalesce(p, '{}'::jsonb);

  if p ? 'open' then
    insert into jo.settings (key, value, updated_at, updated_by) values ('registration_open', to_jsonb((p->>'open')::boolean), now(), st.id)
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
    perform jo.log(st.id, case when (p->>'open')::boolean then 'pendaftaran_dibuka' else 'pendaftaran_ditutup' end, 'setting', 'registration_open', '{}'::jsonb);
  end if;

  foreach k in array array['close_at','reopen_at'] loop
    if p ? k then
      v_t := nullif(btrim(coalesce(p->>k, '')), '')::timestamptz;
      if v_t is not null and v_t <= now() then
        raise exception 'Waktu jadwal harus di masa depan.' using hint = 'ERR_INPUT';
      end if;
      insert into jo.settings (key, value, updated_at, updated_by)
      values ('reg_' || k, case when v_t is null then to_jsonb(''::text) else to_jsonb(to_char(v_t at time zone 'Asia/Jakarta', 'YYYY-MM-DD"T"HH24:MI:SS') || '+07:00') end, now(), st.id)
      on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
      perform jo.log(st.id, 'jadwal_pendaftaran_diubah', 'setting', 'reg_' || k, jsonb_build_object('value', v_t));
    end if;
  end loop;

  if p ? 'ticker' then
    v_txt := btrim(regexp_replace(coalesce(p->'ticker'->>'text', ''), '\s+', ' ', 'g'));
    v_link := nullif(btrim(coalesce(p->'ticker'->>'link', '')), '');
    if length(v_txt) > 300 then raise exception 'Teks berjalan maksimal 300 karakter.' using hint = 'ERR_INPUT'; end if;
    if v_link is not null and v_link !~* '^(https://|[a-z0-9_-]+\.html|#)' then
      raise exception 'Tautan harus diawali https:// atau nama halaman situs (mis. daftar.html).' using hint = 'ERR_INPUT';
    end if;
    if coalesce((p->'ticker'->>'enabled')::boolean, false) and v_txt = '' then
      raise exception 'Isi teks sebelum menayangkan.' using hint = 'ERR_INPUT';
    end if;
    insert into jo.settings (key, value, updated_at, updated_by)
    values ('ticker', jsonb_build_object('enabled', coalesce((p->'ticker'->>'enabled')::boolean, false), 'text', v_txt, 'link', v_link), now(), st.id)
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
    perform jo.log(st.id, 'teks_berjalan_diubah', 'setting', 'ticker', jsonb_build_object('enabled', (p->'ticker'->>'enabled')::boolean, 'text', v_txt));
  end if;

  return public.console_reg_control();
end $$;

revoke all on function public.public_site_notice() from public;
grant execute on function public.public_site_notice() to anon, authenticated;
revoke all on function public.console_reg_control() from public, anon;
grant execute on function public.console_reg_control() to authenticated;
revoke all on function public.console_reg_control_save(jsonb) from public, anon;
grant execute on function public.console_reg_control_save(jsonb) to authenticated;
-- =====================================================================
--  Pendaftaran massal: tarik atlet, batalkan batch, pulihkan, hapus permanen
--  - Klub (pemilik/kolaborator) boleh menarik atlet / membatalkan batch selama
--    batch belum ada pembayaran (tidak ada bukti transfer menunggu/terverifikasi).
--  - Owner & superadmin boleh kapan saja, termasuk batch lunas (tagihan tetap,
--    selisih dicatat sebagai dana yang perlu dikembalikan).
--  - Setiap tindakan disimpan lengkap di jo.bulk_actions sehingga owner/superadmin
--    bisa memulihkan, sampai ditekan "Hapus permanen".
-- =====================================================================

alter table jo.athletes add column if not exists bulk_row_id uuid;
create index if not exists athletes_bulk_row_idx on jo.athletes(bulk_row_id);
alter table jo.bulk_batches add column if not exists refund_due integer not null default 0;

create table if not exists jo.bulk_actions (
  id          bigserial primary key,
  bulk_id     uuid not null references jo.bulk_accounts(id) on delete cascade,
  batch_id    uuid references jo.bulk_batches(id) on delete set null,
  kind        text not null check (kind in ('atlet_ditarik','baris_dihapus','batch_dibatalkan')),
  mode        text,                                   -- batch: 'draf' | 'hapus'
  label       text,                                   -- nama atlet / kode batch
  row_nos     integer[] not null default '{}',
  amount      integer not null default 0,             -- biaya yang keluar dari tagihan (atau yang perlu dikembalikan)
  refund      integer not null default 0,             -- dana yang perlu dikembalikan (batch sudah lunas / terverifikasi)
  snap        jsonb not null,
  person      text,
  staff_id    uuid references jo.staff(id),
  reason      text,
  created_at  timestamptz not null default now(),
  restored_at timestamptz, restored_by uuid references jo.staff(id),
  purged_at   timestamptz, purged_by uuid references jo.staff(id)
);
create index if not exists bulk_actions_bulk_idx on jo.bulk_actions(bulk_id, created_at desc);
alter table jo.bulk_actions enable row level security;

-- jo.norm_name (sudah ada): huruf kecil, hanya huruf/angka

-- tautkan atlet batch ke baris lembarnya (dipanggil saat batch dikirim, dan sekali untuk data lama)
create or replace function jo.bulk_link_rows(p_batch uuid) returns void
language sql volatile set search_path = '' as $$
  update jo.athletes a set bulk_row_id = r.id
    from jo.bulk_rows r, jo.submissions s
   where s.bulk_batch_id = p_batch and a.submission_id = s.id and a.bulk_row_id is null
     and r.batch_id = p_batch and r.data->>'discipline' = s.discipline
     and jo.norm_name(a.full_name) = jo.norm_name(r.data->>'full_name')
     and a.birth_date::text = r.data->>'birth_date'
     and not exists (select 1 from jo.athletes x where x.bulk_row_id = r.id);
$$;

-- isi ulang baris dari cuplikan; bila nomor barisnya sudah terpakai, pakai nomor kosong berikutnya
create or replace function jo.bulk_put_row(p_row jsonb, p_batch uuid) returns integer
language plpgsql volatile set search_path = '' as $$
declare r jo.bulk_rows; v_no integer; v_max integer := coalesce(jo.setting_int('bulk_max'), 250);
begin
  r := jsonb_populate_record(null::jo.bulk_rows, p_row);
  v_no := r.row_no;
  if exists (select 1 from jo.bulk_rows x where x.bulk_id = r.bulk_id and x.row_no = v_no and x.id <> r.id) then
    select min(g) into v_no from generate_series(1, v_max) g
     where not exists (select 1 from jo.bulk_rows x where x.bulk_id = r.bulk_id and x.row_no = g);
    if v_no is null then raise exception 'Lembar klub sudah penuh (% baris). Kosongkan satu baris dulu.', v_max; end if;
  end if;
  insert into jo.bulk_rows (id, bulk_id, row_no, data, photo_thumb, batch_id, updated_at, updated_by)
  values (r.id, r.bulk_id, v_no, r.data, r.photo_thumb, p_batch, now(), 'Panitia (dipulihkan)')
  on conflict (id) do update set row_no = excluded.row_no, data = excluded.data, photo_thumb = excluded.photo_thumb,
    batch_id = excluded.batch_id, updated_at = now(), updated_by = excluded.updated_by;
  return v_no;
end $$;

-- isi ulang baris tabel dari cuplikan jsonb
create or replace function jo.snap_put(p_table text, p_rows jsonb) returns void
language plpgsql volatile set search_path = '' as $$
begin
  if p_rows is null or jsonb_typeof(p_rows) <> 'array' or jsonb_array_length(p_rows) = 0 then return; end if;
  execute format('insert into %s select * from jsonb_populate_recordset(null::%s, $1)', p_table, p_table) using p_rows;
end $$;

-- hitung ulang jumlah atlet & tagihan batch (tagihan hanya bila belum lunas)
create or replace function jo.bulk_batch_recalc(p_batch uuid) returns void
language plpgsql volatile set search_path = '' as $$
declare bt jo.bulk_batches; v_total integer; v_sum integer;
begin
  select * into bt from jo.bulk_batches where id = p_batch for update;
  update jo.bulk_batches set athletes = (select count(*) from jo.bulk_rows r where r.batch_id = bt.id) where id = bt.id;
  if bt.status = 'menunggu' then
    select coalesce(sum(total_amount), 0) into v_total from jo.submissions where bulk_batch_id = bt.id and status <> 'dibatalkan';
    select coalesce(sum((x)::text::integer), 0) into v_sum from jsonb_array_elements(coalesce(bt.split->'amounts', '[]'::jsonb)) x;
    update jo.bulk_batches set total = v_total,
      split = case when v_sum = v_total then split else jsonb_build_object('mode', 'penuh', 'amounts', jsonb_build_array(v_total)) end
     where id = bt.id;
  end if;
end $$;

-- batch boleh diubah klub sendiri? (belum ada pembayaran sama sekali)
create or replace function jo.bulk_batch_free(p_batch uuid) returns boolean
language sql stable set search_path = '' as $$
  select bt.status = 'menunggu' and not exists (select 1 from jo.bulk_payments p where p.batch_id = bt.id and p.status in ('menunggu','cocok'))
    from jo.bulk_batches bt where bt.id = p_batch
$$;

-- ---------------------------------------------------------------------
-- Tarik satu atlet (baris terkirim) atau hapus baris draf
-- ---------------------------------------------------------------------
create or replace function jo.bulk_withdraw(b jo.bulk_accounts, p_row integer, p_person text, p_staff uuid, p_reason text) returns jsonb
language plpgsql volatile set search_path = '' as $$
declare r jo.bulk_rows; bt jo.bulk_batches; a jo.athletes; s jo.submissions; v_e uuid[]; v_snap jsonb; v_teams uuid[]; v_empty uuid[];
        v_tfee integer := coalesce(jo.setting_int('team_fee'), 650000); v_fee integer := 0; v_amount integer := 0; v_refund integer := 0;
        v_paid boolean; v_kind text; v_label text; v_id bigint; v_n integer;
begin
  select * into r from jo.bulk_rows where bulk_id = b.id and row_no = p_row for update;
  if r.id is null then raise exception 'Baris % tidak ditemukan (mungkin sudah dihapus). Muat ulang.', p_row using hint = 'ERR_BULK_ROWS'; end if;
  v_label := coalesce(nullif(btrim(r.data->>'full_name'), ''), 'Baris ' || lpad(p_row::text, 3, '0'));

  if r.batch_id is null then
    v_kind := 'baris_dihapus';
    v_snap := jsonb_build_object('row', to_jsonb(r));
    delete from jo.bulk_rows where id = r.id;
  else
    v_kind := 'atlet_ditarik';
    select * into bt from jo.bulk_batches where id = r.batch_id for update;
    if bt.status = 'dibatalkan' then raise exception 'Batch % sudah dibatalkan.', bt.code using hint = 'ERR_BULK_BATCH'; end if;
    if p_staff is null and not jo.bulk_batch_free(bt.id) then
      raise exception 'Batch % sudah ada pembayaran. Untuk menarik atlet, hubungi Inda.', bt.code using hint = 'ERR_BULK_PAID';
    end if;
    if (select count(*) from jo.bulk_rows x where x.batch_id = bt.id) <= 1 then
      raise exception 'Ini atlet terakhir di batch %. Batalkan batchnya.', bt.code using hint = 'ERR_BULK_LAST';
    end if;
    v_paid := bt.status = 'lunas';
    perform jo.bulk_link_rows(bt.id);
    select a2.* into a from jo.athletes a2 where a2.bulk_row_id = r.id;
    if a.id is null and p_staff is null then
      raise exception 'Atlet baris % (%) tidak ditemukan di pendaftaran batch %. Hubungi panitia.', lpad(p_row::text, 3, '0'), v_label, bt.code using hint = 'ERR_BULK_LINK';
    end if;
    if a.id is null then
      -- data atlet sudah dihapus lewat halaman Pendaftaran; rapikan barisnya saja
      v_snap := jsonb_build_object('row', to_jsonb(r), 'orphan', true);
      delete from jo.bulk_rows where id = r.id;
      perform jo.bulk_batch_recalc(bt.id);
      insert into jo.bulk_actions (bulk_id, batch_id, kind, label, row_nos, amount, refund, snap, person, staff_id, reason)
      values (b.id, r.batch_id, 'atlet_ditarik', v_label, array[p_row], 0, 0, v_snap, p_person, p_staff, nullif(btrim(coalesce(p_reason, '')), ''))
      returning id into v_id;
      perform jo.bulk_add_log(b.id, p_person, 'atlet_ditarik', jsonb_build_object('row_no', p_row, 'name', v_label, 'code', bt.code, 'amount', 0,
        'deleted_rows', jsonb_build_array(p_row), 'note', nullif(btrim(coalesce(p_reason, '')), '')));
      return jsonb_build_object('ok', true, 'action', v_id, 'kind', 'atlet_ditarik', 'amount', 0, 'refund', 0, 'orphan', true);
    end if;
    select * into s from jo.submissions where id = a.submission_id for update;
    if s.status = 'dibatalkan' then raise exception 'Pendaftaran % sudah dibatalkan.', s.code; end if;
    v_e := array(select ea.entry_id from jo.entry_athletes ea where ea.athlete_id = a.id
                 union select m.entry_id from jo.team_members m where m.athlete_id = a.id and m.team_only);
    if exists (select 1 from jo.scores sc where sc.entry_id = any(v_e)) or exists (select 1 from jo.jscores j where j.entry_id = any(v_e)) then
      raise exception '% sudah punya nilai, tidak bisa ditarik. Tandai "Tidak tampil (DNS)".', v_label;
    end if;

    if not exists (select 1 from jo.athletes x where x.submission_id = s.id and x.id <> a.id) then
      -- satu-satunya atlet di pendaftaran ini: batalkan pendaftarannya (bisa dipulihkan)
      v_snap := jsonb_build_object('row', to_jsonb(r), 'sub', jsonb_build_object('id', s.id, 'code', s.code, 'status', s.status, 'cancel_reason', s.cancel_reason),
        'entries', (select coalesce(jsonb_agg(jsonb_build_object('id', e.id, 'status', e.status)), '[]'::jsonb) from jo.entries e where e.submission_id = s.id));
      v_amount := s.total_amount;
      update jo.submissions set status = 'dibatalkan', cancel_reason = coalesce(nullif(btrim(p_reason), ''), 'Atlet ditarik dari pendaftaran massal'), updated_at = now() where id = s.id;
      update jo.entries set status = 'dibatalkan' where submission_id = s.id;
    else
      v_teams := array(select distinct m.team_id from jo.team_members m where m.athlete_id = a.id or m.entry_id = any(v_e));
      v_snap := jsonb_build_object('row', to_jsonb(r), 'sub_id', s.id,
        'athlete', to_jsonb(a),
        'entries', (select coalesce(jsonb_agg(to_jsonb(e)), '[]'::jsonb) from jo.entries e where e.id = any(v_e)),
        'entry_athletes', (select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) from jo.entry_athletes x where x.entry_id = any(v_e)),
        'music_log', (select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) from jo.music_log x where x.entry_id = any(v_e)),
        'sim_order', (select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) from jo.sim_order x where x.entry_id = any(v_e)),
        'team_members', (select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) from jo.team_members x where x.athlete_id = a.id or x.entry_id = any(v_e)),
        'file_log', (select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) from jo.athlete_file_log x where x.athlete_id = a.id));
      select coalesce(sum(fee), 0) into v_fee from jo.entries where id = any(v_e) and status <> 'dibatalkan';
      delete from jo.team_members where athlete_id = a.id or entry_id = any(v_e);
      v_empty := array(select t.id from jo.teams t where t.id = any(v_teams) and not exists (select 1 from jo.team_members m where m.team_id = t.id));
      v_snap := v_snap || jsonb_build_object('teams', (select coalesce(jsonb_agg(to_jsonb(t)), '[]'::jsonb) from jo.teams t where t.id = any(v_empty)), 'team_fee', v_tfee);
      delete from jo.teams where id = any(v_empty);
      delete from jo.sim_order where entry_id = any(v_e);
      delete from jo.music_log where entry_id = any(v_e);
      delete from jo.entry_athletes where entry_id = any(v_e);
      delete from jo.entries where id = any(v_e);
      delete from jo.athlete_file_log where athlete_id = a.id;
      delete from jo.athletes where id = a.id;
      v_n := coalesce(array_length(v_empty, 1), 0);
      v_amount := v_fee + v_tfee * v_n;
      if not v_paid then
        update jo.submissions set team_amount = greatest(team_amount - v_tfee * v_n, 0) where id = s.id;
        perform jo.recalc_bill(s.id);
      end if;
    end if;
    delete from jo.bulk_rows where id = r.id;
    perform jo.bulk_batch_recalc(bt.id);
    if v_paid then
      v_refund := v_amount;
      update jo.bulk_batches set refund_due = refund_due + v_refund where id = bt.id;
    end if;
  end if;

  insert into jo.bulk_actions (bulk_id, batch_id, kind, label, row_nos, amount, refund, snap, person, staff_id, reason)
  values (b.id, r.batch_id, v_kind, v_label, array[p_row], v_amount, v_refund, v_snap, p_person, p_staff, nullif(btrim(coalesce(p_reason, '')), ''))
  returning id into v_id;
  perform jo.bulk_add_log(b.id, p_person, case when v_kind = 'baris_dihapus' then 'baris_dihapus' else 'atlet_ditarik' end,
    jsonb_build_object('row_no', p_row, 'name', v_label, 'code', bt.code, 'amount', v_amount, 'refund', v_refund,
                       'deleted_rows', jsonb_build_array(p_row), 'note', nullif(btrim(coalesce(p_reason, '')), '')));
  update jo.bulk_accounts set updated_at = now() where id = b.id;
  return jsonb_build_object('ok', true, 'action', v_id, 'kind', v_kind, 'amount', v_amount, 'refund', v_refund);
end $$;

-- ---------------------------------------------------------------------
-- Batalkan seluruh batch. p_mode: 'draf' (atlet kembali ke lembar sebagai draf) | 'hapus' (atlet dihapus dari lembar)
-- ---------------------------------------------------------------------
create or replace function jo.bulk_cancel(b jo.bulk_accounts, p_batch uuid, p_mode text, p_person text, p_staff uuid, p_reason text) returns jsonb
language plpgsql volatile set search_path = '' as $$
declare bt jo.bulk_batches; v_snap jsonb; v_rows integer[]; v_refund integer; v_id bigint;
begin
  if p_mode not in ('draf', 'hapus') then raise exception 'Pilihan tidak dikenal.'; end if;
  select * into bt from jo.bulk_batches where id = p_batch and bulk_id = b.id for update;
  if bt.id is null then raise exception 'Batch tidak ditemukan.' using hint = 'ERR_BULK_BATCH'; end if;
  if bt.status = 'dibatalkan' then raise exception 'Batch % sudah dibatalkan.', bt.code using hint = 'ERR_BULK_BATCH'; end if;
  if p_staff is null and not jo.bulk_batch_free(bt.id) then
    raise exception 'Batch % sudah ada pembayaran. Untuk membatalkannya, hubungi Inda.', bt.code using hint = 'ERR_BULK_PAID';
  end if;
  if exists (select 1 from jo.scores sc join jo.entries e on e.id = sc.entry_id join jo.submissions s on s.id = e.submission_id where s.bulk_batch_id = bt.id)
     or exists (select 1 from jo.jscores j join jo.entries e on e.id = j.entry_id join jo.submissions s on s.id = e.submission_id where s.bulk_batch_id = bt.id) then
    raise exception 'Sebagian atlet batch % sudah punya nilai. Batch tidak bisa dibatalkan.', bt.code;
  end if;
  v_rows := array(select row_no from jo.bulk_rows where batch_id = bt.id order by row_no);
  select coalesce(sum(amount), 0) into v_refund from jo.bulk_payments where batch_id = bt.id and status = 'cocok';
  v_snap := jsonb_build_object(
    'batch', jsonb_build_object('status', bt.status, 'due_at', bt.due_at, 'paid_at', bt.paid_at),
    'subs', (select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'code', s.code, 'status', s.status, 'cancel_reason', s.cancel_reason)), '[]'::jsonb)
               from jo.submissions s where s.bulk_batch_id = bt.id),
    'entries', (select coalesce(jsonb_agg(jsonb_build_object('id', e.id, 'status', e.status)), '[]'::jsonb)
                  from jo.entries e join jo.submissions s on s.id = e.submission_id where s.bulk_batch_id = bt.id),
    'rows', (select coalesce(jsonb_agg(to_jsonb(r) order by r.row_no), '[]'::jsonb) from jo.bulk_rows r where r.batch_id = bt.id));
  update jo.entries e set status = 'dibatalkan' from jo.submissions s where s.id = e.submission_id and s.bulk_batch_id = bt.id;
  update jo.submissions set status = 'dibatalkan', updated_at = now(),
    cancel_reason = coalesce(nullif(btrim(coalesce(p_reason, '')), ''), 'Batch ' || bt.code || ' dibatalkan')
   where bulk_batch_id = bt.id and status <> 'dibatalkan';
  if p_mode = 'draf' then
    update jo.bulk_rows set batch_id = null, updated_at = now(), updated_by = coalesce(p_person, 'Panitia') where batch_id = bt.id;
  else
    delete from jo.bulk_rows where batch_id = bt.id;
  end if;
  update jo.bulk_batches set status = 'dibatalkan', refund_due = refund_due + v_refund where id = bt.id;

  insert into jo.bulk_actions (bulk_id, batch_id, kind, mode, label, row_nos, amount, refund, snap, person, staff_id, reason)
  values (b.id, bt.id, 'batch_dibatalkan', p_mode, bt.code, v_rows, bt.total, v_refund, v_snap, p_person, p_staff, nullif(btrim(coalesce(p_reason, '')), ''))
  returning id into v_id;
  perform jo.bulk_add_log(b.id, p_person, 'batch_dibatalkan',
    jsonb_build_object('code', bt.code, 'mode', p_mode, 'athletes', coalesce(array_length(v_rows, 1), 0), 'total', bt.total, 'refund', v_refund,
                       'deleted_rows', case when p_mode = 'hapus' then to_jsonb(v_rows) else '[]'::jsonb end, 'note', nullif(btrim(coalesce(p_reason, '')), '')));
  update jo.bulk_accounts set updated_at = now() where id = b.id;
  return jsonb_build_object('ok', true, 'action', v_id, 'rows', coalesce(array_length(v_rows, 1), 0), 'refund', v_refund);
end $$;

-- ---------------------------------------------------------------------
-- Portal klub
-- ---------------------------------------------------------------------
create or replace function public.public_bulk_withdraw(p_code text, p_person text, p_row integer, p_reason text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare b jo.bulk_accounts;
begin
  b := jo.bulk_auth(p_code, p_person, true);
  return jo.bulk_withdraw(b, p_row, jo.bulk_person_name(b, p_person), null, p_reason);
end $$;

create or replace function public.public_bulk_cancel_batch(p_code text, p_person text, p_batch uuid, p_mode text, p_reason text default null) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare b jo.bulk_accounts;
begin
  b := jo.bulk_auth(p_code, p_person, true);
  return jo.bulk_cancel(b, p_batch, p_mode, jo.bulk_person_name(b, p_person), null, p_reason);
end $$;

-- ---------------------------------------------------------------------
-- Konsol (owner & superadmin)
-- ---------------------------------------------------------------------
create or replace function public.console_bulk_withdraw(p_id uuid, p_row integer, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; b jo.bulk_accounts; v_res jsonb;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  v_res := jo.bulk_withdraw(b, p_row, st.name, st.id, jo.need_reason(p_reason));
  perform jo.log(st.id, 'massal_' || (v_res->>'kind'), 'bulk', b.id::text,
    jsonb_build_object('club', b.label, 'row_no', p_row, 'amount', v_res->'amount', 'refund', v_res->'refund', 'reason', p_reason));
  return v_res;
end $$;

create or replace function public.console_bulk_cancel_batch(p_batch uuid, p_mode text, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; b jo.bulk_accounts; v_res jsonb;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select a.* into b from jo.bulk_accounts a join jo.bulk_batches bt on bt.bulk_id = a.id where bt.id = p_batch;
  if b.id is null then raise exception 'Batch tidak ditemukan.'; end if;
  v_res := jo.bulk_cancel(b, p_batch, p_mode, st.name, st.id, jo.need_reason(p_reason));
  perform jo.log(st.id, 'massal_batch_dibatalkan', 'bulk', b.id::text,
    jsonb_build_object('club', b.label, 'batch', (select code from jo.bulk_batches where id = p_batch), 'mode', p_mode, 'refund', v_res->'refund', 'reason', p_reason));
  return v_res;
end $$;

create or replace function public.console_bulk_restore(p_action bigint) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.bulk_actions; b jo.bulk_accounts; bt jo.bulk_batches; s jo.submissions; v_row jsonb; ex jo.bulk_rows; v_n integer; v_no integer;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into x from jo.bulk_actions where id = p_action for update;
  if x.id is null then raise exception 'Data tidak ditemukan.'; end if;
  if x.restored_at is not null then raise exception 'Sudah dipulihkan.'; end if;
  if x.purged_at is not null then raise exception 'Sudah dihapus permanen, tidak bisa dipulihkan.'; end if;
  select * into b from jo.bulk_accounts where id = x.bulk_id for update;

  if x.kind = 'baris_dihapus' then
    v_no := jo.bulk_put_row(x.snap->'row', null);

  elsif x.kind = 'atlet_ditarik' then
    select * into bt from jo.bulk_batches where id = x.batch_id for update;
    if bt.id is null or bt.status = 'dibatalkan' then raise exception 'Batch atlet ini sudah dibatalkan. Pulihkan batchnya dulu.'; end if;
    if bt.status = 'lunas' and x.refund = 0 then
      raise exception 'Batch % sudah lunas setelah atlet ini ditarik. Daftarkan atlet ini di batch baru.', bt.code;
    end if;
    if exists (select 1 from jo.bulk_rows r where r.id = (x.snap->'row'->>'id')::uuid) then
      raise exception 'Baris atlet ini sudah ada lagi di lembar klub.';
    end if;
    if x.snap ? 'orphan' then
      raise exception 'Data pendaftaran atlet ini sudah dihapus sebelumnya lewat halaman Pendaftaran, jadi tidak bisa dipulihkan. Daftarkan lagi di batch baru.';
    end if;
    if x.snap ? 'sub' then
      select * into s from jo.submissions where id = (x.snap->'sub'->>'id')::uuid for update;
      if s.id is null then raise exception 'Pendaftaran % sudah dihapus permanen.', x.snap->'sub'->>'code'; end if;
      update jo.submissions set status = x.snap->'sub'->>'status', cancel_reason = x.snap->'sub'->>'cancel_reason', updated_at = now() where id = s.id;
      update jo.entries e set status = z->>'status' from jsonb_array_elements(x.snap->'entries') z where e.id = (z->>'id')::uuid;
    else
      select * into s from jo.submissions where id = (x.snap->>'sub_id')::uuid for update;
      if s.id is null or s.status = 'dibatalkan' then raise exception 'Pendaftaran atlet ini sudah dibatalkan atau dihapus.'; end if;
      perform jo.snap_put('jo.teams', x.snap->'teams');
      perform jo.snap_put('jo.athletes', jsonb_build_array(x.snap->'athlete'));
      perform jo.snap_put('jo.entries', x.snap->'entries');
      perform jo.snap_put('jo.entry_athletes', x.snap->'entry_athletes');
      perform jo.snap_put('jo.team_members', x.snap->'team_members');
      perform jo.snap_put('jo.music_log', x.snap->'music_log');
      perform jo.snap_put('jo.sim_order', x.snap->'sim_order');
      perform jo.snap_put('jo.athlete_file_log', x.snap->'file_log');
      if x.refund = 0 then
        v_n := jsonb_array_length(coalesce(x.snap->'teams', '[]'::jsonb));
        update jo.submissions set team_amount = team_amount + coalesce((x.snap->>'team_fee')::integer, 0) * v_n where id = s.id;
        perform jo.recalc_bill(s.id);
      end if;
    end if;
    v_no := jo.bulk_put_row(x.snap->'row', bt.id);
    perform jo.bulk_batch_recalc(bt.id);
    if x.refund > 0 then update jo.bulk_batches set refund_due = greatest(refund_due - x.refund, 0) where id = bt.id; end if;

  else  -- batch_dibatalkan
    select * into bt from jo.bulk_batches where id = x.batch_id for update;
    if bt.id is null then raise exception 'Batch sudah tidak ada.'; end if;
    for v_row in select * from jsonb_array_elements(x.snap->'rows') loop
      select * into ex from jo.bulk_rows where id = (v_row->>'id')::uuid;
      if ex.id is not null and ex.batch_id is not null and ex.batch_id <> bt.id then
        raise exception 'Baris % (%) sudah dikirim lagi di batch lain. Batch ini tidak bisa dipulihkan; tarik dulu atlet di batch baru bila perlu.',
          lpad(ex.row_no::text, 3, '0'), ex.data->>'full_name';
      end if;
    end loop;
    if exists (select 1 from jsonb_array_elements(x.snap->'subs') z where not exists (select 1 from jo.submissions s2 where s2.id = (z->>'id')::uuid)) then
      raise exception 'Sebagian pendaftaran batch ini sudah dihapus permanen.';
    end if;
    for v_row in select * from jsonb_array_elements(x.snap->'rows') loop
      perform jo.bulk_put_row(v_row, bt.id);
    end loop;
    update jo.submissions sb set status = z->>'status', cancel_reason = z->>'cancel_reason', updated_at = now()
      from jsonb_array_elements(x.snap->'subs') z where sb.id = (z->>'id')::uuid;
    update jo.entries e set status = z->>'status' from jsonb_array_elements(x.snap->'entries') z where e.id = (z->>'id')::uuid;
    update jo.bulk_batches set status = x.snap->'batch'->>'status', refund_due = greatest(refund_due - x.refund, 0),
      due_at = case when x.snap->'batch'->>'status' = 'menunggu' then greatest(due_at, now() + interval '48 hours') else due_at end
     where id = bt.id;
    perform jo.bulk_link_rows(bt.id);
  end if;

  update jo.bulk_actions set restored_at = now(), restored_by = st.id where id = x.id;
  perform jo.bulk_add_log(b.id, st.name, 'dipulihkan', jsonb_build_object('what', x.kind, 'label', x.label, 'code', (select code from jo.bulk_batches where id = x.batch_id)));
  perform jo.log(st.id, 'massal_dipulihkan', 'bulk', b.id::text, jsonb_build_object('club', b.label, 'what', x.kind, 'label', x.label));
  update jo.bulk_accounts set updated_at = now() where id = b.id;
  return jsonb_build_object('ok', true);
end $$;

-- Hapus permanen: data pendaftaran yang dibatalkan ikut dihapus; berkas yang tidak dipakai lagi dikembalikan untuk dihapus dari penyimpanan.
create or replace function public.console_bulk_purge(p_action bigint) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.bulk_actions; v_files jsonb := '[]'::jsonb; z jsonb; s jo.submissions;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into x from jo.bulk_actions where id = p_action for update;
  if x.id is null then raise exception 'Data tidak ditemukan.'; end if;
  if x.restored_at is not null then raise exception 'Sudah dipulihkan; tidak ada yang perlu dihapus.'; end if;
  if x.purged_at is not null then raise exception 'Sudah dihapus permanen.'; end if;

  if x.kind = 'batch_dibatalkan' or (x.kind = 'atlet_ditarik' and x.snap ? 'sub') then
    for z in select * from jsonb_array_elements(case when x.kind = 'batch_dibatalkan' then x.snap->'subs' else jsonb_build_array(x.snap->'sub') end) loop
      select * into s from jo.submissions where id = (z->>'id')::uuid;
      if s.id is not null and s.status = 'dibatalkan' then v_files := v_files || jo.purge_submission(s.id); end if;
    end loop;
  end if;
  -- berkas dari cuplikan atlet & baris
  select v_files || coalesce(jsonb_agg(jsonb_build_object('bucket', 'dokumen', 'path', p)), '[]'::jsonb) into v_files from (
    select x.snap->'athlete'->>k p from unnest(array['id_doc_path','akte_path','ktp_path','ijazah_path','passport_path','bpjs_path','photo_path']) k
    union select f->>k from jsonb_array_elements(coalesce(x.snap->'file_log', '[]'::jsonb)) f, unnest(array['old_path','new_path']) k
    union select rw->'data'->'docs'->k->>'path' from jsonb_array_elements(coalesce(x.snap->'rows', '[]'::jsonb) || coalesce(jsonb_build_array(x.snap->'row'), '[]'::jsonb)) rw,
          unnest(array['akte','ktp','ijazah','passport','bpjs','photo']) k
  ) q where p is not null and p <> '';
  -- jangan hapus berkas yang masih dipakai baris lembar atau atlet lain
  select coalesce(jsonb_agg(distinct f), '[]'::jsonb) into v_files from jsonb_array_elements(v_files) f
   where not exists (select 1 from jo.bulk_rows r, jsonb_each(coalesce(r.data->'docs', '{}'::jsonb)) d where d.value->>'path' = f->>'path')
     and not exists (select 1 from jo.athletes a where f->>'path' in (a.id_doc_path, a.akte_path, a.ktp_path, a.ijazah_path, a.passport_path, a.bpjs_path, a.photo_path));

  update jo.bulk_actions set purged_at = now(), purged_by = st.id, snap = jsonb_build_object('purged', true, 'label', x.label) where id = x.id;
  perform jo.log(st.id, 'massal_hapus_permanen', 'bulk', x.bulk_id::text, jsonb_build_object('what', x.kind, 'label', x.label, 'files', jsonb_array_length(v_files)));
  return jsonb_build_object('ok', true, 'files', v_files);
end $$;

create or replace function jo.bulk_actions_json(p_bulk uuid) returns jsonb
language sql stable set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'kind', x.kind, 'mode', x.mode, 'label', x.label, 'row_nos', x.row_nos,
      'batch', (select code from jo.bulk_batches where id = x.batch_id), 'amount', x.amount, 'refund', x.refund,
      'person', x.person, 'by_club', x.staff_id is null, 'reason', x.reason, 'at', x.created_at,
      'restored_at', x.restored_at, 'restored_by', (select name from jo.staff where id = x.restored_by),
      'purged_at', x.purged_at, 'purged_by', (select name from jo.staff where id = x.purged_by)) order by x.created_at desc), '[]'::jsonb)
  from jo.bulk_actions x where x.bulk_id = p_bulk
$$;

revoke all on function public.public_bulk_withdraw(text, text, integer, text) from public;
grant execute on function public.public_bulk_withdraw(text, text, integer, text) to anon, authenticated;
revoke all on function public.public_bulk_cancel_batch(text, text, uuid, text, text) from public;
grant execute on function public.public_bulk_cancel_batch(text, text, uuid, text, text) to anon, authenticated;
revoke all on function public.console_bulk_withdraw(uuid, integer, text) from public, anon;
grant execute on function public.console_bulk_withdraw(uuid, integer, text) to authenticated;
revoke all on function public.console_bulk_cancel_batch(uuid, text, text) from public, anon;
grant execute on function public.console_bulk_cancel_batch(uuid, text, text) to authenticated;
revoke all on function public.console_bulk_restore(bigint) from public, anon;
grant execute on function public.console_bulk_restore(bigint) to authenticated;
revoke all on function public.console_bulk_purge(bigint) from public, anon;
grant execute on function public.console_bulk_purge(bigint) to authenticated;
-- =====================================================================
--  Data awal: disiplin, kategori (Undangan 06/10/2026), pengaturan
--  'on conflict do nothing' -> perubahan dari konsol tidak tertimpa
-- =====================================================================

insert into jo.disciplines (code, name_id, name_en, date_start, date_end, apparatus, components, contact_name, contact_phone, sort) values
  ('MAG', 'Artistik Putra', 'Men''s Artistic', '2026-12-12', '2026-12-15', '[{"code": "FX", "id": "Lantai", "en": "Floor"}, {"code": "PH", "id": "Kuda Pelana", "en": "Pommel Horse"}, {"code": "SR", "id": "Gelang-gelang", "en": "Rings"}, {"code": "VT", "id": "Meja Lompat", "en": "Vault"}, {"code": "PB", "id": "Palang Sejajar", "en": "Parallel Bars"}, {"code": "HB", "id": "Palang Tunggal", "en": "High Bar"}]'::jsonb, '[{"code": "D", "id": "Nilai D (kesulitan)", "en": "D score (difficulty)"}, {"code": "E", "id": "Nilai E (eksekusi)", "en": "E score (execution)"}, {"code": "PEN", "id": "Pengurangan netral", "en": "Neutral deductions"}]'::jsonb, 'Fegie Rizkia Mulyana', '0811-2348-753', 1),
  ('WAG', 'Artistik Putri', 'Women''s Artistic', '2026-12-12', '2026-12-15', '[{"code": "VT", "id": "Meja Lompat", "en": "Vault"}, {"code": "UB", "id": "Palang Bertingkat", "en": "Uneven Bars"}, {"code": "BB", "id": "Balok Keseimbangan", "en": "Balance Beam"}, {"code": "FX", "id": "Lantai", "en": "Floor"}]'::jsonb, '[{"code": "D", "id": "Nilai D (kesulitan)", "en": "D score (difficulty)"}, {"code": "E", "id": "Nilai E (eksekusi)", "en": "E score (execution)"}, {"code": "PEN", "id": "Pengurangan netral", "en": "Neutral deductions"}]'::jsonb, 'Vici Ayu', '0856-2383-455', 2),
  ('RG', 'Ritmik', 'Rhythmic', '2026-12-16', '2026-12-18', '[{"code": "FH", "id": "Tanpa Alat (Floor)", "en": "Freehand"}, {"code": "ROPE", "id": "Tali", "en": "Rope"}, {"code": "HOOP", "id": "Simpai", "en": "Hoop"}, {"code": "BALL", "id": "Bola", "en": "Ball"}, {"code": "CLUBS", "id": "Gada", "en": "Clubs"}, {"code": "RIBBON", "id": "Pita", "en": "Ribbon"}]'::jsonb, '[{"code": "D", "id": "Nilai D (kesulitan)", "en": "D score (difficulty)"}, {"code": "A", "id": "Nilai A (artistik)", "en": "A score (artistry)"}, {"code": "E", "id": "Nilai E (eksekusi)", "en": "E score (execution)"}, {"code": "PEN", "id": "Penalti", "en": "Penalties"}]'::jsonb, 'Yuanita Vidya M', '0815-6361-1403', 3),
  ('AER', 'Aerobik', 'Aerobic', '2026-12-19', '2026-12-20', '[{"code": "RTN", "id": "Rangkaian", "en": "Routine"}]'::jsonb, '[{"code": "A", "id": "Nilai A (artistik)", "en": "A score (artistry)"}, {"code": "E", "id": "Nilai E (eksekusi)", "en": "E score (execution)"}, {"code": "D", "id": "Nilai D (kesulitan)", "en": "D score (difficulty)"}, {"code": "PEN", "id": "Penalti", "en": "Penalties"}]'::jsonb, 'Mustika Fitri', '0816-605-281', 4)
on conflict (code) do nothing;

insert into jo.categories (discipline, code, level, age_label, division, name_id, name_en, gender, birth_year_min, birth_year_max, entry_type, fee, apparatus, max_per_club, sort, note, medal_rule, allow_priangan, jabar_only) values
  ('MAG', 'MAG-L1-A', 'Level 1', '6 tahun ke bawah', null, 'Artistik Putra Level 1 (6 tahun ke bawah)', 'Men''s Artistic Level 1 (6 & under)', 'M', 2020, null, 'individual', 750000, array['FX','PH','SR','VT','PB','HB']::text[], 10, 10, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('MAG', 'MAG-L1-B', 'Level 1', '7–8 tahun', null, 'Artistik Putra Level 1 (7–8 tahun)', 'Men''s Artistic Level 1 (7–8)', 'M', 2018, 2019, 'individual', 750000, array['FX','PH','SR','VT','PB','HB']::text[], 10, 20, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('MAG', 'MAG-L1-C', 'Level 1', '9 tahun ke atas', null, 'Artistik Putra Level 1 (9 tahun ke atas)', 'Men''s Artistic Level 1 (9 & over)', 'M', null, 2017, 'individual', 750000, array['FX','PH','SR','VT','PB','HB']::text[], 10, 30, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('MAG', 'MAG-L2-A', 'Level 2', '7 tahun ke bawah', null, 'Artistik Putra Level 2 (7 tahun ke bawah)', 'Men''s Artistic Level 2 (7 & under)', 'M', 2019, null, 'individual', 750000, array['FX','PH','SR','VT','PB','HB']::text[], 10, 40, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('MAG', 'MAG-L2-B', 'Level 2', '8–9 tahun', null, 'Artistik Putra Level 2 (8–9 tahun)', 'Men''s Artistic Level 2 (8–9)', 'M', 2017, 2018, 'individual', 750000, array['FX','PH','SR','VT','PB','HB']::text[], 10, 50, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('MAG', 'MAG-L2-C', 'Level 2', '10 tahun ke atas', null, 'Artistik Putra Level 2 (10 tahun ke atas)', 'Men''s Artistic Level 2 (10 & over)', 'M', null, 2016, 'individual', 750000, array['FX','PH','SR','VT','PB','HB']::text[], 10, 60, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('MAG', 'MAG-L3', 'Level 3', 'Usia terbuka', null, 'Artistik Putra Level 3 (usia terbuka)', 'Men''s Artistic Level 3 (open age)', 'M', null, null, 'individual', 750000, array['FX','PH','SR','VT','PB','HB']::text[], 10, 70, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('MAG', 'MAG-L4', 'Level 4', 'Usia terbuka', null, 'Artistik Putra Level 4 (usia terbuka)', 'Men''s Artistic Level 4 (open age)', 'M', null, null, 'individual', 750000, array['FX','PH','SR','VT','PB','HB']::text[], 10, 80, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('MAG', 'MAG-JR', 'Junior', '12–16 tahun', null, 'Artistik Putra Junior (12–16 tahun)', 'Men''s Artistic Junior (12–16)', 'M', 2010, 2014, 'individual', 750000, array['FX','PH','SR','VT','PB','HB']::text[], 10, 90, null, '{"type": "rank", "places": 3, "aa_places": 6, "apparatus_medals": true}'::jsonb, false, false),
  ('WAG', 'WAG-L1-A', 'Level 1', '6 tahun ke bawah', null, 'Artistik Putri Level 1 (6 tahun ke bawah)', 'Women''s Artistic Level 1 (6 & under)', 'F', 2020, null, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 100, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('WAG', 'WAG-L1-B', 'Level 1', '7–8 tahun', null, 'Artistik Putri Level 1 (7–8 tahun)', 'Women''s Artistic Level 1 (7–8)', 'F', 2018, 2019, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 110, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('WAG', 'WAG-L1-C', 'Level 1', '9 tahun ke atas', null, 'Artistik Putri Level 1 (9 tahun ke atas)', 'Women''s Artistic Level 1 (9 & over)', 'F', null, 2017, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 120, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('WAG', 'WAG-L2-A', 'Level 2', '6 tahun ke bawah', null, 'Artistik Putri Level 2 (6 tahun ke bawah)', 'Women''s Artistic Level 2 (6 & under)', 'F', 2020, null, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 130, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('WAG', 'WAG-L2-B', 'Level 2', '7–8 tahun', null, 'Artistik Putri Level 2 (7–8 tahun)', 'Women''s Artistic Level 2 (7–8)', 'F', 2018, 2019, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 140, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('WAG', 'WAG-L2-C', 'Level 2', '9 tahun ke atas', null, 'Artistik Putri Level 2 (9 tahun ke atas)', 'Women''s Artistic Level 2 (9 & over)', 'F', null, 2017, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 150, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('WAG', 'WAG-L3-A', 'Level 3', '9 tahun ke bawah', null, 'Artistik Putri Level 3 (9 tahun ke bawah)', 'Women''s Artistic Level 3 (9 & under)', 'F', 2017, null, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 160, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('WAG', 'WAG-L3-B', 'Level 3', '10 tahun ke atas', null, 'Artistik Putri Level 3 (10 tahun ke atas)', 'Women''s Artistic Level 3 (10 & over)', 'F', null, 2016, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 170, null, '{"type": "rank", "places": 3, "aa_places": 6}'::jsonb, false, false),
  ('WAG', 'WAG-L4-A', 'Level 4', '11 tahun ke bawah', null, 'Artistik Putri Level 4 (11 tahun ke bawah)', 'Women''s Artistic Level 4 (11 & under)', 'F', 2015, null, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 180, null, '{"type": "rank", "places": 3, "aa_places": 6, "apparatus_medals": true, "club_cap": 2}'::jsonb, false, false),
  ('WAG', 'WAG-L4-B', 'Level 4', '12 tahun ke atas', null, 'Artistik Putri Level 4 (12 tahun ke atas)', 'Women''s Artistic Level 4 (12 & over)', 'F', null, 2014, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 190, null, '{"type": "rank", "places": 3, "aa_places": 6, "apparatus_medals": true, "club_cap": 2}'::jsonb, false, false),
  ('WAG', 'WAG-L5-A', 'Level 5', '12 tahun ke bawah', null, 'Artistik Putri Level 5 (12 tahun ke bawah)', 'Women''s Artistic Level 5 (12 & under)', 'F', 2014, null, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 200, null, '{"type": "rank", "places": 3, "aa_places": 6, "apparatus_medals": true, "club_cap": 2}'::jsonb, false, false),
  ('WAG', 'WAG-L5-B', 'Level 5', '13 tahun ke atas', null, 'Artistik Putri Level 5 (13 tahun ke atas)', 'Women''s Artistic Level 5 (13 & over)', 'F', null, 2013, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 210, null, '{"type": "rank", "places": 3, "aa_places": 6, "apparatus_medals": true, "club_cap": 2}'::jsonb, false, false),
  ('WAG', 'WAG-L6-A', 'Level 6', '12 tahun ke bawah', null, 'Artistik Putri Level 6 (12 tahun ke bawah)', 'Women''s Artistic Level 6 (12 & under)', 'F', 2014, null, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 220, null, '{"type": "rank", "places": 3, "aa_places": 6, "apparatus_medals": true, "club_cap": 2}'::jsonb, false, false),
  ('WAG', 'WAG-L6-B', 'Level 6', '13 tahun ke atas', null, 'Artistik Putri Level 6 (13 tahun ke atas)', 'Women''s Artistic Level 6 (13 & over)', 'F', null, 2013, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 230, null, '{"type": "rank", "places": 3, "aa_places": 6, "apparatus_medals": true, "club_cap": 2}'::jsonb, false, false),
  ('WAG', 'WAG-PJ', 'Pre Junior', '11–13 tahun', null, 'Artistik Putri Pre Junior (11–13 tahun)', 'Women''s Artistic Pre Junior (11–13)', 'F', 2013, 2015, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 240, null, '{"type": "rank", "places": 3, "aa_places": 6, "apparatus_medals": true, "club_cap": 2}'::jsonb, false, false),
  ('WAG', 'WAG-JR', 'Junior', '14–15 tahun', null, 'Artistik Putri Junior (14–15 tahun)', 'Women''s Artistic Junior (14–15)', 'F', 2011, 2012, 'individual', 750000, array['VT','UB','BB','FX']::text[], 10, 250, null, '{"type": "rank", "places": 3, "aa_places": 6, "apparatus_medals": true, "club_cap": 2}'::jsonb, false, false),
  ('RG', 'RG-A-KU56', 'KU 5–6', 'Kelahiran 2020–2021', 'Profesional', 'Ritmik Profesional KU 5–6', 'Rhythmic Professional KU 5–6', 'F', 2020, 2021, 'individual', 750000, array['FH','BALL']::text[], null, 260, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-A-KU78', 'KU 7–8', 'Kelahiran 2018–2019', 'Profesional', 'Ritmik Profesional KU 7–8', 'Rhythmic Professional KU 7–8', 'F', 2018, 2019, 'individual', 750000, array['FH','HOOP']::text[], null, 270, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-A-KU910', 'KU 9–10', 'Kelahiran 2016–2017', 'Profesional', 'Ritmik Profesional KU 9–10', 'Rhythmic Professional KU 9–10', 'F', 2016, 2017, 'individual', 750000, array['FH','HOOP','BALL']::text[], null, 280, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-A-KU1112', 'KU 11–12', 'Kelahiran 2014–2015', 'Profesional', 'Ritmik Profesional KU 11–12', 'Rhythmic Professional KU 11–12', 'F', 2014, 2015, 'individual', 750000, array['FH','BALL','CLUBS']::text[], null, 290, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-A-JR', 'Junior', 'Kelahiran 2011–2013', 'Profesional', 'Ritmik Profesional Junior', 'Rhythmic Professional Junior', 'F', 2011, 2013, 'individual', 750000, array['HOOP','BALL','CLUBS','RIBBON']::text[], null, 300, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-B-KU56', 'KU 5–6', 'Kelahiran 2020–2021', 'Amatir', 'Ritmik Amatir KU 5–6', 'Rhythmic Amateur KU 5–6', 'F', 2020, 2021, 'individual', 750000, array['FH','BALL']::text[], null, 310, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-B-KU78', 'KU 7–8', 'Kelahiran 2018–2019', 'Amatir', 'Ritmik Amatir KU 7–8', 'Rhythmic Amateur KU 7–8', 'F', 2018, 2019, 'individual', 750000, array['FH','HOOP']::text[], null, 320, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-B-KU910', 'KU 9–10', 'Kelahiran 2016–2017', 'Amatir', 'Ritmik Amatir KU 9–10', 'Rhythmic Amateur KU 9–10', 'F', 2016, 2017, 'individual', 750000, array['FH','HOOP','BALL']::text[], null, 330, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-B-KU1112', 'KU 11–12', 'Kelahiran 2014–2015', 'Amatir', 'Ritmik Amatir KU 11–12', 'Rhythmic Amateur KU 11–12', 'F', 2014, 2015, 'individual', 750000, array['FH','BALL','CLUBS']::text[], null, 340, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-B-JR', 'Junior', 'Kelahiran 2011–2013', 'Amatir', 'Ritmik Amatir Junior', 'Rhythmic Amateur Junior', 'F', 2011, 2013, 'individual', 750000, array['HOOP','BALL','CLUBS','RIBBON']::text[], null, 350, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('RG', 'RG-C-KU56', 'KU 5–6', 'Kelahiran 2020–2021', 'Priangan', 'Ritmik Priangan KU 5–6', 'Rhythmic Priangan KU 5–6', 'F', 2020, 2021, 'individual', 750000, array['FH','BALL']::text[], null, 360, 'Khusus atlet WNI beralamat di Jawa Barat dari klub di Jawa Barat', '{"type": "rank", "places": 3}'::jsonb, false, true),
  ('RG', 'RG-C-KU78', 'KU 7–8', 'Kelahiran 2018–2019', 'Priangan', 'Ritmik Priangan KU 7–8', 'Rhythmic Priangan KU 7–8', 'F', 2018, 2019, 'individual', 750000, array['FH','HOOP']::text[], null, 370, 'Khusus atlet WNI beralamat di Jawa Barat dari klub di Jawa Barat', '{"type": "rank", "places": 3}'::jsonb, false, true),
  ('RG', 'RG-C-KU910', 'KU 9–10', 'Kelahiran 2016–2017', 'Priangan', 'Ritmik Priangan KU 9–10', 'Rhythmic Priangan KU 9–10', 'F', 2016, 2017, 'individual', 750000, array['FH','HOOP','BALL']::text[], null, 380, 'Khusus atlet WNI beralamat di Jawa Barat dari klub di Jawa Barat', '{"type": "rank", "places": 3}'::jsonb, false, true),
  ('RG', 'RG-C-KU1112', 'KU 11–12', 'Kelahiran 2014–2015', 'Priangan', 'Ritmik Priangan KU 11–12', 'Rhythmic Priangan KU 11–12', 'F', 2014, 2015, 'individual', 750000, array['FH','BALL','CLUBS']::text[], null, 390, 'Khusus atlet WNI beralamat di Jawa Barat dari klub di Jawa Barat', '{"type": "rank", "places": 3}'::jsonb, false, true),
  ('RG', 'RG-C-JR', 'Junior', 'Kelahiran 2011–2013', 'Priangan', 'Ritmik Priangan Junior', 'Rhythmic Priangan Junior', 'F', 2011, 2013, 'individual', 750000, array['HOOP','BALL','CLUBS','RIBBON']::text[], null, 400, 'Khusus atlet WNI beralamat di Jawa Barat dari klub di Jawa Barat', '{"type": "rank", "places": 3}'::jsonb, false, true),
  ('AER', 'AER-JR-IM', 'Junior', '15–17 tahun', null, 'Aerobik Junior Perorangan Putra (IM)', 'Aerobic Junior Individual Men (IM)', 'M', 2009, 2011, 'individual', 300000, array['RTN']::text[], 4, 410, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('AER', 'AER-JR-IW', 'Junior', '15–17 tahun', null, 'Aerobik Junior Perorangan Putri (IW)', 'Aerobic Junior Individual Women (IW)', 'F', 2009, 2011, 'individual', 300000, array['RTN']::text[], 4, 420, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('AER', 'AER-JR-MP', 'Junior', '15–17 tahun', null, 'Aerobik Junior Pasangan Campuran (MP)', 'Aerobic Junior Mixed Pair (MP)', 'X', 2009, 2011, 'pair', 400000, array['RTN']::text[], 4, 430, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('AER', 'AER-YT-IM', 'Youth', '12–14 tahun', null, 'Aerobik Youth Perorangan Putra (IM)', 'Aerobic Youth Individual Men (IM)', 'M', 2012, 2014, 'individual', 300000, array['RTN']::text[], 4, 440, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('AER', 'AER-YT-IW', 'Youth', '12–14 tahun', null, 'Aerobik Youth Perorangan Putri (IW)', 'Aerobic Youth Individual Women (IW)', 'F', 2012, 2014, 'individual', 300000, array['RTN']::text[], 4, 450, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('AER', 'AER-YT-MP', 'Youth', '12–14 tahun', null, 'Aerobik Youth Pasangan Campuran (MP)', 'Aerobic Youth Mixed Pair (MP)', 'X', 2012, 2014, 'pair', 400000, array['RTN']::text[], 4, 460, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('AER', 'AER-ND-IM', 'National Development', '9–11 tahun', null, 'Aerobik National Development Perorangan Putra (IM)', 'Aerobic National Development Individual Men (IM)', 'M', 2015, 2017, 'individual', 300000, array['RTN']::text[], 4, 470, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('AER', 'AER-ND-IW', 'National Development', '9–11 tahun', null, 'Aerobik National Development Perorangan Putri (IW)', 'Aerobic National Development Individual Women (IW)', 'F', 2015, 2017, 'individual', 300000, array['RTN']::text[], 4, 480, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('AER', 'AER-PND-IM', 'Pre National Development', '6–8 tahun', null, 'Aerobik Pre National Development Perorangan Putra (IM)', 'Aerobic Pre National Development Individual Men (IM)', 'M', 2018, 2020, 'individual', 300000, array['RTN']::text[], 4, 490, null, '{"type": "rank", "places": 3}'::jsonb, false, false),
  ('AER', 'AER-PND-IW', 'Pre National Development', '6–8 tahun', null, 'Aerobik Pre National Development Perorangan Putri (IW)', 'Aerobic Pre National Development Individual Women (IW)', 'F', 2018, 2020, 'individual', 300000, array['RTN']::text[], 4, 500, null, '{"type": "rank", "places": 3}'::jsonb, false, false)
on conflict (code) do nothing;

insert into jo.settings (key, value) values
  ('event_name', '"Jabar Open 2026"'::jsonb),
  ('event_year', '2026'::jsonb),
  ('site_url', '"https://gimnastikjabaropen2026.com/"'::jsonb),
  ('registration_open', 'true'::jsonb),
  ('registration_deadline', '"2026-11-30T23:59:59+07:00"'::jsonb),
  ('payment_deadline_label', '"30 November 2026"'::jsonb),
  ('priangan_fee', '150000'::jsonb),
  ('qris_cap', '10000000'::jsonb),
  ('max_athletes', '10'::jsonb),
  ('qris_image_url', 'null'::jsonb),
  ('qris_merchant', '"Jabar Open 2026"'::jsonb),
  ('payment_note', '"Scan QRIS dengan aplikasi bank atau dompet digital apa pun, lalu ketik nominal persis seperti tertera (termasuk tiga digit kode unik)."'::jsonb),
  ('contact_email', '"jabaropen2026@gmail.com"'::jsonb),
  ('pm_email', '""'::jsonb),
  ('team_fee', '650000'::jsonb),
  ('team_max', '6'::jsonb),
  ('team_counting', '4'::jsonb),
  ('team_levels', '{"WAG": ["Level 1", "Level 2", "Level 3", "Level 4", "Level 5", "Level 6"]}'::jsonb),
  ('instagram', '"gimnastikjabar"'::jsonb),
  ('email_guardians', 'true'::jsonb),
  ('venue', '{"name": "Gymnasium Arcamanik", "address": "Jl. Pacuan Kuda No. 15b, Sukamiskin, Arcamanik, Kota Bandung, Jawa Barat 40231"}'::jsonb),
  ('signatories', '[{"name": "Andi Juliandi", "title": "Ketua Pelaksana Jabar Open 2026"}, {"name": "Dika Chrisna Irzandi, S.A.B., M.B.A", "title": "Ketua Gimnastik Indonesia (GI) Jawa Barat", "sig": "assets/img/ttd/dika.png"}]'::jsonb)
on conflict (key) do nothing;
-- =====================================================================
--  KONSOL JURI (/juri/) — penilaian dari lembar kertas, verifikasi,
--  PUBLIC LIVE VIEW, dan simulasi DUMMY.  (16 November 2026)
--
--  Alur nilai:
--    juri menulis di lembar kertas
--    -> Asisten Juri (asjur) mengetik per juri (D, E1..En, A.., PEN) dan "Kirim"
--    -> Verifikator Nilai memeriksa: Verifikasi / Kembalikan / Ubah
--    -> nilai terverifikasi langsung tayang di live.html (tidak resmi)
--    -> TD mengonfirmasi hasil resmi: PDF hasil + publikasi medali (hasil.html)
--
--  Mode:
--    real  : data sungguhan; nilai terverifikasi juga ditulis ke jo.scores (FINAL)
--            sehingga hasil resmi (jo.category_results) memakai nilai yang sama.
--    dummy : simulasi; tidak pernah menyentuh jo.scores / start list asli.
--            Dihapus lewat tombol saat keluar, atau otomatis setelah 2 jam tanpa aktivitas.
-- =====================================================================

-- ---------------------------------------------------------------------
-- Peran & kode akses
-- ---------------------------------------------------------------------
alter table jo.staff drop constraint if exists staff_role_check;
alter table jo.staff add constraint staff_role_check check (role in
  ('owner','superadmin','admin','td','juri','pemantau','bendahara','asjur','verifikator'));
alter table jo.staff add column if not exists disc_group text;          -- ART | RG | AER ; null = semua
alter table jo.staff add column if not exists is_dummy boolean not null default false;
alter table jo.staff drop constraint if exists staff_disc_group_check;
alter table jo.staff add constraint staff_disc_group_check check (disc_group is null or disc_group in ('ART','RG','AER'));
alter table jo.staff_sessions add column if not exists disc_group text;  -- kotak yang dipilih saat masuk /juri/
alter table jo.staff_sessions add column if not exists console text;     -- 'juri' bila masuk dari /juri/

alter table jo.categories add column if not exists td_confirmed_at timestamptz;
alter table jo.categories add column if not exists td_confirmed_by uuid;
alter table jo.categories add column if not exists td_pdf_at timestamptz;

-- ---------------------------------------------------------------------
-- Panel juri: slot isian per disiplin / kategori / alat (bisa tambah-kurang E, dst.)
--   slots: [{key:'E1', comp:'E', label:'E1'}, ...]   comp: D | E | A | PEN
--   e_mode: 'score' (isi nilai E) | 'deduction' (isi pengurangan; E = e_base - rata-rata)
-- ---------------------------------------------------------------------
create table if not exists jo.judge_panels (
  id          serial primary key,
  discipline  text not null references jo.disciplines(code),
  category_id integer references jo.categories(id) on delete cascade,
  apparatus   text,
  slots       jsonb not null,
  e_mode      text not null default 'score' check (e_mode in ('score','deduction')),
  e_base      numeric(6,3) not null default 10,
  updated_at  timestamptz not null default now(),
  updated_by  uuid
);
alter table jo.judge_panels add column if not exists runs integer not null default 1;
alter table jo.judge_panels add column if not exists sheet text not null default 'standar';
alter table jo.judge_panels drop constraint if exists judge_panels_runs_check;
alter table jo.judge_panels add constraint judge_panels_runs_check check (runs between 1 and 3);
alter table jo.judge_panels drop constraint if exists judge_panels_sheet_check;
alter table jo.judge_panels add constraint judge_panels_sheet_check check (sheet in ('standar','artistik'));
create unique index if not exists judge_panels_uq on jo.judge_panels (discipline, coalesce(category_id, 0), coalesce(apparatus, ''));

insert into jo.judge_panels (discipline, slots)
select d, s::jsonb from (values
  ('MAG', '[{"key":"D","comp":"D","label":"D"},{"key":"E1","comp":"E","label":"E1"},{"key":"E2","comp":"E","label":"E2"},{"key":"E3","comp":"E","label":"E3"},{"key":"PEN","comp":"PEN","label":"Pen"}]'),
  ('WAG', '[{"key":"D","comp":"D","label":"D"},{"key":"E1","comp":"E","label":"E1"},{"key":"E2","comp":"E","label":"E2"},{"key":"E3","comp":"E","label":"E3"},{"key":"PEN","comp":"PEN","label":"Pen"}]'),
  ('RG',  '[{"key":"D","comp":"D","label":"D"},{"key":"A1","comp":"A","label":"A1"},{"key":"A2","comp":"A","label":"A2"},{"key":"E1","comp":"E","label":"E1"},{"key":"E2","comp":"E","label":"E2"},{"key":"PEN","comp":"PEN","label":"Pen"}]'),
  ('AER', '[{"key":"A1","comp":"A","label":"A1"},{"key":"A2","comp":"A","label":"A2"},{"key":"E1","comp":"E","label":"E1"},{"key":"E2","comp":"E","label":"E2"},{"key":"D","comp":"D","label":"D"},{"key":"PEN","comp":"PEN","label":"Pen"}]')
) v(d, s)
where not exists (select 1 from jo.judge_panels p where p.discipline = v.d and p.category_id is null and p.apparatus is null);

-- ---------------------------------------------------------------------
-- Lembar nilai digital (satu baris = satu atlet x satu alat x satu mode)
-- ---------------------------------------------------------------------
create table if not exists jo.jscores (
  id           bigserial primary key,
  mode         text not null default 'real' check (mode in ('real','dummy')),
  entry_id     uuid not null references jo.entries(id) on delete cascade,
  apparatus    text not null,
  slots        jsonb not null default '{}'::jsonb,
  d            numeric(7,3),
  e            numeric(7,3),
  a            numeric(7,3),
  pen          numeric(7,3),
  total        numeric(7,3),
  status       text not null default 'draft' check (status in ('draft','submitted','returned','verified')),
  note         text,
  entered_by   uuid,
  entered_at   timestamptz,
  submitted_at timestamptz,
  verified_by  uuid,
  verified_at  timestamptz,
  updated_at   timestamptz not null default now(),
  unique (mode, entry_id, apparatus)
);
create index if not exists jscores_status_idx on jo.jscores (mode, status);
alter table jo.jscores add column if not exists flags jsonb not null default '[]'::jsonb;

-- Lembar Artistik (form kertas): D1/D2, E1–E3, Rerata (otomatis), Pinalti, Nilai Akhir (otomatis);
-- Meja Lompat: 2 lompatan, nilai alat = rata-rata Nilai Akhir kedua lompatan
update jo.judge_panels set sheet = 'artistik' where discipline in ('MAG','WAG') and sheet = 'standar' and category_id is null and apparatus is null;
insert into jo.judge_panels (discipline, apparatus, slots, runs, sheet)
select p.discipline, 'VT', p.slots, 2, 'artistik' from jo.judge_panels p
 where p.discipline in ('MAG','WAG') and p.category_id is null and p.apparatus is null
   and not exists (select 1 from jo.judge_panels x where x.discipline = p.discipline and x.category_id is null and x.apparatus = 'VT');

create table if not exists jo.jscore_log (
  id        bigserial primary key,
  at        timestamptz not null default now(),
  mode      text not null,
  jscore_id bigint,
  entry_id  uuid,
  apparatus text,
  action    text not null,
  old_val   jsonb,
  new_val   jsonb,
  by_staff  uuid,
  reason    text
);
create index if not exists jscore_log_entry_idx on jo.jscore_log (entry_id);

-- Start list simulasi (dummy): urutan sendiri tanpa menyentuh start list asli
create table if not exists jo.sim_order (
  category_id integer not null references jo.categories(id) on delete cascade,
  entry_id    uuid not null references jo.entries(id) on delete cascade,
  group_no    integer,
  start_order integer,
  primary key (category_id, entry_id)
);

-- Layar (TV di venue & tampilan publik)
create table if not exists jo.live_screens (
  id          serial primary key,
  mode        text not null default 'real' check (mode in ('real','dummy')),
  name        text not null,
  category_id integer references jo.categories(id) on delete set null,
  view        text not null default 'aa' check (view in ('aa','app','rotate')),
  apparatus   text,
  layout      integer not null default 1 check (layout between 1 and 3),
  cam1        text,
  cam2        text,
  first_n     integer not null default 6 check (first_n between 3 and 14),
  next_n      integer not null default 10 check (next_n between 3 and 14),
  page_secs   integer not null default 8 check (page_secs between 4 and 60),
  active      boolean not null default false,
  sort        integer not null default 0,
  vkey        text not null default jo.rand_code(10),
  updated_at  timestamptz not null default now(),
  updated_by  uuid
);

-- ---------------------------------------------------------------------
-- Pembantu
-- ---------------------------------------------------------------------
create or replace function jo.disc_group_of(p_disc text) returns text
language sql immutable set search_path = '' as $$
  select case when p_disc in ('MAG','WAG') then 'ART' else p_disc end
$$;

create or replace function jo.group_discs(p_group text) returns text[]
language sql immutable set search_path = '' as $$
  select case p_group when 'ART' then array['MAG','WAG'] when 'RG' then array['RG'] when 'AER' then array['AER']
              else array['MAG','WAG','RG','AER'] end
$$;

-- Batas disiplin: kolom discipline (lama) dan disc_group (konsol juri)
create or replace function jo.check_discipline(st jo.staff, p_disc text) returns void
language plpgsql stable set search_path = '' as $$
begin
  if st.role in ('admin','td','juri','pemantau','asjur','verifikator') and st.discipline is not null and st.discipline <> p_disc then
    raise exception 'Kode akses Anda hanya untuk disiplin %.', st.discipline using hint = 'ERR_FORBIDDEN', errcode = '42501';
  end if;
  if st.disc_group is not null and jo.disc_group_of(p_disc) <> st.disc_group then
    raise exception 'Kode akses Anda hanya untuk disiplin %.',
      case st.disc_group when 'ART' then 'Artistik' when 'RG' then 'Ritmik' else 'Aerobik' end using hint = 'ERR_FORBIDDEN', errcode = '42501';
  end if;
end $$;

create or replace function jo.staff_json(st jo.staff) returns jsonb
language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'id', st.id, 'name', st.name, 'role', st.role, 'discipline', st.discipline,
    'apparatus', st.apparatus, 'components', st.components, 'code_hint', st.code_hint,
    'active', st.active, 'note', st.note, 'created_at', st.created_at, 'last_login_at', st.last_login_at, 'phone', st.phone,
    'access_windows', st.access_windows, 'window', jo.staff_window(st),
    'disc_group', st.disc_group, 'is_dummy', st.is_dummy)
$$;

-- Kirim sinyal ke semua layar live (Supabase Realtime, kanal publik "jo-live")
create or replace function jo.live_ping(p_mode text default 'real') returns void
language plpgsql volatile security definer set search_path = '' as $$
begin
  perform realtime.send(jsonb_build_object('mode', p_mode, 't', extract(epoch from now())), 'tick', 'jo-live', false);
exception when others then null;   -- sinyal gagal tidak boleh menggagalkan penyimpanan nilai
end $$;

-- Panel yang berlaku untuk satu kategori + alat
create or replace function jo.panel_for(p_cat integer, p_app text) returns jo.judge_panels
language sql stable set search_path = '' as $$
  select p.* from jo.judge_panels p join jo.categories c on c.id = p_cat
   where p.discipline = c.discipline
     and (p.category_id is null or p.category_id = c.id)
     and (p.apparatus is null or p.apparatus = p_app)
   order by (p.category_id is not null) desc, (p.apparatus is not null) desc
   limit 1
$$;

-- Hitung D/E/A/PEN/total dari slot. D, E, A = rata-rata (>=4 juri: buang tertinggi & terendah);
-- PEN = jumlah. Mode 'deduction': E = e_base - rata-rata pengurangan.
create or replace function jo.calc_slots(p jo.judge_panels, s jsonb) returns jsonb
language plpgsql stable set search_path = '' as $$
-- D, E, A = rata-rata isian komponennya (>=4 isian: tertinggi & terendah dibuang); PEN = jumlah.
-- Mode 'deduction': E = e_base - rata-rata pengurangan.
-- Lembar 'artistik': E disebut Rerata dan Nilai Akhir = D + Rerata - Pinalti; keduanya otomatis tetapi boleh
-- diisi manual (kunci RERATA / AKHIR) dan setiap isian manual dicatat sebagai flag.
-- runs > 1 (Meja Lompat): kunci lompatan ke-2 diberi akhiran @2; nilai alat = rata-rata Nilai Akhir semua lompatan.
declare r integer; nruns integer := greatest(coalesce(p.runs, 1), 1); sfx text; sl jsonb; v numeric; ov numeric;
  dv numeric[]; ev numeric[]; av numeric[]; pv numeric[]; have_r integer;
  d numeric; e_auto numeric; e numeric; a numeric; pen numeric; ak_auto numeric; ak numeric;
  runs jsonb := '[]'::jsonb; flags jsonb := '[]'::jsonb; n_have integer := 0; n_need integer := 0;
  sd numeric := 0; se numeric := 0; sa numeric := 0; sp numeric := 0; st numeric := 0; nr integer := 0;
  any_a boolean := false; any_d boolean := false; any_e boolean := false;
begin
  for r in 1..nruns loop
    sfx := case when r = 1 then '' else '@' || r end;
    dv := null; ev := null; av := null; pv := null; have_r := 0;
    for sl in select * from jsonb_array_elements(coalesce(p.slots, '[]'::jsonb)) loop
      if sl->>'comp' <> 'PEN' then n_need := n_need + 1; end if;
      v := nullif(s->>((sl->>'key') || sfx), '')::numeric;
      if v is null then continue; end if;
      n_have := n_have + 1; have_r := have_r + 1;
      case sl->>'comp'
        when 'D' then dv := dv || v; when 'E' then ev := ev || v;
        when 'A' then av := av || v; when 'PEN' then pv := pv || v; else null;
      end case;
    end loop;
    d := jo.trimmed_mean(dv); a := jo.trimmed_mean(av); e_auto := jo.trimmed_mean(ev);
    if e_auto is not null and p.e_mode = 'deduction' then e_auto := round(p.e_base - e_auto, 3); end if;
    pen := coalesce((select round(sum(x), 3) from unnest(pv) x), 0);
    e := e_auto;
    if p.sheet = 'artistik' then
      ov := nullif(s->>('RERATA' || sfx), '')::numeric;
      if ov is not null then
        e := ov; have_r := have_r + 1;
        if ov is distinct from e_auto then
          flags := flags || jsonb_build_object('field', 'RERATA', 'run', r, 'auto', e_auto, 'manual', ov);
        end if;
      end if;
    end if;
    ak_auto := case when have_r = 0 then null else round(coalesce(d,0) + coalesce(e,0) + coalesce(a,0) - pen, 3) end;
    ak := ak_auto;
    if p.sheet = 'artistik' then
      ov := nullif(s->>('AKHIR' || sfx), '')::numeric;
      if ov is not null then
        ak := ov;
        if ov is distinct from ak_auto then
          flags := flags || jsonb_build_object('field', 'AKHIR', 'run', r, 'auto', ak_auto, 'manual', ov);
        end if;
      end if;
    end if;
    runs := runs || jsonb_build_object('run', r, 'd', d, 'e_auto', e_auto, 'e', e, 'a', a, 'pen', pen, 'akhir_auto', ak_auto, 'akhir', ak);
    if ak is not null then
      nr := nr + 1; st := st + ak; sp := sp + pen;
      if d is not null then any_d := true; sd := sd + d; end if;
      if e is not null then any_e := true; se := se + e; end if;
      if a is not null then any_a := true; sa := sa + a; end if;
    end if;
  end loop;
  return jsonb_build_object(
    'd', case when any_d then round(sd / nr, 3) end,
    'e', case when any_e then round(se / nr, 3) end,
    'a', case when any_a then round(sa / nr, 3) end,
    'pen', case when nr > 0 then round(sp / nr, 3) else 0 end,
    'total', case when nr = nruns then round(st / nr, 3) end,
    'partial', case when nr > 0 then round(st / nr, 3) end,
    'runs', runs, 'flags', flags, 'filled', n_have, 'slots_total', n_need * nruns);
end $$;

-- Kunci isian yang sah untuk satu panel (termasuk lompatan ke-2 dan isian manual Rerata / Nilai Akhir)
create or replace function jo.panel_keys(p jo.judge_panels) returns text[]
language sql stable set search_path = '' as $$
  select array_agg(k) from (
    select (sl->>'key') || case when r = 1 then '' else '@' || r end as k
      from generate_series(1, greatest(coalesce(p.runs,1),1)) r cross join jsonb_array_elements(coalesce(p.slots,'[]'::jsonb)) sl
    union all
    select f || case when r = 1 then '' else '@' || r end
      from generate_series(1, greatest(coalesce(p.runs,1),1)) r cross join unnest(array['RERATA','AKHIR']) f where p.sheet = 'artistik'
  ) q
$$;

-- ---------------------------------------------------------------------
-- Simulasi: aktivitas & penghapusan otomatis
-- ---------------------------------------------------------------------
create or replace function jo.sim_touch() returns void
language sql volatile set search_path = '' as $$
  insert into jo.settings (key, value, updated_at) values ('sim_last_activity', to_jsonb(now()), now())
  on conflict (key) do update set value = excluded.value, updated_at = now();
$$;

create or replace function jo.sim_wipe(p_by uuid, p_reason text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare n integer;
begin
  select count(*) into n from jo.jscores where mode = 'dummy';
  delete from jo.jscores where mode = 'dummy';
  delete from jo.jscore_log where mode = 'dummy';
  delete from jo.sim_order where true;
  update jo.live_screens set active = false where mode = 'dummy';
  insert into jo.settings (key, value, updated_at) values ('live_dummy_on', 'false'::jsonb, now())
  on conflict (key) do update set value = 'false'::jsonb, updated_at = now();
  delete from jo.staff_sessions ss using jo.staff s where s.id = ss.staff_id and s.is_dummy and ss.uid <> coalesce(auth.uid(), '00000000-0000-0000-0000-000000000000'::uuid);
  perform jo.log(p_by, 'simulasi_dihapus', 'sim', null, jsonb_build_object('nilai', n, 'alasan', p_reason));
  perform jo.live_ping('dummy');
  return jsonb_build_object('ok', true, 'deleted', n);
end $$;

-- dipanggil di awal fungsi konsol juri & live: hapus simulasi yang menganggur > 2 jam
create or replace function jo.sim_autowipe() returns void
language plpgsql volatile security definer set search_path = '' as $$
declare last timestamptz;
begin
  select (value #>> '{}')::timestamptz into last from jo.settings where key = 'sim_last_activity';
  if last is not null and last < now() - interval '2 hours'
     and (exists (select 1 from jo.jscores where mode = 'dummy') or exists (select 1 from jo.sim_order)
          or coalesce(jo.setting_bool('live_dummy_on'), false)) then
    perform jo.sim_wipe(null, 'otomatis: 2 jam tanpa aktivitas');
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Akses konsol juri
-- ---------------------------------------------------------------------
create or replace function jo.require_judging(p_roles text[] default null) returns jo.staff
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_staff(coalesce(p_roles, array['owner','superadmin','td','asjur','verifikator','pemantau']));
  if st.is_dummy then
    perform jo.sim_touch();
    update jo.staff_sessions set expires_at = now() + interval '2 hours' where uid = auth.uid();
  end if;
  return st;
end $$;

-- Mode dari kode akses: dummy -> 'dummy', selain itu 'real'
create or replace function jo.mode_of(st jo.staff) returns text
language sql immutable set search_path = '' as $$
  select case when st.is_dummy then 'dummy' else 'real' end
$$;

create or replace function public.console_juri_login(p_code text, p_group text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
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
  if st.role not in ('owner','superadmin','td','asjur','verifikator','pemantau') then
    insert into jo.login_attempts (uid, ok) values (v_uid, false);
    return jsonb_build_object('ok', false, 'message', 'Kode ini untuk konsol panitia, bukan konsol juri. Konsol juri memakai kode Asisten Juri, Verifikator Nilai, atau TD.');
  end if;
  if (st.disc_group is not null and st.disc_group <> v_group)
     or (st.discipline is not null and jo.disc_group_of(st.discipline) <> v_group) then
    insert into jo.login_attempts (uid, ok) values (v_uid, false);
    return jsonb_build_object('ok', false, 'message', 'Kode ini untuk disiplin ' ||
      case coalesce(st.disc_group, jo.disc_group_of(st.discipline)) when 'ART' then 'Artistik' when 'RG' then 'Ritmik' else 'Aerobik' end
      || '. Pilih kotak disiplin yang sesuai.');
  end if;
  insert into jo.login_attempts (uid, ok) values (v_uid, true);
  insert into jo.staff_sessions (uid, staff_id, expires_at, disc_group, console)
  values (v_uid, st.id, now() + case when st.is_dummy then interval '2 hours' else interval '14 hours' end, v_group, 'juri')
  on conflict (uid) do update set staff_id = excluded.staff_id, created_at = now(), expires_at = excluded.expires_at,
    disc_group = excluded.disc_group, console = 'juri';
  update jo.staff set last_login_at = now() where id = st.id;
  if st.is_dummy then perform jo.sim_touch(); end if;
  perform jo.log(st.id, 'masuk_konsol_juri', 'staff', st.id::text, jsonb_build_object('disiplin', v_group));
  return jsonb_build_object('ok', true, 'staff', jo.staff_json(st) || jsonb_build_object('group', v_group));
end $$;

create or replace function public.console_juri_me() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; g text;
begin
  perform jo.sim_autowipe();
  select * into st from jo.current_staff();
  if st.id is null then return null; end if;
  select disc_group into g from jo.staff_sessions where uid = auth.uid() and console = 'juri';
  if g is null or st.role not in ('owner','superadmin','td','asjur','verifikator','pemantau') then return null; end if;
  return jo.staff_json(st) || jsonb_build_object('group', g,
    'live_dummy_on', coalesce(jo.setting_bool('live_dummy_on'), false),
    'live_public_on', coalesce(jo.setting_bool('live_public_on'), true));
end $$;

-- Keluar. Kode dummy bisa sekaligus menghapus SEMUA data simulasi.
create or replace function public.console_juri_logout(p_wipe boolean default false) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  select * into st from jo.current_staff();
  if st.id is not null and coalesce(p_wipe, false) and (st.is_dummy or st.role in ('owner','superadmin')) then
    perform jo.sim_wipe(st.id, 'keluar dan hapus simulasi');
  end if;
  delete from jo.staff_sessions where uid = auth.uid();
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.console_sim_wipe() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_judging();
  if not (st.is_dummy or st.role in ('owner','superadmin')) then
    raise exception 'Hanya kode dummy, owner, atau superadmin yang bisa menghapus simulasi.' using hint = 'ERR_FORBIDDEN';
  end if;
  return jo.sim_wipe(st.id, 'tombol hapus simulasi');
end $$;

-- ---------------------------------------------------------------------
-- Kategori & atlet untuk penilaian (mode real: start list asli; dummy: start list simulasi)
-- ---------------------------------------------------------------------
create or replace function public.console_j_categories() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; g text; v_mode text;
begin
  st := jo.require_judging();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  v_mode := jo.mode_of(st);
  return jsonb_build_object(
    'mode', v_mode,
    'disciplines', (select coalesce(jsonb_agg(jsonb_build_object('code', d.code, 'name', d.name_id, 'apparatus', d.apparatus) order by d.sort), '[]'::jsonb)
                      from jo.disciplines d where d.code = any(jo.group_discs(g))),
    'categories', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', c.id, 'code', c.code, 'discipline', c.discipline, 'name', c.name_id, 'level', c.level,
        'apparatus', c.apparatus, 'startlist_published', c.startlist_published,
        'results_published', c.results_published, 'td_confirmed_at', c.td_confirmed_at, 'exhibition', c.exhibition,
        'paid', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id
                  where e.category_id = c.id and e.status = 'aktif' and s.status = 'lunas'),
        'pending', (select count(*) from jo.jscores j join jo.entries e on e.id = j.entry_id
                     where e.category_id = c.id and j.mode = v_mode and j.status = 'submitted'),
        'verified', (select count(*) from jo.jscores j join jo.entries e on e.id = j.entry_id
                     where e.category_id = c.id and j.mode = v_mode and j.status = 'verified')
      ) order by c.sort, c.id), '[]'::jsonb)
      from jo.categories c where c.active and c.discipline = any(jo.group_discs(g))));
end $$;

create or replace function jo.entry_name_mode(p_entry uuid, p_mode text) returns text
language sql stable set search_path = '' as $$
  select string_agg(a.full_name || case when p_mode = 'dummy' then ' – DUMMY TEST' else '' end, ' & ' order by a.sort, a.full_name)
    from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id where ea.entry_id = p_entry
$$;

-- Lembar penilaian satu kategori (semua alat) untuk asjur / verifikator / TD
create or replace function public.console_j_sheet(p_category integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories; v_mode text;
begin
  st := jo.require_judging();
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  v_mode := jo.mode_of(st);
  return jsonb_build_object(
    'mode', v_mode, 'role', st.role,
    'category', jsonb_build_object('id', c.id, 'name', c.name_id, 'discipline', c.discipline, 'apparatus', c.apparatus,
       'startlist_published', c.startlist_published, 'results_published', c.results_published,
       'td_confirmed_at', c.td_confirmed_at, 'exhibition', c.exhibition),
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
        'scores', (select coalesce(jsonb_object_agg(j.apparatus, jsonb_build_object(
              'id', j.id, 'slots', j.slots, 'flags', j.flags, 'd', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total,
              'status', j.status, 'note', j.note, 'updated_at', j.updated_at,
              'entered_by', (select name from jo.staff where id = j.entered_by),
              'verified_by', (select name from jo.staff where id = j.verified_by), 'verified_at', j.verified_at)), '{}'::jsonb)
            from jo.jscores j where j.entry_id = e.id and j.mode = v_mode)
      ) order by case when v_mode = 'dummy' then so.group_no else e.group_no end nulls last,
                 case when v_mode = 'dummy' then so.start_order else e.start_order end nulls last, e.created_at), '[]'::jsonb)
      from jo.entries e join jo.submissions s on s.id = e.submission_id
      left join jo.sim_order so on so.entry_id = e.id and so.category_id = c.id
      where e.category_id = c.id and e.status in ('aktif','dns') and s.status = 'lunas'));
end $$;

-- ---------------------------------------------------------------------
-- Simpan / kirim / verifikasi / kembalikan / batalkan
-- p_action: 'draft' | 'submit' | 'unsubmit' | 'verify' | 'return' | 'correct' | 'unverify' | 'clear'
-- ---------------------------------------------------------------------
-- 04/12/2026: kotak nilai yang masih kosong (D, E, A; Pen boleh kosong). Lembar artistik: Rerata manual
-- menggantikan kotak E lompatan itu, Nilai Akhir manual menggantikan semua kotak lompatan itu.
create or replace function jo.slots_missing(p jo.judge_panels, s jsonb) returns text[]
language plpgsql immutable set search_path = '' as $$
declare r integer; nruns integer := greatest(coalesce(p.runs, 1), 1); sfx text; sl jsonb; art boolean := p.sheet = 'artistik';
  man_e boolean; man_ak boolean; out text[] := '{}';
begin
  for r in 1..nruns loop
    sfx := case when r = 1 then '' else '@' || r end;
    man_e := art and nullif(trim(coalesce(s->>('RERATA' || sfx), '')), '') is not null;
    man_ak := art and nullif(trim(coalesce(s->>('AKHIR' || sfx), '')), '') is not null;
    if man_ak then continue; end if;
    for sl in select * from jsonb_array_elements(coalesce(p.slots, '[]'::jsonb)) loop
      if sl->>'comp' = 'PEN' then continue; end if;
      if sl->>'comp' = 'E' and man_e then continue; end if;
      if nullif(trim(coalesce(s->>((sl->>'key') || sfx), '')), '') is null then
        out := out || (coalesce(sl->>'label', sl->>'key') || case when nruns > 1 then ' (lompatan ' || r || ')' else '' end);
      end if;
    end loop;
  end loop;
  return out;
end $$;

create or replace function public.console_j_save(p_entry uuid, p_apparatus text, p_slots jsonb, p_action text, p_note text default null)
returns jsonb language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; e jo.entries; c jo.categories; s jo.submissions; j jo.jscores; pnl jo.judge_panels;
  v_mode text; v_app text := upper(trim(p_apparatus)); v_act text := lower(coalesce(p_action,'draft'));
  v_slots jsonb; calc jsonb; old jsonb; k text; vv text; n numeric; is_ver boolean; is_asj boolean; v_status text;
begin
  st := jo.require_judging(array['owner','superadmin','asjur','verifikator']);
  v_mode := jo.mode_of(st);
  is_ver := st.role in ('owner','superadmin','verifikator');
  is_asj := st.role in ('owner','superadmin','asjur');
  select * into e from jo.entries where id = p_entry;
  if e.id is null then raise exception 'Atlet tidak ditemukan.'; end if;
  select * into c from jo.categories where id = e.category_id;
  perform jo.check_discipline(st, c.discipline);
  select * into s from jo.submissions where id = e.submission_id;
  if s.status <> 'lunas' or e.status <> 'aktif' then raise exception 'Atlet ini belum lunas atau tidak aktif (DNS).'; end if;
  if not (v_app = any(c.apparatus)) then raise exception 'Alat % tidak ada di kategori ini.', v_app; end if;
  if v_mode = 'real' and c.results_published and v_act <> 'draft' and st.role not in ('owner','superadmin') then
    raise exception 'Hasil kategori ini sudah dikonfirmasi TD dan dipublikasikan. Minta superadmin menarik publikasi untuk koreksi.';
  end if;
  pnl := jo.panel_for(c.id, v_app);

  select * into j from jo.jscores where mode = v_mode and entry_id = e.id and apparatus = v_app for update;
  old := case when j.id is null then null else jsonb_build_object('slots', j.slots, 'total', j.total, 'status', j.status, 'flags', j.flags) end;

  -- bersihkan slot: hanya kunci di panel, angka 0..40
  v_slots := coalesce(j.slots, '{}'::jsonb);
  if p_slots is not null and jsonb_typeof(p_slots) = 'object' then
    v_slots := '{}'::jsonb;
    for k, vv in select key, value #>> '{}' from jsonb_each(p_slots) loop
      if not (k = any(jo.panel_keys(pnl))) then continue; end if;
      vv := replace(trim(coalesce(vv,'')), ',', '.');
      if vv = '' then continue; end if;
      begin n := vv::numeric; exception when others then raise exception 'Nilai % tidak valid: %', k, vv; end;
      if n < 0 or n > 40 then raise exception 'Nilai % harus antara 0 dan 40.', k; end if;
      v_slots := v_slots || jsonb_build_object(k, round(n, 3));
    end loop;
  end if;
  calc := jo.calc_slots(pnl, v_slots);
  v_status := coalesce(j.status, 'draft');

  if v_act in ('draft','submit') then
    if not is_asj and not (is_ver and v_status <> 'verified') then raise exception 'Hanya asisten juri yang mengisi nilai.' using hint = 'ERR_FORBIDDEN'; end if;
    if v_status in ('submitted','verified') and not is_ver then
      raise exception 'Nilai ini sudah % ke verifikator. Tarik kembali dulu untuk mengubah.', case v_status when 'verified' then 'diverifikasi' else 'dikirim' end;
    end if;
    if v_status = 'verified' then raise exception 'Nilai sudah diverifikasi. Gunakan Koreksi.'; end if;
    if v_act = 'submit' and cardinality(jo.slots_missing(pnl, v_slots)) > 0 then
      raise exception 'Isian belum lengkap: %. Lengkapi semua kotak sebelum mengirim.', array_to_string(jo.slots_missing(pnl, v_slots), ', ');
    end if;
    if v_act = 'submit' and (calc->>'total') is null then
      raise exception '%', case when (calc->>'partial') is not null then 'Isi semua lompatan sebelum mengirim.' else 'Isi nilai dulu sebelum mengirim.' end;
    end if;
    v_status := case when v_act = 'submit' then 'submitted' else case when v_status = 'returned' then 'returned' else 'draft' end end;
  elsif v_act = 'unsubmit' then
    if v_status <> 'submitted' then raise exception 'Nilai tidak sedang menunggu verifikasi.'; end if;
    v_status := 'draft'; v_slots := j.slots; calc := jo.calc_slots(pnl, v_slots);
  elsif v_act in ('verify','correct') then
    if not is_ver then raise exception 'Hanya verifikator nilai yang bisa memverifikasi.' using hint = 'ERR_FORBIDDEN'; end if;
    if cardinality(jo.slots_missing(pnl, v_slots)) > 0 then
      raise exception 'Isian belum lengkap: %. Lengkapi semua kotak sebelum verifikasi.', array_to_string(jo.slots_missing(pnl, v_slots), ', ');
    end if;
    if (calc->>'total') is null then raise exception '%', case when (calc->>'partial') is not null then 'Isi semua lompatan sebelum verifikasi.' else 'Nilai masih kosong.' end; end if;
    if v_act = 'correct' and v_status = 'verified' and length(trim(coalesce(p_note,''))) < 3 then
      raise exception 'Tulis alasan koreksi.';
    end if;
    v_status := 'verified';
  elsif v_act = 'return' then
    if not is_ver then raise exception 'Hanya verifikator nilai yang bisa mengembalikan.' using hint = 'ERR_FORBIDDEN'; end if;
    if length(trim(coalesce(p_note,''))) < 2 then raise exception 'Tulis catatan untuk asisten juri.'; end if;
    v_status := 'returned'; v_slots := coalesce(j.slots, v_slots); calc := jo.calc_slots(pnl, v_slots);
  elsif v_act = 'unverify' then
    if not is_ver then raise exception 'Hanya verifikator nilai.' using hint = 'ERR_FORBIDDEN'; end if;
    if length(trim(coalesce(p_note,''))) < 3 then raise exception 'Tulis alasan membatalkan verifikasi.'; end if;
    v_status := 'submitted'; v_slots := j.slots; calc := jo.calc_slots(pnl, v_slots);
  elsif v_act = 'clear' then
    if j.id is null then return jsonb_build_object('ok', true); end if;
    if j.status = 'verified' and length(trim(coalesce(p_note,''))) < 3 then raise exception 'Tulis alasan menghapus nilai terverifikasi.'; end if;
    if not is_ver and j.status in ('submitted','verified') then raise exception 'Nilai yang sudah dikirim hanya bisa dihapus verifikator.'; end if;
    delete from jo.jscores where id = j.id;
    if v_mode = 'real' then delete from jo.scores where entry_id = e.id and apparatus = v_app and component = 'FINAL'; end if;
    insert into jo.jscore_log (mode, jscore_id, entry_id, apparatus, action, old_val, new_val, by_staff, reason)
    values (v_mode, j.id, e.id, v_app, 'hapus', old, null, st.id, nullif(trim(coalesce(p_note,'')),''));
    if j.status = 'verified' then perform jo.live_ping(v_mode); end if;
    return jsonb_build_object('ok', true, 'score', null);
  else
    raise exception 'Tindakan tidak dikenal.';
  end if;

  if j.id is null then
    insert into jo.jscores (mode, entry_id, apparatus) values (v_mode, e.id, v_app) returning * into j;
  end if;
  update jo.jscores set
    slots = v_slots, d = (calc->>'d')::numeric, e = (calc->>'e')::numeric, a = (calc->>'a')::numeric,
    pen = (calc->>'pen')::numeric, total = (calc->>'total')::numeric, status = v_status, flags = coalesce(calc->'flags', '[]'::jsonb),
    note = case when v_act = 'return' then trim(p_note) when v_act in ('submit','verify','correct') then null else note end,
    entered_by = case when v_act in ('draft','submit') then st.id else entered_by end,
    entered_at = case when v_act in ('draft','submit') then now() else entered_at end,
    submitted_at = case when v_act = 'submit' then now() else submitted_at end,
    verified_by = case when v_status = 'verified' then st.id when v_act in ('unverify','return') then null else verified_by end,
    verified_at = case when v_status = 'verified' then now() when v_act in ('unverify','return') then null else verified_at end,
    updated_at = now()
  where id = j.id returning * into j;

  insert into jo.jscore_log (mode, jscore_id, entry_id, apparatus, action, old_val, new_val, by_staff, reason)
  values (v_mode, j.id, e.id, v_app,
    case v_act when 'draft' then 'simpan' when 'submit' then 'kirim' when 'unsubmit' then 'tarik' when 'verify' then 'verifikasi'
               when 'correct' then 'koreksi' when 'return' then 'kembalikan' when 'unverify' then 'batal_verifikasi' end,
    old, jsonb_build_object('slots', j.slots, 'total', j.total, 'status', j.status, 'flags', j.flags), st.id, nullif(trim(coalesce(p_note,'')),''));

  -- mode real: nilai terverifikasi menjadi nilai akhir alat (dipakai hasil resmi)
  if v_mode = 'real' then
    if j.status = 'verified' then
      delete from jo.scores where entry_id = e.id and apparatus = v_app and component = 'FINAL' and staff_id <> st.id;
      insert into jo.scores (entry_id, apparatus, component, staff_id, value) values (e.id, v_app, 'FINAL', st.id, j.total)
      on conflict (entry_id, apparatus, component, staff_id) do update set value = excluded.value, updated_at = now();
      insert into jo.score_log (entry_id, apparatus, component, judge_id, old_value, new_value, changed_by, action, reason)
      values (e.id, v_app, 'FINAL', st.id, (old->>'total')::numeric, j.total, st.id,
              case when v_act = 'correct' then 'koreksi_verifikator' else 'verifikasi' end, nullif(trim(coalesce(p_note,'')),''));
    elsif old is not null and old->>'status' = 'verified' then
      delete from jo.scores where entry_id = e.id and apparatus = v_app and component = 'FINAL';
      insert into jo.score_log (entry_id, apparatus, component, judge_id, old_value, new_value, changed_by, action, reason)
      values (e.id, v_app, 'FINAL', st.id, (old->>'total')::numeric, null, st.id, 'batal_verifikasi', nullif(trim(coalesce(p_note,'')),''));
    end if;
  end if;
  if j.status = 'verified' or (old is not null and old->>'status' = 'verified') then perform jo.live_ping(v_mode); end if;

  return jsonb_build_object('ok', true, 'score', jsonb_build_object('id', j.id, 'slots', j.slots, 'flags', j.flags, 'd', j.d, 'e', j.e, 'a', j.a,
    'pen', j.pen, 'total', j.total, 'status', j.status, 'note', j.note, 'updated_at', j.updated_at,
    'verified_by', (select name from jo.staff where id = j.verified_by), 'verified_at', j.verified_at,
    'entered_by', (select name from jo.staff where id = j.entered_by)));
end $$;

-- Antrean verifikator: semua yang dikirim (dan dikembalikan) di disiplin sesi ini
create or replace function public.console_j_queue() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; g text; v_mode text;
begin
  st := jo.require_judging();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  v_mode := jo.mode_of(st);
  return (select coalesce(jsonb_agg(jsonb_build_object(
      'id', j.id, 'entry_id', j.entry_id, 'apparatus', j.apparatus, 'slots', j.slots, 'flags', j.flags,
      'd', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total, 'status', j.status, 'note', j.note,
      'submitted_at', j.submitted_at, 'updated_at', j.updated_at,
      'entered_by', (select name from jo.staff where id = j.entered_by),
      'name', jo.entry_name_mode(e.id, v_mode), 'club', jo.entry_club_label(e.id),
      'category_id', c.id, 'category', c.name_id, 'discipline', c.discipline,
      'panel', to_jsonb(jo.panel_for(c.id, j.apparatus))
    ) order by j.submitted_at nulls last, j.updated_at), '[]'::jsonb)
    from jo.jscores j join jo.entries e on e.id = j.entry_id join jo.categories c on c.id = e.category_id
    where j.mode = v_mode and j.status in ('submitted','returned') and c.discipline = any(jo.group_discs(g))
      and (st.discipline is null or c.discipline = st.discipline));
end $$;

create or replace function public.console_j_log(p_category integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories; v_mode text;
begin
  st := jo.require_judging();
  select * into c from jo.categories where id = p_category;
  perform jo.check_discipline(st, c.discipline);
  v_mode := jo.mode_of(st);
  return (select coalesce(jsonb_agg(jsonb_build_object('at', l.at, 'action', l.action, 'apparatus', l.apparatus,
      'name', jo.entry_name_mode(l.entry_id, v_mode), 'old', l.old_val, 'new', l.new_val,
      'by', (select name from jo.staff where id = l.by_staff), 'reason', l.reason) order by l.at desc), '[]'::jsonb)
    from (select * from jo.jscore_log where mode = v_mode and entry_id in (select id from jo.entries where category_id = c.id)
          order by at desc limit 300) l);
end $$;

-- ---------------------------------------------------------------------
-- Panel juri (tambah/hapus slot E, dst.)
-- ---------------------------------------------------------------------
create or replace function public.console_j_panels() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; g text;
begin
  st := jo.require_judging();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  return (select coalesce(jsonb_agg(to_jsonb(p) || jsonb_build_object('category', (select name_id from jo.categories where id = p.category_id))
            order by p.discipline, p.category_id nulls first, p.apparatus nulls first), '[]'::jsonb)
            from jo.judge_panels p where p.discipline = any(jo.group_discs(g)));
end $$;

create or replace function public.console_j_panel_save(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_disc text := upper(p->>'discipline'); v_cat integer := nullif(p->>'category_id','')::integer;
  v_app text := nullif(upper(coalesce(p->>'apparatus','')),''); sl jsonb; out jsonb := '[]'::jsonb; keys text[] := '{}'; k text;
begin
  st := jo.require_judging(array['owner','superadmin','verifikator','td']);
  if st.is_dummy then raise exception 'Kode dummy tidak bisa mengubah panel juri.' using hint = 'ERR_FORBIDDEN'; end if;
  perform jo.check_discipline(st, v_disc);
  if v_cat is not null and not exists (select 1 from jo.categories where id = v_cat and discipline = v_disc) then raise exception 'Kategori tidak cocok dengan disiplin.'; end if;
  if p->>'delete' = 'true' then
    if v_cat is null and v_app is null then raise exception 'Panel dasar disiplin tidak bisa dihapus.'; end if;
    delete from jo.judge_panels where discipline = v_disc and coalesce(category_id,0) = coalesce(v_cat,0) and coalesce(apparatus,'') = coalesce(v_app,'');
    perform jo.log(st.id, 'panel_juri_dihapus', 'panel', v_disc || ':' || coalesce(v_cat::text,'*') || ':' || coalesce(v_app,'*'), p);
    return public.console_j_panels();
  end if;
  if jsonb_typeof(p->'slots') <> 'array' or jsonb_array_length(p->'slots') = 0 then raise exception 'Panel harus punya minimal satu isian.'; end if;
  if jsonb_array_length(p->'slots') > 20 then raise exception 'Maksimal 20 isian.'; end if;
  for sl in select * from jsonb_array_elements(p->'slots') loop
    k := upper(regexp_replace(coalesce(sl->>'key',''), '[^A-Za-z0-9]', '', 'g'));
    if k = '' then raise exception 'Kode isian kosong.'; end if;
    if k = any(keys) then raise exception 'Kode isian % dobel.', k; end if;
    if coalesce(sl->>'comp','') not in ('D','E','A','PEN') then raise exception 'Komponen isian % harus D, E, A, atau PEN.', k; end if;
    keys := keys || k;
    out := out || jsonb_build_object('key', k, 'comp', sl->>'comp', 'label', coalesce(nullif(trim(sl->>'label'),''), k));
  end loop;
  insert into jo.judge_panels (discipline, category_id, apparatus, slots, e_mode, e_base, runs, sheet, updated_at, updated_by)
  values (v_disc, v_cat, v_app, out, coalesce(nullif(p->>'e_mode',''), 'score'), coalesce(nullif(p->>'e_base','')::numeric, 10),
          least(greatest(coalesce(nullif(p->>'runs','')::integer, 1), 1), 3), coalesce(nullif(p->>'sheet',''), 'standar'), now(), st.id)
  on conflict (discipline, coalesce(category_id, 0), coalesce(apparatus, ''))
  do update set slots = excluded.slots, e_mode = excluded.e_mode, e_base = excluded.e_base, runs = excluded.runs, sheet = excluded.sheet,
    updated_at = now(), updated_by = st.id;
  perform jo.log(st.id, 'panel_juri_diubah', 'panel', v_disc || ':' || coalesce(v_cat::text,'*') || ':' || coalesce(v_app,'*'), p);
  return public.console_j_panels();
end $$;

-- ---------------------------------------------------------------------
-- Start list simulasi (kode dummy)
-- ---------------------------------------------------------------------
create or replace function public.console_sim_startlist_save(p_category integer, p_rows jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories; r jsonb;
begin
  st := jo.require_judging(array['owner','superadmin','asjur','verifikator','td']);
  if not st.is_dummy and st.role not in ('owner','superadmin') then raise exception 'Start list simulasi hanya untuk kode dummy.'; end if;
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  delete from jo.sim_order where category_id = c.id;
  for r in select * from jsonb_array_elements(coalesce(p_rows,'[]'::jsonb)) loop
    insert into jo.sim_order (category_id, entry_id, group_no, start_order)
    select c.id, e.id, nullif(r->>'group_no','')::integer, nullif(r->>'start_order','')::integer
      from jo.entries e where e.id = (r->>'entry_id')::uuid and e.category_id = c.id
    on conflict do nothing;
  end loop;
  perform jo.sim_touch();
  return jsonb_build_object('ok', true);
end $$;

create or replace function public.console_sim_draw(p_category integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_judging(array['owner','superadmin','asjur','verifikator','td']);
  if not st.is_dummy and st.role not in ('owner','superadmin') then raise exception 'Start list simulasi hanya untuk kode dummy.'; end if;
  select * into c from jo.categories where id = p_category;
  perform jo.check_discipline(st, c.discipline);
  delete from jo.sim_order where category_id = c.id;
  insert into jo.sim_order (category_id, entry_id, group_no, start_order)
  select c.id, e.id, 1, row_number() over (order by random())
    from jo.entries e join jo.submissions s on s.id = e.submission_id
   where e.category_id = c.id and e.status = 'aktif' and s.status = 'lunas';
  perform jo.sim_touch();
  return jsonb_build_object('ok', true);
end $$;

-- ---------------------------------------------------------------------
-- Layar live: kelola dari konsol juri
-- ---------------------------------------------------------------------
create or replace function public.console_live_screens() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_mode text;
begin
  st := jo.require_judging();
  v_mode := jo.mode_of(st);
  return jsonb_build_object(
    'mode', v_mode,
    'can_edit', st.role in ('owner','superadmin','td','verifikator') or st.is_dummy,
    'can_public', st.role in ('owner','superadmin'),
    'dummy_on', coalesce(jo.setting_bool('live_dummy_on'), false),
    'public_on', coalesce(jo.setting_bool('live_public_on'), true),
    'ticker', coalesce(jo.setting_text('live_ticker'), ''),
    'ticker_dummy', coalesce(jo.setting_text('live_ticker_dummy'), ''),
    'screens', (select coalesce(jsonb_agg(to_jsonb(x) || jsonb_build_object(
        'category', (select name_id from jo.categories where id = x.category_id),
        'discipline', (select discipline from jo.categories where id = x.category_id)) order by x.mode, x.sort, x.id), '[]'::jsonb)
      from jo.live_screens x where x.mode = v_mode or st.role in ('owner','superadmin')));
end $$;

create or replace function public.console_live_screen_save(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_mode text; x jo.live_screens; v_id integer := nullif(p->>'id','')::integer; v_cat integer := nullif(p->>'category_id','')::integer;
begin
  st := jo.require_judging();
  if not (st.role in ('owner','superadmin','td','verifikator') or st.is_dummy) then raise exception 'Peran Anda tidak bisa mengatur layar.' using hint = 'ERR_FORBIDDEN'; end if;
  v_mode := coalesce(nullif(p->>'mode',''), jo.mode_of(st));
  if st.is_dummy then v_mode := 'dummy'; end if;
  if v_mode not in ('real','dummy') then raise exception 'Mode layar tidak dikenal.'; end if;
  if v_cat is not null then perform jo.check_discipline(st, (select discipline from jo.categories where id = v_cat)); end if;
  if v_id is not null then
    select * into x from jo.live_screens where id = v_id for update;
    if x.id is null then raise exception 'Layar tidak ditemukan.'; end if;
    if x.mode <> jo.mode_of(st) and st.role not in ('owner','superadmin') then raise exception 'Layar ini bukan untuk mode Anda.'; end if;
    if p->>'delete' = 'true' then
      delete from jo.live_screens where id = x.id;
      perform jo.live_ping(x.mode);
      return public.console_live_screens();
    end if;
  end if;
  if length(trim(coalesce(p->>'name',''))) < 1 then raise exception 'Isi nama layar.'; end if;
  if v_id is null then
    insert into jo.live_screens (mode, name) values (v_mode, trim(p->>'name')) returning * into x;
  end if;
  update jo.live_screens set
    name = trim(p->>'name'),
    category_id = v_cat,
    view = coalesce(nullif(p->>'view',''), view),
    apparatus = nullif(upper(coalesce(p->>'apparatus','')),''),
    layout = coalesce(nullif(p->>'layout','')::integer, layout),
    cam1 = nullif(trim(coalesce(p->>'cam1','')),''),
    cam2 = nullif(trim(coalesce(p->>'cam2','')),''),
    first_n = coalesce(nullif(p->>'first_n','')::integer, first_n),
    next_n = coalesce(nullif(p->>'next_n','')::integer, next_n),
    page_secs = coalesce(nullif(p->>'page_secs','')::integer, page_secs),
    active = coalesce((p->>'active')::boolean, active),
    sort = coalesce(nullif(p->>'sort','')::integer, sort),
    updated_at = now(), updated_by = st.id
  where id = x.id;
  if not st.is_dummy then perform jo.log(st.id, 'layar_diubah', 'screen', x.id::text, p); end if;
  perform jo.live_ping(x.mode);
  return public.console_live_screens();
end $$;

create or replace function public.console_live_settings(p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff;
begin
  st := jo.require_judging();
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
  perform jo.live_ping('real'); perform jo.live_ping('dummy');
  return public.console_live_screens();
end $$;

-- ---------------------------------------------------------------------
-- TD: konfirmasi hasil resmi
--   step 'pdf'    : catat bahwa PDF hasil sudah dibuat & diperiksa
--   step 'publish': konfirmasi TD + publikasikan hasil & medali (hasil.html)
--   step 'revoke' : tarik publikasi (owner/superadmin)
-- ---------------------------------------------------------------------
create or replace function public.console_td_confirm(p_category integer, p_step text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; c jo.categories; v_pending integer;
begin
  st := jo.require_judging(array['owner','superadmin','td']);
  if st.is_dummy then raise exception 'Kode dummy tidak bisa mengonfirmasi hasil resmi.' using hint = 'ERR_FORBIDDEN'; end if;
  select * into c from jo.categories where id = p_category for update;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  if p_step = 'pdf' then
    update jo.categories set td_pdf_at = now() where id = c.id;
    perform jo.log(st.id, 'td_pdf_hasil', 'category', c.id::text);
  elsif p_step = 'publish' then
    select count(*) into v_pending from jo.jscores j join jo.entries e on e.id = j.entry_id
     where e.category_id = c.id and j.mode = 'real' and j.status in ('draft','submitted','returned');
    if v_pending > 0 then raise exception 'Masih ada % nilai yang belum diverifikasi di kategori ini.', v_pending; end if;
    if c.td_pdf_at is null then raise exception 'Buat dan periksa PDF hasil dulu sebelum konfirmasi.'; end if;
    update jo.categories set td_confirmed_at = now(), td_confirmed_by = st.id, results_published = true,
      results_published_at = now(), scores_locked = true where id = c.id;
    perform jo.log(st.id, 'td_konfirmasi_hasil', 'category', c.id::text);
  elsif p_step = 'revoke' then
    if st.role not in ('owner','superadmin') then raise exception 'Menarik hasil resmi hanya bisa dilakukan superadmin.'; end if;
    update jo.categories set td_confirmed_at = null, td_confirmed_by = null, td_pdf_at = null, results_published = false,
      results_published_at = null, scores_locked = false where id = c.id;
    perform jo.log(st.id, 'td_hasil_ditarik', 'category', c.id::text);
  else
    raise exception 'Langkah tidak dikenal.';
  end if;
  return public.console_td_results(c.id);
end $$;

-- Data hasil untuk PDF & layar TD (mode real, resmi). Termasuk rincian D/E/A/Pen per alat.
create or replace function public.console_td_results(p_category integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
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
    'detail', (select coalesce(jsonb_object_agg(j.entry_id::text || ':' || j.apparatus,
                 jsonb_build_object('d', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total, 'status', j.status, 'flags', j.flags)), '{}'::jsonb)
               from jo.jscores j join jo.entries e on e.id = j.entry_id where e.category_id = c.id and j.mode = 'real'),
    'pending', (select count(*) from jo.jscores j join jo.entries e on e.id = j.entry_id
                 where e.category_id = c.id and j.mode = 'real' and j.status <> 'verified'),
    'signatories', jo.setting('signatories'),
    'roster', jo.roster_map(array(select distinct x.session_id from jo.entries x where x.category_id = c.id and x.session_id is not null)),
    'sessions', (select coalesce(jsonb_agg(jsonb_build_object('id', ss.id, 'name', ss.name, 'day', ss.day, 'start_time', ss.start_time) order by ss.day, ss.start_time), '[]'::jsonb)
                 from jo.sessions ss where ss.id in (select distinct x.session_id from jo.entries x where x.category_id = c.id)));
end $$;

-- ---------------------------------------------------------------------
-- PUBLIC LIVE VIEW
-- ---------------------------------------------------------------------
create or replace function public.public_live_index() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare v_dummy boolean;
begin
  perform jo.sim_autowipe();
  v_dummy := coalesce(jo.setting_bool('live_dummy_on'), false);
  return jsonb_build_object(
    'public_on', coalesce(jo.setting_bool('live_public_on'), true),
    'dummy_on', v_dummy,
    'screens', (select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'mode', x.mode, 'name', x.name,
        'category', c.name_id, 'discipline', c.discipline) order by x.mode, x.sort, x.id), '[]'::jsonb)
      from jo.live_screens x left join jo.categories c on c.id = x.category_id
      where x.active and (x.mode = 'real' or v_dummy)));
end $$;

-- Satu layar: konfigurasi + papan peringkat. p_key = kunci layar venue (prioritas; tidak ikut jeda publik)
create or replace function public.public_live_feed(p_screen integer, p_key text default null) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare x jo.live_screens; c jo.categories; venue boolean; v_dummy boolean; apps jsonb; rows jsonb;
begin
  select * into x from jo.live_screens where id = p_screen;
  if x.id is null then return jsonb_build_object('missing', true); end if;
  venue := p_key is not null and p_key = x.vkey;
  v_dummy := coalesce(jo.setting_bool('live_dummy_on'), false);
  if not venue and not coalesce(jo.setting_bool('live_public_on'), true) then
    return jsonb_build_object('paused', true);
  end if;
  if not x.active or (x.mode = 'dummy' and not v_dummy) then
    return jsonb_build_object('off', true, 'name', x.name, 'mode', x.mode);
  end if;
  select * into c from jo.categories where id = x.category_id;

  select coalesce(jsonb_agg(jsonb_build_object('code', a->>'code', 'name', a->>'id') order by array_position(c.apparatus, a->>'code')), '[]'::jsonb)
    into apps from jo.disciplines d cross join jsonb_array_elements(d.apparatus) a
   where d.code = c.discipline and (a->>'code') = any(c.apparatus);

  with e as (
    select en.id from jo.entries en join jo.submissions s on s.id = en.submission_id
     where en.category_id = c.id and en.status = 'aktif' and s.status = 'lunas' and not en.team_only
  ), j as (
    select j.* from jo.jscores j join e on e.id = j.entry_id where j.mode = x.mode and j.status = 'verified'
  ), per as (
    select e.id,
      jsonb_object_agg(j.apparatus, jsonb_build_object('d', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total,
        'at', extract(epoch from j.verified_at))) filter (where j.id is not null) as apps,
      sum(j.d) as d, sum(j.e) as e, sum(j.a) as a, sum(j.pen) as pen, round(sum(j.total), 3) as total,
      max(extract(epoch from j.verified_at)) as last_at, count(j.id) as n
    from e left join j on j.entry_id = e.id group by e.id
  )
  select coalesce(jsonb_agg(jsonb_build_object(
      'id', per.id,
      'name', jo.entry_name_mode(per.id, x.mode),
      'club', jo.entry_club_label(per.id),
      'photo', (select a.photo_path from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
                 where ea.entry_id = per.id order by a.sort limit 1),
      'apps', per.apps, 'd', per.d, 'e', per.e, 'a', per.a, 'pen', per.pen, 'total', per.total,
      'n', per.n, 'last_at', per.last_at)), '[]'::jsonb)
    into rows from per where per.n > 0;

  return jsonb_build_object(
    'screen', jsonb_build_object('id', x.id, 'name', x.name, 'mode', x.mode, 'view', x.view, 'apparatus', x.apparatus,
      'layout', x.layout, 'cam1', x.cam1, 'cam2', x.cam2, 'first_n', x.first_n, 'next_n', x.next_n, 'page_secs', x.page_secs),
    'venue', venue,
    'category', case when c.id is null then null else jsonb_build_object('id', c.id, 'name', c.name_id, 'discipline', c.discipline,
       'competitors', (select count(*) from jo.entries en join jo.submissions s on s.id = en.submission_id
                        where en.category_id = c.id and en.status = 'aktif' and s.status = 'lunas' and not en.team_only)) end,
    'apparatus', apps,
    'rows', rows,
    'ticker', case when x.mode = 'dummy' then coalesce(nullif(jo.setting_text('live_ticker_dummy'),''), jo.setting_text('live_ticker'))
                   else jo.setting_text('live_ticker') end,
    'now', extract(epoch from now()));
end $$;

-- Pas foto atlet lunas boleh dibaca layar live (izin publikasi dari panitia, 16 Nov 2026)
create or replace function public.jo_live_photo(p_name text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from jo.athletes a join jo.submissions s on s.id = a.submission_id
                  where a.photo_path = p_name and s.status = 'lunas')
$$;
grant execute on function public.jo_live_photo(text) to anon, authenticated;

drop policy if exists "jo: live baca pas foto" on storage.objects;
create policy "jo: live baca pas foto" on storage.objects
  for select to anon, authenticated
  using (bucket_id = 'dokumen' and public.jo_live_photo(name));

create index if not exists athletes_photo_idx on jo.athletes (photo_path);

-- Konsol juri boleh membaca start list & hasil yang sudah ada (peran baru)
-- (fungsi lama memakai jo.require_staff dengan daftar peran; diperluas di bawah)

-- ---------------------------------------------------------------------
-- Peran baru boleh membaca daftar kategori (dipakai kerangka konsol)
-- ---------------------------------------------------------------------
create or replace function public.console_categories(p_discipline text default null) returns jsonb
language plpgsql stable security definer set search_path = '' as $$
declare st jo.staff; d text;
begin
  st := jo.require_staff(array['owner','superadmin','admin','juri','td','pemantau','asjur','verifikator']);
  d := coalesce(st.discipline, nullif(p_discipline,''));
  return jsonb_build_object(
    'disciplines', (select coalesce(jsonb_agg(to_jsonb(x) order by x.sort), '[]'::jsonb) from jo.disciplines x
                     where (d is null or x.code = d) and (st.disc_group is null or x.code = any(jo.group_discs(st.disc_group)))),
    'team_levels', coalesce(jo.setting('team_levels'), '{}'::jsonb),
    'categories', (select coalesce(jsonb_agg(to_jsonb(c) || jsonb_build_object(
        'registered', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id where e.category_id = c.id and e.status = 'aktif' and s.status <> 'dibatalkan'),
        'paid', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id where e.category_id = c.id and e.status = 'aktif' and s.status = 'lunas'),
        'priangan', (select count(*) from jo.entries e join jo.submissions s on s.id = e.submission_id where e.category_id = c.id and e.status = 'aktif' and s.status = 'lunas' and e.priangan_status = 'disetujui'),
        'delegations', (select count(distinct coalesce(s.club_id::text, s.id::text)) from jo.entries e join jo.submissions s on s.id = e.submission_id where e.category_id = c.id and e.status = 'aktif' and s.status = 'lunas')
      ) order by c.sort, c.id), '[]'::jsonb) from jo.categories c
      where (d is null or c.discipline = d) and (st.disc_group is null or c.discipline = any(jo.group_discs(st.disc_group))))
  );
end $$;

-- ---------------------------------------------------------------------
-- Kode akses: Asisten Juri, Verifikator Nilai, kode DUMMY (dibuat di konsol utama)
-- ---------------------------------------------------------------------
create or replace function jo.staff_create(st jo.staff, p jsonb) returns jsonb
language plpgsql volatile set search_path = '' as $$
declare v_code text; v_role text := p->>'role'; x jo.staff; v_group text := nullif(upper(coalesce(p->>'disc_group','')),'');
  v_dummy boolean := coalesce((p->>'is_dummy')::boolean, false);
begin
  if v_role not in ('superadmin','admin','td','juri','pemantau','bendahara','asjur','verifikator') then raise exception 'Peran tidak dikenal.'; end if;
  if v_role = 'superadmin' and st.role <> 'owner' then raise exception 'Hanya owner yang bisa membuat kode superadmin.'; end if;
  if length(trim(coalesce(p->>'name',''))) < 2 then raise exception 'Isi nama pemegang kode.'; end if;
  if nullif(p->>'discipline','') is not null and not exists (select 1 from jo.disciplines where code = p->>'discipline') then
    raise exception 'Disiplin tidak dikenal.';
  end if;
  if v_group is not null and v_group not in ('ART','RG','AER') then raise exception 'Kelompok disiplin tidak dikenal.'; end if;
  if v_dummy and v_role not in ('asjur','verifikator') then raise exception 'Kode dummy hanya untuk Asisten Juri atau Verifikator Nilai.'; end if;
  if v_dummy then v_group := null; end if;   -- kode dummy: satu kode untuk semua disiplin (18 Nov 2026)
  if v_role in ('asjur','verifikator') and not v_dummy and v_group is null and nullif(p->>'discipline','') is null then
    raise exception 'Pilih disiplin untuk kode ini (Artistik, Ritmik, atau Aerobik).';
  end if;
  v_code := jo.new_staff_code();
  insert into jo.staff (name, role, discipline, apparatus, components, code_hash, code_hint, note, created_by, phone, access_windows, disc_group, is_dummy)
  values (trim(p->>'name'), v_role, case when v_role in ('asjur','verifikator') then null else nullif(p->>'discipline','') end,
    case when jsonb_typeof(p->'apparatus') = 'array' and jsonb_array_length(p->'apparatus') > 0
         then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'apparatus') a) end,
    case when jsonb_typeof(p->'components') = 'array' and jsonb_array_length(p->'components') > 0
         then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'components') a) end,
    jo.sha256(jo.norm_code(v_code)), right(v_code, 4), nullif(trim(coalesce(p->>'note','')),''), st.id,
    nullif(regexp_replace(coalesce(p->>'phone',''), '[^0-9+]', '', 'g'), ''),
    case when v_role = 'juri' then jo.norm_windows(p->'access_windows') end,
    case when v_role in ('asjur','verifikator') and not v_dummy then coalesce(v_group, jo.disc_group_of(nullif(p->>'discipline',''))) end,
    v_dummy)
  returning * into x;
  perform jo.log(st.id, 'kode_dibuat', 'staff', x.id::text, jsonb_build_object('name', x.name, 'role', x.role, 'discipline', x.discipline, 'disc_group', x.disc_group, 'dummy', x.is_dummy));
  return jsonb_build_object('staff', jo.staff_json(x), 'code', v_code);
end $$;

create or replace function public.console_staff_update(p_id uuid, p jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; x jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into x from jo.staff where id = p_id for update;
  if x.id is null then raise exception 'Kode tidak ditemukan.'; end if;
  if x.role = 'owner' and st.role <> 'owner' then raise exception 'Kode owner tidak bisa diubah.'; end if;
  if x.role = 'superadmin' and st.role <> 'owner' then raise exception 'Hanya owner yang bisa mengubah kode superadmin.'; end if;
  if x.role = 'owner' and coalesce((p->>'active')::boolean, true) = false then raise exception 'Kode owner tidak bisa dinonaktifkan.'; end if;
  if p ? 'disc_group' and nullif(upper(p->>'disc_group'),'') is not null and upper(p->>'disc_group') not in ('ART','RG','AER') then
    raise exception 'Kelompok disiplin tidak dikenal.';
  end if;
  update jo.staff set
    name = coalesce(nullif(trim(p->>'name'),''), name),
    active = coalesce((p->>'active')::boolean, active),
    discipline = case when x.role in ('asjur','verifikator') then null when p ? 'discipline' then nullif(p->>'discipline','') else discipline end,
    apparatus = case when p ? 'apparatus' then
        case when jsonb_typeof(p->'apparatus') = 'array' and jsonb_array_length(p->'apparatus') > 0
             then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'apparatus') a) end
      else apparatus end,
    components = case when p ? 'components' then
        case when jsonb_typeof(p->'components') = 'array' and jsonb_array_length(p->'components') > 0
             then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'components') a) end
      else components end,
    note = case when p ? 'note' then nullif(trim(p->>'note'),'') else note end,
    phone = case when p ? 'phone' then nullif(regexp_replace(coalesce(p->>'phone',''), '[^0-9+]', '', 'g'), '') else phone end,
    access_windows = case when x.role <> 'juri' then null when p ? 'access_windows' then jo.norm_windows(p->'access_windows') else access_windows end,
    disc_group = case when x.is_dummy then null when x.role in ('asjur','verifikator') and p ? 'disc_group' then coalesce(nullif(upper(p->>'disc_group'),''), disc_group) else disc_group end
  where id = x.id;
  if coalesce((p->>'active')::boolean, true) = false then
    delete from jo.staff_sessions where staff_id = x.id;
  end if;
  perform jo.log(st.id, 'kode_diubah', 'staff', x.id::text, p);
  return public.console_staff_list();
end $$;

-- Hapus kode: kode yang pernah memverifikasi / mengisi lembar nilai tidak bisa dihapus (kecuali dummy)
create or replace function jo.staff_has_jwork(p_id uuid) returns boolean
language sql stable set search_path = '' as $$
  select exists (select 1 from jo.jscore_log where by_staff = p_id and mode = 'real')
$$;


-- ---------------------------------------------------------------------
-- Ganti disiplin tanpa keluar (owner, superadmin, TD tanpa batas disiplin)
-- ---------------------------------------------------------------------
create or replace function public.console_juri_switch(p_group text) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; v_group text := upper(coalesce(p_group,''));
begin
  st := jo.require_judging();
  if not (st.role in ('owner','superadmin','td') or st.is_dummy) then raise exception 'Peran Anda tidak bisa mengganti disiplin.' using hint = 'ERR_FORBIDDEN'; end if;
  if v_group not in ('ART','RG','AER') then raise exception 'Disiplin tidak dikenal.'; end if;
  if st.disc_group is not null or st.discipline is not null then
    raise exception 'Kode Anda terkunci pada satu disiplin.' using hint = 'ERR_FORBIDDEN';
  end if;
  update jo.staff_sessions set disc_group = v_group where uid = auth.uid();
  perform jo.log(st.id, 'ganti_disiplin_konsol_juri', 'staff', st.id::text, jsonb_build_object('disiplin', v_group));
  return public.console_juri_me();
end $$;

-- ---------------------------------------------------------------------
-- Log konsol juri (owner, superadmin): riwayat nilai + aktivitas konsol juri
-- ---------------------------------------------------------------------
create or replace function public.console_j_audit(p_kind text default 'nilai', p_mode text default 'real', p_limit integer default 300)
returns jsonb language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; g text; v_lim integer := least(greatest(coalesce(p_limit, 300), 20), 1000);
begin
  st := jo.require_judging(array['owner','superadmin']);
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  if p_kind = 'nilai' then
    return (select coalesce(jsonb_agg(x order by (x->>'at') desc), '[]'::jsonb) from (
      select jsonb_build_object('at', l.at, 'action', l.action, 'apparatus', l.apparatus, 'mode', l.mode,
        'name', jo.entry_name_mode(l.entry_id, l.mode), 'category', c.name_id,
        'old', l.old_val->>'total', 'new', l.new_val->>'total', 'status', l.new_val->>'status', 'flags', l.new_val->'flags',
        'by', s.name, 'role', s.role, 'reason', l.reason) x
      from jo.jscore_log l join jo.entries e on e.id = l.entry_id join jo.categories c on c.id = e.category_id
      left join jo.staff s on s.id = l.by_staff
      where l.mode = coalesce(nullif(p_mode,''), 'real') and c.discipline = any(jo.group_discs(g))
      order by l.at desc limit v_lim) q);
  end if;
  return (select coalesce(jsonb_agg(x order by (x->>'at') desc), '[]'::jsonb) from (
    select jsonb_build_object('at', a.at, 'action', a.action, 'target_type', a.target_type, 'target_id', a.target_id,
      'detail', a.detail, 'by', s.name, 'role', s.role, 'dummy', s.is_dummy) x
    from jo.audit a left join jo.staff s on s.id = a.staff_id
    where a.action in ('masuk_konsol_juri','ganti_disiplin_konsol_juri','panel_juri_diubah','panel_juri_dihapus','layar_diubah',
                       'simulasi_dihapus','simulasi_tayang','simulasi_disembunyikan','live_publik_dibuka','live_publik_dijeda',
                       'td_pdf_hasil','td_konfirmasi_hasil','td_hasil_ditarik')
    order by a.at desc limit v_lim) q);
end $$;


-- =====================================================================
--  PETUGAS & PANEL JURI per sesi + alat (17 November 2026)
--  posisi: SEAT:<kunci panel> (D, E1..), KETUA, ASJUR, VERIF, TD (alat '*'), X:<n> (posisi tambahan)
-- =====================================================================
create table if not exists jo.judge_roster (
  id          bigserial primary key,
  session_id  integer not null references jo.sessions(id) on delete cascade,
  apparatus   text not null default '*',
  position    text not null,
  label       text,
  person_name text not null,
  person_ref  text,
  sort        integer not null default 0,
  updated_at  timestamptz not null default now(),
  updated_by  uuid,
  unique (session_id, apparatus, position)
);
revoke all on table jo.judge_roster from public;
do $$ begin execute 'revoke all on table jo.judge_roster from anon, authenticated'; execute 'revoke all on sequence jo.judge_roster_id_seq from anon, authenticated'; exception when others then null; end $$;

-- kursi juri dari panel dasar disiplin untuk satu alat (tanpa Pen)
create or replace function jo.roster_seats(p_disc text, p_app text) returns jsonb
language sql stable set search_path = '' as $$
  select coalesce(jsonb_agg(jsonb_build_object('position', 'SEAT:' || (sl->>'key'),
      'label', case when p.sheet = 'artistik' and sl->>'comp' = 'D' and upper(sl->>'label') = 'D' then 'D1/D2' else sl->>'label' end)
      order by o), '[]'::jsonb)
  from (select * from jo.judge_panels where discipline = p_disc and category_id is null and (apparatus = p_app or apparatus is null)
         order by (apparatus is not null) desc limit 1) p
  cross join lateral jsonb_array_elements(p.slots) with ordinality as x(sl, o)
  where sl->>'comp' <> 'PEN'
$$;

-- peta nama per sesi: {session_id: {apparatus: {position: name}}}
create or replace function jo.roster_map(p_sessions integer[]) returns jsonb
language sql stable set search_path = '' as $$
  select coalesce(jsonb_object_agg(sid, m), '{}'::jsonb) from (
    select session_id::text sid, jsonb_object_agg(apparatus, pm) m from (
      select session_id, apparatus, jsonb_object_agg(position, jsonb_build_object('name', person_name, 'label', label, 'sort', sort)) pm
        from jo.judge_roster where session_id = any(p_sessions) group by session_id, apparatus) a
    group by session_id) b
$$;

create or replace function public.console_roster_sessions() returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; g text;
begin
  st := jo.require_judging();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  return jsonb_build_object(
    'can_edit', st.role in ('owner','superadmin','td') and not st.is_dummy,
    'sessions', (select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'name', s.name, 'day', s.day, 'start_time', s.start_time,
        'discipline', s.discipline, 'filled', (select count(*) from jo.judge_roster r where r.session_id = s.id),
        'categories', (select string_agg(distinct c.name_id, ', ') from jo.entries e join jo.categories c on c.id = e.category_id where e.session_id = s.id))
      order by s.day nulls last, s.start_time nulls last, s.sort, s.id), '[]'::jsonb)
      from jo.sessions s where s.discipline = any(jo.group_discs(g))));
end $$;

create or replace function public.console_roster_get(p_session integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.sessions;
begin
  st := jo.require_judging();
  select * into s from jo.sessions where id = p_session;
  if s.id is null then raise exception 'Sesi tidak ditemukan.'; end if;
  perform jo.check_discipline(st, s.discipline);
  return jsonb_build_object(
    'session', to_jsonb(s),
    'can_edit', st.role in ('owner','superadmin','td') and not st.is_dummy,
    'apparatus', (select coalesce(jsonb_agg(jsonb_build_object('code', a->>'code', 'name', a->>'id', 'seats', jo.roster_seats(s.discipline, a->>'code')) order by o), '[]'::jsonb)
                    from jo.disciplines d cross join jsonb_array_elements(d.apparatus) with ordinality x(a, o) where d.code = s.discipline),
    'rows', (select coalesce(jsonb_agg(jsonb_build_object('apparatus', r.apparatus, 'position', r.position, 'label', r.label,
               'name', r.person_name, 'ref', r.person_ref, 'sort', r.sort) order by r.apparatus, r.sort, r.id), '[]'::jsonb)
             from jo.judge_roster r where r.session_id = s.id),
    'people', (select coalesce(jsonb_agg(distinct jsonb_build_object('name', n, 'src', src)), '[]'::jsonb) from (
        select j.full_name n, 'juri' src from jo.jury_applications j
         where j.status = 'disetujui' and (j.disciplines is null or s.discipline = any(j.disciplines) or jo.disc_group_of(s.discipline) = any(j.disciplines))
        union
        select x.name, x.role from jo.staff x
         where x.active and not x.is_dummy and x.role in ('juri','asjur','verifikator','td')
           and (x.discipline is null or x.discipline = s.discipline) and (x.disc_group is null or x.disc_group = jo.disc_group_of(s.discipline))
      ) q),
    'others', (select coalesce(jsonb_agg(jsonb_build_object('id', o.id, 'name', o.name, 'day', o.day, 'start_time', o.start_time) order by o.day, o.start_time, o.id), '[]'::jsonb)
               from jo.sessions o where o.discipline = s.discipline and o.id <> s.id and exists (select 1 from jo.judge_roster r where r.session_id = o.id)));
end $$;

create or replace function public.console_roster_save(p_session integer, p_rows jsonb) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; s jo.sessions; r jsonb; n integer := 0; i integer := 0;
begin
  st := jo.require_judging(array['owner','superadmin','td']);
  if st.is_dummy then raise exception 'Kode dummy tidak bisa mengubah petugas.' using hint = 'ERR_FORBIDDEN'; end if;
  select * into s from jo.sessions where id = p_session for update;
  if s.id is null then raise exception 'Sesi tidak ditemukan.'; end if;
  perform jo.check_discipline(st, s.discipline);
  delete from jo.judge_roster where session_id = s.id;
  for r in select * from jsonb_array_elements(coalesce(p_rows, '[]'::jsonb)) loop
    i := i + 1;
    if length(trim(coalesce(r->>'name',''))) = 0 or length(trim(coalesce(r->>'position',''))) = 0 then continue; end if;
    insert into jo.judge_roster (session_id, apparatus, position, label, person_name, person_ref, sort, updated_by)
    values (s.id, coalesce(nullif(upper(trim(r->>'apparatus')),''), '*'), left(trim(r->>'position'), 40),
            left(nullif(trim(coalesce(r->>'label','')),''), 60), left(trim(r->>'name'), 120), nullif(r->>'ref',''), i, st.id)
    on conflict (session_id, apparatus, position) do update set label = excluded.label, person_name = excluded.person_name,
      person_ref = excluded.person_ref, sort = excluded.sort, updated_at = now(), updated_by = st.id;
    n := n + 1;
  end loop;
  perform jo.log(st.id, 'petugas_juri_disimpan', 'session', s.id::text, jsonb_build_object('sesi', s.name, 'jumlah', n));
  return public.console_roster_get(s.id);
end $$;

create or replace function public.console_roster_copy(p_from integer, p_to integer) returns jsonb
language plpgsql volatile security definer set search_path = '' as $$
declare st jo.staff; a jo.sessions; b jo.sessions;
begin
  st := jo.require_judging(array['owner','superadmin','td']);
  if st.is_dummy then raise exception 'Kode dummy tidak bisa mengubah petugas.' using hint = 'ERR_FORBIDDEN'; end if;
  select * into a from jo.sessions where id = p_from; select * into b from jo.sessions where id = p_to;
  if a.id is null or b.id is null then raise exception 'Sesi tidak ditemukan.'; end if;
  perform jo.check_discipline(st, b.discipline);
  if a.discipline <> b.discipline then raise exception 'Hanya bisa menyalin dari sesi disiplin yang sama.'; end if;
  delete from jo.judge_roster where session_id = b.id;
  insert into jo.judge_roster (session_id, apparatus, position, label, person_name, person_ref, sort, updated_by)
  select b.id, apparatus, position, label, person_name, person_ref, sort, st.id from jo.judge_roster where session_id = a.id;
  perform jo.log(st.id, 'petugas_juri_disalin', 'session', b.id::text, jsonb_build_object('dari', a.name, 'ke', b.name));
  return public.console_roster_get(b.id);
end $$;

revoke all on function jo.roster_seats(text, text) from public;
revoke all on function jo.roster_map(integer[]) from public;
revoke all on function public.console_roster_sessions() from public, anon;
revoke all on function public.console_roster_get(integer) from public, anon;
revoke all on function public.console_roster_save(integer, jsonb) from public, anon;
revoke all on function public.console_roster_copy(integer, integer) from public, anon;
grant execute on function public.console_roster_sessions() to authenticated;
grant execute on function public.console_roster_get(integer) to authenticated;
grant execute on function public.console_roster_save(integer, jsonb) to authenticated;
grant execute on function public.console_roster_copy(integer, integer) to authenticated;
-- =====================================================================
--  Penyesuaian data untuk instalasi yang sudah berjalan (aman diulang)
-- =====================================================================
-- v3: email kontak resmi pindah ke jabaropen2026@gmail.com, PM tetap tercantum
update jo.settings set value = '"jabaropen2026@gmail.com"'::jsonb, updated_at = now()
 where key = 'contact_email' and value = '"adjisena.daffa@gmail.com"'::jsonb;

-- v4 (14/10/2026): lampiran Medali & Piala Artistik — sekali jalan (ditandai di settings)
do $$
begin
  if not exists (select 1 from jo.settings where key = 'migrasi_v4_medali') then
    -- kelompok usia WAG Level 4–6
    update jo.categories set age_label = '10 tahun ke bawah', name_id = 'Artistik Putri Level 4 (10 tahun ke bawah)', name_en = 'Women''s Artistic Level 4 (10 & under)', birth_year_min = 2016, birth_year_max = null where code = 'WAG-L4-A';
    update jo.categories set age_label = '11 tahun ke atas', name_id = 'Artistik Putri Level 4 (11 tahun ke atas)', name_en = 'Women''s Artistic Level 4 (11 & over)', birth_year_min = null, birth_year_max = 2015 where code = 'WAG-L4-B';
    update jo.categories set age_label = '11 tahun ke bawah', name_id = 'Artistik Putri Level ' || substr(code, 6, 1) || ' (11 tahun ke bawah)', name_en = 'Women''s Artistic Level ' || substr(code, 6, 1) || ' (11 & under)', birth_year_min = 2015, birth_year_max = null where code in ('WAG-L5-A','WAG-L6-A');
    update jo.categories set age_label = '12 tahun ke atas', name_id = 'Artistik Putri Level ' || substr(code, 6, 1) || ' (12 tahun ke atas)', name_en = 'Women''s Artistic Level ' || substr(code, 6, 1) || ' (12 & over)', birth_year_min = null, birth_year_max = 2014 where code in ('WAG-L5-B','WAG-L6-B');
    -- aturan penghargaan
    update jo.categories set medal_rule = '{"type":"rank","places":3,"aa_places":6}'::jsonb where discipline in ('MAG','WAG');
    update jo.categories set medal_rule = medal_rule || '{"apparatus_medals":true}'::jsonb
     where code in ('WAG-L4-A','WAG-L4-B','WAG-L5-A','WAG-L5-B','WAG-L6-A','WAG-L6-B','WAG-PJ','WAG-JR','MAG-JR');
    update jo.categories set medal_rule = medal_rule || '{"club_cap":2}'::jsonb
     where code in ('WAG-L4-A','WAG-L4-B','WAG-L5-A','WAG-L5-B','WAG-L6-A','WAG-L6-B','WAG-PJ','WAG-JR');
    -- tanda tangan Ketua GI Jawa Barat
    update jo.settings set value = (
      select jsonb_agg(case when x->>'name' ilike 'Dika%' and not (x ? 'sig') then x || '{"sig":"assets/img/ttd/dika.png"}'::jsonb else x end)
        from jsonb_array_elements(value) x), updated_at = now()
     where key = 'signatories' and jsonb_typeof(value) = 'array';
    insert into jo.settings (key, value) values ('team_levels', '{"WAG":["Level 1","Level 2","Level 3","Level 4","Level 5","Level 6"]}'::jsonb)
      on conflict (key) do update set value = excluded.value, updated_at = now();
    insert into jo.settings (key, value) values ('migrasi_v4_medali', to_jsonb(now()));
  end if;
end $$;

-- v5 (14/10/2026): daftar 53 klub senam Indonesia untuk pilihan di formulir pendaftaran — sekali jalan
do $$
begin
  if not exists (select 1 from jo.settings where key = 'migrasi_v5_klub') then
    insert into jo.clubs (name, kind, kab_kota, province, country, verified, created_via, note)
    select v.name, v.kind, v.kab, v.prov, 'Indonesia', true, 'daftar_awal', v.note
      from (values
      ('Jakritmik', 'klub', null, 'DKI Jakarta', 'Rhythmic Gymnastics (RG) · Lokasi: DKI Jakarta'),
      ('Arena Gymnastic', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('Milicent', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('Idola Gymnastic Lampung', 'klub', null, 'Lampung', 'Rhythmic Gymnastics (RG) · Lokasi: Lampung'),
      ('Poza', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('She RG', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('Solo RG', 'klub', 'Kota Surakarta', 'Jawa Tengah', 'Rhythmic Gymnastics (RG) · Lokasi: Surakarta (Jawa Tengah)'),
      ('Persani Surakarta', 'pengkab', 'Kota Surakarta', 'Jawa Tengah', 'Rhythmic, Artistic, Aerobic · Lokasi: Surakarta (Jawa Tengah)'),
      ('Fahmi Gymnastic', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('Citra Indra', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('Wimilia Gym', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat / Semarang'),
      ('Dyra Gym', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('Rozora', 'klub', 'Kota Denpasar', 'Bali', 'Rhythmic Gymnastics (RG) · Lokasi: Denpasar (Bali)'),
      ('Flexa Gym', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('Monalisa Gymnastic', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('Blitz Gym', 'klub', null, 'Jawa Barat', 'Rhythmic Gymnastics (RG) · Lokasi: Jawa Barat'),
      ('Gavrila Gymnastics Club', 'klub', null, 'DKI Jakarta', 'Men''s & Women''s Artistic Gymnastics (MAG/WAG) · Lokasi: DKI Jakarta (Mampang / Kelapa Gading)'),
      ('Fast Gym Artistic Gymnastics Club', 'klub', 'Kota Jakarta Selatan', 'DKI Jakarta', 'Men''s & Women''s Artistic Gymnastics (MAG/WAG) · Lokasi: DKI Jakarta (Jaksel)'),
      ('Circle Gymnastics Club', 'klub', null, 'DKI Jakarta', 'Artistic Gymnastics (MAG/WAG) · Lokasi: DKI Jakarta'),
      ('Sky Gymnastics Club', 'klub', null, 'DKI Jakarta', 'Artistic Gymnastics (MAG/WAG) · Lokasi: DKI Jakarta'),
      ('Jonathan''s Gymnastics Club', 'klub', null, 'DKI Jakarta', 'Artistic Gymnastics (MAG/WAG) · Lokasi: DKI Jakarta'),
      ('Roland Gymnastics Club', 'klub', null, 'DKI Jakarta', 'Artistic Gymnastics (MAG/WAG) · Lokasi: DKI Jakarta'),
      ('Dian Gymnastics', 'klub', null, 'DKI Jakarta', 'Artistic Gymnastics (MAG/WAG) · Lokasi: DKI Jakarta'),
      ('Nika Gymnastics Club', 'klub', null, null, 'Artistic Gymnastics (MAG/WAG) & Foundations · Lokasi: Jabodetabek'),
      ('Kanika Gymnastics Club', 'klub', null, null, 'Artistic Gymnastics (MAG/WAG) · Lokasi: Bintaro / Bojongsari'),
      ('Phoenix Gym Academy', 'klub', 'Kota Depok', 'Jawa Barat', 'Artistic Gymnastics (MAG/WAG) · Lokasi: Depok'),
      ('Tangerang Gymnastics Club (TGC)', 'klub', null, 'Banten', 'Artistic Gymnastics (MAG/WAG) · Lokasi: Tangerang (Banten)'),
      ('Cirebon Gymnastics Club', 'klub', null, 'Jawa Barat', 'Artistic Gymnastics (MAG/WAG) · Lokasi: Cirebon (Jawa Barat)'),
      ('Zasis Gymnastics Club', 'klub', 'Kota Surabaya', 'Jawa Timur', 'Artistic Gymnastics (MAG/WAG) · Lokasi: Surabaya & Sidoarjo'),
      ('Jenggirat Tangi', 'klub', 'Kabupaten Banyuwangi', 'Jawa Timur', 'Artistic Gymnastics (MAG/WAG) · Lokasi: Banyuwangi (Jawa Timur)'),
      ('A.Q. Gymnastic Club', 'klub', 'Kota Medan', 'Sumatera Utara', 'Artistic Gymnastics (MAG/WAG) · Lokasi: Medan (Sumatra Utara)'),
      ('Wan-Jun Gymnastics Club', 'klub', 'Kota Medan', 'Sumatera Utara', 'Artistic Gymnastics & Rhythmic · Lokasi: Medan (Sumatra Utara)'),
      ('Galaxy Reborn Gymnastics Club', 'klub', 'Kota Denpasar', 'Bali', 'Artistic Gymnastics (MAG/WAG) · Lokasi: Denpasar (Bali)'),
      ('UNJ Gymnastics Club (Universitas Negeri Jakarta)', 'klub', null, 'DKI Jakarta', 'Aerobic Gymnastics (AER), Artistic, Rhythmic · Lokasi: DKI Jakarta'),
      ('FPOK UPI Gymnastics', 'klub', 'Kota Bandung', 'Jawa Barat', 'Aerobic Gymnastics (AER), Artistic, Rhythmic · Lokasi: Bandung (Jawa Barat)'),
      ('UNESA Gymnastics Club (Universitas Negeri Surabaya)', 'klub', 'Kota Surabaya', 'Jawa Timur', 'Aerobic Gymnastics (AER), Artistic · Lokasi: Surabaya (Jawa Timur)'),
      ('FIK UNNES Gymnastics', 'klub', 'Kota Semarang', 'Jawa Tengah', 'Aerobic Gymnastics (AER) & Rhythmic · Lokasi: Semarang (Jawa Tengah)'),
      ('UNY Gymnastics Club (Universitas Negeri Yogyakarta)', 'klub', null, 'DI Yogyakarta', 'Aerobic Gymnastics (AER) & Artistic · Lokasi: Yogyakarta (DIY)'),
      ('Studio 8 Aerobic Gymnastics', 'klub', null, 'Jawa Timur', 'Competitive Aerobic Gymnastics (AER) · Lokasi: Malang (Jawa Timur)'),
      ('Klub Senam Udanawu', 'klub', 'Kabupaten Blitar', 'Jawa Timur', 'Competitive Aerobic Gymnastics (AER) · Lokasi: Blitar (Jawa Timur)'),
      ('Persani Jambi (Puslatda)', 'klub', null, 'Jambi', 'Strong focus on Aerobic Gymnastics (AER) · Lokasi: Jambi (Sumatra)'),
      ('Persani Riau (Puslatda)', 'klub', 'Kota Pekanbaru', 'Riau', 'Aerobic Gymnastics (AER) & Artistic · Lokasi: Pekanbaru (Riau)'),
      ('Sanggar Senam Studio 5', 'klub', null, 'DKI Jakarta', 'Aerobic Gymnastics (AER) · Lokasi: DKI Jakarta'),
      ('Puslatcab Persani Gresik', 'pengkab', 'Kabupaten Gresik', 'Jawa Timur', 'Aerobic Gymnastics (AER) & Artistic · Lokasi: Gresik (Jawa Timur)'),
      ('Bazgym Indonesia', 'klub', 'Kota Jakarta Selatan', 'DKI Jakarta', 'General Gymnastics & Foundations · Lokasi: DKI Jakarta (Jaksel)'),
      ('Hom Kids Academy', 'klub', null, null, 'General Gymnastics for Kids · Lokasi: Jabodetabek'),
      ('The Funtastic Gym Indonesia', 'klub', null, 'DKI Jakarta', 'General Gymnastics for Kids · Lokasi: DKI Jakarta'),
      ('Club Serenia Gymnastics', 'klub', null, 'DKI Jakarta', 'General / Lifestyle Gymnastics · Lokasi: DKI Jakarta'),
      ('Ninos BSJ Gymnastics Club', 'klub', null, 'DKI Jakarta', 'General Gymnastics (Student Community) · Lokasi: DKI Jakarta'),
      ('STARLA Kids Gymnastics', 'klub', 'Kota Bandung', 'Jawa Barat', 'Toddler & Special Needs Gymnastics · Lokasi: Bandung (Jawa Barat)'),
      ('Kidsville Gymschool', 'klub', 'Kota Bandung', 'Jawa Barat', 'Early Childhood Gymnastics · Lokasi: Bandung (Jawa Barat)'),
      ('Baby Bright Gymnastics', 'klub', 'Kota Surabaya', 'Jawa Timur', 'Early Childhood Gymnastics · Lokasi: Surabaya (Jatim)'),
      ('Rockstar Academy (Gymnastics Div.)', 'klub', null, null, 'General Gymnastics & Trampoline · Lokasi: Jabodetabek & Bali')
      ) as v(name, kind, kab, prov, note)
     where not exists (select 1 from jo.clubs k where lower(k.name) = lower(v.name) and k.merged_into is null);
    insert into jo.settings (key, value) values ('migrasi_v5_klub', to_jsonb(now()));
  end if;
end $$;

-- v6 (14/10/2026, revisi PDF): Priangan hanya Ritmik sebagai kategori tersendiri, Junior Ritmik 13–15 tahun,
--     musik per nomor, urutan kategori — sekali jalan
do $$
begin
  if not exists (select 1 from jo.settings where key = 'migrasi_v6_revisi') then
    update jo.categories set allow_priangan = false;
    update jo.categories set jabar_only = (code like 'RG-C-%');
    update jo.categories set birth_year_min = 2011, birth_year_max = 2013, age_label = 'Kelahiran 2011–2013'
     where code in ('RG-A-JR','RG-B-JR','RG-C-JR');
    update jo.categories c set sort = v.sort from (values
      ('MAG-L1-A', 10),
      ('MAG-L1-B', 20),
      ('MAG-L1-C', 30),
      ('MAG-L2-A', 40),
      ('MAG-L2-B', 50),
      ('MAG-L2-C', 60),
      ('MAG-L3', 70),
      ('MAG-L4', 80),
      ('MAG-JR', 90),
      ('WAG-L1-A', 100),
      ('WAG-L1-B', 110),
      ('WAG-L1-C', 120),
      ('WAG-L2-A', 130),
      ('WAG-L2-B', 140),
      ('WAG-L2-C', 150),
      ('WAG-L3-A', 160),
      ('WAG-L3-B', 170),
      ('WAG-L4-A', 180),
      ('WAG-L4-B', 190),
      ('WAG-L5-A', 200),
      ('WAG-L5-B', 210),
      ('WAG-L6-A', 220),
      ('WAG-L6-B', 230),
      ('WAG-PJ', 240),
      ('WAG-JR', 250),
      ('RG-A-KU56', 260),
      ('RG-A-KU78', 270),
      ('RG-A-KU910', 280),
      ('RG-A-KU1112', 290),
      ('RG-A-JR', 300),
      ('RG-B-KU56', 310),
      ('RG-B-KU78', 320),
      ('RG-B-KU910', 330),
      ('RG-B-KU1112', 340),
      ('RG-B-JR', 350),
      ('RG-C-KU56', 360),
      ('RG-C-KU78', 370),
      ('RG-C-KU910', 380),
      ('RG-C-KU1112', 390),
      ('RG-C-JR', 400),
      ('AER-JR-IM', 410),
      ('AER-JR-IW', 420),
      ('AER-JR-MP', 430),
      ('AER-YT-IM', 440),
      ('AER-YT-IW', 450),
      ('AER-YT-MP', 460),
      ('AER-ND-IM', 470),
      ('AER-ND-IW', 480),
      ('AER-PND-IM', 490),
      ('AER-PND-IW', 500)
    ) as v(code, sort) where c.code = v.code;
    -- Priangan lama (tambahan pada kategori biasa) dihapus; tagihan Priangan menjadi nol untuk yang belum lunas
    update jo.entries e set priangan_requested = false, priangan_status = 'tidak', priangan_fee = 0
      from jo.categories c where c.id = e.category_id and not c.jabar_only and e.priangan_requested;
    update jo.submissions s set total_amount = total_amount - priangan_amount, priangan_amount = 0
     where priangan_amount > 0 and status in ('menunggu_pembayaran','perlu_perbaikan');
    -- satu tautan lama dipakai untuk semua nomor
    update jo.entries e set music = (select jsonb_object_agg(x, e.music_url) from unnest(c.apparatus) x)
      from jo.categories c where c.id = e.category_id and e.music_url is not null and e.music = '{}'::jsonb;
    insert into jo.clubs (name, kind, province, country, verified, created_via, note)
    select 'BJS Gymnastic', 'sekolah', 'Jawa Barat', 'Indonesia', true, 'daftar_awal', 'Sekolah / Club · Lokasi: Jawa Barat'
     where not exists (select 1 from jo.clubs where lower(name) = 'bjs gymnastic' and merged_into is null);
    insert into jo.settings (key, value) values ('migrasi_v6_revisi', to_jsonb(now()));
  end if;
end $$;

-- v6: hapus data uji coba 14/10/2026 (dibuat sebelum 22.30 WIB) — sekali jalan, disetujui PM
do $$
declare r record; v_bound timestamptz := '2026-10-14 15:30:00+00'; n integer := 0;
begin
  if not exists (select 1 from jo.settings where key = 'migrasi_v6_hapus_uji') then
    for r in select id from jo.submissions where created_at < v_bound loop
      perform jo.purge_submission(r.id); n := n + 1;
    end loop;
    delete from jo.sessions s where not exists (select 1 from jo.entries e where e.session_id = s.id);
    delete from jo.clubs k where k.created_via = 'pendaftaran' and k.created_at < v_bound
       and not exists (select 1 from jo.submissions s where s.club_id = k.id)
       and not exists (select 1 from jo.clubs m where m.merged_into = k.id);
    delete from jo.outbox where created_at < v_bound;
    delete from jo.rate_events where at < v_bound;
    delete from jo.login_attempts where at < v_bound;
    delete from jo.audit where at < v_bound;
    update jo.categories c set scores_locked = false, results_published = false, results_published_at = null, startlist_published = false
     where not exists (select 1 from jo.entries e where e.category_id = c.id);
    update jo.team_levels set published = false, published_at = null;
    perform setval('jo.submission_seq',
      greatest(1, coalesce((select max(nullif(regexp_replace(code, '^.*-', ''), '')::integer) from jo.submissions), 0) + 1), false);
    if n > 0 then
      perform jo.log((select id from jo.staff where role = 'owner' limit 1), 'data_uji_dihapus', 'system', 'v6',
        jsonb_build_object('submissions', n, 'note', 'Data uji coba 14 Okt 2026 dihapus atas permintaan PM'));
    end if;
    insert into jo.settings (key, value) values ('migrasi_v6_hapus_uji', to_jsonb(now()));
  end if;
end $$;

-- v8 (15/10/2026): batas atlet per pendaftaran naik dari 5 ke 10; beregu lama dicatat sebagai biaya beregu
update jo.settings set value = '10'::jsonb, updated_at = now() where key = 'max_athletes' and value = '5'::jsonb;
update jo.submissions set team_amount = base_amount where registrant_type = 'beregu' and team_amount = 0;

-- v8b (15/10/2026): domain resmi gimnastikjabaropen2026.com; semua pertanyaan ke email Jabar Open (email PM tidak lagi ditampilkan)
update jo.settings set value = '"https://gimnastikjabaropen2026.com/"'::jsonb, updated_at = now()
 where key = 'site_url' and value = '"https://adjisena-design.github.io/jabar-open/"'::jsonb;
update jo.settings set value = '""'::jsonb, updated_at = now()
 where key = 'pm_email' and value = '"adjisena.daffa@gmail.com"'::jsonb;

-- v9 (19/10/2026): nama orang, klub, dan tim memakai huruf kapital di awal setiap kata (jo.name_case)
update jo.clubs set name = jo.org_case(name) where name is distinct from jo.org_case(name);
update jo.athletes set full_name = jo.name_case(full_name) where full_name is distinct from jo.name_case(full_name);
update jo.athletes set guardian_name = jo.name_case(guardian_name) where guardian_name is not null and guardian_name is distinct from jo.name_case(guardian_name);
update jo.submissions set contact_name = jo.name_case(contact_name) where contact_name is distinct from jo.name_case(contact_name);
update jo.teams set name = jo.org_case(name) where name is distinct from jo.org_case(name);
update jo.jury_applications set full_name = jo.name_case(full_name) where full_name is distinct from jo.name_case(full_name);

-- v10 (21/10/2026): batas pendaftaran diperpanjang ke 27 November 2026 23.59 WIB
update jo.settings set value = '"2026-11-27T23:59:59+07:00"'::jsonb, updated_at = now()
 where key = 'registration_deadline' and value = '"2026-11-12T23:59:59+07:00"'::jsonb;
update jo.settings set value = '"27 November 2026"'::jsonb, updated_at = now()
 where key = 'payment_deadline_label' and value = '"12 November 2026"'::jsonb;
-- 25/11/2026: batas pendaftaran diperpanjang ke 30 November 2026 23.59 WIB
update jo.settings set value = '"2026-11-30T23:59:59+07:00"'::jsonb, updated_at = now()
 where key = 'registration_deadline' and value = '"2026-11-27T23:59:59+07:00"'::jsonb;
update jo.settings set value = '"30 November 2026"'::jsonb, updated_at = now()
 where key = 'payment_deadline_label' and value = '"27 November 2026"'::jsonb;
-- =====================================================================
--  Penyimpanan berkas (Supabase Storage)
--   dokumen : identitas & foto atlet (privat)
--   bukti   : bukti pembayaran (privat)
--   publik  : gambar QRIS & aset yang boleh dilihat siapa saja
-- =====================================================================

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('dokumen', 'dokumen', false, 5242880, array['image/jpeg','image/png','image/webp','application/pdf']),
  ('bukti',   'bukti',   false, 5242880, array['image/jpeg','image/png','image/webp','application/pdf']),
  ('publik',  'publik',  true,  5242880, array['image/jpeg','image/png','image/webp','image/svg+xml'])
on conflict (id) do update set public = excluded.public,
  file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

-- Dipakai oleh aturan storage: apakah pengguna sesi ini panitia dengan peran tertentu?
create or replace function public.jo_is_staff(p_roles text[]) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from jo.staff s join jo.staff_sessions ss on ss.staff_id = s.id
     where ss.uid = auth.uid() and ss.expires_at > now() and s.active and s.role = any(p_roles))
$$;

drop policy if exists "jo: unggah ke folder sendiri" on storage.objects;
create policy "jo: unggah ke folder sendiri" on storage.objects
  for insert to authenticated
  with check (bucket_id in ('dokumen','bukti') and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "jo: baca unggahan sendiri" on storage.objects;
create policy "jo: baca unggahan sendiri" on storage.objects
  for select to authenticated
  using (bucket_id in ('dokumen','bukti') and (storage.foldername(name))[1] = auth.uid()::text);

drop policy if exists "jo: panitia baca dokumen" on storage.objects;
create policy "jo: panitia baca dokumen" on storage.objects
  for select to authenticated
  using (bucket_id in ('dokumen','bukti') and public.jo_is_staff(array['owner','superadmin','admin']));

-- v6: owner & superadmin menghapus berkas saat membersihkan data (tercatat di Log)
drop policy if exists "jo: superadmin hapus berkas" on storage.objects;
create policy "jo: superadmin hapus berkas" on storage.objects
  for delete to authenticated
  using (bucket_id in ('dokumen','bukti') and public.jo_is_staff(array['owner','superadmin']));

drop policy if exists "jo: superadmin unggah publik" on storage.objects;
create policy "jo: superadmin unggah publik" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'publik' and public.jo_is_staff(array['owner','superadmin']));

drop policy if exists "jo: superadmin baca publik" on storage.objects;
create policy "jo: superadmin baca publik" on storage.objects
  for select to authenticated
  using (bucket_id = 'publik' and public.jo_is_staff(array['owner','superadmin']));

-- =====================================================================
--  Hak eksekusi fungsi
--   public_*  & outbox_* : pengunjung (anon) dan pengguna sesi (authenticated)
--   console_* & jo_*     : hanya pengguna sesi (authenticated); hak dicek di dalam fungsi
--   skema jo             : tertutup sepenuhnya
-- =====================================================================
revoke all on all tables in schema jo from public;
revoke all on all sequences in schema jo from public;
revoke all on all functions in schema jo from public;
do $$ begin
  execute 'revoke all on all tables in schema jo from anon, authenticated';
  execute 'revoke all on all sequences in schema jo from anon, authenticated';
  execute 'revoke all on all functions in schema jo from anon, authenticated';
exception when others then null; end $$;

do $$ declare f record; begin
  for f in
    select p.oid::regprocedure as sig, p.proname
      from pg_proc p join pg_namespace n on n.oid = p.pronamespace
     where n.nspname = 'public'
       and (p.proname like 'public\_%' or p.proname like 'console\_%'
            or p.proname like 'outbox\_%' or p.proname like 'wa\_%' or p.proname like 'jo\_%')
  loop
    execute format('revoke all on function %s from public', f.sig);
    begin
      execute format('revoke all on function %s from anon, authenticated', f.sig);
    exception when others then null; end;
    if f.proname like 'public\_%' or f.proname like 'outbox\_%' or f.proname like 'wa\_%' then
      execute format('grant execute on function %s to anon, authenticated', f.sig);
    else
      execute format('grant execute on function %s to authenticated', f.sig);
    end if;
  end loop;
end $$;

-- =====================================================================
--  Setup pertama: membuat kode OWNER dan secret email (sekali saja)
-- =====================================================================
create or replace function jo.bootstrap(p_owner_name text) returns jsonb
language plpgsql volatile set search_path = '' as $$
declare v_code text; v_secret text; r jsonb := '{}'::jsonb;
begin
  if not exists (select 1 from jo.staff where role = 'owner') then
    v_code := jo.new_staff_code();
    insert into jo.staff (name, role, code_hash, code_hint, note)
    values (p_owner_name, 'owner', jo.sha256(jo.norm_code(v_code)), right(v_code, 4), 'Dibuat saat setup');
    r := r || jsonb_build_object('kode_owner', v_code);
  else
    r := r || jsonb_build_object('kode_owner', 'sudah dibuat sebelumnya (tidak ditampilkan lagi)');
  end if;
  if jo.setting_text('outbox_secret_hash') is null then
    v_secret := jo.rand_code(32, '23456789abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ');
    insert into jo.settings (key, value) values ('outbox_secret_hash', to_jsonb(jo.sha256(v_secret)))
    on conflict (key) do update set value = excluded.value;
    r := r || jsonb_build_object('secret_email', v_secret);
  else
    r := r || jsonb_build_object('secret_email', 'sudah dibuat sebelumnya (ganti lewat konsol bila perlu)');
  end if;
  return r;
end $$;
revoke all on function jo.bootstrap(text) from public;

notify pgrst, 'reload schema';

-- Baris terakhir: tampilkan kode owner & secret email. SIMPAN keduanya.
select jo.bootstrap('Daffa Adjisena') as hasil_setup;
