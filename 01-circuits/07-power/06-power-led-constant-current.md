---
book: circuits
chapter: 7
id: 7-6
title: パワー LED の定電流
tier: 100
board: PF
source: 自作
era: 今
---

# 7-6 パワー LED の定電流

照明に使う 1 W 級のパワー LED を、決まった電流 (約 350 mA) で光らせる。
1-1 のように抵抗 1 本で電流を決めると、パワー LED では発熱で
V<sub>F</sub> が下がって電流が増え、さらに発熱するという悪循環 (熱暴走) を
起こしやすい。そこで、可変電圧のレギュレータ IC の LM317 を 2 端子の**定電流回路**にして、電圧が多少ふらついても
一定の電流を流し続けるようにする。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/07-power/circuit/06-power-led-constant-current.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 LM317 の 2 端子定電流回路でパワー LED を光らせる
parts:
  VCC: vcc 2,2 9V
  U1:
    type: ic3
    at: 4,3
    label: LM317
    pins: [IN, OUT, ADJ]
  R1: resistor 4,5 6,5 3.6 i=I
  D1: led 6,5 6,7
  G1: ground 6,7
wires:
  - 2,2 |- U1.IN
  - U1.OUT -- 4,5
  - U1.ADJ -| 6,5
style:
  grid: on
  pitch: 1.2
```

</details>

- LM317 は、OUT と ADJ の間をいつも 1.25 V (データシートの基準電圧) に保つ。
  R1 (3.6 Ω (オーム)) にこの電圧が掛かるので、流れる電流は I = 1.25 V / R1 = 1.25 / 3.6 ≈ 347 mA に決まる。
  ADJ 自身が引くわずかな電流 (約 50 µA (マイクロアンペア)) は、無視できる小ささ
- 回路の外とつながるのは、IN (電源側) と ADJ (LED 側) の 2 本だけ。これが定番の「2 端子定電流回路」だ。
  OUT は R1 を通って ADJ に戻るだけで、外へは出て行かない
- 発熱に注意する。電源 9 V から、LED (V<sub>F</sub> ≈ 3.2 V) と R1 の電圧降下
  (1.25 V) を差し引いた残り (約 4.55 V) が、LM317 の中で熱になる
  (P ≈ 4.55 V × 0.347 A ≈ 1.58 W)。TO-220 の LM317 に放熱器を付けるか、
  電源電圧を必要最小限 (LED の V<sub>F</sub> + 1.25 V + 3 V ≈ 7.5 V) まで下げて、熱を減らす
- R1 の消費電力にも注意する。P = I²R = 0.347² × 3.6 ≈ 0.43 W あるので、
  1/4 W 抵抗では足りず、1 W 級の抵抗を使う。小さな抵抗ほど熱で値が
  ずれやすいので、電流を決める抵抗は、できれば余裕を持った定格を選ぶ

## 実体配線図

LED に約 350 mA が流れるので、ブレッドボードの 1 穴 200 mA の上限 (README の基板の表) を超える。
この電流が通る道 (U1 のピン・R1・D1) はブレッドボードに挿せないため、1 本の線・ランドごとに定常 500 mA まで通せる
ユニバーサル基板 (perfboard、5×7 cm) に半田付けする。電源の 9 V は 12 V 以下、周波数は直流なので、perfboard の範囲に収まる。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/07-power/perfboard/06-power-led-constant-current.svg)

<details><summary>図の元 (perf フェンス)</summary>

```perf
# ユニバーサル基板の実体配線図 (tommie-fence の perf フェンス)
board:
  size: 5x7cm
  h: 1.6mm
  material: FR-4
  slots: on
title: 図2 perfboard に組む (部品面から見た図)
parts:
  U1: ic3/to220 e4 e5 e6 LM317
  R1: resistor f8 i8 3.6
  D1: led j8 m8 white i=350mA vf=3.2V
  PSU:
    type: device
    at: top
    label: 電源 9V
    pins: "- +"
  AD:
    type: device
    at: z12
    label: AD3 の Scope
    pins: 1- 1+
wires:
  - PSU.+ -- b6 red
  - b6 -- e6 red
  - PSU.- -- b2 black
  - b2 -- v2 black
  - e5 -- f5
  - f5 -- f8
  - e4 -- i4
  - i4 -- i8
  - i8 -- j8
  - m8 -- v8 black
  - v8 -- v2 black
  - f8 -- f13
  - AD.1+ -- f13
  - i8 -- i12
  - AD.1- -- i12
```

</details>

- ユニバーサル基板は 5×7 cm (18 列 × 24 行、1.6 mm の FR-4)。部品面から見た図で、上の A 行側が + の電源、下の V 行が GND の筋
- U1 (LM317、TO-220) のピンは、平らな面 (放熱板の金具の側) を手前に見て左から ADJ・OUT・IN。図の 4・5・6 列がその順。
  IN (6 列) へ電源の + (赤)、OUT (5 列) から R1 (8 列の F〜I 行) の上端へ、ADJ (4 列) から R1 の下端 (I 行) へ線が行く。OUT の線は U1 の胴の下の穴から出る
- R1 の下端 (I 行の 8 列) が ADJ の節点で、D1 のアノード (J 行) もここにつながる。D1 のカソード (M 行) は V 行の GND の筋へ
- D1 は図では LED の記号で描いたが、実物のパワー LED は星形のアルミ基板に付いている。基板の + と − の 2 か所に線を半田付けし、その線をユニバーサル基板の J 行と V 行の穴につなぐ。
  LED の電流が通る U1・R1・D1 の道は、500 mA 以下の線とランドだけで作る
- 電源の 9 V は 350 mA 以上流せる別の AC アダプタを使う。AD3 の Supplies は 5 V までで、9 V・350 mA (約 3.2 W) は USB 給電の目安 (2 レールで 1 W) も超えるので、電源には使わない。AD3 は Scope だけを使い、1+ を R1 の上端 (F 行の 13 列に引いた穴)、1− を R1 の下端 (I 行の 12 列) に当てて、R1 の両端の電圧を差で読む
- LM317 の放熱器は TO-220 の穴に M3 ねじで留める。ユニバーサル基板の電流は定常 350 mA で、ランド 1 つあたりの上限 500 mA の内側

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | LM317 (TO-220、可変レギュレータを定電流接続) | 基準電圧 (OUT-ADJ 間) 1.25 V |
| R1 | 抵抗 (電流設定、1 W 級) | 3.6 Ω |
| — | 基板 | ユニバーサル基板 5×7 cm (1.6 mm・FR-4)。LM317 の放熱器 (M3 ねじつき) |
| — | 計器 | Analog Discovery 3 の Scope (1+ = R1 の上端、1− = R1 の下端) |
| D1 | パワー LED (白色、1 W 級) | V<sub>F</sub> ≈ 3.2 V、定格電流 約 350 mA |
| — | 電源 | 9 V (DC 出力の AC アダプタで、350 mA 以上流せるもの。AD3 の Supplies は 5 V までで、USB 給電の目安 (2 レールで 1 W) も超えるので別電源)。LM317 は入出力に約 3 V 以上の差が要る。LED (V<sub>F</sub> ≈ 3.2 V) + R1 (1.25 V) の合計 4.45 V に対し、既定の 5 V では差が足りない。放熱を考えるなら 7.5 V ほどに下げてもよい |

## 計器の設定

計器は Analog Discovery 3 の Scope で、R1 の両端の電圧を 1+ と 1− の差で読む (差動入力は GND を共通にしなくてよいので、R1 にそのまま当てられる)。
Channel 1 は DC のレンジ 500 mV/div か 1 V/div にして Mean (平均) を読む。
この題は時間で変わらない直流の電圧と電流だけを見るので、オシロの波形の図 (scope) は付けない (読み値は Scope の平均かテスターで足りる)。

## 見るべき値

表の値は計算値。LM317 の基準電圧を 1.25 V とする (データシートの代表値)。
電圧はテスターの DC 電圧レンジで測る。LED の電流は、R1 の両端の電圧を 3.6 Ω で割って求めるか、
テスターの電流 (A) レンジを電源と IN の間に直列に入れて測る。
パワー LED は直視するとまぶしいので、光る面を壁などに向けて置く。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| R1 の両端の電圧 (OUT-ADJ 間) | 1.25 V | LM317 が保つ基準電圧そのもの |
| LED に流れる電流 | 約 347 mA (= 1.25 V / 3.6 Ω) | R1 だけで決まり、電源電圧にはほぼ依存しない |
| LED の両端の電圧 | 約 3.2 V (V<sub>F</sub>、目安) | 電流が一定なのでほぼ変わらない |
| LM317 の消費電力 (概算) | 約 1.6 W | 放熱器が要るかどうかの目安。触れないほど熱いなら要放熱 |
| R1 の消費電力 | 約 0.43 W | 1/4 W 抵抗では過負荷。1 W 級を使う理由 |
| 電源電圧を 9 V→7.5 V に下げたとき | 電流はほぼ同じ約 347 mA、LM317 の発熱は約 1.06 W に減る | 定電流回路は電圧が変わっても電流を保つ (発熱だけ変わる) |

## LTspice での確かめ (対象外)

LM317 は IC の内部で基準電圧 1.25 V を保つ部品で、SPICE で確かめられる内部のモデルを持たない (値はデータシートの代表値)。
本文の数字は算術で確かめた。電流は 1.25 V ÷ 3.6 Ω ≈ 347 mA、R1 の消費は 1.25 V × 0.347 A ≈ 0.43 W、
LM317 の消費は (9 V − 3.2 V − 1.25 V) × 0.347 A ≈ 1.6 W、7.5 V では (7.5 − 3.2 − 1.25) V × 0.347 A ≈ 1.06 W。

## 出典

自作。

参考: [Texas Instruments LM317 データシート](https://www.ti.com/lit/ds/symlink/lm317.pdf)、[Current source (Wikipedia)](https://en.wikipedia.org/wiki/Current_source)
