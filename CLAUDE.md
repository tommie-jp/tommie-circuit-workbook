# tommie-circuit-workbook

回路・Analog Discovery・NanoVNA・電験三種の 4 冊と番外の工作 (05-etc) の実験帳。本文は日本語、ライセンスは
CC BY 4.0。回路図と実体配線図は tommie-fence のフェンス
(` ```circuit ` / ` ```breadboard ` / ` ```perfboard `)、銅張り基板の寸法図は ` ```copper `、NanoVNA の画面は ` ```vna `、オシロスコープの画面は ` ```scope `、ロジックアナライザの画面は ` ```logic `、ブロック図は ` ```plantuml ` (PlantUML、`apt install plantuml graphviz`) で書く。

## 標準の計器・部品・言語

計器は Analog Discovery 3 (AD3)、LiteVNA64 (`device: LV64`)、tinySA Ultra ZS405。
マイコンは Raspberry Pi Pico 2。プログラムは C / C++ (Pico SDK) が第 1、MicroPython が第 2 で、両方を併記する。
AD2 と NanoVNA-H4 / V2 は歴史的な機種 (比較のために残す)。一覧と使える範囲は 01-circuits/rules.md。

## 置き場と書き方

- 1 題 1 ファイル: `<NN-冊>/<NN-章>/<NN-題>.md` (冊は 01-circuits / 02-analog-discovery /
  03-nanovna / 04-denken)。冊と章の表は `scripts/books.mjs`。front matter の `book` は番号を除いた名前
- 頭に front matter (鍵と値の決まりは CONTRIBUTING.md の「書き方」と `scripts/entry.mjs`)。
  本文の最初の見出しは `# <id> <title>`
- 本文の順: 説明 → 回路図 → 実体配線図 → 計器の設定 → 見るべき値 → 出典
- **特に理由がなければ、どの題にも実体配線図・Analog Discovery 3 (基板の外の機器)・オシロの図 (`scope`) を入れる**。入れないときは理由を題に 1 行。理由になることは CONTRIBUTING.md の「書き方」の表
- 題を足す手順と、段ごとの周波数の絞り (必須・入門は 3 MHz 以下) は `.claude/skills/workbook-writing/SKILL.md`。
  書くのは Opus が基本で Fable が確認する。原理と計算が主役の章 (RF・I/Q・GHz 帯・Smith チャート・CPU) と手本の無い形の題は最初から Fable で書く (skill の 2 の「書くモデルの分け方」)
- **英語版は `en/` に置く** (日本語が原本で、英語は訳。04-denken は訳さない)。決めと用語は `en/GLOSSARY.md`、
  訳し方と検査は workbook-writing skill の 4 と `npm run en:check`。英語だけを直さない
- 各冊の題の計画は `<NN-冊>/plan.yaml` (1 行 1 題。段は必須 50 ⊂ 入門 約 100 ⊂ 中級 約 200 ⊂ 発展、README の「冊」)。題を書くときは計画の `id` `title`
  `tier` を front matter に写し、題を書き換えたら計画も直す (ずれは `check` が言う)
- 各冊の `README.md` の `<!-- toc:start -->` 〜 `<!-- toc:end -->` の間は
  `npm run toc` が `plan.yaml` と front matter から書く。**手で直さない**
  (印の外の前書きは手で書く)。書いた題は link、まだの題は字だけ
- 借りた回路は `source` と本文の出典に出所を書く。図と文は写さず描き直す
- 出典には URL を付ける (名指しの出所は語にリンク、「自作。」の題は `参考:` の 1 行)。実在を確かめた URL だけ。詳しくは CONTRIBUTING.md の「書き方」
- 扱わないもの: 真空管、商用電源 (AC 100 V) に直に繋ぐ回路
- 電源は既定で 5 V (両電源は ±5 V)。外すときは部品表に理由を書く。詳しくは CONTRIBUTING.md の「書き方」
- 部品の値は E24 (C と L は E12 を優先)。系列に無い値は E24 の 2 本で作ってよい (部品表に書く)。詳しくは CONTRIBUTING.md の「書き方」
- 電験三種の冊は過去問を写さない (問題文・数値・図とも)。試験の範囲の単元から実験を起こす。
  回路図は `style:` に `standard: jis` (現行の JIS C 0617 = 試験の図と同じ記号。抵抗は箱、
  コイルは半円の連なり。旧 JIS C 0301 のギザギザではない)

## フェンスを書くとき

- 文法は tommie-fence の `packages/<x>-fence/docs/02-cheatsheet.md` と `01-syntax.md`。
  フェンスは似ているが同じではない (番地、`board:`、注釈の種類、DIP の書き方)
- 書いたら `npm run check -- --verbose` でネットリストを出し、意図した回路と突き合わせる
- **図の配置は [electronics-drawing-skills](https://github.com/tommie-jp/electronics-drawing-skills) の流儀と点検表に従う**
  (回路図は readable-schematic、ブレッドボードは breadboard-wiring、ユニバーサル基板は perfboard-wiring、銅張り基板は copper-board、計器の画面 (scope / vna / spectrum / logic) は instrument-screen)。
  信号は左から右、電源は上・GND は下、線は箱や記号を横切らない、など。check はつながりしか見ないので、
  PNG にして点検表を 1 項目ずつ通す。既存の図を手本にするときも、先に点検表に通す
  (図のフェンスを書き込むと、`.claude/hooks/drawing-skill-reminder.sh` が Claude にこれを思い出させる)
- フェンスの 1 行目の `# … (tommie-fence の … フェンス)` は `npm run figures` が書く名札 (GitHub は言語名を出さない)。手で書かない
- 図は GitHub で先に見せる。`npm run figures` がフェンスを `<details>` (「図の元」) に畳み、画像の行をその上に置く。
  LTspice の節の結果の表も `<details>` (「結果の表」) に畳む
- 字の重なりや配線の見え方は check では分からない。`npm run render` の SVG か、
  VS Code 拡張のプレビューで見る
- Analog Discovery と NanoVNA は基板の外の機器 (`type: device`) で描き、ピンの名前で配線する
- NanoVNA の本の題は、計器の設定の下に ` ```vna ` で**見えるはずの画面** (`dut:` の理想のモデル) を
  描く。測ったら Touchstone を題のファイルの隣に置いて `data:` で重ねる (`.s2p` はコミットする)
- オシロで時間波形を見る題は、計器の設定の下に ` ```scope ` で**見えるはずの画面** (発生器の波と
  `| rc 1ms` などの操作で作る理想の波形) を描く。本文の「見るべき値」の数は `cursors:` と `measure:` で
  図にも出し、`check` の読み値を表と数で突き合わせる。測ったら WaveForms の Scope の CSV を題の
  ファイルの隣に置いて `data:` で重ねる (CSV はコミットする)

## コミットの前に

```bash
npm run toc   # 題を足した・動かしたら
npm run progress   # 題を足した・PROGRESS.md の箱を付けた・reviewed を書いたら (箱を seen に書き戻して表を書き直す)
npm run all   # 試験・lint・全題の検査 (CI と同じ)
```

- **Pico 2 のプログラム (C・MicroPython) を書いたら** `## プログラムでの確かめ` の節を置き、`tests/pico/` に期待値を足す。
  本文のコードブロックが原本で、`npm run pico:test` (`all` に入る) が取り出して PC のモデルで走らせる。
  期待値は「見るべき値」の表と同じ量 (周期・パルス幅・速度) で書く。層・道具・足し方は `tests/pico/README.md`。
  層が通っても「実機で動かしていない」の注意書きは外さない (外すのは実機で測ってから)
- **06-fpga のテストベンチ (`sim/*-tb.v`・`*-tb.cpp`) を足した・回路を直したら** `npm run fpga:sim -- <章>/NN --update` で期待値
  (`tests/fpga-sim/expected/`) を書き、本文の ```` ```text ```` の枠と同じかを見てからコミットする (`all` が全題を回して比べる)。
  組めない・本文が何通りも回す題は `tests/fpga-sim/cases.yaml` に例外を書く。足し方は `tests/fpga-sim/README.md`
- `npm run all` の最後の `parity` は、同じ題の回路図と実体配線図のネットリストを部品の組で比べる。
  等価回路・電流計の隙間などの見かけの違いは `scripts/netlist-parity-allow.json` に図の題と理由を書いて許す
- 題を目で確認したら `PROGRESS.md` の箱を `[x]` にする (`npm run progress` が front matter に `seen: <今日>` を書き戻す)。
  Claude (Fable) で確認したら front matter に `reviewed: YYYY-MM-DD` を書く。確認の後に書き換えた題は △ で出て箱が空く。
  実機で組んで測ったら、測った値を題に書いてから front matter に `measured: YYYY-MM-DD` を書く。
  冊の完成 1.0 = 必須が全部 `measured`・入門が全部 `seen`・中級が全部書けた (CONTRIBUTING.md の「完成の基準」。足りない数は PROGRESS.md の「1.0 まで」)
- `out/` (図) はコミットしない。測った値 (Touchstone・CSV) はコミットする
- コミットは conventional commits (`docs:` が中心、スクリプトは `feat:` / `fix:`)。
  マージは fast-forward のみ
- フェンスの版は `package.json` の Release の URL で固定している。上げるときは
  URL を書き換えて `npm install` し、`npm run all` が通ることを確かめる
