/**
 * 図の控え (`out/.cache/render-manifest.json`) の判断。描くのは `render.mjs`。
 *
 * **図を変えるものは全部 hash に入れる** — 題の本文・`data:` のファイル・描く道具の版・道具に渡す引数。
 * 版が抜けていると、フェンスを上げても題を書き換えるまで古い図 (右下の刻印も古い) を使い回す。
 */

import { createHash } from 'node:crypto';
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { dataFilesOf } from './fences.mjs';
import { plantumlVersion } from './plantuml.mjs';

function hashText(text) {
  return createHash('sha256').update(text).digest('hex');
}

/** 図を描く道具の版。フェンスは npm で入れた版、PlantUML は手元のコマンドが言う版。 */
export function toolVersion(root, fence) {
  if (fence === 'plantuml') return plantumlVersion();
  const path = join(root, 'node_modules', `${fence}-fence`, 'package.json');
  if (!existsSync(path)) throw new Error(`${fence}-fence が入っていません (npm ci を回す)`);
  return JSON.parse(readFileSync(path, 'utf8')).version;
}

/** 道具の `render` に足す引数。受けない道具には渡さない (渡すと失敗する)。 */
export function renderOptions(fence, { embedFonts = false, english = false }) {
  if (fence === 'plantuml') return [];
  if (fence === 'circuit') return embedFonts ? ['--embed-fonts'] : [];
  return english ? ['--lang', 'en'] : [];
}

function entryHash(root, path) {
  const text = readFileSync(join(root, path), 'utf8');
  // data: の CSV・Touchstone だけを書き換えても描き直すよう、その中身も hash に入れる
  const data = dataFilesOf(text)
    .map((name) => join(root, path, '..', name))
    .map((file) => (existsSync(file) ? hashText(readFileSync(file, 'utf8')) : 'missing'));
  return `${path}:${hashText(text)}:${data.join(',')}`;
}

function groupHash(root, items, version, options) {
  return hashText([`${version} ${options.join(' ')}`, ...items.map(({ path }) => entryHash(root, path))].join('\n'));
}

/**
 * 控えと hash が違う組だけを `draw` で描き、書き足した控えを返す (渡された控えは書き換えない)。
 * `groups` は置き場 → `{ fence, path }` の並び。1 つの置き場のフェンスは 1 種類。
 * `draw({ out, fence, items, options })` は成功なら null、失敗ならその訳を返す。**失敗した組は控えない。**
 */
export function renderStale({ root, groups, manifest, draw, embedFonts = false, english = false, versionOf = toolVersion }) {
  const versions = new Map();
  const updated = { ...manifest };
  const failures = [];
  for (const [out, items] of groups) {
    const { fence } = items[0];
    if (!versions.has(fence)) versions.set(fence, versionOf(root, fence));
    const options = renderOptions(fence, { embedFonts, english });
    const hash = groupHash(root, items, versions.get(fence), options);
    if (updated[out]?.hash === hash) continue;

    const message = draw({ out, fence, items, options });
    if (message === null) updated[out] = { hash, updatedAt: Date.now() };
    else failures.push({ out, message });
  }
  return { manifest: updated, failures };
}
