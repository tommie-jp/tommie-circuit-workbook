---
book: denken
chapter: 9
id: 9-15
title: サーボ機構 — 位置のフィードバック
tier: 200
source: 自作 (角度とパルス幅の対応は SG90 のデータシート)
board: BB
---

# 9-15 サーボ機構 — 位置のフィードバック

**サーボ機構**は、物の位置や角度 (制御量) を、外から与えた目標値に追従させるフィードバック制御。
ラジコン用のサーボモータ SG90 の中には、小型 DC モータ・減速の歯車・出力軸の角度を読む可変抵抗 (ポテンショメータ)・制御の IC が入っていて、
この 1 つで閉ループ (フィードバックの輪) が完結している。目標値はパルスの幅で与える。
Analog Discovery 3 (AD3) の波形発生器でパルスの幅を変え、角度が付いて来ること、動いている間と外から押したときだけ電流が流れることを確かめる。

## この実験で確かめる式

| 式・関係 | 意味 |
| --- | --- |
| θ = (tw − 1.5 ms) × 90° / 0.5 ms | 目標の角度 (θ はシータ)。パルスの幅 tw が 1.0 ms で −90°、1.5 ms で 0°、2.0 ms で +90° (SG90 のデータシート。パルスの周期は約 20 ms) |
| 偏差 = 目標値 − 制御量 | IC はパルスの幅 (目標) とポテンショメータの電圧 (制御量) を比べ、偏差に応じてモータを回す |
| 偏差 → 0 でモータ停止 | 着いたらモータの電流はほぼ 0。外から押して角度がずれると、偏差が生まれて電流が流れ、押し返す |
| 動く時間 = 角度 ÷ 速さ | SG90 の速さは 0.1 s / 60° (4.8 V、無負荷)。180° なら 0.3 s |

サーボ機構を電験の制御の言葉で並べると次のとおり。

| 制御の要素 | SG90 の中 |
| --- | --- |
| 目標値 | パルスの幅 (W1 の Pulse の幅) |
| 検出部 | 出力軸のポテンショメータ |
| 比較・調節部 | 制御の IC (パルスの幅とポテンショメータの電圧を比べる) |
| 操作部 | DC モータ (9-1 と同じ種類) と減速の歯車 |
| 制御量 | 出力軸 (ホーン) の角度 |
| 外乱 | 指でホーンを押す力 |

## 回路図

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/circuit/15-servo-feedback.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 W1 の角度の指令でサーボを動かし、Rs で電流を見る
style:
  standard: jis
  pitch: 1.2
parts:
  VCC: vcc 6.5,2 5V
  W1: square 1,4 1,7 l=$\mathrm{W1}$
  M2: voltmeter 3,4 3,7 l=$\mathrm{CH2}$
  U1:
    type: device
    at: 8,4
    label: SG90
    pins: [VCC, SIG, GND]
  Rs: resistor 5.5,5 5.5,7 1 i=I
  M1: voltmeter 8,5 8,7 l=$\mathrm{CH1}$
  G1: ground 1,7
wires:
  - 1,4 -- 3,4
  - 3,4 |- U1.SIG
  - 6.5,2 |- U1.VCC
  - U1.GND -| 5.5,5
  - 5.5,5 -- 8,5
  - 1,7 -- 3,7 -- 5.5,7 -- 8,7
```

</details>

- VCC は USB の 5 V (1 A 以上のアダプタ)。サーボは動く瞬間に数百 mA を流すので、AD3 を守るため Supplies ではなく USB にする。SG90 の電源は 4.8 V (〜5 V)
- W1 は AD3 の波形発生器のパルス (0〜5 V、50 Hz)。幅 tw が目標の角度。サーボの SIG の入力は数 µA ほどしか流れない
- Rs (1 Ω) はサーボの GND 側のシャント。CH1 = I × 1 Ω。CH2 は W1 (パルス)
- Rs の電圧降下は 0.18 A で 0.18 V。サーボには 4.8 V ほどが掛かり、データシートの電源電圧に収まる

## 部品

| 記号 | 部品 | 値 |
| --- | --- | --- |
| U1 | マイクロサーボ | SG90 (コネクタの線は茶 = GND、赤 = VCC、橙 = SIG)。ホーン (腕) を 1 本付ける |
| Rs | 金属皮膜抵抗 1 W | 1 Ω (動く間 0.18 A で 32 mW。押し続けたときも 0.5 A で 0.25 W) |
| — | ピンヘッダ | 3 ピン (サーボのコネクタを挿す) |
| — | 電源 | USB 5 V (1 A 以上) — サーボの動く瞬間の電流 (数百 mA) から AD3 を守るため |
| — | 計器 | Analog Discovery 3 の Wavegen (W1) と Scope (2 ch) |

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/breadboard/15-servo-feedback.svg)

<details><summary>図の元 (breadboard フェンス)</summary>

```breadboard
# ブレッドボードの実体配線図 (tommie-fence の breadboard フェンス)
title: 図2 ブレッドボードと Analog Discovery 3
board: half
parts:
  U1: sip3 @ c20 SG90
  Rs: resistor e15 e20 1
  USB:
    type: device
    at: top
    label: USB 5V
    pins: ["+5V", GND]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [GND, 1-, 2-, 1+, 2+, W1]
wires:
  - USB.+5V -- +t2 red
  - USB.GND -- -t3 black
  - a21 -- +t21 red
  - a15 -- -t15 black
  - e22 -- e25 yellow
  - AD.1+ -- a20 green
  - AD.2+ -- a22 yellow
  - AD.W1 -- a25 yellow
  - AD.GND -- -t9 black
  - AD.1- -- -t11 black
  - AD.2- -- -t13 black
```

</details>

- サーボのコネクタは 3 ピンのヘッダ (20〜22 列、c 行) に挿す。左から GND (茶)・VCC (赤)・SIG (橙)
- VCC (21 列) は上の赤レール (USB 5 V) へ。GND (20 列) は Rs (15〜20 列、e 行) を通って 15 列から上の青レールへ
- AD3 の 1+ は 20 列 (サーボの GND = Rs の上)。W1 は 25 列に挿し、e 行の黄の線で 22 列 (SIG) へ渡す。2+ は 22 列。1−・2−・GND は上の青レール
- 指でホーンを押さえ続けると、電流は 0.5 A ほどまで上がる (目安)。ブレッドボードの 1 穴の目安 (定常 200 mA) を超えるので、押すのは数秒にとどめる

## 計器の設定

| 計器 | 設定 |
| --- | --- |
| Wavegen | W1: Pulse、50 Hz、Amplitude 2.5 V、Offset 2.5 V (0〜5 V)。Symmetry (デューティ比) を 5 % (1.0 ms)・7.5 % (1.5 ms)・10 % (2.0 ms) に替える |
| Scope | CH1 = Rs (I = 読み ÷ 1 Ω)、50 mV/div。CH2 = W1、2 V/div。Time base 50 ms/div |
| Trigger | CH1 の立ち上がり、50 mV、Mode は Single。Position を左端に寄せる |
| Measure | CH1 の Maximum。CH2 の Frequency と Duty (指令のパルス) |

手順: tw = 1.0 ms (−90°) で止めておき、Single で待たせて Symmetry を 10 % (2.0 ms) に替える (図3)。
着いたら、ホーンを指で軽く押して角度をずらし、CH1 の電流が増えて押し返されるのを見る (Mode を Roll にすると続けて見える)。

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/04-denken/09-rotating-machines/scope/15-servo-feedback.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図3 指令を 1.0 ms → 2.0 ms — 180° 回る 0.3 s の間だけ電流が流れる
time: 50ms/div
trigger: ch1 rising 50mV at -5div
ch1: {wave: "= 6mV + 180mV * step(t) * step(300ms - t)", range: 50mV/div, position: -3.5div}
ch2: {wave: pulse 50Hz 2.5V offset 2.5V duty 10%, range: 2V/div, position: 1.3div}
cursors: [150ms, 350ms]
measure: [vmax, freq, duty]
```

</details>

図は目安の形で、**電流の値 (動く間 180 mA・止まって 6 mA) は仮定** (データシートに無い)。実物の電流は、アナログのサーボならパルスの来るたびに
区切られて、20 ms ごとに山の並ぶ形になる。読むのは、電流が流れている時間 (動いている時間) と、着いた後に電流がほぼ 0 に戻ること。

### オシロスコープと信号発生器

GND 基準の題 ([回路の本の 0-3](../../01-circuits/00-measure/03-oscilloscope.md)、
[0-6](../../01-circuits/00-measure/06-bench-supply-limiting.md))。CH1 の先端を 20 列 (Rs の上)、CH2 の先端を 22 列 (SIG)、
グランドクリップは 2 本とも青レール。USB の電源の GND がオシロの大地とつながっても、測る所はどれも GND 基準なので回路は変わらない。

- W1 の代わりは、パルス出力のある信号発生器 (Pulse、50 Hz、High 5 V / Low 0 V、幅 1.0〜2.0 ms)。出力の GND は青レール
- 電源は安定化電源の 5 V、電流制限 1 A。サーボの起動の山が制限に当たると、サーボの IC がリセットして震えることがある

## 見るべき値

角度と時間はデータシートからの計算値、電流は目安 (仮定)。

| tw (W1 の幅) | Duty (CH2) | 目標の角度 | 1.0 ms からの動く時間 | 動く間の電流 | 着いた後の電流 |
| --- | --- | --- | --- | --- | --- |
| 1.0 ms | 5.0 % | −90° | — | — | 6 mA ほど |
| 1.5 ms | 7.5 % | 0° | 0.15 s | 180 mA ほど | 6 mA ほど |
| 2.0 ms | 10.0 % | +90° | 0.30 s | 180 mA ほど | 6 mA ほど |

- **着いたら電流は止まる。** 偏差が 0 になり、IC がモータを止めるため。これがフィードバックの証拠で、開ループ (9-4 の PWM) ならモータは回り続ける
- **外から押すと電流が流れ、押し返す。** 指で 20° ほどずらすと、偏差に応じた電流 (目安 100 mA 以上) が流れ、離すと元の角度へ戻る。押す力が外乱、押し返すのが制御
- 角度の分解能は、データシートの不感帯 10 µs (パルスの幅) から 10 µs × 90° / 0.5 ms = 1.8°。この幅より小さい偏差ではモータを回さない (震えを止めるため)
- ホーンの角度は分度器を紙に描いてその上で読む。1.0 ms と 2.0 ms の角度の差が 180° より小さい品もある (データシートの別の頁はパルスの幅 500〜2400 µs で 180° とする)。そのときは幅を広げて端を探す

## LTspice での確かめ (対象外)

サーボの中 (ポテンショメータ・制御の IC・歯車) は SPICE の対象外。角度・時間・シャントの算術だけ確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | 算術 | 判定 |
| --- | --- | --- | --- |
| tw 1.0 / 1.5 / 2.0 ms の Duty | 5.0 / 7.5 / 10.0 % | tw ÷ 20 ms | 合う |
| 目標の角度 | −90° / 0° / +90° | (tw − 1.5 ms) × 90° / 0.5 ms | 合う |
| 180° の動く時間 | 0.30 s | 180° ÷ 60° × 0.1 s | 合う |
| 90° の動く時間 | 0.15 s | 90° ÷ 60° × 0.1 s | 合う |
| 分解能 | 1.8° | 10 µs × 90° / 500 µs | 合う |
| Rs の降下と電力 (0.18 A) | 0.18 V、32 mW | 0.18 × 1、0.18² × 1 = 0.0324 W | 合う |
| 図3 の電流 (CH1 ÷ 1 Ω) | 186 mV = 186 mA (180 mA + 6 mA) | 仮定の値の和 | 合う |

</details>

## 出典

自作。角度とパルス幅の対応・速さ・不感帯・電源電圧は [SG90 のデータシート](https://www.friendlywire.com/projects/ne555-servo-safe/SG90-datasheet.pdf)。

参考: [サーボ機構 (Wikipedia)](https://ja.wikipedia.org/wiki/サーボ機構)、[フィードバック制御 (Wikipedia)](https://ja.wikipedia.org/wiki/フィードバック制御)
