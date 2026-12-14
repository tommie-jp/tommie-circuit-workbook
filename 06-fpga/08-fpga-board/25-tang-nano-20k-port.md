---
book: fpga
chapter: 8
id: 8-25
title: Tang Nano 20K に移す — 同じ Verilog で、機種と制約ファイルとボタンの向きだけ替える
tier: 100
source: 自作
board: BB
device: FPGA
---

# 8-25 Tang Nano 20K に移す — 同じ Verilog で、機種と制約ファイルとボタンの向きだけ替える

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで点滅とリセットを確かめ、
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。書き込みと LED の点滅は確かめていない。
> 「見るべき値」は計算値と道具の見積りで、測った値ではない。

この本の図と手順は Tang Nano 9K で書いてある。上の機種の **Tang Nano 20K** は、LUT が 2.4 倍あり、パッケージの中に SDRAM を持つ (8-2)。
9K で動かした回路を 20K に移すとき、**回路の中身 (`blink.v`) は 1 行も変えない。** 替えるのは次の 3 つだけである。

1. **機種の名前** — 合成・配置配線・ビットストリーム作り・書き込みの 4 手に渡す名前
2. **制約ファイル** — クロック・ボタン・LED のピンの番号
3. **ボタンの向き** — 20K のボタンは押すと 1 (9K は押すと 0)。最上位の `top.v` で合わせる

題材は 8-4 の LED の点滅。8-4 を 9K で通してから読む。

Analog Discovery 3・Logic の図は入れない (20K の `top` はヘッダへ何も出さず、ボードの LED だけで見る。点滅の周期の測り方は 8-4 と同じ)。
実体配線図は、20K をブレッドボードに挿して電池でも動かせる形を描く (図2)。

## 9K と 20K の違い

| 項目 | Tang Nano 9K | Tang Nano 20K |
| --- | --- | --- |
| FPGA | GW1NR-LV9QN88PC6/I5 | GW2AR-LV18QN88C8/I7 |
| LUT4・フリップフロップ | 8,640・6,480 | 20,736・15,552 |
| ブロック RAM | 468 kbit | 828 kbit (46 個) |
| パッケージの中のメモリ | PSRAM 64 Mbit | SDRAM 64 Mbit |
| クロック (27 MHz) | 52 番ピン | **4 番ピン** |
| ボードの LED (6 個、0 で点く) | 10・11・13・14・15・16 番 | **15・16・17・18・19・20 番** |
| 押しボタン | 4 番 (S1)・3 番 (S2)。**押すと 0** | 88 番 (S1)・87 番 (S2)。**押すと 1** |
| USB シリアル (FPGA → PC・PC → FPGA) | 17 番・18 番 | 69 番・70 番 |
| ヘッダのピンの電圧 | 3.3 V。ただし BANK3 (IO79〜IO86 など) は 1.8 V | **全部 3.3 V** (ピン配置図の BANK0・1・3・5・6) |
| 書き込みの石 | BL702 | BL616 |

- **同じ番号が別の役になる。** 4 番ピンは 9K ではボタン、20K ではクロック。15 番・16 番は両方とも LED だが、何個目かが違う。9K の制約ファイルをそのまま使うと、配置配線は通っても動かない
- 20K のボタンの向きは、Sipeed の例が `PULL_MODE=DOWN` で受けて `~I_rst` をリセット (0 で効く) に使っていることから読んだ。Sipeed の文書に「押すと 1」と書いた文は見つけていない
- どちらのボードも、ピンに 5 V は入れない (0-3)
- 20K のヘッダのピンのうち、3 番 (IO75) は BL616 の起動の切り替え (BOOT)、28 番 (IO86)・38 番 (IO76) も BL616 につながるので、この本では使わない (8-2)。4 番 (IO85)・37 番 (IO80) は TF カード、21 番 (IO52)・22 番 (IO53) は HDMI の EDID の線 (ボードの上でプルアップ) にもつながるので、これらも使わない。9K の回路を移すときに空いたピンを選ぶなら、この 7 本を外す

## Verilog

`blink.v` は 2-7 のものをそのまま使う (ここには写さない)。最上位の `top.v` は、8-4 の物からボタンの反転 (`~rst_n`) を外す。

```verilog
// Tang Nano 20K に載せる最上位。2-7 の blink をそのまま入れる。8-4 (9K) と違うのはボタンの向きだけ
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

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/25-tang-nano-20k-port.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 20K の top。ボタンは押すと 1 なので、NOT を通さずに rst へ入れる

rectangle "4 番ピン\n27 MHz の発振器" as CLK
rectangle "88 番ピン\n押しボタン S1 (押すと 1)" as BTN
rectangle "blink\nCLK_HZ = 27 000 000\nBLINK_HZ = 1" as B #FFF8E1
rectangle "15 番ピン\nボードの LED (0 で点く)" as LED

CLK --> B : clk
BTN --> B : rst
B --> LED : led を反転 (led_n)
@enduml
```

</details>

制約ファイル `top.cst`。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst" 88;
IO_PORT "rst" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "led_n" 15;
IO_PORT "led_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

- ボタンは `PULL_MODE=DOWN` にする。押していない間、ピンを FPGA の中の抵抗で 0 に引いておく (Sipeed の例と同じ)。9K の `PULL_MODE=UP` のままだと、押していなくても 1 = リセットのままになる
- lint (`verilator --lint-only -Wall top.v blink.v`) は警告 0 件

## 4 手の打ち方

8-4 の 4 手と並べる。替わるのは機種の名前だけで、手順の数も道具も同じ。

| 手順 | 9K (8-4) | 20K |
| --- | --- | --- |
| 1. 合成 | `synth_gowin -top top` | `synth_gowin -family gw2a -top top` |
| 2. 配置配線 | `--device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C` | `--device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C` |
| 3. ビットストリーム | `gowin_pack -d GW1N-9C` | `gowin_pack -d GW2A-18C` |
| 4. 書き込み | `openFPGALoader -b tangnano9k` | `openFPGALoader -b tangnano20k` |

```bash
# WSL2 の bash
yosys -p "read_verilog top.v blink.v; synth_gowin -family gw2a -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

- `-family gw2a` は、合成が使う部品の表を GW2A の系列の物にする指定。書かないと 9K の系列 (GW1N) の表で合成する
- 書き込み (4 行目) は**未実行**。`openFPGALoader --list-boards` に `tangnano20k` があることは確かめた。
  Sipeed のページは、書き込めないときはボードの書き込みの石のファームウェアを更新するように書いている

配置配線の出力 (nextpnr-himbaechel 0.11.1-63、合成は Yosys 0.70+16)。

```text
Info:                   IOB:       3/    384     0%
Info:                  LUT4:      40/  20736     0%
Info:                   ALU:      26/  15552     0%
Info:                   DFF:      25/  15552     0%
Info:                 BSRAM:       0/     46     0%
Info: Max frequency for clock 'u.clk': 303.49 MHz (PASS at 27.00 MHz)
```

## 実体配線図

20K のヘッダの列の間は 8 ピッチなので、b 行と h 行に挿す (8-3 の図2)。10 列から挿して、左の 1〜9 列を電池とダイオードに空ける。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/25-tang-nano-20k-port.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 Tang Nano 20K を b 行と h 行に挿し、電池でも動かせる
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

- 電池の配線は 8-3 の図2 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` から入れて動くかは未確認)。
  `5V` は 40 番ピン (10 列)、`GND` は 39 番ピン (11 列) で、9K と場所が違う
- この題はボードの LED だけで見るので、ヘッダの信号のピンには何もつながない。書き込みには USB-C のケーブルが要る

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から書き込み。給電は USB-C か電池 |
| — | ブレッドボード (half、30 列) | 1 | |
| — | ジャンパ線 | 5 本 | 電池の + の 3 本と GND の 2 本 |
| — | USB-C のケーブル (データの通る物) | 1 | PC とボード |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |

## 見るべき値

計算値と道具の見積り。実機で測っていない。右の列は 8-4 の 9K の値 (同じ版の道具)。

| 項目 | 20K | 9K (8-4) |
| --- | --- | --- |
| 点滅の周期 | 1.000 s (計算値。`blink` も 27 MHz も同じ) | 1.000 s |
| ボタン S1 を押している間 | LED は消えたまま (`rst` = 1 で `led` = 0) | 同じ (向きを `top.v` で合わせたので) |
| 合成の部品 (FF・ALU) | DFFR 24・DFFRE 1・ALU 24 | 同じ |
| 使った量 (nextpnr) | LUT4 40・ALU 26・DFF 25・IOB 3 | LUT4 42・ALU 26・DFF 25・IOB 4 |
| 器の大きさ (分母) | LUT4 20,736・DFF 15,552・IOB 384 | LUT4 8,640・DFF 6,480・IOB 276 |
| クロックの最高の周波数 (見積り) | 303.49 MHz | 170.97 MHz |
| `top.fs` の大きさ | 4,618,782 バイト | 2,069,320 バイト |

- **回路は同じなので、FF と ALU の数は同じ。** IOB が 1 つ少ないのは、20K の `top` にブレッドボードへ出す `blink_out` が無いため
- **最高の周波数の見積りは 20K が 1.8 倍。** 型番の末尾の速度の等級が違う (9K は C6/I5、20K は C8/I7)。同じ Verilog でも、載せる FPGA で速さは変わる
- **`.fs` は 2.2 倍。** `.fs` は FPGA の全部の設定を書くので、大きさは回路ではなく器の大きさで決まる (8-4)

書き込んだら、ボードの LED (15 番ピンにつながる 1 個) が 1 秒に 1 回点滅し、S1 を押している間は消える。

## シミュレーションでの確かめ

Icarus Verilog 12.0・Verilator 5.042・Yosys 0.70+16・nextpnr-himbaechel 0.11.1-63・gowin_pack (Apicula 0.35.dev3) で、本文の `top.v` と 2-7 の `blink.v` を走らせた。
置き場は `sim/25-tang-nano-20k-port-top.v`・`sim/25-tang-nano-20k-port.cst`・`sim/25-tang-nano-20k-port-tb.v`
(27 MHz で 3.2 s 回し、1.7 s から 0.3 s の間 `rst` を 1 にする試験)。`blink.v` は `sim/04-blink-flow-blink.v`。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 点滅の周期 | 1.000 s | 0.5 s ごとに `led_n` が反転 (1.000026 s。試験のクロックの半周期を丸めたぶん) | 合った |
| ボタンを押している間 | LED は消えたまま | 1.7 s で `led_n` = 1 (消える) になり、離した 2.0 s の 0.5 s 後に点く | 合った |
| 合成の部品 | DFFR 24・DFFRE 1・ALU 24 | 同じ (ほかに LUT1 5・LUT2 1・LUT4 8・MUX2_LUT5 3・IBUF 2・OBUF 1) | 合った |
| nextpnr の使用量 | LUT4 40・ALU 26・DFF 25・IOB 3・BSRAM 0 | 同じ | 合った |
| 最高の周波数 | 303.49 MHz (27 MHz で PASS) | 303.49 MHz (配置のたびに動く) | 合った |
| `gowin_pack` | 4,618,782 バイト | 4,618,782 バイト | 合った |
| openFPGALoader のボードの一覧 | `tangnano20k` がある | `tangnano20k ft2232` の行がある (v1.1.1) | 合った |

確かめていない事: 書き込み、LED の点滅、ボタンの向き (実機が要る)。実機でボタンの向きが逆なら、`top.v` に NOT を 1 つ足す。

## 出典

自作。`blink` は 2-7 の原本。

- 20K の仕様 (FPGA の型番・LUT と FF の数・ブロック RAM・SDRAM・BL616・LED は 0 で点く): Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- ピンの番号と制約の書き方: Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の
  `led/blink_leds/src/blink_leds.cst` (クロック・LED)、`hdmi/src/hdmi.cst` と `hdmi/src/video_top.v` (ボタン、`PULL_MODE=DOWN`、`~I_rst`)、`uart/src/top.cst` (USB シリアル)
- ヘッダのバンクの電圧: 上のページのピン配置図 (`tang_nano_20k_pinlabel.png`) の凡例
- ヘッダの 3 番 (IO75) が BL616 の GPIO_2 (`BL616_BOOT`。10 kΩ で GND へ、UPDATE のボタンで 10 kΩ を通して 3.3 V へ)、28 番 (IO86) と 38 番 (IO76) も BL616 につながること: [Sipeed の Tang Nano 20K の回路図 (v3921)](https://dl.sipeed.com/shareURL/TANG/Nano_20K/2_Schematic)
- 20K の 4 番 (IO85) と 37 番 (IO80) が TF カードの差し込み口の D1・D2 (`PIN85_SDIO_D1` ほか)、21 番 (IO52) と 22 番 (IO53) が HDMI の EDID の線 (`PIN52_EDID_DAT`・`PIN53_EDID_CLK`。ボードの上でプルアップ) につながること: 同じ回路図
- 打ち方 (`-family gw2a`・`--device`・`--vopt family=GW2A-18C`・`gowin_pack -d GW2A-18C`): [Apicula](https://github.com/YosysHQ/apicula) の `examples/Makefile`
- 書き込みのボードの名前 (`tangnano20k`): [openFPGALoader](https://github.com/trabucayre/openFPGALoader) の `doc/boards.yml`
