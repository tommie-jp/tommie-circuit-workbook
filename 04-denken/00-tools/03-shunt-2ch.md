---
book: denken
chapter: 0
id: 0-3
title: 電圧と電流を同時に見る — シャント抵抗で電流を電圧に、AD の 2 ch
tier: 50
source: 自作
board: BB
---

# 0-3 電圧と電流を同時に見る — シャント抵抗で電流を電圧に、AD の 2 ch

AD のオシロスコープが直に読めるのは電圧だけで、電流は読めない。そこで
**分かっている小さい抵抗 (シャント抵抗)** を電流の通り道に直列に入れ、
その両端の電圧を読んで抵抗で割れば電流になる。以後の交流の実験
(第 3 章) はどれもこの形で電圧と電流を同時に見る。ここでは直流で仕組みを確かめる。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I = V_shunt / R_s | シャント抵抗 R_s の両端の電圧から電流を計算する |
| V_load = V+ × R_load / (R_load + R_s) | 分圧の式。負荷の電圧は電源電圧より少しだけ低い |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/circuit/03-shunt-2ch-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 シャント抵抗で電流を電圧に
style:
  standard: jis
parts:
  V1: vsource 1,3 1,7 5
  Rs: resistor 1,3 5,3 10 i=I
  M2: voltmeter 1,1 5,1 l=$\mathrm{CH2}$
  M1: voltmeter 5,3 5,7 l=$\mathrm{CH1}$
  R1: resistor 8,3 8,7 470
  G1: ground 5,7
wires:
  - 1,1 -- 1,3
  - 5,1 -- 5,3
  - 5,3 -- 8,3
  - 1,7 -- 5,7 -- 8,7
```

</details>

- V1 は AD の Supplies (V+)。5 V を出す
- Rs (10 Ω (オーム)) が電流を測るシャント。CH2 は Rs の両端 (差動入力) で、読みを 10 で
  割ると電流になる (1 mV = 0.1 mA)
- CH1 は負荷 R1 (470 Ω) の両端の電圧。負荷の電圧そのもの

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/breadboard/03-shunt-2ch.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery
board: half
parts:
  Rs: resistor c5 c10 10
  R1: resistor d10 d15 470
  AD:
    type: device
    at: top
    label: Analog Discovery
    pins: [GND, V+, 2+, 1+, 2-, 1-]
wires:
  - AD.GND -- -t2 black
  - AD.V+ -- b5 red [h-10]
  - AD.2+ -- a5 blue
  - AD.1+ -- b10 orange [h-10]
  - AD.2- -- a10 white
  - AD.1- -- -t12 black
  - d15 -- -t15 black
```

</details>

- Rs と R1 は 10 列でつながる直列 (Rs の右リードと R1 の左リードが同じ列)
- CH2 (2+/2-) は Rs の両端 (5 列と 10 列) の差動入力。**GND にはつながない**
  (つなぐと負荷側の電圧が GND に落ちる)
- CH1 (1+) は R1 の左端 (10 列)。1− は GND レールへ

## 計器の設定

この題の計器は Analog Discovery 3 (AD3) の Supplies と Scope。V+ が電源、Scope の CH1 と CH2 が電圧を読む。
電流は 10 mA 余りで、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) に収まる。

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 5 V。Enable してから Master Enable を入れる |
| Scope | CH1・CH2 とも DC。CH2 の Range は小さめ (200 mV/div 程度) にして分解能を上げる |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/scope/03-shunt-2ch.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 直流を見る — CH1 (R1) 4.90 V、CH2 (Rs) 104 mV
time: 1ms/div
trigger: ch1 rising
ch1: {wave: dc 4.9V, range: 1V/div, position: -3div}
ch2: {wave: dc 104mV, range: 20mV/div, position: -2div}
measure: [avg]
```

</details>

- 直流なので画面は水平線 2 本になり、トリガは掛からない (Mode を Auto にしておく)。CH1 は 4.90 V、CH2 は 104 mV (Measure の Average で読む)。
  0 V の位置を下げて (CH1 は 3 目盛り、CH2 は 2 目盛り)、2 本の線を画面に入れる。CH2 は 20 mV/div で 104 mV が約 5 目盛り

### オシロスコープと信号発生器

汎用の計器への読み替えの全体は [回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md) と
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md)。ここでは、この本で繰り返す
「シャントで電流を測る」形を汎用オシロでどう組み直すかを決める。第 3 章の題 (3-2・3-6・3-7 など) の
「汎用オシロでの測り方」の図は、どれもこの形。

AD の CH2 は差動入力なので、Rs の両端 (5 列と 10 列) を 2+ と 2− で挟める。汎用オシロでは挟めない。
グランドクリップは電源コードのアースで大地につながり、CH1 と CH2 のクリップどうしもオシロの中で
つながっている。10 列 (Rs と R1 の間) にクリップを当てると、そこが大地に落ちる。第 3 章のように
ファンクションジェネレータ (FG) を電源にする題では、FG の GND も大地につながっているので、
**クリップを当てた点と FG の GND が短絡する**。

2 本の先端を 5 列と 10 列に当てて CH1 − CH2 で引く手もここでは使えない。差の 104 mV は 5 V の 2 % で、
8 bit のオシロ (1 V/div・8 目盛りなら 1 段が約 30 mV) では差が分解能に埋もれる。

そこで **Rs を GND 側へ移す** (図4)。直列の回路では電流はどこでも同じなので、Rs を負荷の下に入れても
流れる電流は変わらない。Rs の上の端は GND から 104 mV しか上がらないので、1 本の先端で直に読める。
試験の図は電流計を電源の + 側に描くことが多いが、直列なら電流計の位置で読みは変わらない。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/circuit/03-shunt-2ch-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 汎用オシロでの測り方
style:
  standard: jis
  pitch: 1.2
parts:
  V1: vsource 1,3 1,7 5
  M1: voltmeter 3,3 3,7 l=$\mathrm{CH1}$
  R1: resistor 5,3 5,5 470
  Rs: resistor 7,5 7,7 10 i=I
  M2: voltmeter 9,5 9,7 l=$\mathrm{CH2}$
  G1: ground 1,7
wires:
  - 1,3 -- 3,3 -- 5,3
  - 5,5 -- 7,5 -- 9,5
  - 1,7 -- 3,7 -- 7,7 -- 9,7
```

</details>

| 図1 (AD) | 図4 (汎用) |
| --- | --- |
| V1 = Supplies の V+ | 安定化電源の + (5 V)。電流制限は 20 mA (流れるのは 10.4 mA) |
| CH1 (1+ / 1−) = R1 の電圧 | CH1 の先端を R1 の上 (電源の +)。R1 の電圧は Math の CH1 − CH2 |
| CH2 (2+ / 2−) = Rs の両端 | CH2 の先端を Rs の上。グランドクリップは 2 本とも GND |

ブレッドボードは図2 から次のように変える。Rs を 5〜10 列から抜き、電源の + の線を 10 列へ挿す。
15 列から GND のレールへの黒い線を外し、Rs を 15〜20 列 (c15–c20) に挿して、20 列から GND のレールへ
黒い線を渡す。CH1 の先端は 10 列、CH2 の先端は 15 列、グランドクリップは 2 本とも GND のレール。

- 読む値 (計算値): CH2 = 104 mV (電流 10.4 mA、図1 と同じ)、CH1 = 5.00 V (電源の電圧)、
  R1 の電圧 = CH1 − CH2 = 4.90 V
- 引き算の誤差は CH1 の分解能 (約 30 mV、4.90 V の 1 % 弱) がそのまま乗る。電流 (CH2) の誤差は増えない
- CH2 は 20 mV/div まで下げ、位置 (オフセット) で線を画面に入れる。×10 のプローブでは下限の
  V/div が大きくなる機種がある。数十 mV のシャントはプローブを ×1 にすると読みやすい
- 安定化電源の出力は大地から浮いている機種が多く、この題 (直流) だけなら 10 列にクリップを当てても
  短絡はしない。第 3 章で大地につながった FG を使うので、この本は初めからこの形にそろえる

## 見るべき値

計算値。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| CH1 (負荷 R1 の電圧) | 4.90 V | V+ (5 V) より少し低い。Rs での電圧降下の分だけ下がる |
| CH2 (シャント Rs の電圧) | 104 mV | ÷ 10 Ω で電流 10.4 mA |
| 電流 I = CH2 / 10 | 10.4 mA | R1 単体で計算した I = 5 V / 470 Ω = 10.6 mA とほぼ一致 (Rs の分だけ少し小さい) |

分かること:

- **シャント抵抗は小さいほど、測る回路への影響が小さい。** Rs (10 Ω) は
  R1 (470 Ω) の 1/47 なので、電圧の低下は 2 % ほどにとどまる
- 同じ考え方に、電圧を測るときの倍率器 (7-2) や電流を測るときの分流器
  (7-1) がある。この本では AD の 2 ch を使うが、考え方はアナログの電流計・
  電圧計と同じ
- 交流でも同じ配線で使える。振幅だけでなく**位相も同時に読める**のが
  2 ch の強み (3-2 以降で使う)

## LTspice での確かめ

`sim/03-shunt-2ch.cir` で、5 V、Rs = 10 Ω、R1 = 470 Ω の動作点を解いた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| CH1 (R1 の電圧) | 4.90 V | 4.896 V | 合う |
| CH2 (Rs の電圧) | 104 mV | 104.2 mV | 合う |
| 電流 | 10.4 mA | 10.42 mA | 合う |
| R1 単体の電流 | 10.6 mA | (算術) 5 V ÷ 470 Ω = 10.64 mA | 合う |

</details>

## 出典

自作。計器の名前と操作は Digilent の
[WaveForms リファレンスマニュアル](https://digilent.com/reference/software/waveforms/waveforms-3/reference-manual)
(Supplies・Scope の節)。
