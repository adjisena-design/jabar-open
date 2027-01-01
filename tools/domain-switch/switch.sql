-- Dijalankan pada hari pindah domain, SETELAH situs baru terbuka lewat https. Bukan migrasi otomatis.
-- Mengubah pengaturan dan FAQ di database; tidak menyentuh data peserta.
begin;

update jo.settings
   set value = replace(value::text, 'gimnastikjabaropen2026.com', 'gimnastikjabar.or.id')::jsonb, updated_at = now()
 where key in ('site_url', 'live_ticker', 'rg_ticker') and value::text like '%gimnastikjabaropen2026.com%';

update jo.settings set value = '"info@gimnastikjabar.or.id"'::jsonb, updated_at = now()
 where key = 'contact_email' and value = '"jabaropen2026@gmail.com"'::jsonb;

update jo.faq_items
   set a_id = replace(a_id, 'jabaropen2026@gmail.com', 'info@gimnastikjabar.or.id'),
       a_en = replace(a_en, 'jabaropen2026@gmail.com', 'info@gimnastikjabar.or.id'), updated_at = now()
 where concat(a_id, a_en) like '%jabaropen2026@gmail.com%';

-- Salinan siap pakai live view dan halaman publik masih memuat teks lama: paksa dibuat ulang.
update jo.live_cache set at = '-infinity' where feed::text like '%gimnastikjabaropen2026.com%';
update jo.pub_cache set at = '-infinity' where val::text ~ 'gimnastikjabaropen2026|jabaropen2026@';

-- Hanya nilai cadangan yang berubah; nilai utama tetap dari pengaturan site_url.
create or replace function jo.site_url() returns text
language sql stable set search_path = '' as $$
  select rtrim(coalesce(jo.setting_text('site_url'), 'https://gimnastikjabar.or.id/'), '/') || '/'
$$;

-- Harus: https://gimnastikjabar.or.id/ | info@gimnastikjabar.or.id | 0 | 0
select jo.site_url(), jo.setting_text('contact_email'),
       (select count(*) from jo.settings where value::text ~ 'gimnastikjabaropen2026\.com|jabaropen2026@'),
       (select count(*) from jo.faq_items where concat(a_id, a_en) ~ 'gimnastikjabaropen2026\.com|jabaropen2026@');

commit;

-- Membatalkan: jalankan lagi dengan nilai lama dan baru ditukar.
-- Cache publik (jo.pub_cache 'config') menyegarkan diri dalam 60 detik.
