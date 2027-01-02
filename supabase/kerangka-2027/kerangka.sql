-- Jabar Open: kerangka database lengkap (tanpa data peserta).
-- Diekspor dari database aktif Jabar Open 2026 pada 24 Desember 2026.
-- Menggantikan setup.sql, yang tidak memuat perubahan sejak November 2026.
-- Jalankan HANYA di proyek Supabase baru yang masih kosong, lewat SQL Editor.
begin;
create schema if not exists extensions;
create extension if not exists pgcrypto with schema extensions;
create extension if not exists "uuid-ossp" with schema extensions;
create schema if not exists jo;
revoke all on schema jo from public, anon, authenticated;
set local check_function_bodies = off;

-- ====================================================================
-- Urutan nomor
-- ====================================================================
create sequence if not exists jo.categories_id_seq as integer start 1 increment 1;
create sequence if not exists jo.login_attempts_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.sessions_id_seq as integer start 1 increment 1;
create sequence if not exists jo.scores_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.score_log_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.mutations_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.audit_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.outbox_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.rate_events_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.music_log_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.submission_seq as bigint start 1 increment 1;
create sequence if not exists jo.chat_messages_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.issues_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.issue_comments_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.wa_outbox_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.bulk_seq as bigint start 1 increment 1;
create sequence if not exists jo.bulk_payments_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.bulk_log_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.athlete_file_log_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.judge_panels_id_seq as integer start 1 increment 1;
create sequence if not exists jo.jscores_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.jscore_log_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.live_screens_id_seq as integer start 1 increment 1;
create sequence if not exists jo.bulk_actions_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.judge_roster_id_seq as bigint start 1 increment 1;
create sequence if not exists jo.rg_music_log_id_seq as bigint start 1 increment 1;

-- ====================================================================
-- Tabel
-- ====================================================================
create table jo.athlete_file_log (
  id bigint not null,
  athlete_id uuid not null,
  slot text not null,
  action text not null,
  old_path text,
  new_path text,
  reason text not null,
  staff_id uuid,
  at timestamp with time zone not null
);
create table jo.athletes (
  id uuid not null,
  submission_id uuid not null,
  athlete_no text,
  full_name text not null,
  gender text not null,
  birth_date date not null,
  nationality text not null,
  country text not null,
  province text,
  kab_kota text,
  id_doc_path text,
  photo_path text,
  guardian_name text,
  guardian_phone text,
  guardian_email text,
  guardian_relation text,
  doc_status text not null,
  doc_note text,
  doc_verified_by uuid,
  doc_verified_at timestamp with time zone,
  ticket_code text not null,
  sort integer not null,
  created_at timestamp with time zone not null,
  akte_path text,
  ktp_path text,
  ijazah_path text,
  passport_path text,
  bpjs_path text,
  photo_thumb text,
  aic_reissued_at timestamp with time zone,
  aic_update_pending boolean not null,
  bulk_row_id uuid
);
create table jo.audit (
  id bigint not null,
  at timestamp with time zone not null,
  staff_id uuid,
  action text not null,
  target_type text,
  target_id text,
  detail jsonb not null
);
create table jo.bulk_accounts (
  id uuid not null,
  seq integer not null,
  code_hash text not null,
  code_hint text,
  status text not null,
  label text not null,
  req_name text,
  req_phone text,
  note text,
  created_by uuid,
  created_at timestamp with time zone not null,
  opened_at timestamp with time zone,
  expires_at timestamp with time zone,
  extended_days integer,
  extended_by uuid,
  extended_at timestamp with time zone,
  owner_name text,
  owner_phone text,
  owner_email text,
  owner_role text,
  club_id uuid,
  club_new jsonb,
  collaborators jsonb not null,
  reminded_at timestamp with time zone,
  updated_at timestamp with time zone not null,
  completed_at timestamp with time zone,
  completed_by uuid,
  completed_note text,
  files_until timestamp with time zone,
  files_by uuid,
  settings jsonb not null
);
create table jo.bulk_actions (
  id bigint not null,
  bulk_id uuid not null,
  batch_id uuid,
  kind text not null,
  mode text,
  label text,
  row_nos integer[] not null,
  amount integer not null,
  refund integer not null,
  snap jsonb not null,
  person text,
  staff_id uuid,
  reason text,
  created_at timestamp with time zone not null,
  restored_at timestamp with time zone,
  restored_by uuid,
  purged_at timestamp with time zone,
  purged_by uuid
);
create table jo.bulk_batches (
  id uuid not null,
  bulk_id uuid not null,
  no integer not null,
  code text not null,
  person text,
  athletes integer not null,
  total integer not null,
  split jsonb not null,
  due_at timestamp with time zone not null,
  status text not null,
  paid_at timestamp with time zone,
  verified_by uuid,
  created_at timestamp with time zone not null,
  refund_due integer not null
);
create table jo.bulk_log (
  id bigint not null,
  bulk_id uuid not null,
  at timestamp with time zone not null,
  person text,
  action text not null,
  detail jsonb not null
);
create table jo.bulk_payments (
  id bigint not null,
  batch_id uuid not null,
  amount integer not null,
  transfer_date date,
  proof_path text not null,
  person text,
  uploaded_at timestamp with time zone not null,
  status text not null,
  note text,
  verified_by uuid,
  verified_at timestamp with time zone
);
create table jo.bulk_rows (
  id uuid not null,
  bulk_id uuid not null,
  row_no integer not null,
  data jsonb not null,
  photo_thumb text,
  batch_id uuid,
  updated_at timestamp with time zone not null,
  updated_by text
);
create table jo.categories (
  id integer not null,
  discipline text not null,
  code text not null,
  level text not null,
  age_label text,
  division text,
  name_id text not null,
  name_en text not null,
  gender text not null,
  birth_year_min integer,
  birth_year_max integer,
  entry_type text not null,
  fee integer not null,
  apparatus text[] not null,
  max_per_club integer,
  allow_priangan boolean not null,
  medal_rule jsonb not null,
  exhibition boolean not null,
  active boolean not null,
  sort integer not null,
  scores_locked boolean not null,
  results_published boolean not null,
  results_published_at timestamp with time zone,
  startlist_published boolean not null,
  note text,
  jabar_only boolean not null,
  td_confirmed_at timestamp with time zone,
  td_confirmed_by uuid,
  td_pdf_at timestamp with time zone
);
create table jo.chat_messages (
  id bigint not null,
  room text not null,
  sender uuid,
  sender_name text not null,
  body text not null,
  created_at timestamp with time zone not null
);
create table jo.chat_reads (
  staff_id uuid not null,
  room text not null,
  last_id bigint not null
);
create table jo.clubs (
  id uuid not null,
  name text not null,
  kind text not null,
  kab_kota text,
  province text,
  country text not null,
  verified boolean not null,
  merged_into uuid,
  created_at timestamp with time zone not null,
  created_via text,
  note text
);
create table jo.disciplines (
  code text not null,
  name_id text not null,
  name_en text not null,
  date_start date,
  date_end date,
  apparatus jsonb not null,
  components jsonb not null,
  contact_name text,
  contact_phone text,
  registration_open boolean not null,
  sort integer not null,
  close_at timestamp with time zone,
  pay_until timestamp with time zone,
  close_shown_at timestamp with time zone
);
create table jo.entries (
  id uuid not null,
  submission_id uuid not null,
  category_id integer not null,
  fee integer not null,
  priangan_requested boolean not null,
  priangan_fee integer not null,
  priangan_status text not null,
  priangan_note text,
  session_id integer,
  group_no integer,
  start_order integer,
  status text not null,
  created_at timestamp with time zone not null,
  team_only boolean not null,
  music_url text,
  music_status text not null,
  music_note text,
  music_changes integer not null,
  music_updated_at timestamp with time zone,
  music_checked_by uuid,
  music_checked_at timestamp with time zone,
  music jsonb not null,
  group_label text,
  lane smallint,
  in_startlist boolean not null,
  club_label text,
  club_note text,
  app_order jsonb
);
create table jo.entry_athletes (
  entry_id uuid not null,
  athlete_id uuid not null,
  cert_code text not null
);
create table jo.faq_categories (
  key text not null,
  name_id text not null,
  name_en text,
  sort integer not null,
  active boolean not null
);
create table jo.faq_items (
  id uuid not null,
  category text not null,
  slug text not null,
  q_id text not null,
  a_id text not null,
  q_en text,
  a_en text,
  sort integer not null,
  status text not null,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null,
  updated_by text
);
create table jo.issue_comments (
  id bigint not null,
  issue_id bigint not null,
  staff_id uuid,
  staff_name text not null,
  body text not null,
  created_at timestamp with time zone not null
);
create table jo.issue_reads (
  staff_id uuid not null,
  issue_id bigint not null,
  seen_at timestamp with time zone not null
);
create table jo.issues (
  id bigint not null,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null,
  reporter uuid,
  reporter_name text not null,
  discipline text,
  title text not null,
  body text,
  shot_path text,
  status text not null,
  handled_by uuid,
  resolved_at timestamp with time zone
);
create table jo.jathletes_cache (
  entry_id uuid not null,
  val jsonb not null,
  at timestamp with time zone not null
);
create table jo.jscore_log (
  id bigint not null,
  at timestamp with time zone not null,
  mode text not null,
  jscore_id bigint,
  entry_id uuid,
  apparatus text,
  action text not null,
  old_val jsonb,
  new_val jsonb,
  by_staff uuid,
  reason text,
  practice boolean not null
);
create table jo.jscores (
  id bigint not null,
  mode text not null,
  entry_id uuid not null,
  apparatus text not null,
  slots jsonb not null,
  d numeric(7,3),
  e numeric(7,3),
  a numeric(7,3),
  pen numeric(7,3),
  total numeric(7,3),
  status text not null,
  note text,
  entered_by uuid,
  entered_at timestamp with time zone,
  submitted_at timestamp with time zone,
  verified_by uuid,
  verified_at timestamp with time zone,
  updated_at timestamp with time zone not null,
  flags jsonb not null,
  practice boolean not null
);
create table jo.jsheet_cache (
  key text not null,
  cat integer not null,
  entries jsonb not null,
  at timestamp with time zone not null
);
create table jo.jsheet_dirty (
  cat integer not null,
  at timestamp with time zone not null
);
create table jo.judge_panels (
  id integer not null,
  discipline text not null,
  category_id integer,
  apparatus text,
  slots jsonb not null,
  e_mode text not null,
  e_base numeric(6,3) not null,
  updated_at timestamp with time zone not null,
  updated_by uuid,
  runs integer not null,
  sheet text not null
);
create table jo.judge_roster (
  id bigint not null,
  session_id integer not null,
  apparatus text not null,
  "position" text not null,
  label text,
  person_name text not null,
  person_ref text,
  sort integer not null,
  updated_at timestamp with time zone not null,
  updated_by uuid
);
create table jo.jury_applications (
  id uuid not null,
  created_at timestamp with time zone not null,
  source text not null,
  auth_uid uuid,
  full_name text not null,
  phone text not null,
  email text,
  city text,
  province text,
  disciplines text[] not null,
  brevet jsonb not null,
  cert_path text,
  availability date[] not null,
  ktp_path text,
  photo_path text,
  note text,
  status text not null,
  staff_id uuid,
  reviewed_by uuid,
  reviewed_at timestamp with time zone,
  review_note text,
  bpjs_path text
);
create table jo.live_cache (
  k text not null,
  feed jsonb not null,
  at timestamp with time zone not null
);
create table jo.live_screens (
  id integer not null,
  mode text not null,
  name text not null,
  category_id integer,
  view text not null,
  apparatus text,
  layout integer not null,
  cam1 text,
  cam2 text,
  first_n integer not null,
  next_n integer not null,
  page_secs integer not null,
  active boolean not null,
  sort integer not null,
  vkey text not null,
  updated_at timestamp with time zone not null,
  updated_by uuid
);
create table jo.live_ver (
  id smallint not null,
  v bigint not null,
  at timestamp with time zone not null
);
create table jo.live_viewers (
  client text not null,
  first_at timestamp with time zone not null,
  last_seen timestamp with time zone not null
);
create table jo.login_attempts (
  id bigint not null,
  uid uuid,
  at timestamp with time zone not null,
  ok boolean not null
);
create table jo.music_log (
  id bigint not null,
  at timestamp with time zone not null,
  entry_id uuid not null,
  action text not null,
  old_url text,
  new_url text,
  staff_id uuid,
  note text,
  apparatus text
);
create table jo.mutations (
  id bigint not null,
  imported_at timestamp with time zone not null,
  imported_by uuid,
  batch text,
  trx_time timestamp with time zone,
  amount integer not null,
  reference text,
  description text,
  raw jsonb,
  submission_id uuid,
  match_status text not null
);
create table jo.outbox (
  id bigint not null,
  created_at timestamp with time zone not null,
  kind text not null,
  submission_id uuid,
  to_email text not null,
  cc text,
  subject text not null,
  html text not null,
  status text not null,
  attempts integer not null,
  claimed_at timestamp with time zone,
  sent_at timestamp with time zone,
  last_error text
);
create table jo.partner_leads (
  id uuid not null,
  name text not null,
  company text not null,
  phone text not null,
  inquiry text,
  lang text not null,
  status text not null,
  note text,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null,
  updated_by uuid
);
create table jo.pm_divisions (
  id uuid not null,
  name text not null,
  tier text not null,
  head_name text,
  head_title text,
  description text,
  sort integer not null,
  updated_at timestamp with time zone not null,
  archived_at timestamp with time zone
);
create table jo.pm_income_items (
  id uuid not null,
  grp text not null,
  sort integer not null,
  source text,
  keterangan text,
  vol numeric not null,
  unit text,
  rate numeric not null,
  note text,
  ledger_key text,
  flagged text,
  updated_at timestamp with time zone not null,
  archived_at timestamp with time zone
);
create table jo.pm_members (
  id uuid not null,
  division_id uuid,
  name text not null,
  role_text text,
  phone text,
  staff_id uuid,
  sort integer not null,
  updated_at timestamp with time zone not null,
  archived_at timestamp with time zone
);
create table jo.pm_phases (
  no integer not null,
  name text not null
);
create table jo.pm_rab_items (
  id uuid not null,
  section text not null,
  sort integer not null,
  uraian text not null,
  keterangan text,
  vol numeric not null,
  satuan text,
  days_2025 numeric,
  price_2025 numeric,
  price_final numeric,
  status_sistem text,
  pct_replaced numeric not null,
  note text,
  flagged text,
  updated_at timestamp with time zone not null,
  archived_at timestamp with time zone,
  freq numeric,
  freq_unit text,
  vol_days boolean not null,
  freq_days boolean not null,
  counted boolean not null,
  source text
);
create table jo.pm_rab_params (
  id integer not null,
  increase numeric not null,
  days_2025 numeric not null,
  days_2026 numeric not null,
  note text,
  updated_at timestamp with time zone not null,
  event_days numeric not null
);
create table jo.pm_rab_sections (
  code text not null,
  name text not null,
  fixed_price boolean not null,
  sort integer not null,
  hidden boolean not null,
  is_note boolean not null
);
create table jo.pm_tasks (
  id uuid not null,
  no integer,
  phase integer,
  task text not null,
  pic text,
  role_text text,
  division_id uuid,
  start_date date,
  end_date date,
  predecessors integer[] not null,
  critical boolean not null,
  status text not null,
  percent numeric not null,
  note text,
  sort integer not null,
  flagged text,
  updated_at timestamp with time zone not null,
  archived_at timestamp with time zone
);
create table jo.pub_cache (
  key text not null,
  val jsonb not null,
  at timestamp with time zone not null
);
create table jo.rate_events (
  id bigint not null,
  uid uuid,
  action text not null,
  at timestamp with time zone not null
);
create table jo.rg_music (
  entry_id uuid not null,
  apparatus text not null,
  src_url text,
  kind text,
  drive_id text,
  path text,
  file_name text,
  bytes integer,
  mime text,
  duration_s numeric,
  status text not null,
  note text,
  candidates jsonb,
  source text not null,
  flagged boolean not null,
  flag_note text,
  flagged_by uuid,
  flagged_at timestamp with time zone,
  attempts integer not null,
  copied_at timestamp with time zone,
  updated_at timestamp with time zone not null,
  updated_by uuid
);
create table jo.rg_music_log (
  id bigint not null,
  at timestamp with time zone not null,
  entry_id uuid,
  apparatus text,
  action text not null,
  staff_id uuid,
  note text
);
create table jo.rg_sl_import (
  panel text,
  block text not null,
  app text not null,
  no integer not null,
  txt text,
  entry_id uuid
);
create table jo.score_log (
  id bigint not null,
  at timestamp with time zone not null,
  entry_id uuid,
  apparatus text,
  component text,
  judge_id uuid,
  old_value numeric(7,3),
  new_value numeric(7,3),
  changed_by uuid,
  action text not null,
  reason text
);
create table jo.scores (
  id bigint not null,
  entry_id uuid not null,
  apparatus text not null,
  component text not null,
  staff_id uuid not null,
  value numeric(7,3) not null,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null
);
create table jo.sessions (
  id integer not null,
  discipline text not null,
  name text not null,
  day date,
  start_time time without time zone,
  sort integer not null,
  end_time time without time zone,
  title text,
  panel text
);
create table jo.settings (
  key text not null,
  value jsonb not null,
  updated_at timestamp with time zone not null,
  updated_by uuid
);
create table jo.sim_order (
  category_id integer not null,
  entry_id uuid not null,
  group_no integer,
  start_order integer
);
create table jo.staff (
  id uuid not null,
  name text not null,
  role text not null,
  discipline text,
  apparatus text[],
  components text[],
  code_hash text not null,
  code_hint text,
  active boolean not null,
  note text,
  created_at timestamp with time zone not null,
  created_by uuid,
  last_login_at timestamp with time zone,
  phone text,
  access_windows jsonb,
  disc_group text,
  is_dummy boolean not null
);
create table jo.staff_sessions (
  uid uuid not null,
  staff_id uuid not null,
  created_at timestamp with time zone not null,
  expires_at timestamp with time zone not null,
  disc_group text,
  console text,
  sim boolean not null
);
create table jo.submissions (
  id uuid not null,
  code text not null,
  token text not null,
  discipline text not null,
  registrant_type text not null,
  contact_name text not null,
  contact_email text not null,
  contact_phone text not null,
  contact_role text,
  club_id uuid,
  payment_method text not null,
  base_amount integer not null,
  priangan_amount integer not null,
  unique_code integer not null,
  total_amount integer not null,
  status text not null,
  proof_path text,
  proof_uploaded_at timestamp with time zone,
  paid_amount integer,
  paid_at timestamp with time zone,
  verified_by uuid,
  verified_at timestamp with time zone,
  verify_note text,
  cancel_reason text,
  consents jsonb not null,
  lang text not null,
  auth_uid uuid,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null,
  team_amount integer not null,
  bulk_batch_id uuid,
  pay_until_override timestamp with time zone
);
create table jo.team_levels (
  discipline text not null,
  level text not null,
  published boolean not null,
  published_at timestamp with time zone
);
create table jo.team_members (
  team_id uuid not null,
  entry_id uuid not null,
  athlete_id uuid not null,
  team_only boolean not null,
  cert_code text not null,
  sort integer not null
);
create table jo.teams (
  id uuid not null,
  submission_id uuid not null,
  discipline text not null,
  level text not null,
  name text not null,
  created_at timestamp with time zone not null
);
create table jo.wa_outbox (
  id bigint not null,
  created_at timestamp with time zone not null,
  kind text not null,
  recipient_id uuid,
  to_phone text not null,
  message text not null,
  status text not null,
  attempts integer not null,
  claimed_at timestamp with time zone,
  sent_at timestamp with time zone,
  last_error text
);
create table jo.wa_recipients (
  id uuid not null,
  name text not null,
  phone text not null,
  discipline text,
  active boolean not null,
  created_at timestamp with time zone not null,
  updated_at timestamp with time zone not null
);

-- ====================================================================
-- Fungsi
-- ====================================================================
CREATE OR REPLACE FUNCTION jo.assume_uid(p_uid uuid)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if p_uid is null then
    raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION';
  end if;
  if not exists (select 1 from auth.users where id = p_uid) then
    raise exception 'Sesi browser tidak valid.' using hint = 'ERR_SESSION';
  end if;
  perform set_config('request.jwt.claim.sub', p_uid::text, true);
  perform set_config('request.jwt.claims',
    json_build_object('sub', p_uid, 'role', 'authenticated')::text, true);
end $function$
;

CREATE OR REPLACE FUNCTION jo.athlete_touch_bulk_row()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  if new.bulk_row_id is not null and (new.akte_path, new.ktp_path, new.ijazah_path, new.passport_path, new.bpjs_path, new.photo_path)
       is distinct from (old.akte_path, old.ktp_path, old.ijazah_path, old.passport_path, old.bpjs_path, old.photo_path) then
    update jo.bulk_rows set updated_at = now() where id = new.bulk_row_id;
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_auth(p_code text, p_person text, p_write boolean)
 RETURNS jo.bulk_accounts
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare b jo.bulk_accounts; v_uid uuid := auth.uid(); v_id uuid;
begin
  if v_uid is null then
    raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION';
  end if;
  if upper(coalesce(p_code, '')) like 'PANITIA:%' then
    if (jo.pulih_staff()).id is null then
      raise exception 'Masuk konsol sebagai owner atau superadmin untuk membuka lembar ini.' using hint = 'ERR_BULK_CODE';
    end if;
    begin v_id := substr(p_code, 9)::uuid; exception when others then v_id := null; end;
    select * into b from jo.bulk_accounts where id = v_id;
    if b.id is null or not jo.bulk_is_special(b) or b.status <> 'aktif' then
      raise exception 'Lembar khusus tidak ditemukan atau sudah dicabut.' using hint = 'ERR_BULK_CODE';
    end if;
  else
    select * into b from jo.bulk_accounts where code_hash = jo.sha256(jo.norm_code(p_code));
    if b.id is null or b.status <> 'aktif' then
      raise exception 'Kode akses tidak dikenal atau sudah tidak berlaku. Hubungi Inda untuk kode baru.' using hint = 'ERR_BULK_CODE';
    end if;
  end if;
  if p_person is not null then
    if b.owner_name is null and p_person <> 'panitia' then
      raise exception 'Data pemilik belum diisi.' using hint = 'ERR_BULK_SETUP';
    end if;
    if jo.bulk_person_name(b, p_person) is null then
      raise exception 'Pilih nama Anda dari daftar.' using hint = 'ERR_BULK_PERSON';
    end if;
  end if;
  if p_write and not jo.bulk_is_pulih(b) then
    if b.expires_at is not null and now() > b.expires_at then
      raise exception 'Masa pengisian sudah berakhir (%). Hubungi Inda bila perlu.', to_char(b.expires_at at time zone 'Asia/Jakarta', 'DD-MM-YYYY HH24.MI') || ' WIB' using hint = 'ERR_BULK_EXPIRED';
    end if;
    if not jo.bulk_is_special(b) and now() > jo.bulk_deadline() then
      raise exception 'Pendaftaran sudah ditutup.' using hint = 'ERR_CLOSED';
    end if;
  end if;
  return b;
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_batch_free(p_batch uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select bt.status = 'menunggu' and not exists (select 1 from jo.bulk_payments p where p.batch_id = bt.id and p.status in ('menunggu','cocok'))
    from jo.bulk_batches bt where bt.id = p_batch
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_is_manager(st jo.staff)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select st.role = 'owner' or coalesce(jo.setting('bulk_manager_ids') ? st.id::text, false)
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_manager()
 RETURNS jo.staff
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  if st.role <> 'owner' and not coalesce(jo.setting('bulk_manager_ids') ? st.id::text, false) then
    raise exception 'Hanya Inda (Finance Manager) dan owner yang bisa mengubah pendaftaran massal.';
  end if;
  return st;
end $function$
;

CREATE OR REPLACE FUNCTION jo.group_discs(p_group text)
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case p_group when 'ART' then array['MAG','WAG'] when 'RG' then array['RG'] when 'AER' then array['AER']
              else array['MAG','WAG','RG','AER'] end
$function$
;

CREATE OR REPLACE FUNCTION jo.j_entry_athletes(p_entry uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object('id', a.id, 'name', a.full_name, 'athlete_no', a.athlete_no, 'gender', a.gender,
           'birth_date', a.birth_date, 'age', 2026 - extract(year from a.birth_date)::int,
           'kab_kota', coalesce(k.kab_kota, a.kab_kota), 'province', coalesce(k.province, a.province),
           'country', coalesce(k.country, a.country), 'has_photo', a.photo_thumb is not null) order by a.sort, a.full_name), '[]'::jsonb)
    from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
    left join jo.submissions s on s.id = a.submission_id left join jo.clubs k on k.id = s.club_id
   where ea.entry_id = p_entry
$function$
;

CREATE OR REPLACE FUNCTION jo.j_mode_json()
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jsonb_build_object('mode', jo.j_mode(),
    'until', case when jo.j_mode() = 'auto' then null else (select value->>'until' from jo.settings where key = 'j_mode') end,
    'by', case when jo.j_mode() = 'auto' then null else (select value->>'by' from jo.settings where key = 'j_mode') end)
$function$
;

CREATE OR REPLACE FUNCTION jo.pm_today()
 RETURNS date
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$ select (now() at time zone 'Asia/Jakarta')::date $function$
;

CREATE OR REPLACE FUNCTION jo.public_medal_table_raw(p_priangan boolean)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jo.medal_table(coalesce(p_priangan, false), true)
$function$
;

CREATE OR REPLACE FUNCTION jo.queue_registration_email(p_sub uuid)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
    || jo.h(jo.pay_deadline_label(s)) || '<br>'
    || jo.tr(l,'Simpan tautan di atas. Siapa pun yang memegang tautan ini dapat melihat data pendaftaran Anda.',
               'Keep the link above private. Anyone with it can see your registration details.')
    || '</p>';
  perform jo.queue_email(s.id, 'pendaftaran', s.contact_email, null,
    jo.tr(l,'Pendaftaran diterima — ','Registration received — ') || s.code,
    jo.email_layout(jo.tr(l,'Pendaftaran diterima','Registration received'), body, l));
end $function$
;

CREATE OR REPLACE FUNCTION jo.require_music()
 RETURNS jo.staff
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; g text;
begin
  st := jo.require_staff(array['owner','superadmin','td','operator']);
  select disc_group into g from jo.staff_sessions where uid = auth.uid() and console = 'juri';
  if g is distinct from 'RG' then raise exception 'Halaman musik hanya di konsol juri Ritmik.' using hint = 'ERR_FORBIDDEN'; end if;
  perform jo.check_discipline(st, 'RG');
  return st;
end $function$
;

CREATE OR REPLACE FUNCTION jo.sim_touch()
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  insert into jo.settings (key, value, updated_at) values ('sim_last_activity', to_jsonb(now()), now())
  on conflict (key) do update set value = excluded.value, updated_at = now();
$function$
;

CREATE OR REPLACE FUNCTION public.console_actions()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return jo.action_counts(st.discipline);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_club_stats()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_contacts()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_delete_session(p_id integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; x jo.sessions;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into x from jo.sessions where id = p_id;
  if x.id is null then raise exception 'Sesi tidak ditemukan.'; end if;
  perform jo.check_discipline(st, x.discipline);
  delete from jo.sessions where id = x.id;
  perform jo.log(st.id, 'sesi_dihapus', 'session', x.id::text, to_jsonb(x));
  return public.console_sessions(x.discipline);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_issue_create(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_teams()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; g text;
begin
  st := jo.require_judging();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  return jsonb_build_object('counting', coalesce(jo.setting_int('team_counting'), 4),
    'levels', (select coalesce(jsonb_agg(jsonb_build_object('discipline', x.discipline, 'level', x.level,
                 'results', jo.team_results(x.discipline, x.level, false)) order by x.discipline, x.srt), '[]'::jsonb)
               from (select tm.discipline, tm.level, (select min(c.sort) from jo.categories c where c.discipline = tm.discipline and c.level = tm.level) srt
                       from jo.teams tm where tm.discipline = any(jo.group_discs(g)) group by tm.discipline, tm.level) x));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_juri_login(p_code text, p_group text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_move_entry(p_entry uuid, p_category integer, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_results(p_category integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_rules()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(null);
  return jsonb_build_object(
    'rules', jo.rules(),
    'defaults', jo.rule_defaults(),
    'can_edit', st.role in ('owner', 'superadmin'),
    'settings', jsonb_build_object(
      'event_year', coalesce(jo.setting_int('event_year'), 2026),
      'max_athletes', coalesce(jo.setting_int('max_athletes'), 10),
      'team_max', coalesce(jo.setting_int('team_max'), 6),
      'team_fee', coalesce(jo.setting_int('team_fee'), 650000),
      'team_counting', coalesce(jo.setting_int('team_counting'), 4),
      'team_levels', coalesce(jo.setting('team_levels'), '{}'::jsonb),
      'qris_cap', coalesce(jo.setting_int('qris_cap'), 10000000),
      'bulk_min', coalesce(jo.setting_int('bulk_min'), 30),
      'bulk_max', coalesce(jo.setting_int('bulk_max'), 250),
      'bulk_days', coalesce(jo.setting_int('bulk_days'), 7)),
    'updated', (select jsonb_build_object('at', s.updated_at, 'by', f.name)
                  from jo.settings s left join jo.staff f on f.id = s.updated_by where s.key = 'reg_rules'),
    'disciplines', (select coalesce(jsonb_agg(jsonb_build_object('code', d.code, 'name_id', d.name_id,
                       'levels', (select coalesce(jsonb_agg(distinct c.level), '[]'::jsonb) from jo.categories c
                                   where c.discipline = d.code and c.entry_type = 'individual'))
                     order by d.sort), '[]'::jsonb) from jo.disciplines d));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_save_score(p_entry uuid, p_apparatus text, p_component text, p_value numeric, p_reason text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_save_setting(p_key text, p_value jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
  allowed text[] := array['event_name','registration_open','registration_deadline','payment_deadline_label',
    'priangan_fee','qris_cap','max_athletes','qris_image_url','qris_merchant','payment_note','contact_email',
    'instagram','signatories','email_guardians','venue','site_url','certificates_open'];
begin
  st := jo.require_staff(array['owner','superadmin']);
  if not (p_key = any(allowed)) then raise exception 'Pengaturan % tidak bisa diubah dari konsol.', p_key; end if;
  if p_key = 'site_url' and st.role <> 'owner' then raise exception 'Hanya owner yang bisa mengubah alamat situs.'; end if;
  insert into jo.settings (key, value, updated_at, updated_by) values (p_key, p_value, now(), st.id)
  on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
  perform jo.log(st.id, 'pengaturan_diubah', 'setting', p_key, jsonb_build_object('value', p_value));
  return public.console_settings();
end $function$
;

CREATE OR REPLACE FUNCTION public.console_score_sheet(p_category integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_team_candidates(p_team uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_teams(p_discipline text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_athletes(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.wa_claim(p_secret text, p_limit integer DEFAULT 10)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.athlete_docs_missing_r(a jo.athletes, docs jsonb)
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select coalesce(array_agg(v.lbl order by v.ord), '{}') from (values
      (1, 'akte', 'Akte Kelahiran', a.akte_path), (2, 'passport', 'Paspor', a.passport_path), (3, 'ktp', 'KTP', a.ktp_path),
      (4, 'ijazah', 'Ijazah', a.ijazah_path), (5, 'bpjs', 'BPJS Ketenagakerjaan', a.bpjs_path), (6, 'photo', 'Pas foto', a.photo_path)) v(ord, k, lbl, p)
   where docs->(case when a.nationality = 'WNA' then 'WNA' else 'WNI' end)->>v.k = 'wajib'
     and coalesce(v.p, '') = ''
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_apply_files(b jo.bulk_accounts, r jo.bulk_rows, p_docs jsonb, p_thumb text, p_who text, p_staff uuid, p_uid uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare k text; v_path text; a jo.athletes; s jo.submissions; v_col text; v_old text; v_n integer := 0; v_data jsonb := r.data;
begin
  perform jo.bulk_link_rows(r.batch_id);
  select * into a from jo.athletes where bulk_row_id = r.id for update;
  for k in select jsonb_object_keys(coalesce(p_docs, '{}'::jsonb)) loop
    if k not in ('akte','ktp','ijazah','passport','bpjs','photo') then
      raise exception 'Baris %: jenis dokumen tidak dikenal.', r.row_no using hint = 'ERR_BULK_DATA';
    end if;
    v_path := nullif(trim(coalesce(p_docs->k->>'path', '')), '');
    if v_path is null then continue; end if;
    if p_uid is not null and split_part(v_path, '/', 1) <> p_uid::text then
      raise exception 'Baris %: berkas unggahan tidak valid. Unggah ulang.', r.row_no using hint = 'ERR_UPLOAD';
    end if;
    if k = 'photo' and (coalesce(p_thumb, '') !~ '^data:image/jpeg;base64,[A-Za-z0-9+/=]+$' or length(p_thumb) > 150000) then
      raise exception 'Baris %: pas foto tidak terbaca. Unggah ulang (JPG atau PNG).', r.row_no using hint = 'ERR_ATHLETE_PHOTO';
    end if;
    v_data := jsonb_set(v_data, '{docs}', coalesce(v_data->'docs', '{}'::jsonb) || jsonb_build_object(k, jsonb_build_object('path', v_path, 'name', coalesce(p_docs->k->>'name', 'Berkas'))));
    if a.id is not null then
      v_col := k || '_path';
      execute format('select %I from jo.athletes where id = $1', v_col) into v_old using a.id;
      if v_old is distinct from v_path then
        execute format('update jo.athletes set %I = $1 where id = $2', v_col) using v_path, a.id;
        if k = 'photo' then update jo.athletes set photo_thumb = p_thumb where id = a.id; end if;
        insert into jo.athlete_file_log (athlete_id, slot, action, old_path, new_path, reason, staff_id)
        values (a.id, k, case when v_old is null then 'tambah' else 'ganti' end, v_old, v_path,
                'Berkas susulan pendaftaran massal (' || coalesce(p_who, 'klub') || ')', p_staff);
        v_n := v_n + 1;
      end if;
    else
      v_n := v_n + 1;
    end if;
  end loop;
  if v_n = 0 then return 0; end if;
  update jo.bulk_rows set data = v_data, photo_thumb = case when p_docs ? 'photo' and nullif(p_docs->'photo'->>'path', '') is not null then p_thumb else photo_thumb end,
         updated_at = now(), updated_by = p_who where id = r.id;
  if a.id is not null then
    select * into s from jo.submissions where id = a.submission_id;
    update jo.athletes set id_doc_path = coalesce(akte_path, passport_path),
           doc_status = case when doc_status = 'valid' then 'menunggu' else doc_status end,
           aic_update_pending = aic_update_pending or (s.status = 'lunas' and ticket_code is not null),
           aic_reissued_at = case when s.status = 'lunas' and ticket_code is not null then now() else aic_reissued_at end
     where id = a.id;
  end if;
  return v_n;
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_batch_recalc(p_batch uuid)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_is_special(b jo.bulk_accounts)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$ select jo.bulk_mode(b) in ('pulih', 'susulan') $function$
;

CREATE OR REPLACE FUNCTION jo.chat_room_label(st jo.staff, p_room text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case
    when p_room = 'all' then 'Semua panitia'
    when p_room like 'disc:%' then 'Tim ' || coalesce((select name_id from jo.disciplines where code = substr(p_room, 6)), substr(p_room, 6))
    else coalesce((select name from jo.staff x where x.id::text = case when split_part(p_room, ':', 2) = st.id::text
                                                                   then split_part(p_room, ':', 3) else split_part(p_room, ':', 2) end), 'Percakapan')
  end
$function$
;

CREATE OR REPLACE FUNCTION jo.email_roster(p_sub uuid, p_lang text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.entry_region(p_entry uuid)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(c.kab_kota,
    (select a.kab_kota from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
      where ea.entry_id = e.id order by a.sort limit 1),
    c.province, c.country, 'Tidak diketahui')
  from jo.entries e join jo.submissions s on s.id = e.submission_id
  left join jo.clubs c on c.id = s.club_id
  where e.id = p_entry
$function$
;

CREATE OR REPLACE FUNCTION jo.fmt_rp(n integer)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select 'Rp' || replace(to_char(coalesce(n,0), 'FM999,999,999,999'), ',', '.')
$function$
;

CREATE OR REPLACE FUNCTION jo.issue_visible(st jo.staff, i jo.issues)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select st.role in ('owner','superadmin')
      or i.reporter = st.id
      or (st.role in ('admin','td') and (st.discipline is null or i.discipline is null or i.discipline = st.discipline))
$function$
;

CREATE OR REPLACE FUNCTION jo.music_auth(p_code text, p_email text)
 RETURNS jo.submissions
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.pay_deadline_label(s jo.submissions)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case
    when s.bulk_batch_id is null and coalesce(s.pay_until_override, d.pay_until) is not null then
      to_char(coalesce(s.pay_until_override, d.pay_until) at time zone 'Asia/Jakarta', 'FMDD') || ' ' ||
      (array['Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'])
        [extract(month from coalesce(s.pay_until_override, d.pay_until) at time zone 'Asia/Jakarta')::int] || ' ' ||
      to_char(coalesce(s.pay_until_override, d.pay_until) at time zone 'Asia/Jakarta', 'YYYY') || ' pukul ' ||
      to_char(coalesce(s.pay_until_override, d.pay_until) at time zone 'Asia/Jakarta', 'HH24.MI') || ' WIB'
    else coalesce(jo.setting_text('payment_deadline_label'), '30 November 2026') end
  from jo.disciplines d where d.code = s.discipline
$function$
;

CREATE OR REPLACE FUNCTION jo.pm_num(v jsonb)
 RETURNS numeric
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case when v is null or jsonb_typeof(v) = 'null' or btrim(v #>> '{}') = '' then null
              else replace(regexp_replace(v #>> '{}', '[^0-9,.\-]', '', 'g'), ',', '.')::numeric end
$function$
;

CREATE OR REPLACE FUNCTION jo.queue_fix_email(p_sub uuid)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.trimmed_mean(v numeric[])
 RETURNS numeric
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
declare n integer := coalesce(array_length(v, 1), 0); s numeric := 0; mn numeric; mx numeric; x numeric;
begin
  if n = 0 then return null; end if;
  foreach x in array v loop s := s + x; end loop;
  if n >= 4 then
    select min(u), max(u) into mn, mx from unnest(v) u;
    return round((s - mn - mx) / (n - 2), 3);
  end if;
  return round(s / n, 3);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_backup_rows(p_table text, p_offset integer DEFAULT 0, p_limit integer DEFAULT 500)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v_pk text; r jsonb;
begin
  st := jo.require_staff(array['owner']);
  if p_table = any(jo.backup_skip())
     or not exists (select 1 from pg_class c join pg_namespace n on n.oid = c.relnamespace
                     where n.nspname = 'jo' and c.relkind = 'r' and c.relname = p_table) then
    raise exception 'Tabel tidak dikenal: %', p_table;
  end if;
  select string_agg(quote_ident(a.attname), ', ' order by array_position(i.indkey, a.attnum))
    into v_pk
    from pg_index i join pg_attribute a on a.attrelid = i.indrelid and a.attnum = any(i.indkey)
   where i.indrelid = ('jo.' || quote_ident(p_table))::regclass and i.indisprimary;
  execute format('select coalesce(jsonb_agg(to_jsonb(t)), ''[]''::jsonb) from (select * from jo.%I order by %s offset %s limit %s) t',
                 p_table, coalesce(v_pk, '1'), greatest(coalesce(p_offset, 0), 0), least(greatest(coalesce(p_limit, 500), 1), 2000))
    into r;
  if p_table = 'staff' then
    select coalesce(jsonb_agg(x - 'code_hash' - 'code_hint'), '[]'::jsonb) into r from jsonb_array_elements(r) x;
  elsif p_table = 'settings' then
    select coalesce(jsonb_agg(x), '[]'::jsonb) into r from jsonb_array_elements(r) x
     where not (x->>'key' ilike '%secret%' or x->>'key' ilike '%hash%' or x->>'key' ilike '%token%');
  end if;
  return r;
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_create(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_resend_aic(p_batch uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_faq()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  perform jo.require_staff(array['owner','superadmin','admin']);
  return jsonb_build_object(
    'categories', jo.faq_cat_json(true),
    'items', coalesce((select jsonb_agg(jsonb_build_object('id', i.id, 'slug', i.slug, 'category', i.category,
          'q_id', i.q_id, 'a_id', i.a_id, 'q_en', i.q_en, 'a_en', i.a_en, 'sort', i.sort, 'status', i.status,
          'updated_at', i.updated_at, 'updated_by', i.updated_by) order by c.sort, i.sort, i.created_at)
        from jo.faq_items i join jo.faq_categories c on c.key = i.category), '[]'::jsonb));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_faq_category_move(p_key text, p_dir integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_issue(p_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_issues(p_filter jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; f jsonb := coalesce(p_filter, '{}'::jsonb);
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  return (select coalesce(jsonb_agg(jo.issue_json(st, i) order by (i.status = 'selesai'), i.updated_at desc), '[]'::jsonb)
    from jo.issues i
    where jo.issue_visible(st, i)
      and (nullif(f->>'status','') is null or i.status = f->>'status' or (f->>'status' = 'terbuka' and i.status <> 'selesai'))
      and (coalesce((f->>'mine')::boolean, false) = false or i.reporter = st.id));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_panel_save(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_me_update(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_pm_finance()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
        'ops', v_total - v_sys, 'saved', v_eff, 'after_saving', v_total,
        'income', v_income, 'balance', v_income - v_total),
    'income', (select coalesce(jsonb_agg(to_jsonb(i) - 'archived_at' || jsonb_build_object('total', i.vol * i.rate) order by i.grp, i.sort), '[]'::jsonb)
                 from jo.pm_income_items i where i.archived_at is null),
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_roster_copy(p_from integer, p_to integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_set_priangan(p_entry uuid, p_approve boolean, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_team_save(p_id uuid, p_team uuid, p_name text, p_level text, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_athletes_filters()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if not jo.athletes_open() then return jsonb_build_object('open', false); end if;
  return (with c as (select * from jo.dir_cards())
    select jsonb_build_object('open', true,
      'regions', (select coalesce(jsonb_agg(r order by r), '[]'::jsonb) from (select distinct region as r from c) x),
      'clubs', (select coalesce(jsonb_agg(jsonb_build_object('name', k, 'region', rg) order by lower(k)), '[]'::jsonb)
                  from (select club as k, min(region) as rg from c group by club) y)));
end $function$
;

CREATE OR REPLACE FUNCTION public.public_register(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  if not jo.in_pulih() and (not jo.reg_is_open()
     or now() > coalesce((jo.setting_text('registration_deadline'))::timestamptz, now())) then
    raise exception 'Pendaftaran sedang ditutup.' using hint = 'ERR_CLOSED';
  end if;

  select * into v_disc from jo.disciplines where code = p->>'discipline';
  if v_disc.code is null then
    raise exception 'Pilih disiplin terlebih dahulu.' using hint = 'ERR_DISCIPLINE';
  end if;
  if coalesce(current_setting('jo.susulan', true), '') <> ''
     and not (v_disc.code = any(string_to_array(current_setting('jo.susulan', true), ','))) then
    raise exception 'Pendaftaran susulan hanya untuk %.', (select string_agg(x.name_id, ', ' order by x.sort) from jo.disciplines x
      where x.code = any(string_to_array(current_setting('jo.susulan', true), ',')));
  end if;
  if not v_disc.registration_open and not jo.in_pulih() then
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_rg_tv_photo(p_key text, p_entry uuid)
 RETURNS text
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select case when p_key is not null and p_key = jo.setting_text('live_venue_key') then
    (select a.photo_thumb from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
      join jo.entries e on e.id = ea.entry_id join jo.categories c on c.id = e.category_id
     where ea.entry_id = p_entry and c.discipline = 'RG' order by a.sort limit 1) end
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_admin()
 RETURNS jo.staff
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
begin
  return jo.require_staff(array['owner','superadmin']);
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_files_until(b jo.bulk_accounts)
 RETURNS timestamp with time zone
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case when not jo.bulk_files_open(b) then null
              when jo.bulk_is_pulih(b) then jo.bulk_event_start()
              else least(jo.bulk_event_start(), greatest(case when jo.bulk_is_special(b) then b.expires_at when now() <= jo.bulk_deadline() then least(b.expires_at, jo.bulk_deadline()) end, b.files_until)) end
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_link(b jo.bulk_accounts)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jo.site_url() || case jo.bulk_mode(b) when 'pulih' then 'pulih.html' when 'susulan' then 'susulan.html' else 'massal.html' end
$function$
;

CREATE OR REPLACE FUNCTION jo.cap_words(p text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
declare s text := regexp_replace(btrim(coalesce(p, '')), '\s+', ' ', 'g'); r text := ''; c text; prev text := ' '; i integer;
begin
  if p is null then return null; end if;
  for i in 1 .. length(s) loop
    c := substr(s, i, 1);
    if prev in (' ', '-', '(', '/', '.', '''') and c <> upper(c) then c := upper(c); end if;
    r := r || c; prev := c;
  end loop;
  return r;
end $function$
;

CREATE OR REPLACE FUNCTION jo.category_results(p_cat integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare c jo.categories; places integer; aa_places integer; cap integer; app_med boolean; res jsonb; art boolean; mag boolean; fig boolean; sg numeric; sp numeric; rg boolean; zn boolean; ov jsonb; naa boolean;
begin
  select * into c from jo.categories where id = p_cat;
  if c.id is null then return '[]'::jsonb; end if;
  places := coalesce((c.medal_rule->>'places')::integer, 3);
  aa_places := greatest(places, coalesce((c.medal_rule->>'aa_places')::integer, places));
  cap := nullif((c.medal_rule->>'club_cap')::integer, 0);
  app_med := coalesce((c.medal_rule->>'apparatus_medals')::boolean, false);
  -- Pemisah nilai seri (keputusan panitia 8 Des 2026, aturan FIG), hanya Artistik:
  --   kategori FIG per alat (Lompat = rata-rata 2 lompatan): E tertinggi, lalu D tertinggi; serba bisa FIG memakai Lompatan 1 (9 Des)
  --   Achievement (MAG L1-4, WAG L1-3, 10 Des): rata-rata = AA / jumlah alat; >= 9,000 emas, >= 8,500 perak, selebihnya perunggu\n  --   serba bisa: jumlah 3,2,1 alat terbaik (Putri) / 5,4,3,2,1 (Putra), lalu total E, lalu total D; selebihnya seri
  sg := (c.medal_rule->'app_split'->>0)::numeric; sp := sg + (c.medal_rule->'app_split'->>1)::numeric;  -- festival per alat (Ritmik KU)
  -- Ritmik (keputusan TD Yuanita, 21 Des 2026): zero_no_medal = nilai 0 tidak dapat medali alat, tetapi tetap dihitung di 50/30/20;
  --   app_places = urutan pemenang per alat dari PDF TD (Junior, maksimal 2 medali per atlet); serba bisa seri: total E tertinggi
  --   no_aa = tidak ada serba bisa di kategori ini (Yuanita 21 Des 2026: Profesional KU 5-6 hanya 2 peserta); medali alat tetap
  naa := coalesce((c.medal_rule->>'no_aa')::boolean, false);
  rg := c.discipline = 'RG'; zn := coalesce((c.medal_rule->>'zero_no_medal')::boolean, false); ov := c.medal_rule->'app_places';
  art := c.discipline in ('MAG','WAG');
  mag := c.discipline = 'MAG';
  fig := art and c.code in ('WAG-PJ','WAG-JR','MAG-JR');  -- kategori FIG; selebihnya kategori Level
  with e as (
    select en.id, (en.priangan_status = 'disetujui' and not en.team_only and not c.jabar_only) as pri, en.team_only as tonly,
           en.start_order, en.group_no, en.lane, en.group_label, en.session_id, coalesce(en.club_label, s.club_id::text, en.id::text) as clubkey
      from jo.entries en join jo.submissions s on s.id = en.submission_id
     where en.category_id = p_cat and en.status = 'aktif' and (s.status = 'lunas' or coalesce(en.in_startlist, false))
  ), ap as (select unnest(c.apparatus) as app),
  sc as (
    select e.id, e.tonly, e.clubkey, ap.app, jo.apparatus_score(e.id, ap.app) as score,
           case when art or rg then j.e end as je, case when art then j.d end as jd,
           case when fig then j.e end as te, case when fig then j.d end as td,
           case when fig and ap.app = 'VT' and j.slots is not null then jo.calc_slots(jo.panel_for(p_cat, 'VT'), j.slots)->'runs'->0 end as r1
      from e cross join ap
      left join jo.jscores j on j.entry_id = e.id and j.apparatus = ap.app and j.mode = 'real' and j.status = 'verified' and not j.practice
  ), sc2 as (
    select sc.*, case when art and not fig then sum(score) over (partition by id) end as ta,
      case when r1 is not null and score is not null then coalesce((r1->>'akhir')::numeric, score) else score end as aas,
      case when r1 is not null then (r1->>'e')::numeric else je end as aje,
      case when r1 is not null then (r1->>'d')::numeric else jd end as ajd
     from sc
  ), apr as (
    select id, app, score, tonly, clubkey, je, jd, te, td, ta, aas, aje, ajd,
      case when score is not null then rank() over (partition by app, (score is null) order by score desc, ta desc nulls last, te desc nulls last, td desc nulls last) end as arank,
      case when score is not null and not tonly then row_number() over (partition by app, clubkey, (score is null or tonly) order by score desc, ta desc nulls last, te desc nulls last, td desc nulls last) end as club_n
    from sc2
  ), apa as (
    select id, app, score, arank, je, jd, aas, aje, ajd,
      (select x.n from jsonb_array_elements_text(ov->apr.app) with ordinality x(v, n) where x.v = apr.id::text) as ovp,
      count(*) filter (where score is not null and not tonly) over (partition by app) as n_app,
      case when score is not null and not tonly and (cap is null or club_n <= cap) then
        rank() over (partition by app, (score is null or tonly or (cap is not null and club_n > cap)) order by score desc, ta desc nulls last, te desc nulls last, td desc nulls last) end as award
    from apr
  ), tot as (
    select id, round(sum(aas), 3) as total, count(score) as n_scored, jsonb_object_agg(app, score) as scores,
      jsonb_object_agg(app, arank) as app_ranks,
      case when app_med and ov is not null then coalesce(jsonb_object_agg(app, case ovp when 1 then 'emas' when 2 then 'perak' when 3 then 'perunggu' end) filter (where ovp between 1 and 3), '{}'::jsonb)
           when app_med and sg is not null then coalesce(jsonb_object_agg(app, case when award <= round(n_app * sg / 100) then 'emas' when award <= round(n_app * sp / 100) then 'perak' else 'perunggu' end) filter (where award is not null and not (zn and score = 0)), '{}'::jsonb)
           when app_med then coalesce(jsonb_object_agg(app, case award when 1 then 'emas' when 2 then 'perak' when 3 then 'perunggu' end) filter (where award between 1 and 3), '{}'::jsonb) else '{}'::jsonb end as app_medals,
      array_agg(aas order by aas desc) filter (where aas is not null) as srt,
      case when art or rg then round(sum(aje), 3) end as se, case when art then round(sum(ajd), 3) end as sd,
      max(aas) filter (where app = 'VT' and aas is distinct from score) as vt1
    from apa group by id
  ), tk as (
    select t.*,
      case when art then (select sum(x) from unnest(t.srt[1:case when mag then 5 else 3 end]) x) end as k1,
      case when art then (select sum(x) from unnest(t.srt[1:case when mag then 4 else 2 end]) x) end as k2,
      case when art then (select sum(x) from unnest(t.srt[1:case when mag then 3 else 1 end]) x) end as k3,
      case when art and mag then (select sum(x) from unnest(t.srt[1:2]) x) end as k4,
      case when art and mag then t.srt[1] end as k5
    from tot t
  ), rk as (
    select e.id, e.pri, e.tonly, e.clubkey, e.start_order, e.group_no, e.lane, e.group_label, e.session_id, t.total, t.n_scored, t.scores, t.app_ranks, t.app_medals,
      t.k1, t.k2, t.k3, t.k4, t.k5, t.se, t.sd, t.vt1,
      case when t.total is not null and not e.tonly then rank() over (partition by (t.total is null or e.tonly)
        order by t.total desc, t.k1 desc nulls last, t.k2 desc nulls last, t.k3 desc nulls last, t.k4 desc nulls last, t.k5 desc nulls last, t.se desc nulls last, t.sd desc nulls last) end as rnk,
      case when t.total is not null and not e.tonly then row_number() over (partition by e.clubkey, (t.total is null or e.tonly)
        order by t.total desc, t.k1 desc nulls last, t.k2 desc nulls last, t.k3 desc nulls last, t.k4 desc nulls last, t.k5 desc nulls last, t.se desc nulls last, t.sd desc nulls last, e.start_order nulls last) end as club_n,
      case when e.pri and t.total is not null then rank() over (partition by (e.pri and t.total is not null)
        order by t.total desc, t.k1 desc nulls last, t.k2 desc nulls last, t.k3 desc nulls last, t.k4 desc nulls last, t.k5 desc nulls last, t.se desc nulls last, t.sd desc nulls last) end as prnk
    from e join tk t on t.id = e.id
  ), rk2 as (
    select rk.*,
      case when rnk is not null and (cap is null or club_n <= cap) then rank() over (partition by (rnk is null or (cap is not null and club_n > cap))
        order by total desc, k1 desc nulls last, k2 desc nulls last, k3 desc nulls last, k4 desc nulls last, k5 desc nulls last, se desc nulls last, sd desc nulls last) end as award
    from rk
  )
  select coalesce(jsonb_agg(jsonb_build_object(
      'entry_id', rk.id, 'athletes', jo.entry_athletes_json(rk.id), 'club', jo.entry_club_label(rk.id), 'region', jo.entry_region(rk.id),
      'start_order', rk.start_order, 'group_no', rk.group_no, 'lane', rk.lane, 'group_label', rk.group_label, 'session_id', rk.session_id, 'total', rk.total, 'n_scored', rk.n_scored, 'scores', rk.scores,
      'app_ranks', rk.app_ranks, 'rank', case when not naa then rk.rnk end, 'vt1', rk.vt1,
      'ach_score', case when coalesce((c.medal_rule->>'achievement')::boolean, false) and coalesce(rk.total, 0) > 0
                        then trunc(rk.total / cardinality(c.apparatus), 3) end,
      'ach_medal', case when coalesce((c.medal_rule->>'achievement')::boolean, false) and coalesce(rk.total, 0) > 0 then
                        case when trunc(rk.total / cardinality(c.apparatus), 3) >= 9 then 'emas'
                             when trunc(rk.total / cardinality(c.apparatus), 3) >= 8.5 then 'perak'
                             else 'perunggu' end end,
      'award_rank', case when not naa and rk.award <= aa_places then rk.award end,
      'capped', rk.rnk is not null and cap is not null and rk.club_n > cap and rk.rnk <= aa_places,
      'medal', case when naa or c.exhibition or rk.award is null or rk.award > places then null when rk.award = 1 then 'emas' when rk.award = 2 then 'perak' else 'perunggu' end,
      'mini', not naa and not c.exhibition and rk.award is not null and rk.award > places and rk.award <= aa_places,
      'app_medals', case when c.exhibition then '{}'::jsonb else rk.app_medals end,
      'team_only', rk.tonly, 'priangan', rk.pri, 'priangan_rank', rk.prnk,
      'priangan_medal', case when c.exhibition or rk.prnk is null or rk.prnk > places then null when rk.prnk = 1 then 'emas' when rk.prnk = 2 then 'perak' else 'perunggu' end
    ) order by rk.rnk nulls last, rk.tonly, rk.start_order nulls last), '[]'::jsonb)
    into res from rk2 rk;
  return res;
end $function$
;

CREATE OR REPLACE FUNCTION jo.jscore_log_practice()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  if new.mode = 'real' and auth.uid() is not null then
    select * into st from jo.current_staff();
    if st.id is not null and exists (select 1 from jo.staff_sessions x where x.uid = auth.uid() and x.console = 'juri') then
      new.practice := case when jo.j_full(st) then jo.j_mode() = 'sim' else not jo.j_in_session(new.entry_id) end;
    end if;
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION jo.jury_insert(p jsonb, p_source text)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.live_ping(p_mode text DEFAULT 'real'::text)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  begin update jo.live_cache set at = '-infinity'; exception when others then null; end;
  begin update jo.live_ver set v = v + 1, at = now() where id = 1; exception when others then null; end;
  perform realtime.send(jsonb_build_object('mode', p_mode, 't', extract(epoch from now())), 'tick', 'jo-live:' || p_mode, true);
exception when others then null;
end $function$
;

CREATE OR REPLACE FUNCTION jo.music_link()
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jo.site_url() || 'musik.html'
$function$
;

CREATE OR REPLACE FUNCTION jo.queue_music_email(p_entry uuid, p_kind text)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_extend(p_id uuid, p_days integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_people(p_id uuid, p jsonb, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; b jo.bulk_accounts; v_col jsonb := '[]'::jsonb; x jsonb; i integer := 0; v_role text;
begin
  st := jo.bulk_admin();
  if length(trim(coalesce(p_reason, ''))) < 3 then raise exception 'Tulis alasan (masuk riwayat).'; end if;
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  if length(trim(coalesce(p->>'name',''))) < 3 then raise exception 'Isi nama pemilik.'; end if;
  if length(regexp_replace(coalesce(p->>'phone',''), '[^0-9]', '', 'g')) < 9 then raise exception 'Isi nomor WhatsApp pemilik.'; end if;
  if lower(trim(coalesce(p->>'email',''))) !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then raise exception 'Email pemilik belum valid.'; end if;
  v_role := lower(trim(coalesce(p->>'role', b.owner_role, 'lainnya')));
  if v_role not in ('pemilik','admin','pelatih','manajer','lainnya') then v_role := 'lainnya'; end if;
  for x in select * from jsonb_array_elements(coalesce(p->'collaborators','[]'::jsonb)) loop
    if length(trim(coalesce(x->>'name',''))) = 0 then continue; end if;
    i := i + 1;
    if i > 2 then raise exception 'Maksimal 2 kolaborator.'; end if;
    if length(trim(x->>'name')) < 3 then raise exception 'Kolaborator %: isi nama lengkap.', i; end if;
    if length(regexp_replace(coalesce(x->>'phone',''), '[^0-9]', '', 'g')) < 9 then raise exception 'Kolaborator %: isi nomor WhatsApp.', i; end if;
    v_col := v_col || jsonb_build_object('id', coalesce(nullif(x->>'id',''), 'k' || i), 'name', jo.name_case(x->>'name'), 'phone', trim(x->>'phone'));
  end loop;
  update jo.bulk_accounts set owner_name = jo.name_case(p->>'name'), owner_phone = trim(p->>'phone'), owner_email = lower(trim(p->>'email')),
         owner_role = v_role, collaborators = v_col, updated_at = now()
   where id = b.id returning * into b;
  perform jo.bulk_add_log(b.id, st.name, 'pengisi_diubah_panitia', jsonb_build_object('owner', b.owner_name,
    'collaborators', (select coalesce(jsonb_agg(c->>'name'), '[]'::jsonb) from jsonb_array_elements(v_col) c), 'note', trim(p_reason)));
  perform jo.log(st.id, 'massal_pengisi_diubah', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'owner', b.owner_name, 'reason', trim(p_reason)));
  return jo.bulk_console_row(b);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_faq_move(p_id uuid, p_dir integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_categories(p_all boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; g text; v_mode text; v_full boolean; v_day date := jo.j_day();
begin
  st := jo.require_judging();
  perform jo.practice_wipe();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  v_mode := jo.mode_of(st);
  v_full := jo.j_full(st);
  return jsonb_build_object(
    'mode', v_mode, 'full', v_full, 'past', jo.j_past(st), 'today', v_day, 'jmode', jo.j_mode_json(),
    'disciplines', (select coalesce(jsonb_agg(jsonb_build_object('code', d.code, 'name', d.name_id, 'apparatus', d.apparatus) order by d.sort), '[]'::jsonb)
                      from jo.disciplines d where d.code = any(jo.group_discs(g))),
    'sessions', (select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'discipline', x.discipline, 'name', x.name,
                    'day', x.day, 'start_time', x.start_time, 'locked', not v_full and x.day is distinct from v_day and not (jo.j_past(st) and x.day < v_day))
                    order by x.day, x.start_time, x.discipline, x.sort), '[]'::jsonb)
                    from jo.sessions x where x.discipline = any(jo.group_discs(g))),
    'categories', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', c.id, 'code', c.code, 'discipline', c.discipline, 'name', c.name_id, 'level', c.level,
        'apparatus', c.apparatus,
        'session_ids', (select coalesce(jsonb_agg(distinct e.session_id), '[]'::jsonb) from jo.entries e
                          join jo.sessions ss on ss.id = e.session_id
                          where e.category_id = c.id and e.status in ('aktif','dns') and (v_full or ss.day = v_day or (jo.j_past(st) and ss.day < v_day))),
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
                                where e.category_id = c.id and e.status in ('aktif','dns') and (ss.day = v_day or (jo.j_past(st) and ss.day < v_day))))));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_jury_add(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_orphan_files()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_partner_lead_update(p_id uuid, p_status text, p_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','bendahara']);
  if p_status not in ('baru','dihubungi','deal','tidak_lanjut') then raise exception 'Status tidak dikenal.'; end if;
  update jo.partner_leads set status = p_status, note = nullif(btrim(coalesce(p_note, '')), ''), updated_at = now(), updated_by = st.id
   where id = p_id;
  if not found then raise exception 'Data tidak ditemukan.'; end if;
  perform jo.log(st.id, 'calon_mitra_status', 'partner_lead', p_id::text, jsonb_build_object('status', p_status));
  return jsonb_build_object('ok', true);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_set_music(p_entry uuid, p_music jsonb, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_team_member(p_team uuid, p_athlete uuid, p_add boolean, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_update_discipline(p_code text, p_patch jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
    date_end = coalesce(nullif(p_patch->>'date_end','')::date, date_end),
    close_at = case when p_patch ? 'close_at' then nullif(p_patch->>'close_at','')::timestamptz else close_at end,
    pay_until = case when p_patch ? 'pay_until' then nullif(p_patch->>'pay_until','')::timestamptz else pay_until end
  where code = d.code;
  perform jo.log(st.id, 'disiplin_diubah', 'discipline', d.code, p_patch);
  return public.console_categories(null);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_wa_save(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_info()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'min', coalesce(jo.setting_int('bulk_min'), 30), 'max', coalesce(jo.setting_int('bulk_max'), 250),
    'days', coalesce(jo.setting_int('bulk_days'), 7), 'wa', jo.setting_text('bulk_wa'), 'bank', jo.setting('bulk_bank'),
    'deadline', jo.bulk_deadline(), 'open', jo.reg_is_open() and now() <= jo.bulk_deadline())
$function$
;

CREATE OR REPLACE FUNCTION public.public_startlist_sessions(p_discipline text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object(
     'id', ses.id, 'discipline', ses.discipline, 'name', ses.name, 'title', ses.title, 'day', ses.day,
     'start_time', ses.start_time, 'end_time', ses.end_time,
     'entries', (select coalesce(jsonb_agg(jsonb_build_object(
          'start_order', en.start_order, 'group', en.group_label, 'lane', en.lane, 'status', en.status,
          'category_id', c.id, 'category_id_name', c.name_id, 'category_en', c.name_en,
          'athletes', jo.entry_athletes_json(en.id), 'club', jo.entry_club_label(en.id), 'region', jo.entry_region(en.id))
          order by en.lane nulls first, en.group_label, en.start_order), '[]'::jsonb)
        from jo.entries en join jo.categories c on c.id = en.category_id join jo.submissions s on s.id = en.submission_id
       where en.session_id = ses.id and en.status in ('aktif','dns') and (s.status = 'lunas' or en.in_startlist)
         and c.startlist_published and c.active)
   ) order by ses.day, ses.start_time, ses.sort), '[]'::jsonb)
  from jo.sessions ses
  where (p_discipline is null or ses.discipline = p_discipline)
    and exists (select 1 from jo.entries en join jo.categories c on c.id = en.category_id
                 where en.session_id = ses.id and c.startlist_published)
$function$
;

CREATE OR REPLACE FUNCTION public.register_verified(p jsonb, p_uid uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  perform jo.assume_uid(p_uid);
  return public.public_register(p);
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_batches_json(p_bulk uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_event_start()
 RETURNS timestamp with time zone
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce((select (min(date_start)::timestamp) at time zone 'Asia/Jakarta' from jo.disciplines),
                  timestamptz '2026-12-12 00:00+07')
$function$
;

CREATE OR REPLACE FUNCTION jo.check_discipline(st jo.staff, p_disc text)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
begin
  if st.role in ('admin','td','juri','pemantau','asjur','verifikator') and st.discipline is not null and st.discipline <> p_disc then
    raise exception 'Kode akses Anda hanya untuk disiplin %.', st.discipline using hint = 'ERR_FORBIDDEN', errcode = '42501';
  end if;
  if st.disc_group is not null and jo.disc_group_of(p_disc) <> st.disc_group then
    raise exception 'Kode akses Anda hanya untuk disiplin %.',
      case st.disc_group when 'ART' then 'Artistik' when 'RG' then 'Ritmik' else 'Aerobik' end using hint = 'ERR_FORBIDDEN', errcode = '42501';
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION jo.hasil_photo_ok(p_athlete uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jo.athletes_open() and jo.dir_athlete_visible(a.id) and jo.photo_ok(a.birth_date)
     and exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories c on c.id = e.category_id
                  where ea.athlete_id = a.id and c.results_published)
    from jo.athletes a where a.id = p_athlete
$function$
;

CREATE OR REPLACE FUNCTION jo.norm_name(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select regexp_replace(lower(coalesce(t,'')), '[^a-z0-9]+', '', 'g')
$function$
;

CREATE OR REPLACE FUNCTION jo.org_case(p text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case when p is null then null
              when p ~ '[[:lower:]]' then jo.cap_words(p)
              else jo.cap_words(lower(p)) end
$function$
;

CREATE OR REPLACE FUNCTION jo.pm_rab_calc()
 RETURNS TABLE(id uuid, section text, days_2026 numeric, price_2026 numeric, total numeric, saved numeric, vol_eff numeric, freq_eff numeric)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.public_config_raw()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
        'registration_open', d.registration_open, 'close_at', coalesce(d.close_shown_at, d.close_at), 'pay_until', d.pay_until) order by d.sort), '[]'::jsonb) from jo.disciplines d),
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.pulih_restore_sub(p_sub uuid, p_batch uuid, p_disc text, p_label text)
 RETURNS text
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare v_orig text; v_tok text; s jo.submissions; v_note text;
begin
  select * into s from jo.submissions where id = p_sub;
  select r.data->'orig'->>'code', max(r.data->'orig'->>'token') into v_orig, v_tok
    from jo.bulk_rows r
   where r.batch_id = p_batch and r.data->>'discipline' = p_disc and coalesce(r.data->'orig'->>'code', '') <> ''
   group by 1 order by count(*) desc limit 1;
  if v_orig is not null and not exists (select 1 from jo.submissions x where x.code = v_orig) then
    update jo.submissions set code = v_orig, token = coalesce(nullif(v_tok, ''), token) where id = p_sub;
    v_note := 'PEMULIHAN: kode ' || v_orig || ' dipakai ulang (pendaftaran asli terhapus otomatis). Dikirim lewat portal pemulihan ' || p_label || '.';
    perform jo.log(null, 'pendaftaran_dipulihkan', 'submission', p_sub::text, jsonb_build_object('code', v_orig, 'from', s.code, 'portal', p_label));
  elsif v_orig is not null then
    v_note := 'PEMULIHAN: tambahan untuk ' || v_orig || ', dikirim lewat portal pemulihan ' || p_label || '.';
    v_orig := s.code;
  else
    v_note := 'PEMULIHAN: pendaftaran baru lewat portal pemulihan ' || p_label || ' (tidak ada kode asli).';
    v_orig := s.code;
  end if;
  update jo.submissions set verify_note = trim(both ' ' from coalesce(verify_note || ' ', '') || v_note) where id = p_sub;
  return v_orig;
end $function$
;

CREATE OR REPLACE FUNCTION jo.reg_reopen_at()
 RETURNS timestamp with time zone
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case when not jo.reg_is_open() and o > now() then o end
    from (select (select nullif(value #>> '{}', '')::timestamptz from jo.settings where key = 'reg_reopen_at') as o) x
$function$
;

CREATE OR REPLACE FUNCTION jo.rg_live_ok(st jo.staff)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$ select coalesce(st.role = 'owner' or (st.role = 'td' and exists (select 1 from jo.settings s where s.key = 'rg_preview_staff' and s.value ? st.id::text)), false) $function$
;

CREATE OR REPLACE FUNCTION jo.slots_missing(p jo.judge_panels, s jsonb)
 RETURNS text[]
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_add_entry(p_id uuid, p_category integer, p_athletes uuid[], p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_athletes_directory()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_create_category(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v_disc jo.disciplines; v_code text; v_id integer; v_n integer := 1; c jo.categories;
  v_level text := trim(coalesce(p->>'level',''));
  v_min integer := nullif(p->>'birth_year_min','')::integer; v_max integer := nullif(p->>'birth_year_max','')::integer;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into v_disc from jo.disciplines where code = p->>'discipline';
  if v_disc.code is null then raise exception 'Pilih disiplin.'; end if;
  perform jo.check_discipline(st, v_disc.code);
  if v_level = '' then raise exception 'Isi level kategori.'; end if;
  if length(trim(coalesce(p->>'name_id',''))) < 3 then raise exception 'Isi nama kategori.'; end if;
  if coalesce(p->>'gender','') not in ('M','F','X') then raise exception 'Pilih jenis kelamin kategori.'; end if;
  if coalesce(p->>'entry_type','individual') not in ('individual','pair') then raise exception 'Jenis nomor tidak valid.'; end if;
  if coalesce(p->>'entry_type','individual') = 'individual' and p->>'gender' = 'X' then
    raise exception 'Kategori perorangan harus putra atau putri. "Campuran" hanya untuk pasangan.';
  end if;
  if v_min > v_max then raise exception 'Tahun lahir paling awal tidak boleh setelah tahun lahir paling akhir.'; end if;
  if coalesce((p->>'fee')::integer, -1) < 0 then raise exception 'Isi biaya kategori.'; end if;
  v_code := upper(trim(coalesce(p->>'code','')));
  if v_code = '' then
    v_code := v_disc.code || '-' || upper(regexp_replace(v_level, '[^A-Za-z0-9]', '', 'g'));
    while exists (select 1 from jo.categories where code = v_code || '-' || v_n) loop v_n := v_n + 1; end loop;
    v_code := v_code || '-' || v_n;
  end if;
  if v_code !~ '^[A-Z0-9][A-Z0-9-]{1,30}$' then raise exception 'Kode kategori hanya huruf kapital, angka, dan tanda hubung.'; end if;
  if exists (select 1 from jo.categories where code = v_code) then raise exception 'Kode % sudah dipakai kategori lain.', v_code; end if;

  insert into jo.categories (discipline, code, level, age_label, division, name_id, name_en, gender, birth_year_min, birth_year_max,
     entry_type, fee, apparatus, max_per_club, allow_priangan, medal_rule, exhibition, active, sort, note, jabar_only)
  values (v_disc.code, v_code, v_level,
     coalesce(nullif(trim(p->>'age_label'),''), jo.age_label_for(v_min, v_max, p->>'label_style')),
     nullif(trim(coalesce(p->>'division','')),''),
     trim(p->>'name_id'), coalesce(nullif(trim(p->>'name_en'),''), trim(p->>'name_id')),
     p->>'gender', v_min, v_max, coalesce(p->>'entry_type','individual'), (p->>'fee')::integer,
     coalesce((select array_agg(upper(x)) from jsonb_array_elements_text(coalesce(p->'apparatus','[]'::jsonb)) x), '{}'),
     nullif(p->>'max_per_club','')::integer, false,
     coalesce(p->'medal_rule', '{"type":"rank","places":3}'::jsonb),
     coalesce((p->>'exhibition')::boolean, false), coalesce((p->>'active')::boolean, true),
     coalesce(nullif(p->>'sort','')::integer, (select coalesce(max(sort), 0) + 1 from jo.categories where discipline = v_disc.code)),
     nullif(trim(coalesce(p->>'note','')),''), coalesce((p->>'jabar_only')::boolean, false))
  returning * into c;
  perform jo.log(st.id, 'kategori_dibuat', 'category', c.id::text,
    jsonb_build_object('category', c.name_id, 'code', c.code, 'copied_from', p->>'copied_from'));
  return public.console_categories(c.discipline) || jsonb_build_object('created_id', c.id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_save(p_entry uuid, p_apparatus text, p_slots jsonb, p_action text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  if (s.status <> 'lunas' and not coalesce(e.in_startlist, false)) or e.status <> 'aktif' then raise exception 'Atlet ini belum lunas atau tidak aktif (DNS).'; end if;
  if not (v_app = any(c.apparatus)) then raise exception 'Alat % tidak ada di kategori ini.', v_app; end if;
  if v_act <> 'draft' and not jo.j_full(st) and length(trim(coalesce(p_note,''))) < 3
     and (select ss.day from jo.sessions ss where ss.id = e.session_id) < jo.j_day() then
    raise exception 'Nilai sesi hari sebelumnya: tulis catatan perubahan (min. 3 huruf).';
  end if;
  if v_mode = 'real' and c.results_published and v_act <> 'draft' and st.role not in ('owner','superadmin')
     and not (st.role = 'verifikator' and length(trim(coalesce(p_note,''))) >= 3) then
    raise exception 'Hasil kategori ini sudah dikonfirmasi TD dan dipublikasikan. Minta superadmin menarik publikasi untuk koreksi.';
  end if;
  pnl := jo.panel_for(c.id, v_app);

  select * into j from jo.jscores where mode = v_mode and entry_id = e.id and apparatus = v_app for update;
  old := case when j.id is null then null else jsonb_build_object('slots', j.slots, 'total', j.total, 'status', j.status, 'flags', j.flags) end;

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
    if v_act = 'verify' and j.id is not null and v_status = 'submitted' and j.slots is distinct from v_slots and length(trim(coalesce(p_note,''))) < 3 then
      raise exception 'Nilai diubah dari kiriman asisten juri. Tulis alasan singkat (mis. beda dengan kertas juri).';
    end if;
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
    if j.status in ('submitted','verified') then perform jo.live_ping_cat(v_mode, c.id); end if;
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

  if v_mode = 'real' and j.practice then
    delete from jo.scores where entry_id = e.id and apparatus = v_app and component = 'FINAL';
  elsif v_mode = 'real' then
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
  if j.status in ('submitted','verified') or (old is not null and old->>'status' in ('submitted','verified')) then perform jo.live_ping_cat(v_mode, c.id); end if;

  return jsonb_build_object('ok', true, 'score', jsonb_build_object('id', j.id, 'slots', j.slots, 'flags', j.flags, 'd', j.d, 'e', j.e, 'a', j.a,
    'pen', j.pen, 'total', j.total, 'status', j.status, 'note', j.note, 'updated_at', j.updated_at,
    'verified_by', (select name from jo.staff where id = j.verified_by), 'verified_at', j.verified_at,
    'entered_by', (select name from jo.staff where id = j.entered_by)));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_live_settings(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_login(p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_pm_toggle(p_on boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner']);
  insert into jo.settings (key, value) values ('pm_enabled', to_jsonb(coalesce(p_on, true)))
    on conflict (key) do update set value = excluded.value, updated_at = now();
  perform jo.log(st.id, 'proyek_saklar', 'settings', 'pm_enabled', jsonb_build_object('aktif', coalesce(p_on, true)));
  return jsonb_build_object('enabled', coalesce(p_on, true));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_publish_results(p_category integer, p_publish boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_staff_list()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return (select coalesce(jsonb_agg(jo.staff_json(x) order by
      array_position(array['owner','superadmin','admin','td','juri','pemantau','bendahara'], x.role), x.discipline nulls first, x.name), '[]'::jsonb)
    from jo.staff x);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_staff_update(p_id uuid, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_submissions(p_filter jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; f jsonb := coalesce(p_filter, '{}'::jsonb); q text; d text; v_docs jsonb := jo.rules()->'docs';
  v_pm integer := coalesce(jo.rule_int('proof_minutes'), 15);
  v_lim integer := least(greatest(coalesce(nullif(f->>'limit','')::integer, 1000), 1), 1000);
  v_off integer := greatest(coalesce(nullif(f->>'offset','')::integer, 0), 0);
  v_sort text := coalesce(nullif(f->>'sort',''), 'baru');
  v_rows jsonb; v_total integer;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  perform jo.expire_unpaid();
  d := coalesce(st.discipline, nullif(f->>'discipline',''));
  q := '%' || lower(coalesce(f->>'q','')) || '%';
  with m as materialized (
    select s.id, s.created_at, lower(coalesce(c.name, '')) as club, s.total_amount as total, s.code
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
                  and (not cat.active or jo.category_mismatch(cat, a.gender, a.birth_date) is not null)))
           or f->>'flag' = 'berkas')
      and (nullif(f->>'category','') is null or exists (select 1 from jo.entries e where e.submission_id = s.id
             and e.status <> 'dibatalkan' and e.category_id = (f->>'category')::integer))
      and (coalesce(f->>'flag','') <> 'berkas' or (s.status <> 'dibatalkan'
             and exists (select 1 from jo.athletes a where a.submission_id = s.id and cardinality(jo.athlete_docs_missing_r(a, v_docs)) > 0)))
  ), x as (
    select s.id, s.code, s.created_at, s.discipline, s.registrant_type, s.contact_name, s.contact_phone, s.contact_email,
      c.name as club, coalesce(c.kab_kota, (select a.kab_kota from jo.athletes a where a.submission_id = s.id order by a.sort limit 1)) as region,
      (select count(*) from jo.athletes a where a.submission_id = s.id) as n_athletes,
      (select string_agg(a.full_name, ', ' order by a.sort) from jo.athletes a where a.submission_id = s.id) as athlete_names,
      (select string_agg(t.name || ' (' || t.level || ', ' || (select count(*) from jo.team_members m where m.team_id = t.id) || ' pesenam)', '; ' order by t.level, t.name) from jo.teams t where t.submission_id = s.id) as team_name,
      (select count(*) from jo.entries e where e.submission_id = s.id and e.status <> 'dibatalkan' and e.music_status in ('menunggu','belum','tidak_bisa')) as music_pending,
      s.total_amount, s.unique_code, s.status, s.payment_method, s.proof_uploaded_at, s.paid_at,
      (select b.code from jo.bulk_batches b where b.id = s.bulk_batch_id) as bulk_code,
      case when s.payment_method = 'qris' and s.status = 'menunggu_pembayaran' and s.proof_path is null
                and v_pm > 0
           then s.created_at + make_interval(mins => v_pm) end as expires_at,
      (select count(*) from jo.athletes a where a.submission_id = s.id and a.doc_status = 'menunggu') as docs_pending,
      (select count(*) from jo.entries e where e.submission_id = s.id and e.priangan_status = 'menunggu') as priangan_pending,
      exists (select 1 from jo.mutations m where m.submission_id = s.id and m.match_status in ('otomatis','manual')) as mutation_matched,
      (select count(distinct ea.athlete_id) from jo.entries e join jo.entry_athletes ea on ea.entry_id = e.id
         join jo.athletes a on a.id = ea.athlete_id join jo.categories cat on cat.id = e.category_id
        where e.submission_id = s.id and e.status <> 'dibatalkan'
          and (not cat.active or jo.category_mismatch(cat, a.gender, a.birth_date) is not null)) as rule_issues,
      (select count(*) from jo.athletes a where a.submission_id = s.id and cardinality(jo.athlete_docs_missing_r(a, v_docs)) > 0) as docs_missing,
      pg.rn
    from (select i.id, row_number() over (order by
              case when v_sort = 'lama' then i.created_at end asc,
              case when v_sort = 'klub' then i.club end asc,
              case when v_sort = 'total' then i.total end desc nulls last,
              i.created_at desc, i.code) as rn
            from m i) pg
    join jo.submissions s on s.id = pg.id
    left join jo.clubs c on c.id = s.club_id
    where pg.rn > v_off and pg.rn <= v_off + v_lim
  )
  select coalesce((select jsonb_agg(row_to_json(x)::jsonb order by x.rn) from x), '[]'::jsonb), (select count(*) from m)
    into v_rows, v_total;
  if f ? 'limit' then return jsonb_build_object('rows', v_rows, 'total', v_total); end if;
  return v_rows;
end $function$
;

CREATE OR REPLACE FUNCTION public.public_config()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$ select jo.pub_cached('config', interval '60 seconds', 'select jo.public_config_raw()') $function$
;

CREATE OR REPLACE FUNCTION public.public_rules()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_build_object('rules', jo.rules(), 'priangan_desc', jo.priangan_desc(),
    'event_year', coalesce(jo.setting_int('event_year'), 2026),
    'max_athletes', coalesce(jo.setting_int('max_athletes'), 10))
$function$
;

CREATE OR REPLACE FUNCTION public.public_site_notice()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'ticker', (select case when coalesce((t->>'enabled')::boolean, false) and coalesce(btrim(t->>'text'), '') <> ''
                           then jsonb_build_object('text', btrim(t->>'text'), 'link', nullif(btrim(coalesce(t->>'link', '')), '')) end
                 from (select value as t from jo.settings where key = 'ticker') x),
    'registration', jsonb_build_object(
      'open', jo.reg_is_open() and now() <= coalesce((jo.setting_text('registration_deadline'))::timestamptz, now()),
      'reopen_at', jo.reg_reopen_at(),
      'deadline', jo.setting_text('registration_deadline')))
$function$
;

CREATE OR REPLACE FUNCTION jo.action_counts(p_disc text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.expire_unpaid()
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare r record; n integer := 0; v_min integer := coalesce(jo.rule_int('proof_minutes'), 15);
begin
  perform jo.deadline_tick();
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.j_mode()
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case when x.value is null then 'auto'
              when (x.value->>'until') is not null and now() >= (x.value->>'until')::timestamptz then 'auto'
              else coalesce(x.value->>'mode', 'auto') end
    from (select (select value from jo.settings where key = 'j_mode') as value) x
$function$
;

CREATE OR REPLACE FUNCTION jo.jsheet_dirty_trg()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_cat integer;
begin
  if tg_table_name = 'entries' then
    v_cat := coalesce(new.category_id, old.category_id);
  else
    select e.category_id into v_cat from jo.entries e where e.id = coalesce(new.entry_id, old.entry_id);
  end if;
  if v_cat is not null then
    insert into jo.jsheet_dirty (cat, at) values (v_cat, clock_timestamp())
    on conflict (cat) do update set at = excluded.at;
  end if;
  return null;
end $function$
;

CREATE OR REPLACE FUNCTION jo.live_feed_build(p_cat integer, v_mode text, p_disc text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.mark_aic(p_athlete uuid)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  update jo.athletes a set aic_reissued_at = now(), aic_update_pending = true
   where a.id = p_athlete
     and exists (select 1 from jo.submissions s where s.id = a.submission_id and s.status = 'lunas')
$function$
;

CREATE OR REPLACE FUNCTION jo.music_json(s jo.submissions)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.need_reason(p text)
 RETURNS text
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
begin
  if length(trim(coalesce(p,''))) < 3 then raise exception 'Tulis alasan perubahan (masuk Log).'; end if;
  return trim(p);
end $function$
;

CREATE OR REPLACE FUNCTION jo.pick_unique_code(p_base integer)
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.pm_warning(t jo.pm_tasks)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case
    when t.end_date is null or t.status = 'Selesai' then null
    when t.end_date < jo.pm_today() then 'TERLAMBAT'
    when t.start_date <= jo.pm_today() and t.status = 'Belum mulai' then 'HARUS MULAI'
  end
$function$
;

CREATE OR REPLACE FUNCTION jo.queue_paid_email(p_sub uuid)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare s jo.submissions; l text; body text; cc text; v_upd text;
begin
  select * into s from jo.submissions where id = p_sub;
  l := s.lang;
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.require_judging(p_roles text[] DEFAULT NULL::text[])
 RETURNS jo.staff
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(coalesce(p_roles, array['owner','superadmin','td','asjur','verifikator','pemantau']));
  if st.is_dummy then
    perform jo.sim_touch();
    update jo.staff_sessions set expires_at = now() + interval '2 hours' where uid = auth.uid();
  end if;
  return st;
end $function$
;

CREATE OR REPLACE FUNCTION jo.setting_int(k text)
 RETURNS integer
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select (value #>> '{}')::integer from jo.settings where key = k
$function$
;

CREATE OR REPLACE FUNCTION public.console_athletes(p_filter jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; f jsonb := coalesce(p_filter,'{}'::jsonb); d text; q text; v_docs jsonb := jo.rules()->'docs';
  v_lim integer := greatest(coalesce(nullif(f->>'limit','')::integer, 100000), 1);
  v_off integer := greatest(coalesce(nullif(f->>'offset','')::integer, 0), 0);
  v_sort text := coalesce(nullif(f->>'sort',''), 'nomor');
  v_rows jsonb; v_total integer;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  perform jo.expire_unpaid();
  d := coalesce(st.discipline, nullif(f->>'discipline',''));
  q := '%' || lower(coalesce(f->>'q','')) || '%';
  with m as materialized (
    select a.id, a.athlete_no, lower(a.full_name) as name, lower(coalesce(c.name, 'Perorangan')) as club, s.created_at, a.sort
    from jo.athletes a join jo.submissions s on s.id = a.submission_id
    left join jo.clubs c on c.id = s.club_id
    where (d is null or s.discipline = d)
      and (coalesce(f->>'include_cancelled','false') = 'true' or s.status <> 'dibatalkan')
      and (nullif(f->>'status','') is null or s.status = f->>'status')
      and (coalesce(f->>'q','') = '' or lower(a.full_name) like q or lower(coalesce(a.athlete_no,'')) like q
           or lower(coalesce(c.name,'')) like q or lower(coalesce(a.kab_kota,'')) like q)
      and (nullif(f->>'category','') is null or exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id
             where ea.athlete_id = a.id and e.status <> 'dibatalkan' and e.category_id = (f->>'category')::integer))
      and (coalesce(f->>'flag','') <> 'aturan' or exists (select 1
             from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories cat on cat.id = e.category_id
            where ea.athlete_id = a.id and e.status <> 'dibatalkan'
              and (not cat.active or jo.category_mismatch(cat, a.gender, a.birth_date) is not null)))
      and (coalesce(f->>'flag','') <> 'berkas' or cardinality(jo.athlete_docs_missing_r(a, v_docs)) > 0)
  ), x as (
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
      array_to_string(jo.athlete_docs_missing_r(a, v_docs), ', ') as docs_missing, s.bulk_batch_id is not null as is_bulk,
      pg.rn
    from (select i.id, row_number() over (order by
              case when v_sort = 'baru' then i.created_at end desc,
              case when v_sort = 'lama' then i.created_at end asc,
              case when v_sort = 'nama' then i.name end asc,
              case when v_sort = 'klub' then i.club end asc,
              i.athlete_no, i.sort) as rn
            from m i) pg
    join jo.athletes a on a.id = pg.id
    join jo.submissions s on s.id = a.submission_id
    left join jo.clubs c on c.id = s.club_id
    where pg.rn > v_off and pg.rn <= v_off + v_lim
  )
  select coalesce((select jsonb_agg(row_to_json(x)::jsonb order by x.rn) from x), '[]'::jsonb), (select count(*) from m)
    into v_rows, v_total;
  if f ? 'limit' then return jsonb_build_object('rows', v_rows, 'total', v_total); end if;
  return v_rows;
end $function$
;

CREATE OR REPLACE FUNCTION public.console_backup_done(p_kind text, p_bytes bigint, p_detail jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_due_at(p_batch uuid, p_until timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; bt jo.bulk_batches;
begin
  st := jo.bulk_admin();
  if p_until is null or p_until <= now() then raise exception 'Pilih waktu setelah sekarang.'; end if;
  update jo.bulk_batches set due_at = p_until where id = p_batch and status = 'menunggu' returning * into bt;
  if bt.id is null then raise exception 'Batch tidak ditemukan atau sudah selesai.'; end if;
  perform jo.bulk_add_log(bt.bulk_id, st.name, 'batas_bayar_diatur', jsonb_build_object('code', bt.code, 'due_at', bt.due_at));
  perform jo.log(st.id, 'massal_batas_bayar', 'bulk', bt.bulk_id::text, jsonb_build_object('code', bt.code, 'due_at', bt.due_at));
  return public.console_bulk(bt.bulk_id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_row_save(p_id uuid, p jsonb, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; b jo.bulk_accounts; r jo.bulk_rows; v_no integer := (p->>'row_no')::integer; v_thumb text; k text; v_who text;
begin
  st := jo.bulk_admin();
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  if length(trim(coalesce(p_reason, ''))) < 3 then raise exception 'Tulis alasan (masuk riwayat).'; end if;
  if v_no is null or v_no < 1 or v_no > 250 then raise exception 'Nomor baris harus 1 sampai 250.'; end if;
  v_who := st.name || ' (panitia)';
  select * into r from jo.bulk_rows where bulk_id = b.id and row_no = v_no for update;
  if r.batch_id is not null then
    if jo.bulk_apply_files(b, r, p->'data'->'docs', p->>'photo_thumb', v_who, st.id, null) = 0 then
      raise exception 'Tidak ada berkas baru. Data atlet yang sudah dikirim diubah di halaman Pendaftaran.';
    end if;
  else
    if jsonb_typeof(p->'data') <> 'object' or length((p->'data')::text) > 12000 then raise exception 'Data baris tidak valid.'; end if;
    for k in select jsonb_object_keys(coalesce(p->'data'->'docs', '{}'::jsonb)) loop
      if k not in ('akte','ktp','ijazah','passport','bpjs','photo') then raise exception 'Jenis dokumen tidak dikenal.'; end if;
    end loop;
    v_thumb := case when p ? 'photo_thumb' then nullif(p->>'photo_thumb', '') else r.photo_thumb end;
    if v_thumb is not null and (v_thumb !~ '^data:image/jpeg;base64,[A-Za-z0-9+/=]+$' or length(v_thumb) > 150000) then
      raise exception 'Pas foto tidak terbaca. Unggah ulang (JPG atau PNG).';
    end if;
    if r.id is null then
      if (select count(*) from jo.bulk_rows where bulk_id = b.id) >= jo.bulk_cfg_int(b, 'max') then
        raise exception 'Lembar sudah mencapai batas % baris. Naikkan batas di pengaturan kode ini.', jo.bulk_cfg_int(b, 'max');
      end if;
      insert into jo.bulk_rows (bulk_id, row_no, data, photo_thumb, updated_by) values (b.id, v_no, p->'data', v_thumb, v_who);
    else
      update jo.bulk_rows set data = p->'data', photo_thumb = v_thumb, updated_at = now(), updated_by = v_who where id = r.id;
    end if;
  end if;
  perform jo.bulk_add_log(b.id, st.name, case when r.batch_id is not null then 'berkas_diubah_panitia' when r.id is null then 'baris_ditambah_panitia' else 'baris_diubah_panitia' end,
    jsonb_build_object('row_no', v_no, 'name', p->'data'->>'full_name', 'note', trim(p_reason)));
  perform jo.log(st.id, 'massal_baris_diubah', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label, 'row_no', v_no, 'reason', trim(p_reason)));
  update jo.bulk_accounts set updated_at = now() where id = b.id;
  return public.console_bulk(b.id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_clubs()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return (select coalesce(jsonb_agg(to_jsonb(c) || jsonb_build_object(
      'submissions', (select count(*) from jo.submissions s where s.club_id = c.id and s.status <> 'dibatalkan'),
      'athletes', (select count(*) from jo.athletes a join jo.submissions s on s.id = a.submission_id where s.club_id = c.id and s.status <> 'dibatalkan'),
      'merged_into_name', (select name from jo.clubs m where m.id = c.merged_into)
    ) order by c.merged_into nulls first, c.name), '[]'::jsonb) from jo.clubs c);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_medals()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; g text;
begin
  st := jo.require_judging();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  return jsonb_build_object('at', now(), 'rows',
    jo.pub_cached('medals:' || coalesce(g, 'ALL'), interval '60 seconds', format('select jo.medal_rows(%L::text[])', jo.group_discs(g))));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_juri_switch(p_group text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_music_queue(p_day date DEFAULT NULL::date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v_full boolean; v_day date;
begin
  st := jo.require_music();
  v_full := jo.j_full(st);
  v_day := case when v_full and p_day is not null then p_day else jo.j_day() end;
  -- owner/superadmin: bila hari ini tidak ada sesi Ritmik, buka hari lomba Ritmik berikutnya
  if v_full and p_day is null and not exists (select 1 from jo.sessions x where x.discipline = 'RG' and x.day = v_day) then
    v_day := coalesce((select min(x.day) from jo.sessions x where x.discipline = 'RG' and x.day >= (now() at time zone 'Asia/Jakarta')::date), v_day);
  end if;
  return jsonb_build_object(
    'day', v_day, 'full', v_full, 'role', st.role, 'today', (now() at time zone 'Asia/Jakarta')::date,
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
                       'last', (select jsonb_build_object('action', l.action, 'at', l.at, 'by', (select name from jo.staff where id = l.staff_id))
                                  from jo.rg_music_log l where l.entry_id = m.entry_id and l.apparatus = m.apparatus
                                   and l.action in ('play','done','reset') and (l.at at time zone 'Asia/Jakarta')::date = least(v_day, (now() at time zone 'Asia/Jakarta')::date)
                                 order by l.at desc limit 1))), '{}'::jsonb)
                     from jo.rg_music m where m.entry_id = e.id)
        )), '[]'::jsonb)
        from jo.entries e join jo.sessions x on x.id = e.session_id join jo.submissions s on s.id = e.submission_id
       where x.discipline = 'RG' and x.day = v_day and e.status in ('aktif','dns')));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_verify_payment(p_id uuid, p_approve boolean, p_note text DEFAULT NULL::text, p_amount integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.music_job_claim(p_key text, p_n integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare r jsonb;
begin
  if p_key is null or p_key <> (select value #>> '{}' from jo.settings where key = 'rg_copy_key') then raise exception 'forbidden'; end if;
  with c as (
      select entry_id, apparatus from jo.rg_music
       where status = 'pending' and attempts < 3 and drive_id is not null and kind in ('file','folder')
       order by attempts, entry_id, apparatus limit least(greatest(p_n, 1), 10) for update skip locked),
    u as (update jo.rg_music m set attempts = attempts + 1, updated_at = now() from c
           where m.entry_id = c.entry_id and m.apparatus = c.apparatus
           returning m.entry_id, m.apparatus, m.kind, m.drive_id, m.src_url, (select c2.level from jo.entries e2 join jo.categories c2 on c2.id = e2.category_id where e2.id = m.entry_id) as level, jo.entry_name_mode(m.entry_id, 'real') as name)
  select coalesce(jsonb_agg(to_jsonb(u)), '[]'::jsonb) into r from u;
  return r;
end $function$
;

CREATE OR REPLACE FUNCTION public.public_foto_feed()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_jury_apply(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_result_thumbs(p_ids uuid[])
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_object_agg(a.id, jsonb_build_object('p', case when jo.photo_ok(a.birth_date) then a.photo_thumb end, 'h', not jo.photo_ok(a.birth_date))), '{}'::jsonb)
    from jo.athletes a
   where jo.athletes_open() and a.id = any (p_ids[1:24]) and jo.dir_athlete_visible(a.id)
     and exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories c on c.id = e.category_id
                  where ea.athlete_id = a.id and c.results_published)
$function$
;

CREATE OR REPLACE FUNCTION jo.aic_link(p_code text, p_token text, p_which text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jo.status_link(p_code, p_token) || '&aic=' || p_which
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_mode(b jo.bulk_accounts)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$ select coalesce(nullif(b.settings->>'mode', ''), 'massal') $function$
;

CREATE OR REPLACE FUNCTION jo.calc_slots(p jo.judge_panels, s jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
    d := case when p.sheet = 'ritmik' then (select round(sum(x), 3) from unnest(dv) x) when p.sheet = 'festival' then case when have_r > 0 then coalesce(p.e_base, 10) end else jo.trimmed_mean(dv) end; a := jo.trimmed_mean(av); e_auto := jo.trimmed_mean(ev);
    if p.sheet = 'festival' and e_auto is not null then e_auto := -e_auto; end if;
    if e_auto is not null and p.e_mode = 'deduction' and p.sheet <> 'festival' then e_auto := round(p.e_base - e_auto, 3); end if;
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
    'd', case when any_d then trunc(sd / nr, 3) end,
    'e', case when any_e then trunc(se / nr, 3) end,
    'a', case when any_a then trunc(sa / nr, 3) end,
    'pen', case when nr > 0 then trunc(sp / nr, 3) else 0 end,
    'total', case when nr = nruns then trunc(st / nr, 3) end,
    'partial', case when nr > 0 then trunc(st / nr, 3) end,
    'runs', runs, 'flags', flags, 'filled', n_have, 'slots_total', n_need * nruns);
end $function$
;

CREATE OR REPLACE FUNCTION jo.faq_slug(p_text text, p_except uuid DEFAULT NULL::uuid)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.in_bulk()
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(current_setting('jo.bulk', true), '') <> ''
$function$
;

CREATE OR REPLACE FUNCTION jo.log(p_staff uuid, p_action text, p_type text, p_id text, p_detail jsonb DEFAULT '{}'::jsonb)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  insert into jo.audit (staff_id, action, target_type, target_id, detail)
  values (p_staff, p_action, p_type, p_id, coalesce(p_detail, '{}'::jsonb));
$function$
;

CREATE OR REPLACE FUNCTION jo.mark_aic_sub(p_sub uuid)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  update jo.athletes a set aic_reissued_at = now(), aic_update_pending = true
   where a.submission_id = p_sub
     and exists (select 1 from jo.submissions s where s.id = p_sub and s.status = 'lunas')
$function$
;

CREATE OR REPLACE FUNCTION jo.public_results_raw(p_discipline text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object(
    'category_id', c.id, 'code', c.code, 'discipline', c.discipline, 'name_id', c.name_id, 'name_en', c.name_en,
    'level', c.level, 'division', c.division, 'age_label', c.age_label, 'apparatus', c.apparatus,
    'jabar_only', c.jabar_only, 'no_aa', coalesce((c.medal_rule->>'no_aa')::boolean, false), 'max2', c.medal_rule ? 'app_places',
    'exhibition', c.exhibition, 'published_at', c.results_published_at,
    'results', (select coalesce(jsonb_agg((x - 'app_ranks') || jsonb_build_object('medal_club', jo.entry_medal_club((x->>'entry_id')::uuid, x->>'club')) order by o), '[]'::jsonb)
                  from jsonb_array_elements(jo.category_results(c.id)) with ordinality q(x, o)
                 where not coalesce((x->>'team_only')::boolean, false)),
    'dns', jo.category_dns(c.id)
  ) order by c.sort, c.id), '[]'::jsonb)
  from jo.categories c
  where c.results_published and c.active and (p_discipline is null or c.discipline = p_discipline)
$function$
;

CREATE OR REPLACE FUNCTION jo.recalc_bill(p_sub uuid)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare v_base integer;
begin
  select coalesce(sum(e.fee), 0) into v_base from jo.entries e where e.submission_id = p_sub and e.status <> 'dibatalkan';
  update jo.submissions set base_amount = v_base + team_amount, priangan_amount = 0,
    total_amount = v_base + team_amount + unique_code, updated_at = now()
   where id = p_sub and status <> 'dibatalkan';
end $function$
;

CREATE OR REPLACE FUNCTION jo.require_window(st jo.staff)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare w jsonb := jo.staff_window(st);
begin
  if not (w->>'open')::boolean then
    raise exception '%', 'Di luar jam tugas Anda: konsol hanya bisa dilihat, nilai tidak bisa diisi.'
      || coalesce(' Jam tugas berikutnya: ' || to_char((w->'next'->>'date')::date, 'DD-MM-YYYY') || ' pukul '
         || (w->'next'->>'from') || '–' || (w->'next'->>'to') || ' WIB.', ' Tidak ada jam tugas lagi; hubungi admin.')
      using hint = 'ERR_WINDOW';
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_due(p_batch uuid, p_hours integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_purge(p_action bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  select v_files || coalesce(jsonb_agg(jsonb_build_object('bucket', 'dokumen', 'path', p)), '[]'::jsonb) into v_files from (
    select x.snap->'athlete'->>k p from unnest(array['id_doc_path','akte_path','ktp_path','ijazah_path','passport_path','bpjs_path','photo_path']) k
    union select f->>k from jsonb_array_elements(coalesce(x.snap->'file_log', '[]'::jsonb)) f, unnest(array['old_path','new_path']) k
    union select rw->'data'->'docs'->k->>'path' from jsonb_array_elements(coalesce(x.snap->'rows', '[]'::jsonb) || coalesce(jsonb_build_array(x.snap->'row'), '[]'::jsonb)) rw,
          unnest(array['akte','ktp','ijazah','passport','bpjs','photo']) k
  ) q where p is not null and p <> '';
  select coalesce(jsonb_agg(distinct f), '[]'::jsonb) into v_files from jsonb_array_elements(v_files) f
   where not exists (select 1 from jo.bulk_rows r, jsonb_each(coalesce(r.data->'docs', '{}'::jsonb)) d where d.value->>'path' = f->>'path')
     and not exists (select 1 from jo.athletes a where f->>'path' in (a.id_doc_path, a.akte_path, a.ktp_path, a.ijazah_path, a.passport_path, a.bpjs_path, a.photo_path));

  update jo.bulk_actions set purged_at = now(), purged_by = st.id, snap = jsonb_build_object('purged', true, 'label', x.label) where id = x.id;
  perform jo.log(st.id, 'massal_hapus_permanen', 'bulk', x.bulk_id::text, jsonb_build_object('what', x.kind, 'label', x.label, 'files', jsonb_array_length(v_files)));
  return jsonb_build_object('ok', true, 'files', v_files);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_summary()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return jsonb_build_object(
    'active', (select count(*) from jo.bulk_accounts where status = 'aktif' and (expires_at is null or now() <= expires_at)),
    'to_verify', (select count(*) from jo.bulk_payments where status = 'menunggu'),
    'overdue', (select count(*) from jo.bulk_batches where status = 'menunggu' and now() > due_at));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_faq_save(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_import_mutations(p_rows jsonb, p_batch text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_jury_list(p_filter jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; f jsonb := coalesce(p_filter, '{}'::jsonb);
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return (select coalesce(jsonb_agg(jo.jury_json(j) order by (j.status <> 'baru'), j.created_at desc), '[]'::jsonb)
    from jo.jury_applications j
    where (st.discipline is null or st.discipline = any(j.disciplines))
      and (nullif(f->>'status','') is null or j.status = f->>'status')
      and (nullif(f->>'discipline','') is null or (f->>'discipline') = any(j.disciplines)));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_lock_scores(p_category integer, p_lock boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  update jo.categories set scores_locked = p_lock where id = c.id;
  perform jo.log(st.id, case when p_lock then 'nilai_dikunci' else 'nilai_dibuka' end, 'category', c.id::text);
  return public.console_score_sheet(c.id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_music_check(p_entry uuid, p_ok boolean, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_pm_import(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_publish_startlist(p_category integer, p_publish boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  update jo.categories set startlist_published = p_publish where id = c.id;
  perform jo.log(st.id, case when p_publish then 'start_list_dipublikasikan' else 'start_list_ditarik' end, 'category', c.id::text);
  return public.console_startlist(c.id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_startlist(p_category integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_pay(p_code text, p_person text, p_batch uuid, p_amount integer, p_date date, p_path text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare b jo.bulk_accounts; v_name text; bt jo.bulk_batches; v_uid uuid := auth.uid();
begin
  b := jo.bulk_auth(p_code, p_person, false);
  v_name := jo.bulk_person_name(b, p_person);
  select * into bt from jo.bulk_batches where id = p_batch and bulk_id = b.id;
  if bt.id is null then raise exception 'Batch tidak ditemukan.' using hint = 'ERR_BULK_BATCH'; end if;
  if bt.status <> 'menunggu' then raise exception 'Batch ini sudah %.', case when bt.status = 'lunas' then 'lunas' else 'dibatalkan' end using hint = 'ERR_BULK_BATCH'; end if;
  if coalesce(p_amount, 0) <= 0 then raise exception 'Isi nominal transfer.' using hint = 'ERR_BULK_PAY'; end if;
  if p_date is null or p_date > (now() at time zone 'Asia/Jakarta')::date or (p_date < (bt.created_at at time zone 'Asia/Jakarta')::date - 1 and not jo.bulk_is_pulih(b)) then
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_submit(p_code text, p_person text, p_rows integer[], p_split jsonb, p_confirm text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  if not jo.reg_is_open() and not jo.bulk_is_special(b) then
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
  perform set_config('jo.pulih', case when jo.bulk_is_special(b) then '1' else '' end, true);
  perform set_config('jo.susulan', case when jo.bulk_is_susulan(b) then coalesce((select string_agg(x, ',') from jsonb_array_elements_text(b.settings->'disciplines') x), '') else '' end, true);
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
    if jo.bulk_is_pulih(b) then
      perform jo.pulih_restore_sub(v_sub.id, v_batch.id, v_disc, jo.bulk_code_label(b));
      select * into v_sub from jo.submissions where id = v_sub.id;
    end if;
    if b.club_id is null and v_sub.club_id is not null then
      update jo.bulk_accounts set club_id = v_sub.club_id, club_new = null where id = b.id returning * into b;
    end if;
    v_total := v_total + v_sub.total_amount;
    v_codes := v_codes || to_jsonb(v_sub.code);
  end loop;
  perform set_config('jo.bulk', '', true);
  perform set_config('jo.pulih', '', true);
  perform set_config('jo.susulan', '', true);
  perform jo.bulk_link_rows(v_batch.id);
  if jo.bulk_is_pulih(b) then perform jo.pulih_restore_athletes(v_batch.id); end if;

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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_faq()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'categories', coalesce((select jsonb_agg(jsonb_build_object('key', c.key, 'name_id', c.name_id, 'name_en', c.name_en) order by c.sort, c.name_id)
        from jo.faq_categories c where c.active
         and exists (select 1 from jo.faq_items i where i.category = c.key and i.status = 'terbit')), '[]'::jsonb),
    'items', coalesce((select jsonb_agg(jsonb_build_object('slug', i.slug, 'category', i.category,
          'q_id', i.q_id, 'a_id', i.a_id, 'q_en', i.q_en, 'a_en', i.a_en) order by c.sort, i.sort, i.created_at)
        from jo.faq_items i join jo.faq_categories c on c.key = i.category
       where i.status = 'terbit' and c.active), '[]'::jsonb))
$function$
;

CREATE OR REPLACE FUNCTION public.public_music_lookup(p_code text, p_email text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare s jo.submissions;
begin
  s := jo.music_auth(p_code, p_email);
  return jo.music_json(s);
end $function$
;

CREATE OR REPLACE FUNCTION public.public_verify(p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_actions_json(p_bulk uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object('id', x.id, 'kind', x.kind, 'mode', x.mode, 'label', x.label, 'row_nos', x.row_nos,
      'batch', (select code from jo.bulk_batches where id = x.batch_id), 'amount', x.amount, 'refund', x.refund,
      'person', x.person, 'by_club', x.staff_id is null, 'reason', x.reason, 'at', x.created_at,
      'restored_at', x.restored_at, 'restored_by', (select name from jo.staff where id = x.restored_by),
      'purged_at', x.purged_at, 'purged_by', (select name from jo.staff where id = x.purged_by)) order by x.created_at desc), '[]'::jsonb)
  from jo.bulk_actions x where x.bulk_id = p_bulk
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_is_pulih(b jo.bulk_accounts)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select coalesce(b.settings->>'mode', '') = 'pulih'
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_link_rows(p_batch uuid)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  update jo.athletes a set bulk_row_id = r.id
    from jo.bulk_rows r, jo.submissions s
   where s.bulk_batch_id = p_batch and a.submission_id = s.id and a.bulk_row_id is null
     and r.batch_id = p_batch and r.data->>'discipline' = s.discipline
     and jo.norm_name(a.full_name) = jo.norm_name(r.data->>'full_name')
     and a.birth_date::text = r.data->>'birth_date'
     and not exists (select 1 from jo.athletes x where x.bulk_row_id = r.id);
$function$
;

CREATE OR REPLACE FUNCTION jo.dir_team_result(p_team uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare t jo.teams; r jsonb;
begin
  select * into t from jo.teams where id = p_team;
  if not coalesce((select tl.published from jo.team_levels tl where tl.discipline = t.discipline and tl.level = t.level), false) then
    return null;
  end if;
  select x into r from jsonb_array_elements(jo.team_results(t.discipline, t.level, false)) x where x->>'team_id' = p_team::text;
  if r is null then return null; end if;
  return jsonb_build_object('rank', r->'rank', 'total', r->'total', 'trophy', r->'trophy');
end $function$
;

CREATE OR REPLACE FUNCTION jo.entry_medal_club(p_entry uuid, p_shown text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
    select case when e.club_note = 'label_hasil' then coalesce(c.name, p_shown) else p_shown end
      from jo.entries e join jo.submissions s on s.id = e.submission_id left join jo.clubs c on c.id = s.club_id where e.id = p_entry
  $function$
;

CREATE OR REPLACE FUNCTION jo.faq_cat_json(p_all boolean)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object('key', c.key, 'name_id', c.name_id, 'name_en', c.name_en,
           'sort', c.sort, 'active', c.active) order by c.sort, c.name_id), '[]'::jsonb)
    from jo.faq_categories c where p_all or c.active
$function$
;

CREATE OR REPLACE FUNCTION jo.foto_photo_ok(p_athlete uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select now() < timestamptz '2026-12-21 00:00:00+07' and exists (
    select 1 from jo.athletes a
      join jo.entry_athletes ea on ea.athlete_id = a.id
      join jo.jscores j on j.entry_id = ea.entry_id and j.mode = 'real' and j.status = 'verified'
     where a.id = p_athlete and a.photo_path is not null
       and (jo.photo_ok(a.birth_date)
            or (j.verified_at at time zone 'Asia/Jakarta')::date = (now() at time zone 'Asia/Jakarta')::date))
$function$
;

CREATE OR REPLACE FUNCTION jo.j_past(st jo.staff)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$ select st.role in ('verifikator','pemantau') $function$
;

CREATE OR REPLACE FUNCTION jo.medal_table(p_priangan boolean, p_published_only boolean DEFAULT true)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
    select discipline, jo.entry_medal_club((x->>'entry_id')::uuid, x->>'club') as club, x->>'region' as region, x->>'medal' as medal
    from rows
    union all
    -- medali per alat
    select r.discipline, jo.entry_medal_club((r.x->>'entry_id')::uuid, r.x->>'club'), r.x->>'region', am.value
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.panel_for(p_cat integer, p_app text)
 RETURNS jo.judge_panels
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select p.* from jo.judge_panels p join jo.categories c on c.id = p_cat
   where p.discipline = c.discipline
     and (p.category_id is null or p.category_id = c.id)
     and (p.apparatus is null or p.apparatus = p_app)
   order by (p.category_id is not null) desc, (p.apparatus is not null) desc
   limit 1
$function$
;

CREATE OR REPLACE FUNCTION jo.pulih_staff()
 RETURNS jo.staff
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select s.* from jo.current_staff() s where s.id is not null and s.role in ('owner', 'superadmin')
$function$
;

CREATE OR REPLACE FUNCTION jo.queue_bulk_email(p_bulk uuid, p_kind text, p_extra jsonb DEFAULT '{}'::jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
      || jo.email_button(jo.bulk_link(b), 'Buka portal pendaftaran massal')
      || '<p style="font-size:13px;color:#5b6b88">Jangan bagikan kode akses selain kepada kolaborator yang Anda daftarkan.</p>';
  elsif p_kind = 'massal_pengingat' then
    title := 'Masa pengisian segera berakhir';
    subj := 'Pengingat: pendaftaran massal berakhir ' || to_char(b.expires_at at time zone 'Asia/Jakarta', 'DD-MM-YYYY');
    body := body || '<p>Masa pengisian pendaftaran massal <b>' || jo.h(b.label) || '</b> berakhir <b>' || jo.h(v_exp) || '</b>. '
      || 'Atlet yang belum dikirim dalam batch setelah waktu itu tidak bisa diubah atau dikirim lagi.</p>'
      || '<p>Saat ini ' || (select count(*) from jo.bulk_rows r where r.bulk_id = b.id) || ' atlet di lembar, '
      || (select count(*) from jo.bulk_rows r where r.bulk_id = b.id and r.batch_id is not null) || ' sudah dikirim.</p>'
      || jo.email_button(jo.bulk_link(b), 'Lanjutkan pengisian');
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
      || jo.email_button(jo.bulk_link(b), 'Unggah bukti transfer')
      || '<p style="font-size:13px;color:#5b6b88">Setelah semua transfer diverifikasi panitia, Athlete Identification Card (AIC) dikirim ke email ini.</p>';
  elsif p_kind = 'massal_perbaikan' then
    title := 'Bukti transfer perlu diperbaiki';
    subj := 'Bukti transfer perlu diperbaiki — ' || coalesce(p_extra->>'batch_code', '');
    body := body || '<p>Bukti transfer ' || jo.fmt_rp(coalesce((p_extra->>'amount')::integer, 0)) || ' untuk <b>' || jo.h(coalesce(p_extra->>'batch_code','')) || '</b> belum bisa kami verifikasi. Catatan panitia:</p>'
      || '<p style="background:#fbf4e1;border-left:4px solid #e4c87d;padding:10px 14px">' || jo.h(coalesce(p_extra->>'note','-')) || '</p>'
      || '<p>Unggah bukti yang benar di portal, atau hubungi Inda lewat WhatsApp.</p>'
      || jo.email_button(jo.bulk_link(b), 'Buka portal');
  else
    return;
  end if;
  perform jo.queue_email(null, p_kind, b.owner_email, null, subj, jo.email_layout(title, body, 'id'));
end $function$
;

CREATE OR REPLACE FUNCTION jo.rand_code(n integer, alphabet text DEFAULT '23456789ABCDEFGHJKMNPQRSTUVWXYZ'::text)
 RETURNS text
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare r text := ''; b bytea := extensions.gen_random_bytes(n); i integer;
begin
  for i in 0..n-1 loop
    r := r || substr(alphabet, (get_byte(b, i) % length(alphabet)) + 1, 1);
  end loop;
  return r;
end $function$
;

CREATE OR REPLACE FUNCTION jo.rg_music_sync()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if new.music is distinct from old.music then
    update jo.rg_music m set src_url = nullif(trim(new.music->>m.apparatus), ''),
      kind = case when new.music->>m.apparatus ilike '%/folders/%' then 'folder' when new.music->>m.apparatus ilike '%drive.google.com%' then 'file' else 'other' end,
      drive_id = coalesce(substring(new.music->>m.apparatus from '/folders/([A-Za-z0-9_-]+)'), substring(new.music->>m.apparatus from '/d/([A-Za-z0-9_-]+)'), substring(new.music->>m.apparatus from '[?&]id=([A-Za-z0-9_-]+)')),
      status = 'pending', attempts = 0, note = 'Tautan diubah panitia; menunggu disalin ulang.', candidates = null, source = 'drive', updated_at = now()
     where m.entry_id = new.id and (new.music->>m.apparatus) is distinct from m.src_url;
  end if;
  return new;
end $function$
;

CREATE OR REPLACE FUNCTION jo.roster_map(p_sessions integer[])
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_object_agg(sid, m), '{}'::jsonb) from (
    select session_id::text sid, jsonb_object_agg(apparatus, pm) m from (
      select session_id, apparatus, jsonb_object_agg(position, jsonb_build_object('name', person_name, 'label', label, 'sort', sort)) pm
        from jo.judge_roster where session_id = any(p_sessions) group by session_id, apparatus) a
    group by session_id) b
$function$
;

CREATE OR REPLACE FUNCTION jo.rule_int(k text)
 RETURNS integer
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select (jo.rules()->>k)::integer
$function$
;

CREATE OR REPLACE FUNCTION jo.sim_wipe(p_by uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.touch_updated_at()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin new.updated_at := now(); return new; end $function$
;

CREATE OR REPLACE FUNCTION jo.valid_drive_url(u text)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select coalesce(trim(u), '') ~* '^https://(drive|docs)\.google\.com/[^\s]+$'
$function$
;

CREATE OR REPLACE FUNCTION public.console_add_athlete(p_id uuid, p jsonb, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_list()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  return jsonb_build_object('manager', jo.bulk_is_manager(st), 'wa', jo.setting_text('bulk_wa'),
    'items', (select coalesce(jsonb_agg(jo.bulk_console_row(b) order by b.created_at desc), '[]'::jsonb) from jo.bulk_accounts b));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_revoke(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; b jo.bulk_accounts;
begin
  st := jo.bulk_manager();
  update jo.bulk_accounts set status = 'dicabut', updated_at = now() where id = p_id returning * into b;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  perform jo.bulk_add_log(b.id, st.name, 'kode_dicabut', '{}'::jsonb);
  perform jo.log(st.id, 'massal_kode_dicabut', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label));
  return jo.bulk_console_row(b);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_cancel_submission(p_id uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_categories(p_discipline text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_chat_rooms()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_delete_category(p_id integer, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; c jo.categories; n integer;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into c from jo.categories where id = p_id for update;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  select count(*) into n from jo.entries where category_id = c.id;
  if n > 0 then
    raise exception 'Kategori % sudah punya % entri pendaftaran (termasuk yang dibatalkan), jadi tidak bisa dihapus. Nonaktifkan saja.', c.name_id, n;
  end if;
  if exists (select 1 from jo.bulk_rows r where r.data->>'category_id' = c.id::text or r.data->>'pair_category_id' = c.id::text) then
    raise exception 'Kategori % sedang dipakai di lembar pendaftaran massal, jadi tidak bisa dihapus. Nonaktifkan saja.', c.name_id;
  end if;
  delete from jo.categories where id = c.id;
  perform jo.log(st.id, 'kategori_dihapus_permanen', 'category', c.id::text,
    jsonb_build_object('category', c.name_id, 'code', c.code, 'reason', p_reason, 'data', to_jsonb(c)));
  return public.console_categories(c.discipline);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_partner_lead_delete(p_id uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_reg_control()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_reg_control_save(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_report()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v jsonb; v_now timestamptz := now();
begin
  st := jo.require_staff(array['owner','superadmin']);
  perform jo.expire_unpaid();

  with
  s as (select s.*, c.name club_name, c.kind club_kind, c.kab_kota club_kab, c.province club_prov, c.country club_country
          from jo.submissions s left join jo.clubs c on c.id = s.club_id
         where s.status <> 'dibatalkan'),
  a as (select a.*, s.discipline, s.status sst, s.payment_method pm, s.code sub_code, s.club_id, s.club_name,
               s.created_at sub_at, s.paid_at sub_paid_at,
               2026 - extract(year from a.birth_date)::int age
          from jo.athletes a join s on s.id = a.submission_id),
  e as (select e.*, s.discipline, s.status sst, s.club_id
          from jo.entries e join s on s.id = e.submission_id where e.status = 'aktif'),
  ea as (select ea.athlete_id, e.category_id, e.sst, e.id entry_id
           from jo.entry_athletes ea join e on e.id = ea.entry_id),
  pay as (select x.status, x.payment_method, count(*) subs, sum(x.na) athletes, sum(x.amt) amount
            from (select s.status, s.payment_method, (select count(*) from a where a.submission_id = s.id) na,
                         case when s.status = 'lunas' then coalesce(s.paid_amount, s.total_amount) else s.total_amount end amt
                    from s) x
           group by x.status, x.payment_method)
  select jsonb_build_object(
    'generated_at', v_now,
    'generated_by', st.name,
    'deadline', coalesce(jo.setting_text('registration_deadline'), '2026-11-30T23:59:59+07:00'),
    'event_start', '2026-12-12',
    'opened', (select min(created_at) from jo.submissions),

    'totals', jsonb_build_object(
      'submissions', (select count(*) from s),
      'athletes', (select count(*) from a),
      'people', (select count(distinct (jo.norm_name(full_name), birth_date)) from a),
      'athletes_paid', (select count(*) from a where sst = 'lunas'),
      'entries', (select count(*) from e),
      'teams', (select count(*) from jo.teams t join s on s.id = t.submission_id),
      'teams_paid', (select count(*) from jo.teams t join s on s.id = t.submission_id where s.status = 'lunas'),
      'clubs', (select count(distinct club_id) from s where club_id is not null),
      'male', (select count(*) from a where gender = 'M'),
      'female', (select count(*) from a where gender = 'F'),
      'wna', (select count(*) from a where nationality = 'WNA'),
      'under10', (select count(*) from a where age < 10),
      'paid_amount', (select coalesce(sum(coalesce(paid_amount, total_amount)),0) from s where status = 'lunas'),
      'outstanding', (select coalesce(sum(total_amount),0) from s where status <> 'lunas'),
      'cancelled_submissions', (select count(*) from jo.submissions where status = 'dibatalkan'),
      'cancelled_entries', (select count(*) from jo.entries x join s on s.id = x.submission_id where x.status = 'dibatalkan')),

    'by_discipline', (select coalesce(jsonb_agg(jsonb_build_object(
        'code', d.code, 'name', d.name_id,
        'submissions', (select count(*) from s where s.discipline = d.code),
        'athletes', (select count(*) from a where a.discipline = d.code),
        'athletes_paid', (select count(*) from a where a.discipline = d.code and a.sst = 'lunas'),
        'athletes_pending', (select count(*) from a where a.discipline = d.code and a.sst <> 'lunas'),
        'male', (select count(*) from a where a.discipline = d.code and a.gender = 'M'),
        'female', (select count(*) from a where a.discipline = d.code and a.gender = 'F'),
        'entries', (select count(*) from e where e.discipline = d.code),
        'teams', (select count(*) from jo.teams t join s on s.id = t.submission_id where t.discipline = d.code),
        'clubs', (select count(distinct club_id) from s where s.discipline = d.code and club_id is not null),
        'categories_used', (select count(distinct category_id) from e where e.discipline = d.code),
        'categories_total', (select count(*) from jo.categories c where c.discipline = d.code and c.active),
        'paid_amount', (select coalesce(sum(coalesce(paid_amount, total_amount)),0) from s where s.discipline = d.code and s.status = 'lunas'),
        'outstanding', (select coalesce(sum(total_amount),0) from s where s.discipline = d.code and s.status <> 'lunas'),
        'registration_open', d.registration_open
      ) order by d.sort), '[]'::jsonb) from jo.disciplines d),

    'payment', jsonb_build_object(
      'by_status', (select coalesce(jsonb_agg(jsonb_build_object('status', status, 'method', payment_method,
          'submissions', subs, 'athletes', athletes, 'amount', amount)), '[]'::jsonb) from pay),
      'open', (select coalesce(jsonb_agg(jsonb_build_object(
          'code', s.code, 'status', s.status, 'method', s.payment_method, 'discipline', s.discipline,
          'club', coalesce(s.club_name, '-'), 'contact', s.contact_name,
          'athletes', (select count(*) from a where a.submission_id = s.id),
          'amount', s.total_amount, 'created_at', s.created_at, 'proof_at', s.proof_uploaded_at,
          'note', s.verify_note) order by s.created_at), '[]'::jsonb)
        from s where s.status <> 'lunas'),
      'verify_hours', (select round(avg(extract(epoch from (verified_at - proof_uploaded_at)) / 3600)::numeric, 1)
          from s where s.status = 'lunas' and verified_at is not null and proof_uploaded_at is not null and verified_at > proof_uploaded_at),
      'refund_due', (select coalesce(sum(refund_due),0) from jo.bulk_batches)),

    'bulk', (select coalesce(jsonb_agg(jsonb_build_object(
        'label', coalesce(c.name, b.label), 'opened_at', b.opened_at, 'expires_at', b.expires_at,
        'completed', b.completed_at is not null,
        'draft_rows', (select count(*) from jo.bulk_rows r where r.bulk_id = b.id and r.batch_id is null and coalesce(r.data->>'full_name','') <> ''),
        'batches_paid', (select count(*) from jo.bulk_batches x where x.bulk_id = b.id and x.status = 'lunas'),
        'batches_open', (select count(*) from jo.bulk_batches x where x.bulk_id = b.id and x.status = 'menunggu'),
        'athletes_submitted', (select count(*) from a join jo.submissions s2 on s2.id = a.submission_id join jo.bulk_batches x on x.id = s2.bulk_batch_id where x.bulk_id = b.id),
        'amount_open', (select coalesce(sum(x.total),0) from jo.bulk_batches x where x.bulk_id = b.id and x.status = 'menunggu'),
        'refund_due', (select coalesce(sum(x.refund_due),0) from jo.bulk_batches x where x.bulk_id = b.id)
      ) order by b.seq), '[]'::jsonb)
      from jo.bulk_accounts b left join jo.clubs c on c.id = b.club_id
      where b.status = 'aktif' and lower(b.label) <> 'system owner'),

    'categories', (select coalesce(jsonb_agg(jsonb_build_object(
        'id', c.id, 'discipline', c.discipline, 'name', c.name_id, 'level', c.level, 'age', c.age_label,
        'gender', c.gender, 'type', c.entry_type, 'max_per_club', c.max_per_club, 'exhibition', c.exhibition,
        'entries', n.reg, 'entries_paid', n.paid, 'clubs', n.clubs, 'top_club', n.top_club,
        'athletes', n.ath
      ) order by c.discipline, c.sort), '[]'::jsonb)
      from jo.categories c
      cross join lateral (select count(*) reg, count(*) filter (where e.sst = 'lunas') paid,
                                 count(distinct e.club_id) clubs,
                                 coalesce((select max(k) from (select count(*) k from e e2 where e2.category_id = c.id group by e2.club_id) z), 0) top_club,
                                 (select count(*) from ea where ea.category_id = c.id) ath
                            from e where e.category_id = c.id) n
      where c.active),

    'ages', (select coalesce(jsonb_agg(jsonb_build_object('age', age, 'male', m, 'female', f) order by age), '[]'::jsonb)
      from (select age, count(*) filter (where gender = 'M') m, count(*) filter (where gender = 'F') f from a group by age) q),

    'regions', (select coalesce(jsonb_agg(jsonb_build_object('province', prov, 'kab_kota', kab, 'athletes', n, 'clubs', k) order by n desc, kab), '[]'::jsonb)
      from (select coalesce(nullif(a.province,''), case when a.nationality = 'WNA' then 'Luar negeri' else 'Tidak diisi' end) prov,
                   coalesce(nullif(a.kab_kota,''), case when a.nationality = 'WNA' then a.country else 'Tidak diisi' end) kab,
                   count(*) n, count(distinct a.club_id) k
              from a group by 1, 2) q),

    'clubs', (select coalesce(jsonb_agg(jsonb_build_object(
        'name', q.name, 'kind', q.kind, 'kab_kota', q.kab, 'province', q.prov, 'country', q.country,
        'submissions', q.subs, 'athletes', q.ath, 'paid', q.paid, 'pending', q.ath - q.paid,
        'male', q.m, 'female', q.f, 'entries', q.ent, 'teams', q.teams,
        'paid_amount', q.paid_amt, 'outstanding', q.out_amt, 'disciplines', q.discs, 'first_at', q.first_at
      ) order by q.ath desc, q.name), '[]'::jsonb)
      from (select s.club_id, coalesce(max(s.club_name), 'Tanpa klub') name, max(s.club_kind) kind,
                   coalesce(max(s.club_kab), (select a.kab_kota from a where a.club_id is not distinct from s.club_id and a.kab_kota is not null group by a.kab_kota order by count(*) desc limit 1)) kab,
                   coalesce(max(s.club_prov), (select a.province from a where a.club_id is not distinct from s.club_id and a.province is not null group by a.province order by count(*) desc limit 1)) prov,
                   max(s.club_country) country, count(*) subs,
                   (select count(*) from a where a.club_id is not distinct from s.club_id) ath,
                   (select count(*) from a where a.club_id is not distinct from s.club_id and a.sst = 'lunas') paid,
                   (select count(*) from a where a.club_id is not distinct from s.club_id and a.gender = 'M') m,
                   (select count(*) from a where a.club_id is not distinct from s.club_id and a.gender = 'F') f,
                   (select count(*) from e where e.club_id is not distinct from s.club_id) ent,
                   (select count(*) from jo.teams t join s s2 on s2.id = t.submission_id where s2.club_id is not distinct from s.club_id) teams,
                   coalesce(sum(coalesce(s.paid_amount, s.total_amount)) filter (where s.status = 'lunas'), 0) paid_amt,
                   coalesce(sum(s.total_amount) filter (where s.status <> 'lunas'), 0) out_amt,
                   (select jsonb_object_agg(z.discipline, z.n) from (select a.discipline, count(*) n from a where a.club_id is not distinct from s.club_id group by a.discipline) z) discs,
                   min(s.created_at) first_at
              from s group by s.club_id) q
      where q.ath > 0),

    'compliance', (select coalesce(jsonb_agg(jsonb_build_object(
        'code', d.code,
        'docs_waiting', (select count(*) from a where a.discipline = d.code and a.doc_status = 'menunggu'),
        'docs_invalid', (select count(*) from a where a.discipline = d.code and a.doc_status = 'tidak_valid'),
        'docs_valid', (select count(*) from a where a.discipline = d.code and a.doc_status = 'valid'),
        'no_bpjs', (select count(*) from a where a.discipline = d.code and a.bpjs_path is null),
        'no_photo', (select count(*) from a where a.discipline = d.code and a.photo_path is null),
        'no_akte', (select count(*) from a where a.discipline = d.code and a.nationality = 'WNI' and a.akte_path is null),
        'priangan_waiting', (select count(*) from e where e.discipline = d.code and e.priangan_status = 'menunggu'),
        'priangan_ok', (select count(*) from e where e.discipline = d.code and e.priangan_status = 'disetujui'),
        'priangan_rejected', (select count(*) from e where e.discipline = d.code and e.priangan_status = 'ditolak'),
        'music_ok', (select count(*) from e where e.discipline = d.code and e.music_status = 'ok'),
        'music_waiting', (select count(*) from e where e.discipline = d.code and e.music_status = 'menunggu'),
        'music_missing', (select count(*) from e where e.discipline = d.code and e.music_status = 'belum'),
        'music_broken', (select count(*) from e where e.discipline = d.code and e.music_status = 'tidak_bisa')
      ) order by d.sort), '[]'::jsonb) from jo.disciplines d),

    'weekly', (select coalesce(jsonb_agg(jsonb_build_object('week', wk, 'submissions', subs, 'athletes', ath, 'paid', paid) order by wk), '[]'::jsonb)
      from (select date_trunc('week', a.sub_at at time zone 'Asia/Jakarta')::date wk, count(distinct a.submission_id) subs, count(*) ath,
                   count(*) filter (where a.sst = 'lunas') paid from a group by 1) q),
    'daily', (select coalesce(jsonb_agg(jsonb_build_object('day', dy, 'athletes', coalesce(n, 0)) order by dy), '[]'::jsonb)
      from (select g::date dy, (select count(*) from a where (a.sub_at at time zone 'Asia/Jakarta')::date = g::date) n
              from generate_series((v_now at time zone 'Asia/Jakarta')::date - 13, (v_now at time zone 'Asia/Jakarta')::date, interval '1 day') g) q),

    'athletes', (select coalesce(jsonb_agg(jsonb_build_object(
        'no', a.athlete_no, 'name', a.full_name, 'gender', a.gender, 'birth_date', a.birth_date, 'age', a.age,
        'nationality', a.nationality, 'kab_kota', a.kab_kota, 'province', a.province, 'country', a.country,
        'club', coalesce(a.club_name, '-'), 'discipline', a.discipline,
        'categories', (select string_agg(c.name_id, '; ' order by c.sort) from ea join jo.categories c on c.id = ea.category_id where ea.athlete_id = a.id),
        'team', (select string_agg(t.name || ' (' || t.level || ')', '; ') from jo.team_members tm join jo.teams t on t.id = tm.team_id where tm.athlete_id = a.id),
        'submission', a.sub_code, 'status', a.sst, 'method', a.pm, 'doc_status', a.doc_status,
        'bpjs', a.bpjs_path is not null, 'registered_at', a.sub_at, 'paid_at', a.sub_paid_at
      ) order by a.discipline, a.club_name, a.full_name), '[]'::jsonb) from a)
  ) into v;

  perform jo.log(st.id, 'laporan_diunduh', 'laporan', null, jsonb_build_object('athletes', v->'totals'->'athletes'));
  return v;
end $function$
;

CREATE OR REPLACE FUNCTION public.console_roster_save(p_session integer, p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_sim_draw(p_category integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_sim_startlist_save(p_category integer, p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_sim_wipe()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_judging();
  if not (st.is_dummy or st.role in ('owner','superadmin')) then
    raise exception 'Hanya kode dummy, owner, atau superadmin yang bisa menghapus simulasi.' using hint = 'ERR_FORBIDDEN';
  end if;
  return jo.sim_wipe(st.id, 'tombol hapus simulasi');
end $function$
;

CREATE OR REPLACE FUNCTION public.console_staff_create(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return jo.staff_create(st, p);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_submission(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_update_contact(p_id uuid, p_patch jsonb, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  if v_name is distinct from s.contact_name then perform jo.mark_aic_sub(s.id); end if;
  if v_email is distinct from s.contact_email and s.status <> 'dibatalkan' then perform jo.queue_link_email(s.id); end if;
  return public.console_submission(s.id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_wa_settings(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_stats()
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION public.public_team_results(p_discipline text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object(
    'discipline', tl.discipline, 'level', tl.level, 'published_at', tl.published_at,
    'results', jo.team_results(tl.discipline, tl.level, false)
  ) order by tl.discipline, (select min(c.sort) from jo.categories c where c.discipline = tl.discipline and c.level = tl.level)), '[]'::jsonb)
  from jo.team_levels tl
  where tl.published and (p_discipline is null or tl.discipline = p_discipline)
$function$
;

CREATE OR REPLACE FUNCTION public.wa_report(p_secret text, p_results jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_deadline()
 RETURNS timestamp with time zone
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce((jo.setting_text('registration_deadline'))::timestamptz, now() + interval '30 days')
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_payload(b jo.bulk_accounts, p_batch uuid, p_disc text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.category_mismatch(c jo.categories, p_gender text, p_birth date)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.entry_athletes_json(p_entry uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object(
      'id', a.id, 'name', a.full_name, 'athlete_no', a.athlete_no, 'gender', a.gender)
      order by a.sort, a.full_name), '[]'::jsonb)
  from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
  where ea.entry_id = p_entry
$function$
;

CREATE OR REPLACE FUNCTION jo.h(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select replace(replace(replace(replace(replace(coalesce(t,''),
    '&','&amp;'), '<','&lt;'), '>','&gt;'), '"','&quot;'), '''','&#39;')
$function$
;

CREATE OR REPLACE FUNCTION jo.new_staff_code()
 RETURNS text
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  select 'JO-' || jo.rand_code(4) || '-' || jo.rand_code(4)
$function$
;

CREATE OR REPLACE FUNCTION jo.panel_keys(p jo.judge_panels)
 RETURNS text[]
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select array_agg(k) from (
    select (sl->>'key') || case when r = 1 then '' else '@' || r end as k
      from generate_series(1, greatest(coalesce(p.runs,1),1)) r cross join jsonb_array_elements(coalesce(p.slots,'[]'::jsonb)) sl
    union all
    select f || case when r = 1 then '' else '@' || r end
      from generate_series(1, greatest(coalesce(p.runs,1),1)) r cross join unnest(array['RERATA','AKHIR']) f where p.sheet = 'artistik'
  ) q
$function$
;

CREATE OR REPLACE FUNCTION jo.rule_defaults()
 RETURNS jsonb
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'guardian_age', 18,
    'proof_minutes', 15,
    'rate_per_hour', 12,
    'pair_with_individual', jsonb_build_array('AER'),
    'priangan', jsonb_build_object('wni', true, 'athlete_province', 'Jawa Barat', 'club_province', 'Jawa Barat', 'wna_club', false),
    'docs', jsonb_build_object(
      'WNI', jsonb_build_object('akte','wajib','ktp','opsional','ijazah','opsional','bpjs','opsional','passport','tidak','photo','wajib'),
      'WNA', jsonb_build_object('akte','tidak','ktp','tidak','ijazah','tidak','bpjs','tidak','passport','wajib','photo','wajib')))
$function$
;

CREATE OR REPLACE FUNCTION jo.site_url()
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select rtrim(coalesce(jo.setting_text('site_url'), 'https://gimnastikjabar.or.id/'), '/') || '/'
$function$
;

CREATE OR REPLACE FUNCTION jo.status_link(p_code text, p_token text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jo.site_url() || 'status.html?k=' || p_code || '&t=' || p_token
$function$
;

CREATE OR REPLACE FUNCTION jo.team_results(p_disc text, p_level text, p_with_codes boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare res jsonb; v_count integer := coalesce(jo.setting_int('team_counting'), 4);
begin
  with t as (
    select tm.id, tm.name, tm.submission_id, s.code, coalesce(k.name, 'Perorangan') as club,
           coalesce(k.kab_kota, (select mode() within group (order by jo.entry_region(z.entry_id)) from jo.team_members z where z.team_id = tm.id), k.country) as region
      from jo.teams tm join jo.submissions s on s.id = tm.submission_id
      left join jo.clubs k on k.id = s.club_id
     where tm.discipline = p_disc and tm.level = p_level and s.status = 'lunas'
  ),
  m as (
    select x.team_id, x.entry_id, x.athlete_id, x.team_only, x.cert_code, x.sort, e.session_id, e.status = 'dns' as dns,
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
           count(total) as n_scored, count(*) filter (where not dns) as n_members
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
          'category', mr.category, 'session_id', mr.session_id, 'team_only', mr.team_only, 'total', mr.total,
          'dns', mr.dns, 'counted', mr.rn <= v_count and mr.total is not null,
          'cert_code', case when p_with_codes then mr.cert_code end) order by mr.rn), '[]'::jsonb)
        from mr where mr.team_id = rk.id)
    ) order by rk.rnk nulls last, rk.name), '[]'::jsonb)
  into res from rk;
  return res;
end $function$
;

CREATE OR REPLACE FUNCTION public.console_athlete_files(p_athlete uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_delete(p_id uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_withdraw(p_id uuid, p_row integer, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; b jo.bulk_accounts; v_res jsonb;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  v_res := jo.bulk_withdraw(b, p_row, st.name, st.id, jo.need_reason(p_reason));
  perform jo.log(st.id, 'massal_' || (v_res->>'kind'), 'bulk', b.id::text,
    jsonb_build_object('club', b.label, 'row_no', p_row, 'amount', v_res->'amount', 'refund', v_res->'refund', 'reason', p_reason));
  return v_res;
end $function$
;

CREATE OR REPLACE FUNCTION public.console_delete_issue(p_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_delete_jury(p_id uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_merge_category(p_from integer, p_to integer, p_entries uuid[], p_reason text, p_close boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; c_from jo.categories; c_to jo.categories; eid uuid; v_name text; n integer := 0;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c_from from jo.categories where id = p_from;
  select * into c_to from jo.categories where id = p_to;
  if c_from.id is null or c_to.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  if c_from.id = c_to.id then raise exception 'Pilih kategori tujuan yang berbeda.'; end if;
  perform jo.check_discipline(st, c_from.discipline);
  if length(btrim(coalesce(p_reason, ''))) < 3 then raise exception 'Tulis alasan penggabungan.'; end if;
  if coalesce(array_length(p_entries, 1), 0) = 0 and not p_close then raise exception 'Pilih minimal satu atlet.'; end if;
  foreach eid in array coalesce(p_entries, '{}') loop
    if not exists (select 1 from jo.entries where id = eid and category_id = c_from.id) then
      raise exception 'Ada entri yang sudah tidak ada di kategori ini. Muat ulang halaman.';
    end if;
    select string_agg(a.full_name, ' & ') into v_name from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id where ea.entry_id = eid;
    begin
      perform public.console_move_entry(eid, c_to.id, btrim(p_reason));
    exception when others then
      raise exception '%: %', coalesce(v_name, 'Entri'), sqlerrm;
    end;
    n := n + 1;
  end loop;
  if p_close then
    if st.role not in ('owner','superadmin') then raise exception 'Menutup kategori hanya oleh owner atau superadmin.'; end if;
    if exists (select 1 from jo.entries e join jo.submissions s on s.id = e.submission_id
                where e.category_id = c_from.id and s.status <> 'dibatalkan' and e.status <> 'dibatalkan') then
      raise exception 'Kategori asal masih berisi atlet, jadi belum bisa ditutup. Pindahkan semua atlet atau hapus centang Tutup.';
    end if;
    update jo.categories set active = false where id = c_from.id;
  end if;
  perform jo.log(st.id, 'kategori_digabung', 'category', c_from.id::text,
    jsonb_build_object('from', c_from.name_id, 'to', c_to.name_id, 'moved', n, 'closed', p_close, 'reason', btrim(p_reason)));
  return public.console_categories(c_from.discipline);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_outbox()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_remove_entry(p_entry uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_set_athletes_directory(p_mode text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  if p_mode not in ('auto','on','off') then raise exception 'Mode tidak dikenal.' using hint = 'ERR_MODE'; end if;
  insert into jo.settings (key, value, updated_at, updated_by) values ('athletes_directory', to_jsonb(p_mode), now(), st.id)
  on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
  perform jo.log(st.id, 'pengaturan_diubah', 'setting', 'athletes_directory', jsonb_build_object('value', p_mode));
  return public.console_athletes_directory();
end $function$
;

CREATE OR REPLACE FUNCTION public.console_td_confirm(p_category integer, p_step text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
    select count(*) into v_pending from jo.entries e join jo.submissions s on s.id = e.submission_id
     where e.category_id = c.id and e.status = 'aktif' and not coalesce(e.team_only, false)
       and (s.status = 'lunas' or coalesce(e.in_startlist, false))
       and not exists (select 1 from jo.jscores j where j.entry_id = e.id and j.mode = 'real' and j.status = 'verified' and not j.practice);
    if v_pending > 0 then
      raise exception 'Masih ada % atlet di kategori ini yang belum bertanding (sesi berikutnya) atau belum punya nilai terverifikasi. Medali serba bisa menunggu semua atlet; atlet yang tidak hadir ditandai DNS.', v_pending;
    end if;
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_update_athlete(p_athlete uuid, p_patch jsonb, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  if exists (select 1 from jo.athletes n where n.id = a.id and (n.full_name, n.birth_date, n.gender, n.nationality, n.country, n.province, n.kab_kota)
                 is distinct from (a.full_name, a.birth_date, a.gender, a.nationality, a.country, a.province, a.kab_kota)) then
    perform jo.mark_aic(a.id);
  end if;
  perform jo.log(st.id, 'data_atlet_diubah', 'athlete', a.id::text,
    jsonb_build_object('reason', p_reason, 'before', (select jsonb_object_agg(x.key, b->x.key) from jsonb_object_keys(p_patch) x(key)), 'after', p_patch));
  return public.console_submission(s.id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_update_category(p_id integer, p_patch jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; c jo.categories; k text;
  allowed text[] := array['name_id','name_en','age_label','birth_year_min','birth_year_max','fee','apparatus',
                          'max_per_club','allow_priangan','medal_rule','exhibition','active','note','sort',
                          'level','division','gender','entry_type','jabar_only','code'];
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
  if p_patch ? 'gender' and p_patch->>'gender' not in ('M','F','X') then raise exception 'Jenis kelamin kategori tidak valid.'; end if;
  if p_patch ? 'entry_type' and p_patch->>'entry_type' not in ('individual','pair') then raise exception 'Jenis nomor tidak valid.'; end if;
  if coalesce(p_patch->>'entry_type', c.entry_type) = 'individual' and coalesce(p_patch->>'gender', c.gender) = 'X' then
    raise exception 'Kategori perorangan harus putra atau putri. "Campuran" hanya untuk pasangan.';
  end if;
  if p_patch ? 'level' and length(trim(coalesce(p_patch->>'level',''))) < 1 then raise exception 'Isi level kategori.'; end if;
  if p_patch ? 'code' then
    if coalesce(p_patch->>'code','') !~ '^[A-Z0-9][A-Z0-9-]{1,30}$' then raise exception 'Kode kategori hanya huruf kapital, angka, dan tanda hubung.'; end if;
    if exists (select 1 from jo.categories where code = p_patch->>'code' and id <> c.id) then raise exception 'Kode % sudah dipakai kategori lain.', p_patch->>'code'; end if;
  end if;
  if nullif(p_patch->>'birth_year_min','')::integer > nullif(p_patch->>'birth_year_max','')::integer then
    raise exception 'Tahun lahir paling awal tidak boleh setelah tahun lahir paling akhir.';
  end if;
  if (p_patch ? 'fee') and coalesce((p_patch->>'fee')::integer, -1) < 0 then raise exception 'Biaya tidak boleh negatif.'; end if;
  update jo.categories set
    name_id = coalesce(nullif(trim(p_patch->>'name_id'),''), name_id),
    name_en = coalesce(nullif(trim(p_patch->>'name_en'),''), name_en),
    age_label = case when p_patch ? 'age_label' then nullif(trim(p_patch->>'age_label'),'') else age_label end,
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
    sort = coalesce((p_patch->>'sort')::integer, sort),
    level = coalesce(nullif(trim(p_patch->>'level'),''), level),
    division = case when p_patch ? 'division' then nullif(trim(p_patch->>'division'),'') else division end,
    gender = coalesce(p_patch->>'gender', gender),
    entry_type = coalesce(p_patch->>'entry_type', entry_type),
    jabar_only = coalesce((p_patch->>'jabar_only')::boolean, jabar_only),
    code = coalesce(nullif(p_patch->>'code',''), code)
  where id = c.id;
  if not (p_patch ? 'age_label') then perform jo.category_relabel(c.id, c); end if;
  perform jo.log(st.id, 'kategori_diubah', 'category', c.id::text,
    jsonb_build_object('category', c.name_id,
      'before', (select jsonb_object_agg(x.key, to_jsonb(c)->x.key) from jsonb_object_keys(p_patch) x(key)), 'after', p_patch));
  return public.console_categories(c.discipline);
end $function$
;

CREATE OR REPLACE FUNCTION public.jo_is_staff(p_roles text[])
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (
    select 1 from jo.staff s join jo.staff_sessions ss on ss.staff_id = s.id
     where ss.uid = auth.uid() and ss.expires_at > now() and s.active and s.role = any(p_roles))
$function$
;

CREATE OR REPLACE FUNCTION public.music_job_save(p_key text, p_entry uuid, p_app text, p_status text, p_path text, p_name text, p_bytes integer, p_mime text, p_note text, p_candidates jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if p_key is null or p_key <> (select value #>> '{}' from jo.settings where key = 'rg_copy_key') then raise exception 'forbidden'; end if;
  update jo.rg_music set status = case when p_status = 'retry' and attempts < 3 then 'pending' when p_status = 'retry' then 'fail' else p_status end,
     path = coalesce(p_path, path), file_name = coalesce(p_name, file_name),
     bytes = coalesce(p_bytes, bytes), mime = coalesce(p_mime, mime), note = p_note, candidates = coalesce(p_candidates, candidates),
     copied_at = case when p_status = 'ok' then now() else copied_at end, updated_at = now()
   where entry_id = p_entry and apparatus = upper(p_app) and source = 'drive';
end $function$
;

CREATE OR REPLACE FUNCTION public.public_attach_proof(p_code text, p_token text, p_path text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_withdraw(p_code text, p_person text, p_row integer, p_reason text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare b jo.bulk_accounts;
begin
  b := jo.bulk_auth(p_code, p_person, true);
  return jo.bulk_withdraw(b, p_row, jo.bulk_person_name(b, p_person), null, p_reason);
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_cancel(b jo.bulk_accounts, p_batch uuid, p_mode text, p_person text, p_staff uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.dir_cards()
 RETURNS TABLE(kind text, id uuid, name text, gender text, discipline text, club text, region text, cats_id text[], cats_en text[], photo text, members text[], has_detail boolean, haystack text, photo_hidden boolean)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
           true as has_detail,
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
$function$
;

CREATE OR REPLACE FUNCTION jo.dir_entry_json(p_entry uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare en jo.entries; c jo.categories; ses jo.sessions; r jsonb; out jsonb;
begin
  select * into en from jo.entries where id = p_entry;
  select * into c from jo.categories where id = en.category_id;
  out := jsonb_build_object('category_id', c.id, 'discipline', c.discipline, 'name_id', c.name_id, 'name_en', c.name_en,
                            'team_only', en.team_only, 'dns', en.status = 'dns');
  if c.startlist_published then
    select * into ses from jo.sessions where id = en.session_id;
    out := out || jsonb_build_object('schedule', jsonb_build_object(
      'session', ses.name, 'day', ses.day, 'start_time', ses.start_time, 'group_no', en.group_no, 'group', en.group_label, 'lane', en.lane, 'start_order', en.start_order, 'end_time', ses.end_time));
  end if;
  if c.results_published then
    select x into r from jsonb_array_elements(jo.category_results(c.id)) x where x->>'entry_id' = p_entry::text;
    if r is not null then
      out := out || jsonb_build_object('result', jsonb_build_object(
        'rank', r->'rank', 'total', r->'total', 'medal', r->'medal', 'mini', r->'mini', 'award_rank', r->'award_rank',
        'app_medals', r->'app_medals', 'scores', r->'scores', 'apparatus', to_jsonb(c.apparatus), 'priangan_rank', r->'priangan_rank', 'priangan_medal', r->'priangan_medal',
        'exhibition', c.exhibition));
    end if;
  end if;
  return out;
end $function$
;

CREATE OR REPLACE FUNCTION jo.email_team(p_sub uuid, p_lang text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.j_day()
 RETURNS date
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(
    (select (value #>> '{}')::date from jo.settings where key = 'j_day_test' and value is not null and value <> 'null'::jsonb),
    (select min(x.day) from jo.staff_sessions ss
       join jo.sessions x on jo.disc_group_of(x.discipline) = ss.disc_group
      where ss.uid = auth.uid() and ss.console = 'juri'
        and x.day >= (now() at time zone 'Asia/Jakarta')::date
        and exists (select 1 from jo.settings s where s.key = 'rg_preview_staff' and s.value ? ss.staff_id::text)),
    (select min(x.day) from jo.sessions x where x.day >= (now() at time zone 'Asia/Jakarta')::date),
    (now() at time zone 'Asia/Jakarta')::date)
$function$
;

CREATE OR REPLACE FUNCTION jo.jsheet_entries(p_cat integer, v_mode text, v_full boolean, v_day date)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
    declare c jo.categories;
    begin
      select * into c from jo.categories where id = p_cat;
      return (select coalesce(jsonb_agg(jsonb_build_object(
        'entry_id', e.id, 'name', jo.entry_name_mode(e.id, v_mode), 'club', jo.entry_club_label(e.id), 'session_id', e.session_id,
        'group_no', case when v_mode = 'dummy' then so.group_no else e.group_no end,
        'start_order', case when v_mode = 'dummy' then so.start_order else e.start_order end,
        'app_order', case when v_mode = 'dummy' then null else e.app_order end,
        'status', e.status,
        'session', (select name from jo.sessions where id = e.session_id), 'group_label', e.group_label, 'lane', e.lane, 'paid', s.status = 'lunas',
        'athletes', case when v_mode = 'real' then coalesce((select ac.val from jo.jathletes_cache ac where ac.entry_id = e.id), jo.j_entry_athletes(e.id)) end,
        'scores', (select coalesce(jsonb_object_agg(j.apparatus, jsonb_build_object(
              'id', j.id, 'slots', j.slots, 'flags', j.flags, 'd', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total,
              'status', j.status, 'note', j.note, 'updated_at', j.updated_at,
              'entered_by', (select name from jo.staff where id = j.entered_by),
              'verified_by', (select name from jo.staff where id = j.verified_by), 'verified_at', j.verified_at, 'practice', j.practice,
              'changes', (select jsonb_agg(jsonb_build_object('at', l.at, 'action', l.action, 'reason', l.reason,
                  'by', (select name from jo.staff where id = l.by_staff), 'old', l.old_val->>'total', 'new', l.new_val->>'total') order by l.at)
                from jo.jscore_log l where l.jscore_id = j.id and l.action in ('koreksi','tukar','batal_verifikasi')))), '{}'::jsonb)
            from jo.jscores j where j.entry_id = e.id and j.mode = v_mode),
        'in_session', jo.j_in_session(e.id)
      ) order by case when v_mode = 'dummy' then so.group_no else e.group_no end nulls last,
                 case when v_mode = 'dummy' then so.start_order else e.start_order end nulls last, e.created_at), '[]'::jsonb)
      from jo.entries e join jo.submissions s on s.id = e.submission_id
      left join jo.sim_order so on so.entry_id = e.id and so.category_id = c.id
      left join jo.sessions ss on ss.id = e.session_id
      where e.category_id = c.id and e.status in ('aktif','dns') and (s.status = 'lunas' or e.in_startlist)
        and (v_full or ss.day = v_day));
    end $function$
;

CREATE OR REPLACE FUNCTION jo.jsheet_others(p_cat integer, v_mode text, v_full boolean, v_day date)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'jo', 'public'
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object(
    'entry_id', o.id, 'category_id', o.category_id, 'cat_name', oc.name_id, 'age_label', oc.age_label, 'level', oc.level,
    'name', jo.entry_name_mode(o.id, v_mode), 'club', jo.entry_club_label(o.id),
    'session_id', o.session_id, 'group_no', o.group_no, 'group_label', o.group_label, 'lane', o.lane,
    'start_order', o.start_order, 'app_order', o.app_order, 'status', o.status) order by o.group_no, o.start_order), '[]'::jsonb)
  from jo.entries o
  join jo.submissions s on s.id = o.submission_id
  join jo.categories oc on oc.id = o.category_id
  left join jo.sessions ss on ss.id = o.session_id
  where v_mode = 'real' and o.category_id <> p_cat and o.status in ('aktif','dns') and (s.status = 'lunas' or o.in_startlist)
    and (v_full or ss.day = v_day)
    and exists (select 1 from jo.entries e where e.category_id = p_cat and e.status in ('aktif','dns')
                and e.session_id = o.session_id and e.group_no = o.group_no)
$function$
;

CREATE OR REPLACE FUNCTION jo.live_ping_cat(p_mode text, p_cat integer)
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  begin update jo.live_cache set at = '-infinity'; exception when others then null; end;
  begin update jo.live_ver set v = v + 1, at = now() where id = 1; exception when others then null; end;
  perform realtime.send(jsonb_build_object('mode', p_mode, 'cat', p_cat, 't', extract(epoch from now())), 'tick', 'jo-live:' || p_mode, true);
exception when others then null;
end $function$
;

CREATE OR REPLACE FUNCTION jo.live_seat(p_client text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.name_case(p text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case when p is null then null else jo.cap_words((
    select coalesce(string_agg(case when w ~ '[[:lower:]]' then w else lower(w) end, ' ' order by o), '')
    from regexp_split_to_table(regexp_replace(btrim(p), '\s+', ' ', 'g'), ' ') with ordinality as t(w, o))) end
$function$
;

CREATE OR REPLACE FUNCTION jo.pm_require(p_area text)
 RETURNS jo.staff
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.queue_bulk_aic_email(p_batch uuid)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare bt jo.bulk_batches; b jo.bulk_accounts; s jo.submissions; body text; v_upd text; cc text; v_secs text := ''; v_to text;
begin
  select * into bt from jo.bulk_batches where id = p_batch;
  select * into b from jo.bulk_accounts where id = bt.bulk_id;
  v_to := coalesce(b.owner_email, (select contact_email from jo.submissions where bulk_batch_id = bt.id order by code limit 1));
  if v_to is null then raise exception 'Email pemilik pendaftaran massal belum ada.'; end if;
  select string_agg(jo.h(a.full_name) || coalesce(' (' || jo.h(a.athlete_no) || ')', ''), ', ' order by s2.code, a.sort)
    into v_upd from jo.athletes a join jo.submissions s2 on s2.id = a.submission_id
   where s2.bulk_batch_id = bt.id and s2.status = 'lunas' and a.aic_update_pending;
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.queue_email(p_sub uuid, p_kind text, p_to text, p_cc text, p_subject text, p_html text)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  insert into jo.outbox (kind, submission_id, to_email, cc, subject, html)
  values (p_kind, p_sub, p_to, nullif(p_cc,''), p_subject, p_html);
$function$
;

CREATE OR REPLACE FUNCTION jo.rg_live_now(p_practice boolean)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'play_id', j.id, 'at', coalesce(j.submitted_at, j.entered_at, j.verified_at), 'entry_id', e.id, 'apparatus', j.apparatus, 'app_name', jo.apparatus_label('RG', j.apparatus),
    'name', jo.entry_name_mode(e.id, 'real'), 'club', jo.entry_club_label(e.id),
    'city', (select coalesce(k.kab_kota, a.kab_kota) from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
               left join jo.submissions s on s.id = a.submission_id left join jo.clubs k on k.id = s.club_id where ea.entry_id = e.id order by a.sort limit 1),
    'category', c.name_id, 'panel', (select x.panel from jo.sessions x where x.id = e.session_id), 'dns', false,
    'score', jsonb_build_object('db', nullif(replace(j.slots->>'DB', ',', '.'), '')::numeric, 'da', nullif(replace(j.slots->>'DA', ',', '.'), '')::numeric,
       'd', j.d, 'a', j.a, 'e', j.e, 'pen', j.pen, 'total', j.total, 'status', j.status, 'practice', j.practice, 'at', j.updated_at))
    from jo.jscores j join jo.entries e on e.id = j.entry_id join jo.categories c on c.id = e.category_id
   where c.discipline = 'RG' and e.status = 'aktif' and j.mode = 'real' and j.status in ('submitted','verified') and (p_practice or not j.practice)
     and coalesce(j.submitted_at, j.entered_at, j.verified_at) >= ((now() at time zone 'Asia/Jakarta')::date::timestamp at time zone 'Asia/Jakarta')
   order by coalesce(j.submitted_at, j.entered_at, j.verified_at) desc, j.id desc limit 1
$function$
;

CREATE OR REPLACE FUNCTION jo.wa_phone(p text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case
    when d ~ '^0' then '62' || substr(d, 2)
    when d ~ '^8' then '62' || d
    else d end
  from (select regexp_replace(coalesce(p, ''), '[^0-9]', '', 'g') as d) x
$function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_batch_brief(p_batch uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; bt jo.bulk_batches;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into bt from jo.bulk_batches where id = p_batch;
  if bt.id is null then raise exception 'Batch tidak ditemukan.'; end if;
  return jsonb_build_object('id', bt.id, 'code', bt.code, 'bulk_id', bt.bulk_id, 'status', bt.status, 'total', bt.total,
    'created_at', bt.created_at, 'manager', jo.bulk_is_manager(st),
    'club', (select coalesce(c.name, b.label) from jo.bulk_accounts b left join jo.clubs c on c.id = b.club_id where b.id = bt.bulk_id),
    'paid_verified', (select coalesce(sum(amount),0) from jo.bulk_payments where batch_id = bt.id and status = 'cocok'),
    'paid_pending', (select coalesce(sum(amount),0) from jo.bulk_payments where batch_id = bt.id and status = 'menunggu'));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_unlock_row(p_id uuid, p_row integer, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; b jo.bulk_accounts; v_res jsonb; v_snap jsonb; v_no integer;
begin
  st := jo.bulk_admin();
  if length(trim(coalesce(p_reason, ''))) < 3 then raise exception 'Tulis alasan (masuk riwayat).'; end if;
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  if not exists (select 1 from jo.bulk_rows where bulk_id = b.id and row_no = p_row and batch_id is not null) then
    raise exception 'Baris % bukan baris terkirim.', p_row;
  end if;
  v_res := jo.bulk_withdraw(b, p_row, st.name, st.id, 'Dibuka kembali untuk diperbaiki: ' || trim(p_reason));
  select snap->'row' into v_snap from jo.bulk_actions where id = (v_res->>'action')::bigint;
  v_no := jo.bulk_put_row(v_snap, null);
  update jo.bulk_rows set updated_by = st.name || ' (panitia, dibuka kembali)' where bulk_id = b.id and row_no = v_no;
  update jo.bulk_actions set reason = 'Dibuka kembali sebagai draf: ' || trim(p_reason) where id = (v_res->>'action')::bigint;
  perform jo.bulk_add_log(b.id, st.name, 'baris_dibuka_kembali', jsonb_build_object('row_no', v_no, 'name', v_snap->'data'->>'full_name',
    'amount', v_res->'amount', 'refund', v_res->'refund', 'note', trim(p_reason)));
  perform jo.log(st.id, 'massal_baris_dibuka', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'row_no', v_no, 'reason', trim(p_reason)));
  return public.console_bulk(b.id) || jsonb_build_object('unlocked_row', v_no, 'refund', v_res->'refund');
end $function$
;

CREATE OR REPLACE FUNCTION public.console_delete_athlete(p_athlete uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  v_e := array(select ea.entry_id from jo.entry_athletes ea where ea.athlete_id = a.id);
  delete from jo.score_log where entry_id in (select unnest(v_e));
  delete from jo.scores where entry_id in (select unnest(v_e));
  delete from jo.music_log where entry_id in (select unnest(v_e));
  delete from jo.team_members where athlete_id = a.id or entry_id in (select unnest(v_e));
  delete from jo.entry_athletes where entry_id in (select unnest(v_e));
  delete from jo.entries where id = any(v_e);
  delete from jo.athletes where id = a.id;
  if s.status <> 'lunas' then
    select coalesce(sum(fee), 0) + s.team_amount into v_base from jo.entries where submission_id = s.id and status <> 'dibatalkan';
    update jo.submissions set base_amount = v_base, priangan_amount = 0,
      total_amount = v_base + unique_code, updated_at = now() where id = s.id;
  end if;
  perform jo.log(st.id, 'atlet_dihapus', 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'athlete', a.full_name, 'athlete_no', a.athlete_no, 'birth_date', a.birth_date,
                       'reason', trim(p_reason), 'old_total', s.total_amount));
  return jsonb_build_object('ok', true, 'files', v_files);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_issue_comment(p_id bigint, p_body text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; i jo.issues;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','juri']);
  select * into i from jo.issues where id = p_id for update;
  if i.id is null or not jo.issue_visible(st, i) then raise exception 'Laporan tidak ditemukan.'; end if;
  if length(trim(coalesce(p_body,''))) < 1 then raise exception 'Tulis tanggapan.'; end if;
  insert into jo.issue_comments (issue_id, staff_id, staff_name, body) values (i.id, st.id, st.name, trim(p_body));
  update jo.issues set updated_at = now() where id = i.id;
  return public.console_issue(i.id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_log(p_category integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_queue()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; g text; v_mode text;
begin
  st := jo.require_judging();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  v_mode := jo.mode_of(st);
  return (select coalesce(jsonb_agg(jsonb_build_object(
      'id', j.id, 'entry_id', j.entry_id, 'apparatus', j.apparatus, 'slots', j.slots,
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_log_files_removed(p_count integer, p_context text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  perform jo.log(st.id, 'berkas_dihapus', 'storage', coalesce(p_context, '-'), jsonb_build_object('count', p_count));
  return jsonb_build_object('ok', true);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_save_startlist(p_category integer, p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.jo_hasil_photo(p_name text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (select 1 from jo.athletes a where a.photo_path = p_name and jo.hasil_photo_ok(a.id))
$function$
;

CREATE OR REPLACE FUNCTION public.public_faq_count()
 RETURNS integer
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select count(*)::integer from jo.faq_items i join jo.faq_categories c on c.key = i.category
   where i.status = 'terbit' and c.active
$function$
;

CREATE OR REPLACE FUNCTION public.public_live_leave(p_client text)
 RETURNS void
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  delete from jo.live_viewers where client = p_client
$function$
;

CREATE OR REPLACE FUNCTION public.public_live_ver(p_client text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_pulih_list()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if (jo.pulih_staff()).id is null then return jsonb_build_object('staff', false, 'items', '[]'::jsonb); end if;
  return jsonb_build_object('staff', true, 'items', coalesce((select jsonb_agg(jsonb_build_object(
      'id', b.id, 'label', b.label, 'code_label', jo.bulk_code_label(b), 'status', b.status, 'opened_at', b.opened_at,
      'rows', (select count(*) from jo.bulk_rows r where r.bulk_id = b.id),
      'sent', (select count(*) from jo.bulk_rows r where r.bulk_id = b.id and r.batch_id is not null),
      'sources', coalesce(b.settings->'sources', '[]'::jsonb)) order by b.seq desc)
    from jo.bulk_accounts b where coalesce(b.settings->>'mode', '') = 'pulih'), '[]'::jsonb));
end $function$
;

CREATE OR REPLACE FUNCTION public.public_team_check(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.age_label_en(p_min integer, p_max integer)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare y integer := coalesce(jo.setting_int('event_year'), 2026); lo integer := y - p_max; hi integer := y - p_min;
begin
  if p_min is not null and p_max is not null then return case when lo = hi then lo::text else lo || '–' || hi end;
  elsif p_min is not null then return hi || ' & under';
  elsif p_max is not null then return lo || ' & over';
  end if;
  return 'open age';
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_put_row(p_row jsonb, p_batch uuid)
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.entry_live_ok(en jo.entries, s jo.submissions)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select en.status = 'aktif' and (s.status = 'lunas' or coalesce(en.in_startlist, false))
$function$
;

CREATE OR REPLACE FUNCTION jo.live_stream_cats()
 RETURNS TABLE(mode text, category_id integer)
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.norm_code(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select regexp_replace(upper(coalesce(t,'')), '[^A-Z0-9]', '', 'g')
$function$
;

CREATE OR REPLACE FUNCTION jo.require_staff(p_roles text[])
 RETURNS jo.staff
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.rules()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare k text := coalesce((select updated_at::text from jo.settings where key = 'reg_rules'), '-');
        c text := current_setting('jo.rules_cache', true); r jsonb;
begin
  if c is not null and c <> '' and split_part(c, '|', 1) = k then
    return substr(c, length(k) + 2)::jsonb;
  end if;
  select d || s
    || jsonb_build_object('priangan', (d->'priangan') || coalesce(s->'priangan', '{}'::jsonb))
    || jsonb_build_object('docs', jsonb_build_object(
         'WNI', (d->'docs'->'WNI') || coalesce(s->'docs'->'WNI', '{}'::jsonb),
         'WNA', (d->'docs'->'WNA') || coalesce(s->'docs'->'WNA', '{}'::jsonb)))
    into r
  from (select jo.rule_defaults() as d, coalesce(jo.setting('reg_rules'), '{}'::jsonb) as s) x;
  perform set_config('jo.rules_cache', k || '|' || r::text, true);
  return r;
end $function$
;

CREATE OR REPLACE FUNCTION jo.staff_create(st jo.staff, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare v_code text; v_role text := p->>'role'; x jo.staff; v_group text := nullif(upper(coalesce(p->>'disc_group','')),'');
  v_dummy boolean := coalesce((p->>'is_dummy')::boolean, false);
begin
  if v_role not in ('superadmin','admin','td','juri','pemantau','bendahara','asjur','verifikator','operator') then raise exception 'Peran tidak dikenal.'; end if;
  if v_role = 'superadmin' and st.role <> 'owner' then raise exception 'Hanya owner yang bisa membuat kode superadmin.'; end if;
  if length(trim(coalesce(p->>'name',''))) < 2 then raise exception 'Isi nama pemegang kode.'; end if;
  if nullif(p->>'discipline','') is not null and not exists (select 1 from jo.disciplines where code = p->>'discipline') then
    raise exception 'Disiplin tidak dikenal.';
  end if;
  if v_group is not null and v_group not in ('ART','RG','AER') then raise exception 'Kelompok disiplin tidak dikenal.'; end if;
  if v_dummy and v_role not in ('asjur','verifikator') then raise exception 'Kode dummy hanya untuk Asisten Juri atau Verifikator Nilai.'; end if;
  if v_dummy then v_group := null; end if;
  if v_role in ('asjur','verifikator') and not v_dummy and v_group is null and nullif(p->>'discipline','') is null then
    raise exception 'Pilih disiplin untuk kode ini (Artistik, Ritmik, atau Aerobik).';
  end if;
  v_code := jo.new_staff_code();
  insert into jo.staff (name, role, discipline, apparatus, components, code_hash, code_hint, note, created_by, phone, access_windows, disc_group, is_dummy)
  values (trim(p->>'name'), v_role,
    case when v_role = 'operator' then 'RG' when v_role in ('asjur','verifikator') then null else nullif(p->>'discipline','') end,
    case when jsonb_typeof(p->'apparatus') = 'array' and jsonb_array_length(p->'apparatus') > 0 and v_role <> 'operator'
         then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'apparatus') a) end,
    case when jsonb_typeof(p->'components') = 'array' and jsonb_array_length(p->'components') > 0 and v_role <> 'operator'
         then (select array_agg(upper(a)) from jsonb_array_elements_text(p->'components') a) end,
    jo.sha256(jo.norm_code(v_code)), right(v_code, 4), nullif(trim(coalesce(p->>'note','')),''), st.id,
    nullif(regexp_replace(coalesce(p->>'phone',''), '[^0-9+]', '', 'g'), ''),
    case when v_role = 'juri' then jo.norm_windows(p->'access_windows') end,
    case when v_role = 'operator' then 'RG' when v_role in ('asjur','verifikator') and not v_dummy then coalesce(v_group, jo.disc_group_of(nullif(p->>'discipline',''))) end,
    v_dummy)
  returning * into x;
  perform jo.log(st.id, 'kode_dibuat', 'staff', x.id::text, jsonb_build_object('name', x.name, 'role', x.role, 'discipline', x.discipline, 'disc_group', x.disc_group, 'dummy', x.is_dummy));
  return jsonb_build_object('staff', jo.staff_json(x), 'code', v_code);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_cancel_batch(p_batch uuid, p_mode text, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; b jo.bulk_accounts; v_res jsonb;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select a.* into b from jo.bulk_accounts a join jo.bulk_batches bt on bt.bulk_id = a.id where bt.id = p_batch;
  if b.id is null then raise exception 'Batch tidak ditemukan.'; end if;
  v_res := jo.bulk_cancel(b, p_batch, p_mode, st.name, st.id, jo.need_reason(p_reason));
  perform jo.log(st.id, 'massal_batch_dibatalkan', 'bulk', b.id::text,
    jsonb_build_object('club', b.label, 'batch', (select code from jo.bulk_batches where id = p_batch), 'mode', p_mode, 'refund', v_res->'refund', 'reason', p_reason));
  return v_res;
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_mark_paid(p_batch uuid, p_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; bt jo.bulk_batches; s jo.submissions; v_note text := trim(coalesce(p_note, ''));
begin
  st := jo.bulk_admin();
  if length(v_note) < 5 then raise exception 'Tulis keterangan pembayaran (mis. tunai ke Inda 20 Nov, dicek di mutasi Mandiri).'; end if;
  select * into bt from jo.bulk_batches where id = p_batch for update;
  if bt.id is null then raise exception 'Batch tidak ditemukan.'; end if;
  if bt.status <> 'menunggu' then raise exception 'Batch ini sudah %.', bt.status; end if;
  update jo.bulk_batches set status = 'lunas', paid_at = now(), verified_by = st.id where id = bt.id;
  for s in select * from jo.submissions where bulk_batch_id = bt.id and status <> 'dibatalkan' loop
    update jo.submissions set status = 'lunas', paid_amount = s.total_amount, paid_at = now(), verified_by = st.id, verified_at = now(),
      verify_note = 'Pendaftaran massal ' || bt.code || ' (ditandai lunas manual: ' || v_note || ')'
     where id = s.id;
    perform jo.log(st.id, 'pembayaran_lunas', 'submission', s.id::text,
      jsonb_build_object('code', s.code, 'amount', s.total_amount, 'note', 'Pendaftaran massal ' || bt.code || ', manual: ' || v_note, 'mutation_match', false));
    perform jo.queue_paid_email(s.id);
  end loop;
  perform jo.bulk_add_log(bt.bulk_id, st.name, 'batch_lunas_manual', jsonb_build_object('code', bt.code, 'total', bt.total, 'note', v_note));
  perform jo.log(st.id, 'massal_lunas_manual', 'bulk', bt.bulk_id::text, jsonb_build_object('code', bt.code, 'total', bt.total, 'note', v_note));
  return public.console_bulk(bt.bulk_id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_change_club(p_id uuid, p_club uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  update jo.entries e set priangan_status = 'menunggu', priangan_note = null
    from jo.categories c where c.id = e.category_id and e.submission_id = s.id and c.jabar_only;
  if found then v_warn := v_warn || 'Syarat Priangan dikembalikan ke "menunggu": periksa ulang.'::text; end if;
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_delete_score(p_entry uuid, p_apparatus text, p_component text, p_staff uuid DEFAULT NULL::uuid, p_reason text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_issue_status(p_id bigint, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_jury_reject(p_id uuid, p_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_ledger(p_filter jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_music_replace(p_entry uuid, p_app text, p_path text, p_name text, p_bytes integer, p_mime text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_outbox_retry(p_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  update jo.outbox set status = 'pending', attempts = 0, last_error = null where id = p_id;
  return public.console_outbox();
end $function$
;

CREATE OR REPLACE FUNCTION public.console_resend_email(p_id uuid, p_kind text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_score_log(p_filter jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_wa_test(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_open(p_code text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare b jo.bulk_accounts; v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'Sesi browser belum siap. Muat ulang halaman.' using hint = 'ERR_SESSION';
  end if;
  if upper(coalesce(p_code, '')) like 'PANITIA:%' then
    begin
      b := jo.bulk_auth(p_code, null, false);
    exception when others then
      return jsonb_build_object('ok', false, 'message', sqlerrm);
    end;
    return jo.bulk_public_json(b) || jsonb_build_object('ok', true);
  end if;
  if (select count(*) from jo.rate_events where uid = v_uid and action = 'bulk_fail' and at > now() - interval '15 minutes') >= 10 then
    return jsonb_build_object('ok', false, 'message', 'Terlalu banyak percobaan kode yang salah. Tunggu 15 menit lalu coba lagi.');
  end if;
  select * into b from jo.bulk_accounts where code_hash = jo.sha256(jo.norm_code(p_code));
  if b.id is null or b.status <> 'aktif' then
    insert into jo.rate_events (uid, action) values (v_uid, 'bulk_fail');
    return jsonb_build_object('ok', false, 'message', 'Kode akses tidak dikenal atau sudah tidak berlaku. Hubungi Inda untuk kode baru.');
  end if;
  if b.opened_at is null then
    if jo.bulk_is_pulih(b) then
      update jo.bulk_accounts set opened_at = now(), updated_at = now() where id = b.id returning * into b;
    else
      update jo.bulk_accounts
         set opened_at = now(),
             expires_at = case when jo.bulk_is_special(b) then b.expires_at else least(now() + make_interval(days => coalesce(jo.setting_int('bulk_days'), 7)), jo.bulk_deadline()) end,
             updated_at = now()
       where id = b.id returning * into b;
    end if;
    perform jo.bulk_add_log(b.id, null, 'kode_dibuka', jsonb_build_object('expires_at', b.expires_at));
  end if;
  return jo.bulk_public_json(b) || jsonb_build_object('ok', true);
end $function$
;

CREATE OR REPLACE FUNCTION jo.backup_skip()
 RETURNS text[]
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select array['staff_sessions','login_attempts','rate_events']
$function$
;

CREATE OR REPLACE FUNCTION jo.bootstrap(p_owner_name text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_is_susulan(b jo.bulk_accounts)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$ select jo.bulk_mode(b) = 'susulan' $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_person_name(b jo.bulk_accounts, p_person text)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare v text; st jo.staff;
begin
  if p_person = 'pemilik' then return b.owner_name; end if;
  if p_person = 'panitia' then
    if not jo.bulk_is_pulih(b) then return null; end if;
    st := jo.pulih_staff();
    return case when st.id is not null then 'Panitia · ' || st.name end;
  end if;
  select x->>'name' into v from jsonb_array_elements(b.collaborators) x where x->>'id' = p_person;
  return v;
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_row_has_photo(r jo.bulk_rows)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select r.photo_thumb is not null or exists (select 1 from jo.athletes a where a.bulk_row_id = r.id and a.photo_thumb is not null)
$function$
;

CREATE OR REPLACE FUNCTION jo.club_over_quota(p_club uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object('category_id', x.id, 'category', x.name_id, 'n', x.n, 'max', x.max_per_club) order by x.sort), '[]'::jsonb)
  from (select c.id, c.name_id, c.sort, c.max_per_club, count(*) n
          from jo.entries e join jo.submissions s on s.id = e.submission_id join jo.categories c on c.id = e.category_id
         where s.club_id = p_club and p_club is not null and e.status = 'aktif' and s.status <> 'dibatalkan' and c.max_per_club is not null
         group by c.id having count(*) > c.max_per_club) x
$function$
;

CREATE OR REPLACE FUNCTION jo.is_minor(p_birth date)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select p_birth > (current_date - make_interval(years => coalesce(jo.rule_int('guardian_age'), 18)))::date
$function$
;

CREATE OR REPLACE FUNCTION jo.practice_wipe()
 RETURNS integer
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.queue_jury_email(p_id uuid, p_kind text)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.wa_digest()
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_chat_messages(p_room text, p_after bigint DEFAULT 0)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_delete_chat_message(p_id bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; m jo.chat_messages;
begin
  st := jo.require_staff(array['owner','superadmin']);
  select * into m from jo.chat_messages where id = p_id for update;
  if m.id is null then raise exception 'Pesan tidak ditemukan.'; end if;
  delete from jo.chat_messages where id = m.id;
  perform jo.log(st.id, 'pesan_dihapus', 'chat', m.id::text,
    jsonb_build_object('room', m.room, 'sender', m.sender_name, 'at', m.created_at, 'body', left(m.body, 300)));
  return jsonb_build_object('ok', true);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_delete_club(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_faq_category_save(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_mode_set(p_mode text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_music(p_filter jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_pm_archive(p_kind text, p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_pm_overview()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v_own boolean;
begin
  st := jo.pm_require('lihat');
  v_own := st.role = 'owner';
  return jsonb_build_object(
    'can_edit', v_own,
    'can_finance', st.role in ('owner','superadmin','bendahara'),
    'can_structure', v_own,
    'enabled', coalesce(jo.setting_bool('pm_enabled'), true),
    'today', jo.pm_today(),
    'phases', (select coalesce(jsonb_agg(jsonb_build_object('no', no, 'name', name) order by no), '[]'::jsonb) from jo.pm_phases),
    'divisions', (select coalesce(jsonb_agg(
                    case when v_own then to_jsonb(d) - 'archived_at'
                         else jsonb_build_object('id', d.id, 'name', d.name, 'tier', d.tier, 'sort', d.sort) end
                    order by d.sort, d.name), '[]'::jsonb)
                    from jo.pm_divisions d where d.archived_at is null),
    'members', case when v_own then (select coalesce(jsonb_agg(to_jsonb(m) - 'archived_at' order by m.sort, m.name), '[]'::jsonb)
                  from jo.pm_members m where m.archived_at is null) else '[]'::jsonb end,
    'tasks', (select coalesce(jsonb_agg(to_jsonb(t) - 'archived_at' || jsonb_build_object(
                  'duration', case when t.start_date is not null and t.end_date is not null then t.end_date - t.start_date + 1 end,
                  'warning', jo.pm_warning(t)) order by coalesce(t.phase, 99), t.sort, t.no), '[]'::jsonb)
                from jo.pm_tasks t where t.archived_at is null));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_rg_live(p_known uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; n jsonb; v_e uuid;
begin
  st := jo.require_judging(array['owner','td']);
  if not jo.rg_live_ok(st) then raise exception 'Halaman ini hanya untuk owner dan TD Ritmik.' using hint = 'ERR_FORBIDDEN'; end if;
  n := jo.rg_live_now(true); v_e := (n->>'entry_id')::uuid;
  return jsonb_build_object('on', coalesce(jo.setting_bool('rg_tv_on'), false), 'now', n,
    'photo', case when v_e is not null and v_e is distinct from p_known then
      (select a.photo_thumb from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id where ea.entry_id = v_e order by a.sort limit 1) end);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_roster_sessions()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_save_club(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_athletes_open()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jo.athletes_open()
$function$
;

CREATE OR REPLACE FUNCTION public.public_get_submission(p_code text, p_token text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare s jo.submissions;
begin
  perform jo.expire_unpaid();
  select * into s from jo.submissions where code = upper(trim(p_code)) and token = trim(p_token);
  if s.id is null then
    raise exception 'Pendaftaran tidak ditemukan. Periksa tautan dari email Anda. Pendaftaran yang tidak mengunggah bukti bayar dalam 15 menit dihapus otomatis; silakan daftar ulang.' using hint = 'ERR_NOT_FOUND';
  end if;
  return jo.submission_public_json(s);
end $function$
;

CREATE OR REPLACE FUNCTION public.public_live_feed(p_key text DEFAULT NULL::text, p_client text DEFAULT NULL::text, p_cat integer DEFAULT NULL::integer, p_mode text DEFAULT NULL::text, p_disc text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare venue boolean; seat jsonb; v_mode text := coalesce(nullif(p_mode,''), 'real'); v_k text; c_feed jsonb; c_at timestamptz; nf jsonb;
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
    -- satu perangkat menghitung ulang; yang lain langsung memakai cache lama (bila ada)
    if c_feed is not null and not pg_try_advisory_xact_lock(hashtext('jo_live_cache:' || v_k)) then
      null;
    else
      if c_feed is null then perform pg_advisory_xact_lock(hashtext('jo_live_cache:' || v_k)); end if;
      select feed, at into c_feed, c_at from jo.live_cache where k = v_k;
      if c_feed is null or c_at <= clock_timestamp() - interval '4 seconds' then
        begin
          nf := jo.live_feed_build(p_cat, v_mode, p_disc);
          insert into jo.live_cache (k, feed, at) values (v_k, nf, clock_timestamp())
          on conflict (k) do update set feed = excluded.feed, at = excluded.at;
          c_feed := nf;
        exception when query_canceled then
          if c_feed is null then raise; end if;   -- belum ada cache: biarkan gagal, dicoba lagi
        end;
      end if;
    end if;
  end if;
  return c_feed || jsonb_build_object('venue', venue, 'seat', seat, 'now', extract(epoch from now()));
end $function$
;

CREATE OR REPLACE FUNCTION public.public_live_thumbs(p_ids uuid[])
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  with ids as (select distinct unnest(p_ids[1:40]) as id),
  cats as materialized (select mode, category_id from jo.live_stream_cats()),
  ok as (
    select en.id from ids join jo.entries en on en.id = ids.id
     where exists (select 1 from jo.jscores j join cats x on x.category_id = en.category_id and x.mode = j.mode
                    where j.entry_id = en.id and j.status in ('submitted','verified') and not j.practice))
  select coalesce(jsonb_object_agg(ok.id, (select a.photo_thumb from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
                                            where ea.entry_id = ok.id order by a.sort limit 1)), '{}'::jsonb)
    from ok
$function$
;

CREATE OR REPLACE FUNCTION public.public_rg_tv(p_key text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_rgday boolean; v_tk text;
begin
  if p_key is null or p_key <> jo.setting_text('live_venue_key') then raise exception 'forbidden'; end if;
  v_rgday := exists (select 1 from jo.sessions x where x.discipline = 'RG' and x.day = (now() at time zone 'Asia/Jakarta')::date);
  select s.value->>to_char(now() at time zone 'Asia/Jakarta', 'YYYY-MM-DD') into v_tk from jo.settings s where s.key = 'rg_ticker';
  if not coalesce(jo.setting_bool('rg_tv_on'), false) then return jsonb_build_object('rg_day', v_rgday, 'off', true, 'now', null, 'ticker', v_tk); end if;
  return jsonb_build_object('rg_day', v_rgday, 'now', jo.rg_live_now(not v_rgday), 'ticker', v_tk);
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_bank_html()
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select '<table role="presentation" cellpadding="0" cellspacing="0" style="margin:10px 0 14px;font-size:14px;background:#f4f6fa;border-radius:8px"><tr><td style="padding:12px 16px">'
    || 'Bank <b>' || jo.h(jo.setting('bulk_bank')->>'bank') || '</b><br>'
    || 'No. rekening <b style="font-size:17px;letter-spacing:.5px">' || jo.h(jo.setting('bulk_bank')->>'number') || '</b><br>'
    || 'a.n. <b>' || jo.h(jo.setting('bulk_bank')->>'name') || '</b> (' || jo.h(jo.setting('bulk_bank')->>'title') || ')'
    || '</td></tr></table>'
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_row_data(r jo.bulk_rows)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare a jo.athletes; v jsonb := '{}'::jsonb; k text; p text;
begin
  if r.batch_id is null then return r.data; end if;
  select * into a from jo.athletes where bulk_row_id = r.id limit 1;
  if a.id is null then return r.data; end if;
  foreach k in array array['akte','ktp','ijazah','passport','bpjs','photo'] loop
    p := case k when 'akte' then a.akte_path when 'ktp' then a.ktp_path when 'ijazah' then a.ijazah_path
                when 'passport' then a.passport_path when 'bpjs' then a.bpjs_path else a.photo_path end;
    if coalesce(p, '') <> '' then
      v := v || jsonb_build_object(k, jsonb_build_object('path', p,
        'name', coalesce(case when r.data->'docs'->k->>'path' = p then r.data->'docs'->k->>'name' end, 'Terunggah')));
    end if;
  end loop;
  return r.data || jsonb_build_object('docs', v, 'athlete_id', a.id, 'athlete_no', a.athlete_no,
    'docs_missing', to_jsonb(jo.athlete_docs_missing(a)));
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_tick()
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare r record;
begin
  for r in select id from jo.bulk_accounts
            where status = 'aktif' and owner_email is not null and reminded_at is null
              and expires_at is not null and now() < expires_at and expires_at - now() <= interval '2 days'
              and coalesce(settings->>'mode', '') <> 'pulih'
            for update skip locked loop
    perform jo.queue_bulk_email(r.id, 'massal_pengingat');
    update jo.bulk_accounts set reminded_at = now() where id = r.id;
  end loop;
  if now() > jo.bulk_deadline() + interval '1 day' then
    delete from jo.bulk_rows where batch_id is null
       and bulk_id not in (select id from jo.bulk_accounts where coalesce(settings->>'mode', '') in ('pulih', 'susulan'));
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION jo.check_athlete_docs(a jsonb, p_label text, p_uid uuid)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.email_button(p_url text, p_label text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select '<p style="margin:22px 0"><a href="' || jo.h(p_url) || '" style="display:inline-block;background:#2c4c7b;color:#ffffff;text-decoration:none;font-weight:bold;padding:12px 22px;border-radius:999px">'
    || jo.h(p_label) || '</a></p>'
$function$
;

CREATE OR REPLACE FUNCTION jo.jscores_day_guard()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  if v_day < jo.j_day() and jo.j_past(st) then
    if tg_op <> 'DELETE' then new.practice := false; end if;
    return coalesce(new, old);
  end if;
  if v_day is distinct from jo.j_day() then
    raise exception 'Nilai di luar sesi hari ini hanya bisa diubah owner.' using hint = 'ERR_FORBIDDEN';
  end if;
  if tg_op <> 'DELETE' then new.practice := not jo.j_in_session(new.entry_id); end if;
  return coalesce(new, old);
end $function$
;

CREATE OR REPLACE FUNCTION jo.jsheet_entries_cached(p_cat integer, v_mode text, v_full boolean, v_day date)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare k text := p_cat || ':' || v_mode || ':' || v_full || ':' || v_day; f jsonb; a timestamptz; dz timestamptz; t0 timestamptz;
begin
  select dd.at into dz from jo.jsheet_dirty dd where dd.cat = p_cat;
  select entries, at into f, a from jo.jsheet_cache where key = k;
  if f is not null and a > clock_timestamp() - interval '10 seconds' and (dz is null or a > dz + interval '1 second') then return f; end if;
  perform pg_advisory_xact_lock(hashtext('jsheet:' || k));
  select dd.at into dz from jo.jsheet_dirty dd where dd.cat = p_cat;
  select entries, at into f, a from jo.jsheet_cache where key = k;
  if f is not null and a > clock_timestamp() - interval '10 seconds' and (dz is null or a > dz + interval '1 second') then return f; end if;
  t0 := clock_timestamp();
  f := jo.jsheet_entries(p_cat, v_mode, v_full, v_day);
  insert into jo.jsheet_cache (key, cat, entries, at) values (k, p_cat, f, t0)
  on conflict (key) do update set entries = excluded.entries, at = excluded.at;
  return f;
end $function$
;

CREATE OR REPLACE FUNCTION jo.jury_validate(p jsonb, p_require_docs boolean)
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.live_disc_ok(p_disc text, d text)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select not (d = any(coalesce(array(select jsonb_array_elements_text(jo.setting('live_hidden_disc'))), '{}')))
     and case when p_disc is null or p_disc in ('', 'ALL') then true
              when p_disc = 'ART' then d in ('MAG','WAG') else d = p_disc end
$function$
;

CREATE OR REPLACE FUNCTION jo.medal_rows(p_discs text[])
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare c record; res jsonb; out jsonb := '[]'::jsonb; complete boolean; x jsonb; k text; t record; lvl record; tr jsonb; tcomplete boolean;
begin
  for c in select cc.id, cc.code, cc.name_id, cc.discipline from jo.categories cc
            where cc.active and cc.discipline = any(p_discs) and not coalesce(cc.exhibition, false)
              and exists (select 1 from jo.jscores j join jo.entries e on e.id = j.entry_id where e.category_id = cc.id and j.mode = 'real' and j.status = 'verified' and not j.practice) loop
    res := jo.category_results(c.id);
    complete := not exists (select 1 from jsonb_array_elements(res) r where r->>'total' is null and not coalesce((r->>'team_only')::boolean, false));
    for x in select r from jsonb_array_elements(res) r where not coalesce((r->>'team_only')::boolean, false) and r->>'total' is not null loop
      if complete and x->>'medal' is not null then
        out := out || jsonb_build_array(jsonb_build_object('type','sb','medal',x->>'medal','cat',c.name_id,'disc',c.discipline,'name',x->'athletes'->0->>'name','no',x->'athletes'->0->>'athlete_no','club',x->>'club','region',x->>'region'));
      end if;
      if complete and coalesce((x->>'mini')::boolean,false) then
        out := out || jsonb_build_array(jsonb_build_object('type','mini','medal',case (x->>'award_rank')::int when 4 then 'emas' when 5 then 'perak' else 'perunggu' end,'cat',c.name_id,'disc',c.discipline,'name',x->'athletes'->0->>'name','no',x->'athletes'->0->>'athlete_no','club',x->>'club','region',x->>'region'));
      end if;
      if complete and jsonb_typeof(x->'app_medals') = 'object' then
        for k in select jsonb_object_keys(x->'app_medals') loop
          out := out || jsonb_build_array(jsonb_build_object('type','alat','medal',x->'app_medals'->>k,'app',k,'cat',c.name_id,'disc',c.discipline,'name',x->'athletes'->0->>'name','no',x->'athletes'->0->>'athlete_no','club',x->>'club','region',x->>'region'));
        end loop;
      end if;
      if x->>'ach_medal' is not null then
        out := out || jsonb_build_array(jsonb_build_object('type','festival','medal',x->>'ach_medal','cat',c.name_id,'disc',c.discipline,'name',x->'athletes'->0->>'name','no',x->'athletes'->0->>'athlete_no','club',x->>'club','region',x->>'region'));
      end if;
    end loop;
    if not complete then
      out := out || jsonb_build_array(jsonb_build_object('type','pending','cat',c.name_id,'disc',c.discipline,
        'n', (select count(*) from jsonb_array_elements(res) r where r->>'total' is null and not coalesce((r->>'team_only')::boolean, false))));
    end if;
  end loop;
  for lvl in select distinct tm.discipline, tm.level from jo.teams tm where tm.discipline = any(p_discs) loop
    tr := jo.team_results(lvl.discipline, lvl.level, false);
    tcomplete := not exists (select 1 from jsonb_array_elements(tr) r where (r->>'n_scored')::int < (r->>'n_members')::int);
    if tcomplete then
      for x in select r from jsonb_array_elements(tr) r where (r->>'rank')::int <= 3 loop
        out := out || jsonb_build_array(jsonb_build_object('type','beregu','medal',case (x->>'rank')::int when 1 then 'emas' when 2 then 'perak' else 'perunggu' end,
          'cat','Beregu ' || lvl.level,'disc',lvl.discipline,'name',x->>'name','club',x->>'club','region',x->>'region'));
      end loop;
    elsif exists (select 1 from jsonb_array_elements(tr) r where (r->>'n_scored')::int > 0) then
      out := out || jsonb_build_array(jsonb_build_object('type','pending','cat','Beregu ' || lvl.level,'disc',lvl.discipline,'n',
        (select sum((r->>'n_members')::int - (r->>'n_scored')::int) from jsonb_array_elements(tr) r)));
    end if;
  end loop;
  return out;
end $function$
;

CREATE OR REPLACE FUNCTION jo.norm_windows(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 IMMUTABLE
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.priangan_reason(p_nat text, p_province text, p_club_province text)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare r jsonb := jo.rules()->'priangan';
  ap text := nullif(trim(coalesce(r->>'athlete_province','')), '');
  cp text := nullif(trim(coalesce(r->>'club_province','')), '');
begin
  if coalesce(p_nat, 'WNI') <> 'WNI' and coalesce((r->>'wna_club')::boolean, false) then
    if cp is not null and coalesce(p_club_province, '') <> cp then
      return 'atlet WNA hanya boleh bila klubnya dari ' || cp;
    end if;
    return null;
  end if;
  if coalesce((r->>'wni')::boolean, true) and coalesce(p_nat, 'WNI') <> 'WNI' then
    return 'khusus atlet WNI';
  end if;
  if ap is not null and coalesce(p_province, '') <> ap then
    return 'alamat identitas atlet harus di ' || ap;
  end if;
  if cp is not null and p_club_province is not null and p_club_province <> cp then
    return 'klub harus dari ' || cp;
  end if;
  return null;
end $function$
;

CREATE OR REPLACE FUNCTION jo.pub_cached(p_key text, p_ttl interval, p_sql text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v jsonb; a timestamptz; t0 timestamptz;
begin
  select val, at into v, a from jo.pub_cache where key = p_key;
  if v is not null and a > clock_timestamp() - p_ttl then return v; end if;
  if v is not null and not pg_try_advisory_xact_lock(hashtext('pub:' || p_key)) then return v; end if;
  if v is null then perform pg_advisory_xact_lock(hashtext('pub:' || p_key)); end if;
  select val, at into v, a from jo.pub_cache where key = p_key;
  if v is not null and a > clock_timestamp() - p_ttl then return v; end if;
  t0 := clock_timestamp();
  execute p_sql into v;
  insert into jo.pub_cache (key, val, at) values (p_key, v, t0) on conflict (key) do update set val = excluded.val, at = excluded.at;
  return v;
end $function$
;

CREATE OR REPLACE FUNCTION jo.queue_link_email(p_sub uuid)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.roster_seats(p_disc text, p_app text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object('position', 'SEAT:' || (sl->>'key'),
      'label', case when p.sheet = 'artistik' and sl->>'comp' = 'D' and upper(sl->>'label') = 'D' then 'D1/D2' else sl->>'label' end)
      order by o), '[]'::jsonb)
  from (select * from jo.judge_panels where discipline = p_disc and category_id is null and (apparatus = p_app or apparatus is null)
         order by (apparatus is not null) desc limit 1) p
  cross join lateral jsonb_array_elements(p.slots) with ordinality as x(sl, o)
  where sl->>'comp' <> 'PEN'
$function$
;

CREATE OR REPLACE FUNCTION jo.sim_autowipe()
 RETURNS void
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare last timestamptz;
begin
  select (value #>> '{}')::timestamptz into last from jo.settings where key = 'sim_last_activity';
  if last is not null and last < now() - interval '2 hours'
     and (exists (select 1 from jo.jscores where mode = 'dummy') or exists (select 1 from jo.sim_order)
          or coalesce(jo.setting_bool('live_dummy_on'), false)) then
    perform jo.sim_wipe(null, 'otomatis: 2 jam tanpa aktivitas');
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION jo.sim_guard()
 RETURNS void
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
begin
  if not coalesce(jo.setting_bool('sim_enabled'), false) then
    raise exception 'Mode simulasi sudah dimatikan untuk pertandingan.' using hint = 'ERR_FORBIDDEN';
  end if;
end $function$
;

CREATE OR REPLACE FUNCTION jo.submission_public_json(s jo.submissions)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
      'deadline_label', jo.pay_deadline_label(s)),
    'signatories', jo.setting('signatories'), 'certificates_open', coalesce(jo.setting_bool('certificates_open'), false),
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
        'certificates', case when cat.results_published and s.status = 'lunas' and en.status = 'aktif' and coalesce(jo.setting_bool('certificates_open'), false) then (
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
            'cert_code', case when coalesce(tl.published, false) and s.status = 'lunas' and coalesce(jo.setting_bool('certificates_open'), false) then m.cert_code end) order by m.sort), '[]'::jsonb)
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
$function$
;

CREATE OR REPLACE FUNCTION public.console_athlete_file(p_athlete uuid, p_slot text, p_path text, p_thumb text, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_backup_meta()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_backup_status()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_files(p_id uuid, p_until timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; b jo.bulk_accounts;
begin
  st := jo.bulk_admin();
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  if p_until is not null and p_until <= now() then raise exception 'Pilih waktu setelah sekarang.'; end if;
  if p_until is not null and p_until > jo.bulk_event_start() then
    raise exception 'Perpanjangan berkas paling lambat sebelum kejuaraan dimulai (%).',
      to_char(jo.bulk_event_start() at time zone 'Asia/Jakarta', 'DD-MM-YYYY HH24.MI') || ' WIB';
  end if;
  update jo.bulk_accounts set files_until = p_until, files_by = st.id, updated_at = now() where id = b.id returning * into b;
  perform jo.bulk_add_log(b.id, st.name, case when p_until is null then 'perpanjangan_berkas_ditutup' else 'perpanjangan_berkas' end,
    jsonb_build_object('until', p_until));
  perform jo.log(st.id, 'massal_perpanjangan_berkas', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label, 'until', p_until));
  return jo.bulk_console_row(b);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_payment_delete(p_payment bigint, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; p jo.bulk_payments; bt jo.bulk_batches; v_detail jsonb;
begin
  st := jo.bulk_admin();
  if length(btrim(coalesce(p_reason, ''))) < 3 then raise exception 'Tulis alasan yang jelas.'; end if;
  select * into p from jo.bulk_payments where id = p_payment for update;
  if p.id is null then raise exception 'Bukti transfer tidak ditemukan.'; end if;
  if p.status = 'cocok' then raise exception 'Bukti yang sudah cocok tidak bisa dihapus.'; end if;
  select * into bt from jo.bulk_batches where id = p.batch_id;
  v_detail := jsonb_build_object('code', bt.code, 'amount', p.amount, 'transfer_date', p.transfer_date, 'person', p.person,
    'uploaded_at', p.uploaded_at, 'status', p.status, 'proof_path', p.proof_path, 'note', btrim(p_reason));
  delete from jo.bulk_payments where id = p.id;
  perform jo.bulk_add_log(bt.bulk_id, st.name, 'bukti_transfer_dihapus', v_detail);
  perform jo.log(st.id, 'massal_bukti_dihapus', 'bulk', bt.bulk_id::text, v_detail);
  return public.console_bulk(bt.bulk_id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_dashboard()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_delete_submission(p_id uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_final_data()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v jsonb;
begin
  st := jo.require_staff(array['owner','superadmin']);
  perform jo.expire_unpaid();
  with
  s as (select s.*, c.name club_name, c.kind club_kind, c.kab_kota club_kab, c.province club_prov, c.country club_country,
               bt.code batch_code
          from jo.submissions s left join jo.clubs c on c.id = s.club_id left join jo.bulk_batches bt on bt.id = s.bulk_batch_id)
  select jsonb_build_object(
    'generated_at', now(), 'generated_by', st.name,
    'submissions', (select coalesce(jsonb_agg(jsonb_build_object(
        'code', s.code, 'created_at', s.created_at, 'discipline', s.discipline, 'type', s.registrant_type,
        'club', coalesce(s.club_name, 'Perorangan'), 'club_kind', s.club_kind, 'kab_kota', s.club_kab, 'province', s.club_prov, 'country', s.club_country,
        'contact_name', s.contact_name, 'contact_role', s.contact_role, 'contact_phone', s.contact_phone, 'contact_email', s.contact_email,
        'athletes', (select count(*) from jo.athletes a where a.submission_id = s.id),
        'entries', (select count(*) from jo.entries e where e.submission_id = s.id and e.status = 'aktif'),
        'method', s.payment_method, 'batch', s.batch_code, 'total', s.total_amount, 'paid', s.paid_amount,
        'status', s.status, 'proof_at', s.proof_uploaded_at, 'paid_at', s.paid_at, 'note', s.verify_note, 'cancel_reason', s.cancel_reason
      ) order by s.created_at), '[]'::jsonb) from s),
    'athletes', (select coalesce(jsonb_agg(jsonb_build_object(
        'no', a.athlete_no, 'name', a.full_name, 'gender', a.gender, 'birth_date', a.birth_date,
        'nationality', a.nationality, 'country', a.country, 'province', a.province, 'kab_kota', a.kab_kota,
        'club', coalesce(s.club_name, 'Perorangan'), 'discipline', s.discipline,
        'categories', (select string_agg(c.name_id, '; ' order by c.sort) from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id
                         join jo.categories c on c.id = e.category_id where ea.athlete_id = a.id and e.status = 'aktif'),
        'team', (select string_agg(t.name || ' (' || t.level || ')', '; ') from jo.team_members tm join jo.teams t on t.id = tm.team_id where tm.athlete_id = a.id),
        'submission', s.code, 'status', s.status, 'method', s.payment_method, 'doc_status', a.doc_status,
        'bpjs', a.bpjs_path is not null, 'photo', a.photo_path is not null or a.photo_thumb is not null,
        'guardian_name', a.guardian_name, 'guardian_relation', a.guardian_relation, 'guardian_phone', a.guardian_phone, 'guardian_email', a.guardian_email,
        'registered_at', s.created_at, 'paid_at', s.paid_at
      ) order by s.discipline, coalesce(s.club_name, 'Perorangan'), a.full_name), '[]'::jsonb)
      from jo.athletes a join s on s.id = a.submission_id),
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
        'discipline', c.discipline, 'cat_id', c.id, 'cat_code', c.code, 'category', c.name_id, 'cat_sort', c.sort,
        'athletes', (select jsonb_agg(jsonb_build_object('no', a.athlete_no, 'name', a.full_name, 'gender', a.gender, 'birth_date', a.birth_date,
                       'kab_kota', a.kab_kota, 'province', a.province, 'country', a.country) order by a.full_name)
                       from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id where ea.entry_id = e.id),
        'club', coalesce(s.club_name, 'Perorangan'), 'submission', s.code, 'status', s.status, 'entry_status', e.status,
        'team_only', e.team_only, 'priangan', e.priangan_status, 'fee', e.fee
      ) order by c.discipline, c.sort, c.id, coalesce(s.club_name, 'Perorangan')), '[]'::jsonb)
      from jo.entries e join s on s.id = e.submission_id join jo.categories c on c.id = e.category_id),
    'categories', (select coalesce(jsonb_agg(jsonb_build_object('id', c.id, 'discipline', c.discipline, 'code', c.code, 'name', c.name_id,
        'level', c.level, 'birth_year_min', c.birth_year_min, 'birth_year_max', c.birth_year_max, 'fee', c.fee,
        'active', c.active, 'exhibition', c.exhibition, 'sort', c.sort) order by c.discipline, c.sort, c.id), '[]'::jsonb) from jo.categories c)
  ) into v;
  perform jo.log(st.id, 'data_final_diunduh', 'laporan', null,
    jsonb_build_object('submissions', jsonb_array_length(v->'submissions'), 'athletes', jsonb_array_length(v->'athletes')));
  return v;
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_audit(p_kind text DEFAULT 'nilai'::text, p_mode text DEFAULT 'real'::text, p_limit integer DEFAULT 300)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_panels()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; g text;
begin
  st := jo.require_judging();
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  return (select coalesce(jsonb_agg(to_jsonb(p) || jsonb_build_object('category', (select name_id from jo.categories where id = p.category_id))
            order by p.discipline, p.category_id nulls first, p.apparatus nulls first), '[]'::jsonb)
            from jo.judge_panels p where p.discipline = any(jo.group_discs(g)));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_sheet(p_category integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'jo', 'public'
AS $function$
declare st jo.staff; c jo.categories; v_mode text; v_full boolean; v_day date := jo.j_day();
begin
  st := jo.require_judging();
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  v_mode := jo.mode_of(st);
  v_full := jo.j_full(st);
  if not v_full and not exists (select 1 from jo.entries e join jo.sessions ss on ss.id = e.session_id
                                 where e.category_id = c.id and e.status in ('aktif','dns') and (ss.day = v_day or (jo.j_past(st) and ss.day < v_day))) then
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
    'entries', jo.jsheet_entries_cached(c.id, v_mode, v_full or jo.j_past(st), v_day), 'past', jo.j_past(st),
    'others', jo.jsheet_others(c.id, v_mode, v_full or jo.j_past(st), v_day));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_juri_me()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
    'rg_live', g = 'RG' and jo.rg_live_ok(st),
    'music_flags', case when g = 'RG' and st.role in ('owner','superadmin','td','operator')
                        then (select count(*) from jo.rg_music m where m.flagged or m.status in ('fail','pick')) end);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_me()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  select * into st from jo.current_staff();
  if st.id is null then return null; end if;
  return jo.staff_json(st) || jsonb_build_object('pm_enabled', coalesce(jo.setting_bool('pm_enabled'), true));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_merge_club(p_from uuid, p_into uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_save_rules(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; r jsonb := coalesce(p->'rules', '{}'::jsonb); s jsonb := coalesce(p->'settings', '{}'::jsonb);
  v_old jsonb := jo.rules(); v_new jsonb; k text; nat text; v integer; v_changes jsonb := '{}'::jsonb;
  v_old_set jsonb; v_slots text[] := array['akte','ktp','ijazah','bpjs','passport','photo'];
  v_ints jsonb := '{"max_athletes":[1,100],"team_max":[1,20],"team_fee":[0,100000000],"team_counting":[1,20],
                    "qris_cap":[100000,1000000000],"bulk_min":[1,250],"bulk_max":[1,250],"bulk_days":[1,30]}';
  v_labels jsonb := '{"max_athletes":"Maks. atlet per pendaftaran","team_max":"Maks. pesenam per tim","team_fee":"Biaya beregu",
                      "team_counting":"Nilai yang dihitung per tim","qris_cap":"Batas satu transaksi QRIS","bulk_min":"Minimal atlet pendaftaran massal",
                      "bulk_max":"Maksimal atlet pendaftaran massal","bulk_days":"Masa berlaku kode massal (hari)"}';
begin
  st := jo.require_staff(array['owner','superadmin']);

  v_new := v_old;
  if r ? 'guardian_age' then
    v := (r->>'guardian_age')::integer;
    if v is null or v < 0 or v > 30 then raise exception 'Usia wajib data wali harus 0–30 tahun.'; end if;
    v_new := v_new || jsonb_build_object('guardian_age', v);
  end if;
  if r ? 'proof_minutes' then
    v := (r->>'proof_minutes')::integer;
    if v is null or v < 0 or v > 1440 then raise exception 'Batas unggah bukti bayar harus 0–1440 menit (0 = tidak dihapus otomatis).'; end if;
    v_new := v_new || jsonb_build_object('proof_minutes', v);
  end if;
  if r ? 'rate_per_hour' then
    v := (r->>'rate_per_hour')::integer;
    if v is null or v < 1 or v > 1000 then raise exception 'Batas pendaftaran per perangkat harus 1–1000 per jam.'; end if;
    v_new := v_new || jsonb_build_object('rate_per_hour', v);
  end if;
  if r ? 'pair_with_individual' then
    if jsonb_typeof(r->'pair_with_individual') <> 'array'
       or exists (select 1 from jsonb_array_elements_text(r->'pair_with_individual') x where not exists (select 1 from jo.disciplines d where d.code = x)) then
      raise exception 'Daftar disiplin untuk nomor pasangan tidak valid.';
    end if;
    v_new := v_new || jsonb_build_object('pair_with_individual', r->'pair_with_individual');
  end if;
  if r ? 'priangan' then
    if length(coalesce(r->'priangan'->>'athlete_province','')) > 60 or length(coalesce(r->'priangan'->>'club_province','')) > 60 then
      raise exception 'Nama provinsi terlalu panjang.';
    end if;
    v_new := v_new || jsonb_build_object('priangan', jsonb_build_object(
      'wni', coalesce((r->'priangan'->>'wni')::boolean, true),
      'athlete_province', trim(coalesce(r->'priangan'->>'athlete_province','')),
      'club_province', trim(coalesce(r->'priangan'->>'club_province','')),
      'wna_club', coalesce((r->'priangan'->>'wna_club')::boolean, coalesce((v_old->'priangan'->>'wna_club')::boolean, false))));
  end if;
  if r ? 'docs' then
    foreach nat in array array['WNI','WNA'] loop
      for k in select jsonb_object_keys(coalesce(r->'docs'->nat, '{}'::jsonb)) loop
        if not (k = any(v_slots)) or coalesce(r->'docs'->nat->>k, '') not in ('wajib','opsional','tidak') then
          raise exception 'Pengaturan dokumen % tidak valid.', k;
        end if;
      end loop;
    end loop;
    v_new := v_new || jsonb_build_object('docs', jsonb_build_object(
      'WNI', (v_old->'docs'->'WNI') || coalesce(r->'docs'->'WNI', '{}'::jsonb),
      'WNA', (v_old->'docs'->'WNA') || coalesce(r->'docs'->'WNA', '{}'::jsonb)));
  end if;

  if v_new is distinct from v_old then
    insert into jo.settings (key, value, updated_at, updated_by) values ('reg_rules', v_new, now(), st.id)
    on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
    for k in select jsonb_object_keys(v_new) loop
      if v_new->k is distinct from v_old->k then
        v_changes := v_changes || jsonb_build_object(k, jsonb_build_object('before', v_old->k, 'after', v_new->k));
      end if;
    end loop;
  end if;

  for k in select jsonb_object_keys(s) loop
    if k = 'team_levels' then
      if jsonb_typeof(s->k) <> 'object' then raise exception 'Level beregu tidak valid.'; end if;
      if exists (select 1 from jsonb_each(s->k) x where x.key not in ('MAG','WAG') or jsonb_typeof(x.value) <> 'array') then
        raise exception 'Beregu hanya bisa untuk Artistik Putra atau Artistik Putri.';
      end if;
      if exists (select 1 from jsonb_each(s->k) x, jsonb_array_elements_text(x.value) lv
                  where not exists (select 1 from jo.categories c where c.discipline = x.key and c.level = lv)) then
        raise exception 'Ada level beregu yang tidak punya kategori.';
      end if;
    elsif v_ints ? k then
      v := (s->>k)::integer;
      if v is null or v < (v_ints->k->>0)::integer or v > (v_ints->k->>1)::integer then
        raise exception '% harus % sampai %.', coalesce(v_labels->>k, k), v_ints->k->>0, v_ints->k->>1;
      end if;
    else
      raise exception 'Pengaturan % tidak bisa diubah di sini.', k;
    end if;
  end loop;
  if coalesce((s->>'bulk_min')::integer, jo.setting_int('bulk_min'), 30) > coalesce((s->>'bulk_max')::integer, jo.setting_int('bulk_max'), 250) then
    raise exception 'Minimal atlet pendaftaran massal tidak boleh lebih besar dari maksimalnya.';
  end if;
  if coalesce((s->>'team_counting')::integer, jo.setting_int('team_counting'), 4) > coalesce((s->>'team_max')::integer, jo.setting_int('team_max'), 6) then
    raise exception 'Jumlah nilai yang dihitung untuk tim tidak boleh lebih dari jumlah maksimal pesenam per tim.';
  end if;
  for k in select jsonb_object_keys(s) loop
    v_old_set := jo.setting(k);
    if v_old_set is distinct from (case when k = 'team_levels' then s->k else to_jsonb((s->>k)::integer) end) then
      insert into jo.settings (key, value, updated_at, updated_by)
      values (k, case when k = 'team_levels' then s->k else to_jsonb((s->>k)::integer) end, now(), st.id)
      on conflict (key) do update set value = excluded.value, updated_at = now(), updated_by = st.id;
      v_changes := v_changes || jsonb_build_object(k, jsonb_build_object('before', v_old_set, 'after', s->k));
    end if;
  end loop;

  if v_changes <> '{}'::jsonb then
    perform jo.log(st.id, 'aturan_diubah', 'setting', 'reg_rules', v_changes);
  end if;
  return public.console_rules();
end $function$
;

CREATE OR REPLACE FUNCTION public.console_td_results(p_category integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
                 jsonb_build_object('d', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total, 'status', j.status, 'flags', j.flags, 'db', j.slots->'DB', 'da', j.slots->'DA',
                 'changes', (select jsonb_agg(jsonb_build_object('at', l.at, 'action', l.action, 'reason', l.reason,
                    'by', (select s2.name from jo.staff s2 where s2.id = l.by_staff), 'old', l.old_val->>'total', 'new', l.new_val->>'total') order by l.at)
                  from jo.jscore_log l where l.jscore_id = j.id and l.action in ('koreksi','tukar','batal_verifikasi')))), '{}'::jsonb)
               from jo.jscores j join jo.entries e on e.id = j.entry_id where e.category_id = c.id and e.status = 'aktif' and j.mode = 'real' and not j.practice),
    'pending', (select count(*) from jo.jscores j join jo.entries e on e.id = j.entry_id
                 where e.category_id = c.id and e.status = 'aktif' and j.mode = 'real' and j.status <> 'verified'),
    'signatories', jo.setting('signatories'),
    'roster', jo.roster_map(array(select distinct x.session_id from jo.entries x where x.category_id = c.id and x.session_id is not null)),
    'sessions', (select coalesce(jsonb_agg(jsonb_build_object('id', ss.id, 'name', ss.name, 'day', ss.day, 'start_time', ss.start_time) order by ss.day, ss.start_time), '[]'::jsonb)
                 from jo.sessions ss where ss.id in (select distinct x.session_id from jo.entries x where x.category_id = c.id)));
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_save(p_code text, p_person text, p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_setup(p_code text, p_person text, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare b jo.bulk_accounts; v_first boolean; v_col jsonb := '[]'::jsonb; x jsonb; i integer := 0; v_club jo.clubs; v_role text;
begin
  b := jo.bulk_auth(p_code, null, true);
  v_first := b.owner_name is null;
  if not v_first and coalesce(p_person,'') <> 'pemilik'
     and not (coalesce(p_person,'') = 'panitia' and jo.bulk_person_name(b, 'panitia') is not null) then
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_thumb(p_code text, p_person text, p_row integer)
 RETURNS text
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare b jo.bulk_accounts;
begin
  b := jo.bulk_auth(p_code, p_person, false);
  return (select coalesce((select a.photo_thumb from jo.athletes a where a.bulk_row_id = r.id and a.photo_thumb is not null limit 1), r.photo_thumb)
            from jo.bulk_rows r where r.bulk_id = b.id and r.row_no = p_row);
end $function$
;

CREATE OR REPLACE FUNCTION jo.age_label_for(p_min integer, p_max integer, p_style text DEFAULT NULL::text)
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare y integer := coalesce(jo.setting_int('event_year'), 2026); lo integer; hi integer;
begin
  if coalesce(p_style, '') ilike 'kelahiran%' then
    if p_min is not null and p_max is not null then
      return 'Kelahiran ' || case when p_min = p_max then p_min::text else p_min || '–' || p_max end;
    elsif p_min is not null then return 'Kelahiran ' || p_min || ' ke atas';
    elsif p_max is not null then return 'Kelahiran ' || p_max || ' ke bawah';
    else return 'Usia terbuka'; end if;
  end if;
  lo := y - p_max; hi := y - p_min;
  if p_min is not null and p_max is not null then
    return case when lo = hi then lo || ' tahun' else lo || '–' || hi || ' tahun' end;
  elsif p_min is not null then return hi || ' tahun ke bawah';
  elsif p_max is not null then return lo || ' tahun ke atas';
  end if;
  return 'Usia terbuka';
end $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_code_label(b jo.bulk_accounts)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case jo.bulk_mode(b) when 'pulih' then 'JO26-PL-' when 'susulan' then 'JO26-SL-' else 'JO26-MS-' end || lpad(b.seq::text, 3, '0')
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_console_row(b jo.bulk_accounts)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_files_open(b jo.bulk_accounts)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select b.status = 'aktif' and now() < jo.bulk_event_start()
     and (jo.bulk_is_pulih(b)
          or (b.expires_at is not null and now() <= b.expires_at and (jo.bulk_is_special(b) or now() <= jo.bulk_deadline()))
          or (b.files_until is not null and now() <= b.files_until))
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_new_code()
 RETURNS text
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  select 'MS-' || jo.rand_code(4) || '-' || jo.rand_code(4) || '-' || jo.rand_code(4)
$function$
;

CREATE OR REPLACE FUNCTION jo.category_dns(p_cat integer)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object('entry_id', en.id, 'athletes', jo.entry_athletes_json(en.id),
           'club', jo.entry_club_label(en.id), 'region', jo.entry_region(en.id), 'start_order', en.start_order)
           order by en.group_no nulls last, en.start_order nulls last), '[]'::jsonb)
    from jo.entries en join jo.submissions s on s.id = en.submission_id
   where en.category_id = p_cat and en.status = 'dns' and not en.team_only and (s.status = 'lunas' or coalesce(en.in_startlist, false))
$function$
;

CREATE OR REPLACE FUNCTION jo.category_relabel(p_id integer, p_old jo.categories)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare c jo.categories; v_new text; v_new_en text; v_old_en text; v_name text; v_name_en text;
begin
  select * into c from jo.categories where id = p_id;
  if c.birth_year_min is not distinct from p_old.birth_year_min and c.birth_year_max is not distinct from p_old.birth_year_max then
    return;
  end if;
  v_new := jo.age_label_for(c.birth_year_min, c.birth_year_max, p_old.age_label);
  v_name := c.name_id;
  if coalesce(p_old.age_label, '') <> '' then
    if position(p_old.age_label in v_name) > 0 then v_name := replace(v_name, p_old.age_label, v_new);
    elsif position(lower(p_old.age_label) in v_name) > 0 then v_name := replace(v_name, lower(p_old.age_label), lower(v_new));
    end if;
  end if;
  v_old_en := jo.age_label_en(p_old.birth_year_min, p_old.birth_year_max);
  v_new_en := jo.age_label_en(c.birth_year_min, c.birth_year_max);
  v_name_en := c.name_en;
  if position('(' || v_old_en || ')' in v_name_en) > 0 then
    v_name_en := replace(v_name_en, '(' || v_old_en || ')', '(' || v_new_en || ')');
  end if;
  update jo.categories set age_label = v_new, name_id = v_name, name_en = v_name_en where id = p_id;
end $function$
;

CREATE OR REPLACE FUNCTION jo.comp_age(p_birth date)
 RETURNS integer
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(jo.setting_int('event_year'), 2026) - extract(year from p_birth)::integer
$function$
;

CREATE OR REPLACE FUNCTION jo.dir_athlete_visible(p_athlete uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select exists (
    select 1 from jo.athletes a
      join jo.submissions s on s.id = a.submission_id
      join jo.entry_athletes ea on ea.athlete_id = a.id
      join jo.entries en on en.id = ea.entry_id
     where a.id = p_athlete and s.status = 'lunas' and a.doc_status = 'valid' and en.status <> 'dibatalkan')
$function$
;

CREATE OR REPLACE FUNCTION jo.email_layout(p_title text, p_body text, p_lang text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.j_full(st jo.staff)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$ select st.role = 'owner' $function$
;

CREATE OR REPLACE FUNCTION jo.live_board(p_cat integer, p_mode text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
    select j.* from jo.jscores j join e on e.id = j.entry_id where j.mode = p_mode and j.status in ('submitted','verified') and not j.practice
  ), per as (
    select e.id,
      jsonb_object_agg(j.apparatus, jsonb_build_object('d', j.d, 'e', j.e, 'a', j.a, 'pen', j.pen, 'total', j.total,
        'at', extract(epoch from coalesce(j.verified_at, j.submitted_at, j.updated_at)))) filter (where j.id is not null) as apps,
      round(sum(case when c.code in ('WAG-PJ','WAG-JR','MAG-JR') and j.apparatus = 'VT' and j.slots is not null
                   then coalesce((jo.calc_slots(jo.panel_for(c.id, 'VT'), j.slots)->'runs'->0->>'akhir')::numeric, j.total)
                   else j.total end), 3) as total, max(extract(epoch from coalesce(j.verified_at, j.submitted_at, j.updated_at))) as last_at, count(j.id) as n
    from e left join j on j.entry_id = e.id group by e.id
  )
  select coalesce(jsonb_agg(jsonb_build_object(
      'id', per.id, 'name', jo.entry_name_mode(per.id, p_mode), 'club', jo.entry_club_label(per.id),
      'photo', (select a.photo_path from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id
                 where ea.entry_id = per.id order by a.sort limit 1),
      'apps', per.apps, 'total', per.total, 'n', per.n, 'last_at', per.last_at,
      'start_order', (select en.start_order from jo.entries en where en.id = per.id))), '[]'::jsonb)
    into rows from per where per.n > 0;
  return jsonb_build_object('key', p_mode || ':' || c.id, 'mode', p_mode,
    'category', jsonb_build_object('id', c.id, 'name', c.name_id, 'discipline', c.discipline, 'competitors', n_comp, 'exhibition', c.exhibition, 'code', c.code,
      'achievement', coalesce((c.medal_rule->>'achievement')::boolean, false), 'n_apps', cardinality(c.apparatus)),
    'apparatus', apps, 'rows', rows,
    'last_at', (select max((r->>'last_at')::numeric) from jsonb_array_elements(rows) r));
end $function$
;

CREATE OR REPLACE FUNCTION jo.purge_submission(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_backup_last()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner']);
  return jsonb_build_object('data', jo.setting('backup_last'), 'files', jo.setting('backup_files_last'));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_add_payment(p_batch uuid, p_amount integer, p_date date, p_path text, p_note text, p_verify boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; bt jo.bulk_batches; v_id bigint; v_note text := nullif(trim(coalesce(p_note,'')),''); v_uid uuid := auth.uid();
begin
  st := jo.bulk_manager();
  select * into bt from jo.bulk_batches where id = p_batch for update;
  if bt.id is null then raise exception 'Batch tidak ditemukan.'; end if;
  if bt.status <> 'menunggu' then raise exception 'Batch ini sudah %.', case when bt.status = 'lunas' then 'lunas' else 'dibatalkan' end; end if;
  if coalesce(p_amount, 0) <= 0 then raise exception 'Isi nominal transfer.'; end if;
  if p_date is null or p_date > (now() at time zone 'Asia/Jakarta')::date then raise exception 'Tanggal transfer tidak valid.'; end if;
  if coalesce(p_path,'') = '' or split_part(p_path, '/', 1) <> v_uid::text then raise exception 'Unggah bukti transfer.'; end if;
  insert into jo.bulk_payments (batch_id, amount, transfer_date, proof_path, person, note)
  values (bt.id, p_amount, p_date, p_path, st.name || ' (panitia, bukti dari klub)', v_note)
  returning id into v_id;
  perform jo.bulk_add_log(bt.bulk_id, st.name, 'bukti_transfer_panitia', jsonb_build_object('code', bt.code, 'amount', p_amount, 'date', p_date, 'note', v_note));
  perform jo.log(st.id, 'massal_bukti_transfer_panitia', 'bulk', bt.bulk_id::text, jsonb_build_object('code', bt.code, 'amount', p_amount, 'date', p_date, 'note', v_note));
  if coalesce(p_verify, false) then
    return public.console_bulk_verify(v_id, true, coalesce(v_note, 'Bukti dikirim klub langsung ke panitia; dicek di mutasi'));
  end if;
  return public.console_bulk(bt.bulk_id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_new_code(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v_code text := jo.bulk_new_code(); b jo.bulk_accounts;
begin
  st := jo.bulk_manager();
  update jo.bulk_accounts set code_hash = jo.sha256(jo.norm_code(v_code)), code_hint = right(v_code, 4), status = 'aktif', updated_at = now()
   where id = p_id returning * into b;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  perform jo.bulk_add_log(b.id, st.name, 'kode_diganti', '{}'::jsonb);
  perform jo.log(st.id, 'massal_kode_diganti', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label));
  return jsonb_build_object('item', jo.bulk_console_row(b), 'code', v_code);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_draw_order(p_category integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_faq_set_status(p_id uuid, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; x jo.faq_items;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  if p_status not in ('draf','terbit','arsip') then raise exception 'Status tidak dikenal.'; end if;
  select * into x from jo.faq_items where id = p_id;
  if x.id is null then raise exception 'Pertanyaan tidak ditemukan.' using hint = 'ERR_NOT_FOUND'; end if;
  update jo.faq_items set status = p_status, updated_at = now(), updated_by = st.name where id = p_id;
  perform jo.log(st.id, 'faq_status', 'faq', p_id::text, jsonb_build_object('slug', x.slug, 'from', x.status, 'to', p_status));
  return public.console_faq();
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_club_notes()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_judging();
  return (select coalesce(jsonb_agg(jsonb_build_object('entry_id', e.id, 'name', jo.entry_name_mode(e.id, 'real'), 'club', jo.entry_club_label(e.id),
            'category', c.name_id, 'session', ss.name, 'day', ss.day, 'group', e.group_label, 'note', e.club_note) order by ss.day, ss.start_time, e.group_label), '[]'::jsonb)
    from jo.entries e join jo.categories c on c.id = e.category_id left join jo.sessions ss on ss.id = e.session_id
   where e.club_note is not null and e.status in ('aktif','dns'));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_live_screens()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_music_act(p_entry uuid, p_app text, p_action text, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v_app text := upper(trim(p_app)); m jo.rg_music;
begin
  st := jo.require_music();
  if p_action not in ('play','stop','done','reset','flag','unflag') then raise exception 'Aksi tidak dikenal.'; end if;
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_new_email_secret()
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v text := jo.rand_code(32, '23456789abcdefghjkmnpqrstuvwxyzABCDEFGHJKMNPQRSTUVWXYZ');
begin
  st := jo.require_staff(array['owner']);
  insert into jo.settings (key, value) values ('outbox_secret_hash', to_jsonb(jo.sha256(v)))
  on conflict (key) do update set value = excluded.value, updated_at = now();
  perform jo.log(st.id, 'secret_email_diganti', 'setting', 'outbox_secret_hash');
  return jsonb_build_object('secret', v);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_pm_save(p_kind text, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; v_id uuid;
begin
  st := jo.pm_require('tulis');
  v_id := jo.pm_save_row(p_kind, p);
  perform jo.log(st.id, 'proyek_simpan', 'pm_' || p_kind, coalesce(v_id::text, p_kind),
    jsonb_build_object('nama', coalesce(p->>'task', p->>'uraian', p->>'source', p->>'name', p_kind)));
  return jsonb_build_object('id', v_id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_team_publish(p_discipline text, p_level text, p_publish boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.jo_foto_photo(p_name text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (select 1 from jo.athletes a where a.photo_path = p_name and jo.foto_photo_ok(a.id))
$function$
;

CREATE OR REPLACE FUNCTION public.outbox_report(p_secret text, p_results jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_athlete_detail(p_kind text, p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare t jo.teams;
begin
  if not jo.athletes_open() then return jsonb_build_object('open', false); end if;
  if p_kind = 'athlete' then
    if not jo.dir_athlete_visible(p_id) then raise exception 'Data atlet tidak ditemukan.' using hint = 'ERR_NOT_FOUND'; end if;
    return jsonb_build_object('open', true,
      'bio', (select jsonb_build_object('athlete_no', a.athlete_no, 'name', a.full_name, 'gender', a.gender,
                   'age', 2026 - extract(year from a.birth_date)::int,
                   'club', coalesce(k.name, 'Perorangan'), 'kab_kota', coalesce(k.kab_kota, a.kab_kota), 'province', coalesce(k.province, a.province),
                   'country', coalesce(k.country, a.country), 'discipline', s.discipline,
                   'photo', case when jo.photo_ok(a.birth_date) then a.photo_thumb end, 'photo_hidden', not jo.photo_ok(a.birth_date))
                  from jo.athletes a join jo.submissions s on s.id = a.submission_id left join jo.clubs k on k.id = s.club_id where a.id = p_id),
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_music_set(p_code text, p_email text, p_entry uuid, p_music jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare s jo.submissions; e jo.entries; c jo.categories; k text; v_url text; v_old text;
        v_new jsonb; v_replaced integer := 0; v_changed integer := 0; v_action text;
begin
  s := jo.music_auth(p_code, p_email);
  select * into e from jo.entries where id = p_entry and submission_id = s.id and status <> 'dibatalkan' for update;
  if e.id is null then raise exception 'Atlet tidak ditemukan di pendaftaran ini.' using hint = 'ERR_NOT_FOUND'; end if;
  select * into c from jo.categories where id = e.category_id;
  if c.discipline <> 'RG' then raise exception 'Tautan musik hanya untuk Ritmik.'; end if;
  if coalesce(jo.setting_bool('rg_music_locked'), false) then
    raise exception 'Musik sudah dikunci panitia dan disiapkan untuk diputar di venue. Untuk perubahan, hubungi narahubung Ritmik.' using hint = 'ERR_MUSIC_CLOSED';
  end if;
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_result_bio(p_id uuid)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_build_object('gender', a.gender, 'age', 2026 - extract(year from a.birth_date)::int,
      'kab_kota', coalesce(k.kab_kota, a.kab_kota), 'province', coalesce(k.province, a.province),
      'photo', case when jo.photo_ok(a.birth_date) then a.photo_thumb end, 'photo_hidden', not jo.photo_ok(a.birth_date),
      'photo_path', case when jo.hasil_photo_ok(a.id) then a.photo_path end)
    from jo.athletes a join jo.submissions s on s.id = a.submission_id left join jo.clubs k on k.id = s.club_id
   where jo.athletes_open() and a.id = p_id and jo.dir_athlete_visible(a.id)
$function$
;

CREATE OR REPLACE FUNCTION jo.apparatus_label(p_disc text, p_code text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce((select x->>'id' from jo.disciplines d cross join jsonb_array_elements(d.apparatus) x
                    where d.code = p_disc and x->>'code' = p_code), p_code)
$function$
;

CREATE OR REPLACE FUNCTION jo.athlete_docs_missing(a jo.athletes)
 RETURNS text[]
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jo.athlete_docs_missing_r(a, jo.rules()->'docs')
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_add_log(p_bulk uuid, p_person text, p_action text, p_detail jsonb DEFAULT '{}'::jsonb)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  insert into jo.bulk_log (bulk_id, person, action, detail) values (p_bulk, p_person, p_action, coalesce(p_detail, '{}'::jsonb));
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_public_json(b jo.bulk_accounts)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'code_label', jo.bulk_code_label(b), 'label', b.label, 'status', b.status,
    'opened_at', b.opened_at, 'expires_at', b.expires_at, 'extended_days', b.extended_days,
    'setup', b.owner_name is not null,
    'owner', case when b.owner_name is not null then jsonb_build_object('name', b.owner_name, 'phone', b.owner_phone, 'email', b.owner_email, 'role', b.owner_role) end,
    'collaborators', b.collaborators,
    'people', (case when b.owner_name is not null then
        jsonb_build_array(jsonb_build_object('id', 'pemilik', 'name', b.owner_name, 'role', 'Pemilik')) ||
        coalesce((select jsonb_agg(jsonb_build_object('id', x->>'id', 'name', x->>'name', 'role', 'Kolaborator')) from jsonb_array_elements(b.collaborators) x), '[]'::jsonb)
      else '[]'::jsonb end)
      || case when jo.bulk_is_special(b) and (jo.pulih_staff()).id is not null
              then jsonb_build_array(jsonb_build_object('id', 'panitia', 'name', jo.bulk_person_name(b, 'panitia'), 'role', 'Panitia')) else '[]'::jsonb end,
    'club', case when b.club_id is not null then (select jsonb_build_object('id', c.id, 'name', c.name, 'kab_kota', c.kab_kota, 'province', c.province, 'country', c.country) from jo.clubs c where c.id = b.club_id)
                 else b.club_new end,
    'locked', not jo.bulk_is_pulih(b) and ((b.expires_at is not null and now() > b.expires_at) or (not jo.bulk_is_special(b) and now() > jo.bulk_deadline())),
    'files_open', jo.bulk_files_open(b), 'files_until', jo.bulk_files_until(b),
    'min', jo.bulk_cfg_int(b, 'min'), 'max', jo.bulk_cfg_int(b, 'max'), 'pay_hours', jo.bulk_cfg_int(b, 'pay_hours'),
    'mode', jo.bulk_mode(b), 'disciplines', case when jo.bulk_is_susulan(b) then b.settings->'disciplines' end, 'until', case when jo.bulk_is_susulan(b) then b.expires_at end,
    'staff', jo.bulk_is_special(b) and (jo.pulih_staff()).id is not null,
    'sources', case when jo.bulk_is_pulih(b) then coalesce(b.settings->'sources', '[]'::jsonb) end,
    'pulih_note', case when jo.bulk_is_pulih(b) then b.settings->>'note' end,
    'missing_contact', case when jo.bulk_is_pulih(b) then to_jsonb(array_remove(array[
        case when length(regexp_replace(coalesce(b.owner_phone, ''), '[^0-9]', '', 'g')) < 9 then 'phone' end,
        case when coalesce(b.owner_email, '') !~* '^[^@\s]+@[^@\s]+\.[^@\s]+$' then 'email' end,
        case when coalesce(b.owner_role, '') not in ('pemilik','admin','pelatih','manajer','lainnya') then 'role' end,
        case when b.club_id is null and (coalesce(b.club_new->>'name', '') = ''
               or (coalesce(b.club_new->>'country', 'Indonesia') = 'Indonesia'
                   and (coalesce(b.club_new->>'province', '') = '' or coalesce(b.club_new->>'kab_kota', '') = ''))) then 'club' end
      ], null)) end)
$function$
;

CREATE OR REPLACE FUNCTION jo.current_staff()
 RETURNS jo.staff
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jsonb_populate_record(null::jo.staff, to_jsonb(s) || jsonb_build_object('is_dummy', s.is_dummy or ss.sim))
  from jo.staff s join jo.staff_sessions ss on ss.staff_id = s.id
  where ss.uid = auth.uid() and ss.expires_at > now() and s.active
  limit 1
$function$
;

CREATE OR REPLACE FUNCTION jo.deadline_tick()
 RETURNS integer
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare r record; n integer := 0; v_bulk timestamptz := nullif(jo.setting_text('bulk_pay_until'), '')::timestamptz;
begin
  for r in select code, close_at from jo.disciplines
            where registration_open and close_at is not null and now() >= close_at for update skip locked loop
    update jo.disciplines set registration_open = false where code = r.code;
    perform jo.log(null, 'disiplin_ditutup_terjadwal', 'discipline', r.code, jsonb_build_object('close_at', r.close_at));
    n := n + 1;
  end loop;

  for r in select s.id, s.code, s.discipline, s.total_amount, s.contact_name, coalesce(s.pay_until_override, d.pay_until) as pay_until
             from jo.submissions s join jo.disciplines d on d.code = s.discipline
            where s.status = 'menunggu_pembayaran' and s.bulk_batch_id is null and s.payment_method = 'qris'
              and s.proof_path is null and coalesce(s.pay_until_override, d.pay_until) is not null and now() >= coalesce(s.pay_until_override, d.pay_until)
            for update of s skip locked loop
    update jo.submissions set status = 'dibatalkan', updated_at = now(),
      cancel_reason = 'Otomatis: belum ada bukti bayar sampai batas bayar ' || to_char(r.pay_until at time zone 'Asia/Jakarta', 'DD-MM-YYYY HH24.MI') || ' WIB'
     where id = r.id;
    update jo.entries set status = 'dibatalkan' where submission_id = r.id;
    perform jo.log(null, 'pendaftaran_dibatalkan_otomatis', 'submission', r.id::text,
      jsonb_build_object('code', r.code, 'discipline', r.discipline, 'contact', r.contact_name, 'total', r.total_amount, 'pay_until', r.pay_until));
    n := n + 1;
  end loop;

  if v_bulk is not null and now() >= v_bulk then
    for r in select bt.id, bt.code, a as acc from jo.bulk_batches bt join jo.bulk_accounts a on a.id = bt.bulk_id
              where bt.status = 'menunggu' and coalesce(a.settings->>'mode', '') <> 'pulih' and jo.bulk_batch_free(bt.id)
                and now() >= coalesce(nullif(a.settings->>'pay_until', '')::timestamptz, v_bulk)
              for update of bt skip locked loop
      perform jo.bulk_cancel(r.acc, r.id, 'draf', 'Sistem', null,
        'Otomatis: belum ada pembayaran sampai batas bayar ' || to_char(v_bulk at time zone 'Asia/Jakarta', 'DD-MM-YYYY HH24.MI') || ' WIB');
      perform jo.log(null, 'massal_batch_dibatalkan', 'bulk', (r.acc).id::text,
        jsonb_build_object('club', (r.acc).label, 'batch', r.code, 'mode', 'draf', 'reason', 'otomatis: batas bayar massal'));
      n := n + 1;
    end loop;
  end if;
  return n;
end $function$
;

CREATE OR REPLACE FUNCTION jo.in_pulih()
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(current_setting('jo.pulih', true), '') <> ''
$function$
;

CREATE OR REPLACE FUNCTION jo.issue_json(st jo.staff, i jo.issues)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jsonb_build_object('id', i.id, 'created_at', i.created_at, 'updated_at', i.updated_at,
    'reporter', i.reporter, 'reporter_name', i.reporter_name,
    'reporter_role', (select role from jo.staff where id = i.reporter),
    'discipline', i.discipline, 'title', i.title, 'body', i.body, 'shot_path', i.shot_path,
    'status', i.status, 'handled_by', (select name from jo.staff where id = i.handled_by), 'resolved_at', i.resolved_at,
    'comments', (select count(*) from jo.issue_comments c where c.issue_id = i.id),
    'unread', i.updated_at > coalesce((select seen_at from jo.issue_reads r where r.staff_id = st.id and r.issue_id = i.id), 'epoch'::timestamptz),
    'can_manage', st.role in ('owner','superadmin') or (st.role = 'admin' and (st.discipline is null or i.discipline is null or i.discipline = st.discipline)))
$function$
;

CREATE OR REPLACE FUNCTION jo.j_in_session(p_entry uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case jo.j_mode()
    when 'sim' then false
    when 'real' then true
    else coalesce((select now() >= ((ss.day + case when ss.discipline = 'RG'
                                          then (select min(y.start_time) from jo.sessions y where y.discipline = 'RG' and y.day = ss.day)
                                          else ss.start_time end) at time zone 'Asia/Jakarta') - interval '30 minutes'
                      and now() < ((ss.day + 1)::timestamp at time zone 'Asia/Jakarta')
                     from jo.entries e join jo.sessions ss on ss.id = e.session_id where e.id = p_entry), false) end
$function$
;

CREATE OR REPLACE FUNCTION jo.jury_json(j jo.jury_applications)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select to_jsonb(j) - 'auth_uid' || jsonb_build_object(
    'staff_name', (select name from jo.staff where id = j.staff_id),
    'staff_active', (select active from jo.staff where id = j.staff_id),
    'reviewed_by_name', (select name from jo.staff where id = j.reviewed_by))
$function$
;

CREATE OR REPLACE FUNCTION jo.mode_of(st jo.staff)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case when st.is_dummy then 'dummy' else 'real' end
$function$
;

CREATE OR REPLACE FUNCTION jo.photo_ok(p_birth date)
 RETURNS boolean
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select p_birth is not null and p_birth <= date '2016-12-12'
$function$
;

CREATE OR REPLACE FUNCTION jo.pm_save_row(p_kind text, p jsonb)
 RETURNS uuid
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.priangan_desc()
 RETURNS text
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
declare r jsonb := jo.rules()->'priangan'; parts text[] := '{}';
  ap text := nullif(trim(coalesce(r->>'athlete_province','')), '');
  cp text := nullif(trim(coalesce(r->>'club_province','')), '');
begin
  if ap is not null then parts := parts || ('alamat identitas di ' || ap); end if;
  if cp is not null then parts := parts || ('klub di ' || cp); end if;
  return 'Khusus atlet' || case when coalesce((r->>'wni')::boolean, true) then ' WNI' else '' end
    || case when array_length(parts, 1) > 0 then ' dengan ' || array_to_string(parts, ' dan ') else '' end
    || case when coalesce((r->>'wna_club')::boolean, false) and coalesce((r->>'wni')::boolean, true)
            then '; atlet WNA boleh bila klubnya ' || coalesce('di ' || cp, 'memenuhi syarat') else '' end;
end $function$
;

CREATE OR REPLACE FUNCTION jo.pulih_create(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare v_code text := 'PL-' || jo.rand_code(4) || '-' || jo.rand_code(4) || '-' || jo.rand_code(4);
        b jo.bulk_accounts; x jsonb; i integer := 0;
begin
  if length(trim(coalesce(p->>'label', ''))) < 3 then raise exception 'Isi label akun.'; end if;
  insert into jo.bulk_accounts (seq, code_hash, code_hint, label, note, owner_name, owner_phone, owner_email, owner_role,
                                club_id, club_new, settings)
  values (nextval('jo.bulk_seq'), jo.sha256(jo.norm_code(v_code)), right(v_code, 4), trim(p->>'label'), nullif(trim(coalesce(p->>'note', '')), ''),
          nullif(trim(coalesce(p->'owner'->>'name', '')), ''), nullif(trim(coalesce(p->'owner'->>'phone', '')), ''),
          nullif(lower(trim(coalesce(p->'owner'->>'email', ''))), ''), nullif(trim(coalesce(p->'owner'->>'role', '')), ''),
          nullif(p->>'club_id', '')::uuid, case when nullif(p->>'club_id', '') is null then p->'club_new' end,
          jsonb_build_object('mode', 'pulih', 'min', 1, 'max', 250, 'pay_hours', 48,
                             'sources', coalesce(p->'sources', '[]'::jsonb), 'note', p->>'note'))
  returning * into b;
  for x in select * from jsonb_array_elements(coalesce(p->'rows', '[]'::jsonb)) loop
    i := i + 1;
    insert into jo.bulk_rows (bulk_id, row_no, data, updated_by)
    values (b.id, i, jsonb_build_object('nationality', 'WNI', 'docs', '{}'::jsonb) || x, 'Panitia (dipulihkan)');
  end loop;
  perform jo.bulk_add_log(b.id, 'Panitia', 'akun_pulih_dibuat', jsonb_build_object('rows', i, 'sources', (select coalesce(jsonb_agg(s->>'code'), '[]'::jsonb) from jsonb_array_elements(coalesce(p->'sources', '[]'::jsonb)) s)));
  perform jo.log(null, 'pulih_akun_dibuat', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'label', b.label, 'rows', i));
  return jsonb_build_object('id', b.id, 'code', v_code, 'code_label', jo.bulk_code_label(b), 'rows', i,
                            'link', jo.site_url() || 'pulih.html?kode=' || v_code,
                            'staff_link', jo.site_url() || 'pulih.html?akun=' || b.id);
end $function$
;

CREATE OR REPLACE FUNCTION jo.reg_is_open()
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  with s as (
    select coalesce((select (value #>> '{}')::boolean from jo.settings where key = 'registration_open'), false) as man,
           coalesce((select updated_at from jo.settings where key = 'registration_open'), '-infinity'::timestamptz) as at,
           (select nullif(value #>> '{}', '')::timestamptz from jo.settings where key = 'reg_close_at') as c,
           (select nullif(value #>> '{}', '')::timestamptz from jo.settings where key = 'reg_reopen_at') as o)
  select coalesce((select e.v from (values (s.c, false), (s.o, true)) e(t, v)
                    where e.t is not null and e.t <= now() and e.t > s.at order by e.t desc limit 1), s.man)
    from s
$function$
;

CREATE OR REPLACE FUNCTION jo.setting_bool(k text)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select (value #>> '{}')::boolean from jo.settings where key = k
$function$
;

CREATE OR REPLACE FUNCTION jo.setting_text(k text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select value #>> '{}' from jo.settings where key = k
$function$
;

CREATE OR REPLACE FUNCTION jo.sha256(t text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select encode(extensions.digest(t, 'sha256'), 'hex')
$function$
;

CREATE OR REPLACE FUNCTION jo.staff_json(st jo.staff)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select jsonb_build_object(
    'id', st.id, 'name', st.name, 'role', st.role, 'discipline', st.discipline,
    'apparatus', st.apparatus, 'components', st.components, 'code_hint', st.code_hint,
    'active', st.active, 'note', st.note, 'created_at', st.created_at, 'last_login_at', st.last_login_at, 'phone', st.phone,
    'access_windows', st.access_windows, 'window', jo.staff_window(st),
    'disc_group', st.disc_group, 'is_dummy', st.is_dummy)
$function$
;

CREATE OR REPLACE FUNCTION jo.susulan_create(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
declare v_code text := 'SL-' || jo.rand_code(4) || '-' || jo.rand_code(4) || '-' || jo.rand_code(4);
        b jo.bulk_accounts; v_until timestamptz := coalesce(nullif(p->>'until', '')::timestamptz, jo.bulk_deadline());
begin
  if length(trim(coalesce(p->>'label', ''))) < 3 then raise exception 'Isi label akun.'; end if;
  insert into jo.bulk_accounts (seq, code_hash, code_hint, label, note, owner_name, owner_phone, owner_email, owner_role,
                                club_id, club_new, expires_at, settings)
  values (nextval('jo.bulk_seq'), jo.sha256(jo.norm_code(v_code)), right(v_code, 4), trim(p->>'label'), nullif(trim(coalesce(p->>'note', '')), ''),
          nullif(trim(coalesce(p->'owner'->>'name', '')), ''), nullif(trim(coalesce(p->'owner'->>'phone', '')), ''),
          nullif(lower(trim(coalesce(p->'owner'->>'email', ''))), ''), nullif(trim(coalesce(p->'owner'->>'role', '')), ''),
          nullif(p->>'club_id', '')::uuid, case when nullif(p->>'club_id', '') is null then p->'club_new' end, v_until,
          jsonb_build_object('mode', 'susulan', 'min', coalesce((p->>'min')::int, 1), 'max', 250, 'pay_hours', 48,
                             'disciplines', coalesce(p->'disciplines', '["MAG","WAG","RG"]'::jsonb), 'note', p->>'note'))
  returning * into b;
  perform jo.bulk_add_log(b.id, 'Panitia', 'akun_susulan_dibuat', jsonb_build_object('until', v_until));
  perform jo.log(null, 'susulan_akun_dibuat', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'label', b.label, 'until', v_until));
  return jsonb_build_object('id', b.id, 'code', v_code, 'code_label', jo.bulk_code_label(b), 'until', v_until,
                            'link', jo.site_url() || 'susulan.html?kode=' || v_code,
                            'staff_link', jo.site_url() || 'susulan.html?akun=' || b.id);
end $function$
;

CREATE OR REPLACE FUNCTION jo.tr(l text, id text, en text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case when l = 'en' then en else id end
$function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_complete(p_id uuid, p_done boolean, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_swap(p_a uuid, p_b uuid, p_apparatus text, p_note text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'jo', 'public'
AS $function$
declare st jo.staff; v_mode text; v_app text := upper(trim(p_apparatus));
  ea jo.entries; eb jo.entries; ca jo.categories; cb jo.categories; pa jo.judge_panels; pb jo.judge_panels;
  ja jo.jscores; jb jo.jscores; sa jsonb; sb jsonb; calc jsonb; k text; t record; r jsonb := '{}'::jsonb;
begin
  st := jo.require_judging(array['owner','superadmin','verifikator']);
  v_mode := jo.mode_of(st);
  if length(trim(coalesce(p_note,''))) < 3 then raise exception 'Tulis alasan menukar nilai.'; end if;
  if p_a = p_b then raise exception 'Pilih atlet yang berbeda.'; end if;
  select * into ea from jo.entries where id = p_a; select * into eb from jo.entries where id = p_b;
  if ea.id is null or eb.id is null then raise exception 'Atlet tidak ditemukan.'; end if;
  if ea.session_id is distinct from eb.session_id then raise exception 'Kedua atlet harus di sesi yang sama.'; end if;
  if ea.status <> 'aktif' or eb.status <> 'aktif' then raise exception 'Salah satu atlet berstatus DNS/tidak aktif.'; end if;
  select * into ca from jo.categories where id = ea.category_id; select * into cb from jo.categories where id = eb.category_id;
  perform jo.check_discipline(st, ca.discipline); perform jo.check_discipline(st, cb.discipline);
  if not (v_app = any(ca.apparatus)) or not (v_app = any(cb.apparatus)) then raise exception 'Alat % tidak ada di kategori kedua atlet.', v_app; end if;
  if v_mode = 'real' and (ca.results_published or cb.results_published) and st.role not in ('owner','superadmin') then
    raise exception 'Hasil kategori sudah dikonfirmasi TD dan dipublikasikan. Minta superadmin menarik publikasi dulu.';
  end if;
  pa := jo.panel_for(ca.id, v_app); pb := jo.panel_for(cb.id, v_app);
  -- kunci berurutan agar tidak deadlock
  perform 1 from jo.jscores where mode = v_mode and apparatus = v_app and entry_id in (ea.id, eb.id) order by id for update;
  select * into ja from jo.jscores where mode = v_mode and entry_id = ea.id and apparatus = v_app;
  select * into jb from jo.jscores where mode = v_mode and entry_id = eb.id and apparatus = v_app;
  if ja.id is null and jb.id is null then raise exception 'Kedua atlet belum punya nilai di alat ini.'; end if;

  for t in select * from (values (1), (2)) x(n) loop
    declare me jo.entries; src jo.jscores; dst jo.jscores; pnl jo.judge_panels; cat jo.categories; v_slots jsonb := '{}'::jsonb; old jsonb; v_st text;
    begin
      if t.n = 1 then me := ea; src := jb; dst := ja; pnl := pa; cat := ca; else me := eb; src := ja; dst := jb; pnl := pb; cat := cb; end if;
      old := case when dst.id is null then null else jsonb_build_object('slots', dst.slots, 'total', dst.total, 'status', dst.status) end;
      if src.id is null then
        if dst.id is not null then delete from jo.jscores where id = dst.id; end if;
        if v_mode = 'real' then delete from jo.scores where entry_id = me.id and apparatus = v_app and component = 'FINAL'; end if;
        insert into jo.jscore_log (mode, jscore_id, entry_id, apparatus, action, old_val, new_val, by_staff, reason)
        values (v_mode, dst.id, me.id, v_app, 'tukar', old, null, st.id, trim(p_note));
        r := r || jsonb_build_object(me.id::text, null);
        continue;
      end if;
      for k in select key from jsonb_each(src.slots) loop
        if k = any(jo.panel_keys(pnl)) then v_slots := v_slots || jsonb_build_object(k, src.slots->k); end if;
      end loop;
      calc := jo.calc_slots(pnl, v_slots);
      v_st := case when src.status = 'verified' and (calc->>'total') is null then 'submitted' else src.status end;
      if dst.id is null then insert into jo.jscores (mode, entry_id, apparatus) values (v_mode, me.id, v_app) returning * into dst; end if;
      update jo.jscores set slots = v_slots, d = (calc->>'d')::numeric, e = (calc->>'e')::numeric, a = (calc->>'a')::numeric,
        pen = (calc->>'pen')::numeric, total = (calc->>'total')::numeric, flags = coalesce(calc->'flags','[]'::jsonb),
        status = v_st, note = src.note, practice = src.practice, entered_by = src.entered_by, entered_at = src.entered_at, submitted_at = src.submitted_at,
        verified_by = case when v_st = 'verified' then st.id end, verified_at = case when v_st = 'verified' then now() end, updated_at = now()
      where id = dst.id returning * into dst;
      insert into jo.jscore_log (mode, jscore_id, entry_id, apparatus, action, old_val, new_val, by_staff, reason)
      values (v_mode, dst.id, me.id, v_app, 'tukar', old, jsonb_build_object('slots', dst.slots, 'total', dst.total, 'status', dst.status), st.id, trim(p_note));
      if v_mode = 'real' then
        delete from jo.scores where entry_id = me.id and apparatus = v_app and component = 'FINAL';
        if dst.status = 'verified' and not dst.practice then
          insert into jo.scores (entry_id, apparatus, component, staff_id, value) values (me.id, v_app, 'FINAL', st.id, dst.total);
        end if;
        insert into jo.score_log (entry_id, apparatus, component, judge_id, old_value, new_value, changed_by, action, reason)
        values (me.id, v_app, 'FINAL', st.id, (old->>'total')::numeric, case when dst.status = 'verified' then dst.total end, st.id, 'tukar_nilai', trim(p_note));
      end if;
      r := r || jsonb_build_object(me.id::text, jsonb_build_object('id', dst.id, 'slots', dst.slots, 'flags', dst.flags, 'd', dst.d, 'e', dst.e, 'a', dst.a,
        'pen', dst.pen, 'total', dst.total, 'status', dst.status, 'note', dst.note, 'updated_at', dst.updated_at, 'practice', dst.practice,
        'verified_by', (select name from jo.staff where id = dst.verified_by), 'verified_at', dst.verified_at,
        'entered_by', (select name from jo.staff where id = dst.entered_by)));
    end;
  end loop;
  perform jo.live_ping_cat(v_mode, ca.id);
  if cb.id <> ca.id then perform jo.live_ping_cat(v_mode, cb.id); end if;
  return jsonb_build_object('ok', true, 'scores', r);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_juri_logout(p_wipe boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  select * into st from jo.current_staff();
  if st.id is not null and coalesce(p_wipe, false) and (st.is_dummy or st.role in ('owner','superadmin')) then
    perform jo.sim_wipe(st.id, 'keluar dan hapus simulasi');
  end if;
  delete from jo.staff_sessions where uid = auth.uid();
  return jsonb_build_object('ok', true);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_music_photos(p_ids uuid[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  perform jo.require_music();
  if coalesce(array_length(p_ids, 1), 0) > 30 then raise exception 'Terlalu banyak foto sekaligus.'; end if;
  return (select coalesce(jsonb_object_agg(a.id, a.photo_thumb), '{}'::jsonb) from jo.athletes a
           where a.id = any(p_ids) and a.photo_thumb is not null
             and exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories c on c.id = e.category_id
                          where ea.athlete_id = a.id and c.discipline = 'RG'));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_settings()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin']);
  return jsonb_build_object(
    'settings', (select coalesce(jsonb_object_agg(key, value), '{}'::jsonb) from jo.settings where key not in ('outbox_secret_hash')),
    'email_secret_set', jo.setting_text('outbox_secret_hash') is not null,
    'disciplines', (select coalesce(jsonb_agg(to_jsonb(d) order by d.sort), '[]'::jsonb) from jo.disciplines d));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_staff_delete(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_wa()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.outbox_claim(p_secret text, p_limit integer DEFAULT 20)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_medal_table(p_priangan boolean DEFAULT false)
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$ select jo.pub_cached('medal:' || coalesce(p_priangan, false), interval '60 seconds', format('select jo.public_medal_table_raw(%L)', coalesce(p_priangan, false))) $function$
;

CREATE OR REPLACE FUNCTION public.public_resend_link(p_code text, p_email text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_results(p_discipline text)
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select jo.pub_cached('results:' || case when p_discipline in ('MAG','WAG','RG','AER') then p_discipline else '' end, interval '60 seconds',
    format('select jo.public_results_raw(%L)', case when p_discipline in ('MAG','WAG','RG','AER') then p_discipline end))
$function$
;

CREATE OR REPLACE FUNCTION public.public_startlist(p_discipline text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jsonb_agg(jsonb_build_object(
    'category_id', c.id, 'discipline', c.discipline, 'name_id', c.name_id, 'name_en', c.name_en, 'level', c.level,
    'age_label', c.age_label, 'apparatus', c.apparatus, 'exhibition', c.exhibition,
    'entries', (select coalesce(jsonb_agg(jsonb_build_object(
        'start_order', en.start_order, 'group_no', en.group_no, 'group', en.group_label, 'lane', en.lane,
        'session', ses.name, 'day', ses.day, 'start_time', ses.start_time,
        'athletes', jo.entry_athletes_json(en.id), 'team_only', en.team_only,
        'club', jo.entry_club_label(en.id), 'region', jo.entry_region(en.id))
        order by ses.sort nulls last, ses.day nulls last, ses.start_time nulls last, en.group_no nulls last, en.start_order nulls last), '[]'::jsonb)
      from jo.entries en join jo.submissions s on s.id = en.submission_id
      left join jo.sessions ses on ses.id = en.session_id
      where en.category_id = c.id and en.status = 'aktif' and (s.status = 'lunas' or en.in_startlist))
  ) order by c.sort, c.id), '[]'::jsonb)
  from jo.categories c
  where c.startlist_published and c.active and (p_discipline is null or c.discipline = p_discipline)
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_cfg_int(b jo.bulk_accounts, k text)
 RETURNS integer
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(nullif(b.settings->>k, '')::integer,
    case k when 'min' then coalesce(jo.setting_int('bulk_min'), 30)
           when 'max' then coalesce(jo.setting_int('bulk_max'), 250)
           when 'pay_hours' then 48 end)
$function$
;

CREATE OR REPLACE FUNCTION jo.entry_club_label(p_entry uuid)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select coalesce(e.club_label, c.name, 'Perorangan')
  from jo.entries e join jo.submissions s on s.id = e.submission_id
  left join jo.clubs c on c.id = s.club_id
  where e.id = p_entry
$function$
;

CREATE OR REPLACE FUNCTION jo.file_slot_label(p_slot text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case p_slot when 'akte' then 'Akte Kelahiran' when 'ktp' then 'KTP' when 'ijazah' then 'Ijazah'
    when 'passport' then 'Paspor' when 'bpjs' then 'BPJS Ketenagakerjaan' when 'photo' then 'Pas foto' else p_slot end
$function$
;

CREATE OR REPLACE FUNCTION jo.pulih_restore_athletes(p_batch uuid)
 RETURNS void
 LANGUAGE sql
 SET search_path TO ''
AS $function$
  update jo.athletes a set athlete_no = r.data->'orig'->>'athlete_no'
    from jo.bulk_rows r
   where a.bulk_row_id = r.id and r.batch_id = p_batch
     and coalesce(r.data->'orig'->>'athlete_no', '') <> ''
     and split_part(r.data->'orig'->>'athlete_no', '-', 1) = r.data->>'discipline'
     and not exists (select 1 from jo.athletes x where x.athlete_no = r.data->'orig'->>'athlete_no');
$function$
;

CREATE OR REPLACE FUNCTION public.console_audit(p_filter jsonb DEFAULT '{}'::jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_restore(p_action bigint)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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

  else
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_set_expiry(p_id uuid, p_until timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; b jo.bulk_accounts;
begin
  st := jo.bulk_admin();
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  if p_until is null or p_until <= now() then raise exception 'Pilih waktu setelah sekarang.'; end if;
  if p_until > jo.bulk_deadline() then
    raise exception 'Masa pengisian tidak boleh melewati batas pendaftaran (%). Untuk berkas susulan, pakai Perpanjangan berkas.',
      to_char(jo.bulk_deadline() at time zone 'Asia/Jakarta', 'DD-MM-YYYY HH24.MI') || ' WIB';
  end if;
  update jo.bulk_accounts set expires_at = p_until, opened_at = coalesce(opened_at, now()),
         extended_days = coalesce(extended_days, 0) + 1, extended_by = st.id, extended_at = now(), reminded_at = null, updated_at = now()
   where id = b.id returning * into b;
  perform jo.bulk_add_log(b.id, st.name, 'masa_pengisian_diatur', jsonb_build_object('expires_at', p_until));
  perform jo.log(st.id, 'massal_diperpanjang', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'club', b.label, 'until', p_until));
  return jo.bulk_console_row(b);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_settings(p_id uuid, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; b jo.bulk_accounts; v jsonb := '{}'::jsonb; n integer;
begin
  st := jo.bulk_admin();
  select * into b from jo.bulk_accounts where id = p_id for update;
  if b.id is null then raise exception 'Data tidak ditemukan.'; end if;
  n := nullif(p->>'min', '')::integer;
  if n is not null then if n < 1 or n > 250 then raise exception 'Minimal atlet batch pertama 1 sampai 250.'; end if; v := v || jsonb_build_object('min', n); end if;
  n := nullif(p->>'max', '')::integer;
  if n is not null then
    if n < 1 or n > 250 then raise exception 'Maksimal baris 1 sampai 250.'; end if;
    if n < (select coalesce(max(row_no), 0) from jo.bulk_rows where bulk_id = b.id) then
      raise exception 'Lembar sudah memakai baris sampai %. Batas tidak boleh lebih kecil.', (select max(row_no) from jo.bulk_rows where bulk_id = b.id);
    end if;
    v := v || jsonb_build_object('max', n);
  end if;
  n := nullif(p->>'pay_hours', '')::integer;
  if n is not null then if n < 1 or n > 336 then raise exception 'Batas bayar 1 sampai 336 jam.'; end if; v := v || jsonb_build_object('pay_hours', n); end if;
  if coalesce((v->>'min')::integer, 0) > coalesce((v->>'max')::integer, 250) then raise exception 'Minimal tidak boleh lebih besar dari maksimal.'; end if;
  update jo.bulk_accounts set settings = v, updated_at = now() where id = b.id returning * into b;
  perform jo.bulk_add_log(b.id, st.name, 'pengaturan_kode', v);
  perform jo.log(st.id, 'massal_pengaturan', 'bulk', b.id::text, jsonb_build_object('code', jo.bulk_code_label(b), 'settings', v));
  return jo.bulk_console_row(b);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_bulk_verify(p_payment bigint, p_ok boolean, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_photos(p_ids uuid[])
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; g text;
begin
  st := jo.require_judging();
  if jo.mode_of(st) <> 'real' then return '{}'::jsonb; end if;
  if coalesce(array_length(p_ids, 1), 0) > 60 then raise exception 'Terlalu banyak foto sekaligus.'; end if;
  select disc_group into g from jo.staff_sessions where uid = auth.uid();
  return (select coalesce(jsonb_object_agg(a.id, a.photo_thumb), '{}'::jsonb) from jo.athletes a
           where a.id = any(p_ids) and a.photo_thumb is not null
             and exists (select 1 from jo.entry_athletes ea join jo.entries e on e.id = ea.entry_id join jo.categories c on c.id = e.category_id
                          where ea.athlete_id = a.id and c.discipline = any(jo.group_discs(g))
                            and (st.discipline is null or c.discipline = st.discipline)));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_juri_sim(p_on boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare ss jo.staff_sessions; x jo.staff; v_live boolean := false; v_lock timestamptz := '2026-12-12 00:00:00+07';
begin
  select * into ss from jo.staff_sessions where uid = auth.uid() and expires_at > now();
  if ss.uid is null or coalesce(ss.console,'') <> 'juri' then
    raise exception 'Sesi konsol juri berakhir. Masuk lagi dengan kode akses.' using hint = 'ERR_SESSION', errcode = '28000';
  end if;
  select * into x from jo.staff where id = ss.staff_id and active;
  if x.id is null then raise exception 'Kode akses tidak aktif.' using hint = 'ERR_SESSION', errcode = '28000'; end if;
  if coalesce(p_on, false) then perform jo.sim_guard(); end if;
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_match_mutation(p_mutation bigint, p_submission uuid, p_status text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_partner_leads()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','bendahara']);
  return jsonb_build_object(
    'can_edit', true,
    'can_delete', st.role in ('owner','superadmin'),
    'counts', (select coalesce(jsonb_object_agg(status, n), '{}'::jsonb) from (select status, count(*) n from jo.partner_leads group by status) x),
    'items', (select coalesce(jsonb_agg(to_jsonb(l) || jsonb_build_object('updated_by_name', (select name from jo.staff where id = l.updated_by))
               order by l.created_at desc), '[]'::jsonb) from jo.partner_leads l));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_roster_get(p_session integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_team_delete(p_team uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
  if s.bulk_batch_id is not null then
    update jo.bulk_rows r set data = r.data || jsonb_build_object('team_name', '', 'team_level', null), updated_at = now(), updated_by = 'Panitia (tim dihapus)'
     where r.batch_id = s.bulk_batch_id
       and r.id in (select br.id from jo.bulk_rows br join jo.team_members m on true join jo.athletes a on a.id = m.athlete_id
                     where m.team_id = t.id and br.batch_id = s.bulk_batch_id
                       and lower(trim(br.data->>'full_name')) = lower(trim(a.full_name)));
  end if;
  delete from jo.team_members where team_id = t.id;
  delete from jo.teams where id = t.id;
  update jo.submissions set team_amount = greatest(team_amount - v_fee, 0) where id = s.id;
  perform jo.recalc_bill(s.id);
  if s.bulk_batch_id is not null then perform jo.bulk_batch_recalc(s.bulk_batch_id); end if;
  perform jo.log(st.id, 'tim_dihapus', 'submission', s.id::text,
    jsonb_build_object('code', s.code, 'team', t.name, 'level', t.level, 'members', v_members, 'fee', v_fee, 'reason', v_reason, 'old_total', s.total_amount));
  return public.console_submission(s.id);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_verify_doc(p_athlete uuid, p_valid boolean, p_note text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.jo_live_photo(p_name text)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select exists (
    select 1 from jo.athletes a
      join jo.entry_athletes ea on ea.athlete_id = a.id
      join jo.entries en on en.id = ea.entry_id
      join jo.live_stream_cats() x on x.category_id = en.category_id
      join jo.jscores j on j.entry_id = en.id and j.mode = x.mode and j.status in ('submitted','verified') and not j.practice
     where a.photo_path = p_name)
$function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_cancel_batch(p_code text, p_person text, p_batch uuid, p_mode text, p_reason text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare b jo.bulk_accounts;
begin
  b := jo.bulk_auth(p_code, p_person, true);
  return jo.bulk_cancel(b, p_batch, p_mode, jo.bulk_person_name(b, p_person), null, p_reason);
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_sheet(p_code text, p_person text, p_since timestamp with time zone DEFAULT NULL::timestamp with time zone)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_partner_lead(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare v_phone text; v_id uuid;
begin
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_special_list(p_mode text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  if p_mode not in ('pulih', 'susulan') or (jo.pulih_staff()).id is null then
    return jsonb_build_object('staff', false, 'items', '[]'::jsonb);
  end if;
  return jsonb_build_object('staff', true, 'items', (select coalesce(jsonb_agg(jsonb_build_object(
      'id', b.id, 'label', b.label, 'code_label', jo.bulk_code_label(b), 'status', b.status,
      'rows', (select count(*) from jo.bulk_rows r where r.bulk_id = b.id),
      'sent', (select count(*) from jo.bulk_rows r where r.bulk_id = b.id and r.batch_id is not null),
      'sources', coalesce(b.settings->'sources', '[]'::jsonb), 'until', b.expires_at) order by b.seq), '[]'::jsonb)
    from jo.bulk_accounts b where jo.bulk_mode(b) = p_mode and b.status = 'aktif'));
end $function$
;

CREATE OR REPLACE FUNCTION public.resend_link_verified(p_code text, p_email text, p_uid uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
begin
  perform jo.assume_uid(p_uid);
  return public.public_resend_link(p_code, p_email);
end $function$
;

CREATE OR REPLACE FUNCTION jo.apparatus_score(p_entry uuid, p_app text)
 RETURNS numeric
 LANGUAGE plpgsql
 STABLE
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.athletes_open()
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case coalesce(jo.setting_text('athletes_directory'), 'auto')
    when 'on' then true
    when 'off' then false
    else now() >= coalesce(nullif(jo.setting_text('athletes_release_at'), '')::timestamptz,
                           timestamptz '2026-12-12 00:00:00+07')
  end
$function$
;

CREATE OR REPLACE FUNCTION jo.bulk_portal_link()
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$ select jo.site_url() || 'massal.html' $function$
;

CREATE OR REPLACE FUNCTION jo.bulk_withdraw(b jo.bulk_accounts, p_row integer, p_person text, p_staff uuid, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION jo.chat_can(st jo.staff, p_room text)
 RETURNS boolean
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select case
    when p_room = 'all' then true
    when p_room like 'disc:%' then exists (select 1 from jo.disciplines d where d.code = substr(p_room, 6))
                                   and (st.discipline is null or st.discipline = substr(p_room, 6))
    when p_room like 'dm:%' then st.id::text in (split_part(p_room, ':', 2), split_part(p_room, ':', 3))
    else false end
$function$
;

CREATE OR REPLACE FUNCTION jo.disc_group_of(p_disc text)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
 SET search_path TO ''
AS $function$
  select case when p_disc in ('MAG','WAG') then 'ART' else p_disc end
$function$
;

CREATE OR REPLACE FUNCTION jo.email_aic_links(p_sub uuid, p_lang text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION jo.entry_name_mode(p_entry uuid, p_mode text)
 RETURNS text
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select string_agg(a.full_name || case when p_mode = 'dummy' then ' – DUMMY TEST' else '' end, ' & ' order by a.sort, a.full_name)
    from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id where ea.entry_id = p_entry
$function$
;

CREATE OR REPLACE FUNCTION jo.entry_total(p_entry uuid)
 RETURNS numeric
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select round(sum(jo.apparatus_score(e.id, a)), 3)
    from jo.entries e join jo.categories c on c.id = e.category_id
    cross join lateral unnest(c.apparatus) a
   where e.id = p_entry
$function$
;

CREATE OR REPLACE FUNCTION jo.live_now_sessions()
 RETURNS integer[]
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  with loc as (select (now() at time zone 'Asia/Jakarta') as t),
  s as (select x.id, x.discipline, x.day + x.start_time as st,
               x.day + coalesce(x.end_time, x.start_time + interval '2 hours') as en
          from jo.sessions x, loc where x.day = loc.t::date),
  act as (select s.id, s.discipline from s, loc where s.st - interval '15 minutes' <= loc.t and loc.t < s.en),
  lastd as (select distinct on (s.discipline) s.id from s, loc
             where s.st <= loc.t and s.en > loc.t - interval '2 hours' and s.discipline not in (select discipline from act)
             order by s.discipline, s.en desc)
  select coalesce(array(select id from act union select id from lastd), '{}')
$function$
;

CREATE OR REPLACE FUNCTION jo.setting(k text)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
  select value from jo.settings where key = k
$function$
;

CREATE OR REPLACE FUNCTION jo.snap_put(p_table text, p_rows jsonb)
 RETURNS void
 LANGUAGE plpgsql
 SET search_path TO ''
AS $function$
begin
  if p_rows is null or jsonb_typeof(p_rows) <> 'array' or jsonb_array_length(p_rows) = 0 then return; end if;
  execute format('insert into %s select * from jsonb_populate_recordset(null::%s, $1)', p_table, p_table) using p_rows;
end $function$
;

CREATE OR REPLACE FUNCTION jo.staff_window(st jo.staff)
 RETURNS jsonb
 LANGUAGE sql
 STABLE
 SET search_path TO ''
AS $function$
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
$function$
;

CREATE OR REPLACE FUNCTION public.console_category_entries(p_category integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff; c jo.categories;
begin
  st := jo.require_staff(array['owner','superadmin','admin']);
  select * into c from jo.categories where id = p_category;
  if c.id is null then raise exception 'Kategori tidak ditemukan.'; end if;
  perform jo.check_discipline(st, c.discipline);
  return (select coalesce(jsonb_agg(jsonb_build_object(
      'id', e.id, 'status', e.status, 'team_only', e.team_only,
      'submission_id', s.id, 'code', s.code, 'sub_status', s.status,
      'club', coalesce(k.name, 'Perorangan'),
      'scored', exists (select 1 from jo.scores sc where sc.entry_id = e.id),
      'athletes', (select coalesce(jsonb_agg(jsonb_build_object('id', a.id, 'name', a.full_name, 'gender', a.gender,
                     'birth_date', a.birth_date, 'no', a.athlete_no) order by a.full_name), '[]'::jsonb)
                     from jo.entry_athletes ea join jo.athletes a on a.id = ea.athlete_id where ea.entry_id = e.id)
    ) order by coalesce(k.name, 'Perorangan'), s.code), '[]'::jsonb)
    from jo.entries e join jo.submissions s on s.id = e.submission_id left join jo.clubs k on k.id = s.club_id
   where e.category_id = c.id and s.status <> 'dibatalkan' and e.status <> 'dibatalkan');
end $function$
;

CREATE OR REPLACE FUNCTION public.console_chat_send(p_room text, p_body text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_j_dns(p_entry uuid, p_dns boolean)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_jury_approve(p_id uuid, p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_live_screen_save(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_logout()
 RETURNS jsonb
 LANGUAGE sql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
  delete from jo.staff_sessions where uid = auth.uid();
  select jsonb_build_object('ok', true);
$function$
;

CREATE OR REPLACE FUNCTION public.console_medal_table(p_priangan boolean, p_published_only boolean DEFAULT true)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin','td','pemantau']);
  return jo.medal_table(coalesce(p_priangan,false), coalesce(p_published_only,true));
end $function$
;

CREATE OR REPLACE FUNCTION public.console_nominative(p_discipline text, p_club uuid DEFAULT NULL::uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_save_session(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_sessions(p_discipline text)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare st jo.staff;
begin
  st := jo.require_staff(array['owner','superadmin','admin','juri','td','pemantau']);
  perform jo.check_discipline(st, p_discipline);
  return (select coalesce(jsonb_agg(to_jsonb(x) order by x.sort, x.day, x.start_time), '[]'::jsonb)
            from jo.sessions x where x.discipline = p_discipline);
end $function$
;

CREATE OR REPLACE FUNCTION public.console_set_entry_status(p_entry uuid, p_status text, p_reason text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_staff_new_code(p_id uuid)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.console_unread()
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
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
end $function$
;

CREATE OR REPLACE FUNCTION public.public_bulk_files(p_code text, p_person text, p_rows jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare b jo.bulk_accounts; v_name text; x jsonb; r jo.bulk_rows; v_n integer := 0; v_rows jsonb := '[]'::jsonb;
begin
  b := jo.bulk_auth(p_code, p_person, false);
  v_name := jo.bulk_person_name(b, p_person);
  if not jo.bulk_files_open(b) then
    raise exception 'Masa unggah berkas sudah berakhir. Hubungi Inda untuk perpanjangan berkas.' using hint = 'ERR_BULK_FILES_CLOSED';
  end if;
  if jsonb_typeof(p_rows) <> 'array' or jsonb_array_length(p_rows) > 260 then
    raise exception 'Data tidak valid.' using hint = 'ERR_BULK_DATA';
  end if;
  for x in select * from jsonb_array_elements(p_rows) loop
    select * into r from jo.bulk_rows where bulk_id = b.id and row_no = (x->>'row_no')::integer for update;
    if r.id is null or r.batch_id is null then
      raise exception 'Baris % belum dikirim; simpan lewat lembar biasa.', x->>'row_no' using hint = 'ERR_BULK_ROWS';
    end if;
    if jo.bulk_apply_files(b, r, x->'docs', x->>'photo_thumb', v_name, null, auth.uid()) > 0 then
      v_n := v_n + 1; v_rows := v_rows || to_jsonb(r.row_no);
    end if;
  end loop;
  if v_n > 0 then
    perform jo.bulk_add_log(b.id, v_name, 'berkas_susulan', jsonb_build_object('rows', v_rows));
    update jo.bulk_accounts set updated_at = now() where id = b.id;
  end if;
  return jsonb_build_object('ok', true, 'saved', v_rows, 'at', now(), 'by', v_name);
end $function$
;

CREATE OR REPLACE FUNCTION public.public_check_eligibility(p jsonb)
 RETURNS jsonb
 LANGUAGE plpgsql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
declare b date; g text := p->>'gender'; nat text := coalesce(nullif(p->>'nationality',''), 'WNI');
  prov text := nullif(trim(coalesce(p->>'province','')), ''); v_club jo.clubs; cprov text; st jo.staff; v_staff boolean;
  v_pri text;
begin
  if coalesce(p->>'birth_date','') !~ '^\d{4}-\d{2}-\d{2}$' then raise exception 'Isi tanggal lahir.' using hint = 'ERR_ATHLETE_BIRTH'; end if;
  b := (p->>'birth_date')::date;
  if b < date '1950-01-01' or b > current_date then raise exception 'Tanggal lahir tidak valid.' using hint = 'ERR_ATHLETE_BIRTH'; end if;
  if coalesce(g,'') not in ('M','F') then raise exception 'Pilih jenis kelamin.' using hint = 'ERR_ATHLETE_GENDER'; end if;
  if nat not in ('WNI','WNA') then nat := 'WNI'; end if;
  if nullif(p->>'club_id','') is not null then
    select * into v_club from jo.clubs where id = (p->>'club_id')::uuid;
    if v_club.merged_into is not null then select * into v_club from jo.clubs where id = v_club.merged_into; end if;
    cprov := coalesce(v_club.province, '');
  elsif p ? 'club_province' then
    cprov := coalesce(p->>'club_province', '');
  end if;
  select * into st from jo.current_staff();
  v_staff := st.id is not null;
  if not v_staff then raise exception 'Cek kelayakan hanya untuk panitia.' using hint = 'ERR_SESSION'; end if;
  v_pri := jo.priangan_reason(nat, case when nat = 'WNI' then prov end, cprov);

  return jsonb_build_object(
    'age', jo.comp_age(b),
    'year', coalesce(jo.setting_int('event_year'), 2026),
    'minor', jo.is_minor(b),
    'guardian_age', coalesce(jo.rule_int('guardian_age'), 18),
    'priangan_reason', v_pri,
    'priangan_desc', jo.priangan_desc(),
    'club', case when v_club.id is not null then jsonb_build_object('id', v_club.id, 'name', v_club.name, 'province', v_club.province) end,
    'registration_open', jo.reg_is_open() and now() <= coalesce((jo.setting_text('registration_deadline'))::timestamptz, now()),
    'disciplines', (select coalesce(jsonb_agg(jsonb_build_object(
        'code', d.code, 'name_id', d.name_id, 'name_en', d.name_en, 'open', d.registration_open,
        'categories', (select coalesce(jsonb_agg(x.j order by x.sort, x.id), '[]'::jsonb) from (
            select c.sort, c.id, jsonb_build_object(
              'id', c.id, 'code', c.code, 'name_id', c.name_id, 'name_en', c.name_en, 'level', c.level, 'division', c.division,
              'age_label', c.age_label, 'gender', c.gender, 'entry_type', c.entry_type, 'fee', c.fee, 'active', c.active,
              'jabar_only', c.jabar_only, 'birth_year_min', c.birth_year_min, 'birth_year_max', c.birth_year_max,
              'max_per_club', c.max_per_club, 'quota_left', q.left_n,
              'reason', coalesce(
                  case when not c.active then 'Kategori nonaktif (tidak tampil di formulir)' end,
                  jo.category_mismatch(c, g, b),
                  case when c.jabar_only and v_pri is not null then initcap(left(v_pri, 1)) || substr(v_pri, 2) end,
                  case when q.left_n is not null and q.left_n <= 0 then 'Kuota klub ini untuk kategori ini sudah penuh (' || c.max_per_club || ' peserta)' end),
              'note', case when c.entry_type = 'pair' and c.gender = 'X' then 'Pasangan campuran: satu putra dan satu putri' end) as j
            from jo.categories c
            left join lateral (
              select c.max_per_club - (select count(*) from jo.entries en join jo.submissions s on s.id = en.submission_id
                                        where en.category_id = c.id and en.status = 'aktif' and s.status <> 'dibatalkan'
                                          and s.club_id = v_club.id) as left_n
               where v_club.id is not null and c.max_per_club is not null) q on true
            where c.discipline = d.code and (c.active or v_staff)) x)
      ) order by d.sort), '[]'::jsonb) from jo.disciplines d));
end $function$
;

CREATE OR REPLACE FUNCTION public.turnstile_enabled()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO ''
AS $function$
  select coalesce(jo.setting_bool('turnstile_enabled'), true)
$function$
;

-- ====================================================================
-- Nilai bawaan kolom
-- ====================================================================
alter table jo.athlete_file_log alter column id set default nextval('jo.athlete_file_log_id_seq'::regclass);
alter table jo.athlete_file_log alter column at set default now();
alter table jo.athletes alter column id set default gen_random_uuid();
alter table jo.athletes alter column nationality set default 'WNI'::text;
alter table jo.athletes alter column country set default 'Indonesia'::text;
alter table jo.athletes alter column doc_status set default 'menunggu'::text;
alter table jo.athletes alter column sort set default 0;
alter table jo.athletes alter column created_at set default now();
alter table jo.athletes alter column aic_update_pending set default false;
alter table jo.audit alter column id set default nextval('jo.audit_id_seq'::regclass);
alter table jo.audit alter column at set default now();
alter table jo.audit alter column detail set default '{}'::jsonb;
alter table jo.bulk_accounts alter column id set default gen_random_uuid();
alter table jo.bulk_accounts alter column status set default 'aktif'::text;
alter table jo.bulk_accounts alter column created_at set default now();
alter table jo.bulk_accounts alter column collaborators set default '[]'::jsonb;
alter table jo.bulk_accounts alter column updated_at set default now();
alter table jo.bulk_accounts alter column settings set default '{}'::jsonb;
alter table jo.bulk_actions alter column id set default nextval('jo.bulk_actions_id_seq'::regclass);
alter table jo.bulk_actions alter column row_nos set default '{}'::integer[];
alter table jo.bulk_actions alter column amount set default 0;
alter table jo.bulk_actions alter column refund set default 0;
alter table jo.bulk_actions alter column created_at set default now();
alter table jo.bulk_batches alter column id set default gen_random_uuid();
alter table jo.bulk_batches alter column athletes set default 0;
alter table jo.bulk_batches alter column total set default 0;
alter table jo.bulk_batches alter column split set default '{}'::jsonb;
alter table jo.bulk_batches alter column status set default 'menunggu'::text;
alter table jo.bulk_batches alter column created_at set default now();
alter table jo.bulk_batches alter column refund_due set default 0;
alter table jo.bulk_log alter column id set default nextval('jo.bulk_log_id_seq'::regclass);
alter table jo.bulk_log alter column at set default now();
alter table jo.bulk_log alter column detail set default '{}'::jsonb;
alter table jo.bulk_payments alter column id set default nextval('jo.bulk_payments_id_seq'::regclass);
alter table jo.bulk_payments alter column uploaded_at set default now();
alter table jo.bulk_payments alter column status set default 'menunggu'::text;
alter table jo.bulk_rows alter column id set default gen_random_uuid();
alter table jo.bulk_rows alter column data set default '{}'::jsonb;
alter table jo.bulk_rows alter column updated_at set default now();
alter table jo.categories alter column id set default nextval('jo.categories_id_seq'::regclass);
alter table jo.categories alter column entry_type set default 'individual'::text;
alter table jo.categories alter column apparatus set default '{}'::text[];
alter table jo.categories alter column allow_priangan set default false;
alter table jo.categories alter column medal_rule set default '{"type": "rank", "places": 3}'::jsonb;
alter table jo.categories alter column exhibition set default false;
alter table jo.categories alter column active set default true;
alter table jo.categories alter column sort set default 0;
alter table jo.categories alter column scores_locked set default false;
alter table jo.categories alter column results_published set default false;
alter table jo.categories alter column startlist_published set default false;
alter table jo.categories alter column jabar_only set default false;
alter table jo.chat_messages alter column id set default nextval('jo.chat_messages_id_seq'::regclass);
alter table jo.chat_messages alter column created_at set default now();
alter table jo.chat_reads alter column last_id set default 0;
alter table jo.clubs alter column id set default gen_random_uuid();
alter table jo.clubs alter column kind set default 'klub'::text;
alter table jo.clubs alter column country set default 'Indonesia'::text;
alter table jo.clubs alter column verified set default false;
alter table jo.clubs alter column created_at set default now();
alter table jo.disciplines alter column apparatus set default '[]'::jsonb;
alter table jo.disciplines alter column components set default '[]'::jsonb;
alter table jo.disciplines alter column registration_open set default true;
alter table jo.disciplines alter column sort set default 0;
alter table jo.entries alter column id set default gen_random_uuid();
alter table jo.entries alter column priangan_requested set default false;
alter table jo.entries alter column priangan_fee set default 0;
alter table jo.entries alter column priangan_status set default 'tidak'::text;
alter table jo.entries alter column status set default 'aktif'::text;
alter table jo.entries alter column created_at set default now();
alter table jo.entries alter column team_only set default false;
alter table jo.entries alter column music_status set default 'tidak_perlu'::text;
alter table jo.entries alter column music_changes set default 0;
alter table jo.entries alter column music set default '{}'::jsonb;
alter table jo.entries alter column in_startlist set default false;
alter table jo.faq_categories alter column sort set default 0;
alter table jo.faq_categories alter column active set default true;
alter table jo.faq_items alter column id set default gen_random_uuid();
alter table jo.faq_items alter column sort set default 0;
alter table jo.faq_items alter column status set default 'draf'::text;
alter table jo.faq_items alter column created_at set default now();
alter table jo.faq_items alter column updated_at set default now();
alter table jo.issue_comments alter column id set default nextval('jo.issue_comments_id_seq'::regclass);
alter table jo.issue_comments alter column created_at set default now();
alter table jo.issue_reads alter column seen_at set default now();
alter table jo.issues alter column id set default nextval('jo.issues_id_seq'::regclass);
alter table jo.issues alter column created_at set default now();
alter table jo.issues alter column updated_at set default now();
alter table jo.issues alter column status set default 'baru'::text;
alter table jo.jathletes_cache alter column at set default now();
alter table jo.jscore_log alter column id set default nextval('jo.jscore_log_id_seq'::regclass);
alter table jo.jscore_log alter column at set default now();
alter table jo.jscore_log alter column practice set default false;
alter table jo.jscores alter column id set default nextval('jo.jscores_id_seq'::regclass);
alter table jo.jscores alter column mode set default 'real'::text;
alter table jo.jscores alter column slots set default '{}'::jsonb;
alter table jo.jscores alter column status set default 'draft'::text;
alter table jo.jscores alter column updated_at set default now();
alter table jo.jscores alter column flags set default '[]'::jsonb;
alter table jo.jscores alter column practice set default false;
alter table jo.judge_panels alter column id set default nextval('jo.judge_panels_id_seq'::regclass);
alter table jo.judge_panels alter column e_mode set default 'score'::text;
alter table jo.judge_panels alter column e_base set default 10;
alter table jo.judge_panels alter column updated_at set default now();
alter table jo.judge_panels alter column runs set default 1;
alter table jo.judge_panels alter column sheet set default 'standar'::text;
alter table jo.judge_roster alter column id set default nextval('jo.judge_roster_id_seq'::regclass);
alter table jo.judge_roster alter column apparatus set default '*'::text;
alter table jo.judge_roster alter column sort set default 0;
alter table jo.judge_roster alter column updated_at set default now();
alter table jo.jury_applications alter column id set default gen_random_uuid();
alter table jo.jury_applications alter column created_at set default now();
alter table jo.jury_applications alter column source set default 'publik'::text;
alter table jo.jury_applications alter column brevet set default '{}'::jsonb;
alter table jo.jury_applications alter column availability set default '{}'::date[];
alter table jo.jury_applications alter column status set default 'baru'::text;
alter table jo.live_screens alter column id set default nextval('jo.live_screens_id_seq'::regclass);
alter table jo.live_screens alter column mode set default 'real'::text;
alter table jo.live_screens alter column view set default 'aa'::text;
alter table jo.live_screens alter column layout set default 1;
alter table jo.live_screens alter column first_n set default 6;
alter table jo.live_screens alter column next_n set default 10;
alter table jo.live_screens alter column page_secs set default 8;
alter table jo.live_screens alter column active set default false;
alter table jo.live_screens alter column sort set default 0;
alter table jo.live_screens alter column vkey set default jo.rand_code(10);
alter table jo.live_screens alter column updated_at set default now();
alter table jo.live_ver alter column id set default 1;
alter table jo.live_ver alter column v set default 0;
alter table jo.live_ver alter column at set default now();
alter table jo.live_viewers alter column first_at set default now();
alter table jo.live_viewers alter column last_seen set default now();
alter table jo.login_attempts alter column id set default nextval('jo.login_attempts_id_seq'::regclass);
alter table jo.login_attempts alter column at set default now();
alter table jo.music_log alter column id set default nextval('jo.music_log_id_seq'::regclass);
alter table jo.music_log alter column at set default now();
alter table jo.mutations alter column id set default nextval('jo.mutations_id_seq'::regclass);
alter table jo.mutations alter column imported_at set default now();
alter table jo.mutations alter column match_status set default 'belum'::text;
alter table jo.outbox alter column id set default nextval('jo.outbox_id_seq'::regclass);
alter table jo.outbox alter column created_at set default now();
alter table jo.outbox alter column status set default 'pending'::text;
alter table jo.outbox alter column attempts set default 0;
alter table jo.partner_leads alter column id set default gen_random_uuid();
alter table jo.partner_leads alter column lang set default 'id'::text;
alter table jo.partner_leads alter column status set default 'baru'::text;
alter table jo.partner_leads alter column created_at set default now();
alter table jo.partner_leads alter column updated_at set default now();
alter table jo.pm_divisions alter column id set default gen_random_uuid();
alter table jo.pm_divisions alter column tier set default 'divisi'::text;
alter table jo.pm_divisions alter column sort set default 0;
alter table jo.pm_divisions alter column updated_at set default now();
alter table jo.pm_income_items alter column id set default gen_random_uuid();
alter table jo.pm_income_items alter column sort set default 0;
alter table jo.pm_income_items alter column vol set default 0;
alter table jo.pm_income_items alter column rate set default 0;
alter table jo.pm_income_items alter column updated_at set default now();
alter table jo.pm_members alter column id set default gen_random_uuid();
alter table jo.pm_members alter column sort set default 0;
alter table jo.pm_members alter column updated_at set default now();
alter table jo.pm_rab_items alter column id set default gen_random_uuid();
alter table jo.pm_rab_items alter column sort set default 0;
alter table jo.pm_rab_items alter column vol set default 0;
alter table jo.pm_rab_items alter column pct_replaced set default 0;
alter table jo.pm_rab_items alter column updated_at set default now();
alter table jo.pm_rab_items alter column vol_days set default false;
alter table jo.pm_rab_items alter column freq_days set default false;
alter table jo.pm_rab_items alter column counted set default true;
alter table jo.pm_rab_params alter column id set default 1;
alter table jo.pm_rab_params alter column increase set default 0.2;
alter table jo.pm_rab_params alter column days_2025 set default 6;
alter table jo.pm_rab_params alter column days_2026 set default 9;
alter table jo.pm_rab_params alter column updated_at set default now();
alter table jo.pm_rab_params alter column event_days set default 10;
alter table jo.pm_rab_sections alter column fixed_price set default false;
alter table jo.pm_rab_sections alter column sort set default 0;
alter table jo.pm_rab_sections alter column hidden set default false;
alter table jo.pm_rab_sections alter column is_note set default false;
alter table jo.pm_tasks alter column id set default gen_random_uuid();
alter table jo.pm_tasks alter column predecessors set default '{}'::integer[];
alter table jo.pm_tasks alter column critical set default false;
alter table jo.pm_tasks alter column status set default 'Belum mulai'::text;
alter table jo.pm_tasks alter column percent set default 0;
alter table jo.pm_tasks alter column sort set default 0;
alter table jo.pm_tasks alter column updated_at set default now();
alter table jo.rate_events alter column id set default nextval('jo.rate_events_id_seq'::regclass);
alter table jo.rate_events alter column at set default now();
alter table jo.rg_music alter column status set default 'pending'::text;
alter table jo.rg_music alter column source set default 'drive'::text;
alter table jo.rg_music alter column flagged set default false;
alter table jo.rg_music alter column attempts set default 0;
alter table jo.rg_music alter column updated_at set default now();
alter table jo.rg_music_log alter column id set default nextval('jo.rg_music_log_id_seq'::regclass);
alter table jo.rg_music_log alter column at set default now();
alter table jo.score_log alter column id set default nextval('jo.score_log_id_seq'::regclass);
alter table jo.score_log alter column at set default now();
alter table jo.scores alter column id set default nextval('jo.scores_id_seq'::regclass);
alter table jo.scores alter column created_at set default now();
alter table jo.scores alter column updated_at set default now();
alter table jo.sessions alter column id set default nextval('jo.sessions_id_seq'::regclass);
alter table jo.sessions alter column sort set default 0;
alter table jo.settings alter column updated_at set default now();
alter table jo.staff alter column id set default gen_random_uuid();
alter table jo.staff alter column active set default true;
alter table jo.staff alter column created_at set default now();
alter table jo.staff alter column is_dummy set default false;
alter table jo.staff_sessions alter column created_at set default now();
alter table jo.staff_sessions alter column sim set default false;
alter table jo.submissions alter column id set default gen_random_uuid();
alter table jo.submissions alter column payment_method set default 'qris'::text;
alter table jo.submissions alter column base_amount set default 0;
alter table jo.submissions alter column priangan_amount set default 0;
alter table jo.submissions alter column unique_code set default 0;
alter table jo.submissions alter column total_amount set default 0;
alter table jo.submissions alter column status set default 'menunggu_pembayaran'::text;
alter table jo.submissions alter column consents set default '{}'::jsonb;
alter table jo.submissions alter column lang set default 'id'::text;
alter table jo.submissions alter column created_at set default now();
alter table jo.submissions alter column updated_at set default now();
alter table jo.submissions alter column team_amount set default 0;
alter table jo.team_levels alter column published set default false;
alter table jo.team_members alter column team_only set default false;
alter table jo.team_members alter column sort set default 0;
alter table jo.teams alter column id set default gen_random_uuid();
alter table jo.teams alter column created_at set default now();
alter table jo.wa_outbox alter column id set default nextval('jo.wa_outbox_id_seq'::regclass);
alter table jo.wa_outbox alter column created_at set default now();
alter table jo.wa_outbox alter column kind set default 'digest'::text;
alter table jo.wa_outbox alter column status set default 'pending'::text;
alter table jo.wa_outbox alter column attempts set default 0;
alter table jo.wa_recipients alter column id set default gen_random_uuid();
alter table jo.wa_recipients alter column active set default true;
alter table jo.wa_recipients alter column created_at set default now();
alter table jo.wa_recipients alter column updated_at set default now();

-- ====================================================================
-- Kepemilikan urutan nomor
-- ====================================================================
alter sequence jo.athlete_file_log_id_seq owned by jo.athlete_file_log.id;
alter sequence jo.bulk_payments_id_seq owned by jo.bulk_payments.id;
alter sequence jo.bulk_log_id_seq owned by jo.bulk_log.id;
alter sequence jo.categories_id_seq owned by jo.categories.id;
alter sequence jo.audit_id_seq owned by jo.audit.id;
alter sequence jo.rg_music_log_id_seq owned by jo.rg_music_log.id;
alter sequence jo.issues_id_seq owned by jo.issues.id;
alter sequence jo.issue_comments_id_seq owned by jo.issue_comments.id;
alter sequence jo.login_attempts_id_seq owned by jo.login_attempts.id;
alter sequence jo.rate_events_id_seq owned by jo.rate_events.id;
alter sequence jo.jscore_log_id_seq owned by jo.jscore_log.id;
alter sequence jo.chat_messages_id_seq owned by jo.chat_messages.id;
alter sequence jo.sessions_id_seq owned by jo.sessions.id;
alter sequence jo.scores_id_seq owned by jo.scores.id;
alter sequence jo.score_log_id_seq owned by jo.score_log.id;
alter sequence jo.mutations_id_seq owned by jo.mutations.id;
alter sequence jo.music_log_id_seq owned by jo.music_log.id;
alter sequence jo.outbox_id_seq owned by jo.outbox.id;
alter sequence jo.wa_outbox_id_seq owned by jo.wa_outbox.id;
alter sequence jo.jscores_id_seq owned by jo.jscores.id;
alter sequence jo.bulk_actions_id_seq owned by jo.bulk_actions.id;
alter sequence jo.live_screens_id_seq owned by jo.live_screens.id;
alter sequence jo.judge_roster_id_seq owned by jo.judge_roster.id;
alter sequence jo.judge_panels_id_seq owned by jo.judge_panels.id;

-- ====================================================================
-- Kunci dan batasan
-- ====================================================================
alter table jo.athlete_file_log add constraint athlete_file_log_pkey PRIMARY KEY (id);
alter table jo.athletes add constraint athletes_pkey PRIMARY KEY (id);
alter table jo.audit add constraint audit_pkey PRIMARY KEY (id);
alter table jo.bulk_accounts add constraint bulk_accounts_pkey PRIMARY KEY (id);
alter table jo.bulk_actions add constraint bulk_actions_pkey PRIMARY KEY (id);
alter table jo.bulk_batches add constraint bulk_batches_pkey PRIMARY KEY (id);
alter table jo.bulk_log add constraint bulk_log_pkey PRIMARY KEY (id);
alter table jo.bulk_payments add constraint bulk_payments_pkey PRIMARY KEY (id);
alter table jo.bulk_rows add constraint bulk_rows_pkey PRIMARY KEY (id);
alter table jo.categories add constraint categories_pkey PRIMARY KEY (id);
alter table jo.chat_messages add constraint chat_messages_pkey PRIMARY KEY (id);
alter table jo.chat_reads add constraint chat_reads_pkey PRIMARY KEY (staff_id, room);
alter table jo.clubs add constraint clubs_pkey PRIMARY KEY (id);
alter table jo.disciplines add constraint disciplines_pkey PRIMARY KEY (code);
alter table jo.entries add constraint entries_pkey PRIMARY KEY (id);
alter table jo.entry_athletes add constraint entry_athletes_pkey PRIMARY KEY (entry_id, athlete_id);
alter table jo.faq_categories add constraint faq_categories_pkey PRIMARY KEY (key);
alter table jo.faq_items add constraint faq_items_pkey PRIMARY KEY (id);
alter table jo.issue_comments add constraint issue_comments_pkey PRIMARY KEY (id);
alter table jo.issue_reads add constraint issue_reads_pkey PRIMARY KEY (staff_id, issue_id);
alter table jo.issues add constraint issues_pkey PRIMARY KEY (id);
alter table jo.jathletes_cache add constraint jathletes_cache_pkey PRIMARY KEY (entry_id);
alter table jo.jscore_log add constraint jscore_log_pkey PRIMARY KEY (id);
alter table jo.jscores add constraint jscores_pkey PRIMARY KEY (id);
alter table jo.jsheet_cache add constraint jsheet_cache_pkey PRIMARY KEY (key);
alter table jo.jsheet_dirty add constraint jsheet_dirty_pkey PRIMARY KEY (cat);
alter table jo.judge_panels add constraint judge_panels_pkey PRIMARY KEY (id);
alter table jo.judge_roster add constraint judge_roster_pkey PRIMARY KEY (id);
alter table jo.jury_applications add constraint jury_applications_pkey PRIMARY KEY (id);
alter table jo.live_cache add constraint live_cache_pkey PRIMARY KEY (k);
alter table jo.live_screens add constraint live_screens_pkey PRIMARY KEY (id);
alter table jo.live_ver add constraint live_ver_pkey PRIMARY KEY (id);
alter table jo.live_viewers add constraint live_viewers_pkey PRIMARY KEY (client);
alter table jo.login_attempts add constraint login_attempts_pkey PRIMARY KEY (id);
alter table jo.music_log add constraint music_log_pkey PRIMARY KEY (id);
alter table jo.mutations add constraint mutations_pkey PRIMARY KEY (id);
alter table jo.outbox add constraint outbox_pkey PRIMARY KEY (id);
alter table jo.partner_leads add constraint partner_leads_pkey PRIMARY KEY (id);
alter table jo.pm_divisions add constraint pm_divisions_pkey PRIMARY KEY (id);
alter table jo.pm_income_items add constraint pm_income_items_pkey PRIMARY KEY (id);
alter table jo.pm_members add constraint pm_members_pkey PRIMARY KEY (id);
alter table jo.pm_phases add constraint pm_phases_pkey PRIMARY KEY (no);
alter table jo.pm_rab_items add constraint pm_rab_items_pkey PRIMARY KEY (id);
alter table jo.pm_rab_params add constraint pm_rab_params_pkey PRIMARY KEY (id);
alter table jo.pm_rab_sections add constraint pm_rab_sections_pkey PRIMARY KEY (code);
alter table jo.pm_tasks add constraint pm_tasks_pkey PRIMARY KEY (id);
alter table jo.pub_cache add constraint pub_cache_pkey PRIMARY KEY (key);
alter table jo.rate_events add constraint rate_events_pkey PRIMARY KEY (id);
alter table jo.rg_music add constraint rg_music_pkey PRIMARY KEY (entry_id, apparatus);
alter table jo.rg_music_log add constraint rg_music_log_pkey PRIMARY KEY (id);
alter table jo.rg_sl_import add constraint rg_sl_import_pkey PRIMARY KEY (block, app, no);
alter table jo.score_log add constraint score_log_pkey PRIMARY KEY (id);
alter table jo.scores add constraint scores_pkey PRIMARY KEY (id);
alter table jo.sessions add constraint sessions_pkey PRIMARY KEY (id);
alter table jo.settings add constraint settings_pkey PRIMARY KEY (key);
alter table jo.sim_order add constraint sim_order_pkey PRIMARY KEY (category_id, entry_id);
alter table jo.staff add constraint staff_pkey PRIMARY KEY (id);
alter table jo.staff_sessions add constraint staff_sessions_pkey PRIMARY KEY (uid);
alter table jo.submissions add constraint submissions_pkey PRIMARY KEY (id);
alter table jo.team_levels add constraint team_levels_pkey PRIMARY KEY (discipline, level);
alter table jo.team_members add constraint team_members_pkey PRIMARY KEY (team_id, entry_id);
alter table jo.teams add constraint teams_pkey PRIMARY KEY (id);
alter table jo.wa_outbox add constraint wa_outbox_pkey PRIMARY KEY (id);
alter table jo.wa_recipients add constraint wa_recipients_pkey PRIMARY KEY (id);
alter table jo.athletes add constraint athletes_athlete_no_key UNIQUE (athlete_no);
alter table jo.athletes add constraint athletes_ticket_code_key UNIQUE (ticket_code);
alter table jo.bulk_accounts add constraint bulk_accounts_code_hash_key UNIQUE (code_hash);
alter table jo.bulk_accounts add constraint bulk_accounts_seq_key UNIQUE (seq);
alter table jo.bulk_batches add constraint bulk_batches_bulk_id_no_key UNIQUE (bulk_id, no);
alter table jo.bulk_batches add constraint bulk_batches_code_key UNIQUE (code);
alter table jo.bulk_rows add constraint bulk_rows_bulk_id_row_no_key UNIQUE (bulk_id, row_no);
alter table jo.categories add constraint categories_code_key UNIQUE (code);
alter table jo.entry_athletes add constraint entry_athletes_cert_code_key UNIQUE (cert_code);
alter table jo.faq_items add constraint faq_items_slug_key UNIQUE (slug);
alter table jo.jscores add constraint jscores_mode_entry_id_apparatus_key UNIQUE (mode, entry_id, apparatus);
alter table jo.judge_roster add constraint judge_roster_session_id_apparatus_position_key UNIQUE (session_id, apparatus, "position");
alter table jo.pm_divisions add constraint pm_divisions_name_key UNIQUE (name);
alter table jo.scores add constraint scores_entry_id_apparatus_component_staff_id_key UNIQUE (entry_id, apparatus, component, staff_id);
alter table jo.staff add constraint staff_code_hash_key UNIQUE (code_hash);
alter table jo.submissions add constraint submissions_code_key UNIQUE (code);
alter table jo.team_members add constraint team_members_cert_code_key UNIQUE (cert_code);
alter table jo.athlete_file_log add constraint athlete_file_log_action_check CHECK ((action = ANY (ARRAY['ganti'::text, 'tambah'::text, 'hapus'::text])));
alter table jo.athlete_file_log add constraint athlete_file_log_slot_check CHECK ((slot = ANY (ARRAY['akte'::text, 'ktp'::text, 'ijazah'::text, 'passport'::text, 'bpjs'::text, 'photo'::text])));
alter table jo.athletes add constraint athletes_doc_status_check CHECK ((doc_status = ANY (ARRAY['menunggu'::text, 'valid'::text, 'tidak_valid'::text])));
alter table jo.athletes add constraint athletes_gender_check CHECK ((gender = ANY (ARRAY['M'::text, 'F'::text])));
alter table jo.athletes add constraint athletes_nationality_check CHECK ((nationality = ANY (ARRAY['WNI'::text, 'WNA'::text])));
alter table jo.bulk_accounts add constraint bulk_accounts_status_check CHECK ((status = ANY (ARRAY['aktif'::text, 'dicabut'::text])));
alter table jo.bulk_actions add constraint bulk_actions_kind_check CHECK ((kind = ANY (ARRAY['atlet_ditarik'::text, 'baris_dihapus'::text, 'batch_dibatalkan'::text])));
alter table jo.bulk_batches add constraint bulk_batches_status_check CHECK ((status = ANY (ARRAY['menunggu'::text, 'lunas'::text, 'dibatalkan'::text])));
alter table jo.bulk_payments add constraint bulk_payments_amount_check CHECK ((amount > 0));
alter table jo.bulk_payments add constraint bulk_payments_status_check CHECK ((status = ANY (ARRAY['menunggu'::text, 'cocok'::text, 'tidak_cocok'::text])));
alter table jo.bulk_rows add constraint bulk_rows_row_no_check CHECK (((row_no >= 1) AND (row_no <= 250)));
alter table jo.categories add constraint categories_entry_type_check CHECK ((entry_type = ANY (ARRAY['individual'::text, 'pair'::text])));
alter table jo.categories add constraint categories_gender_check CHECK ((gender = ANY (ARRAY['M'::text, 'F'::text, 'X'::text])));
alter table jo.chat_messages add constraint chat_messages_body_check CHECK (((length(body) >= 1) AND (length(body) <= 4000)));
alter table jo.clubs add constraint clubs_kind_check CHECK ((kind = ANY (ARRAY['klub'::text, 'sekolah'::text, 'pengkab'::text, 'lainnya'::text])));
alter table jo.entries add constraint entries_music_status_check CHECK ((music_status = ANY (ARRAY['tidak_perlu'::text, 'belum'::text, 'menunggu'::text, 'ok'::text, 'tidak_bisa'::text])));
alter table jo.entries add constraint entries_priangan_status_check CHECK ((priangan_status = ANY (ARRAY['tidak'::text, 'menunggu'::text, 'disetujui'::text, 'ditolak'::text])));
alter table jo.entries add constraint entries_status_check CHECK ((status = ANY (ARRAY['aktif'::text, 'dns'::text, 'dibatalkan'::text])));
alter table jo.faq_categories add constraint faq_categories_key_check CHECK ((key ~ '^[a-z0-9-]{2,40}$'::text));
alter table jo.faq_items add constraint faq_items_slug_check CHECK ((slug ~ '^[a-z0-9-]{2,60}$'::text));
alter table jo.faq_items add constraint faq_items_status_check CHECK ((status = ANY (ARRAY['draf'::text, 'terbit'::text, 'arsip'::text])));
alter table jo.issues add constraint issues_status_check CHECK ((status = ANY (ARRAY['baru'::text, 'diproses'::text, 'selesai'::text])));
alter table jo.jscores add constraint jscores_mode_check CHECK ((mode = ANY (ARRAY['real'::text, 'dummy'::text])));
alter table jo.jscores add constraint jscores_status_check CHECK ((status = ANY (ARRAY['draft'::text, 'submitted'::text, 'returned'::text, 'verified'::text])));
alter table jo.judge_panels add constraint judge_panels_e_mode_check CHECK ((e_mode = ANY (ARRAY['score'::text, 'deduction'::text])));
alter table jo.judge_panels add constraint judge_panels_runs_check CHECK (((runs >= 1) AND (runs <= 3)));
alter table jo.judge_panels add constraint judge_panels_sheet_check CHECK ((sheet = ANY (ARRAY['standar'::text, 'artistik'::text, 'ritmik'::text, 'festival'::text])));
alter table jo.jury_applications add constraint jury_applications_source_check CHECK ((source = ANY (ARRAY['publik'::text, 'konsol'::text])));
alter table jo.jury_applications add constraint jury_applications_status_check CHECK ((status = ANY (ARRAY['baru'::text, 'disetujui'::text, 'ditolak'::text])));
alter table jo.live_screens add constraint live_screens_first_n_check CHECK (((first_n >= 3) AND (first_n <= 14)));
alter table jo.live_screens add constraint live_screens_layout_check CHECK (((layout >= 1) AND (layout <= 3)));
alter table jo.live_screens add constraint live_screens_mode_check CHECK ((mode = ANY (ARRAY['real'::text, 'dummy'::text])));
alter table jo.live_screens add constraint live_screens_next_n_check CHECK (((next_n >= 3) AND (next_n <= 14)));
alter table jo.live_screens add constraint live_screens_page_secs_check CHECK (((page_secs >= 4) AND (page_secs <= 60)));
alter table jo.live_screens add constraint live_screens_view_check CHECK ((view = ANY (ARRAY['aa'::text, 'app'::text, 'rotate'::text])));
alter table jo.live_ver add constraint live_ver_id_check CHECK ((id = 1));
alter table jo.mutations add constraint mutations_match_status_check CHECK ((match_status = ANY (ARRAY['belum'::text, 'otomatis'::text, 'manual'::text, 'abaikan'::text])));
alter table jo.outbox add constraint outbox_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'sending'::text, 'sent'::text, 'error'::text])));
alter table jo.partner_leads add constraint partner_leads_status_check CHECK ((status = ANY (ARRAY['baru'::text, 'dihubungi'::text, 'deal'::text, 'tidak_lanjut'::text])));
alter table jo.pm_divisions add constraint pm_divisions_tier_check CHECK ((tier = ANY (ARRAY['pengarah'::text, 'pm'::text, 'divisi'::text])));
alter table jo.pm_income_items add constraint pm_income_items_grp_check CHECK ((grp = ANY (ARRAY['2025'::text, '2026'::text])));
alter table jo.pm_rab_items add constraint pm_rab_items_pct_replaced_check CHECK (((pct_replaced >= (0)::numeric) AND (pct_replaced <= (1)::numeric)));
alter table jo.pm_rab_items add constraint pm_rab_items_status_sistem_check CHECK ((status_sistem = ANY (ARRAY['DIHAPUS'::text, 'DIKURANGI'::text, 'SISTEM'::text])));
alter table jo.pm_rab_params add constraint pm_rab_params_id_check CHECK ((id = 1));
alter table jo.pm_tasks add constraint pm_tasks_percent_check CHECK (((percent >= (0)::numeric) AND (percent <= (1)::numeric)));
alter table jo.pm_tasks add constraint pm_tasks_status_check CHECK ((status = ANY (ARRAY['Belum mulai'::text, 'Berjalan'::text, 'Selesai'::text, 'Tertunda'::text])));
alter table jo.scores add constraint scores_component_check CHECK ((component = ANY (ARRAY['D'::text, 'E'::text, 'A'::text, 'PEN'::text, 'FINAL'::text])));
alter table jo.staff add constraint staff_disc_group_check CHECK (((disc_group IS NULL) OR (disc_group = ANY (ARRAY['ART'::text, 'RG'::text, 'AER'::text]))));
alter table jo.staff add constraint staff_role_check CHECK ((role = ANY (ARRAY['owner'::text, 'superadmin'::text, 'admin'::text, 'td'::text, 'juri'::text, 'pemantau'::text, 'bendahara'::text, 'asjur'::text, 'verifikator'::text, 'operator'::text])));
alter table jo.submissions add constraint submissions_payment_method_check CHECK ((payment_method = ANY (ARRAY['qris'::text, 'manual'::text, 'transfer'::text])));
alter table jo.submissions add constraint submissions_registrant_type_check CHECK ((registrant_type = ANY (ARRAY['individu'::text, 'klub'::text, 'beregu'::text])));
alter table jo.submissions add constraint submissions_status_check CHECK ((status = ANY (ARRAY['menunggu_pembayaran'::text, 'menunggu_verifikasi'::text, 'lunas'::text, 'perlu_perbaikan'::text, 'dibatalkan'::text])));
alter table jo.wa_outbox add constraint wa_outbox_status_check CHECK ((status = ANY (ARRAY['pending'::text, 'sending'::text, 'sent'::text, 'error'::text])));
alter table jo.athlete_file_log add constraint athlete_file_log_athlete_id_fkey FOREIGN KEY (athlete_id) REFERENCES jo.athletes(id) ON DELETE CASCADE;
alter table jo.athlete_file_log add constraint athlete_file_log_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id) ON DELETE SET NULL;
alter table jo.athletes add constraint athletes_doc_verified_by_fkey FOREIGN KEY (doc_verified_by) REFERENCES jo.staff(id);
alter table jo.athletes add constraint athletes_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES jo.submissions(id) ON DELETE CASCADE;
alter table jo.audit add constraint audit_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id);
alter table jo.bulk_accounts add constraint bulk_accounts_club_id_fkey FOREIGN KEY (club_id) REFERENCES jo.clubs(id);
alter table jo.bulk_accounts add constraint bulk_accounts_completed_by_fkey FOREIGN KEY (completed_by) REFERENCES jo.staff(id);
alter table jo.bulk_accounts add constraint bulk_accounts_created_by_fkey FOREIGN KEY (created_by) REFERENCES jo.staff(id);
alter table jo.bulk_accounts add constraint bulk_accounts_extended_by_fkey FOREIGN KEY (extended_by) REFERENCES jo.staff(id);
alter table jo.bulk_accounts add constraint bulk_accounts_files_by_fkey FOREIGN KEY (files_by) REFERENCES jo.staff(id);
alter table jo.bulk_actions add constraint bulk_actions_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES jo.bulk_batches(id) ON DELETE SET NULL;
alter table jo.bulk_actions add constraint bulk_actions_bulk_id_fkey FOREIGN KEY (bulk_id) REFERENCES jo.bulk_accounts(id) ON DELETE CASCADE;
alter table jo.bulk_actions add constraint bulk_actions_purged_by_fkey FOREIGN KEY (purged_by) REFERENCES jo.staff(id);
alter table jo.bulk_actions add constraint bulk_actions_restored_by_fkey FOREIGN KEY (restored_by) REFERENCES jo.staff(id);
alter table jo.bulk_actions add constraint bulk_actions_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id);
alter table jo.bulk_batches add constraint bulk_batches_bulk_id_fkey FOREIGN KEY (bulk_id) REFERENCES jo.bulk_accounts(id) ON DELETE CASCADE;
alter table jo.bulk_batches add constraint bulk_batches_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES jo.staff(id);
alter table jo.bulk_log add constraint bulk_log_bulk_id_fkey FOREIGN KEY (bulk_id) REFERENCES jo.bulk_accounts(id) ON DELETE CASCADE;
alter table jo.bulk_payments add constraint bulk_payments_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES jo.bulk_batches(id) ON DELETE CASCADE;
alter table jo.bulk_payments add constraint bulk_payments_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES jo.staff(id);
alter table jo.bulk_rows add constraint bulk_rows_batch_id_fkey FOREIGN KEY (batch_id) REFERENCES jo.bulk_batches(id);
alter table jo.bulk_rows add constraint bulk_rows_bulk_id_fkey FOREIGN KEY (bulk_id) REFERENCES jo.bulk_accounts(id) ON DELETE CASCADE;
alter table jo.categories add constraint categories_discipline_fkey FOREIGN KEY (discipline) REFERENCES jo.disciplines(code);
alter table jo.chat_messages add constraint chat_messages_sender_fkey FOREIGN KEY (sender) REFERENCES jo.staff(id) ON DELETE SET NULL;
alter table jo.chat_reads add constraint chat_reads_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id) ON DELETE CASCADE;
alter table jo.clubs add constraint clubs_merged_into_fkey FOREIGN KEY (merged_into) REFERENCES jo.clubs(id);
alter table jo.entries add constraint entries_category_id_fkey FOREIGN KEY (category_id) REFERENCES jo.categories(id);
alter table jo.entries add constraint entries_music_checked_by_fkey FOREIGN KEY (music_checked_by) REFERENCES jo.staff(id);
alter table jo.entries add constraint entries_session_id_fkey FOREIGN KEY (session_id) REFERENCES jo.sessions(id) ON DELETE SET NULL;
alter table jo.entries add constraint entries_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES jo.submissions(id) ON DELETE CASCADE;
alter table jo.entry_athletes add constraint entry_athletes_athlete_id_fkey FOREIGN KEY (athlete_id) REFERENCES jo.athletes(id) ON DELETE CASCADE;
alter table jo.entry_athletes add constraint entry_athletes_entry_id_fkey FOREIGN KEY (entry_id) REFERENCES jo.entries(id) ON DELETE CASCADE;
alter table jo.faq_items add constraint faq_items_category_fkey FOREIGN KEY (category) REFERENCES jo.faq_categories(key);
alter table jo.issue_comments add constraint issue_comments_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES jo.issues(id) ON DELETE CASCADE;
alter table jo.issue_comments add constraint issue_comments_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id) ON DELETE SET NULL;
alter table jo.issue_reads add constraint issue_reads_issue_id_fkey FOREIGN KEY (issue_id) REFERENCES jo.issues(id) ON DELETE CASCADE;
alter table jo.issue_reads add constraint issue_reads_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id) ON DELETE CASCADE;
alter table jo.issues add constraint issues_discipline_fkey FOREIGN KEY (discipline) REFERENCES jo.disciplines(code);
alter table jo.issues add constraint issues_handled_by_fkey FOREIGN KEY (handled_by) REFERENCES jo.staff(id) ON DELETE SET NULL;
alter table jo.issues add constraint issues_reporter_fkey FOREIGN KEY (reporter) REFERENCES jo.staff(id) ON DELETE SET NULL;
alter table jo.jscores add constraint jscores_entry_id_fkey FOREIGN KEY (entry_id) REFERENCES jo.entries(id) ON DELETE CASCADE;
alter table jo.judge_panels add constraint judge_panels_category_id_fkey FOREIGN KEY (category_id) REFERENCES jo.categories(id) ON DELETE CASCADE;
alter table jo.judge_panels add constraint judge_panels_discipline_fkey FOREIGN KEY (discipline) REFERENCES jo.disciplines(code);
alter table jo.judge_roster add constraint judge_roster_session_id_fkey FOREIGN KEY (session_id) REFERENCES jo.sessions(id) ON DELETE CASCADE;
alter table jo.jury_applications add constraint jury_applications_reviewed_by_fkey FOREIGN KEY (reviewed_by) REFERENCES jo.staff(id) ON DELETE SET NULL;
alter table jo.jury_applications add constraint jury_applications_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id) ON DELETE SET NULL;
alter table jo.live_screens add constraint live_screens_category_id_fkey FOREIGN KEY (category_id) REFERENCES jo.categories(id) ON DELETE SET NULL;
alter table jo.music_log add constraint music_log_entry_id_fkey FOREIGN KEY (entry_id) REFERENCES jo.entries(id) ON DELETE CASCADE;
alter table jo.music_log add constraint music_log_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id);
alter table jo.mutations add constraint mutations_imported_by_fkey FOREIGN KEY (imported_by) REFERENCES jo.staff(id);
alter table jo.mutations add constraint mutations_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES jo.submissions(id);
alter table jo.outbox add constraint outbox_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES jo.submissions(id) ON DELETE SET NULL;
alter table jo.partner_leads add constraint partner_leads_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES jo.staff(id);
alter table jo.pm_members add constraint pm_members_division_id_fkey FOREIGN KEY (division_id) REFERENCES jo.pm_divisions(id);
alter table jo.pm_members add constraint pm_members_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id);
alter table jo.pm_rab_items add constraint pm_rab_items_section_fkey FOREIGN KEY (section) REFERENCES jo.pm_rab_sections(code);
alter table jo.pm_tasks add constraint pm_tasks_division_id_fkey FOREIGN KEY (division_id) REFERENCES jo.pm_divisions(id);
alter table jo.rg_music add constraint rg_music_entry_id_fkey FOREIGN KEY (entry_id) REFERENCES jo.entries(id) ON DELETE CASCADE;
alter table jo.rg_music add constraint rg_music_flagged_by_fkey FOREIGN KEY (flagged_by) REFERENCES jo.staff(id);
alter table jo.rg_music add constraint rg_music_updated_by_fkey FOREIGN KEY (updated_by) REFERENCES jo.staff(id);
alter table jo.scores add constraint scores_entry_id_fkey FOREIGN KEY (entry_id) REFERENCES jo.entries(id) ON DELETE CASCADE;
alter table jo.scores add constraint scores_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id);
alter table jo.sessions add constraint sessions_discipline_fkey FOREIGN KEY (discipline) REFERENCES jo.disciplines(code);
alter table jo.sim_order add constraint sim_order_category_id_fkey FOREIGN KEY (category_id) REFERENCES jo.categories(id) ON DELETE CASCADE;
alter table jo.sim_order add constraint sim_order_entry_id_fkey FOREIGN KEY (entry_id) REFERENCES jo.entries(id) ON DELETE CASCADE;
alter table jo.staff add constraint staff_discipline_fkey FOREIGN KEY (discipline) REFERENCES jo.disciplines(code);
alter table jo.staff_sessions add constraint staff_sessions_staff_id_fkey FOREIGN KEY (staff_id) REFERENCES jo.staff(id) ON DELETE CASCADE;
alter table jo.submissions add constraint submissions_bulk_batch_id_fkey FOREIGN KEY (bulk_batch_id) REFERENCES jo.bulk_batches(id);
alter table jo.submissions add constraint submissions_club_id_fkey FOREIGN KEY (club_id) REFERENCES jo.clubs(id);
alter table jo.submissions add constraint submissions_discipline_fkey FOREIGN KEY (discipline) REFERENCES jo.disciplines(code);
alter table jo.submissions add constraint submissions_verified_by_fkey FOREIGN KEY (verified_by) REFERENCES jo.staff(id);
alter table jo.team_levels add constraint team_levels_discipline_fkey FOREIGN KEY (discipline) REFERENCES jo.disciplines(code);
alter table jo.team_members add constraint team_members_athlete_id_fkey FOREIGN KEY (athlete_id) REFERENCES jo.athletes(id) ON DELETE CASCADE;
alter table jo.team_members add constraint team_members_entry_id_fkey FOREIGN KEY (entry_id) REFERENCES jo.entries(id) ON DELETE CASCADE;
alter table jo.team_members add constraint team_members_team_id_fkey FOREIGN KEY (team_id) REFERENCES jo.teams(id) ON DELETE CASCADE;
alter table jo.teams add constraint teams_discipline_fkey FOREIGN KEY (discipline) REFERENCES jo.disciplines(code);
alter table jo.teams add constraint teams_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES jo.submissions(id) ON DELETE CASCADE;
alter table jo.wa_outbox add constraint wa_outbox_recipient_id_fkey FOREIGN KEY (recipient_id) REFERENCES jo.wa_recipients(id) ON DELETE SET NULL;
alter table jo.wa_recipients add constraint wa_recipients_discipline_fkey FOREIGN KEY (discipline) REFERENCES jo.disciplines(code);

-- ====================================================================
-- Indeks
-- ====================================================================
CREATE INDEX athlete_file_log_athlete ON jo.athlete_file_log USING btree (athlete_id, at DESC);
CREATE INDEX athletes_bulk_row_idx ON jo.athletes USING btree (bulk_row_id);
CREATE INDEX athletes_photo_idx ON jo.athletes USING btree (photo_path);
CREATE INDEX athletes_photo_path_idx ON jo.athletes USING btree (photo_path);
CREATE INDEX athletes_sub_idx ON jo.athletes USING btree (submission_id);
CREATE INDEX audit_target_idx ON jo.audit USING btree (target_type, target_id);
CREATE INDEX bulk_actions_bulk_idx ON jo.bulk_actions USING btree (bulk_id, created_at DESC);
CREATE INDEX bulk_log_bulk_idx ON jo.bulk_log USING btree (bulk_id, at DESC);
CREATE INDEX bulk_rows_bulk_idx ON jo.bulk_rows USING btree (bulk_id, updated_at);
CREATE INDEX chat_messages_room_idx ON jo.chat_messages USING btree (room, id);
CREATE UNIQUE INDEX clubs_name_place_uq ON jo.clubs USING btree (lower(name), lower(COALESCE(kab_kota, ''::text)), lower(country)) WHERE (merged_into IS NULL);
CREATE INDEX entries_cat_idx ON jo.entries USING btree (category_id);
CREATE INDEX entries_sub_idx ON jo.entries USING btree (submission_id);
CREATE INDEX entry_athletes_ath_idx ON jo.entry_athletes USING btree (athlete_id);
CREATE INDEX faq_items_cat ON jo.faq_items USING btree (category, sort);
CREATE INDEX jscore_log_entry_idx ON jo.jscore_log USING btree (entry_id);
CREATE INDEX jscores_status_idx ON jo.jscores USING btree (mode, status);
CREATE UNIQUE INDEX judge_panels_uq ON jo.judge_panels USING btree (discipline, COALESCE(category_id, 0), COALESCE(apparatus, ''::text));
CREATE INDEX live_viewers_seen_idx ON jo.live_viewers USING btree (last_seen);
CREATE INDEX music_log_entry_idx ON jo.music_log USING btree (entry_id);
CREATE UNIQUE INDEX mutations_dedupe_uq ON jo.mutations USING btree (COALESCE(reference, ''::text), amount, COALESCE(trx_time, '1970-01-01 00:00:00+00'::timestamp with time zone));
CREATE INDEX mutations_submission_idx ON jo.mutations USING btree (submission_id);
CREATE INDEX outbox_status_idx ON jo.outbox USING btree (status);
CREATE INDEX partner_leads_created ON jo.partner_leads USING btree (created_at DESC);
CREATE INDEX pm_tasks_sort ON jo.pm_tasks USING btree (phase, sort);
CREATE INDEX rg_music_log_at ON jo.rg_music_log USING btree (at DESC);
CREATE INDEX rg_music_log_entry ON jo.rg_music_log USING btree (entry_id, apparatus, action);
CREATE INDEX submissions_status_idx ON jo.submissions USING btree (status);
CREATE INDEX submissions_total_idx ON jo.submissions USING btree (total_amount);
CREATE INDEX team_members_entry_idx ON jo.team_members USING btree (entry_id);
CREATE INDEX teams_level_idx ON jo.teams USING btree (discipline, level);
CREATE INDEX teams_submission_idx ON jo.teams USING btree (submission_id);
CREATE INDEX wa_outbox_status ON jo.wa_outbox USING btree (status, id);

-- ====================================================================
-- Pemicu
-- ====================================================================
CREATE TRIGGER submissions_touch BEFORE UPDATE ON jo.submissions FOR EACH ROW EXECUTE FUNCTION jo.touch_updated_at();
CREATE TRIGGER athlete_touch_bulk_row AFTER UPDATE ON jo.athletes FOR EACH ROW EXECUTE FUNCTION jo.athlete_touch_bulk_row();
CREATE TRIGGER jscores_day_guard BEFORE INSERT OR DELETE OR UPDATE ON jo.jscores FOR EACH ROW EXECUTE FUNCTION jo.jscores_day_guard();
CREATE TRIGGER jscore_log_practice BEFORE INSERT ON jo.jscore_log FOR EACH ROW EXECUTE FUNCTION jo.jscore_log_practice();
CREATE TRIGGER jsheet_dirty AFTER INSERT OR DELETE OR UPDATE ON jo.jscores FOR EACH ROW EXECUTE FUNCTION jo.jsheet_dirty_trg();
CREATE TRIGGER jsheet_dirty AFTER UPDATE ON jo.entries FOR EACH ROW EXECUTE FUNCTION jo.jsheet_dirty_trg();
CREATE TRIGGER rg_music_sync AFTER UPDATE OF music ON jo.entries FOR EACH ROW EXECUTE FUNCTION jo.rg_music_sync();

-- ====================================================================
-- Keamanan baris (RLS)
-- ====================================================================
alter table jo.athlete_file_log enable row level security;
alter table jo.athletes enable row level security;
alter table jo.audit enable row level security;
alter table jo.bulk_accounts enable row level security;
alter table jo.bulk_actions enable row level security;
alter table jo.bulk_batches enable row level security;
alter table jo.bulk_log enable row level security;
alter table jo.bulk_payments enable row level security;
alter table jo.bulk_rows enable row level security;
alter table jo.categories enable row level security;
alter table jo.chat_messages enable row level security;
alter table jo.chat_reads enable row level security;
alter table jo.clubs enable row level security;
alter table jo.disciplines enable row level security;
alter table jo.entries enable row level security;
alter table jo.entry_athletes enable row level security;
alter table jo.faq_categories enable row level security;
alter table jo.faq_items enable row level security;
alter table jo.issue_comments enable row level security;
alter table jo.issue_reads enable row level security;
alter table jo.issues enable row level security;
alter table jo.jathletes_cache enable row level security;
alter table jo.jscore_log enable row level security;
alter table jo.jscores enable row level security;
alter table jo.jsheet_cache enable row level security;
alter table jo.jsheet_dirty enable row level security;
alter table jo.judge_panels enable row level security;
alter table jo.judge_roster enable row level security;
alter table jo.jury_applications enable row level security;
alter table jo.live_cache enable row level security;
alter table jo.live_screens enable row level security;
alter table jo.live_ver enable row level security;
alter table jo.live_viewers enable row level security;
alter table jo.login_attempts enable row level security;
alter table jo.music_log enable row level security;
alter table jo.mutations enable row level security;
alter table jo.outbox enable row level security;
alter table jo.partner_leads enable row level security;
alter table jo.pm_divisions enable row level security;
alter table jo.pm_income_items enable row level security;
alter table jo.pm_members enable row level security;
alter table jo.pm_phases enable row level security;
alter table jo.pm_rab_items enable row level security;
alter table jo.pm_rab_params enable row level security;
alter table jo.pm_rab_sections enable row level security;
alter table jo.pm_tasks enable row level security;
alter table jo.pub_cache enable row level security;
alter table jo.rate_events enable row level security;
alter table jo.score_log enable row level security;
alter table jo.scores enable row level security;
alter table jo.sessions enable row level security;
alter table jo.settings enable row level security;
alter table jo.sim_order enable row level security;
alter table jo.staff enable row level security;
alter table jo.staff_sessions enable row level security;
alter table jo.submissions enable row level security;
alter table jo.team_levels enable row level security;
alter table jo.team_members enable row level security;
alter table jo.teams enable row level security;
alter table jo.wa_outbox enable row level security;
alter table jo.wa_recipients enable row level security;

-- ====================================================================
-- Izin tabel
-- ====================================================================
revoke all on table jo.athlete_file_log from public,anon,authenticated,service_role;
revoke all on sequence jo.athlete_file_log_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.athletes from public,anon,authenticated,service_role;
revoke all on table jo.audit from public,anon,authenticated,service_role;
revoke all on sequence jo.audit_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.bulk_accounts from public,anon,authenticated,service_role;
revoke all on table jo.bulk_actions from public,anon,authenticated,service_role;
revoke all on sequence jo.bulk_actions_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.bulk_batches from public,anon,authenticated,service_role;
revoke all on table jo.bulk_log from public,anon,authenticated,service_role;
revoke all on sequence jo.bulk_log_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.bulk_payments from public,anon,authenticated,service_role;
revoke all on sequence jo.bulk_payments_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.bulk_rows from public,anon,authenticated,service_role;
revoke all on sequence jo.bulk_seq from public,anon,authenticated,service_role;
revoke all on table jo.categories from public,anon,authenticated,service_role;
revoke all on sequence jo.categories_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.chat_messages from public,anon,authenticated,service_role;
revoke all on sequence jo.chat_messages_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.chat_reads from public,anon,authenticated,service_role;
revoke all on table jo.clubs from public,anon,authenticated,service_role;
revoke all on table jo.disciplines from public,anon,authenticated,service_role;
revoke all on table jo.entries from public,anon,authenticated,service_role;
revoke all on table jo.entry_athletes from public,anon,authenticated,service_role;
revoke all on table jo.faq_categories from public,anon,authenticated,service_role;
revoke all on table jo.faq_items from public,anon,authenticated,service_role;
revoke all on table jo.issue_comments from public,anon,authenticated,service_role;
revoke all on sequence jo.issue_comments_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.issue_reads from public,anon,authenticated,service_role;
revoke all on table jo.issues from public,anon,authenticated,service_role;
revoke all on sequence jo.issues_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.jathletes_cache from public,anon,authenticated,service_role;
revoke all on table jo.jscore_log from public,anon,authenticated,service_role;
revoke all on sequence jo.jscore_log_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.jscores from public,anon,authenticated,service_role;
revoke all on sequence jo.jscores_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.jsheet_cache from public,anon,authenticated,service_role;
revoke all on table jo.jsheet_dirty from public,anon,authenticated,service_role;
revoke all on table jo.judge_panels from public,anon,authenticated,service_role;
revoke all on sequence jo.judge_panels_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.judge_roster from public,anon,authenticated,service_role;
revoke all on sequence jo.judge_roster_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.jury_applications from public,anon,authenticated,service_role;
revoke all on table jo.live_cache from public,anon,authenticated,service_role;
revoke all on table jo.live_screens from public,anon,authenticated,service_role;
revoke all on sequence jo.live_screens_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.live_ver from public,anon,authenticated,service_role;
revoke all on table jo.live_viewers from public,anon,authenticated,service_role;
revoke all on table jo.login_attempts from public,anon,authenticated,service_role;
revoke all on sequence jo.login_attempts_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.music_log from public,anon,authenticated,service_role;
revoke all on sequence jo.music_log_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.mutations from public,anon,authenticated,service_role;
revoke all on sequence jo.mutations_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.outbox from public,anon,authenticated,service_role;
revoke all on sequence jo.outbox_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.partner_leads from public,anon,authenticated,service_role;
revoke all on table jo.pm_divisions from public,anon,authenticated,service_role;
revoke all on table jo.pm_income_items from public,anon,authenticated,service_role;
revoke all on table jo.pm_members from public,anon,authenticated,service_role;
revoke all on table jo.pm_phases from public,anon,authenticated,service_role;
revoke all on table jo.pm_rab_items from public,anon,authenticated,service_role;
revoke all on table jo.pm_rab_params from public,anon,authenticated,service_role;
revoke all on table jo.pm_rab_sections from public,anon,authenticated,service_role;
revoke all on table jo.pm_tasks from public,anon,authenticated,service_role;
revoke all on table jo.pub_cache from public,anon,authenticated,service_role;
revoke all on table jo.rate_events from public,anon,authenticated,service_role;
revoke all on sequence jo.rate_events_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.rg_music from public,anon,authenticated,service_role;
revoke all on table jo.rg_music_log from public,anon,authenticated,service_role;
revoke all on sequence jo.rg_music_log_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.rg_sl_import from public,anon,authenticated,service_role;
revoke all on table jo.score_log from public,anon,authenticated,service_role;
revoke all on sequence jo.score_log_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.scores from public,anon,authenticated,service_role;
revoke all on sequence jo.scores_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.sessions from public,anon,authenticated,service_role;
revoke all on sequence jo.sessions_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.settings from public,anon,authenticated,service_role;
revoke all on table jo.sim_order from public,anon,authenticated,service_role;
revoke all on table jo.staff from public,anon,authenticated,service_role;
revoke all on table jo.staff_sessions from public,anon,authenticated,service_role;
revoke all on sequence jo.submission_seq from public,anon,authenticated,service_role;
revoke all on table jo.submissions from public,anon,authenticated,service_role;
revoke all on table jo.team_levels from public,anon,authenticated,service_role;
revoke all on table jo.team_members from public,anon,authenticated,service_role;
revoke all on table jo.teams from public,anon,authenticated,service_role;
revoke all on table jo.wa_outbox from public,anon,authenticated,service_role;
revoke all on sequence jo.wa_outbox_id_seq from public,anon,authenticated,service_role;
revoke all on table jo.wa_recipients from public,anon,authenticated,service_role;

-- ====================================================================
-- Izin fungsi
-- ====================================================================
revoke all on function jo.action_counts(text) from public,anon,authenticated,service_role;
revoke all on function jo.age_label_en(integer,integer) from public,anon,authenticated,service_role; grant execute on function jo.age_label_en(integer,integer) to public;
revoke all on function jo.age_label_for(integer,integer,text) from public,anon,authenticated,service_role; grant execute on function jo.age_label_for(integer,integer,text) to public;
revoke all on function jo.aic_link(text,text,text) from public,anon,authenticated,service_role;
revoke all on function jo.apparatus_label(text,text) from public,anon,authenticated,service_role;
revoke all on function jo.apparatus_score(uuid,text) from public,anon,authenticated,service_role;
revoke all on function jo.assume_uid(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.athlete_docs_missing(jo.athletes) from public,anon,authenticated,service_role; grant execute on function jo.athlete_docs_missing(jo.athletes) to public;
revoke all on function jo.athlete_docs_missing_r(jo.athletes,jsonb) from public,anon,authenticated,service_role; grant execute on function jo.athlete_docs_missing_r(jo.athletes,jsonb) to public;
revoke all on function jo.athlete_touch_bulk_row() from public,anon,authenticated,service_role; grant execute on function jo.athlete_touch_bulk_row() to public;
revoke all on function jo.athletes_open() from public,anon,authenticated,service_role;
revoke all on function jo.backup_skip() from public,anon,authenticated,service_role;
revoke all on function jo.bootstrap(text) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_actions_json(uuid) from public,anon,authenticated,service_role; grant execute on function jo.bulk_actions_json(uuid) to public;
revoke all on function jo.bulk_add_log(uuid,text,text,jsonb) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_admin() from public,anon,authenticated,service_role; grant execute on function jo.bulk_admin() to public;
revoke all on function jo.bulk_apply_files(jo.bulk_accounts,jo.bulk_rows,jsonb,text,text,uuid,uuid) from public,anon,authenticated,service_role; grant execute on function jo.bulk_apply_files(jo.bulk_accounts,jo.bulk_rows,jsonb,text,text,uuid,uuid) to public;
revoke all on function jo.bulk_auth(text,text,boolean) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_bank_html() from public,anon,authenticated,service_role;
revoke all on function jo.bulk_batch_free(uuid) from public,anon,authenticated,service_role; grant execute on function jo.bulk_batch_free(uuid) to public;
revoke all on function jo.bulk_batch_recalc(uuid) from public,anon,authenticated,service_role; grant execute on function jo.bulk_batch_recalc(uuid) to public;
revoke all on function jo.bulk_batches_json(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_cancel(jo.bulk_accounts,uuid,text,text,uuid,text) from public,anon,authenticated,service_role; grant execute on function jo.bulk_cancel(jo.bulk_accounts,uuid,text,text,uuid,text) to public;
revoke all on function jo.bulk_cfg_int(jo.bulk_accounts,text) from public,anon,authenticated,service_role; grant execute on function jo.bulk_cfg_int(jo.bulk_accounts,text) to public;
revoke all on function jo.bulk_code_label(jo.bulk_accounts) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_console_row(jo.bulk_accounts) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_deadline() from public,anon,authenticated,service_role;
revoke all on function jo.bulk_event_start() from public,anon,authenticated,service_role; grant execute on function jo.bulk_event_start() to public;
revoke all on function jo.bulk_files_open(jo.bulk_accounts) from public,anon,authenticated,service_role; grant execute on function jo.bulk_files_open(jo.bulk_accounts) to public;
revoke all on function jo.bulk_files_until(jo.bulk_accounts) from public,anon,authenticated,service_role; grant execute on function jo.bulk_files_until(jo.bulk_accounts) to public;
revoke all on function jo.bulk_is_manager(jo.staff) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_is_pulih(jo.bulk_accounts) from public,anon,authenticated,service_role; grant execute on function jo.bulk_is_pulih(jo.bulk_accounts) to public;
revoke all on function jo.bulk_is_special(jo.bulk_accounts) from public,anon,authenticated,service_role; grant execute on function jo.bulk_is_special(jo.bulk_accounts) to public;
revoke all on function jo.bulk_is_susulan(jo.bulk_accounts) from public,anon,authenticated,service_role; grant execute on function jo.bulk_is_susulan(jo.bulk_accounts) to public;
revoke all on function jo.bulk_link(jo.bulk_accounts) from public,anon,authenticated,service_role; grant execute on function jo.bulk_link(jo.bulk_accounts) to public;
revoke all on function jo.bulk_link_rows(uuid) from public,anon,authenticated,service_role; grant execute on function jo.bulk_link_rows(uuid) to public;
revoke all on function jo.bulk_manager() from public,anon,authenticated,service_role;
revoke all on function jo.bulk_mode(jo.bulk_accounts) from public,anon,authenticated,service_role; grant execute on function jo.bulk_mode(jo.bulk_accounts) to public;
revoke all on function jo.bulk_new_code() from public,anon,authenticated,service_role;
revoke all on function jo.bulk_payload(jo.bulk_accounts,uuid,text) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_person_name(jo.bulk_accounts,text) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_portal_link() from public,anon,authenticated,service_role;
revoke all on function jo.bulk_public_json(jo.bulk_accounts) from public,anon,authenticated,service_role;
revoke all on function jo.bulk_put_row(jsonb,uuid) from public,anon,authenticated,service_role; grant execute on function jo.bulk_put_row(jsonb,uuid) to public;
revoke all on function jo.bulk_row_data(jo.bulk_rows) from public,anon,authenticated,service_role; grant execute on function jo.bulk_row_data(jo.bulk_rows) to public;
revoke all on function jo.bulk_row_has_photo(jo.bulk_rows) from public,anon,authenticated,service_role; grant execute on function jo.bulk_row_has_photo(jo.bulk_rows) to public;
revoke all on function jo.bulk_tick() from public,anon,authenticated,service_role;
revoke all on function jo.bulk_withdraw(jo.bulk_accounts,integer,text,uuid,text) from public,anon,authenticated,service_role; grant execute on function jo.bulk_withdraw(jo.bulk_accounts,integer,text,uuid,text) to public;
revoke all on function jo.calc_slots(jo.judge_panels,jsonb) from public,anon,authenticated,service_role;
revoke all on function jo.cap_words(text) from public,anon,authenticated,service_role;
revoke all on function jo.category_dns(integer) from public,anon,authenticated,service_role; grant execute on function jo.category_dns(integer) to public;
revoke all on function jo.category_mismatch(jo.categories,text,date) from public,anon,authenticated,service_role;
revoke all on function jo.category_relabel(integer,jo.categories) from public,anon,authenticated,service_role; grant execute on function jo.category_relabel(integer,jo.categories) to public;
revoke all on function jo.category_results(integer) from public,anon,authenticated,service_role;
revoke all on function jo.chat_can(jo.staff,text) from public,anon,authenticated,service_role;
revoke all on function jo.chat_room_label(jo.staff,text) from public,anon,authenticated,service_role;
revoke all on function jo.check_athlete_docs(jsonb,text,uuid) from public,anon,authenticated,service_role;
revoke all on function jo.check_discipline(jo.staff,text) from public,anon,authenticated,service_role;
revoke all on function jo.club_over_quota(uuid) from public,anon,authenticated,service_role; grant execute on function jo.club_over_quota(uuid) to public;
revoke all on function jo.comp_age(date) from public,anon,authenticated,service_role;
revoke all on function jo.current_staff() from public,anon,authenticated,service_role;
revoke all on function jo.deadline_tick() from public,anon,authenticated,service_role;
revoke all on function jo.dir_athlete_visible(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.dir_cards() from public,anon,authenticated,service_role;
revoke all on function jo.dir_entry_json(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.dir_team_result(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.disc_group_of(text) from public,anon,authenticated,service_role;
revoke all on function jo.email_aic_links(uuid,text) from public,anon,authenticated,service_role;
revoke all on function jo.email_button(text,text) from public,anon,authenticated,service_role;
revoke all on function jo.email_layout(text,text,text) from public,anon,authenticated,service_role;
revoke all on function jo.email_roster(uuid,text) from public,anon,authenticated,service_role;
revoke all on function jo.email_team(uuid,text) from public,anon,authenticated,service_role;
revoke all on function jo.entry_athletes_json(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.entry_club_label(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.entry_live_ok(jo.entries,jo.submissions) from public,anon,authenticated,service_role; grant execute on function jo.entry_live_ok(jo.entries,jo.submissions) to public;
revoke all on function jo.entry_medal_club(uuid,text) from public,anon,authenticated,service_role; grant execute on function jo.entry_medal_club(uuid,text) to public;
revoke all on function jo.entry_name_mode(uuid,text) from public,anon,authenticated,service_role;
revoke all on function jo.entry_region(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.entry_total(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.expire_unpaid() from public,anon,authenticated,service_role;
revoke all on function jo.faq_cat_json(boolean) from public,anon,authenticated,service_role;
revoke all on function jo.faq_slug(text,uuid) from public,anon,authenticated,service_role;
revoke all on function jo.file_slot_label(text) from public,anon,authenticated,service_role;
revoke all on function jo.fmt_rp(integer) from public,anon,authenticated,service_role;
revoke all on function jo.foto_photo_ok(uuid) from public,anon,authenticated,service_role; grant execute on function jo.foto_photo_ok(uuid) to public;
revoke all on function jo.group_discs(text) from public,anon,authenticated,service_role;
revoke all on function jo.h(text) from public,anon,authenticated,service_role;
revoke all on function jo.hasil_photo_ok(uuid) from public,anon,authenticated,service_role; grant execute on function jo.hasil_photo_ok(uuid) to public;
revoke all on function jo.in_bulk() from public,anon,authenticated,service_role;
revoke all on function jo.in_pulih() from public,anon,authenticated,service_role; grant execute on function jo.in_pulih() to public;
revoke all on function jo.is_minor(date) from public,anon,authenticated,service_role;
revoke all on function jo.issue_json(jo.staff,jo.issues) from public,anon,authenticated,service_role;
revoke all on function jo.issue_visible(jo.staff,jo.issues) from public,anon,authenticated,service_role;
revoke all on function jo.j_day() from public,anon,authenticated,service_role; grant execute on function jo.j_day() to public;
revoke all on function jo.j_entry_athletes(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.j_full(jo.staff) from public,anon,authenticated,service_role; grant execute on function jo.j_full(jo.staff) to public;
revoke all on function jo.j_in_session(uuid) from public,anon,authenticated,service_role; grant execute on function jo.j_in_session(uuid) to public;
revoke all on function jo.j_mode() from public,anon,authenticated,service_role; grant execute on function jo.j_mode() to public;
revoke all on function jo.j_mode_json() from public,anon,authenticated,service_role; grant execute on function jo.j_mode_json() to public;
revoke all on function jo.j_past(jo.staff) from public,anon,authenticated,service_role; grant execute on function jo.j_past(jo.staff) to public;
revoke all on function jo.jscore_log_practice() from public,anon,authenticated,service_role; grant execute on function jo.jscore_log_practice() to public;
revoke all on function jo.jscores_day_guard() from public,anon,authenticated,service_role; grant execute on function jo.jscores_day_guard() to public;
revoke all on function jo.jsheet_dirty_trg() from public,anon,authenticated,service_role; grant execute on function jo.jsheet_dirty_trg() to public;
revoke all on function jo.jsheet_entries(integer,text,boolean,date) from public,anon,authenticated,service_role;
revoke all on function jo.jsheet_entries_cached(integer,text,boolean,date) from public,anon,authenticated,service_role;
revoke all on function jo.jsheet_others(integer,text,boolean,date) from public,anon,authenticated,service_role; grant execute on function jo.jsheet_others(integer,text,boolean,date) to public;
revoke all on function jo.jury_insert(jsonb,text) from public,anon,authenticated,service_role;
revoke all on function jo.jury_json(jo.jury_applications) from public,anon,authenticated,service_role;
revoke all on function jo.jury_validate(jsonb,boolean) from public,anon,authenticated,service_role;
revoke all on function jo.live_board(integer,text) from public,anon,authenticated,service_role; grant execute on function jo.live_board(integer,text) to public;
revoke all on function jo.live_disc_ok(text,text) from public,anon,authenticated,service_role; grant execute on function jo.live_disc_ok(text,text) to public;
revoke all on function jo.live_feed_build(integer,text,text) from public,anon,authenticated,service_role;
revoke all on function jo.live_now_sessions() from public,anon,authenticated,service_role; grant execute on function jo.live_now_sessions() to public;
revoke all on function jo.live_ping(text) from public,anon,authenticated,service_role;
revoke all on function jo.live_ping_cat(text,integer) from public,anon,authenticated,service_role; grant execute on function jo.live_ping_cat(text,integer) to public;
revoke all on function jo.live_seat(text) from public,anon,authenticated,service_role; grant execute on function jo.live_seat(text) to public;
revoke all on function jo.live_stream_cats() from public,anon,authenticated,service_role; grant execute on function jo.live_stream_cats() to public;
revoke all on function jo.log(uuid,text,text,text,jsonb) from public,anon,authenticated,service_role;
revoke all on function jo.mark_aic(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.mark_aic_sub(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.medal_rows(text[]) from public,anon,authenticated,service_role;
revoke all on function jo.medal_table(boolean,boolean) from public,anon,authenticated,service_role;
revoke all on function jo.mode_of(jo.staff) from public,anon,authenticated,service_role;
revoke all on function jo.music_auth(text,text) from public,anon,authenticated,service_role;
revoke all on function jo.music_json(jo.submissions) from public,anon,authenticated,service_role;
revoke all on function jo.music_link() from public,anon,authenticated,service_role;
revoke all on function jo.name_case(text) from public,anon,authenticated,service_role;
revoke all on function jo.need_reason(text) from public,anon,authenticated,service_role;
revoke all on function jo.new_staff_code() from public,anon,authenticated,service_role;
revoke all on function jo.norm_code(text) from public,anon,authenticated,service_role;
revoke all on function jo.norm_name(text) from public,anon,authenticated,service_role;
revoke all on function jo.norm_windows(jsonb) from public,anon,authenticated,service_role;
revoke all on function jo.org_case(text) from public,anon,authenticated,service_role;
revoke all on function jo.panel_for(integer,text) from public,anon,authenticated,service_role;
revoke all on function jo.panel_keys(jo.judge_panels) from public,anon,authenticated,service_role;
revoke all on function jo.pay_deadline_label(jo.submissions) from public,anon,authenticated,service_role; grant execute on function jo.pay_deadline_label(jo.submissions) to public;
revoke all on function jo.photo_ok(date) from public,anon,authenticated,service_role;
revoke all on function jo.pick_unique_code(integer) from public,anon,authenticated,service_role;
revoke all on function jo.pm_num(jsonb) from public,anon,authenticated,service_role;
revoke all on function jo.pm_rab_calc() from public,anon,authenticated,service_role;
revoke all on function jo.pm_require(text) from public,anon,authenticated,service_role;
revoke all on function jo.pm_save_row(text,jsonb) from public,anon,authenticated,service_role;
revoke all on function jo.pm_today() from public,anon,authenticated,service_role;
revoke all on function jo.pm_warning(jo.pm_tasks) from public,anon,authenticated,service_role;
revoke all on function jo.practice_wipe() from public,anon,authenticated,service_role; grant execute on function jo.practice_wipe() to public;
revoke all on function jo.priangan_desc() from public,anon,authenticated,service_role; grant execute on function jo.priangan_desc() to public;
revoke all on function jo.priangan_reason(text,text,text) from public,anon,authenticated,service_role; grant execute on function jo.priangan_reason(text,text,text) to public;
revoke all on function jo.pub_cached(text,interval,text) from public,anon,authenticated,service_role;
revoke all on function jo.public_config_raw() from public,anon,authenticated,service_role;
revoke all on function jo.public_medal_table_raw(boolean) from public,anon,authenticated,service_role;
revoke all on function jo.public_results_raw(text) from public,anon,authenticated,service_role;
revoke all on function jo.pulih_create(jsonb) from public,anon,authenticated,service_role; grant execute on function jo.pulih_create(jsonb) to public;
revoke all on function jo.pulih_restore_athletes(uuid) from public,anon,authenticated,service_role; grant execute on function jo.pulih_restore_athletes(uuid) to public;
revoke all on function jo.pulih_restore_sub(uuid,uuid,text,text) from public,anon,authenticated,service_role; grant execute on function jo.pulih_restore_sub(uuid,uuid,text,text) to public;
revoke all on function jo.pulih_staff() from public,anon,authenticated,service_role; grant execute on function jo.pulih_staff() to public;
revoke all on function jo.purge_submission(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.queue_bulk_aic_email(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.queue_bulk_email(uuid,text,jsonb) from public,anon,authenticated,service_role;
revoke all on function jo.queue_email(uuid,text,text,text,text,text) from public,anon,authenticated,service_role;
revoke all on function jo.queue_fix_email(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.queue_jury_email(uuid,text) from public,anon,authenticated,service_role;
revoke all on function jo.queue_link_email(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.queue_music_email(uuid,text) from public,anon,authenticated,service_role;
revoke all on function jo.queue_paid_email(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.queue_registration_email(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.rand_code(integer,text) from public,anon,authenticated,service_role;
revoke all on function jo.recalc_bill(uuid) from public,anon,authenticated,service_role;
revoke all on function jo.reg_is_open() from public,anon,authenticated,service_role;
revoke all on function jo.reg_reopen_at() from public,anon,authenticated,service_role;
revoke all on function jo.require_judging(text[]) from public,anon,authenticated,service_role;
revoke all on function jo.require_music() from public,anon,authenticated,service_role; grant execute on function jo.require_music() to public;
revoke all on function jo.require_staff(text[]) from public,anon,authenticated,service_role;
revoke all on function jo.require_window(jo.staff) from public,anon,authenticated,service_role;
revoke all on function jo.rg_live_now(boolean) from public,anon,authenticated,service_role;
revoke all on function jo.rg_live_ok(jo.staff) from public,anon,authenticated,service_role; grant execute on function jo.rg_live_ok(jo.staff) to public;
revoke all on function jo.rg_music_sync() from public,anon,authenticated,service_role; grant execute on function jo.rg_music_sync() to public;
revoke all on function jo.roster_map(integer[]) from public,anon,authenticated,service_role;
revoke all on function jo.roster_seats(text,text) from public,anon,authenticated,service_role;
revoke all on function jo.rule_defaults() from public,anon,authenticated,service_role; grant execute on function jo.rule_defaults() to public;
revoke all on function jo.rule_int(text) from public,anon,authenticated,service_role; grant execute on function jo.rule_int(text) to public;
revoke all on function jo.rules() from public,anon,authenticated,service_role; grant execute on function jo.rules() to public;
revoke all on function jo.setting(text) from public,anon,authenticated,service_role;
revoke all on function jo.setting_bool(text) from public,anon,authenticated,service_role;
revoke all on function jo.setting_int(text) from public,anon,authenticated,service_role;
revoke all on function jo.setting_text(text) from public,anon,authenticated,service_role;
revoke all on function jo.sha256(text) from public,anon,authenticated,service_role;
revoke all on function jo.sim_autowipe() from public,anon,authenticated,service_role;
revoke all on function jo.sim_guard() from public,anon,authenticated,service_role; grant execute on function jo.sim_guard() to public;
revoke all on function jo.sim_touch() from public,anon,authenticated,service_role;
revoke all on function jo.sim_wipe(uuid,text) from public,anon,authenticated,service_role;
revoke all on function jo.site_url() from public,anon,authenticated,service_role;
revoke all on function jo.slots_missing(jo.judge_panels,jsonb) from public,anon,authenticated,service_role; grant execute on function jo.slots_missing(jo.judge_panels,jsonb) to public;
revoke all on function jo.snap_put(text,jsonb) from public,anon,authenticated,service_role; grant execute on function jo.snap_put(text,jsonb) to public;
revoke all on function jo.staff_create(jo.staff,jsonb) from public,anon,authenticated,service_role;
revoke all on function jo.staff_json(jo.staff) from public,anon,authenticated,service_role;
revoke all on function jo.staff_window(jo.staff) from public,anon,authenticated,service_role;
revoke all on function jo.status_link(text,text) from public,anon,authenticated,service_role;
revoke all on function jo.submission_public_json(jo.submissions) from public,anon,authenticated,service_role;
revoke all on function jo.susulan_create(jsonb) from public,anon,authenticated,service_role;
revoke all on function jo.team_results(text,text,boolean) from public,anon,authenticated,service_role;
revoke all on function jo.touch_updated_at() from public,anon,authenticated,service_role;
revoke all on function jo.tr(text,text,text) from public,anon,authenticated,service_role;
revoke all on function jo.trimmed_mean(numeric[]) from public,anon,authenticated,service_role;
revoke all on function jo.valid_drive_url(text) from public,anon,authenticated,service_role;
revoke all on function jo.wa_digest() from public,anon,authenticated,service_role;
revoke all on function jo.wa_phone(text) from public,anon,authenticated,service_role;
revoke all on function console_actions() from public,anon,authenticated,service_role; grant execute on function console_actions() to authenticated,service_role;
revoke all on function console_add_athlete(uuid,jsonb,text) from public,anon,authenticated,service_role; grant execute on function console_add_athlete(uuid,jsonb,text) to authenticated,service_role;
revoke all on function console_add_entry(uuid,integer,uuid[],text) from public,anon,authenticated,service_role; grant execute on function console_add_entry(uuid,integer,uuid[],text) to authenticated,service_role;
revoke all on function console_athlete_file(uuid,text,text,text,text) from public,anon,authenticated,service_role; grant execute on function console_athlete_file(uuid,text,text,text,text) to authenticated,service_role;
revoke all on function console_athlete_files(uuid) from public,anon,authenticated,service_role; grant execute on function console_athlete_files(uuid) to authenticated,service_role;
revoke all on function console_athletes(jsonb) from public,anon,authenticated,service_role; grant execute on function console_athletes(jsonb) to authenticated,service_role;
revoke all on function console_athletes_directory() from public,anon,authenticated,service_role; grant execute on function console_athletes_directory() to authenticated,service_role;
revoke all on function console_audit(jsonb) from public,anon,authenticated,service_role; grant execute on function console_audit(jsonb) to authenticated,service_role;
revoke all on function console_backup_done(text,bigint,jsonb) from public,anon,authenticated,service_role; grant execute on function console_backup_done(text,bigint,jsonb) to authenticated,service_role;
revoke all on function console_backup_last() from public,anon,authenticated,service_role; grant execute on function console_backup_last() to authenticated,service_role;
revoke all on function console_backup_meta() from public,anon,authenticated,service_role; grant execute on function console_backup_meta() to authenticated,service_role;
revoke all on function console_backup_rows(text,integer,integer) from public,anon,authenticated,service_role; grant execute on function console_backup_rows(text,integer,integer) to authenticated,service_role;
revoke all on function console_backup_status() from public,anon,authenticated,service_role; grant execute on function console_backup_status() to authenticated,service_role;
revoke all on function console_bulk(uuid) from public,anon,authenticated,service_role; grant execute on function console_bulk(uuid) to authenticated,service_role;
revoke all on function console_bulk_add_payment(uuid,integer,date,text,text,boolean) from public,anon,authenticated,service_role; grant execute on function console_bulk_add_payment(uuid,integer,date,text,text,boolean) to authenticated,service_role;
revoke all on function console_bulk_batch_brief(uuid) from public,anon,authenticated,service_role; grant execute on function console_bulk_batch_brief(uuid) to authenticated,service_role;
revoke all on function console_bulk_cancel_batch(uuid,text,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_cancel_batch(uuid,text,text) to authenticated,service_role;
revoke all on function console_bulk_complete(uuid,boolean,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_complete(uuid,boolean,text) to authenticated,service_role;
revoke all on function console_bulk_create(jsonb) from public,anon,authenticated,service_role; grant execute on function console_bulk_create(jsonb) to authenticated,service_role;
revoke all on function console_bulk_delete(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_delete(uuid,text) to authenticated,service_role;
revoke all on function console_bulk_due(uuid,integer) from public,anon,authenticated,service_role; grant execute on function console_bulk_due(uuid,integer) to authenticated,service_role;
revoke all on function console_bulk_due_at(uuid,timestamp with time zone) from public,anon,authenticated,service_role; grant execute on function console_bulk_due_at(uuid,timestamp with time zone) to authenticated,service_role;
revoke all on function console_bulk_extend(uuid,integer) from public,anon,authenticated,service_role; grant execute on function console_bulk_extend(uuid,integer) to authenticated,service_role;
revoke all on function console_bulk_files(uuid,timestamp with time zone) from public,anon,authenticated,service_role; grant execute on function console_bulk_files(uuid,timestamp with time zone) to authenticated,service_role;
revoke all on function console_bulk_list() from public,anon,authenticated,service_role; grant execute on function console_bulk_list() to authenticated,service_role;
revoke all on function console_bulk_mark_paid(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_mark_paid(uuid,text) to authenticated,service_role;
revoke all on function console_bulk_new_code(uuid) from public,anon,authenticated,service_role; grant execute on function console_bulk_new_code(uuid) to authenticated,service_role;
revoke all on function console_bulk_payment_delete(bigint,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_payment_delete(bigint,text) to authenticated,service_role;
revoke all on function console_bulk_people(uuid,jsonb,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_people(uuid,jsonb,text) to authenticated,service_role;
revoke all on function console_bulk_purge(bigint) from public,anon,authenticated,service_role; grant execute on function console_bulk_purge(bigint) to authenticated,service_role;
revoke all on function console_bulk_resend_aic(uuid) from public,anon,authenticated,service_role; grant execute on function console_bulk_resend_aic(uuid) to authenticated,service_role;
revoke all on function console_bulk_restore(bigint) from public,anon,authenticated,service_role; grant execute on function console_bulk_restore(bigint) to authenticated,service_role;
revoke all on function console_bulk_revoke(uuid) from public,anon,authenticated,service_role; grant execute on function console_bulk_revoke(uuid) to authenticated,service_role;
revoke all on function console_bulk_row_save(uuid,jsonb,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_row_save(uuid,jsonb,text) to authenticated,service_role;
revoke all on function console_bulk_set_expiry(uuid,timestamp with time zone) from public,anon,authenticated,service_role; grant execute on function console_bulk_set_expiry(uuid,timestamp with time zone) to authenticated,service_role;
revoke all on function console_bulk_settings(uuid,jsonb) from public,anon,authenticated,service_role; grant execute on function console_bulk_settings(uuid,jsonb) to authenticated,service_role;
revoke all on function console_bulk_summary() from public,anon,authenticated,service_role; grant execute on function console_bulk_summary() to authenticated,service_role;
revoke all on function console_bulk_unlock_row(uuid,integer,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_unlock_row(uuid,integer,text) to authenticated,service_role;
revoke all on function console_bulk_verify(bigint,boolean,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_verify(bigint,boolean,text) to authenticated,service_role;
revoke all on function console_bulk_withdraw(uuid,integer,text) from public,anon,authenticated,service_role; grant execute on function console_bulk_withdraw(uuid,integer,text) to authenticated,service_role;
revoke all on function console_cancel_submission(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_cancel_submission(uuid,text) to authenticated,service_role;
revoke all on function console_categories(text) from public,anon,authenticated,service_role; grant execute on function console_categories(text) to authenticated,service_role;
revoke all on function console_category_entries(integer) from public,anon,authenticated,service_role; grant execute on function console_category_entries(integer) to authenticated,service_role;
revoke all on function console_change_club(uuid,uuid,text) from public,anon,authenticated,service_role; grant execute on function console_change_club(uuid,uuid,text) to authenticated,service_role;
revoke all on function console_chat_messages(text,bigint) from public,anon,authenticated,service_role; grant execute on function console_chat_messages(text,bigint) to authenticated,service_role;
revoke all on function console_chat_rooms() from public,anon,authenticated,service_role; grant execute on function console_chat_rooms() to authenticated,service_role;
revoke all on function console_chat_send(text,text) from public,anon,authenticated,service_role; grant execute on function console_chat_send(text,text) to authenticated,service_role;
revoke all on function console_club_stats() from public,anon,authenticated,service_role; grant execute on function console_club_stats() to authenticated,service_role;
revoke all on function console_clubs() from public,anon,authenticated,service_role; grant execute on function console_clubs() to authenticated,service_role;
revoke all on function console_contacts() from public,anon,authenticated,service_role; grant execute on function console_contacts() to authenticated,service_role;
revoke all on function console_create_category(jsonb) from public,anon,authenticated,service_role; grant execute on function console_create_category(jsonb) to authenticated,service_role;
revoke all on function console_dashboard() from public,anon,authenticated,service_role; grant execute on function console_dashboard() to authenticated,service_role;
revoke all on function console_delete_athlete(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_delete_athlete(uuid,text) to authenticated,service_role;
revoke all on function console_delete_category(integer,text) from public,anon,authenticated,service_role; grant execute on function console_delete_category(integer,text) to authenticated,service_role;
revoke all on function console_delete_chat_message(bigint) from public,anon,authenticated,service_role; grant execute on function console_delete_chat_message(bigint) to authenticated,service_role;
revoke all on function console_delete_club(uuid) from public,anon,authenticated,service_role; grant execute on function console_delete_club(uuid) to authenticated,service_role;
revoke all on function console_delete_issue(bigint) from public,anon,authenticated,service_role; grant execute on function console_delete_issue(bigint) to authenticated,service_role;
revoke all on function console_delete_jury(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_delete_jury(uuid,text) to authenticated,service_role;
revoke all on function console_delete_score(uuid,text,text,uuid,text) from public,anon,authenticated,service_role; grant execute on function console_delete_score(uuid,text,text,uuid,text) to authenticated,service_role;
revoke all on function console_delete_session(integer) from public,anon,authenticated,service_role; grant execute on function console_delete_session(integer) to authenticated,service_role;
revoke all on function console_delete_submission(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_delete_submission(uuid,text) to authenticated,service_role;
revoke all on function console_draw_order(integer) from public,anon,authenticated,service_role; grant execute on function console_draw_order(integer) to authenticated,service_role;
revoke all on function console_faq() from public,anon,authenticated,service_role; grant execute on function console_faq() to authenticated,service_role;
revoke all on function console_faq_category_move(text,integer) from public,anon,authenticated,service_role; grant execute on function console_faq_category_move(text,integer) to authenticated,service_role;
revoke all on function console_faq_category_save(jsonb) from public,anon,authenticated,service_role; grant execute on function console_faq_category_save(jsonb) to authenticated,service_role;
revoke all on function console_faq_move(uuid,integer) from public,anon,authenticated,service_role; grant execute on function console_faq_move(uuid,integer) to authenticated,service_role;
revoke all on function console_faq_save(jsonb) from public,anon,authenticated,service_role; grant execute on function console_faq_save(jsonb) to authenticated,service_role;
revoke all on function console_faq_set_status(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_faq_set_status(uuid,text) to authenticated,service_role;
revoke all on function console_final_data() from public,anon,authenticated,service_role; grant execute on function console_final_data() to authenticated,service_role;
revoke all on function console_import_mutations(jsonb,text) from public,anon,authenticated,service_role; grant execute on function console_import_mutations(jsonb,text) to authenticated,service_role;
revoke all on function console_issue(bigint) from public,anon,authenticated,service_role; grant execute on function console_issue(bigint) to authenticated,service_role;
revoke all on function console_issue_comment(bigint,text) from public,anon,authenticated,service_role; grant execute on function console_issue_comment(bigint,text) to authenticated,service_role;
revoke all on function console_issue_create(jsonb) from public,anon,authenticated,service_role; grant execute on function console_issue_create(jsonb) to authenticated,service_role;
revoke all on function console_issue_status(bigint,text) from public,anon,authenticated,service_role; grant execute on function console_issue_status(bigint,text) to authenticated,service_role;
revoke all on function console_issues(jsonb) from public,anon,authenticated,service_role; grant execute on function console_issues(jsonb) to authenticated,service_role;
revoke all on function console_j_audit(text,text,integer) from public,anon,authenticated,service_role; grant execute on function console_j_audit(text,text,integer) to authenticated,service_role;
revoke all on function console_j_categories(boolean) from public,anon,authenticated,service_role; grant execute on function console_j_categories(boolean) to public,anon,authenticated,service_role;
revoke all on function console_j_club_notes() from public,anon,authenticated,service_role; grant execute on function console_j_club_notes() to public,anon,authenticated,service_role;
revoke all on function console_j_dns(uuid,boolean) from public,anon,authenticated,service_role; grant execute on function console_j_dns(uuid,boolean) to public,anon,authenticated,service_role;
revoke all on function console_j_log(integer) from public,anon,authenticated,service_role; grant execute on function console_j_log(integer) to authenticated,service_role;
revoke all on function console_j_medals() from public,anon,authenticated,service_role; grant execute on function console_j_medals() to authenticated,service_role;
revoke all on function console_j_mode_set(text) from public,anon,authenticated,service_role; grant execute on function console_j_mode_set(text) to public,anon,authenticated,service_role;
revoke all on function console_j_panel_save(jsonb) from public,anon,authenticated,service_role; grant execute on function console_j_panel_save(jsonb) to authenticated,service_role;
revoke all on function console_j_panels() from public,anon,authenticated,service_role; grant execute on function console_j_panels() to authenticated,service_role;
revoke all on function console_j_photos(uuid[]) from public,anon,authenticated,service_role; grant execute on function console_j_photos(uuid[]) to authenticated,service_role;
revoke all on function console_j_queue() from public,anon,authenticated,service_role; grant execute on function console_j_queue() to authenticated,service_role;
revoke all on function console_j_save(uuid,text,jsonb,text,text) from public,anon,authenticated,service_role; grant execute on function console_j_save(uuid,text,jsonb,text,text) to authenticated,service_role;
revoke all on function console_j_sheet(integer) from public,anon,authenticated,service_role; grant execute on function console_j_sheet(integer) to authenticated,service_role;
revoke all on function console_j_swap(uuid,uuid,text,text) from public,anon,authenticated,service_role; grant execute on function console_j_swap(uuid,uuid,text,text) to authenticated,service_role;
revoke all on function console_j_teams() from public,anon,authenticated,service_role; grant execute on function console_j_teams() to public,anon,authenticated,service_role;
revoke all on function console_juri_login(text,text) from public,anon,authenticated,service_role; grant execute on function console_juri_login(text,text) to authenticated,service_role;
revoke all on function console_juri_logout(boolean) from public,anon,authenticated,service_role; grant execute on function console_juri_logout(boolean) to authenticated,service_role;
revoke all on function console_juri_me() from public,anon,authenticated,service_role; grant execute on function console_juri_me() to authenticated,service_role;
revoke all on function console_juri_sim(boolean) from public,anon,authenticated,service_role; grant execute on function console_juri_sim(boolean) to authenticated,service_role;
revoke all on function console_juri_switch(text) from public,anon,authenticated,service_role; grant execute on function console_juri_switch(text) to authenticated,service_role;
revoke all on function console_jury_add(jsonb) from public,anon,authenticated,service_role; grant execute on function console_jury_add(jsonb) to authenticated,service_role;
revoke all on function console_jury_approve(uuid,jsonb) from public,anon,authenticated,service_role; grant execute on function console_jury_approve(uuid,jsonb) to authenticated,service_role;
revoke all on function console_jury_list(jsonb) from public,anon,authenticated,service_role; grant execute on function console_jury_list(jsonb) to authenticated,service_role;
revoke all on function console_jury_reject(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_jury_reject(uuid,text) to authenticated,service_role;
revoke all on function console_ledger(jsonb) from public,anon,authenticated,service_role; grant execute on function console_ledger(jsonb) to authenticated,service_role;
revoke all on function console_live_screen_save(jsonb) from public,anon,authenticated,service_role; grant execute on function console_live_screen_save(jsonb) to authenticated,service_role;
revoke all on function console_live_screens() from public,anon,authenticated,service_role; grant execute on function console_live_screens() to authenticated,service_role;
revoke all on function console_live_settings(jsonb) from public,anon,authenticated,service_role; grant execute on function console_live_settings(jsonb) to authenticated,service_role;
revoke all on function console_lock_scores(integer,boolean) from public,anon,authenticated,service_role; grant execute on function console_lock_scores(integer,boolean) to authenticated,service_role;
revoke all on function console_log_files_removed(integer,text) from public,anon,authenticated,service_role; grant execute on function console_log_files_removed(integer,text) to authenticated,service_role;
revoke all on function console_login(text) from public,anon,authenticated,service_role; grant execute on function console_login(text) to authenticated,service_role;
revoke all on function console_logout() from public,anon,authenticated,service_role; grant execute on function console_logout() to authenticated,service_role;
revoke all on function console_match_mutation(bigint,uuid,text) from public,anon,authenticated,service_role; grant execute on function console_match_mutation(bigint,uuid,text) to authenticated,service_role;
revoke all on function console_me() from public,anon,authenticated,service_role; grant execute on function console_me() to authenticated,service_role;
revoke all on function console_me_update(jsonb) from public,anon,authenticated,service_role; grant execute on function console_me_update(jsonb) to authenticated,service_role;
revoke all on function console_medal_table(boolean,boolean) from public,anon,authenticated,service_role; grant execute on function console_medal_table(boolean,boolean) to authenticated,service_role;
revoke all on function console_merge_category(integer,integer,uuid[],text,boolean) from public,anon,authenticated,service_role; grant execute on function console_merge_category(integer,integer,uuid[],text,boolean) to authenticated,service_role;
revoke all on function console_merge_club(uuid,uuid) from public,anon,authenticated,service_role; grant execute on function console_merge_club(uuid,uuid) to authenticated,service_role;
revoke all on function console_move_entry(uuid,integer,text) from public,anon,authenticated,service_role; grant execute on function console_move_entry(uuid,integer,text) to authenticated,service_role;
revoke all on function console_music(jsonb) from public,anon,authenticated,service_role; grant execute on function console_music(jsonb) to authenticated,service_role;
revoke all on function console_music_act(uuid,text,text,text) from public,anon,authenticated,service_role; grant execute on function console_music_act(uuid,text,text,text) to authenticated,service_role;
revoke all on function console_music_check(uuid,boolean,text) from public,anon,authenticated,service_role; grant execute on function console_music_check(uuid,boolean,text) to authenticated,service_role;
revoke all on function console_music_photos(uuid[]) from public,anon,authenticated,service_role; grant execute on function console_music_photos(uuid[]) to authenticated,service_role;
revoke all on function console_music_queue(date) from public,anon,authenticated,service_role; grant execute on function console_music_queue(date) to authenticated,service_role;
revoke all on function console_music_replace(uuid,text,text,text,integer,text) from public,anon,authenticated,service_role; grant execute on function console_music_replace(uuid,text,text,text,integer,text) to authenticated,service_role;
revoke all on function console_new_email_secret() from public,anon,authenticated,service_role; grant execute on function console_new_email_secret() to authenticated,service_role;
revoke all on function console_nominative(text,uuid) from public,anon,authenticated,service_role; grant execute on function console_nominative(text,uuid) to authenticated,service_role;
revoke all on function console_orphan_files() from public,anon,authenticated,service_role; grant execute on function console_orphan_files() to authenticated,service_role;
revoke all on function console_outbox() from public,anon,authenticated,service_role; grant execute on function console_outbox() to authenticated,service_role;
revoke all on function console_outbox_retry(bigint) from public,anon,authenticated,service_role; grant execute on function console_outbox_retry(bigint) to authenticated,service_role;
revoke all on function console_partner_lead_delete(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_partner_lead_delete(uuid,text) to authenticated,service_role;
revoke all on function console_partner_lead_update(uuid,text,text) from public,anon,authenticated,service_role; grant execute on function console_partner_lead_update(uuid,text,text) to authenticated,service_role;
revoke all on function console_partner_leads() from public,anon,authenticated,service_role; grant execute on function console_partner_leads() to authenticated,service_role;
revoke all on function console_pm_archive(text,uuid) from public,anon,authenticated,service_role; grant execute on function console_pm_archive(text,uuid) to authenticated,service_role;
revoke all on function console_pm_finance() from public,anon,authenticated,service_role; grant execute on function console_pm_finance() to authenticated,service_role;
revoke all on function console_pm_import(jsonb) from public,anon,authenticated,service_role; grant execute on function console_pm_import(jsonb) to authenticated,service_role;
revoke all on function console_pm_overview() from public,anon,authenticated,service_role; grant execute on function console_pm_overview() to authenticated,service_role;
revoke all on function console_pm_save(text,jsonb) from public,anon,authenticated,service_role; grant execute on function console_pm_save(text,jsonb) to authenticated,service_role;
revoke all on function console_pm_toggle(boolean) from public,anon,authenticated,service_role; grant execute on function console_pm_toggle(boolean) to authenticated,service_role;
revoke all on function console_publish_results(integer,boolean) from public,anon,authenticated,service_role; grant execute on function console_publish_results(integer,boolean) to authenticated,service_role;
revoke all on function console_publish_startlist(integer,boolean) from public,anon,authenticated,service_role; grant execute on function console_publish_startlist(integer,boolean) to authenticated,service_role;
revoke all on function console_reg_control() from public,anon,authenticated,service_role; grant execute on function console_reg_control() to authenticated,service_role;
revoke all on function console_reg_control_save(jsonb) from public,anon,authenticated,service_role; grant execute on function console_reg_control_save(jsonb) to authenticated,service_role;
revoke all on function console_remove_entry(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_remove_entry(uuid,text) to authenticated,service_role;
revoke all on function console_report() from public,anon,authenticated,service_role; grant execute on function console_report() to authenticated,service_role;
revoke all on function console_resend_email(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_resend_email(uuid,text) to authenticated,service_role;
revoke all on function console_results(integer) from public,anon,authenticated,service_role; grant execute on function console_results(integer) to authenticated,service_role;
revoke all on function console_rg_live(uuid) from public,anon,authenticated,service_role; grant execute on function console_rg_live(uuid) to authenticated,service_role;
revoke all on function console_roster_copy(integer,integer) from public,anon,authenticated,service_role; grant execute on function console_roster_copy(integer,integer) to authenticated,service_role;
revoke all on function console_roster_get(integer) from public,anon,authenticated,service_role; grant execute on function console_roster_get(integer) to authenticated,service_role;
revoke all on function console_roster_save(integer,jsonb) from public,anon,authenticated,service_role; grant execute on function console_roster_save(integer,jsonb) to authenticated,service_role;
revoke all on function console_roster_sessions() from public,anon,authenticated,service_role; grant execute on function console_roster_sessions() to authenticated,service_role;
revoke all on function console_rules() from public,anon,authenticated,service_role; grant execute on function console_rules() to authenticated,service_role;
revoke all on function console_save_club(jsonb) from public,anon,authenticated,service_role; grant execute on function console_save_club(jsonb) to authenticated,service_role;
revoke all on function console_save_rules(jsonb) from public,anon,authenticated,service_role; grant execute on function console_save_rules(jsonb) to authenticated,service_role;
revoke all on function console_save_score(uuid,text,text,numeric,text) from public,anon,authenticated,service_role; grant execute on function console_save_score(uuid,text,text,numeric,text) to authenticated,service_role;
revoke all on function console_save_session(jsonb) from public,anon,authenticated,service_role; grant execute on function console_save_session(jsonb) to authenticated,service_role;
revoke all on function console_save_setting(text,jsonb) from public,anon,authenticated,service_role; grant execute on function console_save_setting(text,jsonb) to authenticated,service_role;
revoke all on function console_save_startlist(integer,jsonb) from public,anon,authenticated,service_role; grant execute on function console_save_startlist(integer,jsonb) to authenticated,service_role;
revoke all on function console_score_log(jsonb) from public,anon,authenticated,service_role; grant execute on function console_score_log(jsonb) to authenticated,service_role;
revoke all on function console_score_sheet(integer) from public,anon,authenticated,service_role; grant execute on function console_score_sheet(integer) to authenticated,service_role;
revoke all on function console_sessions(text) from public,anon,authenticated,service_role; grant execute on function console_sessions(text) to authenticated,service_role;
revoke all on function console_set_athletes_directory(text) from public,anon,authenticated,service_role; grant execute on function console_set_athletes_directory(text) to authenticated,service_role;
revoke all on function console_set_entry_status(uuid,text,text) from public,anon,authenticated,service_role; grant execute on function console_set_entry_status(uuid,text,text) to authenticated,service_role;
revoke all on function console_set_music(uuid,jsonb,text) from public,anon,authenticated,service_role; grant execute on function console_set_music(uuid,jsonb,text) to authenticated,service_role;
revoke all on function console_set_priangan(uuid,boolean,text) from public,anon,authenticated,service_role; grant execute on function console_set_priangan(uuid,boolean,text) to authenticated,service_role;
revoke all on function console_settings() from public,anon,authenticated,service_role; grant execute on function console_settings() to authenticated,service_role;
revoke all on function console_sim_draw(integer) from public,anon,authenticated,service_role; grant execute on function console_sim_draw(integer) to authenticated,service_role;
revoke all on function console_sim_startlist_save(integer,jsonb) from public,anon,authenticated,service_role; grant execute on function console_sim_startlist_save(integer,jsonb) to authenticated,service_role;
revoke all on function console_sim_wipe() from public,anon,authenticated,service_role; grant execute on function console_sim_wipe() to authenticated,service_role;
revoke all on function console_staff_create(jsonb) from public,anon,authenticated,service_role; grant execute on function console_staff_create(jsonb) to authenticated,service_role;
revoke all on function console_staff_delete(uuid) from public,anon,authenticated,service_role; grant execute on function console_staff_delete(uuid) to authenticated,service_role;
revoke all on function console_staff_list() from public,anon,authenticated,service_role; grant execute on function console_staff_list() to authenticated,service_role;
revoke all on function console_staff_new_code(uuid) from public,anon,authenticated,service_role; grant execute on function console_staff_new_code(uuid) to authenticated,service_role;
revoke all on function console_staff_update(uuid,jsonb) from public,anon,authenticated,service_role; grant execute on function console_staff_update(uuid,jsonb) to authenticated,service_role;
revoke all on function console_startlist(integer) from public,anon,authenticated,service_role; grant execute on function console_startlist(integer) to authenticated,service_role;
revoke all on function console_submission(uuid) from public,anon,authenticated,service_role; grant execute on function console_submission(uuid) to authenticated,service_role;
revoke all on function console_submissions(jsonb) from public,anon,authenticated,service_role; grant execute on function console_submissions(jsonb) to authenticated,service_role;
revoke all on function console_td_confirm(integer,text) from public,anon,authenticated,service_role; grant execute on function console_td_confirm(integer,text) to authenticated,service_role;
revoke all on function console_td_results(integer) from public,anon,authenticated,service_role; grant execute on function console_td_results(integer) to authenticated,service_role;
revoke all on function console_team_candidates(uuid) from public,anon,authenticated,service_role; grant execute on function console_team_candidates(uuid) to authenticated,service_role;
revoke all on function console_team_delete(uuid,text) from public,anon,authenticated,service_role; grant execute on function console_team_delete(uuid,text) to authenticated,service_role;
revoke all on function console_team_member(uuid,uuid,boolean,text) from public,anon,authenticated,service_role; grant execute on function console_team_member(uuid,uuid,boolean,text) to authenticated,service_role;
revoke all on function console_team_publish(text,text,boolean) from public,anon,authenticated,service_role; grant execute on function console_team_publish(text,text,boolean) to authenticated,service_role;
revoke all on function console_team_save(uuid,uuid,text,text,text) from public,anon,authenticated,service_role; grant execute on function console_team_save(uuid,uuid,text,text,text) to authenticated,service_role;
revoke all on function console_teams(text) from public,anon,authenticated,service_role; grant execute on function console_teams(text) to authenticated,service_role;
revoke all on function console_unread() from public,anon,authenticated,service_role; grant execute on function console_unread() to authenticated,service_role;
revoke all on function console_update_athlete(uuid,jsonb,text) from public,anon,authenticated,service_role; grant execute on function console_update_athlete(uuid,jsonb,text) to authenticated,service_role;
revoke all on function console_update_category(integer,jsonb) from public,anon,authenticated,service_role; grant execute on function console_update_category(integer,jsonb) to authenticated,service_role;
revoke all on function console_update_contact(uuid,jsonb,text) from public,anon,authenticated,service_role; grant execute on function console_update_contact(uuid,jsonb,text) to authenticated,service_role;
revoke all on function console_update_discipline(text,jsonb) from public,anon,authenticated,service_role; grant execute on function console_update_discipline(text,jsonb) to authenticated,service_role;
revoke all on function console_verify_doc(uuid,boolean,text) from public,anon,authenticated,service_role; grant execute on function console_verify_doc(uuid,boolean,text) to authenticated,service_role;
revoke all on function console_verify_payment(uuid,boolean,text,integer) from public,anon,authenticated,service_role; grant execute on function console_verify_payment(uuid,boolean,text,integer) to authenticated,service_role;
revoke all on function console_wa() from public,anon,authenticated,service_role; grant execute on function console_wa() to authenticated,service_role;
revoke all on function console_wa_save(jsonb) from public,anon,authenticated,service_role; grant execute on function console_wa_save(jsonb) to authenticated,service_role;
revoke all on function console_wa_settings(jsonb) from public,anon,authenticated,service_role; grant execute on function console_wa_settings(jsonb) to authenticated,service_role;
revoke all on function console_wa_test(uuid) from public,anon,authenticated,service_role; grant execute on function console_wa_test(uuid) to authenticated,service_role;
revoke all on function jo_foto_photo(text) from public,anon,authenticated,service_role; grant execute on function jo_foto_photo(text) to public,anon,authenticated,service_role;
revoke all on function jo_hasil_photo(text) from public,anon,authenticated,service_role; grant execute on function jo_hasil_photo(text) to anon,authenticated,service_role;
revoke all on function jo_is_staff(text[]) from public,anon,authenticated,service_role; grant execute on function jo_is_staff(text[]) to authenticated,service_role;
revoke all on function jo_live_photo(text) from public,anon,authenticated,service_role; grant execute on function jo_live_photo(text) to anon,authenticated,service_role;
revoke all on function music_job_claim(text,integer) from public,anon,authenticated,service_role; grant execute on function music_job_claim(text,integer) to service_role;
revoke all on function music_job_save(text,uuid,text,text,text,text,integer,text,text,jsonb) from public,anon,authenticated,service_role; grant execute on function music_job_save(text,uuid,text,text,text,text,integer,text,text,jsonb) to service_role;
revoke all on function outbox_claim(text,integer) from public,anon,authenticated,service_role; grant execute on function outbox_claim(text,integer) to anon,authenticated,service_role;
revoke all on function outbox_report(text,jsonb) from public,anon,authenticated,service_role; grant execute on function outbox_report(text,jsonb) to anon,authenticated,service_role;
revoke all on function public_athlete_detail(text,uuid) from public,anon,authenticated,service_role; grant execute on function public_athlete_detail(text,uuid) to anon,authenticated,service_role;
revoke all on function public_athletes(jsonb) from public,anon,authenticated,service_role; grant execute on function public_athletes(jsonb) to anon,authenticated,service_role;
revoke all on function public_athletes_filters() from public,anon,authenticated,service_role; grant execute on function public_athletes_filters() to anon,authenticated,service_role;
revoke all on function public_athletes_open() from public,anon,authenticated,service_role; grant execute on function public_athletes_open() to anon,authenticated,service_role;
revoke all on function public_attach_proof(text,text,text) from public,anon,authenticated,service_role; grant execute on function public_attach_proof(text,text,text) to anon,authenticated,service_role;
revoke all on function public_bulk_cancel_batch(text,text,uuid,text,text) from public,anon,authenticated,service_role; grant execute on function public_bulk_cancel_batch(text,text,uuid,text,text) to anon,authenticated,service_role;
revoke all on function public_bulk_files(text,text,jsonb) from public,anon,authenticated,service_role; grant execute on function public_bulk_files(text,text,jsonb) to anon,authenticated,service_role;
revoke all on function public_bulk_info() from public,anon,authenticated,service_role; grant execute on function public_bulk_info() to anon,authenticated,service_role;
revoke all on function public_bulk_open(text) from public,anon,authenticated,service_role; grant execute on function public_bulk_open(text) to anon,authenticated,service_role;
revoke all on function public_bulk_pay(text,text,uuid,integer,date,text) from public,anon,authenticated,service_role; grant execute on function public_bulk_pay(text,text,uuid,integer,date,text) to anon,authenticated,service_role;
revoke all on function public_bulk_save(text,text,jsonb) from public,anon,authenticated,service_role; grant execute on function public_bulk_save(text,text,jsonb) to anon,authenticated,service_role;
revoke all on function public_bulk_setup(text,text,jsonb) from public,anon,authenticated,service_role; grant execute on function public_bulk_setup(text,text,jsonb) to anon,authenticated,service_role;
revoke all on function public_bulk_sheet(text,text,timestamp with time zone) from public,anon,authenticated,service_role; grant execute on function public_bulk_sheet(text,text,timestamp with time zone) to anon,authenticated,service_role;
revoke all on function public_bulk_submit(text,text,integer[],jsonb,text) from public,anon,authenticated,service_role; grant execute on function public_bulk_submit(text,text,integer[],jsonb,text) to anon,authenticated,service_role;
revoke all on function public_bulk_thumb(text,text,integer) from public,anon,authenticated,service_role; grant execute on function public_bulk_thumb(text,text,integer) to anon,authenticated,service_role;
revoke all on function public_bulk_withdraw(text,text,integer,text) from public,anon,authenticated,service_role; grant execute on function public_bulk_withdraw(text,text,integer,text) to anon,authenticated,service_role;
revoke all on function public_check_eligibility(jsonb) from public,anon,authenticated,service_role; grant execute on function public_check_eligibility(jsonb) to anon,authenticated,service_role;
revoke all on function public_config() from public,anon,authenticated,service_role; grant execute on function public_config() to anon,authenticated,service_role;
revoke all on function public_faq() from public,anon,authenticated,service_role; grant execute on function public_faq() to anon,authenticated,service_role;
revoke all on function public_faq_count() from public,anon,authenticated,service_role; grant execute on function public_faq_count() to anon,authenticated,service_role;
revoke all on function public_foto_feed() from public,anon,authenticated,service_role; grant execute on function public_foto_feed() to public,anon,authenticated,service_role;
revoke all on function public_get_submission(text,text) from public,anon,authenticated,service_role; grant execute on function public_get_submission(text,text) to anon,authenticated,service_role;
revoke all on function public_jury_apply(jsonb) from public,anon,authenticated,service_role; grant execute on function public_jury_apply(jsonb) to anon,authenticated,service_role;
revoke all on function public_live_feed(text,text,integer,text,text) from public,anon,authenticated,service_role; grant execute on function public_live_feed(text,text,integer,text,text) to public,anon,authenticated,service_role;
revoke all on function public_live_leave(text) from public,anon,authenticated,service_role; grant execute on function public_live_leave(text) to public,anon,authenticated,service_role;
revoke all on function public_live_thumbs(uuid[]) from public,anon,authenticated,service_role; grant execute on function public_live_thumbs(uuid[]) to public,anon,authenticated,service_role;
revoke all on function public_live_ver(text) from public,anon,authenticated,service_role; grant execute on function public_live_ver(text) to anon,authenticated,service_role;
revoke all on function public_medal_table(boolean) from public,anon,authenticated,service_role; grant execute on function public_medal_table(boolean) to anon,authenticated,service_role;
revoke all on function public_music_lookup(text,text) from public,anon,authenticated,service_role; grant execute on function public_music_lookup(text,text) to anon,authenticated,service_role;
revoke all on function public_music_set(text,text,uuid,jsonb) from public,anon,authenticated,service_role; grant execute on function public_music_set(text,text,uuid,jsonb) to anon,authenticated,service_role;
revoke all on function public_partner_lead(jsonb) from public,anon,authenticated,service_role; grant execute on function public_partner_lead(jsonb) to anon,authenticated,service_role;
revoke all on function public_pulih_list() from public,anon,authenticated,service_role; grant execute on function public_pulih_list() to public,anon,authenticated,service_role;
revoke all on function public_register(jsonb) from public,anon,authenticated,service_role; grant execute on function public_register(jsonb) to service_role;
revoke all on function public_resend_link(text,text) from public,anon,authenticated,service_role; grant execute on function public_resend_link(text,text) to anon,authenticated,service_role;
revoke all on function public_result_bio(uuid) from public,anon,authenticated,service_role; grant execute on function public_result_bio(uuid) to anon,authenticated,service_role;
revoke all on function public_result_thumbs(uuid[]) from public,anon,authenticated,service_role; grant execute on function public_result_thumbs(uuid[]) to anon,authenticated,service_role;
revoke all on function public_results(text) from public,anon,authenticated,service_role; grant execute on function public_results(text) to anon,authenticated,service_role;
revoke all on function public_rg_tv(text) from public,anon,authenticated,service_role; grant execute on function public_rg_tv(text) to public,anon,authenticated,service_role;
revoke all on function public_rg_tv_photo(text,uuid) from public,anon,authenticated,service_role; grant execute on function public_rg_tv_photo(text,uuid) to public,anon,authenticated,service_role;
revoke all on function public_rules() from public,anon,authenticated,service_role; grant execute on function public_rules() to anon,authenticated,service_role;
revoke all on function public_site_notice() from public,anon,authenticated,service_role; grant execute on function public_site_notice() to anon,authenticated,service_role;
revoke all on function public_special_list(text) from public,anon,authenticated,service_role; grant execute on function public_special_list(text) to public,anon,authenticated,service_role;
revoke all on function public_startlist(text) from public,anon,authenticated,service_role; grant execute on function public_startlist(text) to anon,authenticated,service_role;
revoke all on function public_startlist_sessions(text) from public,anon,authenticated,service_role; grant execute on function public_startlist_sessions(text) to anon,authenticated,service_role;
revoke all on function public_stats() from public,anon,authenticated,service_role; grant execute on function public_stats() to anon,authenticated,service_role;
revoke all on function public_team_check(jsonb) from public,anon,authenticated,service_role; grant execute on function public_team_check(jsonb) to anon,authenticated,service_role;
revoke all on function public_team_results(text) from public,anon,authenticated,service_role; grant execute on function public_team_results(text) to anon,authenticated,service_role;
revoke all on function public_verify(text) from public,anon,authenticated,service_role; grant execute on function public_verify(text) to anon,authenticated,service_role;
revoke all on function register_verified(jsonb,uuid) from public,anon,authenticated,service_role; grant execute on function register_verified(jsonb,uuid) to service_role;
revoke all on function resend_link_verified(text,text,uuid) from public,anon,authenticated,service_role; grant execute on function resend_link_verified(text,text,uuid) to service_role;
revoke all on function turnstile_enabled() from public,anon,authenticated,service_role; grant execute on function turnstile_enabled() to service_role;
revoke all on function wa_claim(text,integer) from public,anon,authenticated,service_role; grant execute on function wa_claim(text,integer) to anon,authenticated,service_role;
revoke all on function wa_report(text,jsonb) from public,anon,authenticated,service_role; grant execute on function wa_report(text,jsonb) to anon,authenticated,service_role;

-- ====================================================================
-- Tempat berkas
-- ====================================================================
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types) values ('bukti','bukti','f','5242880','{image/jpeg,image/png,image/webp,application/pdf}') on conflict (id) do nothing;
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types) values ('dokumen','dokumen','f','5242880','{image/jpeg,image/png,image/webp,application/pdf}') on conflict (id) do nothing;
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types) values ('musik','musik','f','26214400','{audio/mpeg,audio/mp3,audio/mp4,audio/x-m4a,audio/aac,audio/wav,audio/x-wav,audio/wave,audio/ogg,audio/webm,application/octet-stream}') on conflict (id) do nothing;
insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types) values ('publik','publik','t','5242880','{image/jpeg,image/png,image/webp,image/svg+xml}') on conflict (id) do nothing;

-- ====================================================================
-- Izin berkas
-- ====================================================================
create policy "jo: baca unggahan sendiri" on storage.objects as PERMISSIVE for SELECT to authenticated using (((bucket_id = ANY (ARRAY['dokumen'::text, 'bukti'::text])) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
create policy "jo: hasil baca pas foto" on storage.objects as PERMISSIVE for SELECT to anon,authenticated using (((bucket_id = 'dokumen'::text) AND jo_hasil_photo(name)));
create policy "jo: live baca pas foto" on storage.objects as PERMISSIVE for SELECT to anon,authenticated using (((bucket_id = 'dokumen'::text) AND jo_live_photo(name)));
create policy "jo: mode foto baca pas foto" on storage.objects as PERMISSIVE for SELECT to anon,authenticated using (((bucket_id = 'dokumen'::text) AND jo_foto_photo(name)));
create policy "jo: musik baca" on storage.objects as PERMISSIVE for SELECT to authenticated using (((bucket_id = 'musik'::text) AND jo_is_staff(ARRAY['owner'::text, 'superadmin'::text, 'admin'::text, 'td'::text, 'operator'::text])));
create policy "jo: musik unggah" on storage.objects as PERMISSIVE for INSERT to authenticated with check (((bucket_id = 'musik'::text) AND ((storage.foldername(name))[1] = 'ganti'::text) AND jo_is_staff(ARRAY['owner'::text, 'superadmin'::text, 'admin'::text, 'td'::text, 'operator'::text])));
create policy "jo: panitia baca dokumen" on storage.objects as PERMISSIVE for SELECT to authenticated using (((bucket_id = ANY (ARRAY['dokumen'::text, 'bukti'::text])) AND jo_is_staff(ARRAY['owner'::text, 'superadmin'::text, 'admin'::text])));
create policy "jo: superadmin baca publik" on storage.objects as PERMISSIVE for SELECT to authenticated using (((bucket_id = 'publik'::text) AND jo_is_staff(ARRAY['owner'::text, 'superadmin'::text])));
create policy "jo: superadmin hapus berkas" on storage.objects as PERMISSIVE for DELETE to authenticated using (((bucket_id = ANY (ARRAY['dokumen'::text, 'bukti'::text])) AND jo_is_staff(ARRAY['owner'::text, 'superadmin'::text])));
create policy "jo: superadmin unggah publik" on storage.objects as PERMISSIVE for INSERT to authenticated with check (((bucket_id = 'publik'::text) AND jo_is_staff(ARRAY['owner'::text, 'superadmin'::text])));
create policy "jo: unggah ke folder sendiri" on storage.objects as PERMISSIVE for INSERT to authenticated with check (((bucket_id = ANY (ARRAY['dokumen'::text, 'bukti'::text])) AND ((storage.foldername(name))[1] = (auth.uid())::text)));

commit;
