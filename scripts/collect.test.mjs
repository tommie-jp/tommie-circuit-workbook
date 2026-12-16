import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { listEntryPaths, listExtraPaths } from './collect.mjs';

test('lists exercises in chapter folders, not the files at the top of a book', () => {
  const root = mkdtempSync(join(tmpdir(), 'collect-'));
  mkdirSync(join(root, '01-circuits', '01-basics'), { recursive: true });
  for (const name of ['README.md', 'rules.md', '01-basics/README.md', '01-basics/01-led.md']) {
    writeFileSync(join(root, '01-circuits', name), '# x\n');
  }

  assert.deepEqual(listEntryPaths(root), ['01-circuits/01-basics/01-led.md']);
});

test('lists the extras (おまけ) as README.md in a folder beside the exercises, not the chapter README', () => {
  const root = mkdtempSync(join(tmpdir(), 'collect-'));
  mkdirSync(join(root, '06-fpga', '08-fpga-board', '27-litex'), { recursive: true });
  for (const name of ['README.md', '08-fpga-board/README.md', '08-fpga-board/27-board.md', '08-fpga-board/27-litex/README.md']) {
    writeFileSync(join(root, '06-fpga', name), '# x\n');
  }

  assert.deepEqual(listExtraPaths(root), ['06-fpga/08-fpga-board/27-litex/README.md']);
  assert.deepEqual(listEntryPaths(root), ['06-fpga/08-fpga-board/27-board.md']);
});

test('lists the README of a tool that has figures, when it exists', () => {
  const root = mkdtempSync(join(tmpdir(), 'collect-'));
  mkdirSync(join(root, 'tests', 'fpga-hw'), { recursive: true });
  mkdirSync(join(root, 'tests', 'pico'), { recursive: true });
  for (const name of ['fpga-hw/README.md', 'pico/README.md']) writeFileSync(join(root, 'tests', name), '# x\n');

  assert.deepEqual(listExtraPaths(root), ['tests/fpga-hw/README.md']);
  assert.deepEqual(listEntryPaths(root), []);
});
