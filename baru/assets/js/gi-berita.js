/* Halaman berita: bahasa, foto redup yang berwarna saat diketuk, dan cadangan bila foto media asal tidak termuat. */
(function () {
  'use strict';
  var root = document.documentElement, tr = [].slice.call(document.querySelectorAll('[data-en]'));
  tr.forEach(function (el) { el.dataset.idn = el.textContent; });
  function bahasa(l) {
    root.lang = l; try { localStorage.setItem('jo26-lang', l); } catch (e) {}
    tr.forEach(function (el) { el.textContent = l === 'en' ? el.dataset.en : el.dataset.idn; });
    [].forEach.call(document.querySelectorAll('[data-lang]'), function (b) { b.setAttribute('aria-pressed', String(b.dataset.lang === l)); });
  }
  [].forEach.call(document.querySelectorAll('[data-lang]'), function (b) { b.addEventListener('click', function () { bahasa(b.dataset.lang); }); });
  var s = 'id'; try { s = localStorage.getItem('jo26-lang') || 'id'; } catch (e) {} if (s === 'en') bahasa('en');
  foto(document);
  function foto(r) {
    [].forEach.call(r.querySelectorAll('.bf'), function (f) {
      var im = f.querySelector('img'); if (!im) return;
      var rusak = function () { f.classList.add('rusak'); };
      if (im.complete && !im.naturalWidth) rusak(); else im.addEventListener('error', rusak);
      if (!f.closest('a')) f.addEventListener('click', function () { f.classList.toggle('warna'); });
    });
  }
})();
