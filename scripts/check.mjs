import { spawnSync } from 'node:child_process';
import { ROOT, readEntries, readExtras } from './collect.mjs';
import { duplicateIds } from './entry.mjs';
import { FENCES, cliPath, fencesIn, tallySaid, withoutExpected } from './fences.mjs';
import { problemOf, runFenceCheck } from './fence-check.mjs';
import { withFigures } from './figures.mjs';
import { PLAN_FILE } from './plan.mjs';
import { checkPlantuml } from './plantuml.mjs';
import { shellBlockProblems } from './shell-place.mjs';
import { mergedRows, plannedReadmes } from './toc.mjs';
import { readFrontMatter, validateFrontMatter } from './validate-entry.mjs';

const SHOWN_PATHS = 5;

const runCheck = (fence, paths) =>
  spawnSync(process.execPath, [cliPath(ROOT, fence), 'check', ...paths], { cwd: ROOT, encoding: 'utf8' });

function main(args) {
  const verbose = args.includes('--verbose');
  const problems = [];
  const reads = readEntries();
  // おまけ (題の隣のフォルダの README.md) は front matter が無いので、フェンスと図とコマンドの枠だけを見る
  const extras = readExtras();

  for (const read of reads) {
    const { data, errors } = readFrontMatter(read.text);
    if (data !== null) {
      const frontMatterErrors = validateFrontMatter(data);
      for (const error of frontMatterErrors) problems.push(`${read.path}: ${error}`);
    } else {
      for (const error of errors) problems.push(`${read.path}: ${error}`);
    }

    for (const error of read.errors) problems.push(`${read.path}: ${error}`);
    for (const { line, message } of shellBlockProblems(read.text)) problems.push(`${read.path}:${line}: ${message}`);
  }
  for (const extra of extras) {
    for (const { line, message } of shellBlockProblems(extra.text)) problems.push(`${extra.path}:${line}: ${message}`);
  }

  const validEntries = reads.filter((read) => read.entry !== null).map((read) => read.entry);
  for (const { book, id, paths } of duplicateIds(validEntries)) {
    problems.push(`${book} の id ${id} を ${paths.length} つのファイルが使っています: ${paths.join(', ')}`);
  }

  const byFence = new Map(FENCES.map((fence) => [fence, []]));
  /** フェンスの言うことの段ごとの数 (tommie-fence の docs/145。想定どおり・情報は直すものではない)。 */
  const said = { notices: 0, expected: 0, info: 0 };
  for (const read of [...reads, ...extras]) {
    const { found, misspelled } = fencesIn(read.text);
    for (const fence of found) byFence.get(fence).push(read.path);
    for (const { name, line } of misspelled) {
      problems.push(`${read.path}:${line}: フェンス名「${name}」は ${FENCES.join(' / ')} のどれかに直す (道具が黙って素通りする)`);
    }
  }

  for (const { path, message } of checkPlantuml(byFence.get('plantuml'))) {
    console.error(`--- plantuml: ${path}\n${message}`);
    problems.push(`${path}: plantuml フェンスが描けません (上の出力)`);
  }

  for (const [fence, paths] of byFence) {
    if (paths.length === 0 || fence === 'plantuml') continue;
    const run = runCheck(fence, paths);
    if (verbose && run.stdout.trim() !== '') console.log(`--- ${fence} (${paths.length})\n${run.stdout.trimEnd()}`);
    if (run.status === 0) {
      // 想定どおりの塊は --verbose のときだけ出す (数は末尾の行に出る)
      const shown = verbose ? run.stderr : withoutExpected(run.stderr);
      if (shown.trim() !== '') console.error(`--- ${fence} の言うこと\n${shown.trimEnd()}`);
      tallySaid(run.stderr, said);
      continue;
    }
    for (const path of paths) {
      const one = runCheck(fence, [path]);
      if (one.status === 0) continue;
      console.error(`--- ${fence}: ${path}\n${one.stderr.trimEnd()}`);
      problems.push(`${path}: ${fence} フェンスに読めない行があります (上の出力)`);
    }
  }

  // 図の崩れは基準 (fence-check.json) に無い件だけを問題にする (52 の docs/150)。
  const layout = runFenceCheck();
  if (layout.skipped !== null) console.log(layout.skipped);
  const layoutProblem = problemOf(layout.status);
  if (layoutProblem !== null) {
    console.error(`--- fence-check\n${layout.stdout.trimEnd()}${layout.stderr.trim() === '' ? '' : `\n${layout.stderr.trimEnd()}`}`);
    problems.push(layoutProblem);
  }

  for (const [dir, { errors }] of mergedRows()) {
    for (const error of errors) problems.push(`${dir}/${PLAN_FILE}: ${error}`);
  }

  const stale = plannedReadmes().filter(({ current, next }) => current !== next).map(({ path }) => path);
  if (stale.length > 0) problems.push(`目次が古い: ${stale.join(', ')} (npm run toc で書き直す)`);

  const noFigures = [...reads, ...extras].filter((read) => withFigures(read.path, read.text) !== read.text).map((read) => read.path);
  if (noFigures.length > 0) {
    const shown = noFigures.slice(0, SHOWN_PATHS).join(', ') + (noFigures.length > SHOWN_PATHS ? ' ほか' : '');
    problems.push(`画像の行が古い題が ${noFigures.length} 題: ${shown} (npm run figures で書き直す)`);
  }

  const counts = FENCES.map((fence) => `${fence} ${byFence.get(fence).length}`).join(' / ');
  if (problems.length > 0) {
    console.error(`\n${problems.length} 件の問題:\n${problems.map((problem) => `  ${problem}`).join('\n')}`);
    process.exit(1);
  }
  console.log(`${reads.length} 題とおまけ ${extras.length} 件を検査した (フェンスのあるファイル: ${counts})。問題なし`);
  console.log(`フェンスの言うこと: お知らせ ${said.notices} 件 (ほかに想定どおり ${said.expected} 件・情報 ${said.info} 件)`);
}

main(process.argv.slice(2));
