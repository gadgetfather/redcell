// Run with: node --test website/*.test.js
const test = require('node:test');
const assert = require('node:assert/strict');
const { Sheet, parseCSV, parseRef, refName, colName } = require('./sheet.js');

const calc = (formula, cells = {}) => new Sheet({ ...cells, Z99: formula }).value('Z99');

test('column names and references round trip', () => {
  assert.equal(colName(0), 'A'); assert.equal(colName(25), 'Z');
  assert.equal(colName(26), 'AA'); assert.equal(colName(702), 'AAA');
  for (const i of [0, 25, 26, 51, 52, 701, 702]) assert.deepEqual(parseRef(refName(i, 4)), { col: i, row: 4 });
  assert.equal(parseRef('A0'), null);
});
test('arithmetic follows precedence', () => {
  assert.equal(calc('=2+3*4'), 14); assert.equal(calc('=(2+3)*4'), 20);
  assert.equal(calc('=10-3-2'), 5); assert.equal(calc('=-2^2'), 4);
  assert.equal(calc('=2*-3'), -6); assert.equal(calc('=50%'), 0.5);
  assert.equal(calc('=1.5e2+.5'), 150.5);
});
test('functions skip text and blanks in ranges', () => {
  const cells = { A1: 'Units', A2: '4', A3: '', A4: '8' };
  assert.equal(calc('=SUM(A1:A4)', cells), 12); assert.equal(calc('=AVERAGE(A1:A4)', cells), 6);
  assert.equal(calc('=MIN(A1:A4)', cells), 4); assert.equal(calc('=MAX(A4:A1)', cells), 8);
  assert.equal(calc('=COUNT(A1:A4)', cells), 2); assert.equal(calc('=sum(a2, $A$4, 1)', cells), 13);
});
test('IF, ROUND, ABS, text and comparison', () => {
  assert.equal(calc('=IF(A1>=1,"Met","Short")', { A1: '1' }), 'Met');
  assert.equal(calc('=IF(1>2,1/0,"ok")'), 'ok');
  assert.equal(calc('=ROUND(1.005,2)'), 1.01); assert.equal(calc('=ROUND(-2.5)'), -3);
  assert.equal(calc('=ABS(-3)'), 3); assert.equal(calc('="a""b"&1'), 'a"b1');
  assert.equal(calc('="RED"="red"'), true); assert.equal(calc('=1<>2'), true);
});
test('errors are reported and spread to dependents', () => {
  assert.deepEqual(calc('=1/0'), { error: '#DIV/0!' });
  assert.deepEqual(calc('=NOPE(1)'), { error: '#NAME?' });
  assert.deepEqual(calc('=constructor(1)'), { error: '#NAME?' });
  assert.deepEqual(calc('=1+'), { error: '#ERROR!' });
  assert.deepEqual(calc('="x"+1'), { error: '#VALUE!' });
  assert.deepEqual(calc('=A1+1', { A1: '=1/0' }), { error: '#DIV/0!' });
});
test('cycles end in an error and recover when broken', () => {
  const s = new Sheet({ A1: '=B1', B1: '=A1', C1: '=C1' });
  for (const r of ['A1', 'B1', 'C1']) assert.deepEqual(s.value(r), { error: '#CYCLE!' });
  s.set('B1', '5');
  assert.equal(s.value('A1'), 5);
});
test('edits recalculate and dependents carry their distance', () => {
  const s = new Sheet({ A1: '1', B1: '=A1*2', C1: '=SUM(A1:B1)', D1: '=C1+1', E1: '9' });
  assert.equal(s.value('D1'), 4);
  s.set('A1', '10');
  assert.equal(s.value('D1'), 31);
  assert.deepEqual([...s.dependents('A1')], [['B1', 1], ['C1', 1], ['D1', 2]]);
});
test('CSV parsing and writing', () => {
  assert.deepEqual(parseCSV('\uFEFFa,"b, ""c""",\r\n1,"two\nlines",3\n'), [['a', 'b, "c"', ''], ['1', 'two\nlines', '3']]);
  assert.deepEqual(parseCSV(''), []);
  assert.deepEqual(parseCSV(new Sheet({ A1: 'x, "y"', B2: '=1+1' }).toCSV()), [['x, "y"', ''], ['', '2']]);
});
