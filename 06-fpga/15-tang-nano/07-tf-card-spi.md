---
book: fpga
chapter: 15
id: 15-7
title: TF カードを SPI モードで読む — 初期化と 1 ブロック 512 バイト
tier: 200
source: 自作
board: BB
device: FPGA
hwtest: 2026-12-17
---

# 15-7 TF カードを SPI モードで読む — 初期化と 1 ブロック 512 バイト

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、自作のカードのモデルをつないだ PC のシミュレーションで
> 届くバイトを確かめ、合成・配置配線・ビットストリーム作りまで手元の PC で通した。書き込みと、実物のカードの答えは確かめていない。
> 「見るべき値」はシミュレーションの値と計算値。

Tang Nano 20K には TF カード (microSD) の受け口がある。SD カードは、専用の速い通信のほかに **SPI モード**を持っていて、
7-4 と同じ 4 本の線で読み書きできる。この題では、カードを SPI モードで**初期化**し、**先頭のブロック (ブロック 0) の 512 バイト**を読む。
読んだ中身のうち頭の 16 バイトと末尾の 2 バイトを、カードの答えと一緒にボードの USB シリアル (8-26) で PC へ送る。
Tang Nano 9K で組むときは、題の終わりの「Tang Nano 9K で組むとき」を開く (8-2)。

カードには何も書かない。読むだけなので、中身の入ったカードを挿しても壊さない (それでも、消えて困るカードは使わない)。

Analog Discovery 3 は入れない。受け口の線はボードの上で FPGA につながっていて、**SPI モードで使う 4 本 (CLK・CMD・DAT0・DAT3) はヘッダに出ていない。**
ヘッダに出ているのは、SPI モードでは使わない DAT1 (`IO85`、ヘッダの並び 04) と DAT2 (`IO80`、並び 37) の 2 本だけで、カードのために配線する物は無い。
回路図も描かない (ヘッダにつなぐ部品が無い)。カードを挿している間は、`IO85` と `IO80` をほかの配線に使わない (使うとカードの線も一緒に動く)。
実体配線図は、ボードを電池で動かす配線 (図3) だけを描く。
画面の図は、シミュレーションの変わり目の時刻から描いた (図2)。1 バイトの送受は 15-6 の `spi_byte` をそのまま使う。

## 線と命令の形

| FPGA のピン | SPI の名前 | カードの端子の名前 | 向き |
| --- | --- | --- | --- |
| 83 番 | SCLK | CLK | FPGA → カード |
| 82 番 | MOSI | CMD | FPGA → カード |
| 84 番 | MISO | DAT0 | カード → FPGA。プルアップが要る |
| 81 番 | CS | DAT3 | FPGA → カード |
| 85 番 (ヘッダの並び 04) | — | DAT1 | SPI モードでは使わない |
| 80 番 (ヘッダの並び 37) | — | DAT2 | SPI モードでは使わない |

- ピンの番号は Sipeed の 20K の例 (TangNano-20K-example の `nestang/src/nestang.cst` の `sd_clk`・`sd_cmd`・`sd_dat0`〜`sd_dat3`) と、
  LiteX の 20K の設定 (`spisdcard` と `sdcard`) の両方で同じだった
- 9K ではピンの番号が違う (9K の小節)

SPI はモード 0。**命令は 6 バイト**で、CS を 0 にして送る。

| バイト | 中身 |
| --- | --- |
| 1 | `01` の 2 ビットと、命令の番号 6 ビット。CMD0 なら 0x40、CMD17 なら 0x40 + 17 = 0x51 |
| 2〜5 | 引数の 32 ビット (上位から) |
| 6 | CRC7 の 7 ビットと、終わりの 1 |

- カードは命令を受けると、0〜8 バイトの間をあけて **R1** (1 バイト) を返す。待つ間、MISO は 1 のまま (0xFF) なので、
  **最上位ビットが 0 のバイト**が来たらそれが R1 である。FPGA は 0xFF を送りながら読む
- R1 の最下位ビットは「初期化の途中」(1 = 途中)。0x01 は「途中で、エラーなし」、0x00 は「初期化が済んだ、エラーなし」。ビット 2 (0x04) は「知らない命令」
- 命令によっては R1 のあとに 4 バイトが続く (CMD8 の R7、CMD58 の R3)

## 初期化の順

カードは電源を入れた直後は SPI モードではない。次の順で SPI モードに入れ、初期化が済むのを待つ。

| 順 | 送る物 | 6 バイト | カードの答え | 何をしているか |
| --- | --- | --- | --- | --- |
| 0 | CS = 1・MOSI = 1 のままクロックを 74 個以上 | (0xFF を 10 バイト = 80 個) | なし | 電源から 1 ms 以上待ってから。カードが命令を受けられるようになる |
| 1 | CMD0 | 40 00 00 00 00 95 | R1 = 01 | リセット。CS = 0 で受けると SPI モードに入る |
| 2 | CMD8 | 48 00 00 01 AA 87 | R1 = 01、続けて 00 00 01 AA | 電圧 (2.7〜3.6 V) と合言葉 0xAA。同じ値が返れば新しい規格 (Ver.2 以降) のカード |
| 3 | CMD55 | 77 00 00 00 00 65 | R1 = 01 | 「次は ACMD」の前置き |
| 4 | ACMD41 | 69 40 00 00 00 77 | R1 = 01 (まだ) か 00 (済んだ) | 初期化を始める。引数のビット 30 (HCS) は「大容量のカードも受ける」。**00 が返るまで 3・4 をくり返す** |
| 5 | CMD58 | 7A 00 00 00 00 FD | R1 = 00、続けて OCR の 4 バイト | OCR のビット 30 (CCS) が 1 なら大容量 (SDHC・SDXC) |

- **初期化の間、SCK は 100〜400 kHz** にする。この題は 27 MHz ÷ 68 = **397 kHz** を最後まで使う (初期化のあとは上げてよいが、この題では上げない)
- CMD8 に R1 = 05 (知らない命令) を返すカードは古い規格 (Ver.1) か MMC で、初期化の順が違う。この題は対象外にして、エラーの LED を点ける
- SPI モードに入ったカードは CRC を確かめないが、**CMD0 と CMD8 だけは正しい CRC が要る** (CMD0 の時点ではまだ SPI モードでないため)。
  ほかの命令にも正しい値を入れておいた

### CRC7

CRC7 は、命令の頭の 5 バイト (40 ビット) を多項式 x⁷ + x³ + 1 で割った余りの 7 ビット。上のビットから 1 ビットずつ、次のように進める。

```python
def crc7(data):                     # data は頭の 5 バイト
    c = 0
    for byte in data:
        for i in range(7, -1, -1):
            feedback = ((c >> 6) & 1) ^ ((byte >> i) & 1)
            c = (c << 1) & 0x7F
            if feedback:
                c ^= 0x09           # x^3 + 1
    return (c << 1) | 1             # 終わりの 1 を足して 6 バイト目にする
```

この式で CMD0 は 0x95、CMD8 (引数 0x1AA) は 0x87 になり、広く使われている値と合う。命令は 6 つで引数も決まっているので、
回路の中では計算せず、表の 6 バイト目に計算した値を書いておく。

## ブロックを読む

**CMD17** (51、引数 = ブロックの番号、55) が 1 ブロックの読み出し。答えは次の順で来る。

1. R1 = 00
2. 0xFF が何バイトか (カードが中身を用意する間)
3. **データの印 0xFE**
4. 中身の 512 バイト
5. CRC16 の 2 バイト (要らなくても読む)

- 大容量のカードは引数がブロックの番号、古い小容量のカード (CCS = 0) はバイトの番地。**ブロック 0 はどちらでも引数 0** なので、この題では区別しない
- ブロック 0 は、ふつう MBR (区画の表) か FAT のブートセクタで、**末尾の 2 バイトが 0x55 0xAA** になる。読めたかどうかの目印に使う
- CS を 1 に戻したあと、0xFF をもう 1 バイト送る。カードが MISO を放すのに、クロックが要るため

## つなぎ方

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/plantuml/07-tf-card-spi.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
left to right direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}
title 図1 sd_read が命令の順を決め、カードの答えとブロックの一部を UART へ渡す

rectangle "TF カード\n(SPI モード)" as F #E8F0FE
rectangle "spi_byte (15-6)\nHALF = 34 (397 kHz)" as S #E6F4EA
rectangle "sd_read\nstep = どの命令か\nmode = 何のバイトか" as C #FFF8E1
rectangle "uart_tx (7-1)\n115 200 bps" as U #E6F4EA
rectangle "PC\n(ボードの USB シリアル)" as PC
rectangle "LED 15 番: 読めた\nLED 16 番: エラー" as LED

C --> S : 送るバイト・start
S --> C : 読んだバイト・done
S --> F : SCLK (83)・MOSI (82)
F --> S : MISO (84)
C --> F : CS (81)
C --> U : 答えと中身
U --> PC : txd (69)
C --> LED
@enduml
```

</details>

PC へ送るのは **32 バイト**。15-6 と同じく、UART が空くまで次の SCK を出さずに待つ。

| 順 | バイト数 | 中身 | モデルでの値 |
| --- | --- | --- | --- |
| 1 | 1 | CMD0 の R1 | 01 |
| 2 | 5 | CMD8 の R1 と 4 バイト | 01 00 00 01 AA |
| 3 | 1 | ACMD41 の最後の R1 (くり返しの途中の 01 は送らない) | 00 |
| 4 | 5 | CMD58 の R1 と OCR | 00 C0 FF 80 00 |
| 5 | 1 | CMD17 の R1 | 00 |
| 6 | 1 | データの印 | FE |
| 7 | 16 | ブロック 0 の頭の 16 バイト | `TF card block 0!` |
| 8 | 2 | ブロック 0 の末尾 (510・511 バイト目) | 55 AA |

途中でカードが期待と違う答えをしたら、そこで止まってエラーの LED を点ける。**届いたバイト数で、どの命令で止まったかが分かる。**

## Verilog

`sd_read.v` は、1 バイトを送受するたびに `mode` (いま何のバイトか) で扱いを決める。全文は `sim/07-tf-card-spi.v` にあり、ここには命令の表と、命令の終わりで次を決める所を写す。

```verilog
    function [47:0] frame(input [2:0] s);
        case (s)
            C_CMD0:   frame = 48'h40_00000000_95;   // リセット。SPI モードに入れる
            C_CMD8:   frame = 48'h48_000001AA_87;   // 電圧 (2.7〜3.6 V) と合言葉 0xAA
            C_CMD55:  frame = 48'h77_00000000_65;   // 次は ACMD、の前置き
            C_ACMD41: frame = 48'h69_40000000_77;   // 初期化を始める。HCS = 1 (大容量を受ける)
            C_CMD58:  frame = 48'h7A_00000000_FD;   // OCR を読む
            default:  frame = 48'h51_00000000_55;   // CMD17: ブロック 0 を読む
        endcase
    endfunction

    wire [47:0] fr  = frame(step);
    wire [7:0]  txb = (mode == M_CMD) ? fr[47 - 8 * cnt[2:0] -: 8] : 8'hFF;   // 命令のほかは 0xFF を送る

    // (中略) 送受した 1 バイトの扱い。mode ごと
                        M_RESP:                           // 最上位が 0 のバイトが R1。それまでは 0xFF
                            if (!rx[7]) begin
                                r1  <= rx;
                                cnt <= 13'd0;
                                // くり返しの途中 (CMD55 と、まだ 0x01 の ACMD41) は PC へ送らない
                                if (step != C_CMD55 && !(step == C_ACMD41 && rx != 8'h00)) begin
                                    tx_data  <= rx;
                                    tx_start <= 1'b1;
                                end
                                if (extra != 3'd0)                        mode <= M_EXTRA;
                                else if (step == C_CMD17 && rx == 8'h00)  mode <= M_TOKEN;
                                else begin
                                    cs_n <= 1'b1;
                                    mode <= M_END;
                                end
                            end else if (cnt == 13'd8) state <= S_ERR;    // 8 バイト待っても答えが無い
    // (中略)
                        default: begin                    // M_END: CS = 1 で 0xFF を 1 バイト送り終えた。次を決める
                            cs_n <= 1'b0;
                            mode <= M_CMD;
                            cnt  <= 13'd0;
                            case (step)
                                C_CMD0:   if (r1 == 8'h01) step <= C_CMD8;  else state <= S_ERR;
                                C_CMD8:   if (r1 == 8'h01) step <= C_CMD55; else state <= S_ERR;
                                C_CMD55:  step <= C_ACMD41;
                                C_ACMD41:
                                    if (r1 == 8'h00) step <= C_CMD58;
                                    else if (r1 == 8'h01 && tries != RETRY[11:0]) begin
                                        tries <= tries + 12'd1;
                                        step  <= C_CMD55;
                                    end else state <= S_ERR;
                                C_CMD58:  if (r1 == 8'h00) step <= C_CMD17; else state <= S_ERR;
                                default:  state <= (r1 == 8'h00) ? S_FIN : S_ERR;
                            endcase
                        end
```

- `mode` は 7 つ: `M_DUMMY` (最初の 80 クロック)・`M_CMD` (命令の 6 バイト)・`M_RESP` (R1 を待つ)・`M_EXTRA` (続きの 4 バイト)・
  `M_TOKEN` (0xFE を待つ)・`M_DATA` (512 + 2 バイト)・`M_END` (CS を上げて 1 バイト)
- ACMD41 のくり返しは 4095 回まで。CMD55 と ACMD41 の 1 組が 365 µs (シミュレーション) なので、1.5 秒待って済まなければエラーにする (計算値)
- 最上位 `top_20k` (`sim/07-tf-card-spi-top-20k.v`) は 15-6 と同じ形。ボタン S1 (88 番ピン、押すと 1) を離すたびに初期化からやり直す。
  LED は 15 番 (読めた) と 16 番 (エラー)、USB シリアルの `txd` は 69 番 (8-25・8-26)

制約ファイル (`sim/07-tf-card-spi-20k.cst`) のカードの 4 本は次のとおり。MISO にはプルアップを付ける (プルアップが無いと初期化に失敗するカードがある)。

```text
IO_LOC "tf_sclk" 83;
IO_PORT "tf_sclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "tf_mosi" 82;
IO_PORT "tf_mosi" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "tf_cs_n" 81;
IO_PORT "tf_cs_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "tf_miso" 84;
IO_PORT "tf_miso" IO_TYPE=LVCMOS33 PULL_MODE=UP;
```

- Sipeed の 20K の例は 6 本とも `PULL_MODE=NONE` にしている。ボードの上にプルアップの抵抗があるのかは確かめていない (回路図を開けなかった)。
  FPGA の中のプルアップを付けても害は無いので、この題は付けておく

## 動かす

合成から書き込みまでは 8-25 の「4 手の打ち方」と同じ (15-6 の `--mspi_as_gpio` は要らない)。

```bash
# WSL2 の bash
yosys -p "read_verilog top_20k.v sd_read.v spi_byte.v uart_tx.v; synth_gowin -family gw2a -top top_20k -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW2AR-LV18QN88C8/I7 --vopt family=GW2A-18C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW2A-18C -o top.fs pnr.json
openFPGALoader -b tangnano20k top.fs
```

書き込み (4 行目) は**未実行**。カードを挿し、PC でポートを開いてから、ボードのボタン S1 (88 番ピン) を押して離す。

```python
import serial

with serial.Serial("/dev/ttyUSB1", 115200, timeout=5) as port:
    data = port.read(32)
print(len(data), "バイト:", data.hex(" "))
if len(data) == 32:
    print("頭の 16 バイト:", data[14:30], " 末尾:", data[30:].hex(" "))
```

## SCK と MOSI・MISO に見えるはずの波形

シミュレーションの変わり目の時刻を写した。最初の命令 (CMD0) の CS の立ち下がりを 0 s とした。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/logic/07-tf-card-spi.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図2 CMD0 の 6 バイトを送り、0xFF を 1 バイトおいて R1 = 0x01 が返る
device: generic
time: 20us/div
start: -20us
signals:
  CS: edges -20us=1 0us=0 162.37us=1
  SCK: edges -20us=0 -18.96us=1 -17.70us=0 -16.44us=1 -15.19us=0 -13.93us=1 -12.67us=0 -11.41us=1 -10.15us=0 -8.89us=1 -7.63us=0 -6.37us=1 -5.11us=0 -3.85us=1 -2.59us=0 -1.33us=1 -0.07us=0 1.33us=1 2.59us=0 3.85us=1 5.11us=0 6.37us=1 7.63us=0 8.89us=1 10.15us=0 11.41us=1 12.67us=0 13.93us=1 15.19us=0 16.44us=1 17.70us=0 18.96us=1 20.22us=0 21.63us=1 22.89us=0 24.15us=1 25.41us=0 26.67us=1 27.93us=0 29.19us=1 30.45us=0 31.70us=1 32.96us=0 34.22us=1 35.48us=0 36.74us=1 38.00us=0 39.26us=1 40.52us=0 41.93us=1 43.19us=0 44.45us=1 45.70us=0 46.96us=1 48.22us=0 49.48us=1 50.74us=0 52.00us=1 53.26us=0 54.52us=1 55.78us=0 57.04us=1 58.30us=0 59.56us=1 60.82us=0 62.22us=1 63.48us=0 64.74us=1 66.00us=0 67.26us=1 68.52us=0 69.78us=1 71.04us=0 72.30us=1 73.56us=0 74.82us=1 76.08us=0 77.34us=1 78.59us=0 79.85us=1 81.11us=0 82.52us=1 83.78us=0 85.04us=1 86.30us=0 87.56us=1 88.82us=0 90.08us=1 91.34us=0 92.59us=1 93.85us=0 95.11us=1 96.37us=0 97.63us=1 98.89us=0 100.15us=1 101.41us=0 102.82us=1 104.08us=0 105.34us=1 106.60us=0 107.85us=1 109.11us=0 110.37us=1 111.63us=0 112.89us=1 114.15us=0 115.41us=1 116.67us=0 117.93us=1 119.19us=0 120.45us=1 121.71us=0 123.11us=1 124.37us=0 125.63us=1 126.89us=0 128.15us=1 129.41us=0 130.67us=1 131.93us=0 133.19us=1 134.45us=0 135.71us=1 136.97us=0 138.23us=1 139.49us=0 140.74us=1 142.00us=0 143.41us=1 144.67us=0 145.93us=1 147.19us=0 148.45us=1 149.71us=0 150.97us=1 152.23us=0 153.49us=1 154.74us=0 156.00us=1 157.26us=0 158.52us=1 159.78us=0 161.04us=1 162.30us=0
  MOSI: edges -20us=1 0.07us=0 2.59us=1 5.11us=0 101.56us=1 104.08us=0 109.11us=1 111.63us=0 114.15us=1 116.67us=0 119.19us=1
  MISO: edges -20us=1 142.00us=0 159.78us=1
cursors: [0us, 142us, 162.37us]
```

</details>

- 0 s より左は、CS = 1 のまま送る 80 個のクロックの最後の 8 個。MOSI は 1 のまま
- MOSI は 0x40 (0100 0000) の 1 が 2.59 µs (マイクロ秒) から 1 ビットぶん、そのあと引数の 0 が続き、101.56 µs から CRC の 0x95 (1001 0101)。そのあとは 0xFF
- MISO は 7 バイト目 (0xFF) のあと、**8 バイト目で 0000 0001** (142.00 µs から 7 ビットぶん 0、最後の 1 ビットが 1)。これが R1 = 0x01
- X1 が CS の立ち下がり、X2 が R1 の頭 (142.00 µs)、X3 が CS の立ち上がり (162.37 µs)。SCK の 1 周期は 2.52 µs (397 kHz) で、この図の目盛では 1 目盛に 8 個近く入る
- このあと R1 を UART で送る間 (86.8 µs)、SCK は止まる

## 電池で動かす

図3 は、書き込んだあとの Tang Nano 20K を単 3 電池 3 本 (4.5 V) で動かす配線。読んだ値は USB シリアルで PC へ送るので、PC で読むあいだは USB をつないだままにする (D<sub>1</sub> があるので電池をつないだままでもよい)。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/07-tf-card-spi-1.svg)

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
  U1: tang-nano-20k @ b10 onboard=TF,S1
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
- カードの受け口はボードの**裏**の USB-C の端にある (図の破線の「TF (裏)」。ブレッドボードに挿したままカードを抜き差しできるかは確かめていない)。押すボタンは S1
- カードのための線は無い。ヘッダの `IO85` (並び 04、13 列の下の段) と `IO80` (並び 37、13 列の上の段) にはカードの DAT1・DAT2 が来ているので、何も挿さない
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない** (8-3)。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、ブレッドボードの範囲 (1 穴 200 mA・全体 500 mA) に収まる

### Tang Nano 9K で組むとき

<details><summary>9K のピンの表・最上位と制約・打ち方と結果・実体配線図 (図4)</summary>

Tang Nano 9K (8-2) にも TF カードの受け口がある。`sd_read` と `spi_byte` は 1 行も変えず、替わるのは最上位と制約ファイルだけ
(置き場は `sim/07-tf-card-spi-top.v` の `top` と `sim/07-tf-card-spi.cst`)。

| 信号 | 20K のピン | 9K のピン |
| --- | --- | --- |
| `tf_sclk` (CLK) | 83 | 36 (ヘッダの並び 03、`IO36`) |
| `tf_mosi` (CMD) | 82 | 37 (ヘッダの並び 02、`IO37`) |
| `tf_miso` (DAT0) | 84 | 39 (ヘッダの並び 04、`IO39`) |
| `tf_cs_n` (DAT3) | 81 | 38 (ヘッダの並び 01、`IO38`) |
| `clk` (ボードの 27 MHz) | 4 | 52 |
| 読み直すボタン | 88 (S1、`btn`。押すと 1) | 4 (S1、`rst_n`。押すと 0) |
| `txd` (ボードの USB シリアル。図1 の txd) | 69 | 17 |
| 読めた LED・エラーの LED (0 で点く) | 15・16 | 10・11 |

- **9K では受け口の 4 本ともヘッダの並び 01〜04 にも出ている** (Sipeed のピン配置図)。カードを挿している間は、この 4 本をほかの配線に使わない
- 9K の最上位は、リセットを `(por != 4'd15) || !rst_n` にする (ボタンが押すと 0 のため)。ほかは `top_20k` と同じ

9K の制約ファイルのカードの 4 本は次のとおり (クロック 52・ボタン 4・`txd` 17・LED 10 と 11 は表のとおり)。

```text
IO_LOC "tf_sclk" 36;
IO_PORT "tf_sclk" IO_TYPE=LVCMOS33 DRIVE=8;
IO_LOC "tf_mosi" 37;
IO_PORT "tf_mosi" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "tf_cs_n" 38;
IO_PORT "tf_cs_n" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
IO_LOC "tf_miso" 39;
IO_PORT "tf_miso" IO_TYPE=LVCMOS33 PULL_MODE=UP;
```

9K の合成から書き込みまでは、8-4 と同じ 4 手。

```bash
# WSL2 の bash
yosys -p "read_verilog top.v sd_read.v spi_byte.v uart_tx.v; synth_gowin -top top -json top.json; stat"
nextpnr-himbaechel --json top.json --write pnr.json \
    --device GW1NR-LV9QN88PC6/I5 --vopt family=GW1N-9C \
    --vopt cst=top.cst --freq 27
gowin_pack -d GW1N-9C -o top.fs pnr.json
openFPGALoader -b tangnano9k top.fs
```

- 書き込み (4 行目) は**未実行**。PC でポートを開いてから、ボードのボタン S1 (4 番ピン) を押して離す
- 使った量は LUT4 391・ALU 94・DFF 142・IOB 9 (nextpnr の数え方)。20K (LUT4 442) より少ない。`sd_read` は同じなので、Yosys の GW1N と GW2A の割り当て方の違いと見られる (理由は調べていない)
- 届くバイト・時間・古いカードのモデルの答えは 20K と同じだった
- 9K の SCLK はヘッダの並び 03 にも出ているので、AD3 で SCK の周期を測れるはず (未確認)

図4 は、9K を電池で動かす配線。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/15-tang-nano/breadboard/07-tf-card-spi-2.svg)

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
  U1: tang-nano-9k @ b10 onboard=TF,S1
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
- カードの受け口はボードの**裏**の USB-C の端にある (図の破線の「TF (裏)」。ブレッドボードに挿したままカードを抜き差しできるかは確かめていない)。押すボタンは S1 (4 番ピン)
- **`5V` のピンから入れた電気でボードが動くか、4.2 V でボードの中の電源 (3.3 V ほか) が出るかは確かめていない** (ボードの回路図を読めていない)。
  動かないときは、ニッケル水素電池 4 本 (4.8 V) に替えるか、USB-C から給電する
- ブレッドボードを流れるのはボードの電流 (100 mA 前後の見込み。測っていない) だけで、ブレッドボードの範囲 (1 穴 200 mA・全体 500 mA) に収まる

</details>

## 見るべき値

シミュレーションの値と計算値。実機では測っていない。PC に届くバイトを読み、表に書き加える。

| 見る所 | シミュレーション・計算値 | 実機 (測って書く) |
| --- | --- | --- |
| PC に届くバイト数 | 32 | |
| CMD0 の R1 | 01 | |
| CMD8 の答え | 01 00 00 01 AA | |
| CMD58 の OCR | C0 FF 80 00 (モデルの値。先頭の C0 は「初期化が済んだ」と「大容量」) | カードで違う |
| データの印 | FE | |
| ブロック 0 の末尾 | 55 AA | |
| LED | 15 番が点き、16 番は消えたまま | |
| SCK の周期 | 2518.58 ns (397.05 kHz。27 MHz ÷ 68) | — (20K ではヘッダに出ていない) |
| CMD0 の CS = 0 の長さ | 162.37 µs (8 バイト) | — |
| リセットから読み終えるまで | 16.46 ms (ACMD41 が 3 回めで済むモデルで) | カードで違う |
| 使った量 | LUT4 442・ALU 94・DFF 142・IOB 9 (nextpnr の数え方) | — |

届いたバイトで、止まった所を読む。

| 届いた物 | 考えられること |
| --- | --- |
| 0 バイトで LED 16 番 | CMD0 に答えが無い。カードが挿さっていない、MISO と MOSI の取り違え、ピンの番号 |
| `01 05 FF FF FF FF` で LED 16 番 | CMD8 を知らない古いカード (対象外)。モデルを古いカードにして同じ並びになることを確かめた |
| 6 バイトで止まり、1.5 秒後に LED 16 番 | ACMD41 が済まない。くり返しの上限を越えた |
| 14 バイト (FE まで) の前で止まる | CMD17 の R1 が 00 でないか、0xFE が来ない |

実物のカードが ACMD41 を何回で済ませるかは、カードで違う (出典の資料は「数百 ms かかることがあり、大きいカードほど長い」と書く)。届くまでの時間を測って書き加える。

## シミュレーションでの確かめ

Icarus Verilog 12.0 と Verilator 5.042 で走らせた。合成は Yosys 0.70+16、配置配線は nextpnr-himbaechel 0.11.1-179、ビットストリームは gowin_pack (Apicula 0.37.dev29)。
置き場は `sim/07-tf-card-spi.v` と、20K の `sim/07-tf-card-spi-top-20k.v`・`sim/07-tf-card-spi-20k.cst`、9K の `sim/07-tf-card-spi-top.v`・`sim/07-tf-card-spi.cst`。
試験は `sim/07-tf-card-spi-model.v` と、`sim/07-tf-card-spi-20k-tb.v`・`sim/07-tf-card-spi-tb.v` (20K と 9K)。
`spi_byte` は 15-6 の原本 (`sim/06-spi-flash-read-spi-byte.v`)、`uart_tx` は 7-1 の原本。

カードのモデルは自作で、次のように答える: CS = 1 のクロックを 74 個もらうまでは黙る・命令ごとに CRC7 を自分で計算して比べ、違えば R1 = 0x09 を返す・
ACMD41 は引数の HCS が 1 のときだけ進み、3 回めで 00 を返す・CMD17 は 0xFF を 2 バイトおいて 0xFE と 512 バイトを返す。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`top_20k`、`-Wall`) | (記載なし) | 警告 0 件 (`DECLFILENAME` を外して見た) | 合った |
| CRC7 (Python の式) | CMD0 = 0x95、CMD8 = 0x87、CMD55 = 0x65、ACMD41 = 0x77、CMD58 = 0xFD、CMD17 = 0x55 | 同じ | 合った |
| 届くバイト | 32 バイト (表の並び) | 32 バイト、違い 0。`fin` = 1、`err` = 0 (20K・9K) | 合った |
| モデルが受けた命令 | CRC7 の違い 0 個 | 命令 10 個 (ACMD41 は 3 回)、CRC7 の違い 0 個 (20K・9K) | 合った |
| 最初の CS = 0 までのクロック | 80 個 | 80 個 | 合った |
| SCK | 2518.58 ns (397.05 kHz) | 同じ | 合った |
| CMD0 の R1 の頭・CS = 0 の長さ | 142.00 µs・162.37 µs | 同じ | 合った |
| 読み終えるまで | 16.46 ms | 16.46 ms (20K・9K) | 合った |
| 古いカードのモデル (`V1` = 1) | `01 05 FF FF FF FF` で `err` = 1 | 同じ (20K で回し直した) | 合った |
| 20K の合成 (`-family gw2a`) | (記載なし) | LUT 348・MUX2_LUT 137・ALU 76・DFF 142 (DFF 21・DFFE 4・DFFR 3・DFFRE 95・DFFSE 19) | — |
| 20K の nextpnr (`GW2AR-LV18QN88C8/I7`) | LUT4 442・ALU 94・DFF 142・IOB 9 | 同じ (LUT4 442 / 20,736、IOB 9 / 66) | 合った |
| 20K の最高の周波数 | (記載なし) | 184.43 MHz (27 MHz で PASS。配置のたびに動く) | — |
| 20K の `gowin_pack` | `.fs` ができる | 4,618,824 バイト | 合った |
| 9K の nextpnr の使用量 | LUT4 391・ALU 94・DFF 142・IOB 9 | 同じ | 合った |
| 9K の最高の周波数 | (記載なし) | 89.73 MHz (27 MHz で PASS。配置のたびに動く) | — |
| 9K の `gowin_pack` | `.fs` ができる | 2,069,362 バイト | 合った |

モデルと回路は同じ資料を読んで同じ人が書いたので、**資料の読み違いはこの試験では見つからない。** 実物のカードで確かめるまで、初期化の順は「資料のとおりに書いた」にとどまる。
確かめていない数: 書き込み、実物のカードの答えと時間 (どれも実機が要る)。

## 出典

自作。

- SPI モードの命令・初期化の順・R1・データの印・クロックの決まり: ChaN の [How to Use MMC/SDC](http://elm-chan.org/docs/mmc/mmc_e.html)。
  もとの規格は SD Association の Physical Layer Simplified Specification (この題では直に読んでいない)
- 20K の TF カードの受け口のピン (80〜85 番): Sipeed の [TangNano-20K-example の nestang.cst](https://github.com/sipeed/TangNano-20K-example/blob/main/nestang/src/nestang.cst) と、
  LiteX の [sipeed_tang_nano_20k.py](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/platforms/sipeed_tang_nano_20k.py) の `spisdcard`・`sdcard`。
  ヘッダに出ている 2 本 (`IO85`・`IO80`): 同じファイルの `_connectors` (J5・J6)
- 20K の仕様 (TF カードの受け口): Sipeed の [Tang Nano 20K のページ](https://wiki.sipeed.com/hardware/en/tang/tang-nano-20k/nano-20k.html)
- 9K の TF カードの受け口のピン (36〜39 番): Sipeed の wiki の [ピン配置図](https://github.com/sipeed/sipeed_wiki/blob/main/docs/hardware/zh/tang/Tang-Nano-9K/assets/clip_image010.webp) と、
  LiteX の [sipeed_tang_nano_9k.py](https://github.com/litex-hub/litex-boards/blob/master/litex_boards/platforms/sipeed_tang_nano_9k.py) の `spisdcard`
- 9K の仕様: Sipeed の [Tang Nano 9K のページ](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html)
