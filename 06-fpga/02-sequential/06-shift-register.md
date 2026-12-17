---
book: fpga
chapter: 2
id: 2-6
title: シフトレジスタ
tier: 50
source: 自作
device: SIM
hwtest: 2026-12-17
---

# 2-6 シフトレジスタ

D-FF を一列につなぎ、前の段の Q を次の段の D に入れる。すると、クロックの立ち上がりごとに、中身が 1 段ずつ隣へ送られる。
これが**シフトレジスタ**である。最初の段に入れた 1 は、1 クロックごとに Q0 → Q1 → Q2 → Q3 と進み、最後の段の次で消える。

1 ビットずつ送り込む (直列に入れる) だけで、4 ビットがそろって手に入る。逆に、4 ビットを 1 ビットずつ送り出すこともできる。
直列の通信 (UART、SPI) の元になる回路で、7-1 の UART の送信はこれを使う。

組まない題なので、実体配線図と Analog Discovery 3 は入れない。

## 論理図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/circuit/06-shift-register.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 4 段のシフトレジスタ。Q3 は 4 クロック前の DIN
parts:
  DIN: port 2,5
  CLK: port 2,8
  U1:
    type: ic3
    at: 6,5
    label: D-FF
    pins: [D, CLK, Q]
  U2:
    type: ic3
    at: 14,5
    label: D-FF
    pins: [D, CLK, Q]
  U3:
    type: ic3
    at: 22,5
    label: D-FF
    pins: [D, CLK, Q]
  U4:
    type: ic3
    at: 30,5
    label: D-FF
    pins: [D, CLK, Q]
  Q0: port 10,2
  Q1: port 18,2
  Q2: port 26,2
  Q3: port 34,5
wires:
  - 2,5 -- U1.D
  - 2,8 -- 6,8 -- U1.CLK
  - 6,8 -- 14,8 -- U2.CLK
  - 14,8 -- 22,8 -- U3.CLK
  - 22,8 -- 30,8 -- U4.CLK
  - U1.Q -- 10,5
  - 10,5 -- U2.D
  - U2.Q -- 18,5
  - 18,5 -- U3.D
  - U3.Q -- 26,5
  - 26,5 -- U4.D
  - 10,5 -- 10,2
  - 18,5 -- 18,2
  - 26,5 -- 26,2
  - U4.Q -- 34,5
style:
  pitch: 1.2
```

</details>

図1 はリセットを省いて描いた。Verilog では、`rst` が 1 のとき 4 段とも 0 にする (各段の D の前に AND が付く。2-3)。

## Verilog

```verilog
module shift4 (
    input        clk,
    input        rst,
    input        din,
    output [3:0] q
);
    reg [3:0] r;

    assign q = r;

    always @(posedge clk)
        if (rst) r <= 4'b0000;
        else     r <= {r[2:0], din};
endmodule
```

- `{r[2:0], din}` は、`r` の下位 3 ビットの右に `din` をつなげた 4 ビットである (連結。1-3)。
  `r[3]` は捨てられ、`r[2:0]` が 1 つ上へ移り、`din` が最下位に入る
- 1 行で 4 個のフリップフロップを書いている。`<=` なので、4 個とも同じ立ち上がりの直前の値を見る (2-2)。
  これが 2-2 の「1 段ずつ遅れる」を 1 行にしたものである

## 動かす

```verilog
module tb_shift4;
    reg clk;
    reg rst;
    reg din;
    wire [3:0] q;

    shift4 u (.clk(clk), .rst(rst), .din(din), .q(q));

    initial clk = 0;
    always #5 clk = ~clk;    // 立ち上がりは 5, 15, 25, ... us

    initial begin
        $dumpfile("shift4.vcd");
        $dumpvars(0, tb_shift4);
        rst = 1; din = 0;
        #12 rst = 0;         // 12 us: リセットを放す
        #8  din = 1;         // 20 us: 立ち上がり (25) の前に 1 を与え
        #10 din = 0;         // 30 us: 1 クロックぶんだけで 0 に戻す
        #100 $finish;
    end
endmodule
```

```bash
# WSL2 の bash
verilator --lint-only -Wall shift4.v
verilator --timescale 1us/1ns --binary --timing --trace --top-module tb_shift4 shift4.v tb_shift4.v
./obj_dir/Vtb_shift4
```

テストベンチは `din` を 1 クロックぶんだけ 1 にする (20 µs (マイクロ秒) に立て、30 µs に戻す。立ち上がりは 25 µs の 1 回だけ掛かる)。

## シミュレーションの波形

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/02-sequential/logic/06-shift-register.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 DIN の 1 が 1 クロックごとに 1 段ずつ進む
device: generic
time: 10us/div
signals:
  CLK: edges 0s=0 5us=1 10us=0 15us=1 20us=0 25us=1 30us=0 35us=1 40us=0 45us=1 50us=0 55us=1 60us=0 65us=1 70us=0 75us=1 80us=0 85us=1 90us=0 95us=1 100us=0
  DIN: edges 0s=0 20us=1 30us=0
  Q0:  edges 0s=0 25us=1 35us=0
  Q1:  edges 0s=0 35us=1 45us=0
  Q2:  edges 0s=0 45us=1 55us=0
  Q3:  edges 0s=0 55us=1 65us=0
buses:
  Q: Q3..Q0 bin
cursors: [40us, 60us]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 立ち上がり | `q` (Q3 Q2 Q1 Q0) | 1 がある段 |
| --- | --- | --- |
| 25 µs | 0001 | Q0 |
| 35 µs | 0010 | Q1 |
| 45 µs | 0100 | Q2 |
| 55 µs | 1000 | Q3 |
| 65 µs | 0000 | (消えた) |

- 1 クロックごとに 1 が 1 段ずつ進む。カーソル X1 = 40 µs で Q = 0b0010、X2 = 60 µs で Q = 0b1000
- 4 段なので、入れた 1 は 4 クロック後に Q3 に着き、5 クロック後に消える
- `din` に 1 と 0 の列を与えれば、その列がそのまま Q0 → Q3 へ流れていく。4 クロックぶん前の入力が Q3 に出る (4 クロックの遅延)

## シミュレーションでの確かめ

道具は Verilator 5.042 (`--timescale 1us/1ns --binary --timing --trace`、lint は `--lint-only -Wall`)。回路は `sim/06-shift-register.v`、テストベンチは `sim/06-shift-register-tb.v` に置いた。図の波形 (logic フェンスの `edges`) は、実行で書き出した VCD の変化の時刻と 1 本ずつ突き合わせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint | 警告 0 件 | 警告 0 件 | 合った |
| 1 の進み方 | 25 µs で Q0、35 µs で Q1、45 µs で Q2、55 µs で Q3、65 µs で消える | 同じ (CLK・DIN・Q0〜Q3 が図 2 の `edges` と一致) | 合った |
| カーソルの Q | 40 µs で 0b0010、60 µs で 0b1000 | 同じ | 合った |
| 図 1 のつながり | D-FF 4 個の直列、CLK 共通 | ネットリストと一致 | 合った |

## 出典

自作。連結 `{ }` の書き方は IEEE 1364-2005 (Verilog) の連結演算子の節による。

参考: [シフトレジスタ (Wikipedia)](https://ja.wikipedia.org/wiki/シフトレジスタ)
