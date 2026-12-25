/**
 * ` ```plantuml ` フェンスの検査と書き出し。他のフェンスは tommie-fence の道具 (`dist/cli.cjs`) が
 * やるが、PlantUML は手元の `plantuml` コマンド (Java) に任せる。
 *
 * 1 つのファイルに同じフェンスが 2 枚以上なら `-1` `-2` … を付ける (`figures.mjs` の置き場と同じ)。
 */

import { spawnSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, join } from 'node:path';
import { ROOT } from './collect.mjs';

/** 本文から ` ```plantuml ` の中身を出てくる順に取り出す。 */
export function plantumlSources(text) {
  return [...text.matchAll(/^ {0,3}```plantuml[^\n]*\n([\s\S]*?)^ {0,3}```[ \t]*$/gm)].map((match) => match[1]);
}

const stem = (path) => basename(path).replace(/\.md$/, '');

/** 図 1 枚ごとの `{ name, source }`。名前は拡張子なしの SVG のファイル名。 */
function diagrams(path, text) {
  const sources = plantumlSources(text);
  return sources.map((source, index) => ({
    name: sources.length === 1 ? stem(path) : `${stem(path)}-${index + 1}`,
    source,
  }));
}

function run(args) {
  const result = spawnSync('plantuml', args, { cwd: ROOT, encoding: 'utf8' });
  if (result.error?.code === 'ENOENT') {
    return { status: 1, stderr: 'plantuml コマンドがありません (apt install plantuml graphviz)' };
  }
  return result;
}

/** `plantuml` の版 (`PlantUML version 1.2020.02 (…)`)。図の控えの hash に入れる。コマンドが無ければ描くときに言うので、ここでは落とさない。 */
export function plantumlVersion() {
  const result = run(['-version']);
  return result.status === 0 ? result.stdout.split('\n')[0] : 'missing';
}

/** `paths` の PlantUML を全部描いてみて、読めない図の置き場を返す。 */
export function checkPlantuml(paths) {
  const dir = mkdtempSync(join(tmpdir(), 'plantuml-check-'));
  try {
    return paths.flatMap((path) => diagrams(path, readFileSync(join(ROOT, path), 'utf8')).flatMap(({ name, source }) => {
      const file = join(dir, `${name}.puml`);
      writeFileSync(file, source);
      const result = run(['-checkonly', file]);
      return result.status === 0 ? [] : [{ path, message: `${result.stderr ?? ''}${result.stdout ?? ''}`.trim() }];
    }));
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

/**
 * 書き出した SVG に、図では使わせない物があれば、その理由を返す (無ければ null)。
 *
 * PlantUML の `[[URL 字]]` は SVG の `<a href=…>` になり、スキームを絞らない。`javascript:` のリンクも通るので、
 * 図の SVG を直に開いて押すと、公開している頁の出所でスクリプトが動く。本文は図を `<img>` で読むのでリンクは元々働かない。
 * 見るのはタグの中の属性だけ (末尾のコメントに入る図の原稿と、字の中身は見ない)。
 */
export function unsafeInSvg(svg) {
  const tags = svg.replace(/<!--[\s\S]*?-->/g, '').match(/<[a-zA-Z][^>]*>/g) ?? [];
  for (const tag of tags) {
    if (/^<script[\s>/]/i.test(tag)) return 'script の要素があります';
    const handler = /\s(on[a-z]+)\s*=/i.exec(tag);
    if (handler !== null) return `${handler[1]} の属性 (イベントの処理) があります`;
    for (const [, value] of tag.matchAll(/\s(?:xlink:)?href\s*=\s*"([^"]*)"/gi)) {
      if (!/^(?:https?:\/\/|#|data:image\/)/i.test(value.trim())) return `http(s) でないリンクがあります (${value.trim().slice(0, 40)})`;
    }
  }
  return null;
}

/** `path` の PlantUML を `out` に SVG で書き出す。失敗は文字列で返す。 */
export function renderPlantuml(path, out) {
  const outDir = join(ROOT, out);
  mkdirSync(outDir, { recursive: true });
  const dir = mkdtempSync(join(tmpdir(), 'plantuml-render-'));
  try {
    for (const { name, source } of diagrams(path, readFileSync(join(ROOT, path), 'utf8'))) {
      const file = join(dir, `${name}.puml`);
      writeFileSync(file, source);
      const result = run(['-tsvg', '-charset', 'UTF-8', '-o', outDir, file]);
      if (result.status !== 0) return `${path}: ${`${result.stderr ?? ''}${result.stdout ?? ''}`.trim()}`;
      // 危ない物の入った図は、置き場に残さない (残すと、そのまま公開の頁に載る)。
      const written = join(outDir, `${name}.svg`);
      const unsafe = unsafeInSvg(readFileSync(written, 'utf8'));
      if (unsafe !== null) {
        rmSync(written, { force: true });
        return `${path}: ${name}.svg に${unsafe}。図のリンク ([[…]]) は http(s) だけにします`;
      }
    }
    return null;
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}
