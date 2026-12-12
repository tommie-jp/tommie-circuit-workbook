---
book: circuits
chapter: 5
id: 5-1
title: 半波・全波・ブリッジ整流と平滑 (低圧 AC)
tier: 50
source: 自作
board: BB
reviewed: 2026-12-05
---

# 5-1 半波・全波・ブリッジ整流と平滑 (低圧 AC)

交流を直流にする最初の一歩として、ダイオード 4 本を組んだ**ブリッジ整流**と、
電解コンデンサによる平滑を実際に組む。電池の代わりに、交流から回路の電源を作る仕組みを知るためだ。
整流は電流の向きを一方向にそろえること、平滑はコンデンサにためた電荷で谷を埋めて、脈打つ電圧をならすことをいう。

商用電源には直接つながず、**出力が交流 9 V の AC アダプタ** (トランス式。「AC 9 V 出力」と書いてある物) を交流源にする。
ふつうの AC アダプタは出力が直流 (DC) で、この題には使えない。
9 V は**実効値**で、同じ抵抗で同じ熱を出す直流の電圧に換算した値をいう。正弦波では振幅 (ピーク) の 1/√2 になる。
9 V なら整流後も 12 V 以下、ピークも 20 V 以下に収まり、ブレッドボードで扱える範囲に入る。

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/circuit/01-rectifier-filter.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ブリッジ整流と平滑 (CH1 は Analog Discovery のオシロで C1 の両端を見る)
parts:
  D1: diode acL 3,2 1N4001
  D2: diode acR dcP 1N4001
  D3: diode 3,6 acL 1N4001
  D4: diode dcN acR 1N4001
  V1: sine 4,4 7,4 12.7
  C1: ecap 10,2 10,6 1000u
  RL: resistor 13,2 13,6 220
  M1: voltmeter 16,2 16,6 l=$\mathrm{CH1}$
points:
  acL: 3,4
  acR: 8,4
  dcP: 8,2
  dcN: 8,6
wires:
  - acL -- 4,4
  - 7,4 -- acR
  - 3,2 -- dcP -- 10,2 -- 13,2 -- 16,2
  - 3,6 -- dcN -- 10,6 -- 13,6 -- 16,6
style:
  grid: on
  pitch: 1.2
```

</details>

- V1 は 9 V (実効値) の AC アダプタの出力。振幅 (ピーク) は 9 × √2 ≈ 12.7 V
- 図1 では D1・D2 が上側 (+ へ)、D3・D4 が下側 (GND へ) につながる。これがブリッジ整流の形で、
  よく見る菱形の図と同じつながりを、ダイオードを縦に並べて描いている。
  交流のどちらの半周期でも、電流は C1 の + 側へ流れ込む (一方の半周期は D1 → RL → D4、もう一方は D2 → RL → D3 を通る)
- C1 (1000 µF (マイクロファラド)) が平滑用。RL (220 Ω (オーム)) は「電気を使う負荷」の代わり
- RL に流れる電流は 10.9 V / 220 Ω ≈ 50 mA (10.9 V は下の「見るべき値」の計算値)。
  消費電力は 10.9² / 220 ≈ 0.54 W で、1/4 W・1/2 W の抵抗の定格を超える。
  RL は **1 W 級**の抵抗 (酸化金属皮膜など) を使う (9 V ちょうどなら定格の半分ほど。アダプタの電圧が表示より高いときは「見るべき値」の注を見る)

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/breadboard/01-rectifier-filter.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードに組む (1+ を C1 の + へ、1− を GND へ)
board: half
parts:
  D3: diode b8(A) b5(K) 1N4001
  D4: diode d8(A) d11(K) 1N4001 cap=above:1,0
  D1: diode g5(A) g8(K) 1N4001
  D2: diode i11(A) i8(K) 1N4001 cap=above:1,0
  C1: capacitor/electrolytic g16(+) g20(-) 1000uF v=25V
  RL: resistor i16 i20 220
  GEN:
    type: device
    at: top
    label: 9V AC アダプタ
    pins: [AC1, AC2]
  AD:
    type: device
    at: bottom
    label: Analog Discovery (Scope)
    pins: [1+, 1-]
wires:
  - GEN.AC1 -- a5 yellow
  - e5 -- f5 yellow
  - GEN.AC2 -- a11 yellow
  - e11 -- f11 yellow
  - a8 -- -t8 black
  - j8 -- +b8 red
  - +b16 -- j16 red
  - -b20 -- j20 black
  - -t29 -- -b29 black
  - AD.1+ -- +b17 orange
  - AD.1- -- -b22 black
```

</details>

- D1・D2 のカソード (8 列の下のブロック) が DC+、D3・D4 のアノード (8 列の上のブロック) が DC− になる。
  DC+ は下の + レールへ、DC− は上の − レールへ出し、C1 と RL はレールから 16・20 列に取る。
  上下の − レールは 29 列でつなぐ
- 交流は 5 列と 11 列に入れ、上のブロックから下のブロックへ黄色の線で渡す
- Analog Discovery の Scope の箱はブレッドボードの下に描いた。1+ (橙) は下の + レール (`+b17`。DC+ で、16 列の赤い線で C1 の + とつながっている) へ、1− (黒) は下の − レール (`-b22`) へ。
  交流源は AC アダプタで、AD3 の Wavegen は使わない (AD3 の出力は最大 ±5 V、30 mA で、9 V の交流源にならない)
- 整流ダイオードは向き (帯のある側がカソード) を必ず確認する。逆にすると
  電流が流れず、AC アダプタと C1 に負担がかかる

## 計器の設定

計器は Analog Discovery 3 (AD3) の Scope。1+ を C1 の + (下の + レール)、1− を GND (下の − レール) につなぐ (図2)。
120 Hz のリップルを見る題で、10 MHz よりずっと低いから AD3 の Scope で足りる。

| 設定 | 値 |
| --- | --- |
| Scope CH1 (C1 の +、下の + レール) | DC、2 V/div。0 V の線を画面の中央から 2 目盛下げる (WaveForms の Offset は −4 V) |
| Time | 5 ms/div (60 Hz の 3 周期) |
| Trigger | CH1、立ち上がり、5 V (C1 を外したとき)。C1 を付けると波形が 5 V を横切らなくなるので、10.9 V 付近に上げる |

C1 を付けた状態と外した状態で、整流の波形がどう変わるかを図3 に示す (計算で描いた形。実測ではない)。
実機では同じ 1+ で 2 回測る。図3 は 2 回の波形を CH1・CH2 として重ねて描いた
(C1 を外すときは、アダプタを抜いてから外す)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/01-circuits/05-power-supplies/scope/01-rectifier-filter.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 整流直後 (CH1、C1 を外す) と平滑後 (CH2、C1 を付ける)
time: 5ms/div
trigger: ch1 rising 5V
ch1: {wave: "sine 60Hz 12.7V | abs | offset -1.6V | clip 0V", range: 2V/div, position: -2div}
ch2: {wave: "ch1 | peak 220ms", range: 2V/div, position: -2div}
measure: [vmax, vmin, vpp, freq]
```

</details>

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| D1〜D4 | 整流ダイオード | 1N4001 |
| C1 | 電解コンデンサ (平滑) | 1000 µF (耐圧 25 V 以上。整流後は約 11 V) |
| RL | 抵抗 (負荷、**1 W**、約 0.54 W を消費するため) | 220 Ω |
| — | 計器 | Analog Discovery 3 の Scope (1+ = C1 の +、1− = GND) |
| — | 交流源 | 出力が交流の 9 V AC アダプタ (実効値 9 V。出力が直流の物は使えない) — 整流が題材なので、既定の 5 V の直流ではなく低圧の交流を使う |

## 見るべき値

表の値は計算値。ダイオード 1 本の順方向電圧 (1-4 で見た) を 0.8 V とする。ブリッジでは電流がいつも 2 本を直列に通る。
平滑した後に残る波打ちを**リップル**という。全波整流のリップルの山から谷まで (peak-to-peak) は、次の式で見積もる。

- V<sub>ripple(pp)</sub> ≈ I<sub>dc</sub> / (f<sub>ripple</sub> × C)
- f<sub>ripple</sub> = 2 × 電源周波数 (60 Hz なら 120 Hz)。表は 60 Hz で計算した。50 Hz の地域では 100 Hz で、リップルは約 0.50 V になる

計器は Analog Discovery 3 のオシロ (Scope)。時間の波形で山と谷の差を読むので、テスターより向く
(直流の平均はテスターの DC 電圧レンジでも測れる)。1+ を C1 の +、1− を GND (図2) につなぎ、
リップルは波形の山と谷の差を読む。整流直後のピークは、C1 を外して RL の両端の波形の山を読む。

C1 を外した波形 (CH1) と付けた波形 (CH2) を重ねた形を図3 に示す。CH1 は交流が 0 V を横切る前後でダイオード 2 本ぶんの
電圧 (約 1.6 V) に届かない間、電流が止まって 0 V に張り付く。CH2 は山の頂上で C1 が充電され、谷では RL に放電して下がる。
図3 の読み値はピーク 11.1 V・谷 10.7 V・リップル 0.38 V で、周波数は 120 Hz。
式の 0.41 V は放電の時間を谷まで丸ごと使った見積もりで、図は充電している時間 (山の前後) を除いて計算した値のため少し小さい
(どちらも計算値で、実測ではない)。

| 測る所 | 期待する値 | 分かること |
| --- | --- | --- |
| 整流直後のピーク電圧 | 約 11.1 V (12.7 V − 2 × 0.8 V) | ダイオード 2 本ぶんの電圧降下 |
| C1・RL 後の直流電圧 (平均) | 約 10.9 V | ピークからリップルの半分ぶん下がる |
| リップル電圧 (peak-to-peak) | 約 0.41 V (図3 の計算は 0.38 V) | I<sub>dc</sub> (≈ 50 mA) / (120 Hz × 1000 µF) |
| **計算 (半波整流だったら)**: 同じ C・RL でのリップル | 約 0.83 V (倍) | f<sub>ripple</sub> が 60 Hz になり、リップルが約 2 倍。全波の利点 |

半波整流は、交流源の一方の端子からダイオード 1 本を通して C1 と RL の + 側へつなぎ、
もう一方の端子を C1 と RL の − 側へ直結すれば作れる。ブリッジより部品は少ないが、
AC アダプタの片側の半周期しか使わないので、リップルが大きく効率も悪い。
図2 の基板で D2 と D3 を抜くと、電流は D1 → RL → D4 の道だけになり、半波整流を確かめられる
(ダイオードは 2 本通るので、ピークは全波と同じ約 11.1 V)。

**アダプタの電圧を先に測る**: トランス式の AC アダプタは、定格より軽い負荷では表示より 1〜3 割高い電圧を出す。
この題の負荷 (約 50 mA) は軽いので、組む前にアダプタの出力をテスターの交流電圧 (ACV) レンジで測り、表の値をその電圧で計算し直す。
たとえば 11 V (実効値) なら、ピークは 11 × √2 ≈ 15.6 V、整流後は約 14 V、RL の消費は 14² / 220 ≈ 0.89 W になる。
1 W の RL はかなり熱くなるので、通電中は触らず、長く通電するなら 2 W の抵抗にする。C1 の耐圧 (25 V) と Scope の入力範囲 (±25 V) には収まる。

## LTspice での確かめ

LTspice (1N4001 の標準的なモデル、V1 = 12.7 V・60 Hz) では、整流後のピークは 11.15 V、C1・RL 後の平均は 10.8 V、リップルは 0.34 Vpp。
平均が表より 0.1 V ほど低いのは、充電の電流が大きい間のダイオードの電圧降下が 0.8 V より大きいため。
リップルが小さいのは、放電の時間が谷まで丸ごとではなく、充電している時間の分だけ短いため。

## 出典

自作。
参考: [整流回路 (Wikipedia)](https://ja.wikipedia.org/wiki/整流回路)、[Smoothing capacitor (Wikipedia)](https://en.wikipedia.org/wiki/Smoothing_capacitor)、[Vishay 1N4001 のデータシート](https://www.vishay.com/docs/88503/1n4001.pdf)、[Lessons In Electric Circuits Vol. III 第 3 章 (ダイオードと整流)](https://www.ibiblio.org/kuphaldt/electricCircuits/Semi/SEMI_3.html)
