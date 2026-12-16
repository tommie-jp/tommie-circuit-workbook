---
book: fpga
chapter: 8
id: 8-9
title: 押しボタンと 7 セグをつなぐ
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-16
---

# 8-9 押しボタンと 7 セグをつなぐ

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator で動かして値を確かめ、合成・配置配線・ビットストリーム作りまで
> 手元の PC で通した。書き込みと、ボタン・7 セグ・AD3 での確かめは実行していない。
> 「見るべき値」は計算値とシミュレーションの値で、測った値ではない。

**押しボタン (入力) と 7 セグ (表示器) をブレッドボードにつなぐ**。1 回押すたびに数字が 0 → 1 → 2 … → F と進む。下の 3 つの部品をつなぎ、新しく書くのは最上位の `top_btn_seg` だけ。

| 部品 | 題 | 役 |
| --- | --- | --- |
| `debounce` | 6-3 | 跳ね (チャタリング) を取り、1 回押すと 1 クロックだけ `press` を 1 にする |
| `seg7_decoder` | 1-8 | 4 ビットの数を a〜g に直す (1 で点灯) |
| 4 ビットのカウンタ | 2-4 | `press` のたびに 1 進む |

押しボタンは入力ピンと GND の間に挿す。離すと FPGA の中のプルアップ (`PULL_MODE=UP`) で 1、押すと 0 で、外付けのプルアップは要らない (8-5)。
ボードは Tang Nano 20K。Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## 論理図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/09-button-seg7.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 押しボタンの跳ねを取り、押した回数を 4 ビットで数え、7 セグの a〜g に直す

rectangle "IO28\n押しボタン (押すと 0)" as BTN
rectangle "debounce\nN = 27 000 000 / 50\n(20 ms 続いたら採る)" as DB #FFF8E1
rectangle "n (4 ビット)\npress のたびに + 1" as CNT #FFF8E1
rectangle "seg7_decoder\n(1-8)" as DEC #E6F4EA
rectangle "7 本のピン\nIO77・27・49・72・71・74・73" as SEG
rectangle "抵抗 330 Ω × 7\n→ 7 セグ 5161AS" as LED

BTN --> DB : btn_n
DB --> CNT : press
CNT --> DEC : d[3:0]
DEC --> SEG : seg[6:0]
SEG --> LED
@enduml
```

</details>

## Verilog

`debounce.v` は 6-3、`seg7_decoder.v` は 1-8 のものをそのまま使う (ここには写さない)。

```verilog
// 押しボタンを押すたびに 7 セグの数字が 1 つ進む (0 から F まで。F の次は 0)
module top_btn_seg #(
    parameter CLK_HZ = 27_000_000
) (
    input        clk,       // ボードの 27 MHz
    input        rst_n,     // リセット (0 でリセット)。20K では top_btn_seg_20k がボードの S1 を反転して渡す
    input        btn_n,     // ブレッドボードの押しボタン (押すと 0)
    output [6:0] seg        // {g, f, e, d, c, b, a}。1 で点灯
);
    wire press;

    /* verilator lint_off PINCONNECTEMPTY */
    debounce #(.N(CLK_HZ / 50)) db (       // 1/50 s = 20 ms
        .clk(clk), .rst(~rst_n), .btn_n(btn_n), .clean_n(), .press(press));
    /* verilator lint_on PINCONNECTEMPTY */

    reg [3:0] n;
    always @(posedge clk)
        if (!rst_n)     n <= 4'h0;
        else if (press) n <= n + 4'h1;

    seg7_decoder dec (.d(n), .seg(seg));
endmodule
```

- ボードの押しボタン S1 (88 番ピン) はリセット。ブレッドボードの押しボタンが数える
- 7 セグは**共通カソード**で `seg` の 1 が点灯 (共通アノードなら `~seg`。1-8)
- `debounce` は同じ値が `N` クロック続いたら採る。20 ms なら `N` = 27 000 000 / 50 = 540 000

20K のボードの押しボタン S1 は押すと 1 なので、`top_btn_seg` をそのまま入れ、リセットに `~rst` を渡す最上位で向きを合わせる (8-25 と同じ書き方)。

```verilog
// Tang Nano 20K に載せる最上位。8-9 の top_btn_seg をそのまま入れ、ボードのボタンの向きだけ合わせる (8-25)
module top_btn_seg_20k (
    input        clk,       // 4 番ピン。ボードの 27 MHz
    input        rst,       // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    input        btn_n,     // IO28 (ヘッダの並び 09)。ブレッドボードの押しボタン (押すと 0)
    output [6:0] seg        // {g, f, e, d, c, b, a}。1 で点灯
);
    // 書き込んだ直後の 8 クロックは、S1 を押さなくてもリセットする (2-18)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = rst || !por[3];

    top_btn_seg u (.clk(clk), .rst_n(~rst_i), .btn_n(btn_n), .seg(seg));
endmodule
```

制約ファイル `top.cst` (a〜g は `seg[0]`〜`seg[6]`)。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "btn_n" 28;
IO_PORT "btn_n" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "seg[0]" 77;
IO_PORT "seg[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[1]" 27;
IO_PORT "seg[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[2]" 49;
IO_PORT "seg[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[3]" 72;
IO_PORT "seg[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[4]" 71;
IO_PORT "seg[4]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[5]" 74;
IO_PORT "seg[5]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[6]" 73;
IO_PORT "seg[6]" IO_TYPE=LVCMOS33 DRIVE=8;
```

- 20K のヘッダのピンはすべて 3.3 V (8-2)。番号は FPGA のピンの番号 (8-5)
- 下の列から出す 5 本 (g・f・a・b とボタン) はヘッダの並び 01・02・05・08・09、上の列から出す 3 本 (c・d・e) は上の列の並び 23・24・29 に当てた
- ヘッダの IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。IO85 (並び 04) は TF カードの差し込み口と共用なので、これも飛ばした。上の列の IO52・IO53 (並び 21・22) は HDMI の EDID の線でボードの上でプルアップされ、並び 25〜28 は 3V3・GND・WS2812 (IO79)・BL616 (IO86) なので使わない (8-2)
- ヘッダの並び 06・07 と並び 15〜18 (IO15〜IO20) は、ボードの LED にもつながっているので使わない (8-25)
- リセットは `PULL_MODE=DOWN` で受ける。押していない間は 0 で、リセットがかからない (8-25)

```bash
# WSL2 の bash
verilator --lint-only -Wall top_btn_seg.v debounce.v seg7_decoder.v
```

lint は警告 0 件。

## 動かす (シミュレーション)

クロックを 1 kHz (`CLK_HZ` = 1000。`N` = 20) にして 3 回押す。押して 3 回跳ね、100 ms 押したまま、離すときも跳ねる。値は押すごとに 200 ms あとに読む。

```verilog
`timescale 1us / 100ns
// 1 kHz のクロック。跳ねながら押す 3 回を入れ、押すたびに seg が 1 つ進むかを見る
module tb_btn_seg;
    reg clk = 1'b0;
    reg rst_n = 1'b0;
    reg btn_n = 1'b1;
    wire [6:0] seg;

    top_btn_seg #(.CLK_HZ(1000)) dut (.clk(clk), .rst_n(rst_n), .btn_n(btn_n), .seg(seg));

    always #500 clk = ~clk;                       // 1 kHz

    task press_with_bounce;
        begin
            btn_n = 1'b0; #700;  btn_n = 1'b1; #600;
            btn_n = 1'b0; #500;  btn_n = 1'b1; #900;
            btn_n = 1'b0;                          // ここから押したまま
            #100000;                               // 100 ms
            btn_n = 1'b1; #600; btn_n = 1'b0; #700; btn_n = 1'b1; // 離すときも跳ねる
            #100000;
            $display("%8.1f ms  n=%h  seg=%b", $realtime / 1000.0, dut.n, seg);
        end
    endtask

    integer i;
    initial begin
        #3000 rst_n = 1'b1;
        $display("%8.1f ms  n=%h  seg=%b", $realtime / 1000.0, dut.n, seg);
        for (i = 0; i < 3; i = i + 1) press_with_bounce;
        $finish;
    end
endmodule
```

```bash
# WSL2 の bash
verilator --binary --timing --top-module tb_btn_seg tb.v top_btn_seg.v debounce.v seg7_decoder.v
./obj_dir/Vtb_btn_seg
```

```text
     3.0 ms  n=0  seg=0111111
   207.0 ms  n=1  seg=0000110
   411.0 ms  n=2  seg=1011011
   615.0 ms  n=3  seg=1001111
```

押すごとに `n` が 1 進み、`seg` は 1-8 の表の 0〜3 (`0111111` `0000110` `1011011` `1001111`) になった。

### 跳ねを取らないと

`debounce` を外して立ち下がりをそのまま数える `top_raw` を、同じ押し方で動かした (`btn_n` の 2 段の受けは同じ)。

```verilog
// 比べるための回路。チャタリングを取らず、btn_n の立ち下がりをそのまま数える
module top_raw (
    input        clk,
    input        rst_n,
    input        btn_n,
    output [6:0] seg
);
    reg [2:0] sync;
    reg [3:0] n;
    wire press = sync[2] & ~sync[1];

    always @(posedge clk)
        if (!rst_n) begin
            sync <= 3'b111;
            n    <= 4'h0;
        end else begin
            sync <= {sync[1:0], btn_n};
            if (press) n <= n + 4'h1;
        end

    seg7_decoder dec (.d(n), .seg(seg));
endmodule
```

```text
     3.0 ms  n=0  seg=0111111
   207.0 ms  n=2  seg=1011011
   411.0 ms  n=4  seg=1100110
   615.0 ms  n=6  seg=1111101
```

1 回押すたびに 2 つ進んだ。**押し始めの跳ねを別の押下として数えている。** 実機の「ボタンがあやしい」の正体であることが多い (2 とは限らず、跳ねは押し方で変わる)。

## 合成・配置配線

8-4 と同じ 3 手を 20K の打ち方で通した (書き込みは未実行。yosys 0.70+16、nextpnr-himbaechel 0.11.1-63)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_btn_seg_20k.v top_btn_seg.v debounce.v seg7_decoder.v; synth_gowin -family gw2a -top top_btn_seg_20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

| 見る所 | yosys 0.70+16 (`-family gw2a`) |
| --- | --- |
| LUT (LUT1〜4) | 65 (LUT1 20・LUT2 4・LUT3 7・LUT4 34) |
| MUX2_LUT | 30 (MUX2_LUT5 22・MUX2_LUT6 7・MUX2_LUT7 1) |
| ALU | 28 |
| FF | 39 |
| nextpnr の LUT4 (LUT + ALU) | 99 / 20,736 |
| nextpnr の IOB | 10 / 384 |
| nextpnr の最高の周波数の見積り | 321.13 MHz (27 MHz で PASS) |

- FF 39 個の内訳は、自動リセットの `por` が 4 個、`debounce` が 24 個 (20 ビットの数え + 受けの 2 段 + `clean_n` と `clean_d`)、`n` が 4 個、残りの **7 個は
  `seg7_decoder` の出力** (合成した部品の `DFF` 8 個のうち 7 個)。書いていない FF を yosys が `seg7_decoder` の出力に付けた。1 クロック遅れるだけで見えない (8-8)
- IOB 10 は入力 3 (`clk` `rst` `btn_n`) と出力 7 (`seg`)
- `top.fs` は 4,618,782 バイト (gowin_pack)。8-4 と同じ大きさ
- 書き込み (4 行目) は**未実行**

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/09-button-seg7-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 FPGA の 7 本のピンから抵抗を通して 7 セグを光らせる。押しボタンは IO28 と GND の間
parts:
  U1: tang-nano-20k 6,6
  SG: port 4.5,3.75
  SF: port 4.5,4
  SA: port 4.5,4.75
  SB: port 4.5,5.5
  BTN: port 4.5,5.75
  SC: port 7.5,6.5
  SD: port 7.5,7.75
  SE: port 7.5,8
  G0: ground 7.8,4.7
  SA: port 11,1.6
  R3: resistor 11,1.6 12.5,1.6 330
  SB: port 11,2.3
  R4: resistor 11,2.3 12.5,2.3 330
  SC: port 11,3
  R7: resistor 11,3 12.5,3 330
  SD: port 11,3.7
  R6: resistor 11,3.7 12.5,3.7 330
  SE: port 11,4.4
  R5: resistor 11,4.4 12.5,4.4 330
  SF: port 11,5.1
  R2: resistor 11,5.1 12.5,5.1 330
  SG: port 11,5.8
  R1: resistor 11,5.8 12.5,5.8 330
  DS1: seg7 18,6 5161AS
  G1: ground 15,8.6
  BTN: port 11,7.4
  SW1: button 11,8 11,9.4
  G2: ground 11,9.4
  AD:
    type: device
    at: 1,2.5
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, GND]
    turn: mirror
  BTN: port 2.5,1.5
  SG: port 2.5,1.75
  SF: port 2.5,2
  SA: port 2.5,2.25
  SB: port 2.5,2.5
  SE: port 2.5,2.75
  SD: port 2.5,3
  SC: port 2.5,3.25
  G3: ground 2.5,4.2
wires:
  - U1.IO73 -- 4.5,3.75
  - U1.IO74 -- 4.5,4
  - U1.IO77 -- 4.5,4.75
  - U1.IO27 -- 4.5,5.5
  - U1.IO28 -- 4.5,5.75
  - U1.IO49 -- 7.5,6.5
  - U1.IO72 -- 7.5,7.75
  - U1.IO71 -- 7.5,8
  - U1.GND39 -| 7.8,4.7
  - 12.5,1.6 -- 16.8,1.6 -- 16.8,5.03 -| DS1.a
  - 12.5,2.3 -- 16.5,2.3 -- 16.5,5.28 -| DS1.b
  - 12.5,3 -- 16.2,3 -- 16.2,5.53 -| DS1.c
  - 12.5,3.7 -- 15.9,3.7 -- 15.9,5.78 -| DS1.d
  - 12.5,4.4 -- 15.6,4.4 -- 15.6,6.03 -| DS1.e
  - 12.5,5.1 -- 15.3,5.1 -- 15.3,6.28 -| DS1.f
  - 12.5,5.8 -- 15,5.8 -- 15,6.53 -| DS1.g
  - DS1.COM1 -| 15,8.6
  - 11,7.4 -- 11,8
  - AD.DIO0 |- 2.5,1.5
  - AD.DIO1 |- 2.5,1.75
  - AD.DIO2 |- 2.5,2
  - AD.DIO3 |- 2.5,2.25
  - AD.DIO4 |- 2.5,2.5
  - AD.DIO5 |- 2.5,2.75
  - AD.DIO6 |- 2.5,3
  - AD.DIO7 |- 2.5,3.25
  - AD.GND |- 2.5,3.5 -- 2.5,4.2
```

</details>

- **同じ名前の端子 (白丸と名前) どうしがつながっている**。U1 の `SA` は R3 の左の `SA` につながる
- セグメント a〜g は IO77・IO27・IO49・IO72・IO71・IO74・IO73 から、R1〜R7 を通って DS1 の a〜g へ
- DS1 の `COM1` (共通のカソード) を GND に落とす。`COM2` は部品の中で `COM1` とつながる
- 押しボタン SW1 は IO28 (`BTN`) と GND の間
- AD3 は DIO0 でボタン、DIO1〜DIO7 で g・f・a・b・e・d・c を、抵抗の FPGA 側で読む
- ボードの GND は `GND39` (並び 39)。クロック (4 番) とリセットの押しボタン S1 (88 番) はボードの上でつながっている

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み (書き込んだあとは電池でも動かせる) |
| DS1 | 5161AS (0.56 インチ 1 桁 7 セグ、カソード共通、赤) | 1 | 表示 |
| R1〜R7 | 330 Ω (オーム)、E24、1/4 W | 7 | セグメント 1 本の電流を決める |
| SW1 | タクトスイッチ (4 ピン) | 1 | 数えるボタン |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 約 28 本 | うち 3 本は電池の + |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |
| AD | Analog Discovery 3 | 1 | Logic で 8 本を読む |

電源は既定の 5 V でなく **3.3 V** (FPGA のピン。5 V を入れると壊れる。0-3)。上の + レールには電池の約 4.2 V だけが来て、ボードの `5V` のピンへ入る (8-3)。

### 抵抗の値

赤色 LED の順方向電圧 Vf を **2.0 V (目安。5161AS のデータシートで確かめていない)** と置く。

- 1 セグメントの電流 = (3.3 V − 2.0 V) ÷ 330 Ω = 3.9 mA (計算値)
- 8 を表示すると COM1 に 7 × 3.9 mA = 27 mA (計算値)。ボードの LED 1 個より多いので GND の線は太く短くする
- 制約ファイルの `DRIVE=8` は 1 ピン 8 mA の設定 (8-5) で、3.9 mA はこの内側。
  **FPGA 全体で何 mA まで流せるかは確かめていない**。抵抗を小さくするなら Gowin の資料で確かめてから

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/09-button-seg7-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 7 セグと抵抗と AD3 を 1 枚のブレッドボードに組む。電池でも動かせる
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
  SW1: button @ e31
  R4: resistor e34 f34 330 cap=above
  R3: resistor e35 f35 330 cap=above:0,-1
  R2: resistor e36 f36 330 cap=above:0,-2
  R1: resistor e37 f37 330 cap=right
  DS1: seg7 @ b46
  R5: resistor e52 f52 330 cap=right
  R6: resistor e54 f54 330 cap=right
  R7: resistor e56 f56 330 cap=right
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO4, DIO3, DIO2, DIO1, DIO0, DIO7, DIO6, DIO5, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
  - a31 -- -t31 black
  - a48 -- -t48 black
  - j18 -- j33 purple [v12]
  - j17 -- j34 blue [v22]
  - j14 -- j35 blue [v32]
  - j11 -- j36 blue [v42]
  - j10 -- j37 blue [v52]
  - a27 -- a52 orange [v-63]
  - a26 -- a54 orange [v-71]
  - a21 -- a56 orange [v-79]
  - a34 -- a50 yellow [v-49]
  - a35 -- a49 yellow [v-41]
  - a36 -- a47 yellow
  - a37 -- a46 yellow
  - g52 -- g46 white
  - h54 -- h47 white
  - i56 -- i49 white
  - -t63 -- -b63 black
  - AD.DIO4 -- i34 green [v-28, h52, v-98, h-90]
  - AD.DIO3 -- i35 green [v-16, h32, v-130, h-90]
  - AD.DIO2 -- h36 green [v-20, h12, v-146, h-90]
  - AD.DIO1 -- g37 green [v-20, h-8, v-166, h-90]
  - AD.DIO0 -- g33 green
  - AD.DIO7 -- d56 green [v-46, h226, v-216]
  - AD.DIO6 -- c54 green [v-36, h206, v-246]
  - AD.DIO5 -- b52 green [v-26, h186, v-276]
  - AD.GND -- -b61 black [v-16, h196]
```

</details>

- Tang Nano 20K は 8-3 と同じく `@ b10` に挿し、左の 1〜9 列を電池とダイオードに空ける。並び 01〜20 は下の列 (j 行)、並び 21〜40 は上の列 (a 行) から線を取る
- ボードが 30 列の近くまで覆うので、押しボタンは 31 列から
- 抵抗は溝をまたいで縦に挿す。R1〜R4 は下にヘッダの並び 01・02・05・08 からの線 (青)、上から 7 セグの上のピンへ (黄)。R5〜R7 は逆 (上の列の並び 23・24・29 から橙、下から 7 セグの下のピンへ白)
- 紫はヘッダの IO28 (並び 09、`j18`) から押しボタン (`j33`) へ
- R1〜R4 は 7 セグの上のピン (g・f・a・b) と逆の順に置き、黄の線を入れ子にした
- 7 セグ (DS1) も溝をまたぎ、上のピン (g・f・COM2・a・b) は a 行、下のピン (e・d・COM1・c・dp) は g〜i 行から取る
- 黒は GND だけ。FPGA の GND (並び 39、`a11`)・押しボタン・COM2 を上の − レールへ。赤は電池からボードの `5V` までの + だけ
- 電池の配線は 8-3 の「電池で動かす」と同じ。電池の + は `a1`、− は上の − レール (3 列)、D<sub>1</sub> (`b1`〜`b5`) のカソードの列 (`a5`) から上の + レールへ、+ レールから `5V` (`a10`) へ下ろす。D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。書き込みには USB-C が要るので、電池は書き込んだあとに PC から離して数えるときに使う。`5V` のピンから入れて動くかは確かめていない
- **+ レール (約 4.2 V) から FPGA の IO・抵抗・7 セグへ線を引かない** (IO は 3.3 V。0-3)
- AD3 の緑の線は、DIO1〜DIO4 を R1〜R4 の FPGA 側 (`i34`〜`g37`、下の段)、DIO5〜DIO7 を R5〜R7 の FPGA 側 (`b52`〜`d56`、上の段)、DIO0 (ボタン) を押しボタンの 33 列の下の段 (`g33`) へ挿す。AD3 の GND は下の − レールへ挿し、上下の − レールは 63 列でつなぐ。DIO0 の線は青の線の束を渡る (ほかに通す道が無い)
- 抵抗の 7 セグ側は LED の電圧 (2 V 前後) で Logic の H にかからないので読まない
- 信号は押したときだけ変わり、3 MHz 以下に収まる

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・制約ファイル・合成の結果 (図5・図6)</summary>

9K も 10 列から挿し (`@ b10`)、左の 1〜9 列を電池とダイオードに空ける。ボードが 36 列まで覆うので、押しボタンは 37 列から。20K の図3 と比べて、R1〜R4 は 9 列、7 セグと R5〜R7 は 4 列だけ右へずらした。
9K の `top_btn_seg` は、ボードのボタン (4 番ピン、押すと 0) をそのまま `rst_n` に受けるので、包み (`top_btn_seg_20k`) は要らない。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/09-button-seg7-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図5 Tang Nano 9K で組むとき。7 セグは抵抗を通して、押しボタンは IO25 へ
parts:
  U1: tang-nano-9k 6,6
  SG: port 4.5,3.24
  SF: port 4.5,3.49
  SA: port 4.5,3.74
  SB: port 4.5,3.99
  BTN: port 4.5,4.24
  SC: port 7.5,7.99
  SD: port 7.5,8.24
  SE: port 7.5,8.49
  G0: ground 7.5,9.3
  SA: port 11,1.6
  R3: resistor 11,1.6 12.5,1.6 330
  SB: port 11,2.3
  R4: resistor 11,2.3 12.5,2.3 330
  SC: port 11,3
  R7: resistor 11,3 12.5,3 330
  SD: port 11,3.7
  R6: resistor 11,3.7 12.5,3.7 330
  SE: port 11,4.4
  R5: resistor 11,4.4 12.5,4.4 330
  SF: port 11,5.1
  R2: resistor 11,5.1 12.5,5.1 330
  SG: port 11,5.8
  R1: resistor 11,5.8 12.5,5.8 330
  DS1: seg7 18,6 5161AS
  G1: ground 15,8.6
  BTN: port 11,9.5
  SW1: button 11,10.5 11,12.5
  G2: ground 11,12.5
  AD:
    type: device
    at: 1,2.5
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, GND]
    turn: mirror
  BTN: port 2.5,1.5
  SG: port 2.5,1.75
  SF: port 2.5,2
  SA: port 2.5,2.25
  SB: port 2.5,2.5
  SE: port 2.5,2.75
  SD: port 2.5,3
  SC: port 2.5,3.25
  G3: ground 2.5,4.2
wires:
  - U1.IO38 |- 4.5,3.24
  - U1.IO37 |- 4.5,3.49
  - U1.IO36 |- 4.5,3.74
  - U1.IO39 |- 4.5,3.99
  - U1.IO25 |- 4.5,4.24
  - U1.IO49 |- 7.5,7.99
  - U1.IO31 |- 7.5,8.24
  - U1.IO32 |- 7.5,8.49
  - U1.GND |- 7.5,8.74 -- 7.5,9.3
  - 12.5,1.6 -- 16.8,1.6 -- 16.8,5.03 -| DS1.a
  - 12.5,2.3 -- 16.5,2.3 -- 16.5,5.28 -| DS1.b
  - 12.5,3 -- 16.2,3 -- 16.2,5.53 -| DS1.c
  - 12.5,3.7 -- 15.9,3.7 -- 15.9,5.78 -| DS1.d
  - 12.5,4.4 -- 15.6,4.4 -- 15.6,6.03 -| DS1.e
  - 12.5,5.1 -- 15.3,5.1 -- 15.3,6.28 -| DS1.f
  - 12.5,5.8 -- 15,5.8 -- 15,6.53 -| DS1.g
  - DS1.COM1 -| 15,8.6
  - 11,9.5 -- 11,10.5
  - AD.DIO0 |- 2.5,1.5
  - AD.DIO1 |- 2.5,1.75
  - AD.DIO2 |- 2.5,2
  - AD.DIO3 |- 2.5,2.25
  - AD.DIO4 |- 2.5,2.5
  - AD.DIO5 |- 2.5,2.75
  - AD.DIO6 |- 2.5,3
  - AD.DIO7 |- 2.5,3.25
  - AD.GND |- 2.5,3.5 -- 2.5,4.2
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/09-button-seg7-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図6 Tang Nano 9K で組むとき。7 セグと抵抗と AD3 を 1 枚に組む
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
  SW1: button @ e37
  R4: resistor e43 f43 330 cap=left
  R3: resistor e44 f44 330 cap=above:0,-1
  R2: resistor e45 f45 330 cap=above:0,-2
  R1: resistor e46 f46 330 cap=right
  DS1: seg7 @ b50
  R5: resistor e56 f56 330 cap=right
  R6: resistor e58 f58 330 cap=right
  R7: resistor e60 f60 330 cap=below:-0.5,1
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO4, DIO3, DIO2, DIO1, DIO0, GND, DIO7, DIO6, DIO5]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - a37 -- -t37 black
  - a52 -- -t52 black
  - -t63 -- -b63 black
  - j14 -- j39 purple [v12]
  - j13 -- j43 blue [v22]
  - j12 -- j44 blue [v65]
  - j11 -- j45 blue [v73]
  - j10 -- j46 blue [v81]
  - a31 -- a56 orange [v-63]
  - a30 -- a58 orange [v-71]
  - a29 -- a60 orange [v-79]
  - a43 -- a54 yellow [v-49]
  - a44 -- a53 yellow [v-41]
  - a45 -- a51 yellow
  - a46 -- a50 yellow
  - g56 -- g50 white
  - h58 -- h51 white
  - i60 -- i53 white
  - AD.DIO4 -- i43 green [v-28, h91, v-98, h-73]
  - AD.DIO3 -- i44 green [v-20, h62, v-126, h-64]
  - AD.DIO2 -- h45 green [v-12, h33, v-154, h-55]
  - AD.DIO1 -- g46 green [v-8, h4, v-178, h-46]
  - AD.DIO0 -- g39 green [v-20, h-24, v-247, h-168, v101, h-30]
  - AD.GND -- -b60 black [v-46, h158]
  - AD.DIO7 -- d60 green [v-36, h137, v-226]
  - AD.DIO6 -- c58 green [v-26, h110, v-256]
  - AD.DIO5 -- b56 green [v-16, h83, v-286]
```

</details>

| 信号 | 20K のピン | 20K のヘッダ (穴) | 9K のピン | 9K のヘッダ |
| --- | --- | --- | --- | --- |
| `seg[6]` (g) | IO73 | 並び 01 (`j10`) | IO38 | 並び 01 |
| `seg[5]` (f) | IO74 | 並び 02 (`j11`) | IO37 | 並び 02 |
| `seg[0]` (a) | IO77 | 並び 05 (`j14`) | IO36 | 並び 03 |
| `seg[1]` (b) | IO27 | 並び 08 (`j17`) | IO39 | 並び 04 |
| `btn_n` | IO28 | 並び 09 (`j18`) | IO25 | 並び 05 |
| `seg[4]` (e) | IO71 | 並び 23 (`a27`) | IO32 | 並び 27 |
| `seg[3]` (d) | IO72 | 並び 24 (`a26`) | IO31 | 並び 28 |
| `seg[2]` (c) | IO49 | 並び 29 (`a21`) | IO49 | 並び 29 |
| `clk` | 4 | ボードの上 (8-25) | 52 | ボードの上 |
| リセット | 88 (S1。押すと 1) | ボードの上 (8-25) | 4 (**押すと 0**) | ボードの上 |

9K の制約ファイル `top.cst`。最上位は `top_btn_seg` で、リセットの名前は `rst_n`。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "btn_n" 25;
IO_PORT "btn_n" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "seg[0]" 36;
IO_PORT "seg[0]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[1]" 39;
IO_PORT "seg[1]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[2]" 49;
IO_PORT "seg[2]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[3]" 31;
IO_PORT "seg[3]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[4]" 32;
IO_PORT "seg[4]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[5]" 37;
IO_PORT "seg[5]" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "seg[6]" 38;
IO_PORT "seg[6]" IO_TYPE=LVCMOS33 DRIVE=8;
```

- 9K のピンはすべて 3.3 V (1.8 V の IO79〜IO86 (BANK3) は使わない。0-3)。HDMI の IO68〜IO77 も避けた
- 9K の実体配線図 (図6) では、並び 01〜24 は下の列 (j 行)、並び 25〜48 は上の列 (a 行) から線を取る
- FPGA の GND (並び 26、`a32`)・押しボタン・COM2 を上の − レールへ。上下の − レールは右端の 63 列でつなぐ
- 電池の配線は 8-3 の図4 と同じ。電池の + は `a1`、− は上の − レール (3 列)、D<sub>1</sub> (`c1` がアノード、`c5` がカソード) の列 (`a5`) から上の + レールへ、+ レールから `5V` (`a27`) へ下ろす
- AD3 の緑の線は、DIO1〜DIO4 を R1〜R4 の FPGA 側 (`i43`〜`g46`)、DIO5〜DIO7 を R5〜R7 の FPGA 側 (`b56`〜`d60`)、DIO0 (ボタン) を押しボタンの 39 列の下の段 (`g39`) へ挿す。AD3 の GND は下の − レール (60 列) へ挿す
- AD3 の緑の線は抵抗の FPGA 側から取る。箱のピンの並びは線が交わらない順で実物と違う
- 打ち方は 8-4 の 9K の小節と同じ (`synth_gowin -top top_btn_seg`・`GW1NR-LV9QN88PC6/I5`・`GW1N-9C`・`-b tangnano9k`)

| 見る所 | yosys 0.33 | yosys 0.69 |
| --- | --- | --- |
| LUT (LUT1〜4) | 39 | 45 |
| MUX2_LUT | 10 | 24 |
| ALU | 24 | 24 |
| FF | 35 | 35 |
| nextpnr の LUT4 (LUT + ALU) | 67 / 8,640 | 73 / 8,640 |
| nextpnr の IOB | 10 / 276 | 10 / 276 |
| nextpnr の最高の周波数の見積り | 126.39 MHz (27 MHz で PASS) | 167.73 MHz (27 MHz で PASS) |

- nextpnr は 0.11.1-54。`top.fs` は 2,069,320 バイト。書き込みは未実行
- リセットの押しボタン (4 番) で数字は 0 に戻る

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0〜DIO7 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| バス | `SEG` を g (DIO1)・f (DIO2)・e (DIO5)・d (DIO6)・c (DIO7)・b (DIO4)・a (DIO3) の順に並べ、2 進で表示 |
| 時間軸 | 5 ms/div (窓 50 ms)。トリガの前 5 ms から |
| 標本化 | 100 kS/s。一番速い変化 (ボタンの跳ね、0.5 ms ほど) の 50 倍 |
| トリガ | DIO0 (ボタン) の立ち下がり。単発 (Single) で待つ |

## Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/09-button-seg7.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 ボタンを押すと 20 ms 後に 0 の形 (0111111) から 1 の形 (0000110) へ変わる
device: ad3
time: 5ms/div
start: -5ms
sample: 100kHz
signals:
  BTN: dio0 edges -5ms=1 0s=0 600us=1 1.3ms=0 1.9ms=1 2.6ms=0
  g:   dio1 edges -5ms=0
  f:   dio2 edges -5ms=1 22.6ms=0
  a:   dio3 edges -5ms=1 22.6ms=0
  b:   dio4 edges -5ms=1
  e:   dio5 edges -5ms=1 22.6ms=0
  d:   dio6 edges -5ms=1 22.6ms=0
  c:   dio7 edges -5ms=1
buses:
  SEG: g f e d c b a bin
cursors: [2.6ms, 22.6ms]
trigger: BTN falling at 0s
```

</details>

- ボタンは 0 s で落ち、3 回跳ねて 2.6 ms から押したままになる (跳ね方は例で、実物は押すたびに違う)
- 数字は押したままになって `debounce` の 20 ms あとに変わる。カーソルは 2.6 ms と 22.6 ms で、ΔX (Δ はデルタ) が 20 ms
- 変わるのは a・d・e・f (1 → 0)。b と c は 1、g は 0 のまま

## 見るべき値

シミュレーションの値と計算値。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 押したままになってから数字が変わるまで (ΔX) | 20 ms (目安) | `N` / 27 MHz = 540 000 / 27 000 000 (計算値) |
| 1 回押したときの数字の進み | 1 つ (0 → 1 → 2 → 3) | シミュレーション (跳ねあり) |
| `SEG` (g〜a、2 進) | 0 → 0111111、1 → 0000110、2 → 1011011、3 → 1001111 | シミュレーション。1-8 の表 |
| 跳ねを取らないとき | 1 回の押しで 2 つ進む (跳ね方で変わる) | `top_raw` のシミュレーション |
| 1 セグメントの電流 | 3.9 mA (目安) | (3.3 − 2.0) V ÷ 330 Ω。Vf は目安 |
| 抵抗の FPGA 側の H | 3.3 V 前後 (目安) | LVCMOS33 の出力 |
| 使った量 | LUT4 99・FF 39・IOB 10 (yosys 0.70+16) | nextpnr |

実機では、10 回ほど押して DIO0 の跳ねの回数の最大と最小を書き加える。リセットの押しボタン S1 (88 番) で数字は 0 に戻る。

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.042・Verilator 5.053・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack で、本文の Verilog と `debounce.v`・`seg7_decoder.v` を走らせ直した。
置き場は `sim/09-button-seg7.v` `sim/09-button-seg7-raw.v` `sim/09-button-seg7-tb.v` `sim/09-button-seg7-raw-tb.v`
(`-raw-tb.v` は `tb_btn_seg` の回路名だけを `top_raw` に替えた物)。20K の包みと制約は `sim/09-button-seg7-20k.v` `sim/09-button-seg7-20k.cst`、9K の制約は `sim/09-button-seg7.cst`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、`top_btn_seg`) | 警告 0 件 | 0 件 | 合った |
| lint (`-Wall`、20K の `top_btn_seg_20k` を足して) | (記載なし) | ファイル名の警告 `DECLFILENAME` (`seg7_decoder.v` の中の別の回路) だけ | 合った |
| 跳ねを取った回路 | n = 0・1・2・3、seg = 0111111・0000110・1011011・1001111 (3.0・207.0・411.0・615.0 ms) | 同じ | 合った |
| 跳ねを取らない回路 | n = 0・2・4・6 | 同じ | 合った |
| 合成 (20K、0.70+16、`-family gw2a`) | LUT 65・MUX2_LUT 30・ALU 28・FF 39 | 同じ (LUT1 20・LUT2 4・LUT3 7・LUT4 34、MUX2_LUT5 22・MUX2_LUT6 7・MUX2_LUT7 1、FF は DFF 8・DFFE 3・DFFR 20・DFFRE 4・DFFS 3・DFFSE 1) | 合った |
| nextpnr (20K) | LUT4 99・IOB 10・321.13 MHz | 同じ (ALU 34・DFF 39、27 MHz で PASS) | 合った |
| `top.fs` の大きさ (20K) | 4,618,782 バイト | 同じ | 合った |
| 合成 (9K、0.33) | LUT 39・MUX 10・ALU 24・FF 35 | 同じ (FF の DFF 7 個が `seg` の分) | 合った |
| 合成 (9K、0.70+16) | 0.69 の列 (LUT 45・MUX2_LUT 24・ALU 24・FF 35) | 同じ | 合った |
| nextpnr (9K、0.33 の `json`) | LUT4 67・IOB 10・126.39 MHz | 同じ | 合った |
| nextpnr (9K、0.70+16 の `json`) | LUT4 73・IOB 10・167.73 MHz | 同じ | 合った |
| `top.fs` の大きさ (9K) | 2,069,320 バイト | 同じ | 合った |

20K の配置配線は、`seg[0]` を 77 番、`seg[1]` を 27 番、`btn_n` を 28 番へ移したあと回し直した。最高の周波数の見積りは 372.86 MHz から 383.14 MHz に変わり (置き場所が変わるため)、ほかの数は変わらなかった。
さらに `seg[3]`・`seg[4]` を IO53・IO52 (並び 22・21、HDMI の EDID の線) から外し、`seg[2]`〜`seg[4]` を IO49・IO72・IO71 (並び 29・24・23) に並べ直して回し直した。383.14 MHz が 428.45 MHz になり、ほかの数は変わらなかった。
2026-12-15 に `top_btn_seg_20k` へ自動リセット (`por`) を足して回し直した。LUT4 は 71 から 99、DFF は 35 から 39 に増え、428.45 MHz が 321.13 MHz になった。

確かめていない数: 実機のボタンの跳ねの数。

## 出典

自作。

- `debounce`: 6-3。`seg7_decoder`: 1-8。ピンの番号と制約の書き方: 8-5
- 5161AS のピンの並び (切り欠きを左に、下の 5 本が e・d・COM・c・dp、上の 5 本が g・f・COM・a・b): tommie-fence の `seg7` の表
  (breadboard-fence の `docs/01-syntax.md`)
- 20K のボードのリセットの押しボタン S1 (88 番)・クロック (4 番): Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の制約ファイル (`hdmi/src/hdmi.cst`・`led/blink_leds/src/blink_leds.cst`)
- 9K のボードのリセットの押しボタン (4 番)・クロック (52 番): Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の制約ファイル
