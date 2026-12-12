import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { listEntryPaths } from './collect.mjs';

test('lists exercises in chapter folders, not the files at the top of a book', () => {
  const root = mkdtempSync(join(tmpdir(), 'collect-'));
  mkdirSync(join(root, '01-circuits', '01-basics'), { recursive: true });
  for (const name of ['README.md', 'rules.md', '01-basics/README.md', '01-basics/01-led.md']) {
    writeFileSync(join(root, '01-circuits', name), '# x\n');
  }

  assert.deepEqual(listEntryPaths(root), ['01-circuits/01-basics/01-led.md']);
});
