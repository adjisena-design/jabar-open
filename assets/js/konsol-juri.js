/* =====================================================================
   Jabar Open 2026 — modul konsol juri (/juri/)
   Penilaian (asisten juri), verifikasi nilai, pantau (TD), panel juri,
   start list simulasi (dummy), konfirmasi hasil TD + PDF, layar live.
   Dimuat oleh panitia.js lewat loadModule('konsol-juri').
   ===================================================================== */
(function () {
  'use strict';
  const ST_LBL = { draft: 'Draf', submitted: 'Menunggu verifikasi', returned: 'Dikembalikan', verified: 'Terverifikasi' };
  const ST_CLS = { draft: '', submitted: 'warn', returned: 'bad', verified: 'ok' };
  const COMP_LBL = { D: 'D', E: 'E', A: 'A', PEN: 'Pen' };
  const S = { cat: '', app: '', sess: null, grp: '', view: '', cur: '' };   // pilihan bertahan antarhalaman
  const PH = new Map();                        // foto atlet (konsol juri), id -> data URL atau ''
  let JC = null;                               // console_j_categories

  const f3 = (v) => (v == null || v === '' ? '–' : Number(v).toFixed(3));
  const f1 = (v) => (v == null || v === '' ? '–' : Number(v).toFixed(Number(v) % 1 === 0 ? 1 : 3).replace(/0+$/, '').replace(/\.$/, '.0'));
  // 14 Des: penanda nilai yang diubah setelah verifikasi (koreksi / tukar / batal verifikasi), dengan catatan
  const CHG_ACT = { koreksi: 'Koreksi', tukar: 'Tukar', batal_verifikasi: 'Batal verifikasi' };
  const chgTitle = (ch) => (ch || []).map((c) => `${CHG_ACT[c.action] || c.action}${c.old != null || c.new != null ? ` ${c.old != null ? Number(c.old).toFixed(3) : '–'} → ${c.new != null ? Number(c.new).toFixed(3) : '–'}` : ''}${c.by ? ' oleh ' + c.by : ''}${c.at ? ' (' + new Date(c.at).toLocaleString('id-ID', { timeZone: 'Asia/Jakarta', day: 'numeric', month: 'short', hour: '2-digit', minute: '2-digit' }) + ')' : ''}${c.reason ? ': ' + c.reason : ''}`).join('\n');
  const chgBadge = (ch, esc) => (ch && ch.length ? ` <span class="pill warn chg" title="${esc(chgTitle(ch))}">Diubah${ch.length > 1 ? ' ' + ch.length + 'x' : ''}</span>` : '');
  const pill = (st) => (st ? `<span class="pill ${ST_CLS[st]}">${ST_LBL[st]}</span>` : '<span class="pill">Belum diisi</span>');
  const num = (s) => { const t = String(s == null ? '' : s).trim().replace(',', '.'); if (t === '') return null; const n = Number(t); return Number.isFinite(n) ? n : NaN; };

  // sama dengan jo.trimmed_mean & jo.calc_slots di database
  function tmean(a) {
    if (!a.length) return null;
    const s = a.reduce((x, y) => x + y, 0);
    if (a.length >= 4) return Math.round(((s - Math.min(...a) - Math.max(...a)) / (a.length - 2)) * 1000) / 1000;
    return Math.round((s / a.length) * 1000) / 1000;
  }
  const sfx = (r) => (r === 1 ? '' : '@' + r);
  const r3 = (x) => Math.round(x * 1000) / 1000;
  // dipotong 3 desimal tanpa pembulatan (keputusan panitia 10 Des), sama dengan trunc(x, 3) di database
  const t3 = (x) => Math.trunc(Math.round(x * 1e7) / 1e4) / 1000;
  // sama dengan jo.calc_slots di database (lembar standar & lembar artistik, 1–3 lompatan)
  function calc(panel, slots) {
    const runs = Math.max(1, panel.runs || 1); const art = panel.sheet === 'artistik';
    const out = { runs: [], flags: [] }; let nr = 0, sd = 0, se = 0, sa = 0, sp = 0, st = 0, anyD = false, anyE = false, anyA = false;
    for (let r = 1; r <= runs; r++) {
      const g = { D: [], E: [], A: [], PEN: [] }; let have = 0;
      (panel.slots || []).forEach((sl) => { const v = num(slots[sl.key + sfx(r)]); if (v == null || Number.isNaN(v)) return; have++; g[sl.comp].push(v); });
      const fest = isFest(panel);
      const d = panel.sheet === 'ritmik' ? (g.D.length ? r3(g.D.reduce((x, y) => x + y, 0)) : null) : fest ? (have ? Number(panel.e_base || 10) : null) : tmean(g.D), a = tmean(g.A); let eAuto = tmean(g.E);
      if (fest && eAuto != null) eAuto = -eAuto;
      else if (eAuto != null && panel.e_mode === 'deduction') eAuto = r3(Number(panel.e_base || 10) - eAuto);
      const pen = r3(g.PEN.reduce((x, y) => x + y, 0));
      let e = eAuto;
      if (art) { const ov = num(slots['RERATA' + sfx(r)]); if (ov != null && !Number.isNaN(ov)) { e = ov; have++; if (eAuto == null || r3(ov) !== r3(eAuto)) out.flags.push({ field: 'RERATA', run: r, auto: eAuto, manual: ov }); } }
      const akAuto = have ? r3((d || 0) + (e || 0) + (a || 0) - pen) : null;
      let ak = akAuto;
      if (art) { const ov = num(slots['AKHIR' + sfx(r)]); if (ov != null && !Number.isNaN(ov)) { ak = ov; if (akAuto == null || r3(ov) !== r3(akAuto)) out.flags.push({ field: 'AKHIR', run: r, auto: akAuto, manual: ov }); } }
      out.runs.push({ run: r, d, a, pen, e_auto: eAuto, e, akhir_auto: akAuto, akhir: ak });
      if (ak != null) { nr++; st += ak; sp += pen; if (d != null) { anyD = true; sd += d; } if (e != null) { anyE = true; se += e; } if (a != null) { anyA = true; sa += a; } }
    }
    out.d = anyD ? t3(sd / nr) : null; out.e = anyE ? t3(se / nr) : null; out.a = anyA ? t3(sa / nr) : null;
    out.pen = nr ? t3(sp / nr) : 0; out.total = nr === runs ? t3(st / nr) : null; out.partial = nr ? t3(st / nr) : null;
    return out;
  }
  const FLD = { RERATA: 'Rerata', AKHIR: 'Nilai Akhir' };
  // Ritmik (lembar 'ritmik'): DB + DA + A + E - Penalty
  const isRG = (panel) => !!panel && panel.sheet === 'ritmik';
  // verifikator mengubah nilai kiriman asjur (beda dengan kertas juri): wajib alasan, tercatat di log
  const slotsChanged = (old, nw) => { const o = old || {}, n = nw || {}; const ks = new Set([...Object.keys(o), ...Object.keys(n)]);
    for (const k of ks) { const a = o[k] == null || o[k] === '' ? null : Number(o[k]), b = n[k] == null || n[k] === '' ? null : Number(String(n[k]).replace(',', '.')); if (a !== b) return true; } return false; };
  // Festival (lembar 'festival', WAG L1-3 & MAG L1-2): D = 10 otomatis, E = pengurangan, Nilai Akhir = 10 - E - Penalti
  function isFest(panel) { return !!panel && panel.sheet === 'festival'; }
  const fE = (e) => (e == null || e === '' ? '' : f3(Math.abs(Number(e))));
  const sv = (slots, k) => { const v = slots ? num(slots[k]) : null; return v == null || Number.isNaN(v) ? null : v; };
  const flagText = (f, runs) => `${runs > 1 ? 'Lompatan ' + f.run + ' · ' : ''}${FLD[f.field]}: otomatis ${f3(f.auto)} → manual ${f3(f.manual)}`;

  // ---------- isian bermasker: angka saja, titik desimal otomatis & tidak bisa dihapus ----------
  const decOf = (k) => (/^(RERATA|AKHIR)/.test(k) ? 3 : 2);
  const toDg = (v, dec) => (v == null || v === '' || Number.isNaN(Number(v)) ? '' : String(Math.round(Number(v) * 10 ** dec)));
  const fmtDg = (dg, dec) => { if (!dg) return ''; const p = dg.padStart(dec + 1, '0'); return p.slice(0, -dec).replace(/^0+(?=\d)/, '') + '.' + p.slice(-dec); };
  function formHtml(panel, slots, editable, esc, names) {
    names = names || {};
    const art = panel.sheet === 'artistik'; const runs = Math.max(1, panel.runs || 1);
    const main = (panel.slots || []).filter((x) => x.comp !== 'PEN'); const pens = (panel.slots || []).filter((x) => x.comp === 'PEN');
    const lbl = (sl) => (art && sl.comp === 'D' && /^D$/i.test(sl.label) ? 'D1/D2' : art && sl.comp === 'PEN' && /^Pen$/i.test(sl.label) ? 'Pinalti' : sl.label);
    const inp = (k, label, cls) => { const v0 = num(slots[k]); const dec = decOf(k) === 2 && v0 != null && !Number.isNaN(v0) && Math.abs(Math.round(v0 * 1000) % 10) !== 0 ? 3 : decOf(k); return `<input class="mk ${cls || ''}" data-k="${esc(k)}" data-dec="${dec}" data-dg="${toDg(slots[k], dec)}" value="${fmtDg(toDg(slots[k], dec), dec)}" inputmode="decimal" autocomplete="off" aria-label="${esc(label)}" ${editable ? '' : 'disabled'}>`; };
    const fest = isFest(panel);
    if (fest) {
      let hf = `<div class="sf-wrap"><table class="sf"><thead><tr><th class="au">D</th>${main.map((x) => `<th>${esc(x.comp === 'E' ? 'E (pengurangan)' : x.label)}${names['SEAT:' + x.key] ? `<small class="sfn">${esc(names['SEAT:' + x.key].name)}</small>` : ''}</th>`).join('')}${pens.map((x) => `<th>${esc(x.label)}</th>`).join('')}<th class="au">Nilai Akhir</th></tr></thead><tbody>`;
      hf += `<tr><td class="avg">${f3(Number(panel.e_base || 10))}</td>${main.map((x) => `<td>${inp(x.key, x.label)}</td>`).join('')}${pens.map((x) => `<td>${inp(x.key, x.label)}</td>`).join('')}<td class="avg" data-ak></td></tr>`;
      return hf + '</tbody></table></div><div class="sf-flags" data-flags></div><div class="calc" data-calc></div>';
    }
    let h = `<div class="sf-wrap"><table class="sf"><thead><tr>${runs > 1 ? '<th></th>' : ''}${main.map((x) => `<th>${esc(lbl(x))}${names['SEAT:' + x.key] ? `<small class="sfn">${esc(names['SEAT:' + x.key].name)}</small>` : ''}</th>`).join('')}${art ? '<th class="au">Rerata</th>' : ''}${pens.map((x) => `<th>${esc(lbl(x))}</th>`).join('')}${art ? '<th class="au">Nilai Akhir</th>' : ''}${runs > 1 ? '<th class="au">Average</th>' : ''}</tr></thead><tbody>`;
    for (let r = 1; r <= runs; r++) {
      h += `<tr>${runs > 1 ? `<th class="rn">Lompatan ${r}</th>` : ''}${main.map((x) => `<td>${inp(x.key + sfx(r), lbl(x))}</td>`).join('')}
        ${art ? `<td>${inp('RERATA' + sfx(r), 'Rerata', 'auto')}</td>` : ''}${pens.map((x) => `<td>${inp(x.key + sfx(r), lbl(x))}</td>`).join('')}
        ${art ? `<td>${inp('AKHIR' + sfx(r), 'Nilai Akhir', 'auto')}</td>` : ''}${runs > 1 && r === 1 ? `<td rowspan="${runs}" class="avg" data-avg></td>` : ''}</tr>`;
    }
    return h + '</tbody></table></div><div class="sf-flags" data-flags></div><div class="calc" data-calc></div>';
  }
  function bindForm(root, panel, opts) {
    const art = panel.sheet === 'artistik'; const runs = Math.max(1, panel.runs || 1);
    const inputs = [...root.querySelectorAll('input.mk')];
    const nav = inputs.filter((x) => !x.classList.contains('auto'));
    const read = () => { const o = {}; inputs.forEach((x) => { if (x.dataset.dg) o[x.dataset.k] = fmtDg(x.dataset.dg, Number(x.dataset.dec)); }); return o; };
    const update = () => {
      const r = calc(panel, read());
      if (art) r.runs.forEach((x) => {
        const re = root.querySelector(`input[data-k="RERATA${sfx(x.run)}"]`); const ak = root.querySelector(`input[data-k="AKHIR${sfx(x.run)}"]`);
        if (re) { re.placeholder = x.e_auto == null ? '' : f3(x.e_auto); re.classList.toggle('man', !!re.dataset.dg); }
        if (ak) { ak.placeholder = x.akhir_auto == null ? '' : f3(x.akhir_auto); ak.classList.toggle('man', !!ak.dataset.dg); }
      });
      const avg = root.querySelector('[data-avg]'); if (avg) avg.textContent = r.total != null ? f3(r.total) : r.partial != null ? f3(r.partial) + ' *' : '';
      const fl = root.querySelector('[data-flags]');
      if (fl) fl.innerHTML = r.flags.length ? `<span class="pill warn">Diubah manual</span> ${r.flags.map((f) => opts.esc(flagText(f, runs))).join(' · ')}` : '';
      const c = root.querySelector('[data-calc]');
      const akc = root.querySelector('[data-ak]'); if (akc) akc.textContent = r.total != null ? f3(r.total) : '';
      if (c && isFest(panel)) c.innerHTML = `<span>D <b>${f3(r.d)}</b></span><span>E (pengurangan) <b>${fE(r.e)}</b></span><span>Penalti <b>${r.pen ? '-' + f3(r.pen) : '0'}</b></span><span class="tot">Nilai Akhir <b>${f3(r.total)}</b></span>`;
      else if (c && isRG(panel)) { const v = read(); c.innerHTML = `<span>DB <b>${f3(sv(v, 'DB'))}</b></span><span>DA <b>${f3(sv(v, 'DA'))}</b></span><span>A <b>${f3(r.a)}</b></span><span>E <b>${f3(r.e)}</b></span><span>Penalty <b>${r.pen ? '-' + f3(r.pen) : '0'}</b></span><span class="tot">Total score <b>${f3(r.total)}</b></span>`; }
      else if (c) c.innerHTML = `<span>D <b>${f3(r.d)}</b></span><span>${art ? 'Rerata E' : 'E'} <b>${f3(r.e)}</b></span>${hasA(panel) ? `<span>A <b>${f3(r.a)}</b></span>` : ''}<span>Pen <b>${r.pen ? '-' + f3(r.pen) : '0'}</b></span>${runs > 1 && r.total == null && r.partial != null ? '<span class="muted small">* lompatan belum lengkap</span>' : ''}<span class="tot">Total <b>${f3(r.total)}</b></span>`;
      if (opts.onChange) opts.onChange(r);
      return r;
    };
    inputs.forEach((el) => {
      const dec0 = Number(el.dataset.dec); let dec = dec0; let max = dec === 3 ? 5 : 4;
      // 13 Des: ketik koma/titik untuk desimal eksplisit, mis. "1,025" atau "0,825" (sampai 3 desimal)
      let pt = null; const setDec = (d) => { dec = d; max = d === 3 ? 5 : 4; el.dataset.dec = String(d); };
      el.addEventListener('blur', () => { pt = null; });
      // 12 Des 2026: mengetik/menghapus mengikuti posisi kursor (panah kiri/kanan, klik), bukan selalu digit terakhir
      const digitsBefore = (str, pos) => str.slice(0, pos).replace(/\D/g, '').length;
      const set = (dg, keepAfter) => {
        el.dataset.dg = dg.replace(/^0+(?=\d)/, '').slice(0, max); if (el.dataset.dg === '0' && !dg.length) el.dataset.dg = '';
        el.value = fmtDg(el.dataset.dg, dec);
        // letakkan kursor sehingga jumlah digit di kanannya sama seperti sebelum diedit
        let pos = el.value.length;
        if (keepAfter > 0) { let n = 0; for (pos = el.value.length; pos > 0 && n < keepAfter; pos--) { if (/\d/.test(el.value[pos - 1])) n++; } if (n < keepAfter) pos = 0; }
        try { el.setSelectionRange(pos, pos); } catch (e) {}
        update();
      };
      el.addEventListener('beforeinput', (ev) => {
        const t = ev.inputType || '';
        if (!t.startsWith('insert') && !t.startsWith('delete')) return;
        ev.preventDefault();
        const v = el.value || '';
        const disp = v.replace(/\D/g, '');                       // digit yang terlihat (termasuk 0 di depan)
        const tx = t.startsWith('insert') ? (ev.data != null ? ev.data : '') : '';
        if (t.startsWith('insert') && /^[.,]$/.test(tx)) {
          const sel = (el.selectionStart || 0) !== (el.selectionEnd || 0) && (el.selectionEnd - el.selectionStart) >= v.length;
          const ip = sel || !el.dataset.dg ? '' : el.dataset.dg.replace(/^0+(?=\d)/, '');
          if (ip.length > 2) return;   // sudah berisi angka lengkap: kosongkan dulu
          setDec(3); pt = { ip: ip || '0', fd: '' }; return set(pt.ip + '000', 0);
        }
        if (pt && t.startsWith('insert')) { const add = String(tx).replace(/\D/g, ''); if (!add || pt.fd.length >= 3) return; pt.fd += add.slice(0, 3 - pt.fd.length); return set(pt.ip + pt.fd.padEnd(3, '0'), 0); }
        if ((el.selectionEnd || 0) - (el.selectionStart || 0) > 0) pt = null;   // ada blok terpilih: edit biasa
        if (pt && t === 'deleteContentBackward') { if (pt.fd) { pt.fd = pt.fd.slice(0, -1); return set(pt.ip + pt.fd.padEnd(3, '0'), 0); } pt = null; setDec(dec0); return set('', 0); }
        pt = null;
        let a = digitsBefore(v, el.selectionStart == null ? v.length : el.selectionStart);
        let b = digitsBefore(v, el.selectionEnd == null ? v.length : el.selectionEnd);
        if (t.startsWith('insert')) {
          const txt = ev.data != null ? ev.data : ev.dataTransfer ? ev.dataTransfer.getData('text') : '';
          if (t === 'insertFromPaste' && /[.,]/.test(txt)) { const n = num(txt); if (n != null && !Number.isNaN(n)) return set(toDg(n, dec), 0); }
          const add = String(txt || '').replace(/\D/g, '');
          if (!add) return;
          const nd = disp.slice(0, a) + add + disp.slice(b);
          if (nd.replace(/^0+(?=\d)/, '').length > max) return;
          set(nd, disp.length - b);
        } else {
          if (a === b) {
            if (t === 'deleteContentForward') { if (b >= disp.length) return; b += 1; }
            else if (t === 'deleteWordBackward' || t === 'deleteSoftLineBackward' || t === 'deleteHardLineBackward') a = 0;
            else if (t === 'deleteWordForward') b = disp.length;
            else { if (a === 0) return; a -= 1; }
          }
          const nd = disp.slice(0, a) + disp.slice(b);
          if (/^0*$/.test(nd) && dec !== dec0) setDec(dec0);
          set(/^0*$/.test(nd) ? '' : nd, disp.length - b);
        }
      });
      el.addEventListener('focus', () => { if (el.value) setTimeout(() => el.select(), 0); });
      el.addEventListener('keydown', (ev) => {
        if (ev.key !== 'Enter') return; ev.preventDefault();
        const i = nav.indexOf(el); const nxt = i >= 0 ? nav[i + 1] : nav.find((x) => inputs.indexOf(x) > inputs.indexOf(el));
        if (nxt) { nxt.focus(); return; }
        if (opts.onEnterLast) opts.onEnterLast();
      });
    });
    // 04/12/2026: kotak D/E/A yang masih kosong (Pen boleh kosong; Rerata manual menggantikan kotak E,
    // Nilai Akhir manual menggantikan semua kotak lompatan itu). Sama dengan jo.slots_missing di database.
    const filled = (k) => { const x = root.querySelector(`input[data-k="${k}"]`); return !!(x && x.dataset.dg); };
    const missing = () => {
      const out = [];
      for (let r = 1; r <= runs; r++) {
        if (art && filled('AKHIR' + sfx(r))) continue;
        const manE = art && filled('RERATA' + sfx(r));
        (panel.slots || []).forEach((sl) => {
          if (sl.comp === 'PEN' || (sl.comp === 'E' && manE)) return;
          const el = root.querySelector(`input[data-k="${sl.key + sfx(r)}"]`);
          if (el && !el.dataset.dg) out.push({ el, label: (sl.label || sl.key) + (runs > 1 ? ` (lompatan ${r})` : '') });
        });
      }
      return out;
    };
    const guard = () => {
      inputs.forEach((x) => x.classList.remove('miss'));
      const m = missing();
      if (m.length) {
        m.forEach((x) => x.el.classList.add('miss'));
        m[0].el.focus();
        JO.toast(`Isian belum lengkap: ${m.map((x) => x.label).join(', ')}`, 'bad');
        return false;
      }
      // blok angka mustahil (13 Des: E 20.75 terketik, nilai akhir -11.750)
      const bad = []; const vals = read(); const fest = isFest(panel);
      inputs.forEach((el) => {
        const k = el.dataset.k; const v = num(vals[k]); if (v == null || Number.isNaN(v)) return;
        const sl = (panel.slots || []).find((x) => x.key === k.split('@')[0]);
        const comp = sl ? sl.comp : (/^RERATA/.test(k) ? 'E' : null);
        if ((comp === 'E' || comp === 'A' || comp === 'PEN') && (v < 0 || v > 10)) bad.push({ el, msg: `${(sl && sl.label) || k} ${f3(v)} di luar 0 sampai 10` });
      });
      calc(panel, vals).runs.forEach((x) => {
        if (x.akhir == null) return;
        if (x.akhir < 0 || (fest && x.akhir > 10)) bad.push({ el: null, msg: `Nilai akhir ${f3(x.akhir)}${runs > 1 ? ' (lompatan ' + x.run + ')' : ''} tidak mungkin` });
      });
      if (!bad.length) return true;
      bad.forEach((x) => x.el && x.el.classList.add('miss'));
      const f = bad.find((x) => x.el); if (f) f.el.focus();
      JO.toast(`Cek lagi angka E / penalti: ${bad.map((x) => x.msg).join('; ')}. Tidak bisa dikirim.`, 'bad');
      return false;
    };
    inputs.forEach((el) => el.addEventListener('beforeinput', () => el.classList.remove('miss')));
    update();
    return { read, update, inputs, nav, missing, guard, calc: () => calc(panel, read()) };
  }
  const hasA = (panel) => (panel.slots || []).some((x) => x.comp === 'A');

  async function loadCats(ctx, force) { if (!JC || force) JC = await ctx.api('console_j_categories'); return JC; }
  function catOptions(sel, filter) {
    const discs = {}; JC.disciplines.forEach((d) => { discs[d.code] = d.name; });
    const groups = {};
    JC.categories.filter(filter || (() => true)).forEach((c) => { (groups[c.discipline] = groups[c.discipline] || []).push(c); });
    return Object.entries(groups).map(([d, list]) => `<optgroup label="${discs[d] || d}">${list.map((c) => `<option value="${c.id}" ${String(sel) === String(c.id) ? 'selected' : ''}>${c.name}${c.paid ? ` (${c.paid})` : ' (0)'}${c.pending ? ` · ${c.pending} menunggu` : ''}</option>`).join('')}</optgroup>`).join('');
  }
  const modeBanner = () => '';
  // ---------- tombol async & geser-untuk-konfirmasi (motion lab adjisena.com, 12 Des 2026) ----------
  const wait = (ms) => new Promise((r) => setTimeout(r, ms));
  const SPIN = '<i class="spin"></i>';
  const TICK = '<svg class="tick" viewBox="0 0 16 16"><path d="m3 8.5 3.2 3L13 4.5"/></svg>';
  const rollHtml = (label) => `<span class="roll"><span>${label}</span></span>`;
  function roll(btn, html) {
    const box = btn.querySelector('.roll'); if (!box) { btn.innerHTML = html; return; }
    const old = box.lastElementChild;
    const nu = document.createElement('span'); nu.innerHTML = html; nu.className = 'in'; box.append(nu);
    void nu.offsetWidth; nu.className = ''; old.className = 'out'; setTimeout(() => old.remove(), 520);
  }
  // umpan balik tombol async: kerja, selesai, gagal di tombol itu sendiri
  function asyncFx(btn, words) {
    const w = Object.assign({ idle: 'Kirim', busy: 'Mengirim', ok: 'Terkirim', fail: 'Gagal. Coba lagi' }, words || {});
    return {
      busy: () => { btn.setAttribute('aria-busy', 'true'); btn.style.pointerEvents = 'none'; roll(btn, SPIN + w.busy); },
      ok: async () => { btn.classList.add('as-ok'); roll(btn, TICK + w.ok); await wait(900); },
      fail: async () => { btn.removeAttribute('aria-busy'); btn.classList.add('as-fail'); roll(btn, w.fail);
        setTimeout(() => { btn.classList.remove('as-fail'); btn.style.pointerEvents = ''; roll(btn, w.idle); }, 1800); },
    };
  }
  const slideHtml = (act, label, done) => `<div class="sl" data-act="${act}"><span class="sl-fill"></span><span class="sl-label">${label}</span><span class="sl-done">${TICK}${done}</span>
    <button type="button" class="sl-thumb" role="slider" aria-label="${label}" aria-valuemin="0" aria-valuemax="100" aria-valuenow="0"><svg viewBox="0 0 16 16" width="16" height="16" fill="none"><path d="M3 8h10M9 4l4 4-4 4" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg></button></div>`;
  // geser sampai ujung (atau fokus lalu Enter / panah kanan) = konfirmasi; lepas lebih awal = kembali
  function bindSlide(sl, onConfirm) {
    const th = sl.querySelector('.sl-thumb'); let p = 0, drag = null, lock = false;
    const max = () => Math.max(0, sl.clientWidth - 48);
    const set = (v) => { p = Math.max(0, Math.min(1, v)); sl.style.setProperty('--p', p); sl.style.setProperty('--max', max() + 'px'); th.setAttribute('aria-valuenow', Math.round(p * 100)); };
    const reset = () => { sl.classList.remove('busy', 'ok'); sl.classList.add('back'); set(0); lock = false; };
    const finish = async () => {
      if (lock) return; lock = true; sl.classList.add('back', 'busy'); set(1);
      const markOk = () => { sl.classList.remove('busy'); sl.classList.add('ok'); th.setAttribute('aria-valuetext', 'Terverifikasi'); };
      let r = false; try { r = await onConfirm(markOk); } catch (e) { r = false; }
      if (r === true) { sl.classList.remove('busy'); sl.classList.add('ok'); return; }
      if (r === false && sl.isConnected) { sl.classList.remove('fail'); void sl.offsetWidth; sl.classList.add('fail'); }
      if (sl.isConnected) reset();
    };
    const release = () => { if (lock) return; if (p > 0.88) finish(); else { sl.classList.add('back'); set(0); } };
    th.addEventListener('pointerdown', (e) => { if (lock) return; sl.classList.remove('back'); drag = { x: e.clientX, p }; th.setPointerCapture(e.pointerId); });
    th.addEventListener('pointermove', (e) => { if (drag) set(drag.p + (e.clientX - drag.x) / (max() || 1)); });
    ['pointerup', 'pointercancel'].forEach((ev) => th.addEventListener(ev, () => { if (drag) { drag = null; release(); } }));
    th.addEventListener('keydown', (e) => { if (lock) return;
      if (e.key === 'ArrowRight') { e.preventDefault(); sl.classList.add('back'); set(p + 0.25); if (p >= 1) finish(); }
      if (e.key === 'ArrowLeft') { e.preventDefault(); sl.classList.add('back'); set(p - 0.25); }
      if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); finish(); } });
    set(0); requestAnimationFrame(() => set(p));
    return { focus: () => th.focus(), finish };
  }
  // sketsa layout layar live (16:9)
  const _rows = (x, y, w, n, h) => Array.from({ length: n }, (_, k) => `<rect x="${x}" y="${y + k * (h + 3)}" width="${w}" height="${h}" rx="1.5" fill="${k === 0 ? '#e9543c' : '#e6d6cf'}" opacity="${k === 0 ? 0.85 : 1}"/>`).join('');
  const _cam = (x, y, w, h) => `<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="3" fill="#4a3732"/><path d="M${x + w / 2 - 4} ${y + h / 2 - 5}l9 5-9 5z" fill="#fff" opacity=".9"/>`;
  const LAY_SVG = {
    1: `<svg viewBox="0 0 160 90" aria-hidden="true"><rect width="160" height="90" rx="7" fill="#fbf5f3"/><rect x="8" y="8" width="144" height="74" rx="5" fill="#fff" stroke="#f1e2dc"/><rect x="14" y="13" width="54" height="5" rx="2" fill="#7d2614"/>${_rows(14, 24, 132, 6, 6)}</svg>`,
    2: `<svg viewBox="0 0 160 90" aria-hidden="true"><rect width="160" height="90" rx="7" fill="#fbf5f3"/><rect x="8" y="8" width="92" height="74" rx="5" fill="#fff" stroke="#f1e2dc"/><rect x="13" y="13" width="40" height="5" rx="2" fill="#7d2614"/>${_rows(13, 24, 82, 6, 6)}${_cam(106, 8, 46, 34)}<rect x="106" y="47" width="46" height="35" rx="5" fill="#fff" stroke="#f1e2dc"/>${_rows(111, 53, 36, 3, 6)}</svg>`,
    3: `<svg viewBox="0 0 160 90" aria-hidden="true"><rect width="160" height="90" rx="7" fill="#fbf5f3"/>${_cam(8, 8, 70, 46)}${_cam(82, 8, 70, 46)}<rect x="8" y="59" width="144" height="23" rx="5" fill="#fff" stroke="#f1e2dc"/><circle cx="20" cy="70.5" r="4" fill="#d4a017"/><rect x="28" y="68" width="28" height="5" rx="2" fill="#e6d6cf"/><circle cx="68" cy="70.5" r="4" fill="#a7b0bc"/><rect x="76" y="68" width="28" height="5" rx="2" fill="#e6d6cf"/><circle cx="116" cy="70.5" r="4" fill="#b8733d"/><rect x="124" y="68" width="22" height="5" rx="2" fill="#e6d6cf"/></svg>`,
  };
  const VERIFY_LBL = (st) => (st ? 'Verifikasi' : 'Isi & verifikasi');
  // 13 Des 2026: penggeser diganti tombol async (motion lab adjisena.com): kerja, selesai, gagal di tombol itu sendiri
  const VERIFY_FX = (b) => asyncFx(b, { idle: b.dataset.lbl || 'Verifikasi', busy: 'Memverifikasi', ok: 'Terverifikasi', fail: 'Gagal. Coba lagi' });
  const isAsync = (a) => a === 'submit' || a === 'verify';
  const QF = { cat: '', app: '' };   // saringan antrean verifikasi
  const fxFor = (b) => (b.dataset.act === 'verify' ? VERIFY_FX(b) : b.dataset.act === 'submit' ? asyncFx(b) : null);
  const VERIFY_DONE = 'Terverifikasi';
  // ---------- sesi (revisi 12 Des): urut waktu, label Putra/Putri, sesi hari lain terkunci ----------
  const GEN_D = { MAG: 'Putra', WAG: 'Putri' };
  const sessStart = (x) => (x && x.day && x.start_time ? new Date(`${x.day}T${x.start_time.slice(0, 5)}:00+07:00`) : null);
  // 16 Des 2026: Ritmik tanpa live score (keputusan panitia Ritmik)
  const noLive = (ctx) => ctx.ME.group === 'RG';
  // Ritmik: Panel A/B bergantian di satu karpet, jadi nilai resmi sejak 30 menit sebelum sesi Ritmik PERTAMA hari itu (sama dengan jo.j_in_session)
  const sessOpen = (x) => { if (!x || x.discipline !== 'RG' || !JC) return sessStart(x); return (JC.sessions || []).filter((y) => y.discipline === 'RG' && y.day === x.day).map(sessStart).filter(Boolean).sort((a, b) => a - b)[0] || sessStart(x); };
  const sessLive = (x) => { const t = sessOpen(x); if (!t) return false; const now = Date.now(); const end = new Date(`${x.day}T00:00:00+07:00`).getTime() + 864e5; return now >= t.getTime() - 30 * 6e4 && now < end; };
  // 14 Des: sesi hari sebelumnya (verifikator boleh melihat & mengubah dengan catatan)
  const sessDay = (sid) => { const x = ((JC && JC.sessions) || []).find((y) => String(y.id) === String(sid)); return x ? x.day : null; };
  const pastE = (e) => !!(JC && !JC.full && JC.today && e && sessDay(e.session_id) && sessDay(e.session_id) < JC.today);
  const hhmm = (x) => (x.start_time ? x.start_time.slice(0, 5).replace(':', '.') : '');
  const sessName = (x) => [x.name, JC && (JC.disciplines || []).length > 1 ? GEN_D[x.discipline] || '' : ''].filter(Boolean).join(' ');
  const sessLabel2 = (x) => [sessName(x), hhmm(x)].filter(Boolean).join(' · ');
  // sesi aktif: sesi hari ini yang terakhir sudah dimulai (30 menit sebelum jam mulai), selain itu sesi hari ini berikutnya
  function currentSess(list) {
    const open0 = list.filter((x) => !x.locked);
    const td = JC && JC.today ? open0.filter((x) => x.day === JC.today) : [];
    const open = td.length ? td : open0;
    if (!open.length) return '';
    const now = Date.now();
    const started = open.filter((x) => sessStart(x) && sessStart(x).getTime() - 30 * 6e4 <= now);
    const pick = started.length ? started[started.length - 1] : open[0];
    return String(pick.id);
  }
  function sessOptions(list, sel, allowAll) {
    const days = [];
    list.forEach((x) => { let d = days.find((y) => y.day === x.day); if (!d) { d = { day: x.day, items: [] }; days.push(d); } d.items.push(x); });
    const dayLbl = (d) => (d ? JO.fmtDate(d, { weekday: 'long', day: 'numeric', month: 'short' }) : 'Tanpa tanggal');
    return days.map((d) => `<optgroup label="${dayLbl(d.day)}${d.items.every((x) => x.locked) ? ' (terkunci)' : ''}">${d.items.map((x) => `<option value="${x.id}" ${x.locked ? 'disabled' : ''} ${String(sel) === String(x.id) ? 'selected' : ''}>${JO.esc ? JO.esc(sessLabel2(x)) : sessLabel2(x)}${x.locked ? ' · terkunci' : ''}</option>`).join('')}</optgroup>`).join('')
      + (allowAll ? `<option value="" ${sel === '' ? 'selected' : ''}>${JC && JC.full ? 'Semua sesi' : 'Semua sesi hari ini'}</option>` : '');
  }   // 05/12/2026: digantikan pita bergaris di atas setiap halaman (panitia.js .simbar)

  // =====================================================================
  //  LEMBAR NILAI (asisten juri, verifikator, TD/pemantau)
  // =====================================================================
  async function sheetPage(v, ctx, kind) {
    const { esc, api } = ctx;
    await loadCats(ctx, true);
    const hp = ctx.hashParams(); if (hp.get('c')) S.cat = hp.get('c');
    if (S.cat && !JC.categories.some((c) => String(c.id) === String(S.cat))) S.cat = '';
    if (!S.cat) { const first = JC.categories.find((c) => c.paid > 0) || JC.categories[0]; S.cat = first ? String(first.id) : ''; }
    const title = kind === 'asjur' ? 'Penilaian' : kind === 'verif' ? 'Lembar nilai' : 'Pantau nilai';
    const lead = kind === 'asjur' ? 'Ketik nilai dari lembar juri, lalu kirim ke verifikator. Enter pindah ke isian berikutnya; Enter di isian terakhir langsung mengirim.'
      : noLive(ctx) ? (kind === 'verif' ? 'Semua nilai satu kategori. Nilai tampil untuk umum hanya setelah hasil dikonfirmasi.' : 'Hanya baca. Nilai tampil untuk umum hanya setelah hasil dikonfirmasi.')
      : kind === 'verif' ? 'Semua nilai satu kategori. Nilai terverifikasi langsung tampil di Public Live View.' : 'Hanya baca. Nilai terverifikasi tampil di Public Live View (belum resmi).';
    const role0 = ctx.ME.role;
    const pageOnly = kind === 'asjur' && role0 === 'asjur';
    if (pageOnly) S.view = 'page'; else if (!S.view) S.view = 'table';
    const sessions = JC.sessions || [];
    const allowAll = kind !== 'asjur' || role0 !== 'asjur';
    if (S.sess && !sessions.some((x) => String(x.id) === String(S.sess) && !x.locked)) S.sess = null;
    if (S.sess === '' && !allowAll) S.sess = null;
    if (S.sess == null || S.sess === undefined) S.sess = currentSess(sessions);
    const inSess = (c) => !S.sess || (c.session_ids || []).map(String).includes(String(S.sess));
    if (S.cat && !JC.categories.some((c) => String(c.id) === String(S.cat) && inSess(c))) { const f = JC.categories.find((c) => inSess(c) && c.paid > 0) || JC.categories.find(inSess); S.cat = f ? String(f.id) : ''; }
    if (!JC.categories.length) {
      v.innerHTML = `<h1>${title}</h1><p class="note info">${JC.full ? 'Belum ada kategori.' : `Tidak ada sesi ${esc(ctx.DGN[ctx.ME.group] || '')} hari ini. Sesi hari lain terkunci dan baru terbuka pada harinya.`}</p>`;
      return;
    }
    v.innerHTML = `<h1>${title}</h1><p class="muted">${pageOnly ? 'Satu halaman per atlet. Isi nilai, kirim ke verifikator, lalu lanjut ke atlet berikutnya. Enter pindah ke isian berikutnya; Enter di isian terakhir langsung mengirim.' : lead}</p>${modeBanner(ctx)}
      <div id="practice"></div>
      <div class="bar">${sessions.length ? `<div class="field" style="min-width:220px"><label class="f" for="js">Sesi</label><select id="js">${sessOptions(sessions, S.sess, allowAll)}</select></div>` : ''}
        <div class="field" style="flex:1;min-width:240px"><label class="f" for="jc">Kategori</label><select id="jc">${catOptions(S.cat, inSess)}</select></div>
        ${pageOnly ? '' : `<div class="field"><span class="f">Tampilan</span><div class="seg jview"><label><input type="radio" name="jv" value="table" ${S.view === 'table' ? 'checked' : ''}>Tabel</label><label><input type="radio" name="jv" value="page" ${S.view === 'page' ? 'checked' : ''}>Per atlet</label></div></div>`}</div>
      <div id="apps" class="jtabs" role="tablist"></div><div id="grps"></div><div id="sheet"></div>`;
    let D = null;
    const sheetBox = v.querySelector('#sheet');
    const load = async (quiet) => {
      if (!S.cat) { sheetBox.innerHTML = '<p class="empty">Belum ada kategori.</p>'; return; }
      if (!quiet) ctx.loading(sheetBox);
      D = await api('console_j_sheet', { p_category: Number(S.cat) });
      if (!D.apparatus.some((a) => a.code === S.app)) S.app = D.apparatus[0] ? D.apparatus[0].code : '';
      drawPractice(); drawApps(); drawSheet();
    };
    // latihan: di luar jam sesi nilai dari selain owner tidak tampil di live dan terhapus 10 menit setelah tidak ada aktivitas
    const drawPractice = () => {
      const box = v.querySelector('#practice'); if (!box) return;
      const sx = sessions.find((x) => String(x.id) === String(S.sess));
      const list = sx ? [sx] : sessions.filter((x) => !x.locked);
      const jm = (JC.jmode || {}).mode || 'auto';
      if (jm !== 'auto') { box.innerHTML = ''; return; }   // mode manual owner: pita di atas konsol
      const pr = !JC.full && kind !== 'pantau' && list.length && !list.some(sessLive) && !list.every((x) => JC.today && x.day < JC.today);
      const past = !JC.full && list.length && list.every((x) => JC.today && x.day < JC.today);
      if (past) { box.innerHTML = `<div class="note info" style="margin:0 0 14px"><b>Sesi hari sebelumnya (${esc(JO.fmtDate(list[0].day, { weekday: "long", day: "numeric", month: "short" }))}).</b> Mode tinjau ulang: setiap perubahan, verifikasi, atau penghapusan wajib diberi catatan, tercatat di log, dan nilainya ditandai <b>Diubah</b>.</div>`; return; }
      box.innerHTML = pr ? `<div class="note warn" style="margin:0 0 14px"><b>Mode latihan.</b> ${sx ? esc(sessLabel2(sx)) + ' belum dimulai.' : 'Sesi hari ini belum dimulai.'} Nilai yang diisi sekarang ${noLive(ctx) ? '' : 'tidak tampil di live, '}tidak masuk hasil, dan terhapus otomatis 10 menit setelah tidak ada aktivitas. Mulai ${sx ? esc(hhmm({ start_time: new Date(sessOpen(sx).getTime() - 30 * 6e4).toTimeString().slice(0, 5) })) : '30 menit sebelum sesi'} semua nilai resmi dan permanen.</div>` : '';
    };
    const drawApps = () => {
      const box = v.querySelector('#apps');
      box.innerHTML = D.apparatus.map((a) => {
        const n = D.entries.filter((e) => e.scores[a.code] && e.scores[a.code].status === 'verified').length;
        const w = D.entries.filter((e) => e.scores[a.code] && e.scores[a.code].status === 'submitted').length;
        return `<button type="button" role="tab" data-a="${a.code}" aria-selected="${a.code === S.app}">${esc(a.id)}<small>${n}/${D.entries.filter((e) => e.status === 'aktif').length}${w ? ` · ${w} menunggu` : ''}</small></button>`;
      }).join('');
      box.querySelectorAll('[data-a]').forEach((b) => b.onclick = async () => { if (!(await leaveOk())) return; S.app = b.dataset.a; S.cur = ''; drawApps(); drawSheet(); });
      drawGroups();
    };
    // ---------- penyaring sesi & grup ----------
    // 13 Des: Ritmik punya urutan tampil per alat (app_order); bila ada, urutan itu yang dipakai
    const ON = (e) => (e && e.app_order && e.app_order[S.app]) || (e && e.start_order) || null;
    const rowsInView = () => { const r = D.entries.filter((e) => (!S.sess || String(e.session_id) === String(S.sess)) && (S.grp === '' || gk(e) === S.grp));
      return r.some((e) => e.app_order) ? r.slice().sort((p, q) => ((p.session_id || 0) - (q.session_id || 0)) || ((p.group_no || 99) - (q.group_no || 99)) || ((ON(p) || 9999) - (ON(q) || 9999))) : r; };
    function gk(e) { return e.group_label || String(e.group_no || ''); }
    // atlet kategori lain di sesi & grup yang sama (urutan kertas), ketuk untuk pindah kategori
    const othersFor = (rows) => { const ks = new Set(rows.map((e) => e.session_id + '|' + e.group_no)); return (D.others || []).filter((o) => ks.has(o.session_id + '|' + o.group_no)); };
    const withOthers = (rows) => { const all = rows.map((x) => ({ x })).concat(othersFor(rows).map((o) => ({ o })));
      const ord = (m) => { const r = m.x || m.o; return [r.session_id || 0, r.group_no || 99, ON(r) || 9999]; };
      const sIdx = {}; rows.forEach((r, k) => { if (!(r.session_id in sIdx)) sIdx[r.session_id] = k; });
      return all.sort((p, q) => { const a1 = ord(p), b1 = ord(q); return ((sIdx[a1[0]] ?? 0) - (sIdx[b1[0]] ?? 0)) || (a1[1] - b1[1]) || (a1[2] - b1[2]); }); };
    const othLbl = (o) => [o.level, o.age_label].filter(Boolean).join(' · ') || o.cat_name;
    const jumpOther = async (cat, id) => { if (!(await leaveOk())) return; S.cat = String(cat); S.cur = id; const jc = v.querySelector('#jc'); if (jc) jc.value = S.cat; load(); };
    const bindOthers = (root) => root.querySelectorAll('[data-xcat]').forEach((b) => b.onclick = () => jumpOther(b.dataset.xcat, b.dataset.xid));
    // 13 Des: verifikator menukar nilai satu alat antara dua atlet (nilai terisi ke atlet yang salah)
    const swapFlow = async (e) => {
      const appName = (D.apparatus.find((a) => a.code === S.app) || {}).id || S.app;
      const sc = e.scores[S.app]; const f = (x) => (x && x.total != null ? f3(x.total) : 'kosong');
      const same = (D.entries || []).filter((x) => x.entry_id !== e.entry_id && x.session_id === e.session_id && x.status === 'aktif');
      const oth = (D.others || []).filter((o) => o.session_id === e.session_id && o.status === 'aktif');
      const opt = same.map((x) => `<option value="${x.entry_id}">${x.start_order || ''} · ${esc(x.name)} · ${esc(x.club || '')} · ${appName}: ${f(x.scores[S.app])}</option>`).join('')
        + (oth.length ? `<optgroup label="Kategori lain di sesi ini">${oth.map((o) => `<option value="${o.entry_id}">${o.start_order || ''} · ${esc(o.name)} · ${esc([o.level, o.age_label].filter(Boolean).join(' '))}</option>`).join('')}</optgroup>` : '');
      const r = await ctx.dialog({ title: 'Tukar nilai dengan atlet lain', ok: 'Tukar nilai', okClass: 'btn-bad',
        body: `<p class="small">Pakai bila nilai ${esc(appName)} terisi ke atlet yang salah. Nilai <b>${esc(e.name)}</b> (${f(sc)}) dan nilai atlet yang dipilih saling ditukar, lengkap dengan isian D/E/penalti. Status ikut pindah; nilai terverifikasi tetap terverifikasi atas nama Anda. Tercatat di log.</p>
          <label class="field"><span class="f">Tukar dengan</span><select id="swb" required><option value="">Pilih atlet</option>${opt}</select></label>
          <label class="field"><span class="f">Alasan</span><input id="swn" autocomplete="off" placeholder="mis. nilai No 84 dan 85 tertukar saat input"></label>`,
        onOk: async (d) => {
          const bId = d.querySelector('#swb').value; const note = d.querySelector('#swn').value.trim();
          if (!bId) throw new Error('Pilih atlet yang nilainya tertukar.');
          if (note.length < 3) throw new Error('Tulis alasan singkat.');
          const res = await api('console_j_swap', { p_a: e.entry_id, p_b: bId, p_apparatus: S.app, p_note: note });
          return { res, bId };
        } });
      if (!r) return false;
      Object.entries(r.res.scores || {}).forEach(([id, scv]) => { const x = (D.entries || []).find((y) => y.entry_id === id); if (x) { if (scv) x.scores[S.app] = scv; else delete x.scores[S.app]; } });
      ctx.toast(noLive(ctx) ? 'Nilai ditukar.' : 'Nilai ditukar, live diperbarui.');
      PG = null; drawApps(); drawSheet();
      return true;
    };
    const drawGroups = () => {
      const box = v.querySelector('#grps');
      const base = D.entries.filter((e) => !S.sess || String(e.session_id) === String(S.sess));
      const gs = [...new Set(base.map(gk))].sort((a, b) => (a === '' ? 1 : b === '' ? -1 : (isNaN(a) || isNaN(b) ? a.localeCompare(b) : Number(a) - Number(b))));
      if (!gs.some((g) => g !== '')) { S.grp = ''; box.innerHTML = ''; return; }
      if (S.grp !== '' && !gs.includes(S.grp)) S.grp = '';
      box.innerHTML = `<div class="jgrps" role="tablist"><button type="button" role="tab" data-g="" aria-selected="${S.grp === ''}">Semua grup<small>${base.length}</small></button>${gs.filter((g) => g !== '').map((g) => `<button type="button" role="tab" data-g="${g}" aria-selected="${S.grp === g}">Grup ${g}<small>${base.filter((e) => gk(e) === g).length}</small></button>`).join('')}</div>`;
      box.querySelectorAll('[data-g]').forEach((b) => b.onclick = async () => { if (!(await leaveOk())) return; S.grp = b.dataset.g; S.cur = ''; drawGroups(); drawSheet(); });
    };
    let PG = null;                             // formulir halaman per atlet yang sedang terbuka
    const canDns = kind !== 'pantau' && ['asjur', 'verifikator', 'owner', 'superadmin'].includes(role0);
    const setDns = async (e, on) => {
      const ok = await ctx.dialog(on ? { title: 'Tandai tidak tampil (DNS)?', ok: 'Tandai DNS', okClass: 'btn-bad',
          body: `<p><b>${esc(e.name)}</b> ditandai <b>DNS</b> untuk seluruh kategori ini (semua alat). Atlet ${noLive(ctx) ? '' : 'tidak tampil di live dan '}tercatat DNS di hasil. Bisa dibatalkan kapan saja sebelum hasil resmi.</p><p class="small muted">Bila atlet hanya melewatkan satu alat, jangan pakai DNS: isi nilai 0 di alat itu.</p>` }
        : { title: 'Batalkan DNS?', ok: 'Batalkan DNS', body: `<p><b>${esc(e.name)}</b> kembali aktif dan bisa dinilai.</p>` });
      if (!ok) return;
      try { await api('console_j_dns', { p_entry: e.entry_id, p_dns: on }); ctx.toast(on ? 'Ditandai DNS.' : 'DNS dibatalkan.'); PG = null; await load(true); }
      catch (err) { ctx.toast(err.message, 'bad'); }
    };
    const leaveOk = async () => {
      if (!PG || !PG.dirty()) return true;
      return !!(await ctx.dialog({ title: 'Nilai belum dikirim', ok: 'Tinggalkan tanpa menyimpan', okClass: 'btn-bad', cancel: 'Kembali ke atlet ini',
        body: `<p>Isian untuk <b>${esc(PG.name)}</b> berubah tetapi belum disimpan atau dikirim.</p>` }));
    };
    const drawSheet = () => {
      if (S.view === 'page') return drawPage();
      PG = null;
      const panel = D.panels[S.app] || { slots: [] };
      const withA = hasA(panel);
      const rows = rowsInView();
      if (!rows.length) { sheetBox.innerHTML = `<p class="empty">Belum ada atlet lunas di kategori ini.${JC.mode === 'dummy' ? '' : ''}</p>`; return; }
      const runs = Math.max(1, panel.runs || 1); const art = panel.sheet === 'artistik'; const rg = isRG(panel); const fest = isFest(panel);
      sheetBox.innerHTML = `<div class="tbl-wrap"><table class="tbl jsheet"><thead><tr><th class="c">#</th><th>Atlet</th>
          ${runs > 1 ? Array.from({ length: runs }, (_, k) => `<th class="r">Lompatan ${k + 1}</th>`).join('') : ''}
          ${rg ? '<th class="r">DB</th><th class="r">DA</th><th class="r">A</th><th class="r">E</th><th class="r">Penalty</th><th class="r">Total score</th>'
            : `<th class="r">D</th><th class="r">${art ? 'Rerata E' : fest ? 'E (pengurangan)' : 'E'}</th>${withA ? '<th class="r">A</th>' : ''}<th class="r">${fest ? 'Penalti' : 'Pen'}</th><th class="r">${runs > 1 ? 'Average' : art || fest ? 'Nilai Akhir' : 'Total'}</th>`}<th>Status</th></tr></thead><tbody>
        ${withOthers(rows).map((m) => { if (m.o) { const o = m.o; return `<tr class="click jl-oth-tr" data-xcat="${o.category_id}" data-xid="${o.entry_id}"><td class="c">${ON(o) || ''}</td><td colspan="20"><strong>${esc(o.name)}</strong> <span class="pill">${esc(othLbl(o))}</span><br><span class="tiny muted">Kategori lain, grup yang sama. Ketuk untuk pindah ke ${esc(o.cat_name)}.</span></td></tr>`; }
          const e = m.x; const i = rows.indexOf(e); const sc = e.scores[S.app]; const cr = sc ? calc(panel, sc.slots || {}) : null; const fl = sc && sc.flags && sc.flags.length;
          return `<tr class="${e.status === 'aktif' || (e.status === 'dns' && canDns) ? 'click' : 'muted'}" data-e="${e.entry_id}">
            <td class="c">${ON(e) || i + 1}</td>
            <td><strong>${esc(e.name)}</strong>${e.status === 'dns' ? ' <span class="pill bad">DNS</span>' : ''}<br><span class="tiny muted">${esc(e.club || '')}</span></td>
            ${runs > 1 ? Array.from({ length: runs }, (_, k) => `<td class="r num">${cr && cr.runs[k] && cr.runs[k].akhir != null ? f3(cr.runs[k].akhir) : ''}</td>`).join('') : ''}
            ${rg ? `<td class="r num">${sc ? f3(sv(sc.slots, 'DB')) : ''}</td><td class="r num">${sc ? f3(sv(sc.slots, 'DA')) : ''}</td><td class="r num">${sc ? f3(sc.a) : ''}</td><td class="r num">${sc ? f3(sc.e) : ''}</td>`
              : `<td class="r num">${sc ? f3(sc.d) : ''}</td><td class="r num">${sc ? (fest ? fE(sc.e) : f3(sc.e)) : ''}</td>${withA ? `<td class="r num">${sc ? f3(sc.a) : ''}</td>` : ''}`}
            <td class="r num">${sc && Number(sc.pen) ? '-' + f3(sc.pen) : ''}</td><td class="r num"><strong>${sc ? f3(sc.total) : ''}</strong></td>
            <td>${pill(sc && sc.status)}${sc ? chgBadge(sc.changes, esc) : ''}${sc && sc.practice ? ' <span class="pill">Latihan</span>' : ''}${fl ? ' <span class="pill warn" title="Rerata / Nilai Akhir diketik manual">Manual</span>' : ''}${sc && sc.status === 'returned' && sc.note ? `<br><span class="tiny" style="color:var(--bad)">${esc(sc.note)}</span>` : ''}</td></tr>`; }).join('')}
        </tbody></table></div>
        <p class="tiny muted" style="margin-top:8px">Panel ${esc(S.app)}: ${panel.slots.map((x) => esc(x.label)).join(', ')}${runs > 1 ? ` · ${runs} lompatan, nilai alat = rata-rata Nilai Akhir` : ''}. ${rg ? 'D = DB + DA; Total score = DB + DA + A + E − Penalty' : fest ? 'Festival: D = 10 (otomatis); Nilai Akhir = D − E (pengurangan) − Penalti.' : `${art ? 'Rerata' : 'D, E, A'} = rata-rata isian (4 isian atau lebih: tertinggi dan terendah dibuang)${panel.e_mode === 'deduction' ? `; E = ${panel.e_base} − rata-rata pengurangan` : ''}; Pen = jumlah.`}</p>`;
      bindOthers(sheetBox);
      sheetBox.querySelectorAll('tr[data-e]').forEach((tr) => tr.onclick = () => {
        const e = D.entries.find((x) => x.entry_id === tr.dataset.e);
        if (e.status === 'dns') { if (canDns) setDns(e, false); return; }
        if (e.status !== 'aktif') return;
        openEditor(e);
      });
    };
    // ---------- editor satu atlet x satu alat ----------
    const openEditor = (e, draft) => {
      const panel = D.panels[S.app] || { slots: [] };
      const sc = e.scores[S.app] || null;
      const st = sc ? sc.status : null;
      const role = ctx.ME.role;
      const sup = role === 'owner' || role === 'superadmin';
      // 12 Des 2026: Penilaian = tombol asjur saja (Kirim); verifikasi hanya di halaman verifikasi
      const canEnter = kind === 'asjur' && (!st || st === 'draft' || st === 'returned');
      const canVer = kind === 'verif';
      const editable = kind !== 'pantau' && (canEnter || (canVer));
      const appName = (D.apparatus.find((a) => a.code === S.app) || {}).id || S.app;
      const dlg = document.getElementById('dlg');
      const btns = [];
      if (kind !== 'pantau') {
        if (canEnter) { btns.push(['draft', 'Simpan draf', 'btn-ghost']); btns.push(['submit', 'Kirim', 'btn-primary morph']); }
        if (kind === 'asjur' && st === 'submitted') btns.push(['unsubmit', 'Tarik kembali', 'btn-ghost']);
        if (canVer && st === 'submitted') btns.push(['return', 'Kembalikan ke asjur', 'btn-ghost']);
        if (canVer && st === 'verified') { btns.push(['unverify', 'Batalkan verifikasi', 'btn-ghost']); btns.push(['correct', 'Timpa nilai', 'btn-primary']); }
        if (sc && (canVer || (canEnter && st !== 'submitted'))) btns.push(['clear', 'Hapus nilai', 'btn-bad']);
        if (canVer && st !== 'verified') btns.push(['verify', VERIFY_LBL(st), 'btn-primary morph jp-verify']);
      }
      if (canDns) btns.unshift(['dns', 'Tidak tampil (DNS)', 'btn-bad']);
      const cur = draft || (sc ? sc.slots : {});
      const rs = (D.roster && e.session_id && D.roster[e.session_id]) || {};
      const nm = rs[S.app] || {};
      const crew = [['KETUA', 'Ketua panel'], ['ASJUR', 'Asisten juri'], ['VERIF', 'Verifikator']].filter(([k]) => nm[k]).map(([k, l]) => `${l}: ${esc(nm[k].name)}`)
        .concat(rs['*'] && rs['*'].TD ? [`TD: ${esc(rs['*'].TD.name)}`] : []);
      dlg.style.maxWidth = 'min(860px, calc(100% - 24px))';
      dlg.innerHTML = `<form method="dialog" novalidate class="jed"><div class="dlg-head"><h2 style="margin:0;font-size:1.15rem">${esc(e.name)}</h2>
          <div class="small muted">${esc(e.club || '')} · ${esc(appName)} · ${pill(st)}${sc ? chgBadge(sc.changes, esc) : ''}</div>${sc && sc.changes && sc.changes.length ? `<div class="tiny" style="margin-top:4px;white-space:pre-line;color:var(--warn-ink,#8a5a00)">${esc(chgTitle(sc.changes))}</div>` : ''}</div>
        <div class="dlg-body">
          ${st === 'returned' && sc.note ? `<p class="note bad small">Dikembalikan verifikator: ${esc(sc.note)}</p>` : ''}
          ${sc && sc.verified_by ? `<p class="small muted">Diverifikasi ${esc(sc.verified_by)} ${ctx.dt(sc.verified_at)}${sc.entered_by ? ` · diisi ${esc(sc.entered_by)}` : ''}</p>` : sc && sc.entered_by ? `<p class="small muted">Diisi ${esc(sc.entered_by)} ${ctx.dt(sc.updated_at)}</p>` : ''}
          ${crew.length ? `<p class="small muted" style="margin:0 0 4px">${crew.join(' · ')}</p>` : ''}
          ${formHtml(panel, cur, editable, esc, nm)}
          <div data-err></div>
        </div>
        <div class="dlg-foot jfoot"><button type="button" class="btn btn-ghost" data-x>Tutup</button>${btns.map(([a, l, c]) => `<button type="button" class="btn ${c}" data-act="${a}" data-lbl="${l}">${isAsync(a) ? rollHtml(l) : l}</button>`).join('')}</div></form>`;
      dlg.showModal();
      let SL = null;
      const F = bindForm(dlg, panel, { esc, onEnterLast: () => { const def = dlg.querySelector('button[data-act=submit]') || dlg.querySelector('button[data-act=correct]') || dlg.querySelector('button[data-act=verify]'); if (def) def.focus(); if (def && def.dataset.act !== 'verify') def.click(); } });
      const read = F.read;
      const firstEmpty = F.nav.find((i) => !i.value) || F.nav[0];
      if (firstEmpty && editable) setTimeout(() => { firstEmpty.focus(); }, 30);
      dlg.querySelector('[data-x]').onclick = () => dlg.close();
      const handle = async (act, fx) => {
        let note = null; let closed = false;
        if (act === 'dns') { dlg.close(); await new Promise((r) => setTimeout(r, 40)); setDns(e, true); return 'cancel'; }
        if (act === 'swap') { dlg.close(); await new Promise((r) => setTimeout(r, 40)); await swapFlow(e); return 'cancel'; }
        const slots = ['unsubmit', 'return', 'unverify', 'clear'].includes(act) ? null : read();
        if (['submit', 'verify', 'correct'].includes(act) && !F.guard()) return;
        const fixAsj = act === 'verify' && st === 'submitted' && slots && slotsChanged((e.scores[S.app] || {}).slots, slots);
        const pastOnly = pastE(e) && act !== 'draft' && !(fixAsj || ['return', 'unverify', 'correct'].includes(act) || (act === 'clear' && st === 'verified'));
        const needNote = fixAsj || pastOnly || ['return', 'unverify', 'correct'].includes(act) || (act === 'clear' && st === 'verified');
        if (['submit', 'verify'].includes(act) && slots) {
          const fl = calc(panel, slots).flags;
          if (fl.length) {
            dlg.close(); await new Promise((r) => setTimeout(r, 40));
            const ok = await ctx.dialog({ title: 'Ada nilai yang diubah manual', ok: act === 'submit' ? 'Tetap kirim' : 'Tetap verifikasi',
              body: `<p>Rerata / Nilai Akhir berikut diketik manual, bukan hitungan otomatis. Tercatat di log dan terlihat oleh verifikator dan TD di konsol juri (tidak tampil di live view, situs, atau PDF resmi).</p><ul>${fl.map((f) => `<li>${esc(flagText(f, panel.runs || 1))}</li>`).join('')}</ul>` });
            if (!ok) { openEditor(e, slots); return 'cancel'; }
            closed = true;
          }
        }
        if (needNote) {
          dlg.close(); closed = true; await new Promise((r) => setTimeout(r, 40));
          note = await ctx.askReason(pastOnly ? 'Catatan perubahan (sesi hari sebelumnya)' : fixAsj ? 'Nilai berbeda dengan kertas juri' : act === 'return' ? 'Kembalikan ke asisten juri' : act === 'unverify' ? 'Batalkan verifikasi' : act === 'correct' ? 'Timpa nilai terverifikasi' : 'Hapus nilai terverifikasi',
            fixAsj ? 'Alasan (mis. E2 di kertas 8,40, terketik 8,04)' : act === 'return' ? 'Catatan (mis. E2 salah ketik, cek lembar juri)' : 'Alasan', { min: act === 'return' ? 2 : 3, intro: act === 'correct' && slots ? `Nilai lama ${f3((sc || {}).total)} akan ditimpa menjadi ${f3(calc(panel, slots).total)}. Tercatat di log atas nama Anda.` : undefined });
          if (note == null) { openEditor(e, slots || undefined); return 'cancel'; }
        } else if (!closed) {
          dlg.querySelectorAll('button[data-act]').forEach((x) => { x.disabled = true; });
          if (fx) { const fb = dlg.querySelector(`button[data-act=${act}]`); if (fb) fb.disabled = false; fx.busy(); }
        }
        try {
          const r = await api('console_j_save', { p_entry: e.entry_id, p_apparatus: S.app, p_slots: slots, p_action: act, p_note: note });
          if (r.score) e.scores[S.app] = r.score; else delete e.scores[S.app];
          if (fx && !closed && dlg.open) await fx.ok();
          ctx.toast({ draft: 'Draf disimpan.', submit: noLive(ctx) ? 'Terkirim ke verifikator.' : 'Terkirim, tampil di live.', unsubmit: 'Ditarik kembali.', verify: 'Terverifikasi, cocok dengan kertas juri.', correct: noLive(ctx) ? 'Nilai ditimpa.' : 'Nilai ditimpa, live diperbarui.', return: 'Dikembalikan ke asisten juri.', unverify: noLive(ctx) ? 'Verifikasi dibatalkan.' : 'Verifikasi dibatalkan, dihapus dari live.', clear: 'Nilai dihapus.' }[act]);
          if (dlg.open) dlg.close();
          drawApps(); drawSheet();
          // lanjut otomatis ke atlet berikutnya yang belum dinilai di alat ini
          if (act === 'submit' || (act === 'verify' && !st)) {
            const idx = D.entries.findIndex((x) => x.entry_id === e.entry_id);
            const nx = D.entries.slice(idx + 1).find((x) => x.status === 'aktif' && (!x.scores[S.app] || ['draft', 'returned'].includes(x.scores[S.app].status)));
            if (nx) openEditor(nx);
          }
          return true;
        } catch (err) {
          if (closed) { ctx.toast(err.message, 'bad'); openEditor(e, slots || undefined); return 'cancel'; }
          dlg.querySelector('[data-err]').innerHTML = `<p class="note bad" style="margin-top:12px">${esc(err.message)}</p>`;
          dlg.querySelectorAll('button[data-act]').forEach((x) => { x.disabled = false; });
          if (fx) await fx.fail();
          return false;
        }
      };
      dlg.querySelectorAll('button[data-act]').forEach((b) => b.onclick = () => handle(b.dataset.act, fxFor(b)));
    };

    // ---------- halaman per atlet ----------
    const ini = (n) => String(n || '').split(/\s+/).filter(Boolean).slice(0, 2).map((w) => w[0]).join('').toUpperCase();
    const GEN = { M: 'Putra', F: 'Putri' };
    const loadPhotos = async (list) => {
      const ids = []; list.forEach((e) => (e.athletes || []).forEach((a) => { if (a.has_photo && !PH.has(a.id)) ids.push(a.id); }));
      for (let i = 0; i < ids.length; i += 60) {
        const part = ids.slice(i, i + 60); part.forEach((id) => PH.set(id, null));
        try { const r = await api('console_j_photos', { p_ids: part }); part.forEach((id) => PH.set(id, r[id] || '')); } catch (e) { part.forEach((id) => PH.delete(id)); }
      }
      sheetBox.querySelectorAll('[data-ph]').forEach((el) => { const u = PH.get(el.dataset.ph); if (u) el.outerHTML = `<img class="jp-pic" src="${u}" alt="">`; });
      sheetBox.querySelectorAll('[data-lph]').forEach((el) => { const u = PH.get(el.dataset.lph); if (u) el.outerHTML = `<img class="jl-pic" src="${u}" alt="">`; });
    };
    const done = (e) => { const sc = e.scores[S.app]; return sc && ['submitted', 'verified'].includes(sc.status); };
    const dot = (e) => { const st = e.scores[S.app] && e.scores[S.app].status; return e.status === 'dns' ? '<span class="jl-st dns">DNS</span>' : st === 'verified' ? '<span class="jl-st ok" title="Terverifikasi">&#10003;</span>' : st === 'submitted' ? '<span class="jl-st sent" title="Menunggu verifikasi">&#10003;</span>' : st === 'returned' ? '<span class="jl-st bad" title="Dikembalikan">!</span>' : st === 'draft' ? '<span class="jl-st draft" title="Draf"></span>' : '<span class="jl-st"></span>'; };
    const drawPage = () => {
      const rows = rowsInView();
      if (!rows.length) { PG = null; sheetBox.innerHTML = '<p class="empty">Belum ada atlet lunas di pilihan ini.</p>'; return; }
      let i = rows.findIndex((x) => x.entry_id === S.cur);
      if (i < 0) { i = rows.findIndex((x) => x.status === 'aktif' && !done(x)); if (i < 0) i = 0; }
      const e = rows[i]; S.cur = e.entry_id;
      const panel = D.panels[S.app] || { slots: [] };
      const sc = e.scores[S.app] || null; const st = sc ? sc.status : null;
      const sup = role0 === 'owner' || role0 === 'superadmin';
      const dns = e.status !== 'aktif';
      void sup;
      const canEnter = !dns && kind === 'asjur' && (!st || st === 'draft' || st === 'returned');
      const canVer = !dns && kind === 'verif';
      const editable = kind !== 'pantau' && (canEnter || canVer);
      const btns = [];
      if (canDns && e.status === 'aktif') btns.push(['dns', 'Tidak tampil (DNS)', 'btn-bad jp-dns']);
      if (kind !== 'pantau' && !dns) {
        if (kind === 'asjur' && st === 'submitted') btns.push(['unsubmit', 'Tarik kembali', 'btn-ghost']);
        if (canVer && st === 'submitted') btns.push(['return', 'Kembalikan ke asjur', 'btn-ghost']);
        if (sc && (canVer || (canEnter && st !== 'submitted'))) btns.push(['clear', 'Hapus nilai', 'btn-bad']);
        if (canVer && st === 'verified') { btns.push(['unverify', 'Batalkan verifikasi', 'btn-ghost']); btns.push(['correct', 'Timpa nilai', 'btn-primary']); }
        if (canEnter) { btns.push(['draft', 'Simpan draf', 'btn-ghost']); btns.push(['submit', 'Kirim', 'btn-primary morph jp-send']); }
        if (canVer && st !== 'verified') btns.push(['verify', VERIFY_LBL(st), 'btn-primary morph jp-verify']);
      }
      if (canDns && e.status === 'dns') btns.push(['undns', 'Batalkan DNS', 'btn-primary']);
      const appName = (D.apparatus.find((a) => a.code === S.app) || {}).id || S.app;
      const rs = (D.roster && e.session_id && D.roster[e.session_id]) || {}; const nm = rs[S.app] || {};
      const crew = [['KETUA', 'Ketua panel'], ['ASJUR', 'Asisten juri'], ['VERIF', 'Verifikator']].filter(([k]) => nm[k]).map(([k, l]) => `${l}: ${esc(nm[k].name)}`);
      const ath = e.athletes && e.athletes.length ? e.athletes : [{ name: e.name }];
      const solo = ath.length === 1;
      const pic = (a, cls) => (a.id && PH.get(a.id) ? `<img class="${cls}" src="${PH.get(a.id)}" alt="">` : `<span class="${cls} ini" ${a.id && a.has_photo ? `data-${cls === 'jp-pic' ? 'ph' : 'lph'}="${a.id}"` : ''}><b>${esc(ini(a.name))}</b></span>`);
      const idBlock = (a) => `<div class="jp-id${solo ? '' : ' sm'}">${pic(a, 'jp-pic')}<div class="jp-info">
          ${a.athlete_no ? `<span class="bib">${esc(a.athlete_no)}</span>` : ''}<h2>${esc(a.name)}</h2>
          ${a.birth_date ? `<p class="jp-meta">${esc([a.age ? a.age + ' tahun' : '', GEN[a.gender] || ''].filter(Boolean).join(' · '))}<span class="muted"> · lahir ${esc(JO.fmtDate(a.birth_date))}</span></p>` : ''}
          ${solo ? `<p class="jp-club">${esc(e.club || '')}</p>` : ''}
          ${a.kab_kota || a.province ? `<p class="jp-city">${esc([a.kab_kota, a.province].filter(Boolean).join(', '))}</p>` : ''}</div></div>`;
      const where = [e.session, (e.group_label || e.group_no) ? 'Grup ' + (e.group_label || e.group_no) : '', ON(e) ? 'Urutan ' + ON(e) : ''].filter(Boolean).join(' · ');
      sheetBox.innerHTML = `<div class="jp">
        <aside class="jp-list" aria-label="Daftar atlet"><ol>${withOthers(rows).map((m) => { if (m.o) { const o = m.o; return `<li class="jl-oth"><button type="button" data-xcat="${o.category_id}" data-xid="${o.entry_id}" title="Pindah ke ${esc(o.cat_name)}">
            <span class="jl-n">${ON(o) || ''}</span><span class="jl-pic ini"><b>${esc(ini(o.name))}</b></span><span class="jl-nm">${esc(o.name)}<small><b>${esc(othLbl(o))}</b> · ketuk untuk pindah</small></span><span class="jl-st go">&rsaquo;</span></button></li>`; }
            const x = m.x; const k = rows.indexOf(x); return `<li><button type="button" data-go="${x.entry_id}" aria-current="${k === i}" class="${x.status !== 'aktif' ? 'off' : ''}">
            <span class="jl-n">${ON(x) || k + 1}</span>${(x.athletes && x.athletes[0]) ? pic(x.athletes[0], 'jl-pic') : `<span class="jl-pic ini"><b>${esc(ini(x.name))}</b></span>`}<span class="jl-nm">${esc(x.name)}<small>${esc(x.club || '')}</small></span>${dot(x)}</button></li>`; }).join('')}</ol></aside>
        <section class="card jp-main">
          <div class="jp-top"><span class="jp-count">Atlet <b>${i + 1}</b> dari ${rows.length}</span><span>${pill(st)}${sc ? chgBadge(sc.changes, esc) : ''}${sc && sc.practice ? ' <span class="pill">Latihan</span>' : ''}${dns ? ' <span class="pill bad">DNS, tidak tampil</span>' : ''}</span></div>
          ${ath.map(idBlock).join('')}
          ${solo ? '' : `<p class="jp-club" style="margin:6px 0 0">${esc(e.club || '')}</p>`}
          <div class="jp-cat"><span>${esc(D.category.name)}</span>${where ? `<span>${esc(where)}</span>` : ''}</div>
          <div class="jp-app"><span class="jp-app-k">Alat</span><b>${esc(appName)}</b><span class="muted">${esc(S.app)}</span></div>
          ${st === 'returned' && sc.note ? `<p class="note bad small">Dikembalikan verifikator: ${esc(sc.note)}</p>` : ''}
          ${sc && sc.verified_by ? `<p class="small muted" style="margin:0 0 4px">Diverifikasi ${esc(sc.verified_by)} ${ctx.dt(sc.verified_at)}${sc.entered_by ? ` · diisi ${esc(sc.entered_by)}` : ''}</p>` : sc && sc.entered_by ? `<p class="small muted" style="margin:0 0 4px">Diisi ${esc(sc.entered_by)} ${ctx.dt(sc.updated_at)}</p>` : ''}
          ${crew.length ? `<p class="small muted" style="margin:0 0 4px">${crew.join(' · ')}</p>` : ''}
          <div class="jp-form">${formHtml(panel, sc ? sc.slots || {} : {}, editable, esc, nm)}</div>
          <div data-err></div>
          ${btns.length ? `<div class="jp-acts">${btns.map(([a, l, c]) => `<button type="button" class="btn ${c}" data-act="${a}" data-lbl="${l}">${isAsync(a) ? rollHtml(l) : l}</button>`).join('')}</div>` : ''}
          <div class="jp-nav"><button type="button" class="btn btn-ghost" data-nav="-1" ${i === 0 ? 'disabled' : ''}>&larr; Sebelumnya</button>
            <button type="button" class="btn btn-ghost" data-nav="1" ${i === rows.length - 1 ? 'disabled' : ''}>Berikutnya &rarr;</button></div>
        </section></div>`;
      const main = sheetBox.querySelector('.jp-main');
      let SL = null;
      const F = bindForm(main, panel, { esc, onEnterLast: () => { const def = main.querySelector('button[data-act=submit]') || main.querySelector('button[data-act=correct]') || main.querySelector('button[data-act=verify]'); if (def) def.focus(); if (def && def.dataset.act !== 'verify') def.click(); } });
      const snap = JSON.stringify(F.read());
      PG = { name: e.name, dirty: () => editable && JSON.stringify(F.read()) !== snap };
      const cl = sheetBox.querySelector('.jp-list [aria-current=true]'); if (cl) cl.scrollIntoView({ block: 'nearest', inline: 'center' });
      const go = async (id) => { if (id === S.cur || !(await leaveOk())) return; S.cur = id; drawPage(); window.scrollTo({ top: Math.max(0, sheetBox.getBoundingClientRect().top + window.scrollY - 90), behavior: 'smooth' }); };
      sheetBox.querySelectorAll('[data-go]').forEach((b) => b.onclick = () => go(b.dataset.go));
      bindOthers(sheetBox);
      sheetBox.querySelectorAll('[data-nav]').forEach((b) => b.onclick = () => { const r = rows[i + Number(b.dataset.nav)]; if (r) go(r.entry_id); });
      if (editable && !('ontouchstart' in window)) { const fe = F.nav.find((x) => !x.value) || F.nav[0]; if (fe) setTimeout(() => fe.focus({ preventScroll: true }), 30); }
      const setBusy = (on, keep) => main.querySelectorAll('button[data-act],[data-nav]').forEach((x) => { if (x === keep) return; x.disabled = on || (x.dataset.nav === '-1' && i === 0) || (x.dataset.nav === '1' && i === rows.length - 1); });
      const runAct = async (act, fx, keep) => {
        let note = null;
        if (act === 'dns' || act === 'undns') { setDns(e, act === 'dns'); return 'cancel'; }
        if (act === 'swap') { if (!(await leaveOk())) return 'cancel'; await swapFlow(e); return 'cancel'; }
        const slots = ['unsubmit', 'return', 'unverify', 'clear'].includes(act) ? null : F.read();
        if (['submit', 'verify', 'correct'].includes(act) && !F.guard()) return 'cancel';
        if (['submit', 'verify'].includes(act) && slots) {
          const fl = calc(panel, slots).flags;
          if (fl.length && !(await ctx.dialog({ title: 'Ada nilai yang diubah manual', ok: act === 'submit' ? 'Tetap kirim' : 'Tetap verifikasi',
            body: `<p>Rerata / Nilai Akhir berikut diketik manual, bukan hitungan otomatis. Tercatat di log dan terlihat oleh verifikator dan TD.</p><ul>${fl.map((f) => `<li>${esc(flagText(f, panel.runs || 1))}</li>`).join('')}</ul>` }))) return 'cancel';
        }
        const fixAsj = act === 'verify' && st === 'submitted' && slots && slotsChanged((e.scores[S.app] || {}).slots, slots);
        const pastOnly = pastE(e) && act !== 'draft' && !(fixAsj || ['return', 'unverify', 'correct'].includes(act) || (act === 'clear' && st === 'verified'));
        if (pastOnly || fixAsj || ['return', 'unverify', 'correct'].includes(act) || (act === 'clear' && st === 'verified')) {
          note = await ctx.askReason(pastOnly ? 'Catatan perubahan (sesi hari sebelumnya)' : fixAsj ? 'Nilai berbeda dengan kertas juri' : act === 'return' ? 'Kembalikan ke asisten juri' : act === 'unverify' ? 'Batalkan verifikasi' : act === 'correct' ? 'Timpa nilai terverifikasi' : 'Hapus nilai terverifikasi',
            fixAsj ? 'Alasan (mis. E2 di kertas 8,40, terketik 8,04)' : act === 'return' ? 'Catatan (mis. E2 salah ketik, cek lembar juri)' : 'Alasan', { min: act === 'return' ? 2 : 3, intro: act === 'correct' && slots ? `Nilai lama ${f3((sc || {}).total)} akan ditimpa menjadi ${f3(calc(panel, slots).total)}. Tercatat di log atas nama Anda.` : undefined });
          if (note == null) return 'cancel';
        }
        setBusy(true, keep); main.querySelector('[data-err]').innerHTML = ''; if (fx) fx.busy();
        try {
          const r = await api('console_j_save', { p_entry: e.entry_id, p_apparatus: S.app, p_slots: slots, p_action: act, p_note: note });
          if (r.score) e.scores[S.app] = r.score; else delete e.scores[S.app];
          if (fx) await fx.ok();
          if (act !== 'submit') ctx.toast({ draft: 'Draf disimpan.', submit: noLive(ctx) ? 'Terkirim ke verifikator.' : 'Terkirim, tampil di live.', unsubmit: 'Ditarik kembali.', verify: 'Terverifikasi, cocok dengan kertas juri.', correct: noLive(ctx) ? 'Nilai ditimpa.' : 'Nilai ditimpa, live diperbarui.', return: 'Dikembalikan ke asisten juri.', unverify: noLive(ctx) ? 'Verifikasi dibatalkan.' : 'Verifikasi dibatalkan, dihapus dari live.', clear: 'Nilai dihapus.' }[act]);
          PG = null;
          if (act === 'submit' || (act === 'verify' && !st)) {
            const nx = rows.slice(i + 1).find((x) => x.status === 'aktif' && !done(x)) || rows[i + 1];
            if (nx) S.cur = nx.entry_id;
          }
          drawApps(); drawSheet();
          if (S.cur !== e.entry_id) window.scrollTo({ top: Math.max(0, sheetBox.getBoundingClientRect().top + window.scrollY - 90), behavior: 'smooth' });
          return true;
        } catch (err) {
          main.querySelector('[data-err]').innerHTML = `<p class="note bad" style="margin-top:12px">${esc(err.message)}</p>`; setBusy(false, keep);
          if (fx) await fx.fail();
          return false;
        }
      };
      main.querySelectorAll('button[data-act]').forEach((b) => b.onclick = () => runAct(b.dataset.act, fxFor(b), isAsync(b.dataset.act) ? b : null));
      loadPhotos(rows);
    };
    const jc = v.querySelector('#jc');
    jc.onchange = async (ev) => { if (!(await leaveOk())) { ev.target.value = S.cat; return; } S.cat = ev.target.value; S.cur = ''; S.grp = ''; load(); };
    const js = v.querySelector('#js');
    if (js) js.onchange = async (ev) => {
      if (!(await leaveOk())) { ev.target.value = S.sess; return; }
      S.sess = ev.target.value; S.cur = ''; S.grp = ''; drawPractice();
      jc.innerHTML = catOptions(S.cat, inSess);
      if (!JC.categories.some((c) => String(c.id) === String(S.cat) && inSess(c))) { const f = JC.categories.find((c) => inSess(c) && c.paid > 0) || JC.categories.find(inSess); S.cat = f ? String(f.id) : ''; jc.value = S.cat; }
      load();
    };
    v.querySelectorAll('input[name=jv]').forEach((r) => r.onchange = async () => { if (!(await leaveOk())) { v.querySelector(`input[name=jv][value=${S.view}]`).checked = true; return; } S.view = r.value; drawSheet(); });
    await load();
    // segarkan status setiap 5 detik saat tidak sedang mengetik
    ctx.setPageTimer(async () => { if (document.getElementById('dlg').open || !v.isConnected) return; if (PG && (PG.dirty() || v.contains(document.activeElement) && document.activeElement.matches('input'))) return; try { await load(true); } catch (e) {} }, 5000);
  }

  // =====================================================================
  //  VERIFIKASI: antrean nilai yang dikirim asisten juri
  // =====================================================================
  async function verifPage(v, ctx) {
    const { esc, api } = ctx;
    await loadCats(ctx, true);
    v.innerHTML = `<h1>Verifikasi nilai</h1><p class="muted">Nilai yang dikirim asisten juri. ${noLive(ctx) ? 'Cocokkan dengan kertas juri, lalu verifikasi. Nilai tampil untuk umum hanya setelah hasil dikonfirmasi.' : 'Verifikasi = langsung tampil di Public Live View (belum resmi sampai dikonfirmasi TD).'}</p>${modeBanner(ctx)}
      <div class="tabs"><button data-t="q" aria-selected="true">Antrean <span id="qn"></span></button><button data-t="s" aria-selected="false">Lembar kategori</button></div><div id="qf" class="qf"></div><div id="vb"></div>`;
    const vb = v.querySelector('#vb');
    let tab = 'q', Q = [], busy = false;
    // 13 Des 2026: saring antrean per kategori dan alat (pilihan diingat selama konsol terbuka)
    const qf = v.querySelector('#qf');
    const APN = { VT: 'Meja lompat', UB: 'Palang bertingkat', BB: 'Balok', FX: 'Lantai', PH: 'Kuda pelana', SR: 'Gelang', PB: 'Palang sejajar', HB: 'Palang tunggal' };
    const APO = ['VT', 'UB', 'BB', 'FX', 'PH', 'SR', 'PB', 'HB'];
    const inCat = (x) => !QF.cat || String(x.category_id) === QF.cat;
    const shown = (x) => inCat(x) && (!QF.app || x.apparatus === QF.app);
    let qfSig = '';
    const drawFilters = () => {
      if (tab !== 'q') { qf.hidden = true; return; } qf.hidden = false;
      // 14 Des: semua kategori & alat yang bertanding hari ini selalu tampil (0 = belum ada kiriman), agar tidak dikira hilang
      const sesDay = {}; ((JC && JC.sessions) || []).forEach((x) => { sesDay[x.id] = x.day; });
      const today = (JC && JC.today) || '';
      const todayCats = ((JC && JC.categories) || []).filter((c) => (c.session_ids || []).some((sid) => !today || sesDay[sid] === today));
      const cats = new Map(); todayCats.forEach((c) => cats.set(String(c.id), { name: c.name, n: 0, apps: c.apparatus || [] }));
      Q.forEach((x) => { const k = String(x.category_id); const c = cats.get(k) || { name: x.category, n: 0, apps: [] }; c.n++; cats.set(k, c); });
      if (QF.cat && !cats.has(QF.cat)) cats.set(QF.cat, { name: (JC && (JC.categories.find((c) => String(c.id) === QF.cat) || {}).name) || 'Kategori pilihan', n: 0, apps: [] });
      const apps = new Map();
      [...cats].forEach(([k, c]) => { if (!QF.cat || QF.cat === k) (c.apps || []).forEach((a) => { if (!apps.has(a)) apps.set(a, 0); }); });
      Q.filter(inCat).forEach((x) => apps.set(x.apparatus, (apps.get(x.apparatus) || 0) + 1));
      if (QF.app && !apps.has(QF.app)) apps.set(QF.app, 0);
      const appKeys = [...apps.keys()].sort((a, b) => (APO.indexOf(a) + 99) % 99 - (APO.indexOf(b) + 99) % 99 || a.localeCompare(b));
      const nCat = Q.filter(inCat).length;
      const sig = JSON.stringify([QF, [...cats], appKeys.map((k) => [k, apps.get(k)]), Q.length]);
      if (sig === qfSig) return; qfSig = sig;
      qf.innerHTML = `<div class="field qf-cat"><label class="f" for="qfc">Kategori</label><select id="qfc"><option value="">Semua kategori (${Q.length})</option>${[...cats].map(([k, c]) => `<option value="${esc(k)}" ${QF.cat === k ? 'selected' : ''}>${esc(c.name)} (${c.n})</option>`).join('')}</select></div>
        <div class="field qf-app"><span class="f">Alat</span><div class="qf-chips" role="group" aria-label="Saring alat"><button type="button" data-qa="" aria-pressed="${!QF.app}">Semua <b>${nCat}</b></button>${appKeys.map((k) => `<button type="button" data-qa="${esc(k)}" aria-pressed="${QF.app === k}" class="${apps.get(k) ? '' : 'z'}" title="${esc(APN[k] || k)}${apps.get(k) ? '' : ': belum ada nilai menunggu'}">${esc(APN[k] || k)} <b>${apps.get(k)}</b></button>`).join('')}</div></div>`;
      const sel = qf.querySelector('#qfc');
      sel.onfocus = () => { busy = true; }; sel.onblur = () => { busy = false; };
      sel.onchange = () => { QF.cat = sel.value; QF.app = ''; busy = false; drawQ(); };
      qf.querySelectorAll('[data-qa]').forEach((b) => b.onclick = () => { QF.app = b.dataset.qa; drawQ(); });
    };
    const drawQ = () => {
      v.querySelector('#qn').textContent = Q.filter((x) => x.status === 'submitted').length ? `(${Q.filter((x) => x.status === 'submitted').length})` : '';
      drawFilters();
      if (!Q.length) { vb.innerHTML = '<p class="empty">Tidak ada nilai yang menunggu. Halaman ini diperbarui otomatis setiap 3 detik.</p>'; return; }
      if (!Q.some(shown)) { vb.innerHTML = `<p class="empty">Belum ada nilai ${QF.app ? esc(APN[QF.app] || QF.app) + ' ' : ''}yang menunggu verifikasi. Nilai muncul di sini begitu asisten juri menekan Kirim (diperbarui tiap 3 detik). <button type="button" class="btn btn-ghost btn-sm" id="qfr">Tampilkan semua</button></p>`; vb.querySelector('#qfr').onclick = () => { QF.cat = ''; QF.app = ''; drawQ(); }; return; }
      vb.innerHTML = `<div class="jq">${Q.map((q, i) => { if (!shown(q)) return ''; const p = q.panel || { slots: [] };
        return `<article class="jq-card ${q.status}" data-i="${i}">
          <header><div><strong>${esc(q.name)}</strong><br><span class="small muted">${esc(q.category)} · ${esc(q.apparatus)} · ${esc(q.club || '')}</span></div>${pill(q.status)}</header>
          ${q.status === 'returned' ? `<p class="small" style="color:var(--bad);margin:6px 0 0">Catatan: ${esc(q.note || '')}</p>` : ''}
          ${formHtml(p, q.slots || {}, q.status !== 'returned', esc)}<div data-chg></div>
          <footer><span class="tiny muted">${q.entered_by ? 'Diisi ' + esc(q.entered_by) + ' · ' : ''}${ctx.dt(q.submitted_at || q.updated_at)}</span>
            ${q.status === 'submitted' ? `<span class="acts"><button class="btn btn-ghost btn-sm" data-a="return">Kembalikan</button><button class="btn btn-primary morph jq-verify" data-a="verify" data-lbl="Verifikasi">${rollHtml('Verifikasi')}</button></span>` : ''}</footer>
        </article>`; }).join('')}</div>`;
      vb.querySelectorAll('.jq-card').forEach((card) => {
        const q = Q[Number(card.dataset.i)]; const p = q.panel || { slots: [] };
        const norm = (o) => JSON.stringify(Object.keys(o).sort().map((k) => [k, Number(o[k])]));
        let F = null;
        F = bindForm(card, p, { esc, onChange: () => { if (!F) return; card.querySelector('[data-chg]').innerHTML = norm(F.read()) !== norm(q.slots || {}) ? '<span class="pill warn">diubah verifikator</span>' : ''; } });
        const read = F.read;
        F.inputs.forEach((i) => { i.addEventListener('focus', () => { busy = true; }); i.addEventListener('blur', () => { busy = false; }); });
        F.update();
        const act = async (a, fx) => {
          let note = null;
          if (a === 'verify' && !F.guard()) return 'cancel';
          const fixed = a === 'verify' && norm(read()) !== norm(q.slots || {});
          if (a === 'return') { note = await ctx.askReason('Kembalikan ke asisten juri', 'Catatan (mis. E2 salah ketik)', { min: 2 }); if (note == null) return 'cancel'; }
          if (fixed) { note = await ctx.askReason('Nilai berbeda dengan kertas juri', 'Alasan (mis. E2 di kertas 8,40, terketik 8,04)', { min: 3 }); if (note == null) return 'cancel'; }
          busy = true; card.querySelectorAll('button.btn').forEach((x) => { if (!fx || x.dataset.a !== a) x.disabled = true; });
          if (fx) fx.busy();
          try {
            await api('console_j_save', { p_entry: q.entry_id, p_apparatus: q.apparatus, p_slots: a === 'verify' ? read() : null, p_action: a, p_note: note });
            if (fx) await fx.ok();
            ctx.toast(a === 'verify' ? `${q.name}: ${f3(calc(p, read()).total)} terverifikasi.` : 'Dikembalikan ke asisten juri.');
            if (a === 'verify') { card.classList.add('jq-done'); await wait(350); }
            busy = false; await refresh(); return true;
          } catch (e) { ctx.toast(e.message, 'bad'); busy = false; card.querySelectorAll('button.btn').forEach((x) => { x.disabled = false; }); if (fx) await fx.fail(); return false; }
        };
        card.querySelectorAll('[data-a]').forEach((b) => b.onclick = () => act(b.dataset.a, b.dataset.a === 'verify' ? VERIFY_FX(b) : null));
      });
    };
    const refresh = async () => { if (tab !== 'q') return; Q = await api('console_j_queue'); drawQ(); };
    v.querySelectorAll('[data-t]').forEach((b) => b.onclick = async () => {
      v.querySelectorAll('[data-t]').forEach((x) => x.setAttribute('aria-selected', String(x === b)));
      tab = b.dataset.t;
      if (tab === 'q') { ctx.loading(vb); await refresh(); ctx.setPageTimer(tick, 3000); }
      else { qf.hidden = true; const box = document.createElement('div'); vb.innerHTML = ''; vb.appendChild(box); await sheetPage(box, ctx, 'verif'); box.querySelector('h1').remove(); }
    });
    const tick = async () => { if (busy || document.getElementById('dlg').open || !v.isConnected || tab !== 'q') return; try { await refresh(); } catch (e) {} };
    await refresh();
    ctx.setPageTimer(tick, 3000);
  }

  // =====================================================================
  //  PANEL JURI: atur isian (tambah/hapus E, A, D, Pen) per disiplin/kategori/alat
  // =====================================================================
  async function panelPage(v, ctx) {
    const { esc, api } = ctx;
    await loadCats(ctx, true);
    const P = await api('console_j_panels');
    const discName = (c) => (JC.disciplines.find((d) => d.code === c) || {}).name || c;
    v.innerHTML = `<h1>Panel juri</h1><p class="muted">Isian yang diketik asisten juri. Panel dasar berlaku untuk satu disiplin; panel khusus menimpa untuk kategori dan/atau alat tertentu. Nilai yang sudah masuk dihitung ulang saat disimpan berikutnya.</p>
      <div class="acts-l" style="margin-bottom:14px"><button class="btn btn-primary btn-sm" id="padd">Tambah panel khusus</button></div>
      <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Berlaku untuk</th><th>Isian</th><th>E</th><th></th></tr></thead><tbody>
      ${P.map((p, i) => `<tr><td><strong>${esc(discName(p.discipline))}</strong><br><span class="small muted">${p.category ? esc(p.category) : 'Semua kategori'} · ${p.apparatus ? esc(p.apparatus) : 'semua alat'}</span></td>
        <td class="small">${p.slots.map((s) => `<span class="pill">${esc(s.label)} <span class="muted">${s.comp}</span></span>`).join(' ')}</td>
        <td class="small">${p.e_mode === 'deduction' ? `${p.e_base} − pengurangan` : 'nilai E langsung'}${p.sheet === 'artistik' ? '<br>Lembar artistik' : p.sheet === 'festival' ? '<br>Lembar festival (D 10 − E − Penalti)' : p.sheet === 'ritmik' ? '<br>Lembar ritmik (D = DB + DA)' : ''}${(p.runs || 1) > 1 ? `<br>${p.runs} lompatan` : ''}</td>
        <td class="r"><button class="btn btn-ghost btn-sm" data-pe="${i}">Ubah</button></td></tr>`).join('')}</tbody></table></div>`;
    const edit = async (p) => {
      const cats = JC.categories;
      let slots = p ? p.slots.map((x) => ({ ...x })) : [{ key: 'D', comp: 'D', label: 'D' }, { key: 'E1', comp: 'E', label: 'E1' }, { key: 'E2', comp: 'E', label: 'E2' }, { key: 'E3', comp: 'E', label: 'E3' }, { key: 'PEN', comp: 'PEN', label: 'Pen' }];
      const rowsHtml = () => slots.map((s, i) => `<div class="pslot" data-i="${i}"><input data-f="key" value="${esc(s.key)}" placeholder="Kode" style="width:80px">
        <select data-f="comp">${['D', 'E', 'A', 'PEN'].map((c) => `<option ${s.comp === c ? 'selected' : ''}>${c}</option>`).join('')}</select>
        <input data-f="label" value="${esc(s.label)}" placeholder="Label" style="width:110px"><button type="button" class="btn btn-ghost btn-sm" data-rm="${i}" title="Hapus isian">Hapus</button></div>`).join('');
      const base = !p || (!p.category_id && !p.apparatus);
      const res = await ctx.dialog({ title: p ? 'Ubah panel' : 'Panel khusus baru', ok: 'Simpan', wide: true,
        body: `<div class="grid-2"><div class="field"><label class="f">Disiplin</label><select id="pd" ${p ? 'disabled' : ''}>${JC.disciplines.map((d) => `<option value="${d.code}" ${p && p.discipline === d.code ? 'selected' : ''}>${esc(d.name)}</option>`).join('')}</select></div>
          <div class="field"><label class="f">Kategori</label><select id="pc" ${p ? 'disabled' : ''}><option value="">Semua kategori</option>${cats.map((c) => `<option value="${c.id}" data-d="${c.discipline}" ${p && p.category_id === c.id ? 'selected' : ''}>${esc(c.name)}</option>`).join('')}</select></div></div>
          <div class="grid-2"><div class="field"><label class="f">Alat (kosong = semua)</label><input id="pa" value="${esc(p && p.apparatus ? p.apparatus : '')}" placeholder="mis. VT" ${p ? 'disabled' : ''}></div>
          <div class="field"><label class="f">Cara isi E</label><select id="pm"><option value="score" ${!p || p.e_mode !== 'deduction' ? 'selected' : ''}>Nilai E langsung (rata-rata)</option><option value="deduction" ${p && p.e_mode === 'deduction' ? 'selected' : ''}>Pengurangan (E = dasar − rata-rata)</option></select></div></div>
          <div class="grid-3"><div class="field"><label class="f">Nilai dasar E (mode pengurangan)</label><input id="pb" value="${p ? p.e_base : 10}" style="width:100px"></div>
          <div class="field"><label class="f">Format lembar</label><select id="psh"><option value="standar" ${!p || !['artistik', 'ritmik', 'festival'].includes(p.sheet) ? 'selected' : ''}>Standar</option><option value="festival" ${p && p.sheet === 'festival' ? 'selected' : ''}>Festival (D = 10 otomatis, E = pengurangan, Nilai Akhir = D − E − Penalti)</option><option value="ritmik" ${p && p.sheet === 'ritmik' ? 'selected' : ''}>Ritmik (D = DB + DA, Total = D + A + E − Penalty)</option><option value="artistik" ${p && p.sheet === 'artistik' ? 'selected' : ''}>Artistik (Rerata & Nilai Akhir otomatis, bisa diubah manual)</option></select></div>
          <div class="field"><label class="f">Lompatan / percobaan</label><select id="pr">${[1, 2, 3].map((n) => `<option value="${n}" ${(p ? p.runs || 1 : 1) === n ? 'selected' : ''}>${n}${n > 1 ? ' (nilai = rata-rata)' : ''}</option>`).join('')}</select></div></div>
          <span class="f">Isian</span><div id="pslots">${rowsHtml()}</div>
          <div class="acts-l" style="margin-top:8px"><button type="button" class="btn btn-ghost btn-sm" data-add="E">+ E</button><button type="button" class="btn btn-ghost btn-sm" data-add="D">+ D</button><button type="button" class="btn btn-ghost btn-sm" data-add="A">+ A</button><button type="button" class="btn btn-ghost btn-sm" data-add="PEN">+ Pen</button></div>
          <p class="tiny muted">D, E, A = rata-rata isian komponennya (4 isian atau lebih: tertinggi & terendah dibuang). Pen = jumlah semua isian Pen.</p>
          ${p && !base ? '<label class="check"><input type="checkbox" id="pdel"><span>Hapus panel khusus ini (kembali ke panel dasar)</span></label>' : ''}`,
        onOk: async (d) => {
          slots = [...d.querySelectorAll('.pslot')].map((r) => ({ key: r.querySelector('[data-f=key]').value, comp: r.querySelector('[data-f=comp]').value, label: r.querySelector('[data-f=label]').value }));
          const del = d.querySelector('#pdel') && d.querySelector('#pdel').checked;
          await api('console_j_panel_save', { p: { discipline: p ? p.discipline : d.querySelector('#pd').value, category_id: p ? p.category_id : d.querySelector('#pc').value,
            apparatus: p ? p.apparatus : d.querySelector('#pa').value, slots, e_mode: d.querySelector('#pm').value, e_base: d.querySelector('#pb').value, sheet: d.querySelector('#psh').value, runs: d.querySelector('#pr').value, delete: del ? 'true' : 'false' } });
          return true;
        } });
      if (res) { ctx.toast('Panel juri disimpan.'); panelPage(v, ctx); }
    };
    // tombol tambah/hapus isian di dalam dialog
    const wire = () => setTimeout(() => {
      const d = document.getElementById('dlg'); if (!d || !d.open) return;
      const box = d.querySelector('#pslots'); if (!box || box.dataset.w) return; box.dataset.w = '1';
      d.querySelector('form').addEventListener('click', (ev) => {
        const add = ev.target.closest('[data-add]'); const rm = ev.target.closest('[data-rm]');
        if (!add && !rm) return;
        const rows = [...box.querySelectorAll('.pslot')].map((r) => ({ key: r.querySelector('[data-f=key]').value, comp: r.querySelector('[data-f=comp]').value, label: r.querySelector('[data-f=label]').value }));
        if (add) { const c = add.dataset.add; const n = rows.filter((x) => x.comp === c).length + 1; const k = c === 'PEN' ? 'PEN' + n : c + n;
          const at = c === 'PEN' ? rows.length : rows.filter((x) => x.comp !== 'PEN').length; rows.splice(at, 0, { key: k, comp: c, label: c === 'PEN' ? 'Pen ' + n : k }); }
        if (rm) rows.splice(Number(rm.dataset.rm), 1);
        box.innerHTML = rows.map((s, i) => `<div class="pslot" data-i="${i}"><input data-f="key" value="${esc(s.key)}" style="width:80px"><select data-f="comp">${['D', 'E', 'A', 'PEN'].map((c) => `<option ${s.comp === c ? 'selected' : ''}>${c}</option>`).join('')}</select><input data-f="label" value="${esc(s.label)}" style="width:110px"><button type="button" class="btn btn-ghost btn-sm" data-rm="${i}">Hapus</button></div>`).join('');
      });
    }, 30);
    v.querySelector('#padd').onclick = () => { wire(); edit(null); };
    v.querySelectorAll('[data-pe]').forEach((b) => b.onclick = () => { wire(); edit(P[Number(b.dataset.pe)]); });
  }

  // =====================================================================
  //  START LIST SIMULASI (kode dummy)
  // =====================================================================
  async function simStartPage(v, ctx) {
    const { esc, api } = ctx;
    await loadCats(ctx, true);
    if (!S.cat) { const first = JC.categories.find((c) => c.paid > 0); S.cat = first ? String(first.id) : ''; }
    v.innerHTML = `<h1>Start list simulasi</h1><p class="muted">Urutan tampil khusus simulasi. Start list resmi tidak berubah.</p>${modeBanner(ctx)}
      <div class="bar"><div class="field" style="flex:1;min-width:240px"><label class="f" for="jc">Kategori</label><select id="jc">${catOptions(S.cat, (c) => c.paid > 0)}</select></div></div><div id="sl"></div>`;
    const box = v.querySelector('#sl');
    const load = async () => {
      if (!S.cat) { box.innerHTML = '<p class="empty">Belum ada kategori dengan atlet lunas.</p>'; return; }
      ctx.loading(box);
      const D = await api('console_j_sheet', { p_category: Number(S.cat) });
      const rows = D.entries.filter((e) => e.status === 'aktif');
      box.innerHTML = `<section class="card"><h2 style="margin-top:0">${esc(D.category.name)} <span class="muted small">${rows.length} atlet</span></h2>
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Atlet</th><th>Klub</th><th>Grup</th><th>Urutan</th></tr></thead><tbody>
        ${rows.map((e) => `<tr data-e="${e.entry_id}"><td>${esc(e.name)}</td><td class="small">${esc(e.club || '')}</td>
          <td><input data-f="group_no" type="number" min="1" style="width:70px" value="${e.group_no || ''}"></td>
          <td><input data-f="start_order" type="number" min="1" style="width:80px" value="${e.start_order || ''}"></td></tr>`).join('')}</tbody></table></div>
        <div class="sticky-actions"><button class="btn btn-dark" id="save">Simpan</button><button class="btn btn-ghost" id="draw">Undi urutan acak</button>
          <a class="btn btn-ghost" href="#/nilai?c=${D.category.id}">Ke penilaian</a></div></section>`;
      const read = () => [...box.querySelectorAll('tr[data-e]')].map((tr) => ({ entry_id: tr.dataset.e, group_no: tr.querySelector('[data-f=group_no]').value, start_order: tr.querySelector('[data-f=start_order]').value }));
      box.querySelector('#save').onclick = async () => { try { await api('console_sim_startlist_save', { p_category: Number(S.cat), p_rows: read() }); ctx.toast('Start list simulasi disimpan.'); load(); } catch (e) { ctx.toast(e.message, 'bad'); } };
      box.querySelector('#draw').onclick = async () => { try { await api('console_sim_draw', { p_category: Number(S.cat) }); ctx.toast('Urutan diundi.'); load(); } catch (e) { ctx.toast(e.message, 'bad'); } };
    };
    v.querySelector('#jc').onchange = (ev) => { S.cat = ev.target.value; load(); };
    await load();
  }

  // =====================================================================
  //  KONFIRMASI HASIL (TD): PDF hasil lengkap -> konfirmasi -> medali resmi
  // =====================================================================
  // kategori lintas sesi yang masih punya atlet tanpa nilai: serba bisa ditahan (jumlah atlet yang menunggu, 0 = lengkap)
  function partialOf(R) {
    if (!R || (R.sessions || []).length < 2) return 0;
    return R.results.filter((r) => !r.team_only && r.total == null).length;
  }
  // 13 Des: peringkat per alat dalam kategori (nilai sama = peringkat sama, berikutnya dilompati)
  function appRanks(R) {
    const out = {};
    (R.apparatus || []).forEach((a) => {
      const L = (R.results || []).map((r) => ({ id: r.entry_id, v: r.scores ? r.scores[a.code] : null })).filter((x) => x.v != null && x.v !== '' && !Number.isNaN(Number(x.v)))
        .map((x) => ({ id: x.id, v: Math.round(Number(x.v) * 1000) })).sort((p, q) => q.v - p.v);
      L.forEach((x, i) => { out[x.id + ':' + a.code] = i && L[i - 1].v === x.v ? out[L[i - 1].id + ':' + a.code] : i + 1; });
    });
    return out;
  }
  function resultsPdf(doc, R, opts) {
    const { jsPDF } = window.jspdf;
    doc = doc || new jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4' });
    if (opts && opts.newPage) doc.addPage();
    const c = R.category; const apps = R.apparatus; const W = 297, M = 10;
    let y = 14;
    const byRank = !!(opts && opts.byRank);
    doc.setFont('helvetica', 'bold'); doc.setFontSize(13); doc.text(byRank ? 'JABAR OPEN 2026 · PERINGKAT SERBA BISA' : 'JABAR OPEN 2026 · HASIL PERTANDINGAN', M, y);
    doc.setFontSize(11); doc.text(c.name_id, M, y + 6);
    doc.setFont('helvetica', 'normal'); doc.setFontSize(8);
    doc.text(`Gymnasium Arcamanik, Bandung · dicetak ${new Date().toLocaleString('id-ID', { timeZone: 'Asia/Jakarta' })} WIB${c.td_confirmed_at ? ' · dikonfirmasi TD' : ' · DRAF untuk diperiksa TD'}`, M, y + 11);
    y += 17;
    // 13 Des 2026: tata letak baru (kolom muat semua, tidak terpotong) + kategori lintas sesi: serba bisa menunggu semua atlet
    const ach = R.results.some((r) => r.ach_medal) || !!(c.medal_rule && c.medal_rule.achievement);
    const wait = partialOf(R);
    // 13 Des 2026: urutan PDF = sesi, Alur, grup, klub (urutan panggil), lalu peringkat/total; judul tiap Alur · Grup
    const sesIdx = {}; (R.sessions || []).forEach((x, k) => { sesIdx[x.id] = k; });
    const base = wait ? R.results.filter((r) => r.total != null) : R.results.slice();
    const clubFirst = {}; base.forEach((r) => { const k = (r.session_id || '') + '|' + (r.group_no || '') + '|' + (r.club || ''); clubFirst[k] = Math.min(clubFirst[k] == null ? 1e9 : clubFirst[k], r.start_order || 1e9); });
    const perf = (r) => (wait ? -(r.total || 0) : (r.rank || 1e9) * 1e4 - (r.total || 0));
    const rows = byRank ? base.sort((p, q) => (perf(p) - perf(q))) : base.sort((p, q) => ((sesIdx[p.session_id] ?? 99) - (sesIdx[q.session_id] ?? 99)) || ((p.lane || 99) - (q.lane || 99)) || ((p.group_no || 99) - (q.group_no || 99))
      || (clubFirst[(p.session_id || '') + '|' + (p.group_no || '') + '|' + (p.club || '')] - clubFirst[(q.session_id || '') + '|' + (q.group_no || '') + '|' + (q.club || '')])
      || String(p.club || '').localeCompare(String(q.club || '')) || (perf(p) - perf(q)));
    const sesName = (id) => ((R.sessions || []).find((x) => x.id === id) || {}).name || '';
    const multiSes = (R.sessions || []).length > 1;
    const avail = W - 2 * M;
    const fixedTail = 17 + (wait ? 0 : 20) + (ach ? 34 : 0);
    const appW = apps.length ? Math.min(30, Math.max(22, (avail - 9 - 46 - 38 - fixedTail) / apps.length)) : 0;
    const restW = avail - 9 - apps.length * appW - fixedTail;
    const atW = Math.max(46, restW * 0.55), klW = restW - atW;
    const cols = [[wait ? 'No' : 'Per.', 9], ['Atlet', atW], ['Klub / kab-kota', klW]];
    apps.forEach((a) => cols.push([a.code, appW]));
    cols.push(['Total', 17]); if (!wait) cols.push([ach || c.discipline === 'RG' ? 'Medali SB' : 'Medali', 20]);
    if (ach) cols.push(['Rata-rata', 15], ['Festival', 19]);
    const rgp = c.discipline === 'RG';   // 16 Des 2026: rincian Ritmik dua baris (DB DA A / E P) agar tidak terpotong
    const RH = rgp ? 11 : 8.2;
    if (wait) {
      doc.setFillColor(255, 244, 214); doc.rect(M, y - 4, avail, 6.4, 'F'); doc.setFontSize(7.6); doc.setFont('helvetica', 'bold');
      doc.text(`Medali serba bisa belum ditentukan: ${wait} atlet kategori ini bertanding di sesi berikutnya. Yang dibagikan sekarang: medali ${ach ? 'Festival' : 'per alat (bila ada)'}.`, M + 2, y);
      doc.setFont('helvetica', 'normal'); y += 6;
    }
    const head = () => {
      doc.setFillColor(19, 40, 74); doc.rect(M, y - 4, avail, 6.2, 'F'); doc.setTextColor(255); doc.setFont('helvetica', 'bold'); doc.setFontSize(7.2);
      let x = M + 1.2; cols.forEach(([t, w], k) => { const right = k >= 3; doc.text(t, right ? x + w - 2.4 : x, y, right ? { align: 'right' } : undefined); x += w; });
      doc.setTextColor(0); doc.setFont('helvetica', 'normal'); y += 5.4;
    };
    head();
    const MED = { emas: 'Emas', perak: 'Perak', perunggu: 'Perunggu' };
    const AR = appRanks(R);
    const ties = new Set(); rows.forEach((r, i) => { const o = rows.find((x, j) => j !== i && x.rank && x.rank === r.rank); if (o && r.rank) ties.add(r.entry_id); });
    const fit = (t, w, fs) => { doc.setFontSize(fs); let v = String(t || ''); if (doc.getTextWidth(v) <= w) return v; while (v.length > 1 && doc.getTextWidth(v + '…') > w) v = v.slice(0, -1); return v + '…'; };
    const R2 = (t, x, w, yy) => doc.text(t, x + w - 2.4, yy, { align: 'right' });
    const rowAt = (r, i, dns, num) => {
      if (y > (rgp ? 191 : 194)) { doc.addPage(); y = 14; head(); }
      if (i % 2) { doc.setFillColor(244, 246, 250); doc.rect(M, y - 3.8, avail, RH, 'F'); }
      let x = M + 1.2;
      doc.setFont('helvetica', 'bold'); doc.setFontSize(7.8);
      doc.text(dns ? 'DNS' : wait ? String((num == null ? i : num) + 1) : String(r.rank || '–') + (ties.has(r.entry_id) ? '=' : ''), x, y); x += cols[0][1];
      doc.text(fit(r.athletes.map((a) => a.name).join(' & '), atW - 2, 7.8), x, y); doc.setFont('helvetica', 'normal');
      doc.setFontSize(6.2); doc.setTextColor(90); doc.text(r.athletes.map((a) => a.athlete_no || '').join(' '), x, y + 3.2); doc.setTextColor(0); x += atW;
      doc.text(fit(r.club, klW - 2, 7.2), x, y); doc.setTextColor(90); doc.text(fit(r.region, klW - 2, 6.2), x, y + 3.2); doc.setTextColor(0); x += klW;
      apps.forEach((a) => {
        if (dns) { doc.setFontSize(7.8); R2('–', x, appW, y); x += appW; return; }
        const det = R.detail[r.entry_id + ':' + a.code];
        doc.setFontSize(7.8); R2(f3(r.scores[a.code]), x, appW, y);
        const rk = AR[r.entry_id + ':' + a.code]; if (rk) { doc.setFont('helvetica', 'bold'); doc.setFontSize(6.6); doc.setTextColor(rk <= 3 ? 190 : 110, rk <= 3 ? 70 : 110, rk <= 3 ? 30 : 110); doc.text('#' + rk, x + 1.2, y); doc.setTextColor(0); doc.setFont('helvetica', 'normal'); }
        doc.setFontSize(5.4); doc.setTextColor(90);
        let sub = '';
        if (det && (det.db != null || det.da != null)) { sub = `DB ${f3(det.db)}  DA ${f3(det.da)}  A ${f3(det.a)}`; R2(`E ${f3(det.e)}  P ${det.pen ? '-' + f3(det.pen) : '0'}`, x, appW, y + 5.7); }
        else if (det) sub = `D${f3(det.d)} E${f3(det.e)}${det.a != null ? ' A' + f3(det.a) : ''}${det.pen ? ' P-' + f3(det.pen) : ''}`;
        if (a.code === 'VT' && r.vt1 != null) sub = 'L1 ' + f3(r.vt1) + (sub ? ' · ' + sub : '');
        if (sub) R2(fit(sub, appW - 2.6, 5.4), x, appW, y + 3.2);
        doc.setTextColor(0); x += appW;
      });
      doc.setFont('helvetica', 'bold'); doc.setFontSize(8); R2(dns ? 'DNS' : f3(r.total), x, 17, y); doc.setFont('helvetica', 'normal'); x += 17;
      if (!wait) { doc.setFontSize(7.4); if (!dns) R2(r.medal ? MED[r.medal] : r.mini ? 'Mini ' + ({ 4: 'Emas', 5: 'Perak', 6: 'Perunggu' }[r.award_rank] || r.award_rank) : '', x, 20, y); x += 20; }
      if (ach) { doc.setFontSize(7.6); if (!dns) R2(r.ach_score != null ? f3(r.ach_score) : '', x, 15, y); x += 15; doc.setFont('helvetica', 'bold'); if (!dns) R2(r.ach_medal ? MED[r.ach_medal] : '', x, 19, y); doc.setFont('helvetica', 'normal'); }
      y += RH;
    };
    let lastKey = null, zebra = 0;
    rows.forEach((r, i) => {
      const key = (r.session_id || '') + '|' + (r.lane || '') + '|' + (r.group_no || '');
      if (!byRank && key !== lastKey && (r.lane || r.group_label)) {
        if (y > 188) { doc.addPage(); y = 14; head(); }
        doc.setFillColor(233, 239, 248); doc.rect(M, y - 3.6, avail, 5.6, 'F'); doc.setFont('helvetica', 'bold'); doc.setFontSize(7.4); doc.setTextColor(19, 40, 74);
        doc.text([multiSes ? sesName(r.session_id) : '', r.lane ? 'Alur ' + r.lane : '', r.group_label ? 'Grup ' + r.group_label : ''].filter(Boolean).join(' · '), M + 1.2, y);
        doc.setTextColor(0); doc.setFont('helvetica', 'normal'); y += 5.6; zebra = 0;
      }
      lastKey = key; rowAt(r, zebra++, false, i);
    });
    (R.dns || []).forEach((r, i) => rowAt(r, i, true));
    // 17 Des 2026: Ritmik, peringkat & medali per alat setelah tabel serba bisa (hitungan sama dengan layar)
    if (rgp && !byRank) {
      const X = [M, M + 14, M + 92]; const XM = M + 256;   // kiri: Per, Atlet, Klub; RT = tepi kanan DB DA A E Pen Nilai
      const RT = [M + 170, M + 186, M + 202, M + 218, M + 232, M + 251];
      const bar = () => {
        doc.setFillColor(19, 40, 74); doc.rect(M, y - 4, avail, 6.2, 'F'); doc.setTextColor(255); doc.setFont('helvetica', 'bold'); doc.setFontSize(7.4);
        doc.text('Per.', X[0] + 1.2, y); doc.text('Atlet', X[1], y); doc.text('Klub / kab-kota', X[2], y);
        ['DB', 'DA', 'A', 'E', 'Pen', 'Nilai'].forEach((h, k) => doc.text(h, RT[k], y, { align: 'right' })); doc.text('Medali alat', XM, y);
        doc.setTextColor(0); doc.setFont('helvetica', 'normal'); y += 5.8;
      };
      let first = true;
      apps.forEach((a) => {
        const Q = appResult(R, a); if (!Q.rows.length) return;
        if (first || y + 22 + Math.min(Q.rows.length, 12) * 5.6 > 194) { doc.addPage(); y = 14; } else y += 8;
        first = false;
        const title = (cont) => { doc.setFont('helvetica', 'bold'); doc.setFontSize(11); doc.text(`${c.name_id} · ${a.code}${a.id && a.id !== a.code ? ' (' + a.id + ')' : ''}${cont ? ' · lanjutan' : ''}`, M, y); doc.setFont('helvetica', 'normal'); y += 5; };
        title(false);
        doc.setFontSize(8);
        doc.text(Q.split.map((x) => `${MED[x.m]}: ${x.n} atlet (${f3(x.hi)}${x.n > 1 ? ' - ' + f3(x.lo) : ''})`).join('     '), M, y); y += 4;
        doc.setFontSize(7); doc.setTextColor(90);
        doc.text((Q.fest ? `Pembagian medali alat: 50% teratas Emas, 30% Perak, 20% Perunggu dari ${Q.rows.length} atlet bernilai. Nilai seri di batas mendapat medali yang sama.` : 'Medali alat: peringkat 1 Emas, 2 Perak, 3 Perunggu. Nilai seri berbagi peringkat dan medali.')
          + (Q.left ? ` SEMENTARA: ${Q.left} atlet belum punya nilai terverifikasi di alat ini.` : ''), M, y); doc.setTextColor(0); y += 6.4;
        bar();
        Q.rows.forEach((r, i) => {
          if (y > 196) { doc.addPage(); y = 14; title(true); y += 2; bar(); }
          if (i % 2) { doc.setFillColor(244, 246, 250); doc.rect(M, y - 3.9, avail, 5.6, 'F'); }
          const d = R.detail[r.entry_id + ':' + a.code]; const m = Q.medalOf(r); const tie = Q.rows.some((x) => x !== r && Q.rkOf(x) === Q.rkOf(r));
          doc.setFont('helvetica', 'bold'); doc.setFontSize(8); doc.text(String(Q.rkOf(r)) + (tie ? '=' : ''), X[0] + 1.2, y);
          doc.text(fit(r.athletes.map((x) => x.name).join(' & '), 75, 8), X[1], y); doc.setFont('helvetica', 'normal');
          doc.text(fit((r.club || '') + (r.region ? ' · ' + r.region : ''), 64, 7.2), X[2], y);
          doc.setFontSize(7.6);
          (d ? [f3(d.db), f3(d.da), f3(d.a), f3(d.e), d.pen ? '-' + f3(d.pen) : '0'] : ['', '', '', '', '']).forEach((t, k) => doc.text(t, RT[k], y, { align: 'right' }));
          doc.setFont('helvetica', 'bold'); doc.setFontSize(8.4); doc.text(f3(r.scores[a.code]), RT[5], y, { align: 'right' });
          if (m) { const cl = { emas: [224, 176, 42], perak: [169, 178, 191], perunggu: [184, 112, 63] }[m]; doc.setFillColor(...cl); doc.circle(XM + 1.4, y - 1.2, 1.4, 'F'); doc.setFontSize(7.8); doc.text(MED[m], XM + 4.4, y); }
          doc.setFont('helvetica', 'normal'); y += 5.6;
        });
      });
    }
    // panel juri & petugas per sesi + alat (dari menu Petugas & panel juri)
    const ses = R.sessions || []; const ro = R.roster || {};
    const lines = [];
    ses.forEach((ss) => { const m = ro[ss.id]; if (!m) return;
      const head = `${ss.name}${ss.day ? ' · ' + new Date(ss.day + 'T00:00:00').toLocaleDateString('id-ID', { day: 'numeric', month: 'short' }) : ''}`;
      if (m['*']) lines.push(`${head} · ${Object.values(m['*']).sort((x, y) => (x.sort || 0) - (y.sort || 0)).map((p) => (p.label || '') + ': ' + p.name).join(' · ')}`);
      apps.forEach((a) => { const pm = m[a.code]; if (!pm) return;
        lines.push(`${head} · ${a.id || a.code}: ${Object.values(pm).sort((x, y) => (x.sort || 0) - (y.sort || 0)).map((p) => (p.label || '') + ' ' + p.name).join(' · ')}`); });
    });
    if (lines.length) {
      y += 4; if (y > 180) { doc.addPage(); y = 20; }
      doc.setFont('helvetica', 'bold'); doc.setFontSize(8); doc.text('Panel juri & petugas', M, y); y += 4;
      doc.setFont('helvetica', 'normal'); doc.setFontSize(7);
      lines.forEach((ln) => { doc.splitTextToSize(ln, W - 2 * M).forEach((t) => { if (y > 196) { doc.addPage(); y = 16; } doc.text(t, M, y); y += 3.4; }); });
    }
    const tdName = (() => { for (const ss of ses) { const m = ro[ss.id]; if (m && m['*'] && m['*'].TD) return m['*'].TD.name; } return ''; })();
    y += 4; if (y > 185) { doc.addPage(); y = 20; }
    doc.setFontSize(7); doc.text(rgp ? `${byRank ? 'Urutan: peringkat serba bisa.' : 'Urutan: grup, klub, lalu peringkat. Per. = peringkat serba bisa (jumlah semua alat).'} "=" menandai nilai seri. Rincian per alat: DB, DA, A, E, P = penalty. Nilai alat = DB + DA + A + E - P.` : byRank ? (wait ? 'Urutan: total serba bisa sementara, tertinggi di atas. Belum peringkat resmi: masih ada atlet kategori ini di sesi berikutnya. Rincian per alat: D, E, A, P = penalti.' : 'Urutan: peringkat serba bisa (seri dipisah aturan FIG); "=" menandai nilai yang tetap seri. #n = peringkat per alat. Rincian per alat: D, E, A, P = penalti; L1 = Lompatan 1 untuk serba bisa.') : wait ? 'Urutan: Alur, grup, klub, lalu total sementara (bukan peringkat). Rincian per alat: D, E, A, P = penalti; L1 = Lompatan 1 untuk serba bisa.' : 'Urutan: Alur, grup, klub, lalu peringkat. Per. = peringkat serba bisa (seri dipisah aturan FIG); "=" menandai nilai yang tetap seri. Rincian per alat: D, E, A, P = penalti; L1 = Lompatan 1 untuk serba bisa.', M, y);
    doc.text('Technical Delegate', W - M - 60, y + 6); doc.line(W - M - 60, y + 22, W - M, y + 22);
    doc.text(tdName || c.td_confirmed_by_name || '', W - M - 60, y + 26);
    return doc;
  }

  // 16 Des 2026: hasil nomor beregu di akhir PDF hasil. cats = kategori yang masuk PDF; sid = hanya tim yang anggotanya tampil di sesi itu
  async function appendTeams(doc, ctx, cats, subtitle, sid) {
    if (!cats.some((c) => c.discipline === 'WAG')) return doc;
    const T = await ctx.api('console_j_teams');
    const levels = (T.levels || []).filter((L) => cats.some((c) => c.discipline === L.discipline && c.level === L.level))
      .map((L) => ({ ...L, results: L.results.filter((r) => r.total != null && (!sid || r.members.some((m) => String(m.session_id) === String(sid)))) }))
      .filter((L) => L.results.length);
    return levels.length ? teamsPdf(levels, T.counting, subtitle, doc) : doc;
  }

  // 17 Des 2026: Hasil & medali per alat. Peringkat dari server (app_ranks, termasuk pemisah seri Artistik).
  // Kategori dengan medali per alat resmi memakai app_medals; kategori lain: peringkat 1-3 alat itu, hanya tampilan.
  // 17 Des 2026 (PM): Ritmik KU (semua selain Junior) = festival 50% teratas emas, 30% perak, 20% perunggu dari atlet yang bernilai di alat itu.
  // Batas dibulatkan kumulatif (50% lalu 80%; tepat setengah dibulatkan ke atas). Nilai seri di batas = medali yang sama (yang lebih tinggi).
  const rgFest = (c) => c.discipline === 'RG' && !/-JR$/.test(c.code || '');
  const festMedal = (rank, n) => (rank <= Math.round(n * 0.5) ? 'emas' : rank <= Math.round(n * 0.8) ? 'perak' : 'perunggu');
  // satu hitungan untuk layar dan PDF: baris terurut, peringkat, medali, dan nilai batas tiap medali
  function appResult(R, a) {
    const c = R.category;
    const official = !!(c.medal_rule && c.medal_rule.apparatus_medals);
    const fest = rgFest(c);
    const AR = appRanks(R);
    const M3 = { 1: 'emas', 2: 'perak', 3: 'perunggu' };
    const rkOf = (r) => (r.app_ranks && r.app_ranks[a.code]) || AR[r.entry_id + ':' + a.code];
    const rows = R.results.filter((r) => r.scores && r.scores[a.code] != null).sort((p, q) => rkOf(p) - rkOf(q) || (p.start_order || 1e9) - (q.start_order || 1e9));
    const medalOf = (r) => (official ? (r.app_medals || {})[a.code] : c.exhibition || r.team_only ? null : fest ? festMedal(rkOf(r), rows.length) : M3[rkOf(r)]);
    const split = ['emas', 'perak', 'perunggu'].map((m) => { const g = rows.filter((r) => medalOf(r) === m); return g.length ? { m, n: g.length, hi: g[0].scores[a.code], lo: g[g.length - 1].scores[a.code] } : null; }).filter(Boolean);
    return { rows, rkOf, medalOf, official, fest, split, left: R.results.length - rows.length };
  }
  function appTable(R, a, ctx) {
    const { esc } = ctx; const c = R.category; const rg = c.discipline === 'RG';
    const NM = { emas: 'Emas', perak: 'Perak', perunggu: 'Perunggu' };
    const { rows, rkOf, medalOf, official, fest, split, left } = appResult(R, a);
    const seri = rows.filter((r) => rows.some((x) => x !== r && rkOf(x) === rkOf(r)));
    const bagi = fest ? split.map((x) => `<span class="nowrap"><span class="medal ${x.m}"></span> <b>${NM[x.m]} ${x.n} atlet</b> (${f3(x.hi)}${x.n > 1 ? ' – ' + f3(x.lo) : ''})</span>`).join(' &nbsp; ') : '';
    const H = rg ? ['DB', 'DA', 'A', 'E', 'Pen'] : ['D', 'E', 'Pen'];
    const parts = (d) => { const pen = d.pen ? '-' + f3(d.pen) : '0'; return rg ? [f3(d.db), f3(d.da), f3(d.a), f3(d.e), pen] : [f3(d.d), f3(d.e), pen]; };
    const who = (r) => `<td class="tdres-at"><b>${r.athletes.map((x) => esc(x.name)).join(' & ')}</b><span>${esc(r.club || '')}${r.region ? ' · ' + esc(r.region) : ''}</span></td>`;
    return `${left ? `<p class="note warn small">${left} atlet belum punya nilai ${esc(a.id || a.code)} terverifikasi. Peringkat dan medali alat ini masih sementara.</p>` : ''}
        ${seri.length ? `<p class="note warn small">Nilai seri di alat ini: ${seri.map((r) => esc(r.athletes.map((x) => x.name).join(' & ')) + ' (per. ' + rkOf(r) + ')').join(', ')}. Peringkat dibagi.</p>` : ''}
        ${bagi ? `<p class="small" style="margin:8px 0 12px">${bagi}</p>` : ''}
        ${rows.length ? `<div class="tbl-wrap tdres-wrap"><table class="tbl tdres" data-app="${esc(a.code)}"><thead><tr><th class="c">Per.</th><th class="tdres-at">Atlet · Klub</th>${H.map((h) => `<th class="r">${h}</th>`).join('')}<th class="r">Nilai ${esc(a.code)}</th><th>Medali alat</th></tr></thead><tbody>
        ${rows.map((r) => { const d = R.detail[r.entry_id + ':' + a.code]; const m = medalOf(r); return `<tr><td class="c"><span class="rank">${rkOf(r)}</span></td>${who(r)}
          ${d ? parts(d).map((x) => `<td class="r num">${x}</td>`).join('') : H.map(() => '<td class="r">–</td>').join('')}
          <td class="r num"><strong>${f3(r.scores[a.code])}</strong>${d ? chgBadge(d.changes, esc) : ''}${d && d.flags && d.flags.length ? ' <i class="pill warn" title="Rerata / Nilai Akhir diketik manual">Manual</i>' : ''}</td>
          <td class="nowrap">${m ? `<span class="medal ${m}"></span> ${NM[m]}` : ''}</td></tr>`; }).join('')}
        ${(R.dns || []).map((r) => `<tr class="muted"><td class="c"><span class="pill bad">DNS</span></td>${who(r)}${H.map(() => '<td class="r">–</td>').join('')}<td class="r"><strong>DNS</strong></td><td></td></tr>`).join('')}</tbody></table></div>` : '<p class="empty">Belum ada nilai terverifikasi di alat ini.</p>'}
        ${fest ? `<p class="tiny muted">Pembagian medali alat: 50% teratas Emas, 30% Perak, 20% Perunggu dari ${rows.length} atlet yang sudah bernilai. Nilai seri di batas mendapat medali yang sama. Serba bisa tetap peringkat 1–3.</p>` : ''}
        ${official ? '' : '<p class="tiny muted">Medali alat hanya untuk dilihat: aturan kategori ini hanya medali serba bisa.</p>'}
        <p class="tiny muted">PDF di bawah untuk seluruh kategori${rg ? ', termasuk peringkat dan medali setiap alat' : ''}; konfirmasi juga untuk seluruh kategori.</p>`;
  }

  async function tdPage(v, ctx, o) {
    const { esc, api } = ctx;
    await loadCats(ctx, true);
    const ME = ctx.ME; const ro = ME.role === 'pemantau';   // 17 Des: pemantau = lihat & unduh PDF saja
    const embedded = o && o.embedded;
    if (S.cat && !JC.categories.some((c) => String(c.id) === String(S.cat))) S.cat = '';
    if (!S.cat) { const first = JC.categories.find((c) => c.verified > 0) || JC.categories[0]; S.cat = first ? String(first.id) : ''; }
    const sessions = (JC.sessions || []).filter((x) => !x.locked && JC.categories.some((c) => (c.session_ids || []).map(String).includes(String(x.id))));
    const sessPdf = S.pdfSess && sessions.some((x) => String(x.id) === String(S.pdfSess)) ? S.pdfSess : currentSess(sessions);
    v.innerHTML = `${embedded ? '' : '<h1>Hasil & medali</h1>'}
      <p class="muted" style="margin-top:${embedded ? '14px' : '0'}">${ro ? 'Hanya lihat: buka hasil dan unduh PDF.' : 'Setiap kategori: 1) unduh PDF hasil, 2) TD tanda tangan di kertas, 3) Konfirmasi, lalu hasil & medali tampil di situs.'}</p>
      ${sessions.length ? `<section class="card" style="margin:0 0 16px"><div class="bar" style="margin:0"><div class="field" style="min-width:220px"><label class="f" for="ps">PDF hasil per sesi</label><select id="ps">${sessOptions(sessions, sessPdf, false)}</select></div>
        <button class="btn btn-dark btn-sm" id="sesspdf" style="align-self:end">Unduh PDF sesi</button></div>
        <p class="tiny muted" style="margin:6px 0 0">Semua kategori di sesi itu dan hasil beregunya dalam satu PDF, berisi nilai terverifikasi saat diunduh.</p></section>` : ''}
      <div class="bar"><div class="field" style="flex:1;min-width:240px"><label class="f" for="jc">Kategori</label><select id="jc">${catOptions(S.cat)}</select></div>
        <div class="field" style="min-width:190px"><label class="f" for="tapp">Alat</label><select id="tapp"><option value="">Semua alat (serba bisa)</option></select></div>
        <button class="btn btn-ghost btn-sm" id="alldisc" style="align-self:end">PDF semua kategori${JC.full ? ' ' + esc(ctx.DGN[ME.group] || '') : JC.past ? ' sampai hari ini' : ' hari ini'}</button></div><div id="tr"></div>`;
    const box = v.querySelector('#tr');
    let last = null;
    const load = async () => {
      if (!S.cat) { box.innerHTML = '<p class="empty">Pilih kategori.</p>'; return; }
      ctx.loading(box);
      const cat = S.cat;
      const R = await api('console_td_results', { p_category: Number(cat) });
      if (cat !== S.cat) return;   // kategori sudah diganti saat data dimuat
      last = R;
      const ta = v.querySelector('#tapp');
      ta.innerHTML = `<option value="">Semua alat (serba bisa)</option>${R.apparatus.map((a) => `<option value="${esc(a.code)}">${esc(a.id && a.id !== a.code ? a.code + ' · ' + a.id : a.code)}</option>`).join('')}`;
      if (!R.apparatus.some((a) => a.code === S.tdApp)) S.tdApp = '';
      ta.value = S.tdApp;
      draw(R);
    };
    const draw = (R) => {
      const c = R.category; const apps = R.apparatus;
      const one = apps.find((a) => a.code === S.tdApp);
      const ties = R.results.filter((r, i) => r.rank && R.results.some((x, j) => j !== i && x.rank === r.rank));
      const achT = R.results.some((r) => r.ach_medal);
      const wait = partialOf(R);
      const rowsT = wait ? R.results.filter((r) => r.total != null).sort((p, q) => q.total - p.total) : R.results;
      const AR = appRanks(R);
      const sup = ME.role === 'owner' || ME.role === 'superadmin';
      box.innerHTML = `<section class="card"><div class="row" style="justify-content:space-between;gap:8px"><h2 style="margin:0">${esc(c.name_id)}</h2>
          ${c.td_confirmed_at ? `<span class="pill ok">Resmi · dikonfirmasi ${esc(c.td_confirmed_by_name || 'TD')} ${ctx.dt(c.td_confirmed_at)}</span>` : c.results_published ? '<span class="pill ok">Dipublikasikan</span>' : '<span class="pill">Belum resmi</span>'}</div>
        ${R.pending ? `<p class="note warn small">${R.pending} nilai belum terverifikasi. Konfirmasi baru bisa setelah semua nilai diverifikasi.</p>` : ''}
        ${!one && ties.length && !wait ? `<p class="note warn small">Nilai seri: ${ties.map((r) => esc(r.athletes.map((a) => a.name).join(' & ')) + ' (per. ' + r.rank + ')').join(', ')}. ${c.discipline === 'RG' ? 'Peringkat dan medali dibagi' : 'Semua kriteria pemisah sudah sama, jadi peringkat dibagi'}; TD memutuskan bila perlu.</p>` : ''}
        ${['MAG', 'WAG'].includes(c.discipline) ? `<p class="tiny muted">Pemisah nilai seri otomatis (FIG): serba bisa = jumlah ${c.discipline === 'MAG' ? '5, 4, 3, 2, 1' : '3, 2, 1'} nilai alat terbaik, lalu total E, lalu total D. ${['WAG-PJ', 'WAG-JR', 'MAG-JR'].includes(c.code) ? 'Per alat (kategori FIG) = E lebih tinggi, lalu D; Lompat = rata-rata 2 lompatan (seri: E, lalu D); nilai serba bisa memakai Lompatan 1.' : 'Per alat (kategori Level) = nilai serba bisa lebih tinggi; Lompat 1 lompatan.'}</p>` : ''}
        ${!one && wait ? `<p class="note warn small">Medali serba bisa belum ditentukan: <b>${wait} atlet</b> kategori ini bertanding di sesi berikutnya. Yang dibagikan sekarang: medali ${achT ? 'Festival' : 'per alat (bila ada)'}. Tabel diurutkan menurut total sementara; atlet yang belum bertanding tidak ditampilkan.</p>` : ''}
        ${one ? appTable(R, one, ctx) : `<div class="tbl-wrap tdres-wrap"><table class="tbl tdres"><thead><tr><th class="c">${wait ? 'No' : 'Per.'}</th><th class="tdres-at">Atlet · Klub</th>${apps.map((a) => `<th class="r">${esc(a.code)} <span class="tdres-h">${c.discipline === 'RG' ? 'DB / DA / A / E / Pen' : 'D / E / Pen'}</span></th>`).join('')}<th class="r">Total</th>${wait ? '' : `<th>${achT ? 'Serba bisa' : 'Medali'}</th>`}${achT ? '<th class="r">Rata-rata</th><th>Festival</th>' : ''}</tr></thead><tbody>
        ${rowsT.map((r, i) => `<tr><td class="c"><span class="rank">${wait ? i + 1 : r.rank || '–'}</span></td><td class="tdres-at"><b>${r.athletes.map((a) => esc(a.name)).join(' & ')}</b><span>${esc(r.club || '')}${r.region ? ' · ' + esc(r.region) : ''}</span></td>
          ${apps.map((a) => { const d = R.detail[r.entry_id + ':' + a.code]; const rk = AR[r.entry_id + ':' + a.code]; return `<td class="r num tdres-sc">${rk ? `<i class="tdres-rk${rk <= 3 ? ' top' : ''}" title="Peringkat ${esc(a.code)}">#${rk}</i>` : ''}<b>${f3(r.scores[a.code])}</b>${d ? chgBadge(d.changes, esc) : ''}${d ? `<span>${a.code === 'VT' && r.vt1 != null ? 'L1 ' + f3(r.vt1) + ' · ' : ''}${c.discipline === 'RG' ? `${f3(d.db)} / ${f3(d.da)} / ${f3(d.a)} / ${f3(d.e)} / ${d.pen ? '-' + f3(d.pen) : '0'}` : `${f3(d.d)} / ${f3(d.e)} / ${d.pen ? '-' + f3(d.pen) : '0'}`}</span>${d.status !== 'verified' ? `<i class="pill warn">${ST_LBL[d.status]}</i>` : ''}${d.flags && d.flags.length ? '<i class="pill warn" title="Rerata / Nilai Akhir diketik manual">Manual</i>' : ''}` : ''}</td>`; }).join('')}
          <td class="r num"><strong>${f3(r.total)}</strong></td>${wait ? '' : `<td class="nowrap">${r.medal ? `<span class="medal ${r.medal}"></span> ${{ emas: 'Emas', perak: 'Perak', perunggu: 'Perunggu' }[r.medal]}` : r.mini ? `<span class="pill">Mini ${{ 4: 'Emas', 5: 'Perak', 6: 'Perunggu' }[r.award_rank] || r.award_rank}</span>` : ''}</td>`}${achT ? `<td class="r num">${r.ach_score != null ? f3(r.ach_score) : ''}</td><td class="nowrap">${r.ach_medal ? `<span class="medal ${r.ach_medal}"></span> ${{ emas: 'Emas', perak: 'Perak', perunggu: 'Perunggu' }[r.ach_medal]}` : ''}</td>` : ''}</tr>`).join('')}
        ${(R.dns || []).map((r) => `<tr class="muted"><td class="c"><span class="pill bad">DNS</span></td><td class="tdres-at"><b>${r.athletes.map((a) => esc(a.name)).join(' & ')}</b><span>${esc(r.club || '')}${r.region ? ' · ' + esc(r.region) : ''}</span></td>${apps.map(() => '<td class="r">–</td>').join('')}<td class="r"><strong>DNS</strong></td>${wait ? '' : '<td></td>'}${achT ? '<td></td><td></td>' : ''}</tr>`).join('')}</tbody></table></div>
        ${achT ? '<p class="tiny muted">Festival (MAG L1–4, WAG L1–3): rata-rata = total serba bisa ÷ jumlah alat; dipotong 3 desimal; ≥ 9,000 Emas, 8,500–8,999 Perak, di bawah 8,500 Perunggu (juga bila tidak tampil di semua alat; tanpa nilai sama sekali = tanpa medali). Serba bisa: 1 Emas, 2 Perak, 3 Perunggu, 4–6 medali mini Emas/Perak/Perunggu.</p>' : ''}`}
        <ol class="td-steps">
          <li class="${c.td_pdf_at ? 'done' : ''}"><b>PDF hasil lengkap</b> <span class="small muted">${c.td_pdf_at ? 'dibuat ' + ctx.dt(c.td_pdf_at) : 'belum dibuat'}</span><br><button class="btn btn-dark btn-sm" id="pdf">Unduh PDF hasil</button></li>
          ${ro ? '' : `<li class="${c.td_confirmed_at ? 'done' : ''}"><b>Konfirmasi TD & publikasi medali</b><br>
            ${c.td_confirmed_at ? (sup || ME.role === 'verifikator' ? '<button class="btn btn-bad btn-sm" id="revoke">Tarik hasil resmi</button>' : '<span class="small">Sudah resmi.</span>')
              : `<button class="btn btn-primary btn-sm" id="conf" ${!c.td_pdf_at || R.pending || wait ? 'disabled' : ''}>Konfirmasi hasil & publikasikan medali</button>${wait ? '<br><span class="tiny muted">Konfirmasi resmi setelah semua atlet kategori ini bertanding.</span>' : ''}`}</li>`}</ol></section>`;
      box.querySelector('#pdf').onclick = async () => {
        try { if (window.__joVendors) await window.__joVendors; (await appendTeams(resultsPdf(null, R), ctx, [c], 'Semua sesi')).save(`hasil-${c.code}.pdf`); if (ro) return; await api('console_td_confirm', { p_category: c.id, p_step: 'pdf' }); load(); }
        catch (e) { ctx.toast(e.message, 'bad'); }
      };
      const conf = box.querySelector('#conf');
      if (conf) conf.onclick = async () => {
        const ok = await ctx.dialog({ title: 'Konfirmasi hasil resmi?', ok: 'Konfirmasi & publikasikan', body: `<p>Hasil <strong>${esc(c.name_id)}</strong> menjadi resmi: tampil di halaman Hasil situs, tabel medali bertambah, sertifikat bisa diunduh peserta. Pastikan PDF sudah diperiksa.</p>` });
        if (!ok) return;
        try { await api('console_td_confirm', { p_category: c.id, p_step: 'publish' }); ctx.toast('Hasil resmi dipublikasikan.'); load(); } catch (e) { ctx.toast(e.message, 'bad'); }
      };
      const rv = box.querySelector('#revoke');
      if (rv) rv.onclick = async () => {
        if (!(await ctx.dialog({ title: 'Tarik hasil resmi?', ok: 'Tarik', okClass: 'btn-bad', body: '<p>Hasil dan medali kategori ini hilang dari situs. TD perlu membuat PDF dan konfirmasi ulang.</p>' }))) return;
        try { await api('console_td_confirm', { p_category: c.id, p_step: 'revoke' }); load(); } catch (e) { ctx.toast(e.message, 'bad'); }
      };
    };
    v.querySelector('#jc').onchange = (ev) => { S.cat = ev.target.value; load(); };
    v.querySelector('#tapp').onchange = (ev) => { S.tdApp = ev.target.value; if (last) draw(last); };
    const ps = v.querySelector('#ps'); if (ps) ps.onchange = (ev) => { S.pdfSess = ev.target.value; };
    const sp = v.querySelector('#sesspdf');
    if (sp) sp.onclick = async (ev) => {
      const b = ev.currentTarget; const sid = ps.value; const sx = sessions.find((x) => String(x.id) === String(sid));
      b.disabled = true; const t = b.textContent; b.textContent = 'Membuat PDF…';
      try {
        if (window.__joVendors) await window.__joVendors;
        let doc = null; const used = [];
        for (const c of JC.categories.filter((x) => (x.session_ids || []).map(String).includes(String(sid)))) {
          const R = await api('console_td_results', { p_category: c.id });
          if (!R.results.some((r) => r.total != null) && !(R.dns || []).length) continue;
          doc = resultsPdf(doc, R, { newPage: !!doc }); used.push(R.category);
        }
        if (doc) doc = await appendTeams(doc, ctx, used, `Tim yang tampil di ${sx ? sessName(sx) : 'sesi ini'} (peringkat dari semua tim)`, sid);
        if (doc) doc.save(`hasil-${(sx ? sessName(sx) : 'sesi').toLowerCase().replace(/\s+/g, '-')}-${sx ? sx.day : ''}.pdf`); else ctx.toast('Belum ada nilai terverifikasi di sesi ini.', 'bad');
      } catch (e) { ctx.toast(e.message, 'bad'); }
      finally { b.disabled = false; b.textContent = t; }
    };
    v.querySelector('#alldisc').onclick = async (ev) => {
      const b = ev.currentTarget; b.disabled = true; const t = b.textContent; b.textContent = 'Membuat PDF…';
      try {
        if (window.__joVendors) await window.__joVendors;
        let doc = null; const used = [];
        for (const c of JC.categories.filter((x) => x.verified > 0)) {
          const R = await api('console_td_results', { p_category: c.id });
          if (!R.results.some((r) => r.total != null)) continue;
          doc = resultsPdf(doc, R, { newPage: !!doc }); used.push(R.category);
        }
        if (doc) doc = await appendTeams(doc, ctx, used, 'Semua sesi');
        if (doc) doc.save(`hasil-${(ctx.DGN[ME.group] || 'semua').toLowerCase()}-${new Date().toISOString().slice(0, 10)}.pdf`); else ctx.toast('Belum ada nilai terverifikasi.', 'bad');
      } catch (e) { ctx.toast(e.message, 'bad'); }
      finally { b.disabled = false; b.textContent = t; }
    };
    await load();
  }

  // =====================================================================
  //  LAYAR LIVE
  // =====================================================================
  async function layarPage(v, ctx) {
    const { esc, api } = ctx;
    let L = await api('console_live_screens');
    const site = (window.JO && JO.siteUrl ? JO.siteUrl() : location.origin + '/').replace(/juri\/$/, '');
    const DNM = { MAG: 'Artistik Putra', WAG: 'Artistik Putri', RG: 'Ritmik', AER: 'Aerobik', ART: 'Artistik (Putra + Putri)' };
    const sup = ctx.ME.role === 'owner' || ctx.ME.role === 'superadmin';
    const draw = () => {
      const D = L.display || {};
      const venue = (extra) => `${site}live.html?k=${encodeURIComponent(L.venue_key || '')}&tv=1${extra || ''}`;
      const link = (u, label) => `<div class="lk"><span class="lk-l">${label}</span><code class="lk-u">${esc(u)}</code>
          <span class="lk-a"><button class="btn btn-ghost btn-sm" data-cp="${esc(u)}">Salin</button><a class="btn btn-ghost btn-sm" target="_blank" rel="noopener" href="${esc(u)}">Buka</a></span></div>`;
      const ok = (t) => `<span class="pill ok">${t}</span>`;
      v.innerHTML = `<h1>Layar live</h1><p class="muted">live.html menayangkan sendiri semua yang sedang dinilai. Tidak perlu membuat layar.</p>${modeBanner(ctx)}
        <section class="card sec"><h2>Status tayangan</h2>
          <div class="sub"><div class="sub-h">Sedang tayang</div>
            ${L.streams.length ? `<div class="row" style="gap:8px;flex-wrap:wrap">${L.streams.map((s) => `<a class="pill ${s.mode === 'dummy' ? 'bad' : 'ok'}" target="_blank" rel="noopener" href="${esc(site)}live.html?kat=${s.id}&m=${s.mode}">${esc(DNM[s.discipline] || s.discipline)} · ${esc(s.name)}${s.mode === 'dummy' ? ' · SIMULASI' : ''}</a>`).join('')}</div>`
              : '<p class="small muted" style="margin:0">Belum ada. Kategori tayang otomatis saat sesinya berjalan atau begitu ada nilai masuk.</p>'}
            ${L.sessions_now.length ? `<p class="small" style="margin:8px 0 0">Sesi berjalan: ${L.sessions_now.map((x) => `${esc(x.name)} ${esc(DNM[x.discipline] || '')}`).join(' · ')}</p>` : ''}</div>
          <div class="sub"><div class="sub-h">Penonton publik</div>
            <div class="row" style="justify-content:space-between;gap:10px;flex-wrap:wrap;align-items:center">
              <div class="row" style="gap:6px;flex-wrap:wrap">${L.public_on ? ok('Publik: tayang') : '<span class="pill warn">Publik: dijeda</span>'}${L.dummy_on ? ' <span class="pill bad">Simulasi tayang di situs</span>' : ''}<span class="pill" id="vw">Online: ${L.viewers}/${L.cap} perangkat</span></div>
              <div class="acts-l">
                ${(L.mode === 'dummy' || sup) && (ctx.ME.sim_enabled || L.dummy_on) ? `<button class="btn btn-sm ${L.dummy_on ? 'btn-bad' : 'btn-dark'}" id="dmy">${L.dummy_on ? 'Sembunyikan simulasi dari publik' : 'Tayangkan simulasi (DUMMY) ke publik'}</button>` : ''}
                ${L.can_public ? `<button class="btn btn-sm ${L.public_on ? 'btn-ghost' : 'btn-primary'}" id="pub">${L.public_on ? 'Jeda tayangan publik' : 'Buka lagi tayangan publik'}</button>` : ''}</div></div>
            ${L.can_public ? `<div class="bar" style="margin:12px 0 0"><div class="field" style="margin:0"><label class="f" for="cap">Batas penonton online</label><input id="cap" type="number" min="1" max="200" value="${L.cap}" style="width:140px"></div>
              <button class="btn btn-dark btn-sm" id="caps">Simpan batas</button></div>` : ''}
            <details class="more"><summary>Cara kerja</summary><p>Halaman publik: <a href="${esc(site)}live.html" target="_blank" rel="noopener">${esc(site)}live.html</a>. Kategori yang tayang bersamaan muncul sebagai tombol pilihan di bilah atas, plus "Bergantian semua". Penonton di atas batas melihat halaman tunggu (dicoba ulang otomatis) dengan tautan ke Hasil dan Start list. TV venue tidak dihitung. Tab yang disembunyikan 2 menit melepas kursinya. Jeda tayangan publik tidak menghentikan TV venue.</p></details></div></section>
        ${L.can_display ? `<section class="card sec"><h2>Tampilan layar</h2>
          <div class="sub"><div class="sub-h">Isi & layout</div>
            <div class="grid-2"><div class="field"><label class="f" for="dv">Tampilan</label><select id="dv">
              <option value="rotate" ${D.view !== 'aa' ? 'selected' : ''}>Bergantian: serba bisa lalu tiap alat</option>
              <option value="aa" ${D.view === 'aa' ? 'selected' : ''}>Serba bisa saja (total semua alat)</option></select></div>
            <div class="field"><span class="f">Layout</span><div class="laypick" role="radiogroup" aria-label="Layout">${[1, 2, 3].map((n) => `<label><input type="radio" name="dl" value="${n}" ${(D.layout || 1) === n ? 'checked' : ''}>${LAY_SVG[n]}<span><b>${['', 'Papan penuh', 'Papan + 1 kamera', '2 kamera + 3 teratas'][n]}</b><small>${['', 'Hanya papan nilai', 'Papan, kamera, nilai terakhir', 'Dua kamera, tiga teratas'][n]}</small></span><i class="lp-ok" aria-hidden="true"><svg viewBox="0 0 16 16" width="12" height="12"><path d="m3 8.5 3.2 3L13 4.5" fill="none" stroke="#fff" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"/></svg></i></label>`).join('')}</div></div></div></div>
          <div class="sub"><div class="sub-h">Kamera</div>
            <div class="grid-2"><div class="field"><label class="f" for="c1">Kamera 1</label><input id="c1" value="${esc(D.cam1 || '')}" placeholder="ID kanal UC… atau https://youtube.com/live/..."></div>
            <div class="field"><label class="f" for="c2">Kamera 2</label><input id="c2" value="${esc(D.cam2 || '')}" placeholder="ID kanal UC… atau https://youtube.com/live/..."></div></div>
            <details class="more"><summary>Isian kamera yang benar</summary><p>Paling aman: <b>ID kanal YouTube</b> (diawali UC…, dari YouTube Studio → Setelan → Kanal → Setelan lanjutan), otomatis mengikuti siaran yang sedang live walau siaran terputus dan dimulai ulang. Tautan satu siaran (youtube.com/live/…) juga bisa, tetapi harus diganti bila siaran dimulai ulang. Instagram tidak bisa disematkan: isi <b>@akun</b> untuk menampilkan ajakan menonton. Kosongkan kamera = TV otomatis kembali ke papan penuh.</p></details></div>
          ${'reveal' in D ? `<div class="sub"><div class="sub-h">Sorotan nilai baru</div><div class="grid-3"><div class="field"><label class="f" for="rv">Sorotan</label><select id="rv"><option value="1" ${D.reveal !== false ? 'selected' : ''}>Nyala</option><option value="0" ${D.reveal === false ? 'selected' : ''}>Mati</option></select></div>
            <div class="field"><label class="f" for="rvs">Detik sorotan</label><input id="rvs" type="number" min="3" max="15" value="${D.reveal_secs || 6}"></div>
            <div class="field"><label class="f" for="wt">Tautan tonton</label><input id="wt" value="${esc(D.watch || '')}" placeholder="Kosong = ikut kamera 1"></div></div></div>` : ''}
          <div class="sub"><div class="sub-h">Slide</div>
            <div class="grid-3"><div class="field"><label class="f" for="f1">Atlet di slide 1</label><input id="f1" type="number" min="3" max="14" value="${D.first_n || 6}"></div>
            <div class="field"><label class="f" for="n1">Atlet slide berikutnya</label><input id="n1" type="number" min="3" max="14" value="${D.next_n || 10}"></div>
            <div class="field"><label class="f" for="ps">Detik per slide</label><input id="ps" type="number" min="4" max="60" value="${D.page_secs || 8}"></div></div></div>
          <div class="sec-foot"><button class="btn btn-primary btn-sm" id="dsv">Simpan tampilan</button></div></section>` : ''}
        <section class="card sec"><h2>Teks berjalan</h2>
          <div class="sub"><textarea id="tk" rows="2" maxlength="600" placeholder="Mis. Sesi berikutnya: Artistik Putri Level 5 pukul 13.00 WIB · Terima kasih para mitra">${esc(L.mode === 'dummy' ? L.ticker_dummy : L.ticker)}</textarea></div>
          <div class="sec-foot"><button class="btn btn-primary btn-sm" id="tks" ${L.can_edit ? '' : 'disabled'}>Simpan teks berjalan</button></div></section>
        ${L.venue_key ? `<section class="card sec"><h2>TV venue</h2>
          <div class="sub"><p class="small muted" style="margin:0 0 4px">Ketik alamat ini di browser TV. Tidak dihitung batas penonton.</p>
            ${link(site + 'tv-a', '<b>TV A</b>')}
            ${link(site + 'tv-b', '<b>TV B</b>')}
            <details class="more"><summary>Cara kerja TV A & TV B</summary><p>Tautan berkunci: tidak dihitung batas penonton dan tetap jalan saat publik dijeda. Jangan dibagikan ke publik. Bila Putri dan Putra bertanding bersamaan, TV A = Artistik Putri, TV B = Artistik Putra; bila hanya satu disiplin, keduanya menayangkan semuanya (TV B mulai dari slide berbeda). Klik dua kali layar untuk layar penuh. Layout tiap TV bisa diganti dari remote: tekan panah/OK atau gerakkan pointer untuk memunculkan tombol <b>Layout</b> (Ikuti konsol · 1 · 2 · 3).</p></details>
            <details class="more"><summary>Tautan lain (semua bergantian, per disiplin)</summary>
              ${link(venue(), 'Semua (bergantian)')}
              ${['WAG', 'MAG', 'ART', 'RG', 'AER'].map((d) => link(venue('&d=' + d), esc(DNM[d]))).join('')}</details></div></section>` : ''}
        <section class="card sec"><h2>Demo tampilan</h2>
          <div class="sub"><p class="small muted" style="margin:0 0 4px">Data contoh untuk presentasi, tanpa server.</p>
            ${link(site + 'live.html?demo=1&tv=1&lay=1&every=12', 'Papan penuh')}
            ${link(site + 'live.html?demo=1&tv=1&lay=2&every=12', 'Papan + 1 kamera')}
            ${link(site + 'live.html?demo=1&tv=1&lay=3&every=12', '2 kamera + 3 teratas')}
            <details class="more"><summary>Tambahkan kamera ke demo</summary><p>Tambahkan <code>&amp;cam=</code> + tautan YouTube di akhir tautan demo.</p></details></div></section>`;
      const set = async (p, msg) => { try { L = await api('console_live_settings', { p }); ctx.toast(msg); draw(); } catch (e) { ctx.toast(e.message, 'bad'); } };
      const on = (id, fn) => { const el = v.querySelector(id); if (el) el.onclick = fn; };
      on('#dmy', () => set({ dummy_on: !L.dummy_on }, L.dummy_on ? 'Simulasi disembunyikan.' : 'Simulasi tayang di situs publik.'));
      on('#pub', () => set({ public_on: !L.public_on }, L.public_on ? 'Tayangan publik dijeda.' : 'Tayangan publik dibuka.'));
      on('#caps', () => set({ public_cap: Number(v.querySelector('#cap').value) }, 'Batas penonton disimpan.'));
      on('#rk', async () => { const ok = await ctx.dialog({ title: 'Ganti kunci venue?', ok: 'Ganti kunci', body: '<p>Tautan TV lama tidak lagi dihitung sebagai venue (masuk kuota penonton dan ikut jeda). Salin ulang tautan baru ke setiap TV.</p>', onOk: async () => true }); if (ok) set({ regen_key: true }, 'Kunci venue diganti.'); });
      on('#tks', () => set({ ticker: v.querySelector('#tk').value }, 'Teks berjalan disimpan.'));
      on('#dsv', () => set({ display: { view: v.querySelector('#dv').value, layout: Number(v.querySelector('input[name=dl]:checked').value),
        cam1: v.querySelector('#c1').value, cam2: v.querySelector('#c2').value, first_n: v.querySelector('#f1').value,
        next_n: v.querySelector('#n1').value, page_secs: v.querySelector('#ps').value,
        ...(v.querySelector('#rv') ? { reveal: v.querySelector('#rv').value === '1', reveal_secs: v.querySelector('#rvs').value, watch: v.querySelector('#wt').value } : {}) } }, 'Tampilan disimpan.'));
      v.querySelectorAll('[data-cp]').forEach((b) => b.onclick = () => navigator.clipboard.writeText(b.dataset.cp).then(() => ctx.toast('Tautan disalin.')));
    };
    draw();
    // penonton online & arus tayang diperbarui tiap 15 detik (tanpa mengganggu isian)
    const iv = setInterval(async () => {
      if (!document.body.contains(v) || !v.querySelector('#vw')) { clearInterval(iv); return; }
      try { const n = await api('console_live_screens'); const vw = v.querySelector('#vw'); if (vw) vw.textContent = `Penonton online: ${n.viewers}/${n.cap} perangkat`;
        if (JSON.stringify(n.streams) !== JSON.stringify(L.streams) && !v.contains(document.activeElement)) { L = n; draw(); } } catch (e) { /* abaikan */ }
    }, 15000);
  }

  // =====================================================================
  //  LOG (owner, superadmin): riwayat nilai & aktivitas konsol juri
  // =====================================================================
  const ACT = { simpan: 'Simpan draf', kirim: 'Kirim', tarik: 'Tarik kembali', verifikasi: 'Verifikasi', koreksi: 'Koreksi',
    kembalikan: 'Kembalikan', batal_verifikasi: 'Batal verifikasi', hapus: 'Hapus nilai',
    masuk_konsol_juri: 'Masuk konsol juri', ganti_disiplin_konsol_juri: 'Ganti disiplin', panel_juri_diubah: 'Panel juri diubah', panel_juri_dihapus: 'Panel khusus dihapus',
    layar_diubah: 'Layar diubah', simulasi_dihapus: 'Data simulasi dihapus', simulasi_tayang: 'Simulasi ditayangkan', simulasi_disembunyikan: 'Simulasi disembunyikan',
    live_publik_dibuka: 'Tayangan publik dibuka', live_publik_dijeda: 'Tayangan publik dijeda', td_pdf_hasil: 'PDF hasil dibuat (TD)', td_konfirmasi_hasil: 'Hasil resmi dikonfirmasi (TD)', td_hasil_ditarik: 'Hasil resmi ditarik' };
  async function logPage(v, ctx) {
    const { esc, api } = ctx;
    let tab = 'nilai';
    v.innerHTML = `<h1>Log konsol juri</h1><p class="muted">Semua perubahan nilai dan aktivitas di konsol juri ${esc(ctx.DGN[ctx.ME.group] || '')}. Hanya owner dan superadmin.</p>
      <div class="tabs"><button data-t="nilai" aria-selected="true">Nilai</button><button data-t="sim" aria-selected="false">Nilai simulasi</button><button data-t="akt" aria-selected="false">Aktivitas</button></div>
      <div class="bar"><input id="lq" type="search" placeholder="Cari nama atlet, kategori, pemegang kode, alasan" style="flex:1;min-width:220px"></div><div id="lb"></div>`;
    const lb = v.querySelector('#lb'); let rows = [];
    const draw = () => {
      const q = v.querySelector('#lq').value.trim().toLowerCase();
      const R = rows.filter((r) => !q || JSON.stringify(r).toLowerCase().includes(q));
      if (!R.length) { lb.innerHTML = '<p class="empty">Belum ada catatan.</p>'; return; }
      lb.innerHTML = tab === 'akt'
        ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Waktu</th><th>Aktivitas</th><th>Oleh</th><th>Rincian</th></tr></thead><tbody>
          ${R.map((r) => `<tr><td class="small nowrap">${ctx.dt(r.at)}</td><td>${esc(ACT[r.action] || r.action)}</td><td>${esc(r.by || 'Sistem')}${r.role ? ` <span class="tiny muted">${esc(ctx.ROLE[r.role] || r.role)}${r.dummy ? ' · DUMMY' : ''}</span>` : ''}</td>
            <td class="tiny muted">${esc([r.detail && r.detail.disiplin ? ctx.DGN[r.detail.disiplin] : '', r.detail && r.detail.alasan, r.detail && r.detail.name, r.target_type === 'category' ? 'kategori #' + r.target_id : ''].filter(Boolean).join(' · '))}</td></tr>`).join('')}</tbody></table></div>`
        : `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Waktu</th><th>Atlet</th><th>Alat</th><th>Tindakan</th><th class="r">Sebelum</th><th class="r">Sesudah</th><th>Oleh</th><th>Alasan / catatan</th></tr></thead><tbody>
          ${R.map((r) => `<tr><td class="small nowrap">${ctx.dt(r.at)}</td><td><strong>${esc(r.name)}</strong><br><span class="tiny muted">${esc(r.category)}</span></td><td>${esc(r.apparatus)}</td>
            <td>${esc(ACT[r.action] || r.action)}${r.flags && r.flags.length ? ` <span class="pill warn" title="${esc(r.flags.map((f) => flagText(f, 2)).join('; '))}">Manual</span>` : ''}</td><td class="r num">${r.old != null ? f3(r.old) : '–'}</td><td class="r num">${r.new != null ? f3(r.new) : '–'}</td>
            <td class="small">${esc(r.by || '')}${r.role ? `<br><span class="tiny muted">${esc(ctx.ROLE[r.role] || r.role)}</span>` : ''}</td><td class="small">${esc(r.reason || '')}</td></tr>`).join('')}</tbody></table></div>`;
    };
    const load = async () => {
      ctx.loading(lb);
      rows = await api('console_j_audit', { p_kind: tab === 'akt' ? 'aktivitas' : 'nilai', p_mode: tab === 'sim' ? 'dummy' : 'real', p_limit: 500 });
      draw();
    };
    v.querySelectorAll('[data-t]').forEach((b) => b.onclick = () => { v.querySelectorAll('[data-t]').forEach((x) => x.setAttribute('aria-selected', String(x === b))); tab = b.dataset.t; load(); });
    v.querySelector('#lq').oninput = draw;
    await load();
  }

  // =====================================================================
  //  PETUGAS & PANEL JURI per sesi + alat
  // =====================================================================
  const FIX = { KETUA: 'Ketua panel', ASJUR: 'Asisten juri', VERIF: 'Verifikator', TD: 'Technical Delegate (TD)' };
  async function petugasPage(v, ctx) {
    const { esc, api } = ctx;
    let L = await api('console_roster_sessions');
    const hp = ctx.hashParams(); let sid = hp.get('s') || (S.sid && L.sessions.some((x) => String(x.id) === String(S.sid)) ? S.sid : (L.sessions[0] && L.sessions[0].id));
    const dayTxt = (x) => [x.day ? new Date(x.day + 'T00:00:00').toLocaleDateString('id-ID', { weekday: 'short', day: 'numeric', month: 'short' }) : '', x.start_time ? String(x.start_time).slice(0, 5) : ''].filter(Boolean).join(' ');
    v.innerHTML = `<h1>Petugas & panel juri</h1><p class="muted">Nama juri dan petugas per sesi dan alat. Nama muncul di lembar nilai asisten juri dan di PDF hasil resmi.</p>
      ${L.sessions.length ? `<div class="bar"><div class="field" style="flex:1;min-width:260px"><label class="f" for="ss">Sesi</label><select id="ss">${L.sessions.map((x) => `<option value="${x.id}" ${String(x.id) === String(sid) ? 'selected' : ''}>${esc(x.name)} · ${esc(dayTxt(x))}${x.filled ? ` · ${x.filled} nama` : ''}</option>`).join('')}</select></div></div><div id="rb"></div>`
        : '<p class="empty">Belum ada sesi untuk disiplin ini. Buat sesi di menu Start list.</p>'}`;
    if (!L.sessions.length) return;
    const rb = v.querySelector('#rb');
    const load = async () => {
      S.sid = sid; ctx.loading(rb);
      const R = await api('console_roster_get', { p_session: Number(sid) });
      draw(R);
    };
    const draw = (R) => {
      const ed = R.can_edit;
      const byKey = {}; R.rows.forEach((r) => { byKey[r.apparatus + '|' + r.position] = r; });
      const extras = (app) => R.rows.filter((r) => r.apparatus === app && /^X:/.test(r.position));
      const row = (app, pos, label, fixed) => { const r = byKey[app + '|' + pos] || {};
        return `<div class="rr" data-app="${esc(app)}" data-pos="${esc(pos)}">
          ${fixed ? `<span class="rl">${esc(label)}</span>` : `<input class="rl" data-f="label" value="${esc(r.label || label || '')}" placeholder="Nama posisi" ${ed ? '' : 'disabled'}>`}
          <input data-f="name" list="ppl" value="${esc(r.name || '')}" placeholder="${ed ? 'Ketik atau pilih nama' : '–'}" ${ed ? '' : 'disabled'}>
          ${!fixed && ed ? '<button type="button" class="btn btn-ghost btn-sm" data-rm>Hapus</button>' : ''}</div>`; };
      const card = (app, title, fixedRows) => `<section class="card rcard" data-card="${esc(app)}"><h2>${esc(title)}</h2>
          ${fixedRows.map(([pos, label]) => row(app, pos, label, true)).join('')}
          <div data-extra>${extras(app).map((r) => row(app, r.position, r.label, false)).join('')}</div>
          ${ed ? '<button type="button" class="btn btn-ghost btn-sm" data-add>+ Tambah posisi</button>' : ''}</section>`;
      rb.innerHTML = `<datalist id="ppl">${R.people.map((p) => `<option value="${esc(p.name)}">${esc(p.src === 'juri' ? 'Pendaftar juri' : ctx.ROLE[p.src] || p.src)}</option>`).join('')}</datalist>
        <div class="rgrid">
        ${card('*', 'Seluruh sesi', [['TD', FIX.TD]])}
        ${R.apparatus.map((a) => card(a.code, a.name, [['KETUA', FIX.KETUA], ...a.seats.map((x) => [x.position, x.label]), ['ASJUR', FIX.ASJUR], ['VERIF', FIX.VERIF]])).join('')}
        </div>
        ${ed ? `<div class="sticky-actions"><button class="btn btn-primary" id="rsave">Simpan petugas</button>
          ${R.others.length ? `<select id="rfrom"><option value="">Salin dari sesi lain…</option>${R.others.map((o) => `<option value="${o.id}">${esc(o.name)} · ${esc(dayTxt(o))}</option>`).join('')}</select>` : ''}</div>` : '<p class="small muted">Hanya owner, superadmin, dan TD yang bisa mengubah.</p>'}`;
      let xn = Date.now();
      rb.querySelectorAll('[data-add]').forEach((b) => b.onclick = () => {
        const c = b.closest('[data-card]'); const box = c.querySelector('[data-extra]');
        box.insertAdjacentHTML('beforeend', row(c.dataset.card, 'X:' + (xn++).toString(36), '', false));
        box.lastElementChild.querySelector('[data-f=label]').focus();
      });
      rb.addEventListener('click', (ev) => { const x = ev.target.closest('[data-rm]'); if (x) x.closest('.rr').remove(); });
      const sv = rb.querySelector('#rsave');
      if (sv) sv.onclick = async () => {
        const rows = [...rb.querySelectorAll('.rr')].map((r) => ({ apparatus: r.dataset.app, position: r.dataset.pos,
          label: r.querySelector('[data-f=label]') ? r.querySelector('[data-f=label]').value : r.querySelector('.rl').textContent,
          name: r.querySelector('[data-f=name]').value })).filter((r) => r.name.trim());
        sv.disabled = true;
        try { const R2 = await api('console_roster_save', { p_session: Number(sid), p_rows: rows }); ctx.toast(`Petugas disimpan (${R2.rows.length} nama).`); draw(R2); }
        catch (e) { ctx.toast(e.message, 'bad'); sv.disabled = false; }
      };
      const rf = rb.querySelector('#rfrom');
      if (rf) rf.onchange = async () => {
        if (!rf.value) return;
        if (!(await ctx.dialog({ title: 'Salin petugas?', ok: 'Salin', body: '<p>Semua nama di sesi ini diganti dengan nama dari sesi yang dipilih.</p>' }))) { rf.value = ''; return; }
        try { draw(await api('console_roster_copy', { p_from: Number(rf.value), p_to: Number(sid) })); ctx.toast('Petugas disalin.'); } catch (e) { ctx.toast(e.message, 'bad'); }
      };
    };
    v.querySelector('#ss').onchange = (ev) => { sid = ev.target.value; load(); };
    await load();
  }

  // =====================================================================
  //  JUDGING FLOW SYSTEM - TUTORIAL
  //  satu tombol: hanya langkah wajib <-> semua langkah (wajib + opsional)
  // =====================================================================
  const FLOW = [
    { phase: 'Sebelum hari pertandingan', steps: [
      { id: 'kode', m: 1, who: 'Owner, Superadmin', where: 'Konsol panitia → Kode akses', title: 'Buat kode akses konsol juri',
        text: 'Buat kode Asisten Juri dan Verifikator Nilai (pilih disiplin: Artistik, Ritmik, atau Aerobik) serta kode TD. Kode hanya tampil sekali; kirim ke pemegangnya lewat WhatsApp.',
        shots: [['kode-1', 'Isi formulir'], ['kode-2', 'Kode tampil sekali']] },
      { id: 'startlist', m: 1, who: 'Owner, Superadmin', where: 'Start list', href: '#/startlist', title: 'Buat sesi dan start list',
        text: 'Buat sesi (nama, hari, jam), masukkan kategori, atur grup dan urutan tampil, lalu Publikasikan. Hanya atlet lunas yang masuk lembar nilai.',
        shots: [['startlist-1', 'Sesi dan urutan tampil']] },
      { id: 'petugas', m: 1, who: 'TD, Owner, Superadmin', where: 'Petugas & panel juri', href: '#/petugas', title: 'Isi petugas dan panel juri per sesi',
        text: 'Per sesi: TD; per alat: Ketua panel, D1/D2, E1–E3, Asisten juri, Verifikator. Nama juri tampil di atas kolom lembar nilai dan dicetak di PDF hasil. Gunakan Salin dari sesi lain untuk sesi berikutnya.',
        shots: [['petugas-1', 'Petugas per sesi']] },
      { id: 'panel', m: 0, who: 'Verifikator, TD, Owner, Superadmin', where: 'Panel juri', href: '#/panel', title: 'Sesuaikan panel isian (bila perlu)',
        text: 'Default Artistik: D1/D2, E1–E3, Pinalti; Meja Lompat 2 lompatan (nilai = rata-rata). Tambah/hapus E, ubah jumlah lompatan, atau buat panel khusus untuk kategori/alat tertentu.',
        shots: [['panel-1', 'Daftar panel'], ['panel-2', 'Ubah panel']] },
      { id: 'layar', m: 0, who: 'Verifikator, TD, Owner, Superadmin', where: 'Layar live', href: '#/layar', title: 'Siapkan TV venue',
        text: 'Tidak perlu membuat layar: live.html menayangkan sendiri kategori yang sedang dinilai. Salin tautan TV venue (semua, atau per disiplin untuk pertandingan paralel), buka di browser TV, klik dua kali untuk layar penuh. Atur layout, kamera YouTube Live dan durasi slide di Tampilan layar.',
        shots: [['layar-0', 'Sedang tayang'], ['layar-1', 'TV venue'], ['layar-2', 'Tampilan layar']] },
      { id: 'teks', m: 0, who: 'Verifikator, TD, Owner, Superadmin', where: 'Layar live → Teks berjalan', href: '#/layar', title: 'Isi teks berjalan',
        text: 'Pengumuman di bagian bawah layar, mis. sesi berikutnya atau ucapan terima kasih kepada mitra.',
        shots: [['teks-1', 'Teks berjalan']] },
      { id: 'sim', m: 0, who: 'Kode DUMMY, atau saklar Mode simulasi', where: 'Start list simulasi, Penilaian, Verifikasi, Layar live', href: '#/sim-startlist', title: 'Latihan dengan simulasi DUMMY',
        text: 'Masuk dengan kode DUMMY, atau nyalakan saklar Mode simulasi di baris atas. Buat start list simulasi, ketik dan verifikasi nilai, lalu Tayangkan simulasi ke publik untuk menguji TV. Nilai dummy tidak pernah masuk nilai resmi. Saat keluar, centang Hapus semua data simulasi (otomatis terhapus setelah 2 jam tanpa aktivitas).',
        shots: [['sim-1', 'Mode simulasi'], ['sim-2', 'Keluar dan hapus data']] },
    ] },
    { phase: 'Saat pertandingan (setiap atlet)', steps: [
      { id: 'kertas', m: 1, who: 'Juri', where: 'Lembar kertas', title: 'Juri menulis nilai di lembar kertas',
        text: 'D1/D2, E1, E2, E3, dan pinalti. Lembar diserahkan ke asisten juri di meja alat.',
        shots: [['kertas-1', 'Contoh lembar nilai']] },
      { id: 'nilai', m: 1, who: 'Asisten Juri', where: 'Penilaian', href: '#/nilai', title: 'Ketik nilai dan kirim ke verifikator (satu halaman per atlet)',
        text: 'Pilih sesi (bila sudah diatur), kategori, alat, dan grup. Satu halaman = satu atlet, lengkap dengan foto, nomor atlet, usia, tanggal lahir, klub, dan asal: cocokkan dengan atlet yang tampil sebelum mengetik. Ketik angka saja (titik otomatis: 2-4-0 = 2.40); Enter pindah kotak. Rerata dan Nilai Akhir terisi otomatis (abu-abu). Kirim ke verifikator (atau Enter di kotak terakhir) langsung membuka atlet berikutnya yang belum dinilai. Pindah atlet sebelum menyimpan akan diperingatkan.',
        shots: [['nilai-1', 'Memilih atlet'], ['nilai-2', 'Mengisi dan mengirim'], ['nilai-3', 'Tanda status'], ['nilai-4', 'Pengaman'], ['nilai-5', 'Di ponsel']] },
      { id: 'manual', m: 0, who: 'Asisten Juri', where: 'Penilaian', href: '#/nilai', title: 'Ubah Rerata / Nilai Akhir manual (jarang)',
        text: 'Bila angka di lembar berbeda dari hitungan sistem, ketik langsung di kotak Rerata atau Nilai Akhir. Tanpa konfirmasi, tetapi ditandai Manual, diberitahukan saat kirim, dan tercatat di log. Tidak tampil di live view, situs, maupun PDF.',
        shots: [['manual-1', 'Rerata manual']] },
      { id: 'tarik', m: 0, who: 'Asisten Juri', where: 'Penilaian', href: '#/nilai', title: 'Tarik kembali sebelum diverifikasi',
        text: 'Salah kirim? Ketuk nama atlet di daftar → Tarik kembali, perbaiki, kirim lagi. Nilai yang dikembalikan verifikator bertanda merah di daftar, dengan catatan verifikator di halaman atlet.',
        shots: [['tarik-1', 'Tarik kembali'], ['tarik-2', 'Dikembalikan verifikator']] },
      { id: 'verif', m: 1, who: 'Verifikator Nilai', where: 'Verifikasi nilai', href: '#/verifikasi', title: 'Verifikasi atau kembalikan',
        text: 'Antrean diperbarui setiap 3 detik. Cocokkan dengan lembar kertas; angka bisa diubah langsung di kartu. Verifikasi = nilai langsung tayang di Public Live View (belum resmi). Kembalikan = kembali ke asisten juri dengan catatan.',
        shots: [['verif-1', 'Antrean']] },
      { id: 'peratlet', m: 0, who: 'Verifikator, TD, Owner, Superadmin', where: 'Penilaian / Lembar nilai → Tampilan', href: '#/nilai', title: 'Pakai tampilan Per atlet (bila perlu)',
        text: 'Pilih Tabel untuk melihat semua atlet sekaligus, atau Per atlet untuk halaman dengan foto dan identitas seperti asisten juri. Di Per atlet, tombol verifikasi, kembalikan, dan koreksi ada di bawah kotak nilai. Asisten juri selalu memakai Per atlet.',
        shots: [['peratlet-1', 'Pilih tampilan'], ['peratlet-2', 'Verifikasi per atlet']] },
      { id: 'koreksi', m: 0, who: 'Verifikator Nilai', where: 'Verifikasi nilai → Lembar kategori', href: '#/verifikasi', title: 'Koreksi setelah diverifikasi',
        text: 'Buka atlet di Lembar kategori → Simpan koreksi (wajib alasan) atau Batalkan verifikasi. Live view langsung diperbarui; semua tercatat di log.',
        shots: [['koreksi-1', 'Koreksi nilai']] },
      { id: 'jeda', m: 0, who: 'Owner, Superadmin', where: 'Layar live', href: '#/layar', title: 'Pantau tayangan dan beban server',
        text: 'Pantau Penonton online (batas default 50 perangkat). Bila server berat, Jeda tayangan publik: TV venue tetap jalan, halaman publik menampilkan pesan jeda.',
        shots: [['jeda-1', 'Tayangan publik']] },
    ] },
    { phase: 'Setelah kategori selesai', steps: [
      { id: 'pdf', m: 1, who: 'TD', where: 'Konfirmasi hasil (TD)', href: '#/hasil-resmi', title: 'Unduh dan periksa PDF hasil',
        text: 'Pastikan semua nilai terverifikasi. Periksa nilai seri (ditandai) dan nilai bertanda Manual, lalu Unduh PDF hasil: peringkat, nilai per alat, panel juri dan petugas.',
        shots: [['td-1', 'Periksa dan unduh PDF']] },
      { id: 'konfirmasi', m: 1, who: 'TD', where: 'Konfirmasi hasil (TD)', href: '#/hasil-resmi', title: 'Konfirmasi hasil & publikasikan medali',
        text: 'Setelah PDF benar, klik Konfirmasi. Hasil resmi, tabel medali, dan sertifikat langsung tampil di halaman Hasil situs; nilai kategori terkunci.',
        shots: [['td-2', 'Konfirmasi']] },
      { id: 'sertifikat', m: 0, who: 'TD, Owner, Superadmin', where: 'Hasil & medali', href: '#/hasil', title: 'Unduh sertifikat dan tabel medali',
        text: 'Sertifikat juara (PDF) untuk dicetak, tabel medali per kab/kota dan klub, hasil beregu.',
        shots: [['hasil-1', 'Hasil & medali']] },
      { id: 'tarikhasil', m: 0, who: 'Superadmin, Owner', where: 'Konfirmasi hasil (TD)', href: '#/hasil-resmi', title: 'Tarik hasil resmi bila ada koreksi',
        text: 'Hasil dan medali kategori hilang dari situs, nilai terbuka untuk koreksi verifikator, lalu TD membuat PDF dan mengonfirmasi ulang.',
        shots: [['tarikhasil-1', 'Tarik hasil resmi']] },
      { id: 'log', m: 0, who: 'Owner, Superadmin', where: 'Log', href: '#/log', title: 'Telusuri riwayat',
        text: 'Semua perubahan nilai (sebelum/sesudah, oleh siapa, alasan, tanda Manual) dan aktivitas konsol juri.',
        shots: [['log-1', 'Log']] },
    ] },
  ];
  // Gambar panduan: assets/img/tutorial/flow/<id>.webp (data contoh, bukan atlet asli).
  // Anotasi (kotak + nomor + keterangan) di anotasi.json: [x, y, lebar, tinggi] dalam % gambar.
  const FLOW_V = '0512u';
  const FLOW_IMG = (id) => `../assets/img/tutorial/flow/${id}.webp?v=${FLOW_V}`;
  let FLOW_ANN = null;
  const flowPref = (k, d) => { try { const x = localStorage.getItem('jo_flow_' + k); return x === null ? d : x; } catch (e) { return d; } };
  const flowSet = (k, val) => { try { localStorage.setItem('jo_flow_' + k, val); } catch (e) {} };
  async function tutorialPage(v, ctx) {
    const { esc } = ctx;
    if (!FLOW_ANN) { try { FLOW_ANN = await (await fetch(`../assets/img/tutorial/flow/anotasi.json?v=${FLOW_V}`)).json(); } catch (e) { FLOW_ANN = {}; } }
    const st = { all: flowPref('all', '0') === '1', open: flowPref('open', 'kode'), cur: '', shot: 0, list: flowPref('list', '1') === '1', pic: flowPref('pic', '1') === '1' };
    const narrow = window.matchMedia('(max-width: 1000px)');
    const steps = () => FLOW.flatMap((p) => p.steps.filter((x) => st.all || x.m));
    const findStep = (id) => FLOW.flatMap((p) => p.steps).find((x) => x.id === id);
    // Figur bernomor: gambar + kotak anotasi + keterangan. Dipakai di panel kanan, di dalam langkah (layar sempit), dan di pembesaran.
    const figure = (x, big) => {
      const [sid] = x.shots[Math.min(st.shot, x.shots.length - 1)];
      const A = FLOW_ANN[sid] || { w: 16, h: 10, a: [] };
      const r = (A.w / A.h).toFixed(4);
      return `<div class="fx-fig${big ? ' big' : ''}"><div class="fx-img" style="aspect-ratio:${A.w}/${A.h};max-width:calc(${big ? 82 : 52}vh * ${r})">
          <img src="${FLOW_IMG(sid)}" alt="${esc(x.shots[Math.min(st.shot, x.shots.length - 1)][1])}" width="${A.w}" height="${A.h}" ${big ? '' : 'loading="lazy"'}>
          ${A.a.map(([ax, ay, aw, ah], i) => `<span class="fx-box" data-n="${i + 1}" style="left:${ax}%;top:${ay}%;width:${aw}%;height:${ah}%"><b>${i + 1}</b></span>`).join('')}
</div>
        ${big ? '' : '<div class="fx-under"><span>Arahkan kursor atau ketuk nomor untuk menyorot.</span><button type="button" class="fx-zoom" data-zoom>Perbesar gambar</button></div>'}
        <ol class="fx-legend">${A.a.map((a, i) => `<li data-n="${i + 1}"><b>${i + 1}</b><span>${esc(a[4])}</span></li>`).join('')}</ol></div>`;
    };
    const tabs = (x) => x.shots.length > 1 ? `<div class="fx-tabs" role="tablist">${x.shots.map(([, c], i) => `<button type="button" role="tab" data-shot="${i}" aria-selected="${i === st.shot}">${esc(c)}</button>`).join('')}</div>` : '';
    const viewer = (x) => `<div class="fx-view-h"><div><small>Langkah ${x.m ? x.n : '·'} · gambar ${Math.min(st.shot, x.shots.length - 1) + 1}/${x.shots.length}</small><b>${esc(x.title)}</b></div>
        ${narrow.matches ? '' : '<button type="button" class="btn btn-ghost btn-sm" data-pic="0" title="Sembunyikan gambar">Sembunyikan gambar</button>'}</div>
      ${tabs(x)}${figure(x)}`;
    const draw = () => {
      let n = 0; FLOW.forEach((p) => p.steps.forEach((x) => { if (x.m) x.n = ++n; }));
      const vis = steps();
      if (st.open && !vis.some((x) => x.id === st.open)) st.open = vis[0].id;
      if (st.open) st.cur = st.open;
      if (!vis.some((x) => x.id === st.cur)) st.cur = vis[0].id;
      const cur = findStep(st.cur);
      const nm = FLOW.reduce((a, p) => a + p.steps.filter((x) => x.m).length, 0);
      const no = FLOW.reduce((a, p) => a + p.steps.filter((x) => !x.m).length, 0);
      const wide = !narrow.matches;
      const list = wide ? st.list : true; const pic = wide ? st.pic : true;
      v.innerHTML = `<div class="row" style="justify-content:space-between;gap:12px;flex-wrap:wrap;align-items:flex-end">
          <div><h1>Judging Flow System - Tutorial</h1><p class="muted" style="margin:0">Alur kerja konsol juri dari persiapan sampai hasil resmi.</p></div>
          <button type="button" class="btn ${st.all ? 'btn-ghost' : 'btn-primary'}" id="ftg" aria-pressed="${st.all}">${st.all ? `Hanya langkah wajib (${nm})` : `Tampilkan semua langkah (+${no} opsional)`}</button></div>
        <p class="small" style="margin:14px 0 12px"><span class="pill fl-m">Wajib</span> harus dilakukan agar nilai sampai ke hasil resmi${st.all ? ' · <span class="pill fl-o">Opsional</span> bila diperlukan' : ''}</p>
        <div class="fx${list ? '' : ' no-list'}${pic ? '' : ' no-pic'}">
          ${list ? `<div class="fx-steps"><div class="fx-steps-h"><b>Langkah</b>${wide ? '<button type="button" class="btn btn-ghost btn-sm" data-list="0" title="Ciutkan daftar langkah">Ciutkan</button>' : ''}</div>
            ${FLOW.map((p) => { const ss = p.steps.filter((x) => st.all || x.m); if (!ss.length) return '';
              return `<section class="fx-phase"><h2>${esc(p.phase)}</h2>${ss.map((x) => { const op = x.id === st.open;
                return `<div class="fx-step ${x.m ? 'm' : 'o'}${op ? ' open' : ''}" data-step="${x.id}">
                  <button type="button" class="fx-step-h" data-go="${x.id}" aria-expanded="${op}"><span class="fl-n">${x.m ? x.n : '·'}</span><span class="fx-t">${esc(x.title)}</span>
                    ${x.m ? '' : '<span class="pill fl-o">Opsional</span>'}<svg class="fx-chev" viewBox="0 0 24 24" aria-hidden="true"><path d="M6 9l6 6 6-6"/></svg></button>
                  ${op ? `<div class="fx-step-b"><div class="fl-meta"><span>${esc(x.who)}</span><span>${x.href ? `<a href="${x.href}">${esc(x.where)}</a>` : esc(x.where)}</span></div>
                    <p>${esc(x.text)}</p>${wide ? '' : `<div class="fx-inline">${tabs(x)}${figure(x)}</div>`}</div>` : ''}</div>`; }).join('')}</section>`; }).join('')}</div>`
          : `<div class="fx-rail"><button type="button" class="btn btn-ghost btn-sm" data-list="1" title="Tampilkan daftar langkah">Langkah</button>
              ${vis.map((x) => `<button type="button" class="fx-dot${x.id === st.cur ? ' on' : ''}${x.m ? '' : ' o'}" data-go="${x.id}" title="${esc(x.title)}">${x.m ? x.n : '·'}</button>`).join('')}</div>`}
          ${wide ? (pic ? `<div class="fx-view">${viewer(cur)}</div>` : `<div class="fx-pic-off"><button type="button" class="btn btn-ghost btn-sm" data-pic="1">Tampilkan gambar</button></div>`) : ''}
        </div>`;
      bind();
    };
    const zoom = (x) => {
      const d = document.createElement('dialog'); d.className = 'fx-lb';
      const paint = () => { d.innerHTML = `<div class="fx-lb-h"><b>${esc(x.title)}</b><button type="button" class="btn btn-ghost btn-sm" data-close>Tutup</button></div>${tabs(x)}${figure(x, true)}`;
        d.querySelector('[data-close]').onclick = () => d.close();
        d.querySelectorAll('[data-shot]').forEach((b) => b.onclick = () => { st.shot = Number(b.dataset.shot); paint(); });
        hover(d); };
      paint(); document.body.appendChild(d); d.addEventListener('close', () => { d.remove(); draw(); });
      d.addEventListener('click', (ev) => { if (ev.target === d) d.close(); });
      d.showModal();
    };
    // sorot kotak dan keterangan bernomor yang sama (arahkan kursor atau ketuk)
    const hover = (root) => root.querySelectorAll('.fx-fig').forEach((f) => {
      const set = (n) => f.querySelectorAll('[data-n]').forEach((el) => el.classList.toggle('hi', el.dataset.n === n));
      f.querySelectorAll('[data-n]').forEach((el) => {
        el.addEventListener('mouseenter', () => set(el.dataset.n)); el.addEventListener('mouseleave', () => set(''));
        el.addEventListener('click', (ev) => { if (el.classList.contains('fx-box')) ev.stopPropagation(); set(el.classList.contains('hi') ? '' : el.dataset.n); });
      });
    });
    const bind = () => {
      v.querySelector('#ftg').onclick = () => { st.all = !st.all; flowSet('all', st.all ? '1' : '0'); draw(); };
      v.querySelectorAll('[data-go]').forEach((b) => b.onclick = () => {
        const id = b.dataset.go;
        if (id === st.open && b.classList.contains('fx-step-h')) { st.open = ''; } else { if (id !== st.cur) st.shot = 0; st.open = id; }
        flowSet('open', st.open || ''); draw();
        if (st.open && narrow.matches) {
          const el = v.querySelector(`[data-step="${st.open}"]`); const tl = document.querySelector('.topline');
          if (el) window.scrollTo({ top: el.getBoundingClientRect().top + window.scrollY - (tl ? tl.offsetHeight : 60) - 10, behavior: 'smooth' });
        }
      });
      v.querySelectorAll('[data-shot]').forEach((b) => b.onclick = () => { st.shot = Number(b.dataset.shot); draw(); });
      v.querySelectorAll('[data-list]').forEach((b) => b.onclick = () => { st.list = b.dataset.list === '1'; if (!st.list) st.pic = true; flowSet('list', st.list ? '1' : '0'); flowSet('pic', st.pic ? '1' : '0'); draw(); });
      v.querySelectorAll('[data-pic]').forEach((b) => b.onclick = () => { st.pic = b.dataset.pic === '1'; if (!st.pic) st.list = true; flowSet('pic', st.pic ? '1' : '0'); flowSet('list', st.list ? '1' : '0'); draw(); });
      v.querySelectorAll('[data-zoom], .fx-img img').forEach((b) => b.onclick = () => { const x = findStep(st.cur); if (x) zoom(x); });
      hover(v);
    };
    const onMq = () => { if (v.isConnected) draw(); else narrow.removeEventListener('change', onMq); };
    narrow.addEventListener('change', onMq);
    if (st.open && !findStep(st.open)) st.open = 'kode';
    draw();
  }

  // =====================================================================
  //  BEREGU: tabel tim per level (lihat saja, semua kode), 12 Des 2026
  // =====================================================================
  // 13 Des: PDF hasil beregu (per level: peringkat tim, total, anggota dan yang dihitung)
  // docIn: sambung ke PDF hasil yang sudah ada (16 Des: nomor beregu di akhir PDF hasil Artistik)
  function teamsPdf(levels, counting, subtitle, docIn) {
    const { jsPDF } = window.jspdf; const doc = docIn || new jsPDF({ orientation: 'landscape', unit: 'mm', format: 'a4' });
    const DNM = { WAG: 'Artistik Putri', MAG: 'Artistik Putra', RG: 'Ritmik', AER: 'Aerobik' };
    const W = 297, H = 210, M = 12, avail = W - 2 * M; let y = 14; let first = !docIn;
    const fit = (t, w, fs) => { doc.setFontSize(fs); let v = String(t || ''); if (doc.getTextWidth(v) <= w) return v; while (v.length > 1 && doc.getTextWidth(v + '…') > w) v = v.slice(0, -1); return v + '…'; };
    const MED = { 1: 'Emas', 2: 'Perak', 3: 'Perunggu' };
    levels.forEach((L) => {
      if (!first) doc.addPage(); first = false; y = 14;
      const title = () => {
        doc.setFont('helvetica', 'bold'); doc.setFontSize(13); doc.text('JABAR OPEN 2026 · HASIL BEREGU', M, y);
        doc.setFontSize(11); doc.text(`${DNM[L.discipline] || L.discipline} ${L.level}`, M, y + 6);
        doc.setFont('helvetica', 'normal'); doc.setFontSize(8);
        doc.text(`Gymnasium Arcamanik, Bandung · ${subtitle} · dicetak ${new Date().toLocaleString('id-ID', { timeZone: 'Asia/Jakarta' })} WIB · nilai terverifikasi, belum resmi`, M, y + 11);
        doc.text(`Nilai tim = jumlah ${counting} total serba bisa terbaik anggota.`, M, y + 15); y += 21;
      };
      title();
      if (!L.results.length) { doc.text('Belum ada tim.', M, y); return; }
      L.results.forEach((r) => {
        const need = 9 + r.members.length * 5.2 + 6;
        if (y + Math.min(need, 60) > H - 12) { doc.addPage(); y = 14; title(); }
        doc.setFillColor(19, 40, 74); doc.rect(M, y - 4.6, avail, 7.4, 'F'); doc.setTextColor(255);
        doc.setFont('helvetica', 'bold'); doc.setFontSize(10); doc.text(String(r.rank || '–'), M + 2, y);
        doc.text(fit(r.name, 140, 10), M + 11, y);
        doc.setFont('helvetica', 'normal'); doc.setFontSize(7.4); doc.text(fit([r.club, r.region].filter(Boolean).join(' · '), 90, 7.4), M + 155, y);
        doc.setFont('helvetica', 'bold'); doc.setFontSize(10); doc.text(f3(r.total), W - M - 2, y, { align: 'right' });
        doc.setTextColor(0); y += 6;
        if (r.rank && r.rank <= 3) { doc.setFontSize(7.4); doc.setFont('helvetica', 'bold'); doc.text('Juara ' + r.rank + ' (' + MED[r.rank] + ')', M + 11, y); y += 4.4; }
        doc.setFont('helvetica', 'bold'); doc.setFontSize(6.8); doc.setTextColor(90);
        doc.text('Anggota', M + 11, y); doc.text('Kategori', M + 130, y); doc.text('Serba bisa', W - M - 22, y, { align: 'right' }); doc.text('Dihitung', W - M - 2, y, { align: 'right' });
        doc.setTextColor(0); y += 4.4;
        r.members.forEach((m, i) => {
          if (y > H - 12) { doc.addPage(); y = 14; title(); }
          if (m.counted) { doc.setFillColor(236, 246, 238); doc.rect(M + 9, y - 3.4, avail - 9, 5, 'F'); }
          doc.setFont('helvetica', m.counted ? 'bold' : 'normal'); doc.setFontSize(7.8);
          doc.text(fit(m.name + (m.athlete_no ? '  ' + m.athlete_no : ''), 115, 7.8), M + 11, y);
          doc.setFont('helvetica', 'normal'); doc.setFontSize(7.2); doc.text(fit(m.category || '', 95, 7.2), M + 130, y);
          doc.setFontSize(7.8); doc.text(m.total != null ? f3(m.total) : '–', W - M - 22, y, { align: 'right' });
          doc.text(m.counted ? 'Ya' : '', W - M - 2, y, { align: 'right' });
          y += 5;
        });
        doc.setFontSize(6.6); doc.setTextColor(110); doc.text(`${r.n_scored}/${r.n_members} anggota sudah punya nilai.`, M + 11, y); doc.setTextColor(0); y += 7;
      });
    });
    return doc;
  }
  // 14 Des: perolehan medali gabungan semua hari & kategori, per klub atau kab/kota
  async function medalPage(v, ctx) {
    const { esc, api } = ctx;
    const APN2 = { VT: 'Meja lompat', UB: 'Palang bertingkat', BB: 'Balok', FX: 'Lantai', PH: 'Kuda pelana', SR: 'Gelang', PB: 'Palang sejajar', HB: 'Palang tunggal' };
    const TYP = { sb: 'Serba bisa', alat: 'Per alat', festival: 'Festival', beregu: 'Beregu', mini: 'Mini' };
    const DN = { WAG: 'Putri', MAG: 'Putra', RG: 'Ritmik', AER: 'Aerobik' };
    const MEDN = { emas: 'Emas', perak: 'Perak', perunggu: 'Perunggu' };
    const F = S.medF || (S.medF = { by: 'club', q: '', types: ['sb', 'alat', 'festival', 'beregu'], disc: '', open: '' });
    let M = null;
    const keyOf = (r) => (F.by === 'club' ? r.club : r.region) || (F.by === 'club' ? 'Perorangan' : 'Tanpa kab/kota');
    const draw = () => {
      const rows = M.rows.filter((r) => r.type !== 'pending' && F.types.includes(r.type) && (!F.disc || r.disc === F.disc));
      const pend = M.rows.filter((r) => r.type === 'pending' && (!F.disc || r.disc === F.disc));
      const discs = [...new Set(M.rows.map((r) => r.disc))];
      const G = new Map();
      rows.forEach((r) => { const k = keyOf(r); const g = G.get(k) || { k, emas: 0, perak: 0, perunggu: 0, mini: 0, list: [] }; if (r.type === 'mini') g.mini++; else g[r.medal]++; g.list.push(r); G.set(k, g); });
      const q = F.q.trim().toLowerCase();
      let list = [...G.values()].sort((x, y) => y.emas - x.emas || y.perak - x.perak || y.perunggu - x.perunggu || y.mini - x.mini || x.k.localeCompare(y.k));
      let rk = 0; let prev = null; list.forEach((g, i) => { const sig = [g.emas, g.perak, g.perunggu].join('|'); if (sig !== prev) rk = i + 1; prev = sig; g.rk = rk; });
      const shown = q ? list.filter((g) => g.k.toLowerCase().includes(q)) : list;
      const tot = (g) => g.emas + g.perak + g.perunggu;
      const sum = list.reduce((a, g) => ({ e: a.e + g.emas, p: a.p + g.perak, b: a.b + g.perunggu, m: a.m + g.mini }), { e: 0, p: 0, b: 0, m: 0 });
      const showMini = F.types.includes('mini');
      const det = (g) => g.list.slice().sort((x, y) => ['emas', 'perak', 'perunggu'].indexOf(x.medal) - ['emas', 'perak', 'perunggu'].indexOf(y.medal) || (x.cat || '').localeCompare(y.cat || ''))
        .map((r) => `<tr><td><span class="medal ${r.medal}"></span> ${r.type === 'mini' ? 'Mini ' : ''}${MEDN[r.medal] || ''}</td><td><b>${esc(r.name || '')}</b>${r.no ? ` <span class="tiny muted">${esc(r.no)}</span>` : ''}${F.by === 'region' ? `<br><span class="tiny muted">${esc(r.club || '')}</span>` : ''}</td><td>${esc(TYP[r.type])}${r.app ? ' · ' + esc(APN2[r.app] || r.app) : ''}</td><td class="small">${esc(r.cat || '')}</td></tr>`).join('');
      const scroll = window.scrollY;
      v.innerHTML = `<h1>Perolehan medali</h1>
        <p class="muted">Gabungan semua hari, sesi, dan kategori dari nilai yang sudah diverifikasi. Belum resmi sampai dikonfirmasi TD. Diperbarui tiap menit.</p>
        <div class="medf">
          <div class="field"><span class="f">Kelompokkan</span><div class="seg"><label><input type="radio" name="mby" value="club" ${F.by === 'club' ? 'checked' : ''}>Klub</label><label><input type="radio" name="mby" value="region" ${F.by === 'region' ? 'checked' : ''}>Kab/kota</label></div></div>
          ${discs.length > 1 ? `<div class="field"><span class="f">Disiplin</span><div class="seg"><label><input type="radio" name="mdi" value="" ${!F.disc ? 'checked' : ''}>Semua</label>${discs.map((d) => `<label><input type="radio" name="mdi" value="${d}" ${F.disc === d ? 'checked' : ''}>${esc(DN[d] || d)}</label>`).join('')}</div></div>` : ''}
          <div class="field" style="flex:1;min-width:200px"><label class="f" for="mq">Cari ${F.by === 'club' ? 'klub' : 'kab/kota'}</label><input id="mq" type="search" value="${esc(F.q)}" placeholder="mis. Unstoppable" autocomplete="off"></div>
        </div>
        <div class="qf-chips medt" role="group" aria-label="Jenis medali">${Object.keys(TYP).map((t) => `<button type="button" data-mt="${t}" aria-pressed="${F.types.includes(t)}">${TYP[t]}</button>`).join('')}</div>
        <div class="medsum"><span><span class="medal emas"></span> ${sum.e} Emas</span><span><span class="medal perak"></span> ${sum.p} Perak</span><span><span class="medal perunggu"></span> ${sum.b} Perunggu</span>${showMini ? `<span>${sum.m} Mini</span>` : ''}<span class="muted">${list.length} ${F.by === 'club' ? 'klub' : 'kab/kota'}</span></div>
        <div class="tbl-wrap"><table class="tbl medt-tbl"><thead><tr><th class="c">#</th><th>${F.by === 'club' ? 'Klub' : 'Kab/kota'}</th><th class="r">Emas</th><th class="r">Perak</th><th class="r">Perunggu</th><th class="r">Total</th>${showMini ? '<th class="r">Mini</th>' : ''}</tr></thead><tbody>
          ${shown.length ? shown.map((g) => `<tr class="click${F.open === g.k ? ' open' : ''}" data-k="${esc(g.k)}"><td class="c">${g.rk}</td><td><b>${esc(g.k)}</b> <span class="tiny muted">${F.open === g.k ? 'tutup' : 'rincian'}</span></td><td class="r num">${g.emas}</td><td class="r num">${g.perak}</td><td class="r num">${g.perunggu}</td><td class="r num"><b>${tot(g)}</b></td>${showMini ? `<td class="r num">${g.mini}</td>` : ''}</tr>
            ${F.open === g.k ? `<tr class="meddet"><td></td><td colspan="${showMini ? 6 : 5}"><table class="meddet-tbl"><tbody>${det(g)}</tbody></table></td></tr>` : ''}`).join('') : `<tr><td colspan="7" class="empty">Tidak ada ${F.by === 'club' ? 'klub' : 'kab/kota'} yang cocok.</td></tr>`}
        </tbody></table></div>
        ${pend.length ? `<p class="tiny muted" style="margin-top:10px">Belum dihitung (masih ada atlet yang belum bertanding): ${pend.map((x) => `${esc(x.cat)} (${x.n} belum bernilai)`).join(' · ')}. Medali festival tetap dihitung per atlet.</p>` : ''}`;
      window.scrollTo(0, scroll);
      v.querySelectorAll('[name=mby]').forEach((r) => r.onchange = () => { F.by = r.value; F.open = ''; F.q = ''; draw(); });
      v.querySelectorAll('[name=mdi]').forEach((r) => r.onchange = () => { F.disc = r.value; draw(); });
      const mq = v.querySelector('#mq'); mq.oninput = () => { F.q = mq.value; const pos = mq.selectionStart; draw(); const n = v.querySelector('#mq'); n.focus(); n.setSelectionRange(pos, pos); };
      v.querySelectorAll('[data-mt]').forEach((b) => b.onclick = () => { const t = b.dataset.mt; F.types = F.types.includes(t) ? F.types.filter((x) => x !== t) : F.types.concat(t); if (!F.types.length) F.types = [t]; draw(); });
      v.querySelectorAll('tr[data-k]').forEach((tr) => tr.onclick = () => { F.open = F.open === tr.dataset.k ? '' : tr.dataset.k; draw(); });
    };
    const load = async () => { M = await api('console_j_medals'); if (v.isConnected && !(document.activeElement && document.activeElement.id === 'mq')) draw(); };
    ctx.loading(v); await load();
    ctx.setPageTimer(async () => { try { await load(); } catch (e) {} }, 60000);
  }
  async function bereguPage(v, ctx) {
    const { esc, api } = ctx;
    const DNM = { WAG: 'Artistik Putri', MAG: 'Artistik Putra', RG: 'Ritmik', AER: 'Aerobik' };
    let T = null; let sel = S.teamLv || '';
    const draw = () => {
      const lv = T.levels;
      if (!lv.length) { v.innerHTML = '<h1>Beregu</h1><p class="note info">Belum ada tim beregu di disiplin ini.</p>'; return; }
      if (!lv.some((x) => x.discipline + '|' + x.level === sel)) sel = lv[0].discipline + '|' + lv[0].level;
      S.teamLv = sel;
      const L = lv.find((x) => x.discipline + '|' + x.level === sel);
      const medal = (r) => (r.rank && r.rank <= 3 ? `<span class="medal ${['emas', 'perak', 'perunggu'][r.rank - 1]}"></span>` : '');
      const sids = new Set(); lv.forEach((x) => x.results.forEach((r) => r.members.forEach((m) => { if (m.session_id) sids.add(String(m.session_id)); })));
      const sessions = ((JC && JC.sessions) || []).filter((x) => sids.has(String(x.id)));
      if (!S.teamSess || !sessions.some((x) => String(x.id) === String(S.teamSess))) S.teamSess = sessions.length ? String(currentSess(sessions) || sessions[0].id) : '';
      v.innerHTML = `<h1>Beregu</h1><p class="muted">Lihat saja. Nilai tim = jumlah ${T.counting} total serba bisa terbaik anggota, dari nilai yang sudah diverifikasi. Diperbarui otomatis.</p>
        <section class="card" style="margin:0 0 16px"><div class="bar" style="margin:0;align-items:end">
          ${sessions.length ? `<div class="field" style="min-width:220px"><label class="f" for="tps">PDF beregu per sesi</label><select id="tps">${sessOptions(sessions, S.teamSess, false)}</select></div>
          <button class="btn btn-dark btn-sm" id="tsp">Unduh PDF sesi</button>` : ''}
          <button class="btn btn-ghost btn-sm" id="tap">PDF semua beregu</button></div>
          <p class="tiny muted" style="margin:6px 0 0">PDF sesi berisi semua level yang anggotanya tampil di sesi itu, dengan peringkat tim lengkap level tersebut. Nilai terverifikasi saat diunduh.</p></section>
        <div class="jtabs" role="tablist">${lv.map((x) => { const k = x.discipline + '|' + x.level; const n = x.results.length; return `<button type="button" role="tab" data-lv="${esc(k)}" aria-selected="${k === sel}">${esc(x.level)}<small>${esc(DNM[x.discipline] || x.discipline)} · ${n} tim</small></button>`; }).join('')}</div>
        <div class="tm-list">${L.results.map((r) => `<section class="card tm-card">
            <header class="tm-h"><span class="tm-rank">${r.rank || '–'}</span><div class="tm-t"><b>${esc(r.name)}</b><small>${esc(r.club || '')}${r.region ? ' · ' + esc(r.region) : ''}</small></div>
              <div class="tm-tot">${medal(r)}<span class="tm-box"><small>Total tim</small><b>${f3(r.total)}</b></span></div></header>
            <table class="tbl tm-tbl"><thead><tr><th>Anggota</th><th>Kategori</th><th class="r">Serba bisa</th><th class="c">Dihitung</th></tr></thead><tbody>
              ${r.members.map((m) => `<tr class="${m.counted ? 'tm-on' : ''}"><td><strong>${esc(m.name)}</strong>${m.athlete_no ? ` <span class="tiny muted">${esc(m.athlete_no)}</span>` : ''}${m.team_only ? ' <span class="pill">khusus beregu</span>' : ''}</td><td class="small">${esc(m.category || '')}</td><td class="r num">${f3(m.total)}</td><td class="c">${m.counted ? '<span class="pill ok">Ya</span>' : ''}</td></tr>`).join('')}
            </tbody></table>
            <p class="tiny muted" style="margin:8px 0 0">${r.n_scored}/${r.n_members} anggota sudah punya nilai.</p></section>`).join('') || '<p class="empty">Belum ada tim.</p>'}</div>`;
      v.querySelectorAll('[data-lv]').forEach((b) => b.onclick = () => { sel = b.dataset.lv; draw(); });
      const mk = async (btn, levels, sub, fname) => {
        const t = btn.textContent; btn.disabled = true; btn.textContent = 'Membuat PDF…';
        try { if (window.__joVendors) await window.__joVendors; if (!levels.length) { ctx.toast('Belum ada tim di pilihan ini.', 'bad'); return; } teamsPdf(levels, T.counting, sub).save(fname); }
        catch (e) { ctx.toast(e.message, 'bad'); } finally { btn.disabled = false; btn.textContent = t; }
      };
      const tps = v.querySelector('#tps'); if (tps) tps.onchange = () => { S.teamSess = tps.value; };
      const tsp = v.querySelector('#tsp');
      if (tsp) tsp.onclick = () => { const sid = String(tps.value); const sx = sessions.find((x) => String(x.id) === sid);
        mk(tsp, lv.filter((x) => x.results.some((r) => r.members.some((m) => String(m.session_id) === sid))), sx ? sessName(sx) : 'Sesi',
          `beregu-${(sx ? sessName(sx) : 'sesi').toLowerCase().replace(/\s+/g, '-')}-${sx ? sx.day : ''}.pdf`); };
      v.querySelector('#tap').onclick = (ev) => mk(ev.currentTarget, lv, 'Semua level', 'beregu-semua.pdf');
    };
    const load = async () => { T = await api('console_j_teams'); if (v.isConnected) draw(); };
    try { await loadCats(ctx); } catch (e) {}
    ctx.loading(v); await load();
    ctx.setPageTimer(async () => { if (!v.isConnected) return; try { await load(); } catch (e) {} }, 15000);
  }

  // =====================================================================
  //  SERBA BISA: peringkat all-around per kategori (lihat saja, semua kode), 12 Des 2026
  // =====================================================================
  async function aaPage(v, ctx) {
    const { esc, api } = ctx;
    await loadCats(ctx, true);
    const sessions = (JC.sessions || []).filter((x) => !x.locked);
    if (S.aaSess == null || (S.aaSess && !sessions.some((x) => String(x.id) === String(S.aaSess)))) S.aaSess = currentSess(sessions);
    const inSess = (c) => !S.aaSess || (c.session_ids || []).map(String).includes(String(S.aaSess));
    const pickCat = () => { if (!S.aaCat || !JC.categories.some((c) => String(c.id) === String(S.aaCat) && inSess(c))) { const f = JC.categories.find((c) => inSess(c) && c.paid > 0) || JC.categories.find(inSess); S.aaCat = f ? String(f.id) : ''; } };
    pickCat();
    if (!JC.categories.length) { v.innerHTML = '<h1>Serba bisa</h1><p class="note info">Tidak ada kategori hari ini.</p>'; return; }
    v.innerHTML = `<h1>Serba bisa</h1><p class="muted">Lihat saja. Peringkat serba bisa (jumlah semua alat) dari nilai yang sudah diverifikasi${noLive(ctx) ? '. Nilai seri berbagi peringkat.' : ', dengan pemisah nilai seri dan batas klub yang sama seperti hasil resmi.'} Diperbarui otomatis.</p>
      <div class="bar">${sessions.length ? `<div class="field" style="min-width:220px"><label class="f" for="as">Sesi</label><select id="as">${sessOptions(sessions, S.aaSess, true)}</select></div>` : ''}
        <div class="field" style="flex:1;min-width:240px"><label class="f" for="ac">Kategori</label><select id="ac">${catOptions(S.aaCat, inSess)}</select></div>
        <div class="aa-pdf" style="display:flex;gap:8px;align-self:end;flex-wrap:wrap"><button class="btn btn-dark btn-sm" id="aap">PDF kategori ini</button><button class="btn btn-ghost btn-sm" id="aaps">PDF semua kategori sesi</button></div></div><div id="aab"></div>`;
    const box = v.querySelector('#aab');
    const MED = { emas: 'Emas', perak: 'Perak', perunggu: 'Perunggu' };
    const load = async (quiet) => {
      if (!S.aaCat) { box.innerHTML = '<p class="empty">Pilih kategori.</p>'; return; }
      if (!quiet) ctx.loading(box);
      const R = await api('console_td_results', { p_category: Number(S.aaCat) });
      if (!v.isConnected) return;
      const apps = R.apparatus; const res = R.results.filter((r) => !r.team_only);
      const ach = res.some((r) => r.ach_medal);
      const scored = res.filter((r) => r.n_scored > 0).length;
      const wait = partialOf(R);
      box.innerHTML = `<section class="card aa-card"><header class="aa-h"><div><h2>${esc(R.category.name_id)}</h2><small>${scored} dari ${res.length} atlet punya nilai terverifikasi${R.pending ? ` · ${R.pending} nilai menunggu verifikasi` : ''}</small></div>
          ${R.category.td_confirmed_at ? '<span class="pill ok">Resmi</span>' : '<span class="pill">Belum resmi</span>'}</header>
        ${wait ? `<p class="note warn" style="margin:0 0 10px">Peringkat sementara. ${wait} atlet kategori ini belum bertanding (sesi berikutnya), jadi medali serba bisa belum ditentukan.</p>` : ''}
        <div class="tbl-wrap"><table class="tbl aa-tbl"><thead><tr><th class="c">${wait ? 'Per. sem.' : 'Per.'}</th><th>Atlet</th><th>Klub</th>${apps.map((a) => `<th class="r">${esc(a.code)}</th>`).join('')}<th class="r">Serba bisa</th><th>${wait ? '' : ach ? 'Medali SB' : 'Medali'}</th>${ach ? '<th class="r">Rata-rata</th><th>Festival</th>' : ''}</tr></thead><tbody>
          ${res.map((r) => `<tr class="${!wait && r.rank && r.rank <= 3 ? 'aa-top' : ''}"><td class="c"><span class="aa-rk${!wait && r.rank && r.rank <= 3 ? ' r' + r.rank : ''}">${r.rank || '–'}</span></td>
            <td><strong>${r.athletes.map((a) => esc(a.name)).join(' / ')}</strong>${r.athletes[0] && r.athletes[0].athlete_no ? ` <span class="tiny muted">${esc(r.athletes[0].athlete_no)}</span>` : ''}</td>
            <td class="small">${esc(r.club)}${r.capped ? ' <span class="pill warn" title="Batas pesenam per klub">batas klub</span>' : ''}</td>
            ${apps.map((a) => `<td class="r num">${f3(r.scores ? r.scores[a.code] : null)}${a.code === 'VT' && r.vt1 != null ? `<br><span class="tiny muted">SB: L1 ${f3(r.vt1)}</span>` : ''}</td>`).join('')}
            <td class="r num"><strong class="aa-tot">${f3(r.total)}</strong></td>
            <td>${wait ? '' : r.medal ? `<span class="medal ${r.medal}"></span> ${MED[r.medal]}` : r.mini ? `<span class="pill">Mini ${{ 4: 'Emas', 5: 'Perak', 6: 'Perunggu' }[r.award_rank] || r.award_rank}</span>` : ''}</td>
            ${ach ? `<td class="r num">${r.ach_score != null ? f3(r.ach_score) : ''}</td><td>${r.ach_medal ? `<span class="medal ${r.ach_medal}"></span> ${MED[r.ach_medal]}` : ''}</td>` : ''}</tr>`).join('')}
          ${(R.dns || []).map((r) => `<tr class="muted"><td class="c"><span class="pill bad">DNS</span></td><td>${r.athletes.map((a) => esc(a.name)).join(' / ')}</td><td class="small">${esc(r.club)}</td>${apps.map(() => '<td class="r">–</td>').join('')}<td class="r"><strong>DNS</strong></td><td></td>${ach ? '<td></td><td></td>' : ''}</tr>`).join('')}
        </tbody></table></div></section>`;
    };
    v.querySelector('#ac').onchange = (ev) => { S.aaCat = ev.target.value; load(); };
    const mkPdf = async (btn, cats, fname) => {
      const t = btn.textContent; btn.disabled = true; btn.textContent = 'Membuat PDF…';
      try {
        if (window.__joVendors) await window.__joVendors;
        let doc = null;
        for (const c of cats) {
          const R = await api('console_td_results', { p_category: Number(c.id) });
          if (!R.results.some((r) => r.total != null)) continue;
          doc = resultsPdf(doc, R, { newPage: !!doc, byRank: true });
        }
        if (doc) doc.save(fname); else ctx.toast('Belum ada nilai terverifikasi.', 'bad');
      } catch (e) { ctx.toast(e.message, 'bad'); } finally { btn.disabled = false; btn.textContent = t; }
    };
    const slug = (x) => String(x || '').toLowerCase().replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
    v.querySelector('#aap').onclick = (ev) => { const c = JC.categories.find((x) => String(x.id) === String(S.aaCat)); if (c) mkPdf(ev.currentTarget, [c], `serba-bisa-${slug(c.name || c.name_id || c.code || c.id)}.pdf`); };
    v.querySelector('#aaps').onclick = (ev) => { const sx = sessions.find((x) => String(x.id) === String(S.aaSess));
      mkPdf(ev.currentTarget, JC.categories.filter(inSess), `serba-bisa-${sx ? slug(sessName(sx)) + '-' + sx.day : 'semua'}.pdf`); };
    const as = v.querySelector('#as');
    if (as) as.onchange = (ev) => { S.aaSess = ev.target.value; const jc = v.querySelector('#ac'); pickCat(); jc.innerHTML = catOptions(S.aaCat, inSess); jc.value = S.aaCat; load(); };
    await load();
    ctx.setPageTimer(async () => { if (!v.isConnected) return; try { await load(true); } catch (e) {} }, 15000);
  }

  // catatan klub yang perlu dikonfirmasi (ditampilkan di atas Start list konsol juri)
  async function clubNotes(box, ctx) {
    const { esc, api } = ctx;
    let N = [];
    try { N = await api('console_j_club_notes'); } catch (e) { return; }
    if (!N.length) { box.innerHTML = ''; return; }
    box.innerHTML = `<section class="card cn-card"><h2>Perlu konfirmasi (${N.length})</h2>
      <ul class="cn-list">${N.map((n) => `<li><b>${esc(n.name)}</b> <span class="small muted">${esc(n.category)} · ${esc(n.session || '')}${n.group ? ' · Grup ' + esc(n.group) : ''} · ${esc(n.club)}</span><br><span class="small">${esc(n.note)}</span></li>`).join('')}</ul></section>`;
  }

  window.JO_MOD = window.JO_MOD || {};
  // =====================================================================
  //  RITMIK LIVE SCORE: pratinjau (owner + TD Ritmik), 16 Des 2026. Tidak tayang; penayangan hanya atas perintah PM.
  // =====================================================================
  async function rgLivePage(v, ctx) {
    const { esc, api } = ctx;
    const SAMPLE = { play_id: 'contoh', entry_id: null, name: 'Nama Atlet', club: 'Nama Klub', city: 'Kota Bandung', category: 'Ritmik Profesional KU 9–10', panel: 'A', apparatus: 'BALL', app_name: 'Bola', dns: false,
      score: { db: 2.4, da: 1.35, d: 3.75, a: 6.2, e: 6.55, pen: 0.3, total: 16.2, status: 'submitted' } };
    v.innerHTML = `<h1>Ritmik live score</h1><div id="rlst"></div>
      <div style="aspect-ratio:16/9;width:100%;max-width:1200px;border:1px solid var(--line);border-radius:14px;overflow:hidden;background:#fff"><iframe id="rlf" title="Pratinjau layar Ritmik" src="../rg-tv.html?preview=1&v=${esc(ctx.version)}" style="width:100%;height:100%;border:0;display:block"></iframe></div>
      <p class="small muted" id="rlnote" style="margin-top:10px"></p>`;
    const fr = v.querySelector('#rlf'); let D = null; let photo = ''; let known = null; let ready = false;
    const push = () => { if (ready && D && fr.contentWindow) fr.contentWindow.postMessage({ jo: 'rg-preview', now: D.now || SAMPLE, photo: D.now ? photo : '', tag: D.now ? 'PRATINJAU' : 'CONTOH' }, location.origin); };
    const load = async () => {
      D = await api('console_rg_live', { p_known: known });
      const id = D.now ? D.now.entry_id : null;
      if (id !== known) { photo = D.photo || ''; known = id; }
      if (!v.isConnected) return;
      v.querySelector('#rlst').innerHTML = D.on ? '<p class="note bad"><b>Sedang tayang di TV venue.</b></p>' : '<p class="note info"><b>Siap, belum tayang.</b> Hanya terlihat di halaman ini, tidak di situs atau TV. Penayangan hanya oleh Daffa.</p>';
      v.querySelector('#rlnote').textContent = !D.now ? 'Data contoh. Begitu asisten juri mengirim nilai hari ini, layar ini menampilkan nilai itu.'
        : 'Menampilkan nilai yang terakhir dikirim asisten juri' + (D.now.score && D.now.score.practice ? ' (latihan).' : '.');
      push();
    };
    fr.onload = () => { ready = true; push(); };
    await load();
    ctx.setPageTimer(async () => { if (!v.isConnected || document.hidden) return; try { await load(); } catch (e) {} }, 4000);
  }

  window.JO_MOD['konsol-juri'] = {
    penilaian: (v, ctx) => sheetPage(v, ctx, 'asjur'),
    verifikasi: (v, ctx) => verifPage(v, ctx),
    pantau: (v, ctx) => sheetPage(v, ctx, 'pantau'),
    panel: (v, ctx) => panelPage(v, ctx),
    simstart: (v, ctx) => simStartPage(v, ctx),
    td: (v, ctx, o) => tdPage(v, ctx, o),
    layar: (v, ctx) => layarPage(v, ctx),
    ritmiklive: (v, ctx) => rgLivePage(v, ctx),
    log: (v, ctx) => logPage(v, ctx),
    petugas: (v, ctx) => petugasPage(v, ctx),
    tutorial: (v, ctx) => tutorialPage(v, ctx),
    beregu: (v, ctx) => bereguPage(v, ctx),
    serbabisa: (v, ctx) => aaPage(v, ctx),
    medali: (v, ctx) => medalPage(v, ctx),
    clubnotes: (box, ctx) => clubNotes(box, ctx),
  };
})();
