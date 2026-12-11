-- 11 Des 2026 (migrasi live_tampilan_v3): Public Live View versi 3
-- * live_display + 'reveal' (bool, default true), 'reveal_secs' (3-15, default 6), 'watch' (tautan tonton YouTube/Instagram)
--   Kunci yang tidak dikirim konsol tetap memakai nilai lama (konsol versi lama tidak menghapusnya).
-- * public_live_feed: halaman penuh/jeda ikut membawa 'watch' supaya penonton bisa pindah ke siaran.
do $$
declare def text;
begin
  def := pg_get_functiondef('public.console_live_settings(jsonb)'::regprocedure);
  if position('''reveal_secs''' in def) = 0 then
    def := replace(def,
      $a$'page_secs', least(greatest(coalesce(nullif(d->>'page_secs','')::integer, 8), 4), 60));$a$,
      $b$'page_secs', least(greatest(coalesce(nullif(d->>'page_secs','')::integer, 8), 4), 60),
      'reveal', case when d ? 'reveal' then coalesce((d->>'reveal')::boolean, true) else coalesce((cur->>'reveal')::boolean, true) end,
      'reveal_secs', least(greatest(coalesce(nullif(case when d ? 'reveal_secs' then d->>'reveal_secs' else cur->>'reveal_secs' end, '')::integer, 6), 3), 15),
      'watch', left(trim(coalesce(case when d ? 'watch' then d->>'watch' else cur->>'watch' end, '')), 400));$b$);
    execute def;
  end if;

  def := pg_get_functiondef('public.public_live_feed(text,text,integer,text,text)'::regprocedure);
  if position('''watch''' in def) = 0 then
    def := replace(def, $a$return jsonb_build_object('paused', true);$a$,
      $b$return jsonb_build_object('paused', true, 'watch', coalesce(jo.setting('live_display')->>'watch', ''));$b$);
    def := replace(def, $a$return seat || jsonb_build_object('full', true);$a$,
      $b$return seat || jsonb_build_object('full', true, 'watch', coalesce(jo.setting('live_display')->>'watch', ''));$b$);
    execute def;
  end if;
end $$;

update jo.settings set value = value || '{"reveal":true,"reveal_secs":6,"watch":""}'::jsonb
 where key = 'live_display' and not (value ? 'reveal');
