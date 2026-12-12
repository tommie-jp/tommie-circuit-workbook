---
book: circuits
chapter: 5
id: 5-10
title: 定電流 (LM317)
tier: 200
source: 自作
---

# 5-10 定電流 (LM317)

5-3 の 7805 は出力の**電圧**を一定に保った。可変の 3 端子レギュレータ LM317 は、OUT と ADJ のピンの間をいつも 1.25 V に保つ IC で、
その間に抵抗 R1 を 1 本入れると、R1 を流れる**電流**が 1.25 V ÷ R1 に決まる。この電流は ADJ のピンから先の負荷へそのまま流れるので、
負荷の抵抗が変わっても電流は変わらない。これが LM317 の定電流回路で、7-6 のパワー LED (350 mA) と同じ形を、
この題では 12.5 mA に絞ってブレッドボードに組み、Analog Discovery 3 (AD3) で中身を確かめる。

この題で見るのは 2 つ。

1. **電流が R1 だけで決まる**こと。R1 = 100 Ω (オーム) なら I = 1.25 V ÷ 100 Ω = 12.5 mA。負荷を 0 Ω から数百 Ω まで変えても、R1 の両端は 1.25 V のまま
2. **定電流には電圧の上限がある**こと (コンプライアンス電圧)。LM317 は IN と OUT の間に 3 V 以上の差がある範囲で 1.25 V を保証する
   (データシートの基準電圧の条件)。入力 10 V なら、負荷に掛けられる電圧は 10 − 3 − 1.25 = 5.75 V まで、負荷の抵抗は 5.75 V ÷ 12.5 mA ≈ 460 Ω まで。
   それより重い (抵抗が大きい) 負荷では、電流が 12.5 mA を割る

13-2 では電源装置の CC (定電流) の働きで電流を決めた。この題はそれを IC 1 個と抵抗 1 本で作る。2-9 の JFET の定電流とも比べられる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/circuit/10-lm317-constant-current.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 LM317 の定電流 (12.5 mA)
parts:
  V1: vsource 2,3 2,8 10
  CIN: capacitor 4,3 4,8 0.1u
  U1:
    type: ic3
    at: 6,3
    label: LM317
    pins: [IN, OUT, ADJ]
  M1: voltmeter 6,4.5 10,4.5 l=$\mathrm{CH1}$
  R1: resistor 6,6 10,6 100 i=I
  RL: resistor-var 10,6 10,8 1k
  M2: voltmeter 12,6 12,8 l=$\mathrm{CH2}$
  G1: ground 2,8
wires:
  - 2,3 -- 4,3 -- U1.IN
  - U1.OUT -- 6,4.5 -- 6,6
  - U1.ADJ -| 10,4.5 -- 10,6
  - 2,8 -- 4,8 -- 10,8 -- 12,8
  - 10,6 -- 12,6
style:
  grid: on
  pitch: 1.2
```

</details>

- V1 (10 V) は AD3 の Supplies の V+ (+5 V) と V− (−5 V) の間。5-3 と同じく、回路の基準 (図の GND) を V− に取る。
  5 V だけでは負荷に掛けられる電圧が 5 − 3 − 1.25 = 0.75 V しか残らないので、10 V にした
- R1 (100 Ω) が電流を決める。I = 1.25 V ÷ 100 Ω = **12.5 mA**。ADJ のピンからも 50 µA (マイクロアンペア、代表値) が負荷へ出るので、負荷の電流は 12.55 mA になるが、
  0.4 % なので以下では 12.5 mA と書く
- RL (1 kΩ の半固定抵抗をレオスタット接続) が負荷。CH1 は R1 の両端 (OUT と ADJ の差 = 電流 × 100 Ω)、CH2 は負荷の両端
- CIN (0.1 µF) は入力のデカップリング。AD3 からの線が長いので、LM317 のすぐ近くに入れる (データシートが勧める入力のコンデンサ)
- LM317 は OUT から流れ出る電流が 10 mA (データシートの最大値) を下回ると出力を保てない (最小負荷電流)。12.5 mA はそれより多いので、R1 の電流だけで足りる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/breadboard/10-lm317-constant-current.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (下の赤レール = V+、青レール = V-)
board: half
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Supplies と Scope)
    pins: [V+, V-, 1-, 1+, 2+, 2-]
  U1: regulator/to220 e10 e11 e12 LM317
  CIN: capacitor +b14 -b14 0.1uF
  R1: resistor g11 g16 100 cap=above
  RL: potentiometer j20(1) j21(W) j22(2) 1k
wires:
  - AD.V+ -- +b3 red
  - AD.V- -- -b4 black
  - e10 -- f10 orange
  - e11 -- f11 yellow
  - e12 -- f12 red
  - j12 -- +b12 red
  - h10 -- h16 orange
  - f16 -- f20 orange
  - g20 -- g21 white
  - f22 -- -b24 black
  - AD.1+ -- j11 yellow
  - AD.1- -- j10 blue
  - AD.2+ -- j16 green
  - AD.2- -- -b27 black
```

</details>

- LM317 (TO-220) は印字面を手前、ピンを下にして左から ADJ・OUT・IN (図の 10・11・12 列)。上のブロックの e 行に挿し、
  3 本とも短い線で下のブロックの f 行へ渡す (TO-220 の胴が上のブロックの a〜d 行を覆うため)
- IN (12 列) は下の赤いレール (V+) へ (`j12`)。CIN は赤と青のレールの間 (14 列) に挿す
- R1 は OUT の 11 列から 16 列へ (`g11`–`g16`)。ADJ の 10 列から 16 列へ橙の線 (`h10`–`h16`) を渡して、16 列を ADJ の節点にする
- 負荷 RL は 20〜22 列。16 列から 1 番 (20 列) へ橙の線、1 番と W (21 列) を白の短い線でつなぎ、2 番 (22 列) を青いレール (V−) へ
- AD3 の Scope は差動で読む。1+ を OUT (`j11`)、1− を ADJ (`j10`) に当てると CH1 が R1 の両端。2+ を 16 列 (`j16`)、2− を青いレールに当てると CH2 が負荷の両端
- 下の青いレールは V− (−5 V) で、黒い線は V− に行く線。AD3 の GND (0 V) はこの回路のどこにもつながない

ブレッドボードを流れる電流は 12.5 mA で、ブレッドボードの範囲 (1 穴 200 mA) に収まる。AD3 の Supplies から取る電力は 10 V × 12.6 mA ≈ 126 mW で、
USB 給電の Supplies の目安 (2 レールで 1 W) の内側。

## 計器の設定

計器は AD3 の Supplies と Scope。電流は Scope の CH1 (R1 の両端の電圧 ÷ 100 Ω) で読む。負荷のつまみを回しながら、電流が動かないことを時間の波形で見る。

1. Supplies の V+ を 5 V、V− を −5 V にして Master を On にする
2. 半固定抵抗 RL を 0 Ω (反時計回りに回し切る。1 番と W の間が 0 Ω の向き) にしておく
3. Scope は DC 結合、時間軸 1 s/div。CH1 は 250 mV/div、CH2 は 1 V/div、どちらも 0 V を下から 2 目盛 (−3 div) に置く
4. トリガは単発 (Single)、CH2 の立ち上がり 10 mV。待たせてから、RL を 8 秒ほどかけて 1 kΩ まで一定の速さで回す

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/scope/10-lm317-constant-current.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 負荷を 8 秒で 0 Ω から 1 kΩ へ回す — 電流は 460 Ω まで 12.5 mA
time: 1s/div
trigger: ch2 rising 10mV at -5div
ch1: {wave: "= min(1.25V, 700V / (100 + 125 * min(max(t / 1s, 0), 8)))", range: 250mV/div, position: -3div}
ch2: {wave: "= min(0.0125V, 7V / (100 + 125 * min(max(t / 1s, 0), 8))) * 125 * min(max(t / 1s, 0), 8)", range: 1V/div, position: -3div}
cursors: [2s, 6s]
measure: [vmax, vmin]
notes:
  - text ch2 3.68s 5.75V: 入出力差が 3 V を割る (460 Ω)
```

</details>

図3 は理想 (計算) の画面で、LM317 を「入出力差 3 V で頭打ち」とした保守側のモデル (下の LTspice と同じ) で描いた。読み方は次のとおり。

- 左の区間 (0〜3.7 s、RL が 0〜460 Ω) は定電流。CH1 は 1.25 V (= 12.5 mA) で平ら、CH2 (負荷の電圧) は RL に比例して上がる。X1 (2 s、RL 250 Ω) で CH2 は 3.13 V
- 3.7 s (RL ≈ 460 Ω、CH2 ≈ 5.75 V) で入出力差が 3 V を割り、定電流が外れる。そこから右は、電流が (10 V − 3 V) ÷ (100 Ω + RL) で下がる
- X2 (6 s、RL 750 Ω) では CH1 が 0.82 V (8.2 mA)、CH2 が 6.18 V
- 実物の LM317 の入出力差は、この電流なら 3 V より小さくても働くことが多い (データシートの図では 2 V 前後)。そのときは平らな区間が右へ延びる。
  3 V はデータシートが 1.25 V を**保証**する条件で、設計ではこちらで見積もる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | 可変 3 端子レギュレータ (TO-220) | LM317 (基準電圧 1.25 V、OUT-ADJ 間) |
| R1 | 抵抗 (1/4 W) | 100 Ω (電流を決める。損失 1.25 V × 12.5 mA ≈ 16 mW) |
| RL | 半固定抵抗 (レオスタット接続、0.5 W 前後) | 1 kΩ (負荷。最大の損失は 460 Ω のとき (12.5 mA)² × 460 Ω ≈ 72 mW) |
| CIN | セラミックコンデンサ (104) | 0.1 µF |
| — | 電源 | AD3 の Supplies の V+ (+5 V) と V− (−5 V)、その間の 10 V。5 V だけでは定電流が働く負荷の電圧が 0.75 V しか残らないため |
| — | 計器 | AD3 の Scope (1+ = OUT・1− = ADJ、2+ = 負荷の上・2− = V−) |

LM317 の損失は、RL = 0 Ω のとき最大で (10 V − 1.25 V) × 12.5 mA ≈ 109 mW。TO-220 なら放熱器は要らない。

## 見るべき値

表の値は計算値 (LTspice の保守側のモデルと同じ)。電流は CH1 の読み ÷ 100 Ω。

| RL | 状態 | CH1 (R1 の両端) | 電流 | CH2 (負荷の電圧) |
| --- | --- | --- | --- | --- |
| 0 Ω | 定電流 | 1.25 V | 12.5 mA | 0 V |
| 100 Ω | 定電流 | 1.25 V | 12.5 mA | 1.25 V |
| 250 Ω | 定電流 | 1.25 V | 12.5 mA | 3.14 V |
| 460 Ω | 定電流の端 | 1.25 V | 12.5 mA | 5.75 V |
| 750 Ω | 外れる | 0.82 V | 8.2 mA | 6.18 V |
| 1 kΩ | 外れる | 0.64 V | 6.4 mA | 6.37 V |

- 定電流の区間で CH1 が動かないこと (1.2〜1.3 V の範囲。データシートの基準電圧の最小と最大) が、この回路の働きそのもの
- R1 を 62 Ω に替えると 20 mA (1.25 ÷ 62 = 20.2 mA)、240 Ω で 5.2 mA になる。ただし 5.2 mA は最小負荷電流 (最大 10 mA) を下回り、IC によっては保てない
- LED に一定の電流を流すなら、RL の代わりに LED を入れる。赤の LED (V<sub>F</sub> 約 2 V) なら 2 個直列 (約 4 V) でも 5.75 V に収まり、どちらにも 12.5 mA が流れる

## LTspice での確かめ

`sim/10-lm317-constant-current.cir` で、図1 を RL だけ変えて 6 つ並べ、`.op` で電流と電圧を読んだ。LM317 は挙動のモデル (仮定):
OUT = ADJ + 1.25 V で、OUT は IN − 3 V を超えない (データシートが 1.25 V を保証する入出力差の下限で頭打ち)。ADJ から 50 µA が出る。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 電流 (RL 0・100・250 Ω) | 12.5 mA | 12.55 mA (ADJ の 50 µA を含む) | 合う |
| R1 の両端 (RL 250 Ω) | 1.25 V | 1.250 V | 合う |
| 負荷の電圧 (RL 250 Ω) | 3.14 V | 3.14 V | 合う |
| 定電流の端 (RL 460 Ω) | 12.5 mA・5.75 V | 12.51 mA・5.75 V | 合う (460 Ω がちょうど境目) |
| RL 750 Ω | 8.2 mA・6.18 V | 8.24 mA・6.18 V | 合う |
| RL 1 kΩ | 6.4 mA・6.37 V | 6.37 mA・6.37 V | 合う |
| LM317 の損失 (RL 0 Ω) | 約 109 mW | 109 mW | 合う |

</details>

モデルは数式どおりに動くだけなので、この表は本文の算術を確かめたもの。実物の頭打ちの形 (入出力差が 2〜3 V の間の丸い角) は確かめていない。

## 出典

自作。

参考: [TI LM317 のデータシート](https://www.ti.com/lit/ds/symlink/lm317.pdf) (基準電圧・最小負荷電流・ADJ のピンの電流)、[定電流源 (Wikipedia)](https://ja.wikipedia.org/wiki/定電流源)、[三端子レギュレータ (Wikipedia)](https://ja.wikipedia.org/wiki/三端子レギュレータ)
