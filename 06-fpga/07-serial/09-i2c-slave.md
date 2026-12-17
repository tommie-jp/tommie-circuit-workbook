---
book: fpga
chapter: 7
id: 7-9
title: I2C のスレーブ
tier: 200
source: 自作
board: BB
device: PICO
hwtest: 2026-12-17
---

# 7-9 I2C のスレーブ

> [!WARNING]
> **この題は実機で組んでいない。** Verilog は Verilator の lint を通し、Icarus Verilog のシミュレーションで
> SCL の速さを 1 kHz から 20 kHz まで変えて、256 回の書き込みと読み返しを確かめた。Pico 2 への書き込みと、AD3 での測定はしていない。
> 「見るべき値」はシミュレーションの値と計算値。

7-5 と 7-19 では Pico 2 が I2C のマスタで、LM75 がスレーブだった。この題では Pico 2 の Soft-FPGA が**スレーブ**になり、
AD3 の Protocol (I2C のマスタ) から書いたり読んだりされる側になる。

スレーブはアドレス **0x42** (7 ビット) に、1 バイトのレジスタ `r` を 1 つ持つ。書けば `r` が替わり、読めば `r` が返る。
`r` の最下位ビットは Pico 2 の基板の LED (GP25) に出す。

I2C の線と決まり (オープンドレイン・ACK・スタートとストップ) は 7-5 にある。この題で新しいのは次の 2 つ。

- **スレーブは SDA を自分の番だけ引く。** アドレスが自分宛てなら 9 ビット目に ACK (0) を出し、読み出しではデータを出す。
  それ以外は放して、マスタに任せる
- **SCL も SDA も相手が決めた時刻に変わる。** 7-8 と同じく、2 段の FF で受けてから端を見る。
  そのため、ACK を出すのが SCL の立ち下がりから少し遅れ、そこから SCL の上限が決まる

## 通信の順

| 何をするか | SDA の並び (S = スタート、P = ストップ、[ ] はスレーブが出す) |
| --- | --- |
| `r` に 0x5A を書く | S, 0x84 (= 0x42 × 2 + 0、書き), [ACK], 0x5A, [ACK], P |
| `r` を読む | S, 0x85 (= 0x42 × 2 + 1、読み), [ACK], [`r` の 8 ビット], NACK (マスタ), P |
| 違うアドレス (0x43) に書く | S, 0x86, NACK (誰も引かない), P |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/circuit/09-i2c-slave.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 GP15 を SDA、GP16 を SCL にし、10 kΩ で 3.3 V へ引き上げる
parts:
  MCU: pico2 5,7 mirror
  SDA: port 8.5,11
  SCL: port 2,11
  G1: ground 8.5,8.2
  V1: vcc 12,3 3.3V
  R1: resistor 12,3 12,4.8 10k
  R2: resistor 14,3 14,4.8 10k
  SDA: port 12,5.6
  SCL: port 14,5.6
  AD:
    type: device
    at: 20,7
    label: AD3
    pins: [DIO0, DIO1, GND]
  SCL: port 17,6.58
  SDA: port 17,7
  G2: ground 17,8.4
wires:
  - MCU.GP15 |- 8.5,11
  - MCU.GP16 |- 2,11
  - MCU.GND13 -- 8.5,8.2
  - 12,3 -- 14,3
  - 12,4.8 -- 12,5.6
  - 14,4.8 -- 14,5.6
  - AD.DIO0 |- 17,6.58
  - AD.DIO1 |- 17,7
  - AD.GND |- 17,7.42 -- 17,8.4
style:
  pitch: 1.2
  grid: on
```

</details>

- 同じ名前の端子どうしがつながっている (6-2 と同じ描き方)。SDA は GP15 (20 番)、SCL は GP16 (21 番)。
  Pico 2 の右下の角を挟む 2 本で、ブレッドボードでは同じ列の上と下に出る (図2)
- R1・R2 (10 kΩ (キロオーム)) で 3.3 V へ引き上げる。値と立ち上がりの計算は 7-19 と同じ (SCL が遅いぶん、余裕はさらに大きい)
- AD3 の DIO0 (SCL)・DIO1 (SDA) は Protocol のマスタとして線を引き、同時に Logic で読む

## 部品

| 部品 | 値・型番 | 数 | 役 |
| --- | --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 1 | I2C のスレーブになる Soft-FPGA。USB から給電 |
| R1・R2 | 10 kΩ (E24)、1/4 W | 2 | SDA・SCL のプルアップ |
| — | ブレッドボード (half、30 列) | 1 | |
| — | ジャンパ線 | 7 本 | |
| AD | Analog Discovery 3 | 1 | Protocol で I2C のマスタ、Logic で SCL・SDA を読む |

電源は教科書の既定の 5 V ではなく **3.3 V** (Pico 2 のピン。0-3)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/breadboard/09-i2c-slave.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 SCL (GP16) は上の列、SDA (GP15) は下の列
board: half
parts:
  MCU: pico2 @ h5
  R1: resistor i24 i26 10k cap=right
  R2: resistor b24 b26 10k cap=right
  AT:
    type: device
    at: top
    label: AD3 (SCL)
    pins: [DIO0]
  AD:
    type: device
    at: bottom
    label: AD3 (SDA・GND)
    pins: [GND, DIO1]
wires:
  - a9 -- +t9 red
  - +t30 -- +b30 red
  - +t26 -- a26 red
  - +b26 -- j26 red
  - AT.DIO0 -- a24 green
  - AD.DIO1 -- j24 yellow
  - AD.GND -- j17 black
```

</details>

- `pico2 @ h5` は 0-4 と同じ向き。24 列の下 (h 行) が 20 番 GP15、上 (c 行) が 21 番 GP16
- R2 は上の列の b24 から b26 へ、R1 は下の列の i24 から i26 へ。26 列は上下とも赤の線で + レールへ。3V3 (36 番、9 列) から上の + レール、上下のレールは 30 列でつなぐ
- AD3 は箱を 2 つに分けて描いた (同じ AD3)。SCL は上の列なので上から、SDA と GND は下から。GND は 13 番 (17 列)

## Verilog

全体は `sim/09-i2c-slave.v` (約 100 行)。スタートとストップの見つけ方と、SDA を変える時刻だけを載せる。

```verilog
    wire rise  =  scl_s && !scl_d;
    wire fall  = !scl_s &&  scl_d;
    wire start =  scl_s && scl_d && sda_d && !sda_s;   // SCL が 1 の間に SDA が 1 → 0
    wire stop  =  scl_s && scl_d && !sda_d && sda_s;   // SCL が 1 の間に SDA が 0 → 1
    ...
            end else if (fall)
                case (state)
                    S_ADDR:
                        if (!ackph && cnt == 4'd8) begin
                            if (sh[7:1] == ADDR) begin ackph <= 1'b1; low_r <= 1'b1; end   // 自分宛て: ACK
                            else state <= S_IDLE;                                          // 他所宛て: 黙る
```

- `scl_s` `sda_s` は 2 段の FF を通した値、`scl_d` `sda_d` はその 1 クロック前。**スタートとストップは「SCL が 1 のまま SDA だけ変わった」**
  ことで見つける。データの SDA は SCL が 0 の間にしか変わらないので、取り違えない
- データは SCL の立ち上がり (`rise`) で読み、SDA は立ち下がり (`fall`) で変える。ACK も、8 ビット目の後の立ち下がりで引く
- 出すのは `sda_low` (1 のとき 0 を出す) だけで、1 は出さない。Pico 2 のピンの向きを毎クロック切り替える組み方は 7-5 と同じ
- クロックストレッチ (スレーブが SCL を 0 に引いて待たせる) はしない。SCL は入力だけ

Verilator の lint は `-Wall -Wno-DECLFILENAME` で警告 0 件。

### Pico 2 のピンの割り当て

組み方は 5-3 と 5-7 (手本は [Soft-FPGA-TD4](https://github.com/tommie-jp/Soft-FPGA-TD4) の `verilator-TD4/main.cpp`)。

| Verilog | Pico 2 | 向き | 設定 |
| --- | --- | --- | --- |
| `clk` | (ピンなし) | — | **13 µs (マイクロ秒) ごと**のタイマ割り込みで 0 → 1 と変えて評価する (5-7) |
| `rst` | (ピンなし) | — | 起動して最初の 1 クロックだけ 1 |
| `sda_in` | GP15 | 入力 | SDA の線の値。内部のプルアップは使わない |
| `sda_low` | GP15 | 出力 (0 を出す) / 入力 | 1 のとき出力にして 0、0 のとき入力に戻す (7-5) |
| `scl` | GP16 | 入力 | |
| `r[0]` | GP25 | 出力 | Pico 2 の基板の LED |

## 動かす — PC のシミュレーション

テストベンチ (`sim/09-i2c-slave-tb.v`) は AD3 の代わりのマスタ。SDA と SCL を `tri1` (誰も引かなければ 1) の線にし、
マスタとスレーブの「0 を引く」を重ねて線の AND を作る。マスタは SCL の立ち下がりから 1/4 周期後に SDA を変え、
立ち上がりで読む (**仮定**。AD3 の実際の時刻は測って確かめる)。0x00〜0xFF を書いては読み返し、最後に 0x43 へ書く。

```bash
# WSL2 の bash
for f in 1000 2000 5000 8000 10000 12000 15000 20000; do
  iverilog -g2012 -o a.out -Ptb_i2c_slave.SCL_HZ=$f.0 09-i2c-slave-tb.v 09-i2c-slave.v
  vvp -n a.out | grep SCL
done
```

```text
SCL   1000 Hz: 256 回書いて読み返し、違い 0、NACK 0。0x43 宛ての ACK 0、r = 0xff
SCL   5000 Hz: 256 回書いて読み返し、違い 0、NACK 0。0x43 宛ての ACK 0、r = 0xff
SCL  10000 Hz: 256 回書いて読み返し、違い 0、NACK 0。0x43 宛ての ACK 0、r = 0xff
SCL  12000 Hz: 256 回書いて読み返し、違い 0、NACK 0。0x43 宛ての ACK 0、r = 0xff
SCL  15000 Hz: 256 回書いて読み返し、違い 245、NACK 255。0x43 宛ての ACK 0、r = 0xff
SCL  20000 Hz: 256 回書いて読み返し、違い 0、NACK 512。0x43 宛ての ACK 0、r = 0x00
```

(Icarus Verilog 12.0 で実行。2・8 kHz の行は違い 0・NACK 0 で、略した。)

- 12 kHz までは 256 回とも合い、0x43 宛ては NACK (誰も引かない) で `r` は変わらない
- **15 kHz から ACK が返らない。** スレーブが SDA を引くのは SCL の立ち下がりから 2〜3 クロック (26〜39 µs) 後。
  マスタは SCL の 0 の半周期の終わり (立ち上がり) で ACK を読むので、半周期が 39 µs より長くなければ間に合わない。
  上限は 1 ÷ (2 × 39 µs) ≈ 12.8 kHz (計算値。SCL の 0 と 1 が半々のとき)
- 20 kHz では読み返しの「違い 0」も、ACK が無くて何も書けず、何も読めない (0 のまま) ための見かけの一致
- I2C の標準の 100 kHz には届かない。この題は **SCL 5 kHz** で使う。I2C には遅いほうの下限が無いので、マスタの側で遅くしてよい

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Protocol (送る側) | I2C。SCL = DIO0、SDA = DIO1、**Rate 5 kHz**。Write でアドレス 0x42 に 0x5A を 1 バイト、Read で 0x42 から 1 バイト。操作の手順は Digilent の「Using the Protocol Analyzer」 |
| Logic | DIO0 (SCL)・DIO1 (SDA) を Enable。GND を共通にする (0-4) |
| 時間軸 | 200 µs/div (10 目盛で 2 ms。アドレスの 9 ビットが入る)。書き込み全体 (3.8 ms) は 500 µs/div で。標本化 1 MS/s |
| トリガ | DIO1 (SDA) の立ち下がり (スタート) |

## Logic に見えるはずの画面

シミュレーションの書き込み (0x42 に 0x5A) の最初の 9 ビットの変わり目を写した。スタートの SDA の立ち下がりの 50 µs 前を 0 s とした。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/06-fpga/07-serial/logic/09-i2c-slave.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 書き込みの最初の 9 ビット。0x84 の後の ACK はスレーブが SDA を引く
device: ad3
time: 200us/div
start: -50us
sample: 1MHz
signals:
  SCL: dio0 edges -50us=1 100us=0 200us=1 300us=0 400us=1 500us=0 600us=1 700us=0 800us=1 900us=0 1000us=1 1100us=0 1200us=1 1300us=0 1400us=1 1500us=0 1600us=1 1700us=0 1800us=1 1900us=0
  SDA: dio1 edges -50us=1 50us=0 150us=1 350us=0 1150us=1 1350us=0 1931.2us=1
cursors: [1650us, 1850us]
trigger: SDA falling at 50us
```

</details>

- 50 µs の SDA の立ち下がり (SCL は 1) がスタート。ストップは書き込みの終わりの 3850 µs (窓の外)
- SCL の立ち上がり (200・400 … 1600 µs) で読む SDA は 1・0・0・0・0・1・0・0 = 0x84 (0x42 と書きの 0)。続くデータ 0x5A も同じ読み方 (窓の外)
- X1 (1650 µs) は 8 ビット目 (書きの 0) の真ん中で、SDA の 0 はマスタが出している。X2 (1850 µs) は 9 ビット目の真ん中で、
  マスタは 1750 µs に SDA を放しているので、0 はスレーブが引いた ACK。Logic では、どちらが引いた 0 かは見分けられない
- 1931.2 µs の 1 は、スレーブが SCL の立ち下がり (1900 µs) から 31.2 µs 後に ACK を放した所。次のビットの 0 をマスタが出す (1950 µs) までの短い 1 で、SCL が 0 の間なのでデータにもスタートにもならない
- この書き込みで `r` が 0x5A (最下位ビット 0) になり、GP25 の LED は消えたまま。0x5B を書けば点く

## 見るべき値

シミュレーションの値と計算値。実機では測っていない。Logic のカーソルで読み、表に書き加える。

| 見る所 | シミュレーション・計算値 | 実機 (測って書く) |
| --- | --- | --- |
| SCL の周期 | 200 µs (5 kHz。AD3 の設定) | |
| 書き込み 1 回 (スタートからストップまで) | 3.80 ms (50〜3850 µs) | |
| ACK の位置 | 9 ビット目の SCL の 1 の間、SDA = 0 | |
| SCL の立ち下がりからスレーブが SDA を放すまで | 31.2 µs・38.2 µs (2〜3 クロック) | |
| Protocol の読み出し | 0x5A (書いた値) | |
| 0x43 宛て | NACK | |
| 違い 0 で通る SCL の上限 | 12 kHz で通り、15 kHz で通らない (シミュレーション)。計算は 12.8 kHz | |

実機では Protocol の Rate を 5 kHz から上げ、NACK になる速さを探す。上限は SCL の 0 の長さで決まるので、
AD3 の SCL の 0 と 1 の比 (Logic で読める) も表に書く。

## シミュレーションでの確かめ

Verilator 5.042 と Icarus Verilog 12.0 で、`sim/09-i2c-slave.v` と `sim/09-i2c-slave-tb.v` を走らせた。
テストベンチは線の AND (`tri1`) を使うので Icarus Verilog で回した。

| 項目 | 本文の数字 | 実行結果 | 判定 |
| --- | --- | --- | --- |
| lint (`-Wall -Wno-DECLFILENAME`、`i2c_slave`) | 警告 0 件 | 0 件 | 合った |
| 1・2・5・8・10・12 kHz | 違い 0・NACK 0・0x43 は NACK | 同じ | 合った |
| 15 kHz・20 kHz | NACK 255・512 | 同じ | 合った |
| 1 回目の書き込みと読み出し (5 kHz) | ACK 2 回・`r` = 0x5A・読んだ字 0x5A | 同じ | 合った |
| 図3 の変わり目 | `edge` の行の時刻 | 同じ時刻・同じ値 | 合った |

実機の Pico 2 と AD3 の組は確かめていない。

## 出典

自作。I2C のスタート・ストップ・ACK・オープンドレインの決まりは Texas Instruments の
[SLVA704 Understanding the I2C Bus](https://www.ti.com/lit/an/slva704/slva704.pdf) による (7-5 と同じ)。
AD3 の Protocol・Logic の使い方は Digilent の
「Using the Protocol Analyzer」・
「Using the Logic Analyzer」。
