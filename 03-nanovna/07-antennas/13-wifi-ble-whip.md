---
book: nanovna
chapter: 7
id: 7-13
title: 2.4 GHz Wi-Fi / BLE ホイップ
tier: 200
source: 自作
board: —
device: V2
---

# 7-13 2.4 GHz Wi-Fi / BLE ホイップ

ESP32 などの無線モジュールに付ける、SMA の 2.4 GHz 用の小さなアンテナを測る。
形は 2 通りある。**まっすぐな棒** (中は 1/4 波長の線、約 3 cm) と、**ばね (ヘリカル) の短いアンテナ**
(線を巻いて 1〜2 cm に縮めたもの) である。どちらも共振は 2.44 GHz 付近に作ってあるが、
**帯域の広さが違う**。2.4 GHz 帯の端から端まで使う Wi-Fi・BLE (Bluetooth Low Energy) で、
その差が効くかを SWR で確かめる。

7-12 (920 MHz) と測り方は同じで、周波数が 2.6 倍になる。
NanoVNA-H4 は 1.5 GHz までなので届かない。この題は V2 (3 GHz まで) か LiteVNA64 で測る。

## 使う帯域

| 方式 | 帯域 | 端の周波数 |
| --- | --- | --- |
| Wi-Fi (2.4 GHz 帯) | 2400〜2483.5 MHz (日本の 1〜13 チャネルの中心は 2412〜2472 MHz) | 2412 MHz・2472 MHz |
| BLE | 2402〜2480 MHz (2 MHz おきに 40 チャネル) | 2402 MHz・2480 MHz |

BLE の**アドバタイズ (相手探し) のチャネル**は 2402・2426・2480 MHz の 3 つで、帯域の両端と
真ん中に置いてある。アンテナが帯域の片側に寄っていると、端のチャネルで届きにくくなる。
そこで、この題のマーカーは 2402・2440・2480 MHz に置く。

## この実験で確かめる式

| 式 | 意味 |
| --- | --- |
| **l ≈ 71.5 / f[MHz] [m]** | 1/4 波長のホイップの長さの目安 (7-3 と同じ)。2440 MHz で 2.9 cm |
| **Q = ω<sub>0</sub>L (ω はオメガ) / R** | 直列 RLC の Q。Q が高いほど帯域が狭い |
| **帯域の割合 = 83.5 / 2441.75 = 3.4 %** | 2.4 GHz 帯の幅を中心の周波数で割った値。SWR 2 以下の幅がこれより広ければ、帯域の全部で使える |

アンテナを小さくすると、放射する抵抗分が減り、Q が上がる (帯域が狭くなる)。
ばねのアンテナが短くできるのは、この帯域の狭さと引き換えである。

## 回路図

ホイップを給電点の等価回路 (直列 R-L-C) で表す。基板は使わず、V2 の CH0 に直にねじ込む。
2 つのアンテナで、R1・L1・C1 の値が違う。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/07-antennas/circuit/13-wifi-ble-whip.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 2.4 GHz ホイップの給電点 (直列 RLC の等価回路)
parts:
  J1: sma 2,2 mirror CH0
  R1: resistor 4,2 6,2 l=$R_1$
  L1: inductor 6,2 8,2 l=$L_1$
  C1: capacitor 8,2 10,2 l=$C_1$
  G1: ground 2,3
  G2: ground 10,3
wires:
  - J1.1 -- 4,2
  - 10,2 -- 10,3
  - J1.2 -- 2,3
```

</details>

| アンテナ | R1 | L1 | C1 | 共振 f<sub>0</sub> | Q |
| --- | --- | --- | --- | --- | --- |
| 1/4 波長の棒 | 36 Ω (オーム) | 14 nH | 0.304 pF | 2439.6 MHz | 6.0 |
| ばねの短いアンテナ | 30 Ω | 47 nH | 0.0905 pF | 2440.3 MHz | 24 |

どちらも**等価回路**の値 (目安)。棒の R = 36 Ω は 7-3・7-12 と同じく、1/4 波長のモノポールの
給電点の抵抗の目安。ばねの R と Q は、短いアンテナの例として選んだ値。実物の値は測って決める。

## 掃引の設定

計器は VNA。この題の図は NanoVNA V2 (歴史的な機種) で書いてあり、標準の LiteVNA64 でも同じ手順で測れる。AD3 とオシロは使わない (S パラメータを見る題)。

この題は実体配線図を付けない — アンテナ本体を CH0 に直にねじ込んで測る題で、基板に載せる回路が無い。

| 項目 | 値 |
| --- | --- |
| 範囲 | 2.0 GHz〜3.0 GHz (帯域の外の両側の斜面まで入れる) |
| 点数 | 201 (5 MHz おき) |
| 校正 | SOLT (この範囲・点数で。CH0 の端子で。アダプタを挟むなら、その先で校正する) |
| 表示 | S11 の SWR、Smith チャート |

- **アンテナの向き**: 棒は上に向け、机・手・金属から 30 cm 以上離す (7-11・9-5)。
  2.4 GHz の 1/4 波長は 3 cm しかないので、近くの物の影響は 430 MHz よりずっと大きい
- **周りの電波**: 2.4 GHz 帯は Wi-Fi のルータ・スマートフォン・電子レンジが使っている。
  アンテナはそれを拾い、S11 の線にぎざぎざが乗る (9-12)。平均を取るか、近くの Wi-Fi を止めて測る

**電波が出る**: アンテナをつないで掃引すると、VNA の出力がそのまま電波になる。
免許の要らない微弱無線局の上限は、3 m の距離で 35 µV/m (マイクロボルト毎メートル、322 MHz〜10 GHz) (電波法施行規則 第 6 条)。
**掃引は測る間だけにし、つないだまま掃引を続けない** (7-12 と同じ)。

1/4 波長の棒の**見えるはずの画面**。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/07-antennas/vna/13-wifi-ble-whip-1.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: v2
sweep: 2G-3G 201
title: 図2 1/4 波長の棒 — 帯域の全部で SWR 1.45 以下
dut:
  - series R 36
  - series L 14n
  - series C 0.304p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz 帯
```

</details>

ばねの短いアンテナの**見えるはずの画面** (設定は図2 と同じ)。

![NanoVNA の画面](https://tommie-jp.github.io/tommie-circuit-workbook/03-nanovna/07-antennas/vna/13-wifi-ble-whip-2.svg)

<details><summary>図の元 (vna フェンス)</summary>

```vna
# NanoVNA の画面 (tommie-fence の vna フェンス)
device: v2
sweep: 2G-3G 201
title: 図3 ばねの短いアンテナ — 帯域の両端で SWR 2.15・2.17
dut:
  - series R 30
  - series L 47n
  - series C 0.0905p
  - short
traces:
  - S11 swr
  - S11 smith
markers:
  - 2402M
  - 2440M
  - 2480M
notes:
  - band 2400M 2483.5M: 2.4 GHz 帯
```

</details>

- 図2 は谷が浅く広い。帯域 (2400〜2483.5 MHz) の中で SWR はほぼ平らで、Smith チャートの点は
  中心の左寄りに短い弧で固まる
- 図3 は谷が細い。帯域の両端で SWR 2 を超え、Smith チャートの弧は図2 より長い (同じ周波数の幅で
  リアクタンスが 4 倍速く動く)
- SWR の枠は 2 枚で同じ目盛。谷の深さ (共振での SWR) は R1 で、谷の幅は Q で決まる

## 見るべき値

計算値 (等価回路。R・L・C は目安)。

| アンテナ | 2402 MHz | 2440 MHz | 2480 MHz | SWR 2 以下の幅 |
| --- | --- | --- | --- | --- |
| 1/4 波長の棒 | 36 − j6.7 Ω、SWR 1.44 | 36 + j0.1 Ω、SWR 1.39 | 36 + j7.0 Ω、SWR 1.44 | 2293〜2595 MHz (302 MHz、12 %) |
| ばねの短いアンテナ | 30 − j22.8 Ω、SWR 2.15 | 30 − j0.2 Ω、SWR 1.67 | 30 + j23.2 Ω、SWR 2.17 | 2409〜2472 MHz (63 MHz、2.6 %) |

- **棒は帯域の 3.5 倍の幅で SWR 2 以下**。少し長さがずれても (切りすぎ・ケースの影響で共振が
  50 MHz 動いても)、帯域の全部で使える
- **ばねは SWR 2 以下の幅 (2.6 %) が帯域 (3.4 %) より狭い**。2402 MHz と 2480 MHz の
  アドバタイズのチャネルが SWR 2 の外に出る。SWR 2.15 で反射して失うのは 13 % (0.6 dB) で、
  通信が止まるほどではないが、共振が 30 MHz ずれると片側の端が SWR 3 を超える (目安)。
  ばねのアンテナを選ぶなら、**測って谷が帯域の真ん中にある物**を選ぶ
- 刻印の無いアンテナが 2.4 GHz 用か、5 GHz と兼用か、900 MHz 帯用 (7-12) かは、この掃引で
  谷の位置を見れば分かる。5 GHz の谷は V2 (3 GHz まで、Plus4 で 4.4 GHz まで) では見えない

## LTspice での確かめ

`sim/13-wifi-ble-whip.cir` で、図の `dut:` のモデルを LTspice の AC 解析にかけた (50 Ω の電源。
1 端子なので最後を短絡。コイルの直列抵抗は 1 µΩ に固定)。CH0 の電圧から |Γ (ガンマ)| = |2·V − 1| を `.meas` で読み、
SWR = (1 + |Γ|)/(1 − |Γ|) にした。理想のモデルどうしの比べで、実測ではない。

<details><summary>結果の表</summary>

| 図 | 周波数 | 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- | --- | --- |
| 図2 | 2402 MHz | SWR / \|X\| | 1.44 / 6.7 Ω | 1.438 / 6.67 Ω | 合う |
| 図2 | 2440 MHz | SWR | 1.39 | 1.389 | 合う |
| 図2 | 2480 MHz | SWR / \|X\| | 1.44 / 7.0 Ω | 1.444 / 7.05 Ω | 合う |
| 図3 | 2402 MHz | SWR / \|X\| | 2.15 / 22.8 Ω | 2.148 / 22.8 Ω | 合う |
| 図3 | 2440 MHz | SWR | 1.67 | 1.667 | 合う |
| 図3 | 2480 MHz | SWR / R / \|X\| | 2.17 / 30 Ω / 23.2 Ω | 2.165 / 30.0 Ω / 23.2 Ω | 合う |

</details>

LTspice の `.meas` は虚部の符号を落とした (大きさだけが返る) ので、X は大きさで比べた。
符号 (2402 MHz で容量性、2480 MHz で誘導性) は直列 RLC の式による。SWR 2 以下の幅は算術 (Python で
1 kHz おきに SWR を計算) で出した。

## 出典

自作。BLE の 40 チャネルとアドバタイズのチャネル (2402・2426・2480 MHz) は
[Bluetooth Low Energy (Wikipedia)](https://en.wikipedia.org/wiki/Bluetooth_Low_Energy)、
2.4 GHz 帯の Wi-Fi のチャネルは [List of WLAN channels (Wikipedia)](https://en.wikipedia.org/wiki/List_of_WLAN_channels) による。
微弱無線局の電界強度の上限は [電波法施行規則 第 6 条第 1 項第 1 号](https://laws.e-gov.go.jp/law/325M50080000014) による。
給電点の R の目安 (約 36 Ω) は 7-3 と同じ。

参考: [Rubber ducky antenna (Wikipedia)](https://en.wikipedia.org/wiki/Rubber_ducky_antenna)
