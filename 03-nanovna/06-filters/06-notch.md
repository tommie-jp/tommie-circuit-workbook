---
book: nanovna
chapter: 6
id: 6-6
title: ノッチ
tier: 50
source: 自作
board: PF
device: H4
---

# 6-6 ノッチ

信号が通る道はそのままにして、**特定の 1 点だけ**を強く落とすのがノッチ (帯除去)。
直列共振の LC を**シャント**に 1 個入れるだけで作れる。共振周波数でその枝の
インピーダンスがほぼ 0 になり、信号を地に逃がす。ここは FM 放送帯の代表として
98 MHz を狙う。

## この実験で確かめる式

直列 LC が共振する周波数は **f₀ = 1 / (2π√(LC) (π はパイ))**。
L = 47 nH、C = 56 pF なら f₀ = 1 / (2π√(47n × 56p)) ≈ **98.1 MHz**
(どちらも E24 系列の実在の値)。

ノッチの深さはコイルの Q で決まる。Q = 50 のコイルの共振点での ESR は
**ESR = 2π f₀ L / Q ≈ 0.58 Ω (オーム)**。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/circuit/06-notch.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 直列共振をシャントに入れたノッチ
parts:
  J1: sma 2,2 mirror CH0
  L1: inductor 4,2 4,4 47n
  C1: capacitor 4,4 4,6 56p
  J2: sma 6,2 CH1
  G1: ground 2,3
  G2: ground 4,6
  G3: ground 6,3
wires:
  - J1.1 -- 4,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 6,3
```

</details>

- J1 と J2 の間は直結 (スルー)。L1・C1 の直列共振枝が 4,2 から地へ落ちているだけ

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/perfboard/06-notch.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 perfboard に組む (端面 SMA 2 つ)
parts:
  J1: sma/female-edge a10 09
  L1: inductor h10 h8 47n
  C1: capacitor h7 h5 56p
  J2: sma/female-edge x10 y9
wires:
  - a10 -- h10
  - h10 -- x10
  - h8 -- h7
  - h5 -- h3
  - 09 -- b9 black
  - b9 -- b3 black
  - y9 -- n9 black
  - n9 -- n3 black
  - b3 -- h3 black
  - h3 -- n3 black
```

</details>

- L1・C1 は 10 行 (信号) から下へ 2 段ずつ (8・7・5 行) 伸ばし、3 行の GND バスへ落とす

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜200 MHz |
| 点数 | 201 |
| 校正 | SOLT |
| 表示 | S21 の Log Mag |

コイルの Q = 50 (ESR 0.58 Ω) を入れた**見えるはずの画面**。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/06-filters/vna/06-notch.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-200M 201
title: 図3 98 MHz ノッチの S21 (コイル Q 50) — FM 帯を 12 dB 以上落とす
dut:
  - shunt C 56p esl 47n esr 0.58
traces:
  - S21 logmag
markers:
  - 88M
  - 98.1M
  - 108M
  - 144M
notes:
  - band 88M 108M: FM 放送帯
```

</details>

- ノッチの底は約 **−32.9 dB** (98.1 MHz)。FM 放送帯 (88〜108 MHz) の端でも
  −12〜−13 dB 落ちる。1 段だけなので裾は広い
- 144 MHz (2m バンド) では −3.5 dB まで戻る。裾を狭くしたいなら、同じ f₀ のまま
  L を大きく C を小さくする (共振の前後でリアクタンスが速く変わり、ノッチが細くなる)

## 見るべき値

計算値。

| 周波数 | S21 | 分かること |
| --- | --- | --- |
| 1 MHz | 約 0 dB | 通過帯域 (ノッチから遠い) |
| 88 MHz | −12.4 dB | FM 帯の下端 |
| 98.1 MHz | −32.9 dB | ノッチの底 (共振周波数) |
| 108 MHz | −13.4 dB | FM 帯の上端 |
| 144 MHz | −3.5 dB | 2m バンド。まだ 1 dB 以上落ちている (1 段の裾の広さ) |

コイルを無損失 (Q → ∞) にすると底は理論上 −∞ dB (完全に落とす) に近づくが、
実物には必ず ESR があるので、**底の深さは Q で頭打ちになる**。

## LTspice での確かめ

`sim/06-notch.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 88 MHz | S21 | −12.38 dB | −12.38 dB | 合う |
| 図3 | 98.1 MHz | S21 | −32.89 dB | −32.89 dB | 合う |
| 図3 | 108 MHz | S21 | −13.38 dB | −13.38 dB | 合う |
| 図3 | 144 MHz | S21 | −3.54 dB | −3.54 dB | 合う |

</details>

4 点すべて図の読み値と合う。

## 出典

自作。

参考: [バンドストップフィルタ (Wikipedia)](https://ja.wikipedia.org/wiki/ノッチフィルタ)、[S パラメータ (Wikipedia)](https://ja.wikipedia.org/wiki/Sパラメータ)
