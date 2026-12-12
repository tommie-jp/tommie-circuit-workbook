---
book: etc
chapter: 2
id: 2-8
title: マイコン版 — ① 受信のあとを Raspberry Pi Pico 2 の FFT とプログラムで作る
tier: 300
source: 自作
board: [BB, PF]
---

# 2-8 マイコン版 — ① 受信のあとを Raspberry Pi Pico 2 の FFT とプログラムで作る

> [!WARNING]
> **この題は、まだ実際の回路で検証していない。** 回路図・実体配線図・数値 (利得、波形、スペクトル) は、計算と見積りで作ったもので、正しく動くかどうかは確実ではない。Pico 2 のプログラムも、動かして確かめるまでは動作確認済みとは書かない。

[01-block.md](01-block.md) の ② 時報音の検出、③ 状態遷移、④ 時計を、ロジックの代わりに
**Raspberry Pi Pico 2 のプログラム**で作る。① 受信 ([02-radio.md](02-radio.md)) の AM 検波までは
同じ回路を使い、音声信号を Pico 2 の ADC に入れる。同じ時報を、回路とプログラムの両方で
作って比べるための題だ。

## ブロック図

![ブロック図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/02-radio-clock/plantuml/08-mcu.svg)

<details><summary>図の元 (PlantUML)</summary>

```plantuml
@startuml
top to bottom direction
skinparam shadowing false
skinparam defaultFontName "Noto Sans CJK JP"
skinparam rectangle {
  RoundCorner 6
}

rectangle "① 受信 (アナログ)\n02-radio.md と同じ\nAM 検波まで" as RX #E8F0FE
rectangle "ADC の前処理 (アナログ)\nAC 結合 + 1.65 V のバイアス +\nローパス (約 3 kHz)" as PRE #E8F0FE

package "Raspberry Pi Pico 2 (プログラム)" as MCU #F3E5F5 {
  rectangle "ADC 8 kHz\n(タイマ + DMA)" as ADC
  rectangle "FFT 512 点\n(または Goertzel)" as FFT
  rectangle "② 時報音の検出\n440 Hz と 880 Hz の強さを\nしきい値と比べる" as TD
  rectangle "③ 状態遷移\nS0 〜 S3 と 1 秒の窓" as FSM
  rectangle "④ 時計\n内蔵タイマで時分秒を数える\n正時 ±30 秒以内で合わせる" as CLK
}

rectangle "表示" as DISP #FFF8E1

RX --> PRE : 音声信号
PRE --> ADC
ADC --> FFT : 512 サンプル
FFT --> TD : スペクトル
TD --> FSM : T440 / T880
FSM --> CLK : 正時パルス
CLK --> DISP
@enduml
```

</details>

## ADC と FFT の設計値 (案)

| 項目 | 値 | 理由 |
| --- | --- | --- |
| 標本化 | 8 kHz | 880 Hz の 9 倍で、ナイキスト 4 kHz。ローパスは約 3 kHz |
| 窓 | 512 点 (64 ms) | 約 0.1 秒の予報音が窓に収まり、440 Hz と 880 Hz を分けられる |
| 周波数の刻み | 8000 / 512 = 15.6 Hz | 440 Hz は第 28 ビン (437.5 Hz)、880 Hz は第 56 ビン (875 Hz) |
| 窓の進め方 | 256 点ずつ (32 ms) | 0.1 秒の音を 3 回ほどの窓で見られる |

2 つの周波数しか要らないので、FFT の代わりに **Goertzel 法** (見たい周波数だけを計算する)
でも足りる。計算は軽くなる。FFT で全体のスペクトルを見られるほうが、音を目で確かめやすい。

## ロジック版との比べ方

| 項目 | ロジック版 (02〜05) | マイコン版 (この題) |
| --- | --- | --- |
| 音の検出 (②) | 帯域通過フィルタ 2 系統 + 整流 + 比較器 | FFT (または Goertzel) の結果をしきい値と比べる |
| 時間の判定 (③) | 窓タイマと状態遷移回路 | `enum` と `switch` の状態遷移、時間はタイマ割り込み |
| 時計 (④) | 水晶 + 分周 + カウンタ | 内蔵タイマ + 変数 |
| 窓の変更 (±30 秒 → ±10 秒) | 判定ゲートを組み直す | 定数を 1 つ書き換える |
| 部品 | IC と受動部品が多い | ADC の前処理と Pico 2 |

電源は Pico 2 が 3.3 V なので、ADC の入力は 0〜3.3 V に収める。この本の既定 5 V から
外れる理由は、部品表に書く。

プログラムは C / C++ (Pico SDK) で書く。MicroPython 版は後回しにする。
pure Python の FFT 512 点は窓の進み (32 ms) に間に合わない見込みで、書くときは Goertzel 法にするなど
工夫が要るため (見積りで、実機では測っていない)。
(これから書く。実機で窓ごとの計算時間を測り、動かして確かめるまでは、動作確認済みとは書かない)

## 回路図

AM 検波の出力 ([02-radio.md](02-radio.md) の OUT) を、AC 結合で直流を切り、3.3 V の分圧で 1.65 V のバイアスを乗せ、
コンデンサ 1 つのローパス (約 3 kHz) を通して Pico 2 の ADC0 (GP26) に入れる。電源は Pico 2 の 3V3 ピンから取る。

![回路図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/02-radio-clock/circuit/08-mcu.svg)

<details><summary>図の元 (circuit フェンス)</summary>

```circuit
# 回路図 (tommie-fence の circuit フェンス)
title: 図1 ADC の前処理 (AC 結合、1.65 V のバイアス、約 3 kHz のローパス)
parts:
  IN: port 2,3
  C1: capacitor 3,3 7,3 0.1u
  Ra: resistor 8,1 8,3 220k
  VCC1: vcc 8,1 3.3V
  Rb: resistor 8,3 8,5 220k
  GB: ground 8,5
  Cf: capacitor 11,3 11,5 1n
  GF: ground 11,5
  U1:
    type: device
    at: 15,3
    label: Pico 2
    pins: [3V3, GP26, AGND]
  GA: ground 13,6
wires:
  - 2,3 -- 3,3
  - 7,3 -- 8,3
  - 8,3 -- 11,3
  - 11,3 |- U1.GP26
  - 8,1 -- 13,1 |- U1.3V3
  - 13,6 |- U1.AGND
notes:
  - text 2,2 small left: 検波出力
  - text 5,5 small blue center: 高域の肩 約 7.6 Hz
  - text 8,6 small blue left: 1.65 V のバイアス
  - text 11,7 small blue center: 低域の肩 約 3.0 kHz
  - text 15,1 small blue left: GP26 は ADC0
style:
  grid: off
  pitch: 1.2
```

</details>

左から、AC 結合の C1、3.3 V を Ra と Rb で半分にするバイアス、低域をなだらかに落とす Cf、ADC の入力の順に並べた。
Ra と Rb は同じ 220 kΩ (キロオーム) なので、節点の直流は 3.3 V の半分の 1.65 V になる。

## 部品

| 部品 | 値 | 備考 |
| --- | --- | --- |
| U1 | Raspberry Pi Pico 2 | 3.3 V で動く。ADC は 12 ビット、入力は 0〜3.3 V |
| C1 | 0.1 µF (マイクロファラド) | AC 結合 (セラミック)。直流を切る |
| Ra, Rb | 220 kΩ | バイアスの分圧。並列で 110 kΩ |
| Cf | 1 nF | ローパス (セラミック)。Ra‖Rb と検波の 100 kΩ の並列 約 52 kΩ と組んで約 3 kHz |

この本の既定は 5 V だが、Pico 2 の ADC は 3.3 V までなので、ここだけ 3.3 V にする。
5 V の検波回路と Pico 2 は、GND をそろえるだけでつなぐ (電源は別々に入れる)。

- 折れ点の計算: 高域は 1 / (2π (π はパイ) × (100 kΩ + 110 kΩ) × 0.1 µF) = 約 7.6 Hz。低域は 1 / (2π × 52.4 kΩ × 1 nF) = 約 3.04 kHz。
- 通過する割合は 110 / (100 + 110) = 0.524 (−5.6 dB)。検波の出力 (02-radio.md の R5 100 kΩ) を電圧源と見て Ra‖Rb に分けた計算で、
  検波の C4 (0.01 µF) の影響は含めていない。
- 源の抵抗が約 52 kΩ と高いので、ADC の入力の精度は落ちる見込み (Pico 2 の ADC の推奨は未確認)。
  精度が出なければ、オペアンプのボルテージフォロワを間に足す。

## 実体配線図

![ブレッドボードの実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/02-radio-clock/breadboard/08-mcu.svg)

<details><summary>図の元 (bread フェンス)</summary>

```bread
# ブレッドボードの実体配線図 (tommie-fence の bread フェンス)
title: 図2 Pico 2 と ADC の前処理のブレッドボード
board: full
parts:
  DET:
    type: device
    at: top
    label: 検波出力 (02-radio.md)
    pins: [OUT, GND]
  AD:
    type: device
    at: top
    label: Analog Discovery 3
    pins: [1+, 1-]
  MCU: pico2 @ h5
  C1: capacitor/ceramic d29 d34 0.1u
  Ra: resistor a34 +t34 220k
  Rb: resistor a39 -t39 220k
  Cf: capacitor/ceramic a44 -t44 1n
wires:
  - DET.OUT -- a29 white
  - DET.GND -- -t31 black
  - b9 -- +t9 red
  - a12 -- -t12 black
  - c34 -- c39 blue
  - d39 -- d44 blue
  - b34 -- b14 white
  - AD.1+ -- a14 orange
  - AD.1- -- -t16 black
```

</details>

![ユニバーサル基板の実体配線図](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/02-radio-clock/perfboard/08-mcu.svg)

<details><summary>図の元 (perf フェンス)</summary>

```perf
# ユニバーサル基板の実体配線図 (tommie-fence の perf フェンス)
title: 図2b Pico 2 と ADC の前処理のユニバーサル基板
board:
  size: 7x5cm
  silk: board
  h: 1.6mm
  material: FR-4
  slots: on
style:
  check: off
parts:
  DET:
    type: device
    at: a22
    label: 検波出力
    pins: OUT GND
  MCU: pico2 e9
  C1: capacitor/ceramic a17 e17 0.1u
  Ra: resistor h17 h13 220k
  Rb: resistor j17 j11 220k
  Cf: capacitor/ceramic l17 l11 1n
wires:
  - DET.GND -- b18 black
  - b18 -- o18 black
  - o18 -- o11 black
  - o11 -- l11 black
  - DET.OUT -- a17
  - j11 -- l11 black
  - l9 -- l11 black
  - e17 -- h17 white
  - h17 -- j17 white
  - j17 -- l17 white
  - l17 -- n17 white
  - n9 -- n17 white
  - h13 -- i13 red
  - i9 -- i13 red
notes:
  - mark n17 orange
  - text s15 orange: ADC0 (CH1)
  - mark o11 black
```

</details>

図2 はブレッドボード、図2b は同じ回路をユニバーサル基板に組む図。次の説明は図2 のもので、図2b は「ユニバーサル基板に組むとき」に書く。

全体 (63 列) のブレッドボードに、Pico 2 を 5〜24 列にまたがせて挿す。USB が左を向く。

| 場所 | 挿すもの |
| --- | --- |
| 9 列 | Pico 2 の 3V3 (36 番) から赤い線で上の + レールへ |
| 12 列 | AGND (33 番) から黒い線で上の − レールへ |
| 14 列 | GP26 (31 番)。`b14` から白い線で 34 列へ。`a14` に AD3 の 1+ (橙) |
| 29〜31 列 | 検波出力の OUT (白) を `a29`、GND (黒) を − レールの 31 列へ |
| 29〜34 列 | C1 (`d29` と `d34`)。34 列が節点 |
| 34 列 | Ra (`a34` から + レール)。`b34` から GP26 への白い線 |
| 34〜39 列 | 青い線 (`c34`〜`c39`)。39 列に Rb (`a39` から − レール) |
| 39〜44 列 | 青い線 (`d39`〜`d44`)。44 列に Cf (`a44` から − レール) |

- 線の色は、赤が + の電源 (3.3 V)、黒が GND だけ。白は信号、青は節点どうしのつなぎ
- 上の + レールは 3.3 V、− レールは GND。5 V の検波回路とレールを共有しない
- Pico 2 には USB で電源を入れる (パソコンとつなぐ)

### ユニバーサル基板に組むとき

図2b は図2 と同じ回路で、ネットリストも同じ (check で突き合わせて、検波出力・GND・ADC の節点・3.3 V が一致した)。

- ユニバーサル基板は 5×7 cm (24 列 × 18 行を横に置く)。Pico 2 は 20 列 × 8 行を占め、E〜X 列、2〜9 行に載る (USB が左)。前処理の部品は、Pico 2 の上の空いた 11〜17 行に置き、18 行は GND の線に使う。厚みと基材は書いていないので 1.6 mm の FR-4
- 図は部品面から見たもの。Pico 2 は上の列のピン (40 番〜21 番) が前処理の側に向く。3V3 (36 番) は `i9`、AGND (33 番) は `l9`、GP26 (31 番) は `n9`
- Pico 2 の使わない 37 本のピンは、どこにもつなげない。ERC がその全部を「つながっていません」と言い続けるので、この図は `style: check: off` で検査を外した。つなぐピン (3V3・AGND・GP26) は、check のネットリストで確かめた
- 3.3 V は `i9` から真上へ上げて `i13` (Ra の下のピン) につなぐ
- GND は検波出力のユニバーサル基板の外の機器から `b18` へ下ろし、18 行を右へ O 列まで引いて、O 列を `o11` まで下げる。そこから 11 行を左へ引いて Rb と Cf の下のピン (`j11`・`l11`) に集める。AGND (`l9`) は `l11` へ上げてつなぐ。11 行の黒い線は、ADC への入力の線 (N 列) を渡る。信号の線が電源の枝を跨ぐ所なので、どちらかを被覆線にする
- ADC への入力 (GP26) は `n9` から `n17` へ上げ、17 行の線 (白) で C1・Ra・Rb・Cf の上のピンを集める。橙の丸 (`n17`) がオシロの CH1、黒い丸 (`o11`) が GND のクリップ
- ブレッドボードではなく半田付けにする理由は、ADC に入る小さな信号 (交流分 52 mVpp) が、接触の揺れで読みがぶれるのを避けるため

| 場所 | 挿すもの |
| --- | --- |
| A〜E 列 (17 行) | C1 (`a17`〜`e17`)。`a17` に検波出力の OUT の線が来る |
| H 列 | Ra (`h17`〜`h13`)。`h13` と `i13` を線でつなぐ |
| J 列 | Rb (`j17`〜`j11`) |
| L 列 | Cf (`l17`〜`l11`) |
| 17 行 | ADC の節点。`e17`・`h17`・`j17`・`l17`・`n17` を線でつなぐ |
| 18 行・O 列 | GND の線。検波出力の GND (`b18`) から `o18` を経て `o11` へ下ろす |
| 11 行 | GND の筋。`j11`・`l11`・`o11` を線でつなぐ |

この図は、組んで確かめていない (題の頭の WARNING のとおり)。周波数は 4 kHz 以下、電圧は 3.3 V 以下なので、ユニバーサル基板の範囲に収まる。

## 測定値のグラフとスペクトル

計器は Analog Discovery 3 (AD3)。図2 のとおり、Scope の 1+ (橙) を ADC0 (GP26) の 14 列の `a14` に、1− (黒) を上の − レールの 16 列につなぐ (図2b では橙の丸 `n17` と黒い丸 `o11`)。

### 前処理の周波数特性

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/02-radio-clock/graph/08-mcu-1.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図3 ADC の前処理の周波数特性 (計算)
x: 周波数 Hz log 10..10k
y: 利得 dB -40..0
lines:
  前処理の利得 dB: 20*log10(0.5238 * (x/7.58)/sqrt(1+(x/7.58)^2) / sqrt(1+(x/3038)^2))
notes:
  - mark 440
  - mark 880
  - mark 4k
```

</details>

### ADC 入力の波形

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/02-radio-clock/scope/08-mcu-1.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図4 ADC 入力の最大の振れ (0〜3.3 V に収まる限度)
time: 1ms/div
trigger: ch1 rising 1.65V
ch1: {wave: sine 440Hz 1.5V offset 1.65V, range: 500mV/div, position: -3.3div}
measure: [vpp, avg, freq]
cursors: [0, 568us]
```

</details>

![オシロスコープの画面](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/02-radio-clock/scope/08-mcu-2.svg)

<details><summary>図の元 (scope フェンス)</summary>

```scope
# オシロスコープの画面 (tommie-fence の scope フェンス)
title: 図5 予報音 440 Hz の 0.1 秒のバースト (ADC 入力の交流分)
time: 20ms/div
trigger: ch1 rising 0V
ch1: {wave: "= 26mV * sin(2 * pi * 440Hz * t) * (step(t + 50ms) - step(t - 50ms))", range: 20mV/div}
measure: [vpp, freq]
```

</details>

### FFT 512 点の結果

spectrum フェンスの AD3 は、掃引の終わりの 2.56 倍が標本化周波数で、標本数は 1024 点以上に決まっている。
Pico 2 の 8 kHz・512 点とは合わない (8 kHz にするには掃引の終わりが 3.125 kHz で、512 点にはできない)。
そこで、Pico 2 のプログラムが出す FFT の結果を、graph フェンスで描いた。窓は Hann、縦軸は 440 Hz の山を 0 dB にした相対値。
**実測ではなく、理想の正弦波から計算した値**で、−60 dB より低い所は −60 dB に切った。

![グラフ](https://tommie-jp.github.io/tommie-circuit-workbook/05-etc/02-radio-clock/graph/08-mcu-2.svg)

<details><summary>図の元 (graph フェンス)</summary>

```graph
# グラフ (tommie-fence の graph フェンス)
title: 図6 FFT 512 点の結果 (8 kHz、Hann 窓、計算)
x: 周波数 Hz 300..1000
y: 強さ dB -60..0
lines:
  440 Hz の音 dB:
    - 312.5 -60.0
    - 328.125 -60.0
    - 343.75 -60.0
    - 359.375 -59.0
    - 375 -53.1
    - 390.625 -45.5
    - 406.25 -34.3
    - 421.875 -8.2
    - 437.5 0.0
    - 453.125 -4.0
    - 468.75 -28.8
    - 484.375 -41.9
    - 500 -50.2
    - 515.625 -56.3
    - 531.25 -60.0
    - 546.875 -60.0
    - 562.5 -60.0
    - 578.125 -60.0
    - 593.75 -60.0
    - 609.375 -60.0
    - 625 -60.0
    - 640.625 -60.0
    - 656.25 -60.0
    - 671.875 -60.0
    - 687.5 -60.0
    - 703.125 -60.0
    - 718.75 -60.0
    - 734.375 -60.0
    - 750 -60.0
    - 765.625 -60.0
    - 781.25 -60.0
    - 796.875 -60.0
    - 812.5 -60.0
    - 828.125 -60.0
    - 843.75 -60.0
    - 859.375 -60.0
    - 875 -60.0
    - 890.625 -60.0
    - 906.25 -60.0
    - 921.875 -60.0
    - 937.5 -60.0
    - 953.125 -60.0
    - 968.75 -60.0
    - 984.375 -60.0
    - 1000 -60.0
  880 Hz の音 dB:
    - 312.5 -60.0
    - 328.125 -60.0
    - 343.75 -60.0
    - 359.375 -60.0
    - 375 -60.0
    - 390.625 -60.0
    - 406.25 -60.0
    - 421.875 -60.0
    - 437.5 -60.0
    - 453.125 -60.0
    - 468.75 -60.0
    - 484.375 -60.0
    - 500 -60.0
    - 515.625 -60.0
    - 531.25 -60.0
    - 546.875 -60.0
    - 562.5 -60.0
    - 578.125 -60.0
    - 593.75 -60.0
    - 609.375 -60.0
    - 625 -60.0
    - 640.625 -60.0
    - 656.25 -60.0
    - 671.875 -60.0
    - 687.5 -60.0
    - 703.125 -60.0
    - 718.75 -60.0
    - 734.375 -60.0
    - 750 -60.0
    - 765.625 -60.0
    - 781.25 -59.3
    - 796.875 -54.6
    - 812.5 -49.0
    - 828.125 -41.8
    - 843.75 -31.4
    - 859.375 -11.0
    - 875 -0.4
    - 890.625 -2.5
    - 906.25 -20.9
    - 921.875 -35.5
    - 937.5 -44.4
    - 953.125 -50.9
    - 968.75 -56.0
    - 984.375 -60.0
    - 1000 -60.0
notes:
  - mark 437.5
  - mark 875
```

</details>

## 見るべき値

check の読み値と突き合わせた値。

| 項目 | 見るべき値 | 根拠 |
| --- | --- | --- |
| 利得 440 Hz | −5.71 dB | 図3 |
| 利得 880 Hz | −5.97 dB | 図3 |
| 利得 4 kHz (ナイキスト) | −9.98 dB | 図3。ローパス 1 つなので、4 kHz 以上は十分に落ちない |
| ADC 入力の直流 | 1.65 V | 図4 の Avg |
| ADC 入力の上限と下限 | 0.15 V〜3.15 V (3.00 Vpp) | 図4。0〜3.3 V に収まる限度 |
| 予報音の交流分 | 52.0 mVpp (検波出力 50 mV 想定) | 図5。ADC の 1 ステップ (3.3 V / 4096 = 0.81 mV) の約 64 倍 |
| バースト | 約 0.1 秒、440 Hz | 図5。FFT の窓 (64 ms) の約 1.6 倍 |
| FFT の山 (440 Hz の音) | 第 28 ビン (437.5 Hz) が 0 dB、第 27・29 ビンは −8.2・−4.0 dB | 図6 |
| FFT の山 (880 Hz の音) | 第 56 ビン (875 Hz) が −0.4 dB、第 55・57 ビンは −11.0・−2.5 dB | 図6 |

- 検波出力 50 mV は 02-radio.md の仮の値で、実際の大きさは受信した電波で変わる。小さすぎるときはオペアンプで増幅する
- 予報音の 0.1 秒に対して窓は 64 ms なので、窓を 32 ms ずつ進めれば山が数回の窓に入る
- 本番の ADC の読みは、1.65 V (2048 付近) を中心に 440 Hz が乗る。プログラムは平均を引いてから FFT する

## LTspice での確かめ

`sim/08-mcu.cir` で、AC 結合・バイアス・ローパス (図2) を AC 解析した。FFT は SPICE の対象外で、ビンの算術だけを確かめた。

<details><summary>結果の表</summary>

| 項目 | 本文の数字 | LTspice | 判定 |
| --- | --- | --- | --- |
| 利得 440 Hz | −5.71 dB | −5.73 dB | 合う |
| 利得 880 Hz | −5.97 dB | −5.99 dB | 合う |
| 利得 4 kHz | −9.98 dB | −9.99 dB | 合う |
| 高域の折れ点 (中域から −3 dB) | 約 7.6 Hz | 7.6 Hz | 合う |
| 低域の折れ点 | 約 3.04 kHz | 3.02 kHz | 合う |
| 通過する割合 (中域) | 0.524 (−5.6 dB) | 0.524 (−5.6 dB) | 合う |
| FFT のビン (8 kHz / 512 = 15.6 Hz) | 440 Hz は第 28 ビン、880 Hz は第 56 ビン | 28.2・56.3 | 合う |

</details>

## 出典

自作。参考: [Raspberry Pi Pico 2 データシート](https://datasheets.raspberrypi.com/pico/pico-2-datasheet.pdf)、
[RP2350 データシート](https://datasheets.raspberrypi.com/rp2350/rp2350-datasheet.pdf)、
[Raspberry Pi Pico-series C/C++ SDK](https://datasheets.raspberrypi.com/pico/raspberry-pi-pico-c-sdk.pdf)、
[MicroPython の RP2 クイックリファレンス](https://docs.micropython.org/en/latest/rp2/quickref.html)、
[高速フーリエ変換 (Wikipedia)](https://ja.wikipedia.org/wiki/高速フーリエ変換)。
