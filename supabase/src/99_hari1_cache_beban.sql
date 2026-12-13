-- 13 Des 2026 08.45 WIB: database penuh (504 / statement timeout) saat sesi 1 berjalan.
-- Diterapkan langsung lewat migrasi Supabase: hari1_live_cache, hari1_live_cache_stale_fallback,
-- hari1_jsheet_cache, hari1_public_cache (lihat juga 99_hari1_live_cache.sql).
-- Ringkasan:
--  * public_live_feed: hasil di-cache 4 dtk per kunci (mode:kategori:disiplin), dihitung satu perangkat saja
--    (advisory lock); live_ping / live_ping_cat membuang cache; bila hitung ulang kena timeout, cache lama dipakai.
--  * console_j_sheet: daftar 'entries' (berat: foto, atlet, klub per baris) di-cache 10 dtk per
--    kategori:mode:full:hari lewat jo.jsheet_entries_cached; setiap perubahan jo.jscores / jo.entries menandai
--    kategori kotor (jo.jsheet_dirty) sehingga cache langsung dihitung ulang.
--  * public_config (±3,5 dtk, 44 KB) dan public_medal_table (±1,2 dtk) di-cache 60 dtk lewat jo.pub_cached;
--    fungsi aslinya dipindah ke jo.public_config_raw() dan jo.public_medal_table_raw(boolean).

-- 13 Des 2026 10.10 WIB (migrasi hari1_live_thumbs): public.public_live_thumbs(p_ids uuid[]) mengembalikan
-- {entry_id: photo_thumb} (data URL ±19 KB, maks. 40 per panggilan) hanya untuk entri yang punya nilai terkirim/terverifikasi
-- (bukan latihan) di kategori yang sedang tayang. live.js memakai ini menggantikan signed URL foto penuh (±147 KB).

-- 13 Des 2026 10.45 WIB (migrasi hari1_td_confirm_wait_sessions): console_td_confirm 'publish' menolak bila masih ada
-- atlet aktif tanpa nilai terverifikasi (mis. kategori lintas sesi yang atletnya bertanding di sesi berikutnya).

-- 13 Des 2026 10.55 WIB (migrasi hari1_results_lane_group): jo.category_results menambah 'lane', 'group_label', 'session_id'
-- per entri, dipakai PDF hasil untuk mengurutkan per sesi, Alur, grup, klub, lalu peringkat.
