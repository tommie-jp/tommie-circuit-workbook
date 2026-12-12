---
book: denken
chapter: 2
id: 2-14
title: 静電誘導と静電遮へい — 誘導電圧が金網で消える
tier: 200
source: 自作
board: —
---

# 2-14 静電誘導と静電遮へい — 誘導電圧が金網で消える

電圧の掛かった導体 (極板 1) のそばに、どこにもつながらない導体 (極板 2) を置くと、極板 2 の近い側に逆の電荷、
遠い側に同じ電荷が寄り、極板 2 にも電圧が出る (**静電誘導**)。交流なら、極板 2 に誘導電圧が現れ続ける。
2 つの間に金網を入れて**金網を GND につなぐ**と、極板 1 から出る電気力線は金網で止まり、極板 2 の電圧はほぼ消える
(**静電遮へい**)。金網を浮かせたままでは、あまり減らない。AD3 の波形発生器で極板 1 に 100 kHz を掛け、
極板 2 の電圧を Scope で読む。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| C = ε0 (ε はイプシロン) A / d | 平行平板の静電容量 (2-2)。ε0 = 8.854 × 10⁻¹² F/m |
| V2 = V1 C12 / (C12 + C2g) | 極板 2 の誘導電圧。極板間の C12 と、極板 2 と大地の間の C2g の分圧 |
| V2 ≈ V1 C_l / (C_l + C_m2 + C2g) | 網を GND につないだとき。網の目と縁を回る残りの結合 C_l だけが残る |
| Q = C V | 誘導される電荷。電荷は極板 2 の中で分かれるだけで、全体の電荷は 0 のまま |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/circuit/14-electrostatic-shielding.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 極板と網の等価回路 (S1 を閉じると網が GND)
style:
  standard: jis
  pitch: 1.2
parts:
  M1:
    type: device
    at: 2,5
    label: AD3
    pins: [1+, W1, GND, 2+]
    turn: mirror
  C1: capacitor 6,5 9,5 8.85p l=$\mathrm{C_{1m}}$
  C2: capacitor 9,5 12,5 8.85p l=$\mathrm{C_{m2}}$
  C3: capacitor 6,3 12,3 0.1p l=$\mathrm{C_l}$
  S1: switch 9,6 9,8
  C4: capacitor 10.5,6 10.5,8 10p l=$\mathrm{C_{mg}}$
  C5: capacitor 13,5 13,8 30p l=$\mathrm{C_{2g}}$
  G1: ground 9,8
wires:
  - M1.1+ -- 4,4.6 -- 4,5
  - M1.W1 -- 4,5 -- 6,5
  - 6,3 -- 6,5
  - 12,3 -- 12,5
  - 9,5 -- 9,6 -- 10.5,6
  - M1.GND -- 4.5,5.4 -- 4.5,8 -- 9,8 -- 10.5,8 -- 13,8
  - 12,5 -- 13,5 -- 15,5 -- 15,9.5 -- 3.5,9.5 -- 3.5,5.8 -- M1.2+
notes:
  - text 6,5.6 center small: 極板 1
  - text 9,4.4 center small: 網
  - text 12,5.6 center small: 極板 2
```

</details>

- 等価回路。C<sub>1m</sub>・C<sub>m2</sub> は極板と網の間、C<sub>l</sub> は網の目と縁を回る残りの結合、C<sub>mg</sub> は網と大地の間、
  C<sub>2g</sub> は極板 2 と大地の間 (AD3 の入力 24 pF を含む)。網を抜いたときは、C<sub>1m</sub> と C<sub>m2</sub> の代わりに
  極板の間の C12 = 4.43 pF だけになる
- AD3 の W1 (100 kHz、振幅 5 V) を極板 1 に、CH1 (1+) も極板 1 に。CH2 (2+) を極板 2 に。1−・2− は GND
- S1 はワニ口の線で、網を AD3 の GND につなぐか外すか

## 実体配線図

この題は実体配線図を付けない — 基板に挿す部品が無く、極板と網をワニ口の線で AD3 の端子につなぐだけ。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| — | 極板 2 枚 | 10 cm × 10 cm の厚紙にアルミ箔を貼った物。角にワニ口を挟む所を残す |
| — | 台 | 発泡スチロールなど電気を通さない物。極板を立てて間隔 20 mm に保つ |
| — | 金網 | 15 cm × 15 cm の金属の網 (ステンレスかアルミ。目は数 mm)。極板より一回り大きくする |
| — | 比べる網 | 同じ大きさの樹脂の網 (電気を通さない) |
| — | ワニ口の線 | 3 本 (極板 1・極板 2・網) |

## 手順

1. 極板 2 枚を 20 mm の間隔で向かい合わせて立て、極板 1 に W1 と 1+、極板 2 に 2+ をつなぐ
2. 網を入れずに、CH2 の振幅を読む
3. 金網を極板の真ん中に差し込み、どこにもつながずに読む (浮かせた網)
4. 金網をワニ口で GND につないで読む
5. 樹脂の網に替えて読む。手を極板 2 に近づけても読みが変わる (手も大地につながった導体)

## 計器の設定

計器は Analog Discovery 3 (AD3)。W1 で極板 1 に交流を掛け、Scope の 2 ch で極板 1 と極板 2 の電圧を同時に読むため。

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、100 kHz、Amplitude 5 V |
| Scope | CH1 = 極板 1 (2 V/div)、CH2 = 極板 2 (200 mV/div)。Time base 2 µs (µ はマイクロ)/div。Measure で CH2 の Amplitude |

網なしの画面 (図2)。誘導電圧は W1 とほぼ同じ位相 (2.6° 進む) で、振幅は 0.64 V。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/scope/14-electrostatic-shielding.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図2 網なし — 極板 2 (CH2) に 0.64 V が誘導される
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: sine 100kHz 5V, range: 2V/div}
ch2: {wave: sine 100kHz 643mV phase 2.6deg, range: 200mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

汎用の計器への読み替えの全体は [回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)。2 ch とも GND 基準なので
回路はそのままでよいが、**プローブで C2g が変わる**。

- 信号発生器は High-Z、Sine、100 kHz、振幅 5 V (10 Vpp) で極板 1 へ。CH1 の先端も極板 1
- CH2 は ×10 のプローブ (10 MΩ (メガオーム) ∥ 十数 pF) で極板 2 へ。C2g が 30 pF から十数 pF に減るので、誘導電圧は
  0.64 V より大きく出る (C2g = 15 pF なら 1.1 V、計算値)。比べるのは網の有無の比なので、プローブを替えずに測る
- グランドクリップは発生器の GND と同じ所。網を GND につなぐ線も同じ所へ

## 見るべき値

計算値 (図1 の等価回路。C<sub>mg</sub> = 10 pF・C<sub>l</sub> = 0.1 pF・C2g = 30 pF は仮定で、極板の縁の容量は入れていない)。

| 状態 | CH2 の振幅 | 網なしとの比 |
| --- | --- | --- |
| 網なし | 643 mV | 1 |
| 金網を入れ、浮かせる | 405 mV | 0.63 |
| 金網を GND につなぐ | 12.8 mV | 0.020 |
| 樹脂の網 | 643 mV (網なしとほぼ同じ) | 1 |

分かること:

- **金網を GND につなぐと誘導電圧は 1/50 に落ちる。** 極板 1 からの電気力線が網で終わり、網の電荷は GND から
  出入りするので、極板 2 まで届かない。残るのは網の目と縁を回る分 (C<sub>l</sub>) だけ
- **浮かせた金網では、あまり減らない。** 網そのものが極板 1 から誘導を受けて電圧を持ち、それが極板 2 に誘導する。
  減る分は C<sub>mg</sub> で網の電圧が少し下がるだけ。遮へいは**接地して**初めて効く
- 誘導電圧は C12 と C2g の分圧なので、周波数を変えてもほとんど変わらない (100 kHz で 1 MΩ の入力抵抗は
  C2g のリアクタンス 53 kΩ より十分大きい)。周波数を 1 kHz に下げると 1 MΩ が効き、CH2 は小さくなる
- 樹脂の網は導体ではないので遮へいしない。誘電体を入れると、むしろ C12 はわずかに増える (2-16)
- 信号線のシールド線、計器の金属のケース、送電線の下の静電誘導の対策は、どれも「導体で囲むか間に置いて接地する」

## LTspice での確かめ

`sim/14-electrostatic-shield.cir` で図1 の等価回路を 100 kHz の AC 解析にかけた (3 つの状態を 1 つの回路に並べた)。
C<sub>mg</sub>・C<sub>l</sub>・C2g の値は仮定。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 網なし (C12 = 4.43 pF) | 643 mV、2.6° 進み | 642.6 mV、2.65° | 合う |
| 浮かせた金網 | 405 mV | 404.8 mV | 合う |
| 接地した金網 | 12.8 mV | 12.83 mV | 合う |
| W1 の電流 (接地した網) | 0.03 mA 以下 | 0.028 mA | 合う |
| 網なしの分圧 5 V × 4.43 / (4.43 + 30) | 643 mV | 643.3 mV (算術) | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [静電誘導](https://ja.wikipedia.org/wiki/%E9%9D%99%E9%9B%BB%E8%AA%98%E5%B0%8E)、[電磁シールド](https://ja.wikipedia.org/wiki/%E9%9B%BB%E7%A3%81%E3%82%B7%E3%83%BC%E3%83%AB%E3%83%89)
