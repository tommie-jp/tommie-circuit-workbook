---
book: circuits
chapter: 5
id: 5-11
title: 昇圧スイッチング (MT3608)
tier: 200
source: 自作
era: 今
---

# 5-11 昇圧スイッチング (MT3608)

5-5 の Joule thief は、トランジスタ 1 石とコイルで 1.5 V から LED を光らせる電圧を作った。出力の電圧は決まらず、負荷で動いた。
今の昇圧は、コイル・ショットキーダイオード・スイッチの IC を 1 枚に載せたモジュールで作る。この題で使う **MT3608** の昇圧モジュールは、
1.2 MHz でスイッチを開け閉めし、出力を分圧して FB のピン (0.6 V) と比べ、出力の電圧を一定に保つ (データシートの値)。
出力の電圧は基板の半固定抵抗で決める。

この題では、電池 2 本ぶんの 3 V から 9 V を作り、**入力の電圧を 3 → 4 → 5 V と上げても出力は 9 V のまま、入力の電流が減る**ことを確かめる。
昇圧は電圧を上げるが、電力は増やせない。出力の電力 9 V × 9 mA = 81 mW を、入力の側が電力として払う。入力の電圧が低いほど、入力の電流は多い。

- 出力の電力: P<sub>out</sub> = 9.0 V² ÷ 1 kΩ (オーム) = **81 mW**
- 入力の電流: I<sub>in</sub> = P<sub>out</sub> ÷ (η (イータ) × V<sub>in</sub>)。η は効率 (出力の電力 ÷ 入力の電力)。損失が無ければ 3 V で 27 mA、5 V で 16 mA
- 効率は 100 % にならない。コイルの抵抗・ダイオードの順電圧・スイッチのオン抵抗・IC 自身の電流が熱になる

5-6 の降圧のモジュールと並べて読むとよい。降圧は入力の電流が出力より少なく、昇圧は多い。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/circuit/11-mt3608-boost.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 MT3608 の昇圧モジュールで 3 V から 9 V
parts:
  V1: vsource 2,3 2,7 3
  RS: resistor 2,3 5,3 1
  M2: voltmeter 2.5,1.5 4.5,1.5 l=$\mathrm{CH2}$
  U1:
    type: ic3
    at: 7,3
    label: MT3608
    pins: [IN, GND, OUT]
  RL: resistor 11,3 11,7 1k
  M1: voltmeter 13,3 13,7 l=$\mathrm{CH1}$
  G1: ground 2,7
wires:
  - 2,3 -- 2,1.5 -- 2.5,1.5
  - 4.5,1.5 -- 5,1.5 -- 5,3
  - 5,3 -- U1.IN
  - U1.GND -- 7,7
  - 2,7 -- 7,7 -- 11,7 -- 13,7
  - U1.OUT -- 11,3 -- 13,3
style:
  grid: on
  pitch: 1.2
```

</details>

- V1 は AD3 の Supplies の V+ (3〜5 V)。RS (1 Ω) は入力の電流を電圧に変えるシャント抵抗で、CH2 がその両端 (1 mA で 1 mV)
- U1 は MT3608 の昇圧モジュール。基板の上で VIN− と VOUT− は同じ GND なので、図では GND のピン 1 本にまとめた。
  モジュールの中は、コイル (22 µH (マイクロヘンリー) 前後)・ショットキーダイオード・入力と出力のコンデンサ (22 µF 前後)・帰還の分圧 (半固定抵抗) と MT3608
- RL (1 kΩ) が負荷、CH1 が出力の電圧
- 出力は 0.6 V × (1 + R1 ÷ R2) で決まる (R1・R2 はモジュールの中の帰還の分圧)。9.0 V なら R1 ÷ R2 = 14

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/breadboard/11-mt3608-boost.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 RS と負荷をブレッドボードに、モジュールは外に置く
board: half
parts:
  AD:
    type: device
    at: bottom
    label: Analog Discovery 3 (Supplies と Scope)
    pins: [GND, 2+, V+, 2-, 1+, 1-]
  M1:
    type: device
    at: top
    label: MT3608 昇圧モジュール (9.0 V に調整済み)
    pins: [VIN-, VIN+, VOUT-, VOUT+]
  RS: resistor h4 h9 1
  RL: resistor c14 c19 1k
wires:
  - AD.V+ -- j4 red
  - AD.GND -- -b2 black
  - -b30 -- -t30 black
  - f9 -- e9 orange
  - M1.VIN+ -- a9 orange
  - M1.VIN- -- -t6 black
  - M1.VOUT- -- -t12 black
  - M1.VOUT+ -- +t13 red
  - +t14 -- a14 red
  - a19 -- -t19 black
  - AD.2+ -- g4 yellow
  - AD.2- -- i9 blue
  - AD.1+ -- +b22 green
  - AD.1- -- -b24 black
  - +t26 -- +b26 red
```

</details>

- モジュールはピンヘッダを付けずに基板の外に置き、線で配線する。ブレッドボードを通るのは直流だけで、1.2 MHz のスイッチの電流はモジュールの中で閉じる
- AD3 の V+ (赤) は下のブロックの 4 列 (`j4`) へ。RS (`h4`–`h9`) を通って 9 列から上のブロックへ (`f9`–`e9`)、そこからモジュールの VIN+ (橙) へ
- モジュールの VIN− と VOUT− は上の青いレール (GND) へ。VOUT+ (赤) は上の赤いレールへ。上の赤いレールが 9 V になる
- RL (`c14`–`c19`) は上の赤いレールと青いレールの間。上下のレールは 26 列 (赤) と 30 列 (黒) の線でつなぎ、下のレールで 1+・1− を取る
- 2+ (黄) は RS の電源側 (`g4`)、2− (青) は RS のモジュール側 (`i9`) に当てる。CH2 は差動で RS の両端を読む
- 線は交差しない。赤は V+ と 9 V の線だけ、黒は GND の線だけ

ブレッドボードを流れる電流は入力の 29 mA が最大で、ブレッドボードの範囲 (1 穴 200 mA) に収まる。AD3 の V+ から取る電力は 5 V × 29 mA ≈ 0.15 W より小さく、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) に収まる。

## 計器の設定

計器は AD3 の Supplies と Scope。Supplies で入力の電圧を変え、Scope で出力 (CH1) と入力の電流 (CH2) を同じ画面で見る。

1. **先に出力を合わせる**。RL を外し、V+ を 5 V にして、CH1 を見ながらモジュールの半固定抵抗を回して 9.0 V にする。
   買ったままのモジュールは出力の電圧が決まっていないので、負荷をつなぐ前に必ず合わせる。RL を戻す
2. V+ を 3 V にする。Scope は DC 結合、時間軸 10 s/div、Mode を Screen にする
3. CH1 は 500 mV/div・オフセット 9 V (出力の 9 V が画面の真ん中)、CH2 は 5 mV/div
4. 25 秒ごとに V+ を 1 V ずつ上げる (3 V → 4 V → 5 V)

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/scope/11-mt3608-boost.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 入力を 3 → 4 → 5 V に上げると、出力 9 V のまま入力の電流が減る
time: 10s/div
trigger: ch2 falling 25mV at -2.5div
ch1: {wave: dc 9V, range: 500mV/div, position: -18div}
ch2: {wave: "= 28.9mV - 7.1mV * step(t) - 4.8mV * step(t - 25s)", range: 5mV/div, position: -4div}
cursors: [-12s, 37s]
measure: [vmax, vmin]
notes:
  - text ch2 -20s 28.9mV: 3 V
  - text ch2 5s 21.8mV: 4 V
  - text ch2 30s 17.0mV: 5 V
```

</details>

図3 は理想 (計算) の画面で、CH2 の値は下の LTspice のモデルの読み (効率 93〜96 %)。読み方は次のとおり。

- CH1 (出力) は 500 mV/div に拡大しても平らな 9.00 V のまま。入力を変えても出力は動かない
- CH2 (入力の電流) は、3 V で 28.9 mV (= 28.9 mA)、4 V で 21.8 mA、5 V で 17.0 mA と階段で下がる。入力の電圧 × 電流はどの段でも約 85 mW
- 実物の効率はモデルより低いことが多く、CH2 はこの図より 1 割ほど高く出てもおかしくない (目安)。比べるのは、電圧 × 電流がほぼ一定になること

スイッチの波を見たければ、CH1 を AC 結合・20 mV/div・時間軸 500 ns/div にして出力のさざ波を見る。1.2 MHz の周期 (833 ns) の小さな波と、
スイッチの切り替わりの髭が見える。大きさはモジュールのコンデンサと配線で変わるので、数は決めない。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | 昇圧 DC-DC モジュール | MT3608 (入力 2〜24 V、出力 28 V まで、1.2 MHz、データシートの値)。出力は半固定抵抗で 9.0 V に合わせる |
| RS | 抵抗 (1/4 W) | 1 Ω (入力の電流を見るシャント。損失 (29 mA)² × 1 Ω ≈ 0.8 mW) |
| RL | 抵抗 (1/4 W) | 1 kΩ (負荷。損失 81 mW。1/4 W の半分以下) |
| — | 電源 | AD3 の Supplies の V+ を 3〜5 V。電池 2〜3 本ぶんの入力を Supplies で作る |
| — | 計器 | AD3 の Scope (1+ = 出力、2+・2− = RS の両端) |

## 見るべき値

表の値は LTspice のモデルの読み (実物の効率は低めに出る)。電流は CH2 の読みを 1 Ω で割る。

| 入力 V+ | 出力 (CH1) | 入力の電流 (CH2) | 入力の電力 | 効率 (モデル) | スイッチのオンの割合 (モデル) |
| --- | --- | --- | --- | --- | --- |
| 3 V | 9.00 V | 28.9 mA | 86.6 mW | 94 % | 52 % |
| 4 V | 9.01 V | 21.8 mA | 87.3 mW | 93 % | 43 % |
| 5 V | 9.01 V | 17.0 mA | 84.8 mW | 96 % | 33 % |

- 出力の電力は 81 mW で一定。入力の電力がそれより数 mW 大きいのが損失
- スイッチのオンの割合 (デューティ) は、コイルの電流が途切れなく流れる重い負荷なら 1 − V<sub>in</sub> ÷ V<sub>out</sub> (3 V で 67 %) になる。
  この題の 9 mA は軽く、コイルの電流は 1 周期ごとに 0 まで戻る (電流不連続)。そのためオンの割合はそれより小さい (モデルで 52 %)。
  コイルの電流の山は 67 mA (モデル)
- 入力を 2 V より下げると MT3608 は止まる (低電圧で止める働き、データシートの 1.98 V)。止まっても出力はコイルとダイオードを通って入力 − 0.3 V 前後になり、0 V にはならない
- AD3 の V+ を 5 V より上げられないので、この題の入力は 5 V まで。入力を上げても出力が 9 V を超えない (昇圧なので入力 ≦ 出力の範囲で働く)

## LTspice での確かめ

`sim/11-mt3608-boost.cir` で、図1 を入力 3・4・5 V で 40 ms 動かし、最後の 4 ms の平均を読んだ。MT3608 は挙動のモデル (仮定): 1.2 MHz ののこぎり波と
誤差増幅の出力を比べてスイッチを入れる固定周波数の PWM で、FB 0.6 V・最大デューティ 90 %・スイッチのオン抵抗 80 mΩ (データシートの代表値)。
コイル 22 µH (DCR 0.1 Ω)・ダイオード (1N5819 のモデルで代用)・出力 22 µF はモジュールの部品の仮定。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 出力 (入力 3・4・5 V) | 9.0 V | 9.005・9.007・9.010 V | 合う |
| 入力の電流 (3・4・5 V) | 28.9・21.8・17.0 mA | 28.9・21.8・17.0 mA | 本文の値は LTspice の読み |
| 出力の電力 | 81 mW | 81.1 mW | 合う |
| 効率 (3・4・5 V) | 93〜96 % | 93.6・93.0・95.7 % | 本文の値は LTspice の読み |
| デューティ (3・4・5 V) | 52・43・33 % | 51.8・42.7・32.7 % | 合う (電流不連続) |
| コイルの電流の山 (3 V) | 67 mA | 66.9 mA | 合う |

</details>

モデルはスイッチの切り替わりの損失・IC 自身の電流 (データシートの 1.6 mA)・コイルの鉄の損失を入れていないので、効率は実物より高い。
実物の MT3608 は負荷が軽いとパルスを間引く (データシートに PFM の静止電流の欄がある) ことがあり、その振る舞いもモデルには無い。

## 出典

自作。

参考: [MT3608 のデータシート (Olimex の資料)](https://www.olimex.com/Products/Breadboarding/BB-PWR-3608/resources/MT3608.pdf)、[DC-DC コンバータ (Wikipedia)](https://ja.wikipedia.org/wiki/DC-DCコンバータ)、[Boost converter (Wikipedia)](https://en.wikipedia.org/wiki/Boost_converter)
