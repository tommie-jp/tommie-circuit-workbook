---
book: nanovna
chapter: 2
id: 2-6
title: R + jX と極表示
tier: 100
source: 自作
board: —
device: H4
---

# 2-6 R + jX と極表示

NanoVNA が測っているのは反射係数 Γ (ガンマ、S11) という 1 つの複素数で、画面の形式は
その**見せ方の違い**にすぎない (2-1)。部品を調べるときによく使うのが、Γ を
インピーダンスに直した **R + jX** と、Γ をそのまま大きさと角度で描く**極表示**
(POLAR)。R・L・C を直列にした 1 端子の DUT で、同じ点を 2 通りに読む。

## 式

Z = R + jX = 50 × (1 + Γ) / (1 − Γ)、逆に Γ = (Z − 50) / (Z + 50)

| 読み方 | 何を表すか | 画面の形式 |
| --- | --- | --- |
| R | 抵抗の成分 (熱になる分) | S11 の R (RESISTANCE) |
| X | リアクタンス。**正なら誘導性 (L の側)、負なら容量性 (C の側)** | S11 の X (REACTANCE) |
| \|Γ\| ∠θ (θ はシータ) | 反射の大きさ (0〜1) と角度 | S11 の POLAR |
| Smith | Γ の平面に R と X の目盛を重ねたもの | S11 の SMITH |

X が分かれば、その周波数で**同じ X になる L か C** に直せる (等価の L・C)。

- X > 0 なら L = X / (2πf (π はパイ))
- X < 0 なら C = 1 / (2πf × |X|)

直列共振の回路では、この等価の値は周波数ごとに変わる (部品の値そのものではない)。

## 回路図

DUT は SMA の先に、22 Ω (オーム)・100 nH・100 pF を直列につないで先を GND に落としたもの
(共振 50.33 MHz)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/02-display/circuit/06-rx-polar.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 CH0 の先に R L C を直列 (1 端子)
parts:
  M1:
    type: device
    at: 2,2
    label: NanoVNA
    pins: [CH0, CH1]
    turn: mirror
  R1: resistor 4,1.88 5,1.88 22
  L1: inductor 6,1.88 7,1.88 100n
  C1: capacitor 8,1.88 8,3.88 100p
  G1: ground 8,3.88
wires:
  - M1.CH0 -| 4,1.88
  - 5,1.88 -- 6,1.88
  - 7,1.88 -- 8,1.88
```

</details>

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/02-display/perfboard/06-rx-polar.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard の直列 RLC (端面 SMA の先に R・L・C を直列に立てる)
points:
  GND: b7
parts:
  J1: sma/female-edge a10 011 09
  R1: resistor c10 f10 22
  L1: inductor h10 l10 100n
  C1: capacitor n10 n7 100p
wires:
  - a10 -- c10
  - f10 -- h10
  - l10 -- n10
  - n7 -- GND black
  - 09 -- b9 black
  - b9 -- GND black
```

</details>

J1 に NanoVNA の CH0 のケーブルをつなぐ。R1 (22 Ω)・L1 (100 nH)・C1 (100 pF) を中心導体から GND へ直列に並べる。
L1 は 100 nH のチップかリード付きの小型品 (リードを短く切る)。ユニバーサル基板に流れる電流は、NanoVNA の出力が 0 dBm 以下なので数 mA 以下で、ユニバーサル基板の範囲 (1 穴 200 mA) に収まる。

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 25 MHz〜125 MHz |
| 点数 | 101 (1 MHz おき) |
| 校正 | CH0 のケーブルの先で Open / Short / Load (1-1) |
| 表示 | 図 3 は S11 の R と X、図 4 は S11 の極表示と Smith |

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/02-display/vna/06-rx-polar-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 25M-125M 101
title: 図3 R は 22 Ω のまま、X は負から正へ (50.33 MHz で 0)
dut:
  - series R 22
  - series L 100n
  - series C 100p
  - short
traces:
  - S11 r
  - S11 x
markers:
  - 30M
  - 50.33M
  - 100M
```

</details>

同じ DUT、同じ掃引と印を、極表示と Smith で見る。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/02-display/vna/06-rx-polar-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 25M-125M 101
title: 図4 同じ点を極表示と Smith で — 共振で 0.389∠180°
dut:
  - series R 22
  - series L 100n
  - series C 100p
  - short
traces:
  - S11 polar
  - S11 smith
markers:
  - 30M
  - 50.33M
  - 100M
```

</details>

- **R はどの周波数でも 22 Ω** (図 3 の R は平ら)。直列の L と C は R を変えない
- **X は 30 MHz で −34.2 Ω (容量性)、50.33 MHz で 0、100 MHz で +46.9 Ω (誘導性)**。
  X = 2πfL − 1 / (2πfC) の形そのまま
- 極表示では点が円の中を時計回りに回る。共振の点は大きさ 0.389、角度 180°
  (左の実軸の上)。Γ = (22 − 50) / (22 + 50) = −0.389 で、**実数の負の値は角度 180°**
- Smith は極表示と同じ点の並びに、R と X の目盛の円を重ねたもの。印 2 は R = 22 Ω の
  円と実軸の交わる所 (22.0 Ω + j0.0 Ω)

## 見るべき値

| 印 | 周波数 | R + jX | 極表示 \|Γ\| ∠θ | 等価の L・C |
| --- | --- | --- | --- | --- |
| 1 | 30 MHz | 22.0 Ω − j34.2 Ω | 0.555 ∠ −103.9° | C = 155.1 pF |
| 2 | 50.33 MHz | 22.0 Ω + j0.0 Ω | 0.389 ∠ 180° | (共振。L も C も打ち消し合う) |
| 3 | 100 MHz | 22.0 Ω + j46.9 Ω | 0.636 ∠ 87.7° | L = 74.7 nH |

(計算値。等価の L・C は X から上の式で計算した)

- 印 1 の等価 C (155.1 pF) は、C1 (100 pF) より大きい。L1 の +18.8 Ω がリアクタンスの
  一部を打ち消し、容量性の X が小さく (C が大きく) 見えるから
- 印 3 の等価 L (74.7 nH) は、L1 (100 nH) より小さい。今度は C1 の −15.9 Ω が打ち消す
- **部品 1 つの値を読むなら、ほかの部品の影響が小さい周波数で読む** (コイルの SRF と
  Q は 4-4、コンデンサは 4-2)

## LTspice での確かめ

`sim/06-rx-polar.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。1 端子の `dut:` は最後を短絡か開放。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 印 | 周波数 | 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 1 | 30 MHz | R + jX | 22.0 Ω − j34.2 Ω | 22.00 Ω − j34.20 Ω | 合う |
| 1 | 30 MHz | \|Γ\| ∠θ | 0.555 ∠ −103.9° | −5.12 dB (0.555)・−103.9° | 合う |
| 2 | 50.33 MHz | R + jX | 22.0 Ω + j0.0 Ω | 22.00 Ω + j0.00 Ω | 合う |
| 2 | 50.33 MHz | \|Γ\| ∠θ | 0.389 ∠ 180° | −8.20 dB (0.389)・180.0° | 合う |
| 3 | 100 MHz | R + jX | 22.0 Ω + j46.9 Ω | 22.00 Ω + j46.92 Ω | 合う |
| 3 | 100 MHz | \|Γ\| ∠θ | 0.636 ∠ 87.7° | −3.93 dB (0.636)・87.7° | 合う |

</details>

等価の L・C (30 MHz の C = 1 / (2π × 30 MHz × 34.2 Ω) = 155.1 pF、100 MHz の L = 46.9 Ω ÷ (2π × 100 MHz) = 74.7 nH) も算術で合う。

## 出典

自作。

参考: [スミスチャート (Wikipedia)](https://ja.wikipedia.org/wiki/スミスチャート)、[S パラメータ (Wikipedia)](https://ja.wikipedia.org/wiki/Sパラメータ)
