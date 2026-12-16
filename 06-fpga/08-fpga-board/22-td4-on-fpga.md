---
book: fpga
chapter: 8
id: 8-22
title: TD4 を FPGA で動かす — TD4.v を変えずに、分周した 5 Hz をクロックに
tier: 100
source: 自作 (TD4.v は Soft-FPGA-TD4 のもの。元は asfdrwe の simpleTD4、MIT ライセンス)
board: BB
device: FPGA
---

# 8-22 TD4 を FPGA で動かす — TD4.v を変えずに、分周した 5 Hz をクロックに

> [!WARNING]
> **この題は実機で組んでいない。** Verilator で動かして値を確かめ、合成・配置配線・ビットストリーム作りまで
> 手元の PC で通した。書き込みと、DIP スイッチ・LED・AD3 での確かめは実行していない。
> 「見るべき値」はシミュレーションの値と計算値で、測った値ではない。

8-6 では 1-1 のゲートを、Verilog を変えずに Tang Nano 20K に載せた。この題では 5-8 の 4 ビット CPU の TD4 を、
**`TD4.v` を 1 行も変えずに**載せる。Pico 2 の主ループの役 (クロック・リセット・ピン) を最上位と制約ファイルが受け持つのは 8-6 の表のとおり。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## 回路図・実体配線図

回路・部品は 8-6 と同じ (回路図は 8-6 の図1)。制約ファイルは `sim/22-td4-on-fpga-20k.cst`。実体配線図は 8-6 の配線に電池を足して、ここに描く (図1)。
DIP スイッチの 4 本が TD4 の `in_port`、AD3 の DIO3〜DIO0 が `out`、DIO4 が `td4_clk` (ヘッダの並び 09、IO28) を読む。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/22-td4-on-fpga-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図1 AD3 はヘッダの並び 01・02・05・08・09、DIP スイッチは 10〜13。電池でも動かせる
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
  SW1: dip-switch4 @ e33 r180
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
  - -t38 -- -b38 black
  - a33 -- -t33 black
  - a34 -- -t34 black
  - a35 -- -t35 black
  - a36 -- -t36 black
  - j19 -- j36 yellow [v24]
  - j20 -- j35 orange [v17]
  - j21 -- j34 yellow [v10]
  - j22 -- j33 orange [v3]
  - AD.DIO3 -- j10 green
  - AD.DIO2 -- j11 green
  - AD.DIO1 -- j14 green
  - AD.DIO0 -- j17 green
  - AD.DIO4 -- j18 purple
  - AD.GND -- -b25 black
```

</details>

- 20K は 10 列から挿す (8-3 の図2)。AD3 へ出す 5 本は 8-6 と同じくヘッダの並び 01・02・05・08・09、DIP スイッチはその先の IO25・IO26・IO29・IO30 (並び 10〜13) で、33〜36 列に挿す
- 20K のヘッダの IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)。IO85 (並び 04) は TF カードの差し込み口と共用なので、これも飛ばした
- 20K のヘッダの IO15・IO16 (並び 06・07) はボードの LED にもつながるピンなので、外へ出す信号には使わない (8-25)
- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` から入れて動くかは未確認)。左の 1〜9 列に置いた。
  赤は電池からボードの `5V` (10 列) までの + だけで、上の + のレールから IO のピンへ線を引かない
- 5 Hz の TD4 は電池で PC から離しても動く。書き込みだけは USB-C のケーブルで行う

`top_td4` も `TD4.v` も変えず、20K のボタン (押すと 1) を反転する包み `sim/22-td4-on-fpga-20k.v` (`top20k`) で包む (8-25)。
20K の制約ファイル `sim/22-td4-on-fpga-20k.cst` のピンの行 (プルアップなどの `IO_PORT` の行は省いた):

```text
IO_LOC "clk" 4;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "sw_n[3]" 25;
IO_LOC "sw_n[2]" 26;
IO_LOC "sw_n[1]" 29;
IO_LOC "sw_n[0]" 30;
IO_LOC "led_n[0]" 15;
IO_LOC "led_n[1]" 16;
IO_LOC "led_n[2]" 17;
IO_LOC "led_n[3]" 18;
IO_LOC "out[3]" 73;
IO_LOC "out[2]" 74;
IO_LOC "out[1]" 77;
IO_LOC "out[0]" 27;
IO_LOC "td4_clk" 28;
```

### Tang Nano 9K で組むとき

<details><summary>9K の実体配線図・ピンの表・制約ファイル・合成の結果 (図4)</summary>

9K (8-2) の回路図は 8-6 の図3、制約ファイルは `td4.cst` (`sim/06-same-verilog-on-fpga-td4.cst`)。9K は `top_td4` をそのまま最上位にする (ボタンは押すと 0 なので包みは要らない)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/22-td4-on-fpga-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 9K で組むとき。電池と D1 は左の 1〜5 列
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

- 置き方と線の色は 8-6 の図4 と同じ。DIP スイッチは 37〜40 列で、FPGA の IO51・IO53・IO54・IO55 (並び 17〜20) から黄と橙の線
- 電池と D<sub>1</sub> は左の 1〜5 列に置いた。赤は電池からボードの `5V` (27 列) までの + だけ

| 信号 | 20K | 9K |
| --- | --- | --- |
| クロック `clk` (27 MHz) | 4 番 | 52 番 |
| ボタン (S1) | 88 番 (`btn`、押すと 1。包みで反転して `rst_n` へ) | 4 番 (`rst_n`、押すと 0) |
| `out[3]`〜`out[0]` (AD3 の DIO3〜DIO0) | IO73・IO74・IO77・IO27 (ヘッダの並び 01・02・05・08) | IO38・IO37・IO36・IO39 (ヘッダの並び 01〜04) |
| `td4_clk` (AD3 の DIO4) | IO28 (ヘッダの並び 09) | IO25 (ヘッダの並び 05) |
| `sw_n[3]`〜`sw_n[0]` (DIP スイッチ) | IO25・IO26・IO29・IO30 (ヘッダの並び 10〜13) | IO51・IO53・IO54・IO55 (ヘッダの並び 17〜20) |
| `led_n[0]`〜`led_n[3]` (ボードの LED) | 15・16・17・18 番 | 10・11・13・14 番 |

- **9K の IO25 はヘッダの並び 05 で、20K の IO25 (ヘッダの並び 10) とは別のピンである。** 番号が同じでも場所は違うので、表の「ヘッダの何番」で挿す
- ボードのクロック (52 番)・押しボタン (4 番)・LED (10・11・13・14 番) は Sipeed の TangNano-9K-example の `led/src/9K_LED_project.cst` による

9K の合成・配置配線は、8-4 の 9K の打ち方で通した (yosys 0.33・nextpnr 0.11.1-54・gowin_pack。書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_td4.v blink.v TD4.v; synth_gowin -top top_td4 -json top_td4.json; stat"
nextpnr-himbaechel --json top_td4.json --write pnr_td4.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C --vopt cst=td4.cst --freq 27
gowin_pack -d GW1N-9C -o top_td4.fs pnr_td4.json
openFPGALoader -b tangnano9k top_td4.fs
```

| 回路 | 合成した結果 (yosys 0.33) | nextpnr の最高の周波数の見積り |
| --- | --- | --- |
| `top_td4` (9K) | LUT 50 (LUT1 25・LUT2 8・LUT3 8・LUT4 9)・FF 35 (DFFC 4・DFFCE 8・DFFR 22・DFFRE 1)・ALU 30 | 27 MHz のクロック 156.94 MHz、TD4 のクロック 249.88 MHz |

yosys 0.70+16 で合成すると、9K でも LUT 28 (LUT1 8・LUT2 1・LUT3 5・LUT4 14)・ALU 29・FF 35、nextpnr の LUT4 62 になる。
最高の周波数の見積りは `div.clk` 207.34 MHz・`cpu.clock` 182.25 MHz (クロックの名前も版で変わる)。

</details>

## 論理図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/22-td4-on-fpga.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図2 top_td4 は TD4.v を変えずに入れ、クロック・入力・出力の向きだけを合わせる

rectangle "4 番ピン\n27 MHz" as CLK
rectangle "88 番ピンの押しボタン\n(押すと 1。top20k で反転し\nrst_n は押すと 0)" as BTN
rectangle "DIP スイッチ\nsw_n[3:0] (ON で 0)" as SW
rectangle "blink\nBLINK_HZ = 5" as DIV #FFF8E1
rectangle "NOT × 4" as INV #E6F4EA
rectangle "TD4\n(Soft-FPGA-TD4 の TD4.v)" as CPU #FFF8E1
rectangle "NOT × 4" as INV2 #E6F4EA
rectangle "ボードの LED\nled_n[3:0] (0 で点く)" as LED
rectangle "ヘッダ out[3:0]\n→ AD3 の DIO3〜DIO0" as OUT
rectangle "ヘッダ td4_clk\n→ AD3 の DIO4" as TCK

CLK --> DIV : clk
BTN --> DIV : rst (反転して)
BTN --> CPU : reset_n
SW --> INV
INV --> CPU : in_port
DIV --> CPU : clock (5 Hz)
DIV --> TCK
CPU --> INV2 : out_port
INV2 --> LED
CPU --> OUT : out_port
@enduml
```

</details>

## Verilog

`TD4.v` は Soft-FPGA-TD4 の `verilator-TD4/TD4.v`、`blink.v` は 2-7 のものをそのまま使う (ここには写さない)。

### top_td4.v — TD4

```verilog
// Tang Nano に TD4 を載せる最上位 (9K と 20K で同じ。20K は top20k で包む)。TD4.v は Soft-FPGA-TD4 のまま変えない
module top_td4 #(
    parameter CLK_HZ = 27_000_000
) (
    input        clk,       // ボードの 27 MHz (20K は 4 番ピン、9K は 52 番ピン)
    input        rst_n,     // 押しボタン。0 でリセット (20K は 88 番ピンを top20k で反転、9K は 4 番ピン)
    input  [3:0] sw_n,      // DIP スイッチ。ON で 0 (FPGA の中でプルアップ)
    output [3:0] led_n,     // ボードの LED。0 で点く
    output [3:0] out,       // out_port をヘッダにも出す。AD3 で読む
    output       td4_clk    // TD4 のクロック。AD3 で読む
);
    wire       slow;
    wire [3:0] out_port;

    // 2-7 の blink を 5 Hz で回して TD4 のクロックにする (Pico 2 の 100 ms ごとの反転と同じ 200 ms の周期)
    blink #(.CLK_HZ(CLK_HZ), .BLINK_HZ(5)) div (.clk(clk), .rst(~rst_n), .led(slow));

    /* verilator lint_off PINCONNECTEMPTY */    // pc_out・op・alu_data はピンに出さない
    TD4 cpu (.clock(slow), .reset_n(rst_n), .in_port(~sw_n), .out_port(out_port),
             .pc_out(), .op(), .alu_data());
    /* verilator lint_on PINCONNECTEMPTY */

    assign led_n   = ~out_port;
    assign out     = out_port;
    assign td4_clk = slow;
endmodule
```

**TD4 のクロックに、分周した信号 (`slow`) をそのまま使っている。** 2-17 で「やってはいけない」とする書き方である。
`TD4.v` はクロックイネーブルの入力を持たないので、変えずに載せるにはこうするしかない。
5 Hz なら間に合いの心配は無いが、速い回路ではクロックイネーブル (2-5) に書き直す。

### top20k — 20K の包み

```verilog
// 8-22 の top_td4 を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので、反転して rst_n に渡す (8-25)。
// top_td4 (sim/06-same-verilog-on-fpga-td4.v) も TD4.v も変えない
module top20k (
    input        clk,       // 4 番ピン。ボードの 27 MHz
    input        btn,       // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    input  [3:0] sw_n,      // DIP スイッチ。ヘッダの IO25・IO26・IO29・IO30 (並び 10〜13)。ON で 0
    output [3:0] led_n,     // ボードの LED (15〜18 番ピン)。0 で点く
    output [3:0] out,       // ヘッダの IO73・IO74・IO77・IO27 (並び 01・02・05・08)。AD3 の DIO3〜DIO0
    output       td4_clk    // ヘッダの IO28 (並び 09)。AD3 の DIO4
);
    // 書き込んだ直後の 8 クロックは、S1 を押さなくてもリセットする (2-18)
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst_i = btn || !por[3];

    top_td4 u (.clk(clk), .rst_n(~rst_i), .sw_n(sw_n), .led_n(led_n), .out(out), .td4_clk(td4_clk));
endmodule
```

### lint

```bash
# WSL2 の bash
verilator --lint-only -Wall --no-timing top_td4.v blink.v TD4.v
verilator --lint-only --no-timing TD4.v
```

- `TD4.v` だけを `-Wall` 無しで lint すると警告 0 件 (Soft-FPGA-TD4 と同じ `--no-timing`)
- `-Wall` を付けると、`TD4.v` の中に 9 件 (`#1` の遅れを無視する `ASSIGNDLY` 5 件、初期値のある変数への代入 `PROCASSINIT` 2 件、
  非同期のリセットとの混ざり `SYNCASYNCNET` 2 件) と、`top_td4.v` の `slow` に `SYNCASYNCNET` が 1 件、計 10 件出る。
  `TD4.v` の分は直さない (変えずに載せるのが題の主旨)。`slow` の 1 件は、上の「分周した信号をクロックに使う」ことを言っている

## 動かす (シミュレーション)

`CLK_HZ` を 10 にして、TD4 のクロックを 1 クロックおきに反転させ、`out` の並びを見る。

```verilog
// CLK_HZ = 10 にして、TD4 のクロック (5 Hz の分周) を 1 クロックおきに反転させ、out の並びを見る
module tb_td4;
    reg clk = 0;
    reg rst_n = 0;
    wire [3:0] led_n;
    wire [3:0] out;
    wire       td4_clk;
    integer n = 0;

    top_td4 #(.CLK_HZ(10)) u (.clk(clk), .rst_n(rst_n), .sw_n(4'b1111),
                              .led_n(led_n), .out(out), .td4_clk(td4_clk));

    always #1 clk = ~clk;

    always @(posedge td4_clk) if (rst_n) begin
        #2 $display("after TD4 clock %2d: pc=%h out=%b", n, u.cpu.pc, out);
        n = n + 1;
        if (n == 12) $finish;
    end

    initial #5 rst_n = 1;
endmodule
```

```bash
# WSL2 の bash
verilator --binary --timing -Wno-fatal --top-module tb_td4 tb_td4.v top_td4.v blink.v TD4.v
./obj_dir/Vtb_td4 | grep after
```

```text
after TD4 clock  0: pc=1 out=0011
after TD4 clock  1: pc=2 out=0110
after TD4 clock  2: pc=3 out=1100
after TD4 clock  3: pc=4 out=1000
after TD4 clock  4: pc=5 out=1000
after TD4 clock  5: pc=6 out=1100
after TD4 clock  6: pc=7 out=0110
after TD4 clock  7: pc=8 out=0011
after TD4 clock  8: pc=9 out=0001
after TD4 clock  9: pc=0 out=0001
after TD4 clock 10: pc=1 out=0011
after TD4 clock 11: pc=2 out=0110
```

- `TD4.v` の ROM の中身は、`OUT` を 9 回並べて最後に `JMP 0000` で頭に戻る LED の模様。10 クロックで 1 巡りする
- この ROM は入力ポートを読まないので、DIP スイッチを動かしても模様は変わらない。DIP スイッチが効くのは、ROM を `IN` を使うプログラムに替えたとき (10-1)
- `TD4.v` には `$monitor` があり、シミュレーションでは毎クロックの行も出る (上では `grep` で外した)。合成では yosys が無視する

## 合成・配置配線

8-25 の 20K の打ち方で 3 手を通した (yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack。書き込みは未実行)。

```bash
# WSL2 の bash
yosys -p "read_verilog top20k.v top_td4.v blink.v TD4.v; synth_gowin -family gw2a -top top20k -json top20k.json; stat"
nextpnr-himbaechel --json top20k.json --write pnr_td4.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C --vopt cst=22-td4-on-fpga-20k.cst --freq 27
gowin_pack -d GW2A-18C -o top20k.fs pnr_td4.json
openFPGALoader -b tangnano20k top20k.fs
```

| 回路 | 合成した結果 (yosys 0.70+16) | nextpnr の最高の周波数の見積り |
| --- | --- | --- |
| `top20k` | LUT 32 (LUT1 9・LUT2 7・LUT3 7・LUT4 9)・FF 39 (DFFC 4・DFFCE 8・DFFR 22・DFFRE 1・DFF 1・DFFE 3)・ALU 33。nextpnr の数え方で LUT4 72・ALU 40・DFF 39・IOB 15 | 27 MHz のクロック 334.90 MHz、TD4 のクロック 390.02 MHz |

- `top20k` の FF のうち DFFR・DFFRE の 23 個は `blink` (22 ビットのカウンタと `slow`)、DFFC・DFFCE の 12 個が TD4 の分、残りの DFF・DFFE の 4 個が自動リセットの `por`
- TD4 のレジスタは A・B・OUT・PC の 4 ビット × 4 と桁上げの 1 ビットで 17 ビットあるが、合成すると 12 個になった。
  ROM の中身が決まっていて、どこにも効かないレジスタを yosys が消したと見られる。どう消えたかは 8-23 で報告を読む
- TD4 のクロックは 5 Hz で使うので、最高の周波数の見積りより 8 千万倍以上遅い。間に合いの心配は無い
- OS の yosys 0.33 は `synth_gowin` に `-family` の指定が無く、20K の合成はできない (8-25)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0〜DIO4 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| バス | `OUT` を DIO3 (上位)〜DIO0 (下位) で作り、2 進で表示 |
| 時間軸 | 250 ms/div (窓 2.5 s)。10 クロック (2 s) の 1 巡りが入る |
| 標本化 | 1 kS/s。見る一番速い変化 (5 Hz のクロックの 100 ms ごとの切り替え) よりずっと速い |
| トリガ | DIO4 (`td4_clk`) の立ち上がり。`JMP` で頭に戻るクロックに合わせる (下の図の t = 0) |

## Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/22-td4-on-fpga.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 TD4 の out は 5 Hz のクロックの立ち上がりで変わり、10 クロック (2 s) で 1 巡りする
device: ad3
time: 250ms/div
start: -150ms
sample: 1kHz
signals:
  td4_clk: dio4 clock 5Hz
  out3: dio3 pattern 0000111100000 bit 200ms from -200ms
  out2: dio2 pattern 0001100110000 bit 200ms from -200ms
  out1: dio1 pattern 0011000011001 bit 200ms from -200ms
  out0: dio0 pattern 1110000001111 bit 200ms from -200ms
buses:
  OUT: out3..out0 bin
cursors: [150ms, 2150ms]
trigger: td4_clk rising at 0s
```

</details>

- t = 0 の立ち上がりは `JMP 0000` を実行するクロック。`OUT` は 0001 のまま残り、次の立ち上がり (200 ms) から 0011 → 0110 → 1100 → 1000 と進む
- カーソルはクロックの L の真ん中 (立ち上がりから 150 ms) に、10 クロックあけて置いた。ΔX (Δ はデルタ) が 1 巡りの 2 s になる
- 値の並びは、上の Verilator の表 (`after TD4 clock 0`〜) と同じ

## 見るべき値

シミュレーションの値と計算値。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| `td4_clk` の周期 | 200 ms (5 Hz) (計算値) | `blink` の `HALF` = 27 000 000 / 10 = 2 700 000 クロック |
| `OUT` の並び | 0011 → 0110 → 1100 → 1000 → 1000 → 1100 → 0110 → 0011 → 0001 → 0001 | TD4 のシミュレーション |
| 1 巡りの時間 (ΔX) | 2.000 s (10 クロック) (計算値) | 同上 |
| Pico 2 と比べて変えた Verilog の行 | 0 行 (`TD4.v`) | 書いた物 |

実機で組んだら、`OUT` の並びが Pico 2 の 5-8 の並びと同じかを、Logic の図を並べて比べる。
並びは同じで、違うのは時間の刻み (Pico 2 は主ループの `sleep_ms`、FPGA は 27 MHz の水晶) だけのはずである。

## シミュレーションでの確かめ (対象外を含む)

Verilator 5.042・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63 で、本文の `top_td4.v` `tb_td4.v` と 20K の包み `sim/22-td4-on-fpga-20k.v`・`sim/22-td4-on-fpga-20k.cst` を走らせ直した。
`blink.v` は 2-7、`TD4.v` は Soft-FPGA-TD4 の `verilator-TD4/TD4.v` (コミット b74bed1) を使った。
`top_td4.v` と `tb_td4.v` の置き場は 8-6 と同じ `sim/06-same-verilog-on-fpga-td4.v` `sim/06-same-verilog-on-fpga-td4-tb.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`TD4.v`、`--no-timing`、`-Wall` なし) | 警告 0 件 | 0 件 | 合った |
| lint (`top_td4.v blink.v TD4.v`、`-Wall`) | 10 件 (ASSIGNDLY 5・PROCASSINIT 2・SYNCASYNCNET 3) | 同じ 10 件。`top_td4.v` の `slow` が 1 件 | 合った |
| TD4 の `out` の並び (12 クロック) | 0011 0110 1100 1000 1000 1100 0110 0011 0001 0001 0011 0110 | 同じ。pc は 1〜9、0、1、2 | 合った |
| 図3 の 4 本の pattern | `out3`〜`out0` の 13 個ずつ | 上の並びから読み直して同じ | 合った |
| 合成 `top20k` (0.70+16) | LUT 32 (9・7・7・9)・FF 39 (DFFC 4・DFFCE 8・DFFR 22・DFFRE 1・DFF 1・DFFE 3)・ALU 33 | 同じ | 合った |
| nextpnr `top20k` | LUT4 72・ALU 40・DFF 39・IOB 15、334.90 MHz・390.02 MHz | 同じ (`u.clk`・`u.cpu.clock`)。`gowin_pack -d GW2A-18C` で 4,618,782 バイト | 合った |
| 9K の合成 `top_td4` (0.33) | LUT 50 (25・8・8・9)・FF 35 (DFFC 4・DFFCE 8・DFFR 22・DFFRE 1)・ALU 30 | 同じ | 合った |
| 9K の nextpnr `top_td4` (0.33 の `json`) | 27 MHz のクロック 156.94 MHz、TD4 のクロック 249.88 MHz | 同じ (`div.clk` 156.94・`slow` 249.88。使用量は LUT4 86・ALU 36・DFF 35・IOB 15) | 合った |
| 9K の nextpnr `top_td4` (0.70+16 の `json`) | LUT 28 (8・1・5・14)・ALU 29・FF 35、LUT4 62、207.34 MHz・182.25 MHz | 同じ (`div.clk`・`cpu.clock`) | 合った |

20K の配置配線は、ピンをヘッダの IO75 (並び 03)・IO85 (並び 04) から外したあと (8-6 と同じ並び) 回し直した。最高の周波数の見積りは 385.06 MHz・406.67 MHz から 353.86 MHz・338.29 MHz に変わり (置き場所が変わるため)、使った量とビットストリームの大きさは変わらなかった。
2026-12-15 に `top20k` へ自動リセット (`por`)、`blink` に `initial` を足して回し直した。20K は LUT4 が 62 から 72、DFF が 35 から 39 に増えた。9K の使った量は変わらない。

確かめていない数: 実機 (20K・9K) の DIP スイッチ・LED・AD3 の測定。

## 出典

自作。

- TD4 の Verilog と Pico 2 での動かし方: [tommie-jp/Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) の `verilator-TD4/TD4.v` と `main.cpp`。
  TD4.v の元は [asfdrwe/simpleTD4](https://github.com/asfdrwe/simpleTD4) (MIT ライセンス)。simpleTD4 の README は、
  初代の Sipeed Tang Nano (Tang Nano 9K の前の機種) で動かす手順を書いている
- 20K のボードのクロック (4 番)・押しボタン (88 番)・LED (15〜18 番): 8-25 (Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example))
- 9K のボードのクロック (52 番)・押しボタン (4 番)・LED (10・11・13・14 番): Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の `led/src/9K_LED_project.cst`
