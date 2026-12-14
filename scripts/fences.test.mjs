import { test } from 'node:test';
import assert from 'node:assert/strict';
import { fencesIn, tallySaid, dataFilesOf, withoutExpected } from './fences.mjs';

test('finds the three fences a file uses', () => {
  const { found, misspelled } = fencesIn('# t\n\n```circuit\nparts:\n```\n\n```breadboard\n```\n\n```text\n```\n');

  assert.deepEqual([...found].sort(), ['breadboard', 'circuit']);
  assert.deepEqual(misspelled, []);
});

test('flags names the command line tools would silently skip', () => {
  const { found, misspelled } = fencesIn('```Circuit\n```\n```yaml\n```\n```circuitikz\n```\n```breadbord\n```\n```scop\n```\n');

  assert.deepEqual([...found], []);
  assert.deepEqual(misspelled.map((fence) => fence.name), ['Circuit', 'breadbord', 'scop']);
  assert.deepEqual(misspelled.map((fence) => fence.line), [1, 7, 9]);
});

test('reads every fence form the command line tools read', () => {
  const text = [
    '```c++',
    'int main() {}',
    '```',
    '~~~circuit',
    'parts:',
    '~~~',
    '   ```breadboard title',
    '```',
    '````perfboard',
    '```',
    'still inside',
    '````',
  ].join('\n');

  assert.deepEqual([...fencesIn(text).found].sort(), ['breadboard', 'circuit', 'perfboard']);
});

test('does not close a fence with a shorter or different run', () => {
  const text = ['````text', '```', '```bread', '~~~~', '````'].join('\n');

  assert.deepEqual(fencesIn(text).misspelled, []);
});

test('finds the vna fence (the NanoVNA screen)', () => {
  const { found, misspelled } = fencesIn('```vna\nsweep: 1M-300M\n```\n');

  assert.deepEqual([...found], ['vna']);
  assert.deepEqual(misspelled, []);
});

test('flags a near miss of vna, but not short names of other languages', () => {
  // 3 字の vna に 2 字違いまでを許すと、ini や png まで書き間違いに見える。
  const text = ['```VNA', '```', '```vnaa', '```', '```ini', '```', '```png', '```', '```lua', '```', '```vue', '```'].join('\n');

  assert.deepEqual(fencesIn(text).misspelled.map((fence) => fence.name), ['VNA', 'vnaa']);
});

test('finds the scope fence (the oscilloscope screen) and flags a near miss', () => {
  const text = ['```scope', 'ch1: sine 1kHz 1V', '```', '```scop', '```'].join('\n');
  const { found, misspelled } = fencesIn(text);
  assert.deepEqual([...found], ['scope']);
  assert.deepEqual(misspelled.map((fence) => fence.name), ['scop']);
});

test('reads the short names bread and perf as breadboard and perfboard', () => {
  const text = ['```bread', '```', '```perf', '```'].join('\n');
  const { found, misspelled } = fencesIn(text);
  assert.deepEqual([...found].sort(), ['breadboard', 'perfboard']);
  assert.deepEqual(misspelled, []);
});

test('reads the copper fence and flags a near miss', () => {
  const { found, misspelled } = fencesIn('```copper\n```\n\n```coper\n```\n');

  assert.deepEqual([...found], ['copper']);
  assert.deepEqual(misspelled, [{ name: 'coper', line: 4 }]);
});

test('reads the logic fence and flags a near miss', () => {
  const { found, misspelled } = fencesIn('```logic\n```\n\n```logik\n```\n');

  assert.deepEqual([...found], ['logic']);
  assert.deepEqual(misspelled, [{ name: 'logik', line: 4 }]);
});

test('tallySaid counts the head lines by tier and skips the indented source lines', () => {
  const stderr = [
    'perf: 21 行目: [想定どおり: 見本としてわざと重ねた] R1 と R2 の胴が重なっています',
    '      R2: resistor a5 c5 470',
    'perf: 66 行目: [情報] T1: 1 次 8 回で約 22.4 µH',
    'vna: NanoVNA-H4 は 1.5 GHz までです (掃引の終わりが 3 GHz)',
    '',
  ].join('\n');

  assert.deepEqual(tallySaid(stderr, { notices: 0, expected: 0, info: 0 }), { notices: 1, expected: 1, info: 1 });
});

test('dataFilesOf lists the files named by data: lines in the figure fences', () => {
  const text = '```graph\nx: f Hz 1..2\ndata: 07-fir.csv simulation\n```\n\n```vna\ndata: 08-net.s2p\n```\n';
  assert.deepEqual(dataFilesOf(text), ['07-fir.csv', '08-net.s2p']);
});

test('withoutExpected drops expected notices with their indented source lines and keeps the rest', () => {
  const stderr = [
    'bread: 329 行目: [想定どおり: 入力として読むだけ] U1.IO15 はボードに載った LED にもつながっています',
    '  U1: tang-nano-20k @ b10',
    'perf: 66 行目: [情報] T1: 1 次 8 回で約 22.4 µH',
    'perf: 21 行目: R1 と R2 の胴が重なっています',
    '      R2: resistor a5 c5 470',
    'bread: 330 行目: [想定どおり: 入力として読むだけ] U1.IO16 はボードに載った LED にもつながっています',
    '  U1: tang-nano-20k @ b10',
  ].join('\n');

  assert.equal(withoutExpected(stderr), [
    'perf: 66 行目: [情報] T1: 1 次 8 回で約 22.4 µH',
    'perf: 21 行目: R1 と R2 の胴が重なっています',
    '      R2: resistor a5 c5 470',
  ].join('\n'));
});
