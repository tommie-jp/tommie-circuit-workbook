---
book: denken
chapter: 0
id: 0-9
title: 人体の抵抗を 3 V で測る — 乾いた手と濡れた手
tier: 200
source: 自作
board: BB
---

# 0-9 人体の抵抗を 3 V で測る — 乾いた手と濡れた手

感電の危なさは、体を流れる**電流**で決まる。同じ電圧に触れても、体の抵抗が小さければ電流は大きい。
体の抵抗の大半は**皮膚**にあり、乾いていると大きく、水や汗で濡れると何分の一にも下がる。
法規の章で接地の効果を考えるとき (13-1)、人体を 1 本の抵抗と見て電流を見積もる。その抵抗がどのくらいかを、
自分の指で、安全な 3 V と電流を絞る抵抗で測る。

**この題は感電の実験ではない。** 3 V で、直列の 10 kΩ (キロオーム) が電流を 0.3 mA 以下に絞る。
それでも次の約束を守る。

- 電極は**同じ手の親指と人差し指**で触る。両手で持たない (電流の道が胸を通らないようにする)
- 指に傷があるときはやらない。体に医療機器を入れている人はやらない
- 電源は AD3 の V+ (3 V) か単 3 電池 2 本だけ。USB の AC アダプタやほかの電源につながない

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| I = V<sub>RS</sub> / R<sub>S</sub> | RS の電圧から電流を出す (10 kΩ なら 10 mV = 1 µA (マイクロアンペア)) |
| R<sub>B</sub> = E / I − R<sub>S</sub> | 人体の抵抗。全体の抵抗 E/I から RS を引く |
| I<sub>max</sub> = E / R<sub>S</sub> | 電極どうしが触れても流れる電流の上限。3 V / 10 kΩ = 0.3 mA |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/circuit/09-body-resistance.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 3 V の電源・電極 A・指 (RB)・電極 B・RS の直列
style:
  standard: jis
  pitch: 1.2
parts:
  E1: battery 3,1 3,7 3
  RB: resistor 6,1 6,4 l=$\mathrm{R_B}$
  RS: resistor 6,4 6,7 10k
  M1: voltmeter 9,4 9,7 l=$\mathrm{CH1}$
  G1: ground 6,7
wires:
  - 3,1 -- 6,1
  - 3,7 -- 6,7 -- 9,7
  - 6,4 -- 9,4
notes:
  - box 5,1.5 8,3.3 blue
  - text 7,2.5: 指
```

</details>

- E1 は AD3 の Supplies の V+ を 3 V にしたもの
- 点線の枠が人体 (親指と人差し指の間) で、抵抗 R<sub>B</sub> と見る。上の端が電極 A、下の端が電極 B
- RS は電流を絞る抵抗と、電流を読むシャントを兼ねる。**RS を人体の下 (GND 側) に置いた**のは、CH1 を RS に当てるため。
  人体に直接 CH1 を当てると、Scope の入力の抵抗 (1 MΩ (メガオーム)) が乾いた指と同じくらいで、並列に入って読みが半分になる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| E1 | 電源 | 3 V (AD3 の Supplies の V+ を 3 V に設定)。題の決めで、人体に掛ける電圧を 5 V より低くする |
| RS | 抵抗 (1/4 W) | 10 kΩ。電流を 0.3 mA 以下に絞る |
| 電極 A・B | アルミ箔 | 2 cm 角を 2 枚。それぞれ机にテープで留め、みの虫クリップの線でブレッドボードへ |
| — | 水・食塩水 | コップの水道水と、水 100 mL に食塩 1 g ほどを溶かした水。指を浸してから拭かずに触る |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/00-tools/breadboard/09-body-resistance.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと電極 (アルミ箔) と Analog Discovery 3
board: half
parts:
  RS: resistor c12 c18 10k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [V+, GND, 1+, 1-]
  EL:
    type: device
    at: bottom
    label: "電極 (アルミ箔)"
    pins: [A, B]
wires:
  - AD.V+ -- a5 red
  - AD.GND -- -t10 black
  - AD.1+ -- a12 blue
  - AD.1- -- -t15 black
  - a18 -- -t18 black
  - e5 -- f5 red
  - e12 -- f12 orange
  - EL.A -- j5 orange
  - EL.B -- j12 white
```

</details>

- 5 列が E1 (3 V)。上のブロックに V+、赤の短い線で下のブロックへ渡して電極 A の線
- 12 列が電極 B。電極 B の線は下のブロックの 12 列、橙の短い線で上へ渡して RS (12〜18 列) と CH1
- RS の下 (18 列) を − レール (GND) へ
- 電極の線はみの虫クリップでアルミ箔をはさむ。2 枚の箔は 3 cm ほど離して机に貼る

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Supplies | V+ = 3 V。Enable してから Master Enable を入れる |
| Scope | CH1 = RS の両端 (12 列と GND)。乾いた指は 50 mV/div、濡れた指は 500 mV/div。DC |
| 読み方 | 指を当てて 5 秒待ち、CH1 の Average を読む。皮膚の抵抗は押す強さと時間でゆっくり変わるので、同じ強さで押す |

手順: 1) 電極に触れずに CH1 が 0 V なのを見る。2) 乾いた親指と人差し指で A と B を押す。3) 指を水道水に浸し、拭かずに押す。
4) 食塩水で同じく押す。5) 手を洗って拭く。

見るのは直流の電圧なので、オシロの図は付けない。

## 見るべき値

目安。**乾いた指 1 MΩ、水で濡れた指 100 kΩ、食塩水で濡れた指 20 kΩ と仮定した** (指先の小さな面積で、低い電圧のとき。
人・季節・押す強さで 1 桁ほど変わる)。CH1 の値は Scope の入力の 1 MΩ が RS に並列に入った分を含む。

| 状態 | CH1 (RS の電圧) | 電流 I | R<sub>B</sub> = E/I − R<sub>S</sub> |
| --- | --- | --- | --- |
| 乾いた指 | 29.4 mV | 2.94 µA | 1.01 MΩ |
| 水道水で濡れた指 | 270 mV | 27.0 µA | 101 kΩ |
| 食塩水で濡れた指 | 993 mV | 99.3 µA | 20.2 kΩ |
| 電極どうしが触れた | 3.00 V | 300 µA | 0 |

R<sub>B</sub> の列は、Scope の入力の分を無視して E/I − R<sub>S</sub> で出した値で、1 % 大きく出る (10 kΩ と 1 MΩ の並列は 9.90 kΩ)。

分かること:

- **濡れると抵抗は 1/10 から 1/50 になる。** 皮膚の表面の乾いた角質が電気を通しにくく、水と塩 (汗と同じ) が通り道を作る
- 同じ電圧に触れても、濡れた手の電流は乾いた手の何十倍にもなる。風呂場や屋外の雨の日の感電が危ないのはこのため
- この題の 3 V・指 2 本の値は、高い電圧で手から足へ流れるときの人体の抵抗よりずっと大きい。電圧が高いと皮膚の抵抗は破れて下がり、
  体の中 (数百 Ω) が残る。電験の計算で人体の抵抗を数百 Ω〜数 kΩ と置くのは、この危ない側の値を使うから。
  **この題の値を感電の見積りに使わない** (13-1 では、危ない側の値として人体を 1 kΩ の抵抗で表す)
- 電流の上限は RS が決める。どんな触り方をしても 0.3 mA を超えない回路にしてから人体を測るのが、この題の一番の決まり

## LTspice での確かめ

`sim/09-body-resistance.cir` で、3 V・R<sub>B</sub>・RS 10 kΩ・Scope の入力 1 MΩ (RS に並列) を直流で解いた。R<sub>B</sub> は本文の仮定の 4 通り。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 乾いた指 (1 MΩ) の CH1 / 電流 | 29.4 mV / 2.94 µA | 29.41 mV / 2.971 µA (RB の電流) | 合う (本文の電流は CH1 ÷ 10 kΩ で、1 % 小さい) |
| 水道水 (100 kΩ) の CH1 | 270 mV | 270.3 mV | 合う |
| 食塩水 (20 kΩ) の CH1 | 993 mV | 993.4 mV | 合う |
| 電極が触れた (0 Ω) の電流 | 300 µA | 303 µA (Scope の入力の分を含む) | 合う |
| CH1 から出した R<sub>B</sub> | 1.01 MΩ・101 kΩ・20.2 kΩ | 1.010 MΩ・101.0 kΩ・20.20 kΩ | 合う |

</details>

人体の抵抗の値そのものは仮定で、LTspice は測り方の計算 (分圧と Scope の入力の影響) だけを確かめた。

## 出典

自作。

参考: [感電](https://ja.wikipedia.org/wiki/%E6%84%9F%E9%9B%BB)、[Electric shock (Wikipedia)](https://en.wikipedia.org/wiki/Electric_shock)
