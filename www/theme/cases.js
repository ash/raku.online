// cases.js — the filter above a page of cases (/spec/cases/<area>/).
// A page lists a few hundred rules grouped by test; the box narrows them to the
// ones that mention every word typed, and the checkbox to the tests Rakudo does
// not pass. A test with no rule left is hidden with its heading.
(function () {
  'use strict';

  var q = document.getElementById('case-q');
  var open = document.getElementById('case-open');
  var count = document.getElementById('case-n');
  if (!q) return;

  var groups = [];
  document.querySelectorAll('section.case').forEach(function (sec) {
    var name = sec.id.toLowerCase();
    var rules = [];
    sec.querySelectorAll('.case-rules > li').forEach(function (li) {
      rules.push({ el: li, text: (li.textContent + ' ' + name).toLowerCase() });
    });
    var v = sec.getAttribute('data-rakudo');
    groups.push({ el: sec, rules: rules, passes: v === 'pass' || v === 'family' });
  });
  var total = 0;
  groups.forEach(function (g) { total += g.rules.length; });

  function apply() {
    var words = q.value.toLowerCase().split(/\s+/).filter(function (w) { return w.length; });
    var onlyOpen = open && open.checked;
    var shown = 0;
    groups.forEach(function (g) {
      var any = 0;
      g.rules.forEach(function (r) {
        var ok = !(onlyOpen && g.passes);
        for (var i = 0; ok && i < words.length; i++) ok = r.text.indexOf(words[i]) >= 0;
        r.el.hidden = !ok;
        if (ok) any++;
      });
      g.el.hidden = any === 0;
      shown += any;
    });
    if (count) count.textContent = (words.length || onlyOpen) ? shown + ' of ' + total : '';
  }

  q.addEventListener('input', apply);
  if (open) open.addEventListener('change', apply);

  // A link to one rule or test must show it, whatever the filter holds: the
  // browser restores form fields on back/forward, and a link followed within
  // the page ("More from this test", a search result) arrives with the filter
  // still on. If the target is filtered out, the filter gives way.
  function reveal() {
    var id = decodeURIComponent(location.hash.slice(1));
    var el = id && document.getElementById(id);
    if (!el || !(el.hidden || el.closest('[hidden]'))) return;
    q.value = '';
    if (open) open.checked = false;
    apply();
    el.scrollIntoView();
  }

  apply();
  reveal();
  window.addEventListener('hashchange', reveal);
})();
