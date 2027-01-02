/* Jabar Open 2026 — FAQ: dipakai di beranda (#faq) dan halaman faq.html.
   Berdiri sendiri (tanpa common.js): mengambil data lewat REST RPC public_faq. */
(function () {
  'use strict';
  const C = window.JO_CONFIG || {};
  const L = {
    id: { search: 'Cari pertanyaan', search_ph: 'Ketik kata kunci, mis. sertifikat, foto', all: 'Semua', copy: 'Salin tautan', copied: 'Tautan disalin',
      none: 'Tidak ada pertanyaan yang cocok. Coba kata lain, atau hubungi panitia.', results: '{n} pertanyaan', clear: 'Hapus pencarian',
      tabs: 'Kategori pertanyaan', more: 'Lihat semua pertanyaan', error: 'FAQ belum bisa dimuat. Muat ulang halaman ini.',
      arc: 'Arsip Jabar Open 2026', arc_n: '{n} pertanyaan', arc_d: 'Kejuaraan sudah selesai dan pendaftarannya ditutup. Jawaban di bawah disimpan sebagai acuan.' },
    en: { search: 'Search questions', search_ph: 'Type a keyword, e.g. certificate, photo', all: 'All', copy: 'Copy link', copied: 'Link copied',
      none: 'No matching questions. Try another word, or contact the committee.', results: '{n} questions', clear: 'Clear search',
      tabs: 'Question categories', more: 'See all questions', error: 'The FAQ could not be loaded. Reload this page.',
      arc: 'Jabar Open 2026 archive', arc_n: '{n} questions', arc_d: 'The championship is over and registration is closed. The answers below are kept for reference.' },
  };
  // Kategori Jabar Open 2026 tampil di arsip yang terlipat. Kategori baru dari konsol otomatis tampil di atas.
  const ARSIP = ['umum', 'pendaftaran', 'pembayaran', 'dokumen', 'musik', 'hari-h', 'juri'];
  // Butir yang digabung (2 Jan 2027): tautan lamanya membuka butir yang memuat jawabannya.
  const ALIAS = { 'batas-pendaftaran': 'penutupan-awal', 'massal-masa-berlaku': 'pendaftaran-massal', 'massal-ponsel': 'pendaftaran-massal',
    'massal-tempel-excel': 'pendaftaran-massal', 'kategori-tidak-muncul': 'kategori-usia', priangan: 'ritmik-level', 'klub-belum-ada': 'cara-daftar',
    'atlet-asing': 'siapa-boleh-ikut', 'batas-15-menit': 'cara-bayar', 'verifikasi-bayar': 'cara-bayar', 'pas-foto': 'dokumen-wajib', bpjs: 'dokumen-wajib',
    'ganti-musik': 'musik-format', 'aic-kapan': 'apa-itu-aic', 'registrasi-ulang': 'apa-itu-aic' };
  const TANDA = '<span class="faq-jo" aria-hidden="true"><svg viewBox="0 0 16 16"><path d="M8 1.6v12.8M2.5 4.8l11 6.4M13.5 4.8l-11 6.4" fill="none" stroke="currentColor" stroke-width="2.7" stroke-linecap="round"/></svg><img src="assets/img/brand/jabar-open.webp" alt="" width="360" height="246"></span>';
  const esc = (s) => String(s == null ? '' : s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
  const site = () => (C.siteUrl || (location.origin + location.pathname.replace(/[^/]*$/, ''))).replace(/\/?$/, '/');

  // teks jawaban → HTML aman: paragraf, daftar "- ", **tebal**, [teks](tautan)
  function inline(s) {
    let h = esc(s);
    h = h.replace(/\*\*(.+?)\*\*/g, '<strong>$1</strong>');
    h = h.replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (m, txt, url) => {
      const u = url.replace(/&amp;/g, '&');
      if (!/^(https?:\/\/|mailto:|[a-z0-9_-]+\.html(?:[?#][^\s]*)?$|#[a-z0-9-]+$)/i.test(u)) return txt;
      const ext = /^https?:/i.test(u);
      return `<a href="${esc(u)}"${ext ? ' target="_blank" rel="noopener"' : ''}>${txt}</a>`;
    });
    return h;
  }
  function render(text) {
    const blocks = String(text || '').replace(/\r/g, '').split(/\n\s*\n/);
    return blocks.map((b) => {
      const lines = b.split('\n').map((x) => x.trim()).filter(Boolean);
      if (!lines.length) return '';
      if (lines.every((x) => /^- /.test(x))) return '<ul>' + lines.map((x) => `<li>${inline(x.slice(2))}</li>`).join('') + '</ul>';
      const out = []; let list = [];
      const flush = () => { if (list.length) { out.push('<ul>' + list.map((x) => `<li>${inline(x)}</li>`).join('') + '</ul>'); list = []; } };
      let para = [];
      const flushP = () => { if (para.length) { out.push('<p>' + para.map(inline).join('<br>') + '</p>'); para = []; } };
      lines.forEach((x) => { if (/^- /.test(x)) { flushP(); list.push(x.slice(2)); } else { flush(); para.push(x); } });
      flushP(); flush();
      return out.join('');
    }).join('');
  }
  const norm = (s) => String(s || '').toLowerCase().normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/\*\*|\[|\]\([^)]*\)/g, ' ');

  let cache = null;
  async function load() {
    if (cache) return cache;
    cache = fetch(C.supabaseUrl + '/rest/v1/rpc/public_faq', {
      method: 'POST', headers: { apikey: C.supabaseKey, Authorization: 'Bearer ' + C.supabaseKey, 'Content-Type': 'application/json' }, body: '{}',
    }).then((r) => { if (!r.ok) throw new Error('HTTP ' + r.status); return r.json(); })
      .catch((e) => { cache = null; throw e; });
    return cache;
  }

  /* mount(el, { lang, mode: 'page' | 'landing', onReady(hasItems), onRender(el), arsipAkhir() → HTML di akhir arsip }) */
  function mount(el, opt) {
    opt = opt || {};
    const st = { lang: opt.lang === 'en' ? 'en' : 'id', q: '', tab: 'all', arc: false, data: null };
    const T = (k, v) => { let s = L[st.lang][k]; if (v) Object.keys(v).forEach((x) => { s = s.split('{' + x + '}').join(v[x]); }); return s; };
    const q = (it) => (st.lang === 'en' && it.q_en) || it.q_id;
    const a = (it) => (st.lang === 'en' && it.a_en) || it.a_id;
    const catName = (c) => (st.lang === 'en' && c.name_en) || c.name_id;
    const uid = 'faq' + Math.random().toString(36).slice(2, 7);
    const lama = (k) => ARSIP.includes(k);

    const butir = (it, was) => `<details class="faq-item" id="${esc(it.slug)}" data-slug="${esc(it.slug)}"${was.has(it.slug) ? ' open' : ''}>
            <summary><span class="faq-q">${esc(q(it))}</span><i class="faq-tog tog" aria-hidden="true"></i></summary>
            <div class="faq-a">${render(a(it))}
              <p class="faq-link"><button type="button" class="faq-copy" data-copy="${esc(it.slug)}">${esc(T('copy'))}</button></p></div>
          </details>`;
    const grup = (cats, list, was, tag, heads) => cats.map((c) => {
      const isi = list.filter((it) => it.category === c.key);
      return isi.length ? `<div class="faq-group">${heads ? `<${tag} class="faq-cat">${esc(catName(c))}</${tag}>` : ''}${isi.map((it) => butir(it, was)).join('')}</div>` : '';
    }).join('');
    const terbuka = () => new Set([...el.querySelectorAll('.faq-item[open]')].map((d) => d.dataset.slug));
    const pasang = (box) => {
      box.querySelectorAll('[data-copy]').forEach((b) => { b.onclick = () => copy(b); });
      if (opt.onRender) opt.onRender(box);
    };

    // daftar di dalam arsip, mengikuti kategori yang dipilih
    function drawArc(was) {
      const box = el.querySelector('.faq-arc-list'); if (!box) return;
      const cats = st.data.categories.filter((c) => lama(c.key) && (st.tab === 'all' || c.key === st.tab));
      box.innerHTML = grup(cats, st.data.items, was, 'h3', st.tab === 'all');
      el.querySelectorAll('.faq-tab').forEach((b) => b.setAttribute('aria-pressed', String(b.dataset.tab === st.tab)));
      pasang(box);
    }
    function draw(openSlug) {
      const D = st.data; if (!D) return;
      const was = terbuka();
      if (openSlug) was.add(openSlug);
      const words = norm(st.q.trim()).split(/\s+/).filter(Boolean);
      const hit = (it) => { const hay = norm(q(it) + ' ' + a(it) + ' ' + it.q_id + ' ' + it.a_id); return words.every((w) => hay.includes(w)); };
      const list = words.length ? D.items.filter(hit) : D.items;
      const baru = D.categories.filter((c) => !lama(c.key)), arsip = D.categories.filter((c) => lama(c.key));
      const nArc = list.filter((it) => lama(it.category)).length;
      const kepala = `<span class="faq-arc-t">${esc(T('arc'))}${TANDA}</span><span class="faq-arc-n">${esc(T('arc_n', { n: nArc }))}</span>`;
      const box = el.querySelector('.faq-list');
      // saat mencari, hasil dari arsip langsung terlihat tanpa perlu dibuka
      box.innerHTML = !list.length ? `<p class="faq-none">${esc(T('none'))}</p>` : grup(baru, list, was, 'h2', true)
        + (!nArc ? '' : words.length ? `<div class="faq-arc cari"><h2 class="faq-arc-h">${kepala}</h2>${grup(arsip, list, was, 'h3', true)}</div>`
          : `<details class="faq-arc"${st.arc ? ' open' : ''}><summary class="faq-arc-h">${kepala}<i class="faq-tog tog" aria-hidden="true"></i></summary>
            <div class="faq-arc-in"><p class="faq-arc-d">${esc(T('arc_d'))}</p>
              <div class="faq-tabs" role="group" aria-label="${esc(T('tabs'))}"><button type="button" class="faq-tab" data-tab="all">${esc(T('all'))}</button>${
                arsip.map((c) => `<button type="button" class="faq-tab" data-tab="${esc(c.key)}">${esc(catName(c))}</button>`).join('')}</div>
              <div class="faq-arc-list"></div>${opt.arsipAkhir ? opt.arsipAkhir() : ''}</div></details>`);
      el.querySelector('.faq-count').textContent = words.length ? T('results', { n: list.length }) : '';
      const arc = box.querySelector('details.faq-arc');
      if (arc) {
        arc.addEventListener('toggle', () => { if (arc.isConnected) st.arc = arc.open; });
        arc.querySelectorAll('.faq-tab').forEach((b) => b.addEventListener('click', () => {
          st.tab = b.dataset.tab; drawArc(terbuka());
          if (window.GIGerak) window.GIGerak.muncul(el.querySelector('.faq-arc-list'));
        }));
        drawArc(was);
      }
      pasang(box);
    }
    function frame() {
      el.innerHTML = `<div class="faq-tools">
          <label class="faq-search"><span class="faq-sr">${esc(T('search'))}</span>
            <svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="11" cy="11" r="7"/><path d="M20 20l-4-4"/></svg>
            <input type="search" id="${uid}-q" placeholder="${esc(T('search_ph'))}" autocomplete="off" value="${esc(st.q)}"></label>
          <p class="faq-count" aria-live="polite"></p>
        </div>
        <div class="faq-list"></div>`;
      const inp = el.querySelector('input');
      let tmr = null;
      inp.addEventListener('input', () => { clearTimeout(tmr); tmr = setTimeout(() => { st.q = inp.value; draw(); }, 120); });
      draw();
    }
    async function copy(b) {
      const url = site() + 'faq.html#' + b.dataset.copy;
      let ok = false;
      try { await navigator.clipboard.writeText(url); ok = true; } catch (e) {
        const t = document.createElement('textarea'); t.value = url; t.style.position = 'fixed'; t.style.opacity = '0';
        document.body.appendChild(t); t.select(); try { ok = document.execCommand('copy'); } catch (x) {} t.remove();
      }
      const old = b.textContent; b.textContent = ok ? T('copied') : url; b.classList.toggle('done', ok);
      setTimeout(() => { b.textContent = old; b.classList.remove('done'); }, 2200);
    }
    function openHash() {
      const h = decodeURIComponent((location.hash || '').slice(1));
      const cari = (x) => x && st.data && st.data.items.find((i) => i.slug === x);
      const it = cari(h) || (Object.prototype.hasOwnProperty.call(ALIAS, h) && cari(ALIAS[h]));
      if (!it) return false;
      st.q = '';
      if (lama(it.category)) { st.arc = true; if (st.tab !== it.category) st.tab = 'all'; }
      const inp = el.querySelector('input'); if (inp) inp.value = '';
      draw(it.slug);
      const d = document.getElementById(it.slug);
      if (d) { d.open = true; setTimeout(() => d.scrollIntoView({ block: 'start' }), 30); }
      return true;
    }

    load().then((D) => {
      st.data = { categories: D.categories || [], items: D.items || [] };
      const has = st.data.items.length > 0;
      if (opt.onReady) opt.onReady(has);
      if (!has) { el.innerHTML = ''; return; }
      frame();
      if (opt.mode === 'page') { openHash(); window.addEventListener('hashchange', openHash); }
    }).catch(() => {
      if (opt.onReady) opt.onReady(opt.mode === 'page' ? null : false);
      if (opt.mode === 'page') el.innerHTML = `<p class="faq-none">${esc(T('error'))}</p>`;
    });

    return {
      setLang(l) {
        st.lang = l === 'en' ? 'en' : 'id';
        if (st.data && st.data.items.length) { const buka = terbuka(); frame(); buka.forEach((x) => { const d = el.querySelector(`[data-slug="${x}"]`); if (d) d.open = true; }); }
      },
    };
  }

  // jumlah butir terbit, disimpan per sesi peramban (untuk tautan menu)
  async function count() {
    try { const v = sessionStorage.getItem('jo26-faq'); if (v !== null) return Number(v); } catch (e) {}
    const r = await fetch(C.supabaseUrl + '/rest/v1/rpc/public_faq_count', {
      method: 'POST', headers: { apikey: C.supabaseKey, Authorization: 'Bearer ' + C.supabaseKey, 'Content-Type': 'application/json' }, body: '{}',
    });
    const n = r.ok ? Number(await r.json()) || 0 : 0;
    try { sessionStorage.setItem('jo26-faq', String(n)); } catch (e) {}
    return n;
  }

  window.JOFaq = { mount, render, count };
})();
