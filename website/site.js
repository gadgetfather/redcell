{
  const { Sheet, parseRef, refName, colName } = RedcellSheet;
  const $ = id => document.getElementById(id);
  const grid = $('grid'), formula = $('formula');

  // The sheet shown in the picture of the app above it.
  const SAMPLE = [
    ['Blood drive', 'Goal', 'Units', 'Share', 'Status'],
    ['Library', 40, 44],
    ['Town hall', 60, 57],
    ['High school', 75, 76],
    ['Fire station', 35, 30],
    [],
    ['Total', '=SUM(B2:B5)', '=SUM(C2:C5)']
  ];
  const cells = {}, looks = {};
  SAMPLE.forEach((row, r) => row.forEach((v, c) => { cells[refName(c, r)] = String(v); }));
  for (const r of [2, 3, 4, 5, 7]) {
    cells['D' + r] = r === 7 ? '=SUM(D2:D5)' : `=C${r}/C7`;
    cells['E' + r] = `=IF(C${r}>=B${r},"Met","Short")`;
    looks['D' + r] = { pct: true };
    looks['E' + r] = { right: true };
  }
  for (const c of 'ABCDE') for (const r of [1, 7]) looks[c + r] = { ...looks[c + r], bold: true, right: c !== 'A' };

  const sheet = new Sheet(cells);
  let at = { col: 2, row: 2 }, anchor = { ...at }, editor = null, dragging = false;
  let past = [], future = [];
  const cols = 5, rows = 7, tds = {};

  const here = () => refName(at.col, at.row);
  const box = () => ({ c0: Math.min(at.col, anchor.col), c1: Math.max(at.col, anchor.col), r0: Math.min(at.row, anchor.row), r1: Math.max(at.row, anchor.row) });
  const picked = () => {
    const b = box(), out = [];
    for (let r = b.r0; r <= b.r1; r++) for (let c = b.c0; c <= b.c1; c++) out.push(refName(c, r));
    return out;
  };
  const show = (v, f = {}) => {
    if (v && v.error) return v.error;
    if (typeof v === 'boolean') return v ? 'TRUE' : 'FALSE';
    if (typeof v !== 'number') return v;
    return f.pct ? (v * 100).toLocaleString('en-US', { maximumFractionDigits: 0 }) + '%'
      : v.toLocaleString('en-US', { maximumFractionDigits: 4 });
  };

  function build() {
    const head = document.createElement('tr');
    head.append(document.createElement('th'));
    for (let c = 0; c < cols; c++) { const th = document.createElement('th'); th.scope = 'col'; th.textContent = colName(c); head.append(th); }
    const body = [head];
    for (let r = 0; r < rows; r++) {
      const tr = document.createElement('tr'), th = document.createElement('th');
      th.scope = 'row'; th.textContent = r + 1; tr.append(th);
      for (let c = 0; c < cols; c++) {
        const td = document.createElement('td');
        td.dataset.ref = refName(c, r); td.tabIndex = -1; td.setAttribute('role', 'gridcell');
        tds[td.dataset.ref] = td; tr.append(td);
      }
      body.push(tr);
    }
    grid.replaceChildren(...body);
  }

  function draw() {
    const b = box();
    for (const ref in tds) {
      const td = tds[ref], v = sheet.value(ref), f = looks[ref] || {}, p = parseRef(ref);
      const current = ref === here();
      if (!(editor && td.contains(editor))) td.textContent = show(v, f);
      const inside = p.col >= b.c0 && p.col <= b.c1 && p.row >= b.r0 && p.row <= b.r1;
      for (const [name, on] of [['n', typeof v === 'number'], ['err', v && v.error], ['r', f.right], ['b', f.bold], ['at', current], ['in', inside && !current]]) td.classList.toggle(name, Boolean(on));
      td.tabIndex = current ? 0 : -1;
      td.setAttribute('aria-selected', inside);
    }
    [...grid.rows[0].cells].forEach((th, i) => th.classList.toggle('on', i > b.c0 && i <= b.c1 + 1));
    [...grid.rows].forEach((tr, i) => tr.cells[0].classList.toggle('on', i > b.r0 && i <= b.r1 + 1));
    $('ref').textContent = here();
    $('try').textContent = sheet.get('C3') === '82' ? 'Set Town hall back to 57' : 'Set Town hall to 82';
    if (document.activeElement !== formula) formula.value = sheet.get(here());
    const nums = picked().map(r => sheet.value(r)).filter(v => typeof v === 'number');
    const sum = nums.reduce((a, n) => a + n, 0);
    $('sum').textContent = nums.length > 1 ? `Sum ${show(sum)}` : '';
  }

  const state = () => Object.fromEntries(sheet.raw);
  const remember = () => { past.push(state()); if (past.length > 100) past.shift(); future = []; };
  function step(from, to) { if (from.length) { to.push(state()); sheet.load(from.pop()); draw(); $('hint').textContent = from === past ? 'Undone.' : 'Redone.'; } }

  function commit(ref, text) {
    if (text === sheet.get(ref)) return;
    remember();
    sheet.set(ref, text);
    draw();
    const hit = sheet.dependents(ref);
    for (const [cell, depth] of hit) if (tds[cell]) {
      const td = tds[cell];
      td.classList.remove('flow'); void td.offsetWidth;
      td.style.animationDelay = (depth - 1) * 180 + 'ms';
      td.classList.add('flow');
    }
    $('hint').textContent = hit.size ? `${ref} changed. ${hit.size} dependent ${hit.size === 1 ? 'cell' : 'cells'} recalculated.` : `${ref} changed. Nothing depends on it.`;
  }

  function select(col, row, extend, focus = true) {
    at = { col: Math.max(0, Math.min(cols - 1, col)), row: Math.max(0, Math.min(rows - 1, row)) };
    if (!extend) anchor = { ...at };
    if (focus) tds[here()].focus({ preventScroll: false });
    draw();
  }

  function edit(text) {
    if (editor) return;
    const ref = here(), td = tds[ref], input = document.createElement('input');
    input.value = text === undefined ? sheet.get(ref) : text;
    input.setAttribute('aria-label', 'Edit ' + ref);
    input.autocomplete = 'off'; input.spellcheck = false;
    editor = input;
    td.append(input);
    input.focus();
    const close = (save, dc = 0, dr = 0, focus = true) => {
      if (editor !== input) return;
      editor = null;
      input.remove();
      if (save) commit(ref, input.value);
      if (focus) select(at.col + dc, at.row + dr); else draw();
    };
    input.addEventListener('input', () => { formula.value = input.value; });
    input.addEventListener('blur', () => close(true, 0, 0, false));
    input.addEventListener('keydown', e => {
      e.stopPropagation();
      if (e.isComposing) return;
      if (e.key === 'Enter') { e.preventDefault(); close(true, 0, e.shiftKey ? -1 : 1); }
      else if (e.key === 'Tab') { e.preventDefault(); close(true, e.shiftKey ? -1 : 1); }
      else if (e.key === 'Escape') close(false);
    });
  }

  grid.addEventListener('pointerdown', e => {
    const td = e.target.closest('td');
    if (!td || e.target === editor) return;
    if (e.pointerType === 'mouse') {
      if (e.button) return;
      e.preventDefault();
      dragging = true;
      const p = parseRef(td.dataset.ref);
      select(p.col, p.row, e.shiftKey);
    }
  });
  grid.addEventListener('pointerover', e => {
    const td = dragging && e.target.closest('td');
    if (td) { const p = parseRef(td.dataset.ref); select(p.col, p.row, true, false); }
  });
  addEventListener('pointerup', () => { dragging = false; });
  grid.addEventListener('click', e => {
    const td = e.target.closest('td');
    if (!td || e.target === editor || e.pointerType === 'mouse') return;
    // One tap edits, because a phone shows its keyboard only for a text field.
    const p = parseRef(td.dataset.ref);
    select(p.col, p.row, false, false);
    edit();
  });
  grid.addEventListener('dblclick', e => { if (e.target.closest('td')) edit(); });

  const MOVES = { ArrowUp: [0, -1], ArrowDown: [0, 1], ArrowLeft: [-1, 0], ArrowRight: [1, 0] };
  grid.addEventListener('keydown', e => {
    if (editor) return;
    const mod = e.metaKey || e.ctrlKey, key = e.key.toLowerCase();
    if (mod) {
      if (key === 'z') { e.preventDefault(); e.shiftKey ? step(future, past) : step(past, future); }
    } else if (MOVES[e.key]) {
      e.preventDefault();
      select(at.col + MOVES[e.key][0], at.row + MOVES[e.key][1], e.shiftKey);
    } else if (e.key === 'Enter' || e.key === 'F2') { e.preventDefault(); edit(); }
    else if (e.key === 'Backspace' || e.key === 'Delete') {
      e.preventDefault();
      const full = picked().filter(r => sheet.get(r));
      if (full.length === 1) commit(full[0], '');
      else if (full.length) { remember(); full.forEach(r => sheet.set(r, '')); draw(); }
    } else if (e.key.length === 1 && !e.altKey) { e.preventDefault(); edit(e.key); }
  });

  formula.addEventListener('input', () => { if (!editor) tds[here()].textContent = formula.value; });
  formula.addEventListener('keydown', e => {
    if (e.isComposing) return;
    if (e.key === 'Enter') { e.preventDefault(); commit(here(), formula.value); select(at.col, at.row); }
    else if (e.key === 'Escape') { formula.value = sheet.get(here()); select(at.col, at.row); }
  });
  // Selecting another cell moves `at` before focus leaves, so remember which cell is being edited.
  let target = here();
  formula.addEventListener('focus', () => { target = here(); });
  formula.addEventListener('blur', () => { commit(target, formula.value); draw(); });

  $('try').onclick = () => {
    select(2, 2, false, false);
    commit('C3', sheet.get('C3') === '82' ? '57' : '82');
    $('hint').textContent += ` Total: ${show(sheet.value('E7')).toLowerCase()}.`;
  };
  $('reset').onclick = () => { remember(); sheet.load(cells); select(2, 2, false, false); $('hint').textContent = 'Back to the start.'; };

  if (matchMedia('(pointer: coarse)').matches) $('hint').textContent = 'Tap any cell to change it.';
  build(); draw();
}
