---
book: fpga
chapter: 8
id: 8-25
title: ボードを替える — 20K の点滅を 9K に移す。同じ Verilog で、機種と制約ファイルとボタンの向きだけ替える
tier: 100
source: 自作
board: BB
device: FPGA
---

# 8-25 ボードを替える — 20K の点滅を 9K に移す。同じ Verilog で、機種と制約ファイルとボタンの向きだけ替える

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで点滅とリセットを確かめ、
> 9K と 20K の両方で合成・配置配線・ビットストリーム作りまで手元の PC で通した。書き込みと LED の点滅は確かめていない。
> 「見るべき値」は計算値と道具の見積りで、測った値ではない。

この本の図と手順は Tang Nano 20K で書いてある (8-2)。下の機種の **Tang Nano 9K** は、LUT が 20K の 0.42 倍で、パッケージの中に SDRAM の代わりに PSRAM を持ち、値段は 6 割ほど (8-2)。
20K で動かした回路を 9K に移すとき、**回路の中身 (`blink.v`) は 1 行も変えない。** 替えるのは次の 3 つだけである。

1. **機種の名前** — 合成・配置配線・ビットストリーム作り・書き込みの 4 手に渡す名前
2. **制約ファイル** — クロック・ボタン・LED のピンの番号
3. **ボタンの向き** — 9K のボタンは押すと 0 (20K は押すと 1)。最上位の `top.v` で合わせる

題材は 8-4 の LED の点滅。8-4 を 20K で通してから読む。逆に 9K で書いた回路を 20K へ移すときも、同じ 3 つを逆に替える。
各題の畳んだ「Tang Nano 9K で組むとき」は、どれもこの 3 つを替えた物である。

Analog Discovery 3・Logic の図は入れない (`top` はヘッダへ何も出さず、ボードの LED だけで見る。点滅の周期の測り方は 8-4 と同じ)。
実体配線図は、9K をブレッドボードに挿して電池でも動かせる形を描く (図2)。

## 20K と 9K の違い

| 項目 | Tang Nano 20K | Tang Nano 9K |
| --- | --- | --- |
| FPGA | GW2AR-LV18QN88C8/I7 | GW1NR-LV9QN88PC6/I5 |
| LUT4・フリップフロップ | 20,736・15,552 | 8,640・6,480 |
| ブロック RAM | 828 kbit (46 個) | 468 kbit (26 個) |
| パッケージの中のメモリ | SDRAM 64 Mbit | PSRAM 64 Mbit |
| クロック (27 MHz) | 4 番ピン | **52 番ピン** |
| ボードの LED (6 個、0 で点く) | 15・16・17・18・19・20 番 | **10・11・13・14・15・16 番** |
| 押しボタン | 88 番 (S1)・87 番 (S2)。押すと 1 | **4 番 (S1)・3 番 (S2)。押すと 0** |
| USB シリアル (FPGA → PC・PC → FPGA) | 69 番・70 番 | 17 番・18 番 |
| ヘッダのピンの電圧 | 全部 3.3 V (ピン配置図の BANK0・1・3・5・6) | 3.3 V。**ただし BANK3 (IO79〜IO86 など) は 1.8 V** |
| 書き込みの石 | BL616 | BL702 |

- **同じ番号が別の役になる。** 4 番ピンは 20K ではクロック、9K ではボタン。15 番・16 番は両方とも LED だが、何個目かが違う。20K の制約ファイルをそのまま使うと、配置配線は通っても動かない
- 9K のボタンは押すと 0 (8-4 の 9K の小節と同じ受け方)。20K のボタンの向きは、Sipeed の例が `PULL_MODE=DOWN` で受けて `~I_rst` をリセット (0 で効く) に使っていることから読んだ。Sipeed の文書に「押すと 1」と書いた文は見つけていない
- **9K の S1・S2 は、古い版のボードでは印字が逆かもしれない。** Sipeed の回路図の改版の記録に「2022/10/23 S1 と S2 のシルク印刷を直した」とある。S1 を押しても効かなければ、S2 を押してみる
- 9K のヘッダの右の列 (`IO79`〜`IO86`) は 1.8 V。20K で 3.3 V の回路につないでいたピンを、この 8 本へ移さない (0-3)
- どちらのボードも、ピンに 5 V は入れない (0-3)
- 9K から 20K へ移すときに空いたピンを選ぶなら、20K の 7 本を外す。IO75 (並び 03) は BL616 の起動の切り替え (BOOT)、IO86 (並び 28)・IO76 (並び 38) も BL616 につながる。IO85 (並び 04)・IO80 (並び 37) は TF カード、IO52 (並び 21)・IO53 (並び 22) は HDMI の EDID の線 (ボードの上でプルアップ) にもつながる (8-2)。IO26 (並び 11) はボードの上で 5.1 kΩ を通して GND につながるので、プルアップの入力には選ばない (8-2)

## Verilog

`blink.v` は 2-7 のものをそのまま使う (ここには写さない)。20K の最上位の `top.v` は、ボタンをそのまま `rst` に入れていた。

```verilog
// Tang Nano 20K に載せる最上位 (移す前)。2-7 の blink をそのまま入れる
module top (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  rst,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    output led_n       // 15 番ピン。ボードの LED (0 で点く)
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(rst), .led(led));

    assign led_n = ~led;
endmodule
```

9K の `top.v` は、ボタンの入力を `rst_n` (押すと 0) にして、反転 (`~rst_n`) してから `blink` の `rst` へ入れる。`blink` の呼び方はそのまま。

```verilog
// Tang Nano 9K に載せる最上位。2-7 の blink をそのまま入れる。20K の top.v と違うのはボタンの向きとピンの番号だけ
module top (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン S1 (押すと 0)
    output led_n       // 10 番ピン。ボードの LED (0 で点く)
);
    wire led;

    blink #(.CLK_HZ(27_000_000), .BLINK_HZ(1)) u (.clk(clk), .rst(~rst_n), .led(led));

    assign led_n = ~led;
endmodule
```

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/25-port-to-9k.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 9K の top。ボタンは押すと 0 なので、NOT を通してから rst へ入れる

rectangle "52 番ピン\n27 MHz の発振器" as CLK
rectangle "4 番ピン\n押しボタン S1 (押すと 0)" as BTN
rectangle "NOT" as INV #E6F4EA
rectangle "blink\nCLK_HZ = 27 000 000\nBLINK_HZ = 1" as B #FFF8E1
rectangle "10 番ピン\nボードの LED (0 で点く)" as LED

CLK --> B : clk
BTN --> INV : rst_n
INV --> B : rst
B --> LED : led を反転 (led_n)
@enduml
```

</details>

制約ファイル。左が 20K (移す前)、右が 9K。

```text
# 20K の top.cst (移す前)
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

```text
# 9K の top.cst
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "led_n" 10;
IO_PORT "led_n" PULL_MODE=UP DRIVE=8;
```

- 9K のボタンは `PULL_MODE=UP` にする。押していない間、ピンを FPGA の中の抵抗で 1 に引いておく。20K の `PULL_MODE=DOWN` のままだと、押していなくても 0 = リセットのままになる
- 9K の `rst_n` と `led_n` の行は、8-4 の 9K の小節と同じ書き方 (`IO_TYPE` を書かない)
- lint (`verilator --lint-only -Wall -Wno-DECLFILENAME top.v blink.v`) は 9K・20K とも警告 0 件

## 4 手の打ち方

8-4 の 4 手と並べる。替わるのは機種の名前だけで、手順の数も道具も同じ。

| 手順 | 20K (8-4) | 9K |
| --- | --- | --- |
| 1. 合成 | `synth_gowin -family gw2a -top top` | `synth_gowin -top top` |
| 2. 配置配線 | `--device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C` | `--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C` |
| 3. ビットストリーム | `gowin_pack -d GW2A-18C` | `gowin_pack -d GW1N-9C` |
| 4. 書き込み | `openFPGALoader -b tangnano20k` | `openFPGALoader -b tangnano9k` |

```bash
# WSL2 の bash
yosys -p "read_verilog top.v blink.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

- `synth_gowin` は `-family` を書かないと 9K の系列 (GW1N) の部品の表で合成する。20K のときに書いた `-family gw2a` を外す
- 書き込み (4 行目) は**未実行**。`openFPGALoader --list-boards` に `tangnano9k` があることは確かめた (v1.1.1)

配置配線の出力 (nextpnr-himbaechel 0.11.1-179、合成は Yosys 0.70+16)。

```text
Info:                   IOB:       3/     71     4%
Info:                  LUT4:      41/   8640     0%
Info:                   ALU:      26/   6480     0%
Info:                   DFF:      25/   6480     0%
Info:                 BSRAM:       0/     26     0%
Info: Max frequency for clock 'u.clk': 147.41 MHz (PASS at 27.00 MHz)
```

## 実体配線図

9K のヘッダの列の間は 9 ピッチなので、b 行と i 行に挿す (8-3 の図4)。ボードが 24 列ぶんと長いので full (63 列) のブレッドボードを使い、10 列から挿して、左の 1〜9 列に電池とダイオードを置く。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/25-port-to-9k.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 Tang Nano 9K を b 行と i 行に挿し、電池でも動かせる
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
  - -t32 -- a32 black
```

</details>

- 電池の配線は 8-3 の図4 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` から入れて動くかは未確認)。
  `5V` は並び 31 (27 列)、`GND` は並び 26 (32 列) で、20K と場所が違う
- レールが中央で切れているブレッドボードでは、上の − レールの切れ目を線でまたぐ
- この題はボードの LED だけで見るので、ヘッダの信号のピンには何もつながない。書き込みには USB-C のケーブルが要る

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | FPGA ボード。USB-C から書き込み。給電は USB-C か電池 |
| — | ブレッドボード (full、63 列) | 1 | |
| — | ジャンパ線 | 3 本 | 電池の + の 2 本と GND の 1 本 |
| — | USB-C のケーブル (データの通る物) | 1 | PC とボード |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |

## 見るべき値

計算値と道具の見積り。実機で測っていない。左の列は移す前の 20K の値 (同じ版の道具)。

| 項目 | 20K (移す前) | 9K |
| --- | --- | --- |
| 点滅の周期 | 1.000 s (計算値) | 1.000 s (`blink` も 27 MHz も同じ) |
| ボタン S1 を押している間 | LED は消えたまま (`rst` = 1 で `led` = 0) | 同じ (向きを `top.v` で合わせたので) |
| 合成の部品 (FF・ALU) | DFFR 24・DFFRE 1・ALU 24 | 同じ |
| 使った量 (nextpnr) | LUT4 40・ALU 26・DFF 25・IOB 3 | LUT4 41・ALU 26・DFF 25・IOB 3 |
| 器の大きさ (分母) | LUT4 20,736・DFF 15,552・IOB 66 | LUT4 8,640・DFF 6,480・IOB 71 |
| クロックの最高の周波数 (見積り) | 301.02 MHz | 147.41 MHz |
| `top.fs` の大きさ | 4,618,824 バイト | 2,069,362 バイト |

- **回路は同じなので、FF と ALU の数は同じ。** LUT4 が 1 つ多いのは、9K でボタンを反転する NOT のぶん
- **最高の周波数の見積りは 9K が 20K の半分ほど。** 型番の末尾の速度の等級が違う (20K は C8/I7、9K は C6/I5)。同じ Verilog でも、載せる FPGA で速さは変わる。27 MHz にはどちらも十分に間に合う
- **`.fs` は 0.45 倍。** `.fs` は FPGA の全部の設定を書くので、大きさは回路ではなく器の大きさで決まる (8-4)

書き込んだら、ボードの LED (10 番ピンにつながる 1 個) が 1 秒に 1 回点滅し、S1 を押している間は消える。

## シミュレーションでの確かめ

Icarus Verilog 14.0・Verilator 5.053・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-179・gowin_pack (Apicula 0.37.dev29) で、本文の 2 つの `top.v` と 2-7 の `blink.v` を走らせた (2026-12-15)。
置き場は 9K が `sim/25-port-to-9k.v`・`sim/25-port-to-9k.cst`・`sim/25-port-to-9k-tb.v`、20K が `sim/25-port-to-9k-20k.v`・`sim/25-port-to-9k-20k.cst`・`sim/25-port-to-9k-20k-tb.v`
(27 MHz で 3.2 s 回し、1.7 s から 0.3 s の間ボタンを押す試験)。`blink.v` は `sim/04-blink-flow-blink.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`) | 警告 0 件 | 9K・20K とも 0 件 | 合った |
| 点滅の周期 (9K) | 1.000 s | 0.5 s ごとに `led_n` が反転 (1.000026 s。試験のクロックの半周期を丸めたぶん) | 合った |
| ボタンを押している間 (9K) | LED は消えたまま | 1.7 s で `led_n` = 1 (消える) になり、離した 2.0 s の 0.5 s 後に点く | 合った |
| 合成の部品 (9K) | DFFR 24・DFFRE 1・ALU 24 | 同じ (ほかに LUT1 6・LUT2 1・LUT4 8・MUX2_LUT5 3・IBUF 2・OBUF 1) | 合った |
| nextpnr の使用量 (9K) | LUT4 41・ALU 26・DFF 25・IOB 3・BSRAM 0 | 同じ | 合った |
| 最高の周波数 (9K) | 147.41 MHz (27 MHz で PASS) | 147.41 MHz (配置のたびに動く) | 合った |
| `gowin_pack` (9K) | 2,069,362 バイト | 2,069,362 バイト | 合った |
| 20K の使用量・周波数・`.fs` | LUT4 40・IOB 3・301.02 MHz・4,618,824 バイト | 同じ | 合った |

確かめていない事: 書き込み、LED の点滅、ボタンの向き (実機が要る)。実機でボタンの向きが逆なら、`top.v` の NOT を外す (20K なら足す)。

## 出典

自作。`blink` は 2-7 の原本。

- 20K の仕様 (FPGA の型番・LUT と FF の数・ブロック RAM・SDRAM・BL616・LED は 0 で点く): Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 9K の仕様 (FPGA の型番・LUT と FF の数・PSRAM・BL702・1.8 V のバンク): Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- ピンの番号と制約の書き方: Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の
  `led/blink_leds/src/blink_leds.cst` (クロック・LED)、`hdmi/src/hdmi.cst` と `hdmi/src/video_top.v` (ボタン、`PULL_MODE=DOWN`、`~I_rst`)、`uart/src/top.cst` (USB シリアル)。9K のピンの番号は 8-4 の 9K の小節と 8-2 の表
- 9K のボタンのつながり (S1 = 4 番・S2 = 3 番) と、印字を直した記録: [Sipeed の Tang Nano 9K の回路図 (3674)](https://dl.sipeed.com/fileList/TANG/Nano%209K/2_Schematic/Tang_nano_9K_3674_schematics.pdf) の 1・2 ページ。線の名前 (`PIN3_IOT2A_BUTTON_S1_1V8` など) は古い名前のままで、S1・S2 が逆に見える。いまの版の実機で同じつながりを見た報告: [nanopynq の issue #59](https://github.com/fabricgate/nanopynq/issues/59)
- ヘッダのバンクの電圧: 上の 2 つのページのピン配置図の凡例
- 20K のヘッダの IO75 (並び 03) が BL616 の GPIO_2 (`BL616_BOOT`)、IO86 (並び 28) と IO76 (並び 38) も BL616 につながること、IO85 (並び 04)・IO80 (並び 37) が TF カード、IO52 (並び 21)・IO53 (並び 22) が HDMI の EDID の線につながること: [Sipeed の Tang Nano 20K の回路図 (v3921)](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic)
- 打ち方 (`-family gw2a`・`--device`・`--vopt family=…`・`gowin_pack -d …`): [Apicula](https://github.com/YosysHQ/apicula) の `examples/Makefile`
- 書き込みのボードの名前 (`tangnano9k`・`tangnano20k`): [openFPGALoader](https://github.com/trabucayre/openFPGALoader) の `doc/boards.yml`
