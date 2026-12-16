---
book: fpga
chapter: 8
id: 8-16
title: FPGA の中にロジックアナライザを入れる
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-16
---

# 8-16 FPGA の中にロジックアナライザを入れる

> [!WARNING]
> **Tang Nano 20K の実機で、中のロジックアナライザの読みだけを確かめた** (2026-12-16、下の「実機での結果」)。
> AD3 での見比べ・電池での動作・Tang Nano 9K の実機・メーカーの道具 (GAO) は確かめていない。
> 図2 と、出どころが Verilator・nextpnr の値は、シミュレーションと合成・配置配線の値である。

AD3 の Logic で見られるのは、**ピンに出した信号**だけである。FPGA の中には、ピンに出していない信号がたくさんある。
カウンタの途中の桁、状態機械の状態、1 クロックだけ立つパルス。これを見るためにピンを足すと、制約ファイルを書き換え、
配線を足し、3 MHz の決まり (8-13) にも縛られる。

そこで、**ロジックアナライザそのものを FPGA の中に入れる**。中の信号を FPGA のクロックで読み、ブロック RAM に貯め、
あとで PC へ送る。この題では、12-6 で作るロジックアナライザ (`la`) を、ピンの代わりに中の信号へつなぐ。見られる側は 8-13 の分周の回路である。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

Analog Discovery 3 は入れない (中の信号はボードの USB で PC へ送るので、AD3 が要らない)。実体配線図は、ボードを挿して電池の配線を足した形だけを描く (図3)。
回路図は描かない。ボードにつなぐのは USB-C のケーブルと電池だけで、ボードの外に部品が無いため。
画面の図は、AD3 ではなく、この中のロジックアナライザが返した値を波形にした物 (図2) にする。

## 2 つのやり方

| やり方 | 道具 | 中身 | PC との道 |
| --- | --- | --- | --- |
| 自分で書く (この題) | 12-6 の `la` (Verilog) と `la.py` | 輪のメモリとトリガと UART の送信 | ボードの USB シリアル (69・70 番ピン) |
| メーカーの道具 | Gowin EDA の **GAO** (Gowin Analyzer Oscilloscope) | 道具が回路を作って足す。信号は画面で選ぶ | JTAG (書き込みと同じ道) |

Gowin の GAO の手引き (SUG114) は、GAO を「FPGA が条件に合わせて信号をメモリに貯め、JTAG で読み出して画面に出す」物と説明している。
仕組みはこの題の物と同じで、違うのは回路を誰が書くかと、PC への道である。GAO は Gowin EDA が要り、
**手元には入っていないので、この題では試していない** (Tang Nano 20K のボードの書き込み器で GAO が動くかも確かめていない。8-18)。
自分で書く物は、開いた道具 (yosys・nextpnr) だけで作れ、中身を全部読める。

## 論理図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/16-internal-la.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 見られる側 (8-13) の信号をピンではなく la の入力へ。la は貯めた値を USB シリアルで PC へ送る

rectangle "4 番ピン\n27 MHz" as CLK
rectangle "8-13 の分周\nclkdiv × 3" as DIV #FFF8E1
rectangle "p3 と tick\n(この題で足す)" as EXTRA #FFF8E1
rectangle "IO73・IO74・IO77\n(8-13 のまま)" as PINS
rectangle "la (12-6)\n2 段で受ける → 輪のメモリ\n(ブロック RAM 2 個)\n→ UART 115 200 bps" as LA #E6F4EA
rectangle "69・70 番ピン\nUSB シリアル → PC\nla.py → VCD" as PC

CLK --> DIV
DIV --> PINS
DIV --> LA : out_3m・out_1m・out_100k\n(ch0〜ch2)
DIV --> EXTRA
EXTRA --> LA : p3 (ch3)・tick (ch4〜ch7)
LA --> PC
@enduml
```

</details>

8 本の入力 (ch0〜ch7) には、次の物をつないだ。

| ch | 信号 | ピンに出ているか |
| --- | --- | --- |
| 0〜2 | `out_3m`・`out_1m`・`out_100k` (8-13 の 3 本) | 出ている (IO73・IO74・IO77) |
| 3 | `p3`: `out_3m` が立ち上がったクロックだけ 1 になるパルス (幅 1 クロック = 37 ns) | 出ていない |
| 4〜7 | `tick`: 1 クロックに 1 つ進む 4 ビットのカウンタ。読んだ値どうしが何クロック離れているかの物差し | 出ていない |

## Verilog

最上位 `top_ila_20k` だけを新しく書いた。`clkdiv` は 8-13、`la` とその中の `capture`・`uart_tx`・`uart_rx` は 12-6 の物を変えずに使う。
全体は `sim/16-internal-la-20k.v`。

```verilog
    // ---- 見られる側の回路 (8-13 のまま)
    clkdiv #(.N(9))   d3m   (.clk(clk), .rst(rst), .out(out_3m));
    clkdiv #(.N(27))  d1m   (.clk(clk), .rst(rst), .out(out_1m));
    clkdiv #(.N(270)) d100k (.clk(clk), .rst(rst), .out(out_100k));

    // ---- ピンに出ていない信号を 2 つ作って見る
    always @(posedge clk)
        if (la_rst) begin
            out_3m_d <= 1'b0;
            tick     <= 4'd0;
        end else begin
            out_3m_d <= out_3m;
            tick     <= tick + 4'd1;
        end
    wire p3 = out_3m & ~out_3m_d;     // out_3m の立ち上がりのあと 1 クロックだけ 1 (幅 37 ns)

    // ---- ロジックアナライザ (12-6 の la をそのまま使う)
    wire [7:0] probe = {tick, p3, out_100k, out_1m, out_3m};   // ch7..ch0
    la u_la (.clk(clk), .rst(la_rst), .din(probe), .rxd(rxd), .txd(txd),
             .waiting(waiting), .sending(sending));
```

- **見られる側の回路は 1 行も変えない。** 入れたロジックアナライザは、見たい信号に線を足しただけである
- `la` の中の `capture` は、入力を 2 段の FF で受ける (9-2)。ピンから来る信号のための作りだが、中の信号でも害は無く、全部の ch が同じ 2 クロックだけ遅れて貯まる
- `la_rst` は 12-6 と同じ、電源を入れた直後の 15 クロック。`tick` と `out_3m_d` もこれで 0 にする
- 20K のボタン (88 番) は押すと 1 なので、入力の `rst` をそのまま `clkdiv` のリセットにつなぐ (8-25)

制約ファイル `sim/16-internal-la-20k.cst` は、8-13 の 5 本と、`rxd` (70 番)・`txd` (69 番)・LED 2 本 (15・16 番)。
20K の USB シリアルは 69・70 番 (8-25)。
`la` の 8 本の入力はピンにつながないので、制約ファイルに書かない。

```bash
# WSL2 の bash
verilator --lint-only -Wall -Wno-DECLFILENAME --top-module top_ila_20k \
    16-internal-la-20k.v clkdiv.v la.v capture.v uart_tx.v uart_rx.v
```

lint は、ファイル名の警告 `DECLFILENAME` を除いて 0 件。

## 動かす (シミュレーション)

テストベンチ `sim/16-internal-la-20k-tb.v` は、12-6 の試験と同じく PC の代わりに設定のバイトを UART で送り、返ってきた `'D'` と 4,096 バイトを調べる。

| 回 | 速さ (`div`) | トリガ | 前に残す数 |
| --- | --- | --- | --- |
| 1 | 27 MS/s (1) | ch2 (`out_100k`) の立ち上がり | 16 |
| 2 | 1 MS/s (27) | 同じ | 16 |

```bash
# WSL2 の bash
verilator --binary --timing --top-module tb_ila_20k 16-internal-la-20k-tb.v 16-internal-la-20k.v \
    clkdiv.v la.v capture.v uart_tx.v uart_rx.v
./obj_dir/Vtb_ila_20k
```

```text
ok 1: 'D' + 4096 bytes
ok 1: ch2 (out_100k) rises at sample[16]
ok 1: out_3m and out_1m rise together with out_100k
ok 1: tick +1 per sample (27 MS/s = every clock)
   out_3m  : rises 455, every 9 samples bad 0
ok 1: out_3m period 9 samples
   out_1m  : rises 152, every 27 samples bad 0
ok 1: out_1m period 27 samples
   out_100k: rises 16, every 270 samples bad 0
ok 1: out_100k period 270 samples
   p3      : 455 pulses, each 1 sample wide right at out_3m rise (bad 0)
ok 1: p3 = 1 sample after each out_3m rise
   sample[14..20] (hex) = 60 70 8f 97 a7 b7 c6
   1 MS/s: out_3m changes 0 times in 4096 samples
ok 2: out_3m looks constant at 1 MS/s
   1 MS/s: out_100k rises 409, every 10 samples bad 0
ok 2: out_100k period 10 samples
PASS
```

- **27 MS/s では、クロック 1 つごとに 1 個読む。** `tick` が 1 個ごとに 1 ずつ増えていた。3 MHz は 9 個に 1 回、1 MHz は 27 個に 1 回立ち上がる
- **ピンに出ていない `p3` も見える。** 幅は 1 個 (37 ns) で、`out_3m` の立ち上がりと同じ所に 455 回。ピンへ出して AD3 で見るなら、
  37 ns のパルスはブレッドボードの 3 MHz の決まりの外である。中で読むなら、決まりに関係なく読める
- `sample[16]` = 0x8F は、`tick` が 8 (上の 4 ビット。取るたびに変わる)、下の 4 ビット 1111 (`p3`・`out_100k`・`out_1m`・`out_3m` が全部 1)。3 本がそろって立ち上がる所 (8-13) がトリガの所である
- **1 MS/s では 3 MHz が止まって見える。** 27 クロックおきに読むと、3 MHz (9 クロックの周期) のちょうど 3 周期ごとに同じ所を読むので、4,096 個の値が全部同じだった。
  読む速さが信号の 2 倍より遅いと、本物と違う形に見える (エイリアシング)。中の信号は**FPGA のクロックそのもので読む**のがいちばん確かである

## 中のロジックアナライザが返す画面

1 回めの値を 12-6 の `la.py` で VCD にして波形ビューア (0-6) で開くと、トリガの前後は次の形になるはずである (シミュレーションの値から描いた)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/16-internal-la.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 FPGA の中で 27 MS/s で読んだ 4 本。p3 はピンに出ていない 37 ns のパルス
device: generic
time: 100ns/div
start: -200ns
sample: 27MHz
signals:
  out_3m:   clock 3MHz duty 44.4%
  out_1m:   clock 1MHz duty 48.1%
  out_100k: clock 100kHz
  p3:       clock 3MHz duty 11.1%
cursors: [18.5ns, 351.9ns]
trigger: out_100k rising at 0s
expect:
  - match: 2 標本より短く
    why: p3 は読む側と同じクロックで作った 1 クロック幅のパルスで、毎回ちょうど 1 標本に入る
```

</details>

- 図の `device: generic` は、AD3 ではなく、この題の中のロジックアナライザの画面という意味である
- カーソルは `p3` の 2 つのパルスの真ん中 (18.5 ns と 351.9 ns)。ΔX は 333.4 ns、1/ΔX は 2.999 MHz で、3 MHz の周期になる
- `out_3m` の H は 4 標本 (148 ns)、`out_1m` の H は 13 標本 (481 ns)。8-13 の表と同じ数である
- 図のお知らせ「2 標本より短い」は、ピンの信号を外から読むときの注意で、同じクロックで作ったパルスを中で読むこの題には当たらない (承知の印 `expect:` を付けた)

## 入れると何を使うか

8-13 の回路だけのときと、`la` を入れたときを、yosys 0.70+16 と nextpnr-himbaechel 0.11.1-63 (`--freq 27`) で比べた。

| 見る所 | 8-13 だけ | `la` を入れた | 増えた分 |
| --- | --- | --- | --- |
| LUT4 (nextpnr) | 74 / 20,736 | 581 / 20,736 | 507 |
| ALU | 42 | 210 | 168 |
| DFF | 21 | 296 | 275 |
| ブロック RAM (BSRAM) | 0 / 46 | 2 / 46 | 2 |
| IOB | 5 | 9 | 4 (rxd・txd・LED 2) |

- 4,096 個 × 8 ビットの輪のメモリは、ブロック RAM 2 個 (yosys の `stat` では `DPB` 2 個) に入った。**中に入れるロジックアナライザの深さは、空いているブロック RAM で決まる**
- 最高の周波数の見積りは 228.41 MHz (27 MHz で PASS)。見られる側の回路と同じクロックで動くので、ロジックアナライザが遅いと回路全体の上限を下げる
- 増えた LUT4 は 507 個で、8-13 の回路の 6 倍を超える。小さな回路に入れると、見る道具のほうが大きい。合わせて Tang Nano 20K の 3 % ほどである
- 合成は OSS CAD Suite の yosys (この題では 0.70+16) で行う。OS の yosys 0.33 は `synth_gowin` に `-family` の指定が無く (`Unknown option`)、20K の合成ができない

## 実体配線図

ボードをブレッドボードに挿し、USB-C のケーブルと電池をつなぐだけである。ブレッドボードには信号の線を足さない。

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電・書き込み・USB シリアル |
| — | ブレッドボード (half、30 列) | 1 | |
| — | ジャンパ線 | 4 本 | GND の 1 本、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/16-internal-la-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 Tang Nano 20K を挿し、USB-C と電池をつなぐ。信号の線は足さない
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
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- 置き方と電池の配線は 8-3 の図2 と同じ (`@ b10`、電池とダイオードは左の 1〜9 列)。D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` のピンから入れて動くかは確かめていない
- **この題は貯めた値を USB シリアルで PC へ送るので、USB-C のケーブルはつないだまま使う。** 電池は、書き込んだあと PC から離して `out_3m` などを出し続けるときだけ役に立つ
- ピンに出している IO73・IO74・IO77 を AD3 で見比べるとき (下の手順 4) は、8-13 の図3 と同じく i10・i11・i14 を DIO0〜DIO2 へ、GND を − レールへつなぐ。ヘッダの IO75 (並び 03) はボードの上で BL616 の起動の切り替え (BOOT) につながるので使わない (8-2)
- `la.py` の `--port` には 20K の USB シリアルの名前を渡す。20K での書き込みと `la.py` のやり取りは実行していない

### Tang Nano 9K で組むとき

<details><summary>9K の実体配線図・ピンの表・最上位と制約・合成の結果 (図4)</summary>

9K (8-2) の置き方と電池の配線は 8-3 の「Tang Nano 9K で組むとき」と同じ (full のブレッドボードに `@ b10`、電池とダイオードは左の 1〜9 列)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/16-internal-la-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 9K で組むとき。USB-C と電池だけをつなぐ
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
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - a32 -- -t32 black
```

</details>

- 部品は 20K と同じで、U1 を Sipeed Tang Nano 9K (GW1NR-9)、ブレッドボードを full (63 列) に替える
- ピンに出している IO38・IO37・IO36 を AD3 で見比べるときは、8-13 の図6 と同じく j10〜j12 を DIO0〜DIO2 へ、GND を − レールへつなぐ

| 信号 | 20K のピン | 9K のピン |
| --- | --- | --- |
| `out_3m`・`out_1m`・`out_100k` | IO73・IO74・IO77 (ヘッダの並び 01・02・05) | IO38・IO37・IO36 (ヘッダの並び 01〜03) |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| リセットの押しボタン | 88 (`rst`。押すと 1) | 4 (`rst_n`。押すと 0) |
| `rxd` (PC → FPGA) | 70 | 18 |
| `txd` (FPGA → PC) | 69 | 17 |
| `led_n[0]`・`led_n[1]` (ボードの LED) | 15・16 | 10・11 |

9K のボタンは押すと 0 なので、最上位 `top_ila` (`sim/16-internal-la-top.v`) はリセットの入力を `rst_n` にし、`wire rst = ~rst_n;` の 1 行を足す。`la` と `clkdiv` は変えない。
試験は `sim/16-internal-la-tb.v` (`tb_ila`) で、出力は 20K と同じだった。

9K の制約ファイルで替わる行は次のとおり (全体は `sim/16-internal-la.cst`)。

```text
IO_LOC "clk" 52;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "out_3m" 38;
IO_LOC "out_1m" 37;
IO_LOC "out_100k" 36;
IO_LOC "rxd" 18;
IO_LOC "txd" 17;
IO_LOC "led_n[0]" 10;
IO_LOC "led_n[1]" 11;
```

9K で使う量 (yosys 0.70+16、nextpnr-himbaechel 0.11.1-63、`--freq 27`):

| 見る所 | 8-13 だけ | `la` を入れた | 増えた分 |
| --- | --- | --- | --- |
| LUT4 (nextpnr) | 75 / 8,640 | 582 / 8,640 | 507 |
| ALU | 42 | 210 | 168 |
| DFF | 21 | 296 | 275 |
| ブロック RAM (BSRAM) | 0 / 26 | 2 / 26 | 2 |
| IOB | 5 | 9 | 4 (rxd・txd・LED 2) |

- 最高の周波数の見積りは 110.50 MHz (27 MHz で PASS)。合わせて Tang Nano 9K の 7 % ほど
- ビットストリームは 3,556,680 バイト。書き込みは `openFPGALoader -b tangnano9k` (未実行)

**yosys 0.33 では入りきらない。** 8-4・8-8 で使った yosys 0.33 で `-json` を付けて 9K 向けに合成すると、輪のメモリがブロック RAM ではなく LUT で作る小さな RAM (`RAM16SDP4`) 512 個になった。
LUT4 が 8,774 / 8,640 (101 %) になり、nextpnr は `Unable to place cell … RAM16SDP4` で止まった。
同じ 0.33 でも `-json` を付けなければ `DP` 2 個に入る。0.33 の `synth_gowin -h` は `-json` を「nextpnr-gowin がまだ対応していない機能を止める」と説明している。
メモリの大きい回路は、OSS CAD Suite の新しい yosys で合成する。12-6 の回路も同じである。

</details>

## 実機で確かめる手順

1. `yosys` (0.70+16)・`nextpnr-himbaechel`・`gowin_pack` で `top_ila_20k.fs` を作り、`openFPGALoader -b tangnano20k` で書き込む (8-4・8-25)
2. `python3 la.py --port <ボードの USB シリアル> --rate 27M --trigger rise:2 --pre 16 -o in.vcd` (12-6)
3. 波形ビューアで `in.vcd` を開き、図2 と同じ並び (`p3` が `out_3m` の立ち上がりに 1 標本) になるかを見る。結果は下の「実機での結果」
4. 同じ時に AD3 の Logic で IO73 (`out_3m`) を読み (8-13 の配線)、中で読んだ 3 MHz と周期がそろうかを比べる。結果は「測って書く」

## 実機での結果

2026-12-16 に、Tang Nano 20K へ手順 1 で書き込み (SRAM)、手順 2 の `la.py` で取った。
さらに `la.py` の `capture` を Python から繰り返し呼び、4,096 個の値を PC で照合した。波形ビューアの画面では見ていない。

| 見る所 | 期待 | 実機 |
| --- | --- | --- |
| `tick` | 1 個ごとに 1 進む | 抜けも重なりも無し |
| `out_3m`・`out_1m`・`out_100k` の周期 | 9・27・270 個 | 同じ |
| `p3` | `out_3m` の立ち上がりと同じ所に 1 個 | 同じ (4,096 個の中に 455 回) |
| トリガの所 | `out_100k` の立ち上がり | 同じ (前に残す数 16・1,024・4,000) |
| 1 MS/s での `out_3m` | 止まって見える | 4,096 個とも同じ値 (0 の回と 1 の回がある) |

- 27 MS/s の照合は 48 回で、48 回とも全部合った
- **わざと壊した回路は見つかった。** `out_3m` の分周を 9 から 10 に変えると、周期が 10 個と読めて不合格になった
- **`tick` の値は取るたびに変わる。** トリガの標本は 0x5F・0x3F・0xDF などになった。`tick` は 16、`out_100k` は 270 クロックで 1 周するので、
  トリガのときの `tick` は決まらない。比べるのは下の 4 ビット (F) と、`tick` が 1 ずつ進むこと
- **受信が 2 回乱れた。** 壊した回路を最初に書き込んだあと、最初の 2 回は `'D'` で始まらない字が届いた。
  そのあと書き込みを 10 回やり直したが、再現しなかった。原因は分かっていない。`'D'` で始まらないと `la.py` は断って止まるので、取り直す

**`F` で止めると標本が 1 個抜ける不具合が、実機で見つかった** (2026-12-16)。27 MS/s で起こらない条件のトリガを待たせ、`F` で止めると、3 回とも 1,024 個め (トリガの所) から後ろがずれていた。
`capture` が `F` を受けたクロックで番地を進めず、標本を 1 個上書きしていた。12-6 の `capture` を直すと、4 回とも 4,096 個が全部合った。
トリガが来て止まるときは、直す前も抜けていない。上の表は直す前の回路で取った。

直したあとの回路で、前に残す数 5 通り (0〜4,095)・速さ 3 通り (27・5.4・1 MS/s)・パターンのトリガ・`F` を続けて試し、期待と違う標本は 0 個だった。

## 見るべき値

シミュレーションと合成・配置配線の値に、実機の読みを添えた。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 27 MS/s での `out_3m`・`out_1m`・`out_100k` の周期 | 9・27・270 個 | Verilator の試験 |
| `p3` の幅と数 | 1 個 (37 ns)・4,096 個の中に 455 回 | 同上 |
| トリガの所の値 | `sample[16]` の下の 4 ビットが F (試験では 0x8F) | 同上 |
| 1 MS/s での `out_3m` | 4,096 個とも同じ値 (止まって見える) | 同上 |
| 増えた量 | LUT4 507・ALU 168・DFF 275・BSRAM 2 | nextpnr (yosys 0.70+16) |
| 最高の周波数の見積り | 228.41 MHz | nextpnr 0.11.1-63 |
| 実機で返る VCD | 周期 9・27・270 個、`p3` は 1 個 | 実機 (上の「実機での結果」) |
| AD3 で読んだ IO73 の周期 | 「測って書く」 | 上の手順 4 |

## シミュレーションでの確かめ

Verilator 5.042・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3) で、`sim/16-internal-la-20k.v` `sim/16-internal-la-20k-tb.v` `sim/16-internal-la-20k.cst` と、
8-13 の `sim/13-divide-for-breadboard-clkdiv.v`、12-6 の `sim/06-la.v` `sim/06-la-capture.v` `sim/06-la-uart-tx.v` `sim/06-la-uart-rx.v` を走らせ直した。
9K の `sim/16-internal-la-top.v` `sim/16-internal-la-tb.v` `sim/16-internal-la.cst` も回した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`top_ila_20k`) | 0 件 | 0 件 | 合った |
| 試験 (`tb_ila_20k`) | 上の出力 | 同じ (`PASS`) | 合った |
| 合成 (0.70+16、20K) | `DPB` 2・ALU 171 | 同じ (LUT 371・FF 296) | 合った |
| 配置配線 (20K) | LUT4 581・ALU 210・DFF 296・BSRAM 2 / 46・IOB 9・228.41 MHz | 同じ | 合った |
| 8-13 だけ (20K) | LUT4 74・ALU 42・DFF 21 | 同じ | 合った |
| 0.33 で 20K を合成 | `-family` が無く通らない | `Unknown option` | 合った |
| 20K のビットストリーム | `gowin_pack` が通る | 通った (7,261,470 バイト) | 合った |
| 9K の試験 (`tb_ila`) | 20K と同じ出力 | 同じ (`PASS`) | 合った |
| 9K の配置配線 (0.70+16 の `json`) | LUT4 582・ALU 210・DFF 296・BSRAM 2 / 26・IOB 9・110.50 MHz | 同じ | 合った |
| 9K の 8-13 だけ | LUT4 75・ALU 42・DFF 21 | 同じ | 合った |
| 9K の 0.33 (`-json` あり) | `RAM16SDP4` 512・LUT4 101 %・配置配線が止まる | 同じ | 合った |
| 9K の 0.33 (`-json` なし) | `DP` 2 | 同じ | 合った |
| 9K のビットストリーム | `gowin_pack` が通る | 通った (3,556,680 バイト) | 合った |

20K の配置配線は、`out_100k` を 75 番から 77 番へ移したあと回し直した (8-13 と同じ)。最高の周波数の見積りは 257.93 MHz から 279.80 MHz に変わり (置き場所が変わるため)、使った量とビットストリームの大きさは変わらなかった。
2026-12-16 に 12-6 の `capture` を直して (`F` で止めると標本が 1 個抜けた) 回し直した。LUT4 は 20K で 573 から 581、9K で 574 から 582 に増え、
最高の周波数の見積りは 20K で 279.80 MHz から 228.41 MHz、9K で 146.65 MHz から 110.50 MHz に変わった。

図2 は試験の数 (周期 9・27・270 個、`p3` の幅 1 個) から描いた。`la.py` で VCD にする所は 12-6 の試験 (`test_la.py`) と、この題の実機で確かめた。

## 出典

自作。

- 見られる側の回路: 8-13。ロジックアナライザ (`la`・`capture`・`uart_tx`・`uart_rx`・`la.py`): 12-6
- GAO: Gowin の [Gowin Analyzer Oscilloscope User Guide (SUG114)](https://cdn.gowinsemi.com.cn/SUG114E.pdf) の Introduction
- 合成・配置配線: [Yosys](https://github.com/YosysHQ/yosys)・[nextpnr](https://github.com/YosysHQ/nextpnr)・[Apicula](https://github.com/YosysHQ/apicula)
- 69・70 番ピンが 20K のボードの USB シリアル: 8-25 (Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の `uart/src/top.cst`)
- 17・18 番ピンが 9K のボードの USB シリアル: Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の制約ファイル (12-6 と同じ)
