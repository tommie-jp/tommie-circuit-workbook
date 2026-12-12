---
book: circuits
chapter: 13
id: 13-3
title: CV と CC の切り替わりを負荷で見る
tier: 100
source: 自作
board: BB
---

# 13-3 CV と CC の切り替わりを負荷で見る

13-1 (CV) と 13-2 (CC) は別々の回路で見た。この題では**同じ回路のまま
負荷を変えて**、電源が CV から CC へ切り替わる瞬間を表と V-I の折れ線で見る。
0-6 の図 1 と同じ考え方を、値を細かく振って追う。

## 説明

負荷を可変抵抗 (ここでは半固定抵抗を、2 端子の可変抵抗 = レオスタットとして使う) にして、
大きい方から小さい方へ動かす。

- 負荷抵抗が大きいうちは、必要な電流が制限値より小さいので CV。出力
  電圧は設定どおり一定で、電流は負荷が小さくなるにつれ増える
- ある抵抗値で、必要な電流が電流制限に届く (切り替わり点)
- それより負荷抵抗が小さいと CC。出力電流は制限値で一定で、電圧は
  負荷抵抗に比例して下がる (V = I<sub>limit</sub> × R)

切り替わり点の抵抗は、設定電圧 V<sub>set</sub> と電流制限 I<sub>limit</sub> から
R<sub>crossover</sub> = V<sub>set</sub> / I<sub>limit</sub> で計算できる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/13-bench-supply/circuit/03-cv-cc-crossover-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 電源 + 可変抵抗の負荷
parts:
  U1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "GND", "-"]
    turn: mirror
  RL: resistor-var 6,2 6,4 1k
  G1: ground 6,4
  G2: ground 3,3
wires:
  - U1.+ -| 6,2
  - U1.- -| 3,3
style:
  grid: on
  pitch: 1.2
```

</details>

電圧設定 **6.0 V**、電流制限 **15 mA** とする。切り替わり点は

R<sub>crossover</sub> = 6.0 V / 15 mA = **400 Ω (オーム)** (計算値)

## 実体配線図

半固定抵抗 (ポテンショメータ) の**ワイパーを片方の端に短絡**すると、
2 端子の可変抵抗 (レオスタット) として使える。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/13-bench-supply/breadboard/03-cv-cc-crossover.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 半固定抵抗を負荷にして、RS と AD3 をつなぐ
board: half
parts:
  PSU:
    type: device
    at: top
    label: PSU
    pins: ["+", "-", "GND"]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 2+, 1-, 2-, GND]
  RL: potentiometer c10(1) c11(W) c12(2) 1k
  RS: resistor e12 e16 10
wires:
  - PSU.+ -- +t3 red
  - +t10 -- a10 red
  - e10 -- e11
  - a16 -- -t16 black
  - PSU.- -- -t9 black
  - AD.1+ -- a12 orange
  - AD.2+ -- +t14 gray
  - AD.1- -- -t18 black
  - AD.2- -- -t20 black
  - AD.GND -- -t22 black
```

</details>

- `RL` (半固定抵抗) の 1 番 (10 列) と W (11 列) をジャンパ (e10〜e11) で結ぶと、そこから 2 番 (12 列) までの
  抵抗だけが効くレオスタットになる。つまみを回すと 0 Ω 〜 1 kΩ で変わる
- 1 番と 2 番を入れ替えてもよい (抵抗に極性は無い)
- RL の下に RS (10 Ω) を直列に入れて電流を電圧に変える。RS を入れた分、実際の切り替わりは 390 Ω になる (下の XY の節)。
  下の表は RS を除いた理想の計算
- AD3 の 1+ は RL と RS の間 (12 列)、2+ は赤いレール (電源の出力)。1−・2−・GND は青いレール (電源の −)。
  電源の出力は接地から浮いているので、GND を − に挟んでよい

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| RL | 半固定抵抗 (レオスタット接続) | 1 kΩ |
| — | 安定化電源 | CV/CC 機能つき (電圧・電流とも可変) |
| RS | 抵抗 (1/4 W) | 10 Ω (電流を電圧に変えるシャント) |
| — | Analog Discovery 3 | Scope の 2 ch (1 ch が RS の電圧、2 ch が電源の出力電圧) |

## 計器の設定

この題の主役は電源装置なので、電源は AD3 の Supplies ではなく安定化電源 (AD3 の Reference Manual に載る Supplies の上限の設定は全体の電力 (Max Power) と温度だけで、電流制限 (CC) が無く、電流制限の実験に向かない)。
AD3 は Scope で電源の出力を見る。出力は直流なので、つまみを回して負荷を変えていく様子を、時間の波形で見る。
ブレッドボードを流れる電流は最大 15 mA で、ブレッドボードの範囲 (1 穴 200 mA) に収まる。

| 項目 | 値 |
| --- | --- |
| 電源の電圧設定 | 6.0 V |
| 電源の電流制限 | 15 mA |
| 負荷 | 1 kΩ の半固定抵抗を大きい方から小さい方へ動かす |
| AD3 の Scope | 1 ch (RS の電圧 = 電流) 25 mV/div、2 ch (出力電圧) 1 V/div、時間軸 1 s/div。0 V は画面の下寄り (下から 0.5 目盛)。DC 結合 |
| トリガ | 単発 (Single)、1 ch の立ち上がりに合わせて待たせる。つまみは 8 秒ほどかけて回し切る |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/13-bench-supply/scope/03-cv-cc-crossover.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 負荷を 8 秒で 1 kΩ から 0 Ω へ回す — 電流が頭打ち、電圧が下がる
time: 1s/div
trigger: ch1 rising 59.4mV at -5div
ch1: {wave: "= min(60V / (1000 * max(1 - t / 8s, 0) + 10), 150mV)", range: 25mV/div, position: -3.5div}
ch2: {wave: "= min(0.015V * (1000 * max(1 - t / 8s, 0) + 10), 6V)", range: 1V/div, position: -3.5div}
cursors: [4.88s, 8.5s]
measure: [vmax, vmin]
notes:
  - text ch2 5s 6V: CC に入る (4.88 s)
```

</details>

図3 は理想 (計算) の画面で、つまみを 8 秒かけて一定の速さで回したときの形。1 ch は RS の電圧 (電流 × 10 Ω)、2 ch は電源の出力電圧。
読み方は次のとおり。

- 左 (4.88 s まで) は CV。2 ch が 6.0 V で平ら、1 ch (電流) は負荷が減るので上がる
- X1 (4.88 s) が切り替わり点。1 ch が 150 mV (= 15 mA) に届き、2 ch はまだ 6.0 V
- X1 から右は CC。1 ch が 150 mV (15 mA) で平ら、2 ch は負荷に比例して下がる
- 8 s でつまみが 0 Ω に達する。X2 (8.5 s) では 2 ch が 0.15 V (RS の分)、1 ch が 150 mV のまま

## 見るべき値

図3 の読み値 (計算値)。1 ch の最大 150 mV、最小は 59.4 mV (60 V ÷ 1010)。2 ch の最大 6.00 V、最小 0.15 V。

負荷抵抗ごとの出力電圧・電流 (計算値)。400 Ω が切り替わり点。

| 負荷 R | 状態 | 出力電圧 (計算値) | 出力電流 (計算値) |
| --- | --- | --- | --- |
| 1000 Ω | CV | 6.00 V | 6.0 mA |
| 700 Ω | CV | 6.00 V | 8.6 mA |
| 500 Ω | CV | 6.00 V | 12.0 mA |
| 400 Ω | 切り替わり点 | 6.00 V | 15.0 mA |
| 300 Ω | CC | 4.50 V | 15.0 mA |
| 200 Ω | CC | 3.00 V | 15.0 mA |
| 100 Ω | CC | 1.50 V | 15.0 mA |
| 50 Ω | CC | 0.75 V | 15.0 mA |

- CV の間 (400 Ω 以上) は、電圧が一定 6.00 V のまま、電流が負荷に反比例して
  増える。横軸を電流、縦軸を電圧にした V-I の折れ線では、この区間は電流が
  増えても電圧が変わらない横線になる
- CC に入る (400 Ω 未満) と、電流が一定 15.0 mA のまま、電圧が負荷に比例して
  下がる。折れ線ではここから 15 mA の所で真下に下りる縦線になる
  (2 本の線で「┐」の形。これが電源の出力特性)
- 400 Ω での電力は I<sup>2</sup>R = (15 mA)<sup>2</sup> × 400 Ω ≈ 90 mW で、この表の
  中で一番大きい (CV 側は R が大きいほど、CC 側は R が小さいほど電力が
  下がるため)。半固定抵抗の定格 (0.5 W 前後が一般的) に十分収まる

13-1 の CV、13-2 の CC は、この表の両端 (1000 Ω 側と 100 Ω 側) を
それぞれ抵抗と LED という具体的な負荷で見た題にあたる。

## オシロスコープで V-I のグラフを描く

表の 8 点を 1 つずつ測る代わりに、オシロスコープの XY 表示 (CH1 を横軸、CH2 を縦軸に
して点を描く表示) で、つまみを回すあいだの電圧と電流をそのまま線に描かせる。電流は
オシロで直接測れないので、負荷の下に 10 Ω のシャント抵抗 RS (電流を電圧に変えるための
小さな抵抗) を入れ、その両端の電圧 (10 Ω × 1 mA = 10 mV) を電流の代わりに見る (図4)。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/13-bench-supply/circuit/03-cv-cc-crossover-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図4 シャント抵抗で電流を電圧にして XY 表示
parts:
  U1:
    type: device
    at: 2,2
    label: PSU
    pins: ["+", "GND", "-"]
    turn: mirror
  RL: resistor-var 6,2 6,4 1k
  RS: resistor 6,4 6,6 10
  M1: voltmeter 9,4 9,6 l=$\mathrm{CH1}$
  M2: voltmeter 12,2 12,6 l=$\mathrm{CH2}$
  G1: ground 6,6
  G2: ground 3,3
wires:
  - U1.+ -| 6,2
  - U1.- -| 3,3
  - 6,4 -- 9,4
  - 6,6 -- 9,6 -- 12,6
  - 6,2 -- 12,2
style:
  grid: on
  pitch: 1.2
```

</details>

- CH1 (横軸 X) は RS の両端 = 電流。CH2 (縦軸 Y) は電源の出力 = 電圧
- 2 本のプローブのグランド (ワニ口) は、どちらも電源の − (図の GND) に挟む。
  ほかの所には挟まない。オシロのグランドはコンセントの接地につながっていて、
  別の所に挟むとそこが接地に短絡する。電源の出力は普通は接地から浮いているので、
  − に挟むのは差し支えない
- ブレッドボードは図 2 のまま使う。AD3 の 1 ch (1+) が CH1 (12 列、RS の上の端)、2 ch (2+) が CH2 (+ レール)

手順:

1. オシロを XY 表示にし、下の表のとおり設定する。表示の残り (パーシステンス) を
   長め (無限か 10 秒ほど) にする
2. 半固定抵抗をいちばん大きい方 (1 kΩ) にしてから、電源の出力を入れる
3. つまみを 5 秒ほどかけてゆっくり小さい方へ回し切る。画面に点が走り、残りが線になる
4. 回し終えたら画面を止めて (Stop / Single) 読む。カーソルで角の位置を読むと、
   切り替わりの電流と電圧が分かる

| 項目 | 設定 |
| --- | --- |
| 表示 | XY (CH1 が横、CH2 が縦) |
| CH1 (電流) | DC 結合、20 mV/div (1 目盛 = 2 mA)、位置は左端を 0 に |
| CH2 (電圧) | DC 結合、1 V/div、位置は下端を 0 に |
| パーシステンス | 無限か 10 秒 |
| 電源 | 6.0 V、電流制限 15 mA (上と同じ) |

見えるはずの形 (計算値):

| 区間 | 画面の線 | 位置 |
| --- | --- | --- |
| CV (負荷が大きい) | 横線 | 縦 6.0 V (6 目盛)、横 6 mA (60 mV) から 15 mA (150 mV) へ伸びる |
| 切り替わり点 | 角 | 15 mA・6.0 V。RS を足した分だけ、負荷の抵抗は 390 Ω で切り替わる (6.0 V ÷ 15 mA − 10 Ω) |
| CC (負荷が小さい) | 縦線 | 横 15 mA (7.5 目盛) のまま、6.0 V から下へ。負荷 0 Ω まで回し切ると 0.15 V (RS の分) まで下りる |

- 線が角で丸くなったり、CC の縦線が少し傾いたりするのは、電源の電流制限の
  回路の応答や、出力の内部抵抗による (13-6 で扱う)。表の理想の角と比べる
- 角の右に一瞬はみ出す点が出たら、切り替わりの瞬間に電源の出力コンデンサから
  電流が流れた跡。つまみをもっとゆっくり回すと小さくなる
- 図 2 の AD3 のまま、WaveForms の Scope の XY 表示 (Analog Discovery の教科書の 2-5) で同じ線が描ける。
  AD の Supplies には電流制限が無いので、電源は安定化電源を使う

## LTspice での確かめ (対象外)

主役は安定化電源の CV / CC の動作で、電源装置の中身は SPICE に起こしていない。
本文の数字は算術で確かめた。切り替わり点は 6.00 V ÷ 15 mA = 400 Ω、CC では電圧が I<sub>limit</sub> × R になり、
300 / 200 / 100 / 50 Ω で 4.50 / 3.00 / 1.50 / 0.75 V。400 Ω の電力は (15 mA)² × 400 Ω ≈ 90 mW。

## 出典

自作。

参考: [安定化電源 (Wikipedia)](https://ja.wikipedia.org/wiki/安定化電源)、[定電流源 (Wikipedia)](https://ja.wikipedia.org/wiki/定電流源)、[WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)
