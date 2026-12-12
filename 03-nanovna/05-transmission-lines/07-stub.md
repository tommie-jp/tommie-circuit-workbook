---
book: nanovna
chapter: 5
id: 5-7
title: スタブ (開放・短絡)
tier: 100
source: 自作
board: —
device: H4
---

# 5-7 スタブ (開放・短絡)

信号の通り道から枝分かれさせた、先の閉じた短いケーブルが**スタブ**。
5-2 では先端開放のスタブのノッチから速度係数を求めた。ここでは**同じ長さの
ケーブルの先を開放と短絡で入れ替え**、ノッチの並びがちょうど互い違いになる
ことを確かめる。長さ 1 m・速度係数 0.66 のケーブル (5-2 と同じ物) を使う。

## 回路図

CH0 と CH1 の間を SMA の T 型アダプタで直結し、T の 3 つ目の口に 1 m の
ケーブルを挿す (3-2 の並列治具と同じ考え方)。先は開放 (図1) と短絡 (図2)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/circuit/07-stub-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 先端開放のスタブ (1 m) を T で分岐
points:
  open: 5,4
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  TL1: tline 5,2 open 50 l=$\mathrm{TL}_1$
  G1: ground 2,3
  G2: ground 8,3
wires:
  - J1.1 -- 5,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5,4.2 center: 開放
  - text 5.3,3.5 left: 1 m・vf 0.66
```

</details>

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/circuit/07-stub-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 先端短絡のスタブ (1 m) を T で分岐
parts:
  J1: sma 2,2 mirror CH0
  J2: sma 8,2 CH1
  TL1: tline 5,2 5,4 50 l=$\mathrm{TL}_1$
  G1: ground 2,3
  G2: ground 8,3
  G3: ground 5,4
wires:
  - J1.1 -- 5,2 -- J2.1
  - J1.2 -- 2,3
  - J2.2 -- 8,3
notes:
  - text 5.3,3.5 left: 1 m・vf 0.66
```

</details>

- TL1 の外皮は T の外側 (GND) につながる。図では線路の記号 1 つで表した
- 短絡は SMA の短絡プラグ (校正キットの Short) を先に挿せばよい。開放は
  何も挿さない。図1 の TL1 の先 (d5) は意図して開放のままにしてある
  (check が「どこにもつながっていない」と言うのはこのため)

## 掃引の設定

計器は VNA。この本の図は NanoVNA-H4 で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — 同軸ケーブルの先を開放・短絡にして T 型アダプタで分岐する題で、組む回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜300 MHz (5-2 と同じ) |
| 点数 | 301 |
| 校正 | SOLT。2 本のケーブルの先で Open / Short / Load / Thru。T はそのあと挿す |
| 表示 | S21 の Log Mag |

マーカーは 2 つの図で同じ 4 点 (開放のノッチ 2 つと短絡のノッチ 2 つ) に置く。
見えるはずの画面 (理想のモデル)。先端開放。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/vna/07-stub-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 301
title: 図3 開放スタブ — λ/4 の奇数倍 (マーカー 1・3) で落ちる
dut:
  - shunt line 50 1m vf 0.66 open
traces:
  - S21 logmag
markers:
  - 49.4658M
  - 98.9316M
  - 148.3973M
  - 197.8631M
```

</details>

先端短絡。掃引もマーカーも図3 と同じ。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/05-transmission-lines/vna/07-stub-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 1M-300M 301
title: 図4 短絡スタブ — λ/2 の倍数 (マーカー 2・4) と低い所で落ちる
dut:
  - shunt line 50 1m vf 0.66 short
traces:
  - S21 logmag
markers:
  - 49.4658M
  - 98.9316M
  - 148.3973M
  - 197.8631M
```

</details>

## 見るべき値

計算値。f₀ = vf·c / (4L) = 0.66 × 2.998×10⁸ / 4 ≈ 49.47 MHz (長さがちょうど λ/4 (λ はラムダ) になる周波数)。
スタブの入口の Z は、開放なら **−jZ₀ cot βl (β はベータ)**、短絡なら **+jZ₀ tan βl** (βl = 2πl/λ (π はパイ))。
Z が 0 になる所で信号は地へ逃げ、S21 が落ちる。

| マーカー | 周波数 | 長さ | 開放スタブの S21 | 短絡スタブの S21 |
| --- | --- | --- | --- | --- |
| 1 | 49.47 MHz (f₀) | λ/4 | −111 dB (ノッチ) | 0 dB (通る) |
| 2 | 98.93 MHz (2f₀) | λ/2 | 0 dB (通る) | −105 dB (ノッチ) |
| 3 | 148.40 MHz (3f₀) | 3λ/4 | −114 dB (ノッチ) | 0 dB (通る) |
| 4 | 197.86 MHz (4f₀) | λ | 0 dB (通る) | −106 dB (ノッチ) |

- ノッチの深さは理想のモデルを**その周波数ちょうどで**計算した値。図の線は
  301 点の間隔 (約 1 MHz) でノッチの底を跨ぐので、−30〜−40 dB までしか下がって
  見えない。実物も損失があるので、深さは有限でばらつく (5-2 と同じ)。**読むのは
  ノッチの周波数**
- 短絡スタブは**低い周波数 (1 MHz 付近) でも落ちる**。長さが λ に比べて短いと、
  短絡スタブはただの短い線 (小さなインダクタンス) で、信号を地へ逃がすから

分かること:

- **開放と短絡を入れ替えると、ノッチと通る所がちょうど入れ替わる** — λ/4 の
  線路は先端の「開放」を入口の「短絡」に、「短絡」を「開放」に裏返す。
  λ/2 では先端の状態がそのまま入口に出る
- 短絡スタブは、ノッチの間 (f₀・3f₀) で開放に見えて**線路に何もつながって
  いない**のと同じになる。この性質を使うと、DC を通す (短絡している) のに、
  狙った周波数では邪魔をしない支え (λ/4 の短絡スタブ) が作れる。アンテナの
  給電部の静電気逃がしに使われる
- 1 m のケーブル 1 本で、スタブは f₀ おきに開放・短絡を繰り返すので、狙った
  1 点だけを落とすには**一番低いノッチを使う**のが素直。同軸スタブの
  ノッチの実用は 6-18 で扱う

## LTspice での確かめ

`sim/07-stub.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω (オーム) の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 49.4658 MHz | S21 | −110.99 dB | −109.65 dB | 合う |
| 図3 | 98.9316 MHz | S21 | 0.00 dB | 0.00 dB | 合う |
| 図3 | 148.3973 MHz | S21 | −113.50 dB | −90.73 dB | 合う |
| 図3 | 197.8631 MHz | S21 | 0.00 dB | 0.00 dB | 合う |
| 図4 | 49.4658 MHz | S21 | 0.00 dB | 0.00 dB | 合う |
| 図4 | 98.9316 MHz | S21 | −104.97 dB | −98.96 dB | 合う |
| 図4 | 148.3973 MHz | S21 | 0.00 dB | 0.00 dB | 合う |
| 図4 | 197.8631 MHz | S21 | −106.13 dB | −86.81 dB | 合う |

</details>

8 点すべて図の読み値と合う。

## 出典

自作。

参考: [Wikipedia「伝送線路」](https://ja.wikipedia.org/wiki/伝送線路)、[Wikipedia "Stub (electronics)"](https://en.wikipedia.org/wiki/Stub_%28electronics%29)
