---
book: fpga
chapter: 8
id: 8-13
title: ブレッドボードに出す信号は 3 MHz まで — 速いクロックは分周して出す
tier: 100
source: 自作
board: BB
device: FPGA
---

# 8-13 ブレッドボードに出す信号は 3 MHz まで — 速いクロックは分周して出す

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator で動かして値を確かめ、合成・配置配線・ビットストリーム作りまで
> 手元の PC で通した。書き込みと、AD3 での測定は実行していない。
> 「見るべき値」は計算値とシミュレーションの値で、測った値ではない。

Tang Nano 20K の中のクロックは 27 MHz で、8-10 の PLL を使えば 108 MHz にもなる。
FPGA の中ならこの速さで動く。しかし、**ブレッドボードに出して AD3 で測る信号は 3 MHz 以下**にする。
この本の入門までの題の決まりで、理由は、ブレッドボードの浮遊容量と AD3 のオシロの帯域 (9 MHz) の内側なら、
組んだとおりに測れるからである (`.claude/skills/workbook-writing/SKILL.md` の「段と周波数」)。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

ピンに出す信号は、速いクロックを**分周して**作る。この題では 27 MHz から 3 MHz・1 MHz・100 kHz の 3 本を作る。

## 出せる周波数

27 MHz を N 分周すると、周期は N クロック、周波数は 27 MHz ÷ N になる。3 MHz 以下にするには N ≧ 9 である。

| N | 周波数 | H と L のクロック数 | デューティ比 |
| --- | --- | --- | --- |
| 9 | 3 MHz | H 4・L 5 | 44.4 % |
| 10 | 2.7 MHz | H 5・L 5 | 50 % |
| 18 | 1.5 MHz | H 9・L 9 | 50 % |
| 27 | 1 MHz | H 13・L 14 | 48.1 % |
| 54 | 500 kHz | H 27・L 27 | 50 % |
| 270 | 100 kHz | H 135・L 135 | 50 % |

- **N が奇数だと、H と L が同じ長さにならない。** 1 クロックを半分にはできないので、片方が 1 クロック長い。
  3 MHz (N = 9) は H 4 クロック (148 ns)・L 5 クロック (185 ns)
- 27 MHz をそのままピンに出すと、Logic の標本化 (AD3 の上限は 125 MS/s) では 1 周期が 4.6 標本にしかならない (125 ÷ 27 = 4.63、計算値)。
  標本化は一番速い変化の 4 倍以上、というのが `instrument-screen` の目安で、1 周期の中に H と L が 1 標本ずつしか入らない
- 108 MHz は上限を超える (125 ÷ 108 = 1.2 標本)。108 MHz の PLL の出力 (8-10) は、ピンに出さずに分周して使う

## 論理図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/13-divide-for-breadboard.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 27 MHz のクロックは FPGA の中だけで使い、3 つのカウンタで分周してピンに出す

rectangle "4 番ピン\n27 MHz の発振器" as CLK
rectangle "clkdiv N = 9" as D1 #FFF8E1
rectangle "clkdiv N = 27" as D2 #FFF8E1
rectangle "clkdiv N = 270" as D3 #FFF8E1
rectangle "IO73\n3 MHz" as O1
rectangle "IO74\n1 MHz" as O2
rectangle "IO77\n100 kHz" as O3

CLK --> D1
CLK --> D2
CLK --> D3
D1 --> O1
D2 --> O2
D3 --> O3
@enduml
```

</details>

3 つの `clkdiv` は、どれも 27 MHz のクロック (`clk`) で動くカウンタで、出力は FF の出力そのまま。
**分周した信号をほかの回路のクロックにしない。** ピンへ出すだけにする (2-17)。

## Verilog

`clkdiv` は 9K と 20K で同じ。ボードで替わるのは最上位と制約ファイルだけ。

```verilog
// クロックを N 分周した方形波を出す。カウンタが 0 から N - 1 まで数え、前半の N / 2 クロックだけ 1 にする
module clkdiv #(
    parameter N = 9
) (
    input      clk,
    input      rst,
    output reg out
);
    localparam W = $clog2(N);
    localparam [W-1:0] LAST = N[W-1:0] - 1'b1;
    localparam [W-1:0] HIGH = N[W-1:0] / 2;     // 1 にするクロック数 (N が奇数なら切り捨て)

    reg  [W-1:0] cnt;
    wire [W-1:0] nxt = (cnt == LAST) ? {W{1'b0}} : cnt + 1'b1;

    // 書き込んだ直後の値。リセット (S1) を押さなくてもここから始まる (2-18)
    initial begin cnt = {W{1'b0}}; out = 1'b1; end

    always @(posedge clk)
        if (rst) begin
            cnt <= {W{1'b0}};
            out <= 1'b1;
        end else begin
            cnt <= nxt;
            out <= (nxt < HIGH);                // 1 つ先のカウンタの値で決める (out は FF の出力)
        end
endmodule

```verilog
// Tang Nano 20K で 8-13 の分周を動かす最上位。top_div と違うのはボタンの向きとピンの番号だけ
module top_div_20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output out_3m,     // 73 番ピン (ヘッダの並び 01)。27 MHz ÷ 9   = 3 MHz
    output out_1m,     // 74 番ピン (ヘッダの並び 02)。27 MHz ÷ 27  = 1 MHz
    output out_100k    // 77 番ピン (ヘッダの並び 05)。27 MHz ÷ 270 = 100 kHz
);
    clkdiv #(.N(9))   d3m   (.clk(clk), .rst(rst), .out(out_3m));
    clkdiv #(.N(27))  d1m   (.clk(clk), .rst(rst), .out(out_1m));
    clkdiv #(.N(270)) d100k (.clk(clk), .rst(rst), .out(out_100k));
endmodule
```

- `out` は `nxt` (1 つ先のカウンタの値) で決めて FF に入れる。カウンタの値の比べ (`cnt < HIGH`) をそのままピンに出すと、
  カウンタの桁が変わる瞬間にひげが出ることがある。FF の出力だけを出す
- リセット中は `out` を 1 にし、カウンタの 0 で H から始まる。3 つの出力は、リセットが解けたとき立ち上がりがそろう
- `HIGH` を `N / 2` (切り捨て) にしたので、N が奇数なら H が短い。50 % にしたければ偶数の N にする
- 20K のボタンは押すと 1 なので、ボタンの入力 (`rst`) をそのまま `clkdiv` のリセットにつなぐ (8-25)。置き場は `sim/13-divide-for-breadboard-20k.v`

制約ファイル `top.cst` は、クロック・リセット・3 つの出力の 5 組 (置き場は `sim/13-divide-for-breadboard-20k.cst`)。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "out_3m" 73;
IO_PORT "out_3m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out_1m" 74;
IO_PORT "out_1m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out_100k" 77;
IO_PORT "out_100k" IO_TYPE=LVCMOS33 DRIVE=8;
```

- ボタンは押していないとき 0 にしたいので、`rst` は `PULL_MODE=DOWN` にする (8-25)
- `out_100k` はヘッダの IO75 (並び 03) でなく IO77 (並び 05) に置く。IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。IO85 (並び 04) は TF カードの差し込み口と共用なので飛ばす

```bash
# WSL2 の bash
verilator --lint-only -Wall top_div_20k.v clkdiv.v
```

lint は警告 0 件。

## 動かす (シミュレーション)

クロックをそのまま 1 クロックずつ数え、2700 クロック (270 クロックの 10 倍。3 つの周期 9・27・270 の最小公倍数が 270) のあいだの
H と L のクロック数を合計する。

```verilog
// 20K の最上位 (top_div_20k。rst は 1 でリセット) を 1 クロック = 2 時間単位で動かし、out_3m・out_1m・out_100k の H と L のクロック数を数える
module tb_div_20k;
    reg clk = 1'b0;
    reg rst = 1'b1;
    wire out_3m, out_1m, out_100k;
    integer n = 0;
    integer h3 = 0, l3 = 0, h1 = 0, l1 = 0, hk = 0, lk = 0;

    top_div_20k dut (.clk(clk), .rst(rst), .out_3m(out_3m), .out_1m(out_1m), .out_100k(out_100k));

    always #1 clk = ~clk;

    always @(posedge clk) if (!rst) begin
        if (out_3m)   h3 = h3 + 1; else l3 = l3 + 1;
        if (out_1m)   h1 = h1 + 1; else l1 = l1 + 1;
        if (out_100k) hk = hk + 1; else lk = lk + 1;
        n = n + 1;
    end

    initial begin
        #10 rst = 1'b0;
        // 2700 クロック = 270 クロック (3 つの周期 9・27・270 の最小公倍数) の 10 倍を数える
        wait (n == 2700);
        $display("out_3m   : H %0d クロック・L %0d クロック (2700 クロックの合計)", h3, l3);
        $display("out_1m   : H %0d クロック・L %0d クロック", h1, l1);
        $display("out_100k : H %0d クロック・L %0d クロック", hk, lk);
        $finish;
    end
endmodule
```

```bash
# WSL2 の bash
verilator --binary --timing --top-module tb_div_20k tb.v top_div_20k.v clkdiv.v
./obj_dir/Vtb_div_20k
```

```text
out_3m   : H 1200 クロック・L 1500 クロック (2700 クロックの合計)
out_1m   : H 1300 クロック・L 1400 クロック
out_100k : H 1350 クロック・L 1350 クロック
```

- 3 MHz は 300 周期で、1 周期あたり H 4・L 5 (1200 ÷ 300 = 4、1500 ÷ 300 = 5)。1 MHz は 100 周期で H 13・L 14。100 kHz は 10 周期で H 135・L 135
- 上の表の H と L のクロック数と合う

## 合成・配置配線

8-4 と同じ 3 手を通した (書き込みは未実行)。機種の名前は 8-25 の「4 手の打ち方」のとおり。

```bash
# WSL2 の bash
yosys -p "read_verilog top_div_20k.v clkdiv.v; synth_gowin -family gw2a -top top_div_20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

| 見る所 | yosys 0.70+16 |
| --- | --- |
| LUT (LUT1〜4) | 32 |
| MUX2_LUT | 12 |
| ALU | 30 |
| FF | 21 (DFFR 18・DFFS 3) |
| nextpnr の LUT4 (LUT + ALU) | 74 / 20,736 |
| nextpnr の最高の周波数の見積り | 443.07 MHz (27 MHz で PASS) |

FF は 21 個で、カウンタ 4 + 5 + 9 ビットと、出力の FF 3 個 (4 + 5 + 9 + 3 = 21)。
手元の yosys 0.33 は `synth_gowin` に `-family` の指定が無く (`Unknown option`)、20K の合成はできなかった。

### 27 MHz をそのままピンに出すと

`assign out_raw = clk;` だけの回路 (`top_raw`) も、道具は通した。制約は `clk` を 4 番、`out_raw` を 73 番にした (`sim/13-divide-for-breadboard-raw-20k.cst`)。

| 回路 | 結果 |
| --- | --- |
| `top_raw` (27 MHz をそのままピンへ) | 合成・配置配線・ビットストリーム作りとも**エラー無しで通った** (IOB 2 / 384、`.fs` は 4,618,782 バイト) |

**道具は、速すぎる信号をブレッドボードへ出すことを止めない。** 自分で見張る。
ピンに出す前に、`assign` で出す信号が 27 MHz のクロックそのものでないかを `top.v` で確かめる。

## 回路図

接続は 8-3 と同じ。この題では IO73・IO74・IO77 の 3 本を測る。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/13-divide-for-breadboard-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 20K の IO73・IO74・IO77 を AD3 の DIO0・DIO1・DIO2 で読む
parts:
  AD:
    type: device
    at: 4,4
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
    turn: mirror
  U1: tang-nano-20k 8,6
  G1: ground 5.5,5.3
  G2: ground 10.5,5.3
wires:
  - AD.DIO0 -- U1.IO73
  - AD.DIO1 -- U1.IO74
  - AD.DIO2 -| 6.5,4.75
  - U1.IO77 -- 6.5,4.75
  - AD.GND -| 5.5,5.3
  - U1.GND39 -| 10.5,5.3
```

</details>

- 27 MHz のクロック (4 番) とリセットの押しボタン (88 番) は、ボードの上で FPGA につながっている
- IO73・IO74・IO77 は 3.3 V のピン。20K のヘッダのピンは全部 3.3 V (8-2)

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み (書き込んだあとは電池でも動かせる) |
| — | ブレッドボード (half、30 列) | 1 | ボードが 10〜29 列を覆い、左の 1〜9 列に電池と D<sub>1</sub> を置く |
| — | ジャンパ線 | 9 本 | GND の 3 本、DIO の 3 本、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |
| AD | Analog Discovery 3 | 1 | Logic で IO73・IO74・IO77 を測る |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/13-divide-for-breadboard-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 配線は 8-3 のまま。i10・i11・i14 を DIO0〜2 へ。電池でも動かせる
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
  - AD.DIO2 -- i14 orange
```

</details>

- 置き方と線の色は 8-3 の図2 と同じ (`@ b10`)。IO73・IO74・IO77 はヘッダの並び 01・02・05 で、下の列の 10・11・14 列
- 電池の配線は 8-3 の「電池で動かす」と同じ。D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。書き込みには USB-C が要るので、電池は書き込んだあとに PC から離して動かすときに使う。`5V` のピンから入れて動くかは確かめていない
- 出す信号は 3 MHz 以下。線は短いほうがよい
- 20K のヘッダの IO75 (並び 03) は BL616 の起動の切り替え、IO85 (並び 04) は TF カード、IO15・IO16 (並び 06・07) はボードの LED につながる。出力を 4 本以上に増やすときもこれらは避け、IO27 (並び 08)・IO28 (並び 09) の順に使う

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・最上位と制約・合成の結果 (図5・図6)</summary>

9K (8-2) では、置き方と電池の配線が 8-3 の「Tang Nano 9K で組むとき」と同じになる (full のブレッドボードに `@ b10`、電池とダイオードは左の 1〜9 列)。3 本の出力はヘッダの IO38・IO37・IO36 (並び 01〜03) に置き、DIO0〜DIO2 を j 行から取る。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/13-divide-for-breadboard-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図5 IO38・IO37・IO36 を AD3 の DIO0・DIO1・DIO2 で読む。GND は共通
parts:
  AD:
    type: device
    at: 1,3.8
    label: AD3
    pins: [DIO0, DIO1, DIO2, GND]
    turn: mirror
  U1: tang-nano-9k 8,6
  G1: ground 3.5,5
  G2: ground 10.5,9.3
wires:
  - AD.DIO0 -| 5,3.24
  - U1.IO38 |- 5,3.24
  - AD.DIO1 -| 5.5,3.49
  - U1.IO37 |- 5.5,3.49
  - AD.DIO2 -| 6,3.74
  - U1.IO36 |- 6,3.74
  - AD.GND -| 3.5,5
  - U1.GND |- 10.5,8.74 -- 10.5,9.3
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/13-divide-for-breadboard-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図6 Tang Nano 9K で組むとき。j10〜j12 を DIO0〜DIO2 へ。電池でも動かせる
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
  - AD.DIO2 -- j12 orange
```

</details>

| 信号 | 20K のピン (ヘッダの番号) | 9K のピン (ヘッダの番号) |
| --- | --- | --- |
| `out_3m` | IO73 (並び 01) | IO38 (並び 01) |
| `out_1m` | IO74 (並び 02) | IO37 (並び 02) |
| `out_100k` | IO77 (並び 05) | IO36 (並び 03) |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| リセットの押しボタン | 88 (`rst`。押すと 1) | 4 (`rst_n`。押すと 0) |

9K のボタンは押すと 0 なので、最上位はリセットの入力を `rst_n` にして NOT を通す。`clkdiv` は 1 行も変えない (置き場は `sim/13-divide-for-breadboard.v`)。

```verilog
// 27 MHz を分周して、ブレッドボードに出せる周波数 (3 MHz 以下) の信号を 3 本出す
module top_div (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン (押すと 0)
    output out_3m,     // IO38。27 MHz ÷ 9   = 3 MHz
    output out_1m,     // IO37。27 MHz ÷ 27  = 1 MHz
    output out_100k    // IO36。27 MHz ÷ 270 = 100 kHz
);
    wire rst = ~rst_n;

    clkdiv #(.N(9))   d3m   (.clk(clk), .rst(rst), .out(out_3m));
    clkdiv #(.N(27))  d1m   (.clk(clk), .rst(rst), .out(out_1m));
    clkdiv #(.N(270)) d100k (.clk(clk), .rst(rst), .out(out_100k));
endmodule
```

9K の制約ファイル (置き場は `sim/13-divide-for-breadboard.cst`):

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "out_3m" 38;
IO_PORT "out_3m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out_1m" 37;
IO_PORT "out_1m" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "out_100k" 36;
IO_PORT "out_100k" IO_TYPE=LVCMOS33 DRIVE=8;
```

シミュレーションは、本文の試験台の `rst` を `rst_n` に替え (初めは 0、`#10` で 1)、`top_div` を動かす (置き場は `sim/13-divide-for-breadboard-tb.v`)。H と L のクロック数は 20K と同じ 1200・1500、1300・1400、1350・1350 だった。

9K の合成・配置配線は、機種の名前を替えて打つ。

```bash
# WSL2 の bash
yosys -p "read_verilog top_div.v clkdiv.v; synth_gowin -top top_div -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
```

| 見る所 | yosys 0.33 | yosys 0.69+274 |
| --- | --- | --- |
| LUT (LUT1〜4) | 56 | 33 |
| MUX2_LUT | 4 | 12 |
| ALU | 32 | 30 |
| FF | 21 | 21 |
| nextpnr の LUT4 (LUT + ALU) | 98 / 8,640 | 75 / 8,640 |
| nextpnr の最高の周波数の見積り | 130.11 MHz (27 MHz で PASS) | 222.22 MHz (27 MHz で PASS) |

- `top_raw` (27 MHz をそのままピンへ) も 9K でエラー無しで通った (IOB 2 / 276、`.fs` は 2,069,320 文字)。9K の 1.8 V のピン (8-5) と同じで、道具は止めない
- **右の列の `IO79`〜`IO86` (BANK3) は 1.8 V** なので、この本の測る線には使わない (0-3)。IO38・IO37・IO36 は 3.3 V
- ボードの名前は `tangnano9k` (`openFPGALoader -b tangnano9k`。未実行)

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0〜DIO2 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 200 ns/div (窓 2 µs (マイクロ秒))。3 MHz が 6 周期、1 MHz が 2 周期入る |
| 標本化 | 100 MS/s。3 MHz の H (148 ns) の中に 14 標本 |
| トリガ | DIO0 (3 MHz) の立ち上がり |

## Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/13-divide-for-breadboard.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 同じ 27 MHz から、3 MHz・1 MHz・100 kHz が立ち上がりをそろえて出る
device: ad3
time: 200ns/div
start: -200ns
sample: 100MHz
signals:
  out_3m:   dio0 clock 3MHz duty 44%
  out_1m:   dio1 clock 1MHz duty 48%
  out_100k: dio2 clock 100kHz
cursors: [74ns, 1.074us]
trigger: out_3m rising at 0s
```

</details>

- 3 つの信号は、リセットが解けたクロックで同時に立ち上がる (t = 0)。画面は、この立ち上がりにトリガをかけた形
- カーソルは H の中 (立ち上がりから 74 ns 後) と、そこから 1 µs あとに置いた。ΔX (Δ はデルタ) が 1 µs、1/ΔX が 1 MHz
- 3 MHz は 1 µs のあいだに 3 周期、100 kHz はこの窓の中では H のまま。100 kHz の周期 10 µs を見るには窓を 20 µs (2 µs/div) 以上にする

## 見るべき値

計算値とシミュレーションの値。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| IO73 の周期と周波数 | 333 ns・3.000 MHz (目安) | 27 MHz ÷ 9 (計算値)。実際は水晶のずれ (ppm) の分だけずれる |
| IO73 の H と L | 148 ns・185 ns (目安。デューティ比 44.4 %) | 4 クロック・5 クロック ÷ 27 MHz (計算値) |
| IO74 の周期 | 1.000 µs (目安) | 27 クロック ÷ 27 MHz (計算値) |
| IO74 の H と L | 481 ns・519 ns (目安) | 13 クロック・14 クロック (計算値。シミュレーションで 13・14 を確かめた) |
| IO77 の周期 | 10.00 µs (目安) | 270 クロック ÷ 27 MHz (計算値) |
| 3 本の立ち上がりのずれ | 0 (そろう。目安) | リセット中は 3 本とも 1、解けたクロックで同時に数え始める |
| 使った量 | LUT4 74・FF 21・IOB 5 (0.70+16) | nextpnr |

実機で測ったら、3 MHz の H の幅 (予想 148 ns) を書き加える。ΔX の読み (1 µs の窓の中の 3 周期) を 100 MS/s の 10 ns 刻みで確かめられる。
もし 27 MHz (または 108 MHz) をピンに出して測るなら、それはこの本の範囲外で、題を分けて扱う。

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack で、本文と 9K の小節のファイルを走らせ直した。
置き場は `sim/13-divide-for-breadboard-clkdiv.v` `sim/13-divide-for-breadboard-20k.v` `sim/13-divide-for-breadboard-20k.cst`
`sim/13-divide-for-breadboard-20k-tb.v` `sim/13-divide-for-breadboard-raw.v` (`top_raw`) `sim/13-divide-for-breadboard-raw-20k.cst`、
9K は `sim/13-divide-for-breadboard.v` `sim/13-divide-for-breadboard.cst` `sim/13-divide-for-breadboard-tb.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`top_div_20k.v clkdiv.v`、`-Wall`) | 警告 0 件 | 0 件 (`sim/` の置き場ではファイル名とモジュール名が違うので、`DECLFILENAME` を外して見た) | 合った |
| 20K の `out_3m` の H・L (2700 クロック) | 1200・1500 | 同じ | 合った |
| 20K の `out_1m` の H・L | 1300・1400 | 同じ | 合った |
| 20K の `out_100k` の H・L | 1350・1350 | 同じ | 合った |
| 20K の合成 (0.70+16、`-family gw2a`) | LUT 32・MUX2_LUT 12・ALU 30・FF 21 | 同じ (LUT1 11・LUT2 5・LUT3 7・LUT4 9、DFFR 18・DFFS 3) | 合った |
| 20K の合成 (0.33) | できない | `synth_gowin -family` が `Unknown option` | 合った |
| 20K の nextpnr (`GW2AR-LV18QN88C8/I7`) | LUT4 74・443.07 MHz (27 MHz で PASS) | 同じ (ALU 42・DFF 21・IOB 5 / 384。`.fs` は 4,618,782 バイト) | 合った |
| 20K の `top_raw` の配置配線・ビットストリーム | エラー無し・IOB 2 / 384・`.fs` 4,618,782 バイト | 同じ (`No Fmax available`) | 合った |
| 9K の `top_div` の H・L | 20K と同じ | 同じ (1200・1500、1300・1400、1350・1350) | 合った |
| 9K の合成 (0.33) | LUT 56・MUX2_LUT 4・ALU 32・FF 21 | 同じ (DFFR 18・DFFS 3) | 合った |
| 9K の合成 (0.70+16) | LUT 33・MUX2_LUT 12・ALU 30・FF 21 | 同じ | 合った |
| 9K の nextpnr (0.33 の `json`) | LUT4 98・130.11 MHz (27 MHz で PASS) | 同じ (ALU 42・DFF 21・IOB 5) | 合った |
| 9K の nextpnr (0.70+16 の `json`) | LUT4 75・222.22 MHz | 同じ | 合った |
| 9K の `top_raw` の配置配線・ビットストリーム | エラー無し・IOB 2 / 276・`.fs` 2,069,320 | 同じ (`No Fmax available`。どちらの版でも) | 合った |

20K の配置配線は、`out_100k` を 75 番から 77 番へ移したあと回し直した。最高の周波数の見積りは 416.84 MHz から 443.07 MHz に変わり (置き場所が変わるため)、ほかの数は変わらなかった。
9K の小節の 0.69+274 の列の数は、手元の 0.70+16 で同じだった。確かめていない数は無い (書き込みと測定は実行していない)。

## 出典

自作。

- 3 MHz の決まり: この本の `README.md` の「段と周波数」と、`.claude/skills/workbook-writing/SKILL.md` の段と周波数の表
- 標本化の目安 (一番速い変化の 4 倍以上): `instrument-screen` の手引き。AD3 の Logic の上限 125 MS/s: tommie-fence の logic フェンスの早見表 (`device: ad3`)
- 20K のクロックは 27 MHz (4 番ピン)・リセットの押しボタン (88 番、押すと 1、`PULL_MODE=DOWN`): Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の制約ファイル (8-25)
- 9K のクロックは 27 MHz (52 番ピン)・リセットの押しボタン (4 番): Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の制約ファイル
