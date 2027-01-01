# Jalan kembali per langkah (malam pindah domain, 1-2 Jan 2027)

Versi terakhir sebelum pindah: main = e8f36b26dd63fa5432947cfcce066a5b7fe7ad9c (catat ulang tepat sebelum merge).

Urutan mundur bila ada gangguan berat, dari bawah ke atas:

1. Turnstile: hapus gimnastikjabar.or.id dari widget "jabar-open-2026", Update. (Tidak wajib; entri ini tidak mengganggu domain lama.)
2. guarded-submit: deploy ulang isi `git show <main lama>:supabase/functions/guarded-submit/index.ts` (sama dengan versi 12), verify_jwt = true. (Tidak wajib; versi baru menerima kedua domain.)
3. Merge situs: lepas dulu gimnastikjabaropen2026.com dari repo jabar-open-alihan (hapus CNAME dan kosongkan custom domain), lalu PR revert dari merge itu ke main. CNAME kembali ke gimnastikjabaropen2026.com; cek custom domain di Settings > Pages.
4. switch.sql: kembalikan nilai dari salinan yang diambil sebelum dijalankan (settings, faq, jo.site_url).
5. Apps Script REPLY_TO: kembalikan ke nilai yang dicatat sebelum diganti.
DNS domain lama tidak pernah diubah, jadi tidak perlu dikembalikan.
