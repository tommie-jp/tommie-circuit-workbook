---
book: circuits
chapter: 6
id: 6-3
title: 自作トランス — 巻数比を測る
tier: 100
board: BB
source: 自作
era: 古
---

# 6-3 自作トランス — 巻数比を測る

6-1 は出来合いのトランスを使ったが、トランスの正体は、同じ鉄心 (または磁性体) に
巻いた 2 つのコイルでしかない。フェライトのトロイダルコア (ドーナツ形の磁芯。ジャンクの
スイッチング電源から外したものや、ノイズ対策用に売っている物) にエナメル線を
自分で巻いて、巻いた巻数どおりに電圧比が付いてくることを自分の手で確かめる。
5-5 の Joule thief で巻いたトランスも、同じ作り方だ。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/06-transformers/circuit/03-diy-transformer.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 自作トランスで巻数比を確かめる
parts:
  V1: sine 2,1.25 2,2.75 2
  T1: transformer 4,2 15t-45t
  G1: ground 2,2.75
  VM1: voltmeter 6,1.25 6,2.75
wires:
  - 2,1.25 -| T1.A1
  - 2,2.75 -| T1.A2
  - T1.B1 -| 6,1.25
  - T1.B2 -| 6,2.75
style:
  grid: on
  pitch: 1.2
```

</details>

- 1 次 (A1-A2) に 15 回、2 次 (B1-B2) に 45 回巻く。フェライトコアは
  鉄心と違って高い周波数でよく働くので、商用電源の周波数ではなく、ファンクションジェネレータ
  (Analog Discovery の Wavegen など) の 5 kHz・振幅 2 V の正弦波を 1 次に入れる。
  振幅は、低圧 AC の範囲内で、コアを飽和させない小さな値にした
- 2 次は VM1 (交流電圧計) で電圧を測るだけで、負荷はつながない。開放のまま測るのは、
  負荷電流が流れると巻線抵抗の分だけ電圧比がずれ、巻数比そのものが見えにくくなるため
- 期待する電圧比は 45 / 15 = 3 倍。1 次 2 V (振幅) に対して、2 次は理想では 6 V (振幅) になる。
  ただし手巻きのコイルは、巻きが緩んだり、コアに巻き切れていない部分ができたりする。
  すると 1 次が作る磁束の一部が 2 次を貫かずに漏れる (漏れ磁束)。
  磁束のうち両方の巻線を貫く割合の目安を結合係数 k といい、漏れがあると k < 1 になる。
  測った比が 3 倍より少し小さく出たら、自作ゆえの漏れ磁束のせいだと考えてよい
- 15 回巻きの 1 次はインダクタンスが小さく、5 kHz ではリアクタンス (交流に対する抵抗のような働き) が
  数 Ω (オーム)〜数十 Ω にしかならないことがある (コアによる目安)。信号源が電流を出し切れずに振幅が下がるので、
  1 次の電圧も信号源の設定値ではなく A1-A2 で測り、比は測った 2 つの値で出す。下がりすぎるなら周波数を上げる

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/06-transformers/breadboard/03-diy-transformer.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 自作トランスの 1 次を W1 で駆動し、1 次と 2 次を Scope で見る
board: half
parts:
  AD:
    type: device
    at: top
    label: AD3 (Wavegen W1 と GND)
    pins: [W1, GND]
  SC:
    type: device
    at: bottom
    label: AD3 Scope
    pins: [1+, 1-, 2+, 2-]
  T1: transformer a5(A1) a8(A2) a13(B1) a16(B2)
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- b8 black
  - SC.1+ -- d5 blue
  - SC.1- -- d8 black
  - SC.2+ -- d13 green
  - SC.2- -- d16 black
notes:
  - text below: 1 次は 5・8 列、2 次は 13・16 列。間に配線は無い
```

</details>

- T1 の 4 本のピンは、手巻きの線の端 (エナメルの被覆を削って、ブレッドボードに挿せる線にした端) そのもの。1 次の A1・A2 を 5・8 列、2 次の B1・B2 を 13・16 列に挿す (6-1 と同じ)
- 駆動は AD3 の Wavegen W1 (5 kHz・振幅 2 V の正弦波)。W1 (黄) は 1 次の A1 の列 (5 列)、AD3 の GND (黒) は 1 次の A2 の列 (8 列) につなぐ。AD3 の Wavegen は 30 mA まで出せ、出力は約 0 Ω。
  15 回巻きは 5 kHz でリアクタンスが小さいので、1 次の電流が W1 の 30 mA を超えるときは、周波数を上げるか振幅を下げる (本文の注意のとおり)。ブレッドボードを通る電流は 30 mA 以下で、200 mA の範囲に収まる
- Scope の 1+ (青) と 1− (黒) は 1 次の A1・A2 の列 (`d5`・`d8`)、2+ (緑) と 2− (黒) は 2 次の B1・B2 の列 (`d13`・`d16`)。
  GND は 1 次側の 1 か所だけにして、2 次側はつながない (6-1 と同じ)。電源の Supplies は使わない

## 計器の設定

オシロには Analog Discovery 3 (AD3) の Scope を使う。5 kHz の正弦波の振幅を 1 次と 2 次で比べる題で、10 MHz よりずっと低いから。
W1 は 5 kHz・振幅 2 V の正弦波 (オフセット 0 V)。Scope は CH1 を 1 次、CH2 を 2 次にして、トリガは CH1 の立ち上がり 0 V にする。

| 設定 | 値 |
| --- | --- |
| Wavegen W1 | Sine、5 kHz、振幅 2 V、オフセット 0 V |
| Scope CH1 (1 次、5・8 列) | DC (または AC)、1 V/div |
| Scope CH2 (2 次、13・16 列) | DC (または AC)、2 V/div |
| Time | 50 µs/div (マイクロ秒、5 kHz が 2.5 周期) |
| Trigger | CH1、立ち上がり、0 V |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/06-transformers/scope/03-diy-transformer.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 1 次 (CH1) 2 V と 2 次 (CH2) 6 V — 理想の巻数比 3 倍
time: 50us/div
trigger: ch1 rising 0V
ch1: {wave: sine 5kHz 2V, range: 1V/div}
ch2: {wave: sine 5kHz 6V, range: 2V/div}
cursors: [50us, 150us]
measure: [vpp, freq]
```

</details>

図3 は結合係数 k = 1 の**理想**の波形で、CH1 が 4 Vpp (4 目盛)、CH2 が 12 Vpp (6 目盛)。同じ向きに動き、2 次の高さが 1 次の 3 倍になる。
カーソルを山 (X1、50 µs) と谷 (X2、150 µs) に置くと、1 次が ±2 V、2 次が ±6 V と読める。自作では 2 次が 5.0〜5.8 V ほどに小さく出る (下の「見るべき値」の目安)。

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| T1 | 自作トランス (フェライトトロイダルコアに手巻き) | 1 次 15 回・2 次 45 回 (巻数比 1:3) |
| — | 信号源 | AD3 の Wavegen W1 (5 kHz、振幅 2 V の正弦波) |
| — | 計器 | AD3 の Scope 1+/1− (1 次)・2+/2− (2 次) |
| VM1 | 交流電圧計 (Analog Discovery のオシロ。5 kHz を正しく測れるテスターなら AC レンジでも可) | — |

## 見るべき値

理想 (結合係数 k = 1) の場合の計算値と、自作コイルで実際に出やすい目安を並べる。

測り方: Analog Discovery のオシロで、CH1 を 1 次 (A1-A2)、CH2 を 2 次 (B1-B2) に当て、両方の振幅を読む。
多くのテスターの AC レンジは数百 Hz までしか正しく測れないので、5 kHz ではオシロを使うほうが確かだ。
テスターで測るなら、表示は実効値 (振幅の 1/√2) になる。

| 測る所 | 理想値 (計算値) | 自作で出やすい目安 | 分かること |
| --- | --- | --- | --- |
| 1 次 (A1-A2) の振幅 | 2.0 V (信号源の設定) | 2.0 V 以下 | 1 次のリアクタンスが小さいと、信号源の設定より下がる。比はこの測った値で出す |
| 2 次 (B1-B2) の振幅 | 6.0 V (= 2 V × 45/15) | 5.0〜5.8 V ほど (k ≈ 0.85〜0.95 が目安) | 巻数比どおりに出ない分が漏れ磁束 |
| 電圧比 (2 次 / 1 次) | 3.00 | 2.5〜2.9 ほど | 巻数比 (3.00) に近いほど結合がよい |
| 巻きをコアにきつく密着させ直したとき | — | 比が 3.00 に近づく | 結合係数が上がった証拠 |

同じコアに 1 次だけを巻いて 2 次を巻かない (コイル 1 つだけ) にすると、
2 次側の電圧計は 0 V のままになる。磁束が貫く相手の巻線が無ければ、電圧は生まれない。
これも、自作だからこそ簡単に試せる確認だ。

## LTspice での確かめ

LTspice (1 次 78.75 µH・2 次 709 µH は A<sub>L</sub> = 350 nH/回² から。巻線抵抗は 1 次 0.1 Ω・2 次 0.5 Ω の仮定。実測ではない) では、
2 次を開放したときの電圧比は 3 × k になり、k = 0.85・0.9・0.95・1 で 2.55・2.70・2.85・3.00。表の「2.5〜2.9」と合う。
1 次のリアクタンスは 5 kHz で 2.5 Ω しかないので、信号源の出力抵抗が 1 Ω あると 1 次は 2 V でなく約 1.83 V に下がり、2 次は 4.7〜5.2 V (k = 0.85〜0.95)。
出力抵抗が 0.1 Ω なら 1 次は約 2.0 V で、2 次は 5.1〜5.7 V と表の値になる。比は測った 1 次の値で出す、という上の手順が要る理由だ
(デッキは `sim/03-diy-transformer.cir`)。

## 出典

自作。
参考: [変圧器 (Wikipedia)](https://ja.wikipedia.org/wiki/変圧器)、[Lessons In Electric Circuits Vol. II 第 9 章 (変圧器)](https://www.ibiblio.org/kuphaldt/electricCircuits/AC/AC_9.html)
