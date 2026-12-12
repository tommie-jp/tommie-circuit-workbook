---
book: analog-discovery
chapter: 7
id: 7-5
title: SPI
tier: 100
source: 自作 (計器の操作は Digilent の Using the Protocol Analyzer)
board: BB
---

# 7-5 SPI

**Protocol** の SPI モードで、AD がマスタになって A/D コンバータ MCP3008
(SPI・10 bit・8 ch) を読む。7-4 の I2C と違い、SPI は CLK・MOSI (DIN)・
MISO (DOUT)・CS の 4 本で、クロックも AD 自身が出す。分圧で作った既知の
電圧を読み、Protocol の解読結果と自分の計算を突き合わせる。

見る物は 0 か 1 かと順序なので、オシロではなくロジックの画面にした。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/07-logic/circuit/05-spi.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 MCP3008 を SPI で読む
parts:
  VCC: vcc 2,2 3.3V
  R1: resistor 2,2 2,3.16 10k
  R2: resistor 2,3.16 2,5 10k
  G1: ground 2,5
  U1: dip16 6,4 MCP3008
  VCC: vcc 7.5,2 3.3V
  G2: ground 8,3.64 r270
  G3: ground 7.5,5
  AD:
    type: device
    at: 11,4.25
    label: Analog Discovery
    pins: [V+, DIO3, DIO2, DIO1, DIO0, GND]
  VCC: vcc 10,2 3.3V
  G4: ground 10,5
wires:
  - U1.1 -| 2,3.16
  - U1.16 -| 7.5,2
  - U1.15 -| 7.5,2
  - U1.14 -| 8,3.64
  - U1.9 -| 7.5,5
  - U1.13 -| AD.DIO3
  - U1.12 -| AD.DIO2
  - U1.11 -| AD.DIO1
  - U1.10 -| AD.DIO0
  - AD.V+ -| 10,2
  - AD.GND -| 10,5
style:
  grid: on
```

</details>

- MCP3008 (`U1`): **16=VDD・15=VREF を共に 3.3 V** (DIO の H レベルと合わせる。
  MCP3008 は 2.7〜5.5 V で動くので 3.3 V でも問題ない)、9=DGND・14=AGND は GND。
  10=CS̄・11=DIN・12=DOUT・13=CLK を AD の DIO0〜DIO3 へ
- R1・R2 (各 10 kΩ (キロオーム)) は 3.3 V を 2 分圧し、中点 (1.65 V) を **1=CH0** に入れる
- CH0 は 3.3 V の半分 (1.65 V) という既知の電圧。読めた値と計算値を比べれば
  配線とコマンドが合っているか分かる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/07-logic/breadboard/05-spi.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  U1: dip16 @ f12 r180 MCP3008
  R1: resistor b23 b20 10k
  R2: resistor d20 d24 10k
  AD:
    type: device
    at: bottom
    label: Analog Discovery
    pins: [V+, GND, DIO0, DIO1, DIO2, DIO3]
wires:
  - AD.V+ -- +b9 red
  - AD.GND -- -b10 black
  - j12 -- -b12 black
  - AD.DIO0 -- j13 yellow
  - AD.DIO1 -- j14 white
  - AD.DIO2 -- j15 gray
  - AD.DIO3 -- j16 purple
  - j17 -- -b17 black
  - j18 -- +b18 red
  - j19 -- +b19 red
  - a19 -- a20 orange
  - a23 -- +t23 red
  - a24 -- -t24 black
  - +t27 -- +b27 red
  - -t28 -- -b28 black
```

</details>

- U1 (MCP3008) は `r180` で置き、下ブロックに 9=DGND (f12) 〜 16=VDD (f19)、
  上ブロックに 1=CH0 (e19) 〜 8=CH7 (e12) が並ぶ (列が逆向き)。こうすると
  デジタル側のピンがすべて下ブロックに揃い、ブレッドボードの下に置いた AD から短い線で届く。
  **16=VDD (j19)・15=VREF (j18) を +b で 3.3 V へ**、14=AGND (j17)・9=DGND (j12)
  を -b で GND へ。10=CS̄ (j13)〜13=CLK (j16) を AD の DIO0〜DIO3 へ
- R1 (b20〜b23)・R2 (d20〜d24) で 3.3 V を分圧。中点 (20 列) を `a19 -- a20` で
  1=CH0 (e19 の列) へ渡す。上下のレールは 27・28 列で渡す

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 3.3 V、Master Enable を入れる |
| Protocol | SPI、CS = DIO0、MOSI (DIN) = DIO1、MISO (DOUT) = DIO2、CLK = DIO3。Mode 0 (CPOL=0, CPHA=0)、Rate = **100 kHz** (MCP3008 の上限より十分低い)。送信バイト列 `0x01 0x80 0x00` を CS を下げた状態で送る |

計器は Analog Discovery 3 の Supplies (3.3 V) と Logic・Protocol (MCP3008 が 3.3 V 駆動で、DIO の H レベルと合うため)。
AD3 の DIO は 3.3 V の信号で、5 V 耐性がある。

Protocol が出す 4 本の線を Logic で見ると図3 のとおり。バイト列は 0x01 0x80 0x00 の 24 クロック (100 kHz で 240 µs (マイクロ秒))。
CLK は CS が L の間だけ動き、Mode 0 なので待機中は L、立ち上がりで受け側が読む。
MOSI の 8 クロック目の 1 がスタートビット、9 クロック目の 1 が SGL/DIFF=1 で、続く 3 ビット (10〜12 クロック目) の 000 がチャネル 0。
MISO は 14 クロック目の null ビット (0) の次、15 クロック目に B9 = 1、16 クロック目に B8 = 0、残りの B7〜B0 は 17〜24 クロック目の 0。
つまり結果は 0b10_0000_0000 = 512 (下の表の 0b10 と 0x00)。

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/07-logic/logic/05-spi.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 SPI Mode 0 で 3 バイトを送る間の 4 本の線
device: ad3
time: 30us/div
start: -30us
sample: 1MHz
signals:
  CLK:  dio3 pattern 01010101010101010101010101010101010101010101010100 bit 5us from -5us
  CS:   dio0 edges -30us=1 -15us=0 250us=1
  MOSI: dio1 pattern 000000011000000000000000 bit 10us from -5us
  MISO: dio2 pattern 000000000000001000000000 bit 10us from -5us
cursors: [142.5us, 152.5us]
trigger: CS falling at -15us
```

</details>

カーソルは 15 クロック目 (142.5 µs) と 16 クロック目 (152.5 µs) の CLK が H の真ん中に置いた。X1 で MISO が 1 (B9)、X2 で 0 (B8)。
ΔX (Δ はデルタ) = 10 µs (1/ΔX = 100 kHz) は Rate と同じ。図の波形は計算で置いたもので、バス (SPI) の読み下しはこの図では出していない。

## 見るべき値

計算値。CH0 = 1.65 V (3.3 V の半分)、VREF = 3.3 V、10 bit (0〜1023) として
コード = round(1023 × 1.65 / 3.3) = 512。

| 送るバイト | 受け取るバイト (期待値) | 分かること |
| --- | --- | --- |
| 0x01 (スタートビット) | (最初のバイトは don't care) | MCP3008 がスタートビットを認識 |
| 0x80 (SGL/DIFF=1, D2D1D0=000 → CH0) | 下位 2 bit が結果の上位 2 bit (0b10) | コード 512 = 0b10_0000_0000 の上位側 |
| 0x00 (ダミー、残りのクロックを送る) | 0x00 (結果の下位 8 bit) | コード 512 の下位側 (0b0000_0000) |
| 組み立てたコード | (0b10 << 8) \| 0x00 = **512** | 電圧に戻すと 512 × (3.3 V / 1024) ≈ **1.65 V** — 分圧の計算値と一致 |

**Protocol の解読結果 (MOSI・MISO の両方のバイト列) が上の表と合えば、
配線とコマンドの組み立てが合っている。** 1 LSB = 3.3 V / 1024 ≈ 3.22 mV
なので、512 ぴったりでなく 511 や 513 が出ても誤差の範囲 (ちょうど中間の
電圧はコードの境目に当たるため)。

## LTspice での確かめ (対象外)

SPI の時間とコードの算術で確かめた。100 kHz の 24 クロックは 240 µs、結果は 1024 × 1.65 V / 3.3 V = 512 (= 0b10 0000 0000)、1 LSB = 3.3 V / 1024 = 3.22 mV。図3 のパターンは MISO の 1 が 15 クロック目 (B9) にあること、15・16 クロック目の CLK の H の真ん中が 142.5 µs と 152.5 µs であることを確かめた。本文の値と合う。

## 出典

自作。計器の名前と操作は Digilent の
[Using the Protocol Analyzer](https://digilent.com/reference/test-and-measurement/guides/waveforms-protocol-analyzer)
(SPI の節)。MCP3008 のピン配置・コマンド形式 (スタートビット・SGL/DIFF・
チャネル選択・12 クロックで 10 bit を読む) はメーカーのデータシートに基づく。
