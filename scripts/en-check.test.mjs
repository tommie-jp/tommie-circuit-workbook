import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { test } from 'node:test';
import { dataCopyProblems } from './en-check.mjs';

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
