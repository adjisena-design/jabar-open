/* =====================================================================
   Jabar Open 2026 — Mode foto: data bersama konsol & layar TV, 11 Des 2026
   Konsol hanya MENGIRIM PERMINTAAN (kategori, entri, prestasi); isi layar (nama, klub, medali, nilai)
   disusun di sini dari hasil resmi (public_results). Konsol dan layar TV memakai berkas yang sama,
   jadi layar TV yang dipasangkan dengan kode hanya bisa menampilkan hasil resmi, bukan teks bebas.
   ES5 (peramban Smart TV).
   Permintaan: {kind:'blank'} | {kind:'solo', c, e, f} | {kind:'podium', c}, ditambah ph {athleteId: url}.
   f (prestasi): 'ach' | 'aa' | 'app:<kode alat>'.
   ===================================================================== */
(function () {
  'use strict';
  var DN = { MAG: 'Artistik Putra', WAG: 'Artistik Putri', RG: 'Ritmik', AER: 'Aerobik' };
  var MEDAL = { emas: 'Emas', perak: 'Perak', perunggu: 'Perunggu' };
  var f3 = function (v) { return v == null ? '–' : Number(v).toFixed(3); };
  var nameOf = function (r) { return (r.athletes || []).map(function (a) { return a.name; }).join(' & '); };
  var firstId = function (r) { return (r.athletes || [])[0] ? r.athletes[0].id : null; };

  function appNamer(cfg) {
    var D = {};
    ((cfg && cfg.disciplines) || []).forEach(function (d) { D[d.code] = d; });
    return function (disc, code) {
      var a = ((D[disc] || {}).apparatus || []).filter(function (y) { return y.code === code; })[0];
      return a ? a.id : code;
    };
  }
  var single = function (c, appName) { return (c.apparatus || []).length > 1 ? 'Serba Bisa' : appName(c.discipline, (c.apparatus || [])[0]); };

  // semua prestasi satu baris hasil, terpenting dulu
  function feats(c, r, appName) {
    var out = [];
    if (r.ach_medal) out.push({ id: 'ach', medal: r.ach_medal, label: 'Achievement', score: r.ach_score, ach: true, text: 'Achievement · ' + MEDAL[r.ach_medal] });
    if (r.medal || r.award_rank) out.push({ id: 'aa', medal: r.medal || null, place: r.award_rank, label: single(c, appName), score: r.total,
      text: single(c, appName) + ' · ' + (r.medal ? MEDAL[r.medal] : 'Peringkat ' + r.award_rank) });
    Object.keys(r.app_medals || {}).forEach(function (code) {
      out.push({ id: 'app:' + code, medal: r.app_medals[code], label: appName(c.discipline, code), score: (r.scores || {})[code], text: appName(c.discipline, code) + ' · ' + MEDAL[r.app_medals[code]] });
    });
    if (!out.length && r.rank) out.push({ id: 'aa', place: r.rank, label: 'Serba Bisa', score: r.total, text: 'Peringkat ' + r.rank });
    return out;
  }
  function podiumRows(c) {
    return (c.results || []).filter(function (r) { return r.medal; }).sort(function (a, z) { return (a.award_rank || 9) - (z.award_rank || 9); }).slice(0, 3);
  }
  var catOut = function (c) { return { name: c.name_id, discipline: c.discipline, disc_name: DN[c.discipline] || '' }; };

  // permintaan → isi layar; null bila tidak ada di hasil resmi. okPhoto(url) memutuskan tautan pas foto yang diterima.
  function build(cats, cfg, req, okPhoto) {
    if (!req || req.kind === 'blank') return { kind: 'blank' };
    var appName = appNamer(cfg);
    var ph = req.ph || {};
    var photo = function (r) { var u = ph[firstId(r)]; return u && (!okPhoto || okPhoto(u)) ? u : null; };
    var c = (cats || []).filter(function (x) { return String(x.category_id) === String(req.c); })[0];
    if (!c) return null;
    if (req.kind === 'solo') {
      var r = (c.results || []).filter(function (x) { return String(x.entry_id) === String(req.e); })[0];
      if (!r) return null;
      var f = feats(c, r, appName).filter(function (x) { return x.id === req.f; })[0];
      if (!f) return null;
      return { kind: 'solo', title: nameOf(r) + ' · ' + f.text, cat: catOut(c),
        items: [{ name: nameOf(r), club: r.club, photo: photo(r), medal: f.medal || null, place: f.place || null, label: f.label, score: f3(f.score), ach: !!f.ach }] };
    }
    if (req.kind === 'podium') {
      var top = podiumRows(c);
      if (!top.length) return null;
      return { kind: 'podium', title: 'Podium ' + c.name_id, cat: catOut(c), label: single(c, appName),
        items: top.map(function (x) { return { name: nameOf(x), club: x.club, photo: photo(x), medal: x.medal, place: x.award_rank, score: f3(x.total) }; }) };
    }
    return null;
  }

  window.JO_FOTO = { DN: DN, MEDAL: MEDAL, nameOf: nameOf, firstId: firstId, appNamer: appNamer, feats: feats, podiumRows: podiumRows, build: build };
})();
