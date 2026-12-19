# tommie-circuit-workbook

> [!NOTE]
> AI (Claude) が書いた本で、人間の専門家の校正を受けていない。組む前に回路と数値を自分で確かめてほしい。

[English edition](en/README.md) (翻訳中。日本語が原本で、英語は訳)

ブレッドボードに組んで、計器で測って確かめる電子回路の実験帳。回路・Analog Discovery・NanoVNA・
電験三種・FPGA の 5 冊と、番外の工作がある。1 題に 1 つの回路で、回路図と実体配線図を並べ、
計器で見えるはずの画面と、測って比べる値を書いてある。

![組んで、測って、確かめる電子回路の教科書: 回路・Analog Discovery・NanoVNA と tinySA・電験三種・番外の工作・FPGA の図](images/social-card.ja.png)

## たとえば 1 題め

[1-1 LED を点ける — 抵抗で電流を決める](01-circuits/01-basics/01-led.md)。
回路図 (左) をブレッドボードに組み (右)、テスターで電圧を測って計算と比べる。

<!-- markdownlint-disable-next-line MD033 -->
<p><img src="https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/circuit/01-led.svg" alt="1-1 の回路図" height="220"> <img src="https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/01-basics/breadboard/01-led.svg" alt="1-1 のブレッドボードの実体配線図" height="220"></p>

## はじめ方

1. **そろえる物**: ブレッドボード、ジャンパ線、テスター、Analog Discovery 3
   (電源・信号発生器・オシロを兼ねる計器。[Analog Discovery の教科書](02-analog-discovery/README.md))。部品は題ごとの「部品」の表にある
2. **[回路の教科書](01-circuits/README.md) の「必須」の題を章の順に読む**。必須の 50 題で、
   回路図を読み、組み、測る流れが一通り身に付く
3. ほかの冊は、持っている計器や興味に合わせて選ぶ (下の表)

## 冊

<!-- toc:start -->

| 冊 | 内容 | 必須 | 入門 | 中級 | 発展 | 済 |
| --- | --- | --- | --- | --- | --- | --- |
| [回路の教科書](01-circuits/README.md) | 直流の基本から実用回路まで。回路図と実体配線図を並べて組む | 50 | 115 | 228 | 234 | 229 |
| [Analog Discovery の教科書](02-analog-discovery/README.md) | Analog Discovery 3 と WaveForms で DC〜10 MHz を測る | 50 | 100 | 202 | 202 | 202 |
| [NanoVNA と tinySA の教科書](03-nanovna/README.md) | LiteVNA64 で 50 kHz〜6.3 GHz を測る (NanoVNA-H4 / V2 は比較用)。治具・部品・フィルタ・アンテナ・GHz 帯。第 11 章でスペクトラムアナライザ (tinySA など) | 50 | 111 | 191 | 193 | 187 |
| [電験三種の教科書](04-denken/README.md) | 理論・機械・電力・法規の範囲を、低い電圧の実験で測って式を確かめる | 50 | 100 | 184 | 184 | 184 |
| [番外の工作](05-etc/README.md) | 4 冊の部品を組み合わせて作る工作。CPU もどき、中波ラジオの時報で動く時計、2SC1815 のミキサー、デュアルゲート FET ミキサー、ディスクリート部品と Raspberry Pi Pico 2 で作る 10BASE-T、アマチュア無線の 7 MHz の CW 受信機 | 0 | 0 | 0 | 55 | 39 |
| [FPGA の教科書](06-fpga/README.md) | 1 本の Verilog をブラウザ・Raspberry Pi Pico 2 (Soft-FPGA)・実物の FPGA で動かし、Analog Discovery 3 の Logic で測って比べる | 50 | 124 | 225 | 279 | 277 |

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

## 題の印の見方

- 題の頭 (front matter) に `measured:` の日付がある題は、作者が実機で組んで測った題。
  **無い題の数は、計算と LTspice の値で、実測ではない**
- `hwtest:` の日付がある FPGA の題は、作者が自動の実機テストで、FPGA の中の数か波形を確かめた題。
  ピンの電圧や LED の光は見ていない
- `reviewed:` は Claude (Fable) で読み直した日、`seen:` は人が目で確かめた日
- 冊ごとの進み具合は [PROGRESS.md](PROGRESS.md)。完成の基準は [CONTRIBUTING.md](CONTRIBUTING.md#完成の基準)

## 読み方

- GitHub では図が画像で先に出る。図の元のフェンス (YAML の字) は「図の元」を開くと見える。
  LTspice の節の結果の表も「結果の表」に畳んである
- 図は [tommie-fence](https://github.com/tommie-jp/tommie-fence) の Markdown フェンスで書いてある
  (回路図・実体配線図・計器の画面・グラフ)。フェンスの字の読み方は
  [YAML の書き方](https://github.com/tommie-jp/tommie-fence/blob/main/examples/yaml.ja.md)

- 部品の型番のデータシートは [部品のデータシート (リンク集)](datasheets.md)
- 標準の計器は Analog Discovery 3・LiteVNA64・tinySA Ultra ZS405、マイコンは Raspberry Pi Pico 2
  (プログラムは C / C++ が第 1、MicroPython が第 2 で併記)。一覧と使える範囲は [回路の教科書の決まり](01-circuits/rules.md) にある

## 書く人へ

題の書き方 (front matter・本文の順・部品の値・単位の書き方・1 題の長さ・回路の規模)、完成の基準、
検査とテストの方針は [CONTRIBUTING.md](CONTRIBUTING.md) にまとめた。

## ライセンス

本文と図は [CC BY 4.0](LICENSE)。借りた回路は front matter の `source` と本文の
出典に出所を書く。借りた写真は元のライセンスのままで、作者とライセンスを写真の下に書く。
フェンスを描く道具 (tommie-fence) は MIT で、このリポジトリは
その Release を使うだけ。
[tests/](tests/) の下のプログラムは [MIT](tests/LICENSE)。
