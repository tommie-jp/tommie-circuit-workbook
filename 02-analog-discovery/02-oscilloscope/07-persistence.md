---
book: analog-discovery
chapter: 2
id: 2-7
title: Persistence でノイズとジッタを見る
tier: 50
source: 自作
board: BB
---

# 2-7 Persistence でノイズとジッタを見る

**Persistence** (残光表示) は、何度もトリガした波形を消さずに重ねて
表示するモード。1 本ずつでは分からない**ジッタ (トリガのたびの時間の
ばらつき)** と**ノイズ (振幅のばらつき)** が、線の「太さ」として見える。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/circuit/07-persistence.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 方形波を作って測る (2-1 と同じ)
parts:
  W1: square 1,1 1,3 1.65
  R1: resistor 3,1 3,3 1k
  M1: voltmeter 5,1 5,3 l=$\mathrm{CH1}$
  G1: ground 1,3
wires:
  - 1,1 -- 3,1 -- 5,1
  - 1,3 -- 3,3 -- 5,3
```

</details>

2-1 と同じ、方形波 → 負荷抵抗 → CH1 の回路。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/breadboard/07-persistence.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードで方形波を測る (2-1 と同じ)
board: half
parts:
  R1: resistor c5 c10 1k
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, W1, 1-, GND]
wires:
  - AD.W1 -- b5 yellow
  - AD.GND -- b10 black
  - AD.1+ -- a5 orange
  - AD.1- -- a10 black
```

</details>

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen (W1) | 方形波、2 kHz、振幅 1.65 V、オフセット 1.65 V |
| Scope (CH1) | DC、Edge トリガ、Rising、Level 1.65 V |
| 表示 | **Persistence を On**、時間を「無限 (Infinite)」か数秒に設定 |

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/02-analog-discovery/02-oscilloscope/scope/07-persistence.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 Persistence を切った 1 本の方形波 (2 kHz、0〜3.3 V)
time: 100us/div
trigger: ch1 rising 1.65V
ch1: {wave: square 2kHz 1.65V offset 1.65V, range: 1V/div, position: -2div}
measure: [vpp, freq]
```

</details>

図3 は Persistence を切った通常表示で、1 周期 500 µs (マイクロ秒) の方形波が 1 本できれいに見える。
Persistence を入れると、縁のジッタとノイズが帯のにじみとして重なる。にじみは
理想の波形では描けないので、この図は「にじむ前」の基準になる。

## 見るべき値

| 見る所 | 期待する見え方 | 分かること |
| --- | --- | --- |
| 通常表示 (Persistence Off) | 1 本のきれいな方形波 | 1 回ぶんの波形しか見えない |
| Persistence On、しばらく待つ | 立ち上がり・立ち下がりの縁が**わずかに帯状ににじむ** | 毎回のトリガで縁の位置が数 ns〜数十 ns ずれている (ジッタ)。にじみの幅はサンプル周期 (100 MS/s なら 10 ns) が目安 |
| 平らな部分 (0 V や 3.3 V の区間) | 細い線のまま (にじみが少ない) | 平らな部分は振幅のノイズが小さければ太くならない。縁だけがにじむのはジッタが主な原因という証拠 |
| Persistence をクリア (Reset) | また 1 本の細い線に戻る | 残光は積算表示であることの確認 |

にじみの幅が気になるほど大きいときは、まず 0-3 のループバックに戻って
AD3 自体のジッタなのか、外の回路 (この題では方形波と
抵抗だけなので考えにくい) のせいかを切り分けるとよい。

## LTspice での確かめ (対象外)

残光表示 (Persistence) の見え方の題で、ジッタやノイズは理想の素子の SPICE には出ない。サンプル周期は 100 MS/s で 10 ns、2 kHz の周期は 500 µs。計算する量はこれだけ。

## 出典

自作。

参考: [WaveForms Oscilloscope (Digilent)](https://digilent.com/reference/test-and-measurement/guides/waveforms-oscilloscope)、[ジッタ (Wikipedia)](https://ja.wikipedia.org/wiki/ジッタ)、[オシロスコープ (Wikipedia)](https://ja.wikipedia.org/wiki/オシロスコープ)
