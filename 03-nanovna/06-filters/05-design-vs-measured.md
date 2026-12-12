---
book: nanovna
chapter: 6
id: 6-5
title: 設計と実測 — バターワース vs チェビシェフ
tier: 50
source: 自作
board: PF
device: H4
---

# 6-5 設計と実測 — バターワース vs チェビシェフ

同じ 5 次・同じカットオフ 30 MHz でも、フィルタの**種類**で通過帯域と遮断の形が
変わる。バターワース (最平坦) は通過帯域が平らな代わりに遮断が緩やか、
チェビシェフ (等リップル) は通過帯域に**わずかな波打ち**を許す代わりに遮断が急。
ここではチェビシェフ (リップル 0.5 dB) を実際に作り、バターワースは計算だけで比べる。

## この実験で確かめる式

5 次チェビシェフ (リップル 0.5 dB) の正規化定数は
g1 = g5 = 1.7058、g2 = g4 = 1.2296、g3 = 2.5409。
バターワース (6-1・6-4 と同じ考え方) は g1 = g5 = 0.618、g2 = g4 = 1.618、g3 = 2.000。

C・L の式は 6-1 と同じ (**C = g/(2π (π はパイ) f_c R)**、**L = g R/(2π f_c)**)。
f_c = 30 MHz、R = 50 Ω (オーム) での計算値と、E12 系列に丸めた値:

| 種類 | C1 = C5 | L2 = L4 | C3 |
| --- | --- | --- | --- |
| バターワース (計算値→丸め) | 65.6 pF → 68 pF | 429.2 nH → 390 nH | 212.2 pF → 220 pF |
| チェビシェフ 0.5 dB (計算値→丸め) | 181.0 pF → 180 pF | 326.2 nH → 330 nH | 269.6 pF → 270 pF |

バターワースの L は 430 nH (E24) ではなく E12 の 390 nH に丸めた。L が 1 割小さいぶん、
−3 dB は設計の 30 MHz より少し上の 31.3 MHz になる (計算値)。

## 回路図

**作るのはチェビシェフ**。バターワースは比べるための参考 (計算だけ)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/circuit/05-design-vs-measured-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 5 次チェビシェフ 0.5 dB ローパス (作る方)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 180p
  L1: inductor 5,2 7,2 330n
  C2: capacitor 8,2 8,4 270p
  L2: inductor 9,2 11,2 330n
  C3: capacitor 12,2 12,4 180p
  J2: sma 14,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 14,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 14,3
```

</details>

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/circuit/05-design-vs-measured-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 5 次バターワース ローパス (計算だけの参考)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 68p
  L1: inductor 5,2 7,2 390n
  C2: capacitor 8,2 8,4 220p
  L2: inductor 9,2 11,2 390n
  C3: capacitor 12,2 12,4 68p
  J2: sma 14,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 14,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 14,3
```

</details>

- 回路の形 (5 次 π 型) は同じ。**値の比だけが違う**。チェビシェフは両端の C が
  大きく真ん中の C との差が小さい (だから通過帯域で反射が波打つ)

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/perfboard/05-design-vs-measured.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 26x10
  slots: on
title: 図3 perfboard に組む (チェビシェフ)
parts:
  J1: sma/female-edge e1 f0
  C1: capacitor e3 f3 180p
  L1: inductor e5 e9 330n
  C2: capacitor e11 f11 270p
  L2: inductor e13 e17 330n
  C3: capacitor e19 f19 180p
  J2: sma/female-edge e26 f27
wires:
  - e1 -- e3
  - e3 -- e5
  - e9 -- e11
  - e11 -- e13
  - e17 -- e19
  - e19 -- e26
  - f0 -- f2 black
  - f2 -- h2 black
  - h2 -- h3 black
  - h3 -- f3 black
  - h3 -- h11 black
  - h11 -- f11 black
  - h11 -- h19 black
  - h19 -- f19 black
  - h19 -- h25 black
  - f27 -- f25 black
  - f25 -- h25 black
```

</details>

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜50 MHz |
| 点数 | 301 |
| 校正 | SOLT |
| 表示 | S21 の Log Mag |

チェビシェフ (作る方) の**見えるはずの画面**。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/vna/05-design-vs-measured-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-50M 301
title: 図4 チェビシェフ 0.5 dB (丸め後) — 35 MHz で −10.5 dB。塗りは 30 MHz まで
dut:
  - shunt C 180p
  - series L 330n
  - shunt C 270p
  - series L 330n
  - shunt C 180p
traces:
  - S21 logmag
markers:
  - 10M
  - 28M
  - 30M
  - 35M
notes:
  - band 1M 30M
```

</details>

バターワース (参考) の**計算だけの画面**。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/vna/05-design-vs-measured-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-50M 301
title: 図5 バターワース (計算のみ) — 35 MHz で −6.0 dB。塗りは 30 MHz まで
dut:
  - shunt C 68p
  - series L 390n
  - shunt C 220p
  - series L 390n
  - shunt C 68p
traces:
  - S21 logmag
markers:
  - 10M
  - 28M
  - 30M
  - 35M
notes:
  - band 1M 30M
```

</details>

- チェビシェフは通過帯域 (1〜28 MHz あたり) に**0.5 dB 弱の波打ち**が見える
  (マーカー 1 と 2 で −0.47 dB と −0.01 dB。丸めのせいでリップルの谷が少しずれる)
- 35 MHz でチェビシェフは −10.5 dB、バターワースは −6.0 dB。**同じ 5 次でも
  チェビシェフの方が遮断が急**

## 見るべき値

計算値。

| 周波数 | バターワース S21 | チェビシェフ S21 |
| --- | --- | --- |
| 10 MHz | −0.02 dB | −0.47 dB (リップルの谷) |
| 20 MHz | −0.12 dB | −0.13 dB |
| 28 MHz | −1.29 dB | −0.01 dB (リップルの山) |
| 30 MHz (設計カットオフ) | −2.20 dB | −0.68 dB |
| 35 MHz | −6.01 dB | −10.45 dB |
| 40 MHz | −11.00 dB | −19.72 dB |
| 50 MHz | −20.64 dB | −32.76 dB |

- チェビシェフは通過帯域の途中 (28 MHz) で **−0.01 dB まで戻る** — これがリップルの山
- 30 MHz から上ではチェビシェフの方が速く落ちる。**リップルを許した分だけ
  遮断が急になる**のがチェビシェフの設計思想
- 同じ次数・同じカットオフでも部品の値の比が違うだけで特性が変わることが、
  実測 (チェビシェフ) と計算 (バターワース) の比較から分かる

## LTspice での確かめ

`sim/05-design-vs-measured.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図4 | 10 MHz | S21 | −0.47 dB | −0.47 dB | 合う |
| 図4 | 28 MHz | S21 | −0.01 dB | −0.01 dB | 合う |
| 図4 | 30 MHz | S21 | −0.68 dB | −0.68 dB | 合う |
| 図4 | 35 MHz | S21 | −10.45 dB | −10.45 dB | 合う |
| 図5 | 10 MHz | S21 | −0.02 dB | −0.02 dB | 合う |
| 図5 | 28 MHz | S21 | −1.29 dB | −1.29 dB | 合う |
| 図5 | 30 MHz | S21 | −2.20 dB | −2.20 dB | 合う |
| 図5 | 35 MHz | S21 | −6.01 dB | −6.01 dB | 合う |

</details>

8 点すべて図の読み値と合う。

## 出典

自作。5 次バターワース・チェビシェフ (0.5 dB) の g 値は[標準的なフィルタ設計表](https://en.wikipedia.org/wiki/Prototype_filter)による。
