-- =====================================================================
--  04/12/2026 — Konsol juri: nilai tidak bisa dikirim / diverifikasi / dikoreksi
--  selama kotak D, E, atau A masih kosong (Pen boleh kosong).
--  Rerata manual menggantikan kotak E lompatan itu; Nilai Akhir manual menggantikan
--  semua kotak lompatan itu (keduanya tetap tercatat sebagai isian manual).
--  Sebelumnya lembar setengah terisi tetap punya "total" (mis. hanya D = 4,500).
--  Sudah diterapkan ke database 04/12/2026. Aman diulang.
-- =====================================================================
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
