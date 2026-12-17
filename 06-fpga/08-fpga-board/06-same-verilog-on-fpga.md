---
book: fpga
chapter: 8
id: 8-6
title: Pico 2 で動かした同じ Verilog を FPGA で動かす
tier: 50
source: 自作 (TD4.v は Soft-FPGA-TD4 のもの。元は asfdrwe の simpleTD4、MIT ライセンス)
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 8-6 Pico 2 で動かした同じ Verilog を FPGA で動かす

> [!WARNING]
> **この題は実機で組んでいない。** Verilator で動かして値を確かめ、合成・配置配線・ビットストリーム作りまで
> 手元の PC で通した。書き込みと、DIP スイッチ・LED・AD3 での確かめは実行していない。
> 「見るべき値」はシミュレーションの値で、測った値ではない。

第 5 章では、1-1 のゲート (5-4) と 4 ビット CPU の TD4 (5-8) を Pico 2 の Soft-FPGA で動かした。
この題では、**同じ `gates.v` を 1 行も変えずに** Tang Nano 20K に載せる。TD4 の `TD4.v` を同じように載せるのは 8-22 に分けた (8-7 が 8-22 の TD4 の数を使うので、8-22 は 8-7 より先に読む)。

変えるのは Verilog の外側だけである。Pico 2 では C++ の主ループ (`main.cpp`) が GPIO を読んで Verilog の入力に渡し、
出力を GPIO に書き、クロックを刻んでいた (5-3)。FPGA では、その役を最上位のモジュール (`top_*.v`) と制約ファイル (`*.cst`) が受け持つ。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

| 役 | Pico 2 (Soft-FPGA-TD4 の `main.cpp`) | Tang Nano 20K |
| --- | --- | --- |
| ピンを決める | `pins[4] = {2, 3, 4, 5}` などの配列 | 制約ファイルの `IO_LOC` (8-5) |
| DIP スイッチのプルアップ | `gpio_pull_up()` | 制約ファイルの `PULL_MODE=UP` |
| ON を 1 にする | `!gpio_get()` で反転 | 最上位で `~sw_n` |
| クロック | 主ループで `top->clock` を反転し `sleep_ms(100)` (周期 200 ms) | 2-7 の `blink` を 5 Hz で回した信号 (周期 200 ms) |
| リセット | 主ループの 1・2 クロック目で `reset_n` を 0 にする | ボードの押しボタン (88 番ピン、押すと 1) を反転して `reset_n` へ (8-22) |
| LED | ブレッドボードの LED 4 個 | ボードに載っている LED 6 個のうち 4 個 (0 で点く) |

Pico 2 の列は [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) の `verilator-TD4/main.cpp` から読んだ (クロックとリセットの行は 8-22 の TD4 で使う)。
LED はボードの物を使うので、ブレッドボードには DIP スイッチだけを挿す。同じ値をヘッダのピンにも出し、AD3 で読む。

## Verilog

`gates.v` は 1-1 のものをそのまま使う (ここには写さない)。新しく書くのは最上位だけ。

### top_gates.v — 1-1 のゲート

```verilog
// Tang Nano 20K (9K でも同じ) に 1-1 の gates を載せる最上位。gates.v は 1-1 のまま変えない
module top_gates (
    input  [3:2] sw_n,      // DIP スイッチの 1 番と 2 番。ON で 0 (FPGA の中でプルアップ)
    output [3:0] led_n,     // ボードの LED。0 で点く
    output [3:0] out        // 同じ値をヘッダにも出す。AD3 で読む
);
    wire       a = ~sw_n[3];    // DIP の 1 番
    wire       b = ~sw_n[2];    // DIP の 2 番
    wire [3:0] y;

    gates g (.a(a), .b(b), .y_and(y[3]), .y_or(y[2]), .y_not(y[1]));
    assign y[0] = 1'b0;         // 4 つ目は使わない

    assign led_n = ~y;
    assign out   = y;
endmodule
```

### 制約ファイル

`gates.cst`。TD4 用の制約ファイル (クロック・ボタン・DIP スイッチの 3・4 番・`td4_clk` の行を足した物) は 8-22 で扱う。

```text
IO_LOC "sw_n[3]" 25;
IO_PORT "sw_n[3]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "sw_n[2]" 29;
IO_PORT "sw_n[2]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 15;
IO_PORT "led_n[0]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 16;
IO_PORT "led_n[1]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 17;
IO_PORT "led_n[2]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[3]" 18;
IO_PORT "led_n[3]" PULL_MODE=UP DRIVE=8;
IO_LOC "out[3]" 73;
IO_PORT "out[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out[2]" 74;
IO_PORT "out[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out[1]" 77;
IO_PORT "out[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out[0]" 27;
IO_PORT "out[0]" IO_TYPE=LVCMOS33 DRIVE=8;
```

- DIP スイッチはヘッダの IO25・IO29・IO30・IO31 (並び 10・12〜14)。FPGA の中でプルアップし、ON にすると GND に落ちて 0 になる。gates が使うのは 1 番・2 番 (IO25・IO29) だけ
- **ヘッダの IO26 (並び 11) は DIP スイッチに使わない。** HDMI の差し込み口の接続検出 (HPD) の線と共用で、ボードの上で 5.1 kΩ を通して GND につながる (8-2)。
  中のプルアップはこれに負け、スイッチを開いていても ON と読まれる (2026-12-17 に実機で、IO26 を使った TD4 の回路で確かめた。IO31 に替えると正しく読めた)
- ボードの LED は 15・16・17・18 番 (6 個のうち 4 個。8-25)
- AD3 で読むピンは、ヘッダの IO73・IO74・IO77・IO27・IO28 (並び 01・02・05・08・09)。20K のヘッダのピンは全部 3.3 V (8-2)
- ヘッダの IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。IO85 (並び 04) は TF カードの差し込み口と共用なので、これも飛ばした
- 20K のヘッダの IO15・IO16 (並び 06・07) と IO17・IO20・IO19・IO18 (並び 15〜18) は、ボードの LED と同じピン (8-25)。
  外へ出す信号や DIP スイッチに使うと LED も一緒に点くので、避けた

### lint

```bash
# WSL2 の bash
verilator --lint-only -Wall top_gates.v gates.v
```

`top_gates.v` と `gates.v` は警告 0 件。

## 動かす (シミュレーション)

DIP スイッチの 1 番・2 番の 4 通りで、`out` を見る。

```verilog
// DIP の 1 番・2 番の 4 通りで、out (AND・OR・NOT・0) を見る
module tb_gates;
    reg  [3:2] sw_n;
    wire [3:0] led_n;
    wire [3:0] out;
    integer i;

    top_gates u (.sw_n(sw_n), .led_n(led_n), .out(out));

    initial begin
        for (i = 0; i < 4; i = i + 1) begin
            sw_n = ~i[1:0];           // i の 1 のビットの DIP を ON にする
            #1 $display("DIP1=%b DIP2=%b  out=%b (AND OR NOT 0)  led_n=%b", i[1], i[0], out, led_n);
        end
        $finish;
    end
endmodule
```

```bash
# WSL2 の bash
verilator --binary --timing --top-module tb_gates tb_gates.v top_gates.v gates.v
./obj_dir/Vtb_gates
```

```text
DIP1=0 DIP2=0  out=0010 (AND OR NOT 0)  led_n=1101
DIP1=0 DIP2=1  out=0110 (AND OR NOT 0)  led_n=1001
DIP1=1 DIP2=0  out=0100 (AND OR NOT 0)  led_n=1011
DIP1=1 DIP2=1  out=1100 (AND OR NOT 0)  led_n=0011
```

1-1 の真理値表と同じ (`out[1]` の NOT は DIP の 1 番だけを見る)。`led_n` は `out` の反転で、1 の LED が点く。

## 合成・配置配線

8-4 と同じ 3 手を 20K の打ち方 (`-family gw2a`・`GW2AR-LV18QN88C8/I7`・`GW2A-18C`) で通した
(yosys 0.70+16・nextpnr 0.11.1-179・gowin_pack。最上位は `top_gates`、制約は `gates.cst`。書き込みは未実行)。
合成すると LUT1 × 1・LUT2 × 4 で、FF は 0。nextpnr の数え方では LUT4 5・IOB 10。クロックが無いので、nextpnr の最高の周波数の見積りは出ない。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/06-same-verilog-on-fpga-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 DIP スイッチで FPGA のピンを GND に落とす。AD3 は出力 4 本と TD4 のクロックを読む
parts:
  AD:
    type: device
    at: 4,4.25
    label: AD3
    pins: [DIO3, DIO2, DIO1, DIO0, DIO4, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  SW1: dip-switch4 5.8,6.63 mirror
  G1: ground 5,7.55
  G2: ground 10.5,5
wires:
  - AD.DIO3 -- U1.IO73
  - AD.DIO2 -- U1.IO74
  - AD.DIO1 -| 6.6,4.75
  - U1.IO77 -- 6.6,4.75
  - AD.DIO0 -| 6.3,5.5
  - U1.IO27 -- 6.3,5.5
  - AD.DIO4 -| 6,5.75
  - U1.IO28 -- 6,5.75
  - SW1.A1 -| 6.6,6
  - U1.IO25 -- 6.6,6
  - SW1.A2 -| 6.6,6.5
  - U1.IO29 -- 6.6,6.5
  - SW1.A3 -| 6.6,6.75
  - U1.IO30 -- 6.6,6.75
  - SW1.A4 -| 6.6,7
  - U1.IO31 -- 6.6,7
  - AD.GND -| 5,7.55
  - SW1.B1 -| 5,7.55
  - SW1.B2 -| 5,7.55
  - SW1.B3 -| 5,7.55
  - SW1.B4 -| 5,7.55
  - U1.GND39 -| 10.5,5
```

</details>

- DIP スイッチの k 番は `Ak` と `Bk` の間の接点。A の側を FPGA のピンへ、B の側をまとめて GND に落とす。プルアップの抵抗は FPGA の中 (`PULL_MODE=UP`) なので、図に抵抗は無い
- U1 の左の数 (`01`〜`40`) はヘッダの並び (端から数えた順番)。DIP スイッチは並び 10・12〜14、AD3 は並び 01・02・05・08・09 で、どちらも左の列に並ぶ
- AD3 の GND は DIP スイッチの GND と同じ線で GND に落とす。ボードの GND は `GND39` (並び 39)
- DIP スイッチの 3・4 番と `td4_clk` (IO28 → DIO4) は 8-22 の TD4 で使う。この題では 1・2 番と `out` だけを見る
- 図に無い物: ボードの LED (15・16・17・18 番)・27 MHz のクロック (4 番)・押しボタン (88 番) は、ボードの上で FPGA につながっている

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み (書き込んだあとは電池でも動かせる)。LED はボードの物を使う |
| SW1 | DIP スイッチ 4 連 (2.54 mm ピッチ、8 ピン) | 1 | TD4 の入力 (gates では 1 番と 2 番だけ) |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 約 19 本 | 電池の + の 3 本を含む |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |
| AD | Analog Discovery 3 | 1 | Logic で `out` と `td4_clk` を読む |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。
ブレッドボードの + レールには電池の電圧 (約 4.2 V、計算値) だけが来て、ボードの `5V` のピンへ入る。DIP スイッチは FPGA のピンを GND に落とすだけで、+ レールにはつながない。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/06-same-verilog-on-fpga-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 DIP スイッチはヘッダの並び 10・12〜14、AD3 は 01・02・05・08・09。電池でも動かせる
board: full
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
  SW1: dip-switch4 @ e32 r180
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO2, DIO1, DIO0, DIO4, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t36 -- -b36 black
  - a32 -- -t32 black
  - a33 -- -t33 black
  - a34 -- -t34 black
  - a35 -- -t35 black
  - j19 -- j35 yellow [v24]
  - j21 -- j34 orange [v17]
  - j22 -- j33 yellow [v10]
  - j23 -- j32 orange [v3]
  - AD.DIO3 -- i10 green
  - AD.DIO2 -- i11 green
  - AD.DIO1 -- i14 green
  - AD.DIO0 -- i17 green
  - AD.DIO4 -- i18 purple
  - AD.GND -- -b24 black
```

</details>

- Tang Nano 20K の置き方は 8-3 と同じ (`@ b10`、電池は左の 1〜9 列)。DIP スイッチは溝をまたいで 32〜35 列に挿す。1〜4 番 (A の側) が下の列
- 下の列 (A) にヘッダの並び 10・12〜14 (`j19`・`j21`〜`j23`) から黄と橙の線を交互に引く。上の列 (B) は a 行から上の − レールへ落とす
- 上の − レールは a11 で GND (並び 39) につながる。下の − レールとは 36 列でつなぐ。AD3 の GND は下の − レールへ
- AD3 の DIO3〜DIO0 と DIO4 は、ヘッダの並び 01・02・05・08・09 (`i10`・`i11`・`i14`・`i17`・`i18`) につなぐ。IO75 (並び 03) は BL616 の起動の切り替え、IO85 (並び 04) は TF カード、IO15・IO16 (並び 06・07) はボードの LED につながるので飛ばす
- 線の色: 黒は GND だけ。黄と橙は DIP スイッチ、緑は AD3 の DIO0〜DIO3、紫は TD4 のクロック。赤は電池からボードの `5V` までの + だけ
- 63 列の full のブレッドボードで、レールが中央で切れている品は、切れ目を線でまたぐ (図2 は − レールを 36 列まで使う)
- 半分 (30 列) のブレッドボードには収まらない。Tang Nano 20K が 29 列まで覆うので、DIP スイッチの 4 列が入らない
- 流れる電流は、ON の DIP スイッチ 1 個につき FPGA の中のプルアップの電流だけで、ごく小さい。信号は 5 Hz で、ブレッドボードの範囲 (3 MHz 以下) に収まる
- 電池の配線は 8-3 の「電池で動かす」と同じ。USB と電池を同時につないだときの逆流止めが D<sub>1</sub> で、`5V` のピンから入れて動くかは確かめていない

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・制約ファイル (図3・図4)</summary>

9K も 10 列から挿す (`@ b10`)。電池の配線は 8-3 の図4 と同じ (左の 1〜9 列)。AD3 はヘッダの並び 01〜05 (`j10`〜`j14`) につなぐ。
DIP スイッチはヘッダの IO51・IO53・IO54・IO55 (並び 17〜20) につなぎ、37〜40 列に挿す。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/06-same-verilog-on-fpga-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 Tang Nano 9K で組むとき。DIP スイッチは IO51・IO53・IO54・IO55 へ
parts:
  AD:
    type: device
    at: 1,4.6
    label: AD3
    pins: [DIO3, DIO2, DIO1, DIO0, DIO4, GND]
    turn: mirror
  U1: tang-nano-9k 10,6
  G1: ground 3.2,6.6
  G2: ground 12.5,9
  DIP1: port 7.5,7.08
  DIP2: port 7.5,7.32
  DIP3: port 7.5,7.56
  DIP4: port 7.5,7.8
  SW1: dip-switch4 5,8.8
  DIP1: port 3,8.42
  DIP2: port 3,8.67
  DIP3: port 3,8.92
  DIP4: port 3,9.17
  G3: ground 6.5,10
wires:
  - AD.DIO3 -| 4.5,3.24
  - U1.IO38 |- 4.5,3.24
  - AD.DIO2 -| 5,3.48
  - U1.IO37 |- 5,3.48
  - AD.DIO1 -| 5.5,3.72
  - U1.IO36 |- 5.5,3.72
  - AD.DIO0 -| 6,3.96
  - U1.IO39 |- 6,3.96
  - AD.DIO4 -| 6.5,4.2
  - U1.IO25 |- 6.5,4.2
  - AD.GND -| 3.2,6.6
  - U1.GND |- 12.5,8.52 -- 12.5,9
  - U1.IO51 |- 7.5,7.08
  - U1.IO53 |- 7.5,7.32
  - U1.IO54 |- 7.5,7.56
  - U1.IO55 |- 7.5,7.8
  - SW1.A1 |- 3,8.42
  - SW1.A2 |- 3,8.67
  - SW1.A3 |- 3,8.92
  - SW1.A4 |- 3,9.17
  - SW1.B1 -| 6.5,10
  - SW1.B2 -| 6.5,10
  - SW1.B3 -| 6.5,10
  - SW1.B4 -| 6.5,10
```

</details>

- 線で結ぶ代わりに、**同じ名前の端子 (白丸と名前) どうしがつながっている**。U1 の IO51 (並び 17) の `DIP1` は、SW1 の A1 の `DIP1` とつながる

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/06-same-verilog-on-fpga-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 9K で組むとき。DIP スイッチはヘッダの並び 17〜20 へ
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
  SW1: dip-switch4 @ e37 r180
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO3, DIO2, DIO1, DIO0, DIO4, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t42 -- -b42 black
  - a37 -- -t37 black
  - a38 -- -t38 black
  - a39 -- -t39 black
  - a40 -- -t40 black
  - j26 -- j40 yellow [v24]
  - j27 -- j39 orange [v17]
  - j28 -- j38 yellow [v10]
  - j29 -- j37 orange [v3]
  - AD.DIO3 -- j10 green
  - AD.DIO2 -- j11 green
  - AD.DIO1 -- j12 green
  - AD.DIO0 -- j13 green
  - AD.DIO4 -- j14 purple
  - AD.GND -- -b19 black
```

</details>

| 信号 | 20K | 9K | 替わる所 |
| --- | --- | --- | --- |
| `out[3]`〜`out[0]` | 73・74・77・27 番 (ヘッダの並び 01・02・05・08) | 38・37・36・39 番 (ヘッダの並び 01〜04) | ヘッダ |
| `td4_clk` | 28 番 (ヘッダの並び 09) | 25 番 (ヘッダの並び 05) | ヘッダ |
| `sw_n[3]`〜`sw_n[0]` | 25・29・30・31 番 (ヘッダの並び 10・12〜14) | 51・53・54・55 番 (ヘッダの並び 17〜20) | ヘッダ |
| `led_n[0]`〜`led_n[3]` | 15・16・17・18 番 | 10・11・13・14 番 | ボードの上 |
| `clk`・ボタン (TD4 だけ) | 4 番・88 番 (押すと 1) | 52 番・4 番 (**押すと 0**) | ボードの上 |

- 下の列 (A) に ヘッダの並び 17〜20 (`j26`〜`j29`) から黄と橙の線を交互に引く。上の − レールは a32 で GND (並び 26) につながり、下の − レールとは 42 列でつなぐ
- Tang Nano 9K は 36 列まで覆うので、9K でも半分 (30 列) のブレッドボードには収まらない
- ボードの LED は Sipeed の例 (TangNano-9K-example) の `led[0]`〜`led[3]` と同じ 10・11・13・14 番
- 9K の右の列の `IO79`〜`IO86` (BANK3) は 1.8 V なので使わない (0-3)。使ったピンはどれも 3.3 V
- 書き込みは `openFPGALoader -b tangnano9k` (未実行)

9K の `td4.cst` (TD4 用)。`gates.cst` は、このうち `sw_n[3]` `sw_n[2]` `led_n` `out` の行だけを残した物。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "sw_n[3]" 51;
IO_PORT "sw_n[3]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "sw_n[2]" 53;
IO_PORT "sw_n[2]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "sw_n[1]" 54;
IO_PORT "sw_n[1]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "sw_n[0]" 55;
IO_PORT "sw_n[0]" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "led_n[0]" 10;
IO_PORT "led_n[0]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[1]" 11;
IO_PORT "led_n[1]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[2]" 13;
IO_PORT "led_n[2]" PULL_MODE=UP DRIVE=8;
IO_LOC "led_n[3]" 14;
IO_PORT "led_n[3]" PULL_MODE=UP DRIVE=8;
IO_LOC "out[3]" 38;
IO_PORT "out[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out[2]" 37;
IO_PORT "out[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out[1]" 36;
IO_PORT "out[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out[0]" 39;
IO_PORT "out[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "td4_clk" 25;
IO_PORT "td4_clk" IO_TYPE=LVCMOS33 DRIVE=8;
```

`top_gates.v` はボタンもクロックも使わないので、9K でも 1 行も変えない。9K の打ち方 (8-4 の 9K の小節) で通した結果は、合成 LUT1 × 1・LUT2 × 4・FF 0 (yosys 0.70+16)、nextpnr の数え方で LUT4 5・IOB 10 で、20K と同じ。

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0〜DIO4 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| バス | `OUT` を DIO3 (上位)〜DIO0 (下位) で作り、2 進で表示 |

ゲートの回路は時間で変わらないので、Logic の図は描かない。DIP スイッチを動かし、`out` と LED が上のシミュレーションの表のとおりかを見る。

## 見るべき値

シミュレーションの値。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| ゲートの `out` | DIP 1・2 が ON・ON で 1100、ON・OFF で 0100、OFF・ON で 0110、OFF・OFF で 0010 | ゲートのシミュレーション |
| Pico 2 と比べて変えた Verilog の行 | 0 行 (`gates.v`) | 書いた物 |

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.042・Verilator 5.053・Icarus Verilog 14.0 (devel)・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179 で、本文の `top_gates.v` `tb_gates.v` を走らせ直した。
`gates.v` は 1-1 のものを使った。置き場は `sim/06-same-verilog-on-fpga-gates.v` `sim/06-same-verilog-on-fpga-gates-tb.v`、
20K の制約は `sim/06-same-verilog-on-fpga-gates-20k.cst`、9K の制約は `sim/06-same-verilog-on-fpga-td4.cst` から行を抜いた物 (TD4 の分は 8-22)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`top_gates.v`、`-Wall`) | 警告 0 件 | 0 件 (Verilator 5.042・5.053) | 合った |
| ゲート 4 通り | out = 0010・0110・0100・1100、led_n はその反転 | 同じ (Verilator・Icarus Verilog) | 合った |
| 合成 `top_gates` (20K、0.70+16、`-family gw2a`) | LUT1 × 1・LUT2 × 4・FF 0 | 同じ | 合った |
| nextpnr `top_gates` (20K) | LUT4 5・IOB 10、クロックが無い | `No Fmax available; no interior timing paths found`。LUT4 5・IOB 10。`.fs` は 4,618,824 バイト | 合った |
| 合成 `top_gates` (9K、0.70+16) | LUT1 × 1・LUT2 × 4・FF 0 | 同じ | 合った |
| nextpnr `top_gates` (9K) | LUT4 5・IOB 10、クロックが無い | `No Fmax available`。LUT4 5・IOB 10 | 合った |

確かめていない数: 実機の DIP スイッチ・LED・AD3 の測定。

## 出典

自作。

- Pico 2 での動かし方: [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) の `verilator-TD4/main.cpp`
- 20K のボードの LED (15〜18 番)・クロック (4 番)・押しボタン (88 番): Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の `led/blink_leds/src/blink_leds.cst` と `hdmi/src/hdmi.cst`
- 20K のヘッダのピンの番号と電圧: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) のピン配置図
- 9K のボードの LED (10・11・13・14 番)・クロック (52 番)・押しボタン (4 番): Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の `led/src/9K_LED_project.cst`
