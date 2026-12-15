---
book: etc
chapter: 5
id: 5-3
title: 受信回路 — 100 Ω 終端と 74HC14 で差動を 3.3 V の論理に戻し、ロジアナで読む
tier: 300
source: 自作
board: PF
---

# 5-3 受信回路 — 100 Ω 終端と 74HC14 で差動を 3.3 V の論理に戻し、ロジアナで読む

> [!WARNING]
> **この工作 (5 章 ethernet-10base-t) は、まだ実機で測っていない。** 74HC14 の閾値とバイアスの余裕は
> データシートの代表値からの計算で、ルータの信号を取りこぼさずに読めるかは組んで確かめてほしい。

ブレッドボードでなくユニバーサル基板に組むのは 5-2 と同じ理由 (線の上の信号が 10 MHz)。
5-2 の基板 (7×9 cm を横に置いた 9×7 cm) に、受信回路を足す。送信回路の部品と線は 5-2 と同じ場所に置く。
Pico 2 には 5-2 のプログラムをそのまま載せる。
RJ45 は 5-1・5-2 と同じ秋月 LAN コネクターDIP化キット (105404)。

## ねらい

ルータから来る 10BASE-T の信号 (差動 ±2.5 V、浮いている) を、Pico 2 が読める **0〜3.3 V の論理**に
戻す。やることは 3 つ。

1. **終端**: 対の両端に 100 Ω (オーム) を付け、線路のインピーダンスに合わせる (反射を無くす)。51 Ω × 2 = 102 Ω で代える
2. **バイアス**: 対は相手のトランスで浮いているので、終端の**中点**を 1.65 V に固定する
   (51 Ω を 2 本直列にして中点を出す)。すると RX+ は 1.65 V を中心に +1.25 V、RX− は −1.25 V 振れる
3. **しきい値で切る**: RX+ を 74HC14 (シュミットトリガの NOT) に入れる。ヒステリシスがあるので、
   雑音と小さな振れを無視して、差動が正なら H、負なら L を出す。2 段通して向きを戻す

74HC14 の出力 RXD は 3.3 V の論理なので、Analog Discovery 3 のロジアナにそのまま入り (`logic` の図)、
Pico 2 の GP22 にもつなぐ (読むのは 5-4)。5-2 の送信を同じ Pico 2 で動かしておくと、ルータが
リンクし、リンクパルス (NLP) とブロードキャストのフレームが流れてくる。送信を止めていても、
ルータは FLP バースト (5-1) を出し続けるので、それだけでも受信回路は確かめられる。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/05-ethernet-10base-t/circuit/03-rx-front-end.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 受信回路の終端とバイアスと 74HC14 (送信の R1・R2 は 5-2 と同じ)
parts:
  MCU: pico2 2,7
  R2: resistor 5,9.25 7,9.25 47
  R1: resistor 5,10.5 7,10.5 47
  J1:
    type: device
    at: 13,10
    label: RJ45 (105404)
    pins: [P3, P6, P1, P2]
  R3a: resistor 11,3.5 11,4.5 51
  R3b: resistor 11,4.5 11,5.5 51
  U1A: not 7,3.5 mirror 74HC14
  U1B: not 5,3.5 mirror 74HC14
  R5: resistor 10,4.5 10,6.5 1k
  R4: resistor 8,4.5 8,6.5 1k
  G1: ground 10,6.5
  V1: vcc 8,6.5 3.3V
  LA:
    type: device
    at: 2.5,1
    label: AD3 Logic
    pins: [DIO0, GND]
    turn: mirror
  G3: ground 3.6,2.25
wires:
  - MCU.GP17 -- 4,9.25 -- 5,9.25
  - MCU.GP16 -| 4.5,10.5 -- 5,10.5
  - 7,9.25 -- 11,9.25 |- J1.P1
  - 7,10.5 -- 10.5,10.5 |- J1.P2
  - J1.P3 -| 11.8,3.5 -- 9,3.5 -- U1A.in
  - J1.P6 -| 11.5,5.5 -- 11,5.5
  - 11,4.5 -- 10,4.5 -- 8,4.5
  - U1A.out -- U1B.in
  - U1B.out -- 4.5,3.5 -- 4.5,7.5 -- MCU.GP22
  - LA.DIO0 -| 4.5,3.5
  - LA.GND -| 3.6,2.25
notes:
  - text 11.5,2.75 small: RX+ (ピン 3)
  - text 12.5,6 small: RX- (ピン 6)
  - text 12.5,4.5 small left: 中点 1.65 V
  - text 1,12 small left: U1 の 14 番 (VCC) は 3.3 V、7 番 (GND) は GND。間に C3 100 nF
  - text 1,12.5 small left: 使わない入力 (3A から 6A) は 3A だけ GND、残りは VCC へ
  - text 8,12 small left: R1・R2 と J1 のピン 1・2 は 5-2 の送信回路
  - text 8,12.5 small left: AD3 Scope は 1+ を RX+、1- を RX-、2+ を RXD、2- を GND に
```

</details>

| 部品 | 値 | 備考 |
| --- | --- | --- |
| R3a・R3b | 51 Ω × 2 | 終端 (直列で 102 Ω)。線路の特性インピーダンス (100 Ω) に合わせ、中点をバイアスに使う |
| R4・R5 | 1 kΩ | 3.3 V を 2 分して 1.65 V を終端の中点に与える。1.65 mA 流れる |
| U1 | 74HC14 (3.3 V) | 6 回路のシュミットトリガ NOT。1A→1Y→2A→2Y の 2 段。C3 100 nF を 14・7 番の間に。使わない入力は、3A だけ GND、4A〜6A は VCC |
| C3 | 100 nF (セラミック) | U1 の電源ピンのそばのバイパス。図1 には書かず、基板図に置く |
| J1 | 秋月 LAN コネクターDIP化キット ([105404](https://akizukidenshi.com/catalog/g/g105404/)) | RJ45 ジャック。ピン 3 (RX+)・6 (RX−) を受信に、1・2 を送信に使う。仕様と導通の確かめ方は 5-1 |
| R1・R2 | 47 Ω | 送信の直列抵抗 (5-2 と同じ) |
| 電源 | Pico 2 の 3.3 V | 74HC14 とバイアスの 1.65 mA だけ |

- **バイアスの余裕**: 74HC14 の 3.3 V でのしきい値は、データシートの 2.0 V と 4.5 V の値から
  内挿して V<sub>T+</sub> ≈ 1.9 V、V<sub>T−</sub> ≈ 1.2 V (代表値。品種で違う)。RX+ は 1.65 ± 1.25 V =
  0.4〜2.9 V で振れるので、上に 1.0 V、下に 0.8 V の余裕がある。ケーブルが長くて振幅が 2 V まで落ちても
  (±1.0 V → 0.65〜2.65 V) 切れる
- **保護抵抗は付けない**: RX+ の振れは 0.4〜2.9 V で 74HC14 の電源の範囲に収まるので、入力の保護抵抗 (数百 Ω) は要らない。
  ケーブルを抜き挿しする所に静電気が乗る心配があるときは、U1 の 1 番の前に 470 Ω を足す (入力容量 5 pF との時定数は 2.4 ns)
- **コンデンサは付けない**: 中点は R4・R5 で作るだけにした。対の信号は中点に対して対称で、中点には電流がほとんど流れない。
  同相雑音が気になるときだけ、中点と GND の間に 100 nF を足す
- **スケルチ**: 実物の受信機は 300〜585 mV 以下の信号を無視する。74HC14 のヒステリシス (0.7 V ほど) が
  同じ役をする。リンクパルス (正の 100 ns) は 1 発で H になる
- **74HC14 の速さ**: 伝搬遅延は 3.3 V で 20 ns 程度 (4.5 V で代表 13 ns)。シンボル 50 ns に対して 2 段で 40 ns
  遅れるが、遅れは一定なので波形の形は保たれる。速い品種 (74AHC14・74LVC14) に替えれば数 ns になる
- **なぜ 2 段か**: 1 段では RX+ が正のとき L になり、ロジアナの波形が送信側と逆になる。2 段で元の向き
  (HIGH = H) に戻し、本文の図と 5-2 の図を同じ向きで見比べる
- 終端の中点を 1.65 V に固定しているので、**受信の対にはこの基板の電位 (1.65 V) が乗る**。相手 (ルータ) は
  トランスで浮いているので支障ない。中点でなく RX− を固定すると、RX+ が 1.65 ± 2.5 V で振れて 74HC14 の
  電源の外に出る (入力の保護ダイオードに流れる)。パルストランスで切る方法は 5-6

## 実体配線図

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/05-ethernet-10base-t/perfboard/03-rx-front-end.svg)

<details><summary>図の元 (perf フェンス)</summary>

```perf
# ユニバーサル基板の実体配線図 (tommie-fence の perf フェンス)
title: 図2 送受信のユニバーサル基板 (9×7 cm 横置き、部品面)
board:
  size: 9x7cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  MCU: pico2 c9
  J1: sip8 h24 r90 105404 blue
  R2: resistor l24 p24 47
  R1: resistor l23 p23 47
  R3a: resistor k21 o21 51
  R3b: resistor k19 o19 51
  R4: resistor p20 p16 1k
  R5: resistor r20 r16 1k
  U1: dip14 k14 74HC14
  C3: capacitor/ceramic e12 g12 100n
wires:
  # 送信 (5-2 と同じ): ピン 1 → R2 → GP17、ピン 2 → R1 → GP16
  - h24 -- l24 white
  - p24 -- u24 white
  - u24 -- u9 white
  - h23 -- l23 green
  - p23 -- v23 green
  - v23 -- v9 green
  # 受信の対: ピン 3 (RX+) → R3a → 中点 → R3b → ピン 6 (RX-)
  - h22 -- j22 yellow
  - j22 -- j21 yellow
  - j21 -- k21 yellow
  - h19 -- k19 blue
  - o21 -- o20 orange
  - o20 -- o19 orange
  # 中点 1.65 V: R4 (3.3 V から) と R5 (GND へ)
  - o20 -- p20 orange
  - p20 -- r20 orange
  # RX+ を J 列で下ろして U1 の 1A (k11) へ。10 行を回って下から入る (I 列はピンの名前の列なので縦に通さない)
  - j21 -- j10 yellow
  - j10 -- k10 yellow
  - k10 -- k11 yellow
  # 3.3 V: 36 番 (g9) から G 列を 15 行まで上げ、15 行で U1 の 14 番と 4A・5A・6A、R4 へ
  - g9 -- g12 red
  - g12 -- g15 red
  - g15 -- k15 red
  - k15 -- k14 red
  - k15 -- l15 red
  - l15 -- l14 red
  - l15 -- n15 red
  - n15 -- n14 red
  - n15 -- p15 red
  - p15 -- p14 red
  - p16 -- p15 red
  # GND: C3 の下を 38 番 (e9) へ。U1 の 7 番 (q11)・3A (o11) と R5 は 10 行で 23 番 (t9) へ
  - e12 -- e9 black
  - o11 -- o10 black
  - o10 -- q10 black
  - q10 -- q11 black
  - q10 -- r10 black
  - r10 -- t10 black
  - t10 -- t9 black
  - r16 -- r10 black
  # 1Y → 2A、2Y (RXD) → GP22 (n9)
  - l11 -- m11 white
  - n11 -- n9 orange
notes:
  - mark u24 orange
  - mark v23 blue
  - mark j22 yellow
  - mark k19 blue
  - mark n10 orange
  - mark t10 black
  - text l-1 black: 送信の橙の丸 (U24) はオシロの 1+、青の丸 (V23) は 1-
  - text l-2 black: 受信の黄の丸 (J22) はオシロの 1+ (RX+)、青の丸 (K19) は 1- (RX-)
  - text l-3 black: 橙の丸 (N10) はロジアナの DIO0 (RXD)、黒の丸 (T10) は GND
unused: [J1.P4, J1.P5, J1.P7, J1.P8, U1.6, U1.8, U1.10, U1.12]
```

</details>

- 基板は 5-2 と同じ **9×7 cm** (31 列 × 26 行、英字が列・数字は下から)。Pico 2 (C〜V 列の 2〜9 行)・RJ45・R1・R2 と送信の線は 5-2 と同じ
- **RJ45 (秋月 105404) のキットは、ユニバーサル基板の内側 (A〜H 列、16〜25 行) に収める。** ヘッダは H 列の 24〜17 行
  (上からピン 1〜8、図では P1〜P8)。ヘッダを縁から 7 列内側に立て、キットの基板を縁の側 (左) へ向けて挿すと、ジャックの口が縁の側を向く。
  その範囲には部品も線も置かない (実物ではジャックが載る)。受信回路は、キットの右 (I〜R 列) と下 (10〜15 行) に置く
- **受信の対** (黄と青): ピン 3 (`h22`) の黄の線を `j22`・`j21` を経て R3a の左 (`k21`) へ、ピン 6 (`h19`) の青の線を R3b の左 (`k19`) へ。
  R3a は 21 行、R3b は 19 行の K〜O 列。右の端 (`o21`・`o19`) を O 列の橙の線で結び、その途中の `o20` が**中点**
- **バイアス** (橙・赤・黒): 中点 (`o20`) から 20 行を右へ `p20`・`r20` へ渡す。R4 (P 列、20〜16 行) の下 (`p16`) は 3.3 V の 15 行へ、
  R5 (R 列、20〜16 行) の下 (`r16`) は R 列を 10 行まで下りて GND へ
- **RX+ → 74HC14**: `j21` から J 列を 10 行まで下ろし、10 行を右へ `k10` へ回って、下から U1 の 1 番 (1A、`k11`) へ入る。
  J 列の黄の線は、19 行の青の線と 15 行の赤の線を跨ぐ (被覆線)。I 列は J1 のピンの名前の列なので、縦の線は通さない
- **U1 (74HC14)**: K〜Q 列、11 行 (1〜7 番) と 14 行 (14〜8 番)。2 番 (1Y、`l11`) → 3 番 (2A、`m11`) を白い短い線でつなぎ、
  4 番 (2Y、`n11`) が RXD。`n11` から真下の `n9` (GP22、29 番) へ。橙の丸 (`n10`) がロジアナの DIO0
- **3.3 V** (赤): 36 番 (`g9`) から G 列を 15 行まで上げ、15 行を右へ。U1 の 14 番 (VCC、`k14`)、使わない入力 6A・5A・4A (`l14`・`n14`・`p14`)、
  R4 の下 (`p16`) を 15 行に集める。C3 (100 nF) は `e12`〜`g12` で、3.3 V の G 列と GND の E 列 (38 番へ下ろす) の間
- **GND** (黒): U1 の 7 番 (`q11`) と 3A (5 番、`o11`) を 10 行へ下ろし、10 行を右へ `t10` まで引いて 23 番 (`t9`) へ。R5 の下も `r10` でここに入る。
  黒の丸 (`t10`) がロジアナの GND。U1 の 6・8・10・12 番 (3Y・4Y・5Y・6Y) の出力は、どこにもつながない
- 黄の丸 (`j22`) がオシロの 1+ (RX+)、青の丸 (`k19`) が 1− (RX−)。送信の橙と青の丸 (`u24`・`v23`) は 5-2 と同じ
- 線の色: 赤は 3.3 V、黒は GND だけ。黄は RX+、青は RX−、橙は中点・RXD、白と緑は送信
- Pico 2 の使わないピンは `style: check: off` で ERC を外し、U1 の使わない出力 (6・8・10・12 番) とジャックの使わないピン (4・5・7・8 番) は
  `unused:` に書いた。つなぐ所は check のネットリストで確かめた (回路図と parity で一致)
- 5×7 cm でなく 7×9 cm なのは、キットの場所を除くと、受信回路の 74HC14・抵抗・電源の配線を置く場所が足りないため (5-2 の基板と同じ)

## 計器の設定

計器は Analog Discovery 3。対の差動は Scope (BNC アダプタ基板、差動入力)、74HC14 の出力は Logic (3.3 V、125 MS/s)。
Scope の ch2 で 74HC14 の出力も見て、差動波形との遅れを読む。

| 項目 | 設定 |
| --- | --- |
| Scope ch1 | 1+ を `j22` (RX+)、1− を `k19` (RX−)。GND はつながない。1 V/div |
| Scope ch2 | 2+ を `n10` (RXD)、2− を `t10` (GND)。1 V/div、0 V を下から 1 目盛 |
| Scope のトリガ | Normal、ch1 立ち上がり 0 V (差動がゼロを横切る所) |
| Scope の時間軸 | 50 ns/div (図4、2.5 周期)。リンクパルスは 5-1 の図4 と同じ 100 ns/div |
| Logic | DIO0 = RXD (`n10`)、GND = `t10`。125 MS/s。トリガ DIO0 立ち上がり |

### ロジアナで見る RXD

![ロジックアナライザの画面](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/05-ethernet-10base-t/logic/03-rx-front-end.svg)

<details><summary>図の元 (logic フェンス)</summary>

```logic
# ロジックアナライザの画面 (tommie-fence の logic フェンス)
title: 図3 RXD — リンクパルスは 100 ns の H、プリアンブルは 5 MHz
device: ad3
time: 100ns/div
sample: 125MHz
signals:
  RXD: dio0 edges 0s=0 100ns=1 200ns=0 500ns=0 550ns=1 650ns=0 750ns=1 850ns=0 950ns=1
cursors: [150ns, 250ns]
trigger: RXD rising at 100ns
```

</details>

図3 の左はリンクパルス (100〜200 ns の H)、右はプリアンブルの始まり (550 ns から 100 ns 周期)。実物では
両者は 16 ms 離れているので 1 画面には入らない。説明のために並べた (トリガを掛け直して 2 回撮る)。
X1・X2 はパルスの中と後で、ΔX (Δ はデルタ) = 100 ns が幅。

### オシロで見る差動と 74HC14 の出力

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/05-ethernet-10base-t/scope/03-rx-front-end.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 プリアンブル — ch1 の差動 ±2.5 V を ch2 の 0/3.3 V に戻す。遅れ 40 ns
time: 50ns/div
trigger: ch1 rising 0V
ch1: {wave: square 5MHz 2.5V, range: 1V/div, position: 0div}
ch2: {wave: square 5MHz 1.65V offset 1.65V phase -72deg, range: 1V/div, position: -3div}
cursors: [0, 40ns]
measure: [vpp, freq, phase]
```

</details>

ch2 の立ち上がりは ch1 のゼロ交差から 74HC14 2 段ぶん (40 ns = 200 ns の周期の 72°) 遅れる。
X1 (0 ns) が ch1 のゼロ交差、X2 (40 ns) が ch2 の立ち上がり。ch1 と ch2 は同じ 1 V/div で、ch2 は 0 V を下から 1 目盛に置いた。

## 見るべき値

| 何を | 値 | 根拠 |
| --- | --- | --- |
| 中点の電圧 (テスター。`o20`) | 1.65 V | R4・R5 の分圧 |
| RX+ の振れ (74HC14 の入力) | 1.65 ± 1.25 V = 0.4〜2.9 V。対の差動は Vpp 5 V (図4 の ch1) | 5-1 の振幅 2.5 V<sub>p</sub> を中点で 2 分 |
| RXD の H と L (図4 の ch2) | 3.3 V / 0 V、Vpp 3.3 V | 74HC14 の出力 |
| 遅れ (図4 の ΔX、Phase) | 40 ns (−72°) | 74HC14 2 段 × 20 ns (3.3 V の代表値) |
| リンクパルスの RXD (図3) | 幅 100 ns の H、16 ms ごと | 5-1 |
| リンク無しのとき | FLP バースト: 100 ns の H が 125 µs (マイクロ秒)/62.5 µs 間隔で 17〜33 発、16 ms ごと | 5-1 の図3 |
| プリアンブルの周波数 | 5 MHz | 5-1 |

RXD が全く動かないときは、対が逆 (ルータの Auto-MDIX) の可能性がある。5-1 と同じく、RJ45 のピン 1・2 側に
信号が来ていないかオシロで見る。逆なら、ケーブルをクロスにするか、J1 のピン 1・2 と 3・6 を入れ替えて組み直す。

## LTspice での確かめ

`sim/03-rx-front-end.cir` で、図1 の終端 (51 Ω × 2) とバイアスを LTspice で解いた。相手の信号は浮いた差動電圧源 (±2.5 V の 5 MHz の
方形波。規格は 100 Ω の負荷での値なので内部抵抗 0) とし、74HC14 は入力容量 5 pF だけを置いた (しきい値の判定は本文の数で行う)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 中点の直流 | 1.65 V | 1.650 V | 合う |
| RX+ の最大・最小 | 2.9 V / 0.4 V | 2.900 V / 0.400 V | 合う (V<sub>T+</sub> 1.9 V を 1.0 V 超え、V<sub>T−</sub> 1.2 V を 0.8 V 下回る) |

</details>

## 出典

- 自作。74HC14 の数値 (しきい値・伝搬遅延) は Nexperia のデータシートと [TI の 74HC14 データシート (SN74HC14, SCLS085)](https://www.ti.com/lit/ds/symlink/sn74hc14.pdf) の 2.0 V・4.5 V の代表値から
  3.3 V を内挿した (データシートに 3.3 V の値は無い。**実物で確かめる**)
- IEEE 802.3-2022 Clause 14 — 14.3.1.3.1 (受信の振幅とスケルチ)、14.4 (MDI のピン配置)
- 5-1・5-2 の本文
- 参考: [10BASE-T (Wikipedia)](https://ja.wikipedia.org/wiki/10BASE-T)、[Link pulse (Wikipedia)](https://en.wikipedia.org/wiki/Link_pulse)、[Schmitt trigger (Wikipedia)](https://en.wikipedia.org/wiki/Schmitt_trigger)
