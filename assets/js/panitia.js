/* =====================================================================
   Jabar Open 2026 — konsol panitia (owner, superadmin, admin, TD, juri)
   ===================================================================== */
(function () {
  'use strict';
  const { esc, fmtRp, rpc } = JO;
  const root = document.getElementById('root');
  const DN = { MAG: 'Artistik Putra', WAG: 'Artistik Putri', RG: 'Ritmik', AER: 'Aerobik' };
  const DISCS = ['MAG', 'WAG', 'RG', 'AER'];
  const ROLE_CLUB = { pemilik: 'pemilik klub', admin: 'admin klub', pelatih: 'pelatih', manajer: 'manajer/official', lainnya: 'lainnya', atlet: 'atlet', ortu: 'orang tua/wali' };
  const ROLE = { owner: 'Owner', superadmin: 'Superadmin', admin: 'Admin', td: 'TD', juri: 'Juri', pemantau: 'Pemantau', bendahara: 'Bendahara', asjur: 'Asisten Juri', verifikator: 'Verifikator Nilai', operator: 'Operator Musik' };
  // Konsol juri (/juri/): halaman pertandingan saja, masuk per kotak disiplin (ART, RG, AER)
  const JURI = document.body.dataset.console === 'juri';
  const GROUPS = { ART: { name: 'Artistik', discs: ['MAG', 'WAG'] }, RG: { name: 'Ritmik', discs: ['RG'] }, AER: { name: 'Aerobik', discs: ['AER'] } };
  const DGN = { ART: 'Artistik', RG: 'Ritmik', AER: 'Aerobik' };
  const ST = { menunggu_pembayaran: 'Menunggu pembayaran', menunggu_verifikasi: 'Menunggu verifikasi', lunas: 'Lunas', perlu_perbaikan: 'Perlu perbaikan', dibatalkan: 'Dibatalkan' };
  let ME = null, CATS = null;
  const isSuper = () => ME && (ME.role === 'owner' || ME.role === 'superadmin');
  const isAdmin = () => ME && ['owner', 'superadmin', 'admin'].includes(ME.role);
  const isTD = () => ME && (ME.role === 'td' || ME.role === 'pemantau');   // hanya baca di halaman pertandingan
  const isViewer = () => ME && (ME.role === 'pemantau' || ME.role === 'bendahara');                        // pemantau: halaman pertandingan saja
  const canSee = () => isAdmin() || isTD();
  const isBendahara = () => ME && ME.role === 'bendahara';
  const isOwner = () => ME && ME.role === 'owner';
  // modul proyek (Gantt, Struktur, RAB, Pendapatan): skrip terpisah, dimuat saat dibuka
  const pmOn = () => ME && (ME.pm_enabled !== false || ME.role === 'owner');
  const pmView = () => pmOn() && ['owner', 'superadmin', 'td', 'bendahara'].includes(ME.role);
  const pmFin = () => pmOn() && ['owner', 'superadmin', 'bendahara'].includes(ME.role);   // halaman pertandingan: admin ke atas, TD & pemantau hanya baca
  const roMode = () => (ME && ME.role === 'pemantau' ? 'Mode pemantau' : 'Mode TD');
  let pageTimer = null;                        // polling halaman aktif (chat), dihentikan saat pindah halaman
  const setPageTimer = (fn, ms) => { clearInterval(pageTimer); pageTimer = setInterval(fn, ms); };
  const myDiscs = () => (ME && ME.discipline ? [ME.discipline] : JURI && ME && ME.group ? GROUPS[ME.group].discs : DISCS);
  const isAsjur = () => ME && ME.role === 'asjur';
  const isVerif = () => ME && ME.role === 'verifikator';
  const isOp = () => ME && ME.role === 'operator';   // 13 Des: Operator Musik Ritmik, hanya halaman Musik
  const isDummy = () => ME && ME.is_dummy;
  const canSwitch = () => ME && (['owner', 'superadmin', 'td'].includes(ME.role) || ME.is_dummy) && !ME.discipline && !ME.disc_group;   // kode dummy: semua disiplin
  // Tabel di ponsel tampil sebagai kartu: setiap sel diberi label dari judul kolomnya,
  // isinya dibungkus agar label dan nilai bisa berdampingan. Node dipindahkan (bukan
  // disalin) sehingga pendengar klik tetap menempel.
  function labelTables(scope) {
    (scope || document).querySelectorAll('table.tbl').forEach((tb) => {
      const heads = [];
      const hr = tb.tHead && tb.tHead.rows[tb.tHead.rows.length - 1];
      if (hr) [...hr.cells].forEach((th) => { const sub = th.querySelector('.tiny'); const c = th.cloneNode(true); c.querySelectorAll('br').forEach((x) => x.replaceWith(' ')); const lab = (sub ? sub.textContent : c.textContent).replace(/\s+/g, ' ').trim(); for (let k = 0; k < (th.colSpan || 1); k++) heads.push(lab); });
      tb.classList.toggle('tbl-nohead', !hr);
      [...tb.tBodies].forEach((tbd) => [...tbd.rows].forEach((tr) => {
        let col = 0;
        [...tr.cells].forEach((td) => {
          if (td.tagName === 'TD') {
            const lab = td.colSpan > 1 ? '' : (heads[col] || '');
            if (td.dataset.label !== lab) td.dataset.label = lab;
            const only = td.childNodes.length === 1 && td.firstChild.nodeType === 1 && td.firstChild.classList.contains('tdv');
            if (!only && td.childNodes.length) {
              const w = document.createElement('div'); w.className = 'tdv';
              while (td.firstChild) w.appendChild(td.firstChild);
              td.appendChild(w);
            }
          }
          col += td.colSpan || 1;
        });
      }));
    });
  }
  let labelQueued = false;
  new MutationObserver(() => {
    if (labelQueued) return; labelQueued = true;
    requestAnimationFrame(() => { labelQueued = false; labelTables(document); });
  }).observe(document.body, { childList: true, subtree: true });

  const num3 = (v) => (v == null || v === '' ? '–' : Number(v).toFixed(3));
  const dt = (d) => JO.fmtDateTime(d);
  const pill = (s) => JO.statusPill(s);
  const wa = (p) => { const d = String(p || '').replace(/\D/g, '').replace(/^0/, '62'); return d ? `https://wa.me/${d}` : '#'; };
  const catName = (id) => { const c = CATS && CATS.categories.find((x) => x.id === Number(id)); return c ? c.name_id : '#' + id; };
  const discApps = (code) => ((CATS && CATS.disciplines.find((d) => d.code === code)) || { apparatus: [] }).apparatus;
  const appName = (disc, code) => { const a = discApps(disc).find((x) => x.code === code); return a ? a.id : code; };
  const DOCS = [['akte_path', 'Akte'], ['ktp_path', 'KTP'], ['ijazah_path', 'Ijazah'], ['passport_path', 'Paspor'], ['bpjs_path', 'BPJS TK'], ['photo_path', 'Pas foto']];
  // hapus berkas di penyimpanan setelah data dihapus (owner/superadmin), lalu catat di Log
  async function removeFiles(files, ctx) {
    const by = {}; (files || []).forEach((f) => { (by[f.bucket] = by[f.bucket] || []).push(f.path); });
    let n = 0;
    for (const [b, paths] of Object.entries(by)) {
      const { data, error } = await JO.sb.storage.from(b).remove(paths);
      if (error) { JO.toast('Data terhapus, tetapi berkas gagal dihapus: ' + error.message, 'bad'); continue; }
      n += (data || []).length;
    }
    if (n) { try { await api('console_log_files_removed', { p_count: n, p_context: ctx }); } catch (e) {} }
    return n;
  }

  // ---------------- dasar ----------------
  // 13 Des 2026: sesi login browser hilang (token tidak bisa diperbarui, mis. kode yang sama dibuka di dua tab/perangkat)
  // membuat panggilan berjalan sebagai anon: 401 'permission denied for function' / JWT kedaluwarsa. Diperlakukan sebagai sesi berakhir
  // agar layar tidak diam-diam basi (sebelumnya polling 5 detik gagal tanpa pemberitahuan).
  const sessionLost = (e) => !!e && (['42501', 'PGRST301', 'PGRST302', 'PGRST303'].includes(e.code) || /JWT|permission denied for function/i.test(e.message || ''));
  async function api(fn, args) {
    try { return await rpc(fn, args || {}); }
    catch (e) {
      if (e.hint !== 'ERR_SESSION' && sessionLost(e)) { e.hint = 'ERR_SESSION'; e.message = 'Sesi di perangkat ini berakhir. Masuk lagi dengan kode akses.'; }
      if (e.hint === 'ERR_SESSION' && fn !== 'console_login' && fn !== 'console_juri_login') {
        clearInterval(pageTimer); pageTimer = null; ME = null;
        showLogin(JURI ? 'Sesi di perangkat ini berakhir (mungkin kode yang sama dibuka di tab atau perangkat lain). Masuk lagi dengan kode akses. Pakai satu tab saja.' : 'Sesi panitia berakhir. Masuk lagi dengan kode akses.');
      }
      throw e;
    }
  }
  // ---------- kepala tabel tetap terlihat saat halaman digulir ----------
  // Tabel yang muat selebar layar: position:sticky (mulus, tanpa JS saat menggulir).
  // Tabel yang lebih lebar (bisa digeser ke samping): salinan kepala berposisi tetap (fixed) di bawah bilah atas;
  // posisinya dipegang browser, JS hanya menampilkan/menyembunyikan dan menyamakan geseran samping.
  let stickRaf = 0; let fitRaf = 0; const CLONES = new Map();
  const topH = () => { const tl = document.querySelector('.topline'); return tl ? Math.max(0, tl.getBoundingClientRect().bottom) : 0; };
  function buildClone(w) {
    const t = w.querySelector(':scope > table.tbl'); const th = t && t.tHead; if (!th) return null;
    let c = CLONES.get(w);
    if (!c) {
      c = document.createElement('div'); c.className = 'tbl-stick';
      c.innerHTML = '<div class="in"><table class="tbl"></table></div>';
      document.body.appendChild(c); CLONES.set(w, c);
      w.addEventListener('scroll', () => { c.querySelector('table').style.transform = `translateX(${-w.scrollLeft}px)`; }, { passive: true });
    }
    const tb = c.querySelector('table'); tb.innerHTML = ''; tb.appendChild(th.cloneNode(true));
    tb.style.width = t.offsetWidth + 'px';
    const src = th.querySelectorAll('th'); const dst = tb.querySelectorAll('th');
    src.forEach((x, i) => { if (dst[i]) { const wd = x.getBoundingClientRect().width + 'px'; dst[i].style.width = wd; dst[i].style.minWidth = wd; dst[i].style.maxWidth = wd; } });
    tb.style.transform = `translateX(${-w.scrollLeft}px)`;
    return c;
  }
  function fitTables() {
    fitRaf = 0;
    const tl = document.querySelector('.topline');
    document.documentElement.style.setProperty('--tl-h', (tl ? tl.offsetHeight : 0) + 'px');
    const desk = window.matchMedia('(min-width:701px)').matches;
    document.querySelectorAll('.main .tbl-wrap').forEach((w) => {
      const t = w.querySelector(':scope > table.tbl'); if (!t || !t.tHead) return;
      w.classList.remove('fits'); // ukur dalam keadaan bisa digeser, supaya lebar wadah tidak ikut melebar
      const fits = t.offsetWidth <= w.clientWidth + 1;
      w.classList.toggle('fits', fits);
      if (desk && !fits) buildClone(w); else if (CLONES.has(w)) { CLONES.get(w).remove(); CLONES.delete(w); }
    });
    CLONES.forEach((c, w) => { if (!document.body.contains(w)) { c.remove(); CLONES.delete(w); } });
    stickHeads();
  }
  function stickHeads() {
    stickRaf = 0;
    const top = topH();
    CLONES.forEach((c, w) => {
      const r = w.getBoundingClientRect(); const h = w.querySelector(':scope > table.tbl > thead').offsetHeight;
      const on = r.top < top && r.bottom > top + h * 2;
      if (on) { c.style.left = r.left + 'px'; c.style.width = r.width + 'px'; c.style.paddingLeft = w.clientLeft + 'px'; c.style.top = (top - 1) + 'px'; }
      c.classList.toggle('on', on);
    });
  }
  const stickSoon = () => { if (!stickRaf) stickRaf = requestAnimationFrame(stickHeads); };
  const fitSoon = () => { if (!fitRaf) fitRaf = requestAnimationFrame(fitTables); };
  window.addEventListener('scroll', stickSoon, { passive: true });
  window.addEventListener('resize', fitSoon);
  const mainEl = document.querySelector('.main') || document.body;
  new MutationObserver(fitSoon).observe(mainEl, { childList: true, subtree: true });
  const dlg = document.getElementById('dlg');
  // ---------- gerak halus: pop-up dan lipatan (sama dengan beranda) ----------
  const MOTION_OFF = !!(window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches);
  let dlgAnim = null;
  function finishDlg() {
    if (dlgAnim) { const a = dlgAnim; dlgAnim = null; a.onfinish = null; a.cancel(); }
    dlg.classList.remove('closing');
    if (dlg.open) dlg.close();
  }
  function closeDlg() {
    if (!dlg.open || dlgAnim) return;
    if (MOTION_OFF || typeof dlg.animate !== 'function') { dlg.close(); return; }
    dlg.classList.add('closing');
    dlgAnim = dlg.animate({ opacity: [1, 0], transform: ['none', 'translateY(10px) scale(.98)'] }, { duration: 200, easing: 'cubic-bezier(.4,0,.2,1)', fill: 'forwards' });
    dlgAnim.onfinish = () => { const a = dlgAnim; dlgAnim = null; dlg.classList.remove('closing'); dlg.close(); if (a) a.cancel(); };
  }
  function animateDetails(d) {
    if (d.dataset.anim) return; d.dataset.anim = '1';
    const sum = d.querySelector(':scope > summary');
    const body = d.querySelector(':scope > :not(summary)');
    if (!sum || !body || MOTION_OFF || typeof d.animate !== 'function') return;
    let anim = null; let fade = null; let closing = false;
    const edge = () => d.offsetHeight - d.clientHeight; // garis tepi details
    function done(isOpen) {
      d.open = isOpen;
      d.classList.remove('closing');
      anim = null; closing = false;
      d.style.height = ''; d.style.overflow = '';
    }
    function run(from, to, isOpen) {
      if (anim) { anim.onfinish = null; anim.cancel(); }
      if (fade) fade.cancel();
      anim = d.animate({ height: [from + 'px', to + 'px'] }, { duration: isOpen ? 420 : 320, easing: isOpen ? 'cubic-bezier(.22,.8,.24,1)' : 'cubic-bezier(.4,0,.2,1)' });
      fade = body.animate(isOpen ? { opacity: [0, 1], transform: ['translateY(-6px)', 'none'] } : { opacity: [1, 0] },
        { duration: isOpen ? 360 : 220, delay: isOpen ? 60 : 0, easing: 'ease-out', fill: 'both' });
      anim.onfinish = () => { done(isOpen); if (fade) { fade.cancel(); fade = null; } };
    }
    sum.addEventListener('click', (e) => {
      e.preventDefault();
      d.style.overflow = 'hidden';
      if (closing || !d.open) {
        // buka: kunci tinggi sekarang, tampilkan isi, lalu tumbuh ke tinggi penuh
        const from = d.offsetHeight;
        d.style.height = from + 'px';
        d.open = true; d.classList.remove('closing');
        closing = false;
        requestAnimationFrame(() => run(from, sum.offsetHeight + body.offsetHeight + edge(), true));
      } else {
        closing = true;
        d.classList.add('closing');
        run(d.offsetHeight, sum.offsetHeight + edge(), false);
      }
    });
  }
  document.addEventListener('click', (e) => {
    const sm = e.target.closest && e.target.closest('details > summary');
    if (sm && !sm.parentElement.dataset.anim) animateDetails(sm.parentElement);
  }, true);
  function dialog({ title, body, ok = 'Simpan', okClass = 'btn-primary', cancel = 'Batal', onOk, wide }) {
    finishDlg();
    dlg.style.maxWidth = wide ? 'min(900px, calc(100% - 24px))' : '';
    dlg.innerHTML = `<form method="dialog" novalidate><div class="dlg-head"><h2 style="margin:0;font-size:1.15rem">${esc(title)}</h2></div>
      <div class="dlg-body">${body}<div data-err></div></div>
      <div class="dlg-foot">${cancel ? `<button type="button" class="btn btn-ghost" data-x>${esc(cancel)}</button>` : ''}${ok ? `<button type="submit" class="btn ${okClass}" data-ok>${esc(ok)}</button>` : ''}</div></form>`;
    dlg.showModal();
    return new Promise((resolve) => {
      const x = dlg.querySelector('[data-x]');
      if (x) x.onclick = () => { closeDlg(); resolve(null); };
      dlg.onclose = () => resolve(null);
      dlg.querySelector('form').onsubmit = async (e) => {
        e.preventDefault();
        const btn = dlg.querySelector('[data-ok]'); if (btn) btn.disabled = true;
        dlg.querySelector('[data-err]').innerHTML = '';
        try {
          const r = onOk ? await onOk(dlg) : true;
          if (r === false) { if (btn) btn.disabled = false; return; }
          dlg.onclose = null; closeDlg(); resolve(r);
        } catch (err) {
          dlg.querySelector('[data-err]').innerHTML = `<p class="note bad" style="margin-top:12px">${esc(err.message)}</p>`;
          if (btn) btn.disabled = false;
        }
      };
    });
  }
  function askReason(title, label, opts) {
    opts = opts || {};
    return dialog({ title, ok: opts.ok || 'Lanjut', okClass: opts.okClass || 'btn-primary',
      body: `${opts.intro ? `<p>${opts.intro}</p>` : ''}<label class="f" for="rsn">${esc(label)}</label><textarea id="rsn" ${opts.required === false ? '' : 'required'}>${esc(opts.value || '')}</textarea>`,
      onOk: (d) => {
        const v = d.querySelector('#rsn').value.trim();
        if (opts.required !== false && v.length < (opts.min || 3)) throw new Error('Tulis alasan yang jelas.');
        return v || '';
      } });
  }
  async function signed(bucket, path) {
    const { data, error } = await JO.sb.storage.from(bucket).createSignedUrl(path, 900);
    if (error) throw new Error('Berkas tidak bisa dibuka: ' + error.message);
    return data.signedUrl;
  }
  async function preview(bucket, path, title) {
    let url;
    try { url = await signed(bucket, path); } catch (e) { return JO.toast(e.message, 'bad'); }
    const pdf = /\.pdf$/i.test(path);
    dialog({ title, ok: null, cancel: 'Tutup', wide: true,
      body: `<div class="doc-prev">${pdf ? `<iframe src="${esc(url)}" title="${esc(title)}"></iframe>` : `<a href="${esc(url)}" target="_blank" rel="noopener"><img src="${esc(url)}" alt="${esc(title)}"></a>`}</div>
        <p class="small" style="margin-top:8px"><a href="${esc(url)}" target="_blank" rel="noopener">Buka di tab baru</a> (tautan berlaku 15 menit)</p>` });
  }
  function exportXlsx(filename, rows, cols) {
    const data = rows.map((r) => Object.fromEntries(cols.map(([k, label, fn]) => [label, fn ? fn(r) : (r[k] == null ? '' : r[k])])));
    const ws = XLSX.utils.json_to_sheet(data);
    ws['!cols'] = cols.map(([, label]) => ({ wch: Math.max(10, Math.min(40, label.length + 4)) }));
    const wb = XLSX.utils.book_new(); XLSX.utils.book_append_sheet(wb, ws, 'Data');
    XLSX.writeFile(wb, filename);
  }
  const discSelect = (id, val, allLabel) => `<div class="field"><label class="f" for="${id}">Disiplin</label><select id="${id}">
    ${ME.discipline ? '' : `<option value="">${esc(allLabel || 'Semua disiplin')}</option>`}
    ${myDiscs().map((d) => `<option value="${d}" ${val === d ? 'selected' : ''}>${DN[d]}</option>`).join('')}</select></div>`;
  function catSelect(id, disc, val, filterFn) {
    const list = CATS.categories.filter((c) => (!disc || c.discipline === disc) && (!filterFn || filterFn(c)));
    return `<div class="field" style="min-width:260px;flex:1"><label class="f" for="${id}">Kategori</label><select id="${id}"><option value="">Pilih kategori…</option>
      ${list.map((c) => `<option value="${c.id}" ${Number(val) === c.id ? 'selected' : ''}>${esc(c.name_id)} (${c.paid}/${c.registered})</option>`).join('')}</select></div>`;
  }
  async function refreshCats() { CATS = await api('console_categories', { p_discipline: null }); }
  function loading(v) { v.innerHTML = '<div class="empty"><span class="spinner"></span></div>'; }
  function fail(v, e) { v.innerHTML = `<p class="note bad">${esc(e.message)}</p>`; }
  function parseScore(s) { const v = String(s).trim().replace(',', '.'); if (v === '') return null; const n = Number(v); return Number.isFinite(n) ? n : NaN; }

  // ---------------- masuk ----------------
  function showLogin(msg) {
    if (JURI) return showJuriLogin(msg);
    root.innerHTML = `<div class="login">
      <section class="lg-hero" aria-hidden="false">
        <img class="lg-star s1" src="../assets/img/deco/star-red.webp" alt="" width="420" height="420">
        <img class="lg-star s2" src="../assets/img/deco/star-white.webp" alt="" width="420" height="420">
        <img class="lg-star s3" src="../assets/img/deco/star-gold.webp" alt="" width="420" height="420">
        <div class="lg-brand"><img src="../assets/img/brand/jabar-open-white.webp" alt="Jabar Open 2026" width="600" height="409"><span class="lg-div"></span><img class="gi" src="../assets/img/brand/gi-jabar-white.webp" alt="Gimnastik Indonesia Jawa Barat" width="700" height="335"></div>
        <div class="lg-text">
          <p class="lg-eyebrow">Khusus panitia &amp; juri</p>
          <h1 class="lg-title">Konsol <em>Panitia</em></h1>
          <p class="lg-sub"><span>Jabar Open 2026 · Gymnasium Arcamanik</span><span class="lg-date">12–20 Desember 2026</span></p>
        </div>
        <div class="lg-stage">
          <img class="lg-athletes" src="../assets/img/hero/athletes.webp" srcset="../assets/img/hero/athletes-800.webp 800w, ../assets/img/hero/athletes.webp 1570w" sizes="(max-width:900px) 110vw, 50vw" alt="" width="1570" height="1290">
          <img class="lg-strip" src="../assets/img/hero/strip.webp" srcset="../assets/img/hero/strip-1280.webp 1280w, ../assets/img/hero/strip.webp 2560w" sizes="(max-width:900px) 160vw, 60vw" alt="" width="2560" height="455">
        </div>
      </section>
      <section class="lg-panel"><div class="card">
      <span class="lg-badge">Konsol, bukan halaman publik</span>
      <h2 style="font-size:1.45rem;margin:14px 0 6px">Masuk</h2>
      <p class="muted">Masukkan kode akses pribadi dari koordinator. Satu kode untuk satu orang; setiap tindakan tercatat atas nama pemegang kode.</p>
      ${msg ? `<p class="note warn">${esc(msg)}</p>` : ''}
      <form id="lf" novalidate><label class="f" for="code">Kode akses</label>
        <input id="code" class="codein" type="text" autocomplete="off" autocapitalize="characters" spellcheck="false" placeholder="JO-XXXX-XXXX" required>
        <button class="btn btn-primary" style="width:100%;margin-top:12px" type="submit">Masuk</button></form>
      <div id="lmsg" style="margin-top:12px"></div>
      <p class="tiny muted" style="margin-top:18px">Kode hilang atau bocor? Minta superadmin menonaktifkan dan membuat kode baru.</p></div>
      <a class="lg-public" href="../index.html">Ke situs publik Jabar Open 2026</a></section></div>`;
    const f = root.querySelector('#lf');
    f.querySelector('#code').focus();
    f.onsubmit = async (e) => {
      e.preventDefault();
      const code = f.querySelector('#code').value.trim();
      if (!code) return;
      const btn = f.querySelector('button'); btn.disabled = true; btn.textContent = 'Memeriksa…';
      try {
        await JO.ensureSession();
        const r = await rpc('console_login', { p_code: code });
        if (!r.ok) { root.querySelector('#lmsg').innerHTML = `<p class="note bad">${esc(r.message)}</p>`; return; }
        ME = r.staff; await startApp();
      } catch (err) { root.querySelector('#lmsg').innerHTML = `<p class="note bad">${esc(err.message)}</p>`; }
      finally { btn.disabled = false; btn.textContent = 'Masuk'; }
    };
  }

  // Masuk konsol juri: tiga kotak disiplin dalam satu halaman
  function showJuriLogin(msg) {
    let grp = (localStorage && (() => { try { return localStorage.getItem('jo_juri_group'); } catch (e) { return null; } })()) || 'ART';
    if (!GROUPS[grp]) grp = 'ART';
    root.innerHTML = `<div class="login jlogin">
      <section class="lg-hero" aria-hidden="false">
        <img class="lg-star s1" src="../assets/img/deco/star-red.webp" alt="" width="420" height="420">
        <img class="lg-star s2" src="../assets/img/deco/star-white.webp" alt="" width="420" height="420">
        <img class="lg-star s3" src="../assets/img/deco/star-gold.webp" alt="" width="420" height="420">
        <div class="lg-brand"><img src="../assets/img/brand/jabar-open-white.webp" alt="Jabar Open 2026" width="600" height="409"><span class="lg-div"></span><img class="gi" src="../assets/img/brand/gi-jabar-white.webp" alt="Gimnastik Indonesia Jawa Barat" width="700" height="335"></div>
        <div class="lg-text">
          <p class="lg-eyebrow">Asisten juri · Verifikator nilai · TD</p>
          <h1 class="lg-title">Konsol <em>Juri</em></h1>
          <p class="lg-sub"><span>Jabar Open 2026 · Gymnasium Arcamanik</span><span class="lg-date">12–20 Desember 2026</span></p>
        </div>
        <div class="lg-stage">
          <img class="lg-athletes" src="../assets/img/hero/athletes.webp" srcset="../assets/img/hero/athletes-800.webp 800w, ../assets/img/hero/athletes.webp 1570w" sizes="(max-width:900px) 110vw, 50vw" alt="" width="1570" height="1290">
          <img class="lg-strip" src="../assets/img/hero/strip.webp" srcset="../assets/img/hero/strip-1280.webp 1280w, ../assets/img/hero/strip.webp 2560w" sizes="(max-width:900px) 160vw, 60vw" alt="" width="2560" height="455">
        </div>
      </section>
      <section class="lg-panel"><div class="card">
      <span class="lg-badge">Penilaian & hasil</span>
      <h2 style="font-size:1.45rem;margin:14px 0 10px">Masuk</h2>
      <div class="jgrp" role="tablist">${Object.entries(GROUPS).map(([k, g]) => `<button type="button" role="tab" data-g="${k}" aria-selected="${k === grp}">${esc(g.name)}</button>`).join('')}</div>
      ${msg ? `<p class="note warn">${esc(msg)}</p>` : ''}
      <form id="lf" novalidate><label class="f" for="code">Kode akses <span id="gname">${esc(GROUPS[grp].name)}</span></label>
        <input id="code" class="codein" type="text" autocomplete="off" autocapitalize="characters" spellcheck="false" placeholder="JO-XXXX-XXXX" required>
        <button class="btn btn-primary" style="width:100%;margin-top:12px" type="submit">Masuk konsol ${esc(GROUPS[grp].name)}</button></form>
      <div id="lmsg" style="margin-top:12px"></div>
      <p class="tiny muted" style="margin-top:18px">Kode dibuat owner atau superadmin di konsol panitia. Di luar jam sesi, nilai yang diisi hanya latihan: tidak masuk hasil dan terhapus otomatis.</p></div></section></div>`;
    const f = root.querySelector('#lf');
    root.querySelectorAll('[data-g]').forEach((b) => b.onclick = () => {
      grp = b.dataset.g; try { localStorage.setItem('jo_juri_group', grp); } catch (e) {}
      root.querySelectorAll('[data-g]').forEach((x) => x.setAttribute('aria-selected', String(x === b)));
      root.querySelector('#gname').textContent = GROUPS[grp].name;
      f.querySelector('button').textContent = 'Masuk konsol ' + GROUPS[grp].name;
      f.querySelector('#code').focus();
    });
    f.querySelector('#code').focus();
    f.onsubmit = async (e) => {
      e.preventDefault();
      const code = f.querySelector('#code').value.trim();
      if (!code) return;
      const btn = f.querySelector('button'); const lbl = btn.textContent; btn.disabled = true; btn.textContent = 'Memeriksa…';
      try {
        await JO.ensureSession();
        const r = await rpc('console_juri_login', { p_code: code, p_group: grp });
        if (!r.ok) { root.querySelector('#lmsg').innerHTML = `<p class="note bad">${esc(r.message)}</p>`; return; }
        ME = await rpc('console_juri_me'); await startApp();
      } catch (err) { root.querySelector('#lmsg').innerHTML = `<p class="note bad">${esc(err.message)}</p>`; }
      finally { btn.disabled = false; btn.textContent = lbl; }
    };
  }

  // ---------------- kerangka ----------------
  // ikon garis sederhana (24x24)
  const IC = {
    camera: '<path d="M4 8h3l1.5-2.5h7L17 8h3v11H4z"/><circle cx="12" cy="13.5" r="3.5"/>',
    gantt: '<path d="M4 5h9M7 10h10M5 15h7M10 20h10"/>',
    org: '<rect x="9" y="3" width="6" height="5" rx="1"/><rect x="3" y="16" width="6" height="5" rx="1"/><rect x="15" y="16" width="6" height="5" rx="1"/><path d="M12 8v4M6 16v-4h12v4"/>',
    coins: '<ellipse cx="12" cy="6" rx="7" ry="3"/><path d="M5 6v6c0 1.7 3.1 3 7 3s7-1.3 7-3V6M5 12v6c0 1.7 3.1 3 7 3s7-1.3 7-3v-6"/>',
    shield: '<path d="M12 3l8 3v6c0 4.5-3.4 8-8 9-4.6-1-8-4.5-8-9V6z"/><path d="M12 8v5M12 16v.5"/>',
    chev: '<path d="M9 6l6 6-6 6"/>',
    home: '<path d="M3 11l9-8 9 8"/><path d="M5 10v10h14V10"/><path d="M10 20v-6h4v6"/>',
    inbox: '<rect x="3" y="4" width="18" height="16" rx="2"/><path d="M3 13h5l2 3h4l2-3h5"/>',
    users: '<circle cx="9" cy="8" r="3.5"/><path d="M2.5 20c.6-3.6 3.3-5.5 6.5-5.5s5.9 1.9 6.5 5.5"/><path d="M16 4.6a3.5 3.5 0 0 1 0 6.8M18.5 14.8c1.7.8 2.8 2.6 3 5.2"/>',
    music: '<path d="M9 18V5l11-2v13"/><circle cx="6" cy="18" r="3"/><circle cx="17" cy="16" r="3"/>',
    tag: '<path d="M3 12V4h8l10 10-8 8z"/><circle cx="7.5" cy="8.5" r="1.5"/>',
    list: '<path d="M9 6h12M9 12h12M9 18h12"/><path d="M4 5h1v3M4 11.5c1-1 2-.5 2 .3 0 .9-2 1.6-2 2.7h2M4 17h2l-1 1.5c1 0 1.2 1.6 0 1.7-.6 0-1-.3-1-.6"/>',
    pen: '<path d="M4 20h4L19 9l-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>',
    trophy: '<path d="M8 4h8v5a4 4 0 0 1-8 0z"/><path d="M8 6H4v1a4 4 0 0 0 4 4M16 6h4v1a4 4 0 0 1-4 4"/><path d="M12 13v4M8 21h8M9 21v-1.5c0-1 1.3-2.5 3-2.5s3 1.5 3 2.5V21"/>',
    wallet: '<rect x="3" y="6" width="18" height="14" rx="2"/><path d="M3 10h18M16 15h2"/><path d="M6 6V5a2 2 0 0 1 2-2h9"/>',
    flag: '<path d="M5 21V4M5 4h11l-2 4 2 4H5"/>',
    key: '<circle cx="8" cy="15" r="4"/><path d="M11 12l9-9M17 6l3 3M15 8l2 2"/>',
    gear: '<circle cx="12" cy="12" r="3"/><path d="M19.4 15a1.6 1.6 0 0 0 .3 1.8l.1.1a2 2 0 1 1-2.8 2.8l-.1-.1a1.6 1.6 0 0 0-1.8-.3 1.6 1.6 0 0 0-1 1.5V21a2 2 0 1 1-4 0v-.1a1.6 1.6 0 0 0-1-1.5 1.6 1.6 0 0 0-1.8.3l-.1.1a2 2 0 1 1-2.8-2.8l.1-.1a1.6 1.6 0 0 0 .3-1.8 1.6 1.6 0 0 0-1.5-1H3a2 2 0 1 1 0-4h.1a1.6 1.6 0 0 0 1.5-1 1.6 1.6 0 0 0-.3-1.8l-.1-.1a2 2 0 1 1 2.8-2.8l.1.1a1.6 1.6 0 0 0 1.8.3H9a1.6 1.6 0 0 0 1-1.5V3a2 2 0 1 1 4 0v.1a1.6 1.6 0 0 0 1 1.5 1.6 1.6 0 0 0 1.8-.3l.1-.1a2 2 0 1 1 2.8 2.8l-.1.1a1.6 1.6 0 0 0-.3 1.8V9a1.6 1.6 0 0 0 1.5 1H21a2 2 0 1 1 0 4h-.1a1.6 1.6 0 0 0-1.5 1z"/>',
    log: '<path d="M14 3H6a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V9z"/><path d="M14 3v6h6M8 13h8M8 17h5"/>',
    out: '<path d="M15 4h4v16h-4M10 8l-4 4 4 4M6 12h11"/>',
    menu: '<path d="M4 7h16M4 12h16M4 17h16"/>',
    dots: '<circle cx="5" cy="12" r="1.6"/><circle cx="12" cy="12" r="1.6"/><circle cx="19" cy="12" r="1.6"/>',
    chat: '<path d="M4 5h16v11H9l-5 4z"/><path d="M8 9h8M8 12h5"/>',
    bug: '<path d="M12 3l9 16H3z"/><path d="M12 9v4M12 16v.5"/>',
    phone: '<path d="M5 3h4l2 5-2.5 1.5a11 11 0 0 0 6 6L16 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 5a2 2 0 0 1 2-2z"/>',
    whistle: '<circle cx="8" cy="14" r="5"/><path d="M12 11l9-4v5l-8 1"/><path d="M8 4v3M4.5 5.5l1.5 2"/>',
    help: '<circle cx="12" cy="12" r="9"/><path d="M9.6 9.3a2.5 2.5 0 0 1 4.8.9c0 1.7-2.4 2.2-2.4 3.8M12 17v.5"/>',
    tv: '<rect x="3" y="5" width="18" height="12" rx="2"/><path d="M8 21h8M12 17v4"/>',
    chart: '<path d="M4 20h16"/><path d="M7 16v-5M12 16V6M17 16v-8"/>',
    down: '<path d="M12 4v11"/><path d="m7 10 5 5 5-5"/><path d="M5 20h14"/>',
    check: '<path d="M4 12l5 5L20 6"/>', clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>', alert: '<path d="M12 3l10 18H2z"/><path d="M12 10v4M12 17.5v.5"/>',
  };
  const icon = (k) => `<svg viewBox="0 0 24 24" aria-hidden="true">${IC[k] || ''}</svg>`;

  // menu aksi baris: tombol utama opsional + "…" berisi aksi lain
  // items: [{ label, act, danger, sep }]; tombol berisi data-rm-act="<act>"
  function rowMenu(primary, items) {
    const list = items.filter(Boolean);
    return `<span class="rm">${primary || ''}${list.length ? `<button type="button" class="rm-btn" aria-label="Aksi lain" aria-haspopup="true">${icon('dots')}</button>
      <span class="rm-pop" role="menu">${list.map((x) => x.sep ? '<hr>' : `<button type="button" role="menuitem" class="${x.danger ? 'danger' : ''}" ${x.attr || ''}>${esc(x.label)}</button>`).join('')}</span>` : ''}</span>`;
  }
  document.addEventListener('click', (e) => {
    const b = e.target.closest('.rm-btn');
    document.querySelectorAll('.rm.open').forEach((m) => { if (!b || m !== b.parentElement) m.classList.remove('open'); });
    if (b) {
      const m = b.parentElement; m.classList.toggle('open'); e.stopPropagation();
      if (m.classList.contains('open')) {
        const pop = m.querySelector('.rm-pop'); const r = b.getBoundingClientRect();
        pop.style.position = 'fixed'; pop.style.right = 'auto';
        const w = Math.max(pop.offsetWidth, 170), h = pop.offsetHeight;
        pop.style.left = Math.max(8, Math.min(window.innerWidth - w - 8, r.right - w)) + 'px';
        pop.style.top = (r.bottom + 4 + h > window.innerHeight ? Math.max(8, r.top - h - 4) : r.bottom + 4) + 'px';
      }
    }
    else if (e.target.closest('.rm-pop button')) document.querySelectorAll('.rm.open').forEach((m) => m.classList.remove('open'));
  });
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape') document.querySelectorAll('.rm.open').forEach((m) => m.classList.remove('open')); });
  window.addEventListener('scroll', () => document.querySelectorAll('.rm.open').forEach((m) => m.classList.remove('open')), true);

  // ---------- jam tugas juri (WIB) ----------
  const BLN = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  const winDay = (d) => { const [y, m, dd] = String(d).split('-').map(Number); return `${dd} ${BLN[m - 1]} ${y}`; };
  const winLabel = (w) => (w ? `${winDay(w.date)}, ${String(w.from).replace(':', '.')}–${String(w.to).replace(':', '.')}` : '');
  const winRow = (w) => `<div class="win-row"><input type="date" data-wd value="${esc(w.date || '')}" min="2026-12-01" max="2026-12-31" aria-label="Tanggal">
      <input type="time" data-wf value="${esc(w.from || '07:00')}" step="900" aria-label="Mulai"><span class="muted">–</span><input type="time" data-wt value="${esc(w.to || '17:00')}" step="900" aria-label="Selesai">
      <button type="button" class="btn btn-ghost btn-sm" data-wdel aria-label="Hapus baris">Hapus</button></div>`;
  const winEditor = (list) => `<div class="field win-ed"><span class="f">Jam tugas (WIB)</span>
      <div class="f-hint" style="margin:0 0 8px">Tambahkan hari dan rentang jam bertugas. Di luar jam ini juri tetap bisa masuk dan melihat, tetapi tidak bisa mengisi nilai. Kosongkan bila juri boleh mengisi nilai kapan saja.</div>
      <div class="win-rows">${(list || []).map(winRow).join('')}</div>
      <button type="button" class="btn btn-ghost btn-sm" data-wadd>+ Tambah hari</button></div>`;
  const readWindows = (scope) => [...scope.querySelectorAll('.win-row')].map((r) => ({ date: r.querySelector('[data-wd]').value, from: r.querySelector('[data-wf]').value, to: r.querySelector('[data-wt]').value }))
    .filter((w) => w.date || w.from !== '07:00' || w.to !== '17:00');
  document.addEventListener('click', (e) => {
    const add = e.target.closest('[data-wadd]');
    if (add) {
      const box = add.closest('.win-ed').querySelector('.win-rows');
      const last = [...box.querySelectorAll('.win-row')].pop();
      let date = '2026-12-12', from = '07:00', to = '17:00';
      if (last) {
        const d = last.querySelector('[data-wd]').value;
        if (d) { const x = new Date(d + 'T00:00:00Z'); x.setUTCDate(x.getUTCDate() + 1); date = x.toISOString().slice(0, 10); }
        from = last.querySelector('[data-wf]').value || from; to = last.querySelector('[data-wt]').value || to;
      }
      box.insertAdjacentHTML('beforeend', winRow({ date, from, to }));
    }
    const del = e.target.closest('[data-wdel]');
    if (del) del.closest('.win-row').remove();
  });
  const winSummary = (s) => {
    if (s.role !== 'juri') return '';
    const ws = s.access_windows || [];
    if (!ws.length) return '<br>Jam tugas: kapan saja';
    const st = s.window || {};
    return `<br>Jam tugas: ${ws.map((w) => esc(winLabel(w))).join('; ')}<br><span class="pill ${st.open ? 'ok' : ''}">${st.open ? 'sedang bertugas' : 'di luar jam: hanya lihat'}</span>`;
  };

  // ---------------- modul terpisah (proyek, backup) ----------------
  // Dimuat hanya saat halamannya dibuka. Galat di modul hanya tampil di halaman itu;
  // pendaftaran, verifikasi, dan penilaian tidak ikut terganggu.
  const MOD_V = '1217e';
  function loadModule(name) {
    window.JO_MOD = window.JO_MOD || {};
    if (window.JO_MOD[name]) return Promise.resolve(window.JO_MOD[name]);
    return new Promise((res, rej) => {
      const s = document.createElement('script');
      s.src = `../assets/js/${name}.js?v=${MOD_V}`;
      s.onload = () => (window.JO_MOD[name] ? res(window.JO_MOD[name]) : rej(new Error('modul tidak terdaftar')));
      s.onerror = () => rej(new Error('berkas modul tidak bisa dimuat'));
      document.head.appendChild(s);
    });
  }
  const modCtx = () => ({ api, dialog, esc, fmtRp, dt, icon, ME, DN, ROLE, loading, fail, labelTables, rowMenu, signed, removeFiles,
    toast: JO.toast, root, version: MOD_V, CATS, myDiscs, num3, askReason, setPageTimer, hashParams, GROUPS, DGN, refreshCats });
  const modPage = (mod, fn) => async (v, rest) => {
    loading(v);
    try { const M = await loadModule(mod); await M[fn](v, modCtx(), rest); }
    catch (e) {
      if (e.hint === 'ERR_SESSION') throw e;
      v.innerHTML = `<p class="note bad">Halaman ini bermasalah: ${esc(e.message)}. Bagian konsol lain tetap berjalan normal.</p>`;
    }
  };
  const PAGES = [
    ['ringkasan', 'Ringkasan', () => isAdmin(), pageDashboard, 'home', 'Utama'],
    ['chat', 'Chat panitia', () => !isViewer(), pageChat, 'chat', 'Komunikasi'],
    ['laporan', 'Laporan masalah', () => !isViewer(), pageIssues, 'bug', 'Komunikasi'],
    ['kontak', 'Kontak', () => !isViewer(), pageContacts, 'phone', 'Komunikasi'],
    ['faq', 'FAQ situs', () => isAdmin(), pageFaq, 'help', 'Komunikasi'],
    ['pendaftaran', 'Pendaftaran', () => isAdmin(), pageSubmissions, 'inbox', 'Peserta'],
    ['massal', 'Massal & susulan', () => isAdmin(), pageBulk, 'list', 'Peserta'],
    ['buka-tutup', 'Buka/tutup & teks beranda', () => isSuper(), pageSiteControl, 'clock', 'Peserta'],
    ['atlet', 'Data atlet', () => isAdmin(), pageAthletes, 'users', 'Peserta'],
    ['musik', 'Musik Ritmik', () => isAdmin() && (!ME.discipline || ME.discipline === 'RG'), pageMusic, 'music', 'Peserta'],
    ['klub', 'Klub', () => isAdmin(), pageClubs, 'flag', 'Peserta'],
    ['laporan-pendaftaran', 'Laporan pendaftaran', () => isSuper(), modPage('laporan', 'page'), 'chart', 'Peserta'],
    ['data-final', 'Data final', () => isSuper(), modPage('datafinal', 'page'), 'down', 'Peserta'],
    ['kategori', 'Kategori', () => canSee(), pageCategories, 'tag', 'Pertandingan'],
    ['aturan', 'Aturan pendaftaran', () => canSee(), pageRules, 'check', 'Pertandingan'],
    ['juri', 'Pendaftaran juri', () => isAdmin(), pageJury, 'whistle', 'Pertandingan'],
    ['konsol-juri', 'Konsol juri ↗', () => isSuper() || isTD(), (v) => { location.href = '../juri/'; v.innerHTML = '<p class="empty">Membuka konsol juri…</p>'; }, 'pen', 'Pertandingan'],
    ['foto', 'Mode foto', () => isAdmin(), modPage('foto', 'page'), 'camera', 'Pertandingan'],
    ['mitra', 'Calon mitra', () => ME && ['owner', 'superadmin', 'bendahara'].includes(ME.role), pageLeads, 'users', 'Proyek'],
    ['gantt', 'Gantt', () => pmView(), modPage('proyek', 'gantt'), 'gantt', 'Proyek'],
    ['struktur', 'Struktur', () => pmOn() && isOwner(), modPage('proyek', 'struktur'), 'org', 'Proyek'],
    ['rab', 'RAB', () => pmFin(), modPage('proyek', 'rab'), 'coins', 'Proyek'],
    ['pendapatan', 'Pendapatan', () => pmFin(), modPage('proyek', 'pendapatan'), 'wallet', 'Proyek'],
    ['ledger', 'Ledger', () => isSuper(), pageLedger, 'wallet', 'Keuangan'],
    ['akses', 'Kode akses', () => isSuper(), pageAccess, 'key', 'Sistem'],
    ['pengaturan', 'Pengaturan', () => isSuper(), pageSettings, 'gear', 'Sistem'],
    ['log', 'Log', () => isSuper(), pageLog, 'log', 'Sistem'],
    ['backup', 'Backup darurat', () => isOwner(), modPage('backup', 'page'), 'shield', 'Sistem'],
  ];
  // Konsol juri: halaman pertandingan (start list, penilaian, verifikasi, hasil, layar live)
  const jmod = (fn) => modPage('konsol-juri', fn);
  const JPAGES = [
    ['musik', 'Musik', () => ME.group === 'RG' && (isOp() || isSuper() || ME.role === 'td'), modPage('operator-musik', 'page'), 'music', 'Musik'],
    ['nilai', 'Penilaian', () => isAsjur() || isSuper(), jmod('penilaian'), 'pen', 'Penilaian'],
    ['verifikasi', 'Verifikasi nilai', () => isVerif() || isSuper(), jmod('verifikasi'), 'check', 'Penilaian'],
    ['pantau', 'Pantau nilai', () => isTD(), jmod('pantau'), 'log', 'Penilaian'],
    // revisi 12 Des 2026: panel juri hanya owner (diatur dari luar konsol); start list simulasi & petugas dihapus;
    // konfirmasi hasil (final) digabung ke Hasil & medali
    ['panel', 'Panel juri', () => isOwner(), jmod('panel'), 'gear', 'Penilaian'],
    ['startlist', 'Start list', () => !isDummy() && (isSuper() || isTD()), async (v) => { const nb = document.createElement('div'); await pageStartlist(v); const h = v.querySelector('h1'); if (h) h.after(nb); else v.prepend(nb); jmod('clubnotes')(nb); }, 'list', 'Pertandingan'],
    ['serba-bisa', 'Serba bisa', () => !isOp(), jmod('serbabisa'), 'trophy', 'Pertandingan'],
    ['beregu', 'Beregu', () => !isOp(), jmod('beregu'), 'users', 'Pertandingan'],
    ['sim-startlist', 'Start list simulasi', () => isOwner() && !!ME.sim_enabled, jmod('simstart'), 'list', 'Pertandingan'],
    ['perolehan', 'Perolehan medali', () => !isOp(), jmod('medali'), 'trophy', 'Pertandingan'],
    ['hasil', 'Hasil & medali', () => !isDummy() && (isSuper() || ME.role === 'td' || isTD() || isVerif()), pageJuriResults, 'trophy', 'Pertandingan'],
    ['ritmik-live', 'Ritmik live score', () => ME.group === 'RG' && !!ME.rg_live, jmod('ritmiklive'), 'tv', 'Live'],   // pratinjau saja: owner + TD Ritmik
    ['layar', 'Layar live', () => !isOp() && ME.group !== 'RG', jmod('layar'), 'tv', 'Live'],
    ['log', 'Log', () => isSuper() && !isDummy(), jmod('log'), 'log', 'Admin'],
    ['tutorial', 'Judging Flow System - Tutorial', () => !isOp() && ME.group !== 'RG', jmod('tutorial'), 'help', 'Bantuan'],
  ];
  async function startApp() {
    if (!JURI && (ME.role === 'asjur' || ME.role === 'verifikator' || ME.role === 'operator')) { location.href = '../juri/'; return; }
    if (JURI) { const T = PAGES.length; PAGES.splice(0, T, ...JPAGES); }
    // konsol juri tidak memuat semua kategori saat dibuka (12 Des 2026: agar cepat); halaman yang perlu memuat sendiri
    if (isBendahara() || JURI) CATS = CATS || { disciplines: [], categories: [] }; else await refreshCats();
    let grp = '';
    const nav = PAGES.filter((p) => p[2]()).map(([k, l, , , ic, g]) => {
      const head = g !== grp ? `<div class="grp">${esc(g)}</div>` : ''; grp = g;
      return `${head}<a href="#/${k}" data-k="${k}">${icon(ic)}<span>${esc(l)}</span><em class="badge" data-badge="${k}" hidden></em></a>`;
    }).join('');
    const initials = ME.name.split(/\s+/).map((x) => x[0]).slice(0, 2).join('').toUpperCase();
    root.innerHTML = `<div class="shell"><aside class="side" id="side">
        <div class="brandbox"><img src="../assets/img/brand/jabar-open.webp" alt="" width="360" height="246"><div><small>${JURI ? 'Konsol juri' + (ME.group ? ' · ' + DGN[ME.group] : '') : 'Konsol panitia'}</small><b>Jabar Open 2026</b></div></div>
        <nav id="nav">${nav}</nav>
        <div class="foot">Setiap tindakan tercatat atas nama Anda</div>
      </aside>
      <div class="mainwrap">
        <header class="topline">
          <button type="button" class="btn btn-ghost btn-sm menu-tg" id="menu-tg" aria-label="Menu">${icon('menu')}</button>
          <img class="tl-logo" src="../assets/img/brand/jabar-open.webp" alt="Jabar Open 2026" width="360" height="246"><div class="ttl"><b>Gymnasium Arcamanik</b><small>12–20 Desember 2026</small></div>
          ${JURI && ME.role === 'owner' ? `<div class="seg jmode" role="radiogroup" aria-label="Mode konsol juri" title="Mode semua aktivitas konsol juri">${[['auto', 'Otomatis'], ['sim', 'Simulasi'], ['real', 'Resmi']].map(([k, l]) => `<label class="jm-${k}"><input type="radio" name="jm" value="${k}" ${((ME.jmode || {}).mode || 'auto') === k ? 'checked' : ''}>${l}</label>`).join('')}</div>` : ''}
          ${JURI && ME.sim_enabled ? `<button type="button" class="simtg${isDummy() ? ' on' : ''}" id="simtg" role="switch" aria-checked="${!!isDummy()}" ${ME.sim_fixed ? 'disabled title="Kode simulasi: selalu dalam mode simulasi"' : 'title="Nyalakan atau matikan mode simulasi (data dummy)"'}><i aria-hidden="true"></i><span>Mode simulasi</span><b>${isDummy() ? 'ON' : 'OFF'}</b></button>` : ''}
          ${JURI && canSwitch() ? `<div class="dsw" role="group" aria-label="Ganti disiplin">${Object.entries(GROUPS).map(([k, g]) => { const off = !ME.full && ME.groups_today && !ME.groups_today.includes(k) && ME.group !== k; return `<button type="button" data-sw="${k}" aria-pressed="${ME.group === k}" ${off ? 'disabled title="Tidak ada sesi hari ini"' : ''}>${esc(g.name)}</button>`; }).join('')}</div>` : ''}
          <div class="me"><button type="button" class="avatar" id="mebtn" title="Nomor WhatsApp saya">${esc(initials)}</button><span class="who"><b>${esc(ME.name)}</b><small>${ROLE[ME.role]}${JURI && ME.group ? ' · ' + DGN[ME.group] : ME.discipline ? ' ' + DN[ME.discipline] : ''}${isDummy() ? ' · DUMMY' : ''}</small></span>
            <button class="btn btn-ghost btn-sm" id="logout" type="button" title="Keluar">${icon('out')}<span>Keluar</span></button></div>
        </header>
        ${JURI && ME.jmode && ME.jmode.mode !== 'auto' ? `<div class="simbar jm-bar ${ME.jmode.mode}" role="status"><b>${ME.jmode.mode === 'sim' ? 'MODE SIMULASI' : 'MODE RESMI'}</b><span>${ME.jmode.mode === 'sim' ? 'Semua nilai di konsol juri adalah latihan: tidak masuk hasil, terhapus 10 menit setelah tidak ada aktivitas.' : 'Semua nilai di konsol juri resmi, di luar jam sesi sekalipun.'}${ME.jmode.until ? ` Kembali otomatis ${JO.fmtDateTime(ME.jmode.until)}.` : ''}</span></div>` : ''}
        ${JURI && isDummy() ? `<div class="simbar" role="status"><b>MODE SIMULASI</b><span>Atlet, nilai dan start list di sini data dummy, tidak masuk hasil resmi. Terhapus otomatis setelah 2 jam tanpa aktivitas.${ME.sim_fixed ? '' : ' Matikan lewat tombol "Mode simulasi" di atas.'}</span></div>` : ''}
        <main class="main" id="view"></main></div></div>`;
    const side = root.querySelector('#side');
    if (JURI && ME.music_flags) { const mb = root.querySelector('[data-badge="musik"]'); if (mb) { mb.hidden = false; mb.textContent = ME.music_flags > 99 ? '99+' : String(ME.music_flags); } }
    // tinggi logo di sidebar mengikuti tinggi baris atas agar garis bawahnya sejajar
    const top = root.querySelector('.topline');
    const syncTop = () => document.documentElement.style.setProperty('--topline-h', top.offsetHeight + 'px');
    syncTop(); if (window.ResizeObserver) new ResizeObserver(syncTop).observe(top);
    const closeSide = () => { side.classList.remove('open'); const sc = document.querySelector('.scrim'); if (sc) sc.remove(); };
    root.querySelector('#menu-tg').onclick = () => {
      side.classList.add('open');
      const sc = document.createElement('div'); sc.className = 'scrim'; sc.onclick = closeSide; document.body.appendChild(sc);
    };
    side.querySelectorAll('nav a').forEach((a) => a.addEventListener('click', closeSide));
    root.querySelector('#logout').onclick = async () => {
      if (JURI) {
        let wipe = false;
        if (isDummy() || isSuper()) {
          const r = await dialog({ title: 'Keluar dari konsol juri', ok: 'Keluar', okClass: 'btn-primary',
            body: `<label class="check"><input type="checkbox" id="wipe" ${isDummy() ? 'checked' : ''}><span>Hapus semua data simulasi (nilai dummy, start list simulasi, layar dummy) untuk semua pemegang kode dummy</span></label>
              <p class="small muted">Data simulasi juga terhapus otomatis setelah 2 jam tanpa aktivitas.</p>`,
            onOk: (d) => ({ wipe: d.querySelector('#wipe').checked }) });
          if (!r) return; wipe = r.wipe;
        }
        clearInterval(pageTimer); if (window.__joLive) { try { window.__joLive(); } catch (e) {} }
        try { await rpc('console_juri_logout', { p_wipe: wipe }); } catch (e) {}
        ME = null; location.hash = ''; showLogin(wipe ? 'Anda sudah keluar. Data simulasi dihapus.' : 'Anda sudah keluar.'); return;
      }
      clearInterval(window.__joUnread); clearInterval(pageTimer); try { await rpc('console_logout'); } catch (e) {} ME = null; location.hash = ''; showLogin('Anda sudah keluar.'); };
    root.querySelector('#mebtn').onclick = () => (JURI ? null : editMyPhone());
    root.querySelectorAll('input[name=jm]').forEach((r) => r.onchange = async () => {
      const m = r.value; const prev = (ME.jmode || {}).mode || 'auto';
      const txt = { auto: '<p>Konsol juri kembali mengikuti jam sesi: di luar jam sesi nilai = latihan, mulai 30 menit sebelum sesi nilai = resmi.</p>',
        sim: '<p>Semua aktivitas konsol juri (semua pemegang kode, termasuk Anda) menjadi <b>latihan</b>: tidak tampil di live, tidak masuk hasil, dan terhapus 10 menit setelah tidak ada aktivitas.</p><p class="small muted">Pengaman: kembali otomatis ke Otomatis 30 menit sebelum sesi berikutnya, agar nilai pertandingan tidak ikut terhapus.</p>',
        real: '<p>Semua nilai di konsol juri menjadi <b>resmi</b> dan langsung tampil di live, walau di luar jam sesi.</p><p class="small muted">Pengaman: kembali otomatis ke Otomatis pukul 00.00 WIB.</p>' }[m];
      const ok = await dialog({ title: { auto: 'Kembali ke mode otomatis?', sim: 'Nyalakan mode simulasi?', real: 'Paksa mode resmi?' }[m], ok: 'Ya, ganti mode', okClass: m === 'real' ? 'btn-bad' : 'btn-primary', body: txt });
      if (!ok) { const pr = root.querySelector(`input[name=jm][value=${prev}]`); if (pr) pr.checked = true; return; }
      try { ME.jmode = await rpc('console_j_mode_set', { p_mode: m }); JO.toast('Mode konsol juri: ' + { auto: 'Otomatis', sim: 'Simulasi', real: 'Resmi' }[m] + '.'); setTimeout(() => location.reload(), 300); }
      catch (e) { JO.toast(e.message, 'bad'); const pr = root.querySelector(`input[name=jm][value=${prev}]`); if (pr) pr.checked = true; }
    });
    const simtg = root.querySelector('#simtg');
    if (simtg && !ME.sim_fixed) simtg.onclick = async () => {
      const on = !isDummy();
      const liveNote = ME.sim_live_locked ? '<p class="small muted">Layar live publik tidak ikut berubah (terkunci sejak 12 Desember).</p>'
        : `<p class="small">Layar live publik juga ikut ${on ? 'menampilkan <b>data demo</b>' : 'kembali ke <b>data asli</b>'}.</p>`;
      const ok = await dialog({ title: on ? 'Nyalakan mode simulasi?' : 'Matikan mode simulasi?', ok: on ? 'Nyalakan' : 'Matikan', okClass: on ? 'btn-primary' : 'btn-ok',
        body: on ? `<p>Konsol Anda akan menampilkan atlet dan nilai <b>dummy</b> untuk latihan. Nilai yang diisi tidak masuk hasil resmi. Konsol orang lain tidak terpengaruh.</p>${liveNote}`
          : `<p>Konsol Anda kembali ke data <b>resmi</b>: nilai yang diisi setelah ini masuk hasil.</p>${liveNote}` });
      if (!ok) return;
      simtg.disabled = true;
      try { await rpc('console_juri_sim', { p_on: on }); JO.toast(on ? 'Mode simulasi menyala.' : 'Mode simulasi mati.'); setTimeout(() => location.reload(), 250); }
      catch (e) { JO.toast(e.message, 'bad'); simtg.disabled = false; }
    };
    root.querySelectorAll('[data-sw]').forEach((b) => b.onclick = async () => {
      if (b.dataset.sw === ME.group) return;
      root.querySelectorAll('[data-sw]').forEach((x) => { x.disabled = true; });
      try {
        ME = await rpc('console_juri_switch', { p_group: b.dataset.sw });
        try { localStorage.setItem('jo_juri_group', ME.group); } catch (e) {}
        clearInterval(pageTimer); await startApp();
        JO.toast('Konsol ' + DGN[ME.group]);
      } catch (e) { JO.toast(e.message, 'bad'); root.querySelectorAll('[data-sw]').forEach((x) => { x.disabled = false; }); }
    });
    window.onhashchange = route;
    if (!JURI) { pollUnread(); clearInterval(window.__joUnread); window.__joUnread = setInterval(pollUnread, 30000); }
    if (JURI && (!location.hash || location.hash === '#/' || location.hash === '#')) location.hash = isOp() ? '#/musik' : isAsjur() ? '#/nilai' : isVerif() ? '#/verifikasi' : ME.role === 'td' ? '#/pantau' : isTD() ? '#/pantau' : '#/nilai';
    else if (!location.hash || location.hash === '#/' || location.hash === '#') location.hash = isAdmin() ? '#/ringkasan' : isBendahara() ? (pmOn() ? '#/gantt' : '#/ringkasan') : isTD() ? '#/kategori' : '#/chat';
    else route();
  }
  function route() {
    if (!ME) return;
    const parts = location.hash.replace(/^#\/?/, '').split('?')[0].split('/');
    const page = PAGES.find((p) => p[0] === parts[0] && p[2]()) || PAGES.find((p) => p[2]());
    if (!page) { root.querySelector('#view').innerHTML = '<h1>Konsol</h1><p class="note info">Belum ada halaman untuk peran Anda saat ini. Modul proyek sedang dinonaktifkan owner.</p>'; return; }
    root.querySelectorAll('#nav a').forEach((a) => a.toggleAttribute('aria-current', a.dataset.k === page[0]));
    if (root.querySelector('#nav a[aria-current]')) root.querySelector('#nav a[aria-current]').setAttribute('aria-current', 'page');
    // 04/12/2026: wadah baru per navigasi, agar halaman sebelumnya yang selesai dimuat belakangan
    // tidak menimpa halaman yang sedang dibuka (mis. Ringkasan lambat lalu klik Pendaftaran).
    const old = root.querySelector('#view'); const v = old.cloneNode(false); old.replaceWith(v);
    clearInterval(pageTimer); pageTimer = null;
    loading(v);
    window.scrollTo(0, 0);
    Promise.resolve(page[3](v, parts.slice(1))).catch((e) => { if (e.hint !== 'ERR_SESSION') fail(v, e); });
  }

  // =====================================================================
  //  RINGKASAN
  // =====================================================================
  async function pageDashboard(v) {
    const d = await api('console_dashboard');
    const emailOk = d.email && d.email.last_poll && (Date.now() - new Date(d.email.last_poll).getTime() < 30 * 60 * 1000);
    const sum = (k) => d.by_discipline.reduce((a, x) => a + (Number(x[k]) || 0), 0);
    const A = await api('console_actions').catch(() => null);
    const CL = await api('console_club_stats').catch(() => null);
    // owner: pengingat backup darurat (merah bila lewat 7 hari; mulai 5 Des lewat 1 hari)
    let bk = '';
    if (isOwner()) {
      const L = await api('console_backup_last').catch(() => null);
      if (L) {
        const at = L.data && L.data.at ? new Date(L.data.at) : null;
        const days = at ? Math.floor((Date.now() - at.getTime()) / 86400000) : null;
        const limit = Date.now() >= new Date('2026-12-05T00:00:00+07:00').getTime() ? 1 : 7;
        const late = days === null || days >= limit;
        bk = `<a class="bk-line ${late ? 'late' : ''}" href="#/backup">${late ? '<span class="rdot" aria-hidden="true"></span>' : ''}
          <span><b>Backup terakhir: ${at ? (days === 0 ? 'hari ini' : days + ' hari lalu') : 'belum pernah'}</b>
          <small>${at ? dt(at) + ' · ' : ''}${limit === 1 ? 'mulai 5 Desember: backup setiap hari' : 'disarankan sekali seminggu sampai 4 Desember'}</small></span>${icon('chev')}</a>`;
      }
    }
    const one = (x) => (ME.discipline ? `&d=${ME.discipline}` : '') + x;
    const acts = A ? [
      [Number(A.to_verify), `Verifikasi pembayaran`, `${A.to_verify} pendaftaran, ${A.to_verify_athletes} atlet`, `#/pendaftaran?s=menunggu_verifikasi${one('')}`],
      [Number(A.docs_pending), 'Periksa dokumen atlet', `${A.docs_pending} atlet`, `#/pendaftaran?f=docs${one('')}`],
      [Number(A.priangan_pending), 'Cek syarat Priangan', `${A.priangan_pending} nomor Ritmik`, `#/pendaftaran?f=priangan${one('')}`],
      [Number(A.music_pending), 'Periksa tautan musik', `${A.music_pending} nomor Ritmik`, '#/musik'],
    ].filter((x) => x[0] > 0) : [];
    v.innerHTML = `<div style="display:flex;justify-content:space-between;align-items:center;gap:10px;flex-wrap:wrap"><h1 style="margin:0">Ringkasan</h1>${isSuper() ? '<span style="display:flex;gap:8px;flex-wrap:wrap"><a class="btn btn-primary btn-sm" href="#/data-final">Unduh data final (Excel + PDF)</a><a class="btn btn-ghost btn-sm" href="#/laporan-pendaftaran">Unduh laporan pendaftaran</a></span>' : ''}</div>
      <section class="todo ${acts.length ? 'has' : 'none'}" aria-live="polite">
        <h2>${acts.length ? '<span class="rdot" aria-hidden="true"></span>Perlu tindakan' : 'Tidak ada yang perlu ditindaklanjuti'}</h2>
        ${acts.length ? `<div class="todo-list">${acts.map((x) => `<a class="todo-item" href="${x[3]}"><span class="rdot" aria-hidden="true"></span><span><b>${esc(x[1])}</b><small>${esc(x[2])}</small></span><strong>${x[0]}</strong>${icon('chev')}</a>`).join('')}</div>`
          : '<p class="small muted" style="margin:0">Semua pembayaran dan dokumen yang masuk sudah diperiksa.</p>'}
      </section>
      ${bk}
      <div class="kpis">
        <div class="kpi"><div><small>Atlet terdaftar</small><b>${sum('athletes')}</b><small>dalam ${sum('submissions')} pendaftaran</small></div><i>${icon('users')}</i></div>
        <div class="kpi ok"><div><small>Atlet lunas</small><b>${sum('athletes_paid')}</b><small>atlet</small></div><i>${icon('check')}</i></div>
        <div class="kpi warn"><div><small>Pembayaran menunggu verifikasi</small><b>${sum('to_verify')}</b><small>pendaftaran${A ? `, ${A.to_verify_athletes} atlet` : ''}</small></div><i>${icon('clock')}</i></div>
        <div class="kpi bad"><div><small>Dokumen belum diperiksa</small><b>${sum('docs_pending')}</b><small>atlet</small></div><i>${icon('alert')}</i></div>
      </div>
      <div class="stats">${d.by_discipline.map((x) => `<div class="stat">
        <h3>${esc(x.name)} <a class="small" href="#/pendaftaran?d=${x.code}">Lihat</a></h3>
        <div class="big">${x.athletes}</div><div class="small muted">atlet terdaftar dalam ${x.submissions} pendaftaran, ${x.athletes_paid} atlet lunas</div>
        <ul>
          <li><a href="#/pendaftaran?d=${x.code}&s=menunggu_verifikasi">Pendaftaran menunggu verifikasi</a><strong>${x.to_verify}</strong></li>
          <li><a href="#/pendaftaran?d=${x.code}&s=menunggu_pembayaran">Pendaftaran belum bayar / perlu perbaikan</a><strong>${x.unpaid}</strong></li>
          <li><a href="#/pendaftaran?d=${x.code}&f=docs">Atlet: dokumen belum diperiksa</a><strong>${x.docs_pending}</strong></li>
          ${x.code === 'RG' ? `<li><a href="#/pendaftaran?d=${x.code}&f=priangan">Priangan: cek syarat Jawa Barat</a><strong>${x.priangan_pending}</strong></li>` : ''}
          ${x.code === 'MAG' || x.code === 'WAG' ? `<li><a href="#/pendaftaran?d=${x.code}&f=beregu">Tim beregu (lunas / terdaftar)</a><strong>${x.teams_paid || 0} / ${x.teams || 0}</strong></li>` : ''}
          ${x.code === 'RG' ? `<li><a href="#/musik">Musik perlu diperiksa</a><strong>${x.music_pending || 0}</strong></li>` : ''}
        </ul></div>`).join('')}
        ${d.money ? `<div class="stat"><h3>Keuangan <a class="small" href="#/ledger">Ledger</a></h3>
          <div class="big">${fmtRp(d.money.paid)}</div><div class="small muted">sudah lunas</div>
          <ul><li><span>Total tagihan</span><strong>${fmtRp(d.money.expected)}</strong></li>
          <li><span>Belum lunas</span><strong>${fmtRp(d.money.outstanding)}</strong></li>
          <li><span>Mutasi belum cocok</span><strong>${d.money.mutations_unmatched}</strong></li></ul></div>` : ''}
        ${d.email ? `<div class="stat"><h3>Email otomatis <a class="small" href="#/pengaturan">Atur</a></h3>
          <div class="big" style="font-size:1.2rem;color:${emailOk ? 'var(--ok)' : 'var(--bad)'}">${emailOk ? 'Berjalan' : 'Belum aktif / berhenti'}</div>
          <div class="small muted">${d.email.last_poll ? 'Terakhir aktif ' + dt(d.email.last_poll) : 'Pengirim email belum pernah terhubung'}</div>
          <ul><li><span>Antre</span><strong>${d.email.pending}</strong></li><li><span>Terkirim</span><strong>${d.email.sent}</strong></li><li><span>Gagal</span><strong>${d.email.error}</strong></li></ul></div>` : ''}
      </div>
      ${CL && CL.length ? clubChart(CL, d.by_discipline) : ''}
      ${d.low_categories.length ? `<section class="card" style="margin-top:16px"><h2>Kategori dengan peserta kurang dari 3</h2>
        <p class="small muted">Kategori artistik dengan kurang dari 3 peserta digabung. Pindahkan peserta dari detail pendaftaran.</p>
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Kategori</th><th class="r">Terdaftar</th><th class="r">Lunas</th></tr></thead><tbody>
        ${d.low_categories.map((c) => `<tr><td>${esc(c.name)}</td><td class="r">${c.registered}</td><td class="r">${c.paid}</td></tr>`).join('')}</tbody></table></div></section>` : ''}
      <section class="card" style="margin-top:16px"><h2>Pendaftaran terbaru</h2>
        ${d.recent.length ? `<div class="tbl-wrap"><table class="tbl"><tbody>${d.recent.map((r) => `<tr class="click" data-id="${r.id}">
          <td><div class="stk"><span class="stk-k">${esc(r.code)}</span><span class="stk-m">${dt(r.created_at)}</span></div></td>
          <td>${esc(r.club || r.contact_name)}<br><span class="tiny muted">${r.n_athletes} atlet</span></td>
          <td class="r num">${fmtRp(r.total_amount)}</td><td>${pill(r.status)}</td></tr>`).join('')}</tbody></table></div>` : '<p class="empty">Belum ada pendaftaran.</p>'}</section>`;
    v.querySelectorAll('tr[data-id]').forEach((tr) => tr.onclick = () => { location.hash = '#/pendaftaran/' + tr.dataset.id; });
    const cc = v.querySelector('#cl-card');
    if (cc) {
      const more = cc.querySelector('#cl-more');
      if (more) more.onclick = () => { const all = cc.classList.toggle('all'); more.textContent = all ? 'Tampilkan 12 teratas' : more.dataset.l; };
      cc.querySelectorAll('[data-club]:not([data-club=""])').forEach((el) => el.onclick = () => { location.hash = '#/pendaftaran?q=' + encodeURIComponent(el.dataset.club); });
      const tt = cc.querySelector('#cl-tt'); let cur = -1;
      const place = (e) => {
        const b = cc.getBoundingClientRect(); const w = tt.offsetWidth, h = tt.offsetHeight;
        let x = e.clientX - b.left + 14, y = e.clientY - b.top + 14;
        if (x + w > b.width - 8) x = e.clientX - b.left - w - 14;
        if (e.clientY + 14 + h > window.innerHeight - 8) y = e.clientY - b.top - h - 14;
        tt.style.left = Math.max(8, x) + 'px'; tt.style.top = y + 'px';
      };
      cc.querySelectorAll('.cl-row').forEach((el) => {
        el.addEventListener('pointermove', (e) => {
          const i = Number(el.dataset.i);
          if (i !== cur) { cur = i; tt.innerHTML = clubTip(CL_DATA.rows[i]); tt.hidden = false; }
          place(e);
        });
        el.addEventListener('pointerleave', () => { cur = -1; tt.hidden = true; });
      });
    }
  }

  // =====================================================================
  //  BUKA/TUTUP PENDAFTARAN & TEKS BERJALAN BERANDA (owner & superadmin)
  // =====================================================================
  const wibIn = (iso) => { if (!iso) return ''; const d = new Date(iso); if (isNaN(d)) return ''; const w = new Date(d.getTime() + 7 * 3600000); return w.toISOString().slice(0, 16); };
  const wibOut = (v) => (v ? v + ':00+07:00' : '');
  const wibTxt = (iso) => { if (!iso) return ''; const d = new Date(iso); return d.toLocaleString('id-ID', { timeZone: 'Asia/Jakarta', weekday: 'long', day: 'numeric', month: 'long', year: 'numeric', hour: '2-digit', minute: '2-digit' }) + ' WIB'; };
  async function pageSiteControl(v) {
    let C = await api('console_reg_control');
    const save = async (patch, msg) => {
      try { C = await api('console_reg_control_save', { p: patch }); JO.toast(msg); draw(); }
      catch (e) { JO.toast(e.message, 'bad'); }
    };
    function draw() {
      const now = Date.now();
      const future = (x) => x && new Date(x).getTime() > now;
      const T = C.ticker || {};
      const why = C.past_deadline ? `Batas pendaftaran (${wibTxt(C.deadline)}) sudah lewat. Ubah batasnya di Pengaturan untuk membuka lagi.`
        : C.open ? 'Formulir perorangan, langkah beregu, dan pengiriman batch pendaftaran massal menerima pendaftaran baru.'
        : 'Pendaftaran baru ditolak. Pembayaran, unggah bukti transfer, halaman status, dan tautan musik tetap berjalan.';
      v.innerHTML = `<h1>Buka/tutup & teks beranda</h1>
        <section class="card sc-card">
          <h2>Pendaftaran</h2>
          <div class="sc-state ${C.open ? 'on' : 'off'}"><span class="sc-dot" aria-hidden="true"></span>
            <div><b>${C.open ? 'Sedang dibuka' : 'Sedang ditutup'}</b><small>${esc(why)}</small>
            ${C.manual_at ? `<small class="muted">Sakelar terakhir diubah ${dt(C.manual_at)}${C.manual_by ? ' oleh ' + esc(C.manual_by) : ''}.</small>` : ''}</div>
            ${C.past_deadline ? '' : `<button class="btn ${C.open ? 'btn-bad' : 'btn-dark'}" id="sc-toggle">${C.open ? 'Tutup pendaftaran sekarang' : 'Buka pendaftaran sekarang'}</button>`}
          </div>
          <h3 class="sc-h">Jadwal otomatis (WIB)</h3>
          <p class="small muted">Kosongkan bila tidak perlu. Jadwal yang lebih akhir menang; tombol di atas selalu bisa menimpa jadwal yang sudah lewat.</p>
          <div class="sc-grid">
            <div class="field"><label class="f" for="sc-close">Tutup otomatis pada</label>
              <input type="datetime-local" id="sc-close" value="${future(C.close_at) ? wibIn(C.close_at) : ''}">
              <small class="muted">${future(C.close_at) ? esc(wibTxt(C.close_at)) : C.close_at ? 'Terakhir berlaku ' + esc(wibTxt(C.close_at)) : 'Belum dijadwalkan'}</small></div>
            <div class="field"><label class="f" for="sc-open">Buka kembali pada</label>
              <input type="datetime-local" id="sc-open" value="${future(C.reopen_at) ? wibIn(C.reopen_at) : ''}">
              <small class="muted">${future(C.reopen_at) ? esc(wibTxt(C.reopen_at)) : C.reopen_at ? 'Terakhir berlaku ' + esc(wibTxt(C.reopen_at)) : 'Belum dijadwalkan'}</small></div>
          </div>
          <div class="acts-l"><button class="btn btn-dark btn-sm" id="sc-sched">Simpan jadwal</button>
            <button class="btn btn-ghost btn-sm" id="sc-clear">Hapus jadwal</button></div>
          <p class="small muted" style="margin-top:10px">Batas akhir pendaftaran tetap ${esc(wibTxt(C.deadline) || '-')}; setelah itu pendaftaran tertutup walau sakelar dibuka.</p>
        </section>
        <section class="card sc-card" style="margin-top:16px">
          <h2>Teks berjalan di beranda</h2>
          <p class="small muted">Tampil sebagai pita bergerak di atas halaman utama gimnastikjabaropen2026.com. Berhenti saat disentuh atau disorot.</p>
          <div class="field"><label class="f" for="tk-text">Teks <span class="muted small" id="tk-n"></span></label>
            <textarea id="tk-text" rows="3" maxlength="300" placeholder="Mis. Pendaftaran ditutup 30 November 2026 pukul 23.59 WIB. Pembayaran tetap bisa diunggah.">${esc(T.text || '')}</textarea></div>
          <div class="field"><label class="f" for="tk-link">Tautan (opsional)</label>
            <input id="tk-link" type="text" value="${esc(T.link || '')}" placeholder="daftar.html atau https://...">
            <small class="muted">Bila diisi, teks bisa diklik.</small></div>
          <div class="tk-prev" aria-hidden="true"><div class="tk-run"><span id="tk-pv"></span></div></div>
          <div class="acts-l">
            <button class="btn btn-dark btn-sm" id="tk-on">${T.enabled ? 'Simpan & tetap tayang' : 'Tayangkan'}</button>
            ${T.enabled ? '<button class="btn btn-ghost btn-sm" id="tk-off">Hentikan tayangan</button>' : ''}
            <span class="small ${T.enabled ? 'ok-t' : 'muted'}">${T.enabled ? 'Sedang tayang' : 'Tidak tayang'}${C.ticker_at ? ' · diubah ' + dt(C.ticker_at) + (C.ticker_by ? ' oleh ' + esc(C.ticker_by) : '') : ''}</span>
          </div>
        </section>`;
      const tg = v.querySelector('#sc-toggle');
      if (tg) tg.onclick = async () => {
        const to = !C.open;
        if (!(await dialog({ title: to ? 'Buka pendaftaran sekarang?' : 'Tutup pendaftaran sekarang?', ok: to ? 'Buka' : 'Tutup', okClass: to ? 'btn-dark' : 'btn-bad',
          body: to ? '<p>Formulir dan pendaftaran massal langsung menerima pendaftaran baru.</p>' : '<p>Pendaftaran baru langsung ditolak. Transaksi yang sedang berjalan tetap bisa dibayar dan diunggah buktinya.</p>' }))) return;
        const patch = { open: to };
        if (C.close_at && !future(C.close_at)) patch.close_at = '';
        if (C.reopen_at && !future(C.reopen_at)) patch.reopen_at = '';
        save(patch, to ? 'Pendaftaran dibuka.' : 'Pendaftaran ditutup.');
      };
      v.querySelector('#sc-sched').onclick = () => {
        const c = v.querySelector('#sc-close').value, o = v.querySelector('#sc-open').value;
        save({ close_at: wibOut(c), reopen_at: wibOut(o) }, 'Jadwal disimpan.');
      };
      v.querySelector('#sc-clear').onclick = () => save({ close_at: '', reopen_at: '' }, 'Jadwal dihapus.');
      const tx = v.querySelector('#tk-text'), pv = v.querySelector('#tk-pv'), n = v.querySelector('#tk-n');
      const upd = () => { pv.textContent = tx.value.trim() || 'Pratinjau teks berjalan'; n.textContent = `${tx.value.length}/300`; };
      tx.oninput = upd; upd();
      const tk = (enabled) => ({ ticker: { enabled, text: tx.value, link: v.querySelector('#tk-link').value } });
      v.querySelector('#tk-on').onclick = () => save(tk(true), 'Teks berjalan tayang di beranda.');
      const off = v.querySelector('#tk-off'); if (off) off.onclick = () => save(tk(false), 'Teks berjalan dihentikan.');
    }
    draw();
  }

  // Grafik asal klub: batang mendatar per klub, dipecah per disiplin (warna tetap per disiplin).
  const CL_SLOT = { WAG: 1, MAG: 2, RG: 3, AER: 4 };
  let CL_DATA = null;
  const pct = (n, t) => { const v = t ? n / t * 100 : 0; return (v > 0 && v < 1 ? '<1' : v.toFixed(v < 10 && v % 1 ? 1 : 0).replace('.', ',')) + '%'; };
  function clubTip(r) {
    const { order, name, total } = CL_DATA; const t = Number(r.athletes) || 0;
    const bd = (c) => Number((r.by_discipline || {})[c]) || 0;
    return `<b class="cl-tt-h">${esc(r.club)}</b>${r.region ? `<span class="cl-tt-s">${esc(r.region)}</span>` : ''}
      <span class="cl-tt-s">${t} atlet · ${pct(t, total)} dari semua atlet · ${r.paid} lunas</span>
      <table>${order.filter((c) => bd(c)).map((c) => `<tr><td><i class="s${CL_SLOT[c]}"></i>${esc(name[c])}</td><td class="r">${bd(c)}</td><td class="r">${pct(bd(c), t)}</td></tr>`).join('')}</table>`;
  }
  function clubChart(rows, discs) {
    const order = discs.map((x) => x.code).filter((c) => CL_SLOT[c]);
    const name = Object.fromEntries(discs.map((x) => [x.code, x.name]));
    const max = Math.max(...rows.map((r) => Number(r.athletes) || 0), 1);
    const total = rows.reduce((a, r) => a + (Number(r.athletes) || 0), 0);
    const paid = rows.reduce((a, r) => a + (Number(r.paid) || 0), 0);
    const TOP = 12;
    const bd = (r, c) => Number((r.by_discipline || {})[c]) || 0;
    const tip = (r) => `${r.club}${r.region ? ' (' + r.region + ')' : ''}: ${r.athletes} atlet, ${r.paid} lunas · ` + order.filter((c) => bd(r, c)).map((c) => `${name[c]} ${bd(r, c)}`).join(', ');
    CL_DATA = { rows, order, name, total };
    const row = (r, i) => `<div class="cl-row ${i >= TOP ? 'extra' : ''}" data-i="${i}" data-club="${esc(r.club_id ? r.club : '')}" aria-label="${esc(tip(r))}" role="listitem">
        <span class="cl-name">${esc(r.club)}</span>
        <span class="cl-track"><span class="cl-bar" style="width:${(Number(r.athletes) / max * 100).toFixed(2)}%">${order.filter((c) => bd(r, c)).map((c) => `<span class="cl-seg s${CL_SLOT[c]}" style="flex:${bd(r, c)} 1 0" aria-label="${esc(name[c])} ${bd(r, c)}"></span>`).join('')}</span></span>
        <span class="cl-val"><b>${r.athletes}</b><small>${Number(r.paid) === Number(r.athletes) ? 'lunas semua' : r.paid + ' lunas'}</small></span></div>`;
    return `<section class="card cl-card" id="cl-card" style="margin-top:16px">
      <h2>Asal klub</h2>
      <p class="small muted">${rows.length} klub, ${total} atlet terdaftar (${paid} lunas). Pendaftaran yang dibatalkan tidak dihitung. Klik klub untuk melihat pendaftarannya.</p>
      ${order.length > 1 ? `<div class="cl-legend">${order.map((c) => `<span><i class="s${CL_SLOT[c]}"></i>${esc(name[c])}</span>`).join('')}</div>` : ''}
      <div class="cl-chart" role="list">${rows.map(row).join('')}</div>
      <div class="cl-tt" id="cl-tt" role="tooltip" hidden></div>
      ${rows.length > TOP ? `<button class="btn btn-ghost btn-sm" id="cl-more" data-l="Tampilkan semua ${rows.length} klub">Tampilkan semua ${rows.length} klub</button>` : ''}
      <details class="cl-tbl"><summary class="small">Lihat sebagai tabel</summary>
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Klub</th>${order.map((c) => `<th class="r">${esc(name[c])}</th>`).join('')}<th class="r">Total</th><th class="r">Lunas</th></tr></thead><tbody>
        ${rows.map((r) => `<tr><td>${esc(r.club)}${r.region ? `<br><span class="tiny muted">${esc(r.region)}</span>` : ''}</td>${order.map((c) => `<td class="r num">${bd(r, c) || '–'}</td>`).join('')}<td class="r num"><b>${r.athletes}</b></td><td class="r num">${r.paid}</td></tr>`).join('')}
        </tbody></table></div></details>
    </section>`;
  }

  // =====================================================================
  //  PENDAFTARAN
  // =====================================================================
  const subFilter = { discipline: '', status: '', flag: '', q: '', category: '', sort: 'baru' };
  function hashParams() { const i = location.hash.indexOf('?'); return new URLSearchParams(i >= 0 ? location.hash.slice(i + 1) : ''); }
  // daftar atlet per pendaftaran: jumlah, lalu satu nama per baris; lebih dari 5 atlet: 3 tampil, sisanya dilipat
  function athList(r) {
    const names = (r.athlete_names || '').split(', ').filter(Boolean);
    if (!names.length) return '<span class="muted">Tanpa atlet perorangan</span>';
    const li = (n, i) => `<li><span class="ix">${i + 1}</span>${esc(n)}</li>`;
    const head = `<b class="ath-n">${names.length} atlet</b>`;
    if (names.length <= 5) return `${head}<ol class="ath-ol">${names.map(li).join('')}</ol>`;
    return `${head}<ol class="ath-ol">${names.slice(0, 3).map(li).join('')}</ol>
      <details class="ath-more"><summary>Lihat ${names.length - 3} lainnya</summary><ol class="ath-ol">${names.slice(3).map((n, i) => li(n, i + 3)).join('')}</ol></details>`;
  }
  async function pageSubmissions(v, rest) {
    const id = (rest[0] || '').split('?')[0];
    if (id) return pageSubmission(v, id);
    const hp = hashParams();
    if (hp.has('d') || hp.has('s') || hp.has('f')) { subFilter.discipline = hp.get('d') || ''; subFilter.status = hp.get('s') || ''; subFilter.flag = hp.get('f') || ''; }
    if (hp.has('q')) { subFilter.q = hp.get('q') || ''; if (!hp.has('d') && !hp.has('s') && !hp.has('f')) { subFilter.discipline = ''; subFilter.status = ''; subFilter.flag = ''; } }
    await refreshCats();
    if (!RULES) { try { RULES = await api('console_rules'); } catch (e) { RULES = null; } }
    const pm = RULES ? RULES.rules.proof_minutes : null;
    const catOpts = () => `<option value="">Semua kategori</option>${CATS.categories.filter((c) => { const d = subFilter.discipline || ME.discipline; return !d || c.discipline === d; })
      .map((c) => `<option value="${c.id}" ${String(c.id) === String(subFilter.category) ? 'selected' : ''}>${esc(c.name_id)}${c.active ? '' : ' (nonaktif)'}</option>`).join('')}`;
    v.innerHTML = `<h1>Pendaftaran</h1><p class="muted">${pm === 0 ? 'Pendaftaran tanpa bukti bayar tidak dihapus otomatis.' : `Tanpa bukti bayar, pendaftaran terhapus otomatis setelah ${pm || 'beberapa'} menit.`}</p>
      <div class="bar">${discSelect('fd', subFilter.discipline)}
        <div class="field" style="min-width:220px;max-width:340px"><label class="f" for="fc">Kategori</label><select id="fc">${catOpts()}</select></div>
        <div class="field"><label class="f" for="fs">Status</label><select id="fs"><option value="">Semua status</option>
          ${Object.entries(ST).map(([k, l]) => `<option value="${k}" ${subFilter.status === k ? 'selected' : ''}>${l}</option>`).join('')}</select></div>
        <div class="field"><label class="f" for="ff">Perlu diperiksa</label><select id="ff"><option value="">Semua</option>
          <option value="docs" ${subFilter.flag === 'docs' ? 'selected' : ''}>Dokumen belum diperiksa</option>
          <option value="priangan" ${subFilter.flag === 'priangan' ? 'selected' : ''}>Priangan: cek syarat</option>
          <option value="beregu" ${subFilter.flag === 'beregu' ? 'selected' : ''}>Pendaftaran beregu</option>
          <option value="musik" ${subFilter.flag === 'musik' ? 'selected' : ''}>Musik Ritmik belum beres</option>
          <option value="aturan" ${subFilter.flag === 'aturan' ? 'selected' : ''}>Tidak sesuai aturan kategori</option>
          <option value="berkas" ${subFilter.flag === 'berkas' ? 'selected' : ''}>Berkas atlet belum lengkap</option></select></div>
        <div class="field"><label class="f" for="fo">Urutkan</label><select id="fo">
          ${[['baru', 'Terbaru dulu'], ['lama', 'Terlama dulu (kronologis)'], ['klub', 'Nama klub A–Z'], ['total', 'Total tagihan terbesar']].map(([k, l]) => `<option value="${k}" ${subFilter.sort === k ? 'selected' : ''}>${l}</option>`).join('')}</select></div>
        <div class="field" style="flex:1;min-width:200px"><label class="f" for="fq">Cari</label><input id="fq" type="search" placeholder="Kode, nama atlet, klub, email, nominal" value="${esc(subFilter.q)}"></div>
      </div><div id="list"><div class="empty"><span class="spinner"></span></div></div>`;
    // 04/12/2026: dimuat per 100 baris; baris berikutnya otomatis saat mendekati bawah (atau tombol Muat lagi).
    const PAGE = 100;
    const pg = { rows: [], total: 0, off: 0, busy: false, token: 0, io: null };
    const rowHtml = (r) => `<tr class="click" data-id="${r.id}">
          <td><div class="stk"><span class="stk-k">${esc(r.code)}</span><span class="stk-m">${dt(r.created_at)}</span></div></td>
          <td><div class="stk"><b class="stk-t">${esc(r.club || '–')}</b><span class="stk-s">${esc(r.contact_name)}</span>${r.region ? `<span class="stk-m">${esc(r.region)}</span>` : ''}</div></td>
          <td class="small">${r.team_name ? `<div class="team-l">${r.team_name.split('; ').map((x) => `<span class="pill gold">Tim</span> ${esc(x)}`).join('<br>')}</div>` : ''}${athList(r)}</td>
          <td class="r num">${fmtRp(r.total_amount)}${r.payment_method === 'manual' ? '<br><span class="pill warn">WNA</span>' : ''}${r.bulk_code ? `<br><span class="pill info" title="Pendaftaran massal">${esc(r.bulk_code)}</span>` : ''}</td>
          <td>${pill(r.status)}</td>
          <td class="small">${r.proof_uploaded_at ? '<span class="pill info">Bukti ada</span> ' : ''}${r.mutation_matched ? '<span class="pill ok">Mutasi cocok</span> ' : ''}
            ${r.expires_at ? `<span class="pill warn">hapus otomatis ${esc(new Date(r.expires_at).toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' }))}</span> ` : ''}${r.docs_pending ? `<span class="pill">dokumen ${r.docs_pending} atlet</span> ` : ''}${r.priangan_pending ? `<span class="pill warn">${r.priangan_pending} cek Priangan</span> ` : ''}${r.music_pending ? `<span class="pill warn">${r.music_pending} musik</span> ` : ''}${r.rule_issues ? `<span class="pill warn" title="Atlet yang kategorinya tidak lagi sesuai aturan">${r.rule_issues} tidak sesuai aturan</span>` : ''}${r.docs_missing ? ` <span class="pill warn" title="Atlet dengan berkas wajib belum diunggah">berkas ${r.docs_missing} atlet belum lengkap</span>` : ''}</td></tr>`;
    const bindRows = (scope) => scope.querySelectorAll('tr[data-id]:not([data-b])').forEach((tr) => { tr.dataset.b = '1'; tr.onclick = (e) => { if (e.target.closest('.ath-more')) return; location.hash = '#/pendaftaran/' + tr.dataset.id; }; });
    const drawFoot = () => {
      const c = v.querySelector('#cnt'); if (c) c.textContent = pg.off < pg.total ? `Menampilkan ${pg.off} dari ${pg.total} pendaftaran` : `${pg.total} pendaftaran`;
      const mw = v.querySelector('#mw'); if (mw) mw.hidden = pg.off >= pg.total;
      const btn = v.querySelector('#more'); if (btn) { btn.disabled = pg.busy; btn.textContent = pg.busy ? 'Memuat…' : `Muat ${Math.min(PAGE, pg.total - pg.off)} lagi`; }
    };
    const more = async () => {
      if (pg.busy || pg.off >= pg.total) return;
      const tk = pg.token; pg.busy = true; drawFoot();
      try {
        const R = await api('console_submissions', { p_filter: { ...subFilter, limit: PAGE, offset: pg.off } });
        if (tk !== pg.token) return;
        pg.rows.push(...R.rows); pg.off += R.rows.length; pg.total = R.total;
        const tb = v.querySelector('#list tbody'); if (tb) { tb.insertAdjacentHTML('beforeend', R.rows.map(rowHtml).join('')); bindRows(tb); }
        if (!R.rows.length) pg.off = pg.total;
      } catch (e) { JO.toast(e.message, 'bad'); }
      finally { if (tk === pg.token) { pg.busy = false; drawFoot(); } }
    };
    const load = async () => {
      const list = v.querySelector('#list');
      const tk = ++pg.token; pg.rows = []; pg.off = 0; pg.total = 0; pg.busy = true;
      if (pg.io) { pg.io.disconnect(); pg.io = null; }
      let R;
      try { R = await api('console_submissions', { p_filter: { ...subFilter, limit: PAGE, offset: 0 } }); }
      finally { if (tk === pg.token) pg.busy = false; }
      if (tk !== pg.token) return;
      pg.rows = R.rows; pg.off = R.rows.length; pg.total = R.total;
      if (!R.rows.length) { list.innerHTML = '<p class="empty">Tidak ada pendaftaran yang cocok dengan filter.</p>'; return; }
      list.innerHTML = `<p class="small muted" id="cnt"></p><div class="tbl-wrap"><table class="tbl"><thead><tr>
        <th>Kode</th><th>Pendaftar</th><th>Atlet</th><th class="r">Total</th><th>Status</th><th>Periksa</th></tr></thead><tbody>
        ${R.rows.map(rowHtml).join('')}
        </tbody></table></div><div class="more-wrap" id="mw"><button class="btn btn-ghost" id="more" type="button"></button></div>`;
      bindRows(list); drawFoot();
      const btnMore = list.querySelector('#more'); const mw = list.querySelector('#mw');
      if (!btnMore || !list.isConnected) return;   // halaman sudah diganti (pindah menu / dibuka dua kali)
      btnMore.onclick = more;
      if ('IntersectionObserver' in window) {
        pg.io = new IntersectionObserver((en) => { if (list.isConnected && en.some((x) => x.isIntersecting)) more(); }, { rootMargin: '600px 0px' });
        pg.io.observe(mw);
      }
    };
    const bind = (sel, key, ev) => { const el = v.querySelector(sel); if (el) el.addEventListener(ev || 'change', () => { subFilter[key] = el.value; load().catch((e) => fail(v.querySelector('#list'), e)); }); };
    if (v.querySelector('#fd')) v.querySelector('#fd').addEventListener('change', (e) => { subFilter.discipline = e.target.value; subFilter.category = ''; v.querySelector('#fc').innerHTML = catOpts(); });
    bind('#fd', 'discipline'); bind('#fs', 'status'); bind('#ff', 'flag'); bind('#fc', 'category'); bind('#fo', 'sort');
    let tm; v.querySelector('#fq').addEventListener('input', (e) => { clearTimeout(tm); tm = setTimeout(() => { subFilter.q = e.target.value.trim(); load(); }, 300); });
    await load();
  }

  async function pageSubmission(v, id) {
    const D = await api('console_submission', { p_id: id });
    const s = D.submission;
    const open = ['menunggu_pembayaran', 'menunggu_verifikasi', 'perlu_perbaikan'].includes(s.status);
    const matched = D.mutations.filter((m) => m.match_status === 'otomatis' || m.match_status === 'manual');
    const club = D.club ? `${esc(D.club.name)}<br><span class="tiny muted">${esc([D.club.kab_kota, D.club.province, D.club.country !== 'Indonesia' ? D.club.country : ''].filter(Boolean).join(', '))}${D.club.verified ? '' : ', klub baru belum diverifikasi'}</span>` : 'Perorangan (tanpa klub)';
    v.innerHTML = `<p><a href="#/pendaftaran">Kembali ke daftar</a></p>
      <div class="row" style="justify-content:space-between"><h1 class="code">${esc(s.code)}</h1>${pill(s.status)}</div>
      <p class="muted">${esc(s.discipline_name)}, ${s.registrant_type === 'klub' ? 'pendaftaran klub' : s.registrant_type === 'beregu' ? 'pendaftaran beregu (format lama)' : 'perorangan (format lama)'}${D.teams.length ? `, ${D.teams.length} tim beregu` : ''}, ${dt(s.created_at)}</p>
      <div class="split" style="margin-top:14px">
        <div>
          <section class="card"><h2>Pendaftar</h2><dl class="kv">
            <dt>Penanggung jawab</dt><dd>${esc(s.contact_name)}${s.contact_role ? ` <span class="tiny muted">(${esc(ROLE_CLUB[s.contact_role] || s.contact_role)})</span>` : ''}</dd>
            <dt>WhatsApp</dt><dd><a href="${wa(s.contact_phone)}" target="_blank" rel="noopener">${esc(s.contact_phone)}</a></dd>
            <dt>Email</dt><dd><a href="mailto:${esc(s.contact_email)}">${esc(s.contact_email)}</a></dd>
            <dt>Klub</dt><dd>${club}</dd>
            <dt>Bahasa</dt><dd>${s.lang === 'en' ? 'English' : 'Indonesia'}</dd></dl>${isSuper() ? '<div class="actions"><button class="btn btn-ghost btn-sm" id="ed-contact">Ubah penanggung jawab</button><button class="btn btn-ghost btn-sm" id="ed-club">Ganti klub</button></div>' : ''}</section>
          ${D.teams.map((T) => teamCardConsole(T, s)).join('')}
          ${isSuper() && teamLevels(s.discipline).length && s.status !== 'dibatalkan' ? '<div class="actions" style="margin:0 0 14px"><button class="btn btn-ghost btn-sm" id="team-new">Tambah tim beregu</button></div>' : ''}
          <section class="card"><h2>Atlet & kategori</h2>${isSuper() && s.status !== 'dibatalkan' ? '<div class="actions" style="margin:0 0 10px"><button class="btn btn-ghost btn-sm" id="ath-new">Tambah atlet</button></div>' : ''}${D.teams.length && !D.athletes.length ? '<p class="small muted">Semua anggota tim didaftarkan perorangan lewat pendaftaran klub sebelumnya; data dan dokumen mereka ada di sana.</p>' : ''}<div id="aths" class="stack"></div></section>
          <section class="card"><h2>Email</h2>
            ${D.emails.length ? `<ul class="small" style="padding-left:18px;margin:0 0 10px">${D.emails.map((e) => `<li>${esc(e.kind)} ke ${esc(e.to)}: <strong>${esc(e.status)}</strong> ${e.sent_at ? dt(e.sent_at) : ''}</li>`).join('')}</ul>` : '<p class="small muted">Belum ada email.</p>'}
            ${s.status === 'lunas' && D.athletes.some((a) => a.aic_update_pending) ? `<p class="note warn small">AIC diperbarui untuk ${esc(D.athletes.filter((a) => a.aic_update_pending).map((a) => a.full_name).join(', '))}. Tekan Kirim ulang AIC${s.bulk_batch_id ? ' (atau kirim per batch dari menu Pendaftaran massal)' : ''}; emailnya menyebut atlet yang diperbarui.</p>` : ''}
            <div class="actions">${s.bulk_batch_id ? '' : '<button class="btn btn-ghost btn-sm" data-mail="pendaftaran">Kirim ulang tagihan</button>'}
              ${s.status === 'lunas' ? '<button class="btn btn-ghost btn-sm" data-mail="lunas">Kirim ulang AIC</button>' : ''}
              <button class="btn btn-ghost btn-sm" data-mail="tautan">Kirim tautan status</button></div></section>
          <section class="card"><h2>Riwayat</h2>${D.history.length ? `<ul class="small" style="padding-left:18px;margin:0">${D.history.map((h) => `<li>${dt(h.at)}: <strong>${esc(h.action.replace(/_/g, ' '))}</strong>${h.staff ? ' oleh ' + esc(h.staff) : ''}${h.detail && (h.detail.note || h.detail.reason) ? ` <span class="muted">(${esc(h.detail.note || h.detail.reason)})</span>` : ''}</li>`).join('')}</ul>` : '<p class="small muted">Belum ada.</p>'}</section>
        </div>
        <div>
          <section class="card" style="position:sticky;top:12px"><h2>Pembayaran</h2>
            <table class="breakdown"><tbody>
              ${s.base_amount - (s.team_amount || 0) ? `<tr><td>Biaya pendaftaran</td><td>${fmtRp(s.base_amount - (s.team_amount || 0))}</td></tr>` : ''}
              ${s.team_amount ? `<tr><td>Biaya beregu (${D.teams.length} tim)</td><td>${fmtRp(s.team_amount)}</td></tr>` : ''}
                <tr><td>Kode unik</td><td>${fmtRp(s.unique_code)}</td></tr>
              <tr class="total"><td>Total</td><td>${fmtRp(s.total_amount)}</td></tr></tbody></table>
            ${s.bulk_batch_id ? `<p class="note info" style="margin-top:12px">Pendaftaran massal${s.bulk_code ? ' ' + esc(s.bulk_code) : ''}. Transfer bank, diverifikasi per batch di <a href="#/massal">Pendaftaran massal</a>.</p>
              ${isSuper() && !['lunas', 'dibatalkan'].includes(s.status) ? `<div class="actions" style="margin-top:8px"><button class="btn btn-dark btn-sm" id="bulkpay" data-batch="${esc(s.bulk_batch_id)}">Tambah bukti bayar dari klub</button></div>
              <p class="tiny muted">Untuk klub yang mengirim bukti transfer langsung ke Inda (WhatsApp), bukan lewat portal.</p>` : ''}` : ''}
            ${s.payment_method === 'manual' ? '<p class="note warn" style="margin-top:12px">Atlet internasional: pembayaran terpisah. Hubungi pendaftar, lalu superadmin menandai lunas dengan nominal yang diterima.</p>' : ''}
            ${s.status === 'lunas' ? `<p class="note ok" style="margin-top:12px">Lunas ${fmtRp(s.paid_amount)} pada ${dt(s.paid_at)}${s.verified_by_name ? ', diverifikasi ' + esc(s.verified_by_name) : ''}.${s.verify_note ? '<br>Catatan: ' + esc(s.verify_note) : ''}</p>` : ''}
            ${s.status === 'lunas' && s.paid_amount != null && s.total_amount !== s.paid_amount ? `<p class="note warn" style="margin-top:12px">Tagihan berubah setelah lunas: <strong>${s.total_amount > s.paid_amount ? 'kurang bayar ' + fmtRp(s.total_amount - s.paid_amount) : 'lebih bayar ' + fmtRp(s.paid_amount - s.total_amount)}</strong>. Tidak ada tagihan otomatis; selesaikan langsung dengan klub.</p>` : ''}
            ${s.status === 'perlu_perbaikan' ? `<p class="note bad" style="margin-top:12px">Ditolak: ${esc(s.verify_note || '')}</p>` : ''}
            ${s.status === 'dibatalkan' ? `<p class="note bad" style="margin-top:12px">Dibatalkan: ${esc(s.cancel_reason || '')}</p>` : ''}
            <h3 style="margin-top:16px">Bukti bayar</h3>
            ${s.proof_path ? `<div class="doc-prev" id="proof"><span class="spinner"></span></div><p class="tiny muted">Diunggah ${dt(s.proof_uploaded_at)}</p>` : '<p class="small muted">Belum ada bukti bayar.</p>'}
            <h3 style="margin-top:16px">Mutasi GoBiz / bank</h3>
            ${matched.length ? matched.map((m) => `<p class="note ok small">Cocok: ${fmtRp(m.amount)} pada ${dt(m.trx_time)}${m.reference ? ', ref ' + esc(m.reference) : ''}</p>`).join('')
              : D.candidate_mutations.length ? `<p class="note info small">Ada ${D.candidate_mutations.length} mutasi belum dicocokkan dengan nominal yang sama. Cocokkan di Ledger.</p>` : '<p class="small muted">Belum ada mutasi yang cocok. Impor laporan GoBiz di Ledger.</p>'}
            <div class="actions" style="margin-top:14px">
              ${open && !s.bulk_batch_id ? `<button class="btn btn-ok" id="approve">Tandai lunas</button>` : ''}
              ${!s.bulk_batch_id && (open || (s.status === 'lunas' && isSuper())) ? `<button class="btn btn-bad" id="reject">${s.status === 'lunas' ? 'Batalkan status lunas' : 'Tolak bukti'}</button>` : ''}
              ${s.status !== 'dibatalkan' && (s.status !== 'lunas' || isSuper()) ? `<button class="btn btn-ghost" id="cancel">Batalkan pendaftaran</button>` : ''}
            </div>
            ${s.expires_at ? `<p class="note warn small" style="margin-top:12px">Belum ada bukti bayar. Pendaftaran ini dihapus otomatis pukul ${esc(new Date(s.expires_at).toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' }))} bila bukti tidak diunggah.</p>` : ''}
            ${isSuper() ? `<div class="actions" style="margin-top:10px;border-top:1px solid var(--line);padding-top:10px"><button class="btn btn-bad btn-sm" id="purge">Hapus pendaftaran permanen</button></div>` : ''}
          </section>
        </div>
      </div>`;
    const bp = v.querySelector('#bulkpay');
    if (bp) bp.onclick = () => bulkAddPayDlg(bp.dataset.batch, () => pageSubmission(v, id));
    if (s.proof_path) {
      signed('bukti', s.proof_path).then((url) => {
        const box = v.querySelector('#proof');
        box.innerHTML = /\.pdf$/i.test(s.proof_path) ? `<iframe src="${esc(url)}" title="Bukti bayar"></iframe>` : `<a href="${esc(url)}" target="_blank" rel="noopener"><img src="${esc(url)}" alt="Bukti bayar"></a>`;
      }).catch((e) => { v.querySelector('#proof').innerHTML = `<p class="small" style="color:var(--bad)">${esc(e.message)}</p>`; });
    }
    const reload = () => pageSubmission(v, id);
    const act = async (fn, args, msg) => { try { await api(fn, args); JO.toast(msg); reload(); } catch (e) { JO.toast(e.message, 'bad'); } };
    // v12: ubah isi pendaftaran (owner & superadmin)
    const on = (sel, fn) => { const b = v.querySelector(sel); if (b) b.onclick = fn; };
    on('#ed-contact', () => editContact(s, reload));
    on('#ed-club', () => changeClub(s, reload));
    on('#team-new', () => teamDialog(s, null, reload));
    on('#ath-new', () => addAthlete(D, s, null, reload));
    v.querySelectorAll('[data-team]').forEach((card) => {
      const T = D.teams.find((x) => x.id === card.dataset.team); if (!T) return;
      const tb = (sel, fn) => card.querySelectorAll(sel).forEach((b) => (b.onclick = () => fn(b)));
      tb('[data-tedit]', () => teamDialog(s, T, reload));
      tb('[data-tdel]', () => teamDelete(T, reload));
      tb('[data-tadd]', () => teamAddMember(T, reload));
      tb('[data-taddonly]', () => addAthlete(D, s, T, reload));
      tb('[data-tout]', (b) => teamRemoveMember(T, T.members.find((m) => m.athlete_id === b.dataset.tout), reload));
    });
    const ap = v.querySelector('#approve');
    if (ap) ap.onclick = async () => {
      const manual = s.payment_method === 'manual';
      const r = await dialog({ title: 'Tandai lunas', ok: 'Tandai lunas', okClass: 'btn-ok',
        body: `<p>${D.athletes.length ? `AIC ${D.athletes.length} atlet akan aktif dan email` : 'Tim ditandai lunas dan email konfirmasi'} dikirim ke <strong>${esc(s.contact_email)}</strong>.</p>
          ${!s.proof_path && !matched.length && !manual ? '<p class="note warn">Belum ada bukti bayar maupun mutasi yang cocok. Hanya lanjutkan bila Anda sudah memastikan dana masuk.</p>' : ''}
          ${manual ? `<label class="f" for="amt">Nominal diterima (Rp)</label><input id="amt" type="number" min="1" value="${s.total_amount}">` : ''}
          <label class="f" for="note" style="margin-top:10px">Catatan (opsional)</label><textarea id="note" placeholder="Mis. cocok dengan mutasi GoBiz 13:42"></textarea>`,
        onOk: async (d) => {
          const args = { p_id: s.id, p_approve: true, p_note: d.querySelector('#note').value.trim() || null };
          if (manual) args.p_amount = Number(d.querySelector('#amt').value);
          await api('console_verify_payment', args); return true;
        } });
      if (r) { JO.toast('Ditandai lunas. Email AIC masuk antrean.'); reload(); }
    };
    const rj = v.querySelector('#reject');
    if (rj) rj.onclick = async () => {
      const note = await askReason(s.status === 'lunas' ? 'Batalkan status lunas' : 'Tolak bukti bayar', 'Alasan (dikirim ke pendaftar lewat email)',
        { min: 5, ok: 'Kirim penolakan', okClass: 'btn-bad', intro: 'Contoh: "Nominal yang masuk Rp1.650.000, kurang Rp172 kode unik." Pendaftar bisa mengunggah ulang bukti dari halaman status.' });
      if (note) act('console_verify_payment', { p_id: s.id, p_approve: false, p_note: note }, 'Penolakan tersimpan dan email dikirim.');
    };
    const cn = v.querySelector('#cancel');
    if (cn) cn.onclick = async () => {
      const note = await askReason('Batalkan pendaftaran', 'Alasan pembatalan', { min: 5, ok: 'Batalkan', okClass: 'btn-bad', intro: 'Semua entri di pendaftaran ini ikut dibatalkan. Tindakan ini tercatat di log.' });
      if (note) act('console_cancel_submission', { p_id: s.id, p_reason: note }, 'Pendaftaran dibatalkan.');
    };
    v.querySelectorAll('[data-mail]').forEach((b) => b.onclick = () => act('console_resend_email', { p_id: s.id, p_kind: b.dataset.mail }, 'Email masuk antrean.'));
    const pg = v.querySelector('#purge');
    if (pg) pg.onclick = async () => {
      const reason = await askReason('Hapus ' + s.code + ' permanen?', 'Alasan penghapusan (masuk Log)', { min: 3, ok: 'Hapus permanen', okClass: 'btn-bad',
        intro: `Pendaftaran, ${D.athletes.length} atlet, entri, nilai, dan semua berkasnya (dokumen, pas foto, bukti bayar) dihapus dan tidak bisa dikembalikan. Ringkasannya tetap tercatat di Log (hanya owner dan superadmin).` });
      if (!reason) return;
      try { const r = await api('console_delete_submission', { p_id: s.id, p_reason: reason }); await removeFiles(r.files, s.code); JO.toast('Pendaftaran dihapus.'); location.hash = '#/pendaftaran'; }
      catch (e) { JO.toast(e.message, 'bad'); }
    };

    // atlet
    const box = v.querySelector('#aths');
    D.athletes.forEach((a) => {
      const ents = D.entries.filter((e) => e.athletes.some((x) => x.id === a.id));
      const el = document.createElement('div'); el.className = 'ath';
      el.innerHTML = `<div class="ath-head"><span class="bib">${esc(a.athlete_no || '')}</span><strong>${esc(a.full_name)}</strong><span class="spacer"></span>
          <a class="btn btn-ghost btn-sm" href="${checkLink({ b: a.birth_date, g: a.gender, n: a.nationality, p: a.province, k: D.club && D.club.id, nm: a.full_name + (a.athlete_no ? ' (' + a.athlete_no + ')' : '') })}">Cek kelayakan</a>
          <button class="btn btn-ghost btn-sm" data-files aria-expanded="${FP_OPEN.has(a.id)}">Kelola berkas</button>
          ${isSuper() && D.athletes.length > 1 ? rowMenu('<button class="btn btn-ghost btn-sm" data-edit>Ubah data</button>', [{ label: 'Hapus atlet', attr: 'data-delath', danger: true }]) : '<button class="btn btn-ghost btn-sm" data-edit>Ubah data</button>'}</div>
        ${a.aic_update_pending ? '<p class="note warn small" style="margin:8px 0 0">AIC atlet ini sudah diperbarui tetapi belum dikirim ulang.</p>' : ''}
        <div class="fp-wrap" data-fpbox ${FP_OPEN.has(a.id) ? '' : 'hidden'}></div>
        <div class="ath-body">
          <dl class="kv"><dt>Jenis kelamin</dt><dd>${a.gender === 'M' ? 'Putra' : 'Putri'}</dd>
            <dt>Tanggal lahir</dt><dd>${JO.fmtDate(a.birth_date)} <span class="muted">(usia 2026: ${a.age})</span></dd>
            <dt>Asal</dt><dd>${a.nationality === 'WNA' ? 'WNA, ' + esc(a.country) : esc([a.kab_kota, a.province].filter(Boolean).join(', ') || 'WNI')}</dd>
            ${a.minor ? `<dt>Orang tua/wali</dt><dd>${esc(a.guardian_name || '-')}${a.guardian_relation ? ` (${esc(a.guardian_relation)})` : ''}<br>
              <a href="${wa(a.guardian_phone)}" target="_blank" rel="noopener">${esc(a.guardian_phone || '')}</a><br>${esc(a.guardian_email || '')}</dd>` : ''}
          </dl>
          <div class="ath-docs">${a.photo_thumb ? `<img class="ath-thumb" src="${esc(a.photo_thumb)}" alt="Pas foto ${esc(a.full_name)}" width="60" height="80">` : ''}
            <div class="actions" style="margin:0">${DOCS.filter(([k]) => a[k]).map(([k, l]) => `<button class="btn btn-ghost btn-sm" data-docp="${k}">${l}</button>`).join('')}
              ${!a.akte_path && !a.passport_path && a.id_doc_path ? '<button class="btn btn-ghost btn-sm" data-docp="id_doc_path">Dokumen identitas</button>' : ''}
              ${a.nationality === 'WNI' && !a.bpjs_path ? '<span class="pill warn">BPJS TK belum diunggah: bawa ke venue</span>' : ''}</div></div>
          <div class="actions">
            <span class="pill ${a.doc_status === 'valid' ? 'ok' : a.doc_status === 'tidak_valid' ? 'bad' : ''}">${a.doc_status === 'valid' ? 'Dokumen valid' : a.doc_status === 'tidak_valid' ? 'Dokumen tidak valid' : 'Dokumen belum diperiksa'}</span>
            ${a.doc_status !== 'valid' ? '<button class="btn btn-ok btn-sm" data-dv="1">Dokumen valid</button>' : ''}
            ${a.doc_status !== 'tidak_valid' ? '<button class="btn btn-bad btn-sm" data-dv="0">Tidak valid</button>' : ''}
          </div>
          ${a.doc_note ? `<p class="small muted">Catatan dokumen: ${esc(a.doc_note)}</p>` : ''}
          ${ents.map((e) => `<div style="border-top:1px solid var(--line);margin-top:12px;padding-top:10px" data-entry="${e.id}">
            <strong>${esc(e.category)}</strong> <span class="small muted">${e.team_only ? 'termasuk biaya beregu' : fmtRp(e.fee)}</span>
            ${e.team_only ? ' <span class="pill gold">khusus beregu</span>' : ''}
            ${e.status !== 'aktif' ? ` <span class="pill bad">${esc(e.status)}</span>` : ''}
            ${e.in_team && e.in_team.submission_id !== s.id ? `<div class="small">Anggota tim <a href="#/pendaftaran/${e.in_team.submission_id}">${esc(e.in_team.team)} (${esc(e.in_team.code)})</a></div>` : ''}
            ${e.discipline === 'RG' ? musicBlock(e) : ''}
            ${e.athletes.length > 1 ? `<div class="small muted">Pasangan: ${esc(e.athletes.map((x) => x.name).join(' & '))}</div>` : ''}
            ${e.mismatch ? `<p class="note warn small" style="margin:6px 0">Tidak sesuai kategori: ${esc(e.mismatch)}</p>` : ''}
            ${e.priangan_requested ? `<div class="small" style="margin-top:6px">Cek syarat Priangan (Jawa Barat): <strong>${esc(e.priangan_status)}</strong>${e.priangan_note ? ` <span class="muted">(${esc(e.priangan_note)})</span>` : ''}
              ${e.priangan_status !== 'disetujui' ? ' <button class="btn btn-ok btn-sm" data-pri="1">Memenuhi</button>' : ''}${e.priangan_status !== 'ditolak' ? ' <button class="btn btn-bad btn-sm" data-pri="0">Tidak memenuhi</button>' : ''}
              <div class="tiny muted">Syarat: WNI, alamat pada identitas di Jawa Barat, klub di Jawa Barat. Bila tidak memenuhi, pindahkan ke kategori Amatir.</div></div>` : ''}
            <div class="actions"><button class="btn btn-ghost btn-sm" data-move>Pindah kategori</button>
              ${e.status === 'aktif' ? '<button class="btn btn-ghost btn-sm" data-est="dns">Tidak tampil (DNS)</button>' : '<button class="btn btn-ghost btn-sm" data-est="aktif">Aktifkan lagi</button>'}${isSuper() && e.discipline === 'RG' ? '<button class="btn btn-ghost btn-sm" data-emusic>Ubah tautan musik</button>' : ''}${isSuper() && !e.team_only ? '<button class="btn btn-ghost btn-sm" data-edel>Hapus kategori</button>' : ''}</div>
          </div>`).join('')}
          ${isSuper() && s.discipline === 'AER' && s.status !== 'dibatalkan' ? '<div class="actions"><button class="btn btn-ghost btn-sm" data-eadd>Tambah nomor</button></div>' : ''}
        </div>`;
      const q = (sel) => el.querySelector(sel);
      el.querySelectorAll('[data-docp]').forEach((b) => b.onclick = () => preview('dokumen', a[b.dataset.docp], b.textContent + ' ' + a.full_name));
      const da = q('[data-delath]');
      if (da) da.onclick = async () => {
        const reason = await askReason('Hapus atlet ' + a.full_name + '?', 'Alasan penghapusan (masuk Log)', { min: 3, ok: 'Hapus atlet', okClass: 'btn-bad',
          intro: 'Atlet, kategorinya (termasuk pasangan), nilai, dan berkasnya dihapus permanen. Tagihan dihitung ulang bila belum lunas.' });
        if (!reason) return;
        try { const r = await api('console_delete_athlete', { p_athlete: a.id, p_reason: reason }); await removeFiles(r.files, s.code + ' ' + a.full_name); JO.toast('Atlet dihapus.'); reload(); }
        catch (e) { JO.toast(e.message, 'bad'); }
      };
      el.querySelectorAll('[data-dv]').forEach((b) => b.onclick = async () => {
        const ok = b.dataset.dv === '1';
        let note = null;
        if (!ok) { note = await askReason('Dokumen tidak valid', 'Apa yang salah? (mis. tanggal lahir di akte berbeda)'); if (!note) return; }
        act('console_verify_doc', { p_athlete: a.id, p_valid: ok, p_note: note }, ok ? 'Dokumen ditandai valid.' : 'Dokumen ditandai tidak valid.');
      });
      q('[data-edit]').onclick = () => editAthlete(a, reload);
      const ea = q('[data-eadd]'); if (ea) ea.onclick = () => addEntry(a, D, s, reload);
      const fpb = q('[data-fpbox]'), fpt = q('[data-files]');
      const openFp = () => filePanel(fpb, a.id, () => reload());
      if (FP_OPEN.has(a.id)) openFp();
      fpt.onclick = () => {
        fpb.hidden = !fpb.hidden; fpt.setAttribute('aria-expanded', String(!fpb.hidden));
        if (fpb.hidden) FP_OPEN.delete(a.id); else { FP_OPEN.add(a.id); openFp(); }
      };
      el.querySelectorAll('[data-entry]').forEach((ee) => {
        const e = ents.find((x) => x.id === ee.dataset.entry);
        ee.querySelectorAll('[data-pri]').forEach((b) => b.onclick = async () => {
          const ok = b.dataset.pri === '1'; let note = null;
          if (!ok) { note = await askReason('Tidak memenuhi syarat Priangan', 'Alasan (mis. alamat di akte luar Jawa Barat)'); if (!note) return; }
          act('console_set_priangan', { p_entry: e.id, p_approve: ok, p_note: note }, ok ? 'Syarat Priangan terpenuhi.' : 'Ditandai tidak memenuhi syarat Priangan.');
        });
        ee.querySelector('[data-move]').onclick = () => moveEntry(e, s.discipline, reload, D.athletes);
        const ed = ee.querySelector('[data-edel]'); if (ed) ed.onclick = () => removeEntry(e, reload);
        const em = ee.querySelector('[data-emusic]'); if (em) em.onclick = () => editMusic(e, reload);
        ee.querySelectorAll('[data-mc]').forEach((b) => b.onclick = () => musicCheck(e, b.dataset.mc === '1', reload));
        ee.querySelectorAll('[data-est]').forEach((b) => b.onclick = async () => {
          const r = await askReason(b.dataset.est === 'dns' ? 'Tandai tidak tampil' : 'Aktifkan lagi', 'Alasan');
          if (r) act('console_set_entry_status', { p_entry: e.id, p_status: b.dataset.est, p_reason: r }, 'Status entri diubah.');
        });
      });
      box.appendChild(el);
    });
  }
  const MUSIC_ST = { belum: ['Belum ada tautan', 'warn'], menunggu: ['Menunggu diperiksa', 'info'], ok: ['Bisa dibuka', 'ok'], tidak_bisa: ['Tidak bisa dibuka', 'bad'], tidak_perlu: ['Tidak perlu', ''] };
  const musicPill = (st) => { const m = MUSIC_ST[st] || [st, '']; return `<span class="pill ${m[1]}">${esc(m[0])}</span>`; };
  const MUSIC_ACT = { daftar: 'diisi saat daftar', isi: 'diisi', ganti: 'diganti (jatah terpakai)', perbaiki: 'diperbaiki', panitia: 'diubah panitia', ok: 'ditandai bisa dibuka', tidak_bisa: 'ditandai tidak bisa dibuka' };
  function musicLinks(e) {
    const m = e.music || {};
    return (e.apparatus || Object.keys(m)).map((ap) => `<div class="small"><strong>${esc(appName('RG', ap))}:</strong> ${m[ap] ? `<a class="mono-link" href="${esc(m[ap])}" target="_blank" rel="noopener">${esc(m[ap])}</a>` : '<span class="muted">belum ada</span>'}</div>`).join('');
  }
  function musicBlock(e) {
    return `<div class="music-box"><div class="small"><strong>Musik</strong> ${musicPill(e.music_status)}${e.music_changes ? ' <span class="pill">ganti sudah dipakai</span>' : ''}</div>
      ${musicLinks(e)}
      ${e.music_note ? `<div class="small" style="color:var(--bad)">Catatan: ${esc(e.music_note)}</div>` : ''}
      ${e.music_checked_by ? `<div class="tiny muted">Diperiksa ${esc(e.music_checked_by)}, ${dt(e.music_checked_at)}</div>` : ''}
      ${Object.keys(e.music || {}).length ? `<div class="actions">${e.music_status !== 'ok' ? '<button class="btn btn-ok btn-sm" data-mc="1">Bisa dibuka</button>' : ''}${e.music_status !== 'tidak_bisa' ? '<button class="btn btn-bad btn-sm" data-mc="0">Tidak bisa dibuka</button>' : ''}</div>` : ''}
      ${(e.music_log || []).length ? `<details class="small" style="margin-top:6px"><summary>Riwayat musik (${e.music_log.length})</summary><ul style="padding-left:18px;margin:6px 0 0">
        ${e.music_log.map((l) => `<li>${dt(l.at)}: ${esc(MUSIC_ACT[l.action] || l.action)}${l.apparatus ? ' ' + esc(appName('RG', l.apparatus)) : ''}${l.staff ? ' oleh ' + esc(l.staff) : ''}${l.new_url && ['daftar', 'isi', 'ganti', 'perbaiki'].includes(l.action) ? `<br><span class="mono-link">${esc(l.new_url)}</span>` : ''}${l.note ? ` <span class="muted">(${esc(l.note)})</span>` : ''}</li>`).join('')}</ul></details>` : ''}</div>`;
  }
  async function musicCheck(e, ok, done) {
    let note = null;
    if (!ok) {
      note = await askReason('Tautan musik tidak bisa dibuka', 'Apa masalahnya? (dikirim ke pendaftar lewat email)',
        { min: 5, ok: 'Kirim ke pendaftar', okClass: 'btn-bad', value: 'Folder belum dibagikan. Ubah akses ke "Siapa saja yang memiliki link", lalu kirim ulang lewat halaman Musik Ritmik.',
          intro: 'Pendaftar diminta memperbaiki akses lewat halaman Musik Ritmik. Perbaikan tidak memakai kesempatan ganti musik.' });
      if (!note) return;
    }
    try { await api('console_music_check', { p_entry: e.id || e.entry_id, p_ok: ok, p_note: note }); JO.toast(ok ? 'Ditandai bisa dibuka.' : 'Ditandai tidak bisa dibuka. Email ke pendaftar masuk antrean.'); done(); }
    catch (err) { JO.toast(err.message, 'bad'); }
  }
  function teamCardConsole(T, s) {
    return `<section class="card" data-team="${T.id}"><h2>Tim ${esc(T.name)}</h2><p class="small muted" style="margin-top:-6px">${esc(s.discipline_name)} ${esc(T.level)}, ${T.members.length} pesenam. Peringkat dan publikasi di Hasil &amp; medali, tab Beregu.</p>
      <div class="tbl-wrap"><table class="tbl"><tbody>${T.members.map((m) => `<tr>
        <td><span class="bib">${esc(m.athlete_no || '')}</span> <strong>${esc(m.name)}</strong><br><span class="small muted">${esc(m.category)}</span></td>
        <td>${m.team_only ? '<span class="pill gold">khusus beregu</span>' : '<span class="pill info">juga perorangan</span>'}${m.entry_status !== 'aktif' ? ` <span class="pill bad">${esc(m.entry_status)}</span>` : ''}</td>
        <td class="small">${m.submission_id !== s.id ? `<a href="#/pendaftaran/${m.submission_id}">${esc(m.submission_code)}</a><br>${pill(m.submission_status)}` : '<span class="muted">pendaftaran ini</span>'}</td>
        ${isSuper() ? `<td class="r">${m.team_only ? '<span class="tiny muted">hapus lewat Hapus atlet</span>' : `<button class="btn btn-ghost btn-sm" data-tout="${m.athlete_id}">Keluarkan</button>`}</td>` : ''}</tr>`).join('')}
      </tbody></table></div>
      ${isSuper() && s.status !== 'dibatalkan' ? `<div class="actions"><button class="btn btn-ghost btn-sm" data-tadd>Tambah anggota</button><button class="btn btn-ghost btn-sm" data-taddonly>Tambah anggota khusus beregu</button><button class="btn btn-ghost btn-sm" data-tedit>Ubah tim</button><button class="btn btn-bad btn-sm" data-tdel>Hapus tim</button></div>` : ''}</section>`;
  }

  // =====================================================================
  //  MUSIK RITMIK
  // =====================================================================
  const muFilter = { status: 'perlu', q: '' };
  async function pageMusic(v) {
    v.innerHTML = `<h1>Musik Ritmik</h1><p class="muted">"Tidak bisa dibuka" otomatis mengirim email perbaikan ke pendaftar.</p>
      <div class="bar"><div class="field"><label class="f" for="ms">Status</label><select id="ms">
        ${[['perlu', 'Perlu tindakan'], ['', 'Semua'], ['menunggu', 'Menunggu diperiksa'], ['tidak_bisa', 'Tidak bisa dibuka'], ['belum', 'Belum ada tautan'], ['ok', 'Bisa dibuka']].map(([k, l]) => `<option value="${k}" ${muFilter.status === k ? 'selected' : ''}>${l}</option>`).join('')}</select></div>
        <div class="field" style="flex:1;min-width:200px"><label class="f" for="mq">Cari</label><input id="mq" type="search" placeholder="Nama atlet, klub, kode" value="${esc(muFilter.q)}"></div>
        <button class="btn btn-dark" id="mx">Unduh Excel</button></div><div id="list"></div>`;
    let rows = [];
    const load = async () => {
      const list = v.querySelector('#list'); loading(list);
      rows = await api('console_music', { p_filter: muFilter });
      if (!rows.length) { list.innerHTML = '<p class="empty">Tidak ada entri yang cocok.</p>'; return; }
      list.innerHTML = `<p class="small muted">${rows.length} atlet</p><div class="tbl-wrap"><table class="tbl"><thead><tr><th>Atlet</th><th>Kategori</th><th>Tautan</th><th>Status</th><th></th></tr></thead><tbody>
        ${rows.map((r) => `<tr data-e="${r.entry_id}"><td><div class="stk">${r.athlete_no ? `<span class="bib">${esc(r.athlete_no)}</span>` : ''}<b class="stk-t">${esc(r.full_name)}</b><span class="stk-s">${esc(r.club)}</span>
            <a class="stk-m" href="#/pendaftaran/${r.submission_id}">${esc(r.code)}</a>${r.payment_status !== 'lunas' ? pill(r.payment_status) : ''}</div></td>
          <td class="small">${esc(r.category)}${r.startlist_published ? '<br><span class="pill">start list terbit</span>' : ''}</td>
          <td class="small">${Object.keys(r.music || {}).length ? musicLinks(r) : '<span class="muted">–</span>'}
            ${r.music_updated_at ? `<br><span class="tiny muted">diperbarui ${dt(r.music_updated_at)}${r.music_changes ? ', ganti sudah dipakai' : ''}</span>` : ''}</td>
          <td class="small">${musicPill(r.music_status)}${r.music_note ? `<br><span style="color:var(--bad)">${esc(r.music_note)}</span>` : ''}${r.checked_by ? `<br><span class="tiny muted">${esc(r.checked_by)}, ${dt(r.music_checked_at)}</span>` : ''}</td>
          <td class="r" style="white-space:nowrap">${Object.keys(r.music || {}).length ? `${r.music_status !== 'ok' ? '<button class="btn btn-ok btn-sm" data-mc="1">Bisa dibuka</button> ' : ''}${r.music_status !== 'tidak_bisa' ? '<button class="btn btn-bad btn-sm" data-mc="0">Tidak bisa</button>' : ''}` : `<a class="btn btn-ghost btn-sm" href="${wa(r.contact_phone)}" target="_blank" rel="noopener">WA pendaftar</a>`}</td></tr>`).join('')}
        </tbody></table></div>`;
      list.querySelectorAll('[data-mc]').forEach((b) => b.onclick = () => {
        const r = rows.find((x) => x.entry_id === b.closest('tr').dataset.e);
        musicCheck(r, b.dataset.mc === '1', load);
      });
    };
    v.querySelector('#ms').onchange = (e) => { muFilter.status = e.target.value; load(); };
    let tm; v.querySelector('#mq').addEventListener('input', (e) => { clearTimeout(tm); tm = setTimeout(() => { muFilter.q = e.target.value.trim(); load(); }, 300); });
    v.querySelector('#mx').onclick = () => exportXlsx(`musik-ritmik-${new Date().toISOString().slice(0, 10)}.xlsx`, rows, [
      ['athlete_no', 'No. atlet'], ['full_name', 'Nama'], ['club', 'Klub'], ['category', 'Kategori'], ['apparatus', 'Alat', (r) => (r.apparatus || []).join(', ')],
      ['music', 'Tautan musik', (r) => (r.apparatus || []).map((ap) => appName('RG', ap) + ': ' + ((r.music || {})[ap] || '-')).join('\n')], ['music_status', 'Status', (r) => (MUSIC_ST[r.music_status] || [r.music_status])[0]], ['music_note', 'Catatan'],
      ['music_changes', 'Ganti dipakai'], ['music_updated_at', 'Diperbarui', (r) => (r.music_updated_at ? dt(r.music_updated_at) : '')],
      ['code', 'Kode pendaftaran'], ['payment_status', 'Pembayaran', (r) => ST[r.payment_status]], ['contact_name', 'Penanggung jawab'], ['contact_phone', 'WA'], ['contact_email', 'Email']]);
    await load();
  }

  // =====================================================================
  //  v12: ubah isi pendaftaran (owner & superadmin)
  //  Penanggung jawab, klub, kategori, atlet, tim beregu, tautan musik.
  // =====================================================================
  const WHY = '<label class="f" for="why" style="margin-top:10px">Alasan perubahan (tercatat di Log)</label><textarea id="why"></textarea>';
  const whyOf = (d) => d.querySelector('#why').value.trim();
  const teamLevels = (disc) => ((CATS && CATS.team_levels) || {})[disc] || [];
  const catMismatch = (c, a) => {
    const y = Number(String(a.birth_date || '').slice(0, 4));
    if ((c.gender === 'M' || c.gender === 'F') && a.gender && c.gender !== a.gender) return c.gender === 'M' ? 'khusus putra' : 'khusus putri';
    if (y && c.birth_year_min != null && y < c.birth_year_min) return `kelahiran ${c.birth_year_min} ke atas`;
    if (y && c.birth_year_max != null && y > c.birth_year_max) return `kelahiran ${c.birth_year_max} ke bawah`;
    return '';
  };
  const catOpt = (c, a) => { const mm = a ? catMismatch(c, a) : ''; return `<option value="${c.id}" data-mm="${esc(mm)}" data-type="${esc(c.entry_type)}">${esc(c.name_id)}, ${fmtRp(c.fee)}${mm ? ' (tidak sesuai: ' + esc(mm) + ')' : ''}</option>`; };
  const CONFIRM_MM = '<div id="mmbox" hidden style="margin-top:8px"><label class="check small"><input type="checkbox" id="mmok"> Tetap daftarkan walau tidak sesuai usia atau jenis kelamin kategori</label></div>';

  async function editContact(s, done) {
    const r = await dialog({ title: 'Ubah penanggung jawab', ok: 'Simpan perubahan',
      body: `<div class="grid-2">
        <div class="field"><label class="f">Nama</label><input data-k="contact_name" value="${esc(s.contact_name)}"></div>
        <div class="field"><label class="f">Peran di klub</label><select data-k="contact_role">${['pemilik', 'admin', 'pelatih', 'manajer', 'lainnya'].map((k) => `<option value="${k}" ${s.contact_role === k ? 'selected' : ''}>${esc(ROLE_CLUB[k])}</option>`).join('')}</select></div>
        <div class="field"><label class="f">Email</label><input data-k="contact_email" type="email" value="${esc(s.contact_email)}"></div>
        <div class="field"><label class="f">WhatsApp</label><input data-k="contact_phone" value="${esc(s.contact_phone)}"></div></div>
        <p class="small muted">Bila email berubah, tautan halaman status dikirim otomatis ke alamat baru.</p>${WHY}`,
      onOk: async (d) => {
        const patch = {};
        d.querySelectorAll('[data-k]').forEach((i) => { const old = s[i.dataset.k] == null ? '' : String(s[i.dataset.k]); if (i.value.trim() !== old) patch[i.dataset.k] = i.value.trim(); });
        if (!Object.keys(patch).length) return true;
        await api('console_update_contact', { p_id: s.id, p_patch: patch, p_reason: whyOf(d) });
        return true;
      } });
    if (r) { JO.toast('Penanggung jawab disimpan.'); done(); }
  }

  async function changeClub(s, done) {
    let clubs = [];
    try { clubs = (await api('console_clubs')).filter((k) => !k.merged_into && k.id !== s.club_id); } catch (e) { JO.toast(e.message, 'bad'); return; }
    clubs.sort((x, y) => x.name.localeCompare(y.name));
    let warn = [];
    const r = await dialog({ title: 'Ganti klub', ok: 'Pindahkan',
      body: `<p class="small">Pendaftaran ${esc(s.code)} dipindah ke klub lain. Klub yang belum ada ditambahkan dulu di menu Klub.</p>
        <label class="f" for="nc">Klub tujuan</label><select id="nc">${clubs.map((k) => `<option value="${k.id}">${esc(k.name)}${k.kab_kota || k.province ? ' (' + esc([k.kab_kota, k.province].filter(Boolean).join(', ')) + ')' : ''}</option>`).join('')}</select>
        <p class="note warn small" style="margin-top:10px">Syarat Ritmik Priangan diperiksa ulang, dan batas peserta per klub dihitung terhadap klub baru.</p>${WHY}`,
      onOk: async (d) => { const R = await api('console_change_club', { p_id: s.id, p_club: d.querySelector('#nc').value, p_reason: whyOf(d) }); warn = R.warnings || []; return true; } });
    if (!r) return;
    JO.toast('Klub diganti.');
    if (warn.length) await dialog({ title: 'Perlu diperiksa', ok: 'Mengerti', cancel: 'Tutup', body: `<ul class="small" style="padding-left:18px">${warn.map((w) => `<li>${esc(w)}</li>`).join('')}</ul>`, onOk: async () => true });
    done();
  }

  // pilihan kategori + pasangan + konfirmasi ketidaksesuaian, dipakai Tambah nomor dan Tambah atlet
  function wireCatPicker(d, athletesFor) {
    const sel = d.querySelector('#nc'), pb = d.querySelector('#pbox'), mb = d.querySelector('#mmbox');
    const upd = () => {
      const o = sel.selectedOptions[0]; if (!o) return;
      if (pb) pb.hidden = o.dataset.type !== 'pair';
      const a = athletesFor ? athletesFor() : null;
      let mm = o.dataset.mm;
      if (a) { const c = CATS.categories.find((x) => x.id === Number(sel.value)); mm = c ? catMismatch(c, a) : ''; }
      if (mb) { mb.hidden = !mm; mb.dataset.mm = mm || ''; }
    };
    sel.addEventListener('change', upd); upd(); return upd;
  }
  const needMmOk = (d) => { const mb = d.querySelector('#mmbox'); if (mb && !mb.hidden && !d.querySelector('#mmok').checked) throw new Error('Kategori ini tidak sesuai (' + mb.dataset.mm + '). Centang konfirmasi bila tetap ingin mendaftarkan.'); };

  async function addEntry(a, D, s, done) {
    const mine = D.entries.filter((e) => e.status !== 'dibatalkan' && e.athletes.some((x) => x.id === a.id));
    const list = CATS.categories.filter((c) => c.discipline === s.discipline && c.active && !mine.some((e) => e.category_id === c.id || e.entry_type === c.entry_type));
    if (!list.length) { JO.toast(a.full_name + ' sudah punya satu nomor perorangan dan satu nomor pasangan.', 'bad'); return; }
    const others = D.athletes.filter((x) => x.id !== a.id);
    const pr = dialog({ title: 'Tambah nomor untuk ' + a.full_name, ok: 'Tambahkan',
      body: `<label class="f" for="nc">Kategori</label><select id="nc">${list.map((c) => catOpt(c, a)).join('')}</select>
        <div id="pbox" hidden><label class="f" for="np" style="margin-top:10px">Pasangan</label><select id="np">${others.map((x) => `<option value="${x.id}">${esc(x.full_name)}</option>`).join('')}</select></div>
        ${CONFIRM_MM}
        <p class="small muted" style="margin-top:10px">Biaya nomor ditambahkan ke tagihan. Bila pendaftaran sudah lunas, selisihnya tampil di kotak Pembayaran.</p>${WHY}`,
      onOk: async (d) => {
        needMmOk(d);
        const pair = d.querySelector('#nc').selectedOptions[0].dataset.type === 'pair';
        if (pair && !others.length) throw new Error('Nomor pasangan butuh atlet kedua di pendaftaran ini. Tambahkan atletnya dulu.');
        await api('console_add_entry', { p_id: s.id, p_category: Number(d.querySelector('#nc').value), p_athletes: pair ? [a.id, d.querySelector('#np').value] : [a.id], p_reason: whyOf(d) });
        return true;
      } });
    wireCatPicker(dlg, null);   // dialog() sudah menampilkan isinya saat kembali
    const r = await pr;
    if (r) { JO.toast('Nomor ditambahkan.'); await refreshCats(); done(); }
  }

  async function removeEntry(e, done) {
    const reason = await askReason('Hapus kategori ' + e.category + '?', 'Alasan (masuk Log)', { min: 3, ok: 'Hapus kategori', okClass: 'btn-bad',
      intro: 'Nomor ini dihapus dari pendaftaran dan tagihan dihitung ulang. Untuk atlet yang batal tampil pada hari-H, gunakan Tidak tampil (DNS).' });
    if (!reason) return;
    try { await api('console_remove_entry', { p_entry: e.id, p_reason: reason }); JO.toast('Kategori dihapus.'); await refreshCats(); done(); }
    catch (err) { JO.toast(err.message, 'bad'); }
  }

  async function addAthlete(D, s, team, done) {
    const R = window.JO_REGIONS;
    const cats = CATS.categories.filter((c) => c.discipline === s.discipline && c.active);
    const form = () => ({ gender: (dlg.querySelector('[data-k="gender"]') || {}).value, birth_date: (dlg.querySelector('[data-k="birth_date"]') || {}).value });
    let R2 = null;
    const pr = dialog({ title: team ? 'Tambah anggota khusus beregu: ' + team.name : 'Tambah atlet ke ' + s.code, ok: 'Tambahkan', wide: true,
      body: `${team ? `<p class="small">Anggota khusus beregu tidak diperingkat perorangan dan biayanya sudah termasuk biaya tim. Kelompok usianya ditentukan dari tanggal lahir di ${esc(team.level)}.</p>` : ''}
        <div class="grid-2">
        <div class="field"><label class="f">Nama lengkap sesuai identitas</label><input data-k="full_name"></div>
        <div class="field"><label class="f">Tanggal lahir</label><input data-k="birth_date" type="date"></div>
        ${team ? '' : '<div class="field"><label class="f">Jenis kelamin</label><select data-k="gender"><option value="F">Putri</option><option value="M">Putra</option></select></div>'}
        <div class="field"><label class="f">Kewarganegaraan</label><select data-k="nationality"><option>WNI</option><option>WNA</option></select></div>
        <div class="field"><label class="f">Provinsi</label><select data-k="province"><option value=""></option>${R.provinces.map((p) => `<option>${esc(p)}</option>`).join('')}</select></div>
        <div class="field"><label class="f">Kabupaten/kota</label><input data-k="kab_kota" list="kabs2"><datalist id="kabs2">${R.jabar.map((k) => `<option>${esc(k)}</option>`).join('')}</datalist></div>
        <div class="field"><label class="f">Negara (untuk WNA)</label><input data-k="country"></div>
        <div class="field"><label class="f">Nama orang tua/wali</label><input data-g="name"></div>
        <div class="field"><label class="f">WhatsApp orang tua/wali</label><input data-g="phone"></div>
        <div class="field"><label class="f">Email orang tua/wali</label><input data-g="email" type="email"></div></div>
        ${team ? '' : `<label class="f" for="nc" style="margin-top:10px">Kategori</label><select id="nc">${cats.map((c) => catOpt(c, null)).join('')}</select>
          <div id="pbox" hidden><label class="f" for="np" style="margin-top:10px">Pasangan</label><select id="np">${D.athletes.map((x) => `<option value="${x.id}">${esc(x.full_name)}</option>`).join('')}</select></div>${CONFIRM_MM}`}
        <p class="note info small" style="margin-top:10px">Berkas (Akte, pas foto, BPJS) diunggah setelah ini lewat <strong>Kelola berkas</strong> pada atletnya. Email orang tua/wali dipakai sebagai tembusan AIC.</p>${WHY}`,
      onOk: async (d) => {
        const p = { guardian: {} };
        d.querySelectorAll('[data-k]').forEach((i) => { if (i.value.trim()) p[i.dataset.k] = i.value.trim(); });
        d.querySelectorAll('[data-g]').forEach((i) => { if (i.value.trim()) p.guardian[i.dataset.g] = i.value.trim(); });
        if (!p.full_name || !p.birth_date) throw new Error('Isi nama lengkap dan tanggal lahir.');
        if (team) p.team_id = team.id;
        else {
          needMmOk(d);
          p.category_id = Number(d.querySelector('#nc').value);
          if (d.querySelector('#nc').selectedOptions[0].dataset.type === 'pair') {
            if (!D.athletes.length) throw new Error('Nomor pasangan butuh atlet kedua di pendaftaran ini.');
            p.partner = d.querySelector('#np').value;
          }
        }
        R2 = await api('console_add_athlete', { p_id: s.id, p: p, p_reason: whyOf(d) });
        return true;
      } });
    if (!team) {
      const upd = wireCatPicker(dlg, form);
      dlg.querySelectorAll('[data-k="gender"],[data-k="birth_date"]').forEach((i) => i.addEventListener('change', upd));
    }
    const r = await pr;
    if (r) { if (R2 && R2.new_athlete) FP_OPEN.add(R2.new_athlete); JO.toast('Atlet ditambahkan. Unggah berkasnya lewat Kelola berkas.'); await refreshCats(); done(); }
  }

  async function teamDialog(s, T, done) {
    const lv = teamLevels(s.discipline);
    const r = await dialog({ title: T ? 'Ubah tim ' + T.name : 'Tambah tim beregu', ok: T ? 'Simpan perubahan' : 'Buat tim',
      body: `<div class="grid-2"><div class="field"><label class="f">Nama tim</label><input id="tn" value="${esc(T ? T.name : '')}"></div>
        <div class="field"><label class="f">Level</label><select id="tl">${lv.map((l) => `<option ${T && T.level === l ? 'selected' : ''}>${esc(l)}</option>`).join('')}</select></div></div>
        <p class="small muted">${T ? 'Level hanya bisa diubah saat tim belum punya anggota.' : 'Biaya beregu ditambahkan ke tagihan. Setelah tim dibuat, tambahkan anggotanya dari kartu tim.'}</p>${WHY}`,
      onOk: async (d) => { await api('console_team_save', { p_id: s.id, p_team: T ? T.id : null, p_name: d.querySelector('#tn').value.trim(), p_level: d.querySelector('#tl').value, p_reason: whyOf(d) }); return true; } });
    if (r) { JO.toast(T ? 'Tim disimpan.' : 'Tim dibuat.'); done(); }
  }
  async function teamAddMember(T, done) {
    let cand = [];
    try { cand = await api('console_team_candidates', { p_team: T.id }); } catch (e) { JO.toast(e.message, 'bad'); return; }
    if (!cand.length) { JO.toast('Tidak ada atlet klub ini di ' + T.level + ' yang belum masuk tim. Tambahkan anggota khusus beregu, atau pindahkan kategori atletnya dulu.', 'bad'); return; }
    const r = await dialog({ title: 'Tambah anggota tim ' + T.name, ok: 'Tambahkan',
      body: `<p class="small">Atlet klub ini dengan nomor perorangan di ${esc(T.level)} yang belum masuk tim.</p>
        <label class="f" for="tm">Atlet</label><select id="tm">${cand.map((c) => `<option value="${c.athlete_id}">${esc(c.name)} (${esc(c.athlete_no || '')}, ${esc(c.category)}${c.same_submission ? '' : ', ' + esc(c.code)})</option>`).join('')}</select>${WHY}`,
      onOk: async (d) => { await api('console_team_member', { p_team: T.id, p_athlete: d.querySelector('#tm').value, p_add: true, p_reason: whyOf(d) }); return true; } });
    if (r) { JO.toast('Anggota ditambahkan.'); done(); }
  }
  async function teamRemoveMember(T, m, done) {
    const reason = await askReason('Keluarkan ' + m.name + ' dari tim ' + T.name + '?', 'Alasan (masuk Log)', { min: 3, ok: 'Keluarkan', okClass: 'btn-bad',
      intro: 'Atlet tetap terdaftar di nomor perorangannya; hanya keanggotaan timnya yang dilepas.' });
    if (!reason) return;
    try { await api('console_team_member', { p_team: T.id, p_athlete: m.athlete_id, p_add: false, p_reason: reason }); JO.toast('Anggota dikeluarkan.'); done(); }
    catch (e) { JO.toast(e.message, 'bad'); }
  }
  async function teamDelete(T, done) {
    const reason = await askReason('Hapus tim ' + T.name + '?', 'Alasan (masuk Log)', { min: 3, ok: 'Hapus tim', okClass: 'btn-bad',
      intro: 'Tim dan keanggotaannya dihapus, biaya beregu dikurangi dari tagihan. Atletnya tetap terdaftar di nomor perorangan.' });
    if (!reason) return;
    try { await api('console_team_delete', { p_team: T.id, p_reason: reason }); JO.toast('Tim dihapus.'); done(); }
    catch (e) { JO.toast(e.message, 'bad'); }
  }

  async function editMusic(e, done) {
    const m = e.music || {};
    const r = await dialog({ title: 'Ubah tautan musik', ok: 'Simpan tautan', wide: true,
      body: `<p class="small">${esc(e.category)}. Perubahan oleh panitia tidak memakai jatah ganti musik klub. Kosongkan kolom untuk menghapus tautan.</p>
        ${(e.apparatus || []).map((ap) => `<div class="field"><label class="f">${esc(appName('RG', ap))}</label><input data-ap="${esc(ap)}" value="${esc(m[ap] || '')}" placeholder="https://drive.google.com/..."></div>`).join('')}${WHY}`,
      onOk: async (d) => {
        const patch = {};
        d.querySelectorAll('[data-ap]').forEach((i) => { if (i.value.trim() !== (m[i.dataset.ap] || '')) patch[i.dataset.ap] = i.value.trim(); });
        if (!Object.keys(patch).length) return true;
        await api('console_set_music', { p_entry: e.id, p_music: patch, p_reason: whyOf(d) });
        return true;
      } });
    if (r) { JO.toast('Tautan musik disimpan.'); done(); }
  }

  async function editAthlete(a, done) {
    const R = window.JO_REGIONS;
    const r = await dialog({ title: 'Ubah data ' + a.full_name, ok: 'Simpan perubahan',
      body: `<div class="grid-2">
        <div class="field"><label class="f">Nama lengkap</label><input data-k="full_name" value="${esc(a.full_name)}"></div>
        <div class="field"><label class="f">Tanggal lahir</label><input data-k="birth_date" type="date" value="${esc(a.birth_date)}"></div>
        <div class="field"><label class="f">Jenis kelamin</label><select data-k="gender"><option value="M" ${a.gender === 'M' ? 'selected' : ''}>Putra</option><option value="F" ${a.gender === 'F' ? 'selected' : ''}>Putri</option></select></div>
        <div class="field"><label class="f">Kewarganegaraan</label><select data-k="nationality"><option ${a.nationality === 'WNI' ? 'selected' : ''}>WNI</option><option ${a.nationality === 'WNA' ? 'selected' : ''}>WNA</option></select></div>
        <div class="field"><label class="f">Provinsi</label><select data-k="province"><option value=""></option>${R.provinces.map((p) => `<option ${p === a.province ? 'selected' : ''}>${esc(p)}</option>`).join('')}</select></div>
        <div class="field"><label class="f">Kabupaten/kota</label><input data-k="kab_kota" value="${esc(a.kab_kota || '')}" list="kabs"><datalist id="kabs">${R.jabar.map((k) => `<option>${esc(k)}</option>`).join('')}</datalist></div>
        <div class="field"><label class="f">Negara</label><input data-k="country" value="${esc(a.country || '')}"></div>
        <div class="field"><label class="f">Nama orang tua/wali</label><input data-k="guardian_name" value="${esc(a.guardian_name || '')}"></div>
        <div class="field"><label class="f">WhatsApp orang tua/wali</label><input data-k="guardian_phone" value="${esc(a.guardian_phone || '')}"></div>
        <div class="field"><label class="f">Email orang tua/wali</label><input data-k="guardian_email" value="${esc(a.guardian_email || '')}"></div></div>
        <label class="f" for="why">Alasan perubahan (tercatat di log)</label><textarea id="why"></textarea>`,
      onOk: async (d) => {
        const patch = {};
        d.querySelectorAll('[data-k]').forEach((i) => { const k = i.dataset.k; const old = a[k] == null ? '' : String(a[k]); if (i.value !== old) patch[k] = i.value; });
        if (!Object.keys(patch).length) return true;
        await api('console_update_athlete', { p_athlete: a.id, p_patch: patch, p_reason: d.querySelector('#why').value.trim() });
        return true;
      } });
    if (r) { JO.toast('Data atlet disimpan.'); done(); }
  }
  async function moveEntry(e, disc, done, aths) {
    const cur = CATS.categories.find((c) => c.id === e.category_id);
    const list = CATS.categories.filter((c) => c.discipline === disc && c.entry_type === cur.entry_type && c.id !== cur.id);
    const r = await dialog({ title: 'Pindah kategori', ok: 'Pindahkan',
      body: `<p class="small">Dari <strong>${esc(cur.name_id)}</strong>. Gunakan untuk penggabungan kategori dengan kurang dari 3 peserta, atau koreksi kesalahan pilih kategori.</p>
        <label class="f" for="tc">Ke kategori</label><select id="tc">${list.map((c) => { const mm = (aths || []).filter((a) => e.athletes.some((x) => x.id === a.id)).map((a) => catMismatch(c, a)).filter(Boolean)[0]; return `<option value="${c.id}">${esc(c.name_id)} (${c.registered} terdaftar${c.fee !== cur.fee && !e.team_only ? ', biaya ' + fmtRp(c.fee) : ''})${mm ? ' · tidak sesuai: ' + esc(mm) : ''}</option>`; }).join('')}</select>
        <p class="small muted">Biaya mengikuti kategori baru. Kategori bertanda "tidak sesuai" tetap bisa dipilih, mis. untuk penggabungan.</p>
        <label class="f" for="why" style="margin-top:10px">Alasan</label><textarea id="why" placeholder="Mis. digabung karena peserta kurang dari 3"></textarea>`,
      onOk: async (d) => { await api('console_move_entry', { p_entry: e.id, p_category: Number(d.querySelector('#tc').value), p_reason: d.querySelector('#why').value.trim() }); return true; } });
    if (r) { JO.toast('Entri dipindahkan.'); await refreshCats(); done(); }
  }

  // =====================================================================
  //  DATA ATLET
  // =====================================================================
  // =====================================================================
  //  PENDAFTARAN MASSAL (kode akses per klub, min. 30 atlet)
  // =====================================================================
  const waNum = (p) => { let d = String(p || '').replace(/\D/g, ''); if (d.startsWith('0')) d = '62' + d.slice(1); return d; };
  const waHref = (p, text) => `https://wa.me/${waNum(p)}?text=${encodeURIComponent(text)}`;
  const bulkLeft = (iso) => { const ms = new Date(iso) - Date.now(); if (ms <= 0) return 'berakhir'; const h = Math.floor(ms / 36e5), d = Math.floor(h / 24); return d >= 1 ? `sisa ${d} hari ${h % 24} jam` : `sisa ${h} jam`; };
  const bulkPortal = () => location.origin + '/massal.html';
  function bulkCodeMsg(it, code) {
    return `Halo${it.req_name ? ' ' + it.req_name : ''}, berikut kode akses Pendaftaran Massal Jabar Open 2026 untuk ${it.label}:\n\n${code}\n\n`
      + `Buka ${bulkPortal()} lalu masukkan kode di atas. Kode berlaku 7 hari sejak pertama kali dibuka (paling lambat 30 November 2026), `
      + 'dipakai bersama pemilik dan maksimal 2 kolaborator. Mohon tidak dibagikan ke pihak lain. Terima kasih.';
  }
  async function showBulkCode(it, code, title) {
    await dialog({ title, ok: 'Selesai', cancel: '',
      body: `<p>Kode untuk <b>${esc(it.label)}</b> (${esc(it.code_label)}). Kode hanya tampil sekali.</p>
        <p class="code" style="font-size:1.4rem;letter-spacing:.08em;margin:10px 0"><b>${esc(code)}</b></p>
        <div class="actions"><button type="button" class="btn btn-ghost btn-sm" id="cp">Salin kode</button>
        ${it.req_phone ? `<a class="btn btn-ok btn-sm" target="_blank" rel="noopener" href="${esc(waHref(it.req_phone, bulkCodeMsg(it, code)))}">Kirim lewat WhatsApp ke ${esc(it.req_name || it.req_phone)}</a>` : ''}</div>
        <p class="tiny muted" style="margin-top:10px">Pesan WhatsApp berisi kode, tautan portal, dan masa berlaku.</p>`,
      onOk: () => true });
  }
  function bulkDlgBind() {
    const cp = dlg.querySelector('#cp');
    if (cp) cp.onclick = () => { const c = dlg.querySelector('.code b').textContent; navigator.clipboard && navigator.clipboard.writeText(c); JO.toast('Kode disalin.'); };
  }
  async function bulkDelete(it, done) {
    const reason = await askReason(`Hapus ${it.code_label} (${it.club || it.label}) permanen?`, 'Alasan penghapusan (masuk Log)', { min: 3, ok: 'Hapus permanen', okClass: 'btn-bad',
      intro: `Kode akses, lembar ${it.rows} atlet, batch, bukti transfer, dan semua dokumen yang diunggah lewat kode ini dihapus dan tidak bisa dikembalikan. Bila kode ini sudah menghasilkan pendaftaran, hapus dulu pendaftarannya di menu Pendaftaran.` });
    if (!reason) return;
    try { const r = await api('console_bulk_delete', { p_id: it.id, p_reason: reason }); await removeFiles(r.files, it.code_label); JO.toast('Kode massal dihapus.'); done(); }
    catch (e) { JO.toast(e.message, 'bad'); }
  }
  let BULK_TAB = 'proses';
  let BULK_KIND = 'massal';
  const bulkKind = (it) => (/-MS-/.test(it.code_label || '') ? 'massal' : 'susulan');
  const BKIND = { atlet_ditarik: 'Atlet ditarik', baris_dihapus: 'Baris draf dihapus', batch_dibatalkan: 'Batch dibatalkan' };
  // Tandai selesai (label saja): tampilkan yang masih terbuka sebagai peringatan, tetap boleh ditandai.
  async function bulkComplete(it, done, after) {
    if (!it) return;
    const name = esc(it.club || it.label);
    if (!done) {
      const r = await dialog({ title: 'Batalkan tanda selesai?', ok: 'Kembalikan ke Dalam proses',
        body: `<p><b>${name}</b> dipindah kembali ke tab Dalam proses.</p>`, onOk: () => api('console_bulk_complete', { p_id: it.id, p_done: false, p_note: null }) });
      if (r) { JO.toast('Dikembalikan ke Dalam proses.'); after && after(); }
      return;
    }
    const open = [];
    if (!it.opened_at) open.push('Kode belum pernah dibuka klub');
    if (it.rows - it.rows_sent > 0) open.push(`${it.rows - it.rows_sent} atlet di lembar belum dikirim`);
    if (it.to_verify) open.push(`${it.to_verify} bukti transfer menunggu verifikasi`);
    if (it.unpaid_batches) open.push(`${it.unpaid_batches} batch belum lunas`);
    if (it.docs_pending) open.push(`${it.docs_pending} atlet dokumennya belum diperiksa`);
    const r = await dialog({ title: 'Tandai selesai: ' + (it.club || it.label), ok: 'Tandai selesai', okClass: 'btn-ok',
      body: `${open.length ? `<div class="note warn small"><b>Masih ada yang terbuka:</b><ul style="margin:6px 0 0 18px;padding:0">${open.map((x) => `<li>${esc(x)}</li>`).join('')}</ul><p style="margin:6px 0 0">Tetap bisa ditandai selesai.</p></div>`
          : '<p class="note ok small">Semua batch lunas, tidak ada transfer yang menunggu, dan dokumen sudah diperiksa.</p>'}
        <p class="small">Hanya label: kode akses klub tetap bisa dipakai untuk membayar, mengunggah bukti, dan dokumen.</p>
        <div class="field"><label class="f" for="bcn">Catatan (opsional)</label><input id="bcn" maxlength="200" placeholder="mis. dicek bersama Inda, semua lengkap"></div>`,
      onOk: (d) => api('console_bulk_complete', { p_id: it.id, p_done: true, p_note: d.querySelector('#bcn').value }) });
    if (r) { JO.toast('Ditandai selesai.'); after && after(); }
  }
  let BULK_CACHE = null;
  async function pageBulk(v, rest, cached) {
    if (rest && rest[0]) return pageBulkDetail(v, rest[0]);
    const L = cached && BULK_CACHE ? BULK_CACHE : (BULK_CACHE = await api('console_bulk_list'));
    const kind = BULK_KIND === 'susulan' ? 'susulan' : 'massal';
    const nKind = { massal: L.items.filter((x) => bulkKind(x) === 'massal').length, susulan: L.items.filter((x) => bulkKind(x) === 'susulan').length };
    const all = L.items.filter((x) => bulkKind(x) === kind);
    const done = all.filter((x) => x.completed_at), proc = all.filter((x) => !x.completed_at);
    const tab = BULK_TAB === 'selesai' ? 'selesai' : 'proses';
    const items = tab === 'selesai' ? done : proc;
    const st = (it) => it.status === 'dicabut' ? '<span class="pill bad">Kode dicabut</span>'
      : !it.opened_at ? '<span class="pill">Belum dibuka</span>'
      : it.locked ? '<span class="pill">Masa pengisian berakhir</span>' : `<span class="pill info">${esc(bulkLeft(it.expires_at))}</span>`;
    v.innerHTML = `<div class="row page-act" style="justify-content:space-between;align-items:center;gap:12px 20px"><div><h1>${kind === 'massal' ? 'Pendaftaran massal' : 'Pendaftaran susulan'}</h1>
        <p class="muted">${kind === 'massal' ? 'Satu kode untuk satu klub.' : 'Lembar susulan dan pemulihan, satu kode untuk satu klub.'} ${L.manager ? '' : 'Hanya Inda dan owner yang bisa membuat kode dan memverifikasi transfer.'}</p></div>
        ${L.manager && kind === 'massal' ? '<button class="btn btn-primary" id="new">+ Buat kode akses</button>' : ''}</div>
      <div class="ms-kind" role="tablist" aria-label="Jenis lembar"><button role="tab" data-kind="massal" aria-selected="${kind === 'massal'}">Massal <b>${nKind.massal}</b></button><button role="tab" data-kind="susulan" aria-selected="${kind === 'susulan'}">Susulan <b>${nKind.susulan}</b></button></div>
      ${all.length ? `<div class="ms-tabs" role="tablist" aria-label="Status pendaftaran massal">
          <button role="tab" data-tab="proses" aria-selected="${tab === 'proses'}">Dalam proses <b>${proc.length}</b></button>
          <button role="tab" data-tab="selesai" aria-selected="${tab === 'selesai'}"><span class="ms-dot" aria-hidden="true"></span>Selesai <b>${done.length}</b></button>
        </div>` : ''}
      ${!all.length ? '' : !items.length ? `<p class="empty ms-empty">${tab === 'selesai' ? 'Belum ada pendaftaran massal yang ditandai selesai. Tandai dari tab Dalam proses setelah semua batch lunas dan dokumen diperiksa.' : 'Semua pendaftaran massal sudah ditandai selesai.'}</p>`
        : `<div class="tbl-wrap ms-tblw ${tab === 'selesai' ? 'is-done' : ''}"><table class="tbl"><thead><tr><th>Klub</th><th>Pengisi</th><th>Masa pengisian</th><th class="r">Atlet</th><th class="r">Tagihan</th><th>Perlu tindakan</th><th></th></tr></thead><tbody>
        ${items.map((it) => `<tr class="click ${it.completed_at ? 'ms-done' : ''}" data-id="${it.id}">
          <td><div class="stk"><span class="stk-k">${esc(it.code_label)}${/-PL-/.test(it.code_label || '') ? ' · pemulihan' : ''}</span><b class="stk-t">${esc(it.club || it.label)}</b><span class="stk-m">kode …${esc(it.code_hint || '')}</span>
            ${it.completed_at ? `<span class="stk-m"><span class="pill ok">Selesai</span> ${dt(it.completed_at)}${it.completed_by ? ' · ' + esc(it.completed_by) : ''}</span>` : ''}</div></td>
          <td class="small">${esc(it.owner_name || it.req_name || '–')}${(it.collaborators || []).length ? `<br><span class="tiny muted">+ ${it.collaborators.map((c) => esc(c.name)).join(', ')}</span>` : ''}</td>
          <td>${st(it)}${it.extended_days ? `<br><span class="tiny muted">diperpanjang ${it.extended_days} hari</span>` : ''}</td>
          <td class="r num">${it.rows_sent}/${it.rows}<br><span class="tiny muted">terkirim/diisi</span></td>
          <td class="r num">${fmtRp(it.paid)}<br><span class="tiny muted">dari ${fmtRp(it.billed)}</span></td>
          <td>${it.to_verify ? `<span class="pill warn">${it.to_verify} transfer perlu diverifikasi</span> ` : ''}${it.overdue ? `<span class="pill bad">${it.overdue} batch lewat batas bayar</span> ` : ''}${it.docs_incomplete ? `<span class="pill warn">berkas ${it.docs_incomplete} atlet belum lengkap</span> ` : ''}${(it.over_quota || []).length ? `<span class="pill warn" title="${esc(it.over_quota.map((q) => q.category + ' ' + q.n + '/' + q.max).join(', '))}">melebihi kuota klub</span>` : ''}${!it.to_verify && !it.overdue && !it.docs_incomplete && !(it.over_quota || []).length ? '<span class="tiny muted">–</span>' : ''}</td>
          <td class="r ms-acts">${it.completed_at ? `<button class="btn btn-ghost btn-sm" data-undone="${it.id}">Batalkan selesai</button>` : `<button class="btn btn-ok btn-sm" data-done="${it.id}">Tandai selesai</button>`}${L.manager ? ` <button class="btn btn-ghost btn-sm" data-del="${it.id}" title="Hapus kode dan datanya">Hapus</button>` : ''}</td></tr>`).join('')}
        </tbody></table></div>`}
      ${all.length ? '' : kind === 'susulan' ? '<p class="empty">Belum ada lembar susulan.</p>' : '<p class="empty">Belum ada kode akses. Klub meminta kode lewat WhatsApp Inda dari halaman pendaftaran massal.</p>'}`;
    labelTables(v);
    v.querySelectorAll('tr[data-id]').forEach((tr) => tr.onclick = (e) => { if (e.target.closest('[data-del],[data-done],[data-undone]')) return; location.hash = '#/massal/' + tr.dataset.id; });
    v.querySelectorAll('[data-tab]').forEach((b) => b.onclick = () => { BULK_TAB = b.dataset.tab; pageBulk(v, null, true); });
    v.querySelectorAll('[data-kind]').forEach((b) => b.onclick = () => { BULK_KIND = b.dataset.kind; BULK_TAB = 'proses'; pageBulk(v, null, true); });
    v.querySelectorAll('[data-done]').forEach((b) => b.onclick = (e) => { e.stopPropagation(); bulkComplete(L.items.find((x) => x.id === b.dataset.done), true, () => pageBulk(v)); });
    v.querySelectorAll('[data-undone]').forEach((b) => b.onclick = (e) => { e.stopPropagation(); bulkComplete(L.items.find((x) => x.id === b.dataset.undone), false, () => pageBulk(v)); });
    v.querySelectorAll('[data-del]').forEach((bt) => bt.onclick = (e) => { e.stopPropagation(); bulkDelete(L.items.find((x) => x.id === bt.dataset.del), () => pageBulk(v)); });
    const nb = v.querySelector('#new');
    if (nb) nb.onclick = async () => {
      const r = await dialog({ title: 'Buat kode akses pendaftaran massal', ok: 'Buat kode',
        body: `<div class="field"><label class="f" for="bl">Nama klub</label><input id="bl" required></div>
          <div class="field"><label class="f" for="bn">Nama peminta</label><input id="bn"></div>
          <div class="field"><label class="f" for="bp">WhatsApp peminta</label><input id="bp" inputmode="tel" placeholder="08..."></div>
          <div class="field"><label class="f" for="bt">Catatan (opsional)</label><input id="bt" placeholder="mis. perkiraan 150 atlet Ritmik"></div>`,
        onOk: (d) => api('console_bulk_create', { p: { label: d.querySelector('#bl').value, req_name: d.querySelector('#bn').value, req_phone: d.querySelector('#bp').value, note: d.querySelector('#bt').value } }) });
      if (!r) return;
      const pr = showBulkCode(r.item, r.code, 'Kode akses dibuat'); bulkDlgBind(); await pr;
      pageBulk(v);
    };
  }


  // Bukti transfer massal yang dikirim klub langsung ke Inda: diunggah panitia atas nama klub, lalu (opsional) langsung ditandai cocok
  async function bulkAddPayDlg(batchId, onDone) {
    let bt;
    try { bt = await api('console_bulk_batch_brief', { p_batch: batchId }); } catch (e) { return JO.toast(e.message, 'bad'); }
    if (!bt.manager) return JO.toast('Hanya Inda (Finance Manager) dan owner yang bisa mencatat bukti transfer pendaftaran massal.', 'bad');
    if (bt.status !== 'menunggu') return JO.toast('Batch ' + bt.code + ' sudah ' + bt.status + '.', 'bad');
    const sisa = Math.max(0, bt.total - bt.paid_verified - bt.paid_pending);
    const today = new Date(Date.now() + 7 * 3600e3).toISOString().slice(0, 10);
    const r = await dialog({ title: 'Tambah bukti transfer ' + bt.code, ok: 'Simpan bukti',
      body: `<p class="small">${esc(bt.club || '')} · tagihan <b>${fmtRp(bt.total)}</b> · terverifikasi ${fmtRp(bt.paid_verified)}${bt.paid_pending ? ` · menunggu ${fmtRp(bt.paid_pending)}` : ''}</p>
        <p class="small muted">Untuk bukti yang dikirim klub langsung ke Inda (mis. lewat WhatsApp). Tercatat atas nama Anda di riwayat batch.</p>
        <div class="field"><label class="f" for="pa">Nominal transfer (Rp)</label><input id="pa" inputmode="numeric" value="${sisa || ''}"></div>
        <div class="field"><label class="f" for="pd">Tanggal transfer</label><input id="pd" type="date" value="${today}" max="${today}"></div>
        <div class="field"><label class="f" for="pf">Bukti transfer (JPG, PNG, atau PDF)</label><input id="pf" type="file" accept="image/jpeg,image/png,image/webp,application/pdf"></div>
        <div class="field"><label class="f" for="pn">Keterangan (opsional)</label><input id="pn" placeholder="mis. dikirim ke WA Inda 19 Nov, a.n. pengirim Ayub"></div>
        <label class="check"><input type="checkbox" id="pv" checked><span>Langsung tandai <b>cocok</b> (nominal sudah dicek di mutasi Mandiri). Bila total cocok sudah mencapai tagihan, batch otomatis lunas dan AIC dikirim.</span></label>`,
      onOk: async (d) => {
        const amount = Number(d.querySelector('#pa').value.replace(/\D/g, '')); const date = d.querySelector('#pd').value; const file = d.querySelector('#pf').files[0];
        if (!amount) throw new Error('Isi nominal transfer.');
        if (!date) throw new Error('Isi tanggal transfer.');
        if (!file) throw new Error('Pilih file bukti transfer.');
        const up = await JO.uploadFile('bukti', file);
        return api('console_bulk_add_payment', { p_batch: bt.id, p_amount: amount, p_date: date, p_path: up.path, p_note: d.querySelector('#pn').value, p_verify: d.querySelector('#pv').checked });
      } });
    if (!r) return;
    const nb = (r.batch_list || []).find((x) => x.id === bt.id);
    JO.toast(nb && nb.status === 'lunas' ? `Bukti tersimpan. ${bt.code} lunas, AIC dikirim.` : 'Bukti transfer tersimpan.');
    if (onDone) onDone();
  }
  // ---------- kendali penuh pendaftaran massal (18 Nov 2026) ----------
  const PROVS = () => ((window.JO_REGIONS || {}).provinces || []);
  const dtIn = (d) => { if (!d) return ''; const x = new Date(d); const p = (n) => String(n).padStart(2, '0');
    return `${x.getFullYear()}-${p(x.getMonth() + 1)}-${p(x.getDate())}T${p(x.getHours())}:${p(x.getMinutes())}`; };
  const dtOut = (v) => { if (!v) throw new Error('Pilih tanggal dan jam.'); return new Date(v).toISOString(); };
  function bulkAdminBind(v, B, id, reload) {
    if (!B.admin) return;
    const on = (sel, fn) => { const el = v.querySelector(sel); if (el) el.onclick = fn; };
    const done = (msg) => (r) => { if (r) { JO.toast(msg); reload(); } };
    on('#setexp', async () => done('Masa pengisian diatur.')(await dialog({ title: 'Atur masa pengisian', ok: 'Simpan',
      body: `<p class="small">Klub bisa mengisi dan mengirim batch sampai waktu ini. Paling lambat ${dt(B.deadline)}.</p>
        <div class="field"><label class="f" for="xd">Sampai</label><input id="xd" type="datetime-local" value="${dtIn(B.expires_at)}" max="${dtIn(B.deadline)}"></div>`,
      onOk: (d) => api('console_bulk_set_expiry', { p_id: id, p_until: dtOut(d.querySelector('#xd').value) }) })));
    on('#files', async () => done('Perpanjangan berkas disimpan.')(await dialog({ title: 'Perpanjangan berkas', ok: 'Simpan',
      body: `<p class="small">Klub bisa mengunggah berkas susulan untuk atlet yang <b>sudah dikirim</b> sampai waktu ini, walau masa pengisian sudah berakhir. Data atlet tetap terkunci. Paling lambat ${dt(B.event_start)}.</p>
        <div class="field"><label class="f" for="fd">Sampai</label><input id="fd" type="datetime-local" value="${dtIn(B.files_until || B.deadline)}" max="${dtIn(B.event_start)}"></div>`,
      onOk: (d) => api('console_bulk_files', { p_id: id, p_until: dtOut(d.querySelector('#fd').value) }) })));
    on('#filesoff', async () => done('Perpanjangan berkas ditutup.')(await dialog({ title: 'Tutup perpanjangan berkas?', ok: 'Tutup', okClass: 'btn-bad',
      body: '<p>Klub tidak bisa lagi mengunggah berkas susulan (kecuali masa pengisian masih berjalan).</p>',
      onOk: () => api('console_bulk_files', { p_id: id, p_until: null }) })));
    on('#people', async () => {
      const C = (B.collaborators || []).concat([{}, {}]).slice(0, 2);
      done('Pengisi diubah.')(await dialog({ title: 'Pemilik & kolaborator', ok: 'Simpan', wide: true,
        body: `<div class="grid2" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(200px,1fr));gap:10px">
          <div class="field"><label class="f" for="pn">Nama pemilik</label><input id="pn" value="${esc(B.owner_name || '')}"></div>
          <div class="field"><label class="f" for="pp">WhatsApp</label><input id="pp" inputmode="tel" value="${esc(B.owner_phone || '')}"></div>
          <div class="field"><label class="f" for="pe">Email</label><input id="pe" type="email" value="${esc(B.owner_email || '')}"></div>
          <div class="field"><label class="f" for="pr">Peran</label><select id="pr">${[['pemilik', 'Pemilik klub'], ['admin', 'Admin klub'], ['pelatih', 'Pelatih'], ['manajer', 'Manajer / official'], ['lainnya', 'Lainnya']].map(([k, l]) => `<option value="${k}" ${k === B.owner_role ? 'selected' : ''}>${l}</option>`).join('')}</select></div></div>
          ${C.map((c, i) => `<div class="grid2" style="display:grid;grid-template-columns:1fr 1fr;gap:10px"><div class="field"><label class="f">Kolaborator ${i + 1}</label><input data-cn="${i}" data-id="${esc(c.id || '')}" value="${esc(c.name || '')}" placeholder="kosongkan bila tidak ada"></div>
            <div class="field"><label class="f">WhatsApp</label><input data-cp="${i}" inputmode="tel" value="${esc(c.phone || '')}"></div></div>`).join('')}
          <p class="small muted">Kolaborator yang dihapus tidak bisa lagi masuk ke lembar.</p>
          <label class="f" for="prs">Alasan (masuk Riwayat)</label><textarea id="prs" placeholder="mis. pelatih berganti, permintaan pemilik klub"></textarea>`,
        onOk: (d) => api('console_bulk_people', { p_id: id, p_reason: d.querySelector('#prs').value, p: {
          name: d.querySelector('#pn').value, phone: d.querySelector('#pp').value, email: d.querySelector('#pe').value, role: d.querySelector('#pr').value,
          collaborators: [0, 1].map((i) => ({ id: d.querySelector(`[data-cn="${i}"]`).dataset.id, name: d.querySelector(`[data-cn="${i}"]`).value, phone: d.querySelector(`[data-cp="${i}"]`).value })) } }) }));
    });
    on('#cfg', async () => { const S = B.settings || {};
      done('Pengaturan kode disimpan.')(await dialog({ title: 'Pengaturan kode ' + B.code_label, ok: 'Simpan',
        body: `<p class="small muted">Kosongkan untuk memakai nilai bawaan.</p>
          <div class="field"><label class="f" for="cmin">Batch pertama minimal (atlet)</label><input id="cmin" type="number" min="1" max="250" value="${S.min || ''}" placeholder="bawaan ${B.cfg.min}"></div>
          <div class="field"><label class="f" for="cmax">Maksimal baris lembar</label><input id="cmax" type="number" min="1" max="250" value="${S.max || ''}" placeholder="bawaan ${B.cfg.max}"></div>
          <div class="field"><label class="f" for="cpay">Batas bayar batch baru (jam)</label><input id="cpay" type="number" min="1" max="336" value="${S.pay_hours || ''}" placeholder="bawaan 48"></div>`,
        onOk: (d) => api('console_bulk_settings', { p_id: id, p: { min: d.querySelector('#cmin').value, max: d.querySelector('#cmax').value, pay_hours: d.querySelector('#cpay').value } }) })); });
    on('#addrow', () => { const used = B.sheet.map((r) => r.row_no); let no = 1; while (used.includes(no)) no++; bulkRowEditor(B, { row_no: no, data: { nationality: 'WNI', docs: {} } }, true, reload); });
    v.querySelectorAll('[data-redit]').forEach((b) => b.onclick = () => {
      const row = B.sheet.find((x) => x.row_no === Number(b.dataset.redit));
      if (row.batch) return bulkFilesDlg(row, reload, b);
      bulkRowEditor(B, row, false, reload);
    });
    v.querySelectorAll('[data-unlock]').forEach((b) => b.onclick = async () => {
      const row = B.sheet.find((x) => x.row_no === Number(b.dataset.unlock)); const bat = B.batch_list.find((x) => x.code === row.batch);
      const r = await dialog({ title: 'Buka kembali ' + (row.data.full_name || 'baris ' + row.row_no) + '?', ok: 'Buka kembali', okClass: 'btn-bad',
        body: `<p>Atlet dikeluarkan dari ${esc(row.batch)} dan barisnya kembali menjadi <b>draf</b> agar klub (atau panitia) bisa memperbaiki data, lalu mengirimnya lagi di batch baru.</p>
          ${bat && bat.status === 'lunas' ? '<p class="note warn small">Batch sudah lunas: biaya atlet ini dicatat sebagai dana yang perlu dikembalikan, atau dipakai untuk batch berikutnya.</p>' : '<p class="small muted">Tagihan batch dihitung ulang.</p>'}
          <label class="f" for="ulr">Alasan (masuk Riwayat)</label><textarea id="ulr" placeholder="mis. salah tanggal lahir, disetujui TD"></textarea>`,
        onOk: (d) => api('console_bulk_unlock_row', { p_id: id, p_row: row.row_no, p_reason: d.querySelector('#ulr').value }) });
      if (r) { JO.toast(r.refund ? `Dibuka kembali. ${fmtRp(r.refund)} dicatat perlu dikembalikan.` : 'Baris kembali menjadi draf.'); reload(); }
    });
    v.querySelectorAll('[data-dueat]').forEach((b) => b.onclick = async () => { const bt = B.batch_list.find((x) => x.id === b.dataset.dueat);
      done('Batas bayar diatur.')(await dialog({ title: 'Batas bayar ' + bt.code, ok: 'Simpan',
        body: `<div class="field"><label class="f" for="bd">Bayar paling lambat</label><input id="bd" type="datetime-local" value="${dtIn(bt.due_at)}"></div>`,
        onOk: (d) => api('console_bulk_due_at', { p_batch: bt.id, p_until: dtOut(d.querySelector('#bd').value) }) })); });
    v.querySelectorAll('[data-markpaid]').forEach((b) => b.onclick = async () => { const bt = B.batch_list.find((x) => x.id === b.dataset.markpaid);
      done('Batch ditandai lunas. AIC dikirim.')(await dialog({ title: 'Tandai ' + bt.code + ' lunas?', ok: 'Tandai lunas', okClass: 'btn-ok',
        body: `<p>Seluruh tagihan <b>${fmtRp(bt.total)}</b> dianggap lunas tanpa mencocokkan bukti transfer di portal (mis. dibayar tunai atau satu transfer gabungan). AIC semua atlet batch ini diterbitkan dan dikirim.</p>
          <label class="f" for="mpn">Keterangan pembayaran (masuk Log)</label><textarea id="mpn" placeholder="mis. tunai ke Inda 20 Nov, dicek di mutasi Mandiri 21 Nov"></textarea>`,
        onOk: (d) => api('console_bulk_mark_paid', { p_batch: bt.id, p_note: d.querySelector('#mpn').value }) })); });
  }
  function bulkFilesDlg(row, reload, btn) {
    if (!row.data.athlete_id) return JO.toast('Data atlet baris ini belum terhubung. Muat ulang halaman.', 'bad');
    const tr = btn.closest('tr'); const nx = tr.nextElementSibling;
    if (nx && nx.classList.contains('bfp-row')) { nx.remove(); return; }
    const cols = tr.children.length;
    tr.insertAdjacentHTML('afterend', `<tr class="bfp-row"><td colspan="${cols}"><p class="small muted" style="margin:4px 0 8px">Berkas ${esc(row.data.full_name || '')} (${esc(row.batch)}). Data atlet diubah di halaman Pendaftaran; di sini hanya berkas. Setelah lengkap, tekan Kirim ulang AIC batch.</p><div class="bfp"></div></td></tr>`);
    filePanel(tr.nextElementSibling.querySelector('.bfp'), row.data.athlete_id, null);
  }
  function bulkRowEditor(B, row, isNew, reload) {
    const d = JSON.parse(JSON.stringify(row.data || {})); d.docs = d.docs || {};
    let thumb;
    const DOCL = { akte: 'Akte Kelahiran', ktp: 'KTP', ijazah: 'Ijazah', bpjs: 'BPJS', passport: 'Paspor', photo: 'Pas foto' };
    const cats = (disc) => (CATS.categories || []).filter((c) => c.discipline === disc && c.active);
    const opt = (list, v) => list.map(([k, l]) => `<option value="${esc(k)}" ${String(k) === String(v == null ? '' : v) ? 'selected' : ''}>${esc(l)}</option>`).join('');
    const f = (id, label, inner) => `<div class="field"><label class="f" for="${id}">${label}</label>${inner}</div>`;
    const docsHtml = () => Object.keys(DOCL).map((k) => `<button type="button" class="btn btn-ghost btn-sm" data-up="${k}">${d.docs[k] ? '✓ ' : ''}${DOCL[k]}</button>`).join(' ');
    const p = dialog({ title: (isNew ? 'Tambah baris ' : 'Ubah baris ') + String(row.row_no).padStart(3, '0'), ok: 'Simpan baris', wide: true,
      body: `<p class="small muted">Baris draf di lembar klub. Klub tetap yang mengirim batch (atau panitia membantu lewat portal klub). Aturan kategori diperiksa saat batch dikirim.</p>
        <div style="display:grid;grid-template-columns:repeat(auto-fit,minmax(190px,1fr));gap:10px">
        ${f('re_no', 'No. baris', `<input id="re_no" type="number" min="1" max="250" value="${row.row_no}" ${isNew ? '' : 'disabled'}>`)}
        ${f('re_name', 'Nama lengkap', `<input id="re_name" value="${esc(d.full_name || '')}">`)}
        ${f('re_g', 'L/P', `<select id="re_g">${opt([['', '–'], ['M', 'L'], ['F', 'P']], d.gender)}</select>`)}
        ${f('re_bd', 'Tanggal lahir', `<input id="re_bd" type="date" value="${esc(d.birth_date || '')}">`)}
        ${f('re_nat', 'WNI/WNA', `<select id="re_nat">${opt([['WNI', 'WNI'], ['WNA', 'WNA']], d.nationality || 'WNI')}</select>`)}
        ${f('re_prov', 'Provinsi (WNI) / negara (WNA)', d.nationality === 'WNA' ? `<input id="re_prov" value="${esc(d.country || '')}">` : `<select id="re_prov"><option value=""></option>${opt(PROVS().map((x) => [x, x]), d.province)}</select>`)}
        ${f('re_kab', 'Kab/kota', `<input id="re_kab" value="${esc(d.kab_kota || '')}">`)}
        ${f('re_disc', 'Disiplin', `<select id="re_disc">${opt([['', 'Pilih']].concat(Object.entries(DN)), d.discipline)}</select>`)}
        ${f('re_cat', 'Kategori', `<select id="re_cat"></select>`)}
        ${f('re_team', 'Nama tim (Artistik Putri)', `<input id="re_team" value="${esc(d.team_name || '')}">`)}
        ${f('re_gn', 'Orang tua/wali', `<input id="re_gn" value="${esc(d.g_name || '')}">`)}
        ${f('re_gr', 'Hubungan', `<input id="re_gr" value="${esc(d.g_relation || '')}">`)}
        ${f('re_gp', 'WA orang tua/wali', `<input id="re_gp" inputmode="tel" value="${esc(d.g_phone || '')}">`)}
        ${f('re_ge', 'Email orang tua/wali', `<input id="re_ge" type="email" value="${esc(d.g_email || '')}">`)}
        </div>
        <p class="f" style="margin:12px 0 6px">Dokumen</p><div id="re_docs">${docsHtml()}</div>
        <p class="small muted">Musik Ritmik dan pasangan Aerobik tetap diisi klub di lembar.</p>
        <label class="f" for="re_rs" style="margin-top:10px">Alasan (masuk Riwayat)</label><textarea id="re_rs" placeholder="mis. permintaan pemilik klub lewat WhatsApp"></textarea>`,
      onOk: (dl) => {
        const q = (s) => dl.querySelector(s).value;
        const nat = q('#re_nat'); const cv = q('#re_cat');
        Object.assign(d, { full_name: JO.nameCase ? JO.nameCase(q('#re_name')) : q('#re_name'), gender: q('#re_g'), birth_date: q('#re_bd'), nationality: nat,
          province: nat === 'WNA' ? '' : q('#re_prov'), country: nat === 'WNA' ? q('#re_prov') : '', kab_kota: nat === 'WNA' ? '' : q('#re_kab'),
          discipline: q('#re_disc'), team_name: q('#re_team'), g_name: q('#re_gn'), g_relation: q('#re_gr'), g_phone: q('#re_gp'), g_email: q('#re_ge').trim().toLowerCase() });
        if (cv.startsWith('team:')) { d.team_only = true; d.team_level = cv.slice(5); d.category_id = null; } else { d.team_only = false; d.team_level = null; d.category_id = cv ? Number(cv) : null; }
        const body = { row_no: Number(q('#re_no')), data: d }; if (thumb !== undefined) body.photo_thumb = thumb;
        return api('console_bulk_row_save', { p_id: B.id, p: body, p_reason: q('#re_rs') });
      } });
    const catFill = () => { const disc = dlg.querySelector('#re_disc').value;
      const list = [['', disc ? 'Pilih kategori' : 'Pilih disiplin dulu']].concat(cats(disc).map((c) => [String(c.id), c.name_id]))
        .concat(disc === 'WAG' ? teamLevels('WAG').map((l) => ['team:' + l, 'Khusus beregu – ' + l]) : []);
      dlg.querySelector('#re_cat').innerHTML = opt(list, d.team_only ? 'team:' + d.team_level : d.category_id); };
    catFill();
    dlg.querySelector('#re_disc').onchange = () => { d.category_id = null; d.team_only = false; catFill(); };
    dlg.querySelector('#re_nat').onchange = (e) => { const box = dlg.querySelector('#re_prov').parentElement; const wna = e.target.value === 'WNA';
      box.querySelector('#re_prov').outerHTML = wna ? '<input id="re_prov">' : `<select id="re_prov"><option value=""></option>${opt(PROVS().map((x) => [x, x]), '')}</select>`; };
    dlg.querySelector('#re_docs').onclick = (e) => { const b = e.target.closest('[data-up]'); if (!b) return; const k = b.dataset.up;
      const fi = document.createElement('input'); fi.type = 'file'; fi.accept = k === 'photo' ? 'image/jpeg,image/png,image/webp' : 'image/jpeg,image/png,image/webp,application/pdf';
      fi.onchange = async () => { const file = fi.files[0]; if (!file) return; b.disabled = true; b.textContent = 'Mengunggah…';
        try { const up = await JO.uploadFile('dokumen', file); if (k === 'photo') thumb = await JO.photoThumb(file); d.docs[k] = { path: up.path, name: file.name }; }
        catch (err) { JO.toast(err.message, 'bad'); }
        dlg.querySelector('#re_docs').innerHTML = docsHtml(); };
      fi.click(); };
    p.then((r) => { if (r) { JO.toast('Baris disimpan.'); reload(); } });
  }
  async function pageBulkDetail(v, id) {
    const B = await api('console_bulk', { p_id: id });
    const M = B.manager, A = B.admin;   // A: owner, superadmin, Inda (kendali penuh pendaftaran massal)
    const OQ = B.over_quota || [];
    const ownerMsg = (extra) => `Halo ${B.owner_name || ''}, ini Inda dari panitia Jabar Open 2026 terkait Pendaftaran Massal ${B.club || B.label} (${B.code_label}). ${extra || ''}`;
    const DOCL = { akte: 'Akte', ktp: 'KTP', ijazah: 'Ijazah', bpjs: 'BPJS', passport: 'Paspor', photo: 'Foto' };
    const sheetRow = (r) => { const d = r.data || {};
      return `<tr><td class="num">${String(r.row_no).padStart(3, '0')}</td><td>${esc(d.full_name || '–')}</td><td>${d.gender === 'M' ? 'L' : d.gender === 'F' ? 'P' : ''}</td><td class="small">${esc(d.birth_date || '')}</td>
        <td class="small">${esc(DN[d.discipline] || d.discipline || '')}</td><td class="small">${d.team_only ? 'Khusus beregu ' + esc(d.team_level || '') : (d.category_id ? esc(catName(d.category_id)) : '')}${d.team_name ? `<br><span class="tiny muted">Tim ${esc(d.team_name)}</span>` : ''}</td>
        <td class="small">${Object.keys(d.docs || {}).map((k) => `<button class="btn-link" data-doc="${esc(d.docs[k].path)}" data-t="${esc(DOCL[k] || k)} ${esc(d.full_name || '')}">${esc(DOCL[k] || k)}</button>`).join(' ') || '–'}
          ${(d.docs_missing || []).length ? `<br><span class="pill warn" title="Belum diunggah: ${esc(d.docs_missing.join(', '))}">Belum: ${esc(d.docs_missing.join(', '))}</span>` : ''}</td>
        <td class="small">${r.batch ? `<span class="pill info">${esc(r.batch.split('-').pop())}</span>` : '<span class="tiny muted">draf</span>'}${!d.team_only && OQ.some((q) => String(q.category_id) === String(d.category_id)) ? ' <span class="pill warn" title="Kategori ini melebihi kuota per klub (arahan TD)">kuota</span>' : ''}<br><span class="tiny muted">${esc(r.updated_by || '')}</span></td>
        ${isSuper() || A ? `<td class="r" style="white-space:nowrap">${A ? `<button class="btn btn-ghost btn-sm" data-redit="${r.row_no}">${r.batch ? 'Berkas' : 'Ubah'}</button> ` : ''}${A && r.batch ? `<button class="btn btn-ghost btn-sm" data-unlock="${r.row_no}" title="Keluarkan dari batch dan kembalikan ke draf agar bisa diperbaiki">Buka kembali</button> ` : ''}${isSuper() ? `<button class="btn btn-ghost btn-sm" data-wd="${r.row_no}">${r.batch ? 'Tarik' : 'Hapus'}</button>` : ''}</td>` : ''}</tr>`; };
    const pay = (p, b) => `<tr><td class="num">${fmtRp(p.amount)}</td><td class="small">${esc(p.transfer_date || '')}</td><td class="small">${esc(p.person || '')}<br><span class="tiny muted">${dt(p.uploaded_at)}</span></td>
      <td><button class="btn btn-ghost btn-sm" data-proof="${esc(p.proof_path)}">Lihat bukti</button></td>
      <td>${p.status === 'cocok' ? '<span class="pill ok">Cocok</span>' : p.status === 'tidak_cocok' ? `<span class="pill bad">Tidak cocok</span><div class="tiny">${esc(p.note || '')}</div>` : '<span class="pill warn">Menunggu</span>'}</td>
      <td>${M && b.status === 'menunggu' && p.status !== 'cocok' ? `<button class="btn btn-ok btn-sm" data-ok="${p.id}">Cocok</button> ` : ''}${M && b.status === 'menunggu' && p.status === 'menunggu' ? `<button class="btn btn-bad btn-sm" data-no="${p.id}">Tidak cocok</button> ` : ''}${A && p.status !== 'cocok' ? `<button class="btn btn-ghost btn-sm" data-paydel="${p.id}" title="Hapus bukti ganda atau salah unggah">Hapus</button>` : ''}</td></tr>`;
    const batch = (b) => `<section class="card"><div class="row" style="justify-content:space-between;align-items:center;gap:8px"><h2 style="margin:0">${esc(b.code)}</h2>
        ${b.status === 'lunas' ? '<span class="pill ok">Lunas</span>' : b.status === 'dibatalkan' ? '<span class="pill bad">Dibatalkan</span>' : b.overdue ? '<span class="pill bad">Lewat batas bayar</span>' : '<span class="pill warn">Menunggu pembayaran</span>'}</div>
      <p class="small muted">${b.athletes} atlet · dikirim ${dt(b.created_at)} oleh ${esc(b.person || '')}${b.status === 'menunggu' ? ` · batas bayar ${dt(b.due_at)}` : ''}</p>
      ${b.refund_due > 0 ? `<p class="note warn small"><b>${fmtRp(b.refund_due)} perlu dikembalikan</b> ke klub (atlet ditarik/batch dibatalkan setelah pembayaran). Kembalikan di luar sistem lewat transfer.</p>` : ''}
      ${isSuper() && b.status !== 'dibatalkan' ? `<div class="actions" style="margin:6px 0 10px"><button class="btn btn-bad btn-sm" data-bcancel="${b.id}">Batalkan batch</button></div>` : ''}
      <p><b>${fmtRp(b.total)}</b> · terverifikasi ${fmtRp(b.paid_verified)}${b.paid_pending ? ` · menunggu ${fmtRp(b.paid_pending)}` : ''} · sisa ${fmtRp(Math.max(0, b.total - b.paid_verified))}</p>
      <p class="small">Rencana: ${((b.split || {}).amounts || [b.total]).map((a, i) => `transfer ${i + 1} ${fmtRp(a)}`).join(' · ')}</p>
      <p class="small">Pendaftaran: ${b.submissions.map((s) => `<a href="#/pendaftaran/${s.id}">${esc(s.code)}</a> (${s.athletes} atlet, ${fmtRp(s.total)})`).join(' · ')}</p>
      ${b.status === 'lunas' ? `<div class="actions" style="margin:6px 0 10px">${b.aic_pending ? `<span class="pill warn">AIC ${b.aic_pending} atlet diperbarui, belum dikirim ulang</span>` : ''}
        ${isSuper() ? `<button class="btn btn-ghost btn-sm" data-aicb="${b.id}">Kirim ulang AIC batch (1 email)</button>` : ''}</div>` : ''}
      ${M && b.status === 'menunggu' ? `<div class="actions" style="margin:6px 0 10px"><button class="btn btn-dark btn-sm" data-addpay="${b.id}">Tambah bukti dari klub</button><span class="tiny muted">bukti yang dikirim klub langsung ke Inda</span></div>` : ''}
      ${b.payments.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Nominal</th><th>Tgl transfer</th><th>Diunggah</th><th>Bukti</th><th>Status</th><th></th></tr></thead><tbody>${b.payments.map((p) => pay(p, b)).join('')}</tbody></table></div>` : '<p class="small muted">Belum ada bukti transfer.</p>'}
      ${A && b.status === 'menunggu' ? `<div class="actions" style="margin-top:10px"><button class="btn btn-ghost btn-sm" data-due="${b.id}" data-h="24">+24 jam batas bayar</button><button class="btn btn-ghost btn-sm" data-due="${b.id}" data-h="48">+48 jam</button>
        <button class="btn btn-ghost btn-sm" data-dueat="${b.id}">Atur batas bayar…</button><button class="btn btn-ok btn-sm" data-markpaid="${b.id}">Tandai lunas manual</button>
        ${B.owner_phone ? `<a class="btn btn-ghost btn-sm" target="_blank" rel="noopener" href="${esc(waHref(B.owner_phone, ownerMsg(`Mengingatkan pembayaran ${b.code} sebesar ${fmtRp(Math.max(0, b.total - b.paid_verified))} ke Mandiri 1300030431533 a.n. Inda Sopia, paling lambat ${dt(b.due_at)}. Mohon unggah bukti transfer di portal. Terima kasih.`)))}">Ingatkan lewat WhatsApp</a>` : ''}</div>` : ''}</section>`;
    const people = [[B.owner_name, B.owner_phone, 'Pemilik']].concat((B.collaborators || []).map((c) => [c.name, c.phone, 'Kolaborator'])).filter((x) => x[0]);
    v.innerHTML = `<p><a href="#/massal">← Pendaftaran massal</a></p>
      <div class="row page-act" style="justify-content:space-between;align-items:center;gap:12px 20px"><div><h1>${esc(B.club || B.label)}</h1>
        <p class="muted">${esc(B.code_label)} · kode …${esc(B.code_hint || '')}${B.status === 'dicabut' ? ' · <b>kode dicabut</b>' : ''}</p></div></div>
      <div class="grid2" style="display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:16px;align-items:start">
        <section class="card"><h2>Klub dan pengisi</h2>
          ${people.length ? people.map((p) => `<p style="margin:4px 0"><b>${esc(p[0])}</b> <span class="tiny muted">${p[2]}</span>${p[1] ? ` · <a target="_blank" rel="noopener" href="${esc(waHref(p[1], ownerMsg('')))}">${esc(p[1])}</a>` : ''}</p>`).join('') : `<p class="small muted">Belum dibuka. Peminta: ${esc(B.req_name || '–')} ${esc(B.req_phone || '')}</p>`}
          ${B.owner_email ? `<p class="small">Email: ${esc(B.owner_email)}</p>` : ''}
          ${B.note ? `<p class="small muted">Catatan: ${esc(B.note)}</p>` : ''}
          <p class="small">Dibuat ${dt(B.created_at)} oleh ${esc(B.created_by || '')}${B.opened_at ? ` · dibuka ${dt(B.opened_at)}` : ''}</p>
          <p class="small"><b>Masa pengisian:</b> ${B.expires_at ? `${dt(B.expires_at)} (${esc(bulkLeft(B.expires_at))})` : 'dimulai saat kode pertama dibuka'}${B.extended_days ? `<br>Diperpanjang ${B.extended_days} hari oleh ${esc(B.extended_by || '')}` : ''}</p>
          ${M ? `<div class="actions" style="margin-top:10px">
            <button class="btn btn-ghost btn-sm" id="newcode">Buat kode baru</button>
            ${B.status === 'aktif' ? '<button class="btn btn-bad btn-sm" id="revoke">Cabut kode</button>' : ''}
            <button class="btn btn-ghost btn-sm" id="bdel">Hapus</button></div>` : ''}
        </section>
        <section class="card"><h2>Ringkasan</h2>
          <div class="ms-state ${B.completed_at ? 'done' : ''}">${B.completed_at
            ? `<span class="pill ok">Selesai</span><span class="small">ditandai ${dt(B.completed_at)}${B.completed_by ? ' oleh ' + esc(B.completed_by) : ''}${B.completed_note ? `<br><span class="muted">${esc(B.completed_note)}</span>` : ''}</span><button class="btn btn-ghost btn-sm" id="bundone">Batalkan selesai</button>`
            : `<span class="pill info">Dalam proses</span><span></span><button class="btn btn-ok btn-sm" id="bdone">Tandai selesai</button>`}</div>
          <p>Atlet di lembar: <b>${B.rows}</b> · terkirim: <b>${B.rows_sent}</b></p>
          <p>Tagihan: <b>${fmtRp(B.billed)}</b> · terverifikasi: <b>${fmtRp(B.paid)}</b></p>
          ${B.to_verify ? `<p class="note warn small">${B.to_verify} bukti transfer menunggu verifikasi.</p>` : ''}${B.overdue ? `<p class="note bad small">${B.overdue} batch lewat batas bayar.</p>` : ''}
          ${B.docs_incomplete ? `<p class="note warn small"><b>${B.docs_incomplete} atlet terkirim berkasnya belum lengkap.</b> ${B.files_open ? `Klub masih bisa mengunggah susulan sampai ${dt(B.files_open_until)}.` : 'Masa unggah berkas klub sudah tertutup; beri Perpanjangan berkas bila perlu.'} Setelah lengkap, tekan Kirim ulang AIC batch.</p>` : ''}
          ${OQ.length ? `<p class="note warn small"><b>Melebihi kuota per klub (arahan TD):</b> ${OQ.map((q) => `${esc(q.category)} ${q.n}/${q.max}`).join(' · ')}. Diizinkan lewat pendaftaran massal; konfirmasi ke TD.</p>` : ''}
        </section>
      </div>
      ${A ? `<section class="card" style="margin-top:16px"><h2>Kendali pendaftaran massal</h2>
        <p class="small muted">Owner, superadmin, dan Inda. Semua perubahan masuk Riwayat dan Log.</p>
        <div class="tbl-wrap"><table class="tbl"><tbody>
          <tr><td>Masa pengisian</td><td class="small">${B.expires_at ? dt(B.expires_at) : 'belum dimulai'}${B.extended_days ? ` <span class="tiny muted">(diperpanjang ${B.extended_days}×/hari)</span>` : ''}<br><span class="tiny muted">paling lambat ${dt(B.deadline)} (batas pendaftaran)</span></td>
            <td class="r"><button class="btn btn-ghost btn-sm" id="ext">+ hari</button> <button class="btn btn-ghost btn-sm" id="setexp">Atur tanggal…</button></td></tr>
          <tr><td>Perpanjangan berkas</td><td class="small">${B.files_until ? `sampai ${dt(B.files_until)}` : 'tidak ada'}${B.files_open ? `<br><span class="pill ok">Unggah berkas terbuka sampai ${dt(B.files_open_until)}</span>` : '<br><span class="pill">Unggah berkas tertutup</span>'}<br><span class="tiny muted">khusus berkas atlet terkirim; paling lambat ${dt(B.event_start)} (kejuaraan dimulai)</span></td>
            <td class="r"><button class="btn btn-ghost btn-sm" id="files">Atur…</button>${B.files_until ? ' <button class="btn btn-ghost btn-sm" id="filesoff">Tutup</button>' : ''}</td></tr>
          <tr><td>Pemilik &amp; kolaborator</td><td class="small">${esc(B.owner_name || '–')}${(B.collaborators || []).length ? ' + ' + B.collaborators.map((c) => esc(c.name)).join(', ') : ''}</td>
            <td class="r"><button class="btn btn-ghost btn-sm" id="people">Ubah…</button></td></tr>
          <tr><td>Pengaturan kode</td><td class="small">batch pertama min. <b>${B.cfg.min}</b> atlet · maks. <b>${B.cfg.max}</b> baris · batas bayar <b>${B.cfg.pay_hours}</b> jam${Object.keys(B.settings || {}).length ? ' <span class="tiny muted">(khusus kode ini)</span>' : ' <span class="tiny muted">(bawaan)</span>'}</td>
            <td class="r"><button class="btn btn-ghost btn-sm" id="cfg">Ubah…</button></td></tr>
          <tr><td>Lembar atlet</td><td class="small">Tambah atau ubah baris draf atas nama klub; berkas atlet terkirim diunggah lewat tombol Berkas.</td>
            <td class="r"><button class="btn btn-ghost btn-sm" id="addrow">+ Tambah baris</button></td></tr>
        </tbody></table></div></section>` : ''}
      <h2 style="margin-top:20px">Batch</h2>
      ${B.batch_list.length ? B.batch_list.slice().reverse().map(batch).join('') : '<p class="small muted">Belum ada batch yang dikirim.</p>'}
      <h2 style="margin-top:20px">Lembar atlet (${B.sheet.length})</h2>
      ${B.sheet.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>No</th><th>Nama</th><th>L/P</th><th>Lahir</th><th>Disiplin</th><th>Kategori</th><th>Dokumen</th><th>Status</th>${isSuper() ? '<th></th>' : ''}</tr></thead><tbody>${B.sheet.map(sheetRow).join('')}</tbody></table></div>` : '<p class="small muted">Lembar masih kosong.</p>'}
      ${(B.actions || []).length ? `<h2 style="margin-top:20px">Penarikan & pembatalan</h2>
      <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Waktu</th><th>Tindakan</th><th>Oleh</th><th class="r">Nominal</th><th>Status</th>${isSuper() ? '<th></th>' : ''}</tr></thead><tbody>
      ${B.actions.map((x) => `<tr><td class="small">${dt(x.at)}</td>
        <td><b>${esc(BKIND[x.kind] || x.kind)}</b>${x.kind === 'batch_dibatalkan' ? ` ${esc(x.label)} <span class="tiny muted">(${x.mode === 'hapus' ? 'atlet dihapus dari lembar' : 'atlet kembali ke draf'}, ${x.row_nos.length} atlet)</span>` : `: ${esc(x.label)} <span class="tiny muted">baris ${x.row_nos.map((n) => String(n).padStart(3, '0')).join(', ')}${x.batch ? ' · ' + esc(x.batch) : ''}</span>`}
          ${x.reason ? `<br><span class="tiny muted">${esc(x.reason)}</span>` : ''}</td>
        <td class="small">${esc(x.person || '')}${x.by_club ? ' <span class="tiny muted">(klub)</span>' : ''}</td>
        <td class="r num small">${x.amount ? fmtRp(x.amount) : '–'}${x.refund ? `<br><span class="tiny" style="color:var(--bad)">kembalikan ${fmtRp(x.refund)}</span>` : ''}</td>
        <td class="small">${x.restored_at ? `<span class="pill ok">Dipulihkan</span><br><span class="tiny muted">${dt(x.restored_at)} · ${esc(x.restored_by || '')}</span>` : x.purged_at ? `<span class="pill">Dihapus permanen</span><br><span class="tiny muted">${dt(x.purged_at)} · ${esc(x.purged_by || '')}</span>` : '<span class="pill warn">Bisa dipulihkan</span>'}</td>
        ${isSuper() ? `<td class="r" style="white-space:nowrap">${!x.restored_at && !x.purged_at && /^Dibuka kembali/.test(x.reason || '') ? '<span class="tiny muted">dibuka kembali sebagai draf</span>' : ''}${!x.restored_at && !x.purged_at && !/^Dibuka kembali/.test(x.reason || '') ? `<button class="btn btn-ghost btn-sm" data-restore="${x.id}">Pulihkan</button> <button class="btn btn-ghost btn-sm" data-purge="${x.id}">Hapus permanen</button>` : ''}</td>` : ''}</tr>`).join('')}
      </tbody></table></div>` : ''}
      <h2 style="margin-top:20px">Riwayat</h2>
      <div class="card small">${B.log.map((l) => `<div style="padding:5px 0;border-bottom:1px solid var(--line)">${dt(l.at)} · <b>${esc(l.person || 'Sistem')}</b> · ${esc(l.action.replace(/_/g, ' '))}${l.detail && (l.detail.code || l.detail.amount || l.detail.days) ? ' · ' + esc([l.detail.code, l.detail.amount ? fmtRp(l.detail.amount) : '', l.detail.days ? l.detail.days + ' hari' : '', l.detail.note || ''].filter(Boolean).join(' · ')) : ''}</div>`).join('') || '<p class="muted">Belum ada.</p>'}</div>`;
    labelTables(v);
    const reload = () => pageBulkDetail(v, id);
    const bd1 = v.querySelector('#bdone'); if (bd1) bd1.onclick = () => bulkComplete(B, true, reload);
    v.querySelectorAll('[data-wd]').forEach((bt) => bt.onclick = async () => {
      const no = Number(bt.dataset.wd); const row = B.sheet.find((x) => x.row_no === no); const d = (row && row.data) || {};
      const bat = row && row.batch ? B.batch_list.find((x) => x.code === row.batch) : null;
      const nm = d.full_name || 'Baris ' + String(no).padStart(3, '0');
      const money = !bat ? 'Baris draf ini dihapus dari lembar klub.'
        : bat.status === 'lunas' ? `Batch ${esc(bat.code)} sudah lunas: tagihan tidak berubah, biaya atlet ini dicatat sebagai <b>dana yang perlu dikembalikan</b>.`
        : `Atlet dikeluarkan dari pendaftaran ${esc(bat.code)} dan tagihan batch dihitung ulang.`;
      const r = await dialog({ title: (row && row.batch ? 'Tarik ' : 'Hapus ') + nm + '?', ok: row && row.batch ? 'Tarik atlet' : 'Hapus baris', okClass: 'btn-bad',
        body: `<p>${money}</p><p class="small muted">Bisa dipulihkan dari bagian "Penarikan & pembatalan" sampai ditekan Hapus permanen.</p>
          <label class="f" for="wdr">Alasan (masuk Log)</label><textarea id="wdr" required placeholder="mis. atlet batal ikut, permintaan pemilik klub"></textarea>`,
        onOk: (dl) => { const t = dl.querySelector('#wdr').value.trim(); if (t.length < 3) throw new Error('Tulis alasan yang jelas.');
          return api('console_bulk_withdraw', { p_id: id, p_row: no, p_reason: t }); } });
      if (r) { JO.toast(r.refund ? `Ditarik. ${fmtRp(r.refund)} perlu dikembalikan.` : 'Tersimpan. Bisa dipulihkan.'); reload(); }
    });
    v.querySelectorAll('[data-bcancel]').forEach((bt) => bt.onclick = async () => {
      const bat = B.batch_list.find((x) => x.id === bt.dataset.bcancel);
      const phrase = 'hapus-' + (String(B.club || B.label || 'batch').normalize('NFKD').toLowerCase().replace(/[^a-z0-9]+/g, '') || 'batch');
      setTimeout(() => { const ok = dlg.querySelector('[data-ok]'), inp = dlg.querySelector('#bct'); if (!ok || !inp) return;
        ok.disabled = true; inp.oninput = () => { ok.disabled = inp.value.trim().toLowerCase() !== phrase; }; inp.onpaste = (e) => e.preventDefault(); }, 0);
      const r = await dialog({ title: 'Batalkan batch ' + bat.code + '?', ok: 'Batalkan batch', okClass: 'btn-bad',
        body: `<p>${bat.athletes} atlet, ${fmtRp(bat.total)}. Semua pendaftaran batch ini (${bat.submissions.map((x) => esc(x.code)).join(', ')}) dibatalkan.</p>
          ${bat.paid_verified ? `<p class="note warn small">Sudah terverifikasi ${fmtRp(bat.paid_verified)}: dicatat sebagai dana yang perlu dikembalikan.</p>` : ''}
          <fieldset class="bc-mode"><legend class="f">Atlet di lembar klub</legend>
            <label><input type="radio" name="bcm" value="draf" checked> <span><b>Kembalikan ke draf</b><br><span class="small muted">Klub bisa memperbaiki lalu mengirim ulang.</span></span></label>
            <label><input type="radio" name="bcm" value="hapus"> <span><b>Hapus dari lembar</b><br><span class="small muted">Klub mulai dari awal.</span></span></label></fieldset>
          <label class="f" for="bcr">Alasan (masuk Log)</label><textarea id="bcr" required placeholder="mis. klub ingin mengulang pendaftaran"></textarea>
          <label class="f" for="bct" style="margin-top:10px">Untuk memastikan, ketik <code class="kill">${esc(phrase)}</code></label><input id="bct" autocomplete="off" spellcheck="false" placeholder="${esc(phrase)}">
          <p class="small muted">Bisa dipulihkan dari bagian "Penarikan & pembatalan" sampai ditekan Hapus permanen.</p>`,
        onOk: (dl) => { const t = dl.querySelector('#bcr').value.trim(); if (t.length < 3) throw new Error('Tulis alasan yang jelas.');
          if (dl.querySelector('#bct').value.trim().toLowerCase() !== phrase) throw new Error('Ketik ' + phrase + ' untuk melanjutkan.');
          return api('console_bulk_cancel_batch', { p_batch: bat.id, p_mode: dl.querySelector('[name=bcm]:checked').value, p_reason: t }); } });
      if (r) { JO.toast('Batch dibatalkan. Bisa dipulihkan.'); reload(); }
    });
    v.querySelectorAll('[data-restore]').forEach((bt) => bt.onclick = async () => {
      const x = B.actions.find((a) => String(a.id) === bt.dataset.restore);
      const r = await dialog({ title: 'Pulihkan?', ok: 'Pulihkan', okClass: 'btn-ok',
        body: `<p><b>${esc(BKIND[x.kind] || x.kind)}</b>: ${esc(x.label)} dibatalkan; data kembali seperti sebelumnya.</p>
          ${x.kind === 'batch_dibatalkan' ? '<p class="small muted">Baris atlet kembali terkirim di batch ini (data baris dikembalikan ke saat batch dikirim). Bila batas bayar sudah lewat, diperpanjang 48 jam.</p>' : ''}
          ${x.kind === 'atlet_ditarik' && !x.refund ? '<p class="small muted">Tagihan batch dihitung ulang.</p>' : ''}`,
        onOk: () => api('console_bulk_restore', { p_action: x.id }) });
      if (r) { JO.toast('Dipulihkan.'); reload(); }
    });
    v.querySelectorAll('[data-purge]').forEach((bt) => bt.onclick = async () => {
      const x = B.actions.find((a) => String(a.id) === bt.dataset.purge);
      const r = await dialog({ title: 'Hapus permanen?', ok: 'Hapus permanen', okClass: 'btn-bad',
        body: `<p><b>${esc(x.label)}</b>: data dan berkas yang tidak dipakai lagi dihapus selamanya. Tidak bisa dipulihkan.</p>`,
        onOk: () => api('console_bulk_purge', { p_action: x.id }) });
      if (r) { await removeFiles(r.files, x.label); JO.toast('Dihapus permanen.'); reload(); }
    });
    const bd2 = v.querySelector('#bundone'); if (bd2) bd2.onclick = () => bulkComplete(B, false, reload);
    v.querySelectorAll('[data-proof]').forEach((b) => b.onclick = () => preview('bukti', b.dataset.proof, 'Bukti transfer'));
    v.querySelectorAll('[data-doc]').forEach((b) => b.onclick = () => preview('dokumen', b.dataset.doc, b.dataset.t));
    v.querySelectorAll('[data-addpay]').forEach((b) => b.onclick = () => bulkAddPayDlg(b.dataset.addpay, reload));
    v.querySelectorAll('[data-ok]').forEach((b) => b.onclick = async () => {
      const r = await dialog({ title: 'Transfer cocok?', ok: 'Ya, cocok', okClass: 'btn-ok', body: '<p>Nominal dan rekening tujuan sudah dicek di mutasi Mandiri. Bila total yang cocok sudah sama dengan tagihan, batch otomatis lunas dan AIC dikirim.</p>',
        onOk: () => api('console_bulk_verify', { p_payment: Number(b.dataset.ok), p_ok: true, p_note: null }) });
      if (r) { JO.toast('Tersimpan.'); reload(); }
    });
    v.querySelectorAll('[data-no]').forEach((b) => b.onclick = async () => {
      const note = await askReason('Transfer tidak cocok', 'Alasan (dikirim ke klub lewat email)', { ok: 'Simpan' });
      if (!note) return;
      try { await api('console_bulk_verify', { p_payment: Number(b.dataset.no), p_ok: false, p_note: note }); JO.toast('Tersimpan dan email dikirim.'); reload(); } catch (e) { JO.toast(e.message, 'bad'); }
    });
    v.querySelectorAll('[data-paydel]').forEach((b) => b.onclick = async () => {
      const bt = B.batch_list.find((x) => x.payments.some((p) => String(p.id) === b.dataset.paydel));
      const p = bt.payments.find((x) => String(x.id) === b.dataset.paydel);
      const r = await dialog({ title: 'Hapus bukti transfer?', ok: 'Hapus bukti', okClass: 'btn-bad',
        body: `<p>${fmtRp(p.amount)} · tgl transfer ${esc(p.transfer_date || '–')} · diunggah ${esc(p.person || '')} ${dt(p.uploaded_at)} (${esc(bt.code)}).</p>
          <p class="small muted">Rincian bukti tetap tercatat di Riwayat.</p>
          <label class="f" for="pdr">Alasan (masuk Riwayat)</label><textarea id="pdr" placeholder="mis. unggahan ganda, sudah ada bukti yang cocok"></textarea>`,
        onOk: (dl) => { const t = dl.querySelector('#pdr').value.trim(); if (t.length < 3) throw new Error('Tulis alasan yang jelas.');
          return api('console_bulk_payment_delete', { p_payment: Number(b.dataset.paydel), p_reason: t }); } });
      if (r) { JO.toast('Bukti dihapus.'); reload(); }
    });
    v.querySelectorAll('[data-aicb]').forEach((b) => b.onclick = async () => {
      const bt = B.batch_list.find((x) => x.id === b.dataset.aicb);
      const r = await dialog({ title: 'Kirim ulang AIC ' + bt.code, ok: 'Kirim',
        body: `<p>Satu email berisi tautan AIC semua atlet batch ini dikirim ke <b>${esc(B.owner_email || 'pemilik')}</b>.</p>
          ${bt.aic_pending ? `<p class="small">Email menyebut ${bt.aic_pending} atlet yang AIC-nya diperbarui; orang tua/wali atlet tersebut ikut ditembuskan.</p>` : '<p class="small muted">Tidak ada AIC yang diperbarui sejak email terakhir.</p>'}`,
        onOk: () => api('console_bulk_resend_aic', { p_batch: bt.id }) });
      if (r) { JO.toast('Email AIC masuk antrean.'); reload(); }
    });
    v.querySelectorAll('[data-due]').forEach((b) => b.onclick = async () => {
      try { await api('console_bulk_due', { p_batch: b.dataset.due, p_hours: Number(b.dataset.h) }); JO.toast('Batas bayar diperpanjang.'); reload(); } catch (e) { JO.toast(e.message, 'bad'); }
    });
    const ext = v.querySelector('#ext');
    if (ext) ext.onclick = async () => {
      const r = await dialog({ title: 'Perpanjang masa pengisian', ok: 'Perpanjang',
        body: `<p>Tambah 1 sampai 30 hari (bisa berulang), tidak melewati batas pendaftaran ${dt(B.deadline)}.</p><div class="field"><label class="f" for="dd">Tambahan (hari)</label><input id="dd" type="number" min="1" max="30" value="3"></div>`,
        onOk: (d) => api('console_bulk_extend', { p_id: id, p_days: Number(d.querySelector('#dd').value) }) });
      if (r) { JO.toast('Diperpanjang sampai ' + dt(r.expires_at) + '.'); reload(); }
    };
    bulkAdminBind(v, B, id, reload);
    const nc = v.querySelector('#newcode');
    if (nc) nc.onclick = async () => {
      const r = await dialog({ title: 'Buat kode baru', ok: 'Buat kode baru', okClass: 'btn-bad', body: '<p>Kode lama langsung tidak berlaku. Lembar dan data atlet tetap utuh. Kirim kode baru ke pemilik klub.</p>',
        onOk: () => api('console_bulk_new_code', { p_id: id }) });
      if (!r) return;
      const it = Object.assign({}, r.item, { req_name: B.owner_name || B.req_name, req_phone: B.owner_phone || B.req_phone });
      const pr = showBulkCode(it, r.code, 'Kode baru'); bulkDlgBind(); await pr; reload();
    };
    const bd = v.querySelector('#bdel');
    if (bd) bd.onclick = () => bulkDelete(B, () => { location.hash = '#/massal'; });
    const rv = v.querySelector('#revoke');
    if (rv) rv.onclick = async () => {
      const r = await dialog({ title: 'Cabut kode', ok: 'Cabut', okClass: 'btn-bad', body: '<p>Klub tidak bisa membuka lembar sampai dibuatkan kode baru. Data tetap tersimpan.</p>',
        onOk: () => api('console_bulk_revoke', { p_id: id }) });
      if (r) { JO.toast('Kode dicabut.'); reload(); }
    };
  }

  // ---------------------------------------------------------------------
  //  Berkas atlet (7 Nov 2026): lihat, ganti, tambah, hapus per berkas.
  //  Alasan wajib; berkas lama tetap tersimpan di riwayat. Status dokumen
  //  tidak berubah. Pas foto atlet lunas → AIC diterbitkan ulang (QR sama),
  //  lalu dikirim ulang manual.
  // ---------------------------------------------------------------------
  const FP_OPEN = new Set(); // panel berkas yang sedang terbuka di halaman pendaftaran
  const FSLOT = { akte: 'Akte Kelahiran', ktp: 'KTP', ijazah: 'Ijazah', passport: 'Paspor', bpjs: 'BPJS Ketenagakerjaan', photo: 'Pas foto' };
  const FACT = { ganti: 'diganti', tambah: 'ditambahkan', hapus: 'dihapus' };
  async function filePanel(box, athleteId, onChange) {
    let F;
    try { loading(box); F = await api('console_athlete_files', { p_athlete: athleteId }); }
    catch (e) { box.innerHTML = `<p class="note bad small">${esc(e.message)}</p>`; return; }
    const draw = () => {
      const slots = F.nationality === 'WNA' ? ['passport', 'photo'] : ['akte', 'ktp', 'ijazah', 'bpjs', 'photo'];
      const resendBtn = F.bulk_batch_id && isSuper() ? '<button class="btn btn-primary btn-sm" data-rs="batch">Kirim ulang AIC batch</button>'
        : '<button class="btn btn-primary btn-sm" data-rs="sub">Kirim ulang AIC</button>';
      box.innerHTML = `<div class="fp">
        ${F.aic_update_pending ? `<div class="note warn small fp-note"><span>AIC atlet ini sudah diperbarui tetapi belum dikirim ulang.</span>${resendBtn}</div>`
          : F.aic_reissued_at ? `<p class="small muted" style="margin:0 0 8px">AIC diterbitkan ulang ${dt(F.aic_reissued_at)}.</p>` : ''}
        <div class="fp-grid">${slots.map((k) => {
          const has = !!F.files[k];
          return `<div class="fp-slot${has ? '' : ' fp-none'}">
            ${k === 'photo' && F.photo_thumb ? `<img class="ath-thumb" src="${esc(F.photo_thumb)}" alt="Pas foto ${esc(F.full_name)}" width="60" height="80">` : ''}
            <div class="fp-info"><b>${FSLOT[k]}</b><span class="tiny muted">${has ? (/\.pdf$/i.test(F.files[k]) ? 'PDF' : 'Gambar') : 'Belum ada'}</span>
              <div class="fp-act">${has ? `<button class="btn-link" data-fv="${k}">Lihat</button>` : ''}
                <button class="btn-link" data-fr="${k}">${has ? 'Ganti' : 'Tambah'}</button>
                ${has ? `<button class="btn-link fp-del" data-fd="${k}">Hapus</button>` : ''}</div></div></div>`;
        }).join('')}
          ${F.id_doc_path ? `<div class="fp-slot"><div class="fp-info"><b>Dokumen identitas</b><span class="tiny muted">format lama</span><div class="fp-act"><button class="btn-link" data-fold="${esc(F.id_doc_path)}">Lihat</button></div></div></div>` : ''}
        </div>
        ${F.history.length ? `<details class="fp-hist"><summary class="small">Riwayat berkas (${F.history.length})</summary><ul class="small">
          ${F.history.map((h) => `<li>${dt(h.at)} · <b>${esc(h.label)}</b> ${FACT[h.action] || h.action}${h.staff ? ' oleh ' + esc(h.staff) : ''} <span class="muted">(${esc(h.reason)})</span>
            ${h.old_path ? ` <button class="btn-link" data-fold="${esc(h.old_path)}" data-t="${esc(h.label)} lama">Berkas lama</button>` : ''}</li>`).join('')}</ul></details>` : ''}
        <input type="file" data-fin hidden accept="image/jpeg,image/png,image/webp,application/pdf,.heic">
      </div>`;
      const fin = box.querySelector('[data-fin]');
      box.querySelectorAll('[data-fv]').forEach((b) => b.onclick = () => preview('dokumen', F.files[b.dataset.fv], FSLOT[b.dataset.fv] + ' ' + F.full_name));
      box.querySelectorAll('[data-fold]').forEach((b) => b.onclick = () => preview('dokumen', b.dataset.fold, (b.dataset.t || 'Dokumen identitas') + ' ' + F.full_name));
      box.querySelectorAll('[data-fr]').forEach((b) => b.onclick = () => {
        const k = b.dataset.fr;
        fin.accept = k === 'photo' ? 'image/jpeg,image/png,image/webp,.heic' : 'image/jpeg,image/png,image/webp,application/pdf,.heic';
        fin.value = ''; fin.onchange = () => { if (fin.files[0]) replaceFile(k, fin.files[0]); };
        fin.click();
      });
      box.querySelectorAll('[data-fd]').forEach((b) => b.onclick = async () => {
        const k = b.dataset.fd;
        const reason = await askReason('Hapus ' + FSLOT[k] + ' ' + F.full_name + '?', 'Alasan (masuk riwayat dan Log)', { ok: 'Hapus berkas', okClass: 'btn-bad',
          intro: `Berkas dilepas dari data atlet; salinannya tetap tersimpan di riwayat.${k === 'photo' && F.has_aic ? ' AIC akan tampil tanpa pas foto sampai foto baru ditambahkan.' : ''}` });
        if (!reason) return;
        try { F = await api('console_athlete_file', { p_athlete: F.id, p_slot: k, p_path: null, p_thumb: null, p_reason: reason }); JO.toast(FSLOT[k] + ' dihapus.'); draw(); if (onChange) onChange(F); }
        catch (e) { JO.toast(e.message, 'bad'); }
      });
      box.querySelectorAll('[data-rs]').forEach((b) => b.onclick = async () => {
        b.disabled = true;
        try {
          if (b.dataset.rs === 'batch') await api('console_bulk_resend_aic', { p_batch: F.bulk_batch_id });
          else await api('console_resend_email', { p_id: F.submission_id, p_kind: 'lunas' });
          JO.toast('Email AIC masuk antrean.');
          F = await api('console_athlete_files', { p_athlete: F.id }); draw(); if (onChange) onChange(F);
        } catch (e) { JO.toast(e.message, 'bad'); b.disabled = false; }
      });
    };
    const replaceFile = async (k, file) => {
      const isImg = /^image\//.test(file.type) || /\.(jpe?g|png|webp|heic)$/i.test(file.name);
      if (k === 'photo' && !isImg) return JO.toast('Pas foto harus gambar (JPG, PNG, atau WEBP).', 'bad');
      const url = isImg ? URL.createObjectURL(file) : null;
      const has = !!F.files[k];
      const r = await dialog({ title: (has ? 'Ganti ' : 'Tambah ') + FSLOT[k], ok: has ? 'Ganti berkas' : 'Tambah berkas',
        body: `<p><b>${esc(F.full_name)}</b> <span class="muted">${esc(F.athlete_no || '')} · ${esc(F.submission_code)}</span></p>
          <div class="fp-new">${url ? `<img src="${url}" alt="Berkas baru">` : `<p class="small">${esc(file.name)} (PDF)</p>`}</div>
          ${has ? '<p class="small muted">Berkas lama tetap tersimpan di riwayat.</p>' : ''}
          ${k === 'photo' && F.has_aic ? '<p class="note info small">AIC atlet ini akan memakai foto baru dan ditandai "Diterbitkan ulang". Kode QR tidak berubah. Setelah selesai, tekan Kirim ulang AIC.</p>' : ''}
          <label class="f" for="rsn" style="margin-top:10px">Alasan (masuk riwayat dan Log)</label><textarea id="rsn" required placeholder="Mis. foto tertukar dengan atlet lain, laporan orang tua 7 Nov"></textarea>`,
        onOk: async (d) => {
          const reason = d.querySelector('#rsn').value.trim();
          if (reason.length < 3) throw new Error('Tulis alasan yang jelas.');
          const up = await JO.uploadFile('dokumen', file);
          const thumb = k === 'photo' ? await JO.photoThumb(file) : null;
          return api('console_athlete_file', { p_athlete: F.id, p_slot: k, p_path: up.path, p_thumb: thumb, p_reason: reason });
        } });
      if (url) URL.revokeObjectURL(url);
      if (r) { F = r; JO.toast(FSLOT[k] + (has ? ' diganti.' : ' ditambahkan.')); draw(); if (onChange) onChange(F); }
    };
    draw();
  }

  async function pageAthletes(v) {
    const f = { discipline: '', status: '', q: '', category: '', flag: '', sort: 'nomor' };
    await refreshCats();
    const catOpts = () => `<option value="">Semua kategori</option>${CATS.categories.filter((c) => { const d = f.discipline || ME.discipline; return !d || c.discipline === d; })
      .map((c) => `<option value="${c.id}" ${String(c.id) === f.category ? 'selected' : ''}>${esc(c.name_id)}${c.active ? '' : ' (nonaktif)'}</option>`).join('')}`;
    v.innerHTML = `<h1>Data atlet</h1>
      <div class="bar">${discSelect('ad', '')}
        <div class="field" style="min-width:220px;max-width:340px"><label class="f" for="ac">Kategori</label><select id="ac">${catOpts()}</select></div>
        <div class="field"><label class="f" for="as">Pembayaran</label><select id="as"><option value="">Semua</option>${Object.entries(ST).filter(([k]) => k !== 'dibatalkan').map(([k, l]) => `<option value="${k}">${l}</option>`).join('')}</select></div>
        <div class="field"><label class="f" for="af">Periksa</label><select id="af"><option value="">Semua</option><option value="aturan">Tidak sesuai aturan kategori</option><option value="berkas">Berkas belum lengkap</option></select></div>
        <div class="field"><label class="f" for="ao">Urutkan</label><select id="ao"><option value="nomor">Nomor atlet</option><option value="baru">Pendaftaran terbaru</option><option value="lama">Pendaftaran terlama (kronologis)</option><option value="nama">Nama A–Z</option><option value="klub">Klub A–Z</option></select></div>
        <div class="field" style="flex:1;min-width:200px"><label class="f" for="aq">Cari</label><input id="aq" type="search" placeholder="Nama, nomor atlet, klub, kota"></div>
        <button class="btn btn-dark" id="ax" type="button">Unduh Excel</button>
        ${myDiscs().some((d) => d === 'MAG' || d === 'WAG') ? '<button class="btn btn-ghost" id="anom" type="button">Nominative Form</button>' : ''}</div><div id="list"></div>`;
    const nb = v.querySelector('#anom'); if (nb) nb.onclick = () => nominativeDialog();
    // 04/12/2026: dimuat per 100 baris; baris berikutnya otomatis saat mendekati bawah (atau tombol Muat lagi).
    const PAGE = 100;
    let rows = [];
    const pg = { total: 0, off: 0, busy: false, token: 0, io: null };
    const kv = (k, v) => (v ? `<div><span>${esc(k)}</span><b>${v}</b></div>` : '');
    const det = (r) => `<div class="ath-det">
        ${r.rule_issue ? `<div style="grid-column:1/-1"><span>Tidak sesuai aturan</span><b>${esc(r.rule_issue)}</b></div>` : ''}
        ${r.docs_missing ? `<div style="grid-column:1/-1"><span>Berkas belum lengkap</span><b>${esc(r.docs_missing)}</b></div>` : ''}
        ${kv('Tanggal lahir', esc(r.birth_date) + ` (usia ${r.age})`)}
        ${kv('Kewarganegaraan', esc(r.nationality === 'WNA' ? 'WNA · ' + (r.country || '') : 'WNI'))}
        ${r.nationality === 'WNI' ? kv('Alamat (KTP)', esc([r.kab_kota, r.province].filter(Boolean).join(', '))) : ''}
        ${kv('Klub', esc([r.club, r.club_kab_kota].filter(Boolean).join(', ')))}
        ${kv('Kode pendaftaran', `<a href="#/pendaftaran/${r.submission_id}">${esc(r.submission_code)}</a>`)}
        ${r.nationality === 'WNI' ? kv('BPJS TK', r.has_bpjs ? 'Diunggah' : 'Belum (bawa ke venue)') : ''}
        ${kv('Orang tua/wali', esc([r.guardian_name, r.guardian_phone, r.guardian_email].filter(Boolean).join(' · ')))}
        ${kv('Penanggung jawab', esc([r.contact_name, r.contact_phone, r.contact_email].filter(Boolean).join(' · ')))}
      </div>`;
    const rowHtml = (r) => `<tr class="click" data-row="${r.id}"><td class="tg" aria-hidden="true">${icon('chev')}</td><td><span class="bib">${esc(r.athlete_no)}</span></td>
          <td><b class="nm">${esc(r.full_name)}</b><span class="sub">${r.gender === 'M' ? 'L' : 'P'} · ${r.age} th${r.nationality === 'WNA' ? ' · WNA' : ''}</span></td>
          <td>${esc(r.club)}<span class="sub">${esc(r.nationality === 'WNA' ? r.country : r.kab_kota || '')}</span></td>
          <td class="catc">${esc(r.categories || '')}${r.rule_issue ? `<br><span class="pill warn" title="${esc(r.rule_issue)}">Tidak sesuai aturan</span>` : ''}${r.docs_missing ? `<br><span class="pill warn" title="Belum diunggah: ${esc(r.docs_missing)}">Berkas belum lengkap</span>` : ''}</td>
          <td>${pill(r.payment_status)}</td><td class="nowrap">${esc(r.doc_status)}${r.nationality === 'WNI' && !r.has_bpjs ? ' <span class="pill warn" title="Tanpa BPJS Ketenagakerjaan">BPJS</span>' : ''}${r.aic_update_pending ? ' <span class="pill info" data-aicp title="AIC sudah diperbarui, belum dikirim ulang">AIC baru</span>' : ''}</td>
          <td class="r">${rowMenu('', [{ label: 'Buka pendaftaran', attr: `data-open="${r.submission_id}"` }, { label: 'Cek kelayakan', attr: `data-chk="${r.id}"` }].concat(isSuper() ? [{ sep: true }, { label: 'Hapus atlet', attr: `data-delath="${r.id}"`, danger: true }] : []))}</td></tr>
          <tr class="det-row" data-det="${r.id}" hidden><td></td><td colspan="7">${det(r)}<h3 class="fp-title">Berkas</h3><div data-fp="${r.id}"></div></td></tr>`;
    const bindAll = (list) => {
      list.querySelectorAll('tr[data-row]').forEach((tr) => tr.onclick = (ev) => {
        if (ev.target.closest('.rm, a, button')) return;
        const d = list.querySelector(`tr[data-det="${tr.dataset.row}"]`);
        d.hidden = !d.hidden; tr.classList.toggle('open', !d.hidden);
        const fp = d.querySelector('[data-fp]');
        if (!d.hidden && !fp.dataset.loaded) {
          fp.dataset.loaded = '1';
          filePanel(fp, tr.dataset.row, (F) => {
            const r = rows.find((x) => x.id === F.id); if (r) r.aic_update_pending = F.aic_update_pending;
            const cell = tr.querySelector('td.nowrap'); const p = cell.querySelector('[data-aicp]');
            if (F.aic_update_pending && !p) cell.insertAdjacentHTML('beforeend', ' <span class="pill info" data-aicp title="AIC sudah diperbarui, belum dikirim ulang">AIC baru</span>');
            if (!F.aic_update_pending && p) p.remove();
          });
        }
      });
      list.querySelectorAll('[data-open]').forEach((b) => b.onclick = () => { location.hash = '#/pendaftaran/' + b.dataset.open; });
      list.querySelectorAll('[data-chk]').forEach((b) => b.onclick = () => {
        const r = rows.find((x) => x.id === b.dataset.chk);
        location.hash = checkLink({ b: r.birth_date, g: r.gender, n: r.nationality, p: r.province, nm: r.full_name + ' (' + r.athlete_no + ')' });
      });
      list.querySelectorAll('[data-delath]').forEach((b) => b.onclick = async () => {
        const r = rows.find((x) => x.id === b.dataset.delath);
        const reason = await askReason('Hapus atlet ' + r.full_name + '?', 'Alasan penghapusan (masuk Log)', { min: 3, ok: 'Hapus atlet', okClass: 'btn-bad',
          intro: `Dari pendaftaran ${esc(r.submission_code)}. Atlet, kategori, nilai, dan berkasnya dihapus permanen. Bila ini satu-satunya atlet, hapus pendaftarannya dari halaman pendaftaran.` });
        if (!reason) return;
        try { const x = await api('console_delete_athlete', { p_athlete: r.id, p_reason: reason }); await removeFiles(x.files, r.submission_code + ' ' + r.full_name); JO.toast('Atlet dihapus.'); load(); }
        catch (e) { JO.toast(e.message, 'bad'); }
      });
    };
    const drawFoot = () => {
      const c = v.querySelector('#cnt'); if (c) c.textContent = pg.off < pg.total ? `Menampilkan ${pg.off} dari ${pg.total} atlet` : `${pg.total} atlet`;
      const mw = v.querySelector('#mw'); if (mw) mw.hidden = pg.off >= pg.total;
      const btn = v.querySelector('#more'); if (btn) { btn.disabled = pg.busy; btn.textContent = pg.busy ? 'Memuat…' : `Muat ${Math.min(PAGE, pg.total - pg.off)} lagi`; }
    };
    const more = async () => {
      if (pg.busy || pg.off >= pg.total) return;
      const tk = pg.token; pg.busy = true; drawFoot();
      try {
        const R = await api('console_athletes', { p_filter: { ...f, limit: PAGE, offset: pg.off } });
        if (tk !== pg.token) return;
        rows.push(...R.rows); pg.off += R.rows.length; pg.total = R.total;
        const list = v.querySelector('#list'); const tb = list.querySelector('tbody');
        if (tb) { tb.insertAdjacentHTML('beforeend', R.rows.map(rowHtml).join('')); bindAll(list); }
        if (!R.rows.length) pg.off = pg.total;
      } catch (e) { JO.toast(e.message, 'bad'); }
      finally { if (tk === pg.token) { pg.busy = false; drawFoot(); } }
    };
    const load = async () => {
      const list = v.querySelector('#list'); loading(list);
      const tk = ++pg.token; rows = []; pg.off = 0; pg.total = 0; pg.busy = true;
      if (pg.io) { pg.io.disconnect(); pg.io = null; }
      let R;
      try { R = await api('console_athletes', { p_filter: { ...f, limit: PAGE, offset: 0 } }); }
      finally { if (tk === pg.token) pg.busy = false; }
      if (tk !== pg.token) return;
      rows = R.rows; pg.off = R.rows.length; pg.total = R.total;
      list.innerHTML = rows.length ? `<p class="small muted" id="cnt"></p><div class="tbl-wrap"><table class="tbl ath-tbl"><thead><tr>
        <th></th><th>No.</th><th>Nama</th><th>Klub</th><th>Kategori</th><th>Bayar</th><th>Dokumen</th><th></th></tr></thead><tbody>
        ${rows.map(rowHtml).join('')}</tbody></table></div><div class="more-wrap" id="mw"><button class="btn btn-ghost" id="more" type="button"></button></div>` : '<p class="empty">Tidak ada atlet yang cocok.</p>';
      if (!rows.length) return;
      bindAll(list); drawFoot();
      const btnMore = list.querySelector('#more'); const mw = list.querySelector('#mw');
      if (!btnMore || !list.isConnected) return;   // halaman sudah diganti (pindah menu / dibuka dua kali)
      btnMore.onclick = more;
      if ('IntersectionObserver' in window) {
        pg.io = new IntersectionObserver((en) => { if (list.isConnected && en.some((x) => x.isIntersecting)) more(); }, { rootMargin: '600px 0px' });
        pg.io.observe(mw);
      }
    };
    const ad = v.querySelector('#ad'); if (ad) ad.onchange = () => { f.discipline = ad.value; f.category = ''; v.querySelector('#ac').innerHTML = catOpts(); load(); };
    v.querySelector('#ac').onchange = (e) => { f.category = e.target.value; load(); };
    v.querySelector('#af').onchange = (e) => { f.flag = e.target.value; load(); };
    v.querySelector('#as').onchange = (e) => { f.status = e.target.value; load(); };
    v.querySelector('#ao').onchange = (e) => { f.sort = e.target.value; load(); };
    let tm; v.querySelector('#aq').oninput = (e) => { clearTimeout(tm); tm = setTimeout(() => { f.q = e.target.value.trim(); load(); }, 300); };
    v.querySelector('#ax').onclick = async () => {
      // semua atlet sesuai filter, bukan hanya baris yang sudah dimuat
      const b = v.querySelector('#ax'); b.disabled = true; const lb = b.textContent; b.textContent = 'Menyiapkan…';
      let all; try { all = await api('console_athletes', { p_filter: f }); } catch (e) { JO.toast(e.message, 'bad'); return; } finally { b.disabled = false; b.textContent = lb; }
      exportXlsx(`atlet-jabar-open-2026-${new Date().toISOString().slice(0, 10)}.xlsx`, all, [
      ['athlete_no', 'No. atlet'], ['full_name', 'Nama lengkap'], ['gender', 'L/P', (r) => (r.gender === 'M' ? 'L' : 'P')], ['birth_date', 'Tanggal lahir'], ['age', 'Usia 2026'],
      ['discipline', 'Disiplin', (r) => DN[r.discipline]], ['categories', 'Kategori'], ['rule_issue', 'Tidak sesuai aturan'], ['docs_missing', 'Berkas belum lengkap'], ['club', 'Klub'], ['club_kab_kota', 'Kab/kota klub'],
      ['nationality', 'WNI/WNA'], ['country', 'Negara'], ['province', 'Provinsi (KTP)'], ['kab_kota', 'Kab/kota (KTP)'],
      ['submission_code', 'Kode pendaftaran'], ['payment_status', 'Status bayar', (r) => ST[r.payment_status]], ['doc_status', 'Dokumen'],
      ['has_bpjs', 'BPJS TK diunggah', (r) => (r.nationality === 'WNA' ? '-' : r.has_bpjs ? 'Ya' : 'Belum (bawa ke venue)')],
      ['guardian_name', 'Orang tua/wali'], ['guardian_phone', 'WA orang tua/wali'], ['guardian_email', 'Email orang tua/wali'],
      ['contact_name', 'Penanggung jawab'], ['contact_phone', 'WA penanggung jawab'], ['contact_email', 'Email penanggung jawab']]);
    };
    await load();
  }

  // =====================================================================
  //  ATURAN PENDAFTARAN: cek kelayakan, kategori & usia, aturan umum
  //  Semua perubahan langsung berlaku di formulir, portal massal, dan cek kelayakan publik.
  // =====================================================================
  const GEN = { M: 'Putra', F: 'Putri', X: 'Campuran' };
  const DOC_SLOTS = [['akte', 'Akte Kelahiran'], ['ktp', 'KTP'], ['ijazah', 'Ijazah'], ['bpjs', 'BPJS Ketenagakerjaan'], ['passport', 'Paspor'], ['photo', 'Pas foto']];
  const DOC_ST = { wajib: 'Wajib', opsional: 'Opsional', tidak: 'Tidak diminta' };
  let RULES = null;
  const eventYear = () => (RULES && RULES.settings.event_year) || 2026;
  function ageRange(c) {
    const Y = eventYear();
    const lo = c.birth_year_max != null ? Y - c.birth_year_max : null, hi = c.birth_year_min != null ? Y - c.birth_year_min : null;
    const age = lo != null && hi != null ? (lo === hi ? `${lo} tahun` : `${lo}–${hi} tahun`) : hi != null ? `${hi} tahun ke bawah` : lo != null ? `${lo} tahun ke atas` : 'Usia terbuka';
    const born = c.birth_year_min == null && c.birth_year_max == null ? 'semua tahun lahir'
      : c.birth_year_min != null && c.birth_year_max != null ? `lahir ${c.birth_year_min}–${c.birth_year_max}`
      : c.birth_year_min != null ? `lahir ${c.birth_year_min} ke atas` : `lahir ${c.birth_year_max} ke bawah`;
    return { age, born };
  }
  function priDesc(p) {
    const parts = [p.athlete_province ? 'alamat identitas di ' + p.athlete_province : '', p.club_province ? 'klub di ' + p.club_province : ''].filter(Boolean);
    return 'Khusus atlet' + (p.wni ? ' WNI' : '') + (parts.length ? ' dengan ' + parts.join(' dan ') : '') + (!p.wni && !parts.length ? ' (tanpa syarat tambahan)' : '')
      + (p.wni && p.wna_club ? '; atlet WNA boleh bila klubnya ' + (p.club_province ? 'di ' + p.club_province : 'memenuhi syarat') : '');
  }
  const checkLink = (o) => '#/aturan/cek?' + new URLSearchParams(Object.entries(o).filter(([, x]) => x)).toString();

  async function pageRules(v, rest) {
    const tab0 = ['cek', 'kategori', 'umum'].includes(rest[0]) ? rest[0] : 'cek';
    const [R] = await Promise.all([api('console_rules'), refreshCats()]);
    RULES = R;
    const tabs = [['cek', 'Cek kelayakan'], ['kategori', 'Kategori & usia'], ['umum', 'Aturan umum']];
    v.innerHTML = `<h1>Aturan pendaftaran</h1>
      <p class="muted">Perubahan langsung berlaku di formulir pendaftaran, pendaftaran massal, dan cek kelayakan publik.${R.updated && R.updated.at ? ` Terakhir diubah ${esc(dt(R.updated.at))}${R.updated.by ? ' oleh ' + esc(R.updated.by) : ''}.` : ''}</p>
      ${R.can_edit ? '' : '<p class="note info small">Hanya baca. Aturan diubah oleh owner atau superadmin.</p>'}
      <div class="tabs" role="tablist">${tabs.map(([k, l]) => `<button type="button" role="tab" data-tab="${k}" aria-selected="${k === tab0}">${l}</button>`).join('')}</div>
      <div id="rbox"></div>`;
    const box = v.querySelector('#rbox');
    const show = (k, keepQuery) => {
      v.querySelectorAll('[data-tab]').forEach((b) => b.setAttribute('aria-selected', String(b.dataset.tab === k)));
      const q = keepQuery ? location.hash.replace(/^[^?]*/, '') : '';
      history.replaceState(null, '', '#/aturan/' + k + q);
      loading(box);
      ({ cek: rulesCheck, kategori: rulesCats, umum: rulesGeneral })[k](box).catch((e) => fail(box, e));
    };
    v.querySelectorAll('[data-tab]').forEach((b) => b.onclick = () => show(b.dataset.tab, false));
    show(tab0, true);
  }

  // ---------- cek kelayakan ----------
  async function rulesCheck(box) {
    const hp = hashParams();
    let clubs = [];
    try { clubs = (await api('console_clubs')).filter((k) => !k.merged_into).sort((a, b) => a.name.localeCompare(b.name)); } catch (e) { clubs = []; }
    const f = { b: hp.get('b') || '', g: hp.get('g') || '', n: hp.get('n') || 'WNI', p: hp.get('p') || '', k: hp.get('k') || '' };
    box.innerHTML = `<div class="card"><div class="bar" style="margin:0">
        <div class="field"><label class="f" for="ck_b">Tanggal lahir</label><input id="ck_b" type="date" value="${esc(f.b)}"></div>
        <div class="field"><label class="f" for="ck_g">Jenis kelamin</label><select id="ck_g"><option value="">Pilih…</option>
          <option value="M" ${f.g === 'M' ? 'selected' : ''}>Laki-laki</option><option value="F" ${f.g === 'F' ? 'selected' : ''}>Perempuan</option></select></div>
        <div class="field"><label class="f" for="ck_n">Kewarganegaraan</label><select id="ck_n"><option value="WNI">WNI</option><option value="WNA" ${f.n === 'WNA' ? 'selected' : ''}>WNA</option></select></div>
        <div class="field"><label class="f" for="ck_p">Provinsi (alamat identitas)</label><select id="ck_p"><option value="">Belum diisi</option>
          ${window.JO_REGIONS.provinces.map((p) => `<option ${p === f.p ? 'selected' : ''}>${esc(p)}</option>`).join('')}</select></div>
        <div class="field" style="flex:1;min-width:220px"><label class="f" for="ck_k">Klub (untuk kuota dan syarat klub)</label><select id="ck_k"><option value="">Tanpa klub</option>
          ${clubs.map((k) => `<option value="${k.id}" ${k.id === f.k ? 'selected' : ''}>${esc(k.name)}${k.kab_kota ? ' · ' + esc(k.kab_kota) : ''}</option>`).join('')}</select></div>
      </div>${hp.get('nm') ? `<p class="small" style="margin:10px 0 0">Atlet: <b>${esc(hp.get('nm'))}</b></p>` : ''}</div>
      <div id="ck_out" style="margin-top:14px"></div>`;
    const out = box.querySelector('#ck_out');
    const run = async () => {
      const p = { birth_date: box.querySelector('#ck_b').value, gender: box.querySelector('#ck_g').value, nationality: box.querySelector('#ck_n').value,
        province: box.querySelector('#ck_p').value, club_id: box.querySelector('#ck_k').value || null };
      box.querySelector('#ck_p').disabled = p.nationality === 'WNA';
      if (!p.birth_date || !p.gender) { out.innerHTML = '<p class="empty">Isi tanggal lahir dan jenis kelamin untuk melihat kategori yang bisa diikuti.</p>'; return; }
      loading(out);
      try { out.innerHTML = eligibilityHtml(await api('public_check_eligibility', { p }), true); }
      catch (e) { fail(out, e); }
    };
    box.querySelectorAll('input,select').forEach((el) => el.addEventListener('change', run));
    await run();
  }
  function eligibilityHtml(x, staff) {
    const head = `<div class="row" style="gap:8px;flex-wrap:wrap;margin-bottom:10px">
        <span class="pill dark">Usia ${x.year}: ${x.age} tahun</span>
        ${x.minor ? `<span class="pill warn">Di bawah ${x.guardian_age} tahun: data orang tua/wali wajib</span>` : ''}
        ${x.club ? `<span class="pill info">Klub: ${esc(x.club.name)}</span>` : ''}
        ${x.registration_open ? '' : '<span class="pill bad">Pendaftaran sedang ditutup</span>'}</div>`;
    const discs = x.disciplines.map((d) => {
      const ok = d.categories.filter((c) => !c.reason), off = d.categories.filter((c) => c.reason);
      const row = (c) => {
        const a = ageRange(c);
        return `<tr><td><b>${esc(c.name_id)}</b>${c.entry_type === 'pair' ? ' <span class="pill">Pasangan</span>' : ''}${c.jabar_only ? ' <span class="pill gold">Khusus daerah</span>' : ''}
            ${staff ? `<br><span class="tiny muted code">${esc(c.code)}</span>` : ''}${c.note ? `<br><span class="tiny muted">${esc(c.note)}</span>` : ''}</td>
          <td class="small">${esc(a.age)}<br><span class="tiny muted">${esc(a.born)}</span></td>
          <td class="small">${GEN[c.gender] || c.gender}</td><td class="r num">${fmtRp(c.fee)}</td>
          <td class="small">${c.reason ? `<span class="pill bad">Tidak bisa</span><br>${esc(c.reason)}` : `<span class="pill ok">Bisa</span>${c.quota_left != null ? `<br><span class="tiny muted">Sisa kuota klub: ${c.quota_left}</span>` : ''}`}</td></tr>`;
      };
      const tbl = (list) => `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Kategori</th><th>Usia</th><th>Jenis kelamin</th><th class="r">Biaya</th><th>Status</th></tr></thead><tbody>${list.map(row).join('')}</tbody></table></div>`;
      return `<section class="card"><h2 style="margin:0 0 8px;font-size:1.05rem">${esc(d.name_id)} ${d.open ? '' : '<span class="pill bad">Pendaftaran disiplin ditutup</span>'}</h2>
        ${ok.length ? tbl(ok) : '<p class="small muted" style="margin:0">Tidak ada kategori yang bisa diikuti.</p>'}
        ${off.length ? `<details style="margin-top:10px"><summary class="small">${off.length} kategori tidak bisa diikuti (lihat alasannya)</summary>${tbl(off)}</details>` : ''}</section>`;
    }).join('');
    return head + discs + (staff && RULES && RULES.can_edit ? '<p class="small muted">Atlet ingin ikut kategori yang terkunci karena aturannya keliru? Ubah di tab <a href="#/aturan/kategori">Kategori &amp; usia</a>, lalu klub bisa langsung mendaftar dengan data aslinya.</p>' : '');
  }

  // ---------- kategori & usia ----------
  let rulesDisc = null;
  async function rulesCats(box) {
    rulesDisc = rulesDisc && myDiscs().includes(rulesDisc) ? rulesDisc : myDiscs()[0];
    const can = RULES.can_edit;
    const draw = () => {
      const list = CATS.categories.filter((c) => c.discipline === rulesDisc);
      box.innerHTML = `<div class="tabs">${myDiscs().map((k) => `<button type="button" data-d="${k}" aria-selected="${k === rulesDisc}">${DN[k]}</button>`).join('')}</div>
        <div class="row" style="margin-bottom:10px;gap:8px;flex-wrap:wrap"><span class="small muted" style="flex:1">Usia dihitung ${eventYear()} dikurangi tahun lahir.</span>
          ${can ? '<button type="button" class="btn btn-primary btn-sm" id="cat_new">Tambah kategori</button>' : ''}</div>
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Kategori</th><th>Usia</th><th>Jenis kelamin</th><th>Nomor</th><th class="r">Biaya</th><th class="r">Kuota/klub</th><th class="r">Terdaftar</th><th>Status</th><th></th></tr></thead><tbody>
        ${list.map((c) => {
          const a = ageRange(c);
          return `<tr><td><b>${esc(c.name_id)}</b><br><span class="tiny muted code">${esc(c.code)}</span>${c.jabar_only ? ' <span class="pill gold">Khusus daerah</span>' : ''}</td>
            <td class="small">${esc(a.age)}<br><span class="tiny muted">${esc(a.born)}</span></td>
            <td class="small">${GEN[c.gender]}</td><td class="small">${c.entry_type === 'pair' ? 'Pasangan' : 'Perorangan'}</td>
            <td class="r num">${fmtRp(c.fee)}</td><td class="r num">${c.max_per_club || '–'}</td><td class="r num">${c.registered}</td>
            <td>${c.active ? '<span class="pill ok">Aktif</span>' : '<span class="pill">Nonaktif</span>'}</td>
            <td class="r">${can ? rowMenu(`<button type="button" class="btn btn-ghost btn-sm" data-ce="${c.id}">Ubah</button>`,
              [{ label: 'Duplikat', attr: `data-cd="${c.id}"` }, { label: c.active ? 'Nonaktifkan' : 'Aktifkan', attr: `data-ca="${c.id}"` },
               { sep: true }, { label: 'Hapus permanen', attr: `data-cx="${c.id}"`, danger: true }]) : ''}</td></tr>`;
        }).join('') || '<tr><td colspan="9" class="empty">Belum ada kategori.</td></tr>'}</tbody></table></div>`;
      box.querySelectorAll('[data-d]').forEach((b) => b.onclick = () => { rulesDisc = b.dataset.d; draw(); });
      const byId = (id) => CATS.categories.find((c) => c.id === Number(id));
      const nb = box.querySelector('#cat_new'); if (nb) nb.onclick = () => catDialog(null, 'new', draw);
      box.querySelectorAll('[data-ce]').forEach((b) => b.onclick = () => catDialog(byId(b.dataset.ce), 'edit', draw));
      box.querySelectorAll('[data-cd]').forEach((b) => b.onclick = () => catDialog(byId(b.dataset.cd), 'dup', draw));
      box.querySelectorAll('[data-ca]').forEach((b) => b.onclick = async () => {
        const c = byId(b.dataset.ca);
        try { await api('console_update_category', { p_id: c.id, p_patch: { active: !c.active } }); await refreshCats(); JO.toast(c.active ? 'Kategori dinonaktifkan.' : 'Kategori diaktifkan.'); draw(); }
        catch (e) { JO.toast(e.message, 'bad'); }
      });
      box.querySelectorAll('[data-cx]').forEach((b) => b.onclick = async () => {
        const c = byId(b.dataset.cx);
        const reason = await askReason('Hapus ' + c.name_id + '?', 'Alasan penghapusan (masuk Log)', { ok: 'Hapus permanen', okClass: 'btn-bad',
          intro: 'Hanya bisa untuk kategori yang belum pernah dipakai pendaftaran. Kategori yang sudah dipakai cukup dinonaktifkan.' });
        if (!reason) return;
        try { await api('console_delete_category', { p_id: c.id, p_reason: reason }); await refreshCats(); JO.toast('Kategori dihapus.'); draw(); }
        catch (e) { JO.toast(e.message, 'bad'); }
      });
    };
    draw();
  }

  async function catDialog(src, mode, done) {
    const Y = eventYear();
    const c = src || { discipline: rulesDisc, gender: rulesDisc === 'MAG' ? 'M' : 'F', entry_type: 'individual', fee: '', apparatus: [], active: true, level: '', division: '', name_id: '', name_en: '' };
    const disc = c.discipline;
    const ageMin = c.birth_year_max != null ? Y - c.birth_year_max : '', ageMax = c.birth_year_min != null ? Y - c.birth_year_min : '';
    const apps = discApps(disc);
    const title = mode === 'edit' ? 'Ubah kategori' : mode === 'dup' ? 'Duplikat kategori' : 'Tambah kategori ' + DN[disc];
    const r = await dialog({ title, ok: mode === 'edit' ? 'Simpan' : 'Buat kategori', wide: true,
      body: `${mode === 'edit' && c.registered > 0 ? `<p class="note warn small">${c.registered} peserta sudah terdaftar di kategori ini. Bila aturan baru tidak cocok untuk mereka, atletnya ditandai "Tidak sesuai aturan" di Pendaftaran dan Data atlet. Data pendaftaran mereka tidak berubah.</p>` : ''}
        ${mode === 'dup' ? `<p class="small muted">Salinan dari <b>${esc(c.name_id)}</b>. Ubah yang perlu, lalu buat.</p>` : ''}
        <div class="grid-2">
          <div class="field"><label class="f" for="cf_nid">Nama (Indonesia)</label><input id="cf_nid" value="${esc(mode === 'dup' ? c.name_id + ' (salinan)' : c.name_id)}"></div>
          <div class="field"><label class="f" for="cf_nen">Nama (English)</label><input id="cf_nen" value="${esc(c.name_en || '')}"></div>
          <div class="field"><label class="f" for="cf_lv">Level</label><input id="cf_lv" value="${esc(c.level || '')}" placeholder="mis. Level 1, KU 5–6, Junior"></div>
          <div class="field"><label class="f" for="cf_dv">Divisi (opsional)</label><input id="cf_dv" value="${esc(c.division || '')}" placeholder="mis. Profesional, Amatir"></div>
          <div class="field"><label class="f" for="cf_et">Nomor</label><select id="cf_et"><option value="individual">Perorangan</option><option value="pair" ${c.entry_type === 'pair' ? 'selected' : ''}>Pasangan</option></select></div>
          <div class="field"><label class="f" for="cf_g">Jenis kelamin</label><select id="cf_g">${Object.entries(GEN).map(([k, l]) => `<option value="${k}" ${c.gender === k ? 'selected' : ''}>${l}${k === 'X' ? ' (pasangan putra-putri)' : ''}</option>`).join('')}</select></div>
          <div class="field"><label class="f" for="cf_amin">Usia termuda (${Y})</label><input id="cf_amin" type="number" min="0" max="99" value="${ageMin}"><div class="f-hint">Kosongkan bila tanpa batas bawah</div></div>
          <div class="field"><label class="f" for="cf_amax">Usia tertua (${Y})</label><input id="cf_amax" type="number" min="0" max="99" value="${ageMax}"><div class="f-hint">Kosongkan bila tanpa batas atas</div></div>
        </div>
        <p class="note info small" id="cf_prev" style="margin-top:0"></p>
        <div class="grid-3">
          <div class="field"><label class="f" for="cf_fee">Biaya (Rp)</label><input id="cf_fee" type="number" min="0" value="${c.fee === '' ? '' : c.fee}"><div class="f-hint">Hanya untuk pendaftaran baru</div></div>
          <div class="field"><label class="f" for="cf_q">Maks. peserta per klub</label><input id="cf_q" type="number" min="1" value="${c.max_per_club || ''}"><div class="f-hint">Kosongkan bila tanpa batas</div></div>
          <div class="field"><label class="f" for="cf_code">Kode</label><input id="cf_code" value="${mode === 'edit' ? esc(c.code) : ''}" placeholder="${mode === 'edit' ? '' : 'Otomatis'}" style="text-transform:uppercase"></div>
        </div>
        ${apps.length ? `<div class="field"><span class="f">Alat</span><div class="row" style="flex-wrap:wrap">${apps.map((a) => `<label class="check" style="padding:2px 10px 2px 0"><input type="checkbox" data-app="${a.code}" ${(c.apparatus || []).includes(a.code) ? 'checked' : ''}>${esc(a.id)}</label>`).join('')}</div></div>` : ''}
        <label class="check"><input type="checkbox" id="cf_j" ${c.jabar_only ? 'checked' : ''}><span>Khusus daerah (syarat Priangan di tab Aturan umum)</span></label>
        <label class="check"><input type="checkbox" id="cf_a" ${c.active !== false ? 'checked' : ''}><span>Aktif (tampil di formulir pendaftaran)</span></label>`,
      onOk: async (d) => {
        const q = (s) => d.querySelector(s);
        const amin = q('#cf_amin').value.trim(), amax = q('#cf_amax').value.trim();
        if (amin !== '' && amax !== '' && Number(amin) > Number(amax)) throw new Error('Usia termuda tidak boleh lebih besar dari usia tertua.');
        if (q('#cf_et').value === 'individual' && q('#cf_g').value === 'X') throw new Error('Kategori perorangan harus putra atau putri. "Campuran" hanya untuk pasangan.');
        if (q('#cf_fee').value === '') throw new Error('Isi biaya kategori.');
        const p = {
          name_id: q('#cf_nid').value.trim(), name_en: q('#cf_nen').value.trim(), level: q('#cf_lv').value.trim(), division: q('#cf_dv').value.trim(),
          entry_type: q('#cf_et').value, gender: q('#cf_g').value,
          birth_year_min: amax === '' ? '' : String(Y - Number(amax)), birth_year_max: amin === '' ? '' : String(Y - Number(amin)),
          fee: Number(q('#cf_fee').value), max_per_club: q('#cf_q').value.trim(), jabar_only: q('#cf_j').checked, active: q('#cf_a').checked,
          apparatus: [...d.querySelectorAll('[data-app]:checked')].map((x) => x.dataset.app) };
        const code = q('#cf_code').value.trim().toUpperCase();
        if (mode === 'edit') {
          const patch = {};
          Object.entries(p).forEach(([k, val]) => {
            const old = c[k];
            if (k === 'apparatus') { if ((old || []).join() !== val.join()) patch[k] = val; return; }
            if (typeof val === 'boolean') { if (val !== !!old) patch[k] = val; return; }
            if (String(old == null ? '' : old) !== String(val)) patch[k] = val;
          });
          if (code && code !== c.code) patch.code = code;
          if (!Object.keys(patch).length) return { none: true };
          await api('console_update_category', { p_id: c.id, p_patch: patch });
          return { id: c.id };
        }
        const x = await api('console_create_category', { p: Object.assign(p, { discipline: disc, code, copied_from: mode === 'dup' ? c.code : null,
          medal_rule: mode === 'dup' ? c.medal_rule : undefined, sort: mode === 'dup' ? c.sort : undefined,
          label_style: mode === 'dup' && /^kelahiran/i.test(c.age_label || '') ? 'kelahiran' : null }) });
        return { id: x.created_id };
      } });
    if (!r) return;
    if (r.none) { JO.toast('Tidak ada perubahan.'); return; }
    await refreshCats();
    let msg = mode === 'edit' ? 'Kategori disimpan.' : 'Kategori dibuat.';
    if (mode === 'edit') {
      try { const bad = await api('console_athletes', { p_filter: { flag: 'aturan', category: r.id } }); if (bad.length) msg += ` ${bad.length} atlet kini tidak sesuai aturan kategori ini dan ditandai di Data atlet.`; } catch (e) { /* abaikan */ }
    }
    JO.toast(msg);
    done();
  }
  // pratinjau usia di dialog kategori
  document.addEventListener('input', (e) => {
    if (!e.target.matches || !e.target.matches('#cf_amin, #cf_amax')) return;
    const d = e.target.closest('dialog'); const Y = eventYear();
    const a = d.querySelector('#cf_amin').value.trim(), b = d.querySelector('#cf_amax').value.trim();
    const R = ageRange({ birth_year_max: a === '' ? null : Y - Number(a), birth_year_min: b === '' ? null : Y - Number(b) });
    d.querySelector('#cf_prev').textContent = `Label otomatis: ${R.age} · ${R.born}`;
  });
  if (document.getElementById('dlg')) new MutationObserver(() => {
    const p = document.querySelector('dialog[open] #cf_prev');
    if (p && !p.textContent) p.closest('dialog').querySelector('#cf_amin').dispatchEvent(new Event('input', { bubbles: true }));
  }).observe(document.getElementById('dlg'), { childList: true });

  // ---------- aturan umum ----------
  async function rulesGeneral(box) {
    const R = RULES, r = R.rules, s = R.settings, D = R.defaults, can = R.can_edit;
    const dis = can ? '' : 'disabled';
    const num = (id, val, def, attrs, hint) => `<div class="field"><label class="f" for="${id}">${attrs.label}</label><input id="${id}" type="number" ${attrs.min != null ? `min="${attrs.min}"` : ''} ${attrs.max != null ? `max="${attrs.max}"` : ''} value="${esc(val)}" ${dis}>
      <div class="f-hint">${hint || ''}${def != null ? `${hint ? ' · ' : ''}Awal: ${esc(def)}` : ''}</div></div>`;
    const provSel = (id, val) => `<select id="${id}" ${dis}><option value="">Tidak diperiksa</option>${window.JO_REGIONS.provinces.map((p) => `<option ${p === val ? 'selected' : ''}>${esc(p)}</option>`).join('')}</select>`;
    const levelsFor = (code) => ((R.disciplines.find((d) => d.code === code) || {}).levels || []);
    box.innerHTML = `
      <section class="card"><h2 style="font-size:1.05rem;margin:0 0 10px">Kategori per atlet</h2>
        <p class="small muted">Satu atlet ikut satu kategori per disiplin. Disiplin yang dicentang membolehkan satu nomor perorangan ditambah satu nomor pasangan.</p>
        <div class="row" style="flex-wrap:wrap">${R.disciplines.map((d) => `<label class="check" style="padding:4px 14px 4px 0"><input type="checkbox" data-pwi="${d.code}" ${(r.pair_with_individual || []).includes(d.code) ? 'checked' : ''} ${dis}><span>${esc(d.name_id)}</span></label>`).join('')}</div></section>
      <section class="card"><h2 style="font-size:1.05rem;margin:0 0 10px">Pendaftaran & pembayaran</h2><div class="grid-2">
        ${num('ru_max', s.max_athletes, 10, { label: 'Maks. atlet per pendaftaran', min: 1, max: 100 }, 'Termasuk anggota khusus beregu')}
        ${num('ru_qris', s.qris_cap, 10000000, { label: 'Batas satu transaksi QRIS (Rp)', min: 100000 })}
        ${num('ru_pm', r.proof_minutes, D.proof_minutes, { label: 'Batas unggah bukti bayar (menit)', min: 0, max: 1440 }, '0 = tidak dihapus otomatis')}
        ${num('ru_rate', r.rate_per_hour, D.rate_per_hour, { label: 'Maks. pendaftaran per perangkat per jam', min: 1, max: 1000 })}
        ${num('ru_ga', r.guardian_age, D.guardian_age, { label: 'Data orang tua/wali wajib di bawah usia', min: 0, max: 30 }, '0 = tidak pernah wajib')}
      </div></section>
      <section class="card"><h2 style="font-size:1.05rem;margin:0 0 10px">Kategori khusus daerah (Priangan)</h2>
        <p class="small muted">Berlaku untuk kategori yang ditandai "Khusus daerah". Syarat saat ini: ${esc(priDesc(r.priangan))}.</p>
        <label class="check"><input type="checkbox" id="ru_pwni" ${r.priangan.wni ? 'checked' : ''} ${dis}><span>Khusus atlet WNI</span></label>
        <label class="check"><input type="checkbox" id="ru_pwna" ${r.priangan.wna_club ? 'checked' : ''} ${dis}><span>Kecuali atlet WNA dari klub di provinsi klub di bawah (alamat identitas tidak dicek)</span></label>
        <div class="grid-2">
          <div class="field"><label class="f" for="ru_pap">Provinsi alamat identitas atlet</label>${provSel('ru_pap', r.priangan.athlete_province)}</div>
          <div class="field"><label class="f" for="ru_pcp">Provinsi klub</label>${provSel('ru_pcp', r.priangan.club_province)}</div></div></section>
      <section class="card"><h2 style="font-size:1.05rem;margin:0 0 10px">Dokumen atlet</h2>
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Dokumen</th><th>Atlet WNI</th><th>Atlet WNA</th></tr></thead><tbody>
        ${DOC_SLOTS.map(([k, l]) => `<tr><td>${esc(l)}</td>${['WNI', 'WNA'].map((n) => `<td><select data-doc="${n}:${k}" ${dis}>${Object.entries(DOC_ST).map(([v2, l2]) => `<option value="${v2}" ${r.docs[n][k] === v2 ? 'selected' : ''}>${l2}</option>`).join('')}</select></td>`).join('')}</tr>`).join('')}
        </tbody></table></div><p class="small muted">Pas foto dipakai di AIC. Bila dibuat opsional, atlet tanpa pas foto mendapat AIC tanpa foto.</p></section>
      <section class="card"><h2 style="font-size:1.05rem;margin:0 0 10px">Beregu</h2>
        ${['MAG', 'WAG'].filter((k) => levelsFor(k).length).map((k) => `<div class="field"><span class="f">Level beregu ${DN[k]}</span><div class="row" style="flex-wrap:wrap">
          ${levelsFor(k).sort((a, b) => a.localeCompare(b, 'id', { numeric: true })).map((lv) => `<label class="check" style="padding:2px 12px 2px 0"><input type="checkbox" data-tl="${k}" value="${esc(lv)}" ${((s.team_levels || {})[k] || []).includes(lv) ? 'checked' : ''} ${dis}><span>${esc(lv)}</span></label>`).join('')}</div></div>`).join('')}
        <div class="grid-3">
          ${num('ru_tmax', s.team_max, 6, { label: 'Maks. pesenam per tim', min: 1, max: 20 })}
          ${num('ru_tcnt', s.team_counting, 4, { label: 'Nilai terbaik yang dihitung', min: 1, max: 20 })}
          ${num('ru_tfee', s.team_fee, 650000, { label: 'Biaya per tim (Rp)', min: 0 })}</div></section>
      <section class="card"><h2 style="font-size:1.05rem;margin:0 0 10px">Pendaftaran massal</h2><div class="grid-3">
        ${num('ru_bmin', s.bulk_min, 30, { label: 'Minimal atlet', min: 1, max: 250 })}
        ${num('ru_bmax', s.bulk_max, 250, { label: 'Maksimal atlet', min: 1, max: 250 }, 'Batas sistem 250')}
        ${num('ru_bday', s.bulk_days, 7, { label: 'Masa berlaku kode (hari)', min: 1, max: 30 })}</div></section>
      ${can ? '<div class="row" style="justify-content:flex-end;margin-top:14px"><button type="button" class="btn btn-primary" id="ru_save">Simpan aturan</button></div>' : ''}`;
    const sb = box.querySelector('#ru_save');
    if (!sb) return;
    const val = (id) => box.querySelector('#' + id).value.trim();
    sb.onclick = async () => {
      const docs = { WNI: {}, WNA: {} };
      box.querySelectorAll('[data-doc]').forEach((el) => { const [n, k] = el.dataset.doc.split(':'); docs[n][k] = el.value; });
      const tl = {};
      box.querySelectorAll('[data-tl]').forEach((el) => { if (el.checked) (tl[el.dataset.tl] = tl[el.dataset.tl] || []).push(el.value); });
      const rules = {
        pair_with_individual: [...box.querySelectorAll('[data-pwi]:checked')].map((x) => x.dataset.pwi),
        proof_minutes: Number(val('ru_pm')), rate_per_hour: Number(val('ru_rate')), guardian_age: Number(val('ru_ga')),
        priangan: { wni: box.querySelector('#ru_pwni').checked, wna_club: box.querySelector('#ru_pwna').checked, athlete_province: val('ru_pap'), club_province: val('ru_pcp') }, docs };
      const settings = { max_athletes: Number(val('ru_max')), qris_cap: Number(val('ru_qris')), team_max: Number(val('ru_tmax')),
        team_counting: Number(val('ru_tcnt')), team_fee: Number(val('ru_tfee')), bulk_min: Number(val('ru_bmin')), bulk_max: Number(val('ru_bmax')),
        bulk_days: Number(val('ru_bday')), team_levels: Object.assign({}, s.team_levels || {}, { MAG: tl.MAG || [], WAG: tl.WAG || [] }) };
      Object.keys(settings.team_levels).forEach((k) => { if (!settings.team_levels[k].length) delete settings.team_levels[k]; });
      // ringkasan perubahan untuk konfirmasi
      const L = { pair_with_individual: 'Disiplin dengan nomor pasangan tambahan', proof_minutes: 'Batas unggah bukti bayar (menit)', rate_per_hour: 'Maks. pendaftaran per perangkat per jam',
        guardian_age: 'Data wali wajib di bawah usia', priangan: 'Syarat khusus daerah', docs: 'Dokumen atlet', max_athletes: 'Maks. atlet per pendaftaran', qris_cap: 'Batas transaksi QRIS',
        team_max: 'Maks. pesenam per tim', team_counting: 'Nilai terbaik tim', team_fee: 'Biaya beregu', bulk_min: 'Minimal atlet massal', bulk_max: 'Maksimal atlet massal', bulk_days: 'Masa berlaku kode massal', team_levels: 'Level beregu' };
      const same = (a, b) => JSON.stringify(a) === JSON.stringify(b);
      const norm = (o) => (o && typeof o === 'object' && !Array.isArray(o) ? Object.keys(o).sort().reduce((m, k) => { m[k] = norm(o[k]); return m; }, {}) : o);
      const changed = [];
      Object.entries(rules).forEach(([k, x]) => { if (!same(norm(x), norm(k === 'docs' ? r.docs : r[k]))) changed.push(L[k]); });
      Object.entries(settings).forEach(([k, x]) => { if (!same(norm(x), norm(s[k]))) changed.push(L[k]); });
      if (!changed.length) { JO.toast('Tidak ada perubahan.'); return; }
      const ok = await dialog({ title: 'Simpan aturan?', ok: 'Simpan dan berlakukan',
        body: `<p>Yang berubah:</p><ul>${changed.map((x) => `<li>${esc(x)}</li>`).join('')}</ul><p class="small muted">Langsung berlaku untuk pendaftaran berikutnya dan tercatat di Log.</p>` });
      if (!ok) return;
      try { RULES = await api('console_save_rules', { p: { rules, settings } }); JO.toast('Aturan disimpan dan langsung berlaku.'); rulesGeneral(box); }
      catch (e) { JO.toast(e.message, 'bad'); }
    };
  }

  // =====================================================================
  //  KATEGORI
  // =====================================================================
  async function pageCategories(v) {
    await refreshCats();
    let disc = myDiscs()[0];
    const draw = () => {
      const d = CATS.disciplines.find((x) => x.code === disc);
      const list = CATS.categories.filter((c) => c.discipline === disc);
      v.innerHTML = `<h1>Kategori</h1>${isTD() ? `<p class="muted">${roMode()}: hanya baca.</p>` : ''}
        ${isSuper() ? '<p class="small muted">Tambah, duplikat, atau hapus kategori dan ubah batas usia di <a href="#/aturan/kategori">Aturan pendaftaran</a>.</p>' : ''}
        <div class="tabs">${myDiscs().map((k) => `<button data-d="${k}" aria-selected="${k === disc}">${DN[k]}</button>`).join('')}</div>
        ${d ? `<div class="row" style="margin-bottom:12px"><span>Pendaftaran ${DN[disc]}: <strong>${d.registration_open ? 'dibuka' : 'ditutup'}</strong></span>
          ${isSuper() ? `<button class="btn btn-ghost btn-sm" id="dtoggle">${d.registration_open ? 'Tutup pendaftaran disiplin ini' : 'Buka pendaftaran'}</button>` : ''}
          <span class="small muted">Kontak: ${esc(d.contact_name || '-')} ${esc(d.contact_phone || '')}</span></div>
        <div class="row" style="margin:-4px 0 12px;gap:14px;flex-wrap:wrap"><span class="small">Tutup otomatis: <strong>${d.close_at ? esc(dt(d.close_at)) + ' WIB' : 'tidak dijadwalkan'}</strong>${d.close_shown_at && d.close_at && d.close_shown_at !== d.close_at ? ` <span class="muted">(diumumkan ke publik ${esc(dt(d.close_shown_at))} WIB)</span>` : ''}</span>
          <span class="small">Batas bayar pendaftaran biasa: <strong>${d.pay_until ? esc(dt(d.pay_until)) + ' WIB' : 'tidak ada (ikut batas umum)'}</strong></span>
          ${isSuper() ? '<button class="btn btn-ghost btn-sm" id="dsched">Ubah jadwal</button>' : ''}</div>` : ''}
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Kategori</th><th>Tahun lahir</th><th>Alat</th><th class="r">Biaya</th><th class="r">Terdaftar</th><th class="r">Lunas</th><th class="r">Priangan</th><th>Catatan</th><th></th></tr></thead><tbody>
        ${list.map((c) => {
          const warn = [];
          if (c.registered > 0 && c.registered < 3 && disc !== 'AER') warn.push('Kurang dari 3: gabungkan');
          if (disc === 'AER' && c.registered > 0 && (c.registered < 4 || c.delegations < 3)) warn.push('Aturan eksibisi: <4 peserta atau <3 delegasi');
          if (c.exhibition) warn.push('Eksibisi');
          if (!c.active) warn.push('Nonaktif');
          return `<tr><td><div class="stk"><span class="stk-k">${esc(c.code)}</span><b class="stk-t">${esc(c.name_id)}</b></div></td>
            <td class="small num" style="white-space:nowrap">${c.birth_year_min || '…'}–${c.birth_year_max || '…'}</td><td><div class="app-chips">${(c.apparatus || []).map((a) => `<span>${esc(a)}</span>`).join('')}</div></td>
            <td class="r num">${fmtRp(c.fee)}</td><td class="r num">${c.registered}</td><td class="r num">${c.paid}</td><td class="r num">${c.priangan}</td>
            <td class="small">${warn.map((w) => `<span class="pill warn">${esc(w)}</span>`).join(' ')}${c.note ? `<br>${esc(c.note)}` : ''}</td>
            <td style="white-space:nowrap">${isAdmin() && c.registered > 0 ? `<button class="btn btn-ghost btn-sm" data-merge="${c.id}" title="Pindahkan atlet kategori ini ke kategori lain">Gabungkan…</button> ` : ''}${isAdmin() ? `<button class="btn btn-ghost btn-sm" data-edit="${c.id}">Ubah</button>` : ''}</td></tr>`;
        }).join('')}</tbody></table></div>`;
      v.querySelectorAll('[data-d]').forEach((b) => b.onclick = () => { disc = b.dataset.d; draw(); });
      const dt_ = v.querySelector('#dtoggle');
      if (dt_) dt_.onclick = async () => { try { await api('console_update_discipline', { p_code: disc, p_patch: { registration_open: !d.registration_open } }); await refreshCats(); draw(); } catch (e) { JO.toast(e.message, 'bad'); } };
      const ds_ = v.querySelector('#dsched');
      if (ds_) ds_.onclick = async () => {
        // datetime-local dalam WIB (UTC+7), dikirim sebagai waktu ber-zona +07:00
        const loc = (x) => { if (!x) return ''; const t = new Date(new Date(x).getTime() + 7 * 3600e3); return t.toISOString().slice(0, 16); };
        const iso = (x) => (x ? x + ':00+07:00' : '');
        const r = await dialog({ title: `Jadwal ${DN[disc]}`, body: `
          <div class="field"><label class="f" for="ds_close">Tutup pendaftaran otomatis (WIB)</label><input id="ds_close" type="datetime-local" value="${loc(d.close_at)}">
            <p class="tiny muted">Pada waktu ini sakelar pendaftaran disiplin dimatikan otomatis. Kosongkan bila tidak dijadwalkan.</p></div>
          <div class="field"><label class="f" for="ds_pay">Batas bayar pendaftaran biasa (WIB)</label><input id="ds_pay" type="datetime-local" value="${loc(d.pay_until)}">
            <p class="tiny muted">Pendaftaran biasa (bukan massal, QRIS) yang belum mengunggah bukti bayar sampai waktu ini dibatalkan otomatis. Data tetap tersimpan dan bisa dipulihkan. Pendaftaran yang sudah mengunggah bukti tidak tersentuh. Batch pendaftaran massal ikut batas bayar massal.</p></div>`,
          onOk: (x) => api('console_update_discipline', { p_code: disc, p_patch: { close_at: iso(x.querySelector('#ds_close').value), pay_until: iso(x.querySelector('#ds_pay').value) } }) });
        if (r) { await refreshCats(); draw(); JO.toast('Jadwal disimpan.', 'ok'); }
      };
      v.querySelectorAll('[data-edit]').forEach((b) => b.onclick = () => editCategory(CATS.categories.find((c) => c.id === Number(b.dataset.edit)), draw));
      v.querySelectorAll('[data-merge]').forEach((b) => b.onclick = () => mergeCategory(CATS.categories.find((c) => c.id === Number(b.dataset.merge)), draw));
    };
    draw();
  }
  // Gabungkan: pindahkan semua (atau sebagian) atlet satu kategori ke kategori lain sekaligus
  async function mergeCategory(c, done) {
    let ents;
    try { ents = await api('console_category_entries', { p_category: c.id }); } catch (e) { JO.toast(e.message, 'bad'); return; }
    if (!ents.length) { JO.toast('Kategori ini tidak berisi atlet.'); return; }
    const targets = CATS.categories.filter((x) => x.discipline === c.discipline && x.entry_type === c.entry_type && x.id !== c.id)
      .sort((a, b) => (b.active - a.active) || (a.sort - b.sort));
    if (!targets.length) { JO.toast('Tidak ada kategori tujuan yang sejenis.', 'bad'); return; }
    const yr = (d) => String(d || '').slice(0, 4);
    const row = (e) => `<tr data-row="${e.id}"><td><input type="checkbox" data-pick="${e.id}" ${e.scored ? 'disabled' : 'checked'} aria-label="Pilih ${esc(e.athletes.map((a) => a.name).join(' & '))}"></td>
      <td>${e.athletes.map((a) => `<b>${esc(a.name)}</b> <span class="tiny muted">${yr(a.birth_date)}${a.no ? ' · ' + esc(a.no) : ''}</span>`).join('<br>')}</td>
      <td class="small">${esc(e.club)}<br><a class="tiny" href="#/pendaftaran/${e.submission_id}" target="_blank" rel="noopener">${esc(e.code)}</a></td>
      <td class="small">${e.sub_status === 'lunas' ? '<span class="pill ok">Lunas</span>' : `<span class="pill">${esc(e.sub_status)}</span>`}${e.status !== 'aktif' ? ` <span class="pill bad">${esc(e.status)}</span>` : ''}${e.scored ? ' <span class="pill bad">sudah dinilai</span>' : ''}</td>
      <td class="small" data-mm></td></tr>`;
    const p = dialog({ title: 'Gabungkan ' + c.name_id, ok: 'Pindahkan', okClass: 'btn-primary', wide: true,
      body: `<p class="small muted">${ents.length} atlet di ${esc(c.code)}. Biaya mengikuti kategori tujuan; start list atlet yang dipindah dikosongkan.</p>
        <div class="field"><label class="f" for="mg_to">Ke kategori</label><select id="mg_to">${targets.map((x) => `<option value="${x.id}">${esc(x.name_id)} (${x.registered} terdaftar${x.fee !== c.fee ? ', biaya ' + fmtRp(x.fee) : ''})${x.active ? '' : ' · nonaktif'}</option>`).join('')}</select></div>
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th><input type="checkbox" id="mg_all" checked aria-label="Pilih semua"></th><th>Atlet</th><th>Klub</th><th>Status</th><th>Cek usia/jenis kelamin</th></tr></thead><tbody>${ents.map(row).join('')}</tbody></table></div>
        <p class="small" id="mg_sum" style="margin-top:8px"></p>
        ${isSuper() ? '<label class="check"><input type="checkbox" id="mg_close"> Tutup kategori ini dari formulir pendaftaran (hanya bisa bila semua atlet dipindah)</label>' : ''}
        <label class="f" for="mg_why" style="margin-top:10px">Alasan (tercatat di Log tiap atlet)</label><textarea id="mg_why" placeholder="mis. digabung karena peserta kurang dari 3, disetujui TD"></textarea>`,
      onOk: async (d) => {
        const ids = [...d.querySelectorAll('[data-pick]:checked')].map((x) => x.dataset.pick);
        const cl = d.querySelector('#mg_close');
        await api('console_merge_category', { p_from: c.id, p_to: Number(d.querySelector('#mg_to').value), p_entries: ids,
          p_reason: d.querySelector('#mg_why').value.trim(), p_close: !!(cl && cl.checked) });
        return { n: ids.length };
      } });
    const upd = () => {
      const to = targets.find((x) => x.id === Number(dlg.querySelector('#mg_to').value));
      ents.forEach((e) => { const mm = e.athletes.map((a) => catMismatch(to, a)).filter(Boolean)[0];
        dlg.querySelector(`[data-row="${e.id}"] [data-mm]`).innerHTML = mm ? `<span class="pill warn">tidak sesuai: ${esc(mm)}</span>` : '<span class="tiny muted">sesuai</span>'; });
      const picks = [...dlg.querySelectorAll('[data-pick]')]; const n = picks.filter((x) => x.checked).length;
      const all = picks.every((x) => x.checked);
      dlg.querySelector('#mg_all').checked = all;
      dlg.querySelector('#mg_sum').innerHTML = `Dipindah: <b>${n}</b> atlet. Setelah digabung, ${esc(to.name_id)} berisi <b>${to.registered + n}</b> atlet${n < ents.length ? `; ${ents.length - n} atlet tetap di kategori ini` : ''}.`;
      const cl = dlg.querySelector('#mg_close'); if (cl) { cl.disabled = !all; if (!all) cl.checked = false; }
      dlg.querySelector('[data-ok]').textContent = n ? `Pindahkan ${n} atlet` : 'Simpan';
    };
    dlg.querySelector('#mg_to').onchange = upd;
    dlg.querySelectorAll('[data-pick]').forEach((x) => x.onchange = upd);
    dlg.querySelector('#mg_all').onchange = (ev) => { dlg.querySelectorAll('[data-pick]:not(:disabled)').forEach((x) => { x.checked = ev.target.checked; }); upd(); };
    upd();
    const r = await p;
    if (r) { JO.toast(`${r.n} atlet dipindahkan.`); await refreshCats(); done(); }
  }
  async function editCategory(c, done) {
    const sup = isSuper();
    const apps = discApps(c.discipline);
    const r = await dialog({ title: 'Ubah kategori', ok: 'Simpan', wide: true,
      body: `<p><strong>${esc(c.name_id)}</strong></p>
        ${sup ? `<div class="grid-2">
          <div class="field"><label class="f">Nama (Indonesia)</label><input data-k="name_id" value="${esc(c.name_id)}"></div>
          <div class="field"><label class="f">Nama (English)</label><input data-k="name_en" value="${esc(c.name_en)}"></div>
          <div class="field"><label class="f">Lahir paling awal (tahun)</label><input data-k="birth_year_min" type="number" value="${c.birth_year_min || ''}"><div class="f-hint">Kosongkan bila tanpa batas</div></div>
          <div class="field"><label class="f">Lahir paling akhir (tahun)</label><input data-k="birth_year_max" type="number" value="${c.birth_year_max || ''}"></div>
          <div class="field"><label class="f">Biaya (Rp)</label><input data-k="fee" type="number" value="${c.fee}"><div class="f-hint">Hanya berlaku untuk pendaftaran baru</div></div>
          <div class="field"><label class="f">Maks. peserta per klub</label><input data-k="max_per_club" type="number" value="${c.max_per_club || ''}"></div></div>
          <div class="field"><span class="f">Alat</span><div class="row">${apps.map((a) => `<label class="check" style="padding:2px 8px 2px 0"><input type="checkbox" data-app="${a.code}" ${c.apparatus.includes(a.code) ? 'checked' : ''}>${esc(a.id)}</label>`).join('')}</div></div>
          <div class="grid-3">
            <div class="field"><label class="f">Medali serba bisa s.d. peringkat</label><input id="mr_places" type="number" min="1" max="10" value="${(c.medal_rule && c.medal_rule.places) || 3}"></div>
            <div class="field"><label class="f">Penghargaan serba bisa s.d. peringkat</label><input id="mr_aa" type="number" min="1" max="10" value="${(c.medal_rule && (c.medal_rule.aa_places || c.medal_rule.places)) || 3}"><div class="f-hint">Mis. 6 = peringkat 4–6 medali mini</div></div>
            <div class="field"><label class="f">Maks. pesenam per klub per penghargaan</label><input id="mr_cap" type="number" min="0" max="10" value="${(c.medal_rule && c.medal_rule.club_cap) || ''}"><div class="f-hint">Kosongkan bila tanpa batas</div></div></div>
          <label class="check"><input type="checkbox" id="mr_app" ${c.medal_rule && c.medal_rule.apparatus_medals ? 'checked' : ''}>Medali per alat (${c.medal_rule && c.medal_rule.app_split ? 'festival ' + c.medal_rule.app_split.join('/') + ' persen' : 'peringkat 1–3 setiap alat'})</label>
          <label class="check"><input type="checkbox" data-b="active" ${c.active ? 'checked' : ''}>Aktif (tampil di formulir pendaftaran)</label>` : ''}
        <label class="check"><input type="checkbox" data-b="exhibition" ${c.exhibition ? 'checked' : ''}>Eksibisi (medali tidak dihitung di tabel perolehan)</label>
        <div class="field"><label class="f">Catatan internal</label><textarea data-k="note">${esc(c.note || '')}</textarea></div>
        ${!sup ? '<p class="small muted">Perubahan usia, biaya, dan alat hanya bisa dilakukan superadmin.</p>' : ''}`,
      onOk: async (d) => {
        const patch = {};
        d.querySelectorAll('[data-k]').forEach((i) => { const k = i.dataset.k; const old = c[k] == null ? '' : String(c[k]); if (i.value !== old) patch[k] = i.value; });
        d.querySelectorAll('[data-b]').forEach((i) => { if (i.checked !== c[i.dataset.b]) patch[i.dataset.b] = i.checked; });
        if (sup) {
          const apps2 = [...d.querySelectorAll('[data-app]:checked')].map((x) => x.dataset.app); if (apps2.join() !== c.apparatus.join()) patch.apparatus = apps2;
          const mr = { type: 'rank', places: Number(d.querySelector('#mr_places').value) || 3 };
          const aa = Number(d.querySelector('#mr_aa').value) || mr.places; if (aa > mr.places) mr.aa_places = aa;
          if (d.querySelector('#mr_app').checked) { mr.apparatus_medals = true; if (c.medal_rule && c.medal_rule.app_split) mr.app_split = c.medal_rule.app_split; }
          const cap = Number(d.querySelector('#mr_cap').value); if (cap > 0) mr.club_cap = cap;
          const o = c.medal_rule || {};
          const norm = (x) => JSON.stringify({ p: x.places || 3, a: x.aa_places || x.places || 3, m: !!x.apparatus_medals, c: x.club_cap || 0 });
          if (norm(mr) !== norm(o)) patch.medal_rule = mr;
        }
        if (!Object.keys(patch).length) return true;
        CATS = await api('console_update_category', { p_id: c.id, p_patch: patch }).then(() => api('console_categories', { p_discipline: null }));
        return true;
      } });
    if (r) { JO.toast('Kategori disimpan.'); done(); }
  }

  // =====================================================================
  //  START LIST
  // =====================================================================
  const slState = { disc: '', cat: '' };
  async function pageStartlist(v) {
    await refreshCats();
    if (!slState.disc) slState.disc = myDiscs()[0];
    v.innerHTML = `<h1>Start list</h1><p class="muted">Hanya atlet lunas.</p>
      <div class="bar"><div class="field"><label class="f" for="sd">Disiplin</label><select id="sd">${myDiscs().map((d) => `<option value="${d}" ${slState.disc === d ? 'selected' : ''}>${DN[d]}</option>`).join('')}</select></div>
        <div id="catslot" style="flex:1;display:flex"></div></div>
      <section class="card" id="sess"></section><div id="sl" style="margin-top:16px"></div>`;
    const drawCat = () => {
      v.querySelector('#catslot').innerHTML = catSelect('sc', slState.disc, slState.cat);
      v.querySelector('#sc').onchange = (e) => { slState.cat = e.target.value; loadList(); };
    };
    let sessions = [];
    const drawSessions = async () => {
      sessions = await api('console_sessions', { p_discipline: slState.disc });
      const box = v.querySelector('#sess');
      box.innerHTML = `<h2>Sesi ${DN[slState.disc]}</h2>
        ${sessions.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Nama sesi</th><th>Hari</th><th>Mulai</th><th></th></tr></thead><tbody>
        ${sessions.map((s) => `<tr><td>${esc(s.name)}</td><td>${s.day ? JO.fmtDate(s.day, { weekday: 'long', day: 'numeric', month: 'long' }) : '–'}</td><td>${s.start_time ? s.start_time.slice(0, 5) : '–'}</td>
          <td class="r">${isTD() ? '' : rowMenu(`<button class="btn btn-ghost btn-sm" data-se="${s.id}">Ubah</button>`, [{ label: 'Hapus sesi', attr: `data-sx="${s.id}"`, danger: true }])}</td></tr>`).join('')}</tbody></table></div>` : `<p class="small muted">Belum ada sesi.${isTD() ? '' : ' Tambahkan sesi lomba (mis. "Sesi 1 Minggu pagi").'}</p>`}
        ${isTD() ? '' : '<button class="btn btn-ghost btn-sm" id="sadd" style="margin-top:10px">Tambah sesi</button>'}`;
      const edit = async (s) => {
        const r = await dialog({ title: s ? 'Ubah sesi' : 'Tambah sesi',
          body: `<div class="field"><label class="f">Nama sesi</label><input id="sn" value="${esc(s ? s.name : '')}" placeholder="Sesi 1"></div>
            <div class="grid-2"><div class="field"><label class="f">Hari</label><input id="sday" type="date" value="${esc(s ? s.day || '' : '')}"></div>
            <div class="field"><label class="f">Jam mulai</label><input id="st" type="time" value="${esc(s && s.start_time ? s.start_time.slice(0, 5) : '')}"></div></div>
            <div class="field"><label class="f">Urutan tampil sesi</label><input id="so" type="number" value="${s ? s.sort : sessions.length + 1}"></div>`,
          onOk: async (d) => { await api('console_save_session', { p: { id: s ? s.id : null, discipline: slState.disc, name: d.querySelector('#sn').value, day: d.querySelector('#sday').value, start_time: d.querySelector('#st').value, sort: Number(d.querySelector('#so').value || 0) } }); return true; } });
        if (r) { await drawSessions(); loadList(); }
      };
      if (box.querySelector('#sadd')) box.querySelector('#sadd').onclick = () => edit(null);
      box.querySelectorAll('[data-se]').forEach((b) => b.onclick = () => edit(sessions.find((x) => x.id === Number(b.dataset.se))));
      box.querySelectorAll('[data-sx]').forEach((b) => b.onclick = async () => {
        if (!(await dialog({ title: 'Hapus sesi?', ok: 'Hapus', okClass: 'btn-bad', body: '<p>Atlet di sesi ini akan kehilangan penempatan sesinya (grup dan urutan tetap).</p>' }))) return;
        try { await api('console_delete_session', { p_id: Number(b.dataset.sx) }); await drawSessions(); loadList(); } catch (e) { JO.toast(e.message, 'bad'); }
      });
    };
    const loadList = async () => {
      const box = v.querySelector('#sl');
      if (!slState.cat) { box.innerHTML = '<p class="empty">Pilih kategori untuk mengatur urutan.</p>'; return; }
      loading(box);
      const D = await api('console_startlist', { p_category: Number(slState.cat) });
      const c = D.category;
      box.innerHTML = `<section class="card"><div class="row" style="justify-content:space-between"><h2 style="margin:0">${esc(c.name_id)}</h2>
          ${c.startlist_published ? '<span class="pill ok">Dipublikasikan</span>' : '<span class="pill">Belum dipublikasikan</span>'}</div>
        ${D.unpaid ? `<p class="note warn small" style="margin-top:10px">${D.unpaid} entri belum lunas dan tidak masuk start list.</p>` : ''}
        ${D.entries.length ? `<div class="tbl-wrap" style="margin-top:12px"><table class="tbl"><thead><tr><th>Atlet</th><th>Klub</th><th>Sesi</th><th>Grup</th><th>Urutan</th></tr></thead><tbody>
          ${D.entries.map((e) => `<tr data-e="${e.entry_id}"><td><div class="stk">${e.athletes.map((a) => `${a.athlete_no ? `<span class="bib">${esc(a.athlete_no)}</span>` : ''}<b class="stk-t">${esc(a.name)}</b>`).join('')}${e.status === 'dns' ? '<span class="pill bad">DNS</span>' : ''}${e.priangan_status === 'disetujui' ? '<span class="pill info">Priangan</span>' : ''}</div></td>
            <td class="small">${esc(e.club)}</td>
            <td><select data-f="session_id"><option value="">–</option>${D.sessions.map((s) => `<option value="${s.id}" ${e.session_id === s.id ? 'selected' : ''}>${esc(s.name)}</option>`).join('')}</select></td>
            <td><input data-f="group_no" type="number" min="1" style="width:70px" value="${e.group_no || ''}"></td>
            <td><input data-f="start_order" type="number" min="1" style="width:80px" value="${e.start_order || ''}"></td></tr>`).join('')}</tbody></table></div>
          ${isTD() ? '' : `<div class="sticky-actions"><button class="btn btn-dark" id="save">Simpan</button>
            <button class="btn btn-ghost" id="draw" ${c.startlist_published ? 'disabled' : ''}>Undi urutan acak</button>
            <button class="btn btn-ghost" id="allsess">Isi semua dengan sesi pertama, grup 1</button>
            <button class="btn ${c.startlist_published ? 'btn-bad' : 'btn-primary'}" id="pub">${c.startlist_published ? 'Tarik dari situs' : 'Publikasikan'}</button></div>`}`
          : '<p class="empty">Belum ada atlet lunas di kategori ini.</p>'}</section>`;
      const rows = () => [...box.querySelectorAll('tr[data-e]')].map((tr) => ({ entry_id: tr.dataset.e,
        session_id: tr.querySelector('[data-f=session_id]').value, group_no: tr.querySelector('[data-f=group_no]').value, start_order: tr.querySelector('[data-f=start_order]').value }));
      if (isTD()) box.querySelectorAll('tr[data-e] select, tr[data-e] input').forEach((x) => { x.disabled = true; });
      const sv = box.querySelector('#save');
      if (!sv) return;
      sv.onclick = async () => { try { await api('console_save_startlist', { p_category: c.id, p_rows: rows() }); JO.toast('Start list disimpan.'); loadList(); } catch (e) { JO.toast(e.message, 'bad'); } };
      box.querySelector('#draw').onclick = async () => { try { await api('console_save_startlist', { p_category: c.id, p_rows: rows() }); await api('console_draw_order', { p_category: c.id }); JO.toast('Urutan diundi per grup.'); loadList(); } catch (e) { JO.toast(e.message, 'bad'); } };
      box.querySelector('#allsess').onclick = () => { box.querySelectorAll('tr[data-e]').forEach((tr) => { const s = tr.querySelector('[data-f=session_id]'); if (s.options[1]) s.value = s.options[1].value; tr.querySelector('[data-f=group_no]').value = tr.querySelector('[data-f=group_no]').value || 1; }); };
      box.querySelector('#pub').onclick = async () => {
        try { await api('console_save_startlist', { p_category: c.id, p_rows: rows() }); await api('console_publish_startlist', { p_category: c.id, p_publish: !c.startlist_published }); JO.toast(c.startlist_published ? 'Start list ditarik.' : 'Start list dipublikasikan.'); loadList(); }
        catch (e) { JO.toast(e.message, 'bad'); }
      };
    };
    v.querySelector('#sd').onchange = async (e) => { slState.disc = e.target.value; slState.cat = ''; drawCat(); await drawSessions(); loadList(); };
    drawCat(); await drawSessions(); await loadList();
  }

  // =====================================================================
  //  PENILAIAN
  // =====================================================================
  const scState = { disc: '', cat: '', app: '', mode: 'final' };
  async function pageScoring(v) {
    await refreshCats();
    if (!scState.disc) scState.disc = myDiscs()[0];
    const juri = ME.role === 'juri', ro = isTD();
    if (ro) scState.mode = 'final';
    v.innerHTML = `<h1>Penilaian</h1>
      <p class="muted">${juri ? `Masuk sebagai ${esc(ME.name)}${ME.components ? ', komponen ' + ME.components.join('/') : ''}${ME.apparatus ? ', alat ' + ME.apparatus.join('/') : ''}. Tersimpan otomatis.` : ro ? roMode() + ': hanya baca.' : 'Perubahan setelah dikunci tercatat di log koreksi.'}</p>
      <div class="bar">${myDiscs().length > 1 ? `<div class="field"><label class="f" for="nd">Disiplin</label><select id="nd">${myDiscs().map((d) => `<option value="${d}" ${scState.disc === d ? 'selected' : ''}>${DN[d]}</option>`).join('')}</select></div>` : ''}
        <div id="catslot" style="flex:1;display:flex"></div></div><div id="sheet"></div>`;
    const drawCat = () => {
      v.querySelector('#catslot').innerHTML = catSelect('nc', scState.disc, scState.cat, (c) => c.paid > 0 || Number(scState.cat) === c.id);
      v.querySelector('#nc').onchange = (e) => { scState.cat = e.target.value; scState.app = ''; load(); };
    };
    const nd = v.querySelector('#nd'); if (nd) nd.onchange = (e) => { scState.disc = e.target.value; scState.cat = ''; drawCat(); load(); };
    const load = async () => {
      const box = v.querySelector('#sheet');
      if (!scState.cat) { box.innerHTML = '<p class="empty">Pilih kategori. Hanya kategori dengan atlet lunas yang muncul.</p>'; return; }
      loading(box);
      const D = await api('console_score_sheet', { p_category: Number(scState.cat) });
      if (!D.apparatus.length) { box.innerHTML = '<p class="note warn">Kode akses Anda tidak mencakup alat di kategori ini.</p>'; return; }
      if (!scState.app || !D.apparatus.some((a) => a.code === scState.app)) scState.app = D.apparatus[0].code;
      const app = scState.app;
      const comps = D.components;
      const showComps = juri || scState.mode === 'comp';
      const W = D.window || { open: true };
      const offHours = juri && W.limited && !W.open;
      box.innerHTML = `<section class="card">
        <div class="row" style="justify-content:space-between"><h2 style="margin:0">${esc(D.category.name_id)}</h2>
          <span>${D.locked ? '<span class="pill warn">Nilai dikunci</span>' : offHours ? '<span class="pill warn">Di luar jam tugas</span>' : '<span class="pill ok">Terbuka untuk input</span>'}${D.category.results_published ? ' <span class="pill dark">Hasil dipublikasikan</span>' : ''}</span></div>
        ${juri && W.limited ? `<p class="note ${offHours ? 'warn' : 'ok'}" style="margin:10px 0 0">${offHours
          ? `Di luar jam tugas Anda: nilai hanya bisa dilihat, tidak bisa diisi.${W.next ? ` Jam tugas berikutnya ${esc(winLabel(W.next))} WIB.` : ' Tidak ada jam tugas lagi; hubungi admin bila perlu.'}`
          : `Jam tugas Anda sekarang: ${esc(winLabel(W.current))} WIB.`}</p>` : ''}
        <div class="tabs" style="margin-top:12px">${D.apparatus.map((a) => `<button data-app="${a.code}" aria-selected="${a.code === app}">${esc(a.id)}</button>`).join('')}</div>
        ${!juri && !ro ? `<div class="row" style="margin-bottom:10px"><div class="seg"><label><input type="radio" name="md" value="final" ${scState.mode === 'final' ? 'checked' : ''}>Isi nilai akhir</label><label><input type="radio" name="md" value="comp" ${scState.mode === 'comp' ? 'checked' : ''}>Isi per komponen</label></div>
          <span class="small muted">Nilai akhir menggantikan hitungan komponen untuk alat ini.</span></div>` : ''}
        ${D.entries.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th class="c">#</th><th>Atlet</th>
          ${showComps ? comps.map((c) => `<th class="r">${esc(c.code)}<br><span class="tiny">${esc(c.id.replace(/^Nilai /, ''))}</span></th>`).join('') : ''}
          ${!juri ? `${!showComps ? '<th>Nilai juri</th>' : ''}<th class="r">Nilai ${esc(app)}</th>${scState.mode === 'final' && !ro ? '<th class="r">Nilai akhir</th>' : ''}<th class="r">Total</th><th class="c">Per.</th>` : ''}</tr></thead><tbody>
          ${D.entries.map((e, i) => {
            const all = (e.all || []).filter((x) => x.apparatus === app);
            const res = e.result || {};
            const judgeTxt = ['D', 'A', 'E', 'PEN', 'FINAL'].map((c) => { const xs = all.filter((x) => x.component === c); return xs.length ? `${c}: ${xs.map((x) => `${num3(x.value)} <span class="muted">(${esc(x.staff)})</span>`).join(', ')}` : ''; }).filter(Boolean).join('<br>');
            return `<tr data-e="${e.entry_id}"><td class="c num">${e.start_order || i + 1}</td>
              <td><div class="stk">${e.athletes.map((a) => `${a.athlete_no ? `<span class="bib">${esc(a.athlete_no)}</span>` : ''}<b class="stk-t">${esc(a.name)}</b>`).join('')}<span class="stk-s">${esc(e.club)}</span>${e.status === 'dns' ? '<span class="pill bad">DNS</span>' : ''}</div></td>
              ${showComps ? comps.map((c) => `<td class="r"><input class="score-in" inputmode="decimal" data-c="${c.code}" value="${e.own[app + ':' + c.code] != null ? e.own[app + ':' + c.code] : ''}" aria-label="${esc(c.code)} ${esc(e.athletes[0].name)}" ${e.status === 'dns' ? 'disabled' : ''}></td>`).join('') : ''}
              ${!juri ? `${!showComps ? `<td class="judge-vals">${judgeTxt || '–'}</td>` : ''}
                <td class="r num"><strong data-score>${num3(res.scores ? res.scores[app] : null)}</strong></td>
                ${scState.mode === 'final' && !ro ? `<td class="r"><input class="score-in" inputmode="decimal" data-c="FINAL" value="${e.own[app + ':FINAL'] != null ? e.own[app + ':FINAL'] : ''}" aria-label="Nilai akhir ${esc(e.athletes[0].name)}" ${e.status === 'dns' ? 'disabled' : ''}></td>` : ''}
                <td class="r num">${num3(res.total)}</td><td class="c"><span class="rank">${res.rank || '–'}</span>${res.medal ? ` <span class="medal ${res.medal}"></span>` : ''}</td>` : ''}
            </tr>`;
          }).join('')}</tbody></table></div>` : '<p class="empty">Belum ada atlet lunas di kategori ini.</p>'}
        ${ro ? `<div class="sticky-actions"><button class="btn btn-ghost" id="refresh">Muat ulang nilai</button><a class="btn btn-primary" href="#/hasil?c=${D.category.id}">Lihat hasil</a></div>`
          : !juri ? `<div class="sticky-actions"><button class="btn btn-ghost" id="refresh">Muat ulang nilai</button>
          <button class="btn ${D.category.scores_locked ? 'btn-ghost' : 'btn-dark'}" id="lock" ${D.category.results_published ? 'disabled' : ''}>${D.category.scores_locked ? 'Buka kunci nilai' : 'Kunci nilai'}</button>
          <a class="btn btn-primary" href="#/hasil?c=${D.category.id}">Lihat hasil & publikasi</a></div>` : '<div class="sticky-actions"><button class="btn btn-ghost" id="refresh">Muat ulang</button></div>'}
      </section>`;
      box.querySelectorAll('[data-app]').forEach((b) => b.onclick = () => { scState.app = b.dataset.app; load(); });
      box.querySelectorAll('input[name=md]').forEach((r) => r.onchange = () => { scState.mode = r.value; load(); });
      box.querySelector('#refresh').onclick = load;
      const lk = box.querySelector('#lock');
      if (lk) lk.onclick = async () => { try { await api('console_lock_scores', { p_category: D.category.id, p_lock: !D.category.scores_locked }); load(); } catch (e) { JO.toast(e.message, 'bad'); } };
      const inputs = [...box.querySelectorAll('.score-in')];
      if (offHours) inputs.forEach((x) => { x.disabled = true; });
      inputs.forEach((inp, idx) => {
        inp.dataset.orig = inp.value;
        inp.addEventListener('keydown', (ev) => { if (ev.key === 'Enter') { ev.preventDefault(); if (inputs[idx + 1]) inputs[idx + 1].focus(); else inp.blur(); } });
        inp.addEventListener('change', async () => {
          const tr = inp.closest('tr');
          const val = parseScore(inp.value);
          if (Number.isNaN(val)) { inp.classList.add('err'); JO.toast('Nilai harus angka, mis. 8.350', 'bad'); return; }
          let reason = null;
          if (D.locked && !juri) { reason = await askReason('Koreksi nilai terkunci', 'Alasan koreksi (masuk log koreksi)'); if (!reason) { inp.value = inp.dataset.orig; return; } }
          inp.classList.remove('saved', 'err'); inp.classList.add('saving');
          try {
            if (val === null) await api('console_delete_score', { p_entry: tr.dataset.e, p_apparatus: app, p_component: inp.dataset.c, p_reason: reason });
            else {
              const r = await api('console_save_score', { p_entry: tr.dataset.e, p_apparatus: app, p_component: inp.dataset.c, p_value: val, p_reason: reason });
              const sc = tr.querySelector('[data-score]'); if (sc && r.apparatus_score != null) sc.textContent = num3(r.apparatus_score);
            }
            inp.dataset.orig = inp.value; inp.classList.remove('saving'); inp.classList.add('saved');
          } catch (e) { inp.classList.remove('saving'); inp.classList.add('err'); JO.toast(e.message, 'bad'); }
        });
      });
    };
    const hp = hashParams(); if (hp.get('c')) { scState.cat = hp.get('c'); const c = CATS.categories.find((x) => x.id === Number(scState.cat)); if (c) scState.disc = c.discipline; }
    drawCat(); await load();
  }

  // =====================================================================
  //  HASIL & MEDALI
  // =====================================================================
  const reState = { disc: '', cat: '' };
  // Konsol juri: Hasil & medali = konfirmasi hasil (final) + PDF per sesi; beregu & tabel medali untuk TD/superadmin
  async function pageJuriResults(v) {
    if (!(isSuper() || ME.role === 'td')) return jmod('td')(v);
    return pageResults(v, { catFn: (box) => jmod('td')(box, { embedded: true }) });
  }
  async function pageResults(v, opts) {
    opts = opts || {};
    if (!opts.catFn || !CATS.categories.length) await refreshCats();
    if (!reState.disc) reState.disc = myDiscs()[0];
    const hp = hashParams(); if (hp.get('c')) { reState.cat = hp.get('c'); const c = CATS.categories.find((x) => x.id === Number(reState.cat)); if (c) reState.disc = c.discipline; }
    v.innerHTML = `<h1>Hasil & medali</h1>${opts.catFn ? '' : `<p class="muted">${isTD() ? roMode() + ': hanya baca. ' : ''}Publikasi mengunci nilai.</p>`}
      <div class="tabs"><button data-t="cat" aria-selected="true">${opts.catFn ? 'Konfirmasi hasil' : 'Hasil kategori'}</button>${teamDiscs().length ? '<button data-t="team" aria-selected="false">Beregu</button>' : ''}<button data-t="medal" aria-selected="false">Tabel medali</button></div><div id="rbox"></div>`;
    const rbox = v.querySelector('#rbox');
    v.querySelectorAll('[data-t]').forEach((b) => b.onclick = () => { v.querySelectorAll('[data-t]').forEach((x) => x.setAttribute('aria-selected', String(x === b))); b.dataset.t === 'cat' ? catView() : b.dataset.t === 'team' ? teamView(rbox) : medalView(); });
    const catView = opts.catFn ? () => opts.catFn(rbox) : () => {
      rbox.innerHTML = `<div class="bar"><div class="field"><label class="f" for="rd">Disiplin</label><select id="rd">${myDiscs().map((d) => `<option value="${d}" ${reState.disc === d ? 'selected' : ''}>${DN[d]}</option>`).join('')}</select></div>
        <div id="catslot" style="flex:1;display:flex"></div></div><div id="res"></div>`;
      const drawCat = () => { rbox.querySelector('#catslot').innerHTML = catSelect('rc', reState.disc, reState.cat, (c) => c.paid > 0); rbox.querySelector('#rc').onchange = (e) => { reState.cat = e.target.value; loadRes(); }; };
      rbox.querySelector('#rd').onchange = (e) => { reState.disc = e.target.value; reState.cat = ''; drawCat(); loadRes(); };
      drawCat(); loadRes();
    };
    const loadRes = async () => {
      const box = rbox.querySelector('#res');
      if (!reState.cat) { box.innerHTML = '<p class="empty">Pilih kategori.</p>'; return; }
      loading(box);
      const D = await api('console_results', { p_category: Number(reState.cat) });
      const c = D.category; const apps = D.apparatus; const anyPri = D.results.some((r) => r.priangan);
      const incomplete = D.results.filter((r) => r.n_scored < apps.length).length;
      box.innerHTML = `<section class="card"><div class="row" style="justify-content:space-between"><h2 style="margin:0">${esc(c.name_id)}</h2>
          ${c.results_published ? `<span class="pill ok">Dipublikasikan ${dt(c.results_published_at)}</span>` : '<span class="pill">Belum dipublikasikan</span>'}</div>
        <p class="small muted">${ruleText(c.medal_rule)}${c.exhibition ? ' Kategori eksibisi: medali tidak dihitung.' : ''}</p>
        ${incomplete ? `<p class="note warn small">${incomplete} atlet belum punya nilai di semua alat.</p>` : ''}
        <div class="tbl-wrap"><table class="tbl"><thead><tr><th class="c">Per.</th><th>Atlet</th><th>Klub</th>${apps.length > 1 ? apps.map((a) => `<th class="r">${esc(a.code)}</th>`).join('') : ''}<th class="r">Total</th><th>Medali</th>${anyPri ? '<th class="c">Priangan</th>' : ''}</tr></thead><tbody>
          ${D.results.map((r) => `<tr><td class="c"><span class="rank">${r.rank || '–'}</span></td>
            <td><div class="stk">${r.athletes.map((a) => `${a.athlete_no ? `<span class="bib">${esc(a.athlete_no)}</span>` : ''}<b class="stk-t">${esc(a.name)}</b>`).join('')}</div></td><td><div class="stk"><span class="stk-s">${esc(r.club)}</span>${r.region ? `<span class="stk-m">${esc(r.region)}</span>` : ''}</div></td>
            ${apps.length > 1 ? apps.map((a) => `<td class="r num">${num3(r.scores[a.code])}${r.app_medals && r.app_medals[a.code] ? ` <span class="medal ${r.app_medals[a.code]}"></span>` : ''}</td>`).join('') : ''}
            <td class="r num"><strong>${num3(r.total)}</strong></td><td>${r.medal ? `<span class="medal ${r.medal}"></span> ${esc(JO.t('medal_' + r.medal))}` : r.mini ? `<span class="pill">Mini ${r.award_rank}</span>` : ''}${r.capped ? ' <span class="pill warn" title="Maks. 2 pesenam per klub; penghargaan turun ke pesenam berikutnya">batas klub</span>' : ''}${r.team_only ? ' <span class="pill gold">khusus beregu</span>' : ''}</td>
            ${anyPri ? `<td class="c">${r.priangan_rank ? r.priangan_rank + (r.priangan_medal ? ` <span class="medal ${r.priangan_medal}"></span>` : '') : ''}</td>` : ''}</tr>`).join('')}
        </tbody></table></div>
        <div class="sticky-actions">
          ${isTD() ? '' : `<button class="btn ${c.results_published ? 'btn-bad' : 'btn-primary'}" id="pub" ${c.results_published && !isSuper() ? 'disabled' : ''}>${c.results_published ? 'Tarik hasil dari situs' : 'Publikasikan hasil'}</button>`}
          <button class="btn btn-ghost" id="certs">Unduh semua sertifikat (PDF)</button>
          <a class="btn btn-ghost" href="#/nilai?c=${c.id}">Ke penilaian</a></div></section>`;
      if (box.querySelector('#pub')) box.querySelector('#pub').onclick = async () => {
        const go = await dialog({ title: c.results_published ? 'Tarik hasil?' : 'Publikasikan hasil?', ok: c.results_published ? 'Tarik' : 'Publikasikan', okClass: c.results_published ? 'btn-bad' : 'btn-primary',
          body: c.results_published ? '<p>Hasil dan sertifikat kategori ini tidak lagi tampil di situs. Nilai tetap terkunci.</p>' : `<p>Hasil tampil di situs, sertifikat bisa diunduh peserta, dan nilai dikunci. ${incomplete ? '<strong>Masih ada atlet tanpa nilai lengkap.</strong>' : ''}</p>` });
        if (!go) return;
        try { await api('console_publish_results', { p_category: c.id, p_publish: !c.results_published }); JO.toast(c.results_published ? 'Hasil ditarik.' : 'Hasil dipublikasikan.'); loadRes(); } catch (e) { JO.toast(e.message, 'bad'); }
      };
      box.querySelector('#certs').onclick = async (ev) => {
        const btn = ev.currentTarget; btn.disabled = true; btn.textContent = 'Membuat PDF…';
        try {
          let doc = null;
          for (const r of D.results) {
            if (r.team_only) continue;
            for (const a of r.athletes) {
              const cert = D.certificates.find((x) => x.entry_id === r.entry_id && x.athlete_id === a.id);
              const code = cert ? cert.cert_code : '-';
              doc = await JO.certificatePdf({ name: a.name, club: r.club, discipline: c.discipline, category: c.name_id, rank: r.award_rank, medal: r.medal, mini: r.mini,
                priangan_rank: r.priangan_rank, priangan_medal: r.priangan_medal, cert_code: code, signatories: D.signatories }, doc);
              for (const [ap, m] of Object.entries(r.app_medals || {})) {
                const an = (apps.find((x) => x.code === ap) || {}).id || ap;
                doc = await JO.certificatePdf({ name: a.name, club: r.club, discipline: c.discipline, category: c.name_id, apparatus: an, medal: m,
                  cert_code: code + '-' + ap, signatories: D.signatories }, doc);
              }
            }
          }
          if (doc) doc.save(`sertifikat-${c.code}.pdf`); else JO.toast('Belum ada hasil.', 'bad');
        } catch (e) { JO.toast(e.message, 'bad'); }
        finally { btn.disabled = false; btn.textContent = 'Unduh semua sertifikat (PDF)'; }
      };
    };
    const medalView = async () => {
      rbox.innerHTML = `<div class="bar"><div class="seg"><label><input type="radio" name="mk" value="0" checked>Jabar Open</label><label><input type="radio" name="mk" value="1">Priangan</label></div>
        <label class="check" style="padding:0"><input type="checkbox" id="mu">Sertakan kategori yang belum dipublikasikan (pratinjau)</label>
        <button class="btn btn-ghost btn-sm" id="mx">Unduh Excel</button>
        <button class="btn btn-ghost btn-sm" id="mo" ${isTD() ? 'hidden' : ''} title="Jumlah medali & piala yang perlu dipesan, dihitung dari pendaftaran">Kebutuhan medali (Excel)</button></div><div id="mt"></div>`;
      rbox.querySelector('#mo').onclick = () => medalOrderReport().catch((e) => JO.toast(e.message, 'bad'));
      let data;
      const draw = async () => {
        const box = rbox.querySelector('#mt'); loading(box);
        data = await api('console_medal_table', { p_priangan: rbox.querySelector('input[name=mk]:checked').value === '1', p_published_only: !rbox.querySelector('#mu').checked });
        const same = (a, b) => a.emas === b.emas && a.perak === b.perak && a.perunggu === b.perunggu;   // medali sama = peringkat sama
        const tbl = (rows, label) => rows.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>#</th><th>${label}</th><th class="c">Emas</th><th class="c">Perak</th><th class="c">Perunggu</th><th class="c">Total</th></tr></thead><tbody>
          ${rows.map((r) => `<tr><td>${rows.findIndex((q) => same(q, r)) + 1}</td><td>${esc(r.label)}</td><td class="c">${r.emas}</td><td class="c">${r.perak}</td><td class="c">${r.perunggu}</td><td class="c"><strong>${r.total}</strong></td></tr>`).join('')}</tbody></table></div>` : '<p class="empty">Belum ada medali.</p>';
        box.innerHTML = `<div class="grid-2" style="align-items:start"><div><h2>Per kabupaten/kota</h2>${tbl(data.by_region, 'Kab/kota')}</div><div><h2>Per klub</h2>${tbl(data.by_club, 'Klub')}</div></div>`;
      };
      rbox.querySelectorAll('input[name=mk]').forEach((r) => r.onchange = draw);
      rbox.querySelector('#mu').onchange = draw;
      rbox.querySelector('#mx').onclick = async () => {
        if (window.__joVendors) await window.__joVendors;
        const wb = XLSX.utils.book_new();
        XLSX.utils.book_append_sheet(wb, XLSX.utils.json_to_sheet(data.by_region), 'Per kab-kota');
        XLSX.utils.book_append_sheet(wb, XLSX.utils.json_to_sheet(data.by_club), 'Per klub');
        XLSX.writeFile(wb, 'tabel-medali-jabar-open-2026.xlsx');
      };
      draw();
    };
    catView();
  }

  const teamDiscs = () => myDiscs().filter((d) => d === 'WAG');
  function ruleText(r) {
    r = r || {};
    const p = r.places || 3, aa = r.aa_places || p;
    const parts = [`Medali serba bisa peringkat 1–${p}`];
    if (aa > p) parts.push(`medali mini peringkat ${p + 1}–${aa}`);
    if (r.apparatus_medals) parts.push(r.app_split ? `medali per alat festival: ${r.app_split[0]}% teratas emas, ${r.app_split[1]}% perak, ${r.app_split[2]}% perunggu` : 'medali per alat peringkat 1–3');
    let txt = parts.join(', ') + '.';
    if (r.club_cap) txt += ` Maks. ${r.club_cap} pesenam per klub untuk setiap penghargaan; pesenam berikutnya dari klub yang sama dilewati.`;
    return txt + ' Setiap atlet mendapat sertifikat peserta.';
  }
  const teState = { disc: '' };
  async function teamView(rbox) {
    if (!teState.disc) teState.disc = teamDiscs()[0];
    rbox.innerHTML = `<div class="bar"><div class="field"><label class="f" for="td">Disiplin</label><select id="td">${teamDiscs().map((d) => `<option value="${d}" ${teState.disc === d ? 'selected' : ''}>${DN[d]}</option>`).join('')}</select></div></div>
      <p class="small muted">Nilai tim = 4 nilai serba bisa terbaik anggota yang lunas.</p><div id="tl"></div>`;
    rbox.querySelector('#td').onchange = (e) => { teState.disc = e.target.value; load(); };
    const load = async () => {
      const box = rbox.querySelector('#tl'); loading(box);
      const L = await api('console_teams', { p_discipline: teState.disc });
      if (!L.length) { box.innerHTML = '<p class="empty">Belum ada tim beregu di disiplin ini.</p>'; return; }
      box.innerHTML = L.map((lv, i) => `<section class="card" data-i="${i}"><div class="row" style="justify-content:space-between"><h2 style="margin:0">Beregu ${esc(DN[teState.disc])} ${esc(lv.level)}</h2>
          ${lv.published ? `<span class="pill ok">Dipublikasikan ${dt(lv.published_at)}</span>` : '<span class="pill">Belum dipublikasikan</span>'}</div>
        ${lv.results.length ? `<div class="tbl-wrap" style="margin-top:12px"><table class="tbl"><thead><tr><th class="c">Per.</th><th>Tim</th><th>Anggota (nilai serba bisa)</th><th class="r">Nilai tim</th></tr></thead><tbody>
          ${lv.results.map((r) => `<tr><td class="c"><span class="rank">${r.rank || '–'}</span>${r.trophy ? ` <span class="medal ${['emas', 'perak', 'perunggu'][r.rank - 1]}"></span>` : ''}</td>
            <td><div class="stk"><b class="stk-t">${esc(r.name)}</b><span class="stk-s">${esc(r.club)}</span>${isAdmin() ? `<a class="stk-m" href="#/pendaftaran/${r.submission_id}">${esc(r.code)}</a>` : `<span class="stk-m">${esc(r.code)}</span>`}</div></td>
            <td class="small">${r.members.map((m) => `${esc(m.name)}${m.team_only ? ' <span class="tiny muted">(khusus beregu)</span>' : ''}: <span class="num">${m.counted ? `<strong>${num3(m.total)}</strong>` : num3(m.total)}</span>`).join('<br>')}
              ${r.n_scored < r.n_members ? `<br><span class="pill warn">${r.n_members - r.n_scored} anggota belum bernilai</span>` : ''}</td>
            <td class="r num"><strong>${num3(r.total)}</strong></td></tr>`).join('')}</tbody></table></div>` : '<p class="small muted" style="margin-top:10px">Belum ada tim lunas di level ini.</p>'}
        ${lv.pending.length ? `<p class="small muted">Belum lunas (tidak ikut peringkat): ${lv.pending.map((x) => isAdmin() ? `<a href="#/pendaftaran/${x.id}">${esc(x.name)}</a>` : esc(x.name)).join(', ')}</p>` : ''}
        <div class="sticky-actions">
          <button class="btn ${lv.published ? 'btn-bad' : 'btn-primary'}" ${isTD() ? 'hidden' : ''} data-pub ${lv.published && !isSuper() ? 'disabled' : ''}>${lv.published ? 'Tarik hasil beregu' : 'Publikasikan hasil beregu'}</button>
          <button class="btn btn-ghost" data-certs ${lv.results.some((r) => r.trophy) ? '' : 'disabled'}>Unduh sertifikat Juara Beregu (PDF)</button></div></section>`).join('');
      box.querySelectorAll('section[data-i]').forEach((sec) => {
        const lv = L[Number(sec.dataset.i)];
        sec.querySelector('[data-pub]').onclick = async () => {
          const go = await dialog({ title: lv.published ? 'Tarik hasil beregu?' : 'Publikasikan hasil beregu?', ok: lv.published ? 'Tarik' : 'Publikasikan', okClass: lv.published ? 'btn-bad' : 'btn-primary',
            body: lv.published ? '<p>Peringkat beregu level ini tidak lagi tampil di situs dan sertifikat Juara Beregu tidak bisa diunduh peserta.</p>'
              : `<p>Peringkat beregu ${esc(lv.level)} tampil di halaman Hasil, dan anggota tim peringkat 1–3 bisa mengunduh sertifikat Juara Beregu dari halaman status. Pastikan nilai semua kategori di level ini sudah final.</p>${lv.results.some((r) => r.n_scored < r.n_members) ? '<p class="note warn">Masih ada anggota tanpa nilai lengkap.</p>' : ''}` });
          if (!go) return;
          try { await api('console_team_publish', { p_discipline: teState.disc, p_level: lv.level, p_publish: !lv.published }); JO.toast(lv.published ? 'Hasil beregu ditarik.' : 'Hasil beregu dipublikasikan.'); load(); }
          catch (e) { JO.toast(e.message, 'bad'); }
        };
        sec.querySelector('[data-certs]').onclick = async (ev) => {
          const btn = ev.currentTarget; const old = btn.textContent; btn.disabled = true; btn.textContent = 'Membuat PDF…';
          try {
            const sig = lv.signatories;
            let doc = null;
            for (const r of lv.results.filter((x) => x.trophy)) {
              for (const m of r.members) {
                doc = await JO.certificatePdf({ team: true, name: m.name, club: r.club, discipline: teState.disc,
                  category: `Beregu ${DN[teState.disc]} ${lv.level}, tim ${r.name}`, rank: r.rank, cert_code: m.cert_code || '-', signatories: sig }, doc);
              }
            }
            if (doc) doc.save(`sertifikat-beregu-${teState.disc}-${lv.level.replace(/\s+/g, '-')}.pdf`);
          } catch (e) { JO.toast(e.message, 'bad'); }
          finally { btn.disabled = false; btn.textContent = old; }
        };
      });
    };
    await load();
  }

  // =====================================================================
  //  EKSPOR: Nominative Form & kebutuhan medali (format lampiran panitia)
  // =====================================================================
  const fmtDMY = (d) => (d ? d.slice(8, 10) + '/' + d.slice(5, 7) + '/' + d.slice(0, 4) : '');
  async function nominativeDialog() {
    const discs = myDiscs().filter((d) => d === 'MAG' || d === 'WAG');
    let clubs = [];
    try { clubs = (await api('console_clubs')).filter((k) => !k.merged_into); } catch (e) { clubs = []; }
    const r = await dialog({ title: 'Unduh Nominative Form', ok: 'Unduh Excel',
      body: `<p class="small muted">Lembar Gymnasts List dan Team. Pendaftaran batal tidak ikut.</p>
        <div class="grid-2"><div class="field"><label class="f" for="nd2">Disiplin</label><select id="nd2">${discs.map((d) => `<option value="${d}">${DN[d]}</option>`).join('')}</select></div>
        <div class="field"><label class="f" for="nc2">Klub</label><select id="nc2"><option value="">Semua klub</option>${clubs.map((k) => `<option value="${k.id}">${esc(k.name)}</option>`).join('')}</select></div></div>`,
      onOk: async (d) => ({ disc: d.querySelector('#nd2').value, club: d.querySelector('#nc2').value || null,
        clubName: d.querySelector('#nc2').selectedOptions[0].textContent }) });
    if (!r) return;
    const D = await api('console_nominative', { p_discipline: r.disc, p_club: r.club });
    const g = [['JABAR OPEN 2026 - ARTISTIC GYMNASTICS'], [' Form Nominative'], ['', '', '', '', '', '', 'Deadline : 30 November 2026'],
      ['NO', 'KLUB', 'NAMA', 'TANGGAL LAHIR', 'UMUR', 'MAG / WAG', 'LEVEL', 'KATEGORI', 'NO. ATLET', 'KODE PENDAFTARAN', 'STATUS'],
      ['', '', '', '(dd/mm/yyyy)']];
    D.gymnasts.forEach((x, i) => g.push([i + 1, x.club, x.name, fmtDMY(x.birth_date), x.age, x.discipline, x.level, x.category + (x.priangan ? ' + Priangan' : ''), x.athlete_no || '', x.code, ST[x.status] || x.status]));
    const wsG = XLSX.utils.aoa_to_sheet(g);
    wsG['!cols'] = [6, 26, 30, 14, 7, 10, 12, 22, 11, 18, 20].map((w) => ({ wch: w }));
    wsG['!merges'] = [{ s: { r: 0, c: 0 }, e: { r: 0, c: 7 } }, { s: { r: 1, c: 0 }, e: { r: 1, c: 7 } }];
    const t = [['JABAR OPEN 2026 - ARTISTIC GYMNASTICS'], [' Form Nominative - Tim'], ['NO', 'KLUB', 'MAG / WAG', 'LEVEL', 'NAMA TIM', 'NO.', 'NAMA PESENAM', 'KETERANGAN', 'KODE PENDAFTARAN', 'STATUS']];
    const merges = [{ s: { r: 0, c: 0 }, e: { r: 0, c: 6 } }, { s: { r: 1, c: 0 }, e: { r: 1, c: 6 } }];
    D.teams.forEach((tm, i) => {
      const r0 = t.length;
      const n = Math.max(6, tm.members.length);
      for (let j = 0; j < n; j++) {
        const m = tm.members[j];
        t.push(j === 0 ? [i + 1, tm.club, tm.discipline, tm.level, tm.name, 1, m ? m.name : '', m ? (m.team_only ? 'khusus beregu' : 'juga perorangan') : '', tm.code, ST[tm.status] || tm.status]
          : ['', '', '', '', '', j + 1, m ? m.name : '', m ? (m.team_only ? 'khusus beregu' : 'juga perorangan') : '', '', '']);
      }
      [0, 1, 2, 3, 4, 8, 9].forEach((c) => merges.push({ s: { r: r0, c }, e: { r: r0 + n - 1, c } }));
    });
    const wsT = XLSX.utils.aoa_to_sheet(t);
    wsT['!cols'] = [5, 26, 10, 10, 20, 5, 30, 16, 18, 20].map((w) => ({ wch: w }));
    wsT['!merges'] = merges;
    const wb = XLSX.utils.book_new();
    XLSX.utils.book_append_sheet(wb, wsG, 'Gymnasts List');
    XLSX.utils.book_append_sheet(wb, wsT, 'Team');
    const tag = r.club ? r.clubName.replace(/[^a-z0-9]+/gi, '-') : 'Semua-klub';
    XLSX.writeFile(wb, `JBO 2026 - Nominative Form ${r.disc} - ${tag}.xlsx`);
    JO.toast(`${D.gymnasts.length} pesenam, ${D.teams.length} tim.`);
  }

  async function medalOrderReport() {
    if (window.__joVendors) await window.__joVendors;
    await refreshCats();
    const cats = CATS.categories.filter((c) => c.active);
    const teamLv = (CATS.team_levels || { WAG: ['Level 1', 'Level 2', 'Level 3', 'Level 4', 'Level 5', 'Level 6'] });
    const wb = XLSX.utils.book_new();
    // --- Artistik ---
    const A = [['JABAR OPEN GYMNASTICS 2026 - MEDALI & PIALA ARTISTIK'],
      ['DISIPLIN', '', 'LEVEL', 'NO', 'KATEGORI', 'PESERTA (N)', 'MEDALI ACHIEVEMENT & PARTICIPANT', 'MEDALI KOMPETISI (1-3)', '', '', '', '', 'MEDALI MINI (4-6)', '', '', '', '', 'PIALA BEREGU', '', ''],
      ['', '', '', '', '', 'TERDAFTAR / LUNAS', 'EMAS', 'EMAS', 'PERAK', 'PERUNGGU', 'SET', 'KEPING', 'IV', 'V', 'VI', 'SET', 'KEPING', 'JUARA I', 'JUARA II', 'JUARA III']];
    const sumRows = [];
    for (const disc of ['MAG', 'WAG']) {
      const list = cats.filter((c) => c.discipline === disc);
      if (!list.length) continue;
      const first = A.length;
      const seenLv = new Set();
      list.forEach((c, i) => {
        const r = c.medal_rule || {};
        const sets = 1 + (r.apparatus_medals ? c.apparatus.length : 0);
        const mini = Math.max(0, (r.aa_places || r.places || 3) - (r.places || 3));
        const lvFirst = !seenLv.has(c.level); seenLv.add(c.level);
        const trophy = lvFirst && (teamLv[disc] || []).includes(c.level) ? 1 : '';
        A.push([i === 0 ? (disc === 'MAG' ? 'ARTISTIK PUTRA' : 'ARTISTIK PUTRI') : '', '', lvFirst ? `${disc} ${c.level.toUpperCase()}` : '', i + 1, c.name_id,
          `${c.registered} / ${c.paid}`, c.registered, sets, sets, sets, sets, sets * 3,
          mini >= 1 ? 1 : '', mini >= 2 ? 1 : '', mini >= 3 ? 1 : '', mini ? 1 : '', mini || '', trophy, trophy, trophy]);
      });
      const last = A.length;
      A.push(['', '', '', '', 'Cadangan :']);
      const cad = A.length;
      const col = (n) => XLSX.utils.encode_col(n);
      A.push(['', '', '', '', 'Jumlah :', '', ...[6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19].map((n) => ({ f: `SUM(${col(n)}${first + 1}:${col(n)}${cad})` }))]);
      sumRows.push(A.length);
      A.push([]);
    }
    if (sumRows.length) A.push(['', 'TOTAL MEDALI ARTISTIK PUTRA & PUTRI :', '', '', '', '', ...[6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19].map((n) => ({ f: sumRows.map((r) => XLSX.utils.encode_col(n) + r).join('+') }))]);
    A.push([]);
    A.push(['Catatan: N = jumlah peserta terdaftar (belum dibatalkan). Isi baris Cadangan sesuai kebutuhan; baris Jumlah menghitung otomatis.']);
    const wsA = XLSX.utils.aoa_to_sheet(A);
    wsA['!cols'] = [16, 2, 16, 5, 44, 14, 12, 8, 8, 10, 6, 8, 5, 5, 5, 6, 8, 9, 9, 10].map((w) => ({ wch: w }));
    XLSX.utils.book_append_sheet(wb, wsA, 'ARTISTIK');
    // --- Aerobik ---
    const aer = cats.filter((c) => c.discipline === 'AER');
    if (aer.length) {
      const E = [['JABAR OPEN GYMNASTICS 2026 - MEDALI AEROBIK'], ['DISIPLIN', '', 'NO', 'KATEGORI', 'PESERTA (N)', 'MEDALI KOMPETISI (1-3)'], ['', '', '', '', 'TERDAFTAR / LUNAS', 'EMAS', 'PERAK', 'PERUNGGU', 'SET', 'KEPING']];
      const f0 = E.length;
      aer.forEach((c, i) => { const k = c.entry_type === 'pair' ? 2 : 1; E.push([i === 0 ? 'AEROBIK' : '', '', i + 1, c.name_id, `${c.registered} / ${c.paid}`, k, k, k, k, k * 3]); });
      E.push(['', '', '', 'Cadangan :']);
      const cad = E.length;
      E.push(['', '', '', 'Jumlah :', '', ...[5, 6, 7, 8, 9].map((n) => ({ f: `SUM(${XLSX.utils.encode_col(n)}${f0 + 1}:${XLSX.utils.encode_col(n)}${cad})` }))]);
      const wsE = XLSX.utils.aoa_to_sheet(E);
      wsE['!cols'] = [12, 2, 5, 44, 14, 8, 8, 10, 6, 8].map((w) => ({ wch: w }));
      XLSX.utils.book_append_sheet(wb, wsE, 'AEROBIK');
    }
    XLSX.writeFile(wb, `JBO 2026 - Kebutuhan Medali ${new Date().toISOString().slice(0, 10)}.xlsx`);
  }

  // =====================================================================
  //  LEDGER (superadmin)
  // =====================================================================
  function parseAmount(v) {
    if (typeof v === 'number') return Math.round(v);
    let s = String(v == null ? '' : v).replace(/[^0-9,.-]/g, '');
    if (!s) return null;
    if (/^-?\d{1,3}(\.\d{3})+(,\d+)?$/.test(s)) s = s.replace(/\./g, '').replace(',', '.');
    else if (/^-?\d{1,3}(,\d{3})+(\.\d+)?$/.test(s)) s = s.replace(/,/g, '');
    else s = s.replace(',', '.');
    const n = Number(s); return Number.isFinite(n) ? Math.round(n) : null;
  }
  function parseWhen(v) {
    if (v instanceof Date) return isNaN(v) ? null : v.toISOString();
    const s = String(v == null ? '' : v).trim(); if (!s) return null;
    let m = s.match(/^(\d{1,2})[/.-](\d{1,2})[/.-](\d{4})(?:[ T,]+(\d{1,2})[:.](\d{2})(?:[:.](\d{2}))?)?/);
    if (m) return new Date(`${m[3]}-${m[2].padStart(2, '0')}-${m[1].padStart(2, '0')}T${(m[4] || '00').padStart(2, '0')}:${m[5] || '00'}:${m[6] || '00'}+07:00`).toISOString();
    m = s.match(/^(\d{4})-(\d{2})-(\d{2})(?:[ T](\d{2}):(\d{2})(?::(\d{2}))?)?$/);
    if (m) return new Date(`${m[1]}-${m[2]}-${m[3]}T${m[4] || '00'}:${m[5] || '00'}:${m[6] || '00'}+07:00`).toISOString();
    const d = new Date(s); return isNaN(d) ? null : d.toISOString();
  }
  async function readTable(file) {
    if (/\.csv$/i.test(file.name) || file.type === 'text/csv') {
      const text = await file.text();
      return Papa.parse(text, { header: true, skipEmptyLines: true }).data;
    }
    const wb = XLSX.read(await file.arrayBuffer(), { cellDates: true });
    const ws = wb.Sheets[wb.SheetNames[0]];
    // cari baris header: baris pertama yang punya >= 3 sel terisi
    const aoa = XLSX.utils.sheet_to_json(ws, { header: 1, raw: true, defval: '' });
    const hi = aoa.findIndex((r) => r.filter((x) => String(x).trim()).length >= 3);
    const head = (aoa[hi] || []).map((h, i) => String(h || 'Kolom ' + (i + 1)).trim());
    return aoa.slice(hi + 1).filter((r) => r.some((x) => String(x).trim())).map((r) => Object.fromEntries(head.map((h, i) => [h, r[i]])));
  }
  async function pageLedger(v) {
    const f = { discipline: '', status: '' };
    v.innerHTML = `<h1>Ledger</h1>
      <div id="sum"></div>
      <section class="card" style="margin-top:16px"><h2>Impor mutasi GoBiz / bank</h2>
        <p class="small muted">Unggah laporan transaksi GoBiz (Excel/CSV). Nominal sama persis dicocokkan otomatis; duplikat dilewati.</p>
        <input type="file" id="mf" accept=".csv,.xlsx,.xls,text/csv"><div id="map"></div></section>
      <div class="bar">${discSelect('ld', '')}<div class="field"><label class="f" for="ls">Status</label><select id="ls"><option value="">Semua</option>${Object.entries(ST).map(([k, l]) => `<option value="${k}">${l}</option>`).join('')}</select></div>
        <button class="btn btn-dark" id="lx">Unduh Excel</button></div>
      <div id="rows"></div><h2 style="margin-top:22px">Mutasi masuk</h2><div id="muts"></div>`;
    let D;
    const load = async () => {
      D = await api('console_ledger', { p_filter: f });
      const tot = D.summary.reduce((a, s) => ({ expected: a.expected + s.expected, paid: a.paid + s.paid, fees: a.fees + s.fees_paid, team: a.team + (s.team_paid || 0), teams: a.teams + (s.teams_paid || 0), pri: a.pri + s.priangan_paid, uc: a.uc + s.unique_paid }), { expected: 0, paid: 0, fees: 0, team: 0, teams: 0, pri: 0, uc: 0 });
      v.querySelector('#sum').innerHTML = `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Disiplin</th><th class="r">Tagihan aktif</th><th class="r">Lunas</th><th class="r">Biaya perorangan (lunas)</th><th class="r">Beregu (lunas)</th><th class="r">Priangan (lunas)</th><th class="r">Kode unik (lunas)</th><th class="r">Pendaftaran lunas / terbuka</th></tr></thead><tbody>
        ${D.summary.map((s) => `<tr><td>${esc(s.name)}</td><td class="r num">${fmtRp(s.expected)}</td><td class="r num"><strong>${fmtRp(s.paid)}</strong></td><td class="r num">${fmtRp(s.fees_paid)}</td><td class="r num">${s.discipline === 'MAG' || s.discipline === 'WAG' ? `${fmtRp(s.team_paid || 0)}<br><span class="tiny muted">${s.teams_paid || 0} tim</span>` : '–'}</td><td class="r num">${fmtRp(s.priangan_paid)}</td><td class="r num">${fmtRp(s.unique_paid)}</td><td class="r num">${s.count_paid} / ${s.count_open}</td></tr>`).join('')}
        <tr><td><strong>Total</strong></td><td class="r num"><strong>${fmtRp(tot.expected)}</strong></td><td class="r num"><strong>${fmtRp(tot.paid)}</strong></td><td class="r num">${fmtRp(tot.fees)}</td><td class="r num">${fmtRp(tot.team)}<br><span class="tiny muted">${tot.teams} tim</span></td><td class="r num">${fmtRp(tot.pri)}</td><td class="r num">${fmtRp(tot.uc)}</td><td></td></tr></tbody></table></div>`;
      v.querySelector('#rows').innerHTML = D.rows.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Kode</th><th>Disiplin</th><th>Klub / pendaftar</th><th class="r">Biaya</th><th class="r">Priangan</th><th class="r">Unik</th><th class="r">Total</th><th>Status</th><th>Diverifikasi</th><th>Mutasi</th></tr></thead><tbody>
        ${D.rows.map((r) => `<tr class="click" data-id="${r.id}"><td class="code small">${esc(r.code)}<br><span class="tiny muted">${dt(r.created_at)}</span></td><td>${r.discipline}</td><td class="small">${esc(r.club)}${r.team_name ? `<br><span class="pill gold">Beregu</span> ${esc(r.team_name)}` : ''}<br><span class="muted">${esc(r.contact_name)}</span></td>
          <td class="r num">${fmtRp(r.base_amount)}</td><td class="r num">${fmtRp(r.priangan_amount)}</td><td class="r num">${r.unique_code}</td><td class="r num"><strong>${fmtRp(r.total_amount)}</strong></td>
          <td>${pill(r.status)}</td><td class="small">${esc(r.verified_by || '')}<br><span class="muted">${r.verified_at ? dt(r.verified_at) : ''}</span></td>
          <td class="small">${(r.mutations || []).map((m) => `${fmtRp(m.amount)} <span class="muted">${esc(m.match_status)}</span>`).join('<br>')}</td></tr>`).join('')}</tbody></table></div>` : '<p class="empty">Belum ada tagihan.</p>';
      v.querySelectorAll('#rows tr[data-id]').forEach((tr) => tr.onclick = () => { location.hash = '#/pendaftaran/' + tr.dataset.id; });
      v.querySelector('#muts').innerHTML = D.mutations.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Waktu</th><th class="r">Nominal</th><th>Referensi</th><th>Status</th><th>Pendaftaran</th><th></th></tr></thead><tbody>
        ${D.mutations.map((m) => `<tr><td class="small">${m.trx_time ? dt(m.trx_time) : '–'}<br><span class="tiny muted">impor ${esc(m.batch || '')}</span></td><td class="r num">${fmtRp(m.amount)}</td><td class="small">${esc(m.reference || '')}<br><span class="muted">${esc(m.description || '')}</span></td>
          <td><span class="pill ${m.match_status === 'belum' ? 'warn' : m.match_status === 'abaikan' ? '' : 'ok'}">${esc(m.match_status)}</span></td>
          <td class="small">${m.submission_code ? `<a href="#/pendaftaran/${m.submission_id}">${esc(m.submission_code)}</a> ${ST[m.submission_status] || ''}` : ''}</td>
          <td class="r">${m.match_status === 'belum' ? rowMenu(`<button class="btn btn-ghost btn-sm" data-mm="${m.id}">Cocokkan</button>`, [{ label: 'Abaikan mutasi', attr: `data-mi="${m.id}"` }]) : rowMenu('', [{ label: 'Lepas pencocokan', attr: `data-mr="${m.id}"` }])}</td></tr>`).join('')}</tbody></table></div>` : '<p class="empty">Belum ada mutasi diimpor.</p>';
      v.querySelectorAll('[data-mm]').forEach((b) => b.onclick = async () => {
        const m = D.mutations.find((x) => x.id === Number(b.dataset.mm));
        const r = await dialog({ title: 'Cocokkan mutasi ' + fmtRp(m.amount), ok: 'Cocokkan',
          body: `<label class="f" for="mc">Kode pendaftaran</label><input id="mc" placeholder="JO26-WAG-0001" list="opencodes">
            <datalist id="opencodes">${D.rows.filter((r) => r.status !== 'dibatalkan').map((r) => `<option value="${esc(r.code)}">${fmtRp(r.total_amount)} ${esc(r.club)}</option>`).join('')}</datalist>
            <p class="small muted">Status lunas tetap ditandai dari halaman pendaftaran.</p>`,
          onOk: async (d) => { const code = d.querySelector('#mc').value.trim().toUpperCase(); const row = D.rows.find((x) => x.code === code); if (!row) throw new Error('Kode pendaftaran tidak ditemukan.');
            await api('console_match_mutation', { p_mutation: m.id, p_submission: row.id, p_status: 'manual' }); return true; } });
        if (r) load();
      });
      v.querySelectorAll('[data-mi]').forEach((b) => b.onclick = async () => { await api('console_match_mutation', { p_mutation: Number(b.dataset.mi), p_submission: null, p_status: 'abaikan' }); load(); });
      v.querySelectorAll('[data-mr]').forEach((b) => b.onclick = async () => { await api('console_match_mutation', { p_mutation: Number(b.dataset.mr), p_submission: null, p_status: 'belum' }); load(); });
    };
    const ld = v.querySelector('#ld'); if (ld) ld.onchange = () => { f.discipline = ld.value; load(); };
    v.querySelector('#ls').onchange = (e) => { f.status = e.target.value; load(); };
    v.querySelector('#lx').onclick = () => exportXlsx(`ledger-jabar-open-2026-${new Date().toISOString().slice(0, 10)}.xlsx`, D.rows, [
      ['code', 'Kode'], ['created_at', 'Tanggal daftar', (r) => dt(r.created_at)], ['discipline', 'Disiplin'], ['registrant_type', 'Jenis'], ['team_name', 'Tim beregu'], ['club', 'Klub'], ['contact_name', 'Penanggung jawab'], ['contact_phone', 'WA'], ['contact_email', 'Email'],
      ['n_athletes', 'Jumlah atlet'], ['n_entries', 'Jumlah entri'], ['base_amount', 'Biaya lomba'], ['priangan_amount', 'Priangan'], ['unique_code', 'Kode unik'], ['total_amount', 'Total tagihan'],
      ['status', 'Status', (r) => ST[r.status]], ['payment_method', 'Metode'], ['paid_amount', 'Diterima'], ['paid_at', 'Tanggal lunas', (r) => (r.paid_at ? dt(r.paid_at) : '')],
      ['verified_by', 'Diverifikasi oleh'], ['verify_note', 'Catatan'], ['mutations', 'Mutasi', (r) => (r.mutations || []).map((m) => `${m.amount} ${m.reference || ''} ${m.match_status}`).join('; ')]]);
    v.querySelector('#mf').onchange = async (e) => {
      const file = e.target.files[0]; if (!file) return;
      const map = v.querySelector('#map');
      let rows;
      try { rows = await readTable(file); } catch (err) { map.innerHTML = `<p class="note bad">File tidak terbaca: ${esc(err.message)}</p>`; return; }
      if (!rows.length) { map.innerHTML = '<p class="note bad">Tidak ada baris data.</p>'; return; }
      const cols = Object.keys(rows[0]);
      const guess = (re) => cols.find((c) => re.test(c.toLowerCase())) || '';
      const g = { time: guess(/waktu|tanggal|date|time/), amount: guess(/nominal|amount|jumlah|gross|total|nilai/), ref: guess(/ref|id transaksi|transaction id|order|no\.? transaksi|id/), desc: guess(/keterangan|desc|status|metode|payment/) };
      const sel = (k, label) => `<div class="field"><label class="f">${label}</label><select data-m="${k}"><option value="">–</option>${cols.map((c) => `<option ${g[k] === c ? 'selected' : ''}>${esc(c)}</option>`).join('')}</select></div>`;
      map.innerHTML = `<p class="small" style="margin-top:12px">${rows.length} baris terbaca dari <strong>${esc(file.name)}</strong>. Periksa kolom berikut:</p>
        <div class="grid-2">${sel('time', 'Waktu transaksi')}${sel('amount', 'Nominal')}${sel('ref', 'ID / referensi transaksi')}${sel('desc', 'Keterangan (opsional)')}</div>
        <div id="pv"></div><button class="btn btn-primary" id="imp">Impor dan cocokkan</button>`;
      const build = () => {
        const m = Object.fromEntries([...map.querySelectorAll('[data-m]')].map((s) => [s.dataset.m, s.value]));
        return rows.map((r) => ({ trx_time: m.time ? parseWhen(r[m.time]) : null, amount: m.amount ? parseAmount(r[m.amount]) : null,
          reference: m.ref ? String(r[m.ref] == null ? '' : r[m.ref]) : null, description: m.desc ? String(r[m.desc] == null ? '' : r[m.desc]) : null, raw: r })).filter((x) => x.amount && x.amount > 0);
      };
      const pv = () => { const b = build(); map.querySelector('#pv').innerHTML = `<p class="small muted">${b.length} baris bernominal positif akan diimpor. Contoh: ${b.slice(0, 3).map((x) => `${fmtRp(x.amount)} ${x.trx_time ? dt(x.trx_time) : ''}`).join('; ')}</p>`; };
      map.querySelectorAll('[data-m]').forEach((s) => s.onchange = pv); pv();
      map.querySelector('#imp').onclick = async (ev) => {
        ev.currentTarget.disabled = true;
        try { const r = await api('console_import_mutations', { p_rows: build(), p_batch: file.name }); map.innerHTML = `<p class="note ok">${r.inserted} mutasi baru, ${r.duplicates} duplikat dilewati, ${r.matched} cocok otomatis, ${r.unmatched} perlu dicek manual.</p>`; e.target.value = ''; load(); }
        catch (err) { JO.toast(err.message, 'bad'); ev.currentTarget.disabled = false; }
      };
    };
    await load();
  }

  // =====================================================================
  //  KLUB
  // =====================================================================
  async function pageClubs(v) {
    const R = window.JO_REGIONS;
    const rows = await api('console_clubs');
    v.innerHTML = `<h1>Klub</h1><p class="muted">Klub ganda (salah ketik): <em>Gabungkan</em> lewat menu "…".</p>
      <div class="bar"><div class="field" style="flex:1"><label class="f" for="kq">Cari</label><input id="kq" type="search"></div><button class="btn btn-dark" id="kadd">Tambah klub</button></div><div id="kl"></div>`;
    const draw = (q) => {
      const s = (q || '').toLowerCase();
      const list = rows.filter((k) => !s || (k.name + ' ' + (k.kab_kota || '') + ' ' + (k.province || '')).toLowerCase().includes(s));
      v.querySelector('#kl').innerHTML = `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Nama</th><th>Jenis</th><th>Kab/kota</th><th>Provinsi</th><th class="r">Atlet</th><th></th></tr></thead><tbody>
        ${list.map((k) => `<tr><td>${esc(k.name)}${k.verified ? '' : ' <span class="pill warn">belum diverifikasi</span>'}${k.merged_into ? ` <span class="pill">digabung ke ${esc(k.merged_into_name)}</span>` : ''}</td><td class="small">${esc(k.kind)}</td>
          <td class="small">${esc(k.kab_kota || '')}</td><td class="small">${esc(k.province || k.country)}</td><td class="r">${k.athletes}</td>
          <td class="r">${k.merged_into ? '' : rowMenu(`<button class="btn btn-ghost btn-sm" data-ke="${k.id}">Ubah</button>`,
            [{ label: 'Gabungkan ke klub lain', attr: `data-km="${k.id}"` }, k.athletes ? null : { sep: true }, k.athletes ? null : { label: 'Hapus klub', attr: `data-kx="${k.id}"`, danger: true }])}</td></tr>`).join('')}</tbody></table></div>`;
      v.querySelectorAll('[data-ke]').forEach((b) => b.onclick = () => edit(rows.find((k) => k.id === b.dataset.ke)));
      v.querySelectorAll('[data-km]').forEach((b) => b.onclick = () => merge(rows.find((k) => k.id === b.dataset.km)));
      v.querySelectorAll('[data-kx]').forEach((b) => b.onclick = () => del(rows.find((k) => k.id === b.dataset.kx)));
    };
    const del = async (k) => {
      const r = await dialog({ title: 'Hapus ' + k.name + '?', ok: 'Hapus klub', okClass: 'btn-bad',
        body: `<p>Klub <strong>${esc(k.name)}</strong> dihapus dari daftar pilihan formulir. Hanya bisa untuk klub yang belum dipakai pendaftaran mana pun; bila sudah dipakai, gunakan <em>Gabungkan</em>. Penghapusan tercatat di Log.</p>`,
        onOk: async () => { await api('console_delete_club', { p_id: k.id }); return true; } });
      if (r) { JO.toast('Klub dihapus.'); pageClubs(v); }
    };
    const edit = async (k) => {
      const r = await dialog({ title: k ? 'Ubah klub' : 'Tambah klub',
        body: `<div class="field"><label class="f">Nama</label><input id="kn" value="${esc(k ? k.name : '')}"></div>
          <div class="grid-2"><div class="field"><label class="f">Jenis</label><select id="kk">${['klub', 'sekolah', 'pengkab', 'lainnya'].map((x) => `<option ${k && k.kind === x ? 'selected' : ''}>${x}</option>`).join('')}</select></div>
          <div class="field"><label class="f">Negara</label><input id="kc" value="${esc(k ? k.country : 'Indonesia')}"></div>
          <div class="field"><label class="f">Provinsi</label><select id="kp"><option value=""></option>${R.provinces.map((p) => `<option ${k && k.province === p ? 'selected' : ''}>${esc(p)}</option>`).join('')}</select></div>
          <div class="field"><label class="f">Kab/kota</label><input id="kb" list="kabs2" value="${esc(k ? k.kab_kota || '' : '')}"><datalist id="kabs2">${R.jabar.map((x) => `<option>${esc(x)}</option>`).join('')}</datalist></div></div>
          <label class="check"><input type="checkbox" id="kv" ${!k || k.verified ? 'checked' : ''}>Sudah diverifikasi</label>`,
        onOk: async (d) => { await api('console_save_club', { p: { id: k ? k.id : null, name: d.querySelector('#kn').value, kind: d.querySelector('#kk').value, country: d.querySelector('#kc').value, province: d.querySelector('#kp').value, kab_kota: d.querySelector('#kb').value, verified: d.querySelector('#kv').checked } }); return true; } });
      if (r) pageClubs(v);
    };
    const merge = async (k) => {
      const r = await dialog({ title: 'Gabungkan ' + k.name, ok: 'Gabungkan', okClass: 'btn-bad',
        body: `<p class="small">Semua pendaftaran dari <strong>${esc(k.name)}</strong> dipindahkan ke klub tujuan. Nama ini tidak lagi muncul di formulir.</p>
          <label class="f" for="mi">Gabungkan ke</label><select id="mi">${rows.filter((x) => x.id !== k.id && !x.merged_into).map((x) => `<option value="${x.id}">${esc(x.name)} (${esc(x.kab_kota || x.country)})</option>`).join('')}</select>`,
        onOk: async (d) => { await api('console_merge_club', { p_from: k.id, p_into: d.querySelector('#mi').value }); return true; } });
      if (r) pageClubs(v);
    };
    v.querySelector('#kq').oninput = (e) => draw(e.target.value);
    v.querySelector('#kadd').onclick = () => edit(null);
    draw('');
  }

  // =====================================================================
  //  FAQ SITUS — owner, superadmin, admin. Tidak ada hapus permanen: arsipkan.
  // =====================================================================
  const FAQ_ST = { terbit: ['Terbit', 'ok'], draf: ['Draf', 'warn'], arsip: ['Arsip', ''] };
  async function pageFaq(v) {
    let D = await api('console_faq');
    const F = { q: '', st: 'aktif', cat: '' };
    const siteFaq = (JO.config.siteUrl || '../').replace(/\/?$/, '/') + 'faq.html';
    const catName = (k) => (D.categories.find((c) => c.key === k) || {}).name_id || k;
    const shell = () => {
      const n = (st) => D.items.filter((i) => i.status === st).length;
      const noEn = D.items.filter((i) => i.status !== 'arsip' && !i.q_en).length;
      v.innerHTML = `<h1>FAQ situs</h1>
        <p class="muted"><a href="${esc(siteFaq)}" target="_blank" rel="noopener">Lihat FAQ di situs</a></p>
        <div class="kpis">
          <div class="kpi ok"><div><small>Terbit</small><b>${n('terbit')}</b></div><i>${icon('check')}</i></div>
          <div class="kpi warn"><div><small>Draf</small><b>${n('draf')}</b></div><i>${icon('pen')}</i></div>
          <div class="kpi"><div><small>Arsip</small><b>${n('arsip')}</b></div><i>${icon('log')}</i></div>
          <div class="kpi ${noEn ? 'bad' : ''}"><div><small>Belum ada versi Inggris</small><b>${noEn}</b></div><i>${icon('alert')}</i></div>
        </div>
        <div class="bar" style="margin-top:16px">
          <div class="field" style="flex:1;min-width:180px"><label class="f" for="fq">Cari</label><input id="fq" type="search" value="${esc(F.q)}"></div>
          <div class="field"><label class="f" for="fs">Status</label><select id="fs">
            ${[['aktif', 'Terbit + draf'], ['terbit', 'Terbit'], ['draf', 'Draf'], ['arsip', 'Arsip'], ['semua', 'Semua']].map(([k, l]) => `<option value="${k}" ${F.st === k ? 'selected' : ''}>${l}</option>`).join('')}</select></div>
          <div class="field"><label class="f" for="fc">Kategori</label><select id="fc"><option value="">Semua kategori</option>
            ${D.categories.map((c) => `<option value="${esc(c.key)}" ${F.cat === c.key ? 'selected' : ''}>${esc(c.name_id)}${c.active ? '' : ' (nonaktif)'}</option>`).join('')}</select></div>
          <button class="btn btn-ghost" id="fcat" type="button">Kelola kategori</button>
          <button class="btn btn-dark" id="fadd" type="button">Tambah pertanyaan</button>
        </div>
        <div id="fl"></div>`;
      v.querySelector('#fq').oninput = (e) => { F.q = e.target.value; list(); };
      v.querySelector('#fs').onchange = (e) => { F.st = e.target.value; list(); };
      v.querySelector('#fc').onchange = (e) => { F.cat = e.target.value; list(); };
      v.querySelector('#fadd').onclick = () => edit(null);
      v.querySelector('#fcat').onclick = () => cats();
      list();
    };
    const list = () => {
      const s = F.q.trim().toLowerCase();
      const rows = D.items.filter((i) => (F.st === 'semua' || (F.st === 'aktif' ? i.status !== 'arsip' : i.status === F.st))
        && (!F.cat || i.category === F.cat)
        && (!s || [i.q_id, i.a_id, i.q_en, i.a_en, i.slug].join(' ').toLowerCase().includes(s)));
      const groups = D.categories.filter((c) => rows.some((i) => i.category === c.key));
      v.querySelector('#fl').innerHTML = rows.length ? groups.map((c) => {
        const its = rows.filter((i) => i.category === c.key);
        return `<section class="card" style="margin-top:16px"><h2 style="font-size:1.05rem">${esc(c.name_id)}${c.active ? '' : ' <span class="pill">nonaktif, tidak tampil di situs</span>'}</h2>
          <div class="tbl-wrap"><table class="tbl"><tbody>${its.map((i, n) => `<tr>
            <td style="width:64px;white-space:nowrap">${s ? '' : `<button class="btn btn-ghost btn-sm" data-up="${i.id}" ${n === 0 ? 'disabled' : ''} aria-label="Naikkan">&uarr;</button><button class="btn btn-ghost btn-sm" data-dn="${i.id}" ${n === its.length - 1 ? 'disabled' : ''} aria-label="Turunkan">&darr;</button>`}</td>
            <td><strong>${esc(i.q_id)}</strong>${i.q_en ? '' : ' <span class="pill bad">EN belum ada</span>'}
              <br><span class="tiny muted">faq.html#${esc(i.slug)} · diubah ${esc(i.updated_by || '-')}, ${dt(i.updated_at)}</span></td>
            <td style="width:84px"><span class="pill ${FAQ_ST[i.status][1]}">${FAQ_ST[i.status][0]}</span></td>
            <td class="r" style="width:110px">${rowMenu(`<button class="btn btn-ghost btn-sm" data-fe="${i.id}">Ubah</button>`, [
              i.status !== 'terbit' && i.status !== 'arsip' ? { label: 'Terbitkan', attr: `data-fs="${i.id}" data-to="terbit"` } : null,
              i.status === 'terbit' ? { label: 'Jadikan draf (sembunyikan)', attr: `data-fs="${i.id}" data-to="draf"` } : null,
              i.status === 'arsip' ? { label: 'Pulihkan sebagai draf', attr: `data-fs="${i.id}" data-to="draf"` } : null,
              { label: 'Salin tautan', attr: `data-fl="${i.id}"` },
              i.status !== 'arsip' ? { sep: true } : null,
              i.status !== 'arsip' ? { label: 'Arsipkan', attr: `data-fs="${i.id}" data-to="arsip"`, danger: true } : null,
            ])}</td></tr>`).join('')}</tbody></table></div></section>`;
      }).join('') : '<p class="empty">Tidak ada pertanyaan yang cocok.</p>';
      const by = (id) => D.items.find((i) => i.id === id);
      v.querySelectorAll('[data-fe]').forEach((b) => b.onclick = () => edit(by(b.dataset.fe)));
      v.querySelectorAll('[data-up],[data-dn]').forEach((b) => b.onclick = async () => {
        b.disabled = true;
        try { D = await api('console_faq_move', { p_id: b.dataset.up || b.dataset.dn, p_dir: b.dataset.up ? -1 : 1 }); list(); } catch (e) { JO.toast(e.message, 'bad'); b.disabled = false; }
      });
      v.querySelectorAll('[data-fs]').forEach((b) => b.onclick = async () => {
        const it = by(b.dataset.fs); const to = b.dataset.to;
        if (to === 'arsip') {
          const ok = await dialog({ title: 'Arsipkan pertanyaan?', ok: 'Arsipkan', okClass: 'btn-bad',
            body: `<p><strong>${esc(it.q_id)}</strong></p><p class="small">Pertanyaan hilang dari situs dan pindah ke status Arsip. Bisa dipulihkan kapan saja dari filter Status: Arsip.</p>`, onOk: () => true });
          if (!ok) return;
        }
        try { D = await api('console_faq_set_status', { p_id: it.id, p_status: to }); JO.toast(to === 'terbit' ? 'Diterbitkan.' : to === 'arsip' ? 'Diarsipkan.' : 'Disimpan sebagai draf.'); shell(); }
        catch (e) { JO.toast(e.message, 'bad'); }
      });
      v.querySelectorAll('[data-fl]').forEach((b) => b.onclick = async () => {
        const url = siteFaq + '#' + by(b.dataset.fl).slug;
        try { await navigator.clipboard.writeText(url); JO.toast('Tautan disalin: ' + url); } catch (e) { JO.toast(url); }
      });
    };
    const edit = async (it) => {
      const cat0 = it ? it.category : (F.cat || (D.categories.find((c) => c.active) || {}).key);
      const pr = dialog({ title: it ? 'Ubah pertanyaan' : 'Tambah pertanyaan', wide: true, ok: 'Simpan',
        body: `<div class="grid-2">
            <div class="field"><label class="f" for="ec">Kategori</label><select id="ec">${D.categories.map((c) => `<option value="${esc(c.key)}" ${cat0 === c.key ? 'selected' : ''}>${esc(c.name_id)}${c.active ? '' : ' (nonaktif)'}</option>`).join('')}</select></div>
            <div class="field"><label class="f" for="es">Status</label><select id="es">${['draf', 'terbit', 'arsip'].map((k) => `<option value="${k}" ${(it ? it.status : 'draf') === k ? 'selected' : ''}>${FAQ_ST[k][0]}</option>`).join('')}</select></div></div>
          <p class="note info small" style="margin:4px 0 14px">Format jawaban: baris kosong untuk paragraf baru; awali baris dengan "- " untuk daftar; <code>**tebal**</code>; tautan <code>[teks](daftar.html)</code> atau <code>[teks](https://…)</code>.</p>
          <div class="grid-2">
            <div><h3 style="font-size:.95rem;margin:0 0 8px">Bahasa Indonesia (wajib)</h3>
              <div class="field"><label class="f" for="eqi">Pertanyaan</label><input id="eqi" maxlength="300" value="${esc(it ? it.q_id : '')}"></div>
              <div class="field"><label class="f" for="eai">Jawaban</label><textarea id="eai" rows="9" maxlength="4000">${esc(it ? it.a_id : '')}</textarea></div></div>
            <div><h3 style="font-size:.95rem;margin:0 0 8px">English (boleh menyusul)</h3>
              <div class="field"><label class="f" for="eqe">Question</label><input id="eqe" maxlength="300" value="${esc(it ? it.q_en || '' : '')}"></div>
              <div class="field"><label class="f" for="eae">Answer</label><textarea id="eae" rows="9" maxlength="4000">${esc(it ? it.a_en || '' : '')}</textarea></div></div></div>
          <p class="small muted" style="margin:-4px 0 12px">Bila versi Inggris kosong, pengunjung berbahasa Inggris melihat teks Indonesia.</p>
          <div class="field"><label class="f" for="esl">Tautan pertanyaan</label>
            <div class="row" style="gap:6px;align-items:center;flex-wrap:nowrap"><span class="small muted" style="white-space:nowrap">faq.html#</span><input id="esl" value="${esc(it ? it.slug : '')}" placeholder="dibuat otomatis dari pertanyaan" pattern="[a-z0-9-]{2,60}"></div>
            <p class="small muted" style="margin:4px 0 0">Huruf kecil, angka, tanda hubung. Mengubahnya membuat tautan lama yang sudah dibagikan tidak lagi membuka pertanyaan ini.</p></div>
          <h3 style="font-size:.95rem;margin:14px 0 6px">Pratinjau</h3>
          <div class="faq-preview" id="epv"></div>`,
        onOk: async (d) => {
          const val = (id) => d.querySelector(id).value;
          D = await api('console_faq_save', { p: { id: it ? it.id : null, category: val('#ec'), status: val('#es'),
            q_id: val('#eqi'), a_id: val('#eai'), q_en: val('#eqe'), a_en: val('#eae'), slug: val('#esl').trim() } });
          return true;
        } });
      // pratinjau langsung
      const d = document.querySelector('dialog[open]');
      const onIn = () => paint(d);
      if (d) { paint(d); d.addEventListener('input', onIn); }
      const r = await pr;
      if (d) d.removeEventListener('input', onIn);
      if (r) { JO.toast('Pertanyaan disimpan.'); shell(); }
    };
    function paint(d) {
      const pv = d.querySelector('#epv'); if (!pv) return;
      const qi = d.querySelector('#eqi').value, ai = d.querySelector('#eai').value, qe = d.querySelector('#eqe').value, ae = d.querySelector('#eae').value;
      const one = (q, a, tag) => `<details class="faq-item" open><summary><span class="faq-q"><span class="pill" style="margin-right:6px">${tag}</span>${esc(q || '…')}</span></summary><div class="faq-a">${window.JOFaq.render(a || '…')}</div></details>`;
      pv.innerHTML = one(qi, ai, 'ID') + (qe || ae ? one(qe, ae, 'EN') : '');
    }
    const cats = async () => {
      const pr = dialog({ title: 'Kategori FAQ', wide: true, ok: 'Selesai', cancel: '',
        body: `<p class="small muted">Urutan di sini = urutan tab di situs.</p>
          <div id="cl"></div>
          <h3 style="font-size:.95rem;margin:16px 0 6px">Tambah kategori</h3>
          <div class="grid-2"><div class="field"><label class="f" for="cni">Nama (Indonesia)</label><input id="cni"></div>
          <div class="field"><label class="f" for="cne">Nama (English)</label><input id="cne"></div></div>
          <button type="button" class="btn btn-ghost btn-sm" id="cadd">Tambah</button>`,
        onOk: () => true });
      const d = document.querySelector('dialog[open]');
      const onClick = (e) => catClicks(e, d);
      if (d) { drawCats(d); d.addEventListener('click', onClick); }
      await pr;
      if (d) d.removeEventListener('click', onClick);
      shell();
    };
    function drawCats(d) {
      const box = d.querySelector('#cl'); if (!box) return;
      box.innerHTML = `<div class="tbl-wrap"><table class="tbl"><tbody>${D.categories.map((c, n) => `<tr>
        <td style="width:64px;white-space:nowrap"><button type="button" class="btn btn-ghost btn-sm" data-cu="${esc(c.key)}" ${n === 0 ? 'disabled' : ''} aria-label="Naikkan">&uarr;</button><button type="button" class="btn btn-ghost btn-sm" data-cd="${esc(c.key)}" ${n === D.categories.length - 1 ? 'disabled' : ''} aria-label="Turunkan">&darr;</button></td>
        <td><input data-cid="${esc(c.key)}" value="${esc(c.name_id)}" aria-label="Nama Indonesia"></td>
        <td><input data-cen="${esc(c.key)}" value="${esc(c.name_en || '')}" aria-label="Nama Inggris" placeholder="English"></td>
        <td><label class="check" style="margin:0"><input type="checkbox" data-cac="${esc(c.key)}" ${c.active ? 'checked' : ''}>Aktif</label></td>
        <td class="r"><button type="button" class="btn btn-ghost btn-sm" data-cs="${esc(c.key)}">Simpan</button></td></tr>`).join('')}</tbody></table></div>`;
    }
    async function catClicks(e, d) {
      const b = e.target.closest('button'); if (!b) return;
      try {
        if (b.dataset.cu || b.dataset.cd) { D = await api('console_faq_category_move', { p_key: b.dataset.cu || b.dataset.cd, p_dir: b.dataset.cu ? -1 : 1 }); drawCats(d); }
        else if (b.dataset.cs) {
          const k = b.dataset.cs;
          D = await api('console_faq_category_save', { p: { key: k, name_id: d.querySelector(`[data-cid="${k}"]`).value, name_en: d.querySelector(`[data-cen="${k}"]`).value, active: d.querySelector(`[data-cac="${k}"]`).checked } });
          drawCats(d); JO.toast('Kategori disimpan.');
        } else if (b.id === 'cadd') {
          D = await api('console_faq_category_save', { p: { name_id: d.querySelector('#cni').value, name_en: d.querySelector('#cne').value } });
          d.querySelector('#cni').value = ''; d.querySelector('#cne').value = ''; drawCats(d); JO.toast('Kategori ditambahkan.');
        }
      } catch (err) { JO.toast(err.message, 'bad'); }
    }
    shell();
  }

  // =====================================================================
  //  KOMUNIKASI: lencana, nomor WA sendiri, chat, laporan masalah, kontak
  // =====================================================================
  const roleLabel = (r, d) => (ROLE[r] || r) + (d ? ' ' + DN[d] : '');
  const multiline = (s) => esc(s || '').replace(/\n/g, '<br>');
  const ago = (d) => {
    const s = (Date.now() - new Date(d).getTime()) / 1000;
    if (s < 60) return 'baru saja';
    if (s < 3600) return Math.floor(s / 60) + ' mnt lalu';
    if (s < 86400 && new Date(d).toDateString() === new Date().toDateString()) return new Date(d).toLocaleTimeString('id-ID', { hour: '2-digit', minute: '2-digit' });
    return dt(d);
  };
  const waText = (p, text) => { const u = wa(p); return u === '#' ? '#' : u + (text ? '?text=' + encodeURIComponent(text) : ''); };

  const BASE_TITLE = document.title;
  async function pollActions() {
    if (!ME || !isAdmin()) return;
    let a;
    try { a = await api('console_actions'); } catch (e) { return; }
    const n = (k) => Number(a[k]) || 0;
    const reg = n('to_verify') + n('docs_pending') + n('priangan_pending');
    const total = reg + n('music_pending');
    const dot = (k, on, t) => { const el = root.querySelector(`[data-k="${k}"]`); if (!el) return; el.classList.toggle('has-action', !!on); if (t) el.title = on ? t : ''; };
    dot('ringkasan', total, total + ' hal perlu tindakan');
    dot('pendaftaran', reg, `${n('to_verify')} pembayaran, ${n('docs_pending')} dokumen atlet${n('priangan_pending') ? ', ' + n('priangan_pending') + ' Priangan' : ''}`);
    dot('musik', n('music_pending'), n('music_pending') + ' musik perlu diperiksa');
    const mt = root.querySelector('#menu-tg'); if (mt) mt.classList.toggle('has-action', !!total);
    document.title = total ? `(${total}) ${BASE_TITLE}` : BASE_TITLE;
  }
  async function pollUnread() {
    if (!ME || isViewer()) return;
    pollActions();
    let u;
    try { u = await api('console_unread'); } catch (e) { return; }
    const set = (k, n) => { const b = root.querySelector(`[data-badge="${k}"]`); if (b) { b.hidden = !n; b.textContent = n > 99 ? '99+' : String(n || ''); } };
    set('chat', Number(u.chat)); set('laporan', Number(u.issues)); set('juri', Number(u.jury));
    if (isSuper()) api('console_bulk_summary').then((b) => set('massal', Number(b.to_verify) + Number(b.overdue))).catch(() => {});
    const me = root.querySelector('.topline .me');
    let nag = root.querySelector('#phone-nag');
    if (u.phone_missing && me && !nag) {
      me.insertAdjacentHTML('afterbegin', `<button type="button" class="btn btn-ghost btn-sm nag" id="phone-nag">${icon('phone')}<span>Lengkapi nomor WA</span></button>`);
      root.querySelector('#phone-nag').onclick = () => editMyPhone();
    } else if (!u.phone_missing && nag) nag.remove();
  }
  async function editMyPhone() {
    const r = await dialog({ title: 'Nomor WhatsApp saya', ok: 'Simpan',
      body: `<p class="small">Tampil di halaman Kontak panitia, tidak di situs publik.</p>
        <div class="field"><label class="f" for="myph">Nomor WhatsApp</label><input id="myph" inputmode="tel" value="${esc(ME.phone || '')}" placeholder="08xx-xxxx-xxxx"></div>`,
      onOk: async (d) => api('console_me_update', { p: { phone: d.querySelector('#myph').value } }) });
    if (r) { ME = Object.assign(ME, { phone: r.phone }); JO.toast('Nomor WhatsApp disimpan.'); pollUnread(); }
    return r;
  }

  // ---------------- chat ----------------
  async function pageChat(v, rest) {
    let room = rest && rest[0] ? decodeURIComponent(rest[0]) : '';
    let R = await api('console_chat_rooms');
    let lastId = 0, busy = false;
    v.innerHTML = `<h1>Chat panitia</h1><p class="muted">Masalah teknis: <a href="#/laporan">Laporan masalah</a>.</p>
      <div class="chat ${room ? 'has-room' : ''}" id="chat"><aside class="chat-rooms" id="rooms"></aside><section class="chat-thread" id="thread"></section></div>`;
    const drawRooms = () => {
      const groups = R.rooms.filter((r) => r.kind === 'group'), dms = R.rooms.filter((r) => r.kind === 'dm');
      const item = (r) => `<a href="#/chat/${encodeURIComponent(r.room)}" class="${r.room === room ? 'on' : ''}"><b>${esc(r.label)}</b>${Number(r.unread) ? `<em class="badge">${r.unread}</em>` : ''}
        <small>${r.last ? esc((r.last.sender_name || '') + ': ' + r.last.body) : 'Belum ada pesan'}</small></a>`;
      v.querySelector('#rooms').innerHTML = `<div class="grp">Ruang</div>${groups.map(item).join('')}
        <div class="grp">Pesan pribadi</div>${dms.map(item).join('') || '<p class="tiny muted" style="padding:0 10px">Belum ada.</p>'}
        <div class="field" style="padding:8px 10px 0"><label class="f" for="dmto">Mulai pesan pribadi</label><select id="dmto"><option value="">Pilih orang…</option>
          ${R.people.map((p) => `<option value="${esc(p.room)}">${esc(p.name)} (${esc(roleLabel(p.role, p.discipline))})</option>`).join('')}</select></div>`;
      v.querySelector('#dmto').onchange = (e) => { if (e.target.value) location.hash = '#/chat/' + encodeURIComponent(e.target.value); };
    };
    drawRooms();
    const th = v.querySelector('#thread');
    if (!room) { th.innerHTML = '<p class="empty">Pilih ruang di sebelah kiri.</p>'; setPageTimer(async () => { try { R = await api('console_chat_rooms'); drawRooms(); } catch (e) {} }, 10000); return; }
    const known = R.rooms.find((r) => r.room === room) || R.people.find((p) => p.room === room);
    th.innerHTML = `<header class="chat-head"><a href="#/chat" class="btn btn-ghost btn-sm chat-back">Kembali</a><b id="rlabel">${esc(known ? (known.label || known.name) : 'Percakapan')}</b></header>
      <div class="chat-msgs" id="msgs"><div class="empty"><span class="spinner"></span></div></div>
      <form class="chat-form" id="cf"><textarea id="cm" rows="2" maxlength="4000" placeholder="Tulis pesan. Enter untuk kirim, Shift+Enter untuk baris baru." required></textarea><button class="btn btn-primary" type="submit">Kirim</button></form>`;
    const box = th.querySelector('#msgs');
    const bubble = (m) => `<div class="msg ${m.sender === R.me ? 'mine' : ''}" data-id="${m.id}"><div class="meta"><b>${esc(m.sender_name || 'Kode terhapus')}</b>${m.role ? ` <span>${esc(ROLE[m.role] || m.role)}</span>` : ''} · <time title="${esc(dt(m.at))}">${esc(ago(m.at))}</time>${isSuper() ? ` <button type="button" class="msg-del" data-mdel="${m.id}" title="Hapus pesan">Hapus</button>` : ''}</div><div class="body">${multiline(m.body)}</div></div>`;
    box.addEventListener('click', async (ev) => {
      const b = ev.target.closest('[data-mdel]'); if (!b) return;
      if (!(await dialog({ title: 'Hapus pesan ini?', ok: 'Hapus', okClass: 'btn-bad', body: '<p>Pesan dihapus untuk semua orang. Isinya tetap tercatat di Log (hanya owner dan superadmin).</p>' }))) return;
      try { await api('console_delete_chat_message', { p_id: Number(b.dataset.mdel) }); b.closest('.msg').remove(); JO.toast('Pesan dihapus.'); }
      catch (e) { JO.toast(e.message, 'bad'); }
    });
    const load = async (first) => {
      if (busy) return; busy = true;
      try {
        const r = await api('console_chat_messages', { p_room: room, p_after: lastId });
        if (first) { box.innerHTML = r.messages.length ? '' : '<p class="empty chat-none">Belum ada pesan. Mulai percakapan.</p>'; th.querySelector('#rlabel').textContent = r.label; }
        if (r.messages.length) {
          const none = box.querySelector('.chat-none'); if (none) none.remove();
          const atBottom = box.scrollHeight - box.scrollTop - box.clientHeight < 80;
          box.insertAdjacentHTML('beforeend', r.messages.filter((m) => !box.querySelector(`[data-id="${m.id}"]`)).map(bubble).join(''));
          lastId = r.messages[r.messages.length - 1].id;
          if (first || atBottom) box.scrollTop = box.scrollHeight;
        }
      } catch (e) { if (first) box.innerHTML = `<p class="note bad">${esc(e.message)}</p>`; }
      finally { busy = false; }
    };
    await load(true);
    let tick = 0;
    setPageTimer(async () => {
      if (document.hidden) return;
      await load(false);
      if (++tick % 3 === 0) { try { R = await api('console_chat_rooms'); drawRooms(); } catch (e) {} }
    }, 4000);
    const f = th.querySelector('#cf'), ta = th.querySelector('#cm');
    ta.addEventListener('keydown', (e) => { if (e.key === 'Enter' && !e.shiftKey) { e.preventDefault(); f.requestSubmit(); } });
    f.onsubmit = async (e) => {
      e.preventDefault();
      const body = ta.value.trim(); if (!body) return;
      const btn = f.querySelector('button'); btn.disabled = true;
      try { await api('console_chat_send', { p_room: room, p_body: body }); ta.value = ''; await load(false); box.scrollTop = box.scrollHeight; pollUnread(); }
      catch (err) { JO.toast(err.message, 'bad'); }
      finally { btn.disabled = false; ta.focus(); }
    };
    ta.focus();
    pollUnread();
  }

  // ---------------- laporan masalah ----------------
  const ISS = { baru: ['Baru', 'warn'], diproses: ['Diproses', 'info'], selesai: ['Selesai', 'ok'] };
  const issPill = (s) => `<span class="pill ${ISS[s][1]}">${ISS[s][0]}</span>`;
  const issFilter = { f: 'terbuka' };
  async function pageIssues(v, rest) {
    if (rest && rest[0]) return pageIssue(v, Number(rest[0]));
    const filt = issFilter.f === 'mine' ? { mine: true } : issFilter.f === 'semua' ? {} : { status: 'terbuka' };
    const rows = await api('console_issues', { p_filter: filt });
    v.innerHTML = `<div class="row" style="justify-content:space-between;align-items:flex-end"><div><h1>Laporan masalah</h1></div>
        <button class="btn btn-primary" id="inew">Laporkan masalah</button></div>
      <div class="tabs" style="margin-top:12px">${[['terbuka', 'Belum selesai'], ['mine', 'Laporan saya'], ['semua', 'Semua']].map(([k, l]) => `<button data-f="${k}" aria-selected="${issFilter.f === k}">${l}</button>`).join('')}</div>
      ${rows.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Masalah</th><th>Pelapor</th><th>Disiplin</th><th>Status</th><th>Diperbarui</th></tr></thead><tbody>
        ${rows.map((i) => `<tr class="click" data-id="${i.id}"><td>${i.unread ? '<span class="dot" title="Ada pembaruan"></span>' : ''}<strong>${esc(i.title)}</strong>${i.comments ? ` <span class="tiny muted">${i.comments} tanggapan</span>` : ''}${i.shot_path ? ' <span class="tiny muted">· tangkapan layar</span>' : ''}</td>
          <td class="small">${esc(i.reporter_name || '-')}<br><span class="tiny muted">${esc(ROLE[i.reporter_role] || '')}</span></td><td class="small">${i.discipline ? DN[i.discipline] : 'Umum'}</td>
          <td>${issPill(i.status)}</td><td class="small">${esc(ago(i.updated_at))}</td></tr>`).join('')}</tbody></table></div>` : '<p class="empty">Tidak ada laporan di sini.</p>'}`;
    v.querySelectorAll('[data-f]').forEach((b) => b.onclick = () => { issFilter.f = b.dataset.f; pageIssues(v); });
    v.querySelectorAll('tr[data-id]').forEach((tr) => tr.onclick = () => { location.hash = '#/laporan/' + tr.dataset.id; });
    v.querySelector('#inew').onclick = async () => {
      const r = await dialog({ title: 'Laporkan masalah', ok: 'Kirim laporan',
        body: `<div class="field"><label class="f" for="it">Judul singkat</label><input id="it" maxlength="140" placeholder="Mis. Tidak bisa input nilai E di Balok"></div>
          <div class="field"><label class="f" for="idc">Disiplin</label><select id="idc">${ME.discipline ? '' : '<option value="">Umum / semua disiplin</option>'}${myDiscs().map((d) => `<option value="${d}">${DN[d]}</option>`).join('')}</select></div>
          <div class="field"><label class="f" for="ib">Penjelasan</label><textarea id="ib" rows="4" placeholder="Apa yang terjadi, di halaman mana, dan apa yang Anda harapkan."></textarea></div>
          <div class="field"><label class="f" for="is">Tangkapan layar (opsional)</label><input id="is" type="file" accept="image/*,application/pdf"><div class="f-hint">JPG, PNG, atau PDF, maks. 5 MB. Hanya pelapor dan admin yang bisa membukanya.</div></div>`,
        onOk: async (d) => {
          const file = d.querySelector('#is').files[0];
          let shot = null;
          if (file) shot = (await JO.uploadFile('dokumen', file)).path;
          return api('console_issue_create', { p: { title: d.querySelector('#it').value, discipline: d.querySelector('#idc').value, body: d.querySelector('#ib').value, shot_path: shot } });
        } });
      if (r) { JO.toast('Laporan terkirim.'); location.hash = '#/laporan/' + r.id; }
    };
  }
  async function pageIssue(v, id) {
    const I = await api('console_issue', { p_id: id });
    const mine = I.reporter === ME.id;
    v.innerHTML = `<p><a href="#/laporan">Semua laporan</a></p>
      <div class="row" style="justify-content:space-between;align-items:flex-start"><div><h1>${esc(I.title)}</h1>
        <p class="muted">Dari ${esc(I.reporter_name || '-')} (${esc(ROLE[I.reporter_role] || '-')}) · ${I.discipline ? DN[I.discipline] : 'Umum'} · ${esc(dt(I.created_at))}</p></div>${issPill(I.status)}</div>
      <section class="card" style="margin-top:12px">${I.body ? `<p style="margin:0">${multiline(I.body)}</p>` : '<p class="muted" style="margin:0">Tanpa penjelasan.</p>'}
        ${I.shot_path && (mine || I.can_manage) ? '<div class="actions"><button class="btn btn-ghost btn-sm" id="shot">Lihat tangkapan layar</button></div>' : ''}
        ${I.status === 'selesai' && I.handled_by ? `<p class="small muted" style="margin:10px 0 0">Diselesaikan oleh ${esc(I.handled_by)}, ${esc(dt(I.resolved_at))}</p>` : ''}</section>
      <section class="card"><h2>Tanggapan</h2><div class="thread">${I.thread.length ? I.thread.map((c) => `<div class="msg"><div class="meta"><b>${esc(c.staff_name || 'Kode terhapus')}</b>${c.role ? ` <span>${esc(ROLE[c.role] || c.role)}</span>` : ''} · <time>${esc(dt(c.at))}</time></div><div class="body">${multiline(c.body)}</div></div>`).join('') : '<p class="small muted">Belum ada tanggapan.</p>'}</div>
        <form id="icf" style="margin-top:12px"><label class="f" for="icb">Tulis tanggapan</label><textarea id="icb" rows="3" required></textarea>
          <div class="actions"><button class="btn btn-dark btn-sm" type="submit">Kirim tanggapan</button>
          ${I.can_manage ? `${I.status !== 'diproses' ? '<button type="button" class="btn btn-ghost btn-sm" data-st="diproses">Tandai diproses</button>' : ''}
            ${I.status !== 'selesai' ? '<button type="button" class="btn btn-ok btn-sm" data-st="selesai">Tandai selesai</button>' : '<button type="button" class="btn btn-ghost btn-sm" data-st="baru">Buka lagi</button>'}` : ''}
          ${isSuper() ? '<button type="button" class="btn btn-bad btn-sm" id="idel" style="margin-left:auto">Hapus laporan</button>' : ''}</div></form></section>`;
    const sh = v.querySelector('#shot'); if (sh) sh.onclick = () => preview('dokumen', I.shot_path, 'Tangkapan layar');
    const idel = v.querySelector('#idel');
    if (idel) idel.onclick = async () => {
      if (!(await dialog({ title: 'Hapus laporan ini?', ok: 'Hapus', okClass: 'btn-bad', body: '<p>Laporan, tanggapan, dan tangkapan layarnya dihapus permanen. Tercatat di Log.</p>' }))) return;
      try { const r = await api('console_delete_issue', { p_id: id }); await removeFiles(r.files, 'laporan ' + id); JO.toast('Laporan dihapus.'); location.hash = '#/laporan'; }
      catch (e) { JO.toast(e.message, 'bad'); }
    };
    v.querySelector('#icf').onsubmit = async (e) => {
      e.preventDefault();
      const t = v.querySelector('#icb').value.trim(); if (!t) return;
      try { await api('console_issue_comment', { p_id: id, p_body: t }); pageIssue(v, id); } catch (err) { JO.toast(err.message, 'bad'); }
    };
    v.querySelectorAll('[data-st]').forEach((b) => b.onclick = async () => {
      const t = v.querySelector('#icb').value.trim();
      try {
        if (t) await api('console_issue_comment', { p_id: id, p_body: t });
        await api('console_issue_status', { p_id: id, p_status: b.dataset.st }); JO.toast('Status diperbarui.'); pageIssue(v, id);
      } catch (err) { JO.toast(err.message, 'bad'); }
    });
    pollUnread();
  }

  // ---------------- kontak ----------------
  const ctState = { tab: 'panitia', q: '' };
  // ---------------- calon mitra / sponsor (dari formulir beranda) ----------------
  const LEAD_ST = { baru: ['Baru', 'warn'], dihubungi: ['Dihubungi', 'info'], deal: ['Deal', 'ok'], tidak_lanjut: ['Tidak lanjut', ''] };
  const leadState = { st: '' };
  async function pageLeads(v) {
    const D = await api('console_partner_leads');
    const n = (k) => (D.counts && D.counts[k]) || 0;
    const list = D.items.filter((x) => !leadState.st || x.status === leadState.st);
    v.innerHTML = `<h1>Calon mitra</h1>
      <div class="tabs">${[['', `Semua (${D.items.length})`], ...Object.entries(LEAD_ST).map(([k, [l]]) => [k, `${l} (${n(k)})`])]
        .map(([k, l]) => `<button data-st="${k}" aria-selected="${leadState.st === k}">${l}</button>`).join('')}</div>
      ${list.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Masuk</th><th>Nama &amp; perusahaan</th><th>Kebutuhan</th><th>Status</th><th></th></tr></thead><tbody>
        ${list.map((x) => `<tr>
          <td class="small">${dt(x.created_at)}</td>
          <td><strong>${esc(x.company)}</strong><br><span class="small">${esc(x.name)}</span><br><span class="small num">${esc(x.phone)}</span></td>
          <td class="small" style="max-width:360px;white-space:pre-line">${esc(x.inquiry || '–')}${x.note ? `<br><span class="tiny muted">Catatan: ${esc(x.note)}${x.updated_by_name ? ` (${esc(x.updated_by_name)})` : ''}</span>` : ''}</td>
          <td><span class="pill ${LEAD_ST[x.status][1]}">${LEAD_ST[x.status][0]}</span></td>
          <td class="r"><span class="rm"><a class="btn btn-ghost btn-sm" target="_blank" rel="noopener" href="${esc(waText(x.phone, `Halo ${x.name}, terima kasih atas minat ${x.company} untuk bermitra dengan Jabar Open 2026. Kami dari panitia ingin menindaklanjuti.`))}">WhatsApp</a>
            <button class="btn btn-dark btn-sm" data-lead="${x.id}">Status</button>${D.can_delete ? ` <button class="btn btn-bad btn-sm" data-ldel="${x.id}">Hapus</button>` : ''}</span></td></tr>`).join('')}</tbody></table></div>`
        : '<p class="empty">Belum ada calon mitra di daftar ini.</p>'}`;
    labelTables(v);
    v.querySelectorAll('[data-st]').forEach((b) => (b.onclick = () => { leadState.st = b.dataset.st; pageLeads(v); }));
    v.querySelectorAll('[data-lead]').forEach((b) => (b.onclick = async () => {
      const x = D.items.find((i) => i.id === b.dataset.lead);
      const r = await dialog({ title: x.company,
        body: `<div class="field"><label class="f" for="ls">Status</label><select id="ls">${Object.entries(LEAD_ST).map(([k, [l]]) => `<option value="${k}" ${x.status === k ? 'selected' : ''}>${l}</option>`).join('')}</select></div>
          <div class="field"><label class="f" for="ln">Catatan</label><textarea id="ln" placeholder="Mis. minat paket Gold, kirim MoU minggu depan">${esc(x.note || '')}</textarea></div>`,
        onOk: (d) => api('console_partner_lead_update', { p_id: x.id, p_status: d.querySelector('#ls').value, p_note: d.querySelector('#ln').value }) });
      if (r) { JO.toast('Tersimpan.', 'ok'); pageLeads(v); }
    }));
    v.querySelectorAll('[data-ldel]').forEach((b) => (b.onclick = async () => {
      const x = D.items.find((i) => i.id === b.dataset.ldel);
      const reason = await askReason('Hapus ' + x.company + '?', 'Alasan (masuk Log)', { required: false, ok: 'Hapus permanen', okClass: 'btn-bad',
        intro: `Data calon mitra ${esc(x.name)} (${esc(x.company)}) dihapus permanen. Ringkasannya tetap tercatat di Log.` });
      if (reason === null) return;
      try { await api('console_partner_lead_delete', { p_id: x.id, p_reason: reason }); JO.toast('Calon mitra dihapus.'); pageLeads(v); }
      catch (e) { JO.toast(e.message, 'bad'); }
    }));
  }

  async function pageContacts(v) {
    const C = await api('console_contacts');
    if (!C.can_registrants) ctState.tab = 'panitia';
    v.innerHTML = `<h1>Kontak</h1>${C.can_registrants ? '<p class="muted">Kontak pendaftar hanya untuk urusan Jabar Open 2026.</p>' : ''}
      ${ME.phone ? '' : '<p class="note warn small">Nomor WhatsApp Anda belum tercatat. <button type="button" class="btn btn-ghost btn-sm" id="setph">Isi sekarang</button></p>'}
      <div class="tabs">${[['panitia', 'Panitia & juri'], C.can_registrants ? ['pendaftar', 'Pendaftar'] : null].filter(Boolean).map(([k, l]) => `<button data-t="${k}" aria-selected="${ctState.tab === k}">${l}</button>`).join('')}</div>
      <div class="bar"><div class="field" style="flex:1"><label class="f" for="cq">Cari</label><input id="cq" type="search" value="${esc(ctState.q)}" placeholder="Nama, klub, disiplin, nomor"></div><span id="cx"></span></div><div id="cl"></div>`;
    const sp = v.querySelector('#setph'); if (sp) sp.onclick = async () => { if (await editMyPhone()) pageContacts(v); };
    const match = (txt) => !ctState.q || txt.toLowerCase().includes(ctState.q.toLowerCase());
    const waBtn = (p, text) => p ? `<a class="btn btn-ghost btn-sm" target="_blank" rel="noopener" href="${esc(waText(p, text))}">WhatsApp</a>` : '<span class="tiny muted">Belum ada nomor</span>';
    const draw = () => {
      const cl = v.querySelector('#cl'), cx = v.querySelector('#cx');
      cx.innerHTML = '';
      if (ctState.tab === 'panitia') {
        const list = C.staff.filter((s) => match([s.name, ROLE[s.role], s.discipline ? DN[s.discipline] : 'semua', s.phone, s.note].join(' ')));
        cl.innerHTML = `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Nama</th><th>Peran</th><th>WhatsApp</th><th></th></tr></thead><tbody>
          ${list.map((s) => `<tr><td><strong>${esc(s.name)}</strong>${s.id === C.me ? ' <span class="pill">Anda</span>' : ''}${s.note ? `<br><span class="tiny muted">${esc(s.note)}</span>` : ''}</td>
            <td class="small">${esc(roleLabel(s.role, s.discipline))}${s.discipline ? '' : '<br><span class="tiny muted">semua disiplin</span>'}</td><td class="small num">${esc(s.phone || '')}</td>
            <td class="r"><span class="rm">${s.id === C.me ? '' : `${waBtn(s.phone)} <a class="btn btn-dark btn-sm" href="#/chat/${encodeURIComponent(s.room)}">Chat</a>`}</span></td></tr>`).join('')}</tbody></table></div>
          ${C.coordinators.length ? `<section class="card" style="margin-top:14px"><h2>Narahubung disiplin (tercantum di situs)</h2><div class="tbl-wrap"><table class="tbl"><tbody>
            ${C.coordinators.map((c) => `<tr><td>${DN[c.discipline] || esc(c.discipline)}</td><td><strong>${esc(c.name)}</strong></td><td class="small num">${esc(c.phone || '')}</td><td class="r">${waBtn(c.phone)}</td></tr>`).join('')}</tbody></table></div></section>` : ''}`;
      } else {
        const list = C.registrants.filter((r) => match([r.club, r.name, r.role, r.code, r.phone, r.email, DN[r.discipline]].join(' ')));
        cx.innerHTML = '<button class="btn btn-ghost btn-sm" id="cxl">Unduh Excel</button>';
        cx.querySelector('#cxl').onclick = () => exportXlsx('kontak-pendaftar-jabar-open-2026.xlsx', list, [['club', 'Klub'], ['name', 'Kontak'], ['role', 'Peran'], ['phone', 'WhatsApp'], ['email', 'Email'], ['discipline', 'Disiplin', (r) => DN[r.discipline]], ['code', 'Kode'], ['status', 'Status', (r) => ST[r.status] || r.status], ['athletes', 'Atlet']]);
        cl.innerHTML = list.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Klub / pendaftar</th><th>Kontak</th><th>Disiplin</th><th>Status</th><th></th></tr></thead><tbody>
          ${list.map((r) => `<tr><td><strong>${esc(r.club)}</strong><br>${isAdmin() ? `<a class="tiny code" href="#/pendaftaran/${r.submission_id}">${esc(r.code)}</a>` : `<span class="tiny code">${esc(r.code)}</span>`} <span class="tiny muted">${r.athletes} atlet</span></td>
            <td class="small">${esc(r.name)}${r.role ? ` <span class="muted">(${esc(r.role)})</span>` : ''}<br><span class="num">${esc(r.phone)}</span> · <a href="mailto:${esc(r.email)}">${esc(r.email)}</a></td>
            <td class="small">${DN[r.discipline] || esc(r.discipline)}</td><td>${pill(r.status)}</td>
            <td class="r">${waBtn(r.phone, `Halo ${r.name}, kami dari panitia Jabar Open 2026 terkait pendaftaran ${r.code} (${r.club}).`)}</td></tr>`).join('')}</tbody></table></div>` : '<p class="empty">Tidak ada pendaftar.</p>';
      }
    };
    v.querySelectorAll('[data-t]').forEach((b) => b.onclick = () => { ctState.tab = b.dataset.t; v.querySelectorAll('[data-t]').forEach((x) => x.setAttribute('aria-selected', String(x === b))); draw(); });
    v.querySelector('#cq').oninput = (e) => { ctState.q = e.target.value; draw(); };
    draw();
  }

  // =====================================================================
  //  PENDAFTARAN JURI
  // =====================================================================
  const BREVET = ['FIG Kategori 1', 'FIG Kategori 2', 'FIG Kategori 3', 'FIG Kategori 4', 'Nasional', 'Provinsi/Daerah', 'Belum ada', 'Lainnya'];
  const JDAYS = ['2026-12-12', '2026-12-13', '2026-12-14', '2026-12-15', '2026-12-16', '2026-12-17', '2026-12-18', '2026-12-19', '2026-12-20'];
  const JST = { baru: ['Baru', 'warn'], disetujui: ['Disetujui', 'ok'], ditolak: ['Ditolak', 'bad'] };
  const brevetText = (b) => (b ? (b.level === 'Lainnya' ? b.other || 'Lainnya' : b.level) + (b.year ? ' (' + b.year + ')' : '') : '–');
  const daysText = (a) => (a && a.length ? a.map((d) => Number(d.slice(8, 10))).join(', ') + ' Des' : '–');
  const juState = { status: 'baru', disc: '' };
  async function pageJury(v) {
    const rows = await api('console_jury_list', { p_filter: { status: juState.status, discipline: juState.disc } });
    const link = JO.siteUrl() + 'juri.html';
    v.innerHTML = `<div class="row" style="justify-content:space-between;align-items:flex-end"><div><h1>Pendaftaran juri</h1>
        <p class="muted">Menyetujui = membuat kode juri. Kirim kodenya secara pribadi.</p></div>
        <span class="rm"><button class="btn btn-ghost" id="jlink">Salin tautan formulir</button><button class="btn btn-primary" id="jadd">Tambah juri</button></span></div>
      <div class="bar"><div class="field"><label class="f" for="jst">Status</label><select id="jst">${[['baru', 'Baru'], ['disetujui', 'Disetujui'], ['ditolak', 'Ditolak'], ['', 'Semua']].map(([k, l]) => `<option value="${k}" ${juState.status === k ? 'selected' : ''}>${l}</option>`).join('')}</select></div>
        ${ME.discipline ? '' : discSelect('jd', juState.disc)}</div>
      ${rows.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Nama</th><th>Disiplin & brevet</th><th>Dokumen</th><th>Status</th><th></th></tr></thead><tbody>
        ${rows.map((j) => `<tr><td><div class="stk"><b class="stk-t">${esc(j.full_name)}</b><span class="stk-s">${esc([j.city, j.province].filter(Boolean).join(', ') || '–')}</span>
            <span class="stk-s num">${esc(j.phone)}${j.email ? ` · <a href="mailto:${esc(j.email)}">${esc(j.email)}</a>` : ''}</span><span class="stk-m">${j.source === 'konsol' ? 'ditambah admin · ' : ''}${esc(dt(j.created_at))}</span>${j.note ? `<span class="stk-m">${esc(j.note)}</span>` : ''}</div></td>
          <td class="small">${j.disciplines.map((d) => `<div><b>${DN[d] || esc(d)}</b>: ${esc(brevetText(j.brevet && j.brevet[d]))}</div>`).join('')}</td>
          <td class="small"><span class="rm">${[['ktp_path', 'KTP'], ['photo_path', 'Foto'], ['bpjs_path', 'BPJS TK'], ['cert_path', 'Sertifikat']].map(([k, l]) => j[k] ? `<button class="btn btn-ghost btn-sm" data-doc="${esc(j[k])}" data-dl="${l} ${esc(j.full_name)}">${l}</button>` : '').join('') || '<span class="muted">–</span>'}</span></td>
          <td><span class="pill ${JST[j.status][1]}">${JST[j.status][0]}</span>${j.staff_name ? `<br><span class="tiny muted">Kode: ${esc(j.staff_name)}${j.staff_active === false ? ' (nonaktif)' : ''}</span>` : ''}${j.reviewed_by_name ? `<br><span class="tiny muted">oleh ${esc(j.reviewed_by_name)}</span>` : ''}${j.review_note && j.status === 'ditolak' ? `<br><span class="tiny">${esc(j.review_note)}</span>` : ''}</td>
          <td class="r">${rowMenu(j.status !== 'disetujui' ? `<button class="btn btn-ok btn-sm" data-ok="${j.id}">Setujui</button>` : '',
            [{ label: 'WhatsApp', attr: `data-wa="${j.id}"` }, j.status === 'baru' ? { label: 'Tolak', attr: `data-no="${j.id}"`, danger: true } : null,
             isSuper() ? { sep: true } : null, isSuper() ? { label: 'Hapus permanen', attr: `data-jdel="${j.id}"`, danger: true } : null])}</td></tr>`).join('')}</tbody></table></div>`
        : '<p class="empty">Tidak ada pendaftar juri di sini.</p>'}`;
    v.querySelector('#jst').onchange = (e) => { juState.status = e.target.value; pageJury(v); };
    const jd = v.querySelector('#jd'); if (jd) jd.onchange = (e) => { juState.disc = e.target.value; pageJury(v); };
    v.querySelector('#jlink').onclick = () => navigator.clipboard.writeText(link).then(() => JO.toast('Tautan formulir juri disalin.'));
    v.querySelector('#jadd').onclick = () => juryForm(v);
    v.querySelectorAll('[data-doc]').forEach((b) => b.onclick = () => preview('dokumen', b.dataset.doc, b.dataset.dl));
    v.querySelectorAll('[data-wa]').forEach((b) => b.onclick = () => { const j = rows.find((x) => x.id === b.dataset.wa); window.open(waText(j.phone, `Halo ${j.full_name}, kami dari panitia Jabar Open 2026 terkait pendaftaran juri Anda.`), '_blank', 'noopener'); });
    v.querySelectorAll('[data-no]').forEach((b) => b.onclick = async () => {
      const j = rows.find((x) => x.id === b.dataset.no);
      const note = await askReason('Tolak ' + j.full_name + '?', 'Pesan untuk pendaftar (opsional, ikut di email)', { ok: 'Tolak', okClass: 'btn-bad', required: false });
      if (note === null) return;
      try { await api('console_jury_reject', { p_id: j.id, p_note: note }); JO.toast('Pendaftar ditolak.'); pageJury(v); pollUnread(); } catch (e) { JO.toast(e.message, 'bad'); }
    });
    v.querySelectorAll('[data-ok]').forEach((b) => b.onclick = () => juryApprove(v, rows.find((x) => x.id === b.dataset.ok)));
    v.querySelectorAll('[data-jdel]').forEach((b) => b.onclick = async () => {
      const j = rows.find((x) => x.id === b.dataset.jdel);
      const reason = await askReason('Hapus pendaftar juri ' + j.full_name + '?', 'Alasan (masuk Log)', { required: false, ok: 'Hapus permanen', okClass: 'btn-bad',
        intro: 'Data dan berkas pendaftar dihapus permanen.' + (j.staff_id ? ' Kode akses juri yang sudah dibuat tidak ikut terhapus; nonaktifkan di Kode akses bila perlu.' : '') });
      if (reason === null) return;
      try { const r = await api('console_delete_jury', { p_id: j.id, p_reason: reason }); await removeFiles(r.files, 'juri ' + j.full_name); JO.toast('Pendaftar juri dihapus.'); pageJury(v); pollUnread(); }
      catch (e) { JO.toast(e.message, 'bad'); }
    });
  }
  async function juryApprove(v, j) {
    const discs = j.disciplines.filter((d) => myDiscs().includes(d));
    if (!discs.length) return JO.toast('Pendaftar ini tidak mendaftar untuk disiplin Anda.', 'bad');
    const r = await dialog({ title: 'Setujui ' + j.full_name, ok: 'Setujui & buat kode',
      body: `<p class="small">Membuat kode akses <b>juri</b> atas nama ${esc(j.full_name)} (WA ${esc(j.phone)}). Satu kode untuk satu disiplin; bila juri bertugas di dua disiplin, buat kode kedua dari Kode akses.</p>
        <div class="field"><label class="f" for="ad">Disiplin</label><select id="ad">${discs.map((d) => `<option value="${d}">${DN[d]} (brevet: ${esc(brevetText(j.brevet && j.brevet[d]))})</option>`).join('')}</select></div>
        <div class="field"><span class="f">Batasi komponen</span><div class="row">${['D', 'E', 'A', 'PEN'].map((c) => `<label class="check" style="padding:2px 10px 2px 0"><input type="checkbox" data-comp="${c}">${c}</label>`).join('')}</div><div class="f-hint">Kosongkan untuk semua komponen. Bisa diubah nanti di Kode akses.</div></div>
        <div class="field"><label class="f" for="aa">Batasi alat (pisahkan dengan koma)</label><input id="aa" placeholder="Mis. VT, UB"><div class="f-hint">Kosongkan untuk semua alat.</div></div>
        ${winEditor([])}
        <div class="field"><label class="f" for="an">Catatan internal</label><input id="an" placeholder="Mis. Juri E panel 1"></div>
        <div class="field"><label class="f" for="am">Pesan untuk juri (ikut di email persetujuan, opsional)</label><textarea id="am" rows="2" placeholder="Mis. Rapat juri 11 Desember pukul 15.00 di Arcamanik."></textarea><div class="f-hint">Email tidak memuat kode akses. Kode hanya dikirim lewat WhatsApp.</div></div>`,
      onOk: async (d) => api('console_jury_approve', { p_id: j.id, p: { discipline: d.querySelector('#ad').value,
        components: [...d.querySelectorAll('[data-comp]:checked')].map((x) => x.dataset.comp),
        apparatus: d.querySelector('#aa').value.split(',').map((x) => x.trim().toUpperCase()).filter(Boolean),
        note: d.querySelector('#an').value, message: d.querySelector('#am').value, access_windows: readWindows(d) } }) });
    if (!r) return;
    const msg = `Halo ${r.name}, Anda disetujui sebagai juri Jabar Open 2026.\nKode akses konsol penilaian: ${r.code}\nMasuk di ${JO.siteUrl()}panitia/\nKode ini pribadi, jangan dibagikan.`;
    dialog({ title: 'Kode akses untuk ' + r.name, ok: null, cancel: 'Selesai',
      body: `<div class="codebox">${esc(r.code)}</div><p class="small" style="margin-top:12px">Kirim secara pribadi ke ${esc(r.name)}. Kode ini tidak bisa ditampilkan lagi; bila hilang, buat kode baru dari Kode akses.</p>
        <div class="actions"><button type="button" class="btn btn-dark btn-sm" id="cp">Salin kode</button>
        <a class="btn btn-ok btn-sm" target="_blank" rel="noopener" href="${esc(waText(r.phone, msg))}">Kirim ke WhatsApp ${esc(r.phone)}</a></div>` }).then(() => { pageJury(v); pollUnread(); });
    setTimeout(() => { const cp = document.getElementById('cp'); if (cp) cp.onclick = () => navigator.clipboard.writeText(r.code).then(() => JO.toast('Kode disalin.')); }, 50);
  }
  async function juryForm(v) {
    const r = await dialog({ title: 'Tambah juri', ok: 'Simpan', wide: true,
      body: `<p class="small muted">Untuk juri yang dihubungi langsung oleh panitia. Setelah disimpan, setujui untuk membuat kode aksesnya.</p>
        <div class="grid-2"><div class="field"><label class="f" for="jn">Nama lengkap (dengan gelar bila ada)</label><input id="jn"></div>
          <div class="field"><label class="f" for="jp">Nomor WhatsApp</label><input id="jp" inputmode="tel" placeholder="08xx-xxxx-xxxx"></div>
          <div class="field"><label class="f" for="je">Email (opsional)</label><input id="je" type="email"></div>
          <div class="field"><label class="f" for="jc">Kota asal</label><input id="jc"></div></div>
        <div class="field"><span class="f">Disiplin (satu) dan brevet</span>${myDiscs().filter((d) => d !== 'AER').map((d) => `<div class="brv-row"><label class="check"><input type="radio" name="jdisc" data-jd="${d}">${DN[d]}</label>
          <select data-bl="${d}" disabled><option value="">Tingkat brevet…</option>${BREVET.map((b) => `<option>${b}</option>`).join('')}</select><input data-bo="${d}" placeholder="Sebutkan brevet" hidden></div>`).join('')}</div>
        <div class="grid-2"><div class="field"><label class="f" for="fk">KTP (opsional)</label><input id="fk" type="file" accept="image/*,application/pdf"></div>
          <div class="field"><label class="f" for="ff">Pas foto (opsional)</label><input id="ff" type="file" accept="image/*"></div>
          <div class="field"><label class="f" for="fb">BPJS Ketenagakerjaan (opsional di sini)</label><input id="fb" type="file" accept="image/*,application/pdf"></div>
          <div class="field"><label class="f" for="fc">Sertifikat brevet (opsional)</label><input id="fc" type="file" accept="image/*,application/pdf"></div></div>
        <div class="field"><label class="f" for="jnote">Catatan</label><input id="jnote"></div>`,
      onOk: async (d) => {
        const discs = [...d.querySelectorAll('[data-jd]:checked')].map((x) => x.dataset.jd);
        const brevet = {}; discs.forEach((k) => { brevet[k] = { level: d.querySelector(`[data-bl="${k}"]`).value }; if (brevet[k].level === 'Lainnya') brevet[k].other = d.querySelector(`[data-bo="${k}"]`).value; });
        const up = async (sel) => { const f = d.querySelector(sel).files[0]; return f ? (await JO.uploadFile('dokumen', f)).path : null; };
        const p = { full_name: d.querySelector('#jn').value, phone: d.querySelector('#jp').value, email: d.querySelector('#je').value, city: d.querySelector('#jc').value,
          disciplines: discs, brevet, note: d.querySelector('#jnote').value,
          ktp_path: await up('#fk'), photo_path: await up('#ff'), bpjs_path: await up('#fb'), cert_path: await up('#fc') };
        return api('console_jury_add', { p });
      },
      });
    if (r) { JO.toast('Juri ditambahkan. Setujui untuk membuat kodenya.'); juState.status = 'baru'; pageJury(v); }
  }
  // brevet: aktifkan pilihan saat disiplin dicentang (dipakai di dialog Tambah juri)
  document.addEventListener('change', (e) => {
    const t = e.target;
    if (t.matches && t.matches('[data-jd]')) {
      t.closest('.field').querySelectorAll('.brv-row').forEach((row) => { const on = row.contains(t) && t.checked; const s2 = row.querySelector('select'); s2.disabled = !on; if (!on) s2.value = ''; });
    }
    if (t.matches && t.matches('.brv-row select')) { const o = t.closest('.brv-row').querySelector('input[data-bo]'); o.hidden = t.value !== 'Lainnya'; }
  });

  // =====================================================================
  //  KODE AKSES
  // =====================================================================
  async function pageAccess(v) {
    const rows = await api('console_staff_list');
    v.innerHTML = `<div class="row page-act" style="justify-content:space-between;align-items:center;gap:12px 20px"><div><h1>Kode akses</h1><p class="muted">Kode hanya tampil sekali. Bila hilang, buat kode baru.</p></div>
      <button class="btn btn-primary" id="new">+ Buat kode baru</button></div><div style="height:14px"></div>
      <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Nama</th><th>Peran</th><th>Disiplin</th><th>Batasan juri</th><th>Kode</th><th>Terakhir masuk</th><th></th></tr></thead><tbody>
      ${rows.map((s) => `<tr><td><div class="stk"><b class="stk-t">${esc(s.name)}</b>${s.phone ? `<span class="stk-s num">${esc(s.phone)}</span>` : ''}${s.note ? `<span class="stk-m">${esc(s.note)}</span>` : ''}${s.active ? '' : '<span class="pill bad">nonaktif</span>'}</div></td>
        <td>${ROLE[s.role]}${s.is_dummy ? ' <span class="pill warn">DUMMY</span>' : ''}</td><td>${s.disc_group ? DGN[s.disc_group] : s.discipline ? DN[s.discipline] : 'Semua'}</td>
        <td class="small">${s.role === 'juri' ? `${s.apparatus ? 'Alat: ' + s.apparatus.join(', ') : 'Semua alat'}<br>${s.components ? 'Komponen: ' + s.components.join(', ') : 'Semua komponen'}${winSummary(s)}` : ''}</td>
        <td class="code small">…${esc(s.code_hint || '')}</td><td class="small">${s.last_login_at ? dt(s.last_login_at) : 'Belum pernah'}</td>
        <td class="r">${s.role === 'owner' || (s.role === 'superadmin' && ME.role !== 'owner') ? '' : rowMenu(
          s.active ? `<button class="btn btn-ghost btn-sm" data-rc="${s.id}">Kode baru</button>` : `<button class="btn btn-ok btn-sm" data-act="${s.id}">Aktifkan</button>`,
          [{ label: 'Ubah', attr: `data-edit="${s.id}"` },
           s.active ? null : { label: 'Kode baru', attr: `data-rc="${s.id}"` },
           s.active ? { label: 'Nonaktifkan', attr: `data-act="${s.id}"`, danger: true } : null,
           s.active || s.id === ME.id ? null : { sep: true },
           s.active || s.id === ME.id ? null : { label: 'Hapus permanen', attr: `data-del="${s.id}"`, danger: true }])}</td></tr>`).join('')}</tbody></table></div>
      <p class="tiny muted" style="margin-top:10px">Kode yang sudah dipakai tidak bisa dihapus, cukup nonaktifkan.</p>`;
    const form = (s) => `<div class="field"><label class="f">Nama pemegang kode</label><input id="sn" value="${esc(s ? s.name : '')}" placeholder="Mis. Vici Ayu"></div>
      ${s ? '' : `<div class="field"><label class="f">Peran</label><select id="sr">
        <option value="admin">Admin / verifikator (verifikasi bayar, dokumen, start list, hasil)</option>
        <option value="td">TD / Technical Director (pantau kategori, start list, nilai, hasil; hanya baca)</option>
        <option value="juri">Juri (input nilai saja; bisa dibatasi jam tugas)</option>
        <option value="pemantau">Pemantau (hanya lihat: kategori, start list, nilai, hasil)</option>
        <option value="asjur">Asisten Juri (konsol juri: ketik nilai dari lembar juri)</option>
        <option value="verifikator">Verifikator Nilai (konsol juri: verifikasi nilai, tayang live)</option>
        <option value="operator">Operator Musik (konsol juri Ritmik: hanya putar musik)</option>

        <option value="bendahara">Bendahara (hanya lihat & unduh: Gantt, RAB, Pendapatan)</option>
        ${ME.role === 'owner' ? '<option value="superadmin">Superadmin (semua, termasuk ledger)</option>' : ''}</select></div>`}
      <div class="field" id="sdw" ${s && (s.role === 'asjur' || s.role === 'verifikator') ? 'hidden' : ''}><label class="f">Disiplin</label><select id="sd"><option value="">Semua disiplin</option>${DISCS.map((d) => `<option value="${d}" ${s && s.discipline === d ? 'selected' : ''}>${DN[d]}</option>`).join('')}</select></div>
      <p class="note info small" id="sdum" ${s && s.is_dummy ? '' : 'hidden'}>Kode DUMMY berlaku untuk <b>semua disiplin</b> (Artistik, Ritmik, Aerobik). Masuk lewat kotak disiplin mana pun di ${esc(JO.siteUrl())}juri/ dan ganti disiplin dari dalam konsol juri.</p>
      <div class="field" id="sgw" ${s && (s.role === 'asjur' || s.role === 'verifikator') && !s.is_dummy ? '' : 'hidden'}><label class="f">Disiplin konsol juri</label><select id="sg">${Object.entries(DGN).map(([k, n]) => `<option value="${k}" ${s && s.disc_group === k ? 'selected' : ''}>${n}</option>`).join('')}</select>
        <div class="f-hint">Masuk di ${esc(JO.siteUrl())}juri/ lewat kotak disiplin ini.</div></div>
      <div id="jopt" ${!s || s.role !== 'juri' ? 'hidden' : ''}><div class="field"><span class="f">Batasi komponen (juri)</span><div class="row">${['D', 'E', 'A', 'PEN'].map((c) => `<label class="check" style="padding:2px 10px 2px 0"><input type="checkbox" data-comp="${c}" ${s && s.components && s.components.includes(c) ? 'checked' : ''}>${c}</label>`).join('')}</div><div class="f-hint">Kosongkan untuk semua komponen.</div></div>
        <div class="field"><label class="f">Batasi alat (juri, pisahkan dengan koma)</label><input id="sa" placeholder="Mis. VT, UB" value="${esc(s && s.apparatus ? s.apparatus.join(', ') : '')}"><div class="f-hint">Kode alat: MAG FX PH SR VT PB HB; WAG VT UB BB FX; Ritmik FH ROPE HOOP BALL CLUBS RIBBON; Aerobik RTN. Kosongkan untuk semua alat.</div></div>${winEditor(s ? s.access_windows : [])}</div>
      <div class="field"><label class="f">Nomor WhatsApp</label><input id="sph" inputmode="tel" value="${esc(s ? s.phone || '' : '')}" placeholder="08xx-xxxx-xxxx"><div class="f-hint">Tampil di halaman Kontak untuk sesama panitia dan juri.</div></div>
      <div class="field"><label class="f">Catatan</label><input id="snote" value="${esc(s ? s.note || '' : '')}" placeholder="Mis. Juri E panel 1"></div>`;
    const collect = (d) => ({ name: d.querySelector('#sn').value, role: d.querySelector('#sr') ? d.querySelector('#sr').value.replace('-dummy', '') : undefined,
      is_dummy: d.querySelector('#sr') ? /-dummy$/.test(d.querySelector('#sr').value) : undefined, disc_group: d.querySelector('#sg').value, discipline: d.querySelector('#sd').value,
      components: [...d.querySelectorAll('[data-comp]:checked')].map((x) => x.dataset.comp), apparatus: d.querySelector('#sa').value.split(',').map((x) => x.trim().toUpperCase()).filter(Boolean), note: d.querySelector('#snote').value, phone: d.querySelector('#sph').value,
      access_windows: readWindows(d) });
    const wireRole = () => { const d = document.getElementById('dlg'); const sr = d && d.querySelector('#sr'); if (sr) sr.onchange = () => { d.querySelector('#jopt').hidden = sr.value !== 'juri'; const jr = /^(asjur|verifikator)/.test(sr.value), dm = /-dummy$/.test(sr.value); d.querySelector('#sgw').hidden = !jr || dm; d.querySelector('#sdw').hidden = jr || sr.value === 'operator'; d.querySelector('#sdum').hidden = !dm; }; };
    const showCode = (name, code, juri) => dialog({ title: 'Kode akses untuk ' + name, ok: null, cancel: 'Selesai',
      body: `<div class="codebox">${esc(code)}</div><p class="small" style="margin-top:12px">Salin dan kirim secara pribadi. Kode ini tidak bisa ditampilkan lagi.</p>
        <div class="actions"><button type="button" class="btn btn-dark btn-sm" id="cp">Salin kode</button>
        <a class="btn btn-ghost btn-sm" target="_blank" rel="noopener" href="https://wa.me/?text=${encodeURIComponent(`Kode akses ${juri ? 'konsol juri' : 'konsol panitia'} Jabar Open 2026 untuk ${name}: ${code}\nMasuk di ${JO.siteUrl()}${juri ? 'juri/' : 'panitia/'}\nJangan bagikan kode ini.`)}">Kirim lewat WhatsApp</a></div>` })
      .then(() => pageAccess(v)) && setTimeout(() => { const cp = document.getElementById('cp'); if (cp) cp.onclick = () => navigator.clipboard.writeText(code).then(() => JO.toast('Kode disalin.')); }, 50);
    v.querySelector('#new').onclick = async () => {
      const pr = dialog({ title: 'Buat kode baru', ok: 'Buat kode', body: form(null), onOk: async (d) => api('console_staff_create', { p: collect(d) }) });
      wireRole(); const r = await pr;
      if (r) showCode(r.staff.name, r.code, ['asjur', 'verifikator', 'td', 'operator'].includes(r.staff.role));
    };
    v.querySelectorAll('[data-edit]').forEach((b) => b.onclick = async () => {
      const s = rows.find((x) => x.id === b.dataset.edit);
      const r = await dialog({ title: 'Ubah ' + s.name, body: form(s), onOk: async (d) => { const p = collect(d); delete p.role; await api('console_staff_update', { p_id: s.id, p: p }); return true; } });
      if (r) pageAccess(v);
    });
    v.querySelectorAll('[data-rc]').forEach((b) => b.onclick = async () => {
      const s = rows.find((x) => x.id === b.dataset.rc);
      if (!(await dialog({ title: 'Buat kode baru untuk ' + s.name + '?', ok: 'Buat kode baru', body: '<p>Kode lama langsung tidak berlaku dan sesi yang sedang masuk akan keluar.</p>' }))) return;
      try { const r = await api('console_staff_new_code', { p_id: s.id }); showCode(s.name, r.code, ['asjur', 'verifikator', 'td', 'operator'].includes(s.role)); } catch (e) { JO.toast(e.message, 'bad'); }
    });
    v.querySelectorAll('[data-del]').forEach((b) => b.onclick = async () => {
      const s = rows.find((x) => x.id === b.dataset.del);
      const r = await dialog({ title: 'Hapus kode ' + s.name + '?', ok: 'Hapus permanen', okClass: 'btn-bad',
        body: `<p>Kode <strong>${esc(s.name)}</strong> (${ROLE[s.role]}${s.discipline ? ' ' + DN[s.discipline] : ''}) dihapus dari daftar dan tidak bisa dikembalikan. Penghapusan ini tercatat di Log.</p>`,
        onOk: async () => { await api('console_staff_delete', { p_id: s.id }); return true; } });
      if (r) { JO.toast('Kode dihapus.'); pageAccess(v); }
    });
    v.querySelectorAll('[data-act]').forEach((b) => b.onclick = async () => {
      const s = rows.find((x) => x.id === b.dataset.act);
      try { await api('console_staff_update', { p_id: s.id, p: { active: !s.active } }); pageAccess(v); } catch (e) { JO.toast(e.message, 'bad'); }
    });
  }

  // =====================================================================
  //  PENGATURAN
  // =====================================================================
  // Gambar tanda tangan: latar terang -> transparan, dipotong ke goresan, maks. 700 px
  async function transparentPng(file) {
    const url = URL.createObjectURL(file);
    const img = await new Promise((res, rej) => { const i = new Image(); i.onload = () => res(i); i.onerror = () => rej(new Error('Gambar tidak terbaca')); i.src = url; });
    URL.revokeObjectURL(url);
    const sc = Math.min(1, 1400 / Math.max(img.naturalWidth, img.naturalHeight));
    const w = Math.round(img.naturalWidth * sc), h = Math.round(img.naturalHeight * sc);
    const cv = document.createElement('canvas'); cv.width = w; cv.height = h;
    const ctx = cv.getContext('2d'); ctx.drawImage(img, 0, 0, w, h);
    const d = ctx.getImageData(0, 0, w, h); const p = d.data;
    let x0 = w, y0 = h, x1 = 0, y1 = 0;
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const k = (y * w + x) * 4; const lum = (p[k] + p[k + 1] + p[k + 2]) / 3;
      const a = Math.min(p[k + 3], Math.max(0, Math.round((235 - lum) * 255 / 120)));
      p[k + 3] = a;
      if (a > 20) { if (x < x0) x0 = x; if (y < y0) y0 = y; if (x > x1) x1 = x; if (y > y1) y1 = y; }
    }
    if (x1 <= x0) throw new Error('Goresan tanda tangan tidak terdeteksi.');
    ctx.putImageData(d, 0, 0);
    const pad = 8; x0 = Math.max(0, x0 - pad); y0 = Math.max(0, y0 - pad); x1 = Math.min(w - 1, x1 + pad); y1 = Math.min(h - 1, y1 + pad);
    const cw = x1 - x0 + 1, ch = y1 - y0 + 1, s2 = Math.min(1, 700 / Math.max(cw, ch));
    const out = document.createElement('canvas'); out.width = Math.round(cw * s2); out.height = Math.round(ch * s2);
    out.getContext('2d').drawImage(cv, x0, y0, cw, ch, 0, 0, out.width, out.height);
    return await new Promise((r) => out.toBlob(r, 'image/png'));
  }

  // Notifikasi WhatsApp ke admin pendaftaran (dikirim Apps Script lewat gateway)
  async function drawWa(card) {
    if (!card) return;
    let W;
    try { W = await api('console_wa'); } catch (e) { card.innerHTML = `<h2>Notifikasi WhatsApp</h2><p class="note bad small">${esc(e.message)}</p>`; return; }
    const live = W.last_poll && (Date.now() - new Date(W.last_poll).getTime() < 30 * 60 * 1000);
    const dn = (c) => (c ? DN[c] || c : 'Semua disiplin');
    card.innerHTML = `<h2>Notifikasi WhatsApp</h2>
      <p class="small">Ringkasan bukti bayar baru dikirim setiap ${W.interval_min} menit, hanya bila ada yang baru.</p>
      <p class="small">${live ? `<span class="pill ok">Terhubung</span> Terakhir diperiksa ${dt(W.last_poll)}` : '<span class="pill warn">Belum terhubung</span> Isi FONNTE_TOKEN di Apps Script (lihat panduan).'}</p>
      <div class="row" style="gap:10px;align-items:end;flex-wrap:wrap">
        <label class="check" style="margin:0"><input type="checkbox" id="wa_on" ${W.enabled ? 'checked' : ''}><span>Kirim notifikasi</span></label>
        <div class="field" style="margin:0;width:150px"><label class="f" for="wa_int">Interval (menit)</label><input id="wa_int" type="number" min="5" max="240" value="${W.interval_min}"></div>
        <button class="btn btn-ghost btn-sm" id="wa_set">Simpan</button>
      </div>
      <h3 style="margin-top:16px">Penerima</h3>
      <div class="tbl-wrap"><table class="tbl"><thead><tr><th>Nama</th><th>Nomor</th><th>Disiplin</th><th></th></tr></thead><tbody>
        ${W.recipients.map((r) => `<tr class="${r.active ? '' : 'muted'}"><td><strong>${esc(r.name)}</strong>${r.active ? '' : ' <span class="pill">nonaktif</span>'}</td><td class="small">${esc(r.phone)}</td><td class="small">${esc(dn(r.discipline))}</td>
          <td class="r"><button class="btn btn-ghost btn-sm" data-wae="${r.id}">Ubah</button> ${r.active ? `<button class="btn btn-ghost btn-sm" data-wat="${r.id}">Kirim tes</button>` : ''}</td></tr>`).join('')
          || '<tr><td colspan="4" class="muted">Belum ada penerima. Tambahkan admin pendaftaran.</td></tr>'}
      </tbody></table></div>
      <button class="btn btn-primary btn-sm" id="wa_add" style="margin-top:10px">Tambah penerima</button>
      <h3 style="margin-top:16px">Pesan terakhir</h3>
      <div class="tbl-wrap" style="max-height:320px;overflow:auto"><table class="tbl"><tbody>
        ${W.recent.map((o) => `<tr><td class="small"><strong>${esc(o.name || o.to)}</strong> · ${o.kind === 'tes' ? 'tes' : 'ringkasan'}<br><span class="muted">${dt(o.created_at)}</span>${o.error ? `<br><span style="color:var(--bad)">${esc(o.error)}</span>` : ''}</td>
          <td><span class="pill ${o.status === 'sent' ? 'ok' : o.status === 'error' ? 'bad' : 'warn'}">${esc(o.status === 'sent' ? 'terkirim' : o.status === 'error' ? 'gagal' : 'antre')}</span></td></tr>`).join('') || '<tr><td class="muted">Belum ada pesan.</td></tr>'}
      </tbody></table></div>`;
    const edit = async (r) => {
      r = r || { name: '', phone: '', discipline: '', active: true };
      const res = await dialog({ title: r.id ? 'Ubah penerima' : 'Tambah penerima', ok: 'Simpan',
        body: `<div class="field"><label class="f" for="wn">Nama</label><input id="wn" value="${esc(r.name)}" placeholder="mis. Vici (admin WAG)"></div>
          <div class="field"><label class="f" for="wp">Nomor WhatsApp</label><input id="wp" inputmode="tel" value="${esc(r.phone)}" placeholder="08xx-xxxx-xxxx"></div>
          <div class="field"><label class="f" for="wd">Disiplin</label><select id="wd"><option value="">Semua disiplin</option>
            ${Object.keys(DN).map((c) => `<option value="${c}" ${r.discipline === c ? 'selected' : ''}>${esc(DN[c])}</option>`).join('')}</select>
            <div class="tiny muted">Penerima satu disiplin hanya mendapat pendaftaran disiplin itu.</div></div>
          ${r.id ? `<label class="check"><input type="checkbox" id="wa_act" ${r.active ? 'checked' : ''}><span>Aktif</span></label>` : ''}`,
        onOk: async (d) => api('console_wa_save', { p: { id: r.id || null, name: d.querySelector('#wn').value, phone: d.querySelector('#wp').value,
          discipline: d.querySelector('#wd').value, active: r.id ? d.querySelector('#wa_act').checked : true } }) });
      if (res) { JO.toast('Penerima disimpan.'); drawWa(card); }
    };
    card.querySelector('#wa_add').onclick = () => edit(null);
    card.querySelectorAll('[data-wae]').forEach((b) => b.onclick = () => edit(W.recipients.find((x) => x.id === b.dataset.wae)));
    card.querySelectorAll('[data-wat]').forEach((b) => b.onclick = async () => {
      try { await api('console_wa_test', { p_id: b.dataset.wat }); JO.toast('Pesan tes masuk antrean; terkirim dalam 1 menit bila Apps Script terhubung.'); drawWa(card); }
      catch (e) { JO.toast(e.message, 'bad'); }
    });
    card.querySelector('#wa_set').onclick = async () => {
      try { await api('console_wa_settings', { p: { enabled: card.querySelector('#wa_on').checked, interval_min: Number(card.querySelector('#wa_int').value) } }); JO.toast('Pengaturan notifikasi disimpan.'); drawWa(card); }
      catch (e) { JO.toast(e.message, 'bad'); }
    };
  }
  // Direktori atlet publik (atlet.html): otomatis buka 12 Des 00:00 WIB, bisa dipaksa buka/tutup
  async function drawDirectory(box) {
    if (!box) return;
    box.innerHTML = '<h2>Direktori atlet publik</h2><p class="small muted">Memuat…</p>';
    let D;
    try { D = await api('console_athletes_directory'); }
    catch (e) { box.innerHTML = `<h2>Direktori atlet publik</h2><p class="note warn small">Fitur ini belum aktif di database (${esc(e.message)}). Jalankan patch SQL direktori atlet terlebih dahulu.</p>`; return; }
    const rel = D.release_at ? new Date(D.release_at) : null;
    const relTxt = rel ? rel.toLocaleString('id-ID', { timeZone: 'Asia/Jakarta', weekday: 'long', day: 'numeric', month: 'long', year: 'numeric', hour: '2-digit', minute: '2-digit' }) + ' WIB' : '–';
    const modes = [['auto', 'Otomatis', 'Terbuka mulai ' + relTxt + '.'], ['on', 'Buka sekarang', 'Halaman Atlet dan menunya tampil untuk publik.'], ['off', 'Tutup', 'Tetap tertutup, termasuk setelah tanggal otomatis.']];
    box.innerHTML = `<h2>Direktori atlet publik</h2>
      <p class="small">Halaman <a href="../atlet.html" target="_blank" rel="noopener">Atlet</a> menampilkan atlet terdaftar penuh (lunas dan dokumen valid) beserta tim beregu. Pas foto atlet di bawah 10 tahun tidak pernah ditampilkan.</p>
      <p class="small">Status sekarang: ${D.open ? '<span class="pill ok">Terbuka</span>' : '<span class="pill">Tertutup</span>'} · ${D.visible} atlet, ${D.teams} tim akan tampil${D.hidden_photos ? ` · ${D.hidden_photos} tanpa foto (di bawah 10 tahun)` : ''}</p>
      <div class="choices">${modes.map(([k, l, d]) => `<label class="choice"><input type="radio" name="dirmode" value="${k}" ${D.mode === k ? 'checked' : ''}><span><span class="c-title">${l}</span><br><span class="c-sub">${esc(d)}</span></span></label>`).join('')}</div>`;
    box.querySelectorAll('input[name=dirmode]').forEach((r) => r.onchange = async () => {
      try { await api('console_set_athletes_directory', { p_mode: r.value }); JO.toast('Direktori atlet: ' + modes.find((m) => m[0] === r.value)[1] + '.'); drawDirectory(box); }
      catch (e) { JO.toast(e.message, 'bad'); drawDirectory(box); }
    });
  }
  async function pageSettings(v) {
    const D = await api('console_settings');
    const S = D.settings;
    setTimeout(() => {
      const ob2 = v.querySelector('#orph'); if (!ob2) return;
      ob2.onclick = async () => {
        const box = v.querySelector('#orphres'); loading(box);
        try {
          const files = await api('console_orphan_files');
          if (!files.length) { box.innerHTML = '<p class="note ok small">Tidak ada berkas tak terpakai.</p>'; return; }
          const kb = Math.round(files.reduce((a, f) => a + (f.size || 0), 0) / 1024);
          box.innerHTML = `<p class="small">${files.length} berkas (${kb} KB) tidak dipakai data mana pun.</p><button type="button" class="btn btn-bad btn-sm" id="orphdel">Hapus ${files.length} berkas</button>`;
          box.querySelector('#orphdel').onclick = async () => {
            if (!(await dialog({ title: 'Hapus ' + files.length + ' berkas?', ok: 'Hapus permanen', okClass: 'btn-bad', body: '<p>Berkas dihapus dari penyimpanan dan tidak bisa dikembalikan.</p>' }))) return;
            const n = await removeFiles(files, 'berkas tak terpakai');
            box.innerHTML = `<p class="note ok small">${n} berkas dihapus.</p>`;
          };
        } catch (e) { box.innerHTML = `<p class="note bad small">${esc(e.message)}</p>`; }
      };
    }, 0);
    const ob = await api('console_outbox');
    const sig = S.signatories || [];
    const val = (k) => (S[k] == null ? '' : S[k]);
    const dl = S.registration_deadline ? new Date(S.registration_deadline) : null;
    const dlLocal = dl ? new Date(dl.getTime() + 7 * 3600 * 1000).toISOString().slice(0, 16) : '';
    v.innerHTML = `<h1>Pengaturan</h1>
      <div class="split">
      <div>
        <section class="card"><h2>QRIS pembayaran</h2>
          <p class="small muted">Unggah gambar QRIS dari GoPay Merchant / GoBiz (PNG atau JPG). Gambar tampil di halaman tagihan dan status.</p>
          <div class="pay pay-set"><div class="qris">${S.qris_image_url ? `<img src="${esc(S.qris_image_url)}" alt="QRIS">` : '<p class="small muted" style="margin:8px">Belum ada</p>'}</div>
          <div><input type="file" id="qf" accept="image/png,image/jpeg,image/webp"><div class="field" style="margin-top:12px"><label class="f">Nama merchant</label><input data-s="qris_merchant" value="${esc(val('qris_merchant'))}"></div>
          <div class="field"><label class="f">Catatan pembayaran</label><textarea data-s="payment_note">${esc(val('payment_note'))}</textarea></div></div></div></section>
        <section class="card"><h2>Pendaftaran</h2>
          <label class="check"><input type="checkbox" data-sb="registration_open" ${S.registration_open ? 'checked' : ''}>Pendaftaran dibuka</label>
          <div class="grid-2"><div class="field"><label class="f">Batas pendaftaran (WIB)</label><input id="rd" type="datetime-local" value="${dlLocal}"></div>
          <div class="field"><label class="f">Teks batas pembayaran</label><input data-s="payment_deadline_label" value="${esc(val('payment_deadline_label'))}"></div>
          <div class="field"><label class="f">Maks. atlet per pendaftaran</label><input data-sn="max_athletes" type="number" value="${val('max_athletes')}"></div>
          <div class="field"><label class="f">Batas nominal QRIS (Rp)</label><input data-sn="qris_cap" type="number" value="${val('qris_cap')}"></div>
          <div class="field"><label class="f">Email kontak publik</label><input data-s="contact_email" value="${esc(val('contact_email'))}"></div></div>
          <label class="check"><input type="checkbox" data-sb="email_guardians" ${S.email_guardians ? 'checked' : ''}>Kirim email AIC juga ke orang tua/wali</label></section>
        <section class="card"><h2>Berkas tak terpakai</h2>
          <p class="small muted">Berkas yang tidak lagi dipakai data mana pun. Penghapusan permanen.</p>
          <div class="actions"><button type="button" class="btn btn-ghost btn-sm" id="orph">Periksa berkas tak terpakai</button></div><div id="orphres"></div></section>
        <section class="card"><h2>Penanda tangan sertifikat</h2>
          <p class="small muted">PNG berlatar transparan atau putih.</p>
          <label class="check"><input type="checkbox" data-sb="certificates_open" ${S.certificates_open ? 'checked' : ''}>Sertifikat bisa diunduh peserta</label>
          <p class="tiny muted">Bila tidak dicentang, peserta tidak bisa mengunduh sertifikat di halaman status walau hasil sudah dipublikasikan. Unduhan panitia di Hasil &amp; medali tetap bisa.</p>
          ${[0, 1].map((i) => `<div class="sig-row"><div class="sig-prev" data-sigprev="${i}"></div><div style="flex:1;min-width:0"><div class="grid-2"><div class="field"><label class="f">Nama ${i + 1}</label><input data-sig="${i}" data-f="name" value="${esc(sig[i] ? sig[i].name : '')}"></div>
            <div class="field"><label class="f">Jabatan ${i + 1}</label><input data-sig="${i}" data-f="title" value="${esc(sig[i] ? sig[i].title : '')}"></div></div>
            <div class="row" style="gap:8px"><label class="btn btn-ghost btn-sm" style="position:relative;overflow:hidden">Unggah tanda tangan<input type="file" accept="image/png,image/jpeg" data-sigfile="${i}" style="position:absolute;inset:0;opacity:0;cursor:pointer"></label>
            <button type="button" class="btn btn-ghost btn-sm" data-sigdel="${i}">Hapus gambar</button></div></div></div>`).join('')}</section>
        ${ME.role === 'owner' ? `<section class="card"><h2>Alamat situs</h2><div class="field"><label class="f">URL publik (untuk tautan email & QR)</label><input data-s="site_url" value="${esc(val('site_url'))}"></div></section>` : ''}
        <div class="sticky-actions"><button class="btn btn-primary" id="save">Simpan pengaturan</button></div>
      </div>
      <div>
        <section class="card"><h2>Pengirim email (Gmail)</h2>
          <p class="small">${ob.last_poll ? 'Terakhir terhubung ' + dt(ob.last_poll) : '<strong>Belum pernah terhubung.</strong> Pasang Google Apps Script sesuai panduan.'}</p>
          ${ME.role === 'owner' ? '<button class="btn btn-ghost btn-sm" id="sec">Buat secret email baru</button><p class="tiny muted">Secret lama langsung tidak berlaku; perbarui juga di Apps Script.</p>' : ''}
          <div class="tbl-wrap" style="margin-top:12px;max-height:520px;overflow:auto"><table class="tbl"><thead><tr><th>Email</th><th>Status</th><th></th></tr></thead><tbody>
          ${ob.rows.map((o) => `<tr><td class="small"><strong>${esc(o.subject)}</strong><br>${esc(o.to)}${o.cc ? ' cc ' + esc(o.cc) : ''}<br><span class="muted">${dt(o.created_at)}</span>${o.last_error ? `<br><span style="color:var(--bad)">${esc(o.last_error)}</span>` : ''}</td>
            <td><span class="pill ${o.status === 'sent' ? 'ok' : o.status === 'error' ? 'bad' : 'warn'}">${esc(o.status)}</span></td>
            <td>${o.status === 'error' || o.status === 'sending' ? `<button class="btn btn-ghost btn-sm" data-retry="${o.id}">Ulangi</button>` : ''}</td></tr>`).join('') || '<tr><td colspan="3" class="muted">Belum ada email.</td></tr>'}</tbody></table></div></section>
        <section class="card" id="wa-card"></section>
        <section class="card" id="dir-card"></section>
        ${ME.role === 'owner' ? `<section class="card"><h2>Modul proyek</h2>
          <p class="small">Bila nonaktif, menu modul hilang untuk semua selain owner.</p>
          <label class="check"><input type="checkbox" id="pm_on" ${ME.pm_enabled !== false ? 'checked' : ''}><span>Modul proyek aktif</span></label></section>` : ''}
      </div></div>`;
    drawWa(v.querySelector('#wa-card'));
    drawDirectory(v.querySelector('#dir-card'));
    const pmT = v.querySelector('#pm_on');
    if (pmT) pmT.onchange = async () => {
      try { const r = await api('console_pm_toggle', { p_on: pmT.checked }); ME.pm_enabled = r.enabled; JO.toast(r.enabled ? 'Modul proyek aktif.' : 'Modul proyek dinonaktifkan untuk peran lain.'); }
      catch (e) { pmT.checked = !pmT.checked; JO.toast(e.message, 'bad'); }
    };
    const sigImg = [0, 1].map((i) => (sig[i] && sig[i].sig) || '');
    const drawSig = (i) => {
      const box = v.querySelector(`[data-sigprev="${i}"]`); const u = sigImg[i];
      box.innerHTML = u ? `<img src="${esc(/^https?:/.test(u) ? u : '../' + u)}" alt="Tanda tangan ${i + 1}">` : '<span class="tiny muted">Belum ada tanda tangan</span>';
    };
    [0, 1].forEach(drawSig);
    v.querySelectorAll('[data-sigdel]').forEach((b) => b.onclick = () => { sigImg[b.dataset.sigdel] = ''; drawSig(Number(b.dataset.sigdel)); JO.toast('Klik Simpan pengaturan untuk menerapkan.'); });
    v.querySelectorAll('[data-sigfile]').forEach((inp) => inp.onchange = async (e) => {
      const i = Number(inp.dataset.sigfile); const file = e.target.files[0]; if (!file) return;
      try {
        await JO.ensureSession();
        const blob = await transparentPng(file);
        const path = `ttd/ttd-${i + 1}-${Date.now()}.png`;
        const { error } = await JO.sb.storage.from('publik').upload(path, await blob.arrayBuffer(), { contentType: 'image/png', upsert: false });
        if (error) throw new Error(error.message);
        sigImg[i] = JO.sb.storage.from('publik').getPublicUrl(path).data.publicUrl;
        drawSig(i); JO.toast('Tanda tangan diunggah. Klik Simpan pengaturan untuk menerapkan.');
      } catch (err) { JO.toast('Unggah tanda tangan gagal: ' + err.message, 'bad'); }
    });
    v.querySelector('#qf').onchange = async (e) => {
      const file = e.target.files[0]; if (!file) return;
      try {
        await JO.ensureSession();
        const ext = file.type === 'image/png' ? 'png' : file.type === 'image/webp' ? 'webp' : 'jpg';
        const path = `qris/qris-${Date.now()}.${ext}`;
        const { error } = await JO.sb.storage.from('publik').upload(path, await file.arrayBuffer(), { contentType: file.type, upsert: false });
        if (error) throw new Error(error.message);
        const url = JO.sb.storage.from('publik').getPublicUrl(path).data.publicUrl;
        await api('console_save_setting', { p_key: 'qris_image_url', p_value: url });
        JO.toast('QRIS diperbarui.'); pageSettings(v);
      } catch (err) { JO.toast('Unggah QRIS gagal: ' + err.message, 'bad'); }
    };
    v.querySelector('#save').onclick = async (ev) => {
      const btn = ev.currentTarget; btn.disabled = true;
      try {
        const ch = [];
        v.querySelectorAll('[data-s]').forEach((i) => { if (i.value !== String(val(i.dataset.s))) ch.push([i.dataset.s, i.value]); });
        v.querySelectorAll('[data-sn]').forEach((i) => { if (i.value !== String(val(i.dataset.sn))) ch.push([i.dataset.sn, Number(i.value)]); });
        v.querySelectorAll('[data-sb]').forEach((i) => { if (i.checked !== !!S[i.dataset.sb]) ch.push([i.dataset.sb, i.checked]); });
        const rd = v.querySelector('#rd').value; if (rd && rd !== dlLocal) ch.push(['registration_deadline', rd + ':59+07:00']);
        const sg = [0, 1].map((i) => Object.assign({ name: v.querySelector(`[data-sig="${i}"][data-f=name]`).value.trim(), title: v.querySelector(`[data-sig="${i}"][data-f=title]`).value.trim() },
          sigImg[i] ? { sig: sigImg[i] } : {})).filter((x) => x.name);
        if (JSON.stringify(sg) !== JSON.stringify(sig)) ch.push(['signatories', sg]);
        for (const [k, val_] of ch) await api('console_save_setting', { p_key: k, p_value: val_ });
        JO.toast(ch.length ? `${ch.length} pengaturan disimpan.` : 'Tidak ada perubahan.');
        if (ch.length) pageSettings(v);
      } catch (e) { JO.toast(e.message, 'bad'); }
      finally { btn.disabled = false; }
    };
    const sec = v.querySelector('#sec');
    if (sec) sec.onclick = async () => {
      if (!(await dialog({ title: 'Buat secret email baru?', ok: 'Buat', body: '<p>Pengirim email berhenti sampai secret baru dipasang di Apps Script (Project Settings → Script properties → SECRET).</p>' }))) return;
      const r = await api('console_new_email_secret');
      dialog({ title: 'Secret email baru', ok: null, cancel: 'Selesai', body: `<div class="codebox" style="font-size:1rem;word-break:break-all">${esc(r.secret)}</div><p class="small">Tempel di Apps Script sebagai Script property <span class="kbd">SECRET</span>. Tidak ditampilkan lagi.</p>` });
    };
    v.querySelectorAll('[data-retry]').forEach((b) => b.onclick = async () => { await api('console_outbox_retry', { p_id: Number(b.dataset.retry) }); pageSettings(v); });
  }

  // =====================================================================
  //  LOG
  // =====================================================================
  // ---- Log: tindakan dan detail dalam kalimat biasa (bukan kode JSON) ----
  const LOG_ACT = {
    masuk: 'Masuk konsol', pendaftaran_baru: 'Pendaftaran baru', bukti_bayar_diunggah: 'Bukti bayar diunggah',
    pembayaran_lunas: 'Ditandai lunas', pembayaran_ditolak: 'Bukti bayar ditolak', pendaftaran_dibatalkan: 'Pendaftaran dibatalkan',
    pendaftaran_dihapus: 'Pendaftaran dihapus', pendaftaran_kedaluwarsa: 'Kedaluwarsa (tanpa bukti bayar)',
    dokumen_valid: 'Dokumen valid', dokumen_tidak_valid: 'Dokumen tidak valid', musik_ok: 'Musik bisa dibuka', musik_tidak_bisa: 'Musik tidak bisa dibuka',
    priangan_disetujui: 'Priangan disetujui', priangan_ditolak: 'Priangan ditolak', data_atlet_diubah: 'Data atlet diubah', berkas_atlet_diubah: 'Berkas atlet diubah', atlet_dihapus: 'Atlet dihapus',
    pindah_kategori: 'Pindah kategori', kategori_digabung: 'Kategori digabung', penanggung_jawab_diubah: 'Penanggung jawab diubah', klub_diubah: 'Klub pendaftaran diganti', kategori_ditambah: 'Kategori ditambah', kategori_dihapus: 'Kategori dihapus', atlet_ditambah: 'Atlet ditambah', tim_dibuat: 'Tim beregu dibuat', tim_diubah: 'Tim beregu diubah', tim_dihapus: 'Tim beregu dihapus', anggota_tim_ditambah: 'Anggota tim ditambah', anggota_tim_dikeluarkan: 'Anggota tim dikeluarkan', musik_diubah_panitia: 'Tautan musik diubah panitia', kirim_ulang_email: 'Email dikirim ulang', impor_mutasi: 'Impor mutasi GoBiz', cocokkan_mutasi: 'Mutasi dicocokkan',
    kode_dibuat: 'Kode akses dibuat', kode_diubah: 'Data kode diubah', kode_diganti: 'Kode akses diganti', kode_dihapus: 'Kode akses dihapus',
    klub_disimpan: 'Klub disimpan', klub_digabung: 'Klub digabung', klub_dihapus: 'Klub dihapus',
    faq_status: 'Status FAQ diubah', faq_diubah: 'FAQ diubah', faq_dibuat: 'FAQ dibuat', faq_kategori_dibuat: 'Kategori FAQ dibuat', faq_kategori_diubah: 'Kategori FAQ diubah',
    juri_mendaftar: 'Juri mendaftar', juri_disetujui: 'Juri disetujui', juri_ditolak: 'Juri ditolak', juri_ditambah: 'Juri ditambahkan', juri_dihapus: 'Juri dihapus',
    nilai_dikunci: 'Nilai dikunci', nilai_dibuka: 'Kunci nilai dibuka', nilai_akhir: 'Nilai akhir diisi', input_setelah_kunci: 'Nilai diubah setelah kunci',
    hasil_dipublikasikan: 'Hasil dipublikasikan', hasil_ditarik: 'Hasil ditarik', hasil_beregu_dipublikasikan: 'Hasil beregu dipublikasikan', hasil_beregu_ditarik: 'Hasil beregu ditarik',
    start_list_disimpan: 'Start list disimpan', start_list_dipublikasikan: 'Start list dipublikasikan', start_list_ditarik: 'Start list ditarik',
    sesi_disimpan: 'Sesi disimpan', sesi_dihapus: 'Sesi dihapus', undian_urutan: 'Undian urutan tampil', status_entri: 'Status peserta diubah',
    kategori_diubah: 'Kategori diubah', kategori_dibuat: 'Kategori dibuat', kategori_dihapus_permanen: 'Kategori dihapus permanen', aturan_diubah: 'Aturan pendaftaran diubah', disiplin_diubah: 'Disiplin diubah', pengaturan_diubah: 'Pengaturan diubah', secret_email_diganti: 'Secret email diganti',
    laporan_dibuat: 'Laporan masalah dibuat', laporan_status: 'Status laporan diubah', laporan_dihapus: 'Laporan dihapus', pesan_dihapus: 'Pesan chat dihapus',
    calon_mitra_masuk: 'Calon mitra masuk', calon_mitra_status: 'Status calon mitra diubah', calon_mitra_dihapus: 'Calon mitra dihapus', berkas_dihapus: 'Berkas yatim dihapus', data_uji_dihapus: 'Data uji dihapus',
    wa_penerima_disimpan: 'Penerima WA disimpan', wa_pengaturan: 'Pengaturan WA diubah', wa_tes: 'Tes WA dikirim',
    massal_kode_dibuat: 'Kode massal dibuat', massal_kode_diganti: 'Kode massal diganti', massal_kode_dicabut: 'Kode massal dicabut',
    massal_diperpanjang: 'Masa pengisian massal diperpanjang', massal_batas_bayar: 'Batas bayar massal diperpanjang', massal_batch_dikirim: 'Batch massal dikirim',
    massal_bukti_transfer: 'Bukti transfer massal diunggah', massal_transfer_cocok: 'Transfer massal cocok', massal_transfer_tidak_cocok: 'Transfer massal tidak cocok', massal_bukti_dihapus: 'Bukti transfer massal dihapus', massal_dihapus: 'Kode massal dihapus',
    laporan_diunduh: 'Laporan pendaftaran diunduh',
    proyek_simpan: 'Data proyek disimpan', proyek_unggah: 'Data proyek diunggah', proyek_arsip: 'Data proyek diarsipkan', proyek_saklar: 'Modul proyek dinyalakan/dimatikan',
  };
  const logAction = (a) => LOG_ACT[a] || (a.charAt(0).toUpperCase() + a.slice(1).replace(/_/g, ' '));
  const LOG_KEY = { code: 'Kode', name: 'Nama', note: 'Keterangan', reason: 'Alasan', amount: 'Nominal', total: 'Total', athletes: 'Atlet', teams: 'Tim',
    role: 'Peran', discipline: 'Disiplin', disciplines: 'Disiplin', phone: 'WA', slug: 'FAQ', status: 'Status', kab_kota: 'Kota', province: 'Provinsi',
    submissions: 'Pendaftaran', kind: 'Jenis', country: 'Negara', verified: 'Terverifikasi', category: 'Kategori', from: 'Dari', to: 'Ke', title: 'Judul', count: 'Jumlah', files: 'Berkas', rows: 'Baris' };
  const LOG_ST = { menunggu_pembayaran: 'menunggu pembayaran', menunggu_verifikasi: 'menunggu verifikasi', lunas: 'lunas', perlu_perbaikan: 'perlu perbaikan', dibatalkan: 'dibatalkan',
    draf: 'Draf', terbit: 'Terbit', arsip: 'Arsip' };
  function logVal(k, v) {
    if (Array.isArray(v)) return v.map((x) => (k.startsWith('discipline') ? DN[x] || x : typeof x === 'object' ? '' : x)).filter(Boolean).join(', ');
    if (typeof v === 'boolean') return v ? 'ya' : 'tidak';
    if (['amount', 'total', 'paid_amount'].includes(k) && typeof v === 'number') return fmtRp(v);
    if (k === 'discipline') return DN[v] || v;
    if (k === 'role') return ROLE[v] || v;
    if (typeof v === 'object') return '';
    return LOG_ST[v] || String(v);
  }
  function logDetail(r) {
    const d = r.detail || {}, c = r.ctx || {};
    const parts = [];
    const add = (x) => { if (x !== null && x !== undefined && String(x).trim() !== '') parts.push(String(x)); };
    const who = c.athlete ? c.athlete + (c.athlete_no ? ` (${c.athlete_no})` : '') : c.athletes && typeof c.athletes === 'string' ? c.athletes : d.name;
    const where = [c.club, c.code || d.code].filter(Boolean).join(' · ');
    switch (r.action) {
      case 'masuk': return '<span class="muted">–</span>';
      case 'dokumen_valid': case 'dokumen_tidak_valid': case 'musik_ok': case 'musik_tidak_bisa': case 'priangan_disetujui': case 'priangan_ditolak':
        add(who); add(c.category); add(where); if (d.note) add('Catatan: ' + d.note); break;
      case 'pembayaran_lunas':
        add(where); if (d.amount != null) add(fmtRp(d.amount));
        add(d.mutation_match ? 'cocok dengan mutasi GoBiz' : 'diperiksa manual (belum ada mutasi GoBiz)');
        if (d.note) add('Catatan verifikator: ' + d.note); break;
      case 'pendaftaran_baru':
        add(where); if (d.athletes != null) add(d.athletes + ' atlet'); if (d.teams) add(d.teams + ' tim'); if (d.total != null) add('total ' + fmtRp(d.total)); break;
      case 'pendaftaran_dibatalkan':
        add(where); if (d.reason) add('Alasan: ' + d.reason); if (d.was) add('sebelumnya ' + logVal('status', d.was)); break;
      case 'bukti_bayar_diunggah': add(where); break;
      case 'berkas_atlet_diubah':
        add((d.athlete || '') + (d.athlete_no ? ` (${d.athlete_no})` : '')); add(d.code); add(`${d.file} ${FACT[d.action] || d.action}`);
        if (d.reason) add('Alasan: ' + d.reason); if (d.aic) add('AIC diterbitkan ulang'); break;
      case 'kode_dibuat': add(d.name); add(ROLE[d.role] || d.role); if (d.discipline) add(DN[d.discipline] || d.discipline); break;
      case 'kode_diganti': add('Kode baru untuk ' + (d.name || '-')); break;
      case 'faq_status': add(d.slug); if (d.from || d.to) add(`${logVal('s', d.from)} → ${logVal('s', d.to)}`); break;
      default:
        if (where && !d.code) add(where);
        if (who && !d.name) add(who);
        Object.entries(d).forEach(([k, v]) => {
          if (v === null || v === '' || (Array.isArray(v) && !v.length) || k === 'id' || /_id$/.test(k) || /^[0-9a-f-]{36}$/i.test(String(v))) return;
          const val = logVal(k, v); if (!val) return;
          add(k === 'name' || k === 'code' ? val : `${LOG_KEY[k] || k.replace(/_/g, ' ')}: ${val}`);
        });
    }
    return parts.length ? esc(parts.join(' · ')) : '<span class="muted">–</span>';
  }

  async function pageLog(v) {
    v.innerHTML = `<h1>Log</h1>
      <div class="tabs"><button data-t="a" aria-selected="true">Aktivitas</button><button data-t="s" aria-selected="false">Koreksi nilai</button></div><div id="lb"></div>`;
    const lb = v.querySelector('#lb');
    const act = async () => {
      loading(lb);
      const rows = await api('console_audit', { p_filter: { limit: 500 } });
      lb.innerHTML = `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Waktu</th><th>Oleh</th><th>Tindakan</th><th>Detail</th></tr></thead><tbody>
        ${rows.map((r) => `<tr><td class="small nowrap">${dt(r.at)}</td><td>${esc(r.staff || 'Pendaftar')}</td><td>${esc(logAction(r.action))}</td><td class="small" style="max-width:520px">${logDetail(r)}</td></tr>`).join('')}</tbody></table></div>`;
    };
    const sco = async () => {
      loading(lb);
      const rows = await api('console_score_log', { p_filter: {} });
      lb.innerHTML = rows.length ? `<div class="tbl-wrap"><table class="tbl"><thead><tr><th>Waktu</th><th>Kategori</th><th>Atlet</th><th>Alat</th><th>Komp.</th><th class="r">Lama</th><th class="r">Baru</th><th>Juri</th><th>Diubah oleh</th><th>Alasan</th></tr></thead><tbody>
        ${rows.map((r) => `<tr><td class="small">${dt(r.at)}</td><td class="small">${esc(r.category || '')}</td><td class="small">${esc((r.athletes || []).map((a) => a.name).join(' & '))}</td>
          <td>${esc(r.apparatus || '')}</td><td>${esc(r.component || '')}</td><td class="r num">${num3(r.old_value)}</td><td class="r num">${num3(r.new_value)}</td>
          <td class="small">${esc(r.judge || '')}</td><td class="small">${esc(r.changed_by || '')}</td><td class="small">${esc(r.reason || '')}</td></tr>`).join('')}</tbody></table></div>` : '<p class="empty">Belum ada koreksi nilai.</p>';
    };
    v.querySelectorAll('[data-t]').forEach((b) => b.onclick = () => { v.querySelectorAll('[data-t]').forEach((x) => x.setAttribute('aria-selected', String(x === b))); b.dataset.t === 'a' ? act() : sco(); });
    await act();
  }

  // ---------------- mulai ----------------
  (async function boot() {
    try { await JO.ensureSession(); }
    catch (e) { root.innerHTML = `<div class="login"><div class="card"><p class="note bad">${esc(e.message)}</p><button class="btn btn-ghost" onclick="location.reload()">Muat ulang</button></div></div>`; return; }
    try { ME = await rpc(JURI ? 'console_juri_me' : 'console_me'); } catch (e) { ME = null; }
    if (!ME) return showLogin();
    if (!JURI && (ME.role === 'asjur' || ME.role === 'verifikator' || ME.role === 'operator')) { location.href = '../juri/'; return; }
    try { await startApp(); } catch (e) { showLogin(e.message); }
  })();
})();
