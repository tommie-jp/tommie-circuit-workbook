---
book: circuits
chapter: 5
id: 5-18
title: モバイルバッテリーの自動 OFF を避ける — ダミー負荷と間欠パルス
tier: 100
source: 自作
board: BB
era: 今
---

# 5-18 モバイルバッテリーの自動 OFF を避ける — ダミー負荷と間欠パルス

モバイルバッテリーを電流の少ない回路 (LED 1 個、マイコンの待機など) の電源にすると、数十秒で出力が止まることがある。
スマートフォンの充電が終わったら自分で切れる仕組みが、軽い負荷を「充電が終わった」と取り違えるためだ。
しきい値と時間は機種で違う。モバイルバッテリー用の IC の 1 つ IP5306 は、負荷が 45 mA を下回ったまま 32 秒たつと止まる。

この題では、まず抵抗を足して電流を増やし (ダミー負荷)、自分のバッテリーのしきい値を測る。
次に、その電流の大半が無駄になることを計算し、555 で約 11 秒ごとに約 0.9 秒だけ流す**間欠パルス**に替える。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/circuit/18-powerbank-keepalive.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 555 で RL (50 Ω) に約 11 秒ごとに約 0.9 秒だけ電流を流す
parts:
  J1: usb-c 2,2.63
  vcc: vcc 4,2 5V
  Rled: resistor 4,2 4,3 1k
  Dled: led 4,3 4,4 red
  G1: ground gnd
  U1: ic 10,7 NE555
  vcc: vcc 6,3 5V
  Ra: resistor 6,3 6,5 10k
  Rb: resistor 6,6.5 6,8.5 150k
  D1: diode 4,6 4,8.5 1N4148
  C1: ecap 8,8.5 8,10.5 100u
  GC1: ground 8,10.5
  vcc: vcc 10,3 5V
  GU1: ground 10,10.5
  Cc: capacitor 11,9 11,10.5 10n
  GCc: ground 11,10.5
  R1: resistor 12,7 14,7 270
  Q1: npn 15,7
  GQ1: ground 15,8.5
  vcc: vcc 15,3 5V
  RL1: resistor 15,3 15,5.5 100
  RL2: resistor 17,3 17,5.5 100
  M1: voltmeter 19,3 19,5.5 l=$\mathrm{CH2}$
points:
  gnd: 3,4
wires:
  - J1.VBUS -| 4,2
  - J1.GND -| gnd
  - gnd -- 4,4
  - U1.VCC |- 10,3
  - 10,3 -- 10.5,3
  - U1.RESET |- 10.5,3
  - 6,5 -- 6,6.5
  - U1.DISCH -| 6,6.5
  - 4,6 -- 6,6
  - 4,8.5 -- 6,8.5
  - U1.THRES -| 8,7
  - U1.TRIG -| 8,7.5
  - 8,7 -- 8,8.5
  - 6,8.5 -- 8,8.5
  - U1.GND |- 10,10.5
  - U1.CONT |- 10.5,9
  - 10.5,9 -- 11,9
  - U1.OUT -| 12,7
  - 14,7 -- Q1.B
  - Q1.C |- 15,5.5
  - Q1.E |- 15,8.5
  - 15,3 -- 17,3 -- 19,3
  - 15,5.5 -- 17,5.5 -- 19,5.5
style:
  grid: on
```

</details>

- J1 はモバイルバッテリーをつなぐ USB Type-C。Rled (1 kΩ (キロオーム)) と Dled は「電流の少ない回路」の代わりで、約 3 mA しか流さない。
  バッテリーの出力が止まると Dled が消えるので、止まったことが目で分かる
- RL1・RL2 (100 Ω・1/2 W) の並列 50 Ω がダミー負荷。Q1 (2SC1815) が ON の間だけ 5 V ÷ 50 Ω ≈ 100 mA が流れる。
  1 本あたり 0.25 W で定格の半分なので、555 が止まって Q1 が ON のままになっても焼けない。
  47 Ω・1/4 W の 1 本で済ませると 0.53 W がかかり、焼ける
- 555 は 3-2 と同じ非安定接続に D1 を足した形。C1 (100 µF (マイクロファラド)) の充電は D1 が Rb を飛ばして Ra (10 kΩ) だけを通るので速く、
  放電は Rb (150 kΩ) を通るので遅い。OUT は充電の間だけ High になり、短いパルスが長い間隔で出る
- R1 (270 Ω) は Q1 のベース電流を約 9 mA に決める。2SC1815 のデータシートが飽和電圧を示す条件 (I<sub>C</sub> 100 mA・I<sub>B</sub> 10 mA) に合わせた

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/breadboard/18-powerbank-keepalive.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (電源はモバイルバッテリーの 5 V)
board: half
parts:
  J1: usb-c/female e3 e4 e5 e6
  U1: dip8 @ e10 NE555
  Ra: resistor a11 +t11 10k cap=right
  Cc: capacitor a13 -t13 10n cap=right
  Rb: resistor b11 b18 150k cap=above:2,0
  D1: diode c11(A) c18(K) 1N4148 cap=right
  C1: capacitor/electrolytic a18(+) -t18(-) 100u v=16V cap=right
  R1: resistor i12 i19 270
  Q1: transistor f21(E) f20(C) f19(B) 2SC1815 cap=above
  RL1: resistor/half g20 g26 100 cap=above
  RL2: resistor/half i20 i26 100
  Rled: resistor a24 +t24 1k cap=right
  Dled: led c24(A) c26(K) red i=3mA vf=2.0V
  SC:
    type: device
    at: bottom
    label: Analog Discovery 3 (Scope のみ)
    pins: [GND, 1+, 1-, 2-, 2+]
wires:
  - a3 -- -t3 black
  - a6 -- +t6 red
  - +t28 -- +b28 red
  - -t29 -- -b29 black
  - +t10 -- a10 red
  - j10 -- -b10 black
  - j13 -- +b13 red
  - d12 -- d18 orange
  - e18 -- f18 orange
  - h11 -- h18 orange
  - j21 -- -b21 black
  - j26 -- +b26 red
  - a26 -- -t26 black
  - SC.GND -- -b8 black
  - SC.1+ -- j12 orange
  - SC.1- -- -b14 black
  - SC.2- -- j20 green
  - SC.2+ -- h26 blue
```

</details>

- J1 は USB-C の電源取り出しモジュール。C-C ケーブルでつなぐなら、CC に 5.1 kΩ のプルダウンが載ったものを選ぶ (5-4)。
  電源はモバイルバッテリーそのものが題材なので、AD3 の Supplies は使わない
- 流れるのは最大約 110 mA・5 V・0.1 Hz 以下で、ブレッドボードの範囲 (200 mA 以下) に収まる
- 18 列が C1 の + 側。上のブロックで Rb・D1・PIN 6 (橙の線 `d12 → d18`) が集まり、溝を `e18 → f18` で渡って PIN 2 (`h11 → h18`) へつながる。
  D1 は帯 (カソード) を 18 列の側に向ける
- Q1 は左から B・C・E (19・20・21 列)。2SC1815 は平らな面 (印字面) を手前にすると左から E・C・B なので、**平らな面を溝の側 (奥) に向けて挿す**
  (図の D 形は向きを表さない。ピンの名前で合わせる)
- Scope の 2+ (青) は +5 V (`h26`)、2− (緑) は Q1 のコレクタ (`j20`) へ。GND (黒) も下の青レールへつなぐ。AD3 の入力は差動なので、RL の両端の電圧をそのまま測れる

## 計器の設定

| 設定 | 値 |
| --- | --- |
| Scope CH1 (PIN 3、12 列) | 1 V/div |
| Scope CH2 (RL の両端) | 2 V/div |
| Time | 2 s/div |
| Trigger | CH1、立ち上がり、1.5 V |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/scope/18-powerbank-keepalive.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 PIN 3 のパルス (CH1、1 V/div) と RL の両端の電圧 (CH2、2 V/div)
time: 2s/div
trigger: ch1 rising 1.5V at -4div
ch1: {wave: pulse 0.0884Hz 1.75V offset 1.75V duty 7.86%, range: 1V/div, position: 0.3div}
ch2: {wave: pulse 0.0884Hz 2.4V offset 2.4V duty 7.86%, range: 2V/div, position: -3div}
cursors: [0, 889ms]
measure: [vmax, period, duty]
```

</details>

図3 は計算値で描いた。CH2 の高さ 4.8 V を 50 Ω で割った 96 mA がパルスの電流。
電源を入れて最初の 1 発は、C1 が 0 V から充電されるので長い。2 発め以降で読む。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | タイマー IC | NE555 |
| Ra / Rb | 抵抗 | 10 kΩ / 150 kΩ |
| D1 | ダイオード | 1N4148 |
| C1 | 電解コンデンサ | 100 µF・16 V |
| Cc | セラミックコンデンサ | 10 nF |
| R1 | 抵抗 | 270 Ω |
| Q1 | NPN トランジスタ | 2SC1815 |
| RL1, RL2 | 抵抗 (1/2 W) | 100 Ω |
| Rled / Dled | 抵抗 / 赤色 LED | 1 kΩ |
| J1 | USB-C の電源取り出しモジュール | — |
| — | 電源 | モバイルバッテリー (5 V)。**USB PD・QC で 5 V を超える電圧を出す設定では使わない** |
| — | 計器 | AD3 の Scope、時計 |

## 見るべき値

### 手順 1: ダミー負荷でしきい値を測る

U1 を挿す前に、Q1 のコレクタ (`f20`) と下の青レール (GND) を線でつなぐ。RL に電流が流れ続ける。
Dled が消えるまでの時間を、次の 3 通りで計る (2 分待って消えなければ「止まらない」)。

| 負荷 | 電流 | 分かること |
| --- | --- | --- |
| RL1・RL2 を抜く | 約 3 mA | 止まるまでの時間 T<sub>off</sub> |
| RL1 だけ | 約 53 mA | 50 mA で足りるか |
| RL1・RL2 | 約 103 mA | 100 mA で足りるか |

100 mA で止まらなくなれば、これだけで目的は果たせる。ただし 5 V × 0.1 A = 0.5 W を捨て続ける。
10000 mAh (3.7 V) のバッテリーから 5 V で取り出せるのは約 5900 mAh (変換の効率を 80 % とした見積り) なので、
103 mA では約 57 時間で空になる。回路が使うのは 3 mA で、残りの 97 % は抵抗の熱になる。

### 手順 2: 間欠パルスに替える

手順 1 の線を外し、U1 を挿す。Dled が T<sub>off</sub> を過ぎても点いたままなら成功。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| パルスの幅 (CH1 の High) | 約 0.89 s | Ra × C1 × ln((V<sub>CC</sub> − V<sub>F</sub> − V<sub>CC</sub>/3) ÷ (V<sub>CC</sub> − V<sub>F</sub> − 2V<sub>CC</sub>/3))。D1 の V<sub>F</sub> を 0.5 V とした |
| 周期 | 約 11.3 s | 幅 + 0.693 × Rb × C1 (10.4 s)。T<sub>off</sub> の半分以下にする |
| RL の両端 (CH2 の High) | 約 4.8 V | 5 V − Q1 の飽和電圧。÷ 50 Ω で約 96 mA |
| RL の平均の電流 | 約 7.6 mA | 96 mA × 0.89 s ÷ 11.3 s |
| 全体の平均の電流 | 約 15 mA (見積り) | RL 7.6 + Q1 のベース 0.7 + NE555 自身 約 3 + Ra 0.5 + Dled 3 |

平均の電流は 103 mA から約 15 mA に減り、同じバッテリーが約 7 倍もつ。
C1 の容量の誤差 (±20 %) と漏れ電流で、周期は 2〜3 割ずれる。T<sub>off</sub> より十分短ければよい。

止まるときは、周期を縮める (Rb を 100 kΩ に)、幅を延ばす (Ra を 20 kΩ に)、電流を増やす (RL を 3 本並列に) の順に試す。
パルスのたびに 5 V が数十 mV 揺れるので、受信機や小信号のアンプの電源と共用するときは雑音に注意する。

## 市販品

同じ働きの基板が売られている。組まずに済ませたいときや、小さく収めたいときに使う。
どれもすべてのバッテリーで動くとは限らないので、手順 1 で測ったしきい値と T<sub>off</sub> に合う品を選ぶ。

| 品 | 負荷 | 周期 |
| --- | --- | --- |
| [USBload2](https://github.com/akita11/USBload) (EdelWorks。[スイッチサイエンス](https://www.switch-science.com/products/6463)) | 100〜400 mA (100 mA 刻み。パッドを半田でつないで選ぶ) | 約 8・12・16・24 秒から選ぶ |
| [バッテリーエコキャンセル基板 (V2)](https://www.switch-science.com/products/10211) (TKJ 製作所) | 約 75 mA か約 150 mA | 約 40 秒ごとに約 0.7 秒 (完成品は変えられない) |
| [Power Bank KeepAlive (Adjustable)](https://thepihut.com/products/power-bank-keepalive-adjustable) (The Pi Hut、英国) | 約 100・145・170 mA の 3 段 | 555 のパルス (この題と同じ方式) |

USBload2 の説明は、止まるまでの時間より少し短い周期を選び、100 mA で止まるなら電流を順に増やす、という合わせ方で、手順 1・2 と同じ考え方だ。

## LTspice での確かめ

LTspice (555 は 2/3・1/3 V<sub>CC</sub> で切り替わる挙動のモデル、OUT の High は電源より 1.5 V 低い、Q1 は仮定のモデル。実測ではない) では、
パルスの幅 0.889 s・周期 11.31 s・Q1 の飽和電圧 0.20 V・RL の電流 96 mA・ベース電流 8.7 mA・RL の平均の電流 7.6 mA で、表と合う
(デッキは `sim/18-powerbank-keepalive.cir`)。バッテリーが止まらないことは LTspice では確かめられない。**実機では測っていない。**

## 出典

自作。
参考: [モバイルバッテリー (Wikipedia)](https://ja.wikipedia.org/wiki/モバイルバッテリー)、[INJOINIC IP5306 のデータシート](https://electrokit.com/upload/quick/12/91/662c_IP5306.pdf)、[TI NE555 のデータシート](https://www.ti.com/lit/ds/symlink/ne555.pdf)、[Vishay 1N4148 のデータシート](https://www.vishay.com/docs/81857/1n4148.pdf)
