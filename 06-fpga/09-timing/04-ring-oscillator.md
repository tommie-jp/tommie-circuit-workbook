---
book: fpga
chapter: 9
id: 9-4
title: 伝搬の遅れを測る — インバータを並べたリングオシレータ
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 9-4 伝搬の遅れを測る — インバータを並べたリングオシレータ

> [!WARNING]
> **ブレッドボードに組んで AD3 で測ってはいない。** インバータ 1 段の遅れ (伝搬遅延) は、Tang Nano 20K の中に
> 本文の輪と数える回路を入れて測った (2026-12-17、「実機で測った値」)。9K では測っていない。
> 図4 のモデルの遅れは**わざと入れた仮の値**。

9-3 では、配置配線の道具が見積もった遅れを読んだ。この題では、FPGA の中の**インバータ 1 段の遅れ**を自分で測る。
遅れは速すぎて 1 回の変化を AD3 では見られない。そこで**インバータを奇数個、輪にして**発振させ、その周波数から 1 段の遅れを逆算する。

## 説明

- インバータを奇数個、輪につなぐ。どこかの出力が 1 なら、1 周して 0、もう 1 周して 1 に戻り、振動し続ける (**リングオシレータ**)
- 1 段の遅れを t<sub>pd</sub> とすると、変化は 1 周に N × t<sub>pd</sub> かかる。1 → 0 と 0 → 1 の 2 回で 1 周期なので、
  **周期 = 2 × N × t<sub>pd</sub>**、周波数 f = 1 ÷ (2 × N × t<sub>pd</sub>)
- 周波数は段数 N に反比例する。N を 3・5・7・9 と変えて測ると、t<sub>pd</sub> が N によらない定数かも確かめられる
- 1 段の遅れの中身は、**LUT の中の遅れと、LUT から次の LUT までの配線の遅れ**の和 (9-3 の「論理」と「配線」)。
  配線は配置で変わるので、同じ N でも配置配線のたびに値が変わりうる
- 輪の周波数はブレッドボードに出せる 3 MHz を超えるはずなので、FF を 10 段つないだカウンタ (非同期に 1/2 ずつ割る) で
  1/1024 にして外へ出す。AD3 で読んだ周波数に 1024 を掛ければ、輪の周波数になる

| 項目 | この題での値 |
| --- | --- |
| 輪の段数 N | 3・5・7・9 (`chparam` で変える) |
| 分周の段数 K | 10 (1/1024) |
| 外へ出す信号 | `div_out` (輪の周波数 ÷ 1024) |
| 1 段の遅れ | 周期 ÷ (2 × N)、輪の周波数 = 外の周波数 × 1024 から。20K で 0.51〜0.74 ns (実測) |

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/plantuml/04-ring-oscillator.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 インバータの輪 (N 段) を 1/1024 に割って、IO73 から AD3 へ

rectangle "en\n(IO77)" as EN #E8F0FE
rectangle "リング N 段\nNAND 1 + インバータ N-1" as RING #FFF8E1
rectangle "FF × 10\n(1/2 ずつ割る)" as DIV #E6F4EA
rectangle "div_out\n(IO73)" as OUT #F3E5F5

EN --> RING : 1 の間だけ発振
RING --> DIV : 輪の周波数 f
DIV --> OUT : f / 1024
@enduml
```

</details>

## Verilog

### 輪 (ring.v)

合成の道具は「反転 → 反転」のような余計な回路を消してしまい、輪も 2 つの LUT に減った (下の「消されてしまう」)。
そこで Gowin の LUT を直に置く。`LUT1` の `INIT` が `2'b01` ならインバータ、`LUT2` の `INIT` が `4'b0111` なら NAND。
置いた LUT は消されもまとめられもしない。

```verilog
// ring.v  インバータを奇数個、輪にしたリングオシレータ。en が 1 の間だけ発振する
// 段ごとに Gowin の LUT (LUT1・LUT2) を 1 個ずつ直に置く。合成の道具は、置いた LUT を消したりまとめたりしない

`ifdef VERILATOR
/* verilator lint_off DECLFILENAME */
// シミュレータには Gowin の部品が無いので、同じ働きのモデルを置く (合成の道具には読ませない)
module LUT1 #(parameter [1:0] INIT = 2'b00) (input wire I0, output wire F);
    assign F = INIT[I0];
endmodule
module LUT2 #(parameter [3:0] INIT = 4'b0000) (input wire I0, input wire I1, output wire F);
    assign F = INIT[{I1, I0}];
endmodule
/* verilator lint_on DECLFILENAME */
`endif

module ring #(
    parameter N = 5            // 段数 (奇数)
) (
    input  wire en,
    output wire y              // 輪の最後の段の出力
);
    /* verilator lint_off UNOPTFLAT */    // 輪は循環した組み合わせ回路。それが目的
    wire [N-1:0] w;                       // 各段の出力
    /* verilator lint_on UNOPTFLAT */

    // 1 段目だけ NAND (en = 0 なら w[0] は 1 に止まる)。INIT = 4'b0111 は F = ~(I0 & I1)
    LUT2 #(.INIT(4'b0111)) nand0 (.I0(w[N-1]), .I1(en), .F(w[0]));

    genvar i;
    generate
        for (i = 1; i < N; i = i + 1) begin : stage
            // INIT = 2'b01 は F = ~I0 (インバータ)
            LUT1 #(.INIT(2'b01)) inv (.I0(w[i-1]), .F(w[i]));
        end
    endgenerate

    assign y = w[N-1];
endmodule
```

- 1 段目だけを NAND にしたのは、`en` が 0 の間は輪を止めておけるようにするため (`w[0]` が 1 に止まり、輪が回らない)
- N は奇数にする。偶数だと輪は 2 つの安定した状態の一方に止まり、発振しない
- `/* verilator lint_off UNOPTFLAT */` は「循環した組み合わせ回路」の警告をわざと外す。消して `-Wall` の lint を掛けると次が出る

```text
%Warning-UNOPTFLAT: ring.v:22:18: Signal unoptimizable: Circular combinational logic: 'top_ring.r.w[0]'
```

### 分周 (half.v) と最上位 (top_ring.v)

```verilog
// half.v  入力の立ち上がりごとに反転する FF 1 個。出力は入力の 1/2 の周波数
module half (
    input  wire clk,
    output reg  q
);
    initial q = 1'b0;

    always @(posedge clk)
        q <= ~q;
endmodule
```

```verilog
// top_ring.v  リングオシレータを、1/2^K に分けて外へ出す
module top_ring #(
    parameter N = 5,           // リングの段数 (奇数)
    parameter K = 10           // 分周の段数 (出力は リングの周波数 / 2^K)
) (
    input  wire en,            // 77 番ピン。1 の間だけ発振する (AD3 の DIO1)
    output wire div_out        // 73 番ピン。AD3 の DIO0 で読む
);
    wire y;
    wire [K:0] c;              // c[0] がリングの出力。c[j] は c[j-1] の 1/2

    ring #(.N(N)) r (.en(en), .y(y));
    assign c[0] = y;

    genvar j;
    generate
        for (j = 0; j < K; j = j + 1) begin : div
            half h (.clk(c[j]), .q(c[j+1]));
        end
    endgenerate

    assign div_out = c[K];
endmodule
```

制約ファイル `ring.cst`。書き方は 8-5。

```text
IO_LOC "en" 77;
IO_PORT "en" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "div_out" 73;
IO_PORT "div_out" IO_TYPE=LVCMOS33 DRIVE=8;
```

```bash
# WSL2 の bash
verilator --lint-only -Wall top_ring.v ring.v half.v
```

lint は警告 0 件で通った (Verilator 5.042)。

遅れを持たない Verilator ではこの輪は発振しない。`#` で遅れを入れたモデルで式を確かめる話は 9-15 に分けた。

## 合成と配置配線

8-25 の 20K の 4 手のうち 3 手を通した (OSS CAD Suite の yosys 0.70+16・nextpnr 0.11.1-179・gowin_pack。書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_ring.v ring.v half.v; chparam -set N 5 top_ring; \
          synth_gowin -family gw2a -top top_ring -json r5.json; stat"
nextpnr-himbaechel --json r5.json --write pr5.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=ring.cst --ignore-loops
gowin_pack -d GW2A-18C -o r5.fs pr5.json
```

| 段数 N | LUT1 | LUT2 | DFF | nextpnr の LUT4 の数 |
| --- | --- | --- | --- | --- |
| 3 | 12 | 1 | 10 | 13 |
| 5 | 14 | 1 | 10 | 15 |
| 7 | 16 | 1 | 10 | 17 |
| 9 | 18 | 1 | 10 | 19 |

- LUT1 の数は (N − 1) + 10。輪のインバータ N − 1 個と、分周の FF の入力を反転する LUT1 の 10 個の和
- LUT2 の 1 個は、輪の NAND
- nextpnr の IOB は 2 (`en` と `div_out`)
- **`--ignore-loops` を付けないと、nextpnr は止まる。** 輪の部品を並べて `Found 1 combinational loops:` と言い、`ERROR: Timing analysis failed due to combinational loops.` で終わる。
  ふつうの回路では輪は書き間違いなので、知らせてくれるのはありがたい。この題はわざと作った輪なので、無視させる
- 最後に並ぶ `Max frequency` の 10 行は、分周の FF が 1 段ずつ何 MHz まで動けるか (20K で 940.73〜1030.93 MHz) で、**輪の周波数ではない**。
  輪は組み合わせ回路の循環で、FF から FF への経路ではないので、この報告に輪の遅れは出ない

### 消されてしまう

`ring.v` を、LUT を直に置かずに `assign w[i] = ~w[i-1];` と `(* keep *)` で書いて yosys に通すと、
5 段の輪は `LUT2` の 2 個 (NAND と AND) に減り、分周の 1 段目の FF は反転側のクロックで動くもの (`DFFN`) に変わった。
`(* keep *)` を付けても同じだった (K = 8 の版で確かめた)。
輪を残すには、LUT を直に置くか、モジュールの境界を残す方法 (`keep_hierarchy`) を使う。
境界を残す方法は、モジュールごとに入出力のバッファを足したので、この題では LUT を直に置いた。

## 回路図

AD3 の DIO0 (Logic) で IO73 の `div_out` を読み、DIO1 (Static IO の出力) から IO77 (並び 05) の `en` を 1 にする。
ヘッダの IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/04-ring-oscillator-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 DIO0 で div_out (IO73) を読み、DIO1 から en (IO77) を 1 にする
parts:
  AD:
    type: device
    at: 4,4.25
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5.2
  G2: ground 10.5,5
wires:
  - AD.DIO0 -| 5,3.75
  - U1.IO73 -- 5,3.75
  - AD.DIO1 -| 6,4.75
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
| — | ジャンパ線 | 8 本 | GND の 3 本、DIO の 2 本、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3) |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | DIO0 は Logic で読む、DIO1 は Static IO で 1 にする |

電源は既定の 5 V ではなく **3.3 V** (FPGA のピン)。5 V を入れると壊れるため (0-3)。
AD3 の DIO は **3.3 V** にそろえる (0-4)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/04-ring-oscillator-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 DIO0 (i10) で div_out を読み、DIO1 (i14) から en を 1 にする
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
    label: AD3 Logic・Static IO
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- i10 green
  - AD.DIO1 -- i14 blue
```

</details>

- 置き方と GND の線は 8-3 と同じ。IO73 は並び 01 (i10)、IO77 は並び 05 (i14)
- 輪の信号 (数十〜数百 MHz のはず) は FPGA の中だけ。ブレッドボードに出るのは 1/1024 の `div_out` だけで、3 MHz 以下
- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め)。
  **`5V` のピンから入れてボードが動くかは確かめていない** (8-3)。書き込みには USB-C のケーブルが要る
- 20K の `5V` は並び 40 (10 列)、`GND` は並び 39 (11 列)

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの対応・制約ファイル (図5・図6)</summary>

9K (8-2) では、8-3 の図4 と同じ置き方 (full のブレッドボードの `@ b10`。左の 1〜9 列に電池とダイオード) で、DIO0 を並び 01 (j10)、DIO1 を並び 03 (j12) へつなぐ。DIO1 のヘッダの並びは 20K (05) と違う。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/circuit/04-ring-oscillator-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図5 9K で組むとき。DIO0 で IO38 を読み、DIO1 から IO36 を 1 にする
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,4.8
  G2: ground 10.5,9
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.72
  - U1.IO36 |- 5.5,3.72
  - AD.GND -| 3.5,4.8
  - U1.GND -| 10.5,9
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/breadboard/04-ring-oscillator-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図6 9K で組むとき。DIO0 は IO38 (並び 01)、DIO1 は IO36 (並び 03) へ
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
    label: AD3 Logic・Static IO
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b15 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j12 blue
```

</details>

| 信号 | 20K のピン | 9K のピン |
| --- | --- | --- |
| `div_out` (DIO0) | IO73 (並び 01) | IO38 (並び 01) |
| `en` (DIO1) | IO77 (並び 05) | IO36 (並び 03) |

制約ファイルで替わるのは `IO_LOC` の 2 行だけ。この回路はボードのクロック・ボタン・LED を使わない。置き場は `sim/04-ring-oscillator.cst`。

```text
IO_LOC "en" 36;
IO_LOC "div_out" 38;
```

合成・配置配線は 8-4 の 3 手で通した (yosys 0.70+16・nextpnr 0.11.1-179。書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_ring.v ring.v half.v; chparam -set N 5 top_ring; \
          synth_gowin -top top_ring -json r5.json; stat"
nextpnr-himbaechel --json r5.json --write pr5.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=ring.cst --ignore-loops
gowin_pack -d GW1N-9C -o r5.fs pr5.json
```

- 合成の LUT1・LUT2・DFF の数と nextpnr の LUT4 の数 (N = 3・5・7・9) は、20K と同じだった。分周の FF の `Max frequency` は 420.34〜448.23 MHz で、ここでも輪の周波数は出ない
- 9K は FPGA が別の品種 (GW1NR-9) なので、**1 段の遅れも輪の周波数も 20K と同じとは限らない**。測って書く
- 9K の `5V` は並び 31 (27 列)、`GND` は並び 26 (32 列) で、20K と場所が違う (8-3)
- **右の列の `IO79`〜`IO86` は 1.8 V** なので、この題の線には使わない (0-3)。IO36・IO38 は 3.3 V
- 書き込むときのボードの名前は `tangnano9k` (未実行)

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Static IO | DIO1 を出力にして 1 (H)。DIO は 3.3 V (0-4) |
| Logic | DIO0 を Enable。GND を共通にする (0-4) |
| 時間軸 | `div_out` の 1 周期の 1/5 ほどを 1 目盛に (10 周期ほど入る窓) |
| 標本化 | 125 MS/s (AD3 の Logic の上限)。`div_out` の 1 周期の 1/50 以下の刻みで読めること |
| トリガ | DIO0 の立ち上がり |

## Logic に見えるはずの画面

下の図は、**モデル (9-15) の 1 段 0.5 ns・N = 5 の場合の例**で、輪が 200 MHz、`div_out` が 195.3 kHz (周期 5.12 µs (マイクロ秒)) になる。
実物は 0.51〜0.74 ns で、5 段なら `div_out` は 153〜191 kHz だった。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/09-timing/logic/04-ring-oscillator.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 モデルの例 (1 段 0.5 ns, N = 5)。div_out は 195.3 kHz。実物は本文の表
device: ad3
time: 2us/div
sample: 50MHz
signals:
  div_out: dio0 clock 195.3kHz
cursors: [1.28us, 6.4us]
trigger: div_out rising at 0s
```

</details>

カーソルは H の真ん中 (立ち上がりから 1.28 µs 後) に 1 周期あけて置いた。ΔX (Δ はデルタ) が `div_out` の周期、1/ΔX が周波数。
10 周期あけて読むと、8 ns の刻みの影響は 1/10 になる。

## 見るべき値

式とモデルの値。

| 項目 | 値 | どこで得たか |
| --- | --- | --- |
| 周期 | 2 × N × t<sub>pd</sub> | 式 |
| `div_out` の周波数 | 1 ÷ (2 × N × t<sub>pd</sub>) ÷ 1024 | 式 |
| 1 段の遅れ t<sub>pd</sub> | 1 ÷ (2 × N × 1024 × `div_out` の周波数) | 測った周波数から逆算 |
| モデル (1 段 0.5 ns, N = 5) の周期 | 5.000 ns | シミュレーションの値 |
| モデルの `div_out` | 195.3 kHz (計算値) | 200 MHz ÷ 1024 |
| 輪の周波数の見積り | 出ない (出るのは分周の FF の分だけ) | nextpnr の出力 |

### 実機で測った値

Tang Nano 20K に `top_ring` を 12 個 (N = 3・5・7・9 を 3 個ずつ) 入れ、1 個ずつ発振させて、`div_out` の立ち上がりを
ボードの 27 MHz で 0.25 秒ずつ数えた (`npm run fpga:hw -- 9-4`、2026-12-17)。配置の種 (`--seed`) を 5 通りに変え、段数ごとに 15 個、計 60 個の輪を測った。

| 段数 N | `div_out` の周波数 | 輪の周波数 (× 1024) | 1 段の遅れ t<sub>pd</sub> | その平均 | 道具の見積り |
| --- | --- | --- | --- | --- | --- |
| 3 | 221〜321 kHz | 226〜329 MHz | 0.51〜0.74 ns | 0.59 ns | 0.50〜0.75 ns |
| 5 | 153〜191 kHz | 157〜195 MHz | 0.51〜0.64 ns | 0.58 ns | 0.52〜0.67 ns |
| 7 | 99〜128 kHz | 102〜131 MHz | 0.55〜0.70 ns | 0.59 ns | 0.55〜0.78 ns |
| 9 | 74〜98 kHz | 76〜100 MHz | 0.55〜0.73 ns | 0.62 ns | 0.56〜0.78 ns |

- **1 段は 0.51〜0.74 ns。** 段数ごとの平均は 0.58〜0.62 ns でほぼ同じなので、遅れは段数に比例している
- **同じ段数でも、置かれた場所で最大 1.5 倍近く違う。** 違うのは主に配線。見積りでは、LUT の中はどれも約 0.45 ns で、配線が 0.06〜0.34 ns とばらつく
- 道具の見積りは、nextpnr に `--sdf` を付けて書き出した LUT と配線の遅れ (中央の値) を、輪に沿って足した数。
  1 個ずつ比べると、実測は見積りより平均 2.5 % 短く、差は −10〜+4 % だった。LUT に一番遅い値 (約 0.55 ns) を使うと、実測はそれより 13〜21 % 短い
- 同じ輪を 1 秒ほど回し続ける間は、周波数は 0.1 % ほどしか動かない。ほかの輪を回してから戻ると、1 % ほど飛ぶことがあった。
  まわりの止まっている回路の 0 と 1 が変わり、配線の遅れに響くためと考えられる (確かめていない)
- 1 個の基板の値で、室温と電源電圧は測っていない。ピンに出した波形も見ていない

AD3 で測るときは、この表の幅に入るかを見る。

- N が大きいほうが t<sub>pd</sub> が小さく出るときは、
  最初の分周の FF が輪の速さに付いてこれなくなっている疑いがある。N = 9 のほうが信用できる
- 同じ N でも配置配線のたびに値が変わりうる。`--seed` を変えて 2〜3 回やり直して比べる
- 電源電圧や温度で遅れは変わる。測った日の室温も書く
- Logic の読み取りは 8 ns の刻みで決まるので、**10 周期をまとめて読む**

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.042 と Yosys 0.70+16 で、本文の `ring.v` `half.v` `top_ring.v` を取り出して走らせ直した。
置き場は `sim/04-ring-oscillator.v` `sim/04-ring-oscillator-half.v` `sim/04-ring-oscillator-top.v`。モデルの確かめは 9-15。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`top_ring.v` `ring.v` `half.v`) | 警告 0 件 | 0 件 | 合った |
| `lint_off UNOPTFLAT` を消した lint | UNOPTFLAT の警告 | UNOPTFLAT (`top_ring.r.w[0]`) | 合った |
| 合成の LUT1 (N = 3・5・7・9。20K の `-family gw2a` と 9K) | 12・14・16・18 | 両方とも同じ | 合った |
| 合成の LUT2・DFF | 1・10 | 両方とも 1・10 | 合った |
| 図4 の `div_out` | 200 MHz ÷ 1024 = 195.3 kHz | 計算どおり (モデルの値) | 合った |
| nextpnr の LUT4 の数 (N = 3・5・7・9。20K と 9K) | 13・15・17・19 | 両方とも同じ。20K の IOB は 2 | 合った |
| `--ignore-loops` 無しの nextpnr | `ERROR: Timing analysis failed due to combinational loops.` で止まる | 同じ (20K、N = 5) | 合った |
| `--ignore-loops` 付きの `Max frequency` (N = 3・5・7・9) | 分周の FF の 10 行。20K は 940.73〜1030.93 MHz、9K は 420.34〜448.23 MHz | 同じ (PASS at 12.00 MHz) | 合った |
| 「消されてしまう」(`assign w[i] = ~w[i-1];` と `(* keep *)`、K = 8。20K の `-family gw2a` と 9K) | 輪の LUT は LUT2 の 2 個だけ、分周の 1 段目は `DFFN` | 両方とも LUT2 2・DFFN 1 (ほかに DFF 7、LUT1 8) | 合った |
| 20K の `gowin_pack -d GW2A-18C` (N = 5) | ビットストリームができる (書き込みは未実行) | `.fs` ができた (4,618,824 バイト) | 合った |
| 9K の `gowin_pack` (N = 5) | ビットストリームができる (書き込みは未実行) | `.fs` ができた | 合った |

配置配線は OSS CAD Suite の Yosys 0.70+16 と nextpnr-himbaechel 0.11.1-179 で走らせた。
制約ファイルは 20K が `sim/04-ring-oscillator-20k.cst`、9K が `sim/04-ring-oscillator.cst`。「消されてしまう」の版は `ring` を `assign` と `(* keep *)` の `wire` で書き直して作った (置いていない)。
確かめていない数: ピンに出した `div_out` の波形と、9K の 1 段の遅れ (実機が要る)。

## 出典

自作。

- リングオシレータで遅れを測るのは、CMOS の回路の定番の測り方。式をモデルで確かめたのは 9-15
- LUT の `INIT` の読み方 (インバータは `2'b01`、NAND は `4'b0111`): yosys の `synth_gowin` が出した LUT の `INIT` の値
  (`LUT1` は `01`、NAND の `LUT2` は `0111`) を、実行して確かめた
- 打ち方 (nextpnr の `--device`・`--vopt family`、gowin_pack の `-d GW2A-18C` と `-d GW1N-9C`): [Apicula](https://github.com/YosysHQ/apicula) の README と `examples/Makefile` (8-4・8-25)
