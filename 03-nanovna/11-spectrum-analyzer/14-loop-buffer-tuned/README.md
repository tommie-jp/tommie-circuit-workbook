# おまけ: 11-14 のループを JFET で受ける・同調させる — (b) バッファと (c) 同調ループ

[11-14 微弱電波の電界強度を見積もる — アンテナ係数とケーブルの損失](../14-field-strength.md) のおまけ。題ではないので、目次と進み具合の表には出ない。

## (b) 非同調の 6 回巻きを JFET のソースフォロワで受ける

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/11-spectrum-analyzer/14-loop-buffer-tuned/circuit/README-1.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 (b) 非同調の 6 回巻きを JFET のソースフォロワで受ける
parts:
  VCC: vcc 7,1 5V
  L1: inductor 2,3 2,5 50u
  RG: resistor 4,3 4,5 1M
  J1: njfet 7,3
  RS: resistor 7,4 7,6 1k
  C1: capacitor 7,4 9,4 100n
  R1: resistor 9,4 11,4 51
  CB: capacitor 8,1 8,2 100n
  X1:
    type: device
    at: 13,4
    label: tinySA
    pins: [RF, GND]
  G1: ground 2,6
  G2: ground 4,6
  G3: ground 7,6
  G4: ground 12,6
  G5: ground 8,2
wires:
  - 2,3 -- 4,3
  - 4,3 -| J1.G
  - 7,1 -- J1.D
  - 7,1 -- 8,1
  - J1.S -- 7,4
  - 2,5 -- 2,6
  - 4,5 -- 4,6
  - 11,4 -| X1.RF
  - X1.GND -| 12,6
notes:
  - text 1,2: 6 回巻きのループ (非同調)
```

</details>

| 部品 | 値 | 役目 |
| --- | --- | --- |
| L1 | 6 回巻きのループ (約 50 µH、目安) | 磁界を受ける |
| RG | 1 MΩ | ゲートを 0 V に置く。ループを 50 Ω で押さえつけない |
| J1 | J310 (2SK208 などの N チャネル JFET でもよい) | ソースフォロワ。入力は高く、出力は低い |
| RS | 1 kΩ | セルフバイアス。ソースが数 V 上がり、ドレイン電流は数 mA |
| C1 | 100 nF (104) | 直流を切る |
| R1 | 51 Ω | tinySA の 50 Ω と直列。J1 から見た負荷を約 100 Ω にし、発振を抑える |
| CB | 100 nF (104) | +5 V のパスコン |

- ソースフォロワの利得は 1 より小さく、tinySA の 50 Ω をつなぐとさらに下がる (目安で −10 dB 前後)。
  **利得は計算せず測る。** NanoVNA の CH0 を 50 Ω の抵抗を通してゲートに入れ、出力を CH1 で受けて S21 を読む
  (AD3 なら Network で同じことができる)。測る周波数の S21 の dB を、読みから引く
- ループの開放電圧は −91.0 dBm 相当 (1 MHz、上限ちょうど)。1 回巻きより 15.6 dB (20 log 6) 高く、
  (a) の 2 回巻きの読み −102.3 dBm より約 11 dB 高い電圧を、利得を測ったバッファで取り出せる
- 巻数を 5〜8 回にするのは自己共振のためである。浮遊容量 20 pF の仮定で、6 回巻きの f<sub>SRF</sub> は約 5.0 MHz、
  10 回巻きでは約 3.0 MHz まで下がる。浮遊容量は巻き方で変わるので、作ったら NanoVNA で測る

**組む回路は (b) だけ**。中波帯 (3 MHz 以下) なのでブレッドボードに組める。ループの 2 本の線を、そのまま J1 のゲートと GND に付ける。

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/11-spectrum-analyzer/14-loop-buffer-tuned/breadboard/README.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 (b) の JFET バッファを組む (下の赤 = +5V、青 = GND)
board: half
parts:
  PS:
    type: device
    at: bottom
    label: 5 V (USB アダプタ)
    pins: [+, GND]
  LP:
    type: device
    at: bottom
    label: 6 回巻きのループ
    pins: [B, A]
  SA:
    type: device
    at: bottom
    label: tinySA
    pins: [RF, GND]
  J1: transistor f8 f9 f10 J310
  RS: resistor j9 -b9 1k
  RG: resistor j10 -b10 1M
  CB: capacitor +b17 -b18 100n
  C1: capacitor h9 h12 100n cap=right
  R1: resistor j12 j16 51
wires:
  - PS.+ -- +b1 red
  - PS.GND -- -b1 black
  - LP.A -- i10 orange
  - LP.B -- -b6 black
  - +b8 -- j8 red
  - SA.RF -- j16 orange
  - SA.GND -- -b21 black
```

</details>

- J1 は平らな面を手前にして、左から D・S・G の順に挿す (onsemi の J310 の並び。ゲートは端)。InterFET の品は S・D・G で D と S が逆 (入れ替えても働く)。買った品のデータシートで確かめてから挿す
- RS (1 kΩ) は S の列から GND のレールへ、RG (1 MΩ) は G の列から GND のレールへ、立てて挿す。C1 は S の列から R1 (51 Ω) へ、R1 の先を tinySA の RF に付ける
- 電源の 5 V は USB アダプタなどから取る。ドレイン電流は数 mA で、ブレッドボードの範囲 (1 穴 200 mA) に収まる
- (c) のポリバリコンつきのループは、アンテナそのものを受ける物でブレッドボードに載せる回路が無いので、実体配線図を付けない

## (c) 同調ループをポリバリコンで合わせ、リンクで取り出す

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/11-spectrum-analyzer/14-loop-buffer-tuned/circuit/README-2.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図3 (c) 同調ループをポリバリコンで合わせ、リンクで取り出す
parts:
  L1: inductor 3,2 3,4 175u
  C2: capacitor-var 5,2 5,4 30p-280p
  S1: switch 5,2 7,2
  C3: capacitor 7,2 7,4 220p
  L2: inductor 10,2 10,4 1.4u
  X1:
    type: device
    at: 13,2
    label: tinySA
    pins: [RF, GND]
  G1: ground 3,5
  G2: ground 10,5
  G3: ground 12,5
wires:
  - 3,2 -- 5,2
  - 3,4 -- 5,4
  - 5,4 -- 7,4
  - 3,4 -- 3,5
  - 10,2 -| X1.RF
  - 10,4 -- 10,5
  - X1.GND -| 12,5
notes:
  - text 1,1: 11 回巻きのループ
  - text 6,1: S1 を入れると 220 pF が足される (低い側)
  - text 9,6: 1 回巻きのリンク (L1 に重ねて巻く)
```

</details>

図3 を組んだ姿を図4 に示す。L1 は 32 cm 角の十字の枠に 11 回巻き、リンク L2 はその内側に 1 回巻く。
同調の箱 (C2・S1・C3) は L1 の両端に、SMA と同軸は L2 の両端につなぐ。

![図4 中波帯の同調ループの作り方](14-loop-antenna.svg)

同調に要る容量は C = 1 / (ω² L)。L を上の目安で置いた計算値:

| ループ | L (目安) | 531 kHz | 1602 kHz |
| --- | --- | --- | --- |
| 10 回巻き | 140 µH | 642 pF | 70.5 pF |
| 11 回巻き (図3) | 175 µH | 513 pF | 56.4 pF |
| 15 回巻き | 324 µH | 277 pF | 30.5 pF |

- AM ラジオ用の単連のポリバリコン (最大 約 260〜280 pF、目安) では、10 回巻きは約 800 kHz より下に届かない。
  15 回巻きなら低い側には届くが、浮遊容量 (20 pF なら) が足されて上端が約 1.25 MHz までになる
  (11-15 の「巻数ごとの自己共振の目安」)。**図3 は 11 回巻き (約 175 µH、目安) にし、220 pF (E12) を S1 で
  切り替えて帯域を 2 つに分ける。** 浮遊容量 20 pF を足した計算値で、S1 を切ると約 0.70〜1.70 MHz、
  入れると約 0.53〜0.73 MHz に合い、2 つの範囲が重なる。10 回巻きに 330 pF だと 0.69〜0.78 MHz に
  合わせられない隙間が残る
- 同調すると、ループの両端の電圧は開放電圧の約 Q 倍になる。Q = 50 なら +34 dB (目安)。
  帯域は f / Q で、1 MHz なら 20 kHz。離れた周波数の放送局は弱まる
- 取り出しは 1 回巻きのリンク (L2) で、11:1 の巻数比で電圧を下げて 50 Ω に合わせる。
  ここでの損失と、50 Ω が Q を下げる分は計算では決めにくい。(b) のバッファを L1 に直接つないでもよい
- **校正が要る。** 2 つのやり方がある
  1. NanoVNA でリンクの S11 を見て、−3 dB の帯域から Q を出す (Q = f / 帯域)。
     ただし結合の損失は分からないので、これだけでは粗い
  2. **大きさの分かる磁界を作って当てる。** 小さな送信ループ (1 辺 10 cm、A = 0.01 m²、1 回巻き) に
     AD3 の Wavegen から 51 Ω を通して電流 I を流す。I は 51 Ω の両端の電圧をオシロで読んで出す。
     ループの軸の上、距離 r (ループの大きさより十分遠く、λ / 2π より十分近い) の磁界は
     H = N I A / (2π r³)。I = 10 mA のときの計算値:

| 距離 r | H (計算値) | E = Z0 · H (計算値) |
| --- | --- | --- |
| 0.5 m | 1.27 × 10⁻⁴ A/m | 48 mV/m (93.6 dBµV/m) |
| 1 m | 1.59 × 10⁻⁵ A/m | 6.0 mV/m (75.6 dBµV/m) |

- 受けのループを送信ループと同じ軸に、面を向かい合わせて置く。読み P と、この表の E の差が、
  その周波数・その合わせ方での AF になる。r³ で効くので、距離が 10 % ずれると 2.5 dB 変わる。巻尺で 30 cm〜1 m の間で測る
- 合わせ直すたびに AF は変わる。校正した周波数とポリバリコンの位置を記録しておく

## LTspice での確かめ

算術で確かめた。

- 同調の容量 C = 1 / (ω² L): 175 µH で 531 kHz は 513 pF、1602 kHz は 56.4 pF (上の表と合う)。
- 校正用の送信ループ: H = N I A / (2π r³) = 10 mA × 0.01 m² ÷ (2π × 0.5³) = 1.27 × 10⁻⁴ A/m、E = 377 × H = 48 mV/m (上の表と合う)。
