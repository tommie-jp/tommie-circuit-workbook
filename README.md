# tommie-circuit-workbook

> [!WARNING]
> この本は AI (Claude) が書いたもので、人間の専門家の校正を受けていない。
> 回路・数値・手順が間違っている可能性がある。組む前に自分で確かめてほしい。

[English edition](en/README.md) (翻訳中。日本語が原本で、英語は訳)

回路・Analog Discovery・NanoVNA・電験三種・FPGA の 5 冊と番外の工作の実験帳。回路図と実体配線図は
[tommie-fence](https://github.com/tommie-jp/tommie-fence) の Markdown フェンス
(` ```circuit ` / ` ```breadboard ` / ` ```perfboard `)、銅張り基板の寸法図は ` ```copper `、NanoVNA の画面は ` ```vna `、オシロスコープの画面は ` ```scope `、ロジックアナライザの画面は ` ```logic `、
周波数特性や特性曲線のグラフは ` ```graph ` で書く。

[![この本の図は tommie-fence で書く: 回路図・ブレッドボード・ユニバーサル基板・オシロ・NanoVNA](images/social-card.ja.png)](https://github.com/tommie-jp/tommie-fence)

標準の計器は Analog Discovery 3・LiteVNA64・tinySA Ultra ZS405、マイコンは Raspberry Pi Pico 2
(プログラムは C / C++ が第 1、MicroPython が第 2 で併記)。一覧は [回路の教科書](01-circuits/README.md) にある。

## 冊

<!-- toc:start -->

| 冊 | 内容 | 必須 | 入門 | 中級 | 発展 | 済 |
| --- | --- | --- | --- | --- | --- | --- |
| [回路の教科書](01-circuits/README.md) | 直流の基本から実用回路まで。回路図と実体配線図を並べて組む | 50 | 115 | 228 | 234 | 229 |
| [Analog Discovery の教科書](02-analog-discovery/README.md) | Analog Discovery 3 と WaveForms で DC〜10 MHz を測る | 50 | 100 | 202 | 202 | 202 |
| [NanoVNA と tinySA の教科書](03-nanovna/README.md) | LiteVNA64 で 50 kHz〜6.3 GHz を測る (NanoVNA-H4 / V2 は比較用)。治具・部品・フィルタ・アンテナ・GHz 帯。第 11 章でスペクトラムアナライザ (tinySA など) | 50 | 111 | 191 | 193 | 187 |
| [電験三種の教科書](04-denken/README.md) | 理論・機械・電力・法規の範囲を、低い電圧の実験で測って式を確かめる | 50 | 100 | 184 | 184 | 184 |
| [番外の工作](05-etc/README.md) | 4 冊の部品を組み合わせて作る工作。CPU もどき、中波ラジオの時報で動く時計、2SC1815 のミキサー、デュアルゲート FET ミキサー、ディスクリート部品と Raspberry Pi Pico 2 で作る 10BASE-T、アマチュア無線の 7 MHz の CW 受信機 | 0 | 0 | 0 | 55 | 39 |
| [FPGA の教科書](06-fpga/README.md) | 1 本の Verilog をブラウザ・Raspberry Pi Pico 2 (Soft-FPGA)・実物の FPGA で動かし、Analog Discovery 3 の Logic で測って比べる | 50 | 121 | 219 | 270 | 269 |

<!-- toc:end -->

どの冊も **必須 50 ⊂ 入門 約 100 ⊂ 中級 約 200 ⊂ 発展** の 4 段。段は入れ子で、
「必須だけ」「入門まで」「中級まで」で止めても一通りになるように並べる。
必須はちょうど 50 題。入門と中級は目安の数で、計画を書き足すうちに 1 割ほど超えてよい
(数を合わせるために題を落とさない)。

| 段 | 読者 | 置く題 |
| --- | --- | --- |
| 必須 | 初めて組む人 | 3 MHz 以下・ブレッドボード。読んだ回路をそのまま組んで測れる |
| 入門 | 必須を終えた人 | 3 MHz 以下。perfboard・2 台目の計器が加わる |
| 中級 | 回路を自分で読める人 | 周波数と基板は各冊の範囲まで |
| 発展 | 中級を終え、プログラムの道具も使う人 | 中級の回路の知識に加えて、Pico SDK のプログラム・FPGA の合成・OS や言語処理系を載せる CPU・複数の計器の組み合わせが前提になる題と、番外の工作 (05-etc) |

必須・入門・中級・発展は計画 (各冊の `plan.yaml`) の数で入れ子で数え、済 は書き終えた
題の数。各冊の README に全部の題の目次があり、書き終えた題は link になっている。

### 完成の基準

題の仕上がりは 5 段。印は題の front matter と [PROGRESS.md](PROGRESS.md) に出る。

| 段 | 条件 | 印 |
| --- | --- | --- |
| 書いた | ファイルがあり `npm run check` を通る | PROGRESS.md の「作成」✓ |
| 検査した | LTspice か算術 (FPGA は論理シミュレータ) で数を確かめた節がある。`npm run all` を通る | `## LTspice での確かめ` の節 |
| Fable で確認 | 本文・図・数を Claude (Fable) で読み直した | `reviewed: YYYY-MM-DD` |
| 目で確認 | 図を PNG にして点検表に通し、本文を人が読んだ | `seen: YYYY-MM-DD` |
| 実機で測った | 作者が組んで測り、「見るべき値」に実測を書き、計器の画面に `data:` で実測を重ねた | `measured: YYYY-MM-DD` |

冊の版は段の入れ子で決める。**1.0 = 必須 50 が全部「実機で測った」、入門が全部「目で確認」、中級が全部「書いた」**。
2.0 = 入門まで実測・中級を目で確認・発展を書いた。3.0 = 中級まで実測・発展を目で確認。
発展と番外 (05-etc) は版の条件に入れない。各冊の 1.0 に足りない数は PROGRESS.md の「1.0 まで」の欄。
`measured` の無い題の数は理論と LTspice の値で、実測ではない。測って合わなければ本文を実測に合わせ、差の理由を題に 1 行書く。

## 読み方

- 部品の型番のデータシートは [部品のデータシート (リンク集)](datasheets.md)

- GitHub では、図が画像で先に出て、その元のフェンス (YAML の字) は「図の元」の `<details>` に畳んである
  (開いたときだけ見える)。LTspice の節の結果の表も同じく畳んである。図は main に push するたびに
  [GitHub Pages](https://tommie-jp.github.io/tommie-circuit-workbook/) へ描き直して載せる
  (`.github/workflows/pages.yml`)。push の直後の数分は前の図が出る
- GitHub はフェンスの言語名を出さないので、各フェンスの 1 行目に `# 回路図 (tommie-fence の circuit フェンス)` の
  ようなコメントを置く。画像の行と同じく `npm run figures` が書くので、手で書かない (図とプレビューには出ない)
- 書きながら図を見るには VS Code 拡張 tommie-fence
  ([Release](https://github.com/tommie-jp/tommie-fence/releases) の `.vsix`) を入れて
  Markdown のプレビューを開く (プレビューでは画像の行を `.vscode/hide-github-figures.css` で隠し、
  畳んだ `<details>` を開いて拡張の描いた図を見せる)
- フェンスの字は YAML。読み方・直し方の要点は
  [YAML の書き方](https://github.com/tommie-jp/tommie-fence/blob/main/examples/yaml.ja.md)
- 手元で SVG に書き出すなら `npm ci && npm run render` (`out/` に出る。コミットしない)

## 書き方

1 題 1 ファイル。置き場は `<NN-冊>/<NN-章>/<NN-題>.md` (冊・章・題の番号は 2 桁、
名前は英小文字とハイフン)。頭に front matter を書き、本文の最初の見出しは
`# <id> <title>` にする。

```yaml
---
book: circuits          # circuits / analog-discovery / nanovna / denken / fpga (置き場の冊から番号を除いた名前)
chapter: 1              # 置き場の章の番号
id: 1-1                 # 章-番号 (ファイル名の番号と同じ)
title: LED を点ける — 抵抗で電流を決める
tier: 50                # 50 = 必須 / 100 = 入門 / 200 = 中級 / 300 = 発展
source: 自作            # 出典。借りた回路なら出所 (例: Lessons in Electric Circuits Vol. VI ch.5)
board: BB               # 任意。BB = ブレッドボード / PF = perfboard / CB = 銅張り基板 (copper board) / — = 基板なし
device: LV64            # nanovna は必須 (LV64 標準 / H4・V2 は歴史的)。analog-discovery は AD3 でしかできない題だけ AD3
era: 古                 # circuits だけ、任意。古 = 知っておきたい古典 / 今 = 今の定番 / 古/今
tools: [AD, VNA]        # 任意。2 つの計器を両方使う題
scale: large            # 任意。中級・発展 (tier: 200 / 300) で、回路の規模が上限を超える題。目次に「中級 (大規模)」などと出る
seen: 2026-11-01        # 任意。人が目で確認した日。進捗の表 (PROGRESS.md) の「目で確認」
reviewed: 2026-11-01    # 任意。Claude (Fable) で確認した日。同「Fable で確認」
measured: 2026-11-02    # 任意。作者が実機で組んで測った日。同「実測」。測った値を題に書いてから手で書く (上の「完成の基準」)
---
```

本文は **説明 → 回路図 (circuit) → 実体配線図 (breadboard / perfboard)・銅張り基板の寸法図 (copper) →
計器の設定 (NanoVNA の本は画面の図 `vna`、オシロで波形を見る題は `scope` も) → 見るべき値
(計算した特性は `graph` のグラフも) → 出典** の順。部品の表は `## 部品` の節に置く (見出しを「部品表」にしない。2026-11-04 にそろえた)。

**フェンスで描ける部品は [部品ギャラリー](https://github.com/tommie-jp/tommie-fence/blob/main/examples/parts-gallery.ja.md) で図で見られる。**
ブレッドボード・ユニバーサル基板・回路図の 3 つで、部品の種類と型番 (ピンの名前の付いた IC・トランジスタ・機器) が全部並ぶ。
題に使う部品を選ぶときや、型番のピンの並びを確かめるときに引く。

**出典には URL を付ける。** 名指しした出所 (データシート・特許・法令・規格・教科書) はその語に Markdown リンクを埋め込む。
「自作。」だけの題は、その下に `参考: [題名](URL)、…` の 1 行を足す (部品のデータシートは `datasheets.md` の確認済みの URL、
解説は Wikipedia の日本語版を優先、無ければ英語版)。URL は書く前に開いて実在を確かめる (思い出しで書かない)。
機械取得を断る (403) 先や 404 は付けず、別の資料を探す。関係する資料が本当に無ければ付けない。

**どの題にも、特に理由がなければ次の 3 つを入れる** (読んだ回路をそのまま組んで、計器で確かめられるように):

- **実体配線図** — 基板の範囲 (各冊の README) に収まればブレッドボード、超えれば perfboard か copper
- **Analog Discovery 3** — 基板の外の機器 (`type: device`) で描き、電源 (Supplies) と信号 (Wavegen) とオシロ (Scope) の線をピンの名前で配線する
- **オシロスコープの図** (`scope`) — 計器の設定の下に、見えるはずの波形。「見るべき値」は `cursors:` と `measure:` で図にも出す

入れないときは、その理由を題に 1 行書く。理由になるのは次のときだけ:

| 入れないもの | 理由になること |
| --- | --- |
| 実体配線図 | 組まない題 (計算・理論だけ)。商用電源に繋ぐ回路。どの基板の範囲にも収まらない回路 |
| Analog Discovery 3 | 計器の範囲の外 (10 MHz を超える信号、S パラメータは VNA、スペクトルは tinySA)。組まない題。電源装置そのものが題材の題 (01-circuits の第 13 章。定電圧・定電流の切り替わりは電源装置そのものの振る舞いなので電源装置で行い、出力は AD3 の Scope で見る) |
| オシロの図 | 時間で変わらない量 (直流の電圧・電流・抵抗) だけを見る題。10 MHz を超えてオシロで見えない題 (spectrum か vna の図にする)。S パラメータを見る題 (vna の図)。見る物が周波数の成分・0 か 1 かと順序・周波数特性で、時間波形より別の画面のほうが読める題 (spectrum・logic・graph の図にする)。組まない題 |
| どれも | 前の題と同じ基板をそのまま使い、プログラムや測り方だけを足す題、または前の題の回路をそのまま別の基板に組み直す題 (分けた題の後ろ側)。前の題の図を指して、同じ図を再掲しない |

**段と周波数**: 必須・入門の題は、回路が働く周波数を **3 MHz 以下**に絞る (ブレッドボードの範囲と
Analog Discovery 3 のオシロの帯域の内側で、組んだとおりに測れる)。3 MHz を超える題は中級に置く。
必須・入門に置くときは、超える理由を題に 1 行書く (FM 放送帯が題材で銅張り基板に組む、など)。
NanoVNA の冊は測る帯域が題材なので、この絞りを課さない。手順は `.claude/skills/workbook-writing/SKILL.md`。

**回路の規模**: どの段の題も、1 題で新しく組むのは full のブレッドボード 2 枚 (5×7 cm のユニバーサル基板なら 3 枚)・
IC 6 個・基板の間の信号 12 本まで。加えて、新しい原理が 1 つあること、動かないとき基板 1 枚に原因を絞る手順が書けること、
作者が実機で組む見込みがあること。超える回路は教科書に置かず、保守しない参考回路として [`archive/`](archive/README.md) に置く。
数え方と例外の表は `.claude/skills/workbook-writing/SKILL.md` の 1。

**1 題の長さ**: 本文の字数 (フェンスの外の字で、空白を除く) は、必須・入門で **5,000 字**、
中級で **8,000 字**、発展で **12,000 字**まで (行で数えるなら必須・入門で 300 行が目安)。
1 回の実験で読み切れる長さにするため。超えるなら題を分ける (作る回路と、それを測る・応用する題、など)。
長いコードや、前の題と同じ Verilog・回路の再掲は、前の題を指して載せない。
`npm run audit` が超えた題を言う (言うだけで落とさない)。

**単位の書き方** (本文・表・見出し。` ```fence ` の中の値は各フェンスの綴りに従う):

- **数と単位の間は半角の空白を 1 つ** (`10 kΩ`・`100 kHz`・`5 V`・`25 °C`・`−30 dBm`)。`10kΩ` と詰めない
- 接頭辞のマイクロは **µ (U+00B5)** で書く (`µs`・`µF`)。`μ` (ギリシャ文字、U+03BC) と `u` は使わない。
  時間は `µs` (`us` と書かない。Verilog の `` `timescale `` など、コードの中は別)
- オームは **Ω (U+03A9)**。温度は **`°C`** (`℃` を使わない)。マイナスは **−** (U+2212) で書く
- **ピークの書き方**: ピーク・ツー・ピークは `Vpp` (`V<sub>pp</sub>` と書かない)。ピーク値 (振幅) は
  **`V<sub>p</sub>`** (`1 V (peak)`・`1 V peak` と書かない)。実効値は `V<sub>rms</sub>` か「実効値」。
  表の見出しには「振幅 (0-peak)」のように書いてよい
- **スペクトラムの縦軸は dBm** (50 Ω の電力。`spectrum` フェンスは `unit: dBm`)。dBV にしてよいのは、
  dBV そのものを教える題と、`dBV/Pa` のような単位の一部だけ (手順は `.claude/skills/workbook-writing/SKILL.md`)

**用語の統一**: 「ひずみ」は漢字で書く (歪み・歪み率)。「センサー」は長音を付ける。
計器の信号源は「信号発生器」(AD3 の Wavegen、NanoVNA の出力など)、回路として発振するものは「発振回路」と書き分け、
「発振器」は部品としての発振子 (水晶発振器など) に使う。

回路例の電源は**既定で 5 V** にする。必要があれば 9 V や 12 V にする。5 V は
USB アダプタやモバイルバッテリー、単 3 電池 3 本で用意できて簡単だから。
電流の少ない回路でモバイルバッテリーの出力が止まるときは、[01-circuits 5-18](01-circuits/05-power-supplies/18-powerbank-keepalive.md) を見る。
両電源が要る題は **±5 V** (Analog Discovery の Supplies)。5 V で成り立たない題
(リレーやモータの定格、トランスの 12 V AC アダプタ、レギュレータや降圧の入力など) は、
部品表の電源の行に**理由を書く** (例: 「12 V — リレーのコイル電圧」)。理由の無い 9 V は使わない。

**AD3 の Supplies で出せる電力**: USB 給電の AD3 は、本体 (計器を動かさないで約 700 mA・約 3.5 W) と
Supplies を合わせて USB 全体で 5.5 W まで使える。5 V の AUX 電源 (3.1 A 以上) を挿せば各レール 800 mA・2.4 W まで
([Analog Discovery 3 Reference Manual](https://www.farnell.com/datasheets/4376826.pdf) の Power Supplies の節)。
計器を動かすと本体の消費が増えるので、この教科書では **USB 給電の Supplies は 2 レール合わせて 1 W (5 V で 200 mA) まで**
を目安にする (目安)。それを超える題は AUX 電源を挿すか、別の電源 (USB の AC アダプタ・安定化電源) にして部品表に理由を書く。
モータ・リレー・ソレノイド・サーボのように逆起電力や突入電流のある負荷は、電力が目安に収まっても別の電源にしてよい
(AD3 を守るため。理由を書く)。「各レール 50 mA・USB 給電で 250 mW」は旧機種 AD2 の値で、AD3 には当てはまらない。

**部品の値は E24** から選ぶ。コンデンサとインダクタは E12 に入る値を優先する (電解は E6)。
系列に無い値は E24 の 2 本の直列か並列で作ってよく、そのときは部品表に
「R1 400 Ω — 200 Ω を 2 本直列」のように書き、ブレッドボード図・基板図には実物の 2 本を描く。
どちらでも作れない値は最寄りの E24 に丸め、期待値を丸めた値で計算し直す。可変抵抗は市販の値
(B5K など) でよい。等価回路・寄生分の図は題か本文に「等価回路」と書き、手巻きのコイルは
部品表に巻き数と線径を書く。読者が買える部品で組めるようにするため
(流儀の本体は [electronics-drawing-skills](https://github.com/tommie-jp/electronics-drawing-skills) の readable-schematic §1 #13)。

各冊の題の計画は `plan.yaml` (1 行 1 題: `id` `tier` `title` と印)。題を書くときは
計画の `id` と `title` と `tier` をそのまま front matter に写す。題を書き換えたら
`plan.yaml` も直す (計画が目次の元。ずれると `check` が言う)。

## 検査

```bash
# WSL2 の bash
npm ci
npm run all    # 試験・Markdown の lint・全題の検査 (CI と同じ)
npm run toc    # 題を足したら目次を書き直す (README の印の間だけ)
npm run progress   # 題を足した・PROGRESS.md の箱を付けた・reviewed を書いたら。箱を題の seen に書き戻してから表を書き直す
npm run figures   # フェンスを足した・消した・動かしたら、GitHub で見せる画像の行を書き直す (フェンスを <details> に畳み、画像の行をその上に置く)
npm run check -- --verbose   # ネットリストも出す。意図した回路と突き合わせる
```

`check` は置き場と front matter の食い違い、フェンス名の書き間違い、フェンスの
読めない行、`plan.yaml` とのずれ (計画に無い題、違う title や tier)、古い目次、
フェンスの並びと合わない画像の行で落ちる。画像の行 (Pages の図を指す `![…](https://tommie-jp.github.io/…)`) は
`npm run figures` が書くので手で直さない。ERC (つながっていないピンなど) は出すだけで落とさない。

進捗は [PROGRESS.md](PROGRESS.md) (1 行 1 題。作成はファイルの有無、目で確認は箱、Fable で確認と実測は front matter の
`reviewed` `measured` の日付。冊ごとの「1.0 まで」は「完成の基準」に足りない数)。**目で確認したら箱を `[x]` にして** (括弧の中に x を打つ) `npm run progress` を回すと、
題の front matter に `seen: <今日>` が入る。確認した日より後に題を書き換えると △ になり箱が空く (git の commit の日で見る)。
箱以外は `npm run progress` が書くので手で直さない。

## テストの方針

教科書の「正しさ」を機械で確かめる層を、**題に書いた量と同じ量で突き合わせる**形にそろえている。
どの層も実機の置き換えではなく、実機に持っていく前に間違いを落とす道具である。
通っても「実機で動かしていない」の注意書きは外さない (外すのは実機で測ってから)。

| 何を確かめるか | 道具 | 実行 | 題に残す節 |
| --- | --- | --- | --- |
| 置き場・front matter・フェンスの読み・計画とのずれ | `scripts/check.mjs` | `npm run check` (`all`) | — |
| 回路図と実体配線図のつながりの一致 | `scripts/netlist-parity.mjs` | `npm run parity` (`all`) | — |
| 図の崩れ (部品の重なり・線が胴を通る・十字・名札の衝突) が増えていないか | `scripts/fence-check.mjs` (tommie-fence の `fence-check`) | `npm run check` (`all`)。公開側の monorepo が隣に無ければ飛ばす | — |
| アナログ回路の数 | LTspice (または算術) | 手元 | `## LTspice での確かめ` |
| Verilog | iverilog・Verilator・Yosys・cocotb | 手元 | `## シミュレーションでの確かめ` |
| Pico 2 のプログラム (C・MicroPython) | SDK のモック・`machine` のスタブ・PIO エミュレータ (`tests/pico/`) | `npm run pico:test` (`all`) | `## プログラムでの確かめ` |
| 同じ C を `.uf2` にして RP2350 エミュレータ (picoemu) で動かす | Docker (`wb-pico-sdk`・`wb-picoemu`) | `npm run pico` (Pico の CI) | 同上 |
| 電圧・電流・実時間・外部部品 | 実機 + Analog Discovery 3 | 手 | 「測って書く」の列 |

- 期待値は、題の「見るべき値」の表の数と同じ量 (周期・パルス幅・周波数・並び) で書く。レジスタの値にしない
- 確かめていない物は節に書く。「対象外」は見出しに `(対象外)` と理由を付ける
- `npm run audit` が、節のある題・対象外の題・未確認の題を数える (言うだけで落とさない)
- 図の崩れは基準 `fence-check.json` に**無い件だけ**を落とす。図を直して件が消えたら `npm run fence-check -- --write` で基準から消す
  (基準は減るだけ)。わざと残す件は `fence-check-allow.json` に理由をつけて書く
- Pico 2 のテストの足し方は [tests/pico/README.md](tests/pico/README.md)

## ライセンス

本文と図は [CC BY 4.0](LICENSE)。借りた回路は front matter の `source` と本文の
出典に出所を書く。借りた写真は元のライセンスのままで、作者とライセンスを写真の下に書く。
フェンスを描く道具 (tommie-fence) は MIT で、このリポジトリは
その Release を使うだけ。
