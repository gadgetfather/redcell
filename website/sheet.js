/* Small spreadsheet engine behind the live preview on the Redcell website.
   It is separate from the Redcell app, which is written in Blood. */
(function (root, make) {
  if (typeof module === 'object' && module.exports) module.exports = make();
  else root.RedcellSheet = make();
})(typeof self !== 'undefined' ? self : this, function () {
  'use strict';

  class SheetError extends Error {
    constructor(code) { super(code); this.code = code; }
  }
  const fail = code => { throw new SheetError(code); };

  const colName = n => {
    let s = '';
    for (n += 1; n > 0; n = Math.floor((n - 1) / 26)) s = String.fromCharCode(65 + (n - 1) % 26) + s;
    return s;
  };
  const parseRef = ref => {
    const m = /^\$?([A-Z]+)\$?([1-9]\d*)$/i.exec(ref);
    if (!m) return null;
    let col = 0;
    for (const ch of m[1].toUpperCase()) col = col * 26 + ch.charCodeAt(0) - 64;
    return { col: col - 1, row: Number(m[2]) - 1 };
  };
  const refName = (col, row) => colName(col) + (row + 1);

  const TOKEN = /\s*(?:(\d+\.?\d*(?:e[+-]?\d+)?|\.\d+(?:e[+-]?\d+)?)|"((?:[^"]|"")*)"|(\$?[A-Z]+\$?[1-9]\d*(?![A-Z0-9_(]))|([A-Z_][A-Z0-9_.]*)|(<=|>=|<>|[-+*\/^&=<>(),:%]))/iy;

  function tokenize(src) {
    const out = [];
    TOKEN.lastIndex = 0;
    while (TOKEN.lastIndex < src.length) {
      if (!src.slice(TOKEN.lastIndex).trim()) break;
      const m = TOKEN.exec(src);
      if (!m) fail('#ERROR!');
      if (m[1] !== undefined) out.push({ t: 'num', v: Number(m[1]) });
      else if (m[2] !== undefined) out.push({ t: 'str', v: m[2].replace(/""/g, '"') });
      else if (m[3] !== undefined) out.push({ t: 'ref', v: m[3].replace(/\$/g, '').toUpperCase() });
      else if (m[4] !== undefined) out.push({ t: 'name', v: m[4].toUpperCase() });
      else out.push({ t: 'op', v: m[5] });
    }
    return out;
  }

  // Lowest precedence first. Unary minus binds tighter than ^, as in other spreadsheets.
  const LEVELS = [['=', '<>', '<', '>', '<=', '>='], ['&'], ['+', '-'], ['*', '/'], ['^']];

  function parse(src) {
    const toks = tokenize(src);
    let i = 0;
    const isOp = v => i < toks.length && toks[i].t === 'op' && toks[i].v === v;
    const need = v => { if (!isOp(v)) fail('#ERROR!'); i++; };

    function binary(level) {
      if (level === LEVELS.length) return unary();
      let left = binary(level + 1);
      while (i < toks.length && toks[i].t === 'op' && LEVELS[level].includes(toks[i].v)) {
        const op = toks[i++].v;
        left = { k: 'bin', op, a: left, b: binary(level + 1) };
      }
      return left;
    }
    function unary() {
      if (isOp('-')) { i++; return { k: 'neg', a: unary() }; }
      if (isOp('+')) { i++; return unary(); }
      let node = primary();
      while (isOp('%')) { i++; node = { k: 'pct', a: node }; }
      return node;
    }
    function primary() {
      const t = toks[i++];
      if (!t) fail('#ERROR!');
      if (t.t === 'num' || t.t === 'str') return { k: 'lit', v: t.v };
      if (t.t === 'ref') {
        if (!isOp(':')) return { k: 'ref', v: t.v };
        i++;
        const end = toks[i++];
        if (!end || end.t !== 'ref') fail('#ERROR!');
        return { k: 'range', a: t.v, b: end.v };
      }
      if (t.t === 'name') {
        if (!isOp('(')) {
          if (t.v === 'TRUE' || t.v === 'FALSE') return { k: 'lit', v: t.v === 'TRUE' };
          fail('#NAME?');
        }
        i++;
        const args = [];
        if (!isOp(')')) {
          args.push(binary(0));
          while (isOp(',')) { i++; args.push(binary(0)); }
        }
        need(')');
        return { k: 'call', name: t.v, args };
      }
      if (t.v === '(') { const node = binary(0); need(')'); return node; }
      return fail('#ERROR!');
    }

    const tree = binary(0);
    if (i < toks.length) fail('#ERROR!');
    return tree;
  }

  function rangeRefs(a, b) {
    const p = parseRef(a), q = parseRef(b), out = [];
    for (let r = Math.min(p.row, q.row); r <= Math.max(p.row, q.row); r++)
      for (let c = Math.min(p.col, q.col); c <= Math.max(p.col, q.col); c++) out.push(refName(c, r));
    return out;
  }

  const toNum = v => {
    if (v === '' || v === null) return 0;
    if (typeof v === 'boolean') return v ? 1 : 0;
    if (typeof v === 'number') return v;
    const n = Number(v);
    return v.trim() === '' || Number.isNaN(n) ? fail('#VALUE!') : n;
  };
  const toText = v => typeof v === 'boolean' ? (v ? 'TRUE' : 'FALSE') : String(v);
  const truthy = v => typeof v === 'string' && v !== '' ? fail('#VALUE!') : Boolean(v);
  const total = ns => ns.reduce((s, n) => s + n, 0);

  // Each receives the numbers found in its arguments; text and blanks in ranges are skipped.
  const NUMERIC = {
    SUM: total,
    AVERAGE: ns => ns.length ? total(ns) / ns.length : fail('#DIV/0!'),
    MIN: ns => ns.length ? ns.reduce((a, b) => Math.min(a, b)) : 0,
    MAX: ns => ns.length ? ns.reduce((a, b) => Math.max(a, b)) : 0,
    COUNT: ns => ns.length
  };

  function compare(a, b) {
    if (a === '' && typeof b === 'number') a = 0;
    if (b === '' && typeof a === 'number') b = 0;
    if (typeof a === 'string' && typeof b === 'string') { a = a.toLowerCase(); b = b.toLowerCase(); }
    else if (typeof a !== typeof b) {
      const rank = { number: 0, string: 1, boolean: 2 };
      return rank[typeof a] - rank[typeof b];
    }
    return a < b ? -1 : a > b ? 1 : 0;
  }

  class Sheet {
    constructor(cells) { this.raw = new Map(); this.trees = new Map(); this.cache = new Map(); if (cells) this.load(cells); }

    load(cells) {
      this.raw.clear(); this.trees.clear(); this.cache.clear();
      for (const ref of Object.keys(cells)) this.set(ref, cells[ref]);
    }
    get(ref) { return this.raw.get(ref) || ''; }
    set(ref, text) {
      text = String(text);
      if (text === '') this.raw.delete(ref); else this.raw.set(ref, text);
      this.trees.delete(ref);
      if (text.length > 1 && text[0] === '=') {
        try { this.trees.set(ref, { tree: parse(text.slice(1)) }); }
        catch (e) { this.trees.set(ref, { error: e instanceof SheetError ? e.code : '#ERROR!' }); }
      }
      this.cache.clear();
    }

    /* Returns a number, string or boolean, or { error } */
    value(ref) {
      try { return this._value(ref, new Set()); }
      catch (e) { if (e instanceof SheetError) return { error: e.code }; throw e; }
    }
    _value(ref, path) {
      if (this.cache.has(ref)) {
        const hit = this.cache.get(ref);
        return hit instanceof SheetError ? fail(hit.code) : hit;
      }
      if (path.has(ref)) fail('#CYCLE!');
      const text = this.get(ref), formula = this.trees.get(ref);
      let v;
      if (!formula) v = text.trim() !== '' && Number.isFinite(Number(text)) ? Number(text) : text;
      else {
        path.add(ref);
        try {
          if (formula.error) fail(formula.error);
          v = this._eval(formula.tree, path);
          if (typeof v === 'number' && !Number.isFinite(v)) fail('#NUM!');
        } catch (e) {
          if (e instanceof SheetError) this.cache.set(ref, e);
          throw e;
        } finally { path.delete(ref); }
      }
      this.cache.set(ref, v);
      return v;
    }
    _eval(n, path) {
      switch (n.k) {
        case 'lit': return n.v;
        case 'ref': return this._value(n.v, path);
        case 'neg': return -toNum(this._eval(n.a, path));
        case 'pct': return toNum(this._eval(n.a, path)) / 100;
        case 'call': return this._call(n, path);
        case 'range': return fail('#VALUE!');
      }
      const a = this._eval(n.a, path), b = this._eval(n.b, path);
      switch (n.op) {
        case '+': return toNum(a) + toNum(b);
        case '-': return toNum(a) - toNum(b);
        case '*': return toNum(a) * toNum(b);
        case '/': return toNum(b) === 0 ? fail('#DIV/0!') : toNum(a) / toNum(b);
        case '^': return toNum(a) ** toNum(b);
        case '&': return toText(a) + toText(b);
        case '=': return compare(a, b) === 0;
        case '<>': return compare(a, b) !== 0;
        case '<': return compare(a, b) < 0;
        case '>': return compare(a, b) > 0;
        case '<=': return compare(a, b) <= 0;
        default: return compare(a, b) >= 0;
      }
    }
    _call({ name, args }, path) {
      if (name === 'IF') {
        if (args.length < 2 || args.length > 3) fail('#ERROR!');
        if (truthy(this._eval(args[0], path))) return this._eval(args[1], path);
        return args[2] ? this._eval(args[2], path) : false;
      }
      if (name === 'ROUND') {
        if (args.length < 1 || args.length > 2) fail('#ERROR!');
        const x = toNum(this._eval(args[0], path));
        const f = 10 ** (args[1] ? Math.trunc(toNum(this._eval(args[1], path))) : 0);
        return Math.sign(x) * Math.round(Math.abs(x) * f * (1 + Number.EPSILON)) / f;
      }
      if (name === 'ABS') {
        if (args.length !== 1) fail('#ERROR!');
        return Math.abs(toNum(this._eval(args[0], path)));
      }
      if (!Object.prototype.hasOwnProperty.call(NUMERIC, name)) fail('#NAME?');
      const nums = [];
      for (const a of args) {
        const refs = a.k === 'range' ? rangeRefs(a.a, a.b) : a.k === 'ref' ? [a.v] : null;
        if (refs) for (const r of refs) { const v = this._value(r, path); if (typeof v === 'number') nums.push(v); }
        else nums.push(toNum(this._eval(a, path)));
      }
      return NUMERIC[name](nums);
    }

    /* Cells a formula reads directly */
    reads(ref) {
      const f = this.trees.get(ref), out = new Set();
      const walk = n => {
        if (!n) return;
        if (n.k === 'ref') out.add(n.v);
        else if (n.k === 'range') rangeRefs(n.a, n.b).forEach(r => out.add(r));
        else { walk(n.a); walk(n.b); (n.args || []).forEach(walk); }
      };
      if (f && f.tree) walk(f.tree);
      return out;
    }
    /* Every cell affected by a change to ref, mapped to its distance from it */
    dependents(ref) {
      const readers = new Map();
      for (const cell of this.trees.keys())
        for (const r of this.reads(cell)) { if (!readers.has(r)) readers.set(r, []); readers.get(r).push(cell); }
      const out = new Map();
      let front = [ref];
      for (let d = 1; front.length; d++) {
        const next = [];
        for (const r of front) for (const c of readers.get(r) || [])
          if (c !== ref && !out.has(c)) { out.set(c, d); next.push(c); }
        front = next;
      }
      return out;
    }

    toCSV() {
      let rows = 0, cols = 0;
      for (const ref of this.raw.keys()) {
        const p = parseRef(ref);
        rows = Math.max(rows, p.row + 1); cols = Math.max(cols, p.col + 1);
      }
      const lines = [];
      for (let r = 0; r < rows; r++) {
        const line = [];
        for (let c = 0; c < cols; c++) {
          const v = this.value(refName(c, r));
          const s = v && v.error ? v.error : toText(v);
          line.push(/[",\r\n]/.test(s) ? '"' + s.replace(/"/g, '""') + '"' : s);
        }
        lines.push(line.join(','));
      }
      return lines.join('\r\n');
    }
  }

  function parseCSV(text) {
    text = text.replace(/^\uFEFF/, '');
    const rows = [];
    let row = [], cell = '', quoted = false;
    for (let i = 0; i < text.length; i++) {
      const ch = text[i];
      if (quoted) {
        if (ch !== '"') cell += ch;
        else if (text[i + 1] === '"') { cell += '"'; i++; }
        else quoted = false;
      } else if (ch === '"' && cell === '') quoted = true;
      else if (ch === ',') { row.push(cell); cell = ''; }
      else if (ch === '\n' || ch === '\r') {
        if (ch === '\r' && text[i + 1] === '\n') i++;
        row.push(cell); rows.push(row); row = []; cell = '';
      } else cell += ch;
    }
    if (cell !== '' || row.length) { row.push(cell); rows.push(row); }
    return rows;
  }

  return { Sheet, parseCSV, parseRef, refName, colName };
});
