---
book: denken
chapter: 8
id: 8-10
title: 励磁突入電流と鉄心の飽和
tier: 200
source: 自作
board: BB
---

# 8-10 励磁突入電流と鉄心の飽和

変圧器に電圧をかけた瞬間、定常の励磁電流の何倍もの電流が流れることがある (**励磁突入電流**)。
鉄心の磁束 Φ (ファイ) は電圧の積分で、定常では電圧より 90° 遅れて ±Φm の間を振れる。電圧の 0 の瞬間に電源を入れると、
磁束は 0 から積分を始めるので、半周期後に 2Φm まで上がる。鉄心は Φm の少し上で**飽和**するので、2Φm の手前で
インダクタンスが急に小さくなり、電流が跳ね上がる。電圧の山で入れれば、磁束は定常と同じ −Φm から始まり、突入は起きない。

8-1〜8-6 の小型トランス (10 kΩ (キロオーム):8 Ω (オーム)) の 1 次を、20 Hz に下げて飽和の近くまで振る。
Analog Discovery (AD) の波形発生器は、出し始めの位相を決められるので、0° と 90° で入れて比べる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| Φ = (1 / N) ∫ v dt | 磁束は電圧の積分 (ファラデーの法則)。N は 1 次の巻数 |
| Φm = Vm / (ωN) (ω はオメガ) | 定常の磁束の振幅。周波数を下げるほど大きい (同じ電圧なら 20 Hz は 1 kHz の 50 倍) |
| Φ(t) = Φm (1 − cos ωt) | 電圧の 0 で入れたときの磁束 (損失を無視)。半周期後に 2Φm |
| Φ(t) = Φm sin ωt | 電圧の山で入れたときの磁束。初めから定常 |
| i ≦ Vm / R | 飽和して L が小さくなると、電流を抑えるのは巻線と回路の抵抗 R だけ |

1 次の巻数 N は分からないので、この題では磁束の代わりに**磁束鎖交数 λ (ラムダ) = NΦ** で考える。
20 Hz・振幅 2 V なら λm = 2 V ÷ (2π × 20 Hz) = 15.9 mWb (ミリウェーバ)。

## 回路図

8-2 (無負荷試験) の回路の Rs1 を 100 Ω にしただけ。2 次は開いたまま。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/circuit/10-inrush-current.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 励磁突入電流を測る回路 (2 次は開放)
style:
  standard: jis
  pitch: 1.8
points:
  open1: 6,3.5
  open2: 6,4.5
parts:
  W1: sine 1,3 1,5 l=$\mathrm{W1}$
  Rs1: resistor 1,3 3,3 100 i=I0
  M2: voltmeter 1,2 3,2 l=$\mathrm{CH2}$
  M1: voltmeter 4,3.5 4,4.5 l=$\mathrm{CH1}$
  T1: transformer 5,4 10kto8
  G1: ground 1,5
wires:
  - 1,2 -- 1,3
  - 3,2 -- 3,3
  - 3,3 -- 4,3 -- 4,3.5
  - 4,3.5 -| T1.A1
  - T1.A2 -| 4,4.5
  - 4,4.5 -- 4,5
  - 1,5 -- 4,5
  - T1.B1 -| open1
  - T1.B2 -| open2
```

</details>

- W1 は AD の波形発生器 (Wavegen)。20 Hz、振幅 2 V を 200 ms だけ出す。出し始めの位相 (Phase) を 0° と 90° に変える
- Rs1 (100 Ω) は電流 I0 を読むシャント。M2 (CH2) が Rs1 の両端 (差動)、M1 (CH1) が 1 次の電圧
- 2 次は開放 (8-2 と同じく ERC が T1.B1・T1.B2 の未接続を言うが、無負荷の条件なので直さない)
- 電流の上限は W1 の 2 V ÷ (Rs1 100 Ω + 1 次の巻線 300 Ω) = 5 mA。飽和しきっても AD の 10 mA の目安に収まる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| T1 | 小型の出力トランス | 10 kΩ:8 Ω (8-1 と同じ物) |
| Rs1 | 抵抗 | 100 Ω |
| — | 電源 | 使わない (AD3 の Wavegen だけ) |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/breadboard/10-inrush-current.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery (8-2 と同じ。Rs1 だけ 100 Ω)
board: half
parts:
  Rs1: resistor e3 e7 100
  T1: transformer c15 c18 f15 f18 10kto8
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [W1, GND, 1+, 1-, 2+, 2-]
wires:
  - AD.W1 -- a3 yellow
  - AD.GND -- -t5 black
  - AD.1+ -- a7 orange
  - AD.1- -- -t9 black
  - AD.2+ -- a11 blue
  - AD.2- -- a15 white
  - c3 -- c11 yellow
  - b7 -- b15 orange
  - a18 -- -t18 black
```

</details>

- 配線は 8-2 と同じ。Rs1 (3〜7 列) を 4.7 kΩ から 100 Ω に替える。T1 の 2 次 (下のブロックの 15 列・18 列) には何も挿さない
- CH1 (1+) は 1 次の上の端 (7 列)、CH2 は Rs1 の両端 (11 列と 15 列。どちらも黄・橙の線の先)

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、20 Hz、Amplitude 2 V、Phase 0° (2 回目は 90°)。Run 200 ms・Repeat 1 (1 回だけ出して止まる) |
| Scope | CH1 = 1 次の電圧 (1 V/div)、CH2 = Rs1 の両端 (100 mV/div、I0 = 読み ÷ 100 Ω)。20 ms/div (ミリ秒) |
| Trigger | CH1 の立ち上がり 0.1 V、Mode は Normal、Single で 1 回だけ取る。Position をずらして t = 0 を左から 1 目盛の所に置く |

手順:

1. **飽和の入口を探す**: Run を Continuous にして、Amplitude を 1 V から 0.5 V ずつ上げる。CH2 の山が尖り始める振幅 (このモデルでは 2.5 V 前後) を読む。
   山が丸いうちは飽和していない。2 V では山がわずかに尖る程度 (定常の λm が飽和の目安 λs の 0.8 倍)
2. **消磁する**: Amplitude を 4 V にして 1 秒出し、0.5 V ずつ下げて 0 にする。前の回の残留磁気を消す
3. Amplitude 2 V、Phase 0°、Run 200 ms で Scope を Single にし、Wavegen を Run する (図3)
4. 2 に戻って消磁し、Phase 90° で同じことをする (図4)

図の破線は鉄心が飽和しないとき (L = 32 H のまま) の計算、実線は飽和を入れた LTspice の計算 (下の節)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/10-inrush-current-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 位相 0° で入れる — 最初の山で電流 (CH2) が定常の 6 倍に跳ねる
time: 20ms/div
trigger: ch1 rising 0.1V at -4div
ch1: {wave: "= 2V * step(t) * sin(2 * pi * 20Hz * t)", range: 1V/div, position: 1div}
ch2: {wave: "= step(t) * 49.5mV * (sin(2 * pi * 20Hz * t - 1.4717) + 0.9951 * exp(-t / 80ms))", range: 100mV/div, position: -3div}
data: 10-inrush-0deg.csv 飽和ありの計算
measure: [vmax, vmin]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/08-transformers/scope/10-inrush-current-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 位相 90° (電圧の山) で入れる — 突入は起きない
time: 20ms/div
trigger: ch1 rising 0.1V at -4div
ch1: {wave: "= 2V * step(t) * cos(2 * pi * 20Hz * t)", range: 1V/div, position: 1div}
ch2: {wave: "= step(t) * 49.5mV * (sin(2 * pi * 20Hz * t + 0.0991) - 0.0990 * exp(-t / 80ms))", range: 100mV/div, position: -3div}
data: 10-inrush-90deg.csv 飽和ありの計算
measure: [vmax, vmin]
```

</details>

### オシロスコープと信号発生器

汎用の計器での読み替えは[回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。測る所は 8-2 の「オシロスコープと信号発生器」と同じ
(Rs1 を 1 次の GND 側へ移し、CH2 の先端 1 本で読む)。違うのは信号の出し方。

- FG に **Burst** (N サイクル) があり、**開始の位相** (Start Phase) を決められる機種なら、Sine 20 Hz・振幅 2 V・4 サイクルで
  0° と 90° を出す。トリガは FG の Sync 出力か CH1 の立ち上がり、オシロは Single
- 開始の位相を決められない FG では、出し始めの位相が毎回ばらばらになり、突入の大きさも毎回変わる。何回か撃って最大と最小を見る
  (実物の遮断器の投入も位相を選ばないので、これが本来の姿)
- 振幅 2 V で回路は 400 Ω 以上なので、FG の 50 Ω で下がるのは 1 割足らず

## 見るべき値

LTspice の計算値。鉄心の飽和の形は仮定 (λs = 20 mWb、飽和後 0.3 H) で、実物の値ではない。電流は CH2 ÷ 100 Ω。

| 測る所 | 位相 0° で入れる | 位相 90° で入れる | 分かること |
| --- | --- | --- | --- |
| 最初の周期の電流の山 | 3.88 mA (正の向き) | 0.55 mA | 0° では磁束が 2Φm へ向かって飽和する |
| 2 周期目の山 | 0.79 mA | 0.61 mA | 突入は 1〜2 周期で消える |
| 4 周期目の山 (ほぼ定常) | 0.67 mA | 0.65 mA | 定常の励磁電流。どちらも同じ所に落ち着く |
| 飽和しないとしたときの最初の山 | 0.86 mA (計算) | 0.50 mA | 破線。直流分が乗るだけで跳ねない |

分かること:

- **電流が跳ねるのは、磁束が片側へ寄って飽和を越えたときだけ。** 飽和しない鉄心なら、0° で入れても直流分 (e^(−t/τ)) が乗るだけで、
  山は定常の 1.7 倍どまり (破線)。飽和があるので 6 倍になる
- 突入電流の山は正の向きにだけ出る (磁束が正の側へ寄るから)。負の山は −0.64 mA で定常と変わらない。
  片側だけの大きな電流には第 2 高調波が多く、保護リレー (比率差動継電器) は第 2 高調波の量で突入電流と事故の電流を見分ける
- このトランスは 1 次の抵抗が大きい (400 Ω) ので、1〜2 周期で消える。大きな電力用の変圧器は抵抗が小さく、突入が数秒続く
- 前の回の**残留磁気**が正の向きに残っていると、磁束は 2Φm + Φr まで上がり、突入はさらに大きい。手順 2 の消磁を省くと、
  回ごとに大きさが変わる

## LTspice での確かめ

`sim/10-inrush.cir` で過渡解析 (0〜200 ms)。1 次の巻線抵抗 300 Ω (8-3) と、鉄心を λ = λs tanh(L0 i / λs) + Lsat i の
飽和する L で表した (L0 = 32 H は 8-2 の値、λs = 20 mWb と Lsat = 0.3 H は仮定)。W1 の出し始めの位相を 0° と 90° にして 2 回回し、
電流と 1 次の電圧を `10-inrush-0deg.csv`・`10-inrush-90deg.csv` (0.1 ms 刻みに並べ直した計算の値) に書き出して図3・図4 に重ねた。
破線の式 (飽和しない L) は算術 (|Z| = 4.04 kΩ、φ = 84.3°、τ = L/R = 80 ms)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 0° の最初の山 / 負の山 | 3.88 mA / −0.64 mA | 3.878 mA / −0.644 mA | 合う |
| 0° の 2 周期目・4 周期目 | 0.79 / 0.67 mA | 0.792 / 0.670 mA | 合う |
| 90° の最初の山・4 周期目 | 0.55 / 0.65 mA | 0.551 / 0.647 mA | 合う |
| 飽和しない最初の山 | 0.86 mA | 0.495 mA × 1.74 = 0.86 mA (算術) | 合う |

</details>

## 出典

自作。

参考: [突入電流 (Wikipedia)](https://ja.wikipedia.org/wiki/突入電流)、[Inrush current (Wikipedia)](https://en.wikipedia.org/wiki/Inrush_current)、
[Saturation (magnetic) (Wikipedia)](https://en.wikipedia.org/wiki/Saturation_(magnetic))
