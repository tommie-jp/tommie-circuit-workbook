import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { checkEntry, dataCopyProblems, listEnglish, staleReport } from './en-check.mjs';
import { sourceHash } from './en.mjs';

function book(files) {
  const root = mkdtempSync(join(tmpdir(), 'en-check-'));
  for (const [path, text] of Object.entries(files)) {
    mkdirSync(join(root, path, '..'), { recursive: true });
    writeFileSync(join(root, path), text);
  }
  return root;
}

test('a data file copied into en/ must match the Japanese one', () => {
  const root = book({
    '02-ad/04-spectrum/20-pink.csv': '#Note: 計算\n1,2\n',
    'en/02-ad/04-spectrum/20-pink.csv': '#Note: 計算\n1,2\n',
    '02-ad/02-scope/27-noise.csv': 't,v\n1,2\n',
    'en/02-ad/02-scope/27-noise.csv': 't,v\n1,3\n',
    'en/02-ad/02-scope/28-lost.s2p': 'x\n',
    'en/02-ad/02-scope/01-entry.md': '# not data\n',
  });

  assert.deepEqual(dataCopyProblems(root), [
    'en/02-ad/02-scope/27-noise.csv: 日本語の 02-ad/02-scope/27-noise.csv と数の行が違います (写し直す)',
    'en/02-ad/02-scope/28-lost.s2p: 日本語の側に 02-ad/02-scope/28-lost.s2p がありません',
  ]);
});

test('a CSV copy may translate its header and # lines but not its numbers', () => {
  const root = book({
    '06/10/07-fir.csv': '# 書いた\n周波数 (Hz),FIR と保持 (dB)\n100,-0.00\n',
    'en/06/10/07-fir.csv': '# written\nFrequency (Hz),FIR and hold (dB)\n100,-0.00\n',
    '06/10/08-dds.csv': '# 書いた\nf (Hz),y (dB)\n100,-0.00\n',
    'en/06/10/08-dds.csv': '# written\nf (Hz),y (dB)\n100,-0.01\n',
    '06/10/09-net.s2p': '! 測った\n1 2\n',
    'en/06/10/09-net.s2p': '! measured\n1 2\n',
  });

  assert.deepEqual(dataCopyProblems(root), [
    'en/06/10/08-dds.csv: 日本語の 06/10/08-dds.csv と数の行が違います (写し直す)',
    'en/06/10/09-net.s2p: 日本語の 06/10/09-net.s2p と中身が違います (写し直す)',
  ]);
});

const RULES = '# 決まり\n\n[目次](README.md)\n';

test('a page directly under a book has no Japanese front matter and is checked by title and ja', () => {
  const root = book({
    '01-circuits/README.md': '# 目次\n',
    '01-circuits/rules.md': RULES,
    'en/01-circuits/rules.md': `---\ntitle: Rules\nja: ${sourceHash(RULES)}\n---\n\n# Rules\n\n[Contents](../../01-circuits/README.md)\n`,
  });

  assert.deepEqual(checkEntry('en/01-circuits/rules.md', root), { errors: [], warnings: [] });
});

test('a page directly under a book still reports a wrong heading, leftover Japanese and a stale hash', () => {
  const root = book({
    '01-circuits/rules.md': RULES,
    'en/01-circuits/rules.md': '---\ntitle: Rules\nja: old\n---\n\n# Other\n\n決まり\n',
  });

  const { errors, warnings } = checkEntry('en/01-circuits/rules.md', root);

  assert.deepEqual(errors, ['本文の最初の見出しは「# Rules」にします', '4 行目: 日本語が残っています (決まり)']);
  assert.equal(warnings.length, 1);
});

test('an exercise without Japanese front matter is still an error', () => {
  const root = book({
    '01-circuits/01-basics/01-led.md': '# 題\n',
    'en/01-circuits/01-basics/01-led.md': '---\ntitle: LED\nja: x\n---\n\n# LED\n',
  });

  assert.deepEqual(checkEntry('en/01-circuits/01-basics/01-led.md', root).errors, ['日本語の題の front matter が読めません']);
});

test('a page directly under a book is tracked for staleness but is not listed as an exercise with figures', () => {
  const root = book({
    'en/README.md': '# top\n',
    'en/01-circuits/rules.md': '# Rules\n',
    'en/01-circuits/01-basics/01-led.md': '# LED\n',
  });

  assert.deepEqual(listEnglish(root), ['en/01-circuits/01-basics/01-led.md']);
  assert.equal(staleReport(root).translated, 2);
});

test('a side note is checked like a page and is listed for figures, the contents page is not', () => {
  const note = '# おまけ\n';
  const root = book({
    '01-circuits/README.md': '# 目次\n\n<!-- toc:start -->\n古い\n<!-- toc:end -->\n',
    '01-circuits/01-basics/01-led-vna/README.md': note,
    'en/README.md': '# top\n',
    'en/01-circuits/README.md': '# Contents\n',
    'en/01-circuits/01-basics/01-led-vna/README.md': `---\ntitle: Note\nja: ${sourceHash(note)}\n---\n\n# Note\n`,
  });

  assert.deepEqual(listEnglish(root), ['en/01-circuits/01-basics/01-led-vna/README.md']);
  assert.deepEqual(checkEntry('en/01-circuits/01-basics/01-led-vna/README.md', root), { errors: [], warnings: [] });
  assert.equal(staleReport(root).translated, 2);
});

test('the generated contents do not make a translation stale', () => {
  const page = (contents, intro = '前書き') => `# 目次\n\n${intro}\n\n<!-- toc:start -->\n\n${contents}\n\n<!-- toc:end -->\n`;

  assert.equal(sourceHash(page('1 題')), sourceHash(page('2 題')));
  assert.notEqual(sourceHash(page('1 題')), sourceHash(page('1 題', '別の前書き')));
});
