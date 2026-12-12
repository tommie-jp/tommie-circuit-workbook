---
book: denken
chapter: 4
id: 4-15
title: 三相の瞬時電力は一定 — 3 つの v × i の和
tier: 200
source: 自作 (計器の操作は Digilent の WaveForms リファレンスマニュアル)
board: BB
---

# 4-15 三相の瞬時電力は一定 — 3 つの v × i の和

単相の瞬時電力 p = v × i は、電源の 2 倍の周波数で脈打つ (3-12)。力率が 1 でなければ、一瞬は負にもなる。
三相では、3 つの相の p がそれぞれ脈打つのに、**3 つの和は時間によらず一定**になる。
三相の電動機が単相より滑らかに回り、振動が小さいのはこのためだ。

4-5 で組んだ C + R の Y 負荷 (進み力率 0.810) をそのまま使う。AD のオシロは 2 ch なので、
1 回に測れるのは 1 つの相の v と i だけだ。そこで**相ごとに分けて 3 回**測り、時間の原点をそろえて足す。

- この題は回路図と実体配線図を付けない — 4-5 の基板をそのまま使い、測り方だけを足す題。図は 4-5 の図1・図2

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| p_a = v_a i_a = V_p I_p {cos θ (シータ) − cos(2ωt (ω はオメガ) + θ)} | 1 相の瞬時電力。V_p・I_p は実効値。2 倍の周波数で脈打つ |
| p_b・p_c は p_a を 1/3 周期・2/3 周期ずらしたもの | 2ωt の項は 240° ずつずれる |
| cos x + cos(x − 240°) + cos(x − 480°) = 0 | 脈の 3 つの和は 0 |
| p_a + p_b + p_c = 3 V_p I_p cos θ = P | 和は一定で、三相電力 (4-5) に等しい |

## 部品

4-5 と同じ (4-1 の三相電源、各相 C = 220 nF + R = 1 kΩ (キロオーム) の Y、N は GND)。新しく足す部品は無い。

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、1 kHz、Amplitude 1 V、Phase 0°。W2: 同じく Phase −120° |
| Supplies | V+ = 5 V、V− = −5 V |
| Scope | CH1 = 相電圧 (500 mV/div)、CH2 = R の電圧 (= i × 1 kΩ、500 mV/div)。Time base 200 µs/div (µs はマイクロ秒)、Trigger は CH1 の立ち上がり 0 V |
| Math | M1 = C1 × C2 / 1000 (単位 W、200 µW/div (マイクロワット)) |
| Measure | M1 の Average・Maximum・Minimum |
| 書き出し | File → Export で、Time・C1・C2・M1 を CSV に保存する |

3 回の挿し方と、時間の原点のずらし方:

| 回 | CH1 (1+) | CH2 (2+) | 時間の原点を足す量 |
| --- | --- | --- | --- |
| 1 (a 相) | 35 列 (v_a) | 38 列 (Ra の上) | 0 |
| 2 (b 相) | 42 列 (v_b) | 45 列 (Rb の上) | +333.3 µs (1/3 周期) |
| 3 (c 相) | 49 列 (v_c) | 52 列 (Rc の上) | +666.7 µs (2/3 周期) |

1− と 2− は 3 回とも GND のレール。毎回 CH1 の立ち上がりでトリガを取るので、2 回目の画面の t = 0 は、1 回目の t = 333.3 µs に当たる
(W2 は W1 より 120° = 333.3 µs 遅れる、と Wavegen で決めてあるから)。CSV の時刻にこの量を足し、1 ms の周期で折り返してから、
同じ時刻の M1 を 3 つ足す。表計算ソフトで行える。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/scope/15-instantaneous-power.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図1 1 回目 (a 相) — p_a (Math) は 2 kHz で脈打ち、Avg 0.328 mW
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: sine 1kHz 1V, range: 500mV/div}
ch2: {wave: sine 1kHz 0.8102V phase 35.9deg, range: 500mV/div}
math: {expr: ch1 * ch2 / 1000, unit: W, range: 200uW/div, position: -2div}
measure: [vmax, vmin, avg, phase]
```

</details>

2 回目・3 回目の画面も図1 と同じ形 (それぞれの相の電圧でトリガを取るから)。違いは時間の原点だけだ。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/04-three-phase/graph/15-instantaneous-power.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図2 3 つの相の瞬時電力と和 (時間の原点をそろえた後、計算値)
x: 時間 ms 0..2
y: 電力 mW -0.2..1.2
lines:
  p_a mW: 0.4051*(0.8103 - cos(4*pi*x + 0.6263))
  p_b mW: 0.4051*(0.8103 - cos(4*pi*x - 4*pi/3 + 0.6263))
  p_c mW: 0.4051*(0.8103 - cos(4*pi*x + 4*pi/3 + 0.6263))
  和 mW: 0.4051*(3*0.8103 - cos(4*pi*x + 0.6263) - cos(4*pi*x - 4*pi/3 + 0.6263) - cos(4*pi*x + 4*pi/3 + 0.6263))
notes:
  - mark 0.45
```

</details>

### オシロスコープと信号発生器

信号発生器・電源の読み替えは 4-1、測る所は 4-5 と同じ ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)・
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。N が GND なので、CH1・CH2 の先端を上の表の列に当て、
グランドクリップは 2 本とも GND のレールでよい。

- 汎用オシロの Math で CH1 × CH2 を作り、波形を CSV (USB メモリ) に保存する。保存できない機種は、画面の Math の最大・最小・平均を読み、
  図2 の式に入れて和を計算で確かめる
- 4 ch のオシロなら、2 回で済む。CH1・CH2 = v_a・i_a、CH3・CH4 = v_b・i_b を同時に取り、v_c = −(v_a + v_b)、i_c = −(i_a + i_b)
  (平衡で中性線に電流が流れないので) から p_c を計算する。時間の原点をずらす手間が無い

## 見るべき値

計算値 (相電圧の振幅 1 V、C = 220 nF (X_C = 723 Ω)、R = 1 kΩ、θ = 35.9° 進み、オペアンプは理想)。

| 量 | 値 |
| --- | --- |
| 相電流の振幅 (CH2 の振幅) | 0.810 mA (0.810 V) |
| CH1 に対する CH2 の Phase | +35.9° |
| 1 相の p の平均 (M1 の Average) | **0.328 mW** |
| 1 相の p の最大 / 最小 (M1 の Maximum / Minimum) | 0.733 mW / −0.077 mW |
| 1 相の p の脈の周波数 | 2 kHz |
| 3 相の p の和 (図2 の「和」) | **0.985 mW で一定** (どの時刻でも) |
| 三相電力 √3 V I cos θ (4-5) | 0.985 mW |

分かること:

- **1 つの相の瞬時電力は 0.733 mW から −0.077 mW まで脈打つのに、3 つの和は 0.985 mW で動かない。** 脈の 3 つの成分は 240° ずつずれて打ち消し合う
- p が一瞬負になる (−0.077 mW) のは、進み力率で電流と電圧の符号が食い違う時間があるから。そのあいだ C が電源へエネルギーを返す。和では返す分も打ち消される
- 和が一定 = 負荷が受け取る仕事の割合が一定。三相の電動機はトルクが脈打たず、単相の電動機は 2 倍の周波数で振動する (家庭の換気扇がうなる理由の一つ)
- 和が一定になるのは平衡のときだけ。4-6・4-14 の不平衡では和にも 2 倍の周波数の脈が残る

## LTspice での確かめ

`sim/15-instantaneous-power.cir` で過渡解析 (12 ms、終わりの 2 ms を読む) を行った。4-5 と同じ負荷と、理想オペアンプの反転加算の電源で、
B 電源に p_a・p_b・p_c とその和を作り、1 周期の窓 (10.2〜11.2 ms) で最大・最小・平均を読んだ。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| p_a の最大 / 最小 | 0.733 / −0.077 mW | 0.7330 / −0.0769 mW | 合う |
| 3 相の和 | 0.985 mW で一定 | 0.98463 mW、振れ 0.005 µW | 合う |
| p_a の平均 | 0.328 mW | 0.318 mW (窓が 0.976 ms で 1 周期に足りないため。算術では 0.405 × 0.810 = 0.328) | 合う (算術) |
| 時間の原点のずれ | 333.3 / 666.7 µs | 算術 1 ms × 120° / 360°、× 240° / 360° | 合う (算術) |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Supplies・Scope の節)。

参考: [三相交流](https://ja.wikipedia.org/wiki/%E4%B8%89%E7%9B%B8%E4%BA%A4%E6%B5%81)
