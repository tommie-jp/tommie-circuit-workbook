import { test } from 'node:test';
import assert from 'node:assert/strict';
import { PLACES, shellBlockProblems } from './shell-place.mjs';

const block = (lang, ...lines) => `前の文。\n\n\`\`\`${lang}\n${lines.join('\n')}\n\`\`\`\n`;

test('accepts a command block whose first line names where to type it', () => {
  for (const place of PLACES) {
    assert.deepEqual(shellBlockProblems(block('bash', `# ${place}`, 'ls')), [], place);
  }
});

test('accepts a place followed by a note in parentheses', () => {
  assert.deepEqual(shellBlockProblems(block('powershell', '# Windows の PowerShell (管理者として実行)', 'usbipd list')), []);
});

test('reports a bash, sh or powershell block without the place line, with its line number', () => {
  const text = `# 題\n\n${block('bash', 'ls')}\n${block('sh', 'cmake -B build')}\n${block('powershell', 'usbipd list')}`;

  assert.deepEqual(
    shellBlockProblems(text).map(({ line }) => line),
    [5, 11, 17],
  );
});

test('reports a block that starts with an ordinary comment', () => {
  assert.equal(shellBlockProblems(block('bash', '# 1. Icarus Verilog', 'vvp a.out')).length, 1);
});

test('skips script files (shebang) and excerpts of a named file', () => {
  assert.deepEqual(shellBlockProblems(block('bash', '#!/bin/sh', 'set -e')), []);
  assert.deepEqual(shellBlockProblems(block('sh', '# check-tools.sh  (抜粋)', 'verilator --version')), []);
  assert.deepEqual(shellBlockProblems(block('bash', '# verilate.sh の最後の行', 'verilator --cc x.v')), []);
});

test('checks indented blocks inside a list', () => {
  const text = '1. 打つ\n\n   ```bash\n   ls\n   ```\n';

  assert.equal(shellBlockProblems(text).length, 1);
});

test('ignores other languages', () => {
  assert.deepEqual(shellBlockProblems(block('text', 'ls')), []);
  assert.deepEqual(shellBlockProblems(block('verilog', 'module top;')), []);
});
