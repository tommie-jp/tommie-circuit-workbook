import { afterEach, beforeEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { renderOptions, renderStale, toolVersion } from './render-cache.mjs';

const ENTRY = '06-fpga/15-tang-nano/09-ms5351-clock.md';
const OUT = 'out/06-fpga/15-tang-nano';

let root;

function write(path, text) {
  mkdirSync(dirname(join(root, path)), { recursive: true });
  writeFileSync(join(root, path), text);
}

const install = (fence, version) => write(`node_modules/${fence}-fence/package.json`, JSON.stringify({ version }));

/** 題 1 つ分の組。`fences` ごとに 1 か所。 */
const groupsOf = (...fences) => new Map(fences.map((fence) => [`${OUT}/${fence}`, [{ fence, path: ENTRY }]]));

/** 描いたことにして、描いた置き場を並べて返す。 */
function render(groups, manifest, settings = {}) {
  const drawn = [];
  const result = renderStale({
    root, groups, manifest, draw: ({ out }) => { drawn.push(out); return null; }, ...settings,
  });
  return { ...result, drawn };
}

beforeEach(() => {
  root = mkdtempSync(join(tmpdir(), 'render-cache-'));
  write(ENTRY, '# t\n\n```breadboard\ndata: wave.csv\n```\n');
  write('06-fpga/15-tang-nano/wave.csv', '1,2\n');
  install('breadboard', '0.84.3');
  install('circuit', '0.59.0');
});

afterEach(() => rmSync(root, { recursive: true, force: true }));

test('uses the cached figure when nothing changed', () => {
  const groups = groupsOf('breadboard', 'circuit');
  const first = render(groups, {});

  const second = render(groups, first.manifest);

  assert.deepEqual(first.drawn, [`${OUT}/breadboard`, `${OUT}/circuit`]);
  assert.deepEqual(second.drawn, []);
});

test('redraws only the figures of the fence whose version changed', () => {
  const groups = groupsOf('breadboard', 'circuit');
  const first = render(groups, {});
  install('breadboard', '0.85.1');

  const second = render(groups, first.manifest);

  assert.deepEqual(second.drawn, [`${OUT}/breadboard`]);
  assert.deepEqual(render(groups, second.manifest).drawn, []);
});

test('redraws when the entry or its data file changed', () => {
  const groups = groupsOf('breadboard');
  const first = render(groups, {});

  write('06-fpga/15-tang-nano/wave.csv', '1,3\n');
  const second = render(groups, first.manifest);
  write(ENTRY, '# t2\n\n```breadboard\ndata: wave.csv\n```\n');
  const third = render(groups, second.manifest);

  assert.equal(second.drawn.length, 1);
  assert.equal(third.drawn.length, 1);
});

test('redraws only circuit when --embed-fonts is switched', () => {
  const groups = groupsOf('breadboard', 'circuit');
  const first = render(groups, {}, { embedFonts: false });

  const second = render(groups, first.manifest, { embedFonts: true });

  assert.deepEqual(second.drawn, [`${OUT}/circuit`]);
});

test('passes to each fence only the options it accepts', () => {
  const both = { embedFonts: true, english: true };

  assert.deepEqual(renderOptions('circuit', both), ['--embed-fonts']);
  assert.deepEqual(renderOptions('breadboard', both), ['--lang', 'en']);
  assert.deepEqual(renderOptions('plantuml', both), []);
  assert.deepEqual(renderOptions('breadboard', {}), []);
});

test('redraws plantuml when the version of the plantuml command changed', () => {
  const groups = groupsOf('plantuml');
  const first = render(groups, {}, { versionOf: () => 'PlantUML version 1.2020.02' });

  const same = render(groups, first.manifest, { versionOf: () => 'PlantUML version 1.2020.02' });
  const newer = render(groups, first.manifest, { versionOf: () => 'PlantUML version 1.2026.1' });

  assert.deepEqual(same.drawn, []);
  assert.deepEqual(newer.drawn, [`${OUT}/plantuml`]);
});

test('does not cache a failed figure and reports it', () => {
  const groups = groupsOf('breadboard', 'plantuml');
  const versionOf = () => '1';

  const failed = render(groups, {}, { versionOf, draw: () => 'broken' });

  assert.deepEqual(failed.failures.map(({ message }) => message), ['broken', 'broken']);
  assert.deepEqual(failed.manifest, {});
  assert.equal(render(groups, failed.manifest, { versionOf }).drawn.length, 2);
});

test('keeps the entries of other scripts and does not mutate the given manifest', () => {
  const manifest = { 'a.md': { text: 'x' } };

  const result = render(groupsOf('breadboard'), manifest);

  assert.deepEqual(result.manifest['a.md'], { text: 'x' });
  assert.deepEqual(manifest, { 'a.md': { text: 'x' } });
});

test('reads the installed version and says what to do when the fence is missing', () => {
  assert.equal(toolVersion(root, 'breadboard'), '0.84.3');
  assert.throws(() => toolVersion(root, 'vna'), /vna-fence が入っていません/);
});
