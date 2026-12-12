---
book: denken
chapter: 5
id: 5-9
title: 突入電流 — コンデンサ入力の整流で電源を入れた瞬間
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 5-9 突入電流 — コンデンサ入力の整流で電源を入れた瞬間

10-2 の全波整流と平滑コンデンサの回路は、動き続けている間は山の近くで少しずつ充電し直すだけで、
電源から流れる電流は小さい。ところが**電源を入れた瞬間**、平滑コンデンサは空 (0 V) なので、
電源の電圧とコンデンサの電圧の差がまるごと電源の内部抵抗にかかり、大きな電流が流れる。
これが**突入電流**である。電源と整流回路の間に電流を見る抵抗 Rs を入れ、電源を入れてから
定常になるまでの電流を 1 回だけ取り込んで、最初の山と定常の山を比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| i(0+) = (V_m − 2V_F − v_C(0)) / Rs | 入れた瞬間の電流。v_C(0) = 0 なので、電源の山 V_m からダイオード 2 本の順電圧を引いた全部が Rs にかかる |
| Q = C V_dc | 入れた後にコンデンサへ運ぶ電荷。定常では山の近くの短い間に、負荷が使った分だけ補う |
| τ ≒ Rs C | 充電の速さの目安。電流は数十 ms かけて定常の山まで減る (実際は山の近くでしか流れないので、τ より遅い) |
| i(0+) ∝ 1 / Rs | 電源の内部抵抗が小さいほど突入電流は大きい。大きな電源では、数百 A に達する |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/circuit/09-inrush-current.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 全波整流と平滑コンデンサ。電源との間に電流を見る Rs を入れる
style:
  standard: jis
parts:
  W1: sine 1,3 1,7 l=$\mathrm{W1}$
  Rs: resistor 2,1 4,1 470
  D2: diode 4,5 7,3 1N4148
  D3: diode 10,5 7,3 1N4148
  D4: diode 7,7 4,5 1N4148
  D5: diode 7,7 10,5 1N4148
  C1: ecap 12,3 12,7 100u
  RL: resistor 15,3 15,7 10k
  G1: ground 1,7
  G2: ground 10,7
wires:
  - 1,3 -- 1,1 -- 2,1
  - 4,1 -- 4,5
  - 10,5 -- 10,7
  - 7,3 -- 12,3 -- 15,3
  - 7,7 -- 7,9 -- 12,9 -- 12,7
  - 12,7 -- 15,7
notes:
  - text 5,1 blue: Rs の両端 (CH1)
  - text 13,2.3 blue: 出力 (CH2)
```

</details>

- ブリッジ (D2〜D5) と C1 (100 µF (マイクロファラド)) は 10-2 と同じ。負荷 RL は 10 kΩ (キロオーム) に軽くして、
  定常の電流を小さくした (突入との差を大きく見せるため)
- Rs (470 Ω (オーム)) は電流を見る抵抗で、トランスの巻線や電源の配線の抵抗の代わりでもある。
  AD の Wavegen (W1) から流す電流を 10 mA 以内に抑える値として選んだ。入れた瞬間でも
  (5 V − 1.4 V) / 470 Ω ≒ 7.7 mA (計算値)
- W1 は振幅 5 V、50 Hz の正弦波。止めておき、Scope を待たせてから出し始める

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/breadboard/09-inrush-current.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (10-2 の基板に Rs を足す)
board: half
parts:
  Rs: resistor d1 d4 470
  D2: diode c4(A) c12(K) 1N4148
  D3: diode -t12(A) a12(K) 1N4148
  D4: diode g18(A) g4(K) 1N4148
  D5: diode a18(A) -t18(K) 1N4148
  C1: capacitor/electrolytic d12(+) d18(-) 100u v=16V
  RL: resistor i12 i18 10k
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [1+, W1, 1-, GND, 2+, 2-]
wires:
  - AD.W1 -- a1 yellow
  - AD.1+ -- b1 orange
  - AD.1- -- a4 orange
  - AD.GND -- -t8 black
  - AD.2+ -- b12 blue
  - AD.2- -- b18 blue
  - e4 -- f4 yellow
  - e12 -- f12 orange
  - e18 -- f18 blue
```

</details>

- 10-2 の図2 と同じブリッジ (D2〜D5) と C1。W1 は 1 列に入れ、Rs (1〜4 列) を通してブリッジの入口 (4 列) へ
- RL は 10-2 の 1.5 kΩ を 10 kΩ に替える (下の段の 12・18 列)
- CH1 は Rs の両端を差動で測る (1+ を 1 列、1− を 4 列)。CH2 は C1 の両端 (2+ を 12 列、2− を 18 列)。
  ブリッジの − (18 列) は GND ではないので、2− を GND のレールに挿さない (10-1・10-2 と同じ)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、50 Hz、Amplitude 5 V、Offset 0 V、**Phase 90°** (山から出し始める)。止めておく |
| Scope | CH1 = Rs の両端 (1 V/div。1 V が 2.13 mA)、CH2 = C1 の両端 (1 V/div)。Time base 100 ms/div、Trigger は CH1 の立ち上がり 0.2 V、**Single**、位置を左から 1 目盛 |
| 手順 | 1) C1 の両端を線で短絡して空にし、線を抜く 2) Scope の Single を押す 3) Wavegen の Run を押す |
| Cursors | X1 = 0.2 ms (最初の山)、X2 = 800 ms (定常の山。入れてから山の時刻は 10 ms おき) |
| Measure | CH1 の Maximum・Minimum |

Wavegen の Phase を 0° にすると 0 V から出し始め、山の 90° で出すときと比べられる。
電流の向きは半周期ごとに逆になるので、CH1 は正と負に振れる。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/05-transients/scope/09-inrush-current.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 入れた瞬間の電流 (CH1) は 7.7 mA、0.1 s 後でも 3.4 mA。定常の山は 1.3 mA
time: 100ms/div
trigger: ch1 rising 200mV at -4div
ch1: {wave: dc 0V, range: 1V/div, position: 0div}
ch2: {wave: dc 0V, range: 1V/div, position: -4div}
data: 09-inrush-current.csv 計算
cursors: [200us, 800ms]
measure: [vmax, vmin]
```

</details>

図3 は LTspice で計算した波形を `09-inrush-current.csv` に置いて重ねた (実測ではない)。破線は 0 V の位置。
CH1 の縦は Rs の電圧なので、470 Ω で割ると電流になる (3.63 V が 7.7 mA)。

### オシロスコープと信号発生器

W1 は FG の OUT (High-Z、Sine、50 Hz、**10 Vpp**) に読み替える。FG に開始位相 (Start Phase) と
バーストの設定があれば、90° から 1 回だけ長いバーストで出すと「山で入れる」が作れる。無ければ
FG の出力を出したまま、Rs の左の端の線 (1 列) を手で挿す (位相は運任せになる)。

**汎用のオシロは差動で測れない。** 1 列・4 列・12 列・18 列は、どれも GND から浮いて動く。
グランドクリップを 4 列や 18 列に当てると、10-1 と同じくブリッジの D4・D5 で FG の出力を GND へ短絡する。
グランドクリップは 2 本とも GND のレールに当て、Rs の電流は CH1 を 1 列、CH2 を 4 列に当てて
Math の CH1 − CH2 で読む。C1 の電圧は、Rs を測り終えてから CH1 を 12 列、CH2 を 18 列に当て直して読む。
最初の山の 3.6 V は各点の振れ (約 5 V) の 7 割あり、8 bit でも読める。定常の 0.62 V は 1 V/div で 5 段ほど。
FG の 50 Ω は Rs に足され、最初の山は 7.0 mA ほどに下がる (計算値)。

## 見るべき値

計算値 (LTspice。1N4148 の一般的なモデル、W1 は出力 0 Ω)。Phase 90° で入れた。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 最初の山の電流 (入れた直後) | 7.7 mA (Rs の電圧 3.63 V) | C1 が空なので、電源の山 5 V から順電圧 2 本ぶん (約 1.4 V) を引いた全部が Rs にかかる |
| 0.1 s 後 (0.10〜0.11 s の山) の電流 | 3.4 mA | 山ごとに少しずつ C1 が充電され、Rs にかかる電圧が減っていく |
| 定常の山の電流 (1.4 s 以降) | 1.32 mA | 負荷が使った分 (平均 0.32 mA) を山の近くで補うだけ |
| 最初の山 ÷ 定常の山 | 約 5.8 倍 | 負荷を重くするほど定常の山は大きく、比は小さくなる |
| C1 の電圧が 90 % (2.86 V) に届く時間 | 0.23 s | Rs C = 47 ms よりずっと長い。山の近くでしか電流が流れないため |
| 定常の C1 の電圧 | 3.18 V (リップル 21 mVpp) | Rs で落ちる分だけ 10-2 の 3.7 V より低い |
| Phase 0° で入れたときの最初の山 | 7.3 mA (入れてから 4.8 ms) | 0 V から入れても、C1 がほとんど空のまま山が来るので、この回路ではあまり変わらない |

分かること:

- **突入電流の大きさは、電源の山の電圧と、電源から C までの抵抗だけで決まる。** この実験は Rs で 7.7 mA に
  抑えているが、Rs を 1/10 にすれば 10 倍になる。商用電源のトランスや配線の抵抗は 1 Ω 以下のことが多く、
  大きな平滑コンデンサを持つ機器ではスイッチを入れた瞬間に定常の何十倍もの電流が流れる
- 入れる位相が効くのは、Rs C が 1/4 周期 (5 ms) より短く、C が最初の山で一気に満たされるとき。
  この回路は Rs C = 47 ms と長いので、0° と 90° の差は 5 % ほどしかない
- 突入電流はヒューズを飛ばし、スイッチの接点やダイオードを傷める。抑える方法は、入口に抵抗か
  NTC サーミスタ (冷えているときだけ抵抗が大きい) を入れ、充電が済んだらリレーで抵抗を短絡する、など
- 変圧器を入れた瞬間にも別の突入電流 (励磁突入電流) が流れる。原因は鉄心の飽和で、ここで見たものとは別

## LTspice での確かめ

`sim/09-inrush-current.cir` で、t = 0 に振幅 5 V・50 Hz の正弦を位相 90° と 0° から加え (C1 は空から、`uic`)、
1.5 s まで走らせた。最初の山は t = 20 µs から読んだ (t = 0 の跳びでダイオードの容量に流れる、1 µs に満たない
9.6 mA の針を除く。実物では W1 の立ち上がりが有限なので出ない)。ダイオードは 10-2 と同じモデルで、実測ではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 最初の山 (Phase 90°) | 7.7 mA | 7.74 mA | 合う |
| 最初の山 (Phase 0°) | 7.3 mA | 7.33 mA (4.85 ms) | 合う |
| 0.1 s 後の山 (0.10〜0.11 s) | 3.4 mA | 3.37 mA | 合う |
| 定常の山 | 1.32 mA | 1.324 mA | 合う |
| 定常の C1 の電圧 / リップル | 3.18 V / 21 mVpp | 3.183 V / 20.5 mVpp | 合う |
| 90 % に届く時間 | 0.23 s | 0.232 s | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [突入電流 (Wikipedia)](https://ja.wikipedia.org/wiki/突入電流)
