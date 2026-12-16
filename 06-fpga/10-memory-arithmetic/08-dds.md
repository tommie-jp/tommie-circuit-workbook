---
book: fpga
chapter: 10
id: 10-8
title: DDS — 位相を足し続けて正弦波を作る
tier: 200
source: 自作
board: BB
device: FPGA
---

# 10-8 DDS — 位相を足し続けて正弦波を作る

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator で 27 000 000 クロック (1 秒ぶん) 回して数を確かめ、
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した (Tang Nano 20K 向けと 9K 向け)。書き込みと、AD3 での測定は実行していない。
> 「見るべき値」は計算値とシミュレーションの値で、測った値ではない。

**DDS** (Direct Digital Synthesis、直接デジタル合成) は、カウンタと表だけで正弦波の値の列を作る方式である。
カウンタには毎クロック 1 ではなく**決まった数 (FTW) を足し**、その値を「波の何度目にいるか」(位相) と読む。
位相の上の桁で正弦の表を引けば、FTW に比例した周波数の正弦波の値が出てくる。

この題では、Tang Nano 20K の 27 MHz で 24 ビットの位相を回し、上位 4 ビットで 16 語 × 8 ビットの正弦の表を引いて、
**10 kHz** の値の列を 8 本のピンに出す。AD3 の Logic で 8 本をバスとして読み、表の値が正弦の形に並ぶことと、周波数が FTW で決まることを確かめる。
値を電圧にする DAC は、1 ビットの ΔΣ (10-9)・PWM (10-10)・R-2R の抵抗網 (12-5) で扱う。
Tang Nano 9K で組むときは、実体配線図の後の「Tang Nano 9K で組むとき」を開く (8-2)。

## 説明

- **位相アキュムレータ**: 24 ビットのレジスタ `phase` に、毎クロック `FTW` (frequency tuning word) を足す。24 ビットを超えた分は捨てるので、
  `phase` は 0 から 2<sup>24</sup> − 1 の間を回り続ける。**2<sup>24</sup> を 1 周 (360°)** と決める
- **出る周波数**: 1 周にかかるクロックは 2<sup>24</sup> ÷ FTW なので、f<sub>out</sub> = FTW × f<sub>clk</sub> ÷ 2<sup>24</sup>。
  f<sub>clk</sub> = 27 MHz なら、FTW を 1 増やすごとに 1.609 Hz 上がる (これが周波数の刻み)

| 出したい周波数 | FTW = round(f × 2<sup>24</sup> ÷ 27 MHz) | 出る周波数 (計算値) |
| --- | --- | --- |
| 1 kHz | 621 | 999.39 Hz |
| 10 kHz (この題) | 6 214 | 10 000.35 Hz |
| 100 kHz | 62 138 | 100 000.26 Hz |

- **表を引く**: `phase` の上位 4 ビット (`phase[23:20]`) を番地にして、1 周を 16 に分けた正弦の表を引く。
  値は floor(127.5 + 127.5 × sin(2π i ÷ 16) + 0.5) で、128・176・218・245・255・245・…・0・…・79 の 16 個 (0〜255)。
  下の 20 ビットは表を引くのには使わないが、端数を持ち越して周波数を細かく決めるために要る
- **1 段の長さはそろわない**: 番地が 1 つ進むのは `phase` が 2<sup>20</sup> 増えたときで、2<sup>20</sup> ÷ 6 214 = 168.74 クロック。
  クロックは整数なので、1 段は **168 か 169 クロック**になり、平均で 168.74 になるよう混ざる。周期も 2 700 クロックと 2 699 クロックが混ざり、平均 2 699.906 クロック (99.9965 µs (マイクロ秒)) になる。
  端数を割り切ろうとせず持ち越すのが DDS の要で、周波数は細かく合うかわりに、波形の段の幅がわずかに揺れる (位相のジッタ)
- **sync**: `phase` の最上位ビットを反転した方形波。位相 0〜180° で 1、180〜360° で 0 になる。Logic のトリガと、周波数を読むのに使う
- 表の 16 段は粗い。段の数 (番地のビット数) と値のビット数を増やすほど、正弦に近づく (12-5 は 1 024 語 × 8 ビット)

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/plantuml/08-dds.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 毎クロック FTW を足した位相の上位 4 ビットで 16 語の正弦の表を引く

rectangle "clk\n27 MHz" as CLK
rectangle "FTW\n6214" as FTW #E8F0FE
rectangle "phase\n24 ビット\nphase + FTW" as ACC #FFF8E1
rectangle "正弦の表\n16 語 × 8 ビット" as ROM #E6F4EA
rectangle "dac[7:0]\nIO73〜IO26" as DAC #F3E5F5
rectangle "sync\nIO29" as SYNC #F3E5F5

CLK --> ACC
FTW --> ACC
ACC --> ROM : phase[23:20]
ACC --> SYNC : phase[23] の反転
ROM --> DAC
@enduml
```

</details>

## Verilog

```verilog
// dds16.v  DDS の基本。位相アキュムレータに毎クロック FTW を足し、位相の上位 4 ビットで 16 語の正弦の表を引く
//   出る周波数 = FTW × 27 MHz ÷ 2^24。FTW = 6214 で 10 000.35 Hz
module dds16 #(
    parameter [23:0] FTW = 24'd6214     // 1 クロックに進む位相 (2^24 で 1 周)
) (
    input            clk,               // 52 番ピン。ボードの 27 MHz
    input            rst_n,             // 4 番ピン。ボードの押しボタン (押すと 0)
    output reg [7:0] dac,               // 正弦の値 (0〜255)。IO38 (dac[0]) から IO28 (dac[7]) へ
    output           sync               // 位相の前半 (0〜π) だけ 1。IO29 へ
);
    reg [23:0] phase;
    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial phase = 24'd0;

    // 16 語の正弦の表: floor(127.5 + 127.5 × sin(2π i / 16) + 0.5)
    function [7:0] sine16(input [3:0] i);
        case (i)
            4'd0:  sine16 = 8'd128;  4'd1:  sine16 = 8'd176;  4'd2:  sine16 = 8'd218;  4'd3:  sine16 = 8'd245;
            4'd4:  sine16 = 8'd255;  4'd5:  sine16 = 8'd245;  4'd6:  sine16 = 8'd218;  4'd7:  sine16 = 8'd176;
            4'd8:  sine16 = 8'd128;  4'd9:  sine16 = 8'd79;   4'd10: sine16 = 8'd37;   4'd11: sine16 = 8'd10;
            4'd12: sine16 = 8'd0;    4'd13: sine16 = 8'd10;   4'd14: sine16 = 8'd37;   default: sine16 = 8'd79;
        endcase
    endfunction

    always @(posedge clk)
        if (!rst_n) phase <= 24'd0;
        else        phase <= phase + FTW;     // 2^24 を超えた分は捨てる (1 周したら頭に戻る)

    always @(posedge clk)
        dac <= sine16(phase[23:20]);          // 上位 4 ビットだけで表を引く

    assign sync = ~phase[23];
endmodule
```

- 足し算は `phase + FTW` の 1 行。24 ビットの `phase` に入れると、あふれた 25 ビット目は自然に捨てられる (2-4 のカウンタと同じ)
- 表は 16 語と小さいので、`case` の関数で書いた (合成では LUT になる)。大きい表は `$readmemh` とブロック RAM に置く (10-1・8-24・12-5)
- `dac` は表を引いた値をレジスタに入れてから出す。ピンにはフリップフロップの出力だけが出て、表の組み合わせ回路のひげは出ない (8-13)。そのぶん `phase` より 1 クロック遅れる
- `FTW` を `parameter` にしたので、周波数は合成のときに決まる。動かしながら変えるなら入力のポートにする (12-5 はボタンと UART で変える)

`dds16` のポートの注釈は 9K のピンの番号のままにしてある。20K ではボタンが押すと 1 なので、最上位を 1 つ足し、反転して `dds16` の `rst_n` へ入れる (`sim/08-dds-20k.v`。8-25 と同じ考え)。`dds16` の中は変えない。

```verilog
// top_dds20k.v  Tang Nano 20K に載せる最上位。S1 は押すと 1 なので、反転して rst_n へ
module top_dds20k (
    input        clk,    // 4 番ピン。ボードの 27 MHz
    input        rst,    // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output [7:0] dac,    // ヘッダ IO73・IO74・IO77・IO27・IO28・IO25・IO26・IO29 (並び 01・02・05・08〜12)
    output       sync    // ヘッダ IO30 (並び 13)
);
    dds16 u (.clk(clk), .rst_n(~rst), .dac(dac), .sync(sync));
endmodule
```

制約ファイル `dds-20k.cst` (`sim/08-dds-20k.cst`) は、クロック・リセット・`dac` の 8 本・`sync` の 11 組。
`dac[0]`〜`dac[2]` は Tang Nano 20K の下の列の IO73・IO74・IO77 (並び 01・02・05)、`dac[3]`〜`dac[7]` は IO27・IO28・IO25・IO26・IO29 (並び 08〜12)、`sync` は IO30 (並び 13) にした。
**IO15・IO16 (並び 06・07) と IO17〜IO20 (並び 15〜18) はボードの LED にもつながる番号** (8-25) なので、外へ出す信号には使わない。
IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。IO85 (並び 04) もボードの TF カードの差し込み口につながるので避けた (8-2)。20K のヘッダは全部 3.3 V (8-2)。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "dac[0]" 73;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33 DRIVE=8;
...                       (dac[1]〜dac[7] は 74・77・27・28・25・26・29)
IO_LOC "sync" 30;
IO_PORT "sync" IO_TYPE=LVCMOS33 DRIVE=8;
```

## 動かす (シミュレーション)

テストベンチ (`sim/08-dds-tb.v`) は、リセットを解いてからの立ち上がりを数える。最初の 6 000 クロックは `dac` と `sync` が変わったクロックの番号を出し、
続けて 27 000 000 クロック (1 秒ぶん) で `sync` の立ち上がりを数え、`dac` の 1 段と `sync` の H・L の長さの最小と最大を出す。中心は次の所である。

```verilog
// n は、リセットが解けてから DUT が数えた立ち上がりの回数
always @(posedge clk) if (rst_n) n <= n + 1;

// 立ち下がりで読む (直前の立ち上がりで変わった値を、取り合いなく読める)
always @(negedge clk) if (n > 0) begin
    if (dac !== pdac) begin
        if (n <= 6000) $display("clk %0d dac %0d", n, dac);
        ...
```

```bash
# WSL2 の bash
verilator --lint-only -Wall dds16.v
verilator --binary --timing --top-module tb_dds dds16.v tb_dds.v
./obj_dir/Vtb_dds
```

lint は警告 0 件 (Verilator 5.042)。出力の頭と終わりは次のとおり (1 クロック = 1/27 µs = 37.04 ns)。

```text
clk 170 dac 176
clk 339 dac 218
clk 508 dac 245
clk 676 dac 255
...
clk 1350 sync 0
clk 1351 dac 128
...
clk 2700 sync 1
clk 2701 dac 128
...
1 秒 (27 000 000 クロック) の sync の立ち上がり: 10000 回
dac の 1 段: 168〜169 クロック、sync の H・L: 1349〜1350 クロック
```

- 1 秒で `sync` が 10 000 回立ち上がった。計算の 10 000.35 Hz の整数部と合う (端数の 0.35 Hz は 1 秒では数えきれない)
- 段の長さは 169・169・168・169・…と混ざる (170 → 339 → 508 → 676)。上の「1 段の長さはそろわない」のとおり
- `dac` が変わるのは、`phase` の番地が変わった次のクロック (`sync` が 1350 で変わり、`dac` が 1351 で変わる)。`dac` のレジスタの 1 クロックの遅れである

## 合成・配置配線

8-25 の 20K の 3 手を通した (書き込みは未実行)。ピンを IO85 (並び 04) から外したあとにも回し直し、下の数は変わらなかった。道具は OSS CAD Suite の Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_dds20k.v dds16.v; synth_gowin -family gw2a -top top_dds20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=dds-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

| 見る所 | yosys 0.70+16 |
| --- | --- |
| ALU | 23 |
| FF (DFF・DFFR・DFFS) | 29 |
| LUT (LUT1〜LUT4) | 8 |
| nextpnr の最高の周波数の見積り | 453.31 MHz (27 MHz で PASS) |

- FF 29 個のうち 24 個は `phase`。`dac` の 8 本は 5 個にまとめられた。表の値のビットには、0 ビット目と 2 ビット目、1 ビット目と 3 ビット目のように、16 語とも同じ並びになる物があり、合成が 1 つにした (図4 の D0 と D2、D1 と D3 は同じ波形)
- 24 ビットの足し算は ALU (桁上げの専用の回路) を並べた形になった
- nextpnr に通すと、LUT4 32・ALU 24・DFF 29・IOB 11 で、BSRAM と乗算器 (DSP) は 0 だった。`gowin_pack` はエラー無しで `.fs` (4 618 782 字) を書いた
- 手元の Yosys 0.33 の `synth_gowin` は `-family` を知らず、20K 向けには合成できない。9K では 0.33 と比べた (「Tang Nano 9K で組むとき」)
- 書き込みは `openFPGALoader -b tangnano20k top.fs` (未実行)

## 回路図

FPGA の出力 9 本を、そのまま AD3 の Logic に入れる。部品は無い。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/circuit/08-dds-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 dac の 8 本と sync を AD3 の DIO0 から DIO8 で読む。GND は共通
parts:
  AD:
    type: device
    at: 6,2
    label: AD3
    pins: [GND, DIO8, DIO7, DIO6, DIO5, DIO4, DIO3, DIO2, DIO1, DIO0]
    turn: r270
  U1: tang-nano-20k 9.5,6.5
  G1: ground 5,3.5
  G2: ground 8,9.75
wires:
  - AD.DIO0 |- U1.IO73
  - AD.DIO1 |- U1.IO74
  - AD.DIO2 |- U1.IO77
  - AD.DIO3 |- U1.IO27
  - AD.DIO4 |- U1.IO28
  - AD.DIO5 |- U1.IO25
  - AD.DIO6 |- U1.IO26
  - AD.DIO7 |- U1.IO29
  - AD.DIO8 |- U1.IO30
  - AD.GND -- 5,3.5
  - U1.GND20 -| 8,9.75
```

</details>

- AD3 の DIO は 3.3 V の信号を読める。FPGA のピンも 3.3 V なので、間に何も入れない (0-4)
- BL616 の BOOT につながる IO75 (並び 03)、TF カードと共用の IO85 (並び 04)、ボードの LED と共用の IO15・IO16 (並び 06・07) を飛ばしたので、DIO2 は並び 05、DIO3 から先は並び 08 から続く
- 27 MHz のクロック (4 番) とリセットの押しボタン (S1、88 番、押すと 1) は、ボードの上で FPGA につながっている (8-25)

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み |
| — | ブレッドボード (half、30 列) | 1 | ボードが 10〜29 列を覆い、左の 1〜9 列に電池と D<sub>1</sub> を置く |
| — | ジャンパ線 | 15 本 | DIO の 9 本、GND の 3 本、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3) |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | Logic で 9 本を読む |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/breadboard/08-dds-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 ヘッダの並び 03・04・06・07 を飛ばし、9 本を DIO0 から DIO8 へ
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
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
  - AD.DIO2 -- j14 orange
  - AD.DIO3 -- j17 blue
  - AD.DIO4 -- j18 purple
  - AD.DIO5 -- j19 gray
  - AD.DIO6 -- j20 white
  - AD.DIO7 -- j21 brown
  - AD.DIO8 -- j22 pink
```

</details>

- 置き方は 8-3 と同じ (`@ b10`。左の 1〜9 列に電池とダイオード)。下の列のヘッダの並び 01・02・05 (j10・j11・j14) と 08〜13 (j17〜j22) を使う
- 線の色: 黒は GND だけ。`dac[0]` から順に緑・黄・橙・青・紫・灰・白・茶、`sync` が桃。赤は電池からボードの `5V` (並び 40、10 列) までの + だけ
- 出る信号は、いちばん速い `dac` のビットでも 1 段 6.25 µs (160 kHz) ごとにしか変わらない。ブレッドボードの範囲 (3 MHz 以下) に収まる
- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め)。
  **`5V` のピンから入れてボードが動くかは確かめていない** (8-3)。書き込みには USB-C のケーブルが要る

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの対応・制約ファイル・合成の結果 (図6・図7)</summary>

9K (8-2) は 8-3 の 9K の図と同じく `@ b10` に挿し、full (63 列) のブレッドボードの左の 1〜9 列に電池とダイオードを置く。
9K では下の列の並び 01〜09 が続けて使える (LED と共用のピンが無い) ので、9 本を j10〜j18 に並べる。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/circuit/08-dds-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図6 9K の dac の 8 本と sync を AD3 の DIO0 から DIO8 で読む
parts:
  AD:
    type: device
    at: 1,6.25
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
    turn: mirror
  U1: tang-nano-9k 5.5,8
  G1: ground 2.5,8
  G2: ground 7.5,11.25
wires:
  - AD.DIO0 -- U1.IO38
  - AD.DIO1 -- U1.IO37
  - AD.DIO2 -- U1.IO36
  - AD.DIO3 -- U1.IO39
  - AD.DIO4 -- U1.IO25
  - AD.DIO5 -- U1.IO26
  - AD.DIO6 -- U1.IO27
  - AD.DIO7 -- U1.IO28
  - AD.DIO8 -- U1.IO29
  - AD.GND -| 2.5,8
  - U1.GND -| 7.5,11.25
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/breadboard/08-dds-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図7 9K で組むとき。j10 から j18 を DIO0 から DIO8 へ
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
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, DIO8, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t41 -- -b41 black
  - AD.GND -- -b22 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
  - AD.DIO2 -- j12 orange
  - AD.DIO3 -- j13 blue
  - AD.DIO4 -- j14 purple
  - AD.DIO5 -- j15 gray
  - AD.DIO6 -- j16 white
  - AD.DIO7 -- j17 brown
  - AD.DIO8 -- j18 pink
```

</details>

| 信号 | 20K のピン | 9K のピン |
| --- | --- | --- |
| `clk` (ボードの 27 MHz) | 4 (8-25) | 52 |
| リセット (ボードの押しボタン S1) | 88 (`rst`。押すと 1、8-25) | 4 (`rst_n`。**押すと 0**) |
| `dac[0]`〜`dac[4]` (DIO0〜DIO4) | IO73・IO74・IO77・IO27・IO28 (並び 01・02・05・08・09) | IO38・IO37・IO36・IO39・IO25 (並び 01〜05) |
| `dac[5]`〜`dac[7]` (DIO5〜DIO7) | IO25・IO26・IO29 (並び 10〜12) | IO26・IO27・IO28 (並び 06〜08) |
| `sync` (DIO8) | IO30 (並び 13) | IO29 (並び 09) |

- 9K のボタンは押すと 0 なので、`dds16` をそのまま最上位にする (`top_dds20k` は要らない)
- 9K の制約ファイル `dds.cst` (`sim/08-dds.cst`) は次のとおり。どれも 3.3 V の列で、**9K の右の列の `IO79`〜`IO86` (BANK3) は 1.8 V** なので使わない (0-3)
- 置き方は 8-3・8-13 と同じ (`@ b10`)。下の列の並び 01〜09 が j10〜j18 に出る。`5V` は並び 31 (27 列)、`GND` は並び 26 (32 列)

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "dac[0]" 38;
IO_PORT "dac[0]" IO_TYPE=LVCMOS33 DRIVE=8;
...                       (dac[1]〜dac[7] は 37・36・39・25・26・27・28)
IO_LOC "sync" 29;
IO_PORT "sync" IO_TYPE=LVCMOS33 DRIVE=8;
```

9K の合成・配置配線は、`-family gw2a` を外し、9K の部品の名前で通した。書き込みのボードの名前は `tangnano9k` (未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog dds16.v; synth_gowin -top dds16 -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=dds.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
```

| 見る所 | yosys 0.33 | yosys 0.70+16 |
| --- | --- | --- |
| ALU | 23 | 23 |
| FF (DFF・DFFR・DFFS) | 29 | 29 |
| LUT (LUT1〜LUT4) | 31 | 9 |
| nextpnr の最高の周波数の見積り | 256.28 MHz (27 MHz で PASS) | 245.52 MHz (27 MHz で PASS) |

- 0.70+16 の結果を nextpnr に通すと、LUT4 33・ALU 24・DFF 29・IOB 11 で、BSRAM と乗算器 (DSP) は 0 だった。`gowin_pack` はエラー無しで `.fs` (2 069 320 字) を書いた

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0〜DIO8 を Enable。DIO0〜DIO7 を Bus にまとめて (DIO7 が MSB) 10 進で出す。GND を共通にする (0-4) |
| 時間軸 | 11 µs/div (窓 110 µs)。10 kHz の 1 周期と少し |
| 標本化 | 10 MS/s。1 段 (6.25 µs) に約 62 標本 |
| トリガ | DIO8 (`sync`) の立ち上がり |

## Logic に見えるはずの画面

シミュレーションでクロックの番号を出した値を、1 クロック = 1/27 µs で時刻に直して描いた (測った値ではない)。t = 0 はリセットを解いた立ち上がり。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/logic/08-dds.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 DAC は 128 から 255 へ上り 0 へ下りて 100 us で 128 に戻る
device: ad3
time: 11us/div
sample: 10MHz
signals:
  SYNC: dio8 edges 0s=1 50us=0 100us=1
  D7: dio7 edges 0s=1 56.296us=0 100.037us=1
  D6: dio6 edges 0s=0 12.556us=1 43.815us=0 56.296us=1 62.556us=0 93.815us=1 100.037us=0
  D5: dio5 edges 0s=0 6.296us=1 12.556us=0 18.815us=1 37.556us=0 43.815us=1 50.037us=0 62.556us=1 68.815us=0 87.556us=1 93.815us=0 106.296us=1
  D4: dio4 edges 0s=0 6.296us=1 50.037us=0 106.296us=1
  D3: dio3 edges 0s=0 12.556us=1 18.815us=0 25.037us=1 31.296us=0 37.556us=1 43.815us=0 56.296us=1 62.556us=0 68.815us=1 75.037us=0 81.296us=1 87.556us=0 93.815us=1 100.037us=0
  D2: dio2 edges 0s=0 18.815us=1 37.556us=0 56.296us=1 68.815us=0 87.556us=1 100.037us=0
  D1: dio1 edges 0s=0 12.556us=1 18.815us=0 25.037us=1 31.296us=0 37.556us=1 43.815us=0 56.296us=1 62.556us=0 68.815us=1 75.037us=0 81.296us=1 87.556us=0 93.815us=1 100.037us=0
  D0: dio0 edges 0s=0 18.815us=1 37.556us=0 56.296us=1 68.815us=0 87.556us=1 100.037us=0
buses:
  DAC: D7..D0 dec
cursors: [30us, 80us]
trigger: SYNC rising at 100us
```

</details>

DAC のバスの値を時刻に対して描くと、次のような階段になる。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/10-memory-arithmetic/graph/08-dds.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図5 16 段の階段が正弦をなぞる。段は位相が 22.5° 進むごとに変わる
x: 時間 µs 0..100
y: dac の値 LSB 0..255
lines:
  表の値 LSB: floor(127.5 + 127.5 * sin(2 * pi * floor(x / 6.2498) / 16) + 0.5)
  正弦 LSB: 127.5 + 127.5 * sin(2 * pi * x / 99.9965)
notes:
  - mark 25
  - mark 50
```

</details>

- 階段は、上の表の式に、番地が変わる時刻 (6.2498 µs ごと) を入れて描いた計算値。シミュレーションで変わった時刻 (6.296 µs・12.556 µs …) とは、`dac` のレジスタの 1 クロック (0.037 µs) と、段の長さの揺れの分だけずれる
- 階段は正弦より平均で半段 (3.1 µs、11.25°) 遅れて見える。段の値は番地の頭の位相で決めたため

## 見るべき値

シミュレーションの値と計算値。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか | 測った値 |
| --- | --- | --- | --- |
| SYNC の周期 (0 から次の立ち上がりまで) | 100.0 µs (10.00 kHz) | シミュレーション (2 700 クロック)。平均は 99.9965 µs (計算値) | 測って書く |
| 1 秒の SYNC の立ち上がり | 10 000 回 | シミュレーション。計算値は 10 000.35 Hz | 測って書く (AD3 の周波数の読みは水晶のずれ (ppm) を含む。5-12) |
| DAC の並び (1 周期) | 128 176 218 245 255 245 218 176 128 79 37 10 0 10 37 79 | シミュレーション | 測って書く |
| 1 段の長さ | 168 か 169 クロック (6.22 µs か 6.26 µs) | シミュレーション | 測って書く (10 MS/s では 0.1 µs 刻みでしか読めない) |
| DAC が SYNC より遅れる | 1 クロック (37 ns) | シミュレーション | 測って書く (10 MS/s では見えない。125 MS/s にすれば 4.6 標本) |
| 使った量 | LUT4 32・ALU 24・DFF 29・IOB 11 | nextpnr (20K、0.70+16 の合成) | — |

図4のカーソル X1 = 30 µs では DAC = 255 (表の頂上)、X2 = 80 µs では DAC = 0 (表の谷)。ΔX = 50 µs は半周期 (1/ΔX の 20 kHz は周波数ではない)。SYNC は 50 µs に下がり、100 µs に立ち上がる (トリガの T)。もう 1 周期を見たいときは、窓を 220 µs (22 µs/div) にする (バスの数字は細かくて読めなくなる)。

## シミュレーションでの確かめ

Verilator 5.042 で `sim/08-dds.v` (`dds16`)・`sim/08-dds-tb.v` (`tb_dds`) を走らせた。20K は Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3) で `sim/08-dds-20k.v`・`sim/08-dds.v`・`sim/08-dds-20k.cst` を通した。9K は Yosys 0.33・0.70+16 で `sim/08-dds.v`・`sim/08-dds.cst` を通した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 1 秒の SYNC の立ち上がり | 10 000 回 | 10000 回 | 合った |
| 1 段の長さ・SYNC の H と L | 168〜169・1 349〜1 350 クロック | 同じ | 合った |
| DAC の並び・変わる時刻 | 図4 | テストベンチが出したクロックの番号を 27 で割って作った | 合った |
| 20K の合成 (0.70+16) | ALU 23・FF 29・LUT 8 | 同じ | 合った |
| 20K の nextpnr | 453.31 MHz、LUT4 32・ALU 24・DFF 29・IOB 11 | 同じ | 合った |
| 20K の `gowin_pack` | エラー無し | `.fs` 4 618 782 字 | 合った |
| 9K の合成 (0.33 / 0.70+16) | 「Tang Nano 9K で組むとき」の表 | 同じ | 合った |
| 9K の nextpnr | 256.28 MHz / 245.52 MHz、LUT4 33・ALU 24・DFF 29・IOB 11 (0.70+16) | 同じ | 合った |
| 9K の `gowin_pack` | エラー無し | `.fs` 2 069 320 字 (どちらの版の合成でも) | 合った |

図5の階段と正弦は算術の値で、シミュレーションで確かめたのは 16 段の値と段の長さである。
nextpnr の `Max frequency` は 1 回の実行の値で、`--seed` は振っていない。実機は無いので、実機で出る数は確かめていない。

## 出典

自作。DDS の位相アキュムレータと表の方式は、信号発生器の IC (Analog Devices の AD9833 など) でも使われている広く知られた方式である。
Tang Nano 20K のクロック (4 番ピン)・押しボタン (88 番、押すと 1): Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の制約ファイル (8-25)。
Tang Nano 9K のクロックは 27 MHz (52 番ピン)・リセットの押しボタン (4 番): Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の制約ファイル。

参考: [ダイレクト・デジタル・シンセサイザ (Wikipedia)](https://ja.wikipedia.org/wiki/ダイレクト・デジタル・シンセサイザ)、[Direct digital synthesis (Wikipedia)](https://en.wikipedia.org/wiki/Direct_digital_synthesis)
