---
book: fpga
chapter: 8
id: 8-5
title: ピンの割り当て — 制約ファイル
tier: 50
source: 自作
board: BB
device: FPGA
---

# 8-5 ピンの割り当て — 制約ファイル

> [!WARNING]
> **この題は実機で組んでいない。** 制約ファイルを書き換えて配置配線 (nextpnr) とビットストリーム作り (gowin_pack) を
> 通すところ、間違えたときに道具が何と言うかは手元の PC で確かめた。書き込みと AD3 での測定は実行していない。

Verilog のモジュールの入出力 (`clk` `led_n` など) は、名前だけで、FPGA のどのピンにつながるかを言わない。
それを決めるのが**制約ファイル**で、Gowin の FPGA では拡張子 `.cst` の文字のファイルに書く。
役は 5-3 で作る「ピンの対応の表」と同じ。Pico 2 では C の主ループが GPIO を読み書きして Verilog の入出力に渡すが、
FPGA では制約ファイルの 1 行がその配線になる。

この題では、8-4 の `top.cst` を読み、`blink_out` を IO73 から IO74 に移す。
Verilog は変えず、制約ファイルの 1 行だけを書き換える。
ボードは Tang Nano 20K。Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

## 書き方

8-4 の `top.cst` をもう一度並べる。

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

| 行 | 意味 |
| --- | --- |
| `IO_LOC "名前" 番号;` | 最上位のモジュールの入出力 `名前` を、FPGA の `番号` のピンにつなぐ |
| `IO_PORT "名前" 設定…;` | そのピンの電気の設定 |
| `IO_TYPE=LVCMOS33` | 3.3 V の CMOS の信号として扱う |
| `PULL_MODE=UP` | FPGA の中でプルアップする。`DOWN` でプルダウン、`NONE` で無し |
| `DRIVE=8` | 出力が流せる電流を 8 mA にする |

- 名前は Verilog の入出力の名前そのまま。幅のある入出力はビットごとに書く (`"led[0]"`)
- `IO_TYPE` `PULL_MODE` `DRIVE` の 3 つは、Sipeed の例 (TangNano-20K-example) の制約ファイルに出てくる設定。
  例の中では `IO_TYPE` は `LVCMOS33` と、HDMI の差動の線の `LVDS25`、`PULL_MODE` は `UP`・`NONE`・`DOWN`、`DRIVE` は `8`・`24`・`3` が使われていた
  (2026-12-14 に例の 16 個の `.cst` を数えた)。ほかの値は Gowin の資料で確かめてから使う
- Sipeed の例の制約ファイルの頭には `Part Number: GW2AR-LV18QN88C8/I7` とある。8-4 の nextpnr に渡した型番と同じ

## 番号は FPGA のピンの番号

`IO_LOC` に書く番号は、**FPGA のチップ (QN88 という 88 ピンの形) のピンの番号**である。
ボードのヘッダの番号 (`01`〜`40`) ではない。この本のフェンスがピンを `IO73` と呼ぶのは、この FPGA のピンの番号を名前にしたから (8-3)。

| ヘッダの番号 | 名前 (FPGA のピンの番号) | ブレッドボードの穴 (`@ b10` のとき) | 電圧 | この本での使い道 |
| --- | --- | --- | --- | --- |
| 1 | IO73 | i10 | 3.3 V | 8-4 の `blink_out` |
| 2 | IO74 | i11 | 3.3 V | この題で `blink_out` を移す先 |
| 39 | GND39 | a11 | — | GND |
| 40 | `5V` | a10 | — | 電池から給電 (8-3) |
| — | 4 (クロック)・88 と 87 (押しボタン)・15〜20 (LED) | ボードの上 | — | ヘッダには出ていない |

ヘッダに出ていないピンの番号 (4・87・88・15〜20) は Sipeed の例の制約ファイルから取った (8-25)。
ボードに載っている LED は 6 個で、15〜20 番。20K のヘッダのピンは全部 3.3 V で、9K のような 1.8 V のピンは無い (8-2)。
ただし、IO75 (並び 03) は BL616 の起動の切り替え (BOOT)、IO86 (並び 28)・IO76 (並び 38) も BL616 につながるので、この本では使わない (8-2)。
IO85 (並び 04)・IO80 (並び 37) は TF カード、IO52 (並び 21)・IO53 (並び 22) は HDMI の EDID の線 (ボードの上でプルアップ) にもつながるので、これらも使わない (8-2)。

## IO73 から IO74 に移す

`top.cst` の `blink_out` の 1 行だけを 74 に書き換えた `a74.cst` を作り、8-4 の 2 から 4 の手順をやり直す。合成 (1) はやり直さなくてよい。
制約ファイルは配置配線から先にしか使わないからである。

```bash
# WSL2 の bash
sed 's/"blink_out" 73/"blink_out" 74/' top.cst > a74.cst
nextpnr-himbaechel --json top.json --write pnr74.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=a74.cst --freq 27
gowin_pack -d GW2A-18C -o top74.fs pnr74.json
openFPGALoader -b tangnano20k top74.fs
```

配置配線とビットストリーム作りは通った (書き込みは未実行)。
nextpnr が `blink_out` の出力のバッファを置いた場所を `pnr74.json` で読むと、
8-4 では `X39Y0/IOBA`、この題では `X33Y0/IOBB` だった。制約ファイルの 1 行で置き場所が変わったことが分かる。
73 番と 74 番はヘッダでは隣だが、FPGA の中では別の場所 (`X39Y0` と `X33Y0`) にある。ヘッダで隣でも、FPGA の中で隣とは限らない。

書き込んだら、点滅は DIO0 (IO73) から消えて DIO1 (IO74) に移る。配線は 8-3 のまま、1 本も挿し直さない。

## 間違えたときに道具が言うこと

制約ファイルを書き間違えたときに nextpnr (0.11.1-63) が何と言うかを、わざと間違えて確かめた。

| 間違い | nextpnr の言うこと | 止まるか |
| --- | --- | --- |
| `blink_out` の行を消した | `ERROR: Unconstrained IO:blink_out_OBUF_O` | 止まる |
| 無い番号 (200) を書いた | `ERROR: Pin 200 not found (pin# style)` | 止まる |
| 2 つの出力を同じピン (15) にした | `ERROR: Can't place blink_out_OBUF_O at X0Y46/IOBA because it's already taken by led_n_OBUF_O` | 止まる |
| Verilog に無い名前 (`nosuch`) の行を足した | `Info: Cell nosuch not found` (エラーでも警告でもない) | **止まらない** |

- 名前の綴りを間違えると、その行は黙って無視され、本当の入出力は「割り当てが無い」のエラーになる。エラーの名前と制約ファイルの名前を見比べる
- **ピンの電圧と `IO_TYPE` が合っているかを、道具は見ない。** 9K の 1.8 V のピンに `LVCMOS33` を書いても止まらなかった (題の終わりの 9K の小節)。
  20K のヘッダは全部 3.3 V なのでこの間違いは起きにくいが、ほかのボードに移すときは、ピンの電圧を自分で見る (0-3)

## 回路図

接続は 8-3 と同じ。この題で読むのは DIO1 (IO74)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/05-constraints-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 制約ファイルを書き換えると点滅は IO74 (DIO1) に移る。接続は 8-3 と同じ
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

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電と書き込み (書き込んだあとは電池でも動かせる) |
| — | ブレッドボード (half、30 列) | 1 | |
| — | ジャンパ線 | 8 本 | GND の 3 本、DIO の 2 本、電池の + の 3 本 |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。リード線をブレッドボードに挿す |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める (8-3) |
| AD | Analog Discovery 3 | 1 | Logic で IO74 を測る |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/05-constraints-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 配線は 8-3 のまま。IO74 (i11) を DIO1 で読む。電池でも動かせる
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
  - AD.DIO1 -- i11 yellow
```

</details>

- IO74 は並び 02 で、下の列の 11 列 (i11)。8-3 で黄の線を挿してある
- 信号は 1 Hz で、ブレッドボードの範囲 (3 MHz 以下) に収まる
- 電池の配線は 8-3 の「電池で動かす」と同じ。D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` のピンから入れて動くかは確かめていない

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・制約ファイルの行・ヘッダの表・打ち方と道具の言うこと (図4・図5)</summary>

置き方と電池の配線は 8-3 の図4 と同じ。8-4 の 9K の制約ファイル (`blink_out` が 38 番 = ヘッダの並び 01) から、
`blink_out` を 20K の IO74 と同じ IO37 (並び 02、j11) に移す。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/05-constraints-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 Tang Nano 9K で組むとき。点滅は IO37 (DIO1) に移る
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

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/05-constraints-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図5 Tang Nano 9K で組むとき。IO37 (j11) を DIO1 で読む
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
  - AD.GND -- -b14 black
  - AD.DIO0 -- j10 green
  - AD.DIO1 -- j11 yellow
```

</details>

| 制約ファイル | 20K | 9K |
| --- | --- | --- |
| 移す前 (8-4) | `IO_LOC "blink_out" 73;` (ヘッダの並び 01) | `IO_LOC "blink_out" 38;` (ヘッダの並び 01) |
| 移したあと (この題) | `IO_LOC "blink_out" 74;` (ヘッダの並び 02) | `IO_LOC "blink_out" 37;` (ヘッダの並び 02) |

9K の `top.v` と `top.cst` は 8-4 の「Tang Nano 9K で組むとき」の物 (クロック 52 番・ボタン 4 番で押すと 0・LED 10 番)。

| ヘッダの番号 | 名前 (FPGA のピンの番号) | ブレッドボードの穴 (`@ b10` のとき) | 電圧 | この本での使い道 |
| --- | --- | --- | --- | --- |
| 1 | IO38 | j10 | 3.3 V | 8-4 の `blink_out` |
| 2 | IO37 | j11 | 3.3 V | この題で `blink_out` を移す先 |
| 26 | GND | a32 | — | GND |
| 40〜47 | IO79〜IO86 | a11〜a18 | **1.8 V** | 使わない |
| — | 52 (クロック)・3 と 4 (押しボタン)・10・11・13〜16 (LED) | ボードの上 | — | ヘッダには出ていない |

ヘッダの番号は `01`〜`48`。ヘッダに出ていないピンの番号 (52・3・4・10〜16) は Sipeed の例 (TangNano-9K-example) の制約ファイルから取った。
ボードに載っている LED は 6 個で、例の `led[0]`〜`led[5]` が 10・11・13・14・15・16 番。
9K の例の中では、`IO_TYPE` は `LVCMOS33` だけ、`PULL_MODE` は `UP` と `NONE`、`DRIVE` は `8` と `24` が使われていた。
例の制約ファイルの頭には `Part Number: GW1NR-LV9QN88PC6/I5`・`Device: GW1NR-9C` とある。

```bash
# WSL2 の bash
sed 's/"blink_out" 38/"blink_out" 37/' top.cst > a37.cst
nextpnr-himbaechel --json top.json --write pnr37.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=a37.cst --freq 27
gowin_pack -d GW1N-9C -o top37.fs pnr37.json
openFPGALoader -b tangnano9k top37.fs
```

- 配置配線とビットストリーム作りは通った (書き込みは未実行)。`blink_out` のバッファの置き場所は 8-4 の `X30Y28/IOBB` (38 番) から `X30Y28/IOBA` (37 番) に移った。
  9K の 38 番と 37 番は、FPGA の中でも隣り合う入出力の組である
- 道具の言うこと (nextpnr 0.11.1-54) は 20K と同じ。違うのは、2 つの出力を同じピン (10) にしたときの場所 (`ERROR: Can't place blink_out_OBUF_O at X0Y14/IOBA because it's already taken by led_n_OBUF_O`) だけ
- **`blink_out` を 1.8 V の 79 番に `LVCMOS33` で置いても、nextpnr は何も言わず、gowin_pack も `.fs` を作った。** IO79〜IO86 (BANK3) に 3.3 V の回路をつなぐと壊すおそれがある (0-3)。
  ピンを選ぶときは、上の表と 0-3 の表を自分で見る

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO1 を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 250 ms/div (窓 2.5 s)。8-4 と同じ |
| 標本化 | 1 kS/s |
| トリガ | DIO1 の立ち上がり |

8-4 の図4 と同じ設定で、レーンだけを DIO0 から DIO1 に替えた。

## Logic に見えるはずの画面

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/05-constraints.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 点滅は DIO1 (IO74) に移る。周期は 8-4 と同じ 1 s
device: ad3
time: 250ms/div
start: -250ms
sample: 1kHz
signals:
  blink_out: dio1 clock 1Hz
cursors: [250ms, 1250ms]
trigger: blink_out rising at 0s
```

</details>

IO73 (DIO0) は、書き換えたあとは回路から外れる。外れたピンの電圧は FPGA の既定で決まり、この本では確かめていないので図に載せない。

## 見るべき値

計算値と道具の結果。実機で測っていない。

| 項目 | 見るべき値 | どこで得たか |
| --- | --- | --- |
| 点滅が出るピン | DIO1 (IO74) | `a74.cst` の 1 行 |
| 点滅の周期 (ΔX (Δ はデルタ)) | 1.000 s (計算値) | 8-4 と同じ。制約ファイルは周期を変えない |
| `blink_out` のバッファの置き場所 | `X39Y0/IOBA` (73 番) → `X33Y0/IOBB` (74 番) | nextpnr の出力の `pnr.json` |
| 合成のやり直し | 要らない | 制約ファイルは配置配線から使う |

実機で書き込んだら、DIO0 と DIO1 を両方 Enable にして、点滅が DIO1 だけに出ることを確かめる。

## シミュレーションでの確かめ

nextpnr-himbaechel 0.11.1-63 と gowin_pack (OSS CAD Suite、yosys 0.70+16) で、8-4 の `top.v` と `top.cst` を書き換えて通し直した。
20K は `sim/04-blink-flow-20k.v` と `sim/05-constraints-20k.cst` (73 番 → 74 番)、9K は `sim/04-blink-flow.v` と `sim/04-blink-flow.cst`。
制約ファイルの書き換えは配置配線から先にしか効かない (本文のとおり) ので、合成は 1 回だけ行った。実機には書き込んでいない。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| 20K: `blink_out` のバッファの置き場所 (73 番 → 74 番) | `X39Y0/IOBA` → `X33Y0/IOBB` | `pnr.json` の `NEXTPNR_BEL` が同じ。最高の周波数 297.27 MHz (27 MHz で PASS)、`.fs` は 4,618,782 バイト | 合った |
| 20K: `blink_out` の行を消した | `ERROR: Unconstrained IO:blink_out_OBUF_O`・止まる | 同じ | 合った |
| 20K: 無い番号 (200) | `ERROR: Pin 200 not found (pin# style)`・止まる | 同じ (続けて `failed to parse CST file` も出る) | 合った |
| 20K: 2 つの出力を同じピン (15) | `ERROR: Can't place blink_out_OBUF_O at X0Y46/IOBA because it's already taken by led_n_OBUF_O`・止まる | 同じ | 合った |
| 20K: Verilog に無い名前 (`nosuch`) | `Info: Cell nosuch not found`・止まらない | 同じ。gowin_pack も `.fs` を作った | 合った |
| 9K: `blink_out` のバッファの置き場所 (38 番 → 37 番) | `X30Y28/IOBB` → `X30Y28/IOBA` | `pnr.json` の `NEXTPNR_BEL` が同じ | 合った |
| 9K: `blink_out` の行を消した・無い番号 (200) | 20K と同じ | 同じ | 合った |
| 9K: 2 つの出力を同じピン (10) | `ERROR: Can't place blink_out_OBUF_O at X0Y14/IOBA because it's already taken by led_n_OBUF_O`・止まる | 同じ | 合った |
| 9K: Verilog に無い名前 (`nosuch`) | `Info: Cell nosuch not found`・止まらない | 同じ。gowin_pack も `.fs` を作った | 合った |
| 9K: 1.8 V の 79 番に `LVCMOS33` | 何も言わない・gowin_pack も `.fs` を作る | 同じ (エラーも警告も無い) | 合った |

`Cell O_sdram_clk not found` のような `Info` が、制約ファイルが正しいときにも 20K では 55 行ほど出る (nextpnr が持つ既定の制約の分。9K では `Cell O_psram_ck[0] not found` などが 26 行ほど)。
`nosuch` の行はその中から探すと 1 行見つかる。実機での確かめは、この題では行っていない。

## 出典

自作。

- 20K の制約ファイルの書き方 (`IO_LOC` `IO_PORT` と設定の値)、ボードの上のピンの番号: Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の制約ファイル (`led/blink_leds/src/blink_leds.cst`・`hdmi/src/hdmi.cst` ほか、全部で 16 個)
- 20K のヘッダのピンの電圧: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html) のピン配置図
- 9K の制約ファイルの書き方とボードの上のピンの番号: Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の制約ファイル (`led/src/9K_LED_project.cst`・`uart/src/top.cst` ほか)
- 9K の 1.8 V のピン (BANK3 の IO79〜IO86): Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html) のピン配置図
- 道具の言うこと: 20K は手元の nextpnr-himbaechel (nextpnr-0.11.1-63) と gowin_pack、9K は nextpnr-0.11.1-54 と gowin_pack (OSS CAD Suite 2026-10-10) で実行した
