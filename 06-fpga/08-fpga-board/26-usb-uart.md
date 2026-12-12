---
book: fpga
chapter: 8
id: 8-26
title: ボードの USB シリアルで PC と話す — 7-7 のエコーを 27 MHz・115 200 bps で
tier: 100
source: 自作
board: BB
device: FPGA
---

# 8-26 ボードの USB シリアルで PC と話す — 7-7 のエコーを 27 MHz・115 200 bps で

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで 256 字を送って返りを数え、
> 合成・配置配線・ビットストリーム作りまで手元の PC で通した。書き込みと、PC の端末でのやり取り・AD3 での測定はしていない。
> 「見るべき値」はシミュレーションの値と計算値。

Tang Nano 9K の USB-C は、書き込みのほかに **USB シリアル**も兼ねている。ボードの上の書き込みの石 (BL702) が PC にシリアルポートを 1 つ見せ、
その先が FPGA の 17 番・18 番ピンにつながっている。**UART の変換ケーブルもジャンパ線も足さずに、FPGA の回路が PC と字をやり取りできる。**

この題では、7-7 のエコーバック (`echo_top`) を Verilog を変えずに載せる。変えるのは `parameter` の 2 つだけで、
クロックを 27 MHz、ボーレートを **115 200 bps** にする。PC の端末で打った字が、FPGA を通って画面に返る。

12-5 と 12-6 の作品は、この USB シリアルで PC から指示を受け、結果を送る。ここはその土台になる。

## つなぎ方

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/plantuml/26-usb-uart.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 PC の端末 → USB シリアル → echo_top → USB シリアル → PC の端末

rectangle "PC の端末\n115 200 bps・8N1" as PC
rectangle "ボードの USB シリアル\n(BL702)" as USB #E8F0FE
rectangle "echo_top (7-7)\nCLK_HZ = 27 000 000\nBAUD = 115 200" as E #FFF8E1
rectangle "10 番ピン\nボードの LED (0 で点く)" as LED
rectangle "IO38・IO37\nブレッドボード → AD3" as MON

PC --> USB : USB-C
USB --> E : rxd (18 番ピン)
E --> USB : txd (17 番ピン)
E --> LED : err を反転 (err_n)
E --> MON : rxd と txd の写し
@enduml
```

</details>

- 17 番・18 番ピンはボードの上で USB シリアルにつながっていて、ヘッダには出ていない。そこで同じ信号の**写し**を IO38・IO37 に出し、AD3 で読む
- 向きは FPGA から見て書く。`rxd` (18 番) が PC から来る線、`txd` (17 番) が PC へ行く線

## Verilog

`echo_top.v`・`uart_tx.v`・`uart_rx.v` は 7-7・7-1・7-2 のものをそのまま使う (ここには写さない)。最上位の `top.v` だけを新しく書く。

```verilog
// Tang Nano 9K に載せる最上位。7-7 の echo_top を、27 MHz と 115 200 bps の値で入れる
module top (
    input  clk,        // 52 番ピン。ボードの 27 MHz
    input  rst_n,      // 4 番ピン。ボードの押しボタン (押すと 0)
    input  rxd,        // 18 番ピン。PC → FPGA (ボードの USB シリアル)
    output txd,        // 17 番ピン。FPGA → PC
    output err_n,      // 10 番ピン。ボードの LED (0 で点く)。取りこぼしかフレームエラーで点いたまま
    output rxd_mon,    // 38 番ピン (IO38)。rxd の写し。ブレッドボードへ出して AD3 で読む
    output txd_mon     // 37 番ピン (IO37)。txd の写し
);
    wire err;
    wire smp;          // 受信が線を読んだ時刻 (7-2)。この題では使わない

    echo_top #(.CLK_HZ(27_000_000), .BAUD(115_200)) u (
        .clk(clk), .rst(~rst_n), .rxd(rxd), .txd(txd), .smp(smp), .err(err));

    assign err_n   = ~err;
    assign rxd_mon = rxd;
    assign txd_mon = txd;

    wire unused = smp;
endmodule
```

制約ファイル `top.cst` は 8-4 のものに 4 本を足す。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "rxd" 18;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "txd" 17;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "err_n" 10;
IO_PORT "err_n" PULL_MODE=UP DRIVE=8;
IO_LOC "rxd_mon" 38;
IO_PORT "rxd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "txd_mon" 37;
IO_PORT "txd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
```

17 番・18 番は、Sipeed の例 (TangNano-9K-example の `uart/src/top.cst`) と同じ番号。lint (`verilator --lint-only -Wall`) は警告 0 件。

## 1 ビットは何クロックか

27 MHz を 115 200 bps で割ると 234.375 で、割り切れない。送信と受信は別の丸め方をするので、**2 つのボーレートは同じにならない。**

| 所 | 数え方 | 1 ビットのクロック数 | ボーレート | 115 200 bps との差 |
| --- | --- | --- | --- | --- |
| 送信 (7-1) | 27 000 000 ÷ 115 200 を四捨五入 | 234 | 115 385 bps | +0.16 % |
| 受信 (7-2) | 16 倍の刻みを 27 000 000 ÷ (115 200 × 16) = 14.65 から 15 に丸め、16 刻みで 1 ビット | 240 | 112 500 bps | −2.34 % |

- 受信は 1 字の頭 (スタートビット) で合わせ直すので、−2.34 % でも 10 ビットの間は読む時刻がビットの中に収まる (7-6)
- ただし余裕は片寄る。PC が速い側へずれると、遅い受信との差が広がる。シミュレーションでは、字の間を 2 ビットあけたとき
  **109 000〜118 000 bps (−5.4 %〜+2.4 %)** の範囲で 256 字が全部返った
- 字の間をあけずに送り続けると、上の境目は送信の速さで決まる。PC が 115 385 bps より速いと、返すのが追いつかず取りこぼす (7-7)。
  シミュレーションでは 115 500 bps まで 256 字が返り、116 000 bps で取りこぼした

## 動かす

合成から書き込みまでは 8-4 と同じ 4 手。

```bash
# WSL2 の bash
yosys -p "read_verilog top.v echo_top.v uart_tx.v uart_rx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

書き込み (4 行目) は**未実行**。書き込んだら、PC で端末を開く。

```bash
# WSL2 の bash
python3 -m serial.tools.miniterm /dev/ttyUSB1 115200
```

- `miniterm` は Python の pyserial に入っている端末。打った字をそのまま送り、受けた字を画面に出す。終わるときは Ctrl+]
- ポートの名前は PC で変わる (`/dev/ttyUSB0`・`/dev/ttyUSB1`、Windows なら `COM3` など)。ボードは書き込み用とシリアル用の 2 つを見せるので、
  字が返らなければもう片方を試す (**未確認**。つないだときに書き加える)
- 打った字が画面に出れば、PC → FPGA → PC の一巡りが通っている。`miniterm` は打った字を自分では画面に出さないので、見えている字は FPGA が返したもの
- 4 番ピンの押しボタンを押している間はリセットで、字は返らない

## 回路図

接続は 8-3 と同じ。IO38 (`rxd` の写し) を DIO0、IO37 (`txd` の写し) を DIO1 で読む。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/26-usb-uart.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 rxd と txd の写し (IO38・IO37) を AD3 の DIO0・DIO1 で読む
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

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 9K (GW1NR-9) | 1 | FPGA ボード。USB-C から給電・書き込み・USB シリアル |
| — | ブレッドボード (half、30 列) | 1 | |
| — | ジャンパ線 | 8 本 | GND の 3 本、DIO の 2 本、電池の + の 3 本 |
| — | USB-C のケーブル (データの通る物) | 1 | PC とボード。書き込みと USB シリアル |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。この題では使わない |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | Logic で IO38・IO37 を読む |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/26-usb-uart-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 配線は 8-3 のまま。IO38 (j1) を DIO0、IO37 (j2) を DIO1 へ
board: half
parts:
  U1: tang-nano-9k @ b1
  W1:
    type: usb-cable
    from: U1.USB
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  D1: schottky c26 c29 1N5819 cap=below:1,0
  AD:
    type: device
    at: bottom
    label: AD3 Logic
    pins: [DIO0, DIO1, GND]
wires:
  - BAT.+ -- a26 red
  - BAT.- -- -t27 black
  - a29 -- +t29 red
  - +t18 -- a18 red
  - a23 -- -t23 black
  - -t30 -- -b30 black
  - AD.GND -- -b27 black
  - AD.DIO0 -- j1 green
  - AD.DIO1 -- j2 yellow
```

</details>

- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` から入れて動くかは未確認)。
  **この題は USB-C で PC と字をやり取りするので、USB-C のケーブルは外さない。** 電池は、書き込んだエコーを PC から離して置くときだけの物で、そのときは字のやり取りもできない

### Tang Nano 20K で組むとき

20K でも USB-C が USB シリアルを兼ねる。並びは 8-3 の図4 と同じで、写しの 2 本を 1 番・2 番ピン (IO73・IO74) に出す。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/26-usb-uart-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図4 Tang Nano 20K で組むとき。写しは 1 番・2 番ピン (IO73・IO74) へ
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

| 信号 | 9K | 20K |
| --- | --- | --- |
| クロック `clk` (27 MHz) | 52 番 | 4 番 |
| ボタン (S1) | 4 番 (`rst_n`、押すと 0) | 88 番 (`btn`、押すと 1。包みで反転して `rst_n` へ) |
| `rxd` (PC → FPGA) | 18 番 | 70 番 |
| `txd` (FPGA → PC) | 17 番 | 69 番 |
| `err_n` (ボードの LED) | 10 番 | 15 番 |
| `rxd_mon` (DIO0 へ) | 38 番 (ヘッダの 1 番) | 73 番 (ヘッダの 1 番) |
| `txd_mon` (DIO1 へ) | 37 番 (ヘッダの 2 番) | 74 番 (ヘッダの 2 番) |

`top.v` は変えず、ボタンを反転する包み `sim/26-usb-uart-20k.v` (`top20k`) で包む。20K の制約ファイル `sim/26-usb-uart-20k.cst` で替わる行はこれだけ。

```text
IO_LOC "clk" 4;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "rxd" 70;
IO_LOC "txd" 69;
IO_LOC "err_n" 15;
IO_LOC "rxd_mon" 73;
IO_LOC "txd_mon" 74;
```

- 合成・配置配線・ビットストリーム作りは 8-25 の 4 手の 20K の側で通した (書き込みは未実行)。使った量は LUT4 117・ALU 32・DFF 75・IOB 7、最高の周波数の見積りは 360.10 MHz
- 20K の USB シリアルの石は BL616 で、PC には FT2232 (`0403:6010`) の 2 口として見える。Linux では `/dev/ttyUSB0` が書き込み (JTAG)、**`/dev/ttyUSB1` が FPGA の UART** で、by-id の名前は `usb-SIPEED_USB_Debugger_…-if01-port0` (2026-12-12 に WSL2 で確かめた。見つけ方は 8-27)。端末は上と同じく `/dev/ttyUSB1` を開く。エコーが返るかは、書き込みが未実行なのでまだ見ていない
- **20K の USB シリアル (BL616) は、送りと受けを同時に流すと字を落とす。** FPGA の中を線 1 本 (`txd = rxd`) にしても、1 回に 80 字以上送ると 65 字しか返らなかった (8-27 の[おまけ](27-uart-limit/README.md)の「送りと受けを同時に流すと字が落ちる」、2026-12-12)。20K でエコーを試すときは 1 回に 64 字までにする

信号は 115 200 bps (一番細いパルスで 8.7 µs (マイクロ秒)) で、ブレッドボードの範囲 (3 MHz 以下) に収まる。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Logic | DIO0 (`rxd` の写し)・DIO1 (`txd` の写し) を Enable。DIO は 3.3 V。GND を共通にする (0-4) |
| 時間軸 | 20 µs/div (窓 200 µs。1 字 86.8 µs と、返りの 1 字が入る)。標本化 10 MS/s (1 ビット 8.68 µs に 87 点) |
| トリガ | DIO0 の立ち下がり (スタートビット) |
| 読み下し | Logic に UART を 2 つ足す (DIO0・DIO1。どちらも 115 200 bps、8 ビット、パリティなし、ストップ 1) |

## Logic に見えるはずの画面

シミュレーションの時刻を写した。PC の端末で `A` (0x41) を 1 字打った。DIO0 の立ち下がりを 0 s とした。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/logic/26-usb-uart.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図5 "A" (0x41) を打つと、85 µs 後に同じ "A" が返る
device: ad3
time: 20us/div
start: -20us
sample: 10MHz
signals:
  RXD: dio0 edges -20us=1 0us=0 8.68us=1 17.36us=0 60.76us=1 69.44us=0 78.12us=1
  TXD: dio1 edges -20us=1 85.03us=0 93.7us=1 102.36us=0 145.7us=1 154.36us=0 163.03us=1
decode:
  IN: uart RXD baud 115200 8N1 ascii
  ECHO: uart TXD baud 115385 8N1 ascii
cursors: [0us, 85.03us]
trigger: RXD falling at 0s
```

</details>

- DIO1 (返り) の立ち下がりは 85.03 µs。DIO0 の字のストップビット (78.1〜86.8 µs) の途中で、返りが始まる
- 受信は −2.34 % 遅い刻みで読むので、ストップビットを読むのは字の頭から 9.5 ビットより後ろになる。返りの頭が 7-7 より後ろ寄りなのはそのため
- X1 (0 s) から X2 (85.03 µs) までが返りの遅れ (1/ΔX (Δ はデルタ) は意味を持たない)

## 見るべき値

シミュレーションの値と計算値。実機では測っていない。Logic のカーソルで読み、表に書き加える。

| 見る所 | シミュレーション・計算値 | 実機 (測って書く) |
| --- | --- | --- |
| PC から来る 1 ビットの長さ (DIO0) | 8.68 µs (115 200 bps。計算値) | |
| 返りの 1 ビットの長さ (DIO1) | 8.667 µs (234 クロック。115 385 bps、+0.16 %) | |
| 返りの遅れ (字の頭から返りの頭まで) | 85.03 µs | |
| 読み下し | 打った字と同じ字が返る | |
| 字の間をあけずに 256 字送ったときの返り | 256 字。LED は消えたまま | |
| 使った量 | LUT4 112・ALU 32・DFF 75・IOB 7 (nextpnr の数え方) | — |
| クロックの最高の周波数 | 180.90 MHz (nextpnr の見積り。27 MHz で PASS) | — |

ボードの USB シリアルが出す 115 200 bps が正確にいくつかは**測っていない**。DIO0 の 1 字 (10 ビット) の長さを Logic で測れば分かる。
115 385 bps より速ければ、字をあけずに送り続けると取りこぼして LED が点く。そのときは受信と送信の間に FIFO を入れる (7-10)。

## シミュレーションでの確かめ

Icarus Verilog 12.0 と Verilator 5.042 で、本文の `top.v` を 7-7・7-1・7-2 の原本と合わせて走らせた。
置き場は `sim/26-usb-uart-top.v`・`sim/26-usb-uart.cst`・`sim/26-usb-uart-tb.v` (27 MHz のクロックで、PC の代わりに 0x00〜0xFF を送って返りを数える試験。
`BAUD_PC` で PC の側のボーレート、`GAP_BITS` で字の間を変える)。合成は Yosys 0.70+16、配置配線は nextpnr-himbaechel 0.11.1-63。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 115 200 bps・間なしで 256 字 | 256 字、LED は消えたまま | 256 字、`err` = 0 | 合った |
| 返りの 1 ビット | 8.667 µs (115 385 bps) | 8.667 µs (115 382 bps。時刻の丸め) | 合った |
| 返りの遅れ | 85.03 µs | 85.03 µs | 合った |
| 間 2 ビットで全部返る範囲 | 109 000〜118 000 bps | 108 000 と 119 000 bps で読み違え、109 000〜118 000 bps は 256 字 (1 000 bps 刻みで試した) | 合った |
| 間なしの上の境目 | 115 500 bps まで返り、116 000 bps で取りこぼす | 同じ (256 字の長さで試した。もっと長く送れば 115 385 bps のすぐ上でも取りこぼす) | 合った |
| nextpnr の使用量 | LUT4 112・ALU 32・DFF 75・IOB 7 | 同じ | 合った |
| 最高の周波数 | 180.90 MHz | 180.90 MHz (配置のたびに数 MHz 動く) | 合った |
| `gowin_pack` | `.fs` ができる | 2,069,320 バイト | 合った |
| 20K (`top20k`、`sim/26-usb-uart-20k.v`・`sim/26-usb-uart-20k.cst`) | LUT4 117・ALU 32・DFF 75・IOB 7、360.10 MHz | 同じ。`gowin_pack -d GW2A-18C` で 4,618,782 バイト | 合った |

確かめていない数: 書き込み (9K・20K)、PC のポートの名前、USB シリアルの実際のボーレート、AD3 の測定 (実機が要る)。

## 出典

自作。`echo_top`・`uart_tx`・`uart_rx` は 7-7・7-1・7-2 の原本。

- USB シリアルのピン (17 番・18 番) と制約の書き方: Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の `uart/src/top.cst`
- ボードの USB シリアル (BL702) と仕様: Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- 端末: [pySerial の miniterm](https://pyserial.readthedocs.io/en/latest/tools.html)
