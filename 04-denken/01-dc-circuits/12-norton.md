---
book: denken
chapter: 1
id: 1-12
title: ノートンの定理 — 電流源と電圧源の等価変換
tier: 200
source: 自作
board: BB
---

# 1-12 ノートンの定理 — 電流源と電圧源の等価変換

1-5 では、2 つの端子から見た回路を「電圧源 V<sub>th</sub> と直列の抵抗 R<sub>th</sub>」に置き換えた (テブナンの等価回路)。
同じ回路は「**電流源 I<sub>N</sub> と並列の抵抗 R<sub>N</sub>**」にも置き換えられる。これが**ノートンの定理**で、
I<sub>N</sub> は端子を短絡したときの電流、R<sub>N</sub> は R<sub>th</sub> と同じ抵抗になる。2 つの等価回路は
I<sub>N</sub> = V<sub>th</sub> / R<sub>th</sub> で行き来できる (**電源の等価変換**)。

この題では、1-5 と同じ回路 (A) の短絡電流を測ってから、OP アンプとトランジスタで本物の電流源を作り、
1 kΩ (キロオーム) と並列にしたノートンの等価回路 (B) を組む。A と B に同じ負荷をつなぎ替えて、
端子の電圧と電流が同じになることを確かめる。

見るのは時間で変わらない直流の電圧と電流なので、オシロの図は付けない。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I<sub>N</sub> = 端子を短絡した電流 | 1-5 の回路で 5 V / 1.5 kΩ = 3.33 mA |
| R<sub>N</sub> = R<sub>th</sub> | 電源を止めて端子から見た抵抗。1-5 で測った 1 kΩ |
| V<sub>th</sub> = I<sub>N</sub> R<sub>N</sub> | 電流源と電圧源の等価変換。3.33 mA × 1 kΩ = 3.33 V |
| V = I<sub>N</sub> × (R<sub>N</sub> R<sub>L</sub>) / (R<sub>N</sub> + R<sub>L</sub>) | ノートンの等価回路に負荷 R<sub>L</sub> をつないだ電圧 (分流の式)。テブナンの分圧の式と同じ値 |
| I<sub>N</sub> ≈ V<sub>set</sub> / R<sub>E</sub> | 定電流回路の電流。OP アンプが R<sub>E</sub> の電圧を V<sub>set</sub> にそろえる |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/12-norton-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 (A) 1-5 の回路。端子 X-GND に負荷 RL をつなぐ
style:
  standard: jis
  pitch: 1.2
parts:
  E1: battery 1,1 1,5 5
  R1: resistor 1,1 4,1 1.5k
  R2: resistor 4,1 4,5 3k
  RL: resistor 7,1 7,5 l=$\mathrm{R_L}$
  V1: voltmeter 9,1 9,5 l=$\mathrm{CH1}$
  G1: ground 4,5
wires:
  - 4,1 -- 7,1 -- 9,1
  - 1,5 -- 4,5 -- 7,5 -- 9,5
notes:
  - text 5.5,1.5: X
```

</details>

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/circuit/12-norton-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図2 (B) ノートンの等価回路。電流源 IN と RN の並列を端子 P-N で見る
style:
  standard: jis
  pitch: 1.2
parts:
  VCC: vcc 2,2 5V
  Ra: resistor 2,3 2,6 3.9k
  Rb: resistor 2,6 2,9 1.1k
  U1: opamp 6,7 +up
  Q1: npn 10,7
  RE: resistor 10,9 10,11 330
  RN: resistor 13,2 13,4.5 1k
  RL: resistor 16,2 16,4.5 l=$\mathrm{R_L}$
  V2: voltmeter 18,2 18,4.5 l=$\mathrm{CH2}$
  G1: ground 2,9
  G2: ground 10,11
wires:
  - 2,2 -- 2,3
  - 2,2 -- 13,2 -- 16,2 -- 18,2
  - 2,6 -- 4,6
  - 4,6 |- U1.+
  - U1.out -- Q1.B
  - Q1.C -- 10,4.5 -- 13,4.5 -- 16,4.5 -- 18,4.5
  - Q1.E -- 10,9
  - 10,9 -- 4,9
  - 4,9 |- U1.-
notes:
  - box 1.5,5.5 11,11.5 blue
  - text 6,11: 電流源 IN 3.33 mA
  - text 13.5,1.5: P
  - text 13.5,5: N
spice:
  U1: vp=5 vn=0
```

</details>

- 図1 は 1-5 の図1 と同じ回路。E1 は AD3 の Supplies の V+ (5 V)。端子は X と GND
- 図2 の点線の枠が電流源。Ra・Rb で 5 V を分けた V<sub>set</sub> = 5 V × 1.1 kΩ / 5.0 kΩ = 1.10 V を U1 の + 入力に置く。
  U1 は Q1 のエミッタの電圧 (R<sub>E</sub> の電圧) が V<sub>set</sub> にそろうようにベースを動かすので、R<sub>E</sub> には
  1.10 V / 330 Ω = 3.33 mA が流れ、ほぼ同じ電流が Q1 のコレクタから引き込まれる
- 電流源は +5 V の線 (端子 P) から RN・RL を通って N へ電流を引く。**端子 P (+5 V) が + 側、N (Q1 のコレクタ) が − 側**。
  CH2 は P と N の間を差動で測る (2+ を P、2− を N)
- 電流源が引く電流は負荷によらず 3.33 mA。それが RN と RL に分かれる (分流)

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| E1 | 電源 | 5 V (AD3 の Supplies の V+)。図1 と図2 の両方に配る |
| R1・R2 | 抵抗 (1/4 W) | 1.5 kΩ・3 kΩ (1-5 と同じ) |
| U1 | OP アンプ (DIP-8) | LM358。5 V の単電源。1 回路目 (1〜3 番) を使い、2 回路目 (5〜7 番) は使わない |
| Q1 | NPN トランジスタ | 2SC1815。コレクタ損失は最大でも 3.33 mA × 3.9 V = 13 mW |
| Ra・Rb | 抵抗 (1/4 W) | 3.9 kΩ・1.1 kΩ (V<sub>set</sub> = 1.10 V) |
| RE | 抵抗 (1/4 W) | 330 Ω (I<sub>N</sub> = 3.33 mA) |
| RN | 抵抗 (1/4 W) | 1 kΩ (= R<sub>th</sub>) |
| RL | 抵抗 (1/4 W) | 2.2 kΩ・1 kΩ・470 Ω を 2 本ずつ (A と B に同じ値を挿す)。開放と短絡も測る |

2SC1815 は平らな面を手前にして左から E・C・B。図3 は平らな面を向こうにして挿す (左から B・C・E)。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/01-dc-circuits/breadboard/12-norton.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図3 左が (A)、右が (B)。どちらも RL を挿し替える
board: full
parts:
  R1: resistor b3 b8 1.5k
  R2: resistor c8 c13 3k cap=above
  RLA: resistor d8 d16 l=RL
  U1: dip8 @ e30 r180 LM358
  Ra: resistor b26 b31 3.9k cap=above
  Rb: resistor c22 c31 1.1k
  Q1: transistor d36(B) d37(C) d38(E)
  RE: resistor e38 e43 330
  RN: resistor g37 g42 1k
  RLB: resistor i37 i47 l=RL cap=below:2,0
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1+, 1-, 2-, 2+]
wires:
  - AD.V+ -- +t1 red
  - AD.GND -- -t5 black
  - a3 -- +t3 red
  - AD.1+ -- a8 yellow
  - AD.1- -- -t10 black
  - a13 -- -t13 black
  - a16 -- -t16 black
  - a22 -- -t22 black
  - a26 -- +t26 red
  - a30 -- -t30 black
  - j33 -- +b33 red
  - a33 -- a36 orange
  - b32 -- b38 green
  - e37 -- f37 blue
  - j42 -- +b42 red
  - a43 -- -t43 black
  - j47 -- +b47 red
  - AD.2- -- a37 blue
  - AD.2+ -- +t48 red
  - +t55 -- +b55 red
notes:
  - text small: U1 は r180 (1 番が右上の e33)。上の列が 1 回路目 (e33 OUT1・e32 IN1−・e31 IN1+・e30 V−)、V+ は下の f33
  - text small: Q1 = 2SC1815 (平らな面を向こうに挿す。左から B・C・E)
```

</details>

- 上の + レールが 5 V、上の − レールが GND。下の + レールは 55 列で上の + レールにつなぎ、U1 の V+ (f33) に配る
- (A): R1 は 3〜8 列、8 列が端子 X。R2 (8〜13 列) と RLA (8〜16 列) が X から GND へ。CH1 は X と GND
- (B): U1 は向きを 180° 回して挿す (切り欠きが右)。Ra (26〜31 列) と Rb (22〜31 列) の分圧が 31 列の IN1+。
  OUT1 (33 列) から橙の線で Q1 のベース (36 列)、Q1 のエミッタ (38 列) から緑の線で IN1− (32 列) へ戻す。RE は 38〜43 列 (e 行)
- 37 列 (Q1 のコレクタ) が端子 N。青の短い線で下のブロックの 37 列へ渡し、RN (37〜42 列) と RLB (37〜47 列) を
  下の + レール (端子 P) へつなぐ。CH2 の 2− は N (上の 37 列)、2+ は上の + レール
- 短絡電流は、RLA・RLB を抜いてテスター (mA) を端子の間に当てて読む

## 計器の設定

この題の計器は AD3 の Supplies と Scope、それにテスター。V+ から出る電流は A が最大 3.3 mA、B が 3.3 mA + 分圧 1 mA + LM358 の 0.7 mA ほどで、
USB 給電の Supplies の目安 (2 レールで 1 W) とブレッドボードの 1 穴 200 mA に収まる。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V。Enable してから Master Enable を入れる |
| Scope | CH1 = A の端子 X (1− は GND)、CH2 = B の端子 P-N (2+ が P、2− が N)。どちらも DC、1 V/div、Average を読む |
| テスター | 直流電流レンジ (mA)。RL の代わりに端子の間へ当てて短絡電流を読む。抵抗レンジで R<sub>N</sub> も確かめる |

手順: 1) RL を挿さずに CH1・CH2 を読む (開放)。2) 2.2 kΩ・1 kΩ・470 Ω を A と B に 1 本ずつ挿し、CH1・CH2 を読む。
3) RL を抜いてテスター (mA) を A の X-GND、B の P-N に当てる (短絡)。

## 見るべき値

計算値 (5 V、R1 = 1.5 kΩ、R2 = 3 kΩ、I<sub>N</sub> = 3.33 mA、R<sub>N</sub> = 1 kΩ)。B の列は、Q1 のベース電流
(電流増幅率を 250 とした) の分だけ A より 0.4 % 小さい。

| RL | A の端子電圧 (CH1) | B の端子電圧 (CH2) | 負荷の電流 (A / B) |
| --- | --- | --- | --- |
| 開放 | 3.333 V | 3.320 V | 0 |
| 2.2 kΩ | 2.292 V | 2.282 V | 1.042 mA / 1.037 mA |
| 1 kΩ | 1.667 V | 1.660 V | 1.667 mA / 1.660 mA |
| 470 Ω | 1.066 V | 1.061 V | 2.268 mA / 2.259 mA |
| 短絡 (テスター mA) | 0 | 0 | 3.333 mA / 3.320 mA |

分かること:

- **A と B は、どの RL でも端子の電圧と電流が同じ**。外から見て区別できないのが「等価」の意味。
  A は電圧源 (5 V と分圧) で、B は電流源。中身はまるで違う
- 開放の電圧 3.33 V = I<sub>N</sub> × R<sub>N</sub>、短絡の電流 3.33 mA = V<sub>th</sub> / R<sub>th</sub>。
  **開放電圧と短絡電流を 1 回ずつ測れば、R<sub>th</sub> = R<sub>N</sub> = 3.33 V / 3.33 mA = 1 kΩ も出る** (電源を外さずに内部抵抗を求める方法)
- B の電流源は、RL が変わっても 3.32 mA を引き続ける (Q1 のコレクタの電圧が 1.68 V から 5 V まで動く)。
  RL が小さいほど電流は RL へ、大きいほど RN へ分かれる
- 本物の電流源にも限りがある。開放のとき Q1 のコレクタ-エミッタ間は 0.58 V しか残らない。RN を 1.2 kΩ にすると
  開放電圧は 4.0 V になるはずだが、Q1 のコレクタは R<sub>E</sub> の 1.1 V と飽和の 0.2 V ほどより下がれないので、
  端子の電圧は 3.7 V ほどで頭打ちになり、3.33 mA を保てない (目安)
- 1-11 のミルマンの式は、各枝をこの変換で電流源に置き換えて足したものになっている

## LTspice での確かめ

`sim/12-norton.cir` で、図1 (A) と図2 (B) に同じ RL (開放 = 1 GΩ・2.2 kΩ・1 kΩ・470 Ω・短絡 = 1 mΩ) をつないで直流で解いた。
OP アンプは利得 10<sup>5</sup>・出力 0〜3.5 V の理想に近いモデル、Q1 は 0-4 と同じ 2SC1815 の代用モデル (仮定、電流増幅率 250)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| A の開放電圧 / 短絡電流 | 3.333 V / 3.333 mA | 3.3333 V / 3.3333 mA | 合う |
| B の開放電圧 / 短絡電流 | 3.320 V / 3.320 mA | 3.3197 V / 3.3201 mA | 合う |
| RL 2.2 kΩ (A / B) | 2.292 V / 2.282 V | 2.2917 V / 2.2824 V | 合う |
| RL 1 kΩ (A / B) | 1.667 V / 1.660 V | 1.6667 V / 1.6600 V | 合う |
| RL 470 Ω (A / B) | 1.066 V / 1.061 V | 1.0658 V / 1.0615 V | 合う |
| 開放のときの Q1 の V<sub>CE</sub> | 0.58 V | 0.580 V | 合う |

</details>

## 出典

自作。LM358 のピンの並びは [部品のデータシート (リンク集)](../../datasheets.md) の LM358。

参考: [ノートンの定理](https://ja.wikipedia.org/wiki/%E3%83%8E%E3%83%BC%E3%83%88%E3%83%B3%E3%81%AE%E5%AE%9A%E7%90%86)
