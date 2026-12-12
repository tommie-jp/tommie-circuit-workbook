---
book: denken
chapter: 9
id: 9-10
title: 発電ブレーキ — モータの端子を抵抗で閉じると早く止まる
tier: 200
source: 自作
board: BB
---

# 9-10 発電ブレーキ — モータの端子を抵抗で閉じると早く止まる

回っているモータの電源を切っても、回転子は慣性で回り続ける。そのあいだモータは発電機 (9-2) で、
端子には逆起電力 E が出ている。端子を開いたままなら、止めるのは軸受けの摩擦だけ。
端子を抵抗 RB で閉じると、E が RB に電流を流し、その電流が回転を止める向きのトルクになる (9-5 の発電機の負荷と同じ)。
回転の運動エネルギーを電気に変えて RB で熱にするので、**発電ブレーキ** (発電制動) と呼ぶ。
電車の電気ブレーキの元の形で、熱にせず電源へ返せば回生ブレーキになる。
9-16 と同じモータで、切り替えた後の端子の電圧を Analog Discovery 3 (AD3) のオシロで記録する。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I = E / (Ra + RB) | 発電ブレーキの電流。端子の電圧は V = E × RB / (Ra + RB) |
| T = Kt × I | 止める向きのトルク。E (回転数) に比例するので、速いほど強く効く |
| τ = J (Ra + RB) / (Ke × Kt) | 回転数が指数で下がる時定数 (τ はタウ)。RB が小さいほど早く止まる |
| W = J ω0² / 2 | 止めるまでに熱にする運動エネルギー (ω はオメガ、角速度) |

値は 9-16 のモデル: Ra ≒ 3 Ω (オーム)、Ke = Kt ≒ 6.4 mV/(rad/s)、摩擦の分の電流 I0 ≒ 15 mA、
J ≒ 2 × 10⁻⁷ kg·m² (**仮定**)。電池 4.5 V で回っているとき E0 = 4.5 − 0.015 × 3 = 4.455 V、ω0 = 696 rad/s (6650 rpm)。
開放のときは摩擦のトルク (Kt × I0) が一定なので、E は直線で下がる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/circuit/10-dynamic-braking.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 S1 を倒すと、回っているモータの端子が電池から RB へ移る
style:
  standard: jis
  pitch: 1.2
parts:
  B1: battery 1,3.28 1,8 4.5
  S1: spdt 5,3.5 mirror
  RB: resistor 3,5 3,8 10
  M1: motor 7,3.5 7,8
  M2: voltmeter 9,3.5 9,8 l=$\mathrm{CH1}$
  G1: ground 1,8
wires:
  - 1,3.28 -| S1.1
  - S1.2 -| 3,5
  - S1.in -- 7,3.5 -- 9,3.5
  - 1,8 -- 3,8 -- 7,8 -- 9,8
```

</details>

- B1 は単 3 電池 3 本 (4.5 V)。9-1・9-16 と同じ電源で回す
- S1 は 1 回路 2 接点のスライドスイッチ。上 (電池) でモータを回し、下 (RB) へ倒すとブレーキになる。
  切り替えの途中で電池と RB がつながらない (先に離れる) 品を使う
- RB を 47・22・10 Ω と替え、外した状態 (開放) とも比べる
- CH1 はモータの端子の電圧 (GND 基準)。ブレーキの電流は CH1 ÷ RB

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| M1 | 小型 DC モータ | 9-1 と同じ。軸には何も付けない (付けると J が変わる) |
| S1 | スライドスイッチ (1 回路 2 接点) | 0.5 A 以上 |
| RB | 酸化金属皮膜抵抗 1 W | 47・22・10 Ω (10 Ω で切り替えた瞬間 1.2 W、0.2 秒で 0 へ。熱は 0.04 J 以下) |
| — | 電源 | 単 3 電池 3 本 4.5 V — 9-1・9-16 と同じモータを同じ速さで回すため |
| — | 計器 | Analog Discovery 3 の Scope (CH1) |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/breadboard/10-dynamic-braking.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3
board: half
parts:
  S1: slide-switch c5 c6 c7
  RB: resistor d7 d11 10
  BAT:
    type: device
    at: top
    label: 電池 3本 4.5V
    pins: ["+", "-"]
  MOT:
    type: device
    at: top
    label: DCモータ
    pins: ["+", "-"]
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [GND, 1+, 1-]
wires:
  - BAT.+ -- +t2 red
  - BAT.- -- -t3 black
  - +t5 -- a5 red
  - MOT.+ -- a6 orange
  - MOT.- -- -t15 black
  - a11 -- -t11 black
  - e6 -- f6 orange
  - AD.1+ -- j6 orange
  - -t29 -- -b29 black
  - AD.GND -- -b4 black
  - AD.1- -- -b9 black
```

</details>

- S1 の 3 本のピンを 5・6・7 列に挿す。真ん中 (6 列) が共通で、モータの + (橙)。5 列は赤レール (電池)、7 列は RB へ
- RB (7〜11 列) の先は 11 列から上の青レールへ。モータの − も上の青レール
- 6 列を溝の向こうへ延ばし、AD3 の 1+ を j6 に挿す。1−・GND は下の青レール。上下の青レールは 29 列でつなぐ
- 10 Ω で切り替えた瞬間の 0.34 A は、ブレッドボードの 1 穴の目安 (ピーク 300 mA) を少し超えるが、0.1 秒ほどで下がる

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Scope | CH1 = モータの端子、1 V/div。Time base 200 ms/div (開放でも止まるまでが 10 目盛に入る) |
| Trigger | CH1 の立ち下がり、Mode は Single。ブレーキは 4 V で掛かる。開放は 4.5 V → 4.455 V の段が小さいので、4.47 V にするか、Mode を Roll にして止まった後に Stop を押す |
| カーソル | X1 を切り替えた直後 (1 ms)、X2 を 100 ms。止まった時刻 (CH1 が 0 V になる所) もカーソルで読む |

手順: S1 を電池の側にして 2 秒ほど回し、速さを落ち着かせる。Single で待たせて S1 を RB の側へ倒す。RB を替えて繰り返す。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/scope/10-dynamic-braking-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 開放 — 摩擦だけで止まり、1.44 s かかる
time: 200ms/div
trigger: ch1 falling 4.47V at -4div
ch1: {wave: "= 4.5V - step(t) * (4.5V - max(0V, 4.455V - 3.072V * t / 1s))", range: 1V/div, position: -3div}
cursors: [1ms, 100ms]
measure: [vmax, vmin]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/scope/10-dynamic-braking-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 RB 10 Ω — 発電した電力を RB が熱にし、0.19 s で止まる
time: 200ms/div
trigger: ch1 falling 4V at -4div
ch1: {wave: "= 4.5V - step(t) * (4.5V - max(0V, 3.577V * exp(-t/63.5ms) - 0.15V))", range: 1V/div, position: -3div}
cursors: [1ms, 100ms]
measure: [vmax, vmin]
```

</details>

図はモデルの理想の形で、2 枚とも同じ尺度。Vmax 4.50 V は回っている間 (電池の電圧)、Vmin 0 V は止まった後。
開放 (図3) の CH1 は E そのもので、摩擦のトルクが一定なので直線で下がる。RB をつなぐ (図4) と、切り替えた瞬間に
CH1 が E0 × RB / (Ra + RB) = 3.43 V に下がり (Ra の電圧降下の分)、そこから指数で下がる。
実物の摩擦は速さで変わるので、開放の線は少し曲がる。

### オシロスコープと信号発生器

GND 基準の題で、測る所は図1 のまま ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。CH1 の先端を 6 列 (モータの +)、グランドクリップを青レールに当てる。
電池は大地から浮いているので、青レールが大地につながっても回路は変わらない。信号発生器は使わない。

- 1 回きりの現象なので、トリガは Single (Normal) で取る。記録の長さが足りなければ Roll で流して Stop で止める
- 電池を安定化電源 (4.5 V) に替えてもよい。S1 を RB の側に倒している間は電源から切り離されるので、電源の電流制限はブレーキに関係しない

## 見るべき値

計算値 (LTspice のモデル)。E0 = 4.455 V、Ra = 3 Ω、J = 2 × 10⁻⁷ kg·m² (仮定)。

| RB | 直後の V = E0 RB / (Ra + RB) | 直後の電流 | τ | 100 ms 後の V | 止まるまで |
| --- | --- | --- | --- | --- | --- |
| 開放 | 4.46 V | 0 | — (直線で下がる) | 4.15 V | 1.44 s |
| 47 Ω | 4.19 V | 89 mA | 244 ms | 2.54 V | 0.47 s |
| 22 Ω | 3.92 V | 178 mA | 122 ms | 1.54 V | 0.31 s |
| 10 Ω | 3.43 V | 343 mA | 63.5 ms | 0.59 V | 0.19 s |

- **RB が小さいほど早く止まる。** τ は Ra + RB に比例する (50 Ω → 13 Ω で 3.8 倍短い)。開放の 1.44 s に比べ、10 Ω では 7 分の 1
- 止める力は E に比例するので、速いうちは強く、遅くなると弱い (指数で下がる)。最後に止めるのは摩擦。電車が発電ブレーキの後に空気ブレーキで止まるのと同じ
- 熱にするエネルギーは J ω0² / 2 = 0.048 J。RB が受け持つのは RB / (Ra + RB) の割合 (10 Ω で 77 %、残りは Ra と摩擦)
- 止まるまでの時間から J を逆算できる: 開放なら J = Ke × Kt × I0 × t / E0、ブレーキなら τ から J = τ × Ke × Kt / (Ra + RB)。9-16 の τm と比べる

## LTspice での確かめ

`sim/10-dynamic-braking.cir` で過渡解析した。9-16 と同じモデル (Ra 3 Ω・L 2 mH・慣性を 4.88 mF のコンデンサに置き換えて、その電圧が E) で、
E0 = 4.455 V から RB につないだ所を t = 0 とした。摩擦は回っている間だけ流れる 15 mA。**モータの値は仮定で、実測ではない。**
RB = 開放 (1 GΩ)・47・22・10 Ω を別々に回した。止まった時刻は E が 0.02 V を切った時刻。

<details><summary>結果の表</summary>

| RB | 1 ms 後の V (式 / LTspice) | 100 ms 後の V (本文 / LTspice) | 止まるまで (本文 / LTspice) | 判定 |
| --- | --- | --- | --- | --- |
| 開放 | 4.45 V / 4.443 V | 4.15 V / 4.147 V | 1.44 s / 1.444 s | 合う |
| 47 Ω | 4.17 V / 4.169 V | 2.54 V / 2.544 V | 0.47 s / 0.467 s | 合う |
| 22 Ω | 3.89 V / 3.892 V | 1.54 V / 1.545 V | 0.31 s / 0.306 s | 合う |
| 10 Ω | 3.37 V / 3.376 V | 0.59 V / 0.591 V | 0.19 s / 0.195 s | 合う |

</details>

直後の V (表の左) は巻線のインダクタンスを無視した t = 0 の値で、1 ms の間に E が下がる分だけ LTspice の 1 ms 後の値が小さい。
図3・図4 は LTspice と同じ式 (開放は直線、RB は指数に摩擦の分を足した形) で描いた。

## 出典

自作。

参考: [発電ブレーキ (Wikipedia)](https://ja.wikipedia.org/wiki/発電ブレーキ)、[回生ブレーキ (Wikipedia)](https://ja.wikipedia.org/wiki/回生ブレーキ)、[直流電動機 (Wikipedia)](https://ja.wikipedia.org/wiki/直流電動機)
