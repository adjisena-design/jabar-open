-- 12 Des 2026 malam (lembar aturan penilaian dari PM): WAG Level 1-6 dan MAG Level 1-4 = D (10,00) - E - Penalti.
-- WAG L1-3 dan MAG L1-2 sudah festival; tambahkan WAG L4-A, L4-B, L5-A, L5-B, L6-B, MAG L3, MAG L4.
-- WAG Pre Junior/Junior dan MAG Junior tetap D + rerata E (E1+E2)/2 - Penalti; Lompat 2 lompatan dirata-rata;
-- serba bisa FIG tetap memakai Lompatan 1 (keputusan PM 12 Des). Beregu tetap 4 total serba bisa terbaik.
insert into jo.judge_panels (discipline, category_id, apparatus, slots, e_mode, e_base, runs, sheet, updated_at)
select c.discipline, c.id, null, '[{"key":"E","comp":"E","label":"E"},{"key":"PEN","comp":"PEN","label":"Penalti"}]'::jsonb, 'score', 10, 1, 'festival', now()
  from jo.categories c
 where c.active and c.code in ('WAG-L4-A','WAG-L4-B','WAG-L5-A','WAG-L5-B','WAG-L6-B','MAG-L3','MAG-L4')
   and not exists (select 1 from jo.judge_panels p where p.category_id = c.id and p.apparatus is null);
