import { test } from 'node:test';
import assert from 'node:assert/strict';
import { PAGES_URL, figurePaths, withFigures } from './figures.mjs';
import { FENCES, fencesIn } from './fences.mjs';

const PATH = '01-circuits/01-basics/03-rc-charge.md';

/** 畳んだフェンスの形: 画像の行、空行、`<details>`、空行、フェンス、空行、`</details>`。 */
const folded = (image, summary, fence) => [image, '', `<details><summary>${summary}</summary>`, '', ...fence, '', '</details>'];

test('names figures the way the fence tools name their output', () => {
  const { blocks } = fencesIn('```circuit\n```\n\n```scope\n```\n\n```scope\n```\n');

  assert.deepEqual(figurePaths(PATH, blocks), [
    '01-circuits/01-basics/circuit/03-rc-charge.svg',
    '01-circuits/01-basics/scope/03-rc-charge-1.svg',
    '01-circuits/01-basics/scope/03-rc-charge-2.svg',
  ]);
});

test('puts the figures of an extra (おまけ) in its own folder, named after README', () => {
  const blocks = [{ fence: 'plantuml' }, { fence: 'vna' }, { fence: 'vna' }];

  assert.deepEqual(figurePaths('01-circuits/02-transistors/03-common-emitter-vna/README.md', blocks), [
    '01-circuits/02-transistors/03-common-emitter-vna/plantuml/README.svg',
    '01-circuits/02-transistors/03-common-emitter-vna/vna/README-1.svg',
    '01-circuits/02-transistors/03-common-emitter-vna/vna/README-2.svg',
  ]);
});

test('folds each figure fence in <details> with its image above, skipping other code blocks', () => {
  const text = '# t\n\n```circuit\nparts:\n```\n\n```text\n```\n\n```bread\n```\n\nend\n';

  const written = withFigures(PATH, text);

  assert.equal(written, [
    '# t', '',
    ...folded(`![回路図](${PAGES_URL}/01-circuits/01-basics/circuit/03-rc-charge.svg)`, '図の元 (circuit フェンス)',
      ['```circuit', '# 回路図 (tommie-fence の circuit フェンス)', 'parts:', '```']), '',
    '```text', '```', '',
    ...folded(`![ブレッドボードの実体配線図](${PAGES_URL}/01-circuits/01-basics/breadboard/03-rc-charge.svg)`,
      '図の元 (bread フェンス)', ['```bread', '# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)', '```']), '',
    'end', '',
  ].join('\n'));
  assert.equal(withFigures(PATH, written), written);
});

test('keeps paragraphs apart when a fence touches text above or below', () => {
  const written = withFigures(PATH, 'above\n```circuit\n```\nbelow\n');

  assert.match(written, /^above\n\n!\[/);
  assert.match(written, /\n```\n\n<\/details>\n\nbelow\n$/);
  assert.equal(withFigures(PATH, written), written);
});

test('turns the old layout (image after the fence) into the folded one', () => {
  const old = `\`\`\`circuit\n\`\`\`\n\n![回路図](${PAGES_URL}/01-circuits/01-basics/circuit/03-rc-charge.svg)\n\ntext\n`;

  const lines = withFigures(PATH, old).split('\n');

  assert.equal(lines[0], `![回路図](${PAGES_URL}/01-circuits/01-basics/circuit/03-rc-charge.svg)`);
  assert.equal(lines.filter((line) => line.startsWith('![')).length, 1);
  assert.deepEqual(lines.slice(-4), ['</details>', '', 'text', '']);
});

test('rewriting twice changes nothing, and stale lines are replaced', () => {
  const once = withFigures(PATH, '```circuit\n```\n\ntext\n');
  assert.equal(withFigures(PATH, once), once);

  const moved = `${once}\n\`\`\`circuit\n\`\`\`\n`;
  const fixed = withFigures(PATH, moved);
  assert.match(fixed, /circuit\/03-rc-charge-1\.svg/);
  assert.match(fixed, /circuit\/03-rc-charge-2\.svg/);
  assert.doesNotMatch(fixed, /circuit\/03-rc-charge\.svg/);
});

test('keeps the indent of a fence inside a list, and leaves an unclosed fence alone', () => {
  assert.match(withFigures(PATH, '- a\n\n  ```vna\n  ```\n'), /\n {2}!\[NanoVNA の画面\]/);
  assert.equal(withFigures(PATH, '```circuit\nparts:\n'), '```circuit\nparts:\n');
});

test('gives every fence a label for its image line, so none reads "undefined"', () => {
  for (const fence of FENCES) {
    const text = `# t\n\n\`\`\`${fence}\n\`\`\`\n`;
    const line = withFigures(PATH, text).split('\n').find((row) => row.startsWith('!['));
    assert.ok(line !== undefined, fence);
    assert.doesNotMatch(line, /^!\[(undefined)?\]/, fence);
  }
});

test('labels the copper fence as a dimension drawing', () => {
  const text = '```copper\n```\n';

  assert.equal(withFigures(PATH, text), [
    ...folded(`![銅張り基板の寸法図](${PAGES_URL}/01-circuits/01-basics/copper/03-rc-charge.svg)`, '図の元 (copper フェンス)',
      ['```copper', '# 銅張り基板の寸法図 (tommie-fence の copper フェンス)', '```']), '',
  ].join('\n'));
});

test('labels the logic fence as a logic analyser screen', () => {
  const text = '```logic\n```\n';

  assert.equal(withFigures(PATH, text), [
    ...folded(`![ロジックアナライザの画面](${PAGES_URL}/01-circuits/01-basics/logic/03-rc-charge.svg)`, '図の元 (logic フェンス)',
      ['```logic', '# ロジックアナライザの画面 (tommie-fence の logic フェンス)', '```']), '',
  ].join('\n'));
});

test('writes a name comment on the first line of each fence, in the spelling the fence uses', () => {
  const once = withFigures(PATH, '```bread\ntitle: a\n```\n\n- x\n\n  ```circuit\n  title: b\n  ```\n');

  assert.match(once, /```bread\n# ブレッドボードの実体配線図 \(tommie-fence の bread フェンス\)\ntitle: a/);
  assert.match(once, /  ```circuit\n  # 回路図 \(tommie-fence の circuit フェンス\)\n  title: b/);
  assert.equal(withFigures(PATH, once), once);
});

test('rewrites a stale name comment, keeps the author comment, and skips plantuml', () => {
  const stale = '```scope\n# 古い名 (tommie-fence の scope フェンス)\n# 書き手の注\ntitle: a\n```\n';
  const fixed = withFigures(PATH, stale);

  assert.match(fixed, /```scope\n# オシロスコープの画面 \(tommie-fence の scope フェンス\)\n# 書き手の注\ntitle: a/);
  assert.doesNotMatch(fixed, /古い名/);
  assert.doesNotMatch(withFigures(PATH, '```plantuml\n@startuml\n```\n'), /tommie-fence の/);
  assert.match(withFigures(PATH, '```plantuml\n@startuml\n```\n'), /<summary>図の元 \(PlantUML\)<\/summary>/);
});

test('English entries get English labels and figures under en/', () => {
  const path = `en/${PATH}`;
  const text = '# t\n\n```circuit\nparts:\n```\n\n```scope\n```\n';

  const written = withFigures(path, text);

  assert.equal(written, [
    '# t', '',
    ...folded(`![Schematic](${PAGES_URL}/en/01-circuits/01-basics/circuit/03-rc-charge.svg)`, 'Figure source (circuit fence)',
      ['```circuit', '# Schematic (tommie-fence circuit fence)', 'parts:', '```']), '',
    ...folded(`![Oscilloscope screen](${PAGES_URL}/en/01-circuits/01-basics/scope/03-rc-charge.svg)`,
      'Figure source (scope fence)', ['```scope', '# Oscilloscope screen (tommie-fence scope fence)', '```']), '',
  ].join('\n'));
  assert.equal(withFigures(path, written), written);
});

test('puts the image above a fence folded in <details>, so the figure comes before its YAML', () => {
  const text = [
    '## 回路図', '', '<details><summary>図の元 (circuit フェンス)</summary>', '',
    '```circuit', 'parts:', '```', '', '</details>', '', 'end', '',
  ].join('\n');

  const written = withFigures(PATH, text);

  assert.equal(written, [
    '## 回路図', '', `![回路図](${PAGES_URL}/01-circuits/01-basics/circuit/03-rc-charge.svg)`, '',
    '<details><summary>図の元 (circuit フェンス)</summary>', '',
    '```circuit', '# 回路図 (tommie-fence の circuit フェンス)', 'parts:', '```', '', '</details>', '', 'end', '',
  ].join('\n'));
  assert.equal(withFigures(PATH, written), written);
});

test('moves a stale image line out from under a folded fence', () => {
  const stale = [
    '<details><summary>s</summary>', '', '```circuit', '```', '',
    `![回路図](${PAGES_URL}/01-circuits/01-basics/circuit/03-rc-charge.svg)`, '', '</details>', '',
  ].join('\n');

  const lines = withFigures(PATH, stale).split('\n');

  assert.equal(lines.findIndex((line) => line.startsWith('![')), 0);
  assert.equal(lines.filter((line) => line.startsWith('![')).length, 1);
});
