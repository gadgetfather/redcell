{
  const { Sheet, parseCSV, parseRef, refName, colName } = RedcellSheet;
  const small = matchMedia('(max-width:700px)').matches;
  const COLS = small ? 6 : 7, ROWS = small ? 7 : 9;
  const $ = id => document.getElementById(id);
  const grid = $('grid'), formula = $('formula');

  const SAMPLE = [
    ['Site', 'Donors', 'Units', 'Goal', 'Goal %', 'Status'],
    ['Library', 48, 44, 40],
    ['Town hall', 61, 57, 60],
    ['High school', 83, 76, 70],
    ['Fire station', 35, 33, 45],
    ['Total', '=SUM(B2:B5)', '=SUM(C2:C5)', '=SUM(D2:D5)']
  ];
  const cells = {}, looks = {};
  SAMPLE.forEach((row, r) => row.forEach((v, c) => { cells[refName(c, r)] = String(v); }));
  for (let r = 2; r <= 6; r++) {
    cells['E' + r] = `=C${r}/D${r}`;
    cells['F' + r] = `=IF(C${r}>=D${r},"Met","Short")`;
    looks['E' + r] = { pct: true };
  }
  for (const c of 'ABCDEF') {
    looks[c + 1] = { bold: true, right: 'BCDE'.includes(c) };
    looks[c + 6] = { ...looks[c + 6], bold: true, fill: true };
  }

  const sheet = new Sheet(cells);
  let format = looks, at = { col: 2, row: 3 }, anchor = { ...at }, editor = null, dragging = false;
  let past = [], future = [], cols = COLS, rows = ROWS, tds = {};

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
    return f.pct ? (v * 100).toLocaleString('en-US', { maximumFractionDigits: 1 }) + '%'
      : v.toLocaleString('en-US', { maximumFractionDigits: 4 });
  };

  function build() {
    const head = document.createElement('tr');
    head.append(document.createElement('th'));
    for (let c = 0; c < cols; c++) { const th = document.createElement('th'); th.scope = 'col'; th.textContent = colName(c); head.append(th); }
    tds = {};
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
    grid.style.minWidth = cols > COLS ? cols * 105 + 'px' : '';
  }

  function draw() {
    const b = box();
    for (const ref in tds) {
      const td = tds[ref], v = sheet.value(ref), f = format[ref] || {}, p = parseRef(ref);
      const current = ref === here();
      if (!(editor && td.contains(editor))) td.textContent = show(v, f);
      const inside = p.col >= b.c0 && p.col <= b.c1 && p.row >= b.r0 && p.row <= b.r1;
      for (const [name, on] of [['n', typeof v === 'number'], ['err', v && v.error], ['r', f.right], ['st', v === 'Met' || v === 'Short'], ['met', v === 'Met'], ['b', f.bold], ['f', f.fill], ['at', current], ['in', inside && !current]]) td.classList.toggle(name, Boolean(on));
      td.tabIndex = current ? 0 : -1;
      td.setAttribute('aria-selected', inside);
    }
    [...grid.rows[0].cells].forEach((th, i) => th.classList.toggle('on', i > b.c0 && i <= b.c1 + 1));
    [...grid.rows].forEach((tr, i) => tr.cells[0].classList.toggle('on', i > b.r0 && i <= b.r1 + 1));
    $('ref').textContent = here();
    if (document.activeElement !== formula) formula.value = sheet.get(here());
    const f = format[here()] || {};
    $('bold').setAttribute('aria-pressed', Boolean(f.bold));
    $('pct').setAttribute('aria-pressed', Boolean(f.pct));
    $('fill').setAttribute('aria-pressed', Boolean(f.fill));
    $('undo').disabled = !past.length; $('redo').disabled = !future.length;
    const nums = picked().map(r => sheet.value(r)).filter(v => typeof v === 'number');
    const sum = nums.reduce((a, n) => a + n, 0);
    $('sum').textContent = nums.length > 1 ? `Sum ${show(sum)}, average ${show(sum / nums.length)}` : '';
  }

  const state = () => ({ cells: Object.fromEntries(sheet.raw), format: JSON.parse(JSON.stringify(format)), cols, rows });
  const remember = () => { past.push(state()); if (past.length > 100) past.shift(); future = []; };
  function restore(s) {
    sheet.load(s.cells); format = s.format;
    if (s.cols !== cols || s.rows !== rows) {
      cols = s.cols; rows = s.rows; build();
      at = { col: Math.min(at.col, cols - 1), row: Math.min(at.row, rows - 1) }; anchor = { ...at };
    }
    draw();
  }
  function step(from, to) { if (from.length) { to.push(state()); restore(from.pop()); $('hint').textContent = from === past ? 'Undone.' : 'Redone.'; } }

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
    const p = parseRef(td.dataset.ref), again = td.dataset.ref === here() && document.activeElement === td;
    select(p.col, p.row);
    if (again) edit();
  });
  grid.addEventListener('dblclick', e => { if (e.target.closest('td')) edit(); });

  const MOVES = { ArrowUp: [0, -1], ArrowDown: [0, 1], ArrowLeft: [-1, 0], ArrowRight: [1, 0] };
  grid.addEventListener('keydown', e => {
    if (editor) return;
    const mod = e.metaKey || e.ctrlKey, key = e.key.toLowerCase();
    if (mod) {
      if (key === 'z') { e.preventDefault(); e.shiftKey ? step(future, past) : step(past, future); }
      else if (key === 'b') { e.preventDefault(); style('bold'); }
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

  function style(name) {
    const refs = picked(), on = !(format[here()] || {})[name];
    remember();
    for (const r of refs) format[r] = { ...format[r], [name]: on };
    draw();
  }
  $('bold').onclick = () => style('bold');
  $('pct').onclick = () => style('pct');
  $('fill').onclick = () => style('fill');
  $('undo').onclick = () => step(past, future);
  $('redo').onclick = () => step(future, past);
  $('try').onclick = () => setTimeout(() => {
    select(2, 3, false, false);
    tds.C4.focus({ preventScroll: true });
    const now = sheet.get('C4');
    if (sheet.get('A6') !== 'Total' || !['76', '82'].includes(now)) return;
    setTimeout(() => {
      commit('C4', now === '82' ? '76' : '82');
      $('hint').textContent += ` Total: ${show(sheet.value('F6'))}.`;
    }, 500);
  }, 0);
  $('open').onclick = () => $('file').click();
  $('copy').onclick = async () => {
    try { await navigator.clipboard.writeText(sheet.toCSV()); $('hint').textContent = 'CSV copied.'; }
    catch { $('hint').textContent = 'Your browser blocked copying.'; }
  };
  $('file').onchange = async e => {
    const file = e.target.files[0];
    e.target.value = '';
    if (!file) return;
    if (file.size > 1e6) { $('hint').textContent = 'This preview opens CSV files up to 1 MB.'; return; }
    const data = parseCSV(await file.text());
    if (!data.length) { $('hint').textContent = 'That file is empty.'; return; }
    remember();
    const wide = data.reduce((m, r) => Math.max(m, r.length), 0);
    cols = Math.max(COLS, Math.min(26, wide)); rows = Math.max(ROWS, Math.min(100, data.length));
    const next = {};
    data.slice(0, rows).forEach((r, y) => r.slice(0, cols).forEach((v, x) => { if (v) next[refName(x, y)] = v; }));
    sheet.load(next); format = {}; at = { col: 0, row: 0 }; anchor = { ...at };
    build(); draw();
    $('hint').textContent = data.length > rows || wide > cols ? `Opened the first ${rows} rows and ${cols} columns of ${file.name}.` : `Opened ${file.name}.`;
  };

  build(); draw();
}
