---
book: fpga
chapter: 9
id: 9-5
title: グリッチ — 組み合わせの出力に出る細いパルス
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-18
---

# 9-5 グリッチ — 組み合わせの出力に出る細いパルス

> [!WARNING]
> **ブレッドボードに組んで AD3 で測ってはいない。** パルスの数と幅は、Tang Nano 20K の中に本文の回路と数える回路を入れて測った
> (2026-12-18、「実機で測った値」)。測ったのは FPGA の中の `y` で、ピンに出た波形ではない。9K では測っていない。
> シミュレーションの 2 ns と 45 ns は、**わざと入れた仮の値のモデル**。

2-11 の PWM で「`out` をもう 1 段の FF で受けるとひげ (グリッチ) が減る」と書いた。この題では、そのひげを作る。

**グリッチ**は、組み合わせ回路の出力に一瞬だけ出る細いパルス。式では 0 のままのはずの出力が、入力が変わった瞬間に 1 になる。

原因は、同じ入力が**別々の経路を通って**、組み合わせ回路に**違う時刻に**着くこと。
たとえば `y = a ^ a` は、式の上では常に 0 だが、片方の `a` が少し遅れて着くと、
その遅れの間だけ `a ^ (遅れる前の a)` と `a ^ (遅れた後の a)` が食い違い、`y` が 1 になる。

## 説明

- **シミュレーション**: Verilator は遅れを持たないので、`y = a ^ a` は常に 0 でグリッチは**出ない**。遅れを `#` で入れたモデルなら出る
- **実機**: LUT と配線には必ず遅れがあり、遅れの差の分だけパルスが出る。
  ただし幅は数 ns と**速すぎて**、AD3 の Logic (1 標本 8 ns) では**見えないか取りこぼす**ことがある
- グリッチは、**クロックの立ち上がりを避けていれば害にならない**。FF で受けるなら、立ち上がりの時点で落ち着いていればよい
  (9-1 の窓、9-3 の最高の周波数)
- 害になるのは、組み合わせの出力を**クロックに使う**とき、**非同期のリセットやセットに使う**とき、
  **外の機器に直に出す**とき。グリッチ 1 発が FF を 1 回余計に動かす
- 対策は 2 つ。**(1) 組み合わせの出力を FF で受けて、FF の出力を使う。(2) 信号を変えるのを 1 本だけにする** (カウンタをグレイコードにする、など)

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/plantuml/05-glitch.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 a を 2 本の経路に分けて XOR。遅れの差の分だけ、論理は 0 なのにパルスが出る

rectangle "a\n(27 MHz / 16)" as A #E8F0FE
rectangle "LUT × M\n(遅れる経路)" as D #FFF8E1
rectangle "XOR\n(a ^ 遅れた a)" as X #E6F4EA
rectangle "y_raw\n(IO74)" as Y #F3E5F5
rectangle "FF\n(27 MHz)" as F #FFF8E1
rectangle "y_reg\n(IO77)" as R #F3E5F5

A --> D
A --> X : そのまま
D --> X
X --> Y
X --> F
F --> R
@enduml
```

</details>

## Verilog

### glitch.v

遅れる側は、Gowin の LUT (`LUT1`) を M 個、直に置いて作る。9-4 と同じ理由で、合成の道具は
`a ^ a` を 0 に畳んで消してしまう。直に置いた LUT は消されない。

```verilog
// glitch.v  論理は常に 0 (a ^ a) なのに、遅れの差で細いパルスが出る回路
// 遅れる側の経路は、Gowin の LUT1 を M 個、直に置いて作る (合成の道具に消されないようにする)

`ifdef VERILATOR
/* verilator lint_off DECLFILENAME */
module LUT1 #(parameter [1:0] INIT = 2'b00) (input wire I0, output wire F);
    assign F = INIT[I0];
endmodule
/* verilator lint_on DECLFILENAME */
`endif

module glitch #(
    parameter M = 16           // 遅れる側に入れる LUT の数
) (
    input  wire a,
    output wire y              // 論理は a ^ a = 0
);
    wire [M:0] d;              // d[0] = a。d[i] は i 段通った a
    assign d[0] = a;

    genvar i;
    generate
        for (i = 0; i < M; i = i + 1) begin : dly
            LUT1 #(.INIT(2'b10)) buffer (.I0(d[i]), .F(d[i+1]));   // INIT = 2'b10 は F = I0 (そのまま通す)
        end
    endgenerate

    assign y = a ^ d[M];
endmodule
```

- `INIT = 2'b10` の LUT1 は、`F = I0` (入力をそのまま通す) 。M 個並べると、a が M 段遅れて着く
- `y = a ^ d[M]` は、式の上では `a ^ a` と同じで、常に 0

### 最上位 (top_glitch.v)

```verilog
// top_glitch.v  27 MHz を割った a から、glitch の出力と、それを FF で受けた出力を作る
module top_glitch #(
    parameter M = 16
) (
    input  wire clk,           // 4 番ピン。ボードの 27 MHz
    output wire a_out,         // 73 番ピン。a (27 MHz / 16 = 1.6875 MHz)
    output wire y_raw,         // 74 番ピン。組み合わせの出力をそのまま出す
    output reg  y_reg          // 77 番ピン。同じ出力を FF で受けて出す
);
    reg [3:0] cnt;
    initial cnt = 4'd0;
    always @(posedge clk)
        cnt <= cnt + 4'd1;

    wire a = cnt[3];           // 8 クロックごとに反転 (27 MHz / 16)
    wire y;

    glitch #(.M(M)) g (.a(a), .y(y));

    assign a_out = a;
    assign y_raw = y;

    always @(posedge clk)
        y_reg <= y;
endmodule
```

制約ファイル `glitch.cst`。書き方は 8-5。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "a_out" 73;
IO_PORT "a_out" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "y_raw" 74;
IO_PORT "y_raw" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "y_reg" 77;
IO_PORT "y_reg" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# WSL2 の bash
verilator --lint-only -Wall top_glitch.v glitch.v
```

lint は警告 0 件で通った (Verilator 5.042)。

## シミュレーション

### 遅れのモデル

遅れ DLY を `#` で入れたモデル。**実物の遅れではない。** 遅れの小さい場合 (2 ns) と、1 クロック (37 ns) より大きい場合 (45 ns) の
2 つを作る。

```verilog
// glitch_model.v  glitch の「モデル」。遅れる側に # で遅れ DLY を入れる (実物の遅れではない)
module glitch_model #(
    parameter real DLY = 2.0   // 遅れる側の遅れ (ns)。モデルのために決めた値
) (
    input  wire a,
    output wire y,             // 論理は a ^ a = 0
    output wire d              // 遅れた a (波形で見るために出す)
);
    assign #(DLY) d = a;
    assign y = a ^ d;
endmodule
```

テストベンチは、同じ `a` を (1) 遅れ無しの `glitch.v`、(2) 遅れ 2 ns のモデル、(3) 遅れ 45 ns のモデルに通し、
(2) と (3) の出力は 27 MHz の FF でも受けて、パルスの数を数える。

```verilog
// tb_glitch.v  同じ a を、遅れ無しの回路・遅れ 2 ns のモデル・遅れ 45 ns のモデルに通し、パルスの数を数える
module tb_glitch;
    localparam real HALF = 18.5185;    // 27 MHz の半周期 (ns)

    reg        clk = 0;
    reg  [3:0] cnt = 4'd0;
    wire       a = cnt[3];             // 8 クロックごとに反転 (27 MHz / 16)
    wire       y_zero;                 // 遅れ 0 (glitch.v の LUT 列。シミュレータでは遅れ 0)
    wire       y_2, d_2;               // 遅れ 2 ns のモデル
    wire       y_45, d_45;             // 遅れ 45 ns のモデル (1 クロック 37 ns より長い)
    reg        yr_2 = 0, yr_45 = 0;    // それぞれを 27 MHz の FF で受けたもの
    integer    n_a = 0, n_zero = 0, n_2 = 0, n_45 = 0, n_r2 = 0, n_r45 = 0;

    glitch #(.M(16)) g0 (.a(a), .y(y_zero));
    glitch_model #(.DLY(2.0))  g2  (.a(a), .y(y_2),  .d(d_2));
    glitch_model #(.DLY(45.0)) g45 (.a(a), .y(y_45), .d(d_45));

    always #(HALF) clk = ~clk;
    always @(posedge clk) begin
        cnt  <= cnt + 4'd1;
        yr_2  <= y_2;
        yr_45 <= y_45;
    end

    always @(posedge a or negedge a) n_a = n_a + 1;
    always @(posedge y_zero) n_zero = n_zero + 1;
    always @(posedge y_2)    n_2    = n_2 + 1;
    always @(posedge y_45)   n_45   = n_45 + 1;
    always @(posedge yr_2)   n_r2   = n_r2 + 1;
    always @(posedge yr_45)  n_r45  = n_r45 + 1;

    initial begin
        $dumpfile("glitch.vcd");
        $dumpvars(0, tb_glitch);
        #10000;
        $display("a の変化 %0d 回", n_a);
        $display("遅れ 0 の回路           : y のパルス %0d 個", n_zero);
        $display("遅れ 2 ns のモデル        : y のパルス %0d 個、FF で受けた出力のパルス %0d 個", n_2, n_r2);
        $display("遅れ 45 ns のモデル       : y のパルス %0d 個、FF で受けた出力のパルス %0d 個", n_45, n_r45);
        $finish;
    end
endmodule
```

```bash
# WSL2 の bash
verilator --lint-only --timing -Wall glitch_model.v
verilator --timescale 1ns/1ps --binary --timing --trace --top-module tb_glitch glitch.v glitch_model.v tb_glitch.v
./obj_dir/Vtb_glitch
```

`glitch_model.v` の lint は警告 0 件で通った。実行した結果は次のとおり (10 µs (マイクロ秒) のあいだ)。

```text
a の変化 33 回
遅れ 0 の回路           : y のパルス 0 個
遅れ 2 ns のモデル        : y のパルス 33 個、FF で受けた出力のパルス 0 個
遅れ 45 ns のモデル       : y のパルス 33 個、FF で受けた出力のパルス 33 個
```

### 波形

VCD をロジックアナライザの画面の形に描いた (モデルの波形)。
D2・D45 は、a を 2 ns・45 ns 遅らせたもの。Y2・Y45 は `a ^ D`。YR2・YR45 は、それを 27 MHz の FF で受けた出力。
YZ は遅れ無しの `glitch.v` の出力。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/05-glitch-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 a が変わるたびに Y2 は 2 ns、Y45 は 45 ns のパルス。FF が拾うのは Y45 だけ
device: generic
time: 12ns/div
start: 270ns
signals:
  CLK: edges 0s=0 277.785ns=1 296.304ns=0 314.823ns=1 333.342ns=0 351.861ns=1 370.38ns=0 388.899ns=1
  A: edges 0s=0 277.785ns=1
  D2: edges 0s=0 279.785ns=1
  Y2: edges 0s=0 277.785ns=1 279.785ns=0
  D45: edges 0s=0 322.785ns=1
  Y45: edges 0s=0 277.785ns=1 322.785ns=0
  YR2: edges 0s=0
  YR45: edges 0s=0 314.823ns=1 351.861ns=0
  YZ: edges 0s=0
cursors: [279ns, 318ns]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 時刻 | 起きたこと |
| --- | --- |
| 277.8 ns | a が 0 → 1。Y2 と Y45 が同時に 1 になる (遅れ側がまだ 0 なので `a ^ 0 = 1`) |
| 279.8 ns | D2 が 1 になり、Y2 が 0 に戻る。幅 2 ns |
| 314.8 ns | 立ち上がり。Y45 がまだ 1 なので、FF (YR45) が 1 を拾う。YR2 は 0 のまま |
| 322.8 ns | D45 が 1 になり、Y45 が 0 に戻る。幅 45 ns |
| 351.9 ns | 立ち上がり。Y45 は 0 に戻っているので、YR45 も 0 に戻る。YR45 の幅は 1 クロック (37 ns) |

- 図2のカーソル X1 = 279 ns では、A = 1・D2 = 0・Y2 = 1 (2 ns パルスの中)。X2 = 318 ns では、D45 = 0・Y45 = 1・YR45 = 1
- 遅れ 0 の回路 (YZ) は、a が 33 回変わっても、パルスが 0 個。**シミュレーションでは、この回路のグリッチは見えない**
- 遅れ 2 ns のパルスは FF (YR2) に拾われなかった。立ち上がりの直後に出て、次の立ち上がりの前に終わるため
- 遅れ 45 ns のパルスは、1 クロック (37 ns) より長いので、必ず立ち上がりをまたぎ、FF が拾った。
  **FF で受けても、組み合わせの遅れが 1 クロックを超えれば、グリッチは消えない** (9-1 の窓を破る)

**見せられないこと**: 実物のパルスの幅 (モデルの 2 ns と 45 ns は決めた値)。20K の中で測った幅は、後の「実機で測った値」に書いた。

## 合成と配置配線

8-25 の 20K の 4 手のうち 3 手を通した (OSS CAD Suite の yosys 0.70+16・nextpnr 0.11.1-179・gowin_pack。書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_glitch.v glitch.v; synth_gowin -family gw2a -top top_glitch -json g.json; stat"
nextpnr-himbaechel --json g.json --write pg.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=glitch.cst --freq 27
gowin_pack -d GW2A-18C -o g.fs pg.json
```

- 合成した結果は DFF 5 個 (cnt の 4 個と `y_reg`)・ALU 4 個・LUT1 17 個 (遅れる経路 16 個 + 1 個)・LUT2 1 個 (XOR)。
  置いた 16 個の LUT は消えなかった。nextpnr の使った量は LUT4 24・ALU 6・DFF 5・IOB 4
- **nextpnr の `Max frequency` は、M を増やすとほぼ反比例して下がる。** 一番遅い経路が、`cnt` の FF から並べた LUT を全部通って `y_reg` に入る経路だからである。
  1 ÷ 周波数を M で割ると、M が大きいところで 20K は 1 段 0.7 ns、9K は 1.4 ns ほど (LUT と線の和) になる

  | M | 20K | 9K |
  | --- | --- | --- |
  | 4 | 267.45 MHz | 145.58 MHz |
  | 16 | 81.73 MHz | 40.49 MHz |
  | 64 | 21.93 MHz | 11.39 MHz |
  | 256 | 5.61 MHz | 2.81 MHz |
  | 1024 | 1.41 MHz | 0.72 MHz |

- M が 64 以上では 27 MHz に届かず、`FAIL at 27.00 MHz` と出て終了コード 1 で止まる。遅れる経路が 1 クロック (37 ns) より長い、という知らせで、
  上のモデルの 45 ns の場合に当たる。**`y_reg` で受けてもグリッチが消えない回路を、道具が先に教えてくれる**
- 遅れる経路の LUT が 16 個のとき、実物のパルスの幅は 9.6 ns (`a` が上がった後) と 8.6 ns (下がった後) だった (「実機で測った値」)

## 回路図

AD3 の DIO0・DIO1・DIO2 を Logic の入力にして、IO73 (`a_out`)・IO74 (`y_raw`)・IO77 (`y_reg`、並び 05) を読む。
ヘッダの IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/05-glitch-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 DIO0・DIO1・DIO2 で a_out・y_raw・y_reg を読む
parts:
  AD:
    type: device
    at: 4,4
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5.2
  G2: ground 10.5,5
wires:
  - AD.DIO0 -- U1.IO73
  - AD.DIO1 -- U1.IO74
  - AD.DIO2 -| 6,4.75
  - U1.IO77 -- 6,4.75
  - AD.GND -| 5.5,5.2
  - U1.GND39 -| 10.5,5
```

</details>

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み |
| — | ブレッドボード (half、30 列) | 1 | |
| — | ジャンパ線 | 9 本 | GND の 3 本、DIO の 3 本、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3) |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | Logic で IO73・IO74・IO77 を読む |

電源は既定の 5 V ではなく **3.3 V** (FPGA のピン)。5 V を入れると壊れるため (0-3)。
AD3 の DIO は **3.3 V** にそろえる (0-4)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/05-glitch-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 8-3 に DIO2 (i14) を足す。IO73・IO74・IO77 を DIO0〜DIO2 へ
board: half
parts:
  U1: tang-nano-20k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky b1 b5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - AD.DIO1 -- i11 yellow
  - AD.DIO2 -- i14 blue
```

</details>

- a は 1.6875 MHz で、ブレッドボードの範囲 (3 MHz 以下) に収まる。細いパルスの中身は、それより速い成分を含む。
  **ブレッドボードの線の寄生容量が ns のパルスをなまらせる**ことがある。見えなくなったら線を短くする
- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め)。
  **`5V` のピンから入れてボードが動くかは確かめていない** (8-3)。書き込みには USB-C のケーブルが要る
- 20K の `5V` は並び 40 (10 列)、`GND` は並び 39 (11 列)

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの対応・制約ファイル (図6・図7)</summary>

9K (8-2) では、8-3 の図4 と同じ置き方 (full のブレッドボードの `@ b10`。左の 1〜9 列に電池とダイオード) で、DIO0〜DIO2 を下の列の並び 01〜03 (j10〜j12) へつなぐ。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/05-glitch-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図6 9K で組むとき。DIO0・DIO1・DIO2 で IO38・IO37・IO36 を読む
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,5.2
  G2: ground 10.5,9
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.48
  - U1.IO37 |- 5.5,3.48
  - AD.DIO2 -| 6,3.72
  - U1.IO36 |- 6,3.72
  - AD.GND -| 3.5,5.2
  - U1.GND -| 10.5,9
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/05-glitch-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図7 9K で組むとき。DIO0〜DIO2 は IO38〜IO36 (並び 01〜03) へ
board: full
parts:
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c1 c5 1N5819 cap=above
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, DIO2, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b15 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
  - AD.DIO2 -- j12 blue
```

</details>

| 信号 | 20K のピン | 9K のピン |
| --- | --- | --- |
| `clk` (ボードの 27 MHz) | 4 | 52 (8-25) |
| `a_out` (DIO0) | IO73 (並び 01) | IO38 (並び 01) |
| `y_raw` (DIO1) | IO74 (並び 02) | IO37 (並び 02) |
| `y_reg` (DIO2) | IO77 (並び 05) | IO36 (並び 03) |

制約ファイルで替わるのは `IO_LOC` の 4 行だけ。置き場は `sim/05-glitch.cst`。

```text
IO_LOC "clk" 52;
IO_LOC "a_out" 38;
IO_LOC "y_raw" 37;
IO_LOC "y_reg" 36;
```

合成・配置配線は 8-4 の 3 手で通した (yosys 0.70+16・nextpnr 0.11.1-179。書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_glitch.v glitch.v; synth_gowin -top top_glitch -json g.json; stat"
nextpnr-himbaechel --json g.json --write pg.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=glitch.cst --freq 27
gowin_pack -d GW1N-9C -o g.fs pg.json
```

- 合成した結果は 20K と同じ DFF 5・ALU 4・LUT1 17・LUT2 1
- nextpnr の `Max frequency` は、M = 16 で 40.49 MHz (20K は 81.73 MHz)。M を増やすと 20K と同じく下がる (上の表)
- 9K は FPGA が別の品種 (GW1NR-9) なので、**パルスの幅 (遅れる経路の LUT 16 個の遅れ) は 20K と同じとは限らない**。測って書く
- 9K の `5V` は並び 31 (27 列)、`GND` は並び 26 (32 列) で、20K と場所が違う (8-3)
- **右の列の `IO79`〜`IO86` は 1.8 V** なので、この題の線には使わない (0-3)。IO36〜IO38 は 3.3 V
- 書き込むときのボードの名前は `tangnano9k` (未実行)

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0・DIO1・DIO2 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 100 ns/div (窓 1 µs)。a の半周期 (296 ns) が 3 目盛ほど |
| 標本化 | 125 MS/s (AD3 の Logic の上限)。1 標本 = 8 ns。**8 ns より細いパルスは取りこぼす** |
| トリガ | DIO0 (a_out) の立ち上がり (繰り返し) |

## Logic に見えるはずの画面

図5は、**パルスの幅を仮に 24 ns (3 標本) とした例**。実物の幅は、遅れる経路の LUT 16 個の遅れで決まり、測るまで分からない。
8 ns より細ければ、Logic の画面には出ないか、1 標本だけ現れる。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/05-glitch-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図5 仮の例 (幅 24 ns)。y_raw は a_out の変わり目に細いパルス。y_reg は 0 のまま
device: ad3
time: 100ns/div
start: -100ns
sample: 125MHz
signals:
  a_out: dio0 clock 1.6875MHz
  y_raw: dio1 pattern 0000000000000000000000000111111000000000000000000000000000000000000000000000000000000000000000000001111110000000000000000000000000000000000000000000000000000000000000000000011111100000000000000000000000000000000000000000000000000000000000000000000111111 bit 4ns from -100ns
  y_reg: dio2 low
cursors: [8ns, 200ns]
trigger: a_out rising at 0s
```

</details>

## 見るべき値

シミュレーションの値と計算値。AD3 では測っていない。FPGA の中で測った値は、次の「実機で測った値」。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| a の周波数 | 1.6875 MHz (周期 592.6 ns) | 27 MHz ÷ 16 (計算値) |
| a が変わる間隔 | 296.3 ns | 計算値 |
| 遅れ無しのシミュレーションの y | 常に 0 (パルス 0 個) | シミュレーション |
| `y_raw` のパルスの幅 (M = 16) | 9.6 ns (`a` が上がった後)・8.6 ns (下がった後)。FPGA の中の値 | 20K の中で測った (「実機で測った値」)。AD3 の Logic では 8 ns 刻みなので、1 標本に入るかどうか |
| `y_raw` のパルスの数 | a が変わるたびに 1 個。20K の中で数え、1 秒 3,375,000 個と 1 個も違わなかった | 実機 (FPGA の中) |
| `y_reg` のパルス | 0 個 (M = 4・8・16 とも、20 秒で 1 度も 1 にならなかった) | 実機 (FPGA の中) |

M を 4・8・16 に変えて測ると、パルスの幅は M にほぼ比例して長くなった (次の節)。
幅が 37.04 ns を超えると、`y_reg` にもパルスが出るはず (シミュレーションの 45 ns のモデルと同じ)。
LUT 1 個で 0.5〜0.6 ns 伸びるので、M = 64 で 37 ns 前後になる見込みだが、M = 64 は nextpnr が 27 MHz に届かないと言って止めるので、測っていない。
Logic で見えない幅なら、AD3 の Scope で `y_raw` を読む (帯域と標本化が足りるかを先に確かめる)。

### 実機で測った値

Tang Nano 20K に `top_glitch` を M = 4・8・16 で 3 つ入れ、FPGA の中で次の 3 つを数えた (`npm run fpga:hw -- 9-5`、2026-12-18)。
`glitch.v` と `top_glitch.v` は本文のまま変えていない。M = 16 の出力は、本文と同じピン (IO73・IO74・IO77) にも出した。

- **パルスの数**: `y` の立ち上がりで反転する FF を置いた。本文の「害になる」使い方 (組み合わせの出力をクロックに使う) をわざとして、グリッチ 1 発で FF が 1 回動くのを数えた
- **`y_reg` が 1 だったクロックの数**
- **パルスの幅**: ボードの上のクロックの石 MS5351 (15-9。ボードの 27 MHz とは別の水晶) の 47.317 MHz で `y` を取り続け、1 だった割合を数えた。
  2 つのクロックの位相は少しずつずれていくので、**1 の割合 = パルスの幅 × 1 秒のパルスの数** になる。取る間隔 (21 ns) よりずっと細かい幅まで出せる。
  31.123 MHz で取り直しても、幅は 0.01 ns まで同じだった

| M | パルスの数 (10 秒) | `y_reg` が 1 | 幅 (`a` が上がった後) | 幅 (下がった後) | 道具の見積り |
| --- | --- | --- | --- | --- | --- |
| 4 | 33,750,000 個 | 0 回 | 2.53 ns | 2.38 ns | 2.41 ns |
| 8 | 33,750,000 個 | 0 回 | 4.80 ns | 4.53 ns | 4.47 ns |
| 16 | 33,750,000 個 | 0 回 | 9.55 ns | 8.56 ns | 8.70 ns |

- **パルスは a が変わるたびに必ず 1 個出た。** 10 秒で 33,750,000 個 (27 MHz ÷ 8 × 10 秒) と 1 個も違わない。式の上では常に 0 の出力でも、クロックに使えば FF は 1 秒に 337 万回余計に動く
- **FF で受けた `y_reg` は一度も 1 にならなかった。** パルスは a が変わってから 10 ns 以内に終わり、次の立ち上がり (37 ns 後) には落ち着いている
- 幅は M を 4 から 16 に増やすと 7.0 ns 伸びた (下がった後は 6.2 ns)。LUT 1 個あたり 0.59 ns (0.52 ns) で、9-4 で測った 1 段の遅れ (平均 0.58〜0.62 ns) とよく合う
- 道具の見積りは、nextpnr に `--sdf` を付けて書き出した遅れ (中央の値) で、遅れる経路と直の経路が XOR に着くまでの差。上がった後と下がった後の平均は、見積りより 2〜5 % 長かった。
  見積りは上がりと下がりを分けないが、実物は上がった後のほうが 6〜12 % 長い
- 幅は、遅れる経路の長さから**直の経路の長さを引いた**物になる。M = 4 では、直の経路が配線だけで 1.0 ns あり、そのぶん幅が縮んでいる (見積り)
- わざと壊した回路 (XOR の片側を反転する。`y = a ^ ~d[M]`) では、`y_reg` が全部のクロックで 1 になり、不合格になった

## シミュレーションでの確かめ (対象外を含む)

本文の 4 つのファイルを Verilator 5.042 と Yosys 0.70+16 で走らせ直した。置き場は `sim/05-glitch.v` `sim/05-glitch-top.v` `sim/05-glitch-model.v` `sim/05-glitch-tb.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`top_glitch.v` と `glitch.v`、`glitch_model.v`) | 警告 0 件 | 0 件 | 合った |
| a の変化 | 33 回 | 33 回 | 合った |
| 遅れ 0 の回路のパルス | 0 個 | 0 個 | 合った |
| 遅れ 2 ns のモデル | y 33 個、FF で受けた出力 0 個 | 同じ | 合った |
| 遅れ 45 ns のモデル | y 33 個、FF で受けた出力 33 個 | 同じ | 合った |
| 図2・見るべき値の時刻 | 277.8 ns で Y2・Y45 が 1、279.8 ns で Y2 が 0、314.8 ns で YR45 が 1、322.8 ns で Y45 が 0、351.9 ns で YR45 が 0 | 同じ (VCD) | 合った |
| 9K の合成の部品 (Yosys 0.70+16) | DFF 5・ALU 4・LUT1 17・LUT2 1 | DFF 5・ALU 4・LUT1 17・LUT2 1 | 合った |
| 20K の合成の部品 (Yosys 0.70+16、`-family gw2a`、M = 4・16・64・256・1024) | M = 16 で DFF 5・ALU 4・LUT1 17・LUT2 1 | 同じ (LUT1 は M + 1 個) | 合った |
| 20K の nextpnr (M = 16、`--freq 27`) | LUT4 24・ALU 6・DFF 5・IOB 4、81.73 MHz | 同じ (PASS at 27.00 MHz) | 合った |
| 20K の M = 4・16・64・256・1024 の `Max frequency` | 267.45・81.73・21.93・5.61・1.41 MHz | 同じ。M = 64 以上は FAIL at 27.00 MHz (終了コード 1) | 合った |
| 20K の `gowin_pack -d GW2A-18C` | ビットストリームができる (書き込みは未実行) | `.fs` ができた (M = 16、4,618,824 バイト) | 合った |
| 9K の nextpnr の `Max frequency` (M = 16、`--freq 27`) | 40.49 MHz | 40.49 MHz (PASS at 27.00 MHz) | 合った |
| 9K の M = 4・16・64・256・1024 の `Max frequency` | 145.58・40.49・11.39・2.81・0.72 MHz | 同じ (LUT1 は M + 1 個) | 合った |
| 9K の `gowin_pack` | ビットストリームができる (書き込みは未実行) | `.fs` ができた (M = 16) | 合った |

配置配線は OSS CAD Suite の Yosys 0.70+16 と nextpnr-himbaechel 0.11.1-179 で走らせた。
制約ファイルは 20K が `sim/05-glitch-20k.cst`、9K が `sim/05-glitch.cst`。クロックの名前は `clk_IBUF_I_O` と報告された。
確かめていない数: 9K の実物のパルスの幅、ピンに出た `y_raw` の波形 (AD3)、M = 64 で `y_reg` にパルスが出るか。nextpnr が M を反映しない理由は、この確かめでも調べていない。

## 出典

自作。

- グリッチ (ハザード) の説明は、ディジタル回路の教科書にある定番の話
- LUT の `INIT` の読み方 (`2'b10` が F = I0): yosys の `synth_gowin` が出した LUT の `INIT` を、実行して確かめた (9-4)
- 打ち方 (nextpnr の `--device`・`--vopt family`、gowin_pack の `-d GW2A-18C` と `-d GW1N-9C`): [Apicula](https://github.com/YosysHQ/apicula) の README と `examples/Makefile` (8-4・8-25)
