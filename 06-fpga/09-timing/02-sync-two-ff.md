---
book: fpga
chapter: 9
id: 9-2
title: 外から来る信号はフリップフロップ 2 段で受ける
tier: 50
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 9-2 外から来る信号はフリップフロップ 2 段で受ける

> [!WARNING]
> **この題は実機で組んでいない。** 回路を Verilator で動かし、合成・配置配線・ビットストリーム作りまで
> 手元の PC で通した。書き込みと AD3 での測定はしていない。
> 「見るべき値」はシミュレーションの値と計算値で、測った値ではない。
> **シミュレーションでは、メタステーブル (9-1) は起きない。** 2 段で受ける理由の中心は、実機でしか見えない。

押しボタン・外の IC・別のクロックの回路の信号は、FPGA のクロックと無関係な時刻に変わる。
これを**非同期の入力**と呼ぶ (2-10 でそのままは受けられないと言った信号)。

非同期の入力を FF の D につなぐと、窓 (9-1) の中で D が変わることがある。
すると FF の出力が 0 とも 1 とも決まらない時間ができる (メタステーブル。9-6)。
この出力を中の回路が何本もの線で受けると、**線によって 0 と読むものと 1 と読むものが分かれ**、回路は想定していない状態に入る。

対策は FF を **2 段つなぐ**こと (2 段の同期回路、2-FF シンクロナイザ)。

- 1 段目は窓を破るかもしれない。出力が不確かになってもよい
- 2 段目は、1 段目が落ち着くのを 1 クロック待ってから取り込む。出力が決まらない確率は十分に小さい
- 中の回路は **2 段目の出力だけ**を使う

この題では 2 段の同期回路を作り、AD3 の Patterns の信号を通して、入力から 1 段目・2 段目の出力までの遅れを測る。

## 説明

- 入力が変わってから 2 段目の出力が変わるまでは **1 クロックより長く 2 クロック以下**。
  1 段目が取り込む立ち上がりは入力の変化の 0〜1 クロック後のどこかで、2 段目はその 1 クロック後だから
- 27 MHz の周期は 37.04 ns なので、37.04 ns より後、74.07 ns 以内 (計算値)。これにピンのバッファの遅れが足される (測って書く)
- 1 段目と 2 段目の出力の差は、位相によらず**ちょうど 1 クロック** (37.04 ns)
- **1 クロックより短いパルスは取りこぼすことがある**。パルスの間に立ち上がりが 1 回も入らなければ、1 段目は 1 を取り込めない。
  立ち上がりが入れば取り込まれ、出力は 1 クロックの幅になる
- 2 段で受けるのは **1 ビットの信号**だけ。バスを 1 ビットずつ受けると、ビットごとに取り込む立ち上がりがずれて値が壊れる (バスは 9-8)

## 論理図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/plantuml/02-sync-two-ff.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 非同期の入力を FF 2 段で受ける。中の回路が使うのは 2 段目の出力だけ

rectangle "async_in\n(クロックと無関係)" as IN #E8F0FE
rectangle "FF 1 段目\n(窓を破るかも)" as F1 #FFF8E1
rectangle "FF 2 段目\n(落ち着くのを待つ)" as F2 #FFF8E1
rectangle "中の回路\n(2 段目だけを使う)" as C #E6F4EA
rectangle "clk\n(27 MHz)" as CLK #E8F0FE

IN --> F1 : d
F1 --> F2 : q1
F2 --> C : q
CLK --> F1
CLK --> F2
@enduml
```

</details>

## Verilog

```verilog
// sync2.v  外から来る信号を、フリップフロップ 2 段で受ける
module sync2 (
    input  wire clk,
    input  wire d_async,   // クロックと無関係に変わる信号
    output wire q1,        // 1 段目の出力 (観察用に外へ出す)
    output wire q          // 2 段目の出力。中の回路にはこれを使う
);
    reg r1;
    reg r2;

    always @(posedge clk) begin
        r1 <= d_async;     // 1 段目: 窓を破るかもしれない
        r2 <= r1;          // 2 段目: 1 段目が落ち着くのを 1 クロック待つ
    end

    assign q1 = r1;
    assign q  = r2;
endmodule
```

- `q1` は 1 段目を測るために外へ出した。**普通の回路では出さない** (その線にも不確かな値が行く)
- 2 段の FF は近くに置く。離れると間の線が長くなり、落ち着く時間を食う (道具への指定は道具ごとに違うので扱わない)

Tang Nano 20K に載せる最上位。

```verilog
// top_sync2.v  Tang Nano 20K に載せる最上位。AD3 の Patterns からの信号を 2 段で受け、1 段目と 2 段目を外へ出す
module top_sync2 (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  async_in,   // 77 番ピン。AD3 の DIO2 (Patterns) から来る、クロックと無関係な信号
    output sync_out,   // 73 番ピン。2 段で受けた信号 (AD3 の DIO0 で読む)
    output ff1_out     // 74 番ピン。1 段目の出力 (AD3 の DIO1 で読む)
);
    sync2 u (.clk(clk), .d_async(async_in), .q1(ff1_out), .q(sync_out));
endmodule
```

制約ファイル `sync2.cst`。書き方は 8-5。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "async_in" 77;
IO_PORT "async_in" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "sync_out" 73;
IO_PORT "sync_out" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "ff1_out" 74;
IO_PORT "ff1_out" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# WSL2 の bash
verilator --lint-only -Wall top_sync2.v sync2.v
```

lint は警告 0 件で通った (Verilator 5.042)。

## テストベンチ (シミュレーション)

27 MHz のクロックと、**クロックと無関係な時刻**に変わる入力を作る。入力は 100 ns に 1、400 ns に 0 になり、
そのあと細いパルスが 3 つ (10 ns・30 ns・30 ns) 来る。入力の変化から出力の変化までの時間を数える。

```verilog
// tb_sync2.v  クロックと無関係な入力を 2 段で受ける。変わった時刻と、出てくる時刻を比べる
module tb_sync2;
    localparam real HALF = 18.5185;   // 27 MHz の半周期 (ns)。周期 37.037 ns

    reg  clk = 0;
    reg  d_async = 0;
    wire q1, q;
    real t_rise = 0, t_fall = 0;     // 入力が最後に 1 になった時刻、0 になった時刻
    integer n_edge = 0;

    sync2 u (.clk(clk), .d_async(d_async), .q1(q1), .q(q));

    always #(HALF) clk = ~clk;        // 立ち上がりは 18.5185 + 37.037 × k ns

    // 入力が変わってから、q が変わるまでの時間 (ns とクロック数) を出す
    always @(posedge d_async) t_rise = $realtime;
    always @(negedge d_async) t_fall = $realtime;
    always @(posedge q) begin
        n_edge = n_edge + 1;
        $display("%7.1f ns: Q が 1 に。入力が 1 になってから %5.1f ns (%4.2f クロック)",
                 $realtime, $realtime - t_rise, ($realtime - t_rise) / (2 * HALF));
    end
    always @(negedge q) begin
        n_edge = n_edge + 1;
        $display("%7.1f ns: Q が 0 に。入力が 0 になってから %5.1f ns (%4.2f クロック)",
                 $realtime, $realtime - t_fall, ($realtime - t_fall) / (2 * HALF));
    end

    // 入力は 27 MHz のクロックとは無関係な時刻に変える
    initial begin
        $dumpfile("sync2.vcd");
        $dumpvars(0, tb_sync2);
        #100.0 d_async = 1;           // 長く 1
        #300.0 d_async = 0;           // 400 ns
        #300.0 d_async = 1;           // 700 ns: 10 ns の細いパルス
        #10.0  d_async = 0;           // 710 ns
        #90.0  d_async = 1;           // 800 ns: 30 ns のパルス (1 クロックより短い)
        #30.0  d_async = 0;           // 830 ns
        #30.0  d_async = 1;           // 860 ns: 30 ns のパルス
        #30.0  d_async = 0;           // 890 ns
        #100.0 d_async = 1;           // 990 ns: 長く 1
        #200.0 $display("Q の変わり目 %0d 回", n_edge);
        $finish;
    end
endmodule
```

```bash
# WSL2 の bash
verilator --timescale 1ns/1ps --binary --timing --trace --top-module tb_sync2 sync2.v tb_sync2.v
./obj_dir/Vtb_sync2
```

```text
  166.7 ns: Q が 1 に。入力が 1 になってから  66.7 ns (1.80 クロック)
  463.0 ns: Q が 0 に。入力が 0 になってから  63.0 ns (1.70 クロック)
  907.4 ns: Q が 1 に。入力が 1 になってから  47.4 ns (1.28 クロック)
  944.5 ns: Q が 0 に。入力が 0 になってから  54.5 ns (1.47 クロック)
 1055.6 ns: Q が 1 に。入力が 1 になってから  65.6 ns (1.77 クロック)
Q の変わり目 5 回
```

## シミュレーションの波形

VCD をロジックアナライザの画面の形に描いた (シミュレーションの値)。IN は入力、Q1 は 1 段目、Q は 2 段目の出力。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/02-sync-two-ff-1.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 Q は Q1 のちょうど 1 クロック後。700 ns と 800 ns のパルスは取りこぼされた
device: generic
time: 120ns/div
signals:
  CLK: edges 0s=0 18.519ns=1 37.038ns=0 55.557ns=1 74.076ns=0 92.595ns=1 111.114ns=0 129.633ns=1 148.152ns=0 166.671ns=1 185.19ns=0 203.709ns=1 222.228ns=0 240.747ns=1 259.266ns=0 277.785ns=1 296.304ns=0 314.823ns=1 333.342ns=0 351.861ns=1 370.38ns=0 388.899ns=1 407.418ns=0 425.937ns=1 444.456ns=0 462.975ns=1 481.494ns=0 500.013ns=1 518.532ns=0 537.051ns=1 555.57ns=0 574.089ns=1 592.608ns=0 611.127ns=1 629.646ns=0 648.165ns=1 666.684ns=0 685.203ns=1 703.722ns=0 722.241ns=1 740.76ns=0 759.279ns=1 777.798ns=0 796.317ns=1 814.836ns=0 833.355ns=1 851.874ns=0 870.393ns=1 888.912ns=0 907.431ns=1 925.95ns=0 944.469ns=1 962.988ns=0 981.507ns=1 1000.03ns=0 1018.54ns=1 1037.06ns=0 1055.58ns=1 1074.1ns=0 1092.62ns=1 1111.14ns=0 1129.66ns=1 1148.18ns=0 1166.7ns=1 1185.22ns=0
  IN: edges 0s=0 100ns=1 400ns=0 700ns=1 710ns=0 800ns=1 830ns=0 860ns=1 890ns=0 990ns=1
  Q1: edges 0s=0 129.633ns=1 425.937ns=0 870.393ns=1 907.431ns=0 1018.54ns=1
  Q: edges 0s=0 166.671ns=1 462.975ns=0 907.431ns=1 944.469ns=0 1055.58ns=1
cursors: [140ns, 180ns]
```

</details>

## 見るべき値 (シミュレーションを実行して得た値)

| 入力の変化 | Q1 が変わる | Q が変わる | 入力から Q まで | 起きたこと |
| --- | --- | --- | --- | --- |
| 100 ns (0 → 1) | 129.6 ns | 166.7 ns | 66.7 ns (1.80 クロック) | 取り込まれた |
| 400 ns (1 → 0) | 425.9 ns | 463.0 ns | 63.0 ns (1.70 クロック) | 取り込まれた |
| 700 ns から 10 ns のパルス | — | — | — | **取りこぼした** (立ち上がりの 685.2 ns と 722.2 ns の間に入った) |
| 800 ns から 30 ns のパルス | — | — | — | **取りこぼした** (立ち上がりの 796.3 ns と 833.3 ns の間に入った) |
| 860 ns から 30 ns のパルス | 870.4 ns で 1、907.4 ns で 0 | 907.4 ns で 1、944.5 ns で 0 | 47.4 ns (1 になる側) | 取り込まれ、出力は 1 クロック (37 ns) の幅になった |
| 990 ns (0 → 1) | 1018.5 ns | 1055.6 ns | 65.6 ns (1.77 クロック) | 取り込まれた |

- 取り込まれた 5 回の遅れ (47.4〜66.7 ns) は計算値の範囲に入り、Q は Q1 のちょうど 1 クロック後に変わった
- 図2のカーソル X1 = 140 ns では IN = 1・Q1 = 1・Q = 0。X2 = 180 ns では Q = 1
- 同じ 30 ns のパルスが、800 ns からは取りこぼされ、860 ns からは取り込まれた。入るかどうかは**クロックとの位相で決まる**。
  取りこぼしたくなければ、パルスを 1 クロック以上の幅にする
- クロックの半周期は `#(18.5185)` と書いたが、時間の精度 1 ps で丸められて 18.519 ns になった (周期は 37.038 ns)

**見せられないこと**: メタステーブル (Verilator は 0 と 1 の 2 値)。2 段にしなかった場合の壊れ方も見えない。実機の波形は 9-6 で測る。

## 合成と配置配線

8-25 の 20K の 4 手のうち 3 手を通した (OSS CAD Suite の yosys 0.70+16・nextpnr 0.11.1-179・gowin_pack。書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_sync2.v sync2.v; synth_gowin -family gw2a -top top_sync2 -json t.json; stat"
nextpnr-himbaechel --json t.json --write p.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=sync2.cst --freq 27
gowin_pack -d GW2A-18C -o t.fs p.json
```

- 合成した結果は DFF 2・IBUF 2・OBUF 2・LUT 0。FF が 2 段とも残った
- 配置配線の使った量は DFF 2・IOB 4・LUT4 0
- 配置配線の見積りの `Max frequency for clock` は 1216.54 MHz (PASS at 27.00 MHz)。FF から FF へ線が 1 本あるだけの経路の値で
  (nextpnr は FF の手前の LUT を素通りする遅れ 0.37 ns も数える)、
  実機でここまで回るという意味ではない (9-3)
- 入力のピン (`async_in`) からの経路は、この見積りに含まれない

## 回路図

8-3 の接続に、AD3 の DIO2 (Patterns の出力) から IO77 (並び 05) への線を足した。DIO0・DIO1 (Logic) で IO73・IO74 を読む。
ヘッダの IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/02-sync-two-ff-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 DIO2 を IO77 へ。DIO0 は 2 段目、DIO1 は 1 段目を読む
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
| — | ジャンパ線 | 9 本 | GND 3 本、DIO 3 本、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3) |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | DIO2 は Patterns (出力)、DIO0・DIO1 は Logic (入力) |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。
AD3 の DIO は **3.3 V** にそろえる (0-4)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/02-sync-two-ff-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 配線は 8-3 のまま、DIO2 (i14) を足す。IO77 は下の列の並び 05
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
    label: AD3 Logic・Patterns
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

- 緑 (IO73・2 段目)・黄 (IO74・1 段目) は Logic の入力、青 (IO77) は Patterns の出力
- 信号は 1 MHz 以下で、ブレッドボードの範囲 (3 MHz 以下) に収まる。27 MHz のクロックはボードの上だけを通る
- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め)。
  **`5V` のピンから入れてボードが動くかは確かめていない** (8-3)。書き込みには USB-C のケーブルが要る
- 20K の `5V` は並び 40 (10 列)、`GND` は並び 39 (11 列)

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの対応・制約ファイル (図6・図7)</summary>

9K (8-2) では、8-3 の図4 と同じ置き方 (full のブレッドボードの `@ b10`。左の 1〜9 列に電池とダイオード) で、DIO0〜DIO2 を下の列の並び 01〜03 へつなぐ。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/02-sync-two-ff-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図6 9K で組むとき。DIO2 を IO36 へ、DIO0・DIO1 で IO38・IO37 を読む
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

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/02-sync-two-ff-2.svg)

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
    label: AD3 Logic・Patterns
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
| `sync_out` (DIO0) | IO73 (並び 01) | IO38 (並び 01) |
| `ff1_out` (DIO1) | IO74 (並び 02) | IO37 (並び 02) |
| `async_in` (DIO2) | IO77 (並び 05) | IO36 (並び 03) |

制約ファイルで替わるのは `IO_LOC` の 4 行だけ (`IO_PORT` の行は 20K と同じ)。置き場は `sim/02-sync-two-ff.cst`。
最上位の `top_sync2.v` は同じ物を使う (ピンの番号は注釈が違うだけ)。

```text
IO_LOC "clk" 52;
IO_LOC "async_in" 36;
IO_LOC "sync_out" 38;
IO_LOC "ff1_out" 37;
```

合成・配置配線は 8-4 の 3 手で通した (yosys 0.70+16・nextpnr 0.11.1-179。書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_sync2.v sync2.v; synth_gowin -top top_sync2 -json t.json; stat"
nextpnr-himbaechel --json t.json --write p.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=sync2.cst --freq 27
gowin_pack -d GW1N-9C -o t.fs p.json
```

- 合成した結果は 20K と同じ DFF 2・IBUF 2・OBUF 2・LUT 0
- 配置配線の見積りの `Max frequency for clock` は 521.38 MHz (20K は 1216.54 MHz)。どちらも FF から FF へ線が 1 本あるだけの経路の値である (9K で LUT を素通りする遅れは 0.62 ns)
- 9K の `5V` は並び 31 (27 列)、`GND` は並び 26 (32 列) で、20K と場所が違う (8-3)
- **右の列の `IO79`〜`IO86` は 1.8 V** なので、この題の線には使わない (0-3)。IO36〜IO38 は 3.3 V
- 書き込むときのボードの名前は `tangnano9k` (未実行)

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Patterns | DIO2 を Enable。種類は Clock、周波数 1 MHz、デューティ 50 %。出力は 3.3 V (0-4)。AD3 の内部のクロックで動き、FPGA の 27 MHz とは無関係 |
| Logic | DIO0・DIO1・DIO2 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 20 ns/div (窓 200 ns)。DIO2 の立ち上がりの前 40 ns から |
| 標本化 | 125 MS/s (AD3 の Logic の上限)。1 標本 = 8 ns |
| トリガ | DIO2 の立ち上がり (繰り返し) |

## Logic に見えるはずの画面

図5は、図2の最初の変化 (100 ns。IN → Q1 が 29.6 ns、IN → Q が 66.7 ns) を AD3 の 8 ns 刻みで読んだ形で、
DIO1 は 32 ns、DIO0 は 72 ns の標本で初めて 1 になる。実機では AD3 と FPGA のクロックが独立なので、トリガのたびに遅れが変わる。
**図の値はシミュレーションの位相の例である。**

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/02-sync-two-ff-2.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図5 DIO2 の立ち上がりを 0 に。DIO1 は 32 ns、DIO0 は 72 ns の標本で 1
device: ad3
time: 20ns/div
start: -40ns
sample: 125MHz
signals:
  IN:  dio2 pattern 000001 bit 8ns from -40ns
  FF1: dio1 pattern 0000000001 bit 8ns from -40ns
  OUT: dio0 pattern 000000000000001 bit 8ns from -40ns
cursors: [48ns, 88ns]
trigger: IN rising at 0s
```

</details>

## 見るべき値

シミュレーションの値と計算値 (実測ではない)。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| クロックの周期 | 37.04 ns | 1 ÷ 27 MHz (計算値) |
| IN → DIO1 (1 段目) | 0 より大きく 37.04 ns 以下 (+ ピンの遅れ) | 計算値。**ピンの遅れは測って書く** |
| IN → DIO0 (2 段目) | 37.04 ns より大きく 74.07 ns 以下 (+ ピンの遅れ) | 計算値。シミュレーションでは 47.4〜66.7 ns |
| DIO0 − DIO1 | 37.04 ns (計算値)。8 ns 刻みで読む | 同上 |
| 細いパルスの取りこぼし | 1 クロック (37 ns) より短いと起きうる | シミュレーション |
| 取りこぼしが実機で起きる割合 | 測って書く | Patterns のパルス幅を 10〜60 ns で変えて、DIO0 が反応する割合を数える |

実機では DIO1 と DIO0 の遅れを 10 回ほど取り、最小と最大を書き加える。範囲が計算値に収まり、
DIO0 − DIO1 が 37.04 ns に近いことを確かめる (8 ns 刻みなので、1 回の値は ±8 ns ほどぶれる)。

## シミュレーションでの確かめ (対象外を含む)

本文の 3 つのファイルを Verilator 5.042 と Yosys 0.70+16 で走らせ直した。置き場は `sim/02-sync-two-ff.v` `sim/02-sync-two-ff-top.v` `sim/02-sync-two-ff-tb.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、`top_sync2.v` と `sync2.v`) | 警告 0 件 | 0 件 | 合った |
| Q の変わり目 | 166.7・463.0・907.4・944.5・1055.6 ns の 5 回 | 同じ | 合った |
| 入力から Q までの遅れ | 66.7・63.0・47.4・54.5・65.6 ns | 同じ | 合った |
| Q1 の変化 | 129.6・425.9・870.4・907.4・1018.5 ns | 同じ | 合った |
| 700・800 ns のパルス | 取りこぼし | Q1・Q に変化なし | 合った |
| 図5 | 29.6 ns・66.7 ns を 8 ns 刻みで読む | 29.6 → 32、66.7 → 72 | 合った |
| 20K の合成 (`synth_gowin -family gw2a`、Yosys 0.70+16) | DFF 2・IBUF 2・OBUF 2・LUT 0 | 同じ | 合った |
| 20K の配置配線 (nextpnr-himbaechel 0.11.1-179、`GW2AR-LV18QN88C8/I7`、`--freq 27`) | `Max frequency` 1216.54 MHz (PASS at 27.00 MHz)・DFF 2・IOB 4・LUT4 0 | 同じ | 合った |
| 20K の `gowin_pack -d GW2A-18C` | ビットストリームができる | `.fs` ができた (4,618,824 バイト。書き込みは未実行) | 合った |
| 9K の合成 (`synth_gowin`、Yosys 0.70+16) | DFF 2・IBUF 2・OBUF 2・LUT 0 | 同じ (cells 6) | 合った |
| 9K の配置配線 (nextpnr-himbaechel 0.11.1-179、`--freq 27`) | `Max frequency` 521.38 MHz (PASS at 27.00 MHz) | 同じ。LUT4 0・DFF 2 | 合った |
| 9K の `gowin_pack` | ビットストリームができる | `.fs` ができた (書き込みは未実行) | 合った |

制約ファイルは 20K が `sim/02-sync-two-ff-20k.cst`、9K が `sim/02-sync-two-ff.cst`。
確かめていない数: ピンの遅れ・AD3 での実測・メタステーブルの波形 (実機が要る)。

## 出典

自作。2 段の同期回路 (2-FF シンクロナイザ) は、非同期の 1 ビットの信号をクロックに合わせる定番の作り方である。
AD3 の Logic の標本化の上限 (125 MS/s) は logic-fence の早見表の `ad3` の欄による。

参考: [Clock domain crossing (Wikipedia)](https://en.wikipedia.org/wiki/Clock_domain_crossing)、[Metastability (electronics) (Wikipedia)](https://en.wikipedia.org/wiki/Metastability_(electronics))、[Verilator のマニュアル](https://www.verilator.org/guide/latest/)
