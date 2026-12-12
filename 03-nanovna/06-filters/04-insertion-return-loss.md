---
book: nanovna
chapter: 6
id: 6-4
title: 挿入損失と反射損失 (S21 と S11)
tier: 50
source: 自作
board: PF
device: H4
---

# 6-4 挿入損失と反射損失 (S21 と S11)

フィルタの通過帯域は「S21 が 0 dB」ではなく、実際は必ず少し落ちる。落ちる理由が
**反射** (入口で跳ね返って入らない分、S11) なのか、**損失** (部品の中で熱になる分)
なのかを、6-1 と同じ 7 次ローパスで、コイルの Q を入れて見分ける。

## この実験で確かめる式

入った電力を 1 とすると、**|S21|² + |S11|² + (損失で消える分) = 1**。
コイルが無損失なら |S21|² + |S11|² = 1 (反射と透過だけで電力保存)。
コイルに直列抵抗 (ESR = ωL (ω はオメガ) / Q) を入れると、その差が熱になって消える分になる。

Q = 60 のコイル (330 nH・560 nH) の ESR は、周波数ごとに **ESR = 2π (π はパイ) f L / 60**
で計算する (10 MHz で 330 nH なら ESR ≈ 0.35 Ω (オーム))。

## 回路図

6-1 と同じ 7 次ローパス (図の部品番号で C1 = C4 = 47 pF、L1 = L3 = 330 nH、C2 = C3 = 200 pF、L2 = 560 nH)。
200 pF は 6-1 と同じく 100 pF を 2 個並列にする。
コイルに Q = 60 の損失があるとみなす (回路図では理想の記号のまま、値だけ同じ)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/circuit/04-insertion-return-loss.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 7 次 LC ローパス (コイルに Q 60 を仮定)
parts:
  J1: sma 2,2 mirror CH0
  C1: capacitor 4,2 4,4 47p
  L1: inductor 5,2 7,2 330n
  C2: capacitor 8,2 8,4 200p
  L2: inductor 9,2 11,2 560n
  C3: capacitor 12,2 12,4 200p
  L3: inductor 13,2 15,2 330n
  C4: capacitor 16,2 16,4 47p
  J2: sma 18,2 CH1
  G1: ground 2,3
  G2: ground 4,4
  G3: ground 8,4
  G4: ground 12,4
  G5: ground 16,4
  G6: ground 18,3
wires:
  - J1.1 -- 4,2 -- 5,2
  - 7,2 -- 8,2 -- 9,2
  - 11,2 -- 12,2 -- 13,2
  - 15,2 -- 16,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 18,3
```

</details>

## 実体配線図

6-1 と同じ治具 (端面 SMA 2 つの perfboard)。C2・C3 (200 pF) は 100 pF 2 個の並列 (C2a・C2b、C3a・C3b)。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/perfboard/04-insertion-return-loss.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 34x10
  slots: on
title: 図2 perfboard に組む (6-1 と同じ治具)
parts:
  J1: sma/female-edge e1 f0
  C1: capacitor e3 f3 47p
  L1: inductor e5 e9 330n
  C2a: capacitor e10 f10 100p
  C2b: capacitor e12 f12 100p
  L2: inductor e13 e18 560n
  C3a: capacitor e19 f19 100p
  C3b: capacitor e21 f21 100p
  L3: inductor e22 e26 330n
  C4: capacitor e28 f28 47p
  J2: sma/female-edge e34 f35
wires:
  - e1 -- e3
  - e3 -- e5
  - e9 -- e10
  - e10 -- e12
  - e12 -- e13
  - e18 -- e19
  - e19 -- e21
  - e21 -- e22
  - e26 -- e28
  - e28 -- e34
  - f0 -- f2 black
  - f2 -- h2 black
  - h2 -- h3 black
  - h3 -- f3 black
  - h3 -- h10 black
  - h10 -- f10 black
  - h10 -- h12 black
  - h12 -- f12 black
  - h12 -- h19 black
  - h19 -- f19 black
  - h19 -- h21 black
  - h21 -- f21 black
  - h21 -- h28 black
  - h28 -- f28 black
  - h28 -- h33 black
  - f35 -- f33 black
  - f33 -- h33 black
```

</details>

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜35 MHz (通過帯域とその端。S21 が落ち始める所まで入れる) |
| 点数 | 151 |
| 校正 | SOLT |
| 表示 | S21 の Log Mag、S11 の Log Mag |

コイルに ESR (Q = 60) を入れた**見えるはずの画面**。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/vna/04-insertion-return-loss.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-35M 151
title: 図3 通過帯域の S21・S11 (コイル Q 60) — 端に近いほど S11 が上がる
dut:
  - shunt C 47p
  - series L 330n esr 0.35
  - shunt C 200p
  - series L 560n esr 0.59
  - shunt C 200p
  - series L 330n esr 0.35
  - shunt C 47p
traces:
  - S21 logmag
  - S11 logmag
markers:
  - 1M
  - 10M
  - 20M
  - 25M
```

</details>

- ESR は 10 MHz での値 (2π × 10 MHz × L / 60) を代表値として一定に置いた
  簡略化。実際は周波数に比例して増える (見るべき値の表は周波数ごとに計算し直した値)
- 通過帯域でも S21 は 0 dB に届かない。届かない分は S11 (反射) と、コイルで
  熱になる分の合計

## 見るべき値

計算値。ESR は各周波数で ωL/60 として計算し直している (フェンスの図は
10 MHz の代表値で簡略化しているので、この表の数値の方が正確)。

| 周波数 | S21 | S11 | \|S21\|² + \|S11\|² | 熱になる分 |
| --- | --- | --- | --- | --- |
| 1 MHz | −0.01 dB | −56.0 dB | 0.9974 | 0.26 % |
| 10 MHz | −0.12 dB | −41.4 dB | 0.9736 | 2.64 % |
| 20 MHz | −0.34 dB | −19.0 dB | 0.9375 | 6.25 % |
| 25 MHz | −1.23 dB | −8.2 dB | 0.9036 | 9.64 % |
| 30 MHz | −5.32 dB | −2.3 dB | 0.8787 | 12.13 % |

- 通過帯域の低い所 (1 MHz) では反射も損失もごくわずかで、ほぼ全部が通る
- カットオフに近づくほど**反射も損失も両方増える** — 反射が増えるのは
  素子のリアクタンスが 50 Ω からずれ始めるため、損失が増えるのはコイルを流れる
  電流 (と ESR で消える電力) が増えるため
- 挿入損失 (測った S21 の dB) だけを見ても、原因が反射か損失かは分からない。
  S11 も同時に見て、\|S21\|² + \|S11\|² が 1 よりどれだけ小さいかで損失分を見積もる

## LTspice での確かめ

`sim/04-insertion-return-loss.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 1 MHz | S21 / S11 | −0.11 dB / −37.91 dB | −0.11 dB / −37.91 dB | 合う |
| 図3 | 10 MHz | S21 / S11 | −0.12 dB / −41.29 dB | −0.12 dB / −41.29 dB | 合う |
| 図3 | 20 MHz | S21 / S11 | −0.20 dB / −18.90 dB | −0.20 dB / −18.90 dB | 合う |
| 図3 | 25 MHz | S21 / S11 | −0.97 dB / −7.98 dB | −0.97 dB / −7.98 dB | 合う |

4 点すべて図の読み値と合う。

上の表は図の `dut:` (ESR を 10 MHz の値で固定) との比べで、本文の「見るべき値」の表は ESR を周波数ごとに ωL/60 に取り直した値。
こちらも同じ回路で、ESR を各周波数で ωL/60 に置いて LTspice で解き直した。

| 周波数 | S21 (本文の表) | S21 (LTspice) | S11 (本文の表) | S11 (LTspice) | 判定 |
| --- | --- | --- | --- | --- | --- |
| 1 MHz | −0.01 dB | −0.01 dB | −56.0 dB | −56.0 dB | 合う |
| 10 MHz | −0.12 dB | −0.12 dB | −41.4 dB | −41.4 dB | 合う |
| 20 MHz | −0.34 dB | −0.34 dB | −19.0 dB | −19.0 dB | 合う |
| 25 MHz | −1.23 dB | −1.23 dB | −8.2 dB | −8.2 dB | 合う |
| 30 MHz | −5.32 dB | −5.32 dB | −2.3 dB | −2.3 dB | 合う |

</details>

## 出典

自作。

参考: [S パラメータ (Wikipedia)](https://ja.wikipedia.org/wiki/Sパラメータ)、[Insertion loss (Wikipedia)](https://en.wikipedia.org/wiki/Insertion_loss)、[Return loss (Wikipedia)](https://en.wikipedia.org/wiki/Return_loss)
