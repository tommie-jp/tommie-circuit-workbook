---
book: denken
chapter: 1
id: 1-8
title: 最大電力の伝達 — 負荷抵抗 = 内部抵抗
tier: 100
source: 自作
board: BB
---

# 1-8 最大電力の伝達 — 負荷抵抗 = 内部抵抗

内部抵抗 r のある電源に負荷 RL をつなぐと、RL を小さくすれば電流は増えるが電圧は下がり、RL を大きく
すれば電圧は上がるが電流は減る。負荷が受け取る電力 P = V I は、その間のどこかで最大になる。
その点が **RL = r** であることを、抵抗 7 本を挿し替えて確かめる。

内部抵抗は、電池の本物の r (1-7、0.2 Ω (オーム) ほど) では小さすぎて負荷が熱くなるので、5 V の電源に
220 Ω を直列に入れて**内部抵抗の役**をさせる。1-5 のテブナンの等価回路を、そのまま組んだ形。

見るのは時間で変わらない直流の電圧と電流なので、オシロの図は付けない。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| P = V² / RL = E² RL / (r + RL)² | 負荷の電力 |
| RL = r のとき P_max = E² / (4 r) | 最大電力の伝達の条件。負荷の電圧は E / 2 |
| η (イータ) = RL / (r + RL) | 効率。電源が出す電力のうち負荷に渡る割合。最大電力のときは 50 % |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/08-maximum-power-transfer.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 内部抵抗 r の電源と負荷 RL
style:
  standard: jis
  pitch: 1.2
parts:
  E1: vsource 2,4 2,8 5 l=$E$
  Ri: resistor 2,4 4,4 220 l=$r$
  RL: resistor 7,4 7,8 l=$\mathrm{R_L}$
  V1: voltmeter 9,4 9,8
wires:
  - 4,4 -- 7,4 -- 9,4
  - 2,8 -- 7,8 -- 9,8
notes:
  - box 1.5,3.5 5,8 blue
  - text 3,9 blue: 電源 (テブナンの等価回路)
```

</details>

- 点線の枠が電源。E = 5 V (USB の 5 V か単 3 電池 3 本)、r = 220 Ω (本物の抵抗)
- RL は 47・100・150・220・330・470・1000 Ω の 7 段を挿し替える
- V1 (テスターの直流電圧レンジ) で RL の両端を読み、電流と電力は計算で出す (I = V / RL、P = V² / RL)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| r | 抵抗 (1/4 W) | 220 Ω (RL = 47 Ω のとき 77 mW で一番大きい) |
| RL | 抵抗 (1/4 W) | 47・100・150・220・330・470 Ω・1 kΩ (どれも 30 mW 以下) |
| — | 電源 | 5 V (USB の 5 V か単 3 電池 3 本) |

単 3 電池 3 本 (4.5 V) にすると、電圧は 0.9 倍、電力は 0.81 倍になる。電池の本物の内部抵抗 (3 本で 0.6 Ω
ほど) は 220 Ω に比べて小さく、結果にほぼ効かない。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/breadboard/08-maximum-power-transfer.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (RL = 220 Ω の段)
board: half
parts:
  Ri: resistor c5 c12 220
  RL: resistor e12 e18 220
  E1:
    type: device
    at: top
    label: 電源 5V
    pins: ["+", "-"]
wires:
  - E1.+ -- +t3 red
  - E1.- -- -t6 black
  - +t5 -- a5 red
  - a18 -- -t18 black
notes:
  - text: "c5–c12 が内部抵抗 r (220 Ω)。e12–e18 の RL を段ごとに挿し替える"
  - text: "テスター (DC V) を 12 列と 18 列 (RL の両端) に当てる"
```

</details>

- 上の + レールが 5 V、上の − レールが GND
- 12 列が端子 (1-5 の端子 X と同じ役)。RL は 12 列と 18 列の間

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| テスター | 直流電圧レンジ (20 V)。RL の両端 (12 列と 18 列)。0.01 V の桁まで読む |

電流計は入れない。RL の値は挿す前に抵抗レンジで測っておき、I = V / RL を実測の RL で計算する。AD は使わない。

## 見るべき値

計算値 (E = 5 V、r = 220 Ω)。

| RL | V (V1) | I = V / RL | P = V² / RL | 効率 η |
| --- | --- | --- | --- | --- |
| 47 Ω | 0.88 V | 18.7 mA | 16.5 mW | 17.6 % |
| 100 Ω | 1.56 V | 15.6 mA | 24.4 mW | 31.2 % |
| 150 Ω | 2.03 V | 13.5 mA | 27.4 mW | 40.5 % |
| 220 Ω | 2.50 V | 11.4 mA | **28.4 mW** (最大) | 50.0 % |
| 330 Ω | 3.00 V | 9.09 mA | 27.3 mW | 60.0 % |
| 470 Ω | 3.41 V | 7.25 mA | 24.7 mW | 68.1 % |
| 1 kΩ | 4.10 V | 4.10 mA | 16.8 mW | 82.0 % |

電力と効率を RL の対数の横軸に描くと図3 になる。電力は RL = r = 220 Ω で山になり、山の左右はほぼ
対称 (47 Ω と 1 kΩ は r の約 1/4.7 倍と 4.5 倍で、電力はどちらも 16〜17 mW)。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/graph/08-maximum-power-transfer.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図3 負荷の電力は RL = 220 Ω で最大、そのとき効率は 50 %
x: 負荷抵抗 Ω log 20..2k
y:
  - 負荷の電力 mW 0..30
  - 効率 % 0..100
lines:
  負荷の電力 mW: 25 * x / (220 + x)^2 * 1000
  効率 %: 100 * x / (220 + x)
notes:
  - mark 47
  - mark 220
  - mark 1000
```

</details>

分かること:

- **P の最大は 28.4 mW、そのとき RL = r、V = E / 2 = 2.50 V。** 表の 150 Ω と 330 Ω でも 27 mW 台で、
  山の頂上は平ら。最大の所をはっきり見るには RL を細かく刻む
- **最大電力のときの効率は 50 %。** 電源の中の r でも同じ 28.4 mW が熱になる。電力系統は効率が大事なので、
  負荷を r よりずっと大きくして使う (効率 90 % 以上)。最大電力の伝達を狙うのは、アンテナや
  スピーカーのように信号の電力を少しでも多く取りたい所 (整合)
- 1-5 の回路 (5 V、1.5 kΩ と 3 kΩ) なら、r = R1 // R2 = 1 kΩ で、RL = 1 kΩ のときに最大になる
  (P_max = 3.33² / (4 × 1 kΩ) = 2.78 mW)

## LTspice での確かめ

`sim/08-maximum-power-transfer.cir` で E = 5 V、r = 220 Ω に RL を 7 段つないだ。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 47 Ω | 0.88 V、16.5 mW、17.6 % | 0.880 V、16.5 mW、17.6 % | 合う |
| 100 Ω | 1.56 V、24.4 mW、31.2 % | 1.563 V、24.4 mW、31.3 % | 合う |
| 150 Ω | 2.03 V、27.4 mW、40.5 % | 2.027 V、27.4 mW、40.5 % | 合う |
| 220 Ω | 2.50 V、28.4 mW、50.0 % | 2.500 V、28.4 mW、50.0 % | 合う |
| 330 Ω | 3.00 V、27.3 mW、60.0 % | 3.000 V、27.3 mW、60.0 % | 合う |
| 470 Ω | 3.41 V、24.7 mW、68.1 % | 3.406 V、24.7 mW、68.1 % | 合う |
| 1 kΩ | 4.10 V、16.8 mW、82.0 % | 4.098 V、16.8 mW、82.0 % | 合う |

</details>

## 出典

自作。

参考: [Maximum power transfer theorem (Wikipedia)](https://en.wikipedia.org/wiki/Maximum_power_transfer_theorem)、[インピーダンス整合](https://ja.wikipedia.org/wiki/%E3%82%A4%E3%83%B3%E3%83%94%E3%83%BC%E3%83%80%E3%83%B3%E3%82%B9%E6%95%B4%E5%90%88)
