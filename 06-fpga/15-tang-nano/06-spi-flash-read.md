---
book: fpga
chapter: 15
id: 15-6
title: SPI フラッシュからデータを読む — 書き込みに使うフラッシュを回路から読む
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 15-6 SPI フラッシュからデータを読む — 書き込みに使うフラッシュを回路から読む

> [!WARNING]
> **Tang Nano 20K の実機で、本文の回路がフラッシュの ID と中身を正しく読めることを確かめた** (2026-12-17、下の「実機での結果」)。
> フラッシュへの書き込み、押しボタンと LED、電池での動作、9K は確かめていない。
> 図2 と時刻は、自作のフラッシュのモデルを使ったシミュレーションの値である。

Tang Nano 20K には **64 Mbit (8 M バイト) の SPI フラッシュ**が載っている。ビットストリームを残す所として 8-12 で名前が出た石で、
FPGA の 59〜62 番ピンにつながっている。この 4 本を自分の回路から動かせば、**フラッシュをデータの置き場として読める。**
ブロック RAM (828 kbit、8-2) に入らない大きな表・絵・プログラムを置くのに使う。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

この題では、フラッシュの **ID の 3 バイト**と、**0x100000 番地からの 16 バイト**を読んで、ボードの USB シリアル (8-26) で PC へ送る。

Analog Discovery 3 は入れない。フラッシュの 4 本も USB シリアルもボードの上の配線で、ヘッダに出ていない。回路図も描かない (ヘッダにつなぐ部品が無い)。
実体配線図は、ボードを電池で動かす配線 (図3) だけを描く。画面の図は、シミュレーションの変わり目の時刻から描いた (図2)。

## フラッシュの命令

SPI フラッシュは、CS を 0 にしてから最初の 1 バイトを**命令**として読む。命令のあとに何バイト続くかは命令で決まり、CS を 1 に戻すと終わる。
SPI はモード 0 (7-4)。この題で使う命令は 3 つ。

| 命令 | 名前 | FPGA が送る | フラッシュが返す |
| --- | --- | --- | --- |
| 0xAB | パワーダウンから起こす | 命令の 1 バイトだけ | なし。起きるまで待つ (9K の例のモデルでは 30 µs (マイクロ秒)) |
| 0x9F | ID を読む | 命令の 1 バイト | メーカー・種類・容量の 3 バイト |
| 0x03 | 読み出し | 命令と番地 3 バイト (上位から) | その番地から 1 バイトずつ。CS を上げるまで番地が 1 ずつ進む |

- 3 つの命令は、書き込みの道具 openFPGALoader がどのフラッシュにも使う番号と同じ (`spiFlash.cpp` の `FLASH_POWER_UP` = 0xAB・`FLASH_READ` = 0x03、ID は 0x9F)。
  番号の出どころと 30 µs は、9K の小節に書いた Sipeed の例 (Puya P25Q32H のモデル)
- **20K の石は 1 種類とは限らない。** Sipeed のページは「64Mbits Flash」と書くだけで、回路図は開けなかった。
  手元の 20K が返した ID は 0x0B・0x40・0x17 で、XTX の XT25F64B に当たる (LiteX の 20K の設定と同じ石)。
  一方、20K に書き込んだ人の openFPGALoader の記録には「Winbond W25Q64」もある。作った時期で石が替わったのかもしれない
- W25Q64 の ID は 0xEF・0x40・0x17 で、この題のモデルにはこの値を置いた。**違うのは 1 バイト目 (メーカー) だけ。**
  3 バイト目の 0x17 は容量で、2 の 23 乗バイト = 8 M バイト = 64 Mbit を表す。どちらの石でも、この題の命令は同じ
- 0xAB を先に送るのは、9K の例の `spimemio_puya.v` が読む前にフラッシュを起こしているため。起きているフラッシュに送っても害は無い。
  20K の石が起きるまでの時間は確かめていないが、この題は 100 µs 待つ
- 0x03 は遅い読み方で、石ごとに SCK の上限がある (未確認)。この題の SCK は 6.75 MHz で、手元の 20K では正しく読めた

## つなぎ方

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/plantuml/06-spi-flash-read.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 flash_read が命令の順を決め、読んだバイトを 1 つずつ UART へ渡す

rectangle "SPI フラッシュ\n64 Mbit" as F #E8F0FE
rectangle "spi_byte\n1 バイトの送受" as S #E6F4EA
rectangle "flash_read\n0xAB → 0x9F → 0x03" as C #FFF8E1
rectangle "uart_tx (7-1)\n115 200 bps" as U #E6F4EA
rectangle "PC\n(ボードの USB シリアル)" as PC

C --> S : 送るバイト・start
S --> C : 読んだバイト・done
S --> F : SCK (59)・MOSI (61)
F --> S : MISO (62)
C --> F : CS (60)
C --> U : 読んだバイト
U --> PC : txd (69)
@enduml
```

</details>

- 7-4 の `spi_master` は 1 バイトごとに CS を上げる。フラッシュの命令は**何バイトも続く間 CS を 0 のままにする**ので、CS を外へ出した `spi_byte` を作った
- UART の 1 バイト (86.8 µs) は SPI の 1 バイト (1.2 µs) よりずっと遅い。**SPI のクロックはマスターが出すので、UART が空くまで次の SCK を出さずに待てる。**
  フラッシュは CS が 0 のまま、SCK が止まっている間じっと待つ。バッファは要らない

## Verilog

### spi_byte.v — 1 バイトの送受

7-4 の `spi_master` から `cs_n` と終わりの状態を外した物。MOSI は SCK が 0 の間に変え、MISO は SCK を立ち上げる直前に読む。
原本は `sim/06-spi-flash-read-spi-byte.v` で、ここには注釈を減らし、リセットの行を詰めて写した。

```verilog
// SPI の 1 バイト (モード 0、MSB 先)。CS は呼ぶ側が持つ
module spi_byte #(
    parameter HALF = 2                 // SCK の半周期 (クロック数)。2 なら SCK = クロック / 4
) (
    input            clk,
    input            rst,
    input            start,
    input      [7:0] tx_data,
    input            miso,
    output reg       sck,
    output reg       mosi,
    output           busy,
    output reg       done,             // 送り終えたクロックだけ 1
    output reg [7:0] rx_data           // done のとき、読んだ 8 ビット
);
    localparam integer W = (HALF > 1) ? $clog2(HALF) : 1;
    localparam [1:0] S_IDLE = 2'd0, S_LOW = 2'd1, S_HIGH = 2'd2;

    reg [1:0]   state;
    reg [W-1:0] cnt;
    reg [2:0]   nbit;
    reg [7:0]   tx_sh;
    reg [7:0]   rx_sh;
    wire        last = (cnt == HALF[W-1:0] - 1'b1);

    assign busy = (state != S_IDLE);

    always @(posedge clk)
        if (rst) begin
            state <= S_IDLE; sck <= 1'b0; mosi <= 1'b1; done <= 1'b0; rx_data <= 8'h00;
            cnt <= {W{1'b0}}; nbit <= 3'd0; tx_sh <= 8'h00; rx_sh <= 8'h00;
        end else begin
            done <= 1'b0;
            case (state)
                S_IDLE:
                    if (start) begin
                        tx_sh <= {tx_data[6:0], 1'b0};
                        mosi  <= tx_data[7];
                        nbit  <= 3'd0;
                        cnt   <= {W{1'b0}};
                        state <= S_LOW;
                    end
                S_LOW:
                    if (last) begin
                        rx_sh <= {rx_sh[6:0], miso};
                        sck   <= 1'b1;
                        cnt   <= {W{1'b0}};
                        state <= S_HIGH;
                    end else
                        cnt <= cnt + 1'b1;
                default:
                    if (last) begin
                        sck <= 1'b0;
                        cnt <= {W{1'b0}};
                        if (nbit == 3'd7) begin
                            rx_data <= rx_sh;
                            done    <= 1'b1;
                            state   <= S_IDLE;
                        end else begin
                            mosi  <= tx_sh[7];
                            tx_sh <= {tx_sh[6:0], 1'b0};
                            nbit  <= nbit + 3'd1;
                            state <= S_LOW;
                        end
                    end else
                        cnt <= cnt + 1'b1;
            endcase
        end
endmodule
```

### flash_read.v — 命令の順

`phase` が命令 (0 = 0xAB、1 = 0x9F、2 = 0x03)、`idx` が命令の中の何バイト目かを持つ。状態は 7 つ。全文は `sim/06-spi-flash-read.v` にあり、ここには芯だけを写す。

```verilog
    // 命令ごとの長さと、送るバイト
    wire [7:0] len  = (phase == 2'd0) ? 8'd1 : (phase == 2'd1) ? 8'd4 : 8'd4 + N[7:0];
    wire [7:0] hdr  = (phase == 2'd2) ? 8'd4 : 8'd1;  // 先頭の何バイトが送る側か
    reg  [7:0] txb;
    always @(*)
        if (phase == 2'd0)      txb = 8'hAB;
        else if (phase == 2'd1) txb = (idx == 8'd0) ? 8'h9F : 8'h00;
        else case (idx)
            8'd0:    txb = 8'h03;
            8'd1:    txb = ADDR[23:16];
            8'd2:    txb = ADDR[15:8];
            8'd3:    txb = ADDR[7:0];
            default: txb = 8'h00;
        endcase

    // (リセットと spi_byte・uart_tx の呼び出しは省いた)
            case (state)
                S_WAIT:                                   // 電源が入ってからフラッシュが受け付けるまで待つ
                    if (wcnt == WAIT_CK[WW-1:0]) state <= S_CS;
                    else                         wcnt  <= wcnt + 1'b1;
                S_CS: begin                               // CS を下げて命令を始める
                    cs_n  <= 1'b0;
                    idx   <= 8'd0;
                    state <= S_GO;
                end
                S_GO:                                     // UART が空いていれば次の 1 バイト
                    if (!tx_busy && !tx_start) begin
                        sp_start <= 1'b1;
                        state    <= S_BUSY;
                    end
                S_BUSY:
                    if (sp_done) begin
                        if (idx >= hdr) begin             // 読んだバイトは PC へ
                            tx_data  <= sp_rx;
                            tx_start <= 1'b1;
                        end
                        state <= S_SEND;
                    end
                S_SEND:
                    if (idx == len - 8'd1) begin          // 命令の終わり。CS を上げる
                        cs_n  <= 1'b1;
                        wcnt  <= {WW{1'b0}};
                        state <= S_GAP;
                    end else begin
                        idx   <= idx + 8'd1;
                        state <= S_GO;
                    end
                S_GAP:                                    // CS を上げて待つ。0xAB のあとは起きるまでの時間でもある
                    if (wcnt == GAP_CK[WW-1:0]) begin
                        if (phase == 2'd2) state <= S_FIN;
                        else begin
                            phase <= phase + 2'd1;
                            state <= S_CS;
                        end
                    end else
                        wcnt <= wcnt + 1'b1;
                default:                                  // S_FIN
                    if (!tx_busy && !tx_start) fin <= 1'b1;
            endcase
```

- `parameter` は `ADDR` (読み始める番地、既定 0x100000)・`N` (読むバイト数、既定 16)・`HALF` (既定 2 で SCK = 27 MHz ÷ 4 = 6.75 MHz)・
  `WAIT_CK` (最初の命令までの待ち、1 ms)・`GAP_CK` (命令の間に CS を上げておく時間、100 µs)
- フラッシュへ送るだけのバイト (命令と番地) の間に読んだ値は捨てる。`idx >= hdr` のバイトだけを PC へ送る

### top.v と制約ファイル

最上位は、電源を入れた直後の 15 クロックとボタン S1 (88 番ピン、押すと 1) を押している間をリセットにして、`flash_read` を 1 つ入れるだけ
(`sim/06-spi-flash-read-top-20k.v` の `top_20k`)。ボタンを離すたびに読み直す。送り終えると LED (15 番ピン、0 で点く) が点く。
クロックは 4 番、USB シリアルの `txd` は 69 番 (8-25・8-26)。制約ファイルは `sim/06-spi-flash-read-20k.cst`。フラッシュの 4 本は次のとおり。

```text
IO_LOC "flash_clk" 59;
IO_PORT "flash_clk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "flash_cs_n" 60;
IO_PORT "flash_cs_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "flash_mosi" 61;
IO_PORT "flash_mosi" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "flash_miso" 62;
IO_PORT "flash_miso" IO_TYPE=LVCMOS33 PULL_MODE=UP;
```

番号は LiteX の 20K の設定 (`sipeed_tang_nano_20k.py` の `spiflash`: `clk` 59・`cs_n` 60・`mosi` 61・`miso` 62) と同じ。
Sipeed の 20K の例には、フラッシュのピンを使う制約ファイルが無かった。
Apicula の GW2AR-18 (QN88) のピンの表では、この 4 本は MCLK・MCS_N・MO・MI という名前で、**FPGA が自分でフラッシュからビットストリームを読む働き (MSPI) のピン**である。
9K でも番号は同じ 59〜62 番 (9K の小節)。

## 動かす

```bash
# WSL2 の bash
yosys -p "read_verilog top_20k.v flash_read.v spi_byte.v uart_tx.v; synth_gowin -family gw2a -top top_20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C --mspi_as_gpio -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

機種の名前は 8-25 の「4 手の打ち方」のとおり。8-25 と違うのは 3 行目の **`--mspi_as_gpio`** だけ。MSPI の 4 本を、ふつうの入出力として使う指定である。

- Apicula の説明は「Configure MSPI pins as GPIO」「**Warning: This disables MSPI programming functionality**」。
  MSPI の働きが止まるので、**この回路が動いている間、FPGA はこのフラッシュから自分で起動できない**
- GW2AR-18 は FPGA の中にフラッシュを持たない。Sipeed のページも「外付けのフラッシュにファームウェアを置く」と書く。ビットストリームは、このフラッシュの頭に置かれる。
  LiteX の 20K の設定は `use_mspi_as_gpio` を 1 にしてこのフラッシュを使っている (ふだんどおりこのフラッシュから起動できるかは未確認)
- `--mspi_as_gpio` を付けた回路を SRAM に書いたあとも、次の書き込みは USB (JTAG) からふつうに通った (手元の 20K)。試すうちは SRAM に書く (4 行目。電源を切れば元に戻る)
- `--mspi_as_gpio` を付けなくても配置配線は 59〜62 番を受け付け、`.fs` もできた。付けた物と付けない物は同じ大きさで、中身が 14 バイト違った。
  **手元の 20K では、付けない `.fs` でもフラッシュを正しく読めた。** それでも付けておく。1 台で試しただけで、付けずに済む保証は見つけていない

PC では、先にポートを開いてからボードのボタン S1 を押して離す (回路はリセットのあと 1 回だけ送る)。

```python
import serial

with serial.Serial("/dev/ttyUSB1", 115200, timeout=10) as port:
    data = port.read(19)                 # ID の 3 バイト + 中身の 16 バイト
print("ID:", data[:3].hex(" "))
print("0x100000:", data[3:].hex(" "), data[3:])
```

### データを置く

何も書いていない番地は 0xFF を返す。手元の 20K では、頭の約 907 キロバイトに出荷時の回路とプログラムが入っていて、その上は全部 0xFF だった。
0x100000 はその上なので、書く前に読むと 0xFF が 16 個届く。**0xFF は線が切れていても出る値なので、これだけでは読めた証拠にならない** (下の「実機での結果」)。

読む物を置くには、PC からフラッシュの途中の番地へファイルを書く。
openFPGALoader の `--help` には、番地を指定する `-o` (`--offset`、「Start address (in bytes) for read/write into non volatile memory」) と
`--external-flash` がある。

```bash
# WSL2 の bash
printf 'Hello, Tang 20K!' > data.bin
openFPGALoader -b tangnano20k --external-flash -o 0x100000 data.bin
```

**未実行。** この打ち方で Tang Nano 20K のフラッシュの 0x100000 番地に書けるかは確かめていない。20K のフラッシュへの書き方 (`-f` か `--external-flash` か) も 8-12 のとおり未確認。
0x100000 (1 M バイト目) にしたのは、20K のビットストリーム (約 577 キロバイト、8-12) が先頭に置かれていても重ならないため。

## SCK と MOSI・MISO に見えるはずの波形

シミュレーションの変わり目の時刻を写した。0x9F の命令の CS の立ち下がりを 0 s とし、命令の 1 バイトと、返ってくる最初の 1 バイトを見る。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/logic/06-spi-flash-read.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 0x9F を送ると、次の 8 クロックで 0xEF が返る (モデルの値)
device: generic
time: 300ns/div
start: -300ns
signals:
  CS: edges -300ns=1 0ns=0
  SCK: edges -300ns=0 148ns=1 222ns=0 296ns=1 370ns=0 444ns=1 519ns=0 593ns=1 667ns=0 741ns=1 815ns=0 889ns=1 963ns=0 1037ns=1 1111ns=0 1185ns=1 1259ns=0 1482ns=1 1556ns=0 1630ns=1 1704ns=0 1778ns=1 1852ns=0 1926ns=1 2000ns=0 2074ns=1 2148ns=0 2222ns=1 2296ns=0 2370ns=1 2445ns=0 2519ns=1 2593ns=0
  MOSI: edges -300ns=1 222ns=0 519ns=1 1407ns=0
  MISO: edges -300ns=1 1852ns=0 2000ns=1 2593ns=0
cursors: [148ns, 296ns]
```

</details>

- MOSI は 0x9F = 1001 1111 を上のビットから出す。SCK の立ち上がり (148 ns から 148 ns ごと) の所で 1・0・0・1・1・1・1・1 と読める
- MISO は 2 バイト目の 8 クロックで 0xEF = 1110 1111 (20K のモデルの値)。フラッシュは SCK の立ち下がりで次のビットを出し、FPGA は次の立ち上がりの直前に読む。
  2593 ns の立ち下がりは、ID の 2 バイト目 (0x40) の頭の 0
- 1 バイト目と 2 バイト目の間 (1259 ns から 1482 ns) は、SCK の L が 3 クロックぶん長い。`flash_read` が次のバイトを頼むまでの時間
- X1 から X2 が SCK の 1 周期 148 ns (6.75 MHz)
- このあと 0xEF を UART で送る 86.8 µs の間、SCK は止まる。図の窓 (3 µs) には入らない

## 電池で動かす

図3 は、書き込んだあとの Tang Nano 20K を単 3 電池 3 本 (4.5 V) で動かす配線。読んだ値は USB シリアルで PC へ送るので、PC で読むあいだは USB をつないだままにする (D<sub>1</sub> があるので電池をつないだままでもよい)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/06-spi-flash-read-1.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 Tang Nano 20K を単 3 電池 3 本で動かす
board: full
parts:
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  U1: tang-nano-20k @ b10 onboard=S1,LED
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t10 -- a10 red
  - -t11 -- a11 black
```

</details>

- 電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`c1` がアノード、帯の側のカソードが `c5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (並び 40、10 列) へ赤の線を下ろす。
  電池の − は上の − レールへ、ボードの `GND` (並び 39、11 列) も − レールへ
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- ボードは 10 列から挿し、左の 1〜9 列を電池と D<sub>1</sub> に空ける。USB-C のケーブルは書き込みのとき (図の左) だけ要る
- 図にはボードの上の S1 (読み直すボタン) と LED (15 番ピンは左端の 1 個) だけを描いた
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない** (8-3)。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、ブレッドボードの範囲 (1 穴 200 mA・全体 500 mA) に収まる

### Tang Nano 9K で組むとき

<details><summary>9K のフラッシュ・ピンの表・最上位と制約・打ち方と結果・実体配線図 (図4)</summary>

Tang Nano 9K (8-2) には **32 Mbit (4 M バイト) の SPI フラッシュ**が載っている。つながるピンは 20K と同じ 59〜62 番で、`flash_read` と `spi_byte` は 1 行も変えない。
替わるのは最上位と制約ファイルだけ (置き場は `sim/06-spi-flash-read-top.v` の `top` と `sim/06-spi-flash-read.cst`)。

| 信号 | 20K のピン | 9K のピン |
| --- | --- | --- |
| `flash_clk`・`flash_cs_n`・`flash_mosi`・`flash_miso` | 59・60・61・62 | 59・60・61・62 (同じ) |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| 読み直すボタン | 88 (`btn`。押すと 1) | 4 (`rst_n`。押すと 0) |
| `txd` (ボードの USB シリアル。図1 の txd) | 69 | 17 |
| 送り終えた LED (`fin_n`。0 で点く) | 15 | 10 |

- 9K のフラッシュの型番も**未確認**。Sipeed のページには型番が無く、Sipeed の例 (TangNano-9K-example の `picotiny/sim/P25Q32H.v`、Puya P25Q32H のモデル) の名前が手がかりになるだけである。
  命令の番号と起きるまでの 30 µs は、このモデルの `RES`・`RDID`・`READ1X`・`tRES1` から取った
- 同じモデルでは、ID の 3 バイトは 0x85・0x60・0x16。容量の 0x16 は 2 の 22 乗バイト = 4 M バイト = 32 Mbit を表す。9K の試験では、モデルにこの ID と `Hello, Tang 9K!` と改行の 16 字を置いた
- 9K のピンの番号は Sipeed の例 (`picotiny/project/picotiny.cst` の `flash_clk`・`flash_csb`・`flash_mosi`・`flash_miso`) と同じ。
  Gowin のピンの表 (UG803) でも MCLK・MCS_N・MO・MI
- 9K のブロック RAM は 468 kbit (8-11)

9K の最上位は、リセットを `(por != 4'd15) || !rst_n` にする (ボタンが押すと 0 のため)。ほかは `top_20k` と同じ。9K の制約ファイルは次のとおり。

```text
IO_LOC "clk" 52;
IO_PORT "clk" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "rst_n" 4;
IO_PORT "rst_n" PULL_MODE=UP;
IO_LOC "flash_clk" 59;
IO_PORT "flash_clk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "flash_cs_n" 60;
IO_PORT "flash_cs_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "flash_mosi" 61;
IO_PORT "flash_mosi" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "flash_miso" 62;
IO_PORT "flash_miso" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "txd" 17;
IO_PORT "txd" IO_TYPE=LVCMOS33 PULL_MODE=UP;
IO_LOC "fin_n" 10;
IO_PORT "fin_n" PULL_MODE=UP DRIVE=8;
```

9K の合成から書き込みまでは、機種の名前を替えて打つ。

```bash
# WSL2 の bash
yosys -p "read_verilog top.v flash_read.v spi_byte.v uart_tx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C --mspi_as_gpio -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

- GW1NR-9 は FPGA の中にもフラッシュを持つ (Gowin のデータシート DS117)。openFPGALoader のボードの表も Tang Nano 9K を「Flash: IF/EF」(内蔵と外付け) と書く。
  ビットストリームを内蔵の側に置けば、外付けの 32 Mbit はまるごとデータに使えるはずだが、どちらに書かれるかは 8-12 のとおり**未確認**
- 9K でも `--mspi_as_gpio` を付けなくても `.fs` はでき、付けた物と付けない物は同じ大きさ (2,069,362 バイト) で、中身が 8 バイト違った
- 使った量は 20K と同じ LUT4 226・ALU 62・DFF 101・IOB 8 (nextpnr の数え方)。最高の周波数は 110.12 MHz (27 MHz で PASS)
- データは `printf 'Hello, Tang 9K!\n' > data.bin` を `openFPGALoader -b tangnano9k --external-flash -o 0x100000 data.bin` で書く (**未実行**)。
  9K のビットストリーム (約 258 キロバイト、8-12) とも重ならない
- 9K の ID の命令の答えは、モデルでは 0x85 = 1000 0101 (図2 の MISO の形が 20K と違う)

図4 は、9K を電池で動かす配線。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/06-spi-flash-read-2.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図4 Tang Nano 9K を単 3 電池 3 本で動かす
board: full
parts:
  BAT:
    type: device
    at: top
    label: 電池 4.5V (単3×3)
    pins: ["+", "-"]
  U1: tang-nano-9k @ b10
  W1:
    type: usb-cable
    from: U1.USB
  D1: schottky c1 c5 1N5819 cap=above
wires:
  - BAT.+ -- a1 red
  - BAT.- -- -t3 black
  - a5 -- +t5 red
  - +t27 -- a27 red
  - -t32 -- a32 black
```

</details>

- 電池の + は 1 列 (`a1`) へ入れ、ショットキーダイオード D<sub>1</sub> (1N5819。`c1` がアノード、帯の側のカソードが `c5`) を通して
  上の + レール (`a5` から) へ。+ レールからボードの `5V` (並び 31、27 列) へ赤の線を下ろす。
  電池の − は上の − レールへ、ボードの `GND` (並び 26、32 列) も − レールへ
- **D<sub>1</sub> は、USB のケーブルと電池を同時につないだとき、USB の 5 V が電池へ流れ込むのを止める** (01-circuits 11-11 で Pico 2 の VSYS に入れたのと同じ考え)。
  電池の 4.5 V は D<sub>1</sub> で 0.3 V ほど下がり、`5V` には約 4.2 V が入る (計算値)。USB をつなぐと USB の 5 V のほうが高いので、ボードは USB から電気を取る
- ボードは 10 列から挿し、左の 1〜9 列を電池と D<sub>1</sub> に空ける。USB-C のケーブルは書き込みのとき (図の左) だけ要る
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない** (ボードの回路図を読めていない)。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、ブレッドボードの範囲 (1 穴 200 mA・全体 500 mA) に収まる

</details>

## 見るべき値

シミュレーションの値に、実機で FPGA の中から読めた値を添えた (2026-12-17、下の「実機での結果」)。

| 見る所 | シミュレーション | 実機 (20K) |
| --- | --- | --- |
| PC に届くバイト数 | 19 | 19 |
| ID の 3 バイト | EF 40 17 (モデルに置いた W25Q64 の値) | 0B 40 17 (XT25F64B。石が違えば 1 バイト目が違う) |
| 0x100000 からの 16 バイト | `Hello, Tang 20K!` (モデルに置いた値) | FF が 16 個 (何も書いていない番地) |
| SCK の周期 | 148.15 ns (6.750 MHz) | 4 クロック (27 MHz なら同じ) |
| 0xAB から次の命令まで | 100.1 µs | — |
| 読み出しの命令の CS = 0 の長さ | 1.33 ms (16 バイト。UART の 15 バイトぶんの待ちを含む) | — |
| リセットから送り終えるまで | 2.81 ms | — |
| 使った量 | LUT4 226・ALU 62・DFF 101・IOB 8 (nextpnr の数え方) | — |

ID が FF FF FF か 00 00 00 なら、フラッシュが答えていない。ピンの番号、MISO と MOSI の取り違え、`--mspi_as_gpio` の付け忘れを順に疑う。
ID の 3 バイト目が 0x17 でなければ、容量が 64 Mbit でない石である (3 バイト目の読み方は石のデータシートで確かめる)。

## 実機での結果

2026-12-17 に、Tang Nano 20K で自動の実機テスト ([`tests/fpga-hw/`](../../tests/fpga-hw/README.md)、`npm run fpga:hw -- 15-6`) を走らせ、3 回とも合格した。
外の部品は要らず、フラッシュには書かない。期待する値は、先に PC の openFPGALoader が同じ番地を読んだ物である。`flash_read` を通らない道 (JTAG) で読むので、同じ間違いをしない。

本文の `top_20k` と、`ADDR` と `N` だけを替えた `flash_read` を 6 個並べ、1 つずつ動かした。

| 読む番地 | バイト数 | 本文の回路 | 番地の送り方を壊した回路 |
| --- | --- | --- | --- |
| 0x100000 (本文の既定) | 16 | 合った (全部 FF) | **合ってしまった** |
| 0x000000 | 251 | 合った (FF が 22 個のあと、ビットストリームの頭 `A5 C3`) | 合ってしまった |
| 0x03C5A6・0x0C3A59 | 251 ずつ | 合った | **違った** |
| 0x13C5A6・0x23C5A6・0x43C5A6 | 16 ずつ | 合った (全部 FF) | 合ってしまった |

壊した回路は、番地の一番上のバイトの代わりに一番下のバイトを送る。

- **0xFF ばかりの番地を読んでも、番地の間違いは見つからない。** 本文の既定の番地だけだと、23 本の番地のどれが 0 や 1 に固まっていても答えは FF のままで、1 つも見つけられない
- 下の 2 つの番地を足すと、ビット 0〜19 の間違いが見つかる。`0x13C5A6` などの 3 つは、**FF が返るはず**の番地。上の 3 本 (ビット 20〜22) のどれかが落ちていれば、代わりに 0x03C5A6 の中身が見える
- ピンへ出した命令は、0xAB・0x9F・0x03 が 7 回ずつで、ほかは 0 回。フラッシュ 8 M バイト全部を試験の前後に読み比べ、1 バイトも変わっていなかった

確かめていない物: フラッシュへの書き込み、SCK をもっと速くしたときの上限、寝ているフラッシュを 0xAB で起こす所 (試験の前に openFPGALoader が読むので、初めから起きている)、押しボタンと LED、電池、9K。

## シミュレーションでの確かめ

Icarus Verilog 12.0 と Verilator 5.042 で走らせた。合成は Yosys 0.70+16、配置配線は nextpnr-himbaechel 0.11.1-179、ビットストリームは gowin_pack (Apicula 0.37.dev29)。
置き場は `sim/06-spi-flash-read-spi-byte.v`・`sim/06-spi-flash-read.v` と、20K の `sim/06-spi-flash-read-top-20k.v`・`sim/06-spi-flash-read-20k.cst`、
9K の `sim/06-spi-flash-read-top.v`・`sim/06-spi-flash-read.cst`。試験は `sim/06-spi-flash-read-model.v` (0xAB で起き、0x9F と 0x03 に答える自作のフラッシュのモデル。ID と中身は `parameter`) と、
`sim/06-spi-flash-read-20k-tb.v`・`sim/06-spi-flash-read-tb.v` (UART を PC の代わりに受けて期待の 19 バイトと比べる。20K と 9K)。
`uart_tx` は 7-1 の原本 (`06-fpga/07-serial/sim/01-uart-tx.v`)。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`top_20k`、`-Wall`) | (記載なし) | 警告 0 件 (`DECLFILENAME` を外して見た) | 合った |
| 20K の届くバイト | 19 バイト。EF 40 17 と `Hello, Tang 20K!` | 19 バイト、違い 0 | 合った |
| 20K のモデルが受けた命令 | 0xAB・0x9F・0x03 を 1 回ずつ | 1 回ずつ、ほかの命令 0 回 | 合った |
| SCK | 148.15 ns (6.750 MHz) | 同じ (20K・9K) | 合った |
| 0xAB のあとの待ち | 100.1 µs | 100.1 µs | 合った |
| 読み出しの CS = 0 | 1.33 ms | 1.33 ms | 合った |
| 送り終えるまで | 2.81 ms | 2.81 ms (20K・9K) | 合った |
| 図2 の MISO の変わり目 | 1852 ns・2000 ns・2593 ns | 20K の試験の VCD から写した | 合った |
| 20K の合成 (`-family gw2a`) | (記載なし) | LUT 164・MUX2_LUT 54・ALU 50・DFF 101 (DFF 9・DFFE 4・DFFR 3・DFFRE 74・DFFSE 11) | — |
| 20K の nextpnr (`GW2AR-LV18QN88C8/I7`) | LUT4 226・ALU 62・DFF 101・IOB 8 | 同じ (LUT4 226 / 20,736、IOB 8 / 66) | 合った |
| 20K の最高の周波数 | (記載なし) | 234.96 MHz (27 MHz で PASS。配置のたびに動く) | — |
| 20K の `gowin_pack --mspi_as_gpio` | `.fs` ができ、付けない物と 14 バイト違う | 4,618,824 バイト、違い 14 バイト | 合った |
| 9K の届くバイト | 19 バイト。85 60 16 と `Hello, Tang 9K!\n` | 19 バイト、違い 0 | 合った |
| 9K のモデルが受けた命令 | 0xAB・0x9F・0x03 を 1 回ずつ | 1 回ずつ、ほかの命令 0 回 | 合った |
| 9K の nextpnr の使用量 | LUT4 226・ALU 62・DFF 101・IOB 8 | 同じ | 合った |
| 9K の最高の周波数 | 110.12 MHz | 110.12 MHz (27 MHz で PASS。配置のたびに動く) | 合った |
| 9K の `gowin_pack --mspi_as_gpio` | `.fs` ができ、付けない物と 8 バイト違う | 2,069,362 バイト、違い 8 バイト | 合った |

モデルは自作で、実物のフラッシュの時間の決まり (CS を上げておく最短の時間、SCK の上限、出力の遅れ) は見ていない。
実物の ID と中身は「実機での結果」で確かめた。確かめていないのは、フラッシュへデータを書く打ち方と 9K の実機。

## 出典

自作。`spi_byte` は 7-4 の `spi_master` を元にした。

- 20K のフラッシュの容量 (64 Mbit)・外付けのフラッシュに置くこと: Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 20K のフラッシュのピン (59〜62 番) と `use_mspi_as_gpio`: LiteX の [sipeed_tang_nano_20k.py (platforms)](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/platforms/sipeed_tang_nano_20k.py)、
  石の名前 (XT25F64B): 同じく [sipeed_tang_nano_20k.py (targets)](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/targets/sipeed_tang_nano_20k.py)。
  ピンの名前 (MCLK・MCS_N・MO・MI): Apicula の GW2A-18C のデータ (`apycula/GW2A-18C.msgpack.xz` の `pinout`、手元の OSS CAD Suite に入っている物)
- 20K で読んだ石の名前 (Winbond W25Q64): 20K に書き込んだ人の記録 ([MiSTeryNano の INSTALLATION_LINUX.md](https://github.com/MiSTle-Dev/MiSTeryNano/blob/main/INSTALLATION_LINUX.md))。
  ID 0x0B・0x40・0x17 の石の名前: flashrom の [flashchips.h](https://github.com/flashrom/flashrom/blob/main/include/flashchips.h) (`XTX_ID`・`XTX_XT25F64B`)。
  W25Q64 の ID と命令の番号: openFPGALoader の [spiFlashdb.hpp](https://github.com/trabucayre/openFPGALoader/blob/master/src/spiFlashdb.hpp) と [spiFlash.cpp](https://github.com/trabucayre/openFPGALoader/blob/master/src/spiFlash.cpp)
- 9K のフラッシュのピン (59〜62 番): Sipeed の [TangNano-9K-example の picotiny.cst](https://github.com/sipeed/TangNano-9K-example/blob/main/picotiny/project/picotiny.cst)、
  ピンの名前 (MCLK・MCS_N・MO・MI): Gowin の [UG803 (GW1NR-9 のピンの表)](https://cdn.gowinsemi.com.cn/UG803E.pdf)
- 命令 (0xAB・0x9F・0x03)・9K の ID の値・起きるまでの 30 µs: 同じ例の [P25Q32H.v](https://github.com/sipeed/TangNano-9K-example/blob/main/picotiny/sim/P25Q32H.v) (Puya のフラッシュのモデル) と
  [spimemio_puya.v](https://github.com/sipeed/TangNano-9K-example/blob/main/picotiny/hw/spimemio_puya.v)
- `--mspi_as_gpio`: Apicula の wiki の [gowin_pack](https://github.com/YosysHQ/apicula/wiki/gowin_pack)
- 9K の内蔵のフラッシュ: Gowin の [DS117 (GW1NR のデータシート)](https://cdn.gowinsemi.com.cn/DS117E.pdf)、
  ボードの表: openFPGALoader の [boards.yml](https://github.com/trabucayre/openFPGALoader/blob/master/doc/boards.yml)
- 9K のフラッシュの容量 (32 Mbit): Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
