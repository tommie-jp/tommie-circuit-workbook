/**
 * 全部の冊の題のファイルを集めて読む。`README.md` (目次とおまけ) と冊の直下の .md (`rules.md` など) は題ではないので外す。
 *
 * 目次 (`toc.mjs`)・検査 (`check.mjs`)・図 (`render.mjs`) が同じ集め方をする。
 * 集め方が食い違うと「検査は通ったのに目次に無い」題が出るため、1 か所に置く。
 */

import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { BOOKS } from './books.mjs';
import { validateEntry } from './entry.mjs';

export const ROOT = fileURLToPath(new URL('..', import.meta.url));

/** 冊の外にあるが、図のフェンスを持つ道具の説明。おまけと同じ扱いで、検査と図に回す。 */
const TOOL_READMES = ['tests/fpga-hw/README.md'];

/**
 * 冊の章のディレクトリの下の .md を全部 (深さを問わず)。README.md は除く。
 * 冊の直下の .md (目次の README.md、決まりの rules.md) は題ではないので外す。
 */
export function listEntryPaths(root = ROOT) {
  const inChapter = (book) => (path) => relative(join(root, book.dir), path).includes(sep);
  return BOOKS.flatMap((book) => walk(join(root, book.dir)).filter(inChapter(book)))
    .filter((path) => path.endsWith('.md') && !path.endsWith(`${sep}README.md`))
    .map((path) => relative(root, path).split(sep).join('/'))
    .sort();
}

/**
 * おまけ: 章のディレクトリの下のフォルダに置いた `README.md` (例 `06-fpga/08-fpga-board/03-litex-bios/README.md`)。
 * 題ではない (front matter も目次の行も無い) が、図のフェンスを持つことがあるので、検査 (`check.mjs`) と
 * 図 (`figures.mjs`・`render.mjs`) は題と一緒に回す。章の目次の `README.md` は入れない。
 * 道具の説明 (`TOOL_READMES`) も同じ扱いにする。
 */
export function listExtraPaths(root = ROOT) {
  const inFolder = (book) => (path) => relative(join(root, book.dir), path).split(sep).length >= 3;
  const extras = BOOKS.flatMap((book) => walk(join(root, book.dir)).filter(inFolder(book)))
    .filter((path) => path.endsWith(`${sep}README.md`))
    .map((path) => relative(root, path).split(sep).join('/'));
  return [...extras, ...TOOL_READMES.filter((path) => existsSync(join(root, path)))].sort();
}

/** おまけを読む (front matter の検査はしない)。 */
export function readExtras(root = ROOT) {
  return listExtraPaths(root).map((path) => ({ path, text: readFileSync(join(root, path), 'utf8') }));
}

/** 題を読んで検査する。`errors` が空でない題も返す (呼ぶ側が言う)。 */
export function readEntries(root = ROOT) {
  return listEntryPaths(root).map((path) => {
    const text = readFileSync(join(root, path), 'utf8');
    return { path, text, ...validateEntry({ path, text }) };
  });
}

function walk(dir) {
  let names;
  try {
    names = readdirSync(dir);
  } catch {
    return [];
  }
  return names.flatMap((name) => {
    const path = join(dir, name);
    return statSync(path).isDirectory() ? walk(path) : [path];
  });
}
