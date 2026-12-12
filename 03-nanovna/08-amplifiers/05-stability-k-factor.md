---
book: nanovna
chapter: 8
id: 8-5
title: 安定性 (K 因子)
tier: 100
source: 自作
board: PF
device: H4
---

# 8-5 安定性 (K 因子)

8-4 で測ったトランジスタの 4 つの S パラメータから、**安定係数 K** を計算する。
K は「入力と出力にどんな受動のインピーダンス (アンテナ・フィルタ・ケーブル) を
つないでも発振しないか」を 1 つの数で言う。NanoVNA は K を直接は表示しないので、
**4 つの S パラメータをマーカーで読むか Touchstone に保存して、手で (Python で) 計算する**。

8-4 のむき出しのトランジスタは、**低い周波数で K < 1** (条件つき安定) になる。
出力に 270 Ω (オーム) を 1 ピンすと K > 1 に変わる。8-1 のコレクタ抵抗 Rc (270 Ω) が、
利得を決めるだけでなく**安定化の役もしていた**ことが分かる。

S パラメータを見る題なので、AD3 とオシロの図は使わない (vna の図にする)。

## この実験で確かめる式

**K = (1 − |S11|² − |S22|² + |Δ (デルタ)|²) / (2 |S12 S21|)**、**Δ = S11 S22 − S12 S21**

**K > 1 かつ |Δ| < 1 なら無条件安定** (どんな受動の終端でも発振しない)。
K < 1 の周波数では、入力か出力のある終端で発振しうる (50 Ω で測っている間は
発振しなくても、アンテナや共振回路をつなぐと発振することがある)。

S パラメータは**大きさと位相の両方**が要る (Δ は複素数の引き算)。dB だけでは
計算できない。

K を下げる主な原因は 2 つ。**S22 がほぼ 1** (コレクタの Z が高く、出力が
ほとんど全反射) なことと、**S21 が大きい**ことだ。出力に 270 Ω を並列に
足すと |S22| が 0.97 → 0.67 に下がり、S21 は 1.5 dB しか下がらないので、K が大きく上がる。

## 回路図

8-4 の図1 と同じ治具に、出力の直流カット (C2) の先から GND へ RST (270 Ω) を足す。
C2 の先には直流が無いので、RST に直流は流れない (動作点は 8-4 と同じ)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/08-amplifiers/circuit/05-stability-k-factor.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 8-4 の治具の出力に RST (270 Ω) を足す
parts:
  BAT: battery 1,1 1,7 5 l=$\mathrm{BAT}$
  Cd: capacitor 2,1 2,3 10u
  J1: sma 3,5 mirror CH0
  C1: capacitor 4,5 5,5 0.1u
  RB: resistor 6,1 6,3 200k
  L1: inductor 6,3 6,5 100u
  Q1: npn 8,5
  Rs: resistor 10,1 10,2 100
  L2: inductor 10,2 10,4 100u
  C2: capacitor 11,4 12,4 0.1u
  RST: resistor 13,4 13,6 270
  J2: sma 15,4 CH1
  GBAT: ground 1,7
  GCd: ground 2,3
  GJ1: ground 3,6
  GQ1: ground 8,7
  GRST: ground 13,6
  GJ2: ground 15,5
wires:
  - 1,1 -- 2,1 -- 6,1 -- 10,1
  - J1.1 -- 4,5
  - J1.2 -- 3,6
  - 5,5 -- 6,5 -- Q1.B
  - Q1.E |- 8,7
  - Q1.C |- 10,4
  - 10,4 -- 11,4
  - 12,4 -- 13,4 -- 15,4 -- J2.1
  - J2.2 -- 15,5
```

</details>

## 実体配線図

8-4 の図2 に RST を 1 ピンすだけ。**RST を外せば 8-4 のユニバーサル基板に戻る**ので、
同じユニバーサル基板で「無し」と「有り」を続けて測れる。

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/08-amplifiers/perfboard/05-stability-k-factor.svg)

<details><summary>図の元 (perfboard フェンス)</summary>

```perfboard
# ユニバーサル基板の実体配線図 (tommie-fence の perfboard フェンス)
board:
  size: 7x5cm
  silk: board
  slots: on
title: 図2 8-4 のユニバーサル基板に RST を足す (i19 から m 行へ)
parts:
  J1: sma/female-edge a10 09
  BAT: battery d16 a16 5
  Cd: capacitor e15 e14 10u
  C1: capacitor c10 e10 100n
  RB: resistor g16 g13 200k
  L1: inductor h13 h10 100u
  Q1: transistor l9 k9 j9
  Rs: resistor n16 n13 100
  L2: inductor m13 m10 100u
  C2: capacitor o10 q10 100n
  RST: resistor s10 s7 270
  J2: sma/female-edge x10 y9
wires:
  - d16 -- e16 red
  - e16 -- g16 red
  - g16 -- n16 red
  - e15 -- e16 red
  - a16 -- a14 black
  - a14 -- a11 black
  - a11 -- 011 black
  - e14 -- a14 black
  - a10 -- c10
  - e10 -- h10
  - h10 -- j10
  - j10 -- j9
  - g13 -- h13
  - k10 -- k9
  - k10 -- m10
  - m13 -- n13
  - m10 -- o10
  - q10 -- s10
  - s10 -- x10
  - s7 -- s6 black
  - 09 -- b9 black
  - b9 -- b6 black
  - b6 -- l6 black
  - l6 -- s6 black
  - s6 -- u6 black
  - l9 -- l6 black
  - y9 -- u9 black
  - u9 -- u6 black
```

</details>

- RST は C2 の出口 (i19) から GND の線 (m 行) へ最短で。長いと高い周波数で
  RST にインダクタンスが直列に付き、効きが落ちる

## 掃引の設定

| 項目 | 値 |
| --- | --- |
| 範囲 | 1 MHz〜150 MHz (8-4 と同じ。K < 1 の所を細かく見るなら 1〜10 MHz) |
| 点数 | 150 |
| 校正 | 8-4 と同じ (CH0 に 20 dB パッド、パッドの先で SOLT) |
| 測る順 | 表で S11・S21 → **ユニバーサル基板を裏返して** (J2 を CH0、J1 を CH1) S22・S12 → RST を足して同じ 2 回 |
| 表示 | 表では S11 と S21 の Log Mag と位相。裏では S11 (= S22) の \|Z\| と Smith |

4 回の掃引を `.s1p` / `.s2p` に保存し、次のように組み合わせて K を出す
(NanoVNA-Saver の保存は 2-4・2-5)。

```python
import numpy as np

def k_factor(s11, s21, s12, s22):
    """複素数の S パラメータ 4 つから K と |Δ| を返す"""
    delta = s11 * s22 - s12 * s21
    k = (1 - abs(s11)**2 - abs(s22)**2 + abs(delta)**2) / (2 * abs(s12 * s21))
    return k, abs(delta)
```

裏返したときの S11 が S22、S21 が S12 になる。**表と裏で校正を変えない**
(同じ校正で 2 回測る) ことと、両方の周波数の並びをそろえることに気をつける。

**裏返して見た出力側** (S22) の見えるはずの画面。コレクタの Z は周波数で大きく
動くので、ここでは **3 MHz の値に合わせた等価回路** (3.3 kΩ ∥ 25 pF) で描き、
3 MHz のマーカーだけを読む。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/08-amplifiers/vna/05-stability-k-factor-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 2M-5M 31
title: 図3 RST 無しの S22 — |Z| 1.8 kΩ、Smith の外周すれすれ (3 MHz で合わせた等価回路)
dut:
  - shunt R 3k3
  - shunt C 25p
  - open
traces:
  - S11 z
  - S11 smith
markers:
  - 3M
```

</details>

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/08-amplifiers/vna/05-stability-k-factor-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: h4
sweep: 2M-5M 31
title: 図4 RST 270 Ω を足した S22 — |Z| 248 Ω、外周から内へ入る (同じ等価回路 + 270 Ω)
dut:
  - shunt R 270
  - shunt R 3k3
  - shunt C 25p
  - open
traces:
  - S11 z
  - S11 smith
markers:
  - 3M
```

</details>

- 図3 の点は Smith の**外周のすぐ内側** (|Γ (ガンマ)| ≈ 0.97、SWR 66)。出力に来た波をほとんど
  そのまま返す。**これが K を 1 より下げる**。SWR や Log Mag の枠では上端に
  張り付いて読めないので、|Z| の枠 (対数) で見る
- 図4 は 270 Ω が並列に入って 246 Ω − j29 Ω (|Γ| ≈ 0.67、SWR 5.0)。外周から離れた
- 等価回路は 3 MHz でだけ合わせてある。ほかの周波数の S22 は下の表 (ハイブリッド π (パイ) の
  計算値) を見る。S21 は利得の素子が無いので描けない (8-4 と同じ)

## 見るべき値

計算値 (8-4 のハイブリッド π のモデル、入出力とも 50 Ω)。

| 周波数 | K (RST 無し) | \|Δ\| (無し) | S22 (無し) | K (RST 270 Ω) | \|Δ\| (有り) | S22 (有り) | S21 (無し → 有り) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 MHz | **0.25** | 0.90 | −0.07 dB | 4.08 | 0.62 | −3.32 dB | 23.5 → 22.0 dB |
| 3 MHz | **0.66** | 0.79 | −0.25 dB | 3.97 | 0.54 | −3.52 dB | 22.3 → 20.9 dB |
| 4.6 MHz | **1.00** | 0.68 | −0.42 dB | 5.17 | 0.47 | −3.69 dB | 21.0 → 19.5 dB |
| 10 MHz | 2.16 | 0.41 | −0.72 dB | 10.1 | 0.28 | −4.01 dB | 16.7 → 15.2 dB |
| 30 MHz | 6.47 | 0.15 | −0.89 dB | 29.4 | 0.10 | −4.18 dB | 8.0 → 6.5 dB |

- **RST 無しでは 4.6 MHz より下で K < 1** (条件つき安定)。|Δ| はどこでも 1 より小さい
- RST 270 Ω を足すと、**全域で K > 3** になる (無条件安定)。代わりに失う利得は 1.5 dB
- 周波数を上げると K は大きくなる。S21 が落ち、S12 は −45 dB あたりで止まるので、
  分母の |S12 S21| が小さくなるから
- 実測の f<sub>T</sub> が 80 MHz より高いと、S21 の落ち始めが遅れ、K < 1 の範囲は
  表より高い周波数まで伸びる。**表の数ではなく、自分で測った 4 つから計算した K で判断する**

## LTspice での確かめ

`sim/05-stability-k-factor.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源と 50 Ω の終端。LTspice のコイルに付く既定の直列抵抗は 1 µΩ (マイクロオーム) に固定)。
理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 図の読み値 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図3 | 3 MHz | \|Z\| | 1.78 kΩ | 1.78 k Ω | 合う |
| 図4 | 3 MHz | \|Z\| | 247.9 Ω | 247.9 Ω | 合う |

2 点すべて図の読み値と合う。

表の K・|Δ|・S22・S21 は、8-4 と同じハイブリッド π の 2 ポート (`sim/04-bias-tee-transistor-hybrid-pi.cir`。バイアス T は理想) を LTspice で解き、4 つの S パラメータ (複素数) から K と Δ を数えて確かめた。RST は出力側の 270 Ω。実測ではない。

| 周波数 | K 無し (本文) | K 無し (LTspice) | K 有り (本文) | K 有り (LTspice) | S22 無し → 有り (LTspice) | S21 無し → 有り (LTspice) | 判定 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 MHz | 0.25 | 0.25 | 4.08 | 4.09 | −0.07 → −3.33 dB | 23.5 → 22.0 dB | 合う |
| 3 MHz | 0.66 | 0.66 | 3.97 | 3.97 | −0.25 → −3.52 dB | 22.3 → 20.8 dB | 合う (S21 は 0.1 dB 違い) |
| 4.6 MHz | 1.00 | 1.00 | 5.17 | 5.17 | −0.42 → −3.69 dB | 21.0 → 19.5 dB | 合う |
| 10 MHz | 2.16 | 2.16 | 10.1 | 10.08 | −0.72 → −4.01 dB | 16.6 → 15.2 dB | 合う |
| 30 MHz | 6.47 | 6.47 | 29.4 | 29.42 | −0.88 → −4.18 dB | 8.0 → 6.5 dB | 合う |

|Δ| (無し 0.90・0.79・0.68・0.41・0.15、有り 0.62・0.54・0.47・0.28・0.10) も合った。図3・図4 の `dut:` の 3 MHz の読み値 (|Z| 1.8 kΩ・248 Ω) は上の自動の突き合わせ表にある。

</details>

## 出典

自作。安定係数 K (Rollett の安定係数) と Δ の式は標準的な RF 回路の教科書による。

参考: [S パラメータ (Wikipedia)](https://ja.wikipedia.org/wiki/Sパラメータ)
