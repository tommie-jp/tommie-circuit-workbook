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

test('a data file copied into en/ must be identical to the Japanese one', () => {
  const root = book({
    '02-ad/04-spectrum/20-pink.csv': '#Note: 計算\n1,2\n',
    'en/02-ad/04-spectrum/20-pink.csv': '#Note: 計算\n1,2\n',
    '02-ad/02-scope/27-noise.csv': 'a\n',
    'en/02-ad/02-scope/27-noise.csv': 'b\n',
    'en/02-ad/02-scope/28-lost.s2p': 'x\n',
    'en/02-ad/02-scope/01-entry.md': '# not data\n',
  });

  assert.deepEqual(dataCopyProblems(root), [
    'en/02-ad/02-scope/27-noise.csv: 日本語の 02-ad/02-scope/27-noise.csv と中身が違います (写し直す)',
    'en/02-ad/02-scope/28-lost.s2p: 日本語の側に 02-ad/02-scope/28-lost.s2p がありません',
  ]);
});
