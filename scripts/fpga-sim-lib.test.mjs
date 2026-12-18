import { test } from 'node:test';
import assert from 'node:assert/strict';
import {
  bodyTool, cppTop, defaultSources, diffLines, expandVars, expectedPath, firstModule, isTestbench, normalize, validateCase,
} from './fpga-sim-lib.mjs';

test('isTestbench は NN-…-tb.v と NN-…-tb.cpp だけを拾う', () => {
  assert.equal(isTestbench('02-uart-rx-tb.v'), true);
  assert.equal(isTestbench('01-assign-gates-tb.cpp'), true);
  assert.equal(isTestbench('02-uart-rx.v'), false);
  assert.equal(isTestbench('tb.v'), false);
});

test('defaultSources は同じ番号の回路を集め、テストベンチと -bad を除く', () => {
  const files = ['01-x.v', '03-self-check-bad.v', '03-self-check-tb.cpp', '03-self-check.v', '03-self-check-top.v', '03-y-tb.v', '03-note.md'];
  assert.deepEqual(defaultSources('03-self-check-tb.cpp', files), ['03-self-check-top.v', '03-self-check.v']);
});

test('firstModule は同じファイルの別の module から使われていない module を top にする', () => {
  const tb = `module row #(parameter A = 1) ();\nendmodule\nmodule tb_rows;\n  row #(.A(2)) u ();\nendmodule\n`;
  assert.equal(firstModule(tb), 'tb_rows');
  assert.equal(firstModule('// module fake;\nmodule tb_a;\nendmodule\n'), 'tb_a');
  assert.equal(firstModule('`timescale 1ns/1ps\n'), null);
});

test('cppTop は V<top>.h の include から top を取る', () => {
  assert.equal(cppTop('#include "Vgates.h"\n'), 'gates');
  assert.equal(cppTop('#include <cstdio>\n'), null);
});

test('normalize は改行・行末の空白・作業場所・Verilator の実行の速さの行をそろえる', () => {
  const out = 'a  \r\nfile /w/x.vcd\r\n- Verilator: $finish at 1ms; walltime 0.012 s\nVCD info: dumpfile x.vcd opened for output.\nTIME 3\n\n\n';
  assert.equal(normalize(out, { tmp: '/w', ignore: ['^TIME '] }), 'a\nfile <tmp>/x.vcd\n');
});

test('diffLines は違う行だけを行番号つきで返す', () => {
  assert.deepEqual(diffLines('a\nb\n', 'a\nb\n'), []);
  assert.deepEqual(diffLines('a\nb\n', 'a\nc\n'), ['  2- b', '  2+ c']);
});

test('validateCase は知らない鍵・理由の無い skip・run の無い shell を断る', () => {
  assert.deepEqual(validateCase('k', { src: ['a.v'], top: 't' }), []);
  assert.equal(validateCase('k', { srcs: ['a.v'] }).length, 1);
  assert.equal(validateCase('k', { skip: '' }).length, 1);
  assert.equal(validateCase('k', { tool: 'shell' }).length, 1);
  assert.equal(validateCase('k', { tool: 'make' }).length, 1);
  assert.equal(validateCase('k', { src: 'a.v' }).length, 1);
});

test('expectedPath は章の下に、テストベンチの名前 + .txt で置く (.v と .cpp が重ならない)', () => {
  assert.equal(expectedPath('07-serial/02-uart-rx-tb.v'), '07-serial/02-uart-rx-tb.v.txt');
  assert.equal(expectedPath('01-combinational/01-assign-gates-tb.cpp'), '01-combinational/01-assign-gates-tb.cpp.txt');
});

test('expandVars は ${NAME} を置き換え、値の無い名前を missing に入れる', () => {
  assert.deepEqual(expandVars('${A}/x.v', { A: '/d' }), { value: '/d/x.v', missing: [] });
  assert.deepEqual(expandVars('${B}/x.v', {}), { value: '/x.v', missing: ['B'] });
});

test('bodyTool は本文の bash 枠から道具と --timescale を読む', () => {
  const v = '```bash\n# WSL2 の bash\nverilator --timescale 1us/1ns --binary --timing \\\n  --top-module tb a.v\n```\n';
  assert.deepEqual(bodyTool(v), { tool: 'verilator', flags: ['--timescale', '1us/1ns'] });
  assert.deepEqual(bodyTool('```bash\niverilog -g2012 -o tb a.v\nvvp tb\n```\n'), { tool: 'iverilog', flags: [] });
  assert.equal(bodyTool('```bash\nverilator --lint-only -Wall a.v\n```\n'), null);
});
