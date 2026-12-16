---
book: fpga
chapter: 8
id: 8-4
title: LED の点滅 — 合成・配置配線・書き込みの一巡り
tier: 50
source: 自作
board: BB
device: FPGA
---

# 8-4 LED の点滅 — 合成・配置配線・書き込みの一巡り

> [!WARNING]
> **この題は実機で組んでいない。** 合成・配置配線・ビットストリーム作りの 3 手は手元の PC で通したが、
> 書き込み (`openFPGALoader`) と、LED の点滅・AD3 での測定は実行していない。
> 「見るべき値」は計算値と道具の見積りで、測った値ではない。

2-7 で書いた `blink` を、Verilog を 1 行も変えずに Tang Nano 20K に載せる。
変えるのは `CLK_HZ` に渡す値だけで、ボードの発振器の 27 MHz を渡す。
2-7 の WEB の題では Verilator で数えるだけだったが、ここでは実物の LED が 1 Hz で点滅する。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

FPGA に載せるまでには 4 つの手順がある。

| 手順 | 道具 | 入るもの | 出るもの |
| --- | --- | --- | --- |
| 1. 合成 | yosys (`synth_gowin`) | Verilog | LUT と FF のネットリスト (`top.json`) |
| 2. 配置配線 | nextpnr-himbaechel | ネットリストと制約ファイル (`top.cst`) | 置き場所と配線を決めたネットリスト (`pnr.json`) |
| 3. ビットストリームを作る | gowin_pack (Apicula) | `pnr.json` | 書き込む設定 (`top.fs`) |
| 4. 書き込む | openFPGALoader | `top.fs` | 動いている FPGA |

題名の「合成・配置配線・書き込み」の 3 手は、このうち 1・2・4 に当たる。3 は配置配線の結果をファイルの形に直すだけの手順。
道具は 8-3 で入れた OSS CAD Suite。

## 論理図

`blink` の中身は 2-7 の図1 と同じ (カウンタが `HALF` 回数えるたびに `led` を反転する)。
ここでは、それをボードのピンにつなぐ最上位 (`top`) の図を描く。

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/04-blink-flow.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 top は blink を 1 つ入れ、led を LED (0 で点く) と IO73 の両方へ出す

rectangle "4 番ピン\n27 MHz の発振器" as CLK
rectangle "88 番ピン\n押しボタン S1 (押すと 1)" as BTN
rectangle "blink\nCLK_HZ = 27 000 000\nBLINK_HZ = 1" as B #FFF8E1
rectangle "15 番ピン\nボードの LED (0 で点く)" as LED
rectangle "73 番ピン (IO73)\nブレッドボード → AD3" as OUT

CLK --> B : clk
BTN --> B : rst
B --> LED : led を反転 (led_n)
B --> OUT : led
@enduml
```

</details>

- ボードの押しボタン S1 は押すと 1 になる (8-2)。`blink` の `rst` (1 でリセット) と向きが同じなので、そのまま入れる
- ボードの LED は 0 で点く (Sipeed の Tang Nano 20K のページ)。そこで LED へは `led` を反転して出す
- 同じ `led` を反転せずに IO73 にも出し、ブレッドボードから AD3 で測る

## Verilog

`blink.v` は 2-7 のものをそのまま使う (ここには写さない)。最上位の `top.v` だけを新しく書く。

```verilog
// Tang Nano 20K に載せる最上位。2-7 の blink をそのまま入れる
module top (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output led_n,      // 15 番ピン。ボードの LED (0 で点く)
    output blink_out   // 73 番ピン (ヘッダの並び 01)。ブレッドボードへ出して AD3 で測る
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(rst), .led(led));

    assign led_n     = ~led;
    assign blink_out = led;
endmodule
```

ピンの割り当ては制約ファイル `top.cst` に書く。書き方は 8-5 で読む。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "blink_out" 73;
IO_PORT "blink_out" IO_TYPE=LVCMOS33 DRIVE=8;
```

4 番 (クロック)・15 番 (LED) は Sipeed の例 (TangNano-20K-example の `led/blink_leds/src/blink_leds.cst`)、
88 番 (ボタン) と `PULL_MODE=DOWN` は同じ例の `hdmi/src/hdmi.cst` と同じ番号と書き方にした (8-25)。
ボタンは押していない間、FPGA の中の抵抗で 0 に引いておく。`PULL_MODE=UP` にすると、押していなくても 1 = リセットのままになる。

```bash
# WSL2 の bash
verilator --lint-only -Wall top.v blink.v
```

lint は警告 0 件。

## 1. 合成

```bash
# WSL2 の bash
yosys -p "read_verilog top.v blink.v; synth_gowin -family gw2a -top top -json top.json; stat"
```

`-family gw2a` は、合成が使う部品の表を 20K の FPGA の系列 (GW2A) の物にする指定。書かないと 9K の系列 (GW1N) の表で合成する (8-25)。

`stat` の表 (OSS CAD Suite の yosys 0.70+16) から、回路の部品を抜き出す。

| 部品 | 数 | 何か |
| --- | --- | --- |
| DFFR・DFFRE | 24 + 1 | フリップフロップ。24 ビットのカウンタ `cnt` と `led` |
| ALU | 24 | 桁上げの専用の回路。`cnt + 1` の 24 ビット |
| LUT1・LUT4 | 7 + 8 | `cnt == LAST` の比べなどの組み合わせ回路 |
| MUX2_LUT5・MUX2_LUT6 | 4 + 1 | 4 入力より多い関数を LUT を組み合わせて作る切り替え (8-1) |
| IBUF・OBUF | 2 + 2 | 入出力のピンのバッファ |

Ubuntu の yosys 0.33 (`/usr/bin/yosys`) は `-family gw2a` を受け付けなかった (`Unknown option`)。20K の合成には新しい版が要る。
**合成の結果は道具の版で変わる。** 9K の系列で合成すると、同じ 0.70+16 でも LUT1 は 8 になり、0.33 では LUT1 12・MUX2_LUT7 1 などとさらに違う (題の終わりの 9K の小節)。数を書くときは版を添える。

## 2. 配置配線

```bash
# WSL2 の bash
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
```

- `--device` は Tang Nano 20K の FPGA の型番。`--vopt family=GW2A-18C` は、系列を別に渡すもの (Apicula の `examples/Makefile` の Tang Nano 20K の打ち方)
- `--freq 27` は、クロックが 27 MHz で間に合うかを確かめさせる指定。書かないと 12 MHz で確かめる

出力の最後の方に、使った量と、クロックの最高の周波数の見積りが出る。手元の結果 (nextpnr 0.11.1-63、合成は yosys 0.70+16) を抜き出す。

```text
Info:                   IOB:       4/    384     1%
Info:                  LUT4:      41/  20736     0%
Info:                   ALU:      26/  15552     0%
Info:                   DFF:      25/  15552     0%
Info: Max frequency for clock 'u.clk': 295.07 MHz (PASS at 27.00 MHz)
```

- `PASS at 27.00 MHz` は、27 MHz なら信号が 1 クロックの間に間に合う、という意味。配線を引いたあとの見積りで、最高 295 MHz ほど
- LUT4 の 41 は合成の表 (LUT1 + LUT4 = 15) より多い。nextpnr は合成と別の数え方をしている。どれが何に使われたかは 8-8 で読む
- 配置配線は毎回同じ結果になるとは限らない。最高の周波数の見積りは打ち直すと変わることがある

## 3. ビットストリームを作る

```bash
# WSL2 の bash
gowin_pack -d GW2A-18C -o top.fs pnr.json
```

`top.fs` ができる。手元では 4,618,782 バイトの文字のファイルだった (`0` と `1` の並び)。
8-1 の 3 つの設定 (LUT の表・FF の使い方・配線のスイッチ) が、この中に全部入っている。
`.fs` は FPGA の全部の設定を書くので、大きさは回路ではなく FPGA の大きさで決まる (9K では 2,069,320 バイト。8-25)。

## 4. 書き込む

```bash
# WSL2 の bash
openFPGALoader -b tangnano20k top.fs
```

**未実行。** この打ち方は FPGA の中の SRAM に書く。すぐ書けるが、電源を切ると消える。
電源を切っても残すには、フラッシュに書く。Tang Nano 20K のフラッシュへの書き方 (`-f` か `--external-flash` か) は**未確認**で、調べた結果は 06-fpga/08-fpga-board/12-sram-vs-flash.md (8-12) にある。
試すうちは SRAM に書き、残す回路が決まってからフラッシュに書く。

書き込んだら、ボードの LED が 1 秒に 1 回点滅する。88 番ピンの押しボタン S1 を押している間は止まる (リセット中は `led` が 0 なので、LED は消えたまま)。

## 回路図

接続は 8-3 と同じ。この題では IO73 だけを測り、IO74 は 8-5 で使う。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/04-blink-flow-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 IO73 の点滅を AD3 の DIO0 で読む。接続は 8-3 と同じ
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
  - AD.DIO1 -- U1.IO74
  - AD.GND -| 5.5,5
  - U1.GND39 -| 10.5,5
```

</details>

ボードの LED (15 番ピン) とクロック (4 番)・押しボタン (88 番) は、ボードの上で FPGA につながっていて、ヘッダには出ていない。

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み (書き込んだあとは電池でも動かせる) |
| — | ブレッドボード (half、30 列) | 1 | |
| — | ジャンパ線 | 8 本 | GND の 3 本、DIO の 2 本、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |
| AD | Analog Discovery 3 | 1 | Logic で IO73 を測る |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/04-blink-flow-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 配線は 8-3 のまま。IO73 (i10) を DIO0 へ。電池でも動かせる
board: half
parts:
  U1: tang-nano-20k @ b10 blink=0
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
  - AD.DIO1 -- i11 yellow
```

</details>

- ボードの LED のうち、点線の光の筋が付いた 0 番が点滅する LED (`led_n`、15 番ピン)。暗い 1〜5 番はこの題では使わない
- 置き方と線の色は 8-3 と同じ。IO73 は並び 01 で、下の列の 10 列 (i10)
- 電池の配線は 8-3 の「電池で動かす」と同じ。D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。書き込みには USB-C が要るので、電池は書き込んだあとに PC から離して点滅させるときに使う。`5V` のピンから入れて動くかは確かめていない
- 流れる電流は AD3 の DIO の入力へ向かうごく小さなもの。信号は 1 Hz で、ブレッドボードの範囲 (3 MHz 以下) に収まる

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・top.v と制約ファイル・打ち方と結果 (図5・図6)</summary>

9K の置き方と電池の配線は 8-3 の図4 と同じ。`blink_out` は 20K の IO73 と同じ IO38 (並び 01、j10) に出す。点滅するのは 0 番の LED (10 番ピン)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/04-blink-flow-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図5 Tang Nano 9K で組むとき。IO38 の点滅を AD3 の DIO0 で読む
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
  - AD.DIO1 -| 5.5,3.48
  - U1.IO37 |- 5.5,3.48
  - AD.GND -| 3.5,4.8
  - U1.GND -| 10.5,9
```

</details>

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/04-blink-flow-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図6 Tang Nano 9K で組むとき。IO38 (j10) を DIO0 へ
board: full
parts:
  U1: tang-nano-9k @ b10 blink=0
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
  - AD.GND -- -b14 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
```

</details>

20K から替えるピン。ボードの上の物の番号は 8-25 の表のもの。

| 信号 | 20K | 9K | 替わる所 |
| --- | --- | --- | --- |
| `clk` (27 MHz) | 4 番 | 52 番 | ボードの上 |
| ボタン | 88 番 (S1、押すと 1)。入出力の名前は `rst` | 4 番 (S1、**押すと 0**)。名前は `rst_n` | ボードの上。`top.v` も替える |
| `led_n` | 15 番 | 10 番 | ボードの上 |
| `blink_out` | 73 番 (ヘッダの並び 01、i10) | 38 番 (ヘッダの並び 01、j10) | ヘッダ |

9K のボタンは押すと 0 になるので、`top.v` は NOT を通して `blink` の `rst` に合わせる。ほかの行は同じ。

```verilog
// Tang Nano 9K に載せる最上位。2-7 の blink をそのまま入れる
module top (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン (押すと 0)
    output led_n,      // 10 番ピン。ボードの LED (0 で点く)
    output blink_out   // 38 番ピン。ブレッドボードへ出して AD3 で測る
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(~rst_n), .led(led));

    assign led_n     = ~led;
    assign blink_out = led;
endmodule
```

制約ファイル。52 番 (クロック)・4 番 (ボタン)・10 番 (LED) は、Sipeed の例 (TangNano-9K-example の `led/src/9K_LED_project.cst`) と同じ番号と書き方にした。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "led_n" 10;
IO_PORT "led_n" PULL_MODE=UP DRIVE=8;
IO_LOC "blink_out" 38;
IO_PORT "blink_out" IO_TYPE=LVCMOS33 DRIVE=8;
```

4 手の打ち方は機種の名前が替わる (8-25)。

```bash
# WSL2 の bash
yosys -p "read_verilog top.v blink.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

- `--vopt family=GW1N-9C` は、型番の末尾の C が型番に入っていない品のために、系列を別に渡すもの (Apicula の README の Tang Nano 9K の打ち方)
- 合成の部品 (yosys 0.33): DFFR 24・DFFRE 1・ALU 24・LUT1 12・LUT4 8・MUX2_LUT5 6・MUX2_LUT6 3・MUX2_LUT7 1・IBUF 2・OBUF 2。
  yosys 0.70+16 では LUT1 8・MUX2_LUT5 4・MUX2_LUT6 1 で、MUX2_LUT7 は無い (FF と ALU の数は同じ)
- 配置配線 (nextpnr 0.11.1-54、合成は 0.33): IOB 4/276・LUT4 46/8640・ALU 26/6480・DFF 25/6480、最高の周波数 150.31 MHz (27 MHz で PASS)
- `top.fs` は 2,069,320 バイト。`numpy` が無いと遅くなる、という警告が出るが、結果は変わらない
- 書き込み (`-b tangnano9k`) は**未実行**。Tang Nano 9K で `-f` がそのまま使えるかも**未確認** (8-12)
- 9K の右の列の `IO79`〜`IO86` (BANK3) は 1.8 V なので、測る線には使わない (0-3)。IO38・IO37 は 3.3 V

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 250 ms/div (窓 2.5 s)。トリガの前を 250 ms 見せる |
| 標本化 | 1 kS/s。見る一番速い変化 (0.5 s ごとの反転) よりずっと速い |
| トリガ | DIO0 の立ち上がり |

## Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/04-blink-flow.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図4 IO73 は 1 s の周期で 0.5 s ずつ H と L をくり返す
device: ad3
time: 250ms/div
start: -250ms
sample: 1kHz
signals:
  blink_out: dio0 clock 1Hz
cursors: [250ms, 1250ms]
trigger: blink_out rising at 0s
```

</details>

カーソルは H の真ん中 (立ち上がりから 250 ms 後) に 2 本、1 周期あけて置いた。ΔX (Δ はデルタ) が 1 周期、1/ΔX が点滅の周波数になる。

## 見るべき値

計算値と道具の見積り。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 点滅の周期 (ΔX) | 1.000 s (計算値) | `HALF` = 13 500 000 クロック × 2 ÷ 27 MHz (2-7) |
| 点滅の周波数 (1/ΔX) | 1.000 Hz (計算値) | 同上 |
| H の幅 | 0.500 s (計算値) | 同上 |
| クロックの最高の周波数 | 295.07 MHz (nextpnr の見積り) | 配置配線の出力 |
| 使った量 | LUT4 41・ALU 26・DFF 25・IOB 4 (nextpnr の数え方) | 配置配線の出力 |
| `top.fs` の大きさ | 4,618,782 バイト | gowin_pack の出力 |

周期は Logic で 1 回測って ΔX を書き加える。1.000 s から外れる分は、ボードの 27 MHz の発振器のずれ (ppm) である。
1 秒の周期を 1 kS/s で測ると 1 ms 刻みでしか読めないので、ずれを ppm で見るには 5-12・12-4 の長い測り方が要る。

## シミュレーションでの確かめ (対象外を含む)

Icarus Verilog 14.0 (devel)・Verilator 5.042・Verilator 5.053・Yosys 0.33・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack で、本文の `top.v` と 2-7 の `blink.v` を走らせ直した。
20K の置き場は `sim/04-blink-flow-20k.v` `sim/04-blink-flow-20k.cst` `sim/04-blink-flow-20k-tb.v` (27 MHz で 2.3 s 回して `blink_out` の変わり目を書く試験)。
9K の置き場は `sim/04-blink-flow.v` `sim/04-blink-flow.cst` `sim/04-blink-flow-tb.v`。`blink.v` はどちらも `sim/04-blink-flow-blink.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`、20K の `top.v` と `blink.v`、Verilator 5.053) | 警告 0 件 | 0 件 | 合った |
| 点滅の周期 (20K) | 1.000 s、H の幅 0.500 s | 0.5 s ごとに反転 (1.000026 s。試験のクロックの半周期を 18.5185 ns と丸めたぶん) | 合った |
| `led_n` (20K) | `blink_out` の反転 | 反転している | 合った |
| 合成の部品 (20K、0.70+16) | DFFR 24・DFFRE 1・ALU 24・LUT1 7・LUT4 8・MUX2_LUT5 4・MUX2_LUT6 1・IBUF 2・OBUF 2 | 同じ | 合った |
| 合成 (20K、0.33) | `-family gw2a` を受け付けない | `Command syntax error: Unknown option` | 合った |
| nextpnr の使用量 (20K) | LUT4 41・ALU 26・DFF 25・IOB 4 | 同じ。`blink_out` は `X39Y0/IOBA` | 合った |
| 最高の周波数 (20K) | 295.07 MHz (27 MHz で PASS) | 295.07 MHz | 合った |
| `top.fs` の大きさ (20K) | 4,618,782 バイト | 4,618,782 バイト | 合った |
| lint (`-Wall`、9K の `top.v`、Verilator 5.042) | 警告 0 件 | 0 件 | 合った |
| 点滅の周期 (9K) | 1.000 s | 1.000026 s (同上) | 合った |
| 合成の部品 (9K、0.33) | DFFR 24・DFFRE 1・ALU 24・LUT1 12・LUT4 8・MUX2_LUT5/6/7 が 6・3・1・IBUF 2・OBUF 2 | 同じ | 合った |
| 合成の部品 (9K、0.70+16) | LUT1 8・MUX2_LUT5 4・MUX2_LUT6 1・MUX2_LUT7 なし (FF と ALU は同じ) | 同じ | 合った |
| nextpnr の使用量 (9K、0.33 の `top.json`) | LUT4 46・ALU 26・DFF 25・IOB 4 | 同じ | 合った |
| 最高の周波数 (9K、0.33 の `top.json`) | 150.31 MHz (27 MHz で PASS) | 150.31 MHz | 合った |
| nextpnr の使用量 (9K、0.70+16 の `top.json`) | (記載なし) | LUT4 42・ALU 26・DFF 25・IOB 4、最高の周波数 170.97 MHz | 合った (版の差。配置のシードでも数 MHz 動く) |
| `top.fs` の大きさ (9K) | 2,069,320 バイト | 2,069,320 バイト (どちらの版でも同じ) | 合った |

確かめていない数: 書き込みと AD3 の測定 (実機が要る)。

## 出典

自作。

- 20K の打ち方 (`-family gw2a`・`--device`・`--vopt family=GW2A-18C`・`gowin_pack -d GW2A-18C`): [Apicula](https://github.com/YosysHQ/apicula) の `examples/Makefile`
- 9K の打ち方 (nextpnr の `--device` と `--vopt family`、gowin_pack の `-d GW1N-9C`): 同じ [Apicula](https://github.com/YosysHQ/apicula) の README の Tang Nano 9K の節
- 20K のクロック (4 番)・LED (15 番)・ボタン (88 番、`PULL_MODE=DOWN`) の番号と制約の書き方: Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の `led/blink_leds/src/blink_leds.cst` と `hdmi/src/hdmi.cst`
- 20K の LED が 0 で点くこと: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 9K のクロック (52 番)・ボタン (4 番)・LED (10 番) の番号と制約の書き方: Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の `led/src/9K_LED_project.cst` と `led/src/LED.v`
- openFPGALoader の SRAM とフラッシュの書き分け (`-f`): [openFPGALoader](https://github.com/trabucayre/openFPGALoader) の `--help`
