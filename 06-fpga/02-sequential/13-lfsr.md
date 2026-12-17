---
book: fpga
chapter: 2
id: 2-13
title: LFSR — 擬似乱数
tier: 200
source: 自作
board: —
device: WEB
hwtest: 2026-12-17
---

# 2-13 LFSR — 擬似乱数

2-6 のシフトレジスタの最初の段に、いくつかの段の出力の XOR を戻す。これが **LFSR** (線形帰還シフトレジスタ) である。
中身は 1 クロックごとに入れ替わり、決まった長さで 1 周する。並びは見た目にばらばらなので、乱数の代わりに使える。
同じ種 (最初の値) からは必ず同じ並びが出るので、**擬似乱数**と呼ぶ。

XOR に戻す段 (タップ) をうまく選ぶと、W ビットの LFSR は 0 以外の 2^W − 1 通りの値を全部通ってから元に戻る (最長系列)。
4 ビットなら 15、8 ビットなら 255 クロックで 1 周する。選び方は多項式の表から引く (出典の XAPP052)。この題では次の 2 つを使う。

| ビット数 | 多項式 | XOR に戻す段 (`TAPS`) | 1 周 |
| --- | --- | --- | --- |
| 4 | x^4 + x^3 + 1 | Q3 と Q2 (`4'b1100`) | 15 |
| 8 | x^8 + x^6 + x^5 + x^4 + 1 | Q7・Q5・Q4・Q3 (`8'b1011_1000`) | 255 |

回路は FF と XOR だけで、加算器が要らない。試験の入力を作る (3-9)、ゲームの敵の動きを散らす、通信のビット列をかき混ぜる、などに使う。
ただし並びは数クロック分の出力から逆算できるので、暗号や秘密の値には使わない。

全部 0 は特別である。XOR の答えも 0 なので、0 のまま動かない。種は 0 以外にし、リセットで必ず入れる。

この題の動かす所は WEB (ブラウザの soft-fpga) で、ここでは Verilog と動作を Verilator で確かめた。
組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 論理図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/circuit/13-lfsr.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 4 ビットの LFSR (x4 + x3 + 1)。Q3 と Q2 の XOR を D0 に戻す
parts:
  CLK: port 2,9
  U1:
    type: ic3
    at: 6,6
    label: D-FF
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 14,6
    label: D-FF
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 22,6
    label: D-FF
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 30,6
    label: D-FF
    pins: [D, CLK, Q]
  X1: xor 20,2 r180
  Q0: port 10,4
  Q1: port 18,4
  Q2: port 28,4
  Q3: port 37,6
wires:
  - 2,9 -- 6,9 -- U1.CLK
  - 6,9 -- 14,9 -- U2.CLK
  - 14,9 -- 22,9 -- U3.CLK
  - 22,9 -- 30,9 -- U4.CLK
  - U1.Q -- 10,6
  - 10,6 -- U2.D
  - U2.Q -- 18,6
  - 18,6 -- U3.D
  - U3.Q -- 26,6
  - 26,6 -- U4.D
  - 10,6 -- 10,4
  - 18,6 -- 18,4
  - 26,6 -- 26,4
  - 26,4 -- 28,4
  - U4.Q -- 34,6
  - 34,6 -- 37,6
  - 34,6 -- 34,1 -- 24,1
  - 24,1 |- X1.b
  - 26,4 |- X1.a
  - X1.out -- 3,2 -- 3,6
  - 3,6 -- U1.D
style:
  pitch: 1.2
```

</details>

図1 はリセットを省いて描いた。Verilog では `rst` が 1 のとき種 (`SEED`) を入れる。

## Verilog

```verilog
// lfsr.v — フィボナッチ型。TAPS の 1 のビットを XOR して最下位へ戻す
module lfsr #(
    parameter         W    = 8,
    parameter [W-1:0] TAPS = 8'b1011_1000,   // x^8 + x^6 + x^5 + x^4 + 1
    parameter [W-1:0] SEED = 1               // 0 以外で始める
) (
    input          clk,
    input          rst,
    output [W-1:0] q,
    output         bit_out                   // 1 ビットずつの乱数 (最上位)
);
    reg  [W-1:0] r;
    wire         fb = ^(r & TAPS);          // 選んだビットの XOR

    assign q       = r;
    assign bit_out = r[W-1];

    always @(posedge clk)
        if (rst) r <= SEED;
        else     r <= {r[W-2:0], fb};
endmodule
```

- `r & TAPS` でタップの段だけを残し、頭の `^` (リダクション XOR) で残ったビットを全部 XOR する。TAPS を変えれば多項式が変わり、回路の形はそのまま
- `{r[W-2:0], fb}` は 2-6 のシフトと同じ。入れるのが外の `din` ではなく `fb` になっただけである
- 乱数として使うのは、`q` (W ビットの値) か `bit_out` (1 クロックに 1 ビット)。`q` の続く 2 つの値は 1 ビットずらしただけの関係なので、値を毎クロック使うと独立には見えない。独立に近い値がほしければ、W クロックに 1 回だけ読む

ブラウザで動かすときは、soft-fpga の `examples/01-counter` の `counter.v` を、4-3 の手順で次に差し替える。モジュール名とポートを元のカウンタと同じにし、1 つのファイルで閉じた形にした (`sim/13-lfsr-counter.v`)。

```verilog
module counter (
    input        clk,
    input        rst,
    output [7:0] count
);
    reg  [7:0] r;
    wire       fb = ^(r & 8'b1011_1000);    // x^8 + x^6 + x^5 + x^4 + 1

    assign count = r;

    always @(posedge clk)
        if (rst) r <= 8'd1;
        else     r <= {r[6:0], fb};
endmodule
```

ブラウザでの表示は、この題では確かめていない (確かめたのは Verilator まで)。8 本のビットが、2-4 のカウンタのような規則の無い並びで動くはずである。

## 動かす

テストベンチ (`sim/13-lfsr-tb.v`) は 4 つの LFSR を同時に回す。4 ビット (図の波形)、8 ビットの最長系列、8 ビットで最長にならないタップ (x^8 + x^4 + 1、`8'b1000_1000`)、種が 0 の 8 ビットである。
8 ビットは 300 クロック回して、最初の値に戻るまでのクロック数 (周期) と、1 周の間に出た値の種類、`bit_out` の 1 と 0 の数を数える。

```verilog
// tb_lfsr.v の要所
    lfsr #(.W(4), .TAPS(4'b1100),      .SEED(4'd1)) u4  (.clk(clk), .rst(rst), .q(q4),  .bit_out(b4));
    lfsr #(.W(8), .TAPS(8'b1011_1000), .SEED(8'd1)) u8  (.clk(clk), .rst(rst), .q(q8),  .bit_out(b8));
    lfsr #(.W(8), .TAPS(8'b1000_1000), .SEED(8'd1)) u8n (.clk(clk), .rst(rst), .q(q8n), .bit_out(b8n));
    lfsr #(.W(8), .TAPS(8'b1011_1000), .SEED(8'd0)) u8z (.clk(clk), .rst(rst), .q(q8z), .bit_out(b8z));
    ...
        for (n = 1; n <= 300; n = n + 1) begin
            if (n <= 255) begin
                seen[q8] = 1'b1;               // 出た値に印
                if (b8) ones = ones + 1;
            end
            @(negedge clk);
            if (p8  == 0 && q8  == first8)  p8  = n;   // 最初の値に戻った
            if (p8n == 0 && q8n == first8n) p8n = n;
        end
```

```bash
# WSL2 の bash
verilator --lint-only -Wall lfsr.v
verilator --lint-only -Wall -GW=4 "-GTAPS=4'b1100" -GSEED=1 lfsr.v
verilator --lint-only -Wall counter.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_lfsr lfsr.v tb_lfsr.v
./obj_dir/Vtb_lfsr
```

lint は 3 通りとも警告 0 件だった。出力は次のとおり。

```text
q4: 1 2 4 9 3 6 13 10 5 11 7 15 14 12 8 1 2
q8z after 16 clocks = 0
period x^8+x^6+x^5+x^4+1 = 255
distinct values in one period = 255 (zero seen = 0)
ones in bit_out over one period = 128, zeros = 127
period x^8+x^4+1 = 12
```

同じテストベンチを Icarus Verilog 12.0 (`iverilog -g2012`、3-6) でも回し、6 行とも同じ出力になった。

## シミュレーションの波形

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/logic/13-lfsr.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 4 ビットの LFSR。15 クロックで 1 から 1 に戻る
device: generic
time: 16us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0 105us=1 110us=0 115us=1 120us=0 125us=1 130us=0 135us=1 140us=0 145us=1 150us=0 155us=1 160us=0
  Q0: edges 0s=0 5us=1 15us=0 35us=1 55us=0 65us=1 75us=0 85us=1 125us=0 155us=1
  Q1: edges 0s=0 15us=1 25us=0 45us=1 65us=0 75us=1 85us=0 95us=1 135us=0
  Q2: edges 0s=0 25us=1 35us=0 55us=1 75us=0 85us=1 95us=0 105us=1 145us=0
  Q3: edges 0s=0 35us=1 45us=0 65us=1 85us=0 95us=1 105us=0 115us=1 155us=0
buses:
  Q: Q3..Q0 dec
cursors: [10us, 160us]
```

</details>

Q0 が 5 µs (マイクロ秒) で 1 になるのは、リセット中の最初の立ち上がりで種の 1 が入るためである。

## 見るべき値 (シミュレーションを実行して得た値)

4 ビットの並び (図2 の Q、立ち上がりごと)。

```text
1 → 2 → 4 → 9 → 3 → 6 → 13 → 10 → 5 → 11 → 7 → 15 → 14 → 12 → 8 → 1
```

| 項目 | 値 |
| --- | --- |
| 4 ビットの周期 | 15 クロック (5 µs の 1 から 155 µs の 1 まで 150 µs)。0 を除く 1〜15 が 1 回ずつ |
| 8 ビット (x^8 + x^6 + x^5 + x^4 + 1) の周期 | 255 クロック |
| 1 周に出た値 | 255 種類。0 は出ない |
| `bit_out` の 1 と 0 (1 周) | 1 が 128 回、0 が 127 回 |
| 8 ビット (x^8 + x^4 + 1) の周期 | 12 クロック (種 1 のとき) |
| 種が 0 | 16 クロック後も 0 (動かない) |

- カーソル X1 = 10 µs と X2 = 160 µs で、Q はどちらも 1。ΔX = 150 µs = 15 クロックで 1 周した
- 1 と 0 の数が 1 つだけ違うのは、1 周に全部 0 の値だけが欠けているためである。1 周の中の 1 と 0 はほぼ半々で、偏りが無い
- タップを x^8 + x^4 + 1 に変えると、周期は 12 しかない。どのタップでも最長になるわけではなく、表で選んだものだけが 255 になる
- 2-4 のカウンタと同じ FF の数 (8 個) で、255 の値を規則の見えない順に出す。足した回路は XOR が 3 個 (4 つの段の XOR) だけである

## シミュレーションでの確かめ

道具は Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`、lint は `--lint-only -Wall`) と Icarus Verilog 12.0。回路は `sim/13-lfsr.v`、テストベンチは `sim/13-lfsr-tb.v` に置いた。差し替え用の `sim/13-lfsr-counter.v` は、`sim/13-lfsr-counter-tb.v` で `lfsr` (8 ビット・同じタップ・種 1) と 300 クロック並べて比べた。図の波形 (logic フェンスの `edges`) は、実行で書き出した VCD の変化の時刻と 1 本ずつ突き合わせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (8 ビット・4 ビット・`counter.v`) | 警告 0 件 | 3 通りとも警告 0 件 | 合った |
| 4 ビットの並び | 1 2 4 9 … 8 1 | `q4:` の行 | 合った |
| 8 ビットの周期・値の種類・1 と 0 | 255・255・128 と 127 | 同じ (Verilator と Icarus Verilog) | 合った |
| 最長でないタップの周期 | 12 | `period x^8+x^4+1 = 12` | 合った |
| 種が 0 | 0 のまま | `q8z after 16 clocks = 0` | 合った |
| `counter.v` と `lfsr` | 同じ並び | `mismatches = 0` | 合った |
| 図 2 の波形 | Q0〜Q3 の `edges` | VCD と一致 | 合った |
| 図 1 のつながり | Q3 と Q2 の XOR が D0 | ネットリストと一致 | 合った |

ブラウザの soft-fpga での表示は確かめていない (対象外)。

## 出典

自作。最長系列になるタップは、Xilinx (現 AMD) のアプリケーションノート
[XAPP052 Efficient Shift Registers, LFSR Counters, and Long Pseudo-Random Sequence Generators](https://docs.amd.com/v/u/en-US/xapp052) の表による
(この題の 2 つは、シミュレーションで周期 15 と 255 を確かめた)。差し替えの形は soft-fpga の `examples/01-counter`
([https://github.com/tommie-jp/soft-fpga](https://github.com/tommie-jp/soft-fpga)) に合わせた。

参考: [線形帰還シフトレジスタ (Wikipedia)](https://ja.wikipedia.org/wiki/線形帰還シフトレジスタ)
