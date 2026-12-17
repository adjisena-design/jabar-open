-- 17 Des 2026 (keputusan PM): medali per alat Ritmik resmi.
--   KU 5-6, 7-8, 9-10, 11-12 (Profesional, Amatir, Priangan): festival, 50% teratas emas, 30% perak, 20% perunggu
--     dari atlet yang bernilai di alat itu (batas dibulatkan kumulatif; seri di batas = medali yang sama).
--   Junior: medali per alat peringkat 1-3. Serba bisa semua kategori tetap peringkat 1-3 (kompetisi).
-- medal_rule.app_split = [50,30,20] dibaca jo.category_results. Aman dijalankan ulang.
do $mig$
declare d text := pg_get_functiondef('jo.category_results(integer)'::regprocedure);
  a1 text := 'fig boolean;'; b1 text := 'fig boolean; sg numeric; sp numeric;';
  a2 text := 'art := c.discipline in (''MAG'',''WAG'');';
  b2 text := 'sg := (c.medal_rule->''app_split''->>0)::numeric; sp := sg + (c.medal_rule->''app_split''->>1)::numeric;  -- festival per alat (Ritmik KU)
  art := c.discipline in (''MAG'',''WAG'');';
  a3 text := 'select id, app, score, arank, je, jd, aas, aje, ajd,';
  b3 text := 'select id, app, score, arank, je, jd, aas, aje, ajd,
      count(*) filter (where score is not null and not tonly) over (partition by app) as n_app,';
  a4 text := 'case when app_med then coalesce(';
  b4 text := 'case when app_med and sg is not null then coalesce(jsonb_object_agg(app, case when award <= round(n_app * sg / 100) then ''emas'' when award <= round(n_app * sp / 100) then ''perak'' else ''perunggu'' end) filter (where award is not null), ''{}''::jsonb)
           when app_med then coalesce(';
begin
  if d not like '%app_split%' then
    if (length(d) - length(replace(d, a1, ''))) / length(a1) <> 1 or (length(d) - length(replace(d, a2, ''))) / length(a2) <> 1
       or (length(d) - length(replace(d, a3, ''))) / length(a3) <> 1 or (length(d) - length(replace(d, a4, ''))) / length(a4) <> 1 then
      raise exception 'category_results berbeda dari yang diharapkan; tidak diubah';
    end if;
    execute replace(replace(replace(replace(d, a1, b1), a2, b2), a3, b3), a4, b4);
  end if;
  update jo.categories set medal_rule = medal_rule || '{"apparatus_medals":true,"app_split":[50,30,20]}'::jsonb where discipline = 'RG' and code !~ '-JR$';
  update jo.categories set medal_rule = (medal_rule - 'app_split') || '{"apparatus_medals":true}'::jsonb where discipline = 'RG' and code ~ '-JR$';
end $mig$;
