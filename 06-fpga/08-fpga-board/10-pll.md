---
book: fpga
chapter: 8
id: 8-10
title: PLL でクロックを作る
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 8-10 PLL でクロックを作る

> [!WARNING]
> **Tang Nano 20K の実機で、FPGA の中で数えた周波数だけを確かめた** (2026-12-16、下の「実機での結果」)。
> ピンの波形を AD3 で測ること・LED の光・電池での動作・Tang Nano 9K の実機は確かめていない。
> 「見るべき値」は計算値と道具の値で、AD3 で測った値ではない。

Tang Nano 20K の水晶は 27 MHz だけで、別の周波数は FPGA の中の **PLL** (クロックを整数倍・整数分の 1 にして出す回路) で作る。PLL は 2 つある (nextpnr の報告で `rPLL: 1/2`)。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

**2 MHz の方形波**を作る。27 MHz を整数で割っても 2 MHz にならない (27 ÷ 2 = 13.5) ので、PLL で 108 MHz (4 倍) にしてから 54 分周する。2 MHz はブレッドボードの範囲 (3 MHz 以下) 内。

## PLL の設定値の求め方

Gowin の PLL (`rPLL`) は 3 つの分周比で出力を決める。20K の FPGA (GW2AR-18) も 9K の FPGA (GW1NR-9) も、部品の名前 (`rPLL`) とパラメータの名前は同じで、使える範囲が違う。

```text
CLKOUT = FCLKIN × (FBDIV_SEL + 1) ÷ (IDIV_SEL + 1)
VCO    = CLKOUT × ODIV_SEL
```

`IDIV_SEL` は入口の分周、`FBDIV_SEL` は戻しの分周 (倍率)、`ODIV_SEL` は出口の分周。`VCO` は PLL の中の発振器の周波数で、決まった範囲に入れる。値は OSS CAD Suite の `gowin_pll` (Apicula の道具) で求める。

```bash
# WSL2 の bash
gowin_pll -d "GW2AR-18 C8/I7" -i 27 -o 108 -f pll108.v -m pll108
```

`-d` は `gowin_pll -l` の一覧の `GW2AR-18 C8/I7`。一覧ではこの型番は「untested」(道具の作者が実機で試していない品) だが、この設定は手元の 20K で 108 MHz になった (下の「実機での結果」)。出る `pll108.v` は次のとおり (置き場は `sim/10-pll-pll108-20k.v`)。

```verilog
module pll108(
        input  clock_in,
        output clock_out,
        output locked
    );

    rPLL #(
        .FCLKIN("27.0"),
        .IDIV_SEL(0), // -> PFD = 27.0 MHz (range: 3-500 MHz)
        .FBDIV_SEL(3), // -> CLKOUT = 108.0 MHz (range: 3.90625-625 MHz)
        .ODIV_SEL(8) // -> VCO = 864.0 MHz (range: 500-1250 MHz)
    ) pll (.CLKOUTP(), .CLKOUTD(), .CLKOUTD3(), .RESET(1'b0), .RESET_P(1'b0), .CLKFB(1'b0), .FBDSEL(6'b0), .IDSEL(6'b0), .ODSEL(6'b0), .PSDA(4'b0), .DUTYDA(4'b0), .FDLY(4'b0),
        .CLKIN(clock_in), // 27.0 MHz
        .CLKOUT(clock_out), // 108.0 MHz
        .LOCK(locked)
    );

endmodule
```

- 108 MHz = 27 MHz × (3 + 1) ÷ (0 + 1)、VCO は 108 × 8 = 864 MHz
- コメントの `range` は道具の持つ範囲。入口 (PFD) が 3〜500 MHz、出力 (CLKOUT) が 3.90625〜625 MHz、VCO が 500〜1250 MHz
- `LOCK` (`locked`) は PLL が安定すると 1 になる

### 作れる周波数は飛び飛び (27 MHz から `gowin_pll` で)

`-d "GW2AR-18 C8/I7"` で頼んだ結果を並べる (2026-12-14 に OSS CAD Suite の `gowin_pll` で出した)。

| 頼んだ周波数 | 作れた周波数 | `IDIV_SEL` | `FBDIV_SEL` | `ODIV_SEL` | VCO |
| --- | --- | --- | --- | --- | --- |
| 54 MHz | 54.000 MHz | 0 | 1 | 16 | 864 MHz |
| 108 MHz | 108.000 MHz | 0 | 3 | 8 | 864 MHz |
| 100 MHz | **100.286 MHz** | 6 | 25 | 8 | 802.29 MHz |
| 50 MHz | **50.143 MHz** | 6 | 12 | 16 | 802.29 MHz |
| 2 MHz | **4.500 MHz** | 5 | 0 | 112 | 504 MHz |
| 600 MHz | **594.000 MHz** | 0 | 21 | 2 | 1188 MHz |

- **100 MHz は作れない。** 最も近い 100.286 MHz は 0.29 % の差で、UART のボーレートなどでは効く。頼んだ値と作れた値の違いを見る
- 2 MHz は PLL の出力の下限 (3.90625 MHz) より低く、道具は 4.500 MHz を返した。108 MHz にしてから割る理由

## 論理図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/10-pll.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 27 MHz を PLL で 108 MHz にし、54 分周して 2 MHz を IO73 へ。locked は LED へ

rectangle "4 番ピン\n27 MHz の発振器" as CLK
rectangle "rPLL\n× 4\n(pll108)" as PLL #FFF8E1
rectangle "div2m\n27 クロックごとに反転\n(54 分周)" as DIV #FFF8E1
rectangle "IO73\n2 MHz → AD3" as OUT
rectangle "15 番ピン\nボードの LED (0 で点く)" as LED

CLK --> PLL : clock_in (27 MHz)
PLL --> DIV : clock_out (108 MHz)
PLL --> DIV : locked (反転して rst)
DIV --> OUT : out
PLL --> LED : locked (反転)
@enduml
```

</details>

## Verilog

`pll108.v` は `gowin_pll` の出力のまま。新しく書くのは `div2m.v` と `top_pll.v`。この 2 つは 9K と 20K で同じで、ボードで替わるのは `pll108.v` と制約ファイルだけ。

```verilog
// 108 MHz のクロックを 54 分周して 2 MHz (50 %) を作る。27 クロックごとに反転する
module div2m (
    input  clk,       // PLL の 108 MHz
    input  rst,       // 1 のあいだ 0 に保つ (PLL の locked を反転して渡す)
    output reg out
);
    reg [4:0] cnt;    // 0 から 26 まで

    always @(posedge clk)
        if (rst) begin
            cnt <= 5'd0;
            out <= 1'b0;
        end else if (cnt == 5'd26) begin
            cnt <= 5'd0;
            out <= ~out;
        end else begin
            cnt <= cnt + 5'd1;
        end
endmodule
```

```verilog
// 27 MHz を PLL で 108 MHz にし、54 分周した 2 MHz を出す。locked はボードの LED (0 で点く)
module top_pll (
    input  clk,        // 20K は 4 番ピン。ボードの 27 MHz
    output out_2m,     // 20K は IO73。ブレッドボードへ出して AD3 で測る
    output led_n       // 20K は 15 番ピン。PLL が locked したら点く
);
    wire clk108;
    wire locked;

    pll108 pll (.clock_in(clk), .clock_out(clk108), .locked(locked));

    div2m div (.clk(clk108), .rst(~locked), .out(out_2m));

    assign led_n = ~locked;
endmodule
```

- 27 クロックごとに反転し、周期は 54 クロック。半周期が整数なのでデューティ比は 50 %。
  54 MHz だと半周期が 13.5 クロックで割り切れない。108 MHz を選んだ理由
- クロックと関係なく変わる `locked` を `div2m` のリセットにつないだ。2 MHz を出すだけなので、このまま
- ボタンは使わないので、ボタンの向き (20K は押すと 1。8-25) を合わせる包み (`top_*_20k`) は要らない

制約ファイル `top.cst` はクロック・LED・IO73 の 3 本 (置き場は `sim/10-pll-20k.cst`)。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "out_2m" 73;
IO_PORT "out_2m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

### lint とシミュレーション

```bash
# WSL2 の bash
verilator --lint-only -Wall div2m.v
```

`div2m.v` と `top_pll.v` は警告 0 件。`pll108.v` も合わせると、出力の空き (`CLKOUTP` ほか) や未使用のパラメータの警告が出て、
`rPLL` (Gowin の部品) のモデルが無いので `Cannot find file containing module: 'rPLL'` (MODMISSING) のエラーで止まる。
**PLL の中身はシミュレーションできない。** `div2m` だけを、108 MHz に当たるクロックで動かして確かめる。

```verilog
// 108 MHz のクロックで div2m を動かし、out の変わり目の間のクロック数を数える
module tb_div2m;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire out;
    integer n = 0;
    integer last = 0;
    integer toggles = 0;
    reg prev = 1'b0;

    div2m dut (.clk(clk), .rst(rst), .out(out));

    always #1 clk = ~clk;            // 1 周期 = 2 時間単位

    always @(posedge clk) begin
        n <= n + 1;
        prev <= out;
        if (out != prev && toggles < 6) begin
            $display("out=%b  前の変わり目から %0d クロック", out, n - last);
            last <= n;
            toggles <= toggles + 1;
        end
    end

    initial begin
        #10 rst = 1'b0;
        #1000 $finish;
    end
endmodule
```

```bash
# WSL2 の bash
verilator --binary --timing --top-module tb_div2m tb.v div2m.v
./obj_dir/Vtb_div2m
```

```text
out=1  前の変わり目から 32 クロック
out=0  前の変わり目から 27 クロック
out=1  前の変わり目から 27 クロック
out=0  前の変わり目から 27 クロック
out=1  前の変わり目から 27 クロック
out=0  前の変わり目から 27 クロック
```

最初の 32 はリセットの待ちを含み、以後は 27 クロックごとに反転する。108 MHz で 27 クロックは 250 ns、周期は 500 ns で 2 MHz (計算値)。

## 合成・配置配線

8-4 と同じ 3 手を通した (書き込みは未実行)。機種の名前は 8-25 の「4 手の打ち方」のとおり。配置配線のクロックの指定は PLL の出力の 108 MHz にした。

```bash
# WSL2 の bash
yosys -p "read_verilog top_pll.v pll108.v div2m.v; synth_gowin -family gw2a -top top_pll -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 108
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

| 見る所 | 結果 (yosys 0.70+16・nextpnr-himbaechel 0.11.1-179) |
| --- | --- |
| `stat` の部品 | rPLL 1・ALU 5・DFFR 5・DFFRE 1・LUT1 7・LUT4 2・MUX2_LUT5 3・MUX2_LUT6 1 |
| nextpnr の使った量 | IOB 3 / 66・LUT4 15 / 20,736・ALU 6 / 15,552・DFF 6 / 15,552・**rPLL 1 / 2** |
| `pnr.json` の rPLL の設定 | `FCLKIN` 27.0・`IDIV_SEL` 0・`FBDIV_SEL` 3・`ODIV_SEL` 8 |
| 108 MHz の最高の周波数の見積り | 569.15 MHz (PASS at 108.00 MHz) |

- `pnr.json` の rPLL に、`gowin_pll` の 3 つの設定値がそのまま入っていた
- 部品の数は 9K と同じ。違うのは `ODIV_SEL` (9K は 4) と、FPGA の大きさ (使った量の分母)
- 27 MHz の入口 (`pll.clock_in`) は、nextpnr の報告では `net was routed` とだけ出た。9K で出た「専用のクロックの配線だけで通った」(`using global resources only`) の言葉は出ない
- PASS は配線後の見積りで、最高の値は打ち直すと変わる (8-4)

## 回路図

接続は 8-3 と同じで、IO73 だけを測る。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/10-pll-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 Tang Nano 20K の IO73 の 2 MHz を AD3 の DIO0 で読む。接続は 8-3 と同じ
parts:
  AD:
    type: device
    at: 4,4
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5
  G2: ground 10.5,5
wires:
  - AD.DIO0 -- U1.IO73
  - AD.GND -| 5.5,5
  - U1.GND39 -| 10.5,5
```

</details>

ボードの LED (15 番ピン) とクロック (4 番) はボード上でつながり、ヘッダに出ていない。`DIO1` は使わない。
IO73 は 3.3 V のピン。20K のヘッダのピンは全部 3.3 V (8-2)。

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み (書き込んだあとは電池でも動かせる) |
| — | ブレッドボード (half、30 列) | 1 | ボードが 10〜29 列を覆い、左の 1〜9 列に電池と D<sub>1</sub> を置く |
| — | ジャンパ線 | 7 本 | GND の 3 本、IO73 の 1 本、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |
| AD | Analog Discovery 3 | 1 | Logic で IO73 を測る |

電源は既定の 5 V でなく **3.3 V** (FPGA のピン。5 V を入れると壊れる。0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/10-pll-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 配線は 8-3 のまま。IO73 (i10) を DIO0 へ。電池でも動かせる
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
```

</details>

- 置き方と線の色は 8-3 の図2 と同じ (`@ b10`)。IO73 はヘッダの並び 01 (下の列の 10 列、i10)
- 電池の配線は 8-3 の「電池で動かす」と同じ。D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。書き込みには USB-C が要るので、電池は書き込んだあとに PC から離して動かすときに使う。`5V` のピンから入れて動くかは確かめていない
- 108 MHz は範囲 (3 MHz 以下) を超えるのでピンに出さない (8-13)

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・PLL の設定値・合成の結果 (図5・図6)</summary>

9K (8-2) では、置き方と電池の配線が 8-3 の「Tang Nano 9K で組むとき」と同じになる (full のブレッドボードに `@ b10`、電池とダイオードは左の 1〜9 列)。2 MHz はヘッダの IO38 (並び 01) へ出す。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/10-pll-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図5 Tang Nano 9K の IO38 の 2 MHz を AD3 の DIO0 で読む。接続は 8-3 と同じ
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,4.8
  G2: ground 10.5,9.3
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.GND -| 3.5,4.8
  - U1.GND |- 10.5,8.74 -- 10.5,9.3
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/10-pll-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図6 Tang Nano 9K で組む。IO38 (j10) を DIO0 へ。電池でも動かせる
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
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
  - -t39 -- -b39 black
  - AD.GND -- -b13 black
  - AD.DIO0 -- j10 green
```

</details>

| 信号 | 20K | 9K | 9K のヘッダ |
| --- | --- | --- | --- |
| `clk` (27 MHz) | 4 | 52 | ボードの上 (8-25) |
| `out_2m` | 73 (IO73) | 38 (IO38) | 並び 01 (下の列の 10 列、j10) |
| `led_n` | 15 | 10 | ボードの LED (8-25。0 で点く) |

9K の制約ファイルは次のとおり (置き場は `sim/10-pll.cst`)。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "out_2m" 38;
IO_PORT "out_2m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "led_n" 10;
IO_PORT "led_n" PULL_MODE=UP DRIVE=8;
```

**PLL の設定値も替わる。** 9K の FPGA (GW1NR-9) は VCO の範囲が 400〜1200 MHz (PFD 3〜400 MHz・CLKOUT 3.125〜600 MHz) で、20K の範囲と違う。
`gowin_pll -d "GW1NR-9 C6/I5" -i 27 -o 108 -f pll108.v -m pll108` で作ると (一覧では「tested on TangNano9K Board」)、`IDIV_SEL` 0・`FBDIV_SEL` 3 は同じで、`ODIV_SEL` が 4 (VCO 432 MHz) になる。
432 MHz は 20K の VCO の範囲 (500〜1250 MHz) の外なので、9K と 20K の `pll108.v` は取り替えられない。置き場は `sim/10-pll-pll108.v`。
`top_pll.v` と `div2m.v` は変えない。

9K で `gowin_pll` に頼んだ結果:

| 頼んだ周波数 | 作れた周波数 | `IDIV_SEL` | `FBDIV_SEL` | `ODIV_SEL` | VCO |
| --- | --- | --- | --- | --- | --- |
| 54 MHz | 54.000 MHz | 0 | 1 | 8 | 432 MHz |
| 108 MHz | 108.000 MHz | 0 | 3 | 4 | 432 MHz |
| 100 MHz | **100.286 MHz** | 6 | 25 | 4 | 401.14 MHz |
| 50 MHz | **50.143 MHz** | 6 | 12 | 8 | 401.14 MHz |
| 2 MHz | **3.375 MHz** | 7 | 0 | 128 | 432 MHz |
| 600 MHz | **594.000 MHz** | 0 | 21 | 2 | 1188 MHz |

9K の合成・配置配線は、機種の名前を替えて打つ。

```bash
# WSL2 の bash
yosys -p "read_verilog top_pll.v pll108.v div2m.v; synth_gowin -top top_pll -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=top.cst --freq 108
gowin_pack -d GW1N-9C -o top.fs pnr.json
```

| 見る所 | 9K の結果 (yosys 0.70+16・nextpnr 0.11.1-179) |
| --- | --- |
| `stat` の部品 | 20K と同じ (rPLL 1・ALU 5・DFFR 5・DFFRE 1・LUT1 7・LUT4 2・MUX2_LUT5 3・MUX2_LUT6 1) |
| nextpnr の使った量 | IOB 3 / 71・LUT4 15 / 8,640・ALU 6 / 6,480・DFF 6 / 6,480・**rPLL 1 / 2** |
| `pnr.json` の rPLL の設定 | `FCLKIN` 27.0・`IDIV_SEL` 0・`FBDIV_SEL` 3・`ODIV_SEL` 4 |
| 108 MHz の最高の周波数の見積り | 245.88 MHz (PASS at 108.00 MHz) |

- 27 MHz の入口 (`pll.clock_in`) は専用のクロックの配線だけで通った (nextpnr の報告)
- **右の列の `IO79`〜`IO86` (BANK3) は 1.8 V** なので、この本の測る線には使わない (0-3)。IO38 は 3.3 V
- ボードの名前は `tangnano9k` (`openFPGALoader -b tangnano9k`。未実行)

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 500 ns/div (窓 5 µs (マイクロ秒))。数周期が入る |
| 標本化 | 50 MS/s。一番速い変化 (半周期 250 ns) の 12 標本 |
| トリガ | DIO0 の立ち上がり |

## Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/10-pll.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 IO73 は周期 500 ns の方形波。H と L が 250 ns ずつ
device: ad3
time: 500ns/div
start: -500ns
sample: 50MHz
signals:
  out_2m: dio0 clock 2MHz
cursors: [250ns, 750ns]
trigger: out_2m rising at 0s
```

</details>

カーソルは H の真ん中 (立ち上がりから 250 ns 後) に、1 周期あけて置いた。ΔX (Δ はデルタ) が周期、1/ΔX が周波数。

## 見るべき値

計算値と道具の値。AD3 では測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| PLL の出力 | 108 MHz (27 MHz × 4) | `gowin_pll` の出力 |
| `IDIV_SEL`・`FBDIV_SEL`・`ODIV_SEL` | 0・3・8 | 同上 |
| VCO | 864 MHz (500〜1250 MHz の内側) | 同上 |
| 2 MHz の周期 (ΔX) | 500 ns (計算値) | 27 クロック × 2 ÷ 108 MHz |
| 周波数 (1/ΔX) | 2.000 MHz (目安) | 同上。実際は水晶のずれ (ppm) の分ずれる |
| H の幅 | 250 ns (目安) | 27 クロック ÷ 108 MHz |
| ボードの LED | PLL が locked してから点く (目安) | `led_n = ~locked` |
| nextpnr の使った量 | rPLL 1 / 2・LUT4 15・DFF 6 | 配置配線の出力 |

AD3 で測ったら ΔX を書き加える。50 MS/s では 20 ns 刻みなので、周波数のずれを ppm で見るには長い区間の測り方 (5-12・12-4) が要る。

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.042・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack・`gowin_pll` で、本文のファイルを走らせ直した。置き場は `sim/10-pll-div2m.v` `sim/10-pll.v` `sim/10-pll-pll108-20k.v` `sim/10-pll-20k.cst` `sim/10-pll-tb.v` (9K は `sim/10-pll-pll108.v` `sim/10-pll.cst`)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`div2m.v`、`-Wall`) | 警告 0 件 | 0 件 | 合った |
| lint (`top_pll.v pll108.v div2m.v`) | `pll108.v` 側に出力の空きの警告 | PINCONNECTEMPTY 3 件。`rPLL` のモデルが無く MODMISSING のエラーで止まる | 合った |
| `div2m` の変わり目 | 32 クロック、その後 27 クロックごと | 同じ | 合った |
| PLL の設定 (27 MHz × 4 = 108 MHz、VCO 864 MHz) | IDIV 0・FBDIV 3・ODIV 8 | 式で確かめた (27 × (3 + 1) ÷ (0 + 1) = 108、108 × 8 = 864) | 合った |
| `gowin_pll` の表 (`GW2AR-18 C8/I7`、54・108・100・50・2・600 MHz) | 作れた周波数と IDIV・FBDIV・ODIV・VCO | 6 行とも同じ (100.286・50.143・4.500・594.000 MHz を含む。2026-12-14) | 合った |
| 20K の合成 (`-family gw2a`) | rPLL 1・ALU 5・DFFR 5・DFFRE 1・LUT1 7・LUT4 2・MUX2_LUT5 3・MUX2_LUT6 1 | 同じ (0.70+16) | 合った |
| 20K の nextpnr の使用量 (`GW2AR-LV18QN88C8/I7`) | IOB 3 / 66・LUT4 15 / 20,736・ALU 6 / 15,552・DFF 6 / 15,552・rPLL 1 / 2 | 同じ | 合った |
| 20K の `pnr.json` の rPLL の設定 | `FCLKIN` 27.0・`IDIV_SEL` 0・`FBDIV_SEL` 3・`ODIV_SEL` 8 | 同じ | 合った |
| 20K の `pll.clock_in` の配線 | `net was routed` | `'pll.clock_in' net was routed.` | 合った |
| 20K の 108 MHz の最高の周波数 | 569.15 MHz (PASS at 108.00 MHz) | 569.15 MHz (配線前の見積りは 621.50 MHz) | 合った |
| 20K の `top.fs` の大きさ | (記載なし) | 1,360 行・4,618,824 バイト | 通った |
| 9K の `gowin_pll` の表 (`GW1NR-9 C6/I5`) | 9K の小節の 6 行 | 6 行とも同じ (100.286・50.143・3.375・594.000 MHz を含む) | 合った |
| 9K の合成・配置配線 (`GW1NR-LV9QN88PC6/I5`) | 部品は 20K と同じ数・IOB 3 / 71・LUT4 15 / 8,640・ALU 6 / 6,480・DFF 6 / 6,480・rPLL 1 / 2・`ODIV_SEL` 4 | 同じ | 合った |
| 9K の `pll.clock_in` の配線 | 専用のクロックの配線だけで通る | `net was routed using global resources only` | 合った |
| 9K の 108 MHz の最高の周波数 | 245.88 MHz (PASS at 108.00 MHz) | 245.88 MHz | 合った |
| 9K の `top.fs` の大きさ | (記載なし) | 2,069,362 バイト | 合った |

PLL の中身はシミュレーションできないので、108 MHz が実際に出ることは実機で確かめる。

## 実機での結果

2026-12-16 に、Tang Nano 20K で自動の実機テスト ([`tests/fpga-hw/`](../../tests/fpga-hw/README.md)、`npm run fpga:hw -- 8-10`) を走らせた。
本文の `top_pll` と、同じ設定の PLL をもう 1 つ FPGA に入れ、出てくるクロックをボードの 27 MHz で 1 秒ずつ数えた。

| 見る所 | 期待 | 実機 |
| --- | --- | --- |
| PLL の出力 | 108 MHz | 108,000,000 Hz |
| `top_pll` の出力 | 2 MHz | 2,000,000 Hz |
| `locked` | 立ったまま | 立ったまま (落ちた回数 0) |
| 2 MHz の H と L の幅 (もう 1 つの PLL の 108 MHz で数える。2026-12-17) | 27 クロック (250 ns) | 12 回書き直して、H・L ともいつも 27 クロック |
| わざと壊す: 4 倍を 3 倍にする | 81 MHz・1.5 MHz | 81,000,000 Hz・1,500,000 Hz (不合格になった) |

**端数の無い数になるのは、27 MHz の水晶をちょうどとして数えたから**である。PLL の出力は同じ水晶の整数倍なので、水晶がずれていれば一緒にずれ、この数え方では見えない。
そこで別に、ボードの 27 MHz で数えた 1 秒を、時刻サーバー (NTP) の時刻と約 10 分比べた (2026-12-17)。差は 5 ppm 以内だった (手元の 1 枚、室温)。

H と L の幅は、`locked` が立ってから約 1 ms 待って数えた。待たずに数えると、23〜28 クロックの波が混ざることがあった。**書き込んだ直後の PLL の出力は、幅が乱れる。**

確かめていない物: ピンの波形 (AD3 の測定)、LED の光。

## 出典

自作。

- PLL の設定値と範囲 (20K: PFD 3〜500 MHz・CLKOUT 3.90625〜625 MHz・VCO 500〜1250 MHz。9K: PFD 3〜400 MHz・CLKOUT 3.125〜600 MHz・VCO 400〜1200 MHz)、`GW2AR-18 C8/I7` が「untested」で `GW1NR-9 C6/I5` が TangNano9K で試された品という一覧:
  OSS CAD Suite の `gowin_pll` ([Apicula](https://github.com/YosysHQ/apicula) の道具) の出力。20K の範囲は Gowin の [GW2AR series of FPGA Products Data Sheet (DS226)](https://cdn.gowinsemi.com.cn/DS226E.pdf) (DS226-2.7E) の表 3-20 (C8/I7 の列: PFD 3〜500 MHz・VCO 500〜1250 MHz・出力 3.90625〜625 MHz) と合う。**9K の範囲は Gowin の資料では確かめていない**
- `rPLL` のパラメータの意味 (`IDIV_SEL`・`FBDIV_SEL`・`ODIV_SEL`、`ODIV_SEL` が 2・4・8・16 … 128 の値): yosys の `share/yosys/gowin/cells_sim.v` のコメント
- PLL が 2 つ載っていること: nextpnr の `rPLL: 1/2` (20K・9K とも)。9K は 8-2 の表 (Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)) にもある
- Tang Nano 20K のピン配置: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
