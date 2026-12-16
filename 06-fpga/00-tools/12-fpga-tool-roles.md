---
book: fpga
chapter: 0
id: 0-12
title: FPGA の道具の役割 — Yosys・nextpnr・gowin_pack・openFPGALoader は何をするか
tier: 100
source: 自作
board: —
---

# 0-12 FPGA の道具の役割 — Yosys・nextpnr・gowin_pack・openFPGALoader は何をするか

Verilog を書いてから FPGA の LED が光るまでに、名前の違う道具がいくつも出てくる。
この題では、それぞれが**何を受け取り、何を決め、何を知らないか**を並べる。
役割が分かると、エラーが出たときに「どの道具の話か」「どのファイルを見るか」がすぐ決まる。

打ち方は 0-10 (ボード無し) と 8-4 (書き込みまで)、道具の入れ方は 8-3 の手順 2 にある。先にこの題だけ読んでよい。

この題は実体配線図と Analog Discovery 3 の図を付けない。組む物が無く、道具の仕事を並べて読むだけの題だから。

## 道具は 2 組ある

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/00-tools/plantuml/12-fpga-tool-roles.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 上は正しいかを確かめる道具、下は FPGA に載せる道具

rectangle "Verilog" as V #FFF8E1
rectangle "Verilator・Icarus Verilog\n回路の動きを PC で計算する" as SIM #F3E5F5
rectangle "GTKWave・Surfer\n波形を見る" as W #F3E5F5
rectangle "Yosys\n部品に直す (合成)" as Y #E8F0FE
rectangle "nextpnr\n場所と配線を決める\n(配置配線)" as N #E8F0FE
rectangle "gowin_pack\n0 と 1 の並びに直す" as P #E8F0FE
rectangle "openFPGALoader\nFPGA に送る" as L #E8F0FE
rectangle "制約ファイル (.cst)\nピンの番号" as C #FFF8E1
rectangle "FPGA" as F #E6F4EA

V --> SIM
SIM --> W : .vcd
V --> Y
Y --> N : .json
C --> N
N --> P : .json
P --> L : .fs
L --> F
@enduml
```

</details>

- **確かめる道具**は、回路が思ったとおりに動くかを PC の中で計算する。FPGA の機種は関係ない
- **載せる道具**は、Verilog を 1 つの機種に合わせて作り変え、FPGA に送る。回路が正しいかは見ない。間違った回路も、間違ったまま載る

だから順番は、確かめてから載せる。FPGA に載せたあとは、中の信号がピンに出した分しか見えない (0-1)。

## 載せる道具 4 つ

| 道具 | 段 | 決めること | 知らないこと |
| --- | --- | --- | --- |
| Yosys | 合成 | どの部品 (LUT・FF・ブロック RAM など) を何個使い、どうつなぐか | ピンの番号、部品を置く場所、配線の遅れ |
| nextpnr | 配置配線 | 各部品を FPGA の中のどこに置き、どの配線を通すか | Verilog。受け取るのは部品とつなぎ方だけ |
| gowin_pack | ビットストリーム作り | 決まった場所と配線を表す 0 と 1 の並び | 回路の意味、間に合うかどうか |
| openFPGALoader | 書き込み | ボードの USB の口を通して、どう送るか | 回路の中身 |

建物にたとえると、Yosys が部屋の数とつながりを決め、nextpnr が敷地のどこに建てて廊下をどう通すかを決める。
gowin_pack は決まった図面を工事の指示書に書き直し、openFPGALoader はそれを現場へ届ける。

### Yosys — Verilog を部品に直す

Yosys は合成の道具。`synth_gowin` は「Gowin の FPGA にある部品だけで作る」という指定である。
0-10 の全加算器を通すと、`sum` と `cout` の式は 3 入力の LUT 1 個ずつになった。

| 出力 | 元の式 | Yosys が作った部品 | 中の表 (a・b・cin が 111 → 000 の順) |
| --- | --- | --- | --- |
| `sum` | 3 つの XOR | LUT3 | `10010110` |
| `cout` | 2 つ以上が 1 | LUT3 | `11101000` |

表は真理値表そのものだ。ゲートの記号は、ここで消える。使わない信号や、同じ働きの回路もここで消える (8-23)。

### nextpnr — 置く場所と配線を決める

nextpnr は配置配線 (place and route、略して PnR) の道具。特定のメーカーに寄らない道具として作られていて、FPGA の系列ごとに別の実行ファイルがある。
Gowin の FPGA は `nextpnr-himbaechel` が受け持つ。Himbächel は、大きい FPGA も扱えるようにした nextpnr の中の仕組みの名前で、Gowin だけの物ではない。

nextpnr の仕事は 4 つある。

1. **制約ファイルを読む。** `led_n[0]` を 15 番ピンに、といった人の指定を守る (8-5)
2. **配置する。** 0-10 の `sum` の LUT は `X1Y48/LUT5` に、`cout` の LUT は `X1Y48/LUT1` に置かれた。X と Y は FPGA の中の番地である
3. **配線する。** 置いた部品の間を、FPGA に最初からある配線とスイッチでつなぐ
4. **速さを見積もる。** 部品と配線の遅れを足し、最高の周波数 (`Max frequency`) を出す。`--freq` で渡した目標に届かないと FAIL になる (9-3)

置き場所は乱数を使って探す。そのため `--seed` を変えると、同じ回路でも場所と最高の周波数が変わる (8-21)。

### gowin_pack — FPGA が読める形に直す

FPGA の中の LUT の表と配線のスイッチは、どれも 0 か 1 の設定で決まる。その全部を並べたものが**ビットストリーム** (`.fs`) である。
gowin_pack は、nextpnr が決めた場所と配線を、この並びに直す。何かを選んだり良くしたりはしない。

どのビットがどのスイッチに当たるかは、**Apicula** というプロジェクトが調べた。メーカーの道具のファイルを読み解いたり、回路を少しずつ変えて出力の違いを見たりして突き止めた物だ。
nextpnr が使う Gowin の部品と配線の情報も、ここから来ている。だから **nextpnr と gowin_pack は、同じ日の版にそろえる** (8-3)。

### openFPGALoader — FPGA に送る

ボードの USB の口には、FPGA とは別の小さな IC が付いていて、USB と FPGA の書き込みの口 (JTAG) の間を取り持つ。
openFPGALoader は、ボードの名前 (`-b tangnano20k`) からこの IC との話し方を選び、`.fs` を送る。WSL2 から送るときは、先に usbipd でボードの USB を WSL2 に渡す (8-3)。

送り先は 2 つある。何も付けなければ FPGA の中の SRAM で、電源を切ると消える。`-f` を付けるとフラッシュで、電源を切っても残る (8-12)。

## 確かめる道具

| 道具 | 役割 | 出てくる題 |
| --- | --- | --- |
| Verilator | Verilog を C++ に直して速く回す。`--lint-only` で書き間違いも探す。Soft-FPGA の中身もこれ | 0-7・3-1 |
| Icarus Verilog (`iverilog`) | Verilog をそのまま読んで動かす。決まっていない値 `x` を追える | 3-6・3-11 |
| GTKWave・Surfer | 波形のファイル (`.vcd`) を開いて見る。自分では何も計算しない | 0-6 |
| cocotb | 試験を Python で書くための枠組み。計算するのは Verilator か Icarus Verilog | 3-7 |

Yosys にも、確かめる側の仕事がある。3-15 では、合成ではなく証明に使う。

## まとめて入れる物と、メーカーの道具

- **OSS CAD Suite** は道具の名前ではなく、上の道具の多くを 1 つにまとめた包みである。Yosys も nextpnr も gowin_pack も openFPGALoader も入っている
- **Gowin EDA** は、FPGA のメーカーの道具。合成からビットストリームまでを 1 つで受け持つ。この本の道具との比べ方は 8-18
- **LiteX** は、CPU・メモリ・UART などを並べた回路の Verilog を**作る**道具 (8-27)。作った後は、同じ Yosys と nextpnr に渡す
- **gowin_pll** は、PLL に入れる分周と逓倍の値を計算する小さな道具 (8-10)。Apicula に付いている

## 見るべき値 — エラーはどの道具が言ったか

0-10 の回路とファイルをわざと壊して、出たエラーを並べた。**前の段が通っていれば、そこまでのファイルは疑わなくてよい。**

| エラーの文 | 言った道具 | 壊した所と、直す所 |
| --- | --- | --- |
| `fa_top.v:11: ERROR: syntax error, unexpected TOK_WIRE, …` | Yosys | 10 行目の `;` を消した。Verilog の、言われた行か 1 つ前の行 |
| ``ERROR: Module `\half_adder' referenced in module `\full_adder' … is not part of the design.`` | Yosys | `half_adder` を渡さなかった。`read_verilog` に並べるファイル |
| `ERROR: Unconstrained IO:led_n_OBUF_O_1` | nextpnr | 制約ファイルの `led_n[0]` を `led[0]` に変えた。`.cst` の信号の名前 |
| `ERROR: Pin 99 not found (pin# style)` | nextpnr | 無いピンの番号を書いた。`.cst` の番号 |
| `ERROR: For the GW2A series you need to specify --vopt family=…` | nextpnr | `--vopt family` を付けなかった。打ったコマンド |
| `ERROR: Max frequency for clock … (FAIL at 300.00 MHz)` | nextpnr | 9-3 の回路に無理な目標を渡した。回路の作りか、クロックの速さ |
| `The netlist was generated for chip GW2A-18C, but chip GW2A-18 is specified …` | gowin_pack | `-d` の名前を変えた。nextpnr に渡した系列と同じにする |

エラーが 1 つも出ずに LED が思ったとおりに光らないときは、どの道具もそれを教えてくれない。確かめる道具に戻り、シミュレーションで動きを見る。

## シミュレーションでの確かめ

0-10 の `sim/10-open-synthesis.v` と `sim/10-open-synthesis-20k.cst` を、Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) に通した (2026-12-17)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| `sum` と `cout` の LUT の表 | `10010110`・`11101000` | `fa_top.json` の `INIT` が同じ | 合った |
| LUT の置き場所 | `X1Y48/LUT5`・`X1Y48/LUT1` | `pnr.json` の `NEXTPNR_BEL` が同じ | 合った |
| エラーの文 (9-3 の FAIL を除く 6 つ) | 上の表 | 1 つずつ壊して同じ文 | 合った |
| 9-3 の FAIL の文 | 上の表 | 9-3 で確かめた文を引いた | — |

書き込み (openFPGALoader) はこの題では動かしていない。

## 出典

自作。各道具の役割は、次のページで読んだ (2026-12-17)。

- [Yosys](https://github.com/YosysHQ/yosys)・[nextpnr](https://github.com/YosysHQ/nextpnr) の README と、nextpnr の [Himbächel の説明](https://github.com/YosysHQ/nextpnr/blob/master/docs/himbaechel.md)
- [Apicula](https://github.com/YosysHQ/apicula) (gowin_pack・gowin_pll)・[openFPGALoader](https://github.com/trabucayre/openFPGALoader)・[OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) の README
- [Verilator](https://verilator.org)・[Icarus Verilog](https://steveicarus.github.io/iverilog/)・[GTKWave](https://gtkwave.github.io/gtkwave/)
