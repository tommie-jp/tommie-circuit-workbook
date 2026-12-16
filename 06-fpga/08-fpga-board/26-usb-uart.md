---
book: fpga
chapter: 8
id: 8-26
title: ボードの USB シリアルで PC と話す — 7-7 のエコーを 27 MHz・115 200 bps で
tier: 100
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-16
---

# 8-26 ボードの USB シリアルで PC と話す — 7-7 のエコーを 27 MHz・115 200 bps で

> [!WARNING]
> **実機で確かめたのは、Tang Nano 20K のエコーまで。** 2026-12-15 に 20K の SRAM へ書き込み、S1 を押さずに PC から送った 256 字が全部返るのを見た。
> AD3 での測定と 9K への書き込みはしていない。
> 「見るべき値」はシミュレーションの値と計算値。

Tang Nano 20K の USB-C は、書き込みのほかに **USB シリアル**も兼ねている。ボードの上の書き込みの石 (BL616) が PC にシリアルポートを見せ、
その先が FPGA の 69 番・70 番ピンにつながっている。**UART の変換ケーブルもジャンパ線も足さずに、FPGA の回路が PC と字をやり取りできる。**
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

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
rectangle "ボードの USB シリアル\n(BL616)" as USB #E8F0FE
rectangle "echo_top (7-7)\nCLK_HZ = 27 000 000\nBAUD = 115 200" as E #FFF8E1
rectangle "15 番ピン\nボードの LED (0 で点く)" as LED
rectangle "IO73・IO74\nブレッドボード → AD3" as MON

PC --> USB : USB-C
USB --> E : rxd (70 番ピン)
E --> USB : txd (69 番ピン)
E --> LED : err を反転 (err_n)
E --> MON : rxd と txd の写し
@enduml
```

</details>

- 69 番・70 番ピンはボードの上で USB シリアルにつながっていて、ヘッダには出ていない。そこで同じ信号の**写し**を IO73・IO74 (ヘッダの並び 01・02) に出し、AD3 で読む
- 向きは FPGA から見て書く。`rxd` (70 番) が PC から来る線、`txd` (69 番) が PC へ行く線

## Verilog

`echo_top.v`・`uart_tx.v`・`uart_rx.v` は 7-7・7-1・7-2 のものをそのまま使う (ここには写さない)。最上位の `top.v` と、20K のボタンに合わせる包み `top20k.v` を新しく書く。
`top.v` は 9K と 20K で同じで、ピンは制約ファイルで決める。

```verilog
// 7-7 の echo_top を、27 MHz と 115 200 bps の値で入れる最上位 (9K と 20K で同じ。ピンは制約ファイルで決める)
module top (
    input  clk,        // ボードの 27 MHz (20K は 4 番、9K は 52 番ピン)
    input  rst_n,      // 0 でリセット (20K は包みでボタンを反転して渡す)
    input  rxd,        // PC → FPGA (ボードの USB シリアル。20K は 70 番、9K は 18 番ピン)
    output txd,        // FPGA → PC (20K は 69 番、9K は 17 番ピン)
    output err_n,      // ボードの LED (0 で点く。20K は 15 番、9K は 10 番ピン)。取りこぼしかフレームエラーで点いたまま
    output rxd_mon,    // rxd の写し (20K は IO73、9K は IO38)。ブレッドボードへ出して AD3 で読む
    output txd_mon     // txd の写し (20K は IO74、9K は IO37)
);
    wire err;
    wire smp;          // 受信が線を読んだ時刻 (7-2)。この題では使わない

    // 書き込んだ直後の 8 クロックは、ボタンを押さなくてもリセットする (2-18)。
    // 無いと uart_rx の状態がどの状態でもない値から始まり、実機では 0x00 を送り続けた
    reg [3:0] por;
    initial por = 4'd0;
    always @(posedge clk) if (!por[3]) por <= por + 1'b1;
    wire rst = !rst_n || !por[3];

    echo_top #(.CLK_HZ(27_000_000), .BAUD(115_200)) u (
        .clk(clk), .rst(rst), .rxd(rxd), .txd(txd), .smp(smp), .err(err));

    assign err_n   = ~err;
    assign rxd_mon = rxd;
    assign txd_mon = txd;

    wire unused = smp;
endmodule
```

20K のボタンは押すと 1 なので、`top` を包み `top20k` (`sim/26-usb-uart-20k.v`) で包み、ボタンを反転して `rst_n` へ渡す (8-25)。

```verilog
// 8-26 の top を Tang Nano 20K に載せる包み。20K のボタンは押すと 1 なので、反転して rst_n に渡す (8-25)
module top20k (
    input  clk,        // 4 番ピン。ボードの 27 MHz
    input  btn,        // 88 番ピン。ボードの押しボタン S1 (押すと 1)
    input  rxd,        // 70 番ピン。PC → FPGA (ボードの USB シリアル)
    output txd,        // 69 番ピン。FPGA → PC
    output err_n,      // 15 番ピン。ボードの LED (0 で点く)
    output rxd_mon,    // 73 番ピン (ヘッダの並び 01)。rxd の写し
    output txd_mon     // 74 番ピン (ヘッダの並び 02)。txd の写し
);
    top u (.clk(clk), .rst_n(~btn), .rxd(rxd), .txd(txd), .err_n(err_n),
           .rxd_mon(rxd_mon), .txd_mon(txd_mon));
endmodule
```

制約ファイル `top.cst` (置き場は `sim/26-usb-uart-20k.cst`)。

```text
IO_LOC "clk" 4;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "btn" 88;
IO_PORT "btn" IO_TYPE=LVCMOS33 PULL_MODE=DOWN;
IO_LOC "rxd" 70;
IO_PORT "rxd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "txd" 69;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "err_n" 15;
IO_PORT "err_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "rxd_mon" 73;
IO_PORT "rxd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "txd_mon" 74;
IO_PORT "txd_mon" IO_TYPE=LVCMOS33 DRIVE=8;
```

69 番・70 番は、Sipeed の例 (TangNano-20K-example の `uart/src/top.cst`) と同じ番号 (8-25)。lint (`verilator --lint-only -Wall`) は警告 0 件。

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

合成から書き込みまでは 8-4 と同じ 4 手で、機種の名前は 8-25 の「4 手の打ち方」のとおり。

```bash
# WSL2 の bash
yosys -p "read_verilog top20k.v top.v echo_top.v uart_tx.v uart_rx.v; synth_gowin -family gw2a -top top20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

書き込んだら (4 行目)、PC で端末を開く。

```bash
# WSL2 の bash
python3 -m serial.tools.miniterm /dev/ttyUSB1 115200
```

- `miniterm` は Python の pyserial に入っている端末。打った字をそのまま送り、受けた字を画面に出す。終わるときは Ctrl+]
- 20K の USB シリアルの石は BL616 で、PC には FT2232 (`0403:6010`) の 2 口として見える。Linux では `/dev/ttyUSB0` が書き込み (JTAG)、**`/dev/ttyUSB1` が FPGA の UART** で、by-id の名前は `usb-SIPEED_USB_Debugger_…-if01-port0` (2026-12-12 に WSL2 で確かめた。見つけ方は 8-3 の手順 3)。Windows なら `COM3` などに変わる。2026-12-15 に 20K で、1 回 32 字ずつ送った 256 字 (0x00〜0xFF) が全部返った
- 打った字が画面に出れば、PC → FPGA → PC の一巡りが通っている。`miniterm` は打った字を自分では画面に出さないので、見えている字は FPGA が返したもの
- 押しボタン S1 (88 番ピン) を押している間はリセットで、字は返らない。書き込んだ直後は `por` が 8 クロックだけリセットするので、押さなくても動き出す
- **20K の USB シリアル (BL616) は、送りと受けを同時に流すと字を落とす。** FPGA の中を線 1 本 (`txd = rxd`) にしても、1 回に 80 字以上送ると 65 字しか返らなかった (この題の[おまけ](26-uart-limit/README.md)の「送りと受けを同時に流すと字が落ちる」、2026-12-12)。エコーを試すときは 1 回に 64 字までにする

## 回路図

接続は 8-3 と同じ。IO73 (`rxd` の写し) を DIO0、IO74 (`txd` の写し) を DIO1 で読む。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/26-usb-uart-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 rxd と txd の写し (IO73・IO74) を AD3 の DIO0・DIO1 で読む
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

- IO73・IO74 は 3.3 V のピン。20K のヘッダのピンは全部 3.3 V (8-2)

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Sipeed Tang Nano 20K (GW2AR-18) | 1 | FPGA ボード。USB-C から給電・書き込み・USB シリアル |
| — | ブレッドボード (half、30 列) | 1 | ボードが 10〜29 列を覆い、左の 1〜9 列に電池と D<sub>1</sub> を置く |
| — | ジャンパ線 | 8 本 | GND の 3 本、DIO の 2 本、電池の + の 3 本 |
| — | USB-C のケーブル (データの通る物) | 1 | PC とボード。書き込みと USB シリアル |
| BAT | 単 3 電池 3 本と電池ボックス (4.5 V) | 1 | PC から離して動かすときの電源 (8-3)。この題では使わない |
| D<sub>1</sub> | 1N5819 (ショットキーダイオード) | 1 | USB の 5 V が電池へ流れ込むのを止める |
| AD | Analog Discovery 3 | 1 | Logic で IO73・IO74 を読む |

電源は教科書の既定の 5 V ではなく **3.3 V** (FPGA のピン)。FPGA のピンに 5 V を入れると壊れるため (0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/26-usb-uart-1.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図3 配線は 8-3 のまま。IO73 (i10) を DIO0、IO74 (i11) を DIO1 へ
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

- 置き方と線の色は 8-3 の図2 と同じ (`@ b10`)。写しの 2 本はヘッダの並び 01・02 (IO73・IO74。下の列の 10・11 列)
- 電池の配線は 8-3 と同じ (D<sub>1</sub> は USB と電池を同時につないだときの逆流止め。`5V` から入れて動くかは未確認)。
  **この題は USB-C で PC と字をやり取りするので、USB-C のケーブルは外さない。** 電池は、書き込んだエコーを PC から離して置くときだけの物で、そのときは字のやり取りもできない

信号は 115 200 bps (一番細いパルスで 8.7 µs (マイクロ秒)) で、ブレッドボードの範囲 (3 MHz 以下) に収まる。

### Tang Nano 9K で組むとき

<details><summary>9K の回路図・実体配線図・ピンの表・制約・打ち方と結果 (図5・図6)</summary>

9K (8-2) でも USB-C が USB シリアルを兼ねる。書き込みの石は BL702 で、その先が FPGA の 17 番・18 番ピンにつながっている。
置き方は 8-3 の「Tang Nano 9K で組むとき」と同じで (full のブレッドボードに `@ b10`)、写しの 2 本をヘッダの IO38・IO37 (並び 01・02) に出す。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/circuit/26-usb-uart-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図5 rxd と txd の写し (IO38・IO37) を AD3 の DIO0・DIO1 で読む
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

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/08-fpga-board/breadboard/26-usb-uart-2.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図6 Tang Nano 9K で組む。IO38 (j10) を DIO0、IO37 (j11) を DIO1 へ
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

| 信号 | 20K | 9K |
| --- | --- | --- |
| クロック `clk` (27 MHz) | 4 番 | 52 番 |
| ボタン (S1) | 88 番 (`btn`、押すと 1。包みで反転して `rst_n` へ) | 4 番 (`rst_n`、押すと 0。`top` を最上位にする) |
| `rxd` (PC → FPGA) | 70 番 | 18 番 |
| `txd` (FPGA → PC) | 69 番 | 17 番 |
| `err_n` (ボードの LED) | 15 番 | 10 番 |
| `rxd_mon` (DIO0 へ) | 73 番 (ヘッダの並び 01) | 38 番 (ヘッダの並び 01) |
| `txd_mon` (DIO1 へ) | 74 番 (ヘッダの並び 02) | 37 番 (ヘッダの並び 02) |

9K の制約ファイル `sim/26-usb-uart.cst`。17 番・18 番は、Sipeed の例 (TangNano-9K-example の `uart/src/top.cst`) と同じ番号。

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

9K の 4 手 (書き込みは未実行):

```bash
# WSL2 の bash
yosys -p "read_verilog top.v echo_top.v uart_tx.v uart_rx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

- 使った量は LUT4 120・ALU 38・DFF 79・IOB 7 (nextpnr の数え方)、クロックの最高の周波数の見積りは 192.72 MHz (27 MHz で PASS)。`.fs` は 2,069,320 バイト
- ポートの名前は PC で変わる (`/dev/ttyUSB0`・`/dev/ttyUSB1`、Windows なら `COM3` など)。9K も書き込み用とシリアル用の 2 つを見せるので、
  字が返らなければもう片方を試す (**未確認**。つないだときに書き加える)
- 9K のリセットは 4 番ピンの押しボタンで、押している間は字が返らない
- **右の列の `IO79`〜`IO86` (BANK3) は 1.8 V** なので、この本の測る線には使わない (0-3)。IO38・IO37 は 3.3 V

</details>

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
title: 図4 "A" (0x41) を打つと、85 µs 後に同じ "A" が返る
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
| 字の間をあけずに 256 字送ったときの返り | 256 字。LED は消えたまま (FPGA の中のシミュレーション。20K の USB シリアルは 1 回に 64 字までにする) | |
| 使った量 | LUT4 133・ALU 38・DFF 79・IOB 7 (nextpnr の数え方) | — |
| クロックの最高の周波数 | 369.41 MHz (nextpnr の見積り。27 MHz で PASS) | — |

ボードの USB シリアルが出す 115 200 bps が正確にいくつかは**測っていない**。DIO0 の 1 字 (10 ビット) の長さを Logic で測れば分かる。
115 385 bps より速ければ、字をあけずに送り続けると取りこぼして LED が点く。そのときは受信と送信の間に FIFO を入れる (7-10)。

## シミュレーションでの確かめ

Icarus Verilog 12.0 と Verilator 5.042 で、本文の `top.v` を 7-7・7-1・7-2 の原本と合わせて走らせた。
置き場は `sim/26-usb-uart-top.v`・`sim/26-usb-uart-20k.v`・`sim/26-usb-uart-20k.cst`・`sim/26-usb-uart-tb.v` (27 MHz のクロックで、PC の代わりに 0x00〜0xFF を送って返りを数える試験。
`BAUD_PC` で PC の側のボーレート、`GAP_BITS` で字の間を変える)。9K は `sim/26-usb-uart.cst`。合成は Yosys 0.70+16、配置配線は nextpnr-himbaechel 0.11.1-63。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall`) | 警告 0 件 | 0 件 | 合った |
| 115 200 bps・間なしで 256 字 | 256 字、LED は消えたまま | 256 字、`err` = 0 | 合った |
| 返りの 1 ビット | 8.667 µs (115 385 bps) | 8.667 µs (115 382 bps。時刻の丸め) | 合った |
| 返りの遅れ | 85.03 µs | 85.03 µs | 合った |
| 間 2 ビットで全部返る範囲 | 109 000〜118 000 bps | 108 000 と 119 000 bps で読み違え、109 000〜118 000 bps は 256 字 (1 000 bps 刻みで試した) | 合った |
| 間なしの上の境目 | 115 500 bps まで返り、116 000 bps で取りこぼす | 同じ (256 字の長さで試した。もっと長く送れば 115 385 bps のすぐ上でも取りこぼす) | 合った |
| S1 を 1 度も押さない始まり方 (`sim/26-usb-uart-20k-tb.v`、Icarus Verilog) | 0x41 が返る | 返った。`por` を外すと `txd` が x のままで FAIL | 合った |
| 実機の 20K のエコー (S1 を押さない) | 256 字が返る | 32 字 × 8 回が全部返った (2026-12-15) | 合った |
| 20K の nextpnr の使用量 (`top20k`、`GW2AR-LV18QN88C8/I7`) | LUT4 133・ALU 38・DFF 79・IOB 7 | 同じ (2026-12-15 に打ち直した) | 合った |
| 20K の最高の周波数 | 369.41 MHz | 369.41 MHz (配線前の見積りは 341.88 MHz) | 合った |
| 20K の `gowin_pack` | `.fs` ができる | `-d GW2A-18C` で 4,618,782 バイト | 合った |
| 9K の nextpnr の使用量 | LUT4 120・ALU 38・DFF 79・IOB 7 | 同じ | 合った |
| 9K の最高の周波数 | 192.72 MHz | 192.72 MHz (配置のたびに数 MHz 動く) | 合った |
| 9K の `gowin_pack` | `.fs` ができる | 2,069,320 バイト | 合った |

`por` の無い版を 20K に書き込み、S1 を押さずにいると、PC に 0x00 が届き続け、字は返らなかった。受信の `state` を、yosys が one-hot (状態ごとに FF を 1 個あて、今の状態の 1 個だけを 1 にする形) に置き換えていた。
この形では全部 0 がどの状態でもなく、1 度もリセットしないとそこから始まる。`sim/26-usb-uart-tb.v` は最初にリセットを掛けるので、これが見えない。

確かめていない数: 9K への書き込み、9K の PC のポートの名前、USB シリアルの実際のボーレート、AD3 の測定 (実機が要る)。

## 出典

自作。`echo_top`・`uart_tx`・`uart_rx` は 7-7・7-1・7-2 の原本。

- 20K の USB シリアルのピン (69 番・70 番)・ボタン (88 番)・LED (15 番) と制約の書き方: Sipeed の [TangNano-20K-example](https://github.com/sipeed/TangNano-20K-example) の `uart/src/top.cst` ほか (8-25)
- 20K のボードの USB シリアル (BL616) と仕様: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 9K の USB シリアルのピン (17 番・18 番) と制約の書き方: Sipeed の [TangNano-9K-example](https://github.com/sipeed/TangNano-9K-example) の `uart/src/top.cst`
- 9K のボードの USB シリアル (BL702) と仕様: Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
- 端末: [pySerial の miniterm](https://pyserial.readthedocs.io/en/latest/tools.html)
