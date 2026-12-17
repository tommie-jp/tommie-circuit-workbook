---
book: fpga
chapter: 7
id: 7-8
title: SPI のスレーブ — 74HC595 を真似る
tier: 200
source: 自作
board: BB
device: PICO
hwtest: 2026-12-17
---

# 7-8 SPI のスレーブ — 74HC595 を真似る

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、PC のシミュレーションで
> SCK の速さを 1 kHz から 38 kHz まで変えて 258 字ずつ送った。Pico 2 への書き込みと、AD3 での測定はしていない。
> 「見るべき値」はシミュレーションの値と計算値。

7-4 と 7-18 では、Pico 2 がマスタで、相手の 74HC595 がスレーブだった。この題では向きを替え、
**Pico 2 の Soft-FPGA が 74HC595 の役をする**。マスタは AD3 の Protocol (SPI) で、Pico 2 は SCK を受ける側になる。

スレーブは、SCK を自分で作れない。相手のクロックで動く信号を、自分のクロック (13 µs (マイクロ秒)、76.923 kHz。7-1 と同じ) で
読み取らなければならない。この題の主役はこの読み取り方と、そこから決まる **SCK の上限**である。

## 74HC595 の何を真似るか

| 74HC595 のピン | SPI での役 | この題の Verilog |
| --- | --- | --- |
| SRCLK (11 番) | SCK | 立ち上がりで、シフトレジスタ `sh` を 1 段送り、いちばん下へ SER を入れる |
| SER (14 番) | MOSI | `sh` に入るビット |
| RCLK (12 番) | CS | 立ち上がりで、`sh` を出力 `q` (QA〜QH) へ写す |
| QH' (9 番) | MISO | `sh` のいちばん上。1 つ前に送った字が出てくる |

本物の 74HC595 と同じく、CS が 1 の間も SCK が来ればシフトする。OE と SRCLR は真似ない (常に出力し、クリアしない)。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/circuit/08-spi-slave-595.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 AD3 の DIO0 から DIO3 が SPI のマスタ。DIO4 から DIO7 で QA から QD を読む
parts:
  MCU: pico2 3,7 mirror
  MISO: port 6.5,4.6
  SCK: port 6.5,5
  CS: port 6.5,5.4
  MOSI: port 6.5,5.8
  G1: ground 7.5,8.2
  QA: port 6.5,6.6
  QB: port 6.5,7
  QC: port 6.5,7.4
  QD: port 6.5,7.8
  AD:
    type: device
    at: 16,7
    label: AD3
    pins: [DIO0, DIO1, DIO2, DIO3, DIO4, DIO5, DIO6, DIO7, GND]
  SCK: port 13,5.33
  MOSI: port 13,5.75
  MISO: port 13,6.17
  CS: port 13,6.58
  QA: port 13,7
  QB: port 13,7.42
  QC: port 13,7.83
  QD: port 13,8.25
  G2: ground 13,9.4
wires:
  - MCU.GP2 |- 6.5,4.6
  - MCU.GP3 |- 6.5,5
  - MCU.GP4 |- 6.5,5.4
  - MCU.GP5 |- 6.5,5.8
  - MCU.GP6 |- 6.5,6.6
  - MCU.GP7 |- 6.5,7
  - MCU.GP8 |- 6.5,7.4
  - MCU.GP9 |- 6.5,7.8
  - MCU.GND13 -- 7.5,8.2
  - AD.DIO0 |- 13,5.33
  - AD.DIO1 |- 13,5.75
  - AD.DIO2 |- 13,6.17
  - AD.DIO3 |- 13,6.58
  - AD.DIO4 |- 13,7
  - AD.DIO5 |- 13,7.42
  - AD.DIO6 |- 13,7.83
  - AD.DIO7 |- 13,8.25
  - AD.GND |- 13,8.67 -- 13,9.4
style:
  pitch: 1.2
  grid: on
```

</details>

- 同じ名前の端子どうしがつながっている (6-2 と同じ描き方)。SCK・MOSI・CS は AD3 が出し、MISO と QA〜QD は Pico 2 が出す
- QE〜QH は Verilog の中にあるが、ピンに出さない
- AD3 の DIO は 3.3 V なので、そのまま Pico 2 のピンに入れてよい (0-3)。電源は Pico 2 の USB

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | 74HC595 の役をする Soft-FPGA。USB から給電 |
| — | ブレッドボード (half、30 列) | 1 | |
| — | ジャンパ線 | 9 本 | |
| AD | Analog Discovery 3 | 1 | Protocol で SPI のマスタ、Logic で 8 本を読む |

電源は教科書の既定の 5 V ではなく **3.3 V** (Pico 2 のピン。0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/breadboard/08-spi-slave-595.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 GP2 から GP9 を AD3 の DIO へ。GND は 17 列
board: half
parts:
  MCU: pico2 @ h5
  AD:
    type: device
    at: bottom
    label: AD3 Protocol・Logic
    pins: [DIO2, DIO0, DIO3, DIO1, DIO4, DIO5, DIO6, DIO7, GND]
wires:
  - AD.DIO2 -- j8 green
  - AD.DIO0 -- j9 blue
  - AD.DIO3 -- j10 orange
  - AD.DIO1 -- j11 yellow
  - AD.DIO4 -- j13 purple
  - AD.DIO5 -- j14 white
  - AD.DIO6 -- j15 gray
  - AD.DIO7 -- j16 brown
  - AD.GND -- j17 black
```

</details>

- `pico2 @ h5` は 0-4 と同じ向き。下の列の 4 番 GP2 (8 列) から 12 番 GP9 (16 列) まで、同じ列の j 行に挿す (8 番の GND の 12 列は空ける)。GND は 13 番 (17 列)
- 信号は 5 kHz で、ブレッドボードの範囲 (3 MHz 以下) に収まる

## Verilog

全体は `sim/08-spi-slave-595.v`。働きの所だけを載せる。

```verilog
    always @(posedge clk)
        ...
        end else begin
            s1    <= {cs_n, mosi, sck};      // 1 段目
            s2    <= s1;                     // 2 段目。ここから先は自分のクロックの信号
            sck_d <= sck_s;
            cs_d  <= cs_s;
            if (sck_s && !sck_d) sh  <= {sh[6:0], mosi_s};   // SCK の立ち上がり
            if (cs_s && !cs_d)   q_r <= sh;                  // CS の立ち上がり
        end
    assign miso = sh[7];
```

- SCK・MOSI・CS は、Pico 2 のクロックと関係のない時刻に変わる。**3 本とも 2 段の FF で受けてから使う** (9-2)。
  受けた値 `sck_s` と 1 クロック前の値 `sck_d` を比べて、立ち上がりを見つける (2-10 の端の検出)
- MOSI も同じ 2 段を通すので、SCK と同じクロックで読んだ MOSI が `sh` に入る。モード 0 のマスタは
  SCK の立ち下がりで MOSI を変えるので、立ち上がりの時には半周期のあいだ落ち着いている
- `sh` を **SCK で動かさない** (`always @(posedge sck)` と書かない)。そう書くと回路のクロックが SCK と `clk` の 2 つになり、
  `sh` から `q` への写しで 2 つのクロックの間をまたぐ。この題はクロックを `clk` の 1 つにそろえ、SCK はただの入力として読む

Verilator の lint は `-Wall` で警告 0 件 (`-Wno-DECLFILENAME` を足した。ファイル名とモジュールの名前が違うだけ)。

### Pico 2 のピンの割り当て

組み方は 5-3 と 5-7 (手本は [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) の `verilator-TD4/main.cpp`)。

| Verilog | Pico 2 | 向き | 設定 |
| --- | --- | --- | --- |
| `clk` | (ピンなし) | — | **13 µs ごと**のタイマ割り込みで 0 → 1 と変えて評価する (5-7) |
| `rst` | (ピンなし) | — | 起動して最初の 1 クロックだけ 1 |
| `miso` | GP2 | 出力 | |
| `sck` | GP3 | 入力 | プルダウン (AD3 をつなぐ前もモード 0 の待ちの 0) |
| `cs_n` | GP4 | 入力 | プルアップ (選ばれていない 1) |
| `mosi` | GP5 | 入力 | |
| `q[0]`〜`q[3]` | GP6〜GP9 | 出力 | QA〜QD |

## 動かす — PC のシミュレーション

テストベンチ (`sim/08-spi-slave-595-tb.v`) は AD3 の代わりのマスタで、モード 0・MSB 先で 0x5A、0xA5、0x00〜0xFF の 258 字を送る。
字ごとに、CS の立ち上がりから 65 µs 後の `q` が送った字か、MISO から 1 つ前の字が返ったかを数える。
マスタの時刻はクロックと関係なく決め、SCK の速さを変えて 10 回走らせた。

```bash
# WSL2 の bash
for f in 1000 2000 5000 10000 12000 15000 19000 25000 30000 38000; do
  verilator --binary --timing --top-module tb_spi_slave -GSCK_HZ=$f.0 \
            08-spi-slave-595-tb.v 08-spi-slave-595.v
  ./obj_dir/Vtb_spi_slave | grep SCK
done
```

```text
SCK   1000 Hz (1 周期 77 クロック): 256 字のうち q の違い 0、MISO の違い 0
SCK   5000 Hz (1 周期 15 クロック): 256 字のうち q の違い 0、MISO の違い 0
SCK  10000 Hz (1 周期 8 クロック): 256 字のうち q の違い 0、MISO の違い 0
SCK  19000 Hz (1 周期 4 クロック): 256 字のうち q の違い 0、MISO の違い 0
SCK  25000 Hz (1 周期 3 クロック): 256 字のうち q の違い 0、MISO の違い 0
SCK  30000 Hz (1 周期 3 クロック): 256 字のうち q の違い 0、MISO の違い 228
SCK  38000 Hz (1 周期 2 クロック): 256 字のうち q の違い 0、MISO の違い 252
```

(Verilator 5.042 で実行。2・12・15 kHz の行は 1・5 kHz と同じく違い 0 で、略した。1 周期のクロック数は四捨五入。)

### SCK の上限は MISO で決まる

- `q` は 38 kHz でも合う。SCK の 1 と 0 がそれぞれ 1 クロック (13 µs) より長ければ、2 段の FF が必ず 1 回は見るから
- **MISO は 25 kHz まで、30 kHz から合わない。** MISO (= `sh[7]`) が変わるのは、SCK の立ち上がりから 2〜3 クロック後
  (同期の 2 段と `sh` の 1 段。図3 では 26.2〜37.2 µs)。マスタは**次の**立ち上がりで MISO を読むので、
  SCK の 1 周期が 3 クロック (39 µs) より長くなければ、変わる前の値を読む。上限は 1 ÷ 39 µs ≈ 25.6 kHz (計算値)
- 本物の 74HC595 の QH' は SRCLK の立ち上がりから標準 13 ns で変わる (5 V のとき)。Soft-FPGA の 74HC595 は、その約 3,000 倍遅い
- この題は余裕を見て **SCK 5 kHz** (1 周期 200 µs = 15.4 クロック) で使う

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Protocol (送る側) | SPI の Master。Select = DIO3 (0 で選ぶ)、Clock = DIO0、MOSI = DIO1、MISO = DIO2。モード 0 (CPOL = 0、CPHA = 0)、MSB 先、8 ビット、**Frequency 5 kHz**。0x5A、0xA5 を続けて送る。操作の手順は Digilent の「Using the Protocol Analyzer」 |
| Logic | DIO0〜DIO7 を Enable。DIO4〜DIO7 を QA〜QD のバスにする。GND を共通にする (0-4) |
| 時間軸 | 200 µs/div (10 目盛で 2 ms。1 字の CS 0 の 1.7 ms が入る)。標本化 1 MS/s |
| トリガ | DIO3 (CS) の立ち下がり。2 字目にかける |

## Logic に見えるはずの画面

シミュレーションの 2 字目 (0xA5) の変わり目を写した。CS の立ち下がりを 0 s とした。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/logic/08-spi-slave-595.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 0xA5 を送ると MISO から 0x5A が返り、Q は 0x5 になる
device: ad3
time: 200us/div
start: -100us
sample: 1MHz
signals:
  SCK:  dio0 edges -100us=0 100us=1 200us=0 300us=1 400us=0 500us=1 600us=0 700us=1 800us=0 900us=1 1000us=0 1100us=1 1200us=0 1300us=1 1400us=0 1500us=1 1600us=0
  MOSI: dio1 edges -100us=0 0s=1 200us=0 400us=1 600us=0 1000us=1 1200us=0 1400us=1
  MISO: dio2 edges -100us=0 131.2us=1 326.2us=0 534.2us=1 937.2us=0 1132.2us=1 1327.2us=0 1535.2us=1
  CS:   dio3 edges -100us=1 0s=0 1700us=1
  QA:   dio4 edges -100us=0 1730.2us=1
  QB:   dio5 edges -100us=1 1730.2us=0
  QC:   dio6 edges -100us=0 1730.2us=1
  QD:   dio7 edges -100us=1 1730.2us=0
buses:
  Q: QD QC QB QA hex
cursors: [50us, 250us]
trigger: CS falling at 0s
```

</details>

- MOSI は SCK の立ち下がりで変わり、立ち上がりの時には 0xA5 = 1010 0101 の 1・0・1・0・0・1・0・1
- MISO の立ち上がりの直前の値を並べると 0・1・0・1・1・0・1・0 = 0x5A。1 つ前の字が返った
- MISO は SCK の立ち上がりから 26.2〜37.2 µs 遅れて変わる (最初は 100 µs の立ち上がりに対して 131.2 µs)。Soft-FPGA の遅れ (2〜3 クロック)
- X1 (50 µs) と X2 (250 µs) は 1 ビット目と 2 ビット目の真ん中。ΔX が SCK の 1 周期 200 µs、1/ΔX が 5 kHz
- CS の立ち上がり (1700 µs) から 30.2 µs 後に、Q が 0xA から 0x5 に替わる (0xA5 の下の 4 ビット)

## 見るべき値

シミュレーションの値と計算値。実機では測っていない。Logic のカーソルで読み、表に書き加える。

| 見る所 | シミュレーション・計算値 | 実機 (測って書く) |
| --- | --- | --- |
| SCK の周期 | 200 µs (5 kHz。AD3 の設定) | |
| SCK の立ち上がりから MISO が変わるまで | 26.2〜37.2 µs (2〜3 クロック) | |
| CS の立ち上がりから QA〜QD が変わるまで | 30.2 µs (この回のシミュレーション。2〜3 クロック) | |
| MISO の読み下し (2 字目) | 0x5A (1 つ前の字) | |
| QA〜QD (0xA5 の後) | 1・0・1・0 (Q = 0x5) | |
| 258 字を送ったときの違い (5 kHz) | q 0・MISO 0 | |
| MISO が合う SCK の上限 | 25 kHz で合い、30 kHz で外れる (シミュレーション)。計算は 25.6 kHz | |

実機では、Protocol の Frequency を 5 kHz から上げ、MISO の読み下しが崩れる速さを探す。
Pico 2 のクロックの周期がずれていれば、その分だけ上限が動く (5-10)。

## シミュレーションでの確かめ

Verilator 5.042 で、`sim/08-spi-slave-595.v` と `sim/08-spi-slave-595-tb.v` を走らせた。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`spi_slave595`) | 警告 0 件 | 0 件 | 合った |
| 1・2・5・10・12・15・19・25 kHz | q・MISO とも違い 0 | 同じ | 合った |
| 30 kHz・38 kHz | MISO の違い 228・252、q の違い 0 | 同じ | 合った |
| 図3 の変わり目 | `edge` の行の時刻 | 同じ時刻・同じ値 | 合った |

実機の Pico 2 と AD3 の組は確かめていない。

## 出典

自作。74HC595 のピンの働きと標準の遅れ (13 ns) は Texas Instruments
[SN54HC595, SN74HC595 データシート](https://www.ti.com/lit/ds/symlink/sn74hc595.pdf) の表から読んだ。SPI の語は一般に使われるもの。
AD3 の Protocol・Logic の使い方は Digilent の
「Using the Protocol Analyzer」・
「Using the Logic Analyzer」。
