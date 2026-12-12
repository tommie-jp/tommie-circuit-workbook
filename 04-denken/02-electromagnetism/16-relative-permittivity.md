---
book: denken
chapter: 2
id: 2-16
title: 比誘電率 — 同じ電極で空気・紙・プラスチック
tier: 200
source: 自作
board: —
---

# 2-16 比誘電率 — 同じ電極で空気・紙・プラスチック

平行平板コンデンサの容量は、極板の間を誘電体で満たすと**比誘電率 εr (ε はイプシロン) 倍**になる (2-2)。
2-2 では間隔ごと誘電体を替えたので、間隔の違いと誘電率の違いが混ざっていた。この題では間隔を 2 mm に固定し、
間に入れる物だけを空気・紙の束・アクリル板と替える。容量の比 C / C_空気 がそのまま εr になる。
容量はテスターでなく AD3 で測る。極板に 100 kHz を掛け、流れる電流を 1 kΩ (オーム) で読む。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| C = ε0 εr A / d | 平行平板の容量。ε0 = 8.854 × 10⁻¹² F/m、A は極板の面積、d は間隔 |
| εr = C / C_空気 | 同じ極板・同じ間隔で、誘電体を入れた容量と空気の容量の比 |
| I = V_R / R_ref、C = I / (ω (オメガ) V_C) | R_ref の電圧から電流、極板の電圧 V_C (= W1 − V_R のベクトルの差) から容量 |
| C = ε0 A / (d / εr + t_a) | 極板と誘電体の間に空気の層 (合計 t_a) が残ったとき。測った εr は表の値より小さく出る |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/circuit/16-relative-permittivity.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 極板のコンデンサに流れる電流を Rref で読む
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
  Cx: capacitor 6,4 9,4 l=$\mathrm{C_x}$
  Rr: resistor 9,4 9,7 1k l=$\mathrm{R_{ref}}$
  G1: ground 9,7
wires:
  - M1.1+ -- 4,4.6 -- 4,4 -- 5,4
  - 5,4 -- 6,4
  - M1.W1 -- 5,5 -- 5,4
  - M1.GND -- 4.5,5.4 -- 4.5,7 -- 9,7
  - 9,4 -- 11,4 -- 11,8.5 -- 3.5,8.5 -- 3.5,5.8 -- M1.2+
notes:
  - text 7.5,3.2 center small: 極板 2 枚 (15 cm 角、間隔 2 mm)
```

</details>

- AD3 の W1 (Sine、100 kHz、振幅 2 V) を一方の極板に。CH1 (1+) も同じ極板
- もう一方の極板と GND の間に R_ref = 1 kΩ。CH2 (2+) が R_ref の電圧で、電流 = CH2 / 1 kΩ
- R_ref が極板と GND の間にあるので、極板と大地の間の浮遊容量や AD3 の入力 (24 pF) は R_ref (1 kΩ) と並ぶだけで、
  C_x の読みにほとんど入らない

## 実体配線図

この題は実体配線図を付けない — 極板は基板に挿せず、基板に載る部品は R_ref 1 本だけ。R_ref はワニ口の線で、
極板と AD3 の GND の間に直にはさむ。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| C_x | 極板 2 枚 | 15 cm × 15 cm の厚紙にアルミ箔を貼った物。箔はしわを伸ばして平らに |
| — | 空気のすき間 | 厚さ 2 mm のプラ板の小片 4 個 (四隅に置く。小片の面積は極板の 1 % 以下) |
| — | 紙 | コピー用紙を重ねて 2 mm (22 枚ほど)。15 cm 角 |
| — | プラスチック | アクリル板 2 mm、15 cm 角 |
| — | おもり | 本 1 冊 (極板を誘電体に押し付ける) |
| R_ref | 抵抗 (1/4 W) | 1 kΩ |

## 手順

1. 四隅に 2 mm の小片を置いて極板を重ね、おもりを載せる。CH1 と CH2 の振幅を読む (空気)
2. 小片を外し、紙の束をはさんで同じく読む。次にアクリル板をはさんで読む
3. 各回、C = (CH2 / 1 kΩ) / (2π (π はパイ) × 100 kHz × |CH1 − CH2|) で容量を出し、空気の容量で割って εr を出す。
   |CH1 − CH2| は Math で CH1 − CH2 を作り、その振幅を読む
4. (比べる) おもりを外して同じことをする。極板が浮くと容量が下がる

## 計器の設定

計器は Analog Discovery 3 (AD3)。W1 で極板に 100 kHz を掛け、Scope の 2 ch で極板の電圧と電流を同時に読むため。

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Sine、100 kHz、Amplitude 2 V |
| Scope | CH1 = W1 の極板 (1 V/div)、CH2 = R_ref (200 mV/div)。Time base 2 µs (µ はマイクロ)/div |
| Measure | CH1・CH2 の Amplitude、Math (CH1 − CH2) の Amplitude |

アクリル板の画面 (図2)。電流 (CH2) は電圧より 78.5° 進む。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/02-electromagnetism/scope/16-relative-permittivity.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図2 アクリル板 — 電流 (CH2) は電圧 (CH1) より 78.5° 進む
time: 2us/div
trigger: ch1 rising 0V
ch1: {wave: sine 100kHz 2V, range: 1V/div}
ch2: {wave: sine 100kHz 367.6mV phase 78.5deg, range: 200mV/div}
measure: [vmax, phase]
```

</details>

### オシロスコープと信号発生器

汎用の計器への読み替えの全体は [回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)。CH1・CH2 は GND 基準なので
回路はそのままでよい。

- 信号発生器は High-Z、Sine、100 kHz、振幅 2 V (4 Vpp)。出力の 50 Ω は、負荷 (5〜16 kΩ) に比べて小さいので効かない
- 2 本の先端を W1 の極板と R_ref の上、グランドクリップを GND。Math の CH1 − CH2 で極板の電圧を作る
- CH2 は 125 mV から 368 mV。8 bit では 1 段が数 mV なので、Average を 16 回ほど掛ける

## 見るべき値

計算値 (A = 0.0225 m²、d = 2 mm、100 kHz、W1 は振幅 2 V。紙の束の εr = 2.0、アクリルの εr = 3.0 は目安の仮定。
AD3 の CH2 の入力 24 pF を入れた。縁の容量は入れていない)。

| 誘電体 | C (式) | CH2 の振幅 | CH2 の位相 (CH1 に対する進み) | 読みから出す C | εr = C / C_空気 |
| --- | --- | --- | --- | --- | --- |
| 空気 (小片 4 個) | 99.6 pF | 124.7 mV | 85.6° | 99.5 pF | 1 |
| 紙の束 | 199 pF | 247.7 mV | 82.0° | 199 pF | 2.0 |
| アクリル板 | 299 pF | 367.6 mV | 78.5° | 298 pF | 3.0 |

分かること:

- **容量は εr に比例し、空気との比で εr が出る。** 極板の面積や間隔を正確に測らなくても、比なら打ち消し合う
- 紙の束が紙そのもの (εr 3 前後) より小さく出るのは、紙の繊維の間と紙と紙の間に空気があるから。束の
  εr は「紙と空気を混ぜた物」の値になる
- アクリル板でも、表の値 (2.6〜3.6、周波数と材料で変わる) より小さく出やすい。極板とアクリルの間に、しわや反りで
  空気の層が残るから。合計 0.1 mm の空気の層が残ると、εr = 3.0 の板が 2 / (2 / 3 + 0.1) = 2.61 に見える。
  おもりを外すと読みが下がるのはこのため
- 位相から C = 1 / (ω R_ref tan θ (θ はシータ)) で出す方法もあるが、θ が 90° に近いので、AD3 の入力 (24 pF) で
  θ が 0.9° ずれただけで空気の C が 2 割余り (124 pF) ずれる。振幅から出す方が確か
- 電力ケーブルの絶縁体 (架橋ポリエチレン 2.3 前後) や、コンデンサの誘電体 (セラミックは数十〜数千) の選び方も、
  この εr で決まる。εr が大きいほど同じ大きさで容量が大きい

## LTspice での確かめ

`sim/16-relative-permittivity.cir` で 100 kHz の AC 解析を行った。C_x は式の値 (紙 εr = 2.0、アクリル εr = 3.0 は仮定)、
AD3 の CH2 の入力は 1 MΩ ∥ 24 pF。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 空気 (99.6 pF) | 124.7 mV、85.6° | 124.66 mV、85.56° | 合う |
| 紙の束 (199 pF) | 247.7 mV、82.0° | 247.65 mV、82.02° | 合う |
| アクリル板 (299 pF) | 367.6 mV、78.5° | 367.64 mV、78.55° | 合う |
| 読みから出す C (振幅の式、算術) | 99.5・199・298 pF | 99.5・199.0・298.5 pF | 合う |
| 空気の層 0.1 mm の見かけの εr (算術) | 2.61 | 2 / (0.667 + 0.1) = 2.609 | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Wavegen・Scope の節)。

参考: [誘電率](https://ja.wikipedia.org/wiki/%E8%AA%98%E9%9B%BB%E7%8E%87)、[比誘電率](https://ja.wikipedia.org/wiki/%E6%AF%94%E8%AA%98%E9%9B%BB%E7%8E%87)
