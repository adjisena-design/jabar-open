-- 11 Des 2026, keputusan PM: MAG Junior TANPA batas 2 pesenam per klub (peraturan hanya untuk WAG Level 4-6, Pre Junior, Junior).
-- Membatalkan club_cap MAG-JR dari 94_pemisah_seri_artistik.sql. Sudah diterapkan langsung ke database.
update jo.categories set medal_rule = medal_rule - 'club_cap' where code = 'MAG-JR';
