-- =====================================================================
--  04/12/2026 — Pendaftaran & Data atlet: lebih cepat, dimuat per 100, bisa diurutkan
--  1) jo.athlete_docs_missing_r tanpa "set search_path": sekitar 30x lebih cepat
--     (fungsi ini dipanggil sekali per atlet; console_submissions sempat kena batas 8 detik).
--  2) console_submissions & console_athletes menerima p_filter:
--       limit  : jumlah baris per muatan (mis. 100). Bila ada, hasilnya {rows, total}.
--                Tanpa limit, hasilnya tetap larik seperti dulu (dipakai Unduh Excel dan cek aturan).
--       offset : mulai dari baris ke berapa
--       sort   : Pendaftaran: baru (default) | lama | klub | total
--                Data atlet : nomor (default) | baru | lama | nama | klub
--     Kolom berat (nama atlet, cek aturan, cek berkas) hanya dihitung untuk baris yang dikirim.
--  Aman diulang.
-- =====================================================================

create or replace function jo.athlete_docs_missing_r(a jo.athletes, docs jsonb) returns text[]
language sql immutable as $$
  select coalesce(array_agg(v.lbl order by v.ord), '{}') from (values
      (1, 'akte', 'Akte Kelahiran', a.akte_path), (2, 'passport', 'Paspor', a.passport_path), (3, 'ktp', 'KTP', a.ktp_path),
      (4, 'ijazah', 'Ijazah', a.ijazah_path), (5, 'bpjs', 'BPJS Ketenagakerjaan', a.bpjs_path), (6, 'photo', 'Pas foto', a.photo_path)) v(ord, k, lbl, p)
   where docs->(case when a.nationality = 'WNA' then 'WNA' else 'WNI' end)->>v.k = 'wajib'
     and coalesce(v.p, '') = ''
$$;

create or replace function public.console_submissions(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql security definer set search_path = '' as $$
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
end $$;

create or replace function public.console_athletes(p_filter jsonb default '{}'::jsonb) returns jsonb
language plpgsql security definer set search_path = '' as $$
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
end $$;
