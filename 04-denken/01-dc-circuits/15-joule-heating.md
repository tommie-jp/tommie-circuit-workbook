---
book: denken
chapter: 1
id: 1-15
title: ジュールの法則 — 抵抗の発熱と温度上昇
tier: 200
source: 自作 (サーミスタの定数は SEMITEC 103AT-2 の値)
board: BB
---

# 1-15 ジュールの法則 — 抵抗の発熱と温度上昇

抵抗に電流 I を流すと、毎秒 P = I² R (ジュール) の熱が出る (**ジュールの法則**)。t 秒では Q = I² R t。
**電流を半分にすると熱は 1/4** になる。抵抗は熱を出しながら周りの空気へ逃がし、出る熱と逃げる熱が釣り合う温度で止まる。
止まった温度の上がり幅 ΔT (デルタ T) は電力に比例し (ΔT = θ P、θ (シータ) は熱抵抗)、そこへ近づく速さは抵抗の熱容量で決まる。

この題では、5 W のセメント抵抗 RH (33 Ω (オーム)) に 5 V を掛けた場合と、同じ 33 Ω を直列に入れて電流を半分にした場合で、
RH の温度の上がり方をサーミスタで測る。**電流が半分なら温度上昇は 1/4** になることを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| P = I² R = V² / R | 抵抗で熱になる電力 (W = J/s) |
| Q = P t | t 秒の発熱 (J)。0.76 W を 10 分なら 455 J |
| ΔT<sub>∞</sub> = θ P | 落ち着いた温度上昇。θ は熱抵抗 (K/W) |
| ΔT(t) = ΔT<sub>∞</sub> (1 − e<sup>−t/τ</sup>) | 温度は時定数 τ (タウ) = 熱容量 × θ で近づく (5 章の RC の充電と同じ形) |
| T = 1 / (1/298.15 + ln(R<sub>T</sub>/10 kΩ) / B) − 273.15 | サーミスタの抵抗 R<sub>T</sub> から温度 (°C) を出す (B 定数の式) |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/15-joule-heating.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 RH に 5 V を掛け、S1 を開くと RS が入って電流が半分になる
style:
  standard: jis
  pitch: 1.2
parts:
  VCC: vcc 2,1 5V
  S1: switch 2,1 6,1
  RS: resistor 2,3 6,3 33
  RH: resistor 8,1 8,5 33
  M1: voltmeter 10,1 10,5 l=$\mathrm{CH1}$
  G1: ground 8,5
  VCC2: vcc 13,1 5V
  RF: resistor 13,1 13,3 10k
  TH: thermistor-ntc 13,3 13,5 10k
  M2: voltmeter 15,3 15,5 l=$\mathrm{CH2}$
  G2: ground 13,5
wires:
  - 2,1 -- 2,3
  - 6,1 -- 6,3
  - 6,1 -- 8,1 -- 10,1
  - 8,5 -- 10,5
  - 13,3 -- 15,3
  - 13,5 -- 15,5
```

</details>

- 左が発熱の回路。電源は 5 V の USB の AC アダプタ。S1 を閉じると RS が短絡され、RH に 5 V が掛かる (0.152 A)。
  S1 を開くと RS が直列に入り、電流は半分の 0.076 A
- 右が温度を測る回路。サーミスタ TH (10 kΩ・B = 3435) を RH の胴に貼り、10 kΩ の RF と分圧して AD3 の V+ (5 V) から測る。
  熱くなると TH の抵抗が下がり、CH2 の電圧が下がる
- CH1 は RH の電圧。電力は CH1² / 33 Ω

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| RH | セメント抵抗 5 W | 33 Ω。発熱させる相手。最大 0.76 W |
| RS | セメント抵抗 5 W | 33 Ω。電流を半分にするため (0.19 W) |
| S1 | スライドスイッチ | 1 A 以上。無ければ線を挿して閉じる |
| TH | NTC サーミスタ | 10 kΩ (25 °C)・B = 3435 K (SEMITEC 103AT-2 など)。耐熱のテープ (カプトンテープ) で RH の胴の真ん中に貼る |
| RF | 抵抗 (1/4 W) | 10 kΩ |
| J1 | USB-C の受け口の DIP 化基板 | 1 個。D+・D− は使わない |
| — | 電源 | 5 V の USB の AC アダプタ (0.5 A 以上)。0.15 A × 5 V = 0.76 W で、USB 給電の Supplies の目安 (2 レールで 1 W) にも収まるので AD3 の V+ からでもよい。サーミスタの側は AD3 の V+ |

電流 0.152 A は、ブレッドボードの 1 穴の 200 mA に収まる。**RH は 60 °C を超えるので素手で触らない**。
RH はリードを長めに残し、胴をブレッドボードから 1 cm ほど浮かせて挿す (ブレッドボードの樹脂を温めないため)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/breadboard/15-joule-heating.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 発熱の回路 (上) と温度を測る回路 (下)
board: half
parts:
  J1: usb-c/female e3 e4 e5 e6
  S1: switch b10 b19 cap=above
  RS: resistor c10 c19 33
  RH: resistor g19 g28 33
  RF: resistor g5 g9 10k
  TH: thermistor-ntc h9 h14 10k
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3
    pins: [V+, 2+, GND, 2-, 1+, 1-]
wires:
  - a3 -- -t3 black
  - a6 -- +t6 red
  - +t10 -- a10 red
  - e19 -- f19 orange
  - j28 -- -b28 black
  - -t30 -- -b30 black
  - j14 -- -b14 black
  - AD.V+ -- j5 red
  - AD.2+ -- j9 blue
  - AD.GND -- -b12 black
  - AD.2- -- -b16 black
  - AD.1+ -- j19 orange
  - AD.1- -- -b25 black
notes:
  - text small: TH は RH の胴に貼る (図では RH の脇に置いた)。RH・RS は 5 W のセメント抵抗
```

</details>

- 上のブロック: USB-C の 5 V (+ レール) から 10 列へ。RS (10〜19 列) と、それをまたぐ S1 (10 列と 19 列)。19 列を橙の線で下のブロックへ渡す
- 下のブロック: RH は 19〜28 列で、28 列から − レールへ。上下の − レールは 30 列でつなぐ
- 温度の回路は左下: AD3 の V+ を 5 列へ、RF (5〜9 列) と TH (9〜14 列)、14 列から − レールへ。CH2 は 9 列
- CH1 は RH の上 (19 列) と GND

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V (サーミスタの分圧だけ。0.25 mA) |
| Scope | CH1 (RH の電圧)・CH2 (サーミスタ) とも DC、1 V/div。時間の変化は 0-8 のデータロガー (Logger) で 1 秒ごとに 20 分記録する |
| Math | CH1 × CH1 / 33 (単位 W) で RH の電力 |

手順: 1) S1 を開いた (RS が入った) まま USB をつなぎ、20 分記録する。2) USB を抜き、RH が室温に戻るまで (20 分ほど) 待つ。
3) S1 を閉じて同じく 20 分記録する。どちらも記録を始める前の CH2 (室温) を読んでおく。

この題はオシロの画面の図を付けない — 変化が数分から十数分と遅いので、ロガーで記録した温度の時間のグラフ (図3) にする。

## 見るべき値

計算値。**RH の熱抵抗 θ = 50 K/W、熱容量 3 J/K (時定数 τ = 150 s) と仮定した** (5 W のセメント抵抗の目安。品と置き方で変わる)。室温 25 °C。

| 状態 | RH の電圧 (CH1) | 電流 | RH の電力 | 10 分の発熱 | 落ち着いた温度上昇 | RH の温度 | CH2 (サーミスタ) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 記録の前 | 0 | 0 | 0 | — | 0 | 25.0 °C | 2.50 V |
| S1 開 (RS あり) | 2.50 V | 75.8 mA | 0.189 W | 114 J | 9.5 K | 34.5 °C | 2.06 V |
| S1 閉 (RS なし) | 5.00 V | 151.5 mA | 0.758 W | 455 J | 37.9 K | 62.9 °C | 1.07 V |

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/graph/15-joule-heating.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図3 RH の温度。電流を 2 倍にすると温度上昇は 4 倍 (計算値、θ と熱容量は仮定)
x: 時間 min 0..20
y: RH の温度 °C 20..70
lines:
  S1 閉 0.758 W °C: 25 + 37.9 * (1 - exp(-x / 2.5))
  S1 開 0.189 W °C: 25 + 9.47 * (1 - exp(-x / 2.5))
notes:
  - mark 2.5
  - mark 15
```

</details>

図3 の印は、時定数の 2.5 分 (上がり幅の 63 %) と、ほぼ落ち着いた 15 分。2.5 分で S1 閉は 49.0 °C、S1 開は 31.0 °C。

分かること:

- **電流が 2 倍 (75.8 → 151.5 mA) で、電力も温度上昇も 4 倍** (0.189 → 0.758 W、9.5 → 37.9 K)。P = I² R の 2 乗が温度に出る
- 温度上昇を電力で割ると、どちらも 50 K/W になる。これが RH の熱抵抗 θ。測った 2 つの θ が合えば、ΔT が P に比例していると言える
- 発熱 Q = P t は時間に比例して増え続けるが、温度は止まる。止まった後の熱は全部周りへ逃げている。熱を逃がさず溜めた分から比熱を求めるのが 11-9
- 2.5 分 (τ) で 63 %、5τ (12.5 分) で 99 % まで上がる。記録は 20 分あれば足りる
- サーミスタの読み (CH2) から温度を出すときは R<sub>T</sub> = 10 kΩ × CH2 / (5 V − CH2) を B 定数の式に入れる。
  2.06 V → 7.01 kΩ → 34.5 °C、1.07 V → 2.73 kΩ → 62.9 °C

## LTspice での確かめ

`sim/15-joule-heating.cir` で、熱を電気の回路に置き換えて (熱抵抗 50 K/W を 50 Ω、熱容量 3 J/K を 3 F、RH の電力を電流源) 1200 秒の過渡解析をした。
サーミスタは B 定数の式の抵抗。θ と熱容量は本文の仮定で、熱の動きそのものを確かめたのではない。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| S1 閉の電流・電力 | 151.5 mA・0.758 W | 151.5 mA・0.7575 W | 合う |
| S1 開の電流・電力 | 75.8 mA・0.189 W | 75.76 mA・0.1894 W | 合う |
| 落ち着いた温度上昇 (S1 閉 / 開) | 37.9 K / 9.5 K | 37.86 K / 9.47 K (20 分後) | 合う |
| 2.5 分 (150 s) の温度上昇 (S1 閉 / 開) | 24.0 K / 6.0 K (63 %) | 23.95 K / 5.99 K | 合う |
| CH2 (記録の前 / S1 開 / S1 閉) | 2.50 V / 2.06 V / 1.07 V | 2.500 V / 2.061 V / 1.072 V | 合う |

</details>

## 出典

自作。サーミスタの B 定数と抵抗は SEMITEC の
[AT サーミスタ](https://www.semitec.co.jp/products/thermo/thermistor/at/) の 103AT-2 の値。

参考: [ジュールの法則](https://ja.wikipedia.org/wiki/%E3%82%B8%E3%83%A5%E3%83%BC%E3%83%AB%E3%81%AE%E6%B3%95%E5%89%87)、[サーミスタ](https://ja.wikipedia.org/wiki/%E3%82%B5%E3%83%BC%E3%83%9F%E3%82%B9%E3%82%BF)
