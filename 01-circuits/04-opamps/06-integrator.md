---
book: circuits
chapter: 4
id: 4-6
title: 積分器
tier: 100
board: BB
source: 自作
---

# 4-6 積分器

4-3 の反転増幅の帰還抵抗をコンデンサに変えると、入力を時間で積分した波形
(入力の電圧を時間について足し込んだ値。グラフの面積に当たる) が出力に出る。
入力が一定の間は、出力が一定の傾きで動き続ける。方形波を入れると、直線的に上下する
**三角波**が出てくるのが分かりやすい。この題ではそれをオシロで確かめる。
理想の積分器は直流でも増幅し続けてしまうので、実用回路では漏れ抵抗を 1 本足して暴走を防ぐ。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/04-opamps/circuit/06-integrator.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 積分器
parts:
  VP: vsource vp mid 5
  VN: vsource mid vm 5
  G1: ground 2,3
  V1: square 3,3 3,5 1
  G2: ground 3,5
  Rin: resistor 3,3 6,3 10k
  Cf: capacitor 6,2 9,2 100n
  Rbleed: resistor 6,1 9,1 1M
  Rbias: resistor 7,5 7,6 10k
  GBias: ground 7,6
  U1: opamp 8,4 +down
  OUT: port 10,4
points:
  vp: 1,1
  vm: 1,5
  mid: 1,3
wires:
  - mid -- 2,3
  - 6,3 |- U1.-
  - 7,5 |- U1.+
  - 6,1 -- 6,2 -- 6,3
  - 9,1 -- 9,2 -- 9,4
  - U1.out -- 9,4 -- 10,4
style:
  grid: on
spice:
  U1: vp=5 vn=-5
```

</details>

- 左の VP・VN は OP アンプの ±5 V 電源。AD3 の Supplies の V+・V− で作る (4-1 と同じ)
- V1 は 1 kHz **方形波**、振幅 ±1 V。**Cf (帰還のコンデンサ) が Rin と組んで
  積分**する。− 入力は仮想接地 (4-3) なので、Rin を流れる電流 Vin/Rin がそのまま Cf を充電し、
  Vout = −(1/RinCf) ∫Vin dt になる。方形波の積分は直線 (三角波) になる
- **Rbleed (1 MΩ (メガオーム)) は Cf と並列の漏れ抵抗。** 理想の積分器は直流成分まで
  積分し続けて出力が電源電圧まで張り付いてしまう (OP アンプの入力バイアス電流や
  オフセット電圧 (入力が 0 でも出力に出る、わずかな直流のずれ) のように、わずかな直流も時間をかけて積分されると無視できなくなる)。
  Rbleed を入れると、直流に対しては利得が Rbleed/Rin (=100 倍) の
  反転増幅に留まり、暴走が止まる。1 kHz の交流に対しては Rbleed
  (1 MΩ) が Cf (1 kHz で 1.6 kΩ) よりずっと大きいので積分動作を邪魔しない
- **Rbias (10 kΩ) は + 入力のバイアス電流補償。** ほぼ Rin (10 kΩ) と同じ値に
  すると、LM358 の入力バイアス電流が + と − の両方の入力で同じだけ電圧降下を
  作り、オフセット誤差が打ち消し合う

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/04-opamps/breadboard/06-integrator.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む
# 上のレールは +5V (赤) と GND (青)。下の青レールは −5V (V−)。下の赤レールは使わない
board: half
parts:
  AD3:
    type: device
    at: top
    label: AD3 (Supplies ±5V・W1)
    pins: [V+, GND, V-, W1]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [2+, 2-, 1-, 1+]
  U1: dip8 @ e10 LM358
  Cf: capacitor g11 g7 100n cap=above:-1,0
  Rbleed: resistor i11 i7 1M cap=below:-1.5,0
  Rin: resistor h11 h18 10k cap=below:2.2,0
  Rbias: resistor g12 g14 10k cap=above:3,0
wires:
  - AD3.V+ -- +t1 red
  - AD3.GND -- -t2 black
  - AD3.V- -- -b3 blue
  - AD3.W1 -- g18 yellow
  - SC.1+ -- j18 orange
  - SC.2+ -- j10 green
  - SC.1- -- j14 black
  - SC.2- -- i14 black
  - h7 -- h10 green
  - +t10 -- a10 red
  - j13 -- -b13 blue
  - f14 -- -t14 black
notes:
  - text below: 上の赤レール = +5V、上の青レール = GND、下の青レール = −5V (V−)
```

</details>

- 図2 の AD3 は、Supplies (V+・V−) が図1 の VP・VN、W1 が V1 (方形波) に当たる。電源のレールの分け方は 4-2 と同じ
  (下の青レールは −5 V で、GND ではない)。OP アンプ 1 個と抵抗の電流は数 mA で、USB 給電の Supplies の目安 (2 レールで 1 W、5 V で 200 mA) に収まる
- W1 (黄) は 18 列へ。Rin (10 kΩ) が 18 列から IN− (PIN 2、11 列) へ渡す (`h18`〜`h11`)
- 帰還の 2 本は IN− (11 列) から左の 7 列へ挿す。Cf (100 nF) は `g11`〜`g7`、Rbleed (1 MΩ) は `i11`〜`i7` (並列)。
  7 列は緑の短い線 `h7 → h10` で出力 (PIN 1、10 列) へつなぐ
- Rbias (10 kΩ) は IN+ (PIN 3、12 列) から 14 列へ。14 列は黒の線 `f14 → -t14` で GND へ落とす
- Scope はブレッドボードの下に別の箱で描いた。1+ (橙) は入力の 18 列 (`j18`)、2+ (緑) は出力の 10 列 (`j10`)。1− と 2− (黒) は GND の 14 列 (`j14`・`i14`) へ。
  箱のピンは、下ろす先の列の順 (2+・2−・1−・1+) に並べ、線が交差しないようにした
- PIN 8 (10 列) は `+t10 → a10` で +5 V へ、PIN 4 (13 列) は `j13 → -b13` で −5 V へ

## 計器の設定

オシロには Analog Discovery 3 (AD3) の Scope を使う。1 kHz の方形波と三角波の形・傾きを見る題で、10 MHz よりずっと低いから。
W1 は 1 kHz・振幅 1 V の方形波 (オフセット 0 V)、Scope は CH1 を入力、CH2 を出力にして、トリガは CH1 の立ち上がり 0 V にする。

| 設定 | 値 |
| --- | --- |
| Wavegen W1 | Square、1 kHz、振幅 1 V、オフセット 0 V、デューティ 50 % |
| Scope CH1 (入力、18 列) | DC、500 mV/div |
| Scope CH2 (出力、10 列) | DC、200 mV/div |
| Time | 200 µs/div (マイクロ秒、1 kHz が 2 周期) |
| Trigger | CH1、立ち上がり、0 V |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/04-opamps/scope/06-integrator.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 入力の方形波 (CH1) と出力の三角波 (CH2)
time: 200us/div
trigger: ch1 rising 0V
ch1: {wave: square 1kHz 1V, range: 500mV/div}
ch2: {wave: "ch1 | integrate 1ms | invert", range: 200mV/div}
cursors: [50us, 450us]
measure: [vpp, freq]
```

</details>

図3 は CH1 が 500 mV/div、CH2 が 200 mV/div。CH1 は 2 Vpp (4 目盛) の方形波、CH2 は 0.5 Vpp (2.5 目盛) の三角波。
方形波が High の半周期 (0〜500 µs) の間、出力は直線で下がり、Low の間は上がる。カーソルを 50 µs と 450 µs に置くと、CH1 は 1 V のまま、CH2 は +0.2 V から −0.2 V へ変わる。ΔV (Δ はデルタ) = −0.4 V を 400 µs で割ると傾き −1 V/ms で、下の表の値と合う。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | オペアンプ (2 回路入りの片方) | LM358 |
| Rin | 抵抗 (入力) | 10 kΩ |
| Cf | セラミックコンデンサ (積分・帰還) | 100 nF |
| Rbleed | 抵抗 (直流の漏れ、暴走防止) | 1 MΩ |
| Rbias | 抵抗 (+入力のバイアス電流補償) | 10 kΩ |
| — | 信号源 | 1 kHz、方形波、振幅 ±1 V |
| — | 電源 | ±5 V (AD3 の Supplies。V+ = +5 V、V− = −5 V) |
| — | 計器 | AD3 の W1 (信号源)・Scope 1+/2+ (入力と出力) |

## 見るべき値

信号発生器は AD3 の W1 (1 kHz・±1 V の方形波)。オシロの CH1 を入力 (18 列)、CH2 を出力 (10 列) に当て、
同じ時間軸で重ねる (図3)。表の値は計算値。傾き = Vin / (Rin×Cf)。RinCf = 10 kΩ × 100 nF = 1 ms。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 出力の傾き (Vin=+1 V の半周期) | 約 −1 V/ms | −Vin / (RinCf)。方形波が High の間は出力が直線的に下がる |
| 半周期 (1 kHz の半分、0.5 ms) での電圧変化 | 約 0.5 V | 傾き × 半周期の時間 |
| 出力波形 | 三角波、振幅 約 ±0.25 V (0.5 Vpp) | 方形波の積分は三角波になる (符号は反転) |
| Rbleed を外した場合 | 出力がどちらかの電源電圧近くまで張り付く | 直流の漏れが積分され続けて飽和する (積分器の弱点) |

方形波の周波数を上げると三角波の振幅は小さくなる (傾きは同じでも半周期が
短くなるため)。逆に下げると振幅が大きくなり、電源電圧で頭が潰れやすくなる。
積分として働くのは、Rbleed と Cf で決まる 1/(2π (π はパイ) × 1 MΩ × 100 nF) ≈ 1.6 Hz より十分高い周波数だけ。
Rbleed を小さくして低域の利得を抑えるほど、この下限が上がる。暴走の止めやすさと、積分できる周波数の
広さは引き換えになる。

## LTspice での確かめ

`sim/06-integrator.cir` で図1 を過渡解析で走らせた (1 kHz の ±1 V 方形波、20〜30 ms を読む)。
オペアンプは 1 極の簡易モデル (GBW 1 MHz、SR 0.3 V/µs。LM358 相当の**仮定**。入力バイアス電流・オフセットは入れていない。実測ではない)。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 出力の傾き (V<sub>in</sub> = +1 V の半周期) | 約 −1 V/ms | −0.999 V/ms | 合う |
| 出力の振幅 | 約 0.5 Vpp | 0.503 Vpp | 合う |
| 出力の中心 | 0 V のまわり | 20 ms 以降 −0.24 V から 0 へ戻る途中 (時定数 R<sub>bleed</sub>C<sub>f</sub> = 0.1 秒) | 起動直後の直流のずれ。Rbleed のおかげで 0.1 秒の時定数で消える |

</details>

## 出典

自作。
参考: [積分回路 (Wikipedia)](https://ja.wikipedia.org/wiki/積分回路)、[Op amp integrator (Wikipedia)](https://en.wikipedia.org/wiki/Op_amp_integrator)、[TI LM358 のデータシート](https://www.ti.com/lit/ds/symlink/lm358.pdf)
