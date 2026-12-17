---
book: fpga
chapter: 3
id: 3-10
title: カバレッジ — 試していない行を見つける
tier: 200
source: 自作
board: —
device: SIM
hwtest: 2026-12-17
---

# 3-10 カバレッジ — 試していない行を見つける

テストベンチが PASS を言っても、それは「試した入力では違わなかった」という意味でしかない (3-9)。
回路のどこを試して、どこを試していないかは、PASS の字からは分からない。
シミュレータに **回路のどの行を何回通ったか** を数えさせると、試していない行が見える。これを **カバレッジ** (coverage、網羅率) と呼ぶ。

この題では、4 ビットの小さな ALU (算術論理演算器) を、足し算と引き算だけで試すテストベンチで動かし、
Verilator のカバレッジで AND と OR の行を一度も通っていないことを見つける。そこに隠れた間違いを、試す op を増やして見つける。

この題は組まない題で、実体配線図と Analog Discovery 3 は付けない。PC の中だけで動かす (`device: SIM`)。

## 説明

- Verilator は `--coverage` を付けて作ると、2 種類を数える。**行カバレッジ** (その行や `case` の枝を何回通ったか) と、
  **トグル・カバレッジ** (各ビットが 0 → 1、1 → 0 に何回変わったか)
- テストベンチの最後に `VerilatedCov::write("coverage.dat")` を呼ぶと、数えた結果がファイルに出る
- `verilator_coverage --annotate <出力のフォルダ> coverage.dat` は、Verilog の各行の頭に回数を付けた写しを作る。
  `--annotate-min 1` を付けると、1 回でも通っていれば通ったと数える。頭の印は、`%` が一度も通らない行、`~` が一部だけ通った行 (トグルの点の一部が 0 回)
- カバレッジは **試していない所を教える** だけだ。通った行の答えが合っているかは、3-3 の参照モデルと比べないと分からない
- 100 % を目指すより、残った穴を 1 つずつ読んで「試す」か「試さなくてよい理由を書く」かを決める

## 流れの図

図 1 は、カバレッジを取る流れだ。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/plantuml/10-coverage.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 --coverage で作り、走らせて数え、行ごとの回数を読む

rectangle "alu4.v\ntb_cov.cpp" as SRC #FFF8E1
rectangle "verilator\n--coverage --build" as BUILD
rectangle "./obj_dir/Valu4 2\n(参照モデルと比べる)" as RUN #E6F4EA
rectangle "coverage.dat" as DAT
rectangle "verilator_coverage\n--annotate" as ANN
rectangle "行ごとの回数\n(% は一度も通らない)" as OUT #E6F4EA

SRC --> BUILD
BUILD --> RUN
RUN --> DAT
DAT --> ANN
ANN --> OUT
@enduml
```

</details>

## Verilog

```verilog
// alu4.v
module alu4 (
    input  wire [1:0] op,      // 0: 足す 1: 引く 2: AND 3: OR
    input  wire [3:0] a,
    input  wire [3:0] b,
    output reg  [3:0] y,
    output reg        zero
);
    always @* begin
        case (op)
            2'd0:    y = a + b;
            2'd1:    y = a - b;
            2'd2:    y = a & b;
            default: y = a | b;
        endcase
        zero = (y == 4'd0);
    end
endmodule
```

間違えた回路も用意した。OR の行を XOR と書いた。

```text
-            default: y = a | b;
+            default: y = a ^ b;   // OR のつもりが XOR
```

## テストベンチ

全体は `sim/10-coverage-tb.cpp`。試す op の数を引数で選べるようにし、a と b は 16 × 16 の全部を流す (3-4)。

```cpp
// tb_cov.cpp (抜き出し)
const int nop = argc > 1 ? std::atoi(argv[1]) : 4;    // 2 なら足す・引くだけ
Verilated::commandArgs(argc, argv);
for (int a = 0; a < 16; a++) {
    for (int b = 0; b < 16; b++) {
        for (int op = 0; op < nop; op++) {
            top.op = op;
            top.a = a;
            top.b = b;
            top.eval();
            const int y = model(op, a, b);                 // 参照モデル
            const bool ng = top.y != y || top.zero != (y == 0);
            if (ng) errors++;
            tried++;
        }
    }
}
std::printf("op %d 種類・%d 通りで不一致 %d 件\n", nop, tried, errors);
VerilatedCov::write("coverage.dat");          // 通った行と、変わったビットの回数
```

- `model()` は C++ の `switch` で 4 つの op を計算する参照モデル (全体は sim/ のファイル)
- a = 5・b = 3 と a = 12・b = 10 の行を `trace.txt` に書く。図 2 に使った

## 動かす

```bash
# WSL2 の bash
verilator --lint-only -Wall alu4.v
verilator -Wall --cc --exe --build --coverage alu4.v tb_cov.cpp
./obj_dir/Valu4 2 ; echo "終了コード $?"         # 足す・引くだけ
verilator_coverage --annotate-min 1 --annotate ann coverage.dat
```

lint は警告なし (ファイル名が module 名と違うと出る `DECLFILENAME` は除く。3-8) で通った。
足し算と引き算だけの試験は、正しい回路で PASS した。

```text
op 2 種類・512 通りで不一致 0 件
Total coverage (8/12) 66.00%
See lines with '%00' in ann
```

`ann/alu4.v` の中ほどは次のとおりだった (頭の 6 桁が回数)。

```text
~000256     input  wire [1:0] op,      // 0: 足す 1: 引く 2: AND 3: OR
~000008     input  wire [3:0] a,
 000128     input  wire [3:0] b,
 000127     output reg  [3:0] y,
 000030     output reg        zero
        );
 000513     always @* begin
 000513         case (op)
 000257             2'd0:    y = a + b;
 000256             2'd1:    y = a - b;
%000000             2'd2:    y = a & b;
%000000             default: y = a | b;
```

- AND と OR の行は **一度も通っていない** (`%000000`)。PASS の字からは分からなかった穴だ
- `op` の行の `~` は、`op[1]` が一度も 1 にならなかったことを言う。`--annotate-points` を付けると点ごとに出て、
  `op[1]:0->1` と `op[1]:1->0` が 0 回だった
- `a` の行の `~` は、`a[3]:1->0` が 0 回のため。a を 0 から 15 へ 1 回だけ数え上げるので、`a[3]` は 8 で 1 になったまま落ちない
- `Total coverage (8/12)` の 12 は、カバレッジの点を持つ行の数。通らない点が 1 つでもある行は数えない。12 行のうち 4 行に穴がある
- 足す行が 257 回なのは、Verilator が始めに 1 回 `always @*` を評価するため (`always @*` の行も 513 回)

### 穴に隠れていた間違い

間違えた回路 (OR を XOR) に、同じ 2 種類の試験を流すと、**PASS した** (不一致 0 件、終了コード 0)。
XOR の行を通らないのだから、間違いに気づけない。カバレッジが「OR の行は試していない」と言ったので、試す op を 4 種類に増やす。

```bash
# WSL2 の bash
./obj_dir/Valu4 4 ; echo "終了コード $?"
```

| 回路 | `Valu4 2` | `Valu4 4` |
| --- | --- | --- |
| 正しい | 512 通りで 0 件・終了コード 0 | 1,024 通りで 0 件・終了コード 0 |
| 間違い (XOR) | 512 通りで 0 件・終了コード 0 (見落とす) | 1,024 通りで **175 件**・終了コード 1 |

175 件は、a と b に共通の 1 のビットがある組 (OR と XOR が違う組) の数だ。各ビットで「両方 1」以外の 3 通りなら一致するので、
一致する組は 3<sup>4</sup> = 81、違う組は 256 − 81 = 175 になる (計算値。実行結果と一致)。

正しい回路の 4 種類の試験のカバレッジは次のとおりだった。

```text
op 4 種類・1024 通りで不一致 0 件
Total coverage (11/12) 91.00%
```

残った 1 行は `a` の行で、`a[3]:1->0` が 0 回のままだ。`alu4` は組み合わせ回路で、前の値を覚えないので、
`a[3]` が 1 から 0 に「変わること」は答えに影響しない。全部の値 (0〜15) は通っているので、この穴は試さなくてよいと決め、その理由をここに書いておく。
カウンタのような順序回路なら、1 から 0 に戻る所 (桁あふれ) が間違いやすい所なので、トグルの穴を埋める。

## 計器の設定

組まない題なので、計器は使わない。間違えた回路に 4 種類の試験を流したときの、a = 5・b = 3 と a = 12・b = 10 の 8 通りを、
ロジックアナライザの画面と同じ形の図 2 に描く。`trace.txt` から作った計算の図で、実機で測った波形ではない。
入力を変えた 1 回を 1 ms と見なして並べた (`ng` はテストベンチの判定)。カーソル X1 と X2 は op = 3 (OR) の 2 回の真ん中に置いた。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/03-simulation/logic/10-coverage.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 OR を XOR と書いた alu4。op=3 のときだけ ng (2 種類の試験では通らない所)
device: generic
window: 8ms
axis: ms
signals:
  op0: pattern 01010101 bit 1ms
  op1: pattern 00110011 bit 1ms
  a0: pattern 11110000 bit 1ms
  a1: pattern 00000000 bit 1ms
  a2: pattern 11111111 bit 1ms
  a3: pattern 00001111 bit 1ms
  b0: pattern 11110000 bit 1ms
  b1: pattern 11111111 bit 1ms
  b2: pattern 00000000 bit 1ms
  b3: pattern 00001111 bit 1ms
  y0: pattern 00100000 bit 1ms
  y1: pattern 01011101 bit 1ms
  y2: pattern 00011001 bit 1ms
  y3: pattern 10000010 bit 1ms
  ng: pattern 00010001 bit 1ms
buses:
  op: op1 op0 dec
  a: a3..a0 hex
  b: b3..b0 hex
  y: y3..y0 hex
cursors: [3.5ms, 7.5ms]
```

</details>

## 見るべき値

| 時刻 | op | a | b | y (間違えた回路) | 正しい y | ng |
| --- | --- | --- | --- | --- | --- | --- |
| 0.5 ms | 0 (足す) | 0x5 | 0x3 | 0x8 | 0x8 | 0 |
| 2.5 ms | 2 (AND) | 0x5 | 0x3 | 0x1 | 0x1 | 0 |
| 3.5 ms (X1) | 3 (OR) | 0x5 | 0x3 | 0x6 | 0x7 | **1** |
| 7.5 ms (X2) | 3 (OR) | 0xC | 0xA | 0x6 | 0xE | **1** |

| 試験 | 行カバレッジの穴 | Total coverage |
| --- | --- | --- |
| 足す・引くだけ (`Valu4 2`) | AND・OR の行 (`%000000`)、`op[1]` と `a[3]:1->0` のトグル | 8/12 行 (66.00 %) |
| 4 種類 (`Valu4 4`) | `a[3]:1->0` のトグルだけ (試さなくてよいと決めた) | 11/12 行 (91.00 %) |

- 百分率は `verilator_coverage` の表示のまま (8/12 を切り捨てて 66.00 % と出す)
- 4 種類の試験は 1,024 通りで、この PC (WSL2) で 0.01 秒かからなかった

## シミュレーションでの確かめ

Verilator 5.042 の `--coverage` と `verilator_coverage` で、`sim/10-coverage.v` (正しい回路) と `sim/10-coverage-bad.v` (XOR) を、
`sim/10-coverage-tb.cpp` と組んで、`2` と `4` の両方で走らせ直した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 正しい回路・2 種類 | 0 件、8/12 (66.00 %)、AND・OR が `%000000` | 同じ | 合った |
| 正しい回路・4 種類 | 0 件、11/12 (91.00 %)、残りは `a[3]:1->0` | 同じ (`--annotate-points` で 0 回の点はこれだけ) | 合った |
| 2 種類で 0 回の点 | `op[1]` の 2 つ、`a[3]:1->0`、`case` の 2 つ | 同じ | 合った |
| 間違い・2 種類 | 0 件、終了コード 0 (見落とす) | 同じ | 合った |
| 間違い・4 種類 | 175 件、終了コード 1 | 同じ | 合った |
| 図 2 | `trace.txt` の 8 行 | 各ビットと一致 (`check` のバスの読み: y = 0x8 0x2 0x1 0x6 0x6 0x2 0x8 0x6) | 合った |

## 出典

自作。行とトグルのカバレッジの数え方は Verilator のマニュアルの Coverage Analysis の節と `verilator_coverage` による。

参考: [Verilator のマニュアル](https://www.verilator.org/guide/latest/)、[コード網羅率 (Wikipedia)](https://ja.wikipedia.org/wiki/%E3%82%B3%E3%83%BC%E3%83%89%E7%B6%B2%E7%BE%85%E7%8E%87)
